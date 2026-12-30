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
var<private> bsNi: f32;
var<private> bsDay: f32;
var<private> bsQ: vec2<f32>;
var<private> bsW: f32;
var<private> bsG: vec2<f32>;
var<private> bsFat: f32;
var<private> bsMore: f32;
var<private> bsHair: f32;
var<private> bsSd: f32;
var<private> bsPx: f32;
var<private> bsN: i32;
var<private> bsFull: bool;
var<private> bsD: array<vec4<f32>, 3>;
var<private> bsX: array<vec4<f32>, 3>;
var<private> bsA: array<f32, 3>;
var<private> bsTall: f32;
var<private> bsBr: f32;
var<private> bsUp: f32;
var<private> bsSun: vec3<f32>;
var<private> bsStorm: f32;
var<private> bsWin: f32;
var<private> bsArmF: f32;
var<private> bsAut: f32;
var<private> bsFog: f32;
var<private> bsAlong: f32;
var<private> bsFl: mat2x2<f32>;
var<private> bsFm: mat2x2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e571 = (*p);
(*p) = fract((_e571 * vec2<f32>(105.354f, 406.228f)));
let _e574 = (*p);
let _e575 = (*p);
let _e578 = (*p);
(*p) = (_e578 + vec2(dot(_e574, (_e575 + vec2<f32>(47.04f, 47.04f)))));
let _e582 = (*p)[0u];
let _e584 = (*p)[1u];
return fract((_e582 * _e584));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e571 = (*c);
let _e579 = (*c)[2u];
let _e583 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e571.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e583)) * _e579);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e573 = (*c_1);
let _e578 = (*c_1);
let _e584 = (*c_1)[2u];
let _e586 = (*c_1)[1u];
let _e589 = mix(vec4<f32>(_e573.z, _e573.y, -1f, 0.6666667f), vec4<f32>(_e578.y, _e578.z, 0f, -0.33333334f), vec4(step(_e584, _e586)));
q = _e589;
let _e592 = (*c_1)[0u];
let _e597 = (*c_1)[0u];
let _e602 = q[0u];
let _e603 = (*c_1)[0u];
r = mix(vec4<f32>(_e589.x, _e589.y, _e589.w, _e592), vec4<f32>(_e597, _e589.y, _e589.z, _e589.x), vec4(step(_e602, _e603)));
let _e608 = r[0u];
let _e610 = r[3u];
let _e612 = r[1u];
let _e614 = (_e608 - min(_e610, _e612));
let _e616 = r[2u];
let _e617 = r[3u];
let _e618 = r[1u];
let _e625 = r[0u];
let _e628 = r[0u];
return vec3<f32>(abs((_e616 + ((_e617 - _e618) / ((6f * _e614) + 0.000001f)))), (_e614 / (_e625 + 0.000001f)), _e628);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6911_: bool;
let _e575 = given.uCalm;
let _e576 = (_e575 <= 0f);
phi_6911_ = _e576;
if _e576 {
let _e578 = given.uPull;
phi_6911_ = (_e578 <= 0f);
}
let _e581 = phi_6911_;
if _e581 {
let _e582 = (*c_2);
return _e582;
}
let _e583 = (*c_2);
param = _e583;
let _e584 = gradeToHsv_f((&param));
h = _e584;
let _e586 = given.uArcMid;
let _e588 = given.uArcWide;
let _e590 = h[0u];
let _e598 = h[1u];
let _e601 = h[2u];
param_1 = vec3<f32>(fract((_e586 + (_e588 * sin((6.2831855f * (_e590 - 0.32f)))))), (_e598 * 0.9f), _e601);
let _e603 = gradeToRgb_f((&param_1));
let _e604 = (*c_2);
let _e606 = given.uPull;
(*c_2) = mix(_e604, _e603, vec3(_e606));
let _e609 = (*c_2);
let _e611 = (*c_2);
(*c_2) = mix(_e611, vec3(dot(_e609, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e575));
let _e615 = min(_e575, 0.5f);
let _e616 = (*c_2);
return ((_e616 * (1f - (0.2f * _e615))) + vec3((0.024f * _e615)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e572 = (*turn);
let _e573 = (_e572 * 6.2831855f);
let _e574 = cos(_e573);
let _e575 = (*c_3);
let _e577 = (*c_3);
let _e582 = (*c_3);
return (((_e575 * _e574) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e577) * sin(_e573))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e582)) * (1f - _e574)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e571 = (*c_4);
return dot(_e571, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7522_: f32;
var phi_7523_: vec3<f32>;
var phi_7524_: f32;
let _e575 = (*c_5);
let _e579 = given.uTouch[0u];
(*c_5) = (min(_e575, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e579)));
let _e583 = (*c_5);
let _e586 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e583, vec3((1f + (select(1.1f, 0.7f, (_e586 < 0f)) * _e586)))), vec3<f32>(0f, 0f, 0f));
let _e594 = (*c_5);
param_2 = _e594;
let _e595 = worldLight_f((&param_2));
let _e598 = given.uTouch[3u];
phi_7522_ = _e595;
if (_e598 > 0f) {
let _e600 = (*c_5);
(*c_5) = max((_e600 + vec3((_e598 * (1f - (2f * min(_e595, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e608 = (*c_5);
param_3 = _e608;
let _e609 = worldLight_f((&param_3));
phi_7522_ = _e609;
}
let _e611 = phi_7522_;
let _e613 = given.uToned;
if (_e613 > 0f) {
let _e615 = clamp(_e611, 0f, 1f);
if (_e615 < 0.5f) {
let _e619 = given.uTones[0i];
let _e622 = given.uTones[1i];
phi_7523_ = mix(_e619, _e622, vec3(smoothstep(0f, 0.5f, _e615)));
} else {
let _e628 = given.uTones[1i];
let _e631 = given.uTones[2i];
phi_7523_ = mix(_e628, _e631, vec3(smoothstep(0.5f, 1f, _e615)));
}
let _e636 = phi_7523_;
let _e637 = (*c_5);
(*c_5) = mix(_e637, _e636, vec3(_e613));
}
let _e640 = (*c_5);
param_4 = _e640;
let _e641 = worldLight_f((&param_4));
let _e643 = (*c_5);
let _e646 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e641), _e643, vec3((1f + (select(1.2f, 1f, (_e646 < 0f)) * _e646)))), vec3<f32>(0f, 0f, 0f));
let _e656 = given.uMist[3u];
if (_e656 > 0f) {
let _e659 = (*p_1)[1u];
let _e661 = clamp((0.5f + _e659), 0f, 1f);
let _e663 = given.uMistFrom;
if (_e663 < 0f) {
phi_7524_ = mix(1f, (1f - _e661), -(_e663));
} else {
phi_7524_ = mix(1f, _e661, _e663);
}
let _e670 = phi_7524_;
let _e671 = (*c_5);
let _e673 = given.uMist;
(*c_5) = mix(_e671, _e673.xyz, vec3(clamp((_e656 * mix(1f, (1.4f * _e670), abs(_e663))), 0f, 1f)));
}
let _e682 = (*c_5);
let _e684 = given.uEdge;
let _e685 = (*p_1);
return (_e682 * (1f - (_e684 * smoothstep(0.3f, 1.05f, length((_e685 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e571 = (*light);
(*light) = max(_e571, vec3<f32>(0f, 0f, 0f));
let _e573 = (*light);
let _e574 = (*light);
let _e578 = (*light);
(*light) = ((_e573 * (vec3<f32>(1f, 1f, 1f) + (_e574 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e578));
let _e581 = (*light);
return pow(_e581, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bsGroundDye_f() -> vec3<f32> {
let _e572 = given.uKind[1i];
return mix(vec3<f32>(0.5f, 0.3f, 0.15f), ((_e572 * _e572) * 0.8f), vec3<f32>(0.6f, 0.6f, 0.6f));
}
fn bsPool_f(q_1: ptr<function, vec3<f32>>) -> f32 {
let _e571 = (*q_1);
(*q_1) = (_e571 - vec3<f32>(0.3f, 0.3f, -0.1f));
let _e573 = (*q_1);
let _e574 = (*q_1);
let _e575 = dot(_e573, _e574);
return (0.2f * exp((_e575 * -0.35f)));
}
fn bsRing_f(d: ptr<function, vec2<f32>>, at: ptr<function, f32>, strong: ptr<function, f32>) -> vec2<f32> {
let _e573 = (*d);
let _e575 = (length(_e573) + 0.001f);
let _e576 = (*at);
let _e578 = ((_e575 - _e576) - 0.08f);
let _e579 = (_e578 * 6f);
let _e580 = (*d);
let _e590 = (*strong);
return (((((_e580 / vec2(_e575)) * cos(_e579)) * exp((((_e578 * -6f) * _e579) * 0.15f))) * _e590) * 0.2f);
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e571 = (*x);
let _e573 = (clamp(_e571, 0f, 1f) * 15f);
let _e575 = i32(floor(_e573));
let _e578 = given.uBands[_e575];
let _e583 = given.uBands[min((_e575 + 1i), 15i)];
return mix(_e578, _e583, fract(_e573));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e576 = (*p_2);
let _e577 = floor(_e576);
let _e578 = (*p_2);
let _e579 = fract(_e578);
f = ((_e579 * _e579) * (vec2<f32>(3f, 3f) - (_e579 * 2f)));
param_5 = _e577;
let _e584 = hash21_f((&param_5));
param_6 = (_e577 + vec2<f32>(1f, 0f));
let _e586 = hash21_f((&param_6));
let _e588 = f[0u];
param_7 = (_e577 + vec2<f32>(0f, 1f));
let _e591 = hash21_f((&param_7));
param_8 = (_e577 + vec2<f32>(1f, 1f));
let _e593 = hash21_f((&param_8));
let _e594 = f[0u];
let _e597 = f[1u];
return mix(mix(_e584, _e586, _e588), mix(_e591, _e593, _e594), _e597);
}
fn bsS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e573 = (*x_1);
let _e574 = (*a);
let _e576 = (*b);
let _e577 = (*a);
(*x_1) = clamp(((_e573 - _e574) / (_e576 - _e577)), 0f, 1f);
let _e581 = (*x_1);
let _e582 = (*x_1);
let _e584 = (*x_1);
return ((_e581 * _e582) * (3f - (2f * _e584)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_401_: bool;
var phi_408_: bool;
var phi_415_: bool;
let _e572 = (*uv)[0u];
let _e573 = (_e572 < 0f);
phi_401_ = _e573;
if !(_e573) {
let _e575 = (*uv)[0u];
phi_401_ = (_e575 > 1f);
}
let _e578 = phi_401_;
phi_408_ = _e578;
if !(_e578) {
let _e581 = (*uv)[1u];
phi_408_ = (_e581 < 0f);
}
let _e584 = phi_408_;
phi_415_ = _e584;
if !(_e584) {
let _e587 = (*uv)[1u];
phi_415_ = (_e587 > 1f);
}
let _e590 = phi_415_;
if _e590 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e591 = (*uv);
let _e592 = textureSample(uMapT, uMapS, _e591);
return _e592;
}
fn bsLv_f(k: ptr<function, i32>) -> f32 {
var phi_7083_: f32;
var phi_7084_: f32;
var phi_7085_: f32;
var phi_7086_: f32;
let _e571 = (*k);
if (_e571 == 0i) {
let _e574 = given.uDrone;
phi_7086_ = _e574;
} else {
let _e575 = (*k);
if (_e575 == 1i) {
let _e578 = given.uPad;
phi_7085_ = _e578;
} else {
let _e579 = (*k);
if (_e579 == 2i) {
let _e582 = given.uTexture;
phi_7084_ = _e582;
} else {
let _e583 = (*k);
if (_e583 == 3i) {
let _e586 = given.uPhrase;
phi_7083_ = _e586;
} else {
let _e588 = given.uHits;
phi_7083_ = _e588;
}
let _e590 = phi_7083_;
phi_7084_ = _e590;
}
let _e592 = phi_7084_;
phi_7085_ = _e592;
}
let _e594 = phi_7085_;
phi_7086_ = _e594;
}
let _e596 = phi_7086_;
return _e596;
}
fn bsBox_f(q_2: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, h_1: ptr<function, vec2<f32>>) -> f32 {
let _e573 = (*q_2);
let _e574 = (*c_6);
let _e577 = (*h_1);
(*q_2) = (abs((_e573 - _e574)) - _e577);
let _e580 = (*q_2)[0u];
let _e582 = (*q_2)[1u];
return max(_e580, _e582);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e573 = (*p_3);
param_9 = _e573;
let _e574 = hash21_f((&param_9));
let _e575 = (*p_3);
param_10 = ((_e575 + vec2(_e574)) + vec2<f32>(17.3f, 17.3f));
let _e579 = hash21_f((&param_10));
return vec2<f32>(_e574, _e579);
}
fn bsHour_f(dusk: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, day: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e573 = (*dusk);
let _e574 = (*night);
let _e575 = bsNi;
let _e578 = (*day);
let _e579 = bsDay;
return mix(mix(_e573, _e574, vec3(_e575)), _e578, vec3(_e579));
}
fn bsProps_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, far: ptr<function, f32>, px: ptr<function, f32>) -> vec4<f32> {
var o: vec4<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var a_1: vec2<f32>;
var b_1: vec2<f32>;
var h_2: vec2<f32>;
var param_14: vec2<f32>;
var c_7: vec3<f32>;
var q_3: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: i32;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var pc: vec4<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var wn: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var q_4: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_4302_: bool;
var phi_4311_: bool;
var phi_4321_: bool;
var phi_4330_: bool;
var phi_7259_: i32;
var phi_7262_: vec3<f32>;
var phi_4434_: bool;
var phi_4441_: bool;
var phi_7266_: f32;
var phi_7272_: f32;
var phi_7271_: vec3<f32>;
var phi_7269_: f32;
var phi_7268_: vec3<f32>;
var phi_7267_: vec2<f32>;
var phi_4753_: bool;
var phi_4759_: bool;
var phi_7261_: f32;
var phi_7260_: vec3<f32>;
o = vec4<f32>(0f, 0f, 0f, 0f);
param_11 = vec3<f32>(0.16f, 0.16f, 0.16f);
param_12 = vec3<f32>(0.05f, 0.05f, 0.05f);
param_13 = vec3<f32>(0.5f, 0.5f, 0.5f);
let _e619 = bsHour_f((&param_11), (&param_12), (&param_13));
let _e622 = (*rd)[2u];
let _e624 = (1f / max(_e622, 0.001f));
let _e626 = (*ro)[2u];
let _e628 = ((-0.9f - _e626) * _e624);
let _e629 = (*ro)[2u];
let _e632 = (*ro);
let _e633 = (*rd);
a_1 = (_e632 + (_e633 * _e628)).xy;
let _e637 = (*ro);
let _e638 = (*rd);
b_1 = (_e637 + (_e638 * ((1.4f - _e629) * _e624))).xy;
let _e643 = given.uVar;
let _e644 = (_e643 > 0.5f);
phi_4302_ = _e644;
if _e644 {
let _e646 = a_1[1u];
let _e648 = b_1[1u];
phi_4302_ = (max(_e646, _e648) > -0.1f);
}
let _e652 = phi_4302_;
phi_4311_ = _e652;
if _e652 {
let _e654 = a_1[1u];
let _e656 = b_1[1u];
phi_4311_ = (min(_e654, _e656) < 0.42f);
}
let _e660 = phi_4311_;
phi_4321_ = _e660;
if _e660 {
let _e662 = a_1[0u];
let _e664 = b_1[0u];
phi_4321_ = (max(_e662, _e664) > -1.5f);
}
let _e668 = phi_4321_;
phi_4330_ = _e668;
if _e668 {
let _e670 = a_1[0u];
let _e672 = b_1[0u];
phi_4330_ = (min(_e670, _e672) < 1.3f);
}
let _e676 = phi_4330_;
let _e677 = (*far);
phi_7259_ = 0i;
loop {
let _e681 = phi_7259_;
if (_e681 < select(0i, 14i, (_e676 && (_e677 > _e628)))) {
let _e684 = f32(_e681);
let _e687 = (-1.1f + ((_e684 - 5f) * 0.17f));
param_14 = vec2<f32>(_e684, 2f);
let _e689 = hash22_f((&param_14));
h_2 = _e689;
let _e690 = (_e681 < 5i);
if _e690 {
let _e694 = given.uTime;
let _e707 = h_2[0u];
phi_7262_ = vec3<f32>(((-0.7f + (0.42f * _e684)) + (0.1f * sin(((_e694 * 0.07f) + (_e684 * 2f))))), (0.012f * sin(((_e694 * 0.7f) + (_e684 * 1.9f)))), (0.3f - (1.1f * _e707)));
} else {
phi_7262_ = (vec3<f32>(sin(_e687), 0.04f, cos(_e687)) * 1.4f);
}
let _e716 = phi_7262_;
c_7 = _e716;
let _e718 = c_7[2u];
let _e719 = (*ro)[2u];
let _e721 = ((_e718 - _e719) * _e624);
let _e722 = (*px);
let _e723 = (_e722 * _e721);
let _e724 = (*ro);
let _e725 = (*rd);
q_3 = ((_e724 + (_e725 * _e721)) - _e716).xy;
let _e731 = (*far);
let _e733 = ((_e721 < 0f) || (_e721 > _e731));
phi_4434_ = _e733;
if !(_e733) {
let _e736 = q_3[0u];
phi_4434_ = (abs(_e736) > 0.4f);
}
let _e740 = phi_4434_;
phi_4441_ = _e740;
if !(_e740) {
let _e743 = q_3[1u];
phi_4441_ = (_e743 < -0.1f);
}
let _e746 = phi_4441_;
if _e746 {
continue;
}
if _e690 {
let _e749 = given.uKind[_e681];
let _e751 = h_2[0u];
let _e755 = q_3[0u];
q_3[0u] = (_e755 * select(-0.85f, 0.85f, (_e751 > 0.5f)));
let _e758 = q_3[1u];
q_3[1u] = (_e758 * 0.85f);
let _e760 = q_3[0u];
let _e763 = q_3[1u];
let _e766 = q_3[1u];
let _e768 = q_3[0u];
let _e769 = q_3[0u];
let _e773 = q_3[1u];
let _e777 = q_3;
param_15 = _e777;
param_16 = vec2<f32>(-0.03f, 0.07f);
param_17 = vec2<f32>(0.03f, 0.025f);
let _e778 = bsBox_f((&param_15), (&param_16), (&param_17));
let _e779 = q_3;
param_18 = _e779;
param_19 = vec2<f32>(0.03f, 0.13f);
param_20 = vec2<f32>(0.004f, 0.1f);
let _e780 = bsBox_f((&param_18), (&param_19), (&param_20));
let _e785 = q_3[1u];
param_21 = _e681;
let _e790 = bsLv_f((&param_21));
phi_7272_ = 1100f;
phi_7271_ = (mix(vec3<f32>(1f, 0.6f, 0.25f), _e749, vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.2f + (_e790 * 1.4f)));
phi_7269_ = min(max(((abs(_e760) - 0.1f) - (0.5f * _e763)), max(((_e766 - 0.05f) - ((_e768 * _e769) * 1.6f)), (-0.02f - _e773))), min(_e778, _e780));
phi_7268_ = ((mix(vec3<f32>(0.1f, 0.09f, 0.08f), _e749, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e619.x) * select(1.6f, 3.2f, (_e785 > 0.04f)));
phi_7267_ = vec2<f32>(0.03f, 0.16f);
} else {
let _e795 = h_2[0u];
let _e797 = (0.12f + (0.08f * _e795));
let _e799 = h_2[1u];
let _e801 = (0.075f + (0.02f * _e799));
let _e802 = q_3;
let _e803 = (_e802 * vec2<f32>(0.86956525f, 0.86956525f));
q_3 = _e803;
let _e804 = (0.5f * _e797);
let _e805 = vec2<f32>(0f, _e804);
param_22 = _e803;
param_23 = _e805;
param_24 = vec2<f32>(_e801, _e804);
let _e807 = bsBox_f((&param_22), (&param_23), (&param_24));
let _e809 = q_3[0u];
let _e813 = q_3[1u];
let _e818 = q_3[1u];
let _e822 = q_3;
param_25 = _e822;
param_26 = vec2<f32>(0f, -0.03f);
param_27 = vec2<f32>(0.12f, 0.035f);
let _e823 = bsBox_f((&param_25), (&param_26), (&param_27));
let _e825 = h_2[1u];
let _e830 = q_3[1u];
if (_e830 < 0.005f) {
phi_7266_ = 0.5f;
} else {
let _e832 = q_3[1u];
phi_7266_ = select(1.6f, 0.6f, (_e832 > _e797));
}
let _e836 = phi_7266_;
let _e839 = ((_e684 - 4.5f) * 0.1f);
let _e840 = h_2[0u];
param_28 = vec2<f32>(_e839, (0.2f + (0.6f * _e840)));
let _e844 = piece_f((&param_28));
param_29 = vec2<f32>(_e839, 0.5f);
let _e846 = piece_f((&param_29));
let _e847 = (_e844 + _e846);
pc = _e847;
let _e848 = q_3;
wn = (abs((abs((_e848 - _e805)) - vec2<f32>(0.033f, 0f))) - vec2<f32>(0.012f, 0.022f));
let _e856 = pc[3u];
let _e861 = pc[3u];
let _e866 = given.uKeys;
let _e867 = h_2[1u];
let _e870 = bsNi;
let _e873 = (mix(vec3<f32>(1f, 0.6f, 0.25f), _e847.xyz, vec3((0.5f * clamp(_e856, 0f, 1f)))) * (((0.25f + (1.6f * clamp(_e861, 0f, 1f))) + (_e866 * _e867)) + (0.4f * _e870)));
let _e877 = wn[0u];
let _e879 = wn[1u];
param_30 = _e723;
param_31 = -(_e723);
param_32 = max(_e877, _e879);
let _e881 = bsS_f((&param_30), (&param_31), (&param_32));
phi_7272_ = 70f;
phi_7271_ = (_e873 * 0.25f);
phi_7269_ = min(min(_e807, max(((((abs(_e809) * 0.9f) + _e813) - _e797) - (_e801 * 0.75f)), (_e797 - _e818))), _e823);
phi_7268_ = mix(((mix(vec3<f32>(0.5f, 0.45f, 0.38f), vec3<f32>(0.45f, 0.17f, 0.1f), vec3(step(0.5f, _e825))) * _e619.x) * _e836), (_e873 * 1.6f), vec3(_e881));
phi_7267_ = vec2<f32>(0f, 0.06f);
}
let _e886 = phi_7272_;
let _e888 = phi_7271_;
let _e890 = phi_7269_;
let _e892 = phi_7268_;
let _e894 = phi_7267_;
let _e895 = q_3;
q_3 = (_e895 - _e894);
let _e897 = o;
param_33 = _e723;
param_34 = -(_e723);
param_35 = _e890;
let _e903 = bsS_f((&param_33), (&param_34), (&param_35));
let _e906 = q_3;
let _e911 = (_e888 * exp((-(dot(_e906, _e906)) * _e886)));
o = (mix(_e897, vec4<f32>(_e892.x, _e892.y, _e892.z, 1f), vec4(_e903)) + vec4<f32>(_e911.x, _e911.y, _e911.z, 0f));
continue;
} else {
break;
}
continuing {
phi_7259_ = (_e681 + 1i);
}
}
let _e918 = (*ro)[2u];
let _e920 = ((0.2f - _e918) * _e624);
let _e921 = (*px);
let _e922 = (_e921 * _e920);
let _e923 = (*ro);
let _e924 = (*rd);
q_4 = ((_e923 + (_e924 * _e920)) - vec3<f32>(3.15f, 0f, 0.2f)).xy;
let _e930 = (*far);
let _e932 = ((_e920 > 0f) && (_e920 < _e930));
phi_4753_ = _e932;
if _e932 {
let _e934 = q_4[0u];
phi_4753_ = (abs(_e934) < 0.35f);
}
let _e938 = phi_4753_;
phi_4759_ = _e938;
if _e938 {
let _e940 = q_4[1u];
phi_4759_ = (_e940 < 1.1f);
}
let _e943 = phi_4759_;
if _e943 {
let _e945 = q_4[1u];
let _e949 = q_4;
param_36 = _e949;
param_37 = vec2<f32>(0f, 0.35f);
param_38 = vec2<f32>((0.055f - (0.025f * _e945)), 0.35f);
let _e950 = bsBox_f((&param_36), (&param_37), (&param_38));
let _e951 = q_4;
param_39 = _e951;
param_40 = vec2<f32>(0f, 0.76f);
param_41 = vec2<f32>(0.03f, 0.05f);
let _e952 = bsBox_f((&param_39), (&param_40), (&param_41));
let _e954 = q_4[0u];
let _e956 = q_4[1u];
let _e959 = q_4[1u];
let _e963 = min(_e950, min(_e952, max(((abs(_e954) + _e956) - 0.86f), (0.8f - _e959))));
let _e964 = q_4[1u];
let _e968 = q_4[1u];
let _e975 = q_4[0u];
let _e979 = q_4[1u];
let _e981 = q_4[0u];
let _e983 = q_4[0u];
let _e986 = q_4;
param_42 = (_e986 * 26f);
let _e988 = noise_f((&param_42));
let _e990 = (((_e979 - 0.12f) + ((1.6f * _e981) * _e983)) - (0.06f * _e988));
phi_7261_ = _e963;
phi_7260_ = (((mix(vec3<f32>(0.75f, 0.7f, 0.62f), vec3<f32>(0.4f, 0.08f, 0.06f), vec3((step(0.5f, fract((_e964 * 3.2f))) * step(_e968, 0.69f)))) * _e619.x) * 3f) * (0.8f + (4f * _e975)));
if (_e990 < _e963) {
let _e992 = q_4;
param_43 = (_e992 * 60f);
let _e994 = noise_f((&param_43));
phi_7261_ = _e990;
phi_7260_ = ((vec3<f32>(0.36f, 0.36f, 0.36f) * (0.5f + _e994)) * _e619.x);
}
let _e999 = phi_7261_;
let _e1001 = phi_7260_;
let _e1002 = o;
param_44 = _e922;
param_45 = -(_e922);
param_46 = _e999;
let _e1008 = bsS_f((&param_44), (&param_45), (&param_46));
let _e1010 = mix(_e1002, vec4<f32>(_e1001.x, _e1001.y, _e1001.z, 1f), vec4(_e1008));
o = _e1010;
let _e1011 = q_4[1u];
q_4[1u] = (_e1011 - 0.76f);
let _e1014 = given.uKeys;
let _e1017 = q_4;
let _e1018 = dot(_e1017, _e1017);
let _e1024 = (_e1010.xyz + ((vec3<f32>(1f, 0.6f, 0.25f) * (0.9f + _e1014)) * exp((_e1018 * -1100f))));
o[0u] = _e1024.x;
o[1u] = _e1024.y;
o[2u] = _e1024.z;
}
let _e1031 = o;
return _e1031;
}
fn bsSpots_f(q_5: ptr<function, vec2<f32>>) -> vec4<f32> {
var h_3: vec2<f32>;
var param_47: vec2<f32>;
var param_48: i32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var phi_7090_: vec4<f32>;
var phi_7089_: i32;
var local: vec4<f32>;
var local_1: vec4<f32>;
phi_7090_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_7089_ = 0i;
loop {
let _e578 = phi_7090_;
let _e580 = phi_7089_;
local = _e578;
if (_e580 < 4i) {
let _e582 = (*q_5);
let _e591 = floor(((_e582 + vec2<f32>(f32((_e580 & 1i)), f32((_e580 >> u32(1i))))) - vec2<f32>(0.5f, 0.5f)));
param_47 = ((_e591 - (floor((_e591 / vec2<f32>(997f, 997f))) * vec2<f32>(997f, 997f))) + vec2<f32>(1.7f, 1.7f));
let _e597 = hash22_f((&param_47));
h_3 = _e597;
let _e598 = (*q_5);
let _e604 = length((((_e598 - _e591) - vec2<f32>(0.5f, 0.5f)) - ((_e597 - vec2<f32>(0.5f, 0.5f)) * 0.5f)));
let _e606 = h_3[0u];
let _e608 = h_3[0u];
let _e610 = (0.07f + ((0.27f * _e606) * _e608));
let _e612 = h_3[1u];
let _e614 = i32((_e612 * 4.99f));
let _e617 = given.uKind[_e614];
param_48 = _e614;
let _e619 = bsLv_f((&param_48));
let _e622 = ((_e617 * _e617) * (0.5f + (1.1f * _e619)));
param_49 = _e610;
param_50 = (_e610 * 0.45f);
param_51 = _e604;
let _e628 = bsS_f((&param_49), (&param_50), (&param_51));
let _e639 = given.uTime;
let _e641 = h_3[0u];
local_1 = (_e578 + ((vec4<f32>(_e622.x, _e622.y, _e622.z, 1f) * (_e628 + (0.22f * exp(((-(_e604) * _e604) / ((_e610 * _e610) * 3f)))))) * (0.8f + (0.2f * sin(((_e639 * 0.4f) + (_e641 * 40f)))))));
continue;
} else {
break;
}
continuing {
let _e654 = local_1;
phi_7090_ = _e654;
phi_7089_ = (_e580 + 1i);
}
}
let _e651 = local;
return _e651;
}
fn bsStripes_f(q_6: ptr<function, vec2<f32>>, fray: ptr<function, f32>) -> vec3<f32> {
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var phi_7087_: vec3<f32>;
var phi_7088_: vec3<f32>;
let _e580 = (*q_6)[0u];
let _e581 = (*q_6);
param_52 = (_e581 * vec2<f32>(0.8f, 1.3f));
let _e583 = noise_f((&param_52));
let _e586 = (*fray);
let _e587 = ((_e580 + (0.55f * _e583)) + _e586);
let _e591 = (abs((fract(_e587) - 0.5f)) * 2f);
let _e592 = floor(_e587);
let _e596 = (_e592 - (floor((_e592 / 3f)) * 3f));
let _e599 = given.uKind[1i];
if (_e596 < 1f) {
let _e603 = given.uKind[0i];
phi_7088_ = _e603;
} else {
if (_e596 < 2f) {
let _e607 = given.uKind[3i];
phi_7087_ = _e607;
} else {
let _e610 = given.uKind[0i];
phi_7087_ = _e610;
}
let _e612 = phi_7087_;
phi_7088_ = _e612;
}
let _e614 = phi_7088_;
param_53 = 0.4f;
param_54 = 0.52f;
param_55 = _e591;
let _e615 = bsS_f((&param_53), (&param_54), (&param_55));
let _e620 = given.uKind[2i];
param_56 = 0.06f;
param_57 = 0f;
param_58 = abs((_e591 - 0.46f));
let _e623 = bsS_f((&param_56), (&param_57), (&param_58));
let _e625 = mix(mix(_e599, _e614, vec3(_e615)), _e620, vec3(_e623));
return (((_e625 * _e625) * 0.8f) + vec3<f32>(0.004f, 0.004f, 0.004f));
}
fn bsSkin_f(q_7: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, s: ptr<function, f32>) -> vec3<f32> {
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var bh: vec2<f32>;
var param_71: vec2<f32>;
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
var r_1: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var phi_7276_: vec3<f32>;
var phi_7278_: vec4<f32>;
var phi_7277_: vec3<f32>;
var phi_7279_: vec3<f32>;
let _e617 = (*s);
let _e620 = (*q_7)[1u];
let _e622 = (*q_7);
let _e627 = vec2<f32>((_e617 * 9f), ((_e620 * 2.6f) + (1.6f * length(_e622.xz))));
param_59 = (_e627 * 2f);
let _e629 = noise_f((&param_59));
param_60 = (_e627 * 5f);
let _e632 = noise_f((&param_60));
let _e634 = ((_e629 * 0.6f) + (_e632 * 0.4f));
param_61 = (_e627 * 14f);
let _e636 = noise_f((&param_61));
let _e637 = (*n);
let _e638 = (_e636 - 0.5f);
let _e639 = (_e634 - 0.5f);
(*n) = normalize((_e637 + (vec3<f32>(_e638, _e639, (((_e636 * _e634) * 2f) - 0.5f)) * 0.05f)));
param_62 = 0.35f;
param_63 = 0.75f;
param_64 = _e634;
let _e647 = bsS_f((&param_62), (&param_63), (&param_64));
let _e649 = (*q_7)[1u];
let _e655 = mix(vec3<f32>(0.05f, 0.085f, 0.08f), vec3<f32>(0.15f, 0.19f, 0.16f), vec3(((_e647 * 0.6f) + (0.4f * clamp((0.4f - _e649), 0f, 1f)))));
let _e658 = given.uOwn[6i];
phi_7276_ = _e655;
if (_e658 > 0f) {
let _e660 = (*s);
let _e662 = (*q_7)[1u];
let _e665 = (*q_7)[1u];
param_65 = vec2<f32>(((_e660 * 11f) + (0.5f * _e662)), (_e665 * 1.2f));
param_66 = (0.16f * _e638);
let _e669 = bsStripes_f((&param_65), (&param_66));
phi_7276_ = mix(_e655, (_e669 * (0.8f + (0.4f * _e634))), vec3((0.95f * clamp(_e658, 0f, 1f))));
}
let _e678 = phi_7276_;
let _e679 = (_e658 < 0f);
phi_7278_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_7277_ = _e678;
if _e679 {
param_67 = (_e627 * vec2<f32>(2.4f, 2f));
let _e681 = bsSpots_f((&param_67));
let _e683 = clamp(-(_e658), 0f, 1f);
phi_7278_ = (_e681 * _e683);
phi_7277_ = (_e678 * (1f - (0.6f * _e683)));
}
let _e689 = phi_7278_;
let _e691 = phi_7277_;
let _e694 = bsAut;
let _e696 = (*n)[1u];
param_68 = 0.2f;
param_69 = 0.7f;
param_70 = (_e634 + (0.4f * _e696));
let _e699 = bsS_f((&param_68), (&param_69), (&param_70));
let _e703 = (_e627 * vec2<f32>(6f, 5f));
let _e704 = floor(_e703);
param_71 = _e704;
let _e705 = hash22_f((&param_71));
bh = _e705;
let _e707 = bh[0u];
param_72 = (0.1f + (0.25f * _e707));
param_73 = 0.05f;
param_74 = length((((_e703 - _e704) - vec2<f32>(0.35f, 0.35f)) - (_e705 * 0.3f)));
let _e715 = bsS_f((&param_72), (&param_73), (&param_74));
let _e717 = bh[1u];
param_75 = 0.27f;
param_76 = 0.12f;
let _e720 = (*s);
param_77 = _e720;
let _e721 = bsS_f((&param_75), (&param_76), (&param_77));
param_78 = 0.6f;
param_79 = 0.2f;
let _e723 = (*q_7)[1u];
param_80 = _e723;
let _e724 = bsS_f((&param_78), (&param_79), (&param_80));
let _e725 = (((_e715 * step(0.5f, _e717)) * _e721) * _e724);
let _e730 = given.uKind[0i];
let _e732 = given.uDrone;
let _e738 = given.uKind[2i];
let _e740 = given.uTexture;
let _e744 = bsWin;
let _e745 = (*n)[1u];
param_81 = 0.35f;
param_82 = 0.75f;
param_83 = (_e745 + (0.6f * _e639));
let _e748 = bsS_f((&param_81), (&param_82), (&param_83));
param_84 = 0.1f;
param_85 = 0.3f;
let _e750 = (*q_7)[1u];
param_86 = _e750;
let _e751 = bsS_f((&param_84), (&param_85), (&param_86));
let _e755 = bsDay;
let _e758 = bsDay;
let _e762 = normalize(vec3<f32>(0.3f, (0.14f + (0.5f * _e755)), (0.95f - (1.2f * _e758))));
let _e763 = (*rd_1);
let _e764 = (*n);
r_1 = reflect(_e763, _e764);
let _e767 = r_1[1u];
r_1[1u] = abs(_e767);
param_87 = vec3<f32>(0.8f, 0.45f, 0.28f);
param_88 = vec3<f32>(0.04f, 0.06f, 0.13f);
param_89 = vec3<f32>(0.7f, 0.75f, 0.75f);
let _e769 = bsHour_f((&param_87), (&param_88), (&param_89));
param_90 = vec3<f32>(0.16f, 0.24f, 0.33f);
param_91 = vec3<f32>(0.02f, 0.03f, 0.07f);
param_92 = vec3<f32>(0.38f, 0.5f, 0.6f);
let _e770 = bsHour_f((&param_90), (&param_91), (&param_92));
let _e772 = (*n)[2u];
let _e777 = (*n)[1u];
let _e783 = bsSun;
let _e784 = (*n);
param_93 = 0f;
param_94 = 0.4f;
let _e793 = r_1[1u];
param_95 = _e793;
let _e794 = bsS_f((&param_93), (&param_94), (&param_95));
let _e797 = (*n);
let _e798 = (*rd_1);
let _e810 = bsWin;
let _e815 = bsSun;
let _e816 = r_1;
let _e825 = given.uPad;
let _e829 = given.uCue;
let _e833 = (((mix(((mix(mix(_e691, (vec3<f32>(0.24f, 0.1f, 0.04f) * (0.5f + _e634)), vec3((_e694 * _e699))), vec3<f32>(0.5f, 0.48f, 0.4f), vec3(_e725)) + ((_e730 * _e732) * 0.05f)) + ((_e738 * _e740) * 0.03f)), vec3<f32>(0.75f, 0.8f, 0.85f), vec3(((_e744 * _e748) * _e751))) * ((mix((_e769 * (0.3f + (0.7f * clamp(_e772, 0f, 1f)))), _e770, vec3((0.5f + (0.5f * _e777)))) * 0.9f) + ((_e783 * clamp(((dot(_e784, _e762) * 0.7f) + 0.3f), 0f, 1f)) * 1.5f))) + (((mix(_e769, _e770, vec3(_e794)) * (0.03f + (0.9f * pow((1f - clamp(-(dot(_e797, _e798)), 0f, 1f)), 4f)))) * (0.6f - (0.3f * _e725))) * (1f - (0.7f * _e810)))) + (((_e815 * pow(clamp(dot(_e816, _e762), 0f, 1f), 40f)) * (0.6f + (0.6f * _e636))) * ((0.8f + (0.6f * _e825)) + (2f * _e829))));
phi_7279_ = _e833;
if _e679 {
phi_7279_ = (_e833 + (_e689.xyz * 0.9f));
}
let _e838 = phi_7279_;
let _e841 = given.uKind[4i];
let _e843 = given.uHits;
let _e845 = (*q_7);
param_96 = _e845;
let _e846 = bsPool_f((&param_96));
let _e848 = bsSun;
let _e851 = (*n)[1u];
let _e856 = (*q_7)[1u];
let _e860 = given.uTime;
let _e862 = (*s);
param_97 = 0.1f;
param_98 = 0.02f;
param_99 = ((_e856 + (0.05f * _e639)) + (0.015f * sin(((_e860 * 0.7f) + (_e862 * 20f)))));
let _e868 = bsS_f((&param_97), (&param_98), (&param_99));
return ((_e838 + (((_e841 * _e843) * _e846) + (((_e848 * _e829) * 0.06f) * clamp(_e851, 0f, 1f)))) * (1f - (0.5f * _e868)));
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e573 = (*b_2);
let _e574 = (*a_2);
let _e577 = (*k_1);
let _e580 = clamp((0.5f + ((0.5f * (_e573 - _e574)) / _e577)), 0f, 1f);
let _e581 = (*b_2);
let _e582 = (*a_2);
let _e584 = (*k_1);
return (mix(_e581, _e582, _e580) - ((_e584 * _e580) * (1f - _e580)));
}
fn bsGuest_f(q_8: ptr<function, vec3<f32>>) -> f32 {
var way: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var a_3: vec3<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var phi_7256_: vec2<f32>;
var phi_7257_: vec2<f32>;
let _e592 = (*q_8)[0u];
let _e594 = (*q_8)[2u];
let _e595 = atan2(_e592, _e594);
let _e598 = clamp(((_e595 + 2.35f) * 0.24390244f), 0f, 1f);
let _e601 = given.uOwn[3i];
if (_e595 < -2.35f) {
phi_7257_ = vec2<f32>(-0.711f, -0.703f);
} else {
if (_e595 > 1.75f) {
phi_7256_ = vec2<f32>(0.984f, -0.178f);
} else {
let _e604 = (*q_8);
let _e606 = (*q_8);
phi_7256_ = (_e604.xz / vec2(max(length(_e606.xz), 0.001f)));
}
let _e613 = phi_7256_;
phi_7257_ = _e613;
}
let _e615 = phi_7257_;
way = _e615;
bsAlong = _e598;
param_100 = -0.3f;
param_101 = 0.3f;
param_102 = _e598;
let _e618 = bsS_f((&param_100), (&param_101), (&param_102));
param_103 = 0.3f;
param_104 = 1.02f;
param_105 = _e598;
let _e620 = bsS_f((&param_103), (&param_104), (&param_105));
let _e625 = max(-(_e601), 0f);
let _e628 = ((0.13f + (((1.06f + (0.3f * _e601)) * _e618) * (1f - _e620))) * (1f - (0.2f * _e625)));
let _e631 = given.uOwn[4i];
param_106 = 0f;
param_107 = 0.26f;
param_108 = _e598;
let _e635 = bsS_f((&param_106), (&param_107), (&param_108));
let _e639 = bsBr;
let _e642 = given.uDrone;
let _e646 = bsUp;
let _e650 = given.uPhrase;
let _e654 = given.uTime;
param_109 = 0f;
param_110 = 0.5f;
let _e665 = (*q_8)[1u];
param_111 = _e665;
let _e666 = bsS_f((&param_109), (&param_110), (&param_111));
let _e670 = (*q_8);
let _e672 = way[0u];
let _e674 = (2.6f + (0.2f * _e598));
let _e677 = way[1u];
let _e683 = (*q_8);
let _e684 = (_e683 - vec3<f32>(-1.62f, 0.2f, -1.3f));
a_3 = _e684;
let _e685 = bsFl;
let _e687 = (_e685 * _e684.xz);
a_3[0u] = _e687.x;
a_3[2u] = _e687.y;
let _e692 = bsFm;
let _e693 = a_3;
let _e695 = (_e692 * _e693.xy);
a_3[0u] = _e695.x;
a_3[1u] = _e695.y;
let _e699 = a_3[0u];
let _e700 = a_3[1u];
let _e701 = a_3[0u];
let _e703 = a_3[0u];
let _e706 = a_3[2u];
let _e707 = a_3[0u];
let _e709 = a_3[0u];
param_112 = (length((_e670 - vec3<f32>((_e672 * _e674), (((0.18f * _e631) - (0.2f * _e628)) - (0.8f * (1f - _e635))), (_e677 * _e674)))) - (_e628 * ((((1f + ((_e639 * 0.018f) * (0.6f + _e642))) + (0.04f * _e646)) + ((0.012f * _e650) * sin(((_e598 * 22f) - (_e654 * 0.9f))))) + (((0.07f * _e625) * cos((_e598 * 66f))) * _e666))));
param_113 = ((length((vec3<f32>(_e699, (_e700 + ((0.3f * _e701) * _e703)), (_e706 + ((0.25f * _e707) * _e709))) * vec3<f32>(1.0526316f, 11.111111f, 3.3333333f))) - 1f) * 0.12f);
param_114 = 0.18f;
let _e717 = smin_f((&param_112), (&param_113), (&param_114));
let _e718 = (*q_8);
a_3 = (_e718 - vec3<f32>(2.62f, (0.05f + (0.16f * _e631)), -0.95f));
let _e723 = a_3[0u];
let _e726 = a_3[1u];
let _e727 = a_3[0u];
let _e731 = a_3[2u];
let _e732 = a_3[0u];
let _e737 = vec3<f32>((abs(_e723) - 0.36f), (_e726 - (0.1f * abs(_e727))), ((_e731 - (0.55f * abs(_e732))) + 0.1f));
a_3 = _e737;
param_115 = _e717;
param_116 = ((length((_e737 * vec3<f32>(2.173913f, 13.333333f, 4.5454545f))) - 1f) * 0.11f);
param_117 = 0.16f;
let _e742 = smin_f((&param_115), (&param_116), (&param_117));
return _e742;
}
fn bsStars_f(c_8: ptr<function, vec3<f32>>, q_9: ptr<function, vec2<f32>>, up: ptr<function, f32>) {
var param_118: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
let _e580 = (*q_9);
let _e581 = (_e580 * 52f);
param_118 = floor(_e581);
let _e585 = hash21_f((&param_118));
let _e586 = bsNi;
let _e590 = (_e585 * 91f);
param_119 = 0.14f;
param_120 = 0.03f;
param_121 = length(((fract(_e581) - vec2<f32>(0.5f, 0.5f)) + (vec2<f32>(sin(_e590), cos(_e590)) * 0.28f)));
let _e597 = bsS_f((&param_119), (&param_120), (&param_121));
let _e600 = given.uTime;
param_122 = 0f;
param_123 = 0.12f;
let _e608 = (*up);
param_124 = _e608;
let _e609 = bsS_f((&param_122), (&param_123), (&param_124));
let _e611 = (*c_8);
(*c_8) = (_e611 + (((((vec3<f32>(0.75f, 0.85f, 1f) * _e586) * step(0.86f, _e585)) * _e597) * (0.5f + (0.4f * sin(((_e600 * 0.5f) + (_e585 * 70f)))))) * _e609));
return;
}
fn bsEve_f(d_1: ptr<function, vec3<f32>>, clouds: ptr<function, f32>) -> vec3<f32> {
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var phi_7258_: vec3<f32>;
let _e594 = (*d_1)[1u];
let _e595 = max(_e594, 0f);
let _e597 = (*d_1)[0u];
let _e599 = (*d_1)[2u];
let _e601 = (_e597 / max(_e599, 0.2f));
let _e602 = (_e601 - 0.3f);
let _e603 = (*d_1)[1u];
let _e604 = (*d_1)[2u];
let _e606 = (_e603 / max(_e604, 0.2f));
param_125 = vec3<f32>(0.95f, 0.5f, 0.26f);
param_126 = vec3<f32>(0.05f, 0.08f, 0.17f);
param_127 = vec3<f32>(0.8f, 0.82f, 0.8f);
let _e607 = bsHour_f((&param_125), (&param_126), (&param_127));
param_128 = vec3<f32>(0.1f, 0.18f, 0.28f);
param_129 = vec3<f32>(0.008f, 0.016f, 0.05f);
param_130 = vec3<f32>(0.2f, 0.42f, 0.66f);
let _e608 = bsHour_f((&param_128), (&param_129), (&param_130));
param_131 = -0.02f;
param_132 = 0.18f;
param_133 = _e595;
let _e609 = bsS_f((&param_131), (&param_132), (&param_133));
let _e614 = (*clouds);
param_134 = 0f;
param_135 = 0.06f;
param_136 = _e595;
let _e615 = bsS_f((&param_134), (&param_135), (&param_136));
let _e619 = (*clouds);
let _e623 = bsStorm;
param_137 = 0f;
param_138 = 0.1f;
param_139 = _e595;
let _e624 = bsS_f((&param_137), (&param_138), (&param_139));
let _e628 = mix(mix(mix(_e607, _e608, vec3(_e609)), mix((_e607 * vec3<f32>(0.78f, 0.58f, 0.62f)), _e608, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((_e614 * _e615))), (vec3<f32>(0.05f, 0.06f, 0.075f) * (1f + (2f * _e619))), vec3(((_e623 * _e624) * 0.92f)));
let _e631 = given.uOwn[7i];
phi_7258_ = _e628;
if (_e631 < 0f) {
param_140 = _e628;
param_141 = vec2<f32>(_e602, _e606);
param_142 = _e595;
bsStars_f((&param_140), (&param_141), (&param_142));
let _e634 = param_140;
phi_7258_ = _e634;
}
let _e636 = phi_7258_;
let _e637 = bsSun;
param_143 = 0.028f;
param_144 = 0.026f;
param_145 = length(vec2<f32>(_e602, (_e606 - 0.05f)));
let _e649 = bsS_f((&param_143), (&param_144), (&param_145));
return (_e636 + (_e637 * ((0.5f * exp(((((0.3f - _e601) * _e602) * 2f) - ((_e595 * _e595) * 20f)))) + (2.5f * _e649))));
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e571 = (*a_4);
let _e572 = cos(_e571);
let _e573 = (*a_4);
let _e574 = sin(_e573);
return mat2x2<f32>(vec2<f32>(_e572, -(_e574)), vec2<f32>(_e574, _e572));
}
fn bsHarbour_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_146: f32;
var param_147: f32;
var rd_2: vec3<f32>;
var param_148: f32;
var o_1: vec3<f32>;
var d_2: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: f32;
var over: vec4<f32>;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: f32;
var q_10: vec3<f32>;
var n_1: vec3<f32>;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: f32;
var prop: vec4<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var w: vec2<f32>;
var sl: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: vec3<f32>;
var phi_7280_: f32;
var phi_7401_: f32;
var phi_7362_: f32;
var phi_7344_: vec3<f32>;
var phi_7281_: i32;
var phi_7499_: f32;
var phi_7480_: f32;
var phi_7459_: f32;
var phi_7451_: vec3<f32>;
var phi_7429_: f32;
var phi_7409_: f32;
var phi_7282_: f32;
var phi_7284_: f32;
var phi_7285_: f32;
var phi_7286_: f32;
var phi_7292_: f32;
var phi_7290_: i32;
var phi_7322_: f32;
var phi_5510_: bool;
var phi_7321_: f32;
var phi_7296_: bool;
var phi_7300_: f32;
var phi_5568_: bool;
var phi_7305_: f32;
var phi_7306_: vec3<f32>;
var local_2: f32;
var phi_7314_: i32;
var phi_7371_: f32;
var phi_7346_: vec3<f32>;
var phi_7456_: vec3<f32>;
var phi_7434_: f32;
var phi_5734_: bool;
var phi_7384_: f32;
var phi_7461_: f32;
var phi_7373_: vec3<f32>;
var phi_7520_: f32;
var phi_7519_: f32;
var phi_7518_: vec3<f32>;
var phi_7481_: f32;
var phi_7460_: f32;
var phi_7450_: vec3<f32>;
var phi_7428_: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: i32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
param_146 = -1f;
let _e647 = rot_f((&param_146));
bsFl = _e647;
param_147 = -0.28f;
let _e648 = rot_f((&param_147));
bsFm = _e648;
let _e651 = given.uOwn[2i];
if (_e651 < 0f) {
phi_7280_ = mix(2.2f, 0.8f, -(_e651));
} else {
phi_7280_ = mix(2.2f, 5f, _e651);
}
let _e657 = phi_7280_;
let _e664 = given.uRes[1u];
let _e666 = vec3<f32>(0f, _e657, -6.2f);
let _e667 = (*p_4);
let _e668 = bsTall;
let _e672 = bsTall;
let _e675 = ((_e667 * (1f + (1.15f * _e668))) - vec2<f32>((0.05f * _e672), 0f));
rd_2 = normalize(vec3<f32>(_e675.x, _e675.y, 1.35f));
param_148 = -(atan2(((_e657 - 0.95f) + (0.3f * _e651)), 6.2f));
let _e681 = rot_f((&param_148));
let _e682 = rd_2;
let _e684 = (_e681 * _e682.yz);
rd_2[1u] = _e684.x;
rd_2[2u] = _e684.y;
o_1 = _e666;
let _e689 = rd_2;
d_2 = _e689;
param_149 = vec3<f32>(0.025f, 0.06f, 0.06f);
param_150 = vec3<f32>(0.008f, 0.018f, 0.02f);
param_151 = vec3<f32>(0.06f, 0.16f, 0.17f);
let _e690 = bsHour_f((&param_149), (&param_150), (&param_151));
let _e692 = rd_2[0u];
let _e693 = rd_2[2u];
param_152 = vec3<f32>(_e692, 0f, max(_e693, 0.2f));
param_153 = 0f;
let _e696 = bsEve_f((&param_152), (&param_153));
over = vec4<f32>(0f, 0f, 0f, 0f);
phi_7401_ = 0f;
phi_7362_ = 0f;
phi_7344_ = _e690;
phi_7281_ = 0i;
phi_7499_ = 0f;
phi_7480_ = 0f;
phi_7459_ = 1f;
phi_7451_ = vec3<f32>(0f, 0f, 0f);
phi_7429_ = 60f;
phi_7409_ = 0f;
loop {
let _e698 = phi_7401_;
let _e700 = phi_7362_;
let _e702 = phi_7344_;
let _e704 = phi_7281_;
let _e706 = phi_7499_;
let _e708 = phi_7480_;
let _e710 = phi_7459_;
let _e712 = phi_7451_;
let _e714 = phi_7429_;
let _e716 = phi_7409_;
local_3 = _e716;
local_4 = _e710;
local_5 = _e698;
local_6 = _e698;
local_7 = _e698;
local_8 = _e708;
local_9 = _e706;
phi_7450_ = _e712;
phi_7428_ = _e714;
if (_e704 < 2i) {
let _e719 = d_2[1u];
if (_e719 < -0.001f) {
let _e722 = o_1[1u];
let _e724 = d_2[1u];
phi_7282_ = (-(_e722) / _e724);
} else {
phi_7282_ = 60f;
}
let _e727 = phi_7282_;
let _e728 = (_e704 == 0i);
if _e728 {
let _e729 = d_2[1u];
if (_e729 < 0f) {
let _e732 = o_1[1u];
let _e734 = d_2[1u];
phi_7284_ = max(((1.3f - _e732) / _e734), 1f);
} else {
phi_7284_ = 1f;
}
let _e738 = phi_7284_;
phi_7285_ = _e738;
} else {
phi_7285_ = 0.03f;
}
let _e740 = phi_7285_;
let _e741 = d_2[1u];
if (_e741 > 0.001f) {
let _e744 = o_1[1u];
let _e746 = d_2[1u];
phi_7286_ = ((1.35f - _e744) / _e746);
} else {
phi_7286_ = _e727;
}
let _e749 = phi_7286_;
phi_7292_ = _e740;
phi_7290_ = 0i;
phi_7322_ = 1f;
loop {
let _e753 = phi_7292_;
let _e755 = phi_7290_;
let _e757 = phi_7322_;
local_22 = _e753;
local_2 = _e753;
phi_7321_ = _e757;
phi_7296_ = false;
if (_e755 < select(14i, 34i, _e728)) {
let _e760 = (_e753 > min(_e749, select(5f, 14f, _e728)));
phi_5510_ = _e760;
if !(_e760) {
let _e763 = given.uVar;
phi_5510_ = (_e763 < 0.5f);
}
let _e766 = phi_5510_;
if _e766 {
phi_7321_ = _e757;
phi_7296_ = false;
break;
}
let _e767 = o_1;
let _e768 = d_2;
param_154 = (_e767 + (_e768 * _e753));
let _e771 = bsGuest_f((&param_154));
local_21 = _e771;
if (_e771 < ((0.002f * _e753) + 0.001f)) {
phi_7321_ = _e771;
phi_7296_ = true;
break;
}
local_20 = (_e753 + (_e771 * 0.88f));
continue;
} else {
break;
}
continuing {
let _e1362 = local_20;
phi_7292_ = _e1362;
phi_7290_ = (_e755 + 1i);
let _e1366 = local_21;
phi_7322_ = _e1366;
}
}
let _e779 = phi_7321_;
let _e781 = phi_7296_;
let _e783 = d_2[0u];
let _e785 = d_2[2u];
let _e787 = (_e783 / max(_e785, 0.2f));
if _e781 {
let _e1372 = local_22;
phi_7300_ = _e1372;
} else {
phi_7300_ = min((_e727 + 0.02f), 60f);
}
let _e791 = phi_7300_;
let _e792 = bsAlong;
let _e793 = !(_e781);
phi_5568_ = _e793;
if _e793 {
phi_5568_ = ((_e704 == 1i) || (_e727 > 59f));
}
let _e798 = phi_5568_;
if _e798 {
let _e801 = given.uTravel;
let _e804 = d_2[1u];
param_155 = vec2<f32>(((_e787 * 2.2f) + (_e801 * 0.006f)), (_e804 * 22f));
let _e807 = noise_f((&param_155));
let _e812 = d_2[1u];
param_156 = vec2<f32>(((_e787 * 6f) + (_e801 * 0.008f)), ((_e812 * 55f) + 5f));
let _e816 = noise_f((&param_156));
phi_7305_ = ((0.6f * _e807) + (0.4f * _e816));
} else {
phi_7305_ = 0f;
}
let _e820 = phi_7305_;
if _e798 {
param_157 = 0.45f;
param_158 = 0.75f;
param_159 = _e820;
let _e821 = bsS_f((&param_157), (&param_158), (&param_159));
let _e823 = d_2;
param_160 = _e823;
param_161 = (0.8f * _e821);
let _e824 = bsEve_f((&param_160), (&param_161));
phi_7306_ = _e824;
} else {
phi_7306_ = vec3<f32>(0f, 0f, 0f);
}
let _e826 = phi_7306_;
let _e827 = o_1;
let _e828 = d_2;
let _e830 = local_2;
let _e833 = (_e827 + (_e828 * select(_e727, _e830, _e781)));
q_10 = _e833;
n_1 = vec3<f32>(0f, 0f, 0f);
phi_7314_ = 0i;
loop {
let _e835 = phi_7314_;
phi_7371_ = _e779;
if (_e835 < 3i) {
param_162 = (_e833 + (vec3<f32>(select(0f, 1f, (_e835 == 0i)), select(0f, 1f, (_e835 == 1i)), select(0f, 1f, (_e835 == 2i))) * select(0f, 0.006f, _e781)));
let _e847 = bsGuest_f((&param_162));
n_1[_e835] = (_e847 - _e779);
if _e793 {
phi_7371_ = _e847;
break;
}
continue;
} else {
break;
}
continuing {
phi_7314_ = (_e835 + 1i);
}
}
let _e852 = phi_7371_;
phi_7346_ = _e826;
if _e781 {
let _e853 = n_1;
param_163 = _e833;
let _e856 = d_2;
param_164 = _e856;
param_165 = normalize((_e853 + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
param_166 = _e792;
let _e857 = bsSkin_f((&param_163), (&param_164), (&param_165), (&param_166));
phi_7346_ = _e857;
}
let _e859 = phi_7346_;
let _e860 = (_e704 + 1i);
let _e863 = o_1;
param_167 = _e863;
let _e864 = d_2;
param_168 = _e864;
param_169 = _e791;
param_170 = ((0.74f / _e664) * f32(_e860));
let _e865 = bsProps_f((&param_167), (&param_168), (&param_169), (&param_170));
prop = _e865;
local_13 = _e860;
if _e728 {
over = _e865;
phi_7456_ = _e859;
phi_7434_ = _e791;
} else {
let _e867 = prop[3u];
phi_7456_ = mix(_e702, ((_e859 * (1f - _e867)) + _e865.xyz), vec3(_e700));
phi_7434_ = _e714;
}
let _e875 = phi_7456_;
let _e877 = phi_7434_;
let _e881 = (((_e704 == 1i) || _e781) || (_e727 > 59f));
local_17 = _e875;
local_18 = _e877;
phi_5734_ = _e881;
if !(_e881) {
let _e884 = given.uVar;
phi_5734_ = (_e884 < 0.5f);
}
let _e887 = phi_5734_;
if _e887 {
phi_7450_ = _e875;
phi_7428_ = _e877;
break;
}
let _e888 = _e833.xz;
w = _e888;
let _e890 = given.uTime;
let _e891 = (_e890 * 0.005f);
let _e895 = (vec2<f32>(cos(_e891), sin(_e891)) * 60f);
param_171 = ((_e888 * vec2<f32>(3f, 7f)) + _e895);
let _e898 = noise_f((&param_171));
let _e901 = _e895.yx;
param_172 = (((_e888 * vec2<f32>(2.6f, 8f)) + vec2<f32>(9f, 9f)) - _e901);
let _e903 = noise_f((&param_172));
sl = (vec2<f32>(_e898, _e903) - vec2<f32>(0.5f, 0.5f));
param_173 = ((_e888 * vec2<f32>(9f, 21f)) - (_e895 * 1.2f));
let _e909 = noise_f((&param_173));
param_174 = (((_e888 * vec2<f32>(8f, 23f)) + vec2<f32>(4f, 4f)) + (_e901 * 1.3f));
let _e914 = noise_f((&param_174));
let _e918 = sl;
sl = (_e918 + ((vec2<f32>(_e909, _e914) * 0.6f) - vec2<f32>(0.3f, 0.3f)));
let _e921 = given.uTexture;
let _e926 = given.uOwn[4i];
let _e927 = (_e926 > 0f);
let _e935 = q_10[0u];
param_175 = clamp((0.5f + (_e935 * 0.25f)), 0f, 1f);
let _e939 = band_f((&param_175));
let _e942 = given.uEnergy;
let _e946 = sl;
sl = (_e946 * ((((0.05f + (0.06f * _e921)) + (select(0.045f, 0.25f, _e927) * _e926)) / (1f + (0.1f * _e727))) * (0.6f + ((1.2f * _e939) * _e942))));
if _e927 {
let _e952 = sl;
sl = (_e952 / vec2((1f + (((0.0035f * _e926) * _e727) * _e727))));
}
let _e957 = given.uHits;
let _e958 = (1f - _e957);
param_176 = (_e888 - vec2<f32>(0.5f, -0.5f));
param_177 = (2.2f * _e958);
param_178 = _e957;
let _e960 = bsRing_f((&param_176), (&param_177), (&param_178));
let _e963 = given.uCue;
param_179 = (_e888 - vec2<f32>(-1.2f, -1.6f));
param_180 = (4f * (1f - _e963));
param_181 = _e963;
let _e966 = bsRing_f((&param_179), (&param_180), (&param_181));
let _e968 = sl;
sl = (_e968 + (_e960 + _e966));
let _e971 = sl[0u];
let _e974 = sl[1u];
let _e977 = normalize(vec3<f32>(-(_e971), 1f, -(_e974)));
n_1 = _e977;
let _e978 = d_2;
let _e985 = (0.28f + (0.7f * pow((1f - clamp(-(dot(_e977, _e978)), 0f, 1f)), 3f)));
let _e987 = sl[0u];
let _e989 = ((_e787 - 0.3f) + (_e987 * 2f));
param_182 = 0f;
param_183 = 0.03f;
let _e994 = sl[1u];
param_184 = _e994;
let _e995 = bsS_f((&param_182), (&param_183), (&param_184));
let _e997 = ((exp(((-(_e989) * _e989) * 120f)) * _e995) * 0.35f);
phi_7384_ = _e698;
if (_e852 < 0.12f) {
param_185 = (_e888 * 2f);
let _e1001 = noise_f((&param_185));
param_186 = (_e888 * 14f);
let _e1008 = noise_f((&param_186));
param_187 = 0.018f;
param_188 = 0f;
param_189 = abs((_e852 - ((0.035f + (0.02f * sin(((_e890 * 0.7f) + (5f * _e1001))))) + (0.02f * _e1008))));
let _e1013 = bsS_f((&param_187), (&param_188), (&param_189));
param_190 = ((_e888 * 9f) + vec2<f32>(3f, 3f));
let _e1017 = noise_f((&param_190));
param_191 = 0.35f;
param_192 = 0.6f;
param_193 = _e1017;
let _e1018 = bsS_f((&param_191), (&param_192), (&param_193));
phi_7384_ = ((0.5f * _e1013) * _e1018);
}
let _e1021 = phi_7384_;
param_194 = _e833;
let _e1022 = bsPool_f((&param_194));
let _e1024 = max(_e852, 0f);
let _e1029 = (1f - (0.35f * exp((_e1024 * -9f))));
let _e1034 = given.uSpace;
let _e1042 = given.uOwn[7i];
local_14 = (_e957 * _e1022);
local_19 = (1f - exp((-(max((_e727 - 6f), 0f)) * (0.03f + (0.06f * _e1034)))));
phi_7520_ = _e1021;
phi_7519_ = _e985;
phi_7518_ = _e702;
phi_7481_ = _e997;
phi_7460_ = _e1029;
if (_e1042 != 0f) {
let _e1046 = clamp((abs(_e1042) * 1.6f), 0f, 1f);
let _e1047 = bsNi;
if (_e1042 < 0f) {
let _e1053 = given.uTravel;
let _e1057 = ((_e888 * 0.55f) + vec2<f32>((_e1053 * 0.008f), (_e890 * 0.006f)));
param_195 = _e1057;
let _e1058 = noise_f((&param_195));
let _e1059 = (_e1057 * 2.3f);
param_196 = (_e1059 + vec2<f32>(4f, 4f));
let _e1061 = noise_f((&param_196));
let _e1067 = ((_e1057 * 5.1f) + vec2((_e890 * 0.012f)));
param_197 = _e1067;
let _e1068 = noise_f((&param_197));
let _e1070 = ((_e1058 + (0.5f * _e1061)) + (0.25f * _e1068));
param_198 = (_e1057 + vec2<f32>(0.1f, 0.22f));
let _e1072 = noise_f((&param_198));
param_199 = (_e1059 + vec2<f32>(4.14f, 4.3f));
let _e1074 = noise_f((&param_199));
param_200 = (_e1067 + vec2<f32>(0.1f, 0.2f));
let _e1078 = noise_f((&param_200));
let _e1091 = bsSun;
let _e1097 = bsSun;
phi_7461_ = 1f;
phi_7373_ = mix(mix(((_e696 * 0.4f) + vec3<f32>(0f, 0.012f, 0.035f)), ((_e696 * 0.85f) + (_e1091 * 0.22f)), vec3(clamp(((0.5f + (1.5f * (_e1070 - ((_e1072 + (0.5f * _e1074)) + (0.25f * _e1078))))) + (0.35f * (_e1070 - 0.85f))), 0f, 1f))), ((_e696 * 0.8f) + (_e1097 * 0.1f)), vec3((0.75f * exp((_e1024 * -2.2f)))));
} else {
let _e1106 = w[1u];
let _e1109 = w[0u];
param_201 = ((_e888 * 0.32f) + vec2<f32>(2f, 2f));
let _e1114 = noise_f((&param_201));
param_202 = (_e888 * 1.1f);
let _e1118 = noise_f((&param_202));
let _e1121 = fract(((((_e1106 * 0.5f) + (_e1109 * 0.22f)) + (1.3f * _e1114)) + (0.25f * _e1118)));
param_203 = 0f;
param_204 = 0.75f;
param_205 = _e1121;
let _e1122 = bsS_f((&param_203), (&param_204), (&param_205));
param_206 = 1f;
param_207 = 0.94f;
param_208 = _e1121;
let _e1123 = bsS_f((&param_206), (&param_207), (&param_208));
param_209 = (_e888 * 1.7f);
let _e1126 = noise_f((&param_209));
let _e1132 = w[1u];
let _e1134 = w[0u];
param_210 = (_e888 * 1.3f);
let _e1138 = noise_f((&param_210));
let _e1148 = bsGroundDye_f();
let _e1149 = bsSun;
let _e1156 = bsNi;
phi_7461_ = _e1029;
phi_7373_ = (_e1148 * ((mix(vec3<f32>(0.34f, 0.3f, 0.38f), ((_e1149 * 0.8f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(clamp((((_e1122 * _e1123) * (0.8f + (0.4f * _e1126))) + (((0.16f + (0.14f * _e921)) * sin((((_e1132 * 26f) + (_e1134 * 9f)) + (7f * _e1138)))) / (1f + ((0.05f * _e727) * _e727)))), 0f, 1f))) * (1f - (_e1047 * 0.88f))) + vec3((0.05f * _e1156))));
}
let _e1162 = phi_7461_;
let _e1164 = phi_7373_;
let _e1168 = (length((_e888 - vec2<f32>(0.3f, -0.1f))) - (5f * _e958));
let _e1172 = given.uKind[4i];
let _e1174 = bsSun;
let _e1186 = dot(_e888, _e888);
let _e1191 = q_10[0u];
param_211 = clamp((0.5f + (_e1191 * 0.25f)), 0f, 1f);
let _e1195 = band_f((&param_211));
let _e1202 = (1f - _e1046);
phi_7520_ = (_e1021 * _e1202);
phi_7519_ = (_e985 * _e1202);
phi_7518_ = mix(_e702, ((_e1164 + (((((_e1164 + vec3<f32>(0.05f, 0.05f, 0.05f)) * ((_e1172 * 0.5f) + (_e1174 * 0.3f))) * _e957) * 1.3f) * exp(((-(_e1168) * _e1168) * 1.2f)))) * (1f + (((0.25f * exp((_e1186 * -0.08f))) * _e1195) * _e942))), vec3(_e1046));
phi_7481_ = (_e997 * _e1202);
phi_7460_ = _e1162;
}
let _e1207 = phi_7520_;
let _e1209 = phi_7519_;
let _e1211 = phi_7518_;
let _e1213 = phi_7481_;
let _e1215 = phi_7460_;
o_1 = _e833;
let _e1216 = d_2;
let _e1217 = n_1;
d_2 = reflect(_e1216, _e1217);
let _e1219 = d_2[1u];
d_2[1u] = max(_e1219, 0.01f);
local_10 = _e1207;
local_11 = _e1209;
local_12 = _e1211;
local_15 = _e1213;
local_16 = _e1215;
continue;
} else {
break;
}
continuing {
let _e1328 = local_10;
phi_7401_ = _e1328;
let _e1331 = local_11;
phi_7362_ = _e1331;
let _e1334 = local_12;
phi_7344_ = _e1334;
let _e1337 = local_13;
phi_7281_ = _e1337;
let _e1340 = local_14;
phi_7499_ = _e1340;
let _e1343 = local_15;
phi_7480_ = _e1343;
let _e1346 = local_16;
phi_7459_ = _e1346;
let _e1349 = local_17;
phi_7451_ = _e1349;
let _e1352 = local_18;
phi_7429_ = _e1352;
let _e1355 = local_19;
phi_7409_ = _e1355;
}
}
let _e1222 = phi_7450_;
let _e1224 = phi_7428_;
let _e1225 = bsFog;
let _e1228 = max((_e1224 - 3.5f), 0f);
let _e1235 = local_3;
let _e1238 = local_4;
let _e1242 = local_5;
let _e1244 = local_6;
let _e1246 = local_7;
let _e1249 = bsSun;
let _e1251 = local_8;
let _e1256 = given.uKind[4i];
let _e1258 = local_9;
let _e1264 = over[3u];
let _e1265 = bsFog;
let _e1271 = over;
let _e1273 = bsFog;
let _e1279 = given.uLoop;
let _e1280 = (6.2831855f * _e1279);
let _e1283 = vec3<f32>(sin(_e1280), 0f, cos(_e1280));
let _e1284 = (vec3<f32>(3.15f, 0.76f, 0.2f) - _e666);
let _e1285 = rd_2;
let _e1286 = dot(_e1285, _e1283);
let _e1295 = max((((_e1286 * dot(_e1284, _e1285)) - dot(_e1284, _e1283)) / max((1f - (_e1286 * _e1286)), 0.001f)), 0f);
let _e1296 = (_e1283 * _e1295);
let _e1307 = (length((((_e666 + (_e1285 * clamp(dot((_e1284 + _e1296), _e1285), 0f, _e1224))) - vec3<f32>(3.15f, 0.76f, 0.2f)) - _e1296)) / (0.02f + (0.1f * _e1295)));
let _e1316 = given.uPad;
let _e1319 = bsDay;
param_212 = (((mix(((mix((_e1222 * _e1238), (_e696 * 0.9f), vec3<f32>(_e1242, _e1244, _e1246)) + (_e1249 * _e1251)) + (_e1256 * _e1258)), _e696, vec3(max(_e1235, ((_e1225 * 0.84f) * (1f - exp((_e1228 * -0.3f))))))) * (1f - (_e1264 * (1f - (0.6f * _e1265))))) + (_e1271.xyz * (1f - (0.6f * _e1273)))) + ((((vec3<f32>(1f, 0.8f, 0.5f) * exp(((-(_e1307) * _e1307) - (_e1295 * 0.4f)))) * 0.3f) * (0.6f + _e1316)) * (1f - (0.8f * _e1319))));
let _e1324 = screenOf_f((&param_212));
return _e1324;
}
fn bsLocks_f(q_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var h_4: vec2<f32>;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var phi_7092_: i32;
phi_7092_ = 2i;
loop {
let _e577 = phi_7092_;
if (_e577 >= 0i) {
let _e580 = (*q_11)[1u];
let _e583 = (floor(_e580) - f32(_e577));
let _e585 = (*q_11)[0u];
let _e597 = ((_e585 + (0.37f * (_e583 - (floor((_e583 / 2f)) * 2f)))) + (0.13f * (_e583 - (floor((_e583 / 3f)) * 3f))));
let _e598 = floor(_e597);
param_213 = (vec2<f32>(_e598, (_e583 - (floor((_e583 / 211f)) * 211f))) + vec2<f32>(0.5f, 0.5f));
let _e605 = hash22_f((&param_213));
h_4 = _e605;
let _e606 = (*q_11)[1u];
let _e609 = h_4[0u];
let _e611 = ((_e606 - _e583) - (0.5f * _e609));
let _e612 = (_e611 * 0.45454544f);
let _e619 = h_4[1u];
let _e625 = ((0.52f * (1f - (_e612 * _e612))) - abs((((_e597 - _e598) - 0.5f) - (((_e619 - 0.5f) * 0.5f) * _e612))));
if ((_e612 > 0f) && (_e625 > 0f)) {
param_214 = 0f;
param_215 = 0.25f;
param_216 = _e625;
let _e631 = bsS_f((&param_214), (&param_215), (&param_216));
let _e635 = h_4[0u];
let _e639 = h_4[1u];
return vec2<f32>((((0.3f + (_e611 * 0.38636363f)) * (0.65f + (0.35f * _e631))) + (0.2f * (_e635 - 0.5f))), _e639);
}
continue;
} else {
break;
}
continuing {
phi_7092_ = (_e577 - 1i);
}
}
return vec2<f32>(0.2f, 0.5f);
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e571 = (*n_2);
return fract((sin((_e571 * 127.1f)) * 43758.547f));
}
fn bsTip_f(x_2: ptr<function, f32>) -> f32 {
var param_217: f32;
var phi_7091_: f32;
let _e572 = (*x_2);
let _e573 = floor(_e572);
let _e574 = (*x_2);
let _e575 = (_e574 - _e573);
param_217 = ((_e573 - (floor((_e573 / 997f)) * 997f)) + 3.7f);
let _e581 = hash11_f((&param_217));
let _e584 = (0.5f * fract((_e581 * 7.3f)));
let _e585 = (0.25f + _e584);
if (_e575 < _e585) {
phi_7091_ = (_e575 / _e585);
} else {
phi_7091_ = ((1f - _e575) / (0.75f - _e584));
}
let _e592 = phi_7091_;
return ((_e592 * _e592) * (0.3f + (0.7f * _e581)));
}
fn bsLimb_f(a_5: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, ra: ptr<function, f32>, rb: ptr<function, f32>) {
let _e574 = (*b_3);
let _e575 = (*a_5);
let _e576 = (_e574 - _e575);
let _e577 = bsQ;
let _e578 = (*a_5);
let _e579 = (_e577 - _e578);
let _e583 = clamp((dot(_e579, _e576) / dot(_e576, _e576)), 0f, 1f);
let _e584 = (*ra);
let _e585 = (*rb);
let _e587 = bsFat;
let _e590 = (mix(_e584, _e585, _e583) * (1f + (0.07f * _e587)));
let _e592 = (_e579 - (_e576 * _e583));
let _e594 = (_e590 * _e590);
let _e599 = exp((clamp((1f - (dot(_e592, _e592) / _e594)), -8f, 2f) * 7f));
let _e600 = bsW;
bsW = (_e600 + _e599);
let _e606 = bsG;
bsG = (_e606 - ((_e592 * (2f * _e599)) / vec2(_e594)));
return;
}
fn bsKeep_f(l: ptr<function, f32>, dep: ptr<function, f32>, C: ptr<function, vec2<f32>>, R: ptr<function, f32>, amp: ptr<function, f32>) {
var phi_1113_: bool;
let _e575 = bsG;
let _e576 = bsW;
let _e578 = (_e575 / vec2(_e576));
let _e579 = bsW;
let _e582 = bsMore;
let _e583 = ((log(_e579) * 0.14285715f) + _e582);
let _e584 = bsHair;
let _e585 = (*amp);
(*amp) = (_e585 * _e584);
let _e589 = (_e583 / max(length(_e578), 0.6f));
bsSd = _e589;
let _e590 = (_e583 > -3f);
phi_1113_ = _e590;
if _e590 {
let _e591 = (*amp);
let _e593 = bsPx;
phi_1113_ = (_e589 > ((-1.15f * _e591) - (2f * _e593)));
}
let _e598 = phi_1113_;
let _e599 = bsN;
let _e602 = bsFull;
if ((_e598 && (_e599 < 3i)) && !(_e602)) {
let _e605 = bsN;
bsD[_e605] = vec4<f32>(_e583, _e578.x, _e578.y, _e589);
let _e610 = bsN;
let _e611 = bsQ;
let _e612 = (*C);
let _e613 = (_e611 - _e612);
let _e614 = (*R);
let _e615 = (*l);
let _e616 = (*dep);
bsX[_e610] = vec4<f32>(_e613.x, _e613.y, _e614, (_e615 + _e616));
let _e622 = bsN;
let _e623 = (*amp);
bsA[_e622] = _e623;
let _e625 = bsN;
bsN = (_e625 + 1i);
let _e627 = bsPx;
let _e630 = (*l);
bsFull = ((_e589 > (3f * _e627)) && (_e630 != 1f));
}
return;
}
fn bsEll_f(x_3: ptr<function, f32>, y: ptr<function, f32>, a_6: ptr<function, f32>, b_4: ptr<function, f32>) {
let _e574 = bsQ;
let _e575 = (*x_3);
let _e576 = (*y);
let _e579 = (*a_6);
let _e580 = (*b_4);
let _e582 = ((_e574 - vec2<f32>(_e575, _e576)) / vec2<f32>(_e579, _e580));
let _e587 = exp((clamp((1f - dot(_e582, _e582)), -8f, 2f) * 7f));
let _e588 = bsW;
bsW = (_e588 + _e587);
let _e592 = (*a_6);
let _e593 = (*b_4);
let _e596 = bsG;
bsG = (_e596 - ((_e582 * (2f * _e587)) / vec2<f32>(_e592, _e593)));
return;
}
fn bsNew_f(p_5: ptr<function, vec2<f32>>, s_1: ptr<function, f32>) {
let _e573 = (*p_5)[0u];
let _e575 = (*p_5)[1u];
let _e577 = (*s_1);
bsQ = vec2<f32>(_e573, (-0.3f + ((_e575 + 0.3f) / (1f + _e577))));
bsW = 0f;
bsG = vec2<f32>(0f, 0f);
return;
}
fn bsShaggy_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec3<f32>;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec3<f32>;
var param_239: vec2<f32>;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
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
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: vec2<f32>;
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
var param_324: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: vec2<f32>;
var param_328: f32;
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
var bc: vec2<f32>;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: vec2<f32>;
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
var param_366: vec2<f32>;
var param_367: f32;
var param_368: f32;
var param_369: vec2<f32>;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: f32;
var param_384: vec2<f32>;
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
var param_399: f32;
var param_400: vec2<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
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
var nn: vec3<f32>;
var param_421: vec2<f32>;
var param_422: vec2<f32>;
var lk: vec2<f32>;
var param_423: vec2<f32>;
var param_424: vec2<f32>;
var param_425: vec2<f32>;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: vec2<f32>;
var param_433: f32;
var param_434: vec2<f32>;
var param_435: vec2<f32>;
var fh: vec2<f32>;
var param_436: vec2<f32>;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: vec2<f32>;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var h2_: vec2<f32>;
var param_456: vec2<f32>;
var sq: vec2<f32>;
var param_457: vec2<f32>;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var r_2: vec2<f32>;
var param_467: vec2<f32>;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: vec2<f32>;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: vec2<f32>;
var param_493: f32;
var param_494: vec2<f32>;
var param_495: f32;
var param_496: vec2<f32>;
var param_497: f32;
var param_498: f32;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: vec2<f32>;
var param_504: vec2<f32>;
var param_505: vec2<f32>;
var param_506: vec2<f32>;
var param_507: vec2<f32>;
var param_508: f32;
var param_509: f32;
var param_510: f32;
var q_12: vec2<f32>;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: f32;
var param_517: f32;
var param_518: f32;
var param_519: f32;
var param_520: f32;
var param_521: f32;
var param_522: f32;
var param_523: f32;
var param_524: f32;
var param_525: f32;
var param_526: f32;
var param_527: f32;
var param_528: f32;
var param_529: vec2<f32>;
var param_530: vec3<f32>;
var phi_7093_: f32;
var phi_7094_: vec3<f32>;
var phi_7114_: vec3<f32>;
var phi_7109_: f32;
var phi_7104_: f32;
var phi_7095_: i32;
var phi_7229_: f32;
var phi_7096_: i32;
var phi_2048_: bool;
var phi_7099_: f32;
var phi_7122_: f32;
var phi_7224_: f32;
var phi_7177_: vec3<f32>;
var phi_7129_: f32;
var phi_7123_: vec3<f32>;
var phi_7142_: vec4<f32>;
var phi_7126_: vec3<f32>;
var phi_7235_: f32;
var phi_7135_: f32;
var phi_7131_: vec3<f32>;
var phi_7137_: vec3<f32>;
var phi_7132_: f32;
var phi_7144_: vec3<f32>;
var phi_7145_: vec3<f32>;
var phi_7146_: f32;
var phi_7148_: f32;
var phi_7149_: f32;
var phi_7168_: vec3<f32>;
var phi_7228_: f32;
var phi_7215_: f32;
var phi_7196_: f32;
var phi_7195_: vec3<f32>;
var phi_7247_: vec3<f32>;
var phi_7246_: i32;
var phi_7248_: vec3<f32>;
var phi_7251_: vec3<f32>;
var phi_7249_: i32;
var phi_7254_: f32;
var phi_7252_: vec3<f32>;
var phi_7250_: vec3<f32>;
var local_23: vec3<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
let _e894 = given.uOwn[3i];
let _e896 = clamp(-(_e894), 0f, 1f);
bsFat = clamp(_e894, 0f, 1f);
let _e900 = given.uOwn[2i];
let _e902 = exp2((0.62f * _e900));
let _e903 = (*p_6);
let _e906 = bsTall;
(*p_6) = (mix(vec2<f32>(0.14f, -0.16f), _e903, vec2(_e902)) + vec2<f32>((0.12f * _e906), 0f));
let _e910 = bsTall;
let _e913 = (*p_6);
(*p_6) = (_e913 * (1f + (0.3f * _e910)));
let _e916 = bsTall;
let _e922 = given.uRes[1u];
bsPx = (((1.2f * _e902) * (1f + (0.3f * _e916))) / _e922);
let _e926 = given.uOwn[4i];
if (_e926 < 0f) {
phi_7093_ = mix(1f, 0.15f, -(_e926));
} else {
phi_7093_ = mix(1f, 2.6f, _e926);
}
let _e932 = phi_7093_;
bsHair = _e932;
let _e933 = bsBr;
let _e935 = given.uDrone;
let _e939 = bsUp;
let _e942 = (*p_6);
let _e944 = length((_e942 - vec2<f32>(0.228f, 0.122f)));
param_218 = vec3<f32>(0.7f, 0.62f, 0.52f);
param_219 = vec3<f32>(0.06f, 0.09f, 0.16f);
param_220 = vec3<f32>(0.66f, 0.7f, 0.7f);
let _e945 = bsHour_f((&param_218), (&param_219), (&param_220));
let _e946 = bsSun;
let _e953 = bsStorm;
let _e956 = ((_e945 + ((_e946 * 0.5f) * exp((_e944 * -3f)))) * (1f - (0.5f * _e953)));
param_221 = vec3<f32>(0.95f, 0.76f, 0.54f);
param_222 = vec3<f32>(0.07f, 0.1f, 0.18f);
param_223 = vec3<f32>(0.72f, 0.76f, 0.74f);
let _e957 = bsHour_f((&param_221), (&param_222), (&param_223));
param_224 = vec3<f32>(0.3f, 0.43f, 0.52f);
param_225 = vec3<f32>(0.015f, 0.025f, 0.07f);
param_226 = vec3<f32>(0.2f, 0.4f, 0.62f);
let _e958 = bsHour_f((&param_224), (&param_225), (&param_226));
param_227 = 0f;
param_228 = 0.5f;
let _e960 = (*p_6)[1u];
param_229 = _e960;
let _e961 = bsS_f((&param_227), (&param_228), (&param_229));
let _e965 = (*p_6)[0u];
let _e968 = given.uTravel;
let _e971 = (*p_6)[1u];
param_230 = vec2<f32>(((_e965 * 1.7f) + (_e968 * 0.01f)), (_e971 * 9f));
let _e974 = noise_f((&param_230));
let _e976 = (*p_6)[0u];
let _e980 = (*p_6)[1u];
param_231 = vec2<f32>(((_e976 * 4.1f) + (_e968 * 0.014f)), ((_e980 * 21f) + 5f));
let _e984 = noise_f((&param_231));
let _e986 = ((0.6f * _e974) + (0.4f * _e984));
param_232 = 0.45f;
param_233 = 0.8f;
param_234 = _e986;
let _e988 = bsS_f((&param_232), (&param_233), (&param_234));
let _e995 = bsStorm;
param_235 = -0.02f;
param_236 = 0.2f;
let _e996 = (*p_6)[1u];
param_237 = _e996;
let _e997 = bsS_f((&param_235), (&param_236), (&param_237));
let _e1001 = mix(mix(mix(_e957, _e958, vec3(_e961)), (_e957 * 1.15f), vec3((_e988 * 0.5f))), (vec3<f32>(0.05f, 0.062f, 0.08f) * (0.6f + (0.9f * _e986))), vec3(((_e995 * _e997) * 0.92f)));
let _e1002 = (*p_6);
let _e1005 = length(((_e1002 - vec2<f32>(0.228f, 0.122f)) * vec2<f32>(0.7f, 1f)));
let _e1008 = given.uOwn[7i];
let _e1009 = (_e1008 < 0f);
phi_7094_ = _e1001;
if _e1009 {
let _e1010 = (*p_6)[1u];
param_238 = _e1001;
let _e1012 = (*p_6);
param_239 = _e1012;
param_240 = (_e1010 - 0.02f);
bsStars_f((&param_238), (&param_239), (&param_240));
let _e1013 = param_238;
phi_7094_ = _e1013;
}
let _e1015 = phi_7094_;
let _e1016 = bsSun;
let _e1017 = bsStorm;
let _e1029 = bsPx;
param_241 = 0.034f;
param_242 = (0.034f - (2f * _e1029));
param_243 = _e944;
let _e1032 = bsS_f((&param_241), (&param_242), (&param_243));
let _e1037 = (*p_6)[0u];
let _e1038 = (*p_6)[1u];
let _e1041 = ((_e1037 + (0.4f * _e1038)) * 13f);
let _e1042 = (*p_6)[0u];
let _e1046 = (*p_6)[1u];
param_244 = vec2<f32>(((_e1042 * 2.6f) + (_e968 * 0.02f)), (_e1046 * 14f));
let _e1049 = noise_f((&param_244));
let _e1050 = (*p_6)[0u];
let _e1052 = (*p_6)[1u];
param_245 = vec2<f32>((_e1050 * 26f), (_e1052 * 150f));
let _e1055 = noise_f((&param_245));
let _e1064 = bsDay;
param_246 = 0.06f;
param_247 = 0f;
param_248 = abs((fract(_e1041) - 0.5f));
let _e1071 = bsS_f((&param_246), (&param_247), (&param_248));
let _e1075 = bsWin;
let _e1079 = bsSun;
param_249 = 0.3f;
param_250 = 0.46f;
let _e1082 = (*p_6)[0u];
param_251 = _e1082;
let _e1083 = bsS_f((&param_249), (&param_250), (&param_251));
param_252 = -0.24f;
param_253 = -0.2f;
let _e1086 = (*p_6)[1u];
param_254 = _e1086;
let _e1087 = bsS_f((&param_252), (&param_253), (&param_254));
let _e1092 = bsNi;
param_255 = vec3<f32>(0.2f, 0.26f, 0.24f);
param_256 = vec3<f32>(0.03f, 0.05f, 0.08f);
param_257 = vec3<f32>(0.22f, 0.3f, 0.28f);
let _e1097 = bsHour_f((&param_255), (&param_256), (&param_257));
param_258 = 0.35f;
param_259 = 0.8f;
param_260 = _e1049;
let _e1098 = bsS_f((&param_258), (&param_259), (&param_260));
param_261 = -0.12f;
param_262 = -0.35f;
let _e1100 = (*p_6)[1u];
param_263 = _e1100;
let _e1101 = bsS_f((&param_261), (&param_262), (&param_263));
param_264 = 0.4f;
param_265 = 0.56f;
let _e1105 = (*p_6)[0u];
param_266 = _e1105;
let _e1106 = bsS_f((&param_264), (&param_265), (&param_266));
param_267 = -0.02f;
param_268 = -0.16f;
let _e1107 = (*p_6)[1u];
param_269 = _e1107;
let _e1108 = bsS_f((&param_267), (&param_268), (&param_269));
param_270 = 0.44f;
param_271 = 0.58f;
let _e1109 = (*p_6)[0u];
param_272 = _e1109;
let _e1110 = bsS_f((&param_270), (&param_271), (&param_272));
param_273 = 0.25f;
param_274 = 0.4f;
let _e1112 = (*p_6)[0u];
param_275 = _e1112;
let _e1113 = bsS_f((&param_273), (&param_274), (&param_275));
param_276 = -0.33f;
param_277 = -0.44f;
let _e1114 = (*p_6)[1u];
param_278 = _e1114;
let _e1115 = bsS_f((&param_276), (&param_277), (&param_278));
let _e1117 = max((_e1108 * _e1110), (_e1113 * _e1115));
let _e1118 = (*p_6)[1u];
param_279 = 0.02f;
param_280 = -0.02f;
param_281 = (_e1118 + 0.2f);
let _e1120 = bsS_f((&param_279), (&param_280), (&param_281));
let _e1122 = (_e1120 * (1f - _e1106));
let _e1124 = (1f - _e1117);
let _e1126 = (1f - ((1f - _e1122) * _e1124));
let _e1133 = (((((mix((mix(mix(((mix(vec3<f32>(0.16f, 0.24f, 0.05f), vec3<f32>(0.34f, 0.36f, 0.12f), vec3(_e1055)) * (0.75f + (0.25f * sin((floor(_e1041) * 4f))))) * (0.7f + (0.5f * _e1064))), vec3<f32>(0.05f, 0.05f, 0.04f), vec3((0.6f * _e1071))), vec3<f32>(0.6f, 0.6f, 0.6f), vec3((_e1075 * 0.8f))) + (_e1079 * 0.1f)), _e956, vec3(((0.08f + (0.45f * _e1083)) + (0.25f * _e1087)))) * (1f - (0.7f * _e1092))) * _e1122) * _e1124) + (mix((_e956 * 0.8f), _e1097, vec3(((_e1098 * 0.7f) * _e1101))) * _e1117)) / vec3(max(_e1126, 0.001f)));
let _e1134 = bsFat;
let _e1138 = (((_e1134 * 0.2f) - (_e896 * 0.28f)) + ((_e933 * (0.016f + (0.018f * _e935))) + (0.05f * _e939)));
let _e1140 = given.uTime;
let _e1142 = (_e1140 * 0.34906587f);
bsN = 0i;
bsFull = false;
bsMore = 0f;
let _e1143 = bsFat;
let _e1145 = (1f + (0.07f * _e1143));
let _e1147 = given.uHits;
let _e1149 = (1f - _e1147);
let _e1150 = ((0.07f * _e1147) * _e1149);
let _e1151 = (*p_6);
param_282 = _e1151;
param_283 = 0f;
bsNew_f((&param_282), (&param_283));
param_284 = 0.86f;
param_285 = -0.78f;
param_286 = 0.62f;
param_287 = 0.36f;
bsEll_f((&param_284), (&param_285), (&param_286), (&param_287));
param_288 = 0.5f;
param_289 = -0.86f;
param_290 = 0.3f;
param_291 = 0.3f;
bsEll_f((&param_288), (&param_289), (&param_290), (&param_291));
param_292 = 0f;
param_293 = 0.2f;
param_294 = vec2<f32>(0.86f, -1.28f);
param_295 = 0.9f;
param_296 = 0.03f;
bsKeep_f((&param_292), (&param_293), (&param_294), (&param_295), (&param_296));
let _e1153 = (*p_6);
param_297 = _e1153;
param_298 = (0.7f * _e1138);
bsNew_f((&param_297), (&param_298));
param_299 = vec2<f32>(0.05f, -0.06f);
param_300 = vec2<f32>(0.66f, -0.21f);
param_301 = 0.13f;
param_302 = 0.1f;
bsLimb_f((&param_299), (&param_300), (&param_301), (&param_302));
param_303 = vec2<f32>(0.66f, -0.21f);
param_304 = vec2<f32>(-0.16f, -0.8f);
param_305 = 0.105f;
param_306 = 0.085f;
bsLimb_f((&param_303), (&param_304), (&param_305), (&param_306));
let _e1154 = bsW;
bsArmF = (log(_e1154) * 0.14285715f);
param_307 = 1f;
param_308 = 0.13f;
param_309 = vec2<f32>(0.2f, -8f);
param_310 = 8f;
param_311 = 0.024f;
bsKeep_f((&param_307), (&param_308), (&param_309), (&param_310), (&param_311));
let _e1158 = (*p_6);
param_312 = _e1158;
param_313 = (0.6f * _e1138);
bsNew_f((&param_312), (&param_313));
param_314 = -0.66f;
param_315 = -0.43f;
param_316 = (0.36f * _e1145);
param_317 = 0.28f;
bsEll_f((&param_314), (&param_315), (&param_316), (&param_317));
param_318 = -0.41f;
param_319 = -0.59f;
param_320 = 0.28f;
param_321 = 0.17f;
bsEll_f((&param_318), (&param_319), (&param_320), (&param_321));
param_322 = 2f;
param_323 = 0.22f;
param_324 = vec2<f32>(-0.62f, -0.88f);
param_325 = 0.46f;
param_326 = 0.026f;
bsKeep_f((&param_322), (&param_323), (&param_324), (&param_325), (&param_326));
let _e1160 = (*p_6);
param_327 = _e1160;
param_328 = _e1138;
bsNew_f((&param_327), (&param_328));
param_329 = -0.86f;
param_330 = -0.12f;
param_331 = (0.52f * _e1145);
param_332 = 0.5f;
bsEll_f((&param_329), (&param_330), (&param_331), (&param_332));
param_333 = -0.36f;
param_334 = -0.2f;
param_335 = (0.4f * _e1145);
param_336 = 0.44f;
bsEll_f((&param_333), (&param_334), (&param_335), (&param_336));
param_337 = -0.02f;
param_338 = -0.1f;
param_339 = (0.23f * _e1145);
param_340 = 0.23f;
bsEll_f((&param_337), (&param_338), (&param_339), (&param_340));
let _e1164 = bsQ;
let _e1165 = (_e1164 - vec2<f32>(-0.35f, -0.75f));
bc = _e1165;
let _e1166 = length(_e1165);
let _e1168 = bc[0u];
let _e1170 = bc[1u];
let _e1171 = atan2(_e1168, _e1170);
let _e1172 = (_e1171 * 0.9f);
let _e1178 = (fract((((_e1171 * 0.45f) + 0.5f) + (_e1140 * 0.11f))) - 0.5f);
let _e1181 = given.uPhrase;
let _e1185 = (_e1181 * exp(((_e1178 * -6f) * (6f * _e1178))));
param_341 = ((_e1172 + 0.7f) * 0.7692308f);
let _e1188 = band_f((&param_341));
let _e1190 = given.uEnergy;
let _e1191 = (_e1188 * _e1190);
param_342 = 0.5f;
param_343 = 0.8f;
param_344 = _e1166;
let _e1198 = bsS_f((&param_342), (&param_343), (&param_344));
bsMore = (((0.13f * _e896) * (0.5f + (0.5f * cos((_e1171 * 54f))))) * _e1198);
param_345 = 3f;
param_346 = 0.34f;
param_347 = vec2<f32>(-0.35f, -0.75f);
param_348 = 0.9f;
param_349 = (0.03f * ((1f + (1.8f * _e1191)) + (0.7f * _e1185)));
bsKeep_f((&param_345), (&param_346), (&param_347), (&param_348), (&param_349));
bsMore = 0f;
let _e1205 = bsSd;
let _e1207 = (*p_6);
param_350 = _e1207;
param_351 = (0.4f * _e1138);
bsNew_f((&param_350), (&param_351));
param_352 = 0.47f;
param_353 = -0.06f;
param_354 = 0.2f;
param_355 = 0.165f;
bsEll_f((&param_352), (&param_353), (&param_354), (&param_355));
param_356 = 0.64f;
param_357 = -0.14f;
param_358 = 0.14f;
param_359 = 0.12f;
bsEll_f((&param_356), (&param_357), (&param_358), (&param_359));
param_360 = 0.61f;
param_361 = (0.06f + _e1150);
param_362 = 0.045f;
param_363 = (0.06f + (0.5f * _e1150));
bsEll_f((&param_360), (&param_361), (&param_362), (&param_363));
param_364 = 4f;
param_365 = 0.19f;
param_366 = vec2<f32>(0.45f, -0.36f);
param_367 = 0.4f;
param_368 = 0.022f;
bsKeep_f((&param_364), (&param_365), (&param_366), (&param_367), (&param_368));
let _e1214 = (0.6f + _e935);
let _e1216 = (*p_6);
param_369 = _e1216;
param_370 = ((0.02f * sin((_e1142 - 0.7f))) * _e1214);
bsNew_f((&param_369), (&param_370));
param_371 = 0.9f;
param_372 = -0.08f;
param_373 = 0.28f;
param_374 = 0.2f;
bsEll_f((&param_371), (&param_372), (&param_373), (&param_374));
param_375 = 1.14f;
param_376 = -0.11f;
param_377 = 0.16f;
param_378 = 0.16f;
bsEll_f((&param_375), (&param_376), (&param_377), (&param_378));
param_379 = 5f;
param_380 = 0.16f;
param_381 = vec2<f32>(0.93f, -6f);
param_382 = 6f;
param_383 = 0.011f;
bsKeep_f((&param_379), (&param_380), (&param_381), (&param_382), (&param_383));
let _e1221 = (*p_6);
param_384 = _e1221;
param_385 = ((0.02f * sin((_e1142 - 1.5f))) * _e1214);
bsNew_f((&param_384), (&param_385));
param_386 = 0.55f;
param_387 = 0.035f;
param_388 = 0.17f;
param_389 = 0.13f;
bsEll_f((&param_386), (&param_387), (&param_388), (&param_389));
param_390 = 0.73f;
param_391 = 0.01f;
param_392 = 0.11f;
param_393 = 0.1f;
bsEll_f((&param_390), (&param_391), (&param_392), (&param_393));
param_394 = 0.83f;
param_395 = 0.02f;
param_396 = 0.02f;
param_397 = 0.05f;
bsEll_f((&param_394), (&param_395), (&param_396), (&param_397));
param_398 = 6f;
param_399 = 0.1f;
param_400 = vec2<f32>(0.6f, -6f);
param_401 = 6f;
param_402 = 0.007f;
bsKeep_f((&param_398), (&param_399), (&param_400), (&param_401), (&param_402));
let _e1222 = (*p_6)[0u];
let _e1224 = given.uLoop;
let _e1226 = (_e1222 - mix(-1.3f, 1.3f, _e1224));
param_403 = 0f;
param_404 = 0.12f;
param_405 = _e1224;
let _e1232 = bsS_f((&param_403), (&param_404), (&param_405));
param_406 = 1f;
param_407 = 0.88f;
param_408 = _e1224;
let _e1234 = bsS_f((&param_406), (&param_407), (&param_408));
let _e1236 = (1f - (((0.5f * exp(((_e1226 * -2.2f) * (_e1226 * 2.2f)))) * _e1232) * _e1234));
phi_7114_ = vec3<f32>(0f, 0f, 0f);
phi_7109_ = _e1126;
phi_7104_ = 1f;
phi_7095_ = 0i;
phi_7229_ = 0f;
loop {
let _e1238 = phi_7114_;
let _e1240 = phi_7109_;
let _e1242 = phi_7104_;
let _e1244 = phi_7095_;
let _e1246 = phi_7229_;
phi_7228_ = _e1246;
phi_7215_ = _e1240;
phi_7196_ = _e1242;
phi_7195_ = _e1238;
if (_e1244 < 3i) {
let _e1248 = bsN;
if (_e1244 < _e1248) {
let _e1252 = bsX[_e1244][3u];
phi_7096_ = i32(floor(_e1252));
} else {
phi_7096_ = 9i;
}
let _e1256 = phi_7096_;
let _e1257 = (_e1256 > 8i);
phi_2048_ = _e1257;
if !(_e1257) {
let _e1260 = given.uVar;
phi_2048_ = (_e1260 > 0.5f);
}
let _e1263 = phi_2048_;
if _e1263 {
phi_7228_ = _e1246;
phi_7215_ = _e1240;
phi_7196_ = _e1242;
phi_7195_ = _e1238;
break;
}
let _e1266 = bsD[_e1244][0u];
let _e1269 = bsD[_e1244][3u];
let _e1272 = bsX[_e1244][3u];
let _e1273 = fract(_e1272);
let _e1275 = bsA[_e1244];
let _e1277 = bsX[_e1244];
let _e1279 = length(_e1277.xy);
let _e1282 = bsX[_e1244][0u];
let _e1285 = bsX[_e1244][1u];
let _e1289 = bsX[_e1244][2u];
let _e1290 = (atan2(_e1282, _e1285) * _e1289);
let _e1292 = bsD[_e1244];
let _e1293 = _e1292.yz;
let _e1294 = (*p_6);
let _e1295 = (vec2<f32>(0.228f, 0.122f) - _e1294);
let _e1296 = (_e1256 == 1i);
phi_7099_ = _e1290;
if _e1296 {
let _e1297 = (*p_6)[1u];
let _e1299 = (*p_6)[0u];
param_409 = -0.04f;
param_410 = 0.14f;
param_411 = (_e1299 - 0.66f);
let _e1301 = bsS_f((&param_409), (&param_410), (&param_411));
phi_7099_ = (_e1290 + ((_e1297 + 0.21f) * _e1301));
}
let _e1305 = phi_7099_;
let _e1312 = given.uTexture;
let _e1314 = (_e1305 * 9f);
let _e1323 = (_e1305 + (((0.9f + (0.5f * sin(((_e1305 * 5f) + 1f)))) + ((0.5f * _e1312) * sin((_e1314 - (_e1140 * 0.8f))))) * clamp(-(_e1269), -0.02f, 0.1f)));
param_412 = (_e1323 * 42f);
let _e1325 = bsTip_f((&param_412));
param_413 = ((_e1323 * 105f) + 7f);
let _e1329 = bsTip_f((&param_413));
param_414 = ((_e1323 * 190f) + 3f);
let _e1334 = bsTip_f((&param_414));
let _e1339 = bsPx;
param_415 = -1f;
param_416 = 1f;
param_417 = ((_e1269 + (_e1275 * (((0.5f * _e1325) + (0.32f * _e1329)) + (0.3f * _e1334)))) / (_e1339 * (1f + (_e1275 * 90f))));
let _e1344 = bsS_f((&param_415), (&param_416), (&param_417));
phi_7122_ = _e1344;
if _e1296 {
let _e1345 = (*p_6)[0u];
let _e1346 = (*p_6)[1u];
param_418 = 0f;
param_419 = 0.2f;
param_420 = (_e1345 + (3f * max((-0.24f - _e1346), 0f)));
let _e1352 = bsS_f((&param_418), (&param_419), (&param_420));
phi_7122_ = (_e1344 * _e1352);
}
let _e1355 = phi_7122_;
let _e1356 = (_e1256 > 3i);
phi_7224_ = _e1240;
phi_7177_ = _e1238;
phi_7129_ = _e1242;
if _e1356 {
phi_7224_ = 0f;
phi_7177_ = (_e1238 + (_e1133 * (_e1242 * _e1240)));
phi_7129_ = (_e1242 * (1f - _e1240));
}
let _e1363 = phi_7224_;
let _e1365 = phi_7177_;
let _e1367 = phi_7129_;
let _e1370 = (_e1293 * (-0.5f * _e1273));
let _e1371 = sqrt(max(_e1266, 0f));
let _e1376 = normalize(vec3<f32>(_e1370.x, _e1370.y, (_e1371 + 0.02f)));
nn = _e1376;
let _e1379 = (((0.7f * _e1273) * _e1371) - _e1279);
param_421 = vec2<f32>((_e1305 * 7f), (_e1379 * 5f));
let _e1383 = noise_f((&param_421));
let _e1389 = bsHair;
param_422 = vec2<f32>((_e1314 + 4f), ((_e1379 * 6f) + (3f * sin((_e1140 * 0.04f)))));
let _e1401 = noise_f((&param_422));
let _e1406 = ((_e1305 + ((0.05f * sin(((_e1379 * 9f) + (_e1305 * 4f)))) * (0.6f + (0.4f * _e1389)))) + ((_e1401 - 0.5f) * (0.012f + (0.02f * _e1312))));
let _e1408 = bsHair;
param_423 = vec2<f32>((_e1406 * 62f), (_e1379 * mix(46f, 24f, clamp((_e1408 * 0.55f), 0f, 1f))));
let _e1414 = bsLocks_f((&param_423));
lk = _e1414;
param_424 = vec2<f32>((_e1406 * 420f), (_e1379 * 16f));
let _e1418 = noise_f((&param_424));
let _e1420 = lk[0u];
let _e1429 = lk[1u];
param_425 = vec2<f32>((_e1305 * 11f), ((_e1379 * 13f) + 20f));
let _e1440 = noise_f((&param_425));
param_426 = 0.6f;
param_427 = 0.95f;
param_428 = _e1440;
let _e1441 = bsS_f((&param_426), (&param_427), (&param_428));
let _e1445 = lk[1u];
let _e1448 = bsAut;
let _e1452 = bsWin;
let _e1453 = lk[0u];
let _e1455 = nn[1u];
param_429 = 0.1f;
param_430 = 0.75f;
param_431 = (_e1453 + (0.5f * _e1455));
let _e1458 = bsS_f((&param_429), (&param_430), (&param_431));
let _e1461 = mix(mix(mix(mix(vec3<f32>(0.045f, 0.1f, 0.028f), vec3<f32>(0.135f, 0.2f, 0.05f), vec3(clamp((((_e1429 * 0.9f) + _e1383) - 0.5f), 0f, 1f))), vec3<f32>(0.24f, 0.22f, 0.11f), vec3((_e1441 * 0.6f))), mix(vec3<f32>(0.26f, 0.09f, 0.025f), vec3<f32>(0.36f, 0.2f, 0.05f), vec3(_e1445)), vec3((_e1448 * 0.85f))), vec3<f32>(0.62f, 0.64f, 0.66f), vec3((_e1452 * _e1458)));
let _e1464 = given.uOwn[6i];
let _e1465 = (_e1464 > 0f);
local_24 = _e1363;
phi_7123_ = _e1461;
if _e1465 {
let _e1471 = lk[1u];
param_432 = vec2<f32>(((_e1305 * 4.6f) + select(0f, 0.8f, _e1296)), (_e1379 * 3f));
param_433 = ((0.28f * (_e1471 - 0.5f)) + (0.12f * _e1418));
let _e1476 = bsStripes_f((&param_432), (&param_433));
phi_7123_ = mix(_e1461, _e1476, vec3((0.94f * clamp(_e1464, 0f, 1f))));
}
let _e1482 = phi_7123_;
let _e1483 = (_e1464 < 0f);
phi_7142_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_7126_ = _e1482;
if _e1483 {
param_434 = vec2<f32>((_e1406 * 13f), (_e1379 * 11f));
let _e1487 = bsSpots_f((&param_434));
let _e1489 = clamp(-(_e1464), 0f, 1f);
phi_7142_ = ((_e1487 * _e1489) * _e1355);
phi_7126_ = (_e1482 * (1f - (0.6f * _e1489)));
}
let _e1496 = phi_7142_;
let _e1498 = phi_7126_;
let _e1499 = (*p_6)[0u];
let _e1502 = (*p_6)[1u];
param_435 = vec2<f32>(((_e1499 + 0.85f) * 0.8333333f), clamp((0.75f - (_e1502 * 1.4f)), 0f, 1f));
let _e1507 = piece_f((&param_435));
let _e1509 = (vec2<f32>(_e1305, _e1279) * 105f);
let _e1510 = floor(_e1509);
param_436 = (_e1510 - (floor((_e1510 / vec2<f32>(997f, 997f))) * vec2<f32>(997f, 997f)));
let _e1515 = hash22_f((&param_436));
fh = _e1515;
param_437 = 0.3f;
param_438 = 0.12f;
param_439 = length((((_e1509 - _e1510) - vec2<f32>(0.3f, 0.3f)) - (_e1515 * 0.4f)));
let _e1521 = bsS_f((&param_437), (&param_438), (&param_439));
let _e1523 = fh[0u];
let _e1528 = (*p_6);
param_440 = (_e1528 * 13f);
let _e1530 = noise_f((&param_440));
param_441 = 0.4f;
param_442 = 0.75f;
param_443 = _e1530;
let _e1531 = bsS_f((&param_441), (&param_442), (&param_443));
phi_7235_ = _e1246;
phi_7135_ = _e1236;
phi_7131_ = _e1498;
if (_e1256 == 3i) {
let _e1536 = given.uKind[0i];
let _e1548 = given.uKind[3i];
let _e1552 = bsSun;
let _e1557 = lk[0u];
param_444 = -0.16f;
param_445 = 0f;
param_446 = _e1205;
let _e1559 = bsS_f((&param_444), (&param_445), (&param_446));
let _e1563 = bsArmF;
let _e1565 = clamp(-(_e1563), 0f, 1f);
phi_7235_ = (_e1367 * _e1355);
phi_7135_ = (_e1236 * (1f - (0.6f * exp((_e1565 * -2.5f)))));
phi_7131_ = (_e1498 + ((((((_e1536 * _e935) * 0.09f) * _e1190) + ((_e1507.xyz * vec3<f32>(1f, 0.6f, 0.95f)) * (0.05f + (0.9f * ((_e1521 * step(0.45f, fract((_e1523 * 7f)))) * _e1531))))) + ((_e1548 * _e1185) * 0.1f)) + (((((_e1552 * 0.12f) + (_e1498 * 0.5f)) * _e1191) * _e1557) * _e1559)));
}
let _e1574 = phi_7235_;
let _e1576 = phi_7135_;
let _e1578 = phi_7131_;
local_26 = _e1574;
phi_7137_ = _e1578;
if _e1296 {
let _e1581 = given.uKind[2i];
phi_7137_ = (_e1578 + (((_e1581 * _e1312) * 0.1f) * _e1190));
}
let _e1587 = phi_7137_;
let _e1588 = (_e1256 == 0i);
if _e1588 {
phi_7132_ = 0.55f;
} else {
phi_7132_ = select(1f, 0.8f, (_e1256 == 2i));
}
let _e1592 = phi_7132_;
let _e1594 = length(_e1295);
let _e1605 = (0.5f + (0.5f * dot((-(_e1293) / vec2(max(length(_e1293), 0.001f))), (_e1295 / vec2(max(_e1594, 0.001f))))));
let _e1606 = nn[1u];
let _e1608 = (0.5f + (0.5f * _e1606));
let _e1613 = bsNi;
let _e1617 = bsDay;
param_447 = -0.5f;
param_448 = 0.15f;
let _e1624 = (*p_6)[1u];
param_449 = _e1624;
let _e1625 = bsS_f((&param_447), (&param_448), (&param_449));
let _e1629 = bsSun;
let _e1630 = bsDay;
let _e1638 = bsDay;
let _e1644 = max(_e1269, 0f);
let _e1645 = bsSun;
let _e1656 = lk[0u];
let _e1669 = given.uPad;
let _e1673 = given.uCue;
let _e1680 = (((_e1587 * ((mix(0.6f, _e1420, 0.95f) * (0.65f + (0.7f * _e1418))) * (0.45f + (1.1f * _e1383)))) * (((((mix(mix(vec3<f32>(0.16f, 0.24f, 0.32f), vec3<f32>(0.8f, 0.78f, 0.7f), vec3(((_e1608 * _e1608) * _e1608))), vec3<f32>(0.06f, 0.09f, 0.17f), vec3((_e1613 * 0.8f))) * (1f + (0.8f * _e1617))) * 1.15f) * (_e1576 * _e1592)) * (0.5f + (0.5f * _e1625))) + ((_e1629 * clamp(dot(_e1376, normalize(vec3<f32>(0.5f, 0.55f, ((0.65f * _e1630) + 0.05f)))), 0f, 1f)) * (0.9f + (1.2f * _e1638))))) + ((((((_e1645 * (((exp((_e1644 * -60f)) * (0.45f + (0.8f * _e1418))) * 1.5f) + ((0.12f * exp((_e1644 * -12f))) * _e1656))) * _e1605) * _e1605) * (0.25f + (1.7f * exp((_e1594 * -2f))))) * ((0.7f + (0.6f * _e1669)) + (0.7f * _e1673))) * (vec3<f32>(1f, 1f, 1f) + (_e1587 * 2f))));
phi_7144_ = _e1680;
if _e1465 {
let _e1681 = (*p_6);
let _e1685 = (length((_e1681 - vec2<f32>(0.1f, 0f))) - (0.8f * _e1149));
phi_7144_ = (_e1680 + ((((_e1680 * clamp(_e1464, 0f, 1f)) * _e1147) * 1.1f) * exp(((_e1685 * -5f) * (_e1685 * 5f)))));
}
let _e1697 = phi_7144_;
phi_7145_ = _e1697;
if _e1483 {
let _e1699 = lk[0u];
phi_7145_ = (_e1697 + ((_e1496.xyz * (0.5f + (0.9f * _e1699))) * select(1f, 0.35f, _e1588)));
}
let _e1707 = phi_7145_;
let _e1708 = (*p_6);
let _e1712 = (length((_e1708 - vec2<f32>(0.6f, 0.06f))) - (0.9f * _e1149));
let _e1716 = bsSun;
let _e1719 = given.uKind[4i];
let _e1727 = (_e1707 + (((((_e1707 * 2.6f) + vec3<f32>(0.07f, 0.07f, 0.07f)) * mix(_e1716, _e1719, vec3<f32>(0.4f, 0.4f, 0.4f))) * _e1147) * exp(((_e1712 * -9f) * (_e1712 * 9f)))));
phi_7168_ = _e1727;
if _e1356 {
let _e1728 = (_e1256 == 5i);
let _e1732 = given.uKind[select(1i, 3i, _e1728)];
if _e1728 {
phi_7146_ = _e1181;
} else {
phi_7146_ = (_e1669 * step(5f, f32(_e1256)));
}
let _e1737 = phi_7146_;
let _e1744 = (_e1256 == 4i);
if _e1744 {
phi_7148_ = 0.12f;
} else {
phi_7148_ = select(0.82f, 0.6f, _e1728);
}
let _e1747 = phi_7148_;
if _e1744 {
param_450 = -0.06f;
param_451 = -0.31f;
let _e1750 = (*p_6)[1u];
param_452 = _e1750;
let _e1751 = bsS_f((&param_450), (&param_451), (&param_452));
phi_7149_ = (0.4f * _e1751);
} else {
let _e1753 = (*p_6)[1u];
param_453 = 0.05f;
param_454 = -0.16f;
param_455 = ((_e1753 - (0.02f * _e1049)) + select(0f, 0.07f, _e1728));
let _e1758 = bsS_f((&param_453), (&param_454), (&param_455));
phi_7149_ = (0.85f * _e1758);
}
let _e1761 = phi_7149_;
phi_7168_ = mix(mix(_e1727, mix(mix(vec3<f32>(0.3f, 0.38f, 0.46f), _e956, vec3<f32>(0.4f, 0.4f, 0.4f)), (_e1732 * _e1732), vec3(((0.5f * _e1737) * _e1190))), vec3(_e1747)), _e956, vec3(_e1761));
}
let _e1765 = phi_7168_;
let _e1768 = (_e1365 + (_e1765 * (_e1367 * _e1355)));
let _e1770 = (_e1367 * (1f - _e1355));
local_23 = _e1768;
local_25 = _e1770;
if ((_e1770 < 0.01f) || (_e1244 == 2i)) {
phi_7228_ = _e1574;
phi_7215_ = _e1363;
phi_7196_ = _e1770;
phi_7195_ = _e1768;
break;
}
continue;
} else {
break;
}
continuing {
let _e2341 = local_23;
phi_7114_ = _e2341;
let _e2344 = local_24;
phi_7109_ = _e2344;
let _e2347 = local_25;
phi_7104_ = _e2347;
phi_7095_ = (_e1244 + 1i);
let _e2351 = local_26;
phi_7229_ = _e2351;
}
}
let _e1776 = phi_7228_;
let _e1778 = phi_7215_;
let _e1780 = phi_7196_;
let _e1782 = phi_7195_;
let _e1789 = vec2<f32>((_e1171 * 16.199999f), (_e1166 * 22f));
let _e1790 = floor(_e1789);
param_456 = (_e1790 + vec2<f32>(3f, 3f));
let _e1792 = hash22_f((&param_456));
h2_ = _e1792;
let _e1798 = h2_[0u];
let _e1804 = ((((_e1789 - _e1790) - vec2<f32>(0.3f, 0.3f)) - (_e1792 * 0.4f)) - vec2<f32>(((select(-0.25f, 0.25f, (_e1798 > 0.5f)) * _e1147) * _e1149), 0f));
sq = (_e1804 * vec2<f32>(0.055555556f, 0.045454547f));
param_457 = ((_e1790 * 0.45f) + vec2<f32>(2f, 2f));
let _e1808 = noise_f((&param_457));
let _e1810 = h2_[0u];
let _e1814 = (*p_6);
param_458 = 0f;
param_459 = 0.05f;
param_460 = ((((0.3f * _e1808) + (0.16f * _e1810)) - 0.17f) - (0.35f * length(((_e1814 - vec2<f32>(-0.1f, 0.04f)) * vec2<f32>(1f, 2f)))));
let _e1820 = bsS_f((&param_458), (&param_459), (&param_460));
param_461 = 0.02f;
param_462 = 0.05f;
param_463 = _e1205;
let _e1822 = bsS_f((&param_461), (&param_462), (&param_463));
let _e1824 = bsSun;
let _e1829 = sq[1u];
let _e1833 = bsNi;
let _e1837 = bsPx;
let _e1842 = bsPx;
param_464 = _e1842;
param_465 = -(_e1837);
param_466 = (length((_e1804 * vec2<f32>(0.041666668f, 0.05227273f))) - 0.0034f);
let _e1843 = bsS_f((&param_464), (&param_465), (&param_466));
let _e1847 = -(_e1205);
phi_7247_ = mix((_e1782 + (mix((_e1015 + (_e1016 * ((((0.5f * (1f - (0.5f * _e1017))) * exp((_e1005 * -2.5f))) + (1.6f * exp((_e1005 * -9f)))) + (5f * _e1032)))), _e1133, vec3(_e1778)) * _e1780)), (((vec3<f32>(0.75f, 0.72f, 0.64f) + ((_e1824 * 0.5f) * _e1147)) * (0.65f + (70f * _e1829))) * (1f - (0.7f * _e1833))), vec3((((_e1776 * _e1820) * _e1822) * _e1843)));
phi_7246_ = select(1i, -1i, ((_e1847 > -0.01f) && (_e1847 < 0.1f)));
loop {
let _e1855 = phi_7247_;
let _e1857 = phi_7246_;
phi_7248_ = _e1855;
if (_e1857 <= 1i) {
let _e1860 = (floor((_e1171 * 30.599998f)) + f32(_e1857));
param_467 = vec2<f32>(_e1860, 4f);
let _e1862 = hash22_f((&param_467));
r_2 = _e1862;
let _e1865 = r_2[0u];
let _e1868 = (((_e1860 + 0.2f) + (0.6f * _e1865)) * 0.029411765f);
let _e1870 = r_2[1u];
let _e1872 = (0.04f + (0.03f * _e1870));
let _e1873 = (_e1847 / _e1872);
let _e1881 = r_2[0u];
param_468 = 0f;
param_469 = 0.1f;
param_470 = ((0.7f - (abs((_e1868 + 0.2f)) * 1.5f)) - (fract((_e1881 * 13f)) * 0.6f));
let _e1886 = bsS_f((&param_468), (&param_469), (&param_470));
let _e1887 = (step(abs((-0.045f - _e1205)), 0.055f) * _e1886);
let _e1889 = r_2[0u];
let _e1892 = bsBr;
let _e1900 = given.uTexture;
let _e1904 = ((_e1172 - _e1868) - (_e1847 * (((0.12f * (_e1889 - 0.5f)) + (0.05f * _e1892)) + ((0.04f * sin(((_e1140 * 0.6f) + _e1860))) * _e1900))));
let _e1909 = bsPx;
param_471 = _e1909;
param_472 = 0f;
param_473 = (abs(_e1904) - (0.0017f * (1.2f - _e1873)));
let _e1910 = bsS_f((&param_471), (&param_472), (&param_473));
let _e1922 = vec2<f32>(_e1904, _e1847);
param_474 = ((_e1922 * 260f) + vec2((_e1860 * 9f)));
let _e1927 = noise_f((&param_474));
param_475 = ((_e1922 * 110f) + vec2(_e1860));
let _e1934 = noise_f((&param_475));
let _e1938 = bsAut;
let _e1941 = bsSun;
param_476 = (_e1922 * 400f);
let _e1947 = noise_f((&param_476));
let _e1950 = bsNi;
param_477 = -0.002f;
param_478 = 0.006f;
param_479 = _e1847;
let _e1955 = bsS_f((&param_477), (&param_478), (&param_479));
let _e1959 = bsWin;
let _e1963 = bsNi;
param_480 = 0.1f;
param_481 = 0.5f;
param_482 = (((1f - length(vec2<f32>(((_e1904 / _e1872) * (2.6f + (1.6f * _e1873))), ((_e1873 * 2f) - 1.32f)))) + (0.7f * (_e1927 - 0.5f))) + (0.5f * (_e1934 - 0.5f)));
let _e1967 = bsS_f((&param_480), (&param_481), (&param_482));
param_483 = 0f;
param_484 = 0.015f;
param_485 = _e1847;
let _e1970 = bsS_f((&param_483), (&param_484), (&param_485));
let _e1973 = mix(mix(_e1855, (vec3<f32>(0.2f, 0.17f, 0.14f) * (1f - (0.8f * _e1950))), vec3((((_e1910 * step(_e1873, 1f)) * _e1887) * _e1955))), (mix((mix(vec3<f32>(0.07f, 0.08f, 0.02f), vec3<f32>(0.3f, 0.14f, 0.03f), vec3(_e1938)) + (((_e1941 * 0.35f) * exp((_e944 * -1.2f))) * _e1947)), vec3<f32>(0.45f, 0.45f, 0.45f), vec3((0.6f * _e1959))) * (1f - (0.75f * _e1963))), vec3((((_e1967 * 0.9f) * _e1887) * _e1970)));
local_27 = _e1973;
if (_e1857 == 1i) {
phi_7248_ = _e1973;
break;
}
continue;
} else {
break;
}
continuing {
let _e2379 = local_27;
phi_7247_ = _e2379;
phi_7246_ = (_e1857 + 1i);
}
}
let _e1977 = phi_7248_;
param_486 = -0.52f;
param_487 = -0.75f;
let _e1978 = (*p_6)[1u];
param_488 = _e1978;
let _e1979 = bsS_f((&param_486), (&param_487), (&param_488));
let _e1980 = (*p_6)[1u];
let _e1983 = (*p_6)[0u];
param_489 = 0.3f;
param_490 = -0.2f;
param_491 = ((_e1980 - (0.12f * _e1049)) - (0.05f * _e1983));
let _e1986 = bsS_f((&param_489), (&param_490), (&param_491));
let _e1988 = bsFog;
let _e1994 = mix(_e1977, (_e956 * (0.9f + (0.2f * _e1049))), vec3(mix(_e1979, (0.96f * _e1986), _e1988)));
phi_7250_ = _e1994;
if (_e1008 != 0f) {
phi_7251_ = _e1994;
phi_7249_ = 0i;
loop {
let _e1997 = phi_7251_;
let _e1999 = phi_7249_;
local_29 = _e1997;
if (_e1999 < 3i) {
let _e2001 = f32(_e1999);
let _e2002 = (*p_6)[0u];
let _e2007 = ((_e2002 * (1.5f - (0.25f * _e2001))) + (_e2001 * 3.7f));
let _e2008 = abs(_e1008);
let _e2013 = ((-0.2f - (0.13f * _e2001)) - (0.4f * (1f - _e2008)));
let _e2014 = bsNi;
let _e2016 = (1f - (_e2014 * 0.88f));
if _e1009 {
let _e2020 = (_e2007 + ((_e968 * 0.006f) * (_e2001 + 1f)));
let _e2022 = (*p_6)[1u];
let _e2026 = vec2<f32>((_e2020 * 2.2f), ((_e2022 * 4.5f) + (_e2001 * 7f)));
param_492 = (_e2026 * 0.8f);
let _e2028 = noise_f((&param_492));
param_493 = 0.6f;
let _e2029 = rot_f((&param_493));
param_494 = (((_e2029 * _e2026) * 2.1f) + vec2<f32>(3f, 3f));
let _e2033 = noise_f((&param_494));
param_495 = 1.1f;
let _e2034 = rot_f((&param_495));
param_496 = (((_e2034 * _e2026) * 5.3f) + vec2((_e1140 * 0.01f)));
let _e2040 = noise_f((&param_496));
let _e2056 = ((((_e2013 + (0.15f * _e2028)) + (0.07f * abs(((_e2033 * 2f) - 1f)))) + (0.03f * _e2040)) + ((0.02f * _e935) * sin(((_e2020 * 4f) + (_e1140 * 0.2f)))));
let _e2057 = (*p_6)[1u];
param_497 = 0.17f;
param_498 = 0f;
param_499 = (_e2056 - _e2057);
let _e2059 = bsS_f((&param_497), (&param_498), (&param_499));
let _e2071 = bsSun;
let _e2072 = (*p_6)[0u];
let _e2074 = abs((_e2072 - 0.228f));
let _e2084 = (*p_6)[1u];
param_500 = -0.03f;
param_501 = 0.02f;
param_502 = (_e2056 - _e2084);
let _e2086 = bsS_f((&param_500), (&param_501), (&param_502));
phi_7254_ = _e2086;
phi_7252_ = mix(((_e956 * 0.42f) + vec3<f32>(0f, 0.01f, 0.03f)), ((_e956 * 1.1f) + (_e2071 * (0.16f + (0.5f * exp((_e2074 * -2f)))))), vec3(((_e2059 * 0.6f) + (0.4f * clamp((((_e2033 * 0.6f) + (_e2040 * 0.7f)) - 0.1f), 0f, 1f)))));
} else {
let _e2087 = (_e2007 * 0.9f);
let _e2088 = (3f + _e2001);
param_503 = vec2<f32>(_e2087, _e2088);
let _e2090 = noise_f((&param_503));
param_504 = vec2<f32>((_e2007 * 2.3f), (9f + _e2001));
let _e2094 = noise_f((&param_504));
param_505 = vec2<f32>((_e2087 + 0.06f), _e2088);
let _e2097 = noise_f((&param_505));
let _e2102 = ((_e2013 + (0.2f * _e2090)) + (0.04f * _e2094));
let _e2106 = (*p_6)[1u];
let _e2110 = (*p_6)[1u];
param_506 = vec2<f32>(((_e2007 * 3f) + ((_e2102 - _e2106) * 9f)), ((_e2102 - _e2110) * 5f));
let _e2114 = noise_f((&param_506));
let _e2119 = bsGroundDye_f();
let _e2120 = bsSun;
let _e2126 = bsNi;
let _e2132 = given.uTexture;
let _e2135 = (*p_6)[1u];
let _e2141 = (*p_6)[1u];
param_507 = vec2<f32>((_e2007 * 5f), (_e2141 * 16f));
let _e2144 = noise_f((&param_507));
let _e2151 = bsSun;
let _e2153 = (*p_6)[1u];
let _e2154 = (_e2102 - _e2153);
let _e2161 = bsPx;
let _e2163 = (*p_6)[1u];
param_508 = -(_e2161);
let _e2165 = bsPx;
param_509 = _e2165;
param_510 = (_e2102 - _e2163);
let _e2166 = bsS_f((&param_508), (&param_509), (&param_510));
phi_7254_ = _e2166;
phi_7252_ = (((_e2119 * ((mix(vec3<f32>(0.3f, 0.28f, 0.36f), ((_e2120 * 0.75f) + vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(clamp((((0.5f + (8f * (_e2097 - _e2090))) + (0.5f * _e2114)) - 0.25f), 0f, 1f))) * _e2016) + vec3((0.05f * _e2126)))) * (0.9f + ((0.13f + (0.12f * _e2132)) * sin(((((_e2102 - _e2135) * 260f) + (_e2007 * 30f)) + (9f * _e2144)))))) + (((_e2151 * 0.35f) * exp((_e2154 * -70f))) * _e2016));
}
let _e2168 = phi_7254_;
let _e2170 = phi_7252_;
let _e2171 = (*p_6);
let _e2176 = (length(((_e2171 - vec2<f32>(0.2f, -0.3f)) * vec2<f32>(1f, 1.6f))) - (1.1f * _e1149));
let _e2179 = bsSun;
let _e2182 = given.uKind[4i];
let _e2191 = given.uCue;
local_28 = mix(_e1997, (_e2170 + (((_e2170 + vec3<f32>(0.08f, 0.08f, 0.08f)) * mix(_e2179, _e2182, vec3<f32>(0.6f, 0.6f, 0.6f))) * (((_e1147 * 0.9f) * exp(((_e2176 * -5f) * (_e2176 * 5f)))) + (0.12f * _e2191)))), vec3((_e2168 * clamp((_e2008 * 4f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e2384 = local_28;
phi_7251_ = _e2384;
phi_7249_ = (_e1999 + 1i);
}
}
let _e2390 = local_29;
phi_7250_ = _e2390;
}
let _e2203 = phi_7250_;
let _e2204 = (*p_6);
q_12 = ((_e2204 - vec2<f32>(0.235f, -0.312f)) * 0.8f);
let _e2208 = q_12[0u];
let _e2212 = q_12[1u];
let _e2217 = q_12[0u];
let _e2220 = q_12[1u];
let _e2223 = q_12[0u];
let _e2226 = q_12[1u];
let _e2230 = bsNi;
let _e2233 = q_12[0u];
let _e2237 = bsPx;
let _e2239 = bsPx;
param_511 = _e2239;
param_512 = -(_e2237);
param_513 = max((abs(_e2208) - 0.024f), (abs((_e2212 - 0.008f)) - 0.01f));
let _e2240 = bsS_f((&param_511), (&param_512), (&param_513));
let _e2243 = bsPx;
let _e2245 = q_12[0u];
let _e2249 = q_12[1u];
let _e2255 = bsPx;
param_514 = _e2255;
param_515 = -(_e2243);
param_516 = min(max((((abs(_e2217) * 0.25f) + _e2220) - 0.036f), max((abs(_e2223) - 0.028f), (0.017f - _e2226))), max((abs((_e2245 - 0.014f)) - 0.004f), (abs((_e2249 - 0.037f)) - 0.006f)));
let _e2256 = bsS_f((&param_514), (&param_515), (&param_516));
let _e2260 = given.uKeys;
let _e2263 = bsNi;
let _e2266 = bsPx;
let _e2268 = q_12[0u];
let _e2273 = q_12[1u];
let _e2278 = bsPx;
param_517 = _e2278;
param_518 = -(_e2266);
param_519 = max((abs((abs(_e2268) - 0.011f)) - 0.003f), (abs((_e2273 - 0.008f)) - 0.004f));
let _e2279 = bsS_f((&param_517), (&param_518), (&param_519));
let _e2282 = bsFog;
let _e2286 = (*p_6)[1u];
let _e2287 = (_e2286 + 0.258f);
let _e2288 = (*p_6)[0u];
param_520 = 0.02f;
param_521 = 0.3f;
param_522 = _e2287;
let _e2295 = bsS_f((&param_520), (&param_521), (&param_522));
let _e2299 = (((_e2288 - 0.2525f) - ((0.014f * sin(((_e2287 * 17f) - (_e1140 * 0.35f)))) * _e2295)) - (0.02f * _e2287));
let _e2302 = (0.003f + (0.02f * max(_e2287, 0f)));
let _e2304 = bsSun;
param_523 = 0f;
param_524 = 0.01f;
param_525 = _e2287;
let _e2312 = bsS_f((&param_523), (&param_524), (&param_525));
param_526 = 0.5f;
param_527 = 0.05f;
param_528 = _e2287;
let _e2314 = bsS_f((&param_526), (&param_527), (&param_528));
param_529 = vec2<f32>((_e2299 * 60f), (_e2287 * 9f));
let _e2322 = noise_f((&param_529));
let _e2330 = given.uMic;
param_530 = mix(mix(mix(mix(mix(_e2203, (mix(vec3<f32>(0.85f, 0.8f, 0.7f), vec3<f32>(0.1f, 0.11f, 0.15f), vec3(_e2230)) * (0.7f - (9f * _e2233))), vec3(_e2240)), vec3<f32>(0.09f, 0.07f, 0.055f), vec3(_e2256)), (vec3<f32>(2.4f, 1.2f, 0.35f) * ((0.35f + (0.65f * _e2260)) + _e2263)), vec3(_e2279)), _e2203, vec3((0.7f * _e2282))), ((_e956 * 1.25f) + (_e2304 * 0.12f)), vec3(((((exp(((-(_e2299) * _e2299) / (_e2302 * _e2302))) * _e2312) * _e2314) * (0.85f + (0.2f * sin((((_e2287 * 38f) - (_e1140 * 0.7f)) + (5f * _e2322)))))) * (0.75f + (0.25f * _e2330)))));
let _e2336 = screenOf_f((&param_530));
return _e2336;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_531: f32;
var param_532: f32;
var param_533: f32;
var param_534: vec3<f32>;
var param_535: vec3<f32>;
var param_536: vec3<f32>;
var param_537: vec2<f32>;
var param_538: vec2<f32>;
let _e580 = given.uTime;
bsBr = sin((_e580 * 0.34906587f));
let _e586 = given.uOwn[0i];
bsWin = clamp(-(_e586), 0f, 1f);
bsAut = clamp(_e586, 0f, 1f);
let _e592 = given.uOwn[1i];
bsNi = clamp(-(_e592), 0f, 1f);
bsDay = clamp(_e592, 0f, 1f);
let _e598 = given.uOwn[5i];
bsFog = clamp(-(_e598), 0f, 1f);
bsStorm = clamp(_e598, 0f, 1f);
let _e604 = given.uRes[0u];
let _e608 = given.uRes[1u];
param_531 = 0.75f;
param_532 = 0.3f;
param_533 = ((0.5f * _e604) / _e608);
let _e610 = bsS_f((&param_531), (&param_532), (&param_533));
bsTall = _e610;
let _e612 = given.uCue;
bsUp = ((4f * _e612) * (1f - _e612));
param_534 = vec3<f32>(1f, 0.58f, 0.24f);
param_535 = vec3<f32>(0.42f, 0.55f, 0.85f);
param_536 = vec3<f32>(1f, 0.86f, 0.66f);
let _e616 = bsHour_f((&param_534), (&param_535), (&param_536));
let _e618 = given.uPad;
let _e621 = given.uEnergy;
let _e625 = given.uTone;
bsSun = (_e616 * ((0.8f + ((0.5f * _e618) * _e621)) + (0.2f * _e625)));
let _e630 = given.uVar;
if (_e630 < 0.5f) {
let _e632 = (*p_7);
param_537 = _e632;
let _e633 = bsShaggy_f((&param_537));
return _e633;
}
let _e634 = (*p_7);
param_538 = _e634;
let _e635 = bsHarbour_f((&param_538));
return _e635;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_539: f32;
var phi_7521_: f32;
let _e574 = given.uStand[0u];
param_539 = _e574;
let _e575 = rot_f((&param_539));
let _e576 = (*p_8);
(*p_8) = (_e575 * _e576);
let _e580 = given.uBend[0u];
if (_e580 > 1.5f) {
let _e582 = (6.2831855f / _e580);
let _e583 = (*p_8);
let _e584 = length(_e583);
if (_e584 > 0.00001f) {
let _e587 = (*p_8)[1u];
let _e589 = (*p_8)[0u];
phi_7521_ = atan2(_e587, _e589);
} else {
phi_7521_ = 0f;
}
let _e592 = phi_7521_;
let _e599 = abs(((_e592 - (floor((_e592 / _e582)) * _e582)) - (3.1415927f / _e580)));
(*p_8) = (vec2<f32>(cos(_e599), sin(_e599)) * _e584);
}
let _e606 = given.uBend[1u];
let _e608 = (*p_8);
let _e609 = (*p_8);
let _e614 = (*p_8);
(*p_8) = (_e614 * max(0.2f, (1f + ((0.55f * _e606) * dot(_e608, _e609)))));
let _e618 = given.uBend[2u];
let _e621 = (*p_8)[1u];
let _e624 = given.uTime;
let _e628 = (*p_8)[1u];
let _e636 = (*p_8)[0u];
let _e641 = (*p_8)[0u];
let _e650 = (*p_8);
(*p_8) = (_e650 + (vec2<f32>((sin(((_e621 * 9f) + (_e624 * 0.53f))) + (0.6f * sin(((_e628 * 21f) - (_e624 * 0.71f))))), (sin(((_e636 * 8f) - (_e624 * 0.47f))) + (0.6f * sin(((_e641 * 19f) + (_e624 * 0.67f)))))) * (0.02f * _e618)));
let _e652 = (*p_8);
let _e655 = given.uStand[3u];
let _e659 = given.uStand;
return ((_e652 / vec2(_e655)) + _e659.yz);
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
var phi_7081_: vec2<f32>;
var phi_7082_: vec3<f32>;
let _e579 = gl_FragCoord_1[0u];
let _e582 = given.uRes[1u];
let _e584 = gl_FragCoord_1[1u];
let _e586 = gl_FragCoord_1;
let _e591 = vec4<f32>(_e579, (_e582 - _e584), _e586.z, _e586.w).xy;
let _e593 = given.uRes;
let _e597 = ((_e591 - (_e593 * 0.5f)) / vec2(_e582));
let _e599 = given.uSize;
let _e602 = (_e597 / vec2((0.5f + _e599)));
let _e604 = given.uWorld;
let _e605 = (_e604 > 0.5f);
phi_7081_ = _e602;
if _e605 {
param_540 = _e602;
let _e606 = worldStand_f((&param_540));
phi_7081_ = _e606;
}
let _e608 = phi_7081_;
param_541 = _e608;
let _e609 = render_f((&param_541));
let _e610 = max(_e609, vec3<f32>(0f, 0f, 0f));
phi_7082_ = _e610;
if _e605 {
param_542 = _e610;
param_543 = _e597;
let _e611 = worldColour_f((&param_542), (&param_543));
phi_7082_ = _e611;
}
let _e613 = phi_7082_;
param_544 = _e613;
let _e615 = given.uHue;
param_545 = _e615;
let _e616 = hueShift_f((&param_544), (&param_545));
param_546 = _e616;
let _e617 = grade_f((&param_546));
let _e619 = given.uTime;
param_547 = (_e591 + vec2((fract(_e619) * 91.7f)));
let _e624 = hash21_f((&param_547));
let _e629 = clamp((_e617 + vec3(((_e624 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e629.x, _e629.y, _e629.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
