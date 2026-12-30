const table_0: array<f32, 5> = array<f32, 5>(1.12f, 0.94f, 0.9f, 1.2f, 1f);
const table_1: array<f32, 5> = array<f32, 5>(-0.615f, -0.36f, 0.25f, 0.6f, -0.06f);
const table_2: array<f32, 5> = array<f32, 5>(-0.41f, -0.395f, -0.395f, -0.42f, -0.405f);
const table_3: array<f32, 5> = array<f32, 5>(0.72f, 0.45f, 0.06f, 1f, 0.2f);
const table_4: array<f32, 5> = array<f32, 5>(0.03f, -0.02f, 0.015f, -0.13f, 0.02f);
const table_5: array<f32, 5> = array<f32, 5>(-0.6f, -0.31f, 0.33f, 0.04f, 0.57f);
const table_6: array<f32, 5> = array<f32, 5>(-0.09f, 0.07f, -0.05f, 0.1f, 0.03f);
const table_7: array<f32, 5> = array<f32, 5>(1.3f, 1.02f, 0.72f, 1f, 0.7f);
const table_8: array<i32, 5> = array<i32, 5>(2i, 4i, 1i, 3i, 0i);
const table_9: array<f32, 5> = array<f32, 5>(0.86f, 0.66f, 0.34f, 0.5f, 0.17f);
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
var<private> qgPx: f32;
var<private> qgDay: f32;
var<private> qgNight: f32;
var<private> qgGold: f32;
var<private> qgLush: f32;
var<private> qgBloom: f32;
var<private> qgLift: f32;
var<private> qgL: vec3<f32>;
var<private> qgSky: vec3<f32>;
var<private> qgLv: array<f32, 5>;
var<private> qgOn: array<f32, 5>;
var<private> qgPart: array<f32, 5>;
var<private> qgWilt: array<f32, 5>;
var<private> qgH: array<f32, 5>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e500 = (*p);
(*p) = fract((_e500 * vec2<f32>(105.354f, 406.228f)));
let _e503 = (*p);
let _e504 = (*p);
let _e507 = (*p);
(*p) = (_e507 + vec2(dot(_e503, (_e504 + vec2<f32>(47.04f, 47.04f)))));
let _e511 = (*p)[0u];
let _e513 = (*p)[1u];
return fract((_e511 * _e513));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*c);
let _e508 = (*c)[2u];
let _e512 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e500.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e512)) * _e508);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e502 = (*c_1);
let _e507 = (*c_1);
let _e513 = (*c_1)[2u];
let _e515 = (*c_1)[1u];
let _e518 = mix(vec4<f32>(_e502.z, _e502.y, -1f, 0.6666667f), vec4<f32>(_e507.y, _e507.z, 0f, -0.33333334f), vec4(step(_e513, _e515)));
q = _e518;
let _e521 = (*c_1)[0u];
let _e526 = (*c_1)[0u];
let _e531 = q[0u];
let _e532 = (*c_1)[0u];
r = mix(vec4<f32>(_e518.x, _e518.y, _e518.w, _e521), vec4<f32>(_e526, _e518.y, _e518.z, _e518.x), vec4(step(_e531, _e532)));
let _e537 = r[0u];
let _e539 = r[3u];
let _e541 = r[1u];
let _e543 = (_e537 - min(_e539, _e541));
let _e545 = r[2u];
let _e546 = r[3u];
let _e547 = r[1u];
let _e554 = r[0u];
let _e557 = r[0u];
return vec3<f32>(abs((_e545 + ((_e546 - _e547) / ((6f * _e543) + 0.000001f)))), (_e543 / (_e554 + 0.000001f)), _e557);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6999_: bool;
let _e504 = given.uCalm;
let _e505 = (_e504 <= 0f);
phi_6999_ = _e505;
if _e505 {
let _e507 = given.uPull;
phi_6999_ = (_e507 <= 0f);
}
let _e510 = phi_6999_;
if _e510 {
let _e511 = (*c_2);
return _e511;
}
let _e512 = (*c_2);
param = _e512;
let _e513 = gradeToHsv_f((&param));
h = _e513;
let _e515 = given.uArcMid;
let _e517 = given.uArcWide;
let _e519 = h[0u];
let _e527 = h[1u];
let _e530 = h[2u];
param_1 = vec3<f32>(fract((_e515 + (_e517 * sin((6.2831855f * (_e519 - 0.32f)))))), (_e527 * 0.9f), _e530);
let _e532 = gradeToRgb_f((&param_1));
let _e533 = (*c_2);
let _e535 = given.uPull;
(*c_2) = mix(_e533, _e532, vec3(_e535));
let _e538 = (*c_2);
let _e540 = (*c_2);
(*c_2) = mix(_e540, vec3(dot(_e538, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e504));
let _e544 = min(_e504, 0.5f);
let _e545 = (*c_2);
return ((_e545 * (1f - (0.2f * _e544))) + vec3((0.024f * _e544)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e501 = (*turn);
let _e502 = (_e501 * 6.2831855f);
let _e503 = cos(_e502);
let _e504 = (*c_3);
let _e506 = (*c_3);
let _e511 = (*c_3);
return (((_e504 * _e503) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e506) * sin(_e502))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e511)) * (1f - _e503)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e500 = (*c_4);
return dot(_e500, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7420_: f32;
var phi_7421_: vec3<f32>;
var phi_7422_: f32;
let _e504 = (*c_5);
let _e508 = given.uTouch[0u];
(*c_5) = (min(_e504, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e508)));
let _e512 = (*c_5);
let _e515 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e512, vec3((1f + (select(1.1f, 0.7f, (_e515 < 0f)) * _e515)))), vec3<f32>(0f, 0f, 0f));
let _e523 = (*c_5);
param_2 = _e523;
let _e524 = worldLight_f((&param_2));
let _e527 = given.uTouch[3u];
phi_7420_ = _e524;
if (_e527 > 0f) {
let _e529 = (*c_5);
(*c_5) = max((_e529 + vec3((_e527 * (1f - (2f * min(_e524, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e537 = (*c_5);
param_3 = _e537;
let _e538 = worldLight_f((&param_3));
phi_7420_ = _e538;
}
let _e540 = phi_7420_;
let _e542 = given.uToned;
if (_e542 > 0f) {
let _e544 = clamp(_e540, 0f, 1f);
if (_e544 < 0.5f) {
let _e548 = given.uTones[0i];
let _e551 = given.uTones[1i];
phi_7421_ = mix(_e548, _e551, vec3(smoothstep(0f, 0.5f, _e544)));
} else {
let _e557 = given.uTones[1i];
let _e560 = given.uTones[2i];
phi_7421_ = mix(_e557, _e560, vec3(smoothstep(0.5f, 1f, _e544)));
}
let _e565 = phi_7421_;
let _e566 = (*c_5);
(*c_5) = mix(_e566, _e565, vec3(_e542));
}
let _e569 = (*c_5);
param_4 = _e569;
let _e570 = worldLight_f((&param_4));
let _e572 = (*c_5);
let _e575 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e570), _e572, vec3((1f + (select(1.2f, 1f, (_e575 < 0f)) * _e575)))), vec3<f32>(0f, 0f, 0f));
let _e585 = given.uMist[3u];
if (_e585 > 0f) {
let _e588 = (*p_1)[1u];
let _e590 = clamp((0.5f + _e588), 0f, 1f);
let _e592 = given.uMistFrom;
if (_e592 < 0f) {
phi_7422_ = mix(1f, (1f - _e590), -(_e592));
} else {
phi_7422_ = mix(1f, _e590, _e592);
}
let _e599 = phi_7422_;
let _e600 = (*c_5);
let _e602 = given.uMist;
(*c_5) = mix(_e600, _e602.xyz, vec3(clamp((_e585 * mix(1f, (1.4f * _e599), abs(_e592))), 0f, 1f)));
}
let _e611 = (*c_5);
let _e613 = given.uEdge;
let _e614 = (*p_1);
return (_e611 * (1f - (_e613 * smoothstep(0.3f, 1.05f, length((_e614 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e505 = (*p_2);
let _e506 = floor(_e505);
let _e507 = (*p_2);
let _e508 = fract(_e507);
f = ((_e508 * _e508) * (vec2<f32>(3f, 3f) - (_e508 * 2f)));
param_5 = _e506;
let _e513 = hash21_f((&param_5));
param_6 = (_e506 + vec2<f32>(1f, 0f));
let _e515 = hash21_f((&param_6));
let _e517 = f[0u];
param_7 = (_e506 + vec2<f32>(0f, 1f));
let _e520 = hash21_f((&param_7));
param_8 = (_e506 + vec2<f32>(1f, 1f));
let _e522 = hash21_f((&param_8));
let _e523 = f[0u];
let _e526 = f[1u];
return mix(mix(_e513, _e515, _e517), mix(_e520, _e522, _e523), _e526);
}
fn qgEdge_f(d: ptr<function, f32>) -> f32 {
let _e500 = (*d);
let _e502 = qgPx;
return clamp((0.5f + ((0.5f * _e500) / _e502)), 0f, 1f);
}
fn qgUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e502 = (*x);
let _e503 = (*a);
let _e505 = (*b);
let _e506 = (*a);
(*x) = clamp(((_e502 - _e503) / (_e505 - _e506)), 0f, 1f);
let _e510 = (*x);
let _e511 = (*x);
let _e513 = (*x);
return ((_e510 * _e511) * (3f - (2f * _e513)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e500 = (*n);
return fract((sin((_e500 * 127.1f)) * 43758.547f));
}
fn qgRoots_f(q_1: ptr<function, vec2<f32>>, w: ptr<function, f32>, count: ptr<function, f32>, seed: ptr<function, f32>, grow: ptr<function, f32>, thick: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
let _e511 = (*q_1)[0u];
let _e512 = (*w);
let _e515 = (*q_1)[1u];
let _e517 = (*seed);
let _e522 = (*count);
let _e523 = (((_e511 / _e512) + (0.07f * sin(((_e515 * 38f) + _e517)))) * _e522);
let _e524 = floor(_e523);
let _e525 = (*seed);
param_9 = (_e524 + (_e525 * 7.3f));
let _e528 = hash11_f((&param_9));
let _e535 = (*w);
let _e537 = (*count);
let _e543 = (*grow);
let _e544 = ((0.05f + (0.13f * fract((_e528 * 41f)))) * _e543);
param_10 = (0.19600001f - _e544);
param_11 = (0.26f - _e544);
let _e548 = (*q_1)[1u];
param_12 = _e548;
let _e549 = qgUp_f((&param_10), (&param_11), (&param_12));
let _e550 = (*thick);
let _e553 = (*w);
param_13 = ((((0.0021f * _e550) * _e549) * min((_e553 * 13f), 1f)) - ((abs(((fract(_e523) - 0.5f) + (0.35f * (_e528 - 0.5f)))) * _e535) / _e537));
let _e558 = qgEdge_f((&param_13));
let _e561 = (*count);
return ((_e558 * step(abs((_e524 + 0.5f)), _e561)) * step(0.001f, _e549));
}
fn qgGlass_f(y: ptr<function, f32>) -> f32 {
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
let _e509 = (*y);
let _e510 = (_e509 - 0.07f);
let _e511 = (_e510 * 13.333333f);
let _e514 = given.uOwn[6i];
if (_e514 < 0f) {
param_14 = 0.19f;
param_15 = 0.265f;
let _e521 = (*y);
param_16 = _e521;
let _e522 = qgUp_f((&param_14), (&param_15), (&param_16));
let _e525 = (*y);
param_17 = 0.212f;
param_18 = 0.216f;
let _e528 = (*y);
param_19 = _e528;
let _e529 = qgUp_f((&param_17), (&param_18), (&param_19));
return mix(((0.031f + (0.057f * exp(((_e510 * -13.333333f) * _e511)))) + (0.032f * _e522)), ((0.056f + (0.11f * _e525)) + (0.008f * _e529)), max(-(_e514), 0f));
}
param_20 = 0.19f;
param_21 = 0.265f;
let _e540 = (*y);
param_22 = _e540;
let _e541 = qgUp_f((&param_20), (&param_21), (&param_22));
return ((0.031f + (0.057f * exp(((_e510 * -13.333333f) * _e511)))) + (0.032f * _e541));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e500 = (*x_1);
let _e502 = (clamp(_e500, 0f, 1f) * 15f);
let _e504 = i32(floor(_e502));
let _e507 = given.uBands[_e504];
let _e512 = given.uBands[min((_e504 + 1i), 15i)];
return mix(_e507, _e512, fract(_e502));
}
fn qgLay_f(l: ptr<function, vec4<f32>>, c_6: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) {
let _e502 = (*l);
let _e503 = (*c_6);
let _e508 = (*a_1);
(*l) = mix(_e502, vec4<f32>(_e503.x, _e503.y, _e503.z, 1f), vec4(clamp(_e508, 0f, 1f)));
return;
}
fn qgDye_f(k: ptr<function, i32>) -> vec3<f32> {
let _e500 = (*k);
let _e503 = given.uKind[_e500];
let _e504 = (*k);
let _e508 = given.uKind[_e504][0u];
let _e509 = (*k);
let _e513 = given.uKind[_e509][1u];
let _e514 = (*k);
let _e518 = given.uKind[_e514][2u];
return (mix((_e503 / vec3(max(max(_e508, max(_e513, _e518)), 0.2f))), vec3<f32>(0.85f, 0.68f, 0.7f), vec3<f32>(0.36f, 0.36f, 0.36f)) * 0.93f);
}
fn qgVase_f(l_1: ptr<function, vec4<f32>>, k_1: ptr<function, i32>, p_3: ptr<function, vec2<f32>>) {
var q_2: vec2<f32>;
var qb: vec2<f32>;
var param_23: i32;
var front: vec4<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: vec4<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: vec4<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec4<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var up: vec2<f32>;
var hq: vec2<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var m: vec2<f32>;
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
var param_60: vec4<f32>;
var param_61: vec3<f32>;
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
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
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
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec4<f32>;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec2<f32>;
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
var param_120: vec4<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec4<f32>;
var param_130: vec3<f32>;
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
var param_147: vec4<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var phi_7381_: f32;
var phi_4427_: bool;
var phi_7382_: i32;
var phi_4773_: bool;
var phi_4780_: bool;
var phi_4788_: bool;
var phi_7383_: i32;
var phi_7401_: f32;
var phi_7403_: f32;
var phi_7388_: vec3<f32>;
var phi_7384_: i32;
var phi_5236_: bool;
var local: vec3<f32>;
var local_1: vec3<f32>;
var phi_7392_: f32;
var phi_7391_: vec3<f32>;
var phi_7394_: f32;
var phi_7395_: f32;
var phi_7398_: f32;
var phi_7399_: f32;
var local_2: vec3<f32>;
let _e640 = (*k_1);
let _e642 = table_0[_e640];
let _e643 = (*k_1);
let _e644 = f32(_e643);
let _e645 = (*k_1);
let _e647 = qgLv[_e645];
let _e648 = qgPx;
let _e649 = (*k_1);
if (_e649 == 3i) {
phi_7381_ = 1f;
} else {
let _e653 = given.uOwn[1i];
phi_7381_ = clamp((1f + _e653), 0f, 1f);
}
let _e657 = phi_7381_;
let _e658 = max(_e657, 0.05f);
let _e659 = (*p_3);
let _e660 = (*k_1);
let _e662 = table_1[_e660];
let _e663 = (*k_1);
let _e665 = table_2[_e663];
let _e669 = ((_e659 - vec2<f32>(_e662, _e665)) / vec2(_e642));
q_2 = _e669;
let _e671 = q_2[0u];
let _e673 = q_2[1u];
let _e678 = ((vec2<f32>(_e671, (_e673 - 0.2f)) / vec2(_e658)) + vec2<f32>(0f, 0.2f));
qb = _e678;
let _e679 = (*k_1);
let _e681 = table_3[_e679];
let _e683 = given.uTravel;
let _e692 = (*k_1);
let _e694 = qgOn[_e692];
let _e697 = (*k_1);
let _e699 = qgPart[_e697];
let _e702 = qgBloom;
let _e707 = given.uOwn[2i];
let _e711 = clamp((((((_e681 + (0.1f * sin((((_e683 * 6.2831855f) / (190f + (21f * _e644))) + _e644)))) + (0.2f * _e694)) + (0.04f * _e699)) + (0.75f * _e702)) - clamp(-(_e707), 0f, 1f)), 0f, 1f);
let _e712 = (*k_1);
param_23 = _e712;
let _e713 = qgDye_f((&param_23));
let _e720 = (mix(vec3<f32>(0.3f, 0.46f, 0.2f), vec3<f32>(0.24f, 0.43f, 0.27f), vec3(fract((_e644 * 0.37f)))) * (1f + (0.2f * _e647)));
let _e721 = (_e648 / _e642);
qgPx = (_e721 / _e658);
let _e723 = (*k_1);
let _e725 = table_4[_e723];
let _e727 = given.uTime;
let _e735 = qgLush;
let _e738 = (((_e725 * (1f + (0.05f * sin(((_e727 * 0.21f) + _e644))))) * _e711) * (1f - (0.45f * _e735)));
let _e741 = qgLush;
let _e745 = (0.1f * _e711);
let _e747 = qgLush;
let _e750 = ((0.13f + (0.09f * _e747)) * _e711);
let _e751 = (0.03f + _e750);
let _e753 = qb[1u];
let _e756 = (max((_e753 - 0.31f), 0f) * 4f);
let _e758 = qb[0u];
let _e761 = (_e758 - ((_e738 * _e756) * _e756));
let _e762 = qb[1u];
let _e763 = (_e762 > 0.28f);
phi_4427_ = _e763;
if _e763 {
let _e764 = qb[1u];
phi_4427_ = (_e764 < 0.75f);
}
let _e767 = phi_4427_;
let _e768 = (_e657 > 0.05f);
let _e769 = (_e767 && _e768);
front = vec4<f32>(0f, 0f, 0f, 0f);
phi_7382_ = 0i;
loop {
let _e771 = phi_7382_;
if ((_e771 < 6i) && _e769) {
let _e774 = f32(_e771);
param_24 = vec2<f32>(_e774, (_e644 + 0.7f));
let _e777 = hash21_f((&param_24));
let _e791 = (select(1f, -1f, ((_e771 - (i32(floor((f32(_e771) / f32(2i)))) * 2i)) == 0i)) * (0.3f + (0.7f * fract((_e777 * 9f)))));
let _e798 = (((((0.06f + (0.15f * _e711)) * (1f + (0.45f * _e741))) * (0.75f + (0.5f * _e777))) * select(1.15f, 0.8f, (_e771 == 3i))) + 0.05f);
let _e799 = qb[1u];
let _e803 = clamp(((_e799 + -0.29f) / _e798), 0f, 1f);
let _e804 = sqrt(_e803);
let _e808 = given.uPad;
let _e812 = qgLush;
let _e822 = ((_e791 * (((0.02f + (0.075f * _e711)) + ((0.03f * _e808) * _e647)) + (0.03f * _e812))) * (1f + (0.04f * sin((((_e727 * 0.27f) + _e774) + _e644)))));
let _e825 = (((_e822 * 1.5f) * _e804) / _e798);
let _e836 = given.uOwn[3i];
let _e842 = (((0.0135f * (0.7f + (0.7f * _e803))) * sqrt((1f - ((_e803 * _e803) * _e803)))) * (1f + ((0.6f * _e836) * select(1f, 1.1f, (_e836 < 0f)))));
let _e843 = qb[0u];
let _e854 = ((((_e843 - ((_e822 * _e803) * _e804)) - (0.006f * _e791)) / sqrt((1f + (_e825 * _e825)))) / max(_e842, 0.0001f));
let _e855 = abs(_e854);
let _e856 = min(_e855, 4f);
let _e859 = qgDay;
param_25 = 0f;
param_26 = 0.2f;
param_27 = _e856;
let _e861 = qgUp_f((&param_25), (&param_26), (&param_27));
param_28 = ((1f - _e855) * _e842);
let _e870 = qgEdge_f((&param_28));
let _e874 = ((_e870 * step(0.001f, _e803)) * step(_e803, 0.999f));
let _e875 = (_e771 < 3i);
param_29 = 0f;
param_30 = 0.35f;
param_31 = _e803;
let _e890 = qgUp_f((&param_29), (&param_30), (&param_31));
param_32 = 0.12f;
param_33 = 0f;
param_34 = _e856;
let _e894 = qgUp_f((&param_32), (&param_33), (&param_34));
let _e898 = qgL;
let _e899 = (((mix(((_e720 * select(1f, 0.8f, _e875)) * (0.62f + (0.5f * ((0.5f + (((0.5f * sign(_e854)) * _e859) * _e861)) + (0.1f * cos((_e856 * 17f))))))), ((_e720 * vec3<f32>(1.7f, 1.5f, 0.8f)) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(((0.2f + (0.25f * _e647)) * (0.5f + (0.5f * _e803))))) * (0.6f + (0.4f * _e890))) + vec3((0.05f * _e894))) * _e898);
if _e875 {
let _e900 = (*l_1);
param_35 = _e900;
param_36 = _e899;
param_37 = _e874;
qgLay_f((&param_35), (&param_36), (&param_37));
let _e901 = param_35;
(*l_1) = _e901;
} else {
let _e902 = front;
param_38 = _e902;
param_39 = _e899;
param_40 = _e874;
qgLay_f((&param_38), (&param_39), (&param_40));
let _e903 = param_38;
front = _e903;
}
continue;
} else {
break;
}
continuing {
phi_7382_ = (_e771 + 1i);
}
}
if _e769 {
let _e907 = qgDay;
let _e914 = qgL;
param_41 = (0.006f - abs(_e761));
let _e918 = qgEdge_f((&param_41));
let _e919 = qb[1u];
let _e923 = (*l_1);
param_42 = _e923;
param_43 = (((_e720 * 1.35f) * (0.8f + (0.3f * clamp((0.5f - ((_e761 * 80f) * _e907)), 0f, 1f)))) * _e914);
param_44 = (_e918 * step(_e919, (_e750 + 0.34f)));
qgLay_f((&param_42), (&param_43), (&param_44));
let _e924 = param_42;
(*l_1) = _e924;
}
let _e925 = (_e738 * _e751);
let _e928 = normalize(vec2<f32>((_e925 * 32f), 1f));
up = _e928;
let _e933 = (_e678 - vec2<f32>(((_e925 * _e751) * 16f), (_e750 + 0.34f)));
let _e935 = up[1u];
let _e937 = up[0u];
let _e942 = vec2<f32>(dot(_e933, vec2<f32>(_e935, -(_e937))), dot(_e933, _e928));
hq = _e942;
let _e947 = given.uOwn[3i];
let _e948 = clamp(_e947, 0f, 1f);
let _e949 = (0.25f * _e948);
let _e951 = ((0.016f + (0.036f * _e711)) * (1f + _e949));
let _e953 = hq[1u];
let _e958 = clamp(-(_e947), 0f, 1f);
phi_4773_ = _e769;
if _e769 {
let _e960 = hq[0u];
phi_4773_ = (abs(_e960) < ((_e951 * 1.4f) + 0.025f));
}
let _e966 = phi_4773_;
phi_4780_ = _e966;
if _e966 {
let _e967 = hq[1u];
phi_4780_ = (_e967 > -0.03f);
}
let _e970 = phi_4780_;
phi_4788_ = _e970;
if _e970 {
let _e971 = hq[1u];
phi_4788_ = (_e971 < (_e745 + 0.089999996f));
}
let _e975 = phi_4788_;
phi_7383_ = 0i;
loop {
let _e977 = phi_7383_;
if ((_e977 < 15i) && _e975) {
let _e980 = (_e977 / 3i);
if (_e980 < 4i) {
phi_7401_ = (f32((((_e980 - (i32(floor((f32(_e980) / f32(2i)))) * 2i)) * 2i) - 1i)) * select(1f, 2f, (_e980 < 2i)));
} else {
phi_7401_ = 0f;
}
let _e996 = phi_7401_;
let _e1006 = ((floor(((_e953 * 46.511627f) + 0.5f)) + 1f) - f32((_e977 - (i32(floor((f32(_e977) / f32(3i)))) * 3i))));
let _e1007 = (_e1006 * 0.0215f);
let _e1008 = (_e1007 / (0.06f + _e745));
let _e1016 = ((_e996 * 0.66f) + (((_e1006 - (floor((_e1006 / 2f)) * 2f)) - 0.5f) * 0.5f));
let _e1017 = cos(_e1016);
let _e1018 = sin(_e1016);
param_45 = vec2<f32>((_e1006 + 3f), (_e996 + (_e644 * 3f)));
let _e1023 = hash21_f((&param_45));
param_46 = _e1008;
let _e1027 = band_f((&param_46));
let _e1034 = clamp((((((_e711 * 1.7f) - (_e1008 * 0.9f)) + (0.5f * (_e1027 - 0.15f))) + (0.15f * _e1023)) - 0.1f), 0f, 1f);
m = (_e942 - vec2<f32>(((_e951 * mix((1f - ((0.5f * _e1008) * _e1008)), (0.35f + (1.15f * sqrt(clamp(((4f * _e1008) * (1f - _e1008)), 0f, 1f)))), _e948)) * _e1018), ((_e1007 + ((_e1023 - 0.5f) * 0.008f)) - (0.006f * _e1034))));
let _e1057 = m[0u];
m[0u] = (_e1057 / max(0.5f, _e1017));
let _e1059 = m;
let _e1060 = length(_e1059);
let _e1069 = ((clamp((7f - (7f * _e1008)), 0f, 1f) * mix(0.012f, 0.0245f, _e1034)) * ((0.9f + (0.2f * _e1023)) + _e949));
let _e1072 = min((_e1060 / max(_e1069, 0.0001f)), 1f);
let _e1074 = m[1u];
let _e1075 = m[0u];
let _e1082 = abs(cos(((atan2(_e1074, (_e1075 + 0.00001f)) * 3f) + (_e1023 * 5f))));
param_47 = 0.1f;
param_48 = 0.6f;
param_49 = _e1034;
let _e1089 = qgUp_f((&param_47), (&param_48), (&param_49));
let _e1093 = m[1u];
let _e1094 = (_e1069 + 0.0001f);
param_50 = 0.05f;
param_51 = 0.9f;
param_52 = _e1072;
let _e1103 = qgUp_f((&param_50), (&param_51), (&param_52));
param_53 = 0.9f;
param_54 = 1f;
param_55 = _e1082;
let _e1109 = qgUp_f((&param_53), (&param_54), (&param_55));
let _e1117 = qgDay;
let _e1120 = m[1u];
param_56 = 0.2f;
param_57 = 0.12f;
param_58 = _e1072;
let _e1128 = qgUp_f((&param_56), (&param_57), (&param_58));
let _e1132 = qgL;
if ((_e1008 > -0.02f) && (_e1008 < 1.02f)) {
param_59 = (((_e1069 * mix(1f, (mix(0.5f, 0.2f, _e958) + (mix(0.5f, 0.85f, _e958) * mix(sqrt(_e1082), _e1082, _e958))), _e1089)) - _e1060) * 0.8f);
let _e1142 = qgEdge_f((&param_59));
phi_7403_ = _e1142;
} else {
phi_7403_ = 0f;
}
let _e1144 = phi_7403_;
let _e1145 = (*l_1);
param_60 = _e1145;
param_61 = ((mix((mix((mix(vec3<f32>(0.36f, 0.5f, 0.25f), _e713, vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.75f + (0.5f * clamp((0.5f + (_e1093 / _e1094)), 0f, 1f)))), mix((_e713 * 0.5f), mix(_e713, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(_e1103)), vec3(_e1034)) * ((1f - (((0.4f * _e1034) * _e1109) * (1f - _e1072))) * (((0.72f + (0.3f * _e1017)) + ((0.12f * _e1018) * _e1117)) + (0.12f * clamp((_e1120 / _e1094), 0f, 1f))))), vec3<f32>(0.97f, 0.93f, 0.7f), vec3(((0.8f * _e1034) * _e1128))) * _e1132) * (0.95f + (0.15f * _e647)));
param_62 = _e1144;
qgLay_f((&param_60), (&param_61), (&param_62));
let _e1146 = param_60;
(*l_1) = _e1146;
continue;
} else {
break;
}
continuing {
phi_7383_ = (_e977 + 1i);
}
}
let _e1148 = (*l_1);
let _e1150 = front;
let _e1153 = front[3u];
let _e1157 = front[3u];
let _e1159 = mix(_e1148.xyz, (_e1150.xyz / vec3(max(_e1153, 0.001f))), vec3(_e1157));
(*l_1)[0u] = _e1159.x;
(*l_1)[1u] = _e1159.y;
(*l_1)[2u] = _e1159.z;
qgPx = _e721;
let _e1166 = q_2[1u];
param_63 = _e1166;
let _e1167 = qgGlass_f((&param_63));
let _e1168 = q_2[0u];
let _e1169 = (_e1168 / _e1167);
let _e1171 = min(abs(_e1169), 1f);
let _e1172 = q_2[1u];
let _e1174 = q_2[0u];
param_64 = ((_e1167 - abs(_e1174)) * 0.8f);
let _e1178 = qgEdge_f((&param_64));
param_65 = (0.275f - _e1172);
let _e1180 = qgEdge_f((&param_65));
let _e1182 = q_2[1u];
param_66 = _e1182;
let _e1183 = qgEdge_f((&param_66));
let _e1184 = ((_e1178 * _e1180) * _e1183);
let _e1187 = sqrt((1f - (_e1171 * _e1171)));
let _e1188 = (1f - _e1187);
let _e1189 = q_2[1u];
param_67 = (0.2f - _e1189);
let _e1191 = qgEdge_f((&param_67));
let _e1196 = (0.25f * _e647);
let _e1198 = given.uEnergy;
let _e1203 = mix(vec3<f32>(0.9f, 0.95f, 0.94f), ((_e713 * 0.85f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(((0.45f + (0.25f * _e1188)) + (_e1196 * (0.6f + _e1198)))));
let _e1204 = (*l_1);
param_68 = 0.66f;
param_69 = 1f;
param_70 = _e1171;
let _e1213 = qgUp_f((&param_68), (&param_69), (&param_70));
let _e1222 = given.uDrone;
let _e1227 = q_2[1u];
let _e1231 = abs(((_e1227 - 0.201f) - (0.006f * _e1188)));
phi_7388_ = ((_e1204.xyz * mix(vec3<f32>(0.97f, 0.97f, 0.97f), _e1203, vec3((0.45f + (0.5f * _e1191))))) * (1f - ((0.5f + (0.2f * _e1191)) * _e1213)));
phi_7384_ = 0i;
loop {
let _e1233 = phi_7388_;
let _e1235 = phi_7384_;
local = _e1233;
local_1 = _e1233;
let _e1236 = (_e1235 < 2i);
phi_5236_ = _e1236;
if _e1236 {
let _e1237 = q_2[1u];
phi_5236_ = (_e1237 < 0.21f);
}
let _e1240 = phi_5236_;
if (_e1240 && (_e1184 > 0f)) {
let _e1243 = f32(_e1235);
let _e1248 = qgL;
let _e1251 = (0.2f * _e1243);
param_71 = 0.93f;
param_72 = 0.84f;
param_73 = _e1171;
let _e1253 = qgUp_f((&param_71), (&param_72), (&param_73));
param_74 = _e669;
param_75 = (_e1167 * (0.92f - (0.06f * _e1243)));
param_76 = (7f + _e1243);
param_77 = ((_e644 + 0.3f) + (4.8f * _e1243));
param_78 = ((((0.55f + (0.35f * _e711)) + _e1196) * _e657) * (0.8f + _e1251));
param_79 = ((1f + (0.7f * _e1222)) * (0.75f + (0.1f * _e1243)));
let _e1267 = qgRoots_f((&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
local_2 = mix(_e1233, ((mix((vec3<f32>(0.78f, 0.78f, 0.7f) * mix(vec3<f32>(1f, 1f, 1f), _e1203, vec3<f32>(0.5f, 0.5f, 0.5f))), vec3<f32>(0.97f, 0.96f, 0.9f), vec3(_e1243)) * _e1248) * (0.65f + (0.35f * _e1187))), vec3((((0.7f + _e1251) * _e1253) * _e1267)));
continue;
} else {
break;
}
continuing {
let _e1487 = local_2;
phi_7388_ = _e1487;
phi_7384_ = (_e1235 + 1i);
}
}
let _e1273 = local;
param_80 = 0.005f;
param_81 = 0f;
param_82 = _e1231;
let _e1275 = qgUp_f((&param_80), (&param_81), (&param_82));
let _e1279 = local_1;
let _e1280 = mix(_e1279, (_e1273 * 0.55f), vec3((0.7f * _e1275)));
let _e1283 = given.uOwn[6i];
let _e1284 = (_e1283 < 0f);
phi_7392_ = _e1231;
phi_7391_ = _e1280;
if _e1284 {
let _e1288 = (_e644 * 9f);
let _e1290 = q_2[1u];
param_83 = vec2<f32>(((_e1169 * 2f) + _e1288), (_e1290 * 17f));
let _e1293 = noise_f((&param_83));
let _e1298 = q_2[1u];
param_84 = vec2<f32>(((_e1169 * 13f) + _e1288), (_e1298 * 110f));
let _e1301 = noise_f((&param_84));
let _e1308 = qgDay;
param_85 = 0.195f;
param_86 = 0.212f;
let _e1312 = q_2[1u];
param_87 = _e1312;
let _e1313 = qgUp_f((&param_85), (&param_86), (&param_87));
param_88 = 0.212f;
param_89 = 0.216f;
let _e1315 = q_2[1u];
param_90 = _e1315;
let _e1316 = qgUp_f((&param_88), (&param_89), (&param_90));
let _e1321 = qgL;
let _e1322 = ((((mix(vec3<f32>(0.62f, 0.36f, 0.25f), (_e713 * 0.8f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.78f + (0.24f * _e1293)) + (0.08f * _e1301))) * ((0.4f + (0.62f * _e1187)) + ((0.3f * _e1169) * _e1308))) * (1f - ((0.4f * _e1313) * (1f - _e1316)))) * _e1321);
let _e1329 = max(-(_e1283), 0f);
param_91 = 0f;
param_92 = 0.6f;
param_93 = _e1329;
let _e1330 = qgUp_f((&param_91), (&param_92), (&param_93));
phi_7392_ = (_e1231 + _e1329);
phi_7391_ = mix(_e1280, vec4<f32>(_e1322.x, _e1322.y, _e1322.z, 1f).xyz, vec3(_e1330));
}
let _e1335 = phi_7392_;
let _e1337 = phi_7391_;
let _e1338 = qgL;
param_94 = 0.002f;
param_95 = 0f;
param_96 = _e1335;
let _e1340 = qgUp_f((&param_94), (&param_95), (&param_96));
param_97 = 0f;
param_98 = 0.02f;
let _e1344 = q_2[1u];
param_99 = _e1344;
let _e1345 = qgUp_f((&param_97), (&param_98), (&param_99));
let _e1349 = (*l_1);
param_100 = _e1349;
param_101 = (mix(_e1337, (_e1338 * 0.97f), vec3((0.7f * _e1340))) * (0.65f + (0.35f * _e1345)));
param_102 = _e1184;
qgLay_f((&param_100), (&param_101), (&param_102));
let _e1350 = param_100;
(*l_1) = _e1350;
let _e1351 = qb[1u];
let _e1354 = clamp(((_e1351 - 0.196f) * 7.142857f), 0f, 1f);
param_103 = 0.6f;
param_104 = 1f;
param_105 = _e1354;
let _e1364 = qgUp_f((&param_103), (&param_104), (&param_105));
let _e1367 = ((((0.057f * sqrt(((4f * _e1354) * (1f - _e1354)))) * (1f - ((0.3f * _e1354) * _e1354))) + (0.01f * _e1364)) + 0.001f);
let _e1368 = qb[0u];
let _e1370 = clamp((_e1368 / _e1367), -0.99f, 0.99f);
param_106 = vec2<f32>(((asin(_e1370) * 11f) + (_e644 * 5f)), (_e1354 * 3f));
let _e1377 = noise_f((&param_106));
param_107 = 0.62f;
param_108 = 0.95f;
param_109 = _e1377;
let _e1383 = qgUp_f((&param_107), (&param_108), (&param_109));
param_110 = 0.2f;
param_111 = 0f;
param_112 = _e1354;
let _e1385 = qgUp_f((&param_110), (&param_111), (&param_112));
let _e1397 = qgDay;
let _e1401 = qgL;
if (((_e1354 > 0f) && (_e1354 < 1f)) && _e768) {
let _e1407 = qb[0u];
param_113 = ((_e1367 - abs(_e1407)) * _e657);
let _e1411 = qgEdge_f((&param_113));
if _e1284 {
param_114 = 0.268f;
param_115 = 0.274f;
let _e1412 = q_2[1u];
param_116 = _e1412;
let _e1413 = qgUp_f((&param_114), (&param_115), (&param_116));
param_117 = 0f;
param_118 = 0.6f;
param_119 = max(-(_e1283), 0f);
let _e1416 = qgUp_f((&param_117), (&param_118), (&param_119));
phi_7394_ = mix(1f, _e1413, _e1416);
} else {
phi_7394_ = 1f;
}
let _e1419 = phi_7394_;
phi_7395_ = (_e1411 * _e1419);
} else {
phi_7395_ = 0f;
}
let _e1422 = phi_7395_;
let _e1423 = (*l_1);
param_120 = _e1423;
param_121 = ((mix((mix(vec3<f32>(0.46f, 0.31f, 0.24f), (_e713 * vec3<f32>(0.5f, 0.4f, 0.45f)), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.7f + (0.45f * _e1377))), vec3<f32>(0.8f, 0.7f, 0.52f), vec3((0.5f * (_e1383 + _e1385)))) * ((0.5f + (0.55f * sqrt((1f - (_e1370 * _e1370))))) + ((0.25f * _e1370) * _e1397))) * _e1401);
param_122 = _e1422;
qgLay_f((&param_120), (&param_121), (&param_122));
let _e1424 = param_120;
(*l_1) = _e1424;
phi_7398_ = _e1184;
if _e1284 {
param_123 = 0f;
param_124 = 0.6f;
param_125 = max(-(_e1283), 0f);
let _e1427 = qgUp_f((&param_123), (&param_124), (&param_125));
phi_7398_ = (_e1184 * (1f - _e1427));
}
let _e1431 = phi_7398_;
let _e1432 = qgL;
param_126 = 0.195f;
param_127 = 0.21f;
let _e1437 = q_2[1u];
param_128 = _e1437;
let _e1438 = qgUp_f((&param_126), (&param_127), (&param_128));
let _e1440 = (*l_1);
param_129 = _e1440;
param_130 = (_e1203 * _e1432);
param_131 = ((_e1431 * (0.18f + (0.2f * _e1188))) * _e1438);
qgLay_f((&param_129), (&param_130), (&param_131));
let _e1441 = param_129;
(*l_1) = _e1441;
param_132 = 0.16f;
param_133 = 0f;
param_134 = abs((_e1169 + 0.58f));
let _e1444 = qgUp_f((&param_132), (&param_133), (&param_134));
param_135 = 0.02f;
param_136 = 0.06f;
let _e1445 = q_2[1u];
param_137 = _e1445;
let _e1446 = qgUp_f((&param_135), (&param_136), (&param_137));
param_138 = 0.16f;
param_139 = 0.12f;
let _e1448 = q_2[1u];
param_140 = _e1448;
let _e1449 = qgUp_f((&param_138), (&param_139), (&param_140));
param_141 = 0.2f;
param_142 = 0.23f;
let _e1450 = q_2[1u];
param_143 = _e1450;
let _e1451 = qgUp_f((&param_141), (&param_142), (&param_143));
param_144 = 0.004f;
param_145 = 0f;
param_146 = abs((_e1172 + -0.272f));
let _e1456 = qgUp_f((&param_144), (&param_145), (&param_146));
let _e1459 = qgL;
let _e1464 = (*k_1);
if (_e1464 == 4i) {
let _e1467 = given.uHits;
phi_7399_ = _e1467;
} else {
phi_7399_ = 0f;
}
let _e1469 = phi_7399_;
let _e1474 = (*l_1);
param_147 = _e1474;
param_148 = min((_e1459 * 1.1f), vec3<f32>(1f, 1f, 1f));
param_149 = (_e1431 * clamp(((((_e1444 * _e1446) * (_e1449 + _e1451)) + (0.8f * _e1456)) * ((0.6f + (0.3f * _e647)) + _e1469)), 0f, 1f));
qgLay_f((&param_147), (&param_148), (&param_149));
let _e1475 = param_147;
(*l_1) = _e1475;
qgPx = _e648;
return;
}
fn qgPane_f(p_4: ptr<function, vec2<f32>>, c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var m_1: vec2<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var q_3: vec2<f32>;
var param_160: vec2<f32>;
var phi_7406_: i32;
let _e515 = given.uTexture;
let _e519 = given.uKeys;
let _e524 = given.uOwn[5i];
let _e529 = given.uMic;
phi_7406_ = 0i;
loop {
let _e536 = phi_7406_;
if (_e536 < 2i) {
let _e539 = select(15f, 34f, (_e536 == 0i));
let _e540 = (*p_4);
let _e545 = ((_e540 * _e539) + vec2((f32(_e536) * 3.3f)));
m_1 = (fract(_e545) - vec2<f32>(0.5f, 0.5f));
param_150 = (floor(_e545) + vec2<f32>(9f, 9f));
let _e550 = hash21_f((&param_150));
let _e552 = fract((_e550 * 61f));
let _e554 = fract((_e550 * 877f));
param_151 = _e552;
param_152 = (_e552 + 0.25f);
param_153 = clamp(((((0.25f + (0.5f * _e515)) + (0.4f * _e519)) - (0.6f * clamp(_e524, 0f, 1f))) + (0.2f * _e529)), 0f, 1f);
let _e558 = qgUp_f((&param_151), (&param_152), (&param_153));
let _e559 = ((0.12f + (0.2f * _e554)) * _e558);
let _e565 = m_1;
m_1 = (_e565 + ((vec2<f32>(_e554, fract((_e550 * 313f))) - vec2<f32>(0.5f, 0.5f)) * 0.34f));
let _e568 = m_1[0u];
m_1[0u] = (_e568 * 1.1f);
let _e571 = qgPx;
let _e576 = m_1;
param_154 = _e559;
param_155 = ((_e559 - ((_e539 * _e571) * 2f)) - 0.001f);
param_156 = length(_e576);
let _e578 = qgUp_f((&param_154), (&param_155), (&param_156));
let _e579 = (step(0.02f, _e559) * _e578);
let _e580 = (*c_7);
let _e581 = (*c_7);
let _e584 = (*c_7);
let _e587 = m_1[1u];
(*c_7) = mix(_e580, mix(((_e581 * 1.2f) + vec3<f32>(0.05f, 0.05f, 0.05f)), (_e584 * 0.7f), vec3(clamp((0.5f + ((0.5f * _e587) / max(_e559, 0.02f))), 0f, 1f))), vec3((0.75f * _e579)));
let _e601 = m_1;
param_157 = ((_e559 * 0.4f) + 0.001f);
param_158 = 0f;
param_159 = length((_e601 - (vec2<f32>(-0.3f, 0.4f) * _e559)));
let _e605 = qgUp_f((&param_157), (&param_158), (&param_159));
let _e607 = (*c_7);
(*c_7) = (_e607 + vec3(((0.3f * _e579) * _e605)));
continue;
} else {
break;
}
continuing {
phi_7406_ = (_e536 + 1i);
}
}
let _e612 = (*p_4)[0u];
let _e617 = (*p_4)[1u];
let _e619 = vec2<f32>((abs((_e612 + 0.2f)) - 1f), (_e617 + 0.6f));
q_3 = _e619;
let _e620 = length(_e619);
let _e622 = q_3[1u];
let _e624 = q_3[0u];
let _e628 = (*p_4)[0u];
let _e633 = (atan2(_e622, (_e624 - 0.0001f)) + (0.08f * sin(((_e620 * 13f) + (3f * _e628)))));
param_160 = vec2<f32>((_e633 * 15f), (_e620 * 3f));
let _e637 = noise_f((&param_160));
let _e640 = abs(((2f * _e637) - 1f));
let _e647 = abs(sin((((_e633 * 70f) + (_e620 * 95f)) + (_e640 * 9f))));
let _e648 = (*c_7);
return mix(_e648, vec3<f32>(0.93f, 0.96f, 0.98f), vec3(((clamp(-(_e524), 0f, 1f) * clamp((1.4f - (_e620 * 1.1f)), 0f, 1f)) * (0.35f + (0.6f * max(exp((_e640 * -7f)), (0.8f * exp((_e647 * -5f)))))))));
}
fn qgMoon_f(q_4: ptr<function, vec2<f32>>, c_8: ptr<function, vec3<f32>>, r_1: ptr<function, f32>) -> vec3<f32> {
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var phi_7183_: vec3<f32>;
let _e507 = (*q_4);
let _e508 = length(_e507);
let _e510 = given.uVar;
let _e514 = (*q_4);
param_161 = ((_e514 * 7f) + vec2<f32>(3f, 3f));
let _e517 = noise_f((&param_161));
let _e520 = (*q_4);
param_162 = (_e520 * 19f);
let _e522 = noise_f((&param_162));
let _e526 = qgSky;
let _e531 = given.uLevel;
let _e534 = ((((vec3<f32>(0.95f, 0.91f, 0.8f) * (1f + (0.3f * _e510))) * ((0.86f + (0.1f * _e517)) + (0.07f * _e522))) * mix(vec3<f32>(1f, 1f, 1f), (_e526 * 1.3f), vec3<f32>(0.4f, 0.4f, 0.4f))) * (0.94f + (0.06f * _e531)));
let _e537 = given.uOwn[0i];
phi_7183_ = _e534;
if (_e537 > 0f) {
let _e539 = (*r_1);
param_163 = -(_e539);
let _e541 = (*r_1);
param_164 = _e541;
let _e543 = (*q_4)[1u];
param_165 = _e543;
let _e544 = qgUp_f((&param_163), (&param_164), (&param_165));
let _e550 = qgGold;
phi_7183_ = mix(_e534, (mix(vec3<f32>(1.02f, 0.66f, 0.34f), vec3<f32>(1.05f, 0.95f, 0.72f), vec3(_e544)) * (0.94f + (0.08f * _e531))), vec3(_e550));
}
let _e554 = phi_7183_;
let _e557 = given.uOwn[7i];
let _e559 = max(-(_e557), 0f);
let _e562 = given.uHits;
let _e566 = (*r_1);
let _e568 = max((_e508 - _e566), 0f);
let _e573 = (*c_8);
(*c_8) = (_e573 + (((_e554 * _e559) * (0.22f + (0.25f * _e562))) * exp((_e568 * -5f))));
let _e575 = (*c_8);
let _e576 = (*r_1);
let _e578 = qgPx;
return mix(_e575, _e554, vec3((_e559 * clamp((((_e576 - _e508) / (_e578 * 2.5f)) + 0.5f), 0f, 1f))));
}
fn qgView_f(q_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var phi_7380_: vec3<f32>;
param_166 = -0.1f;
param_167 = 0.5f;
let _e513 = (*q_5)[1u];
param_168 = _e513;
let _e514 = qgUp_f((&param_166), (&param_167), (&param_168));
let _e517 = (*q_5);
let _e518 = qgDay;
let _e522 = (_e517 - vec2<f32>(((0.5f * _e518) + 0.05f), 0.22f));
let _e525 = given.uOwn[5i];
let _e527 = (*q_5)[1u];
let _e530 = (*q_5)[0u];
let _e536 = (*q_5)[0u];
let _e538 = (*q_5)[1u];
let _e540 = ((_e536 + 0.5f) + (0.06f * _e538));
let _e541 = vec3(clamp(_e525, 0f, 1f));
let _e542 = mix(vec3<f32>(0.46f, 0.54f, 0.53f), vec3<f32>(0.4f, 0.58f, 0.3f), _e541);
let _e544 = dot(_e522, _e522);
let _e550 = given.uLevel;
let _e555 = mix(mix(vec3<f32>(0.76f, 0.82f, 0.85f), vec3<f32>(0.9f, 0.91f, 0.88f), vec3(_e514)), vec3<f32>(0.97f, 0.94f, 0.84f), vec3(((0.75f * exp((_e544 * -6f))) * (0.75f + (0.4f * _e550)))));
let _e558 = given.uOwn[7i];
phi_7380_ = _e555;
if (_e558 < 0f) {
let _e560 = (*q_5);
param_169 = (_e560 - vec2<f32>(0.03f, 0.17f));
param_170 = (_e555 * (1f - (0.3f * max(-(_e558), 0f))));
param_171 = 0.31f;
let _e567 = qgMoon_f((&param_169), (&param_170), (&param_171));
phi_7380_ = _e567;
}
let _e569 = phi_7380_;
param_172 = 0.1f;
param_173 = -0.05f;
param_174 = ((_e527 + 0.06f) - (0.035f * sin(((_e530 * 4.1f) + 1f))));
let _e578 = qgUp_f((&param_172), (&param_173), (&param_174));
param_175 = -0.08f;
param_176 = -0.2f;
let _e582 = (*q_5)[1u];
param_177 = _e582;
let _e583 = qgUp_f((&param_175), (&param_176), (&param_177));
let _e586 = qgNight;
let _e589 = qgGold;
return (mix(mix(mix(_e569, (_e542 * 1.1f), vec3((0.55f * exp(((-(_e540) * _e540) * 260f))))), _e542, vec3((0.8f * _e578))), mix(vec3<f32>(0.66f, 0.71f, 0.69f), vec3<f32>(0.62f, 0.74f, 0.4f), _e541), vec3(_e583)) * mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.27f, 0.4f), vec3(_e586)), vec3<f32>(1.04f, 0.84f, 0.62f), vec3(_e589)));
}
fn qgNear_f(x_2: ptr<function, f32>, y_1: ptr<function, f32>) -> i32 {
var param_178: f32;
var param_179: f32;
var param_180: f32;
var phi_7407_: i32;
var phi_7408_: i32;
var phi_7409_: i32;
let _e504 = (*x_2);
if (_e504 < -0.49f) {
phi_7409_ = 0i;
} else {
let _e506 = (*x_2);
if (_e506 < -0.22f) {
phi_7408_ = 1i;
} else {
let _e508 = (*x_2);
if (_e508 < 0.095f) {
phi_7407_ = 4i;
} else {
let _e510 = (*x_2);
param_178 = -0.2f;
param_179 = 0f;
let _e511 = (*y_1);
param_180 = _e511;
let _e512 = qgUp_f((&param_178), (&param_179), (&param_180));
phi_7407_ = select(3i, 2i, (_e510 < (0.41f - (0.1f * _e512))));
}
let _e518 = phi_7407_;
phi_7408_ = _e518;
}
let _e520 = phi_7408_;
phi_7409_ = _e520;
}
let _e522 = phi_7409_;
return _e522;
}
fn qgBulbs_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var q_6: vec2<f32>;
var param_186: f32;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var g: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: i32;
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
var param_215: vec2<f32>;
var l_2: vec4<f32>;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec4<f32>;
var param_221: i32;
var param_222: vec2<f32>;
var phi_6022_: bool;
var phi_6055_: bool;
var phi_6061_: bool;
var phi_7410_: vec2<f32>;
var phi_7411_: vec2<f32>;
var phi_7413_: vec3<f32>;
var phi_7414_: vec3<f32>;
var phi_7415_: i32;
var phi_6486_: bool;
var phi_6493_: bool;
var phi_7416_: i32;
var phi_7417_: f32;
let _e557 = given.uRes[0u];
let _e560 = given.uRes[1u];
param_181 = 1f;
param_182 = 0.6f;
param_183 = (_e557 / _e560);
let _e562 = qgUp_f((&param_181), (&param_182), (&param_183));
let _e564 = (0.85f + (0.2f * _e562));
let _e567 = (*p_5);
(*p_5) = (vec2<f32>((0.1f * _e562), -0.42f) + ((_e567 - vec2<f32>(0f, -0.42f)) * _e564));
let _e571 = qgPx;
qgPx = (_e571 * _e564);
let _e574 = (*p_5)[0u];
param_184 = _e574;
let _e576 = (*p_5)[1u];
param_185 = _e576;
let _e577 = qgNear_f((&param_184), (&param_185));
let _e578 = (*p_5);
let _e580 = table_1[_e577];
let _e582 = table_2[_e577];
let _e586 = table_0[_e577];
q_6 = ((_e578 - vec2<f32>(_e580, _e582)) / vec2(_e586));
let _e589 = (*p_5)[1u];
let _e592 = given.uOwn[6i];
let _e593 = (_e592 > 0f);
phi_6022_ = _e593;
if _e593 {
let _e595 = q_6[1u];
phi_6022_ = (_e595 < 0f);
}
let _e598 = phi_6022_;
if _e598 {
let _e600 = q_6[1u];
q_6[1u] = -(_e600);
let _e603 = table_2[_e577];
let _e605 = (*p_5)[1u];
(*p_5)[1u] = ((2f * _e603) - _e605);
}
let _e608 = q_6[0u];
let _e610 = q_6[1u];
param_186 = _e610;
let _e611 = qgGlass_f((&param_186));
let _e612 = (_e608 / _e611);
let _e613 = abs(_e612);
let _e614 = (_e613 < 1f);
phi_6055_ = _e614;
if _e614 {
let _e615 = q_6[1u];
phi_6055_ = (_e615 > 0f);
}
let _e618 = phi_6055_;
phi_6061_ = _e618;
if _e618 {
let _e619 = q_6[1u];
phi_6061_ = (_e619 < 0.275f);
}
let _e622 = phi_6061_;
if !(_e622) {
let _e624 = (*p_5);
phi_7411_ = _e624;
} else {
let _e625 = q_6[1u];
if (_e625 < 0.2f) {
let _e628 = table_1[_e577];
let _e632 = q_6[1u];
phi_7410_ = vec2<f32>(((_e628 * 0.6f) - (_e612 * 0.35f)), (0.22f - ((_e632 - 0.02f) * 2.2f)));
} else {
let _e637 = (*p_5);
phi_7410_ = (_e637 + vec2<f32>(((0.1f * _e612) * _e613), 0f));
}
let _e643 = phi_7410_;
phi_7411_ = _e643;
}
let _e645 = phi_7411_;
param_187 = _e645;
let _e646 = qgView_f((&param_187));
let _e647 = qgL;
let _e649 = given.uCue;
let _e653 = mix(vec3<f32>(1f, 1f, 1f), _e647, vec3((0.3f + (0.5f * _e649))));
let _e654 = (*p_5);
param_188 = _e654;
param_189 = _e646;
let _e655 = qgPane_f((&param_188), (&param_189));
let _e657 = (*p_5)[0u];
let _e659 = ((_e657 + 0.2f) * 58.823524f);
let _e660 = qgDay;
let _e665 = qgL;
param_190 = ((1f - abs(_e659)) * 0.017f);
let _e670 = qgEdge_f((&param_190));
let _e672 = mix((_e655 * _e653), ((vec3<f32>(0.6f, 0.625f, 0.62f) * (0.88f + ((0.2f * _e660) * _e659))) * _e665), vec3(_e670));
let _e675 = given.uOwn[7i];
phi_7413_ = _e672;
if (_e675 > 0f) {
let _e677 = (*p_5)[0u];
let _e679 = (*p_5)[1u];
g = ((vec2<f32>(0.5f, 0.5f) - abs((fract((vec2<f32>((_e677 + 0.2f), (_e679 + 0.015f)) * vec2<f32>(6.849315f, 5.4054055f))) - vec2<f32>(0.5f, 0.5f)))) * vec2<f32>(0.146f, 0.185f));
let _e688 = max(_e675, 0f);
let _e691 = g[0u];
let _e693 = g[1u];
let _e697 = (*p_5)[0u];
let _e699 = (*p_5)[1u];
param_191 = floor((vec2<f32>((_e697 + 0.2f), (_e699 + 0.015f)) * vec2<f32>(6.849315f, 5.4054055f)));
let _e704 = hash21_f((&param_191));
let _e709 = qgDay;
let _e713 = qgL;
param_192 = ((0.0075f * _e688) - min(_e691, _e693));
let _e715 = qgEdge_f((&param_192));
phi_7413_ = mix((_e672 * (1f + ((0.12f * _e688) * (_e704 - 0.5f)))), ((vec3<f32>(0.17f, 0.18f, 0.19f) * (1.3f - (0.6f * _e709))) * _e713), vec3(_e715));
}
let _e719 = phi_7413_;
let _e720 = (-0.335f - _e589);
let _e721 = qgDay;
let _e722 = (_e721 * 1.3f);
param_193 = 0f;
param_194 = 0.16f;
param_195 = _e720;
let _e723 = qgUp_f((&param_193), (&param_194), (&param_195));
let _e726 = (*p_5)[0u];
param_196 = vec2<f32>((_e726 * 3f), (_e589 * 90f));
let _e730 = noise_f((&param_196));
param_197 = 0f;
param_198 = 0.02f;
param_199 = _e720;
let _e734 = qgUp_f((&param_197), (&param_198), (&param_199));
let _e737 = (*p_5)[0u];
param_200 = (_e737 + (_e722 * (-0.385f - _e589)));
param_201 = -1f;
let _e741 = qgNear_f((&param_200), (&param_201));
let _e743 = table_2[_e741];
let _e745 = ((_e743 - _e589) + 0.02f);
let _e746 = (*p_5)[0u];
let _e748 = table_1[_e741];
let _e753 = table_0[_e741];
let _e754 = (((_e746 - _e748) + (_e722 * _e745)) / _e753);
let _e757 = (0.058f + (0.35f * max(_e745, 0f)));
param_202 = _e741;
let _e758 = qgDye_f((&param_202));
let _e762 = max(-(_e592), 0f);
param_203 = (_e757 * 1.4f);
param_204 = (_e757 * 0.7f);
param_205 = abs(_e754);
let _e768 = qgUp_f((&param_203), (&param_204), (&param_205));
param_206 = 0f;
param_207 = 0.015f;
param_208 = _e745;
let _e770 = qgUp_f((&param_206), (&param_207), (&param_208));
param_209 = 0f;
param_210 = 0.05f;
param_211 = _e745;
let _e786 = qgUp_f((&param_209), (&param_210), (&param_211));
let _e789 = qgLv[_e741];
param_212 = -0.482f;
param_213 = -0.478f;
param_214 = _e589;
let _e794 = qgUp_f((&param_212), (&param_213), (&param_214));
let _e797 = qgL;
let _e799 = (((((mix(vec3<f32>(0.7f, 0.71f, 0.69f), vec3<f32>(0.84f, 0.83f, 0.79f), vec3(_e723)) * (0.96f + (0.05f * _e730))) * mix(0.72f, 1f, _e734)) * mix(vec3<f32>(1f, 1f, 1f), mix(((_e758 * 0.35f) + vec3<f32>(0.42f, 0.42f, 0.42f)), vec3<f32>(0.5f, 0.5f, 0.5f), vec3(_e762)), vec3(((0.75f * _e768) * _e770)))) + ((((((_e758 * 0.5f) + vec3<f32>(0.35f, 0.35f, 0.35f)) * (1f - _e762)) * exp((((-(_e754) * _e754) / (_e757 * _e757)) * 9f))) * _e786) * (0.4f + (0.35f * _e789)))) * (_e797 * (0.72f + (0.28f * _e794))));
phi_7414_ = _e799;
if (_e593 && (_e589 < -0.335f)) {
let _e803 = (*p_5)[0u];
let _e805 = (*p_5)[0u];
param_215 = vec2<f32>(_e803, ((-0.67f - _e589) + (0.015f * sin((_e805 * 30f)))));
let _e811 = qgView_f((&param_215));
phi_7414_ = mix(_e799, (((_e799 * 0.12f) + ((pow(max(_e811, vec3<f32>(0f, 0f, 0f)), vec3<f32>(1.3f, 1.3f, 1.3f)) * 0.6f) * _e653)) * (1f - (1.5f * _e720))), vec3((0.85f * max(_e592, 0f))));
}
let _e825 = phi_7414_;
let _e828 = select(_e825, _e719, vec3((_e589 > -0.335f)));
let _e832 = vec4<f32>(_e828.x, _e828.y, _e828.z, 1f);
l_2 = _e832;
if _e622 {
let _e834 = (_e646 * _e653);
l_2[0u] = _e834.x;
l_2[1u] = _e834.y;
l_2[2u] = _e834.z;
}
let _e841 = (*p_5)[0u];
param_216 = (_e841 - 0.08f);
let _e843 = (*p_5)[1u];
param_217 = _e843;
let _e844 = qgNear_f((&param_216), (&param_217));
if (_e844 == _e577) {
let _e846 = (*p_5)[0u];
param_218 = (_e846 + 0.06f);
let _e848 = (*p_5)[1u];
param_219 = _e848;
let _e849 = qgNear_f((&param_218), (&param_219));
phi_7415_ = _e849;
} else {
phi_7415_ = _e844;
}
let _e851 = phi_7415_;
let _e852 = (_e851 != _e577);
phi_6486_ = _e852;
if _e852 {
let _e853 = (*p_5)[1u];
phi_6486_ = (_e853 > -0.1f);
}
let _e856 = phi_6486_;
phi_6493_ = _e856;
if _e856 {
let _e857 = qgLush;
let _e858 = qgBloom;
phi_6493_ = ((_e857 + _e858) > 0f);
}
let _e862 = phi_6493_;
phi_7416_ = select(1i, 0i, _e862);
loop {
let _e865 = phi_7416_;
if (_e865 < 2i) {
let _e869 = l_2;
param_220 = _e869;
param_221 = select(_e577, _e851, (_e865 == 0i));
let _e870 = (*p_5);
param_222 = _e870;
qgVase_f((&param_220), (&param_221), (&param_222));
let _e871 = param_220;
l_2 = _e871;
continue;
} else {
break;
}
continuing {
phi_7416_ = (_e865 + 1i);
}
}
if _e593 {
let _e873 = l_2;
let _e876 = table_2[_e577];
if (_e589 < _e876) {
let _e881 = table_2[_e577];
phi_7417_ = (1f - ((max(_e592, 0f) * 0.72f) * clamp((1f - (1.6f * (_e881 - _e589))), 0f, 1f)));
} else {
phi_7417_ = 0f;
}
let _e889 = phi_7417_;
let _e891 = mix(_e873.xyz, _e832.xyz, vec3(_e889));
l_2[0u] = _e891.x;
l_2[1u] = _e891.y;
l_2[2u] = _e891.z;
}
let _e898 = l_2;
return _e898.xyz;
}
fn qgTendril_f(l_3: ptr<function, vec4<f32>>, p_6: ptr<function, vec2<f32>>) {
var v: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: vec4<f32>;
var param_233: vec3<f32>;
var param_234: f32;
var phi_7299_: f32;
var phi_7296_: f32;
var phi_7295_: i32;
var phi_7304_: f32;
var phi_7303_: f32;
var local_3: f32;
var phi_2790_: bool;
var phi_7300_: f32;
var phi_7297_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e515 = given.uHits;
let _e518 = ((4f * _e515) * (1f - _e515));
let _e520 = given.uTime;
let _e527 = ((0.135f + (0.008f * sin((_e520 * 0.23f)))) * (1f - (0.16f * _e518)));
let _e528 = (0.03f * _e518);
let _e529 = (0.15f + _e528);
let _e530 = (*p_6);
let _e536 = (_e530 - vec2<f32>(0.6f, (0.1f + (0.01f * sin((_e520 * 0.17f))))));
v = _e536;
let _e538 = v[1u];
let _e540 = v[0u];
let _e543 = (atan2(_e538, (_e540 + 0.00001f)) - 1.5707964f);
let _e548 = length(_e536);
let _e549 = v[0u];
let _e551 = (_e529 + (0.9f * _e549));
phi_7299_ = 0f;
phi_7296_ = 1f;
phi_7295_ = 0i;
loop {
let _e553 = phi_7299_;
let _e555 = phi_7296_;
let _e557 = phi_7295_;
local_3 = _e555;
local_6 = _e555;
local_7 = _e553;
if ((_e557 < 3i) && (_e548 < 0.2f)) {
let _e563 = ((_e543 - (floor((_e543 / 6.2831855f)) * 6.2831855f)) + (6.2831855f * f32(_e557)));
let _e568 = (_e548 - (_e527 * exp(((-0.15f - _e528) * _e563))));
param_223 = 15f;
param_224 = 13f;
param_225 = _e563;
let _e572 = qgUp_f((&param_223), (&param_224), (&param_225));
let _e573 = ((0.0165f * exp((-0.085f * _e563))) * _e572);
let _e575 = (abs(_e568) - _e573);
phi_7304_ = _e553;
phi_7303_ = _e555;
if (_e575 < _e555) {
phi_7304_ = (_e568 / max(_e573, 0.001f));
phi_7303_ = _e575;
}
let _e580 = phi_7304_;
let _e582 = phi_7303_;
local_4 = _e580;
local_5 = _e582;
continue;
} else {
break;
}
continuing {
let _e648 = local_4;
phi_7299_ = _e648;
let _e651 = local_5;
phi_7296_ = _e651;
phi_7295_ = (_e557 + 1i);
}
}
let _e584 = v[1u];
let _e586 = v[0u];
let _e589 = v[0u];
let _e591 = v[0u];
let _e597 = ((((_e584 - _e527) - (_e529 * _e586)) - ((0.45f * _e589) * _e591)) / sqrt((1f + (_e551 * _e551))));
let _e598 = v[0u];
let _e600 = (0.0165f + (0.012f * _e598));
let _e601 = v[0u];
let _e602 = (_e601 > 0f);
phi_2790_ = _e602;
if _e602 {
let _e606 = local_3;
phi_2790_ = ((abs(_e597) - _e600) < _e606);
}
let _e609 = phi_2790_;
let _e659 = local_6;
phi_7300_ = _e659;
let _e662 = local_7;
phi_7297_ = _e662;
if _e609 {
phi_7300_ = (abs(_e597) - _e600);
phi_7297_ = (_e597 / _e600);
}
let _e614 = phi_7300_;
let _e616 = phi_7297_;
let _e619 = given.uKind[4i];
let _e621 = mix(vec3<f32>(0.16f, 0.27f, 0.13f), (_e619 * 0.5f), vec3<f32>(0.2f, 0.2f, 0.2f));
param_226 = -0.6f;
param_227 = 1.2f;
param_228 = _e616;
let _e624 = qgUp_f((&param_226), (&param_227), (&param_228));
let _e627 = qgL;
let _e632 = qgL;
let _e636 = given.uOwn[2i];
param_229 = 0.013f;
param_230 = -0.013f;
param_231 = _e614;
let _e642 = qgUp_f((&param_229), (&param_230), (&param_231));
let _e644 = (*l_3);
param_232 = _e644;
param_233 = mix(((mix(_e621, ((_e621 * 2.1f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3(_e624)) * _e627) * (1f + (0.9f * _e515))), (vec3<f32>(0.6f, 0.45f, 0.22f) * _e632), vec3((0.6f * clamp(-(_e636), 0f, 1f))));
param_234 = (0.94f * _e642);
qgLay_f((&param_232), (&param_233), (&param_234));
let _e645 = param_232;
(*l_3) = _e645;
return;
}
fn qgLeaf_f(l_4: ptr<function, vec4<f32>>, q_7: ptr<function, vec2<f32>>, ang: ptr<function, f32>, L: ptr<function, f32>, wide: ptr<function, f32>, bend: ptr<function, f32>, base: ptr<function, vec3<f32>>, glow: ptr<function, f32>) {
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
var param_251: vec4<f32>;
var param_252: vec3<f32>;
var param_253: f32;
var phi_7186_: f32;
let _e526 = (*ang);
let _e527 = cos(_e526);
let _e528 = (*ang);
let _e529 = sin(_e528);
let _e531 = (*q_7)[0u];
let _e534 = (*q_7)[1u];
let _e537 = (*q_7)[1u];
let _e539 = (*q_7)[0u];
let _e543 = (*L);
(*q_7) = (vec2<f32>(((_e527 * _e531) + (_e529 * _e534)), ((_e527 * _e537) - (_e529 * _e539))) / vec2(max(_e543, 0.001f)));
let _e547 = (*q_7)[0u];
let _e548 = clamp(_e547, 0f, 1f);
let _e549 = (*q_7)[1u];
let _e550 = (*bend);
let _e552 = (1f - _e548);
let _e554 = (_e549 - ((_e550 * _e548) * _e552));
let _e556 = sqrt((_e548 * _e552));
let _e562 = (((1.02f * sqrt(_e548)) * _e552) * (1f + (0.25f * _e548)));
let _e563 = (*wide);
let _e566 = given.uOwn[3i];
if (_e566 < 0f) {
phi_7186_ = mix(_e562, ((0.4f * _e556) * (1.1f - (0.5f * _e548))), -(_e566));
} else {
phi_7186_ = mix(_e562, _e556, _e566);
}
let _e576 = phi_7186_;
let _e577 = (_e563 * _e576);
let _e582 = ((0.5f * (1f - (2f * _e548))) / max(_e577, 0.2f));
let _e583 = abs(_e554);
let _e585 = (*q_7)[0u];
let _e590 = (*L);
let _e598 = min((_e583 / max(_e577, 0.01f)), 1.5f);
param_235 = -0.02f;
param_236 = 0.02f;
param_237 = _e554;
let _e599 = qgUp_f((&param_235), (&param_236), (&param_237));
let _e601 = ((_e599 * 2f) - 1f);
let _e605 = qgDay;
let _e613 = (0.5f + (((0.5f * _e601) * dot(vec2<f32>(-(_e529), _e527), vec2<f32>((-0.85f * _e605), 0.55f))) * (0.35f + (0.65f * _e598))));
let _e622 = abs((fract((((_e548 - ((_e598 * _e598) * 0.1f)) - (_e598 * 0.16f)) * 7.5f)) - 0.5f));
let _e623 = qgPx;
let _e624 = (*L);
let _e626 = (_e623 / max(_e624, 0.001f));
param_238 = (0.06f + (_e626 * 7.5f));
param_239 = 0.015f;
param_240 = _e622;
let _e629 = qgUp_f((&param_238), (&param_239), (&param_240));
param_241 = 1f;
param_242 = 0.5f;
param_243 = _e598;
let _e630 = qgUp_f((&param_241), (&param_242), (&param_243));
param_244 = (0.02f + (_e626 * 1.05f));
param_245 = 0.004f;
param_246 = _e583;
let _e634 = qgUp_f((&param_244), (&param_245), (&param_246));
let _e640 = qgDay;
let _e642 = ((_e598 - 0.5f) - ((0.3f * _e601) * _e640));
param_247 = 0f;
param_248 = 0.4f;
param_249 = _e548;
let _e647 = qgUp_f((&param_247), (&param_248), (&param_249));
let _e649 = (*base);
let _e658 = (*base);
let _e661 = (*glow);
let _e668 = (*base);
let _e672 = given.uKeys;
let _e681 = qgL;
param_250 = ((((_e577 - _e583) - (8f * abs((_e585 - _e548)))) * _e590) / sqrt((1f + (_e582 * _e582))));
let _e683 = qgEdge_f((&param_250));
let _e684 = (*l_4);
param_251 = _e684;
param_252 = ((mix((_e649 * ((0.58f + (0.6f * _e613)) + (((0.1f * _e622) - 0.03f) * (1f - _e598)))), ((_e658 * vec3<f32>(1.55f, 1.42f, 0.85f)) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(((0.1f + (0.45f * _e661)) * _e613))) + ((vec3<f32>(0.075f, 0.085f, 0.08f) * (max((1f - ((3.5f * _e642) * _e642)), 0f) * _e647)) + (((_e668 * 0.4f) + vec3<f32>(0.05f, 0.05f, 0.05f)) * (((0.28f + (0.5f * _e672)) * (_e629 * _e630)) + (0.75f * (_e634 * (1f - (0.6f * _e548)))))))) * _e681);
param_253 = _e683;
qgLay_f((&param_251), (&param_252), (&param_253));
let _e685 = param_251;
(*l_4) = _e685;
return;
}
fn qgSeg_f(p_7: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e502 = (*b_1);
let _e503 = (*a_2);
let _e504 = (_e502 - _e503);
let _e505 = (*p_7);
let _e506 = (*a_2);
let _e507 = (_e505 - _e506);
return length((_e507 - (_e504 * clamp((dot(_e507, _e504) / max(dot(_e504, _e504), 0.000001f)), 0f, 1f))));
}
fn qgString_f(k_2: ptr<function, i32>, h_1: ptr<function, f32>) -> f32 {
var phi_7184_: f32;
let _e507 = given.uOwn[7i];
if (_e507 > 0f) {
let _e509 = (*k_2);
let _e511 = table_5[_e509];
let _e512 = max(_e507, 0f);
let _e514 = (*h_1);
let _e518 = (*k_2);
let _e520 = table_6[_e518];
let _e523 = (*h_1);
phi_7184_ = ((_e511 * (1f - ((1.12f * _e512) * _e514))) + ((_e520 * (1f - _e512)) * _e523));
} else {
let _e526 = (*k_2);
let _e528 = table_5[_e526];
let _e529 = (*k_2);
let _e531 = table_6[_e529];
let _e532 = (*h_1);
phi_7184_ = (_e528 + (_e531 * _e532));
}
let _e536 = phi_7184_;
return _e536;
}
fn qgLeans_f(k_3: ptr<function, i32>) -> f32 {
var phi_7185_: f32;
let _e505 = given.uOwn[7i];
if (_e505 > 0f) {
let _e507 = (*k_3);
let _e509 = table_6[_e507];
let _e510 = max(_e505, 0f);
let _e514 = (*k_3);
let _e516 = table_5[_e514];
phi_7185_ = ((_e509 * (1f - _e510)) - ((1.12f * _e510) * _e516));
} else {
let _e519 = (*k_3);
let _e521 = table_6[_e519];
phi_7185_ = _e521;
}
let _e523 = phi_7185_;
return _e523;
}
fn qgStem_f(k_4: ptr<function, i32>, h_2: ptr<function, f32>, slope: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: i32;
var param_261: i32;
var param_262: f32;
let _e514 = (*k_4);
let _e515 = f32(_e514);
let _e516 = (*k_4);
let _e518 = table_7[_e516];
let _e519 = (27f / _e518);
let _e520 = (*h_2);
let _e523 = ((_e519 * _e520) + (_e515 * 1.7f));
let _e524 = (*k_4);
let _e526 = table_7[_e524];
param_254 = 0.02f;
param_255 = 0.25f;
let _e528 = (*h_2);
param_256 = _e528;
let _e529 = qgUp_f((&param_254), (&param_255), (&param_256));
let _e530 = ((0.0125f * _e526) * _e529);
let _e531 = (*k_4);
let _e533 = qgH[_e531];
let _e535 = (*k_4);
let _e537 = qgH[_e535];
param_257 = (_e533 - 0.28f);
param_258 = (_e537 + 0.02f);
let _e539 = (*h_2);
param_259 = _e539;
let _e540 = qgUp_f((&param_257), (&param_258), (&param_259));
let _e541 = (*k_4);
let _e543 = (*k_4);
let _e547 = (*h_2);
let _e551 = (select(0.05f, -0.05f, ((_e541 == 1i) || (_e543 == 3i))) * exp((_e547 * -9f)));
(*z) = cos(_e523);
let _e553 = (*k_4);
param_260 = _e553;
let _e554 = qgLeans_f((&param_260));
let _e556 = (*z);
(*slope) = ((_e554 + (((_e519 * _e530) * _e556) * (1f - _e540))) - (9f * _e551));
let _e563 = (*k_4);
param_261 = _e563;
let _e564 = (*h_2);
param_262 = _e564;
let _e565 = qgString_f((&param_261), (&param_262));
let _e576 = given.uTime;
return (((_e565 + _e551) + ((_e530 * sin(_e523)) * (1f - (0.8f * _e540)))) + (((0.016f * _e540) * _e540) * sin(((_e576 * 0.31f) + _e515))));
}
fn qgGreen_f(k_5: ptr<function, i32>) -> vec3<f32> {
let _e500 = (*k_5);
let _e507 = (*k_5);
let _e510 = given.uKind[_e507];
let _e513 = (*k_5);
let _e515 = qgLv[_e513];
let _e518 = given.uEnergy;
let _e522 = (*k_5);
let _e524 = qgPart[_e522];
let _e528 = (*k_5);
let _e530 = qgWilt[_e528];
return mix((mix(mix(vec3<f32>(0.29f, 0.43f, 0.17f), vec3<f32>(0.22f, 0.4f, 0.24f), vec3(fract((0.3f + (0.63f * f32(_e500)))))), (_e510 * 0.65f), vec3<f32>(0.14f, 0.14f, 0.14f)) * ((0.95f + ((0.22f * _e515) * (0.5f + _e518))) + (0.06f * _e524))), vec3<f32>(0.6f, 0.43f, 0.16f), vec3((0.85f * _e530)));
}
fn qgNode_f(l_5: ptr<function, vec4<f32>>, shade: ptr<function, f32>, k_6: ptr<function, i32>, id: ptr<function, f32>, tip: ptr<function, bool>, p_8: ptr<function, vec2<f32>>, off: ptr<function, vec2<f32>>, blur: ptr<function, f32>) {
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: i32;
var param_271: i32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var ed: vec2<f32>;
var m_2: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: vec4<f32>;
var param_284: vec3<f32>;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: vec4<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: vec4<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: f32;
var bq: vec2<f32>;
var param_301: i32;
var b_2: vec2<f32>;
var param_302: f32;
var param_303: vec4<f32>;
var param_304: vec3<f32>;
var param_305: f32;
var param_306: f32;
var param_307: vec4<f32>;
var param_308: vec3<f32>;
var param_309: f32;
var phi_7192_: f32;
var phi_7193_: f32;
var phi_7275_: vec2<f32>;
var phi_7257_: f32;
var phi_7207_: f32;
var phi_7201_: f32;
var phi_7199_: vec2<f32>;
var phi_7196_: f32;
var phi_7195_: f32;
var phi_7197_: f32;
var phi_7278_: vec2<f32>;
var phi_7203_: f32;
var phi_7202_: f32;
var local_8: f32;
var phi_7208_: f32;
var phi_7209_: i32;
var phi_2356_: bool;
var phi_7227_: f32;
var phi_7228_: f32;
var phi_7229_: f32;
var phi_7265_: vec2<f32>;
var phi_7268_: f32;
var phi_7261_: f32;
var phi_7269_: f32;
var phi_7220_: i32;
var phi_2509_: bool;
var phi_2519_: bool;
var local_9: vec2<f32>;
var local_10: f32;
let _e559 = (*k_6);
let _e560 = f32(_e559);
let _e561 = (*k_6);
let _e563 = table_7[_e561];
let _e564 = (*k_6);
let _e566 = qgH[_e564];
let _e567 = (*k_6);
let _e569 = qgOn[_e567];
let _e570 = (*tip);
if _e570 {
phi_7192_ = max(_e566, 0f);
} else {
let _e573 = (*id);
let _e574 = (_e573 * 0.155f);
phi_7192_ = (_e563 * (0.1f + _e574));
}
let _e579 = phi_7192_;
param_263 = 0f;
param_264 = 0.26f;
param_265 = (_e566 - _e579);
let _e581 = qgUp_f((&param_263), (&param_264), (&param_265));
let _e582 = (*id);
let _e583 = (_e582 + _e560);
let _e589 = select(-1f, 1f, ((_e583 - (floor((_e583 / 2f)) * 2f)) < 0.5f));
let _e590 = (*id);
param_266 = (vec2<f32>(_e590, _e560) + vec2<f32>(0.7f, 0.7f));
let _e593 = hash21_f((&param_266));
let _e595 = fract((_e593 * 57.3f));
param_267 = 0.34f;
param_268 = 0.12f;
param_269 = _e566;
let _e596 = qgUp_f((&param_267), (&param_268), (&param_269));
let _e598 = given.uTime;
let _e599 = (*tip);
let _e602 = (*tip);
if _e602 {
phi_7193_ = (_e560 * 2f);
} else {
phi_7193_ = ((_e593 * 6f) + _e560);
}
let _e607 = phi_7193_;
let _e608 = ((_e598 * select(0.19f, 0.37f, _e599)) + _e607);
let _e609 = sin(_e608);
let _e610 = cos(_e608);
let _e611 = (*k_6);
param_270 = _e611;
let _e612 = qgGreen_f((&param_270));
let _e614 = ((_e612 * 1.2f) + vec3<f32>(0.05f, 0.05f, 0.05f));
let _e615 = (*k_6);
param_271 = _e615;
param_272 = _e579;
let _e616 = qgStem_f((&param_271), (&param_272), (&param_273), (&param_274));
let _e617 = (*tip);
let _e620 = vec2<f32>(_e616, (select(_e579, _e566, _e617) + -0.4f));
let _e622 = (*k_6);
let _e624 = qgLv[_e622];
let _e627 = (*k_6);
let _e629 = qgPart[_e627];
let _e632 = qgBloom;
let _e635 = (*k_6);
let _e637 = qgWilt[_e635];
let _e642 = qgBloom;
let _e645 = ((((0.0155f * _e563) * clamp(((((0.3f + (0.6f * _e624)) + (0.25f * _e629)) + (0.8f * _e632)) - _e637), 0f, 1f)) * _e581) * (1f + (0.6f * _e642)));
let _e646 = qgLift;
let _e649 = (*id);
param_275 = ((max(_e649, 0f) + 0.5f) * 0.16666667f);
let _e653 = band_f((&param_275));
let _e657 = (*k_6);
let _e659 = qgWilt[_e657];
let _e662 = clamp((((_e646 + (0.15f * _e609)) + (0.3f * (_e653 - 0.2f))) - (0.6f * _e659)), 0f, 1f);
let _e663 = mix(0.35f, 0.95f, _e662);
let _e669 = (*tip);
if _e669 {
let _e672 = (*k_6);
let _e676 = (((0.5f + (0.35f * _e569)) + select(0f, 0.35f, (_e672 == 3i))) * _e563);
let _e680 = (_e620 + vec2<f32>((0.02f * _e676), (0.12f * _e563)));
let _e698 = (_e620 + mix((vec2<f32>(((0.09f * _e610) + 0.05f), (0.15f + (0.022f * _e609))) * vec2<f32>(_e676, _e563)), (vec2<f32>((0.075f + (0.008f * _e610)), (0.01f + (0.06f * clamp((_e566 * 3f), 0f, 1f)))) * _e563), vec2(_e596)));
ed = (_e698 - _e680);
let _e705 = ed[0u];
let _e708 = clamp(((_e705 * 30f) / _e563), -1f, 1f);
let _e710 = ed[1u];
let _e711 = ed[0u];
phi_7275_ = _e680;
phi_7257_ = _e708;
phi_7207_ = ((0.0039f * _e563) + (0.002f * _e596));
phi_7201_ = (0.052f * _e563);
phi_7199_ = _e698;
phi_7196_ = (atan2(_e710, (_e711 + 0.0001f)) - (_e708 * (0.25f + (0.4f * _e596))));
phi_7195_ = 1f;
} else {
let _e726 = qgLush;
let _e729 = (((((_e581 * 0.128f) * _e563) * (0.8f + (0.4f * _e593))) * (1f + (0.1f * _e569))) * (1f + (0.1f * _e726)));
phi_7275_ = (_e620 + (vec2<f32>((_e589 * 0.25f), (_e663 * 0.6f)) * _e729));
phi_7257_ = 1f;
phi_7207_ = (0.0029f * _e563);
phi_7201_ = _e729;
phi_7199_ = (_e620 + (vec2<f32>((_e589 * (0.85f - (0.3f * _e663))), (_e663 * 0.75f)) * _e729));
phi_7196_ = mix(-1.35f, -0.1f, (_e662 * (0.65f + (0.35f * _e595))));
phi_7195_ = _e589;
}
let _e743 = phi_7275_;
let _e745 = phi_7257_;
let _e747 = phi_7207_;
let _e749 = phi_7201_;
let _e751 = phi_7199_;
let _e753 = phi_7196_;
let _e755 = phi_7195_;
if (_e755 > 0f) {
phi_7197_ = _e753;
} else {
phi_7197_ = (3.1415927f - _e753);
}
let _e759 = phi_7197_;
let _e760 = (*p_8);
let _e761 = (_e760 - _e751);
let _e762 = (*off);
let _e763 = (_e761 + _e762);
let _e766 = vec2<f32>(cos(_e759), sin(_e759));
m_2 = _e766;
let _e768 = ((_e766 * _e749) * 0.16f);
let _e771 = m_2[1u];
let _e774 = m_2[0u];
let _e781 = (*tip);
if !(_e781) {
let _e783 = (*shade);
let _e784 = (*blur);
let _e788 = given.uOwn[3i];
let _e797 = (*blur);
param_276 = _e797;
param_277 = -(_e784);
param_278 = (length(((vec2<f32>(dot(_e766, _e763), dot(_e763, vec2<f32>(-(_e771), _e774))) - vec2<f32>((0.33f * _e749), 0f)) / vec2<f32>(1f, (1f + (0.5f * min(_e788, 0f)))))) - (0.6f * _e749));
let _e798 = qgUp_f((&param_276), (&param_277), (&param_278));
(*shade) = mix(_e783, 1f, (0.95f * _e798));
}
let _e801 = (*tip);
let _e802 = select(3f, 6f, _e801);
phi_7278_ = _e620;
phi_7203_ = 1f;
phi_7202_ = 1f;
loop {
let _e804 = phi_7278_;
let _e806 = phi_7203_;
let _e808 = phi_7202_;
local_8 = _e806;
if (_e808 <= _e802) {
let _e810 = (_e808 / _e802);
let _e811 = vec2(_e810);
let _e814 = mix(mix(_e620, _e743, _e811), mix(_e743, _e751, _e811), _e811);
let _e815 = (*p_8);
param_279 = _e815;
param_280 = _e804;
param_281 = _e814;
let _e816 = qgSeg_f((&param_279), (&param_280), (&param_281));
local_9 = _e814;
local_10 = min(_e806, (_e816 - (_e747 * (1f - (0.3f * _e810)))));
continue;
} else {
break;
}
continuing {
let _e1028 = local_9;
phi_7278_ = _e1028;
let _e1031 = local_10;
phi_7203_ = _e1031;
phi_7202_ = (_e808 + 1f);
}
}
let _e824 = local_8;
let _e825 = -(_e824);
let _e831 = qgL;
param_282 = _e825;
let _e833 = qgEdge_f((&param_282));
let _e834 = (*l_5);
param_283 = _e834;
param_284 = ((_e614 * (0.7f + (0.35f * clamp((_e825 / _e747), 0f, 1f)))) * _e831);
param_285 = _e833;
qgLay_f((&param_283), (&param_284), (&param_285));
let _e835 = param_283;
(*l_5) = _e835;
let _e836 = qgL;
let _e838 = (*tip);
if _e838 {
phi_7208_ = 0f;
} else {
param_286 = _e761;
param_287 = vec2<f32>(0f, 0f);
param_288 = _e768;
let _e840 = qgSeg_f((&param_286), (&param_287), (&param_288));
param_289 = ((0.002f * _e563) - _e840);
let _e842 = qgEdge_f((&param_289));
phi_7208_ = _e842;
}
let _e844 = phi_7208_;
let _e845 = (*l_5);
param_290 = _e845;
param_291 = (_e614 * _e836);
param_292 = _e844;
qgLay_f((&param_290), (&param_291), (&param_292));
let _e846 = param_290;
(*l_5) = _e846;
phi_7209_ = 0i;
loop {
let _e848 = phi_7209_;
let _e849 = (*tip);
let _e851 = (_e848 < select(3i, 2i, _e849));
phi_2356_ = _e851;
if _e851 {
phi_2356_ = (dot(_e761, _e761) < ((_e749 * _e749) * 1.45f));
}
let _e857 = phi_2356_;
if _e857 {
let _e858 = (_e848 == 0i);
let _e860 = (_e755 * select(-1f, 1f, _e858));
let _e861 = (*tip);
if _e861 {
phi_7229_ = 0.34f;
} else {
if _e858 {
phi_7228_ = (1f + (0.4f * _e595));
} else {
if (_e848 == 1i) {
phi_7227_ = (1.35f - (0.4f * _e593));
} else {
phi_7227_ = 0f;
}
let _e868 = phi_7227_;
phi_7228_ = _e868;
}
let _e870 = phi_7228_;
phi_7229_ = _e870;
}
let _e872 = phi_7229_;
let _e873 = (_e848 == 2i);
if _e873 {
phi_7265_ = (_e761 - _e768);
} else {
phi_7265_ = _e761;
}
let _e876 = phi_7265_;
let _e879 = (*tip);
if _e858 {
phi_7268_ = (0.65f + (0.3f * _e593));
} else {
phi_7268_ = (0.95f - (0.25f * _e595));
}
let _e888 = phi_7268_;
let _e891 = (*tip);
if _e891 {
phi_7261_ = 1.15f;
} else {
phi_7261_ = ((0.9f + (0.2f * _e595)) * (0.82f + (0.1f * f32(_e848))));
}
let _e899 = phi_7261_;
let _e901 = (*tip);
if _e901 {
phi_7269_ = 0.6f;
} else {
let _e902 = (*k_6);
let _e904 = qgLv[_e902];
phi_7269_ = (0.3f + (0.4f * _e904));
}
let _e908 = phi_7269_;
let _e909 = (*l_5);
param_293 = _e909;
param_294 = _e876;
param_295 = (_e759 + (_e872 * _e860));
param_296 = (_e749 * select(0.84f, 1f, (_e873 || _e879)));
param_297 = _e888;
param_298 = ((0.35f * _e860) * _e745);
param_299 = (_e612 * _e899);
param_300 = _e908;
qgLeaf_f((&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298), (&param_299), (&param_300));
let _e910 = param_293;
(*l_5) = _e910;
continue;
} else {
break;
}
continuing {
phi_7209_ = (_e848 + 1i);
}
}
let _e912 = (*p_8);
bq = ((_e912 - _e620) + vec2<f32>((_e755 * _e645), (_e645 * -2.5f)));
let _e919 = (*k_6);
param_301 = _e919;
let _e920 = qgDye_f((&param_301));
phi_7220_ = 0i;
loop {
let _e922 = phi_7220_;
let _e924 = (*tip);
let _e926 = ((_e922 < 4i) && !(_e924));
phi_2509_ = _e926;
if _e926 {
let _e928 = bq[0u];
phi_2509_ = (abs(_e928) < (_e645 * 3.4f));
}
let _e933 = phi_2509_;
phi_2519_ = _e933;
if _e933 {
let _e935 = bq[1u];
phi_2519_ = (abs(_e935) < (_e645 * 4.2f));
}
let _e940 = phi_2519_;
if _e940 {
let _e941 = f32(_e922);
let _e944 = (_e645 * (1.15f - (0.18f * _e941)));
let _e953 = select(1f, -1f, ((_e922 - (i32(floor((f32(_e922) / f32(2i)))) * 2i)) == 0i));
let _e954 = (*p_8);
b_2 = ((_e954 - _e620) - (vec2<f32>(((-(_e755) * (0.4f + (0.45f * _e941))) + (_e953 * 0.6f)), (1f + (0.95f * _e941))) * _e645));
let _e968 = b_2[0u];
b_2[0u] = (_e968 * _e953);
let _e970 = b_2[0u];
let _e973 = b_2[1u];
let _e976 = b_2[0u];
let _e978 = b_2[1u];
let _e981 = vec2<f32>(((0.88f * _e970) - (0.48f * _e973)), ((0.48f * _e976) + (0.88f * _e978)));
b_2 = _e981;
let _e982 = b_2[1u];
let _e990 = qgL;
param_302 = ((_e944 * 0.8f) - length(((_e981 * vec2<f32>(1.1764705f, 1f)) - vec2<f32>(0f, (0.25f * _e944)))));
let _e999 = qgEdge_f((&param_302));
let _e1000 = (*l_5);
param_303 = _e1000;
param_304 = ((_e920 * (0.6f + (0.45f * clamp((0.4f + (_e982 / max(_e944, 0.0001f))), 0f, 1f)))) * _e990);
param_305 = _e999;
qgLay_f((&param_303), (&param_304), (&param_305));
let _e1001 = param_303;
(*l_5) = _e1001;
let _e1003 = qgL;
let _e1006 = b_2;
param_306 = ((_e944 * 0.4f) - length(((_e1006 - (vec2<f32>(0.36f, -0.3f) * _e944)) * vec2<f32>(0.7692308f, 1.4285715f))));
let _e1012 = qgEdge_f((&param_306));
let _e1013 = (*l_5);
param_307 = _e1013;
param_308 = (mix(_e920, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e1003);
param_309 = _e1012;
qgLay_f((&param_307), (&param_308), (&param_309));
let _e1014 = param_307;
(*l_5) = _e1014;
continue;
} else {
break;
}
continuing {
phi_7220_ = (_e922 + 1i);
}
}
return;
}
fn qgVine_f(l_6: ptr<function, vec4<f32>>, shade_1: ptr<function, f32>, k_7: ptr<function, i32>, p_9: ptr<function, vec2<f32>>, off_1: ptr<function, vec2<f32>>, blur_1: ptr<function, f32>) {
var param_310: i32;
var param_311: f32;
var param_312: i32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: i32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: vec4<f32>;
var param_328: vec3<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: vec4<f32>;
var param_333: vec3<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec4<f32>;
var param_342: vec3<f32>;
var param_343: f32;
var phi_7189_: vec3<f32>;
var phi_7187_: f32;
var phi_7190_: f32;
let _e541 = (*p_9)[1u];
let _e542 = (_e541 - -0.4f);
let _e543 = (*k_7);
let _e545 = table_7[_e543];
let _e547 = (*p_9)[0u];
let _e548 = (*k_7);
param_310 = _e548;
param_311 = _e542;
let _e549 = qgString_f((&param_310), (&param_311));
let _e550 = (_e547 - _e549);
let _e551 = (*k_7);
let _e553 = qgH[_e551];
let _e554 = (*k_7);
let _e556 = qgDay;
let _e558 = (*off_1)[1u];
let _e559 = (_e542 + _e558);
let _e561 = (*k_7);
param_312 = _e561;
param_313 = max(_e542, 0f);
let _e562 = qgStem_f((&param_312), (&param_313), (&param_314), (&param_315));
let _e563 = param_314;
let _e564 = param_315;
let _e565 = (*shade_1);
let _e566 = (*blur_1);
let _e569 = (*p_9)[0u];
let _e571 = (*off_1)[0u];
let _e574 = (*off_1)[1u];
param_316 = (_e566 + (0.006f * _e545));
param_317 = 0f;
param_318 = abs((((_e569 + _e571) - _e562) - (_e563 * _e574)));
let _e578 = qgUp_f((&param_316), (&param_317), (&param_318));
param_319 = (_e553 + 0.05f);
param_320 = (_e553 - 0.07f);
param_321 = _e559;
let _e582 = qgUp_f((&param_319), (&param_320), (&param_321));
(*shade_1) = max(_e565, (((0.75f * _e578) * _e582) * step(0f, _e559)));
let _e587 = (*k_7);
param_322 = _e587;
let _e588 = qgGreen_f((&param_322));
param_323 = 0.25f;
param_324 = 0f;
param_325 = _e542;
let _e591 = qgUp_f((&param_323), (&param_324), (&param_325));
let _e599 = given.uOwn[7i];
let _e600 = max(_e599, 0f);
let _e603 = ((0.0017f + (0.0006f * _e545)) * (1f + (2.2f * _e600)));
let _e604 = (_e550 / _e603);
param_326 = (_e603 - abs(_e550));
let _e607 = qgEdge_f((&param_326));
let _e609 = given.uHits;
let _e612 = (_e542 - (0.9f * (1f - _e609)));
let _e626 = qgL;
let _e627 = (((vec3<f32>(0.7f, 0.63f, 0.5f) * (0.8f + (0.2f * sin((((_e542 * 900f) / _e545) + (_e604 * 1.6f)))))) * (0.8f - ((0.22f * _e604) * _e556))) * _e626);
phi_7189_ = _e627;
if (_e599 > 0f) {
let _e632 = fract(((_e542 * 5f) + (f32(_e554) * 0.3f)));
let _e649 = qgL;
phi_7189_ = mix(_e627, (((vec3<f32>(0.66f, 0.52f, 0.3f) * ((0.75f + (0.3f * (1f - (_e604 * _e604)))) - ((0.25f * _e604) * _e556))) * (1f - (0.4f * exp((((0.5f - _e632) * (_e632 - 0.5f)) * 900f))))) * _e649), vec3(_e600));
}
let _e654 = phi_7189_;
let _e655 = (*k_7);
if (_e655 == 4i) {
phi_7187_ = _e609;
} else {
phi_7187_ = 0f;
}
let _e658 = phi_7187_;
let _e664 = (_e654 + ((vec3<f32>(0.5f, 0.45f, 0.35f) * _e658) * exp(((_e612 * -9f) * (_e612 * 9f)))));
let _e665 = (*l_6);
param_327 = _e665;
param_328 = _e664;
param_329 = _e607;
qgLay_f((&param_327), (&param_328), (&param_329));
let _e666 = param_327;
(*l_6) = _e666;
let _e674 = (*k_7);
let _e677 = (*k_7);
let _e679 = qgOn[_e677];
let _e682 = (((0.0078f * _e545) * (1f - (0.5f * clamp((_e542 / max(_e553, 0.05f)), 0f, 1f)))) * (1f + (select(0.12f, 0.4f, (_e674 == 0i)) * _e679)));
let _e683 = (*p_9)[0u];
let _e688 = ((_e683 - _e562) / sqrt((1f + (_e563 * _e563))));
let _e690 = clamp((_e688 / _e682), -1f, 1f);
let _e692 = (_e690 - (0.35f * _e556));
param_330 = (_e553 - _e542);
let _e694 = qgEdge_f((&param_330));
let _e716 = qgL;
let _e718 = (*k_7);
if (_e718 == 4i) {
phi_7190_ = (0.6f * _e609);
} else {
phi_7190_ = 0f;
}
let _e722 = phi_7190_;
param_331 = (_e682 - abs(_e688));
let _e727 = qgEdge_f((&param_331));
let _e729 = (*l_6);
param_332 = _e729;
param_333 = ((((mix(((_e588 * 1.35f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3<f32>(0.6f, 0.4f, 0.3f), vec3((0.4f * _e591))) * (((0.5f + (0.5f * clamp((0.55f + ((0.5f * _e690) * _e556)), 0f, 1f))) + (0.28f * max((1f - ((4f * _e692) * _e692)), 0f))) - ((0.3f * _e690) * _e690))) * (0.9f + (0.1f * _e564))) * _e716) * (1f + _e722));
param_334 = (_e727 * (_e694 * step(0f, _e553)));
qgLay_f((&param_332), (&param_333), (&param_334));
let _e730 = param_332;
(*l_6) = _e730;
param_335 = 0f;
param_336 = -0.3f;
param_337 = _e564;
let _e731 = qgUp_f((&param_335), (&param_336), (&param_337));
param_338 = 0.12f;
param_339 = 0.2f;
param_340 = _e542;
let _e733 = qgUp_f((&param_338), (&param_339), (&param_340));
let _e735 = (*l_6);
param_341 = _e735;
param_342 = _e664;
param_343 = ((_e607 * _e731) * _e733);
qgLay_f((&param_341), (&param_342), (&param_343));
let _e736 = param_341;
(*l_6) = _e736;
return;
}
fn qgFirst_f(bits: ptr<function, i32>) -> i32 {
let _e500 = (*bits);
let _e501 = (*bits);
return i32((log2(f32(max((_e500 & -(_e501)), 1i))) + 0.5f));
}
fn qgBeans_f(p_10: ptr<function, vec2<f32>>, p0_: ptr<function, vec2<f32>>) -> vec3<f32> {
var pIn: vec2<f32>;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var w_1: vec2<f32>;
var param_347: f32;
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
var off_2: vec2<f32>;
var param_359: i32;
var param_360: f32;
var id_1: vec3<f32>;
var param_361: i32;
var t: vec2<f32>;
var param_362: i32;
var l_7: vec4<f32>;
var param_363: i32;
var param_364: vec4<f32>;
var param_365: f32;
var param_366: i32;
var param_367: vec2<f32>;
var param_368: vec2<f32>;
var param_369: f32;
var param_370: i32;
var param_371: vec4<f32>;
var param_372: f32;
var param_373: i32;
var param_374: f32;
var param_375: bool;
var param_376: vec2<f32>;
var param_377: vec2<f32>;
var param_378: f32;
var param_379: vec2<f32>;
var param_380: vec3<f32>;
var param_381: f32;
var param_382: vec2<f32>;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: vec2<f32>;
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
var param_405: vec4<f32>;
var param_406: vec3<f32>;
var param_407: f32;
var param_408: vec2<f32>;
var param_409: vec2<f32>;
var param_410: vec2<f32>;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: vec4<f32>;
var param_419: vec3<f32>;
var param_420: f32;
var param_421: vec4<f32>;
var param_422: vec2<f32>;
var phi_7305_: vec3<f32>;
var phi_7313_: i32;
var phi_7309_: i32;
var phi_7306_: i32;
var phi_7347_: f32;
var phi_3318_: bool;
var phi_7362_: i32;
var phi_7360_: i32;
var phi_7322_: f32;
var phi_7308_: i32;
var phi_7307_: i32;
var phi_7321_: f32;
var phi_7311_: i32;
var phi_7310_: i32;
var phi_7344_: f32;
var phi_7325_: vec3<f32>;
var local_11: f32;
var phi_7327_: i32;
var phi_3604_: bool;
var phi_3611_: bool;
var phi_7332_: f32;
var phi_7330_: f32;
var phi_7328_: i32;
var phi_3809_: bool;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var phi_7339_: f32;
var local_16: i32;
var local_17: i32;
var local_18: f32;
var local_19: i32;
var local_20: i32;
var local_21: f32;
var local_22: f32;
var local_23: i32;
var local_24: i32;
var local_25: f32;
var local_26: f32;
let _e594 = (*p_10);
pIn = _e594;
let _e596 = (*p_10)[1u];
let _e597 = (-0.43f - _e596);
let _e600 = given.uOwn[6i];
let _e601 = (_e600 > 0f);
let _e603 = (_e601 && (_e597 > 0f));
if _e603 {
(*p_10)[1u] = (-0.86f - _e596);
let _e607 = (*p0_)[1u];
(*p0_)[1u] = (_e607 + (2f * _e597));
let _e616 = given.uTime;
let _e620 = (*p_10)[0u];
let _e630 = (*p_10)[0u];
let _e637 = (*p_10)[0u];
(*p_10)[0u] = (_e637 + ((((0.016f * _e597) + 0.0012f) * sin(((((_e597 * 70f) - ((30f * _e597) * _e597)) + (_e616 * 0.8f)) + (3f * sin(((_e620 * 5f) + (_e616 * 0.2f))))))) + ((0.004f * _e597) * sin(((_e630 * 40f) - (_e616 * 0.6f))))));
}
param_344 = -0.5f;
param_345 = 0.5f;
let _e640 = (*p0_)[1u];
param_346 = _e640;
let _e641 = qgUp_f((&param_344), (&param_345), (&param_346));
let _e643 = mix(vec3<f32>(0.69f, 0.735f, 0.665f), vec3<f32>(0.8f, 0.825f, 0.75f), vec3(_e641));
let _e646 = given.uOwn[5i];
if (_e646 < 0f) {
phi_7305_ = mix(_e643, vec3<f32>(0.055f, 0.06f, 0.062f), vec3(-(_e646)));
} else {
phi_7305_ = mix(_e643, (_e643 * vec3<f32>(1.02f, 0.72f, 0.58f)), vec3(_e646));
}
let _e655 = phi_7305_;
let _e656 = (*p0_);
let _e657 = qgDay;
w_1 = (_e656 - vec2<f32>((0.26f + (0.3f * _e657)), 0.1f));
let _e663 = w_1[1u];
let _e664 = qgDay;
let _e669 = w_1[0u];
w_1[0u] = (_e669 + (_e663 * (0.32f + (0.12f * _e664))));
let _e672 = given.uTone;
let _e674 = (0.05f * (1f - _e672));
let _e678 = w_1[0u];
param_347 = (_e674 + 0.41f);
param_348 = (0.27f - _e674);
param_349 = abs(_e678);
let _e680 = qgUp_f((&param_347), (&param_348), (&param_349));
let _e683 = w_1[1u];
param_350 = (_e674 + 0.43f);
param_351 = (0.29000002f - _e674);
param_352 = abs(_e683);
let _e685 = qgUp_f((&param_350), (&param_351), (&param_352));
let _e688 = (0.024f + ((0.07f + _e674) * 0.5f));
let _e689 = w_1[0u];
param_353 = 0f;
param_354 = _e688;
param_355 = abs(_e689);
let _e691 = qgUp_f((&param_353), (&param_354), (&param_355));
let _e694 = w_1[1u];
param_356 = 0f;
param_357 = _e688;
param_358 = abs((_e694 - 0.06f));
let _e697 = qgUp_f((&param_356), (&param_357), (&param_358));
let _e704 = given.uOwn[7i];
let _e707 = (1f - max(-(_e704), 0f));
let _e708 = (((_e680 * _e685) * ((0.55f + (0.45f * _e691)) * (0.6f + (0.4f * _e697)))) * _e707);
let _e710 = given.uSpace;
let _e712 = (0.016f + (0.012f * _e710));
let _e713 = (*p_10)[1u];
let _e714 = (_e713 - -0.4f);
let _e715 = qgDay;
let _e718 = vec2<f32>(((0.085f * _e715) + 0.02f), 0.055f);
off_2 = _e718;
phi_7313_ = 0i;
phi_7309_ = 0i;
phi_7306_ = 0i;
loop {
let _e720 = phi_7313_;
let _e722 = phi_7309_;
let _e724 = phi_7306_;
local_19 = _e722;
local_23 = _e720;
if (_e724 < 5i) {
let _e727 = table_8[_e724];
let _e729 = table_7[_e727];
let _e731 = (*p_10)[0u];
param_359 = _e727;
param_360 = _e714;
let _e732 = qgString_f((&param_359), (&param_360));
let _e733 = (_e731 - _e732);
let _e735 = off_2[0u];
let _e736 = (_e733 + _e735);
let _e738 = off_2[1u];
let _e740 = qgLush;
let _e751 = (vec3(floor((((_e714 - (0.1f * _e729)) / (0.155f * _e729)) + 0.2f))) + vec3<f32>(-1f, 0f, 1f));
id_1 = _e751;
let _e754 = ((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e751 * 0.155f)) * _e729);
let _e756 = qgH[_e727];
let _e760 = clamp(((vec3(_e756) - _e754) * 5f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e761 = (_e760 * ((1f + (0.1f * _e740)) * _e729));
let _e763 = id_1[1u];
let _e765 = (_e763 + f32(_e727));
let _e773 = (vec3<f32>(-1f, 1f, -1f) * (1f - (2f * step(0.5f, (_e765 - (floor((_e765 / 2f)) * 2f))))));
let _e774 = (_e704 > 0f);
if _e774 {
param_361 = _e727;
let _e775 = qgLeans_f((&param_361));
phi_7347_ = _e775;
} else {
phi_7347_ = 0f;
}
let _e777 = phi_7347_;
let _e779 = (vec3(_e714) - _e754);
let _e780 = (_e779 * _e777);
let _e785 = (((vec3(_e733) + _e780) * _e773) - (_e761 * 0.11f));
let _e787 = (_e779 - (_e761 * 0.055f));
let _e792 = (((vec3(_e736) + _e780) * _e773) - (_e761 * 0.12f));
let _e796 = ((vec3((_e714 + _e738)) - _e754) - (_e761 * 0.04f));
let _e798 = ((_e761 * 0.2f) + vec3<f32>(0.025f, 0.025f, 0.025f));
let _e803 = (_e798 * _e798);
let _e818 = (_e724 * 4i);
let _e821 = (_e720 | (i32(dot(((step(min(((((_e785 * _e785) * 1.3f) + (_e787 * _e787)) - _e803), (((_e792 * _e792) + (_e796 * _e796)) - (_e803 * 0.8f))), vec3<f32>(0f, 0f, 0f)) * step(vec3<f32>(-0.5f, -0.5f, -0.5f), _e751)) * step(vec3<f32>(0.01f, 0.01f, 0.01f), _e760)), vec3<f32>(1f, 2f, 4f))) << u32(_e818)));
let _e823 = qgH[_e727];
t = vec2<f32>((_e733 - 0.02f), ((_e714 - _e823) - 0.07f));
if _e774 {
param_362 = _e727;
let _e827 = qgLeans_f((&param_362));
let _e828 = qgH[_e727];
let _e832 = t[0u];
t[0u] = (_e832 + (_e827 * (_e714 - _e828)));
}
let _e834 = qgH[_e727];
let _e835 = (_e834 > -0.12f);
phi_3318_ = _e835;
if _e835 {
let _e836 = t;
phi_3318_ = (dot(_e836, _e836) < ((0.035f * _e729) * _e729));
}
let _e842 = phi_3318_;
phi_7362_ = _e821;
if _e842 {
phi_7362_ = (_e821 | (1i << u32((_e818 + 3i))));
}
let _e848 = phi_7362_;
local_16 = _e848;
phi_7360_ = _e722;
if ((min(abs(_e733), abs(_e736)) < (0.04f + (0.03f * _e729))) && (_e714 > -0.06f)) {
phi_7360_ = (_e722 | (1i << u32(_e724)));
}
let _e861 = phi_7360_;
local_17 = _e861;
continue;
} else {
break;
}
continuing {
let _e1206 = local_16;
phi_7313_ = _e1206;
let _e1209 = local_17;
phi_7309_ = _e1209;
phi_7306_ = (_e724 + 1i);
}
}
l_7 = vec4<f32>(0f, 0f, 0f, 0f);
phi_7322_ = 0f;
let _e1220 = local_19;
phi_7308_ = _e1220;
phi_7307_ = 0i;
loop {
let _e864 = phi_7322_;
let _e866 = phi_7308_;
let _e868 = phi_7307_;
local_21 = _e864;
if ((_e868 < 5i) && (_e866 != 0i)) {
param_363 = _e866;
let _e872 = qgFirst_f((&param_363));
let _e873 = l_7;
param_364 = _e873;
param_365 = _e864;
let _e875 = table_8[_e872];
param_366 = _e875;
let _e876 = (*p_10);
param_367 = _e876;
param_368 = _e718;
param_369 = _e712;
qgVine_f((&param_364), (&param_365), (&param_366), (&param_367), (&param_368), (&param_369));
let _e877 = param_364;
l_7 = _e877;
let _e878 = param_365;
local_18 = _e878;
local_20 = (_e866 & (_e866 - 1i));
continue;
} else {
break;
}
continuing {
let _e1217 = local_18;
phi_7322_ = _e1217;
let _e1222 = local_20;
phi_7308_ = _e1222;
phi_7307_ = (_e868 + 1i);
}
}
let _e1226 = local_21;
phi_7321_ = _e1226;
let _e1231 = local_23;
phi_7311_ = _e1231;
phi_7310_ = 0i;
loop {
let _e883 = phi_7321_;
let _e885 = phi_7311_;
let _e887 = phi_7310_;
local_11 = _e883;
if ((_e887 < 9i) && (_e885 != 0i)) {
param_370 = _e885;
let _e891 = qgFirst_f((&param_370));
let _e895 = table_8[min((_e891 / 4i), 4i)];
let _e902 = (_e891 - (i32(floor((f32(_e891) / f32(4i)))) * 4i));
let _e903 = (_e902 == 3i);
if _e903 {
phi_7344_ = -1f;
} else {
let _e905 = table_7[_e895];
let _e909 = table_7[_e895];
phi_7344_ = (floor((((_e714 - (0.1f * _e905)) / (0.155f * _e909)) + 0.2f)) + f32((_e902 - 1i)));
}
let _e918 = phi_7344_;
let _e919 = l_7;
param_371 = _e919;
param_372 = _e883;
param_373 = _e895;
param_374 = _e918;
param_375 = _e903;
let _e920 = (*p_10);
param_376 = _e920;
param_377 = _e718;
param_378 = _e712;
qgNode_f((&param_371), (&param_372), (&param_373), (&param_374), (&param_375), (&param_376), (&param_377), (&param_378));
let _e921 = param_371;
l_7 = _e921;
let _e922 = param_372;
local_22 = _e922;
local_24 = (_e885 & (_e885 - 1i));
continue;
} else {
break;
}
continuing {
let _e1228 = local_22;
phi_7321_ = _e1228;
let _e1233 = local_24;
phi_7311_ = _e1233;
phi_7310_ = (_e887 + 1i);
}
}
let _e929 = given.uLevel;
let _e933 = (*p0_);
let _e934 = (*p0_);
let _e942 = qgSky;
let _e943 = ((((_e655 * ((0.8f + (0.26f * _e708)) + (0.05f * _e929))) * (1f - (0.11f * dot(_e933, _e934)))) * mix(vec3<f32>(0.97f, 1f, 1.01f), vec3<f32>(1.03f, 1.01f, 0.95f), vec3(_e708))) * _e942);
phi_7325_ = _e943;
if (_e704 < 0f) {
let _e945 = (*p0_);
param_379 = (_e945 - vec2<f32>(0.02f, 0.06f));
param_380 = _e943;
param_381 = 0.385f;
let _e947 = qgMoon_f((&param_379), (&param_380), (&param_381));
phi_7325_ = _e947;
}
let _e949 = phi_7325_;
let _e951 = local_11;
let _e959 = l_7;
let _e962 = l_7[3u];
let _e965 = (_e959.xyz + ((_e949 * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(1.05f, 0.95f, 1f) * ((_e707 * _e951) * (0.2f + (0.2f * _e708)))))) * (1f - _e962)));
l_7 = vec4<f32>(_e965.x, _e965.y, _e965.z, 1f);
if _e603 {
let _e970 = l_7;
let _e971 = _e970.xyz;
let _e980 = pIn[0u];
let _e985 = given.uTime;
param_382 = (vec2<f32>((_e980 * 6f), (_e597 * 80f)) + vec2((_e985 * 0.12f)));
let _e989 = noise_f((&param_382));
param_383 = 0.75f;
param_384 = 0.95f;
param_385 = _e989;
let _e990 = qgUp_f((&param_383), (&param_384), (&param_385));
let _e992 = qgSky;
param_386 = 0f;
param_387 = 0.012f;
param_388 = _e597;
let _e995 = qgUp_f((&param_386), (&param_387), (&param_388));
let _e997 = mix(_e971, (((((_e971 * 0.62f) + (_e655 * 0.05f)) * vec3<f32>(0.86f, 0.97f, 1f)) * (1f - (1.2f * _e597))) + (_e992 * (0.05f * _e990))), vec3(_e995));
l_7[0u] = _e997.x;
l_7[1u] = _e997.y;
l_7[2u] = _e997.z;
}
(*p_10) = _e594;
phi_7327_ = 0i;
loop {
let _e1005 = phi_7327_;
let _e1006 = (_e1005 < 5i);
phi_3604_ = _e1006;
if _e1006 {
phi_3604_ = (_e600 < 0f);
}
let _e1009 = phi_3604_;
phi_3611_ = _e1009;
if _e1009 {
let _e1010 = (*p_10)[1u];
phi_3611_ = (_e1010 < -0.38f);
}
let _e1013 = phi_3611_;
if _e1013 {
let _e1016 = (*p_10)[0u];
let _e1018 = table_5[_e1005];
let _e1024 = ((_e1016 - _e1018) - select(0.045f, -0.045f, ((_e1005 == 1i) || (_e1005 == 3i))));
let _e1025 = (*p_10)[1u];
let _e1026 = (_e1025 + 0.575f);
let _e1028 = table_7[_e1005];
param_389 = 0.122f;
param_390 = 0.126f;
param_391 = _e1026;
let _e1034 = qgUp_f((&param_389), (&param_390), (&param_391));
let _e1036 = (((0.044f + (0.03f * _e1028)) * (0.74f + (1.5f * _e1026))) + (0.008f * _e1034));
let _e1038 = clamp((_e1024 / _e1036), -1f, 1f);
let _e1041 = given.uKind[_e1005];
param_392 = vec2<f32>(((_e1024 * 24f) + (f32(_e1005) * 9f)), (_e1026 * 60f));
let _e1050 = noise_f((&param_392));
let _e1054 = qgDay;
param_393 = -0.02f;
param_394 = 0.035f;
param_395 = length(max((abs(vec2<f32>(((_e1024 + (0.06f * _e1054)) + 0.02f), (_e1025 + 0.495f))) - vec2<f32>((_e1036 * 0.8f), 0.07f)), vec2<f32>(0f, 0f)));
let _e1066 = qgUp_f((&param_393), (&param_394), (&param_395));
let _e1070 = l_7;
let _e1072 = (_e1070.xyz * (1f - (0.3f * (1f - _e1066))));
l_7[0u] = _e1072.x;
l_7[1u] = _e1072.y;
l_7[2u] = _e1072.z;
let _e1085 = qgDay;
param_396 = 0.112f;
param_397 = 0.122f;
param_398 = _e1026;
let _e1089 = qgUp_f((&param_396), (&param_397), (&param_398));
param_399 = 0.122f;
param_400 = 0.124f;
param_401 = _e1026;
let _e1091 = qgUp_f((&param_399), (&param_400), (&param_401));
let _e1096 = qgL;
let _e1099 = qgLv[_e1005];
param_402 = (_e1036 - abs(_e1024));
let _e1105 = qgEdge_f((&param_402));
param_403 = (-0.40499997f - _e1025);
let _e1107 = qgEdge_f((&param_403));
param_404 = _e1026;
let _e1109 = qgEdge_f((&param_404));
let _e1111 = l_7;
param_405 = _e1111;
param_406 = (((((mix(vec3<f32>(0.62f, 0.36f, 0.25f), ((_e1041 * 0.75f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(0.35f, 0.35f, 0.35f)) * (0.8f + (0.25f * _e1050))) * ((0.42f + (0.6f * sqrt((1f - (_e1038 * _e1038))))) + ((0.3f * _e1038) * _e1085))) * (1f - ((0.35f * _e1089) * (1f - _e1091)))) * _e1096) * (1f + (0.2f * _e1099)));
param_407 = ((_e1105 * _e1107) * _e1109);
qgLay_f((&param_405), (&param_406), (&param_407));
let _e1112 = param_405;
l_7 = _e1112;
continue;
} else {
break;
}
continuing {
phi_7327_ = (_e1005 + 1i);
}
}
let _e1114 = (*p_10)[1u];
let _e1117 = max(-(_e600), 0f);
phi_7332_ = ((-0.408f - _e1114) - (0.172f * _e1117));
phi_7330_ = 0.5f;
phi_7328_ = 0i;
loop {
let _e1121 = phi_7332_;
let _e1123 = phi_7330_;
let _e1125 = phi_7328_;
local_12 = _e1123;
local_13 = _e1121;
local_14 = _e1121;
local_15 = _e1121;
let _e1126 = (_e1125 < 3i);
phi_3809_ = _e1126;
if _e1126 {
let _e1127 = (*p_10)[1u];
phi_3809_ = (_e1127 < -0.37f);
}
let _e1130 = phi_3809_;
if _e1130 {
let _e1131 = f32(_e1125);
let _e1133 = exp2((-1.4f * _e1131));
let _e1134 = (*p_10);
let _e1137 = ((_e1134 * vec2<f32>(34f, 46f)) / vec2(_e1133));
let _e1143 = (*p_10)[0u];
param_408 = vec2<f32>(((_e1143 * 9f) / (_e1133 * _e1133)), _e1131);
let _e1148 = noise_f((&param_408));
param_409 = _e1137;
let _e1151 = noise_f((&param_409));
let _e1152 = qgDay;
param_410 = (_e1137 + vec2<f32>((-0.5f * _e1152), 0.5f));
let _e1156 = noise_f((&param_410));
local_25 = (_e1121 + ((((1f - (0.8f * _e1117)) * 0.013f) * _e1133) * _e1148));
local_26 = (_e1123 - (0.6f * (_e1151 - _e1156)));
continue;
} else {
break;
}
continuing {
let _e1243 = local_25;
phi_7332_ = _e1243;
let _e1246 = local_26;
phi_7330_ = _e1246;
phi_7328_ = (_e1125 + 1i);
}
}
let _e1162 = local_12;
let _e1163 = clamp(_e1162, 0f, 1f);
param_411 = 0f;
param_412 = 0.1f;
let _e1169 = local_13;
param_413 = _e1169;
let _e1170 = qgUp_f((&param_411), (&param_412), (&param_413));
let _e1173 = qgL;
let _e1179 = local_14;
param_414 = _e1179;
let _e1180 = qgEdge_f((&param_414));
let _e1181 = max(_e600, 0f);
param_415 = 0.012f;
param_416 = 0.03f;
let _e1183 = local_15;
param_417 = _e1183;
let _e1184 = qgUp_f((&param_415), (&param_416), (&param_417));
if _e601 {
phi_7339_ = (1f - (0.9f * _e1181));
} else {
phi_7339_ = 1f;
}
let _e1191 = phi_7339_;
let _e1193 = l_7;
param_418 = _e1193;
param_419 = (((mix(vec3<f32>(0.075f, 0.06f, 0.05f), vec3<f32>(0.34f, 0.27f, 0.21f), vec3(((_e1163 * _e1163) * 1.2f))) * mix(1.15f, 0.5f, _e1170)) * _e1173) * (0.75f + (0.4f * _e708)));
param_420 = ((_e1180 * (1f - (_e1181 * _e1184))) * _e1191);
qgLay_f((&param_418), (&param_419), (&param_420));
let _e1194 = param_418;
l_7 = _e1194;
let _e1195 = (*p_10);
param_421 = _e1194;
param_422 = (_e1195 - vec2<f32>((0.75f * _e1117), (0.1f * max(_e704, 0f))));
qgTendril_f((&param_421), (&param_422));
let _e1201 = param_421;
l_7 = _e1201;
return _e1201.xyz;
}
fn qgStart_f(p_11: ptr<function, vec2<f32>>) {
var lv: array<f32, 5>;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var phi_7177_: i32;
var phi_7179_: f32;
var phi_7181_: f32;
var phi_7178_: f32;
let _e506 = given.uLoop;
let _e511 = given.uTime;
qgDay = ((0.62f * sin((6.2831855f * _e506))) + (0.38f * sin(((_e511 * 0.047f) + 2.2f))));
let _e519 = given.uOwn[0i];
qgNight = clamp(-(_e519), 0f, 1f);
qgGold = clamp(_e519, 0f, 1f);
let _e525 = given.uOwn[1i];
qgLush = clamp(_e525, 0f, 1f);
let _e529 = given.uOwn[2i];
qgBloom = clamp(_e529, 0f, 1f);
let _e541 = given.uPad;
let _e544 = qgNight;
qgLift = clamp(((((0.42f + (0.2f * cos((6.2831855f * (_e506 - 0.4f))))) + (0.08f * sin((_e511 * 0.11f)))) + (0.4f * _e541)) - (0.3f * _e544)), 0f, 1f);
let _e548 = qgGold;
let _e552 = given.uVar;
let _e553 = (_e552 < 0.5f);
let _e556 = qgNight;
let _e560 = given.uLevel;
qgL = (mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.06f, 0.86f, 0.6f), vec3(_e548)), select(vec3<f32>(0.74f, 0.59f, 0.42f), vec3<f32>(0.4f, 0.48f, 0.62f), vec3(_e553)), vec3(_e556)) * (1f + (0.06f * _e560)));
let _e565 = (*p_11)[0u];
let _e568 = given.uCue;
let _e571 = ((_e565 + 1.25f) - (2.3f * (1f - _e568)));
let _e572 = (_e571 * 2.3809524f);
let _e590 = qgL;
qgL = (_e590 * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.36f, 0.5f), vec3((min((1.6f * _e568), 1f) * exp(((_e571 * -2.3809524f) * _e572))))) * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(1f, 0.8f, 0.4f) * ((0.25f * _e568) * exp(((-1.6f - _e572) * (_e572 + 1.6f))))))));
let _e592 = qgL;
qgSky = _e592;
let _e595 = given.uOwn[7i];
let _e600 = qgL;
qgL = (_e600 * (1f - (0.86f * max(-(_e595), 0f))));
let _e603 = given.uDrone;
let _e605 = given.uTexture;
let _e607 = given.uPhrase;
let _e609 = given.uHits;
lv = array<f32, 5>(_e603, _e541, _e605, _e607, _e609);
phi_7177_ = 0i;
loop {
let _e612 = phi_7177_;
if (_e612 < 5i) {
let _e614 = f32(_e612);
let _e616 = given.uTravel;
if (_e612 == 4i) {
phi_7179_ = (0.6f * _e560);
} else {
let _e626 = lv[_e612];
phi_7179_ = _e626;
}
let _e628 = phi_7179_;
let _e629 = cos((((_e616 * 6.2831855f) / (150f + (23f * _e614))) + (_e614 * 2.3f)));
if (_e612 == 3i) {
phi_7181_ = 0f;
} else {
phi_7181_ = clamp(-(_e525), 0f, 1f);
}
let _e634 = phi_7181_;
let _e636 = lv[_e612];
qgLv[_e612] = _e636;
qgOn[_e612] = _e628;
qgPart[_e612] = (0.5f + (0.5f * cos((6.2831855f * ((_e506 - 0.1f) - (0.2f * _e614))))));
param_423 = 0.1f;
param_424 = -1f;
param_425 = _e629;
let _e647 = qgUp_f((&param_423), (&param_424), (&param_425));
qgWilt[_e612] = clamp((((0.55f * _e647) * (1f - (0.8f * _e628))) + (clamp(-(_e529), 0f, 1f) * (0.7f + (0.06f * _e614)))), 0f, 1f);
let _e661 = table_9[_e612];
let _e667 = qgPart[_e612];
let _e673 = qgLush;
qgH[_e612] = (((((_e661 * (0.86f + (0.14f * _e629))) + (0.13f * _e628)) + (0.035f * _e667)) - ((1.3f * _e634) * _e634)) + (0.2f * _e673));
continue;
} else {
break;
}
continuing {
phi_7177_ = (_e612 + 1i);
}
}
let _e680 = given.uOwn[4i];
let _e681 = (_e680 < 0f);
let _e684 = (1f - (select(0.3f, 0.35f, _e681) * _e680));
let _e686 = vec2<f32>(0.02f, select(0.1f, -0.44f, _e681));
let _e687 = (*p_11);
(*p_11) = (_e686 + ((_e687 - _e686) * _e684));
let _e694 = given.uRes[1u];
qgPx = ((0.75f * _e684) / _e694);
if _e553 {
let _e698 = given.uOwn[6i];
phi_7178_ = ((0.13f * max(-(_e698), 0f)) + (0.2f * max(_e698, 0f)));
} else {
let _e707 = given.uOwn[6i];
phi_7178_ = (0.13f * max(_e707, 0f));
}
let _e711 = phi_7178_;
let _e713 = (*p_11)[1u];
(*p_11)[1u] = (_e713 - _e711);
return;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_426: vec2<f32>;
var param_427: vec2<f32>;
var param_428: vec2<f32>;
var param_429: vec2<f32>;
var phi_7418_: vec3<f32>;
let _e504 = (*p_12);
let _e505 = (*p_12);
param_426 = _e505;
qgStart_f((&param_426));
let _e506 = param_426;
(*p_12) = _e506;
let _e508 = given.uVar;
if (_e508 < 0.5f) {
let _e510 = (*p_12);
param_427 = _e510;
param_428 = _e504;
let _e511 = qgBeans_f((&param_427), (&param_428));
phi_7418_ = _e511;
} else {
let _e512 = (*p_12);
param_429 = _e512;
let _e513 = qgBulbs_f((&param_429));
phi_7418_ = _e513;
}
let _e515 = phi_7418_;
return clamp(_e515, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e500 = (*a_3);
let _e501 = cos(_e500);
let _e502 = (*a_3);
let _e503 = sin(_e502);
return mat2x2<f32>(vec2<f32>(_e501, -(_e503)), vec2<f32>(_e503, _e501));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_430: f32;
var phi_7419_: f32;
let _e503 = given.uStand[0u];
param_430 = _e503;
let _e504 = rot_f((&param_430));
let _e505 = (*p_13);
(*p_13) = (_e504 * _e505);
let _e509 = given.uBend[0u];
if (_e509 > 1.5f) {
let _e511 = (6.2831855f / _e509);
let _e512 = (*p_13);
let _e513 = length(_e512);
if (_e513 > 0.00001f) {
let _e516 = (*p_13)[1u];
let _e518 = (*p_13)[0u];
phi_7419_ = atan2(_e516, _e518);
} else {
phi_7419_ = 0f;
}
let _e521 = phi_7419_;
let _e528 = abs(((_e521 - (floor((_e521 / _e511)) * _e511)) - (3.1415927f / _e509)));
(*p_13) = (vec2<f32>(cos(_e528), sin(_e528)) * _e513);
}
let _e535 = given.uBend[1u];
let _e537 = (*p_13);
let _e538 = (*p_13);
let _e543 = (*p_13);
(*p_13) = (_e543 * max(0.2f, (1f + ((0.55f * _e535) * dot(_e537, _e538)))));
let _e547 = given.uBend[2u];
let _e550 = (*p_13)[1u];
let _e553 = given.uTime;
let _e557 = (*p_13)[1u];
let _e565 = (*p_13)[0u];
let _e570 = (*p_13)[0u];
let _e579 = (*p_13);
(*p_13) = (_e579 + (vec2<f32>((sin(((_e550 * 9f) + (_e553 * 0.53f))) + (0.6f * sin(((_e557 * 21f) - (_e553 * 0.71f))))), (sin(((_e565 * 8f) - (_e553 * 0.47f))) + (0.6f * sin(((_e570 * 19f) + (_e553 * 0.67f)))))) * (0.02f * _e547)));
let _e581 = (*p_13);
let _e584 = given.uStand[3u];
let _e588 = given.uStand;
return ((_e581 / vec2(_e584)) + _e588.yz);
}
fn main_1() {
var param_431: vec2<f32>;
var param_432: vec2<f32>;
var param_433: vec3<f32>;
var param_434: vec2<f32>;
var param_435: vec3<f32>;
var param_436: f32;
var param_437: vec3<f32>;
var param_438: vec2<f32>;
var phi_7175_: vec2<f32>;
var phi_7176_: vec3<f32>;
let _e508 = gl_FragCoord_1[0u];
let _e511 = given.uRes[1u];
let _e513 = gl_FragCoord_1[1u];
let _e515 = gl_FragCoord_1;
let _e520 = vec4<f32>(_e508, (_e511 - _e513), _e515.z, _e515.w).xy;
let _e522 = given.uRes;
let _e526 = ((_e520 - (_e522 * 0.5f)) / vec2(_e511));
let _e528 = given.uSize;
let _e531 = (_e526 / vec2((0.5f + _e528)));
let _e533 = given.uWorld;
let _e534 = (_e533 > 0.5f);
phi_7175_ = _e531;
if _e534 {
param_431 = _e531;
let _e535 = worldStand_f((&param_431));
phi_7175_ = _e535;
}
let _e537 = phi_7175_;
param_432 = _e537;
let _e538 = render_f((&param_432));
let _e539 = max(_e538, vec3<f32>(0f, 0f, 0f));
phi_7176_ = _e539;
if _e534 {
param_433 = _e539;
param_434 = _e526;
let _e540 = worldColour_f((&param_433), (&param_434));
phi_7176_ = _e540;
}
let _e542 = phi_7176_;
param_435 = _e542;
let _e544 = given.uHue;
param_436 = _e544;
let _e545 = hueShift_f((&param_435), (&param_436));
param_437 = _e545;
let _e546 = grade_f((&param_437));
let _e548 = given.uTime;
param_438 = (_e520 + vec2((fract(_e548) * 91.7f)));
let _e553 = hash21_f((&param_438));
let _e558 = clamp((_e546 + vec3(((_e553 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e558.x, _e558.y, _e558.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
