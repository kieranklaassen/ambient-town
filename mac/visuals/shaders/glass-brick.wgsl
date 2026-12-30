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
var<private> gbE: f32;
var<private> gbMid: f32;
var<private> gbCount: f32;
var<private> gbWide: vec2<f32>;
var<private> gbHit: vec2<f32>;
var<private> gbCue: vec2<f32>;
var<private> gbA: f32;
var<private> gbPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e482 = (*p);
(*p) = fract((_e482 * vec2<f32>(105.354f, 406.228f)));
let _e485 = (*p);
let _e486 = (*p);
let _e489 = (*p);
(*p) = (_e489 + vec2(dot(_e485, (_e486 + vec2<f32>(47.04f, 47.04f)))));
let _e493 = (*p)[0u];
let _e495 = (*p)[1u];
return fract((_e493 * _e495));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e482 = (*c);
let _e490 = (*c)[2u];
let _e494 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e482.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e494)) * _e490);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e484 = (*c_1);
let _e489 = (*c_1);
let _e495 = (*c_1)[2u];
let _e497 = (*c_1)[1u];
let _e500 = mix(vec4<f32>(_e484.z, _e484.y, -1f, 0.6666667f), vec4<f32>(_e489.y, _e489.z, 0f, -0.33333334f), vec4(step(_e495, _e497)));
q = _e500;
let _e503 = (*c_1)[0u];
let _e508 = (*c_1)[0u];
let _e513 = q[0u];
let _e514 = (*c_1)[0u];
r = mix(vec4<f32>(_e500.x, _e500.y, _e500.w, _e503), vec4<f32>(_e508, _e500.y, _e500.z, _e500.x), vec4(step(_e513, _e514)));
let _e519 = r[0u];
let _e521 = r[3u];
let _e523 = r[1u];
let _e525 = (_e519 - min(_e521, _e523));
let _e527 = r[2u];
let _e528 = r[3u];
let _e529 = r[1u];
let _e536 = r[0u];
let _e539 = r[0u];
return vec3<f32>(abs((_e527 + ((_e528 - _e529) / ((6f * _e525) + 0.000001f)))), (_e525 / (_e536 + 0.000001f)), _e539);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5985_: bool;
let _e486 = given.uCalm;
let _e487 = (_e486 <= 0f);
phi_5985_ = _e487;
if _e487 {
let _e489 = given.uPull;
phi_5985_ = (_e489 <= 0f);
}
let _e492 = phi_5985_;
if _e492 {
let _e493 = (*c_2);
return _e493;
}
let _e494 = (*c_2);
param = _e494;
let _e495 = gradeToHsv_f((&param));
h = _e495;
let _e497 = given.uArcMid;
let _e499 = given.uArcWide;
let _e501 = h[0u];
let _e509 = h[1u];
let _e512 = h[2u];
param_1 = vec3<f32>(fract((_e497 + (_e499 * sin((6.2831855f * (_e501 - 0.32f)))))), (_e509 * 0.9f), _e512);
let _e514 = gradeToRgb_f((&param_1));
let _e515 = (*c_2);
let _e517 = given.uPull;
(*c_2) = mix(_e515, _e514, vec3(_e517));
let _e520 = (*c_2);
let _e522 = (*c_2);
(*c_2) = mix(_e522, vec3(dot(_e520, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e486));
let _e526 = min(_e486, 0.5f);
let _e527 = (*c_2);
return ((_e527 * (1f - (0.2f * _e526))) + vec3((0.024f * _e526)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e483 = (*turn);
let _e484 = (_e483 * 6.2831855f);
let _e485 = cos(_e484);
let _e486 = (*c_3);
let _e488 = (*c_3);
let _e493 = (*c_3);
return (((_e486 * _e485) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e488) * sin(_e484))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e493)) * (1f - _e485)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e482 = (*c_4);
return dot(_e482, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6293_: f32;
var phi_6294_: vec3<f32>;
var phi_6295_: f32;
let _e486 = (*c_5);
let _e490 = given.uTouch[0u];
(*c_5) = (min(_e486, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e490)));
let _e494 = (*c_5);
let _e497 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e494, vec3((1f + (select(1.1f, 0.7f, (_e497 < 0f)) * _e497)))), vec3<f32>(0f, 0f, 0f));
let _e505 = (*c_5);
param_2 = _e505;
let _e506 = worldLight_f((&param_2));
let _e509 = given.uTouch[3u];
phi_6293_ = _e506;
if (_e509 > 0f) {
let _e511 = (*c_5);
(*c_5) = max((_e511 + vec3((_e509 * (1f - (2f * min(_e506, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e519 = (*c_5);
param_3 = _e519;
let _e520 = worldLight_f((&param_3));
phi_6293_ = _e520;
}
let _e522 = phi_6293_;
let _e524 = given.uToned;
if (_e524 > 0f) {
let _e526 = clamp(_e522, 0f, 1f);
if (_e526 < 0.5f) {
let _e530 = given.uTones[0i];
let _e533 = given.uTones[1i];
phi_6294_ = mix(_e530, _e533, vec3(smoothstep(0f, 0.5f, _e526)));
} else {
let _e539 = given.uTones[1i];
let _e542 = given.uTones[2i];
phi_6294_ = mix(_e539, _e542, vec3(smoothstep(0.5f, 1f, _e526)));
}
let _e547 = phi_6294_;
let _e548 = (*c_5);
(*c_5) = mix(_e548, _e547, vec3(_e524));
}
let _e551 = (*c_5);
param_4 = _e551;
let _e552 = worldLight_f((&param_4));
let _e554 = (*c_5);
let _e557 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e552), _e554, vec3((1f + (select(1.2f, 1f, (_e557 < 0f)) * _e557)))), vec3<f32>(0f, 0f, 0f));
let _e567 = given.uMist[3u];
if (_e567 > 0f) {
let _e570 = (*p_1)[1u];
let _e572 = clamp((0.5f + _e570), 0f, 1f);
let _e574 = given.uMistFrom;
if (_e574 < 0f) {
phi_6295_ = mix(1f, (1f - _e572), -(_e574));
} else {
phi_6295_ = mix(1f, _e572, _e574);
}
let _e581 = phi_6295_;
let _e582 = (*c_5);
let _e584 = given.uMist;
(*c_5) = mix(_e582, _e584.xyz, vec3(clamp((_e567 * mix(1f, (1.4f * _e581), abs(_e574))), 0f, 1f)));
}
let _e593 = (*c_5);
let _e595 = given.uEdge;
let _e596 = (*p_1);
return (_e593 * (1f - (_e595 * smoothstep(0.3f, 1.05f, length((_e596 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e482 = (*light);
(*light) = max(_e482, vec3<f32>(0f, 0f, 0f));
let _e484 = (*light);
let _e485 = (*light);
let _e489 = (*light);
(*light) = ((_e484 * (vec3<f32>(1f, 1f, 1f) + (_e485 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e489));
let _e492 = (*light);
return pow(_e492, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn gbDeep_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e483 = (*c_6);
let _e484 = (*c_6);
(*c_6) = (_e484 * _e483);
let _e486 = (*c_6);
let _e489 = (*c_6);
let _e490 = (*k);
return max(mix(vec3(dot(_e486, vec3<f32>(0.3f, 0.59f, 0.11f))), _e489, vec3(_e490)), vec3<f32>(0f, 0f, 0f));
}
fn gbBell_f(x: ptr<function, f32>) -> f32 {
let _e482 = (*x);
let _e484 = (*x);
return exp((-(_e482) * _e484));
}
fn gbS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e484 = (*x_1);
let _e485 = (*a);
let _e487 = (*b);
let _e488 = (*a);
(*x_1) = clamp(((_e484 - _e485) / (_e487 - _e488)), 0f, 1f);
let _e492 = (*x_1);
let _e493 = (*x_1);
let _e495 = (*x_1);
return ((_e492 * _e493) * (3f - (2f * _e495)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e482 = (*a_1);
let _e483 = cos(_e482);
let _e484 = (*a_1);
let _e485 = sin(_e484);
return mat2x2<f32>(vec2<f32>(_e483, -(_e485)), vec2<f32>(_e485, _e483));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e482 = (*n);
return fract((sin((_e482 * 127.1f)) * 43758.547f));
}
fn gbPlant_f(p_2: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: f32;
var o: vec2<f32>;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_6281_: f32;
var phi_6282_: i32;
var phi_6283_: f32;
var phi_6284_: f32;
let _e501 = given.uVar;
let _e502 = (_e501 < 0.5f);
if _e502 {
let _e505 = given.uOwn[0i];
phi_6281_ = ((1f - (0.6f * clamp(-(_e505), 0f, 1f))) - (0.88f * clamp(_e505, 0f, 1f)));
} else {
phi_6281_ = 0.1f;
}
let _e514 = phi_6281_;
phi_6282_ = 0i;
loop {
let _e516 = phi_6282_;
if (_e516 < 8i) {
let _e518 = f32(_e516);
let _e520 = select(0f, 1f, (_e518 < 3f));
param_5 = (_e518 + 2f);
let _e522 = hash11_f((&param_5));
let _e523 = (*p_2);
let _e524 = (_e520 > 0.5f);
if _e524 {
let _e525 = gbA;
phi_6283_ = (_e525 - 0.05f);
} else {
let _e527 = gbA;
phi_6283_ = (0.1f - _e527);
}
let _e531 = phi_6283_;
o = (_e523 - vec2<f32>(_e531, -0.62f));
if _e524 {
let _e535 = o[0u];
o[0u] = -(_e535);
}
if _e524 {
phi_6284_ = (0.75f + (0.3f * _e518));
} else {
phi_6284_ = (0.35f + (0.27f * (_e518 - 3f)));
}
let _e543 = phi_6284_;
let _e546 = given.uOwn[7i];
let _e552 = (max(_e546, 0f) * ((0.8f + (0.4f * _e522)) - (0.2f * _e520)));
let _e554 = given.uTime;
let _e564 = given.uLow;
param_6 = ((_e543 + (0.02f * sin(((_e554 * (0.17f + (0.05f * _e522))) + (_e518 * 2f))))) + (0.03f * _e564));
let _e567 = rot_f((&param_6));
let _e568 = o;
o = (_e567 * _e568);
let _e571 = o[0u];
let _e572 = (_e571 / _e552);
let _e574 = o[1u];
let _e582 = ((_e574 + ((((0.16f + (0.2f * _e522)) * _e572) * _e572) * _e552)) - (0.05f * _e572));
if ((_e572 < 0f) || (_e572 > 1f)) {
continue;
}
let _e588 = clamp(((_e572 - 0.22f) * 1.2820513f), 0f, 1f);
let _e600 = abs(_e582);
let _e607 = ((_e600 - (((((0.17f * sqrt(max(_e588, 0.0001f))) * (1f - (_e588 * _e588))) * _e552) * (0.8f + (0.3f * _e522))) + 0.006f)) + ((0.008f * sin(((_e572 * 40f) + _e518))) * _e588));
param_7 = 0.004f;
param_8 = -0.004f;
param_9 = _e607;
let _e608 = gbS_f((&param_7), (&param_8), (&param_9));
param_10 = (sin(((_e572 * 26f) - (_e600 * 30f))) * 2.4f);
let _e614 = gbBell_f((&param_10));
let _e616 = select(0.62f, 1f, (_e582 > 0f));
let _e628 = given.uKind[1i];
param_11 = _e628;
param_12 = 0.9f;
let _e629 = gbDeep_f((&param_11), (&param_12));
let _e632 = given.uPad;
let _e635 = (*col);
param_13 = (_e607 * 166.66667f);
let _e644 = gbBell_f((&param_13));
param_14 = 0f;
param_15 = 0.5f;
param_16 = _e572;
let _e648 = gbS_f((&param_14), (&param_15), (&param_16));
let _e651 = (((((((mix(vec3<f32>(0.035f, 0.12f, 0.035f), vec3<f32>(0.09f, 0.17f, 0.04f), vec3(_e522)) * ((_e514 * 0.9f) + 0.05f)) * _e616) * (0.75f + (0.35f * _e614))) + ((_e629 * 0.03f) * _e632)) + ((_e635 * select(0.02f, 0.1f, _e502)) * _e616)) + (((vec3<f32>(0.9f, 1f, 0.7f) * ((_e514 * 0.22f) + 0.015f)) * _e644) * _e616)) * (0.55f + (0.45f * _e648)));
param_17 = (_e582 * 166.66667f);
let _e654 = gbBell_f((&param_17));
let _e657 = (*col);
param_18 = 0.05f;
param_19 = -0.02f;
param_20 = (_e607 - 0.02f);
let _e659 = gbS_f((&param_18), (&param_19), (&param_20));
(*col) = mix((_e657 * (1f - ((0.35f * _e659) * (1f - _e608)))), mix(_e651, (_e651 * 1.5f), vec3(_e654)), vec3(_e608));
continue;
} else {
break;
}
continuing {
phi_6282_ = (_e516 + 1i);
}
}
let _e668 = (*col);
return _e668;
}
fn gbDisc_f(d: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
let _e490 = (*d);
let _e491 = length(_e490);
let _e492 = (*r_1);
let _e493 = (*e);
let _e495 = (*r_1);
let _e496 = (*e);
param_21 = (_e492 + _e493);
param_22 = (_e495 - _e496);
param_23 = _e491;
let _e498 = gbS_f((&param_21), (&param_22), (&param_23));
let _e499 = (*r_1);
param_24 = (0.1f * _e499);
let _e501 = (*r_1);
param_25 = _e501;
param_26 = _e491;
let _e502 = gbS_f((&param_24), (&param_25), (&param_26));
return (_e498 * (0.6f + (0.55f * _e502)));
}
fn gbLevel_f(i: ptr<function, i32>) -> f32 {
var phi_6157_: f32;
var phi_6158_: f32;
var phi_6159_: f32;
var phi_6160_: f32;
let _e482 = (*i);
if (_e482 == 0i) {
let _e485 = given.uDrone;
phi_6160_ = _e485;
} else {
let _e486 = (*i);
if (_e486 == 1i) {
let _e489 = given.uPad;
phi_6159_ = _e489;
} else {
let _e490 = (*i);
if (_e490 == 2i) {
let _e493 = given.uTexture;
phi_6158_ = _e493;
} else {
let _e494 = (*i);
if (_e494 == 3i) {
let _e497 = given.uPhrase;
phi_6157_ = _e497;
} else {
let _e499 = given.uHits;
phi_6157_ = _e499;
}
let _e501 = phi_6157_;
phi_6158_ = _e501;
}
let _e503 = phi_6158_;
phi_6159_ = _e503;
}
let _e505 = phi_6159_;
phi_6160_ = _e505;
}
let _e507 = phi_6160_;
return _e507;
}
fn gbBar_f(d_1: ptr<function, vec2<f32>>, h_1: ptr<function, vec2<f32>>, e_1: ptr<function, f32>) -> f32 {
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e490 = (*d_1);
let _e492 = (*h_1);
(*d_1) = (abs(_e490) - _e492);
let _e494 = (*e_1);
let _e496 = (*e_1);
param_27 = _e496;
param_28 = -(_e494);
let _e498 = (*d_1)[0u];
param_29 = _e498;
let _e499 = gbS_f((&param_27), (&param_28), (&param_29));
let _e500 = (*e_1);
let _e502 = (*e_1);
param_30 = _e502;
param_31 = -(_e500);
let _e504 = (*d_1)[1u];
param_32 = _e504;
let _e505 = gbS_f((&param_30), (&param_31), (&param_32));
return (_e499 * _e505);
}
fn gbStreet_f(s: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var q_1: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: i32;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var phi_6164_: vec3<f32>;
var phi_6163_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e526 = given.uOwn[0i];
let _e532 = given.uOwn[4i];
param_33 = -0.1f;
param_34 = 0.7f;
let _e536 = (*s)[1u];
param_35 = _e536;
let _e537 = gbS_f((&param_33), (&param_34), (&param_35));
param_36 = 0f;
param_37 = 0.8f;
let _e540 = (*s)[1u];
param_38 = _e540;
let _e541 = gbS_f((&param_36), (&param_37), (&param_38));
param_39 = 0f;
param_40 = 0.7f;
let _e547 = (*s)[1u];
param_41 = _e547;
let _e548 = gbS_f((&param_39), (&param_40), (&param_41));
param_42 = -0.17f;
param_43 = -0.25f;
let _e554 = (*s)[1u];
param_44 = _e554;
let _e555 = gbS_f((&param_42), (&param_43), (&param_44));
let _e556 = mix(1f, 0.5f, _e555);
let _e558 = (*s)[0u];
let _e559 = (*s)[1u];
let _e561 = (*s)[1u];
let _e569 = vec2<f32>(_e558, ((sqrt((((_e559 + 0.21f) * (_e561 + 0.21f)) + 0.0004f)) - 0.21f) * mix(1f, 0.6f, _e555)));
q_1 = _e569;
let _e570 = (*s)[1u];
let _e572 = (*s)[0u];
param_45 = 0.1f;
param_46 = -0.1f;
param_47 = ((_e570 - 0.36f) - (0.1f * sin((_e572 * 3f))));
let _e577 = gbS_f((&param_45), (&param_46), (&param_47));
let _e584 = (*s)[0u];
let _e586 = ((_e584 * 1.15f) + 0.3f);
param_48 = (floor(_e586) + 7f);
let _e589 = hash11_f((&param_48));
let _e601 = q_1[1u];
param_49 = vec2<f32>((fract(_e586) - 0.5f), (_e601 + 0.02f));
param_50 = vec2<f32>(0.26f, 0.06f);
param_51 = 0.12f;
let _e604 = gbBar_f((&param_49), (&param_50), (&param_51));
param_52 = 0f;
param_53 = 0.3f;
param_54 = (((0.5f + (0.5f * _e532)) * 1.3f) - (fract((_e589 * 13f)) * 0.9f));
let _e611 = gbS_f((&param_52), (&param_53), (&param_54));
phi_6164_ = ((mix(mix(mix(vec3<f32>(0.02f, 0.035f, 0.085f), vec3<f32>(0.016f, 0.05f, 0.14f), vec3(_e537)), mix(vec3<f32>(0.9f, 0.6f, 0.42f), vec3<f32>(0.16f, 0.32f, 0.6f), vec3(_e541)), vec3((0.75f * clamp(-(_e526), 0f, 1f)))), mix(vec3<f32>(1.1f, 0.16f, 0.04f), vec3<f32>(0.18f, 0.03f, 0.16f), vec3(_e548)), vec3((0.8f * clamp(_e526, 0f, 1f)))) * (1f - ((0.72f * _e577) * (1f - (0.5f * _e555))))) + ((((mix(vec3<f32>(1f, 0.5f, 0.16f), mix(vec3<f32>(0.15f, 0.7f, 0.75f), vec3<f32>(0.95f, 0.2f, 0.25f), vec3(step(0.5f, fract((_e589 * 7f))))), vec3(step(0.55f, _e589))) * _e604) * _e611) * 0.55f) * _e556));
phi_6163_ = 0i;
loop {
let _e617 = phi_6164_;
let _e619 = phi_6163_;
local = _e617;
if (_e619 < 5i) {
let _e621 = f32(_e619);
param_55 = _e619;
let _e622 = gbLevel_f((&param_55));
let _e623 = gbE;
let _e626 = clamp(((_e622 * _e623) * 1.2f), 0f, 1f);
let _e630 = given.uTime;
let _e644 = given.uKind[_e619];
param_56 = (_e644 + vec3<f32>(0.07f, 0.07f, 0.07f));
param_57 = 0.85f;
let _e646 = gbDeep_f((&param_56), (&param_57));
let _e651 = given.uSpace;
param_58 = (_e569 - vec2<f32>(((-1.3f + (0.66f * _e621)) + (0.2f * sin(((_e630 * 0.037f) + (_e621 * 2f))))), (0.17f + (0.15f * sin((_e621 * 2.3f))))));
param_59 = (0.09f + (0.04f * _e626));
param_60 = (0.06f + (0.05f * _e651));
let _e654 = gbDisc_f((&param_58), (&param_59), (&param_60));
local_1 = (_e617 + (((_e646 * _e654) * (0.14f + (1.35f * _e626))) * _e556));
continue;
} else {
break;
}
continuing {
let _e731 = local_1;
phi_6164_ = _e731;
phi_6163_ = (_e619 + 1i);
}
}
let _e662 = (*s)[0u];
let _e666 = (*s)[0u];
param_61 = (floor(((_e666 * 1.9f) + 0.1f)) + 3f);
let _e671 = hash11_f((&param_61));
let _e678 = (*s)[1u];
param_62 = vec2<f32>((fract(((_e662 * 1.9f) + 0.1f)) - 0.5f), (_e678 - 0.5f));
param_63 = vec2<f32>(0.24f, 0.05f);
param_64 = 0.1f;
let _e681 = gbBar_f((&param_62), (&param_63), (&param_64));
let _e685 = local;
let _e688 = given.uTime;
let _e693 = (*s)[0u];
let _e694 = (_e693 + ((fract((_e688 * 0.010309278f)) * 11f) - 5.5f));
let _e695 = q_1[1u];
param_65 = vec2<f32>(_e694, (_e695 - 0.08f));
param_66 = vec2<f32>(0.8f, 0.17f);
param_67 = 0.08f;
let _e698 = gbBar_f((&param_65), (&param_66), (&param_67));
let _e704 = q_1[1u];
param_68 = vec2<f32>(_e694, (_e704 - 0.11f));
param_69 = vec2<f32>(0.74f, 0.035f);
param_70 = 0.07f;
let _e707 = gbBar_f((&param_68), (&param_69), (&param_70));
let _e721 = q_1[1u];
param_71 = vec2<f32>((_e694 + 0.95f), (_e721 + 0.06f));
param_72 = 0.06f;
param_73 = 0.04f;
let _e724 = gbDisc_f((&param_71), (&param_72), (&param_73));
return ((mix((_e685 + (((mix(vec3<f32>(0.1f, 0.8f, 1f), vec3<f32>(1f, 0.15f, 0.5f), vec3(step(0.5f, _e671))) * clamp(_e532, 0f, 1f)) * _e681) * 1.6f)), vec3<f32>(0.06f, 0.014f, 0.012f), vec3(((_e698 * 0.8f) * _e556))) + ((((((vec3<f32>(1.5f, 1.05f, 0.5f) * _e698) * _e707) * (0.7f + (0.3f * cos((_e694 * 22f))))) * 0.75f) * _e556) * clamp((1f + _e532), 0f, 1f))) + (((vec3<f32>(1.6f, 1.4f, 1f) * _e724) * 1.6f) * _e556));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
let _e487 = (*p_3);
let _e488 = floor(_e487);
let _e489 = (*p_3);
let _e490 = fract(_e489);
f = ((_e490 * _e490) * (vec2<f32>(3f, 3f) - (_e490 * 2f)));
param_74 = _e488;
let _e495 = hash21_f((&param_74));
param_75 = (_e488 + vec2<f32>(1f, 0f));
let _e497 = hash21_f((&param_75));
let _e499 = f[0u];
param_76 = (_e488 + vec2<f32>(0f, 1f));
let _e502 = hash21_f((&param_76));
param_77 = (_e488 + vec2<f32>(1f, 1f));
let _e504 = hash21_f((&param_77));
let _e505 = f[0u];
let _e508 = f[1u];
return mix(mix(_e495, _e497, _e499), mix(_e502, _e504, _e505), _e508);
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e482 = (*x_2);
let _e484 = (clamp(_e482, 0f, 1f) * 15f);
let _e486 = i32(floor(_e484));
let _e489 = given.uBands[_e486];
let _e494 = given.uBands[min((_e486 + 1i), 15i)];
return mix(_e489, _e494, fract(_e484));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_346_: bool;
var phi_353_: bool;
var phi_360_: bool;
let _e483 = (*uv)[0u];
let _e484 = (_e483 < 0f);
phi_346_ = _e484;
if !(_e484) {
let _e486 = (*uv)[0u];
phi_346_ = (_e486 > 1f);
}
let _e489 = phi_346_;
phi_353_ = _e489;
if !(_e489) {
let _e492 = (*uv)[1u];
phi_353_ = (_e492 < 0f);
}
let _e495 = phi_353_;
phi_360_ = _e495;
if !(_e495) {
let _e498 = (*uv)[1u];
phi_360_ = (_e498 > 1f);
}
let _e501 = phi_360_;
if _e501 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e502 = (*uv);
let _e503 = textureSample(uMapT, uMapS, _e502);
return _e503;
}
fn gbBlob_f(d_2: ptr<function, vec2<f32>>, r_2: ptr<function, vec2<f32>>) -> f32 {
let _e483 = (*r_2);
let _e484 = (*d_2);
(*d_2) = (_e484 / _e483);
let _e486 = (*d_2);
let _e487 = (*d_2);
return exp(-(dot(_e486, _e487)));
}
fn gbGarden_f(s_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_78: f32;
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
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: i32;
var param_111: vec3<f32>;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var phi_6162_: vec3<f32>;
var phi_6161_: i32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e523 = given.uTime;
let _e526 = (*s_1)[0u];
let _e530 = (0.03f * sin(((_e523 * 0.21f) + (_e526 * 2f))));
let _e533 = given.uOwn[4i];
let _e535 = clamp(-(_e533), 0f, 1f);
let _e536 = clamp(_e533, 0f, 1f);
let _e539 = given.uOwn[0i];
let _e541 = clamp(-(_e539), 0f, 1f);
let _e542 = clamp(_e539, 0f, 1f);
let _e546 = ((1f - (0.72f * _e541)) - (0.9f * _e542));
param_78 = 0.12f;
param_79 = 0.8f;
let _e548 = (*s_1)[1u];
param_80 = _e548;
let _e549 = gbS_f((&param_78), (&param_79), (&param_80));
param_81 = 0.1f;
param_82 = 0.8f;
let _e552 = (*s_1)[1u];
param_83 = _e552;
let _e553 = gbS_f((&param_81), (&param_82), (&param_83));
let _e556 = vec3(_e541);
param_84 = 0.1f;
param_85 = 0.9f;
let _e558 = (*s_1)[1u];
param_86 = _e558;
let _e559 = gbS_f((&param_84), (&param_85), (&param_86));
let _e562 = vec3(_e542);
let _e567 = ((mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.55f, 0.8f, 1.5f), _e562) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.5f, 0.8f, 0.6f), _e556)) * _e546);
let _e568 = vec3(_e535);
let _e576 = (*s_1)[0u];
let _e580 = (*s_1)[1u];
let _e582 = (*s_1)[0u];
let _e592 = (*s_1)[0u];
let _e601 = (*s_1)[1u];
let _e603 = (*s_1)[0u];
let _e609 = (*s_1)[0u];
param_87 = 0.16f;
param_88 = -0.1f;
param_89 = ((((_e601 - 0.16f) - (0.2f * sin(((_e603 * 2.1f) + 1f)))) - (0.08f * sin((_e609 * 5.3f)))) - _e530);
let _e615 = gbS_f((&param_87), (&param_88), (&param_89));
let _e618 = (*s_1)[1u];
let _e620 = (*s_1)[0u];
param_90 = 0.12f;
param_91 = -0.08f;
param_92 = ((_e618 + 0.1f) - (0.09f * sin((_e620 * 3f))));
let _e625 = gbS_f((&param_90), (&param_91), (&param_92));
let _e629 = (*s_1)[1u];
let _e631 = (*s_1)[0u];
param_93 = 0.06f;
param_94 = -0.12f;
param_95 = ((_e629 + 0.4f) + (0.05f * sin((_e631 * 1.7f))));
let _e636 = gbS_f((&param_93), (&param_94), (&param_95));
let _e644 = (*s_1);
param_96 = (_e644 - vec2<f32>(-0.25f, 0.62f));
param_97 = (vec2<f32>(0.42f, 0.36f) * (1f - (0.6f * _e542)));
let _e649 = gbBlob_f((&param_96), (&param_97));
let _e653 = (*s_1);
param_98 = (_e653 - vec2<f32>(-0.62f, (-0.2f + _e530)));
param_99 = vec2<f32>(0.22f, 0.13f);
let _e657 = gbBlob_f((&param_98), (&param_99));
let _e659 = (*s_1);
param_100 = (_e659 - vec2<f32>(0.35f, -0.28f));
param_101 = vec2<f32>(0.19f, 0.11f);
let _e661 = gbBlob_f((&param_100), (&param_101));
let _e663 = (*s_1);
param_102 = (_e663 - vec2<f32>(1.15f, (-0.12f - _e530)));
param_103 = vec2<f32>(0.18f, 0.2f);
let _e667 = gbBlob_f((&param_102), (&param_103));
let _e670 = (*s_1);
param_104 = (_e670 - vec2<f32>(-1.5f, -0.2f));
param_105 = vec2<f32>(0.2f, 0.16f);
let _e672 = gbBlob_f((&param_104), (&param_105));
let _e691 = (*s_1);
param_106 = (_e691 - vec2<f32>(((fract((_e523 * 0.007633588f)) * 7f) - 3.5f), -0.1f));
param_107 = vec2<f32>(0.13f, 0.42f);
let _e694 = gbBlob_f((&param_106), (&param_107));
let _e695 = (*s_1);
param_108 = (_e695 - vec2<f32>(0.1f, -0.1f));
param_109 = vec2<f32>(0.16f, 0.45f);
let _e697 = gbBlob_f((&param_108), (&param_109));
let _e699 = given.uMic;
phi_6162_ = mix(mix((mix(mix(mix(mix(mix(mix(vec3<f32>(1.85f, 1.75f, 1.45f), vec3<f32>(0.6f, 1.05f, 1.6f), vec3(_e549)), mix(vec3<f32>(2.4f, 0.72f, 0.12f), vec3<f32>(0.3f, 0.22f, 0.5f), vec3(_e553)), _e556), mix(vec3<f32>(0.16f, 0.3f, 0.5f), vec3<f32>(0.02f, 0.05f, 0.16f), vec3(_e559)), _e562), mix((mix(vec3<f32>(0.26f, 0.46f, 0.13f), vec3<f32>(0.75f, 0.84f, 0.95f), _e568) * _e567), (vec3<f32>(1.5f, 0.62f, 0.06f) * _e567), vec3((_e536 * (0.55f + (0.4f * sin(((_e592 * 4f) + 1f))))))), vec3(_e615)), (mix(vec3<f32>(0.025f, 0.09f, 0.03f), vec3<f32>(0.05f, 0.07f, 0.08f), _e568) * _e567), vec3((_e625 * 0.95f))), mix((mix(vec3<f32>(0.8f, 1f, 0.34f), vec3<f32>(1.5f, 1.55f, 1.65f), _e568) * _e567), (vec3<f32>(1.7f, 0.22f, 0.62f) * _e567), vec3((_e536 * (0.65f + ((0.35f * sin((_e576 * 8f))) * sin(((_e580 * 9f) + (_e582 * 3f)))))))), vec3(_e636)) + ((vec3<f32>(1.8f, 1.5f, 1f) * ((1f - (0.5f * _e541)) - (0.75f * _e542))) * _e649)), (vec3<f32>(1.3f, 0.07f, 0.05f) * (_e546 + (0.25f * _e541))), vec3(clamp(((((((1f + _e536) * _e657) + _e661) + (0.8f * _e667)) + (0.8f * _e672)) * (0.9f - (0.65f * _e535))), 0f, 1f))), (vec3<f32>(1.75f, 1.6f, 1.35f) * (0.3f + (0.7f * _e546))), vec3(max(_e694, (_e697 * _e699))));
phi_6161_ = 0i;
loop {
let _e705 = phi_6162_;
let _e707 = phi_6161_;
local_2 = _e705;
if (_e707 < 5i) {
let _e709 = f32(_e707);
param_110 = _e707;
let _e710 = gbLevel_f((&param_110));
let _e711 = gbE;
let _e714 = clamp(((_e710 * _e711) * 1.1f), 0f, 1f);
let _e717 = (_e709 * 2f);
let _e740 = given.uKind[_e707];
param_111 = (_e740 + vec3<f32>(0.05f, 0.05f, 0.05f));
param_112 = 0.85f;
let _e742 = gbDeep_f((&param_111), (&param_112));
let _e745 = (*s_1);
param_113 = (_e745 - vec2<f32>(((-0.55f + (0.34f * (_e717 - (floor((_e717 / 5f)) * 5f)))) + (0.2f * sin(((_e717 + 1f) + (_e523 * 0.031f))))), ((0.04f + (0.2f * sin(((_e709 * 1.9f) + 0.4f)))) + (0.1f * _e714))));
param_114 = ((vec2<f32>(0.17f, 0.24f) * (0.7f + (0.8f * _e714))) / vec2((0.8f + (0.07f * _e709))));
let _e752 = gbBlob_f((&param_113), (&param_114));
param_115 = 0f;
param_116 = 0.8f;
param_117 = _e714;
let _e753 = gbS_f((&param_115), (&param_116), (&param_117));
local_3 = mix(_e705, ((_e742 * 1.6f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(((_e752 * _e753) * 0.92f)));
continue;
} else {
break;
}
continuing {
let _e763 = local_3;
phi_6162_ = _e763;
phi_6161_ = (_e707 + 1i);
}
}
let _e760 = local_2;
return _e760;
}
fn gbScene_f(s_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var phi_6165_: vec3<f32>;
let _e485 = given.uVar;
if (_e485 < 0.5f) {
let _e487 = (*s_2);
param_118 = _e487;
let _e488 = gbGarden_f((&param_118));
phi_6165_ = _e488;
} else {
let _e489 = (*s_2);
param_119 = _e489;
let _e490 = gbStreet_f((&param_119));
phi_6165_ = _e490;
}
let _e492 = phi_6165_;
return _e492;
}
fn gbLook_f(id: ptr<function, vec2<f32>>) -> vec2<f32> {
var phi_6166_: vec2<f32>;
let _e483 = given.uVar;
if (_e483 < 0.5f) {
let _e486 = (*id)[0u];
let _e487 = gbMid;
let _e491 = (*id)[1u];
let _e495 = gbCount;
phi_6166_ = ((vec2<f32>(((_e486 - _e487) * 0.16f), ((_e491 * 0.16f) - 0.5f)) / vec2(_e495)) * 1.2f);
} else {
let _e500 = (*id)[0u];
let _e503 = (*id)[1u];
let _e507 = gbCount;
phi_6166_ = ((vec2<f32>((_e500 * 0.15f), ((_e503 * 0.13f) - 0.42f)) / vec2(_e507)) * 0.92f);
}
let _e512 = phi_6166_;
return _e512;
}
fn gbFold_f(x_3: ptr<function, f32>) -> f32 {
let _e482 = (*x_3);
let _e483 = (_e482 + 3f);
return (abs(((_e483 - (floor((_e483 / 4f)) * 4f)) - 2f)) - 1f);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_120: vec2<f32>;
var param_121: vec2<f32>;
let _e484 = (*p_4);
param_120 = _e484;
let _e485 = hash21_f((&param_120));
let _e486 = (*p_4);
param_121 = ((_e486 + vec2(_e485)) + vec2<f32>(17.3f, 17.3f));
let _e490 = hash21_f((&param_121));
return vec2<f32>(_e485, _e490);
}
fn gbGlass_f(uv_1: ptr<function, vec2<f32>>, slope: ptr<function, vec2<f32>>, w: ptr<function, vec2<f32>>, nv: ptr<function, f32>) -> vec3<f32> {
var id_1: vec2<f32>;
var h_2: vec2<f32>;
var param_122: vec2<f32>;
var me: vec2<f32>;
var q_2: vec2<f32>;
var k_1: vec2<f32>;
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
var x_4: vec2<f32>;
var f_1: vec2<f32>;
var param_140: f32;
var param_141: f32;
var over: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var pu: vec2<f32>;
var pc: vec4<f32>;
var param_144: vec2<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var phi_6167_: vec2<f32>;
var phi_6168_: f32;
var phi_6169_: vec3<f32>;
var phi_6170_: vec3<f32>;
var phi_6171_: vec3<f32>;
var phi_6172_: vec3<f32>;
var phi_6176_: vec3<f32>;
let _e548 = (*uv_1);
let _e549 = floor(_e548);
id_1 = _e549;
let _e550 = (*uv_1);
param_122 = (_e549 + vec2<f32>(311f, 311f));
let _e555 = hash22_f((&param_122));
h_2 = _e555;
let _e556 = ((((_e550 - _e549) * 2f) - vec2<f32>(1f, 1f)) * 1.075f);
me = _e556;
let _e559 = given.uOwn[5i];
let _e561 = clamp(-(_e559), 0f, 1f);
let _e563 = clamp(_e559, 0f, 1f);
let _e564 = mix(mix(0.2f, 1f, _e561), 0.05f, _e563);
let _e568 = (abs(_e556) - vec2((1f - _e564)));
q_2 = _e568;
let _e569 = max(_e568, vec2<f32>(0f, 0f));
let _e571 = me[0u];
let _e575 = me[1u];
let _e579 = length(_e569);
let _e581 = q_2[0u];
let _e583 = q_2[1u];
let _e587 = ((_e579 + min(max(_e581, _e583), 0f)) - _e564);
let _e588 = q_2[0u];
let _e589 = q_2[1u];
let _e593 = q_2[0u];
let _e594 = q_2[1u];
phi_6167_ = select(vec2<f32>(0f, 1f), vec2<f32>(1f, 0f), vec2((_e588 > _e589)));
if (min(_e593, _e594) > 0f) {
phi_6167_ = (_e569 / vec2(max(_e579, 0.0001f)));
}
let _e601 = phi_6167_;
let _e602 = (_e601 * vec2<f32>(select(1f, -1f, (_e571 < 0f)), select(1f, -1f, (_e575 < 0f))));
let _e603 = (*w);
let _e605 = (dot(_e601, _e603) * 2.2f);
let _e607 = (*w);
let _e608 = (*w);
let _e611 = exp((-6f * dot(_e607, _e608)));
let _e613 = given.uVar;
let _e614 = (_e613 < 0.5f);
if _e614 {
let _e617 = given.uOwn[0i];
phi_6168_ = ((1f - (0.6f * clamp(-(_e617), 0f, 1f))) - (0.88f * clamp(_e617, 0f, 1f)));
} else {
phi_6168_ = 0.12f;
}
let _e626 = phi_6168_;
let _e628 = given.uTone;
let _e632 = h_2[0u];
let _e637 = h_2[1u];
param_123 = ((_e637 * 3f) - 0.6f);
let _e640 = rot_f((&param_123));
k_1 = ((_e640 * _e556) + (_e555 * 9f));
let _e645 = k_1[0u];
let _e648 = k_1[1u];
let _e651 = given.uTime;
let _e656 = ((_e645 * 3.4f) + (1.5f * sin(((_e648 * 2.1f) + (_e651 * 0.05f)))));
let _e657 = k_1[1u];
let _e659 = k_1[0u];
let _e666 = k_1[0u];
let _e668 = k_1[1u];
let _e680 = h_2[1u];
param_124 = ((_e680 * 3f) - 0.6f);
let _e683 = rot_f((&param_124));
let _e685 = ((vec2<f32>((cos(_e656) + (0.35f * cos(((_e666 * 9f) + (2f * sin((_e668 * 4f))))))), (0.7f * cos(((_e657 * 5.5f) + (1.2f * sin(((_e659 * 3.3f) - (_e651 * 0.04f)))))))) * _e683) * ((mix(0.75f, 0.12f, _e628) * _e611) * (0.55f + (0.9f * _e632))));
param_125 = -0.26f;
param_126 = -0.03f;
param_127 = _e587;
let _e686 = gbS_f((&param_125), (&param_126), (&param_127));
param_128 = -0.12f;
param_129 = 0.12f;
let _e687 = me[0u];
param_130 = _e687;
let _e688 = gbS_f((&param_128), (&param_129), (&param_130));
param_131 = -0.12f;
param_132 = 0.12f;
let _e691 = me[1u];
param_133 = _e691;
let _e692 = gbS_f((&param_131), (&param_132), (&param_133));
let _e696 = me[0u];
let _e698 = me[1u];
param_134 = 0f;
param_135 = 0.2f;
param_136 = (abs((abs(_e696) - abs(_e698))) + 0.1f);
let _e703 = gbS_f((&param_134), (&param_135), (&param_136));
let _e705 = me[0u];
let _e707 = me[1u];
param_137 = -0.05f;
param_138 = 0.05f;
param_139 = (abs(_e705) - abs(_e707));
let _e710 = gbS_f((&param_137), (&param_138), (&param_139));
let _e717 = (_e602 * _e686);
let _e725 = ((((_e685 * (1f - (0.7f * _e563))) + ((_e717 * _e686) * 1.5f)) + (_e556 * 0.2f)) + ((((vec2<f32>(((_e688 * 2f) - 1f), ((_e692 * 2f) - 1f)) * _e703) * vec2<f32>(_e710, (1f - _e710))) * _e563) * 0.9f));
let _e727 = (*slope);
let _e731 = (((_e556 * 0.98f) + (_e727 * 0.8f)) - (_e725 * 0.3f));
x_4 = _e731;
let _e733 = x_4[0u];
param_140 = _e733;
let _e734 = gbFold_f((&param_140));
let _e736 = x_4[1u];
param_141 = _e736;
let _e737 = gbFold_f((&param_141));
let _e738 = vec2<f32>(_e734, _e737);
f_1 = _e738;
over = max((abs(_e731) - vec2<f32>(1f, 1f)), vec2<f32>(0f, 0f));
param_142 = _e549;
let _e742 = gbLook_f((&param_142));
let _e744 = gbWide[0u];
let _e747 = h_2[1u];
let _e753 = gbWide[1u];
param_143 = (((_e742 - (((_e738 * _e744) * vec2<f32>(1f, 0.92f)) * (0.75f + (0.5f * _e747)))) - (_e725 * _e753)) + ((_e555.yx - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e760 = gbScene_f((&param_143));
let _e762 = id_1[0u];
let _e763 = gbMid;
let _e767 = f_1[0u];
let _e771 = id_1[1u];
let _e774 = f_1[1u];
let _e780 = gbCount;
pu = (((vec2<f32>((((_e762 - _e763) + 0.5f) + (_e767 * 0.5f)), ((_e771 + 0.5f) + (_e774 * 0.5f))) * vec2<f32>(0.0625f, 0.13333334f)) * 1.2f) / vec2(_e780));
let _e784 = pu[0u];
let _e788 = pu[1u];
param_144 = vec2<f32>(clamp((_e784 + 0.5f), 0f, 1f), clamp((1f - _e788), 0f, 1f));
let _e792 = piece_f((&param_144));
pc = _e792;
let _e795 = pc[3u];
param_145 = (_e792.xyz / vec3(max(_e795, 0.02f)));
param_146 = 1.2f;
let _e799 = gbDeep_f((&param_145), (&param_146));
let _e800 = pc[3u];
let _e803 = gbE;
let _e805 = (clamp((_e800 * 1.2f), 0f, 1f) * clamp(_e803, 0f, 1f));
if _e614 {
phi_6169_ = mix(_e760, (_e760 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e799 * 0.95f))), vec3((_e805 * 0.5f)));
} else {
phi_6169_ = (_e760 + ((_e799 * _e805) * 0.22f));
}
let _e816 = phi_6169_;
let _e817 = gbE;
let _e820 = id_1[0u];
let _e821 = gbMid;
param_147 = clamp(abs(((fract((((_e820 - _e821) + 8f) * 0.03125f)) * 2f) - 1f)), 0f, 1f);
let _e830 = band_f((&param_147));
param_148 = 0f;
param_149 = 0.1f;
let _e835 = over[0u];
param_150 = _e835;
let _e836 = gbS_f((&param_148), (&param_149), (&param_150));
param_151 = 0f;
param_152 = 0.1f;
let _e838 = over[1u];
param_153 = _e838;
let _e839 = gbS_f((&param_151), (&param_152), (&param_153));
let _e841 = x_4[0u];
param_154 = ((abs(_e841) - 1f) * 16.666668f);
let _e845 = gbBell_f((&param_154));
let _e846 = x_4[1u];
param_155 = ((abs(_e846) - 1f) * 16.666668f);
let _e850 = gbBell_f((&param_155));
let _e855 = h_2[0u];
if (_e855 < 0.2f) {
phi_6172_ = vec3<f32>(1f, 0.5f, 0.12f);
} else {
let _e857 = h_2[0u];
if (_e857 < 0.42f) {
phi_6171_ = vec3<f32>(0.12f, 0.55f, 1f);
} else {
let _e859 = h_2[0u];
if (_e859 < 0.6f) {
phi_6170_ = vec3<f32>(0.95f, 0.12f, 0.2f);
} else {
let _e861 = h_2[0u];
phi_6170_ = select(vec3<f32>(1f, 0.85f, 0.35f), vec3<f32>(0.2f, 0.85f, 0.4f), vec3((_e861 < 0.8f)));
}
let _e866 = phi_6170_;
phi_6171_ = _e866;
}
let _e868 = phi_6171_;
phi_6172_ = _e868;
}
let _e870 = phi_6172_;
let _e874 = given.uOwn[1i];
let _e885 = over[0u];
let _e886 = over[1u];
let _e893 = ((_e816 * (1f + ((_e817 * select(0.55f, 0.32f, _e614)) * _e830))) * (((mix(vec3<f32>(1f, 1f, 1f), (_e870 * 1.2f), vec3((clamp(_e874, 0f, 1f) * 0.85f))) * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.5f, 0.34f, 0.42f) * max(_e836, _e839)))) * (1f - (0.35f * ((max(_e845, _e850) * _e611) * (1f - _e561))))) * exp((vec3<f32>(0.3f, 0.14f, 0.22f) * -(min((_e885 + _e886), 3f))))));
let _e904 = mix(_e893, ((mix(_e893, vec3(dot(_e893, vec3<f32>(0.3f, 0.5f, 0.2f))), vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.5f) + (vec3<f32>(0.4f, 0.42f, 0.41f) * _e626)), vec3((clamp(-(_e874), 0f, 1f) * 0.8f)));
let _e905 = dot(_e602, vec2<f32>(-0.45f, 0.85f));
let _e907 = me[0u];
let _e912 = (0.5f + (0.5f * sin(((_e656 * 1.3f) + (_e907 * 3f)))));
param_156 = -0.16f;
param_157 = -0.05f;
param_158 = _e587;
let _e917 = gbS_f((&param_156), (&param_157), (&param_158));
let _e920 = mix(_e904, (((_e904 * _e904) * vec3<f32>(0.3f, 0.5f, 0.4f)) + (_e904 * 0.12f)), vec3((_e917 * 0.75f)));
param_159 = ((_e587 + 0.18f) * 28.571428f);
let _e925 = gbBell_f((&param_159));
let _e927 = clamp(_e905, 0f, 1f);
param_160 = ((_e587 + 0.035f) * 33.333336f);
let _e933 = gbBell_f((&param_160));
let _e943 = given.uKind[3i];
param_161 = _e943;
param_162 = 1f;
let _e944 = gbDeep_f((&param_161), (&param_162));
let _e946 = given.uKeys;
let _e948 = gbE;
param_163 = ((_e587 + 0.2f) * 12.5f);
let _e952 = gbBell_f((&param_163));
let _e965 = ((((_e685 * 1.4f) + (_e717 * 0.8f)) + (_e556 * 0.35f)) + vec2<f32>(0.5f, -0.6f));
let _e968 = dot(_e965, _e965);
let _e975 = (_e549 + vec2<f32>(0.5f, 0.5f));
let _e976 = gbHit;
let _e977 = (_e975 - _e976);
let _e978 = gbCue;
let _e979 = (_e975 - _e978);
let _e981 = given.uHits;
let _e982 = gbE;
let _e985 = dot(_e977, _e977);
let _e992 = given.uKind[4i];
param_164 = _e992;
param_165 = 1.4f;
let _e993 = gbDeep_f((&param_164), (&param_165));
param_166 = (length(((_e738 + (_e725 * 0.5f)) + vec2<f32>(0.15f, 0.15f))) * 1.6f);
let _e1001 = gbBell_f((&param_166));
let _e1009 = given.uCue;
let _e1011 = dot(_e979, _e979);
let _e1017 = (_e979 + (_e738 * 1.1f));
let _e1018 = dot(_e1017, _e1017);
let _e1026 = gbE;
let _e1030 = (*nv);
let _e1037 = mix((mix((((_e920 + (((vec3<f32>(1f, 0.99f, 0.95f) * _e626) + _e920) * (((_e925 * _e912) * (0.12f + (0.7f * _e927))) + ((_e933 * 0.4f) * clamp(-(_e905), 0f, 1f))))) + ((((((_e944 * _e946) * _e948) * _e952) * clamp((0.4f - _e905), 0f, 1f)) * _e912) * 1.6f)) + ((((vec3<f32>(1f, 0.98f, 0.94f) * _e626) * 0.55f) * exp((_e968 * -18f))) * _e611)), (((_e993 * 2.6f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.3f + (2.2f * _e1001))), vec3(((clamp((_e981 * _e982), 0f, 1f) * exp((_e985 * -1.1f))) * 0.9f))) + ((((vec3<f32>(1.5f, 1.1f, 0.6f) * _e1009) * ((exp((_e1011 * -0.2f)) * 0.14f) + exp((_e1018 * -0.9f)))) * select(1.05f, 1.6f, _e614)) * _e1026)), (vec3<f32>(0.52f, 0.5f, 0.46f) * _e626), vec3((0.02f + (0.5f * pow(max((1f - _e1030), 0f), 4f)))));
if _e614 {
let _e1040 = given.uOwn[0i];
let _e1049 = (*uv_1);
param_167 = (_e1049 * 31f);
let _e1051 = noise_f((&param_167));
phi_6176_ = ((vec3<f32>(0.4f, 0.375f, 0.33f) * ((1f - (0.6f * clamp(-(_e1040), 0f, 1f))) - (0.88f * clamp(_e1040, 0f, 1f)))) * (0.8f + (0.3f * _e1051)));
} else {
let _e1055 = (*uv_1);
param_168 = (_e1055 * 31f);
let _e1057 = noise_f((&param_168));
phi_6176_ = (vec3<f32>(0.01f, 0.012f, 0.02f) * (0.6f + (0.8f * _e1057)));
}
let _e1062 = phi_6176_;
param_169 = 0f;
param_170 = 0.12f;
param_171 = _e587;
let _e1063 = gbS_f((&param_169), (&param_170), (&param_171));
let _e1066 = (_e1062 * (0.75f + (0.25f * _e1063)));
let _e1068 = max(_e587, 0f);
param_172 = (_e605 + 0.004f);
param_173 = (-0.004f - _e605);
param_174 = _e587;
let _e1078 = gbS_f((&param_172), (&param_173), (&param_174));
return mix((_e1066 + (((_e1037 * vec3<f32>(0.14f, 0.16f, 0.14f)) * exp((_e1068 * -14f))) + ((_e1066 * 0.5f) * _e927))), _e1037, vec3(_e1078));
}
fn gbWallB_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ax: vec2<f32>;
var rd: vec2<f32>;
var q_3: vec2<f32>;
var n_1: vec2<f32>;
var slope_1: vec2<f32>;
var w_1: vec2<f32>;
var q2_: vec2<f32>;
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
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: f32;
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
var dir: vec2<f32>;
var qh: vec2<f32>;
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
var param_230: f32;
var phi_6200_: f32;
var phi_6196_: f32;
var phi_6194_: f32;
var phi_6213_: vec3<f32>;
var phi_4722_: bool;
var phi_4723_: bool;
var phi_4796_: bool;
var phi_6224_: f32;
var phi_6209_: f32;
var phi_6208_: f32;
var phi_6207_: f32;
var phi_6206_: bool;
var phi_6205_: i32;
var phi_6222_: f32;
var phi_6229_: f32;
var phi_6227_: f32;
var phi_6239_: bool;
var phi_6244_: f32;
var phi_6238_: bool;
var phi_6276_: f32;
var phi_6252_: f32;
var phi_6249_: f32;
var phi_6243_: f32;
var phi_6237_: bool;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var phi_6215_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: bool;
let _e549 = given.uOwn[7i];
let _e551 = max(-(_e549), 0f);
let _e553 = (3.4f - (1.9f * _e551));
let _e555 = (*p_5)[0u];
let _e558 = (*p_5)[1u];
let _e559 = (_e558 - -0.12f);
let _e560 = gbPx;
let _e563 = given.uOwn[3i];
let _e565 = exp2((-0.5f * _e563));
let _e566 = (8.5f * _e565);
let _e567 = (vec2<f32>(-0.2f, 0.22f) * _e566);
ax = _e567;
let _e568 = vec2<f32>((_e555 - 0.1f), 1f);
rd = _e568;
let _e569 = dot(_e568, _e568);
let _e570 = dot(_e568, _e567);
let _e571 = dot(_e567, _e567);
let _e572 = (_e570 * _e570);
let _e579 = ((_e570 + sqrt((_e572 - (_e569 * (_e571 - (_e566 * _e566)))))) / _e569);
let _e581 = ((_e568 * _e579) - _e567);
q_3 = _e581;
let _e584 = (-(_e581) / vec2(_e566));
n_1 = _e584;
let _e586 = ((_e559 * _e579) + _e553);
let _e589 = max(-(dot(_e568, _e584)), 0.05f);
let _e591 = (_e589 / sqrt(_e569));
let _e593 = q_3[0u];
let _e595 = q_3[1u];
let _e596 = atan2(_e593, _e595);
let _e598 = n_1[1u];
let _e601 = n_1[0u];
let _e606 = (vec2<f32>(dot(_e568, vec2<f32>(-(_e598), _e601)), _e559) / vec2(_e589));
slope_1 = (_e606 / (vec2<f32>(1f, 1f) + (abs(_e606) * 0.12f)));
let _e611 = (_e579 * _e560);
let _e614 = gbCount;
let _e615 = (vec2<f32>((_e611 / _e591), _e611) * _e614);
w_1 = _e615;
let _e617 = abs(_e586);
let _e621 = slope_1[1u];
slope_1[1u] = (_e621 * (1f - (2f * step(_e586, 0f))));
let _e623 = (_e551 > 0f);
phi_6200_ = _e586;
phi_6196_ = _e617;
if (_e623 && (_e586 < 0f)) {
let _e628 = given.uLow;
let _e632 = given.uHits;
let _e642 = given.uTime;
phi_6200_ = mix(_e586, _e617, _e551);
phi_6196_ = (_e617 + (((_e551 * ((0.03f + (0.05f * _e628)) + (0.06f * _e632))) * clamp(_e617, 0f, 1f)) * sin((((_e617 * 6f) + (9f * _e596)) + (_e642 * 0.6f)))));
}
let _e649 = phi_6200_;
let _e651 = phi_6196_;
let _e652 = (_e565 * 6.29f);
let _e660 = ((_e570 + sqrt(max((_e572 - (_e569 * (_e571 - (_e652 * _e652)))), 0f))) / _e569);
q2_ = ((_e568 * _e660) - _e567);
let _e664 = q2_[0u];
let _e666 = q2_[1u];
let _e667 = atan2(_e664, _e666);
let _e669 = ((_e559 * _e660) + _e553);
let _e670 = (_e660 * _e560);
phi_6194_ = _e669;
if _e623 {
phi_6194_ = mix(_e669, abs(_e669), _e551);
}
let _e674 = phi_6194_;
let _e677 = given.uOwn[6i];
let _e679 = max(-(_e677), 0f);
let _e682 = (0.62f * (1f - (2f * _e679)));
let _e683 = max(_e677, 0f);
let _e689 = (((2.9f - (14f * _e683)) - (1.1f * _e551)) + (0.5f * _e679));
let _e690 = (_e565 * 0.94350004f);
let _e691 = (_e667 * 6.6666665f);
let _e692 = floor(_e691);
let _e693 = (_e691 - _e692);
let _e696 = (_e674 - (_e689 - (_e682 * _e692)));
let _e699 = -(_e670);
param_175 = _e670;
param_176 = _e699;
param_177 = _e696;
let _e700 = gbS_f((&param_175), (&param_176), (&param_177));
param_178 = _e670;
param_179 = _e699;
param_180 = (_e696 - _e682);
let _e702 = gbS_f((&param_178), (&param_179), (&param_180));
param_181 = _e670;
param_182 = _e699;
param_183 = (_e693 * _e690);
let _e704 = gbS_f((&param_181), (&param_182), (&param_183));
let _e707 = (_e674 - (_e689 - (_e682 * _e691)));
let _e708 = (_e707 + 1f);
param_184 = _e699;
param_185 = _e670;
param_186 = _e708;
let _e709 = gbS_f((&param_184), (&param_185), (&param_186));
let _e710 = (max(_e700, (_e702 * _e704)) * _e709);
phi_6213_ = vec3<f32>(0f, 0f, 0f);
if (_e710 < 1f) {
let _e714 = gbCount;
param_187 = ((vec2<f32>((_e566 * _e596), _e651) * _e714) + vec2<f32>(0.3f, 0f));
let _e717 = slope_1;
param_188 = _e717;
param_189 = _e615;
param_190 = _e591;
let _e718 = gbGlass_f((&param_187), (&param_188), (&param_189), (&param_190));
let _e730 = w_1[1u];
let _e732 = gbCount;
let _e734 = w_1[1u];
param_191 = _e734;
param_192 = -(_e730);
param_193 = (_e586 * _e732);
let _e735 = gbS_f((&param_191), (&param_192), (&param_193));
phi_6213_ = mix(_e718, (vec3<f32>(0.014f, 0.016f, 0.024f) + ((_e718 * (0.3f + (0.5f * _e551))) * exp((-(_e651) * (0.25f - (0.2f * _e551)))))), vec3(_e735));
}
let _e739 = phi_6213_;
let _e746 = (_e689 - ((_e682 * _e596) * 6.6666665f));
if (_e683 > 0.99f) {
return _e739;
}
let _e748 = (_e707 > 3.6f);
phi_4723_ = _e748;
if !(_e748) {
let _e750 = (_e707 < -1.1f);
phi_4722_ = _e750;
if _e750 {
phi_4722_ = ((_e649 - _e746) < -1.1f);
}
let _e754 = phi_4722_;
phi_4723_ = _e754;
}
let _e756 = phi_4723_;
if _e756 {
return _e739;
}
param_194 = vec2<f32>((_e596 * 0.8f), 0.12f);
let _e759 = gbStreet_f((&param_194));
let _e761 = ((_e759 * 0.2f) + vec3<f32>(0.006f, 0.009f, 0.016f));
param_195 = (-3f * _e670);
param_196 = _e699;
param_197 = _e696;
let _e763 = gbS_f((&param_195), (&param_196), (&param_197));
param_198 = _e670;
param_199 = _e699;
param_200 = (_e649 - (_e689 - (_e682 * floor((_e596 * 6.6666665f)))));
let _e765 = gbS_f((&param_198), (&param_199), (&param_200));
let _e766 = (_e763 * _e765);
param_201 = (3f * _e670);
param_202 = _e670;
param_203 = _e708;
let _e768 = gbS_f((&param_201), (&param_202), (&param_203));
let _e770 = ((_e649 - _e746) + 1f);
param_204 = _e699;
param_205 = _e670;
param_206 = _e770;
let _e771 = gbS_f((&param_204), (&param_205), (&param_206));
let _e773 = (_e766 > 0f);
phi_4796_ = _e773;
if _e773 {
phi_4796_ = ((_e551 == 0f) || (_e586 > 0f));
}
let _e778 = phi_4796_;
phi_6215_ = _e739;
if _e778 {
phi_6224_ = _e660;
phi_6209_ = 0f;
phi_6208_ = _e692;
phi_6207_ = _e579;
phi_6206_ = false;
phi_6205_ = 0i;
loop {
let _e780 = phi_6224_;
let _e782 = phi_6209_;
let _e784 = phi_6208_;
let _e786 = phi_6207_;
let _e788 = phi_6206_;
let _e790 = phi_6205_;
local_4 = _e786;
local_5 = _e784;
local_6 = _e782;
local_7 = _e782;
local_8 = _e782;
if ((_e790 < 6i) && !(_e788)) {
let _e795 = select(0f, 1f, (_e596 > _e667));
let _e797 = ((_e784 + _e795) * 0.15f);
dir = vec2<f32>(sin(_e797), cos(_e797));
let _e802 = rd[0u];
let _e804 = dir[1u];
let _e807 = rd[1u];
let _e809 = dir[0u];
let _e811 = ((_e802 * _e804) - (_e807 * _e809));
if (abs(_e811) < 0.0001f) {
phi_6222_ = _e579;
} else {
let _e815 = ax[0u];
let _e816 = dir[1u];
let _e819 = ax[1u];
let _e820 = dir[0u];
phi_6222_ = (((_e815 * _e816) - (_e819 * _e820)) / _e811);
}
let _e825 = phi_6222_;
phi_6229_ = _e825;
if ((_e825 < _e780) || (_e825 > _e579)) {
phi_6229_ = _e579;
}
let _e830 = phi_6229_;
if (_e559 < 0f) {
phi_6227_ = (((_e689 - (_e682 * _e784)) - _e553) / _e559);
} else {
phi_6227_ = 10000f;
}
let _e837 = phi_6227_;
if (_e837 <= _e830) {
phi_6276_ = _e780;
phi_6252_ = 1f;
phi_6249_ = _e784;
phi_6243_ = _e837;
phi_6237_ = true;
} else {
let _e841 = (_e784 + ((_e795 * 2f) - 1f));
if (((_e559 * _e830) + _e553) < (_e689 - (_e682 * _e841))) {
phi_6244_ = _e830;
phi_6238_ = true;
} else {
phi_6239_ = _e788;
if (_e830 >= _e579) {
phi_6239_ = true;
}
let _e849 = phi_6239_;
phi_6244_ = _e786;
phi_6238_ = _e849;
}
let _e851 = phi_6244_;
let _e853 = phi_6238_;
phi_6276_ = _e830;
phi_6252_ = _e782;
phi_6249_ = _e841;
phi_6243_ = _e851;
phi_6237_ = _e853;
}
let _e855 = phi_6276_;
let _e857 = phi_6252_;
let _e859 = phi_6249_;
let _e861 = phi_6243_;
let _e863 = phi_6237_;
local_9 = _e855;
local_10 = _e857;
local_11 = _e859;
local_12 = _e861;
local_13 = _e863;
continue;
} else {
break;
}
continuing {
let _e964 = local_9;
phi_6224_ = _e964;
let _e967 = local_10;
phi_6209_ = _e967;
let _e970 = local_11;
phi_6208_ = _e970;
let _e973 = local_12;
phi_6207_ = _e973;
let _e976 = local_13;
phi_6206_ = _e976;
phi_6205_ = (_e790 + 1i);
}
}
let _e866 = local_4;
let _e868 = ((_e568 * _e866) - _e567);
qh = _e868;
let _e870 = qh[0u];
let _e872 = qh[1u];
let _e876 = local_5;
param_207 = _e652;
param_208 = _e566;
param_209 = length(_e868);
let _e879 = gbS_f((&param_207), (&param_208), (&param_209));
param_210 = 0.75f;
param_211 = 1f;
param_212 = ((atan2(_e870, _e872) * 6.6666665f) - _e876);
let _e887 = gbS_f((&param_210), (&param_211), (&param_212));
let _e892 = local_6;
let _e894 = local_7;
let _e896 = local_8;
phi_6215_ = mix(_e739, mix(((_e761 * 0.25f) + vec3<f32>(0.004f, 0.004f, 0.004f)), ((((_e761 * 1.3f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * (0.25f + (0.9f * _e879))) * (0.75f + (0.5f * _e887))), vec3<f32>(_e892, _e894, _e896)), vec3(_e766));
}
let _e902 = phi_6215_;
param_213 = ((_e707 + 0.5f) * 2f);
let _e913 = gbBell_f((&param_213));
param_214 = ((_e696 + 0.05f) / (0.04f + _e670));
let _e923 = gbBell_f((&param_214));
param_215 = 0f;
param_216 = -0.02f;
param_217 = _e696;
let _e925 = gbS_f((&param_215), (&param_216), (&param_217));
let _e931 = (_e707 - 3.3f);
param_218 = (0.085f + _e670);
param_219 = (0.085f - _e670);
param_220 = abs(_e931);
let _e933 = gbS_f((&param_218), (&param_219), (&param_220));
let _e934 = (0.03f + _e670);
param_221 = _e934;
param_222 = (0.03f - _e670);
param_223 = (abs((_e693 - 0.5f)) * _e690);
let _e939 = gbS_f((&param_221), (&param_222), (&param_223));
param_224 = _e699;
param_225 = _e670;
param_226 = _e696;
let _e940 = gbS_f((&param_224), (&param_225), (&param_226));
param_227 = _e670;
param_228 = _e699;
param_229 = _e931;
let _e942 = gbS_f((&param_227), (&param_228), (&param_229));
param_230 = ((_e707 - 3.37f) / _e934);
let _e951 = gbBell_f((&param_230));
return (mix((mix(mix(_e902, (vec3<f32>(0.004f, 0.005f, 0.009f) + ((_e761 * 0.5f) * clamp((_e770 * 0.5f), 0f, 1f))), vec3((_e768 * _e771))), (vec3<f32>(0.006f, 0.007f, 0.012f) + ((_e761 * 0.12f) * _e913)), vec3(_e710)) + (((((_e761 * 0.55f) + vec3<f32>(0.01f, 0.014f, 0.025f)) * _e923) * _e925) * _e709)), vec3<f32>(0.004f, 0.005f, 0.008f), vec3((max(_e933, ((_e939 * _e940) * _e942)) * 0.96f))) + (((_e761 * 0.9f) * _e951) * _e933));
}
fn gbBasin_f(p_6: ptr<function, vec2<f32>>, col_1: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var s_3: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: vec2<f32>;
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
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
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
var wq: vec2<f32>;
var param_279: vec2<f32>;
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
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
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
var param_318: vec2<f32>;
var phi_2628_: bool;
let _e575 = (*p_6)[1u];
let _e576 = (_e575 > 0.09f);
phi_2628_ = _e576;
if !(_e576) {
let _e579 = (*p_6)[0u];
phi_2628_ = (_e579 < -0.36f);
}
let _e582 = phi_2628_;
if _e582 {
let _e583 = (*col_1);
return _e583;
}
let _e585 = (*p_6)[0u];
let _e586 = (_e585 * 4f);
let _e589 = given.uOwn[0i];
let _e596 = ((1f - (0.6f * clamp(-(_e589), 0f, 1f))) - (0.88f * clamp(_e589, 0f, 1f)));
let _e597 = (vec3<f32>(1f, 0.98f, 0.92f) * _e596);
let _e598 = (*p_6);
param_231 = (_e598 - vec2<f32>(0.1f, -0.3f));
param_232 = vec2<f32>(0.34f, 0.12f);
let _e600 = gbBlob_f((&param_231), (&param_232));
let _e603 = (*col_1);
(*col_1) = (_e603 * (1f - (0.55f * _e600)));
let _e605 = (*p_6);
let _e606 = (_e605 - vec2<f32>(0f, -0.165f));
s_3 = _e606;
let _e608 = s_3[0u];
let _e609 = s_3[0u];
let _e616 = s_3[0u];
let _e619 = s_3[1u];
let _e624 = s_3[0u];
let _e626 = s_3[1u];
let _e632 = (*px);
let _e634 = (*px);
param_233 = (0.014f + _e632);
param_234 = (0.014f - _e634);
param_235 = min(abs(((_e616 + 0.115f) - (0.12f * (_e619 + 0.05f)))), abs(((_e624 - 0.115f) + (0.12f * (_e626 + 0.05f)))));
let _e636 = gbS_f((&param_233), (&param_234), (&param_235));
let _e637 = (*px);
let _e639 = s_3[1u];
let _e641 = (*px);
param_236 = _e641;
param_237 = -(_e637);
param_238 = (_e639 + 0.03f);
let _e642 = gbS_f((&param_236), (&param_237), (&param_238));
param_239 = -0.15f;
param_240 = 0.16f;
let _e644 = s_3[0u];
param_241 = _e644;
let _e645 = gbS_f((&param_239), (&param_240), (&param_241));
let _e649 = s_3[0u];
let _e651 = s_3[1u];
param_242 = vec2<f32>((_e649 * 14f), (_e651 * 120f));
let _e654 = noise_f((&param_242));
let _e657 = ((mix(vec3<f32>(0.42f, 0.22f, 0.09f), vec3<f32>(0.12f, 0.06f, 0.03f), vec3(_e645)) * _e596) * (0.85f + (0.25f * _e654)));
let _e658 = (*col_1);
(*col_1) = mix(_e658, (_e657 * 0.7f), vec3((_e636 * _e642)));
let _e662 = (*px);
let _e668 = (*px);
param_243 = _e668;
param_244 = -(_e662);
param_245 = ((length((_e606 * vec2<f32>(5.5555553f, 19.230768f))) * 0.052f) - 0.052f);
let _e669 = gbS_f((&param_243), (&param_244), (&param_245));
let _e670 = (*px);
let _e672 = s_3[0u];
let _e675 = (*px);
param_246 = _e675;
param_247 = -(_e670);
param_248 = (abs(_e672) - 0.18f);
let _e676 = gbS_f((&param_246), (&param_247), (&param_248));
let _e677 = (*px);
let _e679 = (*px);
param_249 = _e679;
param_250 = -(_e677);
let _e680 = s_3[1u];
param_251 = _e680;
let _e681 = gbS_f((&param_249), (&param_250), (&param_251));
let _e683 = (*px);
let _e685 = s_3[1u];
param_252 = -(_e683);
let _e688 = (*px);
param_253 = _e688;
param_254 = ((_e685 - (-0.052f * sqrt(max((1f - ((_e608 * _e609) * 30.864197f)), 0f)))) + 0.022f);
let _e689 = gbS_f((&param_252), (&param_253), (&param_254));
let _e691 = (*col_1);
(*col_1) = mix(_e691, (_e657 * 0.75f), vec3(((_e676 * _e681) * _e689)));
let _e695 = (*col_1);
param_255 = 0f;
param_256 = -0.16f;
let _e696 = s_3[0u];
param_257 = _e696;
let _e697 = gbS_f((&param_255), (&param_256), (&param_257));
param_258 = (_e605 - vec2<f32>(0.03f, -0.165f));
param_259 = vec2<f32>(0.16f, 0.05f);
let _e702 = gbBlob_f((&param_258), (&param_259));
(*col_1) = mix(_e695, (_e657 * (1.3f + (0.5f * _e697))), vec3((_e669 * (1f - (0.6f * _e702)))));
let _e708 = (*p_6)[1u];
let _e711 = clamp((_e708 * -6.6666665f), 0f, 1f);
let _e717 = (0.25f * ((1f - ((0.42f * _e711) * _e711)) - (0.06f * _e711)));
let _e718 = (*p_6)[0u];
let _e719 = (*p_6)[0u];
let _e727 = (*px);
let _e729 = (*p_6)[0u];
let _e732 = (*px);
param_260 = _e732;
param_261 = -(_e727);
param_262 = (abs(_e729) - _e717);
let _e733 = gbS_f((&param_260), (&param_261), (&param_262));
let _e734 = (*px);
let _e736 = (*px);
param_263 = _e736;
param_264 = -(_e734);
let _e737 = (*p_6)[1u];
param_265 = _e737;
let _e738 = gbS_f((&param_263), (&param_264), (&param_265));
let _e740 = (*px);
let _e742 = (*p_6)[1u];
param_266 = -(_e740);
let _e744 = (*px);
param_267 = _e744;
param_268 = (_e742 - (-0.135f - (0.035f * sqrt(max((1f - ((_e718 * _e719) * 47.562424f)), 0f)))));
let _e745 = gbS_f((&param_266), (&param_267), (&param_268));
let _e747 = (*p_6)[0u];
let _e749 = (_e747 / max(_e717, 0.01f));
param_269 = -0.75f;
param_270 = 0.75f;
param_271 = _e749;
let _e750 = gbS_f((&param_269), (&param_270), (&param_271));
param_272 = 0.6f;
param_273 = 1f;
param_274 = _e749;
let _e757 = gbS_f((&param_272), (&param_273), (&param_274));
param_275 = ((_e749 + 0.62f) * 10f);
let _e763 = gbBell_f((&param_275));
let _e768 = (*col_1);
(*col_1) = mix(_e768, ((((_e597 * mix(vec3<f32>(0.95f, 0.95f, 0.95f), vec3<f32>(0.2f, 0.19f, 0.18f), vec3(_e750))) * (1f - (0.35f * _e711))) + (vec3<f32>(0.05f, 0.07f, 0.04f) * _e757)) + (((_e597 * 0.5f) * _e763) * (1f - _e711))), vec3(((_e733 * _e738) * _e745)));
let _e771 = (*p_6);
let _e774 = (length((_e771 * vec2<f32>(4f, 13.513514f))) - 1f);
let _e776 = (_e774 * 0.1184f);
let _e777 = (*p_6)[1u];
param_276 = -0.8f;
param_277 = 0.9f;
param_278 = (_e586 + (_e777 * 4f));
let _e780 = gbS_f((&param_276), (&param_277), (&param_278));
let _e784 = (*p_6);
let _e786 = ((_e784 - vec2<f32>(0f, -0.014f)) * vec2<f32>(5.1282053f, 17.325016f));
wq = _e786;
let _e787 = length(_e786);
let _e788 = (*px);
let _e789 = (_e788 * 19.30502f);
let _e791 = wq[0u];
let _e795 = wq[1u];
let _e798 = wq[1u];
let _e801 = given.uTime;
param_279 = vec2<f32>(((_e791 * 0.6f) - 0.2f), ((0.1f - (_e795 * 0.55f)) + (0.05f * sin(((_e798 * 9f) + (_e801 * 0.5f))))));
let _e808 = gbGarden_f((&param_279));
param_280 = (1f + _e789);
param_281 = (1f - _e789);
param_282 = _e787;
let _e814 = gbS_f((&param_280), (&param_281), (&param_282));
param_283 = ((_e787 - 1f) * 12.5f);
let _e820 = gbBell_f((&param_283));
let _e824 = (*col_1);
let _e825 = (*px);
let _e827 = (*px);
param_284 = _e827;
param_285 = -(_e825);
param_286 = _e776;
let _e828 = gbS_f((&param_284), (&param_285), (&param_286));
(*col_1) = mix(_e824, (mix((_e597 * mix(vec3<f32>(0.3f, 0.3f, 0.29f), vec3<f32>(0.95f, 0.94f, 0.9f), vec3(_e780))), ((_e808 * 0.5f) + (vec3<f32>(0.1f, 0.11f, 0.1f) * _e596)), vec3((_e814 * 0.85f))) * (1f - (0.3f * _e820))), vec3(_e828));
let _e831 = (*px);
param_287 = (_e776 / (0.006f + (0.5f * _e831)));
let _e835 = gbBell_f((&param_287));
let _e836 = (*col_1);
param_288 = 0.2f;
param_289 = -1f;
param_290 = _e586;
let _e837 = gbS_f((&param_288), (&param_289), (&param_290));
(*col_1) = mix(_e836, (mix(vec3<f32>(0.06f, 0.13f, 0.3f), vec3<f32>(1f, 1f, 1f), vec3((0.6f * _e837))) * _e596), vec3(clamp((_e835 * 1.2f), 0f, 1f)));
let _e846 = (*p_6)[0u];
let _e848 = (*p_6)[1u];
let _e850 = ((_e846 + 0.125f) + (0.02f * _e848));
let _e851 = (_e850 * 12.820513f);
param_291 = -1f;
param_292 = 1f;
param_293 = _e851;
let _e858 = gbS_f((&param_291), (&param_292), (&param_293));
let _e860 = (((-0.074f * sqrt(max((1f - (_e586 * _e586)), 0f))) + 0.004f) + (0.02f * _e858));
let _e867 = ((-0.255f - (0.012f * sin(((_e850 * 51.28205f) + 1f)))) + (_e850 * 0.12820512f));
let _e869 = (*p_6)[1u];
param_294 = 0.06f;
param_295 = -0.2f;
let _e874 = (*p_6)[1u];
param_296 = _e874;
let _e875 = gbS_f((&param_294), (&param_295), (&param_296));
let _e877 = (*px);
let _e881 = (*p_6)[1u];
let _e887 = (*px);
param_297 = _e887;
param_298 = -(_e877);
param_299 = (((abs(_e851) - 1f) - (0.06f * sin((_e881 * 18f)))) * 0.078f);
let _e888 = gbS_f((&param_297), (&param_298), (&param_299));
let _e889 = (*px);
let _e891 = (*p_6)[1u];
let _e893 = (*px);
param_300 = _e893;
param_301 = -(_e889);
param_302 = (_e891 - _e860);
let _e894 = gbS_f((&param_300), (&param_301), (&param_302));
let _e896 = (*px);
let _e898 = (*p_6)[1u];
param_303 = -(_e896);
let _e900 = (*px);
param_304 = _e900;
param_305 = (_e898 - _e867);
let _e901 = gbS_f((&param_303), (&param_304), (&param_305));
let _e902 = ((_e888 * _e894) * _e901);
let _e908 = (*p_6)[1u];
let _e911 = (*p_6)[1u];
param_306 = vec2<f32>((max((abs((_e851 - 0.35f)) - 0.8f), 0f) * 0.078f), (min((_e908 - _e867), 0f) + max((_e911 - _e860), 0f)));
param_307 = vec2<f32>(0.02f, 0.02f);
let _e916 = gbBlob_f((&param_306), (&param_307));
let _e918 = (*px);
let _e920 = (*p_6)[1u];
let _e922 = (*px);
param_308 = _e922;
param_309 = -(_e918);
param_310 = (_e920 - _e860);
let _e923 = gbS_f((&param_308), (&param_309), (&param_310));
let _e928 = (*col_1);
(*col_1) = (_e928 * (1f - (((0.4f * _e916) * _e923) * (1f - _e902))));
let _e936 = (*p_6)[1u];
param_311 = (((_e936 - _e860) + 0.012f) * 100f);
let _e940 = gbBell_f((&param_311));
let _e944 = (*px);
let _e946 = (*px);
let _e948 = (*p_6)[1u];
param_312 = (0.0105f + _e944);
param_313 = (0.0105f - _e946);
param_314 = abs(((_e948 - _e867) - 0.045f));
let _e952 = gbS_f((&param_312), (&param_313), (&param_314));
let _e953 = (*px);
let _e955 = (*px);
let _e957 = (*p_6)[1u];
param_315 = (0.003f + _e953);
param_316 = (0.003f - _e955);
param_317 = abs(((_e957 - _e867) - 0.07f));
let _e961 = gbS_f((&param_315), (&param_316), (&param_317));
let _e968 = (*p_6);
param_318 = (_e968 * 260f);
let _e970 = noise_f((&param_318));
let _e974 = (*col_1);
return mix(_e974, (((((_e597 * vec3<f32>(0.98f, 0.95f, 0.88f)) * ((0.66f - (_e850 * 2.3076923f)) + (0.26f * (sin((((_e850 * 66.666664f) + (_e869 * 3f)) + 0.7f)) * _e875)))) * (1f - (0.25f * _e940))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.13f, 0.1f), vec3((clamp((_e952 + _e961), 0f, 1f) * 0.9f)))) * (0.93f + (0.1f * _e970))), vec3(_e902));
}
fn gbFall_f(F: ptr<function, vec2<f32>>, up: ptr<function, f32>, ax_1: ptr<function, vec2<f32>>, R: ptr<function, f32>, blur: ptr<function, f32>) -> vec3<f32> {
var Q: vec2<f32>;
var uv_2: vec2<f32>;
var e_2: vec2<f32>;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
let _e504 = (*F);
let _e505 = (*ax_1);
let _e506 = (_e504 - _e505);
let _e507 = dot(_e506, vec2<f32>(-0.33035043f, 0.9438584f));
let _e509 = (*R);
let _e510 = (*R);
let _e512 = (dot(_e506, _e506) - (_e509 * _e510));
let _e514 = ((_e507 * _e507) - _e512);
if (((_e514 <= 0f) || (_e512 <= 0f)) || (_e507 > 0f)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e522 = (-(_e507) - sqrt(_e514));
Q = (_e506 + (vec2<f32>(-0.33035043f, 0.9438584f) * _e522));
let _e525 = (*R);
let _e527 = Q[0u];
let _e529 = Q[1u];
let _e535 = (*up);
let _e539 = gbCount;
let _e540 = (vec2<f32>(((_e525 * atan2(_e527, -(_e529))) * 1.12f), (((_e522 * 0.62f) + _e535) - 0.35f)) * _e539);
uv_2 = _e540;
let _e542 = uv_2[1u];
let _e545 = given.uTime;
let _e549 = uv_2[0u];
let _e552 = uv_2[0u];
let _e559 = (_e540 + (vec2<f32>(sin((((_e542 * 5f) + (_e545 * 0.23f)) + _e549)), sin(((_e552 * 4f) - (_e545 * 0.19f)))) * 0.06f));
uv_2 = _e559;
let _e560 = floor(_e559);
let _e564 = (abs(((_e559 - _e560) - vec2<f32>(0.5f, 0.5f))) * 2f);
e_2 = _e564;
let _e567 = (*blur);
let _e568 = ((0.1f + (0.03f * _e522)) + _e567);
let _e572 = e_2[0u];
let _e574 = e_2[1u];
param_319 = (0.84f + _e568);
param_320 = (0.84f - _e568);
param_321 = max(_e572, _e574);
let _e576 = gbS_f((&param_319), (&param_320), (&param_321));
let _e577 = (*blur);
param_322 = -0.1f;
param_323 = 0.1f;
let _e582 = uv_2[1u];
param_324 = _e582;
let _e583 = gbS_f((&param_322), (&param_323), (&param_324));
let _e587 = uv_2[0u];
param_325 = (((length(_e564) - 0.6f) + (0.22f * sin(((_e587 * 6f) + (_e545 * 0.3f))))) * 3.2f);
let _e595 = gbBell_f((&param_325));
let _e597 = (*blur);
param_326 = _e560;
let _e603 = gbLook_f((&param_326));
param_327 = ((_e603 * 0.8f) + vec2<f32>(0f, 0.35f));
let _e606 = gbGarden_f((&param_327));
let _e613 = given.uSpace;
let _e621 = given.uOwn[0i];
let _e632 = given.uOwn[6i];
let _e634 = max(-(_e632), 0f);
param_328 = 0f;
param_329 = (14f - (12f * _e634));
param_330 = _e514;
let _e637 = gbS_f((&param_328), (&param_329), (&param_330));
let _e642 = gbCount;
let _e644 = gbCount;
param_331 = (6.5f * _e642);
param_332 = (5f * _e644);
let _e646 = uv_2[1u];
param_333 = _e646;
let _e647 = gbS_f((&param_331), (&param_332), (&param_333));
return (((((((((_e606 * 0.6f) + vec3<f32>(0.5f, 0.42f, 0.28f)) * (mix(_e576, 0.6f, clamp(((_e577 * 1.2f) - 0.2f), 0f, 1f)) * _e583)) * (0.6f + ((0.7f * _e595) * exp((_e597 * -2f))))) * exp((-(_e522) * (0.13f - (0.05f * _e613))))) * ((1f - (0.6f * clamp(-(_e621), 0f, 1f))) - (0.88f * clamp(_e621, 0f, 1f)))) * _e637) * (1f + (1.2f * _e634))) * _e647);
}
fn gbWallA_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ax_2: vec2<f32>;
var rd_1: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: vec2<f32>;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: vec2<f32>;
var F_1: vec2<f32>;
var param_348: vec2<f32>;
var param_349: vec2<f32>;
var param_350: f32;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: f32;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: f32;
var F_2: vec2<f32>;
var param_359: vec2<f32>;
var param_360: f32;
var param_361: f32;
var cw: vec2<f32>;
var param_362: f32;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var q_4: vec2<f32>;
var n_2: vec2<f32>;
var slope_2: vec2<f32>;
var w_2: vec2<f32>;
var param_366: vec2<f32>;
var param_367: vec2<f32>;
var param_368: vec2<f32>;
var param_369: f32;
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
var param_383: vec3<f32>;
var param_384: f32;
var phi_6178_: f32;
var phi_3590_: bool;
var phi_6185_: vec3<f32>;
var phi_6187_: vec3<f32>;
var phi_6188_: vec3<f32>;
var phi_6190_: f32;
var phi_6189_: f32;
var phi_6193_: vec3<f32>;
let _e543 = (*p_7)[0u];
let _e545 = gbA;
let _e547 = ((_e543 + 0.4f) - (0.45f * _e545));
let _e549 = (*p_7)[1u];
let _e550 = (_e549 - 0.16f);
let _e551 = gbPx;
let _e554 = given.uOwn[3i];
let _e558 = given.uOwn[6i];
let _e560 = max(-(_e558), 0f);
let _e563 = max(_e558, 0f);
let _e566 = (11f * exp2((((-1.1f * _e554) - (2.45f * _e560)) + _e563)));
let _e571 = (((_e566 + 4.6f) + (3.4f * _e563)) + (3f * _e560));
let _e578 = (((0.38f - asin((_e566 / _e571))) * (1f - _e560)) * (1f - _e563));
let _e582 = (vec2<f32>(sin(_e578), cos(_e578)) * _e571);
ax_2 = _e582;
let _e583 = vec2<f32>(_e547, 1f);
rd_1 = _e583;
let _e584 = dot(_e583, _e583);
let _e585 = dot(_e583, _e582);
let _e595 = ((_e585 - sqrt(max(((_e585 * _e585) - (_e584 * ((_e571 * _e571) - (_e566 * _e566)))), 0f))) / _e584);
let _e597 = rd_1[0u];
let _e599 = ax_2[1u];
let _e602 = rd_1[1u];
let _e604 = ax_2[0u];
let _e608 = sqrt(_e584);
let _e611 = (_e595 * _e551);
param_334 = -0.7f;
param_335 = 0.7f;
param_336 = ((_e566 - (abs(((_e597 * _e599) - (_e602 * _e604))) / _e608)) / _e611);
let _e613 = gbS_f((&param_334), (&param_335), (&param_336));
let _e615 = ((_e550 * _e595) + 2.6f);
if (_e550 < -0.001f) {
phi_6178_ = (2.6f / (0.16f - _e549));
} else {
phi_6178_ = 10000f;
}
let _e620 = phi_6178_;
param_337 = -1f;
param_338 = 1f;
param_339 = ((_e549 + 0.03999999f) / _e551);
let _e623 = gbS_f((&param_337), (&param_338), (&param_339));
param_340 = 0.35f;
param_341 = 1f;
param_342 = (_e547 - (0.25f * _e550));
let _e626 = gbS_f((&param_340), (&param_341), (&param_342));
let _e629 = (*p_7);
param_343 = (_e629 * 5f);
let _e631 = noise_f((&param_343));
param_344 = 0.1f;
param_345 = 0.5f;
param_346 = _e550;
let _e635 = gbS_f((&param_344), (&param_345), (&param_346));
let _e638 = ((mix(vec3<f32>(0.7f, 0.64f, 0.54f), vec3<f32>(0.2f, 0.19f, 0.18f), vec3(_e626)) * (0.9f + (0.1f * _e631))) * (1f - (0.3f * _e635)));
let _e641 = given.uOwn[0i];
let _e648 = ((1f - (0.6f * clamp(-(_e641), 0f, 1f))) - (0.88f * clamp(_e641, 0f, 1f)));
let _e649 = (_e638 * _e648);
let _e652 = (*p_7);
param_347 = (_e652 * 3f);
let _e654 = noise_f((&param_347));
let _e659 = ((vec3<f32>(0.2f, 0.175f, 0.15f) * _e648) * (1f + ((1.1f * _e560) * (0.7f + (0.5f * _e654)))));
let _e660 = (_e613 < 1f);
phi_3590_ = _e660;
if !(_e660) {
phi_3590_ = (_e615 < ((2f * _e595) * _e551));
}
let _e666 = phi_3590_;
phi_6185_ = _e659;
if (_e666 && (_e623 < 1f)) {
F_1 = (_e583 * min(_e620, 13f));
let _e673 = given.uOwn[7i];
let _e675 = max(-(_e673), 0f);
if (_e675 > 0f) {
let _e679 = F_1[1u];
let _e682 = given.uTime;
let _e686 = F_1[0u];
let _e689 = F_1[0u];
let _e696 = F_1;
F_1 = (_e696 + (vec2<f32>(sin((((_e679 * 2.3f) + (_e682 * 0.31f)) + _e686)), sin(((_e689 * 1.9f) - (_e682 * 0.27f)))) * (_e675 * 0.12f)));
}
let _e698 = F_1;
param_348 = (_e698 * 9f);
let _e700 = noise_f((&param_348));
let _e706 = gbCount;
let _e709 = F_1;
param_349 = _e709;
param_350 = 0f;
param_351 = _e582;
param_352 = _e566;
param_353 = ((((_e620 * _e620) * _e551) * _e706) * 1.6f);
let _e710 = gbFall_f((&param_349), (&param_350), (&param_351), (&param_352), (&param_353));
let _e712 = given.uLow;
let _e714 = gbE;
phi_6185_ = ((_e659 * (0.92f + (0.12f * _e700))) + (_e710 * (0.95f + ((0.5f * _e712) * _e714))));
}
let _e720 = phi_6185_;
phi_6187_ = _e649;
if (_e666 && (_e623 > 0f)) {
param_354 = (_e583 * 13f);
param_355 = (2.6f + (_e550 * 13f));
param_356 = _e582;
param_357 = _e566;
param_358 = 0.5f;
let _e726 = gbFall_f((&param_354), (&param_355), (&param_356), (&param_357), (&param_358));
phi_6187_ = (_e649 + ((_e638 * _e726) * 0.8f));
}
let _e731 = phi_6187_;
let _e734 = given.uOwn[7i];
let _e736 = max(-(_e734), 0f);
let _e737 = (_e736 > 0f);
phi_6188_ = _e720;
if _e737 {
let _e738 = (0.16f - _e549);
F_2 = (_e583 * min(_e620, 13f));
let _e747 = F_2[1u];
let _e750 = F_2[0u];
let _e753 = given.uTime;
param_359 = vec2<f32>(((_e547 * 0.9f) + (0.05f * sin((((_e747 * 3f) + _e750) + (_e753 * 0.4f))))), ((_e738 * 0.6f) - 0.3f));
let _e762 = gbGarden_f((&param_359));
let _e775 = F_2[0u];
let _e777 = F_2[1u];
param_360 = (sin(((_e775 * 2.6f) + (1.3f * sin(((_e777 * 1.7f) + (_e753 * 0.33f)))))) * 5f);
let _e786 = gbBell_f((&param_360));
let _e787 = F_2[1u];
let _e789 = F_2[0u];
param_361 = (sin(((_e787 * 3.1f) + (1.1f * sin(((_e789 * 1.3f) - (_e753 * 0.29f)))))) * 5f);
let _e798 = gbBell_f((&param_361));
phi_6188_ = (mix(_e720, (((_e720 * vec3<f32>(0.35f, 0.62f, 0.6f)) + (vec3<f32>(0.02f, 0.07f, 0.075f) * _e648)) + (((_e649 * 0.3f) + (_e762 * 0.3f)) * (0.2f + (0.6f * pow((1f - clamp((_e738 * 1.7f), 0f, 1f)), 3f))))), vec3(_e736)) + (((((_e762 * 0.5f) + vec3((0.12f * _e648))) * _e736) * (_e786 * _e798)) * 0.5f));
}
let _e809 = phi_6188_;
let _e810 = (*p_7);
let _e811 = gbA;
let _e815 = ((_e810 - vec2<f32>((_e811 - 0.2f), 0.22f)) * vec2<f32>(19f, 30f));
let _e819 = given.uTime;
let _e824 = (_e815 + (sin(((_e815.yx * 0.8f) + (vec2<f32>(0.31f, -0.27f) * _e819))) * 0.8f));
cw = (_e824 + (sin(((_e824.yx * 2.1f) - (vec2<f32>(0.23f, 0.37f) * _e819))) * 0.35f));
let _e833 = cw[0u];
let _e836 = cw[1u];
param_362 = (sin(((_e833 * 0.5f) + (0.8f * _e836))) * 1.6f);
let _e841 = gbBell_f((&param_362));
let _e842 = cw[1u];
let _e844 = cw[0u];
param_363 = (sin(((_e842 * 0.9f) - (0.5f * _e844))) * 1.2f);
let _e849 = gbBell_f((&param_363));
let _e855 = given.uLevel;
let _e857 = gbE;
let _e861 = (*p_7);
let _e862 = gbA;
param_364 = (_e861 - vec2<f32>((_e862 - 0.2f), 0.2f));
param_365 = vec2<f32>(0.28f, 0.15f);
let _e866 = gbBlob_f((&param_364), (&param_365));
let _e870 = mix(_e809, (_e731 + (((((vec3<f32>(0.95f, 0.9f, 0.74f) * _e648) * _e648) * (_e841 * _e849)) * (0.14f + ((0.2f * _e855) * _e857))) * _e866)), vec3(_e623));
phi_6193_ = _e870;
if (_e613 > 0f) {
let _e873 = ((_e583 * _e595) - _e582);
q_4 = _e873;
let _e875 = (_e873 / vec2(_e566));
n_2 = _e875;
let _e878 = max(-(dot(_e583, _e875)), 0.02f);
let _e879 = (_e878 / _e608);
let _e881 = n_2[1u];
let _e884 = n_2[0u];
let _e889 = (vec2<f32>(dot(_e583, vec2<f32>(-(_e881), _e884)), _e550) / vec2(_e878));
slope_2 = (_e889 / (vec2<f32>(1f, 1f) + (abs(_e889) * 0.12f)));
let _e897 = gbCount;
let _e898 = (vec2<f32>((_e611 / max(_e879, 0.05f)), _e611) * _e897);
w_2 = _e898;
let _e900 = q_4[0u];
let _e902 = q_4[1u];
let _e905 = (_e566 * atan2(_e900, -(_e902)));
let _e906 = (_e905 * 1.12f);
let _e907 = step(_e615, 0f);
let _e908 = abs(_e615);
let _e912 = slope_2[1u];
slope_2[1u] = (_e912 * (1f - (2f * _e907)));
phi_6190_ = _e908;
phi_6189_ = _e906;
if (_e737 && (_e907 > 0.5f)) {
let _e917 = given.uLow;
let _e921 = given.uHits;
let _e927 = ((_e736 * ((0.03f + (0.03f * _e917)) + (0.03f * _e921))) * clamp((_e908 * 1.5f), 0f, 1f));
let _e935 = (_e906 + (_e927 * sin((((_e908 * 7f) + (_e905 * 1.904f)) + (_e819 * 0.7f)))));
phi_6190_ = (_e908 + ((_e927 * 0.5f) * sin((((_e935 * 3.1f) - (_e819 * 0.5f)) + (_e908 * 4f)))));
phi_6189_ = _e935;
}
let _e946 = phi_6190_;
let _e948 = phi_6189_;
let _e949 = (_e946 - 0.34f);
let _e951 = gbCount;
param_366 = (vec2<f32>(_e948, _e949) * _e951);
let _e953 = slope_2;
param_367 = _e953;
param_368 = _e898;
param_369 = _e879;
let _e954 = gbGlass_f((&param_366), (&param_367), (&param_368), (&param_369));
let _e964 = w_2[1u];
let _e966 = gbCount;
param_370 = -(_e964);
let _e968 = w_2[1u];
param_371 = _e968;
param_372 = (_e949 * _e966);
let _e969 = gbS_f((&param_370), (&param_371), (&param_372));
let _e971 = mix((((vec3<f32>(0.6f, 0.56f, 0.49f) * _e648) * (0.45f + (_e946 * 0.88235295f))) * (0.6f + (0.5f * _e879))), _e954, vec3(_e969));
let _e992 = w_2[1u];
let _e994 = gbCount;
let _e996 = w_2[1u];
param_373 = _e996;
param_374 = -(_e992);
param_375 = (_e615 * _e994);
let _e997 = gbS_f((&param_373), (&param_374), (&param_375));
phi_6193_ = mix(_e870, mix(_e971, ((_e809 * (1f - (0.55f * _e736))) + ((_e971 * ((0.16f + (0.5f * pow((1f - clamp(((0.16f - _e549) * 1.6f), 0f, 1f)), 5f))) + (0.45f * _e736))) * exp((-(_e946) * (0.3f - (0.22f * _e736)))))), vec3(_e997)), vec3(_e613));
}
let _e1003 = phi_6193_;
if _e737 {
return _e1003;
}
let _e1004 = (*p_7);
let _e1005 = gbA;
param_376 = 0.28f;
param_377 = 0.8f;
let _e1009 = gbA;
param_378 = _e1009;
let _e1010 = gbS_f((&param_376), (&param_377), (&param_378));
param_379 = 0.28f;
param_380 = 0.8f;
let _e1014 = gbA;
param_381 = _e1014;
let _e1015 = gbS_f((&param_379), (&param_380), (&param_381));
param_382 = ((_e1004 - vec2<f32>((_e1005 - 0.15f), -0.2f)) / vec2(mix(0.6f, 1f, _e1010)));
param_383 = _e1003;
param_384 = (_e551 / mix(0.6f, 1f, _e1015));
let _e1018 = gbBasin_f((&param_382), (&param_383), (&param_384));
return _e1018;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: vec2<f32>;
var param_388: vec3<f32>;
var param_389: vec3<f32>;
var phi_6289_: f32;
var phi_6290_: vec3<f32>;
var phi_6291_: vec3<f32>;
let _e489 = given.uRes[1u];
gbPx = (1f / _e489);
let _e493 = given.uRes[0u];
gbA = min(((0.5f * _e493) / _e489), 1.2f);
let _e498 = given.uEnergy;
gbE = (0.45f + (1.2f * _e498));
let _e502 = given.uVar;
let _e503 = (_e502 < 0.5f);
let _e507 = given.uOwn[2i];
gbCount = (select(0.92f, 1.2f, _e503) * exp2((0.8f * _e507)));
gbWide = select(vec2<f32>(0.38f, 0.2f), vec2<f32>(0.44f, 0.34f), vec2(_e503));
if _e503 {
let _e515 = given.uOwn[3i];
let _e521 = given.uOwn[6i];
let _e524 = (1f - max(-(_e521), 0f));
let _e531 = gbCount;
phi_6289_ = (((((((7f * exp2((-1.7f * _e515))) * _e524) * _e524) * _e524) * (1f - max(_e521, 0f))) * _e531) * 0.8333333f);
} else {
phi_6289_ = 0f;
}
let _e535 = phi_6289_;
gbMid = _e535;
let _e536 = gbMid;
let _e540 = given.uLoop;
let _e541 = (6.2831855f * _e540);
let _e549 = gbCount;
gbHit = (vec2<f32>(_e536, 0f) + ((vec2<f32>((select(0.8f, -0.5f, _e503) + (3f * cos(_e541))), (2.6f + (1.1f * sin(_e541)))) * _e549) * vec2<f32>(0.8333333f, 0.8333333f)));
let _e553 = gbMid;
let _e556 = given.uCue;
let _e559 = gbCount;
gbCue = (vec2<f32>(_e553, 0f) + ((vec2<f32>(mix(-8f, 8f, _e556), 3.2f) * _e559) * vec2<f32>(0.8333333f, 0.8333333f)));
if _e503 {
let _e563 = (*p_8);
param_385 = _e563;
let _e564 = gbWallA_f((&param_385));
phi_6290_ = _e564;
} else {
let _e565 = (*p_8);
param_386 = _e565;
let _e566 = gbWallB_f((&param_386));
phi_6290_ = _e566;
}
let _e568 = phi_6290_;
let _e571 = given.uOwn[7i];
phi_6291_ = _e568;
if (max(_e571, 0f) > 0f) {
let _e574 = (*p_8);
param_387 = _e574;
param_388 = _e568;
let _e575 = gbPlant_f((&param_387), (&param_388));
phi_6291_ = _e575;
}
let _e577 = phi_6291_;
param_389 = _e577;
let _e578 = screenOf_f((&param_389));
return mix(_e578, ((_e578 * _e578) * (vec3<f32>(3f, 3f, 3f) - (_e578 * 2f))), vec3<f32>(0.5f, 0.5f, 0.5f));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_390: f32;
var phi_6292_: f32;
let _e485 = given.uStand[0u];
param_390 = _e485;
let _e486 = rot_f((&param_390));
let _e487 = (*p_9);
(*p_9) = (_e486 * _e487);
let _e491 = given.uBend[0u];
if (_e491 > 1.5f) {
let _e493 = (6.2831855f / _e491);
let _e494 = (*p_9);
let _e495 = length(_e494);
if (_e495 > 0.00001f) {
let _e498 = (*p_9)[1u];
let _e500 = (*p_9)[0u];
phi_6292_ = atan2(_e498, _e500);
} else {
phi_6292_ = 0f;
}
let _e503 = phi_6292_;
let _e510 = abs(((_e503 - (floor((_e503 / _e493)) * _e493)) - (3.1415927f / _e491)));
(*p_9) = (vec2<f32>(cos(_e510), sin(_e510)) * _e495);
}
let _e517 = given.uBend[1u];
let _e519 = (*p_9);
let _e520 = (*p_9);
let _e525 = (*p_9);
(*p_9) = (_e525 * max(0.2f, (1f + ((0.55f * _e517) * dot(_e519, _e520)))));
let _e529 = given.uBend[2u];
let _e532 = (*p_9)[1u];
let _e535 = given.uTime;
let _e539 = (*p_9)[1u];
let _e547 = (*p_9)[0u];
let _e552 = (*p_9)[0u];
let _e561 = (*p_9);
(*p_9) = (_e561 + (vec2<f32>((sin(((_e532 * 9f) + (_e535 * 0.53f))) + (0.6f * sin(((_e539 * 21f) - (_e535 * 0.71f))))), (sin(((_e547 * 8f) - (_e535 * 0.47f))) + (0.6f * sin(((_e552 * 19f) + (_e535 * 0.67f)))))) * (0.02f * _e529)));
let _e563 = (*p_9);
let _e566 = given.uStand[3u];
let _e570 = given.uStand;
return ((_e563 / vec2(_e566)) + _e570.yz);
}
fn main_1() {
var param_391: vec2<f32>;
var param_392: vec2<f32>;
var param_393: vec3<f32>;
var param_394: vec2<f32>;
var param_395: vec3<f32>;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: vec2<f32>;
var phi_6155_: vec2<f32>;
var phi_6156_: vec3<f32>;
let _e490 = gl_FragCoord_1[0u];
let _e493 = given.uRes[1u];
let _e495 = gl_FragCoord_1[1u];
let _e497 = gl_FragCoord_1;
let _e502 = vec4<f32>(_e490, (_e493 - _e495), _e497.z, _e497.w).xy;
let _e504 = given.uRes;
let _e508 = ((_e502 - (_e504 * 0.5f)) / vec2(_e493));
let _e510 = given.uSize;
let _e513 = (_e508 / vec2((0.5f + _e510)));
let _e515 = given.uWorld;
let _e516 = (_e515 > 0.5f);
phi_6155_ = _e513;
if _e516 {
param_391 = _e513;
let _e517 = worldStand_f((&param_391));
phi_6155_ = _e517;
}
let _e519 = phi_6155_;
param_392 = _e519;
let _e520 = render_f((&param_392));
let _e521 = max(_e520, vec3<f32>(0f, 0f, 0f));
phi_6156_ = _e521;
if _e516 {
param_393 = _e521;
param_394 = _e508;
let _e522 = worldColour_f((&param_393), (&param_394));
phi_6156_ = _e522;
}
let _e524 = phi_6156_;
param_395 = _e524;
let _e526 = given.uHue;
param_396 = _e526;
let _e527 = hueShift_f((&param_395), (&param_396));
param_397 = _e527;
let _e528 = grade_f((&param_397));
let _e530 = given.uTime;
param_398 = (_e502 + vec2((fract(_e530) * 91.7f)));
let _e535 = hash21_f((&param_398));
let _e540 = clamp((_e528 + vec3(((_e535 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e540.x, _e540.y, _e540.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
