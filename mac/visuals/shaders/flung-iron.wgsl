const table_0: array<vec2<f32>, 8> = array<vec2<f32>, 8>(vec2<f32>(-0.1f, 0.055f), vec2<f32>(0.075f, -0.02f), vec2<f32>(0f, 0f), vec2<f32>(0f, 0f), vec2<f32>(-0.48f, -0.07f), vec2<f32>(0.44f, 0.06f), vec2<f32>(0f, 0f), vec2<f32>(0.09f, 0.03f));
const table_1: array<f32, 8> = array<f32, 8>(0.38f, 0.54f, 0.8f, 1.1f, 0.72f, 0.72f, 0.42f, 0.75f);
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
var<private> fiVeil: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> fiPx: f32;
var<private> fiHalf: f32;
var<private> fiRed: vec3<f32>;
var<private> fiGold: vec3<f32>;
var<private> fiHot: vec3<f32>;
var<private> fiT: f32;
var<private> fiDusk: f32;
var<private> fiMoon: f32;
var<private> fiCold: vec3<f32>;
var<private> fiS: vec2<f32>;
var<private> fiL: f32;
var<private> fiDry: f32;
var<private> fiWarm: vec3<f32>;
var<private> fiBig: f32;
var<private> fiWet: f32;
var<private> fiAmp: f32;
var<private> fiRise: f32;
var<private> fiG: f32;
var<private> fiFar: f32;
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
var phi_6704_: bool;
let _e491 = given.uCalm;
let _e492 = (_e491 <= 0f);
phi_6704_ = _e492;
if _e492 {
let _e494 = given.uPull;
phi_6704_ = (_e494 <= 0f);
}
let _e497 = phi_6704_;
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
var phi_7124_: f32;
var phi_7125_: vec3<f32>;
var phi_7126_: f32;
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
phi_7124_ = _e511;
if (_e514 > 0f) {
let _e516 = (*c_5);
(*c_5) = max((_e516 + vec3((_e514 * (1f - (2f * min(_e511, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e524 = (*c_5);
param_3 = _e524;
let _e525 = worldLight_f((&param_3));
phi_7124_ = _e525;
}
let _e527 = phi_7124_;
let _e529 = given.uToned;
if (_e529 > 0f) {
let _e531 = clamp(_e527, 0f, 1f);
if (_e531 < 0.5f) {
let _e535 = given.uTones[0i];
let _e538 = given.uTones[1i];
phi_7125_ = mix(_e535, _e538, vec3(smoothstep(0f, 0.5f, _e531)));
} else {
let _e544 = given.uTones[1i];
let _e547 = given.uTones[2i];
phi_7125_ = mix(_e544, _e547, vec3(smoothstep(0.5f, 1f, _e531)));
}
let _e552 = phi_7125_;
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
phi_7126_ = mix(1f, (1f - _e577), -(_e579));
} else {
phi_7126_ = mix(1f, _e577, _e579);
}
let _e586 = phi_7126_;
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
fn fiSeg_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> f32 {
let _e491 = (*p_2);
let _e492 = (*a);
let _e493 = (_e491 - _e492);
let _e494 = (*b);
let _e495 = (*a);
let _e496 = (_e494 - _e495);
let _e500 = clamp((dot(_e493, _e496) / dot(_e496, _e496)), 0f, 1f);
let _e504 = (*ra);
let _e505 = (*rb);
return (length((_e493 - (_e496 * _e500))) - mix(_e504, _e505, _e500));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e487 = (*a_1);
let _e488 = cos(_e487);
let _e489 = (*a_1);
let _e490 = sin(_e489);
return mat2x2<f32>(vec2<f32>(_e488, -(_e490)), vec2<f32>(_e490, _e488));
}
fn fiThrower_f(q_1: ptr<function, vec2<f32>>, swing: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var phi_1596_: bool;
let _e516 = (*q_1)[0u];
let _e519 = (abs((_e516 + 0.06f)) > 0.16f);
phi_1596_ = _e519;
if !(_e519) {
let _e522 = (*q_1)[1u];
phi_1596_ = (abs((_e522 - 0.12f)) > 0.17f);
}
let _e527 = phi_1596_;
if _e527 {
return 1f;
}
let _e528 = (*swing);
param_5 = (-0.5f * _e528);
let _e530 = rot_f((&param_5));
let _e532 = (vec2<f32>(-0.004f, 0.118f) + (_e530 * vec2<f32>(-0.058f, 0.02f)));
let _e533 = (*swing);
param_6 = (-0.8f * _e533);
let _e535 = rot_f((&param_6));
let _e537 = (_e532 + (_e535 * vec2<f32>(-0.085f, 0.062f)));
let _e538 = (*q_1);
param_7 = _e538;
param_8 = vec2<f32>(0.012f, 0f);
param_9 = vec2<f32>(0.01f, 0.05f);
param_10 = 0.008f;
param_11 = 0.012f;
let _e539 = fiSeg_f((&param_7), (&param_8), (&param_9), (&param_10), (&param_11));
let _e540 = (*q_1);
param_12 = _e540;
param_13 = vec2<f32>(-0.026f, 0f);
param_14 = vec2<f32>(-0.006f, 0.05f);
param_15 = 0.008f;
param_16 = 0.012f;
let _e541 = fiSeg_f((&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
let _e543 = (*q_1);
param_17 = _e543;
param_18 = vec2<f32>(0.004f, 0.052f);
param_19 = vec2<f32>(-0.004f, 0.118f);
param_20 = 0.032f;
param_21 = 0.019f;
let _e544 = fiSeg_f((&param_17), (&param_18), (&param_19), (&param_20), (&param_21));
let _e546 = (*q_1);
param_22 = _e546;
param_23 = vec2<f32>(-0.006f, 0.116f);
param_24 = _e532;
param_25 = 0.012f;
param_26 = 0.007f;
let _e547 = fiSeg_f((&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
let _e552 = (*q_1);
param_27 = _e552;
param_28 = (_e532 - ((_e537 - _e532) * 0.25f));
param_29 = _e537;
param_30 = 0.0022f;
param_31 = 0.0022f;
let _e553 = fiSeg_f((&param_27), (&param_28), (&param_29), (&param_30), (&param_31));
let _e555 = (*q_1);
let _e559 = (*q_1);
return min(min(min(min(min(_e539, _e541), _e544), _e547), _e553), min((length((_e555 - vec2<f32>(-0.01f, 0.15f))) - 0.016f), (length((_e559 - _e537)) - 0.009f)));
}
fn fiDot_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e488 = (*w);
let _e489 = fiPx;
let _e491 = (*d);
let _e493 = fiPx;
return clamp((((_e488 + _e489) - _e491) / (2f * _e493)), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e487 = (*n);
return fract((sin((_e487 * 127.1f)) * 43758.547f));
}
fn fiFall_f(d_1: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> f32 {
let _e488 = (*k);
let _e489 = (*d_1);
let _e490 = (*d_1);
return (1f / (1f + (_e488 * dot(_e489, _e490))));
}
fn fiDn_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e489 = (*a_2);
let _e490 = (*b_1);
let _e491 = (*x);
return (1f - smoothstep(_e489, _e490, _e491));
}
fn fiIn_f(d_2: ptr<function, f32>) -> f32 {
let _e487 = fiPx;
let _e489 = fiPx;
let _e490 = (*d_2);
return (1f - smoothstep(-(_e487), _e489, _e490));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
let _e492 = (*p_3);
let _e493 = floor(_e492);
let _e494 = (*p_3);
let _e495 = fract(_e494);
f = ((_e495 * _e495) * (vec2<f32>(3f, 3f) - (_e495 * 2f)));
param_32 = _e493;
let _e500 = hash21_f((&param_32));
param_33 = (_e493 + vec2<f32>(1f, 0f));
let _e502 = hash21_f((&param_33));
let _e504 = f[0u];
param_34 = (_e493 + vec2<f32>(0f, 1f));
let _e507 = hash21_f((&param_34));
param_35 = (_e493 + vec2<f32>(1f, 1f));
let _e509 = hash21_f((&param_35));
let _e510 = f[0u];
let _e513 = f[1u];
return mix(mix(_e500, _e502, _e504), mix(_e507, _e509, _e510), _e513);
}
fn fiLay_f(col: ptr<function, vec3<f32>>, fire: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e490 = given.uOwn[7i];
if (_e490 > 0f) {
let _e492 = (*col);
let _e493 = (*fire);
let _e495 = (*col);
let _e496 = (*fire);
let _e503 = given.uKind[3i];
return mix((_e492 + _e493), (_e495 * exp(((vec3<f32>(1.15f, 1.15f, 1.15f) - _e503) * -(min((8f * dot(_e496, vec3<f32>(0.4f, 0.4f, 0.2f))), 2.5f))))), vec3(max(_e490, 0f)));
}
let _e511 = (*col);
let _e512 = (*fire);
return (_e511 + _e512);
}
fn fiHops_f(e: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, high: ptr<function, f32>, seed: ptr<function, f32>, amp: ptr<function, f32>) -> f32 {
var param_36: f32;
var param_37: f32;
var d_3: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var phi_1441_: bool;
let _e500 = (*e)[1u];
let _e501 = (*high);
let _e504 = (_e500 > ((_e501 * 1.1f) + 0.03f));
phi_1441_ = _e504;
if !(_e504) {
let _e506 = (*e)[1u];
phi_1441_ = (_e506 < -0.04f);
}
let _e509 = phi_1441_;
if _e509 {
return 0f;
}
let _e511 = (*e)[0u];
let _e512 = (*n_1);
let _e514 = (*seed);
let _e515 = ((_e511 * _e512) + _e514);
let _e516 = floor(_e515);
let _e521 = (*seed);
param_36 = ((_e516 - (floor((_e516 / 977f)) * 977f)) + _e521);
let _e523 = hash11_f((&param_36));
let _e525 = given.uTime;
let _e530 = ((_e525 * (0.5f + (0.3f * _e523))) + (9f * _e523));
let _e531 = floor(_e530);
let _e532 = (_e530 - _e531);
param_37 = ((_e531 - (floor((_e531 / 311f)) * 311f)) + (17f * _e523));
let _e539 = hash11_f((&param_37));
let _e549 = (*n_1);
let _e551 = (*e)[1u];
let _e555 = (*high);
d_3 = vec2<f32>((((((_e515 - _e516) - 0.3f) - (0.4f * _e539)) - (((_e532 - 0.5f) * 0.5f) * (_e523 - 0.5f))) / _e549), (((_e551 + (0.06f * _e523)) - 0.03f) - ((((_e555 * (0.35f + (0.65f * _e539))) * 4f) * _e532) * (1f - _e532))));
let _e571 = d_3[1u];
d_3[1u] = (_e571 / (1f + (2.5f * abs((1f - (2f * _e532))))));
let _e573 = d_3;
let _e574 = length(_e573);
param_38 = _e574;
param_39 = 0.0011f;
let _e575 = fiDot_f((&param_38), (&param_39));
let _e588 = (*amp);
param_40 = 0.85f;
param_41 = 1f;
param_42 = _e532;
let _e594 = fiDn_f((&param_40), (&param_41), (&param_42));
return (((((_e575 + (0.1f * exp(((-(_e574) * _e574) * 20000f)))) * (0.2f + (1.2f * fract((_e539 * 7.7f))))) * smoothstep(_e539, (_e539 + 0.3f), (_e588 * 1.3f))) * smoothstep(0f, 0.1f, _e532)) * _e594);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_43: vec2<f32>;
var param_44: vec2<f32>;
let _e489 = (*p_4);
param_43 = _e489;
let _e490 = hash21_f((&param_43));
let _e491 = (*p_4);
param_44 = ((_e491 + vec2(_e490)) + vec2<f32>(17.3f, 17.3f));
let _e495 = hash21_f((&param_44));
return vec2<f32>(_e490, _e495);
}
fn fiEmbers_f(p_5: ptr<function, vec2<f32>>, amp_1: ptr<function, f32>) -> f32 {
var id: vec2<f32>;
var h_1: vec2<f32>;
var param_45: vec2<f32>;
var e_1: vec2<f32>;
var param_46: f32;
var param_47: f32;
var phi_6896_: f32;
var phi_6894_: i32;
var phi_1280_: bool;
var local: f32;
var local_1: f32;
phi_6896_ = 0f;
phi_6894_ = 0i;
loop {
let _e495 = phi_6896_;
let _e497 = phi_6894_;
local = _e495;
let _e498 = (_e497 < 3i);
phi_1280_ = _e498;
if _e498 {
let _e500 = given.uVar;
phi_1280_ = (_e500 < 0.5f);
}
let _e503 = phi_1280_;
if _e503 {
let _e504 = f32(_e497);
let _e506 = (13f - (3f * _e504));
let _e508 = (*p_5)[0u];
let _e511 = (*p_5)[1u];
let _e515 = given.uTime;
let _e525 = (*p_5)[1u];
let _e530 = (_e515 * (0.1f + (0.035f * _e504)));
let _e536 = vec2<f32>((((_e508 * _e506) + (0.35f * sin((((_e511 * (3f + _e504)) + (_e515 * 0.21f)) + (_e504 * 2f))))) + (_e504 * 3.7f)), (((_e525 * _e506) * 0.42f) + (_e530 - (floor((_e530 / 977f)) * 977f))));
let _e537 = floor(_e536);
id = _e537;
let _e539 = id[0u];
let _e541 = id[1u];
param_45 = (vec2<f32>(_e539, (_e541 - (floor((_e541 / 977f)) * 977f))) + vec2((41f * _e504)));
let _e550 = hash22_f((&param_45));
h_1 = _e550;
let _e553 = h_1[0u];
let _e557 = h_1[1u];
e_1 = (((_e536 - _e537) - vec2<f32>((0.15f + (0.7f * _e553)), (0.2f + (0.6f * _e557)))) / vec2<f32>(_e506, (0.42f * _e506)));
let _e567 = h_1[0u];
let _e570 = ((0.0005f + (0.0005f * _e504)) * (0.7f + (0.9f * _e567)));
let _e571 = h_1[1u];
let _e573 = fract((_e571 * 37.7f));
let _e577 = e_1[1u];
e_1[1u] = (_e577 / (2f + (4f * _e573)));
let _e579 = e_1;
let _e580 = length(_e579);
param_46 = _e580;
param_47 = _e570;
let _e581 = fiDot_f((&param_46), (&param_47));
let _e582 = fiPx;
let _e592 = h_1[0u];
let _e596 = (*amp_1);
local_1 = (_e495 + ((((_e581 * min(1f, (_e570 / _e582))) + (0.08f * exp(((-(_e580) * _e580) * 90000f)))) * (0.3f + _e592)) * smoothstep(_e573, (_e573 + 0.25f), (_e596 * 1.1f))));
continue;
} else {
break;
}
continuing {
let _e606 = local_1;
phi_6896_ = _e606;
phi_6894_ = (_e497 + 1i);
}
}
let _e603 = local;
return _e603;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_423_: bool;
var phi_430_: bool;
var phi_437_: bool;
let _e488 = (*uv)[0u];
let _e489 = (_e488 < 0f);
phi_423_ = _e489;
if !(_e489) {
let _e491 = (*uv)[0u];
phi_423_ = (_e491 > 1f);
}
let _e494 = phi_423_;
phi_430_ = _e494;
if !(_e494) {
let _e497 = (*uv)[1u];
phi_430_ = (_e497 < 0f);
}
let _e500 = phi_430_;
phi_437_ = _e500;
if !(_e500) {
let _e503 = (*uv)[1u];
phi_437_ = (_e503 > 1f);
}
let _e506 = phi_437_;
if _e506 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e507 = (*uv);
let _e508 = textureSample(uMapT, uMapS, _e507);
return _e508;
}
fn fiSound_f(x_1: ptr<function, f32>, room: ptr<function, f32>) -> vec4<f32> {
var param_48: vec2<f32>;
let _e489 = (*x_1);
let _e490 = fiHalf;
let _e492 = (_e489 / min(_e490, 0.89f));
let _e496 = (*room);
param_48 = vec2<f32>(clamp(((_e492 * 0.5f) + 0.5f), 0f, 1f), clamp(_e496, 0f, 1f));
let _e499 = piece_f((&param_48));
return (_e499 * (1f - smoothstep(0.75f, 1.05f, abs(_e492))));
}
fn fiHeat_f(h_2: ptr<function, f32>) -> vec3<f32> {
let _e487 = fiRed;
let _e488 = fiGold;
let _e489 = (*h_2);
let _e493 = fiHot;
let _e494 = (*h_2);
return mix(mix(_e487, _e488, vec3(smoothstep(0f, 0.5f, _e489))), _e493, vec3(smoothstep(0.45f, 1f, _e494)));
}
fn fiStray_f(q_2: ptr<function, vec2<f32>>, G: ptr<function, f32>) -> vec3<f32> {
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
let _e495 = given.uTime;
let _e496 = (_e495 * 0.11111111f);
let _e498 = (2.4f * fract(_e496));
let _e500 = (*q_2)[0u];
let _e502 = floor(_e496);
let _e510 = clamp((-(_e500) / select(0.52f, 0.4f, ((_e502 - (floor((_e502 / 2f)) * 2f)) < 0.5f))), 0f, 2.4f);
let _e511 = (_e498 - _e510);
let _e513 = (*q_2)[1u];
let _e514 = (*G);
let _e521 = (*G);
let _e528 = (abs((_e513 - (_e510 * (0.5f - ((0.3f * _e514) * _e510))))) / (1f + (1.5f * abs((0.5f - ((0.6f * _e521) * _e510))))));
param_49 = 2f;
param_50 = 2.4f;
param_51 = _e498;
let _e534 = fiDn_f((&param_49), (&param_50), (&param_51));
let _e537 = given.uPhrase;
param_52 = (0.95f - (0.4f * clamp(_e511, 0f, 1f)));
let _e541 = fiHeat_f((&param_52));
let _e545 = given.uKind[3i];
param_53 = _e528;
param_54 = 0.0011f;
let _e550 = fiDot_f((&param_53), (&param_54));
return (((((_e541 * 0.75f) + (_e545 * 0.4f)) * _e537) * ((exp((_e511 * -1.6f)) * smoothstep(0f, 0.35f, _e510)) * _e534)) * (((1.3f * _e550) * smoothstep(0f, 0.02f, _e511)) + ((0.2f * exp((_e528 * -200f))) * smoothstep(0f, 0.12f, _e511))));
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
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e487 = (*x_2);
let _e489 = (clamp(_e487, 0f, 1f) * 15f);
let _e491 = i32(floor(_e489));
let _e494 = given.uBands[_e491];
let _e499 = given.uBands[min((_e491 + 1i), 15i)];
return mix(_e494, _e499, fract(_e489));
}
fn fiSheet_f(q_3: ptr<function, vec2<f32>>, v: ptr<function, f32>, G_1: ptr<function, f32>, seed_1: ptr<function, f32>, amp_2: ptr<function, f32>, open: ptr<function, f32>, burst: ptr<function, f32>, lo: ptr<function, f32>) -> vec3<f32> {
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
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
var param_78: f32;
var param_79: f32;
var phi_6881_: vec3<f32>;
var phi_6879_: i32;
var phi_700_: bool;
var phi_6883_: f32;
var phi_6887_: vec3<f32>;
var phi_6886_: f32;
var phi_6885_: vec3<f32>;
var phi_6884_: f32;
var phi_6893_: vec3<f32>;
var local_2: vec3<f32>;
let _e519 = (*G_1);
let _e520 = (*v);
let _e522 = (*v);
let _e524 = (_e519 / ((2f * _e520) * _e522));
let _e527 = (*q_3)[1u];
let _e529 = (*q_3)[0u];
let _e531 = (*q_3)[0u];
let _e535 = (1f - ((4f * _e524) * (_e527 + ((_e524 * _e529) * _e531))));
let _e537 = sqrt(max(_e535, 0f));
phi_6881_ = vec3<f32>(0f, 0f, 0f);
phi_6879_ = 0i;
loop {
let _e539 = phi_6881_;
let _e541 = phi_6879_;
local_2 = _e539;
let _e544 = ((_e541 < 2i) && (_e535 > 0f));
phi_700_ = _e544;
if _e544 {
let _e545 = (*q_3)[1u];
let _e546 = (*lo);
phi_700_ = (_e545 > (_e546 - 0.12f));
}
let _e550 = phi_700_;
if _e550 {
if (_e541 == 0i) {
phi_6883_ = -(_e537);
} else {
phi_6883_ = _e537;
}
let _e554 = phi_6883_;
let _e557 = ((1f + _e554) / (2f * _e524));
let _e558 = (*q_3)[0u];
let _e561 = (length(vec2<f32>(_e558, _e557)) + 0.00001f);
let _e562 = (*v);
let _e563 = (_e561 / _e562);
if (_e563 > 2.8f) {
phi_6893_ = _e539;
continue;
}
let _e565 = (*q_3)[0u];
let _e567 = atan2(_e557, (_e565 + 0.000001f));
let _e568 = (_e567 * 0.15915494f);
let _e570 = ((_e568 + 0.5f) * 140f);
let _e571 = floor(_e570);
let _e576 = (*seed_1);
param_55 = ((_e571 - (floor((_e571 / 140f)) * 140f)) + _e576);
let _e578 = hash11_f((&param_55));
let _e580 = fract((_e578 * 57.31f));
let _e582 = fract((_e578 * 311.7f));
let _e583 = (_e557 / _e561);
let _e584 = (*v);
let _e585 = (*q_3)[0u];
let _e588 = (*v);
let _e590 = (*G_1);
let _e595 = (length(vec2<f32>(((_e584 * _e585) / _e561), ((_e588 * _e583) - (_e590 * _e563)))) + 0.0001f);
let _e596 = (*v);
let _e598 = (*v);
let _e599 = (*G_1);
let _e605 = (((_e596 * _e563) * abs((_e598 - ((_e599 * _e563) * _e583)))) / _e595);
let _e607 = (_e605 * 0.044879895f);
let _e613 = (abs(((fract(_e570) - 0.3f) - (0.4f * _e580))) * _e607);
if (_e613 > 0.013f) {
phi_6893_ = _e539;
continue;
}
let _e620 = given.uOwn[4i];
let _e624 = given.uKeys;
let _e627 = smoothstep(0f, 0.15f, (((fract((_e578 * 1733.1f)) - 0.42f) + (0.4f * _e620)) + (0.2f * _e624)));
let _e640 = ((0.0005f + (((((0.0016f * _e582) * _e582) * _e582) * _e582) * (1f - (0.9f * _e620)))) * (1f + (0.6f * exp((-2f * _e563)))));
param_56 = _e613;
param_57 = _e640;
let _e641 = fiDot_f((&param_56), (&param_57));
let _e642 = fiPx;
param_58 = 0.008f;
param_59 = 0.013f;
param_60 = _e613;
let _e652 = fiDn_f((&param_58), (&param_59), (&param_60));
let _e655 = fiPx;
let _e659 = (((_e641 * min(1f, (_e640 / _e642))) + ((((0.12f * exp((_e613 * -220f))) * _e582) * _e582) * _e652)) * (smoothstep(1f, 6f, (_e607 / _e655)) * _e627));
let _e661 = (*seed_1);
let _e666 = (*seed_1);
let _e671 = (0.5f + ((0.5f * sin(((_e567 * 3f) + _e661))) * sin(((_e567 * 5f) - (2f * _e666)))));
param_61 = fract(((abs(((fract((_e568 + 0.19f)) * 2f) - 1f)) * 0.8f) + (0.2f * _e578)));
let _e681 = band_f((&param_61));
let _e690 = (*q_3)[0u];
let _e695 = ((((0.45f + (1.1f * _e681)) + (0.5f * _e580)) * (0.3f + (1.35f * _e671))) * (1f + (((0.21f * _e557) - (0.28f * _e690)) / _e561)));
let _e696 = (*lo);
let _e698 = (0.1f * _e582);
let _e700 = (*lo);
let _e703 = (*q_3)[1u];
let _e706 = fiT;
let _e709 = (((_e563 * 1.5f) - _e706) + (_e578 * 31f));
let _e710 = floor(_e709);
let _e711 = (_e709 - _e710);
let _e718 = (*seed_1);
param_62 = (((_e710 - (floor((_e710 / 977f)) * 977f)) + (3.7f * _e582)) + _e718);
let _e720 = hash11_f((&param_62));
let _e722 = fract((_e720 * 41.3f));
let _e723 = (0.6f * _e722);
let _e725 = fiPx;
let _e731 = (1f - min((0.02f + ((1.5f * _e725) / _e595)), 0.12f));
param_63 = _e731;
param_64 = 1f;
param_65 = _e711;
let _e733 = fiDn_f((&param_63), (&param_64), (&param_65));
let _e740 = (_e720 + 0.3f);
let _e741 = (*amp_2);
param_66 = (0.5f * _e695);
param_67 = (1.4f * _e695);
param_68 = _e563;
let _e748 = fiDn_f((&param_66), (&param_67), (&param_68));
let _e749 = (((((0.15f + ((1.1f * _e722) * _e722)) + (0.5f * _e582)) * smoothstep(_e720, _e740, (_e741 * 1.35f))) * (smoothstep((0.85f - _e723), _e731, _e711) * _e733)) * _e748);
let _e750 = (*open);
let _e755 = (((1.9f * _e750) * (0.55f + (0.45f * _e580))) - _e563);
let _e759 = (*burst);
param_69 = 0.06f;
param_70 = (0.3f + (0.75f * _e582));
param_71 = _e755;
let _e765 = fiDn_f((&param_69), (&param_70), (&param_71));
let _e771 = exp((-(_e563) * (0.75f + (0.6f * _e578))));
param_72 = (_e771 * 1.1f);
let _e773 = fiHeat_f((&param_72));
let _e774 = (*burst);
param_73 = (_e771 + (0.2f * _e774));
let _e777 = fiHeat_f((&param_73));
let _e780 = given.uOwn[7i];
phi_6887_ = _e777;
phi_6886_ = _e749;
phi_6885_ = _e773;
phi_6884_ = _e659;
if (_e780 < 0f) {
let _e782 = (_e711 * 3f);
let _e783 = floor(_e782);
let _e793 = min((((0.003f + ((0.009f * _e582) * _e582)) + (0.003f * _e722)) * (0.45f + (0.28f * _e783))), (_e605 * 0.013463969f));
let _e799 = length(vec2<f32>(_e613, ((((_e782 - _e783) - 0.5f) * _e595) * 0.22222222f)));
param_74 = _e799;
param_75 = _e793;
let _e800 = fiDot_f((&param_74), (&param_75));
let _e809 = max(-(_e780), 0f);
let _e813 = (*amp_2);
param_76 = (0.6f * _e695);
param_77 = (1.6f * _e695);
param_78 = _e563;
let _e819 = fiDn_f((&param_76), (&param_77), (&param_78));
param_79 = (4f * _e580);
let _e823 = kindColour_f((&param_79));
let _e826 = (_e823 * ((_e823 * 0.6f) + vec3<f32>(0.06f, 0.06f, 0.06f)));
let _e827 = vec3(_e809);
phi_6887_ = mix(_e777, _e826, _e827);
phi_6886_ = mix(_e749, (((0.4f + (0.8f * _e722)) * smoothstep(_e720, _e740, (_e813 * 1.35f))) * _e819), _e809);
phi_6885_ = mix(_e773, _e826, _e827);
phi_6884_ = mix(_e659, ((_e627 * _e800) * (1.1f - (0.7f * min((_e799 / (_e793 + 0.0001f)), 1f)))), _e809);
}
let _e831 = phi_6887_;
let _e833 = phi_6886_;
let _e835 = phi_6885_;
let _e837 = phi_6884_;
phi_6893_ = (_e539 + ((((_e835 * _e833) * (0.5f + (1.6f * _e771))) + ((_e831 * ((((0.15f + ((1.3f * _e671) * _e580)) * _e759) * smoothstep(0f, 0.03f, _e755)) * _e765)) * (0.5f + (2f * _e771)))) * (_e837 * smoothstep(((_e696 - 0.01f) - _e698), ((_e700 + 0.02f) - _e698), _e703))));
continue;
} else {
break;
}
continuing {
let _e851 = phi_6893_;
phi_6881_ = _e851;
phi_6879_ = (_e541 + 1i);
}
}
let _e854 = local_2;
return _e854;
}
fn fiTeeth_f(q_4: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, len: ptr<function, f32>, seed_2: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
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
var phi_3860_: bool;
var phi_6967_: f32;
var phi_6966_: i32;
var local_3: f32;
var local_4: f32;
let _e512 = (*q_4)[1u];
let _e513 = (_e512 < -0.3f);
phi_3860_ = _e513;
if !(_e513) {
let _e515 = (*q_4)[1u];
let _e516 = (*len);
phi_3860_ = (_e515 > (_e516 * 1.4f));
}
let _e520 = phi_3860_;
if _e520 {
return 0f;
}
let _e521 = (*q_4)[1u];
let _e523 = (*q_4)[0u];
let _e525 = (*seed_2);
param_80 = vec2<f32>((_e523 * 7f), _e525);
let _e527 = noise_f((&param_80));
param_81 = -0.01f;
param_82 = 0.01f;
param_83 = ((_e521 - (0.1f * _e527)) + 0.03f);
let _e531 = fiDn_f((&param_81), (&param_82), (&param_83));
let _e532 = (*q_4)[1u];
let _e535 = (*q_4)[0u];
let _e538 = (*seed_2);
param_84 = vec2<f32>(((_e535 * 4f) + 7f), _e538);
let _e540 = noise_f((&param_84));
let _e543 = (*q_4)[0u];
let _e545 = (*seed_2);
param_85 = vec2<f32>((_e543 * 19f), _e545);
let _e547 = noise_f((&param_85));
param_86 = -0.01f;
param_87 = 0.01f;
param_88 = (((-0.06f - _e532) - (0.22f * _e540)) - (0.04f * _e547));
let _e550 = fiDn_f((&param_86), (&param_87), (&param_88));
phi_6967_ = (_e531 * _e550);
phi_6966_ = 0i;
loop {
let _e553 = phi_6967_;
let _e555 = phi_6966_;
local_3 = _e553;
if (_e555 < 2i) {
let _e557 = (*q_4)[0u];
let _e558 = (*n_2);
let _e561 = f32(_e555);
let _e564 = (*q_4)[0u];
let _e566 = (*q_4)[1u];
param_89 = vec2<f32>((_e564 * 30f), (_e566 * 9f));
let _e569 = noise_f((&param_89));
let _e571 = ((((_e557 * _e558) * 0.62f) + (0.5f * _e561)) + (0.2f * _e569));
let _e572 = floor(_e571);
let _e573 = (*seed_2);
param_90 = ((_e572 + _e573) + (31f * _e561));
let _e577 = hash11_f((&param_90));
let _e578 = (*len);
let _e582 = (_e578 * (0.2f + ((1.1f * _e577) * _e577)));
let _e583 = (*q_4)[1u];
let _e585 = clamp((_e583 / _e582), 0f, 1f);
let _e588 = (*n_2);
let _e595 = (*q_4)[1u];
let _e603 = (*w_1);
let _e608 = (*n_2);
param_91 = -(_e603);
let _e612 = (*w_1);
param_92 = _e612;
param_93 = ((abs(((_e571 - _e572) - 0.5f)) / (_e608 * 0.62f)) - (((((0.1f + (0.3f * _e577)) / _e588) * (1f - _e585)) * (1f - (0.5f * _e585))) * (1f + (0.16f * sin(((_e595 * 90f) + (_e577 * 9f)))))));
let _e613 = fiDn_f((&param_91), (&param_92), (&param_93));
param_94 = (_e582 - 0.01f);
param_95 = _e582;
let _e615 = (*q_4)[1u];
param_96 = _e615;
let _e616 = fiDn_f((&param_94), (&param_95), (&param_96));
let _e618 = (*q_4)[1u];
param_97 = 0f;
param_98 = 0.04f;
param_99 = -(_e618);
let _e620 = fiDn_f((&param_97), (&param_98), (&param_99));
local_4 = max(_e553, ((_e613 * _e616) * _e620));
continue;
} else {
break;
}
continuing {
let _e629 = local_4;
phi_6967_ = _e629;
phi_6966_ = (_e555 + 1i);
}
}
let _e625 = local_3;
return _e625;
}
fn fiBoughs_f(q_5: ptr<function, vec2<f32>>, n_3: ptr<function, f32>, len_1: ptr<function, f32>, seed_3: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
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
var phi_3622_: bool;
var phi_6959_: f32;
var phi_6958_: i32;
var phi_6961_: f32;
var phi_6960_: i32;
var phi_6965_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e508 = (*q_5)[1u];
let _e509 = (_e508 < -0.06f);
phi_3622_ = _e509;
if !(_e509) {
let _e511 = (*q_5)[1u];
let _e512 = (*len_1);
phi_3622_ = (_e511 > _e512);
}
let _e515 = phi_3622_;
if _e515 {
return 0f;
}
let _e516 = (*w_2);
let _e518 = (*w_2);
let _e520 = (*q_5)[1u];
let _e522 = (*q_5)[1u];
let _e524 = (*q_5)[0u];
let _e526 = (*q_5)[1u];
param_100 = vec2<f32>((_e524 * 60f), (_e526 * 20f));
let _e529 = noise_f((&param_100));
param_101 = -0.01f;
param_102 = 0.01f;
param_103 = ((_e522 - (0.07f * _e529)) + 0.03f);
let _e533 = fiDn_f((&param_101), (&param_102), (&param_103));
phi_6959_ = (smoothstep((-0.05f - _e516), (-0.05f + _e518), _e520) * _e533);
phi_6958_ = 0i;
loop {
let _e536 = phi_6959_;
let _e538 = phi_6958_;
local_5 = _e536;
if (_e538 < 2i) {
let _e540 = (*q_5)[0u];
let _e541 = (*q_5)[1u];
let _e543 = (*seed_3);
let _e545 = f32(_e538);
let _e550 = (*q_5)[1u];
let _e553 = given.uTime;
let _e555 = (*q_5)[0u];
let _e562 = (*n_3);
let _e565 = ((((_e540 + (0.03f * sin((((_e541 * 6f) + _e543) + _e545)))) + ((0.03f * _e550) * sin((((_e553 * 0.37f) + (_e555 * 3f)) + _e545)))) * _e562) + (0.5f * _e545));
let _e566 = floor(_e565);
let _e567 = (*seed_3);
param_104 = ((_e566 + _e567) + (31f * _e545));
let _e571 = hash11_f((&param_104));
let _e573 = fract((_e571 * 91.7f));
let _e574 = (*len_1);
let _e578 = (_e574 * (0.2f + ((0.8f * _e571) * _e571)));
let _e583 = (*n_3);
let _e584 = ((((_e565 - _e566) - 0.35f) - (0.3f * _e573)) / _e583);
param_105 = (_e578 - 0.03f);
param_106 = _e578;
let _e586 = (*q_5)[1u];
param_107 = _e586;
let _e587 = fiDn_f((&param_105), (&param_106), (&param_107));
let _e588 = abs(_e584);
if ((_e588 > 0.03f) || (_e587 <= 0f)) {
phi_6965_ = _e536;
continue;
}
let _e592 = (*w_2);
let _e594 = (*w_2);
param_108 = (0.0016f - _e592);
param_109 = (0.0016f + _e594);
param_110 = _e588;
let _e596 = fiDn_f((&param_108), (&param_109), (&param_110));
phi_6961_ = max(_e536, (_e596 * _e587));
phi_6960_ = 0i;
loop {
let _e600 = phi_6961_;
let _e602 = phi_6960_;
local_7 = _e600;
if (_e602 < 2i) {
let _e605 = select(1f, -1f, (_e602 == 0i));
let _e606 = (*q_5)[1u];
let _e612 = (((_e606 * 26f) + (7f * _e571)) + (0.5f * f32(_e602)));
let _e613 = floor(_e612);
param_111 = ((_e613 + (9f * _e571)) + (3f * _e605));
let _e618 = hash11_f((&param_111));
param_112 = (_e605 * (0.1f + (0.7f * _e618)));
let _e622 = rot_f((&param_112));
let _e633 = ((_e622 * vec2<f32>((_e584 - (_e605 * 0.008f)), (((_e612 - _e613) - 0.5f) * 0.03846154f))) / (vec2<f32>(0.0042f, 0.018f) * (0.75f + (0.5f * _e573))));
param_113 = 0.7f;
param_114 = 1.15f;
param_115 = dot(_e633, _e633);
let _e635 = fiDn_f((&param_113), (&param_114), (&param_115));
local_6 = max(_e600, (_e635 * _e587));
continue;
} else {
break;
}
continuing {
let _e649 = local_6;
phi_6961_ = _e649;
phi_6960_ = (_e602 + 1i);
}
}
let _e653 = local_7;
phi_6965_ = _e653;
continue;
} else {
break;
}
continuing {
let _e640 = phi_6965_;
phi_6959_ = _e640;
phi_6958_ = (_e538 + 1i);
}
}
let _e643 = local_5;
return _e643;
}
fn fiCurtain_f(x_3: ptr<function, f32>, drop: ptr<function, f32>, sc: ptr<function, f32>, n_4: ptr<function, f32>, seed_4: ptr<function, f32>, amp_3: ptr<function, f32>, tint: ptr<function, vec3<f32>>, wind: ptr<function, f32>) -> vec3<f32> {
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var phi_6957_: vec3<f32>;
var phi_6956_: f32;
let _e510 = given.uOwn[7i];
let _e512 = max(-(_e510), 0f);
let _e515 = (*n_4);
(*n_4) = (_e515 * (1f - (0.5f * _e512)));
let _e517 = (*drop);
let _e520 = sqrt((max(_e517, 0f) * 2f));
let _e521 = (*x_3);
let _e522 = (*wind);
let _e526 = (*n_4);
let _e527 = ((_e521 - ((_e522 * _e520) * _e520)) * _e526);
let _e528 = floor(_e527);
let _e533 = (*seed_4);
param_116 = ((_e528 - (floor((_e528 / 977f)) * 977f)) + _e533);
let _e535 = hash11_f((&param_116));
let _e537 = fract((_e535 * 57.31f));
let _e539 = fract((_e535 * 311.7f));
let _e542 = (0.6f * _e537);
let _e545 = (*n_4);
let _e547 = (*sc);
let _e548 = ((abs((((_e527 - _e528) - 0.2f) - _e542)) / _e545) * _e547);
let _e554 = given.uOwn[4i];
let _e557 = smoothstep(0f, 0.15f, ((fract((_e535 * 1733.1f)) - 0.34f) + (0.36f * _e554)));
if ((_e557 <= 0f) || (_e548 > 0.016f)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e565 = (*sc);
let _e568 = ((0.0006f + (((0.0012f * _e539) * _e539) * _e539)) * (0.5f + (0.5f * _e565)));
let _e570 = fiT;
let _e573 = (((_e520 * 2.2f) - _e570) + (31f * _e535));
let _e574 = floor(_e573);
let _e575 = (_e573 - _e574);
let _e582 = (*seed_4);
param_117 = (((_e574 - (floor((_e574 / 977f)) * 977f)) + (3.7f * _e539)) + _e582);
let _e584 = hash11_f((&param_117));
let _e586 = fract((_e584 * 41.3f));
let _e587 = (0.7f * _e586);
let _e590 = smoothstep((0.8f - _e587), 1f, _e575);
let _e595 = exp((-(_e520) * (0.5f + (0.7f * _e537))));
param_118 = _e548;
param_119 = (_e568 * (0.5f + (0.5f * _e590)));
let _e599 = fiDot_f((&param_118), (&param_119));
let _e600 = fiPx;
param_120 = 0.4f;
param_121 = 0.95f;
param_122 = _e590;
let _e609 = fiDn_f((&param_120), (&param_121), (&param_122));
param_123 = 0.985f;
param_124 = 1f;
param_125 = _e575;
let _e613 = fiDn_f((&param_123), (&param_124), (&param_125));
let _e614 = ((((_e599 * min(1f, (_e568 / _e600))) + (((0.09f * exp((_e548 * -230f))) * _e539) * _e609)) * _e590) * _e613);
param_126 = (_e595 * 1.05f);
let _e616 = fiHeat_f((&param_126));
let _e617 = (*tint);
let _e619 = mix(_e616, (_e617 * 1.4f), vec3<f32>(0.16f, 0.16f, 0.16f));
phi_6957_ = _e619;
phi_6956_ = _e614;
if (_e510 < 0f) {
let _e621 = (_e575 * 3f);
let _e622 = floor(_e621);
let _e628 = (*sc);
let _e636 = (*n_4);
let _e639 = (*n_4);
let _e641 = (*sc);
let _e644 = clamp(min((((0.0035f + ((0.009f * _e539) * _e539)) + (0.002f * _e586)) * (0.4f + (0.6f * _e628))), ((min((0.46f - abs((_e542 - 0.3f))), ((0.07f * _e520) * _e636)) / _e639) * _e641)), 0.0005f, 0.0155f);
let _e649 = (*sc);
let _e652 = length(vec2<f32>(_e548, (((((_e621 - _e622) - 0.5f) * 0.15151516f) * _e520) * _e649)));
param_127 = _e652;
param_128 = _e644;
let _e653 = fiDot_f((&param_127), (&param_128));
param_129 = (4f * _e537);
let _e664 = kindColour_f((&param_129));
phi_6957_ = mix(_e619, (_e664 * ((_e664 * 0.42f) + vec3<f32>(0.04f, 0.04f, 0.04f))), vec3(_e512));
phi_6956_ = mix(_e614, ((_e653 * (1.2f - (0.8f * min((_e652 / _e644), 1f)))) * (0.4f + (0.3f * _e622))), _e512);
}
let _e671 = phi_6957_;
let _e673 = phi_6956_;
let _e677 = given.uOwn[6i];
let _e689 = (*amp_3);
return ((_e671 * ((((_e557 * _e673) * smoothstep(0.02f, 0.25f, ((_e520 - ((0.8f * max(_e677, 0f)) * _e537)) - ((0.3f * _e512) * (0.3f + _e535))))) * smoothstep(_e584, (_e584 + 0.3f), _e689)) * ((0.25f + ((1.1f * _e586) * _e586)) + (0.5f * _e539)))) * (0.5f + (1.3f * _e595)));
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_130: vec2<f32>;
var param_131: f32;
var phi_6878_: f32;
var phi_6877_: f32;
var phi_6876_: i32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
phi_6878_ = 0.5f;
phi_6877_ = 0f;
phi_6876_ = 0i;
loop {
let _e490 = phi_6878_;
let _e492 = phi_6877_;
let _e494 = phi_6876_;
local_8 = _e492;
if (_e494 < 5i) {
let _e496 = (*p_6);
param_130 = _e496;
let _e497 = noise_f((&param_130));
param_131 = 0.5f;
let _e500 = rot_f((&param_131));
let _e501 = (*p_6);
(*p_6) = (((_e500 * _e501) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_9 = (_e490 * 0.5f);
local_10 = (_e492 + (_e490 * _e497));
continue;
} else {
break;
}
continuing {
let _e511 = local_9;
phi_6878_ = _e511;
let _e514 = local_10;
phi_6877_ = _e514;
phi_6876_ = (_e494 + 1i);
}
}
let _e508 = local_8;
return _e508;
}
fn fiSky_f(p_7: ptr<function, vec2<f32>>, up: ptr<function, f32>) -> vec3<f32> {
var h_3: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var phi_6899_: vec3<f32>;
var phi_1934_: bool;
var phi_1935_: bool;
var phi_6903_: vec3<f32>;
var phi_6901_: i32;
var phi_6902_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e503 = (*p_7);
let _e504 = (_e503 * 15f);
let _e505 = floor(_e504);
param_132 = (_e505 + vec2<f32>(7f, 7f));
let _e507 = hash22_f((&param_132));
h_3 = _e507;
let _e509 = h_3[0u];
param_133 = (length((((_e504 - _e505) - vec2<f32>(0.2f, 0.2f)) - (_e507 * 0.6f))) * 0.06666667f);
param_134 = 0.0012f;
let _e519 = fiDot_f((&param_133), (&param_134));
let _e522 = h_3[1u];
let _e526 = (*up);
let _e529 = fiDusk;
let _e532 = (*up);
let _e535 = fiMoon;
let _e537 = (*up);
let _e542 = (*up);
let _e546 = fiDusk;
let _e550 = (mix((mix(vec3<f32>(0.005f, 0.008f, 0.016f), vec3<f32>(0.0011f, 0.0016f, 0.0045f), vec3(_e532)) + ((vec3<f32>(0.02f, 0.035f, 0.07f) * _e535) * (1f - (0.5f * _e537)))), mix(vec3<f32>(0.36f, 0.1f, 0.05f), vec3<f32>(0.02f, 0.018f, 0.06f), vec3(smoothstep(0f, 0.75f, _e542))), vec3(_e546)) + (vec3<f32>(0.75f, 0.85f, 1f) * ((((step(0.72f, fract((_e509 * 51f))) * _e519) * (0.25f + (0.5f * _e522))) * smoothstep(0.02f, 0.4f, _e526)) * (1f - _e529))));
let _e553 = given.uOwn[7i];
phi_6899_ = _e550;
if (_e553 > 0f) {
let _e555 = (*up);
let _e559 = fiDusk;
phi_6899_ = mix(_e550, (mix(vec3<f32>(1.15f, 1.12f, 1.05f), vec3<f32>(0.62f, 0.74f, 0.86f), vec3(smoothstep(0f, 0.8f, _e555))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0f, 0.25f, 0.4f) * _e559))), vec3(max(_e553, 0f)));
}
let _e567 = phi_6899_;
let _e570 = given.uOwn[6i];
let _e571 = (_e570 > 0f);
phi_1935_ = _e571;
if !(_e571) {
let _e573 = (_e570 < 0f);
phi_1934_ = _e573;
if _e573 {
let _e575 = given.uVar;
phi_1934_ = (_e575 < 0.5f);
}
let _e578 = phi_1934_;
phi_1935_ = _e578;
}
let _e580 = phi_1935_;
phi_6902_ = _e567;
if _e580 {
let _e581 = (*p_7);
let _e585 = (_e581 - select(vec2<f32>(-0.46f, 0.2f), vec2<f32>(0.03f, -0.04f), vec2((_e570 < 0f))));
let _e586 = length(_e585);
let _e588 = (*p_7)[1u];
let _e590 = given.uVar;
let _e593 = (_e588 + select(0.27f, 0.21f, (_e590 < 0.5f)));
let _e594 = fiDusk;
let _e596 = mix(vec3<f32>(0.55f, 0.6f, 0.62f), vec3<f32>(0.9f, 0.28f, 0.1f), vec3(_e594));
let _e597 = max(_e553, 0f);
param_135 = ((_e585 * 22f) + vec2<f32>(3f, 3f));
let _e603 = noise_f((&param_135));
let _e611 = abs(_e570);
param_136 = 0.058f;
param_137 = 0.064f;
param_138 = _e586;
let _e612 = fiDn_f((&param_136), (&param_137), (&param_138));
phi_6903_ = (mix(_e567, (((_e596 * (1f + (0.5f * _e597))) * (0.35f + (0.8f * _e603))) * (1f - ((60f * _e586) * _e586))), vec3((_e611 * _e612))) + ((((_e596 * _e611) * 0.1f) * exp((_e586 * -7f))) * (1f - _e597)));
phi_6901_ = 0i;
loop {
let _e626 = phi_6903_;
let _e628 = phi_6901_;
local_12 = _e626;
if (_e628 < 2i) {
let _e630 = f32(_e628);
let _e632 = (*p_7)[0u];
let _e634 = (_e632 * (1f + _e630));
param_139 = vec2<f32>(((_e634 * 2.6f) + (4f * _e630)), 3f);
let _e641 = noise_f((&param_139));
param_140 = vec2<f32>((_e634 * 9f), (5f + _e630));
let _e646 = noise_f((&param_140));
param_141 = vec2<f32>((_e634 * 31f), _e630);
let _e651 = noise_f((&param_141));
param_142 = vec2<f32>(((_e634 * 24f) + (_e593 * 40f)), (_e593 * 60f));
let _e660 = noise_f((&param_142));
let _e661 = fiCold;
let _e675 = fiPx;
param_143 = -(_e675);
let _e678 = fiPx;
param_144 = _e678;
param_145 = (_e593 - (((((0.16f - (0.08f * _e630)) * _e641) + (0.035f * _e646)) + (0.01f * _e651)) - 0.01f));
let _e679 = fiDn_f((&param_143), (&param_144), (&param_145));
local_11 = mix(_e626, mix(_e626, (((_e661 * (0.8f + (1.4f * _e660))) * (1f - (0.45f * _e630))) * (1f - (0.25f * _e597))), vec3((0.6f + (0.3f * _e630)))), vec3((_e611 * _e679)));
continue;
} else {
break;
}
continuing {
let _e691 = local_11;
phi_6903_ = _e691;
phi_6901_ = (_e628 + 1i);
}
}
let _e695 = local_12;
phi_6902_ = _e695;
}
let _e685 = phi_6902_;
return _e685;
}
fn fiRoof_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var S: vec2<f32>;
var q_6: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: f32;
var g: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var h_4: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: f32;
var m: vec4<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: vec2<f32>;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec3<f32>;
var param_208: vec3<f32>;
var phi_6968_: vec3<f32>;
var phi_6970_: vec3<f32>;
var phi_4124_: bool;
var phi_6972_: vec3<f32>;
var phi_4165_: bool;
var phi_6990_: vec3<f32>;
var phi_7022_: f32;
var phi_7009_: f32;
var phi_6989_: vec3<f32>;
var phi_6988_: vec3<f32>;
var phi_6973_: i32;
var phi_4338_: bool;
var phi_6976_: f32;
var phi_6974_: i32;
var phi_4438_: bool;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var phi_6977_: vec3<f32>;
var phi_6994_: f32;
var phi_6980_: vec3<f32>;
var phi_4755_: bool;
var phi_6991_: vec3<f32>;
var local_16: vec3<f32>;
var phi_6995_: vec3<f32>;
var phi_7000_: vec3<f32>;
var phi_6998_: vec3<f32>;
var phi_6996_: i32;
var phi_4867_: bool;
var phi_7002_: f32;
var phi_4929_: bool;
var phi_7029_: vec3<f32>;
var phi_7032_: f32;
var phi_7046_: vec3<f32>;
var phi_5043_: bool;
var phi_7043_: f32;
var phi_7062_: vec3<f32>;
var phi_7061_: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
let _e556 = given.uTime;
let _e563 = given.uOwn[2i];
let _e567 = (*p_8)[0u];
let _e568 = fiHalf;
let _e574 = fiL;
let _e575 = fiS;
S = _e575;
let _e576 = (*p_8);
let _e577 = (_e576 - _e575);
q_6 = _e577;
let _e579 = q_6[0u];
let _e581 = q_6[0u];
let _e583 = exp(((-5f * _e579) * _e581));
let _e585 = (*p_8)[1u];
if (_e585 < -0.008750001f) {
let _e587 = (*p_8);
let _e589 = (*p_8)[1u];
param_146 = (_e587 + vec2<f32>(0.3f, 0f));
param_147 = clamp(((_e589 - -0.27f) * 2.5f), 0f, 1f);
let _e593 = fiSky_f((&param_146), (&param_147));
phi_6968_ = _e593;
} else {
phi_6968_ = vec3<f32>(0f, 0f, 0f);
}
let _e595 = phi_6968_;
let _e598 = given.uOwn[6i];
let _e599 = (_e598 > 0f);
phi_6970_ = _e595;
if _e599 {
let _e600 = (*p_8);
let _e602 = (*p_8)[1u];
param_148 = (_e600 + vec2<f32>(0.3f, 0f));
param_149 = clamp(((_e602 - -0.27f) * 1.3333334f), 0f, 1f);
let _e606 = fiSky_f((&param_148), (&param_149));
phi_6970_ = mix(_e595, _e606, vec3(max(_e598, 0f)));
}
let _e611 = phi_6970_;
let _e612 = (_e598 < 0f);
phi_4124_ = _e612;
if _e612 {
let _e613 = (*p_8)[1u];
phi_4124_ = (_e613 > -0.27f);
}
let _e616 = phi_4124_;
phi_6972_ = _e611;
if _e616 {
let _e617 = fiWarm;
let _e620 = fiCold;
let _e623 = (*p_8);
param_150 = (_e623 * vec2<f32>(21f, 9f));
let _e625 = fbm_f((&param_150));
let _e627 = (*p_8)[1u];
param_151 = 0f;
param_152 = 0.3f;
param_153 = (_e627 - -0.27f);
let _e629 = fiDn_f((&param_151), (&param_152), (&param_153));
phi_6972_ = mix(_e611, (vec3<f32>(0.002f, 0.002f, 0.002f) + (((((_e617 * _e574) * 0.12f) + (_e620 * 2f)) * _e625) * _e629)), vec3(max(-(_e598), 0f)));
}
let _e637 = phi_6972_;
let _e640 = given.uOwn[7i];
let _e641 = (_e640 > 0f);
phi_4165_ = _e641;
if _e641 {
let _e642 = (*p_8)[1u];
phi_4165_ = (_e642 > -0.03875f);
}
let _e645 = phi_4165_;
phi_6990_ = _e637;
if _e645 {
phi_6990_ = mix(_e637, vec3<f32>(0.8f, 0.85f, 0.85f), vec3(((max(_e640, 0f) * (1f - max(_e598, 0f))) * (1f - max(-(_e598), 0f)))));
}
let _e657 = phi_6990_;
let _e658 = (*p_8)[1u];
phi_7022_ = 0f;
phi_7009_ = 0f;
phi_6989_ = _e657;
if (_e658 < -0.27f) {
let _e660 = (*p_8)[1u];
let _e663 = (0.2f / (-0.268f - _e660));
let _e664 = (*p_8)[0u];
let _e666 = vec2<f32>((_e664 * _e663), _e663);
let _e667 = (*p_8);
let _e669 = S[0u];
param_154 = ((_e666 * vec2<f32>(2.2f, 2.6f)) + vec2<f32>(3f, 3f));
let _e675 = noise_f((&param_154));
param_155 = (_e666 * vec2<f32>(7f, 8f));
let _e678 = noise_f((&param_155));
param_156 = (_e666 * vec2<f32>(40f, 24f));
let _e682 = noise_f((&param_156));
let _e683 = fiWet;
let _e686 = fiDry;
let _e688 = ((0.5f - (0.6f * _e683)) + (0.6f * _e686));
let _e690 = smoothstep(_e688, (_e688 + 0.05f), ((_e675 * 0.65f) + (_e678 * 0.35f)));
let _e691 = (_e682 - 0.5f);
let _e692 = (*p_8)[1u];
let _e700 = fiDry;
let _e703 = (0.8f * _e682);
let _e706 = (*p_8)[0u];
let _e707 = S[0u];
let _e711 = (((_e706 - _e707) * 2.6f) + (0.2f * _e691));
let _e712 = fiCold;
let _e714 = fiWarm;
param_157 = ((_e667 - vec2<f32>(_e669, -0.34f)) * vec2<f32>(1f, 2.4f));
param_158 = 9f;
let _e716 = fiFall_f((&param_157), (&param_158));
let _e722 = fiCold;
let _e724 = fiDusk;
let _e727 = fiWarm;
let _e729 = fiWet;
phi_7022_ = _e690;
phi_7009_ = (0.005f * (_e691 + (sin(((_e692 * 260f) + (_e556 * 1.3f))) * 0.2f)));
phi_6989_ = mix(((mix(vec3<f32>(0.11f, 0.08f, 0.06f), vec3<f32>(0.8f, 0.85f, 0.95f), vec3(_e700)) * (0.5f + _e703)) * ((_e712 * 3f) + ((_e714 * _e574) * (0.03f + (0.28f * _e716))))), (((_e722 * 0.8f) + (vec3<f32>(0.1f, 0.03f, 0.015f) * _e724)) + ((((_e727 * _e574) * (0.2f + (0.25f * _e729))) * exp((-(_e711) * _e711))) * (0.4f + _e703))), vec3(_e690));
}
let _e743 = phi_7022_;
let _e745 = phi_7009_;
let _e747 = phi_6989_;
phi_6988_ = _e747;
phi_6973_ = 0i;
loop {
let _e749 = phi_6988_;
let _e751 = phi_6973_;
local_16 = _e749;
local_21 = _e749;
let _e752 = (_e751 < 2i);
phi_4338_ = _e752;
if _e752 {
let _e754 = given.uVar;
phi_4338_ = (_e754 > 0.5f);
}
let _e757 = phi_4338_;
if _e757 {
let _e759 = select(1.9f, 2.9f, (_e751 == 0i));
let _e762 = (*p_8)[0u];
let _e772 = (*p_8)[1u];
param_159 = vec2<f32>((_e772 * 14f), _e759);
let _e775 = noise_f((&param_159));
param_160 = ((abs((abs(((_e762 * _e759) + 0.1f)) - 0.92f)) / _e759) - ((0.03f / _e759) * (1f + (max(-(_e598), 0f) * (0.8f + (2.5f * _e775))))));
let _e782 = fiIn_f((&param_160));
let _e783 = (*p_8)[1u];
local_19 = mix(_e749, vec3<f32>(0.002f, 0.002f, 0.002f), vec3(((_e782 * step((-0.27f - (0.2f / _e759)), _e783)) * (1f - max(_e598, 0f)))));
continue;
} else {
break;
}
continuing {
let _e1248 = local_19;
phi_6988_ = _e1248;
phi_6973_ = (_e751 + 1i);
}
}
let _e792 = (*p_8)[1u];
let _e1267 = local_21;
phi_6995_ = _e1267;
if (_e792 > -0.06875f) {
let _e794 = (*p_8)[1u];
let _e797 = (0.74f / max((_e794 - -0.27f), 0.05f));
let _e798 = fiPx;
let _e799 = (_e798 * _e797);
let _e800 = (*p_8)[0u];
let _e802 = vec2<f32>((_e800 * _e797), _e797);
g = _e802;
param_161 = (_e802 * 4f);
let _e804 = noise_f((&param_161));
phi_6976_ = 0f;
phi_6974_ = 0i;
loop {
let _e806 = phi_6976_;
let _e808 = phi_6974_;
local_13 = _e806;
local_14 = _e806;
local_15 = _e806;
let _e809 = (_e808 < 2i);
phi_4438_ = _e809;
if _e809 {
let _e811 = given.uVar;
phi_4438_ = (_e811 > 0.5f);
}
let _e814 = phi_4438_;
if _e814 {
let _e815 = f32(_e808);
param_162 = (0.5f + (1.2f * _e815));
let _e818 = rot_f((&param_162));
let _e820 = ((_e818 * _e802) * 27f);
let _e821 = floor(_e820);
param_163 = (_e821 + vec2((40f * _e815)));
let _e825 = hash22_f((&param_163));
h_4 = _e825;
let _e827 = h_4[0u];
param_164 = (2.4f * (_e827 - 0.5f));
let _e830 = rot_f((&param_164));
let _e836 = (27f * _e799);
param_165 = (0.3f - _e836);
param_166 = (0.4f + _e836);
param_167 = length(((_e830 * (((_e820 - _e821) - vec2<f32>(0.35f, 0.35f)) - (_e825 * 0.3f))) * vec2<f32>(1f, 4f)));
let _e841 = fiDn_f((&param_165), (&param_166), (&param_167));
let _e843 = h_4[1u];
let _e845 = h_4[1u];
local_20 = max(_e806, (_e841 * (0.1f + ((0.9f * _e843) * _e845))));
continue;
} else {
break;
}
continuing {
let _e1253 = local_20;
phi_6976_ = _e1253;
phi_6974_ = (_e808 + 1i);
}
}
let _e854 = (*p_8)[0u];
param_168 = _e854;
param_169 = (1f - ((_e797 - 0.9f) * 0.43478262f));
let _e855 = fiSound_f((&param_168), (&param_169));
let _e856 = _e855.xyz;
param_170 = _e577;
param_171 = 18f;
let _e857 = fiFall_f((&param_170), (&param_171));
let _e860 = (_e574 * (0.04f + (0.9f * _e857)));
let _e863 = local_13;
let _e867 = local_14;
let _e870 = fiWarm;
let _e877 = fiCold;
let _e880 = local_15;
let _e886 = g[0u];
param_172 = (0.02f - _e799);
param_173 = (0.02f + _e799);
param_174 = (abs((fract(((_e886 * 2f) + 0.3f)) - 0.5f)) * 0.5f);
let _e893 = fiDn_f((&param_172), (&param_173), (&param_174));
let _e894 = (2f * _e799);
let _e898 = g[1u];
param_175 = (0.028f - _e894);
param_176 = (0.028f + _e894);
param_177 = (abs((fract((_e898 * 2f)) - 0.5f)) * 0.5f);
let _e904 = fiDn_f((&param_175), (&param_176), (&param_177));
let _e905 = fiWarm;
let _e910 = max(_e893, _e904);
let _e912 = mix(((((((vec3<f32>(0.5f, 0.42f, 0.14f) * _e860) * _e863) + ((_e856 * 0.4f) * _e867)) * _e870) * (0.1f + (((3f * _e804) * _e804) * _e804))) + ((_e877 * 0.15f) * _e880)), (vec3<f32>(0.002f, 0.002f, 0.002f) + (((vec3<f32>(0.25f, 0.16f, 0.08f) * _e905) * _e860) * 0.05f)), vec3(_e910));
let _e913 = (*p_8)[1u];
let _e917 = smoothstep(0f, 0.02f, ((_e913 - -0.03875f) + (0.03f * _e804)));
phi_6977_ = _e912;
if _e612 {
let _e918 = (_e802 * vec2<f32>(3.1f, 1.6f));
param_178 = _e918;
let _e919 = noise_f((&param_178));
let _e921 = (_e918 * 3.3f);
param_179 = _e921;
let _e922 = noise_f((&param_179));
let _e924 = ((_e919 * 0.6f) + (_e922 * 0.4f));
param_180 = (_e918 + vec2<f32>(0f, 0.3f));
let _e926 = noise_f((&param_180));
param_181 = (_e921 + vec2<f32>(0f, 1f));
let _e929 = noise_f((&param_181));
let _e932 = fiCold;
let _e937 = fiWarm;
let _e942 = fiWarm;
phi_6977_ = mix(_e912, (((((_e932 * (1.2f + (5f * max(_e640, 0f)))) + ((_e937 * _e860) * 0.5f)) + ((_e856 * 0.25f) * _e942)) * (0.1f + clamp((0.5f + (2.6f * (_e924 - ((_e926 * 0.6f) + (_e929 * 0.4f))))), 0f, 1f))) * _e924), vec3(max(-(_e598), 0f)));
}
let _e957 = phi_6977_;
phi_6994_ = _e917;
phi_6980_ = _e957;
if _e599 {
let _e960 = given.uTravel;
param_182 = ((_e802 * vec2<f32>(1.6f, 0.9f)) + vec2<f32>((_e960 * 0.03f), 0f));
let _e964 = fbm_f((&param_182));
let _e967 = clamp(((1.7f * _e964) - 0.35f), 0f, 1f);
let _e968 = fiCold;
let _e972 = fiWarm;
let _e976 = fiWarm;
let _e984 = max(_e598, 0f);
let _e987 = (*p_8)[1u];
phi_6994_ = (_e917 * mix(1f, (smoothstep(0f, 0.3f, ((_e987 - 0.08125f) + (0.25f * (_e964 - 0.5f)))) * 0.92f), _e984));
phi_6980_ = mix(_e957, ((((_e968 * (0.9f + max(_e640, 0f))) + ((_e972 * _e860) * 0.5f)) + ((_e856 * _e976) * 0.4f)) * (0.1f + ((1.6f * _e967) * _e967))), vec3(_e984));
}
let _e998 = phi_6994_;
let _e1000 = phi_6980_;
phi_4755_ = _e641;
if _e641 {
phi_4755_ = (_e598 > -0.01f);
}
let _e1003 = phi_4755_;
phi_6991_ = _e1000;
if _e1003 {
phi_6991_ = mix(_e1000, (vec3<f32>(0.5f, 0.58f, 0.42f) * (0.3f + (0.9f * _e804))), vec3((((max(_e640, 0f) * (1f - max(_e598, 0f))) * (1f - _e910)) * 0.8f)));
}
let _e1017 = phi_6991_;
let _e1020 = local_16;
phi_6995_ = mix(_e1020, _e1017, vec3(_e998));
}
let _e1023 = phi_6995_;
let _e1024 = (*p_8)[0u];
let _e1027 = given.uTravel;
let _e1030 = (*p_8)[1u];
param_183 = vec2<f32>(((_e1024 * 2.4f) - (_e1027 * 0.08f)), (_e1030 * 4f));
let _e1033 = noise_f((&param_183));
let _e1034 = fiWarm;
let _e1037 = (*p_8);
let _e1039 = S[0u];
let _e1044 = given.uSpace;
param_184 = ((_e1037 - vec2<f32>(_e1039, 0f)) * vec2<f32>(1f, 0.9f));
param_185 = (26f - (12f * _e1044));
let _e1047 = fiFall_f((&param_184), (&param_185));
let _e1055 = given.uKind[0i];
let _e1058 = given.uDrone;
let _e1062 = given.uKind[1i];
let _e1065 = given.uPad;
let _e1071 = (*p_8)[1u];
phi_7000_ = vec3<f32>(0f, 0f, 0f);
phi_6998_ = (_e1023 + ((((((_e1034 * _e574) * 0.17f) * _e1047) * (0.3f + ((1.6f * _e1033) * _e1033))) + (((((_e1055 * 0.012f) * _e1058) + ((_e1062 * 0.018f) * _e1065)) * _e1033) * _e1033)) * smoothstep(-0.29f, -0.21f, _e1071)));
phi_6996_ = 0i;
loop {
let _e1076 = phi_7000_;
let _e1078 = phi_6998_;
let _e1080 = phi_6996_;
local_17 = _e1078;
local_18 = _e1076;
let _e1081 = (_e1080 < 4i);
phi_4867_ = _e1081;
if _e1081 {
let _e1083 = given.uVar;
phi_4867_ = (_e1083 > 0.5f);
}
let _e1086 = phi_4867_;
if _e1086 {
let _e1087 = f32(_e1080);
let _e1092 = ((1f + (0.36f * _e1087)) + ((0.11f * _e1087) * _e1087));
let _e1093 = (3f / _e1092);
let _e1096 = (-0.27f + (_e1092 * 0.24666667f));
let _e1098 = (-0.27f - (_e1092 * 0.06666667f));
let _e1099 = (*p_8)[1u];
let _e1100 = (_e1099 < _e1098);
if _e1100 {
let _e1102 = (*p_8)[1u];
phi_7002_ = ((2f * _e1098) - _e1102);
} else {
let _e1104 = (*p_8)[1u];
phi_7002_ = _e1104;
}
let _e1106 = phi_7002_;
let _e1107 = (*p_8)[0u];
let _e1110 = (_e1106 < _e1096);
phi_4929_ = _e1110;
if _e1110 {
phi_4929_ = (!(_e1100) || (_e743 > 0.01f));
}
let _e1115 = phi_4929_;
phi_7046_ = _e1076;
if _e1115 {
let _e1118 = (*p_8)[0u];
param_186 = _e1118;
param_187 = (0.08f + (0.28f * _e1087));
let _e1119 = fiSound_f((&param_186), (&param_187));
m = _e1119;
let _e1120 = fiAmp;
let _e1122 = given.uKeys;
param_188 = clamp((((_e567 / min(_e568, 0.89f)) * 0.5f) + 0.5f), 0f, 1f);
let _e1125 = band_f((&param_188));
let _e1132 = m[3u];
let _e1134 = given.uEnergy;
let _e1139 = fiRise;
let _e1143 = fiBig;
let _e1146 = m[3u];
if (_e1146 > 0.004f) {
let _e1149 = m[3u];
phi_7029_ = (_e1119.xyz / vec3(_e1149));
} else {
phi_7029_ = _e1062;
}
let _e1153 = phi_7029_;
param_189 = ((_e1107 + select(0f, _e745, _e1100)) * _e1093);
param_190 = ((_e1096 - _e1106) * _e1093);
param_191 = (0.33333334f * _e1092);
param_192 = (60f - (11f * _e1087));
param_193 = (7f + (13f * _e1087));
param_194 = clamp(((((((_e1120 + (0.3f * _e1122)) * (0.4f + (1.1f * _e1125))) * (0.25f + _e583)) + (_e1132 * (0.35f + (0.8f * _e1134)))) + ((0.35f * _e1139) * _e583)) + (0.6f * _e1143)), 0f, 1f);
param_195 = _e1153;
param_196 = ((0.02f + (0.04f * sin((_e556 * 0.09f)))) + (0.4f * _e563));
let _e1162 = fiCurtain_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193), (&param_194), (&param_195), (&param_196));
if _e1100 {
phi_7032_ = (1.5f * _e743);
} else {
phi_7032_ = 2.5f;
}
let _e1165 = phi_7032_;
phi_7046_ = (_e1076 + (_e1162 * _e1165));
}
let _e1169 = phi_7046_;
let _e1170 = (_e1080 == 1i);
let _e1171 = (_e1080 == 3i);
let _e1172 = (_e1170 || _e1171);
phi_5043_ = _e1172;
if _e1172 {
let _e1173 = (*p_8)[1u];
phi_5043_ = (_e1173 > -0.17f);
}
let _e1176 = phi_5043_;
phi_7062_ = _e1169;
phi_7061_ = _e1078;
if _e1176 {
let _e1177 = (*p_8)[0u];
let _e1179 = (0.3f * _e1087);
let _e1181 = (*p_8)[1u];
let _e1187 = select(7f, 9f, _e1170);
let _e1189 = (5f + _e1087);
let _e1190 = fiPx;
param_197 = vec2<f32>(((_e1177 * _e1093) + _e1179), (((_e1096 - _e1181) * _e1093) - select(0.12f, 0f, _e1170)));
param_198 = _e1187;
param_199 = select(0.56f, 0.62f, _e1170);
param_200 = _e1189;
param_201 = (_e1190 * _e1093);
let _e1192 = fiBoughs_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201));
let _e1195 = (_e1192 * (1f - max(_e598, 0f)));
phi_7043_ = _e1195;
if _e612 {
let _e1196 = (*p_8)[0u];
let _e1199 = (*p_8)[1u];
let _e1206 = fiPx;
param_202 = vec2<f32>(((_e1196 * _e1093) + _e1179), (((_e1096 - _e1199) * _e1093) - select(0.06f, 0f, _e1170)));
param_203 = _e1187;
param_204 = select(0.46f, 0.5f, _e1170);
param_205 = _e1189;
param_206 = (_e1206 * _e1093);
let _e1208 = fiTeeth_f((&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
phi_7043_ = mix(_e1195, _e1208, max(-(_e598), 0f));
}
let _e1213 = phi_7043_;
let _e1214 = (1f - _e1213);
if _e1171 {
fiVeil = _e1214;
}
let _e1216 = fiCold;
phi_7062_ = (_e1169 * _e1214);
phi_7061_ = mix(_e1078, (vec3<f32>(0.0012f, 0.0013f, 0.0008f) + (_e1216 * ((0.25f * max(-(_e598), 0f)) + (0.12f * max(_e640, 0f))))), vec3(_e1213));
}
let _e1228 = phi_7062_;
let _e1230 = phi_7061_;
local_22 = _e1228;
local_23 = _e1230;
continue;
} else {
break;
}
continuing {
let _e1270 = local_22;
phi_7000_ = _e1270;
let _e1273 = local_23;
phi_6998_ = _e1273;
phi_6996_ = (_e1080 + 1i);
}
}
let _e1233 = local_17;
param_207 = _e1233;
let _e1235 = local_18;
param_208 = _e1235;
let _e1236 = fiLay_f((&param_207), (&param_208));
return _e1236;
}
fn fiTree_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_209: f32;
var phi_6907_: f32;
var phi_6906_: f32;
var phi_6905_: f32;
var phi_6904_: i32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
let _e489 = (*q_7)[1u];
let _e492 = given.uTime;
let _e494 = (*q_7)[1u];
let _e500 = (*q_7)[0u];
(*q_7)[0u] = (_e500 + ((0.012f * _e489) * sin(((_e492 * 0.31f) + (_e494 * 4f)))));
let _e502 = (*q_7)[0u];
let _e503 = (*q_7)[1u];
let _e510 = (*q_7)[1u];
let _e513 = (*q_7)[1u];
let _e515 = (*q_7)[1u];
let _e519 = (*q_7)[1u];
(*q_7)[1u] = (_e519 - 0.17f);
phi_6907_ = 0.013f;
phi_6906_ = 0.2f;
phi_6905_ = max(((abs((_e502 - (0.012f * sin((_e503 * 21f))))) - 0.017f) + (0.02f * _e510)), max(-(_e513), (_e515 - 0.2f)));
phi_6904_ = 0i;
loop {
let _e522 = phi_6907_;
let _e524 = phi_6906_;
let _e526 = phi_6905_;
let _e528 = phi_6904_;
local_24 = _e526;
if (_e528 < 7i) {
let _e530 = (*q_7)[0u];
let _e531 = (*q_7)[1u];
let _e536 = (*q_7)[0u];
let _e537 = f32(_e528);
(*q_7)[0u] = abs((_e536 + (0.01f * _e537)));
let _e544 = (0.12f * sin(((_e537 * 2.4f) + select(1f, -1f, ((_e530 + (0.2f * _e531)) < 0f)))));
param_209 = (-0.42f - _e544);
let _e547 = rot_f((&param_209));
let _e548 = (*q_7);
(*q_7) = (_e547 * _e548);
let _e550 = (_e524 * 0.74f);
let _e551 = (_e522 * 0.68f);
let _e552 = (*q_7)[1u];
let _e553 = clamp(_e552, 0f, _e550);
let _e554 = (*q_7);
let _e570 = (*q_7)[1u];
(*q_7)[1u] = (_e570 - (_e524 * 0.592f));
local_25 = _e551;
local_26 = _e550;
local_27 = min(_e526, (length((_e554 - vec2<f32>(((_e524 * 0.0888f) * sin(((_e553 / _e550) * 3f))), _e553))) - (_e551 * (1f - ((0.45f * _e553) / _e550)))));
continue;
} else {
break;
}
continuing {
let _e577 = local_25;
phi_6907_ = _e577;
let _e580 = local_26;
phi_6906_ = _e580;
let _e583 = local_27;
phi_6905_ = _e583;
phi_6904_ = (_e528 + 1i);
}
}
let _e574 = local_24;
return _e574;
}
fn fiWall_f(p_9: ptr<function, vec2<f32>>, F: ptr<function, f32>, gp: ptr<function, vec2<f32>>) -> vec3<f32> {
var S_1: vec2<f32>;
var vp: vec2<f32>;
var e_2: vec2<f32>;
var fp: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: vec2<f32>;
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
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var ds: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: vec2<f32>;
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
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var b_2: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var phi_6908_: f32;
var phi_6910_: f32;
var phi_6920_: f32;
var phi_6911_: f32;
var phi_2449_: bool;
var phi_6912_: f32;
var phi_6913_: f32;
var phi_6914_: f32;
var phi_6921_: vec3<f32>;
var phi_6953_: vec3<f32>;
var phi_6940_: f32;
var phi_6941_: f32;
var phi_6946_: f32;
var phi_6954_: vec3<f32>;
var phi_6955_: vec3<f32>;
let _e546 = fiS;
S_1 = _e546;
let _e547 = (*p_9);
let _e548 = (_e547 - _e546);
let _e549 = fiL;
vp = vec2<f32>(-1.2f, -0.21f);
let _e550 = (*p_9);
e_2 = (_e550 - vec2<f32>(-1.2f, -0.21f));
let _e553 = e_2[0u];
let _e554 = max(_e553, 0.05f);
let _e557 = given.uOwn[6i];
let _e558 = (_e557 < 0f);
if _e558 {
phi_6908_ = mix((1.2f / _e554), (_e554 * 1.05f), max(-(_e557), 0f));
} else {
phi_6908_ = (1.2f / _e554);
}
let _e566 = phi_6908_;
phi_6910_ = _e554;
if _e558 {
phi_6910_ = mix(_e554, 0.95f, max(-(_e557), 0f));
}
let _e571 = phi_6910_;
let _e573 = e_2[1u];
let _e574 = (_e573 / _e571);
let _e575 = fiPx;
let _e576 = (_e575 / _e571);
let _e577 = (*gp);
let _e578 = (_e577 + vec2<f32>(-0.21f, 0.035f));
fp = _e578;
let _e580 = (*p_9)[1u];
let _e584 = (*p_9);
param_210 = _e584;
param_211 = clamp(((_e580 + 0.25f) * 1.3333334f), 0f, 1f);
let _e585 = fiSky_f((&param_210), (&param_211));
let _e599 = max(-(_e557), 0f);
let _e602 = max(_e557, 0f);
let _e604 = (((0.4f + (0.036f * smoothstep((_e576 * -1.5f), (_e576 * 1.5f), ((abs((fract((_e566 * 6.6666665f)) - 0.5f)) * 0.15f) - 0.032f)))) + (0.26f * _e599)) - (0.56f * _e602));
param_212 = vec2<f32>((_e566 * 7f), 2f);
let _e607 = noise_f((&param_212));
let _e609 = fiDry;
let _e612 = (-0.092f + ((0.012f * _e607) * (1f - _e609)));
param_213 = (_e604 - _e576);
param_214 = (_e604 + _e576);
param_215 = _e574;
let _e615 = fiDn_f((&param_213), (&param_214), (&param_215));
let _e616 = fiPx;
let _e618 = e_2[0u];
let _e621 = (_e615 * smoothstep(0.19f, (0.19f + _e616), (_e618 + _e599)));
phi_6920_ = 1f;
phi_6911_ = _e621;
if _e558 {
let _e623 = (*p_9)[0u];
let _e625 = (*p_9)[1u];
let _e628 = length(vec2<f32>((_e623 - 0.03f), (_e625 - 0.015f)));
let _e630 = fiPx;
param_216 = -(_e630);
let _e633 = fiPx;
param_217 = _e633;
param_218 = (0.27f - _e628);
let _e634 = fiDn_f((&param_216), (&param_217), (&param_218));
phi_6920_ = (_e628 - 0.27f);
phi_6911_ = (_e621 * mix(1f, _e634, _e599));
}
let _e638 = phi_6920_;
let _e640 = phi_6911_;
let _e641 = (_e640 > 0f);
phi_2449_ = _e641;
if _e641 {
phi_2449_ = (_e574 > (_e612 - (2f * _e576)));
}
let _e646 = phi_2449_;
phi_6953_ = _e585;
if _e646 {
let _e647 = (_e574 * 38.461536f);
let _e648 = floor(_e647);
let _e649 = fract(_e647);
param_219 = (_e648 + 3f);
let _e658 = hash11_f((&param_219));
let _e660 = (((_e566 * 13.333333f) + (0.5f * (_e648 - (floor((_e648 / 2f)) * 2f)))) + (0.2f * _e658));
let _e661 = floor(_e660);
let _e662 = (_e660 - _e661);
param_220 = 0.15f;
param_221 = 0.6f;
param_222 = (_e576 * 38.461536f);
let _e664 = fiDn_f((&param_220), (&param_221), (&param_222));
param_223 = vec2<f32>(_e661, _e648);
let _e666 = hash21_f((&param_223));
let _e667 = mix(0.5f, _e666, _e664);
param_224 = vec2<f32>((_e566 * 60f), (_e574 * 80f));
let _e671 = noise_f((&param_224));
let _e687 = (0.5f * _e671);
if _e558 {
let _e693 = S_1[0u];
let _e695 = vp[0u];
let _e698 = S_1[0u];
let _e699 = vp[0u];
phi_6912_ = mix((1.2f / (_e693 - _e695)), ((_e698 - _e699) * 1.05f), _e599);
} else {
let _e704 = S_1[0u];
let _e706 = vp[0u];
phi_6912_ = (1.2f / (_e704 - _e706));
}
let _e710 = phi_6912_;
let _e713 = S_1[1u];
let _e715 = vp[1u];
let _e718 = S_1[0u];
let _e720 = vp[0u];
let _e725 = vec2<f32>((_e566 - _e710), (_e574 - ((_e713 - _e715) / mix((_e718 - _e720), 0.95f, _e599))));
ds = _e725;
if _e558 {
let _e727 = fp[0u];
let _e729 = vp[0u];
let _e732 = fp[0u];
let _e734 = vp[0u];
phi_6913_ = mix((1.2f / ((_e727 + 0.02f) - _e729)), (((_e732 + 0.02f) - _e734) * 1.05f), _e599);
} else {
let _e739 = fp[0u];
let _e741 = vp[0u];
phi_6913_ = (1.2f / ((_e739 + 0.02f) - _e741));
}
let _e745 = phi_6913_;
param_225 = _e725;
param_226 = 38f;
let _e750 = fiFall_f((&param_225), (&param_226));
param_227 = _e725;
param_228 = 6f;
let _e752 = fiFall_f((&param_227), (&param_228));
let _e754 = (((1.25f * _e549) * _e750) * (_e752 + 0.1f));
let _e755 = (_e649 - 0.5f);
let _e757 = ds[1u];
let _e764 = (((_e755 * sign(-(_e757))) * smoothstep(0.25f, 0.5f, abs(_e755))) * _e664);
let _e765 = (*F);
param_229 = vec2<f32>((_e566 - _e745), (_e574 + 0.07f));
param_230 = 30f;
let _e767 = fiFall_f((&param_229), (&param_230));
let _e773 = (*p_9)[0u];
param_231 = _e773;
param_232 = (1f - ((_e574 + 0.09f) * 2f));
let _e774 = fiSound_f((&param_231), (&param_232));
let _e778 = given.uOwn[7i];
let _e783 = fiCold;
let _e787 = fiMoon;
let _e791 = fiWarm;
let _e798 = fiRed;
let _e804 = fiWarm;
let _e808 = given.uEnergy;
let _e817 = (((((_e783 * (1.2f + (0.7f * _e574))) * (1f + (0.8f * _e787))) + (((_e791 * _e754) * (1f + (1.6f * _e764))) * 0.9f)) + (((_e798 * 1.6f) * ((_e765 * 0.26f) * _e767)) * (1f - _e764))) + (((((_e774.xyz * (1f + (9f * max(_e778, 0f)))) * mix(vec3<f32>(1f, 1f, 1f), _e804, vec3<f32>(0.75f, 0.75f, 0.75f))) * (0.03f + (0.5f * _e808))) * (0.1f + (0.55f * _e667))) * (1f + _e764)));
let _e819 = fiHalf;
let _e823 = vp[0u];
let _e826 = (_e566 - (1.2f / (-(min(0.4f, (0.62f * _e819))) - _e823)));
if (_e574 < 0.075f) {
phi_6914_ = (abs(_e826) - 0.15f);
} else {
phi_6914_ = (length(vec2<f32>(_e826, (_e574 - 0.075f))) - 0.15f);
}
let _e835 = phi_6914_;
let _e837 = (_e835 + (9f * _e599));
let _e839 = (0.6f + _e687);
param_233 = (0.034f - _e576);
param_234 = (0.034f + _e576);
param_235 = _e837;
let _e843 = fiDn_f((&param_233), (&param_234), (&param_235));
param_236 = -(_e576);
param_237 = _e576;
param_238 = _e837;
let _e846 = fiDn_f((&param_236), (&param_237), (&param_238));
let _e848 = mix(mix((((mix(vec3<f32>(0.34f, 0.31f, 0.29f), vec3<f32>(0.52f, 0.46f, 0.4f), vec3(_e667)) * (0.55f + _e687)) * mix(0.35f, 1f, (1f - ((1f - smoothstep((0.0012f - _e576), (0.0012f + _e576), min((min(_e649, (1f - _e649)) * 0.026f), (min(_e662, (1f - _e662)) * 0.075f)))) * _e664)))) * _e817), ((vec3<f32>(0.42f, 0.38f, 0.33f) * _e817) * _e839), vec3(_e843)), vec3<f32>(0.0012f, 0.0012f, 0.0016f), vec3(_e846));
phi_6921_ = _e848;
if _e558 {
let _e849 = (*p_9)[1u];
let _e851 = (*p_9)[0u];
let _e855 = (atan2((_e849 - 0.015f), (_e851 + -0.029999f)) * 5.1f);
param_239 = floor(_e855);
let _e862 = hash11_f((&param_239));
param_240 = 0.485f;
param_241 = 0.495f;
param_242 = abs((fract(_e855) - 0.5f));
let _e866 = fiDn_f((&param_240), (&param_241), (&param_242));
let _e874 = fiPx;
let _e876 = fiPx;
param_243 = (0.052f - _e874);
param_244 = (0.052f + _e876);
param_245 = _e638;
let _e878 = fiDn_f((&param_243), (&param_244), (&param_245));
phi_6921_ = mix(_e848, (((((vec3<f32>(0.46f, 0.41f, 0.36f) * _e817) * _e839) * (0.75f + (0.4f * _e862))) * mix(0.35f, 1f, _e866)) * mix(0.4f, 1f, smoothstep(0f, 0.006f, abs((_e638 - 0.052f))))), vec3((_e599 * _e878)));
}
let _e883 = phi_6921_;
let _e884 = fiCold;
let _e886 = fiWarm;
let _e891 = fiDry;
let _e893 = (_e604 - 0.012f);
phi_6953_ = mix(_e585, mix(_e883, (vec3<f32>(0.5f, 0.55f, 0.6f) * ((_e884 * 4f) + ((_e886 * _e754) * 0.7f))), vec3(((1f - _e891) * smoothstep((_e893 - _e576), (_e893 + _e576), (_e574 + (0.006f * _e671)))))), vec3(_e640));
}
let _e905 = phi_6953_;
let _e906 = e_2[0u];
if (_e906 > 0f) {
phi_6940_ = (_e612 * _e571);
} else {
phi_6940_ = -0.002f;
}
let _e910 = phi_6940_;
let _e911 = (_e557 > 0f);
phi_6941_ = _e910;
if _e911 {
phi_6941_ = mix(_e910, -0.002f, _e602);
}
let _e914 = phi_6941_;
phi_6946_ = _e914;
if _e558 {
phi_6946_ = mix(_e914, select(_e914, -0.02f, ((_e638 < 0f) || (_e574 > 0.9f))), _e599);
}
let _e921 = phi_6946_;
let _e922 = e_2[1u];
param_246 = (_e922 - _e921);
let _e924 = fiIn_f((&param_246));
phi_6954_ = _e905;
if (_e924 > 0f) {
let _e926 = e_2[1u];
let _e928 = max(-(_e926), 0.006f);
let _e931 = (*p_9)[0u];
let _e935 = vec2<f32>(((_e931 * (0.1f / _e928)) * 5f), (0.90000004f / _e928));
param_247 = _e935;
let _e936 = noise_f((&param_247));
param_248 = ((_e935 * 3.3f) + vec2<f32>(5f, 5f));
let _e939 = noise_f((&param_248));
let _e942 = ((_e936 * 0.65f) + (_e939 * 0.35f));
let _e943 = (*p_9);
let _e945 = S_1[0u];
let _e947 = vp[1u];
let _e952 = (*p_9);
let _e955 = (((_e952 - _e578) - vec2<f32>(-0.01f, 0f)) * vec2<f32>(1f, 2.4f));
param_249 = ((_e943 - vec2<f32>(_e945, (_e921 + _e947))) * vec2<f32>(1f, 2.6f));
param_250 = 9f;
let _e956 = fiFall_f((&param_249), (&param_250));
let _e960 = fiBig;
let _e963 = (*F);
param_251 = (_e935 + vec2<f32>(0.25f, 0f));
let _e970 = noise_f((&param_251));
let _e972 = ((_e936 - _e970) * 2f);
let _e973 = fiDry;
let _e976 = fiWet;
let _e979 = fiCold;
let _e984 = fiWarm;
let _e991 = fiRed;
let _e994 = (0.3f + _e942);
let _e998 = (*p_9)[0u];
param_252 = _e998;
param_253 = 0.93f;
let _e999 = fiSound_f((&param_252), (&param_253));
let _e1001 = fiWarm;
let _e1005 = given.uOwn[7i];
let _e1014 = e_2[1u];
let _e1020 = (*p_9)[0u];
let _e1021 = S_1[0u];
let _e1026 = (((_e1020 - _e1021) * 2.2f) + (0.25f * (_e939 - 0.5f)));
let _e1027 = fiWet;
let _e1028 = fiWarm;
phi_6954_ = mix(_e905, (((mix(mix(vec3<f32>(0.75f, 0.82f, 0.95f), vec3<f32>(0.16f, 0.11f, 0.08f), vec3(_e973)), vec3<f32>(0.1f, 0.11f, 0.13f), vec3(_e976)) * (((((_e979 * 2.2f) * (0.75f + (0.5f * _e942))) + ((_e984 * ((_e549 * ((0.5f * _e956) + 0.06f)) + (0.2f * _e960))) * ((0.35f + (0.9f * _e942)) + _e972))) + (((_e991 * 2.2f) * ((_e963 * 0.1f) / (0.12f + (7f * dot(_e955, _e955))))) * (_e994 + _e972))) + (((_e999.xyz * _e1001) * (0.12f + (2f * max(_e1005, 0f)))) * _e994))) * (0.55f + (0.45f * smoothstep(0f, 0.06f, ((_e612 * _e571) - _e1014))))) + (((((_e1028 * _e1027) * _e549) * 1.7f) * exp((-(_e1026) * _e1026))) * smoothstep(0.25f, 0.8f, _e942))), vec3(_e924));
}
let _e1042 = phi_6954_;
phi_6955_ = _e1042;
if _e911 {
let _e1043 = (*p_9);
let _e1045 = S_1[0u];
b_2 = (_e1043 - vec2<f32>(_e1045, -0.3f));
let _e1049 = b_2[0u];
b_2[0u] = (_e1049 + 0.02f);
let _e1051 = b_2;
param_254 = (_e1051 * vec2<f32>(0.58823526f, 0.58823526f));
let _e1053 = fiTree_f((&param_254));
let _e1054 = (_e1053 * 1.7f);
param_255 = _e548;
param_256 = 14f;
let _e1055 = fiFall_f((&param_255), (&param_256));
param_257 = _e1054;
let _e1057 = fiIn_f((&param_257));
let _e1059 = b_2[1u];
let _e1063 = ((_e1057 * step(0f, _e1059)) * smoothstep(0.4f, 0.9f, _e602));
fiVeil = (1f - (0.9f * _e1063));
let _e1066 = fiCold;
let _e1069 = fiWarm;
phi_6955_ = mix(_e1042, ((vec3<f32>(0.002f, 0.002f, 0.002f) + (_e1066 * 0.2f)) + (((_e1069 * (_e549 * _e1055)) * 0.4f) * smoothstep(-0.006f, 0f, _e1054))), vec3(_e1063));
}
let _e1078 = phi_6955_;
let _e1080 = (*p_9)[0u];
let _e1083 = given.uTravel;
let _e1086 = (*p_9)[1u];
param_258 = vec2<f32>(((_e1080 * 2.6f) - (_e1083 * 0.1f)), (_e1086 * 4.5f));
let _e1089 = noise_f((&param_258));
let _e1090 = fiWarm;
param_259 = (_e548 - vec2<f32>(0f, 0.08f));
param_260 = 9f;
let _e1094 = fiFall_f((&param_259), (&param_260));
let _e1098 = given.uKind[1i];
let _e1101 = given.uPad;
let _e1103 = fiCold;
let _e1109 = (*p_9)[1u];
return (_e1078 + (((((((_e1090 * _e549) * 0.035f) * _e1094) + (((_e1098 * 0.006f) * _e1101) + (_e1103 * 0.1f))) * _e1089) * _e1089) * smoothstep(-0.4f, 0f, _e1109)));
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var gp_1: vec2<f32>;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var q_8: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec3<f32>;
var param_287: vec3<f32>;
var f_1: vec2<f32>;
var mo: vec2<f32>;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: vec2<f32>;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: f32;
var param_311: vec3<f32>;
var phi_7078_: vec2<f32>;
var phi_7079_: vec3<f32>;
var phi_7088_: vec3<f32>;
var phi_7080_: i32;
var phi_7081_: i32;
var phi_7085_: vec3<f32>;
var phi_7082_: i32;
var phi_7114_: f32;
var phi_7116_: f32;
var phi_7119_: f32;
var phi_7083_: f32;
var local_28: vec3<f32>;
var phi_7092_: vec3<f32>;
var phi_7090_: f32;
var phi_7089_: i32;
var local_29: f32;
var phi_7093_: vec3<f32>;
var phi_7098_: vec3<f32>;
var phi_7097_: vec3<f32>;
var phi_7094_: i32;
var phi_7095_: vec3<f32>;
var local_30: vec3<f32>;
var phi_7102_: vec3<f32>;
var phi_7101_: vec3<f32>;
var phi_7099_: i32;
var phi_6169_: bool;
var phi_7104_: f32;
var phi_7106_: f32;
var phi_7108_: f32;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: f32;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
let _e546 = given.uVar;
let _e547 = (_e546 < 0.5f);
let _e550 = given.uOwn[3i];
let _e552 = exp2((-0.6f * _e550));
let _e555 = given.uOwn[1i];
let _e560 = given.uHits;
let _e564 = clamp(((4f * _e560) * (1f - _e560)), 0f, 1f);
let _e567 = given.uRes[1u];
fiPx = ((0.75f / _e567) * _e552);
let _e570 = (*p_10);
(*p_10) = ((_e570 - vec2<f32>(0f, (select(-0.1f, -0.04f, _e547) * _e550))) * _e552);
let _e578 = given.uRes[0u];
fiHalf = max(((0.5f * _e578) / _e567), 0.2f);
let _e583 = given.uTime;
let _e584 = (_e583 * 0.42f);
fiT = (_e584 - (floor((_e584 / 977f)) * 977f));
let _e591 = given.uOwn[0i];
fiDusk = max(-(_e591), 0f);
fiMoon = max(_e591, 0f);
let _e597 = given.uOwn[5i];
fiDry = max(-(_e597), 0f);
fiWet = max(_e597, 0f);
let _e601 = vec3(max(-(_e555), 0f));
let _e603 = vec3(max(_e555, 0f));
let _e606 = given.uTone;
fiHot = (mix(mix(vec3<f32>(2.6f, 1.75f, 0.85f), vec3<f32>(1.5f, 2.6f, 1.5f), _e601), vec3<f32>(2.2f, 2.3f, 2.5f), _e603) * (0.7f + (0.6f * _e606)));
fiGold = mix(mix(vec3<f32>(1.7f, 0.66f, 0.14f), vec3<f32>(0.25f, 1.15f, 0.55f), _e601), vec3<f32>(1.1f, 1.15f, 1.35f), _e603);
fiRed = mix(mix(vec3<f32>(0.62f, 0.1f, 0.015f), vec3<f32>(0.03f, 0.3f, 0.22f), _e601), vec3<f32>(0.3f, 0.32f, 0.55f), _e603);
let _e614 = fiGold;
fiWarm = (_e614 * vec3<f32>(1f, 0.85f, 0.75f));
let _e617 = fiMoon;
let _e621 = fiDusk;
fiCold = (((vec3<f32>(0.01f, 0.016f, 0.03f) * (1f + (2.3f * _e617))) + (vec3<f32>(0.03f, 0.01f, 0.012f) * _e621)) * select(0.65f, 1f, _e547));
let _e627 = given.uOwn[7i];
let _e628 = (_e627 > 0f);
if _e628 {
let _e629 = fiCold;
fiCold = mix(_e629, vec3<f32>(0.34f, 0.37f, 0.4f), vec3(max(_e627, 0f)));
}
fiRise = ((0.25f * _e560) + (0.75f * _e564));
let _e637 = given.uCue;
fiBig = ((0.3f * _e637) + (0.7f * clamp(((4f * _e637) * (1f - _e637)), 0f, 1f)));
let _e650 = given.uDrone;
let _e654 = given.uMic;
let _e656 = (((0.22f + (0.04f * sin((_e583 * 0.7f)))) + (0.9f * _e650)) + (0.3f * _e654));
let _e657 = fiHalf;
let _e658 = min(_e657, 0.89f);
if _e547 {
let _e659 = fiHalf;
phi_7078_ = vec2<f32>(clamp((_e659 * 0.7f), 0.17f, 0.6f), -0.452f);
} else {
phi_7078_ = vec2<f32>(0.14f, -0.365f);
}
let _e664 = phi_7078_;
gp_1 = _e664;
if _e547 {
let _e666 = given.uLoop;
let _e673 = given.uOwn[2i];
let _e678 = given.uOwn[6i];
fiS = vec2<f32>((0.06f + (0.09f * sin((6.2831855f * _e666)))), ((0.1f + (0.13f * _e673)) + (0.16f * max(-(_e678), 0f))));
fiG = (0.62f * exp2((1.5f * _e673)));
let _e688 = given.uSpace;
fiFar = ((0.75f + (0.5f * _e688)) * exp2((0.35f * _e673)));
let _e695 = given.uEnergy;
let _e699 = given.uLevel;
let _e702 = given.uPhrase;
let _e706 = given.uHigh;
let _e712 = given.uOwn[4i];
fiAmp = clamp((((0.35f + (0.75f * _e695)) * (((0.55f * _e699) + (0.25f * _e702)) + (0.2f * _e706))) * (1f + (0.7f * _e712))), 0f, 1f);
let _e717 = fiAmp;
let _e719 = fiAmp;
let _e721 = fiAmp;
let _e724 = fiRise;
let _e727 = fiBig;
fiL = (((((0.08f * _e717) + ((0.5f * _e719) * _e721)) + (0.9f * _e724)) + (0.9f * _e727)) * (1f + (0.6f * _e712)));
let _e733 = (*p_10);
param_261 = _e733;
param_262 = _e656;
param_263 = _e664;
let _e734 = fiWall_f((&param_261), (&param_262), (&param_263));
phi_7079_ = _e734;
} else {
let _e736 = given.uLoop;
fiS = vec2<f32>((-0.06f + (0.1f * sin((6.2831855f * _e736)))), 0.13f);
fiG = 0.62f;
fiFar = 1f;
let _e743 = given.uEnergy;
let _e748 = given.uLevel;
let _e753 = given.uOwn[4i];
fiAmp = ((0.27f + (((0.3f + (0.6f * _e743)) * 0.45f) * _e748)) * (1f + (0.5f * _e753)));
let _e757 = fiAmp;
let _e764 = fiRise;
let _e767 = fiBig;
fiL = (((((0.12f + (0.6f * _e757)) + (0.3f * _e650)) + (0.2f * _e654)) + (0.7f * _e764)) + (0.9f * _e767));
let _e770 = (*p_10);
param_264 = _e770;
let _e771 = fiRoof_f((&param_264));
phi_7079_ = _e771;
}
let _e773 = phi_7079_;
phi_7088_ = _e773;
if _e628 {
phi_7088_ = vec3<f32>(0f, 0f, 0f);
}
let _e775 = phi_7088_;
let _e776 = (*p_10);
let _e777 = fiS;
let _e778 = (_e776 - _e777);
q_8 = _e778;
if _e547 {
if (_e637 > 0.004f) {
phi_7080_ = 6i;
} else {
phi_7080_ = select(3i, 4i, (_e560 > 0.004f));
}
let _e783 = phi_7080_;
phi_7081_ = _e783;
} else {
phi_7081_ = select(6i, 8i, (_e560 > 0.004f));
}
let _e787 = phi_7081_;
phi_7085_ = _e775;
phi_7082_ = select(6i, 0i, _e547);
loop {
let _e790 = phi_7085_;
let _e792 = phi_7082_;
local_28 = _e790;
if (_e792 < _e787) {
if ((_e792 == 4i) || (_e792 == 5i)) {
phi_7114_ = _e637;
} else {
phi_7114_ = _e560;
}
let _e798 = phi_7114_;
let _e799 = fiVeil;
let _e801 = table_0[_e792];
let _e804 = table_1[_e792];
let _e805 = fiFar;
if (_e792 < 3i) {
let _e811 = fiAmp;
if (_e792 < 2i) {
let _e814 = given.uKeys;
phi_7116_ = (0.7f * _e814);
} else {
phi_7116_ = 0f;
}
let _e817 = phi_7116_;
phi_7119_ = (_e811 + _e817);
} else {
phi_7119_ = 0f;
}
let _e820 = phi_7119_;
let _e825 = fiS[1u];
let _e829 = table_0[_e792][1u];
param_265 = (_e778 - _e801);
param_266 = (_e804 * _e805);
let _e831 = fiG;
param_267 = _e831;
param_268 = (3f + (9f * f32(_e792)));
param_269 = _e820;
param_270 = (1f - _e798);
param_271 = (0.9f * smoothstep(0f, 0.5f, _e798));
param_272 = ((-0.36f - _e825) - _e829);
let _e832 = fiSheet_f((&param_265), (&param_266), (&param_267), (&param_268), (&param_269), (&param_270), (&param_271), (&param_272));
local_32 = (_e790 + (_e832 * _e799));
continue;
} else {
break;
}
continuing {
let _e1256 = local_32;
phi_7085_ = _e1256;
phi_7082_ = (_e792 + 1i);
}
}
if _e547 {
let _e836 = fiAmp;
let _e838 = fiAmp;
phi_7083_ = ((0.35f * _e836) * _e838);
} else {
phi_7083_ = 0f;
}
let _e841 = phi_7083_;
let _e842 = fiVeil;
param_273 = _e778;
let _e843 = fiG;
param_274 = _e843;
let _e844 = fiStray_f((&param_273), (&param_274));
let _e845 = fiHot;
let _e851 = dot(_e778, _e778);
let _e857 = fiGold;
let _e858 = fiL;
let _e867 = local_28;
let _e868 = (_e867 + (((_e844 + ((_e845 * ((_e841 + (0.8f * _e560)) + (0.4f * _e637))) * (0.0003f / (_e851 + 0.00022f)))) * _e842) + (((_e857 * _e858) * select(0.0008f, 0.0022f, _e547)) / vec3((_e851 + 0.012f)))));
phi_7092_ = _e868;
if _e547 {
param_275 = 0.3f;
let _e869 = fiHeat_f((&param_275));
let _e873 = given.uKind[1i];
let _e876 = given.uPad;
let _e882 = (*p_10)[1u];
let _e885 = (*p_10)[0u];
param_276 = _e885;
param_277 = (0.5f - _e882);
let _e886 = fiSound_f((&param_276), (&param_277));
let _e891 = (*p_10);
param_278 = _e891;
param_279 = clamp(((0.14f + (0.6f * _e876)) + (0.4f * _e886.w)), 0f, 1f);
let _e892 = fiEmbers_f((&param_278), (&param_279));
let _e894 = (*p_10)[1u];
phi_7092_ = (_e868 + ((((_e869 * 0.7f) + ((_e873 * 0.25f) * _e876)) * _e892) * smoothstep(-0.44f, -0.3f, _e894)));
}
let _e899 = phi_7092_;
let _e901 = given.uTexture;
let _e906 = q_8[0u];
let _e908 = q_8[0u];
let _e911 = (((0.95f * _e901) + (0.3f * _e560)) * exp(((-1.8f * _e906) * _e908)));
phi_7090_ = 0f;
phi_7089_ = 0i;
loop {
let _e913 = phi_7090_;
let _e915 = phi_7089_;
local_29 = _e913;
if ((_e915 < 3i) && (_e911 > 0.003f)) {
let _e919 = f32(_e915);
let _e921 = (*p_10)[0u];
let _e923 = (*p_10)[1u];
param_280 = vec2<f32>(_e921, ((_e923 + 0.34f) + (0.053f * _e919)));
param_281 = (24f - (4f * _e919));
param_282 = (0.045f + (0.015f * _e919));
param_283 = (3f + (6f * _e919));
param_284 = _e911;
let _e934 = fiHops_f((&param_280), (&param_281), (&param_282), (&param_283), (&param_284));
local_33 = (_e913 + _e934);
continue;
} else {
break;
}
continuing {
let _e1266 = local_33;
phi_7090_ = _e1266;
phi_7089_ = (_e915 + 1i);
}
}
param_285 = 0.65f;
let _e937 = fiHeat_f((&param_285));
let _e940 = local_29;
let _e942 = (_e899 + ((_e937 * 1.2f) * _e940));
phi_7093_ = _e942;
if _e628 {
param_286 = _e773;
param_287 = _e942;
let _e943 = fiLay_f((&param_286), (&param_287));
phi_7093_ = _e943;
}
let _e945 = phi_7093_;
let _e946 = (*p_10);
let _e947 = (_e946 - _e664);
let _e948 = (_e947 - vec2<f32>(-0.21f, 0.035f));
f_1 = _e948;
let _e949 = (_e947 + vec2<f32>(0.22f, -0.013f));
mo = _e949;
phi_7098_ = _e945;
if _e547 {
param_288 = (_e948 * 70f);
let _e951 = noise_f((&param_288));
let _e953 = f_1[1u];
let _e956 = f_1[1u];
let _e958 = f_1[1u];
let _e962 = (0.004f * _e951);
let _e963 = (((0.048f - (0.14f * _e953)) - ((1.1f * _e956) * max(_e958, 0f))) + _e962);
let _e965 = f_1[0u];
let _e968 = clamp((-(_e965) / _e963), 0f, 1f);
let _e969 = f_1[0u];
let _e972 = f_1[1u];
let _e975 = f_1[1u];
param_289 = max((abs(_e969) - _e963), max((-0.05f - _e972), ((_e975 - 0.085f) + (0.002f * _e951))));
let _e981 = fiIn_f((&param_289));
let _e987 = mo[1u];
let _e990 = max(((length((_e949 * vec2<f32>(1f, 0.75f))) - 0.018f) + _e962), (-0.02f - _e987));
let _e991 = fiCold;
let _e993 = fiWarm;
let _e994 = fiL;
let _e1000 = fiRed;
let _e1003 = max(_e990, 0f);
let _e1012 = fiRed;
let _e1014 = fiGold;
let _e1018 = mo[1u];
param_290 = -0.003f;
param_291 = 0.003f;
param_292 = _e990;
let _e1030 = fiDn_f((&param_290), (&param_291), (&param_292));
let _e1035 = fiRed;
param_293 = _e949;
param_294 = 900f;
let _e1038 = fiFall_f((&param_293), (&param_294));
let _e1040 = fiGold;
param_295 = (_e947 - vec2<f32>(-0.21f, 0.127f));
param_296 = 4000f;
let _e1044 = fiFall_f((&param_295), (&param_296));
phi_7098_ = (mix(_e945, mix(((_e991 * 0.2f) + ((((_e993 * _e994) * (0.02f + ((0.1f * _e968) * _e968))) + (((_e1000 * _e656) * 0.35f) * exp((_e1003 * -70f)))) * (0.35f + _e951))), ((mix((_e1012 * 1.1f), (_e1014 * 1.3f), vec3(clamp((((_e656 * 0.7f) - 0.25f) - (_e1018 * 12f)), 0f, 1f))) * (0.6f + (0.6f * _e951))) * (0.4f + (0.9f * _e656))), vec3(_e1030)), vec3(_e981)) + ((((_e1035 * _e656) * 0.05f) * _e1038) + (((_e1040 * _e656) * 0.1f) * _e1044)));
}
let _e1049 = phi_7098_;
phi_7097_ = _e1049;
phi_7094_ = 0i;
loop {
let _e1051 = phi_7097_;
let _e1053 = phi_7094_;
local_30 = _e1051;
if ((_e1053 < 3i) && _e547) {
let _e1056 = f32(_e1053);
let _e1060 = ((_e583 / (6f + _e1056)) + (0.35f * _e1056));
let _e1061 = fract(_e1060);
let _e1062 = floor(_e1060);
param_297 = ((_e1062 - (floor((_e1062 / 977f)) * 977f)) + (7f * _e1056));
let _e1069 = hash11_f((&param_297));
let _e1086 = length(((_e948 - vec2<f32>(((((_e1069 - 0.6f) * 0.3f) * _e1061) + (0.012f * sin(((_e1061 * 11f) + (9f * _e1069))))), (0.095f + ((0.18f + (0.2f * _e1069)) * _e1061)))) * vec2<f32>(1f, 0.6f)));
param_298 = (0.9f - (0.6f * _e1061));
let _e1089 = fiHeat_f((&param_298));
param_299 = _e1086;
param_300 = 0.0013f;
let _e1094 = fiDot_f((&param_299), (&param_300));
local_34 = (_e1051 + ((_e1089 * sin((3.1415927f * sqrt(_e1061)))) * ((1.2f * _e1094) + (0.15f * exp((_e1086 * -200f))))));
continue;
} else {
break;
}
continuing {
let _e1273 = local_34;
phi_7097_ = _e1273;
phi_7094_ = (_e1053 + 1i);
}
}
let _e1104 = select(0.62f, 1f, _e547);
let _e1105 = (*p_10);
param_301 = ((_e1105 - _e664) / vec2(_e1104));
param_302 = _e564;
let _e1109 = fiThrower_f((&param_301), (&param_302));
let _e1110 = (_e1109 * _e1104);
let _e1111 = fiWarm;
let _e1112 = fiL;
if _e547 {
let _e1115 = fiRed;
phi_7095_ = ((_e1115 * _e656) * 0.1f);
} else {
phi_7095_ = vec3<f32>(0f, 0f, 0f);
}
let _e1119 = phi_7095_;
let _e1124 = (*p_10)[0u];
let _e1126 = gp_1[0u];
param_303 = -0.03f;
param_304 = 0.02f;
param_305 = (_e1124 - _e1126);
let _e1128 = fiDn_f((&param_303), (&param_304), (&param_305));
param_306 = _e1110;
let _e1131 = fiIn_f((&param_306));
let _e1134 = local_30;
let _e1135 = mix(_e1134, (vec3<f32>(0.0021f, 0.0021f, 0.0021f) + (((((_e1111 * _e1112) * 0.06f) + _e1119) * smoothstep(-0.005f, 0f, _e1110)) * _e1128)), vec3(_e1131));
let _e1136 = (*p_10)[0u];
let _e1138 = (0.415f + (0.03f * _e1136));
let _e1140 = (*p_10)[1u];
let _e1143 = (abs((_e1140 - _e1138)) - 0.018f);
let _e1144 = !(_e547);
phi_7102_ = _e1135;
if _e1144 {
let _e1145 = fiWarm;
let _e1146 = fiL;
let _e1151 = (*p_10)[1u];
param_307 = _e1143;
let _e1155 = fiIn_f((&param_307));
let _e1158 = given.uOwn[6i];
phi_7102_ = mix(_e1135, (vec3<f32>(0.0016f, 0.0016f, 0.0016f) + ((((_e1145 * _e1146) * 0.03f) * smoothstep(-0.008f, 0f, _e1143)) * step(_e1151, _e1138))), vec3((_e1155 * (1f - abs(_e1158)))));
}
let _e1165 = phi_7102_;
phi_7101_ = _e1165;
phi_7099_ = 0i;
loop {
let _e1167 = phi_7101_;
let _e1169 = phi_7099_;
local_31 = _e1167;
let _e1171 = ((_e1169 < 2i) && _e1144);
phi_6169_ = _e1171;
if _e1171 {
let _e1174 = given.uOwn[6i];
phi_6169_ = (_e1174 < 0.99f);
}
let _e1177 = phi_6169_;
if _e1177 {
let _e1178 = (_e1169 == 0i);
if _e1178 {
let _e1179 = (*p_10)[0u];
let _e1182 = (*p_10)[1u];
phi_7104_ = ((_e1179 + (0.7f * _e658)) - (0.02f * _e1182));
} else {
let _e1185 = (*p_10)[0u];
let _e1188 = (*p_10)[1u];
phi_7104_ = ((_e1185 - (0.6f * _e658)) - (0.03f * _e1188));
}
let _e1192 = phi_7104_;
let _e1194 = (*p_10)[1u];
param_308 = vec2<f32>((_e1192 * 160f), (_e1194 * 9f));
let _e1197 = noise_f((&param_308));
let _e1202 = given.uOwn[6i];
let _e1208 = ((abs(_e1192) - (select(0.026f, 0.042f, _e1178) * (1f - max(_e1202, 0f)))) - (0.003f * _e1197));
phi_7106_ = _e1208;
if (_e1202 < 0f) {
let _e1212 = (*p_10)[1u];
let _e1214 = (*p_10)[1u];
let _e1217 = (*p_10)[1u];
param_309 = vec2<f32>((_e1217 * 9f), (f32(_e1169) * 5f));
let _e1222 = noise_f((&param_309));
phi_7106_ = (_e1208 - (max(-(_e1202), 0f) * ((0.02f + ((0.22f * _e1212) * _e1214)) + (0.03f * _e1222))));
}
let _e1228 = phi_7106_;
if _e1178 {
phi_7108_ = _e1192;
} else {
phi_7108_ = -(_e1192);
}
let _e1232 = phi_7108_;
let _e1235 = fiWarm;
let _e1236 = fiL;
param_310 = _e1228;
let _e1242 = fiIn_f((&param_310));
local_35 = mix(_e1167, (vec3<f32>(0.0016f, 0.0013f, 0.0013f) + ((((_e1235 * _e1236) * (smoothstep(-0.014f, 0f, _e1228) * smoothstep(0f, 0.01f, _e1232))) * _e1197) * 0.14f)), vec3(_e1242));
continue;
} else {
break;
}
continuing {
let _e1280 = local_35;
phi_7101_ = _e1280;
phi_7099_ = (_e1169 + 1i);
}
}
let _e1247 = local_31;
param_311 = _e1247;
let _e1248 = screenOf_f((&param_311));
return _e1248;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_312: f32;
var phi_7123_: f32;
let _e490 = given.uStand[0u];
param_312 = _e490;
let _e491 = rot_f((&param_312));
let _e492 = (*p_11);
(*p_11) = (_e491 * _e492);
let _e496 = given.uBend[0u];
if (_e496 > 1.5f) {
let _e498 = (6.2831855f / _e496);
let _e499 = (*p_11);
let _e500 = length(_e499);
if (_e500 > 0.00001f) {
let _e503 = (*p_11)[1u];
let _e505 = (*p_11)[0u];
phi_7123_ = atan2(_e503, _e505);
} else {
phi_7123_ = 0f;
}
let _e508 = phi_7123_;
let _e515 = abs(((_e508 - (floor((_e508 / _e498)) * _e498)) - (3.1415927f / _e496)));
(*p_11) = (vec2<f32>(cos(_e515), sin(_e515)) * _e500);
}
let _e522 = given.uBend[1u];
let _e524 = (*p_11);
let _e525 = (*p_11);
let _e530 = (*p_11);
(*p_11) = (_e530 * max(0.2f, (1f + ((0.55f * _e522) * dot(_e524, _e525)))));
let _e534 = given.uBend[2u];
let _e537 = (*p_11)[1u];
let _e540 = given.uTime;
let _e544 = (*p_11)[1u];
let _e552 = (*p_11)[0u];
let _e557 = (*p_11)[0u];
let _e566 = (*p_11);
(*p_11) = (_e566 + (vec2<f32>((sin(((_e537 * 9f) + (_e540 * 0.53f))) + (0.6f * sin(((_e544 * 21f) - (_e540 * 0.71f))))), (sin(((_e552 * 8f) - (_e540 * 0.47f))) + (0.6f * sin(((_e557 * 19f) + (_e540 * 0.67f)))))) * (0.02f * _e534)));
let _e568 = (*p_11);
let _e571 = given.uStand[3u];
let _e575 = given.uStand;
return ((_e568 / vec2(_e571)) + _e575.yz);
}
fn main_1() {
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: vec3<f32>;
var param_316: vec2<f32>;
var param_317: vec3<f32>;
var param_318: f32;
var param_319: vec3<f32>;
var param_320: vec2<f32>;
var phi_6874_: vec2<f32>;
var phi_6875_: vec3<f32>;
fiVeil = 1f;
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
phi_6874_ = _e518;
if _e521 {
param_313 = _e518;
let _e522 = worldStand_f((&param_313));
phi_6874_ = _e522;
}
let _e524 = phi_6874_;
param_314 = _e524;
let _e525 = render_f((&param_314));
let _e526 = max(_e525, vec3<f32>(0f, 0f, 0f));
phi_6875_ = _e526;
if _e521 {
param_315 = _e526;
param_316 = _e513;
let _e527 = worldColour_f((&param_315), (&param_316));
phi_6875_ = _e527;
}
let _e529 = phi_6875_;
param_317 = _e529;
let _e531 = given.uHue;
param_318 = _e531;
let _e532 = hueShift_f((&param_317), (&param_318));
param_319 = _e532;
let _e533 = grade_f((&param_319));
let _e535 = given.uTime;
param_320 = (_e507 + vec2((fract(_e535) * 91.7f)));
let _e540 = hash21_f((&param_320));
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
