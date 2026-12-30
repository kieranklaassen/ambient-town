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
var<private> phFull: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> phOver: f32;
var<private> PHWALL: f32;
var<private> PHFRONT: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> phSunC: vec3<f32>;
var<private> phSun: vec3<f32>;
var<private> phSky: vec3<f32>;
var<private> phBall: f32;
var<private> phV: vec3<f32>;
var<private> phMin: f32;
var<private> phMeet: f32;
var<private> phHit: vec3<f32>;
var<private> phNear: f32;
var<private> phOff: f32;
var<private> phS: f32;
var<private> phW: vec3<f32>;
var<private> phFar: f32;
var<private> phMiss: f32;
var<private> phC: vec4<f32>;
var<private> phN: vec3<f32>;
var<private> phF: mat2x2<f32>;
var<private> phBest: f32;
var<private> phQ: vec3<f32>;
var<private> phI: i32;
var<private> phK: i32;
var<private> phNext: f32;
var<private> phEar: f32;
var<private> phCh: f32;
var<private> phGo: f32;
var<private> phO: vec3<f32>;
var<private> phNeck: f32;
var<private> phD: vec3<f32>;
var<private> phP: array<vec3<f32>, 5>;
var<private> phT: array<vec3<f32>, 2>;
var<private> phGold: vec3<f32>;
var<private> phRed: vec3<f32>;
var<private> phHens: f32;
var<private> phR1_: vec2<f32>;
var<private> phS1_: vec2<f32>;
var<private> phN1_: f32;
var<private> phR2_: vec2<f32>;
var<private> phS2_: vec2<f32>;
var<private> phN2_: f32;
var<private> phHold: vec2<f32>;
var<private> phB: f32;
var<private> phL: vec4<f32>;
var<private> phDark: f32;
var<private> phWood: vec3<f32>;
var<private> phDim: f32;
var<private> phEve: f32;
var<private> phBare: f32;
var<private> phInk: f32;
var<private> phStep: f32;
var<private> phFrom: f32;
var<private> phTu: vec4<f32>;
var<private> phAt: vec4<f32>;
var<private> phTurn: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e570 = (*p);
(*p) = fract((_e570 * vec2<f32>(105.354f, 406.228f)));
let _e573 = (*p);
let _e574 = (*p);
let _e577 = (*p);
(*p) = (_e577 + vec2(dot(_e573, (_e574 + vec2<f32>(47.04f, 47.04f)))));
let _e581 = (*p)[0u];
let _e583 = (*p)[1u];
return fract((_e581 * _e583));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e570 = (*c);
let _e578 = (*c)[2u];
let _e582 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e570.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e582)) * _e578);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e572 = (*c_1);
let _e577 = (*c_1);
let _e583 = (*c_1)[2u];
let _e585 = (*c_1)[1u];
let _e588 = mix(vec4<f32>(_e572.z, _e572.y, -1f, 0.6666667f), vec4<f32>(_e577.y, _e577.z, 0f, -0.33333334f), vec4(step(_e583, _e585)));
q = _e588;
let _e591 = (*c_1)[0u];
let _e596 = (*c_1)[0u];
let _e601 = q[0u];
let _e602 = (*c_1)[0u];
r = mix(vec4<f32>(_e588.x, _e588.y, _e588.w, _e591), vec4<f32>(_e596, _e588.y, _e588.z, _e588.x), vec4(step(_e601, _e602)));
let _e607 = r[0u];
let _e609 = r[3u];
let _e611 = r[1u];
let _e613 = (_e607 - min(_e609, _e611));
let _e615 = r[2u];
let _e616 = r[3u];
let _e617 = r[1u];
let _e624 = r[0u];
let _e627 = r[0u];
return vec3<f32>(abs((_e615 + ((_e616 - _e617) / ((6f * _e613) + 0.000001f)))), (_e613 / (_e624 + 0.000001f)), _e627);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6589_: bool;
let _e574 = given.uCalm;
let _e575 = (_e574 <= 0f);
phi_6589_ = _e575;
if _e575 {
let _e577 = given.uPull;
phi_6589_ = (_e577 <= 0f);
}
let _e580 = phi_6589_;
if _e580 {
let _e581 = (*c_2);
return _e581;
}
let _e582 = (*c_2);
param = _e582;
let _e583 = gradeToHsv_f((&param));
h = _e583;
let _e585 = given.uArcMid;
let _e587 = given.uArcWide;
let _e589 = h[0u];
let _e597 = h[1u];
let _e600 = h[2u];
param_1 = vec3<f32>(fract((_e585 + (_e587 * sin((6.2831855f * (_e589 - 0.32f)))))), (_e597 * 0.9f), _e600);
let _e602 = gradeToRgb_f((&param_1));
let _e603 = (*c_2);
let _e605 = given.uPull;
(*c_2) = mix(_e603, _e602, vec3(_e605));
let _e608 = (*c_2);
let _e610 = (*c_2);
(*c_2) = mix(_e610, vec3(dot(_e608, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e574));
let _e614 = min(_e574, 0.5f);
let _e615 = (*c_2);
return ((_e615 * (1f - (0.2f * _e614))) + vec3((0.024f * _e614)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e571 = (*turn);
let _e572 = (_e571 * 6.2831855f);
let _e573 = cos(_e572);
let _e574 = (*c_3);
let _e576 = (*c_3);
let _e581 = (*c_3);
return (((_e574 * _e573) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e576) * sin(_e572))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e581)) * (1f - _e573)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e570 = (*c_4);
return dot(_e570, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7092_: f32;
var phi_7093_: vec3<f32>;
var phi_7094_: f32;
let _e574 = (*c_5);
let _e578 = given.uTouch[0u];
(*c_5) = (min(_e574, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e578)));
let _e582 = (*c_5);
let _e585 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e582, vec3((1f + (select(1.1f, 0.7f, (_e585 < 0f)) * _e585)))), vec3<f32>(0f, 0f, 0f));
let _e593 = (*c_5);
param_2 = _e593;
let _e594 = worldLight_f((&param_2));
let _e597 = given.uTouch[3u];
phi_7092_ = _e594;
if (_e597 > 0f) {
let _e599 = (*c_5);
(*c_5) = max((_e599 + vec3((_e597 * (1f - (2f * min(_e594, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e607 = (*c_5);
param_3 = _e607;
let _e608 = worldLight_f((&param_3));
phi_7092_ = _e608;
}
let _e610 = phi_7092_;
let _e612 = given.uToned;
if (_e612 > 0f) {
let _e614 = clamp(_e610, 0f, 1f);
if (_e614 < 0.5f) {
let _e618 = given.uTones[0i];
let _e621 = given.uTones[1i];
phi_7093_ = mix(_e618, _e621, vec3(smoothstep(0f, 0.5f, _e614)));
} else {
let _e627 = given.uTones[1i];
let _e630 = given.uTones[2i];
phi_7093_ = mix(_e627, _e630, vec3(smoothstep(0.5f, 1f, _e614)));
}
let _e635 = phi_7093_;
let _e636 = (*c_5);
(*c_5) = mix(_e636, _e635, vec3(_e612));
}
let _e639 = (*c_5);
param_4 = _e639;
let _e640 = worldLight_f((&param_4));
let _e642 = (*c_5);
let _e645 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e640), _e642, vec3((1f + (select(1.2f, 1f, (_e645 < 0f)) * _e645)))), vec3<f32>(0f, 0f, 0f));
let _e655 = given.uMist[3u];
if (_e655 > 0f) {
let _e658 = (*p_1)[1u];
let _e660 = clamp((0.5f + _e658), 0f, 1f);
let _e662 = given.uMistFrom;
if (_e662 < 0f) {
phi_7094_ = mix(1f, (1f - _e660), -(_e662));
} else {
phi_7094_ = mix(1f, _e660, _e662);
}
let _e669 = phi_7094_;
let _e670 = (*c_5);
let _e672 = given.uMist;
(*c_5) = mix(_e670, _e672.xyz, vec3(clamp((_e655 * mix(1f, (1.4f * _e669), abs(_e662))), 0f, 1f)));
}
let _e681 = (*c_5);
let _e683 = given.uEdge;
let _e684 = (*p_1);
return (_e681 * (1f - (_e683 * smoothstep(0.3f, 1.05f, length((_e684 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e570 = (*n);
return fract((sin((_e570 * 127.1f)) * 43758.547f));
}
fn phOn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e571 = (*d);
let _e573 = (*w);
return clamp((0.5f - ((0.5f * _e571) / _e573)), 0f, 1f);
}
fn phLay_f(d_1: ptr<function, f32>, c_6: ptr<function, vec3<f32>>, dark: ptr<function, f32>) {
var param_5: f32;
var param_6: f32;
let _e574 = (*d_1);
param_5 = _e574;
let _e575 = phB;
param_6 = _e575;
let _e576 = phOn_f((&param_5), (&param_6));
let _e577 = phL;
let _e578 = (*c_6);
phL = mix(_e577, vec4<f32>(_e578.x, _e578.y, _e578.z, 1f), vec4(_e576));
let _e585 = phDark;
let _e586 = (*dark);
phDark = mix(_e585, _e586, _e576);
return;
}
fn phUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e572 = (*x);
let _e573 = (*a);
let _e575 = (*b);
let _e576 = (*a);
(*x) = clamp(((_e572 - _e573) / (_e575 - _e576)), 0f, 1f);
let _e580 = (*x);
let _e581 = (*x);
let _e583 = (*x);
return ((_e580 * _e581) * (3f - (2f * _e583)));
}
fn phSlats_f(d_2: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>) {
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: vec3<f32>;
var param_15: f32;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: f32;
param_7 = 0f;
param_8 = 0.04f;
let _e584 = (*d_2)[1u];
param_9 = _e584;
let _e585 = phUp_f((&param_7), (&param_8), (&param_9));
let _e589 = (*d_2)[0u];
param_10 = _e589;
let _e591 = phP[2i];
param_11 = _e591;
param_12 = (0.62f + (0.3f * _e585));
phLay_f((&param_10), (&param_11), (&param_12));
let _e592 = (*d_2)[1u];
param_13 = _e592;
let _e593 = (*c_7);
param_14 = _e593;
param_15 = 0.95f;
phLay_f((&param_13), (&param_14), (&param_15));
let _e595 = (*d_2)[2u];
param_16 = _e595;
let _e596 = phWood;
param_17 = _e596;
param_18 = 1.1f;
phLay_f((&param_16), (&param_17), (&param_18));
return;
}
fn phRod_f(q_1: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>) -> f32 {
let _e572 = (*a_1);
let _e573 = (*q_1);
(*q_1) = (_e573 - _e572);
let _e575 = (*q_1);
let _e576 = (*v);
let _e577 = (*q_1);
let _e578 = (*v);
let _e580 = (*v);
let _e581 = (*v);
return length((_e575 - (_e576 * clamp((dot(_e577, _e578) / max(dot(_e580, _e581), 0.00001f)), 0f, 1f))));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e570 = (*a_2);
let _e571 = cos(_e570);
let _e572 = (*a_2);
let _e573 = sin(_e572);
return mat2x2<f32>(vec2<f32>(_e571, -(_e573)), vec2<f32>(_e573, _e571));
}
fn phBow_f(y: ptr<function, vec2<f32>>, tilt: ptr<function, f32>) -> vec3<f32> {
var q_2: vec2<f32>;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e579 = (*tilt);
param_19 = _e579;
let _e580 = rot_f((&param_19));
let _e581 = (*y);
let _e585 = (_e580 * (((_e581 - vec2<f32>(0.66f, -0.312f)) * vec2<f32>(2.0833335f, 2.0833335f)) - vec2<f32>(0f, 0.63f)));
q_2 = _e585;
let _e586 = (_e585 + vec2<f32>(0f, 0.63f));
param_20 = _e586;
param_21 = vec2<f32>(-0.2f, 0.06f);
param_22 = vec2<f32>(0.33f, 0.29f);
let _e587 = phRod_f((&param_20), (&param_21), (&param_22));
param_23 = _e586;
param_24 = vec2<f32>(0.2f, 0.06f);
param_25 = vec2<f32>(-0.33f, 0.29f);
let _e589 = phRod_f((&param_23), (&param_24), (&param_25));
let _e594 = q_2[0u];
let _e596 = q_2[1u];
return vec3<f32>((_e587 - 0.022f), (_e589 - 0.022f), (length(vec2<f32>((length(_e585) - 0.6f), (max((abs(atan2(_e594, (0.0001f - _e596))) - 0.45f), 0f) * 0.6f))) - 0.026f));
}
fn phRow_f(q_3: ptr<function, vec2<f32>>, f: ptr<function, vec2<f32>>, cells: ptr<function, f32>) -> vec3<f32> {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var v_1: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var phi_6769_: f32;
let _e582 = (*cells);
let _e585 = (*f)[0u];
let _e588 = (*q_3);
(*q_3) = (_e588 + vec2<f32>(((0.5f * _e582) * _e585), -0.028f));
let _e591 = (*q_3)[0u];
let _e592 = (*f)[0u];
let _e595 = (*cells);
let _e599 = clamp(floor((_e591 / _e592)), 0f, (max(ceil(_e595), 1f) - 1f));
let _e600 = (*cells);
param_26 = 0f;
param_27 = 1f;
param_28 = (_e600 - _e599);
let _e602 = phUp_f((&param_26), (&param_27), (&param_28));
let _e603 = (*q_3)[0u];
let _e604 = (*f)[0u];
let _e607 = floor(((_e603 / _e604) + 0.5f));
let _e609 = select(-1f, 0.027f, (_e602 > 0.02f));
let _e612 = (*f);
let _e613 = (vec2<f32>((_e599 + 0.5f), 0.5f) * _e612);
let _e614 = (*f);
let _e616 = ((_e614 * _e602) * 0.5f);
v_1 = _e616;
let _e618 = v_1[0u];
let _e620 = v_1[1u];
let _e622 = vec2<f32>(_e618, -(_e620));
let _e625 = (*q_3);
param_29 = _e625;
param_30 = (_e613 - _e616);
param_31 = (_e616 * 2f);
let _e626 = phRod_f((&param_29), (&param_30), (&param_31));
let _e630 = (*q_3);
param_32 = _e630;
param_33 = (_e613 - _e622);
param_34 = (_e622 * 2f);
let _e631 = phRod_f((&param_32), (&param_33), (&param_34));
let _e633 = (*q_3);
let _e634 = (*f)[0u];
let _e637 = (*q_3)[1u];
let _e639 = (*f)[1u];
if (_e637 > (0.5f * _e639)) {
let _e642 = (*f)[1u];
phi_6769_ = _e642;
} else {
phi_6769_ = 0f;
}
let _e644 = phi_6769_;
let _e650 = (*cells);
let _e654 = (*cells);
let _e657 = (*q_3);
return vec3<f32>((_e626 - _e609), (_e631 - _e609), (min((((length((_e633 - vec2<f32>((_e607 * _e634), _e644))) + step(_e607, -0.5f)) + step((_e650 + 0.7f), _e607)) + step(_e654, 0.3f)), (length((_e657 - _e613)) + step(_e602, 0.5f))) - 0.02f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_35: vec2<f32>;
var param_36: vec2<f32>;
let _e572 = (*p_2);
param_35 = _e572;
let _e573 = hash21_f((&param_35));
let _e574 = (*p_2);
param_36 = ((_e574 + vec2(_e573)) + vec2<f32>(17.3f, 17.3f));
let _e578 = hash21_f((&param_36));
return vec2<f32>(_e573, _e578);
}
fn phGrain_f(q_4: ptr<function, vec2<f32>>, lot: ptr<function, f32>, sown: ptr<function, vec4<f32>>, now: ptr<function, f32>, px: ptr<function, f32>) -> vec4<f32> {
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var d_3: vec2<f32>;
var param_39: f32;
var param_40: f32;
let _e579 = (*q_4);
let _e581 = floor((_e579 * vec2<f32>(12.5f, 12.5f)));
let _e583 = ((_e581 + vec2<f32>(0.5f, 0.5f)) * 0.08f);
param_37 = (_e581 + vec2<f32>(3.7f, 3.7f));
let _e585 = hash21_f((&param_37));
param_38 = (_e581 + vec2<f32>(19.1f, 19.1f));
let _e587 = hash21_f((&param_38));
let _e588 = (*q_4);
let _e593 = ((_e588 - _e583) - ((vec2<f32>(_e585, _e587) - vec2<f32>(0.5f, 0.5f)) * 0.02f));
let _e600 = normalize(vec2<f32>(((_e587 * 2f) - 1f), (0.1f + fract((_e585 * 5f)))));
d_3 = _e600;
let _e603 = d_3[1u];
let _e606 = d_3[0u];
let _e614 = (*sown);
let _e618 = (*sown)[3u];
let _e624 = (*now);
let _e628 = given.uKeys;
let _e633 = (mix(mix(vec3<f32>(0.83f, 0.58f, 0.22f), vec3<f32>(0.66f, 0.36f, 0.16f), vec3(fract((_e585 * 17f)))), (_e614.xyz * 0.85f), vec3((0.7f * clamp((_e618 * 2f), 0f, 1f)))) * ((1f + (0.3f * _e624)) + ((0.35f * _e628) * step(0.6f, _e587))));
let _e637 = (*lot);
let _e649 = (*sown)[3u];
let _e654 = (*now);
param_39 = ((((length((vec2<f32>(dot(_e593, _e600), dot(_e593, vec2<f32>(-(_e603), _e606))) * vec2<f32>(0.62f, 1.15f))) - 0.0075f) - (0.005f * fract((_e585 * 9f)))) - (0.0075f * clamp((_e649 * 1.3f), 0f, 1f))) - (0.003f * _e654));
let _e657 = (*px);
param_40 = _e657;
let _e658 = phOn_f((&param_39), (&param_40));
return vec4<f32>(_e633.x, _e633.y, _e633.z, ((step(dot(_e583, _e583), 0.18f) * step(abs((step(0.5f, _e585) - _e637)), 0.5f)) * _e658));
}
fn phIn_f(d_4: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e571 = (*d_4);
let _e573 = (*d_4);
let _e575 = (*w_1);
return exp(((-(_e571) * _e573) * _e575));
}
fn phGround_f(pale: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e570 = (*pale);
let _e573 = given.uOwn[1i];
return mix(mix(_e570, vec3<f32>(0.72f, 0.35f, 0.25f), vec3(clamp(-(_e573), 0f, 1f))), vec3<f32>(0.17f, 0.26f, 0.42f), vec3(clamp(_e573, 0f, 1f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_405_: bool;
var phi_412_: bool;
var phi_419_: bool;
let _e571 = (*uv)[0u];
let _e572 = (_e571 < 0f);
phi_405_ = _e572;
if !(_e572) {
let _e574 = (*uv)[0u];
phi_405_ = (_e574 > 1f);
}
let _e577 = phi_405_;
phi_412_ = _e577;
if !(_e577) {
let _e580 = (*uv)[1u];
phi_412_ = (_e580 < 0f);
}
let _e583 = phi_412_;
phi_419_ = _e583;
if !(_e583) {
let _e586 = (*uv)[1u];
phi_419_ = (_e586 > 1f);
}
let _e589 = phi_419_;
if _e589 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e590 = (*uv);
let _e591 = textureSample(uMapT, uMapS, _e590);
return _e591;
}
fn phLin_f(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e570 = (*c_8);
let _e571 = (*c_8);
return (_e570 * _e571);
}
fn phLit_f(c_9: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, sun: ptr<function, f32>, ao: ptr<function, f32>) -> vec3<f32> {
var param_41: vec3<f32>;
let _e574 = (*c_9);
param_41 = _e574;
let _e575 = phLin_f((&param_41));
let _e576 = phSunC;
let _e577 = (*n_1);
let _e578 = phSun;
let _e582 = (*sun);
let _e585 = phSky;
let _e587 = (*n_1)[1u];
let _e591 = (*ao);
let _e594 = phSunC;
let _e596 = (*n_1)[1u];
let _e601 = (*ao);
return (_e575 * (((((_e576 * clamp(dot(_e577, _e578), 0f, 1f)) * _e582) * 1.15f) + ((_e585 * (0.72f + (0.28f * _e587))) * _e591)) + (((vec3<f32>(0.2f, 0.14f, 0.08f) * _e594) * clamp((0.35f - (0.65f * _e596)), 0f, 1f)) * (1.4f - _e601))));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
let _e575 = (*p_3);
let _e576 = floor(_e575);
let _e577 = (*p_3);
let _e578 = fract(_e577);
f_1 = ((_e578 * _e578) * (vec2<f32>(3f, 3f) - (_e578 * 2f)));
param_42 = _e576;
let _e583 = hash21_f((&param_42));
param_43 = (_e576 + vec2<f32>(1f, 0f));
let _e585 = hash21_f((&param_43));
let _e587 = f_1[0u];
param_44 = (_e576 + vec2<f32>(0f, 1f));
let _e590 = hash21_f((&param_44));
param_45 = (_e576 + vec2<f32>(1f, 1f));
let _e592 = hash21_f((&param_45));
let _e593 = f_1[0u];
let _e596 = f_1[1u];
return mix(mix(_e583, _e585, _e587), mix(_e590, _e592, _e593), _e596);
}
fn phFan_f(q_5: ptr<function, vec2<f32>>, k: ptr<function, i32>) -> vec2<f32> {
let _e573 = given.uOwn[7i];
let _e575 = phEar;
let _e577 = (clamp(_e573, 0f, 1f) * (1f - _e575));
let _e579 = (0.29f - (0.06f * _e577));
let _e581 = (*q_5)[1u];
let _e583 = (*q_5)[0u];
let _e588 = ((atan2(_e581, (_e583 - 0.0001f)) - 1.83f) + (0.83f * _e577));
let _e590 = (_e577 > 0f);
let _e593 = floor(clamp((_e588 / _e579), 0f, select(3.9f, 8.9f, _e590)));
let _e594 = (*q_5);
let _e595 = length(_e594);
let _e599 = ((_e588 - (_e579 * _e593)) - (0.5f * _e579));
if _e590 {
let _e604 = (*k);
let _e607 = ((4i * _e604) + i32(_e593));
let _e617 = given.uBands[(_e607 - (i32(floor((f32(_e607) / f32(16i)))) * 16i))];
let _e622 = ((0.145f + (0.022f * clamp(_e617, 0f, 1f))) * mix(0.2f, 1f, clamp(((4f + (5f * _e577)) - _e593), 0f, 1f)));
return vec2<f32>(((length((vec2<f32>((_e595 - _e622), (_e595 * _e599)) / vec2<f32>((_e622 + 0.02f), (0.012f + (0.022f * _e577))))) - 1f) * 0.03f), _e593);
}
let _e635 = phCh;
let _e638 = (*k);
let _e641 = ((4i * _e638) + i32(_e593));
let _e651 = given.uBands[(_e641 - (i32(floor((f32(_e641) / f32(16i)))) * 16i))];
let _e653 = given.uEnergy;
let _e658 = ((0.105f - (0.04f * _e635)) + (0.055f * clamp((_e651 * (0.6f + _e653)), 0f, 1f)));
return vec2<f32>(((length((vec2<f32>((_e595 - _e658), (_e595 * _e599)) / vec2<f32>((_e658 + 0.02f), 0.03f))) - 1f) * 0.03f), _e593);
}
fn phPut_f(i: ptr<function, i32>, paint: ptr<function, vec3<f32>>, cut: ptr<function, f32>) {
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var n_2: vec3<f32>;
var phi_887_: bool;
var phi_888_: bool;
let _e577 = phOff;
let _e578 = (*cut);
let _e579 = max(_e577, _e578);
let _e580 = phMeet;
let _e581 = phS;
let _e582 = (_e580 * _e581);
param_46 = _e579;
let _e584 = phW[0u];
param_47 = _e584;
let _e585 = phOn_f((&param_46), (&param_47));
let _e586 = phFar;
let _e590 = phW[2u];
let _e591 = ((_e585 * step(_e582, _e586)) * _e590);
let _e592 = phMiss;
let _e593 = phNear;
let _e596 = phW[0u];
let _e598 = phW[1u];
let _e599 = phNear;
param_48 = _e579;
param_49 = (_e596 + (_e598 * clamp(_e599, 0f, 0.5f)));
let _e603 = phOn_f((&param_48), (&param_49));
let _e605 = phW[2u];
phMiss = max(_e592, ((clamp((_e593 * 50f), 0f, 1f) * _e603) * (1f - _e605)));
let _e609 = phC;
let _e610 = (*paint);
phC = mix(_e609, vec4<f32>(_e610.x, _e610.y, _e610.z, 1f), vec4(_e591));
let _e617 = phHit;
let _e618 = phV;
let _e620 = phV;
let _e622 = phMin;
let _e623 = (((_e617 * _e618) * _e620) * _e622);
n_2 = _e623;
let _e624 = phN;
let _e625 = phF;
let _e627 = (_e625 * _e623.xy);
let _e629 = n_2[2u];
phN = mix(_e624, vec3<f32>(_e627.x, _e627.y, _e629), vec3(_e591));
let _e635 = (*i);
if (_e635 > 3i) {
let _e637 = phOver;
phOver = max(_e637, _e591);
}
let _e639 = phBest;
let _e640 = (_e591 > _e639);
phi_888_ = _e640;
if !(_e640) {
let _e642 = (_e591 > 0.5f);
phi_887_ = _e642;
if _e642 {
let _e644 = given.uVar;
phi_887_ = (_e644 > 0.5f);
}
let _e647 = phi_887_;
phi_888_ = _e647;
}
let _e649 = phi_888_;
if _e649 {
phBest = min(_e591, 0.5f);
let _e651 = phHit;
phQ = _e651;
let _e652 = (*i);
phI = _e652;
let _e653 = (*i);
if (_e653 == 3i) {
phOver = 0f;
}
phK = -1i;
let _e655 = phFull;
if (_e591 > _e655) {
phNext = (_e582 + 0.001f);
let _e659 = given.uVar;
if (_e659 < 0.5f) {
let _e661 = phNext;
phFar = _e661;
}
}
}
return;
}
fn phCut_f(o: ptr<function, vec3<f32>>, d_5: ptr<function, vec3<f32>>, r_1: ptr<function, vec3<f32>>) {
let _e572 = (*r_1);
phV = (vec3<f32>(1f, 1f, 1f) / _e572);
let _e575 = (*r_1)[0u];
let _e577 = (*r_1)[1u];
let _e579 = (*r_1)[2u];
phMin = min(_e575, min(_e577, _e579));
let _e582 = (*o);
let _e583 = phV;
let _e584 = (_e582 * _e583);
let _e585 = (*d_5);
let _e586 = phV;
let _e587 = (_e585 * _e586);
let _e588 = dot(_e587, _e587);
let _e589 = (1f / _e588);
let _e592 = (-(dot(_e584, _e587)) * _e589);
let _e596 = (dot(_e584, _e584) - ((_e592 * _e592) * _e588));
phMeet = (_e592 - sqrt((max((1f - _e596), 0f) * _e589)));
let _e602 = (*o);
let _e603 = (*d_5);
let _e604 = phMeet;
phHit = (_e602 + (_e603 * _e604));
phNear = _e592;
let _e610 = phMin;
phOff = ((sqrt(max(_e596, 0f)) - 1f) * _e610);
return;
}
fn phHen_f(k_1: ptr<function, i32>, dip: ptr<function, f32>, h_1: ptr<function, f32>) {
var n_3: vec2<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: i32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var f_2: vec2<f32>;
var param_59: vec2<f32>;
var param_60: i32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: i32;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: i32;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: i32;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: i32;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: i32;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: i32;
var param_99: vec3<f32>;
var param_100: f32;
let _e625 = phGo;
let _e626 = phCh;
let _e629 = (1f - (0.75f * max(_e625, _e626)));
let _e630 = (*dip);
let _e632 = (1.28f - (1.85f * _e630));
let _e635 = vec2<f32>(cos(_e632), sin(_e632));
n_3 = _e635;
let _e637 = n_3[1u];
let _e639 = n_3[0u];
let _e641 = vec2<f32>(_e637, -(_e639));
let _e642 = phO;
let _e644 = (_e642.xy - vec2<f32>(0.085f, 0.25f));
let _e646 = phNeck;
let _e650 = phO[2u];
let _e651 = vec3<f32>((dot(_e644, _e635) - _e646), dot(_e644, _e641), _e650);
let _e652 = phD;
let _e655 = phD;
let _e659 = phD[2u];
let _e660 = vec3<f32>(dot(_e652.xy, _e635), dot(_e655.xy, _e641), _e659);
let _e661 = (*k_1);
let _e670 = phP[(_e661 - (i32(floor((f32(_e661) / f32(5i)))) * 5i))];
let _e671 = (*k_1);
let _e680 = phT[(_e671 - (i32(floor((f32(_e671) / f32(2i)))) * 2i))];
let _e681 = phGold;
let _e682 = (*h_1);
let _e684 = mix(_e681, _e670, vec3(_e682));
phF = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
let _e685 = phO;
let _e686 = (*h_1);
let _e690 = (*h_1);
param_50 = (_e685 - vec3<f32>((0.01f * _e686), 0.065f, 0f));
let _e694 = phD;
param_51 = _e694;
param_52 = vec3<f32>((0.09f + (0.12f * _e690)), 0.095f, 0.02f);
phCut_f((&param_50), (&param_51), (&param_52));
let _e696 = phHit[0u];
let _e699 = (*h_1);
let _e704 = (*h_1);
param_53 = 0i;
param_54 = _e684;
param_55 = ((abs(((abs(_e696) - 0.027f) - (0.07f * _e699))) - 0.0135f) - (0.009f * _e704));
phPut_f((&param_53), (&param_54), (&param_55));
let _e707 = phO;
let _e708 = (*h_1);
param_56 = (_e707 - mix(vec3<f32>(-0.085f, 0.235f, 0f), vec3<f32>(0.2f, 0.4f, 0f), vec3(_e708)));
let _e712 = phD;
param_57 = _e712;
param_58 = vec3<f32>(0.38f, 0.38f, 0.026f);
phCut_f((&param_56), (&param_57), (&param_58));
let _e713 = phHit;
param_59 = _e713.xy;
let _e715 = (*k_1);
param_60 = _e715;
let _e716 = phFan_f((&param_59), (&param_60));
f_2 = _e716;
let _e718 = f_2[0u];
let _e719 = (*h_1);
let _e721 = f_2[1u];
let _e725 = phFull;
let _e728 = phD[2u];
param_61 = 0.03f;
param_62 = 0.13f;
param_63 = abs(_e728);
let _e730 = phUp_f((&param_61), (&param_62), (&param_63));
param_64 = 2i;
param_65 = _e680;
param_66 = ((_e718 + (_e719 * step(1.5f, _e721))) + (((_e725 - 0.5f) * 0.1f) * (1f - _e730)));
phPut_f((&param_64), (&param_65), (&param_66));
let _e734 = phO;
let _e736 = phGo;
let _e739 = phCh;
param_67 = (_e734 - vec3<f32>(-0.015f, 0.218f, 0f));
let _e742 = phD;
param_68 = _e742;
param_69 = ((vec3<f32>(0.175f, 0.125f, 0.12f) + (vec3<f32>(0.04f, -0.005f, -0.015f) * _e736)) + (vec3<f32>(-0.03f, 0.025f, 0.022f) * _e739));
phCut_f((&param_67), (&param_68), (&param_69));
param_70 = 3i;
param_71 = _e670;
param_72 = -1f;
phPut_f((&param_70), (&param_71), (&param_72));
phF = mat2x2<f32>(_e635, _e641);
let _e745 = (*h_1);
let _e747 = mix((vec3<f32>(0.044f, 0.058f, 0.017f) * _e629), vec3<f32>(0.05f, 0.05f, 0.05f), vec3(_e745));
let _e750 = (*h_1);
param_73 = (_e651 - mix(vec3<f32>(0.075f, (-0.006f * _e629), 0f), vec3<f32>(-0.25f, -0.28f, 0f), vec3(_e750)));
param_74 = _e660;
param_75 = _e747;
phCut_f((&param_73), (&param_74), (&param_75));
let _e754 = phRed;
let _e755 = (*h_1);
let _e758 = phHit;
let _e765 = phHit[1u];
let _e772 = (*h_1);
param_76 = 4i;
param_77 = mix(_e754, _e680, vec3(_e755));
param_78 = ((((length((_e758.xy / _e747.xy)) - 0.84f) + (0.16f * cos(((_e765 / _e629) * 125f)))) * 0.03f) - _e772);
phPut_f((&param_76), (&param_77), (&param_78));
let _e774 = phGo;
let _e777 = (*h_1);
let _e782 = phGo;
let _e785 = (*h_1);
param_79 = (_e651 - vec3<f32>(0f, ((0.088f + (0.03f * _e774)) + (0.035f * _e777)), 0f));
param_80 = _e660;
param_81 = ((vec3<f32>(0.021f, 0.055f, 0.021f) + (vec3<f32>(0.008f, 0.03f, 0f) * _e782)) + (vec3<f32>(0.02f, -0.01f, 0.02f) * _e785));
phCut_f((&param_79), (&param_80), (&param_81));
param_82 = 5i;
param_83 = _e684;
param_84 = -1f;
phPut_f((&param_82), (&param_83), (&param_84));
let _e788 = phNeck;
let _e791 = (*h_1);
let _e795 = phNeck;
let _e799 = (*h_1);
param_85 = (_e651 + mix(vec3<f32>((0.54f * _e788), 0f, 0f), vec3<f32>(0.28f, 0.14f, -0.06f), vec3(_e791)));
param_86 = _e660;
param_87 = mix(vec3<f32>(((0.5f * _e795) + 0.055f), 0.064f, 0.064f), vec3<f32>(0.09f, 0.1f, 0.07f), vec3(_e799));
phCut_f((&param_85), (&param_86), (&param_87));
let _e802 = phHit[0u];
param_88 = (abs(_e802) - 0.012f);
let _e806 = phW[0u];
param_89 = _e806;
let _e807 = phOn_f((&param_88), (&param_89));
let _e808 = phHit[0u];
param_90 = (0.06f - _e808);
let _e810 = phW[0u];
param_91 = _e810;
let _e811 = phOn_f((&param_90), (&param_91));
let _e816 = phP[4i];
let _e817 = (*h_1);
param_92 = 6i;
param_93 = mix(mix(_e670, _e680, vec3(max(_e807, _e811))), _e816, vec3(_e817));
param_94 = -1f;
phPut_f((&param_92), (&param_93), (&param_94));
let _e820 = (*h_1);
let _e823 = (*h_1);
let _e828 = phCh;
param_95 = (_e651 - vec3<f32>((0.012f - (0.03f * _e820)), (0.008f + (0.06f * _e823)), 0f));
param_96 = _e660;
param_97 = vec3((0.064f + (0.02f * _e828)));
phCut_f((&param_95), (&param_96), (&param_97));
let _e832 = (*h_1);
param_98 = 7i;
param_99 = mix(_e680, _e670, vec3(_e832));
param_100 = -1f;
phPut_f((&param_98), (&param_99), (&param_100));
return;
}
fn phDip_f(k_2: ptr<function, i32>) -> f32 {
var phi_6761_: f32;
var phi_6762_: f32;
var phi_6763_: f32;
var phi_6764_: f32;
var phi_6765_: f32;
let _e570 = (*k_2);
let _e577 = (_e570 - (i32(floor((f32(_e570) / f32(5i)))) * 5i));
let _e578 = (*k_2);
let _e579 = f32(_e578);
if (_e577 == 0i) {
let _e582 = given.uDrone;
phi_6764_ = _e582;
} else {
if (_e577 == 1i) {
let _e585 = given.uPad;
phi_6763_ = _e585;
} else {
if (_e577 == 2i) {
let _e588 = given.uTexture;
phi_6762_ = _e588;
} else {
if (_e577 == 3i) {
let _e591 = given.uPhrase;
phi_6761_ = _e591;
} else {
let _e593 = given.uLevel;
phi_6761_ = (0.4f * _e593);
}
let _e596 = phi_6761_;
phi_6762_ = _e596;
}
let _e598 = phi_6762_;
phi_6763_ = _e598;
}
let _e600 = phi_6763_;
phi_6764_ = _e600;
}
let _e602 = phi_6764_;
let _e603 = phBall;
let _e608 = (0.5f + (0.5f * cos((_e603 - (1.2566371f * _e579)))));
let _e610 = given.uCue;
let _e614 = (((0.7f - _e610) - (0.09f * _e579)) * 6.6666665f);
let _e617 = max((1f - (_e614 * _e614)), 0f);
let _e622 = given.uLevel;
let _e627 = given.uEnergy;
let _e632 = given.uTime;
if (_e577 == 4i) {
let _e644 = given.uHits;
phi_6765_ = ((4.4f * _e644) * (1f - _e644));
} else {
phi_6765_ = 0f;
}
let _e649 = phi_6765_;
let _e651 = (*k_2);
return clamp(((((((((_e608 * _e608) * _e608) * ((1.05f * _e602) + (0.08f * _e622))) * (0.7f + (0.6f * _e627))) + (0.04f * sin(((_e632 * 0.23f) + (_e579 * 2.4f))))) + ((1.1f * _e617) * _e617)) + _e649) + select(0f, 0.1f, (_e651 == 2i))), -0.12f, 1.1f);
}
fn phBy_f(a_3: ptr<function, vec4<f32>>, o_1: ptr<function, vec3<f32>>, d_6: ptr<function, vec3<f32>>, r_2: ptr<function, f32>) -> bool {
var phi_1629_: bool;
let _e573 = (*a_3);
let _e575 = (*o_1);
(*o_1) = (_e575 - _e573.xyz);
let _e578 = (*a_3)[3u];
let _e581 = (*o_1)[1u];
(*o_1)[1u] = (_e581 - (0.27f * _e578));
let _e583 = (*o_1);
let _e584 = (*d_6);
let _e585 = dot(_e583, _e584);
let _e586 = (*a_3)[3u];
let _e587 = (*r_2);
(*r_2) = (_e587 * _e586);
let _e589 = (*r_2);
let _e590 = (_e585 < _e589);
phi_1629_ = _e590;
if _e590 {
let _e591 = (*o_1);
let _e592 = (*o_1);
let _e596 = (*r_2);
let _e597 = (*r_2);
phi_1629_ = ((dot(_e591, _e592) - (_e585 * _e585)) < ((_e596 * _e597) - 0.0001f));
}
let _e602 = phi_1629_;
return _e602;
}
fn phPlace_f(k_3: ptr<function, i32>, g: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_6766_: vec4<f32>;
var phi_6767_: vec4<f32>;
var phi_6768_: vec4<f32>;
let _e571 = (*k_3);
let _e572 = f32(_e571);
let _e575 = given.uOwn[3i];
let _e577 = given.uVar;
if (_e577 < 0.5f) {
let _e580 = (*g)[0u];
let _e583 = (*g)[1u];
let _e594 = given.uOwn[5i];
let _e598 = phHens;
return vec4<f32>((0.64f * _e580), 0f, (0.64f * _e583), ((((1.04f + (0.5f * clamp(-(_e575), 0f, 1f))) - (0.12f * clamp(_e575, 0f, 1f))) + (0.17f * abs(_e594))) * clamp(((1.5f * (_e598 - _e572)) - 0.5f), 0f, 1f)));
}
let _e605 = (*k_3);
if (_e605 < 4i) {
let _e607 = phR1_;
let _e608 = phS1_;
let _e610 = (_e607 + (_e608 * _e572));
let _e611 = (*k_3);
let _e622 = phN1_;
phi_6768_ = vec4<f32>(_e610.x, _e610.y, (4f + (0.3f * f32((_e611 - (i32(floor((f32(_e611) / f32(2i)))) * 2i))))), (0.5f * clamp((1.25f * ((_e622 - _e572) + 0.8f)), 0f, 1f)));
} else {
let _e631 = (*k_3);
if (_e631 < 7i) {
let _e633 = phR2_;
let _e635 = phS2_;
let _e637 = (_e633 + (_e635 * (_e572 - 4f)));
let _e638 = (*k_3);
let _e649 = phN2_;
phi_6767_ = vec4<f32>(_e637.x, _e637.y, (1f + (0.2f * f32((_e638 - (i32(floor((f32(_e638) / f32(2i)))) * 2i))))), (0.26f * clamp((1.25f * ((_e649 - max(_e572, 5f)) + 4.8f)), 0f, 1f)));
} else {
let _e659 = (*k_3);
if (_e659 < 8i) {
phi_6766_ = vec4<f32>(0.66f, -0.152f, 3f, 0.48f);
} else {
let _e661 = (*k_3);
let _e664 = select(vec2<f32>(0.9f, -0.7f), vec2<f32>(-0.95f, -0.72f), vec2((_e661 < 9i)));
phi_6766_ = vec4<f32>(_e664.x, _e664.y, 7f, 1.25f);
}
let _e669 = phi_6766_;
phi_6767_ = _e669;
}
let _e671 = phi_6767_;
phi_6768_ = _e671;
}
let _e673 = phi_6768_;
return _e673;
}
fn smin_f(a_4: ptr<function, f32>, b_1: ptr<function, f32>, k_4: ptr<function, f32>) -> f32 {
let _e572 = (*b_1);
let _e573 = (*a_4);
let _e576 = (*k_4);
let _e579 = clamp((0.5f + ((0.5f * (_e572 - _e573)) / _e576)), 0f, 1f);
let _e580 = (*b_1);
let _e581 = (*a_4);
let _e583 = (*k_4);
return (mix(_e580, _e581, _e579) - ((_e583 * _e579) * (1f - _e579)));
}
fn phAlong_f(q_6: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e570 = (*q_6);
let _e571 = phHold;
let _e573 = (*q_6);
let _e575 = phHold[1u];
let _e578 = phHold[0u];
return vec2<f32>(dot(_e570, _e571), dot(_e573, vec2<f32>(-(_e575), _e578)));
}
fn phBoard_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
let _e578 = (*q_7);
param_101 = _e578;
let _e579 = phAlong_f((&param_101));
h_2 = _e579;
let _e580 = (*q_7);
let _e584 = h_2[0u];
let _e589 = h_2[1u];
param_102 = 1.2f;
param_103 = 2.3f;
let _e592 = h_2[0u];
param_104 = _e592;
let _e593 = phUp_f((&param_102), (&param_103), (&param_104));
param_105 = (length(_e580) - 1f);
param_106 = (length(max(vec2<f32>((abs((_e584 - 2.2f)) - 1.3f), ((abs(_e589) - 0.1f) - (0.06f * _e593))), vec2<f32>(0f, 0f))) - 0.02f);
param_107 = 0.16f;
let _e600 = smin_f((&param_105), (&param_106), (&param_107));
return _e600;
}
fn phRest_f(x_1: ptr<function, f32>) -> f32 {
var param_108: f32;
var param_109: f32;
var param_110: f32;
let _e573 = (*x_1);
let _e574 = floor(_e573);
let _e575 = (*x_1);
param_108 = 0.3f;
param_109 = 0.7f;
param_110 = (_e575 - _e574);
let _e577 = phUp_f((&param_108), (&param_109), (&param_110));
return (_e574 + _e577);
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var way: vec2<f32>;
var tip: vec2<f32>;
var up: vec3<f32>;
var fw: vec3<f32>;
var ro: vec3<f32>;
var rd: vec3<f32>;
var y_1: vec2<f32>;
var f1_: vec2<f32>;
var f2_: vec2<f32>;
var at1_: vec2<f32>;
var param_111: f32;
var param_112: f32;
var c_10: vec2<f32>;
var hq: vec2<f32>;
var param_113: vec2<f32>;
var u: vec2<f32>;
var g_1: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var q_8: vec3<f32>;
var fall: vec2<f32>;
var param_120: i32;
var param_121: vec2<f32>;
var param_122: vec4<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: vec4<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: i32;
var param_131: vec2<f32>;
var o_2: vec3<f32>;
var d_7: vec3<f32>;
var param_132: f32;
var param_133: i32;
var param_134: i32;
var param_135: f32;
var param_136: f32;
var q3_: vec3<f32>;
var hn: vec3<f32>;
var w_2: vec2<f32>;
var fan: vec2<f32>;
var param_137: vec2<f32>;
var param_138: i32;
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
var hw: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var uv_1: vec2<f32>;
var id: vec2<f32>;
var m: vec4<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var ball: vec3<f32>;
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
var g0_: vec4<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: vec4<f32>;
var param_193: f32;
var param_194: f32;
var g1_: vec4<f32>;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: vec4<f32>;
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
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: f32;
var param_221: f32;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var bp: vec3<f32>;
var ps: vec3<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var tc: vec2<f32>;
var param_245: f32;
var tw: vec2<f32>;
var on: vec2<f32>;
var param_246: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var h_3: vec2<f32>;
var param_254: vec2<f32>;
var pc: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: f32;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: vec3<f32>;
var param_283: vec3<f32>;
var param_284: f32;
var param_285: f32;
var param_286: vec3<f32>;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: f32;
var d1_: vec3<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: f32;
var d3_: vec3<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var tf: vec2<f32>;
var param_317: vec2<f32>;
var param_318: vec3<f32>;
var param_319: vec3<f32>;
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
var param_330: vec2<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: vec3<f32>;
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
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: vec3<f32>;
var param_353: f32;
var param_354: f32;
var param_355: vec3<f32>;
var param_356: f32;
var param_357: f32;
var param_358: vec3<f32>;
var param_359: vec3<f32>;
var param_360: vec2<f32>;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: vec3<f32>;
var param_371: f32;
var param_372: f32;
var param_373: vec3<f32>;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var bow: vec3<f32>;
var param_382: vec2<f32>;
var param_383: f32;
var cell: vec2<f32>;
var param_384: vec2<f32>;
var param_385: vec2<f32>;
var param_386: f32;
var param_387: vec3<f32>;
var param_388: vec3<f32>;
var param_389: f32;
var param_390: vec3<f32>;
var param_391: f32;
var param_392: vec3<f32>;
var param_393: vec3<f32>;
var param_394: vec2<f32>;
var param_395: vec2<f32>;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: vec3<f32>;
var param_399: vec3<f32>;
var param_400: vec3<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: vec3<f32>;
var param_405: f32;
var param_406: f32;
var param_407: vec3<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var phi_6770_: i32;
var phi_6773_: f32;
var phi_6774_: vec3<f32>;
var phi_6780_: i32;
var phi_6775_: i32;
var phi_6776_: f32;
var phi_6777_: f32;
var phi_2874_: bool;
var phi_6785_: i32;
var phi_2901_: bool;
var phi_6787_: bool;
var phi_2906_: bool;
var phi_6788_: vec3<f32>;
var phi_2932_: bool;
var phi_6816_: i32;
var phi_6815_: i32;
var phi_6814_: i32;
var phi_6813_: i32;
var phi_6877_: i32;
var phi_3024_: bool;
var phi_6818_: f32;
var phi_6823_: f32;
var phi_6824_: f32;
var phi_6825_: vec4<f32>;
var phi_6826_: vec3<f32>;
var phi_6827_: vec3<f32>;
var phi_6828_: f32;
var phi_6829_: f32;
var phi_6830_: vec3<f32>;
var phi_6831_: vec3<f32>;
var phi_6832_: i32;
var phi_6833_: i32;
var phi_6834_: i32;
var phi_6835_: i32;
var phi_6836_: f32;
var phi_6879_: i32;
var phi_6876_: i32;
var phi_6899_: vec3<f32>;
var phi_3480_: bool;
var phi_6902_: vec3<f32>;
var phi_6903_: vec3<f32>;
var phi_6910_: vec3<f32>;
var phi_6904_: vec2<f32>;
var phi_6905_: vec2<f32>;
var phi_6906_: vec2<f32>;
var phi_6907_: vec2<f32>;
var phi_6914_: f32;
var phi_6933_: vec2<f32>;
var phi_7001_: f32;
var phi_7021_: vec3<f32>;
var phi_7016_: vec3<f32>;
var phi_7006_: vec3<f32>;
var phi_7010_: vec3<f32>;
var phi_7011_: vec3<f32>;
var phi_7025_: vec3<f32>;
var phi_7080_: vec3<f32>;
var phi_7079_: vec3<f32>;
var phi_7078_: vec3<f32>;
var phi_6934_: vec3<f32>;
var phi_5231_: bool;
var phi_6967_: vec3<f32>;
var phi_5442_: bool;
var phi_6973_: vec3<f32>;
var phi_6970_: i32;
var local: vec3<f32>;
var phi_6974_: vec3<f32>;
var phi_6982_: vec3<f32>;
var phi_6987_: vec3<f32>;
var phi_6990_: vec3<f32>;
var phi_7089_: vec3<f32>;
var phi_7081_: vec3<f32>;
var local_1: i32;
var local_2: i32;
var local_3: i32;
var local_4: vec3<f32>;
let _e915 = given.uVar;
let _e916 = (_e915 > 0.5f);
let _e919 = given.uOwn[3i];
let _e922 = given.uOwn[4i];
let _e925 = given.uOwn[5i];
let _e926 = clamp(_e925, 0f, 1f);
let _e927 = clamp(_e922, 0f, 1f);
let _e930 = given.uRes[1u];
let _e931 = (1f / _e930);
let _e933 = given.uTime;
let _e934 = (_e933 * 0.83f);
phBall = (_e934 - (floor((_e934 / 6.2831855f)) * 6.2831855f));
let _e941 = given.uOwn[0i];
phDim = clamp(-(_e941), 0f, 1f);
phEve = clamp(_e941, 0f, 1f);
let _e947 = given.uOwn[2i];
phBare = clamp(-(_e947), 0f, 1f);
phInk = clamp(_e947, 0f, 1f);
phCh = clamp(-(_e925), 0f, 1f);
let _e954 = given.uLevel;
let _e958 = phEve;
let _e961 = phDim;
phSunC = mix(mix((vec3<f32>(1.36f, 1.22f, 0.98f) * (0.94f + (0.12f * _e954))), vec3<f32>(1.6f, 0.9f, 0.46f), vec3(_e958)), vec3<f32>(1.3f, 0.82f, 0.4f), vec3(_e961));
let _e964 = phEve;
let _e967 = phDim;
phSky = mix(mix(vec3<f32>(0.33f, 0.39f, 0.45f), vec3<f32>(0.27f, 0.25f, 0.4f), vec3(_e964)), vec3<f32>(0.04f, 0.055f, 0.11f), vec3(_e967));
phP = array<vec3<f32>, 5>(vec3<f32>(0.73f, 0.25f, 0.19f), vec3<f32>(0.89f, 0.68f, 0.27f), vec3<f32>(0.31f, 0.5f, 0.35f), vec3<f32>(0.31f, 0.46f, 0.57f), vec3<f32>(0.84f, 0.43f, 0.23f));
phi_6770_ = 0i;
loop {
let _e971 = phi_6770_;
if (_e971 < 5i) {
let _e974 = phP[_e971];
let _e977 = given.uKind[_e971];
let _e979 = phBare;
let _e982 = mix(mix(_e974, _e977, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3<f32>(0.83f, 0.7f, 0.52f), vec3((0.94f * _e979)));
let _e985 = phInk;
phP[_e971] = mix(_e982, (vec3<f32>(0.09f, 0.08f, 0.1f) + (_e982 * 0.12f)), vec3(_e985));
if (_e971 > 3i) {
break;
}
continue;
} else {
break;
}
continuing {
phi_6770_ = (_e971 + 1i);
}
}
let _e990 = phBare;
let _e993 = mix(vec3<f32>(0.95f, 0.9f, 0.79f), vec3<f32>(0.72f, 0.56f, 0.38f), vec3((0.9f * _e990)));
let _e994 = phInk;
phT[0i] = mix(_e993, vec3<f32>(0.93f, 0.42f, 0.15f), vec3(_e994));
let _e998 = phInk;
phT[1i] = mix(_e993, vec3<f32>(0.95f, 0.76f, 0.33f), vec3(_e998));
let _e1002 = phInk;
phWood = mix(vec3<f32>(0.84f, 0.69f, 0.49f), vec3<f32>(0.36f, 0.25f, 0.17f), vec3(_e1002));
let _e1005 = phBare;
phRed = mix(vec3<f32>(0.78f, 0.17f, 0.12f), vec3<f32>(0.74f, 0.5f, 0.36f), vec3((0.8f * _e1005)));
let _e1009 = phWood;
let _e1010 = phBare;
phGold = mix(vec3<f32>(0.85f, 0.55f, 0.18f), _e1009, vec3(_e1010));
let _e1014 = given.uTravel;
let _e1017 = (0.14f * sin((_e1014 * 0.05f)));
let _e1020 = given.uDrone;
let _e1023 = clamp(((0.2f * _e954) + (0.8f * _e1020)), 0f, 1f);
let _e1025 = given.uTone;
let _e1026 = (0.04f * _e1025);
let _e1027 = (0.07f - _e1026);
phHens = (5f + (select(2f, 4f, (_e919 < 0f)) * _e919));
let _e1032 = phHens;
phStep = (6.2831855f / _e1032);
phFrom = (0.6f + _e1017);
let _e1035 = (_e1017 - 0.9f);
phHold = vec2<f32>(cos(_e1035), sin(_e1035));
let _e1039 = phBall;
let _e1041 = phBall;
let _e1043 = vec2<f32>(cos(_e1039), sin(_e1041));
way = _e1043;
let _e1045 = given.uPad;
tip = (((vec2<f32>(sin((_e933 * 0.23f)), sin((_e933 * 0.17f))) * (0.02f + (0.05f * _e1045))) + (_e1043 * (0.03f * _e1023))) - vec2<f32>(0.04f, 0.04f));
let _e1059 = tip[0u];
let _e1061 = tip[1u];
let _e1063 = normalize(vec3<f32>(_e1059, 1f, _e1061));
up = _e1063;
let _e1065 = up[1u];
let _e1067 = up[0u];
let _e1070 = normalize(vec3<f32>(_e1065, -(_e1067), 0f));
let _e1071 = cross(_e1070, _e1063);
let _e1082 = transpose(mat3x3<f32>(_e1070, _e1063, _e1071));
let _e1083 = (_e922 < 0f);
let _e1086 = (0.5f + (select(0.85f, 0.2f, _e1083) * _e922));
let _e1087 = cos(_e1086);
let _e1091 = (0.06f * sin((_e933 * 0.043f)));
let _e1094 = given.uSpace;
let _e1098 = ((6.1f + (0.6f * _e1094)) + (0.6f * _e927));
let _e1103 = normalize(vec3<f32>(((0.05f - _e1091) * _e1087), -(sin(_e1086)), _e1087));
fw = _e1103;
let _e1105 = fw[2u];
let _e1107 = fw[0u];
let _e1110 = normalize(vec3<f32>(_e1105, 0f, -(_e1107)));
let _e1111 = (_e1082 * vec3<f32>(0f, 1f, 0f));
ro = (_e1082 * (vec3<f32>(0.24f, ((-0.29f + (0.29f * _e927)) + ((0.15f * (1f - _e927)) * max(_e926, clamp(-(_e919), 0f, 1f)))), 0.06f) - (_e1103 * _e1098)));
let _e1127 = (*p_4)[0u];
let _e1132 = (*p_4)[1u];
rd = (_e1082 * normalize((((_e1103 * 2.95f) + (_e1110 * _e1127)) + (cross(_e1103, _e1110) * _e1132))));
let _e1139 = (1f + (select(0.5f, 0.36f, _e1083) * _e922));
let _e1144 = given.uPhrase;
let _e1148 = ((0.025f * sin((_e933 * 0.37f))) + ((0.2f * _e1144) * sin(_e934)));
let _e1154 = (_e933 * 0.31f);
let _e1157 = ((0.5f + (0.03f * sin((_e933 * 0.13f)))) + ((0.22f * _e1020) * sin(_e1154)));
let _e1159 = (_e933 * 0.27f);
let _e1162 = (0.6f + ((0.14f * _e1045) * sin(_e1159)));
let _e1164 = mix(vec2<f32>(0f, -0.22f), vec2<f32>(-0.42f, 0.05f), vec2(_e927));
let _e1165 = (*p_4);
let _e1169 = (((_e1165 - _e1164) / vec2(_e1139)) + _e1164);
y_1 = _e1169;
let _e1173 = (vec2<f32>(cos(_e1157), sin(_e1157)) * 0.66f);
f1_ = _e1173;
let _e1177 = (vec2<f32>(cos(_e1162), sin(_e1162)) * 0.66f);
f2_ = _e1177;
at1_ = vec2<f32>(-0.28f, -0.3125f);
let _e1180 = PHWALL;
let _e1182 = vec2<f32>((0.36f - (0.05f * _e919)), (_e1180 - 0.025f));
param_111 = (3f + (2f * min(_e919, 0f)));
let _e1186 = phRest_f((&param_111));
phN1_ = _e1186;
param_112 = (1f + _e919);
let _e1188 = phRest_f((&param_112));
phN2_ = _e1188;
let _e1190 = f1_[0u];
phS1_ = vec2<f32>((0.5f * _e1190), 0f);
let _e1194 = f2_[0u];
phS2_ = vec2<f32>((0.26f * _e1194), 0f);
let _e1197 = phN1_;
let _e1199 = phS1_;
let _e1203 = f1_[1u];
phR1_ = ((vec2<f32>(-0.28f, -0.3125f) - (_e1199 * (0.5f * _e1197))) + vec2<f32>(0f, ((0.5f * _e1203) + 0.02f)));
let _e1208 = phN2_;
let _e1210 = phS2_;
let _e1214 = f2_[1u];
phR2_ = ((_e1182 - (_e1210 * (0.5f * _e1208))) + vec2<f32>(0f, ((0.26f * _e1214) + 0.01f)));
let _e1219 = phEve;
let _e1222 = phDim;
phSun = normalize(mix(mix(vec3<f32>(-0.68f, 0.6f, -0.22f), vec3<f32>(-0.9f, 0.35f, -0.12f), vec3(_e1219)), vec3<f32>(-0.45f, 0.78f, -0.3f), vec3(_e1222)));
if _e916 {
ro = vec3<f32>(_e1169.x, _e1169.y, 10f);
rd = vec3<f32>(0f, 0f, -1f);
let _e1230 = phSun;
phSun = normalize((_e1230 * vec3<f32>(0.9f, 1f, -2.3f)));
phi_6773_ = (_e931 / _e1139);
} else {
let _e1236 = rd[1u];
rd[1u] = min(_e1236, -0.02f);
let _e1238 = phSun;
phSun = (_e1082 * _e1238);
phi_6773_ = (_e931 * (_e1098 * 0.33898306f));
}
let _e1241 = phi_6773_;
let _e1243 = rd[1u];
let _e1244 = min(_e1243, -0.02f);
let _e1247 = (_e1241 / max(-(_e1244), 0.2f));
let _e1248 = ro;
let _e1250 = rd;
let _e1253 = ro[1u];
let _e1256 = (_e1248.xz - (_e1250.xz * (_e1253 / _e1244)));
c_10 = _e1256;
param_113 = _e1256;
let _e1257 = phAlong_f((&param_113));
hq = _e1257;
let _e1258 = phStep;
let _e1260 = phStep;
let _e1262 = vec2<f32>(cos(_e1258), sin(_e1260));
u = _e1262;
let _e1263 = phFrom;
let _e1264 = phStep;
let _e1268 = phFrom;
let _e1269 = phStep;
g_1 = vec2<f32>(cos((_e1263 + (7f * _e1264))), sin((_e1268 + (7f * _e1269))));
param_114 = _e1256;
let _e1274 = phBoard_f((&param_114));
let _e1275 = rd;
param_115 = (_e1256 - (_e1275.xz * (0.085f / _e1244)));
let _e1280 = phBoard_f((&param_115));
param_116 = min(_e1274, _e1280);
param_117 = _e1247;
let _e1282 = phOn_f((&param_116), (&param_117));
param_118 = _e1274;
param_119 = _e1247;
let _e1283 = phOn_f((&param_118), (&param_119));
let _e1284 = length(_e1256);
let _e1285 = ro;
let _e1286 = rd;
let _e1293 = (_e1285 + (_e1286 * ((-1.36f - dot(_e1285, _e1111)) / min(dot(_e1286, _e1111), -0.02f))));
q_8 = _e1293;
if (_e1283 > 0.01f) {
let _e1296 = c_10[0u];
let _e1298 = c_10[1u];
phi_6774_ = vec3<f32>(_e1296, 0.001f, _e1298);
} else {
phi_6774_ = _e1293;
}
let _e1301 = phi_6774_;
let _e1302 = rd;
let _e1303 = phSun;
let _e1305 = select(_e1303, _e1302, vec3(_e916));
let _e1307 = y_1[1u];
let _e1308 = PHWALL;
let _e1309 = (_e1307 > _e1308);
let _e1310 = PHWALL;
let _e1311 = y_1[1u];
let _e1315 = y_1[1u];
let _e1316 = PHWALL;
let _e1320 = max((0.62f - clamp(((_e1310 - _e1311) * 8f), 0f, 1f)), 0f);
let _e1324 = ((0.016f - (0.008f * _e1025)) + (0.02f * _e1320));
let _e1325 = phEve;
fall = mix(vec2<f32>(0.17f, -0.11f), vec2<f32>(0.32f, -0.06f), vec2(_e1325));
let _e1329 = y_1[0u];
let _e1331 = fall[0u];
let _e1333 = (_e1329 - (_e1331 * _e1320));
let _e1335 = fall[1u];
let _e1339 = at1_[1u];
let _e1340 = ((max((_e1315 - _e1316), 0f) - (_e1335 * _e1320)) + _e1339);
let _e1341 = vec2<f32>(_e1333, _e1340);
phi_6780_ = 0i;
phi_6775_ = select(6i, 9i, _e916);
loop {
let _e1344 = phi_6780_;
let _e1346 = phi_6775_;
phi_6815_ = _e1344;
if (_e1346 >= 0i) {
let _e1348 = g_1;
let _e1351 = g_1[1u];
let _e1353 = u[0u];
let _e1356 = g_1[0u];
let _e1358 = u[1u];
let _e1361 = vec2<f32>(dot(_e1348, _e1262), ((_e1351 * _e1353) - (_e1356 * _e1358)));
g_1 = _e1361;
param_120 = _e1346;
param_121 = _e1361;
let _e1362 = phPlace_f((&param_120), (&param_121));
if (_e1346 < 8i) {
if (_e916 && (_e1346 > 3i)) {
phi_6776_ = 1f;
} else {
phi_6776_ = (0.7f * _e926);
}
let _e1368 = phi_6776_;
phi_6777_ = (0.46f + (0.12f * _e1368));
} else {
phi_6777_ = 0.5f;
}
let _e1372 = phi_6777_;
let _e1373 = (_e1344 < 33554432i);
phi_2874_ = _e1373;
if _e1373 {
param_122 = _e1362;
let _e1374 = ro;
param_123 = _e1374;
let _e1375 = rd;
param_124 = _e1375;
param_125 = _e1372;
let _e1376 = phBy_f((&param_122), (&param_123), (&param_124), (&param_125));
phi_2874_ = _e1376;
}
let _e1378 = phi_2874_;
phi_6785_ = _e1344;
if _e1378 {
phi_6785_ = (((_e1344 << u32(5i)) + _e1346) + 1i);
}
let _e1384 = phi_6785_;
let _e1385 = (_e1384 < 33554432i);
phi_2906_ = _e1385;
if _e1385 {
if _e916 {
let _e1388 = ((_e1346 < 4i) || (_e1346 == 7i));
phi_2901_ = _e1388;
if _e1388 {
let _e1389 = y_1[1u];
let _e1390 = PHFRONT;
phi_2901_ = (_e1389 > _e1390);
}
let _e1393 = phi_2901_;
phi_6787_ = _e1393;
} else {
phi_6787_ = (_e1346 < 7i);
}
let _e1396 = phi_6787_;
phi_2906_ = _e1396;
}
let _e1398 = phi_2906_;
phi_2932_ = _e1398;
if _e1398 {
if _e916 {
phi_6788_ = vec3<f32>(_e1333, _e1340, 10f);
} else {
phi_6788_ = _e1301;
}
let _e1401 = phi_6788_;
param_126 = _e1362;
param_127 = _e1401;
param_128 = _e1305;
param_129 = (select(0.46f, 0.5f, _e916) + (0.05f * _e926));
let _e1405 = phBy_f((&param_126), (&param_127), (&param_128), (&param_129));
phi_2932_ = _e1405;
}
let _e1407 = phi_2932_;
phi_6816_ = _e1384;
if _e1407 {
phi_6816_ = (((_e1384 << u32(5i)) + _e1346) + 17i);
}
let _e1413 = phi_6816_;
local_1 = _e1413;
if (_e1346 < 1i) {
phi_6815_ = _e1413;
break;
}
continue;
} else {
break;
}
continuing {
let _e3312 = local_1;
phi_6780_ = _e3312;
phi_6775_ = (_e1346 - 1i);
}
}
let _e1417 = phi_6815_;
phC = vec4<f32>(0f, 0f, 0f, 0f);
phBest = 0f;
phMiss = 0f;
phN = vec3<f32>(0f, 0f, 0f);
phQ = vec3<f32>(0f, 0f, 0f);
phNext = 10000f;
phFar = 10000f;
phI = 0i;
phK = 0i;
phTu = vec4<f32>(1f, 0f, -1f, _e1241);
phi_6814_ = _e1417;
phi_6813_ = 0i;
phi_6877_ = 0i;
loop {
let _e1420 = phi_6814_;
let _e1422 = phi_6813_;
let _e1424 = phi_6877_;
phi_6876_ = _e1424;
if (_e1422 < 6i) {
let _e1427 = ((_e1420 & 31i) - 1i);
let _e1429 = (max(_e1427, 0i) & 15i);
if (_e1427 < 0i) {
phFar = -100000f;
}
let _e1431 = (_e1427 > 15i);
let _e1432 = (_e1429 < 4i);
let _e1433 = (_e1429 == 7i);
let _e1435 = (_e916 && _e1433);
let _e1437 = (_e1420 >> u32(5i));
let _e1438 = phFrom;
let _e1439 = phStep;
let _e1442 = (_e1438 + (_e1439 * f32(_e1429)));
param_130 = _e1429;
param_131 = vec2<f32>(cos(_e1442), sin(_e1442));
let _e1446 = phPlace_f((&param_130), (&param_131));
phAt = _e1446;
let _e1447 = (_e1429 == 9i);
local_2 = _e1437;
if _e1447 {
phi_6818_ = -1f;
} else {
let _e1448 = (_e1429 > 6i);
phi_3024_ = _e1448;
if !(_e1448) {
phi_3024_ = ((_e1429 - (i32(floor((f32(_e1429) / f32(2i)))) * 2i)) == 0i);
}
let _e1459 = phi_3024_;
phi_6818_ = select(-1f, 1f, _e1459);
}
let _e1462 = phi_6818_;
if _e916 {
if (_e1432 || _e1433) {
phi_6824_ = (_e1241 * 2.2f);
} else {
if (_e1429 > 7i) {
phi_6823_ = (0.013f + (0.016f * _e1094));
} else {
phi_6823_ = ((_e1241 * 4f) + 0.008f);
}
let _e1471 = phi_6823_;
phi_6824_ = _e1471;
}
let _e1473 = phi_6824_;
phi_6825_ = vec4<f32>(_e1462, 0f, -(_e1462), _e1473);
} else {
let _e1475 = phAt;
let _e1476 = _e1475.xz;
let _e1478 = (_e1476 * vec2<f32>(-1.5625f, -1.5625f));
let _e1480 = phAt[3u];
phi_6825_ = vec4<f32>(_e1478.x, _e1478.y, 1f, (_e1241 / max(_e1480, 0.05f)));
}
let _e1487 = phi_6825_;
phTurn = _e1487;
let _e1489 = phTurn[1u];
let _e1491 = phTurn[0u];
let _e1495 = phTurn[2u];
let _e1496 = (vec2<f32>(_e1489, -(_e1491)) * _e1495);
let _e1497 = !(_e1431);
if _e1497 {
let _e1498 = ro;
phi_6827_ = _e1498;
} else {
if _e916 {
phi_6826_ = vec3<f32>(_e1333, _e1340, 10f);
} else {
phi_6826_ = _e1301;
}
let _e1501 = phi_6826_;
phi_6827_ = _e1501;
}
let _e1503 = phi_6827_;
let _e1504 = phAt;
let _e1508 = phAt[3u];
let _e1510 = ((_e1503 - _e1504.xyz) / vec3(_e1508));
o_2 = _e1510;
let _e1511 = rd;
let _e1513 = select(_e1511, _e1305, vec3(_e1431));
d_7 = _e1513;
let _e1514 = _e1510.xz;
let _e1515 = phTurn;
let _e1519 = o_2[1u];
phO = vec3<f32>(dot(_e1514, _e1515.xy), _e1519, dot(_e1514, _e1496));
let _e1522 = _e1513.xz;
let _e1523 = phTurn;
let _e1527 = d_7[1u];
phD = vec3<f32>(dot(_e1522, _e1523.xy), _e1527, dot(_e1522, _e1496));
let _e1530 = phAt[3u];
phS = _e1530;
if _e1435 {
param_132 = -(_e1148);
let _e1532 = rot_f((&param_132));
let _e1533 = phO;
let _e1537 = ((_e1532 * (_e1533.xy + vec2<f32>(0f, 0.3f))) - vec2<f32>(0f, 0.3f));
phO[0u] = _e1537.x;
phO[1u] = _e1537.y;
}
let _e1542 = !(_e916);
if ((_e1542 || _e1432) || (_e1429 == 8i)) {
phi_6829_ = _e926;
} else {
if _e1447 {
phi_6828_ = 0.5f;
} else {
phi_6828_ = select(1f, 0f, _e1435);
}
let _e1548 = phi_6828_;
phi_6829_ = _e1548;
}
let _e1550 = phi_6829_;
phGo = _e1550;
let _e1551 = phGo;
let _e1554 = phCh;
phNeck = ((0.17f + (0.15f * _e1551)) - (0.06f * _e1554));
if _e1497 {
let _e1558 = phTurn[3u];
phi_6831_ = vec3<f32>(_e1558, 0f, 1f);
} else {
if _e916 {
phi_6830_ = vec3<f32>(_e1324, 0f, 0f);
} else {
phi_6830_ = vec3<f32>(0.004f, _e1027, 0f);
}
let _e1563 = phi_6830_;
phi_6831_ = _e1563;
}
let _e1565 = phi_6831_;
phW = _e1565;
if _e1542 {
phi_6835_ = _e1429;
} else {
if _e1432 {
phi_6834_ = (_e1429 + 1i);
} else {
if (_e1429 < 7i) {
phi_6833_ = (_e1429 - 2i);
} else {
if _e1435 {
phi_6832_ = 1i;
} else {
phi_6832_ = ((3i * _e1429) - 19i);
}
let _e1572 = phi_6832_;
phi_6833_ = _e1572;
}
let _e1574 = phi_6833_;
phi_6834_ = _e1574;
}
let _e1576 = phi_6834_;
phi_6835_ = _e1576;
}
let _e1578 = phi_6835_;
let _e1579 = select(0f, 1f, _e1435);
phEar = _e1579;
if _e1435 {
phi_6836_ = 0f;
} else {
param_133 = _e1578;
let _e1580 = phDip_f((&param_133));
phi_6836_ = (_e1580 * select(1f, 0.35f, (_e916 && (_e1429 > 7i))));
}
let _e1586 = phi_6836_;
param_134 = _e1578;
param_135 = _e1586;
param_136 = _e1579;
phHen_f((&param_134), (&param_135), (&param_136));
let _e1587 = phK;
phi_6879_ = _e1424;
if (_e1587 < 0i) {
phK = _e1429;
let _e1589 = phTurn;
phTu = _e1589;
phi_6879_ = _e1578;
}
let _e1591 = phi_6879_;
local_3 = _e1591;
if _e916 {
let _e1592 = phFar;
let _e1593 = phNext;
phFar = min(_e1592, _e1593);
}
if (_e1437 < 1i) {
phi_6876_ = _e1591;
break;
}
continue;
} else {
break;
}
continuing {
let _e3327 = local_2;
phi_6814_ = _e3327;
phi_6813_ = (_e1422 + 1i);
let _e3331 = local_3;
phi_6877_ = _e3331;
}
}
let _e1598 = phi_6876_;
let _e1600 = phC[3u];
let _e1602 = given.uHits;
let _e1603 = (_e1602 * _e1602);
let _e1605 = phTu[3u];
let _e1607 = ((_e1605 * 0.8f) + 0.001f);
let _e1608 = phK;
let _e1610 = (_e916 && (_e1608 == 7i));
let _e1611 = phK;
let _e1613 = (_e916 && (_e1611 > 7i));
let _e1614 = phC;
let _e1619 = phQ;
q3_ = _e1619;
let _e1620 = phN;
hn = normalize((_e1620 + vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e1631 = phT[(_e1598 - (i32(floor((f32(_e1598) / f32(2i)))) * 2i))];
let _e1633 = hn[0u];
let _e1634 = phTu;
let _e1638 = hn[2u];
let _e1640 = phTu[2u];
let _e1643 = phTu[1u];
let _e1645 = phTu[0u];
let _e1649 = ((_e1634.xy * _e1633) + (vec2<f32>(_e1643, -(_e1645)) * (_e1638 * _e1640)));
hn[0u] = _e1649.x;
hn[2u] = _e1649.y;
let _e1653 = q3_[0u];
let _e1656 = q3_[1u];
let _e1660 = q3_[0u];
let _e1662 = q3_[1u];
let _e1666 = vec2<f32>((((0.95f * _e1653) - (0.3f * _e1656)) + 0.028f), (((0.3f * _e1660) + (0.95f * _e1662)) + 0.01f));
w_2 = _e1666;
let _e1668 = q3_[2u];
let _e1670 = q3_[1u];
let _e1676 = q3_[0u];
fan = vec2<f32>(0f, 0f);
phEar = select(0f, 1f, _e1610);
let _e1681 = _e1619.xy;
param_137 = _e1681;
param_138 = _e1598;
let _e1682 = phFan_f((&param_137), (&param_138));
fan = _e1682;
let _e1683 = (40f * _e1607);
let _e1687 = w_2[1u];
let _e1690 = w_2[0u];
param_139 = (-0.3f - _e1683);
param_140 = (0.3f + _e1683);
param_141 = sin(((_e1687 * 165f) + (_e1690 * 22f)));
let _e1694 = phUp_f((&param_139), (&param_140), (&param_141));
param_142 = 0.06f;
param_143 = -0.06f;
let _e1695 = w_2[0u];
param_144 = _e1695;
let _e1696 = phUp_f((&param_142), (&param_143), (&param_144));
param_145 = ((length((_e1666 * vec2<f32>(10f, 16.666668f))) - 1f) * 0.06f);
param_146 = _e1607;
let _e1702 = phOn_f((&param_145), (&param_146));
let _e1703 = q3_[2u];
let _e1706 = (_e1702 * step(0.03f, abs(_e1703)));
let _e1707 = phI;
phi_6899_ = (_e1614.xyz / vec3(max(_e1600, 0.001f)));
if (_e1707 == 2i) {
let _e1717 = phP[(_e1598 - (i32(floor((f32(_e1598) / f32(5i)))) * 5i))];
let _e1719 = fan[1u];
param_147 = -0.012f;
param_148 = 0f;
let _e1727 = fan[0u];
param_149 = _e1727;
let _e1728 = phUp_f((&param_147), (&param_148), (&param_149));
phi_6899_ = (mix(_e1631, _e1717, vec3((_e1719 - (floor((_e1719 / 2f)) * 2f)))) * (1f - (0.3f * _e1728)));
}
let _e1733 = phi_6899_;
let _e1734 = phI;
let _e1735 = (_e1734 == 2i);
phi_3480_ = _e1735;
if _e1735 {
let _e1738 = given.uOwn[7i];
phi_3480_ = (clamp(_e1738, 0f, 1f) > 0f);
}
let _e1742 = phi_3480_;
let _e1743 = !(_e1610);
phi_6902_ = _e1733;
if (_e1742 && _e1743) {
let _e1745 = (_e1598 + 2i);
let _e1754 = phP[(_e1745 - (i32(floor((f32(_e1745) / f32(5i)))) * 5i))];
let _e1757 = given.uOwn[7i];
let _e1758 = clamp(_e1757, 0f, 1f);
let _e1759 = length(_e1681);
let _e1762 = fan[0u];
param_150 = (length(vec2<f32>((_e1759 - 0.262f), ((0.6f * _e1762) + 0.012f))) - 0.03f);
param_151 = _e1607;
let _e1768 = phOn_f((&param_150), (&param_151));
let _e1772 = phT[1i];
param_152 = (abs((_e1759 - 0.2f)) - 0.01f);
param_153 = _e1607;
let _e1776 = phOn_f((&param_152), (&param_153));
phi_6902_ = mix(mix(_e1733, _e1754, vec3((_e1758 * _e1768))), _e1772, vec3((_e1758 * _e1776)));
}
let _e1781 = phi_6902_;
let _e1782 = phI;
phi_6903_ = _e1781;
if ((_e1782 == 3i) && _e1743) {
param_154 = (length(vec2<f32>((fract((atan2(abs(_e1668), (_e1670 + 0.0001f)) * 2.55f)) - 0.5f), ((_e1676 - 0.1f) * 26f))) - 0.3f);
param_155 = (20f * _e1607);
let _e1793 = phOn_f((&param_154), (&param_155));
let _e1798 = phOver;
phi_6903_ = mix(_e1781, mix(mix(_e1781, mix(_e1631, (_e1781 * 0.55f), vec3((_e1694 * _e1696))), vec3(_e1706)), _e1631, vec3((_e1793 * (1f - _e1706)))), vec3(clamp((1f - (2f * _e1798)), 0f, 1f)));
}
let _e1805 = phi_6903_;
let _e1806 = phI;
phi_6910_ = _e1805;
if (_e1806 == 7i) {
let _e1808 = phRed;
param_156 = (length((_e1681 - vec2<f32>(-0.034f, 0.042f))) - 0.028f);
param_157 = _e1607;
let _e1814 = phOn_f((&param_156), (&param_157));
param_158 = (length(_e1681) - 0.064f);
param_159 = _e1607;
let _e1817 = phOn_f((&param_158), (&param_159));
param_160 = (length((_e1681 - vec2<f32>(0.016f, 0.014f))) - 0.0125f);
param_161 = _e1607;
let _e1824 = phOn_f((&param_160), (&param_161));
phi_6910_ = mix(mix(_e1805, select(_e1808, _e1805, vec3(_e1610)), vec3((_e1814 * _e1817))), vec3<f32>(0.06f, 0.06f, 0.06f), vec3(_e1824));
}
let _e1828 = phi_6910_;
if (_e1600 > 0.5f) {
let _e1831 = q3_[2u];
let _e1835 = phK;
phi_6905_ = (((_e1681 * 20f) + vec2((_e1831 * 9f))) + vec2((f32(_e1835) * 3f)));
} else {
if _e916 {
phi_6904_ = (_e1169 * 42f);
} else {
phi_6904_ = (_e1256 * 8f);
}
let _e1843 = phi_6904_;
phi_6905_ = _e1843;
}
let _e1845 = phi_6905_;
if _e916 {
phi_6907_ = (_e1169 * vec2<f32>(2f, 6f));
} else {
if (_e1282 > 0.01f) {
phi_6906_ = _e1257;
} else {
phi_6906_ = (_e1293.zx * vec2<f32>(0.5f, 0.3f));
}
let _e1851 = phi_6906_;
phi_6907_ = _e1851;
}
let _e1853 = phi_6907_;
hw = _e1853;
param_162 = _e1845;
let _e1854 = noise_f((&param_162));
param_163 = (_e1845 * 3.1f);
let _e1857 = noise_f((&param_163));
let _e1859 = ((0.6f * _e1854) + (0.4f * _e1857));
param_164 = 0.58f;
param_165 = (0.7f + ((3f * _e1607) * _e1600));
param_166 = _e1859;
let _e1863 = phUp_f((&param_164), (&param_165), (&param_166));
let _e1865 = phInk;
let _e1868 = ((0.75f * _e1863) * (1f - (0.7f * _e1865)));
let _e1870 = hw[0u];
let _e1874 = hw[1u];
let _e1876 = hw[0u];
param_167 = vec2<f32>(((_e1870 * 1.2f) + 3f), ((_e1874 * 12f) + (0.8f * sin((_e1876 * 1.7f)))));
let _e1882 = noise_f((&param_167));
let _e1883 = phWood;
let _e1887 = mix(_e1828, _e1883, vec3((_e1868 * select(1f, 0f, _e1613))));
if _e916 {
phi_6914_ = 1f;
} else {
let _e1888 = ro[1u];
let _e1889 = rd[1u];
let _e1890 = phFar;
phi_6914_ = (0.55f + (0.45f * clamp(((_e1888 + (_e1889 * _e1890)) * 3.3333333f), 0f, 1f)));
}
let _e1898 = phi_6914_;
param_168 = _e1887;
let _e1899 = hn;
param_169 = _e1899;
param_170 = 1f;
param_171 = _e1898;
let _e1900 = phLit_f((&param_168), (&param_169), (&param_170), (&param_171));
let _e1901 = phSunC;
let _e1903 = phInk;
let _e1905 = hn;
let _e1906 = phSun;
let _e1907 = rd;
param_172 = _e1887;
let _e1915 = phLin_f((&param_172));
let _e1918 = given.uKind[4i];
param_173 = _e1918;
let _e1919 = phLin_f((&param_173));
let _e1926 = ((_e1900 + (((_e1901 * 0.25f) * _e1903) * pow(clamp(dot(_e1905, normalize((_e1906 - _e1907))), 0f, 1f), 24f))) + ((((_e1915 * _e1919) * _e1603) * 0.8f) * select(0f, 1f, (_e1598 == 4i))));
let _e1928 = c_10[1u];
let _e1930 = c_10[0u];
let _e1933 = (atan2(_e1928, (_e1930 + 0.0001f)) * 0.15915494f);
let _e1934 = y_1[0u];
let _e1937 = PHFRONT;
let _e1939 = y_1[1u];
let _e1942 = vec2<f32>(((_e1934 * 0.58823526f) + 0.5f), (((_e1937 - 0.012f) - _e1939) * 8.333334f));
uv_1 = _e1942;
let _e1943 = (_e1942 * vec2<f32>(44f, 3f));
let _e1944 = floor(_e1943);
id = _e1944;
if _e916 {
phi_6933_ = ((_e1944 + vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.022727273f, 0.33333334f));
} else {
phi_6933_ = vec2<f32>(fract((_e1933 + 0.5f)), (1f - clamp((_e1284 * 2.3809524f), 0f, 1f)));
}
let _e1954 = phi_6933_;
param_174 = _e1954;
let _e1955 = piece_f((&param_174));
m = _e1955;
let _e1957 = m[3u];
let _e1961 = (_e1955.xyz / vec3(max(_e1957, 0.02f)));
m[0u] = _e1961.x;
m[1u] = _e1961.y;
m[2u] = _e1961.z;
if !(_e916) {
let _e1971 = fract((_e1933 - (_e1035 * 0.15915494f)));
let _e1972 = (_e1971 * 16f);
let _e1973 = phBare;
param_175 = 0.78f;
param_176 = 0.5f;
param_177 = _e1859;
let _e1976 = phUp_f((&param_175), (&param_176), (&param_177));
let _e1977 = ((0.9f - (0.75f * _e1973)) * _e1976);
let _e1978 = phMiss;
let _e1979 = (1f - _e1978);
let _e1981 = i32(min(_e1972, 15f));
let _e1986 = phInk;
let _e1989 = (mix(vec3<f32>(0.86f, 0.72f, 0.53f), vec3<f32>(0.73f, 0.54f, 0.34f), vec3(((0.8f * _e1882) * _e1882))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.46f, 0.31f, 0.24f), vec3(_e1986)));
param_178 = vec3<f32>(0.68f, 0.79f, 0.73f);
let _e1990 = phGround_f((&param_178));
let _e1992 = phP[2i];
let _e1993 = phT[1i];
let _e1994 = phInk;
let _e1996 = mix(_e1992, _e1993, vec3(_e1994));
let _e2000 = way[0u];
let _e2002 = way[1u];
let _e2005 = ((_e1111 * -1.08f) + (vec3<f32>(_e2000, 0f, _e2002) * (0.36f * _e1023)));
ball = _e2005;
let _e2010 = phHold[1u];
let _e2013 = phHold[0u];
let _e2016 = hq[1u];
param_179 = 1f;
param_180 = 1.2f;
let _e2020 = hq[0u];
param_181 = _e2020;
let _e2021 = phUp_f((&param_179), (&param_180), (&param_181));
let _e2024 = (mix((_e1256 / vec2(max(_e1284, 0.0001f))), (vec2<f32>(-(_e2010), _e2013) * sign(_e2016)), vec2(_e2021)) + vec2<f32>(0.00001f, 0.00001f));
let _e2029 = normalize(vec3<f32>(_e2024.x, _e2024.y, 0.1f).xzy);
phi_7021_ = vec3<f32>(0f, 0f, 0f);
phi_7016_ = _e1989;
if (_e1282 > 0f) {
let _e2033 = given.uBands[_e1981];
let _e2035 = given.uEnergy;
let _e2040 = (0.05f + (0.06f * clamp((_e2033 * (0.7f + _e2035)), 0f, 1f)));
let _e2042 = (fract(_e1972) - 0.5f);
let _e2048 = (((_e1284 - 0.935f) + _e2040) / _e2040);
let _e2057 = phRed;
param_182 = (abs(((_e2042 * 0.3926991f) * _e1284)) - ((0.045f * sqrt(max((1f - (_e2048 * _e2048)), 0f))) * (0.75f + (0.45f * _e2048))));
param_183 = _e1247;
let _e2070 = phOn_f((&param_182), (&param_183));
let _e2077 = phRed;
param_184 = (abs((_e1284 - 0.975f)) - 0.017f);
param_185 = _e1247;
let _e2081 = phOn_f((&param_184), (&param_185));
param_186 = (abs((_e1284 - 0.45f)) - 0.006f);
param_187 = _e1247;
let _e2088 = phOn_f((&param_186), (&param_187));
let _e2093 = given.uTexture;
let _e2096 = given.uKeys;
let _e2100 = given.uMic;
let _e2109 = (1f - _e1602);
let _e2113 = given.uLoop;
param_188 = (fract((_e1933 - _e2113)) - 0.5f);
param_189 = 160f;
let _e2117 = phIn_f((&param_188), (&param_189));
let _e2120 = (_e2117 * clamp((_e954 * 2f), 0f, 1f));
param_190 = _e1256;
param_191 = 0f;
let _e2121 = m;
param_192 = _e2121;
param_193 = _e2120;
param_194 = _e1247;
let _e2122 = phGrain_f((&param_190), (&param_191), (&param_192), (&param_193), (&param_194));
g0_ = _e2122;
let _e2123 = rd;
let _e2125 = rd[1u];
param_195 = (_e1256 + ((_e2123.xz / vec2(_e2125)) * ((0.004f + ((((0.1f * _e2093) + (0.06f * _e2096)) + (0.08f * _e2100)) * abs(sin((_e933 * 1.7f))))) + ((0.5f * _e1602) * _e2109))));
param_196 = 1f;
let _e2130 = m;
param_197 = _e2130;
param_198 = _e2120;
param_199 = _e1247;
let _e2131 = phGrain_f((&param_195), (&param_196), (&param_197), (&param_198), (&param_199));
g1_ = _e2131;
let _e2134 = g0_[3u];
let _e2137 = phFrom;
let _e2141 = phHens;
let _e2144 = floor(((fract((_e1933 - (_e2137 * 0.15915494f))) * _e2141) + 0.5f));
let _e2145 = phFrom;
let _e2146 = phStep;
let _e2148 = (_e2145 + (_e2146 * _e2144));
let _e2149 = phHens;
if (_e2144 > (_e2149 - 0.5f)) {
phi_7001_ = 1f;
} else {
let _e2152 = phHens;
param_200 = 0.35f;
param_201 = 1f;
param_202 = (_e2152 - _e2144);
let _e2154 = phUp_f((&param_200), (&param_201), (&param_202));
phi_7001_ = _e2154;
}
let _e2156 = phi_7001_;
let _e2157 = phFrom;
let _e2158 = phStep;
let _e2159 = phHens;
let _e2164 = (_e2157 + (_e2158 * min((ceil(_e2159) - 1f), 4f)));
let _e2167 = vec2<f32>(cos(_e2148), sin(_e2148));
param_203 = (length((_e1256 - (_e2167 * 0.5f))) - 0.012f);
param_204 = _e1247;
let _e2178 = phOn_f((&param_203), (&param_204));
let _e2181 = mix(mix(mix(mix(mix(_e1989, select(_e2057, _e1996, vec3(((_e1981 - (i32(floor((f32(_e1981) / f32(2i)))) * 2i)) == 0i))), vec3(((_e1977 * _e2070) * step(abs(_e2048), 1f)))), _e2077, vec3((_e1977 * _e2081))), _e1996, vec3((_e1977 * _e2088))), _e2122.xyz, vec3(_e2134)), vec3<f32>(0.16f, 0.1f, 0.07f), vec3((step(0.1f, _e2156) * _e2178)));
let _e2182 = length((_e1256 - (vec2<f32>(cos(_e2164), sin(_e2164)) * 0.34f)));
let _e2187 = given.uCue;
param_205 = ((_e2182 - 0.06f) - (0.5f * _e2109));
param_206 = 400f;
let _e2192 = phIn_f((&param_205), (&param_206));
param_207 = _e2182;
param_208 = 40f;
let _e2194 = phIn_f((&param_207), (&param_208));
param_209 = (fract(((_e1971 + _e2187) + 0.5f)) - 0.5f);
param_210 = 50f;
let _e2199 = phIn_f((&param_209), (&param_210));
param_211 = 0.75f;
param_212 = 0.9f;
param_213 = _e1284;
let _e2203 = phUp_f((&param_211), (&param_212), (&param_213));
param_214 = 1.08f;
param_215 = 1f;
param_216 = _e1284;
let _e2205 = phUp_f((&param_214), (&param_215), (&param_216));
let _e2208 = phSunC;
let _e2210 = phSun[1u];
param_217 = _e1284;
param_218 = 0.15f;
let _e2215 = phIn_f((&param_217), (&param_218));
let _e2216 = phDim;
let _e2219 = phSunC;
param_219 = _e1918;
let _e2220 = phLin_f((&param_219));
let _e2224 = phSky;
param_220 = length((_e1256 - (_e2167 * 0.64f)));
param_221 = 40f;
let _e2229 = phIn_f((&param_220), (&param_221));
param_222 = _e2181;
let _e2234 = phLin_f((&param_222));
let _e2235 = (((((_e2208 * clamp(_e2210, 0f, 1f)) * 1.3f) * _e1979) * mix(1f, _e2215, _e2216)) + ((mix(_e2219, (_e2220 * 2.5f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((_e1603 * (0.7f * (_e2192 + _e2194))) + (((_e2187 * ((0.9f * _e2199) + 0.15f)) * _e2203) * _e2205))) + (_e2224 * (1f - ((0.45f * _e2156) * _e2229)))));
param_223 = _e2131.xyz;
let _e2238 = phLin_f((&param_223));
let _e2241 = g1_[3u];
param_224 = -0.03f;
param_225 = -0.004f;
param_226 = _e1274;
let _e2244 = phUp_f((&param_224), (&param_225), (&param_226));
let _e2247 = phSun;
phi_7021_ = (mix((_e2234 * _e2235), (_e2238 * _e2235), vec3(_e2241)) * (1f + ((0.2f * _e2244) * clamp(dot(_e2029.xz, _e2247.xz), 0f, 1f))));
phi_7016_ = _e2181;
}
let _e2255 = phi_7021_;
let _e2257 = phi_7016_;
phi_7025_ = vec3<f32>();
if (_e1282 < 1f) {
let _e2259 = ro;
let _e2260 = (_e2259 - _e2005);
let _e2261 = (_e1293 - _e2005);
let _e2262 = rd;
let _e2263 = dot(_e2260, _e2262);
let _e2268 = sqrt(max((dot(_e2260, _e2260) - (_e2263 * _e2263)), 0f));
param_227 = (_e2268 - 0.165f);
param_228 = _e1241;
let _e2270 = phOn_f((&param_227), (&param_228));
let _e2271 = rd;
let _e2273 = (_e2260 - (_e2271 * _e2263));
let _e2279 = (_e2273 - (_e2271 * sqrt(max((0.0272f - (_e2268 * _e2268)), 0f))));
bp = _e2279;
if (_e2270 > 0.5f) {
phi_7006_ = (_e2005 + _e2279);
} else {
phi_7006_ = _e1293;
}
let _e2283 = phi_7006_;
ps = _e2283;
let _e2284 = phSun;
let _e2286 = ps[1u];
let _e2289 = phSun[1u];
ps = (_e2283 + (_e2284 * (-(_e2286) / max(_e2289, 0.1f))));
let _e2295 = (dot(_e2273, _e1111) / _e1087);
let _e2303 = ball[0u];
let _e2304 = (((dot(_e2273, (_e1082 * _e1110)) / max(abs(_e2295), 0.05f)) * 0.95f) + _e2303);
let _e2312 = phHens;
let _e2321 = _e1293.xz;
let _e2322 = length(_e2321);
let _e2323 = dot(_e2321, vec2<f32>(0.86f, 0.5f));
param_229 = 2.4f;
param_230 = 2.7f;
param_231 = _e2323;
let _e2324 = phUp_f((&param_229), (&param_230), (&param_231));
param_232 = 2.9f;
param_233 = 3.2f;
param_234 = _e2323;
let _e2325 = phUp_f((&param_232), (&param_233), (&param_234));
let _e2328 = q_8[0u];
let _e2331 = q_8[2u];
param_235 = -1.9f;
param_236 = -2.3f;
param_237 = ((_e2328 * 0.86f) - (_e2331 * 0.3f));
let _e2334 = phUp_f((&param_235), (&param_236), (&param_237));
let _e2337 = ps;
param_238 = _e2337.xz;
let _e2339 = phBoard_f((&param_238));
param_239 = (_e1026 - 0.07f);
param_240 = _e1027;
param_241 = _e2339;
let _e2340 = phUp_f((&param_239), (&param_240), (&param_241));
let _e2342 = phSun;
let _e2344 = phSun;
param_242 = 0.14f;
param_243 = 0.18f;
param_244 = length((_e2261 - (_e2344 * dot(_e2261, _e2342))));
let _e2348 = phUp_f((&param_242), (&param_243), (&param_244));
let _e2350 = phDim;
let _e2356 = (((_e2340 * _e1979) * _e2348) * (1f - ((0.85f * (1f - _e2350)) * clamp(((_e2324 - _e2325) + _e2334), 0f, 1f))));
let _e2359 = given.uOwn[6i];
let _e2360 = clamp(_e2359, 0f, 1f);
phi_7010_ = _e1990;
if (_e2360 > 0f) {
param_245 = 0.55f;
let _e2362 = rot_f((&param_245));
let _e2364 = ((_e2362 * _e2321) * vec2<f32>(2.3809524f, 2.3809524f));
tc = _e2364;
tw = (abs((fract(_e2364) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.25f, 0.25f));
let _e2369 = (_e1247 * 2.3809524f);
let _e2371 = tw[0u];
let _e2376 = tw[1u];
on = vec2<f32>(clamp((0.5f - (_e2371 / _e2369)), 0f, 1f), clamp((0.5f - (_e2376 / _e2369)), 0f, 1f));
let _e2382 = tc[0u];
let _e2385 = tc[1u];
param_246 = vec2<f32>((_e2382 * 30f), (_e2385 * 6f));
let _e2388 = noise_f((&param_246));
let _e2389 = tc[0u];
let _e2391 = tc[1u];
param_247 = vec2<f32>((_e2389 * 6f), (_e2391 * 30f));
let _e2394 = noise_f((&param_247));
let _e2404 = phP[3i];
param_248 = _e2404;
let _e2405 = phGround_f((&param_248));
let _e2407 = on[0u];
let _e2409 = on[1u];
phi_7010_ = mix(_e1990, mix((mix(vec3<f32>(0.96f, 0.93f, 0.86f), _e2405, vec3((0.1f + (0.39f * (_e2407 + _e2409))))) * (0.9f + ((0.14f * ((_e2388 + _e2394) - 1f)) * clamp((1.4f - (_e1247 * 47.61905f)), 0f, 1f)))), _e1990, vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e2360));
}
let _e2420 = phi_7010_;
param_249 = (_e2420 * (0.95f + (0.06f * _e1882)));
let _e2424 = phLin_f((&param_249));
let _e2425 = phSunC;
let _e2427 = phSun;
param_250 = _e2322;
param_251 = 0.16f;
let _e2431 = phIn_f((&param_250), (&param_251));
let _e2432 = phDim;
let _e2435 = phSky;
param_252 = _e2322;
param_253 = 0.9f;
let _e2436 = phIn_f((&param_252), (&param_253));
let _e2441 = (_e2424 * (((((_e2425 * 1.2f) * dot(_e1111, _e2427)) * _e2356) * mix(1f, _e2431, _e2432)) + (_e2435 * (1.15f - (0.5f * _e2436)))));
let _e2443 = clamp(-(_e2359), 0f, 1f);
phi_7011_ = _e2441;
if (_e2443 > 0f) {
let _e2448 = floor((_e2321 * vec2<f32>(1.3513514f, 1.3513514f)));
param_254 = (_e2448 + vec2<f32>(5f, 5f));
let _e2450 = hash22_f((&param_254));
h_3 = _e2450;
let _e2457 = h_3[0u];
let _e2462 = h_3[1u];
let _e2468 = ((((_e2448 + vec2<f32>(0.5f, 0.5f)) + ((_e2450 - vec2<f32>(0.5f, 0.5f)) * 0.22f)) * 0.74f) + (vec2<f32>(sin((_e1154 + (_e2457 * 9f))), cos((_e1159 + (_e2462 * 9f)))) * 0.015f));
pc = _e2468;
let _e2469 = length((_e2321 - _e2005.xz));
let _e2470 = (_e2321 - _e2468);
let _e2471 = length(_e2470);
let _e2472 = h_3[1u];
let _e2473 = (0.13f * _e2472);
let _e2474 = (0.17f + _e2473);
let _e2475 = q_8[2u];
let _e2477 = pc[1u];
let _e2479 = q_8[0u];
let _e2481 = pc[0u];
let _e2485 = h_3[0u];
let _e2487 = (atan2((_e2475 - _e2477), ((_e2479 - _e2481) + 0.00001f)) + (_e2485 * 6f));
param_255 = ((_e2321 * vec2<f32>(1.1f, 3.2f)) + vec2<f32>((_e933 * 0.12f), 0f));
let _e2502 = noise_f((&param_255));
param_256 = ((_e2321 * vec2<f32>(3f, 11f)) - vec2((_e933 * 0.2f)));
let _e2510 = noise_f((&param_256));
param_257 = vec3<f32>(0.23f, 0.37f, 0.34f);
let _e2514 = phGround_f((&param_257));
param_258 = _e2514;
let _e2515 = phLin_f((&param_258));
let _e2517 = phSky;
let _e2518 = phSunC;
let _e2523 = phSky;
let _e2525 = phSunC;
param_259 = -0.2f;
param_260 = 0.9f;
param_261 = ((((sin(((_e2469 * 24f) - (_e933 * 1.4f))) * exp((-1.3f * _e2469))) * (0.6f + (0.6f * _e1020))) + (1.1f * (_e2502 - 0.5f))) + (0.25f * (_e2510 - 0.5f)));
let _e2529 = phUp_f((&param_259), (&param_260), (&param_261));
param_262 = (_e2471 - _e2474);
param_263 = _e1247;
let _e2534 = phOn_f((&param_262), (&param_263));
let _e2535 = h_3[0u];
param_264 = ((abs(sin((0.5f * _e2487))) * _e2471) - 0.022f);
param_265 = _e1247;
let _e2543 = phOn_f((&param_264), (&param_265));
let _e2545 = ((_e2534 * step(0.3f, _e2535)) * (1f - _e2543));
let _e2546 = h_3[1u];
param_266 = vec2<f32>((_e2487 * 5f), (_e2471 * 4f));
let _e2552 = noise_f((&param_266));
param_267 = (_e2473 + 0.14f);
param_268 = _e2474;
param_269 = _e2471;
let _e2557 = phUp_f((&param_267), (&param_268), (&param_269));
let _e2561 = h_3[0u];
param_270 = ((length((_e2470 - vec2<f32>(0.05f, -0.03f))) - _e2474) - 0.01f);
param_271 = 0.05f;
let _e2568 = phOn_f((&param_270), (&param_271));
param_272 = ((mix(vec3<f32>(0.36f, 0.52f, 0.3f), vec3<f32>(0.56f, 0.6f, 0.33f), vec3(_e2546)) * (0.86f + (0.14f * _e2552))) * (1f - (0.25f * _e2557)));
let _e2574 = phLin_f((&param_272));
let _e2575 = phSunC;
param_273 = _e2322;
param_274 = 0.16f;
let _e2578 = phIn_f((&param_273), (&param_274));
let _e2579 = phDim;
let _e2582 = phSky;
param_275 = _e1918;
let _e2587 = phLin_f((&param_275));
param_276 = ((_e2469 - 0.45f) - (1.3f * (1f - _e1602)));
param_277 = 30f;
let _e2595 = phIn_f((&param_276), (&param_277));
phi_7011_ = mix(_e2441, (mix((mix(((_e2515 * 0.5f) * (_e2517 + ((_e2518 * 0.4f) * _e2356))), ((_e2523 * 0.9f) + ((_e2525 * 0.28f) * _e2356)), vec3((_e2529 * 0.6f))) * (1f - (((0.5f * step(0.3f, _e2561)) * _e2568) * (1f - _e2545)))), (_e2574 * ((((_e2575 * 1.2f) * _e2356) * mix(1f, _e2578, _e2579)) + _e2582)), vec3(_e2545)) + ((((_e2587 * _e1602) * _e1602) * 0.9f) * _e2595)), vec3(_e2443));
}
let _e2601 = phi_7011_;
let _e2602 = phSunC;
param_278 = ((((((abs((fract(((_e2304 * 5f) + 0.5f)) - 0.5f)) * 0.2f) * _e2295) + step((0.1f * _e2312), abs(_e2304))) + step(_e2295, 0.1f)) + step(1f, _e2295)) - 0.006f);
param_279 = _e1241;
let _e2605 = phOn_f((&param_278), (&param_279));
let _e2609 = phWood;
let _e2610 = phRed;
let _e2612 = bp[1u];
param_280 = (abs(_e2612) - 0.035f);
param_281 = _e1241;
let _e2615 = phOn_f((&param_280), (&param_281));
param_282 = mix(_e2609, _e2610, vec3((0.9f * _e2615)));
param_283 = (_e2279 / vec3(max(length(_e2279), 0.0001f)));
param_284 = _e2340;
param_285 = 1f;
let _e2623 = phLit_f((&param_282), (&param_283), (&param_284), (&param_285));
phi_7025_ = mix(mix(_e2601, (vec3<f32>(0.17f, 0.13f, 0.08f) * _e2602), vec3((0.9f * _e2605))), _e2623, vec3(_e2270));
}
let _e2627 = phi_7025_;
param_286 = _e1989;
param_287 = _e2029;
param_288 = 0.8f;
param_289 = 0.9f;
let _e2628 = phLit_f((&param_286), (&param_287), (&param_288), (&param_289));
let _e2631 = given.uOwn[7i];
let _e2633 = clamp(-(_e2631), 0f, 1f);
phi_7080_ = _e2255;
phi_7079_ = _e2628;
phi_7078_ = _e2627;
if (_e2633 > 0f) {
param_290 = _e2257;
let _e2635 = phLin_f((&param_290));
let _e2637 = phP[1i];
param_291 = _e1918;
let _e2646 = phLin_f((&param_291));
param_292 = (_e1284 - (1.1f * (1f - _e1602)));
param_293 = 14f;
let _e2652 = phIn_f((&param_292), (&param_293));
param_294 = _e2257;
let _e2658 = phLin_f((&param_294));
let _e2660 = (0.9f * _e2633);
param_295 = max((length(_e1293.xz) - 1f), 0f);
param_296 = 0.9f;
let _e2670 = phIn_f((&param_295), (&param_296));
phi_7080_ = mix(_e2255, ((((_e2635 * mix(vec3<f32>(1f, 0.8f, 0.5f), _e2637, vec3<f32>(0.2f, 0.2f, 0.2f))) * (2.5f - (1.1f * _e1284))) * (0.75f + (0.4f * _e954))) + (((_e2646 * _e1602) * _e1602) * _e2652)), vec3((_e2633 * 0.95f)));
phi_7079_ = mix(_e2628, (_e2658 * vec3<f32>(0.9f, 0.5f, 0.22f)), vec3(_e2660));
phi_7078_ = ((_e2627 * (1f - _e2660)) + ((vec3<f32>(0.24f, 0.14f, 0.06f) * _e2633) * _e2670));
}
let _e2674 = phi_7080_;
let _e2676 = phi_7079_;
let _e2678 = phi_7078_;
phi_7089_ = mix(_e2678, mix(_e2676, _e2674, vec3(_e1283)), vec3(_e1282));
phi_7081_ = _e1926;
} else {
param_297 = ((_e1341 - vec2<f32>(-0.28f, -0.3125f)) * vec2<f32>(2f, 2f));
param_298 = _e1173;
let _e2685 = phN1_;
param_299 = _e2685;
let _e2686 = phRow_f((&param_297), (&param_298), (&param_299));
d1_ = _e2686;
param_300 = _e1341;
param_301 = _e1148;
let _e2687 = phBow_f((&param_300), (&param_301));
d3_ = _e2687;
let _e2688 = phMiss;
let _e2690 = d1_[0u];
let _e2692 = d1_[1u];
let _e2695 = d3_[0u];
let _e2697 = d3_[1u];
let _e2699 = d3_[2u];
param_302 = min(min(_e2690, _e2692), min(_e2695, min(_e2697, _e2699)));
param_303 = _e1324;
let _e2703 = phOn_f((&param_302), (&param_303));
let _e2708 = y_1[0u];
let _e2709 = y_1[1u];
let _e2711 = (_e2708 + (0.55f * _e2709));
param_304 = -0.95f;
param_305 = -0.86f;
param_306 = _e2711;
let _e2712 = phUp_f((&param_304), (&param_305), (&param_306));
param_307 = 0.99f;
param_308 = 0.9f;
param_309 = _e2711;
let _e2713 = phUp_f((&param_307), (&param_308), (&param_309));
param_310 = 0.02f;
param_311 = 0f;
param_312 = (abs((_e2711 - 0.3f)) - 0.014f);
let _e2718 = phUp_f((&param_310), (&param_311), (&param_312));
let _e2724 = given.uCue;
let _e2727 = ((_e2711 + 1.2f) - (2.6f * (1f - _e2724)));
if _e1309 {
param_313 = vec3<f32>(0.9f, 0.885f, 0.84f);
let _e2728 = phGround_f((&param_313));
phi_6934_ = (_e2728 * ((0.96f + (0.02f * _e1882)) + (0.03f * _e1859)));
} else {
let _e2734 = phWood;
param_314 = 0.5f;
param_315 = 0.75f;
param_316 = _e1882;
let _e2735 = phUp_f((&param_314), (&param_315), (&param_316));
let _e2739 = phInk;
phi_6934_ = mix(mix(vec3<f32>(0.54f, 0.68f, 0.58f), _e2734, vec3((0.6f * _e2735))), vec3<f32>(0.2f, 0.2f, 0.2f), vec3((0.6f * _e2739)));
}
let _e2744 = phi_6934_;
phi_5231_ = _e1309;
if _e1309 {
let _e2747 = given.uOwn[6i];
phi_5231_ = (clamp(_e2747, 0f, 1f) > 0f);
}
let _e2751 = phi_5231_;
phi_6967_ = _e2744;
if _e2751 {
let _e2752 = (_e1169 * vec2<f32>(5.6179776f, 5.6179776f));
let _e2755 = (fract(_e2752) - vec2<f32>(0.5f, 0.5f));
tf = _e2755;
let _e2756 = (_e1241 * 5.6179776f);
let _e2758 = tf[0u];
let _e2761 = tf[1u];
param_317 = (floor(_e2752) + vec2<f32>(4f, 4f));
let _e2769 = hash21_f((&param_317));
let _e2770 = tf[1u];
let _e2771 = tf[0u];
let _e2777 = phP[3i];
param_318 = _e2777;
let _e2778 = phGround_f((&param_318));
let _e2782 = phP[i32((_e2769 * 4.9f))];
param_319 = _e2782;
let _e2783 = phGround_f((&param_319));
let _e2784 = mix(_e2778, _e2783, vec3<f32>(0.45f, 0.45f, 0.45f));
param_320 = (abs((length((abs(_e2755) - vec2<f32>(0.5f, 0.5f))) - 0.3f)) - 0.04f);
param_321 = _e2756;
let _e2788 = phOn_f((&param_320), (&param_321));
let _e2791 = length(_e2755);
param_322 = (_e2791 - 0.05f);
param_323 = _e2756;
let _e2793 = phOn_f((&param_322), (&param_323));
param_324 = ((_e2791 - 0.2f) - (0.07f * cos((4f * atan2(_e2770, (_e2771 + 0.00001f))))));
param_325 = _e2756;
let _e2801 = phOn_f((&param_324), (&param_325));
param_326 = (0.14f - _e2791);
param_327 = _e2756;
let _e2803 = phOn_f((&param_326), (&param_327));
let _e2808 = phP[1i];
let _e2809 = tf[0u];
let _e2811 = tf[1u];
param_328 = ((abs(_e2809) + abs(_e2811)) - 0.075f);
param_329 = _e2756;
let _e2815 = phOn_f((&param_328), (&param_329));
param_330 = (_e2752 * 3f);
let _e2820 = noise_f((&param_330));
param_331 = (0.03f + _e2756);
param_332 = 0.012f;
param_333 = (0.5f - max(abs(_e2758), abs(_e2761)));
let _e2825 = phUp_f((&param_331), (&param_332), (&param_333));
let _e2830 = given.uOwn[6i];
phi_6967_ = mix(_e2744, mix((mix(mix(mix(mix(mix(vec3<f32>(0.95f, 0.93f, 0.87f), vec3<f32>(0.9f, 0.88f, 0.83f), vec3(_e2769)), _e2784, vec3(_e2788)), _e2784, vec3(_e2793)), _e2784, vec3((_e2801 * _e2803))), _e2808, vec3((0.8f * _e2815))) * (0.95f + (0.08f * _e2820))), vec3<f32>(0.7f, 0.67f, 0.6f), vec3(_e2825)), vec3(clamp(_e2830, 0f, 1f)));
}
let _e2835 = phi_6967_;
param_334 = _e2835;
let _e2836 = phLin_f((&param_334));
let _e2837 = phSunC;
let _e2841 = phDim;
param_335 = _e2727;
param_336 = 26f;
let _e2849 = phIn_f((&param_335), (&param_336));
let _e2853 = phSky;
let _e2854 = y_1[1u];
let _e2855 = PHWALL;
let _e2857 = abs((_e2854 - _e2855));
let _e2865 = (_e2836 * ((((_e2837 * select(0.78f, 0.68f, _e1309)) * (0.06f + ((0.94f * (1f - max(_e2688, (_e2703 * step(0.001f, _e1320))))) * mix(1f, ((_e2712 * _e2713) * (1f - (0.8f * _e2718))), (0.75f * (1f - _e2841)))))) * (1f + ((0.4f * _e2724) * _e2849))) + (_e2853 * (1f - (0.3f * exp((_e2857 * -30f)))))));
phi_5442_ = _e1309;
if _e1309 {
let _e2868 = given.uOwn[6i];
phi_5442_ = (clamp(-(_e2868), 0f, 1f) > 0f);
}
let _e2873 = phi_5442_;
phi_6974_ = _e2865;
if _e2873 {
let _e2874 = y_1[1u];
let _e2875 = PHWALL;
let _e2876 = (_e2874 - _e2875);
let _e2877 = phEve;
let _e2880 = phDim;
let _e2882 = mix(mix(vec3<f32>(0.96f, 0.86f, 0.66f), vec3<f32>(1f, 0.66f, 0.38f), vec3(_e2877)), vec3<f32>(0.2f, 0.24f, 0.36f), vec3(_e2880));
let _e2883 = phEve;
let _e2886 = phDim;
let _e2888 = mix(mix(vec3<f32>(0.42f, 0.62f, 0.78f), vec3<f32>(0.5f, 0.45f, 0.6f), vec3(_e2883)), vec3<f32>(0.03f, 0.05f, 0.12f), vec3(_e2886));
param_337 = 0.02f;
param_338 = 0.75f;
param_339 = _e2876;
let _e2889 = phUp_f((&param_337), (&param_338), (&param_339));
let _e2893 = length((_e1169 - vec2<f32>(0.3f, 0.23f)));
param_340 = (_e2893 - 0.06f);
param_341 = (_e1241 * 3f);
let _e2897 = phOn_f((&param_340), (&param_341));
param_342 = _e2893;
param_343 = 12f;
let _e2899 = phIn_f((&param_342), (&param_343));
param_344 = _e2727;
param_345 = 12f;
let _e2903 = phIn_f((&param_344), (&param_345));
phi_6973_ = (mix(_e2882, _e2888, vec3(_e2889)) + ((_e2882 + vec3<f32>(0.1f, 0.1f, 0.1f)) * (((0.32f * _e2897) + (0.25f * _e2899)) + ((0.5f * _e2724) * _e2903))));
phi_6970_ = 0i;
loop {
let _e2909 = phi_6973_;
let _e2911 = phi_6970_;
local = _e2909;
if (_e2911 < 4i) {
let _e2913 = f32(_e2911);
let _e2914 = y_1[0u];
let _e2923 = (((_e2914 * (2.1f + (0.5f * _e2913))) + (_e2913 * 7.3f)) + ((0.004f * _e933) * (_e2913 + 1f)));
param_346 = vec2<f32>(_e2923, _e2913);
let _e2929 = noise_f((&param_346));
param_347 = vec2<f32>((_e2923 * 7f), _e2913);
let _e2935 = noise_f((&param_347));
param_348 = vec2<f32>((_e2923 * 30f), (_e2913 + 3f));
let _e2941 = noise_f((&param_348));
param_349 = 0.35f;
param_350 = 0.8f;
param_351 = _e2941;
let _e2942 = phUp_f((&param_349), (&param_350), (&param_351));
let _e2944 = ((((0.33f - (0.085f * _e2913)) + ((0.14f - (0.02f * _e2913)) * (_e2929 - 0.3f))) + (0.012f * _e2935)) + (0.012f * _e2942));
let _e2950 = phP[_e2911];
param_352 = mix(vec3<f32>(0.42f, 0.52f, 0.4f), _e2950, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e2952 = phGround_f((&param_352));
let _e2960 = phDim;
param_353 = (_e2876 - _e2944);
param_354 = (_e1241 * 1.5f);
let _e2971 = phOn_f((&param_353), (&param_354));
local_4 = mix(_e2909, (((mix(mix(_e2888, _e2882, vec3((0.5f - (0.1f * _e2913)))), _e2952, vec3((0.22f + (0.2f * _e2913)))) * (1f - (0.05f * _e2913))) * mix(1f, 0.4f, _e2960)) * (0.9f + (0.15f * clamp(((_e2944 - _e2876) * 5f), 0f, 1f)))), vec3(_e2971));
continue;
} else {
break;
}
continuing {
let _e3377 = local_4;
phi_6973_ = _e3377;
phi_6970_ = (_e2911 + 1i);
}
}
let _e2976 = local;
param_355 = _e2976;
let _e2977 = phLin_f((&param_355));
let _e2981 = given.uOwn[6i];
phi_6974_ = mix(_e2865, (_e2977 * 1.1f), vec3(clamp(-(_e2981), 0f, 1f)));
}
let _e2987 = phi_6974_;
let _e2990 = given.uOwn[7i];
let _e2992 = clamp(-(_e2990), 0f, 1f);
phi_6987_ = _e2987;
if (_e2992 > 0f) {
param_356 = length(((_e1169 - vec2<f32>(0.1f, 0.12f)) * vec2<f32>(0.75f, 1f)));
param_357 = 1.7f;
let _e2997 = phIn_f((&param_356), (&param_357));
param_358 = vec3<f32>(0.98f, 0.86f, 0.62f);
let _e2998 = phGround_f((&param_358));
param_359 = _e2998;
let _e2999 = phLin_f((&param_359));
param_360 = (_e1169 * vec2<f32>(160f, 9f));
let _e3003 = noise_f((&param_360));
let _e3013 = y_1[0u];
param_361 = ((abs((fract(((_e3013 * 1.6129032f) + 0.15f)) - 0.5f)) * 0.62f) - 0.006f);
param_362 = 0.004f;
let _e3021 = phOn_f((&param_361), (&param_362));
let _e3024 = y_1[1u];
param_363 = (abs((_e3024 - 0.13f)) - 0.004f);
param_364 = 0.004f;
let _e3028 = phOn_f((&param_363), (&param_364));
let _e3031 = ((((_e2999 * (0.28f + _e2997)) * ((0.92f + (_e3003 * 0.060000002f)) + (0.1f * _e1859))) * (0.8f + (0.35f * _e954))) * ((1f - (0.35f * _e3021)) - (0.3f * _e3028)));
if _e1309 {
param_365 = length((_e1169 - vec2<f32>(0.05f, -0.06f)));
param_366 = 12f;
let _e3035 = phIn_f((&param_365), (&param_366));
phi_6982_ = (_e3031 + vec3(((0.5f * _e1603) * _e3035)));
} else {
phi_6982_ = ((_e2987 * 0.16f) + (_e3031 * 0.05f));
}
let _e3043 = phi_6982_;
phi_6987_ = mix(_e2987, _e3043, vec3(_e2992));
}
let _e3047 = phi_6987_;
let _e3049 = id[0u];
param_367 = (0.7f - (1.4f * (_e3049 - (floor((_e3049 / 2f)) * 2f))));
let _e3056 = rot_f((&param_367));
let _e3062 = uv_1[0u];
let _e3064 = given.uLoop;
param_368 = (fract(((_e3062 - _e3064) + 0.5f)) - 0.5f);
param_369 = 196f;
let _e3069 = phIn_f((&param_368), (&param_369));
let _e3073 = m[3u];
param_370 = vec3<f32>(0.3f, 0.46f, 0.43f);
let _e3080 = phGround_f((&param_370));
let _e3081 = phWood;
let _e3085 = phT[1i];
let _e3086 = m;
let _e3088 = m[3u];
let _e3095 = uv_1[1u];
let _e3097 = uv_1[1u];
param_371 = (((length(((_e3056 * (((_e1943 - _e1944) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.038636364f, 0.04f))) * vec2<f32>(1f, 2.1f))) - 0.006f) - (0.01f * clamp((_e3073 * 1.4f), 0f, 1f))) - (0.002f * _e3069));
param_372 = (_e1241 * 1.5f);
let _e3101 = phOn_f((&param_371), (&param_372));
param_373 = mix(mix(_e3080, _e3081, vec3((_e1868 * 0.8f))), mix(_e3085, _e3086.xyz, vec3((0.6f * clamp((_e3088 * 2f), 0f, 1f)))), vec3((((step(0f, _e3095) * step(_e3097, 1f)) * _e3101) * 0.9f)));
let _e3106 = phLin_f((&param_373));
let _e3107 = phSunC;
let _e3113 = phSky;
let _e3117 = PHFRONT;
param_374 = (_e3117 - 0.1f);
param_375 = -0.6f;
let _e3119 = y_1[1u];
param_376 = _e3119;
let _e3120 = phUp_f((&param_374), (&param_375), (&param_376));
let _e3127 = y_1[1u];
let _e3128 = PHFRONT;
param_377 = (_e3127 - _e3128);
param_378 = _e1241;
let _e3130 = phOn_f((&param_377), (&param_378));
let _e3134 = y_1[1u];
let _e3135 = PHFRONT;
param_379 = (2.5f * _e1241);
param_380 = 0f;
param_381 = abs((_e3134 - _e3135));
let _e3138 = phUp_f((&param_379), (&param_380), (&param_381));
phL = vec4<f32>(0f, 0f, 0f, 0f);
phDark = 1f;
param_382 = _e1169;
param_383 = _e1148;
let _e3142 = phBow_f((&param_382), (&param_383));
bow = _e3142;
let _e3144 = ((_e1169 - vec2<f32>(-0.28f, -0.3125f)) * vec2<f32>(2f, 2f));
cell = _e3144;
phB = ((_e1241 + 0.002f) * 3.846154f);
param_384 = ((_e1169 - _e1182) * vec2<f32>(3.846154f, 3.846154f));
param_385 = _e1177;
let _e3149 = phN2_;
param_386 = _e3149;
let _e3150 = phRow_f((&param_384), (&param_385), (&param_386));
param_387 = _e3150;
let _e3152 = phP[0i];
param_388 = _e3152;
phSlats_f((&param_387), (&param_388));
phB = (_e1241 * 2.2f);
let _e3155 = bow[2u];
param_389 = _e3155;
let _e3156 = phRed;
param_390 = _e3156;
param_391 = 0.85f;
phLay_f((&param_389), (&param_390), (&param_391));
param_392 = vec3<f32>(_e3142.x, _e3142.y, 1f);
let _e3162 = phP[3i];
param_393 = _e3162;
phSlats_f((&param_392), (&param_393));
param_394 = _e3144;
param_395 = _e1173;
let _e3163 = phN1_;
param_396 = _e3163;
let _e3164 = phRow_f((&param_394), (&param_395), (&param_396));
let _e3166 = cell[0u];
let _e3167 = f1_[0u];
let _e3169 = phN1_;
let _e3172 = floor(((_e3166 / _e3167) + (0.5f * _e3169)));
param_397 = _e3164;
let _e3180 = phP[i32(abs((_e3172 - (floor((_e3172 / 2f)) * 2f))))];
param_398 = _e3180;
phSlats_f((&param_397), (&param_398));
let _e3181 = phL;
let _e3184 = phL[3u];
let _e3188 = phWood;
param_399 = mix((_e3181.xyz / vec3(max(_e3184, 0.001f))), _e3188, vec3(_e1868));
param_400 = vec3<f32>(0f, 0.1f, 0.995f);
let _e3191 = phDark;
param_401 = _e3191;
let _e3192 = phDark;
param_402 = _e3192;
let _e3193 = phLit_f((&param_399), (&param_400), (&param_401), (&param_402));
let _e3197 = phL[3u];
let _e3200 = y_1[0u];
let _e3202 = ((_e3200 + 0.9f) * 38.461536f);
let _e3203 = floor(_e3202);
param_403 = (_e3203 + 3f);
let _e3205 = hash11_f((&param_403));
let _e3207 = given.uTexture;
let _e3210 = given.uKeys;
let _e3214 = given.uMic;
let _e3224 = (1f - _e1602);
let _e3234 = y_1[1u];
param_404 = mix(vec3<f32>(0.9f, 0.66f, 0.28f), vec3<f32>(0.72f, 0.42f, 0.2f), vec3(_e3205));
let _e3245 = phLin_f((&param_404));
let _e3246 = phSunC;
let _e3248 = phSky;
param_405 = (length((vec2<f32>(((((_e3202 - _e3203) - 0.5f) * 0.026f) - (0.008f * (_e3205 - 0.5f))), (((_e3234 + 0.3245f) + (0.02f * fract((_e3205 * 17f)))) - (((((0.06f * _e3207) + (0.1f * _e3210)) + (0.1f * _e3214)) * abs(sin(((_e933 * 1.6f) + (_e3205 * 20f))))) + (((0.25f * _e1602) * _e3224) * _e3205)))) * vec2<f32>(0.7f, 1f))) - 0.005f);
param_406 = _e1241;
let _e3254 = phOn_f((&param_405), (&param_406));
let _e3260 = length((_e1169 - vec2<f32>(0.05f, -0.06f)));
param_407 = _e1918;
let _e3264 = phLin_f((&param_407));
param_408 = _e3260;
param_409 = 80f;
let _e3266 = phIn_f((&param_408), (&param_409));
param_410 = ((_e3260 - 0.05f) - (0.2f * _e3224));
param_411 = 900f;
let _e3268 = phIn_f((&param_410), (&param_411));
param_412 = length((_e1169 - vec2<f32>(-0.3f, 0.05f)));
param_413 = 2.4f;
let _e3275 = phIn_f((&param_412), (&param_413));
let _e3277 = phDim;
let _e3279 = ((vec3<f32>(1f, 1f, 1f) + ((_e3264 * _e1603) * ((2f * _e3266) + (1.2f * _e3268)))) * mix(1f, (1.25f * _e3275), _e3277));
if _e1613 {
let _e3281 = phDim;
phi_6990_ = vec3((1f - (0.65f * _e3281)));
} else {
phi_6990_ = _e3279;
}
let _e3286 = phi_6990_;
phi_7089_ = (mix(mix((mix(_e3047, (((_e3106 * (((_e3107 * 0.5f) * (1f + ((0.6f * _e3069) * _e954))) + (_e3113 * 0.8f))) * (1f - (0.35f * _e3120))) * (1f - (0.85f * _e2992))), vec3(_e3130)) * (1f + (0.5f * _e3138))), (_e3193 * (1f - (0.93f * _e2992))), vec3(_e3197)), (_e3245 * ((_e3246 * 0.9f) + _e3248)), vec3((_e3254 * step(0.4f, _e3205)))) * _e3279);
phi_7081_ = (_e1926 * _e3286);
}
let _e3289 = phi_7089_;
let _e3291 = phi_7081_;
let _e3294 = given.uOwn[7i];
let _e3302 = max(mix(_e3289, (_e3291 * (1f - (0.93f * clamp(-(_e3294), 0f, 1f)))), vec3(_e1600)), vec3<f32>(0f, 0f, 0f));
return sqrt((_e3302 / (vec3<f32>(1f, 1f, 1f) + (_e3302 * 0.16f))));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_414: f32;
var phi_7091_: f32;
let _e573 = given.uStand[0u];
param_414 = _e573;
let _e574 = rot_f((&param_414));
let _e575 = (*p_5);
(*p_5) = (_e574 * _e575);
let _e579 = given.uBend[0u];
if (_e579 > 1.5f) {
let _e581 = (6.2831855f / _e579);
let _e582 = (*p_5);
let _e583 = length(_e582);
if (_e583 > 0.00001f) {
let _e586 = (*p_5)[1u];
let _e588 = (*p_5)[0u];
phi_7091_ = atan2(_e586, _e588);
} else {
phi_7091_ = 0f;
}
let _e591 = phi_7091_;
let _e598 = abs(((_e591 - (floor((_e591 / _e581)) * _e581)) - (3.1415927f / _e579)));
(*p_5) = (vec2<f32>(cos(_e598), sin(_e598)) * _e583);
}
let _e605 = given.uBend[1u];
let _e607 = (*p_5);
let _e608 = (*p_5);
let _e613 = (*p_5);
(*p_5) = (_e613 * max(0.2f, (1f + ((0.55f * _e605) * dot(_e607, _e608)))));
let _e617 = given.uBend[2u];
let _e620 = (*p_5)[1u];
let _e623 = given.uTime;
let _e627 = (*p_5)[1u];
let _e635 = (*p_5)[0u];
let _e640 = (*p_5)[0u];
let _e649 = (*p_5);
(*p_5) = (_e649 + (vec2<f32>((sin(((_e620 * 9f) + (_e623 * 0.53f))) + (0.6f * sin(((_e627 * 21f) - (_e623 * 0.71f))))), (sin(((_e635 * 8f) - (_e623 * 0.47f))) + (0.6f * sin(((_e640 * 19f) + (_e623 * 0.67f)))))) * (0.02f * _e617)));
let _e651 = (*p_5);
let _e654 = given.uStand[3u];
let _e658 = given.uStand;
return ((_e651 / vec2(_e654)) + _e658.yz);
}
fn main_1() {
var param_415: vec2<f32>;
var param_416: vec2<f32>;
var param_417: vec3<f32>;
var param_418: vec2<f32>;
var param_419: vec3<f32>;
var param_420: f32;
var param_421: vec3<f32>;
var param_422: vec2<f32>;
var phi_6759_: vec2<f32>;
var phi_6760_: vec3<f32>;
let _e579 = given.uOwn[7i];
let _e584 = given.uOwn[2i];
let _e590 = given.uOwn[4i];
phFull = (0.5f + (0.48f * clamp((9f * ((clamp(-(_e579), 0f, 1f) + clamp(-(_e584), 0f, 1f)) + abs(_e590))), 0f, 1f)));
phOver = 0f;
PHWALL = -0.235f;
PHFRONT = -0.36f;
let _e598 = gl_FragCoord_1[0u];
let _e601 = given.uRes[1u];
let _e603 = gl_FragCoord_1[1u];
let _e605 = gl_FragCoord_1;
let _e610 = vec4<f32>(_e598, (_e601 - _e603), _e605.z, _e605.w).xy;
let _e612 = given.uRes;
let _e616 = ((_e610 - (_e612 * 0.5f)) / vec2(_e601));
let _e618 = given.uSize;
let _e621 = (_e616 / vec2((0.5f + _e618)));
let _e623 = given.uWorld;
let _e624 = (_e623 > 0.5f);
phi_6759_ = _e621;
if _e624 {
param_415 = _e621;
let _e625 = worldStand_f((&param_415));
phi_6759_ = _e625;
}
let _e627 = phi_6759_;
param_416 = _e627;
let _e628 = render_f((&param_416));
let _e629 = max(_e628, vec3<f32>(0f, 0f, 0f));
phi_6760_ = _e629;
if _e624 {
param_417 = _e629;
param_418 = _e616;
let _e630 = worldColour_f((&param_417), (&param_418));
phi_6760_ = _e630;
}
let _e632 = phi_6760_;
param_419 = _e632;
let _e634 = given.uHue;
param_420 = _e634;
let _e635 = hueShift_f((&param_419), (&param_420));
param_421 = _e635;
let _e636 = grade_f((&param_421));
let _e638 = given.uTime;
param_422 = (_e610 + vec2((fract(_e638) * 91.7f)));
let _e643 = hash21_f((&param_422));
let _e648 = clamp((_e636 + vec3(((_e643 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e648.x, _e648.y, _e648.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
