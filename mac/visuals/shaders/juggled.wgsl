const table_0: array<f32, 5> = array<f32, 5>(0.66f, 0.78f, 1f, 0.84f, 0.92f);
const table_1: array<f32, 5> = array<f32, 5>(0.056f, 0.047f, 0.04f, 0.046f, 0.042f);
const table_2: array<f32, 5> = array<f32, 5>(0.8f, 0.9f, 0.98f, 0.88f, 1f);
const table_3: array<f32, 5> = array<f32, 5>(8f, 9f, 10f, 8.5f, 7.5f);
const table_4: array<f32, 5> = array<f32, 5>(-0.73f, -0.37f, -0.05f, 0.27f, 0.53f);
const table_5: array<f32, 5> = array<f32, 5>(0.15f, 0.1f, 0.17f, 0.15f, 0.19f);
const table_6: array<f32, 5> = array<f32, 5>(0.04f, 0.031f, 0.0205f, 0.028f, 0.0235f);
const table_7: array<f32, 5> = array<f32, 5>(4.7f, 3.9f, 3.4f, 5.1f, 5.7f);
const table_8: array<f32, 5> = array<f32, 5>(3f, 6f, 7f, 7f, 7f);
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
var<private> jgNight: f32;
var<private> jgDusk: f32;
var<private> jgPx: f32;
var<private> jgSunC: vec3<f32>;
var<private> jgRake: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e560 = (*p);
(*p) = fract((_e560 * vec2<f32>(105.354f, 406.228f)));
let _e563 = (*p);
let _e564 = (*p);
let _e567 = (*p);
(*p) = (_e567 + vec2(dot(_e563, (_e564 + vec2<f32>(47.04f, 47.04f)))));
let _e571 = (*p)[0u];
let _e573 = (*p)[1u];
return fract((_e571 * _e573));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e560 = (*c);
let _e568 = (*c)[2u];
let _e572 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e560.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e572)) * _e568);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e562 = (*c_1);
let _e567 = (*c_1);
let _e573 = (*c_1)[2u];
let _e575 = (*c_1)[1u];
let _e578 = mix(vec4<f32>(_e562.z, _e562.y, -1f, 0.6666667f), vec4<f32>(_e567.y, _e567.z, 0f, -0.33333334f), vec4(step(_e573, _e575)));
q = _e578;
let _e581 = (*c_1)[0u];
let _e586 = (*c_1)[0u];
let _e591 = q[0u];
let _e592 = (*c_1)[0u];
r = mix(vec4<f32>(_e578.x, _e578.y, _e578.w, _e581), vec4<f32>(_e586, _e578.y, _e578.z, _e578.x), vec4(step(_e591, _e592)));
let _e597 = r[0u];
let _e599 = r[3u];
let _e601 = r[1u];
let _e603 = (_e597 - min(_e599, _e601));
let _e605 = r[2u];
let _e606 = r[3u];
let _e607 = r[1u];
let _e614 = r[0u];
let _e617 = r[0u];
return vec3<f32>(abs((_e605 + ((_e606 - _e607) / ((6f * _e603) + 0.000001f)))), (_e603 / (_e614 + 0.000001f)), _e617);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5758_: bool;
let _e564 = given.uCalm;
let _e565 = (_e564 <= 0f);
phi_5758_ = _e565;
if _e565 {
let _e567 = given.uPull;
phi_5758_ = (_e567 <= 0f);
}
let _e570 = phi_5758_;
if _e570 {
let _e571 = (*c_2);
return _e571;
}
let _e572 = (*c_2);
param = _e572;
let _e573 = gradeToHsv_f((&param));
h = _e573;
let _e575 = given.uArcMid;
let _e577 = given.uArcWide;
let _e579 = h[0u];
let _e587 = h[1u];
let _e590 = h[2u];
param_1 = vec3<f32>(fract((_e575 + (_e577 * sin((6.2831855f * (_e579 - 0.32f)))))), (_e587 * 0.9f), _e590);
let _e592 = gradeToRgb_f((&param_1));
let _e593 = (*c_2);
let _e595 = given.uPull;
(*c_2) = mix(_e593, _e592, vec3(_e595));
let _e598 = (*c_2);
let _e600 = (*c_2);
(*c_2) = mix(_e600, vec3(dot(_e598, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e564));
let _e604 = min(_e564, 0.5f);
let _e605 = (*c_2);
return ((_e605 * (1f - (0.2f * _e604))) + vec3((0.024f * _e604)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e561 = (*turn);
let _e562 = (_e561 * 6.2831855f);
let _e563 = cos(_e562);
let _e564 = (*c_3);
let _e566 = (*c_3);
let _e571 = (*c_3);
return (((_e564 * _e563) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e566) * sin(_e562))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e571)) * (1f - _e563)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e560 = (*c_4);
return dot(_e560, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6234_: f32;
var phi_6235_: vec3<f32>;
var phi_6236_: f32;
let _e564 = (*c_5);
let _e568 = given.uTouch[0u];
(*c_5) = (min(_e564, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e568)));
let _e572 = (*c_5);
let _e575 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e572, vec3((1f + (select(1.1f, 0.7f, (_e575 < 0f)) * _e575)))), vec3<f32>(0f, 0f, 0f));
let _e583 = (*c_5);
param_2 = _e583;
let _e584 = worldLight_f((&param_2));
let _e587 = given.uTouch[3u];
phi_6234_ = _e584;
if (_e587 > 0f) {
let _e589 = (*c_5);
(*c_5) = max((_e589 + vec3((_e587 * (1f - (2f * min(_e584, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e597 = (*c_5);
param_3 = _e597;
let _e598 = worldLight_f((&param_3));
phi_6234_ = _e598;
}
let _e600 = phi_6234_;
let _e602 = given.uToned;
if (_e602 > 0f) {
let _e604 = clamp(_e600, 0f, 1f);
if (_e604 < 0.5f) {
let _e608 = given.uTones[0i];
let _e611 = given.uTones[1i];
phi_6235_ = mix(_e608, _e611, vec3(smoothstep(0f, 0.5f, _e604)));
} else {
let _e617 = given.uTones[1i];
let _e620 = given.uTones[2i];
phi_6235_ = mix(_e617, _e620, vec3(smoothstep(0.5f, 1f, _e604)));
}
let _e625 = phi_6235_;
let _e626 = (*c_5);
(*c_5) = mix(_e626, _e625, vec3(_e602));
}
let _e629 = (*c_5);
param_4 = _e629;
let _e630 = worldLight_f((&param_4));
let _e632 = (*c_5);
let _e635 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e630), _e632, vec3((1f + (select(1.2f, 1f, (_e635 < 0f)) * _e635)))), vec3<f32>(0f, 0f, 0f));
let _e645 = given.uMist[3u];
if (_e645 > 0f) {
let _e648 = (*p_1)[1u];
let _e650 = clamp((0.5f + _e648), 0f, 1f);
let _e652 = given.uMistFrom;
if (_e652 < 0f) {
phi_6236_ = mix(1f, (1f - _e650), -(_e652));
} else {
phi_6236_ = mix(1f, _e650, _e652);
}
let _e659 = phi_6236_;
let _e660 = (*c_5);
let _e662 = given.uMist;
(*c_5) = mix(_e660, _e662.xyz, vec3(clamp((_e645 * mix(1f, (1.4f * _e659), abs(_e652))), 0f, 1f)));
}
let _e671 = (*c_5);
let _e673 = given.uEdge;
let _e674 = (*p_1);
return (_e671 * (1f - (_e673 * smoothstep(0.3f, 1.05f, length((_e674 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e560 = (*light);
(*light) = max(_e560, vec3<f32>(0f, 0f, 0f));
let _e562 = (*light);
let _e563 = (*light);
let _e567 = (*light);
(*light) = ((_e562 * (vec3<f32>(1f, 1f, 1f) + (_e563 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e567));
let _e570 = (*light);
return pow(_e570, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn jgRound_f(v: ptr<function, vec2<f32>>, l: ptr<function, f32>) -> vec2<f32> {
let _e561 = (*v);
let _e562 = (*v);
let _e563 = (*l);
let _e567 = (*l);
let _e571 = given.uOwn[7i];
let _e573 = max(-(_e571), 0f);
let _e574 = (0.35f * _e573);
return mix(_e561, ((_e562 / vec2(max(_e563, 0.001f))) * clamp((((_e567 - 0.5f) - _e574) / (0.5f - _e574)), -1f, 1f)), vec2(clamp((_e573 * 3f), 0f, 1f)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e560 = (*x);
let _e562 = (clamp(_e560, 0f, 1f) * 15f);
let _e564 = i32(floor(_e562));
let _e567 = given.uBands[_e564];
let _e572 = given.uBands[min((_e564 + 1i), 15i)];
return mix(_e567, _e572, fract(_e562));
}
fn jgGrey_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e560 = (*c_6);
return dot(_e560, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn jgPaint_f(i: ptr<function, i32>, b: ptr<function, f32>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e562 = (*i);
let _e565 = given.uKind[_e562];
param_5 = _e565;
let _e566 = jgGrey_f((&param_5));
let _e567 = max(_e566, 0.05f);
let _e574 = (*b);
return mix(clamp((mix(vec3(_e567), _e565, vec3<f32>(1.1f, 1.1f, 1.1f)) * mix(1f, (0.45f / _e567), 0.6f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.8f, 0.66f, 0.5f), vec3((0.12f + (0.2f * fract((_e574 * 0.618f))))));
}
fn jgMore_f(i_1: ptr<function, i32>) -> f32 {
var phi_5931_: f32;
var phi_5932_: f32;
var phi_5933_: f32;
var phi_5934_: f32;
let _e560 = (*i_1);
if (_e560 == 0i) {
let _e563 = given.uDrone;
phi_5934_ = _e563;
} else {
let _e564 = (*i_1);
if (_e564 == 1i) {
let _e567 = given.uPad;
phi_5933_ = _e567;
} else {
let _e568 = (*i_1);
if (_e568 == 2i) {
let _e571 = given.uTexture;
phi_5932_ = _e571;
} else {
let _e572 = (*i_1);
if (_e572 == 3i) {
let _e575 = given.uPhrase;
phi_5931_ = _e575;
} else {
let _e577 = given.uHits;
phi_5931_ = _e577;
}
let _e579 = phi_5931_;
phi_5932_ = _e579;
}
let _e581 = phi_5932_;
phi_5933_ = _e581;
}
let _e583 = phi_5933_;
phi_5934_ = _e583;
}
let _e585 = phi_5934_;
let _e587 = given.uEnergy;
return clamp((_e585 * (0.75f + (0.75f * _e587))), 0f, 1f);
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e562 = (*p_2);
param_6 = _e562;
let _e563 = hash21_f((&param_6));
let _e564 = (*p_2);
param_7 = ((_e564 + vec2(_e563)) + vec2<f32>(17.3f, 17.3f));
let _e568 = hash21_f((&param_7));
return vec2<f32>(_e563, _e568);
}
fn jgIn_f(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e561 = (*d);
let _e562 = (*e);
return clamp((0.5f - (_e561 / max(_e562, 0.00001f))), 0f, 1f);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e560 = (*k);
(*k) = clamp(_e560, 0f, 4f);
let _e562 = (*k);
let _e564 = i32(floor(_e562));
let _e567 = given.uKind[_e564];
let _e572 = given.uKind[min((_e564 + 1i), 4i)];
let _e573 = (*k);
return mix(_e567, _e572, vec3(fract(_e573)));
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e560 = (*p_3);
(*p_3) = fract((_e560 * 0.1031f));
let _e563 = (*p_3);
let _e564 = (*p_3);
let _e568 = (*p_3);
(*p_3) = (_e568 + vec3(dot(_e563, (_e564.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e572 = (*p_3)[0u];
let _e574 = (*p_3)[1u];
let _e577 = (*p_3)[2u];
return fract(((_e572 + _e574) * _e577));
}
fn noise_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
let _e569 = (*p_4);
let _e570 = floor(_e569);
let _e571 = (*p_4);
let _e572 = fract(_e571);
f = ((_e572 * _e572) * (vec3<f32>(3f, 3f, 3f) - (_e572 * 2f)));
param_8 = _e570;
let _e577 = hash31_f((&param_8));
param_9 = (_e570 + vec3<f32>(1f, 0f, 0f));
let _e579 = hash31_f((&param_9));
let _e581 = f[0u];
param_10 = (_e570 + vec3<f32>(0f, 1f, 0f));
let _e584 = hash31_f((&param_10));
param_11 = (_e570 + vec3<f32>(1f, 1f, 0f));
let _e586 = hash31_f((&param_11));
let _e587 = f[0u];
let _e590 = f[1u];
param_12 = (_e570 + vec3<f32>(0f, 0f, 1f));
let _e593 = hash31_f((&param_12));
param_13 = (_e570 + vec3<f32>(1f, 0f, 1f));
let _e595 = hash31_f((&param_13));
let _e596 = f[0u];
param_14 = (_e570 + vec3<f32>(0f, 1f, 1f));
let _e599 = hash31_f((&param_14));
param_15 = (_e570 + vec3<f32>(1f, 1f, 1f));
let _e601 = hash31_f((&param_15));
let _e602 = f[0u];
let _e604 = f[1u];
let _e607 = f[2u];
return mix(mix(mix(_e577, _e579, _e581), mix(_e584, _e586, _e587), _e590), mix(mix(_e593, _e595, _e596), mix(_e599, _e601, _e602), _e604), _e607);
}
fn noise_ff(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e565 = (*p_5);
let _e566 = floor(_e565);
let _e567 = (*p_5);
let _e568 = fract(_e567);
f_1 = ((_e568 * _e568) * (vec2<f32>(3f, 3f) - (_e568 * 2f)));
param_16 = _e566;
let _e573 = hash21_f((&param_16));
param_17 = (_e566 + vec2<f32>(1f, 0f));
let _e575 = hash21_f((&param_17));
let _e577 = f_1[0u];
param_18 = (_e566 + vec2<f32>(0f, 1f));
let _e580 = hash21_f((&param_18));
param_19 = (_e566 + vec2<f32>(1f, 1f));
let _e582 = hash21_f((&param_19));
let _e583 = f_1[0u];
let _e586 = f_1[1u];
return mix(mix(_e573, _e575, _e577), mix(_e580, _e582, _e583), _e586);
}
fn jgDown_f(a: ptr<function, f32>, b_1: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e562 = (*a);
let _e563 = (*b_1);
let _e564 = (*x_1);
return (1f - smoothstep(_e562, _e563, _e564));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_440_: bool;
var phi_447_: bool;
var phi_454_: bool;
let _e561 = (*uv)[0u];
let _e562 = (_e561 < 0f);
phi_440_ = _e562;
if !(_e562) {
let _e564 = (*uv)[0u];
phi_440_ = (_e564 > 1f);
}
let _e567 = phi_440_;
phi_447_ = _e567;
if !(_e567) {
let _e570 = (*uv)[1u];
phi_447_ = (_e570 < 0f);
}
let _e573 = phi_447_;
phi_454_ = _e573;
if !(_e573) {
let _e576 = (*uv)[1u];
phi_454_ = (_e576 > 1f);
}
let _e579 = phi_454_;
if _e579 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e580 = (*uv);
let _e581 = textureSample(uMapT, uMapS, _e580);
return _e581;
}
fn jgHour_f(day: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, dusk: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e562 = (*day);
let _e563 = (*night);
let _e564 = jgNight;
let _e567 = (*dusk);
let _e568 = jgDusk;
return mix(mix(_e562, _e563, vec3(_e564)), _e567, vec3(_e568));
}
fn jgShaft_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var side: vec2<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
var hit: vec2<f32>;
var m: vec4<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var b_2: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: vec3<f32>;
var k_1: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var go: vec2<f32>;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var one: vec4<f32>;
var two: vec4<f32>;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: i32;
var param_70: i32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: vec2<f32>;
var param_80: f32;
var nn: vec3<f32>;
var param_81: vec3<f32>;
var phi_6077_: vec3<f32>;
var phi_6072_: f32;
var phi_6071_: vec3<f32>;
var phi_6074_: vec3<f32>;
var phi_6080_: vec3<f32>;
var phi_6078_: f32;
var phi_6090_: vec3<f32>;
var phi_6089_: vec3<f32>;
var phi_6088_: vec3<f32>;
var phi_6091_: f32;
var phi_6095_: vec2<f32>;
var phi_6093_: vec3<f32>;
var phi_6092_: i32;
var phi_6165_: f32;
var phi_6153_: f32;
var phi_4729_: bool;
var phi_4730_: bool;
var phi_4740_: bool;
var phi_6162_: f32;
var phi_6150_: f32;
var phi_6125_: vec3<f32>;
var phi_6107_: vec2<f32>;
var phi_6101_: i32;
var phi_6161_: f32;
var phi_6149_: f32;
var phi_6124_: vec3<f32>;
var phi_6111_: i32;
var phi_6115_: f32;
var phi_6119_: f32;
var phi_6145_: f32;
var phi_6133_: f32;
var phi_6131_: vec2<f32>;
var phi_6230_: f32;
var phi_6229_: f32;
var phi_6224_: f32;
var phi_6214_: vec3<f32>;
var phi_6228_: f32;
var phi_6223_: f32;
var phi_6213_: vec3<f32>;
var phi_6226_: f32;
var phi_6221_: f32;
var phi_6211_: vec3<f32>;
var phi_6176_: vec3<f32>;
var phi_6167_: f32;
var phi_6155_: f32;
var local: vec3<f32>;
var local_1: vec2<f32>;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: vec2<f32>;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: f32;
var local_13: f32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
var local_17: f32;
let _e637 = given.uOwn[2i];
let _e640 = clamp(_e637, 0f, 1f);
let _e643 = given.uOwn[4i];
let _e650 = given.uOwn[7i];
let _e651 = max(_e650, 0f);
let _e653 = ((10f - (4.5f * clamp(-(_e643), 0f, 1f))) - (2.2f * _e651));
let _e656 = given.uOwn[1i];
let _e658 = exp2((0.6f * _e656));
let _e659 = vec2(clamp(-(_e637), 0f, 1f));
let _e662 = (mix(vec2<f32>(0.19f, 0.05f), vec2<f32>(0f, 0f), _e659) + (vec2<f32>(0.14f, 0.06f) * _e640));
let _e665 = (mix(vec2<f32>(0.23f, 0.13f), vec2<f32>(0f, 0f), _e659) + (vec2<f32>(0.22f, 0.1f) * _e640));
let _e666 = (*p_6);
let _e668 = ((_e666 - _e662) * vec2<f32>(1.6129032f, 1.6129032f));
let _e670 = max(dot(_e668, _e668), 0.00001f);
let _e671 = dot(_e665, _e668);
side = (abs(_e668) / (vec2<f32>(1f, 1f) - (_e665 * sign(_e668))));
let _e688 = side[0u];
let _e690 = side[1u];
let _e693 = mix((_e670 / max((sqrt(max(((_e671 * _e671) - (_e670 * (dot(_e665, _e665) - 1f))), 0f)) - _e671), 0.0001f)), max(_e688, _e690), clamp(_e643, 0f, 1f));
let _e694 = max(_e693, 0.001f);
let _e695 = (1f / _e694);
let _e697 = given.uLow;
let _e701 = given.uTime;
let _e708 = ((0.8f + (0.5f * _e697)) + ((0.06f * sin((_e701 * 0.9f))) * sin((_e701 * 0.37f))));
param_20 = vec3<f32>(1f, 0.5f, 0.17f);
param_21 = vec3<f32>(0.42f, 0.72f, 1f);
param_22 = vec3<f32>(1f, 0.62f, 0.3f);
let _e709 = jgHour_f((&param_20), (&param_21), (&param_22));
param_23 = vec3<f32>(0.21f, 0.31f, 0.45f);
param_24 = vec3<f32>(0.16f, 0.22f, 0.36f);
param_25 = vec3<f32>(0.86f, 0.8f, 0.72f);
let _e710 = jgHour_f((&param_23), (&param_24), (&param_25));
let _e711 = (_e651 > 0f);
phi_6077_ = _e709;
if _e711 {
param_26 = vec3<f32>(0.72f, 0.86f, 0.95f);
param_27 = vec3<f32>(0.34f, 0.46f, 0.72f);
param_28 = vec3<f32>(1f, 0.72f, 0.5f);
let _e712 = jgHour_f((&param_26), (&param_27), (&param_28));
phi_6077_ = mix(_e709, _e712, vec3(_e651));
}
let _e716 = phi_6077_;
let _e717 = (_e695 < _e653);
phi_6080_ = vec3<f32>();
if _e717 {
let _e719 = (_e665 + (_e668 * _e695));
hit = _e719;
let _e721 = hit[1u];
let _e723 = hit[0u];
let _e724 = atan2(_e721, _e723);
let _e726 = (11.764706f / _e694);
let _e729 = jgPx;
let _e730 = (((_e695 * _e695) * 1.6129032f) * _e729);
let _e731 = floor(_e726);
param_29 = vec2<f32>(abs(((2f * fract(((_e724 * 0.15915494f) + 0.25f))) - 1f)), clamp((1f - (0.16666667f / _e694)), 0f, 1f));
let _e741 = piece_f((&param_29));
m = _e741;
let _e748 = ((_e724 * 7.002817f) + (0.5f * (_e731 - (floor((_e731 / 2f)) * 2f))));
let _e749 = floor(_e748);
param_30 = vec2<f32>((_e749 - (floor((_e749 / 44f)) * 44f)), _e731);
let _e755 = hash21_f((&param_30));
let _e758 = vec2<f32>(fract(_e748), fract(_e726));
b_2 = _e758;
param_31 = 0.012f;
param_32 = 0.06f;
param_33 = _e730;
let _e759 = jgDown_f((&param_31), (&param_32), (&param_33));
let _e760 = (_e730 * 9f);
let _e762 = ((0.04f + _e760) * 0.4f);
let _e766 = b_2[0u];
let _e767 = b_2[0u];
let _e775 = b_2[1u];
let _e776 = b_2[1u];
let _e780 = (smoothstep((0.04f - _e762), (_e760 + 0.08f), (min(_e766, (1f - _e767)) * 2f)) * smoothstep((0.08f - _e762), (_e760 + 0.14f), min(_e775, (1f - _e776))));
let _e790 = b_2[0u];
param_34 = vec2<f32>(((_e755 * 90f) + (_e790 * 7f)), (35.294117f / _e694));
let _e795 = noise_ff((&param_34));
let _e802 = mix(vec3<f32>(0.33f, 0.185f, 0.13f), mix(vec3<f32>(0.13f, 0.11f, 0.1f), (mix(mix(vec3<f32>(0.24f, 0.12f, 0.09f), vec3<f32>(0.46f, 0.25f, 0.17f), vec3(_e755)), vec3<f32>(0.29f, 0.24f, 0.22f), vec3((0.8f * step(0.84f, fract((_e755 * 7.3f)))))) * (0.7f + (0.6f * _e795))), vec3(_e780)), vec3(_e759));
param_35 = _e802;
let _e803 = jgGrey_f((&param_35));
let _e807 = jgDusk;
let _e810 = mix(_e802, (vec3<f32>(0.8f, 0.765f, 0.7f) * (0.75f + (0.6f * _e803))), vec3((_e807 * 0.92f)));
let _e813 = given.uOwn[6i];
let _e815 = max(-(_e813), 0f);
phi_6072_ = _e780;
phi_6071_ = _e810;
if (_e815 > 0f) {
let _e817 = (_e719 * 1.6f);
param_36 = vec3<f32>(_e817.x, _e817.y, (1.1f / _e694));
let _e822 = noise_f((&param_36));
let _e826 = (_e719 * 5f);
param_37 = vec3<f32>(_e826.x, _e826.y, (4f / _e694));
let _e831 = noise_f((&param_37));
let _e840 = (_e719 * 15f);
param_38 = vec3<f32>(_e840.x, _e840.y, (5f / _e694));
let _e845 = noise_f((&param_38));
let _e850 = (_e719 * 40f);
param_39 = vec3<f32>(_e850.x, _e850.y, (11f / _e694));
let _e855 = noise_f((&param_39));
let _e864 = ((_e719 * 2.7f) + vec2<f32>(4f, 4f));
param_40 = vec3<f32>(_e864.x, _e864.y, ((3.1f / _e694) + _e822));
let _e870 = noise_f((&param_40));
let _e875 = (_e719 * 5.5f);
param_41 = vec3<f32>(_e875.x, _e875.y, ((6.5f / _e694) + (2f * _e822)));
let _e882 = noise_f((&param_41));
param_42 = 0.02f;
param_43 = 0.1f;
param_44 = _e730;
let _e891 = jgDown_f((&param_42), (&param_43), (&param_44));
let _e898 = ((_e719 * 3.3f) + vec2<f32>(9f, 9f));
param_45 = vec3<f32>(_e898.x, _e898.y, (9f / _e694));
let _e903 = noise_f((&param_45));
phi_6072_ = (_e780 * (1f - _e815));
phi_6071_ = (mix(mix(_e810, mix(vec3<f32>(0.2f, 0.36f, 0.45f), vec3<f32>(0.62f, 0.78f, 0.82f), vec3((clamp((((0.5f + (0.28f * sin((((7f / _e694) + (5f * _e822)) + (1.5f * _e831))))) + (0.5f * (_e822 - 0.5f))) + (0.35f * (_e845 - 0.5f))), 0f, 1f) * (0.85f + (0.3f * _e855))))), vec3(_e815)), vec3<f32>(0.86f, 0.93f, 0.94f), vec3((_e815 * ((0.75f * smoothstep(0.9f, 1f, (1f - abs(((2f * _e870) - 1f))))) + ((0.45f * smoothstep(0.86f, 1f, (1f - abs(((2f * _e882) - 1f))))) * _e891))))) * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.45f, 0.72f, 0.86f), vec3<f32>(1.1f, 1.1f, 1.1f), vec3(smoothstep(0.35f, 0.65f, _e903))), vec3((0.7f * _e815))));
}
let _e914 = phi_6072_;
let _e916 = phi_6071_;
let _e917 = max(_e813, 0f);
phi_6074_ = _e916;
if (_e917 > 0f) {
k_1 = abs((_e758 - vec2<f32>(0.5f, 0.5f)));
param_46 = floor((fract((_e755 * 3.7f)) * 4.99f));
let _e925 = kindColour_f((&param_46));
let _e929 = k_1[0u];
let _e931 = k_1[1u];
phi_6074_ = mix(_e916, ((mix(vec3<f32>(0.36f, 0.35f, 0.31f), mix((_e925 * _e925), vec3<f32>(0.86f, 0.83f, 0.74f), vec3((smoothstep(0.47f, (_e760 + 0.57f), (_e929 + _e931)) * (1f - (0.6f * step(0.6f, fract((_e755 * 9.1f)))))))), vec3((0.35f + (0.65f * _e759)))) * (0.6f + (0.4f * _e914))) * mix(1f, 1.2f, fract((_e755 * 5f)))), vec3(_e917));
}
let _e956 = phi_6074_;
let _e957 = b_2[1u];
param_47 = 0.08f;
param_48 = 0.26f;
let _e961 = b_2[1u];
param_49 = _e961;
let _e962 = jgDown_f((&param_47), (&param_48), (&param_49));
let _e967 = (0.5f + (0.5f * dot(_e719, vec2<f32>(-0.75f, -0.66f))));
let _e970 = given.uCue;
let _e972 = (_e695 - mix(0.5f, (0.36f * _e653), _e970));
let _e974 = (_e716 * _e708);
let _e975 = (_e653 - _e695);
param_50 = (_e653 - 2.8f);
param_51 = _e653;
param_52 = _e695;
let _e981 = jgDown_f((&param_50), (&param_51), (&param_52));
let _e994 = jgDusk;
let _e1015 = m[3u];
let _e1018 = given.uEnergy;
phi_6080_ = (_e956 * ((((((_e974 * (((3.6f * exp((_e975 * -0.6f))) * _e981) + 0.004f)) * (0.7f + ((1.5f * ((smoothstep(0.74f, 0.92f, _e957) * _e914) * _e759)) * (0.5f + _e755)))) + (((_e710 * exp((-0.5f / _e694))) * ((0.04f + (0.16f * _e994)) + (((3f * _e967) * _e967) * _e967))) * (0.65f + (0.9f * ((_e962 * _e914) * _e759))))) + ((_e974 * _e651) * ((0.95f * exp((_e975 * -1.1f))) + 0.06f))) + (((_e741.xyz * _e1015) * (0.05f + (0.3f * _e1018))) * exp((-0.3f / _e694)))) + (((_e716 * 0.9f) * smoothstep(0f, 0.25f, _e970)) * exp(((_e972 * -1.25f) * (_e972 * 1.25f))))));
}
let _e1036 = phi_6080_;
if _e711 {
let _e1039 = jgPx;
let _e1043 = jgPx;
param_53 = ((_e693 - (1f / _e653)) - (_e1039 * 1.9354839f));
param_54 = (_e1043 * 3.8709679f);
let _e1046 = jgIn_f((&param_53), (&param_54));
phi_6078_ = _e1046;
} else {
phi_6078_ = 0f;
}
let _e1048 = phi_6078_;
phi_6088_ = _e1036;
if ((_e695 >= _e653) || (_e1048 > 0f)) {
let _e1053 = (_e665 + (_e668 * _e653));
let _e1059 = (((_e716 * _e708) * 0.3f) * exp((-6f * dot(_e1053, _e1053))));
phi_6089_ = _e1059;
if _e711 {
param_55 = ((_e1053 * 1.7f) + vec2((_e701 * 0.03f)));
let _e1064 = noise_ff((&param_55));
param_56 = mix(vec3<f32>(0.55f, 0.75f, 0.92f), vec3<f32>(0.98f, 0.97f, 0.95f), vec3(smoothstep(0.35f, 0.75f, _e1064)));
param_57 = vec3<f32>(0.03f, 0.05f, 0.12f);
param_58 = vec3<f32>(1f, 0.62f, 0.36f);
let _e1068 = jgHour_f((&param_56), (&param_57), (&param_58));
let _e1072 = (_e1053 * 5f);
let _e1073 = floor(_e1072);
param_59 = (_e1073 + vec2<f32>(20f, 20f));
let _e1075 = hash22_f((&param_59));
go = _e1075;
let _e1076 = jgNight;
let _e1078 = go[0u];
param_60 = 0.05f;
param_61 = 0.16f;
param_62 = length((((_e1072 - _e1073) - vec2<f32>(0.2f, 0.2f)) - (_e1075 * 0.6f)));
let _e1086 = jgDown_f((&param_60), (&param_61), (&param_62));
let _e1092 = mix(_e1059, ((_e1068 * (0.9f + (0.35f * _e708))) + vec3((((_e1076 * step(0.45f, _e1078)) * _e1086) * 1.4f))), vec3(_e651));
phi_6090_ = _e1092;
if _e717 {
phi_6090_ = mix(_e1036, _e1092, vec3(_e1048));
}
let _e1096 = phi_6090_;
phi_6089_ = _e1096;
}
let _e1098 = phi_6089_;
phi_6088_ = _e1098;
}
let _e1100 = phi_6088_;
let _e1104 = ((-(_e665) / vec2(_e653)) * 0.62f);
let _e1105 = (*p_6);
let _e1107 = ((_e1105 - _e662) - _e1104);
let _e1108 = dot(_e1107, _e1107);
let _e1118 = given.uMic;
param_63 = 0.0045f;
param_64 = 0.0075f;
param_65 = sqrt(_e1108);
let _e1126 = jgDown_f((&param_63), (&param_64), (&param_65));
one = vec4<f32>(0f, 0f, 0f, 0f);
two = vec4<f32>(0f, 0f, 0f, 0f);
param_66 = vec3<f32>(0.36f, 0.41f, 0.48f);
param_67 = vec3<f32>(0.28f, 0.36f, 0.52f);
param_68 = vec3<f32>(0.75f, 0.7f, 0.64f);
let _e1133 = jgHour_f((&param_66), (&param_67), (&param_68));
let _e1136 = given.uOwn[3i];
let _e1144 = given.uOwn[5i];
if (_e1144 < 0f) {
phi_6091_ = (1f + _e1144);
} else {
phi_6091_ = (1f + (1.4f * _e1144));
}
let _e1150 = phi_6091_;
let _e1152 = given.uSpace;
let _e1155 = (_e1150 * (0.75f + (0.5f * _e1152)));
phi_6095_ = vec2<f32>(0.94f, 0.34f);
phi_6093_ = (_e1100 + (((((_e716 * (1f - (0.94f * _e651))) * _e708) * select(0.45f, 1f, _e717)) * ((0.0005f / (_e1108 + 0.0009f)) + ((0.0016f + (0.004f * _e1118)) / (_e1108 + 0.03f)))) + (((vec3<f32>(1f, 0.85f, 0.6f) * _e1126) * 1.5f) * (1f - _e651))));
phi_6092_ = 0i;
phi_6165_ = 99f;
phi_6153_ = 99f;
loop {
let _e1157 = phi_6095_;
let _e1159 = phi_6093_;
let _e1161 = phi_6092_;
let _e1163 = phi_6165_;
let _e1165 = phi_6153_;
local = _e1159;
if (_e1161 < 5i) {
param_69 = _e1161;
let _e1167 = jgMore_f((&param_69));
let _e1169 = table_0[_e1161];
let _e1172 = (_e1169 * exp2((0.5f * _e1136)));
let _e1174 = table_1[_e1161];
let _e1177 = table_2[_e1161];
let _e1178 = (_e1177 * exp2(((0.7f * _e1136) - (0.5f * clamp(_e1136, 0f, 1f)))));
let _e1180 = (_e653 - _e1172);
let _e1183 = ((0.1612f * _e1178) / sqrt((_e1172 * _e1180)));
let _e1184 = ((_e1174 / _e658) * 0.62f);
let _e1185 = (_e1184 / _e1172);
let _e1188 = table_3[_e1161];
let _e1191 = (0.1f + (0.5f * _e1178));
param_70 = _e1161;
param_71 = 0f;
let _e1194 = jgPaint_f((&param_70), (&param_71));
let _e1197 = given.uOwn[6i];
let _e1199 = max(abs(_e1197), _e651);
let _e1200 = (0.45f * _e1199);
let _e1206 = (mat2x2<f32>(vec2<f32>(0.8763f, 0.4818f), vec2<f32>(-0.4818f, 0.8763f)) * _e1157);
let _e1210 = vec2(_e1172);
let _e1213 = ((((((mat2x2<f32>(vec2<f32>(0.9686f, 0.2487f), vec2<f32>(-0.2487f, 0.9686f)) * _e1206) * _e1191) - _e665) / _e1210) * 0.62f) - _e1104);
let _e1220 = clamp((dot(_e1107, _e1213) / max(dot(_e1213, _e1213), 0.0001f)), 0f, 1f);
let _e1222 = (_e1107 - (_e1213 * _e1220));
let _e1227 = (0.03f * _e1155);
let _e1233 = ((((_e1183 + (_e1185 * min(1f, (_e1220 + 0.3f)))) + _e1227) + 0.02f) + (((0.3224f * _e1191) / _e1172) * min(1f, (_e1220 + 0.25f))));
let _e1235 = (_e1161 == 3i);
let _e1236 = ((_e1167 > 0.005f) || _e1235);
local_1 = (mat2x2<f32>(vec2<f32>(0.9686f, 0.2487f), vec2<f32>(-0.2487f, 0.9686f)) * (mat2x2<f32>(vec2<f32>(0.8763f, 0.4818f), vec2<f32>(-0.4818f, 0.8763f)) * _e1206));
phi_4730_ = _e1236;
if !(_e1236) {
let _e1238 = (_e1161 == 4i);
phi_4729_ = _e1238;
if _e1238 {
let _e1240 = given.uHits;
phi_4729_ = (_e1240 > 0f);
}
let _e1243 = phi_4729_;
phi_4730_ = _e1243;
}
let _e1245 = phi_4730_;
phi_4740_ = _e1245;
if _e1245 {
phi_4740_ = (dot(_e1222, _e1222) < (_e1233 * _e1233));
}
let _e1250 = phi_4740_;
phi_6176_ = _e1159;
phi_6167_ = _e1163;
phi_6155_ = _e1165;
if _e1250 {
phi_6162_ = _e1163;
phi_6150_ = _e1165;
phi_6125_ = _e1159;
phi_6107_ = _e1157;
phi_6101_ = 0i;
loop {
let _e1252 = phi_6162_;
let _e1254 = phi_6150_;
let _e1256 = phi_6125_;
let _e1258 = phi_6107_;
let _e1260 = phi_6101_;
local_15 = _e1256;
local_16 = _e1252;
local_17 = _e1254;
if (_e1260 < 5i) {
let _e1262 = (mat2x2<f32>(vec2<f32>(0.9686f, 0.2487f), vec2<f32>(-0.2487f, 0.9686f)) * _e1258);
let _e1267 = (((((_e1262 * _e1191) - _e665) / _e1210) * 0.62f) - _e1104);
let _e1272 = clamp((dot(_e1107, _e1267) / max(dot(_e1267, _e1267), 0.0001f)), 0f, 1f);
let _e1274 = (_e1107 - (_e1267 * _e1272));
let _e1280 = (((_e1183 + (_e1185 * min(1f, (_e1272 + 0.3f)))) + _e1227) + 0.01f);
local_8 = _e1262;
phi_6226_ = _e1252;
phi_6221_ = _e1254;
phi_6211_ = _e1256;
if (dot(_e1274, _e1274) < (_e1280 * _e1280)) {
let _e1284 = f32(_e1260);
let _e1286 = (((_e701 * 7f) / _e1188) + (_e1284 * 0.4f));
let _e1287 = fract(_e1286);
let _e1289 = (1f / _e653);
let _e1304 = (0.5f * sqrt(clamp((((1f / (_e1289 + (max((_e1272 - (_e1280 / max(length(_e1267), 0.001f))), 0f) * ((1f / _e1172) - _e1289)))) - _e1172) / _e1180), 0f, 1f)));
phi_6161_ = _e1252;
phi_6149_ = _e1254;
phi_6124_ = _e1256;
phi_6111_ = i32(max(ceil((((0.5f - _e1304) * 7f) - _e1287)), 0f));
loop {
let _e1317 = phi_6161_;
let _e1319 = phi_6149_;
let _e1321 = phi_6124_;
let _e1323 = phi_6111_;
local_12 = _e1317;
local_13 = _e1319;
local_14 = _e1321;
if (_e1323 <= i32(floor((((0.5f + _e1304) * 7f) - _e1287)))) {
if (_e1323 > 6i) {
break;
}
let _e1326 = f32(_e1323);
let _e1327 = (_e1326 + _e1287);
let _e1328 = (_e1327 * 0.14285715f);
let _e1332 = mix(_e653, _e1172, ((_e1327 * 0.5714286f) * (1f - _e1328)));
let _e1339 = ((((_e1262 * (0.1f + (_e1178 * _e1328))) - _e665) * 0.62f) / vec2(_e1332));
let _e1340 = (*p_6);
let _e1342 = ((_e1340 - _e662) - _e1339);
let _e1348 = jgPx;
let _e1350 = (((0.02f * abs(((1f / _e1332) - 0.4f))) * _e1155) + (1.2f * _e1348));
let _e1351 = (_e1184 / _e1332);
let _e1352 = dot(_e1342, _e1342);
let _e1354 = ((_e1351 * 1.15f) + _e1350);
if (_e1161 == 4i) {
let _e1362 = given.uHits;
phi_6115_ = (((1f - smoothstep(0.35f, 1.1f, (abs((_e1328 - 0.5f)) * 7f))) * _e1362) * select(0f, 1f, (_e1260 == 2i)));
} else {
phi_6115_ = 0f;
}
let _e1368 = phi_6115_;
phi_6228_ = _e1317;
phi_6223_ = _e1319;
phi_6213_ = _e1321;
if (_e1352 < ((_e1354 * _e1354) * (1f + (5f * _e1368)))) {
let _e1374 = (floor(_e1286) - _e1326);
let _e1380 = (((_e1374 - (floor((_e1374 / 7f)) * 7f)) * 5f) + _e1284);
phi_6119_ = max(smoothstep(0f, 1f, (((_e1167 * 40f) * _e658) - _e1380)), _e1368);
if (_e1235 && (_e1260 == 2i)) {
phi_6119_ = 1f;
}
let _e1389 = phi_6119_;
param_72 = (_e1380 * 0.028571429f);
let _e1394 = band_f((&param_72));
let _e1398 = (_e1351 * ((0.3f + (0.7f * smoothstep(0f, 0.6f, _e1389))) * (0.85f + (0.3f * _e1394))));
let _e1399 = sqrt(_e1352);
param_73 = (_e1398 - _e1350);
param_74 = (_e1398 + _e1350);
param_75 = _e1399;
let _e1402 = jgDown_f((&param_73), (&param_74), (&param_75));
let _e1404 = (_e1398 * _e1398);
let _e1405 = jgPx;
let _e1407 = jgPx;
let _e1415 = ((_e1389 * _e1402) * clamp(((_e1404 + ((0.3f * _e1405) * _e1407)) / (_e1404 + ((0.2f * _e1350) * _e1350))), 0f, 1f));
let _e1423 = (_e1321 + (((vec3<f32>(1f, 0.7f, 0.35f) * _e1368) * 0.9f) * exp((-(_e1352) / (_e1404 * 1.6f)))));
let _e1425 = max(-(_e650), 0f);
phi_6145_ = _e1415;
phi_6133_ = _e1399;
phi_6131_ = _e1342;
if (_e1425 > 0f) {
let _e1430 = ((0.68f * _e1425) * _e1398);
param_76 = (_e1430 - _e1350);
param_77 = (_e1430 + _e1350);
param_78 = _e1399;
let _e1433 = jgDown_f((&param_76), (&param_77), (&param_78));
param_79 = (_e1342 / vec2(_e1398));
param_80 = (_e1399 / _e1398);
let _e1440 = jgRound_f((&param_79), (&param_80));
let _e1441 = (_e1440 * _e1398);
phi_6145_ = (_e1415 * (1f - (clamp((_e1425 * 3f), 0f, 1f) * _e1433)));
phi_6133_ = length(_e1441);
phi_6131_ = _e1441;
}
let _e1444 = phi_6145_;
let _e1446 = phi_6133_;
let _e1448 = phi_6131_;
let _e1452 = (_e1448 / vec2(max(max(_e1398, _e1446), 0.0001f)));
let _e1455 = vec3<f32>(_e1452.x, _e1452.y, 0f);
nn = _e1455;
let _e1456 = _e1455.xy;
nn[2u] = sqrt(max(0f, (1f - dot(_e1456, _e1456))));
let _e1462 = (_e1104 - _e1339);
let _e1467 = nn;
let _e1470 = nn[2u];
let _e1474 = (_e653 - _e1332);
let _e1507 = given.uKeys;
let _e1517 = nn[2u];
let _e1521 = ((mix(mix(vec3<f32>(0.95f, 0.92f, 0.87f), (_e1194 * (1.5f - _e1200)), vec3((0.5f + _e1200))), vec3<f32>(0.95f, 0.92f, 0.87f), vec3(((0.15f * (_e1380 - (floor((_e1380 / 3f)) * 3f))) * (1f - (0.8f * _e1199))))) * ((((_e1133 * (0.07f + (1.9f * pow(clamp(dot(_e1467, vec3<f32>(-0.56f, 0.6f, 0.57f)), 0f, 1f), 1.4f)))) * exp((_e1332 * -0.1f))) * (1f - (0.45f * _e651))) + ((_e716 * _e708) * ((((1.5f * exp((_e1474 * -0.36f))) * (1f - (0.6f * _e651))) + ((1.9f + (3f * _e1507)) * smoothstep(0f, 1.1f, (dot(_e1467.xy, (_e1462 / vec2(max(length(_e1462), 0.001f)))) - (0.3f * _e1470))))) + 0.03f)))) + ((vec3<f32>(1.6f, 1.2f, 0.75f) * _e1368) * (0.4f + (0.6f * _e1517))));
let _e1525 = vec4<f32>(_e1521.x, _e1521.y, _e1521.z, _e1444);
if ((_e1444 < 0.002f) || (_e1332 > _e1319)) {
phi_6229_ = _e1317;
phi_6224_ = _e1319;
phi_6214_ = mix(_e1423, _e1521, vec3(_e1444));
} else {
let _e1531 = two;
let _e1534 = two[3u];
let _e1537 = (_e1332 < _e1317);
let _e1538 = one;
two = select(_e1525, _e1538, vec4(_e1537));
phi_6230_ = _e1317;
if _e1537 {
one = _e1525;
phi_6230_ = _e1332;
}
let _e1543 = phi_6230_;
phi_6229_ = _e1543;
phi_6224_ = select(_e1332, _e1317, _e1537);
phi_6214_ = mix(_e1423, _e1531.xyz, vec3(_e1534));
}
let _e1545 = phi_6229_;
let _e1547 = phi_6224_;
let _e1549 = phi_6214_;
phi_6228_ = _e1545;
phi_6223_ = _e1547;
phi_6213_ = _e1549;
}
let _e1551 = phi_6228_;
let _e1553 = phi_6223_;
let _e1555 = phi_6213_;
local_9 = _e1551;
local_10 = _e1553;
local_11 = _e1555;
continue;
} else {
break;
}
continuing {
let _e1633 = local_9;
phi_6161_ = _e1633;
let _e1636 = local_10;
phi_6149_ = _e1636;
let _e1639 = local_11;
phi_6124_ = _e1639;
phi_6111_ = (_e1323 + 1i);
}
}
let _e1655 = local_12;
phi_6226_ = _e1655;
let _e1658 = local_13;
phi_6221_ = _e1658;
let _e1661 = local_14;
phi_6211_ = _e1661;
}
let _e1558 = phi_6226_;
let _e1560 = phi_6221_;
let _e1562 = phi_6211_;
local_5 = _e1558;
local_6 = _e1560;
local_7 = _e1562;
continue;
} else {
break;
}
continuing {
let _e1620 = local_5;
phi_6162_ = _e1620;
let _e1623 = local_6;
phi_6150_ = _e1623;
let _e1626 = local_7;
phi_6125_ = _e1626;
let _e1629 = local_8;
phi_6107_ = _e1629;
phi_6101_ = (_e1260 + 1i);
}
}
let _e1664 = local_15;
phi_6176_ = _e1664;
let _e1667 = local_16;
phi_6167_ = _e1667;
let _e1670 = local_17;
phi_6155_ = _e1670;
}
let _e1565 = phi_6176_;
let _e1567 = phi_6167_;
let _e1569 = phi_6155_;
local_2 = _e1565;
local_3 = _e1567;
local_4 = _e1569;
continue;
} else {
break;
}
continuing {
let _e1604 = local_1;
phi_6095_ = _e1604;
let _e1607 = local_2;
phi_6093_ = _e1607;
phi_6092_ = (_e1161 + 1i);
let _e1611 = local_3;
phi_6165_ = _e1611;
let _e1614 = local_4;
phi_6153_ = _e1614;
}
}
let _e1571 = two;
let _e1574 = two[3u];
let _e1577 = local;
let _e1579 = one;
let _e1582 = one[3u];
param_81 = (mix(mix(_e1577, _e1571.xyz, vec3(_e1574)), _e1579.xyz, vec3(_e1582)) * 1.6f);
let _e1586 = screenOf_f((&param_81));
return mix(_e1586, ((_e1586 * _e1586) * (vec3<f32>(3f, 3f, 3f) - (_e1586 * 2f))), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn jgBall_f(v_1: ptr<function, vec2<f32>>, paint: ptr<function, vec3<f32>>, spin: ptr<function, f32>, sky: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
var n: vec3<f32>;
let _e565 = (*v_1);
let _e566 = (*v_1);
let _e567 = (*v_1);
let _e574 = vec3<f32>(_e565.x, _e565.y, sqrt(max(0f, (1f - dot(_e566, _e567)))));
n = _e574;
let _e575 = (*paint);
let _e576 = (*paint);
let _e578 = (*spin);
let _e580 = (*spin);
let _e591 = (*sky);
let _e593 = n[1u];
let _e597 = jgSunC;
let _e598 = n[1u];
let _e603 = given.uTone;
let _e607 = jgNight;
let _e616 = (*lit);
let _e618 = n[2u];
return mix((mix(_e575, mix(_e576, vec3<f32>(0.95f, 0.9f, 0.8f), vec3<f32>(0.62f, 0.62f, 0.62f)), vec3(smoothstep(-0.05f, 0.05f, (dot(_e574, normalize(vec3<f32>(cos(_e578), sin(_e580), 0.5f))) - 0.25f)))) * ((_e591 * (0.36f + (0.14f * _e593))) + (_e597 * ((vec3<f32>(0.17f, 0.12f, 0.07f) * clamp((0.3f - _e598), 0f, 1f)) + vec3(((smoothstep(-0.15f, 1f, dot(_e574, vec3<f32>(-0.64f, 0.57f, 0.515f))) * (0.74f + (0.2f * _e603))) * (1f + (1.1f * _e607)))))))), vec3<f32>(1f, 0.95f, 0.78f), vec3((_e616 * (0.55f + (0.4f * _e618)))));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e560 = (*n_1);
return fract((sin((_e560 * 127.1f)) * 43758.547f));
}
fn jgWall_f(p_7: ptr<function, vec2<f32>>, u: ptr<function, vec2<f32>>, s: ptr<function, f32>, top: ptr<function, f32>, foot: ptr<function, f32>) -> vec3<f32> {
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var phi_5954_: vec2<f32>;
var phi_5962_: vec3<f32>;
var phi_5956_: f32;
var phi_5959_: vec3<f32>;
var phi_5964_: vec3<f32>;
let _e586 = jgPx;
let _e587 = (*s);
let _e588 = (_e586 / _e587);
let _e590 = (*u)[1u];
let _e591 = (*foot);
let _e593 = (*top);
let _e594 = (*foot);
let _e597 = clamp(((_e590 - _e591) / (_e593 - _e594)), 0f, 1f);
let _e598 = (*u)[1u];
let _e599 = (*foot);
if (_e598 < _e599) {
let _e602 = (*p_7)[0u];
let _e606 = (*p_7)[1u];
phi_5954_ = ((vec2<f32>(1.7f, 13f) * vec2<f32>(_e602, 0.12f)) / vec2(max((-0.315f - _e606), 0.01f)));
} else {
let _e611 = (*u);
phi_5954_ = (_e611 * vec2<f32>(60f, 240f));
}
let _e614 = phi_5954_;
param_82 = _e614;
let _e615 = noise_ff((&param_82));
let _e616 = (*u)[1u];
let _e617 = (*foot);
phi_5962_ = vec3<f32>(0f, 0f, 0f);
if (_e616 < (_e617 + 0.01f)) {
let _e627 = given.uOwn[6i];
let _e632 = (*foot);
let _e633 = (*u)[1u];
let _e635 = max((_e632 - _e633), 0f);
phi_5962_ = (mix(mix(vec3<f32>(0.8f, 0.72f, 0.6f), vec3<f32>(0.93f, 0.865f, 0.755f), vec3(_e615)), (vec3<f32>(0.95f, 0.965f, 0.99f) * (0.93f + (0.08f * _e615))), vec3(max(-(_e627), 0f))) * (1f - (0.38f * exp((_e635 * -70f)))));
}
let _e643 = phi_5962_;
let _e644 = (*u)[1u];
let _e645 = (*foot);
phi_5964_ = _e643;
if (_e644 > (_e645 - 0.01f)) {
let _e648 = (*u);
param_83 = (_e648 * vec2<f32>(22f, 25f));
let _e650 = noise_ff((&param_83));
let _e652 = (*u);
param_84 = ((_e652 * vec2<f32>(47f, 53f)) + vec2<f32>(5f, 5f));
let _e655 = noise_ff((&param_84));
let _e657 = ((0.6f * _e650) + (0.4f * _e655));
let _e658 = (*u);
param_85 = ((_e658 * vec2<f32>(22f, 25f)) + vec2<f32>(-0.12f, 0.12f));
let _e661 = noise_ff((&param_85));
let _e662 = (*u);
param_86 = ((_e662 * vec2<f32>(6f, 10f)) + vec2<f32>(2f, 2f));
let _e665 = noise_ff((&param_86));
let _e673 = given.uOwn[5i];
let _e676 = vec3(clamp(-(_e673), 0f, 1f));
let _e679 = vec3(clamp(_e673, 0f, 1f));
let _e683 = (*u)[0u];
let _e685 = (*u)[0u];
let _e687 = (*u)[1u];
let _e708 = ((0.56f * _e665) + (0.44f * _e657));
let _e717 = (_e657 - 0.5f);
param_87 = 0.285f;
param_88 = 0.3f;
param_89 = (_e597 + (0.03f * _e717));
let _e720 = jgDown_f((&param_87), (&param_88), (&param_89));
let _e738 = given.uTone;
param_90 = 0.006f;
param_91 = 0.02f;
param_92 = _e588;
let _e742 = jgDown_f((&param_90), (&param_91), (&param_92));
let _e749 = (*top);
let _e750 = (*u)[1u];
let _e751 = (_e749 - _e750);
let _e752 = (*u)[0u];
let _e753 = (_e752 * 43.47826f);
let _e755 = (fract(_e753) - 0.5f);
let _e763 = (0.0145f + ((0.0028f * cos((_e752 * 273.18198f))) * clamp((1f - (_e588 * 150f)), 0f, 1f)));
let _e766 = given.uOwn[6i];
let _e768 = max(-(_e766), 0f);
let _e769 = (_e768 > 0f);
phi_5956_ = _e763;
if _e769 {
let _e770 = (*u)[0u];
param_93 = vec2<f32>((_e770 * 9f), 1f);
let _e773 = noise_ff((&param_93));
phi_5956_ = (_e763 + (_e768 * (0.012f + (0.022f * _e773))));
}
let _e779 = phi_5956_;
let _e780 = floor(_e753);
param_94 = (_e780 - (floor((_e780 / 97f)) * 97f));
let _e785 = hash11_f((&param_94));
let _e801 = (mix(vec3<f32>(0.7f, 0.44f, 0.31f), vec3<f32>(0.83f, 0.6f, 0.44f), vec3(_e785)) * mix(0.92f, ((0.66f + (0.5f * sqrt(max(0f, (1f - ((4f * _e755) * _e755)))))) - (0.45f * _e755)), clamp((1f - (_e588 * 90f)), 0f, 1f)));
phi_5959_ = _e801;
if _e769 {
phi_5959_ = mix(_e801, vec3<f32>(0.96f, 0.975f, 1f), vec3(_e768));
}
let _e805 = phi_5959_;
let _e806 = (_e751 - _e779);
param_95 = ((_e806 - 0.016f) - (0.004f * _e717));
param_96 = (0.01f - (0.006f * _e738));
let _e812 = jgIn_f((&param_95), (&param_96));
param_97 = 0f;
param_98 = _e779;
param_99 = _e751;
let _e816 = jgDown_f((&param_97), (&param_98), (&param_99));
param_100 = _e806;
param_101 = (1.5f * _e588);
let _e821 = jgIn_f((&param_100), (&param_101));
let _e824 = (*u)[1u];
let _e825 = (*foot);
let _e829 = (*s);
let _e831 = jgPx;
param_102 = (((_e824 - _e825) - (0.003f * _e717)) * _e829);
param_103 = (1.5f * _e831);
let _e833 = jgIn_f((&param_102), (&param_103));
phi_5964_ = mix(mix(((mix(mix((((mix(vec3<f32>(0.905f, 0.875f, 0.82f), vec3<f32>(0.975f, 0.96f, 0.92f), vec3(_e657)) * (0.985f + (0.03f * _e615))) * mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.78f, 0.55f, 0.4f), _e676), vec3<f32>(0.22f, 0.36f, 0.62f), _e679)) * (1f - (((0.15f * smoothstep(0.4f, 0.75f, _e665)) * smoothstep(0.3f, 1.2f, ((0.5f + (0.5f * sin(((_e683 * 173f) + (4f * sin(((_e685 * 41f) + (_e687 * 5f)))))))) * (0.4f + _e665)))) * smoothstep(0.15f, 1f, _e597)))), vec3<f32>(0.8f, 0.68f, 0.54f), vec3((0.62f * smoothstep(0.66f, 0.68f, ((_e708 + (0.16f * (1f - _e597))) - 0.06f))))), (mix(mix(vec3<f32>(0.43f, 0.52f, 0.6f), vec3<f32>(0.93f, 0.9f, 0.84f), _e676), vec3<f32>(0.9f, 0.83f, 0.72f), _e679) * (0.82f + (0.35f * _e657))), vec3((_e720 * (0.85f - (0.6f * smoothstep(0.5f, 0.64f, _e708)))))) * ((1f + ((((0.9f * (_e650 - _e661)) + (0.12f * (_e615 - 0.5f))) * (0.35f + (0.4f * _e738))) * _e742)) * (0.94f + (0.06f * _e597)))) * (1f - (0.5f * _e812))), (_e805 * (0.8f + (0.3f * _e816))), vec3(_e821)), _e643, vec3(_e833));
}
let _e837 = phi_5964_;
let _e838 = jgSunC;
return (_e837 * _e838);
}
fn jgTree_f(q_1: ptr<function, vec2<f32>>, lean: ptr<function, f32>) -> f32 {
var phi_5942_: f32;
var phi_5939_: f32;
var phi_5938_: f32;
var phi_5937_: f32;
var phi_5936_: f32;
var phi_5935_: i32;
var phi_5945_: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
(*lean) = 0f;
phi_5942_ = 0.37f;
phi_5939_ = 1f;
phi_5938_ = 0.024f;
phi_5937_ = 1f;
phi_5936_ = 1000f;
phi_5935_ = 0i;
loop {
let _e562 = phi_5942_;
let _e564 = phi_5939_;
let _e566 = phi_5938_;
let _e568 = phi_5937_;
let _e570 = phi_5936_;
let _e572 = phi_5935_;
local_18 = _e570;
if (_e572 < 9i) {
let _e574 = (_e572 == 0i);
let _e575 = select(0.235f, 0.27f, _e574);
let _e577 = (*q_1)[1u];
let _e578 = clamp(_e577, 0f, _e575);
let _e579 = (_e578 / _e575);
let _e581 = (*q_1)[0u];
let _e586 = (_e581 - (((0.14f * _e568) * _e579) * (1f - _e579)));
let _e587 = (*q_1)[1u];
let _e588 = (_e587 - _e578);
let _e597 = ((sqrt(((_e586 * _e586) + (_e588 * _e588))) - (_e566 * (1f - (0.26f * _e579)))) * _e564);
phi_5945_ = _e570;
if (_e597 < _e570) {
(*lean) = (_e586 / _e566);
phi_5945_ = _e597;
}
let _e601 = phi_5945_;
let _e604 = (*q_1)[1u];
(*q_1)[1u] = (_e604 - (_e575 * select(0.9f, 1f, _e574)));
let _e606 = (*q_1)[0u];
let _e608 = select(-1f, 1f, (_e606 > 0f));
let _e613 = fract((((_e562 * 3.7f) + (0.21f * _e608)) + 0.13f));
let _e617 = ((_e608 * (0.2f + (0.36f * _e613))) + 0.07f);
let _e618 = (*q_1)[0u];
let _e619 = (*q_1)[1u];
let _e622 = (*q_1)[0u];
let _e624 = (*q_1)[1u];
(*q_1) = (vec2<f32>((_e618 - (_e617 * _e619)), ((_e617 * _e622) + _e624)) / vec2(sqrt((1f + (_e617 * _e617)))));
let _e635 = (0.76f + (0.13f * fract((_e613 * 5.3f))));
let _e636 = (*q_1);
(*q_1) = (_e636 / vec2(_e635));
local_19 = _e613;
local_20 = (_e564 * _e635);
local_21 = (_e566 * 0.8f);
local_22 = _e608;
local_23 = _e601;
continue;
} else {
break;
}
continuing {
let _e646 = local_19;
phi_5942_ = _e646;
let _e649 = local_20;
phi_5939_ = _e649;
let _e652 = local_21;
phi_5938_ = _e652;
let _e655 = local_22;
phi_5937_ = _e655;
let _e658 = local_23;
phi_5936_ = _e658;
phi_5935_ = (_e572 + 1i);
}
}
let _e643 = local_18;
return _e643;
}
fn jgSky_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: i32;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var m_1: vec4<f32>;
var param_126: vec2<f32>;
var d_1: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var phi_5946_: vec3<f32>;
var phi_5949_: vec3<f32>;
var phi_5950_: vec3<f32>;
var phi_5947_: i32;
var phi_5948_: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
let _e605 = (*p_8)[1u];
let _e608 = clamp(((_e605 + 0.24f) * 1.3513514f), 0f, 1f);
param_104 = vec3<f32>(0.43f, 0.6f, 0.69f);
param_105 = vec3<f32>(0.025f, 0.045f, 0.11f);
param_106 = vec3<f32>(0.22f, 0.18f, 0.34f);
let _e609 = jgHour_f((&param_104), (&param_105), (&param_106));
param_107 = vec3<f32>(0.79f, 0.85f, 0.84f);
param_108 = vec3<f32>(0.075f, 0.13f, 0.24f);
param_109 = vec3<f32>(0.7f, 0.35f, 0.35f);
let _e610 = jgHour_f((&param_107), (&param_108), (&param_109));
param_110 = vec3<f32>(1f, 0.87f, 0.735f);
param_111 = vec3<f32>(0.21f, 0.29f, 0.4f);
param_112 = vec3<f32>(0.99f, 0.64f, 0.28f);
let _e611 = jgHour_f((&param_110), (&param_111), (&param_112));
let _e614 = given.uKind[1i];
param_113 = 1i;
let _e617 = jgMore_f((&param_113));
let _e621 = (_e611 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.62f, 0.62f, 0.62f) + (_e614 * 0.7f)), vec3((0.75f * _e617))));
let _e626 = given.uTime;
let _e632 = given.uLow;
let _e637 = mix(_e621, mix(_e610, _e609, vec3(smoothstep(0.3f, 1.1f, _e608))), vec3(smoothstep(-0.1f, ((0.64f + (0.03f * sin((_e626 * 0.23f)))) + (0.12f * _e632)), _e608)));
let _e640 = given.uOwn[6i];
let _e642 = max(-(_e640), 0f);
phi_5946_ = _e637;
if (_e642 > 0f) {
param_114 = vec3<f32>(0.8f, 0.83f, 0.85f);
param_115 = vec3<f32>(0.13f, 0.16f, 0.22f);
param_116 = vec3<f32>(0.8f, 0.66f, 0.66f);
let _e644 = jgHour_f((&param_114), (&param_115), (&param_116));
phi_5946_ = mix(_e637, _e644, vec3((_e642 * (0.85f - (0.3f * _e608)))));
}
let _e651 = phi_5946_;
let _e652 = (*p_8);
let _e653 = (_e652 * 42f);
param_117 = (floor(_e653) + vec2<f32>(7f, 7f));
let _e656 = hash21_f((&param_117));
let _e657 = jgNight;
let _e662 = jgPx;
param_118 = 0.02f;
param_119 = (0.07f + (42f * _e662));
param_120 = length(((fract(_e653) - vec2<f32>(0.3f, 0.3f)) - (vec2<f32>(fract((_e656 * 57f)), fract((_e656 * 91f))) * 0.4f)));
let _e675 = jgDown_f((&param_118), (&param_119), (&param_120));
let _e680 = (*p_8)[0u];
let _e682 = (*p_8)[1u];
let _e686 = given.uTravel;
let _e691 = (*p_8)[1u];
let _e693 = (*p_8)[0u];
let _e696 = vec2<f32>(((((_e680 * 1.1f) + (0.5f * _e682)) + (_e686 * 0.006f)) + (_e626 * 0.0015f)), ((_e691 * 5f) - (0.7f * _e693)));
param_121 = (_e696 * 1.6f);
let _e698 = noise_ff((&param_121));
param_122 = ((_e696 * vec2<f32>(3.6f, 6.5f)) + vec2<f32>(7f, 7f));
let _e702 = noise_ff((&param_122));
let _e704 = ((0.66f * _e698) + (0.34f * _e702));
let _e707 = (smoothstep(0.42f, 0.9f, _e704) * smoothstep(0f, 0.35f, _e608));
param_123 = vec3<f32>(0.97f, 0.95f, 0.9f);
param_124 = vec3<f32>(0.2f, 0.25f, 0.34f);
param_125 = vec3<f32>(0.98f, 0.66f, 0.5f);
let _e708 = jgHour_f((&param_123), (&param_124), (&param_125));
let _e711 = mix((_e651 + vec3(((((_e657 * 0.55f) * smoothstep(0.8f, 1f, _e656)) * _e608) * _e675))), _e708, vec3((_e707 * 0.4f)));
let _e712 = (*p_8)[0u];
let _e715 = (_e704 - 0.5f);
param_126 = vec2<f32>(clamp((((_e712 * 0.5263158f) + 0.5f) + (0.22f * _e715)), 0f, 1f), clamp(((1f - _e608) + (0.3f * _e715)), 0f, 1f));
let _e724 = piece_f((&param_126));
m_1 = _e724;
let _e725 = (*p_8)[0u];
let _e729 = given.uLoop;
let _e730 = (((_e725 * 0.5263158f) + 0.5f) - _e729);
let _e733 = (_e730 - floor((_e730 + 0.5f)));
let _e734 = _e724.xyz;
let _e736 = m_1[3u];
let _e744 = m_1[3u];
let _e749 = given.uEnergy;
let _e763 = mix(_e711, (_e711 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (mix((_e734 / vec3(max(_e736, 0.05f))), vec3<f32>(0.85f, 0.62f, 0.48f), vec3<f32>(0.25f, 0.25f, 0.25f)) * 0.8f))), vec3((0.8f * clamp((((_e744 * (0.4f + (0.7f * _e704))) * (0.4f + (0.5f * _e749))) * (0.8f + (0.5f * exp(((-(_e733) * _e733) * 30f))))), 0f, 1f))));
let _e766 = given.uOwn[7i];
let _e767 = max(_e766, 0f);
phi_5949_ = _e763;
if (_e767 > 0f) {
let _e769 = (*p_8);
let _e772 = given.uOwn[4i];
let _e777 = (_e769 - vec2<f32>(0.1f, (0.02f + (0.16f * max(_e772, 0f)))));
d_1 = _e777;
let _e780 = (0.06f + (0.3f * _e767));
param_127 = ((_e777 * 9f) + vec2<f32>(40f, 40f));
let _e783 = noise_ff((&param_127));
param_128 = ((_e777 * 23f) + vec2<f32>(9f, 9f));
let _e787 = noise_ff((&param_128));
let _e795 = d_1[1u];
param_129 = vec3<f32>(1f, 0.95f, 0.82f);
param_130 = (vec3<f32>(0.86f, 0.87f, 0.84f) * (1f - (0.35f * smoothstep(0.4f, 0.75f, ((_e783 * 0.6f) + (0.4f * _e787))))));
param_131 = mix(vec3<f32>(0.95f, 0.3f, 0.16f), vec3<f32>(1f, 0.62f, 0.26f), vec3(clamp((0.5f + ((_e795 / _e780) * 0.6f)), 0f, 1f)));
let _e802 = jgHour_f((&param_129), (&param_130), (&param_131));
let _e804 = m_1[3u];
let _e810 = m_1[3u];
let _e817 = mix(_e802, (_e802 * (vec3<f32>(0.45f, 0.45f, 0.45f) + ((_e734 * 1.1f) / vec3(max(_e804, 0.05f))))), vec3((0.75f * clamp((_e810 * (0.5f + (0.6f * _e749))), 0f, 1f))));
let _e822 = (length(_e777) - _e780);
let _e823 = max(_e822, 0f);
let _e829 = clamp((_e767 * 4f), 0f, 1f);
let _e833 = given.uPad;
let _e837 = jgPx;
param_132 = _e822;
param_133 = (1.5f * _e837);
let _e839 = jgIn_f((&param_132), (&param_133));
phi_5949_ = mix((_e763 + ((((_e817 * 0.12f) * (1f + (0.6f * _e632))) * exp((_e823 * -7f))) * _e829)), (_e817 * (0.96f + (0.08f * _e833))), vec3(((_e839 * _e829) * (0.94f - (0.3f * _e707)))));
}
let _e847 = phi_5949_;
let _e848 = max(_e640, 0f);
phi_5948_ = _e847;
if (_e848 > 0f) {
phi_5950_ = _e847;
phi_5947_ = 0i;
loop {
let _e851 = phi_5950_;
let _e853 = phi_5947_;
local_25 = _e851;
if (_e853 < 3i) {
let _e855 = f32(_e853);
let _e856 = (*p_8)[0u];
let _e862 = (((_e856 * (1.5f + (0.8f * _e855))) + (11f * _e855)) + 33f);
param_134 = vec2<f32>(_e862, _e855);
let _e867 = noise_ff((&param_134));
param_135 = vec2<f32>((_e862 * 2.3f), (_e855 + 3f));
let _e872 = noise_ff((&param_135));
param_136 = vec2<f32>((_e862 * 9f), _e855);
let _e881 = noise_ff((&param_136));
param_137 = vec3<f32>(0.5f, 0.6f, 0.69f);
param_138 = vec3<f32>(0.08f, 0.12f, 0.21f);
param_139 = vec3<f32>(0.5f, 0.27f, 0.36f);
let _e887 = jgHour_f((&param_137), (&param_138), (&param_139));
let _e891 = (*p_8);
param_140 = ((_e891 * vec2<f32>(23f, 37f)) + vec2((_e855 * 5f)));
let _e896 = noise_ff((&param_140));
let _e906 = (*p_8)[1u];
param_141 = -0.02f;
param_142 = (0.3f - (0.07f * _e855));
param_143 = (_e906 + 0.22f);
let _e908 = jgDown_f((&param_141), (&param_142), (&param_143));
let _e912 = (*p_8)[1u];
let _e914 = jgPx;
param_144 = (_e912 - (-0.3f + ((_e848 * (0.56f - (0.15f * _e855))) * ((((0.55f * _e867) + (0.32f * (1f - abs(((2f * _e872) - 1f))))) + (0.13f * _e881)) + 0.16f))));
param_145 = (1.5f * _e914);
let _e916 = jgIn_f((&param_144), (&param_145));
local_24 = mix(_e851, mix(((_e887 * (1.08f - (0.24f * _e855))) * (0.93f + (0.12f * _e896))), ((_e621 * 0.9f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(((0.75f - (0.2f * _e855)) * _e908))), vec3(_e916));
continue;
} else {
break;
}
continuing {
let _e926 = local_24;
phi_5950_ = _e926;
phi_5947_ = (_e853 + 1i);
}
}
let _e930 = local_25;
phi_5948_ = _e930;
}
let _e921 = phi_5948_;
return _e921;
}
fn jgDay_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_146: vec3<f32>;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var u_1: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var tq: vec2<f32>;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var ch: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: i32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: i32;
var param_178: f32;
var param_179: i32;
var param_180: f32;
var param_181: i32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: vec2<f32>;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec3<f32>;
var param_191: f32;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var o: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: vec3<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var phi_2189_: bool;
var phi_5969_: vec3<f32>;
var phi_5968_: vec3<f32>;
var phi_5970_: f32;
var phi_5966_: i32;
var local_26: f32;
var phi_5973_: vec3<f32>;
var phi_5974_: vec3<f32>;
var phi_5971_: i32;
var phi_6060_: f32;
var local_27: vec3<f32>;
var phi_5979_: vec3<f32>;
var phi_5978_: vec3<f32>;
var phi_5975_: i32;
var phi_2862_: bool;
var phi_2871_: bool;
var phi_6007_: vec3<f32>;
var phi_5981_: i32;
var phi_5982_: i32;
var phi_5983_: f32;
var phi_5984_: f32;
var phi_3095_: bool;
var phi_5985_: f32;
var phi_3150_: bool;
var phi_3151_: bool;
var phi_5986_: f32;
var phi_3180_: bool;
var phi_5989_: vec3<f32>;
var phi_6012_: vec3<f32>;
var phi_5992_: i32;
var phi_6032_: f32;
var phi_5998_: vec3<f32>;
var phi_5995_: f32;
var phi_6014_: f32;
var phi_6013_: vec2<f32>;
var phi_6069_: vec3<f32>;
var phi_6068_: vec3<f32>;
var phi_6067_: vec3<f32>;
var phi_6066_: vec3<f32>;
var local_28: i32;
var phi_6064_: vec3<f32>;
var phi_5980_: vec3<f32>;
var phi_5976_: i32;
var phi_5977_: vec3<f32>;
var local_29: f32;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
var local_33: vec3<f32>;
var local_34: vec3<f32>;
var local_35: vec3<f32>;
var local_36: vec3<f32>;
var local_37: vec3<f32>;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
let _e629 = given.uOwn[3i];
let _e636 = given.uOwn[4i];
let _e642 = given.uOwn[2i];
let _e646 = (((1f + (0.3f * clamp(-(_e629), 0f, 1f))) + (0.17f * clamp(_e636, 0f, 1f))) + (0.2f * clamp(-(_e642), 0f, 1f)));
let _e648 = (*p_9)[1u];
(*p_9)[1u] = (((_e648 + 0.5f) * _e646) - 0.5f);
let _e653 = (*p_9)[0u];
(*p_9)[0u] = (_e653 * _e646);
let _e655 = jgPx;
jgPx = (_e655 * _e646);
jgRake = (0.44f + (0.44f * _e642));
param_146 = vec3<f32>(1.06f, 1.015f, 0.93f);
param_147 = vec3<f32>(0.33f, 0.42f, 0.6f);
param_148 = vec3<f32>(1.13f, 0.8f, 0.6f);
let _e659 = jgHour_f((&param_146), (&param_147), (&param_148));
jgSunC = _e659;
let _e660 = jgRake;
let _e661 = (*p_9)[0u];
let _e664 = max((1f - (_e660 * _e661)), 0.03f);
let _e665 = (*p_9)[0u];
let _e667 = (*p_9)[1u];
let _e670 = vec2<f32>((_e665 / _e664), ((_e667 - -0.315f) / _e664));
u_1 = _e670;
let _e673 = (select(0.075f, 0.2f, (_e636 > 0f)) * _e636);
let _e674 = (0.125f + _e673);
let _e676 = u_1[1u];
let _e679 = jgPx;
param_149 = ((_e676 - _e674) * _e664);
param_150 = (1.5f * _e679);
let _e681 = jgIn_f((&param_149), (&param_150));
param_151 = vec3<f32>(0.8f, 0.8f, 0.76f);
param_152 = vec3<f32>(0.11f, 0.15f, 0.24f);
param_153 = vec3<f32>(0.72f, 0.5f, 0.44f);
let _e682 = jgHour_f((&param_151), (&param_152), (&param_153));
let _e683 = (_e681 < 1f);
phi_5968_ = vec3<f32>(0f, 0f, 0f);
if _e683 {
let _e684 = (*p_9);
param_154 = _e684;
let _e685 = jgSky_f((&param_154));
let _e687 = given.uMic;
let _e689 = u_1[1u];
let _e696 = (*p_9);
let _e700 = jgPx;
param_155 = (length((_e696 - vec2<f32>(-0.27f, 0.335f))) - 0.017f);
param_156 = (_e700 * 1.5f);
let _e702 = jgIn_f((&param_155), (&param_156));
param_157 = (length((_e696 - vec2<f32>(-0.261f, 0.33900002f))) - 0.0185f);
param_158 = 0.012f;
let _e706 = jgIn_f((&param_157), (&param_158));
let _e709 = jgNight;
let _e714 = given.uOwn[7i];
let _e721 = mix((_e685 + ((vec3<f32>(0.16f, 0.1f, 0.04f) * _e687) * exp((-12f * max((_e689 - _e674), 0f))))), vec3<f32>(0.99f, 0.97f, 0.9f), vec3((((_e702 * (1f - _e706)) * mix(0.6f, 1f, _e709)) * (1f - clamp((4f * max(_e714, 0f)), 0f, 1f)))));
let _e724 = given.uOwn[6i];
let _e726 = max(-(_e724), 0f);
let _e729 = (0.46f * (1f + (0.5f * _e726)));
let _e730 = (*p_9);
let _e739 = ((_e730 - vec2<f32>(((0.7f - (0.12f * _e726)) - (1.36f * max(_e724, 0f))), -0.275f)) / vec2(_e729));
tq = _e739;
let _e741 = tq[0u];
let _e743 = (abs(_e741) < 0.75f);
phi_2189_ = _e743;
if _e743 {
let _e745 = tq[1u];
phi_2189_ = (_e745 < 1.25f);
}
let _e748 = phi_2189_;
phi_5969_ = _e721;
if _e748 {
param_159 = _e739;
let _e749 = jgTree_f((&param_159), (&param_160));
let _e750 = param_160;
let _e757 = jgNight;
let _e760 = jgPx;
param_161 = (_e749 * _e729);
param_162 = (1.5f * _e760);
let _e762 = jgIn_f((&param_161), (&param_162));
phi_5969_ = mix(_e721, (mix(vec3<f32>(0.27f, 0.215f, 0.2f), vec3<f32>(0.47f, 0.4f, 0.35f), vec3(clamp((0.5f - (0.5f * _e750)), 0f, 1f))) * mix(1f, 0.3f, _e757)), vec3((_e762 * 0.9f)));
}
let _e767 = phi_5969_;
phi_5968_ = _e767;
}
let _e769 = phi_5968_;
let _e771 = exp2((0.75f * _e629));
let _e773 = exp2((-0.5f * _e629));
let _e776 = given.uOwn[1i];
let _e778 = exp2((0.75f * _e776));
let _e783 = (min(0.02f, (_e673 + 0.024999999f)) + (0.6f * max(_e673, 0f)));
let _e786 = given.uTime;
let _e788 = (_e786 * 0.94736844f);
let _e789 = fract(_e788);
phi_5970_ = 0f;
phi_5966_ = 0i;
loop {
let _e793 = phi_5970_;
let _e795 = phi_5966_;
local_26 = _e793;
if (_e795 < 2i) {
let _e798 = (floor((2.7f - _e789)) + f32(_e795));
let _e799 = (_e789 + _e798);
let _e800 = (_e799 * 0.18518518f);
let _e802 = (floor(_e788) - _e798);
let _e809 = jgRake;
let _e827 = (_e670 - vec2<f32>(((0.53f / (1f - (_e809 * 0.53f))) + (((select(-1f, 1f, ((_e802 - (floor((_e802 / 2f)) * 2f)) < 0.5f)) * 0.19f) * _e771) * (0.5f - (_e799 * 0.27777776f)))), (_e783 + (((_e773 * 3.8013299f) * _e800) * (1f - _e800)))));
param_163 = 0.2f;
param_164 = 0.8f;
param_165 = (abs((_e800 - 0.5f)) * 5.4f);
let _e831 = jgDown_f((&param_163), (&param_164), (&param_165));
let _e832 = dot(_e827, _e827);
let _e837 = length(_e827);
local_29 = (_e793 + (_e831 * ((0.85f * exp((_e832 * -260f))) + (0.5f * exp((_e837 * -6.5f))))));
continue;
} else {
break;
}
continuing {
let _e1508 = local_29;
phi_5970_ = _e1508;
phi_5966_ = (_e795 + 1i);
}
}
let _e847 = given.uHits;
let _e848 = (1f - _e681);
let _e851 = local_26;
let _e855 = mix(_e769, vec3<f32>(1f, 0.85f, 0.5f), vec3(((_e847 * _e848) * clamp(_e851, 0f, 1f))));
let _e857 = given.uKeys;
phi_5973_ = _e855;
if (_e857 > 0.003f) {
let _e863 = u_1[0u];
let _e864 = jgRake;
let _e868 = (_e863 - (0.27f / (1f - (_e864 * 0.27f))));
let _e875 = vec2((_e771 * 0.22500001f));
let _e876 = ((vec2((_e771 * 0.075f)) + vec2<f32>(-(_e868), _e868)) / _e875);
let _e877 = (_e773 * 3.0431697f);
let _e881 = (((vec2<f32>(1f, 1f) - (_e876 * 2f)) * _e877) / _e875);
let _e882 = u_1[1u];
ch = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.002f, 0.002f), vec2<f32>(0.0055f, 0.0055f), (abs((vec2((_e882 - _e783)) - ((_e876 * _e877) * (vec2<f32>(1f, 1f) - _e876)))) / sqrt((vec2<f32>(1f, 1f) + (_e881 * _e881)))))) * (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.16f, 0.16f), vec2<f32>(0.36f, 0.36f), abs((_e876 - vec2<f32>(0.5f, 0.5f))))));
let _e904 = ch[0u];
let _e906 = ch[1u];
let _e909 = (*p_9);
param_166 = floor((_e909 * 300f));
let _e912 = hash21_f((&param_166));
phi_5973_ = mix(_e855, vec3<f32>(1f, 0.99f, 0.95f), vec3(((clamp((_e857 * 1.5f), 0f, 1f) * max(_e904, _e906)) * (0.45f + (0.55f * _e912)))));
}
let _e919 = phi_5973_;
phi_5979_ = _e919;
if (_e681 > 0f) {
let _e921 = (*p_9);
param_167 = _e921;
param_168 = _e670;
param_169 = _e664;
param_170 = _e674;
param_171 = -0.085f;
let _e922 = jgWall_f((&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
let _e924 = u_1[0u];
let _e927 = given.uLoop;
let _e932 = u_1[1u];
let _e935 = u_1[1u];
let _e939 = smoothstep(-0.012f, 0.012f, (((_e924 + 0.6f) + (0.03f * cos((6.2831855f * _e927)))) - (select(2.4f, 0.9f, (_e932 > -0.085f)) * (_e935 - -0.085f))));
let _e942 = (_e922 * mix(vec3<f32>(0.56f, 0.64f, 0.76f), vec3<f32>(1f, 1f, 1f), vec3(_e939)));
let _e943 = (*p_9)[0u];
let _e945 = given.uCue;
let _e948 = (_e943 - mix(-1.2f, 1.2f, (1f - _e945)));
let _e950 = jgNight;
let _e960 = u_1[1u];
let _e970 = u_1[0u];
let _e971 = jgRake;
let _e977 = (_e786 * 0.29787233f);
phi_5974_ = (_e942 + (((((vec3<f32>(1f, 0.72f, 0.34f) * (0.3f - (0.12f * _e950))) * smoothstep(0f, 0.3f, _e945)) * exp(((_e948 * -2.6f) * (_e948 * 2.6f)))) * smoothstep(-0.135f, 0.015000001f, _e960)) * (vec3<f32>(1f, 1f, 1f) - (_e942 * 0.5f))));
phi_5971_ = 0i;
loop {
let _e979 = phi_5974_;
let _e981 = phi_5971_;
local_27 = _e979;
if (_e981 < 3i) {
let _e984 = f32(_e981);
let _e986 = ((fract(_e977) + _e984) * 0.71428573f);
let _e988 = (floor(_e977) - _e984);
if ((_e988 - (floor((_e988 / 2f)) * 2f)) < 0.5f) {
phi_6060_ = (0.15f * _e771);
} else {
phi_6060_ = (_e771 * -0.15f);
}
let _e996 = phi_6060_;
let _e1001 = u_1[1u];
param_172 = 0i;
let _e1010 = jgMore_f((&param_172));
param_173 = (_e986 - 1f);
param_174 = 0.02f;
let _e1023 = jgIn_f((&param_173), (&param_174));
let _e1025 = u_1[1u];
param_175 = ((-0.085f - _e1025) * _e664);
let _e1028 = jgPx;
param_176 = _e1028;
let _e1029 = jgIn_f((&param_175), (&param_176));
local_30 = (_e979 * (1f - (((((0.4f * smoothstep(0f, 1f, (((_e1010 * 5.2f) * _e778) - ((_e988 - (floor((_e988 / 3f)) * 3f)) * 0.9f)))) * _e939) * _e1023) * _e1029) * (1f - smoothstep(0.6f, 1.35f, ((length(((vec2<f32>(((_e970 - (-0.73f / (1f - (_e971 * -0.73f)))) - mix((0.5f * _e996), -(_e996), _e986)), ((_e1001 + 0.24f) - (((_e773 * 2.5845299f) * _e986) * (1f - _e986)))) - vec2<f32>(0.075f, -0.06f)) * vec2<f32>(1.1f, 1f))) * _e778) * 25f))))));
continue;
} else {
break;
}
continuing {
let _e1514 = local_30;
phi_5974_ = _e1514;
phi_5971_ = (_e981 + 1i);
}
}
let _e1043 = local_27;
phi_5979_ = mix(_e919, _e1043, vec3(_e681));
}
let _e1046 = phi_5979_;
phi_5978_ = _e1046;
phi_5975_ = 1i;
loop {
let _e1048 = phi_5978_;
let _e1050 = phi_5975_;
local_36 = _e1048;
local_38 = _e1048;
if (_e1050 <= 5i) {
let _e1053 = select(_e1050, 0i, (_e1050 == 5i));
let _e1054 = jgRake;
let _e1056 = table_4[_e1053];
let _e1058 = (1f - (_e1054 * _e1056));
let _e1060 = table_4[_e1053];
let _e1061 = (_e1060 / _e1058);
let _e1063 = u_1[0u];
let _e1064 = (_e1063 - _e1061);
let _e1066 = table_5[_e1053];
let _e1067 = (_e1066 * _e771);
let _e1069 = table_6[_e1053];
let _e1070 = (_e1069 / _e778);
let _e1072 = table_7[_e1053];
let _e1074 = (((0.02925f * _e773) * _e1072) * _e1072);
let _e1075 = u_1[1u];
let _e1076 = (_e1053 == 0i);
let _e1078 = (_e1075 - select(_e783, -0.24f, _e1076));
let _e1080 = table_8[_e1053];
let _e1081 = (_e1080 - 1.6f);
let _e1082 = (1f / _e1081);
let _e1084 = ((_e786 / _e1072) / _e1082);
let _e1086 = fract(_e1084);
param_177 = _e1053;
let _e1087 = jgMore_f((&param_177));
let _e1096 = min(0.27f, (0.04f + (1.6f / _e1081)));
let _e1097 = (1f / _e1058);
let _e1100 = jgRake;
let _e1102 = (_e1070 * ((1.35f * max(1f, _e1097)) + _e1100));
let _e1106 = jgPx;
let _e1108 = (((_e1070 * 0.32999998f) / _e1058) + (2f * _e1106));
let _e1109 = (_e1076 || _e683);
phi_2862_ = _e1109;
if _e1109 {
phi_2862_ = (abs(_e1064) < ((_e1067 + (_e1070 * 3.5f)) + select(0f, 0.1f, _e1076)));
}
let _e1117 = phi_2862_;
phi_2871_ = _e1117;
if _e1117 {
phi_2871_ = (_e1078 < (_e1074 + (_e1070 * 3.5f)));
}
let _e1122 = phi_2871_;
phi_6064_ = _e1048;
if _e1122 {
let _e1128 = (0.5f * sqrt(max((1f - ((_e1078 - _e1102) / _e1074)), 0f)));
let _e1135 = (0.5f * sqrt(max((1f - ((_e1078 + _e1102) / _e1074)), 0f)));
let _e1144 = i32(min(floor(((((_e1128 + 0.5f) + _e1096) / _e1082) - _e1086)), (_e1080 - 1f)));
let _e1154 = i32(ceil((((_e1135 + 0.5f) / _e1082) - _e1086)));
phi_6007_ = _e1048;
phi_5981_ = i32(max(ceil((((0.5f - _e1128) / _e1082) - _e1086)), 0f));
loop {
let _e1161 = phi_6007_;
let _e1163 = phi_5981_;
local_35 = _e1161;
if (_e1163 <= _e1144) {
phi_5982_ = _e1163;
if ((_e1163 > i32(floor(((((0.5f - _e1135) + _e1096) / _e1082) - _e1086)))) && (_e1163 < _e1154)) {
phi_5982_ = _e1154;
}
let _e1169 = phi_5982_;
local_28 = _e1169;
if (_e1169 > _e1144) {
break;
}
let _e1171 = f32(_e1169);
let _e1172 = (floor(_e1084) - _e1171);
let _e1174 = ((_e1086 + _e1171) * _e1082);
if ((_e1172 - (floor((_e1172 / 2f)) * 2f)) < 0.5f) {
phi_5983_ = _e1067;
} else {
phi_5983_ = -(_e1067);
}
let _e1182 = phi_5983_;
let _e1183 = (select(-1f, 1f, ((_e1080 - (floor((_e1080 / 2f)) * 2f)) < 0.5f)) > 0f);
let _e1185 = (_e1182 * select(0.5f, 0.25f, _e1183));
let _e1187 = (_e1182 * select(-1f, 1.3f, _e1183));
let _e1189 = max((_e1174 - _e1096), 0f);
let _e1190 = mix(_e1185, _e1187, _e1189);
let _e1191 = mix(_e1185, _e1187, _e1174);
phi_6066_ = _e1161;
if (abs((_e1064 - (0.5f * (_e1190 + _e1191)))) < ((0.5f * abs((_e1191 - _e1190))) + _e1102)) {
let _e1201 = (4f * _e1074);
let _e1204 = ((_e1201 * _e1189) * (1f - _e1189));
let _e1207 = ((_e1201 * _e1174) * (1f - _e1174));
let _e1211 = (_e1172 - (floor((_e1172 / _e1080)) * _e1080));
let _e1219 = ((max(abs((_e1064 - _e1191)), abs((_e1078 - _e1207))) < _e1102) && (_e1174 < 1f));
let _e1222 = (_e1078 > (min(_e1204, _e1207) - _e1108));
phi_3095_ = _e1222;
if _e1222 {
if ((_e1189 < 0.5f) && (_e1174 > 0.5f)) {
phi_5984_ = _e1074;
} else {
phi_5984_ = max(_e1204, _e1207);
}
let _e1228 = phi_5984_;
phi_3095_ = (_e1078 < (_e1228 + _e1108));
}
let _e1232 = phi_3095_;
phi_6067_ = _e1161;
if (_e1219 || _e1232) {
if (_e1053 == 4i) {
phi_5985_ = ((1f - smoothstep(0.45f, 1.1f, (abs((_e1174 - 0.5f)) * _e1080))) * _e847);
} else {
phi_5985_ = 0f;
}
let _e1242 = phi_5985_;
let _e1253 = ((_e1053 >= 3i) && (_e1211 < 0.5f));
phi_3151_ = _e1253;
if !(_e1253) {
let _e1255 = (_e1053 == 3i);
phi_3150_ = _e1255;
if _e1255 {
phi_3150_ = (abs((_e1211 - 3f)) < 0.5f);
}
let _e1260 = phi_3150_;
phi_3151_ = _e1260;
}
let _e1262 = phi_3151_;
phi_5986_ = max(_e1242, smoothstep(0f, 1f, ((((_e1087 * (_e1080 + 1.5f)) * _e778) * 1.15f) - (_e1211 * 0.9f))));
if _e1262 {
phi_5986_ = 1f;
}
let _e1264 = phi_5986_;
param_178 = ((_e1211 + 0.5f) / _e1080);
let _e1272 = band_f((&param_178));
let _e1275 = (((_e1070 * (0.55f + (0.45f * _e1264))) * smoothstep(0f, 0.25f, _e1264)) * (0.86f + (0.4f * _e1272)));
let _e1276 = (_e1053 == 3i);
phi_3180_ = _e1276;
if _e1276 {
phi_3180_ = ((_e1211 - (floor((_e1211 / 3f)) * 3f)) < 0.5f);
}
let _e1283 = phi_3180_;
if (_e1283 && (_e1211 < 5f)) {
param_179 = 3i;
param_180 = 0f;
let _e1286 = jgPaint_f((&param_179), (&param_180));
phi_5989_ = mix(_e1286, vec3<f32>(0.8f, 0.2f, 0.11f), vec3<f32>(0.85f, 0.85f, 0.85f));
} else {
param_181 = _e1053;
param_182 = _e1211;
let _e1288 = jgPaint_f((&param_181), (&param_182));
phi_5989_ = _e1288;
}
let _e1290 = phi_5989_;
let _e1291 = (_e1264 > 0.01f);
phi_5998_ = _e1161;
if (_e1232 && _e1291) {
let _e1293 = (_e1096 * 0.14285715f);
let _e1295 = (_e1187 - _e1185);
let _e1298 = ((_e1174 - ((_e1064 - _e1185) / _e1295)) / _e1293);
let _e1302 = (0.5f + (_e1108 / (abs(_e1295) * _e1293)));
phi_6012_ = _e1161;
phi_5992_ = i32(clamp(ceil((_e1298 + _e1302)), 0f, 7f));
loop {
let _e1312 = phi_6012_;
let _e1314 = phi_5992_;
local_34 = _e1312;
if (_e1314 >= i32(clamp(floor((_e1298 - _e1302)), 1f, 8f))) {
let _e1316 = f32(_e1314);
let _e1318 = (_e1174 - (_e1316 * _e1293));
let _e1319 = mix(_e1185, _e1187, _e1318);
let _e1320 = jgRake;
let _e1323 = max((_e1097 + (_e1320 * _e1319)), 0.05f);
let _e1324 = (*p_9);
let _e1330 = u_1[1u];
let _e1341 = jgPx;
param_183 = (length(((_e1324 - (vec2<f32>((_e1061 + _e1319), ((((_e1201 * _e1318) * (1f - _e1318)) - _e1078) + _e1330)) / vec2(_e1323))) - vec2<f32>(0f, -0.315f))) - ((_e1275 * 0.22f) / _e1323));
param_184 = (1.5f * _e1341);
let _e1343 = jgIn_f((&param_183), (&param_184));
if _e1076 {
phi_6032_ = 1f;
} else {
phi_6032_ = _e848;
}
let _e1345 = phi_6032_;
local_33 = mix(_e1312, mix((_e1290 * 0.8f), _e682, vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((((((_e1343 * _e1345) * step(0f, _e1318)) * step(_e1318, 1f)) * _e1264) * (0.85f - (0.09f * _e1316)))));
continue;
} else {
break;
}
continuing {
let _e1541 = local_33;
phi_6012_ = _e1541;
phi_5992_ = (_e1314 - 1i);
}
}
let _e1546 = local_34;
phi_5998_ = _e1546;
}
let _e1361 = phi_5998_;
phi_6068_ = _e1361;
if (_e1219 && _e1291) {
let _e1363 = jgRake;
let _e1366 = max((_e1097 + (_e1363 * _e1191)), 0.05f);
let _e1368 = max((_e1275 / _e1366), 0.0001f);
if _e1076 {
phi_5995_ = 1f;
} else {
phi_5995_ = _e848;
}
let _e1370 = phi_5995_;
let _e1371 = (*p_9);
let _e1374 = u_1[1u];
let _e1380 = ((_e1371 - (vec2<f32>((_e1061 + _e1191), ((_e1207 - _e1078) + _e1374)) / vec2(_e1366))) - vec2<f32>(0f, -0.315f));
let _e1381 = length(_e1380);
let _e1384 = given.uOwn[7i];
let _e1386 = max(-(_e1384), 0f);
phi_6014_ = _e1370;
phi_6013_ = _e1380;
if (_e1386 > 0f) {
let _e1391 = jgPx;
param_185 = (_e1381 - ((0.7f * _e1386) * _e1368));
param_186 = (1.5f * _e1391);
let _e1393 = jgIn_f((&param_185), (&param_186));
param_187 = (_e1380 / vec2(_e1368));
param_188 = (_e1381 / _e1368);
let _e1402 = jgRound_f((&param_187), (&param_188));
phi_6014_ = (_e1370 * (1f - (_e1393 * clamp((_e1386 * 3f), 0f, 1f))));
phi_6013_ = (_e1402 * _e1368);
}
let _e1405 = phi_6014_;
let _e1407 = phi_6013_;
let _e1408 = jgPx;
phi_6069_ = _e1361;
if (_e1381 < (_e1368 + (2f * _e1408))) {
param_189 = (_e1407 / vec2(_e1368));
param_190 = _e1290;
param_191 = (((0.23f * _e786) + (_e1211 * 1.9f)) + f32(_e1053));
param_192 = _e682;
param_193 = _e1242;
let _e1419 = jgBall_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193));
let _e1421 = jgPx;
param_194 = (_e1381 - _e1368);
param_195 = (1.5f * _e1421);
let _e1423 = jgIn_f((&param_194), (&param_195));
phi_6069_ = mix(_e1361, _e1419, vec3((_e1423 * _e1405)));
}
let _e1428 = phi_6069_;
phi_6068_ = _e1428;
}
let _e1430 = phi_6068_;
phi_6067_ = _e1430;
}
let _e1432 = phi_6067_;
phi_6066_ = _e1432;
}
let _e1434 = phi_6066_;
local_32 = _e1434;
continue;
} else {
break;
}
continuing {
let _e1436 = local_28;
let _e1527 = local_32;
phi_6007_ = _e1527;
phi_5981_ = (_e1436 + 1i);
}
}
let _e1557 = local_35;
phi_6064_ = _e1557;
}
let _e1439 = phi_6064_;
local_31 = _e1439;
continue;
} else {
break;
}
continuing {
let _e1521 = local_31;
phi_5978_ = _e1521;
phi_5975_ = (_e1050 + 1i);
}
}
let _e1443 = given.uOwn[6i];
let _e1445 = max(-(_e1443), 0f);
let _e1566 = local_38;
phi_5977_ = _e1566;
if (_e1445 > 0f) {
let _e1560 = local_36;
phi_5980_ = _e1560;
phi_5976_ = 0i;
loop {
let _e1448 = phi_5980_;
let _e1450 = phi_5976_;
local_39 = _e1448;
if (_e1450 < 3i) {
let _e1452 = f32(_e1450);
let _e1454 = (30f - (7.5f * _e1452));
let _e1455 = (*p_9);
let _e1461 = (*p_9)[1u];
let _e1474 = ((_e1455 * _e1454) + vec2<f32>(((0.8f * sin(((_e786 * 0.11f) + _e1452))) + (0.3f * sin(((_e1461 * 5f) + (_e786 * 0.2f))))), ((_e786 * (0.35f + (0.1f * _e1452))) + (13f * _e1452))));
let _e1475 = floor(_e1474);
param_196 = (_e1475 + vec2<f32>(31f, 31f));
let _e1477 = hash22_f((&param_196));
o = _e1477;
param_197 = vec3<f32>(1f, 1f, 1f);
param_198 = vec3<f32>(0.62f, 0.7f, 0.82f);
param_199 = vec3<f32>(1f, 0.9f, 0.86f);
let _e1478 = jgHour_f((&param_197), (&param_198), (&param_199));
let _e1483 = o[0u];
let _e1486 = jgPx;
param_200 = 0.03f;
param_201 = (0.08f + (_e1454 * _e1486));
param_202 = length((((_e1474 - _e1475) - vec2<f32>(0.2f, 0.2f)) - (fract((_e1477 * 7.3f)) * 0.6f)));
let _e1496 = jgDown_f((&param_200), (&param_201), (&param_202));
local_37 = mix(_e1448, _e1478, vec3((((_e1445 * (0.5f + (0.2f * _e1452))) * step(0.66f, _e1483)) * _e1496)));
continue;
} else {
break;
}
continuing {
let _e1562 = local_37;
phi_5980_ = _e1562;
phi_5976_ = (_e1450 + 1i);
}
}
let _e1568 = local_39;
phi_5977_ = _e1568;
}
let _e1502 = phi_5977_;
return _e1502;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var phi_6232_: vec3<f32>;
var phi_6231_: vec3<f32>;
let _e564 = given.uRes[1u];
jgPx = (1f / _e564);
let _e568 = given.uOwn[0i];
jgNight = clamp(-(_e568), 0f, 1f);
let _e571 = jgNight;
let _e573 = jgNight;
jgNight = (_e573 * (2f - _e571));
jgDusk = clamp(_e568, 0f, 1f);
let _e577 = given.uVar;
phi_6232_ = vec3<f32>(0f, 0f, 0f);
if (_e577 < 0.5f) {
let _e579 = (*p_10);
param_203 = _e579;
let _e580 = jgDay_f((&param_203));
phi_6232_ = _e580;
}
let _e582 = phi_6232_;
phi_6231_ = _e582;
if (_e577 >= 0.5f) {
let _e584 = (*p_10);
param_204 = _e584;
let _e585 = jgShaft_f((&param_204));
phi_6231_ = _e585;
}
let _e587 = phi_6231_;
return _e587;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e560 = (*a_1);
let _e561 = cos(_e560);
let _e562 = (*a_1);
let _e563 = sin(_e562);
return mat2x2<f32>(vec2<f32>(_e561, -(_e563)), vec2<f32>(_e563, _e561));
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_205: f32;
var phi_6233_: f32;
let _e563 = given.uStand[0u];
param_205 = _e563;
let _e564 = rot_f((&param_205));
let _e565 = (*p_11);
(*p_11) = (_e564 * _e565);
let _e569 = given.uBend[0u];
if (_e569 > 1.5f) {
let _e571 = (6.2831855f / _e569);
let _e572 = (*p_11);
let _e573 = length(_e572);
if (_e573 > 0.00001f) {
let _e576 = (*p_11)[1u];
let _e578 = (*p_11)[0u];
phi_6233_ = atan2(_e576, _e578);
} else {
phi_6233_ = 0f;
}
let _e581 = phi_6233_;
let _e588 = abs(((_e581 - (floor((_e581 / _e571)) * _e571)) - (3.1415927f / _e569)));
(*p_11) = (vec2<f32>(cos(_e588), sin(_e588)) * _e573);
}
let _e595 = given.uBend[1u];
let _e597 = (*p_11);
let _e598 = (*p_11);
let _e603 = (*p_11);
(*p_11) = (_e603 * max(0.2f, (1f + ((0.55f * _e595) * dot(_e597, _e598)))));
let _e607 = given.uBend[2u];
let _e610 = (*p_11)[1u];
let _e613 = given.uTime;
let _e617 = (*p_11)[1u];
let _e625 = (*p_11)[0u];
let _e630 = (*p_11)[0u];
let _e639 = (*p_11);
(*p_11) = (_e639 + (vec2<f32>((sin(((_e610 * 9f) + (_e613 * 0.53f))) + (0.6f * sin(((_e617 * 21f) - (_e613 * 0.71f))))), (sin(((_e625 * 8f) - (_e613 * 0.47f))) + (0.6f * sin(((_e630 * 19f) + (_e613 * 0.67f)))))) * (0.02f * _e607)));
let _e641 = (*p_11);
let _e644 = given.uStand[3u];
let _e648 = given.uStand;
return ((_e641 / vec2(_e644)) + _e648.yz);
}
fn main_1() {
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec3<f32>;
var param_209: vec2<f32>;
var param_210: vec3<f32>;
var param_211: f32;
var param_212: vec3<f32>;
var param_213: vec2<f32>;
var phi_5929_: vec2<f32>;
var phi_5930_: vec3<f32>;
let _e568 = gl_FragCoord_1[0u];
let _e571 = given.uRes[1u];
let _e573 = gl_FragCoord_1[1u];
let _e575 = gl_FragCoord_1;
let _e580 = vec4<f32>(_e568, (_e571 - _e573), _e575.z, _e575.w).xy;
let _e582 = given.uRes;
let _e586 = ((_e580 - (_e582 * 0.5f)) / vec2(_e571));
let _e588 = given.uSize;
let _e591 = (_e586 / vec2((0.5f + _e588)));
let _e593 = given.uWorld;
let _e594 = (_e593 > 0.5f);
phi_5929_ = _e591;
if _e594 {
param_206 = _e591;
let _e595 = worldStand_f((&param_206));
phi_5929_ = _e595;
}
let _e597 = phi_5929_;
param_207 = _e597;
let _e598 = render_f((&param_207));
let _e599 = max(_e598, vec3<f32>(0f, 0f, 0f));
phi_5930_ = _e599;
if _e594 {
param_208 = _e599;
param_209 = _e586;
let _e600 = worldColour_f((&param_208), (&param_209));
phi_5930_ = _e600;
}
let _e602 = phi_5930_;
param_210 = _e602;
let _e604 = given.uHue;
param_211 = _e604;
let _e605 = hueShift_f((&param_210), (&param_211));
param_212 = _e605;
let _e606 = grade_f((&param_212));
let _e608 = given.uTime;
param_213 = (_e580 + vec2((fract(_e608) * 91.7f)));
let _e613 = hash21_f((&param_213));
let _e618 = clamp((_e606 + vec3(((_e613 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e618.x, _e618.y, _e618.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
