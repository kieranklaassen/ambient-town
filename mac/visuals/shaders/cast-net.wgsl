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
var<private> cnPx: f32;
var<private> cnHz: f32;
var<private> cnTilt: f32;
var<private> cnStorm: f32;
var<private> cnSun: vec2<f32>;
var<private> cnLow: vec3<f32>;
var<private> cnMid: vec3<f32>;
var<private> cnTop: vec3<f32>;
var<private> cnGlow: vec3<f32>;
var<private> cnFog: f32;
var<private> cnDark: vec3<f32>;
var<private> cnLit: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e527 = (*p);
(*p) = fract((_e527 * vec2<f32>(105.354f, 406.228f)));
let _e530 = (*p);
let _e531 = (*p);
let _e534 = (*p);
(*p) = (_e534 + vec2(dot(_e530, (_e531 + vec2<f32>(47.04f, 47.04f)))));
let _e538 = (*p)[0u];
let _e540 = (*p)[1u];
return fract((_e538 * _e540));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e527 = (*c);
let _e535 = (*c)[2u];
let _e539 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e527.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e539)) * _e535);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e529 = (*c_1);
let _e534 = (*c_1);
let _e540 = (*c_1)[2u];
let _e542 = (*c_1)[1u];
let _e545 = mix(vec4<f32>(_e529.z, _e529.y, -1f, 0.6666667f), vec4<f32>(_e534.y, _e534.z, 0f, -0.33333334f), vec4(step(_e540, _e542)));
q = _e545;
let _e548 = (*c_1)[0u];
let _e553 = (*c_1)[0u];
let _e558 = q[0u];
let _e559 = (*c_1)[0u];
r = mix(vec4<f32>(_e545.x, _e545.y, _e545.w, _e548), vec4<f32>(_e553, _e545.y, _e545.z, _e545.x), vec4(step(_e558, _e559)));
let _e564 = r[0u];
let _e566 = r[3u];
let _e568 = r[1u];
let _e570 = (_e564 - min(_e566, _e568));
let _e572 = r[2u];
let _e573 = r[3u];
let _e574 = r[1u];
let _e581 = r[0u];
let _e584 = r[0u];
return vec3<f32>(abs((_e572 + ((_e573 - _e574) / ((6f * _e570) + 0.000001f)))), (_e570 / (_e581 + 0.000001f)), _e584);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6824_: bool;
let _e531 = given.uCalm;
let _e532 = (_e531 <= 0f);
phi_6824_ = _e532;
if _e532 {
let _e534 = given.uPull;
phi_6824_ = (_e534 <= 0f);
}
let _e537 = phi_6824_;
if _e537 {
let _e538 = (*c_2);
return _e538;
}
let _e539 = (*c_2);
param = _e539;
let _e540 = gradeToHsv_f((&param));
h = _e540;
let _e542 = given.uArcMid;
let _e544 = given.uArcWide;
let _e546 = h[0u];
let _e554 = h[1u];
let _e557 = h[2u];
param_1 = vec3<f32>(fract((_e542 + (_e544 * sin((6.2831855f * (_e546 - 0.32f)))))), (_e554 * 0.9f), _e557);
let _e559 = gradeToRgb_f((&param_1));
let _e560 = (*c_2);
let _e562 = given.uPull;
(*c_2) = mix(_e560, _e559, vec3(_e562));
let _e565 = (*c_2);
let _e567 = (*c_2);
(*c_2) = mix(_e567, vec3(dot(_e565, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e531));
let _e571 = min(_e531, 0.5f);
let _e572 = (*c_2);
return ((_e572 * (1f - (0.2f * _e571))) + vec3((0.024f * _e571)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e528 = (*turn);
let _e529 = (_e528 * 6.2831855f);
let _e530 = cos(_e529);
let _e531 = (*c_3);
let _e533 = (*c_3);
let _e538 = (*c_3);
return (((_e531 * _e530) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e533) * sin(_e529))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e538)) * (1f - _e530)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e527 = (*c_4);
return dot(_e527, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7094_: f32;
var phi_7095_: vec3<f32>;
var phi_7096_: f32;
let _e531 = (*c_5);
let _e535 = given.uTouch[0u];
(*c_5) = (min(_e531, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e535)));
let _e539 = (*c_5);
let _e542 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e539, vec3((1f + (select(1.1f, 0.7f, (_e542 < 0f)) * _e542)))), vec3<f32>(0f, 0f, 0f));
let _e550 = (*c_5);
param_2 = _e550;
let _e551 = worldLight_f((&param_2));
let _e554 = given.uTouch[3u];
phi_7094_ = _e551;
if (_e554 > 0f) {
let _e556 = (*c_5);
(*c_5) = max((_e556 + vec3((_e554 * (1f - (2f * min(_e551, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e564 = (*c_5);
param_3 = _e564;
let _e565 = worldLight_f((&param_3));
phi_7094_ = _e565;
}
let _e567 = phi_7094_;
let _e569 = given.uToned;
if (_e569 > 0f) {
let _e571 = clamp(_e567, 0f, 1f);
if (_e571 < 0.5f) {
let _e575 = given.uTones[0i];
let _e578 = given.uTones[1i];
phi_7095_ = mix(_e575, _e578, vec3(smoothstep(0f, 0.5f, _e571)));
} else {
let _e584 = given.uTones[1i];
let _e587 = given.uTones[2i];
phi_7095_ = mix(_e584, _e587, vec3(smoothstep(0.5f, 1f, _e571)));
}
let _e592 = phi_7095_;
let _e593 = (*c_5);
(*c_5) = mix(_e593, _e592, vec3(_e569));
}
let _e596 = (*c_5);
param_4 = _e596;
let _e597 = worldLight_f((&param_4));
let _e599 = (*c_5);
let _e602 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e597), _e599, vec3((1f + (select(1.2f, 1f, (_e602 < 0f)) * _e602)))), vec3<f32>(0f, 0f, 0f));
let _e612 = given.uMist[3u];
if (_e612 > 0f) {
let _e615 = (*p_1)[1u];
let _e617 = clamp((0.5f + _e615), 0f, 1f);
let _e619 = given.uMistFrom;
if (_e619 < 0f) {
phi_7096_ = mix(1f, (1f - _e617), -(_e619));
} else {
phi_7096_ = mix(1f, _e617, _e619);
}
let _e626 = phi_7096_;
let _e627 = (*c_5);
let _e629 = given.uMist;
(*c_5) = mix(_e627, _e629.xyz, vec3(clamp((_e612 * mix(1f, (1.4f * _e626), abs(_e619))), 0f, 1f)));
}
let _e638 = (*c_5);
let _e640 = given.uEdge;
let _e641 = (*p_1);
return (_e638 * (1f - (_e640 * smoothstep(0.3f, 1.05f, length((_e641 * vec2<f32>(0.8f, 1.1f)))))));
}
fn cnOff_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e529 = (*a);
let _e530 = (*b);
let _e531 = (*x);
return (1f - smoothstep(_e529, _e530, _e531));
}
fn cnFill_f(d: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e530 = (*d);
let _e531 = cnPx;
param_5 = -0.5f;
param_6 = 0.5f;
param_7 = (_e530 / _e531);
let _e533 = cnOff_f((&param_5), (&param_6), (&param_7));
return _e533;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e527 = (*x_1);
let _e529 = (clamp(_e527, 0f, 1f) * 15f);
let _e531 = i32(floor(_e529));
let _e534 = given.uBands[_e531];
let _e539 = given.uBands[min((_e531 + 1i), 15i)];
return mix(_e534, _e539, fract(_e529));
}
fn cnLine_f(d_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e531 = (*w);
let _e532 = cnPx;
let _e535 = (*w);
let _e536 = cnPx;
param_8 = (_e531 - (0.5f * _e532));
param_9 = (_e535 + (0.7f * _e536));
let _e539 = (*d_1);
param_10 = _e539;
let _e540 = cnOff_f((&param_8), (&param_9), (&param_10));
let _e541 = (*w);
let _e543 = cnPx;
return (_e540 * min(1f, (((_e541 * 2f) / _e543) + 0.35f)));
}
fn cnStain_f(c_6: ptr<function, vec3<f32>>, m: ptr<function, vec4<f32>>, much: ptr<function, f32>) -> vec3<f32> {
let _e530 = (*m)[3u];
let _e532 = given.uEnergy;
let _e537 = (*m);
let _e539 = (*m)[3u];
let _e542 = (_e537.xyz / vec3(max(_e539, 0.004f)));
let _e545 = (*c_6);
let _e546 = dot(_e545, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e547 = (*c_6);
let _e554 = (*much);
let _e557 = (*m)[3u];
return mix(_e547, ((mix(_e542, (_e542 * _e542), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.35f + (0.75f * _e546))) + vec3((0.1f * _e546))), vec3((clamp((clamp((_e530 * (0.7f + (0.8f * _e532))), 0f, 1f) * _e554), 0f, 1f) * step(0.004f, _e557))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_552_: bool;
var phi_559_: bool;
var phi_566_: bool;
let _e528 = (*uv)[0u];
let _e529 = (_e528 < 0f);
phi_552_ = _e529;
if !(_e529) {
let _e531 = (*uv)[0u];
phi_552_ = (_e531 > 1f);
}
let _e534 = phi_552_;
phi_559_ = _e534;
if !(_e534) {
let _e537 = (*uv)[1u];
phi_559_ = (_e537 < 0f);
}
let _e540 = phi_559_;
phi_566_ = _e540;
if !(_e540) {
let _e543 = (*uv)[1u];
phi_566_ = (_e543 > 1f);
}
let _e546 = phi_566_;
if _e546 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e547 = (*uv);
let _e548 = textureSample(uMapT, uMapS, _e547);
return _e548;
}
fn cnOn_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
let _e529 = (*a_1);
let _e530 = (*b_1);
let _e531 = (*x_2);
return smoothstep(_e529, _e530, _e531);
}
fn cnThreads_f(f: ptr<function, f32>, g: ptr<function, vec2<f32>>, dense: ptr<function, f32>) -> f32 {
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e535 = (*g);
let _e537 = cnPx;
let _e538 = (length(_e535) * _e537);
let _e539 = (*g);
let _e540 = length(_e539);
param_11 = 0.16f;
param_12 = 0.34f;
param_13 = _e538;
let _e542 = cnOn_f((&param_11), (&param_12), (&param_13));
(*dense) = _e542;
let _e543 = (*f);
let _e550 = cnPx;
let _e553 = cnPx;
param_14 = ((0.0008f / _e550) - 0.4f);
param_15 = ((0.0008f / _e553) + 0.8f);
param_16 = (abs((fract((_e543 - 0.5f)) - 0.5f)) / max(_e538, 0.00001f));
let _e556 = cnOff_f((&param_14), (&param_15), (&param_16));
let _e561 = (*dense);
return mix(_e556, min(0.9f, ((_e540 * 0.0016f) + (0.6f * _e538))), _e561);
}
fn outerOf_f(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>) -> mat2x2<f32> {
let _e528 = (*a_2);
let _e530 = (*b_2)[0u];
let _e531 = (_e528 * _e530);
let _e532 = (*a_2);
let _e534 = (*b_2)[1u];
let _e535 = (_e532 * _e534);
return mat2x2<f32>(_e531, _e535);
}
fn cnLay_f(xy: ptr<function, vec2<f32>>, m_1: ptr<function, mat2x2<f32>>, k: ptr<function, vec2<f32>>, s: ptr<function, f32>, back: ptr<function, mat2x2<f32>>) -> mat2x2<f32> {
var j: mat2x2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e534 = (*m_1);
let _e535 = (*k);
param_17 = _e535;
let _e536 = (*xy);
param_18 = _e536;
let _e537 = outerOf_f((&param_17), (&param_18));
let _e538 = (*s);
let _e540 = (_e537 * (2f / _e538));
let _e547 = mat2x2<f32>((_e534[0] - _e540[0]), (_e534[1] - _e540[1]));
j = _e547;
let _e548 = determinant(_e547);
let _e551 = j[1][1u];
let _e554 = j[1][0u];
let _e558 = j[0][1u];
let _e562 = j[0][0u];
(*back) = (mat2x2<f32>(vec2<f32>(_e551, -(_e554)), vec2<f32>(-(_e558), _e562)) * (1f / select(_e548, 0.000001f, (abs(_e548) < 0.000001f))));
return _e547;
}
fn cnRoots_f(q_1: ptr<function, vec2<f32>>, m_2: ptr<function, mat2x2<f32>>, k_1: ptr<function, vec2<f32>>, s_1: ptr<function, f32>, one: ptr<function, vec2<f32>>, two: ptr<function, vec2<f32>>) -> f32 {
let _e532 = (*m_2);
let _e533 = _naga_inverse_2x2_f32(_e532);
let _e534 = (*q_1);
let _e535 = (*k_1);
let _e537 = (_e533 * (_e534 - _e535));
let _e538 = (*k_1);
let _e540 = (*s_1);
let _e542 = ((_e533 * _e538) / vec2(_e540));
let _e543 = dot(_e542, _e542);
let _e545 = (2f * dot(_e537, _e542));
let _e546 = (_e545 - 1f);
let _e547 = dot(_e537, _e537);
let _e551 = ((_e546 * _e546) - ((4f * _e543) * _e547));
let _e556 = (0.5f * ((1f - _e545) + sqrt(max(_e551, 0f))));
(*two) = vec2<f32>(9f, 9f);
(*one) = vec2<f32>(9f, 9f);
if ((_e551 < 0f) || (_e556 < 0.0001f)) {
return 0f;
}
(*one) = (_e537 + (_e542 * (_e547 / _e556)));
(*two) = (_e537 + (_e542 * (_e556 / max(_e543, 0.0001f))));
let _e575 = cnPx;
return clamp((_e551 / max((length((((_e542 * _e533) * (4f * _e546)) - ((_e537 * _e533) * (8f * _e543)))) * _e575), 0.000001f)), 0f, 1f);
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e527 = (*a_3);
let _e528 = cos(_e527);
let _e529 = (*a_3);
let _e530 = sin(_e529);
return mat2x2<f32>(vec2<f32>(_e528, -(_e530)), vec2<f32>(_e530, _e528));
}
fn cnCast_f(col: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, R: ptr<function, f32>, ratio: ptr<function, f32>, lean: ptr<function, f32>, k_2: ptr<function, vec2<f32>>, see: ptr<function, f32>) -> vec3<f32> {
var param_19: f32;
var one_1: vec2<f32>;
var two_1: vec2<f32>;
var param_20: vec2<f32>;
var param_21: mat2x2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var xy_1: vec2<f32>;
var param_26: vec2<f32>;
var param_27: mat2x2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: mat2x2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var mp: vec2<f32>;
var mus: vec4<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: vec4<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var phi_1615_: bool;
var phi_7003_: i32;
let _e578 = (*p_2);
let _e579 = (*c_7);
let _e580 = (_e578 - _e579);
let _e581 = (*see);
let _e582 = (_e581 < 0.003f);
phi_1615_ = _e582;
if !(_e582) {
let _e585 = (*R);
let _e587 = (*k_2);
phi_1615_ = (length(_e580) > (((1.1f * _e585) + length(_e587)) + 0.02f));
}
let _e593 = phi_1615_;
if _e593 {
let _e594 = (*col);
return _e594;
}
let _e595 = (*lean);
param_19 = _e595;
let _e596 = rot_f((&param_19));
let _e597 = (*R);
let _e598 = (*R);
let _e599 = (*ratio);
let _e604 = (_e596 * mat2x2<f32>(vec2<f32>(_e597, 0f), vec2<f32>(0f, (_e598 * _e599))));
param_20 = _e580;
param_21 = _e604;
let _e605 = (*k_2);
param_22 = _e605;
param_23 = 1f;
let _e606 = cnRoots_f((&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
let _e607 = param_24;
one_1 = _e607;
let _e608 = param_25;
two_1 = _e608;
let _e610 = one_1[1u];
let _e612 = two_1[1u];
if (_e610 < _e612) {
let _e614 = one_1;
let _e615 = two_1;
one_1 = _e615;
two_1 = _e614;
}
phi_7003_ = 0i;
loop {
let _e617 = phi_7003_;
if ((_e617 < 2i) && (_e606 > 0f)) {
let _e621 = (_e617 == 1i);
let _e622 = two_1;
let _e623 = one_1;
let _e625 = select(_e623, _e622, vec2(_e621));
xy_1 = _e625;
let _e626 = dot(_e625, _e625);
if ((_e626 > 1.4f) || (_e626 < 0.00001f)) {
continue;
}
let _e630 = sqrt(_e626);
let _e632 = xy_1[1u];
let _e634 = xy_1[0u];
let _e635 = atan2(_e632, _e634);
let _e638 = given.uTime;
let _e649 = ((1f + (0.035f * sin(((3f * _e635) + (0.23f * _e638))))) + (0.016f * sin(((7f * _e635) - (0.31f * _e638)))));
let _e650 = (_e630 / _e649);
param_26 = _e625;
param_27 = _e604;
let _e651 = (*k_2);
param_28 = _e651;
param_29 = 1f;
let _e652 = cnLay_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e653 = param_30;
let _e657 = ((_e653 * _e625) / vec2((_e630 * _e649)));
let _e658 = xy_1[1u];
let _e660 = xy_1[0u];
let _e665 = (_e650 - 1f);
let _e666 = length(_e657);
let _e667 = cnPx;
param_31 = -0.5f;
param_32 = 0.5f;
param_33 = (_e665 / max((_e666 * _e667), 0.00001f));
let _e671 = cnOff_f((&param_31), (&param_32), (&param_33));
let _e672 = max(_e650, 0.03f);
let _e673 = (_e635 * 11.459156f);
let _e674 = log(_e672);
let _e676 = (_e674 * 9.740283f);
let _e677 = (((_e653 * vec2<f32>(-(_e658), _e660)) / vec2(_e626)) * 11.459156f);
let _e681 = (((_e657 / vec2(_e672)) * 11.459156f) * 0.85f);
param_34 = (_e673 + _e676);
param_35 = (_e677 + _e681);
let _e684 = cnThreads_f((&param_34), (&param_35), (&param_36));
param_37 = (_e673 - _e676);
param_38 = (_e677 - _e681);
let _e687 = cnThreads_f((&param_37), (&param_38), (&param_39));
let _e688 = param_39;
let _e703 = (*p_2);
let _e704 = cnSun;
let _e706 = (*p_2);
let _e707 = cnSun;
let _e709 = dot((_e703 - _e704), (_e706 - _e707));
let _e712 = exp((_e709 * -18f));
param_40 = 0.1f;
param_41 = 0.9f;
param_42 = _e650;
let _e715 = cnOn_f((&param_40), (&param_41), (&param_42));
param_43 = 0f;
param_44 = 0.35f;
param_45 = _e650;
let _e718 = cnOff_f((&param_43), (&param_44), (&param_45));
let _e726 = fract(((_e635 * 0.15915494f) + 0.75f));
let _e730 = vec2<f32>(_e726, (0.98f - (0.96f * min(_e650, 1f))));
mp = _e730;
param_46 = _e730;
let _e731 = piece_f((&param_46));
let _e734 = mp[1u];
param_47 = vec2<f32>((1f - _e726), _e734);
let _e736 = piece_f((&param_47));
param_48 = 0.42f;
param_49 = 0.5f;
param_50 = abs((_e726 - 0.5f));
let _e739 = cnOn_f((&param_48), (&param_49), (&param_50));
let _e742 = mix(_e731, _e736, vec4((0.5f * _e739)));
mus = _e742;
let _e743 = (*col);
let _e744 = cnDark;
param_51 = mix(_e743, _e744, vec3(((((select(0.12f, 0.05f, _e621) + ((0.13f * (0.5f + (0.5f * sin((((11f * _e635) + (2f * sin((2f * _e635)))) + (0.2f * _e638)))))) * _e715)) + (0.22f * _e718)) * (1f - (0.7f * _e712))) * _e671)));
param_52 = _e742;
param_53 = (0.52f * _e671);
let _e749 = cnStain_f((&param_51), (&param_52), (&param_53));
let _e750 = cnDark;
let _e751 = cnGlow;
let _e764 = cnLit;
let _e767 = mus[3u];
let _e775 = cnDark;
param_54 = (abs(_e665) / max(_e666, 0.00001f));
param_55 = 0.0014f;
let _e779 = cnLine_f((&param_54), (&param_55));
let _e786 = floor(((_e635 * 10.185916f) + 0.5f));
let _e788 = (_e786 * 0.09817477f);
let _e789 = sin(_e788);
param_56 = (0.5f + (0.5f * _e789));
let _e792 = band_f((&param_56));
let _e801 = (*R);
param_57 = (length((_e652 * (_e625 - (vec2<f32>(cos(_e788), _e789) * _e649)))) - (min((0.0032f + (0.0038f * _e792)), (0.04f * _e801)) * select(0.75f, 1f, _e621)));
let _e807 = cnFill_f((&param_57));
let _e808 = cnDark;
let _e809 = cnGlow;
let _e812 = given.uKind[3i];
let _e821 = (*col);
let _e822 = (*see);
(*col) = mix(_e821, mix(mix(mix(mix(_e749, mix(_e750, (_e751 * 0.6f), vec3((0.6f * _e712))), vec3((((max(_e684, _e687) * _e671) * select(0.26f, 0.75f, _e621)) * (1f - (0.45f * _e688))))), _e764, vec3(((((_e684 * _e687) * (1f - _e688)) * _e671) * clamp(((1.1f * _e767) + (0.3f * _e712)), 0f, 1f)))), _e775, vec3((_e779 * select(0.5f, 0.9f, _e621)))), mix(_e808, mix(_e809, _e812, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((0.9f * clamp((1.4f * _e792), 0f, 1f)))), vec3(_e807)), vec3((_e822 * _e606)));
continue;
} else {
break;
}
continuing {
phi_7003_ = (_e617 + 1i);
}
}
let _e827 = (*col);
return _e827;
}
fn cnBow_f(p_3: ptr<function, vec2<f32>>, a_4: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, bow: ptr<function, f32>) -> f32 {
var ba: vec2<f32>;
var q_2: vec2<f32>;
let _e532 = (*b_3);
let _e533 = (*a_4);
let _e534 = (_e532 - _e533);
let _e536 = max(length(_e534), 0.0001f);
let _e538 = (_e534 / vec2(_e536));
ba = _e538;
let _e539 = (*p_3);
let _e540 = (*a_4);
let _e543 = (*p_3);
let _e544 = (*a_4);
let _e547 = ba[1u];
let _e550 = ba[0u];
q_2 = vec2<f32>(dot((_e539 - _e540), _e538), dot((_e543 - _e544), vec2<f32>(-(_e547), _e550)));
let _e555 = q_2[0u];
let _e557 = clamp((_e555 / _e536), 0f, 1f);
let _e558 = (*bow);
let _e563 = (((_e558 * 4f) * (1f - (2f * _e557))) / _e536);
let _e565 = q_2[1u];
let _e566 = (*bow);
let _e576 = q_2[0u];
return length(vec2<f32>(((_e565 - (((_e566 * 4f) * _e557) * (1f - _e557))) / sqrt((1f + (_e563 * _e563)))), (_e576 - (_e557 * _e536))));
}
fn cnSeg_f(p_4: ptr<function, vec2<f32>>, a_5: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) -> f32 {
let _e531 = (*p_4);
let _e532 = (*a_5);
let _e533 = (_e531 - _e532);
let _e534 = (*b_4);
let _e535 = (*a_5);
let _e536 = (_e534 - _e535);
let _e541 = clamp((dot(_e533, _e536) / max(dot(_e536, _e536), 0.000001f)), 0f, 1f);
let _e545 = (*ra);
let _e546 = (*rb);
return (length((_e533 - (_e536 * _e541))) - mix(_e545, _e546, _e541));
}
fn cnLift_f(col_1: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, post: ptr<function, vec2<f32>>, sc: ptr<function, f32>, tip: ptr<function, f32>, haze: ptr<function, f32>, deep: ptr<function, f32>) -> vec3<f32> {
var l: vec2<f32>;
var param_58: f32;
var one_2: vec2<f32>;
var two_2: vec2<f32>;
var param_59: vec2<f32>;
var param_60: mat2x2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var xy_2: vec2<f32>;
var G: mat2x2<f32>;
var param_65: vec2<f32>;
var param_66: mat2x2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: mat2x2<f32>;
var edge: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: vec3<f32>;
var param_81: vec4<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var s_2: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var phi_3693_: bool;
var phi_7025_: i32;
var phi_7027_: f32;
var phi_7026_: i32;
var local: f32;
var phi_7029_: f32;
var phi_7028_: i32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e597 = (*p_5);
let _e598 = (*post);
let _e600 = (*sc);
let _e602 = ((_e597 - _e598) / vec2(_e600));
l = _e602;
let _e604 = l[0u];
let _e607 = (abs((_e604 + 0.23f)) > 1f);
phi_3693_ = _e607;
if !(_e607) {
let _e610 = l[1u];
phi_3693_ = (abs((_e610 + 0.06f)) > 0.8f);
}
let _e615 = phi_3693_;
if _e615 {
let _e616 = (*col_1);
return _e616;
}
let _e617 = cnPx;
let _e618 = (*sc);
let _e619 = cnPx;
cnPx = (_e619 / _e618);
let _e621 = (*tip);
param_58 = -(_e621);
let _e623 = rot_f((&param_58));
let _e624 = (_e623 * vec2<f32>(-0.58f, 0.35f));
let _e625 = (_e623 * vec2<f32>(0.31f, -0.187f));
let _e627 = given.uTime;
let _e630 = (*post)[0u];
let _e636 = (_e624 + vec2<f32>((0.01f * sin(((0.4f * _e627) + (_e630 * 9f)))), -0.25f));
let _e637 = cnTilt;
let _e640 = mat2x2<f32>(vec2<f32>(0.33f, 0.015f), vec2<f32>(0.1f, (0.085f * _e637)));
let _e641 = (*deep);
let _e643 = vec2<f32>(0f, (-0.15f * _e641));
let _e644 = cnDark;
let _e645 = cnLow;
let _e646 = cnMid;
let _e648 = (*haze);
let _e650 = mix(_e644, mix(_e645, _e646, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e648));
param_59 = (_e602 - _e636);
param_60 = _e640;
param_61 = _e643;
param_62 = 2f;
let _e652 = cnRoots_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
let _e653 = param_63;
one_2 = _e653;
let _e654 = param_64;
two_2 = _e654;
let _e656 = one_2[1u];
let _e658 = two_2[1u];
if (_e656 < _e658) {
let _e660 = one_2;
let _e661 = two_2;
one_2 = _e661;
two_2 = _e660;
}
phi_7025_ = 0i;
loop {
let _e663 = phi_7025_;
if ((_e663 < 2i) && (_e652 > 0f)) {
let _e667 = (_e663 == 1i);
let _e668 = two_2;
let _e669 = one_2;
let _e671 = select(_e669, _e668, vec2(_e667));
xy_2 = _e671;
let _e673 = xy_2[0u];
let _e676 = xy_2[1u];
if (max(abs(_e673), abs(_e676)) > 1.08f) {
continue;
}
param_65 = _e671;
param_66 = _e640;
param_67 = _e643;
param_68 = 2f;
let _e680 = cnLay_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e681 = param_69;
G = _e681;
let _e685 = G[0];
let _e688 = G[1];
edge = ((vec2<f32>(1f, 1f) - abs(_e671)) / max(vec2<f32>(length(_e685), length(_e688)), vec2<f32>(0.00001f, 0.00001f)));
let _e694 = edge[0u];
let _e696 = edge[1u];
let _e697 = min(_e694, _e696);
let _e698 = cnPx;
param_70 = -0.5f;
param_71 = 0.5f;
param_72 = (_e697 / _e698);
let _e700 = cnOn_f((&param_70), (&param_71), (&param_72));
let _e701 = xy_2[0u];
let _e703 = G[0];
param_73 = (_e701 * 17f);
param_74 = (_e703 * 17f);
let _e705 = cnThreads_f((&param_73), (&param_74), (&param_75));
let _e706 = xy_2[1u];
let _e708 = G[1];
param_76 = (_e706 * 17f);
param_77 = (_e708 * 17f);
let _e710 = cnThreads_f((&param_76), (&param_77), (&param_78));
param_79 = clamp((vec2<f32>(0.5f, 0.5f) + ((_e671 * 0.48f) * vec2<f32>(1f, -1f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e716 = piece_f((&param_79));
let _e717 = (*col_1);
let _e723 = (*haze);
param_80 = mix(_e717, _e650, vec3((_e700 * select(0.14f, 0.2f, _e667))));
param_81 = _e716;
param_82 = ((0.58f * _e700) * (1f - (0.6f * _e723)));
let _e727 = cnStain_f((&param_80), (&param_81), (&param_82));
let _e733 = (*col_1);
param_83 = abs(_e697);
param_84 = 0.0022f;
let _e735 = cnLine_f((&param_83), (&param_84));
(*col_1) = mix(_e733, mix(mix(_e727, _e650, vec3(((max(_e705, _e710) * _e700) * select(0.4f, 0.75f, _e667)))), _e650, vec3((_e735 * step(-0.02f, _e697)))), vec3(_e652));
continue;
} else {
break;
}
continuing {
phi_7025_ = (_e663 + 1i);
}
}
phi_7027_ = 1000f;
phi_7026_ = 0i;
loop {
let _e744 = phi_7027_;
let _e746 = phi_7026_;
local = _e744;
if (_e746 < 4i) {
let _e754 = vec2<f32>(select(1f, -1f, (_e746 < 2i)), select(1f, -1f, ((_e746 == 0i) || (_e746 == 3i))));
s_2 = _e754;
let _e758 = s_2[0u];
let _e760 = s_2[1u];
param_85 = _e602;
param_86 = _e624;
param_87 = (_e636 + (_e640 * _e754));
param_88 = (_e758 * select(0.06f, 0.035f, (_e760 > 0f)));
let _e764 = cnBow_f((&param_85), (&param_86), (&param_87), (&param_88));
local_2 = min(_e744, (_e764 - 0.0042f));
continue;
} else {
break;
}
continuing {
let _e815 = local_2;
phi_7027_ = _e815;
phi_7026_ = (_e746 + 1i);
}
}
param_89 = _e602;
param_90 = _e625;
param_91 = (_e624 * 1.04f);
param_92 = 0.0125f;
param_93 = 0.006f;
let _e769 = cnSeg_f((&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
let _e771 = local;
param_94 = _e602;
param_95 = vec2<f32>(0f, 0.015f);
param_96 = vec2<f32>(-0.06f, -0.34f);
param_97 = 0.009f;
param_98 = 0.011f;
let _e773 = cnSeg_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98));
param_99 = _e602;
param_100 = vec2<f32>(0f, 0.015f);
param_101 = vec2<f32>(0.06f, -0.34f);
param_102 = 0.009f;
param_103 = 0.011f;
let _e775 = cnSeg_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103));
param_104 = _e602;
param_105 = vec2<f32>(-0.2f, -0.222f);
param_106 = vec2<f32>(0.7f, -0.222f);
param_107 = 0.007f;
param_108 = 0.007f;
let _e777 = cnSeg_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108));
phi_7029_ = min(min(min(min(_e771, _e769), _e773), _e775), _e777);
phi_7028_ = 0i;
loop {
let _e780 = phi_7029_;
let _e782 = phi_7028_;
local_1 = _e780;
if (_e782 < 4i) {
let _e784 = f32(_e782);
let _e787 = (_e625 * (0.36f + (0.16f * _e784)));
let _e795 = (_e787 - vec2<f32>(0f, (0.055f + (0.02f * (_e784 - (floor((_e784 / 2f)) * 2f))))));
param_109 = _e602;
param_110 = _e787;
param_111 = _e795;
param_112 = 0.0016f;
param_113 = 0.0016f;
let _e796 = cnSeg_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
local_3 = min(_e780, min(_e796, (length(((_e602 - _e795) * vec2<f32>(1f, 0.85f))) - 0.0155f)));
continue;
} else {
break;
}
continuing {
let _e820 = local_3;
phi_7029_ = _e820;
phi_7028_ = (_e782 + 1i);
}
}
let _e804 = (*col_1);
let _e806 = local_1;
param_114 = _e806;
let _e807 = cnFill_f((&param_114));
(*col_1) = mix(_e804, _e650, vec3(_e807));
cnPx = _e617;
let _e810 = (*col_1);
return _e810;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e527 = (*n);
return fract((sin((_e527 * 127.1f)) * 43758.547f));
}
fn cnRing_f(e: ptr<function, vec2<f32>>, grown: ptr<function, f32>, fine: ptr<function, f32>) -> f32 {
let _e529 = (*e);
let _e531 = (*grown);
let _e532 = (length(_e529) - _e531);
let _e533 = (*fine);
let _e539 = (*e)[1u];
let _e541 = (*e)[0u];
return (exp(((-(_e533) * _e532) * _e532)) * (0.25f + (0.75f * pow((0.5f + (0.5f * cos((40f * atan2(_e539, (_e541 + 0.00001f)))))), 3f))));
}
fn noise_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
let _e532 = (*p_6);
let _e533 = floor(_e532);
let _e534 = (*p_6);
let _e535 = fract(_e534);
f_1 = ((_e535 * _e535) * (vec2<f32>(3f, 3f) - (_e535 * 2f)));
param_115 = _e533;
let _e540 = hash21_f((&param_115));
param_116 = (_e533 + vec2<f32>(1f, 0f));
let _e542 = hash21_f((&param_116));
let _e544 = f_1[0u];
param_117 = (_e533 + vec2<f32>(0f, 1f));
let _e547 = hash21_f((&param_117));
param_118 = (_e533 + vec2<f32>(1f, 1f));
let _e549 = hash21_f((&param_118));
let _e550 = f_1[0u];
let _e553 = f_1[1u];
return mix(mix(_e540, _e542, _e544), mix(_e547, _e549, _e550), _e553);
}
fn cnUnder_f(p_7: ptr<function, vec2<f32>>, a_6: ptr<function, bool>) -> vec3<f32> {
var param_119: vec2<f32>;
var s_3: vec2<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var h_1: vec2<f32>;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var q_3: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var phi_7077_: vec2<f32>;
var phi_7080_: vec3<f32>;
var phi_7079_: i32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e572 = (*p_7)[1u];
let _e575 = given.uTime;
let _e577 = (*p_7)[0u];
let _e579 = (0.1f * _e575);
let _e582 = (*p_7)[1u];
let _e584 = (0.62f - min(_e582, 0.55f));
param_119 = vec2<f32>(((_e577 * 5f) + sin(_e579)), ((2.1f / _e584) + _e579));
let _e589 = noise_f((&param_119));
let _e590 = (*p_7);
let _e591 = (_e590 - vec2<f32>(0.22f, 0.62f));
s_3 = _e591;
let _e593 = s_3[0u];
let _e595 = s_3[1u];
param_120 = vec2<f32>((atan2(_e593, (0.0001f - _e595)) * 13f), (0.08f * _e575));
let _e602 = noise_f((&param_120));
let _e603 = cnDark;
let _e604 = cnTop;
let _e606 = cnTop;
let _e607 = cnMid;
param_121 = -0.1f;
param_122 = 1f;
param_123 = (0.5f + _e572);
let _e609 = cnOn_f((&param_121), (&param_122), (&param_123));
let _e613 = given.uLevel;
let _e617 = cnLit;
let _e624 = given.uPad;
param_124 = 0.35f;
param_125 = 0.95f;
param_126 = _e602;
let _e627 = cnOn_f((&param_124), (&param_125), (&param_126));
param_127 = 0.2f;
param_128 = 0.5f;
let _e635 = (*p_7)[1u];
param_129 = _e635;
let _e636 = cnOn_f((&param_127), (&param_128), (&param_129));
let _e640 = cnStorm;
let _e646 = (*p_7);
h_1 = (_e646 - vec2<f32>(-0.48f, (0.49f + (0.004f * sin((0.5f * _e575))))));
let _e653 = cnDark;
let _e655 = h_1[0u];
let _e657 = h_1[0u];
let _e661 = h_1[1u];
param_130 = ((((0.4f * _e655) * _e657) - 0.06f) - _e661);
let _e663 = cnFill_f((&param_130));
let _e670 = (0.5f + (0.5f * sin(((0.14f * _e575) - 1.2f))));
let _e674 = (*a_6);
if _e674 {
phi_7077_ = vec2<f32>(0.1f, (0.1f - (0.24f * _e670)));
} else {
phi_7077_ = vec2<f32>(0.05f, (-0.04f - (0.05f * _e670)));
}
let _e682 = phi_7077_;
let _e683 = cnLit;
let _e685 = given.uHits;
let _e687 = (*p_7);
param_131 = ((_e687 - _e682) * vec2<f32>(1f, 2f));
param_132 = (0.28f + (0.3f * (1f - _e685)));
param_133 = 600f;
let _e693 = cnRing_f((&param_131), (&param_132), (&param_133));
phi_7080_ = mix(mix(mix((mix(mix(_e603, _e604, vec3<f32>(0.3f, 0.3f, 0.3f)), mix(_e606, _e607, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(_e609)) * (0.9f + (0.1f * _e613))), _e617, vec3((clamp((((0.75f * exp((-3.2f * length((_e591 * vec2<f32>(0.8f, 1f)))))) + (((0.3f + (0.4f * _e624)) * _e627) * exp((-1.5f * length(_e591))))) + ((0.35f * _e589) * _e636)), 0f, 1f) * (1f - (0.5f * _e640))))), _e653, vec3(_e663)), _e683, vec3(((_e685 * 0.85f) * _e693)));
phi_7079_ = 0i;
loop {
let _e698 = phi_7080_;
let _e700 = phi_7079_;
local_4 = _e698;
local_5 = _e698;
if (_e700 < 12i) {
let _e702 = f32(_e700);
let _e709 = (((_e702 * 0.83f) + (0.05f * _e575)) + (0.5f * sin((_e702 * 3f))));
param_134 = (_e702 + 4f);
let _e711 = hash11_f((&param_134));
let _e713 = (0.5f + (0.5f * _e711));
let _e714 = (*p_7);
let _e718 = sin(_e709);
q_3 = ((_e714 - _e682) - vec2<f32>((0.62f * cos(_e709)), ((-0.2f + (0.16f * _e718)) + (0.08f * sin((_e702 * 5f))))));
let _e731 = q_3[0u];
q_3[0u] = (_e731 * -(sign((_e718 + 0.0001f))));
let _e733 = (_e713 * 1.5f);
let _e738 = q_3;
let _e740 = (_e738 / vec2((_e733 * (0.4f + (0.6f * abs(_e718))))));
q_3 = _e740;
let _e746 = q_3[1u];
let _e748 = q_3[0u];
let _e752 = q_3[0u];
let _e758 = cnDark;
let _e763 = cnLit;
let _e765 = given.uKeys;
let _e770 = cnPx;
param_135 = -(_e770);
let _e773 = cnPx;
param_136 = _e773;
param_137 = (min(((length((_e740 * vec2<f32>(1f, 3.2f))) - 0.05f) * 0.4f), max((abs(_e746) - (0.45f * (_e748 - 0.035f))), (abs((_e752 - 0.055f)) - 0.02f))) * _e733);
let _e774 = cnOff_f((&param_135), (&param_136), (&param_137));
local_6 = mix(_e698, mix(mix(_e758, _e698, vec3((0.9f - (_e713 * 0.75f)))), _e763, vec3(clamp((0.8f * _e765), 0f, 1f))), vec3(_e774));
continue;
} else {
break;
}
continuing {
let _e829 = local_6;
phi_7080_ = _e829;
phi_7079_ = (_e700 + 1i);
}
}
let _e778 = (*a_6);
if !(_e778) {
let _e782 = sin((0.13f * _e575));
let _e785 = given.uPhrase;
let _e791 = given.uOwn[4i];
let _e794 = local_4;
param_138 = _e794;
let _e795 = (*p_7);
param_139 = _e795;
param_140 = (_e682 + vec2<f32>(0.99f, -0.14f));
param_141 = 1.75f;
param_142 = (0.04f * (_e782 + _e785));
param_143 = 0f;
param_144 = exp2(_e791);
let _e796 = cnLift_f((&param_138), (&param_139), (&param_140), (&param_141), (&param_142), (&param_143), (&param_144));
return _e796;
}
let _e803 = given.uOwn[4i];
let _e807 = vec2<f32>((-0.12f + (0.05f * sin((0.17f * _e575)))), (0.3f * exp2(-(_e803))));
let _e808 = cnDark;
let _e810 = (*p_7);
param_145 = _e810;
param_146 = (_e682 + _e807);
param_147 = vec2<f32>(-0.4f, 0.46f);
param_148 = 0.03f;
let _e811 = cnBow_f((&param_145), (&param_146), (&param_147), (&param_148));
param_149 = _e811;
param_150 = 0.0012f;
let _e812 = cnLine_f((&param_149), (&param_150));
let _e816 = local_5;
let _e821 = given.uPhrase;
param_151 = mix(_e816, _e808, vec3((0.8f * _e812)));
let _e824 = (*p_7);
param_152 = _e824;
param_153 = _e682;
param_154 = (0.36f + (0.05f * (_e613 - 0.4f)));
param_155 = (0.3f + (0.12f * _e803));
param_156 = (-0.14f + (0.1f * _e821));
param_157 = _e807;
param_158 = 1f;
let _e825 = cnCast_f((&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158));
return _e825;
}
fn cnHat_f(col_2: ptr<function, vec3<f32>>, m_3: ptr<function, vec2<f32>>, k_3: ptr<function, f32>, there: ptr<function, f32>) -> vec3<f32> {
var param_159: f32;
var param_160: f32;
var param_161: f32;
let _e533 = (*m_3);
let _e534 = length(_e533);
let _e535 = (*col_2);
let _e536 = cnDark;
let _e537 = cnGlow;
let _e538 = (*m_3);
let _e546 = (*there);
let _e547 = (*k_3);
param_159 = -(_e547);
let _e550 = (*k_3);
param_160 = _e550;
param_161 = (_e534 - 0.05f);
let _e551 = cnOff_f((&param_159), (&param_160), (&param_161));
return mix(_e535, mix(_e536, _e537, vec3((0.45f + ((0.3f * dot(_e538, vec2<f32>(0.5f, 0.8f))) / max(_e534, 0.01f))))), vec3((_e546 * _e551)));
}
fn cnPlan_f(col_3: ptr<function, vec3<f32>>, q_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
let _e537 = (*q_4)[0u];
let _e539 = (*q_4)[0u];
let _e541 = (0.052f - ((0.28f * _e537) * _e539));
let _e543 = (*q_4)[1u];
let _e545 = (abs(_e543) - _e541);
let _e546 = (*col_3);
let _e547 = (*col_3);
let _e549 = (*q_4)[1u];
param_162 = -0.01f;
param_163 = 0.03f;
param_164 = (abs((_e549 + 0.03f)) - _e541);
let _e553 = cnOff_f((&param_162), (&param_163), (&param_164));
let _e554 = (*q_4)[0u];
(*col_3) = mix(_e546, (_e547 * 0.6f), vec3((_e553 * step(abs(_e554), 0.43f))));
let _e560 = (*col_3);
let _e561 = cnDark;
let _e562 = cnGlow;
let _e565 = (*q_4)[0u];
param_165 = _e545;
let _e575 = cnFill_f((&param_165));
(*col_3) = mix(_e560, mix(_e561, _e562, vec3((0.06f + ((0.12f * step(_e545, -0.008f)) * step(0.12f, abs((fract((_e565 * 11f)) - 0.5f))))))), vec3(_e575));
let _e578 = (*q_4);
let _e580 = (*col_3);
param_166 = _e580;
param_167 = (_e578 - vec2<f32>(0.12f, 0f));
let _e581 = cnPx;
param_168 = _e581;
param_169 = 1f;
let _e582 = cnHat_f((&param_166), (&param_167), (&param_168), (&param_169));
return _e582;
}
fn cnPose_f(g_1: ptr<function, vec4<f32>>, h_2: ptr<function, vec4<f32>>, w_1: ptr<function, vec4<f32>>, d_2: ptr<function, vec4<f32>>, t: ptr<function, f32>) -> vec4<f32> {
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
let _e543 = (*g_1);
let _e544 = (*h_2);
param_170 = 0.05f;
param_171 = 0.26f;
let _e545 = (*t);
param_172 = _e545;
let _e546 = cnOn_f((&param_170), (&param_171), (&param_172));
let _e549 = (*w_1);
param_173 = 0.66f;
param_174 = 0.78f;
let _e550 = (*t);
param_175 = _e550;
let _e551 = cnOn_f((&param_173), (&param_174), (&param_175));
let _e554 = (*d_2);
param_176 = 0.84f;
param_177 = 0.95f;
let _e555 = (*t);
param_178 = _e555;
let _e556 = cnOn_f((&param_176), (&param_177), (&param_178));
let _e559 = (*g_1);
param_179 = 0.94f;
param_180 = 1f;
let _e560 = (*t);
param_181 = _e560;
let _e561 = cnOn_f((&param_179), (&param_180), (&param_181));
return mix(mix(mix(mix(_e543, _e544, vec4(_e546)), _e549, vec4(_e551)), _e554, vec4(_e556)), _e559, vec4(_e561));
}
fn hash22_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_182: vec2<f32>;
var param_183: vec2<f32>;
let _e529 = (*p_8);
param_182 = _e529;
let _e530 = hash21_f((&param_182));
let _e531 = (*p_8);
param_183 = ((_e531 + vec2(_e530)) + vec2<f32>(17.3f, 17.3f));
let _e535 = hash21_f((&param_183));
return vec2<f32>(_e530, _e535);
}
fn cnPads_f(col_4: ptr<function, vec3<f32>>, w_2: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var h_3: vec2<f32>;
var param_184: vec2<f32>;
var v: vec2<f32>;
var param_185: vec2<f32>;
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
let _e551 = (*w_2);
let _e552 = floor(_e551);
param_184 = ((_e552 - (floor((_e552 / vec2<f32>(97f, 97f))) * vec2<f32>(97f, 97f))) + vec2<f32>(3f, 3f));
let _e558 = hash22_f((&param_184));
h_3 = _e558;
let _e559 = (*w_2);
let _e564 = (((_e559 - _e552) - vec2<f32>(0.5f, 0.5f)) - ((_e558 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
v = _e564;
let _e567 = given.uOwn[6i];
let _e569 = h_3[0u];
let _e572 = (_e567 * (0.18f + (0.2f * _e569)));
let _e573 = length(_e564);
param_185 = ((_e552 * 0.37f) + vec2<f32>(9f, 9f));
let _e576 = noise_f((&param_185));
let _e578 = h_3[1u];
param_186 = 0.36f;
param_187 = 0.5f;
param_188 = (_e576 + (0.25f * _e578));
let _e581 = cnOn_f((&param_186), (&param_187), (&param_188));
param_189 = 0.3f;
param_190 = 1.2f;
let _e582 = (*px);
param_191 = _e582;
let _e583 = cnOn_f((&param_189), (&param_190), (&param_191));
let _e584 = (*px);
let _e586 = (*px);
param_192 = (_e572 - _e584);
param_193 = (_e572 + _e586);
param_194 = _e573;
let _e588 = cnOff_f((&param_192), (&param_193), (&param_194));
let _e589 = (*px);
let _e592 = v[1u];
let _e594 = v[0u];
let _e597 = h_3[1u];
param_195 = -(_e589);
let _e604 = (*px);
param_196 = _e604;
param_197 = ((abs(((atan2(_e592, (_e594 + 0.00001f)) - (5f * _e597)) + 2.5f)) * _e573) - 0.04f);
let _e605 = cnOn_f((&param_195), (&param_196), (&param_197));
let _e611 = given.uKind[2i];
let _e613 = cnMid;
let _e615 = cnMid;
let _e622 = h_3[1u];
let _e626 = (*col_4);
(*col_4) = mix(_e626, ((mix((_e611 * _e611), _e613, vec3<f32>(0.2f, 0.2f, 0.2f)) * dot(_e615, vec3<f32>(0.6f, 0.6f, 0.6f))) * ((0.55f + ((0.6f * _e573) / max(_e572, 0.0001f))) + (0.3f * _e622))), vec3(((mix((_e588 * _e605), 0.4f, _e583) * _e581) * 0.94f)));
let _e631 = length((_e564 - vec2<f32>(0.05f, 0.06f)));
let _e632 = v[1u];
let _e634 = v[0u];
let _e640 = (0.12f + (0.03f * cos((6f * atan2((_e632 - 0.06f), (_e634 - 0.0501f))))));
let _e641 = (*col_4);
let _e642 = cnLit;
let _e645 = given.uKind[3i];
param_198 = 0f;
param_199 = 0.1f;
param_200 = _e631;
let _e646 = cnOn_f((&param_198), (&param_199), (&param_200));
let _e649 = cnMid;
let _e653 = given.uPhrase;
let _e657 = h_3[1u];
let _e662 = (*px);
let _e664 = (*px);
param_201 = (_e640 - _e662);
param_202 = (_e640 + _e664);
param_203 = _e631;
let _e666 = cnOff_f((&param_201), (&param_202), (&param_203));
return mix(_e641, ((mix(_e642, _e645, vec3(_e646)) * dot(_e649, vec3<f32>(0.4f, 0.4f, 0.4f))) * (1f + (0.4f * _e653))), vec3((((_e581 * step(0.72f, fract((_e657 * 7.7f)))) * _e666) * (1f - _e583))));
}
fn fbm_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var param_204: vec2<f32>;
var param_205: f32;
var phi_6998_: f32;
var phi_6997_: f32;
var phi_6996_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
phi_6998_ = 0.5f;
phi_6997_ = 0f;
phi_6996_ = 0i;
loop {
let _e530 = phi_6998_;
let _e532 = phi_6997_;
let _e534 = phi_6996_;
local_7 = _e532;
if (_e534 < 5i) {
let _e536 = (*p_9);
param_204 = _e536;
let _e537 = noise_f((&param_204));
param_205 = 0.5f;
let _e540 = rot_f((&param_205));
let _e541 = (*p_9);
(*p_9) = (((_e540 * _e541) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_8 = (_e530 * 0.5f);
local_9 = (_e532 + (_e530 * _e537));
continue;
} else {
break;
}
continuing {
let _e551 = local_8;
phi_6998_ = _e551;
let _e554 = local_9;
phi_6997_ = _e554;
phi_6996_ = (_e534 + 1i);
}
}
let _e548 = local_7;
return _e548;
}
fn cnSheet_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_206: vec2<f32>;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
let _e537 = (*p_10);
let _e540 = given.uTime;
let _e542 = vec2((0.02f * _e540));
param_206 = ((_e537 * 3.1f) + _e542);
let _e544 = noise_f((&param_206));
let _e545 = (_e544 - 0.5f);
param_207 = 0.5f;
let _e546 = rot_f((&param_207));
let _e547 = (*p_10);
param_208 = (((_e546 * _e547) * vec2<f32>(9f, 16f)) + vec2((0.07f * _e540)));
let _e553 = fbm_f((&param_208));
let _e554 = (_e553 - 0.48f);
let _e555 = (*p_10);
let _e557 = length((_e555 - vec2<f32>(0.45f, 0.3f)));
let _e558 = cnMid;
let _e559 = cnTop;
let _e564 = cnStorm;
let _e571 = given.uTexture;
let _e575 = (mix(_e558, _e559, vec3((0.55f + (0.7f * _e545)))) * (((0.82f - (0.25f * _e564)) + (0.2f * _e545)) + ((0.25f * _e554) * (0.6f + _e571))));
let _e578 = given.uKind[1i];
let _e582 = given.uPad;
let _e584 = (*p_10);
param_209 = ((_e584 * 2.2f) - _e542);
let _e587 = noise_f((&param_209));
param_210 = 0.4f;
param_211 = 0.8f;
param_212 = _e587;
let _e588 = cnOn_f((&param_210), (&param_211), (&param_212));
let _e592 = cnLit;
param_213 = 0.08f;
param_214 = 0.3f;
param_215 = _e554;
let _e599 = cnOn_f((&param_213), (&param_214), (&param_215));
let _e602 = cnFog;
return mix(mix(_e575, (_e575 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e578)), vec3(((_e582 * 0.5f) * _e588))), _e592, vec3((((0.3f * exp((-3f * _e557))) + ((0.7f * exp((-1.8f * _e557))) * _e599)) * (1f - (0.7f * _e602)))));
}
fn cnAbove_f(p_11: ptr<function, vec2<f32>>, a_7: ptr<function, bool>) -> vec3<f32> {
var param_216: vec2<f32>;
var param_217: f32;
var param_218: vec3<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var A: vec4<f32>;
var param_225: vec4<f32>;
var param_226: vec4<f32>;
var param_227: vec4<f32>;
var param_228: vec4<f32>;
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
var param_240: vec3<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: vec3<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var q_5: vec2<f32>;
var param_259: f32;
var x_3: vec2<f32>;
var y: vec2<f32>;
var z: vec2<f32>;
var xs: vec2<f32>;
var param_260: f32;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: vec3<f32>;
var param_268: vec4<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var phi_7056_: vec3<f32>;
var phi_7058_: vec3<f32>;
var phi_7057_: i32;
var phi_7059_: f32;
var phi_7061_: f32;
var phi_7063_: f32;
var phi_7065_: vec2<f32>;
var phi_7072_: f32;
var phi_7070_: i32;
var local_10: f32;
var phi_7076_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: f32;
let _e606 = (*p_11);
param_216 = _e606;
let _e607 = cnSheet_f((&param_216));
let _e610 = given.uOwn[6i];
phi_7056_ = _e607;
if (_e610 > 0f) {
param_217 = 0.4f;
let _e612 = rot_f((&param_217));
let _e613 = (*p_11);
let _e617 = cnPx;
param_218 = _e607;
param_219 = (((_e612 * _e613) * 7.5f) + vec2<f32>(20f, 20f));
param_220 = (7.5f * _e617);
let _e619 = cnPads_f((&param_218), (&param_219), (&param_220));
phi_7056_ = _e619;
}
let _e621 = phi_7056_;
let _e623 = given.uTime;
let _e625 = fract((_e623 * 0.022222223f));
let _e628 = given.uOwn[4i];
let _e631 = (*p_11);
let _e632 = (*a_7);
let _e635 = (_e631 - select(vec2<f32>(-0.06f, 0.02f), vec2<f32>(0.12f, 0.02f), vec2(_e632)));
let _e636 = cnLit;
let _e638 = given.uHits;
param_221 = _e635;
param_222 = (0.3f + (0.25f * (1f - _e638)));
param_223 = 900f;
let _e643 = cnRing_f((&param_221), (&param_222), (&param_223));
let _e646 = given.uCue;
let _e660 = mix(_e621, _e636, vec3((((_e638 * 0.9f) * _e643) + ((0.5f * _e646) * exp(-(pow((60f * abs(((length(_e635) - 0.7f) + (0.6f * _e646)))), 2f)))))));
let _e661 = (*a_7);
if _e661 {
let _e666 = (vec2<f32>(-0.5f, -0.14f) + vec2((0.004f * sin((0.4f * _e623)))));
param_224 = -0.35f;
let _e667 = rot_f((&param_224));
let _e669 = (_e666 + (_e667 * vec2<f32>(0.14f, 0f)));
let _e674 = given.uLevel;
param_225 = vec4<f32>(_e669.x, _e669.y, 0.03f, 0.9f);
param_226 = vec4<f32>(0.14f, 0.03f, (0.36f + (0.07f * (_e674 - 0.4f))), 0.95f);
param_227 = vec4<f32>(0.14f, 0.02f, 0.4f, 0.97f);
param_228 = vec4<f32>(-0.26f, -0.04f, 0.06f, 0.8f);
param_229 = _e625;
let _e679 = cnPose_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
A = _e679;
param_230 = 0.1f;
param_231 = 0.2f;
let _e681 = A[2u];
param_232 = _e681;
let _e682 = cnOn_f((&param_230), (&param_231), (&param_232));
let _e683 = (*p_11);
let _e684 = _e679.xy;
let _e687 = A[2u];
param_233 = 0.9f;
param_234 = 1.1f;
param_235 = length((((_e683 - _e684) - vec2<f32>(-0.05f, -0.07f)) / vec2(_e687)));
let _e693 = cnOff_f((&param_233), (&param_234), (&param_235));
param_236 = 0.66f;
param_237 = 0.78f;
param_238 = _e625;
let _e695 = cnOff_f((&param_236), (&param_237), (&param_238));
param_239 = 0.35f;
let _e699 = rot_f((&param_239));
let _e700 = (*p_11);
param_240 = mix(_e660, (_e660 * 0.45f), vec3((((0.6f * _e682) * _e693) * _e695)));
param_241 = (_e699 * (_e700 - _e666));
let _e703 = cnPlan_f((&param_240), (&param_241));
let _e705 = (_e684 + (vec2<f32>(-0.1f, 0.05f) * exp2(-(_e628))));
let _e706 = cnDark;
let _e707 = (*p_11);
param_242 = _e707;
param_243 = _e669;
param_244 = _e705;
param_245 = 0.02f;
let _e708 = cnBow_f((&param_242), (&param_243), (&param_244), (&param_245));
param_246 = _e708;
param_247 = 0.0011f;
let _e709 = cnLine_f((&param_246), (&param_247));
let _e714 = sin((_e623 * 0.1f));
let _e717 = given.uPhrase;
param_248 = mix(_e703, _e706, vec3((_e709 * 0.85f)));
let _e722 = (*p_11);
param_249 = _e722;
param_250 = _e684;
let _e723 = A[2u];
param_251 = _e723;
let _e725 = A[3u];
param_252 = _e725;
param_253 = (0.1f * (_e714 + _e717));
param_254 = (_e705 - _e684);
param_255 = 1f;
let _e726 = cnCast_f((&param_248), (&param_249), (&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255));
return _e726;
}
phi_7058_ = _e660;
phi_7057_ = 2i;
loop {
let _e728 = phi_7058_;
let _e730 = phi_7057_;
local_11 = _e728;
if (_e730 >= 0i) {
let _e732 = f32(_e730);
let _e733 = (_e730 == 0i);
if _e733 {
phi_7059_ = 1f;
} else {
let _e736 = given.uOwn[2i];
param_256 = -1f;
param_257 = -0.3f;
param_258 = (_e736 - (0.8f * step(1.5f, _e732)));
let _e740 = cnOn_f((&param_256), (&param_257), (&param_258));
phi_7059_ = _e740;
}
let _e742 = phi_7059_;
if _e733 {
phi_7061_ = 1f;
} else {
phi_7061_ = (0.55f - (0.1f * _e732));
}
let _e746 = phi_7061_;
let _e747 = cnPx;
let _e748 = (_e747 / _e746);
if _e733 {
phi_7063_ = -0.35f;
} else {
phi_7063_ = (0.5f + (2f * _e732));
}
let _e752 = phi_7063_;
param_259 = _e752;
let _e753 = rot_f((&param_259));
let _e754 = (*p_11);
if _e733 {
phi_7065_ = vec2<f32>(-0.08f, 0.02f);
} else {
phi_7065_ = select(vec2<f32>(-0.66f, -0.28f), vec2<f32>(0.62f, 0.3f), vec2((_e730 == 1i)));
}
let _e759 = phi_7065_;
let _e763 = ((_e753 * (_e754 - _e759)) / vec2(_e746));
q_5 = _e763;
let _e764 = (_e763 * vec2<f32>(3.7037036f, 3.7037036f));
x_3 = _e764;
y = abs(_e763);
z = abs(_e764);
if (_e742 < 0.01f) {
phi_7076_ = _e728;
continue;
}
let _e769 = -(dot(_e764, _e764));
xs = (_e764 * (1f + (0.12f * exp(_e769))));
let _e775 = vec2<f32>((70f / _e746), 0f);
let _e777 = xs[0u];
param_260 = (_e777 * 19f);
param_261 = _e775;
let _e779 = cnThreads_f((&param_260), (&param_261), (&param_262));
let _e781 = xs[1u];
param_263 = (_e781 * 19f);
param_264 = _e775;
let _e783 = cnThreads_f((&param_263), (&param_264), (&param_265));
let _e784 = max(_e779, _e783);
let _e785 = cnDark;
param_266 = clamp((vec2<f32>(0.5f, 0.5f) + (_e764 * 0.48f)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e797 = piece_f((&param_266));
param_267 = mix(_e728, _e785, vec3((0.16f + (0.16f * exp((_e769 * (0.6f + (0.5f * _e628))))))));
param_268 = _e797;
param_269 = 0.6f;
let _e798 = cnStain_f((&param_267), (&param_268), (&param_269));
let _e799 = cnLit;
let _e801 = x_3[0u];
let _e808 = given.uBands[i32(clamp(((_e801 * 8f) + 8f), 0f, 15f))];
let _e815 = x_3[0u];
let _e819 = x_3[1u];
param_270 = 0.9f;
param_271 = 1.15f;
param_272 = max(abs((_e815 + 0.2f)), abs((_e819 + 0.22f)));
let _e823 = cnOff_f((&param_270), (&param_271), (&param_272));
let _e827 = cnDark;
let _e835 = z[0u];
let _e837 = z[1u];
let _e840 = z[0u];
let _e841 = z[1u];
param_273 = (_e748 * -4f);
param_274 = (_e748 * 4f);
param_275 = ((max(_e835, _e837) - 1f) + (0.07f * (1f - min(_e840, _e841))));
let _e846 = cnOff_f((&param_273), (&param_274), (&param_275));
let _e851 = y[0u];
let _e853 = y[1u];
let _e858 = y[0u];
let _e859 = y[1u];
let _e864 = given.uPhrase;
param_276 = _e763;
param_277 = vec2<f32>(0f, 0f);
param_278 = vec2<f32>(0.86f, (0.06f * _e864));
param_279 = 0.006f;
param_280 = 0.012f;
let _e867 = cnSeg_f((&param_276), (&param_277), (&param_278), (&param_279), (&param_280));
let _e870 = q_5[0u];
let _e874 = y[1u];
phi_7072_ = min(min((((abs((_e851 - _e853)) * 0.7f) - 0.004f) + step(0.27f, max(_e858, _e859))), _e867), max((abs((_e870 - 0.62f)) - 0.13f), (abs((_e874 - 0.09f)) - 0.014f)));
phi_7070_ = 0i;
loop {
let _e881 = phi_7072_;
let _e883 = phi_7070_;
local_10 = _e881;
if (_e883 < 4i) {
local_12 = min(_e881, (length((_e763 - vec2<f32>((0.7f + (0.05f * f32(_e883))), 0.03f))) - 0.016f));
continue;
} else {
break;
}
continuing {
let _e917 = local_12;
phi_7072_ = _e917;
phi_7070_ = (_e883 + 1i);
}
}
let _e894 = cnDark;
param_281 = -(_e748);
param_282 = _e748;
let _e896 = local_10;
param_283 = _e896;
let _e897 = cnOff_f((&param_281), (&param_282), (&param_283));
param_284 = mix(mix(mix(_e728, (_e728 * 0.5f), vec3(((_e742 * 0.6f) * _e823))), mix(mix(_e798, _e799, vec3(((0.5f * _e808) * _e784))), _e827, vec3((0.7f * _e784))), vec3((_e742 * _e846))), _e894, vec3((_e742 * _e897)));
param_285 = (_e763 - vec2<f32>(0.56f, -0.09f));
param_286 = _e748;
param_287 = _e742;
let _e902 = cnHat_f((&param_284), (&param_285), (&param_286), (&param_287));
phi_7076_ = _e902;
continue;
} else {
break;
}
continuing {
let _e904 = phi_7076_;
phi_7058_ = _e904;
phi_7057_ = (_e730 - 1i);
}
}
let _e907 = local_11;
return _e907;
}
fn cnReeds_f(col_5: ptr<function, vec3<f32>>, p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var phi_7081_: i32;
var phi_7082_: i32;
var phi_7084_: f32;
phi_7081_ = 0i;
loop {
let _e535 = phi_7081_;
if (_e535 < 3i) {
let _e537 = f32(_e535);
let _e539 = (15f + (7f * _e537));
let _e541 = (*p_12)[1u];
let _e542 = (_e541 + 0.52f);
phi_7082_ = -1i;
loop {
let _e544 = phi_7082_;
if (_e544 <= 1i) {
let _e547 = (*p_12)[0u];
let _e549 = (0.5f * _e537);
let _e553 = (floor(((_e547 * _e539) + _e549)) + f32(_e544));
param_288 = (_e553 + (31f * _e537));
let _e556 = hash11_f((&param_288));
param_289 = (((_e553 * 1.7f) + 5f) + _e537);
let _e560 = hash11_f((&param_289));
let _e565 = ((((_e553 + 0.2f) + (0.6f * _e556)) - _e549) / _e539);
let _e568 = given.uOwn[6i];
param_290 = 0.1f;
param_291 = 0.75f;
param_292 = abs((_e565 + 0.08f));
let _e573 = cnOn_f((&param_290), (&param_291), (&param_292));
let _e579 = ((_e568 * ((0.1f + (0.3f * _e560)) + (0.3f * _e573))) * (1f - (0.18f * _e537)));
let _e581 = (_e542 / max(_e579, 0.001f));
let _e582 = (*p_12)[0u];
let _e587 = given.uTime;
let _e596 = ((_e582 - _e565) - (((((_e556 - 0.5f) * 0.22f) + (0.02f * sin(((0.4f * _e587) + (6f * _e556))))) * _e542) * _e581));
let _e611 = max((abs(_e596) - (0.0032f * (1f - (0.8f * _e581)))), (_e542 - _e579));
phi_7084_ = _e611;
if (_e560 > 0.6f) {
phi_7084_ = min(_e611, ((length(vec2<f32>(_e596, ((_e542 - (_e579 * 0.95f)) * 0.22f))) - 0.0075f) * step(0.6f, _e560)));
}
let _e615 = phi_7084_;
let _e616 = (*col_5);
let _e617 = cnDark;
let _e618 = cnMid;
let _e621 = cnFog;
param_293 = _e615;
let _e626 = cnFill_f((&param_293));
(*col_5) = mix(_e616, mix(_e617, _e618, vec3(((0.32f - (0.14f * _e537)) + (0.2f * _e621)))), vec3(_e626));
continue;
} else {
break;
}
continuing {
phi_7082_ = (_e544 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7081_ = (_e535 + 1i);
}
}
let _e631 = (*col_5);
return _e631;
}
fn cnHeron_f(p_13: ptr<function, vec2<f32>>) -> f32 {
var param_294: f32;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: vec2<f32>;
var param_301: vec2<f32>;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: vec2<f32>;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
param_294 = 0.5f;
let _e546 = rot_f((&param_294));
let _e547 = (*p_13);
let _e555 = (*p_13)[0u];
let _e559 = (*p_13)[1u];
param_295 = vec2<f32>(abs((_e555 + 0.001f)), _e559);
param_296 = vec2<f32>(0.005f, 0f);
param_297 = vec2<f32>(0.003f, 0.07f);
param_298 = 0.0016f;
param_299 = 0.002f;
let _e561 = cnSeg_f((&param_295), (&param_296), (&param_297), (&param_298), (&param_299));
let _e563 = (*p_13);
param_300 = _e563;
param_301 = vec2<f32>(0.024f, 0.088f);
param_302 = vec2<f32>(0.026f, 0.125f);
param_303 = -0.012f;
let _e564 = cnBow_f((&param_300), (&param_301), (&param_302), (&param_303));
let _e567 = (*p_13);
param_304 = _e567;
param_305 = vec2<f32>(0.026f, 0.125f);
param_306 = vec2<f32>(0.034f, 0.152f);
param_307 = 0.008f;
let _e568 = cnBow_f((&param_304), (&param_305), (&param_306), (&param_307));
let _e571 = (*p_13);
param_308 = _e571;
param_309 = vec2<f32>(0.036f, 0.153f);
param_310 = vec2<f32>(0.076f, 0.146f);
param_311 = 0.0065f;
param_312 = -0.001f;
let _e572 = cnSeg_f((&param_308), (&param_309), (&param_310), (&param_311), (&param_312));
return min(min(min(min(((length(((_e546 * (_e547 - vec2<f32>(0f, 0.075f))) * vec2<f32>(29.411762f, 74.07407f))) - 1f) * 0.0135f), _e561), (_e564 - 0.0045f)), (_e568 - 0.0036f)), _e572);
}
fn smin_f(a_8: ptr<function, f32>, b_5: ptr<function, f32>, k_4: ptr<function, f32>) -> f32 {
let _e529 = (*b_5);
let _e530 = (*a_8);
let _e533 = (*k_4);
let _e536 = clamp((0.5f + ((0.5f * (_e529 - _e530)) / _e533)), 0f, 1f);
let _e537 = (*b_5);
let _e538 = (*a_8);
let _e540 = (*k_4);
return (mix(_e537, _e538, _e536) - ((_e540 * _e536) * (1f - _e536)));
}
fn cnMan_f(p_14: ptr<function, vec2<f32>>) -> f32 {
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: vec2<f32>;
var param_316: f32;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var param_320: vec2<f32>;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var h_4: vec2<f32>;
var param_331: f32;
let _e547 = (*p_14);
param_313 = _e547;
param_314 = vec2<f32>(-0.008f, 0f);
param_315 = vec2<f32>(-0.002f, 0.062f);
param_316 = 0.007f;
param_317 = 0.012f;
let _e548 = cnSeg_f((&param_313), (&param_314), (&param_315), (&param_316), (&param_317));
let _e549 = (*p_14);
param_318 = _e549;
param_319 = vec2<f32>(0.022f, 0f);
param_320 = vec2<f32>(0.008f, 0.062f);
param_321 = 0.007f;
param_322 = 0.012f;
let _e550 = cnSeg_f((&param_318), (&param_319), (&param_320), (&param_321), (&param_322));
let _e552 = (*p_14);
param_323 = _e552;
param_324 = vec2<f32>(0.001f, 0.058f);
param_325 = vec2<f32>(0.009f, 0.122f);
param_326 = 0.0165f;
param_327 = 0.0185f;
let _e553 = cnSeg_f((&param_323), (&param_324), (&param_325), (&param_326), (&param_327));
param_328 = min(_e548, _e550);
param_329 = _e553;
param_330 = 0.01f;
let _e554 = smin_f((&param_328), (&param_329), (&param_330));
let _e555 = (*p_14);
param_331 = 0.14f;
let _e560 = rot_f((&param_331));
let _e561 = (*p_14);
h_4 = (_e560 * (_e561 - vec2<f32>(0.013f, 0.163f)));
let _e565 = h_4[0u];
let _e569 = h_4[1u];
let _e573 = h_4[1u];
let _e576 = h_4[0u];
let _e578 = h_4[0u];
return min(min(_e554, (length((_e555 - vec2<f32>(0.013f, 0.155f))) - 0.0125f)), max((((abs(_e565) * 0.48f) + (_e569 * 0.877f)) - 0.0245f), ((-0.003f - _e573) + ((1.2f * _e576) * _e578))));
}
fn cnDrip_f(col_6: ptr<function, vec3<f32>>, p_15: ptr<function, vec2<f32>>, x_4: ptr<function, f32>, from_: ptr<function, f32>, to: ptr<function, f32>, fall: ptr<function, f32>, light: ptr<function, f32>) -> vec3<f32> {
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
let _e539 = (*from_);
let _e540 = (*to);
let _e541 = (*fall);
let _e542 = (*fall);
let _e545 = cnPx;
let _e549 = (*p_15)[0u];
let _e550 = (*x_4);
param_332 = 0.0005f;
param_333 = (0.0005f + (1.4f * _e545));
param_334 = abs((_e549 - _e550));
let _e553 = cnOff_f((&param_332), (&param_333), (&param_334));
let _e554 = (*col_6);
let _e555 = cnLit;
let _e556 = (*light);
let _e559 = (*fall);
let _e563 = (*p_15)[1u];
param_335 = 0f;
param_336 = (0.01f + (0.03f * _e559));
param_337 = abs((_e563 - mix(_e539, _e540, (_e541 * _e542))));
let _e566 = cnOff_f((&param_335), (&param_336), (&param_337));
let _e568 = (*fall);
return mix(_e554, _e555, vec3((((clamp(_e556, 0f, 1f) * _e553) * _e566) * clamp(((1f - _e568) * 5f), 0f, 1f))));
}
fn cnTwice_f(q_6: ptr<function, vec2<f32>>, line: ptr<function, f32>, shake: ptr<function, f32>) -> vec2<f32> {
var phi_6999_: vec2<f32>;
let _e530 = (*q_6)[1u];
let _e531 = (*line);
if (_e530 < _e531) {
let _e534 = (*q_6)[0u];
let _e535 = (*shake);
let _e537 = (*line);
let _e539 = (*q_6)[1u];
phi_6999_ = vec2<f32>((_e534 + _e535), ((2f * _e537) - _e539));
} else {
let _e542 = (*q_6);
phi_6999_ = _e542;
}
let _e544 = phi_6999_;
return _e544;
}
fn cnPlace_f(i: ptr<function, i32>) -> vec4<f32> {
var phi_7031_: vec4<f32>;
var phi_7032_: vec4<f32>;
var phi_7033_: vec4<f32>;
let _e527 = (*i);
if (_e527 == 0i) {
phi_7033_ = vec4<f32>(0.6f, 1f, 0f, 0f);
} else {
let _e529 = (*i);
if (_e529 == 1i) {
phi_7032_ = vec4<f32>(-0.1f, 0.5f, 0.14f, 0.3f);
} else {
let _e531 = (*i);
if (_e531 == 2i) {
phi_7031_ = vec4<f32>(-0.44f, 0.31f, 0.3f, 0.62f);
} else {
let _e533 = (*i);
phi_7031_ = select(vec4<f32>(-0.82f, 0.74f, 0.06f, 0.8f), vec4<f32>(-0.68f, 0.2f, 0.45f, 0f), vec4((_e533 == 3i)));
}
let _e538 = phi_7031_;
phi_7032_ = _e538;
}
let _e540 = phi_7032_;
phi_7033_ = _e540;
}
let _e542 = phi_7033_;
return _e542;
}
fn cnOnWater_f(col_7: ptr<function, vec3<f32>>, p_16: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_338: vec2<f32>;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: vec3<f32>;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var phi_7007_: i32;
let _e543 = cnHz;
let _e545 = (*p_16)[1u];
let _e546 = (_e543 - _e545);
if (_e546 < 0f) {
let _e548 = (*col_7);
return _e548;
}
let _e550 = (*p_16)[0u];
let _e553 = given.uTime;
let _e557 = cnTilt;
param_338 = vec2<f32>(((_e550 * 1.6f) - (0.02f * _e553)), (((_e546 * 9f) / _e557) + (0.013f * _e553)));
let _e562 = noise_f((&param_338));
let _e563 = (*col_7);
let _e564 = (*col_7);
let _e567 = given.uKind[1i];
let _e571 = given.uPad;
param_339 = 0.35f;
param_340 = 0.75f;
param_341 = _e562;
let _e572 = cnOn_f((&param_339), (&param_340), (&param_341));
param_342 = 0f;
param_343 = 0.1f;
param_344 = _e546;
let _e575 = cnOn_f((&param_342), (&param_343), (&param_344));
(*col_7) = mix(_e563, (_e564 * (vec3<f32>(0.35f, 0.35f, 0.35f) + _e567)), vec3((((_e571 * _e572) * 0.6f) * _e575)));
let _e581 = given.uOwn[6i];
if (_e581 > 0f) {
let _e583 = cnTilt;
let _e585 = ((_e546 / _e583) + 0.07f);
let _e586 = (1f / _e585);
let _e587 = (*p_16)[0u];
let _e589 = (0.36f / _e585);
let _e592 = cnPx;
let _e597 = (*col_7);
param_345 = _e597;
param_346 = (vec2<f32>((_e587 * _e586), _e589) * 2.6f);
param_347 = (((_e592 * _e586) * (0.6f + _e589)) * 2.6f);
let _e598 = cnPads_f((&param_345), (&param_346), (&param_347));
(*col_7) = _e598;
}
let _e599 = (*p_16);
let _e600 = (*at);
let _e602 = cnTilt;
let _e605 = ((_e599 - _e600) / vec2<f32>(0.3f, (0.051f * _e602)));
let _e606 = length(_e605);
let _e608 = given.uHits;
let _e611 = (0.75f + (0.9f * (1f - _e608)));
let _e612 = (*col_7);
let _e613 = cnLit;
param_348 = _e605;
param_349 = _e611;
param_350 = 160f;
let _e614 = cnRing_f((&param_348), (&param_349), (&param_350));
let _e616 = (_e606 - _e611);
(*col_7) = mix(_e612, _e613, vec3((_e608 * ((0.95f * _e614) + (0.42f * exp(((-5f * _e616) * _e616)))))));
let _e626 = given.uMic;
let _e636 = cnGlow;
let _e638 = (*col_7);
(*col_7) = (_e638 + (_e636 * (((0.12f * _e626) * sin(((34f * _e606) - (3f * _e553)))) * exp((-1.4f * _e606)))));
phi_7007_ = 0i;
loop {
let _e641 = phi_7007_;
if (_e641 < 3i) {
let _e643 = f32(_e641);
let _e644 = (*p_16);
let _e653 = cnHz;
let _e654 = (_e643 * 1.7f);
let _e661 = cnTilt;
let _e669 = (0.4f * (length(((_e644 - vec2<f32>(((-0.32f + (0.36f * _e643)) + (0.02f * sin(((_e553 * 0.13f) + (_e643 * 2f))))), (_e653 - ((0.2f + (0.06f * (_e654 - (floor((_e654 / 2f)) * 2f)))) * _e661)))) * vec2<f32>(1f, 4f))) - 0.032f));
let _e673 = sin(((_e553 * 0.7f) + (_e643 * 1.6f)));
let _e674 = (*col_7);
let _e675 = cnLit;
param_351 = _e669;
let _e676 = cnFill_f((&param_351));
let _e684 = given.uKeys;
(*col_7) = mix(_e674, _e675, vec3(((((_e676 + (0.4f * exp((-60f * max(_e669, 0f))))) * 0.8f) * _e684) * (0.4f + ((0.6f * _e673) * _e673)))));
continue;
} else {
break;
}
continuing {
phi_7007_ = (_e641 + 1i);
}
}
let _e693 = (*col_7);
return _e693;
}
fn cnGround_f(p_17: ptr<function, vec2<f32>>, rip: ptr<function, f32>) -> vec3<f32> {
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var up: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: vec2<f32>;
var param_367: vec2<f32>;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: vec2<f32>;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var phi_7002_: vec3<f32>;
var phi_7000_: i32;
var phi_7001_: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e569 = cnHz;
let _e571 = (*p_17)[1u];
let _e573 = max((_e569 - _e571), 0.0001f);
let _e574 = cnTilt;
let _e575 = (_e573 / _e574);
param_352 = 0f;
param_353 = 0.16f;
param_354 = _e573;
let _e576 = cnOn_f((&param_352), (&param_353), (&param_354));
let _e577 = (*p_17)[1u];
let _e578 = cnHz;
param_355 = -0.005f;
param_356 = 0.005f;
param_357 = (_e577 - _e578);
let _e580 = cnOff_f((&param_355), (&param_356), (&param_357));
let _e582 = (*p_17)[0u];
let _e587 = vec2<f32>((_e582 / (_e575 + 0.12f)), log((_e575 + 0.03f)));
let _e590 = given.uTime;
param_358 = ((_e587 * vec2<f32>(2.6f, 6f)) + vec2<f32>(sin((0.05f * _e590)), (2f * sin((0.06f * _e590)))));
let _e598 = noise_f((&param_358));
let _e599 = (_e598 - 0.5f);
param_359 = ((_e587 * vec2<f32>(9f, 24f)) + vec2<f32>(cos((0.07f * _e590)), (3f * sin(((0.083f * _e590) + 1.5f)))));
let _e609 = noise_f((&param_359));
let _e610 = (_e609 - 0.5f);
let _e612 = given.uTexture;
(*rip) = ((_e599 + (_e610 * (0.35f + (0.8f * _e612)))) * _e576);
let _e618 = (*p_17);
up = _e618;
let _e619 = (*p_17)[1u];
let _e620 = cnHz;
if (_e619 < _e620) {
let _e622 = (*p_17)[0u];
let _e623 = (*rip);
let _e626 = cnHz;
let _e628 = (*rip);
let _e631 = cnStorm;
up = vec2<f32>((_e622 + (_e623 * 0.02f)), (_e626 + abs(((0.95f * _e575) + (_e628 * ((0.06f + (0.07f * _e612)) + (0.05f * _e631)))))));
}
let _e640 = up[1u];
let _e641 = cnHz;
let _e642 = (_e640 - _e641);
let _e643 = up;
let _e644 = cnSun;
let _e647 = length(((_e643 - _e644) * vec2<f32>(0.8f, 1f)));
let _e648 = cnLow;
let _e649 = cnMid;
param_360 = -0.02f;
param_361 = 0.22f;
param_362 = _e642;
let _e650 = cnOn_f((&param_360), (&param_361), (&param_362));
let _e653 = cnTop;
param_363 = 0.1f;
param_364 = 0.62f;
param_365 = _e642;
let _e654 = cnOn_f((&param_363), (&param_364), (&param_365));
let _e657 = cnGlow;
let _e658 = cnFog;
let _e671 = cnStorm;
let _e678 = up[0u];
let _e681 = given.uTravel;
let _e685 = up[0u];
let _e688 = vec2<f32>(((_e678 * 1.1f) + (0.006f * _e681)), ((_e642 * 5.5f) + (0.22f * _e685)));
param_366 = (_e688 * 1.6f);
let _e690 = noise_f((&param_366));
param_367 = ((_e688 * vec2<f32>(4.6f, 5.6f)) + vec2<f32>(3f, 3f));
let _e694 = noise_f((&param_367));
let _e697 = cnStorm;
let _e700 = cnStorm;
param_368 = (0.46f - (0.14f * _e697));
param_369 = (0.8f - (0.1f * _e700));
param_370 = ((_e690 * 0.64f) + (_e694 * 0.36f));
let _e703 = cnOn_f((&param_368), (&param_369), (&param_370));
param_371 = 0f;
param_372 = 0.2f;
param_373 = _e642;
let _e704 = cnOn_f((&param_371), (&param_372), (&param_373));
let _e708 = ((_e703 * _e704) * (1f - (0.6f * _e580)));
let _e709 = cnTop;
let _e711 = cnGlow;
let _e717 = cnStorm;
let _e721 = cnStorm;
let _e725 = cnFog;
let _e730 = cnPx;
let _e732 = (*p_17);
let _e733 = cnSun;
param_374 = -(_e730);
let _e737 = cnPx;
param_375 = _e737;
param_376 = (length((_e732 - _e733)) - 0.047f);
let _e738 = cnOff_f((&param_374), (&param_375), (&param_376));
let _e739 = cnGlow;
let _e745 = cnFog;
let _e749 = cnStorm;
let _e757 = mix(mix(mix(mix(mix(_e648, _e649, vec3(_e650)), _e653, vec3(_e654)), _e657, vec3((((1f - (_e658 * 0.4f)) * ((0.6f * exp(((-(_e647) * _e647) * 22f))) + (0.34f * exp((_e647 * -3.6f))))) * (1f - (0.5f * _e671))))), (mix((_e709 * 0.86f), _e711, vec3((0.5f * exp((-2.4f * _e647))))) * (1f - (0.25f * _e717))), vec3(((_e708 * (0.45f + (0.4f * _e721))) * (1f - _e725)))), min(((_e739 * 1.14f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3<f32>(1f, 1f, 1f)), vec3(((((_e738 * (1f - _e580)) * (0.92f - (0.6f * _e745))) * (1f - (0.9f * _e749))) * (1f - (0.5f * _e708)))));
let _e760 = given.uOwn[6i];
phi_7001_ = _e757;
if (_e760 < 0f) {
phi_7002_ = _e757;
phi_7000_ = 0i;
loop {
let _e763 = phi_7002_;
let _e765 = phi_7000_;
local_14 = _e763;
if (_e765 < 3i) {
let _e767 = f32(_e765);
let _e768 = up[0u];
let _e774 = (((_e768 * (2.3f - (0.45f * _e767))) + (5.3f * _e767)) + 0.4f);
let _e775 = up[0u];
param_377 = vec2<f32>((_e775 * 9f), (_e767 * 7f));
let _e779 = noise_f((&param_377));
let _e780 = floor(_e774);
param_378 = ((_e780 + (13f * _e767)) + 2f);
let _e786 = hash11_f((&param_378));
let _e793 = (abs((((_e774 - _e780) - 0.5f) + (0.1f * (_e779 - 0.5f)))) / (0.22f + (0.26f * _e786)));
param_379 = -0.004f;
param_380 = 0.004f;
param_381 = ((-(_e760) * ((0.04f + (0.03f * _e779)) + ((0.1f + ((0.4f * _e786) * _e786)) * max((1f - (((_e793 * _e793) * _e793) * _e793)), 0f)))) - _e642);
let _e809 = cnOn_f((&param_379), (&param_380), (&param_381));
let _e812 = cnLow;
let _e813 = cnMid;
let _e815 = cnDark;
let _e816 = cnTop;
param_382 = 0f;
param_383 = 0.16f;
param_384 = _e642;
let _e820 = cnOn_f((&param_382), (&param_383), (&param_384));
let _e824 = up[0u];
param_385 = vec2<f32>((_e824 * 26f), (_e642 * 9f));
let _e828 = noise_f((&param_385));
let _e832 = cnFog;
local_13 = mix(_e763, mix(mix(_e812, _e813, vec3<f32>(0.6f, 0.6f, 0.6f)), mix(_e815, _e816, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(((((0.22f + (0.27f * _e767)) * (0.35f + (0.65f * _e820))) * (0.85f + (0.3f * _e828))) * (1f - (0.5f * _e832))))), vec3((_e809 * step(0f, _e642))));
continue;
} else {
break;
}
continuing {
let _e913 = local_13;
phi_7002_ = _e913;
phi_7000_ = (_e765 + 1i);
}
}
let _e917 = local_14;
phi_7001_ = _e917;
}
let _e842 = phi_7001_;
param_386 = 0f;
param_387 = 0.5f;
param_388 = _e573;
let _e843 = cnOn_f((&param_386), (&param_387), (&param_388));
let _e845 = (*rip);
let _e850 = (*p_17)[0u];
let _e852 = cnSun[0u];
let _e854 = (*rip);
let _e859 = (((_e850 - _e852) + (_e854 * 0.05f)) / (0.05f + (0.22f * _e573)));
let _e862 = exp((-(_e859) * _e859));
param_389 = -0.1f;
param_390 = 0.36f;
param_391 = ((_e610 + (0.4f * _e599)) + (0.1f * _e862));
let _e867 = cnOn_f((&param_389), (&param_390), (&param_391));
let _e872 = cnLit;
let _e876 = cnStorm;
let _e880 = cnFog;
let _e885 = given.uCue;
let _e893 = cnLow;
let _e894 = cnMid;
let _e896 = cnFog;
let _e899 = (*p_17)[1u];
let _e900 = cnHz;
let _e904 = cnFog;
return mix(mix((_e842 * mix(1f, (mix(1f, 0.72f, _e843) + (_e845 * 0.12f)), _e580)), _e872, vec3((_e580 * clamp(((((_e862 * (0.22f + (0.75f * ((_e867 * _e576) + ((1f - _e576) * 0.4f))))) * (1f - (0.75f * _e876))) * (0.85f - (0.5f * _e880))) + ((0.2f * _e885) * _e862)), 0f, 1f)))), mix(_e893, _e894, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(((0.35f + (0.6f * _e896)) * exp((-(abs((_e899 - _e900))) * mix(40f, 6f, _e904))))));
}
fn cnShore_f(p_18: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_392: vec2<f32>;
var param_393: f32;
var param_394: vec2<f32>;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: vec3<f32>;
var param_402: vec2<f32>;
var param_403: vec2<f32>;
var n_1: vec4<f32>;
var param_404: i32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var post_1: vec2<f32>;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var q_7: vec2<f32>;
var param_417: vec2<f32>;
var param_418: f32;
var param_419: f32;
var param_420: vec3<f32>;
var param_421: vec2<f32>;
var param_422: vec2<f32>;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var c_8: vec2<f32>;
var param_427: f32;
var c_9: vec2<f32>;
var param_428: f32;
var param_429: f32;
var param_430: vec3<f32>;
var param_431: vec2<f32>;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: f32;
var param_436: f32;
var param_437: vec2<f32>;
var param_438: f32;
var param_439: f32;
var param_440: vec2<f32>;
var param_441: f32;
var q_8: vec2<f32>;
var param_442: vec2<f32>;
var param_443: f32;
var param_444: f32;
var param_445: vec2<f32>;
var param_446: vec2<f32>;
var param_447: vec2<f32>;
var param_448: f32;
var param_449: f32;
var param_450: vec2<f32>;
var param_451: f32;
var phi_7034_: f32;
var phi_7037_: vec3<f32>;
var phi_7036_: i32;
var phi_7038_: f32;
var phi_7039_: f32;
var phi_7042_: f32;
var phi_7043_: f32;
var phi_7050_: f32;
var phi_7051_: vec3<f32>;
var phi_7055_: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
let _e593 = (*p_18);
param_392 = _e593;
let _e594 = cnGround_f((&param_392), (&param_393));
let _e595 = param_393;
let _e597 = (*p_18)[0u];
param_394 = vec2<f32>((_e597 * 13f), 2f);
let _e600 = noise_f((&param_394));
param_395 = 0.1f;
param_396 = 0.9f;
let _e603 = (*p_18)[0u];
param_397 = _e603;
let _e604 = cnOn_f((&param_395), (&param_396), (&param_397));
let _e606 = ((0.012f + (0.02f * _e600)) + (0.02f * _e604));
let _e608 = (*p_18)[1u];
let _e609 = cnHz;
let _e612 = (*p_18)[1u];
let _e613 = cnHz;
if (_e612 < _e613) {
phi_7034_ = (_e595 * 0.02f);
} else {
phi_7034_ = 0f;
}
let _e617 = phi_7034_;
let _e619 = cnDark;
let _e620 = cnLow;
let _e621 = cnMid;
let _e623 = cnFog;
param_398 = (_e606 - 0.002f);
param_399 = (_e606 + 0.002f);
param_400 = (abs((_e608 - _e609)) + _e617);
let _e630 = cnOff_f((&param_398), (&param_399), (&param_400));
let _e631 = (*p_18)[1u];
let _e632 = cnHz;
let _e640 = given.uOwn[4i];
let _e641 = exp2(_e640);
let _e643 = given.uCue;
let _e648 = given.uTime;
let _e654 = ((-0.03f + (0.05f * sin((_e648 * 0.13f)))) + (0.16f * ((4f * _e643) * (1f - _e643))));
let _e655 = cnHz;
let _e656 = cnTilt;
param_401 = mix(_e594, mix(_e619, mix(_e620, _e621, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((0.55f + (0.3f * _e623)))), vec3((_e630 * select(0.8f, 0.35f, (_e631 < _e632)))));
let _e660 = (*p_18);
param_402 = _e660;
param_403 = vec2<f32>(0.07f, (_e655 - (0.24f * _e656)));
let _e661 = cnOnWater_f((&param_401), (&param_402), (&param_403));
phi_7037_ = _e661;
phi_7036_ = 4i;
loop {
let _e663 = phi_7037_;
let _e665 = phi_7036_;
local_15 = _e663;
if (_e665 >= 0i) {
param_404 = _e665;
let _e667 = cnPlace_f((&param_404));
n_1 = _e667;
let _e668 = (_e665 == 0i);
if _e668 {
phi_7039_ = 1f;
} else {
if (_e665 < 4i) {
param_405 = -1f;
param_406 = -0.3f;
let _e672 = given.uOwn[2i];
param_407 = _e672;
let _e673 = cnOn_f((&param_405), (&param_406), (&param_407));
phi_7038_ = _e673;
} else {
param_408 = 0f;
param_409 = 0.9f;
let _e676 = given.uOwn[2i];
param_410 = _e676;
let _e677 = cnOn_f((&param_408), (&param_409), (&param_410));
phi_7038_ = _e677;
}
let _e679 = phi_7038_;
phi_7039_ = _e679;
}
let _e681 = phi_7039_;
let _e682 = cnHz;
let _e684 = n_1[1u];
let _e686 = cnTilt;
let _e688 = (_e682 - ((0.215f * _e684) * _e686));
let _e690 = n_1[0u];
let _e691 = n_1[1u];
let _e694 = vec2<f32>(_e690, (_e688 + (0.27f * _e691)));
post_1 = _e694;
let _e697 = n_1[3u];
let _e699 = fract(((_e648 * 0.020833334f) + _e697));
param_411 = 0.1f;
param_412 = 0.3f;
param_413 = _e699;
let _e700 = cnOn_f((&param_411), (&param_412), (&param_413));
param_414 = 0.5f;
param_415 = 0.72f;
param_416 = _e699;
let _e701 = cnOff_f((&param_414), (&param_415), (&param_416));
let _e702 = (_e700 * _e701);
if _e668 {
phi_7043_ = _e654;
} else {
if (_e665 == 1i) {
let _e709 = given.uPhrase;
phi_7042_ = ((0.25f * _e709) * (1f - _e702));
} else {
phi_7042_ = 0f;
}
let _e714 = phi_7042_;
phi_7043_ = (((select(0.6f, 0.2f, (_e665 == 4i)) * _e702) - 0.03f) + _e714);
}
let _e717 = phi_7043_;
let _e719 = n_1[1u];
let _e722 = (*p_18);
param_417 = _e722;
param_418 = _e688;
param_419 = ((_e595 * 0.035f) * (0.4f + _e719));
let _e723 = cnTwice_f((&param_417), (&param_418), (&param_419));
q_7 = _e723;
let _e725 = select(1f, -1f, (_e665 == 4i));
let _e727 = post_1[0u];
let _e729 = q_7[0u];
let _e730 = post_1[0u];
q_7[0u] = (_e727 + (_e725 * (_e729 - _e730)));
phi_7051_ = _e663;
if (_e681 > 0.01f) {
let _e736 = n_1[2u];
let _e737 = cnFog;
param_420 = _e663;
let _e741 = q_7;
param_421 = _e741;
param_422 = _e694;
let _e742 = n_1[1u];
param_423 = _e742;
param_424 = _e717;
param_425 = clamp((_e736 * (0.8f + _e737)), 0f, 1f);
param_426 = _e641;
let _e743 = cnLift_f((&param_420), (&param_421), (&param_422), (&param_423), (&param_424), (&param_425), (&param_426));
let _e744 = (*p_18)[1u];
if (_e744 < _e688) {
let _e746 = (*p_18)[1u];
phi_7050_ = (0.62f * exp(((_e746 - _e688) * 1.4f)));
} else {
phi_7050_ = 1f;
}
let _e752 = phi_7050_;
phi_7051_ = mix(_e663, _e743, vec3((_e681 * _e752)));
}
let _e757 = phi_7051_;
let _e758 = n_1[1u];
param_427 = -(_e717);
let _e760 = rot_f((&param_427));
c_8 = (((_e760 * vec2<f32>(-0.58f, 0.35f)) - vec2<f32>(0f, 0.25f)) * _e758);
let _e765 = c_8[0u];
let _e768 = c_8[1u];
c_8 = (_e694 + vec2<f32>((_e725 * _e765), _e768));
let _e771 = n_1[1u];
let _e774 = c_8[1u];
let _e776 = n_1[1u];
let _e779 = n_1[1u];
let _e783 = (*p_18);
let _e784 = c_8[0u];
let _e787 = n_1[1u];
let _e788 = cnTilt;
let _e794 = (*p_18)[1u];
let _e795 = cnHz;
phi_7055_ = _e757;
if (_e794 < _e795) {
let _e797 = cnGlow;
let _e800 = (length(((_e783 - vec2<f32>(_e784, _e688)) / (vec2<f32>(0.36f, (0.06f * _e788)) * _e787))) - 1f);
phi_7055_ = mix(_e757, _e797, vec3((((_e681 * clamp(((((_e688 + (0.06f * _e771)) - _e774) + (0.14f * _e776)) / (0.12f * _e779)), 0f, 1f)) * 0.6f) * exp(((-50f * _e800) * _e800)))));
}
let _e808 = phi_7055_;
local_16 = _e808;
continue;
} else {
break;
}
continuing {
let _e914 = local_16;
phi_7037_ = _e914;
phi_7036_ = (_e665 - 1i);
}
}
let _e810 = cnHz;
let _e811 = cnTilt;
let _e813 = (_e810 - (0.215f * _e811));
param_428 = -(_e654);
let _e817 = rot_f((&param_428));
c_9 = (vec2<f32>(0.6f, (_e813 + 0.02f)) + (_e817 * vec2<f32>(-0.58f, 0.35f)));
let _e820 = (*p_18)[0u];
let _e822 = c_9[0u];
let _e826 = floor((((_e820 - _e822) * 27.777779f) + 8f));
param_429 = (_e826 + 3f);
let _e828 = hash11_f((&param_429));
let _e829 = c_9[0u];
let _e830 = (_e826 - 7.5f);
let _e835 = ((_e829 + (_e830 * 0.036f)) + (0.012f * (_e828 - 0.5f)));
let _e836 = c_9[0u];
let _e837 = (_e835 - _e836);
let _e840 = c_9[1u];
let _e859 = given.uBands[i32(clamp(_e826, 0f, 15f))];
let _e863 = given.uHits;
let _e868 = local_15;
param_430 = _e868;
let _e869 = (*p_18);
param_431 = _e869;
param_432 = _e835;
param_433 = ((_e840 - ((0.11f * _e641) * (1f - ((_e837 * 1.8181819f) * (_e837 * 3.030303f))))) - 0.03f);
param_434 = (_e813 - 0.03f);
param_435 = fract(((_e648 * 0.32f) + (_e828 * 5f)));
param_436 = (step(abs(_e830), 7.6f) * ((0.3f + (1.8f * _e859)) + (0.5f * _e863)));
let _e870 = cnDrip_f((&param_430), (&param_431), (&param_432), (&param_433), (&param_434), (&param_435), (&param_436));
let _e872 = (*p_18);
param_437 = _e872;
param_438 = _e813;
param_439 = (_e595 * 0.04f);
let _e873 = cnTwice_f((&param_437), (&param_438), (&param_439));
let _e877 = cnDark;
param_440 = ((_e873 - vec2<f32>(0.465f, (_e813 + 0.054f))) * vec2<f32>(1.3333334f, 1.3333334f));
let _e879 = cnMan_f((&param_440));
param_441 = (0.75f * _e879);
let _e881 = cnFill_f((&param_441));
let _e882 = (*p_18)[1u];
let _e888 = (*p_18);
let _e889 = cnHz;
let _e890 = cnTilt;
let _e894 = (_e888 - vec2<f32>(-0.34f, (_e889 - (0.27f * _e890))));
q_8 = _e894;
let _e896 = q_8[1u];
param_442 = _e894;
param_443 = 0f;
param_444 = (_e595 * 0.03f);
let _e899 = cnTwice_f((&param_442), (&param_443), (&param_444));
q_8 = _e899;
param_445 = _e899;
param_446 = vec2<f32>(0f, -0.02f);
param_447 = vec2<f32>(0.002f, 0.052f);
param_448 = 0.0085f;
param_449 = 0.0075f;
let _e900 = cnSeg_f((&param_445), (&param_446), (&param_447), (&param_448), (&param_449));
let _e901 = q_8;
param_450 = (_e901 - vec2<f32>(0.002f, 0.056f));
let _e903 = cnHeron_f((&param_450));
let _e905 = cnDark;
param_451 = min(_e900, _e903);
let _e906 = cnFill_f((&param_451));
return mix(mix(_e870, _e877, vec3((_e881 * select(1f, 0.5f, (_e882 < _e813))))), _e905, vec3((_e906 * select(1f, 0.55f, (_e896 < 0f)))));
}
fn cnBoat_f(p_19: ptr<function, vec2<f32>>) -> f32 {
var param_452: vec2<f32>;
let _e529 = (*p_19)[0u];
let _e532 = abs(((_e529 + 0.12f) * 2.2727273f));
let _e535 = (((_e532 * _e532) * _e532) * _e532);
let _e537 = (*p_19)[1u];
let _e544 = (*p_19)[1u];
let _e551 = (*p_19);
param_452 = (_e551 - vec2<f32>(0.02f, 0.016f));
let _e553 = cnMan_f((&param_452));
return min((max(max(((_e537 - 0.022f) - (0.042f * _e535)), ((-0.02f + ((0.085f * _e535) * _e532)) - _e544)), ((_e532 * 0.44f) - 0.44f)) * 0.9f), _e553);
}
fn cnVeil_f(col_8: ptr<function, vec3<f32>>, p_20: ptr<function, vec2<f32>>, c_10: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, lean_1: ptr<function, f32>, see_1: ptr<function, f32>) -> vec3<f32> {
var q_9: vec2<f32>;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
let _e546 = (*lean_1);
param_453 = -(_e546);
let _e548 = rot_f((&param_453));
let _e549 = (*p_20);
let _e550 = (*c_10);
let _e553 = (*R_1);
let _e555 = ((_e548 * (_e549 - _e550)) / (vec2<f32>(1f, 0.42f) * _e553));
q_9 = _e555;
let _e557 = q_9[0u];
let _e559 = q_9[0u];
let _e563 = length((_e555 + vec2<f32>(0f, ((0.12f * _e557) * _e559))));
let _e565 = q_9[1u];
let _e566 = q_9[0u];
let _e569 = (atan2(_e565, (_e566 + 0.00001f)) * 24f);
let _e570 = cnPx;
let _e571 = (*R_1);
let _e573 = (_e570 / (0.6f * _e571));
let _e574 = (15f * _e563);
param_454 = 0.7f;
param_455 = 1f;
param_456 = max(sin((_e569 + _e574)), sin((_e569 - _e574)));
let _e580 = cnOn_f((&param_454), (&param_455), (&param_456));
let _e582 = (_e563 - 1f);
param_457 = -(_e573);
param_458 = _e573;
param_459 = _e582;
let _e583 = cnOff_f((&param_457), (&param_458), (&param_459));
param_460 = 0.2f;
param_461 = 0.8f;
param_462 = _e563;
let _e585 = cnOn_f((&param_460), (&param_461), (&param_462));
param_463 = 0f;
param_464 = (1.5f * _e573);
param_465 = abs(_e582);
let _e591 = cnOff_f((&param_463), (&param_464), (&param_465));
let _e594 = (*col_8);
let _e595 = cnDark;
let _e596 = (*see_1);
return mix(_e594, _e595, vec3((_e596 * ((_e583 * (0.16f + ((0.2f * _e580) * _e585))) + (0.4f * _e591)))));
}
fn cnAfar_f(i_1: ptr<function, i32>) -> vec3<f32> {
var phi_7005_: vec3<f32>;
var phi_7006_: vec3<f32>;
let _e527 = (*i_1);
if (_e527 == 0i) {
phi_7006_ = vec3<f32>(0.66f, 0.052f, 0.42f);
} else {
let _e529 = (*i_1);
if (_e529 == 1i) {
phi_7005_ = vec3<f32>(-0.47f, 0.035f, 0.36f);
} else {
let _e531 = (*i_1);
phi_7005_ = select(vec3<f32>(0.62f, 0.235f, 0.78f), vec3<f32>(-0.84f, 0.07f, 0.48f), vec3((_e531 == 2i)));
}
let _e536 = phi_7005_;
phi_7006_ = _e536;
}
let _e538 = phi_7006_;
return _e538;
}
fn cnThrown_f(p_21: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_466: vec2<f32>;
var param_467: f32;
var A_1: vec4<f32>;
var param_468: vec4<f32>;
var param_469: vec4<f32>;
var param_470: vec4<f32>;
var param_471: vec4<f32>;
var param_472: f32;
var B: vec4<f32>;
var param_473: vec4<f32>;
var param_474: vec4<f32>;
var param_475: vec4<f32>;
var param_476: vec4<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var sh: vec2<f32>;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var param_495: f32;
var param_496: f32;
var param_497: f32;
var param_498: f32;
var param_499: vec2<f32>;
var param_500: f32;
var param_501: f32;
var param_502: vec3<f32>;
var param_503: vec2<f32>;
var param_504: vec2<f32>;
var param_505: f32;
var param_506: f32;
var param_507: f32;
var param_508: f32;
var param_509: f32;
var param_510: f32;
var f_2: vec3<f32>;
var param_511: i32;
var q_10: vec2<f32>;
var param_512: vec3<f32>;
var param_513: vec2<f32>;
var param_514: vec2<f32>;
var param_515: f32;
var param_516: f32;
var param_517: f32;
var param_518: vec2<f32>;
var param_519: vec2<f32>;
var param_520: vec2<f32>;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: f32;
var param_525: vec2<f32>;
var param_526: f32;
var param_527: f32;
var param_528: vec2<f32>;
var param_529: f32;
var param_530: f32;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: f32;
var param_535: f32;
var param_536: f32;
var param_537: f32;
var param_538: vec3<f32>;
var param_539: vec2<f32>;
var param_540: vec2<f32>;
var param_541: f32;
var param_542: f32;
var param_543: f32;
var q_11: vec2<f32>;
var param_544: vec2<f32>;
var param_545: f32;
var param_546: f32;
var param_547: vec2<f32>;
var param_548: f32;
var param_549: f32;
var param_550: f32;
var param_551: vec2<f32>;
var param_552: f32;
var param_553: vec2<f32>;
var param_554: vec2<f32>;
var param_555: vec2<f32>;
var param_556: f32;
var param_557: f32;
var param_558: f32;
var param_559: f32;
var param_560: f32;
var param_561: f32;
var param_562: f32;
var param_563: f32;
var param_564: f32;
var param_565: f32;
var param_566: vec3<f32>;
var param_567: vec2<f32>;
var param_568: f32;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var param_572: f32;
var param_573: f32;
var param_574: f32;
var param_575: f32;
var param_576: f32;
var param_577: f32;
var param_578: f32;
var param_579: vec3<f32>;
var param_580: vec2<f32>;
var param_581: vec2<f32>;
var param_582: f32;
var param_583: f32;
var param_584: f32;
var param_585: vec2<f32>;
var param_586: f32;
var phi_7008_: vec3<f32>;
var phi_7010_: vec3<f32>;
var phi_7009_: i32;
var phi_7015_: f32;
var phi_7017_: f32;
var phi_7021_: vec3<f32>;
var phi_7022_: f32;
var local_17: vec3<f32>;
var phi_7011_: vec3<f32>;
var phi_7012_: vec3<f32>;
var phi_7013_: f32;
var phi_7014_: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e654 = (*p_21);
param_466 = _e654;
let _e655 = cnGround_f((&param_466), (&param_467));
let _e656 = param_467;
let _e658 = given.uTime;
let _e660 = fract((_e658 * 0.022222223f));
let _e661 = cnHz;
let _e662 = cnTilt;
let _e664 = (_e661 - (0.27f * _e662));
let _e665 = cnHz;
let _e666 = cnTilt;
let _e670 = given.uLow;
let _e677 = vec2<f32>(-0.6f, ((_e665 - (0.31f * _e666)) + ((0.003f + (0.003f * _e670)) * sin((0.55f * _e658)))));
let _e678 = (_e677 + vec2<f32>(0.044f, 0.115f));
let _e681 = given.uOwn[4i];
let _e683 = exp2(-(_e681));
let _e685 = given.uLevel;
let _e686 = (_e685 - 0.4f);
let _e689 = (1f + (_e686 * 0.33333334f));
let _e690 = (_e677 + vec2<f32>(0.048f, 0.015000001f));
let _e703 = cnTilt;
param_468 = vec4<f32>(_e690.x, _e690.y, 0.028f, 0.4f);
param_469 = vec4<f32>(0.13f, (0.1f + (0.01f * sin((_e658 * 0.21f)))), (0.34f * _e689), (0.52f + (0.13f * _e681)));
param_470 = vec4<f32>(0.13f, _e664, (0.36f * _e689), (0.17f * _e703));
param_471 = vec4<f32>(-0.4f, (_e664 - 0.02f), 0.05f, 0.2f);
param_472 = _e660;
let _e708 = cnPose_f((&param_468), (&param_469), (&param_470), (&param_471), (&param_472));
A_1 = _e708;
let _e717 = given.uPhrase;
param_473 = vec4<f32>(-0.004f, 0.1f, 0f, 1f);
param_474 = vec4<f32>((-0.15f * _e683), (0.02f + (0.02f * _e683)), ((-0.42f + (0.05f * sin((_e658 * 0.17f)))) + (0.12f * _e717)), 1f);
param_475 = vec4<f32>(-0.004f, 0.006f, 0f, 1f);
param_476 = vec4<f32>(-0.06f, 0.06f, 0f, 1f);
param_477 = _e660;
let _e721 = cnPose_f((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
B = _e721;
param_478 = 0.77f;
param_479 = 0.82f;
param_480 = _e660;
let _e722 = cnOn_f((&param_478), (&param_479), (&param_480));
param_481 = 0.87f;
param_482 = 0.92f;
param_483 = _e660;
let _e723 = cnOff_f((&param_481), (&param_482), (&param_483));
let _e724 = (_e722 * _e723);
let _e726 = A_1[1u];
let _e728 = max((_e726 - _e664), 0f);
let _e730 = A_1[0u];
let _e734 = cnTilt;
let _e737 = vec2<f32>((_e730 - (0.2f * _e728)), (_e664 - ((0.14f * _e728) * _e734)));
sh = _e737;
let _e738 = (*p_21);
let _e741 = A_1[2u];
let _e742 = cnTilt;
let _e746 = ((_e738 - _e737) / (vec2<f32>(1f, (0.17f * _e742)) * _e741));
param_484 = 0.1f;
param_485 = 0.2f;
let _e747 = A_1[2u];
param_486 = _e747;
let _e748 = cnOn_f((&param_484), (&param_485), (&param_486));
let _e751 = (*p_21)[1u];
let _e752 = cnHz;
phi_7008_ = _e655;
if (_e751 < _e752) {
let _e754 = cnMid;
param_487 = (0.92f - _e728);
param_488 = (_e728 + 1.08f);
param_489 = (length(_e746) + (_e656 * 0.25f));
let _e764 = cnOff_f((&param_487), (&param_488), (&param_489));
let _e770 = cnLit;
param_490 = 0.755f;
param_491 = 0.775f;
param_492 = _e660;
let _e771 = cnOn_f((&param_490), (&param_491), (&param_492));
param_493 = 0.83f;
param_494 = 0.92f;
param_495 = _e660;
let _e772 = cnOff_f((&param_493), (&param_494), (&param_495));
param_496 = 0.76f;
param_497 = 0.9f;
param_498 = _e660;
let _e774 = cnOn_f((&param_496), (&param_497), (&param_498));
param_499 = _e746;
param_500 = (1f + (0.4f * _e774));
param_501 = 320f;
let _e777 = cnRing_f((&param_499), (&param_500), (&param_501));
phi_7008_ = mix(mix(_e655, (_e655 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e754 * 0.4f))), vec3((((_e748 * 0.62f) * _e764) * (1f - _e724)))), _e770, vec3(((_e771 * _e772) * _e777)));
}
let _e782 = phi_7008_;
param_502 = _e782;
let _e785 = (*p_21);
param_503 = _e785;
param_504 = vec2<f32>(0.1f, (_e664 - 0.05f));
let _e786 = cnOnWater_f((&param_502), (&param_503), (&param_504));
phi_7010_ = _e786;
phi_7009_ = 0i;
loop {
let _e788 = phi_7010_;
let _e790 = phi_7009_;
local_17 = _e788;
local_19 = _e788;
local_20 = _e788;
if (_e790 < 4i) {
let _e792 = (_e790 == 0i);
if _e792 {
param_505 = -1f;
param_506 = -0.4f;
let _e795 = given.uOwn[2i];
param_507 = _e795;
let _e796 = cnOn_f((&param_505), (&param_506), (&param_507));
phi_7015_ = _e796;
} else {
param_508 = 0f;
param_509 = 0.8f;
let _e799 = given.uOwn[2i];
param_510 = _e799;
let _e800 = cnOn_f((&param_508), (&param_509), (&param_510));
phi_7015_ = _e800;
}
let _e802 = phi_7015_;
param_511 = _e790;
let _e803 = cnAfar_f((&param_511));
f_2 = _e803;
let _e805 = f_2[2u];
let _e807 = f_2[0u];
let _e809 = given.uTravel;
let _e811 = f32(_e790);
let _e817 = cnHz;
let _e819 = f_2[1u];
let _e820 = cnTilt;
let _e823 = vec2<f32>((_e807 + (0.02f * sin(((0.03f * _e809) + (_e811 * 2f))))), (_e817 - (_e819 * _e820)));
let _e824 = (*p_21);
q_10 = ((_e824 - _e823) / vec2(_e805));
if (_e792 || (_e790 == 3i)) {
let _e831 = q_10[0u];
phi_7017_ = -(_e831);
} else {
let _e834 = q_10[0u];
phi_7017_ = _e834;
}
let _e836 = phi_7017_;
q_10[0u] = _e836;
phi_7021_ = _e788;
if ((_e790 == 1i) || (_e790 == 2i)) {
let _e846 = (0.5f + (0.5f * sin(((0.14f * _e658) + (2.1f * _e811)))));
let _e847 = (0.2f * _e846);
param_512 = _e788;
let _e856 = (*p_21);
param_513 = _e856;
param_514 = (_e823 + (vec2<f32>(0.56f, (0.16f + _e847)) * _e805));
param_515 = (_e805 * (0.28f + (0.14f * _e846)));
param_516 = -0.35f;
param_517 = (_e802 * 0.9f);
let _e857 = cnVeil_f((&param_512), (&param_513), (&param_514), (&param_515), (&param_516), (&param_517));
let _e858 = cnDark;
let _e866 = (*p_21);
param_518 = _e866;
param_519 = (_e823 + (vec2<f32>(0.05f, 0.12f) * _e805));
param_520 = (_e823 + (vec2<f32>(0.4f, (0.15f + _e847)) * _e805));
param_521 = 0f;
param_522 = 0f;
let _e867 = cnSeg_f((&param_518), (&param_519), (&param_520), (&param_521), (&param_522));
param_523 = _e867;
param_524 = 0.0006f;
let _e868 = cnLine_f((&param_523), (&param_524));
phi_7021_ = mix(_e857, _e858, vec3(((0.6f * _e802) * _e868)));
}
let _e873 = phi_7021_;
let _e875 = q_10[1u];
let _e877 = cnPx;
let _e878 = (_e877 / _e805);
let _e880 = q_10;
param_525 = _e880;
param_526 = -0.019f;
param_527 = (_e656 * 0.04f);
let _e881 = cnTwice_f((&param_525), (&param_526), (&param_527));
param_528 = _e881;
let _e882 = cnBoat_f((&param_528));
let _e883 = cnDark;
let _e884 = cnMid;
let _e885 = cnFog;
let _e888 = f_2[1u];
param_529 = (-0.5f * _e878);
param_530 = (0.5f * _e878);
param_531 = _e882;
let _e897 = cnOff_f((&param_529), (&param_530), (&param_531));
if (_e875 < -0.019f) {
let _e899 = q_10[1u];
phi_7022_ = (0.5f * exp((_e899 * 3f)));
} else {
phi_7022_ = 0.92f;
}
let _e904 = phi_7022_;
local_18 = mix(_e873, mix(_e883, _e884, vec3(max(0f, ((0.35f + (0.35f * _e885)) + (3f * (0.052f - _e888)))))), vec3(((_e802 * _e897) * _e904)));
continue;
} else {
break;
}
continuing {
let _e1071 = local_18;
phi_7010_ = _e1071;
phi_7009_ = (_e790 + 1i);
}
}
let _e910 = given.uCue;
let _e912 = (1f - _e910);
let _e913 = ((4f * _e910) * _e912);
let _e914 = cnHz;
let _e915 = cnTilt;
let _e918 = vec2<f32>(0.53f, (_e914 - (0.06f * _e915)));
let _e1083 = local_20;
phi_7012_ = _e1083;
if (_e910 > 0.005f) {
let _e920 = (*p_21);
let _e922 = cnTilt;
let _e929 = ((length(((_e920 - _e918) / vec2<f32>(1f, (0.2f * _e922)))) - 0.06f) - (0.55f * _e912));
let _e930 = (*p_21)[1u];
let _e931 = cnHz;
let _e1080 = local_19;
phi_7011_ = _e1080;
if (_e930 < _e931) {
let _e933 = cnLit;
let _e942 = local_17;
phi_7011_ = mix(_e942, _e933, vec3(((_e910 * 0.7f) * exp(((-(_e929) * _e929) * 900f)))));
}
let _e945 = phi_7011_;
param_532 = 0f;
param_533 = 0.7f;
param_534 = _e913;
let _e949 = cnOn_f((&param_532), (&param_533), (&param_534));
param_535 = 0f;
param_536 = 0.3f;
param_537 = _e913;
let _e953 = cnOn_f((&param_535), (&param_536), (&param_537));
param_538 = _e945;
let _e954 = (*p_21);
param_539 = _e954;
param_540 = (_e918 + vec2<f32>(0f, (0.1f * _e910)));
param_541 = (0.02f + (0.08f * _e949));
param_542 = (-0.3f * _e910);
param_543 = _e953;
let _e955 = cnVeil_f((&param_538), (&param_539), (&param_540), (&param_541), (&param_542), (&param_543));
phi_7012_ = _e955;
}
let _e957 = phi_7012_;
let _e958 = (*p_21);
let _e959 = (_e958 - _e677);
q_11 = _e959;
let _e961 = q_11[1u];
let _e962 = (_e961 < -0.019f);
param_544 = _e959;
param_545 = -0.019f;
param_546 = (_e656 * 0.05f);
let _e964 = cnTwice_f((&param_544), (&param_545), (&param_546));
q_11 = _e964;
param_547 = (_e964 + vec2<f32>(0.0032f, 0.0026f));
let _e966 = cnBoat_f((&param_547));
param_548 = -0.001f;
param_549 = 0.002f;
param_550 = _e966;
let _e967 = cnOn_f((&param_548), (&param_549), (&param_550));
let _e968 = cnDark;
let _e969 = cnGlow;
if _e962 {
phi_7013_ = 0.1f;
} else {
phi_7013_ = (0.75f * _e967);
}
let _e972 = phi_7013_;
let _e975 = q_11;
param_551 = _e975;
let _e976 = cnBoat_f((&param_551));
param_552 = _e976;
let _e977 = cnFill_f((&param_552));
if _e962 {
let _e978 = q_11[1u];
phi_7014_ = (0.6f * exp((-2f * _e978)));
} else {
phi_7014_ = 1f;
}
let _e983 = phi_7014_;
let _e987 = _e708.xy;
let _e988 = _e721.xy;
let _e989 = (_e987 + _e988);
let _e991 = length((_e989 - _e678));
let _e992 = cnDark;
let _e994 = (*p_21);
param_553 = _e994;
param_554 = _e678;
param_555 = _e989;
param_556 = (-0.09f * _e991);
let _e995 = cnBow_f((&param_553), (&param_554), (&param_555), (&param_556));
param_557 = _e995;
param_558 = 0.0011f;
let _e996 = cnLine_f((&param_557), (&param_558));
param_559 = 0.01f;
param_560 = 0.06f;
param_561 = _e991;
let _e998 = cnOn_f((&param_559), (&param_560), (&param_561));
let _e1003 = (*p_21)[0u];
let _e1005 = floor((_e1003 * 46f));
param_562 = (_e1005 + 7f);
let _e1007 = hash11_f((&param_562));
let _e1008 = (*p_21)[0u];
let _e1009 = A_1[0u];
let _e1011 = A_1[2u];
let _e1013 = ((_e1008 - _e1009) / max(_e1011, 0.05f));
let _e1018 = A_1[1u];
let _e1019 = A_1[2u];
let _e1021 = A_1[3u];
let _e1030 = A_1[2u];
let _e1033 = B[2u];
let _e1042 = given.uTexture;
param_563 = 0.02f;
param_564 = 0.1f;
param_565 = _e728;
let _e1049 = cnOn_f((&param_563), (&param_564), (&param_565));
param_566 = mix(mix(_e957, mix(_e968, _e969, vec3(_e972)), vec3((_e977 * _e983))), _e992, vec3(((_e996 * 0.85f) * _e998)));
let _e1051 = (*p_21);
param_567 = _e1051;
param_568 = (((_e1005 + 0.3f) + (0.4f * _e1007)) * 0.02173913f);
param_569 = ((_e1018 - ((_e1019 * _e1021) * sqrt(max((1f - (_e1013 * _e1013)), 0f)))) - (((0.8f * _e1013) * _e1030) * sin(_e1033)));
let _e1053 = sh[1u];
param_570 = _e1053;
param_571 = fract(((_e658 * 0.36f) + (_e1007 * 7f)));
param_572 = ((((0.4f + (0.8f * _e1042)) * _e748) * step(abs(_e1013), 0.9f)) * _e1049);
let _e1054 = cnDrip_f((&param_566), (&param_567), (&param_568), (&param_569), (&param_570), (&param_571), (&param_572));
param_573 = 0.7f;
param_574 = 0.77f;
param_575 = _e660;
let _e1055 = cnOn_f((&param_573), (&param_574), (&param_575));
param_576 = 0.86f;
param_577 = 0.92f;
param_578 = _e660;
let _e1057 = cnOff_f((&param_576), (&param_577), (&param_578));
param_579 = _e1054;
let _e1063 = (*p_21);
param_580 = _e1063;
param_581 = _e987;
let _e1064 = A_1[2u];
param_582 = _e1064;
let _e1065 = A_1[3u];
param_583 = _e1065;
let _e1066 = B[2u];
param_584 = _e1066;
param_585 = _e988;
param_586 = ((1f - ((0.45f * _e1055) * _e1057)) * (1f - (_e724 * 0.97f)));
let _e1067 = cnCast_f((&param_579), (&param_580), (&param_581), (&param_582), (&param_583), (&param_584), (&param_585), (&param_586));
return _e1067;
}
fn cnMix_f(w_3: ptr<function, f32>, t_1: ptr<function, vec3<f32>>, m_4: ptr<function, vec3<f32>>, l_1: ptr<function, vec3<f32>>, g_2: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>) {
let _e532 = cnTop;
let _e533 = (*t_1);
let _e534 = (*w_3);
cnTop = mix(_e532, _e533, vec3(_e534));
let _e537 = cnMid;
let _e538 = (*m_4);
let _e539 = (*w_3);
cnMid = mix(_e537, _e538, vec3(_e539));
let _e542 = cnLow;
let _e543 = (*l_1);
let _e544 = (*w_3);
cnLow = mix(_e542, _e543, vec3(_e544));
let _e547 = cnGlow;
let _e548 = (*g_2);
let _e549 = (*w_3);
cnGlow = mix(_e547, _e548, vec3(_e549));
let _e552 = cnDark;
let _e553 = (*d_3);
let _e554 = (*w_3);
cnDark = mix(_e552, _e553, vec3(_e554));
return;
}
fn render_f(p_22: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_587: f32;
var param_588: vec3<f32>;
var param_589: vec3<f32>;
var param_590: vec3<f32>;
var param_591: vec3<f32>;
var param_592: vec3<f32>;
var param_593: f32;
var param_594: vec3<f32>;
var param_595: vec3<f32>;
var param_596: vec3<f32>;
var param_597: vec3<f32>;
var param_598: vec3<f32>;
var param_599: f32;
var param_600: vec3<f32>;
var param_601: vec3<f32>;
var param_602: vec3<f32>;
var param_603: vec3<f32>;
var param_604: vec3<f32>;
var param_605: f32;
var param_606: vec3<f32>;
var param_607: vec3<f32>;
var param_608: vec3<f32>;
var param_609: vec3<f32>;
var param_610: vec3<f32>;
var param_611: f32;
var param_612: vec3<f32>;
var param_613: vec3<f32>;
var param_614: vec3<f32>;
var param_615: vec3<f32>;
var param_616: vec3<f32>;
var param_617: f32;
var param_618: vec3<f32>;
var param_619: vec3<f32>;
var param_620: vec3<f32>;
var param_621: vec3<f32>;
var param_622: vec3<f32>;
var param_623: vec2<f32>;
var param_624: vec2<f32>;
var param_625: vec3<f32>;
var param_626: vec2<f32>;
var param_627: vec2<f32>;
var param_628: bool;
var param_629: f32;
var param_630: f32;
var param_631: f32;
var param_632: vec2<f32>;
var param_633: bool;
var param_634: f32;
var param_635: f32;
var param_636: f32;
var phi_7087_: vec2<f32>;
var phi_7088_: vec3<f32>;
var phi_7090_: vec3<f32>;
var phi_7089_: vec3<f32>;
var phi_7091_: vec3<f32>;
var phi_7092_: vec3<f32>;
let _e578 = given.uVar;
let _e579 = (_e578 < 0.5f);
let _e582 = given.uRes[1u];
let _e586 = given.uRes[0u];
let _e591 = given.uOwn[5i];
let _e594 = (max(1f, ((1.45f * _e582) / _e586)) * exp2((-0.6f * _e591)));
cnPx = (_e594 / _e582);
let _e596 = (*p_22);
(*p_22) = ((_e596 * _e594) + (vec2<f32>(select(0.05f, -0.02f, _e579), 0f) * _e591));
cnDark = vec3<f32>(0f, 0f, 0f);
cnGlow = vec3<f32>(0f, 0f, 0f);
cnLow = vec3<f32>(0f, 0f, 0f);
cnMid = vec3<f32>(0f, 0f, 0f);
cnTop = vec3<f32>(0f, 0f, 0f);
if _e579 {
param_587 = 1f;
param_588 = vec3<f32>(0.62f, 0.67f, 0.72f);
param_589 = vec3<f32>(0.8f, 0.81f, 0.81f);
param_590 = vec3<f32>(0.92f, 0.87f, 0.8f);
param_591 = vec3<f32>(1f, 0.89f, 0.7f);
param_592 = vec3<f32>(0.15f, 0.14f, 0.15f);
cnMix_f((&param_587), (&param_588), (&param_589), (&param_590), (&param_591), (&param_592));
} else {
param_593 = 1f;
param_594 = vec3<f32>(0.45f, 0.45f, 0.56f);
param_595 = vec3<f32>(0.9f, 0.66f, 0.53f);
param_596 = vec3<f32>(0.98f, 0.79f, 0.57f);
param_597 = vec3<f32>(1f, 0.86f, 0.6f);
param_598 = vec3<f32>(0.09f, 0.06f, 0.07f);
cnMix_f((&param_593), (&param_594), (&param_595), (&param_596), (&param_597), (&param_598));
}
let _e604 = given.uOwn[0i];
param_599 = clamp(-(_e604), 0f, 1f);
param_600 = vec3<f32>(0.03f, 0.05f, 0.1f);
param_601 = vec3<f32>(0.09f, 0.14f, 0.22f);
param_602 = vec3<f32>(0.22f, 0.29f, 0.35f);
param_603 = vec3<f32>(0.8f, 0.86f, 0.9f);
param_604 = vec3<f32>(0.015f, 0.02f, 0.035f);
cnMix_f((&param_599), (&param_600), (&param_601), (&param_602), (&param_603), (&param_604));
param_605 = clamp(_e604, 0f, 1f);
param_606 = vec3<f32>(0.28f, 0.16f, 0.3f);
param_607 = vec3<f32>(0.78f, 0.3f, 0.24f);
param_608 = vec3<f32>(0.97f, 0.56f, 0.28f);
param_609 = vec3<f32>(1f, 0.82f, 0.48f);
param_610 = vec3<f32>(0.1f, 0.03f, 0.06f);
cnMix_f((&param_605), (&param_606), (&param_607), (&param_608), (&param_609), (&param_610));
let _e610 = given.uOwn[1i];
cnStorm = clamp(_e610, 0f, 1f);
let _e613 = clamp(-(_e610), 0f, 1f);
let _e614 = cnStorm;
param_611 = (0.75f * _e614);
param_612 = vec3<f32>(0.16f, 0.2f, 0.23f);
param_613 = vec3<f32>(0.34f, 0.4f, 0.41f);
param_614 = vec3<f32>(0.74f, 0.76f, 0.68f);
param_615 = vec3<f32>(0.86f, 0.87f, 0.76f);
param_616 = vec3<f32>(0.06f, 0.07f, 0.08f);
cnMix_f((&param_611), (&param_612), (&param_613), (&param_614), (&param_615), (&param_616));
let _e616 = cnMid;
let _e619 = cnMid;
let _e623 = ((vec3((0.5f * dot(_e616, vec3<f32>(0.33f, 0.33f, 0.33f)))) + (_e619 * 0.5f)) + vec3<f32>(0.06f, 0.06f, 0.06f));
let _e629 = cnDark;
param_617 = (0.75f * _e613);
param_618 = _e623;
param_619 = (_e623 * 1.03f);
param_620 = (_e623 * 1.05f);
param_621 = min((_e623 * 1.14f), vec3<f32>(1f, 1f, 1f));
param_622 = mix(_e629, _e623, vec3<f32>(0.3f, 0.3f, 0.3f));
cnMix_f((&param_617), (&param_618), (&param_619), (&param_620), (&param_621), (&param_622));
let _e634 = given.uDrone;
let _e638 = given.uSpace;
let _e641 = cnStorm;
cnFog = clamp(((((0.1f + (0.8f * _e613)) + (0.25f * _e634)) + (0.1f * _e638)) - (0.15f * _e641)), 0f, 1f);
let _e645 = cnGlow;
let _e647 = given.uTone;
let _e651 = given.uLevel;
cnGlow = min((_e645 * ((0.97f + (0.08f * _e647)) + (0.06f * _e651))), vec3<f32>(1f, 1f, 1f));
let _e656 = cnGlow;
cnLit = min((_e656 * 1.12f), vec3<f32>(1f, 1f, 1f));
let _e662 = given.uOwn[3i];
cnHz = (select(-0.06f, 0.05f, _e579) + (0.19f * _e662));
cnTilt = (1f + (0.5f * _e662));
if _e579 {
let _e667 = cnHz;
phi_7087_ = vec2<f32>(0.25f, ((_e667 + 0.15f) + (0.03f * _e634)));
} else {
let _e672 = cnHz;
phi_7087_ = vec2<f32>(-0.22f, ((_e672 + 0.055f) + (0.03f * _e634)));
}
let _e678 = phi_7087_;
cnSun = _e678;
let _e681 = given.uOwn[7i];
phi_7089_ = vec3<f32>(0f, 0f, 0f);
if (abs(_e681) < 1f) {
if _e579 {
let _e684 = (*p_22);
param_623 = _e684;
let _e685 = cnThrown_f((&param_623));
phi_7088_ = _e685;
} else {
let _e686 = (*p_22);
param_624 = _e686;
let _e687 = cnShore_f((&param_624));
phi_7088_ = _e687;
}
let _e689 = phi_7088_;
let _e692 = given.uOwn[6i];
phi_7090_ = _e689;
if (_e692 > 0f) {
param_625 = _e689;
let _e694 = (*p_22);
param_626 = _e694;
let _e695 = cnReeds_f((&param_625), (&param_626));
phi_7090_ = _e695;
}
let _e697 = phi_7090_;
phi_7089_ = _e697;
}
let _e699 = phi_7089_;
phi_7091_ = _e699;
if (_e681 > 0f) {
let _e701 = (*p_22);
param_627 = _e701;
param_628 = _e579;
let _e702 = cnAbove_f((&param_627), (&param_628));
param_629 = 0f;
param_630 = 1f;
param_631 = _e681;
let _e703 = cnOn_f((&param_629), (&param_630), (&param_631));
phi_7091_ = mix(_e699, _e702, vec3(_e703));
}
let _e707 = phi_7091_;
phi_7092_ = _e707;
if (_e681 < 0f) {
let _e709 = (*p_22);
param_632 = _e709;
param_633 = _e579;
let _e710 = cnUnder_f((&param_632), (&param_633));
param_634 = 0f;
param_635 = 1f;
param_636 = -(_e681);
let _e712 = cnOn_f((&param_634), (&param_635), (&param_636));
phi_7092_ = mix(_e707, _e710, vec3(_e712));
}
let _e716 = phi_7092_;
return _e716;
}
fn worldStand_f(p_23: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_637: f32;
var phi_7093_: f32;
let _e530 = given.uStand[0u];
param_637 = _e530;
let _e531 = rot_f((&param_637));
let _e532 = (*p_23);
(*p_23) = (_e531 * _e532);
let _e536 = given.uBend[0u];
if (_e536 > 1.5f) {
let _e538 = (6.2831855f / _e536);
let _e539 = (*p_23);
let _e540 = length(_e539);
if (_e540 > 0.00001f) {
let _e543 = (*p_23)[1u];
let _e545 = (*p_23)[0u];
phi_7093_ = atan2(_e543, _e545);
} else {
phi_7093_ = 0f;
}
let _e548 = phi_7093_;
let _e555 = abs(((_e548 - (floor((_e548 / _e538)) * _e538)) - (3.1415927f / _e536)));
(*p_23) = (vec2<f32>(cos(_e555), sin(_e555)) * _e540);
}
let _e562 = given.uBend[1u];
let _e564 = (*p_23);
let _e565 = (*p_23);
let _e570 = (*p_23);
(*p_23) = (_e570 * max(0.2f, (1f + ((0.55f * _e562) * dot(_e564, _e565)))));
let _e574 = given.uBend[2u];
let _e577 = (*p_23)[1u];
let _e580 = given.uTime;
let _e584 = (*p_23)[1u];
let _e592 = (*p_23)[0u];
let _e597 = (*p_23)[0u];
let _e606 = (*p_23);
(*p_23) = (_e606 + (vec2<f32>((sin(((_e577 * 9f) + (_e580 * 0.53f))) + (0.6f * sin(((_e584 * 21f) - (_e580 * 0.71f))))), (sin(((_e592 * 8f) - (_e580 * 0.47f))) + (0.6f * sin(((_e597 * 19f) + (_e580 * 0.67f)))))) * (0.02f * _e574)));
let _e608 = (*p_23);
let _e611 = given.uStand[3u];
let _e615 = given.uStand;
return ((_e608 / vec2(_e611)) + _e615.yz);
}
fn main_1() {
var param_638: vec2<f32>;
var param_639: vec2<f32>;
var param_640: vec3<f32>;
var param_641: vec2<f32>;
var param_642: vec3<f32>;
var param_643: f32;
var param_644: vec3<f32>;
var param_645: vec2<f32>;
var phi_6994_: vec2<f32>;
var phi_6995_: vec3<f32>;
let _e535 = gl_FragCoord_1[0u];
let _e538 = given.uRes[1u];
let _e540 = gl_FragCoord_1[1u];
let _e542 = gl_FragCoord_1;
let _e547 = vec4<f32>(_e535, (_e538 - _e540), _e542.z, _e542.w).xy;
let _e549 = given.uRes;
let _e553 = ((_e547 - (_e549 * 0.5f)) / vec2(_e538));
let _e555 = given.uSize;
let _e558 = (_e553 / vec2((0.5f + _e555)));
let _e560 = given.uWorld;
let _e561 = (_e560 > 0.5f);
phi_6994_ = _e558;
if _e561 {
param_638 = _e558;
let _e562 = worldStand_f((&param_638));
phi_6994_ = _e562;
}
let _e564 = phi_6994_;
param_639 = _e564;
let _e565 = render_f((&param_639));
let _e566 = max(_e565, vec3<f32>(0f, 0f, 0f));
phi_6995_ = _e566;
if _e561 {
param_640 = _e566;
param_641 = _e553;
let _e567 = worldColour_f((&param_640), (&param_641));
phi_6995_ = _e567;
}
let _e569 = phi_6995_;
param_642 = _e569;
let _e571 = given.uHue;
param_643 = _e571;
let _e572 = hueShift_f((&param_642), (&param_643));
param_644 = _e572;
let _e573 = grade_f((&param_644));
let _e575 = given.uTime;
param_645 = (_e547 + vec2((fract(_e575) * 91.7f)));
let _e580 = hash21_f((&param_645));
let _e585 = clamp((_e573 + vec3(((_e580 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e585.x, _e585.y, _e585.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
fn _naga_inverse_2x2_f32(m: mat2x2<f32>) -> mat2x2<f32> {
var adj: mat2x2<f32>;
adj[0][0] = m[1][1];
adj[0][1] = -m[0][1];
adj[1][0] = -m[1][0];
adj[1][1] = m[0][0];
let det: f32 = m[0][0] * m[1][1] - m[1][0] * m[0][1];
return adj * (1 / det);
}
