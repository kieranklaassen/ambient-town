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
var<private> clCam: f32;
var<private> clMid: vec2<f32>;
var<private> clRad: vec2<f32>;
var<private> clFill: vec3<f32>;
var<private> clShift: f32;
var<private> clMost: f32;
var<private> clChurn: vec2<f32>;
var<private> clBody: vec4<f32>;
var<private> clHead: vec4<f32>;
var<private> clJoin: f32;
var<private> clLimb: vec4<f32>;
var<private> clThick: f32;
var<private> clPx: f32;
var<private> clCover: f32;
var<private> clBest: f32;
var<private> clB: vec2<f32>;
var<private> clDeepOf: f32;
var<private> clRn: vec3<f32>;
var<private> clSize: f32;
var<private> clDim: f32;
var<private> clTall: f32;
var<private> clD: f32;
var<private> clW: vec2<f32>;
var<private> clHere: f32;
var<private> clNudge: vec2<f32>;
var<private> clInner: f32;
var<private> clDark: vec3<f32>;
var<private> clLit: vec3<f32>;
var<private> clYoung: f32;
var<private> clSleek: f32;
var<private> clWave: f32;
var<private> clHor: f32;
var<private> clNight: f32;
var<private> clGold: f32;
var<private> clClear: f32;
var<private> clLow: vec3<f32>;
var<private> clSun: vec3<f32>;
var<private> clFog: f32;
var<private> clShadow: vec3<f32>;
var<private> clN: array<f32, 7>;
var<private> clBare: f32;
var<private> clIce: f32;
var<private> clMany: f32;
var<private> clHitAt: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e529 = (*p);
(*p) = fract((_e529 * vec2<f32>(105.354f, 406.228f)));
let _e532 = (*p);
let _e533 = (*p);
let _e536 = (*p);
(*p) = (_e536 + vec2(dot(_e532, (_e533 + vec2<f32>(47.04f, 47.04f)))));
let _e540 = (*p)[0u];
let _e542 = (*p)[1u];
return fract((_e540 * _e542));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e529 = (*c);
let _e537 = (*c)[2u];
let _e541 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e529.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e541)) * _e537);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e531 = (*c_1);
let _e536 = (*c_1);
let _e542 = (*c_1)[2u];
let _e544 = (*c_1)[1u];
let _e547 = mix(vec4<f32>(_e531.z, _e531.y, -1f, 0.6666667f), vec4<f32>(_e536.y, _e536.z, 0f, -0.33333334f), vec4(step(_e542, _e544)));
q = _e547;
let _e550 = (*c_1)[0u];
let _e555 = (*c_1)[0u];
let _e560 = q[0u];
let _e561 = (*c_1)[0u];
r = mix(vec4<f32>(_e547.x, _e547.y, _e547.w, _e550), vec4<f32>(_e555, _e547.y, _e547.z, _e547.x), vec4(step(_e560, _e561)));
let _e566 = r[0u];
let _e568 = r[3u];
let _e570 = r[1u];
let _e572 = (_e566 - min(_e568, _e570));
let _e574 = r[2u];
let _e575 = r[3u];
let _e576 = r[1u];
let _e583 = r[0u];
let _e586 = r[0u];
return vec3<f32>(abs((_e574 + ((_e575 - _e576) / ((6f * _e572) + 0.000001f)))), (_e572 / (_e583 + 0.000001f)), _e586);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6107_: bool;
let _e533 = given.uCalm;
let _e534 = (_e533 <= 0f);
phi_6107_ = _e534;
if _e534 {
let _e536 = given.uPull;
phi_6107_ = (_e536 <= 0f);
}
let _e539 = phi_6107_;
if _e539 {
let _e540 = (*c_2);
return _e540;
}
let _e541 = (*c_2);
param = _e541;
let _e542 = gradeToHsv_f((&param));
h = _e542;
let _e544 = given.uArcMid;
let _e546 = given.uArcWide;
let _e548 = h[0u];
let _e556 = h[1u];
let _e559 = h[2u];
param_1 = vec3<f32>(fract((_e544 + (_e546 * sin((6.2831855f * (_e548 - 0.32f)))))), (_e556 * 0.9f), _e559);
let _e561 = gradeToRgb_f((&param_1));
let _e562 = (*c_2);
let _e564 = given.uPull;
(*c_2) = mix(_e562, _e561, vec3(_e564));
let _e567 = (*c_2);
let _e569 = (*c_2);
(*c_2) = mix(_e569, vec3(dot(_e567, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e533));
let _e573 = min(_e533, 0.5f);
let _e574 = (*c_2);
return ((_e574 * (1f - (0.2f * _e573))) + vec3((0.024f * _e573)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e530 = (*turn);
let _e531 = (_e530 * 6.2831855f);
let _e532 = cos(_e531);
let _e533 = (*c_3);
let _e535 = (*c_3);
let _e540 = (*c_3);
return (((_e533 * _e532) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e535) * sin(_e531))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e540)) * (1f - _e532)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e529 = (*c_4);
return dot(_e529, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6405_: f32;
var phi_6406_: vec3<f32>;
var phi_6407_: f32;
let _e533 = (*c_5);
let _e537 = given.uTouch[0u];
(*c_5) = (min(_e533, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e537)));
let _e541 = (*c_5);
let _e544 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e541, vec3((1f + (select(1.1f, 0.7f, (_e544 < 0f)) * _e544)))), vec3<f32>(0f, 0f, 0f));
let _e552 = (*c_5);
param_2 = _e552;
let _e553 = worldLight_f((&param_2));
let _e556 = given.uTouch[3u];
phi_6405_ = _e553;
if (_e556 > 0f) {
let _e558 = (*c_5);
(*c_5) = max((_e558 + vec3((_e556 * (1f - (2f * min(_e553, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e566 = (*c_5);
param_3 = _e566;
let _e567 = worldLight_f((&param_3));
phi_6405_ = _e567;
}
let _e569 = phi_6405_;
let _e571 = given.uToned;
if (_e571 > 0f) {
let _e573 = clamp(_e569, 0f, 1f);
if (_e573 < 0.5f) {
let _e577 = given.uTones[0i];
let _e580 = given.uTones[1i];
phi_6406_ = mix(_e577, _e580, vec3(smoothstep(0f, 0.5f, _e573)));
} else {
let _e586 = given.uTones[1i];
let _e589 = given.uTones[2i];
phi_6406_ = mix(_e586, _e589, vec3(smoothstep(0.5f, 1f, _e573)));
}
let _e594 = phi_6406_;
let _e595 = (*c_5);
(*c_5) = mix(_e595, _e594, vec3(_e571));
}
let _e598 = (*c_5);
param_4 = _e598;
let _e599 = worldLight_f((&param_4));
let _e601 = (*c_5);
let _e604 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e599), _e601, vec3((1f + (select(1.2f, 1f, (_e604 < 0f)) * _e604)))), vec3<f32>(0f, 0f, 0f));
let _e614 = given.uMist[3u];
if (_e614 > 0f) {
let _e617 = (*p_1)[1u];
let _e619 = clamp((0.5f + _e617), 0f, 1f);
let _e621 = given.uMistFrom;
if (_e621 < 0f) {
phi_6407_ = mix(1f, (1f - _e619), -(_e621));
} else {
phi_6407_ = mix(1f, _e619, _e621);
}
let _e628 = phi_6407_;
let _e629 = (*c_5);
let _e631 = given.uMist;
(*c_5) = mix(_e629, _e631.xyz, vec3(clamp((_e614 * mix(1f, (1.4f * _e628), abs(_e621))), 0f, 1f)));
}
let _e640 = (*c_5);
let _e642 = given.uEdge;
let _e643 = (*p_1);
return (_e640 * (1f - (_e642 * smoothstep(0.3f, 1.05f, length((_e643 * vec2<f32>(0.8f, 1.1f)))))));
}
fn clVolAt_f(k: ptr<function, f32>) -> f32 {
var v: array<f32, 5>;
let _e531 = given.uDrone;
let _e533 = given.uPad;
let _e535 = given.uTexture;
let _e537 = given.uPhrase;
let _e539 = given.uHits;
v = array<f32, 5>(_e531, _e533, _e535, _e537, _e539);
let _e541 = (*k);
let _e542 = i32(_e541);
let _e544 = v[_e542];
let _e548 = v[min((_e542 + 1i), 4i)];
let _e549 = (*k);
return mix(_e544, _e548, fract(_e549));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e529 = (*k_1);
(*k_1) = clamp(_e529, 0f, 4f);
let _e531 = (*k_1);
let _e533 = i32(floor(_e531));
let _e536 = given.uKind[_e533];
let _e541 = given.uKind[min((_e533 + 1i), 4i)];
let _e542 = (*k_1);
return mix(_e536, _e541, vec3(fract(_e542)));
}
fn clS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e531 = (*x);
let _e532 = (*a);
let _e534 = (*b);
let _e535 = (*a);
(*x) = clamp(((_e531 - _e532) / (_e534 - _e535)), 0f, 1f);
let _e539 = (*x);
let _e540 = (*x);
let _e542 = (*x);
return ((_e539 * _e540) * (3f - (2f * _e542)));
}
fn clWings_f(q_1: ptr<function, vec2<f32>>, beat: ptr<function, f32>, px: ptr<function, f32>, wing: ptr<function, f32>, trail: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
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
let _e549 = (*q_1)[1u];
let _e551 = (*beat);
let _e554 = (abs(_e549) / (0.72f + (0.28f * _e551)));
let _e555 = clamp(_e554, 0f, 1f);
let _e556 = clYoung;
let _e559 = clSleek;
let _e569 = ((((0.44f + (0.12f * _e556)) - (0.1f * _e559)) * sqrt((1f - ((_e555 * _e555) * 0.92f)))) * (1f - (0.28f * _e555)));
let _e574 = ((0.2f + (0.12f * _e555)) - ((0.5f * _e555) * _e555));
let _e576 = (*q_1)[0u];
let _e578 = (0.5f * _e569);
let _e584 = max((abs(((_e576 - _e574) + _e578)) - _e578), ((_e554 - 1f) * 0.6f));
let _e585 = (*q_1);
let _e589 = ((length((_e585 * vec2<f32>(2.7777777f, 8.333334f))) - 1f) * 0.12f);
let _e590 = (*px);
let _e592 = max(0.028f, (0.55f * _e590));
let _e593 = (*q_1)[1u];
let _e595 = (*q_1)[0u];
let _e601 = (*q_1)[0u];
let _e605 = (*px);
let _e607 = (*px);
param_5 = _e607;
param_6 = -(_e605);
param_7 = _e584;
let _e608 = clS_f((&param_5), (&param_6), (&param_7));
let _e609 = (*px);
param_8 = -0.01f;
param_9 = (0.03f + _e609);
param_10 = _e589;
let _e611 = clS_f((&param_8), (&param_9), (&param_10));
(*wing) = (_e608 * _e611);
let _e613 = (*q_1)[0u];
param_11 = 0.55f;
param_12 = 1f;
param_13 = _e554;
let _e617 = clS_f((&param_11), (&param_12), (&param_13));
(*trail) = (((_e574 - _e613) / max(_e569, 0.05f)) + (0.45f * _e617));
let _e620 = (*px);
let _e623 = (*px);
param_14 = _e623;
param_15 = -(_e620);
param_16 = min(_e584, _e589);
let _e624 = clS_f((&param_14), (&param_15), (&param_16));
let _e625 = (*px);
let _e627 = (*px);
param_17 = (_e592 + _e625);
param_18 = (_e592 - _e627);
param_19 = max((abs(_e593) - (0.02f * clamp(((_e595 * 9f) - 8f), 0f, 1f))), (abs(_e601) - 0.97f));
let _e629 = clS_f((&param_17), (&param_18), (&param_19));
return max(_e624, (_e629 * min(1f, ((0.03f / _e592) + 0.15f))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e529 = (*x_1);
let _e531 = (clamp(_e529, 0f, 1f) * 15f);
let _e533 = i32(floor(_e531));
let _e536 = given.uBands[_e533];
let _e541 = given.uBands[min((_e533 + 1i), 15i)];
return mix(_e536, _e541, fract(_e531));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e529 = (*a_1);
let _e530 = cos(_e529);
let _e531 = (*a_1);
let _e532 = sin(_e531);
return mat2x2<f32>(vec2<f32>(_e530, -(_e532)), vec2<f32>(_e532, _e530));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e529 = (*n);
return fract((sin((_e529 * 127.1f)) * 43758.547f));
}
fn clFlight_f(w: ptr<function, vec2<f32>>, of_: ptr<function, vec2<f32>>) -> vec4<f32> {
var c_6: vec2<f32>;
var got: vec4<f32>;
var param_20: f32;
var param_21: vec2<f32>;
var rn: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var phi_6351_: f32;
var phi_6332_: f32;
var phi_6328_: f32;
var phi_6329_: i32;
var phi_6345_: f32;
var phi_6344_: f32;
var phi_6333_: i32;
var phi_6335_: f32;
var phi_6336_: f32;
var phi_6337_: f32;
var phi_6353_: f32;
var phi_6372_: f32;
var local: f32;
var local_1: f32;
let _e540 = (*w);
let _e541 = dot(_e540, vec2<f32>(-0.9f, 0.436f));
let _e542 = (*w);
let _e547 = (dot(_e542, vec2<f32>(-0.436f, -0.9f)) - (0.1f * sin((_e541 * 1.3f))));
let _e550 = given.uOwn[6i];
let _e551 = (_e550 < 0f);
phi_6351_ = 1f;
phi_6332_ = _e541;
phi_6328_ = _e547;
if _e551 {
let _e552 = (*w);
let _e554 = ((_e552 - vec2<f32>(0.1f, 1.2f)) * vec2<f32>(1f, -1f));
c_6 = _e554;
let _e555 = length(_e554);
let _e561 = max(-(_e550), 0f);
let _e564 = c_6[0u];
let _e566 = c_6[1u];
phi_6351_ = (max(_e555, 0.1f) * 1.7452006f);
phi_6332_ = mix(_e541, (0.573f * atan2(_e564, _e566)), _e561);
phi_6328_ = mix(_e547, (_e555 - 1.6730001f), _e561);
}
let _e571 = phi_6351_;
let _e573 = phi_6332_;
let _e575 = phi_6328_;
got = vec4<f32>(9f, 9f, 0f, 0f);
(*of_) = vec2<f32>(0f, 0f);
phi_6329_ = -1i;
phi_6345_ = 1.6f;
loop {
let _e579 = phi_6329_;
let _e581 = phi_6345_;
if (_e579 <= 1i) {
if (abs((_e575 + 1.1f)) > 0.8f) {
break;
}
let _e587 = (floor((_e575 * 6.6666665f)) + f32(_e579));
param_20 = ((_e587 * 0.71f) + 0.13f);
let _e590 = hash11_f((&param_20));
let _e592 = ((_e587 + 0.5f) * 0.15f);
let _e593 = (_e592 + 1.1f);
let _e597 = max(-(_e550), 0f);
let _e600 = max(_e550, 0f);
let _e606 = given.uLevel;
let _e611 = clMany;
let _e614 = given.uKeys;
let _e619 = given.uTravel;
let _e632 = (((_e573 - (_e619 * (0.024f + (0.012f * mix(_e590, 0.5f, _e600))))) + ((_e590 * 9f) * (1f - _e600))) + ((1.15f * abs(_e593)) * _e600));
phi_6344_ = _e581;
phi_6333_ = 0i;
loop {
let _e637 = phi_6344_;
let _e639 = phi_6333_;
local = _e637;
if (_e639 < 2i) {
let _e642 = (floor(((_e632 * 3.3333333f) - 0.5f)) + f32(_e639));
if (_e550 < -0.5f) {
phi_6335_ = (_e642 - (floor((_e642 / 12f)) * 12f));
} else {
phi_6335_ = _e642;
}
let _e649 = phi_6335_;
param_21 = vec2<f32>((_e649 + 5f), (_e587 + 71f));
let _e653 = hash21_f((&param_21));
phi_6337_ = _e653;
if (_e550 > 0f) {
if ((_e642 - (floor((_e642 / 3f)) * 3f)) < 1f) {
phi_6336_ = (0.04f + (0.1f * fract((_e653 * 7f))));
} else {
phi_6336_ = 2f;
}
let _e665 = phi_6336_;
phi_6337_ = mix(_e653, _e665, _e600);
}
let _e668 = phi_6337_;
rn = fract((vec2<f32>(137.3f, 517.9f) * _e668));
param_22 = 0f;
param_23 = 0.04f;
param_24 = ((exp((((-1.1f - _e592) * _e593) * ((9f + (13f * _e597)) - (5.5f * _e600)))) * ((((0.85f + (0.2f * _e606)) + (0.9f * _e597)) * _e611) + (0.3f * _e614))) - _e668);
let _e672 = clS_f((&param_22), (&param_23), (&param_24));
let _e675 = rn[0u];
let _e686 = rn[1u];
let _e694 = rn[1u];
let _e702 = (vec2<f32>((_e632 - (((_e642 + 0.5f) + (((_e675 - 0.5f) * 0.5f) * (1f - (0.8f * _e600)))) * 0.3f)), ((_e575 - _e592) - (((_e686 - 0.5f) * 0.08f) * (1f - (0.6f * _e600))))) / vec2(((0.064f * (0.85f + (0.3f * _e694))) * (0.5f + (0.5f * _e672)))));
let _e706 = (dot(_e702, _e702) + (9f * step(_e672, 0.01f)));
phi_6372_ = _e637;
if (_e706 < _e637) {
if _e551 {
phi_6353_ = mix(1f, _e571, _e597);
} else {
phi_6353_ = 1f;
}
let _e710 = phi_6353_;
let _e712 = (_e702 * vec2<f32>(_e710, 1f));
let _e713 = rn[0u];
got = vec4<f32>(_e712.x, _e712.y, _e713, clamp((_e672 * 12f), 0f, 1f));
let _e719 = rn[1u];
let _e720 = (_e587 + 10f);
(*of_) = vec2<f32>(_e719, (_e720 - (floor((_e720 / 5f)) * 5f)));
phi_6372_ = _e706;
}
let _e727 = phi_6372_;
local_1 = _e727;
continue;
} else {
break;
}
continuing {
let _e773 = local_1;
phi_6344_ = _e773;
phi_6333_ = (_e639 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6329_ = (_e579 + 1i);
let _e770 = local;
phi_6345_ = _e770;
}
}
let _e731 = got[2u];
let _e735 = given.uCue;
param_25 = ((0.35f * (_e731 - 0.5f)) - ((2.8f * _e735) * (1f - _e735)));
let _e740 = rot_f((&param_25));
let _e741 = got;
let _e743 = (_e740 * _e741.xy);
got[0u] = _e743.x;
got[1u] = _e743.y;
let _e749 = given.uTime;
let _e752 = (*of_)[0u];
let _e756 = got[2u];
param_26 = _e756;
let _e757 = band_f((&param_26));
(*of_)[0u] = (((sin(((_e749 * 1.3f) + (_e752 * 30f))) * (0.35f + (0.65f * _e757))) * 0.5f) + 0.5f);
let _e763 = got;
return _e763;
}
fn clKind_f(dep: ptr<function, f32>) -> f32 {
var phi_6301_: f32;
let _e530 = given.uVar;
if (_e530 < 0.5f) {
let _e532 = (*dep);
phi_6301_ = clamp(((0.78f - _e532) * 5.6f), 0f, 4f);
} else {
let _e536 = (*dep);
phi_6301_ = clamp((1.5f + (1.2f * _e536)), 0f, 4f);
}
let _e541 = phi_6301_;
return _e541;
}
fn clPaint_f() -> vec3<f32> {
var q_2: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var way: vec2<f32>;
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
var param_51: f32;
var param_52: f32;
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
var phi_6302_: vec3<f32>;
var phi_6303_: vec3<f32>;
let _e581 = clB;
q_2 = _e581;
let _e582 = clDeepOf;
param_27 = _e582;
let _e583 = clKind_f((&param_27));
param_28 = _e583;
let _e584 = clVolAt_f((&param_28));
let _e585 = clPx;
let _e587 = clSize;
let _e588 = ((0.75f * _e585) / _e587);
param_29 = _e583;
let _e589 = kindColour_f((&param_29));
let _e591 = given.uVar;
if (_e591 < 0.5f) {
let _e593 = clChurn;
way = _e593;
let _e595 = way[0u];
let _e597 = clRn[1u];
let _e600 = clamp(((_e595 + _e597) - 0.5f), -1f, 1f);
let _e602 = way[1u];
let _e606 = clRn[0u];
let _e610 = clamp(((0.45f - (0.75f * _e602)) + (0.9f * (_e606 - 0.5f))), 0f, 1f);
let _e618 = ((_e581 - vec2<f32>((0.09f * _e600), 0.73f)) * vec2<f32>(1f, 0.8f));
param_30 = (0.025f + _e588);
param_31 = (-0.025f - _e588);
param_32 = ((length(((_e581 - vec2<f32>((0.11f * _e600), 0.4f)) * vec2<f32>(7.692308f, 2.857143f))) - 1f) * 0.13f);
let _e624 = clS_f((&param_30), (&param_31), (&param_32));
let _e626 = clDark;
let _e628 = q_2[1u];
let _e632 = q_2[1u];
let _e635 = clLit;
let _e637 = clYoung;
param_33 = 0.92f;
param_34 = 0.7f;
let _e639 = q_2[1u];
param_35 = _e639;
let _e640 = clS_f((&param_33), (&param_34), (&param_35));
let _e644 = clLit;
param_36 = 0.05f;
param_37 = 0.6f;
let _e645 = q_2[1u];
param_38 = _e645;
let _e646 = clS_f((&param_36), (&param_37), (&param_38));
let _e649 = clYoung;
let _e659 = clLit;
let _e661 = dot(_e618, _e618);
let _e668 = clYoung;
let _e674 = clLit;
let _e676 = q_2[1u];
let _e680 = clSleek;
let _e683 = q_2[0u];
param_39 = -0.2f;
param_40 = 0.15f;
param_41 = (_e683 * select(1f, -1f, (_e600 < 0f)));
let _e687 = clS_f((&param_39), (&param_40), (&param_41));
param_42 = 0.95f;
param_43 = 0.75f;
let _e689 = q_2[1u];
param_44 = _e689;
let _e690 = clS_f((&param_42), (&param_43), (&param_44));
let _e693 = mix(mix(mix(mix((_e626 * (0.7f + (0.6f * _e628))), (mix(vec3<f32>(0.5f, 0.45f, 0.41f), vec3<f32>(0.64f, 0.64f, 0.64f), vec3(_e632)) * _e635), vec3(((0.9f * _e637) * _e640))), (_e644 * mix(0.6f, 0.95f, _e646)), vec3(((_e624 * _e610) * (1f - (0.6f * _e649))))), (mix(vec3<f32>(0.98f, 0.72f, 0.3f), _e589, vec3((0.2f + (0.4f * _e584)))) * _e659), vec3(((exp((_e661 * -130f)) * (0.3f + (0.7f * _e610))) * (1f - (0.8f * _e668))))), ((vec3<f32>(0.95f, 0.6f, 0.26f) * _e674) * (0.4f + (0.6f * _e676))), vec3((((_e680 * 0.85f) * _e687) * _e690)));
let _e696 = given.uOwn[5i];
phi_6302_ = _e693;
if (_e696 < 0f) {
let _e707 = clYoung;
param_45 = 0.2f;
param_46 = 0.5f;
param_47 = _e610;
let _e708 = clS_f((&param_45), (&param_46), (&param_47));
let _e709 = (_e707 * _e708);
let _e710 = clLit;
param_48 = 1.15f;
param_49 = 0.75f;
param_50 = length(((abs((_e581 - vec2<f32>((0.05f * _e600), 0.82f))) - vec2<f32>(0.034f, 0f)) * vec2<f32>(25f, 16.666668f)));
let _e713 = clS_f((&param_48), (&param_49), (&param_50));
let _e717 = clDark;
param_51 = 1.1f;
param_52 = 0.8f;
param_53 = length(((_e581 - vec2<f32>((0.075f * _e600), 0.8f)) * vec2<f32>(62.499996f, 20f)));
let _e720 = clS_f((&param_51), (&param_52), (&param_53));
let _e723 = mix(mix(_e693, (_e710 * 0.97f), vec3((_e709 * _e713))), _e717, vec3((_e709 * _e720)));
let _e725 = clLit;
param_54 = 1.1f;
param_55 = 0.4f;
param_56 = length(((_e581 - vec2<f32>((0.03f * _e600), 0.42f)) * vec2<f32>(5.882353f, 3.3333333f)));
let _e733 = clS_f((&param_54), (&param_55), (&param_56));
phi_6302_ = mix(_e723, ((_e723 * 0.8f) + (_e725 * 0.1f)), vec3((_e709 * _e733)));
}
let _e738 = phi_6302_;
let _e739 = clLit;
param_57 = 0f;
param_58 = -0.18f;
let _e741 = q_2[0u];
param_59 = _e741;
let _e742 = clS_f((&param_57), (&param_58), (&param_59));
param_60 = 0.1f;
param_61 = 0.7f;
let _e744 = q_2[1u];
param_62 = _e744;
let _e745 = clS_f((&param_60), (&param_61), (&param_62));
let _e747 = (_e738 + (((_e739 * 0.22f) * _e742) * _e745));
let _e750 = clLit;
let _e755 = given.uEnergy;
param_63 = 0.1f;
param_64 = 0.9f;
let _e759 = q_2[1u];
param_65 = _e759;
let _e760 = clS_f((&param_63), (&param_64), (&param_65));
let _e762 = clDeepOf;
param_66 = -0.6f;
param_67 = 0.7f;
let _e768 = q_2[1u];
param_68 = _e768;
let _e769 = clS_f((&param_66), (&param_67), (&param_68));
param_69 = 0f;
param_70 = 0.25f;
let _e770 = clDeepOf;
param_71 = _e770;
let _e771 = clS_f((&param_69), (&param_70), (&param_71));
phi_6303_ = (mix(_e747, ((_e747 * 0.6f) + ((mix(_e589, vec3<f32>(0.95f, 0.85f, 0.75f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e750) * 0.5f)), vec3((((_e584 * (0.1f + (0.6f * _e755))) * _e760) * step(0f, (_e762 + 0.3f))))) * mix(1f, _e769, _e771));
} else {
let _e775 = clRn[1u];
let _e779 = clRn[0u];
let _e785 = clYoung;
let _e789 = clSleek;
let _e793 = clLit;
param_72 = 0.42f;
param_73 = 0.66f;
let _e796 = q_2[1u];
param_74 = _e796;
let _e797 = clS_f((&param_72), (&param_73), (&param_74));
let _e800 = clDark;
let _e802 = q_2[0u];
param_75 = -0.08f;
param_76 = -0.2f;
param_77 = (_e802 * select(1f, -1f, (_e775 < 0.5f)));
let _e804 = clS_f((&param_75), (&param_76), (&param_77));
phi_6303_ = mix(((mix(mix(mix(mix(vec3<f32>(0.97f, 0.66f, 0.62f), vec3<f32>(0.88f, 0.4f, 0.4f), vec3(_e779)), _e589, vec3((0.3f * _e584))), vec3<f32>(0.96f, 0.94f, 0.9f), vec3((_e785 * 0.9f))), vec3<f32>(0.86f, 0.16f, 0.16f), vec3((_e789 * 0.8f))) * _e793) * mix(0.72f, 1.08f, _e797)), _e800, vec3((_e804 * 0.5f)));
}
let _e809 = phi_6303_;
let _e810 = clLit;
let _e814 = clWave;
return (_e809 + ((((vec3<f32>(1f, 0.92f, 0.76f) * _e810) - _e809) * 0.75f) * _e814));
}
fn clShade_f(b_1: ptr<function, vec2<f32>>, here: ptr<function, f32>, len: ptr<function, f32>, slope: ptr<function, f32>, px_1: ptr<function, f32>) {
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
let _e543 = (*b_1)[0u];
let _e544 = (*len);
let _e545 = (_e543 / _e544);
let _e548 = (0.13f * (1f - (0.4f * _e545)));
let _e552 = (*px_1);
let _e553 = ((0.03f + (0.07f * max(_e545, 0f))) + _e552);
let _e554 = clDim;
let _e555 = (*here);
let _e559 = (*b_1)[1u];
let _e560 = (*slope);
let _e561 = (*b_1)[0u];
param_78 = (_e548 + _e553);
param_79 = (_e548 - _e553);
param_80 = abs((_e559 - (_e560 * _e561)));
let _e565 = clS_f((&param_78), (&param_79), (&param_80));
param_81 = -0.06f;
param_82 = 0.02f;
param_83 = _e545;
let _e567 = clS_f((&param_81), (&param_82), (&param_83));
param_84 = 1f;
param_85 = 0.5f;
param_86 = _e545;
let _e569 = clS_f((&param_84), (&param_85), (&param_86));
clDim = max(_e554, (((_e555 * _e565) * _e567) * _e569));
return;
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e531 = (*b_2);
let _e532 = (*a_2);
let _e535 = (*k_2);
let _e538 = clamp((0.5f + ((0.5f * (_e531 - _e532)) / _e535)), 0f, 1f);
let _e539 = (*b_2);
let _e540 = (*a_2);
let _e542 = (*k_2);
return (mix(_e539, _e540, _e538) - ((_e542 * _e538) * (1f - _e538)));
}
fn clSine_f(x_2: ptr<function, f32>) -> f32 {
let _e529 = (*x_2);
(*x_2) = ((fract((_e529 * 0.15915f)) * 2f) - 1f);
let _e534 = (*x_2);
let _e536 = (*x_2);
return ((-4f * _e534) * (1f - abs(_e536)));
}
fn clShape_f(q_3: ptr<function, vec2<f32>>, face: ptr<function, f32>, wing_1: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var phi_6284_: vec2<f32>;
let _e536 = (*q_3);
let _e537 = clBody;
let _e540 = clBody;
let _e543 = (*q_3);
let _e545 = clHead[0u];
let _e546 = (*face);
let _e549 = clHead[1u];
let _e552 = clHead;
h_1 = ((_e543 - vec2<f32>((_e545 * _e546), _e549)) / _e552.zw);
let _e556 = given.uVar;
if (_e556 > 0.5f) {
let _e558 = (*face);
let _e561 = (*q_3)[1u];
param_87 = ((_e561 * 9f) - 0.6f);
let _e564 = clSine_f((&param_87));
let _e567 = h_1[0u];
h_1[0u] = (_e567 + ((_e558 * 1.6f) * _e564));
}
let _e572 = clBody[2u];
let _e574 = clBody[3u];
let _e577 = h_1;
let _e581 = clHead[2u];
param_88 = ((length(((_e536 - _e537.xy) / _e540.zw)) - 1f) * min(_e572, _e574));
param_89 = ((length(_e577) - 1f) * _e581);
let _e583 = clJoin;
param_90 = _e583;
let _e584 = smin_f((&param_88), (&param_89), (&param_90));
if (_e556 < 0.5f) {
let _e587 = (*q_3)[0u];
let _e590 = (*q_3)[1u];
phi_6284_ = vec2<f32>(abs(_e587), _e590);
} else {
let _e592 = (*q_3);
phi_6284_ = _e592;
}
let _e594 = phi_6284_;
let _e595 = clLimb;
let _e597 = (*wing_1);
let _e602 = clLimb;
let _e604 = ((_e595.zw + ((vec2<f32>(0.16f, 0.12f) * _e597) * step(_e556, 0.5f))) - _e602.xy);
let _e605 = clLimb;
let _e607 = (_e594 - _e605.xy);
let _e615 = clThick;
return min(_e584, (length((_e607 - (_e604 * clamp((dot(_e607, _e604) / dot(_e604, _e604)), 0f, 1f)))) - _e615));
}
fn clOffer_f(b_3: ptr<function, vec2<f32>>, dep_1: ptr<function, f32>, rn_1: ptr<function, vec3<f32>>, here_1: ptr<function, f32>, tall: ptr<function, f32>, wing_2: ptr<function, f32>) {
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var phi_1121_: bool;
var phi_6285_: f32;
let _e541 = (*b_3)[0u];
let _e543 = (abs(_e541) > 0.45f);
phi_1121_ = _e543;
if !(_e543) {
let _e546 = (*b_3)[1u];
phi_1121_ = (abs((_e546 - 0.5f)) > 0.6f);
}
let _e551 = phi_1121_;
if _e551 {
return;
}
let _e552 = clPx;
let _e554 = (*tall);
let _e555 = ((0.75f * _e552) / _e554);
let _e557 = (*rn_1)[1u];
let _e562 = given.uVar;
if (_e562 < 0.5f) {
let _e564 = (*rn_1)[1u];
phi_6285_ = ((_e564 * 2f) - 1f);
} else {
phi_6285_ = select(1f, -1f, (_e557 < 0.5f));
}
let _e568 = phi_6285_;
let _e569 = (*b_3);
param_91 = _e569;
param_92 = _e568;
let _e570 = (*wing_2);
param_93 = _e570;
let _e571 = clShape_f((&param_91), (&param_92), (&param_93));
param_94 = _e555;
param_95 = -(_e555);
param_96 = _e571;
let _e572 = clS_f((&param_94), (&param_95), (&param_96));
let _e573 = (*here_1);
let _e577 = clCover;
let _e579 = ((_e572 * clamp((_e573 * 14f), 0f, 1f)) * (1f - _e577));
let _e580 = clBest;
if (_e579 > _e580) {
clBest = _e579;
let _e582 = (*b_3);
clB = _e582;
let _e583 = (*dep_1);
clDeepOf = _e583;
let _e584 = (*rn_1);
clRn = _e584;
let _e585 = (*tall);
clSize = _e585;
}
let _e586 = clCover;
clCover = (_e586 + _e579);
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_401_: bool;
var phi_408_: bool;
var phi_415_: bool;
let _e530 = (*uv)[0u];
let _e531 = (_e530 < 0f);
phi_401_ = _e531;
if !(_e531) {
let _e533 = (*uv)[0u];
phi_401_ = (_e533 > 1f);
}
let _e536 = phi_401_;
phi_408_ = _e536;
if !(_e536) {
let _e539 = (*uv)[1u];
phi_408_ = (_e539 < 0f);
}
let _e542 = phi_408_;
phi_415_ = _e542;
if !(_e542) {
let _e545 = (*uv)[1u];
phi_415_ = (_e545 > 1f);
}
let _e548 = phi_415_;
if _e548 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e549 = (*uv);
let _e550 = textureSample(uMapT, uMapS, _e549);
return _e550;
}
fn clPiece_f(w_1: ptr<function, vec2<f32>>) -> f32 {
var in: vec2<f32>;
var param_97: vec2<f32>;
var phi_6280_: vec2<f32>;
var phi_6281_: f32;
let _e532 = given.uVar;
let _e533 = (_e532 < 0.5f);
if _e533 {
let _e535 = (*w_1)[0u];
let _e537 = (*w_1)[1u];
let _e541 = (*w_1)[1u];
phi_6280_ = vec2<f32>((0.56f + ((_e535 / _e537) * 0.6f)), (1.16f - (0.62f * log((1f + _e541)))));
} else {
let _e548 = (*w_1)[0u];
let _e550 = (*w_1)[1u];
let _e554 = (*w_1)[1u];
phi_6280_ = vec2<f32>((0.5f + ((_e548 / _e550) * 0.56f)), (1.55f - (0.6f * _e554)));
}
let _e559 = phi_6280_;
in = clamp(((_e559 * 12f) * (vec2<f32>(1f, 1f) - _e559)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
param_97 = _e559;
let _e564 = piece_f((&param_97));
let _e569 = in[0u];
let _e572 = in[1u];
if _e533 {
let _e576 = given.uOwn[7i];
phi_6281_ = (0.06f * (1f - max(-(_e576), 0f)));
} else {
phi_6281_ = 0.24f;
}
let _e582 = phi_6281_;
return (((max((_e564.w - 0.08f), 0f) * _e569) * _e572) * _e582);
}
fn clFull_f(dep_2: ptr<function, f32>) -> f32 {
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var phi_6279_: f32;
let _e535 = (*dep_2);
let _e536 = min(_e535, 0f);
let _e539 = (1f + ((34f * _e536) * _e536));
let _e542 = clFill[0u];
param_98 = _e542;
let _e544 = clFill[1u];
param_99 = _e544;
let _e545 = (*dep_2);
param_100 = _e545;
let _e546 = clS_f((&param_98), (&param_99), (&param_100));
let _e548 = clFill[2u];
let _e551 = given.uVar;
if (_e551 < 0.5f) {
param_101 = -0.2f;
param_102 = -0.1f;
let _e555 = (*dep_2);
param_103 = _e555;
let _e556 = clS_f((&param_101), (&param_102), (&param_103));
let _e559 = given.uOwn[7i];
phi_6279_ = (((0.12f / _e539) * (1f / _e539)) * mix(1f, _e556, max(-(_e559), 0f)));
} else {
phi_6279_ = 0f;
}
let _e565 = phi_6279_;
return ((_e546 * _e548) + _e565);
}
fn clDeep_f(w_2: ptr<function, vec2<f32>>) -> f32 {
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var phi_545_: bool;
var phi_588_: bool;
var phi_6278_: f32;
let _e535 = given.uVar;
let _e536 = (_e535 < 0.5f);
let _e538 = (*w_2)[0u];
param_104 = ((_e538 * 2.9f) + 0.6f);
let _e541 = clSine_f((&param_104));
let _e543 = (*w_2)[1u];
param_105 = ((_e543 * 4.1f) + 0.8f);
let _e546 = clSine_f((&param_105));
let _e547 = (_e541 * _e546);
let _e548 = (*w_2)[0u];
let _e550 = (*w_2)[1u];
param_106 = ((_e548 * 5.3f) - (_e550 * 3.1f));
let _e553 = clSine_f((&param_106));
phi_545_ = _e536;
if _e536 {
let _e556 = given.uOwn[6i];
phi_545_ = (_e556 < 0f);
}
let _e559 = phi_545_;
if _e559 {
let _e564 = (*w_2);
let _e565 = clMid;
let _e567 = clRad;
let _e570 = (*w_2);
let _e571 = clMid;
let _e573 = clRad;
let _e581 = given.uOwn[6i];
return (((1f + (0.05f * _e547)) + (0.03f * _e553)) - mix(length(((_e564 - _e565) / _e567)), (abs((length(((_e570 - _e571) / _e573)) - 0.72f)) * 3f), max(-(_e581), 0f)));
}
phi_588_ = _e536;
if _e536 {
let _e588 = given.uOwn[6i];
phi_588_ = (_e588 > 0f);
}
let _e591 = phi_588_;
if _e591 {
let _e592 = (*w_2)[0u];
let _e593 = (*w_2)[1u];
param_107 = ((_e593 * 1.1f) + 2f);
let _e596 = clSine_f((&param_107));
let _e599 = (*w_2)[1u];
param_108 = (_e599 * 2.9f);
let _e601 = clSine_f((&param_108));
let _e608 = abs((fract(((((_e592 + (0.34f * _e596)) + (0.12f * _e601)) * 0.6666667f) + 0.3f)) - 0.5f));
let _e614 = (*w_2);
let _e615 = clMid;
let _e617 = clRad;
let _e625 = (*w_2)[1u];
let _e632 = given.uOwn[6i];
return mix((((1f + (0.05f * _e547)) + (0.03f * _e553)) - length(((_e614 - _e615) / _e617))), (((0.55f + (0.12f * _e553)) - (_e608 * 5.3999996f)) - (0.25f * max((_e625 - 7f), 0f))), max(_e632, 0f));
}
if _e536 {
let _e638 = (*w_2);
let _e639 = clMid;
let _e641 = clRad;
phi_6278_ = (((0.05f * _e547) + (0.03f * _e553)) - length(((_e638 - _e639) / _e641)));
} else {
let _e646 = (*w_2)[1u];
let _e648 = clMid[1u];
let _e650 = (*w_2)[0u];
let _e657 = clRad[1u];
phi_6278_ = ((0.35f * _e547) - (abs((((_e646 - _e648) - (0.34f * _e650)) - (0.05f * _e553))) / _e657));
}
let _e661 = phi_6278_;
return (1f + _e661);
}
fn clHome_f(k_3: ptr<function, f32>, zk: ptr<function, f32>, i: ptr<function, f32>, w_3: ptr<function, vec2<f32>>, dep_3: ptr<function, f32>, rn_2: ptr<function, vec3<f32>>) -> f32 {
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var phi_916_: bool;
var phi_6283_: f32;
let _e541 = (*i);
let _e542 = (*k_3);
param_109 = (vec2<f32>(_e541, _e542) + vec2<f32>(3.1f, 3.1f));
let _e545 = hash21_f((&param_109));
let _e547 = (*i);
let _e551 = (*k_3);
let _e555 = (*i);
(*rn_2) = fract(vec3<f32>(((_e545 * 91.7f) + (_e547 * 0.37f)), ((_e545 * 331.3f) + (_e551 * 0.71f)), ((_e545 * 733.9f) + (_e555 * 0.13f))));
let _e560 = (*i);
let _e563 = (*rn_2)[0u];
let _e567 = clShift;
let _e570 = (*zk);
let _e572 = (*rn_2)[1u];
let _e573 = (_e572 - 0.5f);
(*w_3) = vec2<f32>(((((_e560 + 0.5f) + ((_e563 - 0.5f) * 0.16f)) - _e567) * 0.046f), (_e570 * (1f - (_e573 * 0.018000001f))));
(*dep_3) = -1f;
let _e579 = clMost;
if (_e545 > (_e579 + 0.01f)) {
return 0f;
}
let _e582 = (*w_3);
param_110 = _e582;
let _e583 = clDeep_f((&param_110));
(*dep_3) = _e583;
let _e584 = (*dep_3);
param_111 = _e584;
let _e585 = clFull_f((&param_111));
let _e586 = (*dep_3);
let _e587 = (_e586 < 0.125f);
phi_916_ = _e587;
if _e587 {
phi_916_ = (abs(((_e545 - _e585) - 0.1f)) < 0.16f);
}
let _e593 = phi_916_;
phi_6283_ = _e585;
if _e593 {
let _e594 = (*dep_3);
let _e598 = (*w_3);
param_112 = _e598;
let _e599 = clPiece_f((&param_112));
phi_6283_ = (_e585 + (clamp((1f - (8f * _e594)), 0f, 1f) * _e599));
}
let _e603 = phi_6283_;
param_113 = 0f;
param_114 = (0.006f + (0.045f * clamp(_e603, 0f, 1f)));
param_115 = (_e603 - max(_e545, 0.006f));
let _e609 = clS_f((&param_113), (&param_114), (&param_115));
let _e611 = given.uTravel;
let _e613 = (*i);
let _e621 = (*rn_2)[2u];
let _e624 = fract((((_e611 * 0.016f) + (0.5f * (_e613 - (floor((_e613 / 2f)) * 2f)))) + (0.3f * _e621)));
let _e625 = clChurn;
let _e628 = (*zk);
let _e632 = (*w_3);
(*w_3) = (_e632 + ((_e625 * (_e624 - 0.5f)) * vec2<f32>(0.0115f, (0.012f * _e628))));
return ((_e609 * clamp((_e624 * 20f), 0f, 1f)) * clamp(((1f - _e624) * 20f), 0f, 1f));
}
fn clGround_f(x_3: ptr<function, f32>, d: ptr<function, f32>) -> vec2<f32> {
let _e530 = (*x_3);
let _e532 = clCam;
let _e534 = (*d);
return ((vec2<f32>(_e530, 1f) * _e532) / vec2(_e534));
}
fn clPeople_f(p_2: ptr<function, vec2<f32>>, len_1: ptr<function, f32>, slope_1: ptr<function, f32>) {
var param_116: f32;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var v_1: vec2<f32>;
var w_4: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var rn_3: vec3<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: vec3<f32>;
var b_4: vec2<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec3<f32>;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var phi_6287_: f32;
var phi_6286_: i32;
var phi_6290_: f32;
var phi_6289_: i32;
var phi_6291_: i32;
var phi_1618_: bool;
var local_2: f32;
var local_3: f32;
let _e571 = clTall;
let _e572 = clCam;
let _e573 = (_e571 / _e572);
let _e574 = clD;
let _e575 = clCam;
let _e578 = (log((_e574 / _e575)) * 33.333336f);
let _e579 = (*len_1);
let _e582 = clD;
let _e583 = (((0.5f * _e579) * _e573) * _e582);
let _e585 = (*p_2)[0u];
let _e587 = clD;
let _e588 = (*slope_1);
param_116 = (_e585 - _e583);
param_117 = (_e587 - (_e588 * _e583));
let _e591 = clGround_f((&param_116), (&param_117));
let _e592 = clW;
param_118 = _e592;
let _e593 = clDeep_f((&param_118));
param_119 = _e591;
let _e594 = clDeep_f((&param_119));
param_120 = (max(_e593, _e594) + 0.15f);
let _e597 = clFull_f((&param_120));
let _e598 = clW;
param_121 = _e598;
let _e599 = clPiece_f((&param_121));
param_122 = _e591;
let _e600 = clPiece_f((&param_122));
clMost = (_e597 + (max(_e599, _e600) * 1.2f));
clHere = _e593;
let _e604 = clW;
let _e605 = clMid;
let _e607 = clRad;
let _e608 = ((_e604 - _e605) / _e607);
v_1 = _e608;
let _e609 = clW;
w_4 = _e609;
let _e611 = v_1[1u];
let _e614 = v_1[0u];
clChurn = (vec2<f32>(-(_e611), _e614) / vec2(max(length(_e608), 0.3f)));
let _e621 = clW[0u];
param_123 = (abs((fract((_e621 * 0.31f)) - 0.5f)) * 2f);
let _e627 = band_f((&param_123));
param_124 = 0.05f;
param_125 = 0.5f;
param_126 = _e627;
let _e628 = clS_f((&param_124), (&param_125), (&param_126));
let _e635 = ceil(((_e578 - (log((1f - (1.1f * _e573))) * 33.333336f)) + 0.5f));
phi_6287_ = exp((-0.03f * (_e635 + 1f)));
phi_6286_ = 0i;
loop {
let _e640 = phi_6287_;
let _e642 = phi_6286_;
if (_e642 < 9i) {
let _e645 = (_e635 - f32(_e642));
let _e648 = clCover;
let _e651 = clMost;
if (((_e645 < (_e578 - 0.5f)) || (_e648 > 0.97f)) || (_e651 < 0.004f)) {
break;
}
let _e654 = (_e640 * 1.0304545f);
let _e658 = (_e645 - (floor((_e645 / 2f)) * 2f));
param_127 = (_e645 + 0.5f);
let _e661 = hash11_f((&param_127));
clShift = (0.5f * (_e658 + _e661));
let _e665 = (*p_2)[0u];
let _e668 = clShift;
param_128 = _e645;
param_129 = _e654;
param_130 = floor((((_e665 * _e654) * 21.73913f) + _e668));
let _e671 = clHome_f((&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133));
let _e672 = param_131;
w_4 = _e672;
let _e673 = param_132;
let _e674 = param_133;
rn_3 = _e674;
let _e675 = clCam;
let _e677 = w_4[1u];
let _e678 = (_e675 / _e677);
let _e684 = rn_3[0u];
let _e687 = (((_e573 * _e678) * (0.65f + (0.35f * _e671))) * (0.86f + (0.28f * _e684)));
let _e688 = (*p_2)[0u];
let _e690 = w_4[0u];
let _e691 = w_4[1u];
let _e694 = clD;
b_4 = (vec2<f32>((_e688 - (_e690 / _e691)), (_e678 - _e694)) / vec2(_e687));
let _e700 = clNudge[1u];
let _e702 = b_4[1u];
b_4[1u] = (_e702 - _e700);
let _e705 = clNudge[0u];
let _e706 = b_4[1u];
let _e709 = b_4[0u];
b_4[0u] = (_e709 + (_e705 * _e706));
local_2 = _e654;
if (_e671 > 0.01f) {
let _e717 = given.uTime;
let _e720 = rn_3[2u];
let _e728 = b_4;
param_134 = _e728;
param_135 = _e673;
let _e729 = rn_3;
param_136 = _e729;
param_137 = _e671;
param_138 = _e687;
param_139 = ((_e628 * clamp((1.2f - (4f * _e673)), 0f, 1f)) * abs(((fract(((_e717 * 0.17f) + (_e720 * 6f))) * 2f) - 1f)));
clOffer_f((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
}
continue;
} else {
break;
}
continuing {
let _e829 = local_2;
phi_6287_ = _e829;
phi_6286_ = (_e642 + 1i);
}
}
let _e732 = floor((_e578 + 0.5f));
let _e733 = (*len_1);
let _e735 = (*slope_1);
phi_6290_ = exp((-0.03f * (_e732 + 1f)));
phi_6289_ = 0i;
loop {
let _e743 = phi_6290_;
let _e745 = phi_6289_;
if (_e745 < 8i) {
let _e747 = f32(_e745);
let _e749 = clCover;
let _e752 = clDim;
let _e755 = clMost;
let _e758 = clInner;
if (((((_e747 > ((((_e733 * _e573) * _e735) * 33.333336f) + 0.9f)) || (_e749 > 0.97f)) || (_e752 > 0.95f)) || (_e755 < 0.004f)) || (_e593 > _e758)) {
break;
}
let _e761 = (_e732 - _e747);
let _e762 = (_e743 * 1.0304545f);
let _e766 = (_e761 - (floor((_e761 / 2f)) * 2f));
param_140 = (_e761 + 0.5f);
let _e769 = hash11_f((&param_140));
clShift = (0.5f * (_e766 + _e769));
let _e773 = (*p_2)[0u];
let _e774 = clD;
let _e775 = clCam;
let _e778 = (*slope_1);
let _e783 = clShift;
local_3 = _e762;
phi_6291_ = -1i;
loop {
let _e788 = phi_6291_;
if (_e788 < 3i) {
let _e790 = clCam;
let _e791 = (_e790 < 1.2f);
phi_1618_ = _e791;
if _e791 {
phi_1618_ = ((_e788 * (1i - _e788)) < 0i);
}
let _e796 = phi_1618_;
if _e796 {
continue;
}
param_141 = _e761;
param_142 = _e762;
param_143 = (floor((((((_e773 - ((_e774 - (_e775 / _e762)) / _e778)) * _e762) * 21.73913f) + _e783) - 0.5f)) + f32(_e788));
let _e799 = clHome_f((&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
let _e800 = param_144;
w_4 = _e800;
let _e801 = param_146;
rn_3 = _e801;
let _e802 = clCam;
let _e804 = w_4[1u];
let _e805 = (_e802 / _e804);
let _e809 = ((_e573 * _e805) * (0.65f + (0.35f * _e799)));
let _e810 = (*p_2)[0u];
let _e812 = w_4[0u];
let _e813 = w_4[1u];
let _e816 = clD;
let _e821 = clPx;
param_147 = (vec2<f32>((_e810 - (_e812 / _e813)), (_e816 - _e805)) / vec2(_e809));
param_148 = _e799;
let _e823 = (*len_1);
param_149 = _e823;
let _e824 = (*slope_1);
param_150 = _e824;
param_151 = (_e821 / _e809);
clShade_f((&param_147), (&param_148), (&param_149), (&param_150), (&param_151));
continue;
} else {
break;
}
continuing {
phi_6291_ = (_e788 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e833 = local_3;
phi_6290_ = _e833;
phi_6289_ = (_e745 + 1i);
}
}
return;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_152: vec2<f32>;
var param_153: vec2<f32>;
let _e531 = (*p_3);
param_152 = _e531;
let _e532 = hash21_f((&param_152));
let _e533 = (*p_3);
param_153 = ((_e533 + vec2(_e532)) + vec2<f32>(17.3f, 17.3f));
let _e537 = hash21_f((&param_153));
return vec2<f32>(_e532, _e537);
}
fn clLake_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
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
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var r_1: vec2<f32>;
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
var param_210: f32;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var g: vec4<f32>;
var of_1: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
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
var param_247: f32;
var phi_6385_: f32;
var phi_6383_: f32;
var phi_6382_: f32;
var phi_6381_: i32;
var phi_6395_: f32;
var phi_6393_: f32;
var phi_6392_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var phi_6379_: f32;
var phi_6377_: f32;
var phi_6376_: i32;
var phi_6391_: f32;
var phi_6389_: f32;
var local_8: f32;
var local_9: f32;
var phi_6387_: vec3<f32>;
var phi_6386_: vec3<f32>;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
let _e627 = clN[0i];
let _e630 = clN[1i];
let _e634 = clN[2i];
let _e636 = (((0.5f * _e627) + (0.28f * _e630)) + (0.22f * _e634));
let _e638 = clW[0u];
let _e641 = clW[1u];
let _e649 = given.uTime;
let _e653 = ((((0.62f * _e638) - (0.9f * (_e641 - 1.25f))) + (1.7f * (_e636 - 0.48f))) + (0.03f * sin((_e649 * 0.05f))));
let _e655 = given.uLow;
let _e658 = (_e653 + (0.12f * (_e655 - 0.4f)));
param_154 = -1f;
param_155 = -0.3f;
param_156 = _e658;
let _e659 = clS_f((&param_154), (&param_155), (&param_156));
param_157 = -0.25f;
param_158 = 0.05f;
param_159 = _e658;
let _e662 = clS_f((&param_157), (&param_158), (&param_159));
param_160 = 0.05f;
param_161 = 0.4f;
param_162 = _e658;
let _e665 = clS_f((&param_160), (&param_161), (&param_162));
param_163 = 0.4f;
param_164 = 1f;
param_165 = _e658;
let _e668 = clS_f((&param_163), (&param_164), (&param_165));
param_166 = -0.9f;
param_167 = 0.5f;
param_168 = _e653;
let _e671 = clS_f((&param_166), (&param_167), (&param_168));
let _e674 = clBare;
param_169 = -0.6f;
param_170 = 0.4f;
param_171 = _e653;
let _e678 = clS_f((&param_169), (&param_170), (&param_171));
param_172 = 0.52f;
param_173 = 0.4f;
param_174 = _e636;
let _e681 = clS_f((&param_172), (&param_173), (&param_174));
let _e684 = clIce;
let _e687 = mix(mix(mix(mix(mix(mix(vec3<f32>(0.5f, 0.74f, 0.67f), vec3<f32>(0.72f, 0.86f, 0.78f), vec3(_e659)), vec3<f32>(0.86f, 0.8f, 0.66f), vec3(_e662)), vec3<f32>(0.82f, 0.54f, 0.4f), vec3(_e665)), vec3<f32>(0.6f, 0.27f, 0.2f), vec3(_e668)), mix(vec3<f32>(0.04f, 0.09f, 0.12f), vec3<f32>(0.1f, 0.26f, 0.26f), vec3(_e671)), vec3((0.92f * _e674))), mix(vec3<f32>(0.93f, 0.92f, 0.9f), mix(vec3<f32>(0.62f, 0.8f, 0.82f), vec3<f32>(0.93f, 0.66f, 0.64f), vec3(_e678)), vec3(_e681)), vec3((_e684 * 0.9f)));
let _e690 = given.uOwn[7i];
if (_e690 > 0f) {
let _e692 = clW;
let _e694 = clN[1i];
let _e695 = clN[2i];
let _e699 = ((_e692 * 3.4f) + ((vec2<f32>(_e694, _e695) - vec2<f32>(0.5f, 0.5f)) * 0.25f));
let _e700 = floor(_e699);
phi_6385_ = 0f;
phi_6383_ = 9f;
phi_6382_ = 9f;
phi_6381_ = 0i;
loop {
let _e703 = phi_6385_;
let _e705 = phi_6383_;
let _e707 = phi_6382_;
let _e709 = phi_6381_;
local_4 = _e707;
local_5 = _e705;
local_6 = _e703;
local_7 = _e703;
if (_e709 < 9i) {
let _e721 = vec2<f32>(f32((_e709 - (i32(floor((f32(_e709) / f32(3i)))) * 3i))), f32((_e709 / 3i)));
let _e724 = (_e700 + (_e721 - vec2<f32>(1f, 1f)));
param_175 = _e724;
let _e725 = hash22_f((&param_175));
let _e729 = (((_e721 + vec2<f32>(-0.5f, -0.5f)) + ((_e725 - vec2<f32>(0.5f, 0.5f)) * 0.75f)) - (_e699 - _e700));
let _e730 = dot(_e729, _e729);
if (_e730 < _e705) {
param_176 = (_e724 + vec2<f32>(3.7f, 3.7f));
let _e733 = hash21_f((&param_176));
phi_6395_ = _e733;
phi_6393_ = _e730;
phi_6392_ = _e705;
} else {
phi_6395_ = _e703;
phi_6393_ = _e705;
phi_6392_ = min(_e707, _e730);
}
let _e736 = phi_6395_;
let _e738 = phi_6393_;
let _e740 = phi_6392_;
local_10 = _e736;
local_11 = _e738;
local_12 = _e740;
continue;
} else {
break;
}
continuing {
let _e1212 = local_10;
phi_6385_ = _e1212;
let _e1215 = local_11;
phi_6383_ = _e1215;
let _e1218 = local_12;
phi_6382_ = _e1218;
phi_6381_ = (_e709 + 1i);
}
}
let _e743 = local_4;
let _e746 = local_5;
let _e748 = (sqrt(_e743) - sqrt(_e746));
let _e749 = clPx;
let _e751 = clCam;
let _e753 = clD;
let _e754 = clD;
let _e758 = local_6;
let _e764 = local_7;
let _e768 = max(_e690, 0f);
let _e771 = mix(_e687, (mix(_e687, vec3<f32>(0.95f, 0.93f, 0.9f), vec3((0.25f + (0.6f * _e758)))) * (0.9f + (0.14f * _e764))), vec3((0.85f * _e768)));
param_177 = 0.34f;
param_178 = 0.1f;
param_179 = _e748;
let _e773 = clS_f((&param_177), (&param_178), (&param_179));
let _e780 = clN[3i];
param_180 = (0.12f + (((6f * _e749) * _e751) / (_e753 * _e754)));
param_181 = 0.06f;
param_182 = (_e748 + (0.06f * (_e780 - 0.5f)));
let _e784 = clS_f((&param_180), (&param_181), (&param_182));
phi_6386_ = mix(mix(_e771, (_e771 * vec3<f32>(0.62f, 0.66f, 0.74f)), vec3(((_e768 * _e773) * 0.7f))), vec3<f32>(1f, 0.99f, 0.97f), vec3((_e768 * _e784)));
} else {
phi_6387_ = _e687;
if (_e690 < 0f) {
let _e789 = clW;
let _e791 = clN[1i];
let _e792 = clN[0i];
let _e796 = ((_e789 * 2.3f) + ((vec2<f32>(_e791, _e792) - vec2<f32>(0.5f, 0.5f)) * 0.3f));
let _e797 = floor(_e796);
phi_6379_ = 0f;
phi_6377_ = 9f;
phi_6376_ = 0i;
loop {
let _e799 = phi_6379_;
let _e801 = phi_6377_;
let _e803 = phi_6376_;
local_8 = _e801;
local_9 = _e799;
if (_e803 < 9i) {
let _e815 = vec2<f32>(f32((_e803 - (i32(floor((f32(_e803) / f32(3i)))) * 3i))), f32((_e803 / 3i)));
param_183 = ((_e797 + (_e815 - vec2<f32>(1f, 1f))) + vec2<f32>(8f, 8f));
let _e819 = hash22_f((&param_183));
r_1 = _e819;
let _e830 = r_1[1u];
let _e833 = r_1[0u];
let _e836 = r_1[0u];
let _e839 = (((length((((((_e815 + vec2<f32>(-0.5f, -0.5f)) + ((_e819 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) + _e797) - _e796) * vec2<f32>(1f, 1.2f))) - 0.1f) - ((0.42f * _e830) * _e833)) - (0.12f * step(0.6f, _e836)));
phi_6391_ = _e799;
phi_6389_ = _e801;
if (_e839 < _e801) {
let _e841 = r_1[0u];
phi_6391_ = _e841;
phi_6389_ = _e839;
}
let _e843 = phi_6391_;
let _e845 = phi_6389_;
local_13 = _e843;
local_14 = _e845;
continue;
} else {
break;
}
continuing {
let _e1229 = local_13;
phi_6379_ = _e1229;
let _e1232 = local_14;
phi_6377_ = _e1232;
phi_6376_ = (_e803 + 1i);
}
}
let _e848 = clN[3i];
let _e852 = clN[4i];
let _e857 = local_8;
let _e858 = (_e857 + ((0.1f * (_e848 - 0.5f)) + (0.12f * (_e852 - 0.5f))));
let _e859 = clPx;
let _e861 = clCam;
let _e863 = clD;
let _e864 = clD;
let _e866 = (((3f * _e859) * _e861) / (_e863 * _e864));
param_184 = -0.6f;
param_185 = 0.5f;
param_186 = _e653;
let _e867 = clS_f((&param_184), (&param_185), (&param_186));
let _e871 = max(-(_e690), 0f);
param_187 = (0.09f + _e866);
param_188 = 0.05f;
param_189 = abs((_e858 - 0.02f));
let _e879 = clS_f((&param_187), (&param_188), (&param_189));
let _e884 = clN[5i];
let _e887 = local_9;
let _e889 = clN[3i];
param_190 = (0.02f + _e866);
param_191 = -0.02f;
param_192 = _e858;
let _e895 = clS_f((&param_190), (&param_191), (&param_192));
let _e900 = clN[5i];
param_193 = -0.03f;
param_194 = -0.12f;
param_195 = (_e858 + (0.12f * _e900));
let _e903 = clS_f((&param_193), (&param_194), (&param_195));
param_196 = 0.45f;
param_197 = 0.7f;
let _e905 = clN[3i];
param_198 = _e905;
let _e906 = clS_f((&param_196), (&param_197), (&param_198));
phi_6387_ = mix(mix(mix(mix(_e687, mix(vec3<f32>(0.12f, 0.3f, 0.27f), vec3<f32>(0.3f, 0.52f, 0.44f), vec3(_e867)), vec3((0.8f * _e871))), vec3<f32>(0.72f, 0.74f, 0.5f), vec3(((_e871 * 0.8f) * _e879))), mix(vec3<f32>(0.1f, 0.2f, 0.1f), vec3<f32>(0.42f, 0.5f, 0.2f), vec3(((_e884 * 0.6f) + ((0.5f * _e887) * _e889)))), vec3((_e871 * _e895))), vec3<f32>(0.05f, 0.1f, 0.07f), vec3((((_e871 * 0.6f) * _e903) * _e906)));
}
let _e911 = phi_6387_;
phi_6386_ = _e911;
}
let _e913 = phi_6386_;
let _e916 = clN[3i];
let _e920 = clN[4i];
let _e923 = clPx;
let _e925 = clCam;
let _e927 = clD;
let _e928 = clD;
let _e930 = (((4f * _e923) * _e925) / (_e927 * _e928));
let _e932 = clN[5i];
let _e935 = clN[3i];
let _e939 = clN[4i];
let _e941 = clN[4i];
let _e943 = clN[2i];
let _e945 = (0.012f + (((0.2f * _e939) * _e941) * _e943));
let _e949 = (abs((fract((((_e653 * 2.7f) + (0.25f * _e916)) + (0.5f * _e920))) - 0.5f)) + ((0.06f * (_e932 - 0.5f)) + (0.05f * (_e935 - 0.5f))));
param_199 = (_e945 + _e930);
param_200 = (_e945 - _e930);
param_201 = _e949;
let _e952 = clS_f((&param_199), (&param_200), (&param_201));
let _e958 = clN[1i];
let _e960 = clN[4i];
param_202 = 0.28f;
param_203 = 0.42f;
param_204 = ((_e958 * 0.6f) + (_e960 * 0.4f));
let _e963 = clS_f((&param_202), (&param_203), (&param_204));
let _e966 = clN[2i];
param_205 = (0.02f + _e930);
param_206 = 0f;
param_207 = abs((abs((_e949 - (0.17f * _e966))) - 0.05f));
let _e972 = clS_f((&param_205), (&param_206), (&param_207));
param_208 = 0.4f;
param_209 = 0.6f;
let _e974 = clN[4i];
param_210 = _e974;
let _e975 = clS_f((&param_208), (&param_209), (&param_210));
let _e978 = clN[5i];
let _e981 = clN[3i];
let _e986 = clIce;
let _e996 = given.uOwn[6i];
let _e1004 = clN[5i];
let _e1007 = clLit;
let _e1010 = clSun;
let _e1012 = given.uPad;
let _e1016 = (*p_4);
let _e1019 = length(((_e1016 - vec2<f32>(-0.5f, 0.4f)) * vec2<f32>(1f, 1.6f)));
let _e1024 = clN[5i];
let _e1028 = ((mix(_e913, (vec3<f32>(0.97f, 0.95f, 0.91f) * ((0.86f + (0.14f * _e978)) + (0.08f * _e981))), vec3(((((0.88f * max(((_e952 * min(1f, ((3f * _e945) / (_e930 + 0.001f)))) * _e963), ((0.5f * _e972) * _e975))) * (1f - (0.4f * _e986))) * (1f - (0.9f * abs(_e690)))) * (1f - (0.75f * max(-(_e996), 0f)))))) * (_e1007 * (0.95f + (0.1f * _e1004)))) + (((_e1010 * (0.1f + (0.2f * _e1012))) * exp((_e1019 * -2.5f))) * (0.6f + (0.6f * _e1024))));
let _e1031 = clClear;
let _e1034 = mix(_e1028, ((_e1028 * _e1028) * 1.12f), vec3((0.8f * _e1031)));
let _e1035 = clFog;
let _e1038 = (_e1034 * mix(vec3<f32>(0.42f, 0.5f, 0.56f), vec3<f32>(0.6f, 0.64f, 0.68f), vec3(_e1035)));
let _e1039 = (*p_4);
param_211 = _e1039;
param_212 = 1.6f;
param_213 = 0.8f;
clPeople_f((&param_211), (&param_212), (&param_213));
let _e1040 = clDim;
let _e1044 = clW;
let _e1045 = clHitAt;
let _e1050 = given.uHits;
let _e1053 = ((length((_e1044 - _e1045)) - 0.07f) - (0.55f * (1f - _e1050)));
let _e1054 = clLit;
let _e1063 = clPaint_f();
let _e1064 = clCover;
let _e1068 = given.uCue;
let _e1070 = (1f - _e1068);
let _e1072 = clPx;
let _e1074 = clCam;
let _e1076 = clD;
let _e1077 = clD;
let _e1080 = ((((0.6f * _e1072) * _e1074) / (_e1076 * _e1077)) * 15.624999f);
let _e1081 = clW;
let _e1083 = given.uSpace;
param_214 = (_e1081 - (vec2<f32>(0.075f, -0.1f) * ((0.8f + (0.4f * _e1083)) + (0.5f * ((4f * _e1068) * _e1070)))));
let _e1090 = clFlight_f((&param_214), (&param_215));
let _e1091 = param_215;
of_1 = _e1091;
g = _e1090;
let _e1094 = g[3u];
param_216 = _e1090.xy;
let _e1099 = of_1[0u];
param_217 = _e1099;
param_218 = (_e1080 + 0.05f);
let _e1100 = clWings_f((&param_216), (&param_217), (&param_218), (&param_219), (&param_220));
let _e1104 = clW;
param_221 = _e1104;
let _e1105 = clFlight_f((&param_221), (&param_222));
let _e1106 = param_222;
of_1 = _e1106;
g = _e1105;
let _e1107 = g[3u];
param_223 = _e1105.xy;
let _e1109 = of_1[0u];
param_224 = _e1109;
param_225 = _e1080;
let _e1110 = clWings_f((&param_223), (&param_224), (&param_225), (&param_226), (&param_227));
let _e1111 = param_226;
let _e1112 = param_227;
let _e1115 = g[2u];
let _e1119 = of_1[1u];
param_228 = _e1119;
let _e1120 = kindColour_f((&param_228));
let _e1121 = of_1[1u];
param_229 = min(_e1121, 4f);
let _e1123 = clVolAt_f((&param_229));
let _e1126 = given.uEnergy;
let _e1131 = clYoung;
let _e1135 = clSleek;
let _e1139 = clYoung;
param_230 = 0.12f;
param_231 = 0.3f;
param_232 = _e1112;
let _e1143 = clS_f((&param_230), (&param_231), (&param_232));
let _e1147 = clLit;
let _e1149 = clDark;
param_233 = (0.5f - _e1080);
param_234 = (0.6f + _e1080);
param_235 = _e1112;
let _e1152 = clS_f((&param_233), (&param_234), (&param_235));
let _e1157 = (*p_4)[0u];
let _e1160 = ((_e1157 - 0.45f) + (1.4f * _e1070));
let _e1161 = clLit;
let _e1173 = clLow;
let _e1174 = clLit;
let _e1176 = clFog;
let _e1177 = clNight;
let _e1182 = clN[6i];
let _e1184 = clN[4i];
param_236 = 0.2f;
param_237 = 0.8f;
param_238 = ((_e1182 * 0.7f) + (0.3f * _e1184));
let _e1187 = clS_f((&param_236), (&param_237), (&param_238));
param_239 = 0f;
param_240 = 0.5f;
let _e1191 = (*p_4)[1u];
param_241 = _e1191;
let _e1192 = clS_f((&param_239), (&param_240), (&param_241));
param_242 = -0.75f;
param_243 = 0.1f;
let _e1196 = (*p_4)[1u];
param_244 = _e1196;
let _e1197 = clS_f((&param_242), (&param_243), (&param_244));
let _e1200 = given.uMic;
param_245 = 0.35f;
param_246 = 0.8f;
let _e1202 = clN[6i];
param_247 = _e1202;
let _e1203 = clS_f((&param_245), (&param_246), (&param_247));
return mix(mix(mix(mix(mix(mix(_e1034, _e1038, vec3((0.75f * _e1040))), _e1054, vec3(((_e1050 * 0.7f) * exp(((-(_e1053) * _e1053) * 420f))))), _e1063, vec3(_e1064)), (_e1038 * 0.9f), vec3(((0.7f * _e1094) * _e1100))), mix(mix((mix(mix(mix(mix(mix(vec3<f32>(0.99f, 0.75f, 0.7f), vec3<f32>(0.95f, 0.55f, 0.53f), vec3(_e1115)), _e1120, vec3((0.08f + ((0.34f * _e1123) * _e1126)))), vec3<f32>(0.97f, 0.96f, 0.93f), vec3((_e1131 * 0.9f))), vec3<f32>(0.88f, 0.2f, 0.18f), vec3((_e1135 * 0.8f))), mix(vec3<f32>(0.83f, 0.27f, 0.27f), vec3<f32>(0.9f, 0.88f, 0.84f), vec3((_e1139 * 0.9f))), vec3((_e1111 * _e1143))) * _e1147), _e1149, vec3((_e1111 * _e1152))), (vec3<f32>(1f, 0.95f, 0.92f) * _e1161), vec3(((0.85f * _e1068) * exp(((-(_e1160) * _e1160) * 5f))))), vec3((_e1107 * _e1110))), mix(_e1173, _e1174, vec3<f32>(0.72f, 0.72f, 0.72f)), vec3((clamp(((((_e1176 * (1f - (0.4f * _e1177))) * ((0.12f + (1.1f * _e1187)) + (0.25f * _e1192))) * _e1197) + ((0.35f * _e1200) * _e1203)), 0f, 1f) * 0.75f)));
}
fn clOne_f(p_5: ptr<function, vec2<f32>>, w_5: ptr<function, vec2<f32>>, seed: ptr<function, f32>, here_2: ptr<function, f32>) {
var b_5: vec2<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: vec3<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
let _e544 = clCam;
let _e546 = (*w_5)[1u];
let _e547 = (_e544 / _e546);
let _e548 = clTall;
let _e549 = clCam;
let _e551 = ((_e548 / _e549) * _e547);
let _e553 = (*p_5)[0u];
let _e555 = (*w_5)[0u];
let _e556 = (*w_5)[1u];
let _e559 = clD;
let _e563 = (vec2<f32>((_e553 - (_e555 / _e556)), (_e547 - _e559)) / vec2(_e551));
b_5 = _e563;
let _e565 = b_5[0u];
let _e567 = b_5[1u];
let _e570 = clPx;
param_248 = vec2<f32>(_e565, -(_e567));
let _e572 = (*here_2);
param_249 = _e572;
param_250 = 3.6f;
param_251 = 0.4f;
param_252 = (_e570 / _e551);
clShade_f((&param_248), (&param_249), (&param_250), (&param_251), (&param_252));
let _e573 = (*here_2);
if (_e573 > 0.02f) {
let _e576 = given.uTime;
let _e578 = (*seed);
let _e583 = b_5[1u];
let _e587 = (*seed);
param_253 = (_e563 + vec2<f32>(((0.05f * sin(((_e576 * 1.1f) + (_e578 * 9f)))) * _e583), 0f));
param_254 = -0.5f;
param_255 = fract((vec3<f32>(0.37f, 0.71f, 0.13f) * _e587));
let _e590 = (*here_2);
param_256 = _e590;
param_257 = _e551;
param_258 = 0f;
clOffer_f((&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258));
}
return;
}
fn clPath_f(z: ptr<function, f32>) -> f32 {
let _e529 = (*z);
let _e530 = (_e529 - 3.2f);
return ((-0.2f - (_e530 * 0.3125f)) + (0.42f * sin((_e530 * 0.6818181f))));
}
fn noise_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
let _e534 = (*p_6);
let _e535 = floor(_e534);
let _e536 = (*p_6);
let _e537 = fract(_e536);
f = ((_e537 * _e537) * (vec2<f32>(3f, 3f) - (_e537 * 2f)));
param_259 = _e535;
let _e542 = hash21_f((&param_259));
param_260 = (_e535 + vec2<f32>(1f, 0f));
let _e544 = hash21_f((&param_260));
let _e546 = f[0u];
param_261 = (_e535 + vec2<f32>(0f, 1f));
let _e549 = hash21_f((&param_261));
param_262 = (_e535 + vec2<f32>(1f, 1f));
let _e551 = hash21_f((&param_262));
let _e552 = f[0u];
let _e555 = f[1u];
return mix(mix(_e542, _e544, _e546), mix(_e549, _e551, _e552), _e555);
}
fn clRaft_f(w_6: ptr<function, vec2<f32>>) -> f32 {
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
let _e534 = (*w_6);
param_263 = ((_e534 * 2.2f) + vec2<f32>(4f, 4f));
let _e537 = noise_f((&param_263));
let _e538 = (*w_6);
param_264 = (_e538 * 7f);
let _e540 = noise_f((&param_264));
let _e543 = (*w_6);
param_265 = _e543;
let _e544 = clDeep_f((&param_265));
let _e549 = (*w_6);
param_266 = ((_e549 * vec2<f32>(1.25f, 1.7f)) + vec2<f32>(9f, 9f));
let _e552 = noise_f((&param_266));
let _e553 = (*w_6);
param_267 = (_e553 * 4f);
let _e555 = noise_f((&param_267));
return max(((_e544 + 0.2f) + (0.5f * ((_e537 + (0.25f * _e540)) - 0.6f))), (((_e552 + (0.3f * _e555)) - 0.86f) * 1.6f));
}
fn clSky_f(p_7: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>) -> vec3<f32> {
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
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: vec2<f32>;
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
var phi_6313_: f32;
var phi_6312_: f32;
var phi_6305_: f32;
var phi_6304_: i32;
var local_15: f32;
var local_16: f32;
var phi_6311_: f32;
var phi_6308_: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
let _e565 = (*p_7);
let _e566 = (*sun);
let _e568 = length((_e565 - _e566));
let _e570 = (*p_7)[1u];
let _e571 = clHor;
let _e572 = (_e570 - _e571);
let _e574 = (*p_7)[0u];
let _e575 = (_e574 + 0.27f);
let _e576 = clNight;
let _e579 = clGold;
let _e581 = mix(mix(vec3<f32>(0.72f, 0.8f, 0.87f), vec3<f32>(0.05f, 0.09f, 0.2f), vec3(_e576)), vec3<f32>(0.62f, 0.6f, 0.74f), vec3(_e579));
let _e583 = clClear;
let _e586 = clLow;
let _e587 = clLit;
param_268 = 0f;
param_269 = 0.2f;
param_270 = _e572;
let _e589 = clS_f((&param_268), (&param_269), (&param_270));
let _e592 = clSun;
let _e599 = clSun;
let _e601 = clPx;
let _e603 = clPx;
param_271 = (0.013f + _e601);
param_272 = (0.013f - _e603);
param_273 = _e568;
let _e605 = clS_f((&param_271), (&param_272), (&param_273));
let _e607 = clFog;
let _e611 = mix(mix(mix(mix(_e586, _e587, vec3<f32>(0.75f, 0.75f, 0.75f)), mix(_e581, (_e581 * vec3<f32>(0.5f, 0.68f, 0.86f)), vec3(_e583)), vec3(_e589)), _e592, vec3((0.75f * exp((_e568 * -5f))))), mix(_e599, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(((0.85f * _e605) * (1f - _e607))));
let _e622 = (abs((fract((_e575 * 17f)) - 0.5f)) + (0.6f * abs((fract(((_e575 * 41f) + 0.3f)) - 0.5f))));
let _e632 = (min(min((0.062f + (0.12f * _e575)), ((-0.120000005f - _e574) * 0.8f)), ((_e574 + 0.4f) * 1.6f)) + (0.009f * _e622));
let _e642 = (*p_7)[0u];
let _e646 = (*p_7)[0u];
let _e651 = max(max(_e632, (min((0.034f - (0.05f * (_e574 + 0.07000001f))), ((_e574 + 0.20000002f) * 0.5f)) + (0.004f * _e622))), (0.008f + ((0.003f * sin((_e642 * 23f))) * sin((_e646 * 9f)))));
let _e668 = abs((fract(((_e575 * 13f) + (_e572 * 21f))) - 0.5f));
let _e670 = clShadow;
let _e671 = clLit;
let _e673 = (_e668 * 0.6f);
let _e677 = clLow;
let _e678 = clLit;
let _e682 = clPx;
let _e684 = clPx;
param_274 = _e684;
param_275 = -(_e682);
param_276 = (((_e575 + (0.75f * _e572)) - 0.03f) + (0.016f * abs((fract(((_e572 * 31f) + (_e575 * 9f))) - 0.5f))));
let _e685 = clS_f((&param_274), (&param_275), (&param_276));
param_277 = 0f;
param_278 = 0.004f;
param_279 = (_e632 - 0.011f);
let _e687 = clS_f((&param_277), (&param_278), (&param_279));
let _e693 = given.uOwn[7i];
phi_6311_ = _e651;
phi_6308_ = _e611;
if (_e693 > 0f) {
let _e695 = (*p_7)[0u];
phi_6313_ = ((_e695 * 1.35f) + 2.63f);
phi_6312_ = 0.5f;
phi_6305_ = 0f;
phi_6304_ = 0i;
loop {
let _e699 = phi_6313_;
let _e701 = phi_6312_;
let _e703 = phi_6305_;
let _e705 = phi_6304_;
local_15 = _e703;
local_16 = _e703;
if (_e705 < 5i) {
local_17 = ((_e699 * 2.03f) + 0.31f);
local_18 = (_e701 * 0.48f);
local_19 = (_e703 + (_e701 * abs(((fract(_e699) * 2f) - 1f))));
continue;
} else {
break;
}
continuing {
let _e807 = local_17;
phi_6313_ = _e807;
let _e810 = local_18;
phi_6312_ = _e810;
let _e813 = local_19;
phi_6305_ = _e813;
phi_6304_ = (_e705 + 1i);
}
}
let _e718 = local_15;
let _e721 = local_16;
let _e724 = max(_e693, 0f);
param_280 = -1.5f;
param_281 = 0f;
let _e726 = (*p_7)[0u];
param_282 = _e726;
let _e727 = clS_f((&param_280), (&param_281), (&param_282));
let _e729 = ((((0.1f + ((0.46f * _e718) * _e721)) * _e724) * _e727) + 0.02f);
let _e731 = (_e572 / max(_e729, 0.01f));
let _e732 = (*p_7)[0u];
param_283 = vec2<f32>(((_e732 * 13f) + (_e572 * 9f)), (_e572 * 5f));
let _e738 = noise_f((&param_283));
let _e740 = (*p_7)[0u];
param_284 = vec2<f32>(((_e740 * 31f) - (_e572 * 34f)), (_e572 * 12f));
let _e746 = noise_f((&param_284));
let _e748 = ((_e738 * 0.6f) + (_e746 * 0.4f));
let _e749 = clDark;
let _e751 = clShadow;
let _e752 = clLit;
param_285 = 0.3f;
param_286 = 0.7f;
param_287 = _e748;
let _e753 = clS_f((&param_285), (&param_286), (&param_287));
param_288 = 0.5f;
param_289 = 0.62f;
param_290 = ((_e748 + (0.16f * _e731)) - 0.05f);
let _e761 = clS_f((&param_288), (&param_289), (&param_290));
let _e764 = clLow;
let _e765 = clLit;
param_291 = 0.5f;
param_292 = 0f;
param_293 = _e731;
let _e767 = clS_f((&param_291), (&param_292), (&param_293));
let _e772 = clPx;
let _e775 = clPx;
param_294 = _e775;
param_295 = -(_e772);
param_296 = (_e572 - _e729);
let _e776 = clS_f((&param_294), (&param_295), (&param_296));
let _e780 = clFog;
phi_6311_ = mix(_e651, -0.01f, _e724);
phi_6308_ = mix(_e611, mix(mix((_e749 * 1.3f), mix(_e751, _e752, vec3((0.45f + (0.4f * _e753)))), vec3(_e761)), mix(_e764, _e765, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((0.75f * _e767) + 0.1f))), vec3(((_e776 * clamp((8f * _e724), 0f, 1f)) * (1f - (0.8f * _e780)))));
}
let _e788 = phi_6311_;
let _e790 = phi_6308_;
let _e791 = clPx;
let _e794 = clPx;
param_297 = _e794;
param_298 = -(_e791);
param_299 = (_e572 - _e788);
let _e795 = clS_f((&param_297), (&param_298), (&param_299));
param_300 = 0f;
param_301 = 0.04f;
param_302 = _e572;
let _e796 = clS_f((&param_300), (&param_301), (&param_302));
let _e799 = clFog;
return mix(_e790, mix(mix(_e670, (vec3<f32>(0.5f, 0.69f, 0.84f) * _e671), vec3((0.4f + _e673))), mix(_e677, _e678, vec3((0.2f + _e673))), vec3((_e685 * _e687))), vec3(((_e795 * mix(0.55f, 0.95f, _e796)) * (1f - (0.8f * _e799)))));
}
fn clIceShelf_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var sun_1: vec2<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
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
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: vec2<f32>;
var param_336: f32;
var param_337: f32;
var param_338: vec2<f32>;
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
var param_353: f32;
var param_354: f32;
var param_355: f32;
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
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: vec2<f32>;
var param_380: vec2<f32>;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var sl: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var b_6: vec2<f32>;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: vec2<f32>;
var param_402: f32;
var param_403: vec3<f32>;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: vec2<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var phi_6314_: vec3<f32>;
var phi_6315_: vec3<f32>;
var phi_6316_: i32;
var phi_3215_: bool;
var phi_3223_: bool;
var phi_6319_: i32;
var phi_3310_: bool;
let _e651 = clHor;
let _e653 = vec2<f32>(-0.6f, (_e651 + 0.078f));
sun_1 = _e653;
let _e654 = clD;
if (_e654 < 0.004f) {
let _e656 = (*p_8);
param_303 = _e656;
param_304 = _e653;
let _e657 = clSky_f((&param_303), (&param_304));
return _e657;
}
param_305 = 0.03f;
param_306 = 0.5f;
let _e658 = clD;
param_307 = _e658;
let _e659 = clS_f((&param_305), (&param_306), (&param_307));
let _e661 = clN[0i];
param_308 = 0.02f;
param_309 = 0.2f;
let _e664 = clD;
param_310 = _e664;
let _e665 = clS_f((&param_308), (&param_309), (&param_310));
let _e668 = clN[1i];
let _e675 = clN[2i];
let _e679 = ((mix(0.5f, ((0.6f * _e661) + 0.2f), _e665) + (_e659 * ((0.3f * _e668) - 0.15f))) + ((_e659 * _e659) * ((0.16f * _e675) - 0.08f)));
let _e680 = clLow;
let _e681 = clLit;
let _e683 = given.uHigh;
param_311 = 0.3f;
param_312 = 0.75f;
param_313 = _e679;
let _e686 = clS_f((&param_311), (&param_312), (&param_313));
let _e691 = clSun;
let _e692 = (*p_8);
let _e695 = length(((_e692 - _e653) * vec2<f32>(1f, 0.7f)));
let _e702 = clN[2i];
let _e704 = clN[1i];
let _e707 = clN[3i];
let _e712 = clLit;
let _e714 = clBare;
let _e715 = clN[0i];
let _e716 = clN[2i];
param_314 = 0.03f;
param_315 = 0.2f;
let _e719 = clD;
param_316 = _e719;
let _e720 = clS_f((&param_314), (&param_315), (&param_316));
param_317 = 0.66f;
param_318 = 0.54f;
param_319 = mix(0.58f, (_e715 + (0.1f * _e716)), _e720);
let _e722 = clS_f((&param_317), (&param_318), (&param_319));
let _e726 = clPx;
let _e728 = clCam;
let _e730 = clD;
let _e731 = clD;
let _e733 = (((1.6f * _e726) * _e728) / (_e730 * _e731));
let _e734 = clN[0i];
let _e735 = clN[1i];
let _e740 = clN[3i];
let _e741 = clN[2i];
let _e746 = min(abs(((_e734 + (0.12f * _e735)) - 0.5f)), abs(((_e740 + (0.1f * _e741)) - 0.5f)));
let _e749 = clLit;
let _e751 = clLit;
param_320 = (0.012f + _e733);
param_321 = 0f;
param_322 = _e746;
let _e753 = clS_f((&param_320), (&param_321), (&param_322));
let _e757 = clIce;
let _e760 = mix(mix(mix(mix(_e680, _e681, vec3((0.3f + ((0.6f + (0.2f * _e683)) * _e686)))), _e691, vec3((0.35f * exp((_e695 * -2.2f))))), (mix(vec3<f32>(0.15f, 0.145f, 0.15f), vec3<f32>(0.44f, 0.41f, 0.38f), vec3(((0.6f * _e702) + ((0.5f * _e704) * _e707)))) * _e712), vec3((_e714 * _e722))), mix((mix(vec3<f32>(0.16f, 0.42f, 0.57f), vec3<f32>(0.5f, 0.74f, 0.82f), vec3(_e679)) * _e749), _e751, vec3((_e753 * 0.8f))), vec3((_e757 * 0.85f)));
let _e761 = clShadow;
let _e763 = clBare;
let _e764 = clIce;
clShadow = mix(_e761, (_e760 * 0.4f), vec3(max(_e763, (0.6f * _e764))));
let _e771 = given.uOwn[6i];
phi_6314_ = _e760;
if (_e771 < 0f) {
let _e773 = clW;
let _e774 = clMid;
let _e776 = clRad;
let _e779 = clN[3i];
let _e783 = clN[1i];
let _e786 = ((length(((_e773 - _e774) / _e776)) + (0.06f * (_e779 - 0.5f))) + (0.05f * (_e783 - 0.5f)));
let _e787 = clN[0i];
param_323 = 0f;
param_324 = 0.4f;
param_325 = _e786;
let _e789 = clS_f((&param_323), (&param_324), (&param_325));
let _e794 = clLit;
let _e796 = clLit;
param_326 = (0.03f + _e733);
param_327 = 0f;
param_328 = _e746;
let _e798 = clS_f((&param_326), (&param_327), (&param_328));
let _e803 = max(-(_e771), 0f);
param_329 = 0.36f;
param_330 = 0.33f;
param_331 = _e786;
let _e804 = clS_f((&param_329), (&param_330), (&param_331));
let _e808 = clLit;
param_332 = 0.03f;
param_333 = 0f;
param_334 = abs((_e786 - 0.35f));
let _e812 = clS_f((&param_332), (&param_333), (&param_334));
phi_6314_ = mix(mix(_e760, mix((mix(vec3<f32>(0.1f, 0.24f, 0.36f), vec3<f32>(0.3f, 0.55f, 0.68f), vec3(((0.6f * _e787) + (0.4f * _e789)))) * _e794), _e796, vec3((0.5f * _e798))), vec3((_e803 * _e804))), _e808, vec3(((_e803 * 0.7f) * _e812)));
}
let _e817 = phi_6314_;
let _e820 = given.uOwn[7i];
phi_6315_ = _e817;
if (_e820 < 0f) {
let _e822 = clW;
param_335 = _e822;
let _e823 = clRaft_f((&param_335));
let _e824 = clD;
let _e826 = clD;
let _e831 = (*p_8)[0u];
param_336 = _e831;
param_337 = max(((_e824 - 0.012f) - (0.05f * _e826)), 0.004f);
let _e832 = clGround_f((&param_336), (&param_337));
param_338 = _e832;
let _e833 = clRaft_f((&param_338));
let _e834 = clPx;
let _e836 = clCam;
let _e838 = clD;
let _e839 = clD;
let _e841 = (((1.5f * _e834) * _e836) / (_e838 * _e839));
let _e842 = (0.006f + _e841);
let _e843 = clDark;
let _e845 = clLow;
let _e846 = clShadow;
let _e848 = clD;
let _e853 = clN[2i];
let _e856 = clN[5i];
param_339 = 0.45f;
param_340 = 0.75f;
param_341 = (0.5f * (_e853 + _e856));
let _e860 = clS_f((&param_339), (&param_340), (&param_341));
let _e865 = clSun;
let _e866 = (*p_8)[0u];
let _e868 = sun_1[0u];
let _e870 = abs((_e866 - _e868));
let _e875 = clN[2i];
let _e877 = clN[1i];
param_342 = 0.45f;
param_343 = 0.7f;
param_344 = ((_e875 * 0.6f) + (_e877 * 0.4f));
let _e880 = clS_f((&param_342), (&param_343), (&param_344));
let _e882 = clD;
let _e889 = clLit;
param_345 = -0.16f;
param_346 = 0f;
param_347 = _e823;
let _e891 = clS_f((&param_345), (&param_346), (&param_347));
let _e895 = clN[3i];
let _e898 = clLit;
let _e901 = (-0.006f - _e841);
param_348 = _e901;
param_349 = _e842;
param_350 = _e833;
let _e902 = clS_f((&param_348), (&param_349), (&param_350));
let _e904 = mix(mix(mix(mix((_e843 * vec3<f32>(0.35f, 0.55f, 0.75f)), mix(_e845, _e846, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((0.75f * exp((_e848 * -5f))) + (0.18f * _e860)))), _e865, vec3((((0.6f * exp((_e870 * -7f))) * _e880) * exp((_e882 * -2f))))), (vec3<f32>(0.2f, 0.5f, 0.62f) * _e889), vec3((0.45f * _e891))), ((mix(vec3<f32>(0.22f, 0.5f, 0.66f), vec3<f32>(0.6f, 0.8f, 0.88f), vec3(_e895)) * _e898) * 0.85f), vec3(_e902));
param_351 = _e842;
param_352 = _e901;
param_353 = _e823;
let _e905 = clS_f((&param_351), (&param_352), (&param_353));
let _e907 = max(-(_e820), 0f);
let _e911 = clShadow;
param_354 = _e842;
param_355 = _e901;
param_356 = _e823;
let _e913 = clS_f((&param_354), (&param_355), (&param_356));
clShadow = mix(_e911, (_e904 * 0.5f), vec3((_e913 * _e907)));
phi_6315_ = mix(_e817, _e904, vec3((_e905 * _e907)));
}
let _e918 = phi_6315_;
let _e920 = clW[0u];
let _e922 = clW[1u];
param_357 = _e922;
let _e923 = clPath_f((&param_357));
let _e925 = abs((_e920 - _e923));
param_358 = 2.9f;
param_359 = 3.6f;
let _e926 = clW[1u];
param_360 = _e926;
let _e927 = clS_f((&param_358), (&param_359), (&param_360));
param_361 = 13f;
param_362 = 10.5f;
let _e928 = clW[1u];
param_363 = _e928;
let _e929 = clS_f((&param_361), (&param_362), (&param_363));
let _e932 = max(-(_e820), 0f);
let _e933 = abs(_e771);
let _e935 = (1f - max(_e932, _e933));
let _e937 = clShadow;
let _e939 = clPx;
let _e941 = clW[1u];
param_364 = (0.05f + ((2f * _e939) * _e941));
param_365 = 0f;
param_366 = _e925;
let _e944 = clS_f((&param_364), (&param_365), (&param_366));
let _e949 = given.uTravel;
let _e950 = (_e949 * 0.02f);
let _e951 = clD;
let _e952 = clCam;
phi_6316_ = 3i;
loop {
let _e960 = phi_6316_;
if (_e960 >= 0i) {
let _e962 = (_e925 > 0.32f);
phi_3215_ = _e962;
if !(_e962) {
phi_3215_ = (_e820 < -0.9f);
}
let _e966 = phi_3215_;
phi_3223_ = _e966;
if !(_e966) {
phi_3223_ = (_e933 > 0.9f);
}
let _e970 = phi_3223_;
if _e970 {
break;
}
let _e972 = ((ceil(((log((_e951 / _e952)) * 11.764706f) - _e950)) - 2f) + f32(_e960));
let _e975 = exp((-0.085f * (_e972 + _e950)));
param_367 = ((_e972 * 0.37f) + 0.2f);
let _e978 = hash11_f((&param_367));
param_368 = _e975;
let _e979 = clPath_f((&param_368));
param_369 = 2.9f;
param_370 = 3.4f;
param_371 = _e975;
let _e985 = clS_f((&param_369), (&param_370), (&param_371));
param_372 = 13f;
param_373 = 11f;
param_374 = _e975;
let _e986 = clS_f((&param_372), (&param_373), (&param_374));
let _e991 = (*p_8);
param_375 = _e991;
param_376 = vec2<f32>((_e979 + (0.05f * (_e978 - 0.5f))), _e975);
param_377 = (_e978 * 7f);
param_378 = (((_e985 * _e986) * step(0.12f, _e978)) * _e935);
clOne_f((&param_375), (&param_376), (&param_377), (&param_378));
continue;
} else {
break;
}
continuing {
phi_6316_ = (_e960 - 1i);
}
}
phi_6319_ = 0i;
loop {
let _e994 = phi_6319_;
if (_e994 < 5i) {
let _e997 = (*p_8)[0u];
let _e998 = (_e997 > 0.1f);
phi_3310_ = _e998;
if !(_e998) {
let _e1000 = clW[1u];
phi_3310_ = (abs((_e1000 - 1.75f)) > 0.5f);
}
let _e1005 = phi_3310_;
if _e1005 {
break;
}
let _e1006 = f32(_e994);
let _e1007 = step(2.5f, _e1006);
let _e1023 = given.uKeys;
let _e1027 = (*p_8);
param_379 = _e1027;
param_380 = mix(vec2<f32>((-0.5f + (0.23f * _e1006)), (2.05f - (0.24f * _e1006))), vec2<f32>((-1.11f + (0.06f * _e1006)), (1.77f - (0.05f * _e1006))), vec2(_e1007));
param_381 = ((_e1006 * 2.3f) + 0.4f);
param_382 = (mix(_e1023, 1f, _e1007) * (1f - _e932));
clOne_f((&param_379), (&param_380), (&param_381), (&param_382));
continue;
} else {
break;
}
continuing {
phi_6319_ = (_e994 + 1i);
}
}
let _e1030 = fract((_e949 * 0.007f));
param_383 = 0f;
param_384 = 0.1f;
param_385 = _e1030;
let _e1031 = clS_f((&param_383), (&param_384), (&param_385));
param_386 = 1f;
param_387 = 0.85f;
param_388 = _e1030;
let _e1032 = clS_f((&param_386), (&param_387), (&param_388));
let _e1035 = ((_e1031 * _e1032) * (1f - _e932));
sl = vec2<f32>(mix(-1.75f, -0.7f, _e1030), 2.25f);
let _e1039 = sl[0u];
let _e1044 = sl[1u];
sl[1u] = (_e1044 + (0.12f * sin((_e1039 * 2f))));
let _e1046 = clW[1u];
let _e1048 = clW[0u];
let _e1054 = clD;
let _e1056 = clD;
let _e1058 = clCam;
let _e1060 = clShadow;
let _e1062 = clPx;
param_389 = (0.004f + _e1062);
param_390 = 0.001f;
param_391 = (((abs(((_e1046 - 2.25f) - (0.12f * sin((_e1048 * 2f))))) * _e1054) * _e1056) / _e1058);
let _e1064 = clS_f((&param_389), (&param_390), (&param_391));
let _e1066 = sl[0u];
let _e1068 = sl[0u];
param_392 = _e1068;
param_393 = (_e1066 - 0.04f);
let _e1069 = clW[0u];
param_394 = _e1069;
let _e1070 = clS_f((&param_392), (&param_393), (&param_394));
param_395 = -1.9f;
param_396 = -1.5f;
let _e1072 = clW[0u];
param_397 = _e1072;
let _e1073 = clS_f((&param_395), (&param_396), (&param_397));
let _e1077 = clCam;
let _e1078 = sl[1u];
let _e1079 = (_e1077 / _e1078);
let _e1080 = clTall;
let _e1081 = clCam;
let _e1083 = ((_e1080 / _e1081) * _e1079);
let _e1085 = (*p_8)[0u];
let _e1086 = sl[0u];
let _e1087 = sl[1u];
let _e1090 = clD;
let _e1094 = (vec2<f32>((_e1085 - (_e1086 / _e1087)), (_e1079 - _e1090)) / vec2(_e1083));
b_6 = (_e1094 - vec2<f32>(0f, 0.16f));
let _e1096 = clDim;
param_398 = 0.1f;
param_399 = -0.1f;
param_400 = ((length(((_e1094 - vec2<f32>(0.5f, -0.060000002f)) * vec2<f32>(1f, 7.692308f))) - 1f) * 0.2f);
let _e1103 = clS_f((&param_398), (&param_399), (&param_400));
clDim = max(_e1096, ((0.9f * _e1035) * _e1103));
let _e1107 = b_6[1u];
let _e1110 = b_6[0u];
param_401 = vec2<f32>((0.03f - _e1107), (_e1110 + 0.5f));
param_402 = -0.5f;
param_403 = vec3<f32>(0.3f, 0.62f, 0f);
param_404 = _e1035;
param_405 = _e1083;
param_406 = 0f;
clOffer_f((&param_401), (&param_402), (&param_403), (&param_404), (&param_405), (&param_406));
let _e1113 = clShadow;
let _e1116 = given.uOwn[2i];
let _e1120 = clWave;
let _e1124 = (*p_8);
param_407 = _e1124;
param_408 = 3.6f;
param_409 = 0.4f;
clPeople_f((&param_407), (&param_408), (&param_409));
let _e1125 = clShadow;
param_410 = -0.1f;
param_411 = 0.2f;
let _e1126 = clHere;
param_412 = _e1126;
let _e1127 = clS_f((&param_410), (&param_411), (&param_412));
let _e1130 = clDim;
let _e1131 = clClear;
param_413 = 0f;
param_414 = 0.2f;
let _e1135 = clHere;
param_415 = _e1135;
let _e1136 = clS_f((&param_413), (&param_414), (&param_415));
let _e1141 = clPaint_f();
let _e1142 = clCover;
let _e1145 = clLow;
let _e1146 = clLit;
let _e1148 = clD;
let _e1151 = given.uSpace;
let _e1157 = clFog;
let _e1158 = clD;
let _e1169 = clLit;
let _e1170 = clSun;
param_416 = 0.1f;
param_417 = 0.9f;
let _e1172 = clHere;
param_418 = _e1172;
let _e1173 = clS_f((&param_416), (&param_417), (&param_418));
let _e1175 = clN[4i];
let _e1178 = clN[5i];
param_419 = 0.35f;
param_420 = 0.75f;
param_421 = ((_e1175 * 0.65f) + (_e1178 * 0.35f));
let _e1181 = clS_f((&param_419), (&param_420), (&param_421));
let _e1184 = given.uPad;
let _e1188 = given.uMic;
let _e1192 = clClear;
return mix(mix(mix(mix(mix(mix(mix(_e918, _e937, vec3(((0.3f * ((_e927 * _e929) * _e935)) * _e944))), _e1060, vec3(((((0.45f * _e1035) * _e1064) * _e1070) * _e1073))), _e1113, vec3(((max(-(_e1116), 0f) * 0.6f) * _e1120))), (_e1125 * mix(1f, 0.55f, _e1127)), vec3(max((_e1130 * (0.75f + (0.15f * _e1131))), (0.85f * _e1136)))), _e1141, vec3(_e1142)), mix(_e1145, _e1146, vec3<f32>(0.82f, 0.82f, 0.82f)), vec3(clamp(((0.6f * exp((-(_e1148) * (26f - (12f * _e1151))))) + (_e1157 * (0.2f + (0.8f * exp((_e1158 * -4f)))))), 0f, 1f))), mix(_e1169, _e1170, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((((_e1173 * _e1181) * ((0.35f + (0.45f * _e1184)) + (0.3f * _e1188))) * (1f - (0.8f * _e1192)))));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec2<f32>;
var param_426: vec2<f32>;
var param_427: f32;
var param_428: vec2<f32>;
var param_429: vec2<f32>;
var param_430: vec2<f32>;
var param_431: vec2<f32>;
var param_432: vec2<f32>;
var param_433: vec2<f32>;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: vec2<f32>;
var phi_6396_: vec2<f32>;
var phi_6397_: vec2<f32>;
var phi_6398_: vec2<f32>;
var phi_6399_: vec2<f32>;
var phi_6400_: vec2<f32>;
var phi_6401_: vec2<f32>;
var phi_6402_: vec2<f32>;
var phi_6403_: vec3<f32>;
let _e547 = given.uOwn[0i];
clNight = max(-(_e547), 0f);
clGold = max(_e547, 0f);
let _e553 = given.uOwn[1i];
clClear = max(-(_e553), 0f);
clFog = max(_e553, 0f);
let _e559 = given.uOwn[3i];
clBare = max(-(_e559), 0f);
clIce = max(_e559, 0f);
let _e565 = given.uOwn[5i];
clYoung = max(-(_e565), 0f);
clSleek = max(_e565, 0f);
let _e571 = given.uRes[1u];
clPx = (1f / _e571);
clB = vec2<f32>(0f, 0f);
clRn = vec3<f32>(0f, 0f, 0f);
clBest = 0f;
clDeepOf = 0f;
clSize = 1f;
clCover = 0f;
clDim = 0f;
let _e575 = given.uOwn[4i];
let _e576 = max(_e575, 0f);
let _e578 = max(-(_e575), 0f);
let _e581 = given.uOwn[2i];
clMany = (1f + (_e581 * select(0.85f, 0.8f, (_e581 > 0f))));
let _e586 = clNight;
let _e589 = clGold;
clLit = mix(mix(vec3<f32>(0.97f, 0.955f, 0.93f), vec3<f32>(0.4f, 0.5f, 0.66f), vec3(_e586)), vec3<f32>(1f, 0.82f, 0.66f), vec3(_e589));
let _e592 = clNight;
let _e595 = clGold;
clLow = mix(mix(vec3<f32>(0.68f, 0.76f, 0.86f), vec3<f32>(0.12f, 0.17f, 0.3f), vec3(_e592)), vec3<f32>(0.6f, 0.55f, 0.74f), vec3(_e595));
let _e598 = clNight;
let _e601 = clGold;
clShadow = mix(mix(vec3<f32>(0.42f, 0.55f, 0.73f), vec3<f32>(0.05f, 0.08f, 0.17f), vec3(_e598)), vec3<f32>(0.4f, 0.36f, 0.6f), vec3(_e601));
let _e604 = clNight;
let _e607 = clGold;
clSun = mix(mix(vec3<f32>(1f, 0.95f, 0.84f), vec3<f32>(0.8f, 0.88f, 1f), vec3(_e604)), vec3<f32>(1f, 0.7f, 0.42f), vec3(_e607));
let _e610 = clClear;
let _e614 = given.uTone;
let _e618 = clShadow;
clShadow = (_e618 * (mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.6f, 0.85f), vec3(_e610)) * (1.1f - (0.2f * _e614))));
let _e620 = clSun;
let _e621 = clSun;
clSun = mix(_e620, (_e621 * vec3<f32>(1f, 0.94f, 0.84f)), vec3(_e614));
let _e625 = clNight;
clDark = (vec3<f32>(0.1f, 0.12f, 0.175f) * (1f - (0.6f * _e625)));
let _e630 = given.uVar;
let _e631 = (_e630 < 0.5f);
if _e631 {
clCam = ((1f + (0.8f * _e576)) - (0.4f * _e578));
let _e642 = given.uOwn[7i];
clHor = (((0.37f + (0.4f * _e576)) - (0.13f * _e578)) - (0.24f * max(_e642, 0f)));
let _e646 = clSleek;
clTall = (0.067f * (1f + (0.25f * _e646)));
let _e650 = clClear;
clInner = (0.16f + (0.04f * _e650));
clMid = vec2<f32>(2f, 2.75f);
let _e654 = given.uLevel;
let _e656 = (1.05f - (0.1f * _e654));
clRad = ((vec2<f32>(2.2f, 1.72f) * _e656) * (1f + (_e581 * 0.6f)));
clHitAt = vec2<f32>((0.8f + (1.1f * min(_e581, 0f))), 2.1f);
let _e667 = given.uOwn[6i];
if (_e667 < 0f) {
let _e669 = clMid;
let _e672 = vec2(max(-(_e667), 0f));
clMid = mix(_e669, vec2<f32>(0.25f, 2.5f), _e672);
let _e674 = clRad;
clRad = mix(_e674, ((vec2<f32>(1.75f, 1.1f) * _e656) * (1f + (_e581 * 0.4f))), _e672);
}
if (_e642 < 0f) {
let _e685 = clMid[0u];
clMid[0u] = (_e685 - (1.1f * max(-(_e642), 0f)));
}
clFill = vec3<f32>(-0.05f, 0.12f, (1f + (0.12f * _e654)));
let _e690 = clYoung;
let _e692 = clSleek;
clBody = vec4<f32>(0f, 0.42f, mix(mix(0.205f, 0.255f, _e690), 0.14f, _e692), 0.44f);
let _e695 = clYoung;
let _e698 = clSleek;
let _e701 = clYoung;
clHead = vec4<f32>(0.05f, (0.88f - (0.06f * _e695)), ((0.095f - (0.03f * _e698)) + (0.02f * _e701)), 0.11f);
let _e705 = clYoung;
clJoin = (0.13f - (0.08f * _e705));
clLimb = vec4<f32>(0.13f, 0.64f, 0.19f, 0.36f);
clThick = 0.032f;
} else {
clCam = ((1f + _e576) - (0.38f * _e578));
clHor = ((0.95f + (0.95f * _e576)) - (0.35f * _e578));
clTall = 0.043f;
clInner = 9f;
clMid = vec2<f32>(0f, 1.42f);
clRad = vec2<f32>(1.5f, 0.3f);
clHitAt = vec2<f32>(0.2f, 1f);
let _e716 = given.uLevel;
let _e719 = clMany;
let _e723 = given.uOwn[6i];
clFill = vec3<f32>(-0.1f, 1f, (((0.22f + (0.25f * _e716)) * _e719) * ((1f - (0.85f * max(-(_e723), 0f))) - (0.7f * max(_e723, 0f)))));
clBody = vec4<f32>(0f, 0.56f, 0.25f, 0.125f);
clHead = vec4<f32>(0.22f, 0.77f, 0.036f, 0.21f);
clJoin = 0.04f;
clLimb = vec4<f32>(0f, 0f, 0f, 0.5f);
clThick = 0.022f;
}
let _e733 = clHor;
let _e735 = (*p_9)[1u];
clD = max((_e733 - _e735), select(0.05f, -9f, _e631));
let _e739 = clD;
let _e742 = (*p_9)[0u];
param_422 = _e742;
param_423 = max(_e739, 0.004f);
let _e743 = clGround_f((&param_422), (&param_423));
clW = _e743;
param_424 = 0.35f;
let _e744 = rot_f((&param_424));
let _e745 = clW;
let _e746 = (_e744 * _e745);
let _e747 = clW;
let _e748 = clW;
let _e754 = (_e747 + (sin(((_e748.yx * vec2<f32>(5.1f, 4.3f)) + vec2<f32>(0f, 1.3f))) * 0.1f));
if _e631 {
let _e755 = clW;
phi_6396_ = ((_e755 * vec2<f32>(1.3f, 2.6f)) + vec2<f32>(3f, 3f));
} else {
let _e760 = given.uTime;
phi_6396_ = (((_e754 * 1.3f) + (vec2<f32>(0.0012f, 0.0006f) * _e760)) + vec2<f32>(4f, 4f));
}
let _e765 = phi_6396_;
param_425 = _e765;
let _e766 = noise_f((&param_425));
clN[0i] = _e766;
if _e631 {
phi_6397_ = (_e746 * vec2<f32>(3.2f, 11f));
} else {
phi_6397_ = ((_e754 * 2.7f) + vec2<f32>(9f, 9f));
}
let _e772 = phi_6397_;
param_426 = _e772;
let _e773 = noise_f((&param_426));
clN[1i] = _e773;
if _e631 {
phi_6398_ = (_e746 * vec2<f32>(9f, 34f));
} else {
param_427 = 0.6f;
let _e776 = rot_f((&param_427));
let _e777 = clW;
phi_6398_ = (((_e776 * _e777) * 5.9f) + vec2<f32>(2f, 2f));
}
let _e782 = phi_6398_;
param_428 = _e782;
let _e783 = noise_f((&param_428));
clN[2i] = _e783;
if _e631 {
let _e785 = clW;
phi_6399_ = ((_e785 * 3.1f) + vec2<f32>(11f, 11f));
} else {
let _e788 = clW;
phi_6399_ = (_e788 * 11f);
}
let _e791 = phi_6399_;
param_429 = _e791;
let _e792 = noise_f((&param_429));
clN[3i] = _e792;
if _e631 {
let _e794 = (*p_9)[0u];
let _e797 = given.uTime;
let _e800 = (*p_9)[1u];
phi_6400_ = vec2<f32>(((_e794 * 4f) - (_e797 * 0.02f)), ((_e800 * 7f) - (_e797 * 0.045f)));
} else {
let _e805 = clW;
phi_6400_ = ((_e805 * 2.3f) + vec2<f32>(8f, 8f));
}
let _e809 = phi_6400_;
param_430 = _e809;
let _e810 = noise_f((&param_430));
clN[4i] = _e810;
if _e631 {
let _e812 = (*p_9)[0u];
let _e815 = given.uTime;
let _e818 = (*p_9)[1u];
phi_6401_ = vec2<f32>(((_e812 * 9f) - (_e815 * 0.03f)), ((_e818 * 15f) - (_e815 * 0.08f)));
} else {
let _e823 = clW;
let _e826 = given.uTime;
phi_6401_ = ((_e823 * vec2<f32>(14f, 46f)) + vec2((_e826 * 0.03f)));
}
let _e831 = phi_6401_;
param_431 = _e831;
let _e832 = noise_f((&param_431));
clN[5i] = _e832;
if _e631 {
let _e834 = (*p_9)[0u];
let _e837 = given.uTime;
let _e840 = (*p_9)[1u];
let _e842 = (*p_9)[0u];
phi_6402_ = vec2<f32>(((_e834 * 4f) - (_e837 * 0.6f)), ((_e840 * 30f) + (_e842 * 5f)));
} else {
let _e846 = (*p_9)[0u];
let _e849 = given.uTime;
let _e852 = (*p_9)[1u];
let _e854 = clN[0i];
phi_6402_ = vec2<f32>(((_e846 * 2.2f) - (_e849 * 0.02f)), (((_e852 * 5f) + (0.6f * _e854)) + (_e849 * 0.006f)));
}
let _e861 = phi_6402_;
param_432 = _e861;
let _e862 = noise_f((&param_432));
clN[6i] = _e862;
let _e864 = clW;
let _e865 = clHitAt;
let _e870 = given.uHits;
let _e871 = (1f - _e870);
let _e873 = ((length((_e864 - _e865)) - 0.12f) - (1.7f * _e871));
clWave = (_e870 * exp(((-(_e873) * _e873) * 34f)));
let _e880 = given.uTime;
let _e883 = clW[0u];
let _e888 = clWave;
let _e892 = clWave;
clNudge = vec2<f32>(((0.05f * sin(((_e880 * 0.31f) + (_e883 * 7f)))) + ((0.3f * _e888) * _e871)), ((0.7f * _e892) * _e871));
if _e631 {
let _e896 = (*p_9);
param_433 = _e896;
let _e897 = clIceShelf_f((&param_433));
let _e898 = (*p_9)[0u];
let _e901 = given.uCue;
let _e904 = ((_e898 + 0.35f) - (1.5f * (1f - _e901)));
let _e910 = clFog;
let _e913 = clLit;
let _e915 = clN[6i];
let _e917 = clN[5i];
param_434 = 0.3f;
param_435 = 0.75f;
param_436 = ((_e915 * 0.7f) + (_e917 * 0.3f));
let _e920 = clS_f((&param_434), (&param_435), (&param_436));
phi_6403_ = mix(_e897, _e913, vec3(((clamp(((_e901 * exp(((-(_e904) * _e904) * 9f))) + (_e910 * 0.5f)), 0f, 1f) * _e920) * 0.85f)));
} else {
let _e925 = (*p_9);
param_437 = _e925;
let _e926 = clLake_f((&param_437));
phi_6403_ = _e926;
}
let _e928 = phi_6403_;
return _e928;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_438: f32;
var phi_6404_: f32;
let _e532 = given.uStand[0u];
param_438 = _e532;
let _e533 = rot_f((&param_438));
let _e534 = (*p_10);
(*p_10) = (_e533 * _e534);
let _e538 = given.uBend[0u];
if (_e538 > 1.5f) {
let _e540 = (6.2831855f / _e538);
let _e541 = (*p_10);
let _e542 = length(_e541);
if (_e542 > 0.00001f) {
let _e545 = (*p_10)[1u];
let _e547 = (*p_10)[0u];
phi_6404_ = atan2(_e545, _e547);
} else {
phi_6404_ = 0f;
}
let _e550 = phi_6404_;
let _e557 = abs(((_e550 - (floor((_e550 / _e540)) * _e540)) - (3.1415927f / _e538)));
(*p_10) = (vec2<f32>(cos(_e557), sin(_e557)) * _e542);
}
let _e564 = given.uBend[1u];
let _e566 = (*p_10);
let _e567 = (*p_10);
let _e572 = (*p_10);
(*p_10) = (_e572 * max(0.2f, (1f + ((0.55f * _e564) * dot(_e566, _e567)))));
let _e576 = given.uBend[2u];
let _e579 = (*p_10)[1u];
let _e582 = given.uTime;
let _e586 = (*p_10)[1u];
let _e594 = (*p_10)[0u];
let _e599 = (*p_10)[0u];
let _e608 = (*p_10);
(*p_10) = (_e608 + (vec2<f32>((sin(((_e579 * 9f) + (_e582 * 0.53f))) + (0.6f * sin(((_e586 * 21f) - (_e582 * 0.71f))))), (sin(((_e594 * 8f) - (_e582 * 0.47f))) + (0.6f * sin(((_e599 * 19f) + (_e582 * 0.67f)))))) * (0.02f * _e576)));
let _e610 = (*p_10);
let _e613 = given.uStand[3u];
let _e617 = given.uStand;
return ((_e610 / vec2(_e613)) + _e617.yz);
}
fn main_1() {
var param_439: vec2<f32>;
var param_440: vec2<f32>;
var param_441: vec3<f32>;
var param_442: vec2<f32>;
var param_443: vec3<f32>;
var param_444: f32;
var param_445: vec3<f32>;
var param_446: vec2<f32>;
var phi_6276_: vec2<f32>;
var phi_6277_: vec3<f32>;
let _e537 = gl_FragCoord_1[0u];
let _e540 = given.uRes[1u];
let _e542 = gl_FragCoord_1[1u];
let _e544 = gl_FragCoord_1;
let _e549 = vec4<f32>(_e537, (_e540 - _e542), _e544.z, _e544.w).xy;
let _e551 = given.uRes;
let _e555 = ((_e549 - (_e551 * 0.5f)) / vec2(_e540));
let _e557 = given.uSize;
let _e560 = (_e555 / vec2((0.5f + _e557)));
let _e562 = given.uWorld;
let _e563 = (_e562 > 0.5f);
phi_6276_ = _e560;
if _e563 {
param_439 = _e560;
let _e564 = worldStand_f((&param_439));
phi_6276_ = _e564;
}
let _e566 = phi_6276_;
param_440 = _e566;
let _e567 = render_f((&param_440));
let _e568 = max(_e567, vec3<f32>(0f, 0f, 0f));
phi_6277_ = _e568;
if _e563 {
param_441 = _e568;
param_442 = _e555;
let _e569 = worldColour_f((&param_441), (&param_442));
phi_6277_ = _e569;
}
let _e571 = phi_6277_;
param_443 = _e571;
let _e573 = given.uHue;
param_444 = _e573;
let _e574 = hueShift_f((&param_443), (&param_444));
param_445 = _e574;
let _e575 = grade_f((&param_445));
let _e577 = given.uTime;
param_446 = (_e549 + vec2((fract(_e577) * 91.7f)));
let _e582 = hash21_f((&param_446));
let _e587 = clamp((_e575 + vec3(((_e582 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e587.x, _e587.y, _e587.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
