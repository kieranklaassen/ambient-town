struct boRun {
slope: f32,
k: f32,
shut: f32,
tail: f32,
r: f32,
de: f32,
d: vec2<f32>,
}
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
@group(0) @binding(0)
var<storage> given: U;
var<private> boU0_: f32;
var<private> boHi: i32;
var<private> boLo: i32;
var<private> boV: array<vec2<f32>, 23>;
var<private> boSun: vec3<f32>;
var<private> boSky: vec3<f32>;
var<private> boSunC: vec3<f32>;
var<private> boEdge: f32;
var<private> boOpen: f32;
var<private> boAlb: vec3<f32>;
var<private> boNrm: vec3<f32>;
var<private> boGive: vec3<f32>;
var<private> boMetal: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e516 = (*p);
(*p) = fract((_e516 * vec2<f32>(105.354f, 406.228f)));
let _e519 = (*p);
let _e520 = (*p);
let _e523 = (*p);
(*p) = (_e523 + vec2(dot(_e519, (_e520 + vec2<f32>(47.04f, 47.04f)))));
let _e527 = (*p)[0u];
let _e529 = (*p)[1u];
return fract((_e527 * _e529));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e516 = (*c);
let _e524 = (*c)[2u];
let _e528 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e516.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e528)) * _e524);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e518 = (*c_1);
let _e523 = (*c_1);
let _e529 = (*c_1)[2u];
let _e531 = (*c_1)[1u];
let _e534 = mix(vec4<f32>(_e518.z, _e518.y, -1f, 0.6666667f), vec4<f32>(_e523.y, _e523.z, 0f, -0.33333334f), vec4(step(_e529, _e531)));
q = _e534;
let _e537 = (*c_1)[0u];
let _e542 = (*c_1)[0u];
let _e547 = q[0u];
let _e548 = (*c_1)[0u];
r = mix(vec4<f32>(_e534.x, _e534.y, _e534.w, _e537), vec4<f32>(_e542, _e534.y, _e534.z, _e534.x), vec4(step(_e547, _e548)));
let _e553 = r[0u];
let _e555 = r[3u];
let _e557 = r[1u];
let _e559 = (_e553 - min(_e555, _e557));
let _e561 = r[2u];
let _e562 = r[3u];
let _e563 = r[1u];
let _e570 = r[0u];
let _e573 = r[0u];
return vec3<f32>(abs((_e561 + ((_e562 - _e563) / ((6f * _e559) + 0.000001f)))), (_e559 / (_e570 + 0.000001f)), _e573);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6445_: bool;
let _e520 = given.uCalm;
let _e521 = (_e520 <= 0f);
phi_6445_ = _e521;
if _e521 {
let _e523 = given.uPull;
phi_6445_ = (_e523 <= 0f);
}
let _e526 = phi_6445_;
if _e526 {
let _e527 = (*c_2);
return _e527;
}
let _e528 = (*c_2);
param = _e528;
let _e529 = gradeToHsv_f((&param));
h = _e529;
let _e531 = given.uArcMid;
let _e533 = given.uArcWide;
let _e535 = h[0u];
let _e543 = h[1u];
let _e546 = h[2u];
param_1 = vec3<f32>(fract((_e531 + (_e533 * sin((6.2831855f * (_e535 - 0.32f)))))), (_e543 * 0.9f), _e546);
let _e548 = gradeToRgb_f((&param_1));
let _e549 = (*c_2);
let _e551 = given.uPull;
(*c_2) = mix(_e549, _e548, vec3(_e551));
let _e554 = (*c_2);
let _e556 = (*c_2);
(*c_2) = mix(_e556, vec3(dot(_e554, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e520));
let _e560 = min(_e520, 0.5f);
let _e561 = (*c_2);
return ((_e561 * (1f - (0.2f * _e560))) + vec3((0.024f * _e560)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e517 = (*turn);
let _e518 = (_e517 * 6.2831855f);
let _e519 = cos(_e518);
let _e520 = (*c_3);
let _e522 = (*c_3);
let _e527 = (*c_3);
return (((_e520 * _e519) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e522) * sin(_e518))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e527)) * (1f - _e519)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e516 = (*c_4);
return dot(_e516, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6866_: f32;
var phi_6867_: vec3<f32>;
var phi_6868_: f32;
let _e520 = (*c_5);
let _e524 = given.uTouch[0u];
(*c_5) = (min(_e520, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e524)));
let _e528 = (*c_5);
let _e531 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e528, vec3((1f + (select(1.1f, 0.7f, (_e531 < 0f)) * _e531)))), vec3<f32>(0f, 0f, 0f));
let _e539 = (*c_5);
param_2 = _e539;
let _e540 = worldLight_f((&param_2));
let _e543 = given.uTouch[3u];
phi_6866_ = _e540;
if (_e543 > 0f) {
let _e545 = (*c_5);
(*c_5) = max((_e545 + vec3((_e543 * (1f - (2f * min(_e540, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e553 = (*c_5);
param_3 = _e553;
let _e554 = worldLight_f((&param_3));
phi_6866_ = _e554;
}
let _e556 = phi_6866_;
let _e558 = given.uToned;
if (_e558 > 0f) {
let _e560 = clamp(_e556, 0f, 1f);
if (_e560 < 0.5f) {
let _e564 = given.uTones[0i];
let _e567 = given.uTones[1i];
phi_6867_ = mix(_e564, _e567, vec3(smoothstep(0f, 0.5f, _e560)));
} else {
let _e573 = given.uTones[1i];
let _e576 = given.uTones[2i];
phi_6867_ = mix(_e573, _e576, vec3(smoothstep(0.5f, 1f, _e560)));
}
let _e581 = phi_6867_;
let _e582 = (*c_5);
(*c_5) = mix(_e582, _e581, vec3(_e558));
}
let _e585 = (*c_5);
param_4 = _e585;
let _e586 = worldLight_f((&param_4));
let _e588 = (*c_5);
let _e591 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e586), _e588, vec3((1f + (select(1.2f, 1f, (_e591 < 0f)) * _e591)))), vec3<f32>(0f, 0f, 0f));
let _e601 = given.uMist[3u];
if (_e601 > 0f) {
let _e604 = (*p_1)[1u];
let _e606 = clamp((0.5f + _e604), 0f, 1f);
let _e608 = given.uMistFrom;
if (_e608 < 0f) {
phi_6868_ = mix(1f, (1f - _e606), -(_e608));
} else {
phi_6868_ = mix(1f, _e606, _e608);
}
let _e615 = phi_6868_;
let _e616 = (*c_5);
let _e618 = given.uMist;
(*c_5) = mix(_e616, _e618.xyz, vec3(clamp((_e601 * mix(1f, (1.4f * _e615), abs(_e608))), 0f, 1f)));
}
let _e627 = (*c_5);
let _e629 = given.uEdge;
let _e630 = (*p_1);
return (_e627 * (1f - (_e629 * smoothstep(0.3f, 1.05f, length((_e630 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e516 = (*light);
(*light) = max(_e516, vec3<f32>(0f, 0f, 0f));
let _e518 = (*light);
let _e519 = (*light);
let _e523 = (*light);
(*light) = ((_e518 * (vec3<f32>(1f, 1f, 1f) + (_e519 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e523));
let _e526 = (*light);
return pow(_e526, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e516 = (*k);
(*k) = clamp(_e516, 0f, 4f);
let _e518 = (*k);
let _e520 = i32(floor(_e518));
let _e523 = given.uKind[_e520];
let _e528 = given.uKind[min((_e520 + 1i), 4i)];
let _e529 = (*k);
return mix(_e523, _e528, vec3(fract(_e529)));
}
fn boRod_f(q_1: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e518 = (*a);
let _e519 = (*q_1);
(*q_1) = (_e519 - _e518);
let _e521 = (*a);
let _e522 = (*b);
(*b) = (_e522 - _e521);
let _e524 = (*q_1);
let _e525 = (*b);
let _e526 = (*q_1);
let _e527 = (*b);
let _e529 = (*b);
let _e530 = (*b);
return length((_e524 - (_e525 * clamp((dot(_e526, _e527) / dot(_e529, _e530)), 0f, 1f))));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e516 = (*a_1);
let _e517 = cos(_e516);
let _e518 = (*a_1);
let _e519 = sin(_e518);
return mat2x2<f32>(vec2<f32>(_e517, -(_e519)), vec2<f32>(_e519, _e517));
}
fn boIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e517 = (*w);
let _e519 = (*w);
let _e520 = (*d);
return (1f - smoothstep(-(_e517), _e519, _e520));
}
fn boAt_f(d_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
let _e518 = (*d_1);
param_5 = _e518;
let _e519 = boEdge;
param_6 = _e519;
let _e520 = boIn_f((&param_5), (&param_6));
return _e520;
}
fn boLay_f(d_2: ptr<function, f32>, near: ptr<function, f32>, a_2: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, give: ptr<function, vec3<f32>>, metal: ptr<function, f32>, open: ptr<function, f32>) -> f32 {
var param_7: f32;
let _e523 = (*d_2);
param_7 = _e523;
let _e524 = boAt_f((&param_7));
let _e525 = boOpen;
let _e526 = (*near);
let _e528 = (*near);
let _e529 = (*d_2);
let _e533 = (*open);
boOpen = mix((_e525 * mix(1f, smoothstep(-(_e526), _e528, _e529), 0.6f)), _e533, _e524);
let _e535 = boAlb;
let _e536 = (*a_2);
let _e537 = vec3(_e524);
boAlb = mix(_e535, _e536, _e537);
let _e539 = boNrm;
let _e540 = (*n);
boNrm = mix(_e539, _e540, _e537);
let _e542 = boGive;
let _e543 = (*give);
boGive = mix(_e542, _e543, _e537);
let _e545 = boMetal;
let _e546 = (*metal);
boMetal = mix(_e545, _e546, _e524);
return _e524;
}
fn boNear_f(x: ptr<function, f32>) -> f32 {
let _e516 = (*x);
return abs((fract((_e516 + 0.5f)) - 0.5f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e521 = (*p_2);
let _e522 = floor(_e521);
let _e523 = (*p_2);
let _e524 = fract(_e523);
f = ((_e524 * _e524) * (vec2<f32>(3f, 3f) - (_e524 * 2f)));
param_8 = _e522;
let _e529 = hash21_f((&param_8));
param_9 = (_e522 + vec2<f32>(1f, 0f));
let _e531 = hash21_f((&param_9));
let _e533 = f[0u];
param_10 = (_e522 + vec2<f32>(0f, 1f));
let _e536 = hash21_f((&param_10));
param_11 = (_e522 + vec2<f32>(1f, 1f));
let _e538 = hash21_f((&param_11));
let _e539 = f[0u];
let _e542 = f[1u];
return mix(mix(_e529, _e531, _e533), mix(_e536, _e538, _e539), _e542);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_352_: bool;
var phi_359_: bool;
var phi_366_: bool;
let _e517 = (*uv)[0u];
let _e518 = (_e517 < 0f);
phi_352_ = _e518;
if !(_e518) {
let _e520 = (*uv)[0u];
phi_352_ = (_e520 > 1f);
}
let _e523 = phi_352_;
phi_359_ = _e523;
if !(_e523) {
let _e526 = (*uv)[1u];
phi_359_ = (_e526 < 0f);
}
let _e529 = phi_359_;
phi_366_ = _e529;
if !(_e529) {
let _e532 = (*uv)[1u];
phi_366_ = (_e532 > 1f);
}
let _e535 = phi_366_;
if _e535 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e536 = (*uv);
let _e537 = textureSample(uMapT, uMapS, _e536);
return _e537;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e516 = (*n_1);
return fract((sin((_e516 * 127.1f)) * 43758.547f));
}
fn boWorld_f(c_6: ptr<function, vec3<f32>>, lo: ptr<function, vec3<f32>>, hi: ptr<function, vec3<f32>>, v: ptr<function, f32>) -> vec3<f32> {
let _e519 = (*c_6);
let _e520 = (*lo);
let _e521 = (*v);
let _e526 = (*hi);
let _e527 = (*v);
return mix(mix(_e519, _e520, vec3(max(-(_e521), 0f))), _e526, vec3(max(_e527, 0f)));
}
fn boAir_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: f32;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: f32;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
let _e536 = given.uOwn[0i];
let _e540 = (*p_3);
let _e542 = length((_e540 - vec2<f32>(-0.34f, 0.2f)));
param_12 = vec3<f32>(1.05f, 0.78f, 0.52f);
param_13 = vec3<f32>(0.06f, 0.09f, 0.19f);
param_14 = vec3<f32>(0.82f, 0.88f, 0.92f);
param_15 = _e536;
let _e543 = boWorld_f((&param_12), (&param_13), (&param_14), (&param_15));
param_16 = vec3<f32>(0.34f, 0.5f, 0.66f);
param_17 = vec3<f32>(0.008f, 0.012f, 0.04f);
param_18 = vec3<f32>(0.4f, 0.58f, 0.78f);
param_19 = _e536;
let _e544 = boWorld_f((&param_16), (&param_17), (&param_18), (&param_19));
let _e546 = (*p_3)[1u];
let _e549 = mix(_e543, _e544, vec3(smoothstep(-0.05f, 0.6f, _e546)));
let _e553 = given.uOwn[7i];
param_20 = vec3<f32>(0.6f, 0.34f, 0.14f);
param_21 = vec3<f32>(0.1f, 0.13f, 0.2f);
param_22 = vec3<f32>(0.3f, 0.3f, 0.3f);
param_23 = _e536;
let _e562 = boWorld_f((&param_20), (&param_21), (&param_22), (&param_23));
param_24 = vec3<f32>(2f, 1.5f, 0.8f);
param_25 = vec3<f32>(0.8f, 0.85f, 0.9f);
param_26 = vec3<f32>(0f, 0f, 0f);
param_27 = _e536;
let _e569 = boWorld_f((&param_24), (&param_25), (&param_26), (&param_27));
let _e571 = given.uPad;
param_28 = (_e542 - 0.055f);
param_29 = 0.004f;
let _e576 = boIn_f((&param_28), (&param_29));
return ((mix(_e549, (_e549 * vec3<f32>(1.15f, 0.9f, 0.75f)), vec3(((0.5f * max(_e553, 0f)) * (1f - max(-(_e536), 0f))))) + ((_e562 * (1f - (0.7f * max(_e536, 0f)))) * exp((_e542 * -5f)))) + ((_e569 * (0.7f + (0.3f * _e571))) * _e576));
}
fn boFront_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd: vec3<f32>;
var tx: vec3<f32>;
var at: vec2<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var q_2: vec2<f32>;
var param_35: f32;
var param_36: f32;
var m: vec4<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: f32;
var u: vec2<f32>;
var param_46: f32;
var param_47: f32;
var wf: vec2<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: f32;
var d_3: vec2<f32>;
var q_3: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: f32;
var q_4: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: f32;
var param_139: f32;
var m_1: vec4<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: vec3<f32>;
var phi_6831_: i32;
var phi_6858_: f32;
var phi_6840_: f32;
var phi_6837_: f32;
var phi_6836_: f32;
var phi_6852_: f32;
var phi_6838_: f32;
var phi_6842_: vec3<f32>;
var phi_6843_: vec3<f32>;
var phi_6859_: vec3<f32>;
var phi_6845_: vec3<f32>;
var phi_6832_: i32;
var phi_6833_: f32;
var phi_6834_: f32;
var phi_6835_: i32;
let _e684 = given.uOwn[0i];
let _e686 = max(-(_e684), 0f);
let _e689 = given.uOwn[4i];
let _e697 = given.uTime;
let _e701 = (((-0.46f - (0.26f * min(_e689, 0f))) - (0.16f * max(_e689, 0f))) + (0.02f * sin((_e697 * 0.041f))));
let _e703 = (1f + (0.28f * _e689));
let _e704 = (*p_4);
let _e705 = vec2(_e703);
let _e709 = ((_e704 / _e705) + vec2<f32>(0f, (0.06f * _e689)));
let _e712 = vec3<f32>(_e709.x, _e709.y, 1.5f);
rd = _e712;
let _e715 = vec3<f32>(cos(_e701), 0f, sin(_e701));
tx = _e715;
let _e717 = tx[2u];
let _e720 = tx[0u];
let _e722 = dot(_e712, vec3<f32>(-(_e717), 0f, _e720));
let _e723 = tx[0u];
let _e725 = ((1.5f * _e723) / _e722);
let _e727 = given.uHits;
let _e729 = (1f - _e727);
let _e731 = tx[2u];
let _e733 = dot(_e712, _e715);
let _e737 = rd[1u];
let _e739 = vec2<f32>(((-1.5f * _e731) + (_e733 * _e725)), (_e737 * _e725));
at = _e739;
let _e740 = rd[1u];
let _e743 = (vec2<f32>(_e733, _e740) / vec2(_e722));
let _e746 = given.uRes[1u];
boEdge = ((_e725 / (_e746 * _e703)) * 1.2f);
param_30 = vec3<f32>(0.15f, 0.24f, 0.2f);
param_31 = vec3<f32>(0.28f, 0.06f, 0.05f);
param_32 = vec3<f32>(0.46f, 0.5f, 0.5f);
let _e752 = given.uOwn[1i];
param_33 = _e752;
let _e753 = boWorld_f((&param_30), (&param_31), (&param_32), (&param_33));
let _e757 = given.uOwn[7i];
let _e758 = abs(_e757);
let _e759 = (1f - _e758);
boAlb = ((_e753 * 0.3f) * _e759);
boNrm = vec3<f32>(0f, 0f, 1f);
boGive = vec3<f32>(0f, 0f, 0f);
let _e761 = (_e757 != 0f);
if _e761 {
let _e763 = (*p_4);
param_34 = ((_e763 / _e705) - vec2<f32>(0f, 0.07f));
let _e766 = boAir_f((&param_34));
boGive = (_e766 * (_e758 * 0.8f));
}
boMetal = 0f;
boOpen = 0.5f;
phi_6831_ = 0i;
loop {
let _e769 = phi_6831_;
if (_e769 < 2i) {
let _e771 = f32(_e769);
let _e776 = given.uOwn[2i];
let _e779 = ((0.118f - (0.024f * _e771)) * exp2((-0.6f * _e776)));
let _e780 = (0.1f * _e771);
q_2 = (_e739 - (_e743 * (0.03f + _e780)));
let _e785 = q_2[0u];
let _e787 = (0.5f * _e771);
let _e788 = ((_e785 / _e779) + _e787);
let _e789 = floor(_e788);
let _e792 = (((_e789 + 0.5f) - _e787) * _e779);
let _e794 = (70f * _e771);
param_35 = ((_e789 + 31f) + _e794);
let _e796 = hash11_f((&param_35));
let _e801 = (0.5f + (0.5f * cos(((_e792 * 8.5f) + 1f))));
let _e803 = ((_e788 - _e789) - 0.5f);
let _e804 = abs(_e803);
let _e806 = (_e789 + 8f);
let _e814 = given.uBands[i32((_e806 - (floor((_e806 / 16f)) * 16f)))];
let _e817 = given.uOwn[3i];
let _e838 = ((((0.42f - (0.22f * _e771)) - (((1f + (0.8f * min(_e817, 0f))) + (0.6f * max(_e817, 0f))) * ((0.06f + (0.19f * _e801)) + (0.24f * abs(((_e792 - 0.16f) - _e780)))))) + (0.05f * _e796)) + (0.02f * _e814));
let _e842 = ((-0.13f - (0.05f * _e771)) - (0.08f * _e801));
let _e845 = q_2[1u];
let _e850 = given.uOwn[6i];
let _e851 = abs(_e850);
let _e852 = (1f - _e851);
let _e853 = (smoothstep(0f, 0.16f, ((_e842 - 0.035f) - _e845)) * _e852);
let _e854 = mix(0.46f, 0.09f, _e853);
let _e856 = clamp((_e803 / _e854), -1f, 1f);
let _e860 = (_e850 < 0f);
phi_6858_ = sqrt((1f - (_e856 * _e856)));
phi_6840_ = _e856;
phi_6837_ = _e838;
phi_6836_ = _e854;
if _e860 {
let _e868 = max(-(_e850), 0f);
let _e869 = mix(_e856, (clamp((floor(((_e856 * 1.5f) + 0.5f)) * 0.6666667f), -1f, 1f) * 0.85f), _e868);
phi_6858_ = sqrt((1f - (_e869 * _e869)));
phi_6840_ = _e869;
phi_6837_ = (_e838 + ((_e868 * 0.16f) * (_e796 - 0.5f)));
phi_6836_ = mix(_e854, 0.5f, _e868);
}
let _e879 = phi_6858_;
let _e881 = phi_6840_;
let _e883 = phi_6837_;
let _e885 = phi_6836_;
let _e886 = (_e850 > 0f);
phi_6852_ = _e885;
phi_6838_ = _e883;
if _e886 {
let _e889 = max(_e850, 0f);
param_36 = ((_e789 + 7f) + _e771);
let _e893 = hash11_f((&param_36));
phi_6852_ = mix(_e885, (0.4f + (0.1f * _e796)), _e889);
phi_6838_ = (_e883 + (_e889 * ((0.1f * _e893) + _e779)));
}
let _e899 = phi_6852_;
let _e901 = phi_6838_;
let _e903 = max(_e901, (_e842 + 0.14f));
let _e906 = q_2[1u];
param_37 = vec2<f32>((0.5f + (_e792 * 0.5263158f)), (0.5f - _e906));
let _e909 = piece_f((&param_37));
m = _e909;
let _e918 = select(vec3<f32>(0.74f, 0.64f, 0.46f), vec3<f32>(0.56f, 0.38f, 0.13f), vec3((fract((((_e789 * 0.5f) + 0.25f) + (0.5f * step(0.55f, _e801)))) < 0.5f)));
phi_6842_ = _e918;
if _e860 {
let _e923 = q_2[1u];
param_38 = vec2<f32>((_e788 * 7f), (_e923 * 9f));
let _e926 = noise_f((&param_38));
let _e930 = q_2[1u];
param_39 = (((_e930 * 4f) + (_e796 * 9f)) + (0.2f * _e881));
let _e936 = boNear_f((&param_39));
param_40 = (_e936 - 0.03f);
param_41 = 0.03f;
let _e938 = boIn_f((&param_40), (&param_41));
phi_6842_ = mix(_e918, (((vec3<f32>(0.34f, 0.33f, 0.31f) * (0.5f + (0.7f * _e796))) * (0.6f + (0.7f * _e926))) * (1f - (0.5f * _e938))), vec3(max(-(_e850), 0f)));
}
let _e947 = phi_6842_;
let _e948 = max(_e850, 0f);
let _e950 = ((_e948 * 1.5f) * _e779);
let _e952 = q_2[1u];
let _e954 = (_e948 * step((_e903 - _e950), _e952));
phi_6843_ = _e947;
if _e886 {
let _e963 = q_2[1u];
phi_6843_ = mix(mix(_e947, (vec3<f32>(0.62f, 0.52f, 0.4f) * (0.6f + (0.5f * _e796))), vec3(_e948)), (mix(vec3<f32>(0.34f, 0.15f, 0.1f), vec3<f32>(0.16f, 0.2f, 0.24f), vec3(step(0.5f, _e796))) * (0.8f + (0.3f * step(0.5f, fract((_e963 * 90f)))))), vec3(_e954));
}
let _e973 = phi_6843_;
param_42 = _e973;
param_43 = (vec3<f32>(0.08f, 0.12f, 0.24f) + (_e973 * 0.25f));
param_44 = (vec3<f32>(0.52f, 0.16f, 0.1f) + (_e973 * 0.15f));
let _e980 = given.uOwn[5i];
param_45 = _e980;
let _e981 = boWorld_f((&param_42), (&param_43), (&param_44), (&param_45));
let _e983 = q_2[1u];
u = vec2<f32>((_e804 * _e779), (_e983 - _e842));
let _e986 = q_2[1u];
let _e993 = u[1u];
param_46 = (min(abs((abs(((_e986 - _e903) + 0.05f)) - 0.012f)), abs((_e993 - 0.12f))) - 0.004f);
let _e999 = boAt_f((&param_46));
let _e1008 = ((mix(_e981, vec3<f32>(0.48000002f, 0.1764f, 0.078f), vec3(((0.7f * _e852) * _e999))) * (0.9f + (0.2f * _e796))) * (0.6f + (0.4f * _e771)));
let _e1009 = _e909.xyz;
let _e1012 = m[3u];
let _e1018 = m[3u];
let _e1023 = mix(_e1008, (_e1008 * (vec3<f32>(0.3f, 0.3f, 0.3f) + ((_e1009 * 1.5f) / vec3(max(_e1012, 0.01f))))), vec3((clamp((_e1018 * 1.3f), 0f, 1f) * 0.75f)));
let _e1025 = u[0u];
let _e1026 = (0.27f * _e779);
let _e1028 = u[1u];
let _e1031 = u[1u];
param_47 = max((_e1025 - _e1026), max((-0.022f - _e1028), (_e1031 - 0.012f)));
let _e1035 = boAt_f((&param_47));
let _e1039 = (_e1035 * (1f - max(-(_e850), 0f)));
phi_6859_ = vec3<f32>(0f, 0f, 0f);
phi_6845_ = _e1023;
if _e886 {
let _e1042 = q_2[1u];
let _e1044 = vec2<f32>(((_e788 * 4f) + 0.5f), (_e1042 * 22f));
let _e1045 = floor(_e1044);
wf = abs(((_e1044 - _e1045) - vec2<f32>(0.5f, 0.5f)));
let _e1052 = wf[0u];
let _e1055 = wf[1u];
param_48 = (max((_e1052 - 0.22f), ((_e1055 - 0.28f) * 1.6f)) * 0.04f);
let _e1060 = boAt_f((&param_48));
let _e1062 = q_2[1u];
let _e1066 = (((_e948 * (1f - _e954)) * _e1060) * step(_e1062, (_e903 - (1.8f * _e779))));
param_49 = (_e1045 + vec2(_e794));
let _e1072 = hash21_f((&param_49));
let _e1084 = given.uEnergy;
phi_6859_ = (((((vec3<f32>(1f, 0.62f, 0.25f) * step(0.7f, _e1072)) * ((0.15f + (0.4f * _e686)) + (0.5f * _e814))) + (_e1009 * 0.6f)) * _e1066) * (0.4f + _e1084));
phi_6845_ = (_e1023 * (1f - (0.7f * _e1066)));
}
let _e1088 = phi_6859_;
let _e1090 = phi_6845_;
let _e1092 = u[0u];
let _e1094 = u[1u];
let _e1096 = u[1u];
let _e1098 = u[0u];
param_50 = max((_e1092 - _e1026), max(-(_e1094), ((_e1096 - 0.1f) + (_e1098 * 2.4f))));
let _e1103 = boAt_f((&param_50));
let _e1117 = (1f - _e1039);
let _e1121 = q_2[1u];
let _e1134 = given.uDrone;
let _e1146 = given.uEnergy;
let _e1155 = given.uKind[4i];
let _e1163 = (abs((_e792 - 0.1f)) - (1.1f * _e729));
param_51 = max(((_e804 - _e899) * _e779), (((_e1121 - _e903) - ((0.012f * _e879) * _e852)) + (_e950 * (_e804 * 2.0833335f))));
param_52 = 0.03f;
param_53 = (_e1090 * ((1f - ((0.3f * _e852) * _e1103)) * (1f - (0.98f * _e1039))));
param_54 = vec3<f32>(_e881, (-0.1f * _e853), (_e879 + 0.05f));
param_55 = (((((((vec3<f32>(1f, 0.62f, 0.25f) * _e1039) * ((0.04f * _e1134) + ((0.05f * _e814) * _e814))) + (((_e1009 * 0.2f) + (vec3<f32>(0.3f, 0.2f, 0.1f) * _e814)) * ((exp((((-0.35f - _e881) * (_e881 + 0.35f)) * 10f)) * (1f - _e853)) * _e1117))) * _e1146) * (1f - (0.7f * _e851))) + _e1088) + ((((mix(vec3<f32>(1f, 0.62f, 0.25f), _e1155, vec3<f32>(0.5f, 0.5f, 0.5f)) * (_e851 * _e727)) * 0.8f) * _e879) * exp(((-30f * _e1163) * _e1163))));
param_56 = ((0.5f * _e1117) * _e852);
param_57 = ((0.5f + _e787) * (0.45f + (0.55f * _e879)));
let _e1175 = boLay_f((&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56), (&param_57));
continue;
} else {
break;
}
continuing {
phi_6831_ = (_e769 + 1i);
}
}
phi_6832_ = 0i;
loop {
let _e1178 = phi_6832_;
if (_e1178 < 5i) {
let _e1180 = f32(_e1178);
let _e1182 = (0.2f + (0.27f * _e1180));
let _e1186 = (0.5f - (0.05f * abs((_e1180 - 1.8f))));
let _e1189 = vec2<f32>(cos(_e1182), sin(_e1182));
d_3 = _e1189;
let _e1192 = ((_e739 - (_e743 * 0.24f)) + vec2<f32>(0.8f, 0.36f));
let _e1195 = d_3[1u];
let _e1198 = d_3[0u];
let _e1201 = vec2<f32>(dot(_e1192, _e1189), dot(_e1192, vec2<f32>(-(_e1195), _e1198)));
q_3 = _e1201;
let _e1203 = q_3[0u];
let _e1205 = clamp((_e1203 / _e1186), 0f, 1f);
let _e1208 = (_e1205 * _e1205);
let _e1209 = (_e1208 * _e1208);
let _e1212 = ((0.007f + (0.013f * _e1205)) + ((0.045f * _e1209) * _e1209));
let _e1214 = q_3[1u];
let _e1216 = clamp((_e1214 / _e1212), -1f, 1f);
let _e1220 = length(((_e1201 - vec2<f32>(_e1186, 0f)) * vec2<f32>(2.4f, 1f)));
let _e1222 = q_3[1u];
let _e1225 = q_3[0u];
let _e1232 = given.uOwn[6i];
let _e1234 = (0.3f * abs(_e1232));
let _e1236 = d_3[1u];
let _e1239 = d_3[0u];
param_58 = (min(max((abs(_e1222) - _e1212), (_e1225 - _e1186)), (_e1220 - 0.065f)) + _e1234);
param_59 = 0.03f;
param_60 = vec3<f32>(0.6f, 0.39f, 0.12f);
param_61 = vec3<f32>((-(_e1236) * _e1216), (_e1239 * _e1216), sqrt((1.02f - (_e1216 * _e1216))));
param_62 = vec3<f32>(0f, 0f, 0f);
param_63 = 1f;
param_64 = 1f;
let _e1245 = boLay_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
let _e1249 = given.uKind[3i];
let _e1252 = given.uPhrase;
let _e1255 = given.uEnergy;
param_65 = ((_e1220 - 0.056f) + _e1234);
param_66 = 0.002f;
param_67 = vec3<f32>(0.05f, 0.03f, 0.02f);
param_68 = vec3<f32>(0f, 0f, 1f);
param_69 = (((mix(vec3<f32>(1f, 0.62f, 0.25f), _e1249, vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1252) * (0.2f + (0.5f * _e1255))) * clamp(((0.056f - _e1220) * 17f), 0f, 1f));
param_70 = 0f;
param_71 = 1f;
let _e1263 = boLay_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
continue;
} else {
break;
}
continuing {
phi_6832_ = (_e1178 + 1i);
}
}
q_4 = (_e739 - (_e743 * 0.2f));
let _e1268 = q_4[1u];
let _e1271 = q_4[0u];
let _e1276 = q_4[0u];
let _e1281 = (((_e1268 + 0.3f) + (0.022f * cos((_e1271 * 14f)))) + (0.02f * cos(((_e1276 * 28f) + 0.4f))));
let _e1286 = given.uDrone;
let _e1294 = q_4[1u];
let _e1301 = ((fract(((_e1294 + 0.7f) / (0.034f + (0.0085f * ((0.05f * sin((_e697 * 0.21f))) + ((0.25f * _e1286) * (0.6f + (0.4f * sin((_e697 * 0.13f)))))))))) * 2f) - 1f);
let _e1302 = q_4[1u];
param_72 = (_e1302 + 0.378f);
param_73 = 0.002f;
let _e1304 = boIn_f((&param_72), (&param_73));
param_74 = (abs((_e1281 + 0.022f)) - 0.005f);
let _e1308 = boAt_f((&param_74));
param_75 = _e1281;
param_76 = 0.05f;
param_77 = mix(mix(_e753, vec3<f32>(0.6f, 0.49f, 0.3f), vec3(_e1308)), vec3<f32>(0.26f, 0.13f, 0.08f), vec3(_e1304));
param_78 = vec3<f32>(0f, mix(0.2f, _e1301, _e1304), 1f);
param_79 = vec3<f32>(0f, 0f, 0f);
param_80 = 0f;
param_81 = mix(1f, (1f - (0.65f * abs(_e1301))), _e1304);
let _e1319 = boLay_f((&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
if _e761 {
let _e1321 = at[1u];
let _e1324 = ((_e1321 + 0.3f) + (0.35f * _e759));
let _e1325 = at[1u];
let _e1327 = max((-0.3f - _e1325), 0f);
let _e1328 = (_e1327 + 0.06f);
let _e1331 = at[0u];
param_82 = (vec2<f32>((_e1331 * 5f), (2.1f / _e1328)) + (vec2<f32>(0.06f, 0.16f) * _e697));
let _e1337 = noise_f((&param_82));
let _e1339 = at[0u];
param_83 = (vec2<f32>((_e1339 * 15f), (18.199999f / _e1328)) - (vec2<f32>(0.05f, 0.5f) * _e697));
let _e1345 = noise_f((&param_83));
let _e1347 = ((0.6f * _e1337) + (0.4f * _e1345));
let _e1348 = at[0u];
let _e1349 = (_e1347 - 0.5f);
let _e1351 = (_e1348 + (0.03f * _e1349));
let _e1354 = given.uOwn[3i];
param_84 = (((_e1327 * 0.9f) - (0.66f - (((1f + (0.8f * min(_e1354, 0f))) + (0.6f * max(_e1354, 0f))) * ((0.15f + (0.1f * cos(((_e1351 * 8.5f) + 1f)))) + (0.24f * abs((_e1351 - 0.16f))))))) + ((0.9f * _e1349) * _e1327));
param_85 = (0.03f + (0.2f * _e1327));
let _e1379 = boIn_f((&param_84), (&param_85));
let _e1381 = (*p_4)[0u];
param_86 = vec2<f32>(((_e1381 / _e703) + (0.1f * _e1349)), (0.02f + (_e1327 * 1.2f)));
let _e1388 = boAir_f((&param_86));
let _e1389 = (_e1388 * 0.8f);
let _e1390 = at[0u];
param_87 = vec2<f32>(((_e1390 * 3f) + (_e1327 * 4f)), (_e1327 * 60f));
let _e1396 = noise_f((&param_87));
let _e1400 = max(_e757, 0f);
phi_6833_ = _e1324;
if (_e757 > 0f) {
let _e1404 = at[0u];
param_88 = vec2<f32>((_e1404 * 2.5f), 3f);
let _e1407 = noise_f((&param_88));
phi_6833_ = (_e1324 + (((0.05f * _e1407) * _e1400) - 0.03f));
}
let _e1413 = phi_6833_;
param_89 = (floor((_e1351 * 22.222221f)) + 4f);
let _e1422 = hash11_f((&param_89));
let _e1427 = given.uOwn[6i];
param_90 = _e1413;
param_91 = 0.05f;
param_92 = mix(vec3<f32>(0.02f, 0.035f, 0.04f), (vec3<f32>(0.6f, 0.45f, 0.28f) * (0.75f + (0.35f * _e1396))), vec3(_e1400));
param_93 = vec3<f32>((0.2f * _e1349), 0.8f, 0.6f);
param_94 = (((mix(_e1389, ((_e753 * 0.1f) + ((((((vec3<f32>(0.12f, 0.0744f, 0.03f) * step(0.62f, _e1422)) * max(_e1427, 0f)) * smoothstep(0.3f, 0.75f, _e1347)) * exp((_e1327 * -5f))) * 4f) * _e686)), vec3((max(_e1379, 0.4f) * 0.85f))) * (0.55f + (0.5f * _e1347))) + ((_e1389 * 0.2f) * smoothstep(0.62f, 0.8f, _e1347))) * max(-(_e757), 0f));
param_95 = 0f;
param_96 = 1f;
let _e1451 = boLay_f((&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
}
q_4 = (_e739 - (_e743 * 0.26f));
let _e1454 = q_4[0u];
let _e1457 = clamp(floor((_e1454 * 11.764706f)), -3f, 3f);
let _e1459 = (0.03f - (0.0022f * _e1457));
let _e1461 = given.uKeys;
param_97 = ((0.25f * _e1461) * sin(((_e697 * 5f) + (_e1457 * 2.1f))));
let _e1468 = rot_f((&param_97));
let _e1469 = q_4;
q_4 = ((_e1468 * (_e1469 - vec2<f32>(((_e1457 + 0.5f) * 0.085f), -0.275f))) + vec2<f32>(0f, _e1459));
let _e1477 = q_4[1u];
let _e1478 = (_e1477 / _e1459);
if (_e1478 > 0f) {
phi_6834_ = (0.72f * sqrt(max((1f - (_e1478 * _e1478)), 0f)));
} else {
phi_6834_ = (0.72f + ((0.36f * _e1478) * _e1478));
}
let _e1489 = phi_6834_;
let _e1490 = (_e1459 * _e1489);
let _e1491 = q_4[0u];
let _e1494 = clamp((_e1491 / max(_e1490, 0.001f)), -1f, 1f);
let _e1495 = q_4[0u];
let _e1498 = q_4[1u];
let _e1502 = q_4[1u];
let _e1507 = given.uOwn[6i];
let _e1508 = abs(_e1507);
let _e1509 = (0.1f * _e1508);
let _e1518 = given.uEnergy;
param_98 = (max(max((abs(_e1495) - _e1490), (-(_e1498) - _e1459)), (_e1502 - _e1459)) + _e1509);
param_99 = 0.02f;
param_100 = vec3<f32>(0.6f, 0.39f, 0.12f);
param_101 = vec3<f32>(_e1494, (0.5f * _e1478), sqrt((1.05f - (_e1494 * _e1494))));
param_102 = ((((vec3<f32>(1f, 0.62f, 0.25f) * _e1461) * _e1518) * 0.5f) * clamp((0.6f - _e1494), 0f, 1f));
param_103 = 1f;
param_104 = 1f;
let _e1524 = boLay_f((&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
phi_6835_ = 0i;
loop {
let _e1526 = phi_6835_;
if (_e1526 < 2i) {
let _e1528 = f32(_e1526);
let _e1529 = (0.06f * _e1528);
let _e1530 = (0.155f - _e1529);
let _e1539 = ((_e739 - (_e743 * (0.28f + (0.04f * _e1528)))) - vec2<f32>((0.66f - (0.255f * _e1528)), (-0.24f - _e1529)));
q_4 = _e1539;
let _e1540 = length(_e1539);
let _e1542 = (_e1540 - (_e1530 * _e729));
let _e1545 = (_e1540 - (_e1530 * 0.86f));
let _e1547 = smoothstep(0f, 0.02f, abs(_e1545));
let _e1548 = (vec2<f32>(-0.9f, 1.05f) * _e1530);
param_105 = ((0.55f + (0.2f * _e1528)) * ((4f * _e727) * _e729));
let _e1552 = rot_f((&param_105));
let _e1555 = (_e1548 + ((_e1552 * vec2<f32>(0.85f, -0.95f)) * _e1530));
let _e1557 = (0.3f * _e1508);
let _e1559 = q_4;
let _e1562 = ((_e1559 / vec2(_e1530)) * 0.6f);
param_106 = ((_e1540 - _e1530) + _e1557);
param_107 = 0.06f;
param_108 = vec3<f32>(0.36f, 0.08f, 0.05f);
param_109 = vec3<f32>(_e1562.x, _e1562.y, 1f);
param_110 = vec3<f32>(0f, 0f, 0f);
param_111 = 0f;
param_112 = (0.4f + (0.6f * _e1547));
let _e1568 = boLay_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
let _e1576 = given.uKind[4i];
param_113 = (_e1545 + _e1557);
param_114 = 0.004f;
param_115 = (vec3<f32>(0.8f, 0.66f, 0.45f) * (1f - (0.25f * smoothstep(0f, _e1530, _e1540))));
param_116 = vec3<f32>(0f, 0f, 1f);
param_117 = ((mix(vec3<f32>(1f, 0.62f, 0.25f), _e1576, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e727) * (0.1f + (0.45f * exp(((_e1542 * -50f) * (_e1542 * 50f))))));
param_118 = 0f;
param_119 = (0.7f + (0.3f * _e1547));
let _e1587 = boLay_f((&param_113), (&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
let _e1588 = q_4;
param_120 = _e1588;
param_121 = _e1548;
param_122 = _e1555;
let _e1589 = boRod_f((&param_120), (&param_121), (&param_122));
let _e1592 = q_4;
param_123 = _e1592;
param_124 = _e1548;
param_125 = (_e1548 + (vec2<f32>(0.4f, 0.5f) * _e1530));
let _e1593 = boRod_f((&param_123), (&param_124), (&param_125));
param_126 = ((min(_e1589, _e1593) - 0.006f) + _e1509);
param_127 = 0.02f;
param_128 = vec3<f32>(0.3f, 0.17f, 0.08f);
param_129 = vec3<f32>(0f, 0.3f, 1f);
param_130 = vec3<f32>(0f, 0f, 0f);
param_131 = 0.3f;
param_132 = 1f;
let _e1597 = boLay_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132));
let _e1598 = q_4;
let _e1599 = (_e1598 - _e1555);
let _e1603 = (_e1599 * vec2<f32>(50f, 50f));
param_133 = ((length(_e1599) - 0.02f) + _e1509);
param_134 = 0.02f;
param_135 = vec3<f32>(0.62f, 0.5f, 0.34f);
param_136 = vec3<f32>(_e1603.x, _e1603.y, 1f);
param_137 = vec3<f32>(0f, 0f, 0f);
param_138 = 0f;
param_139 = 1f;
let _e1607 = boLay_f((&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
continue;
} else {
break;
}
continuing {
phi_6835_ = (_e1526 + 1i);
}
}
let _e1611 = ((_e739 - (_e743 * 0.34f)) - vec2<f32>(0.06f, -0.74f));
q_4 = _e1611;
let _e1612 = length(_e1611);
let _e1613 = (_e1612 - 1.1f);
let _e1614 = q_4[0u];
let _e1615 = q_4[1u];
let _e1617 = atan2(_e1614, (_e1615 + 0.00001f));
let _e1620 = ((_e1617 * 8.276056f) + 0.5f);
let _e1621 = floor(_e1620);
let _e1623 = ((_e1620 - _e1621) - 0.5f);
let _e1627 = vec2<f32>((_e1623 * 0.13291354f), _e1613);
let _e1628 = length(_e1627);
let _e1629 = (_e1628 - 0.017f);
let _e1635 = (0.5f + (0.5f * sin(((_e1621 * 0.8f) - (_e697 * 0.55f)))));
let _e1636 = (_e1635 * _e1635);
param_140 = vec2<f32>((0.5f + (_e1621 * 0.0625f)), 0.5f);
let _e1640 = piece_f((&param_140));
m_1 = _e1640;
let _e1641 = (_e1621 + 20f);
param_141 = (_e1641 - (floor((_e1641 / 5f)) * 5f));
let _e1646 = kindColour_f((&param_141));
let _e1650 = m_1[3u];
let _e1654 = m_1[3u];
let _e1658 = mix(mix(vec3<f32>(1f, 0.62f, 0.25f), _e1646, vec3<f32>(0.5f, 0.5f, 0.5f)), (_e1640.xyz / vec3(max(_e1650, 0.01f))), vec3((clamp(_e1654, 0f, 1f) * 0.4f)));
let _e1660 = (_e1658 * (_e1658 * 1.3f));
param_142 = ((1.0450001f - _e1612) + (3f * _e1508));
param_143 = 0.16f;
param_144 = (_e753 * 0.4f);
param_145 = vec3<f32>(0f, 0f, 1f);
param_146 = vec3<f32>(0f, 0f, 0f);
param_147 = 0f;
param_148 = 1f;
let _e1665 = boLay_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
let _e1666 = abs(_e1613);
param_149 = (abs((_e1666 - 0.044f)) - 0.006f);
let _e1673 = boAt_f((&param_149));
param_150 = ((_e1666 - 0.055f) + (0.3f * _e1508));
param_151 = 0.03f;
param_152 = mix(_e753, vec3<f32>(0.6f, 0.49f, 0.3f), vec3(_e1673));
param_153 = vec3<f32>(0f, 0f, 1f);
param_154 = vec3<f32>(0f, 0f, 0f);
param_155 = 0f;
param_156 = 1f;
let _e1676 = boLay_f((&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
let _e1679 = (_e1627 * vec2<f32>(43.47826f, 43.47826f));
param_157 = ((_e1628 - 0.023000002f) + _e1509);
param_158 = 0.02f;
param_159 = vec3<f32>(0.36f, 0.234f, 0.072000004f);
param_160 = vec3<f32>(_e1679.x, _e1679.y, 1f);
param_161 = vec3<f32>(0f, 0f, 0f);
param_162 = 0.6f;
param_163 = 1f;
let _e1683 = boLay_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
let _e1687 = m_1[3u];
let _e1692 = given.uCue;
let _e1696 = given.uTexture;
param_164 = (_e1621 + 9f);
let _e1699 = hash11_f((&param_164));
let _e1706 = ((((((0.3f + ((0.55f * _e1636) * _e1636)) + (0.8f * clamp(_e1687, 0f, 1f))) + (1.3f * _e1692)) + ((0.4f * _e1696) * _e1699)) * (0.35f + (0.65f * _e1518))) * (0.85f + _e686));
let _e1707 = dot(_e1627, _e1627);
let _e1713 = clamp((1f - (_e1629 * 20f)), 0f, 1f);
let _e1716 = (_e1627 * vec2<f32>(58.823524f, 58.823524f));
param_165 = (_e1629 + _e1509);
param_166 = 0.004f;
param_167 = (_e1660 * 0.5f);
param_168 = vec3<f32>(_e1716.x, _e1716.y, 0.7f);
param_169 = (((_e1660 * 0.8f) + ((vec3<f32>(0.15f, 0.15f, 0.15f) + _e1660) * exp((_e1707 * -9000f)))) * _e1706);
param_170 = 1f;
param_171 = 1f;
let _e1725 = boLay_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
let _e1737 = boGive;
boGive = (_e1737 + (((((((_e1660 * max((1f - (5f * _e1508)), 0f)) * _e1706) * 0.3f) * _e1713) * _e1713) * _e1713) * smoothstep(0f, 0.01f, _e1629)));
param_172 = (_e739 * vec2<f32>(160f, 60f));
let _e1740 = noise_f((&param_172));
param_173 = ((_e739 * vec2<f32>(9f, 13f)) + vec2<f32>(4f, 4f));
let _e1743 = noise_f((&param_173));
let _e1744 = boAlb;
let _e1755 = boMetal;
let _e1758 = boOpen;
boAlb = mix((_e1744 * ((0.78f + (0.22f * _e1740)) + (0.22f * _e1743))), vec3<f32>(0.26f, 0.2f, 0.14f), vec3(((((smoothstep(0.82f, 0.9f, ((_e1743 * 0.7f) + (_e1740 * 0.4f))) * 0.5f) * (1f - _e1755)) * step(0.8f, _e1758)) * (1f - max(_e758, _e1508)))));
let _e1766 = boNrm;
boNrm = normalize(_e1766);
param_174 = vec3<f32>(1.9f, 1.15f, 0.62f);
param_175 = vec3<f32>(0.16f, 0.18f, 0.3f);
param_176 = vec3<f32>(1.7f, 1.6f, 1.4f);
param_177 = _e684;
let _e1768 = boWorld_f((&param_174), (&param_175), (&param_176), (&param_177));
let _e1769 = boOpen;
let _e1772 = at[0u];
let _e1774 = at[1u];
param_178 = ((_e1772 - (0.7f * _e1774)) + 0.1f);
param_179 = 0.75f;
let _e1778 = boIn_f((&param_178), (&param_179));
let _e1781 = ((_e1768 * _e1769) * (0.25f + (0.75f * _e1778)));
let _e1782 = at[0u];
let _e1786 = given.uLoop;
let _e1787 = (((_e1782 * 0.5263158f) + 0.5f) - _e1786);
let _e1789 = boNrm;
let _e1792 = clamp(dot(_e1789, normalize(vec3<f32>(-0.7385101f, 0.36925504f, 1.5641396f))), 0f, 1f);
let _e1793 = (_e1792 * _e1792);
let _e1794 = (_e1793 * _e1793);
let _e1795 = (_e1794 * _e1794);
let _e1796 = boNrm;
param_180 = vec3<f32>(0.11f, 0.12f, 0.19f);
param_181 = vec3<f32>(0.03f, 0.04f, 0.09f);
param_182 = vec3<f32>(0.42f, 0.46f, 0.52f);
param_183 = _e684;
let _e1800 = boWorld_f((&param_180), (&param_181), (&param_182), (&param_183));
let _e1801 = boOpen;
let _e1804 = boNrm[1u];
let _e1809 = boOpen;
let _e1811 = given.uPad;
let _e1820 = given.uMic;
let _e1828 = boNrm[1u];
let _e1837 = given.uLevel;
let _e1845 = boAlb;
let _e1847 = boMetal;
let _e1848 = boAlb;
let _e1859 = given.uTone;
let _e1864 = boGive;
param_184 = ((((_e1845 * (((_e1781 * clamp(dot(_e1796, vec3<f32>(-0.7385101f, 0.36925504f, 0.56413966f)), 0f, 1f)) + ((_e1800 * _e1801) * (0.7f + (0.3f * _e1804)))) + (((((vec3<f32>(1f, 0.62f, 0.25f) * ((((0.14f + ((0.3f * _e1811) * _e1518)) + (0.5f * _e1692)) + (0.2f * _e686)) + (0.1f * _e1820))) * exp((_e1666 * -2.4f))) * (0.6f + (0.4f * _e1828))) + (((vec3<f32>(0.5f, 0.36f, 0.2f) * exp(((_e1787 * -9f) * (_e1787 * 9f)))) * _e1837) * sin((3.1415927f * _e1786)))) * _e1809))) + ((((((vec3<f32>(0.2f, 0.2f, 0.2f) + _e1848) * _e1847) * _e1781) * _e1795) * (0.35f + (((0.5f * _e1795) * _e1795) * _e1795))) * (0.7f + (0.6f * _e1859)))) + _e1864) * 1.35f);
let _e1867 = screenOf_f((&param_184));
return _e1867;
}
fn boBrass_f(n_2: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e517 = (*rd_1);
let _e518 = (*n_2);
let _e521 = (*rd_1);
let _e522 = (*n_2);
let _e524 = boSun;
let _e526 = clamp(dot(reflect(_e521, _e522), _e524), 0f, 1f);
let _e529 = (_e526 * ((_e526 * _e526) * _e526));
let _e530 = boSky;
let _e535 = boSunC;
let _e541 = (*n_2);
let _e542 = boSun;
let _e549 = boSunC;
return (((((_e530 * (0.3f + (1.4f * smoothstep(-0.1f, 0.9f, reflect(_e517, _e518).y)))) + (_e535 * (((0.06f + (0.5f * _e529)) + (4f * pow(_e529, 16f))) + (0.2f * clamp(dot(_e541, _e542), 0f, 1f))))) + ((_e549 * vec3<f32>(0.1f, 0.09f, 0.05f)) * smoothstep(0.1f, 0.7f, -(reflect(_e517, _e518).y)))) * (0.25f + (0.75f * smoothstep(0f, 0.3f, abs((reflect(_e517, _e518).y + 0.05f)))))) * vec3<f32>(1.15f, 0.66f, 0.2f));
}
fn smin_f(a_3: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e518 = (*b_1);
let _e519 = (*a_3);
let _e522 = (*k_1);
let _e525 = clamp((0.5f + ((0.5f * (_e518 - _e519)) / _e522)), 0f, 1f);
let _e526 = (*b_1);
let _e527 = (*a_3);
let _e529 = (*k_1);
return (mix(_e526, _e527, _e525) - ((_e529 * _e525) * (1f - _e525)));
}
fn boBox_f(q_5: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
var d_4: vec2<f32>;
let _e519 = (*q_5);
let _e521 = (*b_2);
let _e523 = (*r_1);
let _e525 = ((abs(_e519) - _e521) + vec2(_e523));
d_4 = _e525;
let _e529 = d_4[0u];
let _e531 = d_4[1u];
let _e535 = (*r_1);
return ((length(max(_e525, vec2<f32>(0f, 0f))) + min(max(_e529, _e531), 0f)) - _e535);
}
fn boStreet_f(rd_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
let _e524 = (*rd_2)[0u];
let _e526 = (*rd_2)[2u];
let _e530 = (((_e524 / max(_e526, 0.2f)) * 2.4f) + 0.4f);
param_185 = _e530;
let _e531 = boNear_f((&param_185));
let _e533 = (*rd_2)[1u];
let _e540 = given.uOwn[0i];
let _e542 = max(-(_e540), 0f);
let _e543 = (_e530 * 3f);
param_186 = (abs((fract(_e543) - 0.5f)) - 0.23f);
param_187 = 0.13f;
let _e548 = boIn_f((&param_186), (&param_187));
param_188 = (abs((fract(((_e533 * 7f) + 0.3f)) - 0.5f)) - 0.29f);
param_189 = 0.13f;
let _e551 = boIn_f((&param_188), (&param_189));
let _e554 = ((_e548 * _e551) * smoothstep(0f, 0.2f, _e531));
param_190 = floor(_e530);
let _e556 = hash11_f((&param_190));
let _e567 = boSunC;
let _e571 = boSky;
param_191 = floor(_e543);
let _e577 = hash11_f((&param_191));
return ((mix(mix(vec3<f32>(0.62f, 0.72f, 0.8f), mix(vec3<f32>(0.86f, 0.8f, 0.68f), vec3<f32>(0.58f, 0.68f, 0.72f), vec3(step(0.5f, _e556))), vec3((0.85f * smoothstep(0f, 0.3f, _e531)))), vec3<f32>(0.26f, 0.38f, 0.46f), vec3((_e554 * 0.6f))) * (((_e567 * 0.8f) * (1f - _e542)) + _e571)) + (((vec3<f32>(1f, 0.62f, 0.22f) * _e554) * _e542) * step(0.5f, _e577)));
}
fn boCard_f(at_1: ptr<function, vec2<f32>>, n_3: ptr<function, vec3<f32>>, s: ptr<function, f32>, m_2: ptr<function, vec4<f32>>, d_5: ptr<function, f32>, sh: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_192: vec3<f32>;
var param_193: vec3<f32>;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: vec2<f32>;
param_192 = vec3<f32>(0.6f, 0.4f, 0.2f);
param_193 = vec3<f32>(0.1f, 0.15f, 0.27f);
param_194 = vec3<f32>(0.46f, 0.13f, 0.07f);
let _e529 = given.uOwn[5i];
param_195 = _e529;
let _e530 = boWorld_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e531 = (*s);
let _e532 = (*s);
let _e535 = (min(_e531, (1f - _e532)) * 0.42f);
let _e536 = (_e535 * _e535);
let _e538 = given.uTexture;
let _e542 = (*at_1)[0u];
let _e545 = (*at_1)[1u];
param_196 = vec2<f32>((_e542 * 24f), (_e545 * 150f));
let _e548 = noise_f((&param_196));
let _e562 = (*at_1)[1u];
let _e569 = ((_e530 * (1f + ((0.14f + (0.3f * _e538)) * (_e548 - 0.5f)))) * (((1f - (0.35f * exp((_e536 * -9000f)))) + (0.1f * exp((_e536 * -400f)))) * (1f - (0.25f * smoothstep(0.44f, 0.5f, abs((_e562 - 0.5f)))))));
let _e570 = (*m_2);
let _e574 = (*m_2)[3u];
let _e580 = (*m_2)[3u];
let _e583 = (*d_5);
let _e584 = max(_e583, 0f);
let _e592 = (*n_3);
let _e593 = boSun;
let _e594 = dot(_e592, _e593);
let _e595 = boSunC;
let _e598 = (*sh);
let _e600 = (*tint);
let _e602 = boSky;
let _e604 = (*n_3)[1u];
let _e609 = boSunC;
let _e614 = (*sh);
let _e618 = given.uDrone;
let _e621 = given.uEnergy;
let _e625 = given.uCue;
let _e627 = (*at_1)[0u];
let _e630 = (*at_1)[0u];
let _e639 = (*at_1)[0u];
let _e641 = (*at_1)[1u];
let _e644 = given.uHits;
let _e647 = vec2<f32>((_e639 * 1.6f), (((_e641 - 1f) + _e644) * 5f));
let _e648 = boSunC;
let _e656 = (*at_1)[0u];
let _e658 = (vec3(_e656) - vec3<f32>(-0.36f, 0.32f, -0.14f));
let _e663 = given.uOwn[6i];
return ((mix(_e569, (_e569 * (vec3<f32>(0.2f, 0.2f, 0.2f) + ((_e570.xyz * 1.7f) / vec3(max(_e574, 0.01f))))), vec3(((clamp((_e580 * 1.6f), 0f, 1f) * exp((_e584 * -30f))) * 0.85f))) * ((((((_e595 * clamp(_e594, 0f, 1f)) * _e598) * _e600) + (_e602 * (0.62f + (0.38f * _e604)))) + ((_e609 * vec3<f32>(1f, 0.72f, 0.42f)) * (((((clamp(-(_e594), 0f, 1f) * 0.22f) * _e614) + 0.1f) + ((0.1f * _e618) * _e621)) + ((0.7f * _e625) * exp((((1.3f - _e627) * (_e630 - 1.3f)) * 3f)))))) + (((_e648 * 1.5f) * _e644) * exp(-(dot(_e647, _e647)))))) * (1f - ((1f - abs(_e663)) * dot(vec3<f32>(0.6f, 0.6f, 0.35f), exp(((_e658 * vec3<f32>(-16.666668f, -16.666668f, -16.666668f)) * (_e658 * vec3<f32>(16.666668f, 16.666668f, 16.666668f))))))));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_197: vec2<f32>;
var param_198: vec2<f32>;
let _e518 = (*p_5);
param_197 = _e518;
let _e519 = hash21_f((&param_197));
let _e520 = (*p_5);
param_198 = ((_e520 + vec2(_e519)) + vec2<f32>(17.3f, 17.3f));
let _e524 = hash21_f((&param_198));
return vec2<f32>(_e519, _e524);
}
fn boSlot_f(at_2: ptr<function, vec2<f32>>, dz: ptr<function, f32>, wall: ptr<function, f32>, m_3: ptr<function, vec4<f32>>) -> f32 {
var param_199: f32;
var param_200: vec2<f32>;
var g: vec2<f32>;
var param_201: vec2<f32>;
var b_3: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: f32;
let _e532 = given.uOwn[2i];
let _e534 = exp2((0.8f * _e532));
let _e535 = (15f * _e534);
let _e537 = (*at_2)[1u];
let _e539 = ((_e537 - 0.5f) * _e535);
let _e541 = floor((_e539 + 0.5f));
param_199 = (_e541 + 41.3f);
let _e543 = hash11_f((&param_199));
let _e547 = floor((5.5f + ((25f * _e543) * _e543)));
let _e549 = (*at_2)[0u];
let _e551 = (fract(_e549) * _e547);
let _e552 = floor(_e551);
param_200 = vec2<f32>(((_e552 + 0.5f) / _e547), (0.5f - (_e541 / _e535)));
let _e558 = piece_f((&param_200));
(*m_3) = _e558;
param_201 = vec2<f32>((_e552 + 3f), (_e541 + 60f));
let _e562 = hash22_f((&param_201));
g = _e562;
let _e564 = g[0u];
let _e567 = g[1u];
let _e572 = (*m_3)[3u];
let _e575 = g[1u];
let _e578 = max((smoothstep(0.5f, 0.54f, _e564) * (0.1f + (0.34f * _e567))), (clamp((_e572 * 1.25f), 0f, 1f) * smoothstep(0.22f, 0.3f, _e575)));
let _e580 = smoothstep(0f, 0.05f, (0.43f * _e578));
let _e585 = vec2<f32>(((_e578 * 0.7224f) / _e547), ((0.020666666f / _e534) * _e580));
b_3 = _e585;
let _e592 = vec2<f32>(((((_e551 - _e552) - 0.5f) * 1.68f) / _e547), ((_e539 - _e541) / _e535));
let _e594 = (0.004f * (1f - _e580));
let _e596 = b_3[1u];
let _e599 = b_3[0u];
let _e600 = min((_e596 * 0.7f), _e599);
let _e601 = (*dz);
param_202 = (_e592 + vec2<f32>(0f, _e601));
param_203 = _e585;
param_204 = _e600;
let _e604 = boBox_f((&param_202), (&param_203), (&param_204));
(*wall) = (_e604 + _e594);
param_205 = _e592;
param_206 = _e585;
param_207 = _e600;
let _e606 = boBox_f((&param_205), (&param_206), (&param_207));
let _e608 = (*at_2)[1u];
return max((_e606 + _e594), (abs((_e608 - 0.5f)) - 0.465f));
}
fn boLight_f(pos: ptr<function, vec3<f32>>, me: ptr<function, i32>, tint_1: ptr<function, vec3<f32>>) -> f32 {
var d_6: vec2<f32>;
var at_3: vec2<f32>;
var e: vec2<f32>;
var r_2: vec2<f32>;
var m_4: vec4<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: vec4<f32>;
var param_212: f32;
var param_213: f32;
var phi_6629_: f32;
var phi_6628_: f32;
var phi_6627_: f32;
var phi_6626_: i32;
var phi_1257_: bool;
var phi_6641_: f32;
var phi_6639_: f32;
var phi_6637_: f32;
var phi_6640_: f32;
var phi_6638_: f32;
var phi_6635_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: i32;
let _e529 = boSun;
d_6 = _e529.xy;
at_3 = vec2<f32>(0f, 0f);
let _e531 = boLo;
phi_6629_ = 1f;
phi_6628_ = 0f;
phi_6627_ = 0f;
phi_6626_ = _e531;
loop {
let _e533 = phi_6629_;
let _e535 = phi_6628_;
let _e537 = phi_6627_;
let _e539 = phi_6626_;
local = _e537;
local_1 = _e535;
local_2 = _e535;
local_3 = _e533;
let _e540 = boHi;
if (_e539 < _e540) {
let _e542 = (_e539 + 1i);
let _e544 = boV[_e542];
let _e546 = boV[_e539];
e = (_e544 - _e546);
let _e548 = boV[_e539];
let _e549 = (*pos);
r_2 = (_e548 - _e549.xy);
let _e553 = d_6[0u];
let _e555 = e[1u];
let _e558 = d_6[1u];
let _e560 = e[0u];
let _e562 = ((_e553 * _e555) - (_e558 * _e560));
let _e565 = select(_e562, 0.001f, (abs(_e562) < 0.001f));
let _e567 = r_2[0u];
let _e568 = e[1u];
let _e571 = r_2[1u];
let _e572 = e[0u];
let _e575 = (((_e567 * _e568) - (_e571 * _e572)) / _e565);
let _e576 = r_2[0u];
let _e577 = d_6[1u];
let _e579 = r_2[1u];
let _e580 = d_6[0u];
let _e583 = (((_e576 * _e577) - (_e579 * _e580)) / _e565);
let _e585 = (*me);
let _e587 = ((_e575 < 0.004f) || (_e539 == _e585));
local_4 = _e542;
phi_1257_ = _e587;
if !(_e587) {
phi_1257_ = (abs((_e583 - 0.5f)) > 0.62f);
}
let _e593 = phi_1257_;
if _e593 {
phi_6640_ = _e533;
phi_6638_ = _e535;
phi_6635_ = _e537;
continue;
}
let _e594 = (0.03f * _e575);
let _e597 = (*pos)[2u];
let _e599 = boSun[2u];
let _e601 = (_e597 + (_e599 * _e575));
let _e602 = (-0.004f - _e594);
let _e610 = (smoothstep(_e602, 0f, (min(_e583, (1f - _e583)) * 0.42f)) * smoothstep(_e602, (0.004f + _e594), min(_e601, (1f - _e601))));
if (_e610 > _e535) {
let _e614 = boU0_;
at_3 = vec2<f32>((_e614 + ((f32(_e539) + _e583) * 0.42f)), _e601);
phi_6641_ = (_e533 * (1f - _e535));
phi_6639_ = _e610;
phi_6637_ = _e575;
} else {
phi_6641_ = (_e533 * (1f - _e610));
phi_6639_ = _e535;
phi_6637_ = _e537;
}
let _e623 = phi_6641_;
let _e625 = phi_6639_;
let _e627 = phi_6637_;
phi_6640_ = _e623;
phi_6638_ = _e625;
phi_6635_ = _e627;
continue;
} else {
break;
}
continuing {
let _e629 = phi_6640_;
let _e631 = phi_6638_;
let _e633 = phi_6635_;
phi_6629_ = _e629;
phi_6628_ = _e631;
phi_6627_ = _e633;
let _e687 = local_4;
phi_6626_ = _e687;
}
}
let _e635 = given.uLoop;
let _e637 = at_3[0u];
let _e641 = at_3[1u];
param_208 = vec2<f32>((_e635 + (_e637 * 0.5952381f)), _e641);
param_209 = 0f;
let _e643 = boSlot_f((&param_208), (&param_209), (&param_210), (&param_211));
let _e644 = param_211;
m_4 = _e644;
let _e646 = local;
let _e650 = given.uTone;
param_212 = _e643;
param_213 = ((0.002f + (0.016f * _e646)) * (1.2f - (0.4f * _e650)));
let _e654 = boIn_f((&param_212), (&param_213));
let _e656 = local_1;
let _e658 = (_e654 * step(0.001f, _e656));
let _e662 = m_4[3u];
let _e667 = m_4[3u];
(*tint_1) = mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.25f, 0.25f, 0.25f) + ((_e644.xyz * 1.9f) / vec3(max(_e662, 0.01f)))), vec3(((clamp((_e667 * 1.6f), 0f, 1f) * _e658) * 0.85f)));
let _e676 = local_2;
let _e680 = local_3;
return (_e680 * (1f - (_e676 * (1f - _e658))));
}
fn boSide_f(u_1: ptr<function, f32>, side: ptr<function, f32>, f_1: ptr<function, boRun>) -> vec2<f32> {
var d_7: vec2<f32>;
var e_1: vec2<f32>;
var phi_6617_: vec2<f32>;
let _e521 = (*f_1).shut;
let _e524 = (*f_1).k;
let _e525 = ((1f - _e521) / _e524);
let _e526 = (*u_1);
let _e528 = clamp((_e526 - 0.62f), 0f, _e525);
let _e529 = (*f_1).k;
let _e531 = (1f - (_e529 * _e528));
let _e532 = (*u_1);
let _e535 = (*f_1).k;
let _e541 = (*f_1).tail;
let _e542 = (*u_1);
let _e548 = ((((min(_e532, 0.62f) + _e528) - (((0.5f * _e535) * _e528) * _e528)) + (_e541 * max(((_e542 - 0.62f) - _e525), 0f))) - 0.5f);
let _e550 = (*f_1).slope;
let _e553 = (*f_1).r;
let _e555 = (*f_1).de;
let _e557 = (_e553 * (_e555 + 1.5707964f));
let _e558 = (*f_1).slope;
let _e561 = (*f_1).r;
let _e562 = (clamp((_e548 - _e558), 0f, _e557) / _e561);
let _e564 = (*f_1).d;
d_7 = _e564;
e_1 = _e564;
if (_e562 > 0f) {
let _e566 = (*f_1).de;
let _e569 = (*f_1).de;
e_1 = vec2<f32>(cos((_e566 - _e562)), sin((_e569 - _e562)));
}
let _e573 = (*f_1).slope;
let _e581 = (*f_1).r;
let _e583 = d_7[1u];
let _e585 = e_1[1u];
let _e588 = e_1[0u];
let _e590 = d_7[0u];
let _e595 = (*u_1);
if (_e595 < 0.5f) {
let _e597 = (*u_1);
phi_6617_ = vec2<f32>(_e597, 0.7f);
} else {
let _e599 = e_1[1u];
let _e601 = e_1[0u];
let _e610 = (*side);
phi_6617_ = (((vec2<f32>(0.5f, (0.7f - max(((_e548 - _e573) - _e557), 0f))) + (_e564 * min(_e548, _e550))) + (vec2<f32>((_e583 - _e585), (_e588 - _e590)) * _e581)) + ((((vec2<f32>(-(_e599), _e601) * 0.5f) * 0.42f) * sqrt(max((1f - (_e531 * _e531)), 0f))) * _e610));
}
let _e614 = phi_6617_;
return _e614;
}
fn boFold_f(lo_1: ptr<function, f32>, hi_1: ptr<function, f32>) {
var f_2: boRun;
var h_1: boRun;
var param_214: f32;
var param_215: f32;
var param_216: boRun;
var phi_6618_: i32;
var phi_6619_: i32;
var phi_6620_: i32;
var phi_6622_: boRun;
var phi_6623_: vec2<f32>;
let _e523 = given.uLoop;
let _e525 = fract((_e523 * 2f));
let _e529 = floor((_e525 * 1.9999999f));
let _e531 = given.uCue;
let _e537 = given.uOwn[3i];
let _e539 = given.uTime;
let _e544 = given.uDrone;
let _e549 = ((0.02f * sin((_e539 * 0.23f))) + ((0.05f * _e544) * sin((_e539 * 0.17f))));
boU0_ = (((_e529 - 7f) * 0.42f) - (_e525 * 0.84f));
let _e553 = (*hi_1);
if (_e553 < 0.75f) {
let _e555 = (*hi_1);
let _e557 = boU0_;
phi_6618_ = clamp((i32(((max(_e555, -0.5f) - _e557) * 2.3809524f)) + 1i), 1i, 22i);
} else {
phi_6618_ = 22i;
}
let _e564 = phi_6618_;
boHi = _e564;
let _e565 = (*lo_1);
if (_e565 > -0.75f) {
let _e567 = (*lo_1);
let _e569 = boU0_;
phi_6619_ = clamp(i32(((min(_e567, 0.45f) - _e569) * 2.3809524f)), 0i, 21i);
} else {
phi_6619_ = 0i;
}
let _e575 = phi_6619_;
boLo = _e575;
let _e578 = given.uOwn[6i];
let _e579 = (_e578 != 0f);
if _e579 {
boLo = 0i;
boHi = 22i;
}
f_2 = boRun((0.22f + (0.06f * _e537)), (0.53f - (0.12f * _e537)), 0.08f, 0f, 0.3f, ((0.5f + (0.24f * _e537)) + _e549), vec2<f32>(1f, 1f));
let _e590 = (0.24f + (0.1f * _e537));
h_1 = boRun(0.45f, (0.4f - _e549), _e590, _e590, 0.45f, ((0.16f + (0.25f * _e537)) - _e549), vec2<f32>(1f, 1f));
let _e596 = f_2.de;
let _e598 = f_2.de;
f_2.d = vec2<f32>(cos(_e596), sin(_e598));
let _e603 = h_1.de;
let _e605 = h_1.de;
h_1.d = vec2<f32>(cos(_e603), sin(_e605));
let _e610 = f_2.shut;
let _e613 = f_2.k;
let _e614 = ((1f - _e610) / _e613);
let _e616 = f_2.k;
let _e622 = f_2.slope;
let _e624 = f_2.slope;
let _e625 = f_2.de;
let _e630 = f_2.r;
let _e631 = f_2.de;
let _e633 = f_2.de;
f_2.tail = (max((((((0.61f - _e614) + (((0.5f * _e616) * _e614) * _e614)) + _e622) + (_e624 * sin(_e625))) + (_e630 * ((_e631 + 1.5707964f) - cos(_e633)))), 0.05f) / (4.98f - _e614));
let _e642 = boLo;
phi_6620_ = _e642;
loop {
let _e644 = phi_6620_;
let _e645 = boHi;
if (_e644 <= _e645) {
let _e647 = boU0_;
let _e650 = (_e647 + (f32(_e644) * 0.42f));
let _e651 = f_2;
let _e652 = (_e650 < 0f);
phi_6622_ = _e651;
if _e652 {
let _e653 = h_1;
phi_6622_ = _e653;
}
let _e655 = phi_6622_;
let _e656 = abs(_e650);
let _e660 = (((_e644 + i32(_e529)) & 1i) == 0i);
param_214 = _e656;
param_215 = select(-1f, 1f, _e660);
param_216 = _e655;
let _e662 = boSide_f((&param_214), (&param_215), (&param_216));
boV[_e644] = (_e662 * vec2<f32>(select(1f, -1f, _e652), 1f));
if _e579 {
let _e667 = select(0f, 1f, _e660);
let _e671 = clamp((_e650 * 0.56f), -1.54f, 1.54f);
if (_e578 < 0f) {
let _e674 = (1.78f + (0.05f * _e667));
phi_6623_ = ((vec2<f32>(_e674, 0f) * sin(_e671)) + vec2<f32>((0.02f * _e650), ((((0.02f * _e549) - 0.76f) + (_e674 * cos(_e671))) - max((_e656 - 2.75f), 0f))));
} else {
phi_6623_ = vec2<f32>((0.6f * _e650), (0.03f + ((0.336f + ((0.14f * _e537) * sin(((_e650 * 1.1f) + (_e539 * 0.05f))))) * _e667)));
}
let _e699 = phi_6623_;
let _e700 = boV[_e644];
boV[_e644] = mix(_e700, _e699, vec2(abs(_e578)));
}
let _e713 = boV[_e644][1u];
boV[_e644][1u] = (_e713 + ((0.17f * ((4f * _e531) * (1f - _e531))) * exp((((1.3f - _e650) * (_e650 - 1.3f)) * 5f))));
continue;
} else {
break;
}
continuing {
phi_6620_ = (_e644 + 1i);
}
}
return;
}
fn boFolding_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_217: vec3<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: f32;
var param_221: vec3<f32>;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: f32;
var ro: vec3<f32>;
var rd_3: vec3<f32>;
var pos_1: vec3<f32>;
var xs: vec2<f32>;
var param_225: f32;
var param_226: f32;
var ts: vec2<f32>;
var cs: vec2<f32>;
var ss: vec2<f32>;
var is: vec2<i32>;
var e_2: vec2<f32>;
var r_3: vec2<f32>;
var cov: vec2<f32>;
var ds: vec2<f32>;
var rims: vec2<f32>;
var ms: array<vec4<f32>, 2>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: vec4<f32>;
var param_231: f32;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: i32;
var param_235: vec3<f32>;
var e_3: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec3<f32>;
var param_238: f32;
var param_239: vec4<f32>;
var param_240: f32;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: f32;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var g_1: vec2<f32>;
var param_255: f32;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec3<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var bn: vec3<f32>;
var cy: vec3<f32>;
var o: vec2<f32>;
var dd: vec2<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var e_4: vec2<f32>;
var r_4: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: f32;
var q_6: vec2<f32>;
var hub: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: vec2<f32>;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: vec3<f32>;
var param_298: vec3<f32>;
var param_299: vec3<f32>;
var phi_6642_: f32;
var phi_2091_: bool;
var phi_6643_: f32;
var phi_6644_: f32;
var phi_2152_: bool;
var phi_6722_: f32;
var phi_6645_: i32;
var phi_2320_: bool;
var phi_6774_: f32;
var phi_6649_: vec3<f32>;
var phi_6647_: i32;
var phi_6646_: i32;
var phi_2535_: bool;
var phi_6788_: vec3<f32>;
var phi_6785_: i32;
var phi_6830_: f32;
var phi_6787_: vec3<f32>;
var phi_6784_: i32;
var local_5: i32;
var phi_2567_: bool;
var phi_2578_: bool;
var phi_2579_: bool;
var local_6: vec3<f32>;
var local_7: i32;
var phi_6674_: vec3<f32>;
var phi_6663_: f32;
var phi_6705_: vec3<f32>;
var phi_6656_: f32;
var phi_6655_: i32;
var phi_6811_: vec3<f32>;
var phi_6790_: f32;
var local_8: f32;
var phi_6657_: vec2<f32>;
var phi_6670_: vec3<f32>;
var phi_6659_: vec3<f32>;
var phi_6669_: vec3<f32>;
var phi_6658_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6681_: vec3<f32>;
var phi_6696_: vec3<f32>;
var phi_6682_: vec3<f32>;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: f32;
var phi_6747_: vec3<f32>;
var phi_6758_: vec3<f32>;
var phi_6753_: f32;
var phi_6739_: f32;
var phi_6731_: i32;
var phi_6762_: vec3<f32>;
var phi_6765_: f32;
var phi_6828_: vec3<f32>;
var phi_6826_: f32;
var phi_6821_: f32;
var phi_6736_: f32;
var phi_6735_: f32;
var phi_6734_: f32;
var phi_6733_: f32;
var phi_6732_: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var phi_6759_: vec3<f32>;
var phi_6754_: f32;
var local_19: f32;
var phi_6757_: vec3<f32>;
var phi_6752_: f32;
var phi_6742_: f32;
var phi_6740_: f32;
var phi_6756_: vec3<f32>;
var phi_6751_: f32;
var phi_6761_: vec3<f32>;
var local_20: f32;
var local_21: i32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: vec3<f32>;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: f32;
let _e625 = given.uOwn[4i];
let _e628 = given.uOwn[7i];
let _e629 = abs(_e628);
let _e630 = (9f * _e629);
let _e631 = (-0.62f - _e630);
let _e634 = given.uOwn[0i];
let _e635 = max(_e634, 0f);
let _e637 = given.uTime;
boSun = normalize(vec3<f32>((-0.34f + (0.1f * sin((_e637 * 0.013f)))), 0.8f, 0.3f));
param_217 = vec3<f32>(1.75f, 1.45f, 1.02f);
param_218 = vec3<f32>(1.2f, 0.66f, 0.26f);
param_219 = vec3<f32>(1.5f, 1.5f, 1.5f);
param_220 = _e634;
let _e644 = boWorld_f((&param_217), (&param_218), (&param_219), (&param_220));
let _e646 = given.uLevel;
let _e653 = (*p_6);
boSunC = ((_e644 * (0.95f + (0.15f * _e646))) * (1f - ((0.85f * max(-(_e634), 0f)) * smoothstep(0.1f, 0.8f, length(_e653)))));
param_221 = vec3<f32>(0.15f, 0.185f, 0.22f);
param_222 = vec3<f32>(0.02f, 0.035f, 0.09f);
param_223 = vec3<f32>(0.4f, 0.44f, 0.5f);
param_224 = _e634;
let _e659 = boWorld_f((&param_221), (&param_222), (&param_223), (&param_224));
let _e661 = given.uSpace;
boSky = (_e659 * (0.85f + (0.3f * _e661)));
let _e668 = min(_e625, 0f);
let _e674 = (((0.56f + (0.5f * max(_e625, 0f))) + (0.17f * _e668)) + (0.012f * sin((_e637 * 0.05f))));
let _e680 = ((-0.3f + (0.2f * _e668)) + (0.02f * sin((_e637 * 0.037f))));
let _e682 = cos(_e674);
let _e689 = -(vec3<f32>((sin(_e680) * _e682), sin(_e674), (-(cos(_e680)) * _e682)));
let _e693 = (vec3<f32>(-0.1f, 0.32f, 0.42f) - (_e689 * (3.95f + (0.5f * _e668))));
ro = _e693;
let _e695 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e689));
let _e698 = (*p_6)[0u];
let _e703 = (*p_6)[1u];
let _e706 = normalize((((_e689 * 2.15f) + (_e695 * _e698)) + (cross(_e689, _e695) * _e703)));
rd_3 = _e706;
let _e709 = given.uRes[1u];
let _e711 = (0.46511626f / _e709);
let _e713 = rd_3[1u];
if (_e713 < -0.001f) {
let _e716 = ro[1u];
let _e718 = rd_3[1u];
phi_6642_ = (-(_e716) / _e718);
} else {
phi_6642_ = 10000f;
}
let _e721 = phi_6642_;
let _e722 = _e706.xy;
let _e723 = length(_e722);
let _e725 = (_e693 + (_e706 * _e721));
pos_1 = _e725;
let _e727 = pos_1[2u];
let _e730 = (_e727 < (1.75f + (80f * _e629)));
phi_2091_ = _e730;
if _e730 {
let _e731 = pos_1[2u];
phi_2091_ = (_e731 > _e631);
}
let _e734 = phi_2091_;
if _e734 {
phi_6644_ = _e721;
} else {
let _e735 = pos_1[2u];
if (_e735 < _e631) {
let _e738 = ro[2u];
let _e741 = rd_3[2u];
phi_6643_ = ((_e631 - _e738) / _e741);
} else {
phi_6643_ = 10000f;
}
let _e744 = phi_6643_;
phi_6644_ = _e744;
}
let _e746 = phi_6644_;
let _e748 = ro[0u];
let _e750 = rd_3[0u];
let _e752 = ro[2u];
let _e757 = rd_3[2u];
xs = (vec2(_e748) + (((vec2<f32>(0f, 1f) - vec2(_e752)) * _e750) / vec2(_e757)));
let _e763 = xs[0u];
let _e765 = xs[1u];
let _e767 = xs[0u];
let _e768 = xs[1u];
xs = vec2<f32>(min(_e763, _e765), max(_e767, _e768));
let _e771 = pos_1[2u];
let _e772 = (_e771 < 1f);
phi_2152_ = _e772;
if _e772 {
let _e773 = pos_1[2u];
phi_2152_ = (_e773 > -0.6f);
}
let _e776 = phi_2152_;
if _e776 {
let _e777 = xs[0u];
let _e779 = pos_1[0u];
let _e781 = xs[1u];
let _e782 = pos_1[0u];
xs = vec2<f32>(min(_e777, _e779), max(_e781, _e782));
}
boHi = 0i;
boLo = 0i;
let _e785 = pos_1[2u];
if (_e785 > (-0.65f - _e630)) {
let _e788 = xs[0u];
let _e790 = boSun[0u];
let _e792 = boSun[1u];
param_225 = (_e788 + ((_e790 / _e792) * 1.05f));
let _e796 = xs[1u];
param_226 = _e796;
boFold_f((&param_225), (&param_226));
}
ts = vec2<f32>(10000f, 10000f);
cs = vec2<f32>(0f, 0f);
ss = vec2<f32>(0f, 0f);
is = vec2<i32>(0i, 0i);
let _e797 = ro[2u];
let _e799 = rd_3[2u];
let _e800 = (-(_e797) / _e799);
let _e801 = _e693.xy;
let _e804 = boLo;
phi_6722_ = 10000f;
phi_6645_ = _e804;
loop {
let _e806 = phi_6722_;
let _e808 = phi_6645_;
local_11 = _e806;
let _e809 = boHi;
if (_e808 < _e809) {
let _e812 = boV[_e808];
let _e813 = (_e808 + 1i);
let _e815 = boV[_e813];
let _e816 = (_e815 - _e812);
e_2 = _e816;
r_3 = (_e812 - _e801);
let _e818 = ((_e801 + (_e722 * _e800)) - _e812);
let _e824 = (_e818 - (_e816 * clamp((dot(_e818, _e816) / dot(_e816, _e816)), 0f, 1f)));
let _e827 = rd_3[0u];
let _e829 = e_2[1u];
let _e831 = rd_3[1u];
let _e833 = e_2[0u];
let _e835 = ((_e827 * _e829) - (_e831 * _e833));
let _e838 = select(_e835, 0.001f, (abs(_e835) < 0.001f));
let _e840 = r_3[0u];
let _e841 = e_2[1u];
let _e844 = r_3[1u];
let _e845 = e_2[0u];
let _e848 = (((_e840 * _e841) - (_e844 * _e845)) / _e838);
let _e849 = r_3[0u];
let _e850 = rd_3[1u];
let _e852 = r_3[1u];
let _e853 = rd_3[0u];
let _e856 = (((_e849 * _e850) - (_e852 * _e853)) / _e838);
let _e859 = ((_e848 < 0.1f) || (_e848 > _e746));
local_20 = min(_e806, dot(_e824, _e824));
local_21 = _e813;
phi_2320_ = _e859;
if !(_e859) {
phi_2320_ = (abs((_e856 - 0.5f)) > 0.62f);
}
let _e865 = phi_2320_;
if _e865 {
continue;
}
let _e866 = ro[2u];
let _e867 = rd_3[2u];
let _e869 = (_e866 + (_e867 * _e848));
let _e870 = (_e711 * _e848);
let _e886 = (smoothstep(-((_e870 / max((abs(_e838) / (_e723 * 0.42f)), 0.05f))), 0f, (min(_e856, (1f - _e856)) * 0.42f)) * smoothstep(-(_e870), (_e870 * 2f), min(_e869, (1f - _e869))));
if (_e886 <= 0f) {
continue;
}
let _e889 = ts[0u];
if (_e848 < _e889) {
let _e891 = ts[0u];
ts = vec2<f32>(_e848, _e891);
let _e894 = cs[0u];
cs = vec2<f32>(_e886, _e894);
let _e897 = ss[0u];
ss = vec2<f32>(_e856, _e897);
let _e900 = is[0u];
is = vec2<i32>(_e808, _e900);
} else {
let _e903 = ts[1u];
if (_e848 < _e903) {
ts[1u] = _e848;
cs[1u] = _e886;
ss[1u] = _e856;
is[1u] = _e808;
}
}
continue;
} else {
break;
}
continuing {
let _e1752 = local_20;
phi_6722_ = _e1752;
let _e1755 = local_21;
phi_6645_ = _e1755;
}
}
cov = vec2<f32>(0f, 0f);
ds = vec2<f32>(0f, 0f);
rims = vec2<f32>(0f, 0f);
phi_6774_ = 0f;
phi_6649_ = _e725;
phi_6647_ = -1i;
phi_6646_ = 0i;
loop {
let _e909 = phi_6774_;
let _e911 = phi_6649_;
let _e913 = phi_6647_;
let _e915 = phi_6646_;
local_5 = _e913;
local_6 = _e911;
local_7 = _e913;
if (_e915 < 2i) {
let _e918 = ts[_e915];
let _e919 = (_e711 * _e918);
let _e920 = (_e919 * 1.4f);
ms[_e915] = vec4<f32>(0f, 0f, 0f, 0f);
let _e923 = cs[_e915];
if ((_e923 <= 0f) || (_e909 > 0.98f)) {
phi_6830_ = _e909;
phi_6787_ = _e911;
phi_6784_ = _e913;
continue;
}
let _e928 = given.uLoop;
let _e929 = boU0_;
let _e931 = is[_e915];
let _e934 = ss[_e915];
let _e941 = ro[2u];
let _e942 = rd_3[2u];
let _e946 = rd_3[2u];
let _e948 = rd_3[1u];
param_227 = vec2<f32>((_e928 + ((_e929 + ((f32(_e931) + clamp(_e934, 0f, 1f)) * 0.42f)) * 0.5952381f)), (_e941 + (_e942 * _e918)));
param_228 = ((0.012f * _e946) / max(abs(_e948), 0.2f));
let _e952 = boSlot_f((&param_227), (&param_228), (&param_229), (&param_230));
let _e953 = param_229;
let _e954 = param_230;
ms[_e915] = _e954;
ds[_e915] = _e952;
let _e956 = ds[_e915];
param_231 = _e956;
param_232 = _e920;
let _e957 = boIn_f((&param_231), (&param_232));
rims[_e915] = (_e957 * smoothstep((_e919 * -1.4f), _e920, _e953));
let _e962 = cs[_e915];
let _e964 = rims[_e915];
cov[_e915] = (_e962 * ((1f - _e957) + _e964));
let _e968 = (_e909 < 0.5f);
phi_2535_ = _e968;
if _e968 {
let _e969 = cov[_e915];
phi_2535_ = ((_e909 + _e969) > 0.5f);
}
let _e973 = phi_2535_;
phi_6788_ = _e911;
phi_6785_ = _e913;
if _e973 {
let _e976 = is[_e915];
phi_6788_ = (_e693 + (_e706 * _e918));
phi_6785_ = _e976;
}
let _e978 = phi_6788_;
let _e980 = phi_6785_;
let _e982 = cov[_e915];
phi_6830_ = (_e909 + ((1f - _e909) * _e982));
phi_6787_ = _e978;
phi_6784_ = _e980;
continue;
} else {
break;
}
continuing {
let _e986 = phi_6830_;
let _e988 = phi_6787_;
let _e990 = phi_6784_;
phi_6774_ = _e986;
phi_6649_ = _e988;
phi_6647_ = _e990;
phi_6646_ = (_e915 + 1i);
}
}
let _e993 = local_5;
let _e994 = (_e993 >= 0i);
phi_2579_ = _e994;
if !(_e994) {
phi_2567_ = _e734;
if _e734 {
let _e996 = pos_1[2u];
phi_2567_ = (_e996 < 1f);
}
let _e999 = phi_2567_;
phi_2578_ = _e999;
if _e999 {
let _e1000 = pos_1[2u];
let _e1003 = given.uOwn[6i];
phi_2578_ = (_e1000 > (-0.5f - (0.8f * abs(_e1003))));
}
let _e1009 = phi_2578_;
phi_2579_ = _e1009;
}
let _e1011 = phi_2579_;
phi_6674_ = vec3<f32>(1f, 1f, 1f);
phi_6663_ = 1f;
if _e1011 {
let _e1013 = local_6;
param_233 = _e1013;
let _e1015 = local_7;
param_234 = _e1015;
let _e1016 = boLight_f((&param_233), (&param_234), (&param_235));
let _e1017 = param_235;
phi_6674_ = _e1017;
phi_6663_ = _e1016;
}
let _e1019 = phi_6674_;
let _e1021 = phi_6663_;
phi_6705_ = vec3<f32>(0f, 0f, 0f);
phi_6656_ = 0f;
phi_6655_ = 0i;
loop {
let _e1023 = phi_6705_;
let _e1025 = phi_6656_;
let _e1027 = phi_6655_;
local_8 = _e1025;
local_9 = _e1025;
local_10 = _e1023;
if (_e1027 < 2i) {
let _e1030 = cov[_e1027];
if (_e1030 <= 0f) {
phi_6811_ = _e1023;
phi_6790_ = _e1025;
continue;
}
let _e1033 = is[_e1027];
let _e1036 = boV[(_e1033 + 1i)];
let _e1037 = is[_e1027];
let _e1039 = boV[_e1037];
e_3 = normalize((_e1036 - _e1039));
let _e1043 = e_3[1u];
let _e1046 = e_3[0u];
if (dot(vec2<f32>(-(_e1043), _e1046), _e722) > 0f) {
let _e1050 = e_3;
e_3 = -(_e1050);
}
let _e1052 = boU0_;
let _e1053 = is[_e1027];
let _e1056 = ss[_e1027];
let _e1061 = ro[2u];
let _e1062 = rd_3[2u];
let _e1064 = ts[_e1027];
let _e1068 = e_3[1u];
let _e1070 = e_3[0u];
let _e1072 = ss[_e1027];
param_236 = vec2<f32>((_e1052 + ((f32(_e1053) + clamp(_e1056, 0f, 1f)) * 0.42f)), (_e1061 + (_e1062 * _e1064)));
param_237 = vec3<f32>(-(_e1068), _e1070, 0f);
param_238 = clamp(_e1072, 0f, 1f);
let _e1075 = ms[_e1027];
param_239 = _e1075;
let _e1077 = ds[_e1027];
param_240 = _e1077;
param_241 = _e1021;
param_242 = _e1019;
let _e1078 = boCard_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240), (&param_241), (&param_242));
let _e1079 = (1f - _e1025);
let _e1080 = cov[_e1027];
let _e1082 = boSky;
let _e1083 = boSunC;
let _e1088 = rims[_e1027];
let _e1093 = cov[_e1027];
phi_6811_ = (_e1023 + (mix(_e1078, (vec3<f32>(0.36f, 0.25f, 0.14f) * (_e1082 + (_e1083 * 0.16f))), vec3(_e1088)) * (_e1079 * _e1080)));
phi_6790_ = (_e1025 + (_e1079 * _e1093));
continue;
} else {
break;
}
continuing {
let _e1097 = phi_6811_;
let _e1099 = phi_6790_;
phi_6705_ = _e1097;
phi_6656_ = _e1099;
phi_6655_ = (_e1027 + 1i);
}
}
let _e1102 = local_8;
phi_6682_ = vec3<f32>(0f, 0f, 0f);
if (_e1102 < 0.99f) {
param_243 = vec3<f32>(0.045f, 0.16f, 0.09f);
param_244 = vec3<f32>(0.26f, 0.04f, 0.03f);
param_245 = vec3<f32>(0.4f, 0.5f, 0.54f);
let _e1106 = given.uOwn[1i];
param_246 = _e1106;
let _e1107 = boWorld_f((&param_243), (&param_244), (&param_245), (&param_246));
let _e1109 = ro[1u];
let _e1110 = rd_3[1u];
let _e1112 = (_e1109 + (_e1110 * _e746));
let _e1114 = pos_1[2u];
let _e1115 = (_e1114 * 3.2f);
param_247 = (_e1115 + 0.3f);
let _e1117 = boNear_f((&param_247));
let _e1119 = floor((_e1115 + 0.8f));
if _e734 {
let _e1121 = pos_1[0u];
let _e1125 = pos_1[2u];
phi_6657_ = vec2<f32>(((_e1121 * 5f) + (_e1119 * 17f)), (_e1125 * 90f));
} else {
let _e1129 = pos_1[0u];
phi_6657_ = vec2<f32>((_e1129 * 3f), (_e1112 * -40f));
}
let _e1134 = phi_6657_;
param_248 = _e1134;
let _e1135 = noise_f((&param_248));
let _e1136 = _e725.xz;
param_249 = ((_e1136 * vec2<f32>(2.3f, 5f)) + vec2(_e1119));
let _e1140 = noise_f((&param_249));
param_250 = ((_e1136 * vec2<f32>(2.6f, 3.4f)) + vec2<f32>((0.4f * sin((_e637 * 0.11f))), (0.3f * sin((_e637 * 0.07f)))));
let _e1150 = noise_f((&param_250));
param_251 = (_e1117 - 0.06f);
param_252 = 0.06f;
let _e1157 = boIn_f((&param_251), (&param_252));
param_253 = (_e1117 - 0.01f);
param_254 = 0.01f;
let _e1171 = boIn_f((&param_253), (&param_254));
let _e1176 = (mix(mix((_e1107 * (0.82f + (0.3f * _e1135))), vec3<f32>(0.3f, 0.25f, 0.16f), vec3((smoothstep(0.4f, 0.62f, ((_e1140 * _e1135) + (0.22f * _e1157))) * 0.6f))), vec3<f32>(0.82f, 0.86f, 0.9f), vec3((_e635 * smoothstep(0.25f, 0.55f, (_e1140 + (0.2f * _e1135)))))) * (1f - ((0.55f * _e1171) * (1f - _e629))));
let _e1177 = (_e628 != 0f);
phi_6669_ = _e1176;
phi_6658_ = vec3<f32>(0f, 0f, 0f);
if _e1177 {
param_255 = 0.3f;
let _e1178 = rot_f((&param_255));
let _e1179 = (_e1178 * _e1136);
g_1 = _e1179;
let _e1182 = select(vec3<f32>(0.9f, 1f, 1.06f), vec3<f32>(1.3f, 0.6f, 0.5f), vec3((_e1106 < 0f)));
if (_e628 < 0f) {
param_256 = ((_e1179 * vec2<f32>(3f, 8f)) + (vec2<f32>(0.06f, 0.04f) * _e637));
let _e1187 = noise_f((&param_256));
param_257 = (((_e1179 * vec2<f32>(9f, 23f)) - (vec2<f32>(0.05f, 0.09f) * _e637)) + vec2((2f * _e1187)));
let _e1194 = noise_f((&param_257));
let _e1195 = rd_3[1u];
let _e1218 = rd_3[0u];
param_258 = vec2<f32>((_e1218 * 0.6f), ((0.12f + (0.5f * (_e1187 - 0.5f))) + (0.3f * _e1194)));
let _e1226 = boAir_f((&param_258));
let _e1230 = boSunC;
phi_6670_ = mix(_e1176, ((mix(vec3<f32>(0.04f, 0.17f, 0.19f), vec3<f32>(0.16f, 0.4f, 0.38f), vec3(_e1187)) * (0.75f + (1.1f * pow((1f - abs(((2f * _e1194) - 1f))), 5f)))) * mix(vec3<f32>(1f, 1f, 1f), _e1182, vec3(abs(_e1106)))), vec3(max(-(_e628), 0f)));
phi_6659_ = ((_e1226 * (0.05f + (0.5f * pow((1f - clamp(-(_e1195), 0f, 1f)), 3f)))) + (((_e1230 * 0.8f) * smoothstep(0.72f, 0.9f, _e1194)) * _e1187));
} else {
param_259 = (_e1179 * vec2<f32>(0.8f, 1.7f));
let _e1237 = noise_f((&param_259));
let _e1239 = g_1[1u];
let _e1244 = g_1[0u];
let _e1249 = fract((((_e1239 * 5.5f) + (1.8f * _e1237)) + (0.3f * sin((_e1244 * 1.7f)))));
param_260 = (_e1136 * 70f);
let _e1262 = noise_f((&param_260));
phi_6670_ = mix(_e1176, mix(((vec3<f32>(0.62f, 0.44f, 0.25f) * (((0.8f + (((0.26f * smoothstep(0f, 0.75f, _e1249)) * (1f - smoothstep(0.8f, 1f, _e1249))) * exp((-0.05f * _e721)))) + (0.22f * _e1237)) + (0.1f * (_e1262 - 0.5f)))) * mix(vec3<f32>(1f, 1f, 1f), _e1182, vec3(abs(_e1106)))), vec3<f32>(0.85f, 0.88f, 0.92f), vec3(_e635)), vec3(max(_e628, 0f)));
phi_6659_ = vec3<f32>(0f, 0f, 0f);
}
let _e1277 = phi_6670_;
let _e1279 = phi_6659_;
phi_6669_ = _e1277;
phi_6658_ = _e1279;
}
let _e1281 = phi_6669_;
let _e1283 = phi_6658_;
let _e1287 = (_e1136 - vec2<f32>(-0.5f, -0.1f));
let _e1290 = given.uOwn[6i];
let _e1299 = (1f - ((0.55f * (1f - abs(_e1290))) * exp((-8f * length(max((abs((_e1136 - vec2<f32>(1.02f, 0.5f))) - vec2<f32>(0.21f, 0.5f)), vec2<f32>(0f, 0f)))))));
let _e1300 = pos_1[2u];
param_261 = (abs((_e1300 - 0.28f)) - 0.2f);
param_262 = 0.15f;
let _e1304 = boIn_f((&param_261), (&param_262));
let _e1311 = boSunC;
let _e1313 = boSun[1u];
let _e1324 = boSky;
let _e1328 = given.uPad;
let _e1331 = given.uEnergy;
let _e1333 = dot(_e1287, _e1287);
phi_6681_ = (((_e1283 * _e629) * (0.3f + (0.7f * _e1021))) + (_e1281 * (((_e1311 * (((_e1019 * (_e1313 * _e1021)) * mix((mix(0.7f, 1.15f, smoothstep(0.36f, 0.62f, _e1150)) * (1f + (0.9f * _e1304))), 1f, _e629)) + vec3((0.05f * _e1299)))) + (_e1324 * _e1299)) + (((vec3<f32>(1.6f, 1f, 0.5f) * _e1328) * _e1331) * exp((_e1333 * -1.2f))))));
if !(_e734) {
if (_e746 < 9000f) {
let _e1343 = boSky;
let _e1345 = boSunC;
param_263 = (-0.012f - _e1112);
param_264 = 0.01f;
let _e1347 = boIn_f((&param_263), (&param_264));
phi_6680_ = (_e1281 * ((_e1343 * 0.9f) + (_e1345 * (0.06f + (0.4f * _e1347)))));
} else {
param_265 = _e706;
let _e1353 = boStreet_f((&param_265));
param_266 = ((_e722 * 1.6f) + vec2<f32>(0.1f, 0f));
let _e1356 = boAir_f((&param_266));
phi_6680_ = mix(_e1353, _e1356, vec3(_e629));
}
let _e1360 = phi_6680_;
phi_6681_ = _e1360;
}
let _e1362 = phi_6681_;
phi_6696_ = _e1362;
if (_e1177 && _e734) {
let _e1364 = rd_3[0u];
param_267 = vec2<f32>(_e1364, 0f);
let _e1366 = boAir_f((&param_267));
let _e1368 = max((_e721 - 4f), 0f);
phi_6696_ = mix(_e1362, _e1366, vec3((_e629 * (1f - exp((_e1368 * -0.06f))))));
}
let _e1377 = phi_6696_;
phi_6682_ = _e1377;
}
let _e1379 = phi_6682_;
let _e1381 = local_9;
let _e1385 = local_10;
let _e1386 = ((_e1379 * (1f - _e1381)) + _e1385);
phi_6747_ = _e1386;
if (_e800 < _e746) {
let _e1388 = boSky;
let _e1390 = boSunC;
let _e1395 = local_11;
param_268 = (sqrt(_e1395) - 0.0055f);
param_269 = (_e711 * _e800);
let _e1399 = boIn_f((&param_268), (&param_269));
phi_6747_ = mix(_e1386, (vec3<f32>(0.8f, 0.62f, 0.4f) * ((_e1388 * 0.9f) + (_e1390 * 0.22f))), vec3((_e1399 * 0.9f)));
}
let _e1404 = phi_6747_;
bn = vec3<f32>(0f, 1f, 0f);
let _e1405 = (1.6744184f / _e709);
phi_6758_ = vec3<f32>(0f, 0f, 0f);
phi_6753_ = 1f;
phi_6739_ = 0f;
phi_6731_ = 0i;
loop {
let _e1407 = phi_6758_;
let _e1409 = phi_6753_;
let _e1411 = phi_6739_;
let _e1413 = phi_6731_;
local_26 = _e1407;
local_27 = _e1409;
local_19 = _e1411;
local_28 = _e1407;
local_29 = _e1409;
local_30 = _e1411;
if (_e1413 < 3i) {
let _e1415 = (_e1413 < 2i);
if _e1415 {
phi_6762_ = vec3<f32>(select(-0.34f, 0.34f, (_e1413 == 0i)), 0.752f, 0.048f);
} else {
phi_6762_ = vec3<f32>(0.13f, 0.85f, 0.03f);
}
let _e1420 = phi_6762_;
cy = _e1420;
let _e1422 = (_e801 - _e1420.xy);
o = _e1422;
let _e1424 = (_e722 / vec2(_e723));
dd = _e1424;
let _e1426 = o[0u];
let _e1428 = dd[1u];
let _e1431 = o[1u];
let _e1433 = dd[0u];
let _e1436 = abs(((_e1426 * _e1428) - (_e1431 * _e1433)));
let _e1440 = cy[2u];
let _e1441 = cy[2u];
let _e1447 = (-(dot(_e1422, _e1424)) - sqrt(max(((_e1440 * _e1441) - (_e1436 * _e1436)), 0f)));
let _e1448 = ro[2u];
let _e1449 = rd_3[2u];
let _e1452 = (_e1448 + ((_e1449 * _e1447) / _e723));
let _e1453 = cy[2u];
param_270 = (_e1436 - _e1453);
param_271 = _e1405;
let _e1455 = boIn_f((&param_270), (&param_271));
let _e1461 = (_e1455 * smoothstep((-1.6744184f / _e709), _e1405, min((_e1452 + 0.04f), (1.04f - _e1452))));
let _e1464 = given.uHits;
let _e1465 = ((_e1452 - 1f) + _e1464);
if (_e1461 <= 0f) {
phi_6828_ = _e1407;
phi_6826_ = _e1409;
phi_6821_ = _e1411;
continue;
}
let _e1470 = cy[2u];
let _e1472 = ((_e1422 + (_e1424 * _e1447)) / vec2(_e1470));
bn = vec3<f32>(_e1472.x, _e1472.y, 0f);
if _e1415 {
param_272 = (_e1452 * 12f);
let _e1478 = boNear_f((&param_272));
phi_6765_ = (0.82f + (0.18f * smoothstep(0.1f, 0.25f, _e1478)));
} else {
phi_6765_ = 1f;
}
let _e1483 = phi_6765_;
let _e1491 = given.uEnergy;
let _e1495 = given.uMic;
let _e1499 = given.uPhrase;
let _e1504 = bn[1u];
phi_6828_ = (((vec3<f32>(1f, 0.75f, 0.4f) * select(0f, 1f, _e1415)) * ((((_e1464 * exp(((_e1465 * -6.25f) * (_e1465 * 6.25f)))) * (0.5f + _e1491)) + (0.2f * _e1495)) + (0.3f * _e1499))) * clamp(_e1504, 0f, 1f));
phi_6826_ = _e1483;
phi_6821_ = max(_e1411, _e1461);
continue;
} else {
break;
}
continuing {
let _e1508 = phi_6828_;
let _e1510 = phi_6826_;
let _e1512 = phi_6821_;
phi_6758_ = _e1508;
phi_6753_ = _e1510;
phi_6739_ = _e1512;
phi_6731_ = (_e1413 + 1i);
}
}
let _e1515 = ro[1u];
let _e1517 = rd_3[1u];
let _e1518 = ((0.79f - _e1515) / _e1517);
let _e1519 = ro[0u];
let _e1520 = rd_3[0u];
let _e1832 = local_28;
phi_6757_ = _e1832;
let _e1835 = local_29;
phi_6752_ = _e1835;
let _e1838 = local_30;
phi_6742_ = _e1838;
if (abs((_e1519 + (_e1520 * _e1518))) < 0.5f) {
phi_6736_ = 0f;
phi_6735_ = 0f;
phi_6734_ = 0f;
phi_6733_ = _e1518;
phi_6732_ = 0i;
loop {
let _e1526 = phi_6736_;
let _e1528 = phi_6735_;
let _e1530 = phi_6734_;
let _e1532 = phi_6733_;
let _e1534 = phi_6732_;
local_12 = _e1532;
local_13 = _e1530;
local_14 = _e1528;
local_15 = _e1528;
local_16 = _e1526;
local_17 = _e1530;
local_18 = _e1528;
if (_e1534 < 2i) {
let _e1536 = ro[2u];
let _e1537 = rd_3[2u];
let _e1542 = clamp(floor(((_e1536 + (_e1537 * _e1532)) * 16f)), 0f, 15f);
let _e1546 = given.uBands[i32(_e1542)];
let _e1549 = given.uEnergy;
e_4 = vec2<f32>(-0.3f, (-0.145f + ((0.08f * _e1546) * (0.6f + (0.6f * _e1549)))));
r_4 = (vec2<f32>(0.13f, 0.865f) - _e801);
let _e1556 = rd_3[0u];
let _e1558 = e_4[1u];
let _e1560 = rd_3[1u];
let _e1562 = e_4[0u];
let _e1565 = min(((_e1556 * _e1558) - (_e1560 * _e1562)), -0.001f);
let _e1567 = r_4[0u];
let _e1568 = e_4[1u];
let _e1571 = r_4[1u];
let _e1572 = e_4[0u];
let _e1576 = r_4[0u];
let _e1577 = rd_3[1u];
let _e1579 = r_4[1u];
let _e1580 = rd_3[0u];
local_22 = _e1546;
local_23 = (((_e1576 * _e1577) - (_e1579 * _e1580)) / _e1565);
local_24 = _e1542;
local_25 = (((_e1567 * _e1568) - (_e1571 * _e1572)) / _e1565);
continue;
} else {
break;
}
continuing {
let _e1805 = local_22;
phi_6736_ = _e1805;
let _e1808 = local_23;
phi_6735_ = _e1808;
let _e1811 = local_24;
phi_6734_ = _e1811;
let _e1814 = local_25;
phi_6733_ = _e1814;
phi_6732_ = (_e1534 + 1i);
}
}
let _e1585 = ro[2u];
let _e1586 = rd_3[2u];
let _e1588 = local_12;
let _e1590 = (_e1585 + (_e1586 * _e1588));
let _e1592 = local_13;
let _e1595 = (_e1590 - ((_e1592 + 0.5f) * 0.0625f));
let _e1596 = e_4;
let _e1597 = length(_e1596);
let _e1599 = local_14;
let _e1605 = local_15;
param_273 = vec2<f32>(((_e1599 - 0.5f) * _e1597), _e1595);
param_274 = vec2<f32>((0.5f * _e1597), mix(0.029f, 0.023f, _e1605));
param_275 = 0.012f;
let _e1608 = boBox_f((&param_273), (&param_274), (&param_275));
param_276 = _e1608;
param_277 = _e1405;
let _e1609 = boIn_f((&param_276), (&param_277));
let _e1825 = local_26;
phi_6759_ = _e1825;
let _e1828 = local_27;
phi_6754_ = _e1828;
if (_e1609 > 0.5f) {
let _e1612 = e_4[1u];
let _e1614 = e_4[0u];
bn = normalize(vec3<f32>(_e1612, -(_e1614), (_e1595 * 10f)));
let _e1620 = given.uLoop;
param_278 = vec2<f32>(_e1620, (1f - _e1590));
let _e1623 = piece_f((&param_278));
let _e1627 = local_16;
let _e1630 = given.uKeys;
let _e1633 = local_17;
param_279 = (_e1633 + 5f);
let _e1635 = hash11_f((&param_279));
let _e1642 = given.uEnergy;
let _e1645 = local_18;
phi_6759_ = ((((_e1623.xyz * 0.5f) + (vec3<f32>(1f, 0.8f, 0.45f) * ((_e1627 * 0.35f) + ((1.1f * _e1630) * step(0.6f, _e1635))))) * _e1642) * smoothstep(0.1f, 0.9f, _e1645));
phi_6754_ = 1.1f;
}
let _e1649 = phi_6759_;
let _e1651 = phi_6754_;
let _e1653 = local_19;
phi_6757_ = _e1649;
phi_6752_ = _e1651;
phi_6742_ = max(_e1653, _e1609);
}
let _e1656 = phi_6757_;
let _e1658 = phi_6752_;
let _e1660 = phi_6742_;
let _e1661 = ro[2u];
let _e1663 = rd_3[2u];
let _e1664 = ((-0.045f - _e1661) / _e1663);
let _e1666 = (_e801 + (_e722 * _e1664));
q_6 = (_e1666 - vec2<f32>(0f, 0.7f));
let _e1669 = q_6[0u];
let _e1673 = q_6[1u];
let _e1675 = vec2<f32>((abs(_e1669) - 0.34f), (_e1673 - 0.052f));
hub = _e1675;
param_280 = (_e1666 + vec2<f32>(0f, -0.685f));
param_281 = vec2<f32>(0.42f, 0.05f);
param_282 = 0.03f;
let _e1677 = boBox_f((&param_280), (&param_281), (&param_282));
param_283 = (_e1666 - vec2<f32>(0.13f, 0.78f));
param_284 = vec2<f32>(0.028f, 0.09f);
param_285 = 0.02f;
let _e1682 = boBox_f((&param_283), (&param_284), (&param_285));
param_286 = min(_e1677, (length(_e1675) - 0.05f));
param_287 = _e1682;
param_288 = 0.03f;
let _e1683 = smin_f((&param_286), (&param_287), (&param_288));
param_289 = (_e1675 + vec2<f32>(0f, 0.412f));
param_290 = vec2<f32>(0.026f, 0.35f);
param_291 = 0.01f;
let _e1685 = boBox_f((&param_289), (&param_290), (&param_291));
param_292 = _e1683;
param_293 = _e1685;
param_294 = 0.04f;
let _e1686 = smin_f((&param_292), (&param_293), (&param_294));
param_295 = _e1686;
param_296 = _e1405;
let _e1687 = boIn_f((&param_295), (&param_296));
let _e1689 = (_e1687 * step(_e1664, _e746));
let _e1691 = q_6[1u];
phi_6756_ = _e1656;
phi_6751_ = _e1658;
if (_e1689 > 0.5f) {
let _e1695 = q_6[1u];
if (_e1695 < -0.066f) {
let _e1698 = hub[0u];
let _e1699 = q_6[0u];
phi_6740_ = clamp(((_e1698 * sign(_e1699)) * 30f), -0.8f, 0.8f);
} else {
let _e1704 = q_6[0u];
phi_6740_ = (0.25f * sin((_e1704 * 6f)));
}
let _e1709 = phi_6740_;
let _e1712 = q_6[1u];
bn = normalize(vec3<f32>(_e1709, ((0.3f + (0.5f * (smoothstep(-0.014f, 0f, _e1686) * step(-0.07f, _e1691)))) + (0.6f * _e1712)), -0.8f));
let _e1717 = boSunC;
phi_6756_ = ((vec3<f32>(0.16f, 0.09f, 0.03f) * _e1717) * (0.6f + (0.4f * _e1709)));
phi_6751_ = 1.25f;
}
let _e1723 = phi_6756_;
let _e1725 = phi_6751_;
let _e1729 = given.uOwn[6i];
let _e1733 = (max(_e1660, _e1689) * (1f - smoothstep(0f, 0.3f, abs(_e1729))));
phi_6761_ = _e1404;
if (_e1733 > 0f) {
let _e1735 = bn;
param_297 = _e1735;
param_298 = _e706;
let _e1736 = boBrass_f((&param_297), (&param_298));
phi_6761_ = mix(_e1404, ((_e1736 * _e1725) + _e1723), vec3(_e1733));
}
let _e1742 = phi_6761_;
param_299 = (_e1742 * 1.05f);
let _e1744 = screenOf_f((&param_299));
return _e1744;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_300: vec2<f32>;
var param_301: vec2<f32>;
let _e519 = given.uVar;
if (_e519 < 0.5f) {
let _e521 = (*p_7);
param_300 = _e521;
let _e522 = boFolding_f((&param_300));
return _e522;
}
let _e523 = (*p_7);
param_301 = _e523;
let _e524 = boFront_f((&param_301));
return _e524;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_302: f32;
var phi_6865_: f32;
let _e519 = given.uStand[0u];
param_302 = _e519;
let _e520 = rot_f((&param_302));
let _e521 = (*p_8);
(*p_8) = (_e520 * _e521);
let _e525 = given.uBend[0u];
if (_e525 > 1.5f) {
let _e527 = (6.2831855f / _e525);
let _e528 = (*p_8);
let _e529 = length(_e528);
if (_e529 > 0.00001f) {
let _e532 = (*p_8)[1u];
let _e534 = (*p_8)[0u];
phi_6865_ = atan2(_e532, _e534);
} else {
phi_6865_ = 0f;
}
let _e537 = phi_6865_;
let _e544 = abs(((_e537 - (floor((_e537 / _e527)) * _e527)) - (3.1415927f / _e525)));
(*p_8) = (vec2<f32>(cos(_e544), sin(_e544)) * _e529);
}
let _e551 = given.uBend[1u];
let _e553 = (*p_8);
let _e554 = (*p_8);
let _e559 = (*p_8);
(*p_8) = (_e559 * max(0.2f, (1f + ((0.55f * _e551) * dot(_e553, _e554)))));
let _e563 = given.uBend[2u];
let _e566 = (*p_8)[1u];
let _e569 = given.uTime;
let _e573 = (*p_8)[1u];
let _e581 = (*p_8)[0u];
let _e586 = (*p_8)[0u];
let _e595 = (*p_8);
(*p_8) = (_e595 + (vec2<f32>((sin(((_e566 * 9f) + (_e569 * 0.53f))) + (0.6f * sin(((_e573 * 21f) - (_e569 * 0.71f))))), (sin(((_e581 * 8f) - (_e569 * 0.47f))) + (0.6f * sin(((_e586 * 19f) + (_e569 * 0.67f)))))) * (0.02f * _e563)));
let _e597 = (*p_8);
let _e600 = given.uStand[3u];
let _e604 = given.uStand;
return ((_e597 / vec2(_e600)) + _e604.yz);
}
fn main_1() {
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: vec3<f32>;
var param_306: vec2<f32>;
var param_307: vec3<f32>;
var param_308: f32;
var param_309: vec3<f32>;
var param_310: vec2<f32>;
var phi_6615_: vec2<f32>;
var phi_6616_: vec3<f32>;
let _e524 = gl_FragCoord_1[0u];
let _e527 = given.uRes[1u];
let _e529 = gl_FragCoord_1[1u];
let _e531 = gl_FragCoord_1;
let _e536 = vec4<f32>(_e524, (_e527 - _e529), _e531.z, _e531.w).xy;
let _e538 = given.uRes;
let _e542 = ((_e536 - (_e538 * 0.5f)) / vec2(_e527));
let _e544 = given.uSize;
let _e547 = (_e542 / vec2((0.5f + _e544)));
let _e549 = given.uWorld;
let _e550 = (_e549 > 0.5f);
phi_6615_ = _e547;
if _e550 {
param_303 = _e547;
let _e551 = worldStand_f((&param_303));
phi_6615_ = _e551;
}
let _e553 = phi_6615_;
param_304 = _e553;
let _e554 = render_f((&param_304));
let _e555 = max(_e554, vec3<f32>(0f, 0f, 0f));
phi_6616_ = _e555;
if _e550 {
param_305 = _e555;
param_306 = _e542;
let _e556 = worldColour_f((&param_305), (&param_306));
phi_6616_ = _e556;
}
let _e558 = phi_6616_;
param_307 = _e558;
let _e560 = given.uHue;
param_308 = _e560;
let _e561 = hueShift_f((&param_307), (&param_308));
param_309 = _e561;
let _e562 = grade_f((&param_309));
let _e564 = given.uTime;
param_310 = (_e536 + vec2((fract(_e564) * 91.7f)));
let _e569 = hash21_f((&param_310));
let _e574 = clamp((_e562 + vec3(((_e569 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e574.x, _e574.y, _e574.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
