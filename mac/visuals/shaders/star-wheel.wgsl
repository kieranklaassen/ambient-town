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
var<private> swS: f32;
var<private> swC: f32;
var<private> swMany: f32;
var<private> swHard: f32;
var<private> swPx: f32;
var<private> swWood: f32;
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
var phi_5987_: bool;
let _e479 = given.uCalm;
let _e480 = (_e479 <= 0f);
phi_5987_ = _e480;
if _e480 {
let _e482 = given.uPull;
phi_5987_ = (_e482 <= 0f);
}
let _e485 = phi_5987_;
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
var phi_6412_: f32;
var phi_6413_: vec3<f32>;
var phi_6414_: f32;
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
phi_6412_ = _e499;
if (_e502 > 0f) {
let _e504 = (*c_5);
(*c_5) = max((_e504 + vec3((_e502 * (1f - (2f * min(_e499, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e512 = (*c_5);
param_3 = _e512;
let _e513 = worldLight_f((&param_3));
phi_6412_ = _e513;
}
let _e515 = phi_6412_;
let _e517 = given.uToned;
if (_e517 > 0f) {
let _e519 = clamp(_e515, 0f, 1f);
if (_e519 < 0.5f) {
let _e523 = given.uTones[0i];
let _e526 = given.uTones[1i];
phi_6413_ = mix(_e523, _e526, vec3(smoothstep(0f, 0.5f, _e519)));
} else {
let _e532 = given.uTones[1i];
let _e535 = given.uTones[2i];
phi_6413_ = mix(_e532, _e535, vec3(smoothstep(0.5f, 1f, _e519)));
}
let _e540 = phi_6413_;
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
phi_6414_ = mix(1f, (1f - _e565), -(_e567));
} else {
phi_6414_ = mix(1f, _e565, _e567);
}
let _e574 = phi_6414_;
let _e575 = (*c_5);
let _e577 = given.uMist;
(*c_5) = mix(_e575, _e577.xyz, vec3(clamp((_e560 * mix(1f, (1.4f * _e574), abs(_e567))), 0f, 1f)));
}
let _e586 = (*c_5);
let _e588 = given.uEdge;
let _e589 = (*p_1);
return (_e586 * (1f - (_e588 * smoothstep(0.3f, 1.05f, length((_e589 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e475 = (*light);
(*light) = max(_e475, vec3<f32>(0f, 0f, 0f));
let _e477 = (*light);
let _e478 = (*light);
let _e482 = (*light);
(*light) = ((_e477 * (vec3<f32>(1f, 1f, 1f) + (_e478 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e482));
let _e485 = (*light);
return pow(_e485, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn swBare_f(q_1: ptr<function, vec2<f32>>, t: ptr<function, vec2<f32>>, k: ptr<function, f32>) -> vec2<f32> {
var phi_6289_: vec2<f32>;
let _e478 = (*t)[1u];
let _e479 = (*k);
let _e481 = (_e478 - (0.14f * _e479));
let _e482 = swWood;
let _e483 = (*k);
let _e490 = (*t)[0u];
if (_e490 <= -0.1f) {
let _e492 = (*t);
phi_6289_ = _e492;
} else {
phi_6289_ = vec2<f32>(max((_e482 - (0.1f * max(((_e483 * 2f) - 1f), 0f))), _e481), _e481);
}
let _e496 = phi_6289_;
return _e496;
}
fn swClump_f(c_6: ptr<function, f32>, q_2: ptr<function, vec2<f32>>, x: ptr<function, f32>, y: ptr<function, f32>, a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e480 = (*q_2);
let _e481 = (*x);
let _e482 = (*y);
let _e485 = (*a);
let _e486 = (*b);
let _e488 = ((_e480 - vec2<f32>(_e481, _e482)) / vec2<f32>(_e485, _e486));
let _e489 = (*c_6);
return max(_e489, (1.1f - dot(_e488, _e488)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e480 = (*p_2);
let _e481 = floor(_e480);
let _e482 = (*p_2);
let _e483 = fract(_e482);
f = ((_e483 * _e483) * (vec2<f32>(3f, 3f) - (_e483 * 2f)));
param_5 = _e481;
let _e488 = hash21_f((&param_5));
param_6 = (_e481 + vec2<f32>(1f, 0f));
let _e490 = hash21_f((&param_6));
let _e492 = f[0u];
param_7 = (_e481 + vec2<f32>(0f, 1f));
let _e495 = hash21_f((&param_7));
param_8 = (_e481 + vec2<f32>(1f, 1f));
let _e497 = hash21_f((&param_8));
let _e498 = f[0u];
let _e501 = f[1u];
return mix(mix(_e488, _e490, _e492), mix(_e495, _e497, _e498), _e501);
}
fn swSeg_f(p_3: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> f32 {
let _e479 = (*b_1);
let _e480 = (*a_1);
let _e481 = (_e479 - _e480);
let _e482 = (*p_3);
let _e483 = (*a_1);
let _e488 = clamp((dot((_e482 - _e483), _e481) / dot(_e481, _e481)), 0f, 1f);
let _e489 = (*p_3);
let _e490 = (*a_1);
let _e495 = (*ra);
let _e496 = (*rb);
return (length(((_e489 - _e490) - (_e481 * _e488))) - mix(_e495, _e496, _e488));
}
fn swTree_f(q_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec2<f32>;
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
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var phi_3337_: bool;
var phi_3344_: bool;
var phi_3352_: bool;
let _e603 = (*q_3)[0u];
let _e604 = (_e603 < -0.28f);
phi_3337_ = _e604;
if !(_e604) {
let _e606 = (*q_3)[0u];
phi_3337_ = (_e606 > 0.3f);
}
let _e609 = phi_3337_;
phi_3344_ = _e609;
if !(_e609) {
let _e612 = (*q_3)[1u];
phi_3344_ = (_e612 > 0.5f);
}
let _e615 = phi_3344_;
phi_3352_ = _e615;
if !(_e615) {
let _e618 = (*q_3)[1u];
phi_3352_ = (_e618 < -0.06f);
}
let _e621 = phi_3352_;
if _e621 {
return vec2<f32>(-0.1f, -0.1f);
}
let _e622 = (*q_3);
let _e624 = (*q_3)[1u];
let _e628 = (*q_3)[0u];
let _e633 = (_e622 + vec2<f32>((0.012f * sin((_e624 * 21f))), (0.006f * sin((_e628 * 37f)))));
param_9 = _e633;
param_10 = vec2<f32>(0f, -0.06f);
param_11 = vec2<f32>(0.006f, 0.1f);
param_12 = 0.017f;
param_13 = 0.01f;
let _e634 = swSeg_f((&param_9), (&param_10), (&param_11), (&param_12), (&param_13));
param_14 = _e633;
param_15 = vec2<f32>(0f, -0.05f);
param_16 = vec2<f32>(0f, 0f);
param_17 = 0.028f;
param_18 = 0.01f;
let _e635 = swSeg_f((&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
param_19 = _e633;
param_20 = vec2<f32>(0.004f, 0.09f);
param_21 = vec2<f32>(-0.075f, 0.21f);
param_22 = 0.009f;
param_23 = 0.004f;
let _e637 = swSeg_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
param_24 = _e633;
param_25 = vec2<f32>(0.004f, 0.08f);
param_26 = vec2<f32>(0.07f, 0.19f);
param_27 = 0.008f;
param_28 = 0.004f;
let _e639 = swSeg_f((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
param_29 = _e633;
param_30 = vec2<f32>(0.07f, 0.19f);
param_31 = vec2<f32>(0.17f, 0.25f);
param_32 = 0.004f;
param_33 = 0.001f;
let _e641 = swSeg_f((&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
param_34 = _e633;
param_35 = vec2<f32>(0.05f, 0.16f);
param_36 = vec2<f32>(0.16f, 0.18f);
param_37 = 0.003f;
param_38 = 0.001f;
let _e643 = swSeg_f((&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
param_39 = _e633;
param_40 = vec2<f32>(0.006f, 0.1f);
param_41 = vec2<f32>(0.015f, 0.34f);
param_42 = 0.008f;
param_43 = 0.001f;
let _e645 = swSeg_f((&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
param_44 = _e633;
param_45 = vec2<f32>(0.01f, 0.22f);
param_46 = vec2<f32>(0.08f, 0.31f);
param_47 = 0.004f;
param_48 = 0.001f;
let _e647 = swSeg_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
param_49 = _e633;
param_50 = vec2<f32>(-0.05f, 0.17f);
param_51 = vec2<f32>(-0.15f, 0.2f);
param_52 = 0.003f;
param_53 = 0.001f;
let _e649 = swSeg_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
param_54 = _e633;
param_55 = vec2<f32>(-0.075f, 0.21f);
param_56 = vec2<f32>(-0.12f, 0.29f);
param_57 = 0.004f;
param_58 = 0.001f;
let _e651 = swSeg_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
let _e653 = (*q_3);
let _e654 = (*q_3);
param_59 = (_e654 * 19f);
let _e656 = noise_f((&param_59));
let _e657 = (*q_3);
param_60 = ((_e657 * 23f) + vec2<f32>(9f, 9f));
let _e660 = noise_f((&param_60));
let _e664 = (*q_3);
(*q_3) = (_e664 + ((vec2<f32>(_e656, _e660) - vec2<f32>(0.5f, 0.5f)) * 0.034f));
param_61 = -1f;
let _e666 = (*q_3);
param_62 = _e666;
param_63 = 0.01f;
param_64 = 0.36f;
param_65 = 0.075f;
param_66 = 0.06f;
let _e667 = swClump_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
param_67 = _e667;
let _e668 = (*q_3);
param_68 = _e668;
param_69 = -0.075f;
param_70 = 0.325f;
param_71 = 0.075f;
param_72 = 0.05f;
let _e669 = swClump_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
param_73 = _e669;
let _e670 = (*q_3);
param_74 = _e670;
param_75 = 0.09f;
param_76 = 0.33f;
param_77 = 0.07f;
param_78 = 0.05f;
let _e671 = swClump_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78));
param_79 = _e671;
let _e672 = (*q_3);
param_80 = _e672;
param_81 = -0.14f;
param_82 = 0.265f;
param_83 = 0.07f;
param_84 = 0.045f;
let _e673 = swClump_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
param_85 = _e673;
let _e674 = (*q_3);
param_86 = _e674;
param_87 = 0.165f;
param_88 = 0.27f;
param_89 = 0.075f;
param_90 = 0.042f;
let _e675 = swClump_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
param_91 = _e675;
let _e676 = (*q_3);
param_92 = _e676;
param_93 = -0.05f;
param_94 = 0.255f;
param_95 = 0.065f;
param_96 = 0.04f;
let _e677 = swClump_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
param_97 = _e677;
let _e678 = (*q_3);
param_98 = _e678;
param_99 = 0.06f;
param_100 = 0.25f;
param_101 = 0.07f;
param_102 = 0.04f;
let _e679 = swClump_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
param_103 = _e679;
let _e680 = (*q_3);
param_104 = _e680;
param_105 = -0.175f;
param_106 = 0.205f;
param_107 = 0.06f;
param_108 = 0.03f;
let _e681 = swClump_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
param_109 = _e681;
let _e682 = (*q_3);
param_110 = _e682;
param_111 = 0.19f;
param_112 = 0.2f;
param_113 = 0.055f;
param_114 = 0.026f;
let _e683 = swClump_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
param_115 = _e683;
let _e684 = (*q_3);
param_116 = _e684;
param_117 = 0.02f;
param_118 = 0.2f;
param_119 = 0.04f;
param_120 = 0.022f;
let _e685 = swClump_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120));
param_121 = _e685;
let _e686 = (*q_3);
param_122 = _e686;
param_123 = 0.115f;
param_124 = 0.215f;
param_125 = 0.03f;
param_126 = 0.016f;
let _e687 = swClump_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126));
param_127 = _e687;
let _e688 = (*q_3);
param_128 = _e688;
param_129 = -0.1f;
param_130 = 0.18f;
param_131 = 0.03f;
param_132 = 0.015f;
let _e689 = swClump_f((&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132));
(*q_3) = _e653;
let _e690 = (*q_3);
param_133 = ((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * _e690) * 58f);
let _e693 = noise_f((&param_133));
let _e696 = (*q_3);
param_134 = ((((mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f)) * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * _e696) * 150f) + vec2<f32>(3f, 3f));
let _e700 = noise_f((&param_134));
let _e703 = (*q_3);
param_135 = ((_e703 * mat2x2<f32>(vec2<f32>(0.8f, 0.6f), vec2<f32>(-0.6f, 0.8f))) * 340f);
let _e706 = noise_f((&param_135));
let _e713 = (((_e689 - 0.25f) + (((((_e693 * 0.45f) + (_e700 * 0.35f)) + (_e706 * 0.3f)) - 0.55f) * 2.6f)) * 0.016f);
let _e714 = -(min(min(min(min(min(min(min(min(min(_e634, _e635), _e637), _e639), _e641), _e643), _e645), _e647), _e649), _e651));
swWood = _e714;
return vec2<f32>(max(_e714, _e713), _e713);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_136: vec2<f32>;
var param_137: vec2<f32>;
let _e477 = (*p_4);
param_136 = _e477;
let _e478 = hash21_f((&param_136));
let _e479 = (*p_4);
param_137 = ((_e479 + vec2(_e478)) + vec2<f32>(17.3f, 17.3f));
let _e483 = hash21_f((&param_137));
return vec2<f32>(_e478, _e483);
}
fn swFirs_f(p_5: ptr<function, vec2<f32>>, n: ptr<function, f32>, tall: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var phi_6291_: f32;
var phi_6290_: i32;
var local: f32;
var local_1: f32;
phi_6291_ = -1f;
phi_6290_ = -1i;
loop {
let _e482 = phi_6291_;
let _e484 = phi_6290_;
local = _e482;
if (_e484 <= 1i) {
let _e487 = (*p_5)[0u];
let _e488 = (*n);
let _e492 = (floor((_e487 * _e488)) + f32(_e484));
let _e493 = (*seed);
param_138 = vec2<f32>(_e492, _e493);
let _e495 = hash22_f((&param_138));
h_1 = _e495;
let _e496 = (*p_5)[0u];
let _e499 = h_1[0u];
let _e503 = (*n);
let _e505 = (_e496 - (((_e492 + 0.5f) + (0.7f * (_e499 - 0.5f))) / _e503));
let _e506 = (*tall);
let _e508 = h_1[1u];
let _e511 = (_e506 * (0.45f + (0.55f * _e508)));
let _e513 = (*p_5)[1u];
let _e514 = (_e513 / _e511);
let _e516 = h_1[0u];
let _e519 = (1f - _e514);
param_139 = vec2<f32>((_e514 * 40f), ((_e505 * 60f) + _e492));
let _e530 = noise_f((&param_139));
let _e534 = abs(_e505);
let _e536 = (*p_5)[1u];
let _e545 = (*p_5)[1u];
local_1 = max(max(_e482, min(min((((((_e519 * 0.2f) * _e511) * (0.75f + (0.5f * (1f - fract(((_e514 * 7f) + _e516)))))) * (0.85f + (0.4f * _e530))) - _e534), (_e536 + 0.2f)), (_e519 * _e511))), min((((0.02f * _e511) * _e519) - _e534), (_e511 - _e545)));
continue;
} else {
break;
}
continuing {
let _e554 = local_1;
phi_6291_ = _e554;
phi_6290_ = (_e484 + 1i);
}
}
let _e551 = local;
return _e551;
}
fn swFall_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e477 = (*b_2);
let _e478 = (*a_2);
let _e479 = (*x_1);
return (1f - smoothstep(_e477, _e478, _e479));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e475 = (*n_1);
return fract((sin((_e475 * 127.1f)) * 43758.547f));
}
fn swTurn_f(k_1: ptr<function, f32>, n_2: ptr<function, f32>) -> f32 {
var param_140: f32;
var param_141: f32;
var param_142: f32;
let _e480 = given.uTime;
let _e486 = (*k_1);
let _e488 = (((_e480 - (floor((_e480 / 7200f)) * 7200f)) * 0.11111111f) + (0.5f * _e486));
let _e491 = (*k_1);
(*n_2) = ((floor(_e488) * 2f) + _e491);
param_140 = 0.29f;
param_141 = 0.21f;
param_142 = abs((fract(_e488) - 0.5f));
let _e496 = swFall_f((&param_140), (&param_141), (&param_142));
return _e496;
}
fn swInk_f(c_7: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
let _e477 = (*c_7)[0u];
let _e479 = (*c_7)[1u];
let _e481 = (*c_7)[2u];
let _e483 = max(_e477, max(_e479, _e481));
let _e484 = (*c_7);
let _e487 = (_e484 / vec3(max(_e483, 0.0001f)));
let _e489 = (*k_2);
let _e491 = exp((-(_e483) * _e489));
return (vec3<f32>(2.1f, 1.98f, 1.75f) * exp(((vec3<f32>(2.6f, 2.6f, 2.6f) - ((_e487 * 1.75f) * _e487)) * (_e491 - 1f))));
}
fn swNear_f(p_6: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed_1: ptr<function, f32>, few: ptr<function, f32>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_143: vec2<f32>;
var h2_: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
let _e485 = (*p_6);
let _e486 = (*cell);
let _e489 = floor((_e485 / vec2(_e486)));
let _e490 = (*seed_1);
param_143 = (_e489 + vec2(_e490));
let _e493 = hash22_f((&param_143));
h_2 = _e493;
let _e494 = (*seed_1);
param_144 = ((_e489 + vec2(_e494)) + vec2<f32>(9.1f, 9.1f));
let _e498 = hash22_f((&param_144));
h2_ = _e498;
let _e499 = (*p_6);
let _e504 = (*cell);
let _e506 = (_e499 - (((_e489 + vec2<f32>(0.5f, 0.5f)) + ((_e493 - vec2<f32>(0.5f, 0.5f)) * 0.8f)) * _e504));
let _e507 = (*few);
let _e509 = h2_[0u];
let _e512 = h2_[1u];
let _e515 = (step(_e507, _e509) * (0.06f + pow(_e512, 6f)));
let _e517 = (0.0007f + (0.0013f * _e515));
let _e518 = swPx;
let _e520 = max(_e517, (0.7f * _e518));
let _e522 = length(_e506);
let _e523 = (*cell);
param_145 = 0.1f;
param_146 = 0.02f;
param_147 = (_e522 / _e523);
let _e525 = swFall_f((&param_145), (&param_146), (&param_147));
let _e527 = h_2[1u];
return ((mix(vec3<f32>(1f, 0.7f, 0.45f), vec3<f32>(0.7f, 0.84f, 1f), vec3(smoothstep(0.2f, 0.7f, _e527))) * _e515) * (((3.6f * clamp(((_e517 / _e520) * 1.2f), 0f, 1f)) * exp((-(dot(_e506, _e506)) / ((2f * _e520) * _e520)))) + ((0.2f * _e525) * exp((_e522 * -160f)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_400_: bool;
var phi_407_: bool;
var phi_414_: bool;
let _e476 = (*uv)[0u];
let _e477 = (_e476 < 0f);
phi_400_ = _e477;
if !(_e477) {
let _e479 = (*uv)[0u];
phi_400_ = (_e479 > 1f);
}
let _e482 = phi_400_;
phi_407_ = _e482;
if !(_e482) {
let _e485 = (*uv)[1u];
phi_407_ = (_e485 < 0f);
}
let _e488 = phi_407_;
phi_414_ = _e488;
if !(_e488) {
let _e491 = (*uv)[1u];
phi_414_ = (_e491 > 1f);
}
let _e494 = phi_414_;
if _e494 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e495 = (*uv);
let _e496 = textureSample(uMapT, uMapS, _e495);
return _e496;
}
fn swEddy_f(q_4: ptr<function, vec2<f32>>, f_1: ptr<function, f32>) -> vec2<f32> {
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
let _e481 = (*q_4);
let _e482 = (*f_1);
param_148 = ((_e481 * _e482) + vec2<f32>(5f, 5f));
let _e485 = noise_f((&param_148));
let _e487 = given.uTime;
let _e488 = (_e487 * 0.02f);
let _e493 = (*q_4);
let _e494 = (*f_1);
let _e497 = vec2((_e488 - (floor((_e488 / 512f)) * 512f)));
param_149 = (((_e493 * _e494) + vec2<f32>(0f, 0.35f)) + _e497);
let _e499 = noise_f((&param_149));
let _e500 = (*q_4);
let _e501 = (*f_1);
param_150 = (((_e500 * _e501) - vec2<f32>(0f, 0.35f)) + _e497);
let _e505 = noise_f((&param_150));
let _e507 = (*q_4);
let _e508 = (*f_1);
param_151 = (((_e507 * _e508) - vec2<f32>(0.35f, 0f)) + _e497);
let _e512 = noise_f((&param_151));
let _e513 = (*q_4);
let _e514 = (*f_1);
param_152 = (((_e513 * _e514) + vec2<f32>(0.35f, 0f)) + _e497);
let _e518 = noise_f((&param_152));
return (vec2<f32>((_e499 - _e505), (_e512 - _e518)) * (0.6f + _e485));
}
fn swTrails_f(p_7: ptr<function, vec2<f32>>, pole: ptr<function, vec2<f32>>, len: ptr<function, f32>) -> vec3<f32> {
var d: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var h_3: vec2<f32>;
var param_158: vec2<f32>;
var h2_1: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var sp: vec2<f32>;
var pc: vec4<f32>;
var param_168: vec2<f32>;
var phi_6221_: vec3<f32>;
var phi_6220_: i32;
var phi_6222_: f32;
var phi_6223_: f32;
var phi_6224_: f32;
var phi_6225_: f32;
var phi_6228_: f32;
var phi_6226_: f32;
var phi_6229_: f32;
var phi_6230_: f32;
var phi_6235_: f32;
var phi_6236_: f32;
var phi_6241_: f32;
var phi_6245_: f32;
var phi_6263_: f32;
var phi_6264_: f32;
var phi_6265_: f32;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e498 = (*p_7);
let _e499 = (*pole);
d = (_e498 - _e499);
let _e503 = given.uOwn[6i];
if (_e503 > 0f) {
let _e506 = (*p_7);
param_153 = _e506;
param_154 = 3.1f;
let _e507 = swEddy_f((&param_153), (&param_154));
let _e509 = d;
d = (_e509 + ((_e507 * (_e503 * 0.2f)) * smoothstep(0.02f, 0.25f, length(_e509))));
let _e515 = (*p_7);
param_155 = (_e515 + vec2<f32>(9f, 9f));
param_156 = 8f;
let _e517 = swEddy_f((&param_155), (&param_156));
let _e519 = d;
d = (_e519 + (_e517 * (_e503 * 0.05f)));
}
let _e522 = max(-(_e503), 0f);
let _e525 = given.uOwn[1i];
let _e527 = max(-(_e525), 0f);
let _e529 = given.uTime;
let _e530 = (_e529 * 0.005f);
let _e536 = given.uTravel;
let _e537 = (_e536 * 0.004f);
let _e542 = ((_e530 - (floor((_e530 / 6.2831855f)) * 6.2831855f)) + (_e537 - (floor((_e537 / 6.2831855f)) * 6.2831855f)));
let _e543 = d;
let _e544 = length(_e543);
let _e546 = d[1u];
let _e548 = d[0u];
let _e550 = atan2(_e546, (_e548 + 0.00001f));
let _e551 = (_e550 - _e542);
let _e554 = given.uCue;
let _e558 = cos(((_e550 - 0.9f) - (4.4f * (1f - _e554))));
phi_6221_ = vec3<f32>(0f, 0f, 0f);
phi_6220_ = 0i;
loop {
let _e565 = phi_6221_;
let _e567 = phi_6220_;
local_2 = _e565;
if (_e567 < 4i) {
let _e569 = f32(_e567);
let _e570 = (_e567 == 0i);
if _e570 {
phi_6223_ = 0.041f;
} else {
if (_e567 == 1i) {
phi_6222_ = 0.019f;
} else {
phi_6222_ = select(0.0078f, 0.0113f, (_e567 == 2i));
}
let _e575 = phi_6222_;
phi_6223_ = _e575;
}
let _e577 = phi_6223_;
let _e578 = swMany;
phi_6224_ = _e577;
if (_e578 != 1f) {
let _e580 = swMany;
phi_6224_ = (_e577 * _e580);
}
let _e583 = phi_6224_;
let _e584 = (_e522 > 0f);
phi_6225_ = _e583;
if _e584 {
phi_6225_ = (_e583 * (1f + (0.9f * _e522)));
}
let _e589 = phi_6225_;
let _e590 = (_e544 / _e589);
let _e591 = floor(_e590);
param_157 = ((_e591 + (17f * _e569)) + 1f);
let _e595 = hash11_f((&param_157));
let _e597 = (_e551 + (_e595 * 6.2831855f));
let _e601 = (_e597 - (floor((_e597 / 6.2831855f)) * 6.2831855f));
let _e603 = (_e601 * 0.4774648f);
let _e604 = floor(_e603);
let _e607 = (11f * _e569);
param_158 = vec2<f32>(((_e591 * 1.31f) + 3f), (_e604 + _e607));
let _e610 = hash22_f((&param_158));
h_3 = _e610;
param_159 = vec2<f32>(((_e591 * 0.77f) + 41f), ((_e604 + 5f) + _e607));
let _e616 = hash22_f((&param_159));
h2_1 = _e616;
let _e619 = h_3[0u];
let _e623 = (((_e591 + 0.5f) + ((_e619 - 0.5f) * 0.36f)) * _e589);
let _e624 = (*len);
let _e626 = h2_1[1u];
let _e629 = (_e624 * (0.85f + (0.15f * _e626)));
let _e631 = h_3[1u];
let _e633 = (0.56f + (0.41f * _e631));
phi_6228_ = _e633;
phi_6226_ = _e629;
if (_e525 > 0f) {
let _e635 = h_3[1u];
let _e638 = mix(_e633, (0.975f - (0.05f * _e635)), _e525);
phi_6228_ = _e638;
phi_6226_ = mix(_e629, _e638, _e525);
}
let _e641 = phi_6228_;
let _e643 = phi_6226_;
let _e644 = (_e527 > 0f);
phi_6229_ = _e643;
if _e644 {
let _e645 = (1f - _e527);
phi_6229_ = mix(_e643, 0.0025f, (1f - ((_e645 * _e645) * _e645)));
}
let _e651 = phi_6229_;
let _e652 = (_e603 - _e604);
let _e653 = (_e652 - _e641);
let _e655 = ((_e653 + _e651) / _e651);
let _e657 = h2_1[0u];
let _e658 = h2_1[0u];
let _e659 = (_e657 * _e658);
let _e663 = (0.05f + (((1.1f * _e659) * _e659) * _e659));
let _e666 = h2_1[0u];
let _e668 = h2_1[1u];
let _e672 = smoothstep(0f, 0.2f, (((_e623 * 0.75f) + 0.3f) - fract(((_e666 * 7f) + _e668))));
let _e676 = given.uTone;
let _e679 = swPx;
let _e681 = max(((0.0006f + (0.0008f * _e663)) * mix(1.25f, 0.8f, _e676)), (0.55f * _e679));
let _e682 = swMany;
phi_6235_ = _e681;
if (_e682 != 1f) {
let _e684 = swMany;
if (_e684 > 1f) {
let _e686 = swMany;
let _e687 = swMany;
phi_6230_ = (_e686 * _e687);
} else {
let _e689 = swMany;
phi_6230_ = _e689;
}
let _e691 = phi_6230_;
let _e693 = swPx;
phi_6235_ = max((_e681 * _e691), (0.55f * _e693));
}
let _e697 = phi_6235_;
phi_6236_ = _e697;
if _e584 {
let _e698 = h2_1[1u];
phi_6236_ = (_e697 * (1f + ((_e522 * (3.4f + (2f * _e698))) * min((_e589 * 50f), 1.2f))));
}
let _e708 = phi_6236_;
phi_6241_ = _e708;
if _e644 {
phi_6241_ = (_e708 * (1f + (0.7f * _e527)));
}
let _e713 = phi_6241_;
let _e714 = (_e655 - 1f);
let _e718 = max((((_e714 * _e651) * 2.094f) * _e544), 0f);
let _e719 = (_e544 - _e623);
let _e730 = ((exp((-(((_e719 * _e719) + (_e718 * _e718))) / ((2f * _e713) * _e713))) * smoothstep(0f, 0.45f, _e655)) * _e672);
phi_6245_ = _e730;
if _e584 {
let _e731 = (_e719 / _e713);
param_160 = vec2<f32>(((_e731 * 5f) + (_e591 * 7f)), (((_e551 * 14f) * (0.4f + _e544)) + _e591));
let _e740 = noise_f((&param_160));
param_161 = vec2<f32>(((_e731 * 13f) + (_e591 * 3f)), ((_e551 * 40f) * (0.3f + _e544)));
let _e749 = noise_f((&param_161));
let _e751 = ((_e740 * 0.6f) + (_e749 * 0.4f));
phi_6245_ = mix(_e730, ((((((1f - smoothstep(1f, 1.35f, (abs(_e731) + (0.6f * (_e751 - 0.5f))))) * (1f - smoothstep(0.97f, 1f, (_e655 + (0.05f * _e751))))) * smoothstep(0f, 0.35f, (_e655 - (0.3f * _e751)))) * _e672) * (0.25f + (0.75f * _e751))) * 0.8f), _e522);
}
let _e774 = phi_6245_;
param_162 = 0.5f;
param_163 = 0.4f;
param_164 = abs(((_e590 - _e591) - 0.5f));
let _e778 = swFall_f((&param_162), (&param_163), (&param_164));
param_165 = 1f;
param_166 = 0.985f;
param_167 = _e652;
let _e779 = swFall_f((&param_165), (&param_166), (&param_167));
let _e783 = (_e653 + (_e651 * 0.5f));
let _e787 = ((_e551 - (_e783 * 2.0943952f)) + _e542);
let _e788 = (*pole);
sp = (_e788 + (vec2<f32>(cos(_e787), sin(_e787)) * _e623));
let _e795 = sp[0u];
let _e799 = sp[1u];
param_168 = vec2<f32>(((_e795 * 0.58823526f) + 0.5f), (0.95f - ((_e799 + 0.25f) * 1.25f)));
let _e804 = piece_f((&param_168));
pc = _e804;
let _e807 = pc[3u];
let _e811 = h2_1[1u];
let _e815 = h2_1[1u];
let _e820 = pc[3u];
let _e826 = pc[3u];
let _e828 = given.uEnergy;
if _e570 {
let _e833 = given.uPhrase;
phi_6265_ = (2f + _e833);
} else {
if (_e567 == 1i) {
phi_6264_ = 1.2f;
} else {
if (_e567 == 2i) {
phi_6263_ = 0.9f;
} else {
let _e838 = given.uTexture;
phi_6263_ = (0.6f + (0.5f * _e838));
}
let _e842 = phi_6263_;
phi_6264_ = _e842;
}
let _e844 = phi_6264_;
phi_6265_ = _e844;
}
let _e846 = phi_6265_;
let _e856 = given.uHigh;
let _e857 = h_3[0u];
let _e859 = (_e529 * (1f + _e857));
let _e864 = h_3[1u];
let _e875 = given.uLevel;
local_3 = (_e565 + (((((mix(mix(mix(vec3<f32>(1f, 0.5f, 0.2f), vec3<f32>(1f, 0.9f, 0.75f), vec3(smoothstep(0f, 0.3f, _e811))), vec3<f32>(0.4f, 0.65f, 1f), vec3(smoothstep(0.3f, 0.6f, _e815))), ((_e804.xyz / vec3(max(_e807, 0.03f))) * 1.4f), vec3((clamp((_e820 * 1.1f), 0f, 1f) * 0.8f))) * (_e774 * (_e778 * _e779))) * (((_e663 * (0.8f + (0.35f * _e875))) + ((_e826 * (0.4f + (1.2f * _e828))) * (0.16f + (1.5f * _e663)))) + ((exp(((_e558 - 1f) * 5f)) * _e554) * (0.2f + (2f * _e663))))) * _e846) * ((0.6f + (0.4f * clamp(_e655, 0f, 1f))) + (exp(((((((_e714 * (1f - _e655)) * _e651) * _e651) * _e544) * _e544) * 12000f)) * (0.5f + (_e856 * (0.8f + (0.7f * sin(((_e859 - (floor((_e859 / 6.2831855f)) * 6.2831855f)) + (_e864 * 30f)))))))))) * mix(0.85f, 1.15f, _e676)));
continue;
} else {
break;
}
continuing {
let _e902 = local_3;
phi_6221_ = _e902;
phi_6220_ = (_e567 + 1i);
}
}
let _e899 = local_2;
return _e899;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e475 = (*a_3);
let _e476 = cos(_e475);
let _e477 = (*a_3);
let _e478 = sin(_e477);
return mat2x2<f32>(vec2<f32>(_e476, -(_e478)), vec2<f32>(_e478, _e476));
}
fn fbm_f(p_8: ptr<function, vec2<f32>>) -> f32 {
var param_169: vec2<f32>;
var param_170: f32;
var phi_6162_: f32;
var phi_6161_: f32;
var phi_6160_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_6162_ = 0.5f;
phi_6161_ = 0f;
phi_6160_ = 0i;
loop {
let _e478 = phi_6162_;
let _e480 = phi_6161_;
let _e482 = phi_6160_;
local_4 = _e480;
if (_e482 < 5i) {
let _e484 = (*p_8);
param_169 = _e484;
let _e485 = noise_f((&param_169));
param_170 = 0.5f;
let _e488 = rot_f((&param_170));
let _e489 = (*p_8);
(*p_8) = (((_e488 * _e489) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e478 * 0.5f);
local_6 = (_e480 + (_e478 * _e485));
continue;
} else {
break;
}
continuing {
let _e499 = local_5;
phi_6162_ = _e499;
let _e502 = local_6;
phi_6161_ = _e502;
phi_6160_ = (_e482 + 1i);
}
}
let _e496 = local_4;
return _e496;
}
fn swLine_f(x_2: ptr<function, f32>) -> f32 {
let _e475 = (*x_2);
(*x_2) = (_e475 + 0.36f);
let _e477 = (*x_2);
let _e479 = (*x_2);
let _e481 = (*x_2);
let _e486 = (*x_2);
return ((-0.3f - (((0.11f * _e477) * _e479) / (0.25f + abs(_e481)))) + (0.012f * sin(((_e486 * 5.3f) + 1f))));
}
fn swPole_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var base: vec2<f32>;
var gp: vec2<f32>;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var m: vec2<f32>;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var h_4: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var dir: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var tree: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var phi_6375_: f32;
var phi_6374_: f32;
var phi_6292_: vec2<f32>;
var phi_6296_: vec2<f32>;
var phi_6293_: vec3<f32>;
var phi_6297_: vec3<f32>;
var phi_6298_: vec3<f32>;
var phi_6315_: vec3<f32>;
var phi_6314_: vec3<f32>;
var phi_6299_: i32;
var phi_6394_: vec3<f32>;
var phi_6389_: f32;
var phi_6388_: f32;
var phi_6301_: f32;
var phi_6300_: i32;
var local_7: f32;
var local_8: f32;
var phi_6308_: f32;
var phi_6305_: vec3<f32>;
var phi_6304_: vec3<f32>;
var phi_6303_: vec3<f32>;
var phi_6322_: vec3<f32>;
var phi_6319_: vec3<f32>;
var phi_6309_: vec3<f32>;
var phi_6317_: vec3<f32>;
var local_9: vec3<f32>;
var phi_6323_: vec3<f32>;
var phi_6324_: vec3<f32>;
var phi_6357_: f32;
var phi_6331_: vec3<f32>;
var phi_6329_: i32;
var phi_6383_: f32;
var phi_6404_: f32;
var phi_6356_: f32;
var phi_6330_: vec3<f32>;
var phi_6352_: vec3<f32>;
var phi_6382_: vec3<f32>;
var phi_6380_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
let _e550 = given.uOwn[0i];
let _e556 = given.uOwn[3i];
let _e557 = max(_e556, 0f);
let _e559 = max(-(_e556), 0f);
let _e562 = given.uOwn[4i];
let _e564 = max(-(_e562), 0f);
phi_6374_ = 0f;
if (_e562 > 0f) {
let _e567 = (-0.75f + (0.45f * _e562));
let _e569 = (*p_9)[1u];
let _e570 = (_e567 - _e569);
phi_6375_ = 0f;
if (_e570 > 0f) {
let _e572 = (0.05f + _e570);
let _e575 = clamp((_e570 * 6f), 0f, 1f);
let _e580 = (*p_9)[0u];
let _e584 = given.uTime;
let _e585 = (_e584 * 0.35f);
param_171 = vec2<f32>((_e580 * 5f), ((7f / _e572) + (_e585 - (floor((_e585 / 1024f)) * 1024f))));
let _e592 = noise_f((&param_171));
let _e596 = given.uLow;
let _e602 = (*p_9)[0u];
let _e605 = (_e584 * 0.5f);
param_172 = vec2<f32>((_e602 * 24f), ((_e570 * 190f) - (_e605 - (floor((_e605 / 1024f)) * 1024f))));
let _e612 = noise_f((&param_172));
(*p_9)[1u] = (((_e567 + (_e570 * 1.08f)) + (((_e575 * 0.012f) * (_e592 - 0.5f)) * (1f + (3f * _e596)))) + ((0.005f * _e575) * (_e612 - 0.5f)));
let _e617 = (*p_9)[0u];
let _e621 = (_e584 * 0.3f);
param_173 = vec2<f32>(((_e617 * 9f) + 4f), ((11f / _e572) - (_e621 - (floor((_e621 / 1024f)) * 1024f))));
let _e628 = noise_f((&param_173));
let _e631 = (*p_9)[0u];
(*p_9)[0u] = (_e631 + ((_e575 * 0.008f) * (_e628 - 0.5f)));
phi_6375_ = 1f;
}
let _e634 = phi_6375_;
phi_6374_ = _e634;
}
let _e636 = phi_6374_;
let _e639 = given.uRes[0u];
let _e642 = given.uRes[1u];
let _e645 = min(((_e639 / _e642) * 0.56179774f), 1f);
let _e650 = vec2<f32>((0.2f * _e645), (0.045f + (0.2f * (1f - _e645))));
base = vec2<f32>((-0.36f * _e645), 0f);
phi_6296_ = _e650;
if (_e550 != 0f) {
if (max(_e550, 0f) > 0f) {
phi_6292_ = vec2<f32>((-0.1f * _e645), 0.62f);
} else {
phi_6292_ = vec2<f32>((0.16f * _e645), -0.23f);
}
let _e660 = phi_6292_;
phi_6296_ = mix(_e650, _e660, vec2(abs(_e550)));
}
let _e665 = phi_6296_;
let _e667 = (*p_9)[0u];
let _e669 = base[0u];
let _e673 = (*p_9)[1u];
gp = vec2<f32>(((_e667 - _e669) - 0.36f), _e673);
param_174 = -0.36f;
let _e675 = swLine_f((&param_174));
base[1u] = (_e675 - 0.006f);
let _e679 = given.uLoop;
let _e686 = (*p_9)[1u];
let _e687 = (_e686 + 0.3f);
let _e688 = (*p_9)[0u];
let _e689 = (_e688 + 0.45f);
let _e695 = given.uKind[0i];
let _e697 = max(_e687, 0f);
let _e706 = given.uDrone;
let _e710 = given.uMic;
let _e715 = (*p_9);
let _e718 = given.uTime;
let _e719 = (_e718 * 0.006f);
param_175 = ((_e715 * vec2<f32>(2.2f, 4.5f)) + vec2<f32>((_e719 - (floor((_e719 / 256f)) * 256f)), 0f));
let _e726 = noise_f((&param_175));
let _e728 = (*p_9);
param_176 = ((_e728 * vec2<f32>(5f, 10f)) + vec2<f32>(3f, -2f));
let _e731 = noise_f((&param_176));
let _e733 = ((_e726 * 0.6f) + (_e731 * 0.4f));
let _e735 = (*p_9)[0u];
let _e737 = ((_e686 + 0.10000001f) - (0.05f * _e735));
let _e745 = given.uKind[1i];
let _e749 = given.uPad;
let _e753 = ((mix(vec3<f32>(0.022f, 0.05f, 0.1f), vec3<f32>(0.0025f, 0.006f, 0.022f), vec3(smoothstep(0f, 0.7f, _e687))) + ((mix(vec3<f32>(0.75f, 0.26f, 0.07f), _e695, vec3<f32>(0.2f, 0.2f, 0.2f)) * exp(((_e697 * -8.5f) - ((_e689 * _e689) * 1.6f)))) * ((0.28f + (0.45f * _e706)) + (0.2f * _e710)))) + ((mix(vec3<f32>(0.05f, 0.2f, 0.12f), _e745, vec3<f32>(0.3f, 0.3f, 0.3f)) * (exp(((_e737 * -6f) * (_e737 * 6f))) * _e733)) * (0.04f + (0.22f * _e749))));
let _e754 = (_e559 > 0f);
phi_6293_ = _e753;
if _e754 {
let _e759 = given.uKind[3i];
let _e774 = given.uLevel;
phi_6293_ = mix(_e753, (mix((((_e745 * _e745) * 1.15f) + ((_e759 * 0.25f) * exp((_e697 * -7f)))), ((_e695 * _e695) * 0.6f), vec3(smoothstep(-0.02f, 0.7f, (_e687 + (0.06f * (_e733 - 0.5f)))))) * (0.85f + (0.25f * _e774))), vec3(_e559));
}
let _e781 = phi_6293_;
let _e784 = (_e781 * (0.75f + (0.5f * _e733)));
let _e787 = given.uOwn[7i];
phi_6297_ = _e784;
if (_e787 > 0f) {
param_177 = 0.75f;
let _e789 = rot_f((&param_177));
let _e790 = (*p_9);
let _e792 = (_e789 * (_e790 - vec2<f32>(0.1f, 0.05f)));
m = _e792;
param_178 = ((_e792 * 5f) + vec2<f32>(3f, 3f));
let _e795 = fbm_f((&param_178));
param_179 = ((_e792 * vec2<f32>(9f, 16f)) + vec2<f32>(11f, 11f));
let _e798 = fbm_f((&param_179));
let _e800 = m[1u];
let _e803 = (_e800 + (0.2f * (_e795 - 0.5f)));
let _e807 = exp(((_e803 * -5.5555553f) * (_e803 * 5.5555553f)));
let _e821 = given.uLevel;
let _e826 = (_e792 * 190f);
let _e827 = floor(_e826);
param_180 = (_e827 + vec2<f32>(3f, 3f));
let _e829 = hash22_f((&param_180));
h_4 = _e829;
let _e839 = ((0.5f * _e807) * _e795);
param_181 = (_e827 + vec2<f32>(9f, 9f));
let _e843 = hash21_f((&param_181));
let _e848 = h_4[0u];
phi_6297_ = ((_e784 + ((mix(vec3<f32>(0.5f, 0.58f, 0.8f), _e745, vec3<f32>(0.5f, 0.5f, 0.5f)) * (((_e787 * _e807) * (0.2f + ((2.6f * _e795) * _e795))) * (1f - smoothstep(0.25f, 0.85f, _e798)))) * ((0.5f + (0.5f * _e749)) + (0.35f * _e821)))) + vec3(((((_e787 * (1f - smoothstep(0.05f, 0.22f, length((((_e826 - _e827) - vec2<f32>(0.2f, 0.2f)) - (_e829 * 0.6f)))))) * smoothstep((1.02f - _e839), (1.08f - _e839), (_e843 + 0.06f))) * (0.5f + (0.6f * _e848))) * smoothstep(0.05f, 0.3f, _e687))));
}
let _e857 = phi_6297_;
let _e858 = (*p_9);
let _e860 = given.uSpace;
param_182 = (_e858 * (1.04f - (0.08f * _e860)));
param_183 = _e665;
param_184 = (0.5f * mix(0.36f, 1f, (0.5f - (0.5f * cos((6.2831855f * _e679))))));
let _e864 = swTrails_f((&param_182), (&param_183), (&param_184));
let _e873 = (_e857 + ((_e864 * (0.45f + (0.8f * (1f - _e733)))) * smoothstep(-0.02f, (0.3f - (0.2f * max(-(_e550), 0f))), _e687)));
let _e876 = given.uOwn[1i];
phi_6298_ = _e873;
if (_e876 < 0f) {
let _e878 = (_e718 * 0.005f);
let _e884 = given.uTravel;
let _e885 = (_e884 * 0.004f);
param_185 = ((_e878 - (floor((_e878 / 6.2831855f)) * 6.2831855f)) + (_e885 - (floor((_e885 / 6.2831855f)) * 6.2831855f)));
let _e891 = rot_f((&param_185));
let _e892 = (*p_9);
let _e895 = swMany;
let _e898 = ((_e891 * (_e892 - _e665)) / vec2(max(_e895, 1f)));
param_186 = _e898;
param_187 = 0.06f;
param_188 = 5f;
param_189 = 0.35f;
let _e902 = swNear_f((&param_186), (&param_187), (&param_188), (&param_189));
param_190 = 1f;
let _e903 = rot_f((&param_190));
param_191 = (_e903 * _e898);
param_192 = 0.023f;
param_193 = 11f;
param_194 = 0.5f;
let _e905 = swNear_f((&param_191), (&param_192), (&param_193), (&param_194));
let _e910 = given.uTexture;
phi_6298_ = (_e873 + (((_e902 + (_e905 * 0.8f)) * (-(_e876) * smoothstep(0f, 0.25f, _e687))) * (0.8f + (0.5f * _e910))));
}
let _e916 = phi_6298_;
let _e917 = (_e557 > 0f);
phi_6315_ = _e916;
if _e917 {
param_195 = _e916;
param_196 = 2.6f;
let _e918 = swInk_f((&param_195), (&param_196));
phi_6315_ = mix(_e916, _e918, vec3(_e557));
}
let _e922 = phi_6315_;
phi_6314_ = _e922;
phi_6299_ = 0i;
loop {
let _e924 = phi_6314_;
let _e926 = phi_6299_;
local_9 = _e924;
if (_e926 < 2i) {
param_197 = f32(_e926);
let _e929 = swTurn_f((&param_197), (&param_198));
let _e930 = param_198;
let _e932 = given.uHits;
let _e933 = (_e929 * _e932);
if (_e933 < 0.003f) {
phi_6394_ = _e924;
continue;
}
param_199 = (_e930 + 2f);
let _e936 = hash11_f((&param_199));
let _e937 = mix(0.5f, 2.7f, _e936);
let _e938 = cos(_e937);
param_200 = (_e930 + 5f);
let _e941 = hash11_f((&param_200));
let _e945 = normalize(vec2<f32>((_e938 * 1.2f), (-0.45f - (0.4f * _e941))));
dir = _e945;
let _e954 = (*p_9);
let _e955 = (_e954 - ((_e665 * 0.5f) + vec2<f32>(((_e938 * 0.3f) * _e645), (0.12f + (0.2f * sin(_e937))))));
let _e956 = dot(_e955, _e945);
let _e958 = dir[1u];
let _e961 = dir[0u];
let _e963 = dot(_e955, vec2<f32>(-(_e958), _e961));
let _e967 = ((0.1f + (0.24f * (1f - _e932))) - _e956);
param_201 = 0.3f;
param_202 = 0f;
param_203 = _e967;
let _e968 = swFall_f((&param_201), (&param_202), (&param_203));
let _e974 = swPx;
let _e976 = max(((0.0017f * _e968) * (0.35f + (0.65f * smoothstep(-0.003f, 0.012f, _e967)))), (0.8f * _e974));
let _e978 = max(_e967, 0f);
let _e984 = ((smoothstep(-0.003f, 0.006f, _e967) * exp((_e978 * -9f))) * smoothstep(0f, 0.06f, _e956));
let _e987 = given.uKind[4i];
let _e999 = abs(_e963);
let _e1006 = length(vec2<f32>(_e967, _e963));
let _e1016 = ((mix(vec3<f32>(1f, 1f, 1f), _e987, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e933) * (((((_e984 * 8f) * exp(((-(_e963) * _e963) / ((2f * _e976) * _e976)))) + ((0.4f * _e984) * exp((_e999 * -80f)))) + (0.8f * exp((_e1006 * -32f)))) + (0.1f * exp((_e1006 * -7f)))));
phi_6394_ = ((_e924 + (_e1016 * (1f - _e557))) * exp((_e1016 * (-2f * _e557))));
continue;
} else {
break;
}
continuing {
let _e1025 = phi_6394_;
phi_6314_ = _e1025;
phi_6299_ = (_e926 + 1i);
}
}
let _e1027 = (*p_9)[0u];
let _e1029 = (_e718 * 0.012f);
let _e1035 = (*p_9)[1u];
param_204 = vec2<f32>(((_e1027 * 2.5f) + (_e1029 - (floor((_e1029 / 256f)) * 256f))), (_e1035 * 14f));
let _e1038 = noise_f((&param_204));
let _e1040 = (*p_9)[0u];
let _e1042 = (_e718 * 0.018f);
let _e1048 = (*p_9)[1u];
param_205 = vec2<f32>(((_e1040 * 6f) - (_e1042 - (floor((_e1042 / 256f)) * 256f))), (_e1048 * 30f));
let _e1051 = noise_f((&param_205));
let _e1053 = ((_e1038 * 0.6f) + (_e1051 * 0.4f));
let _e1054 = (*p_9)[0u];
param_206 = vec2<f32>(((_e1054 * 2.4f) + 3f), 1f);
let _e1058 = noise_f((&param_206));
let _e1061 = (*p_9)[0u];
param_207 = vec2<f32>((_e1061 * 7f), 4f);
let _e1064 = noise_f((&param_207));
let _e1067 = (*p_9)[0u];
param_208 = vec2<f32>((_e1067 * 33f), 4f);
let _e1070 = noise_f((&param_208));
let _e1072 = (((-0.245f + (0.06f * _e1058)) + (0.02f * _e1064)) + (0.006f * _e1070));
let _e1073 = (_e564 > 0f);
phi_6308_ = _e1072;
if _e1073 {
let _e1074 = (*p_9)[0u];
phi_6389_ = ((_e1074 * 1.25f) + 0.2f);
phi_6388_ = 0.5f;
phi_6301_ = 0f;
phi_6300_ = 0i;
loop {
let _e1078 = phi_6389_;
let _e1080 = phi_6388_;
let _e1082 = phi_6301_;
let _e1084 = phi_6300_;
local_7 = _e1082;
local_8 = _e1082;
if (_e1084 < 5i) {
let _e1086 = (*p_9)[1u];
let _e1088 = f32(_e1084);
param_209 = vec2<f32>((_e1078 + ((_e1086 * 0.12f) * _e1088)), (3f + (_e1088 * 7f)));
let _e1094 = noise_f((&param_209));
local_10 = (_e1078 * 2.1f);
local_11 = (_e1080 * 0.48f);
local_12 = (_e1082 + (_e1080 * (1f - (2f * abs((_e1094 - 0.5f))))));
continue;
} else {
break;
}
continuing {
let _e1603 = local_10;
phi_6389_ = _e1603;
let _e1606 = local_11;
phi_6388_ = _e1606;
let _e1609 = local_12;
phi_6301_ = _e1609;
phi_6300_ = (_e1084 + 1i);
}
}
let _e1105 = local_7;
let _e1108 = local_8;
let _e1112 = (*p_9)[0u];
phi_6308_ = (_e1072 + ((_e564 * (((1.05f * _e1105) * _e1108) - 0.17f)) * (0.75f + (0.35f * smoothstep(-0.6f, 0.6f, _e1112)))));
}
let _e1119 = phi_6308_;
let _e1120 = (*p_9)[0u];
param_210 = vec2<f32>(((_e1120 * 1.7f) + 9f), 6f);
let _e1124 = noise_f((&param_210));
let _e1127 = (*p_9)[0u];
param_211 = vec2<f32>((_e1127 * 9f), 8f);
let _e1130 = noise_f((&param_211));
let _e1132 = ((-0.335f + (0.09f * _e1124)) + (0.016f * _e1130));
let _e1133 = (*p_9)[0u];
param_212 = vec2<f32>((_e1133 * 150f), 2f);
let _e1136 = noise_f((&param_212));
let _e1138 = (*p_9)[0u];
param_213 = vec2<f32>((_e1138 * 62f), 8f);
let _e1141 = noise_f((&param_213));
let _e1143 = (*p_9)[0u];
param_214 = vec2<f32>((_e1143 * 11f), 7f);
let _e1146 = noise_f((&param_214));
let _e1160 = (0.6f * _e1053);
let _e1164 = given.uLow;
let _e1167 = (((vec3<f32>(0.03f, 0.045f, 0.075f) + ((mix(vec3<f32>(0.5f, 0.2f, 0.07f), _e695, vec3<f32>(0.2f, 0.2f, 0.2f)) * exp((((-0.45f - _e688) * _e689) * 2.5f))) * (0.06f + (0.15f * _e706)))) * (0.5f + _e1160)) * (0.8f + (0.7f * _e1164)));
phi_6305_ = _e1167;
phi_6304_ = vec3<f32>(0.0045f, 0.007f, 0.013f);
phi_6303_ = vec3<f32>(0.009f, 0.015f, 0.03f);
if _e754 {
let _e1168 = (_e745 * _e745);
let _e1179 = given.uKind[2i];
phi_6305_ = mix(_e1167, (_e1168 * (0.3f + (0.5f * _e1053))), vec3(_e559));
phi_6304_ = (vec3<f32>(0.0045f, 0.007f, 0.013f) + ((mix(_e1168, (_e1179 * _e1179), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e559) * 0.1f));
phi_6303_ = (vec3<f32>(0.009f, 0.015f, 0.03f) + ((_e1168 * _e559) * 0.22f));
}
let _e1186 = phi_6305_;
let _e1188 = phi_6304_;
let _e1190 = phi_6303_;
phi_6322_ = _e1188;
phi_6319_ = _e1186;
phi_6309_ = _e1190;
if _e917 {
let _e1191 = vec3(_e557);
phi_6322_ = mix(_e1188, vec3<f32>(0.3f, 0.31f, 0.32f), _e1191);
phi_6319_ = mix(_e1186, (vec3<f32>(1.1f, 1.05f, 0.92f) * (0.6f + _e1160)), _e1191);
phi_6309_ = mix(_e1190, vec3<f32>(0.75f, 0.76f, 0.76f), _e1191);
}
let _e1198 = phi_6322_;
let _e1200 = phi_6319_;
let _e1202 = phi_6309_;
phi_6317_ = _e1202;
if _e1073 {
let _e1203 = (*p_9)[1u];
let _e1205 = (*p_9)[0u];
let _e1207 = (*p_9)[1u];
let _e1210 = (*p_9)[1u];
let _e1212 = (*p_9)[0u];
param_215 = vec2<f32>(((_e1205 * 9f) + (_e1207 * 5f)), ((_e1210 * 7f) - (_e1212 * 2f)));
let _e1216 = fbm_f((&param_215));
let _e1217 = (_e1216 - 0.5f);
let _e1218 = (*p_9)[0u];
let _e1220 = (*p_9)[1u];
let _e1223 = (*p_9)[1u];
param_216 = vec2<f32>(((_e1218 * 7f) - (_e1220 * 5f)), (_e1223 * 6f));
let _e1226 = noise_f((&param_216));
let _e1228 = (*p_9)[0u];
let _e1230 = (*p_9)[1u];
let _e1233 = (*p_9)[1u];
param_217 = vec2<f32>(((_e1228 * 19f) - (_e1230 * 15f)), (_e1233 * 11f));
let _e1236 = noise_f((&param_217));
let _e1250 = given.uKind[3i];
let _e1255 = vec3(smoothstep(0.42f, 0.6f, (((_e1226 * 0.6f) + (_e1236 * 0.4f)) + (0.35f * _e1217))));
phi_6317_ = mix(_e1202, mix(((_e1202 * 1.6f) + vec3<f32>(0.02f, 0.02f, 0.02f)), mix(mix(mix(vec3<f32>(0.1f, 0.14f, 0.22f), (_e695 * 0.3f), vec3<f32>(0.4f, 0.4f, 0.4f)), (mix(vec3<f32>(0.5f, 0.52f, 0.58f), _e1250, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.7f + (0.6f * _e706))), _e1255), mix(vec3<f32>(0.8f, 0.82f, 0.86f), vec3<f32>(1.8f, 1.75f, 1.65f), _e1255), vec3(_e557)), vec3((1f - smoothstep(-0.02f, 0.3f, ((_e1119 - _e1203) + (0.5f * _e1217)))))), vec3(_e564));
}
let _e1267 = phi_6317_;
let _e1270 = (*p_9)[1u];
let _e1277 = swPx;
let _e1279 = swPx;
let _e1280 = (*p_9)[1u];
let _e1285 = local_9;
let _e1288 = (*p_9)[1u];
let _e1293 = swPx;
let _e1295 = swPx;
let _e1296 = (*p_9)[1u];
let _e1302 = gp[0u];
let _e1304 = (*p_9)[1u];
param_218 = vec2<f32>(((_e1302 * 260f) + (_e1304 * 60f)), 7f);
let _e1308 = noise_f((&param_218));
let _e1309 = gp[0u];
param_219 = vec2<f32>((_e1309 * 41f), 3f);
let _e1312 = noise_f((&param_219));
let _e1314 = gp[0u];
param_220 = _e1314;
let _e1315 = swLine_f((&param_220));
let _e1316 = gp[0u];
param_221 = vec2<f32>((_e1316 * 30f), 2f);
let _e1319 = noise_f((&param_221));
let _e1324 = base;
let _e1326 = (*p_9);
let _e1329 = length(((_e1326 - (_e1324 + vec2<f32>(0.05f, 0.012f))) * vec2<f32>(1f, 1.4f)));
let _e1331 = given.uKeys;
let _e1333 = (0.16f + (0.8f * _e1331));
phi_6323_ = vec3<f32>(0.0022f, 0.003f, 0.005f);
if _e917 {
phi_6323_ = mix(vec3<f32>(0.0022f, 0.003f, 0.005f), vec3<f32>(0.06f, 0.062f, 0.07f), vec3(_e557));
}
let _e1337 = phi_6323_;
phi_6324_ = _e1337;
if _e754 {
let _e1340 = given.uKind[2i];
phi_6324_ = (_e1337 + (((_e1340 * _e559) * _e1340) * 0.035f));
}
let _e1346 = phi_6324_;
let _e1347 = (vec3<f32>(1f, 0.5f, 0.16f) * _e1333);
let _e1353 = gp[0u];
let _e1355 = (*p_9)[1u];
let _e1357 = gp[0u];
param_222 = vec2<f32>((_e1353 * 120f), ((_e1355 * 60f) - (_e1357 * 10f)));
let _e1361 = noise_f((&param_222));
let _e1365 = swPx;
let _e1367 = swPx;
let _e1368 = (*p_9)[1u];
let _e1372 = mix(mix(mix(_e1285, (_e1267 + (_e1200 * smoothstep(0f, (0.12f + (0.3f * _e564)), ((_e1119 - _e1270) - (0.12f * _e564))))), vec3(smoothstep(-(_e1277), _e1279, (_e1119 - _e1280)))), (_e1198 + ((_e1200 * 0.8f) * smoothstep(0f, 0.16f, (_e1132 - _e1288)))), vec3(smoothstep(-(_e1293), _e1295, ((_e1132 + (((0.026f * _e1136) * _e1141) * smoothstep(0.3f, 0.8f, _e1146))) - _e1296)))), (_e1346 + (((_e1347 * exp((_e1329 * -17f))) * 0.16f) * (0.3f + _e1361))), vec3(smoothstep(-(_e1365), _e1367, (((_e1315 + (0.004f * _e1319)) + (0.016f * (_e1308 * _e1312))) - _e1368))));
phi_6356_ = 0f;
phi_6330_ = _e1372;
if (_e787 < 0f) {
phi_6357_ = 0f;
phi_6331_ = _e1372;
phi_6329_ = 0i;
loop {
let _e1375 = phi_6357_;
let _e1377 = phi_6331_;
let _e1379 = phi_6329_;
local_15 = _e1375;
local_16 = _e1377;
if (_e1379 < 3i) {
let _e1381 = f32(_e1379);
if (_e1381 < 0.5f) {
phi_6383_ = -0.14f;
} else {
phi_6383_ = select(-0.3f, -0.215f, (_e1381 < 1.5f));
}
let _e1386 = phi_6383_;
let _e1389 = (_e718 * (0.006f + (0.006f * _e1381)));
let _e1393 = (_e1389 - (floor((_e1389 / 256f)) * 256f));
let _e1394 = (*p_9)[0u];
let _e1399 = (*p_9)[1u];
param_223 = vec2<f32>(((_e1394 * (2.2f + (1.2f * _e1381))) + _e1393), ((_e1399 * 5f) + (_e1381 * 7f)));
let _e1404 = fbm_f((&param_223));
let _e1408 = (*p_9)[0u];
let _e1412 = (*p_9)[1u];
param_224 = vec2<f32>(((_e1408 * 17f) + (_e1393 * 3f)), ((_e1412 * 24f) + _e1381));
let _e1416 = noise_f((&param_224));
let _e1419 = (*p_9)[1u];
let _e1420 = (((_e1386 + (0.11f * (_e1404 - 0.5f))) + (0.025f * _e1416)) - _e1419);
let _e1421 = (_e745 * _e745);
let _e1433 = max(_e1420, 0f);
let _e1447 = given.uKind[3i];
let _e1462 = (-(_e787) * smoothstep(-0.006f, 0.05f, _e1420));
local_14 = mix(_e1377, mix(mix((((mix(vec3<f32>(0.05f, 0.065f, 0.1f), ((_e1421 * 0.45f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3<f32>(0.55f, 0.55f, 0.55f)) * (1f - (0.2f * _e1381))) * (0.45f + (1.1f * _e1404))) + (((mix(vec3<f32>(0.3f, 0.3f, 0.3f), _e695, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.2f) * exp((_e1433 * -26f))) * (0.5f + (0.9f * _e706)))), ((_e1421 * (0.4f + (0.5f * _e1404))) + ((_e1447 * 0.25f) * exp((_e1433 * -22f)))), vec3(_e559)), (vec3<f32>(1.9f, 1.82f, 1.65f) * (0.5f + (0.6f * _e1404))), vec3(_e557)), vec3(_e1462));
phi_6404_ = _e1375;
if (_e1379 > 0i) {
phi_6404_ = max(_e1375, _e1462);
}
let _e1468 = phi_6404_;
local_13 = _e1468;
continue;
} else {
break;
}
continuing {
let _e1626 = local_13;
phi_6357_ = _e1626;
let _e1629 = local_14;
phi_6331_ = _e1629;
phi_6329_ = (_e1379 + 1i);
}
}
let _e1635 = local_15;
phi_6356_ = _e1635;
let _e1638 = local_16;
phi_6330_ = _e1638;
}
let _e1471 = phi_6356_;
let _e1473 = phi_6330_;
let _e1476 = given.uOwn[5i];
let _e1477 = (_e1476 > 0f);
phi_6352_ = _e1473;
if _e1477 {
let _e1479 = (*p_9)[0u];
let _e1481 = (*p_9)[1u];
param_225 = vec2<f32>((_e1479 + 0.11f), ((_e1481 - _e1132) + 0.015f));
param_226 = 34f;
param_227 = (0.13f * _e1476);
param_228 = 4f;
let _e1486 = swFirs_f((&param_225), (&param_226), (&param_227), (&param_228));
let _e1491 = swPx;
let _e1493 = swPx;
let _e1495 = step(0.02f, _e1476);
let _e1499 = (*p_9)[0u];
let _e1500 = (*p_9)[1u];
let _e1501 = (*p_9)[0u];
param_229 = ((_e1501 * 0.9f) + 0.1f);
let _e1504 = swLine_f((&param_229));
let _e1509 = (*p_9)[0u];
param_230 = vec2<f32>(_e1499, ((_e1500 - _e1504) + 0.03f));
param_231 = 15f;
param_232 = ((0.36f * _e1476) * (0.35f + (0.65f * smoothstep(0.02f, 0.5f, abs((_e1509 - 0.16f))))));
param_233 = 9f;
let _e1516 = swFirs_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e1517 = swPx;
let _e1519 = swPx;
phi_6352_ = mix(mix(_e1473, mix(mix(mix(_e1473, _e1346, vec3<f32>(0.75f, 0.75f, 0.75f)), (_e1198 + (_e1200 * 0.3f)), vec3<f32>(0.6f, 0.6f, 0.6f)), _e1346, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((smoothstep(-(_e1491), _e1493, _e1486) * _e1495))), _e1346, vec3((smoothstep(-(_e1517), _e1519, _e1516) * _e1495)));
}
let _e1525 = phi_6352_;
let _e1526 = (*p_9);
let _e1527 = base;
param_234 = (_e1526 - _e1527);
let _e1529 = swTree_f((&param_234));
tree = _e1529;
if (_e1476 < 0f) {
let _e1531 = (*p_9);
let _e1532 = base;
param_235 = (_e1531 - _e1532);
let _e1535 = tree;
param_236 = _e1535;
param_237 = -(_e1476);
let _e1536 = swBare_f((&param_235), (&param_236), (&param_237));
tree = _e1536;
}
if _e1477 {
let _e1538 = tree;
tree = (_e1538 - vec2((0.12f * _e1476)));
}
let _e1546 = tree[1u];
let _e1551 = swPx;
let _e1553 = swPx;
let _e1555 = tree[0u];
let _e1560 = mix(_e1525, (_e1346 + (((_e1347 * exp((_e1329 * -8f))) * 0.14f) * (0.4f + smoothstep(0f, 0.012f, _e1546)))), vec3((smoothstep(-(_e1551), _e1553, _e1555) * (1f - _e1471))));
phi_6382_ = _e1560;
if (_e636 > 0.5f) {
phi_6382_ = ((_e1560 * mix(vec3<f32>(0.62f, 0.68f, 0.76f), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(_e557))) + vec3<f32>(0.002f, 0.004f, 0.007f));
}
let _e1567 = phi_6382_;
phi_6380_ = _e1333;
if (_e1476 != 0f) {
phi_6380_ = (_e1333 * (1f - (0.8f * abs(_e1476))));
}
let _e1574 = phi_6380_;
return (_e1567 + ((vec3<f32>(1f, 0.5f, 0.16f) * _e1574) * (((2f * exp(((-(_e1329) * _e1329) * 60000f))) + (0.35f * exp((_e1329 * -60f)))) + (0.05f * exp((_e1329 * -14f))))));
}
fn swUp_f(q_5: ptr<function, vec2<f32>>, z: ptr<function, f32>) -> vec2<f32> {
let _e477 = (*q_5)[0u];
let _e479 = (*q_5)[1u];
let _e480 = swS;
let _e482 = (*z);
let _e483 = swC;
let _e488 = (*q_5)[1u];
let _e489 = swC;
let _e492 = (*z);
let _e493 = swS;
return ((vec2<f32>(_e477, ((_e479 * _e480) + (_e482 * _e483))) * 2.5f) / vec2(max(((2.5f + (_e488 * _e489)) - (_e492 * _e493)), 0.05f)));
}
fn swDown_f(s: ptr<function, vec2<f32>>, z_1: ptr<function, f32>) -> vec2<f32> {
let _e477 = (*s)[1u];
let _e478 = (*z_1);
let _e479 = swS;
let _e483 = (*z_1);
let _e485 = swC;
let _e488 = swS;
let _e490 = (*s)[1u];
let _e491 = swC;
let _e495 = (((_e477 * (2.5f - (_e478 * _e479))) - ((2.5f * _e483) * _e485)) / max(((2.5f * _e488) - (_e490 * _e491)), 0.1f));
let _e497 = (*s)[0u];
let _e498 = swC;
let _e501 = (*z_1);
let _e502 = swS;
return vec2<f32>(((_e497 * max(((2.5f + (_e495 * _e498)) - (_e501 * _e502)), 0.05f)) * 0.4f), _e495);
}
fn swGrains_f(s_1: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, turn_1: ptr<function, mat2x2<f32>>, cell_1: ptr<function, f32>, seed_2: ptr<function, f32>, dens: ptr<function, f32>, size: ptr<function, f32>, cool: ptr<function, vec3<f32>>, warm: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_238: vec2<f32>;
var param_239: f32;
var f_2: vec2<f32>;
var h_5: vec2<f32>;
var param_240: vec2<f32>;
var h2_2: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var c_8: vec2<f32>;
var t_1: vec2<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var phi_6163_: f32;
var phi_6164_: f32;
var phi_6165_: f32;
let _e498 = swMany;
if (_e498 != 1f) {
let _e500 = swMany;
let _e501 = (*cell_1);
(*cell_1) = (_e501 * _e500);
let _e503 = swMany;
if (_e503 > 1f) {
let _e505 = swMany;
let _e506 = swMany;
phi_6163_ = (_e505 * _e506);
} else {
let _e508 = swMany;
phi_6163_ = sqrt(_e508);
}
let _e511 = phi_6163_;
let _e512 = (*size);
(*size) = (_e512 * _e511);
}
let _e514 = swHard;
let _e517 = (*cell_1);
(*cell_1) = (_e517 * (1f + (0.9f * _e514)));
let _e519 = (*turn_1);
let _e520 = (*s_1);
param_238 = _e520;
let _e521 = (*z_2);
param_239 = _e521;
let _e522 = swDown_f((&param_238), (&param_239));
let _e524 = (*cell_1);
let _e526 = ((_e519 * _e522) / vec2(_e524));
let _e527 = floor(_e526);
f_2 = (_e526 - _e527);
let _e529 = (*seed_2);
param_240 = (_e527 + vec2(_e529));
let _e532 = hash22_f((&param_240));
h_5 = _e532;
let _e533 = (*seed_2);
param_241 = ((_e527 + vec2(_e533)) + vec2<f32>(41.7f, 41.7f));
let _e537 = hash22_f((&param_241));
h2_2 = _e537;
let _e538 = (*s_1);
let _e542 = ((_e527 + vec2<f32>(0.5f, 0.5f)) + ((_e532 - vec2<f32>(0.5f, 0.5f)) * 0.6f));
let _e543 = (*cell_1);
let _e545 = (*turn_1);
param_242 = ((_e542 * _e543) * _e545);
let _e547 = (*z_2);
param_243 = _e547;
let _e548 = swUp_f((&param_242), (&param_243));
let _e549 = (_e538 - _e548);
let _e551 = h2_2[0u];
let _e552 = h2_2[0u];
let _e553 = (_e551 * _e552);
let _e554 = h2_2[0u];
let _e556 = (_e553 * (_e553 * _e554));
let _e557 = (*size);
let _e559 = (_e557 * (0.55f + _e556));
let _e560 = swPx;
let _e562 = max(_e559, (0.72f * _e560));
let _e563 = (*dens);
let _e566 = h2_2[1u];
let _e570 = f_2[0u];
let _e574 = f_2[1u];
let _e580 = swMany;
phi_6164_ = _e562;
if (_e580 > 1f) {
let _e582 = (*cell_1);
phi_6164_ = min(_e562, (0.075f * _e582));
}
let _e586 = phi_6164_;
let _e592 = exp((-(dot(_e549, _e549)) / ((2f * _e586) * _e586)));
let _e593 = swHard;
phi_6165_ = _e592;
if (_e593 > 0f) {
let _e595 = (*cell_1);
let _e596 = (_e542 * _e595);
c_8 = _e596;
let _e598 = c_8[1u];
let _e601 = c_8[0u];
let _e609 = (*turn_1);
param_244 = ((_e596 + ((vec2<f32>(-(_e598), _e601) * 0.01f) / vec2((length(_e596) + 0.01f)))) * _e609);
let _e611 = (*z_2);
param_245 = _e611;
let _e612 = swUp_f((&param_244), (&param_245));
let _e613 = (*turn_1);
param_246 = (_e596 * _e613);
let _e615 = (*z_2);
param_247 = _e615;
let _e616 = swUp_f((&param_246), (&param_247));
let _e617 = (_e612 - _e616);
let _e621 = (_e617 / vec2((length(_e617) + 0.000001f)));
t_1 = _e621;
let _e624 = (*cell_1);
let _e626 = (abs(dot(_e549, _e621)) / (0.36f * _e624));
let _e628 = t_1[1u];
let _e631 = t_1[0u];
let _e635 = (*cell_1);
let _e637 = (abs(dot(_e549, vec2<f32>(-(_e628), _e631))) / (0.15f * _e635));
let _e646 = h2_2[0u];
let _e655 = h_5[1u];
let _e662 = swHard;
phi_6165_ = mix(_e592, (((((1f - smoothstep(0.75f, 1f, (_e637 + ((0.35f * _e626) * _e626)))) * (1f - smoothstep(0.85f, 1f, _e626))) * (0.5f + (0.7f * _e646))) / (0.4f + (2.5f * _e556))) * (0.75f + (0.25f * cos(((_e637 * 9f) + (_e655 * 6f)))))), _e662);
}
let _e665 = phi_6165_;
let _e666 = (*warm);
let _e667 = (*cool);
let _e669 = h_5[0u];
return (((((mix(_e666, _e667, vec3(smoothstep(0.25f, 0.8f, _e669))) * _e665) * smoothstep(0f, 0.3f, ((_e563 * 1.3f) - _e566))) * smoothstep(0f, 0.12f, (0.5f - max(abs((_e570 - 0.5f)), abs((_e574 - 0.5f)))))) * (0.26f + (2.5f * _e556))) * clamp((0.25f + ((0.85f * _e559) / _e586)), 0f, 1f));
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e475 = (*x_3);
let _e477 = (clamp(_e475, 0f, 1f) * 15f);
let _e479 = i32(floor(_e477));
let _e482 = given.uBands[_e479];
let _e487 = given.uBands[min((_e479 + 1i), 15i)];
return mix(_e482, _e487, fract(_e477));
}
fn swSpiral_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_248: f32;
var param_249: f32;
var lay: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var q_6: vec2<f32>;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var w: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var pc_1: vec4<f32>;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: mat2x2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: vec3<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: mat2x2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: vec2<f32>;
var param_293: f32;
var param_294: mat2x2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: vec3<f32>;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: mat2x2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: vec3<f32>;
var param_309: vec3<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: mat2x2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: vec3<f32>;
var param_318: vec3<f32>;
var param_319: vec2<f32>;
var param_320: f32;
var param_321: mat2x2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: vec3<f32>;
var param_327: vec3<f32>;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var h_6: vec2<f32>;
var param_331: vec2<f32>;
var h2_3: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: vec3<f32>;
var param_362: f32;
var phi_6167_: vec2<f32>;
var phi_6169_: f32;
var phi_6168_: f32;
var phi_6174_: f32;
var phi_6171_: f32;
var phi_6172_: f32;
var phi_6194_: f32;
var phi_6175_: f32;
var phi_6176_: f32;
var phi_6184_: f32;
var phi_6185_: f32;
var phi_6187_: vec3<f32>;
var phi_6195_: vec3<f32>;
var phi_6202_: vec3<f32>;
var phi_6207_: vec3<f32>;
var phi_6204_: i32;
var phi_6206_: vec3<f32>;
var phi_6205_: i32;
var phi_6218_: vec3<f32>;
var local_17: vec3<f32>;
var phi_6208_: vec3<f32>;
var phi_6210_: vec3<f32>;
var phi_6211_: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e598 = given.uOwn[0i];
let _e599 = max(_e598, 0f);
let _e601 = max(-(_e598), 0f);
let _e604 = given.uOwn[1i];
let _e605 = max(_e604, 0f);
let _e607 = max(-(_e604), 0f);
let _e610 = given.uOwn[4i];
let _e612 = max(-(_e610), 0f);
let _e614 = mix(mix(0.45f, 0.985f, _e599), 0.11f, _e601);
let _e615 = (_e598 != 0f);
if _e615 {
swS = _e614;
swC = sqrt((1f - (_e614 * _e614)));
}
let _e621 = given.uOwn[7i];
let _e622 = max(_e621, 0f);
let _e623 = (1f - _e622);
let _e626 = (1f - max(-(_e621), 0f));
let _e629 = given.uRes[0u];
let _e632 = given.uRes[1u];
param_248 = 0.42f;
let _e636 = rot_f((&param_248));
let _e637 = (*p_10);
let _e645 = given.uSpace;
let _e648 = ((_e636 * (_e637 - (vec2<f32>((0.19f * min(((_e629 / _e632) * 0.56179774f), 1f)), 0.07f) * (1f - _e599)))) * (0.95f + (0.1f * _e645)));
phi_6167_ = _e648;
if _e615 {
phi_6167_ = (_e648 * ((1f + (0.55f * _e599)) + (0.25f * _e601)));
}
let _e655 = phi_6167_;
let _e657 = given.uTime;
let _e658 = (_e657 * 0.011f);
let _e664 = given.uTravel;
let _e665 = (_e664 * 0.006f);
let _e670 = ((_e658 - (floor((_e658 / 6.2831855f)) * 6.2831855f)) + (_e665 - (floor((_e665 / 6.2831855f)) * 6.2831855f)));
param_249 = _e670;
let _e671 = rot_f((&param_249));
param_250 = _e655;
param_251 = 0f;
let _e672 = swDown_f((&param_250), (&param_251));
lay = _e672;
q_6 = (_e671 * _e672);
let _e676 = given.uOwn[6i];
if (_e676 > 0f) {
let _e679 = q_6;
param_252 = _e679;
param_253 = 4.2f;
let _e680 = swEddy_f((&param_252), (&param_253));
let _e682 = q_6;
let _e686 = (_e682 + ((_e680 * (_e676 * 0.3f)) * smoothstep(0.02f, 0.3f, length(_e682))));
q_6 = _e686;
param_254 = _e686;
param_255 = 11f;
let _e688 = swEddy_f((&param_254), (&param_255));
let _e690 = q_6;
q_6 = (_e690 + (_e688 * (_e676 * 0.09f)));
}
let _e692 = q_6;
let _e693 = length(_e692);
let _e694 = (_e693 + 0.0001f);
let _e696 = log((_e693 + 0.0301f));
param_256 = (-(((2.7f - (1.1f * _e605)) + (5f * _e607))) * _e696);
let _e703 = rot_f((&param_256));
let _e704 = q_6;
let _e705 = (_e703 * _e704);
param_257 = ((_e705 * 4f) + vec2<f32>(3f, 3f));
let _e708 = noise_f((&param_257));
param_258 = ((_e705 * 11f) + vec2<f32>(9f, 9f));
let _e711 = noise_f((&param_258));
param_259 = ((_e705 * 27f) + vec2<f32>(1f, 1f));
let _e714 = noise_f((&param_259));
let _e715 = q_6;
param_260 = (_e715 * 42f);
let _e717 = noise_f((&param_260));
param_261 = ((_e705 * 66f) + vec2<f32>(7f, 7f));
let _e720 = noise_f((&param_261));
let _e721 = (_e708 - 0.5f);
param_262 = (_e721 + ((_e711 - 0.5f) * 0.5f));
let _e725 = rot_f((&param_262));
let _e726 = vec2(_e694);
w = (_e725 * (_e705 / _e726));
let _e730 = w[0u];
let _e731 = w[0u];
let _e734 = w[1u];
let _e735 = w[1u];
let _e737 = ((_e730 * _e731) - (_e734 * _e735));
let _e738 = w[0u];
let _e740 = w[1u];
let _e741 = ((2f * _e738) * _e740);
phi_6169_ = _e741;
phi_6168_ = _e737;
if (_e605 > 0f) {
phi_6169_ = mix(_e741, ((2f * _e737) * _e741), _e605);
phi_6168_ = mix(_e737, ((_e737 * _e737) - (_e741 * _e741)), _e605);
}
let _e751 = phi_6169_;
let _e753 = phi_6168_;
phi_6174_ = _e751;
phi_6171_ = _e753;
if (_e607 > 0f) {
let _e758 = (((_e696 * 8.5f) + 1.2f) + (_e721 * 0.5f));
phi_6174_ = mix(_e751, sin(_e758), _e607);
phi_6171_ = mix(_e753, cos(_e758), _e607);
}
let _e764 = phi_6174_;
let _e766 = phi_6171_;
let _e767 = w[0u];
let _e769 = (0.85f + (0.15f * _e767));
let _e772 = given.uOwn[5i];
let _e773 = (_e772 < 0f);
phi_6172_ = _e769;
if _e773 {
let _e774 = w[0u];
phi_6172_ = mix(_e769, (1.15f * smoothstep(-0.35f, 0.7f, _e774)), -(_e772));
}
let _e780 = phi_6172_;
let _e781 = (_e711 * 0.4f);
let _e788 = smoothstep(0.2f, 0.8f, (((_e781 + (_e714 * 0.36f)) + (_e720 * 0.12f)) + (_e717 * 0.12f)));
let _e793 = (exp(((_e766 - 1f) * 1.7f)) * _e780);
let _e796 = ((_e766 * 0.96f) + (_e764 * 0.28f));
let _e801 = (exp(((_e796 - 1f) * 4f)) * _e780);
let _e804 = ((_e766 * 0.64f) - (_e764 * 0.77f));
let _e808 = exp(((_e804 - 1f) * 3.6f));
param_263 = 1.35f;
param_264 = 0.5f;
param_265 = _e694;
let _e809 = swFall_f((&param_263), (&param_264), (&param_265));
let _e810 = smoothstep(0.06f, 0.24f, _e694);
let _e811 = (_e612 > 0f);
phi_6194_ = 1f;
if _e811 {
phi_6194_ = mix(1f, smoothstep(0.2f, 0.34f, _e694), _e612);
}
let _e815 = phi_6194_;
let _e817 = q_6[1u];
let _e819 = q_6[0u];
let _e824 = fract(((atan2(_e817, (_e819 + 0.00001f)) * 0.15915494f) + 0.5f));
param_266 = vec2<f32>(_e824, (1f - clamp(((_e693 + -0.0999f) * 1.0526316f), 0f, 1f)));
let _e830 = piece_f((&param_266));
param_267 = 1f;
param_268 = 0.96f;
param_269 = _e824;
let _e833 = swFall_f((&param_267), (&param_268), (&param_269));
let _e836 = (((_e830 * smoothstep(0f, 0.04f, _e824)) * _e833) * smoothstep(0.06f, 0.16f, _e694));
pc_1 = _e836;
let _e839 = pc_1[3u];
let _e842 = (_e836.xyz / vec3(max(_e839, 0.03f)));
let _e843 = pc_1[3u];
let _e845 = given.uEnergy;
let _e848 = (_e843 * (0.4f + (1.1f * _e845)));
param_270 = clamp((_e694 * 0.85f), 0f, 1f);
let _e851 = band_f((&param_270));
let _e854 = given.uCue;
let _e857 = ((_e670 + 2.2f) + (4.2f * (1f - _e854)));
let _e858 = q_6;
let _e863 = dot((_e858 / _e726), vec2<f32>(cos(_e857), sin(_e857)));
let _e870 = ((exp(((_e863 - 1f) * 5f)) * _e854) * smoothstep(0.08f, 0.3f, _e694));
let _e877 = smoothstep(0.35f, 0.72f, (((_e781 + (_e714 * 0.35f)) + (_e720 * 0.25f)) + (0.06f * _e808)));
param_271 = 1.25f;
param_272 = 0.25f;
param_273 = _e694;
let _e888 = swFall_f((&param_271), (&param_272), (&param_273));
let _e890 = ((((((_e808 * (0.5f + (2.4f * _e877))) * (0.4f + _e708)) + ((0.6f * _e877) * _e877)) * smoothstep(0.03f, 0.14f, _e694)) * _e888) * 2.3f);
phi_6175_ = _e890;
if (_e772 > 0f) {
phi_6175_ = (_e890 + ((((_e772 * 5f) * smoothstep(0.42f, 0.75f, ((((_e708 * 0.35f) + _e781) + (_e714 * 0.25f)) + (0.16f * _e808)))) * smoothstep(0.02f, 0.12f, _e694)) * _e809));
}
let _e906 = phi_6175_;
phi_6176_ = _e906;
if _e773 {
phi_6176_ = (_e906 * (1f + (0.7f * _e772)));
}
let _e911 = phi_6176_;
let _e913 = exp((vec3<f32>(-0.6f, -0.95f, -1.4f) * _e911));
let _e916 = given.uKind[0i];
let _e917 = mix(vec3<f32>(1f, 0.64f, 0.33f), _e916, vec3<f32>(0.2f, 0.2f, 0.2f));
let _e920 = given.uKind[1i];
let _e921 = mix(vec3<f32>(0.36f, 0.6f, 1f), _e920, vec3<f32>(0.22f, 0.22f, 0.22f));
let _e923 = given.uLevel;
let _e932 = length((_e655 * vec2<f32>(1f, ((1.5f - (0.5f * _e599)) + (0.2f * _e601)))));
phi_6184_ = _e932;
if (_e610 > 0f) {
phi_6184_ = (_e932 * (1f - (0.58f * _e610)));
}
let _e938 = phi_6184_;
let _e953 = given.uDrone;
let _e957 = given.uMic;
let _e960 = ((((0.8f / (1f + ((_e938 * _e938) * 420f))) + (0.42f * exp((_e938 * -7.5f)))) + (2f * exp((_e938 * -60f)))) * ((0.75f + (0.5f * _e953)) + (0.2f * _e957)));
phi_6185_ = _e960;
if _e811 {
phi_6185_ = (_e960 * (1f - _e612));
}
let _e964 = phi_6185_;
let _e974 = lay[1u];
let _e980 = (-0.0001f - _e693);
let _e1002 = given.uPad;
let _e1024 = (((((((_e917 * vec3<f32>(0.85f, 0.72f, 0.68f)) * exp((_e980 * 3.6f))) * _e809) * 0.34f) * (0.7f + (0.4f * _e953))) + ((((((_e921 * ((_e793 * (0.1f + _e788)) + ((_e801 * _e788) * 1.1f))) * exp((_e980 * 1.1f))) * _e809) * _e810) * 0.55f) * ((1f + (0.6f * _e1002)) + (0.7f * _e851)))) + ((((((_e842 * _e842) * _e848) * (0.04f + ((_e793 + _e801) * (0.2f + _e788)))) * _e809) * 0.7f) + ((((_e921 * _e870) * _e793) * (0.3f + _e788)) * 0.8f)));
phi_6187_ = _e1024;
if (_e621 < 0f) {
phi_6187_ = (_e1024 * (1f - (_e621 * (0.5f + ((2.6f * _e877) * _e877)))));
}
let _e1033 = phi_6187_;
phi_6195_ = _e1033;
if _e811 {
let _e1034 = (_e693 + -0.29990003f);
phi_6195_ = (_e1033 + ((((_e917 * _e612) * exp(((_e1034 * -14.285714f) * (_e1034 * 14.285714f)))) * (0.25f + (0.6f * _e788))) * (0.5f + (0.8f * _e953))));
}
let _e1049 = phi_6195_;
let _e1050 = (_e623 * _e815);
let _e1056 = pc_1[3u];
let _e1070 = exp((_e980 * 0.5f));
let _e1073 = (((clamp(((((_e793 * 0.8f) + (_e801 * 0.6f)) * (0.25f + _e788)) + (0.16f * _e848)), 0f, 1f) * _e1070) * _e809) * _e810);
let _e1076 = (exp((_e980 * 2.4f)) * _e809);
let _e1077 = mix(vec3<f32>(1f, 1f, 1f), _e913, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e1079 = given.uTone;
let _e1080 = mix(1.2f, 0.85f, _e1079);
let _e1081 = (_e1073 * 1.1f);
param_274 = _e655;
param_275 = 0f;
param_276 = _e671;
param_277 = 0.0085f;
param_278 = 3f;
param_279 = ((_e1081 + (0.5f * _e1076)) + (0.03f * _e809));
param_280 = (0.0006f * _e1080);
param_281 = vec3<f32>(0.72f, 0.86f, 1f);
param_282 = vec3<f32>(1f, 0.82f, 0.6f);
let _e1087 = swGrains_f((&param_274), (&param_275), (&param_276), (&param_277), (&param_278), (&param_279), (&param_280), (&param_281), (&param_282));
let _e1091 = given.uTexture;
let _e1097 = (0.0008f * _e1080);
param_283 = _e655;
param_284 = -0.01f;
param_285 = _e671;
param_286 = 0.012f;
param_287 = 17f;
param_288 = (_e1081 + (0.2f * _e1076));
param_289 = _e1097;
param_290 = vec3<f32>(0.72f, 0.86f, 1f);
param_291 = vec3<f32>(1f, 0.82f, 0.6f);
let _e1098 = swGrains_f((&param_283), (&param_284), (&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290), (&param_291));
param_292 = _e655;
param_293 = 0.01f;
param_294 = _e671;
param_295 = 0.021f;
param_296 = 29f;
param_297 = (_e1073 * 0.9f);
param_298 = (0.001f * _e1080);
param_299 = vec3<f32>(0.72f, 0.86f, 1f);
param_300 = _e921;
let _e1104 = swGrains_f((&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298), (&param_299), (&param_300));
param_301 = _e655;
param_302 = 0.005f;
param_303 = _e671;
param_304 = 0.043f;
param_305 = 37f;
param_306 = ((clamp(((_e801 * (0.4f + _e788)) + (_e848 * 0.12f)), 0f, 1f) * _e809) * 0.8f);
param_307 = (0.0014f * _e1080);
param_308 = vec3<f32>(0.72f, 0.86f, 1f);
param_309 = vec3<f32>(1f, 1f, 1f);
let _e1116 = swGrains_f((&param_301), (&param_302), (&param_303), (&param_304), (&param_305), (&param_306), (&param_307), (&param_308), (&param_309));
let _e1118 = given.uKeys;
let _e1134 = (_e1076 * 0.9f);
param_310 = _e655;
param_311 = 0.03f;
param_312 = _e671;
param_313 = 0.016f;
param_314 = 53f;
param_315 = _e1134;
param_316 = (0.0007f * _e1080);
param_317 = vec3<f32>(1f, 0.82f, 0.6f);
param_318 = _e917;
let _e1136 = swGrains_f((&param_310), (&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318));
param_319 = _e655;
param_320 = -0.035f;
param_321 = _e671;
param_322 = 0.019f;
param_323 = 61f;
param_324 = _e1134;
param_325 = _e1097;
param_326 = vec3<f32>(1f, 0.82f, 0.6f);
param_327 = _e917;
let _e1139 = swGrains_f((&param_319), (&param_320), (&param_321), (&param_322), (&param_323), (&param_324), (&param_325), (&param_326), (&param_327));
let _e1142 = (((((((((_e1087 * 0.7f) * _e913) * (0.8f + (0.6f * _e1091))) + ((_e1098 * 0.9f) * _e913)) + ((_e1104 * 1.1f) * _e1077)) + ((_e1116 * (2f + (1.5f * _e1118))) * _e1077)) * (mix(vec3<f32>(1f, 1f, 1f), (_e842 * 1.7f), vec3(clamp((_e1056 * 1.2f), 0f, 1f))) * ((((0.95f + (0.4f * _e923)) + (0.8f * _e851)) + (1.5f * _e848)) + (3f * _e870)))) + (_e1136 * 0.36f)) + ((_e1139 * 0.4f) * _e913));
phi_6202_ = _e1142;
if ((_e621 != 0f) || _e811) {
phi_6202_ = (_e1142 * ((_e626 * (1f + (0.7f * _e622))) * _e815));
}
let _e1151 = phi_6202_;
param_328 = 1.4f;
param_329 = 0.8f;
let _e1152 = lay[1u];
param_330 = _e1152;
let _e1153 = swFall_f((&param_328), (&param_329), (&param_330));
phi_6207_ = (((((_e917 * mix(vec3<f32>(1f, 0.85f, 0.72f), vec3<f32>(1f, 1f, 1f), vec3(exp((_e938 * -14f))))) * (_e964 * mix(0.25f, 1f, _e623))) * mix(_e913, vec3<f32>(1f, 1f, 1f), vec3(smoothstep(-0.12f, 0.18f, _e974)))) + (((_e1049 * _e1050) * _e913) * (0.75f + (0.45f * _e923)))) + (_e1151 * _e1153));
phi_6204_ = 0i;
loop {
let _e1157 = phi_6207_;
let _e1159 = phi_6204_;
local_19 = _e1157;
if (_e1159 < 2i) {
let _e1163 = q_6;
let _e1169 = ((_e1163 / vec2(select(0.037f, 0.07f, (_e1159 == 0i)))) + vec2((f32(_e1159) * 5.3f)));
let _e1170 = floor(_e1169);
param_331 = (_e1170 + vec2<f32>(71f, 71f));
let _e1172 = hash22_f((&param_331));
h_6 = _e1172;
param_332 = (_e1170 + vec2<f32>(83f, 83f));
let _e1174 = hash22_f((&param_332));
h2_3 = _e1174;
let _e1182 = h2_3[0u];
let _e1192 = max((((length((((_e1169 - _e1170) - vec2<f32>(0.5f, 0.5f)) - ((_e1172 - vec2<f32>(0.5f, 0.5f)) * 0.4f))) / (0.07f + (0.11f * _e1182))) + ((_e717 - 0.5f) * 1.1f)) + ((_e720 - 0.5f) * 0.9f)), 0f);
let _e1194 = given.uHigh;
let _e1197 = h2_3[1u];
let _e1200 = (_e657 * (0.7f + (0.9f * _e1197)));
let _e1206 = h_6[0u];
let _e1213 = (-(_e1192) * _e1192);
let _e1217 = h2_3[1u];
let _e1226 = given.uKind[3i];
let _e1237 = given.uPhrase;
local_18 = (_e1157 + (((((((mix(vec3<f32>(1f, 0.2f, 0.3f), _e1226, vec3<f32>(0.25f, 0.25f, 0.25f)) * 1.5f) + (vec3<f32>(0.8f, 0.6f, 0.7f) * exp((_e1213 * 5f)))) * ((((exp((_e1213 * 0.9f)) * smoothstep(0f, 0.3f, ((_e801 * 1.15f) - _e1217))) * _e809) * _e810) * _e1070)) * max((1f + ((1.7f * _e1194) * sin(((_e1200 - (floor((_e1200 / 6.2831855f)) * 6.2831855f)) + (_e1206 * 40f))))), 0.1f)) * (((0.5f + (0.6f * _e1237)) + (0.9f * _e848)) + _e870)) * _e1077) * _e1050));
continue;
} else {
break;
}
continuing {
let _e1419 = local_18;
phi_6207_ = _e1419;
phi_6204_ = (_e1159 + 1i);
}
}
let _e1423 = local_19;
phi_6206_ = _e1423;
phi_6205_ = 0i;
loop {
let _e1249 = phi_6206_;
let _e1251 = phi_6205_;
local_17 = _e1249;
local_20 = _e1249;
if (_e1251 < 2i) {
param_333 = f32(_e1251);
let _e1254 = swTurn_f((&param_333), (&param_334));
let _e1255 = param_334;
let _e1257 = given.uHits;
let _e1258 = (_e1254 * _e1257);
if (_e1258 < 0.003f) {
phi_6218_ = _e1249;
continue;
}
param_335 = (_e1255 + 3f);
let _e1261 = hash11_f((&param_335));
param_336 = (_e1255 + 8f);
let _e1265 = hash11_f((&param_336));
let _e1266 = (6.2831855f * _e1265);
param_337 = (vec2<f32>(cos(_e1266), sin(_e1266)) * (0.2f + (0.36f * _e1261)));
param_338 = 0.02f;
let _e1271 = swUp_f((&param_337), (&param_338));
let _e1273 = length((_e655 - _e1271));
let _e1276 = given.uKind[4i];
let _e1280 = given.uOwn[3i];
let _e1287 = swPx;
let _e1288 = swPx;
phi_6218_ = (_e1249 + (((vec3<f32>(9f, 9f, 9f) * exp(((-(_e1273) * _e1273) / (2f * max(0.00002f, ((_e1287 * _e1288) * 1.4f)))))) + (mix(vec3<f32>(1f, 0.95f, 0.9f), _e1276, vec3<f32>(0.4f, 0.4f, 0.4f)) * ((1.1f * exp((_e1273 * -42f))) + (0.3f * exp((_e1273 * -11f)))))) * (_e1258 * (1f + (2.5f * max(_e1280, 0f))))));
continue;
} else {
break;
}
continuing {
let _e1308 = phi_6218_;
phi_6206_ = _e1308;
phi_6205_ = (_e1251 + 1i);
}
}
let _e1312 = given.uOwn[3i];
let _e1429 = local_20;
phi_6208_ = _e1429;
if (_e1312 < 0f) {
let _e1314 = (*p_10);
param_339 = ((_e1314 * 2.1f) + vec2<f32>(7f, 7f));
let _e1317 = fbm_f((&param_339));
let _e1318 = (*p_10);
let _e1327 = local_17;
phi_6208_ = ((_e1327 * (0.75f + (0.25f * _e626))) + ((((mix((_e916 * _e916), (_e920 * _e920), vec3(smoothstep(0.3f, 0.65f, _e1317))) * -(_e1312)) * (0.16f + (0.34f * _e1317))) * (0.5f + (0.6f * clamp((1f - (0.8f * length((_e1318 - vec2<f32>(0.1f, 0.1f))))), 0f, 1f)))) * (0.9f + (0.3f * _e923))));
}
let _e1347 = phi_6208_;
let _e1348 = (*p_10);
param_340 = ((_e1348 * 2.3f) + vec2<f32>(4f, 4f));
let _e1351 = noise_f((&param_340));
let _e1355 = (_e1347 + (vec3<f32>(0.0022f, 0.003f, 0.0065f) * (0.4f + (1.2f * _e1351))));
let _e1358 = given.uOwn[2i];
if (_e1358 < 0f) {
let _e1362 = (*p_10);
(*p_10) = (_e1362 * (1f + (0.35f * _e1358)));
}
if (_e621 >= 0f) {
param_341 = 0.3f;
let _e1365 = rot_f((&param_341));
let _e1366 = (*p_10);
param_342 = ((_e1365 * _e1366) + vec2<f32>(0.31f, 0.31f));
param_343 = 0.14f;
param_344 = 5f;
param_345 = 0.2f;
let _e1369 = swNear_f((&param_342), (&param_343), (&param_344), (&param_345));
param_346 = 1.1f;
let _e1370 = rot_f((&param_346));
let _e1371 = (*p_10);
param_347 = ((_e1370 * _e1371) - vec2<f32>(0.17f, 0.17f));
param_348 = 0.045f;
param_349 = 11f;
param_350 = 0.55f;
let _e1374 = swNear_f((&param_347), (&param_348), (&param_349), (&param_350));
phi_6210_ = (_e1355 + (_e1369 + (_e1374 * 0.6f)));
} else {
param_351 = 0.3f;
let _e1378 = rot_f((&param_351));
let _e1379 = (*p_10);
param_352 = ((_e1378 * _e1379) + vec2<f32>(0.31f, 0.31f));
param_353 = 0.14f;
param_354 = 5f;
param_355 = 0.2f;
let _e1382 = swNear_f((&param_352), (&param_353), (&param_354), (&param_355));
param_356 = 1.1f;
let _e1383 = rot_f((&param_356));
let _e1384 = (*p_10);
param_357 = ((_e1383 * _e1384) - vec2<f32>(0.17f, 0.17f));
param_358 = 0.045f;
param_359 = 11f;
param_360 = 0.55f;
let _e1387 = swNear_f((&param_357), (&param_358), (&param_359), (&param_360));
phi_6210_ = (_e1355 + ((_e1382 + (_e1387 * 0.6f)) * _e626));
}
let _e1393 = phi_6210_;
phi_6211_ = _e1393;
if (_e1312 > 0f) {
param_361 = (_e1393 * (0.85f + (0.3f * _e714)));
param_362 = 3.4f;
let _e1398 = swInk_f((&param_361), (&param_362));
phi_6211_ = mix(_e1393, _e1398, vec3(_e1312));
}
let _e1402 = phi_6211_;
return _e1402;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: vec3<f32>;
var phi_6409_: f32;
var phi_6410_: vec3<f32>;
let _e480 = given.uRes[1u];
swPx = (1f / _e480);
swS = 0.45f;
swC = 0.893f;
swMany = 1f;
let _e484 = given.uOwn[2i];
if (_e484 != 0f) {
if (_e484 > 0f) {
phi_6409_ = 1f;
} else {
let _e489 = given.uVar;
phi_6409_ = select(1f, 1.5f, (_e489 < 0.5f));
}
let _e493 = phi_6409_;
swMany = exp2((-(_e484) * _e493));
}
let _e498 = given.uOwn[6i];
swHard = max(-(_e498), 0f);
let _e502 = given.uVar;
if (_e502 < 0.5f) {
let _e504 = (*p_11);
param_363 = _e504;
let _e505 = swSpiral_f((&param_363));
phi_6410_ = _e505;
} else {
let _e506 = (*p_11);
param_364 = _e506;
let _e507 = swPole_f((&param_364));
phi_6410_ = _e507;
}
let _e509 = phi_6410_;
param_365 = _e509;
let _e510 = screenOf_f((&param_365));
return _e510;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_366: f32;
var phi_6411_: f32;
let _e478 = given.uStand[0u];
param_366 = _e478;
let _e479 = rot_f((&param_366));
let _e480 = (*p_12);
(*p_12) = (_e479 * _e480);
let _e484 = given.uBend[0u];
if (_e484 > 1.5f) {
let _e486 = (6.2831855f / _e484);
let _e487 = (*p_12);
let _e488 = length(_e487);
if (_e488 > 0.00001f) {
let _e491 = (*p_12)[1u];
let _e493 = (*p_12)[0u];
phi_6411_ = atan2(_e491, _e493);
} else {
phi_6411_ = 0f;
}
let _e496 = phi_6411_;
let _e503 = abs(((_e496 - (floor((_e496 / _e486)) * _e486)) - (3.1415927f / _e484)));
(*p_12) = (vec2<f32>(cos(_e503), sin(_e503)) * _e488);
}
let _e510 = given.uBend[1u];
let _e512 = (*p_12);
let _e513 = (*p_12);
let _e518 = (*p_12);
(*p_12) = (_e518 * max(0.2f, (1f + ((0.55f * _e510) * dot(_e512, _e513)))));
let _e522 = given.uBend[2u];
let _e525 = (*p_12)[1u];
let _e528 = given.uTime;
let _e532 = (*p_12)[1u];
let _e540 = (*p_12)[0u];
let _e545 = (*p_12)[0u];
let _e554 = (*p_12);
(*p_12) = (_e554 + (vec2<f32>((sin(((_e525 * 9f) + (_e528 * 0.53f))) + (0.6f * sin(((_e532 * 21f) - (_e528 * 0.71f))))), (sin(((_e540 * 8f) - (_e528 * 0.47f))) + (0.6f * sin(((_e545 * 19f) + (_e528 * 0.67f)))))) * (0.02f * _e522)));
let _e556 = (*p_12);
let _e559 = given.uStand[3u];
let _e563 = given.uStand;
return ((_e556 / vec2(_e559)) + _e563.yz);
}
fn main_1() {
var param_367: vec2<f32>;
var param_368: vec2<f32>;
var param_369: vec3<f32>;
var param_370: vec2<f32>;
var param_371: vec3<f32>;
var param_372: f32;
var param_373: vec3<f32>;
var param_374: vec2<f32>;
var phi_6158_: vec2<f32>;
var phi_6159_: vec3<f32>;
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
phi_6158_ = _e506;
if _e509 {
param_367 = _e506;
let _e510 = worldStand_f((&param_367));
phi_6158_ = _e510;
}
let _e512 = phi_6158_;
param_368 = _e512;
let _e513 = render_f((&param_368));
let _e514 = max(_e513, vec3<f32>(0f, 0f, 0f));
phi_6159_ = _e514;
if _e509 {
param_369 = _e514;
param_370 = _e501;
let _e515 = worldColour_f((&param_369), (&param_370));
phi_6159_ = _e515;
}
let _e517 = phi_6159_;
param_371 = _e517;
let _e519 = given.uHue;
param_372 = _e519;
let _e520 = hueShift_f((&param_371), (&param_372));
param_373 = _e520;
let _e521 = grade_f((&param_373));
let _e523 = given.uTime;
param_374 = (_e495 + vec2((fract(_e523) * 91.7f)));
let _e528 = hash21_f((&param_374));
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
