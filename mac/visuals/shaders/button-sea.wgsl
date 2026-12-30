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
var<private> buSpin: f32;
var<private> buQ: vec2<f32>;
var<private> buHs: vec4<f32>;
var<private> buPx: f32;
var<private> buT: vec2<f32>;
var<private> buMoon: f32;
var<private> buAlb: vec3<f32>;
var<private> buTint: vec3<f32>;
var<private> buL: vec3<f32>;
var<private> buKey: vec3<f32>;
var<private> buSky: vec3<f32>;
var<private> buGain: f32;
var<private> buSewn: f32;
var<private> buAll: f32;
var<private> buTop: f32;
var<private> buNear: f32;
var<private> buB: vec2<f32>;
var<private> buCf: f32;
var<private> buShd: f32;
var<private> buA: f32;
var<private> buH: f32;
var<private> buLn: f32;
var<private> buZb: f32;
var<private> buAdd: vec3<f32>;
var<private> buWide: f32;
var<private> buSz: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e504 = (*p);
(*p) = fract((_e504 * vec2<f32>(105.354f, 406.228f)));
let _e507 = (*p);
let _e508 = (*p);
let _e511 = (*p);
(*p) = (_e511 + vec2(dot(_e507, (_e508 + vec2<f32>(47.04f, 47.04f)))));
let _e515 = (*p)[0u];
let _e517 = (*p)[1u];
return fract((_e515 * _e517));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e504 = (*c);
let _e512 = (*c)[2u];
let _e516 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e504.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e516)) * _e512);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e506 = (*c_1);
let _e511 = (*c_1);
let _e517 = (*c_1)[2u];
let _e519 = (*c_1)[1u];
let _e522 = mix(vec4<f32>(_e506.z, _e506.y, -1f, 0.6666667f), vec4<f32>(_e511.y, _e511.z, 0f, -0.33333334f), vec4(step(_e517, _e519)));
q = _e522;
let _e525 = (*c_1)[0u];
let _e530 = (*c_1)[0u];
let _e535 = q[0u];
let _e536 = (*c_1)[0u];
r = mix(vec4<f32>(_e522.x, _e522.y, _e522.w, _e525), vec4<f32>(_e530, _e522.y, _e522.z, _e522.x), vec4(step(_e535, _e536)));
let _e541 = r[0u];
let _e543 = r[3u];
let _e545 = r[1u];
let _e547 = (_e541 - min(_e543, _e545));
let _e549 = r[2u];
let _e550 = r[3u];
let _e551 = r[1u];
let _e558 = r[0u];
let _e561 = r[0u];
return vec3<f32>(abs((_e549 + ((_e550 - _e551) / ((6f * _e547) + 0.000001f)))), (_e547 / (_e558 + 0.000001f)), _e561);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5864_: bool;
let _e508 = given.uCalm;
let _e509 = (_e508 <= 0f);
phi_5864_ = _e509;
if _e509 {
let _e511 = given.uPull;
phi_5864_ = (_e511 <= 0f);
}
let _e514 = phi_5864_;
if _e514 {
let _e515 = (*c_2);
return _e515;
}
let _e516 = (*c_2);
param = _e516;
let _e517 = gradeToHsv_f((&param));
h = _e517;
let _e519 = given.uArcMid;
let _e521 = given.uArcWide;
let _e523 = h[0u];
let _e531 = h[1u];
let _e534 = h[2u];
param_1 = vec3<f32>(fract((_e519 + (_e521 * sin((6.2831855f * (_e523 - 0.32f)))))), (_e531 * 0.9f), _e534);
let _e536 = gradeToRgb_f((&param_1));
let _e537 = (*c_2);
let _e539 = given.uPull;
(*c_2) = mix(_e537, _e536, vec3(_e539));
let _e542 = (*c_2);
let _e544 = (*c_2);
(*c_2) = mix(_e544, vec3(dot(_e542, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e508));
let _e548 = min(_e508, 0.5f);
let _e549 = (*c_2);
return ((_e549 * (1f - (0.2f * _e548))) + vec3((0.024f * _e548)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e505 = (*turn);
let _e506 = (_e505 * 6.2831855f);
let _e507 = cos(_e506);
let _e508 = (*c_3);
let _e510 = (*c_3);
let _e515 = (*c_3);
return (((_e508 * _e507) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e510) * sin(_e506))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e515)) * (1f - _e507)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e504 = (*c_4);
return dot(_e504, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6273_: f32;
var phi_6274_: vec3<f32>;
var phi_6275_: f32;
let _e508 = (*c_5);
let _e512 = given.uTouch[0u];
(*c_5) = (min(_e508, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e512)));
let _e516 = (*c_5);
let _e519 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e516, vec3((1f + (select(1.1f, 0.7f, (_e519 < 0f)) * _e519)))), vec3<f32>(0f, 0f, 0f));
let _e527 = (*c_5);
param_2 = _e527;
let _e528 = worldLight_f((&param_2));
let _e531 = given.uTouch[3u];
phi_6273_ = _e528;
if (_e531 > 0f) {
let _e533 = (*c_5);
(*c_5) = max((_e533 + vec3((_e531 * (1f - (2f * min(_e528, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e541 = (*c_5);
param_3 = _e541;
let _e542 = worldLight_f((&param_3));
phi_6273_ = _e542;
}
let _e544 = phi_6273_;
let _e546 = given.uToned;
if (_e546 > 0f) {
let _e548 = clamp(_e544, 0f, 1f);
if (_e548 < 0.5f) {
let _e552 = given.uTones[0i];
let _e555 = given.uTones[1i];
phi_6274_ = mix(_e552, _e555, vec3(smoothstep(0f, 0.5f, _e548)));
} else {
let _e561 = given.uTones[1i];
let _e564 = given.uTones[2i];
phi_6274_ = mix(_e561, _e564, vec3(smoothstep(0.5f, 1f, _e548)));
}
let _e569 = phi_6274_;
let _e570 = (*c_5);
(*c_5) = mix(_e570, _e569, vec3(_e546));
}
let _e573 = (*c_5);
param_4 = _e573;
let _e574 = worldLight_f((&param_4));
let _e576 = (*c_5);
let _e579 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e574), _e576, vec3((1f + (select(1.2f, 1f, (_e579 < 0f)) * _e579)))), vec3<f32>(0f, 0f, 0f));
let _e589 = given.uMist[3u];
if (_e589 > 0f) {
let _e592 = (*p_1)[1u];
let _e594 = clamp((0.5f + _e592), 0f, 1f);
let _e596 = given.uMistFrom;
if (_e596 < 0f) {
phi_6275_ = mix(1f, (1f - _e594), -(_e596));
} else {
phi_6275_ = mix(1f, _e594, _e596);
}
let _e603 = phi_6275_;
let _e604 = (*c_5);
let _e606 = given.uMist;
(*c_5) = mix(_e604, _e606.xyz, vec3(clamp((_e589 * mix(1f, (1.4f * _e603), abs(_e596))), 0f, 1f)));
}
let _e615 = (*c_5);
let _e617 = given.uEdge;
let _e618 = (*p_1);
return (_e615 * (1f - (_e617 * smoothstep(0.3f, 1.05f, length((_e618 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e504 = (*light);
(*light) = max(_e504, vec3<f32>(0f, 0f, 0f));
let _e506 = (*light);
let _e507 = (*light);
let _e511 = (*light);
(*light) = ((_e506 * (vec3<f32>(1f, 1f, 1f) + (_e507 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e511));
let _e514 = (*light);
return pow(_e514, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn buS3_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e506 = (*x);
let _e507 = (*a);
let _e509 = (*b);
let _e510 = (*a);
(*x) = clamp(((_e506 - _e507) / (_e509 - _e510)), 0f, 1f);
let _e514 = (*x);
let _e515 = (*x);
let _e517 = (*x);
return ((_e514 * _e515) * (3f - (2f * _e517)));
}
fn buIn_f(d: ptr<function, f32>, a_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e508 = (*a_1);
let _e510 = (*a_1);
param_5 = _e510;
param_6 = -(_e508);
let _e511 = (*d);
param_7 = _e511;
let _e512 = buS3_f((&param_5), (&param_6), (&param_7));
return _e512;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e504 = (*k);
(*k) = clamp(_e504, 0f, 4f);
let _e506 = (*k);
let _e508 = i32(floor(_e506));
let _e511 = given.uKind[_e508];
let _e516 = given.uKind[min((_e508 + 1i), 4i)];
let _e517 = (*k);
return mix(_e511, _e516, vec3(fract(_e517)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e509 = (*p_2);
let _e510 = floor(_e509);
let _e511 = (*p_2);
let _e512 = fract(_e511);
f = ((_e512 * _e512) * (vec2<f32>(3f, 3f) - (_e512 * 2f)));
param_8 = _e510;
let _e517 = hash21_f((&param_8));
param_9 = (_e510 + vec2<f32>(1f, 0f));
let _e519 = hash21_f((&param_9));
let _e521 = f[0u];
param_10 = (_e510 + vec2<f32>(0f, 1f));
let _e524 = hash21_f((&param_10));
param_11 = (_e510 + vec2<f32>(1f, 1f));
let _e526 = hash21_f((&param_11));
let _e527 = f[0u];
let _e530 = f[1u];
return mix(mix(_e517, _e519, _e521), mix(_e524, _e526, _e527), _e530);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e504 = (*a_2);
let _e505 = cos(_e504);
let _e506 = (*a_2);
let _e507 = sin(_e506);
return mat2x2<f32>(vec2<f32>(_e505, -(_e507)), vec2<f32>(_e507, _e505));
}
fn buLen_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_12: f32;
var param_13: f32;
var phi_6037_: f32;
var phi_6038_: f32;
let _e506 = (*q_1);
let _e507 = length(_e506);
let _e510 = given.uOwn[6i];
phi_6037_ = _e507;
if ((_e510 < 0f) && (_e507 > 0.0001f)) {
let _e514 = buSpin;
param_12 = _e514;
let _e515 = rot_f((&param_12));
let _e516 = (*q_1);
(*q_1) = (_e515 * _e516);
let _e520 = (*q_1)[1u];
let _e522 = (*q_1)[0u];
phi_6037_ = (_e507 * (1f - (((_e510 * 0.8f) * (1f - sqrt((abs(cos((2.5f * atan2(_e520, _e522)))) + 0.02f)))) * clamp(((_e507 * 2f) - 0.6f), 0f, 1f))));
}
let _e538 = phi_6037_;
phi_6038_ = _e538;
if (_e510 > 0f) {
let _e540 = buSpin;
param_13 = _e540;
let _e541 = rot_f((&param_13));
let _e542 = (*q_1);
(*q_1) = (_e541 * _e542);
let _e544 = (*q_1);
let _e545 = (*q_1);
(*q_1) = (_e545 * _e544);
let _e547 = (*q_1);
let _e548 = (*q_1);
(*q_1) = (_e548 * _e547);
let _e550 = (*q_1);
let _e551 = (*q_1);
phi_6038_ = mix(_e538, (sqrt(sqrt(sqrt((dot(_e550, _e551) + 0.000000000001f)))) * 1.16f), (_e510 * clamp(((_e538 * 2f) - 0.3f), 0f, 1f)));
}
let _e564 = phi_6038_;
return _e564;
}
fn buFace_f() -> vec3<f32> {
var h_1: vec4<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var g: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var kc: vec3<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var a_3: vec2<f32>;
var param_34: f32;
var b_1: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var phi_6040_: f32;
var phi_6039_: f32;
var phi_6078_: f32;
var phi_6070_: f32;
var phi_6052_: f32;
var phi_6044_: f32;
var phi_6077_: f32;
var phi_6069_: f32;
var phi_6051_: f32;
var phi_6047_: vec3<f32>;
var phi_6043_: f32;
var phi_6076_: f32;
var phi_6068_: f32;
var phi_6050_: f32;
var phi_6046_: vec3<f32>;
var phi_6042_: f32;
var phi_6075_: f32;
var phi_6067_: f32;
var phi_6049_: f32;
var phi_6045_: vec3<f32>;
var phi_6041_: f32;
var phi_6054_: vec3<f32>;
var phi_6053_: vec3<f32>;
var phi_6055_: f32;
var phi_6084_: vec3<f32>;
var phi_6094_: f32;
let _e538 = buQ;
let _e539 = buHs;
h_1 = _e539;
let _e541 = h_1[2u];
buSpin = (_e541 * 6.28f);
let _e543 = length(_e538);
let _e545 = h_1[0u];
let _e546 = buPx;
param_14 = 0.35f;
param_15 = 0.08f;
param_16 = _e546;
let _e547 = buS3_f((&param_14), (&param_15), (&param_16));
let _e551 = h_1[2u];
param_17 = (_e551 * 6.28f);
let _e553 = rot_f((&param_17));
let _e554 = (_e553 * _e538);
g = _e554;
let _e556 = h_1[1u];
let _e557 = (0.2f * _e556);
let _e558 = (0.66f + _e557);
param_18 = 0.8f;
param_19 = 1f;
param_20 = _e543;
let _e559 = buS3_f((&param_18), (&param_19), (&param_20));
let _e562 = given.uOwn[6i];
phi_6040_ = _e543;
phi_6039_ = _e559;
if (_e562 != 0f) {
param_21 = _e538;
let _e564 = buLen_f((&param_21));
param_22 = 0.8f;
param_23 = 1f;
param_24 = _e564;
let _e565 = buS3_f((&param_22), (&param_23), (&param_24));
phi_6040_ = _e564;
phi_6039_ = _e565;
}
let _e567 = phi_6040_;
let _e569 = phi_6039_;
param_25 = (_e557 + 0.52000004f);
param_26 = _e558;
param_27 = _e567;
let _e572 = buS3_f((&param_25), (&param_26), (&param_27));
param_28 = (_e557 + 0.8f);
param_29 = _e558;
param_30 = _e567;
let _e575 = buS3_f((&param_28), (&param_29), (&param_30));
let _e577 = ((1.1f * _e569) - ((0.75f * _e572) * _e575));
param_31 = ((_e554 * vec2<f32>(1.6f, 7f)) + (_e539.xy * 60f));
let _e582 = noise_f((&param_31));
let _e583 = mix(0.5f, _e582, _e547);
let _e585 = given.uHits;
let _e588 = given.uKind[4i];
kc = _e588;
let _e590 = given.uVar;
let _e595 = (_e545 < 0.32f);
let _e598 = ((_e545 > 0.66f) && (_e545 < 0.9f));
if _e595 {
let _e600 = given.uPad;
let _e603 = given.uKind[1i];
kc = _e603;
phi_6075_ = 0.9f;
phi_6067_ = 46f;
phi_6049_ = _e600;
phi_6045_ = vec3<f32>(0.6f, 0.64f, 0.62f);
phi_6041_ = _e577;
} else {
if (_e545 < 0.52f) {
let _e606 = given.uDrone;
let _e609 = given.uKind[0i];
kc = _e609;
phi_6076_ = 0.6f;
phi_6068_ = 30f;
phi_6050_ = _e606;
phi_6046_ = mix(vec3<f32>(0.07f, 0.03f, 0.014f), vec3<f32>(0.42f, 0.2f, 0.075f), vec3(((_e583 * _e583) * 1.3f)));
phi_6042_ = _e577;
} else {
if (_e545 < 0.66f) {
let _e616 = given.uTexture;
let _e619 = given.uKind[2i];
kc = _e619;
phi_6077_ = 0.22f;
phi_6069_ = 14f;
phi_6051_ = _e616;
phi_6047_ = (vec3<f32>(0.68f, 0.58f, 0.42f) * (0.72f + (0.4f * _e583)));
phi_6043_ = _e577;
} else {
phi_6078_ = 0.6f;
phi_6070_ = 30f;
phi_6052_ = _e585;
phi_6044_ = _e577;
if _e598 {
let _e624 = given.uPhrase;
let _e627 = given.uKind[3i];
kc = _e627;
phi_6078_ = 1.5f;
phi_6070_ = 90f;
phi_6052_ = _e624;
phi_6044_ = (((0.75f * _e567) * _e567) + (0.5f * _e569));
}
let _e633 = phi_6078_;
let _e635 = phi_6070_;
let _e637 = phi_6052_;
let _e639 = phi_6044_;
phi_6077_ = _e633;
phi_6069_ = _e635;
phi_6051_ = _e637;
phi_6047_ = mix(vec3<f32>(0.05f, 0.09f, 0.34f), vec3<f32>(0.42f, 0.06f, 0.045f), vec3(max(_e590, (0.45f * _e585))));
phi_6043_ = _e639;
}
let _e641 = phi_6077_;
let _e643 = phi_6069_;
let _e645 = phi_6051_;
let _e647 = phi_6047_;
let _e649 = phi_6043_;
phi_6076_ = _e641;
phi_6068_ = _e643;
phi_6050_ = _e645;
phi_6046_ = _e647;
phi_6042_ = _e649;
}
let _e651 = phi_6076_;
let _e653 = phi_6068_;
let _e655 = phi_6050_;
let _e657 = phi_6046_;
let _e659 = phi_6042_;
phi_6075_ = _e651;
phi_6067_ = _e653;
phi_6049_ = _e655;
phi_6045_ = _e657;
phi_6041_ = _e659;
}
let _e661 = phi_6075_;
let _e663 = phi_6067_;
let _e665 = phi_6049_;
let _e667 = phi_6045_;
let _e669 = phi_6041_;
let _e671 = kc[0u];
let _e673 = kc[1u];
let _e676 = kc[2u];
let _e679 = kc;
kc = (_e679 / vec3(max(max(_e671, _e673), max(_e676, 0.05f))));
let _e682 = buT;
let _e684 = (_e682 + ((_e538 / vec2(max(_e543, 0.001f))) * _e669));
let _e688 = normalize(vec3<f32>(_e684.x, _e684.y, 1f));
if _e595 {
let _e694 = g[1u];
let _e698 = h_1[3u];
let _e700 = buMoon;
param_32 = ((_e554 * 2.2f) + vec2<f32>(3f, 3f));
let _e704 = noise_f((&param_32));
let _e717 = kc;
phi_6053_ = ((mix(_e667, (vec3<f32>(0.46f, 0.46f, 0.46f) + (cos(((vec3(((((dot(_e688.xy, vec2<f32>(1.1f, 1.5f)) + (0.7f * _e583)) + (0.45f * _e694)) + _e698) + ((_e700 * 1.3f) * _e704))) + vec3<f32>(0f, 0.22f, 0.5f)) * 6.2831855f)) * 0.36f)), vec3<f32>(0.34f, 0.34f, 0.34f)) * (0.86f + (0.24f * _e583))) * mix(vec3<f32>(1f, 1f, 1f), _e717, vec3((0.2f + (0.35f * _e665)))));
} else {
if _e598 {
let _e723 = kc;
phi_6054_ = mix(vec3<f32>(0.03f, 0.17f, 0.26f), ((_e723 * _e723) * vec3<f32>(0.3f, 0.34f, 0.42f)), vec3((0.4f + (0.3f * _e665))));
} else {
let _e730 = kc;
phi_6054_ = mix(_e667, ((_e667 * _e730) * 1.5f), vec3((0.15f + (0.5f * _e665))));
}
let _e738 = phi_6054_;
phi_6053_ = _e738;
}
let _e740 = phi_6053_;
let _e746 = given.uOwn[1i];
let _e752 = h_1[1u];
let _e754 = h_1[2u];
param_33 = floor((fract(((_e752 * 7.3f) + _e754)) * 5f));
let _e759 = kindColour_f((&param_33));
let _e767 = buMoon;
let _e772 = buTint;
let _e773 = (mix(mix(_e740, (vec3<f32>(0.74f, 0.71f, 0.65f) * (0.75f + (0.3f * _e583))), vec3((0.85f * max(-(_e746), 0f)))), (((_e759 * _e759) * 0.6f) * (0.8f + (0.4f * _e583))), vec3(((0.8f * max(_e746, 0f)) * (1f - _e767)))) * _e772);
buAlb = _e773;
let _e775 = h_1[3u];
param_34 = (_e775 * 6.28f);
let _e777 = rot_f((&param_34));
let _e778 = (_e777 * _e538);
a_3 = _e778;
let _e779 = abs(_e778);
b_1 = _e779;
let _e780 = h_1[2u];
let _e781 = (_e780 > 0.55f);
if _e781 {
let _e783 = b_1[0u];
let _e786 = a_3[1u];
phi_6055_ = (length(vec2<f32>((_e783 - 0.2f), _e786)) - 0.1f);
} else {
phi_6055_ = (length((_e779 - vec2<f32>(0.16f, 0.16f))) - 0.085f);
}
let _e794 = phi_6055_;
let _e795 = buL;
let _e797 = buKey;
let _e802 = buSky;
param_35 = (0.07f + _e546);
param_36 = 0f;
param_37 = _e794;
let _e807 = buS3_f((&param_35), (&param_36), (&param_37));
phi_6084_ = ((_e773 * ((_e797 * (0.25f + (0.75f * max(dot(_e688, _e795), -0.33f)))) + _e802)) * (1f - ((0.3f * _e547) * _e807)));
if _e598 {
let _e811 = buL;
let _e818 = clamp((0.5f - (0.62f * dot(_e538, normalize((_e811.xy + vec2<f32>(0.001f, 0.001f)))))), 0f, 1f);
let _e819 = buKey;
let _e827 = buSky;
phi_6084_ = (_e773 * ((_e819 * (0.5f + ((((2.6f * _e818) * _e818) * _e818) * (1f - _e569)))) + _e827));
}
let _e831 = phi_6084_;
let _e832 = buKey;
let _e833 = buL;
let _e839 = given.uTone;
let _e847 = given.uEnergy;
let _e854 = buGain;
let _e858 = buSky;
param_38 = _e794;
param_39 = _e546;
let _e861 = buIn_f((&param_38), (&param_39));
let _e865 = buSewn;
if _e781 {
let _e868 = b_1[1u];
param_40 = (_e868 - 0.065f);
param_41 = _e546;
let _e870 = buIn_f((&param_40), (&param_41));
let _e872 = b_1[0u];
phi_6094_ = (_e870 * step(_e872, 0.2f));
} else {
let _e876 = b_1[0u];
let _e878 = b_1[1u];
param_42 = ((abs((_e876 - _e878)) * 0.8f) - 0.075f);
param_43 = _e546;
let _e883 = buIn_f((&param_42), (&param_43));
phi_6094_ = (_e883 * step(_e567, 0.25f));
}
let _e887 = phi_6094_;
let _e889 = kc;
let _e892 = a_3[0u];
let _e894 = a_3[1u];
let _e901 = buKey;
let _e903 = buSky;
return mix(mix(((_e831 + (((_e832 * pow(clamp(dot(_e688, normalize((_e833 + vec3<f32>(0f, 0f, 1f)))), 0f, 1f), (_e663 * (0.6f + (0.8f * _e839))))) * _e661) * (0.45f + ((0.7f + (0.5f * _e847)) * _e665)))) * (_e854 + (0.35f * _e665))), ((_e773 * _e858) * 0.12f), vec3((_e861 * _e547))), ((mix(vec3<f32>(0.62f, 0.58f, 0.5f), _e889, vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.75f + (0.25f * sin(((_e892 + _e894) * 70f))))) * ((_e901 * 0.7f) + _e903)), vec3(((_e547 * _e865) * _e887)));
}
fn buBump_f(x_1: ptr<function, f32>) -> f32 {
let _e504 = (*x_1);
let _e505 = (*x_1);
(*x_1) = max((1f - (_e504 * _e505)), 0f);
let _e509 = (*x_1);
let _e510 = (*x_1);
return (_e509 * _e510);
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e504 = (*x_2);
let _e506 = (clamp(_e504, 0f, 1f) * 15f);
let _e508 = i32(floor(_e506));
let _e511 = given.uBands[_e508];
let _e516 = given.uBands[min((_e508 + 1i), 15i)];
return mix(_e511, _e516, fract(_e506));
}
fn buFan_f(w: ptr<function, vec2<f32>>) -> f32 {
var e: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var phi_6177_: f32;
let _e511 = (*w);
let _e512 = (_e511 - vec2<f32>(0.2f, 0.2f));
e = vec2<f32>(-0.6f, -0.8f);
let _e513 = dot(_e512, vec2<f32>(-0.6f, -0.8f));
let _e515 = e[1u];
let _e517 = e[0u];
let _e523 = (dot(_e512, vec2<f32>(_e515, -(_e517))) + ((0.12f * _e513) * _e513));
let _e524 = max(_e513, 0f);
let _e527 = buWide;
let _e528 = ((0.17f + (0.42f * _e524)) * _e527);
let _e531 = given.uOwn[7i];
let _e538 = given.uOwn[3i];
if (_e531 < 0f) {
param_44 = -0.16f;
param_45 = -0.04f;
param_46 = _e513;
let _e553 = buS3_f((&param_44), (&param_45), (&param_46));
phi_6177_ = mix(_e553, 1f, min((-2f * _e531), 1f));
} else {
param_47 = -0.16f;
param_48 = -0.04f;
param_49 = _e513;
let _e557 = buS3_f((&param_47), (&param_48), (&param_49));
phi_6177_ = _e557;
}
let _e559 = phi_6177_;
return ((((1.4f * max(-(_e531), 0f)) + (1.75f * exp(((-(_e524) * (1.25f - (0.7f * _e538))) - ((_e523 * _e523) / (_e528 * _e528)))))) + (0.12f * max(_e538, 0f))) * _e559);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_50: vec2<f32>;
var param_51: vec2<f32>;
let _e506 = (*p_3);
param_50 = _e506;
let _e507 = hash21_f((&param_50));
let _e508 = (*p_3);
param_51 = ((_e508 + vec2(_e507)) + vec2<f32>(17.3f, 17.3f));
let _e512 = hash21_f((&param_51));
return vec2<f32>(_e507, _e512);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e504 = (*n);
return fract((sin((_e504 * 127.1f)) * 43758.547f));
}
fn buPile_f(w_1: ptr<function, vec2<f32>>, j: ptr<function, f32>, d_1: ptr<function, vec2<f32>>, h_2: ptr<function, vec4<f32>>) -> f32 {
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var phi_6178_: f32;
var phi_6179_: f32;
var phi_6180_: f32;
var phi_6181_: vec2<f32>;
let _e519 = given.uOwn[7i];
let _e521 = (*j);
if ((_e519 > 0f) && (_e521 < 0.5f)) {
let _e524 = buSz;
let _e525 = (0.15f * _e524);
let _e526 = (*w_1);
(*w_1) = (_e526 - vec2<f32>(-0.06f, -0.06f));
let _e528 = (*w_1);
let _e531 = floor((length(_e528) / _e525));
let _e532 = (_e531 < 0.5f);
if _e532 {
phi_6178_ = 1f;
} else {
let _e533 = (_e531 + 0.5f);
phi_6178_ = (2f * floor((_e533 * 3.0787609f)));
}
let _e539 = phi_6178_;
let _e540 = (*w_1);
if (length(_e540) > 0.0001f) {
let _e544 = (*w_1)[1u];
let _e546 = (*w_1)[0u];
phi_6179_ = (atan2(_e544, _e546) * 0.15915494f);
} else {
phi_6179_ = 0f;
}
let _e550 = phi_6179_;
let _e551 = (_e531 * 0.37f);
if _e532 {
phi_6180_ = 0f;
} else {
phi_6180_ = floor(((_e550 + _e551) * _e539));
}
let _e556 = phi_6180_;
let _e560 = ((((_e556 + 0.5f) / _e539) - _e551) * 6.2831855f);
if _e532 {
phi_6181_ = vec2<f32>(0f, 0f);
} else {
phi_6181_ = (vec2<f32>(cos(_e560), sin(_e560)) * ((_e531 + 0.5f) * _e525));
}
let _e568 = phi_6181_;
param_52 = (_e531 + 23f);
let _e570 = hash11_f((&param_52));
(*h_2) = vec4<f32>(fract(((_e531 * 0.38f) + 0.1f)), _e570, fract((_e556 * 0.5f)), 0.12f);
let _e577 = (*w_1);
(*d_1) = (_e577 - _e568);
let _e581 = fract(((_e531 * 0.5f) + 0.25f));
let _e589 = buSz;
param_53 = 7.4f;
param_54 = 6.6f;
param_55 = ((_e531 * _e589) * 1.5f);
let _e592 = buS3_f((&param_53), (&param_54), (&param_55));
return ((((_e525 * (0.36f + (_e581 * 0.18f))) * min((2f * _e519), 1f)) * _e592) + 0.00001f);
}
let _e595 = (*j);
param_56 = (0.3f + (0.9f * _e595));
let _e598 = rot_f((&param_56));
let _e599 = buSz;
let _e600 = (0.15f * _e599);
let _e601 = (*w_1);
let _e605 = floor(((_e598 * _e601) / vec2(_e600)));
let _e606 = (*j);
param_57 = ((_e605 + vec2((17f * _e606))) + vec2<f32>(5f, 5f));
let _e611 = hash22_f((&param_57));
let _e614 = fract((_e611.yx * vec2<f32>(61.7f, 83.3f)));
(*h_2) = vec4<f32>(_e611.x, _e611.y, _e614.x, _e614.y);
let _e621 = (*h_2);
let _e627 = ((((_e605 + vec2<f32>(0.5f, 0.5f)) + ((_e621.zw - vec2<f32>(0.5f, 0.5f)) * 0.18f)) * _e600) * _e598);
let _e628 = (*w_1);
(*d_1) = (_e628 - _e627);
let _e631 = (*h_2)[3u];
param_58 = _e627;
let _e635 = buFan_f((&param_58));
let _e636 = (*j);
let _e642 = (*h_2)[1u];
let _e644 = (*h_2)[1u];
let _e647 = max(_e519, 0f);
param_59 = 0.012f;
param_60 = 0.026f;
param_61 = ((((_e635 - (0.2f * (3f - _e636))) - 0.02f) - ((0.5f * _e642) * _e644)) - ((2.6f * _e647) * _e647));
let _e651 = buS3_f((&param_59), (&param_60), (&param_61));
return (((_e600 * (0.24f + (0.11f * _e631))) * _e651) + 0.00001f);
}
fn buTry_f(d_2: ptr<function, vec2<f32>>, R: ptr<function, f32>, T: ptr<function, vec2<f32>>, E: ptr<function, vec2<f32>>, aa: ptr<function, f32>, sh: ptr<function, f32>) -> bool {
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
let _e515 = (*T);
let _e516 = (*T);
let _e521 = (*aa);
let _e522 = (*R);
let _e523 = (_e521 / _e522);
let _e524 = (*d_2);
let _e525 = (*T);
let _e526 = (*T);
let _e527 = (*d_2);
let _e530 = vec2((sqrt((1f + dot(_e515, _e516))) + 1f));
let _e533 = (*R);
let _e535 = ((_e524 + ((_e525 * dot(_e526, _e527)) / _e530)) / vec2(_e533));
let _e536 = (*d_2);
let _e537 = (*E);
let _e538 = (*R);
let _e540 = (_e536 + (_e537 * _e538));
let _e541 = (*T);
let _e542 = (*T);
let _e547 = (*R);
let _e549 = ((_e540 + ((_e541 * dot(_e542, _e540)) / _e530)) / vec2(_e547));
let _e553 = (_e535 / vec2(max(length(_e535), 0.001f)));
let _e554 = (*T);
let _e555 = (*T);
let _e561 = (_e523 * length((_e553 + ((_e554 * dot(_e555, _e553)) / _e530))));
param_62 = _e535;
let _e562 = buLen_f((&param_62));
param_63 = (_e562 - 1f);
param_64 = _e561;
let _e564 = buIn_f((&param_63), (&param_64));
param_65 = _e549;
let _e565 = buLen_f((&param_65));
param_66 = (_e565 - 1f);
param_67 = _e561;
let _e567 = buIn_f((&param_66), (&param_67));
let _e569 = (*R);
let _e570 = (*aa);
let _e574 = (max(_e564, _e567) * clamp(((_e569 / _e570) - 0.5f), 0f, 1f));
let _e575 = buAll;
let _e578 = buAll;
buAll = (_e578 + (_e574 * (1f - _e575)));
let _e580 = buTop;
let _e582 = buTop;
if ((_e574 <= _e580) || (_e582 >= 0.5f)) {
return false;
}
let _e585 = buTop;
let _e586 = buNear;
buNear = (_e586 + _e585);
buTop = _e574;
buQ = _e535;
buB = _e549;
let _e588 = (*T);
buT = _e588;
buPx = _e523;
buCf = _e564;
let _e589 = (*sh);
buShd = _e589;
return true;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_347_: bool;
var phi_354_: bool;
var phi_361_: bool;
let _e505 = (*uv)[0u];
let _e506 = (_e505 < 0f);
phi_347_ = _e506;
if !(_e506) {
let _e508 = (*uv)[0u];
phi_347_ = (_e508 > 1f);
}
let _e511 = phi_347_;
phi_354_ = _e511;
if !(_e511) {
let _e514 = (*uv)[1u];
phi_354_ = (_e514 < 0f);
}
let _e517 = phi_354_;
phi_361_ = _e517;
if !(_e517) {
let _e520 = (*uv)[1u];
phi_361_ = (_e520 > 1f);
}
let _e523 = phi_361_;
if _e523 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e524 = (*uv);
let _e525 = textureSample(uMapT, uMapS, _e524);
return _e525;
}
fn buBox_f(x_3: ptr<function, f32>, a_4: ptr<function, f32>, b_2: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
let _e513 = (*a_4);
let _e514 = (*s);
let _e516 = (*a_4);
let _e517 = (*s);
param_68 = (_e513 - _e514);
param_69 = (_e516 + _e517);
let _e519 = (*x_3);
param_70 = _e519;
let _e520 = buS3_f((&param_68), (&param_69), (&param_70));
let _e521 = (*b_2);
let _e522 = (*s);
let _e524 = (*b_2);
let _e525 = (*s);
param_71 = (_e521 + _e522);
param_72 = (_e524 - _e525);
let _e527 = (*x_3);
param_73 = _e527;
let _e528 = buS3_f((&param_71), (&param_72), (&param_73));
return (_e520 * _e528);
}
fn buTin_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var q_2: vec2<f32>;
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
var pc: vec4<f32>;
var param_84: vec2<f32>;
var B: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var b_3: vec2<f32>;
var T_1: vec2<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var h_3: vec4<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec4<f32>;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: vec4<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var wv: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var ax: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var lw: vec2<f32>;
var param_168: f32;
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
var param_192: f32;
var param_193: vec2<f32>;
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
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var phi_6183_: vec2<f32>;
var phi_6182_: f32;
var phi_6199_: f32;
var phi_6187_: vec3<f32>;
var phi_6184_: i32;
var phi_6205_: vec2<f32>;
var phi_6206_: vec2<f32>;
var phi_6207_: vec2<f32>;
var phi_6208_: vec2<f32>;
var phi_6213_: f32;
var phi_6214_: f32;
var phi_6223_: f32;
var phi_6225_: f32;
var phi_6226_: f32;
var phi_6227_: f32;
var phi_6231_: f32;
var phi_6232_: f32;
var phi_6251_: vec3<f32>;
var phi_6198_: f32;
var phi_6186_: vec3<f32>;
var phi_6185_: i32;
var phi_6260_: vec3<f32>;
var local: vec3<f32>;
var phi_6190_: f32;
var phi_6202_: vec3<f32>;
var phi_6201_: vec3<f32>;
var phi_6196_: f32;
var phi_6192_: i32;
var local_1: f32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
var local_15: i32;
let _e661 = given.uRes[0u];
let _e664 = given.uRes[1u];
let _e667 = clamp(((_e661 / _e664) * 0.58823526f), 0.5f, 1f);
let _e669 = given.uTime;
let _e672 = given.uOwn[4i];
let _e676 = (exp2((-0.75f * _e672)) * mix(1.25f, 1f, _e667));
let _e677 = (*p_4);
(*p_4) = (((_e677 * _e676) + (vec2<f32>(-0.02f, -0.05f) * (1f - _e676))) + vec2<f32>((0.14f - (0.14f * _e667)), 0f));
let _e688 = given.uOwn[0i];
let _e690 = max(-(_e688), 0f);
let _e694 = given.uOwn[5i];
let _e696 = max(-(_e694), 0f);
let _e697 = max(_e694, 0f);
let _e699 = ((0.8f * _e676) / _e664);
let _e702 = given.uOwn[2i];
buSz = exp2((-0.8f * _e702));
let _e707 = given.uOwn[3i];
buWide = exp2((1.1f * _e707));
let _e712 = given.uOwn[7i];
let _e714 = max(-(_e712), 0f);
let _e715 = max(_e712, 0f);
let _e716 = max(_e714, _e715);
let _e718 = (*p_4)[1u];
let _e720 = (1.9f / (1.9f - _e718));
let _e722 = (*p_4)[0u];
let _e726 = vec2<f32>((_e722 * _e720), ((_e720 - 1f) * 2.93f));
phi_6183_ = _e726;
phi_6182_ = _e720;
if (_e712 < 0f) {
let _e728 = (*p_4)[0u];
let _e729 = (*p_4)[1u];
phi_6183_ = mix(_e726, vec2<f32>(_e728, (_e729 + 0.02f)), vec2(_e714));
phi_6182_ = mix(_e720, 1f, _e714);
}
let _e736 = phi_6183_;
let _e738 = phi_6182_;
let _e740 = ((1.25f * _e699) * _e738);
let _e743 = (vec2<f32>(0.75f, -0.62f) * (1f + (1.6f * _e697)));
s_1 = vec2<f32>(0.771f, -0.637f);
buL = normalize(vec3<f32>(-0.55f, 0.5f, (0.75f - (0.4f * _e697))));
let _e753 = (_e736 - vec2<f32>((-0.32f + (0.1f * sin((_e669 * 0.021f)))), 0.12f));
let _e754 = (_e736 - vec2<f32>(-0.3f, 0.2f));
let _e756 = given.uTone;
let _e759 = (0.012f + (0.03f * (1f - _e756)));
q_2 = vec2<f32>(dot(_e753, vec2<f32>(0.94f, 0.34f)), dot(_e753, vec2<f32>(0.771f, -0.637f)));
let _e764 = q_2[1u];
let _e767 = q_2[0u];
q_2[0u] = (_e767 - (0.1f * _e764));
let _e769 = q_2[0u];
let _e773 = given.uSpace;
param_74 = ((abs(_e769) - 0.4f) - (0.12f * _e773));
param_75 = _e759;
let _e776 = buIn_f((&param_74), (&param_75));
let _e777 = q_2[1u];
param_76 = _e777;
param_77 = -0.62f;
param_78 = 0.95f;
param_79 = _e759;
let _e778 = buBox_f((&param_76), (&param_77), (&param_78), (&param_79));
let _e780 = q_2[0u];
param_80 = (abs(_e780) - 0.02f);
param_81 = _e759;
let _e783 = buIn_f((&param_80), (&param_81));
let _e784 = q_2[1u];
param_82 = (abs((abs((_e784 - 0.16f)) - 0.27f)) - 0.02f);
param_83 = _e759;
let _e790 = buIn_f((&param_82), (&param_83));
let _e800 = mix(mix(((_e776 * _e778) * (1f - (0.8f * max(_e783, _e790)))), 0.35f, _e696), (1.6f * exp((-2.2f * dot(_e754, _e754)))), _e690);
let _e801 = vec3(_e690);
let _e806 = given.uLevel;
let _e812 = ((mix(mix(vec3<f32>(2.1f, 1.85f, 1.45f), vec3<f32>(1.5f, 0.82f, 0.36f), _e801), vec3<f32>(2.2f, 1.1f, 0.5f), vec3(_e697)) * (0.9f + (0.2f * _e806))) * (1f - (0.35f * _e696)));
let _e814 = (0.5f * _e696);
let _e816 = (mix(vec3<f32>(0.22f, 0.28f, 0.4f), vec3<f32>(0.05f, 0.06f, 0.1f), _e801) * (1f + _e814));
buKey = (_e812 * (0.1f + (0.9f * _e800)));
buSky = _e816;
let _e820 = (*p_4)[0u];
let _e824 = (*p_4)[1u];
param_84 = vec2<f32>(((_e820 / (1.76f * _e667)) + 0.5f), (0.5f - _e824));
let _e827 = piece_f((&param_84));
pc = _e827;
let _e828 = buL;
let _e830 = given.uTravel;
let _e833 = fract(((_e830 * 0.011f) + 0.35f));
let _e835 = given.uCue;
let _e836 = (1f - _e835);
phi_6199_ = 1f;
phi_6187_ = _e828;
phi_6184_ = 0i;
loop {
let _e838 = phi_6199_;
let _e840 = phi_6187_;
let _e842 = phi_6184_;
local_8 = _e838;
local_10 = _e840;
if (_e842 < 5i) {
let _e844 = f32(_e842);
let _e845 = (_e842 == 0i);
if _e845 {
phi_6208_ = vec2<f32>(-0.12f, -0.46f);
} else {
if (_e842 == 1i) {
phi_6207_ = vec2<f32>(0.36f, -0.3f);
} else {
if (_e842 == 2i) {
phi_6206_ = vec2<f32>(-0.5f, -0.12f);
} else {
if (_e842 == 3i) {
let _e851 = (0.5f * _e833);
phi_6205_ = vec2<f32>((0.1f - (1.4f * _e833)), ((0.02f - _e851) + (_e851 * _e833)));
} else {
phi_6205_ = vec2<f32>(((0.08f - (0.5f * _e836)) - ((0.2f * _e836) * _e836)), (0.1f - (1.25f * _e836)));
}
let _e865 = phi_6205_;
phi_6206_ = _e865;
}
let _e867 = phi_6206_;
phi_6207_ = _e867;
}
let _e869 = phi_6207_;
phi_6208_ = _e869;
}
let _e871 = phi_6208_;
B = _e871;
param_85 = (_e844 + 2f);
let _e873 = hash11_f((&param_85));
let _e876 = buSz;
let _e878 = (_e842 == 3i);
if _e878 {
param_86 = 0f;
param_87 = 0.08f;
param_88 = _e833;
let _e879 = buS3_f((&param_86), (&param_87), (&param_88));
param_89 = 1f;
param_90 = 0.95f;
param_91 = _e833;
let _e880 = buS3_f((&param_89), (&param_90), (&param_91));
phi_6214_ = (_e879 * _e880);
} else {
if (_e842 == 4i) {
param_92 = 0f;
param_93 = 0.12f;
param_94 = _e836;
let _e883 = buS3_f((&param_92), (&param_93), (&param_94));
param_95 = 0f;
param_96 = 0.06f;
param_97 = _e835;
let _e884 = buS3_f((&param_95), (&param_96), (&param_97));
phi_6213_ = (_e883 * _e884);
} else {
phi_6213_ = 1f;
}
let _e887 = phi_6213_;
phi_6214_ = _e887;
}
let _e889 = phi_6214_;
param_98 = 0f;
param_99 = 0.6f;
param_100 = abs(_e712);
let _e892 = buS3_f((&param_98), (&param_99), (&param_100));
let _e895 = (((((0.052f + (0.012f * _e873)) * _e876) * _e889) * (1f - _e892)) + 0.00001f);
let _e896 = (_e736 - _e871);
let _e898 = B[1u];
b_3 = (_e871 / vec2((1f + (_e898 * 0.3412969f))));
let _e903 = B[1u];
let _e905 = (1f + (_e903 * 0.3412969f));
let _e911 = (dot(_e896, vec2<f32>(0.771f, -0.637f)) / ((1.7f * _e895) * length(_e743)));
b_3[1u] = (1.9f - (1.9f / _e905));
buSpin = 0.4f;
let _e915 = (_e842 == 1i);
if _e915 {
phi_6223_ = -1.5f;
} else {
param_101 = (_e844 + 9f);
let _e917 = hash11_f((&param_101));
phi_6223_ = (1.35f + (0.5f * _e917));
}
let _e921 = phi_6223_;
let _e927 = vec2<f32>(_e921, (0.2f + (0.05f * sin(((_e669 * 0.3f) + _e844)))));
T_1 = _e927;
let _e928 = (*p_4);
let _e929 = b_3;
let _e931 = (_e895 * (1f / _e905));
param_102 = ((_e928 - _e929) - vec2<f32>(0f, (_e931 * 0.9f)));
param_103 = _e931;
param_104 = _e927;
param_105 = ((_e927 / vec2(sqrt((1f + dot(_e927, _e927))))) * 0.24f);
param_106 = _e699;
param_107 = 1f;
let _e941 = buTry_f((&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
phi_6251_ = _e840;
if _e941 {
if _e845 {
phi_6227_ = 0.7f;
} else {
if _e915 {
phi_6226_ = 0.15f;
} else {
if (_e842 == 2i) {
phi_6225_ = 0.93f;
} else {
phi_6225_ = select(0.8f, 0.4f, _e878);
}
let _e945 = phi_6225_;
phi_6226_ = _e945;
}
let _e947 = phi_6226_;
phi_6227_ = _e947;
}
let _e949 = phi_6227_;
if _e878 {
phi_6232_ = (_e833 * 3f);
} else {
if (_e842 == 4i) {
phi_6231_ = (_e836 * 4f);
} else {
phi_6231_ = 0.1f;
}
let _e956 = phi_6231_;
phi_6232_ = _e956;
}
let _e958 = phi_6232_;
buHs = vec4<f32>(_e949, 0.4f, select(0.8f, 0.2f, (_e842 > 2i)), _e958);
let _e961 = T_1[0u];
if (_e842 == 4i) {
let _e967 = buGain;
buGain = (_e967 + _e835);
}
phi_6251_ = normalize(vec3<f32>((0.75f * sign(_e961)), 0.55f, 0.6f));
}
let _e970 = phi_6251_;
let _e974 = s_1[1u];
let _e977 = s_1[0u];
param_108 = 1.2f;
param_109 = 0.75f;
param_110 = length(vec2<f32>(((_e911 * 2f) - 1f), (dot(_e896, vec2<f32>(-(_e974), _e977)) / (_e895 * (0.45f + (0.25f * _e911))))));
let _e986 = buS3_f((&param_108), (&param_109), (&param_110));
local_6 = (_e838 * (1f - ((0.75f * _e986) * (1f - (0.6f * _e696)))));
local_7 = _e970;
continue;
} else {
break;
}
continuing {
let _e1511 = local_6;
phi_6199_ = _e1511;
let _e1514 = local_7;
phi_6187_ = _e1514;
phi_6184_ = (_e842 + 1i);
}
}
let _e1531 = local_8;
phi_6198_ = _e1531;
let _e1536 = local_10;
phi_6186_ = _e1536;
phi_6185_ = 0i;
loop {
let _e1000 = phi_6198_;
let _e1002 = phi_6186_;
let _e1004 = phi_6185_;
local = _e1002;
local_13 = _e1000;
if (_e1004 < 4i) {
let _e1006 = f32(_e1004);
param_111 = _e736;
param_112 = _e1006;
let _e1007 = buPile_f((&param_111), (&param_112), (&param_113), (&param_114));
let _e1008 = param_113;
let _e1009 = param_114;
h_3 = _e1009;
let _e1011 = buSz;
param_115 = (_e736 - ((_e743 * 0.034f) * _e1011));
param_116 = _e1006;
let _e1014 = buPile_f((&param_115), (&param_116), (&param_117), (&param_118));
let _e1015 = param_117;
let _e1016 = (_e736 - _e1008);
let _e1018 = length((_e1016 - vec2<f32>(0.2f, 0.2f)));
param_119 = clamp((1.1f - _e1018), 0f, 1f);
let _e1021 = band_f((&param_119));
let _e1026 = h_3[0u];
let _e1027 = (((_e669 * 0.5f) + (6f * _e1018)) + _e1026);
let _e1031 = given.uHits;
let _e1032 = (1f - _e1031);
param_120 = ((length((_e1016 - vec2<f32>((-0.05f + (0.15f * sin((_e669 * 0.06f)))), -0.12f))) - (0.55f * _e1032)) / (0.14f + (0.16f * _e715)));
let _e1038 = buBump_f((&param_120));
param_121 = 0.9f;
param_122 = 0.2f;
param_123 = _e1018;
let _e1041 = buS3_f((&param_121), (&param_122), (&param_123));
let _e1046 = given.uLow;
let _e1051 = given.uEnergy;
let _e1052 = (0.4f + _e1051);
let _e1066 = h_3[2u];
buSpin = (_e1066 * 6.28f);
param_124 = _e1008;
param_125 = _e1007;
param_126 = ((((_e1009.yx - vec2<f32>(0.5f, 0.5f)) * (0.25f + (0.6f * _e1041))) + (vec2<f32>(sin(_e1027), cos(_e1027)) * ((0.02f + (0.1f * _e1046)) + ((0.18f * _e1021) * _e1052)))) + ((((vec2<f32>(0.3f, 0.45f) * _e1038) * 4f) * _e1031) * _e1032));
param_127 = vec2<f32>(0f, (0.2f - (0.12f * _e714)));
param_128 = _e740;
param_129 = _e1000;
let _e1071 = buTry_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
phi_6260_ = _e1002;
if _e1071 {
buHs = _e1009;
let _e1073 = pc[3u];
param_130 = (((_e1018 - 0.1f) - (1.1f * _e836)) * 2.857143f);
let _e1089 = buBump_f((&param_130));
buGain = ((((0.92f + ((0.7f * _e1073) * _e1052)) + (((1.2f + _e715) * _e1038) * _e1031)) + ((0.4f * _e1021) * _e1051)) + ((2f * _e835) * _e1089));
buAdd = (_e827.xyz * 0.35f);
phi_6260_ = _e828;
}
let _e1095 = phi_6260_;
param_131 = 1.12f;
param_132 = 0.8f;
param_133 = (length(_e1015) / _e1014);
let _e1098 = buS3_f((&param_131), (&param_132), (&param_133));
local_9 = (_e1000 * (1f - (((0.7f * _e1098) * step(0.002f, _e1014)) * (1f - _e814))));
local_11 = _e1095;
continue;
} else {
break;
}
continuing {
let _e1533 = local_9;
phi_6198_ = _e1533;
let _e1538 = local_11;
phi_6186_ = _e1538;
phi_6185_ = (_e1004 + 1i);
}
}
let _e1108 = local;
buL = _e1108;
let _e1109 = buAll;
if (_e1109 > 0.999f) {
return vec3<f32>(0f, 0f, 0f);
}
param_134 = 0.16f;
let _e1111 = rot_f((&param_134));
q_2 = (_e1111 * _e736);
let _e1113 = q_2[1u];
let _e1115 = floor((_e1113 * 3.2258065f));
let _e1116 = q_2[1u];
let _e1121 = (abs((fract((_e1116 * 3.2258065f)) - 0.5f)) * 0.31f);
let _e1123 = q_2[0u];
q_2[0u] = (_e1123 + (_e1115 * 3.7f));
let _e1125 = q_2;
param_135 = (_e1125 * vec2<f32>(5f, 90f));
let _e1127 = noise_f((&param_135));
let _e1128 = q_2;
param_136 = ((_e1128 * vec2<f32>(2.6f, 9f)) + vec2((_e1115 * 7f)));
let _e1133 = noise_f((&param_136));
let _e1135 = q_2;
param_137 = (_e1135 * vec2<f32>(14f, 70f));
let _e1137 = noise_f((&param_137));
let _e1139 = ((_e1133 * 0.6f) + (0.4f * _e1137));
let _e1142 = mix(mix(vec3<f32>(0.72f, 0.7f, 0.65f), vec3<f32>(0.1f, 0.05f, 0.028f), _e801), vec3<f32>(0.2f, 0.44f, 0.38f), vec3(max(_e688, 0f)));
param_138 = (_e1115 + 3f);
let _e1146 = hash11_f((&param_138));
param_139 = 0.1f;
param_140 = 0.155f;
param_141 = _e1121;
let _e1154 = buS3_f((&param_139), (&param_140), (&param_141));
param_142 = 0.66f;
param_143 = 0.72f;
param_144 = (_e1139 + (0.13f * _e1154));
let _e1157 = buS3_f((&param_142), (&param_143), (&param_144));
param_145 = 0.1505f;
param_146 = 0.154f;
param_147 = _e1121;
let _e1162 = buS3_f((&param_145), (&param_146), (&param_147));
let _e1165 = (mix((_e1142 * ((0.87f + (0.1f * _e1127)) + (0.08f * _e1146))), (mix(vec3<f32>(0.3f, 0.17f, 0.08f), vec3<f32>(0.05f, 0.025f, 0.012f), _e801) * (0.55f + (0.8f * _e1127))), vec3(_e1157)) * (1f - ((0.75f * (1f - _e716)) * _e1162)));
phi_6202_ = _e1165;
if (_e712 != 0f) {
let _e1167 = (_e715 > 0f);
let _e1169 = (_e736 * select(60f, 150f, _e1167));
wv = _e1169;
if _e1167 {
let _e1171 = wv[0u];
let _e1175 = wv[1u];
param_148 = 0.006f;
param_149 = 0.002f;
param_150 = _e740;
let _e1178 = buS3_f((&param_148), (&param_149), (&param_150));
param_151 = (_e736 * vec2<f32>(9f, 120f));
let _e1182 = noise_f((&param_151));
param_152 = (_e736 * vec2<f32>(120f, 9f));
let _e1184 = noise_f((&param_152));
param_153 = (_e736 * 3f);
let _e1190 = noise_f((&param_153));
phi_6190_ = (((0.82f + (((0.12f * sin(_e1171)) * sin(_e1175)) * _e1178)) + (0.2f * ((_e1182 + _e1184) - 1f))) + (0.1f * _e1190));
} else {
param_154 = (_e736 * 2.3f);
let _e1194 = noise_f((&param_154));
param_155 = _e1169;
let _e1197 = noise_f((&param_155));
param_156 = (_e736 * 400f);
let _e1201 = noise_f((&param_156));
phi_6190_ = (((0.86f + (0.12f * _e1194)) + (0.1f * _e1197)) + (0.08f * _e1201));
}
let _e1205 = phi_6190_;
phi_6202_ = mix(_e1165, (_e1142 * _e1205), vec3(clamp((_e716 * 1.6f), 0f, 1f)));
}
let _e1212 = phi_6202_;
phi_6201_ = _e1212;
let _e1549 = local_13;
phi_6196_ = _e1549;
phi_6192_ = 0i;
loop {
let _e1214 = phi_6201_;
let _e1216 = phi_6196_;
let _e1218 = phi_6192_;
local_1 = _e1216;
local_2 = _e1216;
local_3 = _e1214;
local_4 = _e1216;
local_5 = _e1216;
if (_e1218 < 2i) {
let _e1220 = f32(_e1218);
param_157 = (0.35f + (1.6f * _e1220));
let _e1223 = rot_f((&param_157));
let _e1224 = (_e1218 == 0i);
q_2 = (_e1223 * (_e736 - select(vec2<f32>(0.62f, -0.1f), vec2<f32>(-0.42f, -0.16f), vec2(_e1224))));
let _e1229 = q_2[0u];
let _e1237 = (((_e1229 * 12f) + (_e1220 * 2f)) + (0.3f * sin(((_e669 * 0.11f) + _e1220))));
let _e1238 = q_2[1u];
let _e1241 = (_e1238 - (0.05f * sin(_e1237)));
let _e1242 = q_2[0u];
param_158 = (abs(_e1242) - 0.26f);
param_159 = 0.004f;
let _e1245 = buIn_f((&param_158), (&param_159));
let _e1249 = (_e1245 * (1f - clamp((_e716 * 2f), 0f, 1f)));
let _e1250 = cos(_e1237);
let _e1255 = (1f / sqrt((1f + ((0.36f * _e1250) * _e1250))));
param_160 = 0.008f;
param_161 = 0.001f;
param_162 = (abs((_e1241 + 0.008f)) * _e1255);
let _e1259 = buS3_f((&param_160), (&param_161), (&param_162));
let _e1266 = (_e1218 + 1i);
let _e1269 = given.uKind[_e1266];
let _e1272 = q_2[0u];
param_163 = ((abs(_e1241) * _e1255) - 0.0026f);
param_164 = _e740;
let _e1281 = buIn_f((&param_163), (&param_164));
local_12 = mix(_e1214, (mix(select(vec3<f32>(0.5f, 0.33f, 0.05f), vec3<f32>(0.45f, 0.04f, 0.04f), vec3(_e1224)), (_e1269 * 0.6f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.8f + (0.2f * sin((_e1272 * 500f))))), vec3((_e1281 * _e1249)));
local_14 = (_e1216 * (1f - ((0.4f * _e1259) * _e1249)));
local_15 = _e1266;
continue;
} else {
break;
}
continuing {
let _e1546 = local_12;
phi_6201_ = _e1546;
let _e1551 = local_14;
phi_6196_ = _e1551;
let _e1554 = local_15;
phi_6192_ = _e1554;
}
}
ax = vec2<f32>(0.867f, 0.498f);
let _e1285 = (*p_4);
let _e1289 = ((_e1285 - vec2<f32>(0.27f, 0.185f)) - ((vec2<f32>(1.1f, 0.75f) * _e716) * _e676));
let _e1292 = (_e1289 - (vec2<f32>(0.06f, -0.07f) * (1f + _e697)));
let _e1294 = ax[1u];
let _e1297 = ax[0u];
let _e1298 = vec2<f32>(-(_e1294), _e1297);
let _e1299 = dot(_e1289, vec2<f32>(0.867f, 0.498f));
let _e1300 = dot(_e1289, _e1298);
let _e1304 = sqrt(max((0.030624999f - (_e1300 * _e1300)), 0f));
let _e1305 = (0.42f * _e1304);
let _e1306 = (1.4f * _e699);
param_165 = 0.14f;
param_166 = 0f;
param_167 = length(max((abs(vec2<f32>((dot(_e1292, vec2<f32>(0.867f, 0.498f)) - 0.18f), dot(_e1292, _e1298))) - vec2<f32>(0.16000001f, 0.114999995f)), vec2<f32>(0f, 0f)));
let _e1315 = buS3_f((&param_165), (&param_166), (&param_167));
let _e1321 = ((_e736 - vec2<f32>(-0.62f, 0.36f)) + ((vec2<f32>(1.1f, -0.6f) * _e716) * _e676));
lw = _e1321;
let _e1323 = (length(_e1321) * 4.6511626f);
let _e1327 = (_e740 * 4.6511626f);
param_168 = 1.12f;
param_169 = 0.92f;
param_170 = (length((_e1321 - (_e743 * 0.035f))) * 4.6511626f);
let _e1332 = buS3_f((&param_168), (&param_169), (&param_170));
let _e1335 = ((1f - (0.72f * _e1315)) * (1f - (0.6f * _e1332)));
let _e1336 = buKey;
let _e1338 = local_1;
let _e1342 = local_2;
let _e1351 = given.uEnergy;
let _e1355 = local_3;
param_171 = _e1323;
param_172 = 0.62f;
param_173 = 0.9f;
param_174 = 0.008f;
let _e1357 = buBox_f((&param_171), (&param_172), (&param_173), (&param_174));
param_175 = (abs((_e1323 - 0.5f)) - 0.026f);
param_176 = 0.006f;
let _e1363 = buIn_f((&param_175), (&param_176));
let _e1366 = buKey;
let _e1368 = local_4;
let _e1371 = lw[1u];
let _e1373 = lw[0u];
param_177 = 0.04f;
param_178 = 0f;
param_179 = abs((_e1323 - 0.87f));
let _e1378 = buS3_f((&param_177), (&param_178), (&param_179));
let _e1384 = buKey;
let _e1389 = (_e1323 - 1f);
param_180 = _e1389;
param_181 = _e1327;
let _e1390 = buIn_f((&param_180), (&param_181));
param_182 = _e1389;
param_183 = _e1327;
let _e1393 = buIn_f((&param_182), (&param_183));
param_184 = ((length((_e1321 + vec2<f32>(0f, 0.03f))) * 4.6511626f) - 1f);
param_185 = _e1327;
let _e1395 = buIn_f((&param_184), (&param_185));
let _e1399 = (_e1300 * 5.714286f);
let _e1401 = asin(clamp(_e1399, -0.999f, 0.999f));
let _e1402 = (_e1299 - _e1305);
let _e1403 = (_e1402 * 2.7777777f);
param_186 = _e1403;
param_187 = 0.2f;
param_188 = 0.72f;
param_189 = 0.006f;
let _e1404 = buBox_f((&param_186), (&param_187), (&param_188), (&param_189));
param_190 = 0.3f;
param_191 = 0.26f;
param_192 = length(vec2<f32>(((_e1403 - 0.46f) * 3.4f), (fract((_e1401 * 5f)) - 0.5f)));
let _e1414 = buS3_f((&param_190), (&param_191), (&param_192));
param_193 = vec2<f32>((_e1402 * 111.11111f), (_e1401 * 26f));
let _e1421 = noise_f((&param_193));
param_194 = 0.62f;
param_195 = 0.7f;
param_196 = ((_e1139 * 0.35f) + (0.65f * _e1421));
let _e1424 = buS3_f((&param_194), (&param_195), (&param_196));
let _e1428 = buKey;
let _e1451 = given.uKeys;
let _e1455 = (_e1299 * 2.3809524f);
let _e1457 = length(vec2<f32>(_e1455, _e1300));
param_197 = -0.5f;
param_198 = 1f;
param_199 = _e1399;
let _e1461 = buS3_f((&param_197), (&param_198), (&param_199));
param_200 = (_e1457 - 0.175f);
param_201 = _e1306;
let _e1468 = buIn_f((&param_200), (&param_201));
param_202 = -0.1f;
param_203 = -1f;
param_204 = _e1399;
let _e1473 = buS3_f((&param_202), (&param_203), (&param_204));
param_205 = 0.1f;
param_206 = 0.75f;
param_207 = clamp(((_e1455 + 0.175f) * 2.857143f), 0f, 1f);
let _e1477 = buS3_f((&param_205), (&param_206), (&param_207));
param_208 = 0f;
param_209 = -1f;
param_210 = _e1399;
let _e1479 = buS3_f((&param_208), (&param_209), (&param_210));
param_211 = (_e1457 + -0.167f);
param_212 = _e1306;
let _e1486 = buIn_f((&param_211), (&param_212));
let _e1490 = local_5;
param_213 = (abs(_e1300) - 0.175f);
param_214 = _e1306;
let _e1496 = buIn_f((&param_213), (&param_214));
param_215 = ((_e1304 * -0.42f) - _e1299);
param_216 = _e1306;
let _e1499 = buIn_f((&param_215), (&param_216));
param_217 = ((_e1299 - 0.36f) - _e1305);
param_218 = _e1306;
let _e1503 = buIn_f((&param_217), (&param_218));
return mix(mix((_e1355 * ((((_e1336 * _e1338) * _e1335) + (_e816 * (0.4f + ((0.6f * _e1342) * _e1335)))) + ((_e827.xyz * 0.06f) * _e1351))), mix((vec3<f32>(0.35f, 0.3f, 0.22f) * ((_e1384 * 0.3f) + (_e816 * 0.7f))), (mix(mix(vec3<f32>(0.75f, 0.66f, 0.46f), vec3<f32>(0.05f, 0.2f, 0.22f), vec3(_e1357)), vec3<f32>(0.5f, 0.08f, 0.05f), vec3(_e1363)) * (((_e1366 * _e1368) * (0.75f - ((1.9f * (_e1371 - _e1373)) * _e1378))) + _e816)), vec3(_e1390)), vec3(max(_e1393, _e1395))), (mix(mix(((mix(mix(mix(vec3<f32>(0.05f, 0.2f, 0.22f), vec3<f32>(0.75f, 0.66f, 0.46f), vec3(_e1404)), vec3<f32>(0.5f, 0.08f, 0.05f), vec3(_e1414)), vec3<f32>(0.28f, 0.24f, 0.2f), vec3((0.8f * _e1424))) * ((((_e1428 * clamp(cos((_e1401 - 0.75f)), 0f, 1f)) * 0.85f) + (_e812 * 0.1f)) + (_e816 * (0.5f + (0.4f * sin(_e1401)))))) + (((_e812 * 0.5f) * pow(clamp(cos((_e1401 - 0.55f)), 0f, 1f), 40f)) * ((0.3f + (0.7f * _e800)) + _e1451))), (vec3<f32>(0.62f, 0.58f, 0.48f) * (_e816 + (_e812 * (0.25f + (0.7f * _e1461))))), vec3(_e1468)), ((vec3<f32>(0.4f, 0.36f, 0.28f) * ((_e816 * 0.35f) + ((_e812 * 0.3f) * _e1473))) * (1f - ((0.8f * _e1477) * (1f - (0.5f * _e1479))))), vec3(_e1486)) * (0.3f + (0.7f * _e1490))), vec3(((_e1496 * _e1499) * _e1503)));
}
fn buStitch_f(d_3: ptr<function, f32>, s_2: ptr<function, f32>, w_2: ptr<function, f32>, aa_1: ptr<function, f32>) -> f32 {
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
let _e511 = (*d_3);
let _e513 = (*w_2);
param_219 = (abs(_e511) - _e513);
let _e515 = (*aa_1);
param_220 = _e515;
let _e516 = buIn_f((&param_219), (&param_220));
let _e517 = (*s_2);
param_221 = (abs((fract(_e517) - 0.5f)) - 0.3f);
param_222 = 0.06f;
let _e522 = buIn_f((&param_221), (&param_222));
return (_e516 * _e522);
}
fn buFelt_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_223: f32;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
param_223 = 0.5f;
let _e509 = rot_f((&param_223));
let _e510 = (*p_5);
param_224 = ((_e509 * _e510) * vec2<f32>(52f, 250f));
let _e513 = noise_f((&param_224));
param_225 = -0.7f;
let _e514 = rot_f((&param_225));
let _e515 = (*p_5);
param_226 = (((_e514 * _e515) * vec2<f32>(60f, 230f)) + vec2<f32>(9f, 9f));
let _e519 = noise_f((&param_226));
let _e523 = (*p_5);
param_227 = (_e523 * 14f);
let _e525 = noise_f((&param_227));
return ((0.72f + (0.4f * max(_e513, _e519))) - (0.2f * _e525));
}
fn buTri_f(p_6: ptr<function, vec2<f32>>, a_5: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>) -> f32 {
var e_1: vec2<f32>;
var f_1: vec2<f32>;
var g_1: vec2<f32>;
let _e510 = (*b_4);
let _e511 = (*a_5);
let _e512 = (_e510 - _e511);
e_1 = _e512;
let _e513 = (*c_6);
let _e514 = (*b_4);
let _e515 = (_e513 - _e514);
f_1 = _e515;
let _e516 = (*a_5);
let _e517 = (*c_6);
let _e518 = (_e516 - _e517);
g_1 = _e518;
let _e519 = (*p_6);
let _e520 = (*a_5);
let _e523 = e_1[1u];
let _e525 = e_1[0u];
let _e531 = (*p_6);
let _e532 = (*b_4);
let _e535 = f_1[1u];
let _e537 = f_1[0u];
let _e544 = (*p_6);
let _e545 = (*c_6);
let _e548 = g_1[1u];
let _e550 = g_1[0u];
return max(max((dot((_e519 - _e520), vec2<f32>(_e523, -(_e525))) / length(_e512)), (dot((_e531 - _e532), vec2<f32>(_e535, -(_e537))) / length(_e515))), (dot((_e544 - _e545), vec2<f32>(_e548, -(_e550))) / length(_e518)));
}
fn buSails_f(l: ptr<function, vec2<f32>>) -> f32 {
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
let _e512 = (*l);
let _e514 = (*l)[1u];
param_228 = (_e512 - vec2<f32>((0.12f * sin((3.1415927f * clamp((_e514 * 0.43478262f), 0f, 1f)))), 0f));
param_229 = vec2<f32>(1.02f, 0.34f);
param_230 = vec2<f32>(0.06f, 2.3f);
param_231 = vec2<f32>(0.06f, 0.28f);
let _e522 = buTri_f((&param_228), (&param_229), (&param_230), (&param_231));
let _e523 = (*l);
param_232 = _e523;
param_233 = vec2<f32>(-0.05f, 0.3f);
param_234 = vec2<f32>(-0.05f, 1.75f);
param_235 = vec2<f32>(-0.82f, 0.3f);
let _e524 = buTri_f((&param_232), (&param_233), (&param_234), (&param_235));
return min(_e522, _e524);
}
fn buW_f(x_4: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e505 = (*k_1);
let _e509 = (*x_4);
(*x_4) = (_e509 * max((5.4f - (0.33f * _e505)), 1.6f));
let _e511 = buA;
let _e512 = (*x_4);
let _e513 = (*k_1);
let _e517 = given.uTime;
let _e522 = (*x_4);
let _e524 = (*k_1);
return (_e511 * ((0.62f * sin(((_e512 + (0.8f * _e513)) - (_e517 * 0.33f)))) + (0.38f * sin(((((_e522 * 1.9f) - (0.45f * _e524)) + (_e517 * 0.21f)) + 1f)))));
}
fn buSea_f(p_7: ptr<function, vec2<f32>>, boat: ptr<function, vec4<f32>>) -> vec3<f32> {
var mo: vec2<f32>;
var pc_1: vec4<f32>;
var param_236: vec2<f32>;
var li: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var l_1: vec2<f32>;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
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
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: vec2<f32>;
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
var id: vec2<f32>;
var param_273: vec2<f32>;
var h_4: vec4<f32>;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var c_7: vec2<f32>;
var param_279: f32;
var T_2: vec2<f32>;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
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
var h_5: vec4<f32>;
var T_3: vec2<f32>;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var d_4: vec2<f32>;
var param_306: vec2<f32>;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: vec2<f32>;
var param_310: vec2<f32>;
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
var param_322: vec2<f32>;
var a_6: vec2<f32>;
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
var param_335: f32;
var sr: vec2<f32>;
var param_336: vec2<f32>;
var so: vec2<f32>;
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
var phi_6096_: f32;
var phi_6110_: f32;
var phi_6098_: f32;
var phi_6099_: vec3<f32>;
var phi_6122_: f32;
var phi_6103_: f32;
var phi_6102_: i32;
var phi_6157_: f32;
var phi_6154_: i32;
var phi_6160_: f32;
var local_16: f32;
var phi_2679_: bool;
var phi_6136_: f32;
var phi_6104_: i32;
var phi_2908_: bool;
var phi_6134_: f32;
var phi_3051_: bool;
var phi_3079_: bool;
var local_17: f32;
var phi_6139_: f32;
var phi_6137_: vec3<f32>;
var phi_6125_: f32;
var phi_6124_: i32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: f32;
let _e637 = given.uRes[0u];
let _e640 = given.uRes[1u];
let _e643 = clamp(((_e637 / _e640) * 0.58823526f), 0.45f, 1f);
let _e644 = (0.8f / _e640);
let _e646 = given.uTime;
let _e649 = given.uOwn[0i];
let _e651 = max(-(_e649), 0f);
let _e655 = given.uOwn[4i];
let _e656 = max(_e655, 0f);
let _e658 = max(-(_e655), 0f);
let _e661 = given.uOwn[5i];
let _e663 = max(-(_e661), 0f);
let _e664 = max(_e661, 0f);
let _e667 = given.uOwn[3i];
let _e668 = max(_e667, 0f);
let _e671 = (1f - max(-(_e667), 0f));
buH = ((0.12f + (0.5f * _e656)) - (0.3f * _e658));
let _e678 = given.uOwn[2i];
buLn = (0.1457f * exp2((-0.75f * _e678)));
buZb = (0.27f + (0.25f * _e656));
let _e685 = given.uLow;
let _e688 = given.uEnergy;
buA = (min(((0.28f + ((0.28f * _e685) * (0.5f + _e688))) + (0.26f * _e668)), 0.74f) * (0.1f + (0.9f * _e671)));
let _e710 = (*p_7);
let _e711 = (vec2<f32>((mix(-0.72f, 0.85f, _e664) + (0.12f * sin((_e646 * 0.031f)))), (mix(0.72f, 0.2f, _e664) + (0.05f * sin(((_e646 * 0.023f) + 1f))))) - _e710);
buL = normalize(vec3<f32>(_e711.x, _e711.y, (0.62f - (0.3f * _e664))));
let _e718 = vec3(_e651);
let _e720 = vec3(max(_e649, 0f));
let _e723 = given.uLevel;
let _e733 = given.uSpace;
buKey = (((mix(mix(vec3<f32>(1f, 0.8f, 0.55f), vec3<f32>(1f, 0.86f, 0.8f), _e718), vec3<f32>(1f, 0.5f, 0.26f), _e720) * ((4.3f + (0.5f * _e723)) + _e651)) * (1f - (0.75f * _e663))) / vec3((1f + (dot(_e711, _e711) * ((3.6f - (1.6f * _e733)) - (0.9f * _e664))))));
buSky = ((mix(mix(vec3<f32>(0.09f, 0.15f, 0.28f), vec3<f32>(0.5f, 0.5f, 0.56f), _e718), vec3<f32>(0.2f, 0.08f, 0.13f), _e720) * (1f + (0.5f * _e663))) * (1f - (0.3f * _e668)));
buTint = mix(mix(vec3<f32>(0.52f, 0.75f, 1.04f), vec3<f32>(0.96f, 0.96f, 0.96f), _e718), vec3<f32>(1f, 0.7f, 0.66f), _e720);
let _e754 = given.uOwn[7i];
let _e755 = max(_e754, 0f);
let _e757 = max(-(_e754), 0f);
mo = vec2<f32>((-0.25f * _e643), ((0.31f + (0.55f * _e656)) - (0.03f * _e658)));
let _e767 = ((0.12f + (0.05f * _e658)) + (0.05f * _e663));
phi_6096_ = _e767;
if (_e754 > 0f) {
let _e769 = mo;
let _e771 = buH;
mo = mix(_e769, vec2<f32>((-0.08f * _e643), (_e771 + 0.1f)), vec2(_e755));
phi_6096_ = mix(_e767, (0.33f * (0.6f + (0.4f * _e643))), _e755);
}
let _e781 = phi_6096_;
let _e782 = (_e754 < 0f);
phi_6110_ = _e781;
if _e782 {
let _e786 = mo[1u];
mo[1u] = (_e786 + (0.2f * _e757));
phi_6110_ = mix(_e781, 0.004f, _e757);
}
let _e789 = phi_6110_;
let _e791 = (*p_7)[0u];
let _e795 = buH;
let _e797 = (*p_7)[1u];
let _e799 = buH;
param_236 = vec2<f32>(((_e791 / (1.76f * _e643)) + 0.5f), clamp(((_e795 - _e797) / (_e799 + 0.5f)), 0f, 1f));
let _e804 = piece_f((&param_236));
pc_1 = _e804;
let _e806 = given.uTravel;
let _e812 = ((0.27f + (0.16f * sin(((_e806 * 0.021f) + 0.6f)))) * _e643);
let _e813 = buZb;
let _e818 = ((0.052f + (0.19f * _e813)) * (0.55f + (0.45f * _e643)));
let _e824 = (*p_7)[0u];
li = (sin((((vec2<f32>(_e812, _e824) * 3.4f) + vec2<f32>(0.6f, 0.6f)) + vec2((_e646 * 0.19f)))) * (((0.01f + (0.015f * _e685)) + (0.075f * _e668)) * _e671));
let _e833 = buH;
let _e835 = buZb;
let _e836 = buLn;
param_237 = _e812;
param_238 = 0.5f;
let _e837 = buW_f((&param_237), (&param_238));
let _e846 = li[0u];
let _e850 = buA;
param_239 = (0.1f + ((0.08f + (0.2f * _e850)) * sin((((_e646 * 0.33f) - (_e812 * 5f)) + 0.7f))));
let _e860 = rot_f((&param_239));
let _e861 = (*p_7);
let _e864 = vec2(_e818);
let _e865 = ((_e860 * (_e861 - vec2<f32>(_e812, ((((_e833 + 0.075f) - (_e835 * exp((_e836 * (_e837 + 0.2f))))) + (0.36f * _e818)) - (0.7f * _e846))))) / _e864);
l_1 = _e865;
let _e866 = (_e644 / _e818);
let _e868 = l_1[1u];
let _e870 = l_1[0u];
let _e872 = l_1[0u];
let _e875 = l_1[1u];
let _e878 = l_1[0u];
let _e881 = l_1[1u];
let _e884 = max(max((_e868 - ((0.14f * _e870) * _e872)), (-0.46f - _e875)), ((abs(_e878) - 1.02f) - (0.7f * _e881)));
param_240 = _e865;
let _e885 = buSails_f((&param_240));
let _e886 = l_1[0u];
let _e889 = l_1[1u];
let _e894 = l_1[0u];
let _e895 = step(_e894, 0f);
param_241 = _e884;
param_242 = _e866;
let _e896 = buIn_f((&param_241), (&param_242));
param_243 = _e885;
param_244 = _e866;
let _e897 = buIn_f((&param_243), (&param_244));
let _e898 = buKey;
let _e900 = buSky;
let _e901 = ((_e898 * 0.75f) + _e900);
let _e902 = (vec3<f32>(0.75f, 0.66f, 0.47f) * _e901);
let _e903 = max(_e896, _e897);
phi_6098_ = 1f;
if (_e903 > 0f) {
param_245 = ((_e865 * 0.16f) + vec2<f32>(3f, 3f));
let _e907 = buFelt_f((&param_245));
phi_6098_ = _e907;
}
let _e909 = phi_6098_;
let _e910 = (vec3<f32>(0.16f, 0.08f, 0.04f) * _e901);
param_246 = max((abs(_e886) - 0.028f), (abs((_e889 - 1.18f)) - 1.24f));
param_247 = _e866;
let _e911 = buIn_f((&param_246), (&param_247));
(*boat) = vec4<f32>(_e910.x, _e910.y, _e910.z, max(_e903, _e911));
let _e922 = given.uMic;
param_248 = 0f;
param_249 = -0.06f;
param_250 = _e885;
let _e926 = buS3_f((&param_248), (&param_249), (&param_250));
let _e930 = (*boat);
if (_e895 > 0.5f) {
phi_6099_ = _e902;
} else {
phi_6099_ = (vec3<f32>(0.1f, 0.12f, 0.26f) * _e901);
}
let _e935 = phi_6099_;
let _e937 = l_1[0u];
let _e939 = l_1[1u];
param_251 = (_e885 + 0.1f);
param_252 = (((_e937 * 0.6f) + _e939) * 5f);
param_253 = 0.017f;
param_254 = _e866;
let _e942 = buStitch_f((&param_251), (&param_252), (&param_253), (&param_254));
let _e946 = mix(_e930.xyz, mix(((((mix(vec3<f32>(0.66f, 0.6f, 0.47f), vec3<f32>(0.5f, 0.15f, 0.08f), vec3(_e895)) * _e909) * _e901) * (1f + (0.5f * _e922))) * (0.75f + (0.25f * _e926))), _e935, vec3(_e942)), vec3(_e897));
(*boat)[0u] = _e946.x;
(*boat)[1u] = _e946.y;
(*boat)[2u] = _e946.z;
let _e953 = (*boat);
param_255 = 0f;
param_256 = -0.08f;
param_257 = _e884;
let _e957 = buS3_f((&param_255), (&param_256), (&param_257));
let _e962 = l_1[0u];
param_258 = (_e884 + 0.09f);
param_259 = (_e962 * 6f);
param_260 = 0.018f;
param_261 = _e866;
let _e964 = buStitch_f((&param_258), (&param_259), (&param_260), (&param_261));
let _e968 = mix(_e953.xyz, mix((((vec3<f32>(0.42f, 0.11f, 0.06f) * _e909) * _e901) * (0.75f + (0.25f * _e957))), _e902, vec3(_e964)), vec3(_e896));
(*boat)[0u] = _e968.x;
(*boat)[1u] = _e968.y;
(*boat)[2u] = _e968.z;
param_262 = (_e865 - ((_e860 * vec2<f32>(0.03f, -0.025f)) / _e864));
let _e975 = buSails_f((&param_262));
param_263 = 0.12f;
param_264 = -0.12f;
param_265 = _e975;
let _e976 = buS3_f((&param_263), (&param_264), (&param_265));
let _e978 = (1f - (0.5f * _e976));
let _e979 = (*p_7)[1u];
let _e981 = li[1u];
let _e982 = buH;
let _e983 = (*p_7)[1u];
let _e988 = (_e979 + (_e981 * clamp(((_e982 - _e983) * 3.3f), 0f, 1f)));
let _e989 = buH;
let _e992 = max(((_e989 + 0.075f) - _e988), 0.02f);
let _e993 = buH;
let _e998 = buZb;
let _e1001 = buLn;
let _e1003 = ((log((_e992 / _e998)) / _e1001) + 0.5f);
let _e1004 = (*p_7)[0u];
param_266 = _e1004;
param_267 = _e1003;
let _e1005 = buW_f((&param_266), (&param_267));
let _e1007 = (*p_7)[0u];
param_268 = _e1007;
param_269 = (_e1003 - _e1005);
let _e1008 = buW_f((&param_268), (&param_269));
phi_6122_ = 1f;
phi_6103_ = 0f;
phi_6102_ = 1i;
loop {
let _e1025 = phi_6122_;
let _e1027 = phi_6103_;
let _e1029 = phi_6102_;
local_16 = _e1027;
local_17 = _e1025;
if (_e1029 >= -1i) {
let _e1032 = (floor(((_e1003 - _e1008) + 0.5f)) + f32(_e1029));
let _e1033 = buZb;
let _e1034 = buLn;
let _e1038 = (_e1033 * exp((_e1034 * (_e1032 - 0.5f))));
let _e1039 = buLn;
let _e1041 = ((1.39f * _e1039) * _e1038);
param_270 = (_e1032 + 61f);
let _e1043 = hash11_f((&param_270));
let _e1044 = (*p_7)[0u];
let _e1059 = ((((_e1044 / _e1041) + (_e1043 * 7f)) + (0.5f * (_e1032 - (floor((_e1032 / 2f)) * 2f)))) + (0.18f * sin(((_e646 * 0.09f) + (_e1032 * 1.7f)))));
let _e1064 = (log((_e1038 * 13.333333f)) / log(((_e993 + 0.575f) * 13.333333f)));
param_271 = (1f - _e1064);
let _e1066 = band_f((&param_271));
let _e1068 = given.uCue;
let _e1069 = (1f - _e1068);
param_272 = ((_e1064 - (1.1f * _e1069)) * 5f);
let _e1073 = buBump_f((&param_272));
let _e1075 = (0.4f + _e688);
phi_6157_ = _e1025;
phi_6154_ = 0i;
loop {
let _e1084 = phi_6157_;
let _e1086 = phi_6154_;
local_20 = _e1084;
if (_e1086 < 2i) {
let _e1091 = vec2<f32>((floor((_e1059 - 0.5f)) + f32(_e1086)), (_e1032 + 40f));
id = _e1091;
param_273 = ((_e1091 * 1.37f) + vec2<f32>(3.1f, 3.1f));
let _e1094 = hash22_f((&param_273));
let _e1097 = fract((_e1094.yx * vec2<f32>(61.7f, 83.3f)));
h_4 = vec4<f32>(_e1094.x, _e1094.y, _e1097.x, _e1097.y);
let _e1103 = (*p_7)[0u];
let _e1105 = id[0u];
let _e1108 = h_4[1u];
let _e1114 = (_e1103 + ((((_e1105 + 0.5f) + ((_e1108 - 0.5f) * 0.14f)) - _e1059) * _e1041));
param_274 = _e1114;
param_275 = _e1032;
let _e1115 = buW_f((&param_274), (&param_275));
let _e1116 = buLn;
let _e1118 = h_4[2u];
let _e1124 = (_e1038 * exp((_e1116 * (_e1115 + ((_e1118 - 0.5f) * 0.12f)))));
let _e1125 = buLn;
let _e1129 = h_4[3u];
param_276 = 0.060000002f;
param_277 = 0.09f;
param_278 = _e1124;
let _e1133 = buS3_f((&param_276), (&param_277), (&param_278));
let _e1135 = (((((0.81f * _e1125) * _e1124) * (0.8f + (0.3f * _e1129))) * _e1133) + 0.00001f);
let _e1136 = h_4[2u];
buSpin = (_e1136 * 6.28f);
let _e1138 = buH;
let _e1141 = vec2<f32>(_e1114, ((_e1138 + 0.075f) - _e1124));
c_7 = _e1141;
let _e1142 = (*p_7)[0u];
let _e1144 = (vec2<f32>(_e1142, _e988) - _e1141);
let _e1153 = ((((_e1114 * 0.8f) * max((5.4f - (0.33f * _e1032)), 1.6f)) + (1.15f * _e1032)) - (_e646 * 0.42f));
let _e1158 = given.uHits;
let _e1159 = (1f - _e1158);
param_279 = ((length(((_e1141 - vec2<f32>((0.12f + (0.2f * sin((_e646 * 0.07f)))), (-0.16f + (0.08f * sin((_e646 * 0.053f)))))) * vec2<f32>(1f, 1.6f))) - (0.5f * _e1159)) * 10f);
let _e1163 = buBump_f((&param_279));
let _e1169 = h_4;
T_2 = (((vec2<f32>((0.5f * cos(_e1153)), sin(_e1153)) * (((0.13f + ((0.5f * _e1066) * _e1075)) * (0.15f + (0.85f * _e671))) + (0.18f * _e668))) + (((_e1169.xw - vec2<f32>(0.5f, 0.5f)) * 0.3f) * _e671)) + ((((vec2<f32>(0.2f, 0.5f) * _e1163) * 4f) * _e1158) * _e1159));
let _e1184 = T_2[1u];
T_2[1u] = (_e1184 + (((3.2f * _e1073) * _e1068) * _e1069));
let _e1186 = T_2;
let _e1191 = (_e1186 * min(1f, (0.7f / max(length(_e1186), 0.01f))));
T_2 = _e1191;
let _e1194 = sqrt((1f + dot(_e1191, _e1191)));
param_280 = _e1144;
param_281 = _e1135;
param_282 = _e1191;
param_283 = (((_e1191 / vec2(_e1194)) * 0.22f) + vec2<f32>(0f, 0.1f));
param_284 = _e644;
param_285 = (_e1084 * select(1f, _e978, (_e1032 < 0.5f)));
let _e1202 = buTry_f((&param_280), (&param_281), (&param_282), (&param_283), (&param_284), (&param_285));
if _e1202 {
let _e1204 = buA;
let _e1211 = clamp((0.5f + (((0.6f * _e1115) / max(_e1204, 0.1f)) * (0.3f + (0.7f * _e671)))), 0f, 1f);
let _e1213 = h_4[0u];
let _e1217 = id[0u];
h_4[0u] = fract(((((0.5f * _e1213) + (0.13f * _e1032)) + (0.3f * sin(((0.5f * _e1217) + (0.9f * _e1032))))) + 0.2f));
let _e1226 = h_4;
buHs = _e1226;
let _e1237 = pc_1[3u];
buGain = (((((((0.3f - (0.1f * _e671)) - (0.12f * _e668)) + (((1f + (0.6f * _e668)) * _e1211) * _e1211)) + ((0.6f * _e1237) * _e1075)) + (((0.6f * _e1066) * _e1211) * _e688)) + ((1.3f * _e1163) * _e1158)) + ((1.6f * _e1073) * _e1068));
let _e1252 = c_7[0u];
let _e1254 = mo[0u];
param_286 = ((_e1252 - _e1254) / (0.16f + (0.6f * _e992)));
let _e1259 = buBump_f((&param_286));
let _e1263 = given.uPad;
let _e1269 = T_2;
let _e1272 = h_4[2u];
param_287 = 0.05f;
param_288 = 0.4f;
param_289 = (((0.2f - (0.2f * _e671)) + dot(_e1269, vec2<f32>(0.2f, 0.9f))) + (0.25f * _e1272));
let _e1275 = buS3_f((&param_287), (&param_288), (&param_289));
buAdd = ((_e804.xyz * 0.5f) + ((vec3<f32>(0.75f, 0.9f, 1.15f) * ((_e1259 * ((0.4f + (0.6f * _e663)) + (0.4f * _e1263))) * _e1275)) * ((4f - _e651) - _e671)));
}
let _e1285 = (_e1144 + (vec2<f32>(((0.4f * _e664) - 0.2f), 0.05f) * _e1135));
let _e1286 = T_2;
param_290 = 1.35f;
param_291 = 0.9f;
param_292 = (length((_e1285 + ((_e1286 * dot(_e1286, _e1285)) / vec2((_e1194 + 1f))))) / _e1135);
let _e1295 = buS3_f((&param_290), (&param_291), (&param_292));
local_22 = (_e1084 * (1f - (0.62f * _e1295)));
continue;
} else {
break;
}
continuing {
let _e1755 = local_22;
phi_6157_ = _e1755;
phi_6154_ = (_e1086 + 1i);
}
}
phi_6160_ = _e1027;
if (_e1032 > 0.5f) {
let _e1301 = buAll;
phi_6160_ = _e1301;
}
let _e1303 = phi_6160_;
local_21 = _e1303;
continue;
} else {
break;
}
continuing {
let _e1748 = local_20;
phi_6122_ = _e1748;
let _e1751 = local_21;
phi_6103_ = _e1751;
phi_6102_ = (_e1029 - 1i);
}
}
let _e1306 = local_16;
let _e1309 = (*boat)[3u];
(*boat)[3u] = (_e1309 * (1f - _e1306));
let _e1311 = buAll;
phi_2679_ = _e782;
if _e782 {
let _e1312 = (*p_7)[1u];
let _e1313 = buH;
phi_2679_ = (_e1312 > (_e1313 - 0.03f));
}
let _e1317 = phi_2679_;
phi_6134_ = 0f;
if _e1317 {
phi_6136_ = 0f;
phi_6104_ = 0i;
loop {
let _e1319 = phi_6136_;
let _e1321 = phi_6104_;
local_24 = _e1319;
if (_e1321 < 2i) {
let _e1323 = f32(_e1321);
let _e1324 = mix(0.092f, 0.125f, _e1323);
let _e1325 = (*p_7)[0u];
let _e1327 = (0.5f * _e1323);
let _e1329 = (((_e1325 / _e1324) + _e1327) + 0.31f);
let _e1330 = floor(_e1329);
param_293 = ((_e1330 + (37f * _e1323)) + 11f);
let _e1334 = hash11_f((&param_293));
let _e1335 = (*p_7)[0u];
let _e1348 = ((_e1335 + ((((_e1330 + 0.5f) + ((_e1334 - 0.5f) * 0.3f)) - _e1329) * _e1324)) + (0.008f * sin(((_e646 * 0.23f) + (_e1330 * 2.1f)))));
let _e1349 = mix(0.15f, 0.21f, _e1323);
let _e1350 = (*p_7)[1u];
let _e1351 = buH;
let _e1357 = ((((_e1350 - _e1351) / _e1349) + (_e1334 * 5f)) + (_e1323 * 0.3f));
let _e1358 = floor(_e1357);
param_294 = vec2<f32>((_e1330 + (9f * _e1323)), (_e1358 + 50f));
let _e1363 = hash22_f((&param_294));
let _e1366 = fract((_e1363.yx * vec2<f32>(61.7f, 83.3f)));
let _e1371 = vec4<f32>(_e1363.x, _e1363.y, _e1366.x, _e1366.y);
h_5 = _e1371;
let _e1372 = buH;
let _e1377 = (_e1372 + ((0.06f + (0.22f * _e1334)) * (1.1f - _e1327)));
let _e1378 = (*p_7)[1u];
let _e1381 = h_5[1u];
let _e1387 = (_e1378 + ((((_e1358 + 0.5f) + ((_e1381 - 0.5f) * 0.35f)) - _e1357) * _e1349));
let _e1389 = h_5[3u];
let _e1394 = h_5[2u];
let _e1400 = (((((_e1324 * (0.2f + (0.17f * _e1389))) * step(_e1394, 0.78f)) * _e757) * step(_e1377, _e1387)) + 0.00001f);
let _e1401 = (*p_7);
let _e1402 = vec2<f32>(_e1348, _e1387);
let _e1403 = (_e1401 - _e1402);
let _e1406 = h_5[3u];
let _e1411 = h_5[0u];
let _e1415 = given.uHits;
let _e1416 = (1f - _e1415);
T_3 = vec2<f32>(((0.5f + (0.4f * _e723)) * sin((((_e646 * (0.21f + (0.2f * _e1406))) + (_e1411 * 6.3f)) + ((3f * _e1416) * _e1415)))), 0.08f);
param_295 = _e1334;
let _e1423 = band_f((&param_295));
let _e1424 = h_5[2u];
buSpin = (_e1424 * 6.28f);
let _e1429 = T_3[0u];
T_3[0u] = (_e1429 * (1f - (0.4f * _e1323)));
let _e1433 = ((_e1311 < 0.5f) && (_e1400 > 0.002f));
phi_2908_ = _e1433;
if _e1433 {
let _e1434 = T_3;
param_296 = _e1403;
param_297 = _e1400;
param_298 = _e1434;
param_299 = ((_e1434 / vec2(sqrt((1f + dot(_e1434, _e1434))))) * 0.2f);
param_300 = _e644;
param_301 = (1f - (0.35f * _e1323));
let _e1443 = buTry_f((&param_296), (&param_297), (&param_298), (&param_299), (&param_300), (&param_301));
phi_2908_ = _e1443;
}
let _e1445 = phi_2908_;
if _e1445 {
buHs = _e1371;
let _e1452 = buH;
param_302 = ((length(((_e1403 + _e1402) - vec2<f32>(0f, (_e1452 + 0.2f)))) - (0.8f * _e1416)) * 5f);
let _e1460 = buBump_f((&param_302));
let _e1464 = given.uCue;
let _e1466 = buH;
param_303 = (((_e1387 - 0.5f) + ((0.5f - _e1466) * (1f - _e1464))) * 5f);
let _e1472 = buBump_f((&param_303));
buGain = ((((0.75f + ((1.2f * _e1423) * (0.4f + _e688))) + ((0.9f * _e1415) * _e1460)) + (_e1464 * _e1472)) * (1f - (0.3f * _e1323)));
buAdd = (_e804.xyz * 0.3f);
}
let _e1480 = (*p_7)[0u];
param_304 = (abs((_e1480 - _e1348)) - 0.0011f);
param_305 = _e644;
let _e1484 = buIn_f((&param_304), (&param_305));
let _e1485 = (*p_7)[1u];
local_23 = max(_e1319, (((_e1484 * step(_e1377, _e1485)) * _e757) * (0.75f - (0.3f * _e1323))));
continue;
} else {
break;
}
continuing {
let _e1762 = local_23;
phi_6136_ = _e1762;
phi_6104_ = (_e1321 + 1i);
}
}
let _e1767 = local_24;
phi_6134_ = _e1767;
}
let _e1495 = phi_6134_;
let _e1496 = (*p_7);
let _e1497 = mo;
let _e1498 = (_e1496 - _e1497);
d_4 = _e1498;
let _e1500 = (_e1498 / vec2(_e789));
let _e1501 = length(_e1500);
param_306 = (_e1500 * 14f);
let _e1510 = noise_f((&param_306));
let _e1512 = (min((length((_e1500 - vec2<f32>(0.86f, -0.62f))) - 0.2f), (length((_e1500 - vec2<f32>(0.98f, -0.36f))) - 0.13f)) + (0.03f * _e1510));
buSpin = 0.7f;
let _e1513 = (_e1501 < 1.1f);
let _e1515 = (_e1513 && (_e1512 > 0f));
phi_3051_ = _e1515;
if _e1515 {
param_307 = _e1498;
param_308 = _e789;
param_309 = vec2<f32>((0.14f * sin((_e646 * 0.05f))), (0.12f * cos((_e646 * 0.04f))));
param_310 = vec2<f32>(0f, 0f);
param_311 = _e644;
param_312 = 1f;
let _e1523 = buTry_f((&param_307), (&param_308), (&param_309), (&param_310), (&param_311), (&param_312));
phi_3051_ = _e1523;
}
let _e1525 = phi_3051_;
if _e1525 {
buMoon = 1f;
buHs = vec4<f32>(0.1f, 0.55f, 0.2f, 0.13f);
let _e1527 = given.uKeys;
param_313 = 0.1f;
param_314 = 0f;
param_315 = _e1512;
let _e1530 = buS3_f((&param_313), (&param_314), (&param_315));
buGain = ((0.85f + (0.2f * _e1527)) * (1f + (0.35f * _e1530)));
buTint = vec3<f32>(1f, 1f, 1f);
buShd = 1f;
buAdd = vec3<f32>(0.3f, 0.33f, 0.38f);
}
let _e1535 = ((_e1311 < 0.01f) && _e1513);
phi_3079_ = _e1535;
if _e1535 {
phi_3079_ = (_e754 >= 0f);
}
let _e1538 = phi_3079_;
if _e1538 {
param_316 = 0f;
param_317 = ((1.6f / _e640) / _e789);
param_318 = _e1512;
let _e1541 = buS3_f((&param_316), (&param_317), (&param_318));
let _e1542 = buAll;
buAll = (_e1542 * _e1541);
}
param_319 = 1.2f;
param_320 = 0.85f;
param_321 = (length((_e1498 - vec2<f32>(0.02f, -0.018f))) / _e789);
let _e1547 = buS3_f((&param_319), (&param_320), (&param_321));
let _e1551 = local_17;
let _e1553 = buAll;
if (_e1553 > 0.999f) {
return vec3<f32>(0f, 0f, 0f);
}
phi_6139_ = _e909;
if (_e903 <= 0f) {
let _e1556 = (*p_7);
param_322 = _e1556;
let _e1557 = buFelt_f((&param_322));
phi_6139_ = _e1557;
}
let _e1559 = phi_6139_;
phi_6137_ = mix(mix(vec3<f32>(0.03f, 0.055f, 0.15f), vec3<f32>(0.5f, 0.42f, 0.42f), _e718), vec3<f32>(0.13f, 0.026f, 0.045f), _e720);
phi_6125_ = 0f;
phi_6124_ = 0i;
loop {
let _e1563 = phi_6137_;
let _e1565 = phi_6125_;
let _e1567 = phi_6124_;
local_18 = _e1565;
local_19 = _e1563;
if (_e1567 < 2i) {
let _e1569 = f32(_e1567);
let _e1570 = (*p_7);
let _e1577 = buH;
a_6 = (_e1570 - vec2<f32>(((mix(0.62f, -0.66f, _e1569) * _e643) + (0.012f * sin((_e646 * 0.04f)))), (_e1577 + mix(0.27f, 0.13f, _e1569))));
let _e1585 = a_6[0u];
a_6[0u] = (_e1585 * (1f - (2f * _e1569)));
let _e1587 = a_6;
let _e1599 = a_6[1u];
let _e1601 = max(min(min((length(_e1587) - 0.06f), (length((_e1587 - vec2<f32>(0.072f, -0.014f))) - 0.045f)), (length((_e1587 + vec2<f32>(0.078f, 0.016f))) - 0.04f)), (-0.03f - _e1599));
param_323 = _e1601;
param_324 = _e644;
let _e1602 = buIn_f((&param_323), (&param_324));
param_325 = 0.012f;
param_326 = 0f;
param_327 = _e1601;
let _e1603 = buS3_f((&param_325), (&param_326), (&param_327));
let _e1612 = a_6[0u];
let _e1613 = a_6[1u];
param_328 = (_e1601 + 0.011f);
param_329 = ((_e1612 + (_e1613 * 0.5f)) * 34f);
param_330 = 0.0017f;
param_331 = _e644;
let _e1617 = buStitch_f((&param_328), (&param_329), (&param_330), (&param_331));
local_25 = mix((_e1563 * (1f - (0.4f * _e1603))), ((_e1563 * 1.75f) + vec3<f32>(0.012f, 0.012f, 0.012f)), vec3(_e1602));
local_26 = max(_e1565, (0.6f * _e1617));
continue;
} else {
break;
}
continuing {
let _e1774 = local_25;
phi_6137_ = _e1774;
let _e1777 = local_26;
phi_6125_ = _e1777;
phi_6124_ = (_e1567 + 1i);
}
}
let _e1621 = (_e1501 - 1f);
let _e1625 = clamp(floor(((_e1621 * 2.7777777f) + 0.5f)), 1f, 3f);
let _e1630 = d_4[1u];
let _e1632 = d_4[0u];
param_332 = ((_e1621 - (0.36f * _e1625)) * _e789);
param_333 = ((atan2(_e1630, (_e1632 + 0.00001f)) * 0.15915494f) * floor((16f + (9f * _e1625))));
param_334 = 0.0017f;
param_335 = _e644;
let _e1640 = buStitch_f((&param_332), (&param_333), (&param_334), (&param_335));
let _e1644 = given.uPad;
let _e1648 = given.uKeys;
let _e1655 = local_18;
let _e1657 = (*p_7);
let _e1658 = (_e1657 * vec2<f32>(8.695652f, 8.695652f));
param_336 = (floor(_e1658) + vec2<f32>(4f, 4f));
let _e1661 = hash22_f((&param_336));
sr = _e1661;
let _e1663 = sr[0u];
param_337 = (_e1663 * 3f);
let _e1665 = rot_f((&param_337));
let _e1672 = (_e1665 * (((fract(_e1658) - vec2<f32>(0.5f, 0.5f)) * 0.115f) - ((_e1661 - vec2<f32>(0.5f, 0.5f)) * 0.06f)));
so = _e1672;
let _e1674 = so[0u];
let _e1677 = so[1u];
param_338 = (min(abs(_e1674), abs(_e1677)) - 0.0017f);
param_339 = _e644;
let _e1681 = buIn_f((&param_338), (&param_339));
let _e1684 = sr[1u];
param_340 = 0.012f;
param_341 = 0.009f;
param_342 = (length(_e1672) + (0.005f * _e1684));
let _e1687 = buS3_f((&param_340), (&param_341), (&param_342));
let _e1689 = sr[1u];
param_343 = 2.3f;
param_344 = 2.6f;
param_345 = _e1501;
let _e1692 = buS3_f((&param_343), (&param_344), (&param_345));
let _e1694 = sr[0u];
let _e1698 = given.uHigh;
let _e1703 = (*p_7)[1u];
let _e1704 = buH;
let _e1711 = buKey;
let _e1713 = buSky;
let _e1715 = ((_e1711 * 1.05f) + (_e1713 * 1.1f));
let _e1717 = local_19;
let _e1721 = buL[2u];
let _e1730 = (*p_7)[1u];
let _e1731 = buH;
param_346 = 0.06f;
param_347 = 0f;
param_348 = (_e1730 - _e1731);
let _e1733 = buS3_f((&param_346), (&param_347), (&param_348));
param_349 = 0.09f;
param_350 = 0.075f;
param_351 = _e992;
let _e1737 = buS3_f((&param_349), (&param_350), (&param_351));
return ((((mix((((_e1717 * _e1559) * _e1715) * (0.6f + (0.4f * _e1721))), (mix(vec3<f32>(0.56f, 0.53f, 0.44f), vec3<f32>(0.24f, 0.16f, 0.24f), _e718) * _e1715), vec3(clamp(max((max(max(_e1655, ((_e1640 * (((0.75f - (0.17f * _e1625)) + (0.4f * _e1644)) + (0.5f * _e1648))) * (1f - _e757))), ((((_e1681 * _e1687) * step(0.62f, _e1689)) * _e1692) * ((0.35f + (0.4f * _e1694)) + (0.8f * _e1698)))) * clamp((((_e1703 - _e1704) * 90f) + 1f), 0f, 1f)), _e1495), 0f, 1f))) * (1f - (0.5f * _e1733))) * mix(0.25f, 1f, _e1737)) * (_e1551 * (1f - (0.5f * _e1547)))) * _e978);
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var boat_1: vec4<f32>;
var param_352: vec2<f32>;
var param_353: vec4<f32>;
var param_354: vec2<f32>;
var param_355: vec3<f32>;
var phi_6270_: vec3<f32>;
buSpin = 0f;
buCf = 0f;
buMoon = 0f;
buNear = 0f;
buAll = 0f;
buTop = 0f;
buGain = 1f;
buShd = 1f;
buPx = 1f;
let _e510 = given.uVar;
buSewn = (1f - _e510);
buTint = vec3<f32>(1f, 1f, 1f);
buAdd = vec3<f32>(0f, 0f, 0f);
buB = vec2<f32>(0f, 0f);
buT = vec2<f32>(0f, 0f);
buQ = vec2<f32>(0f, 0f);
buHs = vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f);
boat_1 = vec4<f32>(0f, 0f, 0f, 0f);
if (_e510 < 0.5f) {
let _e513 = (*p_8);
param_352 = _e513;
let _e514 = buSea_f((&param_352), (&param_353));
let _e515 = param_353;
boat_1 = _e515;
phi_6270_ = _e514;
} else {
let _e516 = (*p_8);
param_354 = _e516;
let _e517 = buTin_f((&param_354));
phi_6270_ = _e517;
}
let _e519 = phi_6270_;
let _e520 = buShd;
let _e521 = buKey;
buKey = (_e521 * _e520);
let _e523 = buShd;
let _e526 = buSky;
buSky = (_e526 * (0.3f + (0.7f * _e523)));
let _e528 = buMoon;
if (_e528 > 0.5f) {
let _e530 = buKey;
buKey = ((_e530 * 0.55f) + vec3<f32>(0.5f, 0.56f, 0.62f));
let _e533 = buSky;
buSky = (_e533 + vec3<f32>(0.12f, 0.12f, 0.12f));
buAdd = vec3<f32>(0f, 0f, 0f);
}
let _e535 = buFace_f();
let _e536 = buAlb;
let _e537 = buAdd;
let _e540 = buAlb;
let _e541 = buKey;
let _e542 = buB;
let _e545 = buL;
let _e552 = buSky;
let _e556 = buCf;
let _e557 = buTop;
let _e562 = buAlb;
let _e563 = buSky;
let _e566 = buTop;
let _e567 = buAll;
let _e571 = buNear;
let _e577 = buAll;
let _e580 = boat_1;
let _e583 = boat_1[3u];
param_355 = mix(mix(_e519, mix(((_e562 * _e563) * 0.4f), mix((_e540 * ((_e541 * (0.12f + (0.5f * clamp(dot(normalize((_e542 + vec2<f32>(0.001f, 0.001f))), _e545.xy), 0f, 1f)))) + (_e552 * 0.6f))), (_e535 + (_e536 * _e537)), vec3((_e556 / max(_e557, 0.01f)))), vec3((clamp((_e566 / max(_e567, 0.01f)), 0f, 1f) * (1f - clamp(_e571, 0f, 1f))))), vec3(_e577)), _e580.xyz, vec3(_e583));
let _e586 = screenOf_f((&param_355));
return _e586;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_356: f32;
var phi_6272_: f32;
let _e507 = given.uStand[0u];
param_356 = _e507;
let _e508 = rot_f((&param_356));
let _e509 = (*p_9);
(*p_9) = (_e508 * _e509);
let _e513 = given.uBend[0u];
if (_e513 > 1.5f) {
let _e515 = (6.2831855f / _e513);
let _e516 = (*p_9);
let _e517 = length(_e516);
if (_e517 > 0.00001f) {
let _e520 = (*p_9)[1u];
let _e522 = (*p_9)[0u];
phi_6272_ = atan2(_e520, _e522);
} else {
phi_6272_ = 0f;
}
let _e525 = phi_6272_;
let _e532 = abs(((_e525 - (floor((_e525 / _e515)) * _e515)) - (3.1415927f / _e513)));
(*p_9) = (vec2<f32>(cos(_e532), sin(_e532)) * _e517);
}
let _e539 = given.uBend[1u];
let _e541 = (*p_9);
let _e542 = (*p_9);
let _e547 = (*p_9);
(*p_9) = (_e547 * max(0.2f, (1f + ((0.55f * _e539) * dot(_e541, _e542)))));
let _e551 = given.uBend[2u];
let _e554 = (*p_9)[1u];
let _e557 = given.uTime;
let _e561 = (*p_9)[1u];
let _e569 = (*p_9)[0u];
let _e574 = (*p_9)[0u];
let _e583 = (*p_9);
(*p_9) = (_e583 + (vec2<f32>((sin(((_e554 * 9f) + (_e557 * 0.53f))) + (0.6f * sin(((_e561 * 21f) - (_e557 * 0.71f))))), (sin(((_e569 * 8f) - (_e557 * 0.47f))) + (0.6f * sin(((_e574 * 19f) + (_e557 * 0.67f)))))) * (0.02f * _e551)));
let _e585 = (*p_9);
let _e588 = given.uStand[3u];
let _e592 = given.uStand;
return ((_e585 / vec2(_e588)) + _e592.yz);
}
fn main_1() {
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var param_359: vec3<f32>;
var param_360: vec2<f32>;
var param_361: vec3<f32>;
var param_362: f32;
var param_363: vec3<f32>;
var param_364: vec2<f32>;
var phi_6035_: vec2<f32>;
var phi_6036_: vec3<f32>;
let _e512 = gl_FragCoord_1[0u];
let _e515 = given.uRes[1u];
let _e517 = gl_FragCoord_1[1u];
let _e519 = gl_FragCoord_1;
let _e524 = vec4<f32>(_e512, (_e515 - _e517), _e519.z, _e519.w).xy;
let _e526 = given.uRes;
let _e530 = ((_e524 - (_e526 * 0.5f)) / vec2(_e515));
let _e532 = given.uSize;
let _e535 = (_e530 / vec2((0.5f + _e532)));
let _e537 = given.uWorld;
let _e538 = (_e537 > 0.5f);
phi_6035_ = _e535;
if _e538 {
param_357 = _e535;
let _e539 = worldStand_f((&param_357));
phi_6035_ = _e539;
}
let _e541 = phi_6035_;
param_358 = _e541;
let _e542 = render_f((&param_358));
let _e543 = max(_e542, vec3<f32>(0f, 0f, 0f));
phi_6036_ = _e543;
if _e538 {
param_359 = _e543;
param_360 = _e530;
let _e544 = worldColour_f((&param_359), (&param_360));
phi_6036_ = _e544;
}
let _e546 = phi_6036_;
param_361 = _e546;
let _e548 = given.uHue;
param_362 = _e548;
let _e549 = hueShift_f((&param_361), (&param_362));
param_363 = _e549;
let _e550 = grade_f((&param_363));
let _e552 = given.uTime;
param_364 = (_e524 + vec2((fract(_e552) * 91.7f)));
let _e557 = hash21_f((&param_364));
let _e562 = clamp((_e550 + vec3(((_e557 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e562.x, _e562.y, _e562.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
