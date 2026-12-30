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
var<private> swRose: f32;
var<private> swNt: f32;
var<private> swB: f32;
var<private> swA: f32;
var<private> swEa: f32;
var<private> swSnow: f32;
var<private> swSq: f32;
var<private> swTall: f32;
var<private> swOpen: f32;
var<private> swWound: f32;
var<private> swWide: f32;
var<private> swBack: f32;
var<private> swHor: f32;
var<private> swRat: f32;
var<private> swPx: f32;
var<private> swJolt: f32;
var<private> swDim: f32;
var<private> swStride: f32;
var<private> swStir: f32;
var<private> swSun: vec2<f32>;
var<private> swKey: vec3<f32>;
var<private> swAmb: vec3<f32>;
var<private> swLv: f32;
var<private> swX: f32;
var<private> swD: f32;
var<private> swBow: f32;
var<private> swSpin: f32;
var<private> swFl: f32;
var<private> swPull: f32;
var<private> swLift: f32;
var<private> swLean: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e499 = (*p);
(*p) = fract((_e499 * vec2<f32>(105.354f, 406.228f)));
let _e502 = (*p);
let _e503 = (*p);
let _e506 = (*p);
(*p) = (_e506 + vec2(dot(_e502, (_e503 + vec2<f32>(47.04f, 47.04f)))));
let _e510 = (*p)[0u];
let _e512 = (*p)[1u];
return fract((_e510 * _e512));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e499 = (*c);
let _e507 = (*c)[2u];
let _e511 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e499.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e511)) * _e507);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e501 = (*c_1);
let _e506 = (*c_1);
let _e512 = (*c_1)[2u];
let _e514 = (*c_1)[1u];
let _e517 = mix(vec4<f32>(_e501.z, _e501.y, -1f, 0.6666667f), vec4<f32>(_e506.y, _e506.z, 0f, -0.33333334f), vec4(step(_e512, _e514)));
q = _e517;
let _e520 = (*c_1)[0u];
let _e525 = (*c_1)[0u];
let _e530 = q[0u];
let _e531 = (*c_1)[0u];
r = mix(vec4<f32>(_e517.x, _e517.y, _e517.w, _e520), vec4<f32>(_e525, _e517.y, _e517.z, _e517.x), vec4(step(_e530, _e531)));
let _e536 = r[0u];
let _e538 = r[3u];
let _e540 = r[1u];
let _e542 = (_e536 - min(_e538, _e540));
let _e544 = r[2u];
let _e545 = r[3u];
let _e546 = r[1u];
let _e553 = r[0u];
let _e556 = r[0u];
return vec3<f32>(abs((_e544 + ((_e545 - _e546) / ((6f * _e542) + 0.000001f)))), (_e542 / (_e553 + 0.000001f)), _e556);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5403_: bool;
let _e503 = given.uCalm;
let _e504 = (_e503 <= 0f);
phi_5403_ = _e504;
if _e504 {
let _e506 = given.uPull;
phi_5403_ = (_e506 <= 0f);
}
let _e509 = phi_5403_;
if _e509 {
let _e510 = (*c_2);
return _e510;
}
let _e511 = (*c_2);
param = _e511;
let _e512 = gradeToHsv_f((&param));
h = _e512;
let _e514 = given.uArcMid;
let _e516 = given.uArcWide;
let _e518 = h[0u];
let _e526 = h[1u];
let _e529 = h[2u];
param_1 = vec3<f32>(fract((_e514 + (_e516 * sin((6.2831855f * (_e518 - 0.32f)))))), (_e526 * 0.9f), _e529);
let _e531 = gradeToRgb_f((&param_1));
let _e532 = (*c_2);
let _e534 = given.uPull;
(*c_2) = mix(_e532, _e531, vec3(_e534));
let _e537 = (*c_2);
let _e539 = (*c_2);
(*c_2) = mix(_e539, vec3(dot(_e537, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e503));
let _e543 = min(_e503, 0.5f);
let _e544 = (*c_2);
return ((_e544 * (1f - (0.2f * _e543))) + vec3((0.024f * _e543)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e500 = (*turn);
let _e501 = (_e500 * 6.2831855f);
let _e502 = cos(_e501);
let _e503 = (*c_3);
let _e505 = (*c_3);
let _e510 = (*c_3);
return (((_e503 * _e502) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e505) * sin(_e501))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e510)) * (1f - _e502)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e499 = (*c_4);
return dot(_e499, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6645_: f32;
var phi_6646_: vec3<f32>;
var phi_6647_: f32;
let _e503 = (*c_5);
let _e507 = given.uTouch[0u];
(*c_5) = (min(_e503, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e507)));
let _e511 = (*c_5);
let _e514 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e511, vec3((1f + (select(1.1f, 0.7f, (_e514 < 0f)) * _e514)))), vec3<f32>(0f, 0f, 0f));
let _e522 = (*c_5);
param_2 = _e522;
let _e523 = worldLight_f((&param_2));
let _e526 = given.uTouch[3u];
phi_6645_ = _e523;
if (_e526 > 0f) {
let _e528 = (*c_5);
(*c_5) = max((_e528 + vec3((_e526 * (1f - (2f * min(_e523, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e536 = (*c_5);
param_3 = _e536;
let _e537 = worldLight_f((&param_3));
phi_6645_ = _e537;
}
let _e539 = phi_6645_;
let _e541 = given.uToned;
if (_e541 > 0f) {
let _e543 = clamp(_e539, 0f, 1f);
if (_e543 < 0.5f) {
let _e547 = given.uTones[0i];
let _e550 = given.uTones[1i];
phi_6646_ = mix(_e547, _e550, vec3(smoothstep(0f, 0.5f, _e543)));
} else {
let _e556 = given.uTones[1i];
let _e559 = given.uTones[2i];
phi_6646_ = mix(_e556, _e559, vec3(smoothstep(0.5f, 1f, _e543)));
}
let _e564 = phi_6646_;
let _e565 = (*c_5);
(*c_5) = mix(_e565, _e564, vec3(_e541));
}
let _e568 = (*c_5);
param_4 = _e568;
let _e569 = worldLight_f((&param_4));
let _e571 = (*c_5);
let _e574 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e569), _e571, vec3((1f + (select(1.2f, 1f, (_e574 < 0f)) * _e574)))), vec3<f32>(0f, 0f, 0f));
let _e584 = given.uMist[3u];
if (_e584 > 0f) {
let _e587 = (*p_1)[1u];
let _e589 = clamp((0.5f + _e587), 0f, 1f);
let _e591 = given.uMistFrom;
if (_e591 < 0f) {
phi_6647_ = mix(1f, (1f - _e589), -(_e591));
} else {
phi_6647_ = mix(1f, _e589, _e591);
}
let _e598 = phi_6647_;
let _e599 = (*c_5);
let _e601 = given.uMist;
(*c_5) = mix(_e599, _e601.xyz, vec3(clamp((_e584 * mix(1f, (1.4f * _e598), abs(_e591))), 0f, 1f)));
}
let _e610 = (*c_5);
let _e612 = given.uEdge;
let _e613 = (*p_1);
return (_e610 * (1f - (_e612 * smoothstep(0.3f, 1.05f, length((_e613 * vec2<f32>(0.8f, 1.1f)))))));
}
fn swFall_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e501 = (*b);
let _e502 = (*a);
let _e503 = (*x);
return (1f - smoothstep(_e501, _e502, _e503));
}
fn swSin_f(u: ptr<function, f32>) -> f32 {
let _e499 = (*u);
(*u) = (fract((_e499 + 0.5f)) - 0.5f);
let _e503 = (*u);
let _e505 = (*u);
return ((8f * _e503) * (1f - (2f * abs(_e505))));
}
fn swAir_f(p_2: ptr<function, vec2<f32>>, size: ptr<function, f32>, seed: ptr<function, f32>, most: ptr<function, f32>, thin: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var param_5: f32;
var param_6: vec2<f32>;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e511 = (*p_2)[0u];
let _e512 = (*size);
let _e515 = given.uTime;
let _e517 = (*seed);
let _e521 = (*seed);
let _e528 = (*p_2)[1u];
let _e529 = (*p_2)[0u];
let _e531 = (_e515 * 0.05f);
let _e533 = (*seed);
param_5 = (((_e529 * 0.8f) + _e531) + _e533);
let _e535 = swSin_f((&param_5));
let _e539 = (*size);
q_1 = (vec2<f32>((_e511 + ((60f * _e512) * fract((((_e515 * 0.0011f) * (1f + (0.3f * _e517))) + (_e521 * 0.37f))))), (_e528 + (0.02f * _e535))) / vec2(_e539));
let _e542 = (*thin);
let _e549 = q_1[1u];
q_1[1u] = (_e549 + (((1f - _e542) * 60f) * fract((_e515 * 0.0016f))));
let _e551 = q_1;
let _e552 = floor(_e551);
let _e559 = (*seed);
param_6 = ((_e552 - (floor((_e552 / vec2<f32>(60f, 60f))) * vec2<f32>(60f, 60f))) + vec2((_e559 * 13.1f)));
let _e563 = hash21_f((&param_6));
let _e565 = fract((_e563 * 61.7f));
let _e567 = fract((_e563 * 317.3f));
let _e568 = swPx;
let _e569 = (*size);
let _e574 = ((fract(_e551) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e565, _e567) - vec2<f32>(0.5f, 0.5f)) * 0.5f));
param_7 = (_e531 + (_e565 * 9f));
let _e578 = swSin_f((&param_7));
let _e581 = normalize(vec2<f32>((0.5f + _e567), (0.7f * _e578)));
let _e585 = (*thin);
let _e588 = (*thin);
let _e591 = ((_e568 / _e569) + (0.05f * (1f - _e588)));
let _e596 = (*thin);
param_8 = _e591;
param_9 = -(_e591);
param_10 = (length((_e574 - ((_e581 * clamp(dot(_e574, _e581), -0.16f, 0.16f)) * _e585))) - mix((0.02f + (0.07f * _e565)), 0.009f, _e596));
let _e599 = swFall_f((&param_8), (&param_9), (&param_10));
let _e600 = (*most);
return (_e599 * smoothstep(0f, 0.06f, (_e600 - _e563)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e499 = (*n);
return fract((sin((_e499 * 127.1f)) * 43758.547f));
}
fn swEve_f(d: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*d);
let _e501 = (*n_1);
let _e502 = swNt;
return mix(_e500, _e501, vec3(_e502));
}
fn swDay_f(d_1: ptr<function, vec3<f32>>, r_1: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e501 = (*d_1);
let _e502 = (*r_1);
let _e503 = swRose;
let _e506 = (*n_2);
let _e507 = swNt;
return mix(mix(_e501, _e502, vec3(_e503)), _e506, vec3(_e507));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e504 = (*p_3);
let _e505 = floor(_e504);
let _e506 = (*p_3);
let _e507 = fract(_e506);
f = ((_e507 * _e507) * (vec2<f32>(3f, 3f) - (_e507 * 2f)));
param_11 = _e505;
let _e512 = hash21_f((&param_11));
param_12 = (_e505 + vec2<f32>(1f, 0f));
let _e514 = hash21_f((&param_12));
let _e516 = f[0u];
param_13 = (_e505 + vec2<f32>(0f, 1f));
let _e519 = hash21_f((&param_13));
param_14 = (_e505 + vec2<f32>(1f, 1f));
let _e521 = hash21_f((&param_14));
let _e522 = f[0u];
let _e525 = f[1u];
return mix(mix(_e512, _e514, _e516), mix(_e519, _e521, _e522), _e525);
}
fn swPlace_f(p_4: ptr<function, vec2<f32>>, g: ptr<function, vec2<f32>>, z: ptr<function, f32>, base: ptr<function, f32>, sh: ptr<function, f32>, haze: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var bf: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var wq: vec2<f32>;
var wb: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var phi_5610_: vec2<f32>;
var phi_5607_: vec2<f32>;
var phi_5604_: vec2<f32>;
var phi_5601_: vec2<f32>;
var phi_5598_: vec2<f32>;
var phi_5609_: vec2<f32>;
var phi_5606_: vec2<f32>;
var phi_5603_: vec2<f32>;
var phi_5600_: vec2<f32>;
var phi_5597_: vec2<f32>;
var phi_5608_: vec2<f32>;
var phi_5605_: vec2<f32>;
var phi_5602_: vec2<f32>;
var phi_5599_: vec2<f32>;
var phi_5596_: vec2<f32>;
var phi_5615_: vec3<f32>;
var phi_5616_: vec3<f32>;
var phi_5614_: vec3<f32>;
var phi_5611_: vec3<f32>;
var phi_5617_: vec3<f32>;
var phi_5619_: vec3<f32>;
var phi_5620_: vec3<f32>;
var phi_5621_: vec3<f32>;
let _e592 = swB;
let _e593 = (_e592 > 0.5f);
let _e595 = (*p_4)[1u];
let _e596 = (*base);
let _e597 = (_e595 < _e596);
let _e598 = (*p_4)[1u];
let _e599 = swHor;
let _e600 = (_e598 - _e599);
let _e602 = (*p_4)[0u];
let _e603 = (*base);
let _e604 = (*p_4)[1u];
let _e605 = (_e603 - _e604);
let _e606 = swHor;
let _e607 = (*p_4)[1u];
let _e608 = (_e606 - _e607);
let _e611 = exp((_e608 * -11f));
let _e612 = (*p_4)[0u];
let _e613 = (_e612 * 6.25f);
let _e614 = (*p_4)[0u];
param_15 = (_e614 * 3.1f);
let _e616 = swSin_f((&param_15));
let _e618 = (_e605 - (0.003f * _e616));
let _e620 = (_e618 * -6.25f);
if (_e593 && _e597) {
let _e622 = (*g);
let _e623 = (_e622 * 3.4f);
let _e625 = (*g);
let _e626 = (_e625 * 9.5f);
let _e628 = (*g);
phi_5608_ = ((_e628 * 0.9f) + vec2<f32>(2f, 2f));
phi_5605_ = (_e626 - vec2<f32>(0.6f, 0.45f));
phi_5602_ = _e626;
phi_5599_ = (_e623 - vec2<f32>(0.24f, 0.17f));
phi_5596_ = _e623;
} else {
if _e593 {
phi_5609_ = vec2<f32>((_e612 * 56.25f), (_e618 * -56.25f));
phi_5606_ = vec2<f32>((_e612 * 162.5f), (_e618 * -10f));
phi_5603_ = vec2<f32>(((_e612 * 5.625f) + 7f), (_e618 * -7.5000005f));
phi_5600_ = vec2<f32>((_e612 * 37.5f), (_e618 * -13.75f));
phi_5597_ = vec2<f32>((_e612 * 6.875f), (_e618 * -4.375f));
} else {
if _e597 {
let _e647 = (*g);
let _e648 = (_e647 * vec2<f32>(0.7f, 0.45f));
let _e651 = (*g);
let _e652 = (_e651 * vec2<f32>(4f, 2.4f));
let _e655 = (*g)[0u];
let _e658 = given.uTravel;
let _e661 = (*z);
phi_5610_ = vec2<f32>(((_e655 * 0.8f) + (0.077f * _e658)), (_e661 * 2.2f));
phi_5607_ = (_e652 + vec2<f32>(0.2f, -0.4f));
phi_5604_ = _e652;
phi_5601_ = (_e648 + vec2<f32>(3.14f, 2.69f));
phi_5598_ = (_e648 + vec2<f32>(3f, 3f));
} else {
let _e666 = given.uTime;
param_16 = (_e666 * 0.0003f);
let _e668 = swSin_f((&param_16));
let _e671 = (*p_4)[1u];
param_17 = (_e666 * 0.0004f);
let _e676 = swSin_f((&param_17));
let _e679 = (*p_4)[1u];
let _e687 = (*p_4)[1u];
let _e691 = (*p_4)[1u];
let _e694 = (*p_4)[1u];
phi_5610_ = vec2<f32>(((_e602 * 180f) - (60f * _e691)), (_e694 * 110f));
phi_5607_ = vec2<f32>(((_e602 * 260f) + (30f * _e600)), (_e687 * 60f));
phi_5604_ = vec2<f32>((_e602 * 44f), 1f);
phi_5601_ = vec2<f32>(((_e602 * 4f) - (3f * _e676)), (_e679 * 22f));
phi_5598_ = vec2<f32>(((_e602 * 1.6f) + (3f * _e668)), (_e671 * 9f));
}
let _e698 = phi_5610_;
let _e700 = phi_5607_;
let _e702 = phi_5604_;
let _e704 = phi_5601_;
let _e706 = phi_5598_;
phi_5609_ = _e698;
phi_5606_ = _e700;
phi_5603_ = _e702;
phi_5600_ = _e704;
phi_5597_ = _e706;
}
let _e708 = phi_5609_;
let _e710 = phi_5606_;
let _e712 = phi_5603_;
let _e714 = phi_5600_;
let _e716 = phi_5597_;
phi_5608_ = _e708;
phi_5605_ = _e710;
phi_5602_ = _e712;
phi_5599_ = _e714;
phi_5596_ = _e716;
}
let _e718 = phi_5608_;
let _e720 = phi_5605_;
let _e722 = phi_5602_;
let _e724 = phi_5599_;
let _e726 = phi_5596_;
param_18 = _e726;
let _e727 = noise_f((&param_18));
param_19 = _e724;
let _e728 = noise_f((&param_19));
param_20 = _e722;
let _e729 = noise_f((&param_20));
param_21 = _e720;
let _e730 = noise_f((&param_21));
param_22 = _e718;
let _e731 = noise_f((&param_22));
param_23 = vec3<f32>(1f, 1f, 1f);
param_24 = vec3<f32>(1.05f, 0.8f, 0.66f);
param_25 = vec3<f32>(0.2f, 0.26f, 0.4f);
let _e732 = swDay_f((&param_23), (&param_24), (&param_25));
if _e597 {
if _e593 {
let _e746 = swSnow;
let _e756 = swEa;
let _e758 = mix(mix(vec3<f32>(0.9f, 0.885f, 0.86f), vec3<f32>(0.47f, 0.38f, 0.3f), vec3(((smoothstep(0.5f, 0.75f, ((0.75f * _e731) + (0.7f * ((0.5f - (0.6f * _e727)) - (0.4f * _e729))))) * 0.85f) * (1f - _e746)))), (vec3<f32>(0.72f, 0.56f, 0.32f) * ((0.6f + (0.5f * _e729)) + (0.3f * _e727))), vec3(_e756));
param_26 = vec3<f32>(0.55f, 0.62f, 0.74f);
param_27 = vec3<f32>(0.5f, 0.42f, 0.6f);
param_28 = vec3<f32>(0.06f, 0.085f, 0.15f);
let _e759 = swDay_f((&param_26), (&param_27), (&param_28));
let _e760 = (_e758 * _e759);
let _e767 = (*sh);
phi_5615_ = mix(mix(_e760, (_e758 * _e732), vec3(clamp((0.75f + (((1.6f * (_e727 - _e728)) + _e729) - _e730)), 0f, 1f))), (_e760 * 0.95f), vec3((0.85f * _e767)));
} else {
let _e773 = (1f - _e611);
let _e780 = swHor;
let _e781 = (*p_4)[1u];
let _e783 = swBack;
let _e784 = ((_e780 - _e781) / _e783);
let _e785 = swWide;
let _e794 = (((((_e602 / _e785) - 0.64f) + (2.55f * _e784)) - (_e784 * _e784)) / ((_e784 * 0.3f) + 0.001f));
let _e798 = ((2.6f / max(_e784, 0.02f)) + (0.25f * _e794));
let _e811 = vec2<f32>(((((_e794 - select(0.45f, -0.45f, (fract((_e798 * 0.5f)) < 0.5f))) + (0.3f * _e729)) - 0.15f) * 2.4f), ((fract(_e798) - 0.5f) * 2.6f));
param_29 = 0.62f;
param_30 = 0.5f;
param_31 = _e784;
let _e813 = swFall_f((&param_29), (&param_30), (&param_31));
let _e815 = dot(_e811, _e811);
let _e828 = ((((1.2f * (_e727 - _e728)) * _e773) + ((0.18f * (_e729 - _e730)) * smoothstep(0.1f, 0.35f, _e605))) - ((smoothstep(0.03f, 0.1f, _e784) * _e813) * ((0.55f * exp((_e815 * -2.5f))) + ((0.22f * exp((-(_e794) * _e794))) * (_e729 - 0.5f)))));
let _e830 = swSun[0u];
let _e832 = (*z);
let _e846 = (((smoothstep(0.1f, 0.4f, abs((fract(((((_e602 - _e830) * _e832) * 1.7f) + (0.3f * _e727))) - 0.5f))) * (0.4f + (0.9f * _e729))) * _e773) + (0.5f * _e611));
param_32 = vec3<f32>(0.91f, 0.905f, 0.895f);
param_33 = vec3<f32>(0.98f, 0.78f, 0.62f);
param_34 = vec3<f32>(0.36f, 0.45f, 0.6f);
let _e847 = swDay_f((&param_32), (&param_33), (&param_34));
param_35 = vec3<f32>(0.82f, 0.65f, 0.36f);
param_36 = vec3<f32>(0.3f, 0.27f, 0.22f);
let _e848 = swEve_f((&param_35), (&param_36));
let _e852 = swEa;
let _e854 = mix(_e847, (_e848 * (0.55f + (0.6f * _e846))), vec3(_e852));
param_37 = vec3<f32>(0.5f, 0.62f, 0.8f);
param_38 = vec3<f32>(0.45f, 0.4f, 0.62f);
param_39 = vec3<f32>(0.07f, 0.11f, 0.2f);
let _e855 = swDay_f((&param_37), (&param_38), (&param_39));
param_40 = vec3<f32>(0.36f, 0.26f, 0.2f);
param_41 = vec3<f32>(0.05f, 0.05f, 0.07f);
let _e856 = swEve_f((&param_40), (&param_41));
let _e860 = swEa;
let _e862 = mix(_e855, (_e856 * (0.7f + (0.5f * _e846))), vec3(_e860));
let _e865 = clamp((0.62f + (0.75f * _e828)), 0f, 1f);
let _e866 = (*p_4);
let _e867 = swSun[0u];
let _e868 = swHor;
let _e872 = length(((_e866 - vec2<f32>(_e867, _e868)) * vec2<f32>(1.3f, 0.8f)));
let _e881 = (*sh);
param_42 = vec3<f32>(0.1f, 0.085f, 0.05f);
param_43 = vec3<f32>(0.06f, 0.08f, 0.12f);
let _e885 = swEve_f((&param_42), (&param_43));
let _e887 = (*sh);
let _e890 = swEa;
let _e900 = given.uHigh;
let _e904 = swEa;
let _e907 = (*sh);
let _e913 = (*haze);
let _e915 = given.uSpace;
phi_5615_ = mix(mix((mix(mix(_e862, _e854, vec3(_e865)), (_e862 * (0.94f + (0.12f * _e828))), vec3((_e881 * 0.88f))) + ((((_e885 * exp((_e872 * -2.6f))) * (1f - _e887)) * (1f - (0.5f * _e890))) * _e865)), (_e854 * 1.03f), vec3(((((0.4f * smoothstep(0.55f, 0.9f, _e731)) * (0.35f + (0.5f * _e900))) * (1f - _e904)) * (1f - (0.7f * _e907))))), _e913, vec3(((0.65f + (0.2f * _e915)) * _e611)));
}
let _e922 = phi_5615_;
phi_5614_ = _e922;
} else {
if _e593 {
let _e925 = ((0.6f * _e727) + (0.4f * _e728));
let _e926 = swPx;
let _e927 = (_e926 * 6.25f);
param_44 = 0.75f;
param_45 = 0f;
param_46 = (_e620 + (0.6f * (_e925 - 0.5f)));
let _e934 = swFall_f((&param_44), (&param_45), (&param_46));
let _e939 = (_e618 * -50f);
bf = abs((fract(vec2<f32>(((_e612 * 18.75f) + (0.5f * floor(_e939))), _e939)) - vec2<f32>(0.5f, 0.5f)));
let _e948 = bf[1u];
let _e950 = bf[0u];
let _e970 = (_e926 * -6.25f);
param_47 = _e927;
param_48 = _e970;
param_49 = min(((abs((fract(((_e612 * 2.25f) + 0.28f)) - 0.5f)) * 2.7777777f) - 0.12f), (abs((_e620 - 1.75f)) - 0.09f));
let _e974 = swFall_f((&param_47), (&param_48), (&param_49));
param_50 = _e927;
param_51 = _e970;
param_52 = max((abs((_e613 + 1.05f)) - 0.62f), (_e620 - 1.3f));
let _e988 = swFall_f((&param_50), (&param_51), (&param_52));
let _e994 = abs(vec2<f32>((_e613 - 3.4f), (_e620 - 1.12f)));
wq = _e994;
wb = abs((_e994 - vec2<f32>(0.15f, 0.12f)));
let _e998 = wq[0u];
let _e1001 = wq[1u];
param_53 = _e927;
param_54 = _e970;
param_55 = max((_e998 - 0.34f), (_e1001 - 0.26f));
let _e1004 = swFall_f((&param_53), (&param_54), (&param_55));
param_56 = 0.15f;
param_57 = 0.12f;
let _e1006 = wb[0u];
param_58 = _e1006;
let _e1007 = swFall_f((&param_56), (&param_57), (&param_58));
param_59 = 0.12f;
param_60 = 0.095f;
let _e1009 = wb[1u];
param_61 = _e1009;
let _e1010 = swFall_f((&param_59), (&param_60), (&param_61));
let _e1013 = given.uKeys;
let _e1016 = swNt;
let _e1027 = swNt;
let _e1032 = (*p_4)[1u];
let _e1037 = given.uOwn[4i];
param_62 = (_e602 * 0.63f);
let _e1042 = swSin_f((&param_62));
let _e1047 = ((_e1032 - (((0.405f + (0.03f * _e602)) + (0.25f * max(_e1037, -0.35f))) - (0.012f * _e1042))) + (0.005f * _e730));
let _e1063 = swEa;
let _e1067 = swPx;
let _e1069 = swPx;
phi_5616_ = mix(((mix(mix(mix(mix(mix((vec3<f32>(0.79f, 0.755f, 0.69f) * (0.8f + (0.3f * _e925))), vec3<f32>(0.52f, 0.43f, 0.34f), vec3((0.75f * _e934))), (vec3<f32>(0.5f, 0.26f, 0.18f) * (1f - (0.4f * smoothstep(0.38f, 0.46f, max(_e948, _e950))))), vec3((0.85f * smoothstep(0.82f, 0.86f, (_e729 + (0.12f * _e731)))))), (vec3<f32>(0.2f, 0.16f, 0.13f) * (0.6f + (0.8f * _e730))), vec3(_e974)), (vec3<f32>(0.085f, 0.075f, 0.07f) * (0.6f + (0.7f * _e730))), vec3(_e988)), mix(vec3<f32>(0.17f, 0.12f, 0.09f), mix(vec3<f32>(0.16f, 0.17f, 0.19f), vec3<f32>(0.95f, 0.6f, 0.25f), vec3(clamp(((0.2f + (0.7f * _e1013)) + (0.7f * _e1016)), 0f, 1f))), vec3((_e1007 * _e1010))), vec3(_e1004)) * mix(_e732, vec3<f32>(1f, 1f, 1f), vec3(((0.6f * _e1004) * _e1027)))) * (1f - (0.45f * smoothstep(-0.1f, 0f, _e1047)))), mix(((mix(vec3<f32>(0.6f, 0.68f, 0.8f), vec3<f32>(0.92f, 0.92f, 0.91f), vec3(smoothstep(0f, 0.04f, _e1047))) * _e732) * (0.9f + (0.1f * _e727))), ((vec3<f32>(0.6f, 0.45f, 0.25f) * (0.6f + (0.6f * _e730))) * _e732), vec3((0.85f * _e1063))), vec3(smoothstep(-(_e1067), _e1069, _e1047)));
} else {
let _e1073 = (*p_4);
let _e1075 = swSun[0u];
let _e1076 = swHor;
let _e1078 = swSun[1u];
let _e1082 = length((_e1073 - vec2<f32>(_e1075, (_e1076 + _e1078))));
let _e1083 = (*p_4)[1u];
let _e1084 = (*base);
let _e1085 = (_e1083 - _e1084);
let _e1092 = swRose;
let _e1098 = swNt;
param_63 = vec3<f32>(1f, 0.97f, 0.9f);
param_64 = vec3<f32>(1f, 0.8f, 0.5f);
param_65 = vec3<f32>(0.8f, 0.88f, 1f);
let _e1110 = swDay_f((&param_63), (&param_64), (&param_65));
let _e1117 = given.uMic;
let _e1124 = swNt;
let _e1128 = swSnow;
param_66 = 0.034f;
param_67 = 0.03f;
param_68 = _e1082;
let _e1134 = swFall_f((&param_66), (&param_67), (&param_68));
let _e1135 = swSnow;
let _e1142 = ((_e602 + 0.07f) * 13f);
let _e1146 = abs((fract(_e1142) - 0.5f));
param_69 = (floor(_e1142) + 2f);
let _e1148 = hash11_f((&param_69));
param_70 = 0.52f;
param_71 = 0.34f;
param_72 = abs((_e602 + 0.36f));
let _e1161 = swFall_f((&param_70), (&param_71), (&param_72));
let _e1163 = (*haze);
param_73 = vec3<f32>(0.47f, 0.52f, 0.6f);
param_74 = vec3<f32>(0.1f, 0.13f, 0.2f);
let _e1164 = swEve_f((&param_73), (&param_74));
let _e1166 = swPx;
let _e1169 = swPx;
param_75 = _e1169;
param_76 = -(_e1166);
param_77 = (_e1085 - ((((0.016f + (0.026f * _e1148)) + (0.05f * (0.5f - max(_e1146, 0.12f)))) * step(_e1146, (0.36f + (0.14f * _e1148)))) * _e1161));
let _e1170 = swFall_f((&param_75), (&param_76), (&param_77));
param_78 = -0.6f;
param_79 = -0.75f;
param_80 = _e602;
let _e1174 = swFall_f((&param_78), (&param_79), (&param_80));
let _e1176 = (smoothstep(0.26f, 0.34f, _e602) + (_e1174 * 0.8f));
let _e1180 = (((0.024f + (0.04f * _e729)) * _e1176) + 0.001f);
param_81 = _e1180;
param_82 = (_e1180 * 0.75f);
param_83 = _e1085;
let _e1182 = swFall_f((&param_81), (&param_82), (&param_83));
let _e1195 = (*haze);
param_84 = vec3<f32>(0.24f, 0.2f, 0.2f);
param_85 = vec3<f32>(0.04f, 0.04f, 0.06f);
let _e1196 = swEve_f((&param_84), (&param_85));
phi_5616_ = mix(mix(mix(mix((mix(mix(mix(vec3<f32>(0.84f, 0.85f, 0.855f), vec3<f32>(0.6f, 0.685f, 0.77f), vec3(smoothstep(-0.02f, 0.5f, _e600))), mix(vec3<f32>(0.93f, 0.62f, 0.42f), vec3<f32>(0.42f, 0.36f, 0.56f), vec3(smoothstep(0f, 0.42f, _e600))), vec3(_e1092)), mix(vec3<f32>(0.2f, 0.27f, 0.38f), vec3<f32>(0.03f, 0.055f, 0.12f), vec3(smoothstep(0f, 0.4f, _e600))), vec3(_e1098)) * (1f + ((0.1f * (((0.6f * _e727) + (0.4f * _e728)) - 0.5f)) * smoothstep(0f, 0.2f, _e600)))), (_e1110 * 0.97f), vec3(((((0.65f * exp((_e1082 * -4.2f))) + ((0.5f + (0.3f * _e1117)) * exp((_e1082 * -15f)))) * (1f - (0.6f * _e1124))) * (1f - (0.6f * _e1128))))), _e1110, vec3((_e1134 * (1f - (0.8f * _e1135))))), mix(_e1163, _e1164, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e1170)), mix(_e1195, _e1196, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((_e1182 * smoothstep(0.25f, 0.65f, (((0.6f * _e730) + (0.4f * _e731)) + (0.5f * (1f - (_e1085 / _e1180)))))) * clamp((_e1176 * 2f), 0f, 1f))));
}
let _e1201 = phi_5616_;
phi_5614_ = _e1201;
}
let _e1203 = phi_5614_;
let _e1206 = given.uOwn[7i];
phi_5619_ = _e1203;
if ((_e1206 < 0f) && _e597) {
if _e593 {
phi_5611_ = (vec3<f32>(0.42f, 0.45f, 0.45f) * _e732);
} else {
param_86 = vec3<f32>(0.5f, 0.6f, 0.68f);
param_87 = vec3<f32>(0.4f, 0.35f, 0.55f);
param_88 = vec3<f32>(0.03f, 0.055f, 0.12f);
let _e1210 = swDay_f((&param_86), (&param_87), (&param_88));
let _e1211 = (*haze);
phi_5611_ = mix(_e1210, _e1211, vec3(((0.8f * _e611) * _e611)));
}
let _e1217 = phi_5611_;
let _e1218 = (*haze);
let _e1228 = swSun[0u];
let _e1236 = (((_e602 - _e1228) * (7f - (9f * min(_e605, 0.5f)))) + (0.5f * (_e730 - 0.5f)));
param_89 = vec3<f32>(1f, 0.95f, 0.85f);
param_90 = vec3<f32>(1f, 0.65f, 0.35f);
param_91 = vec3<f32>(0.5f, 0.6f, 0.8f);
let _e1237 = swDay_f((&param_89), (&param_90), (&param_91));
let _e1245 = swB;
let _e1253 = given.uHigh;
let _e1257 = (((mix(_e1218, _e1217, vec3(clamp((_e605 * select(2.2f, 1.9f, _e593)), 0f, 1f))) * (0.94f + (0.1f * _e729))) + ((((_e1237 * exp((-(_e1236) * _e1236))) * smoothstep(0.45f, 0.75f, _e730)) * 0.5f) * (1f - (0.5f * _e1245)))) - vec3(((0.1f * smoothstep(0.55f, 0.8f, _e731)) * (0.5f + _e1253))));
phi_5617_ = _e1257;
if _e593 {
let _e1258 = (*haze);
let _e1259 = (*p_4)[0u];
param_92 = vec2<f32>((_e1259 * 9f), 3f);
let _e1262 = noise_f((&param_92));
phi_5617_ = mix(_e1257, (_e1258 * (0.35f + (0.55f * _e1262))), vec3((0.7f * exp((_e605 * -14f)))));
}
let _e1273 = phi_5617_;
phi_5619_ = mix(_e1203, _e1273, vec3(clamp((1.15f * max(-(_e1206), 0f)), 0f, 1f)));
}
let _e1281 = phi_5619_;
phi_5621_ = _e1281;
if (_e1206 > 0f) {
let _e1285 = given.uKind[4i];
let _e1286 = (_e1285 * _e1285);
let _e1287 = (*p_4);
let _e1289 = ((_e1287 - vec2<f32>(0.1f, 0.05f)) * vec2<f32>(0.8f, 1f));
let _e1290 = dot(_e1289, _e1289);
let _e1297 = (*p_4);
param_93 = (_e1297 * vec2<f32>(60f, 190f));
let _e1299 = noise_f((&param_93));
let _e1307 = (*p_4)[1u];
let _e1308 = (*base);
param_94 = 0.05f;
param_95 = -0.12f;
param_96 = (_e1307 - _e1308);
let _e1310 = swFall_f((&param_94), (&param_95), (&param_96));
param_97 = vec3<f32>(1f, 1f, 1f);
param_98 = vec3<f32>(1.1f, 0.8f, 0.62f);
param_99 = vec3<f32>(0.24f, 0.3f, 0.42f);
let _e1313 = swDay_f((&param_97), (&param_98), (&param_99));
let _e1314 = (mix(((_e1286 * (0.62f + (0.5f * exp((_e1290 * -3f))))) * (0.93f + (0.14f * _e1299))), ((_e1286 * 0.8f) * (0.92f + (0.16f * _e729))), vec3(_e1310)) * _e1313);
phi_5620_ = _e1314;
if _e597 {
let _e1315 = (*sh);
phi_5620_ = (_e1314 * (1f - (0.6f * _e1315)));
}
let _e1320 = phi_5620_;
phi_5621_ = mix(_e1281, _e1320, vec3(_e1206));
}
let _e1324 = phi_5621_;
return _e1324;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_308_: bool;
var phi_315_: bool;
var phi_322_: bool;
let _e500 = (*uv)[0u];
let _e501 = (_e500 < 0f);
phi_308_ = _e501;
if !(_e501) {
let _e503 = (*uv)[0u];
phi_308_ = (_e503 > 1f);
}
let _e506 = phi_308_;
phi_315_ = _e506;
if !(_e506) {
let _e509 = (*uv)[1u];
phi_315_ = (_e509 < 0f);
}
let _e512 = phi_315_;
phi_322_ = _e512;
if !(_e512) {
let _e515 = (*uv)[1u];
phi_322_ = (_e515 > 1f);
}
let _e518 = phi_322_;
if _e518 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e519 = (*uv);
let _e520 = textureSample(uMapT, uMapS, _e519);
return _e520;
}
fn swStraw_f(h_1: ptr<function, f32>) -> vec3<f32> {
let _e499 = (*h_1);
let _e502 = (*h_1);
let _e505 = (*h_1);
let _e510 = given.uOwn[1i];
return mix(mix(mix(vec3<f32>(0.5f, 0.31f, 0.12f), vec3<f32>(0.97f, 0.75f, 0.41f), vec3(_e499)), mix(vec3<f32>(0.16f, 0.24f, 0.09f), vec3<f32>(0.6f, 0.68f, 0.36f), vec3(_e502)), vec3((0.95f * clamp(-(_e510), 0f, 1f)))), mix(vec3<f32>(0.17f, 0.08f, 0.07f), vec3<f32>(0.6f, 0.28f, 0.2f), vec3(_e505)), vec3((0.95f * clamp(_e510, 0f, 1f))));
}
fn swRag_f(h_2: ptr<function, f32>, g_1: ptr<function, f32>) -> vec3<f32> {
var phi_5593_: vec3<f32>;
var phi_5594_: vec3<f32>;
let _e500 = (*h_2);
if (_e500 < 0.3f) {
phi_5594_ = vec3<f32>(0.56f, 0.2f, 0.08f);
} else {
let _e502 = (*h_2);
if (_e502 < 0.52f) {
phi_5593_ = vec3<f32>(0.055f, 0.05f, 0.055f);
} else {
let _e504 = (*h_2);
phi_5593_ = select(vec3<f32>(0.68f, 0.07f, 0.06f), vec3<f32>(0.86f, 0.79f, 0.64f), vec3((_e504 < 0.78f)));
}
let _e509 = phi_5593_;
phi_5594_ = _e509;
}
let _e511 = phi_5594_;
let _e512 = (*h_2);
let _e518 = given.uOwn[1i];
let _e524 = (*h_2);
let _e536 = (*g_1);
return (mix(mix(_e511, (vec3<f32>(0.9f, 0.86f, 0.76f) * (0.75f + (0.25f * _e512))), vec3((0.92f * clamp(-(_e518), 0f, 1f)))), (vec3<f32>(0.36f, 0.36f, 0.36f) + (cos(((vec3((_e524 * 2f)) + vec3<f32>(0f, 0.33f, 0.6f)) * 6.2831855f)) * 0.28f)), vec3((0.92f * clamp(_e518, 0f, 1f)))) * (0.8f + (0.35f * _e536)));
}
fn swFeet_f(q_2: ptr<function, vec2<f32>>, px: ptr<function, f32>, st: ptr<function, f32>) -> f32 {
var c_6: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var phi_5595_: f32;
let _e506 = (*q_2)[0u];
let _e508 = select(1f, -1f, (_e506 < 0f));
let _e509 = (*q_2);
let _e511 = (*st);
let _e514 = swA;
c_6 = ((_e509 - vec2<f32>((0.055f * _e508), (0.03f + (max(0f, (_e508 * _e511)) * _e514)))) * vec2<f32>(23.809525f, 20f));
let _e521 = c_6[1u];
if (_e521 > 0f) {
let _e523 = c_6[1u];
let _e524 = swB;
phi_5595_ = (_e523 * mix(0.4f, 0.15f, _e524));
} else {
let _e527 = c_6[1u];
phi_5595_ = _e527;
}
let _e529 = phi_5595_;
c_6[1u] = _e529;
let _e530 = (*px);
let _e532 = (*px);
let _e535 = c_6;
param_100 = (_e530 * 25f);
param_101 = (_e532 * -25f);
param_102 = (length(_e535) - 1f);
let _e538 = swFall_f((&param_100), (&param_101), (&param_102));
return _e538;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e499 = (*x_1);
let _e501 = (clamp(_e499, 0f, 1f) * 15f);
let _e503 = i32(floor(_e501));
let _e506 = given.uBands[_e503];
let _e511 = given.uBands[min((_e503 + 1i), 15i)];
return mix(_e506, _e511, fract(_e501));
}
fn swProf_f(y: ptr<function, f32>) -> f32 {
let _e499 = (*y);
let _e501 = ((_e499 - 0.79f) * 13f);
let _e502 = (*y);
let _e503 = (*y);
let _e504 = (_e502 * _e503);
let _e505 = (_e504 * _e504);
let _e506 = (*y);
let _e517 = swSq;
let _e520 = swTall;
return ((((0.195f - (0.03f * _e506)) - ((0.16f * _e505) * _e505)) - (0.024f * max((1f - (_e501 * _e501)), 0f))) * ((1f + (0.5f * _e517)) - (0.34f * _e520)));
}
fn swOwn_f(p_5: ptr<function, vec2<f32>>, f_1: ptr<function, f32>) -> vec2<f32> {
var q_3: vec2<f32>;
var param_103: f32;
let _e502 = (*p_5);
let _e503 = swX;
let _e504 = swHor;
let _e505 = swD;
let _e509 = swD;
let _e510 = swRat;
q_3 = ((_e502 - vec2<f32>(_e503, (_e504 - _e505))) / vec2((_e509 * _e510)));
let _e514 = swBow;
let _e516 = swA;
let _e519 = swSq;
let _e522 = swTall;
let _e526 = q_3[1u];
q_3[1u] = (_e526 / (((1f - ((0.14f * _e514) * _e516)) - (0.2f * _e519)) + (0.14f * _e522)));
let _e528 = swLean;
let _e529 = q_3[1u];
let _e531 = q_3[1u];
let _e536 = q_3[0u];
q_3[0u] = (_e536 - ((_e528 * _e529) * (0.6f + (0.8f * _e531))));
let _e539 = given.uTime;
let _e541 = (*f_1);
param_103 = ((_e539 * 0.143f) + (_e541 * 0.16f));
let _e544 = swSin_f((&param_103));
let _e546 = q_3[1u];
let _e548 = swLift;
let _e550 = q_3[1u];
q_3[1u] = (_e550 - (((0.004f * _e544) * _e546) + _e548));
let _e552 = q_3;
return _e552;
}
fn swWalker_f(i: ptr<function, i32>) {
var w: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var phi_5574_: vec2<f32>;
var phi_5575_: vec2<f32>;
var phi_5576_: vec2<f32>;
var phi_5577_: vec2<f32>;
var phi_5578_: vec2<f32>;
var phi_5579_: vec2<f32>;
var phi_5581_: vec2<f32>;
var phi_5580_: vec2<f32>;
var phi_5582_: vec2<f32>;
var phi_5583_: f32;
var phi_5584_: f32;
var phi_5585_: f32;
var phi_5586_: f32;
var phi_5587_: f32;
var phi_5588_: f32;
var phi_5592_: f32;
var phi_5589_: f32;
var phi_5590_: f32;
var phi_5591_: f32;
let _e505 = (*i);
if (_e505 == 0i) {
phi_5576_ = vec2<f32>(-0.47f, 0.56f);
} else {
let _e507 = (*i);
if (_e507 == 1i) {
phi_5575_ = vec2<f32>(-0.04f, 0.29f);
} else {
let _e509 = (*i);
if (_e509 == 2i) {
phi_5574_ = vec2<f32>(0.27f, 0.155f);
} else {
let _e511 = (*i);
phi_5574_ = select(vec2<f32>(0.58f, 0.024f), vec2<f32>(0.45f, 0.085f), vec2((_e511 == 3i)));
}
let _e516 = phi_5574_;
phi_5575_ = _e516;
}
let _e518 = phi_5575_;
phi_5576_ = _e518;
}
let _e520 = phi_5576_;
w = _e520;
let _e521 = (*i);
if (_e521 == 0i) {
phi_5579_ = vec2<f32>(0.33f, 0.5f);
} else {
let _e523 = (*i);
if (_e523 == 1i) {
phi_5578_ = vec2<f32>(-0.36f, 0.39f);
} else {
let _e525 = (*i);
if (_e525 == 2i) {
phi_5577_ = vec2<f32>(0.02f, 0.27f);
} else {
let _e527 = (*i);
phi_5577_ = select(vec2<f32>(0.68f, 0.165f), vec2<f32>(-0.74f, 0.2f), vec2((_e527 == 3i)));
}
let _e532 = phi_5577_;
phi_5578_ = _e532;
}
let _e534 = phi_5578_;
phi_5579_ = _e534;
}
let _e536 = phi_5579_;
let _e537 = w;
let _e538 = swB;
w = mix(_e537, _e536, vec2(_e538));
let _e541 = (*i);
let _e542 = f32(_e541);
let _e545 = given.uOwn[6i];
if (_e545 > 0f) {
let _e547 = w;
let _e549 = ((_e542 * 3f) + 2f);
let _e560 = swB;
w = mix(_e547, vec2<f32>(((0.33f * ((_e549 - (floor((_e549 / 5f)) * 5f)) - 2f)) + (0.02f * sin((_e542 * 2.4f)))), (select(0.29f, 0.37f, (_e560 > 0.5f)) + (0.012f * sin((_e542 * 4f))))), vec2(_e545));
}
if (_e545 < 0f) {
let _e571 = w;
let _e572 = swB;
if (_e572 > 0.5f) {
let _e574 = (*i);
if (_e574 == 1i) {
phi_5581_ = vec2<f32>(-0.06f, 0.43f);
} else {
let _e576 = (*i);
let _e578 = (*i);
let _e583 = w[1u];
phi_5581_ = vec2<f32>(select(-1.7f, 1.7f, ((_e576 == 0i) || (_e578 == 4i))), _e583);
}
let _e586 = phi_5581_;
phi_5582_ = _e586;
} else {
let _e587 = (*i);
if (_e587 == 0i) {
phi_5580_ = vec2<f32>(-0.2f, 0.4f);
} else {
phi_5580_ = vec2<f32>((0.2f + (0.11f * _e542)), (0.075f - (0.011f * _e542)));
}
let _e595 = phi_5580_;
phi_5582_ = _e595;
}
let _e597 = phi_5582_;
w = mix(_e571, _e597, vec2(-(_e545)));
}
let _e601 = swB;
let _e602 = (_e601 > 0.5f);
let _e603 = (*i);
if (_e603 == 0i) {
let _e606 = given.uDrone;
phi_5586_ = _e606;
} else {
let _e607 = (*i);
if (_e607 == 1i) {
let _e610 = given.uPad;
phi_5585_ = _e610;
} else {
let _e611 = (*i);
if (_e611 == 2i) {
let _e614 = given.uPhrase;
phi_5584_ = _e614;
} else {
let _e615 = (*i);
if ((_e615 == 3i) == _e602) {
let _e619 = given.uTexture;
phi_5583_ = _e619;
} else {
let _e621 = given.uHits;
phi_5583_ = _e621;
}
let _e623 = phi_5583_;
phi_5584_ = _e623;
}
let _e625 = phi_5584_;
phi_5585_ = _e625;
}
let _e627 = phi_5585_;
phi_5586_ = _e627;
}
let _e629 = phi_5586_;
swLv = _e629;
let _e631 = w[0u];
let _e632 = swWide;
let _e634 = (*i);
if (_e634 == 4i) {
let _e636 = swA;
let _e639 = given.uLoop;
phi_5587_ = ((0.04f * _e636) * sin((6.2831855f * _e639)));
} else {
phi_5587_ = 0f;
}
let _e644 = phi_5587_;
swX = ((_e631 * _e632) + _e644);
let _e647 = w[1u];
let _e648 = swBack;
swD = (_e647 * _e648);
let _e651 = given.uCue;
let _e656 = clamp((((1f - _e651) - (0.1f * _e542)) * 1.8181818f), 0f, 1f);
let _e659 = ((4f * _e656) * (1f - _e656));
let _e660 = (*i);
if (_e660 == select(3i, 4i, _e602)) {
phi_5588_ = 0f;
} else {
let _e663 = swLv;
phi_5588_ = sqrt(clamp(_e663, 0f, 1f));
}
let _e667 = phi_5588_;
let _e668 = swStride;
param_104 = (_e668 + (_e542 * 0.33f));
let _e671 = swSin_f((&param_104));
swBow = (_e659 * _e659);
if _e602 {
let _e674 = given.uTime;
let _e679 = ((_e674 / (15f + (3f * _e542))) + (0.29f * _e542));
param_105 = (_e679 + 0.25f);
let _e681 = swSin_f((&param_105));
let _e684 = swOpen;
param_106 = _e679;
let _e687 = swSin_f((&param_106));
swSpin = ((((0.5f + (1.5f * _e667)) + (1.8f * _e684)) * _e687) + (_e542 * 1.7f));
let _e697 = (*i);
if (_e697 == 4i) {
let _e699 = swJolt;
phi_5592_ = (0.5f * _e699);
} else {
phi_5592_ = 0f;
}
let _e702 = phi_5592_;
let _e704 = swBow;
swFl = clamp(((((((0.07f + (0.85f * _e667)) * _e681) * _e681) + (0.12f * _e667)) + _e702) + (0.75f * _e704)), 0f, 1f);
let _e708 = swFl;
let _e711 = swOpen;
let _e714 = swWound;
swFl = (mix(_e708, (0.95f - (0.06f * _e542)), (0.85f * _e711)) * (1f - (0.9f * _e714)));
swPull = -(_e681);
swLift = 0f;
param_107 = ((2f * _e679) + (0.16f * _e542));
let _e722 = swSin_f((&param_107));
swLean = ((0.03f * _e722) * (0.4f + _e667));
} else {
let _e727 = (*i);
if (_e727 == 2i) {
let _e730 = given.uPhrase;
phi_5589_ = (1.5f * _e730);
} else {
phi_5589_ = 0f;
}
let _e733 = phi_5589_;
swSpin = (((_e542 * 2.3f) + _e733) + (0.1f * _e671));
let _e737 = (*i);
if (_e737 == 1i) {
let _e740 = given.uPad;
phi_5590_ = (0.5f * _e740);
} else {
phi_5590_ = (0.12f * _e667);
}
let _e744 = phi_5590_;
let _e745 = swOpen;
let _e748 = (*i);
if (_e748 == 3i) {
let _e750 = swJolt;
phi_5591_ = (0.35f * _e750);
} else {
phi_5591_ = 0f;
}
let _e753 = phi_5591_;
let _e755 = swBow;
let _e758 = swWound;
swFl = ((((_e744 + (0.7f * _e745)) + _e753) + (0.2f * _e755)) - (0.2f * _e758));
swPull = 0f;
swLift = ((0.012f * (0.3f + _e667)) * abs(_e671));
let _e769 = given.uTime;
param_108 = ((_e769 * 0.037f) + (_e542 * 0.3f));
let _e773 = swSin_f((&param_108));
let _e776 = swBow;
swLean = ((((0.008f + (0.06f * _e667)) * _e671) + (0.012f * _e773)) + (0.12f * _e776));
}
return;
}
fn swBegin_f() {
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
let _e505 = given.uVar;
swB = step(0.5f, _e505);
let _e507 = swB;
swA = (1f - _e507);
let _e511 = given.uOwn[0i];
swNt = clamp(-(_e511), 0f, 1f);
swRose = clamp(_e511, 0f, 1f);
let _e517 = given.uOwn[3i];
swEa = clamp(-(_e517), 0f, 1f);
swSnow = clamp(_e517, 0f, 1f);
let _e523 = given.uOwn[2i];
swSq = clamp(-(_e523), 0f, 1f);
swTall = clamp(_e523, 0f, 1f);
let _e529 = given.uOwn[5i];
swOpen = clamp(_e529, 0f, 1f);
swWound = clamp(-(_e529), 0f, 1f);
let _e535 = given.uRes[0u];
let _e538 = given.uRes[1u];
swWide = clamp(((_e535 / _e538) * 0.625f), 0.56f, 1f);
let _e544 = given.uOwn[4i];
let _e545 = (_e544 > 0f);
let _e548 = exp2((_e544 * select(0.9f, 0.7f, _e545)));
swBack = (_e548 * (1f - (0.3f * clamp(_e544, 0f, 1f))));
let _e553 = swB;
swHor = ((0.1f + (0.03f * _e553)) + (select(0.11f, 0.13f, _e545) * _e544));
let _e559 = swB;
swRat = (mix(2.15f, 1.62f, _e559) / _e548);
swPx = (1f / _e538);
let _e564 = given.uHits;
swJolt = ((4f * _e564) * (1f - _e564));
let _e568 = swNt;
swDim = (1f - (0.45f * _e568));
let _e572 = given.uTravel;
swStride = (_e572 * 0.25f);
let _e575 = given.uTime;
swStir = (_e575 * 0.08f);
let _e577 = swWide;
let _e580 = swB;
swSun = mix(vec2<f32>((0.17f * _e577), 0.19f), vec2<f32>(-0.9f, 0.5f), vec2(_e580));
param_109 = vec3<f32>(1f, 0.9f, 0.7f);
param_110 = vec3<f32>(1.15f, 0.68f, 0.36f);
param_111 = vec3<f32>(0.4f, 0.52f, 0.72f);
let _e583 = swDay_f((&param_109), (&param_110), (&param_111));
let _e585 = given.uTone;
let _e589 = given.uLevel;
swKey = (_e583 * ((1.15f + (0.2f * _e585)) + (0.15f * _e589)));
param_112 = vec3<f32>(0.53f, 0.52f, 0.53f);
param_113 = vec3<f32>(0.5f, 0.4f, 0.5f);
param_114 = vec3<f32>(0.14f, 0.19f, 0.3f);
let _e593 = swDay_f((&param_112), (&param_113), (&param_114));
swAmb = _e593;
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var g_2: vec2<f32>;
var dir: vec2<f32>;
var param_121: vec2<f32>;
var a1_: vec4<f32>;
var param_122: i32;
var q_4: vec2<f32>;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: vec2<f32>;
var to: vec2<f32>;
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
var o: vec2<f32>;
var hit: vec4<f32>;
var m0_: vec4<f32>;
var m1_: vec4<f32>;
var nor: vec3<f32>;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: i32;
var q_5: vec2<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var L: vec3<f32>;
var tint: vec3<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var mp: vec4<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var bc: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: vec2<f32>;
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
var param_194: vec2<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var phi_5622_: f32;
var phi_5623_: f32;
var phi_5624_: vec2<f32>;
var phi_6270_: f32;
var phi_6220_: f32;
var phi_6139_: f32;
var phi_5641_: vec4<f32>;
var phi_5638_: vec4<f32>;
var phi_5634_: f32;
var phi_5626_: vec4<f32>;
var phi_5625_: i32;
var phi_2871_: bool;
var phi_6314_: f32;
var phi_2970_: bool;
var phi_2977_: bool;
var phi_6536_: vec4<f32>;
var phi_6493_: vec4<f32>;
var phi_6535_: vec4<f32>;
var phi_6492_: vec4<f32>;
var phi_6364_: vec4<f32>;
var phi_6528_: vec4<f32>;
var phi_6485_: vec4<f32>;
var phi_6450_: f32;
var phi_6357_: vec4<f32>;
var phi_6333_: f32;
var phi_6643_: f32;
var phi_6632_: f32;
var local: vec4<f32>;
var phi_5833_: f32;
var phi_5798_: f32;
var phi_5748_: f32;
var phi_5685_: f32;
var phi_5674_: f32;
var phi_5653_: f32;
var phi_5632_: f32;
var phi_5631_: f32;
var phi_5630_: f32;
var phi_5629_: f32;
var phi_5628_: f32;
var phi_5627_: i32;
var phi_6029_: f32;
var phi_5992_: f32;
var phi_5957_: vec3<f32>;
var phi_5922_: vec4<f32>;
var local_1: f32;
var phi_3266_: bool;
var local_2: vec4<f32>;
var local_3: vec4<f32>;
var phi_5643_: f32;
var phi_5644_: f32;
var phi_5645_: f32;
var phi_5646_: f32;
var phi_5647_: f32;
var phi_5751_: f32;
var phi_5663_: f32;
var phi_5664_: f32;
var phi_6581_: f32;
var phi_6429_: f32;
var phi_6404_: f32;
var phi_6381_: f32;
var phi_5747_: f32;
var phi_5684_: f32;
var phi_5673_: f32;
var phi_5665_: f32;
var phi_5667_: f32;
var phi_5669_: f32;
var phi_5677_: f32;
var phi_5678_: f32;
var phi_5679_: f32;
var phi_5691_: f32;
var phi_5692_: f32;
var phi_5697_: f32;
var phi_3723_: bool;
var phi_3724_: bool;
var phi_5706_: f32;
var phi_5702_: f32;
var phi_3754_: bool;
var phi_3761_: bool;
var phi_5734_: f32;
var phi_5754_: f32;
var phi_5756_: f32;
var phi_5762_: f32;
var phi_5763_: f32;
var phi_6629_: f32;
var phi_6056_: f32;
var phi_6626_: f32;
var phi_6025_: f32;
var phi_5990_: vec3<f32>;
var phi_5955_: vec4<f32>;
var phi_6628_: f32;
var phi_6624_: f32;
var phi_6367_: f32;
var phi_6055_: f32;
var phi_6018_: f32;
var phi_5983_: vec3<f32>;
var phi_5948_: vec4<f32>;
var phi_6627_: f32;
var phi_6623_: f32;
var phi_6366_: f32;
var phi_6030_: f32;
var phi_5993_: f32;
var phi_5958_: vec3<f32>;
var phi_5923_: vec4<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec4<f32>;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var phi_6027_: f32;
var phi_6026_: f32;
var phi_6063_: f32;
var phi_6199_: f32;
var phi_6064_: vec3<f32>;
var phi_6065_: i32;
var phi_6066_: i32;
var phi_6067_: f32;
var phi_6073_: vec3<f32>;
var phi_6068_: i32;
var phi_6069_: i32;
var phi_6070_: f32;
var phi_6075_: vec3<f32>;
var phi_6087_: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var phi_6204_: vec3<f32>;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var phi_6309_: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: vec4<f32>;
var local_31: vec4<f32>;
var local_32: f32;
var local_33: vec4<f32>;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: vec3<f32>;
var local_48: vec4<f32>;
var local_49: f32;
var local_50: f32;
var local_51: f32;
swBegin_f();
let _e603 = swB;
let _e604 = (_e603 > 0.5f);
param_115 = vec3<f32>(0.86f, 0.86f, 0.85f);
param_116 = vec3<f32>(0.95f, 0.66f, 0.46f);
param_117 = vec3<f32>(0.22f, 0.29f, 0.4f);
let _e605 = swDay_f((&param_115), (&param_116), (&param_117));
if _e604 {
let _e606 = swHor;
let _e609 = given.uOwn[4i];
let _e615 = (*p_6)[0u];
let _e618 = (*p_6)[0u];
param_118 = (_e618 * 3.1f);
let _e620 = swSin_f((&param_118));
phi_5622_ = (((_e606 - (0.145f * exp2((0.5f * _e609)))) + (0.035f * _e615)) + (0.003f * _e620));
} else {
let _e623 = swHor;
let _e625 = (*p_6)[0u];
param_119 = ((_e625 * 0.49f) + 0.1f);
let _e628 = swSin_f((&param_119));
let _e631 = (*p_6)[0u];
param_120 = (_e631 * 1.3f);
let _e633 = swSin_f((&param_120));
phi_5622_ = ((_e623 + (0.006f * _e628)) + (0.004f * _e633));
}
let _e637 = phi_5622_;
let _e638 = swHor;
let _e640 = (*p_6)[1u];
let _e644 = (1f / max((_e638 - _e640), select(0.004f, 0.03f, _e604)));
if _e604 {
phi_5623_ = 0.62f;
} else {
let _e646 = swSun[1u];
phi_5623_ = (_e646 * 1.2f);
}
let _e649 = phi_5623_;
let _e651 = (*p_6)[0u];
let _e653 = vec2<f32>((_e651 * _e644), _e644);
g_2 = _e653;
if _e604 {
phi_5624_ = vec2<f32>(-0.977f, -0.215f);
} else {
let _e655 = swSun[0u];
phi_5624_ = normalize(vec2<f32>(_e655, 1f));
}
let _e659 = phi_5624_;
dir = _e659;
let _e660 = swA;
let _e666 = g_2[0u];
let _e669 = dir[1u];
param_121 = vec2<f32>((dot(_e653, _e659) * 9f), ((2f * _e666) * _e669));
let _e672 = noise_f((&param_121));
a1_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_6270_ = 0f;
phi_6220_ = 0f;
phi_6139_ = 0f;
phi_5641_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5638_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5634_ = 0f;
phi_5626_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5625_ = 0i;
loop {
let _e676 = phi_6270_;
let _e678 = phi_6220_;
let _e680 = phi_6139_;
let _e682 = phi_5641_;
let _e684 = phi_5638_;
let _e686 = phi_5634_;
let _e688 = phi_5626_;
let _e690 = phi_5625_;
local = _e688;
local_1 = _e686;
local_2 = _e684;
local_3 = _e682;
local_12 = _e686;
local_14 = _e680;
local_24 = _e678;
local_25 = _e676;
if (_e690 < 5i) {
let _e692 = f32(_e690);
param_122 = _e690;
swWalker_f((&param_122));
let _e693 = (*p_6);
param_123 = _e693;
param_124 = _e692;
let _e694 = swOwn_f((&param_123), (&param_124));
q_4 = _e694;
let _e695 = swPx;
let _e696 = swD;
let _e697 = swRat;
let _e702 = given.uOwn[7i];
let _e703 = (_e702 < 0f);
phi_2871_ = _e703;
if _e703 {
let _e705 = q_4[1u];
phi_2871_ = (_e705 < 0f);
}
let _e708 = phi_2871_;
if _e708 {
let _e712 = q_4[1u];
let _e718 = q_4[0u];
let _e720 = q_4[1u];
let _e723 = given.uTime;
param_125 = vec2<f32>((_e718 * 3f), ((_e720 * 26f) + (_e723 * 0.2f)));
let _e727 = noise_f((&param_125));
let _e731 = q_4[0u];
q_4[0u] = (_e731 + (((max(-(_e702), 0f) * (0.02f + (_e712 * -0.06f))) * (_e727 - 0.5f)) * 1.2f));
let _e733 = q_4[1u];
q_4[1u] = -(_e733);
}
if _e703 {
let _e739 = q_4[1u];
q_4[1u] = (_e739 + (0.1f * max(-(_e702), 0f)));
}
let _e742 = q_4[1u];
let _e743 = clamp(_e742, 0f, 1f);
let _e745 = ((_e743 * _e743) * _e743);
if _e604 {
let _e746 = swFl;
let _e749 = swFl;
phi_6314_ = ((0.28f + (0.28f * _e746)) - ((0.12f + (0.2f * _e749)) * _e745));
} else {
let _e754 = swFl;
phi_6314_ = ((0.35f + (0.16f * _e754)) - (0.17f * _e745));
}
let _e760 = phi_6314_;
let _e761 = swSq;
let _e765 = q_4[0u];
let _e767 = (abs(_e765) < (_e760 + (0.1f * _e761)));
phi_2970_ = _e767;
if _e767 {
let _e768 = q_4[1u];
let _e769 = swD;
phi_2970_ = (_e768 > (-0.06f - (0.15f * _e769)));
}
let _e774 = phi_2970_;
phi_2977_ = _e774;
if _e774 {
let _e775 = q_4[1u];
phi_2977_ = (_e775 < 1.06f);
}
let _e778 = phi_2977_;
phi_6528_ = _e682;
phi_6485_ = _e684;
phi_6450_ = _e686;
phi_6357_ = _e688;
if _e778 {
let _e779 = q_4;
let _e780 = swD;
let _e783 = vec4<f32>(_e779.x, _e779.y, (_e695 / (_e696 * _e697)), _e780);
let _e784 = swFl;
let _e785 = swSpin;
let _e786 = swPull;
let _e787 = vec4<f32>(_e784, _e785, _e786, _e692);
if (_e686 < 0.5f) {
a1_ = _e787;
phi_6535_ = _e682;
phi_6492_ = _e684;
phi_6364_ = _e783;
} else {
phi_6536_ = _e682;
phi_6493_ = _e684;
if (_e686 < 1.5f) {
phi_6536_ = _e787;
phi_6493_ = _e783;
}
let _e791 = phi_6536_;
let _e793 = phi_6493_;
phi_6535_ = _e791;
phi_6492_ = _e793;
phi_6364_ = _e688;
}
let _e795 = phi_6535_;
let _e797 = phi_6492_;
let _e799 = phi_6364_;
phi_6528_ = _e795;
phi_6485_ = _e797;
phi_6450_ = (_e686 + 1f);
phi_6357_ = _e799;
}
let _e802 = phi_6528_;
let _e804 = phi_6485_;
let _e806 = phi_6450_;
let _e808 = phi_6357_;
let _e809 = swX;
let _e811 = swD;
let _e814 = ((vec2<f32>(_e809, 1f) / vec2(_e811)) - _e653);
to = _e814;
let _e815 = dot(_e814, _e659);
let _e817 = swRat;
let _e818 = ((_e815 * _e649) / _e817);
let _e820 = to[0u];
let _e821 = dir[1u];
let _e824 = to[1u];
let _e826 = dir[0u];
let _e830 = swLean;
let _e832 = swRat;
let _e835 = clamp(_e818, 0f, 1f);
param_126 = _e835;
let _e836 = swProf_f((&param_126));
let _e837 = swB;
let _e841 = swFl;
param_127 = 0.75f;
param_128 = 0.3f;
param_129 = _e818;
let _e843 = swFall_f((&param_127), (&param_128), (&param_129));
let _e845 = swB;
let _e849 = swRat;
let _e850 = (((_e836 * (1.2f - (0.2f * _e837))) + (((0.28f * _e841) * _e843) * (0.3f + _e845))) * _e849);
let _e852 = (0.055f * max(_e815, 0f));
local_30 = _e802;
local_31 = _e804;
local_32 = _e806;
local_33 = _e808;
phi_6333_ = _e850;
if (_e702 > 0f) {
let _e855 = swB;
phi_6333_ = (_e850 * (1f - (((0.85f * _e855) * max(_e702, 0f)) * (1f - smoothstep(-0.05f, 0.3f, _e818)))));
}
let _e865 = phi_6333_;
param_130 = (0.02f + _e852);
param_131 = (-0.02f - _e852);
param_132 = (abs(((((_e820 * _e821) - (_e824 * _e826)) + ((0.02f + (0.06f * _e660)) * (_e672 - 0.5f))) + ((_e830 * _e818) * _e832))) - _e865);
let _e869 = swFall_f((&param_130), (&param_131), (&param_132));
param_133 = 1.12f;
param_134 = 0.98f;
param_135 = _e818;
let _e870 = swFall_f((&param_133), (&param_134), (&param_135));
let _e878 = (*p_6);
let _e879 = swX;
let _e880 = swHor;
let _e881 = swD;
let _e885 = swD;
let _e886 = swRat;
let _e889 = ((_e878 - vec2<f32>(_e879, (_e880 - _e881))) / vec2((_e885 * _e886)));
o = _e889;
let _e890 = swFl;
let _e894 = (_e889 / vec2<f32>((0.4f + (0.3f * _e890)), 0.11f));
let _e899 = swB;
let _e903 = o[1u];
let _e906 = given.uHits;
let _e907 = (1f - _e906);
o[1u] = (((_e903 - 0.02f) - (0.16f * _e907)) * 2f);
let _e911 = o;
let _e917 = max((1f - (dot(_e911, _e911) / (0.22f + (0.5f * _e907)))), 0f);
let _e923 = (_e917 * ((_e917 * _e906) * select(0.6f, 1f, (_e690 == select(3i, 4i, _e604)))));
local_29 = max(max(_e680, (((_e869 * _e870) * smoothstep(-0.16f, 0f, _e815)) * (1f - (0.35f * _e835)))), ((0.8f * max((1f - dot(_e894, _e894)), 0f)) * _e899));
phi_6643_ = _e676;
phi_6632_ = _e678;
if (_e923 > _e676) {
phi_6643_ = _e923;
phi_6632_ = _e692;
}
let _e926 = phi_6643_;
let _e928 = phi_6632_;
local_27 = _e926;
local_28 = _e928;
continue;
} else {
break;
}
continuing {
let _e2060 = local_27;
phi_6270_ = _e2060;
let _e2063 = local_28;
phi_6220_ = _e2063;
let _e2066 = local_29;
phi_6139_ = _e2066;
let _e2069 = local_30;
phi_5641_ = _e2069;
let _e2072 = local_31;
phi_5638_ = _e2072;
let _e2075 = local_32;
phi_5634_ = _e2075;
let _e2078 = local_33;
phi_5626_ = _e2078;
phi_5625_ = (_e690 + 1i);
}
}
let _e930 = select(19f, 7f, _e604);
let _e931 = select(0.045f, 0.076f, _e604);
let _e932 = select(0.945f, 0.93f, _e604);
let _e934 = a1_[3u];
hit = vec4<f32>(0f, 0f, 0f, 0f);
let _e936 = local;
m0_ = _e936;
let _e937 = a1_;
m1_ = _e937;
nor = vec3<f32>(0f, 0f, 1f);
phi_5833_ = 0f;
phi_5798_ = 0f;
phi_5748_ = 1f;
phi_5685_ = 0f;
phi_5674_ = _e934;
phi_5653_ = 0f;
phi_5632_ = 0f;
phi_5631_ = 0f;
phi_5630_ = -9f;
phi_5629_ = 0f;
phi_5628_ = 0f;
phi_5627_ = 0i;
phi_6029_ = _e934;
phi_5992_ = _e934;
phi_5957_ = vec3<f32>(0f, 0f, 1f);
phi_5922_ = vec4<f32>(0f, 0f, 0f, 0f);
loop {
let _e939 = phi_5833_;
let _e941 = phi_5798_;
let _e943 = phi_5748_;
let _e945 = phi_5685_;
let _e947 = phi_5674_;
let _e949 = phi_5653_;
let _e951 = phi_5632_;
let _e953 = phi_5631_;
let _e955 = phi_5630_;
let _e957 = phi_5629_;
let _e959 = phi_5628_;
let _e961 = phi_5627_;
let _e963 = phi_6029_;
let _e965 = phi_5992_;
let _e967 = phi_5957_;
let _e969 = phi_5922_;
local_4 = _e959;
local_5 = _e941;
local_6 = _e953;
local_7 = _e969;
local_8 = _e967;
local_9 = _e959;
local_10 = _e941;
local_11 = _e959;
local_49 = _e963;
local_50 = _e965;
local_51 = _e959;
local_13 = _e953;
local_15 = _e949;
local_16 = _e949;
local_17 = _e949;
local_18 = _e953;
local_19 = _e953;
local_20 = _e953;
local_21 = _e953;
local_22 = _e949;
local_23 = _e953;
local_26 = _e949;
if (_e961 < 20i) {
if (_e959 > 0.7f) {
break;
}
phi_6581_ = _e949;
phi_6429_ = _e951;
phi_6404_ = _e953;
phi_6381_ = _e955;
phi_5747_ = _e943;
phi_5684_ = _e945;
phi_5673_ = _e947;
phi_5665_ = _e957;
if (_e957 > _e955) {
let _e973 = (_e953 > 0.5f);
phi_3266_ = _e973;
if !(_e973) {
let _e976 = local_1;
phi_3266_ = (_e951 > (min(_e976, 2f) - 0.5f));
}
let _e981 = phi_3266_;
if _e981 {
break;
}
if (_e951 > 0.5f) {
let _e984 = local_2;
m0_ = _e984;
let _e986 = local_3;
m1_ = _e986;
}
let _e989 = m1_[3u];
if _e604 {
let _e991 = m0_[3u];
phi_5646_ = (30f + (2f * _e991));
} else {
if (_e989 < 0.5f) {
phi_5645_ = 160f;
} else {
if (_e989 < 1.5f) {
phi_5644_ = 115f;
} else {
if (_e989 < 2.5f) {
phi_5643_ = 76f;
} else {
phi_5643_ = select(28f, 50f, (_e989 < 3.5f));
}
let _e1000 = phi_5643_;
phi_5644_ = _e1000;
}
let _e1002 = phi_5644_;
phi_5645_ = _e1002;
}
let _e1004 = phi_5645_;
phi_5646_ = _e1004;
}
let _e1006 = phi_5646_;
let _e1008 = m0_[1u];
param_136 = (1f - _e1008);
let _e1010 = band_f((&param_136));
let _e1013 = given.uOwn[6i];
phi_5647_ = _e1006;
if ((_e1013 > 0f) && !(_e604)) {
phi_5647_ = floor(mix(_e1006, 96f, _e1013));
}
let _e1020 = phi_5647_;
phi_5751_ = _e1020;
if ((_e1013 < 0f) && _e604) {
phi_5751_ = floor(mix(_e1020, 40f, -(_e1013)));
}
let _e1027 = phi_5751_;
let _e1028 = swStride;
param_137 = (_e1028 + (_e989 * 0.33f));
let _e1031 = swSin_f((&param_137));
let _e1034 = given.uLevel;
let _e1036 = m0_;
param_138 = _e1036.xy;
let _e1039 = m0_[2u];
param_139 = _e1039;
param_140 = ((0.03f * _e1031) * _e1034);
let _e1040 = swFeet_f((&param_138), (&param_139), (&param_140));
let _e1042 = m0_[2u];
let _e1044 = m0_[2u];
let _e1045 = m0_[1u];
param_141 = clamp(_e1045, 0f, 1f);
let _e1047 = swProf_f((&param_141));
let _e1051 = m0_[0u];
param_142 = 0.94f;
param_143 = 0.91f;
let _e1055 = m0_[1u];
param_144 = _e1055;
let _e1056 = swFall_f((&param_142), (&param_143), (&param_144));
let _e1058 = m0_[1u];
let _e1059 = swB;
let _e1065 = m0_[3u];
let _e1066 = m0_[1u];
let _e1067 = swRat;
let _e1070 = (_e1065 * (1f - (_e1066 * _e1067)));
if _e604 {
phi_5663_ = -1f;
} else {
let _e1071 = m0_[1u];
phi_5663_ = max(-1f, floor(((((_e932 - _e1071) - 0.22f) - (max((_e1070 + 0.08f), 0f) * 0.3f)) / _e931)));
}
let _e1082 = phi_5663_;
if _e604 {
phi_5664_ = (_e930 - 1f);
} else {
let _e1085 = m0_[1u];
phi_5664_ = min((_e930 - 1f), (floor((((_e932 - _e1085) + (max((0.08f - _e1070), 0f) * 0.3f)) / _e931)) + 1f));
}
let _e1096 = phi_5664_;
phi_6581_ = max(_e949, _e1040);
phi_6429_ = (_e951 + 1f);
phi_6404_ = ((smoothstep(-(_e1042), _e1044, ((_e1047 * select(0.94f, 0.8f, _e604)) - abs(_e1051))) * _e1056) * smoothstep(0.1f, 0.16f, (_e1058 - (0.24f * _e1059))));
phi_6381_ = _e1096;
phi_5747_ = _e1027;
phi_5684_ = _e1010;
phi_5673_ = _e989;
phi_5665_ = _e1082;
}
let _e1098 = phi_6581_;
let _e1100 = phi_6429_;
let _e1102 = phi_6404_;
let _e1104 = phi_6381_;
let _e1106 = phi_5747_;
let _e1108 = phi_5684_;
let _e1110 = phi_5673_;
let _e1112 = phi_5665_;
let _e1113 = (_e1112 < -0.5f);
let _e1115 = m0_[2u];
let _e1117 = m1_[0u];
let _e1119 = clamp((_e1112 / _e930), 0f, 1f);
local_36 = _e1106;
local_37 = _e1108;
local_38 = _e1110;
local_39 = _e1098;
local_40 = _e1100;
local_41 = _e1102;
local_42 = _e1104;
if _e1113 {
phi_5667_ = 0f;
} else {
phi_5667_ = (fract((_e1112 * 0.5f)) * 2f);
}
let _e1124 = phi_5667_;
if _e1113 {
phi_5669_ = 0.925f;
} else {
phi_5669_ = (_e932 - (_e1112 * _e931));
}
let _e1128 = phi_5669_;
let _e1130 = m0_[3u];
let _e1131 = swRat;
let _e1134 = (_e1130 * (1f - (_e1128 * _e1131)));
let _e1135 = (_e1128 * _e1128);
phi_5677_ = _e1128;
if !(_e604) {
let _e1139 = m0_[0u];
let _e1143 = m1_[1u];
param_145 = ((((_e1112 * 0.38f) + (_e1139 * 3.7f)) + (_e1143 * 0.16f)) + (_e1110 * 0.3f));
let _e1148 = swSin_f((&param_145));
phi_5677_ = (_e1128 + (0.016f * _e1148));
}
let _e1152 = phi_5677_;
if _e1113 {
phi_5679_ = 0.12f;
} else {
if _e604 {
phi_5678_ = (0.2f + (0.24f * min((_e1119 * 1.6f), 1f)));
} else {
phi_5678_ = min(0.215f, max((_e1152 - 0.015f), 0.05f));
}
let _e1161 = phi_5678_;
phi_5679_ = _e1161;
}
let _e1163 = phi_5679_;
if _e604 {
phi_5691_ = ((((0.06f + (0.06f * _e1124)) + (0.12f * _e1108)) + (_e1117 * (0.3f + (0.5f * _e1119)))) + ((((_e1117 * _e1117) * 2.6f) * _e1119) * _e1119));
} else {
let _e1182 = given.uEnergy;
phi_5691_ = (((0.09f + ((0.13f * _e1108) * (0.4f + _e1182))) + (0.16f * _e1124)) + (_e1117 * (0.25f + (0.3f * _e1119))));
}
let _e1193 = phi_5691_;
if _e1113 {
phi_5692_ = (-0.35f - (0.2f * _e1117));
} else {
phi_5692_ = ((((0.9f * _e1135) * _e1135) * _e1135) + _e1193);
}
let _e1198 = phi_5692_;
if _e1113 {
phi_5697_ = 0.032f;
} else {
param_146 = _e1152;
let _e1199 = swProf_f((&param_146));
phi_5697_ = (_e1199 * 0.94f);
}
let _e1202 = phi_5697_;
let _e1203 = (_e1198 * _e1134);
let _e1205 = m0_[1u];
let _e1208 = (_e1202 + (_e1198 * (_e1152 - _e1205)));
let _e1210 = (1f - (_e1203 * _e1203));
let _e1213 = select(_e1210, 0.02f, (abs(_e1210) < 0.02f));
let _e1214 = (_e1208 * _e1203);
let _e1217 = m0_[0u];
let _e1218 = m0_[0u];
let _e1223 = ((_e1214 * _e1214) - (_e1213 * ((_e1217 * _e1218) - (_e1208 * _e1208))));
let _e1228 = (select(1f, -1f, _e1113) * sqrt((1f + (_e1198 * _e1198))));
let _e1232 = abs((sqrt(max(_e1223, 0f)) / _e1213));
let _e1234 = (-(_e1214) / _e1213);
let _e1235 = (_e1234 + _e1232);
let _e1236 = m0_[1u];
let _e1240 = (((_e1152 - _e1236) - (_e1134 * _e1235)) * _e1228);
phi_3724_ = _e604;
if _e604 {
let _e1243 = ((_e1235 < 0f) || (_e1240 < 0f));
phi_3723_ = _e1243;
if !(_e1243) {
phi_3723_ = (_e1240 > (0.92f * _e1163));
}
let _e1248 = phi_3723_;
phi_3724_ = _e1248;
}
let _e1250 = phi_3724_;
phi_5706_ = _e1235;
phi_5702_ = _e1240;
if _e1250 {
let _e1251 = (_e1234 - _e1232);
let _e1252 = m0_[1u];
phi_5706_ = _e1251;
phi_5702_ = (((_e1152 - _e1252) - (_e1134 * _e1251)) * _e1228);
}
let _e1258 = phi_5706_;
let _e1260 = phi_5702_;
let _e1263 = ((_e1223 >= 0f) && (_e1260 > 0f));
phi_3754_ = _e1263;
if _e1263 {
phi_3754_ = (_e1260 < (_e1163 * 1.1f));
}
let _e1267 = phi_3754_;
phi_3761_ = _e1267;
if _e1267 {
phi_3761_ = ((_e1258 > 0f) || _e604);
}
let _e1271 = phi_3761_;
phi_6627_ = _e939;
phi_6623_ = _e941;
phi_6366_ = _e959;
phi_6030_ = _e963;
phi_5993_ = _e965;
phi_5958_ = _e967;
phi_5923_ = _e969;
if _e1271 {
let _e1272 = m0_[0u];
let _e1273 = m0_[0u];
let _e1278 = (sqrt(((_e1272 * _e1273) + (_e1258 * _e1258))) + 0.0001f);
let _e1279 = m0_[0u];
let _e1281 = atan2(_e1279, (_e1258 + 0.00001f));
let _e1282 = (_e1260 / _e1163);
let _e1285 = ((_e1112 * 3f) + (_e1110 * 91f));
if _e604 {
let _e1290 = m1_[2u];
let _e1295 = swStir;
param_147 = (((_e1282 * 0.8f) + (_e1112 * 0.16f)) + _e1295);
let _e1297 = swSin_f((&param_147));
phi_5734_ = (((((0.5f * _e1282) * _e1282) * _e1117) * _e1290) + ((0.1f * _e1297) * _e1282));
} else {
let _e1305 = swStir;
param_148 = (((_e1281 * 1.4f) + (_e1112 * 0.32f)) + _e1305);
let _e1307 = swSin_f((&param_148));
phi_5734_ = ((0.06f * _e1282) * _e1307);
}
let _e1310 = phi_5734_;
let _e1312 = swWound;
if _e604 {
phi_5756_ = floor((_e1106 + (1.5f * max(_e1112, 0f))));
} else {
if _e1113 {
phi_5754_ = floor((_e1106 * 0.3f));
} else {
phi_5754_ = _e1106;
}
let _e1322 = phi_5754_;
phi_5756_ = _e1322;
}
let _e1324 = phi_5756_;
let _e1326 = m1_[1u];
let _e1332 = (((((_e1281 + _e1326) + (_e1310 + ((0.8f * _e1282) * _e1312))) + (_e1112 * 0.37f)) * _e1324) * 0.15915494f);
let _e1333 = floor(_e1332);
let _e1337 = (_e1333 - (floor((_e1333 / _e1324)) * _e1324));
let _e1339 = (fract(_e1332) - 0.5f);
param_149 = vec2<f32>(_e1337, _e1285);
let _e1341 = hash21_f((&param_149));
let _e1345 = fract(((_e1341 * 57.31f) + (_e1337 * 0.317f)));
param_150 = vec2<f32>(floor((_e1337 * 0.2f)), (_e1285 + 2f));
let _e1350 = hash21_f((&param_150));
let _e1357 = (((1.3f * _e1115) * _e1324) / (6.2831855f * max(abs(_e1258), (0.1f * _e1278))));
let _e1360 = clamp(((_e1357 * 1.5f) - 0.5f), 0f, 1f);
if _e604 {
phi_5762_ = (0.38f + (0.12f * _e1345));
} else {
phi_5762_ = (0.25f + (0.25f * _e1345));
}
let _e1366 = phi_5762_;
if _e604 {
phi_5763_ = (0.78f + (0.22f * _e1341));
} else {
phi_5763_ = ((0.5f + (0.22f * _e1341)) + (0.35f * _e1350));
}
let _e1388 = phi_5763_;
param_151 = 1f;
param_152 = 0.6f;
param_153 = _e1282;
let _e1395 = swFall_f((&param_151), (&param_152), (&param_153));
let _e1398 = (mix((clamp((((_e1366 - abs(_e1339)) / max(_e1357, 0.001f)) + 0.5f), 0f, 1f) * (1f - (_e1124 * step(_e1345, select(0.5f, 0.12f, _e604))))), (0.85f - (0.4f * _e1124)), _e1360) * mix(clamp(((((_e1163 * _e1388) - _e1260) / (_e1115 * 1.4f)) + 0.5f), 0f, 1f), _e1395, (_e1360 * _e1360)));
let _e1400 = (_e1339 * (1f - _e1360));
let _e1402 = (_e1400 * select(0.7f, 0.16f, _e604));
let _e1406 = vec4<f32>(_e1341, _e1350, _e1282, (_e1400 + floor((_e1345 * 50f))));
let _e1407 = m0_[0u];
let _e1414 = m0_[0u];
let _e1421 = (vec3<f32>(((_e1407 / _e1278) + ((_e1402 * _e1258) / _e1278)), (0.9f * _e1198), ((_e1258 / _e1278) - ((_e1402 * _e1414) / _e1278))) / vec3(abs(_e1228)));
if (_e1258 > 0f) {
phi_6629_ = _e939;
phi_6056_ = _e963;
if (_e1398 > _e939) {
hit = _e1406;
nor = _e1421;
phi_6629_ = _e1398;
phi_6056_ = _e1110;
}
let _e1425 = phi_6629_;
let _e1427 = phi_6056_;
phi_6628_ = _e1425;
phi_6624_ = _e941;
phi_6367_ = (_e959 + (_e1398 * (1f - _e959)));
phi_6055_ = _e1427;
phi_6018_ = _e965;
phi_5983_ = _e967;
phi_5948_ = _e969;
} else {
let _e1434 = (_e1398 * clamp(((8f * _e1117) - 1f), 0f, 1f));
phi_6626_ = _e941;
phi_6025_ = _e965;
phi_5990_ = _e967;
phi_5955_ = _e969;
if (_e1434 > _e941) {
phi_6626_ = _e1434;
phi_6025_ = _e1110;
phi_5990_ = _e1421;
phi_5955_ = _e1406;
}
let _e1437 = phi_6626_;
let _e1439 = phi_6025_;
let _e1441 = phi_5990_;
let _e1443 = phi_5955_;
phi_6628_ = _e939;
phi_6624_ = _e1437;
phi_6367_ = _e959;
phi_6055_ = _e963;
phi_6018_ = _e1439;
phi_5983_ = _e1441;
phi_5948_ = _e1443;
}
let _e1445 = phi_6628_;
let _e1447 = phi_6624_;
let _e1449 = phi_6367_;
let _e1451 = phi_6055_;
let _e1453 = phi_6018_;
let _e1455 = phi_5983_;
let _e1457 = phi_5948_;
phi_6627_ = _e1445;
phi_6623_ = _e1447;
phi_6366_ = _e1449;
phi_6030_ = _e1451;
phi_5993_ = _e1453;
phi_5958_ = _e1455;
phi_5923_ = _e1457;
}
let _e1459 = phi_6627_;
let _e1461 = phi_6623_;
let _e1463 = phi_6366_;
let _e1465 = phi_6030_;
let _e1467 = phi_5993_;
let _e1469 = phi_5958_;
let _e1471 = phi_5923_;
local_34 = _e1459;
local_35 = _e1461;
local_43 = (_e1112 + 1f);
local_44 = _e1463;
local_45 = _e1465;
local_46 = _e1467;
local_47 = _e1469;
local_48 = _e1471;
continue;
} else {
break;
}
continuing {
let _e2099 = local_34;
phi_5833_ = _e2099;
let _e2102 = local_35;
phi_5798_ = _e2102;
let _e2105 = local_36;
phi_5748_ = _e2105;
let _e2108 = local_37;
phi_5685_ = _e2108;
let _e2111 = local_38;
phi_5674_ = _e2111;
let _e2114 = local_39;
phi_5653_ = _e2114;
let _e2117 = local_40;
phi_5632_ = _e2117;
let _e2120 = local_41;
phi_5631_ = _e2120;
let _e2123 = local_42;
phi_5630_ = _e2123;
let _e2126 = local_43;
phi_5629_ = _e2126;
let _e2129 = local_44;
phi_5628_ = _e2129;
phi_5627_ = (_e961 + 1i);
let _e2133 = local_45;
phi_6029_ = _e2133;
let _e2136 = local_46;
phi_5992_ = _e2136;
let _e2139 = local_47;
phi_5957_ = _e2139;
let _e2142 = local_48;
phi_5922_ = _e2142;
}
}
let _e1475 = local_4;
let _e1478 = local_5;
let _e1482 = local_6;
let _e1485 = select(0f, 1f, (((_e1475 < 0.5f) && (_e1478 > 0.1f)) && (_e1482 < 0.5f)));
let _e2212 = local_49;
phi_6027_ = _e2212;
let _e2217 = local_51;
phi_6026_ = _e2217;
if (_e1485 > 0.5f) {
let _e1488 = local_7;
hit = _e1488;
let _e1490 = local_8;
nor = -(_e1490);
let _e1493 = local_9;
let _e1496 = local_10;
let _e1499 = local_11;
let _e2214 = local_50;
phi_6027_ = _e2214;
phi_6026_ = (_e1499 + (_e1496 * (1f - _e1493)));
}
let _e1502 = phi_6027_;
let _e1504 = phi_6026_;
let _e1506 = clamp((_e1504 * 1.4f), 0f, 1f);
let _e1507 = (_e1502 + 0.5f);
let _e1508 = i32(_e1507);
param_154 = _e1508;
swWalker_f((&param_154));
let _e1509 = (*p_6);
param_155 = _e1509;
param_156 = _e1502;
let _e1510 = swOwn_f((&param_155), (&param_156));
q_5 = _e1510;
let _e1511 = swPx;
let _e1512 = swD;
let _e1513 = swRat;
let _e1515 = (_e1511 / (_e1512 * _e1513));
let _e1518 = given.uOwn[7i];
let _e1519 = (_e1518 < 0f);
phi_6199_ = 0f;
if _e1519 {
let _e1521 = q_5[1u];
if (_e1521 < 0f) {
phi_6063_ = max(-(_e1518), 0f);
} else {
phi_6063_ = 0f;
}
let _e1526 = phi_6063_;
let _e1527 = q_5[1u];
q_5[1u] = (abs(_e1527) + (0.1f * max(-(_e1518), 0f)));
phi_6199_ = _e1526;
}
let _e1534 = phi_6199_;
if _e604 {
phi_6064_ = vec3<f32>(-0.78f, 0.49f, 0.39f);
} else {
let _e1536 = swSun[0u];
let _e1537 = swX;
phi_6064_ = normalize(vec3<f32>(((_e1536 - _e1537) * 1.7f), 0.3f, -0.3f));
}
let _e1543 = phi_6064_;
L = _e1543;
let _e1544 = (_e1508 < 2i);
if _e1544 {
phi_6066_ = _e1508;
} else {
if (_e1508 == 2i) {
phi_6065_ = 3i;
} else {
phi_6065_ = select(4i, 2i, ((_e1508 == 3i) == _e604));
}
let _e1550 = phi_6065_;
phi_6066_ = _e1550;
}
let _e1552 = phi_6066_;
let _e1555 = given.uKind[_e1552];
tint = _e1555;
let _e1557 = tint[0u];
let _e1559 = tint[1u];
let _e1561 = tint[2u];
tint = (_e1555 / vec3(max(max(_e1557, max(_e1559, _e1561)), 0.1f)));
let _e1568 = hit[0u];
let _e1570 = hit[1u];
let _e1572 = hit[2u];
let _e1574 = hit[3u];
let _e1576 = floor((_e1574 + 0.5f));
let _e1577 = (_e1576 * 0.02f);
let _e1578 = hit[3u];
if _e604 {
phi_6067_ = 0f;
} else {
phi_6067_ = (0.6f * (_e1570 - 0.5f));
}
let _e1584 = phi_6067_;
let _e1595 = ((mix(select(0.42f, 0.5f, _e604), 1f, smoothstep(0f, 0.8f, (_e1572 + _e1584))) * (1f - (0.35f * smoothstep(0.2f, 0.5f, abs((_e1578 - _e1576)))))) * (1f - (0.5f * _e1485)));
if _e604 {
param_157 = _e1568;
param_158 = _e1577;
let _e1596 = swRag_f((&param_157), (&param_158));
let _e1605 = (_e1596 * (1f - ((0.3f * step(0.6f, _e1570)) * step(0.5f, fract(((_e1572 * 8f) + _e1568))))));
let _e1607 = tint;
let _e1612 = swLv;
phi_6073_ = mix(_e1605, (((vec3<f32>(0.3f, 0.3f, 0.3f) + _e1605) * _e1607) * 0.75f), vec3(((step(0.72f, _e1577) * 0.8f) * (0.2f + (0.8f * _e1612)))));
} else {
param_159 = clamp((((0.15f + (0.5f * _e1568)) + (0.3f * _e1570)) + (0.25f * _e1572)), 0f, 1f);
let _e1625 = swStraw_f((&param_159));
let _e1628 = (_e1625 * (0.75f + (_e1576 * 0.0069999998f)));
let _e1630 = tint;
let _e1635 = swLv;
phi_6073_ = mix(_e1628, (((vec3<f32>(0.35f, 0.35f, 0.35f) + _e1628) * _e1630) * 0.75f), vec3(((0.02f + (0.1f * _e1570)) * (0.2f + (0.8f * _e1635)))));
}
let _e1642 = phi_6073_;
phi_6075_ = _e1642;
if (_e1518 > 0f) {
if _e1544 {
phi_6069_ = _e1508;
} else {
if (_e1508 == 2i) {
phi_6068_ = 3i;
} else {
phi_6068_ = select(4i, 2i, ((_e1508 == 3i) == _e604));
}
let _e1649 = phi_6068_;
phi_6069_ = _e1649;
}
let _e1651 = phi_6069_;
let _e1654 = given.uKind[_e1651];
if _e604 {
phi_6070_ = (step(0.8f, _e1568) * 0.5f);
} else {
phi_6070_ = 0f;
}
let _e1661 = phi_6070_;
let _e1663 = mix(_e1654, ((_e1654.zxy * 0.6f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(_e1661));
phi_6075_ = mix(_e1642, (((_e1663 * _e1663) * ((0.45f + (1.1f * _e1568)) + (0.5f * _e1570))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((0.92f * _e1518)));
}
let _e1675 = phi_6075_;
let _e1677 = q_5[0u];
let _e1681 = q_5[1u];
param_160 = vec2<f32>((0.5f + (1.9f * _e1677)), (0.97f - (0.94f * _e1681)));
let _e1685 = piece_f((&param_160));
mp = _e1685;
let _e1688 = mp[3u];
let _e1692 = given.uEnergy;
let _e1700 = nor[0u];
let _e1701 = nor[0u];
let _e1702 = nor[0u];
let _e1705 = nor[2u];
let _e1706 = nor[2u];
let _e1711 = (_e1700 * inverseSqrt((((_e1701 * _e1702) + (_e1705 * _e1706)) + 0.0001f)));
let _e1716 = (1f - sqrt(max((1f - (_e1711 * _e1711)), 0f)));
let _e1718 = L[0u];
let _e1721 = swB;
let _e1726 = swA;
let _e1729 = L[2u];
let _e1735 = (_e1716 * (_e1716 * clamp(((0.2f + ((_e1711 * sign(_e1718)) * (1f - (0.4f * _e1721)))) + ((_e1726 * 0.3f) * abs(_e1729))), 0f, 1f)));
let _e1737 = given.uCue;
let _e1740 = ((1f - _e1737) - (0.18f * _e1502));
if _e604 {
let _e1747 = swFl;
let _e1751 = nor[1u];
phi_6087_ = ((0.12f * _e1735) + (((0.2f * _e1747) * _e1572) * abs(_e1751)));
} else {
phi_6087_ = (((0.5f * _e1735) * (0.5f + (0.5f * _e1572))) + (0.05f * _e1572));
}
let _e1762 = phi_6087_;
let _e1767 = nor;
let _e1771 = clamp(((dot(_e1767, _e1543) * 0.75f) + 0.25f), 0f, 1f);
let _e1772 = swAmb;
let _e1774 = nor[1u];
let _e1779 = swKey;
param_161 = 0.1f;
let _e1787 = swStraw_f((&param_161));
let _e1788 = swB;
let _e1791 = tint;
let _e1794 = max(_e1518, 0f);
let _e1798 = swAmb;
param_162 = 0.2f;
let _e1801 = swStraw_f((&param_162));
let _e1802 = swB;
let _e1805 = swAmb;
let _e1807 = swB;
param_163 = 0.52f;
let _e1811 = swProf_f((&param_163));
let _e1813 = swFl;
let _e1816 = ((_e1811 + 0.03f) + (0.06f * min(_e1813, 0.5f)));
let _e1817 = q_5[0u];
let _e1819 = clamp((_e1817 / _e1816), -0.99f, 0.99f);
let _e1822 = sqrt((1f - (_e1819 * _e1819)));
let _e1823 = asin(_e1819);
let _e1824 = swSpin;
let _e1825 = (_e1823 + _e1824);
let _e1827 = (_e1825 * 2.8647888f);
let _e1828 = q_5[1u];
let _e1829 = swSpin;
let _e1834 = swD;
let _e1835 = swRat;
let _e1843 = swJolt;
param_164 = (floor(_e1827) * 0.39f);
let _e1847 = swSin_f((&param_164));
let _e1849 = ((_e1828 - ((0.52f + (0.07f * sin((_e1823 + _e1829)))) - (((_e1834 * (1f - (0.52f * _e1835))) * _e1816) * _e1822))) + ((_e1843 * 0.012f) * _e1847));
let _e1851 = (fract(_e1827) - 0.5f);
let _e1858 = (vec2<f32>((((_e1851 * 0.34906587f) * _e1816) * _e1822), (_e1849 + 0.011f)) * vec2<f32>(64.51613f, 64.51613f));
bc = _e1858;
let _e1859 = length(_e1858);
let _e1860 = q_5[0u];
let _e1865 = local_12;
let _e1869 = local_13;
let _e1872 = ((step(abs(_e1860), (0.93f * _e1816)) * step(0.5f, _e1865)) * step(0.01f, (_e1506 + _e1869)));
let _e1879 = vec3<f32>(_e1858.x, _e1858.y, sqrt(max((1f - (_e1859 * _e1859)), 0f)));
let _e1886 = clamp(dot(_e1879, normalize(vec3<f32>(_e1543.x, _e1543.y, 0.8f))), 0f, 1f);
let _e1887 = (_e1886 * _e1886);
let _e1888 = (_e1887 * _e1887);
let _e1899 = given.uHits;
let _e1905 = bc[1u];
param_165 = 0.16f;
param_166 = 0f;
param_167 = abs((_e1905 + 0.35f));
let _e1908 = swFall_f((&param_165), (&param_166), (&param_167));
param_168 = (_e1515 * 64.51613f);
param_169 = (_e1515 * -64.51613f);
param_170 = (_e1859 - 1f);
let _e1918 = swFall_f((&param_168), (&param_169), (&param_170));
param_171 = _e1515;
param_172 = -(_e1515);
param_173 = (abs(_e1849) - 0.006f);
let _e1922 = swFall_f((&param_171), (&param_172), (&param_173));
let _e1924 = (*p_6);
param_174 = _e1924;
param_175 = _e653;
param_176 = _e644;
param_177 = _e637;
let _e1926 = local_14;
param_178 = _e1926;
param_179 = _e605;
let _e1927 = swPlace_f((&param_174), (&param_175), (&param_176), (&param_177), (&param_178), (&param_179));
let _e1929 = local_15;
let _e1931 = local_16;
let _e1933 = local_17;
let _e1937 = local_18;
let _e1939 = local_19;
let _e1941 = local_20;
let _e1946 = swDim;
let _e1950 = swDim;
let _e1953 = mix(mix(mix(mix(mix(_e1927, ((mix(_e1801, vec3<f32>(0.119f, 0.084f, 0.063f), vec3(_e1802)) * _e1805) * (0.7f + (0.2f * _e1807))), vec3<f32>(_e1929, _e1931, _e1933)), ((mix(mix(_e1787, vec3<f32>(0.5f, 0.2f, 0.12f), vec3(_e1788)), ((_e1791 * _e1791) * 0.25f), vec3((0.9f * _e1794))) * _e1798) * 0.35f), vec3<f32>(_e1937, _e1939, _e1941)), ((_e1675 + ((((_e1685.xyz * _e1688) * 0.3f) * (0.3f + _e1692)) * (0.4f + (0.6f * _e1568)))) * (((_e1772 * (0.7f + (0.3f * _e1774))) * _e1595) + (_e1779 * ((((_e1771 * _e1771) * 1.25f) * _e1595) + (_e1762 + ((_e1737 * exp(((-(_e1740) * _e1740) * 12f))) * (0.1f + (0.4f * _e1735)))))))), vec3(_e1506)), (vec3<f32>(0.16f, 0.08f, 0.05f) * _e1946), vec3((_e1872 * _e1922))), (((mix(vec3<f32>(0.16f, 0.1f, 0.04f), vec3<f32>(0.75f, 0.55f, 0.22f), vec3(clamp((0.5f + (0.6f * dot(_e1879, vec3<f32>(_e1543.x, _e1543.y, 0.4f)))), 0f, 1f))) + ((vec3<f32>(1f, 0.9f, 0.65f) * (_e1888 * _e1888)) * (0.4f + (2.5f * _e1899)))) * (1f - ((0.6f * _e1908) * step(_e1859, 0.8f)))) * _e1950), vec3((_e1872 * _e1918)));
phi_6204_ = _e1953;
if _e1519 {
let _e1955 = swAmb;
let _e1956 = swB;
let _e1962 = local_21;
let _e1965 = local_22;
phi_6204_ = mix(_e1953, ((_e1953 * 0.5f) + (mix(_e605, _e1955, vec3(_e1956)) * 0.22f)), vec3((_e1534 * max(max(_e1506, _e1962), _e1965))));
}
let _e1971 = phi_6204_;
let _e1972 = swD;
let _e1979 = swA;
let _e1982 = local_23;
let _e1983 = max(_e1506, _e1982);
let _e1988 = local_24;
let _e1993 = local_25;
param_180 = vec3<f32>(0.97f, 0.97f, 0.97f);
param_181 = vec3<f32>(1f, 0.88f, 0.78f);
param_182 = vec3<f32>(0.6f, 0.68f, 0.8f);
let _e1995 = swDay_f((&param_180), (&param_181), (&param_182));
let _e1996 = swDim;
let _e1998 = swEa;
let _e2007 = given.uTexture;
let _e2011 = given.uKeys;
let _e2014 = (*p_6);
param_183 = _e2014;
param_184 = 0.075f;
param_185 = 1f;
param_186 = ((0.02f + (0.3f * _e2007)) + (0.25f * _e2011));
param_187 = 1f;
let _e2015 = swAir_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187));
if _e604 {
let _e2016 = (*p_6)[0u];
param_188 = fract((_e2016 * 1.7f));
param_189 = 0.5f;
let _e2019 = swRag_f((&param_188), (&param_189));
phi_6309_ = _e2019;
} else {
param_190 = 0.8f;
let _e2020 = swStraw_f((&param_190));
phi_6309_ = _e2020;
}
let _e2022 = phi_6309_;
let _e2023 = swAmb;
let _e2024 = swKey;
let _e2031 = swSnow;
let _e2033 = swD;
let _e2035 = local_26;
param_191 = 0.6f;
param_192 = -0.1f;
param_193 = (_e2033 * max(_e1983, _e2035));
let _e2038 = swFall_f((&param_191), (&param_192), (&param_193));
let _e2042 = swSnow;
let _e2044 = (*p_6);
param_194 = _e2044;
param_195 = 0.04f;
param_196 = 3f;
param_197 = (0.8f * _e2042);
param_198 = 0f;
let _e2045 = swAir_f((&param_194), (&param_195), (&param_196), (&param_197), (&param_198));
let _e2046 = (*p_6);
let _e2048 = swSnow;
param_199 = (_e2046 + vec2<f32>(0.2f, 0.2f));
param_200 = 0.095f;
param_201 = 4f;
param_202 = (0.6f * _e2048);
param_203 = 0f;
let _e2050 = swAir_f((&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
return mix(mix(mix(mix(mix(_e1971, _e605, vec3((((exp((_e1972 * -11f)) * (0.6f - (0.4f * _e1794))) * _e1979) * _e1983))), mix(_e1995, (vec3<f32>(0.75f, 0.6f, 0.4f) * _e1996), vec3((0.7f * _e1998))), vec3(clamp(((_e1993 * (1f - (_e1983 * step(_e1507, _e1988)))) * 0.85f), 0f, 1f))), (_e2022 * (_e2023 + (_e2024 * 0.5f))), vec3((_e2015 * 0.9f))), _e605, vec3(((0.35f * _e2031) * _e2038))), _e1995, vec3((0.85f * max(_e2045, _e2050))));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e499 = (*a_1);
let _e500 = cos(_e499);
let _e501 = (*a_1);
let _e502 = sin(_e501);
return mat2x2<f32>(vec2<f32>(_e500, -(_e502)), vec2<f32>(_e502, _e500));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_204: f32;
var phi_6644_: f32;
let _e502 = given.uStand[0u];
param_204 = _e502;
let _e503 = rot_f((&param_204));
let _e504 = (*p_7);
(*p_7) = (_e503 * _e504);
let _e508 = given.uBend[0u];
if (_e508 > 1.5f) {
let _e510 = (6.2831855f / _e508);
let _e511 = (*p_7);
let _e512 = length(_e511);
if (_e512 > 0.00001f) {
let _e515 = (*p_7)[1u];
let _e517 = (*p_7)[0u];
phi_6644_ = atan2(_e515, _e517);
} else {
phi_6644_ = 0f;
}
let _e520 = phi_6644_;
let _e527 = abs(((_e520 - (floor((_e520 / _e510)) * _e510)) - (3.1415927f / _e508)));
(*p_7) = (vec2<f32>(cos(_e527), sin(_e527)) * _e512);
}
let _e534 = given.uBend[1u];
let _e536 = (*p_7);
let _e537 = (*p_7);
let _e542 = (*p_7);
(*p_7) = (_e542 * max(0.2f, (1f + ((0.55f * _e534) * dot(_e536, _e537)))));
let _e546 = given.uBend[2u];
let _e549 = (*p_7)[1u];
let _e552 = given.uTime;
let _e556 = (*p_7)[1u];
let _e564 = (*p_7)[0u];
let _e569 = (*p_7)[0u];
let _e578 = (*p_7);
(*p_7) = (_e578 + (vec2<f32>((sin(((_e549 * 9f) + (_e552 * 0.53f))) + (0.6f * sin(((_e556 * 21f) - (_e552 * 0.71f))))), (sin(((_e564 * 8f) - (_e552 * 0.47f))) + (0.6f * sin(((_e569 * 19f) + (_e552 * 0.67f)))))) * (0.02f * _e546)));
let _e580 = (*p_7);
let _e583 = given.uStand[3u];
let _e587 = given.uStand;
return ((_e580 / vec2(_e583)) + _e587.yz);
}
fn main_1() {
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: vec3<f32>;
var param_208: vec2<f32>;
var param_209: vec3<f32>;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec2<f32>;
var phi_5572_: vec2<f32>;
var phi_5573_: vec3<f32>;
let _e507 = gl_FragCoord_1[0u];
let _e510 = given.uRes[1u];
let _e512 = gl_FragCoord_1[1u];
let _e514 = gl_FragCoord_1;
let _e519 = vec4<f32>(_e507, (_e510 - _e512), _e514.z, _e514.w).xy;
let _e521 = given.uRes;
let _e525 = ((_e519 - (_e521 * 0.5f)) / vec2(_e510));
let _e527 = given.uSize;
let _e530 = (_e525 / vec2((0.5f + _e527)));
let _e532 = given.uWorld;
let _e533 = (_e532 > 0.5f);
phi_5572_ = _e530;
if _e533 {
param_205 = _e530;
let _e534 = worldStand_f((&param_205));
phi_5572_ = _e534;
}
let _e536 = phi_5572_;
param_206 = _e536;
let _e537 = render_f((&param_206));
let _e538 = max(_e537, vec3<f32>(0f, 0f, 0f));
phi_5573_ = _e538;
if _e533 {
param_207 = _e538;
param_208 = _e525;
let _e539 = worldColour_f((&param_207), (&param_208));
phi_5573_ = _e539;
}
let _e541 = phi_5573_;
param_209 = _e541;
let _e543 = given.uHue;
param_210 = _e543;
let _e544 = hueShift_f((&param_209), (&param_210));
param_211 = _e544;
let _e545 = grade_f((&param_211));
let _e547 = given.uTime;
param_212 = (_e519 + vec2((fract(_e547) * 91.7f)));
let _e552 = hash21_f((&param_212));
let _e557 = clamp((_e545 + vec3(((_e552 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e557.x, _e557.y, _e557.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
