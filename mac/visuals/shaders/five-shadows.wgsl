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
var<private> fsD: array<vec2<f32>, 5>;
var<private> fsC: array<vec3<f32>, 5>;
var<private> fsPen: array<f32, 5>;
var<private> fsAll: f32;
var<private> fsTurn: vec3<f32>;
var<private> fsNear: f32;
var<private> fsJ0_: vec4<f32>;
var<private> fsJ1_: vec4<f32>;
var<private> fsJ2_: vec4<f32>;
var<private> fsJ3_: vec4<f32>;
var<private> fsJ4_: vec4<f32>;
var<private> fsJ5_: vec4<f32>;
var<private> fsJ6_: vec4<f32>;
var<private> fsJ7_: vec4<f32>;
var<private> fsA1_: vec4<f32>;
var<private> fsA2_: vec4<f32>;
var<private> fsA3_: vec4<f32>;
var<private> fsB1_: vec4<f32>;
var<private> fsB2_: vec4<f32>;
var<private> fsB3_: vec4<f32>;
var<private> fsB4_: vec4<f32>;
var<private> fsB5_: vec4<f32>;
var<private> fsE1_: vec4<f32>;
var<private> fsE2_: vec4<f32>;
var<private> fsE3_: vec4<f32>;
var<private> fsG1_: vec4<f32>;
var<private> fsG2_: vec4<f32>;
var<private> fsG3_: vec4<f32>;
var<private> fsT1_: vec4<f32>;
var<private> fsT2_: vec4<f32>;
var<private> fsT3_: vec4<f32>;
var<private> fsS1_: vec4<f32>;
var<private> fsS2_: vec4<f32>;
var<private> fsPx: f32;
var<private> fsS: f32;
var<private> fsO: vec2<f32>;
var<private> fsLeaf: f32;
var<private> fsBloom: f32;
var<private> fsG: vec2<f32>;
var<private> fsF1_: vec2<f32>;
var<private> fsF2_: vec2<f32>;
var<private> fsF3_: vec2<f32>;
var<private> fsHill: vec2<f32>;
var<private> fsDeep: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e406 = (*p);
(*p) = fract((_e406 * vec2<f32>(105.354f, 406.228f)));
let _e409 = (*p);
let _e410 = (*p);
let _e413 = (*p);
(*p) = (_e413 + vec2(dot(_e409, (_e410 + vec2<f32>(47.04f, 47.04f)))));
let _e417 = (*p)[0u];
let _e419 = (*p)[1u];
return fract((_e417 * _e419));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e406 = (*c);
let _e414 = (*c)[2u];
let _e418 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e406.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e418)) * _e414);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e408 = (*c_1);
let _e413 = (*c_1);
let _e419 = (*c_1)[2u];
let _e421 = (*c_1)[1u];
let _e424 = mix(vec4<f32>(_e408.z, _e408.y, -1f, 0.6666667f), vec4<f32>(_e413.y, _e413.z, 0f, -0.33333334f), vec4(step(_e419, _e421)));
q = _e424;
let _e427 = (*c_1)[0u];
let _e432 = (*c_1)[0u];
let _e437 = q[0u];
let _e438 = (*c_1)[0u];
r = mix(vec4<f32>(_e424.x, _e424.y, _e424.w, _e427), vec4<f32>(_e432, _e424.y, _e424.z, _e424.x), vec4(step(_e437, _e438)));
let _e443 = r[0u];
let _e445 = r[3u];
let _e447 = r[1u];
let _e449 = (_e443 - min(_e445, _e447));
let _e451 = r[2u];
let _e452 = r[3u];
let _e453 = r[1u];
let _e460 = r[0u];
let _e463 = r[0u];
return vec3<f32>(abs((_e451 + ((_e452 - _e453) / ((6f * _e449) + 0.000001f)))), (_e449 / (_e460 + 0.000001f)), _e463);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4712_: bool;
let _e410 = given.uCalm;
let _e411 = (_e410 <= 0f);
phi_4712_ = _e411;
if _e411 {
let _e413 = given.uPull;
phi_4712_ = (_e413 <= 0f);
}
let _e416 = phi_4712_;
if _e416 {
let _e417 = (*c_2);
return _e417;
}
let _e418 = (*c_2);
param = _e418;
let _e419 = gradeToHsv_f((&param));
h = _e419;
let _e421 = given.uArcMid;
let _e423 = given.uArcWide;
let _e425 = h[0u];
let _e433 = h[1u];
let _e436 = h[2u];
param_1 = vec3<f32>(fract((_e421 + (_e423 * sin((6.2831855f * (_e425 - 0.32f)))))), (_e433 * 0.9f), _e436);
let _e438 = gradeToRgb_f((&param_1));
let _e439 = (*c_2);
let _e441 = given.uPull;
(*c_2) = mix(_e439, _e438, vec3(_e441));
let _e444 = (*c_2);
let _e446 = (*c_2);
(*c_2) = mix(_e446, vec3(dot(_e444, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e410));
let _e450 = min(_e410, 0.5f);
let _e451 = (*c_2);
return ((_e451 * (1f - (0.2f * _e450))) + vec3((0.024f * _e450)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e407 = (*turn);
let _e408 = (_e407 * 6.2831855f);
let _e409 = cos(_e408);
let _e410 = (*c_3);
let _e412 = (*c_3);
let _e417 = (*c_3);
return (((_e410 * _e409) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e412) * sin(_e408))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e417)) * (1f - _e409)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e406 = (*c_4);
return dot(_e406, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4969_: f32;
var phi_4970_: vec3<f32>;
var phi_4971_: f32;
let _e410 = (*c_5);
let _e414 = given.uTouch[0u];
(*c_5) = (min(_e410, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e414)));
let _e418 = (*c_5);
let _e421 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e418, vec3((1f + (select(1.1f, 0.7f, (_e421 < 0f)) * _e421)))), vec3<f32>(0f, 0f, 0f));
let _e429 = (*c_5);
param_2 = _e429;
let _e430 = worldLight_f((&param_2));
let _e433 = given.uTouch[3u];
phi_4969_ = _e430;
if (_e433 > 0f) {
let _e435 = (*c_5);
(*c_5) = max((_e435 + vec3((_e433 * (1f - (2f * min(_e430, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e443 = (*c_5);
param_3 = _e443;
let _e444 = worldLight_f((&param_3));
phi_4969_ = _e444;
}
let _e446 = phi_4969_;
let _e448 = given.uToned;
if (_e448 > 0f) {
let _e450 = clamp(_e446, 0f, 1f);
if (_e450 < 0.5f) {
let _e454 = given.uTones[0i];
let _e457 = given.uTones[1i];
phi_4970_ = mix(_e454, _e457, vec3(smoothstep(0f, 0.5f, _e450)));
} else {
let _e463 = given.uTones[1i];
let _e466 = given.uTones[2i];
phi_4970_ = mix(_e463, _e466, vec3(smoothstep(0.5f, 1f, _e450)));
}
let _e471 = phi_4970_;
let _e472 = (*c_5);
(*c_5) = mix(_e472, _e471, vec3(_e448));
}
let _e475 = (*c_5);
param_4 = _e475;
let _e476 = worldLight_f((&param_4));
let _e478 = (*c_5);
let _e481 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e476), _e478, vec3((1f + (select(1.2f, 1f, (_e481 < 0f)) * _e481)))), vec3<f32>(0f, 0f, 0f));
let _e491 = given.uMist[3u];
if (_e491 > 0f) {
let _e494 = (*p_1)[1u];
let _e496 = clamp((0.5f + _e494), 0f, 1f);
let _e498 = given.uMistFrom;
if (_e498 < 0f) {
phi_4971_ = mix(1f, (1f - _e496), -(_e498));
} else {
phi_4971_ = mix(1f, _e496, _e498);
}
let _e505 = phi_4971_;
let _e506 = (*c_5);
let _e508 = given.uMist;
(*c_5) = mix(_e506, _e508.xyz, vec3(clamp((_e491 * mix(1f, (1.4f * _e505), abs(_e498))), 0f, 1f)));
}
let _e517 = (*c_5);
let _e519 = given.uEdge;
let _e520 = (*p_1);
return (_e517 * (1f - (_e519 * smoothstep(0.3f, 1.05f, length((_e520 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e411 = (*p_2);
let _e412 = floor(_e411);
let _e413 = (*p_2);
let _e414 = fract(_e413);
f = ((_e414 * _e414) * (vec2<f32>(3f, 3f) - (_e414 * 2f)));
param_5 = _e412;
let _e419 = hash21_f((&param_5));
param_6 = (_e412 + vec2<f32>(1f, 0f));
let _e421 = hash21_f((&param_6));
let _e423 = f[0u];
param_7 = (_e412 + vec2<f32>(0f, 1f));
let _e426 = hash21_f((&param_7));
param_8 = (_e412 + vec2<f32>(1f, 1f));
let _e428 = hash21_f((&param_8));
let _e429 = f[0u];
let _e432 = f[1u];
return mix(mix(_e419, _e421, _e423), mix(_e426, _e428, _e429), _e432);
}
fn fsTwig_f(p_3: ptr<function, vec2<f32>>, a: ptr<function, vec4<f32>>, b: ptr<function, vec4<f32>>) -> f32 {
var m: vec4<f32>;
var v: vec2<f32>;
var w: vec2<f32>;
var phi_1376_: bool;
let _e411 = (*b);
let _e413 = (*a);
let _e415 = (_e411.xy - _e413.xy);
let _e416 = (*p_3);
let _e417 = (*a);
let _e424 = clamp((dot((_e416 - _e417.xy), _e415) / (dot(_e415, _e415) + 0.00001f)), 0f, 1f);
let _e425 = (_e424 * _e424);
let _e426 = (*a);
let _e427 = (*b);
let _e429 = mix(_e426, _e427, vec4(_e424));
m = _e429;
let _e430 = (_e425 * _e425);
let _e431 = (_e430 * _e430);
let _e434 = given.uOwn[0i];
let _e435 = (_e434 > 0f);
phi_1376_ = _e435;
if !(_e435) {
let _e439 = given.uOwn[1i];
phi_1376_ = (_e439 > 0f);
}
let _e442 = phi_1376_;
if _e442 {
let _e443 = (*p_3);
let _e444 = (*b);
let _e446 = (_e443 - _e444.xy);
v = _e446;
let _e447 = length(_e446);
let _e449 = v[0u];
let _e451 = (_e449 / (_e447 + 0.0001f));
let _e452 = (_e451 * _e451);
let _e454 = (_e424 * (1f - _e424));
let _e456 = fsLeaf;
let _e464 = (*p_3);
let _e469 = m[2u];
let _e476 = m[3u];
let _e478 = (*p_3);
let _e479 = (*a);
let _e481 = (*b);
let _e484 = (_e478 - mix(_e479.xy, _e481.xy, vec2<f32>(0.4f, 0.4f)));
w = _e484;
let _e485 = length(_e484);
let _e487 = w[1u];
let _e489 = (_e487 / (_e485 + 0.0001f));
let _e490 = (_e489 * _e489);
let _e491 = fsBloom;
let _e509 = (*b)[3u];
let _e512 = fsBloom;
let _e528 = (*b)[3u];
return min(min(((((length((_e464 - _e429.xy)) - _e469) - (((_e456 * (_e454 * 4f)) * (0.55f + (_e454 * 1.8f))) * (1.15f - (0.5f * _e424)))) - ((0.0034f * _e431) * _e431)) * _e476), (((_e485 - ((0.75f * _e491) * (0.62f + (0.38f * sqrt(clamp((0.5f + ((0.5f * _e489) * ((((16f * _e490) * _e490) - (20f * _e490)) + 5f))), 0f, 1f)))))) - 0.001f) * _e509)), (((_e447 - (_e512 * (0.62f + (0.38f * sqrt(clamp((0.5f + ((0.5f * _e451) * ((((16f * _e452) * _e452) - (20f * _e452)) + 5f))), 0f, 1f)))))) - 0.001f) * _e528));
}
let _e531 = (*p_3);
let _e536 = m[2u];
let _e542 = m[3u];
return (((length((_e531 - _e429.xy)) - _e536) - ((0.0034f * _e431) * _e431)) * _e542);
}
fn fsSeg_f(p_4: ptr<function, vec2<f32>>, a_1: ptr<function, vec4<f32>>, b_1: ptr<function, vec4<f32>>) -> f32 {
var m_1: vec4<f32>;
let _e409 = (*b_1);
let _e411 = (*a_1);
let _e413 = (_e409.xy - _e411.xy);
let _e414 = (*a_1);
let _e415 = (*b_1);
let _e416 = (*p_4);
let _e417 = (*a_1);
let _e426 = mix(_e414, _e415, vec4(clamp((dot((_e416 - _e417.xy), _e413) / (dot(_e413, _e413) + 0.00001f)), 0f, 1f)));
m_1 = _e426;
let _e427 = (*p_4);
let _e432 = m_1[2u];
let _e435 = m_1[3u];
return ((length((_e427 - _e426.xy)) - _e432) * _e435);
}
fn fsP_f(j: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e406 = fsPx;
let _e407 = fsS;
let _e409 = (*j)[2u];
let _e411 = (*j)[2u];
let _e415 = (_e406 + ((_e407 * _e409) * (0.45f + (1.7f * _e411))));
let _e416 = (*j);
let _e418 = fsO;
let _e419 = (*j)[2u];
let _e421 = (_e416.xy + (_e418 * _e419));
let _e423 = (*j)[3u];
let _e426 = (*j)[3u];
return vec4<f32>(_e421.x, _e421.y, (_e423 - (((0.7f * _e415) * _e415) / (_e426 + _e415))), (1f / _e415));
}
fn fsTree_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec4<f32>;
var param_10: vec4<f32>;
var param_11: vec4<f32>;
var param_12: vec4<f32>;
var param_13: vec4<f32>;
var param_14: vec4<f32>;
var param_15: vec4<f32>;
var param_16: vec4<f32>;
var param_17: vec2<f32>;
var param_18: vec4<f32>;
var param_19: vec4<f32>;
var param_20: vec2<f32>;
var param_21: vec4<f32>;
var param_22: vec4<f32>;
var param_23: vec2<f32>;
var param_24: vec4<f32>;
var param_25: vec4<f32>;
var param_26: vec2<f32>;
var param_27: vec4<f32>;
var param_28: vec4<f32>;
var param_29: vec2<f32>;
var param_30: vec4<f32>;
var param_31: vec4<f32>;
var param_32: vec2<f32>;
var param_33: vec4<f32>;
var param_34: vec4<f32>;
var param_35: vec2<f32>;
var param_36: vec4<f32>;
var param_37: vec4<f32>;
var param_38: vec4<f32>;
var param_39: vec2<f32>;
var param_40: vec4<f32>;
var param_41: vec4<f32>;
var param_42: vec4<f32>;
var param_43: vec2<f32>;
var param_44: vec4<f32>;
var param_45: vec4<f32>;
var param_46: vec4<f32>;
var param_47: vec2<f32>;
var param_48: vec4<f32>;
var param_49: vec4<f32>;
var param_50: vec4<f32>;
var param_51: vec2<f32>;
var param_52: vec4<f32>;
var param_53: vec4<f32>;
var param_54: vec4<f32>;
var param_55: vec2<f32>;
var param_56: vec4<f32>;
var param_57: vec4<f32>;
var param_58: vec4<f32>;
var param_59: vec2<f32>;
var param_60: vec4<f32>;
var param_61: vec4<f32>;
var param_62: vec4<f32>;
var param_63: vec2<f32>;
var param_64: vec4<f32>;
var param_65: vec4<f32>;
var param_66: vec4<f32>;
var param_67: vec2<f32>;
var param_68: vec4<f32>;
var param_69: vec4<f32>;
var param_70: vec4<f32>;
var param_71: vec2<f32>;
var param_72: vec4<f32>;
var param_73: vec4<f32>;
var param_74: vec4<f32>;
var param_75: vec2<f32>;
var param_76: vec4<f32>;
var param_77: vec4<f32>;
var param_78: vec4<f32>;
var param_79: vec2<f32>;
var param_80: vec4<f32>;
var param_81: vec4<f32>;
var param_82: vec4<f32>;
var param_83: vec2<f32>;
var param_84: vec4<f32>;
var param_85: vec4<f32>;
var param_86: vec4<f32>;
var param_87: vec2<f32>;
var param_88: vec4<f32>;
var param_89: vec4<f32>;
var param_90: vec4<f32>;
var param_91: vec2<f32>;
var param_92: vec4<f32>;
var param_93: vec4<f32>;
var param_94: vec4<f32>;
var param_95: vec2<f32>;
var param_96: vec4<f32>;
var param_97: vec4<f32>;
var param_98: vec4<f32>;
var param_99: vec2<f32>;
var param_100: vec4<f32>;
var param_101: vec4<f32>;
var param_102: vec4<f32>;
var param_103: vec2<f32>;
var param_104: vec4<f32>;
var param_105: vec4<f32>;
var param_106: vec4<f32>;
var param_107: vec2<f32>;
var param_108: vec4<f32>;
var param_109: vec4<f32>;
var param_110: vec4<f32>;
var param_111: vec2<f32>;
var param_112: vec4<f32>;
var param_113: vec4<f32>;
let _e511 = fsJ1_;
param_9 = _e511;
let _e512 = fsP_f((&param_9));
let _e513 = fsJ2_;
param_10 = _e513;
let _e514 = fsP_f((&param_10));
let _e515 = fsJ3_;
param_11 = _e515;
let _e516 = fsP_f((&param_11));
let _e517 = fsJ4_;
param_12 = _e517;
let _e518 = fsP_f((&param_12));
let _e519 = fsJ5_;
param_13 = _e519;
let _e520 = fsP_f((&param_13));
let _e521 = fsJ6_;
param_14 = _e521;
let _e522 = fsP_f((&param_14));
let _e523 = fsJ7_;
param_15 = _e523;
let _e524 = fsP_f((&param_15));
let _e525 = fsJ0_;
param_16 = _e525;
let _e526 = fsP_f((&param_16));
let _e527 = (*p_5);
param_17 = _e527;
param_18 = _e526;
param_19 = _e512;
let _e528 = fsSeg_f((&param_17), (&param_18), (&param_19));
let _e529 = (*p_5);
param_20 = _e529;
param_21 = _e512;
param_22 = _e514;
let _e530 = fsSeg_f((&param_20), (&param_21), (&param_22));
let _e532 = (*p_5);
param_23 = _e532;
param_24 = _e514;
param_25 = _e516;
let _e533 = fsSeg_f((&param_23), (&param_24), (&param_25));
let _e534 = (*p_5);
param_26 = _e534;
param_27 = _e516;
param_28 = _e518;
let _e535 = fsSeg_f((&param_26), (&param_27), (&param_28));
let _e538 = (*p_5);
param_29 = _e538;
param_30 = _e518;
param_31 = _e520;
let _e539 = fsSeg_f((&param_29), (&param_30), (&param_31));
let _e540 = (*p_5);
param_32 = _e540;
param_33 = _e520;
param_34 = _e522;
let _e541 = fsSeg_f((&param_32), (&param_33), (&param_34));
let _e543 = (*p_5);
param_35 = _e543;
param_36 = _e522;
param_37 = _e524;
let _e544 = fsSeg_f((&param_35), (&param_36), (&param_37));
let _e547 = fsA1_;
param_38 = _e547;
let _e548 = fsP_f((&param_38));
let _e549 = (*p_5);
param_39 = _e549;
param_40 = _e512;
param_41 = _e548;
let _e550 = fsSeg_f((&param_39), (&param_40), (&param_41));
let _e551 = fsA2_;
param_42 = _e551;
let _e552 = fsP_f((&param_42));
let _e553 = (*p_5);
param_43 = _e553;
param_44 = _e548;
param_45 = _e552;
let _e554 = fsTwig_f((&param_43), (&param_44), (&param_45));
let _e555 = fsA3_;
param_46 = _e555;
let _e556 = fsP_f((&param_46));
let _e557 = (*p_5);
param_47 = _e557;
param_48 = _e548;
param_49 = _e556;
let _e558 = fsTwig_f((&param_47), (&param_48), (&param_49));
let _e562 = fsB1_;
param_50 = _e562;
let _e563 = fsP_f((&param_50));
let _e564 = (*p_5);
param_51 = _e564;
param_52 = _e516;
param_53 = _e563;
let _e565 = fsSeg_f((&param_51), (&param_52), (&param_53));
let _e566 = fsB5_;
param_54 = _e566;
let _e567 = fsP_f((&param_54));
let _e568 = (*p_5);
param_55 = _e568;
param_56 = _e563;
param_57 = _e567;
let _e569 = fsTwig_f((&param_55), (&param_56), (&param_57));
let _e572 = fsB2_;
param_58 = _e572;
let _e573 = fsP_f((&param_58));
let _e574 = (*p_5);
param_59 = _e574;
param_60 = _e563;
param_61 = _e573;
let _e575 = fsSeg_f((&param_59), (&param_60), (&param_61));
let _e576 = fsB3_;
param_62 = _e576;
let _e577 = fsP_f((&param_62));
let _e578 = (*p_5);
param_63 = _e578;
param_64 = _e573;
param_65 = _e577;
let _e579 = fsTwig_f((&param_63), (&param_64), (&param_65));
let _e580 = fsB4_;
param_66 = _e580;
let _e581 = fsP_f((&param_66));
let _e582 = (*p_5);
param_67 = _e582;
param_68 = _e573;
param_69 = _e581;
let _e583 = fsTwig_f((&param_67), (&param_68), (&param_69));
let _e587 = fsE1_;
param_70 = _e587;
let _e588 = fsP_f((&param_70));
let _e589 = (*p_5);
param_71 = _e589;
param_72 = _e518;
param_73 = _e588;
let _e590 = fsSeg_f((&param_71), (&param_72), (&param_73));
let _e591 = fsE2_;
param_74 = _e591;
let _e592 = fsP_f((&param_74));
let _e593 = (*p_5);
param_75 = _e593;
param_76 = _e588;
param_77 = _e592;
let _e594 = fsTwig_f((&param_75), (&param_76), (&param_77));
let _e595 = fsE3_;
param_78 = _e595;
let _e596 = fsP_f((&param_78));
let _e597 = (*p_5);
param_79 = _e597;
param_80 = _e588;
param_81 = _e596;
let _e598 = fsTwig_f((&param_79), (&param_80), (&param_81));
let _e602 = fsG1_;
param_82 = _e602;
let _e603 = fsP_f((&param_82));
let _e604 = (*p_5);
param_83 = _e604;
param_84 = _e520;
param_85 = _e603;
let _e605 = fsSeg_f((&param_83), (&param_84), (&param_85));
let _e606 = fsG2_;
param_86 = _e606;
let _e607 = fsP_f((&param_86));
let _e608 = (*p_5);
param_87 = _e608;
param_88 = _e603;
param_89 = _e607;
let _e609 = fsTwig_f((&param_87), (&param_88), (&param_89));
let _e610 = fsG3_;
param_90 = _e610;
let _e611 = fsP_f((&param_90));
let _e612 = (*p_5);
param_91 = _e612;
param_92 = _e603;
param_93 = _e611;
let _e613 = fsTwig_f((&param_91), (&param_92), (&param_93));
let _e617 = fsT1_;
param_94 = _e617;
let _e618 = fsP_f((&param_94));
let _e619 = (*p_5);
param_95 = _e619;
param_96 = _e522;
param_97 = _e618;
let _e620 = fsTwig_f((&param_95), (&param_96), (&param_97));
let _e621 = fsS1_;
param_98 = _e621;
let _e622 = fsP_f((&param_98));
let _e623 = (*p_5);
param_99 = _e623;
param_100 = _e516;
param_101 = _e622;
let _e624 = fsTwig_f((&param_99), (&param_100), (&param_101));
let _e626 = fsT2_;
param_102 = _e626;
let _e627 = fsP_f((&param_102));
let _e628 = (*p_5);
param_103 = _e628;
param_104 = _e524;
param_105 = _e627;
let _e629 = fsTwig_f((&param_103), (&param_104), (&param_105));
let _e630 = fsT3_;
param_106 = _e630;
let _e631 = fsP_f((&param_106));
let _e632 = (*p_5);
param_107 = _e632;
param_108 = _e524;
param_109 = _e631;
let _e633 = fsTwig_f((&param_107), (&param_108), (&param_109));
let _e637 = fsS2_;
param_110 = _e637;
let _e638 = fsP_f((&param_110));
let _e639 = (*p_5);
param_111 = _e639;
param_112 = _e522;
param_113 = _e638;
let _e640 = fsTwig_f((&param_111), (&param_112), (&param_113));
return (1f - smoothstep(-1f, 1f, min(min(min(min(min(min(min(min(min(min(_e528, _e530), min(_e533, _e535)), min(min(_e539, _e541), _e544)), min(_e550, min(_e554, _e558))), min(_e565, _e569)), min(_e575, min(_e579, _e583))), min(_e590, min(_e594, _e598))), min(_e605, min(_e609, _e613))), min(min(_e620, _e624), min(_e629, _e633))), _e640)));
}
fn fsTip_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_114: vec4<f32>;
var param_115: vec4<f32>;
var param_116: vec4<f32>;
var param_117: vec4<f32>;
var param_118: vec2<f32>;
var param_119: vec4<f32>;
var param_120: vec4<f32>;
var param_121: vec2<f32>;
var param_122: vec4<f32>;
var param_123: vec4<f32>;
var param_124: vec2<f32>;
var param_125: vec4<f32>;
var param_126: vec4<f32>;
var param_127: vec4<f32>;
var param_128: vec2<f32>;
var param_129: vec4<f32>;
var param_130: vec4<f32>;
var param_131: vec4<f32>;
var param_132: vec2<f32>;
var param_133: vec4<f32>;
var param_134: vec4<f32>;
var param_135: vec4<f32>;
var param_136: vec2<f32>;
var param_137: vec4<f32>;
var param_138: vec4<f32>;
var param_139: vec4<f32>;
var param_140: vec2<f32>;
var param_141: vec4<f32>;
var param_142: vec4<f32>;
fsS = 0.004f;
let _e436 = (*p_6)[0u];
let _e441 = (*p_6)[1u];
(*p_6)[1u] = (_e441 - (0.5f * max((0.3f - _e436), 0f)));
let _e443 = fsJ4_;
param_114 = _e443;
let _e444 = fsP_f((&param_114));
let _e445 = fsJ5_;
param_115 = _e445;
let _e446 = fsP_f((&param_115));
let _e447 = fsJ6_;
param_116 = _e447;
let _e448 = fsP_f((&param_116));
let _e449 = fsJ7_;
param_117 = _e449;
let _e450 = fsP_f((&param_117));
let _e451 = (*p_6);
param_118 = _e451;
param_119 = _e444;
param_120 = _e446;
let _e452 = fsSeg_f((&param_118), (&param_119), (&param_120));
let _e453 = (*p_6);
param_121 = _e453;
param_122 = _e446;
param_123 = _e448;
let _e454 = fsSeg_f((&param_121), (&param_122), (&param_123));
let _e456 = (*p_6);
param_124 = _e456;
param_125 = _e448;
param_126 = _e450;
let _e457 = fsSeg_f((&param_124), (&param_125), (&param_126));
let _e458 = fsT1_;
param_127 = _e458;
let _e459 = fsP_f((&param_127));
let _e460 = (*p_6);
param_128 = _e460;
param_129 = _e448;
param_130 = _e459;
let _e461 = fsTwig_f((&param_128), (&param_129), (&param_130));
let _e464 = fsT2_;
param_131 = _e464;
let _e465 = fsP_f((&param_131));
let _e466 = (*p_6);
param_132 = _e466;
param_133 = _e450;
param_134 = _e465;
let _e467 = fsTwig_f((&param_132), (&param_133), (&param_134));
let _e468 = fsT3_;
param_135 = _e468;
let _e469 = fsP_f((&param_135));
let _e470 = (*p_6);
param_136 = _e470;
param_137 = _e450;
param_138 = _e469;
let _e471 = fsTwig_f((&param_136), (&param_137), (&param_138));
let _e473 = fsS2_;
param_139 = _e473;
let _e474 = fsP_f((&param_139));
let _e475 = (*p_6);
param_140 = _e475;
param_141 = _e448;
param_142 = _e474;
let _e476 = fsTwig_f((&param_140), (&param_141), (&param_142));
return (1f - smoothstep(-1f, 1f, min(min(min(_e452, _e454), min(_e457, _e461)), min(min(_e467, _e471), _e476))));
}
fn fsBark_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e406 = (*p_7);
let _e407 = fsO;
let _e409 = (_e406 - (_e407 * 0.28f));
let _e416 = ((_e409 * vec2<f32>(17f, 21f)) + (sin(((_e409.yx * vec2<f32>(11f, 8f)) + vec2<f32>(1f, 1f))) * 1.3f));
let _e417 = (*p_7);
let _e418 = _e416.yx;
return ((_e417 + (sin(_e418) * 0.0065f)) + (sin(((_e416 * 3.1f) + _e418)) * 0.0022f));
}
fn fsJ_f(u: ptr<function, f32>, v_1: ptr<function, f32>, z: ptr<function, f32>, w_1: ptr<function, f32>) -> vec4<f32> {
var q_1: vec2<f32>;
let _e410 = (*u);
let _e411 = (0.625f * _e410);
let _e413 = (*u);
let _e415 = (0.296f + (0.366f * _e413));
let _e416 = (*v_1);
let _e417 = (_e416 - (0.0025f - _e411));
let _e418 = (*z);
let _e420 = ((_e418 - _e415) * 1.67f);
let _e421 = (*u);
let _e425 = fsTurn[0u];
let _e429 = fsTurn[1u];
q_1 = vec2<f32>((_e421 + 0.98f), (((-0.6575f - _e411) + (_e425 * _e417)) - (_e429 * _e420)));
let _e433 = fsTurn[1u];
let _e435 = fsTurn[0u];
let _e441 = fsNear;
(*z) = (max((_e415 + (((_e433 * _e417) + (_e435 * _e420)) * 0.6f)), 0f) * _e441);
let _e445 = given.uOwn[1i];
if (_e445 < 0f) {
let _e448 = (*w_1);
let _e452 = (*w_1);
(*w_1) = (_e452 * (1f - ((_e445 * 1.7f) * smoothstep(0.004f, 0.011f, _e448))));
}
let _e455 = q_1[0u];
let _e458 = fsTurn[2u];
let _e460 = q_1[1u];
let _e463 = q_1[1u];
let _e465 = fsTurn[2u];
let _e466 = q_1[0u];
let _e469 = (*z);
let _e470 = (*w_1);
return vec4<f32>(((_e455 - 0.98f) - (_e458 * _e460)), ((_e463 + 0.66f) + (_e465 * _e466)), _e469, _e470);
}
fn fsK_f(u_1: ptr<function, f32>, v_2: ptr<function, f32>, z_1: ptr<function, f32>, stir: ptr<function, vec2<f32>>) -> vec4<f32> {
var j_1: vec4<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
let _e414 = (*u_1);
param_143 = _e414;
let _e415 = (*v_2);
param_144 = _e415;
let _e416 = (*z_1);
param_145 = _e416;
param_146 = 0.0031f;
let _e417 = fsJ_f((&param_143), (&param_144), (&param_145), (&param_146));
j_1 = _e417;
let _e418 = (*stir);
let _e420 = (_e417.xy + _e418);
j_1[0u] = _e420.x;
j_1[1u] = _e420.y;
let _e425 = j_1;
return _e425;
}
fn fsBranch_f() {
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
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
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
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
let _e514 = given.uTime;
let _e521 = ((0.28f * sin((_e514 * 0.031f))) + (0.03f * sin((_e514 * 0.23f))));
let _e528 = given.uCue;
fsTurn = vec3<f32>(cos(_e521), sin(_e521), ((0.015f * sin((_e514 * 0.17f))) + ((0.28f * _e528) * (1f - _e528))));
let _e535 = given.uTexture;
let _e537 = given.uHigh;
let _e546 = (sin(((vec4<f32>(0.9f, 1.13f, 0.71f, 1.31f) * _e514) + vec4<f32>(0f, 2f, 4f, 1f))) * (0.002f + (0.014f * clamp((_e535 + (0.5f * _e537)), 0f, 1f))));
param_147 = -0.98f;
param_148 = 0.66f;
param_149 = -0.06f;
param_150 = 0.024f;
let _e547 = fsJ_f((&param_147), (&param_148), (&param_149), (&param_150));
fsJ0_ = _e547;
param_151 = -0.7f;
param_152 = 0.44f;
param_153 = 0.045f;
param_154 = 0.018f;
let _e548 = fsJ_f((&param_151), (&param_152), (&param_153), (&param_154));
fsJ1_ = _e548;
param_155 = -0.48f;
param_156 = 0.2f;
param_157 = 0.155f;
param_158 = 0.0135f;
let _e549 = fsJ_f((&param_155), (&param_156), (&param_157), (&param_158));
fsJ2_ = _e549;
param_159 = -0.3f;
param_160 = 0.16f;
param_161 = 0.2f;
param_162 = 0.0115f;
let _e550 = fsJ_f((&param_159), (&param_160), (&param_161), (&param_162));
fsJ3_ = _e550;
param_163 = -0.07f;
param_164 = 0.07f;
param_165 = 0.27f;
param_166 = 0.0098f;
let _e551 = fsJ_f((&param_163), (&param_164), (&param_165), (&param_166));
fsJ4_ = _e551;
param_167 = 0.06f;
param_168 = -0.1f;
param_169 = 0.34f;
param_170 = 0.0086f;
let _e552 = fsJ_f((&param_167), (&param_168), (&param_169), (&param_170));
fsJ5_ = _e552;
param_171 = 0.24f;
param_172 = -0.16f;
param_173 = 0.395f;
param_174 = 0.0062f;
let _e553 = fsJ_f((&param_171), (&param_172), (&param_173), (&param_174));
fsJ6_ = _e553;
param_175 = 0.43f;
param_176 = -0.26f;
param_177 = 0.45f;
param_178 = 0.0038f;
let _e554 = fsJ_f((&param_175), (&param_176), (&param_177), (&param_178));
fsJ7_ = _e554;
param_179 = -0.57f;
param_180 = 0.22f;
param_181 = 0.15f;
param_182 = 0.0086f;
let _e555 = fsJ_f((&param_179), (&param_180), (&param_181), (&param_182));
fsA1_ = _e555;
param_183 = -0.66f;
param_184 = -0.04f;
param_185 = 0.3f;
let _e556 = _e546.xy;
param_186 = _e556;
let _e557 = fsK_f((&param_183), (&param_184), (&param_185), (&param_186));
fsA2_ = _e557;
param_187 = -0.45f;
param_188 = 0.02f;
param_189 = 0.26f;
let _e558 = _e546.zw;
param_190 = _e558;
let _e559 = fsK_f((&param_187), (&param_188), (&param_189), (&param_190));
fsA3_ = _e559;
param_191 = -0.15f;
param_192 = 0.29f;
param_193 = 0.22f;
param_194 = 0.0086f;
let _e560 = fsJ_f((&param_191), (&param_192), (&param_193), (&param_194));
fsB1_ = _e560;
param_195 = 0.12f;
param_196 = 0.27f;
param_197 = 0.3f;
param_198 = 0.0062f;
let _e561 = fsJ_f((&param_195), (&param_196), (&param_197), (&param_198));
fsB2_ = _e561;
param_199 = 0.36f;
param_200 = 0.36f;
param_201 = 0.34f;
param_202 = _e546.xw;
let _e563 = fsK_f((&param_199), (&param_200), (&param_201), (&param_202));
fsB3_ = _e563;
param_203 = 0.29f;
param_204 = 0.14f;
param_205 = 0.37f;
param_206 = _e546.zy;
let _e565 = fsK_f((&param_203), (&param_204), (&param_205), (&param_206));
fsB4_ = _e565;
param_207 = 0f;
param_208 = 0.45f;
param_209 = 0.17f;
param_210 = _e546.yx;
let _e567 = fsK_f((&param_207), (&param_208), (&param_209), (&param_210));
fsB5_ = _e567;
param_211 = -0.1f;
param_212 = -0.12f;
param_213 = 0.38f;
param_214 = 0.007f;
let _e568 = fsJ_f((&param_211), (&param_212), (&param_213), (&param_214));
fsE1_ = _e568;
param_215 = -0.27f;
param_216 = -0.33f;
param_217 = 0.48f;
param_218 = _e546.wz;
let _e570 = fsK_f((&param_215), (&param_216), (&param_217), (&param_218));
fsE2_ = _e570;
param_219 = -0.02f;
param_220 = -0.35f;
param_221 = 0.45f;
param_222 = _e556;
let _e571 = fsK_f((&param_219), (&param_220), (&param_221), (&param_222));
fsE3_ = _e571;
param_223 = 0.33f;
param_224 = 0f;
param_225 = 0.39f;
param_226 = 0.006f;
let _e572 = fsJ_f((&param_223), (&param_224), (&param_225), (&param_226));
fsG1_ = _e572;
param_227 = 0.58f;
param_228 = 0.04f;
param_229 = 0.42f;
param_230 = _e558;
let _e573 = fsK_f((&param_227), (&param_228), (&param_229), (&param_230));
fsG2_ = _e573;
param_231 = 0.4f;
param_232 = 0.15f;
param_233 = 0.34f;
param_234 = _e546.yz;
let _e575 = fsK_f((&param_231), (&param_232), (&param_233), (&param_234));
fsG3_ = _e575;
param_235 = 0.21f;
param_236 = -0.38f;
param_237 = 0.47f;
param_238 = _e546.wx;
let _e577 = fsK_f((&param_235), (&param_236), (&param_237), (&param_238));
fsT1_ = _e577;
param_239 = 0.62f;
param_240 = -0.22f;
param_241 = 0.46f;
param_242 = _e546.xz;
let _e579 = fsK_f((&param_239), (&param_240), (&param_241), (&param_242));
fsT2_ = _e579;
param_243 = 0.5f;
param_244 = -0.4f;
param_245 = 0.47f;
param_246 = _e546.yw;
let _e581 = fsK_f((&param_243), (&param_244), (&param_245), (&param_246));
fsT3_ = _e581;
param_247 = -0.35f;
param_248 = 0.06f;
param_249 = 0.24f;
param_250 = _e546.zx;
let _e583 = fsK_f((&param_247), (&param_248), (&param_249), (&param_250));
fsS1_ = _e583;
param_251 = 0.36f;
param_252 = -0.12f;
param_253 = 0.43f;
param_254 = _e546.wy;
let _e585 = fsK_f((&param_251), (&param_252), (&param_253), (&param_254));
fsS2_ = _e585;
return;
}
fn fsLight_f(p_8: ptr<function, vec2<f32>>, k: ptr<function, i32>, c_6: ptr<function, f32>) -> vec3<f32> {
var phi_3593_: bool;
var phi_4905_: vec3<f32>;
var phi_4907_: f32;
var phi_3664_: bool;
let _e410 = given.uOwn[4i];
if (_e410 < 0f) {
let _e412 = (*c_6);
let _e413 = (*c_6);
let _e415 = (*c_6);
(*c_6) = mix(_e412, min(((4.4f * _e413) * (1f - _e415)), 1f), -(_e410));
}
let _e423 = given.uOwn[5i];
let _e424 = (_e423 < 0f);
let _e425 = !(_e424);
phi_3593_ = _e424;
if _e425 {
let _e428 = given.uOwn[6i];
phi_3593_ = (_e428 != 0f);
}
let _e431 = phi_3593_;
phi_4905_ = vec3<f32>(1f, 1f, 1f);
if _e431 {
let _e432 = fsHill;
let _e433 = fsO;
phi_4905_ = vec3(max((1f + (dot(_e432, _e433) * 0.55f)), 0.06f));
}
let _e440 = phi_4905_;
let _e443 = given.uOwn[3i];
if (_e443 > 0f) {
let _e445 = (*k);
let _e447 = fsC[_e445];
let _e449 = (*c_6);
let _e453 = given.uOwn[0i];
if (_e453 > 0f) {
phi_4907_ = (1.6f - (0.6f * _e453));
} else {
phi_4907_ = 1.6f;
}
let _e458 = phi_4907_;
let _e460 = given.uVar;
let _e462 = (*c_6);
let _e467 = fsAll;
let _e470 = (*p_8);
let _e471 = (*p_8);
return (((_e447 * _e440) * mix((1f - _e449), ((mix(2.6f, _e458, _e460) * _e462) + 0.03f), _e443)) / vec3((1f + ((0.13f + (0.22f * _e467)) * dot(_e470, _e471)))));
}
let _e477 = fsO;
let _e479 = (*p_8);
(*p_8) = (_e479 + (_e477 * vec2<f32>(0.5f, 0.3f)));
phi_3664_ = _e424;
if _e425 {
let _e483 = given.uOwn[6i];
phi_3664_ = (_e483 != 0f);
}
let _e486 = phi_3664_;
if _e486 {
let _e487 = (*k);
let _e489 = fsC[_e487];
let _e491 = (*c_6);
let _e494 = fsAll;
let _e497 = (*p_8);
let _e498 = (*p_8);
return (((_e489 * _e440) * (1f - _e491)) / vec3((1f + ((0.13f + (0.22f * _e494)) * dot(_e497, _e498)))));
}
let _e504 = (*k);
let _e506 = fsC[_e504];
let _e507 = (*c_6);
let _e510 = fsAll;
let _e513 = (*p_8);
let _e514 = (*p_8);
return ((_e506 * (1f - _e507)) / vec3((1f + ((0.13f + (0.22f * _e510)) * dot(_e513, _e514)))));
}
fn fsStrip_f(d: ptr<function, f32>, w_2: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
let _e408 = (*s);
let _e410 = (*s);
let _e411 = (*d);
let _e412 = (*w_2);
let _e415 = (*s);
let _e417 = (*s);
let _e418 = (*d);
let _e419 = (*w_2);
return (smoothstep(-(_e408), _e410, (_e411 + _e412)) - smoothstep(-(_e415), _e417, (_e418 - _e419)));
}
fn fsIn_f(p_9: ptr<function, vec2<f32>>, at: ptr<function, vec3<f32>>, a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var A: vec2<f32>;
var B: vec2<f32>;
var q_2: vec2<f32>;
let _e412 = (*at);
let _e414 = fsO;
let _e416 = (*at)[2u];
let _e419 = (*a_2);
let _e421 = fsO;
let _e423 = (*a_2)[2u];
let _e425 = (_e419.xy + (_e421 * _e423));
A = _e425;
let _e426 = (*b_2);
let _e428 = fsO;
let _e430 = (*b_2)[2u];
let _e432 = (_e426.xy + (_e428 * _e430));
B = _e432;
let _e433 = (*p_9);
q_2 = (_e433 - (_e412.xy + (_e414 * _e416)));
let _e436 = A[0u];
let _e438 = B[1u];
let _e441 = A[1u];
let _e443 = B[0u];
let _e445 = ((_e436 * _e438) - (_e441 * _e443));
let _e448 = select(_e445, 0.001f, (abs(_e445) < 0.001f));
fsG = (vec2<f32>(length(_e432), length(_e425)) / vec2(abs(_e448)));
let _e456 = q_2[0u];
let _e457 = B[1u];
let _e460 = q_2[1u];
let _e461 = B[0u];
let _e464 = A[0u];
let _e465 = q_2[1u];
let _e467 = A[1u];
let _e468 = q_2[0u];
let _e473 = (vec2<f32>(((_e456 * _e457) - (_e460 * _e461)), ((_e464 * _e465) - (_e467 * _e468))) / vec2(_e448));
q_2 = _e473;
let _e474 = (*at)[2u];
let _e475 = q_2[0u];
let _e476 = (*a_2)[2u];
let _e479 = q_2[1u];
let _e480 = (*b_2)[2u];
return vec3<f32>(_e473.x, _e473.y, max(((_e474 + (_e475 * _e476)) + (_e479 * _e480)), 0f));
}
fn fsLaths_f(p_10: ptr<function, vec2<f32>>) -> f32 {
var q_3: vec3<f32>;
var param_255: vec2<f32>;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var s_1: vec2<f32>;
var n: vec2<f32>;
var d_1: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
let _e421 = given.uTime;
let _e426 = given.uCue;
let _e431 = fsNear;
let _e436 = (*p_10);
param_255 = _e436;
param_256 = vec3<f32>(0f, 0.02f, (0.17f * _e431));
param_257 = vec3<f32>(0.95f, 0.06f, (0.1f + ((0.1f * sin((_e421 * 0.041f))) + ((0.3f * _e426) * (1f - _e426)))));
param_258 = vec3<f32>(-0.03f, 0.62f, -0.1f);
let _e437 = fsIn_f((&param_255), (&param_256), (&param_257), (&param_258));
q_3 = _e437;
let _e438 = fsG;
let _e439 = fsPx;
let _e440 = fsS;
let _e442 = q_3[2u];
s_1 = (_e438 * (_e439 + (_e440 * _e442)));
let _e448 = given.uOwn[1i];
let _e450 = (vec2<f32>(3f, 2f) * exp2(_e448));
n = _e450;
d_1 = ((fract(((_e437.xy * _e450) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f)) / _e450);
let _e458 = n[0u];
let _e461 = d_1[0u];
param_259 = _e461;
param_260 = (0.15f / _e458);
let _e463 = s_1[0u];
param_261 = _e463;
let _e464 = fsStrip_f((&param_259), (&param_260), (&param_261));
let _e466 = n[1u];
let _e469 = d_1[1u];
param_262 = _e469;
param_263 = (0.09f / _e466);
let _e471 = s_1[1u];
param_264 = _e471;
let _e472 = fsStrip_f((&param_262), (&param_263), (&param_264));
return max(max(_e464, _e472), 0f);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e406 = (*n_1);
return fract((sin((_e406 * 127.1f)) * 43758.547f));
}
fn fsBeads_f(p_11: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var q_4: vec2<f32>;
var param_265: f32;
var param_266: vec2<f32>;
var v_3: vec2<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
let _e415 = fsO;
let _e416 = (*z_2);
let _e418 = (*p_11);
(*p_11) = (_e418 - (_e415 * _e416));
let _e422 = given.uOwn[1i];
let _e424 = exp2((_e422 * 0.95f));
let _e425 = (3.1f * _e424);
let _e426 = fsPx;
let _e427 = fsS;
let _e428 = (*z_2);
let _e432 = min(((_e426 + (_e427 * _e428)) * _e425), 0.14f);
let _e433 = (*p_11);
q_4 = (_e433 * _e425);
let _e436 = q_4[0u];
let _e437 = floor(_e436);
let _e438 = (*seed);
param_265 = (_e437 + _e438);
let _e440 = hash11_f((&param_265));
let _e443 = q_4[1u];
q_4[1u] = (_e443 + (_e440 * 7f));
let _e445 = q_4[1u];
let _e448 = (*seed);
param_266 = (vec2<f32>(_e437, floor(_e445)) + vec2(_e448));
let _e451 = hash21_f((&param_266));
let _e453 = fract((_e451 * 37.7f));
let _e454 = q_4[0u];
let _e460 = q_4[1u];
let _e463 = vec2<f32>(((fract(_e454) - 0.5f) - (0.16f * (_e440 - 0.5f))), (fract(_e460) - 0.5f));
v_3 = _e463;
let _e465 = (0.12f + (0.26f * _e451));
let _e468 = given.uTime;
let _e474 = given.uCue;
let _e481 = given.uOwn[4i];
let _e484 = (0.2f * max(-(_e481), 0f));
let _e487 = cos((((_e453 * 6.3f) + (_e468 * (0.12f + (0.1f * _e440)))) + ((1.5f * _e474) * (1f - _e474))));
let _e491 = sqrt(((0.02f + _e484) + (((0.98f - _e484) * _e487) * _e487)));
let _e493 = v_3[0u];
let _e496 = v_3[1u];
let _e497 = vec2<f32>((_e493 / _e491), _e496);
let _e499 = -(_e432);
let _e501 = v_3[1u];
let _e525 = v_3[0u];
param_267 = _e525;
param_268 = (_e424 * 0.004f);
param_269 = _e432;
let _e526 = fsStrip_f((&param_267), (&param_268), (&param_269));
return max(((1f - smoothstep(_e499, _e432, ((length(_e497) - _e465) * mix(_e491, 1f, (abs(_e501) / (length(_e463) + 0.001f)))))) * (1f - (smoothstep(0.55f, 0.6f, _e453) * (1f - smoothstep(_e499, _e432, (length((_e497 - vec2<f32>((0.36f * _e465), (0.2f * _e465)))) - (0.82f * _e465))))))), (_e526 * (0.9f + (0.8f * min(_e481, 0f)))));
}
fn fsBlades_f(p_12: ptr<function, vec2<f32>>, z_3: ptr<function, f32>, seed_1: ptr<function, f32>) -> f32 {
var q_5: vec2<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var phi_4893_: f32;
var phi_4892_: i32;
var local: f32;
var local_1: f32;
let _e414 = fsO;
let _e415 = (*z_3);
let _e417 = (*p_12);
(*p_12) = (_e417 + (_e414 * _e415));
let _e421 = given.uOwn[1i];
let _e424 = (6.5f * exp2((_e421 * 1.1f)));
let _e425 = fsPx;
let _e426 = fsS;
let _e427 = (*z_3);
let _e429 = (*z_3);
let _e434 = ((_e425 + ((_e426 * _e427) * (0.45f + (1.7f * _e429)))) * _e424);
let _e436 = (*p_12)[0u];
let _e439 = (*p_12)[1u];
q_5 = vec2<f32>((_e436 * _e424), _e439);
let _e442 = q_5[0u];
phi_4893_ = 0f;
phi_4892_ = -1i;
loop {
let _e445 = phi_4893_;
let _e447 = phi_4892_;
local = _e445;
if (_e447 <= 1i) {
let _e450 = (floor(_e442) + f32(_e447));
let _e451 = (*seed_1);
param_270 = (_e450 + _e451);
let _e453 = hash11_f((&param_270));
let _e455 = (*seed_1);
param_271 = (((_e450 * 1.7f) + _e455) + 9.3f);
let _e458 = hash11_f((&param_271));
let _e464 = q_5[1u];
let _e467 = ((_e464 + 0.75f) / (((-0.22f + (0.66f * _e453)) + (0.1f * _e458)) + 0.75f));
let _e471 = given.uTexture;
let _e475 = given.uTime;
let _e484 = q_5[0u];
param_272 = ((((_e484 - _e450) - 0.5f) - (0.5f * (_e453 - 0.5f))) - (((((_e458 - 0.5f) * 1.5f) + ((0.04f + (0.12f * _e471)) * sin(((_e475 * (0.5f + (0.4f * _e453))) + (_e458 * 20f))))) * _e467) * _e467));
param_273 = max((max((((0.085f + (0.07f * _e458)) * clamp((1f - _e467), 0f, 1f)) * (0.4f + _e467)), ((step(0.45f, _e458) * max((1f - pow((abs((_e467 - 0.9f)) * 7.692308f), 2f)), 0f)) * (0.07f + (0.06f * _e453)))) - ((0.5f * _e434) * smoothstep(0.98f, 1.06f, _e467))), 0f);
param_274 = _e434;
let _e517 = fsStrip_f((&param_272), (&param_273), (&param_274));
local_1 = max(_e445, (_e517 * (1f - smoothstep(1f, 1.08f, _e467))));
continue;
} else {
break;
}
continuing {
let _e527 = local_1;
phi_4893_ = _e527;
phi_4892_ = (_e447 + 1i);
}
}
let _e524 = local;
return _e524;
}
fn fsHung_f(p_13: ptr<function, vec2<f32>>, c_7: ptr<function, f32>) -> f32 {
var param_275: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: f32;
var param_286: f32;
var param_287: vec2<f32>;
var phi_4903_: f32;
let _e422 = given.uOwn[0i];
if (_e422 != 0f) {
let _e424 = abs(_e422);
let _e426 = given.uVar;
if (_e426 < 0.5f) {
if (_e422 < 0f) {
let _e429 = (*p_13);
param_275 = _e429;
param_276 = 0.14f;
param_277 = 3f;
let _e430 = fsBlades_f((&param_275), (&param_276), (&param_277));
let _e431 = (*p_13);
param_278 = _e431;
param_279 = 0.34f;
param_280 = 40f;
let _e432 = fsBlades_f((&param_278), (&param_279), (&param_280));
let _e434 = (*c_7);
(*c_7) = mix(_e434, 0f, smoothstep(0.3f, 0.9f, _e424));
let _e437 = (*c_7);
(*c_7) = max(_e437, (max(_e430, _e432) * smoothstep(0.1f, 0.7f, _e424)));
}
} else {
if (_e422 > 0f) {
let _e442 = (*p_13);
param_281 = _e442;
param_282 = 0.07f;
param_283 = 3f;
let _e443 = fsBeads_f((&param_281), (&param_282), (&param_283));
let _e444 = (*p_13);
param_284 = _e444;
param_285 = 0.2f;
param_286 = 50f;
let _e445 = fsBeads_f((&param_284), (&param_285), (&param_286));
phi_4903_ = max(_e443, _e445);
} else {
let _e447 = (*p_13);
param_287 = _e447;
let _e448 = fsLaths_f((&param_287));
phi_4903_ = _e448;
}
let _e450 = phi_4903_;
let _e451 = (*c_7);
(*c_7) = max((_e451 * (1f - smoothstep(0.3f, 0.9f, _e424))), (_e450 * smoothstep(0.1f, 0.7f, _e424)));
}
}
let _e458 = (*c_7);
return _e458;
}
fn fsThread_f(p_14: ptr<function, vec2<f32>>, at_1: ptr<function, vec3<f32>>) -> f32 {
var c_8: vec2<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
let _e411 = (*at_1);
let _e413 = fsO;
let _e415 = (*at_1)[2u];
c_8 = (_e411.xy + (_e413 * _e415));
let _e418 = fsPx;
let _e419 = fsS;
let _e420 = (*at_1)[2u];
let _e422 = (_e418 + (_e419 * _e420));
let _e424 = (*p_14)[0u];
let _e426 = c_8[0u];
param_288 = (_e424 - _e426);
param_289 = 0.0012f;
param_290 = _e422;
let _e428 = fsStrip_f((&param_288), (&param_289), (&param_290));
let _e431 = (*p_14)[1u];
let _e433 = c_8[1u];
return (_e428 * smoothstep(-(_e422), _e422, (_e431 - _e433)));
}
fn fsComb_f(p_15: ptr<function, vec2<f32>>, at_2: ptr<function, vec3<f32>>, a_3: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>, n_2: ptr<function, f32>) -> f32 {
var q_6: vec3<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var s_2: vec2<f32>;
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
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var phi_2281_: bool;
var phi_2291_: bool;
var phi_2343_: bool;
var phi_4895_: f32;
let _e431 = (*p_15);
param_291 = _e431;
let _e432 = (*at_2);
param_292 = _e432;
let _e433 = (*a_3);
param_293 = _e433;
let _e434 = (*b_3);
param_294 = _e434;
let _e435 = fsIn_f((&param_291), (&param_292), (&param_293), (&param_294));
q_6 = _e435;
let _e436 = fsG;
let _e437 = fsPx;
let _e438 = fsS;
let _e440 = q_6[2u];
s_2 = (_e436 * (_e437 + (_e438 * _e440)));
let _e445 = q_6[0u];
let _e448 = s_2[0u];
let _e450 = (abs(_e445) > (1f + _e448));
phi_2281_ = _e450;
if !(_e450) {
let _e453 = q_6[1u];
let _e455 = s_2[1u];
phi_2281_ = (_e453 < (-0.1f - _e455));
}
let _e459 = phi_2281_;
phi_2291_ = _e459;
if !(_e459) {
let _e462 = q_6[1u];
let _e464 = s_2[1u];
phi_2291_ = (_e462 > (1f + _e464));
}
let _e468 = phi_2291_;
if _e468 {
return 0f;
}
let _e469 = q_6[0u];
let _e470 = (*n_2);
let _e477 = (*n_2);
let _e480 = q_6[1u];
let _e484 = (*n_2);
param_295 = (((fract((((_e469 * _e470) * 0.5f) + 0.5f)) - 0.5f) * 2f) / _e477);
param_296 = ((0.62f - (0.4f * clamp(_e480, 0f, 1f))) / _e484);
let _e486 = s_2[0u];
param_297 = _e486;
let _e487 = fsStrip_f((&param_295), (&param_296), (&param_297));
let _e488 = q_6[1u];
param_298 = (_e488 - 0.5f);
param_299 = 0.5f;
let _e491 = s_2[1u];
param_300 = _e491;
let _e492 = fsStrip_f((&param_298), (&param_299), (&param_300));
let _e493 = (_e487 * _e492);
let _e496 = given.uOwn[1i];
let _e497 = (_e496 > 0f);
phi_2343_ = _e497;
if !(_e497) {
let _e501 = given.uOwn[4i];
phi_2343_ = (_e501 != 0f);
}
let _e504 = phi_2343_;
phi_4895_ = _e493;
if _e504 {
let _e505 = q_6[0u];
param_301 = _e505;
param_302 = 1f;
let _e506 = s_2[0u];
param_303 = _e506;
let _e507 = fsStrip_f((&param_301), (&param_302), (&param_303));
phi_4895_ = (_e493 * _e507);
}
let _e510 = phi_4895_;
let _e511 = q_6[1u];
param_304 = (_e511 + 0.01f);
param_305 = 0.045f;
let _e513 = s_2[1u];
param_306 = _e513;
let _e514 = fsStrip_f((&param_304), (&param_305), (&param_306));
let _e515 = q_6[0u];
param_307 = _e515;
param_308 = 1f;
let _e516 = s_2[0u];
param_309 = _e516;
let _e517 = fsStrip_f((&param_307), (&param_308), (&param_309));
return max(_e510, (_e514 * _e517));
}
fn fsHoop_f(p_16: ptr<function, vec2<f32>>, at_3: ptr<function, vec3<f32>>, a_4: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>, w_3: ptr<function, f32>) -> f32 {
var q_7: vec3<f32>;
var param_310: vec2<f32>;
var param_311: vec3<f32>;
var param_312: vec3<f32>;
var param_313: vec3<f32>;
var param_314: f32;
var param_315: f32;
var param_316: f32;
let _e418 = (*p_16);
param_310 = _e418;
let _e419 = (*at_3);
param_311 = _e419;
let _e420 = (*a_4);
param_312 = _e420;
let _e421 = (*b_4);
param_313 = _e421;
let _e422 = fsIn_f((&param_310), (&param_311), (&param_312), (&param_313));
q_7 = _e422;
let _e423 = _e422.xy;
let _e425 = max(length(_e423), 0.001f);
let _e428 = fsG;
let _e432 = fsPx;
let _e433 = fsS;
let _e435 = q_7[2u];
param_314 = (_e425 - 1f);
let _e439 = (*w_3);
param_315 = _e439;
param_316 = (length(((_e423 / vec2(_e425)) * _e428)) * (_e432 + (_e433 * _e435)));
let _e440 = fsStrip_f((&param_314), (&param_315), (&param_316));
return _e440;
}
fn fsCards2_f(p_17: ptr<function, vec2<f32>>) -> f32 {
var param_317: vec2<f32>;
var param_318: vec3<f32>;
var param_319: vec3<f32>;
var param_320: vec3<f32>;
var param_321: f32;
var q_8: vec3<f32>;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
var param_324: vec3<f32>;
var param_325: vec3<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: vec2<f32>;
var param_330: vec3<f32>;
var param_331: vec3<f32>;
var param_332: vec3<f32>;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: vec3<f32>;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec2<f32>;
var param_342: vec3<f32>;
var param_343: vec3<f32>;
var param_344: vec3<f32>;
var param_345: f32;
var param_346: vec2<f32>;
var param_347: vec3<f32>;
var param_348: vec3<f32>;
var param_349: vec3<f32>;
var param_350: f32;
var param_351: vec2<f32>;
var param_352: vec3<f32>;
var param_353: vec2<f32>;
var param_354: vec3<f32>;
var phi_4896_: f32;
var phi_4898_: f32;
var phi_4899_: f32;
let _e447 = given.uOwn[1i];
let _e448 = max(_e447, 0f);
let _e450 = max(-(_e447), 0f);
let _e452 = (1f + (0.75f * _e450));
let _e455 = fsNear;
let _e457 = vec3<f32>(mix(-0.38f, -0.2f, _e450), mix(0.07f, 0f, _e450), (0.17f * _e455));
let _e460 = fsNear;
let _e462 = vec3<f32>(mix(0.48f, 0.36f, _e450), mix(-0.25f, -0.1f, _e450), (0.12f * _e460));
let _e464 = fsF1_[0u];
let _e467 = fsF1_[1u];
let _e471 = (vec3<f32>(0.02f, 0.27f, -0.03f) * _e452);
let _e472 = (*p_17);
param_317 = _e472;
param_318 = _e457;
param_319 = (vec3<f32>((0.28f * _e464), 0f, (0.1f * _e467)) * _e452);
param_320 = _e471;
param_321 = 0.075f;
let _e473 = fsHoop_f((&param_317), (&param_318), (&param_319), (&param_320), (&param_321));
let _e474 = fsF1_[0u];
let _e476 = fsF1_[1u];
let _e480 = (*p_17);
param_322 = _e480;
param_323 = _e457;
param_324 = (vec3<f32>((0.28f * _e474), 0f, (0.1f * _e476)) * _e452);
param_325 = _e471;
let _e481 = fsIn_f((&param_322), (&param_323), (&param_324), (&param_325));
q_8 = _e481;
let _e482 = _e481.xy;
let _e484 = max(length(_e482), 0.001f);
let _e487 = fsG;
let _e490 = fsPx;
let _e491 = fsS;
let _e493 = q_8[2u];
let _e496 = (length(((_e482 / vec2(_e484)) * _e487)) * (_e490 + (_e491 * _e493)));
let _e497 = (_e448 > 0f);
phi_4896_ = _e473;
if _e497 {
param_326 = (fract((_e484 * 6f)) - 0.5f);
param_327 = (0.24f * _e448);
param_328 = (_e496 * 6f);
let _e503 = fsStrip_f((&param_326), (&param_327), (&param_328));
phi_4896_ = max(_e473, ((_e503 * (1f - smoothstep(0.9f, (0.9f + _e496), _e484))) * _e448));
}
let _e511 = phi_4896_;
let _e513 = fsF2_[0u];
let _e516 = fsF2_[1u];
let _e521 = (*p_17);
param_329 = _e521;
param_330 = _e457;
param_331 = (vec3<f32>((0.15f * _e513), 0f, (0.1f * _e516)) * _e452);
param_332 = (vec3<f32>(0f, 0.15f, 0.02f) * _e452);
param_333 = 0.1f;
let _e522 = fsHoop_f((&param_329), (&param_330), (&param_331), (&param_332), (&param_333));
let _e527 = fsF3_[0u];
let _e530 = fsF3_[1u];
let _e534 = (vec3<f32>(0f, 0.13f, 0.02f) * _e452);
let _e535 = (*p_17);
param_334 = _e535;
param_335 = _e462;
param_336 = (vec3<f32>((0.13f * _e527), 0f, (0.08f * _e530)) * _e452);
param_337 = _e534;
let _e536 = fsIn_f((&param_334), (&param_335), (&param_336), (&param_337));
q_8 = _e536;
let _e537 = _e536.xy;
let _e539 = max(length(_e537), 0.001f);
let _e542 = fsG;
let _e545 = fsPx;
let _e546 = fsS;
let _e547 = q_8[2u];
let _e550 = (length(((_e537 / vec2(_e539)) * _e542)) * (_e545 + (_e546 * _e547)));
let _e554 = (1f - smoothstep(-(_e550), _e550, (_e539 - 1f)));
phi_4898_ = _e554;
if _e497 {
param_338 = (fract((_e539 * 4f)) - 0.5f);
param_339 = 0.22f;
param_340 = (_e550 * 4f);
let _e559 = fsStrip_f((&param_338), (&param_339), (&param_340));
phi_4898_ = (_e554 * (1f - (_e448 * _e559)));
}
let _e564 = phi_4898_;
let _e565 = max(max(_e511, (_e522 * (1f - _e448))), _e564);
phi_4899_ = _e565;
if (_e450 < 1f) {
let _e567 = (1f + _e448);
let _e568 = fsNear;
let _e572 = (*p_17);
param_341 = _e572;
param_342 = vec3<f32>(0.3f, 0.37f, 0.05f);
param_343 = vec3<f32>(0.3f, 0.04f, 0f);
param_344 = vec3<f32>(0.04f, -0.4f, (0.34f * _e568));
param_345 = (9f * _e567);
let _e573 = fsComb_f((&param_341), (&param_342), (&param_343), (&param_344), (&param_345));
let _e574 = (1f - _e450);
let _e577 = fsNear;
let _e581 = (*p_17);
param_346 = _e581;
param_347 = vec3<f32>(-0.22f, -0.43f, 0.05f);
param_348 = vec3<f32>(-0.22f, -0.02f, 0f);
param_349 = vec3<f32>(0.02f, 0.24f, (0.22f * _e577));
param_350 = (7f * _e567);
let _e582 = fsComb_f((&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
phi_4899_ = max(max(_e565, (_e573 * _e574)), (_e582 * _e574));
}
let _e586 = phi_4899_;
let _e588 = (*p_17);
param_351 = _e588;
param_352 = (_e457 + _e471);
let _e589 = fsThread_f((&param_351), (&param_352));
let _e591 = (*p_17);
param_353 = _e591;
param_354 = (_e462 + _e534);
let _e592 = fsThread_f((&param_353), (&param_354));
return max(_e586, max(_e589, _e592));
}
fn fsCards_f(p_18: ptr<function, vec2<f32>>) -> f32 {
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: vec3<f32>;
var param_358: vec3<f32>;
var param_359: vec3<f32>;
var param_360: f32;
var param_361: vec2<f32>;
var param_362: vec3<f32>;
var param_363: vec3<f32>;
var param_364: vec3<f32>;
var param_365: f32;
var q_9: vec3<f32>;
var param_366: vec2<f32>;
var param_367: vec3<f32>;
var param_368: vec3<f32>;
var param_369: vec3<f32>;
var param_370: vec2<f32>;
var param_371: vec3<f32>;
var param_372: vec3<f32>;
var param_373: vec3<f32>;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: vec3<f32>;
var param_377: vec3<f32>;
var param_378: vec3<f32>;
var param_379: f32;
var param_380: vec2<f32>;
var param_381: vec3<f32>;
var param_382: vec2<f32>;
var param_383: vec3<f32>;
let _e438 = given.uOwn[1i];
if (_e438 != 0f) {
let _e440 = (*p_18);
param_355 = _e440;
let _e441 = fsCards2_f((&param_355));
return _e441;
}
let _e442 = fsNear;
let _e444 = vec3<f32>(-0.38f, 0.07f, (0.17f * _e442));
let _e445 = fsNear;
let _e447 = vec3<f32>(0.48f, -0.25f, (0.12f * _e445));
let _e449 = fsF1_[0u];
let _e452 = fsF1_[1u];
let _e455 = (*p_18);
param_356 = _e455;
param_357 = _e444;
param_358 = vec3<f32>((0.28f * _e449), 0f, (0.1f * _e452));
param_359 = vec3<f32>(0.02f, 0.27f, -0.03f);
param_360 = 0.075f;
let _e456 = fsHoop_f((&param_356), (&param_357), (&param_358), (&param_359), (&param_360));
let _e458 = fsF2_[0u];
let _e461 = fsF2_[1u];
let _e464 = (*p_18);
param_361 = _e464;
param_362 = _e444;
param_363 = vec3<f32>((0.15f * _e458), 0f, (0.1f * _e461));
param_364 = vec3<f32>(0f, 0.15f, 0.02f);
param_365 = 0.1f;
let _e465 = fsHoop_f((&param_361), (&param_362), (&param_363), (&param_364), (&param_365));
let _e468 = fsF3_[0u];
let _e471 = fsF3_[1u];
let _e474 = (*p_18);
param_366 = _e474;
param_367 = _e447;
param_368 = vec3<f32>((0.13f * _e468), 0f, (0.08f * _e471));
param_369 = vec3<f32>(0f, 0.13f, 0.02f);
let _e475 = fsIn_f((&param_366), (&param_367), (&param_368), (&param_369));
q_9 = _e475;
let _e476 = _e475.xy;
let _e478 = max(length(_e476), 0.001f);
let _e481 = fsG;
let _e484 = fsPx;
let _e485 = fsS;
let _e487 = q_9[2u];
let _e490 = (length(((_e476 / vec2(_e478)) * _e481)) * (_e484 + (_e485 * _e487)));
let _e496 = fsNear;
let _e499 = (*p_18);
param_370 = _e499;
param_371 = vec3<f32>(0.3f, 0.37f, 0.05f);
param_372 = vec3<f32>(0.3f, 0.04f, 0f);
param_373 = vec3<f32>(0.04f, -0.4f, (0.34f * _e496));
param_374 = 9f;
let _e500 = fsComb_f((&param_370), (&param_371), (&param_372), (&param_373), (&param_374));
let _e502 = fsNear;
let _e505 = (*p_18);
param_375 = _e505;
param_376 = vec3<f32>(-0.22f, -0.43f, 0.05f);
param_377 = vec3<f32>(-0.22f, -0.02f, 0f);
param_378 = vec3<f32>(0.02f, 0.24f, (0.22f * _e502));
param_379 = 7f;
let _e506 = fsComb_f((&param_375), (&param_376), (&param_377), (&param_378), (&param_379));
let _e509 = (*p_18);
param_380 = _e509;
param_381 = (_e444 + vec3<f32>(0.02f, 0.27f, -0.03f));
let _e510 = fsThread_f((&param_380), (&param_381));
let _e512 = (*p_18);
param_382 = _e512;
param_383 = (_e447 + vec3<f32>(0f, 0.13f, 0.02f));
let _e513 = fsThread_f((&param_382), (&param_383));
return max(max(max(max(max(_e456, _e465), (1f - smoothstep(-(_e490), _e490, (_e478 - 1f)))), _e500), _e506), max(_e510, _e513));
}
fn hash31_f(p_19: ptr<function, vec3<f32>>) -> f32 {
let _e406 = (*p_19);
(*p_19) = fract((_e406 * 0.1031f));
let _e409 = (*p_19);
let _e410 = (*p_19);
let _e414 = (*p_19);
(*p_19) = (_e414 + vec3(dot(_e409, (_e410.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e418 = (*p_19)[0u];
let _e420 = (*p_19)[1u];
let _e423 = (*p_19)[2u];
return fract(((_e418 + _e420) * _e423));
}
fn noise_ff(p_20: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_384: vec3<f32>;
var param_385: vec3<f32>;
var param_386: vec3<f32>;
var param_387: vec3<f32>;
var param_388: vec3<f32>;
var param_389: vec3<f32>;
var param_390: vec3<f32>;
var param_391: vec3<f32>;
let _e415 = (*p_20);
let _e416 = floor(_e415);
let _e417 = (*p_20);
let _e418 = fract(_e417);
f_1 = ((_e418 * _e418) * (vec3<f32>(3f, 3f, 3f) - (_e418 * 2f)));
param_384 = _e416;
let _e423 = hash31_f((&param_384));
param_385 = (_e416 + vec3<f32>(1f, 0f, 0f));
let _e425 = hash31_f((&param_385));
let _e427 = f_1[0u];
param_386 = (_e416 + vec3<f32>(0f, 1f, 0f));
let _e430 = hash31_f((&param_386));
param_387 = (_e416 + vec3<f32>(1f, 1f, 0f));
let _e432 = hash31_f((&param_387));
let _e433 = f_1[0u];
let _e436 = f_1[1u];
param_388 = (_e416 + vec3<f32>(0f, 0f, 1f));
let _e439 = hash31_f((&param_388));
param_389 = (_e416 + vec3<f32>(1f, 0f, 1f));
let _e441 = hash31_f((&param_389));
let _e442 = f_1[0u];
param_390 = (_e416 + vec3<f32>(0f, 1f, 1f));
let _e445 = hash31_f((&param_390));
param_391 = (_e416 + vec3<f32>(1f, 1f, 1f));
let _e447 = hash31_f((&param_391));
let _e448 = f_1[0u];
let _e450 = f_1[1u];
let _e453 = f_1[2u];
return mix(mix(mix(_e423, _e425, _e427), mix(_e430, _e432, _e433), _e436), mix(mix(_e439, _e441, _e442), mix(_e445, _e447, _e448), _e450), _e453);
}
fn fsWall_f(p_21: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_392: vec2<f32>;
var q_10: vec2<f32>;
var param_393: f32;
var param_394: vec2<f32>;
var in: vec2<f32>;
var param_395: vec2<f32>;
var param_396: vec2<f32>;
var param_397: vec2<f32>;
var param_398: vec2<f32>;
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec2<f32>;
var param_402: vec2<f32>;
var q_11: vec2<f32>;
var f_2: vec2<f32>;
var phi_4900_: vec3<f32>;
var phi_4901_: vec3<f32>;
var phi_4902_: vec3<f32>;
fsHill = vec2<f32>(0f, 0f);
fsDeep = 0f;
let _e423 = given.uOwn[5i];
phi_4900_ = vec3<f32>(1f, 1f, 1f);
if (_e423 < 0f) {
let _e426 = (*p_21)[1u];
let _e428 = given.uTime;
let _e431 = (*p_21)[0u];
let _e435 = (_e426 + (0.06f * sin(((_e428 * 0.11f) + _e431))));
let _e436 = (*p_21)[0u];
let _e438 = (*p_21)[0u];
let _e447 = (*p_21)[0u];
let _e451 = ((_e436 + (0.03f * sin((((_e435 * 4f) + (_e438 * 5f)) + (_e428 * 0.09f))))) + ((0.05f * _e435) * sin((_e447 * 3f))));
let _e452 = (_e451 * 29f);
let _e454 = ((_e451 * 12.3f) + 1f);
let _e462 = fsHill;
fsHill = (_e462 + (vec2<f32>(((0.36f * cos(_e452)) + (0.34f * cos(_e454))), 0f) * _e423));
let _e469 = ((0.6f * sin(_e452)) + sin(_e454));
let _e471 = fsDeep;
fsDeep = (_e471 + ((_e423 * -0.04f) * _e469));
let _e475 = (*p_21);
param_392 = (_e475 * vec2<f32>(220f, 60f));
let _e477 = noise_f((&param_392));
phi_4900_ = (vec3<f32>(1f, 1f, 1f) * mix(1f, ((0.78f + (0.13f * _e469)) * (0.97f + (0.06f * _e477))), -(_e423)));
}
let _e484 = phi_4900_;
let _e487 = given.uOwn[6i];
phi_4901_ = _e484;
if (_e487 > 0f) {
let _e489 = (*p_21);
q_10 = (_e489 * vec2<f32>(2.7777777f, 5.882353f));
let _e492 = q_10[1u];
let _e493 = floor(_e492);
param_393 = (_e493 + 3f);
let _e500 = hash11_f((&param_393));
let _e504 = q_10[0u];
q_10[0u] = (_e504 + ((0.5f * (_e493 - (floor((_e493 / 2f)) * 2f))) + (0.24f * _e500)));
let _e506 = q_10[0u];
let _e508 = vec2<f32>(floor(_e506), _e493);
let _e509 = q_10;
let _e511 = (fract(_e509) - vec2<f32>(0.5f, 0.5f));
let _e512 = (*p_21);
let _e515 = ((_e512 * 26f) + (_e508 * 3.7f));
let _e519 = (*p_21);
param_394 = (_e519 * 40f);
let _e521 = noise_f((&param_394));
let _e525 = (((vec2<f32>(0.5f, 0.5f) - abs(_e511)) * vec2<f32>(0.36f, 0.17f)) + vec2((0.005f * (_e521 - 0.5f))));
in = smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.011f, 0.011f), _e525);
param_395 = _e515;
let _e530 = noise_f((&param_395));
let _e531 = (_e515 * 2.7f);
param_396 = _e531;
let _e532 = noise_f((&param_396));
let _e534 = (_e530 + (0.5f * _e532));
param_397 = (_e515 + vec2<f32>(0.3f, 0f));
let _e536 = noise_f((&param_397));
param_398 = (_e531 + vec2<f32>(0.8f, 0f));
let _e538 = noise_f((&param_398));
param_399 = (_e515 + vec2<f32>(0f, 0.3f));
let _e542 = noise_f((&param_399));
param_400 = (_e531 + vec2<f32>(0f, 0.8f));
let _e544 = noise_f((&param_400));
let _e554 = fsHill;
fsHill = (_e554 + (((vec2<f32>((_e534 - (_e536 + (0.5f * _e538))), (_e534 - (_e542 + (0.5f * _e544)))) * 0.8f) - ((smoothstep(vec2<f32>(0.03f, 0.03f), vec2<f32>(0f, 0f), _e525) * sign(_e511)) * 0.5f)) * _e487));
param_401 = (_e508 + vec2<f32>(7f, 7f));
let _e558 = hash21_f((&param_401));
let _e561 = fsDeep;
fsDeep = (_e561 + ((_e487 * 0.06f) * (_e558 - 0.5f)));
let _e564 = in[0u];
let _e567 = in[1u];
param_402 = _e508;
let _e570 = hash21_f((&param_402));
phi_4901_ = (_e484 * mix(1f, (((0.66f + ((0.34f * _e564) * _e567)) * (0.86f + (0.16f * _e570))) * (0.84f + (0.18f * _e534))), _e487));
}
let _e580 = phi_4901_;
phi_4902_ = _e580;
if (_e487 < 0f) {
let _e583 = (*p_21)[0u];
let _e586 = (*p_21)[1u];
q_11 = vec2<f32>((_e583 * 40f), (_e586 * 46.189377f));
let _e590 = q_11[1u];
let _e591 = floor(_e590);
let _e598 = q_11[0u];
q_11[0u] = (_e598 + (0.5f * (_e591 - (floor((_e591 / 2f)) * 2f))));
let _e600 = q_11;
f_2 = (fract(_e600) - vec2<f32>(0.5f, 0.5f));
let _e604 = f_2[1u];
f_2[1u] = (_e604 * 0.866f);
let _e606 = f_2;
let _e607 = length(_e606);
let _e609 = (1f - smoothstep(0.39f, 0.43f, _e607));
let _e617 = fsHill;
fsHill = (_e617 + (((_e606 * _e487) * 1.1f) * _e609));
let _e622 = f_2[0u];
let _e625 = f_2[1u];
let _e636 = -(_e487);
let _e642 = (*p_21);
(*p_21) = (_e642 - (((_e606 * 0.025f) * _e636) * 0.85f));
phi_4902_ = (_e580 * mix(1f, (0.34f + (_e609 * ((((0.12f + (1.15f * sqrt(max((0.1849f - (_e607 * _e607)), 0f)))) - (0.5f * _e622)) + (0.6f * _e625)) + (0.5f * (1f - smoothstep(0.02f, 0.14f, length((_e606 - vec2<f32>(-0.14f, 0.16f))))))))), _e636));
}
let _e645 = phi_4902_;
return _e645;
}
fn fsLamp_f(k_1: ptr<function, i32>, at_4: ptr<function, vec2<f32>>, base: ptr<function, f32>, c_9: ptr<function, vec3<f32>>, lv: ptr<function, f32>) {
let _e411 = given.uLoop;
let _e413 = (*k_1);
let _e416 = ((6.2831855f * _e411) + (f32(_e413) * 1.256f));
let _e419 = given.uOwn[2i];
if (_e419 != 0f) {
let _e425 = (*at_4);
(*at_4) = (_e425 * exp2((_e419 * select(1.7f, 0.9f, (_e419 > 0f)))));
}
let _e427 = (*k_1);
let _e428 = (*at_4);
let _e430 = given.uSpace;
let _e432 = (0.8f + (0.4f * _e430));
let _e440 = given.uTime;
let _e442 = (*k_1);
fsD[_e427] = (((_e428 * _e432) + (vec2<f32>(cos(_e416), sin(_e416)) * 0.05f)) + (sin(((vec2<f32>(0.071f, 0.053f) * _e440) + vec2((f32(_e442) * 2.4f)))) * 0.03f));
let _e451 = (*c_9);
let _e452 = (*c_9);
(*c_9) = (_e452 * _e451);
let _e454 = (*c_9);
let _e457 = (*c_9);
(*c_9) = (_e457 / vec3(max(dot(_e454, vec3<f32>(0.333f, 0.333f, 0.333f)), 0.02f)));
let _e460 = (*c_9);
let _e461 = (*lv);
let _e465 = given.uCue;
let _e467 = (*lv);
(*c_9) = max(mix(vec3<f32>(1f, 1f, 1f), _e460, vec3(((0.55f + (0.4f * _e461)) + ((0.45f * _e465) * (1f - _e467))))), vec3<f32>(0.02f, 0.02f, 0.02f));
let _e474 = (*k_1);
let _e475 = (*c_9);
let _e476 = (*base);
let _e479 = given.uEnergy;
let _e482 = (*lv);
fsC[_e474] = ((_e475 * _e476) * (0.5f + ((0.5f + (0.7f * _e479)) * _e482)));
let _e487 = (*k_1);
let _e488 = (*lv);
let _e496 = given.uTone;
fsPen[_e487] = ((((0.04f - (0.02f * sqrt(_e488))) * (1f - (0.6f * _e465))) * (1.3f - (0.6f * _e496))) * _e432);
let _e502 = (*k_1);
let _e504 = given.uVar;
let _e509 = given.uOwn[4i];
let _e514 = fsPen[_e502];
fsPen[_e502] = (_e514 * (1f + ((3.5f + (3.5f * _e504)) * max(_e509, 0f))));
return;
}
fn fsLamps_f() {
var param_403: i32;
var param_404: vec2<f32>;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: f32;
var param_408: i32;
var param_409: vec2<f32>;
var param_410: f32;
var param_411: vec3<f32>;
var param_412: f32;
var param_413: i32;
var param_414: vec2<f32>;
var param_415: f32;
var param_416: vec3<f32>;
var param_417: f32;
var param_418: i32;
var param_419: vec2<f32>;
var param_420: f32;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: i32;
var param_424: vec2<f32>;
var param_425: f32;
var param_426: vec3<f32>;
var param_427: f32;
var phi_4891_: i32;
let _e431 = given.uDrone;
let _e433 = given.uPad;
let _e436 = given.uTexture;
let _e439 = given.uPhrase;
fsAll = smoothstep(0.75f, 1f, (0.25f * (((_e431 + _e433) + _e436) + _e439)));
let _e444 = given.uHits;
let _e449 = given.uVar;
let _e450 = vec2(_e449);
param_403 = 0i;
param_404 = mix(vec2<f32>(-1.45f, -0.36f), vec2<f32>(-1.25f, -0.1f), _e450);
param_405 = 0.8f;
let _e454 = given.uKind[2i];
param_406 = _e454;
param_407 = _e436;
fsLamp_f((&param_403), (&param_404), (&param_405), (&param_406), (&param_407));
param_408 = 1i;
param_409 = mix(vec2<f32>(-0.75f, -0.27f), vec2<f32>(-0.62f, -0.22f), _e450);
param_410 = 1.05f;
let _e458 = given.uKind[0i];
param_411 = _e458;
param_412 = _e431;
fsLamp_f((&param_408), (&param_409), (&param_410), (&param_411), (&param_412));
let _e460 = fsAll;
param_413 = 2i;
param_414 = (vec2<f32>(0.28f, -0.2f) * ((4f * _e444) * (1f - _e444)));
param_415 = 0.7f;
let _e466 = given.uKind[4i];
param_416 = _e466;
param_417 = clamp((_e444 + (0.5f * _e460)), 0f, 1f);
fsLamp_f((&param_413), (&param_414), (&param_415), (&param_416), (&param_417));
let _e469 = given.uMic;
param_418 = 3i;
param_419 = mix(vec2<f32>(0.55f, 0.52f), vec2<f32>(0.6f, 0.12f), _e450);
param_420 = 0.92f;
let _e475 = given.uKind[1i];
param_421 = _e475;
param_422 = clamp((_e433 + (0.5f * _e469)), 0f, 1f);
fsLamp_f((&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
let _e478 = given.uKeys;
param_423 = 4i;
param_424 = mix(vec2<f32>(0.86f, 1.2f), vec2<f32>(1.1f, 0.48f), _e450);
param_425 = 0.8f;
let _e484 = given.uKind[3i];
param_426 = _e484;
param_427 = clamp((_e439 + (0.5f * _e478)), 0f, 1f);
fsLamp_f((&param_423), (&param_424), (&param_425), (&param_426), (&param_427));
let _e486 = fsC[0i];
let _e488 = fsC[1i];
let _e491 = fsC[2i];
let _e494 = fsC[3i];
let _e497 = fsC[4i];
let _e498 = ((((_e486 + _e488) + _e491) + _e494) + _e497);
phi_4891_ = 0i;
loop {
let _e503 = phi_4891_;
if (_e503 < 5i) {
let _e506 = fsC[_e503];
fsC[_e503] = (_e506 / mix(vec3(dot(_e498, vec3<f32>(0.333f, 0.333f, 0.333f))), _e498, vec3<f32>(0.95f, 0.95f, 0.95f)));
continue;
} else {
break;
}
continuing {
phi_4891_ = (_e503 + 1i);
}
}
return;
}
fn render_f(p_22: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_428: vec2<f32>;
var param_429: vec3<f32>;
var param_430: vec3<f32>;
var an: vec3<f32>;
var param_431: vec2<f32>;
var param_432: vec2<f32>;
var param_433: f32;
var param_434: vec2<f32>;
var param_435: i32;
var param_436: f32;
var param_437: vec2<f32>;
var param_438: vec2<f32>;
var param_439: vec2<f32>;
var param_440: vec2<f32>;
var param_441: vec2<f32>;
var param_442: f32;
var param_443: vec2<f32>;
var param_444: i32;
var param_445: f32;
var param_446: vec2<f32>;
var param_447: vec2<f32>;
var phi_4941_: f32;
var phi_3794_: bool;
var phi_4922_: vec3<f32>;
var phi_4928_: vec3<f32>;
var phi_4911_: i32;
var phi_4065_: bool;
var phi_4956_: f32;
var phi_4913_: f32;
var phi_4912_: i32;
var local_2: f32;
var phi_4952_: f32;
var phi_4925_: vec3<f32>;
var phi_4914_: i32;
var phi_4953_: f32;
var phi_4177_: bool;
var phi_4184_: bool;
var local_3: vec3<f32>;
var phi_4943_: vec3<f32>;
var phi_4944_: vec3<f32>;
var phi_4945_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e429 = given.uRes[1u];
fsPx = (1f / _e429);
let _e432 = given.uLow;
fsNear = (1f - (0.1f * _e432));
fsLamps_f();
let _e435 = (*p_22);
let _e438 = given.uOwn[0i];
fsLeaf = (0.05f * max(_e438, 0f));
let _e443 = given.uOwn[1i];
fsBloom = (0.036f * max(_e443, 0f));
let _e448 = given.uOwn[5i];
phi_4941_ = 0f;
if (_e448 > 0f) {
let _e451 = (*p_22)[1u];
let _e454 = (0.6f / max((0.66f - _e451), 0.12f));
let _e456 = (*p_22)[0u];
let _e462 = (*p_22);
(*p_22) = mix(_e462, vec2<f32>((_e456 * _e454), ((0.72f * (_e454 - 1f)) - 0.08f)), vec2(_e448));
let _e466 = fsPx;
fsPx = (_e466 * mix(1f, _e454, _e448));
phi_4941_ = (_e448 * smoothstep(1f, 4.6f, _e454));
}
let _e471 = phi_4941_;
let _e472 = (*p_22);
param_428 = _e472;
let _e473 = fsWall_f((&param_428));
let _e474 = param_428;
(*p_22) = _e474;
let _e477 = given.uOwn[4i];
if (_e477 < 0f) {
let _e481 = fsPx;
fsPx = (_e481 * (1f - (0.9f * _e477)));
}
let _e485 = given.uOwn[7i];
if (_e485 > 0f) {
let _e488 = given.uVar;
let _e489 = (_e488 < 0.5f);
phi_3794_ = _e489;
if _e489 {
phi_3794_ = (_e438 < 0f);
}
let _e492 = phi_3794_;
let _e495 = (*p_22)[1u];
let _e497 = (*p_22)[1u];
let _e499 = mix((_e495 + 0.5f), (0.6f - _e497), select(1f, 0f, _e492));
let _e501 = given.uTime;
let _e519 = (*p_22)[0u];
let _e526 = (*p_22)[0u];
(*p_22)[0u] = (_e526 - (_e485 * ((((0.75f * ((0.7f + (0.3f * sin((_e501 * 0.31f)))) + (0.2f * sin(((_e501 * 0.53f) + 1f))))) * _e499) * _e499) + ((0.022f * _e499) * sin((((_e499 * 7f) - (_e501 * 1.3f)) + (_e519 * 2f)))))));
}
let _e528 = (_e485 < 0f);
phi_4922_ = _e473;
if _e528 {
let _e529 = (*p_22);
let _e532 = (*p_22)[1u];
let _e535 = given.uTime;
let _e540 = (*p_22)[0u];
let _e547 = ((_e529 * 4.2f) + (vec2<f32>(sin(((_e532 * 9f) + (_e535 * 0.4f))), sin(((_e540 * 8f) - (_e535 * 0.35f)))) * 0.35f));
param_429 = vec3<f32>(_e547.x, _e547.y, (_e535 * 0.22f));
let _e552 = noise_ff((&param_429));
let _e555 = ((_e547.yx * 1.9f) + vec2<f32>(7f, 7f));
param_430 = vec3<f32>(_e555.x, _e555.y, ((_e535 * 0.3f) + 20f));
let _e561 = noise_ff((&param_430));
let _e563 = abs((_e552 - 0.5f));
let _e569 = abs((_e561 - 0.5f));
let _e576 = given.uHigh;
let _e587 = (*p_22)[1u];
let _e591 = (*p_22)[0u];
let _e597 = (*p_22)[0u];
let _e601 = (*p_22)[1u];
let _e610 = (*p_22);
(*p_22) = (_e610 + (vec2<f32>(sin((((_e587 * 13f) + (_e535 * 0.7f)) + (2f * sin((_e591 * 5f))))), sin((((_e597 * 11f) - (_e535 * 0.6f)) + (2f * sin(((_e601 * 6f) + 1f)))))) * (_e485 * -0.028f)));
phi_4922_ = (_e473 * mix(vec3<f32>(1f, 1f, 1f), vec3((0.7f + ((0.4f + (0.2f * _e576)) * ((0.75f * exp((_e563 * -11f))) + (0.6f * exp((_e569 * -8f))))))), vec3(-(_e485))));
}
let _e613 = phi_4922_;
let _e615 = given.uVar;
let _e617 = select(5i, 0i, (_e615 > 0.5f));
let _e618 = (5i - _e617);
if (_e618 > 0i) {
let _e621 = given.uTime;
let _e627 = given.uCue;
an = ((vec3<f32>(0.9f, 0.6f, 0.4f) * sin(((vec3<f32>(0.037f, 0.051f, 0.043f) * _e621) + vec3<f32>(0.6f, 2f, 4f)))) + (vec3<f32>(0.3f, -0.4f, 0.5f) * ((4f * _e627) * (1f - _e627))));
let _e634 = an[0u];
let _e636 = an[0u];
fsF1_ = vec2<f32>(cos(_e634), sin(_e636));
let _e640 = an[1u];
let _e642 = an[1u];
fsF2_ = vec2<f32>(cos(_e640), sin(_e642));
let _e646 = an[2u];
let _e648 = an[2u];
fsF3_ = vec2<f32>(cos(_e646), sin(_e648));
}
phi_4928_ = vec3<f32>(0f, 0f, 0f);
phi_4911_ = 0i;
loop {
let _e652 = phi_4928_;
let _e654 = phi_4911_;
local_7 = _e652;
if (_e654 < _e618) {
let _e657 = fsD[_e654];
fsO = _e657;
let _e659 = fsPen[_e654];
fsS = (_e659 * 0.4f);
let _e661 = (*p_22);
let _e662 = fsO;
let _e663 = fsDeep;
let _e665 = (_e661 + (_e662 * _e663));
let _e666 = (_e438 == 0f);
phi_4065_ = _e666;
if !(_e666) {
phi_4065_ = (abs(_e438) < 0.9f);
}
let _e671 = phi_4065_;
if _e671 {
param_431 = _e665;
let _e672 = fsCards_f((&param_431));
phi_4956_ = _e672;
} else {
phi_4956_ = 0f;
}
let _e674 = phi_4956_;
param_432 = _e665;
param_433 = _e674;
let _e675 = fsHung_f((&param_432), (&param_433));
let _e676 = (*p_22);
param_434 = _e676;
param_435 = _e654;
param_436 = _e675;
let _e677 = fsLight_f((&param_434), (&param_435), (&param_436));
local_4 = (_e652 + _e677);
continue;
} else {
break;
}
continuing {
let _e813 = local_4;
phi_4928_ = _e813;
phi_4911_ = (_e654 + 1i);
}
}
phi_4913_ = 0f;
phi_4912_ = 0i;
loop {
let _e681 = phi_4913_;
let _e683 = phi_4912_;
local_2 = _e681;
local_6 = _e681;
if (_e683 < _e617) {
fsBranch_f();
fsO = vec2<f32>(0f, 1.67f);
param_437 = _e435;
let _e685 = fsBark_f((&param_437));
param_438 = _e685;
let _e686 = fsTip_f((&param_438));
local_5 = _e686;
continue;
} else {
break;
}
continuing {
let _e819 = local_5;
phi_4913_ = _e819;
phi_4912_ = (_e683 + 5i);
}
}
let _e824 = local_6;
phi_4952_ = _e824;
if (_e438 < 0f) {
let _e693 = local_2;
phi_4952_ = (_e693 * (1f - smoothstep(0.3f, 0.9f, -(_e438))));
}
let _e696 = phi_4952_;
let _e827 = local_7;
phi_4925_ = _e827;
phi_4914_ = 0i;
loop {
let _e698 = phi_4925_;
let _e700 = phi_4914_;
local_3 = _e698;
local_9 = _e698;
if (_e700 < _e617) {
let _e703 = fsD[_e700];
fsO = _e703;
let _e705 = fsPen[_e700];
fsS = _e705;
let _e706 = (*p_22);
let _e707 = fsO;
let _e708 = fsDeep;
let _e710 = (_e706 + (_e707 * _e708));
if (_e438 > -0.9f) {
param_439 = _e710;
let _e712 = fsBark_f((&param_439));
param_440 = _e712;
let _e713 = fsTree_f((&param_440));
phi_4953_ = _e713;
} else {
phi_4953_ = 0f;
}
let _e715 = phi_4953_;
param_441 = _e710;
param_442 = _e715;
let _e716 = fsHung_f((&param_441), (&param_442));
let _e717 = (*p_22);
param_443 = _e717;
param_444 = _e700;
param_445 = _e716;
let _e718 = fsLight_f((&param_443), (&param_444), (&param_445));
local_8 = (_e698 + _e718);
continue;
} else {
break;
}
continuing {
let _e829 = local_8;
phi_4925_ = _e829;
phi_4914_ = (_e700 + 1i);
}
}
let _e721 = (_e448 < 0f);
phi_4177_ = _e721;
if !(_e721) {
let _e725 = given.uOwn[6i];
phi_4177_ = (_e725 != 0f);
}
let _e728 = phi_4177_;
phi_4184_ = _e728;
if !(_e728) {
phi_4184_ = _e528;
}
let _e731 = phi_4184_;
let _e837 = local_9;
phi_4943_ = _e837;
if _e731 {
let _e733 = local_3;
phi_4943_ = (_e733 * _e613);
}
let _e736 = phi_4943_;
phi_4944_ = _e736;
if (_e471 > 0f) {
phi_4944_ = (_e736 * (1f - (0.8f * _e471)));
}
let _e742 = phi_4944_;
let _e745 = given.uOwn[3i];
phi_4945_ = _e742;
if (_e745 < 0f) {
let _e749 = given.uKind[0i];
let _e755 = (_e435 - vec2<f32>(-0.1f, 0.1f));
phi_4945_ = (_e742 * mix(vec3<f32>(1f, 1f, 1f), (((vec3<f32>(0.05f, 0.05f, 0.05f) + ((_e749 * 0.85f) * _e749)) + (_e749 * 0.25f)) * (1.7f / (1f + (1.1f * dot(_e755, _e755))))), vec3(-(_e745))));
}
let _e766 = phi_4945_;
let _e767 = (*p_22);
param_446 = (_e767 * 190f);
let _e769 = noise_f((&param_446));
let _e771 = (*p_22);
param_447 = (_e771 * 41f);
let _e773 = noise_f((&param_447));
let _e779 = given.uLevel;
let _e782 = fsAll;
let _e799 = fsAll;
return mix((pow(max(((((_e766 * ((1f + (0.015f * _e779)) + (0.06f * _e782))) + (vec3<f32>(1f, 0.8f, 0.9f) * (0.03f * (1f - (0.75f * abs(_e745)))))) * 0.975f) * (1f + (0.03f * ((0.5f * (_e769 + _e773)) - 0.5f)))), vec3<f32>(0f, 0f, 0f)), vec3(((1.25f + (0.4f * _e779)) + (0.7f * _e799)))) * vec3<f32>(0.99f, 0.985f, 0.965f)), vec3<f32>(0.2f, 0.15f, 0.15f), vec3((_e696 * 0.94f)));
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e406 = (*a_5);
let _e407 = cos(_e406);
let _e408 = (*a_5);
let _e409 = sin(_e408);
return mat2x2<f32>(vec2<f32>(_e407, -(_e409)), vec2<f32>(_e409, _e407));
}
fn worldStand_f(p_23: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_448: f32;
var phi_4968_: f32;
let _e409 = given.uStand[0u];
param_448 = _e409;
let _e410 = rot_f((&param_448));
let _e411 = (*p_23);
(*p_23) = (_e410 * _e411);
let _e415 = given.uBend[0u];
if (_e415 > 1.5f) {
let _e417 = (6.2831855f / _e415);
let _e418 = (*p_23);
let _e419 = length(_e418);
if (_e419 > 0.00001f) {
let _e422 = (*p_23)[1u];
let _e424 = (*p_23)[0u];
phi_4968_ = atan2(_e422, _e424);
} else {
phi_4968_ = 0f;
}
let _e427 = phi_4968_;
let _e434 = abs(((_e427 - (floor((_e427 / _e417)) * _e417)) - (3.1415927f / _e415)));
(*p_23) = (vec2<f32>(cos(_e434), sin(_e434)) * _e419);
}
let _e441 = given.uBend[1u];
let _e443 = (*p_23);
let _e444 = (*p_23);
let _e449 = (*p_23);
(*p_23) = (_e449 * max(0.2f, (1f + ((0.55f * _e441) * dot(_e443, _e444)))));
let _e453 = given.uBend[2u];
let _e456 = (*p_23)[1u];
let _e459 = given.uTime;
let _e463 = (*p_23)[1u];
let _e471 = (*p_23)[0u];
let _e476 = (*p_23)[0u];
let _e485 = (*p_23);
(*p_23) = (_e485 + (vec2<f32>((sin(((_e456 * 9f) + (_e459 * 0.53f))) + (0.6f * sin(((_e463 * 21f) - (_e459 * 0.71f))))), (sin(((_e471 * 8f) - (_e459 * 0.47f))) + (0.6f * sin(((_e476 * 19f) + (_e459 * 0.67f)))))) * (0.02f * _e453)));
let _e487 = (*p_23);
let _e490 = given.uStand[3u];
let _e494 = given.uStand;
return ((_e487 / vec2(_e490)) + _e494.yz);
}
fn main_1() {
var param_449: vec2<f32>;
var param_450: vec2<f32>;
var param_451: vec3<f32>;
var param_452: vec2<f32>;
var param_453: vec3<f32>;
var param_454: f32;
var param_455: vec3<f32>;
var param_456: vec2<f32>;
var phi_4889_: vec2<f32>;
var phi_4890_: vec3<f32>;
let _e414 = gl_FragCoord_1[0u];
let _e417 = given.uRes[1u];
let _e419 = gl_FragCoord_1[1u];
let _e421 = gl_FragCoord_1;
let _e426 = vec4<f32>(_e414, (_e417 - _e419), _e421.z, _e421.w).xy;
let _e428 = given.uRes;
let _e432 = ((_e426 - (_e428 * 0.5f)) / vec2(_e417));
let _e434 = given.uSize;
let _e437 = (_e432 / vec2((0.5f + _e434)));
let _e439 = given.uWorld;
let _e440 = (_e439 > 0.5f);
phi_4889_ = _e437;
if _e440 {
param_449 = _e437;
let _e441 = worldStand_f((&param_449));
phi_4889_ = _e441;
}
let _e443 = phi_4889_;
param_450 = _e443;
let _e444 = render_f((&param_450));
let _e445 = max(_e444, vec3<f32>(0f, 0f, 0f));
phi_4890_ = _e445;
if _e440 {
param_451 = _e445;
param_452 = _e432;
let _e446 = worldColour_f((&param_451), (&param_452));
phi_4890_ = _e446;
}
let _e448 = phi_4890_;
param_453 = _e448;
let _e450 = given.uHue;
param_454 = _e450;
let _e451 = hueShift_f((&param_453), (&param_454));
param_455 = _e451;
let _e452 = grade_f((&param_455));
let _e454 = given.uTime;
param_456 = (_e426 + vec2((fract(_e454) * 91.7f)));
let _e459 = hash21_f((&param_456));
let _e464 = clamp((_e452 + vec3(((_e459 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e464.x, _e464.y, _e464.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
