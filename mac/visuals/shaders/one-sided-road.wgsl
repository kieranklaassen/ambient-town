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
var<private> osG: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> osN: f32;
var<private> osM: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> osR: f32;
var<private> osD: vec2<f32>;
var<private> osF: vec2<f32>;
var<private> osP: vec2<f32>;
var<private> osW: f32;
var<private> osBuild: f32;
var<private> osIt: i32;
var<private> osId: f32;
var<private> osSize: vec3<f32>;
var<private> osFat: f32;
var<private> osB: vec4<f32>;
var<private> osTree: vec3<f32>;
var<private> osLamp: f32;
var<private> osQ: vec3<f32>;
var<private> osS: f32;
var<private> osU: f32;
var<private> osH: f32;
var<private> osLen: f32;
var<private> osR1_: f32;
var<private> osR2_: f32;
var<private> osDeep: f32;
var<private> osCut: f32;
var<private> osTop: f32;
var<private> osPx: f32;
var<private> osGlowK: f32;
var<private> osGlow: f32;
var<private> osInk: f32;
var<private> osSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e500 = (*p);
(*p) = fract((_e500 * vec2<f32>(105.354f, 406.228f)));
let _e503 = (*p);
let _e504 = (*p);
let _e507 = (*p);
(*p) = (_e507 + vec2(dot(_e503, (_e504 + vec2<f32>(47.04f, 47.04f)))));
let _e511 = (*p)[0u];
let _e513 = (*p)[1u];
return fract((_e511 * _e513));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*c);
let _e508 = (*c)[2u];
let _e512 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e500.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e512)) * _e508);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e502 = (*c_1);
let _e507 = (*c_1);
let _e513 = (*c_1)[2u];
let _e515 = (*c_1)[1u];
let _e518 = mix(vec4<f32>(_e502.z, _e502.y, -1f, 0.6666667f), vec4<f32>(_e507.y, _e507.z, 0f, -0.33333334f), vec4(step(_e513, _e515)));
q = _e518;
let _e521 = (*c_1)[0u];
let _e526 = (*c_1)[0u];
let _e531 = q[0u];
let _e532 = (*c_1)[0u];
r = mix(vec4<f32>(_e518.x, _e518.y, _e518.w, _e521), vec4<f32>(_e526, _e518.y, _e518.z, _e518.x), vec4(step(_e531, _e532)));
let _e537 = r[0u];
let _e539 = r[3u];
let _e541 = r[1u];
let _e543 = (_e537 - min(_e539, _e541));
let _e545 = r[2u];
let _e546 = r[3u];
let _e547 = r[1u];
let _e554 = r[0u];
let _e557 = r[0u];
return vec3<f32>(abs((_e545 + ((_e546 - _e547) / ((6f * _e543) + 0.000001f)))), (_e543 / (_e554 + 0.000001f)), _e557);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7004_: bool;
let _e504 = given.uCalm;
let _e505 = (_e504 <= 0f);
phi_7004_ = _e505;
if _e505 {
let _e507 = given.uPull;
phi_7004_ = (_e507 <= 0f);
}
let _e510 = phi_7004_;
if _e510 {
let _e511 = (*c_2);
return _e511;
}
let _e512 = (*c_2);
param = _e512;
let _e513 = gradeToHsv_f((&param));
h = _e513;
let _e515 = given.uArcMid;
let _e517 = given.uArcWide;
let _e519 = h[0u];
let _e527 = h[1u];
let _e530 = h[2u];
param_1 = vec3<f32>(fract((_e515 + (_e517 * sin((6.2831855f * (_e519 - 0.32f)))))), (_e527 * 0.9f), _e530);
let _e532 = gradeToRgb_f((&param_1));
let _e533 = (*c_2);
let _e535 = given.uPull;
(*c_2) = mix(_e533, _e532, vec3(_e535));
let _e538 = (*c_2);
let _e540 = (*c_2);
(*c_2) = mix(_e540, vec3(dot(_e538, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e504));
let _e544 = min(_e504, 0.5f);
let _e545 = (*c_2);
return ((_e545 * (1f - (0.2f * _e544))) + vec3((0.024f * _e544)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e501 = (*turn);
let _e502 = (_e501 * 6.2831855f);
let _e503 = cos(_e502);
let _e504 = (*c_3);
let _e506 = (*c_3);
let _e511 = (*c_3);
return (((_e504 * _e503) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e506) * sin(_e502))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e511)) * (1f - _e503)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e500 = (*c_4);
return dot(_e500, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7698_: f32;
var phi_7699_: vec3<f32>;
var phi_7700_: f32;
let _e504 = (*c_5);
let _e508 = given.uTouch[0u];
(*c_5) = (min(_e504, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e508)));
let _e512 = (*c_5);
let _e515 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e512, vec3((1f + (select(1.1f, 0.7f, (_e515 < 0f)) * _e515)))), vec3<f32>(0f, 0f, 0f));
let _e523 = (*c_5);
param_2 = _e523;
let _e524 = worldLight_f((&param_2));
let _e527 = given.uTouch[3u];
phi_7698_ = _e524;
if (_e527 > 0f) {
let _e529 = (*c_5);
(*c_5) = max((_e529 + vec3((_e527 * (1f - (2f * min(_e524, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e537 = (*c_5);
param_3 = _e537;
let _e538 = worldLight_f((&param_3));
phi_7698_ = _e538;
}
let _e540 = phi_7698_;
let _e542 = given.uToned;
if (_e542 > 0f) {
let _e544 = clamp(_e540, 0f, 1f);
if (_e544 < 0.5f) {
let _e548 = given.uTones[0i];
let _e551 = given.uTones[1i];
phi_7699_ = mix(_e548, _e551, vec3(smoothstep(0f, 0.5f, _e544)));
} else {
let _e557 = given.uTones[1i];
let _e560 = given.uTones[2i];
phi_7699_ = mix(_e557, _e560, vec3(smoothstep(0.5f, 1f, _e544)));
}
let _e565 = phi_7699_;
let _e566 = (*c_5);
(*c_5) = mix(_e566, _e565, vec3(_e542));
}
let _e569 = (*c_5);
param_4 = _e569;
let _e570 = worldLight_f((&param_4));
let _e572 = (*c_5);
let _e575 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e570), _e572, vec3((1f + (select(1.2f, 1f, (_e575 < 0f)) * _e575)))), vec3<f32>(0f, 0f, 0f));
let _e585 = given.uMist[3u];
if (_e585 > 0f) {
let _e588 = (*p_1)[1u];
let _e590 = clamp((0.5f + _e588), 0f, 1f);
let _e592 = given.uMistFrom;
if (_e592 < 0f) {
phi_7700_ = mix(1f, (1f - _e590), -(_e592));
} else {
phi_7700_ = mix(1f, _e590, _e592);
}
let _e599 = phi_7700_;
let _e600 = (*c_5);
let _e602 = given.uMist;
(*c_5) = mix(_e600, _e602.xyz, vec3(clamp((_e585 * mix(1f, (1.4f * _e599), abs(_e592))), 0f, 1f)));
}
let _e611 = (*c_5);
let _e613 = given.uEdge;
let _e614 = (*p_1);
return (_e611 * (1f - (_e613 * smoothstep(0.3f, 1.05f, length((_e614 * vec2<f32>(0.8f, 1.1f)))))));
}
fn osTri_f(k: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e500 = (*k);
let _e501 = (*k);
let _e503 = (*k);
return (_e500 * (((vec2<f32>(4f, -4f) * _e501) * _e503) + vec2<f32>(-3f, 3f)));
}
fn osGap_f(a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e501 = (*a);
let _e502 = (*b);
return (fract(((_e501 - _e502) + 0.5f)) - 0.5f);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_391_: bool;
var phi_398_: bool;
var phi_405_: bool;
let _e501 = (*uv)[0u];
let _e502 = (_e501 < 0f);
phi_391_ = _e502;
if !(_e502) {
let _e504 = (*uv)[0u];
phi_391_ = (_e504 > 1f);
}
let _e507 = phi_391_;
phi_398_ = _e507;
if !(_e507) {
let _e510 = (*uv)[1u];
phi_398_ = (_e510 < 0f);
}
let _e513 = phi_398_;
phi_405_ = _e513;
if !(_e513) {
let _e516 = (*uv)[1u];
phi_405_ = (_e516 > 1f);
}
let _e519 = phi_405_;
if _e519 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e520 = (*uv);
let _e521 = textureSample(uMapT, uMapS, _e520);
return _e521;
}
fn osKind_f(k_1: ptr<function, f32>) -> f32 {
var phi_7176_: f32;
var phi_7177_: f32;
var phi_7178_: f32;
var phi_7179_: f32;
let _e500 = (*k_1);
if (_e500 < 0.5f) {
let _e503 = given.uDrone;
phi_7179_ = _e503;
} else {
let _e504 = (*k_1);
if (_e504 < 1.5f) {
let _e507 = given.uPad;
phi_7178_ = _e507;
} else {
let _e508 = (*k_1);
if (_e508 < 2.5f) {
let _e511 = given.uTexture;
phi_7177_ = _e511;
} else {
let _e512 = (*k_1);
if (_e512 < 3.5f) {
let _e515 = given.uPhrase;
phi_7176_ = _e515;
} else {
let _e517 = given.uHits;
phi_7176_ = _e517;
}
let _e519 = phi_7176_;
phi_7177_ = _e519;
}
let _e521 = phi_7177_;
phi_7178_ = _e521;
}
let _e523 = phi_7178_;
phi_7179_ = _e523;
}
let _e525 = phi_7179_;
return _e525;
}
fn osBox_f(d: ptr<function, vec2<f32>>) -> f32 {
let _e500 = (*d);
let _e504 = (*d)[0u];
let _e506 = (*d)[1u];
return (length(max(_e500, vec2<f32>(0f, 0f))) + min(max(_e504, _e506), 0f));
}
fn osRoll_f(p_2: ptr<function, vec3<f32>>, k_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var q_1: vec2<f32>;
let _e505 = given.uOwn[6i];
if (_e505 > 0.5f) {
let _e507 = (*k_2);
param_5 = _e507;
let _e508 = osTri_f((&param_5));
(*k_2) = _e508;
}
let _e510 = (*k_2)[0u];
let _e512 = osP[0u];
let _e515 = (*k_2)[1u];
let _e517 = osP[1u];
let _e520 = (*k_2)[1u];
let _e521 = osP[0u];
let _e523 = (*k_2)[0u];
let _e524 = osP[1u];
osF = vec2<f32>(((_e510 * _e512) - (_e515 * _e517)), ((_e520 * _e521) + (_e523 * _e524)));
let _e528 = osR;
let _e531 = (*p_2)[1u];
let _e532 = vec2<f32>((_e528 - 1f), _e531);
q_1 = _e532;
let _e533 = osF;
let _e536 = osF[0u];
let _e538 = q_1[1u];
let _e541 = osF[1u];
let _e543 = q_1[0u];
return vec2<f32>(dot(_e533, _e532), ((_e536 * _e538) - (_e541 * _e543)));
}
fn osTurn_f(p_3: ptr<function, vec3<f32>>) -> vec2<f32> {
var k_3: vec2<f32>;
var j: vec2<f32>;
var phi_7180_: vec2<f32>;
var phi_7181_: f32;
let _e502 = (*p_3);
osR = (length(_e502.xz) + 0.0001f);
let _e506 = (*p_3);
let _e508 = osR;
osD = (_e506.zx / vec2(_e508));
let _e512 = osD[0u];
let _e514 = osD[0u];
let _e519 = sqrt(max((vec2<f32>((1f + _e512), (1f - _e514)) * 0.5f), vec2<f32>(0f, 0f)));
k_3 = _e519;
let _e521 = osD[1u];
j = (vec2((0.5f * abs(_e521))) / max(_e519, vec2<f32>(0.5f, 0.5f)));
let _e527 = osD[0u];
if (_e527 > 0f) {
let _e530 = k_3[0u];
let _e532 = j[0u];
phi_7180_ = vec2<f32>(_e530, _e532);
} else {
let _e535 = j[1u];
let _e537 = k_3[1u];
phi_7180_ = vec2<f32>(_e535, _e537);
}
let _e540 = phi_7180_;
k_3 = _e540;
let _e542 = k_3[0u];
let _e543 = osD[1u];
if (_e543 < 0f) {
let _e546 = k_3[1u];
phi_7181_ = -(_e546);
} else {
let _e549 = k_3[1u];
phi_7181_ = _e549;
}
let _e551 = phi_7181_;
return vec2<f32>(_e542, _e551);
}
fn osFarA_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
let _e504 = (*p_4);
param_6 = _e504;
let _e505 = osTurn_f((&param_6));
let _e506 = (*p_4);
param_7 = _e506;
param_8 = _e505;
let _e507 = osRoll_f((&param_7), (&param_8));
let _e509 = osW;
param_9 = (abs(_e507) - vec2<f32>(_e509, 0.03f));
let _e512 = osBox_f((&param_9));
return _e512;
}
fn osKnot_f(p_5: ptr<function, vec3<f32>>, k_4: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_10: vec3<f32>;
var x: vec2<f32>;
var q_2: vec2<f32>;
var m: vec2<f32>;
var phi_7212_: f32;
var phi_7210_: f32;
var phi_7211_: f32;
var phi_7209_: f32;
var phi_7213_: f32;
let _e505 = (*p_5);
param_10 = _e505;
let _e506 = osTurn_f((&param_10));
(*k_4) = _e506;
let _e508 = (*k_4)[0u];
let _e509 = (*k_4)[0u];
let _e511 = (*k_4)[0u];
let _e516 = (*k_4)[1u];
let _e517 = (*k_4)[1u];
let _e519 = (*k_4)[1u];
let _e525 = given.uOwn[6i];
let _e526 = (_e525 > 0.5f);
phi_7212_ = (_e516 * (3f - ((4f * _e517) * _e519)));
phi_7210_ = (_e508 * (((4f * _e509) * _e511) - 3f));
if _e526 {
let _e527 = (*k_4);
let _e528 = (*k_4);
let _e529 = (_e527 * _e528);
let _e530 = (*k_4);
x = (_e530 * ((((_e529 * 16f) - vec2<f32>(20f, 20f)) * _e529) + vec2<f32>(5f, 5f)));
let _e537 = x[0u];
let _e539 = x[1u];
phi_7212_ = _e539;
phi_7210_ = _e537;
}
let _e541 = phi_7212_;
let _e543 = phi_7210_;
let _e544 = (_e525 < -0.5f);
phi_7211_ = _e541;
phi_7209_ = _e543;
if _e544 {
let _e545 = (*k_4)[0u];
let _e546 = (*k_4)[1u];
phi_7211_ = _e546;
phi_7209_ = _e545;
}
let _e548 = phi_7211_;
let _e550 = phi_7209_;
let _e551 = osR;
let _e554 = (*p_5)[1u];
let _e555 = vec2<f32>((_e551 - 1f), _e554);
q_2 = _e555;
let _e556 = osR1_;
let _e558 = osR2_;
let _e560 = vec2<f32>((_e556 * _e550), (_e558 * _e548));
m = _e560;
let _e561 = osDeep;
let _e566 = dot((_e555 + vec2<f32>(0f, ((0.5f * _e561) - 0.04f))), _e560);
let _e572 = m[0u];
osCut = (((abs(_e566) / length(_e560)) + 0.07f) + (0.2f * abs(_e572)));
let _e577 = select(-1f, 1f, (_e566 > 0f));
let _e578 = osR1_;
let _e581 = osR2_;
if _e526 {
phi_7213_ = 2.5f;
} else {
phi_7213_ = select(1.5f, 0.5f, _e544);
}
let _e586 = phi_7213_;
osF = ((vec2<f32>((-(_e578) * _e548), (_e581 * _e550)) * _e586) * _e577);
let _e590 = q_2;
q_2 = (_e590 - (_e560 * _e577));
let _e593 = osF[0u];
let _e594 = osR;
let _e596 = (_e593 / max(_e594, 0.4f));
let _e599 = inverseSqrt((1f + (_e596 * _e596)));
let _e601 = osF[1u];
let _e602 = osR;
let _e604 = (_e601 / max(_e602, 0.4f));
let _e606 = q_2[0u];
let _e609 = q_2[1u];
return vec4<f32>((_e606 * _e599), (_e609 * inverseSqrt((1f + (_e604 * _e604)))), _e577, _e599);
}
fn osFarB_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var v: vec4<f32>;
var param_11: vec3<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e504 = (*p_6);
param_11 = _e504;
let _e505 = osKnot_f((&param_11), (&param_12));
v = _e505;
let _e507 = v[0u];
let _e509 = v[1u];
let _e510 = osDeep;
let _e515 = osW;
let _e516 = osDeep;
param_13 = (abs(vec2<f32>(_e507, (_e509 + (0.5f * _e510)))) - vec2<f32>(_e515, ((0.5f * _e516) + 0.03f)));
let _e521 = osBox_f((&param_13));
return _e521;
}
fn osStone_f(q_3: ptr<function, vec3<f32>>, len: ptr<function, f32>) -> f32 {
var phi_7214_: f32;
let _e502 = (*q_3)[2u];
let _e503 = abs(_e502);
let _e504 = osBuild;
let _e508 = (*len);
let _e509 = ((0.36f - (0.2f * max(_e504, 0f))) * _e508);
let _e510 = (-0.07f - _e509);
let _e512 = (*q_3)[1u];
let _e514 = max((_e510 - _e512), 0f);
let _e515 = osW;
let _e517 = (*q_3)[1u];
let _e522 = osW;
let _e525 = (*q_3)[1u];
let _e530 = osW;
let _e533 = (*q_3)[1u];
if (_e514 > 0f) {
let _e541 = (*q_3)[0u];
let _e544 = (*len);
let _e548 = osDeep;
let _e549 = osDeep;
phi_7214_ = ((abs(_e541) - _e509) - ((((0.1f * _e544) * _e514) * _e514) / (_e548 * _e549)));
} else {
let _e554 = (*q_3)[0u];
let _e555 = (*q_3)[1u];
phi_7214_ = (length(vec2<f32>(_e554, (_e555 - _e510))) - _e509);
}
let _e561 = phi_7214_;
let _e562 = osW;
let _e565 = (*q_3)[1u];
let _e567 = (*q_3)[1u];
let _e570 = osDeep;
return min(min(max(max((_e503 - _e515), (abs((_e517 + 0.01f)) - 0.045f)), -(max(((_e503 - _e522) + 0.04f), -(_e525)))), max(((_e503 - _e530) - 0.01f), (abs((_e533 + 0.05f)) - 0.008f))), max(max(((_e503 - _e562) + 0.015f), max((_e565 + 0.04f), ((-0.07f - _e567) - _e570))), -(_e561)));
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e502 = (*p_7);
param_14 = _e502;
let _e503 = hash21_f((&param_14));
let _e504 = (*p_7);
param_15 = ((_e504 + vec2(_e503)) + vec2<f32>(17.3f, 17.3f));
let _e508 = hash21_f((&param_15));
return vec2<f32>(_e503, _e508);
}
fn osPlot_f(c_6: ptr<function, f32>, len_1: ptr<function, f32>, up: ptr<function, f32>, u: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_16: vec2<f32>;
var a_1: vec3<f32>;
var s: vec3<f32>;
var w: vec2<f32>;
var g: vec2<f32>;
var param_17: vec2<f32>;
var t: vec3<f32>;
var phi_7182_: vec3<f32>;
var phi_7185_: f32;
var phi_7184_: f32;
var phi_7186_: f32;
let _e511 = (*u);
let _e512 = abs(_e511);
let _e513 = (*u);
let _e515 = select(0f, 1f, (_e513 < 0f));
let _e516 = (*up);
let _e517 = osW;
let _e518 = osG;
osIt = 0i;
let _e522 = (*c_6);
osId = floor(_e522);
let _e524 = osId;
param_16 = vec2<f32>((_e524 + 3f), ((_e515 * 7f) + 1f));
let _e529 = hash22_f((&param_16));
h_1 = _e529;
let _e530 = (*c_6);
let _e534 = h_1[0u];
let _e537 = (*len_1);
let _e539 = (*up);
let _e540 = osBuild;
let _e543 = h_1[1u];
let _e550 = osW;
let _e551 = osG;
let _e555 = h_1[1u];
a_1 = vec3<f32>((((fract(_e530) - 0.45f) - (0.1f * _e534)) * _e537), (_e539 + (0.3f * max(((-1.6f * _e540) - (0.6f * _e543)), 0f))), ((_e512 - 0.15f) - (max(((_e550 / _e551) - 0.25f), 0f) * _e555)));
let _e559 = h_1[0u];
if (_e559 > 0.5f) {
let _e561 = a_1;
phi_7182_ = _e561.zyx;
} else {
let _e563 = a_1;
phi_7182_ = _e563;
}
let _e565 = phi_7182_;
a_1 = _e565;
let _e566 = h_1[1u];
let _e568 = fract((_e566 * 5f));
let _e570 = select(9f, 0f, (_e568 < 0.7f));
let _e575 = h_1[1u];
let _e578 = h_1[0u];
let _e583 = osBuild;
let _e585 = h_1[1u];
let _e590 = vec3<f32>((0.038f + (0.024f * _e575)), ((0.075f + (0.05f * fract((_e578 * 7f)))) * (1f + (max(_e583, 0f) * (0.4f + _e585)))), 0.034f);
s = _e590;
osSize = _e590;
w = (abs(_e565.xz) - _e590.xz);
let _e596 = w[0u];
let _e598 = w[1u];
let _e600 = (max(_e596, _e598) + _e570);
let _e602 = a_1[1u];
let _e604 = a_1[2u];
let _e609 = s[1u];
let _e611 = (((_e602 + (0.8f * abs(_e604))) - _e609) * 0.78f);
let _e620 = a_1[0u];
let _e622 = s[0u];
let _e626 = a_1[2u];
let _e630 = a_1[1u];
let _e631 = s[1u];
let _e638 = a_1[0u];
let _e639 = abs(_e638);
let _e641 = given.uTime;
let _e642 = h_1[0u];
let _e645 = a_1[0u];
let _e650 = a_1[1u];
let _e656 = a_1[1u];
let _e661 = a_1[2u];
let _e665 = osFat;
let _e668 = osFat;
let _e670 = a_1[0u];
let _e681 = a_1[2u];
let _e685 = a_1[1u];
let _e692 = (*c_6);
let _e693 = (_e692 + 0.5f);
let _e694 = osN;
let _e698 = (_e693 - (floor((_e693 / _e694)) * _e694));
let _e701 = (*len_1);
let _e702 = ((fract(_e698) - 0.5f) * _e701);
param_17 = vec2<f32>(floor(_e698), (_e515 + 40f));
let _e706 = hash22_f((&param_17));
g = _e706;
let _e708 = g[1u];
let _e710 = fract((_e708 * 11f));
if (_e710 < 0.5f) {
if (_e710 < 0.25f) {
let _e714 = osB[0u];
phi_7185_ = _e714;
} else {
let _e716 = osB[1u];
phi_7185_ = _e716;
}
let _e718 = phi_7185_;
phi_7186_ = _e718;
} else {
if (_e710 < 0.75f) {
let _e721 = osB[2u];
phi_7184_ = _e721;
} else {
let _e723 = osB[3u];
phi_7184_ = _e723;
}
let _e725 = phi_7184_;
phi_7186_ = _e725;
}
let _e727 = phi_7186_;
let _e729 = g[0u];
let _e734 = g[1u];
let _e740 = vec3<f32>((0.02f + (0.012f * fract((_e729 * 31f)))), ((0.05f + (0.04f * _e734)) + (0.04f * _e727)), 0f).xyx;
s = _e740;
osTree = _e740;
let _e741 = (*up);
let _e743 = s[1u];
let _e746 = osW;
let _e747 = osG;
let _e750 = g[0u];
let _e759 = s[0u];
let _e762 = g[0u];
let _e767 = (*up);
let _e770 = vec3<f32>(_e702, (_e767 - 0.095f), (_e512 - 0.082f));
t = _e770;
let _e771 = g[0u];
let _e775 = osFat;
let _e778 = select(9f, 0f, (((_e771 > 0.66f) && (_e515 > 0.5f)) && (_e775 < 0.001f)));
osLamp = (length((_e770 + vec3<f32>(0f, 0f, 0.012f))) + _e778);
let _e783 = t[0u];
let _e786 = t[2u];
let _e792 = t[1u];
let _e794 = osLamp;
return min(min(min(min(min(min(max(_e516, (_e512 - (_e517 / _e518))), max(_e600, _e611)), max((_e600 - 0.01f), (abs(_e611) - 0.006f))), (max((max(abs((_e620 - (_e622 * 0.5f))), abs(_e626)) - 0.008f), (abs((_e630 - _e631)) - 0.026f)) + _e570)), (select(9f, 0f, ((_e568 > 0.7f) && (_e568 < 0.84f))) + (0.8f * min(max(max(max((_e639 - 0.056f), (abs((_e656 - 0.052f)) - 0.02f)), ((abs((_e661 + ((0.012f * sin(((_e641 + (_e642 * 40f)) + (_e645 * 30f)))) * clamp((1f - (_e650 * 12f)), 0f, 1f)))) - 0.0015f) - _e665)), ((0.005f - _e668) - (abs((fract(((_e670 * 36f) + 0.5f)) - 0.5f)) * 0.027777778f))), max((max(abs((_e639 - 0.062f)), abs(_e681)) - 0.002f), (_e685 - 0.08f)))))), ((((length((vec3<f32>(_e702, ((_e741 + 0.01f) - _e743), ((_e512 - 0.125f) - (((_e746 / _e747) - 0.17f) * fract((_e750 * 13f))))) / _e740)) - 1f) * _e759) * 0.9f) + select(9f, 0f, (_e762 < 0.66f)))), min(max(((max(abs(_e783), abs(_e786)) - 0.0022f) + _e778), _e792), (_e794 - 0.008f)));
}
fn osFace_f(q_4: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e500 = (*q_4);
let _e501 = (*q_4);
let _e503 = (*q_4);
let _e505 = (*q_4);
let _e507 = (*q_4);
(*q_4) = (_e507 * (((_e500 * _e501) * _e503) * _e505));
let _e509 = (*q_4);
return normalize((_e509 + vec3<f32>(0f, 0.00001f, 0f)));
}
fn osBox3_f(d_1: ptr<function, vec3<f32>>) -> f32 {
let _e500 = (*d_1);
let _e504 = (*d_1)[0u];
let _e506 = (*d_1)[1u];
let _e508 = (*d_1)[2u];
return (length(max(_e500, vec3<f32>(0f, 0f, 0f))) + min(max(_e504, max(_e506, _e508)), 0f));
}
fn osPlotIs_f(c_7: ptr<function, f32>, len_2: ptr<function, f32>, up_1: ptr<function, f32>, u_1: ptr<function, f32>) -> f32 {
var h_2: vec2<f32>;
var param_18: vec2<f32>;
var a_2: vec3<f32>;
var s_1: vec3<f32>;
var w_1: vec2<f32>;
var g_1: vec2<f32>;
var param_19: vec2<f32>;
var t_1: vec3<f32>;
var phi_7190_: vec3<f32>;
var phi_7192_: f32;
var phi_7195_: f32;
var phi_7196_: f32;
var phi_7202_: f32;
var phi_7198_: f32;
var phi_7197_: f32;
var phi_7199_: f32;
var phi_7204_: f32;
var phi_7205_: f32;
let _e511 = (*u_1);
let _e512 = abs(_e511);
let _e513 = (*u_1);
let _e515 = select(0f, 1f, (_e513 < 0f));
let _e516 = (*up_1);
let _e517 = osW;
let _e518 = osG;
let _e521 = max(_e516, (_e512 - (_e517 / _e518)));
osIt = 0i;
let _e522 = (*c_7);
osId = floor(_e522);
let _e524 = osId;
param_18 = vec2<f32>((_e524 + 3f), ((_e515 * 7f) + 1f));
let _e529 = hash22_f((&param_18));
h_2 = _e529;
let _e530 = (*c_7);
let _e534 = h_2[0u];
let _e537 = (*len_2);
let _e539 = (*up_1);
let _e540 = osBuild;
let _e543 = h_2[1u];
let _e550 = osW;
let _e551 = osG;
let _e555 = h_2[1u];
a_2 = vec3<f32>((((fract(_e530) - 0.45f) - (0.1f * _e534)) * _e537), (_e539 + (0.3f * max(((-1.6f * _e540) - (0.6f * _e543)), 0f))), ((_e512 - 0.15f) - (max(((_e550 / _e551) - 0.25f), 0f) * _e555)));
let _e559 = h_2[0u];
if (_e559 > 0.5f) {
let _e561 = a_2;
phi_7190_ = _e561.zyx;
} else {
let _e563 = a_2;
phi_7190_ = _e563;
}
let _e565 = phi_7190_;
a_2 = _e565;
let _e566 = h_2[1u];
let _e568 = fract((_e566 * 5f));
let _e570 = select(9f, 0f, (_e568 < 0.7f));
let _e575 = h_2[1u];
let _e578 = h_2[0u];
let _e583 = osBuild;
let _e585 = h_2[1u];
let _e590 = vec3<f32>((0.038f + (0.024f * _e575)), ((0.075f + (0.05f * fract((_e578 * 7f)))) * (1f + (max(_e583, 0f) * (0.4f + _e585)))), 0.034f);
s_1 = _e590;
osSize = _e590;
w_1 = (abs(_e565.xz) - _e590.xz);
let _e596 = w_1[0u];
let _e598 = w_1[1u];
let _e600 = (max(_e596, _e598) + _e570);
let _e602 = a_2[1u];
let _e604 = a_2[2u];
let _e609 = s_1[1u];
let _e611 = (((_e602 + (0.8f * abs(_e604))) - _e609) * 0.78f);
let _e612 = max(_e600, _e611);
phi_7192_ = _e521;
if (_e612 < _e521) {
osIt = 1i;
let _e614 = a_2;
osQ = _e614;
phi_7192_ = _e612;
}
let _e616 = phi_7192_;
let _e620 = max((_e600 - 0.01f), (abs(_e611) - 0.006f));
phi_7195_ = _e616;
if (_e620 < _e616) {
osIt = 2i;
let _e622 = a_2;
osQ = _e622;
phi_7195_ = _e620;
}
let _e624 = phi_7195_;
let _e626 = a_2[0u];
let _e628 = s_1[0u];
let _e632 = a_2[2u];
let _e636 = a_2[1u];
let _e637 = s_1[1u];
let _e642 = (max((max(abs((_e626 - (_e628 * 0.5f))), abs(_e632)) - 0.008f), (abs((_e636 - _e637)) - 0.026f)) + _e570);
phi_7196_ = _e624;
if (_e642 < _e624) {
osIt = 6i;
let _e644 = a_2;
osQ = _e644;
phi_7196_ = _e642;
}
let _e646 = phi_7196_;
let _e647 = a_2[0u];
let _e648 = abs(_e647);
let _e650 = given.uTime;
let _e651 = h_2[0u];
let _e654 = a_2[0u];
let _e659 = a_2[1u];
let _e665 = a_2[1u];
let _e670 = a_2[2u];
let _e674 = osFat;
let _e677 = osFat;
let _e679 = a_2[0u];
let _e690 = a_2[2u];
let _e694 = a_2[1u];
let _e699 = (select(9f, 0f, ((_e568 > 0.7f) && (_e568 < 0.84f))) + (0.8f * min(max(max(max((_e648 - 0.056f), (abs((_e665 - 0.052f)) - 0.02f)), ((abs((_e670 + ((0.012f * sin(((_e650 + (_e651 * 40f)) + (_e654 * 30f)))) * clamp((1f - (_e659 * 12f)), 0f, 1f)))) - 0.0015f) - _e674)), ((0.005f - _e677) - (abs((fract(((_e679 * 36f) + 0.5f)) - 0.5f)) * 0.027777778f))), max((max(abs((_e648 - 0.062f)), abs(_e690)) - 0.002f), (_e694 - 0.08f)))));
phi_7202_ = _e646;
if (_e699 < _e646) {
osIt = 9i;
let _e701 = a_2;
osQ = _e701;
phi_7202_ = _e699;
}
let _e703 = phi_7202_;
let _e704 = (*c_7);
let _e705 = (_e704 + 0.5f);
let _e706 = osN;
let _e710 = (_e705 - (floor((_e705 / _e706)) * _e706));
let _e713 = (*len_2);
let _e714 = ((fract(_e710) - 0.5f) * _e713);
param_19 = vec2<f32>(floor(_e710), (_e515 + 40f));
let _e718 = hash22_f((&param_19));
g_1 = _e718;
let _e720 = g_1[1u];
let _e722 = fract((_e720 * 11f));
if (_e722 < 0.5f) {
if (_e722 < 0.25f) {
let _e726 = osB[0u];
phi_7198_ = _e726;
} else {
let _e728 = osB[1u];
phi_7198_ = _e728;
}
let _e730 = phi_7198_;
phi_7199_ = _e730;
} else {
if (_e722 < 0.75f) {
let _e733 = osB[2u];
phi_7197_ = _e733;
} else {
let _e735 = osB[3u];
phi_7197_ = _e735;
}
let _e737 = phi_7197_;
phi_7199_ = _e737;
}
let _e739 = phi_7199_;
let _e741 = g_1[0u];
let _e746 = g_1[1u];
let _e752 = vec3<f32>((0.02f + (0.012f * fract((_e741 * 31f)))), ((0.05f + (0.04f * _e746)) + (0.04f * _e739)), 0f).xyx;
s_1 = _e752;
osTree = _e752;
let _e753 = (*up_1);
let _e755 = s_1[1u];
let _e758 = osW;
let _e759 = osG;
let _e762 = g_1[0u];
let _e767 = vec3<f32>(_e714, ((_e753 + 0.01f) - _e755), ((_e512 - 0.125f) - (((_e758 / _e759) - 0.17f) * fract((_e762 * 13f)))));
t_1 = _e767;
let _e771 = s_1[0u];
let _e774 = g_1[0u];
let _e777 = ((((length((_e767 / _e752)) - 1f) * _e771) * 0.9f) + select(9f, 0f, (_e774 < 0.66f)));
phi_7204_ = _e703;
if (_e777 < _e703) {
osIt = 3i;
let _e779 = t_1;
osQ = _e779;
phi_7204_ = _e777;
}
let _e781 = phi_7204_;
let _e782 = (*up_1);
let _e785 = vec3<f32>(_e714, (_e782 - 0.095f), (_e512 - 0.082f));
t_1 = _e785;
let _e786 = g_1[0u];
let _e790 = osFat;
let _e793 = select(9f, 0f, (((_e786 > 0.66f) && (_e515 > 0.5f)) && (_e790 < 0.001f)));
osLamp = (length((_e785 + vec3<f32>(0f, 0f, 0.012f))) + _e793);
let _e798 = t_1[0u];
let _e801 = t_1[2u];
let _e807 = t_1[1u];
let _e809 = osLamp;
let _e811 = min(max(((max(abs(_e798), abs(_e801)) - 0.0022f) + _e793), _e807), (_e809 - 0.008f));
phi_7205_ = _e781;
if (_e811 < _e781) {
osIt = 5i;
let _e813 = osLamp;
osQ = vec3(_e813);
phi_7205_ = _e811;
}
let _e816 = phi_7205_;
return _e816;
}
fn osRound_f(k_5: ptr<function, vec2<f32>>) -> f32 {
let _e501 = (*k_5)[1u];
let _e503 = (*k_5)[0u];
let _e505 = (_e501 / (1f + _e503));
let _e506 = (_e505 * _e505);
return (_e505 * (0.63338f + (_e506 * ((0.05028f * _e506) - 0.18366f))));
}
fn osIsA_f(p_8: ptr<function, vec3<f32>>) -> f32 {
var param_20: vec3<f32>;
var q_5: vec2<f32>;
var param_21: vec3<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: vec3<f32>;
var phi_7207_: f32;
var phi_7208_: f32;
let _e512 = (*p_8);
param_20 = _e512;
let _e513 = osTurn_f((&param_20));
let _e514 = (*p_8);
param_21 = _e514;
param_22 = _e513;
let _e515 = osRoll_f((&param_21), (&param_22));
q_5 = _e515;
param_23 = _e513;
let _e516 = osRound_f((&param_23));
let _e520 = q_5[1u];
osS = ((0.25f + (0.5f * _e516)) + select(0f, 0.5f, (_e520 < 0f)));
let _e524 = q_5[1u];
if (_e524 < 0f) {
let _e527 = q_5[0u];
phi_7207_ = -(_e527);
} else {
let _e530 = q_5[0u];
phi_7207_ = _e530;
}
let _e532 = phi_7207_;
osU = _e532;
let _e533 = q_5[1u];
osH = abs(_e533);
let _e535 = osN;
let _e537 = osR;
osLen = ((12.566371f / _e535) * _e537);
let _e539 = osS;
let _e540 = osN;
let _e542 = osLen;
let _e543 = osG;
let _e545 = osH;
let _e547 = osG;
let _e549 = osU;
let _e550 = osG;
param_24 = (_e539 * _e540);
param_25 = (_e542 / _e543);
param_26 = ((_e545 - 0.03f) / _e547);
param_27 = (_e549 / _e550);
let _e552 = osPlotIs_f((&param_24), (&param_25), (&param_26), (&param_27));
let _e553 = osG;
let _e554 = (_e552 * _e553);
let _e555 = osG;
let _e556 = osLamp;
osLamp = (_e556 * _e555);
let _e558 = osS;
param_28 = _e558;
let _e560 = given.uLoop;
param_29 = _e560;
let _e561 = osGap_f((&param_28), (&param_29));
let _e564 = osR;
let _e566 = osG;
let _e568 = osH;
let _e570 = osG;
let _e574 = osG;
let _e576 = osU;
let _e577 = osG;
let _e580 = vec3<f32>((((_e561 * 12.566371f) * _e564) / _e566), (((_e568 - 0.067f) - (0.037f * (_e570 - 1f))) / _e574), ((_e576 / _e577) - 0.03f));
param_30 = (abs(_e580) - vec3<f32>(0.06f, 0.027f, 0.017f));
let _e583 = osBox3_f((&param_30));
let _e585 = osG;
let _e586 = ((_e583 - 0.005f) * _e585);
phi_7208_ = _e554;
if (_e586 < _e554) {
osIt = 4i;
osQ = _e580;
phi_7208_ = _e586;
}
let _e589 = phi_7208_;
return _e589;
}
fn osIsB_f(p_9: ptr<function, vec3<f32>>) -> f32 {
var v_1: vec4<f32>;
var param_31: vec3<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec3<f32>;
var param_35: f32;
var l: vec3<f32>;
var b_1: vec3<f32>;
var param_36: vec3<f32>;
var phi_7215_: f32;
var phi_7216_: f32;
var phi_7217_: f32;
var phi_7219_: f32;
let _e509 = (*p_9);
param_31 = _e509;
let _e510 = osKnot_f((&param_31), (&param_32));
let _e511 = param_32;
v_1 = _e510;
param_33 = _e511;
let _e512 = osRound_f((&param_33));
let _e515 = v_1[2u];
osS = fract(((0.5f * _e512) + select(0f, 0.5f, (_e515 < 0f))));
let _e521 = v_1[0u];
osU = _e521;
let _e523 = v_1[1u];
osH = _e523;
let _e524 = osM;
let _e527 = osR;
let _e530 = v_1[3u];
osLen = (((12.566371f / _e524) * _e527) / _e530);
let _e532 = osS;
let _e533 = osM;
let _e534 = (_e532 * _e533);
let _e535 = v_1[0u];
let _e539 = osLen;
let _e541 = osH;
let _e542 = osU;
param_34 = vec3<f32>(((fract(_e534) - 0.5f) * _e539), _e541, _e542);
let _e544 = osLen;
param_35 = _e544;
let _e545 = osStone_f((&param_34), (&param_35));
osIt = 0i;
osQ = vec3<f32>(0f, 0f, 0f);
let _e546 = osH;
let _e548 = osW;
let _e551 = osH;
let _e555 = max((_e546 - 0.005f), max(((abs(_e535) - _e548) + 0.03f), (-0.02f - _e551)));
phi_7215_ = _e545;
if (_e555 < _e545) {
osIt = 8i;
osQ = vec3<f32>(0f, 0f, 0f);
phi_7215_ = _e555;
}
let _e558 = phi_7215_;
let _e559 = (_e534 + 0.5f);
let _e560 = osM;
let _e564 = (_e559 - (floor((_e559 / _e560)) * _e560));
osId = floor(_e564);
let _e568 = osLen;
let _e570 = osH;
let _e572 = osU;
let _e573 = osId;
let _e581 = osW;
let _e584 = vec3<f32>(((fract(_e564) - 0.5f) * _e568), (_e570 - 0.115f), ((((_e572 * ((_e573 - (floor((_e573 / 2f)) * 2f)) - 0.5f)) * 2f) - _e581) + 0.02f));
l = _e584;
let _e586 = l[0u];
osTop = _e586;
osLamp = length(_e584);
let _e592 = l[1u];
let _e597 = osLamp;
let _e600 = (0.6f * min(max((length(_e584.xz) - 0.002f), (abs((_e592 + 0.06f)) - 0.06f)), (_e597 - 0.009f)));
phi_7216_ = _e558;
if (_e600 < _e558) {
osIt = 5i;
let _e602 = osLamp;
osQ = vec3(_e602);
phi_7216_ = _e600;
}
let _e605 = phi_7216_;
let _e606 = osS;
let _e609 = given.uLoop;
let _e613 = osLen;
let _e615 = osM;
let _e618 = osH;
let _e621 = given.uTime;
let _e626 = osU;
let _e627 = vec3<f32>(((((fract(((_e606 * 5f) - _e609)) - 0.5f) * _e613) * _e615) * 0.2f), ((_e618 - 0.014f) - (0.002f * sin((_e621 * 0.9f)))), _e626);
b_1 = _e627;
let _e629 = b_1[0u];
let _e630 = (_e629 * 6.25f);
let _e636 = max((0.052f * (1f - (((_e630 * _e630) * _e630) * _e630))), 0f);
let _e638 = b_1[2u];
let _e641 = b_1[0u];
let _e646 = b_1[1u];
let _e653 = b_1[2u];
let _e657 = b_1[0u];
let _e661 = b_1[1u];
param_36 = (abs((_e627 - vec3<f32>(-0.045f, 0.024f, 0f))) - vec3<f32>(0.06f, 0.032f, 0.03f));
let _e670 = osBox3_f((&param_36));
let _e672 = min((max(max(max((abs(_e638) - _e636), (abs(_e641) - 0.16f)), ((abs(_e646) - 0.022f) - ((_e629 * 0.087500006f) * _e630))), -(max(max(((abs(_e653) - _e636) + 0.007f), (abs(_e657) - 0.145f)), (0.006f - _e661)))) * 0.8f), (_e670 - 0.003f));
phi_7217_ = _e605;
if (_e672 < _e605) {
osIt = 7i;
osQ = _e627;
phi_7217_ = _e672;
}
let _e675 = phi_7217_;
let _e676 = (_e627 - vec3<f32>(0.115f, 0.08f, 0f));
l = _e676;
let _e677 = length(_e676);
let _e681 = l[1u];
let _e687 = min(max((length(_e676.xz) - 0.0025f), (abs((_e681 + 0.045f)) - 0.045f)), (_e677 - 0.012f));
phi_7219_ = _e675;
if (_e687 < _e675) {
osIt = 5i;
osQ = vec3(-(_e677));
phi_7219_ = _e687;
}
let _e692 = phi_7219_;
let _e693 = osLamp;
let _e695 = osId;
osId = select(_e695, 3f, (_e677 < _e693));
let _e697 = osLamp;
osLamp = min(_e697, _e677);
return _e692;
}
fn osMapB_f(p_10: ptr<function, vec3<f32>>) -> f32 {
var v_2: vec4<f32>;
var param_37: vec3<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec3<f32>;
var param_41: f32;
var l_1: vec3<f32>;
var b_2: vec3<f32>;
var param_42: vec3<f32>;
let _e509 = (*p_10);
param_37 = _e509;
let _e510 = osKnot_f((&param_37), (&param_38));
let _e511 = param_38;
v_2 = _e510;
param_39 = _e511;
let _e512 = osRound_f((&param_39));
let _e515 = v_2[2u];
osS = fract(((0.5f * _e512) + select(0f, 0.5f, (_e515 < 0f))));
let _e521 = v_2[0u];
osU = _e521;
let _e523 = v_2[1u];
osH = _e523;
let _e524 = osM;
let _e527 = osR;
let _e530 = v_2[3u];
osLen = (((12.566371f / _e524) * _e527) / _e530);
let _e532 = osS;
let _e533 = osM;
let _e534 = (_e532 * _e533);
let _e535 = v_2[0u];
let _e539 = osLen;
let _e541 = osH;
let _e542 = osU;
param_40 = vec3<f32>(((fract(_e534) - 0.5f) * _e539), _e541, _e542);
let _e544 = osLen;
param_41 = _e544;
let _e545 = osStone_f((&param_40), (&param_41));
osIt = 0i;
osQ = vec3<f32>(0f, 0f, 0f);
let _e546 = osH;
let _e548 = osW;
let _e551 = osH;
let _e557 = (_e534 + 0.5f);
let _e558 = osM;
let _e562 = (_e557 - (floor((_e557 / _e558)) * _e558));
osId = floor(_e562);
let _e566 = osLen;
let _e568 = osH;
let _e570 = osU;
let _e571 = osId;
let _e579 = osW;
let _e582 = vec3<f32>(((fract(_e562) - 0.5f) * _e566), (_e568 - 0.115f), ((((_e570 * ((_e571 - (floor((_e571 / 2f)) * 2f)) - 0.5f)) * 2f) - _e579) + 0.02f));
l_1 = _e582;
let _e584 = l_1[0u];
osTop = _e584;
osLamp = length(_e582);
let _e590 = l_1[1u];
let _e595 = osLamp;
let _e600 = osS;
let _e603 = given.uLoop;
let _e607 = osLen;
let _e609 = osM;
let _e612 = osH;
let _e615 = given.uTime;
let _e620 = osU;
let _e621 = vec3<f32>(((((fract(((_e600 * 5f) - _e603)) - 0.5f) * _e607) * _e609) * 0.2f), ((_e612 - 0.014f) - (0.002f * sin((_e615 * 0.9f)))), _e620);
b_2 = _e621;
let _e623 = b_2[0u];
let _e624 = (_e623 * 6.25f);
let _e630 = max((0.052f * (1f - (((_e624 * _e624) * _e624) * _e624))), 0f);
let _e632 = b_2[2u];
let _e635 = b_2[0u];
let _e640 = b_2[1u];
let _e647 = b_2[2u];
let _e651 = b_2[0u];
let _e655 = b_2[1u];
param_42 = (abs((_e621 - vec3<f32>(-0.045f, 0.024f, 0f))) - vec3<f32>(0.06f, 0.032f, 0.03f));
let _e664 = osBox3_f((&param_42));
let _e668 = (_e621 - vec3<f32>(0.115f, 0.08f, 0f));
l_1 = _e668;
let _e669 = length(_e668);
let _e673 = l_1[1u];
let _e681 = osLamp;
let _e683 = osId;
osId = select(_e683, 3f, (_e669 < _e681));
let _e685 = osLamp;
osLamp = min(_e685, _e669);
return min(min(min(min(_e545, max((_e546 - 0.005f), max(((abs(_e535) - _e548) + 0.03f), (-0.02f - _e551)))), (0.6f * min(max((length(_e582.xz) - 0.002f), (abs((_e590 + 0.06f)) - 0.06f)), (_e595 - 0.009f)))), min((max(max(max((abs(_e632) - _e630), (abs(_e635) - 0.16f)), ((abs(_e640) - 0.022f) - ((_e623 * 0.087500006f) * _e624))), -(max(max(((abs(_e647) - _e630) + 0.007f), (abs(_e651) - 0.145f)), (0.006f - _e655)))) * 0.8f), (_e664 - 0.003f))), min(max((length(_e668.xz) - 0.0025f), (abs((_e673 + 0.045f)) - 0.045f)), (_e669 - 0.012f)));
}
fn osShellB_f(p_11: ptr<function, vec3<f32>>) -> f32 {
var v_3: vec4<f32>;
var param_43: vec3<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
let _e504 = (*p_11);
param_43 = _e504;
let _e505 = osKnot_f((&param_43), (&param_44));
v_3 = _e505;
let _e507 = v_3[0u];
let _e509 = v_3[1u];
let _e510 = osDeep;
let _e516 = osW;
let _e518 = osDeep;
param_45 = (abs(vec2<f32>(_e507, ((_e509 + (0.5f * _e510)) - 0.04f))) - vec2<f32>((_e516 + 0.02f), ((0.5f * _e518) + 0.1f)));
let _e523 = osBox_f((&param_45));
let _e526 = given.uOwn[6i];
let _e530 = osCut;
return min((_e523 * select(0.62f, 0.5f, (_e526 > 0.5f))), _e530);
}
fn osGoB_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, t_2: ptr<function, f32>, far: ptr<function, f32>) -> f32 {
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var phi_7262_: f32;
var phi_7251_: f32;
var phi_7250_: i32;
var phi_7255_: i32;
var phi_7257_: f32;
var phi_7256_: f32;
var phi_7258_: f32;
var phi_7263_: f32;
var phi_7274_: f32;
var local: bool;
var local_1: f32;
var phi_3061_: bool;
var phi_7253_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
phi_7262_ = 1f;
phi_7251_ = -1f;
phi_7250_ = 0i;
loop {
let _e506 = phi_7262_;
let _e508 = phi_7251_;
let _e510 = phi_7250_;
local_1 = _e506;
local_5 = _e508;
let _e512 = (*t_2);
let _e513 = (*far);
let _e516 = (_e508 < 0f);
local = _e516;
if (((_e510 < 46i) && (_e512 < _e513)) && _e516) {
phi_7255_ = 0i;
phi_7257_ = _e506;
loop {
let _e519 = phi_7255_;
let _e521 = phi_7257_;
let _e523 = (*t_2);
let _e524 = (*far);
phi_7256_ = _e521;
if ((_e519 < 9i) && (_e523 < _e524)) {
let _e527 = (*ro);
let _e528 = (*rd);
let _e529 = (*t_2);
param_46 = (_e527 + (_e528 * _e529));
let _e532 = osShellB_f((&param_46));
local_4 = _e532;
if (_e532 < 0.02f) {
phi_7256_ = _e532;
break;
}
let _e534 = (*t_2);
(*t_2) = (_e534 + _e532);
continue;
} else {
break;
}
continuing {
phi_7255_ = (_e519 + 1i);
let _e625 = local_4;
phi_7257_ = _e625;
}
}
let _e538 = phi_7256_;
let _e539 = osPx;
let _e540 = (*t_2);
let _e541 = (_e539 * _e540);
osLamp = 9f;
if (_e538 < 0.02f) {
let _e543 = (*ro);
let _e544 = (*rd);
let _e545 = (*t_2);
param_47 = (_e543 + (_e544 * _e545));
let _e548 = osMapB_f((&param_47));
phi_7258_ = min((_e548 * 0.8f), 0.06f);
} else {
phi_7258_ = _e538;
}
let _e552 = phi_7258_;
let _e553 = osLamp;
let _e554 = osGlow;
let _e556 = osId;
let _e557 = osGlowK;
osGlowK = select(_e557, _e556, (_e553 < _e554));
let _e559 = osLamp;
let _e560 = osGlow;
osGlow = min(_e559, _e560);
let _e562 = (_e552 * _e552);
let _e565 = (_e562 / ((2f * _e506) + 0.00001f));
local_2 = _e552;
if (_e552 < (_e506 * 1.8f)) {
phi_7263_ = sqrt(max((_e562 - (_e565 * _e565)), 0f));
} else {
phi_7263_ = 9f;
}
let _e573 = phi_7263_;
if (_e552 < (_e541 * 0.75f)) {
let _e576 = (*t_2);
phi_7274_ = _e576;
} else {
if (_e552 > _e506) {
let _e578 = osInk;
osInk = max(_e578, (1f - (_e573 / (_e541 * 1.6f))));
}
phi_7274_ = _e508;
}
let _e584 = phi_7274_;
let _e585 = (*t_2);
(*t_2) = (_e585 + _e552);
local_3 = _e584;
continue;
} else {
break;
}
continuing {
let _e617 = local_2;
phi_7262_ = _e617;
let _e620 = local_3;
phi_7251_ = _e620;
phi_7250_ = (_e510 + 1i);
}
}
let _e590 = given.uOwn[3i];
let _e593 = local;
let _e595 = (*t_2);
let _e596 = (*far);
let _e598 = (((_e590 != 0f) && _e593) && (_e595 < _e596));
phi_3061_ = _e598;
if _e598 {
let _e601 = given.uVar;
let _e608 = local_1;
phi_3061_ = (_e608 < (0.03f * min((max(_e590, (-(_e590) * _e601)) * 4f), 1f)));
}
let _e611 = phi_3061_;
let _e635 = local_5;
phi_7253_ = _e635;
if _e611 {
let _e612 = (*t_2);
phi_7253_ = _e612;
}
let _e614 = phi_7253_;
return _e614;
}
fn osMapA_f(p_12: ptr<function, vec3<f32>>) -> f32 {
var param_48: vec3<f32>;
var q_6: vec2<f32>;
var param_49: vec3<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: vec3<f32>;
var phi_7206_: f32;
let _e512 = (*p_12);
param_48 = _e512;
let _e513 = osTurn_f((&param_48));
let _e514 = (*p_12);
param_49 = _e514;
param_50 = _e513;
let _e515 = osRoll_f((&param_49), (&param_50));
q_6 = _e515;
param_51 = _e513;
let _e516 = osRound_f((&param_51));
let _e520 = q_6[1u];
osS = ((0.25f + (0.5f * _e516)) + select(0f, 0.5f, (_e520 < 0f)));
let _e524 = q_6[1u];
if (_e524 < 0f) {
let _e527 = q_6[0u];
phi_7206_ = -(_e527);
} else {
let _e530 = q_6[0u];
phi_7206_ = _e530;
}
let _e532 = phi_7206_;
osU = _e532;
let _e533 = q_6[1u];
osH = abs(_e533);
let _e535 = osN;
let _e537 = osR;
osLen = ((12.566371f / _e535) * _e537);
let _e539 = osS;
let _e540 = osN;
let _e542 = osLen;
let _e543 = osG;
let _e545 = osH;
let _e547 = osG;
let _e549 = osU;
let _e550 = osG;
param_52 = (_e539 * _e540);
param_53 = (_e542 / _e543);
param_54 = ((_e545 - 0.03f) / _e547);
param_55 = (_e549 / _e550);
let _e552 = osPlot_f((&param_52), (&param_53), (&param_54), (&param_55));
let _e553 = osG;
let _e555 = osG;
let _e556 = osLamp;
osLamp = (_e556 * _e555);
let _e558 = osS;
param_56 = _e558;
let _e560 = given.uLoop;
param_57 = _e560;
let _e561 = osGap_f((&param_56), (&param_57));
let _e564 = osR;
let _e566 = osG;
let _e568 = osH;
let _e570 = osG;
let _e574 = osG;
let _e576 = osU;
let _e577 = osG;
param_58 = (abs(vec3<f32>((((_e561 * 12.566371f) * _e564) / _e566), (((_e568 - 0.067f) - (0.037f * (_e570 - 1f))) / _e574), ((_e576 / _e577) - 0.03f))) - vec3<f32>(0.06f, 0.027f, 0.017f));
let _e583 = osBox3_f((&param_58));
let _e585 = osG;
return min((_e552 * _e553), ((_e583 - 0.005f) * _e585));
}
fn osShellA_f(p_13: ptr<function, vec3<f32>>) -> f32 {
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
let _e504 = (*p_13);
param_59 = _e504;
let _e505 = osTurn_f((&param_59));
let _e506 = (*p_13);
param_60 = _e506;
param_61 = _e505;
let _e507 = osRoll_f((&param_60), (&param_61));
let _e509 = osW;
let _e510 = osBuild;
let _e514 = osG;
let _e520 = given.uOwn[4i];
param_62 = (abs(_e507) - vec2<f32>(_e509, (((0.19f + (0.1f * max(_e510, 0f))) + (0.2f * (_e514 - 1f))) + select(0f, 0.06f, (_e520 < -0.5f)))));
let _e526 = osBox_f((&param_62));
let _e529 = given.uOwn[6i];
return (_e526 * select(0.9f, 0.7f, (_e529 > 0.5f)));
}
fn osGoA_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t_3: ptr<function, f32>, far_1: ptr<function, f32>) -> f32 {
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var phi_7232_: f32;
var phi_7221_: f32;
var phi_7220_: i32;
var phi_7225_: i32;
var phi_7227_: f32;
var phi_7226_: f32;
var phi_7228_: f32;
var phi_7233_: f32;
var phi_7244_: f32;
var local_6: bool;
var local_7: f32;
var phi_2897_: bool;
var phi_7223_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
phi_7232_ = 1f;
phi_7221_ = -1f;
phi_7220_ = 0i;
loop {
let _e506 = phi_7232_;
let _e508 = phi_7221_;
let _e510 = phi_7220_;
local_7 = _e506;
local_11 = _e508;
let _e512 = (*t_3);
let _e513 = (*far_1);
let _e516 = (_e508 < 0f);
local_6 = _e516;
if (((_e510 < 36i) && (_e512 < _e513)) && _e516) {
phi_7225_ = 0i;
phi_7227_ = _e506;
loop {
let _e519 = phi_7225_;
let _e521 = phi_7227_;
let _e523 = (*t_3);
let _e524 = (*far_1);
phi_7226_ = _e521;
if ((_e519 < 9i) && (_e523 < _e524)) {
let _e527 = (*ro_1);
let _e528 = (*rd_1);
let _e529 = (*t_3);
param_63 = (_e527 + (_e528 * _e529));
let _e532 = osShellA_f((&param_63));
local_10 = _e532;
if (_e532 < 0.02f) {
phi_7226_ = _e532;
break;
}
let _e534 = (*t_3);
(*t_3) = (_e534 + _e532);
continue;
} else {
break;
}
continuing {
phi_7225_ = (_e519 + 1i);
let _e625 = local_10;
phi_7227_ = _e625;
}
}
let _e538 = phi_7226_;
let _e539 = osPx;
let _e540 = (*t_3);
let _e541 = (_e539 * _e540);
osLamp = 9f;
if (_e538 < 0.02f) {
let _e543 = (*ro_1);
let _e544 = (*rd_1);
let _e545 = (*t_3);
param_64 = (_e543 + (_e544 * _e545));
let _e548 = osMapA_f((&param_64));
phi_7228_ = min((_e548 * 0.92f), 0.06f);
} else {
phi_7228_ = _e538;
}
let _e552 = phi_7228_;
let _e553 = osLamp;
let _e554 = osGlow;
let _e556 = osId;
let _e557 = osGlowK;
osGlowK = select(_e557, _e556, (_e553 < _e554));
let _e559 = osLamp;
let _e560 = osGlow;
osGlow = min(_e559, _e560);
let _e562 = (_e552 * _e552);
let _e565 = (_e562 / ((2f * _e506) + 0.00001f));
local_8 = _e552;
if (_e552 < (_e506 * 1.8f)) {
phi_7233_ = sqrt(max((_e562 - (_e565 * _e565)), 0f));
} else {
phi_7233_ = 9f;
}
let _e573 = phi_7233_;
if (_e552 < (_e541 * 0.75f)) {
let _e576 = (*t_3);
phi_7244_ = _e576;
} else {
if (_e552 > _e506) {
let _e578 = osInk;
osInk = max(_e578, (1f - (_e573 / (_e541 * 1.6f))));
}
phi_7244_ = _e508;
}
let _e584 = phi_7244_;
let _e585 = (*t_3);
(*t_3) = (_e585 + _e552);
local_9 = _e584;
continue;
} else {
break;
}
continuing {
let _e617 = local_8;
phi_7232_ = _e617;
let _e620 = local_9;
phi_7221_ = _e620;
phi_7220_ = (_e510 + 1i);
}
}
let _e590 = given.uOwn[3i];
let _e593 = local_6;
let _e595 = (*t_3);
let _e596 = (*far_1);
let _e598 = (((_e590 != 0f) && _e593) && (_e595 < _e596));
phi_2897_ = _e598;
if _e598 {
let _e601 = given.uVar;
let _e608 = local_7;
phi_2897_ = (_e608 < (0.03f * min((max(_e590, (-(_e590) * _e601)) * 4f), 1f)));
}
let _e611 = phi_2897_;
let _e635 = local_11;
phi_7223_ = _e635;
if _e611 {
let _e612 = (*t_3);
phi_7223_ = _e612;
}
let _e614 = phi_7223_;
return _e614;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e500 = (*a_3);
let _e501 = cos(_e500);
let _e502 = (*a_3);
let _e503 = sin(_e502);
return mat2x2<f32>(vec2<f32>(_e501, -(_e503)), vec2<f32>(_e503, _e501));
}
fn osIn_f(d_2: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e501 = (*e);
let _e503 = (*e);
let _e504 = (*d_2);
return (1f - smoothstep(-(_e501), _e503, _e504));
}
fn kindColour_f(k_6: ptr<function, f32>) -> vec3<f32> {
let _e500 = (*k_6);
(*k_6) = clamp(_e500, 0f, 4f);
let _e502 = (*k_6);
let _e504 = i32(floor(_e502));
let _e507 = given.uKind[_e504];
let _e512 = given.uKind[min((_e504 + 1i), 4i)];
let _e513 = (*k_6);
return mix(_e507, _e512, vec3(fract(_e513)));
}
fn osVivid_f(k_7: ptr<function, f32>) -> vec3<f32> {
var c_8: vec3<f32>;
var param_65: f32;
let _e502 = (*k_7);
param_65 = _e502;
let _e503 = kindColour_f((&param_65));
c_8 = _e503;
let _e505 = c_8[0u];
let _e507 = c_8[1u];
let _e509 = c_8[2u];
return (_e503 / vec3(max(max(_e505, max(_e507, _e509)), 0.1f)));
}
fn osUp_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e502 = (*x_1);
let _e503 = (*lo);
let _e505 = (*hi);
let _e506 = (*lo);
(*x_1) = clamp(((_e502 - _e503) / (_e505 - _e506)), 0f, 1f);
let _e510 = (*x_1);
let _e511 = (*x_1);
let _e513 = (*x_1);
return ((_e510 * _e511) * (3f - (2f * _e513)));
}
fn osSky_f(rd_2: ptr<function, vec3<f32>>, c0_: ptr<function, vec3<f32>>, c1_: ptr<function, vec3<f32>>, sc: ptr<function, vec3<f32>>, glow: ptr<function, f32>) -> vec3<f32> {
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
let _e513 = (*rd_2);
let _e515 = max(dot(_e513, vec3<f32>(-0.75f, 0.12f, -0.65f)), 0f);
let _e516 = (_e515 * _e515);
let _e517 = (*c0_);
let _e518 = (*c1_);
let _e519 = (*glow);
let _e522 = (*glow);
param_66 = (-0.5f + (0.55f * _e519));
param_67 = (0.3f + (0.2f * _e522));
let _e526 = (*rd_2)[1u];
param_68 = _e526;
let _e527 = osUp_f((&param_66), (&param_67), (&param_68));
let _e530 = (*c1_);
let _e532 = (*c0_);
let _e535 = (*glow);
param_69 = -0.25f;
param_70 = -0.85f;
let _e536 = (*rd_2)[1u];
param_71 = _e536;
let _e537 = osUp_f((&param_69), (&param_70), (&param_71));
let _e541 = (*sc);
let _e542 = (*glow);
param_72 = -0.5f;
param_73 = 0f;
let _e545 = (*rd_2)[1u];
param_74 = _e545;
let _e546 = osUp_f((&param_72), (&param_73), (&param_74));
return mix(mix(mix(_e517, _e518, vec3(_e527)), ((_e530 * 0.75f) + (_e532 * 0.15f)), vec3((_e535 * _e537))), _e541, vec3((((_e542 * _e516) * _e516) * _e546)));
}
fn noise_f(p_14: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
let _e505 = (*p_14);
let _e506 = floor(_e505);
let _e507 = (*p_14);
let _e508 = fract(_e507);
f = ((_e508 * _e508) * (vec2<f32>(3f, 3f) - (_e508 * 2f)));
param_75 = _e506;
let _e513 = hash21_f((&param_75));
param_76 = (_e506 + vec2<f32>(1f, 0f));
let _e515 = hash21_f((&param_76));
let _e517 = f[0u];
param_77 = (_e506 + vec2<f32>(0f, 1f));
let _e520 = hash21_f((&param_77));
param_78 = (_e506 + vec2<f32>(1f, 1f));
let _e522 = hash21_f((&param_78));
let _e523 = f[0u];
let _e526 = f[1u];
return mix(mix(_e513, _e515, _e517), mix(_e520, _e522, _e523), _e526);
}
fn osFleece_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_79: vec2<f32>;
var param_80: vec2<f32>;
let _e502 = (*q_7);
param_79 = _e502;
let _e503 = noise_f((&param_79));
let _e505 = (*q_7);
param_80 = ((_e505 * 2.03f) + vec2<f32>(7.1f, 7.1f));
let _e508 = noise_f((&param_80));
return ((0.54f * _e503) + (0.27f * _e508));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e500 = (*x_2);
let _e502 = (clamp(_e500, 0f, 1f) * 15f);
let _e504 = i32(floor(_e502));
let _e507 = given.uBands[_e504];
let _e512 = given.uBands[min((_e504 + 1i), 15i)];
return mix(_e507, _e512, fract(_e502));
}
fn render_f(p_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var ro_2: vec3<f32>;
var rd_3: vec3<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var f_1: vec3<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var o: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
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
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: f32;
var x_3: vec3<f32>;
var m_1: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var q_8: vec3<f32>;
var sz: vec3<f32>;
var et: vec3<f32>;
var aq: vec3<f32>;
var eh: vec3<f32>;
var param_158: vec2<f32>;
var param_159: vec3<f32>;
var n: vec3<f32>;
var ls: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: f32;
var pc: vec4<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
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
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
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
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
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
var param_248: f32;
var param_249: f32;
var g_2: vec2<f32>;
var r_1: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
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
var at: vec3<f32>;
var f_2: vec2<f32>;
var param_270: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var phi_7280_: f32;
var phi_7281_: vec3<f32>;
var phi_7282_: vec3<f32>;
var phi_7283_: vec3<f32>;
var phi_7287_: vec3<f32>;
var phi_7288_: vec2<f32>;
var phi_7295_: f32;
var phi_7296_: vec3<f32>;
var phi_7298_: f32;
var phi_7297_: i32;
var local_12: f32;
var phi_7306_: vec3<f32>;
var phi_7629_: vec3<f32>;
var phi_7307_: f32;
var phi_7308_: f32;
var phi_7309_: f32;
var phi_7326_: vec3<f32>;
var phi_4415_: bool;
var phi_7315_: vec3<f32>;
var phi_7316_: vec3<f32>;
var phi_7317_: vec3<f32>;
var phi_7314_: vec3<f32>;
var phi_7318_: vec3<f32>;
var phi_7313_: vec3<f32>;
var phi_7312_: vec3<f32>;
var phi_4575_: bool;
var phi_7310_: vec3<f32>;
var phi_7311_: vec3<f32>;
var phi_4658_: bool;
var phi_7343_: f32;
var phi_7342_: f32;
var phi_7341_: i32;
var phi_4751_: bool;
var phi_7347_: f32;
var phi_7345_: f32;
var phi_7344_: i32;
var phi_7351_: f32;
var phi_7350_: f32;
var phi_7349_: i32;
var phi_7687_: f32;
var phi_7366_: f32;
var phi_7356_: f32;
var phi_7357_: f32;
var phi_7358_: f32;
var phi_7359_: vec2<f32>;
var phi_7360_: vec2<f32>;
var phi_7377_: vec3<f32>;
var phi_7378_: vec3<f32>;
var phi_7379_: f32;
var phi_7383_: f32;
var phi_7371_: f32;
var phi_7372_: f32;
var phi_7375_: f32;
var phi_7369_: f32;
var phi_7370_: vec3<f32>;
var phi_7516_: vec3<f32>;
var phi_7562_: vec3<f32>;
var phi_7515_: vec3<f32>;
var phi_7561_: vec3<f32>;
var phi_7514_: vec3<f32>;
var phi_7560_: vec3<f32>;
var phi_7511_: vec3<f32>;
var phi_7559_: vec3<f32>;
var phi_7510_: vec3<f32>;
var phi_7558_: vec3<f32>;
var phi_7509_: vec3<f32>;
var phi_7557_: vec3<f32>;
var phi_7508_: vec3<f32>;
var phi_7556_: vec3<f32>;
var phi_7507_: vec3<f32>;
var phi_7551_: vec3<f32>;
var phi_7506_: vec3<f32>;
var phi_7550_: vec3<f32>;
var phi_7505_: vec3<f32>;
var phi_7549_: vec3<f32>;
var phi_7504_: vec3<f32>;
var phi_7501_: f32;
var phi_7502_: vec3<f32>;
var local_13: f32;
var phi_7546_: f32;
var phi_7567_: vec3<f32>;
var phi_7572_: vec3<f32>;
var local_14: f32;
var local_15: f32;
var phi_7583_: vec3<f32>;
var phi_7586_: vec3<f32>;
var phi_6206_: bool;
var phi_7589_: f32;
var phi_7590_: vec3<f32>;
var phi_7668_: vec3<f32>;
var phi_7670_: vec3<f32>;
var phi_7674_: vec3<f32>;
var phi_7672_: i32;
var phi_6385_: bool;
var phi_7676_: vec3<f32>;
var phi_7677_: vec3<f32>;
var phi_6533_: bool;
var phi_7696_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: vec3<f32>;
let _e712 = given.uVar;
let _e713 = (_e712 > 0.5f);
let _e716 = given.uOwn[0i];
let _e718 = max(-(_e716), 0f);
let _e719 = max(_e716, 0f);
let _e722 = given.uOwn[1i];
let _e724 = max(-(_e722), 0f);
let _e725 = max(_e722, 0f);
let _e728 = given.uOwn[5i];
let _e731 = given.uOwn[7i];
let _e733 = max(-(_e731), 0f);
let _e736 = given.uCue;
let _e742 = given.uRes[0u];
let _e746 = given.uRes[1u];
param_81 = 0.2f;
param_82 = 0.8f;
param_83 = ((0.5f * _e742) / _e746);
let _e748 = osUp_f((&param_81), (&param_82), (&param_83));
let _e750 = (1.35f * mix(0.62f, 1f, _e748));
let _e753 = given.uOwn[4i];
osBuild = _e753;
osPx = (1f / (_e746 * _e750));
param_84 = 0.08f;
let _e756 = band_f((&param_84));
param_85 = 0.35f;
let _e757 = band_f((&param_85));
param_86 = 0.6f;
let _e758 = band_f((&param_86));
param_87 = 0.85f;
let _e759 = band_f((&param_87));
osB = vec4<f32>(_e756, _e757, _e758, _e759);
osFat = 0f;
osInk = 0f;
osGlow = 9f;
osGlowK = 0f;
if _e713 {
let _e763 = given.uOwn[2i];
phi_7280_ = (0.14f + (0.06f * _e763));
} else {
let _e768 = given.uOwn[2i];
phi_7280_ = (0.4f + (select(0.08f, 0.17f, (_e768 < 0f)) * _e768));
}
let _e774 = phi_7280_;
osW = _e774;
let _e776 = (-0.15f + (1.2f * _e728));
osP = vec2<f32>(cos(_e776), sin(_e776));
osR1_ = (0.47f + (0.06f * _e728));
osR2_ = (0.3f + (0.1f * _e728));
let _e786 = given.uOwn[6i];
let _e787 = (_e786 > 0.5f);
if _e787 {
let _e788 = osR1_;
osR1_ = (_e788 * 0.8f);
}
let _e790 = (_e753 < 0f);
osDeep = (0.26f + (select(0.3f, 0.22f, _e790) * _e753));
if _e713 {
phi_7281_ = mix(vec3<f32>(0.9f, 0.74f, 0.68f), vec3<f32>(0.96f, 0.95f, 0.9f), vec3(_e725));
} else {
phi_7281_ = mix(vec3<f32>(0.99f, 0.92f, 0.82f), vec3<f32>(1f, 0.7f, 0.52f), vec3(_e725));
}
let _e799 = phi_7281_;
if _e713 {
phi_7282_ = mix(vec3<f32>(0.38f, 0.45f, 0.66f), vec3<f32>(0.6f, 0.78f, 0.9f), vec3(_e725));
} else {
phi_7282_ = mix(vec3<f32>(0.62f, 0.8f, 0.92f), vec3<f32>(0.62f, 0.62f, 0.8f), vec3(_e725));
}
let _e805 = phi_7282_;
if _e713 {
phi_7283_ = mix(vec3<f32>(0.95f, 0.52f, 0.26f), vec3<f32>(0.7f, 0.6f, 0.46f), vec3(_e725));
} else {
phi_7283_ = mix(vec3<f32>(0.82f, 0.69f, 0.48f), vec3<f32>(0.85f, 0.45f, 0.2f), vec3(_e725));
}
let _e811 = phi_7283_;
let _e812 = vec3(_e724);
let _e816 = vec3(_e713);
let _e818 = vec3(_e733);
let _e819 = mix(mix(_e799, vec3<f32>(0.27f, 0.34f, 0.54f), _e812), select(vec3<f32>(0.2f, 0.17f, 0.17f), vec3<f32>(0.12f, 0.11f, 0.13f), _e816), _e818);
let _e821 = mix(mix(_e805, vec3<f32>(0.1f, 0.15f, 0.34f), _e812), select(vec3<f32>(0.075f, 0.08f, 0.13f), vec3<f32>(0.03f, 0.035f, 0.06f), _e816), _e818);
let _e823 = mix(mix(_e811, vec3<f32>(0.3f, 0.36f, 0.5f), _e812), select(vec3<f32>(1.3f, 1.12f, 0.86f), vec3<f32>(1.15f, 0.95f, 0.75f), _e816), _e818);
if _e713 {
let _e826 = given.uOwn[3i];
phi_7287_ = vec3<f32>(0.15f, (1.25f + (0.8f * _e826)), (2.2f - (0.7f * max(_e826, 0f))));
} else {
phi_7287_ = vec3<f32>(0f, 0.75f, 2.1f);
}
let _e834 = phi_7287_;
ro_2 = _e834;
let _e837 = normalize((select(vec3<f32>(0f, 0.05f, 0f), vec3<f32>(0f, -0.12f, 0.15f), _e816) - _e834));
let _e839 = normalize(cross(_e837, vec3<f32>(0f, 1f, 0f)));
let _e842 = (*p_15)[0u];
let _e845 = (*p_15)[1u];
rd_3 = normalize((((_e839 * _e842) + (cross(_e839, _e837) * _e845)) + (_e837 * _e750)));
let _e852 = given.uTravel;
let _e855 = given.uTime;
let _e857 = ((_e852 * 0.0004f) + (_e855 * 0.0001f));
if _e713 {
let _e858 = (*p_15)[0u];
let _e860 = (*p_15)[1u];
phi_7288_ = vec2<f32>((_e858 * 1.2f), (_e860 * 7f));
} else {
let _e863 = (*p_15)[0u];
let _e865 = (*p_15)[1u];
let _e868 = (*p_15)[1u];
phi_7288_ = vec2<f32>(((_e863 * 1.5f) + (0.4f * _e865)), (_e868 * 2.7f));
}
let _e872 = phi_7288_;
let _e877 = (_e872 + (vec2<f32>(cos(_e857), sin(_e857)) * 40f));
param_88 = _e877;
let _e878 = osFleece_f((&param_88));
param_89 = ((_e877 * 4.1f) + vec2<f32>(3.3f, 3.3f));
let _e881 = noise_f((&param_89));
let _e883 = (_e878 + (0.14f * _e881));
let _e885 = given.uPad;
param_90 = 0.46f;
param_91 = 0.6f;
param_92 = (_e883 + (0.05f * _e885));
let _e888 = osUp_f((&param_90), (&param_91), (&param_92));
param_93 = (_e877 + vec2<f32>(0.2f, 0.1f));
let _e890 = osFleece_f((&param_93));
param_94 = -0.1f;
param_95 = 0.12f;
param_96 = ((_e878 - _e890) + 0.02f);
let _e893 = osUp_f((&param_94), (&param_95), (&param_96));
if _e713 {
phi_7295_ = (0.8f - (0.64f * _e724));
} else {
phi_7295_ = 0f;
}
let _e897 = phi_7295_;
let _e898 = rd_3;
param_97 = _e898;
param_98 = _e819;
param_99 = _e821;
param_100 = _e823;
param_101 = _e897;
let _e899 = osSky_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101));
param_102 = 1f;
let _e900 = osVivid_f((&param_102));
let _e910 = (1f - (0.5f * _e724));
let _e918 = (_e899 * (1f - (0.6f * _e733)));
if _e713 {
param_103 = 0.4f;
param_104 = 0.7f;
param_105 = _e883;
let _e919 = osUp_f((&param_103), (&param_104), (&param_105));
param_106 = 0.1f;
param_107 = -0.35f;
let _e921 = rd_3[1u];
param_108 = _e921;
let _e922 = osUp_f((&param_106), (&param_107), (&param_108));
phi_7296_ = mix(_e918, mix(_e819, (vec3(dot(_e819, vec3<f32>(0.34f, 0.34f, 0.34f))) * vec3<f32>(1.1f, 1.12f, 1.2f)), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((((_e919 * _e922) * 0.7f) * (1f - _e733))));
} else {
phi_7296_ = mix(_e918, (mix(((_e821 * 0.7f) + vec3<f32>(0.22f, 0.22f, 0.22f)), mix(mix(vec3<f32>(1f, 0.95f, 0.88f), _e900, vec3((0.1f * _e885))), _e823, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(_e893)) * _e910), vec3(((0.85f * _e888) * (1f - _e733))));
}
let _e935 = phi_7296_;
let _e936 = (*p_15);
let _e937 = (_e936 * 60f);
param_109 = floor(_e937);
let _e939 = hash21_f((&param_109));
param_110 = (length((fract(_e937) - vec2<f32>(0.5f, 0.5f))) - 0.06f);
param_111 = 0.05f;
let _e951 = osIn_f((&param_110), (&param_111));
let _e962 = rd_3[1u];
param_112 = -0.1f;
param_113 = 0.1f;
param_114 = ((_e962 + select(0.4f, 0f, _e713)) + _e733);
let _e966 = osUp_f((&param_112), (&param_113), (&param_114));
let _e968 = (_e935 + ((vec3<f32>(0.7f, 0.75f, 0.8f) * ((((max(_e724, _e733) * (1f - (_e888 * (1f - _e733)))) * step(0.93f, _e939)) * _e951) * (0.5f + (0.5f * sin(((_e855 * 0.7f) + (_e939 * 900f))))))) * _e966));
let _e969 = (_e731 < 0f);
phi_7306_ = _e968;
if _e969 {
let _e970 = (*p_15);
let _e973 = (_e970 - select(vec2<f32>(0.34f, -0.04f), vec2<f32>(0.42f, 0.14f), vec2(_e713)));
let _e976 = (dot(_e973, _e973) / select(0.17f, 0.1f, _e713));
let _e979 = (_e973 / vec2(select(0.412f, 0.316f, _e713)));
let _e985 = vec3<f32>(_e979.x, _e979.y, sqrt(max((1f - _e976), 0f)));
f_1 = _e985;
let _e988 = f_1[2u];
let _e992 = ((_e985.xy / vec2((0.6f + _e988))) * 2.2f);
param_115 = ((_e992 * 2.1f) + vec2<f32>(3f, 3f));
let _e995 = noise_f((&param_115));
param_116 = (_e992 * 5.3f);
let _e998 = noise_f((&param_116));
phi_7298_ = 0f;
phi_7297_ = 0i;
loop {
let _e1003 = phi_7298_;
let _e1005 = phi_7297_;
local_12 = _e1003;
if (_e1005 < 2i) {
let _e1009 = (_e992 * select(6.1f, 2.6f, (_e1005 < 1i)));
param_117 = (floor(_e1009) + vec2<f32>(7f, 7f));
let _e1012 = hash22_f((&param_117));
let _e1014 = ((_e1012 * 0.5f) + vec2<f32>(0.25f, 0.25f));
o = _e1014;
let _e1019 = o[0u];
let _e1022 = (length((fract(_e1009) - _e1014)) / (0.12f + (0.12f * _e1019)));
param_118 = (_e1022 - 0.9f);
param_119 = 0.12f;
let _e1024 = osIn_f((&param_118), (&param_119));
param_120 = (abs((_e1022 - 1.05f)) - 0.08f);
param_121 = 0.12f;
let _e1029 = osIn_f((&param_120), (&param_121));
let _e1033 = o[1u];
local_18 = (_e1003 + (((_e1024 * -0.5f) + (_e1029 * 0.6f)) * select(0f, 1f, (_e1033 > 0.42f))));
continue;
} else {
break;
}
continuing {
let _e2630 = local_18;
phi_7298_ = _e2630;
phi_7297_ = (_e1005 + 1i);
}
}
let _e1043 = clamp(((dot(_e985, select(vec3<f32>(-0.78f, 0.38f, 0.48f), vec3<f32>(-0.76f, 0.35f, 0.5f), _e816)) * 1.25f) + 0.06f), 0f, 1f);
param_122 = 1f;
let _e1044 = osVivid_f((&param_122));
let _e1050 = local_12;
param_123 = 0f;
param_124 = 0.3f;
param_125 = _e1043;
let _e1052 = osUp_f((&param_123), (&param_124), (&param_125));
let _e1058 = osPx;
param_126 = (sqrt(_e976) - 1f);
param_127 = (_e1058 * 4f);
let _e1060 = osIn_f((&param_126), (&param_127));
phi_7306_ = mix(_e968, ((mix(vec3<f32>(0.62f, 0.58f, 0.52f), _e1044, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1043) * ((0.85f + (0.7f * ((_e995 - 0.5f) + (0.5f * (_e998 - 0.5f))))) + ((0.3f * _e1050) * _e1052))), vec3((_e1060 * _e733)));
}
let _e1065 = phi_7306_;
phi_7629_ = _e1065;
if (_e731 > 0f) {
let _e1068 = (*p_15)[1u];
let _e1069 = (select(0.16f, -0.02f, _e713) - _e1068);
let _e1070 = max(_e1069, 0.004f);
let _e1072 = (*p_15)[0u];
let _e1078 = vec2<f32>(((_e1072 * (0.12f / _e1070)) * 9f), ((3.12f / _e1070) + (_e855 * 0.25f)));
param_128 = _e1078;
let _e1079 = noise_f((&param_128));
param_129 = ((_e1078 * vec2<f32>(2.3f, 2.1f)) - vec2<f32>((_e855 * 0.2f), 0f));
let _e1084 = noise_f((&param_129));
let _e1087 = ((_e1079 + (0.5f * _e1084)) - 0.75f);
param_130 = 0f;
param_131 = 0.06f;
param_132 = _e1069;
let _e1088 = osUp_f((&param_130), (&param_131), (&param_132));
param_133 = 0f;
let _e1091 = osVivid_f((&param_133));
param_134 = 0f;
param_135 = 0.5f;
param_136 = _e1069;
let _e1097 = osUp_f((&param_134), (&param_135), (&param_136));
let _e1100 = (*p_15)[0u];
let _e1106 = ((_e1100 - select(0.55f, -0.5f, _e713)) / (0.1f + (0.5f * max(_e1069, 0f))));
param_137 = 0.1f;
param_138 = 0.55f;
param_139 = _e1087;
let _e1114 = osUp_f((&param_137), (&param_138), (&param_139));
let _e1120 = (*p_15);
param_140 = (abs((length(((_e1120 - vec2<f32>(0.04f, -0.5f)) * vec2<f32>(0.8f, 2.6f))) - 0.56f)) - 0.2f);
param_141 = 0.16f;
let _e1127 = osIn_f((&param_140), (&param_141));
param_142 = -0.003f;
param_143 = 0.003f;
param_144 = _e1069;
let _e1133 = osUp_f((&param_142), (&param_143), (&param_144));
phi_7629_ = mix(_e1065, ((mix(mix(_e819, _e821, vec3<f32>(0.45f, 0.45f, 0.45f)), (mix((_e821 * 0.42f), (_e1091 * 0.3f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (1f - (0.4f * _e724))), vec3(_e1097)) + ((((_e821 * _e1087) * 0.22f) * _e1088) + ((((_e823 * exp((-(_e1106) * _e1106))) * _e1114) * _e1088) * 0.7f))) * (1f - ((select(0.32f, 0f, _e713) * _e1127) * _e1088))), vec3((max(_e731, 0f) * _e1133)));
}
let _e1138 = phi_7629_;
osSun = normalize(select(vec3<f32>(0.8f, 0.42f, 0.25f), vec3<f32>(-0.75f, 0.35f, -0.2f), _e816));
param_145 = select(0.44f, 0f, _e713);
let _e1142 = rot_f((&param_145));
if _e713 {
phi_7307_ = 0f;
} else {
let _e1145 = given.uOwn[3i];
phi_7307_ = (-0.2f - (0.55f * _e1145));
}
let _e1149 = phi_7307_;
param_146 = _e1149;
let _e1150 = rot_f((&param_146));
param_147 = ((0.56f * _e736) * (1f - _e736));
let _e1151 = rot_f((&param_147));
let _e1152 = ro_2;
let _e1154 = (_e1152.xy * _e1142);
ro_2[0u] = _e1154.x;
ro_2[1u] = _e1154.y;
let _e1159 = rd_3;
let _e1161 = (_e1159.xy * _e1142);
rd_3[0u] = _e1161.x;
rd_3[1u] = _e1161.y;
let _e1165 = osSun;
let _e1167 = (_e1165.xy * _e1142);
osSun[0u] = _e1167.x;
osSun[1u] = _e1167.y;
let _e1172 = ro_2;
let _e1174 = (_e1172.yz * _e1150);
ro_2[1u] = _e1174.x;
ro_2[2u] = _e1174.y;
let _e1178 = rd_3;
let _e1180 = (_e1178.yz * _e1150);
rd_3[1u] = _e1180.x;
rd_3[2u] = _e1180.y;
let _e1184 = osSun;
let _e1186 = (_e1184.yz * _e1150);
osSun[1u] = _e1186.x;
osSun[2u] = _e1186.y;
let _e1190 = ro_2;
let _e1192 = (_e1190.xz * _e1151);
ro_2[0u] = _e1192.x;
ro_2[2u] = _e1192.y;
let _e1195 = rd_3;
let _e1197 = (_e1195.xz * _e1151);
rd_3[0u] = _e1197.x;
rd_3[2u] = _e1197.y;
let _e1200 = osSun;
let _e1202 = (_e1200.xz * _e1151);
osSun[0u] = _e1202.x;
osSun[2u] = _e1202.y;
let _e1205 = ro_2;
let _e1206 = rd_3;
let _e1207 = dot(_e1205, _e1206);
if _e713 {
let _e1208 = osR1_;
let _e1210 = osW;
phi_7308_ = ((1.3f + _e1208) + _e1210);
} else {
let _e1212 = osW;
let _e1214 = osG;
phi_7308_ = ((1.2f + _e1212) + (0.15f * (_e1214 - 1f)));
}
let _e1219 = phi_7308_;
let _e1221 = ro_2;
let _e1227 = sqrt(max((((_e1207 * _e1207) - dot(_e1221, _e1221)) + (_e1219 * _e1219)), 0f));
let _e1230 = max(0.05f, (-(_e1207) - _e1227));
if (_e1227 > 0f) {
phi_7309_ = (_e1227 - _e1207);
} else {
phi_7309_ = -1f;
}
let _e1234 = phi_7309_;
let _e1236 = ro_2;
param_148 = _e1236;
let _e1237 = rd_3;
param_149 = _e1237;
param_150 = _e1230;
param_151 = select(_e1234, -1f, _e713);
let _e1238 = osGoA_f((&param_148), (&param_149), (&param_150), (&param_151));
let _e1240 = ro_2;
param_152 = _e1240;
let _e1241 = rd_3;
param_153 = _e1241;
param_154 = _e1230;
param_155 = select(-1f, _e1234, _e713);
let _e1242 = osGoB_f((&param_152), (&param_153), (&param_154), (&param_155));
let _e1243 = max(_e1242, _e1238);
let _e1244 = (_e1243 > 0f);
let _e1245 = osInk;
let _e1246 = osGlow;
let _e1250 = osGlowK;
let _e1254 = (_e1250 - (floor((_e1250 / 5f)) * 5f));
let _e1255 = ro_2;
let _e1256 = rd_3;
let _e1259 = (_e1255 + (_e1256 * select(3f, _e1243, _e1244)));
x_3 = _e1259;
m_1 = vec3<f32>(0f, 1f, 0f);
if _e713 {
param_156 = _e1259;
let _e1260 = osIsB_f((&param_156));
} else {
param_157 = _e1259;
let _e1261 = osIsA_f((&param_157));
}
let _e1262 = osIt;
let _e1263 = osQ;
q_8 = _e1263;
let _e1264 = osSize;
sz = _e1264;
let _e1265 = osId;
let _e1266 = osS;
let _e1267 = osU;
let _e1268 = osH;
let _e1269 = osLen;
let _e1270 = osTop;
let _e1271 = abs(_e1267);
let _e1272 = (_e1267 < 0f);
let _e1273 = select(1f, -1f, _e1272);
let _e1275 = q_8[0u];
let _e1277 = q_8[1u];
let _e1279 = q_8[2u];
let _e1284 = sz[1u];
let _e1285 = ((_e1277 + (0.8f * abs(_e1279))) - _e1284);
let _e1287 = osD[1u];
let _e1289 = osD[0u];
let _e1290 = vec3<f32>(_e1287, 0f, _e1289);
let _e1291 = osD[0u];
let _e1292 = osD[1u];
et = vec3<f32>(_e1291, 0f, -(_e1292));
aq = (abs(_e1263) - _e1264);
if _e713 {
let _e1297 = et;
let _e1298 = osR;
let _e1301 = osF[0u];
let _e1305 = osF[1u];
let _e1308 = normalize((((_e1297 * _e1298) + (_e1290 * _e1301)) + vec3<f32>(0f, _e1305, 0f)));
et = _e1308;
let _e1310 = et[2u];
let _e1313 = et[0u];
let _e1315 = normalize(vec3<f32>(-(_e1310), 0f, _e1313));
let _e1319 = (_e1315 * select(1f, -1f, (dot(_e1315, _e1290) < 0f)));
let _e1320 = cross(_e1319, _e1308);
eh = _e1320;
let _e1322 = eh[1u];
eh = (_e1320 * select(1f, -1f, (_e1322 < 0f)));
phi_7326_ = _e1319;
} else {
let _e1327 = osF[0u];
let _e1330 = osF[1u];
let _e1333 = osF[1u];
let _e1335 = osF[0u];
let _e1339 = select(1f, -1f, (_e1266 > 0.5f));
eh = ((vec3<f32>(0f, _e1327, 0f) - (_e1290 * _e1330)) * _e1339);
phi_7326_ = ((vec3<f32>(0f, _e1333, 0f) + (_e1290 * _e1335)) * _e1339);
}
let _e1343 = phi_7326_;
let _e1344 = osM;
let _e1348 = ((fract((_e1266 * _e1344)) - 0.5f) * _e1269);
let _e1349 = osBuild;
let _e1354 = (-0.07f - ((0.36f - (0.2f * max(_e1349, 0f))) * _e1269));
let _e1355 = osId;
param_158 = vec2<f32>((_e1355 + 3f), select(1f, 8f, _e1272));
let _e1359 = hash22_f((&param_158));
let _e1361 = !(_e713);
let _e1362 = (_e1262 == 0i);
let _e1363 = (_e1361 && _e1362);
phi_4415_ = _e1363;
if _e1363 {
let _e1364 = osW;
phi_4415_ = ((_e1271 - _e1364) > (_e1268 - 0.03f));
}
let _e1369 = phi_4415_;
let _e1371 = aq[0u];
let _e1373 = aq[2u];
let _e1374 = (_e1371 > _e1373);
let _e1375 = q_8[0u];
let _e1377 = vec3<f32>(sign(_e1375), 0f, 0f);
let _e1378 = q_8[2u];
let _e1380 = vec3<f32>(0f, 0f, sign(_e1378));
let _e1381 = q_8[2u];
let _e1384 = vec3<f32>(0f, 0.78f, (0.62f * sign(_e1381)));
if _e1362 {
if _e713 {
if (_e1268 > 0.03f) {
let _e1386 = m_1;
phi_7317_ = _e1386;
} else {
let _e1387 = osW;
if (_e1271 > (_e1387 - 0.02f)) {
phi_7316_ = vec3<f32>(0f, 0f, _e1273);
} else {
if (_e1268 < -0.06f) {
phi_7315_ = normalize(vec3<f32>(-(_e1348), (min((_e1354 - _e1268), 0f) * select(0f, 1f, (_e1268 > _e1354))), 0.0001f));
} else {
phi_7315_ = vec3<f32>(0f, 0f, -(_e1273));
}
let _e1403 = phi_7315_;
phi_7316_ = _e1403;
}
let _e1405 = phi_7316_;
phi_7317_ = _e1405;
}
let _e1407 = phi_7317_;
phi_7318_ = _e1407;
} else {
if _e1369 {
phi_7314_ = vec3<f32>(0f, 0f, _e1273);
} else {
let _e1409 = m_1;
phi_7314_ = _e1409;
}
let _e1411 = phi_7314_;
phi_7318_ = _e1411;
}
let _e1413 = phi_7318_;
m_1 = _e1413;
} else {
if (_e1262 == 1i) {
let _e1415 = aq[0u];
let _e1416 = aq[2u];
if (max(_e1415, _e1416) > (_e1285 * 0.78f)) {
phi_7313_ = select(_e1380, _e1377, vec3(_e1374));
} else {
phi_7313_ = _e1384;
}
let _e1423 = phi_7313_;
m_1 = _e1423;
} else {
if (_e1262 == 2i) {
let _e1425 = aq[0u];
let _e1426 = aq[2u];
if ((max(_e1425, _e1426) - 0.01f) > (abs((_e1285 * 0.78f)) - 0.006f)) {
phi_7312_ = select(_e1380, _e1377, vec3(_e1374));
} else {
phi_7312_ = (_e1384 * sign(_e1285));
}
let _e1438 = phi_7312_;
m_1 = _e1438;
} else {
if (_e1262 == 3i) {
let _e1440 = osTree;
let _e1441 = osTree;
m_1 = normalize(((_e1263 / (_e1440 * _e1441)) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
} else {
let _e1446 = (_e1262 == 7i);
phi_4575_ = _e1446;
if _e1446 {
let _e1447 = q_8[1u];
phi_4575_ = (_e1447 < 0.012f);
}
let _e1450 = phi_4575_;
if _e1450 {
m_1 = vec3<f32>(0f, 0.3f, (0.95f * _e1273));
} else {
let _e1453 = (_e1262 == 4i);
let _e1454 = (_e1262 == 6i);
if ((_e1453 || _e1454) || _e1446) {
if _e1453 {
phi_7311_ = (_e1263 * vec3<f32>(15.384616f, 31.249998f, 45.454544f));
} else {
if _e1454 {
let _e1458 = q_8[0u];
let _e1460 = sz[0u];
let _e1463 = q_8[1u];
let _e1464 = sz[1u];
let _e1467 = q_8[2u];
phi_7310_ = (vec3<f32>((_e1458 - (_e1460 * 0.5f)), ((_e1463 - _e1464) * 0.3f), _e1467) * vec3<f32>(124.99999f, 124.99999f, 124.99999f));
} else {
phi_7310_ = ((_e1263 + vec3<f32>(0.045f, -0.024f, 0f)) * vec3<f32>(15.873015f, 28.571428f, 30.30303f));
}
let _e1473 = phi_7310_;
phi_7311_ = _e1473;
}
let _e1475 = phi_7311_;
param_159 = _e1475;
let _e1476 = osFace_f((&param_159));
m_1 = _e1476;
} else {
if (_e1262 == 9i) {
m_1 = vec3<f32>(0f, 0f, 1f);
}
}
}
}
}
}
}
let _e1478 = (_e1359.x > 0.5f);
phi_4658_ = _e1478;
if _e1478 {
phi_4658_ = ((((_e1262 == 1i) || (_e1262 == 2i)) || (_e1262 == 6i)) || (_e1262 == 9i));
}
let _e1487 = phi_4658_;
if _e1487 {
let _e1488 = m_1;
m_1 = _e1488.zyx;
}
if (_e1361 && (_e1262 != 0i)) {
let _e1493 = m_1[2u];
m_1[2u] = (_e1493 * _e1273);
}
let _e1496 = m_1[0u];
let _e1497 = et;
let _e1500 = m_1[1u];
let _e1501 = eh;
let _e1505 = m_1[2u];
let _e1507 = (((_e1497 * _e1496) + (_e1501 * _e1500)) + (_e1343 * _e1505));
let _e1508 = rd_3;
let _e1512 = (_e1507 * select(1f, -1f, (dot(_e1507, _e1508) > 0f)));
n = _e1512;
let _e1513 = osSun;
let _e1514 = dot(_e1512, _e1513);
let _e1518 = osPx;
let _e1525 = (((_e1518 * max(_e1243, 0.1f)) * 1.3f) / max(-(dot(_e1512, _e1508)), 0.2f));
let _e1526 = osSun;
let _e1528 = osSun;
let _e1530 = osSun;
ls = vec3<f32>(dot(_e1526, _e1497), dot(_e1528, _e1501), dot(_e1530, _e1343));
osFat = 0.012f;
phi_7343_ = 0.02f;
phi_7342_ = select(0f, 1f, (_e1244 && (_e1514 > 0f)));
phi_7341_ = 0i;
loop {
let _e1534 = phi_7343_;
let _e1536 = phi_7342_;
let _e1538 = phi_7341_;
local_21 = _e1534;
local_23 = _e1536;
let _e1542 = (((_e1538 < 7i) && _e1361) && (_e1536 > 0.02f));
phi_4751_ = _e1542;
if _e1542 {
let _e1543 = osG;
phi_4751_ = (_e1534 < (0.3f * _e1543));
}
let _e1547 = phi_4751_;
if _e1547 {
let _e1548 = osN;
let _e1551 = ls[0u];
let _e1554 = ((_e1266 * _e1548) + ((_e1551 * _e1534) / _e1269));
let _e1555 = osN;
let _e1560 = osG;
let _e1564 = ls[1u];
let _e1567 = osG;
let _e1570 = ls[2u];
let _e1573 = osG;
param_160 = (_e1554 - (floor((_e1554 / _e1555)) * _e1555));
param_161 = (_e1269 / _e1560);
param_162 = (((_e1268 - 0.026f) + (_e1564 * _e1534)) / _e1567);
param_163 = ((_e1267 + (_e1570 * _e1534)) / _e1573);
let _e1575 = osPlot_f((&param_160), (&param_161), (&param_162), (&param_163));
let _e1576 = osG;
let _e1577 = (_e1575 * _e1576);
let _e1585 = osG;
local_19 = (_e1534 + clamp(_e1577, (0.012f + (0.2f * _e1534)), (0.09f * _e1585)));
local_20 = min(_e1536, clamp((0.5f + ((12f * _e1577) / _e1534)), 0f, 1f));
continue;
} else {
break;
}
continuing {
let _e2653 = local_19;
phi_7343_ = _e2653;
let _e2656 = local_20;
phi_7342_ = _e2656;
phi_7341_ = (_e1538 + 1i);
}
}
let _e2661 = local_21;
phi_7347_ = _e2661;
let _e2666 = local_23;
phi_7345_ = _e2666;
phi_7344_ = 0i;
loop {
let _e1591 = phi_7347_;
let _e1593 = phi_7345_;
let _e1595 = phi_7344_;
local_25 = _e1591;
local_27 = _e1593;
if ((((_e1595 < 4i) && _e713) && (_e1593 > 0.02f)) && (_e1591 < 0.3f)) {
let _e1603 = ls[0u];
let _e1606 = m_1[0u];
let _e1614 = m_1[1u];
let _e1618 = ls[1u];
let _e1621 = m_1[2u];
let _e1625 = ls[2u];
param_164 = vec3<f32>(((fract(((((_e1348 + (_e1603 * _e1591)) + (_e1606 * 0.006f)) / _e1269) + 0.5f)) - 0.5f) * _e1269), ((_e1268 + (_e1614 * 0.006f)) + (_e1618 * _e1591)), ((_e1267 + (_e1621 * 0.006f)) + (_e1625 * _e1591)));
param_165 = _e1269;
let _e1629 = osStone_f((&param_164), (&param_165));
local_22 = (_e1591 + clamp(_e1629, 0.03f, 0.1f));
local_24 = min(_e1593, clamp((0.5f + ((12f * _e1629) / _e1591)), 0f, 1f));
continue;
} else {
break;
}
continuing {
let _e2663 = local_22;
phi_7347_ = _e2663;
let _e2668 = local_24;
phi_7345_ = _e2668;
phi_7344_ = (_e1595 + 1i);
}
}
let _e2672 = local_25;
phi_7351_ = _e2672;
let _e2677 = local_27;
phi_7350_ = _e2677;
phi_7349_ = 0i;
loop {
let _e1639 = phi_7351_;
let _e1641 = phi_7350_;
let _e1643 = phi_7349_;
local_13 = _e1641;
local_14 = _e1641;
local_15 = _e1641;
if (((_e1643 < 5i) && (_e1641 > 0.02f)) && (_e1639 < 2.6f)) {
let _e1649 = osSun;
let _e1651 = (_e1259 + (_e1649 * _e1639));
if _e713 {
param_166 = _e1651;
let _e1652 = osFarB_f((&param_166));
phi_7687_ = _e1652;
} else {
param_167 = _e1651;
let _e1653 = osFarA_f((&param_167));
phi_7687_ = _e1653;
}
let _e1655 = phi_7687_;
local_26 = (_e1639 + max(_e1655, 0.1f));
local_28 = min(_e1641, clamp((0.5f + ((14f * _e1655) / _e1639)), 0f, 1f));
continue;
} else {
break;
}
continuing {
let _e2674 = local_26;
phi_7351_ = _e2674;
let _e2679 = local_28;
phi_7350_ = _e2679;
phi_7349_ = (_e1643 + 1i);
}
}
let _e1664 = osG;
let _e1665 = (_e1271 / _e1664);
phi_7366_ = _e1525;
if _e1361 {
let _e1666 = osG;
phi_7366_ = (_e1525 / _e1666);
}
let _e1669 = phi_7366_;
let _e1670 = osM;
let _e1673 = floor(((_e1266 * _e1670) + 0.5f));
if _e713 {
phi_7357_ = (_e1673 - (floor((_e1673 / 5f)) * 5f));
} else {
if (_e1262 == 9i) {
let _e1679 = q_8[0u];
let _e1683 = (floor(((_e1679 * 36f) + 0.5f)) + 20f);
phi_7356_ = (_e1683 - (floor((_e1683 / 5f)) * 5f));
} else {
let _e1689 = floor((_e1265 * 0.33333334f));
phi_7356_ = (_e1689 - (floor((_e1689 / 5f)) * 5f));
}
let _e1695 = phi_7356_;
phi_7357_ = _e1695;
}
let _e1697 = phi_7357_;
let _e1698 = (_e1275 < 0f);
phi_7358_ = _e1697;
if (_e713 && _e1698) {
phi_7358_ = 3f;
}
let _e1701 = phi_7358_;
param_168 = _e1701;
let _e1702 = osKind_f((&param_168));
let _e1703 = (_e1262 == 3i);
if _e1703 {
let _e1704 = q_8[0u];
let _e1705 = q_8[2u];
let _e1707 = q_8[1u];
phi_7360_ = (vec2<f32>((_e1704 - _e1705), (_e1707 * 0.7f)) * 170f);
} else {
if _e713 {
phi_7359_ = vec2<f32>((_e1266 * 300f), (_e1268 * 20f));
} else {
phi_7359_ = vec2<f32>((_e1266 * 900f), ((_e1267 * 70f) + (_e1268 * 160f)));
}
let _e1720 = phi_7359_;
phi_7360_ = _e1720;
}
let _e1722 = phi_7360_;
param_169 = _e1722;
let _e1723 = noise_f((&param_169));
param_170 = _e1701;
let _e1724 = osVivid_f((&param_170));
let _e1725 = mix(vec3<f32>(1f, 0.72f, 0.36f), _e1724, vec3<f32>(0.28f, 0.28f, 0.28f));
let _e1727 = osW;
param_171 = vec2<f32>(_e1266, clamp((0.5f + ((0.5f * _e1267) / _e1727)), 0f, 1f));
let _e1732 = piece_f((&param_171));
pc = _e1732;
param_172 = 0f;
param_173 = 0.02f;
param_174 = _e1266;
let _e1733 = osUp_f((&param_172), (&param_173), (&param_174));
param_175 = 1f;
param_176 = 0.98f;
param_177 = _e1266;
let _e1734 = osUp_f((&param_175), (&param_176), (&param_177));
let _e1736 = pc;
let _e1737 = (_e1736 * (_e1733 * _e1734));
pc = _e1737;
let _e1740 = pc[0u];
let _e1742 = pc[1u];
let _e1744 = pc[2u];
let _e1749 = (_e1737.xyz / vec3(max(max(_e1740, max(_e1742, _e1744)), 0.04f)));
let _e1758 = osB[i32((_e1673 - (floor((_e1673 / 4f)) * 4f)))];
let _e1763 = given.uEnergy;
let _e1764 = (0.5f + _e1763);
let _e1765 = ((((0.4f + (1.3f * _e1702)) + (0.6f * _e1758)) + _e724) * _e1764);
let _e1773 = osW;
let _e1775 = ((((_e1267 * ((_e1673 - (floor((_e1673 / 2f)) * 2f)) - 0.5f)) * 2f) - _e1773) + 0.02f);
let _e1777 = fract((_e1359.x * 17f));
if (_e1362 && _e713) {
let _e1779 = (_e1268 * 42f);
let _e1780 = floor(_e1779);
let _e1781 = osM;
let _e1789 = (((_e1266 * _e1781) * 5f) + (0.5f * (_e1780 - (floor((_e1780 / 2f)) * 2f))));
param_178 = vec2<f32>(floor(_e1789), _e1780);
let _e1792 = hash21_f((&param_178));
param_179 = 0.4f;
param_180 = 0.5f;
param_181 = abs((fract(_e1779) - 0.5f));
let _e1799 = osUp_f((&param_179), (&param_180), (&param_181));
param_182 = 0.42f;
param_183 = 0.5f;
param_184 = abs((fract(_e1789) - 0.5f));
let _e1803 = osUp_f((&param_182), (&param_183), (&param_184));
param_185 = (_e1669 - 0.008f);
param_186 = 0.004f;
let _e1807 = osIn_f((&param_185), (&param_186));
let _e1815 = (0.3f * _e719);
let _e1819 = given.uTexture;
param_187 = (0.55f - _e1815);
param_188 = (0.75f - _e1815);
param_189 = (_e1723 + (0.1f * _e1819));
let _e1822 = osUp_f((&param_187), (&param_188), (&param_189));
param_190 = (0.1f + (0.2f * _e719));
param_191 = -0.15f;
param_192 = _e1268;
let _e1826 = osUp_f((&param_190), (&param_191), (&param_192));
param_193 = 0.2f;
param_194 = 0.7f;
let _e1830 = m_1[1u];
param_195 = _e1830;
let _e1831 = osUp_f((&param_193), (&param_194), (&param_195));
phi_7549_ = vec3<f32>(0f, 0f, 0f);
phi_7504_ = mix(mix(((vec3<f32>(0.8f, 0.72f, 0.65f) * (0.85f + (0.22f * _e1792))) * (1f - ((0.3f * max(_e1799, _e1803)) * _e1807))), mix(vec3<f32>(0.42f, 0.5f, 0.34f), vec3<f32>(0.48f, 0.62f, 0.26f), vec3(_e719)), vec3((((0.5f + (0.5f * _e719)) * _e1822) * _e1826))), vec3<f32>(0.97f, 0.97f, 0.97f), vec3((_e718 * _e1831)));
} else {
if _e1369 {
param_196 = 0.006f;
param_197 = 0.02f;
param_198 = (_e1268 - (0.014f * _e1723));
let _e1841 = osUp_f((&param_196), (&param_197), (&param_198));
phi_7550_ = vec3<f32>(0f, 0f, 0f);
phi_7505_ = mix(mix(vec3<f32>(0.6f, 0.44f, 0.34f), vec3<f32>(0.8f, 0.68f, 0.55f), vec3(_e1723)), mix(vec3<f32>(0.45f, 0.56f, 0.28f), vec3<f32>(0.96f, 0.96f, 0.96f), vec3(_e718)), vec3(_e1841));
} else {
if _e1362 {
let _e1844 = osN;
let _e1846 = ((_e1266 * _e1844) * 0.5f);
param_199 = vec2<f32>(floor(_e1846), select(5f, 3f, _e1272));
let _e1850 = hash21_f((&param_199));
let _e1853 = abs((fract(_e1846) - 0.5f));
if (_e1850 < 0.3f) {
phi_7378_ = vec3<f32>(0.66f, 0.78f, 0.4f);
} else {
if (_e1850 < 0.55f) {
phi_7377_ = vec3<f32>(0.99f, 0.87f, 0.52f);
} else {
phi_7377_ = select(vec3<f32>(0.86f, 0.86f, 0.6f), vec3<f32>(0.54f, 0.69f, 0.4f), vec3((_e1850 < 0.75f)));
}
let _e1860 = phi_7377_;
phi_7378_ = _e1860;
}
let _e1862 = phi_7378_;
let _e1872 = (fract((_e1850 * 9f)) < 0.55f);
if _e1872 {
phi_7379_ = (_e1665 * 52f);
} else {
let _e1874 = osN;
phi_7379_ = ((_e1266 * _e1874) * 11f);
}
let _e1878 = phi_7379_;
if _e1872 {
phi_7383_ = 52f;
} else {
let _e1879 = osN;
phi_7383_ = (_e1879 * 0.87535214f);
}
let _e1883 = phi_7383_;
let _e1887 = abs((fract(_e1878) - 0.5f));
param_200 = ((_e1669 * _e1883) - 0.5f);
param_201 = 0.25f;
let _e1889 = osIn_f((&param_200), (&param_201));
let _e1899 = pc[3u];
param_202 = 0.3f;
param_203 = 0.1f;
param_204 = _e1887;
let _e1902 = osUp_f((&param_202), (&param_203), (&param_204));
param_205 = (0.118f - _e1669);
param_206 = (0.118f + _e1669);
param_207 = _e1665;
let _e1914 = osUp_f((&param_205), (&param_206), (&param_207));
param_208 = (0.47f - _e1853);
param_209 = 0.02f;
let _e1919 = osIn_f((&param_208), (&param_209));
param_210 = 0.118f;
param_211 = 0.13f;
param_212 = _e1665;
let _e1921 = osUp_f((&param_210), (&param_211), (&param_212));
let _e1932 = given.uKeys;
param_213 = 0.66f;
param_214 = 0.8f;
param_215 = _e1723;
let _e1933 = osUp_f((&param_213), (&param_214), (&param_215));
param_216 = 0.085f;
param_217 = 0.1f;
param_218 = _e1665;
let _e1935 = osUp_f((&param_216), (&param_217), (&param_218));
param_219 = (_e1665 - 0.085f);
param_220 = _e1669;
let _e1940 = osIn_f((&param_219), (&param_220));
param_221 = (_e1665 - 0.062f);
param_222 = _e1669;
let _e1947 = osIn_f((&param_221), (&param_222));
param_223 = (_e1665 - 0.0035f);
param_224 = (_e1669 * 0.7f);
let _e1952 = osIn_f((&param_223), (&param_224));
let _e1954 = osN;
param_225 = -0.15f;
param_226 = 0.15f;
param_227 = sin((((_e1266 * 6.2831855f) * _e1954) * 3f));
let _e1958 = osUp_f((&param_225), (&param_226), (&param_227));
phi_7551_ = vec3<f32>(0f, 0f, 0f);
phi_7506_ = mix(mix(mix(mix(mix((mix(mix(vec3<f32>(0.65f, 0.73f, 0.43f), mix((mix(_e1862, mix(vec3<f32>(0.7f, 0.5f, 0.34f), vec3<f32>(0.97f, 0.75f, 0.38f), vec3(fract((_e1850 * 7f)))), vec3((0.85f * _e719))) * (1f + ((0.14f * ((_e1887 * 4f) - 1f)) * _e1889))), ((_e1749 * 0.6f) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((clamp((_e1899 * 1.6f), 0f, 1f) * mix(0.45f, (_e1902 * (0.6f + (0.4f * _e1723))), (_e1889 * 0.8f))) * 0.7f))), vec3(_e1914)), vec3<f32>(0.36f, 0.5f, 0.3f), vec3(((0.8f * _e1919) * _e1921))) * (0.93f + (0.14f * _e1723))), vec3<f32>(0.95f, 0.95f, 0.95f), vec3((0.88f * _e718))), vec3<f32>(1f, 0.95f, 0.8f), vec3(((_e1932 * _e1933) * _e1935))), vec3<f32>(0.94f, 0.88f, 0.76f), vec3(_e1940)), (vec3<f32>(0.64f, 0.64f, 0.69f) + vec3((0.16f * _e718))), vec3(_e1947)), vec3<f32>(0.98f, 0.97f, 0.93f), vec3((_e1952 * _e1958)));
} else {
if (_e1262 == 1i) {
if _e1374 {
let _e1963 = q_8[2u];
phi_7371_ = _e1963;
} else {
let _e1964 = q_8[0u];
phi_7371_ = _e1964;
}
let _e1966 = phi_7371_;
if _e1374 {
let _e1968 = sz[2u];
phi_7372_ = _e1968;
} else {
let _e1970 = sz[0u];
phi_7372_ = _e1970;
}
let _e1972 = phi_7372_;
let _e1973 = abs(_e1966);
let _e1978 = q_8[1u];
param_228 = max((abs((_e1973 - (_e1972 * 0.52f))) - 0.008f), (abs(((_e1978 - (floor((_e1978 / 0.042f)) * 0.042f)) - 0.023f)) - 0.011f));
param_229 = _e1669;
let _e1987 = osIn_f((&param_228), (&param_229));
let _e1988 = q_8[1u];
let _e1990 = sz[1u];
if _e1374 {
phi_7375_ = _e1973;
} else {
phi_7375_ = 0.02f;
}
let _e1992 = phi_7375_;
let _e1995 = (_e1987 * step((_e1988 + 0.02f), (_e1990 - _e1992)));
let _e2003 = q_8[1u];
param_230 = max((_e1973 - 0.008f), (_e2003 - 0.03f));
param_231 = _e1669;
let _e2006 = osIn_f((&param_230), (&param_231));
let _e2016 = given.uMic;
phi_7556_ = ((mix(vec3<f32>(1f, 0.75f, 0.4f), _e1724, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1995) * (((1.1f * _e1702) * _e1764) + (step(0.3f, _e1777) * ((0.8f * _e724) + (0.7f * _e2016)))));
phi_7507_ = mix(mix(select(vec3<f32>(0.99f, 0.95f, 0.88f), vec3<f32>(0.97f, 0.86f, 0.7f), vec3((_e1777 < 0.4f))), vec3<f32>(0.36f, 0.42f, 0.5f), vec3(_e1995)), (_e1724 * 0.6f), vec3(_e2006));
} else {
if (_e1262 == 2i) {
phi_7557_ = vec3<f32>(0f, 0f, 0f);
phi_7508_ = mix(mix(vec3<f32>(0.86f, 0.36f, 0.25f), ((_e1724 * 0.7f) + vec3<f32>(0.2f, 0.05f, 0f)), vec3((0.12f + (0.25f * _e1702)))), vec3<f32>(0.97f, 0.97f, 0.97f), vec3((0.92f * _e718)));
} else {
if _e1703 {
phi_7558_ = vec3<f32>(0f, 0f, 0f);
phi_7509_ = mix((mix(vec3<f32>(0.35f, 0.5f, 0.27f), vec3<f32>(0.76f, 0.46f, 0.18f), vec3((0.85f * _e719))) * (0.85f + (0.7f * _e1723))), vec3<f32>(0.78f, 0.81f, 0.87f), vec3((_e718 * 0.7f)));
} else {
if (_e1262 == 4i) {
let _e2042 = q_8[1u];
param_232 = (abs((_e2042 - 0.011f)) - 0.008f);
param_233 = _e1669;
let _e2046 = osIn_f((&param_232), (&param_233));
let _e2047 = q_8[0u];
param_234 = 0.1f;
param_235 = 0.2f;
param_236 = abs((fract((_e2047 * 36f)) - 0.5f));
let _e2052 = osUp_f((&param_234), (&param_235), (&param_236));
let _e2053 = (_e2046 * _e2052);
let _e2058 = given.uLevel;
let _e2062 = q_8[0u];
let _e2065 = q_8[1u];
param_237 = (length(vec2<f32>((abs(_e2062) - 0.037f), (_e2065 + 0.028f))) - 0.011f);
param_238 = _e1669;
let _e2070 = osIn_f((&param_237), (&param_238));
phi_7559_ = ((vec3<f32>(1f, 0.8f, 0.45f) * _e2053) * ((0.25f * _e2058) + _e724));
phi_7510_ = mix(mix(vec3<f32>(1f, 0.79f, 0.16f), vec3<f32>(0.25f, 0.33f, 0.42f), vec3(_e2053)), vec3<f32>(0.2f, 0.2f, 0.2f), vec3(_e2070));
} else {
if (_e1262 == 5i) {
let _e2075 = osPx;
if _e713 {
if _e1698 {
let _e2081 = given.uPhrase;
let _e2084 = given.uHits;
phi_7369_ = ((0.9f + _e2081) + _e2084);
} else {
phi_7369_ = (0.7f + (0.2f * _e1765));
}
let _e2089 = phi_7369_;
phi_7370_ = (_e1725 * _e2089);
} else {
phi_7370_ = (vec3<f32>(1f, 0.85f, 0.6f) * (0.4f + _e724));
}
let _e2094 = phi_7370_;
phi_7560_ = (_e2094 * step(abs(_e1275), (0.012f + ((1.3f * _e2075) * _e1243))));
phi_7511_ = vec3<f32>(0.35f, 0.36f, 0.4f);
} else {
if (_e1262 == 6i) {
phi_7561_ = vec3<f32>(0f, 0f, 0f);
phi_7514_ = vec3<f32>(0.7f, 0.48f, 0.4f);
} else {
if (_e1262 == 7i) {
let _e2098 = q_8[1u];
let _e2103 = m_1[1u];
let _e2108 = q_8[0u];
let _e2114 = q_8[1u];
param_239 = max((abs((abs((_e2108 + 0.045f)) - 0.026f)) - 0.011f), (abs((_e2114 - 0.032f)) - 0.009f));
param_240 = _e1669;
let _e2119 = osIn_f((&param_239), (&param_240));
let _e2120 = m_1[2u];
let _e2126 = given.uMic;
phi_7562_ = ((vec3<f32>(1f, 0.7f, 0.35f) * (_e2119 * step(0.5f, abs(_e2120)))) * (0.7f + _e2126));
phi_7515_ = mix(select(vec3<f32>(0.2f, 0.27f, 0.34f), vec3<f32>(0.78f, 0.32f, 0.24f), vec3((_e2098 > 0.014f))), vec3<f32>(0.97f, 0.97f, 0.97f), vec3(((0.8f * _e718) * step(0.5f, _e2103))));
} else {
phi_7516_ = vec3<f32>(0.35f, 0.36f, 0.4f);
if (_e1262 == 9i) {
phi_7516_ = mix(vec3<f32>(0.97f, 0.95f, 0.92f), _e1724, vec3((0.2f + (0.4f * _e1702))));
}
let _e2135 = phi_7516_;
phi_7562_ = vec3<f32>(0f, 0f, 0f);
phi_7515_ = _e2135;
}
let _e2137 = phi_7562_;
let _e2139 = phi_7515_;
phi_7561_ = _e2137;
phi_7514_ = _e2139;
}
let _e2141 = phi_7561_;
let _e2143 = phi_7514_;
phi_7560_ = _e2141;
phi_7511_ = _e2143;
}
let _e2145 = phi_7560_;
let _e2147 = phi_7511_;
phi_7559_ = _e2145;
phi_7510_ = _e2147;
}
let _e2149 = phi_7559_;
let _e2151 = phi_7510_;
phi_7558_ = _e2149;
phi_7509_ = _e2151;
}
let _e2153 = phi_7558_;
let _e2155 = phi_7509_;
phi_7557_ = _e2153;
phi_7508_ = _e2155;
}
let _e2157 = phi_7557_;
let _e2159 = phi_7508_;
phi_7556_ = _e2157;
phi_7507_ = _e2159;
}
let _e2161 = phi_7556_;
let _e2163 = phi_7507_;
phi_7551_ = _e2161;
phi_7506_ = _e2163;
}
let _e2165 = phi_7551_;
let _e2167 = phi_7506_;
phi_7550_ = _e2165;
phi_7505_ = _e2167;
}
let _e2169 = phi_7550_;
let _e2171 = phi_7505_;
phi_7549_ = _e2169;
phi_7504_ = _e2171;
}
let _e2173 = phi_7549_;
let _e2175 = phi_7504_;
if _e713 {
let _e2178 = n[1u];
phi_7502_ = (mix((_e819 * 0.75f), _e821, vec3((0.5f + (0.5f * _e2178)))) * 0.72f);
} else {
let _e2187 = n[1u];
if _e1362 {
phi_7501_ = 1f;
} else {
param_241 = -0.03f;
param_242 = 0.06f;
param_243 = (_e1268 - 0.03f);
let _e2193 = osUp_f((&param_241), (&param_242), (&param_243));
phi_7501_ = (0.72f + (0.28f * _e2193));
}
let _e2197 = phi_7501_;
phi_7502_ = (mix((_e819 * vec3<f32>(0.5f, 0.54f, 0.62f)), (_e821 * vec3<f32>(0.66f, 0.72f, 0.88f)), vec3((0.5f + (0.5f * _e2187)))) * _e2197);
}
let _e2200 = phi_7502_;
param_244 = 0.5f;
param_245 = 0.25f;
param_246 = (abs(_e1270) / _e1269);
let _e2203 = osUp_f((&param_244), (&param_245), (&param_246));
phi_7567_ = _e2173;
if (_e969 && _e1361) {
let _e2205 = osN;
let _e2208 = (fract((_e1266 * _e2205)) - 0.5f);
let _e2212 = given.uLevel;
let _e2219 = local_13;
if _e1362 {
param_247 = 0.25f;
param_248 = 0f;
param_249 = (_e2208 * _e2208);
let _e2231 = osUp_f((&param_247), (&param_248), (&param_249));
phi_7546_ = _e2231;
} else {
phi_7546_ = 0.5f;
}
let _e2233 = phi_7546_;
phi_7567_ = (_e2173 + (((((((_e2175 * _e733) * _e1725) * (_e1702 + (0.4f * _e2212))) * (1f - (_e2219 * clamp((_e1514 * 3f), 0f, 1f)))) * 0.75f) * exp((((0.2f - _e1665) * (_e1665 - 0.2f)) * 40f))) * _e2233));
}
let _e2237 = phi_7567_;
phi_7572_ = _e2237;
if _e713 {
let _e2246 = (((_e1270 * _e1270) + (_e1775 * _e1775)) + (_e1268 * _e1268));
phi_7572_ = (_e2237 + (((((_e2175 * _e1725) * _e1765) * 0.5f) * _e2203) * exp((_e2246 * -200f))));
}
let _e2253 = phi_7572_;
let _e2257 = local_14;
let _e2262 = (_e1262 == 8i);
phi_7583_ = ((_e2175 * (_e2200 + ((_e823 * max(_e1514, 0f)) * _e2257))) + _e2253);
if _e2262 {
let _e2264 = x_3[0u];
let _e2267 = x_3[2u];
let _e2275 = x_3[2u];
let _e2277 = x_3[0u];
g_2 = vec2<f32>(sin(((_e2264 * 41f) + (1.6f * sin(((_e2267 * 23f) + (_e855 * 0.4f)))))), sin(((_e2275 * 37f) + (1.7f * sin(((_e2277 * 29f) - (_e855 * 0.3f)))))));
let _e2286 = rd_3;
let _e2288 = g_2[0u];
let _e2291 = g_2[1u];
r_1 = reflect(_e2286, normalize(vec3<f32>((_e2288 * 0.06f), 1f, (_e2291 * 0.06f))));
let _e2297 = r_1[1u];
r_1[1u] = abs(_e2297);
let _e2300 = r_1;
param_250 = _e2300;
param_251 = _e819;
param_252 = _e821;
param_253 = _e823;
param_254 = 0.7f;
let _e2301 = osSky_f((&param_250), (&param_251), (&param_252), (&param_253), (&param_254));
let _e2302 = rd_3[1u];
let _e2306 = rd_3[1u];
let _e2314 = local_15;
let _e2324 = pc[3u];
let _e2328 = g_2[1u];
let _e2341 = g_2[0u];
let _e2348 = given.uKeys;
let _e2349 = g_2[0u];
let _e2350 = g_2[1u];
param_255 = 1.3f;
param_256 = 1.9f;
param_257 = (_e2349 + _e2350);
let _e2352 = osUp_f((&param_255), (&param_256), (&param_257));
phi_7583_ = (mix(mix((mix((vec3<f32>(0.08f, 0.16f, 0.24f) * _e910), _e2301, vec3((0.3f + ((0.7f * (1f + min(_e2302, 0f))) * (1f + min(_e2306, 0f)))))) * mix(0.6f, 1f, _e2314)), (vec3<f32>(0.86f, 0.92f, 0.97f) * (_e821 + vec3<f32>(0.3f, 0.3f, 0.3f))), vec3((0.7f * _e718))), (_e1749 * 0.8f), vec3(((0.4f * clamp((_e2324 * 1.5f), 0f, 1f)) * (0.7f + (0.3f * _e2328))))) + (((((_e1725 * _e1765) * _e2203) * exp(((((-(_e1270) * _e1270) * 1800f) + (_e1775 * 10f)) + (_e2341 * 0.6f)))) * 0.4f) + (vec3<f32>(0.8f, 0.75f, 0.6f) * (_e2348 * _e2352))));
}
let _e2358 = phi_7583_;
let _e2361 = given.uLoop;
let _e2366 = osM;
let _e2373 = given.uHits;
let _e2374 = (1f - _e2373);
let _e2376 = ((length(vec2<f32>(((((fract(((_e1266 * 5f) - _e2361)) - 0.5f) * _e1269) * _e2366) * 0.2f), _e1267)) - 0.2f) - (0.6f * _e2374));
phi_7586_ = _e2358;
if _e2262 {
phi_7586_ = (_e2358 + (((vec3<f32>(1f, 0.85f, 0.6f) * _e2373) * exp(((-(_e2376) * _e2376) * 450f))) * 1.6f));
}
let _e2386 = phi_7586_;
param_258 = _e1266;
param_259 = (1f - (0.5f * _e736));
let _e2389 = osGap_f((&param_258), (&param_259));
let _e2399 = (_e2386 + ((vec3<f32>(0.2f, 0.2f, 0.2f) + (_e2175 * 0.8f)) * ((vec3<f32>(0.55f, 0.45f, 0.25f) * _e736) * exp(((-(_e2389) * _e2389) * 260f)))));
phi_6206_ = _e1361;
if _e1361 {
phi_6206_ = _e790;
}
let _e2401 = phi_6206_;
phi_7590_ = _e2399;
if _e2401 {
param_260 = _e1266;
param_261 = _e2361;
let _e2402 = osGap_f((&param_260), (&param_261));
let _e2405 = (abs(_e2402) - (0.3f * _e2374));
let _e2409 = given.uKind[4i];
if _e1703 {
phi_7589_ = (0.6f * _e2373);
} else {
phi_7589_ = 0f;
}
let _e2424 = phi_7589_;
phi_7590_ = mix(_e2399, ((_e2175 + vec3<f32>(0.12f, 0.12f, 0.12f)) * ((_e2409 * 1.1f) + vec3<f32>(0.25f, 0.25f, 0.25f))), vec3((-(_e753) * max(((clamp((_e2373 * 1.5f), 0f, 1f) * exp(((-(_e2405) * _e2405) * 500f))) * 0.8f), _e2424))));
}
let _e2430 = phi_7590_;
if _e713 {
let _e2435 = given.uSpace;
let _e2444 = x_3[1u];
param_262 = 0f;
param_263 = -0.8f;
param_264 = (_e2444 + (0.3f * (_e883 - 0.5f)));
let _e2448 = osUp_f((&param_262), (&param_263), (&param_264));
phi_7668_ = mix(_e2430, _e1138, vec3(max((1f - exp((-(max((_e1243 - 1.65f), 0f)) * ((0.2f + (0.25f * _e2435)) + (0.15f * _e885))))), (_e2448 * 0.9f))));
} else {
let _e2455 = given.uSpace;
param_265 = 1f;
param_266 = 3.2f;
param_267 = _e1243;
let _e2458 = osUp_f((&param_265), (&param_266), (&param_267));
phi_7668_ = mix(_e2430, mix(_e819, _e821, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(((0.12f + (0.3f * _e2455)) * _e2458)));
}
let _e2463 = phi_7668_;
if _e713 {
param_268 = _e1254;
let _e2470 = osVivid_f((&param_268));
param_269 = _e1254;
let _e2472 = osKind_f((&param_269));
let _e2478 = given.uMic;
phi_7670_ = (mix(vec3<f32>(1f, 0.72f, 0.36f), _e2470, vec3<f32>(0.3f, 0.3f, 0.3f)) * (((0.22f + (0.4f * _e2472)) + (0.3f * _e724)) + (0.4f * _e2478)));
} else {
phi_7670_ = (vec3<f32>(1f, 0.77f, 0.45f) * (0.1f + (0.9f * _e724)));
}
let _e2486 = phi_7670_;
phi_7674_ = (mix(select(_e1138, _e2463, vec3(_e1244)), mix(vec3<f32>(0.22f, 0.15f, 0.18f), vec3<f32>(0.02f, 0.03f, 0.08f), _e812), vec3((_e1245 * 0.24f))) + (_e2486 * exp((_e1246 * -76f))));
phi_7672_ = 0i;
loop {
let _e2490 = phi_7674_;
let _e2492 = phi_7672_;
local_16 = _e2490;
local_17 = _e2490;
let _e2494 = ((_e2492 < 8i) && _e1361);
phi_6385_ = _e2494;
if _e2494 {
phi_6385_ = (_e2373 > 0.01f);
}
let _e2497 = phi_6385_;
if _e2497 {
if (_e2492 < 2i) {
phi_7677_ = vec3<f32>(12.6f, -0.28f, 0.16f);
} else {
if (_e2492 < 4i) {
phi_7676_ = vec3<f32>(16.6f, -0.17f, 0.15f);
} else {
phi_7676_ = select(vec3<f32>(15.6f, 0.29f, 0.15f), vec3<f32>(12.6f, 0.17f, 0.15f), vec3((_e2492 < 6i)));
}
let _e2504 = phi_7676_;
phi_7677_ = _e2504;
}
let _e2506 = phi_7677_;
at = _e2506;
let _e2514 = f32((_e2492 - (i32(floor((f32(_e2492) / f32(2i)))) * 2i)));
let _e2516 = at[0u];
let _e2520 = ((_e2516 * 0.20943953f) - 3.1415927f);
let _e2521 = (0.5f * _e2520);
f_2 = vec2<f32>(cos(_e2521), sin(_e2521));
if _e787 {
let _e2525 = f_2;
param_270 = _e2525;
let _e2526 = osTri_f((&param_270));
f_2 = _e2526;
}
let _e2528 = f_2[0u];
let _e2530 = osP[0u];
let _e2533 = f_2[1u];
let _e2535 = osP[1u];
let _e2538 = f_2[1u];
let _e2539 = osP[0u];
let _e2541 = f_2[0u];
let _e2542 = osP[1u];
f_2 = vec2<f32>(((_e2528 * _e2530) - (_e2533 * _e2535)), ((_e2538 * _e2539) + (_e2541 * _e2542)));
let _e2548 = vec3<f32>(sin(_e2520), 0f, cos(_e2520));
let _e2549 = f_2[0u];
let _e2551 = f_2[1u];
let _e2555 = at[1u];
let _e2558 = f_2[0u];
let _e2560 = f_2[1u];
let _e2564 = at[2u];
let _e2572 = ro_2;
let _e2573 = (((_e2548 + (((_e2548 * _e2549) + vec3<f32>(0f, _e2551, 0f)) * _e2555)) + ((vec3<f32>(0f, _e2558, 0f) - (_e2548 * _e2560)) * ((_e2564 + 0.02f) + ((0.1f + (0.07f * _e2514)) * _e2374)))) - _e2572);
let _e2574 = rd_3;
let _e2575 = dot(_e2573, _e2574);
let _e2580 = osG;
let _e2581 = (((0.075f + (0.015f * _e2514)) + (0.05f * _e2374)) * _e2580);
let _e2582 = (_e1238 < 0f);
phi_6533_ = _e2582;
if !(_e2582) {
phi_6533_ = (_e2575 < (_e1238 + 0.05f));
}
let _e2587 = phi_6533_;
phi_7696_ = _e2490;
if _e2587 {
let _e2593 = osBuild;
param_271 = 1.1f;
param_272 = -0.2f;
param_273 = ((dot(_e2573, _e2573) - (_e2575 * _e2575)) / (_e2581 * _e2581));
let _e2602 = osUp_f((&param_271), (&param_272), (&param_273));
phi_7696_ = mix(_e2490, (mix(vec3<f32>(0.99f, 0.96f, 0.92f), vec3<f32>(0.42f, 0.44f, 0.52f), vec3(_e718)) * _e910), vec3((((0.88f * sqrt(_e2373)) * (1f + min(_e2593, 0f))) * _e2602)));
}
let _e2607 = phi_7696_;
local_29 = _e2607;
continue;
} else {
break;
}
continuing {
let _e2735 = local_29;
phi_7674_ = _e2735;
phi_7672_ = (_e2492 + 1i);
}
}
let _e2610 = local_16;
let _e2613 = given.uTone;
let _e2618 = local_17;
return mix(_e2618, smoothstep(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), _e2610), vec3((0.3f * (_e2613 - 0.4f))));
}
fn worldStand_f(p_16: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_274: f32;
var phi_7697_: f32;
let _e503 = given.uStand[0u];
param_274 = _e503;
let _e504 = rot_f((&param_274));
let _e505 = (*p_16);
(*p_16) = (_e504 * _e505);
let _e509 = given.uBend[0u];
if (_e509 > 1.5f) {
let _e511 = (6.2831855f / _e509);
let _e512 = (*p_16);
let _e513 = length(_e512);
if (_e513 > 0.00001f) {
let _e516 = (*p_16)[1u];
let _e518 = (*p_16)[0u];
phi_7697_ = atan2(_e516, _e518);
} else {
phi_7697_ = 0f;
}
let _e521 = phi_7697_;
let _e528 = abs(((_e521 - (floor((_e521 / _e511)) * _e511)) - (3.1415927f / _e509)));
(*p_16) = (vec2<f32>(cos(_e528), sin(_e528)) * _e513);
}
let _e535 = given.uBend[1u];
let _e537 = (*p_16);
let _e538 = (*p_16);
let _e543 = (*p_16);
(*p_16) = (_e543 * max(0.2f, (1f + ((0.55f * _e535) * dot(_e537, _e538)))));
let _e547 = given.uBend[2u];
let _e550 = (*p_16)[1u];
let _e553 = given.uTime;
let _e557 = (*p_16)[1u];
let _e565 = (*p_16)[0u];
let _e570 = (*p_16)[0u];
let _e579 = (*p_16);
(*p_16) = (_e579 + (vec2<f32>((sin(((_e550 * 9f) + (_e553 * 0.53f))) + (0.6f * sin(((_e557 * 21f) - (_e553 * 0.71f))))), (sin(((_e565 * 8f) - (_e553 * 0.47f))) + (0.6f * sin(((_e570 * 19f) + (_e553 * 0.67f)))))) * (0.02f * _e547)));
let _e581 = (*p_16);
let _e584 = given.uStand[3u];
let _e588 = given.uStand;
return ((_e581 / vec2(_e584)) + _e588.yz);
}
fn main_1() {
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var param_278: vec2<f32>;
var param_279: vec3<f32>;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var phi_7174_: vec2<f32>;
var phi_7175_: vec3<f32>;
let _e509 = given.uOwn[6i];
osG = (1f + (1.2f * max(-(_e509), 0f)));
let _e514 = osG;
osN = (2f * floor(((30f / _e514) + 0.5f)));
osM = 48f;
let _e520 = gl_FragCoord_1[0u];
let _e523 = given.uRes[1u];
let _e525 = gl_FragCoord_1[1u];
let _e527 = gl_FragCoord_1;
let _e532 = vec4<f32>(_e520, (_e523 - _e525), _e527.z, _e527.w).xy;
let _e534 = given.uRes;
let _e538 = ((_e532 - (_e534 * 0.5f)) / vec2(_e523));
let _e540 = given.uSize;
let _e543 = (_e538 / vec2((0.5f + _e540)));
let _e545 = given.uWorld;
let _e546 = (_e545 > 0.5f);
phi_7174_ = _e543;
if _e546 {
param_275 = _e543;
let _e547 = worldStand_f((&param_275));
phi_7174_ = _e547;
}
let _e549 = phi_7174_;
param_276 = _e549;
let _e550 = render_f((&param_276));
let _e551 = max(_e550, vec3<f32>(0f, 0f, 0f));
phi_7175_ = _e551;
if _e546 {
param_277 = _e551;
param_278 = _e538;
let _e552 = worldColour_f((&param_277), (&param_278));
phi_7175_ = _e552;
}
let _e554 = phi_7175_;
param_279 = _e554;
let _e556 = given.uHue;
param_280 = _e556;
let _e557 = hueShift_f((&param_279), (&param_280));
param_281 = _e557;
let _e558 = grade_f((&param_281));
let _e560 = given.uTime;
param_282 = (_e532 + vec2((fract(_e560) * 91.7f)));
let _e565 = hash21_f((&param_282));
let _e570 = clamp((_e558 + vec3(((_e565 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e570.x, _e570.y, _e570.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
