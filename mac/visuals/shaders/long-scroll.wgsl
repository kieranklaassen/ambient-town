const table_0: array<vec4<f32>, 18> = array<vec4<f32>, 18>(vec4<f32>(0f, -10f, 5f, 20f), vec4<f32>(5f, 20f, -3f, 50f), vec4<f32>(-3f, 50f, 7f, 78f), vec4<f32>(5f, 22f, 28f, 42f), vec4<f32>(28f, 42f, 44f, 44f), vec4<f32>(20f, 35f, 27f, 60f), vec4<f32>(-1f, 46f, -26f, 62f), vec4<f32>(-15f, 55f, -20f, 74f), vec4<f32>(2f, 60f, 20f, 70f), vec4<f32>(0f, 10f, -30f, -13f), vec4<f32>(-30f, -13f, -75f, -20f), vec4<f32>(-75f, -20f, -105f, -42f), vec4<f32>(-105f, -42f, -145f, -46f), vec4<f32>(-40f, -15f, -62f, -50f), vec4<f32>(-62f, -50f, -60f, -68f), vec4<f32>(-85f, -27f, -115f, -20f), vec4<f32>(-105f, -42f, -120f, -62f), vec4<f32>(-20f, -5f, -12f, -35f));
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
var<private> lsMul: vec3<f32>;
var<private> lsAdd: vec3<f32>;
var<private> lsOn: bool;
var<private> lsMid: f32;
var<private> lsBody: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> lsPx: f32;
var<private> lsC: vec3<f32>;
var<private> lsLeaf: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> lsWet: f32;
var<private> lsG: vec3<f32>;
var<private> lsPen: f32;
var<private> lsSnow: f32;
var<private> lsFall: f32;
var<private> lsSun: vec3<f32>;
var<private> lsSky: vec3<f32>;
var<private> lsAt: vec2<f32>;
var<private> lsZ: f32;
var<private> lsHH: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e556 = (*p);
(*p) = fract((_e556 * vec2<f32>(105.354f, 406.228f)));
let _e559 = (*p);
let _e560 = (*p);
let _e563 = (*p);
(*p) = (_e563 + vec2(dot(_e559, (_e560 + vec2<f32>(47.04f, 47.04f)))));
let _e567 = (*p)[0u];
let _e569 = (*p)[1u];
return fract((_e567 * _e569));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e556 = (*c);
let _e564 = (*c)[2u];
let _e568 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e556.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e568)) * _e564);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e558 = (*c_1);
let _e563 = (*c_1);
let _e569 = (*c_1)[2u];
let _e571 = (*c_1)[1u];
let _e574 = mix(vec4<f32>(_e558.z, _e558.y, -1f, 0.6666667f), vec4<f32>(_e563.y, _e563.z, 0f, -0.33333334f), vec4(step(_e569, _e571)));
q = _e574;
let _e577 = (*c_1)[0u];
let _e582 = (*c_1)[0u];
let _e587 = q[0u];
let _e588 = (*c_1)[0u];
r = mix(vec4<f32>(_e574.x, _e574.y, _e574.w, _e577), vec4<f32>(_e582, _e574.y, _e574.z, _e574.x), vec4(step(_e587, _e588)));
let _e593 = r[0u];
let _e595 = r[3u];
let _e597 = r[1u];
let _e599 = (_e593 - min(_e595, _e597));
let _e601 = r[2u];
let _e602 = r[3u];
let _e603 = r[1u];
let _e610 = r[0u];
let _e613 = r[0u];
return vec3<f32>(abs((_e601 + ((_e602 - _e603) / ((6f * _e599) + 0.000001f)))), (_e599 / (_e610 + 0.000001f)), _e613);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6074_: bool;
let _e560 = given.uCalm;
let _e561 = (_e560 <= 0f);
phi_6074_ = _e561;
if _e561 {
let _e563 = given.uPull;
phi_6074_ = (_e563 <= 0f);
}
let _e566 = phi_6074_;
if _e566 {
let _e567 = (*c_2);
return _e567;
}
let _e568 = (*c_2);
param = _e568;
let _e569 = gradeToHsv_f((&param));
h = _e569;
let _e571 = given.uArcMid;
let _e573 = given.uArcWide;
let _e575 = h[0u];
let _e583 = h[1u];
let _e586 = h[2u];
param_1 = vec3<f32>(fract((_e571 + (_e573 * sin((6.2831855f * (_e575 - 0.32f)))))), (_e583 * 0.9f), _e586);
let _e588 = gradeToRgb_f((&param_1));
let _e589 = (*c_2);
let _e591 = given.uPull;
(*c_2) = mix(_e589, _e588, vec3(_e591));
let _e594 = (*c_2);
let _e596 = (*c_2);
(*c_2) = mix(_e596, vec3(dot(_e594, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e560));
let _e600 = min(_e560, 0.5f);
let _e601 = (*c_2);
return ((_e601 * (1f - (0.2f * _e600))) + vec3((0.024f * _e600)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e557 = (*turn);
let _e558 = (_e557 * 6.2831855f);
let _e559 = cos(_e558);
let _e560 = (*c_3);
let _e562 = (*c_3);
let _e567 = (*c_3);
return (((_e560 * _e559) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e562) * sin(_e558))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e567)) * (1f - _e559)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e556 = (*c_4);
return dot(_e556, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6424_: f32;
var phi_6425_: vec3<f32>;
var phi_6426_: f32;
let _e560 = (*c_5);
let _e564 = given.uTouch[0u];
(*c_5) = (min(_e560, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e564)));
let _e568 = (*c_5);
let _e571 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e568, vec3((1f + (select(1.1f, 0.7f, (_e571 < 0f)) * _e571)))), vec3<f32>(0f, 0f, 0f));
let _e579 = (*c_5);
param_2 = _e579;
let _e580 = worldLight_f((&param_2));
let _e583 = given.uTouch[3u];
phi_6424_ = _e580;
if (_e583 > 0f) {
let _e585 = (*c_5);
(*c_5) = max((_e585 + vec3((_e583 * (1f - (2f * min(_e580, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e593 = (*c_5);
param_3 = _e593;
let _e594 = worldLight_f((&param_3));
phi_6424_ = _e594;
}
let _e596 = phi_6424_;
let _e598 = given.uToned;
if (_e598 > 0f) {
let _e600 = clamp(_e596, 0f, 1f);
if (_e600 < 0.5f) {
let _e604 = given.uTones[0i];
let _e607 = given.uTones[1i];
phi_6425_ = mix(_e604, _e607, vec3(smoothstep(0f, 0.5f, _e600)));
} else {
let _e613 = given.uTones[1i];
let _e616 = given.uTones[2i];
phi_6425_ = mix(_e613, _e616, vec3(smoothstep(0.5f, 1f, _e600)));
}
let _e621 = phi_6425_;
let _e622 = (*c_5);
(*c_5) = mix(_e622, _e621, vec3(_e598));
}
let _e625 = (*c_5);
param_4 = _e625;
let _e626 = worldLight_f((&param_4));
let _e628 = (*c_5);
let _e631 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e626), _e628, vec3((1f + (select(1.2f, 1f, (_e631 < 0f)) * _e631)))), vec3<f32>(0f, 0f, 0f));
let _e641 = given.uMist[3u];
if (_e641 > 0f) {
let _e644 = (*p_1)[1u];
let _e646 = clamp((0.5f + _e644), 0f, 1f);
let _e648 = given.uMistFrom;
if (_e648 < 0f) {
phi_6426_ = mix(1f, (1f - _e646), -(_e648));
} else {
phi_6426_ = mix(1f, _e646, _e648);
}
let _e655 = phi_6426_;
let _e656 = (*c_5);
let _e658 = given.uMist;
(*c_5) = mix(_e656, _e658.xyz, vec3(clamp((_e641 * mix(1f, (1.4f * _e655), abs(_e648))), 0f, 1f)));
}
let _e667 = (*c_5);
let _e669 = given.uEdge;
let _e670 = (*p_1);
return (_e667 * (1f - (_e669 * smoothstep(0.3f, 1.05f, length((_e670 * vec2<f32>(0.8f, 1.1f)))))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_330_: bool;
var phi_337_: bool;
var phi_344_: bool;
let _e557 = (*uv)[0u];
let _e558 = (_e557 < 0f);
phi_330_ = _e558;
if !(_e558) {
let _e560 = (*uv)[0u];
phi_330_ = (_e560 > 1f);
}
let _e563 = phi_330_;
phi_337_ = _e563;
if !(_e563) {
let _e566 = (*uv)[1u];
phi_337_ = (_e566 < 0f);
}
let _e569 = phi_337_;
phi_344_ = _e569;
if !(_e569) {
let _e572 = (*uv)[1u];
phi_344_ = (_e572 > 1f);
}
let _e575 = phi_344_;
if _e575 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e576 = (*uv);
let _e577 = textureSample(uMapT, uMapS, _e576);
return _e577;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e561 = (*p_2);
let _e562 = floor(_e561);
let _e563 = (*p_2);
let _e564 = fract(_e563);
f = ((_e564 * _e564) * (vec2<f32>(3f, 3f) - (_e564 * 2f)));
param_5 = _e562;
let _e569 = hash21_f((&param_5));
param_6 = (_e562 + vec2<f32>(1f, 0f));
let _e571 = hash21_f((&param_6));
let _e573 = f[0u];
param_7 = (_e562 + vec2<f32>(0f, 1f));
let _e576 = hash21_f((&param_7));
param_8 = (_e562 + vec2<f32>(1f, 1f));
let _e578 = hash21_f((&param_8));
let _e579 = f[0u];
let _e582 = f[1u];
return mix(mix(_e569, _e571, _e573), mix(_e576, _e578, _e579), _e582);
}
fn lsS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e558 = (*x);
let _e559 = (*a);
let _e561 = (*b);
let _e562 = (*a);
(*x) = clamp(((_e558 - _e559) / (_e561 - _e562)), 0f, 1f);
let _e566 = (*x);
let _e567 = (*x);
let _e569 = (*x);
return ((_e566 * _e567) * (3f - (2f * _e569)));
}
fn lsLine_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
let _e560 = lsPx;
let _e561 = (0.75f * _e560);
let _e562 = (*w);
let _e564 = (*w);
param_9 = (_e562 + _e561);
param_10 = max((_e564 - _e561), 0f);
let _e567 = (*d);
param_11 = _e567;
let _e568 = lsS_f((&param_9), (&param_10), (&param_11));
let _e569 = (*w);
let _e570 = lsPx;
return (_e568 * min(1f, (0.35f + (_e569 / (2f * _e570)))));
}
fn lsSeg_f(p_3: ptr<function, vec2<f32>>, e: ptr<function, vec4<f32>>, wa: ptr<function, f32>, wb: ptr<function, f32>) -> f32 {
var param_12: f32;
var param_13: f32;
let _e561 = (*e);
let _e563 = (*e);
let _e565 = (_e561.zw - _e563.xy);
let _e566 = (*p_3);
let _e567 = (*e);
let _e569 = (_e566 - _e567.xy);
let _e573 = clamp((dot(_e569, _e565) / dot(_e565, _e565)), 0f, 1f);
let _e577 = (*wa);
let _e578 = (*wb);
param_12 = length((_e569 - (_e565 * _e573)));
param_13 = mix(_e577, _e578, _e573);
let _e580 = lsLine_f((&param_12), (&param_13));
return _e580;
}
fn lsLay_f(ink: ptr<function, vec3<f32>>, a_1: ptr<function, f32>) {
let _e557 = (*ink);
let _e558 = (*a_1);
let _e562 = lsC;
lsC = (_e562 * mix(vec3<f32>(1f, 1f, 1f), _e557, vec3(clamp(_e558, 0f, 1f))));
return;
}
fn lsPut_f(c_6: ptr<function, vec3<f32>>, a_2: ptr<function, f32>) {
var param_14: vec3<f32>;
var param_15: f32;
let _e559 = lsLeaf;
if _e559 {
let _e560 = lsC;
let _e561 = (*c_6);
let _e562 = (*a_2);
lsC = mix(_e560, _e561, vec3(clamp((_e562 * 1.8f), 0f, 1f)));
} else {
let _e567 = (*c_6);
param_14 = _e567;
let _e568 = (*a_2);
param_15 = _e568;
lsLay_f((&param_14), (&param_15));
}
return;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e558 = (*p_4);
param_16 = _e558;
let _e559 = hash21_f((&param_16));
let _e560 = (*p_4);
param_17 = ((_e560 + vec2(_e559)) + vec2<f32>(17.3f, 17.3f));
let _e564 = hash21_f((&param_17));
return vec2<f32>(_e559, _e564);
}
fn lsDab_f(q_1: ptr<function, vec2<f32>>, many: ptr<function, f32>, size: ptr<function, f32>) -> f32 {
var j: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
let _e563 = (*q_1);
let _e564 = floor(_e563);
param_18 = (_e564 + vec2<f32>(0.5f, 0.5f));
let _e566 = hash22_f((&param_18));
j = _e566;
let _e567 = (*size);
let _e569 = j[1u];
let _e572 = (_e567 * (0.5f + (0.5f * _e569)));
let _e574 = j[0u];
let _e577 = (*many);
let _e579 = j[1u];
let _e586 = lsWet;
let _e590 = lsWet;
let _e593 = (*q_1);
param_19 = ((_e572 + 0.1f) + (0.5f * _e586));
param_20 = ((_e572 - 0.1f) - (0.25f * _e590));
param_21 = length(((_e593 - _e564) - mix(vec2(_e572), vec2((1f - _e572)), _e566)));
let _e601 = lsS_f((&param_19), (&param_20), (&param_21));
return ((step(fract((_e574 * 7.3f)), _e577) * (0.35f + (0.65f * fract((_e579 * 5.1f))))) * _e601);
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e556 = (*a_3);
let _e557 = cos(_e556);
let _e558 = (*a_3);
let _e559 = sin(_e558);
return mat2x2<f32>(vec2<f32>(_e557, -(_e559)), vec2<f32>(_e559, _e557));
}
fn lsIn_f(d_1: ptr<function, f32>) -> f32 {
var param_22: f32;
var param_23: f32;
var param_24: f32;
let _e559 = lsPx;
param_22 = -(_e559);
let _e561 = lsPx;
param_23 = _e561;
let _e562 = (*d_1);
param_24 = _e562;
let _e563 = lsS_f((&param_22), (&param_23), (&param_24));
return _e563;
}
fn lsN_f(x_1: ptr<function, f32>, y: ptr<function, f32>) -> f32 {
var param_25: vec2<f32>;
let _e558 = (*x_1);
let _e559 = (*y);
param_25 = vec2<f32>(_e558, _e559);
let _e561 = noise_f((&param_25));
return _e561;
}
fn lsHill_f(s: ptr<function, vec2<f32>>, xi: ptr<function, f32>, wi: ptr<function, f32>, base: ptr<function, f32>, hi: ptr<function, f32>, seed: ptr<function, f32>, tone: ptr<function, f32>, thin: ptr<function, f32>, hue: ptr<function, vec3<f32>>) {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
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
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var phi_6246_: f32;
var phi_630_: bool;
var phi_6250_: f32;
let _e627 = (*s)[0u];
let _e628 = (*xi);
let _e630 = (*wi);
let _e631 = ((_e627 - _e628) / _e630);
let _e632 = (*seed);
let _e635 = (0.5f * fract((_e632 * 0.731f)));
if (_e631 < 0f) {
phi_6246_ = (_e635 + 0.75f);
} else {
phi_6246_ = (1.25f - _e635);
}
let _e641 = phi_6246_;
let _e642 = (_e631 / _e641);
let _e643 = abs(_e642);
let _e644 = (1f - _e643);
let _e645 = (_e644 <= 0f);
phi_630_ = _e645;
if !(_e645) {
let _e648 = (*s)[1u];
let _e649 = (*base);
let _e650 = (*hi);
phi_630_ = (_e648 > ((_e649 + (_e650 * 1.3f)) + 0.05f));
}
let _e656 = phi_630_;
if _e656 {
return;
}
let _e657 = (*s)[0u];
let _e659 = (*seed);
let _e662 = (*s)[1u];
let _e664 = (*seed);
param_26 = ((_e657 * 2.7f) + _e659);
param_27 = ((_e662 * 1.6f) + _e664);
let _e666 = lsN_f((&param_26), (&param_27));
let _e667 = (_e666 - 0.5f);
let _e668 = (*s)[0u];
let _e670 = (*seed);
let _e672 = (*s)[1u];
param_28 = ((_e668 * 7.5f) + _e670);
param_29 = (_e672 * 1.5f);
let _e674 = lsN_f((&param_28), (&param_29));
let _e677 = abs(((2f * _e674) - 1f));
let _e678 = (*seed);
let _e682 = (0.25f + (0.5f * fract((_e678 * 0.37f))));
param_30 = 0f;
param_31 = 0.3f;
param_32 = _e644;
let _e683 = lsS_f((&param_30), (&param_31), (&param_32));
let _e684 = (*base);
let _e685 = (*hi);
let _e693 = (*hi);
let _e696 = (*hi);
let _e703 = (*s)[1u];
let _e704 = (((_e684 + (_e685 * mix(((_e644 * _e644) * (3f - (2f * _e644))), _e644, _e682))) + ((((0.42f * _e693) * _e667) - (((0.15f * _e696) * _e677) * _e677)) * _e683)) - _e703);
if (_e704 < -0.05f) {
return;
}
let _e706 = max(_e704, 0f);
let _e707 = (*hi);
let _e708 = (_e706 / _e707);
let _e709 = (*hi);
let _e710 = (*wi);
let _e717 = length(vec2<f32>(1f, ((_e709 / _e710) * mix(((6f * _e644) * _e643), 1f, _e682))));
param_33 = _e704;
let _e718 = lsIn_f((&param_33));
let _e719 = (_e718 * _e683);
let _e720 = (*tone);
let _e722 = -(_e706);
let _e723 = (*thin);
param_34 = 1.15f;
param_35 = 0.75f;
param_36 = _e708;
let _e727 = lsS_f((&param_34), (&param_35), (&param_36));
let _e728 = (((_e719 * _e720) * exp((_e722 * _e723))) * _e727);
let _e729 = lsC;
let _e730 = lsG;
param_37 = 1f;
param_38 = 0.3f;
param_39 = _e708;
let _e731 = lsS_f((&param_37), (&param_38), (&param_39));
lsC = mix(_e729, _e730, vec3((_e719 * _e731)));
let _e735 = (*s)[1u];
if (_e735 < -0.45f) {
let _e737 = lsBody;
lsBody = max(_e737, _e719);
}
let _e739 = (*seed);
let _e747 = (1f - (abs((_e642 - select(0.34f, -0.34f, (fract((_e739 * 1.93f)) < 0.5f)))) * 1.8181818f));
if (_e747 > 0f) {
let _e749 = (*base);
let _e750 = (*hi);
let _e761 = (*s)[1u];
phi_6250_ = ((_e749 + (((_e750 * _e747) * (1.05f - (0.35f * _e747))) * ((0.8f + (0.5f * _e667)) - (0.35f * _e677)))) - _e761);
} else {
phi_6250_ = -1f;
}
let _e764 = phi_6250_;
param_40 = 0f;
param_41 = -0.12f;
param_42 = _e764;
let _e767 = lsS_f((&param_40), (&param_41), (&param_42));
param_43 = -0.3f;
param_44 = -0.12f;
param_45 = _e764;
let _e769 = lsS_f((&param_43), (&param_44), (&param_45));
param_46 = -0.45f;
param_47 = 0.75f;
param_48 = ((_e642 + (_e667 * 1.8f)) + ((0.5f * _e767) * _e769));
let _e772 = lsS_f((&param_46), (&param_47), (&param_48));
let _e773 = lsPen;
let _e776 = lsSnow;
let _e784 = (*s)[0u];
let _e786 = (*seed);
let _e788 = (*s)[1u];
param_49 = ((_e784 * 25f) + _e786);
param_50 = (_e788 * 31f);
let _e790 = lsN_f((&param_49), (&param_50));
let _e794 = (*hue);
param_51 = _e794;
param_52 = (((((1f - (0.9f * _e773)) * (1f - (0.72f * _e776))) * _e728) * (0.14f + (0.8f * _e772))) * (0.65f + (0.7f * _e790)));
lsPut_f((&param_51), (&param_52));
let _e802 = (*seed);
let _e806 = (*seed);
param_53 = ((((_e642 + (0.3f * _e667)) * 21f) / (0.35f + (0.9f * _e708))) + (_e802 * 3f));
param_54 = ((_e708 * 7f) + _e806);
let _e808 = lsN_f((&param_53), (&param_54));
param_55 = 0.5f;
param_56 = 0.68f;
param_57 = ((0.25f * _e677) + (0.75f * _e808));
let _e812 = lsS_f((&param_55), (&param_56), (&param_57));
param_58 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_59 = (((0.75f * _e728) * _e812) * (0.15f + (0.85f * _e772)));
lsLay_f((&param_58), (&param_59));
let _e817 = lsPen;
if (_e817 > 0f) {
let _e819 = lsPen;
let _e821 = (*thin);
param_60 = 1.15f;
param_61 = 0.7f;
param_62 = _e708;
let _e826 = lsS_f((&param_60), (&param_61), (&param_62));
let _e831 = (*s)[0u];
let _e835 = (*s)[1u];
param_63 = (abs((fract(((((_e831 * select(-0.4f, 1f, (_e642 > 0f))) + (_e835 * 0.55f)) + (0.012f * _e667)) * 18f)) - 0.5f)) * 0.055555556f);
param_64 = 0.006f;
let _e845 = lsLine_f((&param_63), (&param_64));
param_65 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_66 = (((((_e819 * _e719) * exp(((_e722 * _e821) * 0.6f))) * _e826) * (0.25f + (0.75f * _e772))) * _e845);
lsLay_f((&param_65), (&param_66));
}
let _e847 = (*s)[0u];
let _e849 = (*seed);
let _e851 = (*s)[1u];
param_67 = ((_e847 * 9f) + _e849);
param_68 = (_e851 * 9f);
let _e853 = lsN_f((&param_67), (&param_68));
let _e857 = (*tone);
let _e860 = ((0.003f + ((0.013f * _e853) * _e677)) * (0.7f + (0.6f * _e857)));
param_69 = 0.25f;
param_70 = 0.45f;
param_71 = _e853;
let _e861 = lsS_f((&param_69), (&param_70), (&param_71));
param_72 = (abs(_e704) / _e717);
param_73 = _e860;
let _e864 = lsLine_f((&param_72), (&param_73));
let _e865 = (*tone);
let _e870 = (0.8f * _e861);
param_74 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_75 = (((_e864 * min(1f, ((1.15f * _e865) + 0.08f))) * (0.2f + _e870)) * _e683);
lsLay_f((&param_74), (&param_75));
param_76 = (abs(_e764) / _e717);
param_77 = (_e860 * 0.8f);
let _e877 = lsLine_f((&param_76), (&param_77));
let _e878 = (*tone);
param_78 = 0.02f;
param_79 = 0.35f;
param_80 = _e747;
let _e884 = lsS_f((&param_78), (&param_79), (&param_80));
param_81 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_82 = (((_e877 * sqrt((_e878 * _e728))) * (0.1f + _e870)) * _e884);
lsLay_f((&param_81), (&param_82));
let _e886 = (*tone);
let _e892 = (*s)[0u];
let _e894 = (*seed);
param_83 = vec2<f32>(((_e892 * 22f) + _e894), (_e704 * 24f));
param_84 = 0.4f;
param_85 = 0.36f;
let _e898 = lsDab_f((&param_83), (&param_84), (&param_85));
param_86 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_87 = ((((1.3f * _e886) * exp((_e706 * -8f))) * _e719) * _e898);
lsLay_f((&param_86), (&param_87));
return;
}
fn lsTint_f(k: ptr<function, i32>, a_4: ptr<function, f32>) -> vec3<f32> {
let _e557 = (*k);
let _e560 = given.uKind[_e557];
let _e561 = (*k);
let _e564 = given.uKind[_e561];
let _e568 = (*a_4);
return mix(vec3<f32>(0.119f, 0.1162f, 0.133f), (((_e560 * _e564) * 0.8f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e568));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e556 = (*n);
return fract((sin((_e556 * 127.1f)) * 43758.547f));
}
fn lsLand_f(s_1: ptr<function, vec2<f32>>, i: ptr<function, i32>, k_1: ptr<function, f32>, mid: ptr<function, f32>, r3_: ptr<function, f32>) {
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var e_1: vec4<f32>;
var f_1: vec3<f32>;
var param_93: i32;
var param_94: f32;
var param_95: i32;
var param_96: f32;
var param_97: vec2<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec3<f32>;
var phi_6252_: i32;
var phi_6253_: vec3<f32>;
var phi_6256_: vec3<f32>;
let _e580 = lsLeaf;
if _e580 {
let _e581 = (*i);
phi_6252_ = (2i * _e581);
} else {
let _e583 = (*i);
phi_6252_ = _e583;
}
let _e585 = phi_6252_;
let _e586 = (_e585 & 15i);
let _e587 = (*i);
let _e588 = f32(_e587);
let _e589 = (*i);
let _e592 = f32((1i - (_e589 & 1i)));
param_88 = (_e588 + 3.3f);
let _e594 = hash11_f((&param_88));
param_89 = ((_e588 * 1.7f) + 9.1f);
let _e597 = hash11_f((&param_89));
param_90 = -0.5f;
param_91 = 0.6f;
param_92 = (sin(((_e588 * 0.83f) + 1f)) + (0.4f * sin((_e588 * 2.1f))));
let _e605 = lsS_f((&param_90), (&param_91), (&param_92));
let _e608 = given.uBands[_e586];
let _e614 = given.uBands[((_e586 + 1i) & 15i)];
let _e616 = ((0.7f * _e608) + (0.3f * _e614));
e_1 = vec4<f32>((((_e588 + 0.3f) + (0.4f * _e594)) * 0.56f), (0.35f + (0.33f * _e597)), (-0.14f - (0.16f * _e592)), ((0.14f + (_e605 * (0.16f + (0.34f * _e594)))) + ((0.2f + (0.45f * _e597)) * _e616)));
f_1 = vec3<f32>((_e594 * 91f), (((0.1f + (_e605 * (0.16f + (0.3f * _e597)))) + (0.55f * _e616)) * (0.65f + (0.5f * _e592))), 4f);
let _e645 = lsLeaf;
if _e645 {
param_93 = 1i;
param_94 = 0.8f;
let _e649 = lsTint_f((&param_93), (&param_94));
phi_6253_ = mix(select(vec3<f32>(0.08f, 0.27f, 0.2f), vec3<f32>(0.05f, 0.13f, 0.27f), vec3((_e597 > 0.5f))), _e649, vec3<f32>(0.2f, 0.2f, 0.2f));
} else {
param_95 = 1i;
param_96 = 0.7f;
let _e651 = lsTint_f((&param_95), (&param_96));
phi_6253_ = mix(vec3<f32>(0.15f, 0.16f, 0.2f), _e651, vec3<f32>(0.35f, 0.35f, 0.35f));
}
let _e654 = phi_6253_;
let _e656 = (*s_1)[1u];
phi_6256_ = _e654;
if (_e656 < -0.45f) {
let _e658 = (*mid);
let _e660 = (*k_1);
let _e663 = (*k_1);
let _e666 = (*k_1);
let _e669 = (*r3_);
e_1 = vec4<f32>(((_e658 - 1.35f) + (0.62f * _e660)), (0.75f - (0.1f * _e663)), -1.1f, ((0.48f - (0.12f * _e666)) + (0.06f * _e669)));
let _e673 = (*k_1);
let _e676 = (*r3_);
let _e679 = (*k_1);
let _e682 = (*k_1);
f_1 = vec3<f32>(((13f + (29f * _e673)) + (_e676 * 40f)), (0.75f + (0.06f * _e679)), (2.6f + (0.6f * _e682)));
let _e686 = lsLeaf;
phi_6256_ = select(vec3<f32>(0.1105f, 0.1079f, 0.1235f), vec3<f32>(0.07f, 0.22f, 0.15f), vec3(_e686));
}
let _e690 = phi_6256_;
let _e693 = given.uOwn[0i];
if (_e693 > 0f) {
let _e698 = e_1[1u];
e_1[1u] = (_e698 * (1f - (0.48f * _e693)));
let _e700 = (*s_1)[1u];
if (_e700 > -0.45f) {
let _e705 = e_1[3u];
e_1[3u] = (_e705 * (1f + (0.55f * _e693)));
}
}
if (_e693 < 0f) {
let _e711 = e_1[3u];
e_1[3u] = (_e711 * (1f + (0.68f * _e693)));
let _e716 = e_1[1u];
e_1[1u] = (_e716 * (1f - (0.12f * _e693)));
let _e720 = e_1[2u];
e_1[2u] = (_e720 + (0.1f * _e693));
}
let _e724 = given.uKind[2i];
let _e727 = given.uKind[4i];
let _e729 = mix(_e724, _e727, vec3(_e594));
let _e732 = lsFall;
let _e736 = (*s_1);
param_97 = _e736;
let _e738 = e_1[0u];
param_98 = _e738;
let _e740 = e_1[1u];
param_99 = _e740;
let _e742 = e_1[2u];
param_100 = _e742;
let _e744 = e_1[3u];
param_101 = _e744;
let _e746 = f_1[0u];
param_102 = _e746;
let _e748 = f_1[1u];
param_103 = _e748;
let _e750 = f_1[2u];
param_104 = _e750;
param_105 = mix(_e690, ((_e729 * _e729) * 0.8f), vec3((0.75f * _e732)));
lsHill_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
return;
}
fn lsPaint_f(s_2: ptr<function, vec2<f32>>, g: ptr<function, vec3<f32>>) -> vec3<f32> {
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
var param_123: f32;
var param_124: f32;
var wash: vec2<f32>;
var param_125: i32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: i32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: i32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: i32;
var param_144: f32;
var param_145: f32;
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
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: i32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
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
var param_221: vec3<f32>;
var param_222: f32;
var o: vec2<f32>;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: vec4<f32>;
var param_239: f32;
var param_240: f32;
var param_241: vec2<f32>;
var param_242: vec4<f32>;
var param_243: f32;
var param_244: f32;
var param_245: vec3<f32>;
var param_246: f32;
var th: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec4<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: f32;
var u: vec3<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: vec3<f32>;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: vec4<f32>;
var param_264: f32;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: vec4<f32>;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: vec4<f32>;
var param_272: f32;
var param_273: f32;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: i32;
var param_292: f32;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: i32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: f32;
var u_1: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: vec3<f32>;
var param_320: f32;
var param_321: vec2<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: vec3<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: vec3<f32>;
var param_354: f32;
var param_355: vec2<f32>;
var param_356: f32;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: vec2<f32>;
var param_368: f32;
var param_369: f32;
var param_370: vec3<f32>;
var param_371: f32;
var param_372: f32;
var m: vec4<f32>;
var param_373: vec2<f32>;
var phi_6258_: f32;
var phi_6259_: f32;
var phi_6260_: f32;
var phi_1867_: bool;
var phi_6264_: vec3<f32>;
var phi_2325_: bool;
var phi_2331_: bool;
var phi_6265_: vec3<f32>;
var phi_6266_: vec2<f32>;
var phi_2493_: bool;
var phi_2503_: bool;
var phi_6267_: bool;
var phi_6273_: f32;
var phi_6268_: i32;
var phi_6289_: i32;
var phi_6290_: vec2<f32>;
var phi_6269_: f32;
var phi_6274_: f32;
var phi_6276_: i32;
var phi_6286_: i32;
var phi_2827_: bool;
var phi_2833_: bool;
var phi_6277_: i32;
var phi_6283_: vec3<f32>;
var phi_6278_: i32;
var phi_6279_: i32;
var phi_6280_: f32;
var phi_6282_: vec3<f32>;
var local: f32;
var local_1: f32;
let _e834 = (*s_2)[0u];
let _e836 = (*s_2)[1u];
let _e838 = given.uTime;
let _e841 = given.uOwn[3i];
let _e842 = (_e841 > 0f);
if _e842 {
phi_6258_ = (0.4f * _e841);
} else {
phi_6258_ = (0.5f * _e841);
}
let _e846 = phi_6258_;
let _e847 = (*g);
let _e850 = given.uOwn[1i];
let _e851 = (_e850 < 0f);
if _e851 {
let _e854 = given.uKind[0i];
let _e861 = (*g);
(*g) = (_e861 * mix(vec3<f32>(1f, 1f, 1f), (((_e854 * _e854) * 1.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(-(_e850))));
}
let _e863 = (*g);
lsG = _e863;
lsC = _e863;
let _e864 = lsSnow;
if (_e864 > 0f) {
let _e866 = (*g);
let _e867 = lsSnow;
let _e870 = mix(_e866, vec3<f32>(0.9f, 0.91f, 0.92f), vec3((0.8f * _e867)));
(*g) = _e870;
lsG = _e870;
let _e871 = lsC;
let _e872 = (*g);
let _e875 = given.uKind[0i];
let _e878 = lsSnow;
param_106 = -0.6f;
param_107 = 1f;
param_108 = _e836;
let _e879 = lsS_f((&param_106), (&param_107), (&param_108));
lsC = mix(_e871, (_e872 * mix(vec3<f32>(0.5f, 0.56f, 0.64f), _e875, vec3<f32>(0.3f, 0.3f, 0.3f))), vec3((_e878 * (0.45f + (0.4f * _e879)))));
}
if (_e850 != 0f) {
let _e886 = lsLeaf;
if _e886 {
phi_6259_ = 8.8f;
} else {
let _e889 = given.uOwn[7i];
phi_6259_ = (8.8f - (4.4f * clamp((1.6f * _e889), 0f, 1f)));
}
let _e895 = phi_6259_;
let _e899 = lsLeaf;
if _e899 {
let _e902 = given.uOwn[7i];
phi_6260_ = (1.5f - (0.5f * max(_e902, 0f)));
} else {
phi_6260_ = (0.84f * _e895);
}
let _e908 = phi_6260_;
let _e913 = length(vec2<f32>((_e834 - ((floor((_e834 / _e895)) * _e895) + _e908)), (_e836 - 0.48f)));
param_109 = (0.2f - _e913);
let _e915 = lsIn_f((&param_109));
if _e851 {
let _e916 = lsC;
let _e919 = given.uKind[4i];
param_110 = (_e834 * 30f);
param_111 = (_e836 * 30f);
let _e923 = lsN_f((&param_110), (&param_111));
lsC = mix(_e916, ((_e919 * _e919) * (0.9f + (0.1f * _e923))), vec3(((-(_e850) * _e915) * 0.9f)));
} else {
let _e932 = lsC;
let _e933 = (*g);
let _e936 = max((_e913 - 0.2f), 0f);
lsC = mix(_e932, (_e933 * 0.12f), vec3((_e850 * max(_e915, (0.25f * exp((_e936 * -6f)))))));
}
}
param_112 = ((_e834 * 0.7f) + (_e838 * 0.011f));
param_113 = ((_e836 * 2.4f) + (_e838 * 0.006f));
let _e951 = lsN_f((&param_112), (&param_113));
param_114 = ((_e834 * 1.9f) - (_e838 * 0.014f));
param_115 = (_e836 * 6f);
let _e957 = lsN_f((&param_114), (&param_115));
let _e960 = lsLeaf;
let _e964 = given.uPad;
let _e968 = given.uSpace;
let _e972 = lsLeaf;
param_116 = 1f;
param_117 = -1f;
param_118 = ((((((0.62f * _e951) + (0.38f * _e957)) - select(0.64f, 0.7f, _e960)) + (0.17f * _e964)) + (0.1f * (_e968 - 0.5f))) / select(0.16f, 0.03f, _e972));
let _e975 = lsS_f((&param_116), (&param_117), (&param_118));
param_119 = (_e834 * 0.55f);
param_120 = 3f;
let _e977 = lsN_f((&param_119), (&param_120));
param_121 = ((_e834 * 0.75f) + 7f);
param_122 = 3f;
let _e980 = lsN_f((&param_121), (&param_122));
param_123 = (_e834 * 2.1f);
param_124 = 1f;
let _e985 = lsN_f((&param_123), (&param_124));
let _e999 = given.uDrone;
let _e1004 = (((((vec2<f32>(0.2f, 0.07f) + (vec2<f32>(_e977, _e980) * 0.5f)) + vec2((0.13f * _e985))) + vec2((0.025f * sin(((_e834 * 4f) + (2f * sin((_e834 * 2.7f)))))))) + vec2((0.06f * _e999))) - vec2(_e836));
let _e1011 = given.uEnergy;
wash = ((smoothstep(vec2<f32>(-0.02f, -0.016f), vec2<f32>(0.02f, 0.016f), _e1004) * exp((max(_e1004, vec2<f32>(0f, 0f)) * -3f))) * (vec2<f32>(0.2f, 0.29f) + vec2((_e999 * (0.24f + (0.16f * _e1011))))));
param_125 = 0i;
param_126 = 0.75f;
let _e1018 = lsTint_f((&param_125), (&param_126));
let _e1020 = lsPen;
let _e1024 = wash[0u];
let _e1026 = wash[1u];
let _e1029 = (_e834 * 9f);
let _e1030 = (_e836 * 5f);
param_127 = (_e1029 + _e1030);
param_128 = (_e836 * 16f);
let _e1033 = lsN_f((&param_127), (&param_128));
param_129 = mix(vec3<f32>(0.34f, 0.37f, 0.43f), _e1018, vec3<f32>(0.4f, 0.4f, 0.4f));
param_130 = ((((1f - (0.8f * _e1020)) * (_e1024 + _e1026)) * (0.7f + (0.6f * _e1033))) * (0.3f + (0.7f * _e975)));
lsLay_f((&param_129), (&param_130));
let _e1041 = floor((_e834 * 0.22727272f));
let _e1043 = ((_e1041 * 4.4f) + 2.2f);
param_131 = (_e1041 + 5.7f);
let _e1045 = hash11_f((&param_131));
let _e1046 = (_e834 - _e1043);
let _e1049 = i32(floor((_e834 * 1.7857143f)));
let _e1050 = (_e1049 & 1i);
let _e1053 = (*s_2);
param_132 = _e1053;
param_133 = ((_e1049 - 1i) + _e1050);
param_134 = 0f;
param_135 = _e1043;
param_136 = _e1045;
lsLand_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136));
let _e1057 = (*s_2);
param_137 = _e1057;
param_138 = ((_e1049 + 1i) - (2i * _e1050));
param_139 = 1f;
param_140 = _e1043;
param_141 = _e1045;
lsLand_f((&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
let _e1059 = (*s_2);
param_142 = _e1059;
param_143 = (_e1049 + _e1050);
param_144 = 2f;
param_145 = _e1043;
param_146 = _e1045;
lsLand_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
let _e1060 = lsC;
let _e1061 = (*g);
param_147 = 0.75f;
param_148 = 0.2f;
param_149 = _e836;
let _e1064 = lsS_f((&param_147), (&param_148), (&param_149));
param_150 = -0.5f;
param_151 = -0.15f;
param_152 = _e836;
let _e1066 = lsS_f((&param_150), (&param_151), (&param_152));
lsC = mix(_e1060, _e1061, vec3(((((1f - _e975) * 0.85f) * _e1064) * _e1066)));
let _e1070 = (_e834 * 1.3f);
param_153 = _e1070;
param_154 = 21f;
let _e1071 = lsN_f((&param_153), (&param_154));
let _e1072 = (_e1071 - 0.42f);
let _e1073 = (_e1072 > 0f);
phi_1867_ = _e1073;
if _e1073 {
phi_1867_ = (abs((_e836 + 0.16f)) < 0.2f);
}
let _e1078 = phi_1867_;
if _e1078 {
param_155 = _e1029;
param_156 = 2f;
let _e1082 = lsN_f((&param_155), (&param_156));
param_157 = 0.03f;
param_158 = -0.03f;
param_159 = (((_e836 + 0.27f) - (0.55f * _e1072)) - (0.05f * _e1082));
let _e1085 = lsS_f((&param_157), (&param_158), (&param_159));
param_160 = -0.31f;
param_161 = -0.2f;
param_162 = _e836;
let _e1086 = lsS_f((&param_160), (&param_161), (&param_162));
param_163 = 0f;
param_164 = -0.1f;
param_165 = (_e846 - 0.12f);
let _e1092 = lsS_f((&param_163), (&param_164), (&param_165));
let _e1093 = (((_e1085 * _e1086) * (0.35f + (0.65f * _e975))) * _e1092);
let _e1096 = given.uKind[4i];
let _e1098 = lsFall;
let _e1103 = given.uTexture;
param_166 = (_e834 * 11f);
param_167 = (_e836 * 15f);
let _e1108 = lsN_f((&param_166), (&param_167));
param_168 = mix(vec3<f32>(0.2125f, 0.2075f, 0.2375f), (_e1096 * _e1096), vec3((0.8f * _e1098)));
param_169 = (_e1093 * ((0.2f + (0.2f * _e1103)) + (0.4f * _e1108)));
lsLay_f((&param_168), (&param_169));
param_170 = 0.5f;
let _e1115 = rot_f((&param_170));
let _e1116 = (*s_2);
param_171 = ((_e1115 * _e1116) * 29f);
param_172 = 0.5f;
param_173 = 0.4f;
let _e1119 = lsDab_f((&param_171), (&param_172), (&param_173));
param_174 = 1.1f;
let _e1120 = rot_f((&param_174));
let _e1121 = (*s_2);
param_175 = ((_e1120 * _e1121) * 21f);
param_176 = 0.6f;
param_177 = 0.45f;
let _e1124 = lsDab_f((&param_175), (&param_176), (&param_177));
param_178 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_179 = ((_e1093 * (0.45f + (0.4f * _e1103))) * max(_e1119, (0.6f * _e1124)));
lsLay_f((&param_178), (&param_179));
}
if (_e836 < (-0.2f + _e846)) {
let _e1132 = given.uTravel;
let _e1138 = given.uLow;
let _e1141 = (_e836 + ((0.05f * sin(((_e834 * 1.7f) + (_e1132 * 0.06f)))) * (0.6f + _e1138)));
let _e1142 = (_e1141 * 14f);
let _e1143 = floor(_e1142);
param_180 = ((_e834 * 1.5f) - (_e1132 * (0.06f + (0.02f * sin((_e1143 * 5f))))));
param_181 = (_e1143 * 3.7f);
let _e1152 = lsN_f((&param_180), (&param_181));
param_182 = (_e834 * 1.6f);
param_183 = 7f;
let _e1156 = lsN_f((&param_182), (&param_183));
param_184 = 0.03f;
param_185 = -0.12f;
param_186 = (((_e836 + 0.27f) - _e846) - (0.06f * _e1156));
let _e1159 = lsS_f((&param_184), (&param_185), (&param_186));
let _e1160 = lsBody;
let _e1162 = (_e1159 * (1f - _e1160));
if _e842 {
param_187 = -1f;
param_188 = 0.2f;
param_189 = _e836;
let _e1163 = lsS_f((&param_187), (&param_188), (&param_189));
let _e1164 = lsC;
let _e1165 = (*g);
let _e1168 = given.uKind[0i];
let _e1175 = lsPen;
param_190 = ((_e834 * 1.2f) - (_e1132 * 0.03f));
param_191 = (_e1141 * 9f);
let _e1187 = lsN_f((&param_190), (&param_191));
lsC = mix(_e1164, (_e1165 * mix(vec3<f32>(1f, 1f, 1f), mix((((_e1168 * _e1168) * 0.9f) + vec3<f32>(0.08f, 0.08f, 0.08f)), vec3<f32>(0.8f, 0.8f, 0.8f), vec3((_e1163 * 0.6f))), vec3((0.85f * (1f - (0.3f * _e1175)))))), vec3(((_e841 * _e1162) * (0.8f + (0.2f * _e1187)))));
}
let _e1193 = lsLeaf;
if _e1193 {
let _e1194 = lsC;
param_192 = 0i;
param_193 = 0.7f;
let _e1195 = lsTint_f((&param_192), (&param_193));
param_194 = ((_e834 * 1.2f) - (_e1132 * 0.03f));
param_195 = (_e1141 * 9f);
let _e1201 = lsN_f((&param_194), (&param_195));
lsC = mix(_e1194, mix(vec3<f32>(0.035f, 0.1f, 0.17f), _e1195, vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(((_e1162 * (0.7f + (0.25f * _e1201))) * (0.92f + (0.08f * _e975)))));
}
param_196 = (abs(((fract(_e1142) - 0.5f) + (0.2f * sin((((_e834 * 3.1f) + (_e1143 * 2f)) - (_e1132 * 0.2f)))))) * 0.071428575f);
param_197 = (0.007f * _e1152);
let _e1223 = lsLine_f((&param_196), (&param_197));
param_198 = 0.6f;
param_199 = 0.8f;
param_200 = _e1152;
let _e1224 = lsS_f((&param_198), (&param_199), (&param_200));
let _e1227 = lsLeaf;
if _e1227 {
let _e1228 = (*g);
phi_6264_ = (_e1228 * 1.1f);
} else {
phi_6264_ = vec3<f32>(0.136f, 0.1328f, 0.152f);
}
let _e1231 = phi_6264_;
param_201 = _e1231;
param_202 = ((_e1162 * (_e1223 * _e1224)) * 0.4f);
lsPut_f((&param_201), (&param_202));
}
let _e1234 = (_e836 < -0.2f);
if ((_e841 < 0f) && _e1234) {
let _e1247 = (((_e836 * (1f - (0.25f * _e836))) + (0.07f * sin(((_e834 * 0.9f) + 2f)))) + (0.03f * sin((_e834 * 2.3f))));
param_203 = -0.22f;
param_204 = -0.4f;
param_205 = _e836;
let _e1249 = lsS_f((&param_203), (&param_204), (&param_205));
let _e1251 = lsBody;
let _e1253 = ((-(_e841) * _e1249) * (1f - _e1251));
let _e1256 = given.uKind[2i];
param_206 = (_e834 * 1.1f);
param_207 = (_e1247 * 7f);
let _e1261 = lsN_f((&param_206), (&param_207));
let _e1265 = lsPen;
param_208 = mix((_e1256 * _e1256), vec3<f32>(0.6f, 0.5f, 0.38f), vec3<f32>(0.4f, 0.4f, 0.4f));
param_209 = ((_e1253 * (0.25f + (0.4f * _e1261))) * (1f - _e1265));
lsPut_f((&param_208), (&param_209));
param_210 = _e1070;
param_211 = floor((_e836 * 3f));
let _e1272 = lsN_f((&param_210), (&param_211));
param_212 = (_e834 * 3f);
param_213 = (_e1247 * 9f);
let _e1281 = lsN_f((&param_212), (&param_213));
param_214 = (abs((fract(((_e1247 * 13f) + (0.6f * _e1272))) - 0.5f)) * 0.07692308f);
param_215 = (0.004f + (0.004f * _e1281));
let _e1284 = lsLine_f((&param_214), (&param_215));
param_216 = (_e834 * 1.7f);
param_217 = ((_e1247 * 6f) + 4f);
let _e1289 = lsN_f((&param_216), (&param_217));
param_218 = 0.2f;
param_219 = 0.5f;
param_220 = _e1289;
let _e1290 = lsS_f((&param_218), (&param_219), (&param_220));
param_221 = vec3<f32>(0.2125f, 0.2075f, 0.2375f);
param_222 = (((_e1253 * 0.55f) * _e1284) * _e1290);
lsPut_f((&param_221), (&param_222));
}
let _e1292 = vec2<f32>(_e1046, _e836);
o = (_e1292 - vec2<f32>(((0.75f + (0.5f * _e1045)) + (0.03f * sin(((_e838 * 0.06f) + (_e1045 * 9f))))), (-0.36f + (0.006f * sin(((_e838 * 0.5f) + (_e1045 * 6f)))))));
let _e1310 = o[0u];
let _e1312 = (abs(_e1310) < 0.25f);
phi_2325_ = _e1312;
if _e1312 {
let _e1314 = o[1u];
phi_2325_ = (abs(_e1314) < 0.2f);
}
let _e1318 = phi_2325_;
phi_2331_ = _e1318;
if _e1318 {
phi_2331_ = (_e841 > -0.5f);
}
let _e1321 = phi_2331_;
if _e1321 {
let _e1322 = o[0u];
let _e1323 = o[0u];
let _e1324 = (_e1322 * _e1323);
let _e1326 = o[0u];
let _e1329 = o[0u];
let _e1334 = o[1u];
let _e1335 = ((0.045f - ((10f * (_e1326 + 0.02f)) * (_e1329 + 0.02f))) - _e1334);
let _e1338 = o[1u];
param_223 = (((_e1324 * 1.557f) - 0.012f) - _e1338);
let _e1340 = lsIn_f((&param_223));
let _e1342 = o[1u];
param_224 = ((_e1342 - (_e1324 * 1.038f)) + 0.035f);
let _e1346 = lsIn_f((&param_224));
param_225 = 1.2f;
param_226 = 1f;
param_227 = (_e1324 * 34.6f);
let _e1348 = lsS_f((&param_225), (&param_226), (&param_227));
param_228 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_229 = (((0.85f * _e1340) * _e1346) * _e1348);
lsLay_f((&param_228), (&param_229));
let _e1350 = lsLeaf;
if _e1350 {
let _e1351 = (*g);
phi_6265_ = (_e1351 * 0.8f);
} else {
phi_6265_ = vec3<f32>(0.085f, 0.083f, 0.095f);
}
let _e1354 = phi_6265_;
param_230 = _e1335;
let _e1355 = lsIn_f((&param_230));
let _e1356 = o[1u];
param_231 = (_e1356 + 0.012f);
let _e1358 = lsIn_f((&param_231));
param_232 = 0.012f;
param_233 = 0f;
param_234 = _e1335;
let _e1360 = lsS_f((&param_232), (&param_233), (&param_234));
param_235 = _e1354;
param_236 = ((_e1355 * _e1358) * (0.45f + (0.4f * _e1360)));
lsPut_f((&param_235), (&param_236));
let _e1364 = o;
param_237 = _e1364;
param_238 = vec4<f32>(0.06f, 0.12f, 0.17f, -0.1f);
param_239 = 0.004f;
param_240 = 0.003f;
let _e1365 = lsSeg_f((&param_237), (&param_238), (&param_239), (&param_240));
let _e1366 = o;
param_241 = _e1366;
param_242 = vec4<f32>(0.1f, 0f, 0.105f, 0.065f);
param_243 = 0.011f;
param_244 = 0.007f;
let _e1367 = lsSeg_f((&param_241), (&param_242), (&param_243), (&param_244));
param_245 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_246 = (0.8f * max(_e1365, _e1367));
lsLay_f((&param_245), (&param_246));
}
let _e1370 = (_e836 > 0.2f);
if _e1370 {
phi_6266_ = vec2<f32>(1.1f, (1.05f - (0.012f * sin(((_e838 * 0.33f) + _e1041)))));
} else {
phi_6266_ = vec2<f32>(((0.3f * _e1045) - 0.95f), -0.72f);
}
let _e1381 = phi_6266_;
let _e1383 = _e1292.yx;
o = (((_e1292 - _e1381) + (sin(((_e1383 * vec2<f32>(17f, 13f)) + vec2<f32>(_e1041, 2f))) * 0.014f)) + (sin((_e1383 * vec2<f32>(41f, 37f))) * 0.007f));
if _e1370 {
let _e1394 = o[0u];
let _e1395 = (_e1394 > -1.6f);
phi_2493_ = _e1395;
if _e1395 {
let _e1396 = o[0u];
phi_2493_ = (_e1396 < 0.5f);
}
let _e1399 = phi_2493_;
phi_6267_ = _e1399;
} else {
let _e1400 = o[0u];
let _e1401 = (_e1400 > -0.45f);
phi_2503_ = _e1401;
if _e1401 {
let _e1402 = o[0u];
phi_2503_ = (_e1402 < 0.6f);
}
let _e1405 = phi_2503_;
phi_6267_ = _e1405;
}
let _e1407 = phi_6267_;
phi_6269_ = 0f;
if _e1407 {
phi_6273_ = 0f;
phi_6268_ = 0i;
loop {
let _e1409 = phi_6273_;
let _e1411 = phi_6268_;
local_1 = _e1409;
if (_e1411 < 9i) {
if _e1370 {
phi_6289_ = (_e1411 + 9i);
} else {
phi_6289_ = _e1411;
}
let _e1415 = phi_6289_;
let _e1417 = table_0[_e1415];
let _e1418 = (_e1417 * 0.01f);
if _e1370 {
phi_6290_ = (vec2<f32>(1f, 1f) + (_e1418.xz * 0.62f));
} else {
phi_6290_ = (vec2<f32>(1.05f, 1.05f) - (_e1418.yw * 1.2f));
}
let _e1426 = phi_6290_;
th = (_e1426 * select(0.0155f, 0.032f, (_e1411 < select(3i, 4i, _e1370))));
if (_e1411 > select(1i, 3i, _e1370)) {
let _e1434 = th[1u];
th[1u] = (_e1434 * 0.33f);
}
let _e1436 = o;
param_247 = _e1436;
param_248 = _e1418;
let _e1438 = th[0u];
param_249 = _e1438;
let _e1440 = th[1u];
param_250 = _e1440;
let _e1441 = lsSeg_f((&param_247), (&param_248), (&param_249), (&param_250));
local = max(_e1409, _e1441);
continue;
} else {
break;
}
continuing {
let _e2026 = local;
phi_6273_ = _e2026;
phi_6268_ = (_e1411 + 1i);
}
}
let _e2032 = local_1;
phi_6269_ = _e2032;
}
let _e1445 = phi_6269_;
param_251 = -0.14f;
param_252 = 0f;
let _e1447 = o[1u];
param_253 = _e1447;
let _e1448 = lsS_f((&param_251), (&param_252), (&param_253));
if _e1370 {
let _e1451 = given.uPhrase;
phi_6274_ = (0.5f + (0.6f * _e1451));
} else {
phi_6274_ = _e1448;
}
let _e1455 = phi_6274_;
param_254 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_255 = ((_e1445 * 0.85f) * _e1455);
lsLay_f((&param_254), (&param_255));
if (_e1370 && _e1407) {
u = vec3<f32>(1f, 1f, 1f);
phi_6276_ = 0i;
loop {
let _e1459 = phi_6276_;
if (_e1459 < 9i) {
if (_e1459 < 3i) {
phi_6286_ = 14i;
} else {
phi_6286_ = select(16i, 12i, (_e1459 < 6i));
}
let _e1465 = phi_6286_;
let _e1467 = table_0[_e1465];
let _e1468 = (_e1467 * 0.01f);
let _e1472 = fract(((f32(_e1459) * 0.618f) + 0.2f));
let _e1473 = o;
let _e1494 = ((_e1473 - mix(_e1468.xy, _e1468.zw, vec2((0.5f * f32((_e1459 - (i32(floor((f32(_e1459) / f32(3i)))) * 3i))))))) - (vec2<f32>((_e1472 - 0.5f), (fract((_e1472 * 7f)) - 0.5f)) * 0.05f));
let _e1496 = u;
let _e1497 = _e1496.xy;
if (dot(_e1494, _e1494) < dot(_e1497, _e1497)) {
u = vec3<f32>(_e1494.x, _e1494.y, _e1472);
}
continue;
} else {
break;
}
continuing {
phi_6276_ = (_e1459 + 1i);
}
}
let _e1504 = u;
let _e1506 = length(_e1504.xy);
let _e1508 = u[2u];
let _e1512 = given.uPhrase;
let _e1516 = lsFall;
let _e1519 = (((0.014f + (0.022f * _e1508)) * (0.75f + (0.6f * _e1512))) * (1f + (0.8f * _e1516)));
let _e1521 = u[1u];
let _e1523 = u[0u];
let _e1527 = u[2u];
param_256 = ((_e1519 * (0.8f + (0.25f * sin(((5f * atan2(_e1521, (_e1523 + 0.00001f))) + (6f * _e1527)))))) - _e1506);
let _e1535 = lsIn_f((&param_256));
let _e1536 = lsC;
let _e1537 = (*g);
lsC = mix(_e1536, _e1537, vec3((0.8f * _e1535)));
let _e1543 = given.uKind[3i];
let _e1547 = lsFall;
param_257 = 0f;
param_258 = _e1519;
param_259 = _e1506;
let _e1552 = lsS_f((&param_257), (&param_258), (&param_259));
param_260 = mix(vec3<f32>(0.3f, 0.3f, 0.3f), _e1543, vec3<f32>(0.8f, 0.8f, 0.8f));
param_261 = ((_e1535 * min(((0.35f + (0.65f * _e1512)) + (0.5f * _e1547)), 1f)) * (0.5f + (0.5f * _e1552)));
lsLay_f((&param_260), (&param_261));
} else {
let _e1556 = !(_e1370);
phi_2827_ = _e1556;
if _e1556 {
let _e1557 = o[0u];
phi_2827_ = (_e1557 > -0.9f);
}
let _e1560 = phi_2827_;
phi_2833_ = _e1560;
if _e1560 {
let _e1561 = o[0u];
phi_2833_ = (_e1561 < 0.25f);
}
let _e1564 = phi_2833_;
if _e1564 {
let _e1565 = o[0u];
o[0u] = (_e1565 + 0.28f);
let _e1568 = o;
param_262 = _e1568;
param_263 = vec4<f32>(0.04f, -0.1f, -0.02f, 0.3f);
param_264 = 0.024f;
param_265 = 0.014f;
let _e1569 = lsSeg_f((&param_262), (&param_263), (&param_264), (&param_265));
let _e1570 = o;
param_266 = _e1570;
param_267 = vec4<f32>(-0.02f, 0.3f, 0.03f, 0.55f);
param_268 = 0.014f;
param_269 = 0.004f;
let _e1571 = lsSeg_f((&param_266), (&param_267), (&param_268), (&param_269));
let _e1572 = o;
param_270 = _e1572;
param_271 = vec4<f32>(-0.01f, 0.25f, -0.22f, 0.4f);
param_272 = 0.01f;
param_273 = 0.003f;
let _e1573 = lsSeg_f((&param_270), (&param_271), (&param_272), (&param_273));
param_274 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_275 = ((0.85f * _e1448) * max(_e1569, max(_e1571, _e1573)));
lsLay_f((&param_274), (&param_275));
let _e1577 = o;
param_276 = (_e834 * 17f);
param_277 = (_e836 * 17f);
let _e1591 = lsN_f((&param_276), (&param_277));
param_278 = 1.25f;
param_279 = 0.75f;
param_280 = ((min(min(length(((_e1577 - vec2<f32>(0.02f, 0.58f)) * vec2<f32>(4.7619047f, 7.692308f))), length(((_e1577 - vec2<f32>(-0.22f, 0.4f)) * vec2<f32>(5.5555553f, 11.111111f)))), length(((_e1577 - vec2<f32>(0.15f, 0.38f)) * vec2<f32>(6.25f, 12.5f)))) + (0.5f * _e1591)) - 0.25f);
let _e1595 = lsS_f((&param_278), (&param_279), (&param_280));
let _e1596 = lsLeaf;
let _e1601 = given.uKind[4i];
let _e1603 = lsFall;
let _e1607 = lsSnow;
let _e1611 = lsFall;
param_281 = mix(mix(select(vec3<f32>(0.255f, 0.249f, 0.285f), vec3<f32>(0.1f, 0.3f, 0.18f), vec3(_e1596)), (_e1601 * _e1601), vec3((0.9f * _e1603))), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((0.7f * _e1607)));
param_282 = ((0.45f + (0.4f * _e1611)) * _e1595);
lsLay_f((&param_281), (&param_282));
let _e1615 = lsSnow;
if (_e1615 > 0f) {
let _e1617 = lsC;
let _e1618 = (*g);
let _e1619 = lsSnow;
param_283 = 0.2f;
param_284 = 0.8f;
param_285 = _e1595;
let _e1621 = lsS_f((&param_283), (&param_284), (&param_285));
let _e1623 = o[0u];
param_286 = (_e1623 * 20f);
param_287 = 3f;
let _e1625 = lsN_f((&param_286), (&param_287));
let _e1627 = o[1u];
let _e1630 = o[0u];
param_288 = 0f;
param_289 = 0.12f;
param_290 = ((((_e1625 * 0.2f) + _e1627) - 0.5f) + (_e1630 * 0.2f));
let _e1633 = lsS_f((&param_288), (&param_289), (&param_290));
lsC = mix(_e1617, _e1618, vec3((((_e1619 * 0.8f) * _e1621) * _e1633)));
}
param_291 = 2i;
param_292 = 0.3f;
let _e1637 = lsTint_f((&param_291), (&param_292));
let _e1640 = given.uKind[2i];
let _e1642 = lsFall;
param_293 = 0.5f;
let _e1647 = rot_f((&param_293));
let _e1648 = o;
param_294 = ((_e1647 * _e1648) * 30f);
param_295 = 0.75f;
param_296 = 0.42f;
let _e1651 = lsDab_f((&param_294), (&param_295), (&param_296));
param_297 = 1.6f;
let _e1652 = rot_f((&param_297));
let _e1653 = o;
param_298 = ((_e1652 * _e1653) * 36f);
param_299 = 0.6f;
param_300 = 0.4f;
let _e1656 = lsDab_f((&param_298), (&param_299), (&param_300));
param_301 = mix(_e1637, (_e1601 * _e1640), vec3((0.8f * _e1642)));
param_302 = ((_e1595 * 0.9f) * max(_e1651, _e1656));
lsLay_f((&param_301), (&param_302));
}
}
if ((_e1046 > 0.2f) && _e1234) {
phi_6277_ = -2i;
loop {
let _e1662 = phi_6277_;
if (_e1662 < 3i) {
let _e1667 = (floor((_e1046 * 18.181818f)) + f32(_e1662));
param_303 = (_e1667 + (_e1041 * 13f));
let _e1670 = hash11_f((&param_303));
param_304 = ((_e1667 * 3.1f) + _e1041);
let _e1673 = hash11_f((&param_304));
let _e1676 = ((_e1667 + 0.25f) + (0.5f * _e1670));
let _e1677 = (_e1676 * 0.055f);
let _e1682 = given.uTexture;
param_305 = 0.3f;
param_306 = 0.9f;
param_307 = _e1677;
let _e1686 = lsS_f((&param_305), (&param_306), (&param_307));
param_308 = 2.3f;
param_309 = 1.7f;
param_310 = _e1677;
let _e1688 = lsS_f((&param_308), (&param_309), (&param_310));
let _e1691 = ((_e836 + 1.02f) / max(((((0.18f + (0.34f * _e1673)) * (0.5f + (0.6f * _e1682))) * _e1686) * _e1688), 0.01f));
if (_e1691 < 1f) {
let _e1693 = lsLeaf;
if _e1693 {
let _e1694 = (*g);
let _e1698 = given.uKind[2i];
phi_6283_ = mix((_e1694 * 0.7f), (_e1698 * 0.6f), vec3<f32>(0.3f, 0.3f, 0.3f));
} else {
param_311 = 2i;
param_312 = 0.35f;
let _e1701 = lsTint_f((&param_311), (&param_312));
phi_6283_ = _e1701;
}
let _e1703 = phi_6283_;
param_313 = abs(((_e1046 - _e1677) - ((_e1691 * _e1691) * (((0.24f * _e1670) - 0.11f) + (0.035f * sin(((_e838 * 0.45f) + (_e1676 * 0.16499999f))))))));
param_314 = (0.0085f - (0.0075f * _e1691));
let _e1719 = lsLine_f((&param_313), (&param_314));
param_315 = _e1703;
param_316 = (_e1719 * ((0.3f + (0.45f * _e1673)) + (0.3f * _e1682)));
lsPut_f((&param_315), (&param_316));
}
continue;
} else {
break;
}
continuing {
phi_6277_ = (_e1662 + 1i);
}
}
}
if (_e836 > 0.3f) {
phi_6278_ = 0i;
loop {
let _e1728 = phi_6278_;
if (_e1728 < 4i) {
let _e1730 = f32(_e1728);
u_1 = (_e1292 - vec2<f32>((-1.5f + (0.13f * _e1730)), ((0.52f + (0.2f * fract((_e1730 * 0.37f)))) + (0.03f * _e1730))));
let _e1742 = u_1[0u];
let _e1744 = u_1[1u];
u_1[0u] = abs((_e1742 + (0.2f * _e1744)));
let _e1749 = given.uKeys;
let _e1752 = u_1[1u];
let _e1753 = u_1[0u];
let _e1756 = u_1[0u];
let _e1758 = u_1[0u];
let _e1762 = u_1[0u];
param_317 = abs(((_e1752 - (0.3f * _e1753)) + ((5f * _e1756) * _e1758)));
param_318 = max((0.009f - (0.18f * _e1762)), 0f);
let _e1766 = lsLine_f((&param_317), (&param_318));
let _e1768 = u_1[0u];
param_319 = vec3<f32>(0.085f, 0.083f, 0.095f);
param_320 = (((0.25f + (0.75f * _e1749)) * _e1766) * step(_e1768, 0.05f));
lsLay_f((&param_319), (&param_320));
continue;
} else {
break;
}
continuing {
phi_6278_ = (_e1728 + 1i);
}
}
}
let _e1773 = given.uHits;
let _e1774 = (1f - _e1773);
let _e1775 = (*s_2);
param_321 = (_e1775 * 18f);
let _e1777 = noise_f((&param_321));
if (_e1773 > 0.003f) {
phi_6279_ = 0i;
loop {
let _e1782 = phi_6279_;
if (_e1782 < 2i) {
let _e1784 = f32(_e1782);
let _e1785 = (0.035f * _e1784);
let _e1796 = (length((_e1292 - vec2<f32>(((0.5f * _e1784) - 1.3f), (-0.64f - (0.08f * _e1784))))) + ((0.1f * (_e1777 - 0.5f)) * (1.6f - _e1773)));
let _e1799 = given.uKind[4i];
param_322 = ((0.135f - _e1785) + (0.1f * _e1774));
param_323 = ((0.085f - _e1785) - (0.03f * _e1774));
param_324 = _e1796;
let _e1809 = lsS_f((&param_322), (&param_323), (&param_324));
param_325 = 0.6f;
param_326 = 0.05f;
param_327 = _e1796;
let _e1811 = lsS_f((&param_325), (&param_326), (&param_327));
param_328 = mix(vec3<f32>(0.085f, 0.083f, 0.095f), (_e1799 * 0.45f), vec3<f32>(0.45f, 0.45f, 0.45f));
param_329 = (sqrt(_e1773) * ((0.95f * _e1809) + (0.45f * _e1811)));
lsLay_f((&param_328), (&param_329));
continue;
} else {
break;
}
continuing {
phi_6279_ = (_e1782 + 1i);
}
}
}
let _e1817 = given.uCue;
if (_e1817 > 0.003f) {
let _e1819 = lsMid;
let _e1821 = ((_e834 - _e1819) + 2.1f);
let _e1822 = (_e1821 * 0.23809525f);
let _e1823 = lsLeaf;
let _e1829 = ((_e836 + select(0.5f, -0.5f, _e1823)) - (0.05f * sin((_e1821 * 1.1904763f))));
param_330 = (_e1821 * 1.4285715f);
param_331 = ((_e1829 * 57.894737f) + 5f);
let _e1834 = lsN_f((&param_330), (&param_331));
let _e1839 = ((1.15f - ((0.6f * _e1817) * _e1817)) - (0.06f * _e1834));
let _e1842 = given.uKind[1i];
param_332 = 0f;
param_333 = 0.5f;
param_334 = _e1817;
let _e1845 = lsS_f((&param_332), (&param_333), (&param_334));
let _e1847 = abs((_e1829 * 5.263158f));
param_335 = 1.05f;
param_336 = 0.9f;
param_337 = (_e1847 + (0.12f * _e1834));
let _e1850 = lsS_f((&param_335), (&param_336), (&param_337));
param_338 = 0f;
param_339 = 0.015f;
param_340 = (_e1822 - (0.02f * _e1834));
let _e1854 = lsS_f((&param_338), (&param_339), (&param_340));
param_341 = _e1839;
param_342 = (_e1839 - 0.012f);
param_343 = _e1822;
let _e1857 = lsS_f((&param_341), (&param_342), (&param_343));
param_344 = 0.6f;
param_345 = 1f;
param_346 = _e1847;
let _e1859 = lsS_f((&param_344), (&param_345), (&param_346));
param_347 = 0.25f;
param_348 = 0.5f;
param_349 = _e1834;
let _e1865 = lsS_f((&param_347), (&param_348), (&param_349));
param_350 = 0.3f;
param_351 = 0.9f;
param_352 = _e1822;
let _e1866 = lsS_f((&param_350), (&param_351), (&param_352));
param_353 = mix(vec3<f32>(0.13f, 0.14f, 0.17f), (_e1842 * 0.3f), vec3<f32>(0.25f, 0.25f, 0.25f));
param_354 = ((((((0.9f * _e1845) * _e1850) * _e1854) * _e1857) * ((0.4f + (0.35f * _e1859)) + (0.2f * _e1834))) * mix(1f, _e1865, _e1866));
lsLay_f((&param_353), (&param_354));
}
let _e1869 = lsSnow;
if (_e1869 > 0f) {
let _e1871 = lsC;
let _e1872 = lsSnow;
param_355 = vec2<f32>((_e1029 + (0.4f * sin((_e1030 + (_e838 * 0.2f))))), ((_e836 * 9f) + (_e838 * 0.22f)));
param_356 = 0.3f;
param_357 = 0.13f;
let _e1883 = lsDab_f((&param_355), (&param_356), (&param_357));
param_358 = vec2<f32>((((_e834 * 17f) + (0.5f * sin(((_e836 * 7f) - (_e838 * 0.15f))))) + 5f), ((_e836 * 17f) + (_e838 * 0.25f)));
param_359 = 0.35f;
param_360 = 0.13f;
let _e1896 = lsDab_f((&param_358), (&param_359), (&param_360));
lsC = mix(_e1871, vec3<f32>(0.95f, 0.95f, 0.95f), vec3(((_e1872 * 0.85f) * max(_e1883, (0.8f * _e1896)))));
}
let _e1902 = lsFall;
if (_e1902 > 0f) {
let _e1906 = given.uKind[4i];
let _e1909 = given.uKind[3i];
param_361 = (_e834 * 3f);
param_362 = (_e836 * 3f);
let _e1912 = lsN_f((&param_361), (&param_362));
let _e1915 = lsFall;
param_363 = 0.9f;
param_364 = 0.1f;
param_365 = _e836;
let _e1917 = lsS_f((&param_363), (&param_364), (&param_365));
param_366 = 0.6f;
let _e1919 = rot_f((&param_366));
param_367 = (_e1919 * vec2<f32>(((_e834 * 11f) + (_e838 * 0.08f)), ((_e836 * 15f) + (_e838 * 0.16f))));
param_368 = 0.16f;
param_369 = 0.2f;
let _e1928 = lsDab_f((&param_367), (&param_368), (&param_369));
param_370 = mix(_e1906, _e1909, vec3(_e1912));
param_371 = (((_e1915 * 0.75f) * _e1917) * _e1928);
lsPut_f((&param_370), (&param_371));
}
let _e1930 = (*s_2);
o = abs((_e1930 - vec2<f32>(2.2f, -0.72f)));
let _e1933 = lsC;
let _e1934 = o[0u];
let _e1935 = o[1u];
param_372 = (0.06f - max(_e1934, _e1935));
let _e1938 = lsIn_f((&param_372));
let _e1941 = mix(_e1933, vec3<f32>(0.66f, 0.12f, 0.08f), vec3((_e1938 * 0.9f)));
phi_6282_ = _e1941;
if (_e850 > 0f) {
let _e1943 = lsC;
let _e1945 = (*g);
let _e1949 = lsC;
let _e1951 = lsC[0u];
let _e1953 = lsC[1u];
let _e1955 = lsC[2u];
let _e1963 = given.uKind[0i];
let _e1971 = lsLeaf;
if _e1971 {
let _e1972 = (*s_2)[0u];
phi_6280_ = (0.5f + (_e1972 * 0.16666667f));
} else {
let _e1975 = (*s_2)[0u];
phi_6280_ = ((3.2f - _e1975) * 0.09803922f);
}
let _e1979 = phi_6280_;
param_373 = vec2<f32>(_e1979, (0.5f - (0.5f * _e836)));
let _e1983 = piece_f((&param_373));
m = _e1983;
let _e1985 = m[3u];
let _e1989 = _e1983.xyz;
let _e1995 = given.uKind[3i];
let _e2003 = given.uLevel;
phi_6282_ = mix(_e1941, ((((mix(vec3<f32>(0.035f, 0.045f, 0.085f), ((_e1963 * _e1963) * 0.22f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.9f + (0.2f * dot(_e847, vec3<f32>(0.33f, 0.33f, 0.33f))))) * (1f + (2.2f * _e1985))) + ((_e1989 * _e1989) * 0.1f)) + ((mix(vec3<f32>(0.86f, 0.74f, 0.5f), (_e1995 * (_e1949 / vec3(max(max(_e1951, max(_e1953, _e1955)), 0.02f)))), vec3<f32>(0.5f, 0.5f, 0.5f)) * pow(clamp((1f - (dot(_e1943, vec3<f32>(0.33f, 0.33f, 0.33f)) / max(dot(_e1945, vec3<f32>(0.33f, 0.33f, 0.33f)), 0.02f))), 0f, 1f), 1.2f)) * (0.75f + (0.3f * _e2003)))), vec3(_e850));
}
let _e2011 = phi_6282_;
return _e2011;
}
fn lsRoll_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, at: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, hy: ptr<function, f32>, rod: ptr<function, bool>, L: ptr<function, vec3<f32>>, key: ptr<function, f32>, tb: ptr<function, f32>) {
var o_1: vec2<f32>;
var d_2: vec2<f32>;
var n_1: vec3<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var phi_6297_: f32;
var phi_6298_: f32;
var phi_6301_: f32;
var phi_6303_: vec3<f32>;
var phi_6304_: vec3<f32>;
var phi_6305_: vec3<f32>;
let _e576 = (*ro);
let _e578 = (*at);
let _e579 = (_e576.xz - _e578);
o_1 = _e579;
let _e580 = (*rd);
let _e581 = _e580.xz;
d_2 = _e581;
let _e582 = dot(_e581, _e581);
let _e583 = dot(_e579, _e581);
let _e586 = (*r_1);
let _e587 = (*r_1);
let _e591 = ((_e583 * _e583) - (_e582 * (dot(_e579, _e579) - (_e586 * _e587))));
if (_e591 <= 0f) {
return;
}
let _e596 = ((-(_e583) - sqrt(_e591)) / _e582);
let _e598 = (*ro)[1u];
let _e600 = (*rd)[1u];
let _e602 = (_e598 + (_e600 * _e596));
let _e605 = given.uRes[1u];
let _e606 = (1.2f / _e605);
let _e607 = (*r_1);
let _e609 = o_1[0u];
let _e611 = d_2[1u];
let _e614 = o_1[1u];
let _e616 = d_2[0u];
let _e623 = (*hy);
let _e626 = (*hy);
let _e628 = (_e602 < -(_e626));
phi_6297_ = _e596;
if _e628 {
let _e629 = (*hy);
let _e631 = (*ro)[1u];
let _e633 = (*rd)[1u];
phi_6297_ = ((-(_e629) - _e631) / _e633);
}
let _e636 = phi_6297_;
let _e638 = o_1;
o_1 = (_e638 + (_e581 * _e636));
phi_6301_ = min((_e607 - (abs(((_e609 * _e611) - (_e614 * _e616))) / sqrt(_e582))), (_e623 - _e602));
if _e628 {
let _e640 = o_1[1u];
if (_e640 > 0f) {
let _e642 = o_1;
let _e644 = (*r_1);
phi_6298_ = (_e606 * step(length(_e642), _e644));
} else {
let _e647 = (*r_1);
let _e648 = o_1;
phi_6298_ = (_e647 - length(_e648));
}
let _e652 = phi_6298_;
phi_6301_ = _e652;
}
let _e654 = phi_6301_;
let _e655 = (*tb);
if ((_e636 > _e655) || (_e654 <= 0f)) {
return;
}
(*tb) = _e636;
if _e628 {
phi_6303_ = vec3<f32>(0f, -1f, 0f);
} else {
let _e659 = o_1[0u];
let _e660 = o_1[1u];
let _e662 = (*r_1);
phi_6303_ = (vec3<f32>(_e659, 0f, _e660) / vec3(_e662));
}
let _e666 = phi_6303_;
n_1 = _e666;
let _e667 = (*rod);
if !(_e667) {
if _e628 {
let _e669 = o_1;
let _e672 = o_1[1u];
let _e673 = o_1[0u];
param_374 = 0.1f;
param_375 = 0.4f;
param_376 = fract(((length(_e669) * 153.84615f) + (atan2(_e672, (_e673 + 0.000001f)) * 0.15915494f)));
let _e679 = lsS_f((&param_374), (&param_375), (&param_376));
phi_6304_ = (vec3<f32>(0.92f, 0.83f, 0.7f) * (0.75f + (0.25f * _e679)));
} else {
let _e684 = n_1[0u];
let _e685 = (*r_1);
let _e695 = n_1[0u];
let _e701 = (*hy);
param_377 = 0.034f;
param_378 = 0.03f;
param_379 = (_e701 - abs(_e602));
let _e704 = lsS_f((&param_377), (&param_378), (&param_379));
phi_6304_ = (vec3<f32>(0.86f, 0.81f, 0.72f) * ((1f + ((0.025f * sin((((_e684 * _e685) * 210f) + (3f * sin((_e602 * 17f)))))) * sin(((_e602 * 29f) + (_e695 * 5f))))) - (0.09f * _e704)));
}
let _e709 = phi_6304_;
phi_6305_ = _e709;
} else {
let _e710 = (*rd);
let _e713 = (*L);
phi_6305_ = (vec3<f32>(0.17f, 0.085f, 0.06f) + vec3((0.4f * pow(clamp(dot(reflect(normalize(_e710), _e666), _e713), 0f, 1f), 24f))));
}
let _e721 = phi_6305_;
let _e722 = lsSun;
let _e723 = (*key);
let _e725 = (*L);
let _e730 = (*L)[2u];
let _e733 = lsSky;
param_380 = -0.9f;
param_381 = 0.8f;
let _e735 = n_1[2u];
param_382 = _e735;
let _e736 = lsS_f((&param_380), (&param_381), (&param_382));
let _e740 = n_1[1u];
let _e748 = clamp((_e654 / _e606), 0f, 1f);
let _e750 = lsMul;
lsMul = (_e750 * (1f - _e748));
let _e752 = lsAdd;
lsAdd = mix(_e752, (_e721 * ((((_e722 * _e723) * clamp(dot(_e666, _e725), 0f, 1f)) / vec3(_e730)) + (_e733 * ((0.5f + (0.5f * _e736)) + clamp(-(_e740), 0f, 1f))))), vec3(_e748));
return;
}
fn lsHand_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var X: vec2<f32>;
var R: vec2<f32>;
var lean: vec2<f32>;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var L_1: vec3<f32>;
var tb_1: vec2<f32>;
var param_383: f32;
var q_2: vec3<f32>;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var s_3: vec2<f32>;
var con: vec2<f32>;
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var w_1: vec2<f32>;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var m_1: vec4<f32>;
var param_412: vec2<f32>;
var param_413: f32;
var param_414: f32;
var param_415: vec3<f32>;
var param_416: vec3<f32>;
var param_417: vec2<f32>;
var param_418: f32;
var param_419: f32;
var param_420: bool;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: f32;
var param_424: vec3<f32>;
var param_425: vec3<f32>;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: f32;
var param_429: bool;
var param_430: vec3<f32>;
var param_431: f32;
var param_432: f32;
var phi_6309_: f32;
var phi_6320_: f32;
var phi_6316_: f32;
var phi_6311_: f32;
var phi_6336_: f32;
var phi_6312_: i32;
var phi_6373_: f32;
var phi_6321_: f32;
var phi_6322_: vec2<f32>;
var phi_6327_: vec3<f32>;
var phi_6329_: vec3<f32>;
var phi_6348_: vec3<f32>;
var phi_6337_: f32;
var local_2: f32;
var phi_6361_: f32;
var phi_6345_: i32;
var local_3: f32;
var local_4: f32;
let _e620 = given.uOwn[7i];
phi_6320_ = 0.272f;
phi_6316_ = 0.235f;
if (_e620 != 0f) {
if (_e620 > 0f) {
phi_6309_ = (1f + (0.62f * _e620));
} else {
phi_6309_ = (1f + (0.45f * _e620));
}
let _e628 = phi_6309_;
let _e629 = (0.235f * _e628);
phi_6320_ = (_e629 + 0.037f);
phi_6316_ = _e629;
}
let _e632 = phi_6320_;
let _e634 = phi_6316_;
let _e637 = given.uRes[0u];
let _e641 = given.uRes[1u];
let _e642 = ((0.5f * _e637) / _e641);
let _e644 = given.uLoop;
let _e647 = (0.5f * cos((6.2831855f * _e644)));
let _e648 = (0.5f - _e647);
let _e651 = min(1f, (0.4f + (_e642 * 0.7f)));
let _e659 = ((vec2<f32>(-1f, 1f) * clamp((_e642 * 0.68f), 0.16f, 0.78f)) * (1f - (0.2f * max(_e620, 0f))));
X = _e659;
let _e665 = (sqrt((vec2<f32>(0.0011f, 0.0011f) + (vec2<f32>((_e647 + 0.5f), _e648) * 0.0095f))) * _e651);
R = _e665;
lean = vec2<f32>(0.62f, 0.785f);
let _e668 = given.uOwn[4i];
if (_e668 != 0f) {
let _e673 = (0.6687f - (select(0.42f, 0.6f, (_e668 > 0f)) * _e668));
lean = vec2<f32>(sin(_e673), cos(_e673));
}
let _e678 = lean[0u];
let _e680 = lean[1u];
let _e683 = (vec3<f32>(0f, _e678, -(_e680)) * 2.7f);
let _e684 = (vec3<f32>(0f, -0.02f, 0f) - _e683);
ro_1 = _e684;
let _e686 = (*p_5)[0u];
let _e688 = (*p_5)[1u];
let _e689 = lean[1u];
let _e691 = (*p_5)[1u];
let _e692 = lean[0u];
let _e695 = (vec3<f32>(_e686, (_e688 * _e689), (_e691 * _e692)) + _e683);
rd_1 = _e695;
L_1 = vec3<f32>(-0.6377197f, 0.43200368f, 0.6377197f);
let _e697 = ro_1[2u];
let _e700 = rd_1[2u];
let _e701 = (-(_e697) / _e700);
let _e704 = (_e684 + (_e695 * _e701)).xy;
tb_1 = _e704;
param_383 = 0.1f;
let _e705 = rot_f((&param_383));
let _e706 = ro_1;
let _e708 = (_e705 * _e706.xy);
ro_1[0u] = _e708.x;
ro_1[1u] = _e708.y;
let _e713 = rd_1;
let _e715 = (_e705 * _e713.xy);
rd_1[0u] = _e715.x;
rd_1[1u] = _e715.y;
let _e720 = L_1;
let _e722 = (_e705 * _e720.xy);
L_1[0u] = _e722.x;
L_1[1u] = _e722.y;
let _e727 = ro_1;
let _e728 = rd_1;
let _e730 = (_e727 + (_e728 * _e701));
q_2 = _e730;
let _e732 = tb_1[0u];
let _e734 = tb_1[1u];
let _e736 = (_e732 + (0.35f * _e734));
let _e738 = given.uLevel;
param_384 = -1.2f;
param_385 = -0.5f;
param_386 = _e736;
let _e741 = lsS_f((&param_384), (&param_385), (&param_386));
param_387 = 1f;
param_388 = 0.3f;
param_389 = _e736;
let _e743 = lsS_f((&param_387), (&param_388), (&param_389));
param_390 = 0.12f;
param_391 = 0f;
param_392 = abs((_e736 - 0.5f));
let _e747 = lsS_f((&param_390), (&param_391), (&param_392));
let _e751 = ((0.43f + (0.07f * _e738)) + (((0.38f * _e741) * _e743) * (1f - (0.4f * _e747))));
let _e754 = given.uOwn[5i];
let _e755 = (_e754 > 0f);
phi_6311_ = _e751;
if _e755 {
let _e756 = (_e704 - vec2<f32>(-0.25f, 0.12f));
let _e757 = dot(_e756, _e756);
phi_6311_ = mix(_e751, (((0.92f * exp((_e757 * -1.7f))) * (0.8f + (0.4f * _e738))) + 0.04f), _e754);
}
let _e768 = phi_6311_;
phi_6336_ = _e768;
phi_6312_ = 0i;
loop {
let _e770 = phi_6336_;
let _e772 = phi_6312_;
local_2 = _e770;
if (_e772 < 2i) {
let _e775 = X[_e772];
let _e777 = R[_e772];
let _e780 = (vec2<f32>(_e775, _e777) - _e730.xz);
let _e781 = L_1;
let _e782 = _e781.xz;
let _e785 = (dot(_e780, _e782) / dot(_e782, _e782));
let _e788 = (max((0.16f * _e785), 0f) + 0.004f);
phi_6373_ = _e770;
if (_e785 > 0f) {
let _e790 = R[_e772];
let _e792 = R[_e772];
let _e794 = L_1;
param_393 = (_e790 + _e788);
param_394 = (_e792 - _e788);
param_395 = length((_e780 - (_e794.xz * _e785)));
let _e799 = lsS_f((&param_393), (&param_394), (&param_395));
let _e803 = q_2[1u];
let _e804 = L_1[1u];
param_396 = (_e632 + _e788);
param_397 = (_e632 - _e788);
param_398 = abs((_e803 + (_e785 * _e804)));
let _e808 = lsS_f((&param_396), (&param_397), (&param_398));
phi_6373_ = (_e770 * (1f - (_e799 * _e808)));
}
let _e813 = phi_6373_;
local_3 = _e813;
continue;
} else {
break;
}
continuing {
let _e1058 = local_3;
phi_6336_ = _e1058;
phi_6312_ = (_e772 + 1i);
}
}
let _e816 = q_2[0u];
let _e821 = q_2[1u];
let _e823 = vec2<f32>(((_e816 / _e634) - (3.8f * _e648)), (_e821 / _e634));
s_3 = _e823;
let _e825 = s_3[1u];
let _e827 = (abs(_e825) - 1f);
let _e828 = q_2[0u];
let _e831 = X[1u];
if (abs(_e828) < (_e831 + 0.01f)) {
let _e834 = q_2[1u];
phi_6321_ = (abs(_e834) - _e632);
} else {
phi_6321_ = 1f;
}
let _e838 = phi_6321_;
let _e839 = (_e838 < 0f);
if _e839 {
phi_6322_ = (_e823 * vec2<f32>(60f, 130f));
} else {
phi_6322_ = (_e704 * vec2<f32>(2.2f, 46f));
}
let _e843 = phi_6322_;
let _e844 = q_2[0u];
con = (abs((vec2(_e844) - _e659)) / _e665);
param_399 = _e843;
let _e849 = noise_f((&param_399));
param_400 = (_e843 * vec2<f32>(3.1f, 3.3f));
let _e852 = noise_f((&param_400));
let _e854 = ((0.65f * _e849) + (0.35f * _e852));
lsPx = ((1.15f / _e641) / _e634);
lsMid = (-3.8f * _e648);
lsAt = _e823;
lsOn = (_e839 && (_e827 < 0f));
let _e862 = tb_1[1u];
param_401 = 0.004f;
param_402 = 0f;
param_403 = (0.155f - (abs((fract(((_e862 + 0.06f) * 3.2258065f)) - 0.5f)) * 0.31f));
let _e870 = lsS_f((&param_401), (&param_402), (&param_403));
let _e874 = q_2[0u];
let _e876 = X[1u];
let _e878 = q_2[1u];
let _e882 = max(max((abs(_e874) - _e876), (abs(_e878) - _e632)), 0f);
let _e887 = q_2[1u];
let _e891 = ((mix(vec3<f32>(0.69f, 0.685f, 0.665f), vec3<f32>(0.76f, 0.755f, 0.735f), vec3(_e854)) * (1f - (0.22f * _e870))) * (1f - ((0.35f * exp((_e882 * -55f))) * step(_e887, 0f))));
phi_6327_ = _e891;
if _e755 {
phi_6327_ = mix(_e891, (vec3<f32>(0.1f, 0.062f, 0.05f) * (0.75f + (0.5f * _e854))), vec3(_e754));
}
let _e898 = phi_6327_;
phi_6329_ = _e898;
if (_e754 < 0f) {
w_1 = (_e704 * vec2<f32>(15f, 90f));
let _e902 = w_1[0u];
let _e907 = w_1[1u];
let _e913 = w_1[0u];
let _e916 = w_1[1u];
param_404 = (floor(_e913) * 7.3f);
param_405 = floor(_e916);
let _e918 = lsN_f((&param_404), (&param_405));
let _e924 = given.uKind[1i];
param_406 = 0.43f;
param_407 = 0.49f;
param_408 = abs((fract(_e902) - 0.5f));
let _e929 = lsS_f((&param_406), (&param_407), (&param_408));
let _e936 = q_2[0u];
let _e938 = X[1u];
let _e940 = q_2[1u];
let _e944 = max(max((abs(_e936) - _e938), (abs(_e940) - _e632)), 0f);
let _e949 = q_2[1u];
phi_6329_ = mix(_e898, (((((((_e924 * _e924) * 0.8f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * ((0.75f + (0.25f * sin((_e907 * 3.1415927f)))) + (0.18f * (_e918 - 0.5f)))) * (1f - (0.25f * _e929))) * (0.9f + (0.2f * _e854))) * (1f - ((0.35f * exp((_e944 * -55f))) * step(_e949, 0f)))), vec3(-(_e754)));
}
let _e958 = phi_6329_;
let _e961 = given.uKind[1i];
let _e967 = given.uOwn[1i];
param_409 = (1f / _e641);
param_410 = (-1f / _e641);
param_411 = _e838;
let _e973 = lsS_f((&param_409), (&param_410), (&param_411));
let _e976 = lsOn;
phi_6348_ = mix(_e958, mix(vec3<f32>(0.67f, 0.68f, 0.59f), (((_e961 * _e961) * 0.6f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3((0.75f * abs(_e967)))), vec3(_e973));
if _e976 {
let _e978 = s_3[0u];
let _e981 = s_3[1u];
param_412 = vec2<f32>(((3.2f - _e978) * 0.09803922f), (0.5f - (0.5f * _e981)));
let _e985 = piece_f((&param_412));
m_1 = _e985;
let _e991 = m_1[3u];
let _e997 = m_1[3u];
phi_6348_ = ((vec3<f32>(0.955f, 0.92f, 0.84f) * (0.965f + (0.06f * _e854))) * mix(vec3<f32>(1f, 1f, 1f), (((_e985.xyz / vec3(max(_e991, 0.02f))) * 0.7f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.34f * _e997))));
}
let _e1003 = phi_6348_;
phi_6337_ = 1f;
if _e839 {
param_413 = abs(_e827);
param_414 = 0.004f;
let _e1005 = lsLine_f((&param_413), (&param_414));
let _e1009 = con[0u];
let _e1011 = con[1u];
phi_6337_ = ((1f - (0.5f * _e1005)) * (1f - (0.5f * exp((-3f * min(_e1009, _e1011))))));
}
let _e1019 = phi_6337_;
let _e1020 = lsSun;
let _e1022 = local_2;
let _e1024 = lsSky;
lsMul = (((_e1020 * _e1022) + _e1024) * _e1019);
phi_6361_ = _e701;
phi_6345_ = 0i;
loop {
let _e1028 = phi_6361_;
let _e1030 = phi_6345_;
if (_e1030 < 2i) {
let _e1033 = X[_e1030];
let _e1035 = R[_e1030];
let _e1037 = ro_1;
param_415 = _e1037;
let _e1038 = rd_1;
param_416 = _e1038;
param_417 = vec2<f32>(_e1033, _e1035);
let _e1039 = R[_e1030];
param_418 = _e1039;
param_419 = _e632;
param_420 = false;
let _e1040 = L_1;
param_421 = _e1040;
param_422 = _e768;
param_423 = _e1028;
lsRoll_f((&param_415), (&param_416), (&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422), (&param_423));
let _e1041 = param_423;
let _e1042 = X[_e1030];
let _e1043 = R[_e1030];
let _e1047 = ro_1;
param_424 = _e1047;
let _e1048 = rd_1;
param_425 = _e1048;
param_426 = vec2<f32>(_e1042, _e1043);
param_427 = (0.02f * _e651);
param_428 = (_e632 + 0.045f);
param_429 = true;
let _e1049 = L_1;
param_430 = _e1049;
param_431 = _e768;
param_432 = _e1041;
lsRoll_f((&param_424), (&param_425), (&param_426), (&param_427), (&param_428), (&param_429), (&param_430), (&param_431), (&param_432));
let _e1050 = param_432;
local_4 = _e1050;
continue;
} else {
break;
}
continuing {
let _e1070 = local_4;
phi_6361_ = _e1070;
phi_6345_ = (_e1030 + 1i);
}
}
return _e1003;
}
fn lsZig_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, W: ptr<function, f32>, at_1: ptr<function, vec3<f32>>) -> f32 {
var o_2: vec2<f32>;
var e_2: vec2<f32>;
var phi_6378_: f32;
var phi_6377_: i32;
var phi_6379_: f32;
var phi_4792_: bool;
var phi_6386_: f32;
var phi_6385_: f32;
var local_5: f32;
let _e561 = (*W);
let _e562 = (_e561 * 0.33333334f);
(*at_1) = vec3<f32>(-1f, 0f, 0f);
phi_6378_ = 100000f;
phi_6377_ = 0i;
loop {
let _e564 = phi_6378_;
let _e566 = phi_6377_;
local_5 = _e564;
if (_e566 < 6i) {
if ((_e566 & 1i) == 0i) {
let _e570 = lsZ;
phi_6379_ = -(_e570);
} else {
let _e572 = lsZ;
phi_6379_ = _e572;
}
let _e574 = phi_6379_;
let _e575 = (_e574 * _e562);
let _e576 = (*W);
let _e578 = f32(_e566);
let _e582 = (*ro_2);
o_2 = (vec2<f32>((-(_e576) + (_e562 * _e578)), _e575) - _e582.xz);
e_2 = vec2<f32>(_e562, (-2f * _e575));
let _e588 = (*rd_2)[0u];
let _e590 = e_2[1u];
let _e593 = (*rd_2)[2u];
let _e595 = e_2[0u];
let _e597 = ((_e588 * _e590) - (_e593 * _e595));
if (abs(_e597) < 0.00001f) {
phi_6385_ = _e564;
continue;
}
let _e601 = o_2[0u];
let _e602 = e_2[1u];
let _e605 = o_2[1u];
let _e606 = e_2[0u];
let _e609 = (((_e601 * _e602) - (_e605 * _e606)) / _e597);
let _e610 = o_2[0u];
let _e611 = (*rd_2)[2u];
let _e613 = o_2[1u];
let _e614 = (*rd_2)[0u];
let _e617 = (((_e610 * _e611) - (_e613 * _e614)) / _e597);
let _e619 = (*ro_2)[1u];
let _e621 = (*rd_2)[1u];
let _e624 = ((_e619 + (_e621 * _e609)) + 0.17f);
let _e633 = (((((_e609 > 0f) && (_e609 < _e564)) && (_e617 >= 0f)) && (_e617 <= 1f)) && (_e624 >= 0f));
phi_4792_ = _e633;
if _e633 {
let _e634 = lsHH;
phi_4792_ = (_e624 <= (2f * _e634));
}
let _e638 = phi_4792_;
phi_6386_ = _e564;
if _e638 {
(*at_1) = vec3<f32>(_e578, _e617, _e624);
phi_6386_ = _e609;
}
let _e641 = phi_6386_;
phi_6385_ = _e641;
continue;
} else {
break;
}
continuing {
let _e643 = phi_6385_;
phi_6378_ = _e643;
phi_6377_ = (_e566 + 1i);
}
}
let _e646 = local_5;
return _e646;
}
fn lsFold_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var lamp: vec3<f32>;
var param_433: f32;
var at_2: vec3<f32>;
var param_434: vec3<f32>;
var param_435: vec3<f32>;
var param_436: f32;
var param_437: vec3<f32>;
var q_3: vec3<f32>;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: vec3<f32>;
var param_447: vec3<f32>;
var param_448: f32;
var param_449: vec3<f32>;
var s_4: vec2<f32>;
var gq: vec2<f32>;
var param_450: vec2<f32>;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: vec2<f32>;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var m_2: vec4<f32>;
var param_458: vec2<f32>;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var phi_6395_: vec3<f32>;
var phi_6388_: vec3<f32>;
var phi_6402_: vec3<f32>;
var phi_6389_: vec3<f32>;
var phi_6413_: vec3<f32>;
var phi_6408_: vec3<f32>;
var phi_6390_: f32;
var phi_6398_: f32;
var phi_5467_: bool;
let _e602 = lsHH;
let _e605 = given.uRes[0u];
let _e609 = given.uRes[1u];
let _e614 = given.uOwn[7i];
let _e618 = (clamp(((0.435f * _e605) / _e609), 0.25f, 0.97f) * (1f - (0.42f * max(_e614, 0f))));
let _e619 = (_e618 * 0.33333334f);
let _e621 = given.uLevel;
let _e623 = (0.9f + (0.2f * _e621));
ro_3 = vec3<f32>(0f, 0.17f, 2.5f);
let _e625 = (*p_6)[0u];
let _e627 = (*p_6)[1u];
rd_3 = vec3<f32>(_e625, (_e627 - 0.06f), -2.5f);
let _e631 = given.uLoop;
let _e636 = vec3<f32>((-1f + (0.3f * sin((6.2831855f * _e631)))), 0.5f, 1.5f);
lamp = _e636;
let _e637 = lsSun;
let _e638 = (_e637 * vec3<f32>(0.94f, 0.9f, 0.8f));
let _e641 = given.uOwn[4i];
if (_e641 > 0f) {
param_433 = (0.66f * _e641);
let _e644 = rot_f((&param_433));
let _e645 = ro_3;
let _e650 = ((_e644 * _e645.xz) * (1f - (0.12f * _e641)));
ro_3[0u] = _e650.x;
ro_3[2u] = _e650.y;
let _e655 = rd_3;
let _e657 = (_e644 * _e655.xz);
rd_3[0u] = _e657.x;
rd_3[2u] = _e657.y;
}
let _e662 = ro_3;
param_434 = _e662;
let _e663 = rd_3;
param_435 = _e663;
param_436 = _e618;
let _e664 = lsZig_f((&param_434), (&param_435), (&param_436), (&param_437));
let _e665 = param_437;
at_2 = _e665;
let _e667 = at_2[0u];
let _e668 = (_e667 < 0f);
let _e669 = ro_3;
let _e670 = rd_3;
q_3 = (_e669 + (_e670 * 1.3f));
let _e674 = q_3[0u];
let _e676 = lamp[0u];
let _e680 = q_3[1u];
let _e689 = ((vec3<f32>(0.185f, 0.155f, 0.13f) * (0.4f + (2f * exp((-1.1f * length(vec3<f32>((_e674 - (_e676 * 0.6f)), (_e680 - 0.6f), 0.5f))))))) * _e623);
let _e692 = given.uOwn[5i];
let _e693 = (_e692 > 0f);
phi_6395_ = vec3<f32>(0.36f, 0.34f, 0.33f);
phi_6388_ = _e689;
if _e693 {
let _e694 = q_3;
phi_6395_ = (vec3<f32>(0.36f, 0.34f, 0.33f) + vec3((0.3f * _e692)));
phi_6388_ = mix(_e689, ((vec3<f32>(0.66f, 0.64f, 0.6f) * (0.8f + (0.3f * exp(-(length((_e694.xy - vec2<f32>(-0.8f, 0.5f)))))))) * (0.9f + (0.15f * _e621))), vec3(_e692));
}
let _e712 = phi_6395_;
let _e714 = phi_6388_;
let _e715 = (_e692 < 0f);
phi_6402_ = _e714;
if _e715 {
let _e718 = given.uKind[1i];
let _e722 = q_3[0u];
let _e723 = lamp[0u];
let _e726 = q_3[1u];
phi_6402_ = mix(_e714, (((((_e718 * _e718) * 0.75f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * (0.35f + (1.1f * exp((-1.1f * length(vec3<f32>((_e722 - (_e723 * 0.6f)), (_e726 - 0.6f), 0.5f))))))) * _e623), vec3(-(_e692)));
}
let _e740 = phi_6402_;
phi_6408_ = vec3<f32>();
phi_6390_ = _e664;
if _e668 {
let _e741 = q_3[1u];
if (_e741 > -0.17f) {
return _e740;
}
let _e743 = rd_3;
let _e745 = ro_3[1u];
let _e749 = rd_3[1u];
let _e752 = ro_3;
ro_3 = (_e752 + ((_e743 * (-0.17f - _e745)) / vec3(_e749)));
let _e755 = ro_3[0u];
let _e758 = ro_3[2u];
param_438 = (_e755 * 3f);
param_439 = (_e758 * 60f);
let _e760 = lsN_f((&param_438), (&param_439));
let _e764 = ro_3;
let _e767 = (_e636.xz * vec2<f32>(0.7f, 0.8f));
let _e775 = (((vec3<f32>(0.07f, 0.05f, 0.039f) * (0.7f + (0.6f * _e760))) * (1f + (2.6f * exp((-1.6f * length((_e764.xz - _e767))))))) * _e623);
phi_6389_ = _e775;
if _e693 {
let _e779 = ro_3;
phi_6389_ = mix(_e775, ((vec3<f32>(0.5f, 0.46f, 0.4f) * (0.82f + (0.2f * _e760))) * (0.75f + (0.35f * exp((-1.2f * length((_e779.xz - vec2<f32>(-0.6f, 0.6f)))))))), vec3(_e692));
}
let _e791 = phi_6389_;
phi_6413_ = _e791;
if _e715 {
let _e794 = given.uKind[1i];
let _e795 = mix(_e794, vec3<f32>(0.75f, 0.68f, 0.48f), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e797 = ro_3[0u];
let _e801 = ro_3[2u];
param_440 = 4f;
param_441 = 1f;
param_442 = (_e801 + 2f);
let _e803 = lsS_f((&param_440), (&param_441), (&param_442));
let _e808 = ro_3;
let _e817 = ro_3[0u];
param_443 = 0.012f;
param_444 = 0.008f;
param_445 = abs((abs(_e817) - 0.62f));
let _e821 = lsS_f((&param_443), (&param_444), (&param_445));
phi_6413_ = mix(_e791, ((((_e795 * _e795) * (0.8f + (((0.3f * sin((_e797 * 190f))) * _e803) * 0.3f))) * (0.3f + (0.9f * exp((-1.2f * length((_e808.xz - _e767))))))) * (1f - (0.7f * _e821))), vec3(-(_e692)));
}
let _e829 = phi_6413_;
let _e830 = rd_3[1u];
rd_3[1u] = -(_e830);
let _e835 = rd_3[0u];
rd_3[0u] = (_e835 + (0.02f * (_e760 - 0.5f)));
let _e837 = ro_3;
param_446 = _e837;
let _e838 = rd_3;
param_447 = _e838;
param_448 = _e618;
let _e839 = lsZig_f((&param_446), (&param_447), (&param_448), (&param_449));
let _e840 = param_449;
at_2 = _e840;
let _e841 = at_2[0u];
if (_e841 < 0f) {
return _e829;
}
phi_6408_ = _e829;
phi_6390_ = _e839;
}
let _e844 = phi_6408_;
let _e846 = phi_6390_;
let _e847 = ro_3;
let _e848 = rd_3;
let _e850 = (_e847 + (_e848 * _e846));
q_3 = _e850;
let _e851 = at_2[0u];
let _e857 = select(-1f, 1f, ((_e851 - (floor((_e851 / 2f)) * 2f)) < 0.5f));
let _e860 = lsZ;
let _e863 = normalize(vec3<f32>(((_e857 * -2f) * _e860), 0f, 1f));
let _e864 = (_e636 - _e850);
let _e865 = dot(_e864, _e864);
let _e868 = (_e864 / vec3(sqrt(_e865)));
let _e869 = at_2[0u];
let _e871 = at_2[1u];
let _e878 = at_2[2u];
let _e881 = vec2<f32>((((((_e869 + _e871) - 3f) * _e619) * 1.13f) / _e602), ((_e878 / _e602) - 1f));
s_4 = _e881;
let _e882 = (_e881 * vec2<f32>(3.846154f, 3.846154f));
gq = _e882;
let _e883 = floor(_e882);
lsPx = (1.1f / (_e609 * _e602));
param_450 = (_e883 + vec2<f32>(3f, 3f));
let _e887 = hash21_f((&param_450));
let _e888 = gq;
gq = (_e888 - _e883);
let _e894 = gq[0u];
let _e896 = gq[1u];
param_451 = 0.05f;
param_452 = 0.03f;
param_453 = min(_e894, _e896);
let _e898 = lsS_f((&param_451), (&param_452), (&param_453));
param_454 = (_e881 * 23f);
let _e903 = noise_f((&param_454));
param_455 = 0.55f;
param_456 = 0.95f;
param_457 = _e903;
let _e904 = lsS_f((&param_455), (&param_456), (&param_457));
let _e908 = q_3[0u];
let _e913 = s_4[1u];
param_458 = vec2<f32>((0.5f + ((0.5f * _e908) / _e618)), (0.5f - (0.5f * _e913)));
let _e917 = piece_f((&param_458));
m_2 = _e917;
let _e920 = m_2[3u];
let _e926 = m_2[3u];
let _e931 = rd_3;
let _e943 = pow(clamp(dot(reflect(normalize(_e931), normalize((_e863 + vec3<f32>(((0.1f * _e887) - 0.05f), (0.03f - (0.06f * _e887)), 0f)))), _e868), 0f, 1f), 5f);
let _e944 = at_2[1u];
let _e945 = at_2[1u];
let _e948 = (min(_e944, (1f - _e945)) * _e619);
let _e949 = at_2[2u];
let _e951 = at_2[2u];
let _e954 = at_2[0u];
let _e955 = at_2[1u];
let _e957 = at_2[0u];
let _e959 = at_2[1u];
let _e963 = min(min(_e949, ((2f * _e602) - _e951)), (min((_e954 + _e955), ((6f - _e957) - _e959)) * _e619));
param_459 = 0.01f;
param_460 = 0.0115f;
param_461 = _e963;
let _e964 = lsS_f((&param_459), (&param_460), (&param_461));
param_462 = 0.0115f;
param_463 = 0.013f;
param_464 = _e963;
let _e965 = lsS_f((&param_462), (&param_463), (&param_464));
param_465 = 0.0215f;
param_466 = 0.02f;
param_467 = _e963;
let _e967 = lsS_f((&param_465), (&param_466), (&param_467));
let _e968 = ((0.7f * _e965) * _e967);
let _e969 = (1f - _e968);
lsMul = (_e712 + (_e638 * ((((2f * _e623) * clamp(dot(_e863, _e868), 0f, 1f)) / (0.45f + (0.45f * _e865))) + (0.35f * _e943))));
let _e982 = at_2[1u];
if ((_e982 < 0.5f) == (_e857 > 0f)) {
phi_6398_ = (0.45f * exp((_e948 * -22f)));
} else {
phi_6398_ = (0.15f * exp((_e948 * -60f)));
}
let _e995 = phi_6398_;
param_468 = 0.0006f;
param_469 = 0.0022f;
param_470 = _e948;
let _e998 = lsS_f((&param_468), (&param_469), (&param_470));
let _e1002 = lsMul;
lsMul = (_e1002 * (((_e964 * _e969) * (1f - _e995)) * (0.4f + (0.6f * _e998))));
lsAdd = ((((vec3<f32>(0.03f, 0.024f, 0.022f) + (_e638 * (0.1f * _e943))) * (1f - _e964)) * _e969) + (vec3<f32>(0.2f, 0.1f, 0.06f) * _e968));
lsAt = _e881;
lsOn = !(_e668);
let _e1013 = lsOn;
phi_5467_ = _e1013;
if _e1013 {
let _e1014 = at_2[2u];
phi_5467_ = (_e963 < _e1014);
}
let _e1017 = phi_5467_;
if _e1017 {
let _e1018 = lsAdd;
lsAdd = mix(_e740, _e1018, vec3(clamp((_e963 * _e609), 0f, 1f)));
}
if _e668 {
let _e1023 = at_2[2u];
gq[0u] = (0.22f * exp((-3.4f * _e1023)));
let _e1027 = gq[0u];
let _e1029 = lsMul;
lsMul = (_e1029 * (0.85f * _e1027));
let _e1031 = lsAdd;
let _e1032 = gq[0u];
lsAdd = (_e844 + (_e1031 * _e1032));
}
return (mix(mix((vec3<f32>(0.72f, 0.59f, 0.36f) * (0.9f + (0.17f * _e887))), vec3<f32>(0.83f, 0.71f, 0.47f), vec3((0.5f * _e898))), vec3<f32>(0.42f, 0.24f, 0.14f), vec3((0.11f * _e904))) * mix(vec3<f32>(1f, 1f, 1f), (((_e917.xyz / vec3(max(_e920, 0.02f))) * 0.8f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((0.3f * _e926))));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_471: vec2<f32>;
var param_472: vec2<f32>;
var param_473: vec2<f32>;
var param_474: vec2<f32>;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var param_477: vec2<f32>;
var param_478: vec2<f32>;
var param_479: vec3<f32>;
var phi_6418_: f32;
var phi_6419_: vec3<f32>;
var phi_6421_: vec3<f32>;
var phi_6422_: vec3<f32>;
let _e566 = given.uVar;
lsLeaf = (_e566 > 0.5f);
let _e570 = given.uOwn[2i];
lsSnow = max(_e570, 0f);
lsFall = max(-(_e570), 0f);
let _e576 = given.uOwn[6i];
lsWet = max(_e576, 0f);
lsPen = max(-(_e576), 0f);
let _e582 = given.uOwn[4i];
lsZ = (0.27f + (select(0.22f, 0.17f, (_e582 > 0f)) * _e582));
let _e589 = given.uOwn[7i];
lsHH = (0.32f * (1f + (select(0.42f, 0.2f, (_e589 > 0f)) * _e589)));
let _e595 = lsLeaf;
if _e595 {
phi_6418_ = 0f;
} else {
let _e598 = given.uOwn[5i];
phi_6418_ = _e598;
}
let _e600 = phi_6418_;
lsSky = (vec3<f32>(0.2f, 0.215f, 0.235f) * (1f - (0.75f * max(_e600, 0f))));
let _e606 = given.uMic;
lsSun = vec3<f32>(1.06f, (1f - (0.04f * _e606)), (0.92f - (0.1f * _e606)));
let _e612 = lsLeaf;
if _e612 {
let _e613 = (*p_7);
param_471 = _e613;
let _e614 = lsFold_f((&param_471));
phi_6419_ = _e614;
} else {
let _e615 = (*p_7);
param_472 = _e615;
let _e616 = lsHand_f((&param_472));
phi_6419_ = _e616;
}
let _e618 = phi_6419_;
let _e619 = lsOn;
let _e620 = lsWet;
if (_e619 && (_e620 > 0f)) {
let _e623 = lsWet;
let _e624 = lsAt;
param_473 = ((_e624 * 5f) + vec2<f32>(3f, 3f));
let _e627 = noise_f((&param_473));
let _e628 = lsAt;
param_474 = ((_e628 * 5f) + vec2<f32>(41f, 41f));
let _e631 = noise_f((&param_474));
let _e635 = lsAt;
param_475 = (_e635 * 17f);
let _e637 = noise_f((&param_475));
let _e638 = lsAt;
param_476 = ((_e638 * 17f) + vec2<f32>(9f, 9f));
let _e641 = noise_f((&param_476));
let _e647 = lsAt;
lsAt = (_e647 + ((((vec2<f32>(_e627, _e631) - vec2<f32>(0.5f, 0.5f)) * 0.06f) + ((vec2<f32>(_e637, _e641) - vec2<f32>(0.5f, 0.5f)) * 0.03f)) * _e623));
let _e649 = lsWet;
let _e651 = lsAt;
param_477 = ((_e651 * 1.7f) + vec2<f32>(13f, 13f));
let _e654 = noise_f((&param_477));
let _e657 = lsPx;
lsPx = (_e657 * (1f + ((18f * _e649) * _e654)));
}
let _e659 = lsOn;
phi_6421_ = _e618;
if _e659 {
let _e660 = lsAt;
param_478 = _e660;
param_479 = _e618;
let _e661 = lsPaint_f((&param_478), (&param_479));
phi_6421_ = _e661;
}
let _e663 = phi_6421_;
let _e664 = lsMul;
let _e666 = lsAdd;
let _e669 = given.uTone;
let _e672 = (((_e663 * _e664) + _e666) * (0.94f + (0.12f * _e669)));
let _e673 = lsLeaf;
if _e673 {
phi_6422_ = (vec3<f32>(1.25f, 1.25f, 1.25f) - (exp(-(_e672)) * 1.25f));
} else {
phi_6422_ = _e672;
}
let _e679 = phi_6422_;
return _e679;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_480: f32;
var phi_6423_: f32;
let _e559 = given.uStand[0u];
param_480 = _e559;
let _e560 = rot_f((&param_480));
let _e561 = (*p_8);
(*p_8) = (_e560 * _e561);
let _e565 = given.uBend[0u];
if (_e565 > 1.5f) {
let _e567 = (6.2831855f / _e565);
let _e568 = (*p_8);
let _e569 = length(_e568);
if (_e569 > 0.00001f) {
let _e572 = (*p_8)[1u];
let _e574 = (*p_8)[0u];
phi_6423_ = atan2(_e572, _e574);
} else {
phi_6423_ = 0f;
}
let _e577 = phi_6423_;
let _e584 = abs(((_e577 - (floor((_e577 / _e567)) * _e567)) - (3.1415927f / _e565)));
(*p_8) = (vec2<f32>(cos(_e584), sin(_e584)) * _e569);
}
let _e591 = given.uBend[1u];
let _e593 = (*p_8);
let _e594 = (*p_8);
let _e599 = (*p_8);
(*p_8) = (_e599 * max(0.2f, (1f + ((0.55f * _e591) * dot(_e593, _e594)))));
let _e603 = given.uBend[2u];
let _e606 = (*p_8)[1u];
let _e609 = given.uTime;
let _e613 = (*p_8)[1u];
let _e621 = (*p_8)[0u];
let _e626 = (*p_8)[0u];
let _e635 = (*p_8);
(*p_8) = (_e635 + (vec2<f32>((sin(((_e606 * 9f) + (_e609 * 0.53f))) + (0.6f * sin(((_e613 * 21f) - (_e609 * 0.71f))))), (sin(((_e621 * 8f) - (_e609 * 0.47f))) + (0.6f * sin(((_e626 * 19f) + (_e609 * 0.67f)))))) * (0.02f * _e603)));
let _e637 = (*p_8);
let _e640 = given.uStand[3u];
let _e644 = given.uStand;
return ((_e637 / vec2(_e640)) + _e644.yz);
}
fn main_1() {
var param_481: vec2<f32>;
var param_482: vec2<f32>;
var param_483: vec3<f32>;
var param_484: vec2<f32>;
var param_485: vec3<f32>;
var param_486: f32;
var param_487: vec3<f32>;
var param_488: vec2<f32>;
var phi_6244_: vec2<f32>;
var phi_6245_: vec3<f32>;
lsMul = vec3<f32>(1f, 1f, 1f);
lsAdd = vec3<f32>(0f, 0f, 0f);
lsOn = false;
lsMid = 0f;
lsBody = 0f;
let _e564 = gl_FragCoord_1[0u];
let _e567 = given.uRes[1u];
let _e569 = gl_FragCoord_1[1u];
let _e571 = gl_FragCoord_1;
let _e576 = vec4<f32>(_e564, (_e567 - _e569), _e571.z, _e571.w).xy;
let _e578 = given.uRes;
let _e582 = ((_e576 - (_e578 * 0.5f)) / vec2(_e567));
let _e584 = given.uSize;
let _e587 = (_e582 / vec2((0.5f + _e584)));
let _e589 = given.uWorld;
let _e590 = (_e589 > 0.5f);
phi_6244_ = _e587;
if _e590 {
param_481 = _e587;
let _e591 = worldStand_f((&param_481));
phi_6244_ = _e591;
}
let _e593 = phi_6244_;
param_482 = _e593;
let _e594 = render_f((&param_482));
let _e595 = max(_e594, vec3<f32>(0f, 0f, 0f));
phi_6245_ = _e595;
if _e590 {
param_483 = _e595;
param_484 = _e582;
let _e596 = worldColour_f((&param_483), (&param_484));
phi_6245_ = _e596;
}
let _e598 = phi_6245_;
param_485 = _e598;
let _e600 = given.uHue;
param_486 = _e600;
let _e601 = hueShift_f((&param_485), (&param_486));
param_487 = _e601;
let _e602 = grade_f((&param_487));
let _e604 = given.uTime;
param_488 = (_e576 + vec2((fract(_e604) * 91.7f)));
let _e609 = hash21_f((&param_488));
let _e614 = clamp((_e602 + vec3(((_e609 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e614.x, _e614.y, _e614.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
