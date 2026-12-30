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
var<private> scQ: f32;
var<private> scMs: vec3<f32>;
var<private> scTn: f32;
var<private> scT: vec2<f32>;
var<private> scC: vec2<f32>;
var<private> scH: vec2<f32>;
var<private> scP: vec2<f32>;
var<private> scFl: f32;
var<private> scRo: f32;
var<private> scPan: f32;
var<private> scUv: vec2<f32>;
var<private> scW: f32;
var<private> scSpan: f32;
var<private> scSd: f32;
var<private> scDyA: vec3<f32>;
var<private> scDyB: vec3<f32>;
var<private> scDyC: vec3<f32>;
var<private> scHz: f32;
var<private> scSun: vec2<f32>;
var<private> scLow: vec3<f32>;
var<private> scTop: vec3<f32>;
var<private> scGl: vec3<f32>;
var<private> scNt: f32;
var<private> scB: bool;
var<private> scPx: f32;
var<private> scS: f32;
var<private> scKc: vec3<f32>;
var<private> scLv: f32;
var<private> scK: i32;
var<private> scGu: f32;
var<private> scSh: vec3<f32>;
var<private> scLit: vec3<f32>;
var<private> scDk: vec3<f32>;
var<private> scAt: array<vec2<f32>, 6>;
var<private> scAl: f32;
var<private> scHa: f32;
var<private> scE: f32;
var<private> scFx: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e567 = (*p);
(*p) = fract((_e567 * vec2<f32>(105.354f, 406.228f)));
let _e570 = (*p);
let _e571 = (*p);
let _e574 = (*p);
(*p) = (_e574 + vec2(dot(_e570, (_e571 + vec2<f32>(47.04f, 47.04f)))));
let _e578 = (*p)[0u];
let _e580 = (*p)[1u];
return fract((_e578 * _e580));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e567 = (*c);
let _e575 = (*c)[2u];
let _e579 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e567.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e579)) * _e575);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e569 = (*c_1);
let _e574 = (*c_1);
let _e580 = (*c_1)[2u];
let _e582 = (*c_1)[1u];
let _e585 = mix(vec4<f32>(_e569.z, _e569.y, -1f, 0.6666667f), vec4<f32>(_e574.y, _e574.z, 0f, -0.33333334f), vec4(step(_e580, _e582)));
q = _e585;
let _e588 = (*c_1)[0u];
let _e593 = (*c_1)[0u];
let _e598 = q[0u];
let _e599 = (*c_1)[0u];
r = mix(vec4<f32>(_e585.x, _e585.y, _e585.w, _e588), vec4<f32>(_e593, _e585.y, _e585.z, _e585.x), vec4(step(_e598, _e599)));
let _e604 = r[0u];
let _e606 = r[3u];
let _e608 = r[1u];
let _e610 = (_e604 - min(_e606, _e608));
let _e612 = r[2u];
let _e613 = r[3u];
let _e614 = r[1u];
let _e621 = r[0u];
let _e624 = r[0u];
return vec3<f32>(abs((_e612 + ((_e613 - _e614) / ((6f * _e610) + 0.000001f)))), (_e610 / (_e621 + 0.000001f)), _e624);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6547_: bool;
let _e571 = given.uCalm;
let _e572 = (_e571 <= 0f);
phi_6547_ = _e572;
if _e572 {
let _e574 = given.uPull;
phi_6547_ = (_e574 <= 0f);
}
let _e577 = phi_6547_;
if _e577 {
let _e578 = (*c_2);
return _e578;
}
let _e579 = (*c_2);
param = _e579;
let _e580 = gradeToHsv_f((&param));
h = _e580;
let _e582 = given.uArcMid;
let _e584 = given.uArcWide;
let _e586 = h[0u];
let _e594 = h[1u];
let _e597 = h[2u];
param_1 = vec3<f32>(fract((_e582 + (_e584 * sin((6.2831855f * (_e586 - 0.32f)))))), (_e594 * 0.9f), _e597);
let _e599 = gradeToRgb_f((&param_1));
let _e600 = (*c_2);
let _e602 = given.uPull;
(*c_2) = mix(_e600, _e599, vec3(_e602));
let _e605 = (*c_2);
let _e607 = (*c_2);
(*c_2) = mix(_e607, vec3(dot(_e605, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e571));
let _e611 = min(_e571, 0.5f);
let _e612 = (*c_2);
return ((_e612 * (1f - (0.2f * _e611))) + vec3((0.024f * _e611)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e568 = (*turn);
let _e569 = (_e568 * 6.2831855f);
let _e570 = cos(_e569);
let _e571 = (*c_3);
let _e573 = (*c_3);
let _e578 = (*c_3);
return (((_e571 * _e570) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e573) * sin(_e569))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e578)) * (1f - _e570)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e567 = (*c_4);
return dot(_e567, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6943_: f32;
var phi_6944_: vec3<f32>;
var phi_6945_: f32;
let _e571 = (*c_5);
let _e575 = given.uTouch[0u];
(*c_5) = (min(_e571, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e575)));
let _e579 = (*c_5);
let _e582 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e579, vec3((1f + (select(1.1f, 0.7f, (_e582 < 0f)) * _e582)))), vec3<f32>(0f, 0f, 0f));
let _e590 = (*c_5);
param_2 = _e590;
let _e591 = worldLight_f((&param_2));
let _e594 = given.uTouch[3u];
phi_6943_ = _e591;
if (_e594 > 0f) {
let _e596 = (*c_5);
(*c_5) = max((_e596 + vec3((_e594 * (1f - (2f * min(_e591, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e604 = (*c_5);
param_3 = _e604;
let _e605 = worldLight_f((&param_3));
phi_6943_ = _e605;
}
let _e607 = phi_6943_;
let _e609 = given.uToned;
if (_e609 > 0f) {
let _e611 = clamp(_e607, 0f, 1f);
if (_e611 < 0.5f) {
let _e615 = given.uTones[0i];
let _e618 = given.uTones[1i];
phi_6944_ = mix(_e615, _e618, vec3(smoothstep(0f, 0.5f, _e611)));
} else {
let _e624 = given.uTones[1i];
let _e627 = given.uTones[2i];
phi_6944_ = mix(_e624, _e627, vec3(smoothstep(0.5f, 1f, _e611)));
}
let _e632 = phi_6944_;
let _e633 = (*c_5);
(*c_5) = mix(_e633, _e632, vec3(_e609));
}
let _e636 = (*c_5);
param_4 = _e636;
let _e637 = worldLight_f((&param_4));
let _e639 = (*c_5);
let _e642 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e637), _e639, vec3((1f + (select(1.2f, 1f, (_e642 < 0f)) * _e642)))), vec3<f32>(0f, 0f, 0f));
let _e652 = given.uMist[3u];
if (_e652 > 0f) {
let _e655 = (*p_1)[1u];
let _e657 = clamp((0.5f + _e655), 0f, 1f);
let _e659 = given.uMistFrom;
if (_e659 < 0f) {
phi_6945_ = mix(1f, (1f - _e657), -(_e659));
} else {
phi_6945_ = mix(1f, _e657, _e659);
}
let _e666 = phi_6945_;
let _e667 = (*c_5);
let _e669 = given.uMist;
(*c_5) = mix(_e667, _e669.xyz, vec3(clamp((_e652 * mix(1f, (1.4f * _e666), abs(_e659))), 0f, 1f)));
}
let _e678 = (*c_5);
let _e680 = given.uEdge;
let _e681 = (*p_1);
return (_e678 * (1f - (_e680 * smoothstep(0.3f, 1.05f, length((_e681 * vec2<f32>(0.8f, 1.1f)))))));
}
fn scKind_f(k: ptr<function, i32>) -> i32 {
var phi_6718_: i32;
var phi_6719_: i32;
var phi_6720_: i32;
let _e567 = (*k);
if (_e567 == 1i) {
phi_6720_ = 4i;
} else {
let _e569 = (*k);
if (_e569 == 2i) {
phi_6719_ = 0i;
} else {
let _e571 = (*k);
if (_e571 == 3i) {
phi_6718_ = 3i;
} else {
let _e573 = (*k);
phi_6718_ = select(1i, 2i, (_e573 == 4i));
}
let _e577 = phi_6718_;
phi_6719_ = _e577;
}
let _e579 = phi_6719_;
phi_6720_ = _e579;
}
let _e581 = phi_6720_;
return _e581;
}
fn scHue_f(k_1: ptr<function, i32>) -> vec3<f32> {
var c_6: vec3<f32>;
var param_5: i32;
let _e569 = (*k_1);
param_5 = _e569;
let _e570 = scKind_f((&param_5));
let _e573 = given.uKind[_e570];
c_6 = _e573;
let _e575 = c_6[0u];
let _e577 = c_6[1u];
let _e579 = c_6[2u];
return (_e573 / vec3(max(max(_e575, max(_e577, _e579)), 0.15f)));
}
fn scDrift_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e573 = (*p_2);
i = floor(_e573);
let _e575 = (*p_2);
let _e576 = fract(_e575);
f = ((_e576 * _e576) * (vec2<f32>(3f, 3f) - (_e576 * 2f)));
let _e582 = i[0u];
let _e586 = (_e582 - (floor((_e582 / 64f)) * 64f));
let _e587 = i[0u];
let _e588 = (_e587 + 1f);
let _e592 = (_e588 - (floor((_e588 / 64f)) * 64f));
let _e594 = i[1u];
param_6 = vec2<f32>(_e586, _e594);
let _e596 = hash21_f((&param_6));
let _e597 = i[1u];
param_7 = vec2<f32>(_e592, _e597);
let _e599 = hash21_f((&param_7));
let _e601 = f[0u];
let _e603 = i[1u];
param_8 = vec2<f32>(_e586, (_e603 + 1f));
let _e606 = hash21_f((&param_8));
let _e607 = i[1u];
param_9 = vec2<f32>(_e592, (_e607 + 1f));
let _e610 = hash21_f((&param_9));
let _e611 = f[0u];
let _e614 = f[1u];
return mix(mix(_e596, _e599, _e601), mix(_e606, _e610, _e611), _e614);
}
fn scIn_f(d: ptr<function, f32>) -> f32 {
let _e567 = (*d);
let _e568 = scQ;
return clamp((0.5f - (_e567 / _e568)), 0f, 1f);
}
fn scPut_f(col: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, d_1: ptr<function, f32>) {
var param_10: f32;
let _e570 = (*col);
let _e571 = (*c_7);
let _e572 = (*d_1);
param_10 = _e572;
let _e573 = scIn_f((&param_10));
(*col) = mix(_e570, _e571, vec3(_e573));
return;
}
fn scMist_f(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e567 = (*c_8);
let _e568 = scMs;
let _e569 = scTn;
return mix(_e567, _e568, vec3(_e569));
}
fn scTh_f(d_2: ptr<function, f32>, w: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e569 = (*d_2);
let _e570 = (*w);
let _e571 = (*px);
let _e575 = (*px);
let _e579 = (*w);
let _e581 = (*px);
return (clamp((0.5f - ((_e569 - max(_e570, (0.5f * _e571))) / _e575)), 0f, 1f) * min(1f, ((2f * _e579) / _e581)));
}
fn scTh_ff(d_3: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_11: f32;
var param_12: f32;
var param_13: f32;
let _e571 = (*d_3);
param_11 = _e571;
let _e572 = (*w_1);
param_12 = _e572;
let _e573 = scQ;
param_13 = _e573;
let _e574 = scTh_f((&param_11), (&param_12), (&param_13));
return _e574;
}
fn scNr_f(a: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e568 = (*a);
let _e569 = (*x);
return (1f - smoothstep(0f, _e568, _e569));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_337_: bool;
var phi_344_: bool;
var phi_351_: bool;
let _e568 = (*uv)[0u];
let _e569 = (_e568 < 0f);
phi_337_ = _e569;
if !(_e569) {
let _e571 = (*uv)[0u];
phi_337_ = (_e571 > 1f);
}
let _e574 = phi_337_;
phi_344_ = _e574;
if !(_e574) {
let _e577 = (*uv)[1u];
phi_344_ = (_e577 < 0f);
}
let _e580 = phi_344_;
phi_351_ = _e580;
if !(_e580) {
let _e583 = (*uv)[1u];
phi_351_ = (_e583 > 1f);
}
let _e586 = phi_351_;
if _e586 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e587 = (*uv);
let _e588 = textureSample(uMapT, uMapS, _e587);
return _e588;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e572 = (*p_3);
let _e573 = floor(_e572);
let _e574 = (*p_3);
let _e575 = fract(_e574);
f_1 = ((_e575 * _e575) * (vec2<f32>(3f, 3f) - (_e575 * 2f)));
param_14 = _e573;
let _e580 = hash21_f((&param_14));
param_15 = (_e573 + vec2<f32>(1f, 0f));
let _e582 = hash21_f((&param_15));
let _e584 = f_1[0u];
param_16 = (_e573 + vec2<f32>(0f, 1f));
let _e587 = hash21_f((&param_16));
param_17 = (_e573 + vec2<f32>(1f, 1f));
let _e589 = hash21_f((&param_17));
let _e590 = f_1[0u];
let _e593 = f_1[1u];
return mix(mix(_e580, _e582, _e584), mix(_e587, _e589, _e590), _e593);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e569 = (*p_4);
param_18 = _e569;
let _e570 = hash21_f((&param_18));
let _e571 = (*p_4);
param_19 = ((_e571 + vec2(_e570)) + vec2<f32>(17.3f, 17.3f));
let _e575 = hash21_f((&param_19));
return vec2<f32>(_e570, _e575);
}
fn scDye_f() -> vec4<f32> {
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var z: vec2<f32>;
var f_2: vec2<f32>;
var hh: vec2<f32>;
var param_23: vec2<f32>;
var ab: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_6732_: f32;
let _e580 = scUv[1u];
let _e582 = scPan;
let _e585 = floor(((clamp(_e580, 0f, 1f) * _e582) * 0.999f));
let _e587 = scSd;
let _e590 = fract(((_e585 * 0.618f) + (_e587 * 0.37f)));
let _e592 = (2.6f + (1.6f * _e590));
let _e594 = scUv[0u];
let _e597 = ((_e594 * _e592) + (_e590 * 7f));
let _e600 = given.uVar;
let _e601 = (1f - _e600);
let _e603 = scSd;
let _e606 = scSd;
param_20 = vec2<f32>(((floor(_e597) * _e601) + (_e603 * 7f)), (_e585 + (_e606 * 3f)));
let _e610 = hash21_f((&param_20));
let _e611 = fract(_e597);
let _e615 = scW;
let _e617 = scDyA;
let _e618 = scDyB;
let _e622 = scDyC;
param_21 = ((min(_e611, (1f - _e611)) / _e592) * _e615);
param_22 = 0.0035f;
let _e631 = scTh_ff((&param_21), (&param_22));
z = vec2<f32>(2.3f, 3.6f);
let _e634 = scUv;
let _e636 = scSd;
let _e638 = ((_e634 * vec2<f32>(2.3f, 3.6f)) + (vec2<f32>(1.7f, 0.9f) * _e636));
f_2 = (fract(_e638) - vec2<f32>(0.5f, 0.5f));
let _e642 = scSd;
param_23 = (floor(_e638) + vec2((_e642 * 5f)));
let _e646 = hash22_f((&param_23));
hh = _e646;
let _e649 = f_2;
let _e650 = (_e649 - ((_e646 - vec2<f32>(0.5f, 0.5f)) * 0.2f));
f_2 = _e650;
let _e652 = f_2[1u];
let _e655 = f_2[0u];
let _e658 = hh[0u];
let _e662 = (_e650 + ((vec2<f32>(-(_e652), _e655) * (_e658 - 0.5f)) * 0.3f));
f_2 = _e662;
let _e669 = scW;
let _e670 = scSpan;
ab = ((((abs(_e662) - vec2<f32>(0.17f, 0.17f)) - (_e646.yx * 0.17f)) * vec2<f32>(0.43478262f, 0.2777778f)) * vec2<f32>(_e669, _e670));
let _e674 = ab[0u];
let _e676 = ab[1u];
let _e677 = max(_e674, _e676);
let _e679 = hh[1u];
let _e682 = (step(0.42f, _e679) * step(_e600, 0.5f));
param_24 = _e677;
let _e683 = scIn_f((&param_24));
let _e684 = (_e683 * _e682);
let _e685 = scDyC;
let _e686 = scDyB;
let _e687 = hh[0u];
let _e691 = hh[0u];
let _e697 = mix((mix(mix(_e617, _e618, vec3(smoothstep(0.38f, 0.42f, _e610))), _e622, vec3(smoothstep(0.62f, 0.66f, _e610))) * (0.86f + (0.28f * fract((_e610 * 91.7f))))), (mix(_e685, _e686, vec3(step(0.5f, _e687))) * (0.8f + (0.35f * _e691))), vec3((_e684 * 0.85f)));
param_25 = abs(_e677);
param_26 = 0.0022f;
let _e701 = scTh_ff((&param_25), (&param_26));
let _e705 = ab[0u];
let _e706 = ab[1u];
if (_e705 > _e706) {
let _e708 = f_2[1u];
let _e709 = scSpan;
let _e712 = z[1u];
phi_6732_ = ((_e708 * _e709) / _e712);
} else {
let _e714 = f_2[0u];
let _e715 = scW;
let _e718 = z[0u];
phi_6732_ = ((_e714 * _e715) / _e718);
}
let _e721 = phi_6732_;
param_27 = abs((_e677 + 0.011f));
param_28 = 0.0016f;
let _e730 = scTh_ff((&param_27), (&param_28));
let _e733 = scQ;
return vec4<f32>(_e697.x, _e697.y, _e697.z, ((((0.45f * _e631) * _e601) + ((_e684 * 0.22f) + ((_e682 * 0.5f) * _e701))) + ((((_e682 * 0.7f) * _e730) * smoothstep(0.25f, 0.4f, abs((fract((_e721 * 46f)) - 0.5f)))) * (1f - smoothstep(0.002f, 0.006f, _e733)))));
}
fn scCloth_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var phi_6731_: f32;
var phi_6730_: f32;
var phi_6729_: f32;
var phi_6728_: f32;
var phi_6727_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e568 = (*q_1)[0u];
let _e570 = scT[0u];
let _e573 = scC[0u];
let _e574 = scT[0u];
phi_6731_ = 1f;
phi_6730_ = 0.5f;
phi_6729_ = clamp(((_e568 - _e570) / (_e573 - _e574)), 0f, 1f);
phi_6728_ = 0.5f;
phi_6727_ = 0i;
loop {
let _e579 = phi_6731_;
let _e581 = phi_6730_;
let _e583 = phi_6729_;
let _e585 = phi_6728_;
let _e587 = phi_6727_;
local = _e585;
local_1 = _e583;
local_2 = _e585;
local_3 = _e581;
local_4 = _e579;
local_5 = _e583;
local_6 = _e581;
local_7 = _e583;
local_8 = _e581;
local_9 = _e585;
local_10 = _e585;
local_11 = _e579;
if (_e587 < 2i) {
let _e590 = scT[1u];
let _e592 = scC[1u];
let _e593 = mix(_e590, _e592, _e583);
let _e595 = scH[1u];
let _e597 = scP[1u];
let _e599 = (mix(_e595, _e597, _e583) - _e593);
let _e601 = (*q_1)[1u];
let _e602 = scFl;
let _e612 = clamp((((_e601 - ((((0.3f * _e602) * _e583) * (1f - _e583)) * (0.15f + _e585))) - _e593) / _e599), -0.3f, 1.3f);
let _e616 = clamp(((4f * _e612) * (1f - _e612)), 0f, 1f);
let _e617 = scT[0u];
let _e619 = scH[0u];
let _e622 = scFl;
let _e624 = (mix(_e617, _e619, _e612) - ((0.02f * _e616) * _e622));
let _e625 = scC[0u];
let _e627 = scP[0u];
let _e629 = scRo;
let _e633 = max(((mix(_e625, _e627, _e612) + (_e629 * _e616)) - _e624), 0.03f);
let _e634 = (*q_1)[0u];
local_12 = _e599;
local_13 = _e633;
local_14 = clamp(((_e634 - _e624) / _e633), -0.3f, 1.3f);
local_15 = _e612;
continue;
} else {
break;
}
continuing {
let _e693 = local_12;
phi_6731_ = _e693;
let _e696 = local_13;
phi_6730_ = _e696;
let _e699 = local_14;
phi_6729_ = _e699;
let _e702 = local_15;
phi_6728_ = _e702;
phi_6727_ = (_e587 + 1i);
}
}
let _e639 = scPan;
let _e641 = local;
let _e643 = fract((_e641 * _e639));
let _e647 = given.uVar;
let _e651 = scFl;
let _e654 = (((_e643 * (1f - _e643)) * (0.112f - (0.08f * _e647))) * (1.3f - (0.8f * _e651)));
let _e656 = local_1;
let _e658 = local_2;
scUv = vec2<f32>(_e656, _e658);
let _e661 = local_3;
scW = _e661;
let _e663 = local_4;
scSpan = _e663;
let _e665 = local_5;
let _e668 = local_6;
let _e673 = local_7;
let _e676 = local_8;
let _e681 = local_9;
let _e684 = local_10;
let _e688 = local_11;
return max(max(((-(_e665) * _e668) + (0.5f * _e654)), (((_e673 - 1f) * _e676) + _e654)), (max(-(_e681), (_e684 - 1f)) * _e688));
}
fn scSail_f(col_1: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, q_2: ptr<function, vec2<f32>>) {
var param_29: vec2<f32>;
var uv_1: vec2<f32>;
var dye: vec4<f32>;
var m: vec4<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var c_9: vec3<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var phi_6765_: f32;
var phi_6767_: f32;
var phi_6768_: f32;
var phi_6771_: f32;
var phi_2076_: bool;
var phi_6772_: f32;
let _e595 = (*q_2);
param_29 = _e595;
let _e596 = scCloth_f((&param_29));
let _e597 = scQ;
if (_e596 < (_e597 + 0.012f)) {
let _e600 = scUv;
uv_1 = _e600;
let _e601 = scDyA;
dye = vec4<f32>(_e601.x, _e601.y, _e601.z, 0f);
m = vec4<f32>(0f, 0f, 0f, 0f);
let _e606 = scS;
if (_e606 > 0.05f) {
let _e608 = scDye_f();
dye = _e608;
}
let _e610 = uv_1[1u];
let _e611 = scPan;
let _e613 = fract((_e610 * _e611));
let _e614 = uv_1[1u];
let _e615 = scPan;
let _e618 = floor(((_e614 * _e615) + 0.5f));
let _e619 = uv_1[1u];
let _e620 = scPan;
let _e624 = scPan;
let _e626 = scSpan;
let _e627 = ((abs(((_e619 * _e620) - _e618)) / _e624) * _e626);
let _e628 = scFl;
let _e631 = given.uVar;
let _e636 = uv_1[0u];
let _e637 = (_e636 - 0.42f);
let _e638 = uv_1[0u];
let _e640 = uv_1[1u];
let _e643 = scFl;
let _e646 = uv_1[1u];
let _e648 = scSd;
param_30 = vec2<f32>((((_e638 * 11f) + (_e640 * 3f)) + (0.6f * _e643)), ((_e646 * 2.2f) + _e648));
let _e651 = noise_f((&param_30));
let _e652 = (_e651 - 0.5f);
let _e653 = uv_1[0u];
let _e655 = uv_1[1u];
let _e660 = scSd;
let _e664 = (_e652 + (0.2f * sin(((((_e653 * 34f) + (_e655 * 9f)) + (_e652 * 7f)) + _e660))));
let _e666 = scFl;
let _e671 = (((_e613 - 0.5f) * (0.2f + (0.5f * _e666))) + (0.12f * _e664));
let _e672 = scB;
if _e672 {
let _e673 = uv_1[0u];
let _e676 = uv_1[0u];
let _e678 = uv_1[0u];
phi_6765_ = ((0.35f - (1.35f * _e673)) + ((0.7f * _e676) * _e678));
} else {
let _e681 = scFl;
phi_6765_ = (((-1.2f * _e681) * _e637) * abs(_e637));
}
let _e687 = phi_6765_;
let _e694 = dye;
let _e695 = _e694.xyz;
let _e696 = scS;
if (_e696 > 0.1f) {
let _e698 = uv_1[0u];
let _e703 = uv_1[1u];
let _e704 = scPan;
let _e708 = scPan;
let _e712 = uv_1[0u];
let _e713 = uv_1[1u];
param_31 = clamp(mix(vec2<f32>(((floor((_e698 * 5f)) + 0.5f) * 0.2f), (1f - ((floor((_e703 * _e704)) + 0.5f) / _e708))), vec2<f32>(_e712, (1f - _e713)), vec2(_e631)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e719 = piece_f((&param_31));
m = _e719;
}
let _e720 = dot(_e695, vec3<f32>(0.4f, 0.4f, 0.4f));
let _e721 = m;
let _e724 = m[3u];
let _e731 = m[3u];
let _e732 = scB;
let _e735 = scS;
let _e742 = scKc;
let _e744 = scLv;
let _e746 = scB;
if _e746 {
phi_6767_ = 0.25f;
} else {
let _e747 = scK;
phi_6767_ = select(0.5f, 0.26f, (_e747 == 0i));
}
let _e751 = phi_6767_;
let _e754 = mix(mix(_e695, ((_e721.xyz / vec3(max(_e724, 0.08f))) * (0.45f + (0.6f * _e720))), vec3(((_e731 * select(0.5f, 0.35f, _e732)) * smoothstep(0.1f, 0.4f, _e735)))), (_e742 * (0.35f + (0.65f * _e720))), vec3((clamp(_e744, 0f, 1f) * _e751)));
let _e755 = (*p_5);
let _e756 = scSun;
let _e758 = ((_e755 - _e756) * vec2<f32>(1f, 0.85f));
let _e759 = dot(_e758, _e758);
let _e762 = exp((_e759 * -16f));
let _e764 = ((_e762 * _e762) * _e762);
let _e766 = (_e764 * (_e764 * _e762));
let _e768 = dye[3u];
let _e769 = dye[3u];
let _e774 = (1f / (1f + (_e768 * (1f + (0.8f * _e769)))));
let _e781 = given.uPad;
let _e786 = (1f - _e631);
let _e793 = scLv;
let _e796 = given.uEnergy;
let _e801 = scGu;
let _e805 = given.uCue;
let _e807 = uv_1[1u];
param_32 = 0.45f;
param_33 = abs(((_e807 - 1.2f) + (1.3f * (1f - _e805))));
let _e813 = scNr_f((&param_32), (&param_33));
let _e817 = (((((0.62f + (0.4f / (1f + (3f * _e759)))) + ((1.1f * _e762) * (0.8f + (0.5f * _e781)))) + (((_e786 * 2.2f) * _e766) * (0.7f + (0.6f * _e781)))) * (1f + ((0.4f * _e793) * (0.4f + _e796)))) * ((1f + (0.4f * _e801)) * (1f + ((1.1f * _e805) * _e813))));
let _e818 = scK;
phi_6768_ = _e817;
if (_e818 == 1i) {
let _e821 = given.uHits;
let _e825 = given.uOwn[5i];
phi_6768_ = (_e817 * (1f + ((0.6f * _e821) * (1f + (1.5f * max(_e825, 0f))))));
}
let _e833 = phi_6768_;
let _e836 = given.uOwn[3i];
let _e838 = scK;
phi_6771_ = _e833;
if ((_e836 < 0f) && (_e838 == 0i)) {
let _e843 = given.uHits;
let _e846 = scUv[1u];
param_34 = 0.5f;
param_35 = abs(((_e846 - 1.1f) + (1.2f * (1f - _e843))));
let _e852 = scNr_f((&param_34), (&param_35));
phi_6771_ = (_e833 * (1f - (((0.55f * _e836) * _e843) * _e852)));
}
let _e857 = phi_6771_;
let _e858 = scGl;
let _e861 = scNt;
let _e864 = scSh;
let _e865 = scLit;
let _e866 = scNt;
c_9 = ((_e754 * ((((_e858 * _e857) * _e774) * mix(0.78f, 0.85f, _e861)) + (mix(_e864, _e865, vec3((0.3f * _e866))) * 0.34f))) * (((1f + ((0.75f * ((1f - _e628) * (1f - (0.5f * _e631)))) * _e664)) + (0.5f * _e671)) + _e687));
let _e874 = scB;
if _e874 {
let _e875 = scKc;
let _e876 = scLv;
let _e883 = uv_1[0u];
let _e885 = scW;
let _e887 = uv_1[1u];
let _e888 = scSpan;
let _e891 = length(vec2<f32>(((_e883 - 0.35f) * _e885), (_e887 * _e888)));
let _e896 = scLv;
let _e906 = c_9;
c_9 = (_e906 + ((((mix(vec3<f32>(1f, 0.72f, 0.42f), _e875, vec3((0.75f * clamp((_e876 * 1.5f), 0f, 1f)))) * _e754) * exp((_e891 * -2.8f))) * (0.1f + ((0.75f * _e896) * (0.5f + _e796)))) * (1f - (0.5f * abs(_e671)))));
}
let _e909 = c_9[0u];
let _e911 = c_9[1u];
let _e913 = c_9[2u];
let _e915 = max(_e909, max(_e911, _e913));
let _e923 = c_9;
let _e925 = scGl;
c_9 = mix((_e923 * mix(1f, (((1f - exp((-1.55f * _e915))) / max(_e915, 0.02f)) * 1.08f), 0.85f)), _e925, vec3((((0.4f * _e766) * _e786) * _e774)));
let _e932 = (*q_2)[0u];
let _e935 = (*q_2)[1u];
param_36 = abs(((_e932 + 0.05f) - (0.03f * _e935)));
param_37 = 0.011f;
let _e939 = scTh_ff((&param_36), (&param_37));
let _e942 = c_9;
c_9 = (_e942 * (1f - (0.45f * _e939)));
let _e944 = (_e618 > 0.5f);
phi_2076_ = _e944;
if _e944 {
let _e945 = scPan;
phi_2076_ = (_e618 < (_e945 - 0.5f));
}
let _e949 = phi_2076_;
if _e949 {
let _e950 = scK;
if (_e950 < 2i) {
let _e954 = scK;
let _e960 = given.uBands[clamp(((i32(_e618) - 1i) + (_e954 * 8i)), 0i, 15i)];
phi_6772_ = _e960;
} else {
let _e962 = given.uLevel;
phi_6772_ = (_e962 * 0.5f);
}
let _e965 = phi_6772_;
param_38 = 0.02f;
param_39 = _e627;
let _e966 = scNr_f((&param_38), (&param_39));
let _e971 = c_9;
let _e972 = (_e971 * (1f - ((0.3f * _e966) * step(_e613, 0.5f))));
c_9 = _e972;
let _e973 = scDk;
let _e975 = scGl;
let _e984 = scB;
param_40 = _e627;
param_41 = select(0.0062f, 0.0035f, _e984);
let _e986 = scTh_ff((&param_40), (&param_41));
c_9 = mix(_e972, mix((_e973 * 1.25f), (_e975 * 0.95f), vec3((0.18f + ((0.75f * _e965) * (0.4f + (0.6f * _e796)))))), vec3(_e986));
}
let _e989 = c_9;
let _e990 = scDk;
param_42 = abs((_e596 + 0.003f));
param_43 = 0.003f;
let _e993 = scTh_ff((&param_42), (&param_43));
let _e996 = mix(_e989, _e990, vec3((0.5f * _e993)));
c_9 = _e996;
param_44 = _e996;
let _e997 = scMist_f((&param_44));
let _e998 = (*col_1);
param_45 = _e998;
param_46 = _e997;
param_47 = _e596;
scPut_f((&param_45), (&param_46), (&param_47));
let _e999 = param_45;
(*col_1) = _e999;
let _e1000 = (*col_1);
let _e1001 = scDk;
param_48 = _e1001;
let _e1002 = scMist_f((&param_48));
let _e1003 = uv_1[1u];
let _e1006 = uv_1[1u];
let _e1009 = scSpan;
let _e1011 = scB;
param_49 = (min(abs((_e1003 - 1f)), abs(_e1006)) * _e1009);
param_50 = select(0.009f, 0.006f, _e1011);
let _e1013 = scTh_ff((&param_49), (&param_50));
let _e1014 = uv_1[0u];
(*col_1) = mix(_e1000, _e1002, vec3((_e1013 * step(abs((_e1014 - 0.5f)), 0.5f))));
}
return;
}
fn scLn_f(q_3: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e569 = (*b);
let _e570 = (*a_1);
let _e571 = (_e569 - _e570);
let _e572 = (*q_3);
let _e573 = (*a_1);
let _e574 = (_e572 - _e573);
return length((_e574 - (_e571 * clamp((dot(_e574, _e571) / dot(_e571, _e571)), 0f, 1f))));
}
fn scRig_f(col_2: ptr<function, vec3<f32>>, t: ptr<function, vec2<f32>>) {
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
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
var phi_6773_: vec3<f32>;
var phi_6774_: i32;
let _e585 = scDk;
param_51 = _e585;
let _e586 = scMist_f((&param_51));
let _e587 = scB;
if _e587 {
let _e588 = scDk;
let _e589 = scLit;
param_52 = mix(_e588, _e589, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e591 = scMist_f((&param_52));
phi_6773_ = _e591;
} else {
phi_6773_ = _e586;
}
let _e593 = phi_6773_;
let _e594 = (*col_2);
let _e595 = scB;
let _e598 = scB;
let _e601 = (*t);
param_53 = _e601;
param_54 = vec2<f32>(-0.044f, select(0.18f, 0.12f, _e595));
param_55 = vec2<f32>(-0.01f, select(1.14f, 1.56f, _e598));
let _e602 = scLn_f((&param_53), (&param_54), (&param_55));
let _e604 = (*t)[1u];
param_56 = _e602;
param_57 = (0.011f * (1.25f - (0.5f * _e604)));
let _e608 = scTh_ff((&param_56), (&param_57));
(*col_2) = mix(_e594, _e586, vec3(_e608));
let _e611 = (*col_2);
let _e612 = scB;
let _e615 = scB;
let _e618 = (*t);
param_58 = _e618;
param_59 = vec2<f32>(-0.012f, select(1.12f, 1.4f, _e612));
param_60 = select(vec2<f32>(-0.55f, 0.25f), vec2<f32>(-0.5f, 0.12f), vec2(_e615));
let _e619 = scLn_f((&param_58), (&param_59), (&param_60));
param_61 = _e619;
param_62 = 0.0016f;
let _e620 = scTh_ff((&param_61), (&param_62));
(*col_2) = mix(_e611, _e593, vec3((0.7f * _e620)));
phi_6774_ = 0i;
loop {
let _e625 = phi_6774_;
let _e627 = (*t)[0u];
let _e629 = scS;
let _e632 = scB;
if (_e625 < select(0i, 4i, (((_e627 > 0.2f) && (_e629 > 0.07f)) && !(_e632)))) {
let _e638 = (0.22f * f32(_e625));
let _e639 = (0.16f + _e638);
let _e640 = (*col_2);
let _e641 = scC;
let _e642 = scP;
let _e645 = scRo;
let _e652 = (*t);
param_63 = _e652;
param_64 = (mix(_e641, _e642, vec2(_e639)) + vec2<f32>((((_e645 * 4f) * _e639) * (0.84000003f - _e638)), 0f));
param_65 = vec2<f32>(0.56f, 0.23f);
let _e653 = scLn_f((&param_63), (&param_64), (&param_65));
param_66 = _e653;
param_67 = 0.0014f;
let _e654 = scTh_ff((&param_66), (&param_67));
(*col_2) = mix(_e640, _e586, vec3((0.75f * _e654)));
continue;
} else {
break;
}
continuing {
phi_6774_ = (_e625 + 1i);
}
}
return;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e567 = (*a_2);
let _e568 = cos(_e567);
let _e569 = (*a_2);
let _e570 = sin(_e569);
return mat2x2<f32>(vec2<f32>(_e568, -(_e570)), vec2<f32>(_e570, _e568));
}
fn scWheel_f(q_4: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, turn_1: ptr<function, f32>) -> f32 {
var param_68: f32;
var param_69: f32;
let _e571 = (*q_4);
let _e572 = length(_e571);
let _e574 = (*q_4)[1u];
let _e576 = (*q_4)[0u];
let _e579 = (*turn_1);
let _e582 = given.uTravel;
let _e584 = (*r_1);
let _e597 = (*r_1);
param_68 = (abs(((_e572 - _e597) + 0.007f)) - 0.0085f);
let _e602 = scIn_f((&param_68));
param_69 = (_e572 - 0.024f);
let _e604 = scIn_f((&param_69));
let _e606 = (*r_1);
let _e609 = scQ;
return max(max(_e602, _e604), (clamp((0.5f - (max((((abs((fract((((atan2(_e574, (_e576 + 0.000001f)) + _e579) + (fract(((_e582 * 0.12f) / (6.2831855f * _e584))) * 6.2831855f)) * 1.59155f)) - 0.5f)) * _e572) * 0.62832f) - 0.004f), (_e572 - _e606)) / (_e609 + 0.003f))), 0f, 1f) * 0.95f));
}
fn scCart_f(col_3: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>) {
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var w_2: vec4<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var j: vec2<f32>;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
let _e610 = scDk;
param_70 = _e610;
let _e611 = scMist_f((&param_70));
let _e612 = scDk;
let _e613 = scGl;
param_71 = mix(_e612, _e613, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e615 = scMist_f((&param_71));
let _e617 = (*q_5)[0u];
let _e620 = select(vec4<f32>(0.33f, 0.155f, 0.12f, 1f), vec4<f32>(-0.2f, 0.135f, 0.098f, 1f), vec4((_e617 < 0.04f)));
w_2 = _e620;
let _e621 = (*col_3);
let _e622 = scMs;
let _e624 = (*q_5);
param_72 = (_e624 - _e620.xy);
let _e628 = w_2[2u];
param_73 = _e628;
let _e630 = w_2[3u];
param_74 = _e630;
let _e631 = scWheel_f((&param_72), (&param_73), (&param_74));
(*col_3) = mix(_e621, mix(_e611, _e622, vec3<f32>(0.14f, 0.14f, 0.14f)), vec3(_e631));
let _e634 = (*q_5)[0u];
if (_e634 < -0.45f) {
let _e637 = given.uTime;
let _e639 = scSd;
param_75 = (0.09f * sin(((_e637 * 0.7f) + _e639)));
let _e643 = rot_f((&param_75));
let _e644 = (*q_5);
let _e646 = (_e643 * (_e644 - vec2<f32>(-0.535f, 0.245f)));
j = _e646;
let _e647 = (*col_3);
param_76 = _e646;
param_77 = vec2<f32>(0f, 0f);
param_78 = vec2<f32>(0f, -0.07f);
let _e648 = scLn_f((&param_76), (&param_77), (&param_78));
param_79 = _e648;
param_80 = 0.0026f;
let _e649 = scTh_ff((&param_79), (&param_80));
(*col_3) = mix(_e647, _e611, vec3(_e649));
let _e653 = j[0u];
param_81 = 0.016f;
param_82 = abs((_e653 + 0.018f));
let _e656 = scNr_f((&param_81), (&param_82));
let _e659 = j[1u];
let _e668 = j[0u];
let _e671 = j[1u];
let _e677 = (*col_3);
param_83 = _e677;
param_84 = mix(_e611, _e615, vec3(((0.5f * _e656) * step(_e659, -0.07f))));
param_85 = min((length(((_e646 + vec2<f32>(0f, 0.108f)) * vec2<f32>(1f, 0.82f))) - 0.034f), max((abs(_e668) - 0.012f), (abs((_e671 + 0.07f)) - 0.012f)));
scPut_f((&param_83), (&param_84), (&param_85));
let _e678 = param_83;
(*col_3) = _e678;
}
let _e679 = (*q_5)[0u];
let _e680 = (_e679 - 0.02f);
let _e683 = (_e680 < 0f);
let _e686 = (0.165f + (((0.32f * _e680) * _e680) * select(0.9f, 1.5f, _e683)));
let _e689 = (0.085f + ((0.42f * _e680) * _e680));
let _e691 = (*q_5)[1u];
let _e693 = (*q_5)[1u];
let _e698 = (*q_5)[1u];
let _e704 = (*q_5)[0u];
let _e706 = (*q_5)[1u];
param_86 = vec2<f32>((_e704 * 9f), (_e706 * 120f));
let _e709 = noise_f((&param_86));
let _e715 = (*q_5)[1u];
let _e728 = (*q_5)[1u];
param_87 = abs(((_e728 - _e686) + 0.004f));
param_88 = 0.0045f;
let _e732 = scTh_ff((&param_87), (&param_88));
let _e736 = (*col_3);
param_89 = _e736;
param_90 = mix(mix(mix(_e611, _e615, vec3((0.05f + (0.16f * _e709)))), (_e611 * 0.6f), vec3((0.7f * smoothstep(0.4f, 0.5f, abs((fract((((_e715 - _e689) / max((_e686 - _e689), 0.01f)) * 3f)) - 0.5f)))))), _e615, vec3((0.75f * _e732)));
param_91 = max(max((_e691 - _e686), (_e689 - _e693)), ((abs(_e680) - 0.4f) - ((_e698 - _e689) * select(0.33f, 0.88f, _e683))));
scPut_f((&param_89), (&param_90), (&param_91));
let _e737 = param_89;
(*col_3) = _e737;
let _e738 = (*q_5)[0u];
let _e740 = (*q_5)[1u];
param_92 = vec2<f32>(abs(_e738), _e740);
param_93 = vec2<f32>(0.3f, 0.2f);
param_94 = vec2<f32>(0.56f, 0.25f);
let _e742 = scLn_f((&param_92), (&param_93), (&param_94));
let _e744 = (*col_3);
param_95 = _e744;
param_96 = _e611;
param_97 = (_e742 - 0.006f);
scPut_f((&param_95), (&param_96), (&param_97));
let _e745 = param_95;
(*col_3) = _e745;
let _e746 = (*q_5);
let _e751 = (*q_5);
let _e757 = (*q_5)[1u];
let _e762 = (*q_5)[0u];
let _e766 = (*q_5)[1u];
let _e772 = (*col_3);
param_98 = _e772;
param_99 = mix((_e611 * 1.4f), _e615, vec3((0.55f * smoothstep(0.205f, 0.24f, _e757))));
param_100 = min(min((length(((_e746 - vec2<f32>(0.17f, 0.2f)) * vec2<f32>(0.75f, 1f))) - 0.045f), (length((_e751 - vec2<f32>(0.08f, 0.2f))) - 0.04f)), max((abs((_e762 + 0.2f)) - 0.055f), (abs((_e766 - 0.205f)) - 0.035f)));
scPut_f((&param_98), (&param_99), (&param_100));
let _e773 = param_98;
(*col_3) = _e773;
let _e774 = (*q_5);
let _e779 = (*q_5)[1u];
let _e782 = (*q_5);
let _e787 = (*q_5)[1u];
let _e788 = (_e787 - 0.275f);
let _e789 = (*q_5)[0u];
let _e795 = (*col_3);
param_101 = _e795;
param_102 = mix(_e611, _e615, vec3((0.35f * smoothstep(0f, 0.05f, (0.385f - _e789)))));
param_103 = min(max((length(((_e774 - vec2<f32>(0.385f, 0.2f)) * vec2<f32>(1.35f, 0.8f))) - 0.052f), (0.19f - _e779)), (length((_e782 - vec2<f32>(0.378f, 0.265f))) - 0.019f));
scPut_f((&param_101), (&param_102), (&param_103));
let _e796 = param_101;
(*col_3) = _e796;
let _e802 = (*q_5)[0u];
let _e810 = (*col_3);
param_104 = _e810;
param_105 = mix((_e611 * 1.3f), _e615, vec3((0.8f * smoothstep(0.01f, 0.03f, _e788))));
param_106 = max((((abs((_e802 - 0.378f)) * 0.5f) + _e788) - 0.03f), (0.275f - _e787));
scPut_f((&param_104), (&param_105), (&param_106));
let _e811 = param_104;
(*col_3) = _e811;
let _e812 = (*q_5)[0u];
let _e815 = select(vec4<f32>(0.27f, 0.125f, 0.13f, 0f), vec4<f32>(-0.27f, 0.1f, 0.105f, 0f), vec4((_e812 < 0f)));
w_2 = _e815;
let _e816 = (*col_3);
let _e819 = (*q_5);
param_107 = (_e819 - _e815.xy);
let _e822 = w_2[2u];
param_108 = _e822;
let _e823 = w_2[3u];
param_109 = _e823;
let _e824 = scWheel_f((&param_107), (&param_108), (&param_109));
(*col_3) = mix(_e816, mix((_e611 * 0.8f), _e615, vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(_e824));
return;
}
fn scBoat_f(col_4: ptr<function, vec3<f32>>, q_6: ptr<function, vec2<f32>>) {
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: f32;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: f32;
let _e600 = scDk;
param_110 = _e600;
let _e601 = scMist_f((&param_110));
let _e602 = scDk;
let _e603 = scLit;
param_111 = mix(_e602, _e603, vec3<f32>(0.7f, 0.7f, 0.7f));
let _e605 = scMist_f((&param_111));
let _e607 = (*q_6)[0u];
let _e610 = (*q_6)[1u];
(*q_6)[1u] = (_e610 + (0.05f * _e607));
let _e612 = (*q_6)[0u];
let _e613 = (_e612 - 0.03f);
let _e614 = (*q_6);
param_112 = _e614;
param_113 = vec2<f32>(0.17f, 0.05f);
param_114 = vec2<f32>(-0.06f, 0.15f);
let _e615 = scLn_f((&param_112), (&param_113), (&param_114));
let _e617 = (*q_6);
param_115 = _e617;
param_116 = vec2<f32>(-0.14f, 0.118f);
param_117 = vec2<f32>(0f, 0.112f);
let _e618 = scLn_f((&param_115), (&param_116), (&param_117));
let _e622 = (*col_4);
param_118 = _e622;
param_119 = mix(_e601, _e605, vec3<f32>(0.45f, 0.45f, 0.45f));
param_120 = min((_e615 - 0.009f), (_e618 - 0.006f));
scPut_f((&param_118), (&param_119), (&param_120));
let _e623 = param_118;
(*col_4) = _e623;
let _e624 = (*q_6)[1u];
let _e640 = (*q_6)[1u];
let _e647 = (*col_4);
param_121 = _e647;
param_122 = mix(_e601, _e605, vec3(((0.85f * smoothstep(-0.01f, 0.03f, (_e640 - 0.1f))) + 0.08f)));
param_123 = max((abs(((_e624 - 0.1f) - ((0.03f * _e613) * _e613))) - (0.036f * sqrt(max((1f - ((_e613 * _e613) * 2.5f)), 0f)))), (abs(_e613) - 0.63f));
scPut_f((&param_121), (&param_122), (&param_123));
let _e648 = param_121;
(*col_4) = _e648;
let _e649 = (*q_6);
param_124 = _e649;
param_125 = vec2<f32>(-0.53f, 0.02f);
param_126 = vec2<f32>(-0.54f, 0.1f);
let _e650 = scLn_f((&param_124), (&param_125), (&param_126));
let _e652 = (*q_6);
param_127 = _e652;
param_128 = vec2<f32>(-0.6f, 0.012f);
param_129 = vec2<f32>(-0.47f, 0.01f);
let _e653 = scLn_f((&param_127), (&param_128), (&param_129));
let _e656 = (*q_6);
param_130 = _e656;
param_131 = vec2<f32>(0.17f, 0.015f);
param_132 = vec2<f32>(0.17f, 0.05f);
let _e657 = scLn_f((&param_130), (&param_131), (&param_132));
let _e660 = (*q_6);
param_133 = _e660;
param_134 = vec2<f32>(0.07f, 0.01f);
param_135 = vec2<f32>(0.28f, 0.012f);
let _e661 = scLn_f((&param_133), (&param_134), (&param_135));
let _e664 = (*q_6)[1u];
let _e669 = (*col_4);
param_136 = _e669;
param_137 = mix(_e601, _e605, vec3((0.6f * smoothstep(0f, 0.014f, _e664))));
param_138 = min(min(min((_e650 - 0.006f), (_e653 - 0.009f)), (_e657 - 0.008f)), (_e661 - 0.011f));
scPut_f((&param_136), (&param_137), (&param_138));
let _e670 = param_136;
(*col_4) = _e670;
let _e671 = (*q_6);
let _e676 = (*q_6);
let _e682 = (*col_4);
param_139 = _e682;
param_140 = mix(_e601, _e605, vec3<f32>(0.1f, 0.1f, 0.1f));
param_141 = min((length(((_e671 - vec2<f32>(0.36f, 0.145f)) * vec2<f32>(0.5f, 1f))) - 0.03f), (length((_e676 - vec2<f32>(0.3f, 0.175f))) - 0.022f));
scPut_f((&param_139), (&param_140), (&param_141));
let _e683 = param_139;
(*col_4) = _e683;
return;
}
fn scOn_f(k_2: ptr<function, i32>) -> f32 {
var phi_6726_: f32;
let _e567 = (*k_2);
let _e569 = (*k_2);
if ((_e567 == 0i) || (_e569 == 5i)) {
phi_6726_ = 1f;
} else {
let _e574 = given.uOwn[3i];
let _e576 = (*k_2);
phi_6726_ = clamp((1f + (min(_e574, 0f) * (1.6f - (0.16f * f32(_e576))))), 0f, 1f);
}
let _e584 = phi_6726_;
return _e584;
}
fn scLe_f(k_3: ptr<function, i32>) -> f32 {
var phi_6721_: f32;
var phi_6722_: f32;
var phi_6723_: f32;
var phi_6724_: f32;
var phi_6725_: f32;
let _e567 = (*k_3);
if (_e567 == 1i) {
let _e570 = given.uHits;
phi_6725_ = _e570;
} else {
let _e571 = (*k_3);
if (_e571 == 2i) {
let _e574 = given.uDrone;
phi_6724_ = _e574;
} else {
let _e575 = (*k_3);
if (_e575 == 3i) {
let _e578 = given.uPhrase;
phi_6723_ = _e578;
} else {
let _e579 = (*k_3);
if (_e579 == 4i) {
let _e582 = given.uTexture;
phi_6722_ = _e582;
} else {
let _e583 = (*k_3);
if (_e583 == 5i) {
let _e586 = given.uLevel;
phi_6721_ = (_e586 * 0.6f);
} else {
let _e589 = given.uPad;
phi_6721_ = _e589;
}
let _e591 = phi_6721_;
phi_6722_ = _e591;
}
let _e593 = phi_6722_;
phi_6723_ = _e593;
}
let _e595 = phi_6723_;
phi_6724_ = _e595;
}
let _e597 = phi_6724_;
phi_6725_ = _e597;
}
let _e599 = phi_6725_;
return _e599;
}
fn scTake_f(k_4: ptr<function, i32>) {
var param_142: i32;
var param_143: i32;
var param_144: i32;
var param_145: i32;
var param_146: i32;
var param_147: i32;
var phi_6780_: f32;
var phi_6781_: vec3<f32>;
var phi_6782_: vec3<f32>;
var phi_6783_: vec3<f32>;
var phi_6784_: vec3<f32>;
var phi_6785_: vec3<f32>;
let _e573 = (*k_4);
let _e574 = f32(_e573);
let _e576 = given.uTime;
let _e580 = sin(((_e576 * 0.5f) - (_e574 * 1.15f)));
let _e581 = (*k_4);
let _e584 = scAt[_e581][1u];
let _e587 = max((1f - (1.6f * _e584)), 0f);
let _e588 = (*k_4);
scK = _e588;
let _e589 = (*k_4);
let _e592 = scAt[_e589][1u];
scS = _e592;
scSd = (1.7f + (_e574 * 2.3f));
let _e595 = (*k_4);
param_142 = _e595;
let _e596 = scLe_f((&param_142));
scLv = _e596;
let _e597 = (*k_4);
param_143 = _e597;
let _e598 = scHue_f((&param_143));
scKc = _e598;
let _e599 = (*k_4);
param_144 = _e599;
let _e600 = scOn_f((&param_144));
scAl = _e600;
let _e602 = given.uPhrase;
let _e604 = (0.5f + (0.5f * _e580));
scGu = ((_e602 * _e604) * _e604);
let _e607 = scB;
let _e609 = (*k_4);
if (_e609 == 1i) {
let _e612 = given.uHits;
phi_6780_ = ((4f * _e612) * (1f - _e612));
} else {
let _e616 = scLv;
phi_6780_ = _e616;
}
let _e618 = phi_6780_;
let _e623 = scGu;
let _e627 = given.uCue;
scFl = clamp(((((select(0.24f, 0.7f, _e607) + (0.65f * _e618)) + (0.06f * _e580)) + (0.2f * _e623)) + ((0.5f * _e627) * (1f - _e627))), 0f, 1f);
let _e633 = scHa;
let _e638 = (*k_4);
scTn = (clamp((((_e633 * _e587) * _e587) * _e587), 0f, 1f) * select(1f, 0.4f, (_e638 == 5i)));
let _e642 = (*k_4);
let _e644 = (*k_4);
if ((_e642 == 1i) || (_e644 == 4i)) {
phi_6782_ = vec3<f32>(0.93f, 0.83f, 0.66f);
} else {
let _e647 = (*k_4);
if (_e647 == 2i) {
phi_6781_ = vec3<f32>(0.38f, 0.42f, 0.52f);
} else {
let _e649 = (*k_4);
phi_6781_ = select(vec3<f32>(0.72f, 0.3f, 0.16f), vec3<f32>(0.86f, 0.56f, 0.24f), vec3((_e649 == 3i)));
}
let _e654 = phi_6781_;
phi_6782_ = _e654;
}
let _e656 = phi_6782_;
scDyA = _e656;
let _e657 = (*k_4);
if (_e657 == 1i) {
phi_6784_ = vec3<f32>(0.84f, 0.68f, 0.5f);
} else {
let _e659 = (*k_4);
if (_e659 == 2i) {
phi_6783_ = vec3<f32>(0.5f, 0.5f, 0.56f);
} else {
let _e661 = (*k_4);
phi_6783_ = select(vec3<f32>(0.86f, 0.56f, 0.24f), vec3<f32>(0.72f, 0.3f, 0.16f), vec3((_e661 > 2i)));
}
let _e666 = phi_6783_;
phi_6784_ = _e666;
}
let _e668 = phi_6784_;
scDyB = _e668;
let _e669 = (*k_4);
if (_e669 == 0i) {
phi_6785_ = vec3<f32>(0.93f, 0.83f, 0.66f);
} else {
let _e671 = (*k_4);
phi_6785_ = select(vec3<f32>(0.38f, 0.42f, 0.52f), vec3<f32>(0.72f, 0.3f, 0.16f), vec3((_e671 == 2i)));
}
let _e676 = phi_6785_;
scDyC = _e676;
let _e677 = scB;
if _e677 {
scDyA = vec3<f32>(0.83f, 0.86f, 0.9f);
let _e678 = scDyA;
scDyB = (_e678 * 0.96f);
let _e680 = scDyA;
scDyC = (_e680 * 1.04f);
}
let _e684 = given.uOwn[7i];
if (_e684 != 0f) {
let _e686 = (*k_4);
param_145 = _e686;
let _e687 = scKind_f((&param_145));
let _e690 = given.uKind[_e687];
let _e691 = (*k_4);
let _e692 = (_e691 + 2i);
param_146 = (_e692 - (i32(floor((f32(_e692) / f32(6i)))) * 6i));
let _e700 = scKind_f((&param_146));
let _e703 = given.uKind[_e700];
let _e704 = (*k_4);
let _e705 = (_e704 + 3i);
param_147 = (_e705 - (i32(floor((f32(_e705) / f32(6i)))) * 6i));
let _e713 = scKind_f((&param_147));
let _e716 = given.uKind[_e713];
let _e720 = scDyA;
let _e723 = vec3(clamp((abs(_e684) * 1.4f), 0f, 1f));
scDyA = mix(_e720, ((_e690 * 0.95f) + vec3<f32>(0.05f, 0.05f, 0.05f)), _e723);
let _e725 = scDyB;
let _e726 = (_e684 < 0f);
let _e727 = vec3(_e726);
scDyB = mix(_e725, mix(_e690, select(vec3<f32>(0.9f, 0.9f, 0.9f), _e703, _e727), vec3(select(0.3f, 0.85f, _e726))), _e723);
let _e733 = scDyC;
scDyC = mix(_e733, mix(_e690, select(_e703, _e716, _e727), vec3<f32>(0.8f, 0.8f, 0.8f)), _e723);
}
let _e737 = (*k_4);
if (_e737 == 5i) {
let _e739 = scB;
let _e741 = select(vec3<f32>(0.06f, 0.22f, 0.78f), vec3<f32>(0.3f, 0.5f, 1f), vec3(_e739));
scDyC = _e741;
scDyB = _e741;
scDyA = _e741;
scKc = vec3<f32>(0.2f, 0.4f, 1f);
}
return;
}
fn scPlates_f(g: ptr<function, vec2<f32>>, ft: ptr<function, vec2<f32>>, off: ptr<function, vec2<f32>>, toSun: ptr<function, vec2<f32>>) -> vec4<f32> {
var l: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var phi_6738_: vec2<f32>;
var phi_6737_: vec2<f32>;
var phi_6736_: vec2<f32>;
var phi_6735_: i32;
var phi_6744_: f32;
var phi_6742_: f32;
var phi_6745_: vec2<f32>;
var phi_6743_: f32;
var phi_6741_: f32;
var phi_6739_: i32;
var phi_6751_: vec2<f32>;
var phi_6748_: vec2<f32>;
var phi_6759_: f32;
var phi_6750_: vec2<f32>;
var phi_6760_: vec2<f32>;
var phi_6758_: f32;
var phi_6756_: f32;
var phi_6752_: vec2<f32>;
var phi_6749_: vec2<f32>;
var local_16: vec2<f32>;
var local_17: vec2<f32>;
var local_18: vec2<f32>;
var local_19: vec2<f32>;
var local_20: vec2<f32>;
var local_21: vec2<f32>;
var local_22: vec2<f32>;
var local_23: vec2<f32>;
var local_24: f32;
var local_25: f32;
var local_26: vec2<f32>;
var local_27: f32;
var local_28: f32;
var local_29: vec2<f32>;
var local_30: vec2<f32>;
let _e573 = (*off);
let _e577 = (_e573 - (floor((_e573 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f)));
let _e579 = (*g)[0u];
let _e581 = (*g)[1u];
let _e584 = (*g)[1u];
phi_6738_ = vec2<f32>(0f, 0f);
phi_6737_ = vec2<f32>(9f, 9f);
phi_6736_ = vec2<f32>(9f, 9f);
phi_6735_ = -1i;
phi_6744_ = 1000f;
phi_6742_ = 1000f;
loop {
let _e591 = phi_6738_;
let _e593 = phi_6737_;
let _e595 = phi_6736_;
let _e597 = phi_6735_;
let _e599 = phi_6744_;
let _e601 = phi_6742_;
local_16 = _e595;
local_17 = _e593;
local_18 = _e593;
local_19 = _e595;
local_20 = _e591;
if (_e597 <= 1i) {
phi_6745_ = _e593;
phi_6743_ = _e599;
phi_6741_ = _e601;
phi_6739_ = -1i;
phi_6751_ = _e591;
phi_6748_ = _e595;
loop {
let _e604 = phi_6745_;
let _e606 = phi_6743_;
let _e608 = phi_6741_;
let _e610 = phi_6739_;
let _e612 = phi_6751_;
let _e614 = phi_6748_;
local_21 = _e612;
local_22 = _e604;
local_23 = _e614;
local_24 = _e606;
local_25 = _e608;
if (_e610 <= 1i) {
let _e619 = (floor(((vec2<f32>((_e579 - (_e581 * 0.57735f)), (_e584 * 1.1547f)) + _e577) + vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32(_e610), f32(_e597)));
let _e623 = (_e619 - (floor((_e619 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f)));
l = (_e619 - _e577);
let _e626 = l[0u];
let _e628 = l[1u];
let _e631 = l[1u];
param_148 = (_e623 + vec2<f32>(0.5f, 0.5f));
let _e635 = hash22_f((&param_148));
let _e639 = (*g);
let _e640 = ((vec2<f32>((_e626 + (0.5f * _e628)), (_e631 * 0.866f)) + ((_e635 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) - _e639);
let _e641 = dot(_e640, _e640);
if (_e641 < _e608) {
phi_6760_ = _e640;
phi_6758_ = _e608;
phi_6756_ = _e641;
phi_6752_ = _e623;
phi_6749_ = _e604;
} else {
phi_6759_ = _e606;
phi_6750_ = _e614;
if (_e641 < _e606) {
phi_6759_ = _e641;
phi_6750_ = _e640;
}
let _e645 = phi_6759_;
let _e647 = phi_6750_;
phi_6760_ = _e604;
phi_6758_ = _e645;
phi_6756_ = _e608;
phi_6752_ = _e612;
phi_6749_ = _e647;
}
let _e649 = phi_6760_;
let _e651 = phi_6758_;
let _e653 = phi_6756_;
let _e655 = phi_6752_;
let _e657 = phi_6749_;
local_26 = _e649;
local_27 = _e651;
local_28 = _e653;
local_29 = _e655;
local_30 = _e657;
continue;
} else {
break;
}
continuing {
let _e703 = local_26;
phi_6745_ = _e703;
let _e706 = local_27;
phi_6743_ = _e706;
let _e709 = local_28;
phi_6741_ = _e709;
phi_6739_ = (_e610 + 1i);
let _e713 = local_29;
phi_6751_ = _e713;
let _e716 = local_30;
phi_6748_ = _e716;
}
}
continue;
} else {
break;
}
continuing {
let _e687 = local_21;
phi_6738_ = _e687;
let _e690 = local_22;
phi_6737_ = _e690;
let _e693 = local_23;
phi_6736_ = _e693;
phi_6735_ = (_e597 + 1i);
let _e697 = local_24;
phi_6744_ = _e697;
let _e700 = local_25;
phi_6742_ = _e700;
}
}
let _e661 = local_16;
let _e663 = local_17;
let _e666 = normalize(((_e661 - _e663) + vec2<f32>(0.00001f, 0.00001f)));
let _e668 = local_18;
let _e670 = local_19;
let _e676 = (*ft);
let _e679 = local_20;
param_149 = (_e679 + vec2<f32>(7.3f, 7.3f));
let _e681 = hash21_f((&param_149));
let _e682 = (*toSun);
return vec4<f32>(max(dot(((_e668 + _e670) * 0.5f), _e666), 0f), dot(abs(_e666), _e676), _e681, dot(_e666, _e682));
}
fn scGround_f(p_6: ptr<function, vec2<f32>>, sky: ptr<function, vec3<f32>>) -> vec3<f32> {
var g_1: vec2<f32>;
var dir: vec2<f32>;
var pl: vec4<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var gm: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var hit: array<i32, 5>;
var a_3: vec2<f32>;
var param_159: i32;
var a_4: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var a_5: vec2<f32>;
var h_1: vec2<f32>;
var param_173: i32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: i32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: i32;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var phi_6796_: f32;
var phi_6802_: i32;
var phi_6798_: i32;
var phi_4148_: bool;
var phi_6826_: i32;
var phi_6805_: vec3<f32>;
var phi_6799_: i32;
var local_31: i32;
var phi_6803_: f32;
var phi_6815_: vec3<f32>;
var local_32: i32;
var phi_6814_: vec3<f32>;
var phi_6816_: vec3<f32>;
var phi_6811_: i32;
var phi_6818_: f32;
var phi_6813_: vec3<f32>;
var phi_4702_: bool;
var phi_6817_: vec3<f32>;
var local_33: i32;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
let _e615 = scHz;
let _e617 = (*p_6)[1u];
let _e619 = scE;
let _e621 = max(((_e615 - _e617) / _e619), 0.004f);
let _e622 = scPx;
let _e625 = scE;
let _e627 = ((1.1f * _e622) / ((_e621 * _e621) * _e625));
let _e628 = scPx;
let _e629 = (_e628 / _e621);
let _e632 = given.uOwn[1i];
let _e633 = max(_e632, 0f);
let _e635 = max(-(_e632), 0f);
let _e637 = (*p_6)[0u];
let _e640 = vec2<f32>((_e637 / _e621), (1.1f / _e621));
g_1 = _e640;
let _e641 = scB;
let _e643 = vec2<f32>(1f, select(-0.25f, -0.5f, _e641));
dir = _e643;
let _e646 = exp((_e621 * -7f));
let _e647 = scB;
let _e648 = select(2.7f, 0.42f, _e647);
let _e650 = given.uTravel;
let _e651 = scB;
let _e653 = (_e650 * select(0.12f, 0.2f, _e651));
let _e654 = (*p_6)[0u];
let _e656 = scSun[0u];
let _e658 = scB;
if _e658 {
phi_6796_ = (0.02f + (0.1f * _e621));
} else {
phi_6796_ = (0.13f + (0.35f * _e621));
}
let _e664 = phi_6796_;
let _e665 = ((_e654 - _e656) / _e664);
let _e668 = exp((-(_e665) * _e665));
let _e670 = vec2<f32>(_e629, _e627);
let _e673 = dir[0u];
let _e675 = dir[1u];
let _e678 = dir[1u];
let _e684 = scSun[0u];
param_150 = (_e640 * _e648);
param_151 = (_e670 * _e648);
param_152 = ((-(vec2<f32>((_e673 - (_e675 * 0.57735f)), (_e678 * 1.1547f))) * _e648) * _e653);
param_153 = normalize(vec2<f32>((_e684 * 0.9090909f), 1f));
let _e688 = scPlates_f((&param_150), (&param_151), (&param_152), (&param_153));
pl = _e688;
let _e692 = (_e653 - (floor((_e653 / 512f)) * 512f));
let _e696 = min((min(_e692, (512f - _e692)) * 0.3f), 1f);
let _e698 = (_e640 - (_e643 * _e692));
gm = _e698;
let _e699 = scB;
phi_6814_ = vec3<f32>(0f, 0f, 0f);
if !(_e699) {
let _e702 = pl[1u];
param_154 = (0.055f + _e702);
let _e705 = pl[0u];
param_155 = _e705;
let _e706 = scNr_f((&param_154), (&param_155));
let _e707 = pl[1u];
let _e711 = (_e706 * min(1f, (0.088f / (_e707 + 0.0001f))));
let _e712 = scLit;
let _e713 = scSh;
let _e715 = pl[2u];
let _e719 = pl[0u];
let _e727 = scLit;
let _e728 = scGl;
let _e732 = pl[3u];
let _e740 = scSh;
let _e742 = pl[3u];
let _e750 = scLit;
let _e752 = pl[0u];
param_156 = _e752;
param_157 = 0.009f;
let _e753 = pl[1u];
param_158 = _e753;
let _e754 = scTh_f((&param_156), (&param_157), (&param_158));
let _e758 = scGl;
let _e761 = given.uLevel;
let _e765 = pl[2u];
let _e771 = given.uDrone;
let _e776 = given.uOwn[0i];
let _e781 = ((1.35f + (1.1f * _e771)) * (1f + (_e776 * select(0.6f, 0.55f, (_e776 < 0f)))));
hit = array<i32, 5>(0i, 0i, 0i, 0i, 0i);
phi_6802_ = 0i;
phi_6798_ = 4i;
loop {
let _e783 = phi_6802_;
let _e785 = phi_6798_;
local_31 = _e783;
local_32 = _e783;
if (_e785 >= 0i) {
let _e788 = scAt[_e785];
a_3 = _e788;
let _e790 = a_3[1u];
let _e793 = g_1[1u];
let _e795 = (((1.1f / _e790) - _e793) / _e781);
let _e798 = ((_e795 > -0.02f) && (_e795 < 1.25f));
phi_4148_ = _e798;
if _e798 {
let _e800 = g_1[0u];
let _e802 = a_3[0u];
let _e803 = a_3[1u];
let _e806 = scSun[0u];
phi_4148_ = (abs(((_e800 - (_e802 / _e803)) + (((_e806 * 0.9090909f) * _e795) * _e781))) < 0.6f);
}
let _e814 = phi_4148_;
phi_6826_ = _e783;
if _e814 {
hit[_e783] = _e785;
phi_6826_ = (_e783 + 1i);
}
let _e818 = phi_6826_;
local_33 = _e818;
continue;
} else {
break;
}
continuing {
let _e1284 = local_33;
phi_6802_ = _e1284;
phi_6798_ = (_e785 - 1i);
}
}
phi_6805_ = (mix(mix(mix(mix(_e712, _e713, vec3(((0.24f + (0.2f * (_e715 - 0.5f))) + ((0.12f * smoothstep(0f, 0.5f, _e719)) * (1f - _e646))))), (mix(_e727, _e728, vec3<f32>(0.25f, 0.25f, 0.25f)) * 1.04f), vec3(((_e711 * clamp((0.25f - (_e732 * 0.9f)), 0f, 1f)) * 0.8f))), (_e740 * 0.86f), vec3(((_e711 * clamp(((_e742 * 0.9f) + 0.1f), 0f, 1f)) * 0.75f))), (_e750 * 1.06f), vec3((_e754 * 0.7f))) + (((_e758 * _e668) * (0.1f + (0.12f * _e761))) * (0.6f + (0.5f * _e765))));
phi_6799_ = 0i;
loop {
let _e821 = phi_6805_;
let _e823 = phi_6799_;
let _e825 = local_31;
phi_6815_ = _e821;
if (_e823 < _e825) {
let _e828 = hit[_e823];
param_159 = _e828;
scTake_f((&param_159));
let _e829 = scK;
let _e831 = scAt[_e829];
a_4 = _e831;
let _e833 = a_4[1u];
let _e836 = g_1[1u];
let _e838 = (((1.1f / _e833) - _e836) / _e781);
let _e840 = g_1[0u];
let _e842 = a_4[0u];
let _e843 = a_4[1u];
let _e846 = scSun[0u];
let _e850 = ((_e840 - (_e842 / _e843)) + (((_e846 * 0.9090909f) * _e838) * _e781));
let _e856 = (((_e629 + ((_e627 / _e781) * 0.5f)) + 0.012f) + (0.03f * _e838));
let _e857 = vec2<f32>(_e850, _e838);
if (_e850 < 0f) {
phi_6803_ = (length((_e857 - vec2<f32>(-0.27f, 0.1f))) - 0.1f);
} else {
phi_6803_ = (length((_e857 - vec2<f32>(0.27f, 0.125f))) - 0.12f);
}
let _e878 = phi_6803_;
param_160 = _e857;
let _e882 = scCloth_f((&param_160));
let _e885 = clamp((0.5f - (_e882 / _e856)), 0f, 1f);
let _e886 = scDyA;
let _e887 = scDyB;
let _e889 = scUv[1u];
let _e892 = scUv[0u];
let _e895 = scSd;
let _e902 = scKc;
let _e904 = scLv;
let _e907 = mix(mix(_e886, _e887, vec3((0.5f + (0.5f * sin((((_e889 * 16f) + (_e892 * 5f)) + _e895)))))), (_e902 * 0.8f), vec3((0.4f * _e904)));
let _e911 = scGl;
let _e913 = scLv;
let _e919 = scAl;
let _e925 = mix(_e821, (((_e821 * mix(vec3<f32>(1f, 1f, 1f), _e907, vec3<f32>(0.85f, 0.85f, 0.85f))) * 0.9f) + ((_e911 * _e907) * (0.17f + (0.2f * _e913)))), vec3((((_e885 * 0.85f) * _e919) * (1f - (0.3f * _e838)))));
let _e926 = scSh;
param_161 = abs((_e850 + 0.045f));
param_162 = 0.012f;
param_163 = _e856;
let _e934 = scTh_f((&param_161), (&param_162), (&param_163));
let _e940 = scAl;
phi_6815_ = mix(_e925, ((_e925 * _e926) * 0.74f), vec3((((max(clamp((0.5f - (min(max(max((abs((_e850 - 0.02f)) - 0.46f), (abs(((_e838 - 0.12f) - ((0.3f * _e850) * _e850))) - 0.045f)), -(_e838)), (abs(_e878) - 0.01f)) / _e856)), 0f, 1f), _e934) * (1f - (0.7f * _e885))) * 0.8f) * _e940)));
}
let _e945 = phi_6815_;
let _e946 = (_e823 + 1i);
local_34 = _e945;
continue;
continuing {
let _e948 = local_32;
phi_6805_ = _e945;
phi_6799_ = _e946;
break if !((_e946 < _e948));
}
}
let _e1296 = local_34;
phi_6814_ = _e1296;
}
let _e952 = phi_6814_;
let _e953 = scB;
phi_6813_ = _e952;
if _e953 {
let _e954 = smoothstep(0.1f, 1.3f, _e621);
param_164 = (_e698 * vec2<f32>(5f, 3f));
let _e956 = noise_f((&param_164));
let _e957 = mix(0.5f, _e956, _e696);
param_165 = (_e698 * vec2<f32>(14f, 9f));
let _e959 = noise_f((&param_165));
param_166 = (_e698 * vec2<f32>(41f, 21f));
let _e962 = noise_f((&param_166));
let _e966 = (*sky);
let _e969 = scSh;
let _e974 = scSh;
let _e975 = scLit;
let _e988 = pl[0u];
let _e992 = abs((_e988 + (0.03f * (_e957 - 0.5f))));
let _e993 = scLit;
let _e998 = pl[2u];
let _e1000 = pl[2u];
param_167 = _e992;
param_168 = (0.0015f + ((0.005f * _e998) * _e1000));
let _e1004 = pl[1u];
param_169 = _e1004;
let _e1005 = scTh_f((&param_167), (&param_168), (&param_169));
let _e1007 = pl[2u];
let _e1012 = scLit;
param_170 = 0.16f;
param_171 = _e992;
let _e1016 = scNr_f((&param_170), (&param_171));
let _e1018 = pl[2u];
let _e1021 = (0.75f * _e635);
param_172 = ((_e698 * vec2<f32>(0.9f, 1.7f)) + vec2<f32>(3f, 3f));
let _e1026 = noise_f((&param_172));
let _e1031 = smoothstep((0.62f - _e1021), (0.95f - _e1021), ((mix(0.5f, _e1026, _e696) * 0.7f) + (_e957 * 0.3f)));
let _e1032 = scSh;
let _e1033 = scLit;
let _e1038 = scNt;
let _e1042 = scGl;
let _e1051 = scGl;
let _e1058 = given.uPad;
let _e1062 = given.uCue;
phi_6816_ = (mix(((mix(mix((_e966 * mix(0.8f, 0.32f, _e954)), _e969, vec3((0.25f + (0.4f * _e954)))), mix(_e974, (vec3<f32>(0.02f, 0.3f, 0.32f) * (0.25f + (0.75f * dot(_e975, vec3<f32>(0.33f, 0.33f, 0.33f))))), vec3<f32>(0.8f, 0.8f, 0.8f)), vec3(((0.75f * _e633) * (0.4f + (0.6f * _e954))))) + (((_e993 * (0.14f + (0.4f * _e633))) * _e1005) * smoothstep(0.3f, 0.6f, (_e1007 + _e633)))) + (((_e1012 * (0.035f + (0.1f * _e633))) * _e1016) * _e1018)), ((mix(_e1032, _e1033, vec3((0.45f + (0.2f * _e957)))) * (1f - (0.28f * _e1038))) + ((_e1042 * _e668) * 0.25f)), vec3((_e1031 * (0.35f + (0.5f * _e635))))) + ((((_e1051 * _e668) * (0.16f + (0.6f * smoothstep(0.35f, 0.75f, mix(0.5f, ((_e959 * 0.6f) + (_e962 * 0.4f)), _e696))))) * ((0.5f + (0.4f * _e1058)) + (0.5f * _e1062))) * (1f - (0.6f * _e1031))));
phi_6811_ = 4i;
loop {
let _e1071 = phi_6816_;
let _e1073 = phi_6811_;
local_36 = _e1071;
if (_e1073 >= 0i) {
let _e1076 = scAt[_e1073];
a_5 = _e1076;
let _e1077 = f32(_e1073);
let _e1081 = normalize(vec2<f32>(1f, (0.5f + (0.12f * _e1077))));
h_1 = _e1081;
let _e1083 = a_5[0u];
let _e1086 = a_5[1u];
let _e1089 = (_e640 - (vec2<f32>(_e1083, 1.1f) / vec2(_e1086)));
let _e1091 = (4.6f + (1.5f * _e1077));
param_173 = _e1073;
let _e1092 = scLe_f((&param_173));
let _e1094 = -(dot(_e1089, _e1081));
let _e1096 = h_1[1u];
let _e1098 = h_1[0u];
let _e1102 = (_e1089 - (vec2<f32>(_e1096, -(_e1098)) * _e1091));
let _e1103 = length(_e1102);
let _e1105 = abs((_e1103 - _e1091));
param_174 = min(_e1105, abs((_e1105 - 0.15f)));
param_175 = 0.0075f;
param_176 = (dot(abs(_e1102), _e670) / max(_e1103, 0.01f));
let _e1113 = scTh_f((&param_174), (&param_175), (&param_176));
param_177 = _e1073;
let _e1120 = scOn_f((&param_177));
param_178 = 0.6f;
param_179 = abs((_e1094 - (5f * (1f - _e1062))));
let _e1126 = scNr_f((&param_178), (&param_179));
if (_e1073 == 1i) {
let _e1130 = given.uHits;
param_180 = 0.5f;
param_181 = abs((_e1094 - (3f * (1f - _e1130))));
let _e1135 = scNr_f((&param_180), (&param_181));
phi_6818_ = (_e1130 * _e1135);
} else {
phi_6818_ = 0f;
}
let _e1138 = phi_6818_;
let _e1140 = scLit;
let _e1141 = scLit;
param_182 = _e1073;
let _e1142 = scHue_f((&param_182));
let _e1151 = given.uEnergy;
local_35 = (_e1071 + ((((mix(_e1140, (_e1141 * _e1142), vec3((0.5f * clamp(_e1092, 0f, 1f)))) * (((_e1113 * smoothstep(-0.05f, 0.1f, _e1094)) / (1f + (0.13f * max(_e1094, 0f)))) * _e1120)) * ((0.36f + ((0.45f * _e1092) * (0.5f + _e1151))) + (0.9f * ((_e1062 * _e1126) + _e1138)))) * (1f + (1.5f * _e668))) * (0.55f + (0.75f * _e957))));
continue;
} else {
break;
}
continuing {
let _e1299 = local_35;
phi_6816_ = _e1299;
phi_6811_ = (_e1073 - 1i);
}
}
let _e1304 = local_36;
phi_6813_ = _e1304;
}
let _e1167 = phi_6813_;
let _e1168 = scB;
let _e1169 = !(_e1168);
phi_4702_ = _e1169;
if _e1169 {
let _e1172 = given.uOwn[6i];
phi_4702_ = (_e1172 > 0f);
}
let _e1175 = phi_4702_;
phi_6817_ = _e1167;
if _e1175 {
let _e1177 = gm[0u];
let _e1180 = gm[1u];
param_183 = vec2<f32>((_e1177 * 1.7f), (_e1180 * 3.1f));
let _e1183 = noise_f((&param_183));
let _e1184 = gm[0u];
let _e1187 = given.uTime;
let _e1190 = gm[1u];
param_184 = vec2<f32>(((_e1184 * 6f) + (_e1187 * 0.2f)), (_e1190 * 9f));
let _e1193 = noise_f((&param_184));
let _e1196 = (*sky);
let _e1202 = scGl;
let _e1208 = given.uOwn[6i];
phi_6817_ = mix(_e1167, ((_e1196 * (0.9f + ((0.06f * ((_e1183 + _e1193) - 1f)) * (1f - _e646)))) + ((_e1202 * _e668) * 0.14f)), vec3(((_e1208 * (0.6f + (0.36f * _e646))) * smoothstep(0.02f, 0.2f, _e1208))));
}
let _e1217 = phi_6817_;
let _e1218 = (_e698 * vec2<f32>(13f, 8f));
let _e1219 = floor(_e1218);
param_185 = ((_e1219 - (floor((_e1219 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f))) + vec2<f32>(0.7f, 0.7f));
let _e1225 = hash21_f((&param_185));
let _e1226 = scGl;
param_186 = 0.3f;
param_187 = length(((fract(_e1218) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1f, 0.8f)));
let _e1233 = scNr_f((&param_186), (&param_187));
let _e1236 = given.uKeys;
let _e1243 = given.uTime;
let _e1253 = scLow;
let _e1254 = scTop;
let _e1256 = scMs;
let _e1257 = scNt;
let _e1260 = (*p_6)[1u];
let _e1261 = scHz;
let _e1264 = given.uDrone;
let _e1268 = scNt;
let _e1274 = scMs;
let _e1275 = scHa;
return mix(mix((_e1217 + (((((_e1226 * step(0.86f, _e1225)) * _e1233) * (0.1f + (1.8f * _e1236))) * smoothstep(0.25f, 0.8f, _e621)) * (0.5f + (0.5f * sin(((_e1243 * (0.5f + _e1225)) + (_e1225 * 90f))))))), mix(mix(_e1253, _e1254, vec3<f32>(0.62f, 0.62f, 0.62f)), _e1256, vec3(_e1257)), vec3((exp(((_e1260 - _e1261) * mix(38f, 18f, _e1264))) * (0.85f - (0.5f * _e1268))))), _e1274, vec3(clamp(((_e1275 * _e646) * 0.55f), 0f, 1f)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e567 = (*n);
return fract((sin((_e567 * 127.1f)) * 43758.547f));
}
fn scLand_f(col_5: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) {
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var phi_6786_: i32;
var phi_6787_: i32;
var phi_6794_: f32;
var phi_6793_: i32;
var local_37: f32;
var phi_6792_: f32;
var phi_6791_: f32;
var phi_6790_: f32;
var phi_6789_: f32;
var phi_6788_: i32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
let _e586 = given.uOwn[6i];
let _e588 = (*p_7)[0u];
let _e590 = (*p_7)[1u];
let _e591 = scHz;
let _e592 = (_e590 - _e591);
let _e593 = scB;
let _e595 = (_e586 < 0f);
if (!(_e593) && _e595) {
phi_6786_ = 0i;
loop {
let _e598 = phi_6786_;
if (_e598 < 2i) {
let _e600 = f32(_e598);
param_188 = vec2<f32>((((_e588 * (3.4f - (1.3f * _e600))) + 23f) + (5f * _e600)), 1f);
let _e608 = noise_f((&param_188));
param_189 = vec2<f32>((_e588 * (19f - (8f * _e600))), (4f + _e600));
let _e614 = noise_f((&param_189));
let _e615 = (0.02f * _e600);
param_190 = vec2<f32>((floor((((_e588 * (1.7f - (0.6f * _e600))) + 0.3f) + _e600)) * 3.1f), 2f);
let _e631 = noise_f((&param_190));
param_191 = vec2<f32>((_e588 * (60f - (20f * _e600))), ((_e592 * 4f) + _e600));
let _e651 = noise_f((&param_191));
let _e659 = scSh;
let _e661 = scLit;
let _e664 = given.uOwn[1i];
let _e675 = scMs;
param_192 = 0.1f;
param_193 = _e592;
let _e678 = scNr_f((&param_192), (&param_193));
let _e683 = (*col_5);
let _e685 = (*px_1);
let _e689 = (*px_1);
(*col_5) = mix(_e683, mix(mix((_e659 * 0.8f), (_e661 * mix(vec3<f32>(1f, 0.72f, 0.55f), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(max(_e664, 0f)))), vec3(((0.2f + (0.45f * _e651)) + (0.12f * (0.5f + (0.5f * sin((((_e592 * 190f) + (6f * _e614)) + _e600)))))))), _e675, vec3((select(0.22f, 0.62f, (_e598 == 0i)) + (0.35f * _e678)))), vec3(((clamp((0.5f - ((_e592 - (((((smoothstep(0.5f, (0.56f - _e615), (_e608 + (0.06f * _e614))) * (0.13f + (0.13f * _e600))) * (0.75f + (0.4f * _e631))) + ((smoothstep(0.3f, 0.62f, _e608) * (0.05f + _e615)) * (0.6f + (0.4f * _e614)))) * -(_e586)) + 0.006f)) / _e685)), 0f, 1f) * step(0f, (_e592 + _e689))) * clamp((_e586 * -4f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6786_ = (_e598 + 1i);
}
}
}
let _e699 = scB;
if (_e699 && _e595) {
phi_6787_ = 0i;
loop {
let _e702 = phi_6787_;
if (_e702 < 3i) {
let _e704 = f32(_e702);
let _e706 = (0.034f + (0.016f * _e704));
let _e709 = ((_e588 / _e706) + (_e704 * 7.3f));
let _e710 = floor(_e709);
phi_6794_ = 1f;
phi_6793_ = -1i;
loop {
let _e712 = phi_6794_;
let _e714 = phi_6793_;
local_37 = _e712;
if (_e714 <= 1i) {
let _e716 = f32(_e714);
param_194 = ((_e710 + _e716) + (_e704 * 31f));
let _e720 = hash11_f((&param_194));
param_195 = vec2<f32>(((_e588 * 1.4f) + (_e704 * 3f)), _e704);
let _e738 = noise_f((&param_195));
let _e741 = ((((0.045f + ((0.1f * _e720) * _e720)) + (0.035f * _e704)) * -(_e586)) * (0.35f + (0.9f * _e738)));
let _e742 = (_e592 / _e741);
local_42 = min(_e712, max((abs((((((_e709 - _e710) - _e716) - 0.3f) - (0.4f * _e720)) * _e706)) - (((1f - _e742) * (0.011f + (0.007f * _e704))) * (0.55f + (0.6f * (1f - fract(((_e742 * (5f + (2f * _e704))) + _e720))))))), (_e592 - _e741)));
continue;
} else {
break;
}
continuing {
let _e911 = local_42;
phi_6794_ = _e911;
phi_6793_ = (_e714 + 1i);
}
}
param_196 = vec2<f32>((_e588 * 5f), _e704);
let _e765 = noise_f((&param_196));
let _e769 = local_37;
let _e771 = (*col_5);
let _e772 = scDk;
let _e774 = scMs;
let _e777 = scHa;
let _e783 = (*px_1);
let _e787 = (*px_1);
(*col_5) = mix(_e771, mix((_e772 * 1.3f), _e774, vec3(((0.62f - (0.28f * _e704)) * (0.5f + (0.5f * _e777))))), vec3(((clamp((0.5f - (min(_e769, ((_e592 - 0.012f) - (0.02f * _e765))) / _e783)), 0f, 1f) * step(0f, (_e592 + _e787))) * clamp((_e586 * -4f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6787_ = (_e702 + 1i);
}
}
}
let _e798 = scB;
if (_e798 && (_e586 > 0f)) {
phi_6792_ = 1f;
phi_6791_ = ((_e588 * 1.7f) + 4.3f);
phi_6790_ = 0f;
phi_6789_ = 0f;
phi_6788_ = 0i;
loop {
let _e804 = phi_6792_;
let _e806 = phi_6791_;
let _e808 = phi_6790_;
let _e810 = phi_6789_;
let _e812 = phi_6788_;
local_38 = _e810;
local_39 = _e810;
local_40 = _e808;
local_41 = _e808;
if (_e812 < 5i) {
param_197 = vec2<f32>(_e806, (3f + f32(_e812)));
let _e817 = noise_f((&param_197));
local_43 = (_e804 * 0.42f);
local_44 = ((_e806 * 2.1f) + 1.7f);
local_45 = (_e808 + _e804);
local_46 = (_e810 + (_e804 * (1f - abs(((2f * _e817) - 1f)))));
continue;
} else {
break;
}
continuing {
let _e916 = local_43;
phi_6792_ = _e916;
let _e919 = local_44;
phi_6791_ = _e919;
let _e922 = local_45;
phi_6790_ = _e922;
let _e925 = local_46;
phi_6789_ = _e925;
phi_6788_ = (_e812 + 1i);
}
}
let _e830 = local_38;
let _e833 = local_39;
let _e836 = local_40;
let _e838 = local_41;
let _e842 = (_e586 * (0.05f + (((0.36f * _e830) * _e833) / (_e836 * _e838))));
let _e845 = ((_e588 * 9f) + (_e592 * 14f));
let _e846 = (_e592 * 7f);
param_198 = vec2<f32>(_e845, _e846);
let _e848 = noise_f((&param_198));
param_199 = vec2<f32>((_e845 + 0.5f), _e846);
let _e851 = noise_f((&param_199));
param_200 = vec2<f32>(((_e588 * 31f) - (_e592 * 40f)), (_e592 * 24f));
let _e858 = noise_f((&param_200));
let _e860 = scSh;
let _e862 = scTop;
let _e864 = scLit;
let _e867 = scLit;
let _e868 = scGl;
let _e872 = scNt;
let _e889 = scMs;
param_201 = 0.16f;
param_202 = _e592;
let _e890 = scNr_f((&param_201), (&param_202));
let _e895 = (*col_5);
let _e897 = (*px_1);
let _e901 = (*px_1);
(*col_5) = mix(_e895, mix(mix((mix((_e860 * 0.9f), _e862, vec3<f32>(0.4f, 0.4f, 0.4f)) + (_e864 * 0.06f)), ((_e867 * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e868 * 0.25f))) * (1f - (0.4f * _e872))), vec3((clamp(((0.42f + (1.5f * (_e848 - _e851))) + (0.5f * (_e858 - 0.5f))), 0f, 1f) * smoothstep(-0.05f, 0.09f, (_e592 - ((0.3f * _e842) * (_e858 + 0.5f))))))), _e889, vec3((0.25f + (0.6f * _e890)))), vec3((clamp((0.5f - ((_e592 - _e842) / _e897)), 0f, 1f) * step(0f, (_e592 + _e901)))));
}
return;
}
fn scSky_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var h_2: vec2<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var phi_6762_: f32;
var phi_6764_: vec3<f32>;
let _e574 = (*p_8)[1u];
let _e575 = scHz;
let _e576 = (_e574 - _e575);
let _e577 = (*p_8);
let _e578 = scSun;
let _e581 = length(((_e577 - _e578) * vec2<f32>(0.8f, 1f)));
let _e584 = given.uOwn[5i];
let _e586 = max(-(_e584), 0f);
let _e587 = scLow;
let _e588 = scTop;
let _e596 = (*p_8)[0u];
let _e598 = (*p_8)[1u];
let _e601 = (*p_8)[1u];
let _e603 = (*p_8)[0u];
let _e608 = given.uTime;
let _e609 = (_e608 * 0.004f);
let _e615 = (vec2<f32>(((_e596 * 0.9f) - (_e598 * 1.6f)), ((_e601 * 7f) + (_e603 * 1.2f))) + vec2<f32>((_e609 - (floor((_e609 / 64f)) * 64f)), 4f));
param_203 = _e615;
let _e616 = scDrift_f((&param_203));
param_204 = ((_e615 * vec2<f32>(3f, 3.4f)) + vec2<f32>(9f, 9f));
let _e620 = scDrift_f((&param_204));
let _e629 = (smoothstep((0.48f - (0.25f * _e586)), (0.85f - (0.2f * _e586)), ((_e616 * 0.62f) + (_e620 * 0.38f))) * smoothstep(0.02f, 0.2f, _e576));
let _e630 = scLow;
let _e631 = scGl;
let _e633 = scNt;
let _e637 = given.uHigh;
let _e648 = scGl;
let _e650 = given.uPad;
let _e653 = given.uEnergy;
let _e658 = given.uCue;
let _e662 = given.uMic;
let _e675 = scNt;
let _e683 = scB;
if _e683 {
let _e686 = given.uOwn[0i];
phi_6762_ = (1f - (0.55f * max(-(_e686), 0f)));
} else {
let _e693 = given.uOwn[0i];
phi_6762_ = (1f - (0.45f * max(_e693, 0f)));
}
let _e698 = phi_6762_;
let _e700 = (mix(mix(_e587, _e588, vec3(clamp((_e576 * (2.1f - (1.15f * _e576))), 0f, 1f))), mix(_e630, _e631, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e629 * min((((0.55f - (0.35f * _e633)) * (0.7f + (0.3f * _e637))) * (1f + (0.9f * _e586))), 0.95f)))) + ((((_e648 * (((((0.2f + ((0.18f * _e650) * (0.4f + _e653))) + (0.3f * _e658)) + (0.2f * _e662)) * exp((_e581 * -3.2f))) + (0.16f * exp(((-(_e581) * _e581) * 60f))))) * (1f - (0.55f * _e675))) * (1f - (0.4f * max(_e584, 0f)))) * _e698));
let _e701 = scB;
phi_6764_ = _e700;
if _e701 {
let _e702 = (*p_8);
let _e703 = (_e702 * 31f);
param_205 = (floor(_e703) + vec2<f32>(3f, 3f));
let _e708 = hash22_f((&param_205));
h_2 = _e708;
let _e710 = h_2[0u];
let _e713 = h_2[1u];
let _e716 = fract(((_e710 * 91.7f) + (_e713 * 37f)));
let _e720 = scPx;
param_206 = ((0.02f + ((0.07f * _e716) * _e716)) + (_e720 * 27f));
param_207 = length(((fract(_e703) - vec2<f32>(0.5f, 0.5f)) - ((_e708.yx - vec2<f32>(0.5f, 0.5f)) * 0.8f)));
let _e728 = scNr_f((&param_206), (&param_207));
let _e729 = h_2[0u];
let _e737 = scNt;
let _e739 = scNt;
let _e741 = scNt;
let _e748 = h_2[0u];
let _e751 = h_2[1u];
phi_6764_ = (_e700 + ((((((((vec3<f32>(0.8f, 0.88f, 1f) * ((_e728 * step(0.72f, _e729)) * (0.15f + ((_e716 * _e716) * _e716)))) * _e737) * _e739) * _e741) * smoothstep(0f, 0.16f, _e576)) * (1f - (_e586 * _e629))) * (0.75f + (0.25f * sin(((_e608 * (0.4f + _e748)) + (_e751 * 40f)))))) * clamp((1f - _e584), 0f, 1f)));
}
let _e763 = phi_6764_;
return _e763;
}
fn scForm_f() {
var phi_6775_: vec2<f32>;
var phi_6776_: vec2<f32>;
var phi_6777_: vec2<f32>;
var phi_6778_: vec2<f32>;
var phi_6779_: f32;
let _e568 = given.uOwn[2i];
let _e570 = max(-(_e568), 0f);
let _e571 = max(_e568, 0f);
let _e572 = scB;
if _e572 {
phi_6775_ = vec2<f32>(-0.03f, 0.22f);
} else {
phi_6775_ = vec2<f32>((-0.25f - (0.11f * _e571)), 0.29f);
}
let _e577 = phi_6775_;
scT = _e577;
let _e578 = scB;
if _e578 {
phi_6776_ = vec2<f32>(((0.5f + (0.1f * _e570)) - (0.08f * _e571)), 0.2f);
} else {
phi_6776_ = vec2<f32>((0.41f + (0.05f * _e570)), 0.26f);
}
let _e588 = phi_6776_;
scC = _e588;
let _e589 = scB;
if _e589 {
phi_6777_ = mix(mix(vec2<f32>(-0.01f, 1.5f), vec2<f32>(0f, 0.9f), vec2(_e570)), vec2<f32>(-0.04f, 1.4f), vec2(_e571));
} else {
phi_6777_ = mix(mix(vec2<f32>(-0.2f, 0.88f), vec2<f32>(-0.04f, 1.12f), vec2(_e570)), vec2<f32>(-0.34f, 1.06f), vec2(_e571));
}
let _e599 = phi_6777_;
scH = _e599;
let _e600 = scB;
if _e600 {
phi_6778_ = mix(mix(vec2<f32>(0.03f, 1.56f), vec2<f32>(0.36f, 1.25f), vec2(_e570)), vec2<f32>(0.3f, 1.4f), vec2(_e571));
} else {
phi_6778_ = mix(mix(vec2<f32>(0.21f, 1.14f), vec2<f32>(0f, 1.2f), vec2(_e570)), vec2<f32>(0.36f, 1.08f), vec2(_e571));
}
let _e610 = phi_6778_;
scP = _e610;
let _e611 = scB;
scPan = select(7f, 9f, _e611);
let _e613 = scB;
if _e613 {
phi_6779_ = 0.05f;
} else {
phi_6779_ = (0.065f - (0.045f * _e571));
}
let _e617 = phi_6779_;
scRo = _e617;
return;
}
fn scPk_f(m_1: ptr<function, vec3<f32>>, a_6: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e569 = (*m_1);
let _e572 = given.uOwn[0i];
let _e574 = (*a_6);
let _e575 = (*b_1);
return mix(_e569, select(_e575, _e574, vec3((_e572 < 0f))), vec3(abs(_e572)));
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_208: vec3<f32>;
var param_209: vec3<f32>;
var param_210: vec3<f32>;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec3<f32>;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec3<f32>;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var param_233: vec3<f32>;
var param_234: vec3<f32>;
var param_235: vec3<f32>;
var param_236: vec3<f32>;
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var far: array<vec2<f32>, 6>;
var near: array<vec2<f32>, 6>;
var param_244: vec2<f32>;
var param_245: vec3<f32>;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: vec2<f32>;
var pm: vec4<f32>;
var param_252: vec2<f32>;
var param_253: vec3<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: vec2<f32>;
var param_257: vec3<f32>;
var luff: vec2<f32>;
var leech: vec2<f32>;
var param_258: f32;
var at: array<i32, 6>;
var q_7: vec2<f32>;
var t_1: vec2<f32>;
var param_259: i32;
var q_8: vec2<f32>;
var param_260: vec3<f32>;
var param_261: vec2<f32>;
var param_262: vec3<f32>;
var param_263: vec2<f32>;
var param_264: vec3<f32>;
var param_265: vec2<f32>;
var param_266: vec3<f32>;
var param_267: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: i32;
var phi_6829_: i32;
var phi_6830_: i32;
var phi_6917_: vec2<f32>;
var phi_5232_: bool;
var phi_6831_: vec2<f32>;
var phi_5260_: bool;
var phi_6835_: vec3<f32>;
var phi_6833_: vec3<f32>;
var phi_6836_: f32;
var phi_6838_: vec3<f32>;
var phi_6846_: vec3<f32>;
var phi_6840_: vec3<f32>;
var phi_5492_: bool;
var phi_6867_: vec3<f32>;
var phi_6866_: vec3<f32>;
var phi_6853_: f32;
var phi_6858_: i32;
var phi_6854_: i32;
var phi_6894_: f32;
var phi_5625_: bool;
var phi_5656_: bool;
var phi_5662_: bool;
var phi_5675_: bool;
var phi_6895_: f32;
var phi_5702_: bool;
var phi_5724_: bool;
var phi_6930_: i32;
var phi_6863_: vec3<f32>;
var phi_6855_: i32;
var local_47: i32;
var phi_5780_: bool;
var phi_5786_: bool;
var phi_6872_: f32;
var phi_6875_: f32;
var phi_6871_: f32;
var phi_6869_: vec3<f32>;
var phi_6890_: vec3<f32>;
var local_48: i32;
var local_49: vec3<f32>;
var phi_6891_: vec3<f32>;
var phi_6892_: f32;
var phi_6893_: vec3<f32>;
var local_50: i32;
var local_51: vec3<f32>;
let _e641 = given.uVar;
scB = (_e641 > 0.5f);
let _e645 = given.uOwn[4i];
let _e648 = given.uOwn[5i];
let _e649 = scB;
let _e650 = select(-0.1f, 0f, _e649);
let _e653 = given.uRes[1u];
scPx = (1.15f / _e653);
let _e657 = given.uRes[0u];
scFx = clamp(((_e657 / _e653) * 0.5624297f), 0.5f, 1.2f);
scHz = (_e650 + (select(0.27f, 0.17f, (_e645 < 0f)) * _e645));
let _e665 = scHz;
let _e666 = scB;
let _e669 = scB;
scE = ((_e665 + select(0.37f, 0.31f, _e666)) / select(0.86f, 0.62f, _e669));
let _e672 = scB;
if !(_e672) {
param_208 = vec3<f32>(0.5f, 0.55f, 0.74f);
param_209 = vec3<f32>(0.3f, 0.55f, 0.8f);
param_210 = vec3<f32>(0.17f, 0.12f, 0.25f);
let _e674 = scPk_f((&param_208), (&param_209), (&param_210));
scTop = _e674;
param_211 = vec3<f32>(0.95f, 0.86f, 0.83f);
param_212 = vec3<f32>(0.86f, 0.92f, 0.95f);
param_213 = vec3<f32>(0.86f, 0.36f, 0.22f);
let _e675 = scPk_f((&param_211), (&param_212), (&param_213));
scLow = _e675;
param_214 = vec3<f32>(1f, 0.83f, 0.56f);
param_215 = vec3<f32>(1f, 0.96f, 0.86f);
param_216 = vec3<f32>(1f, 0.5f, 0.2f);
let _e676 = scPk_f((&param_214), (&param_215), (&param_216));
scGl = _e676;
let _e679 = given.uOwn[1i];
param_217 = vec3<f32>(0.95f, 0.92f, 0.92f);
param_218 = vec3<f32>(0.98f, 0.98f, 0.96f);
param_219 = vec3<f32>(0.66f, 0.42f, 0.42f);
let _e680 = scPk_f((&param_217), (&param_218), (&param_219));
let _e682 = vec3((_e679 < 0f));
let _e685 = vec3(abs(_e679));
scLit = (_e680 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.36f, 0.36f, 0.4f), vec3<f32>(0.86f, 0.56f, 0.42f), _e682), _e685));
param_220 = vec3<f32>(0.68f, 0.64f, 0.78f);
param_221 = vec3<f32>(0.64f, 0.72f, 0.82f);
param_222 = vec3<f32>(0.3f, 0.2f, 0.32f);
let _e688 = scPk_f((&param_220), (&param_221), (&param_222));
scSh = (_e688 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.32f, 0.33f, 0.4f), vec3<f32>(0.62f, 0.38f, 0.33f), _e682), _e685));
param_223 = vec3<f32>(0.16f, 0.115f, 0.14f);
param_224 = vec3<f32>(0.2f, 0.17f, 0.16f);
param_225 = vec3<f32>(0.06f, 0.035f, 0.06f);
let _e692 = scPk_f((&param_223), (&param_224), (&param_225));
scDk = _e692;
let _e693 = scFx;
let _e695 = scHz;
scSun = vec2<f32>((0.46f * _e693), (0.12f + ((_e695 - _e650) * 0.6f)));
scNt = 0f;
} else {
param_226 = vec3<f32>(0.014f, 0.024f, 0.06f);
param_227 = vec3<f32>(0.5f, 0.58f, 0.68f);
param_228 = vec3<f32>(0.17f, 0.15f, 0.33f);
let _e700 = scPk_f((&param_226), (&param_227), (&param_228));
scTop = _e700;
param_229 = vec3<f32>(0.09f, 0.15f, 0.25f);
param_230 = vec3<f32>(0.88f, 0.88f, 0.88f);
param_231 = vec3<f32>(0.86f, 0.46f, 0.42f);
let _e701 = scPk_f((&param_229), (&param_230), (&param_231));
scLow = _e701;
param_232 = vec3<f32>(0.82f, 0.88f, 1f);
param_233 = vec3<f32>(1f, 0.96f, 0.9f);
param_234 = vec3<f32>(1f, 0.74f, 0.6f);
let _e702 = scPk_f((&param_232), (&param_233), (&param_234));
scGl = _e702;
param_235 = vec3<f32>(0.72f, 0.8f, 0.92f);
param_236 = vec3<f32>(0.95f, 0.96f, 0.97f);
param_237 = vec3<f32>(0.95f, 0.78f, 0.78f);
let _e703 = scPk_f((&param_235), (&param_236), (&param_237));
scLit = _e703;
param_238 = vec3<f32>(0.012f, 0.03f, 0.05f);
param_239 = vec3<f32>(0.3f, 0.4f, 0.46f);
param_240 = vec3<f32>(0.12f, 0.09f, 0.18f);
let _e704 = scPk_f((&param_238), (&param_239), (&param_240));
scSh = _e704;
param_241 = vec3<f32>(0.012f, 0.016f, 0.03f);
param_242 = vec3<f32>(0.12f, 0.13f, 0.16f);
param_243 = vec3<f32>(0.05f, 0.035f, 0.06f);
let _e705 = scPk_f((&param_241), (&param_242), (&param_243));
scDk = _e705;
let _e706 = scFx;
let _e708 = scHz;
scSun = vec2<f32>((0.5f * _e706), (0.3f + ((_e708 - _e650) * 0.5f)));
let _e715 = given.uOwn[0i];
scNt = (1f - (abs(_e715) * select(0.6f, 1f, (_e715 < 0f))));
}
let _e721 = scLow;
let _e722 = scTop;
scMs = mix(_e721, _e722, vec3<f32>(0.33f, 0.33f, 0.33f));
let _e725 = given.uDrone;
let _e729 = given.uSpace;
let _e733 = max(_e648, 0f);
let _e734 = (0.8f * _e733);
let _e737 = given.uLow;
scHa = (((0.55f + (0.35f * _e725)) * (0.7f + (0.6f * _e729))) * ((1f + _e734) + (0.3f * _e737)));
let _e742 = given.uTone;
let _e746 = scGl;
scGl = (_e746 * (1f + (0.12f * (_e742 - 0.5f))));
let _e748 = scFx;
scAt = array<vec2<f32>, 6>(vec2<f32>((0.48f + (0.4f * max((0.9f - _e748), 0f))), 0.86f), vec2<f32>(-0.17f, 0.39f), vec2<f32>(-0.475f, 0.215f), vec2<f32>(-0.335f, 0.12f), vec2<f32>(-0.61f, 0.084f), vec2<f32>(-0.755f, 0.06f));
let _e755 = scB;
if _e755 {
scAt = array<vec2<f32>, 6>(vec2<f32>(-0.43f, 0.62f), vec2<f32>(0.1f, 0.31f), vec2<f32>(0.375f, 0.18f), vec2<f32>(0.66f, 0.12f), vec2<f32>(0.25f, 0.088f), vec2<f32>(0.77f, 0.055f));
}
phi_6829_ = 0i;
loop {
let _e757 = phi_6829_;
if (_e757 < 6i) {
let _e760 = scAt[_e757];
let _e761 = scB;
let _e763 = f32(_e757);
let _e772 = given.uOwn[3i];
let _e776 = scFx;
scAt[_e757] = (mix(_e760, vec2<f32>((select(1f, -1f, _e761) * (0.68f - (0.285f * _e763))), (0.32f - (0.02f * _e763))), vec2(max(_e772, 0f))) * vec2<f32>(_e776, 1f));
continue;
} else {
break;
}
continuing {
phi_6829_ = (_e757 + 1i);
}
}
let _e782 = given.uOwn[7i];
if (_e782 != 0f) {
far = array<vec2<f32>, 6>(vec2<f32>(0.52f, 0.27f), vec2<f32>(0.12f, 0.2f), vec2<f32>(-0.26f, 0.15f), vec2<f32>(-0.5f, 0.108f), vec2<f32>(-0.3f, 0.08f), vec2<f32>(-0.06f, 0.06f));
near = array<vec2<f32>, 6>(vec2<f32>(-0.3f, 1.75f), vec2<f32>(0.6f, 0.3f), vec2<f32>(0.34f, 0.2f), vec2<f32>(0.78f, 0.15f), vec2<f32>(0.5f, 0.1f), vec2<f32>(0.66f, 0.07f));
phi_6830_ = 0i;
loop {
let _e785 = phi_6830_;
if (_e785 < 6i) {
let _e788 = scAt[_e785];
if (_e782 < 0f) {
let _e791 = near[_e785];
let _e792 = scB;
phi_6917_ = (_e791 * vec2<f32>(select(1f, -1f, _e792), 1f));
} else {
let _e797 = far[_e785];
let _e798 = scB;
phi_6917_ = (_e797 * vec2<f32>(select(1f, -1f, _e798), 1f));
}
let _e803 = phi_6917_;
let _e804 = scFx;
scAt[_e785] = mix(_e788, (_e803 * vec2<f32>(_e804, 1f)), vec2(abs(_e782)));
continue;
} else {
break;
}
continuing {
phi_6830_ = (_e785 + 1i);
}
}
}
let _e812 = given.uLoop;
let _e818 = scAt[5i][0u];
scAt[5i][0u] = (_e818 + (0.025f * sin((6.2831855f * _e812))));
scForm_f();
let _e821 = (*p_9)[1u];
let _e822 = scHz;
let _e823 = (_e821 < _e822);
let _e824 = !(_e823);
let _e825 = scB;
let _e826 = (_e824 || _e825);
phi_5232_ = _e826;
if !(_e826) {
let _e830 = given.uOwn[6i];
phi_5232_ = (_e830 > 0f);
}
let _e833 = phi_5232_;
phi_6833_ = vec3<f32>(0f, 0f, 0f);
if _e833 {
if _e823 {
let _e835 = (*p_9)[0u];
let _e836 = scHz;
let _e838 = (*p_9)[1u];
phi_6831_ = vec2<f32>(_e835, ((2f * _e836) - _e838));
} else {
let _e841 = (*p_9);
phi_6831_ = _e841;
}
let _e843 = phi_6831_;
param_244 = _e843;
let _e844 = scSky_f((&param_244));
phi_5260_ = _e823;
if _e823 {
let _e847 = given.uOwn[6i];
phi_5260_ = (_e847 != 0f);
}
let _e850 = phi_5260_;
phi_6835_ = _e844;
if _e850 {
let _e851 = scPx;
param_245 = _e844;
param_246 = _e843;
param_247 = (_e851 * 3f);
scLand_f((&param_245), (&param_246), (&param_247));
let _e853 = param_245;
phi_6835_ = _e853;
}
let _e855 = phi_6835_;
phi_6833_ = _e855;
}
let _e857 = phi_6833_;
phi_6840_ = vec3<f32>(0f, 0f, 0f);
if _e824 {
let _e858 = (*p_9)[1u];
let _e859 = scHz;
let _e860 = (_e858 - _e859);
phi_6838_ = _e857;
if (_e860 < 0.09f) {
let _e863 = (*p_9)[0u];
param_248 = vec2<f32>(((_e863 * 3f) + 7f), 1f);
let _e867 = noise_f((&param_248));
let _e869 = (*p_9)[0u];
param_249 = vec2<f32>(((_e869 * 11f) + 3f), 5f);
let _e873 = noise_f((&param_249));
let _e875 = ((_e867 * 0.65f) + (_e873 * 0.35f));
let _e880 = ((0.055f * smoothstep(0.42f, 0.8f, _e875)) + ((0.02f * _e875) * _e875));
let _e881 = scB;
if _e881 {
phi_6836_ = 0f;
} else {
phi_6836_ = (0.005f + (0.004f * _e725));
}
let _e885 = phi_6836_;
let _e886 = scTop;
let _e887 = scSh;
let _e889 = scLow;
let _e890 = scB;
let _e900 = scPx;
phi_6838_ = mix(_e857, mix(mix(_e886, _e887, vec3<f32>(0.5f, 0.5f, 0.5f)), _e889, vec3(select(0.5f, 0.15f, _e890))), vec3((0.7f * clamp((0.5f - (max(((_e860 - _e885) - _e880), ((_e885 * smoothstep(0.002f, 0.02f, _e880)) - _e860)) / _e900)), 0f, 1f))));
}
let _e908 = phi_6838_;
let _e909 = scB;
phi_6846_ = _e908;
if _e909 {
let _e910 = (*p_9);
let _e911 = scSun;
let _e912 = (_e910 - _e911);
let _e913 = scGl;
let _e915 = dot(_e912, _e912);
let _e920 = scNt;
let _e923 = scGl;
let _e927 = scPx;
let _e931 = scNt;
let _e938 = (*p_9)[0u];
let _e939 = (_e938 * 34f);
param_250 = (floor(_e939) + 5f);
let _e942 = hash11_f((&param_250));
let _e943 = (*p_9)[0u];
param_251 = vec2<f32>(((_e943 * 2.6f) + 1.3f), 8f);
let _e947 = noise_f((&param_251));
let _e960 = vec2<f32>((((fract(_e939) - 0.5f) - ((_e942 - 0.5f) * 0.6f)) * 0.029411765f), ((_e860 - 0.005f) - (0.012f * fract((_e942 * 7f)))));
let _e961 = (*p_9)[0u];
param_252 = vec2<f32>(clamp((0.5f + (_e961 * 0.5f)), 0f, 1f), (0.2f + (0.6f * _e942)));
let _e968 = piece_f((&param_252));
pm = _e968;
let _e971 = pm[3u];
let _e975 = pm[3u];
let _e981 = pm[3u];
let _e994 = pm[3u];
let _e998 = scNt;
phi_6846_ = (mix((_e908 + (((_e913 * 0.2f) * exp((_e915 * -260f))) * _e920)), (_e923 * 1.02f), vec3((clamp((0.5f - ((length(_e912) - 0.027f) / _e927)), 0f, 1f) * (0.5f + (0.5f * _e931))))) + ((((mix(vec3<f32>(1f, 0.66f, 0.3f), (_e968.xyz / vec3(max(_e971, 0.1f))), vec3((_e975 * 0.6f))) * exp((-(dot(_e960, _e960)) * (90000f / (1f + (2f * _e981)))))) * clamp(((smoothstep(0.45f, 0.75f, _e947) + 0.25f) - fract((_e942 * 13f))), 0f, 1f)) * (0.7f + (1.5f * _e994))) * (0.3f + (0.7f * _e998))));
}
let _e1004 = phi_6846_;
phi_6840_ = _e1004;
}
let _e1006 = phi_6840_;
phi_5492_ = _e824;
if _e824 {
let _e1009 = given.uOwn[6i];
phi_5492_ = (_e1009 != 0f);
}
let _e1012 = phi_5492_;
phi_6867_ = _e1006;
if _e1012 {
param_253 = _e1006;
let _e1013 = (*p_9);
param_254 = _e1013;
let _e1014 = scPx;
param_255 = _e1014;
scLand_f((&param_253), (&param_254), (&param_255));
let _e1015 = param_253;
phi_6867_ = _e1015;
}
let _e1017 = phi_6867_;
phi_6866_ = _e1017;
if _e823 {
let _e1018 = (*p_9);
param_256 = _e1018;
param_257 = _e857;
let _e1019 = scGround_f((&param_256), (&param_257));
phi_6866_ = _e1019;
}
let _e1021 = phi_6866_;
let _e1023 = given.uCue;
let _e1025 = (_e1023 * (1f - _e1023));
let _e1026 = scB;
let _e1028 = select(vec2<f32>(-0.04f, 0.16f), vec2<f32>(0.12f, 0.02f), vec2(_e1026));
let _e1029 = scH;
let _e1030 = scT;
let _e1033 = scH[1u];
let _e1035 = scT[1u];
luff = ((_e1029 - _e1030) / vec2((_e1033 - _e1035)));
let _e1039 = scP;
let _e1040 = scC;
let _e1043 = scP[1u];
let _e1045 = scC[1u];
leech = ((_e1039 - _e1040) / vec2((_e1043 - _e1045)));
let _e1049 = scB;
if _e1049 {
phi_6853_ = (0.1f + (0.5f * _e1025));
} else {
phi_6853_ = (0.8f * _e1025);
}
let _e1054 = phi_6853_;
param_258 = _e1054;
let _e1055 = rot_f((&param_258));
at = array<i32, 6>(0i, 0i, 0i, 0i, 0i, 0i);
phi_6858_ = 0i;
phi_6854_ = 5i;
loop {
let _e1057 = phi_6858_;
let _e1059 = phi_6854_;
local_47 = _e1057;
local_48 = _e1057;
if (_e1059 >= 0i) {
let _e1062 = (*p_9)[0u];
let _e1065 = scAt[_e1059][0u];
let _e1067 = (*p_9)[1u];
let _e1068 = scHz;
let _e1073 = scAt[_e1059][1u];
let _e1076 = scE;
q_7 = ((vec2<f32>((_e1062 - _e1065), (_e1067 - _e1068)) / vec2(_e1073)) + vec2<f32>(0f, _e1076));
let _e1079 = scB;
if _e1079 {
let _e1081 = q_7[0u];
let _e1084 = q_7[1u];
if (_e1084 < 0f) {
let _e1086 = q_7[1u];
phi_6894_ = (-1.5f * _e1086);
} else {
let _e1088 = q_7[1u];
phi_6894_ = _e1088;
}
let _e1090 = phi_6894_;
q_7 = vec2<f32>(-(_e1081), _e1090);
} else {
let _e1094 = given.uOwn[6i];
let _e1095 = (_e1094 > 0f);
phi_5625_ = _e1095;
if _e1095 {
let _e1097 = q_7[1u];
phi_5625_ = (_e1097 < 0f);
}
let _e1100 = phi_5625_;
if _e1100 {
let _e1102 = q_7[1u];
q_7[1u] = -(_e1102);
}
}
let _e1104 = q_7;
t_1 = ((_e1055 * (_e1104 - _e1028)) + _e1028);
let _e1109 = t_1[1u];
let _e1110 = scT[1u];
let _e1111 = (_e1109 - _e1110);
let _e1113 = q_7[0u];
let _e1115 = (abs(_e1113) < 0.62f);
phi_5656_ = _e1115;
if _e1115 {
let _e1117 = q_7[1u];
phi_5656_ = (_e1117 > -0.02f);
}
let _e1120 = phi_5656_;
phi_5662_ = _e1120;
if _e1120 {
let _e1122 = q_7[1u];
phi_5662_ = (_e1122 < 0.32f);
}
let _e1125 = phi_5662_;
let _e1126 = t_1[1u];
let _e1127 = (_e1126 > 0.1f);
phi_5675_ = _e1127;
if _e1127 {
let _e1128 = t_1[1u];
let _e1129 = scB;
phi_5675_ = (_e1128 < select(1.24f, 1.7f, _e1129));
}
let _e1133 = phi_5675_;
phi_5702_ = _e1133;
if _e1133 {
let _e1135 = t_1[0u];
let _e1137 = scT[0u];
let _e1139 = luff[0u];
let _e1143 = scB;
if _e1143 {
phi_6895_ = ((0.38f * _e1111) - 0.5f);
} else {
phi_6895_ = ((0.6f * _e1111) - 0.58f);
}
let _e1149 = phi_6895_;
phi_5702_ = (_e1135 > min(((_e1137 + (_e1139 * _e1111)) - 0.06f), _e1149));
}
let _e1153 = phi_5702_;
phi_5724_ = _e1153;
if _e1153 {
let _e1155 = t_1[0u];
let _e1157 = scC[0u];
let _e1159 = leech[0u];
let _e1162 = scRo;
let _e1165 = scB;
phi_5724_ = (_e1155 < max((((_e1157 + (_e1159 * _e1111)) + _e1162) + 0.04f), (0.6f - (_e1111 * select(0.45f, 1f, _e1165)))));
}
let _e1172 = phi_5724_;
phi_6930_ = _e1057;
if (_e1125 || _e1172) {
at[_e1057] = _e1059;
phi_6930_ = (_e1057 + 1i);
}
let _e1177 = phi_6930_;
local_50 = _e1177;
continue;
} else {
break;
}
continuing {
let _e1505 = local_50;
phi_6858_ = _e1505;
phi_6854_ = (_e1059 - 1i);
}
}
phi_6863_ = _e1021;
phi_6855_ = 0i;
loop {
let _e1180 = phi_6863_;
let _e1182 = phi_6855_;
let _e1184 = local_47;
phi_6890_ = _e1180;
if (_e1182 < _e1184) {
let _e1187 = at[_e1182];
param_259 = _e1187;
scTake_f((&param_259));
let _e1189 = (*p_9)[0u];
let _e1190 = scK;
let _e1193 = scAt[_e1190][0u];
let _e1195 = (*p_9)[1u];
let _e1196 = scHz;
let _e1199 = scS;
let _e1202 = scE;
q_8 = ((vec2<f32>((_e1189 - _e1193), (_e1195 - _e1196)) / vec2(_e1199)) + vec2<f32>(0f, _e1202));
let _e1205 = scPx;
let _e1206 = scS;
scQ = (_e1205 / _e1206);
let _e1208 = scB;
let _e1209 = !(_e1208);
phi_5780_ = _e1209;
if _e1209 {
let _e1212 = given.uOwn[6i];
phi_5780_ = (_e1212 > 0f);
}
let _e1215 = phi_5780_;
phi_5786_ = _e1215;
if _e1215 {
let _e1217 = q_8[1u];
phi_5786_ = (_e1217 < 0f);
}
let _e1220 = phi_5786_;
phi_6872_ = 1f;
if _e1220 {
let _e1223 = given.uOwn[6i];
let _e1226 = q_8[1u];
let _e1231 = q_8[1u];
q_8[1u] = -(_e1231);
let _e1233 = q_8[1u];
let _e1236 = scQ;
scQ = (_e1236 * (1f + (3f * _e1233)));
let _e1238 = q_8[1u];
let _e1241 = q_8[0u];
let _e1244 = given.uTime;
let _e1252 = q_8[1u];
let _e1256 = q_8[0u];
q_8[0u] = (_e1256 + ((0.012f * sin(((_e1238 * 40f) + (3f * sin(((_e1241 * 7f) + (_e1244 * 0.5f))))))) * clamp((_e1252 * 4f), 0f, 1f)));
phi_6872_ = ((0.72f * _e1223) * (1f - smoothstep(0.2f, 1.5f, -(_e1226))));
}
let _e1259 = phi_6872_;
let _e1260 = scB;
phi_6871_ = _e1259;
if _e1260 {
let _e1262 = q_8[0u];
q_8[0u] = -(_e1262);
let _e1265 = q_8[1u];
phi_6875_ = _e1259;
if (_e1265 < 0f) {
let _e1269 = given.uOwn[1i];
let _e1275 = q_8[1u];
let _e1280 = q_8[1u];
q_8[1u] = -(_e1280);
let _e1282 = q_8[1u];
let _e1285 = scQ;
scQ = (_e1285 * (1f + (3f * _e1282)));
let _e1287 = q_8[1u];
let _e1289 = q_8[0u];
let _e1296 = q_8[1u];
let _e1300 = q_8[0u];
q_8[0u] = (_e1300 + ((0.02f * sin(((_e1287 * 50f) + (3f * sin((_e1289 * 9f)))))) * clamp((_e1296 * 4f), 0f, 1f)));
phi_6875_ = ((0.5f * (1f - (0.7f * max(-(_e1269), 0f)))) * (1f - smoothstep(0f, 1.1f, -(_e1275))));
}
let _e1303 = phi_6875_;
phi_6871_ = _e1303;
}
let _e1305 = phi_6871_;
let _e1306 = q_8;
let _e1309 = ((_e1055 * (_e1306 - _e1028)) + _e1028);
let _e1310 = scB;
if _e1310 {
param_260 = _e1180;
let _e1311 = q_8;
param_261 = _e1311;
scBoat_f((&param_260), (&param_261));
let _e1312 = param_260;
phi_6869_ = _e1312;
} else {
param_262 = _e1180;
let _e1313 = q_8;
param_263 = _e1313;
scCart_f((&param_262), (&param_263));
let _e1314 = param_262;
phi_6869_ = _e1314;
}
let _e1316 = phi_6869_;
param_264 = _e1316;
param_265 = _e1309;
scRig_f((&param_264), (&param_265));
let _e1317 = param_264;
param_266 = _e1317;
let _e1318 = (*p_9);
param_267 = _e1318;
param_268 = _e1309;
scSail_f((&param_266), (&param_267), (&param_268));
let _e1319 = param_266;
let _e1320 = scAl;
phi_6890_ = mix(_e1180, _e1319, vec3((_e1320 * _e1305)));
}
let _e1325 = phi_6890_;
let _e1326 = (_e1182 + 1i);
local_49 = _e1325;
local_51 = _e1325;
continue;
continuing {
let _e1328 = local_48;
phi_6863_ = _e1325;
phi_6855_ = _e1326;
break if !((_e1326 < _e1328));
}
}
let _e1331 = (*p_9)[1u];
let _e1332 = scHz;
let _e1335 = abs(((_e1331 - _e1332) + 0.14f));
let _e1340 = given.uTexture;
let _e1344 = (exp((_e1335 * -5f)) * ((0.1f + (0.7f * _e1340)) + _e734));
let _e1530 = local_51;
phi_6891_ = _e1530;
if (_e1344 > 0.045f) {
let _e1347 = (*p_9)[0u];
let _e1350 = given.uTime;
let _e1351 = (_e1350 * 0.22f);
let _e1357 = (*p_9)[1u];
param_269 = vec2<f32>(((_e1347 * 2.2f) + (_e1351 - (floor((_e1351 / 64f)) * 64f))), (_e1357 * 26f));
let _e1360 = scDrift_f((&param_269));
let _e1361 = (*p_9)[0u];
let _e1363 = (_e1350 * 0.5f);
let _e1369 = (*p_9)[1u];
let _e1371 = (*p_9)[0u];
param_270 = vec2<f32>(((_e1361 * 6f) + (_e1363 - (floor((_e1363 / 64f)) * 64f))), ((_e1369 * 60f) + (_e1371 * 4f)));
let _e1375 = scDrift_f((&param_270));
let _e1379 = scLit;
let _e1380 = scLow;
let _e1385 = scNt;
let _e1393 = local_49;
phi_6891_ = mix(_e1393, mix(_e1379, _e1380, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((clamp((_e1344 * smoothstep(0.25f, 0.7f, (_e1360 * (0.4f + (0.6f * _e1375))))), 0f, 1f) * (0.6f - (0.3f * _e1385))) * smoothstep(0.045f, 0.12f, _e1344))));
}
let _e1396 = phi_6891_;
let _e1397 = scMs;
let _e1398 = scLit;
let _e1399 = scNt;
let _e1404 = (*p_9)[1u];
let _e1405 = scHz;
let _e1407 = abs((_e1404 - _e1405));
let _e1412 = (_e648 > 0f);
if _e1412 {
let _e1414 = given.uHits;
let _e1416 = (*p_9);
let _e1418 = scAt[1i];
let _e1421 = scHz;
let _e1422 = scE;
let _e1426 = scAt[1i][1u];
let _e1431 = (*p_9);
let _e1432 = scAt[1i];
let _e1435 = scHz;
let _e1436 = scE;
let _e1438 = scAt[1i][1u];
phi_6892_ = (1f - ((0.65f * _e1414) * exp((-14f * dot(((_e1416 - (_e1418 * vec2<f32>(1f, 0.5f))) - vec2<f32>(0f, (_e1421 - ((0.3f * _e1422) * _e1426)))), ((_e1431 - (_e1432 * vec2<f32>(1f, 0.5f))) - vec2<f32>(0f, (_e1435 - ((0.3f * _e1436) * _e1438)))))))));
} else {
phi_6892_ = 1f;
}
let _e1449 = phi_6892_;
let _e1452 = mix(_e1396, mix(_e1397, _e1398, vec3((0.3f * _e1399))), vec3((((_e733 * 0.6f) * exp((_e1407 * -2.5f))) * _e1449)));
phi_6893_ = _e1452;
if _e1412 {
let _e1453 = (*p_9);
let _e1455 = scAt[1i];
let _e1457 = scHz;
let _e1458 = scE;
let _e1462 = scAt[1i][1u];
let _e1465 = scAt[1i][1u];
let _e1469 = ((_e1453 - _e1455) - vec2<f32>(0f, ((_e1457 - ((0.6f * _e1458) * _e1462)) - (0.6f * _e1465))));
param_271 = 1i;
let _e1470 = scHue_f((&param_271));
let _e1471 = scGl;
let _e1476 = given.uHits;
let _e1478 = dot(_e1469, _e1469);
phi_6893_ = (_e1452 + ((((mix(_e1470, _e1471, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.22f) * _e648) * _e1476) * exp((_e1478 * -20f))));
}
let _e1485 = phi_6893_;
return clamp(_e1485, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_272: f32;
var phi_6942_: f32;
let _e570 = given.uStand[0u];
param_272 = _e570;
let _e571 = rot_f((&param_272));
let _e572 = (*p_10);
(*p_10) = (_e571 * _e572);
let _e576 = given.uBend[0u];
if (_e576 > 1.5f) {
let _e578 = (6.2831855f / _e576);
let _e579 = (*p_10);
let _e580 = length(_e579);
if (_e580 > 0.00001f) {
let _e583 = (*p_10)[1u];
let _e585 = (*p_10)[0u];
phi_6942_ = atan2(_e583, _e585);
} else {
phi_6942_ = 0f;
}
let _e588 = phi_6942_;
let _e595 = abs(((_e588 - (floor((_e588 / _e578)) * _e578)) - (3.1415927f / _e576)));
(*p_10) = (vec2<f32>(cos(_e595), sin(_e595)) * _e580);
}
let _e602 = given.uBend[1u];
let _e604 = (*p_10);
let _e605 = (*p_10);
let _e610 = (*p_10);
(*p_10) = (_e610 * max(0.2f, (1f + ((0.55f * _e602) * dot(_e604, _e605)))));
let _e614 = given.uBend[2u];
let _e617 = (*p_10)[1u];
let _e620 = given.uTime;
let _e624 = (*p_10)[1u];
let _e632 = (*p_10)[0u];
let _e637 = (*p_10)[0u];
let _e646 = (*p_10);
(*p_10) = (_e646 + (vec2<f32>((sin(((_e617 * 9f) + (_e620 * 0.53f))) + (0.6f * sin(((_e624 * 21f) - (_e620 * 0.71f))))), (sin(((_e632 * 8f) - (_e620 * 0.47f))) + (0.6f * sin(((_e637 * 19f) + (_e620 * 0.67f)))))) * (0.02f * _e614)));
let _e648 = (*p_10);
let _e651 = given.uStand[3u];
let _e655 = given.uStand;
return ((_e648 / vec2(_e651)) + _e655.yz);
}
fn main_1() {
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec3<f32>;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: f32;
var param_279: vec3<f32>;
var param_280: vec2<f32>;
var phi_6716_: vec2<f32>;
var phi_6717_: vec3<f32>;
let _e575 = gl_FragCoord_1[0u];
let _e578 = given.uRes[1u];
let _e580 = gl_FragCoord_1[1u];
let _e582 = gl_FragCoord_1;
let _e587 = vec4<f32>(_e575, (_e578 - _e580), _e582.z, _e582.w).xy;
let _e589 = given.uRes;
let _e593 = ((_e587 - (_e589 * 0.5f)) / vec2(_e578));
let _e595 = given.uSize;
let _e598 = (_e593 / vec2((0.5f + _e595)));
let _e600 = given.uWorld;
let _e601 = (_e600 > 0.5f);
phi_6716_ = _e598;
if _e601 {
param_273 = _e598;
let _e602 = worldStand_f((&param_273));
phi_6716_ = _e602;
}
let _e604 = phi_6716_;
param_274 = _e604;
let _e605 = render_f((&param_274));
let _e606 = max(_e605, vec3<f32>(0f, 0f, 0f));
phi_6717_ = _e606;
if _e601 {
param_275 = _e606;
param_276 = _e593;
let _e607 = worldColour_f((&param_275), (&param_276));
phi_6717_ = _e607;
}
let _e609 = phi_6717_;
param_277 = _e609;
let _e611 = given.uHue;
param_278 = _e611;
let _e612 = hueShift_f((&param_277), (&param_278));
param_279 = _e612;
let _e613 = grade_f((&param_279));
let _e615 = given.uTime;
param_280 = (_e587 + vec2((fract(_e615) * 91.7f)));
let _e620 = hash21_f((&param_280));
let _e625 = clamp((_e613 + vec3(((_e620 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e625.x, _e625.y, _e625.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
