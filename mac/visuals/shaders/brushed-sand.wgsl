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
var<private> bsD: f32;
var<private> bsSoft: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> bsGain: f32;
var<private> bsHalf: f32;
var<private> bsGel: vec3<f32>;
var<private> bsPx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e532 = (*p);
(*p) = fract((_e532 * vec2<f32>(105.354f, 406.228f)));
let _e535 = (*p);
let _e536 = (*p);
let _e539 = (*p);
(*p) = (_e539 + vec2(dot(_e535, (_e536 + vec2<f32>(47.04f, 47.04f)))));
let _e543 = (*p)[0u];
let _e545 = (*p)[1u];
return fract((_e543 * _e545));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e532 = (*c);
let _e540 = (*c)[2u];
let _e544 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e532.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e544)) * _e540);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e534 = (*c_1);
let _e539 = (*c_1);
let _e545 = (*c_1)[2u];
let _e547 = (*c_1)[1u];
let _e550 = mix(vec4<f32>(_e534.z, _e534.y, -1f, 0.6666667f), vec4<f32>(_e539.y, _e539.z, 0f, -0.33333334f), vec4(step(_e545, _e547)));
q = _e550;
let _e553 = (*c_1)[0u];
let _e558 = (*c_1)[0u];
let _e563 = q[0u];
let _e564 = (*c_1)[0u];
r = mix(vec4<f32>(_e550.x, _e550.y, _e550.w, _e553), vec4<f32>(_e558, _e550.y, _e550.z, _e550.x), vec4(step(_e563, _e564)));
let _e569 = r[0u];
let _e571 = r[3u];
let _e573 = r[1u];
let _e575 = (_e569 - min(_e571, _e573));
let _e577 = r[2u];
let _e578 = r[3u];
let _e579 = r[1u];
let _e586 = r[0u];
let _e589 = r[0u];
return vec3<f32>(abs((_e577 + ((_e578 - _e579) / ((6f * _e575) + 0.000001f)))), (_e575 / (_e586 + 0.000001f)), _e589);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6882_: bool;
let _e536 = given.uCalm;
let _e537 = (_e536 <= 0f);
phi_6882_ = _e537;
if _e537 {
let _e539 = given.uPull;
phi_6882_ = (_e539 <= 0f);
}
let _e542 = phi_6882_;
if _e542 {
let _e543 = (*c_2);
return _e543;
}
let _e544 = (*c_2);
param = _e544;
let _e545 = gradeToHsv_f((&param));
h = _e545;
let _e547 = given.uArcMid;
let _e549 = given.uArcWide;
let _e551 = h[0u];
let _e559 = h[1u];
let _e562 = h[2u];
param_1 = vec3<f32>(fract((_e547 + (_e549 * sin((6.2831855f * (_e551 - 0.32f)))))), (_e559 * 0.9f), _e562);
let _e564 = gradeToRgb_f((&param_1));
let _e565 = (*c_2);
let _e567 = given.uPull;
(*c_2) = mix(_e565, _e564, vec3(_e567));
let _e570 = (*c_2);
let _e572 = (*c_2);
(*c_2) = mix(_e572, vec3(dot(_e570, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e536));
let _e576 = min(_e536, 0.5f);
let _e577 = (*c_2);
return ((_e577 * (1f - (0.2f * _e576))) + vec3((0.024f * _e576)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e533 = (*turn);
let _e534 = (_e533 * 6.2831855f);
let _e535 = cos(_e534);
let _e536 = (*c_3);
let _e538 = (*c_3);
let _e543 = (*c_3);
return (((_e536 * _e535) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e538) * sin(_e534))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e543)) * (1f - _e535)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e532 = (*c_4);
return dot(_e532, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7118_: f32;
var phi_7119_: vec3<f32>;
var phi_7120_: f32;
let _e536 = (*c_5);
let _e540 = given.uTouch[0u];
(*c_5) = (min(_e536, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e540)));
let _e544 = (*c_5);
let _e547 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e544, vec3((1f + (select(1.1f, 0.7f, (_e547 < 0f)) * _e547)))), vec3<f32>(0f, 0f, 0f));
let _e555 = (*c_5);
param_2 = _e555;
let _e556 = worldLight_f((&param_2));
let _e559 = given.uTouch[3u];
phi_7118_ = _e556;
if (_e559 > 0f) {
let _e561 = (*c_5);
(*c_5) = max((_e561 + vec3((_e559 * (1f - (2f * min(_e556, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e569 = (*c_5);
param_3 = _e569;
let _e570 = worldLight_f((&param_3));
phi_7118_ = _e570;
}
let _e572 = phi_7118_;
let _e574 = given.uToned;
if (_e574 > 0f) {
let _e576 = clamp(_e572, 0f, 1f);
if (_e576 < 0.5f) {
let _e580 = given.uTones[0i];
let _e583 = given.uTones[1i];
phi_7119_ = mix(_e580, _e583, vec3(smoothstep(0f, 0.5f, _e576)));
} else {
let _e589 = given.uTones[1i];
let _e592 = given.uTones[2i];
phi_7119_ = mix(_e589, _e592, vec3(smoothstep(0.5f, 1f, _e576)));
}
let _e597 = phi_7119_;
let _e598 = (*c_5);
(*c_5) = mix(_e598, _e597, vec3(_e574));
}
let _e601 = (*c_5);
param_4 = _e601;
let _e602 = worldLight_f((&param_4));
let _e604 = (*c_5);
let _e607 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e602), _e604, vec3((1f + (select(1.2f, 1f, (_e607 < 0f)) * _e607)))), vec3<f32>(0f, 0f, 0f));
let _e617 = given.uMist[3u];
if (_e617 > 0f) {
let _e620 = (*p_1)[1u];
let _e622 = clamp((0.5f + _e620), 0f, 1f);
let _e624 = given.uMistFrom;
if (_e624 < 0f) {
phi_7120_ = mix(1f, (1f - _e622), -(_e624));
} else {
phi_7120_ = mix(1f, _e622, _e624);
}
let _e631 = phi_7120_;
let _e632 = (*c_5);
let _e634 = given.uMist;
(*c_5) = mix(_e632, _e634.xyz, vec3(clamp((_e617 * mix(1f, (1.4f * _e631), abs(_e624))), 0f, 1f)));
}
let _e643 = (*c_5);
let _e645 = given.uEdge;
let _e646 = (*p_1);
return (_e643 * (1f - (_e645 * smoothstep(0.3f, 1.05f, length((_e646 * vec2<f32>(0.8f, 1.1f)))))));
}
fn bsBell_f(x: ptr<function, f32>) -> f32 {
let _e532 = (*x);
let _e534 = (*x);
return exp((-(_e532) * _e534));
}
fn bsIn_f(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e533 = (*e);
let _e535 = (*e);
let _e536 = (*d);
return smoothstep(-(_e533), _e535, _e536);
}
fn bsWipe_f(d_1: ptr<function, f32>, left: ptr<function, f32>, ridge: ptr<function, f32>, strong: ptr<function, f32>) {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e538 = (*d_1);
param_5 = -(_e538);
let _e540 = bsSoft;
param_6 = _e540;
let _e541 = bsIn_f((&param_5), (&param_6));
let _e542 = (*strong);
let _e543 = (_e541 * _e542);
let _e544 = bsD;
let _e545 = bsD;
let _e546 = (*left);
bsD = mix(_e544, min(_e545, _e546), _e543);
let _e549 = (*strong);
let _e550 = (*ridge);
let _e552 = bsD;
let _e556 = (*d_1);
let _e557 = bsSoft;
let _e560 = bsSoft;
param_7 = ((_e556 - (1.6f * _e557)) / (1.5f * _e560));
let _e563 = bsBell_f((&param_7));
let _e567 = bsD;
bsD = (_e567 + ((((_e549 * _e550) * min((_e552 + 0.35f), 1.4f)) * _e563) * (1f - _e543)));
return;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e534 = (*p_2);
param_8 = _e534;
let _e535 = hash21_f((&param_8));
let _e536 = (*p_2);
param_9 = ((_e536 + vec2(_e535)) + vec2<f32>(17.3f, 17.3f));
let _e540 = hash21_f((&param_9));
return vec2<f32>(_e535, _e540);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e532 = (*n);
return fract((sin((_e532 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e532 = (*a);
let _e533 = cos(_e532);
let _e534 = (*a);
let _e535 = sin(_e534);
return mat2x2<f32>(vec2<f32>(_e533, -(_e535)), vec2<f32>(_e535, _e533));
}
fn bsWeather_f(p_3: ptr<function, vec2<f32>>) {
var g: vec2<f32>;
var param_10: f32;
var param_11: f32;
var r_1: vec2<f32>;
var param_12: vec2<f32>;
var f: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var phi_7076_: i32;
phi_7076_ = 0i;
loop {
let _e543 = phi_7076_;
if (_e543 < 3i) {
let _e545 = f32(_e543);
let _e550 = given.uOwn[7i];
let _e551 = smoothstep(0.5f, 1f, _e550);
param_10 = (0.3f - (0.22f * _e551));
let _e554 = rot_f((&param_10));
let _e555 = (*p_3);
g = ((_e554 * _e555) + vec2((_e545 * 3.3f)));
let _e562 = given.uTime;
let _e565 = g[1u];
let _e572 = g[0u];
g[0u] = (_e572 + ((0.012f * _e551) * sin((((_e562 * 0.5f) + (_e565 * 9f)) + _e545))));
let _e574 = g;
let _e578 = (vec2<f32>(1f, (3.2f - (2.2f * _e551))) * (0.06f + (0.035f * _e545)));
g = (_e574 / _e578);
let _e580 = g[0u];
let _e581 = floor(_e580);
param_11 = (_e581 + _e545);
let _e583 = hash11_f((&param_11));
let _e590 = g[1u];
g[1u] = (_e590 + ((_e562 * (0.22f + (0.1f * _e583))) * (1f - (0.45f * _e551))));
let _e592 = g[1u];
param_12 = ((vec2<f32>(_e581, floor(_e592)) + vec2((_e545 * 19f))) + vec2<f32>(0.5f, 0.5f));
let _e599 = hash22_f((&param_12));
r_1 = _e599;
let _e600 = g;
f = (((fract(_e600) - vec2<f32>(0.5f, 0.5f)) - ((_e599 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.7f, 0.3f))) * _e578);
let _e612 = r_1[0u];
let _e617 = f[0u];
let _e619 = f[1u];
let _e625 = r_1[0u];
let _e627 = r_1[0u];
let _e638 = r_1[1u];
let _e640 = given.uTexture;
param_13 = (length(vec2<f32>(_e617, max((abs(_e619) - (((0.06f + (0.03f * _e545)) * (1f - _e551)) * (0.5f + (0.5f * _e612)))), 0f))) - (mix(0.0024f, (0.0035f + ((0.0045f * _e625) * _e627)), _e551) * (1f + (0.35f * _e545))));
param_14 = 0.06f;
param_15 = 0.15f;
param_16 = ((0.95f * smoothstep(0f, 0.5f, _e550)) * step(_e638, ((0.55f + (0.3f * _e640)) + (0.2f * _e551))));
bsWipe_f((&param_13), (&param_14), (&param_15), (&param_16));
continue;
} else {
break;
}
continuing {
phi_7076_ = (_e543 + 1i);
}
}
return;
}
fn bsSeg_f(p_4: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> vec2<f32> {
let _e536 = (*b);
let _e537 = (*a_1);
let _e538 = (_e536 - _e537);
let _e539 = (*p_4);
let _e540 = (*a_1);
let _e541 = (_e539 - _e540);
let _e545 = clamp((dot(_e541, _e538) / dot(_e538, _e538)), 0f, 1f);
let _e549 = (*ra);
let _e550 = (*rb);
return vec2<f32>((length((_e541 - (_e538 * _e545))) - mix(_e549, _e550, _e545)), _e545);
}
fn bsLay_f(d_2: ptr<function, f32>, amt: ptr<function, f32>) {
var param_17: f32;
var param_18: f32;
let _e535 = bsD;
let _e536 = bsD;
let _e537 = (*amt);
let _e539 = (*d_2);
param_17 = -(_e539);
let _e541 = bsSoft;
param_18 = _e541;
let _e542 = bsIn_f((&param_17), (&param_18));
bsD = mix(_e535, max(_e536, _e537), _e542);
return;
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e537 = (*p_5);
let _e538 = floor(_e537);
let _e539 = (*p_5);
let _e540 = fract(_e539);
f_1 = ((_e540 * _e540) * (vec2<f32>(3f, 3f) - (_e540 * 2f)));
param_19 = _e538;
let _e545 = hash21_f((&param_19));
param_20 = (_e538 + vec2<f32>(1f, 0f));
let _e547 = hash21_f((&param_20));
let _e549 = f_1[0u];
param_21 = (_e538 + vec2<f32>(0f, 1f));
let _e552 = hash21_f((&param_21));
param_22 = (_e538 + vec2<f32>(1f, 1f));
let _e554 = hash21_f((&param_22));
let _e555 = f_1[0u];
let _e558 = f_1[1u];
return mix(mix(_e545, _e547, _e549), mix(_e552, _e554, _e555), _e558);
}
fn bsCalls_f(p_6: ptr<function, vec2<f32>>, quay: ptr<function, f32>) {
var q_1: vec2<f32>;
var l: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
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
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var q_2: vec2<f32>;
var u: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec2<f32>;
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
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var w: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var phi_7084_: i32;
var phi_7085_: f32;
var phi_7086_: f32;
var phi_7087_: f32;
var phi_7088_: f32;
let _e624 = given.uOwn[6i];
if (_e624 < 0f) {
let _e626 = (*p_6);
let _e627 = (*quay);
let _e629 = (_e626 - vec2<f32>(0.5f, _e627));
q_1 = _e629;
let _e630 = (_e629 - vec2<f32>(0f, 0.43f));
l = _e630;
let _e632 = l[1u];
let _e634 = l[0u];
let _e635 = atan2(_e632, _e634);
let _e636 = length(_e630);
let _e638 = given.uTime;
let _e641 = (0.12f * sin((_e638 * 0.17f)));
let _e647 = sign(_e635);
param_23 = vec2<f32>((_e635 * 30f), 1f);
let _e657 = noise_f((&param_23));
param_24 = vec2<f32>((_e636 * 4f), (_e635 * 40f));
let _e665 = noise_f((&param_24));
let _e672 = smoothstep(0.45f, 1f, abs(_e624));
let _e673 = (0.95f * _e672);
param_25 = (((min(abs(((_e635 - 0.16f) - _e641)), abs((((abs(_e635) - 3.1415927f) + (0.13f * _e647)) + (_e641 * _e647)))) - 0.085f) - (0.03f * _e657)) * max(_e636, 0.03f));
param_26 = ((0.06f + (0.5f * smoothstep(0.5f, 0.8f, _e665))) + (0.5f * _e636));
param_27 = 0.4f;
param_28 = _e673;
bsWipe_f((&param_25), (&param_26), (&param_27), (&param_28));
let _e674 = bsD;
let _e675 = bsD;
let _e681 = given.uLow;
bsD = mix(_e674, min(_e675, (0.1f + (8f * _e636))), ((0.85f * _e672) * smoothstep((-0.2f - (0.06f * _e681)), 0f, -(_e636))));
let _e689 = q_1[1u];
let _e692 = q_1[0u];
let _e694 = q_1[0u];
let _e696 = q_1[0u];
let _e702 = q_1[0u];
let _e704 = q_1[1u];
let _e712 = q_1[0u];
let _e718 = ((((_e689 - 0.07f) + (((0.9f * _e692) * _e694) * (1f + (4f * step(_e696, 0f))))) + (0.05f * abs((fract(((_e702 * 9f) + (2f * _e704))) - 0.5f)))) + (0.03f * abs((fract((_e712 * 23f)) - 0.5f))));
let _e719 = q_1[1u];
let _e723 = (3.3f * _e672);
param_29 = max(_e718, (-0.02f - _e719));
param_30 = _e723;
bsLay_f((&param_29), (&param_30));
param_31 = (_e629 * 30f);
let _e727 = noise_f((&param_31));
let _e731 = q_1[1u];
param_32 = (_e731 + 0.01f);
param_33 = 0.01f;
let _e733 = bsIn_f((&param_32), (&param_33));
param_34 = ((abs(_e718) - 0.005f) - (0.012f * _e727));
param_35 = 0.3f;
param_36 = 0.2f;
param_37 = ((0.8f * _e672) * _e733);
bsWipe_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e735 = q_1[1u];
let _e737 = (0.055f - (0.06f * _e735));
let _e738 = q_1[0u];
let _e741 = q_1[1u];
let _e743 = q_1[1u];
let _e746 = max((abs(_e738) - _e737), max((_e741 - 0.385f), (0.03f - _e743)));
param_38 = (_e746 - 0.006f);
param_39 = _e723;
bsLay_f((&param_38), (&param_39));
let _e748 = q_1[1u];
let _e754 = q_1[0u];
param_40 = (_e746 + 0.003f);
param_41 = mix((0.1f + (1.6f * smoothstep(0f, 1f, (-(_e754) / max(_e737, 0.01f))))), 3f, step(0.5f, fract(((_e748 * 6.6666665f) + 0.1f))));
param_42 = 0.1f;
param_43 = _e673;
bsWipe_f((&param_40), (&param_41), (&param_42), (&param_43));
let _e762 = q_1[0u];
let _e765 = q_1[1u];
let _e770 = (3.4f * _e672);
param_44 = max((abs(_e762) - 0.05f), (abs((_e765 - 0.39f)) - 0.008f));
param_45 = _e770;
bsLay_f((&param_44), (&param_45));
let _e771 = q_1[0u];
let _e774 = q_1[1u];
let _e779 = q_1[0u];
let _e782 = q_1[1u];
let _e786 = q_1[1u];
param_46 = min(max((abs(_e771) - 0.026f), (abs((_e774 - 0.43f)) - 0.034f)), max(((abs(_e779) - 0.034f) + (0.7f * (_e782 - 0.46f))), (abs((_e786 - 0.482f)) - 0.022f)));
param_47 = _e770;
bsLay_f((&param_46), (&param_47));
let _e792 = l[0u];
let _e795 = l[1u];
param_48 = max((abs(_e792) - 0.018f), (abs(_e795) - 0.024f));
param_49 = 0f;
param_50 = 0.5f;
param_51 = _e672;
bsWipe_f((&param_48), (&param_49), (&param_50), (&param_51));
let _e799 = q_1[0u];
let _e800 = q_1[1u];
param_52 = vec2<f32>((_e800 * 60f), 4f);
let _e803 = noise_f((&param_52));
let _e808 = q_1[1u];
let _e811 = q_1[1u];
param_53 = vec2<f32>((_e811 * 85f), 8f);
let _e814 = noise_f((&param_53));
let _e818 = q_1[1u];
param_54 = max((abs((_e799 + (0.02f * (_e803 - 0.5f)))) - ((0.02f - (0.1f * _e808)) * (0.3f + _e814))), (_e818 + 0.03f));
param_55 = 0.08f;
param_56 = 0.5f;
param_57 = (0.9f * _e672);
bsWipe_f((&param_54), (&param_55), (&param_56), (&param_57));
} else {
let _e822 = (*p_6);
let _e823 = (*quay);
let _e826 = given.uTime;
let _e833 = ((_e822 - vec2<f32>(0.3f, ((_e823 - 0.06f) + (0.002f * sin((_e826 * 0.33f)))))) * vec2<f32>(0.7692308f, 0.7692308f));
q_2 = _e833;
let _e835 = q_2[0u];
let _e838 = q_2[0u];
let _e840 = q_2[0u];
let _e842 = (0.085f + ((0.14f * _e838) * _e840));
let _e844 = q_2[1u];
let _e846 = q_2[1u];
let _e849 = q_2[0u];
let _e853 = q_2[1u];
u = (_e833 - vec2<f32>(0.03f, 0f));
let _e861 = u[0u];
let _e865 = u[1u];
let _e870 = u[0u];
let _e874 = u[1u];
let _e880 = q_2[0u];
let _e882 = q_2[1u];
let _e889 = q_2[1u];
let _e893 = max((abs((abs(((_e880 - 0.06f) - (0.12f * _e882))) - 0.085f)) - 0.03f), (abs((_e889 - 0.25f)) - 0.075f));
param_58 = _e833;
param_59 = vec2<f32>(-0.31f, 0.08f);
param_60 = vec2<f32>(-0.3f, 0.4f);
param_61 = 0.005f;
param_62 = 0.003f;
let _e894 = bsSeg_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62));
param_63 = _e833;
param_64 = vec2<f32>(0.36f, 0.08f);
param_65 = vec2<f32>(0.37f, 0.35f);
param_66 = 0.005f;
param_67 = 0.003f;
let _e896 = bsSeg_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
let _e899 = q_2[0u];
let _e900 = (_e899 - 0.08f);
let _e901 = q_2[1u];
let _e903 = max(_e900, 0f);
let _e913 = (((_e901 - 0.34f) - (0.2f * sqrt((_e903 + 0.0001f)))) - (0.02f * sin(((_e900 * 11f) - (_e826 * 0.15f)))));
param_68 = vec2<f32>((_e900 * 6f), (_e913 * 40f));
let _e924 = noise_f((&param_68));
let _e929 = smoothstep(0.45f, 1f, abs(_e624));
let _e930 = (0.8f * _e929);
param_69 = max(((abs(_e913) - 0.02f) - (0.1f * _e903)), -(_e899));
param_70 = (0.25f + (0.7f * smoothstep(0.4f, 0.8f, _e924)));
param_71 = 0.5f;
param_72 = _e930;
bsWipe_f((&param_69), (&param_70), (&param_71), (&param_72));
let _e933 = min(min(max(max((_e844 - _e842), (-0.05f - _e846)), (((abs(_e849) - 0.42f) - ((select(0.45f, 0.9f, (_e835 < 0f)) * 0.25f) * (_e853 - 0.03f))) * 0.9f)), min(max((abs(_e861) - 0.27f), (abs((_e865 - 0.115f)) - 0.03f)), max((abs((_e870 + 0.03f)) - 0.2f), (abs((_e874 - 0.165f)) - 0.024f)))), min(_e893, min(_e894.x, _e896.x)));
param_73 = (_e933 - 0.012f);
param_74 = 0.5f;
param_75 = 0.2f;
param_76 = (0.6f * _e929);
bsWipe_f((&param_73), (&param_74), (&param_75), (&param_76));
param_77 = _e933;
param_78 = (3.4f * _e929);
bsLay_f((&param_77), (&param_78));
let _e937 = q_2[1u];
let _e942 = q_2[0u];
let _e946 = (0.9f * _e929);
param_79 = max((abs(((_e937 - _e842) + 0.006f)) - 0.004f), (abs(_e942) - 0.4f));
param_80 = 0.1f;
param_81 = 0.3f;
param_82 = _e946;
bsWipe_f((&param_79), (&param_80), (&param_81), (&param_82));
let _e948 = q_2[1u];
param_83 = max((_e893 + 0.004f), (abs((_e948 - 0.275f)) - 0.022f));
param_84 = 0.4f;
param_85 = 0.2f;
param_86 = _e946;
bsWipe_f((&param_83), (&param_84), (&param_85), (&param_86));
param_87 = _e833;
param_88 = vec2<f32>(-0.3f, 0.39f);
param_89 = vec2<f32>(0f, 0.31f);
param_90 = 0.002f;
param_91 = 0.002f;
let _e953 = bsSeg_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
param_92 = _e953.x;
param_93 = 0.4f;
param_94 = 0.2f;
param_95 = _e930;
bsWipe_f((&param_92), (&param_93), (&param_94), (&param_95));
phi_7084_ = 0i;
loop {
let _e956 = phi_7084_;
if (_e956 < 4i) {
let _e958 = f32(_e956);
let _e959 = (_e958 < 1.5f);
let _e960 = select(0.028f, 0.033f, _e959);
let _e961 = q_2[0u];
let _e966 = q_2[1u];
if (_e958 < 0.5f) {
phi_7086_ = 0.005f;
} else {
if _e959 {
phi_7085_ = 0.045f;
} else {
phi_7085_ = select(0.163f, 0.113f, (_e958 < 2.5f));
}
let _e971 = phi_7085_;
phi_7086_ = _e971;
}
let _e973 = phi_7086_;
let _e975 = vec2<f32>(((fract((_e961 / _e960)) - 0.5f) * _e960), (_e966 - _e973));
w = _e975;
let _e976 = bsGain;
let _e978 = q_2[0u];
let _e983 = ((floor((_e978 / _e960)) + 20f) + (_e958 * 5f));
let _e991 = given.uBands[i32((_e983 - (floor((_e983 / 16f)) * 16f)))];
let _e994 = q_2[0u];
param_96 = vec2<f32>(floor((_e994 / _e960)), _e958);
let _e998 = hash21_f((&param_96));
let _e1001 = q_2[0u];
if _e959 {
phi_7087_ = 0.37f;
} else {
phi_7087_ = select(0.18f, 0.26f, (_e958 < 2.5f));
}
let _e1008 = phi_7087_;
let _e1009 = step(abs((_e1001 - select(0.015f, 0f, _e959))), _e1008);
if _e959 {
phi_7088_ = (length(_e975) - 0.0075f);
} else {
let _e1013 = w[0u];
let _e1017 = w[1u];
phi_7088_ = max((abs(_e1013) - 0.008f), (abs(_e1017) - 0.009f));
}
let _e1022 = phi_7088_;
param_97 = _e1022;
param_98 = 0.03f;
param_99 = 0.4f;
param_100 = ((smoothstep(0f, 0.15f, ((0.62f + ((0.4f * _e976) * _e991)) - _e998)) * _e1009) * _e929);
bsWipe_f((&param_97), (&param_98), (&param_99), (&param_100));
let _e1025 = q_2[1u];
let _e1028 = w[0u];
let _e1029 = q_2[1u];
param_101 = vec2<f32>((_e1029 * 80f), _e958);
let _e1032 = noise_f((&param_101));
let _e1037 = q_2[1u];
let _e1039 = q_2[0u];
param_102 = vec2<f32>((_e1037 * 70f), floor((_e1039 / _e960)));
let _e1043 = noise_f((&param_102));
param_103 = max((abs((_e1028 + (0.01f * (_e1032 - 0.5f)))) - (0.006f * _e1043)), max((_e1025 - -0.06f), ((-0.13f - _e1025) - (0.05f * _e958))));
param_104 = 0.2f;
param_105 = 0.4f;
param_106 = (((0.8f * step(2.5f, _e958)) * _e1009) * _e929);
bsWipe_f((&param_103), (&param_104), (&param_105), (&param_106));
continue;
} else {
break;
}
continuing {
phi_7084_ = (_e956 + 1i);
}
}
}
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_336_: bool;
var phi_343_: bool;
var phi_350_: bool;
let _e533 = (*uv)[0u];
let _e534 = (_e533 < 0f);
phi_336_ = _e534;
if !(_e534) {
let _e536 = (*uv)[0u];
phi_336_ = (_e536 > 1f);
}
let _e539 = phi_336_;
phi_343_ = _e539;
if !(_e539) {
let _e542 = (*uv)[1u];
phi_343_ = (_e542 < 0f);
}
let _e545 = phi_343_;
phi_350_ = _e545;
if !(_e545) {
let _e548 = (*uv)[1u];
phi_350_ = (_e548 > 1f);
}
let _e551 = phi_350_;
if _e551 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e552 = (*uv);
let _e553 = textureSample(uMapT, uMapS, _e552);
return _e553;
}
fn bsMoon_f(q_3: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, r_2: ptr<function, f32>, base: ptr<function, f32>) {
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var phi_7070_: i32;
var phi_7075_: f32;
var phi_7074_: f32;
var phi_7072_: f32;
var phi_7071_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e548 = (*q_3);
let _e549 = (*c_6);
let _e552 = (*r_2);
let _e553 = (length((_e548 - _e549)) - _e552);
let _e556 = given.uOwn[7i];
let _e557 = -(_e556);
let _e558 = smoothstep(0f, 0.5f, _e557);
let _e562 = bsD;
bsD = (_e562 + ((1.1f * _e558) * smoothstep(0f, 0.35f, _e553)));
let _e564 = bsD;
let _e565 = bsD;
bsD = mix(_e564, min(_e565, (0.5f + (4f * max(_e553, 0f)))), ((0.6f * _e558) * smoothstep(-0.25f, 0f, -(_e553))));
let _e575 = (*q_3);
param_107 = (_e575 * 11f);
let _e577 = noise_f((&param_107));
param_108 = _e553;
param_109 = (0.03f + (0.3f * smoothstep(0.5f, 0.8f, _e577)));
param_110 = 0.8f;
param_111 = _e558;
bsWipe_f((&param_108), (&param_109), (&param_110), (&param_111));
if (_e556 < -0.4f) {
phi_7070_ = 0i;
loop {
let _e583 = phi_7070_;
if (_e583 < 2i) {
let _e585 = f32(_e583);
let _e587 = (*q_3)[0u];
phi_7075_ = (((_e587 * (1.7f + (1.2f * _e585))) + 3.7f) + (5.1f * _e585));
phi_7074_ = 0.5f;
phi_7072_ = 0f;
phi_7071_ = 0i;
loop {
let _e595 = phi_7075_;
let _e597 = phi_7074_;
let _e599 = phi_7072_;
let _e601 = phi_7071_;
local = _e599;
if (_e601 < 4i) {
local_1 = ((_e595 * 1.93f) + 0.7f);
local_2 = (_e597 * 0.46f);
local_3 = (_e599 + (_e597 * abs(((fract(_e595) * 2f) - 1f))));
continue;
} else {
break;
}
continuing {
let _e660 = local_1;
phi_7075_ = _e660;
let _e663 = local_2;
phi_7074_ = _e663;
let _e666 = local_3;
phi_7072_ = _e666;
phi_7071_ = (_e601 + 1i);
}
}
let _e613 = (*base);
let _e617 = local;
let _e620 = smoothstep(0.4f, 1f, _e557);
let _e624 = (*q_3)[1u];
let _e625 = (_e624 - (_e613 + (((0.62f - (0.3f * _e585)) * (_e617 - 0.2f)) * _e620)));
param_112 = 0.7f;
let _e626 = rot_f((&param_112));
let _e627 = (*q_3);
param_113 = ((_e626 * _e627) * vec2<f32>(6f, 34f));
let _e630 = noise_f((&param_113));
let _e631 = (*q_3)[1u];
let _e632 = (*base);
let _e638 = bsD;
let _e642 = (*q_3)[1u];
let _e643 = (*base);
param_114 = -(_e625);
let _e649 = bsSoft;
param_115 = _e649;
let _e650 = bsIn_f((&param_114), (&param_115));
bsD = mix(_e638, ((2.6f - (0.5f * _e585)) - ((2f * smoothstep(0.35f, 0.65f, ((_e630 + (0.9f * (_e631 - _e632))) - 0.2f))) * smoothstep(0.02f, 0.2f, (_e642 - _e643)))), (_e650 * _e620));
param_116 = (abs(_e625) - 0.002f);
param_117 = 0.3f;
param_118 = 0.1f;
param_119 = (0.7f * _e620);
bsWipe_f((&param_116), (&param_117), (&param_118), (&param_119));
continue;
} else {
break;
}
continuing {
phi_7070_ = (_e583 + 1i);
}
}
}
return;
}
fn bsSwipe_f(p_7: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, len: ptr<function, f32>, wide: ptr<function, f32>, bow: ptr<function, f32>, left_1: ptr<function, f32>, strong_1: ptr<function, f32>) {
var q_4: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var phi_496_: bool;
let _e545 = (*p_7);
let _e546 = (*c_7);
q_4 = (_e545 - _e546);
let _e549 = q_4[0u];
let _e550 = (*len);
let _e551 = (_e549 / _e550);
let _e552 = abs(_e551);
let _e553 = (_e552 > 1.15f);
phi_496_ = _e553;
if !(_e553) {
let _e556 = q_4[1u];
let _e558 = (*wide);
let _e560 = (*bow);
phi_496_ = (abs(_e556) > ((_e558 + 0.07f) + abs(_e560)));
}
let _e565 = phi_496_;
if _e565 {
return;
}
let _e566 = (*bow);
let _e568 = (1f - (_e551 * _e551));
let _e571 = q_4[1u];
q_4[1u] = (_e571 + (_e566 * _e568));
let _e573 = (*wide);
let _e579 = q_4[0u];
let _e582 = (*c_7)[1u];
let _e585 = q_4[1u];
let _e586 = (*wide);
param_120 = vec2<f32>(((_e579 * 5f) + (_e582 * 91f)), ((_e585 / _e586) * 4f));
let _e590 = noise_f((&param_120));
let _e591 = q_4[1u];
let _e593 = q_4[0u];
let _e596 = (*c_7)[0u];
let _e598 = (*c_7)[1u];
param_121 = vec2<f32>((_e593 * 16f), ((_e596 * 37f) + (_e598 * 71f)));
let _e602 = noise_f((&param_121));
let _e610 = (*left_1);
param_122 = ((abs(_e591) - ((_e573 * (sqrt(max(_e568, 0f)) - (0.25f * _e551))) * (0.75f + (0.5f * _e602)))) + max((_e552 - 1f), 0f));
param_123 = (_e610 + (0.45f * smoothstep(0.6f, 0.9f, _e590)));
param_124 = 0.9f;
let _e614 = (*strong_1);
param_125 = _e614;
bsWipe_f((&param_122), (&param_123), (&param_124), (&param_125));
return;
}
fn bsTown_f(p_8: ptr<function, vec2<f32>>) {
var q_5: vec2<f32>;
var param_126: f32;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: vec2<f32>;
var h_1: vec2<f32>;
var param_148: f32;
var param_149: f32;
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
var param_160: f32;
var wc: vec2<f32>;
var wi: vec2<f32>;
var wf: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var st: array<vec2<f32>, 4>;
var g_1: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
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
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var m: vec4<f32>;
var param_182: vec2<f32>;
var c_8: vec2<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var rb_1: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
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
var param_207: f32;
var param_208: f32;
var param_209: f32;
var l_1: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: vec2<f32>;
var param_224: f32;
var b_1: vec2<f32>;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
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
var param_275: vec2<f32>;
var phi_7103_: f32;
var phi_7104_: i32;
var phi_7105_: i32;
var phi_4619_: bool;
var phi_4628_: bool;
var phi_7108_: f32;
var phi_7106_: i32;
var phi_7107_: i32;
var phi_5494_: bool;
var phi_5501_: bool;
var phi_5507_: bool;
var local_4: i32;
let _e694 = bsHalf;
let _e696 = clamp((_e694 * 1.1764705f), 0f, 1f);
let _e698 = vec2<f32>((0.28f * _e696), -0.2f);
let _e699 = (*p_8);
let _e703 = given.uOwn[3i];
if (_e703 > 0f) {
phi_7103_ = (1f - (0.36f * _e703));
} else {
phi_7103_ = (1f - (0.5f * _e703));
}
let _e710 = phi_7103_;
q_5 = ((((_e699 - _e698) * _e710) * (1.6f - (0.6f * _e696))) + _e698);
let _e719 = q_5[0u];
q_5[0u] = (_e719 + (0.46f * (1f - _e696)));
let _e723 = given.uOwn[5i];
let _e726 = q_5[1u];
q_5[1u] = (_e726 - (0.12f * _e723));
let _e730 = given.uOwn[0i];
param_126 = 0.12f;
let _e731 = rot_f((&param_126));
let _e732 = q_5;
let _e733 = (_e731 * _e732);
param_127 = (_e733 * vec2<f32>(1.8f, 15f));
let _e735 = noise_f((&param_127));
param_128 = ((_e733 * vec2<f32>(4.5f, 44f)) + vec2<f32>(4f, 4f));
let _e739 = noise_f((&param_128));
let _e742 = q_5;
let _e747 = given.uPad;
let _e756 = given.uDrone;
let _e759 = (*p_8)[1u];
bsD = (((0.35f + (2.5f * smoothstep(0f, (0.8f + (0.2f * _e747)), length(((_e742 - vec2<f32>(0.42f, 0f)) * vec2<f32>(0.7f, 1.1f)))))) + smoothstep(0.4f, 0.8f, ((_e735 * 0.6f) + (_e739 * 0.4f)))) + ((1.5f * _e756) * smoothstep(0.1f, 0.5f, _e759)));
phi_7104_ = 0i;
loop {
let _e764 = phi_7104_;
if (_e764 < 3i) {
let _e766 = f32(_e764);
param_129 = (-0.2f - (0.05f * _e766));
let _e769 = rot_f((&param_129));
let _e770 = q_5;
let _e793 = given.uOwn[7i];
let _e797 = given.uOwn[6i];
param_130 = (_e769 * (_e770 - vec2<f32>(((0.3f + (0.2f * _e766)) - ((0.15f * _e766) * _e766)), (0.18f + (0.11f * _e766)))));
param_131 = vec2<f32>(0f, 0f);
param_132 = (0.62f - (0.07f * _e766));
param_133 = ((0.014f + (0.022f * _e747)) + (0.004f * _e766));
param_134 = 0.05f;
param_135 = (0.25f + (0.25f * _e766));
param_136 = ((0.7f + (0.3f * _e747)) * (1f - (0.85f * max(abs(_e793), (smoothstep(0.45f, 1f, abs(_e797)) * step(_e797, 0f))))));
bsSwipe_f((&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
continue;
} else {
break;
}
continuing {
phi_7104_ = (_e764 + 1i);
}
}
let _e807 = bsD;
let _e808 = clamp(_e730, 0f, 1f);
let _e809 = q_5[0u];
let _e815 = clamp(-(_e730), 0f, 1f);
bsD = (max((_e807 - (_e808 * smoothstep(-0.2f, 0.4f, _e809))), 0.1f) + _e815);
let _e819 = given.uOwn[7i];
if (_e819 < 0f) {
let _e821 = q_5;
param_137 = _e821;
param_138 = vec2<f32>(0.16f, 0.2f);
param_139 = 0.1f;
param_140 = -0.04f;
bsMoon_f((&param_137), (&param_138), (&param_139), (&param_140));
}
let _e822 = q_5[1u];
let _e824 = q_5[0u];
param_141 = vec2<f32>((_e824 * 5f), 2f);
let _e827 = noise_f((&param_141));
let _e830 = q_5[1u];
param_142 = max(((_e822 + 0.035f) - (0.05f * _e827)), (-0.2f - _e830));
param_143 = 2.7f;
bsLay_f((&param_142), (&param_143));
let _e833 = q_5[1u];
let _e834 = q_5[0u];
let _e839 = q_5[0u];
param_144 = vec2<f32>((_e839 * 12f), 3f);
let _e842 = noise_f((&param_144));
param_145 = ((_e833 - (0.4f - (0.62f * smoothstep(-0.72f, 0.3f, _e834)))) - (0.02f * _e842));
param_146 = 3.4f;
bsLay_f((&param_145), (&param_146));
phi_7105_ = 5i;
loop {
let _e846 = phi_7105_;
if (_e846 >= 0i) {
let _e848 = f32(_e846);
let _e851 = q_5[0u];
let _e857 = ((-0.16f + (0.085f * _e848)) + (0.012f * sin(((_e851 * 6f) + (_e848 * 2f)))));
let _e859 = (0.115f - (0.006f * _e848));
let _e860 = q_5[0u];
let _e862 = (_e848 * 0.37f);
let _e864 = (((_e860 / _e859) + _e862) + 20f);
let _e865 = floor(_e864);
param_147 = vec2<f32>(_e865, (_e848 + 3f));
let _e868 = hash21_f((&param_147));
let _e870 = fract((_e868 * 57f));
let _e873 = (0.145f * _e848);
let _e880 = (((((_e865 + 0.5f) - _e862) - 20f) * _e859) > (0.26f - _e873));
phi_4619_ = _e880;
if !(_e880) {
let _e882 = q_5[1u];
phi_4619_ = (_e882 < (_e857 - 0.01f));
}
let _e886 = phi_4619_;
phi_4628_ = _e886;
if !(_e886) {
let _e888 = q_5[1u];
phi_4628_ = (_e888 > (_e857 + 0.2f));
}
let _e892 = phi_4628_;
if _e892 {
continue;
}
let _e895 = given.uOwn[2i];
let _e900 = smoothstep(-1f, 0f, ((((_e895 * 6f) + 5f) - _e848) + _e868));
if (_e900 <= 0f) {
continue;
}
let _e905 = q_5[1u];
let _e907 = vec2<f32>(((fract(_e864) - 0.5f) * _e859), (_e905 - _e857));
h_1 = _e907;
let _e910 = (_e859 * (0.3f + (0.17f * _e870)));
let _e911 = (0.055f * fract((_e868 * 331f)));
let _e912 = (0.065f + _e911);
if (_e868 > 0.45f) {
let _e915 = h_1[0u];
phi_7108_ = (0.75f * (_e910 - abs(_e915)));
} else {
phi_7108_ = 0.004f;
}
let _e920 = phi_7108_;
let _e922 = h_1[0u];
let _e926 = h_1[1u];
let _e928 = h_1[1u];
let _e931 = max((abs(_e922) - _e910), max((_e926 - _e912), -(_e928)));
let _e932 = h_1[0u];
let _e935 = h_1[1u];
let _e939 = h_1[1u];
param_148 = max((abs(_e932) - _e910), max((((_e935 - _e912) - _e920) * 0.8f), -(_e939)));
param_149 = 3.4f;
bsLay_f((&param_148), (&param_149));
let _e943 = bsD;
let _e946 = q_5;
param_150 = (_e907 * vec2<f32>(60f, 20f));
let _e955 = noise_f((&param_150));
let _e958 = h_1[0u];
let _e965 = given.uLow;
let _e972 = smoothstep(0.5f, 1f, _e819);
param_151 = (-0.003f - _e931);
let _e977 = bsSoft;
param_152 = _e977;
let _e978 = bsIn_f((&param_151), (&param_152));
bsD = mix(_e943, (((((((((mix(0f, 0.7f, _e870) + 0.3f) + smoothstep(0.05f, 0.9f, length((_e946 - vec2<f32>(0.2f, 0f))))) - (0.5f * max(_e895, 0f))) + (0.6f * _e955)) + (1.1f * smoothstep(-0.3f, 0.6f, (-(_e958) / _e910)))) - (0.25f * _e965)) - (0.9f * _e808)) + (0.8f * _e815)) + (0.8f * _e972)), (_e978 * _e900));
let _e981 = h_1[1u];
let _e985 = h_1[0u];
let _e991 = h_1[1u];
param_153 = ((abs(max((((_e981 - _e912) - _e920) * 0.8f), (abs(_e985) - _e910))) - 0.0034f) + step(_e991, (_e912 * 0.9f)));
param_154 = 0.3f;
param_155 = 0.2f;
param_156 = (0.85f * _e900);
bsWipe_f((&param_153), (&param_154), (&param_155), (&param_156));
if (_e819 > 0.5f) {
let _e997 = h_1[0u];
let _e1001 = h_1[1u];
param_157 = max(((abs(_e997) - _e910) - 0.005f), (abs((((_e1001 - _e912) - _e920) - 0.003f)) - 0.013f));
param_158 = 0.02f;
param_159 = 0.2f;
param_160 = ((0.95f * _e972) * _e900);
bsWipe_f((&param_157), (&param_158), (&param_159), (&param_160));
}
let _e1010 = h_1[0u];
let _e1011 = (_e910 * 0.95f);
let _e1013 = h_1[1u];
let _e1016 = vec2<f32>((_e1010 / _e1011), ((_e1013 - 0.018f) * 29.411762f));
wc = _e1016;
let _e1017 = floor(_e1016);
wi = _e1017;
let _e1021 = ((fract(_e1016) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(_e1011, 0.034f));
wf = _e1021;
param_161 = (_e1017 + vec2<f32>((_e865 * 7f), (_e848 * 13f)));
let _e1026 = hash21_f((&param_161));
let _e1029 = ((_e865 * 5f) + (_e848 * 3f));
let _e1037 = given.uBands[i32((_e1029 - (floor((_e1029 / 16f)) * 16f)))];
let _e1040 = bsGain;
let _e1047 = wc[0u];
let _e1052 = wc[1u];
let _e1056 = wi[1u];
let _e1063 = ((((smoothstep(0f, 0.15f, (((0.42f + (0.5f * _e895)) + ((0.35f * _e1040) * _e1037)) - _e1026)) * step(abs(_e1047), 1f)) * step(0f, _e1052)) * step(_e1056, (floor(((_e911 + 0.044999998f) * 29.411762f)) - 0.5f))) * _e900);
let _e1065 = wf[0u];
let _e1069 = wf[1u];
param_162 = max((abs(_e1065) - 0.0085f), (abs(_e1069) - 0.0115f));
param_163 = 0.04f;
param_164 = 0.5f;
param_165 = _e1063;
bsWipe_f((&param_162), (&param_163), (&param_164), (&param_165));
let _e1074 = dot(_e1021, _e1021);
let _e1079 = bsD;
let _e1082 = bsD;
bsD = (_e1082 - (((_e1063 * 0.5f) * exp((_e1074 * -2500f))) * min(_e1079, 1f)));
continue;
} else {
break;
}
continuing {
phi_7105_ = (_e846 - 1i);
}
}
st = array<vec2<f32>, 4>(vec2<f32>(0.06f, -0.16f), vec2<f32>(-0.2f, 0.02f), vec2<f32>(-0.09f, 0.12f), vec2<f32>(-0.46f, 0.32f));
phi_7106_ = 0i;
loop {
let _e1086 = phi_7106_;
if (_e1086 < 3i) {
let _e1088 = (_e1086 + 1i);
let _e1089 = q_5;
param_166 = _e1089;
let _e1091 = st[_e1086];
param_167 = _e1091;
let _e1093 = st[_e1088];
param_168 = _e1093;
param_169 = 0f;
param_170 = 0f;
let _e1094 = bsSeg_f((&param_166), (&param_167), (&param_168), (&param_169), (&param_170));
g_1 = _e1094;
let _e1096 = g_1[0u];
param_171 = (_e1096 - 0.032f);
param_172 = 3.2f;
bsLay_f((&param_171), (&param_172));
let _e1098 = f32(_e1086);
let _e1100 = (0.0155f - (0.0015f * _e1098));
let _e1101 = q_5[1u];
let _e1109 = g_1[0u];
let _e1115 = g_1[1u];
param_173 = max((abs(((fract(((_e1101 - -0.16f) / _e1100)) - 0.5f) * _e1100)) - 0.0034f), ((_e1109 - 0.024f) + (0.003f * _e1098)));
param_174 = 0.35f;
param_175 = 0.3f;
param_176 = ((0.9f * smoothstep(0f, 0.06f, _e1115)) * (1f - (0.3f * _e1098)));
bsWipe_f((&param_173), (&param_174), (&param_175), (&param_176));
local_4 = _e1088;
continue;
} else {
break;
}
continuing {
let _e1557 = local_4;
phi_7106_ = _e1557;
}
}
let _e1121 = q_5[1u];
param_177 = (-0.16f - _e1121);
let _e1123 = bsSoft;
param_178 = _e1123;
let _e1124 = bsIn_f((&param_177), (&param_178));
let _e1125 = q_5;
param_179 = (_e1125 * vec2<f32>(2f, 60f));
let _e1127 = noise_f((&param_179));
let _e1129 = q_5;
param_180 = (_e1129 * vec2<f32>(7f, 140f));
let _e1131 = noise_f((&param_180));
let _e1133 = ((_e1127 * 0.6f) + (_e1131 * 0.4f));
let _e1134 = q_5[0u];
let _e1140 = q_5[0u];
let _e1148 = q_5[0u];
param_181 = vec2<f32>(((_e1148 * 40f) + (2.5f * (_e1133 - 0.5f))), 1f);
let _e1154 = noise_f((&param_181));
let _e1157 = given.uOwn[2i];
let _e1166 = q_5[0u];
let _e1170 = q_5[1u];
let _e1174 = given.uMid;
let _e1179 = bsD;
bsD = mix(_e1179, max((((((2.9f - (0.9f * smoothstep(-0.3f, 0.5f, _e1134))) - ((1.5f * smoothstep(0.5f, 0.75f, _e1133)) * smoothstep(-0.5f, 0.4f, _e1140))) - (1.2f * _e808)) + (0.5f * _e815)) - ((((((2.6f + (1.2f * _e1157)) * smoothstep((0.55f - (0.1f * _e1157)), 0.72f, _e1154)) * smoothstep(0.32f, 0.5f, _e1133)) * smoothstep(-0.35f, 0f, -(_e1166))) * smoothstep(-0.44f, -0.2f, _e1170)) * (0.75f + (0.4f * _e1174)))), 0.08f), _e1124);
if (_e1124 > 0f) {
phi_7107_ = 0i;
loop {
let _e1184 = phi_7107_;
if (_e1184 < 5i) {
let _e1186 = f32(_e1184);
let _e1187 = (_e1186 + 0.5f);
let _e1190 = (*p_8)[0u];
param_182 = vec2<f32>((0.5f + (_e1190 * 0.5555556f)), (_e1187 * 0.2f));
let _e1194 = piece_f((&param_182));
m = _e1194;
let _e1199 = given.uTime;
let _e1207 = vec2<f32>((mix(0f, 0.75f, fract((_e1186 * 0.618f))) + (0.02f * sin(((_e1199 * 0.05f) + _e1186)))), (-0.19999999f - (_e1187 * 0.056f)));
c_8 = _e1207;
let _e1209 = bsGel;
let _e1211 = m[3u];
let _e1214 = q_5[1u];
let _e1216 = c_8[1u];
param_183 = ((_e1214 - _e1216) * 20f);
let _e1219 = bsBell_f((&param_183));
let _e1221 = bsGel;
bsGel = (_e1221 + ((_e1194.xyz - (_e1209 * _e1211)) * _e1219));
let _e1227 = m[3u];
let _e1231 = bsGain;
let _e1235 = q_5;
param_184 = _e1235;
param_185 = _e1207;
param_186 = (0.16f + (0.1f * _e1186));
param_187 = ((0.004f + (_e1187 * 0.0016000001f)) * (0.6f + ((1.4f * clamp((_e1227 * 1.4f), 0f, 1f)) * _e1231)));
param_188 = 0.01f;
param_189 = 0.15f;
param_190 = 0.85f;
bsSwipe_f((&param_184), (&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190));
continue;
} else {
break;
}
continuing {
phi_7107_ = (_e1184 + 1i);
}
}
}
let _e1237 = q_5;
let _e1239 = given.uTime;
let _e1245 = (_e1237 - vec2<f32>(-0.47f, (-0.35f + (0.002f * sin((_e1239 * 0.37f))))));
rb_1 = _e1245;
let _e1247 = rb_1[0u];
if (abs(_e1247) < 0.4f) {
param_191 = _e1245;
param_192 = vec2<f32>(0.02f, -0.012f);
param_193 = 0.33f;
param_194 = 0.017f;
param_195 = -0.004f;
param_196 = 0.5f;
param_197 = 0.85f;
bsSwipe_f((&param_191), (&param_192), (&param_193), (&param_194), (&param_195), (&param_196), (&param_197));
let _e1250 = rb_1[0u];
let _e1252 = rb_1[0u];
let _e1254 = (0.012f + ((0.55f * _e1250) * _e1252));
let _e1256 = rb_1[1u];
let _e1258 = rb_1[0u];
let _e1264 = rb_1[1u];
let _e1266 = rb_1[0u];
param_198 = max((_e1256 - _e1254), max(((-0.032f + (0.6f * max((abs(_e1258) - 0.09f), 0f))) - _e1264), (abs(_e1266) - 0.15f)));
param_199 = 3.3f;
bsLay_f((&param_198), (&param_199));
let _e1271 = rb_1[1u];
let _e1275 = rb_1[0u];
param_200 = max((abs((_e1271 - _e1254)) - 0.0038f), (abs(_e1275) - 0.147f));
param_201 = 0.1f;
param_202 = 0.3f;
param_203 = 0.9f;
bsWipe_f((&param_200), (&param_201), (&param_202), (&param_203));
}
let _e1279 = q_5[1u];
let _e1284 = q_5[0u];
param_204 = ((abs((_e1279 - -0.154f)) - 0.004f) + (2f * max((_e1284 - 0.26f), 0f)));
param_205 = 0.35f;
param_206 = 0.4f;
param_207 = 0.95f;
bsWipe_f((&param_204), (&param_205), (&param_206), (&param_207));
let _e1289 = q_5[1u];
let _e1294 = q_5[0u];
param_208 = max((abs((_e1289 + 0.168f)) - 0.009f), (_e1294 - 0.27f));
param_209 = 3.3f;
bsLay_f((&param_208), (&param_209));
let _e1297 = q_5;
let _e1298 = (_e1297 - vec2<f32>(0.2f, 0.005f));
l_1 = _e1298;
let _e1300 = given.uLow;
let _e1304 = given.uMic;
let _e1307 = bsD;
let _e1308 = bsD;
let _e1309 = length(_e1298);
let _e1315 = given.uSpace;
param_210 = (((_e1298 / vec2((_e1309 + 0.0001f))) * 4f) + vec2<f32>(9f, 9f));
let _e1326 = noise_f((&param_210));
bsD = mix(_e1307, min(_e1308, (0.25f + ((10f * _e1309) / ((1f + (0.5f * _e1300)) + (0.4f * _e1304))))), ((0.8f * smoothstep((-0.15f - (0.1f * _e1315)), 0f, -(_e1309))) * (0.75f + (0.25f * _e1326))));
let _e1332 = l_1[0u];
let _e1336 = l_1[1u];
let _e1338 = q_5[1u];
param_211 = max((abs(_e1332) - 0.0035f), max((_e1336 + 0.01f), (-0.16f - _e1338)));
param_212 = 3.2f;
bsLay_f((&param_211), (&param_212));
param_213 = (_e1309 - 0.017f);
param_214 = 0f;
param_215 = 0.6f;
param_216 = 1f;
bsWipe_f((&param_213), (&param_214), (&param_215), (&param_216));
let _e1343 = q_5[1u];
let _e1347 = l_1[0u];
let _e1348 = q_5[1u];
param_217 = vec2<f32>((_e1348 * 60f), 4f);
let _e1351 = noise_f((&param_217));
let _e1356 = q_5[1u];
param_218 = vec2<f32>((_e1356 * 95f), 8f);
let _e1359 = noise_f((&param_218));
let _e1363 = q_5[1u];
let _e1367 = q_5[1u];
param_219 = max((abs((_e1347 + (0.02f * (_e1351 - 0.5f)))) - ((0.012f + (0.05f * (-0.16f - _e1343))) * (0.35f + _e1359))), (_e1363 + 0.17999999f));
param_220 = 0.06f;
param_221 = 0.6f;
param_222 = (0.95f * smoothstep(-0.5f, -0.42f, _e1367));
bsWipe_f((&param_219), (&param_220), (&param_221), (&param_222));
let _e1372 = given.uOwn[6i];
let _e1373 = abs(_e1372);
if (_e1373 > 0.45f) {
let _e1375 = q_5;
param_223 = _e1375;
param_224 = -0.16f;
bsCalls_f((&param_223), (&param_224));
}
let _e1376 = q_5;
b_1 = (_e1376 - vec2<f32>(0.52f, (-0.235f + (0.003f * sin((_e1239 * 0.4f))))));
param_225 = (0.02f * sin((_e1239 * 0.31f)));
let _e1386 = rot_f((&param_225));
let _e1387 = b_1;
b_1 = (_e1386 * _e1387);
let _e1389 = (_e1373 < 0.5f);
phi_5494_ = _e1389;
if _e1389 {
let _e1391 = b_1[0u];
phi_5494_ = (abs(_e1391) < 0.36f);
}
let _e1395 = phi_5494_;
phi_5501_ = _e1395;
if _e1395 {
let _e1397 = b_1[1u];
phi_5501_ = (_e1397 > -0.14f);
}
let _e1400 = phi_5501_;
phi_5507_ = _e1400;
if _e1400 {
let _e1402 = b_1[1u];
phi_5507_ = (_e1402 < 0.62f);
}
let _e1405 = phi_5507_;
if _e1405 {
let _e1409 = given.uPhrase;
let _e1416 = ((0.3f + (0.3f * _e723)) + ((1.1f * _e1409) * (0.5f + (0.5f * cos((_e1239 * 0.23f))))));
let _e1419 = clamp((0.75f + (_e723 * 0.8f)), 0f, 1f);
let _e1421 = b_1[0u];
let _e1424 = b_1[1u];
let _e1427 = clamp(((_e1424 - 0.07f) * 2.7027028f), 0f, 1f);
let _e1437 = (((-0.2f * _e1419) * pow((1f - _e1427), 0.8f)) - (((0.05f * _e1416) * _e1419) * sin((3.1415927f * _e1427))));
let _e1438 = b_1[0u];
let _e1441 = b_1[1u];
let _e1443 = b_1[1u];
if (_e1419 > 0.05f) {
let _e1448 = b_1[0u];
let _e1451 = b_1[1u];
param_226 = vec2<f32>(((_e1448 - _e1437) * 14f), (_e1451 * 4f));
let _e1454 = noise_f((&param_226));
param_227 = max(max((_e1421 + 0.012f), (_e1437 - _e1438)), max((0.07f - _e1441), (_e1443 - 0.44f)));
param_228 = ((0.12f + (0.5f * smoothstep(0.35f, 0.8f, _e1454))) + (0.2f * _e1427));
param_229 = 0.6f;
param_230 = (0.95f * (1f - smoothstep(0.1f, 0.5f, _e1373)));
bsWipe_f((&param_227), (&param_228), (&param_229), (&param_230));
}
let _e1463 = b_1[0u];
let _e1465 = b_1[0u];
let _e1468 = b_1[1u];
let _e1474 = b_1[0u];
let _e1482 = b_1[1u];
let _e1485 = b_1;
param_231 = (_e1485 * vec2<f32>(30f, 6f));
let _e1487 = noise_f((&param_231));
let _e1492 = (1f - smoothstep(0.1f, 0.5f, _e1373));
param_232 = max(max((0.02f - _e1463), (((_e1465 - 0.02f) * 0.86f) + ((_e1468 - 0.36f) * 0.5f))), ((0.09f + (((0.1f * _e1416) * sin((3.1415927f * clamp((_e1474 * 5f), 0f, 1f)))) * 0.2f)) - _e1482));
param_233 = (0.4f + (0.8f * _e1487));
param_234 = 0.5f;
param_235 = ((0.75f * _e1419) * _e1492);
bsWipe_f((&param_232), (&param_233), (&param_234), (&param_235));
let _e1494 = b_1;
param_236 = _e1494;
param_237 = vec2<f32>(0.005f, 0.5f);
param_238 = vec2<f32>(0.23f, 0.04f);
param_239 = 0.0028f;
param_240 = 0.0028f;
let _e1495 = bsSeg_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240));
let _e1497 = b_1;
param_241 = _e1497;
param_242 = vec2<f32>(0.005f, 0.5f);
param_243 = vec2<f32>(-0.21f, 0.04f);
param_244 = 0.0028f;
param_245 = 0.0028f;
let _e1498 = bsSeg_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
let _e1501 = b_1;
param_246 = _e1501;
param_247 = vec2<f32>(0.16f, 0.03f);
param_248 = vec2<f32>(0.27f, 0.07f);
param_249 = 0.003f;
param_250 = 0.0015f;
let _e1502 = bsSeg_f((&param_246), (&param_247), (&param_248), (&param_249), (&param_250));
param_251 = min(min(_e1495.x, _e1498.x), _e1502.x);
param_252 = 0.2f;
param_253 = 0.3f;
param_254 = (0.9f * _e1492);
bsWipe_f((&param_251), (&param_252), (&param_253), (&param_254));
let _e1506 = b_1;
param_255 = _e1506;
param_256 = vec2<f32>(0.002f, 0f);
param_257 = vec2<f32>(0.002f, 0.52f);
param_258 = 0.006f;
param_259 = 0.003f;
let _e1507 = bsSeg_f((&param_255), (&param_256), (&param_257), (&param_258), (&param_259));
let _e1508 = (3f * _e1492);
param_260 = _e1507.x;
param_261 = _e1508;
bsLay_f((&param_260), (&param_261));
let _e1510 = b_1;
param_262 = _e1510;
param_263 = vec2<f32>(0f, 0.065f);
param_264 = vec2<f32>(-0.22f, 0.06f);
param_265 = 0.005f;
param_266 = 0.003f;
let _e1511 = bsSeg_f((&param_262), (&param_263), (&param_264), (&param_265), (&param_266));
param_267 = _e1511.x;
param_268 = _e1508;
bsLay_f((&param_267), (&param_268));
let _e1513 = b_1[0u];
let _e1515 = b_1[0u];
let _e1518 = b_1[0u];
let _e1520 = ((0.02f + ((0.42f * _e1513) * _e1515)) + (0.05f * _e1518));
let _e1521 = b_1[1u];
let _e1523 = b_1[0u];
let _e1530 = b_1[1u];
let _e1533 = b_1[0u];
param_269 = max(max((_e1521 - _e1520), ((-0.045f + (0.5f * max((abs((_e1523 - 0.01f)) - 0.14f), 0f))) - _e1530)), (abs(_e1533) - 0.215f));
param_270 = (3.4f * _e1492);
bsLay_f((&param_269), (&param_270));
let _e1538 = b_1[1u];
let _e1542 = b_1[0u];
param_271 = max((abs((_e1538 - _e1520)) - 0.0045f), (abs(_e1542) - 0.205f));
param_272 = 0.05f;
param_273 = 0.4f;
param_274 = (0.95f * _e1492);
bsWipe_f((&param_271), (&param_272), (&param_273), (&param_274));
}
if (_e819 > 0f) {
let _e1548 = (*p_8);
param_275 = _e1548;
bsWeather_f((&param_275));
}
return;
}
fn bsNeck_f(h_2: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_9: ptr<function, vec2<f32>>, d_3: ptr<function, vec2<f32>>, e_1: ptr<function, vec2<f32>>) -> f32 {
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var phi_7059_: vec2<f32>;
var phi_7055_: f32;
var phi_7054_: i32;
var phi_7056_: vec2<f32>;
var local_5: f32;
var local_6: vec2<f32>;
var local_7: f32;
let _e542 = (*a_2);
phi_7059_ = _e542;
phi_7055_ = 9f;
phi_7054_ = 1i;
loop {
let _e544 = phi_7059_;
let _e546 = phi_7055_;
let _e548 = phi_7054_;
local_5 = _e546;
if (_e548 <= 10i) {
let _e550 = f32(_e548);
let _e551 = (_e550 * 0.2f);
if (_e551 <= 1.001f) {
let _e553 = (*a_2);
let _e554 = (*b_2);
let _e555 = vec2(_e551);
let _e557 = (*b_2);
let _e558 = (*c_9);
phi_7056_ = mix(mix(_e553, _e554, _e555), mix(_e557, _e558, _e555), _e555);
} else {
let _e561 = (*c_9);
let _e562 = (*d_3);
let _e564 = vec2((_e551 - 1f));
let _e566 = (*d_3);
let _e567 = (*e_1);
phi_7056_ = mix(mix(_e561, _e562, _e564), mix(_e566, _e567, _e564), _e564);
}
let _e571 = phi_7056_;
let _e574 = mix(0.044f, 0.018f, clamp((_e550 * 0.124000005f), 0f, 1f));
let _e575 = (*h_2);
param_276 = _e575;
param_277 = _e544;
param_278 = _e571;
param_279 = _e574;
param_280 = _e574;
let _e576 = bsSeg_f((&param_276), (&param_277), (&param_278), (&param_279), (&param_280));
local_6 = _e571;
local_7 = min(_e546, _e576.x);
continue;
} else {
break;
}
continuing {
let _e584 = local_6;
phi_7059_ = _e584;
let _e587 = local_7;
phi_7055_ = _e587;
phi_7054_ = (_e548 + 1i);
}
}
let _e581 = local_5;
return _e581;
}
fn smin_f(a_3: ptr<function, f32>, b_3: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e534 = (*b_3);
let _e535 = (*a_3);
let _e538 = (*k);
let _e541 = clamp((0.5f + ((0.5f * (_e534 - _e535)) / _e538)), 0f, 1f);
let _e542 = (*b_3);
let _e543 = (*a_3);
let _e545 = (*k);
return (mix(_e542, _e543, _e541) - ((_e545 * _e541) * (1f - _e541)));
}
fn bsHeron_f(p_9: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, size: ptr<function, f32>) {
var h_3: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: vec2<f32>;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: f32;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: vec2<f32>;
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var param_320: vec2<f32>;
var param_321: vec2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: f32;
var param_329: f32;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var uv_1: vec2<f32>;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var phi_692_: bool;
var phi_700_: bool;
var phi_708_: bool;
var phi_7061_: i32;
let _e621 = (*p_9);
let _e622 = (*foot);
let _e624 = (*size);
let _e626 = ((_e621 - _e622) / vec2(_e624));
h_3 = _e626;
let _e628 = h_3[0u];
let _e629 = (_e628 < -0.62f);
phi_692_ = _e629;
if !(_e629) {
let _e631 = h_3[0u];
phi_692_ = (_e631 > 0.5f);
}
let _e634 = phi_692_;
phi_700_ = _e634;
if !(_e634) {
let _e637 = h_3[1u];
phi_700_ = (_e637 < -0.3f);
}
let _e640 = phi_700_;
phi_708_ = _e640;
if !(_e640) {
let _e643 = h_3[1u];
phi_708_ = (_e643 > 1.25f);
}
let _e646 = phi_708_;
if _e646 {
return;
}
let _e647 = bsSoft;
let _e648 = (*size);
let _e649 = bsSoft;
bsSoft = (_e649 / _e648);
let _e652 = given.uTime;
let _e654 = cos((_e652 * 0.23f));
let _e655 = clamp(_e654, 0f, 1f);
let _e658 = given.uPhrase;
let _e663 = given.uOwn[5i];
let _e666 = clamp(((((_e655 * _e655) * _e658) * 0.9f) + clamp(_e663, 0f, 1f)), 0f, 1f);
let _e668 = clamp(-(_e654), 0f, 1f);
let _e677 = (clamp(((((_e668 * _e668) * _e658) * 0.7f) + clamp(-(_e663), 0f, 1f)), 0f, 1f) * (1f - _e666));
let _e693 = ((vec2<f32>(-0.185f, 0.965f) + (vec2<f32>(0f, 0.1f) * _e666)) + (vec2<f32>(-0.27f, -0.27f) * _e677));
let _e697 = (mix(vec2<f32>(-0.225f, -0.05f), vec2<f32>(-0.13f, -0.2f), vec2(_e677)) + (vec2<f32>(0f, 0.07f) * _e666));
let _e700 = (_e697 / vec2(length(_e697)));
param_281 = _e626;
param_282 = vec2<f32>(0.045f, 0.46f);
param_283 = vec2<f32>(0.07f, 0.235f);
param_284 = 0.017f;
param_285 = 0.008f;
let _e701 = bsSeg_f((&param_281), (&param_282), (&param_283), (&param_284), (&param_285));
param_286 = _e626;
param_287 = vec2<f32>(0.07f, 0.235f);
param_288 = vec2<f32>(0.03f, 0f);
param_289 = 0.009f;
param_290 = 0.006f;
let _e703 = bsSeg_f((&param_286), (&param_287), (&param_288), (&param_289), (&param_290));
param_291 = _e626;
param_292 = vec2<f32>(0.095f, 0.44f);
param_293 = vec2<f32>(0.15f, 0.24f);
param_294 = 0.017f;
param_295 = 0.008f;
let _e706 = bsSeg_f((&param_291), (&param_292), (&param_293), (&param_294), (&param_295));
param_296 = _e626;
param_297 = vec2<f32>(0.15f, 0.24f);
param_298 = vec2<f32>(0.135f, 0.02f);
param_299 = 0.009f;
param_300 = 0.006f;
let _e709 = bsSeg_f((&param_296), (&param_297), (&param_298), (&param_299), (&param_300));
let _e714 = given.uOwn[6i];
let _e717 = (1f - smoothstep(0.1f, 0.5f, abs(_e714)));
param_301 = min(min(min(_e701.x, _e703.x), _e706.x), _e709.x);
param_302 = (2.8f * _e717);
bsLay_f((&param_301), (&param_302));
param_303 = _e626;
param_304 = vec2<f32>(-0.06f, 0.575f);
param_305 = vec2<f32>(0.17f, 0.46f);
param_306 = 0.086f;
param_307 = 0.06f;
let _e719 = bsSeg_f((&param_303), (&param_304), (&param_305), (&param_306), (&param_307));
param_308 = _e626;
param_309 = vec2<f32>(0.1f, 0.5f);
param_310 = vec2<f32>(0.36f, 0.345f);
param_311 = 0.07f;
param_312 = 0.004f;
let _e721 = bsSeg_f((&param_308), (&param_309), (&param_310), (&param_311), (&param_312));
param_313 = _e719.x;
param_314 = _e721.x;
param_315 = 0.04f;
let _e723 = smin_f((&param_313), (&param_314), (&param_315));
param_316 = _e626;
param_317 = vec2<f32>(-0.1f, 0.6f);
param_318 = ((vec2<f32>(-0.3f, 0.6f) + (vec2<f32>(0.08f, 0.1f) * _e666)) + (vec2<f32>(0f, 0.06f) * _e677));
param_319 = ((vec2<f32>(-0.175f, 0.77f) + (vec2<f32>(0f, 0.08f) * _e666)) + (vec2<f32>(-0.12f, -0.04f) * _e677));
param_320 = ((vec2<f32>(-0.06f, 0.93f) + (vec2<f32>(-0.07f, 0.1f) * _e666)) + (vec2<f32>(-0.2f, -0.1f) * _e677));
param_321 = _e693;
let _e724 = bsNeck_f((&param_316), (&param_317), (&param_318), (&param_319), (&param_320), (&param_321));
param_322 = _e723;
param_323 = _e724;
param_324 = 0.05f;
let _e725 = smin_f((&param_322), (&param_323), (&param_324));
let _e727 = (_e693 + (_e700 * 0.05f));
param_325 = _e626;
param_326 = _e693;
param_327 = _e727;
param_328 = 0.028f;
param_329 = 0.017f;
let _e728 = bsSeg_f((&param_325), (&param_326), (&param_327), (&param_328), (&param_329));
param_330 = _e626;
param_331 = _e727;
param_332 = (_e693 + _e697);
param_333 = 0.015f;
param_334 = 0.001f;
let _e732 = bsSeg_f((&param_330), (&param_331), (&param_332), (&param_333), (&param_334));
param_335 = _e626;
param_336 = (_e693 + vec2<f32>(0f, 0.018f));
param_337 = ((_e693 + vec2<f32>(0.15f, -0.075f)) + (vec2<f32>(0f, 0.4f) * (0.2f * _e677)));
param_338 = 0.01f;
param_339 = 0.001f;
let _e740 = bsSeg_f((&param_335), (&param_336), (&param_337), (&param_338), (&param_339));
param_340 = _e626;
param_341 = vec2<f32>(-0.135f, 0.585f);
param_342 = vec2<f32>(-0.15f, 0.44f);
param_343 = 0.013f;
param_344 = 0.001f;
let _e743 = bsSeg_f((&param_340), (&param_341), (&param_342), (&param_343), (&param_344));
param_345 = _e626;
param_346 = vec2<f32>(-0.105f, 0.56f);
param_347 = vec2<f32>(-0.105f, 0.4f);
param_348 = 0.013f;
param_349 = 0.001f;
let _e746 = bsSeg_f((&param_345), (&param_346), (&param_347), (&param_348), (&param_349));
let _e748 = min(min(min(min(min(_e725, _e728.x), _e732.x), _e740.x), _e743.x), _e746.x);
let _e752 = h_3[1u];
param_350 = (_e748 - 0.022f);
param_351 = 0.12f;
param_352 = 0.35f;
param_353 = ((0.8f * _e717) * smoothstep(0.25f, 0.4f, _e752));
bsWipe_f((&param_350), (&param_351), (&param_352), (&param_353));
param_354 = _e748;
param_355 = (3.1f * _e717);
bsLay_f((&param_354), (&param_355));
let _e756 = (_e626 - vec2<f32>(-0.06f, 0.575f));
uv_1 = vec2<f32>(dot(_e756, vec2<f32>(0.877f, -0.48f)), dot(_e756, vec2<f32>(0.48f, 0.877f)));
phi_7061_ = 0i;
loop {
let _e761 = phi_7061_;
if (_e761 < 4i) {
let _e763 = f32(_e761);
let _e765 = uv_1[1u];
let _e769 = uv_1[0u];
let _e774 = uv_1[0u];
let _e777 = uv_1[0u];
let _e782 = uv_1[0u];
let _e788 = uv_1[0u];
param_356 = (-0.012f - _e723);
param_357 = 0.012f;
let _e800 = bsIn_f((&param_356), (&param_357));
param_358 = max((abs(((_e765 - ((0.042f - (0.032f * _e763)) * (1.15f - (1.9f * _e769)))) - ((0.25f * (_e774 - 0.2f)) * (_e777 - 0.2f)))) - (0.0075f * clamp((2f - (4f * _e782)), 0f, 1f))), ((abs(((_e788 - 0.21f) - (0.015f * _e763))) - 0.16f) + (0.02f * _e763)));
param_359 = 0.3f;
param_360 = 0.1f;
param_361 = ((0.95f * _e717) * _e800);
bsWipe_f((&param_358), (&param_359), (&param_360), (&param_361));
continue;
} else {
break;
}
continuing {
phi_7061_ = (_e761 + 1i);
}
}
param_362 = (length(((_e626 - _e693) - (_e700 * 0.022f))) - 0.0085f);
param_363 = 0.05f;
param_364 = 0f;
param_365 = (0.95f * _e717);
bsWipe_f((&param_362), (&param_363), (&param_364), (&param_365));
bsSoft = _e647;
return;
}
fn bsStands_f(p_10: ptr<function, vec2<f32>>, fit: ptr<function, f32>) {
var q_6: vec2<f32>;
var param_366: f32;
var param_367: f32;
var h_4: vec2<f32>;
var param_368: vec2<f32>;
var t: vec2<f32>;
var param_369: vec2<f32>;
var param_370: vec2<f32>;
var param_371: vec2<f32>;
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
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var b_4: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: vec2<f32>;
var param_392: vec2<f32>;
var param_393: vec2<f32>;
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
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var w_1: vec2<f32>;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var m_1: vec2<f32>;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var phi_7083_: f32;
var phi_7082_: f32;
var phi_7079_: f32;
var phi_7078_: i32;
var local_8: f32;
var local_9: f32;
var phi_7081_: i32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
let _e593 = given.uOwn[6i];
let _e594 = (_e593 < 0f);
let _e595 = (*p_10);
let _e597 = (*fit);
let _e601 = (_e595 - vec2<f32>(mix(0f, select(0.3f, 0.34f, _e594), _e597), select(-0.2f, -0.17f, _e594)));
q_6 = _e601;
let _e603 = q_6[1u];
param_366 = -(_e603);
param_367 = 0.003f;
let _e605 = bsIn_f((&param_366), (&param_367));
let _e607 = q_6[0u];
let _e608 = q_6[1u];
let _e611 = given.uTime;
let _e618 = q_6[1u];
param_368 = vec2<f32>((_e618 * 60f), 2f);
let _e621 = noise_f((&param_368));
let _e627 = q_6[1u];
let _e632 = vec2<f32>((_e607 + (_e605 * ((0.012f * sin(((_e608 * 95f) + (0.4f * sin((_e611 * 0.3f)))))) + (0.01f * (_e621 - 0.5f))))), (abs(_e627) * (1f + (0.25f * _e605))));
h_4 = _e632;
let _e634 = smoothstep(0.45f, 1f, abs(_e593));
let _e637 = (_e634 * (1f - (0.5f * _e605)));
if _e594 {
t = _e632;
phi_7083_ = 1f;
phi_7082_ = 0.02f;
phi_7079_ = 9f;
phi_7078_ = 0i;
loop {
let _e639 = phi_7083_;
let _e641 = phi_7082_;
let _e643 = phi_7079_;
let _e645 = phi_7078_;
local_8 = _e643;
local_9 = _e643;
if (_e645 < 8i) {
let _e647 = f32(_e645);
let _e649 = select(0.15f, 0.17f, (_e645 == 0i));
let _e652 = t;
param_369 = _e652;
param_370 = vec2<f32>(0f, -0.01f);
param_371 = vec2<f32>(0f, _e649);
param_372 = _e641;
param_373 = (_e641 * 0.72f);
let _e653 = bsSeg_f((&param_369), (&param_370), (&param_371), (&param_372), (&param_373));
let _e663 = t[1u];
t[1u] = (_e663 - (_e649 * (0.78f + (0.2f * sin((_e647 * 2.1f))))));
param_374 = ((0.36f * sin(((_e647 * 2.7f) + 0.6f))) + (0.012f * sin(((_e611 * 0.23f) + _e647))));
let _e674 = rot_f((&param_374));
let _e675 = t;
t = (_e674 * _e675);
let _e678 = t[0u];
t[0u] = abs(_e678);
param_375 = (-0.46f - (0.1f * sin((_e647 * 1.9f))));
let _e684 = rot_f((&param_375));
let _e685 = t;
t = ((_e684 * _e685) * vec2<f32>(1.3157895f, 1.3157895f));
local_10 = (_e639 * 0.76f);
local_11 = (_e641 * 0.96f);
local_12 = min(_e643, (_e653.x * _e639));
continue;
} else {
break;
}
continuing {
let _e947 = local_10;
phi_7083_ = _e947;
let _e950 = local_11;
phi_7082_ = _e950;
let _e953 = local_12;
phi_7079_ = _e953;
phi_7078_ = (_e645 + 1i);
}
}
if (_e605 < 0.5f) {
let _e693 = local_8;
param_376 = (_e693 - 0.012f);
param_377 = 0.15f;
param_378 = 0.3f;
param_379 = (0.6f * _e634);
bsWipe_f((&param_376), (&param_377), (&param_378), (&param_379));
}
let _e698 = local_9;
param_380 = _e698;
param_381 = (3.1f * _e637);
bsLay_f((&param_380), (&param_381));
let _e699 = q_6[0u];
param_382 = vec2<f32>((_e699 * 14f), 3f);
let _e702 = noise_f((&param_382));
let _e705 = q_6[0u];
let _e706 = q_6[0u];
let _e711 = (((0.026f + (0.02f * _e702)) * (1f - ((_e705 * _e706) * 18f))) - 0.004f);
let _e712 = q_6[1u];
let _e714 = q_6[1u];
param_383 = max((_e712 - _e711), (-(_e714) - (0.5f * _e711)));
param_384 = (2.9f * _e634);
bsLay_f((&param_383), (&param_384));
let _e720 = q_6[1u];
let _e724 = q_6[0u];
param_385 = ((abs((_e720 + 0.03f)) - 0.004f) + max((abs(_e724) - 0.24f), 0f));
param_386 = 0.1f;
param_387 = 0.6f;
param_388 = (0.9f * _e634);
bsWipe_f((&param_385), (&param_386), (&param_387), (&param_388));
phi_7081_ = 0i;
loop {
let _e731 = phi_7081_;
if (_e731 < 5i) {
let _e733 = f32(_e731);
b_4 = (_e601 - vec2<f32>((((-0.75f + (0.1f * _e733)) + (0.03f * sin((_e733 * 4f)))) + (0.06f * sin(((_e611 * 0.031f) + _e733)))), (0.42f + (0.045f * sin((_e733 * 2.3f))))));
let _e752 = b_4[1u];
let _e754 = b_4[0u];
let _e758 = b_4[0u];
let _e760 = b_4[0u];
let _e771 = b_4[0u];
param_389 = ((abs((((_e752 + (0.35f * abs(_e754))) - ((4f * _e758) * _e760)) - (0.004f * sin(((_e611 * 1.1f) + (_e733 * 2f)))))) - 0.0026f) + (3f * max((abs(_e771) - 0.028f), 0f)));
param_390 = (2.6f * _e634);
bsLay_f((&param_389), (&param_390));
continue;
} else {
break;
}
continuing {
phi_7081_ = (_e731 + 1i);
}
}
} else {
let _e780 = h_4[1u];
let _e785 = h_4[0u];
let _e793 = h_4[1u];
let _e797 = h_4[0u];
let _e801 = h_4[0u];
let _e804 = h_4[1u];
let _e808 = max((abs(_e801) - 0.155f), (abs((_e804 - 0.24f)) - 0.085f));
let _e809 = h_4[1u];
let _e811 = h_4[1u];
let _e814 = h_4[0u];
let _e819 = max((0.315f - _e809), (((_e811 - 0.315f) * 0.8f) - (0.55f * (0.2f - abs(_e814)))));
let _e820 = h_4[1u];
let _e824 = h_4[0u];
let _e831 = h_4[1u];
let _e837 = h_4[0u];
param_391 = _e632;
param_392 = vec2<f32>(-0.2f, 0.17f);
param_393 = vec2<f32>(-0.27f, 0f);
param_394 = 0.006f;
param_395 = 0.006f;
let _e842 = bsSeg_f((&param_391), (&param_392), (&param_393), (&param_394), (&param_395));
let _e846 = h_4[0u];
let _e850 = h_4[1u];
let _e855 = min(min(min(max(min((abs((_e780 - 0.16f)) - 0.009f), max(((abs((fract(((_e785 * 10.638298f) + 0.5f)) - 0.5f)) * 0.094f) - 0.0062f), (_e793 - 0.16f))), (-0.2f - _e797)), min(_e808, _e819)), min(max(min((abs((_e820 - 0.22f)) - 0.004f), max(((abs((fract((_e824 * 21.276596f)) - 0.5f)) * 0.047f) - 0.003f), (abs((_e831 - 0.19f)) - 0.03f))), (0.155f - _e837)), _e842.x)), max((abs((_e846 - 0.07f)) - 0.015f), (abs((_e850 - 0.39f)) - 0.05f)));
if (_e605 < 0.5f) {
param_396 = (_e855 - 0.016f);
param_397 = 0.1f;
param_398 = 0.3f;
param_399 = (0.8f * _e634);
bsWipe_f((&param_396), (&param_397), (&param_398), (&param_399));
}
param_400 = _e855;
param_401 = (3.3f * _e637);
bsLay_f((&param_400), (&param_401));
let _e860 = h_4[1u];
param_402 = max(((abs((fract((_e860 * 47.61905f)) - 0.5f)) * 0.021f) - 0.0016f), (_e808 + 0.012f));
param_403 = 0.8f;
param_404 = 0.1f;
param_405 = (0.55f * _e637);
bsWipe_f((&param_402), (&param_403), (&param_404), (&param_405));
let _e870 = h_4[0u];
let _e871 = h_4[0u];
let _e874 = h_4[1u];
param_406 = max(((abs((fract(((_e870 + ((0.25f * sign(_e871)) * (0.4f - _e874))) * 38.461536f)) - 0.5f)) * 0.026f) - 0.0022f), (_e819 + 0.01f));
param_407 = 0.7f;
param_408 = 0.1f;
param_409 = (0.6f * _e637);
bsWipe_f((&param_406), (&param_407), (&param_408), (&param_409));
let _e887 = h_4[0u];
let _e891 = h_4[1u];
let _e893 = vec2<f32>((abs((_e887 + 0.06f)) - 0.028f), (_e891 - 0.25f));
w_1 = _e893;
let _e895 = w_1[0u];
let _e899 = w_1[1u];
param_410 = max((abs(_e895) - 0.022f), (abs(_e899) - 0.026f));
param_411 = 0.02f;
param_412 = 0.6f;
param_413 = (_e634 * (1f - (0.3f * _e605)));
bsWipe_f((&param_410), (&param_411), (&param_412), (&param_413));
let _e907 = dot(_e893, _e893);
let _e912 = bsD;
let _e915 = bsD;
bsD = (_e915 - (((0.6f * _e634) * exp((_e907 * -250f))) * min(_e912, 1f)));
m_1 = (_e601 - vec2<f32>(0.07f, 0.45f));
let _e919 = m_1[0u];
let _e921 = m_1[1u];
let _e924 = m_1[1u];
let _e930 = m_1[1u];
let _e937 = m_1[1u];
let _e941 = m_1[1u];
param_414 = max(((abs(((_e919 + (0.28f * _e921)) + ((0.03f * sin(((_e924 * 13f) - (_e611 * 0.21f)))) * clamp((_e930 * 8f), 0f, 1f)))) - 0.008f) - (0.07f * max(_e937, 0f))), -(_e941));
param_415 = 0.15f;
param_416 = 0.4f;
param_417 = (0.8f * _e634);
bsWipe_f((&param_414), (&param_415), (&param_416), (&param_417));
}
return;
}
fn bsReeds_f(p_11: ptr<function, vec2<f32>>, root: ptr<function, vec2<f32>>, wide_1: ptr<function, f32>, tall: ptr<function, f32>, depth: ptr<function, f32>) {
var param_418: f32;
var param_419: f32;
var param_420: f32;
var phi_1236_: bool;
var phi_1251_: bool;
var phi_7064_: f32;
var phi_7063_: i32;
var phi_7066_: f32;
var phi_7069_: f32;
var local_13: f32;
let _e540 = (*p_11)[1u];
let _e542 = (*root)[1u];
let _e543 = (_e540 - _e542);
let _e544 = (_e543 < -0.02f);
phi_1236_ = _e544;
if !(_e544) {
let _e546 = (*tall);
phi_1236_ = (_e543 > ((1.1f * _e546) + 0.06f));
}
let _e551 = phi_1236_;
phi_1251_ = _e551;
if !(_e551) {
let _e554 = (*p_11)[0u];
let _e556 = (*root)[0u];
let _e559 = (*wide_1);
let _e560 = (*tall);
phi_1251_ = (abs((_e554 - _e556)) > (_e559 + (0.35f * _e560)));
}
let _e565 = phi_1251_;
if _e565 {
return;
}
phi_7064_ = 9f;
phi_7063_ = 0i;
loop {
let _e567 = phi_7064_;
let _e569 = phi_7063_;
local_13 = _e567;
if (_e569 < 16i) {
let _e571 = f32(_e569);
let _e574 = (*root)[0u];
param_418 = ((_e571 + 3.7f) + (_e574 * 13f));
let _e577 = hash11_f((&param_418));
let _e579 = fract((_e577 * 47.3f));
let _e582 = given.uOwn[2i];
let _e587 = fract((_e571 * 0.618f));
let _e589 = smoothstep(0f, 0.2f, ((1.2f + (1.2f * min(_e582, 0f))) - _e587));
if (_e589 <= 0f) {
phi_7069_ = _e567;
continue;
}
let _e591 = (*tall);
let _e594 = bsGain;
let _e598 = given.uBands[_e569];
let _e602 = ((_e591 * ((0.4f + (0.42f * _e579)) + ((0.3f * _e594) * _e598))) * _e589);
let _e603 = (_e543 / _e602);
if (_e603 > 1.05f) {
phi_7069_ = _e567;
continue;
}
let _e609 = given.uTime;
let _e616 = (*root)[0u];
let _e617 = (*wide_1);
let _e625 = (*wide_1);
let _e632 = (((_e616 + ((_e617 * ((_e579 * 2f) - 1f)) * 0.7f)) + (((_e587 - 0.5f) * 0.4f) * _e625)) + ((((((_e577 - 0.5f) * 0.5f) + 0.16f) + (0.02f * sin(((_e609 * 0.31f) + (_e571 * 1.7f))))) * _e543) * (0.35f + (0.65f * _e603))));
let _e639 = (*p_11)[0u];
let _e647 = (((abs((_e639 - _e632)) * 0.93f) - ((0.0045f * _e589) * (1f - (0.8f * clamp(_e603, 0f, 1f))))) + (max((_e603 - 1f), 0f) * _e602));
phi_7066_ = _e647;
if (_e577 > 0.62f) {
let _e654 = (*p_11)[0u];
phi_7066_ = min(_e647, (((max((abs((_e603 - 0.86f)) - 0.09f), 0f) * _e602) + abs((_e654 - _e632))) - 0.008f));
}
let _e661 = phi_7066_;
phi_7069_ = min(_e567, _e661);
continue;
} else {
break;
}
continuing {
let _e664 = phi_7069_;
phi_7064_ = _e664;
phi_7063_ = (_e569 + 1i);
}
}
let _e667 = local_13;
param_419 = _e667;
let _e668 = (*depth);
param_420 = _e668;
bsLay_f((&param_419), (&param_420));
return;
}
fn bsMarsh_f(p_12: ptr<function, vec2<f32>>) {
var q_7: vec2<f32>;
var param_421: f32;
var param_422: vec2<f32>;
var param_423: vec2<f32>;
var param_424: vec2<f32>;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: vec2<f32>;
var param_432: vec2<f32>;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var c_10: vec2<f32>;
var param_436: vec2<f32>;
var param_437: vec2<f32>;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: vec2<f32>;
var param_443: vec2<f32>;
var param_444: f32;
var param_445: f32;
var c_11: vec2<f32>;
var m_2: vec4<f32>;
var param_446: vec2<f32>;
var param_447: f32;
var param_448: vec2<f32>;
var param_449: vec2<f32>;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: vec2<f32>;
var param_456: vec2<f32>;
var param_457: vec2<f32>;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: vec2<f32>;
var param_462: vec2<f32>;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: vec2<f32>;
var param_467: vec2<f32>;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: vec2<f32>;
var param_472: vec2<f32>;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: vec2<f32>;
var param_477: vec2<f32>;
var param_478: vec2<f32>;
var param_479: vec2<f32>;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: vec2<f32>;
var param_485: f32;
var param_486: vec2<f32>;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var foot_1: vec2<f32>;
var param_495: vec2<f32>;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: f32;
var mir: vec2<f32>;
var param_505: f32;
var param_506: f32;
var param_507: vec2<f32>;
var param_508: vec2<f32>;
var param_509: f32;
var param_510: vec2<f32>;
var phi_7093_: f32;
var phi_7094_: i32;
var phi_7101_: f32;
var phi_7100_: i32;
var local_14: f32;
var phi_7095_: i32;
var phi_7096_: i32;
var phi_4082_: bool;
var phi_4088_: bool;
var local_15: f32;
let _e628 = bsHalf;
let _e630 = clamp((_e628 * 1.1764705f), 0f, 1f);
let _e633 = given.uOwn[3i];
let _e634 = (_e633 > 0f);
if _e634 {
phi_7093_ = (1f - (0.36f * _e633));
} else {
phi_7093_ = (1f - (0.55f * _e633));
}
let _e640 = phi_7093_;
let _e643 = vec2<f32>((0.36f * _e630), select(-0.12f, 0.12f, _e634));
let _e644 = (*p_12);
let _e647 = (((_e644 - _e643) * _e640) + _e643);
q_7 = _e647;
let _e649 = (*p_12)[0u];
let _e650 = bsHalf;
let _e655 = given.uOwn[2i];
let _e658 = given.uOwn[5i];
let _e659 = (0.16f * _e658);
let _e660 = (0.06f + _e659);
let _e663 = given.uOwn[0i];
param_421 = -0.16f;
let _e664 = rot_f((&param_421));
let _e665 = (_e664 * _e647);
param_422 = (_e665 * vec2<f32>(2.2f, 17f));
let _e667 = noise_f((&param_422));
param_423 = ((_e665 * vec2<f32>(5f, 48f)) + vec2<f32>(9f, 9f));
let _e671 = noise_f((&param_423));
let _e673 = ((_e667 * 0.6f) + (_e671 * 0.4f));
let _e675 = q_7[1u];
let _e679 = clamp((((_e675 - _e660) - 0.02f) * 2.2222223f), 0f, 1f);
param_424 = (_e647 * 3f);
let _e689 = noise_f((&param_424));
bsD = (((0.1f + (0.55f * _e679)) + ((0.9f * smoothstep(0.42f, 0.75f, _e673)) * (0.35f + (0.65f * _e679)))) + (0.25f * _e689));
let _e692 = q_7[1u];
let _e696 = q_7[0u];
let _e699 = q_7[0u];
let _e702 = q_7[0u];
let _e705 = ((((_e692 - _e660) - 0.21f) - (0.1f * _e696)) + ((0.1f * (_e699 + 0.1f)) * (_e702 + 0.1f)));
let _e707 = given.uPad;
let _e711 = given.uSpace;
let _e712 = (0.03f * _e711);
param_425 = (_e647 * vec2<f32>(3f, 8f));
let _e719 = noise_f((&param_425));
let _e724 = q_7[0u];
param_426 = vec2<f32>((_e724 * 3f), (_e705 * 50f));
let _e728 = noise_f((&param_426));
param_427 = (abs((_e705 + (0.02f * (_e673 - 0.5f)))) - (((0.05f + (0.07f * _e707)) + _e712) * (0.6f + (0.4f * _e719))));
param_428 = (0.08f + (0.5f * smoothstep(0.5f, 0.8f, _e728)));
param_429 = 0.5f;
param_430 = (0.75f + (0.25f * _e707));
bsWipe_f((&param_427), (&param_428), (&param_429), (&param_430));
let _e736 = given.uOwn[7i];
let _e739 = bsD;
bsD = (_e739 + (1.3f * smoothstep(0f, 0.5f, _e736)));
let _e741 = (_e736 < 0f);
if _e741 {
param_431 = _e647;
param_432 = vec2<f32>((-0.2f * _e630), (_e659 + 0.32f));
param_433 = 0.085f;
param_434 = _e660;
bsMoon_f((&param_431), (&param_432), (&param_433), (&param_434));
}
phi_7094_ = 0i;
loop {
let _e746 = phi_7094_;
if (_e746 < 2i) {
let _e748 = f32(_e746);
let _e750 = (0.052f - (0.014f * _e748));
let _e751 = q_7[0u];
let _e754 = ((_e751 / _e750) + (7.3f * _e748));
let _e757 = ((_e659 + 0.067f) + (0.018f * _e748));
phi_7101_ = 9f;
phi_7100_ = -1i;
loop {
let _e759 = phi_7101_;
let _e761 = phi_7100_;
local_14 = _e759;
if (_e761 <= 1i) {
let _e765 = (floor(_e754) + f32(_e761));
param_435 = (_e765 + (40f * _e748));
let _e768 = hash11_f((&param_435));
let _e775 = q_7[1u];
param_436 = vec2<f32>((_e765 * 0.23f), (3f + _e748));
let _e781 = noise_f((&param_436));
c_10 = vec2<f32>(((((_e765 + 0.5f) + (0.5f * (_e768 - 0.5f))) - _e754) * _e750), (((_e775 - _e757) - ((0.02f * _e768) * (1f + (_e781 * 2f)))) / (1f + (1.1f * max(_e655, 0f)))));
let _e792 = c_10[0u];
let _e794 = c_10[1u];
local_15 = min(_e759, (length(vec2<f32>(_e792, max((_e794 * 0.75f), 0f))) - (_e750 * (0.42f + (0.26f * _e768)))));
continue;
} else {
break;
}
continuing {
let _e1201 = local_15;
phi_7101_ = _e1201;
phi_7100_ = (_e761 + 1i);
}
}
let _e805 = q_7[0u];
param_437 = vec2<f32>(((_e805 * 2.6f) + (5f * _e748)), 8f);
let _e810 = noise_f((&param_437));
let _e813 = q_7[1u];
let _e816 = local_14;
param_438 = max(_e816, ((_e757 - 0.012f) - _e813));
param_439 = (((smoothstep(0.3f, 0.55f, _e810) * (1f - (0.45f * _e748))) * 1.45f) * clamp((1f + _e655), 0f, 1f));
bsLay_f((&param_438), (&param_439));
continue;
} else {
break;
}
continuing {
phi_7094_ = (_e746 + 1i);
}
}
let _e826 = q_7[1u];
param_440 = (_e826 - _e660);
param_441 = 0.004f;
let _e828 = bsIn_f((&param_440), (&param_441));
let _e829 = (1f - _e828);
param_442 = ((_e647 * vec2<f32>(1.6f, 46f)) + vec2<f32>(3f, 3f));
let _e832 = noise_f((&param_442));
param_443 = (_e647 * vec2<f32>(5f, 110f));
let _e835 = noise_f((&param_443));
let _e837 = ((_e832 * 0.55f) + (_e835 * 0.45f));
let _e838 = -((_e649 / max(_e650, 0.3f)));
let _e843 = q_7[1u];
let _e851 = bsD;
let _e852 = q_7[1u];
param_444 = (((_e852 - _e660) + 0.012f) * 83.333336f);
let _e856 = bsBell_f((&param_444));
bsD = mix(_e851, (((mix(0.28f, 0.75f, smoothstep(-0.5f, 0.6f, _e838)) + ((1.5f * smoothstep(0.52f, 0.8f, _e837)) * smoothstep(-0.12f, 0.5f, -(_e843)))) + (0.8f * smoothstep(0.6f, 0.75f, _e837))) + (1.1f * _e856)), _e829);
if (_e829 > 0f) {
phi_7095_ = 0i;
loop {
let _e862 = phi_7095_;
if (_e862 < 8i) {
let _e864 = f32(_e862);
param_445 = (_e864 + 2.3f);
let _e866 = hash11_f((&param_445));
let _e867 = (_e864 + 0.5f);
let _e868 = (_e867 * 0.125f);
let _e877 = given.uTime;
let _e887 = vec2<f32>(((mix(-0.5f, 0.62f, fract(((_e864 * 0.618f) + 0.1f))) * (0.4f + (0.6f * _e630))) + (0.02f * sin(((_e877 * 0.05f) + _e864)))), ((_e659 + 0.03f) - (0.46f * pow(_e868, 1.25f))));
c_11 = _e887;
let _e888 = (*p_12)[0u];
param_446 = vec2<f32>((0.5f + (_e888 * 0.5555556f)), _e868);
let _e892 = piece_f((&param_446));
m_2 = _e892;
let _e894 = m_2[3u];
let _e897 = bsGain;
let _e900 = bsGel;
let _e901 = m_2[3u];
let _e904 = q_7[1u];
let _e906 = c_11[1u];
param_447 = ((_e904 - _e906) * 22f);
let _e909 = bsBell_f((&param_447));
let _e911 = bsGel;
bsGel = (_e911 + ((_e892.xyz - (_e900 * _e901)) * _e909));
param_448 = _e647;
param_449 = _e887;
param_450 = (0.3f + (0.35f * _e866));
param_451 = ((0.011f + (_e867 * 0.0035f)) * (0.75f + (0.8f * (clamp((_e894 * 1.4f), 0f, 1f) * _e897))));
param_452 = (0.02f * (_e866 - 0.4f));
param_453 = 0.03f;
param_454 = 0.9f;
bsSwipe_f((&param_448), (&param_449), (&param_450), (&param_451), (&param_452), (&param_453), (&param_454));
continue;
} else {
break;
}
continuing {
phi_7095_ = (_e862 + 1i);
}
}
}
if _e741 {
let _e926 = bsD;
let _e930 = q_7[0u];
let _e942 = bsD;
bsD = (_e942 - ((((smoothstep(0f, 0.5f, -(_e736)) * _e829) * clamp((_e926 - 0.05f), 0f, 1f)) * smoothstep(-0.1f, 0f, -(abs(((_e930 + (0.2f * _e630)) + (0.05f * (_e837 - 0.5f))))))) * smoothstep(0.25f, 0.5f, _e837)));
}
let _e944 = bsD;
let _e948 = bsD;
param_455 = (_e647 * vec2<f32>(3f, 9f));
let _e950 = noise_f((&param_455));
let _e959 = bsD;
bsD = max(((_e944 + ((1.1f * max(-(_e663), 0f)) * smoothstep(0.02f, 0.7f, ((_e948 + (0.25f * _e950)) + 0.15f)))) - ((0.75f * max(_e663, 0f)) * smoothstep(-1.6f, -0.4f, -(_e959)))), 0.02f);
let _e965 = q_7[1u];
let _e967 = q_7[0u];
param_456 = vec2<f32>((_e967 * 3f), 1f);
let _e970 = noise_f((&param_456));
let _e973 = q_7[0u];
let _e978 = q_7[0u];
let _e981 = ((((_e965 + 0.43f) - (0.05f * _e970)) - (0.14f * smoothstep(0f, 0.75f, -(_e973)))) + (0.05f * smoothstep(-0.1f, 0.3f, _e978)));
param_457 = (_e647 * vec2<f32>(8f, 30f));
let _e983 = noise_f((&param_457));
param_458 = _e981;
param_459 = ((2.4f + (0.8f * _e983)) * (1f - (0.8f * smoothstep(0.5f, 1f, _e736))));
bsLay_f((&param_458), (&param_459));
param_460 = ((_e981 - 0.004f) * 83.333336f);
let _e992 = bsBell_f((&param_460));
let _e994 = bsD;
bsD = (_e994 + (0.5f * _e992));
let _e998 = max(_e655, 0f);
param_461 = _e647;
param_462 = vec2<f32>(mix(-0.12f, -0.36f, _e630), -0.4f);
param_463 = (0.24f + (0.1f * _e998));
param_464 = (0.62f + (0.2f * _e998));
param_465 = 2.7f;
bsReeds_f((&param_461), (&param_462), (&param_463), (&param_464), (&param_465));
if (_e655 > 0f) {
param_466 = _e647;
param_467 = vec2<f32>(mix(0.2f, 0.08f, _e630), -0.5f);
param_468 = 0.3f;
param_469 = (0.75f * _e655);
param_470 = 2.6f;
bsReeds_f((&param_466), (&param_467), (&param_468), (&param_469), (&param_470));
}
param_471 = _e647;
param_472 = vec2<f32>(0.83f, -0.46f);
param_473 = 0.13f;
param_474 = 0.36f;
param_475 = 2.5f;
bsReeds_f((&param_471), (&param_472), (&param_473), (&param_474), (&param_475));
let _e1008 = given.uDrone;
let _e1016 = ((((0.015f + (0.06f * _e1008)) - _e712) - (0.05f * _e663)) - (0.2f * abs(_e736)));
let _e1017 = (*p_12)[0u];
param_476 = vec2<f32>((_e1017 * 5f), 2f);
let _e1020 = noise_f((&param_476));
let _e1022 = (*p_12)[0u];
let _e1025 = (*p_12)[1u];
param_477 = vec2<f32>(((_e1022 * 17f) + (_e1025 * 9f)), 5f);
let _e1029 = noise_f((&param_477));
let _e1032 = (*p_12)[1u];
param_478 = vec2<f32>((_e1032 * 6f), 7f);
let _e1035 = noise_f((&param_478));
let _e1037 = (*p_12)[1u];
param_479 = vec2<f32>((_e1037 * 19f), 11f);
let _e1040 = noise_f((&param_479));
let _e1043 = (*p_12)[1u];
let _e1050 = (*p_12)[0u];
let _e1051 = bsHalf;
param_480 = ((((0.5f - _e1043) - _e1016) - ((_e1020 * 0.1f) + (_e1029 * 0.03f))) - (0.07f * clamp(_e838, 0f, 1f)));
param_481 = ((_e1050 + _e1051) - (((_e1016 + ((_e1035 * 0.11f) + (_e1040 * 0.03f))) + 0.02f) * (0.4f + (0.6f * _e630))));
param_482 = 0.12f;
let _e1059 = smin_f((&param_480), (&param_481), (&param_482));
param_483 = -0.45f;
let _e1060 = rot_f((&param_483));
let _e1061 = (*p_12);
param_484 = ((_e1060 * _e1061) * vec2<f32>(3f, 42f));
let _e1064 = noise_f((&param_484));
param_485 = -0.45f;
let _e1066 = rot_f((&param_485));
let _e1067 = (*p_12);
param_486 = ((_e1066 * _e1067) * vec2<f32>(7f, 90f));
let _e1070 = noise_f((&param_486));
let _e1072 = ((_e1064 * 0.6f) + (_e1070 * 0.4f));
param_487 = (0.1f - _e1059);
param_488 = 0.1f;
let _e1074 = bsIn_f((&param_487), (&param_488));
let _e1078 = bsD;
bsD = (_e1078 + ((1.5f * _e1074) * smoothstep(0.35f, 0.7f, _e1072)));
param_489 = (_e1059 + (0.09f * smoothstep(0.5f, 0.75f, _e1072)));
param_490 = (2.5f + (0.9f * _e1072));
bsLay_f((&param_489), (&param_490));
phi_7096_ = 0i;
loop {
let _e1086 = phi_7096_;
let _e1087 = (_e1086 < 7i);
phi_4082_ = _e1087;
if _e1087 {
let _e1088 = q_7[1u];
phi_4082_ = (_e1088 < -0.12f);
}
let _e1091 = phi_4082_;
phi_4088_ = _e1091;
if _e1091 {
let _e1092 = q_7[0u];
phi_4088_ = (_e1092 < -0.2f);
}
let _e1095 = phi_4088_;
if _e1095 {
let _e1096 = f32(_e1086);
let _e1100 = (0.17f + (0.2f * fract((_e1096 * 0.618f))));
let _e1101 = q_7[1u];
let _e1103 = ((_e1101 + 0.52f) / _e1100);
if (_e1103 > 1.1f) {
continue;
}
let _e1105 = bsHalf;
let _e1116 = given.uTime;
let _e1127 = q_7[0u];
let _e1139 = bsD;
param_491 = ((abs((_e1127 - ((((_e1105 * -0.9438202f) + (0.056f * _e1096)) + (0.03f * sin((_e1096 * 5f)))) + (((0.02f + (0.05f * sin(((_e1096 * 3.1f) + (0.2f * sin((_e1116 * 0.2f))))))) * _e1103) * _e1103)))) - (0.0062f * (1f - (0.75f * clamp(_e1103, 0f, 1f))))) + (max((_e1103 - 1f), 0f) * _e1100));
param_492 = 0.3f;
param_493 = 0.2f;
param_494 = ((0.9f * smoothstep(1f, 2.2f, _e1139)) * clamp((1f + _e655), 0f, 1f));
bsWipe_f((&param_491), (&param_492), (&param_493), (&param_494));
continue;
} else {
break;
}
continuing {
phi_7096_ = (_e1086 + 1i);
}
}
let _e1147 = vec2<f32>(mix(-0.1f, 0.43f, _e630), -0.37f);
foot_1 = _e1147;
let _e1150 = given.uOwn[6i];
let _e1151 = abs(_e1150);
if (_e1151 > 0.45f) {
param_495 = _e647;
param_496 = _e630;
bsStands_f((&param_495), (&param_496));
}
if (_e1151 < 0.5f) {
let _e1155 = ((_e647 - _e1147) - vec2<f32>(0.05f, 0f));
let _e1163 = (1f - smoothstep(0.1f, 0.5f, _e1151));
param_497 = ((abs((length((_e1155 * vec2<f32>(6.6666665f, 35.714283f))) - 1f)) * 0.028f) - 0.005f);
param_498 = 0.1f;
param_499 = 0.8f;
param_500 = (0.85f * _e1163);
bsWipe_f((&param_497), (&param_498), (&param_499), (&param_500));
param_501 = ((length((_e1155 * vec2<f32>(10f, 71.428566f))) * 0.014f) - 0.012f);
param_502 = 0.15f;
param_503 = 0.6f;
param_504 = (0.8f * _e1163);
bsWipe_f((&param_501), (&param_502), (&param_503), (&param_504));
let _e1170 = q_7[0u];
let _e1172 = foot_1[0u];
let _e1174 = q_7[1u];
let _e1180 = foot_1[1u];
let _e1181 = q_7[1u];
mir = vec2<f32>(((_e1170 - _e1172) + (0.012f * sin((_e1174 * 90f)))), (_e1180 - _e1181));
let _e1185 = mir[0u];
let _e1190 = mir[1u];
param_505 = max((abs((_e1185 - 0.03f)) - 0.006f), -(_e1190));
param_506 = (1.5f * _e1163);
bsLay_f((&param_505), (&param_506));
param_507 = _e647;
param_508 = _e1147;
param_509 = mix(0.5f, 0.62f, _e630);
bsHeron_f((&param_507), (&param_508), (&param_509));
}
if (_e736 > 0f) {
let _e1196 = (*p_12);
param_510 = _e1196;
bsWeather_f((&param_510));
}
return;
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_511: f32;
var param_512: vec2<f32>;
var param_513: vec2<f32>;
var q_8: vec2<f32>;
var param_514: vec2<f32>;
var param_515: vec2<f32>;
var param_516: vec2<f32>;
var param_517: vec2<f32>;
var param_518: f32;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: vec2<f32>;
var param_524: vec2<f32>;
var param_525: f32;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: f32;
var param_530: vec2<f32>;
var param_531: vec2<f32>;
var param_532: f32;
var param_533: vec2<f32>;
var param_534: f32;
var param_535: vec2<f32>;
var param_536: vec2<f32>;
var param_537: vec2<f32>;
var param_538: vec2<f32>;
var phi_7114_: vec2<f32>;
var phi_7115_: vec2<f32>;
let _e563 = given.uRes[0u];
let _e567 = given.uRes[1u];
bsHalf = ((0.5f * _e563) / _e567);
bsPx = (1f / _e567);
let _e571 = given.uEnergy;
bsGain = (0.5f + _e571);
let _e574 = given.uCue;
let _e577 = ((4f * _e574) * (1f - _e574));
let _e581 = given.uTone;
let _e582 = (0.5f - _e581);
bsSoft = ((0.0026f + (0.01f * _e577)) + (0.0006f * _e582));
bsGel = vec3<f32>(0f, 0f, 0f);
let _e585 = bsPx;
let _e590 = given.uOwn[4i];
param_511 = 0.4f;
let _e598 = rot_f((&param_511));
let _e599 = (*p_13);
let _e602 = ((_e598 * _e599) / vec2((max(0.0036f, (1.9f * _e585)) * ((1f + (0.7f * max(_e590, 0f))) + (0.3f * min(_e590, 0f))))));
let _e603 = (*p_13);
let _e606 = given.uTime;
param_512 = ((_e603 * 13f) + vec2((0.4f * sin((_e606 * 0.11f)))));
let _e612 = noise_f((&param_512));
let _e613 = (*p_13);
param_513 = ((_e613 * 13f) + vec2<f32>(31f, 31f));
let _e616 = noise_f((&param_513));
let _e619 = (*p_13);
let _e623 = (*p_13);
param_514 = (_e623 * 40f);
let _e625 = noise_f((&param_514));
let _e626 = (*p_13);
param_515 = ((_e626 * 40f) + vec2<f32>(17f, 17f));
let _e629 = noise_f((&param_515));
let _e633 = ((_e619 + ((vec2<f32>(_e612, _e616) - vec2<f32>(0.5f, 0.5f)) * 0.006f)) + ((vec2<f32>(_e625, _e629) - vec2<f32>(0.5f, 0.5f)) * (_e577 * 0.012f)));
q_8 = _e633;
bsD = 0f;
let _e635 = given.uVar;
let _e636 = (_e635 < 0.5f);
if _e636 {
param_516 = _e633;
bsMarsh_f((&param_516));
} else {
param_517 = _e633;
bsTown_f((&param_517));
}
let _e638 = given.uLoop;
let _e640 = bsHalf;
let _e642 = (mix(-1.15f, 1.15f, _e638) * (_e640 + 0.1f));
let _e645 = q_8[0u];
let _e650 = q_8[0u];
let _e659 = ((clamp((1f - ((_e642 - _e650) * 2f)), 0f, 1f) * smoothstep(0f, 0.1f, _e638)) * smoothstep(-1f, -0.9f, -(_e638)));
let _e661 = q_8[1u];
let _e664 = q_8[0u];
let _e672 = q_8[0u];
param_518 = max((abs((_e661 - (select(-0.4f, 0.13f, _e636) + (0.02f * sin((_e645 * 3f)))))) - (0.02f * sqrt(((_e659 * smoothstep(0f, 0.03f, (_e642 - _e664))) + 0.0001f)))), (_e672 - _e642));
param_519 = 0.1f;
param_520 = 0.3f;
param_521 = (0.85f * _e659);
bsWipe_f((&param_518), (&param_519), (&param_520), (&param_521));
if _e636 {
let _e678 = given.uOwn[7i];
phi_7114_ = vec2<f32>((-0.22f - (0.3f * smoothstep(0f, 0.5f, -(_e678)))), 0.29f);
} else {
phi_7114_ = vec2<f32>(-0.04f, -0.365f);
}
let _e685 = phi_7114_;
let _e686 = bsHalf;
let _e701 = given.uOwn[0i];
let _e702 = max(_e701, 0f);
let _e707 = given.uOwn[7i];
let _e712 = given.uHits;
let _e715 = (((0.1f + (0.05f * _e702)) + (0.06f * smoothstep(0f, 0.5f, _e707))) * sqrt((_e712 + 0.00001f)));
param_522 = 0.1f;
let _e716 = rot_f((&param_522));
let _e721 = ((_e716 * (_e633 - ((_e685 * vec2<f32>(clamp((_e686 * 1.1764705f), 0f, 1f), 1f)) + vec2<f32>((0.05f * sin((_e606 * 0.13f))), (0.025f * cos((_e606 * 0.17f))))))) * select(vec2<f32>(0.4f, 1.8f), vec2<f32>(0.6f, 1.8f), vec2(_e636)));
let _e722 = length(_e721);
param_523 = (_e721 * 24f);
let _e724 = noise_f((&param_523));
param_524 = (_e721 * vec2<f32>(9f, 50f));
let _e730 = noise_f((&param_524));
param_525 = (_e722 - (_e715 * (0.65f + (0.6f * _e724))));
param_526 = (0.03f + (0.4f * smoothstep(0.6f, 0.9f, _e730)));
param_527 = 0.5f;
param_528 = smoothstep(0f, 0.25f, _e712);
bsWipe_f((&param_525), (&param_526), (&param_527), (&param_528));
if (_e701 > 0f) {
param_529 = ((_e722 - _e715) * 33.333336f);
let _e740 = bsBell_f((&param_529));
param_530 = (_e721 * 40f);
let _e743 = noise_f((&param_530));
let _e745 = bsD;
bsD = (_e745 + ((((1.5f * _e701) * _e712) * _e740) * _e743));
}
let _e748 = dot(_e721, _e721);
let _e754 = bsD;
bsD = (_e754 * (1f - ((0.45f * _e712) * exp((_e748 * -70f)))));
let _e756 = bsGel;
let _e759 = given.uKind[4i];
bsGel = mix(_e756, _e759, vec3((((0.35f + (0.45f * _e702)) * _e712) * exp((_e748 * -60f)))));
param_531 = _e602;
let _e768 = noise_f((&param_531));
param_532 = 0.7f;
let _e769 = rot_f((&param_532));
param_533 = (((_e769 * _e602) * 1.37f) + vec2<f32>(40f, 40f));
let _e773 = noise_f((&param_533));
param_534 = 1.9f;
let _e774 = rot_f((&param_534));
param_535 = (((_e774 * _e602) * 0.61f) + vec2<f32>(9f, 9f));
let _e778 = noise_f((&param_535));
let _e779 = bsD;
let _e785 = bsPx;
let _e791 = ((0.1f + (0.1f * _e582)) + (0.1f * clamp((1f - (0.0018f / _e785)), 0f, 1f)));
let _e792 = mix(0.1f, 0.94f, (1f - exp((-1.25f * _e779))));
let _e794 = -(_e791);
let _e796 = smoothstep(_e794, _e791, ((_e792 - 0.06f) - _e768));
let _e804 = given.uTexture;
let _e805 = (0.1f * _e804);
param_536 = ((_e602 * 0.83f) + (vec2<f32>(sin((_e606 * 0.05f)), cos((_e606 * 0.041f))) * 3f));
let _e817 = noise_f((&param_536));
let _e820 = bsD;
let _e829 = bsD;
param_537 = ((_e602 * 0.5f) + vec2<f32>(77f, 77f));
let _e838 = noise_f((&param_537));
param_538 = floor((_e602 * 0.12f));
let _e842 = hash21_f((&param_538));
let _e846 = given.uKeys;
let _e851 = (*p_13);
if _e636 {
let _e852 = bsHalf;
phi_7115_ = vec2<f32>((0.5f * _e852), -0.22f);
} else {
let _e855 = bsHalf;
phi_7115_ = vec2<f32>((0.25f * _e855), -0.05f);
}
let _e859 = phi_7115_;
let _e860 = (_e851 - _e859);
let _e872 = given.uLevel;
let _e876 = given.uMic;
let _e880 = dot(_e860, _e860);
let _e886 = ((0.58f + (0.5f * exp(-(dot(_e860, (_e860 * vec2<f32>(1.3f, 2.3f))))))) * ((((0.97f + (0.03f * sin((_e606 * 0.19f)))) + (0.06f * _e872)) + (0.05f * _e876)) + ((0.1f * _e574) * exp((_e880 * -4f)))));
let _e893 = given.uOwn[1i];
let _e900 = ((vec3<f32>(1f, 0.94f, 0.8f) * vec3<f32>(pow(_e886, 0.75f), _e886, pow(_e886, 1.25f))) * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(1.1f, 0.72f, 0.52f), vec3<f32>(0.72f, 0.9f, 1.22f), vec3((_e893 < 0f))), vec3(abs(_e893))));
let _e902 = bsGel[0u];
let _e904 = bsGel[1u];
let _e907 = bsGel[2u];
let _e908 = max(max(_e902, _e904), _e907);
let _e909 = bsGel;
let _e935 = bsD;
return clamp(((mix(_e900, (_e900 * (vec3<f32>(0.45f, 0.45f, 0.45f) + ((_e909 * 0.75f) / vec3(max(_e908, 0.05f))))), vec3((0.75f * clamp(_e908, 0f, 1f)))) * exp(((mix(vec3<f32>(0.62f, 0.98f, 1.5f), select(vec3<f32>(0.42f, 1.2f, 1.7f), vec3<f32>(1.05f, 1.07f, 1.1f), vec3((_e590 < 0f))), vec3(abs(_e590))) * -((((((((0.16f * _e820) + (0.75f * _e796)) + (0.8f * smoothstep(_e794, _e791, ((_e792 - 0.08f) - _e773)))) + (0.7f * smoothstep(_e794, _e791, ((_e792 - 0.16f) - _e778)))) + (smoothstep((0.91f - _e805), (0.94f - _e805), _e817) * 0.9f)) + ((0.9f * smoothstep(1.2f, 3.4f, _e829)) * (0.6f + (0.4f * _e773)))) * (1f - ((0.9f * _e846) * (smoothstep(0.86f, 0.9f, _e838) * step(0.6f, _e842))))))) * 1.05f))) + (((vec3<f32>(0.05f, 0.038f, 0.03f) * _e796) * (0.4f + (0.9f * _e773))) * smoothstep(0.6f, 2.5f, _e935))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_539: f32;
var phi_7117_: f32;
let _e535 = given.uStand[0u];
param_539 = _e535;
let _e536 = rot_f((&param_539));
let _e537 = (*p_14);
(*p_14) = (_e536 * _e537);
let _e541 = given.uBend[0u];
if (_e541 > 1.5f) {
let _e543 = (6.2831855f / _e541);
let _e544 = (*p_14);
let _e545 = length(_e544);
if (_e545 > 0.00001f) {
let _e548 = (*p_14)[1u];
let _e550 = (*p_14)[0u];
phi_7117_ = atan2(_e548, _e550);
} else {
phi_7117_ = 0f;
}
let _e553 = phi_7117_;
let _e560 = abs(((_e553 - (floor((_e553 / _e543)) * _e543)) - (3.1415927f / _e541)));
(*p_14) = (vec2<f32>(cos(_e560), sin(_e560)) * _e545);
}
let _e567 = given.uBend[1u];
let _e569 = (*p_14);
let _e570 = (*p_14);
let _e575 = (*p_14);
(*p_14) = (_e575 * max(0.2f, (1f + ((0.55f * _e567) * dot(_e569, _e570)))));
let _e579 = given.uBend[2u];
let _e582 = (*p_14)[1u];
let _e585 = given.uTime;
let _e589 = (*p_14)[1u];
let _e597 = (*p_14)[0u];
let _e602 = (*p_14)[0u];
let _e611 = (*p_14);
(*p_14) = (_e611 + (vec2<f32>((sin(((_e582 * 9f) + (_e585 * 0.53f))) + (0.6f * sin(((_e589 * 21f) - (_e585 * 0.71f))))), (sin(((_e597 * 8f) - (_e585 * 0.47f))) + (0.6f * sin(((_e602 * 19f) + (_e585 * 0.67f)))))) * (0.02f * _e579)));
let _e613 = (*p_14);
let _e616 = given.uStand[3u];
let _e620 = given.uStand;
return ((_e613 / vec2(_e616)) + _e620.yz);
}
fn main_1() {
var param_540: vec2<f32>;
var param_541: vec2<f32>;
var param_542: vec3<f32>;
var param_543: vec2<f32>;
var param_544: vec3<f32>;
var param_545: f32;
var param_546: vec3<f32>;
var param_547: vec2<f32>;
var phi_7052_: vec2<f32>;
var phi_7053_: vec3<f32>;
let _e540 = gl_FragCoord_1[0u];
let _e543 = given.uRes[1u];
let _e545 = gl_FragCoord_1[1u];
let _e547 = gl_FragCoord_1;
let _e552 = vec4<f32>(_e540, (_e543 - _e545), _e547.z, _e547.w).xy;
let _e554 = given.uRes;
let _e558 = ((_e552 - (_e554 * 0.5f)) / vec2(_e543));
let _e560 = given.uSize;
let _e563 = (_e558 / vec2((0.5f + _e560)));
let _e565 = given.uWorld;
let _e566 = (_e565 > 0.5f);
phi_7052_ = _e563;
if _e566 {
param_540 = _e563;
let _e567 = worldStand_f((&param_540));
phi_7052_ = _e567;
}
let _e569 = phi_7052_;
param_541 = _e569;
let _e570 = render_f((&param_541));
let _e571 = max(_e570, vec3<f32>(0f, 0f, 0f));
phi_7053_ = _e571;
if _e566 {
param_542 = _e571;
param_543 = _e558;
let _e572 = worldColour_f((&param_542), (&param_543));
phi_7053_ = _e572;
}
let _e574 = phi_7053_;
param_544 = _e574;
let _e576 = given.uHue;
param_545 = _e576;
let _e577 = hueShift_f((&param_544), (&param_545));
param_546 = _e577;
let _e578 = grade_f((&param_546));
let _e580 = given.uTime;
param_547 = (_e552 + vec2((fract(_e580) * 91.7f)));
let _e585 = hash21_f((&param_547));
let _e590 = clamp((_e578 + vec3(((_e585 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e590.x, _e590.y, _e590.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
