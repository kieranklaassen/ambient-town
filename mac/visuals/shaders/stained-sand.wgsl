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
var<private> ssM: vec4<f32>;
var<private> ssN: vec4<f32>;
var<private> ssO: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> ssTooth: vec3<f32>;
var<private> ssOut: array<vec2<f32>, 9>;
var<private> ssDeep: vec3<f32>;
var<private> ssE: array<vec4<f32>, 9>;
var<private> ssA: array<vec4<f32>, 9>;
var<private> ssHzn: vec3<f32>;
var<private> ssZen: vec3<f32>;
var<private> ssSun: vec3<f32>;
var<private> ssL: vec3<f32>;
var<private> ssSand: vec3<f32>;
var<private> ssBall: vec3<f32>;
var<private> ssAmb: vec3<f32>;
var<private> ssGust: f32;
var<private> ssGrow: f32;
var<private> ssLean: f32;
var<private> ssMist: f32;
var<private> ssWet: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e515 = (*p);
(*p) = fract((_e515 * vec2<f32>(105.354f, 406.228f)));
let _e518 = (*p);
let _e519 = (*p);
let _e522 = (*p);
(*p) = (_e522 + vec2(dot(_e518, (_e519 + vec2<f32>(47.04f, 47.04f)))));
let _e526 = (*p)[0u];
let _e528 = (*p)[1u];
return fract((_e526 * _e528));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e515 = (*c);
let _e523 = (*c)[2u];
let _e527 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e515.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e527)) * _e523);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e517 = (*c_1);
let _e522 = (*c_1);
let _e528 = (*c_1)[2u];
let _e530 = (*c_1)[1u];
let _e533 = mix(vec4<f32>(_e517.z, _e517.y, -1f, 0.6666667f), vec4<f32>(_e522.y, _e522.z, 0f, -0.33333334f), vec4(step(_e528, _e530)));
q = _e533;
let _e536 = (*c_1)[0u];
let _e541 = (*c_1)[0u];
let _e546 = q[0u];
let _e547 = (*c_1)[0u];
r = mix(vec4<f32>(_e533.x, _e533.y, _e533.w, _e536), vec4<f32>(_e541, _e533.y, _e533.z, _e533.x), vec4(step(_e546, _e547)));
let _e552 = r[0u];
let _e554 = r[3u];
let _e556 = r[1u];
let _e558 = (_e552 - min(_e554, _e556));
let _e560 = r[2u];
let _e561 = r[3u];
let _e562 = r[1u];
let _e569 = r[0u];
let _e572 = r[0u];
return vec3<f32>(abs((_e560 + ((_e561 - _e562) / ((6f * _e558) + 0.000001f)))), (_e558 / (_e569 + 0.000001f)), _e572);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6085_: bool;
let _e519 = given.uCalm;
let _e520 = (_e519 <= 0f);
phi_6085_ = _e520;
if _e520 {
let _e522 = given.uPull;
phi_6085_ = (_e522 <= 0f);
}
let _e525 = phi_6085_;
if _e525 {
let _e526 = (*c_2);
return _e526;
}
let _e527 = (*c_2);
param = _e527;
let _e528 = gradeToHsv_f((&param));
h = _e528;
let _e530 = given.uArcMid;
let _e532 = given.uArcWide;
let _e534 = h[0u];
let _e542 = h[1u];
let _e545 = h[2u];
param_1 = vec3<f32>(fract((_e530 + (_e532 * sin((6.2831855f * (_e534 - 0.32f)))))), (_e542 * 0.9f), _e545);
let _e547 = gradeToRgb_f((&param_1));
let _e548 = (*c_2);
let _e550 = given.uPull;
(*c_2) = mix(_e548, _e547, vec3(_e550));
let _e553 = (*c_2);
let _e555 = (*c_2);
(*c_2) = mix(_e555, vec3(dot(_e553, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e519));
let _e559 = min(_e519, 0.5f);
let _e560 = (*c_2);
return ((_e560 * (1f - (0.2f * _e559))) + vec3((0.024f * _e559)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e516 = (*turn);
let _e517 = (_e516 * 6.2831855f);
let _e518 = cos(_e517);
let _e519 = (*c_3);
let _e521 = (*c_3);
let _e526 = (*c_3);
return (((_e519 * _e518) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e521) * sin(_e517))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e526)) * (1f - _e518)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e515 = (*c_4);
return dot(_e515, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6448_: f32;
var phi_6449_: vec3<f32>;
var phi_6450_: f32;
let _e519 = (*c_5);
let _e523 = given.uTouch[0u];
(*c_5) = (min(_e519, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e523)));
let _e527 = (*c_5);
let _e530 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e527, vec3((1f + (select(1.1f, 0.7f, (_e530 < 0f)) * _e530)))), vec3<f32>(0f, 0f, 0f));
let _e538 = (*c_5);
param_2 = _e538;
let _e539 = worldLight_f((&param_2));
let _e542 = given.uTouch[3u];
phi_6448_ = _e539;
if (_e542 > 0f) {
let _e544 = (*c_5);
(*c_5) = max((_e544 + vec3((_e542 * (1f - (2f * min(_e539, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e552 = (*c_5);
param_3 = _e552;
let _e553 = worldLight_f((&param_3));
phi_6448_ = _e553;
}
let _e555 = phi_6448_;
let _e557 = given.uToned;
if (_e557 > 0f) {
let _e559 = clamp(_e555, 0f, 1f);
if (_e559 < 0.5f) {
let _e563 = given.uTones[0i];
let _e566 = given.uTones[1i];
phi_6449_ = mix(_e563, _e566, vec3(smoothstep(0f, 0.5f, _e559)));
} else {
let _e572 = given.uTones[1i];
let _e575 = given.uTones[2i];
phi_6449_ = mix(_e572, _e575, vec3(smoothstep(0.5f, 1f, _e559)));
}
let _e580 = phi_6449_;
let _e581 = (*c_5);
(*c_5) = mix(_e581, _e580, vec3(_e557));
}
let _e584 = (*c_5);
param_4 = _e584;
let _e585 = worldLight_f((&param_4));
let _e587 = (*c_5);
let _e590 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e585), _e587, vec3((1f + (select(1.2f, 1f, (_e590 < 0f)) * _e590)))), vec3<f32>(0f, 0f, 0f));
let _e600 = given.uMist[3u];
if (_e600 > 0f) {
let _e603 = (*p_1)[1u];
let _e605 = clamp((0.5f + _e603), 0f, 1f);
let _e607 = given.uMistFrom;
if (_e607 < 0f) {
phi_6450_ = mix(1f, (1f - _e605), -(_e607));
} else {
phi_6450_ = mix(1f, _e605, _e607);
}
let _e614 = phi_6450_;
let _e615 = (*c_5);
let _e617 = given.uMist;
(*c_5) = mix(_e615, _e617.xyz, vec3(clamp((_e600 * mix(1f, (1.4f * _e614), abs(_e607))), 0f, 1f)));
}
let _e626 = (*c_5);
let _e628 = given.uEdge;
let _e629 = (*p_1);
return (_e626 * (1f - (_e628 * smoothstep(0.3f, 1.05f, length((_e629 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ssIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e516 = (*d);
let _e518 = (*w);
(*d) = clamp((0.5f - ((0.5f * _e516) / _e518)), 0f, 1f);
let _e522 = (*d);
let _e523 = (*d);
let _e525 = (*d);
return ((_e522 * _e523) * (3f - (2f * _e525)));
}
fn ssHump_f(x: ptr<function, f32>) -> f32 {
let _e515 = (*x);
(*x) = ((fract(_e515) * 2f) - 1f);
let _e519 = (*x);
let _e521 = (*x);
return ((-4f * _e519) * (1f - abs(_e521)));
}
fn ssBandDye_f(t: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, d_1: ptr<function, f32>, px: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
let _e520 = ssM[3u];
let _e524 = given.uOwn[4i];
let _e528 = (*q_1)[1u];
let _e530 = (*q_1)[0u];
let _e534 = (*q_1)[0u];
param_5 = (_e534 * 0.7f);
let _e536 = ssHump_f((&param_5));
let _e539 = (*d_1);
let _e542 = ssM[3u];
let _e548 = (*t);
let _e549 = (*t);
let _e552 = (*px);
let _e554 = (*px);
return mix(_e548, ((_e549 * 0.2f) + vec3<f32>(0.78f, 0.72f, 0.64f)), vec3((max((0.85f * _e520), clamp(_e524, 0f, 1f)) * smoothstep((0.043f - _e552), (0.047f + _e554), (abs((fract(mix((((_e528 + (0.35f * _e530)) * 4f) + (0.5f * _e536)), (_e539 * -5.882353f), _e542)) - 0.5f)) * 0.17f)))));
}
fn ssDye_f(i: ptr<function, i32>) -> vec3<f32> {
var c_6: vec3<f32>;
var phi_961_: bool;
var phi_6255_: vec3<f32>;
var phi_6257_: vec3<f32>;
let _e516 = ssM;
let _e518 = ssN;
let _e521 = ssO;
let _e526 = given.uOwn[6i];
let _e527 = (_e526 != 0f);
phi_961_ = _e527;
if _e527 {
let _e528 = (*i);
let _e531 = ssOut[_e528][1u];
phi_961_ = (_e531 > -0.5f);
}
let _e534 = phi_961_;
phi_6255_ = (((mat4x3<f32>(vec3<f32>(0.92f, 0.008f, 0.05f), vec3<f32>(0.01f, 0.62f, 0.66f), vec3<f32>(1f, 0.5f, 0.02f), vec3<f32>(0.98f, 0.1f, 0.36f)) * _e516) + (mat4x3<f32>(vec3<f32>(0.42f, 0.8f, 0.03f), vec3<f32>(0.27f, 0.07f, 0.78f), vec3<f32>(0.02f, 0.4f, 0.8f), vec3<f32>(0.01f, 0.55f, 0.42f)) * _e518)) + (vec3<f32>(0.98f, 0.3f, 0.1f) * _e521));
if _e534 {
let _e535 = (*i);
let _e538 = ssOut[_e535][1u];
let _e542 = (*i);
let _e545 = ssOut[_e542][1u];
phi_6255_ = ((mat4x3<f32>(vec3<f32>(0.92f, 0.008f, 0.05f), vec3<f32>(0.01f, 0.62f, 0.66f), vec3<f32>(1f, 0.5f, 0.02f), vec3<f32>(0.98f, 0.1f, 0.36f)) * select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e538) == vec4<f32>(0f, 1f, 2f, 3f)))) + (mat4x3<f32>(vec3<f32>(0.42f, 0.8f, 0.03f), vec3<f32>(0.27f, 0.07f, 0.78f), vec3<f32>(0.02f, 0.4f, 0.8f), vec3<f32>(0.01f, 0.55f, 0.42f)) * select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e545) == vec4<f32>(4f, 5f, 6f, 7f)))));
}
let _e553 = phi_6255_;
let _e556 = given.uOwn[7i];
let _e557 = abs(_e556);
phi_6257_ = _e553;
if (_e557 > 0f) {
let _e559 = (*i);
let _e561 = ((_e559 * 3i) + 4i);
let _e571 = given.uKind[(_e561 - (i32(floor((f32(_e561) / f32(5i)))) * 5i))];
c_6 = _e571;
let _e573 = c_6[0u];
let _e575 = c_6[1u];
let _e578 = c_6[2u];
let _e582 = (_e571 / vec3(max(max(_e573, _e575), max(_e578, 0.05f))));
c_6 = _e582;
let _e587 = (*i);
phi_6257_ = mix(_e553, (((_e582 * _e582) * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e582 * 0.75f))) * (0.96f - (0.22f * f32((_e587 & 1i))))), vec3(_e557));
}
let _e596 = phi_6257_;
let _e599 = given.uKind[0i];
let _e601 = ssM[1u];
let _e605 = given.uKind[1i];
let _e607 = ssM[3u];
let _e612 = given.uKind[2i];
let _e614 = ssN[2u];
let _e619 = given.uKind[3i];
let _e621 = ssN[0u];
let _e626 = given.uKind[4i];
let _e627 = ssO;
let _e631 = ssM[0u];
let _e633 = ssM[2u];
let _e636 = ssN[1u];
let _e639 = ssN[3u];
let _e646 = (_e596 + ((((((((_e599 * _e601) + (_e605 * _e607)) + (_e612 * _e614)) + (_e619 * _e621)) + (_e626 * _e627)) + (_e596 * (((_e631 + _e633) + _e636) + _e639))) * 0.12f) - (_e596 * 0.06f)));
let _e648 = ssDeep[0u];
let _e650 = ssDeep[1u];
let _e656 = ssDeep[2u];
return ((_e646 * (vec3(_e648) + (_e646 * _e650))) + vec3(_e656));
}
fn ssShape_f(q_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var tooth: vec2<f32>;
var c_7: vec2<f32>;
var n: vec2<f32>;
var a: vec3<f32>;
var b: vec3<f32>;
var tt: vec3<f32>;
let _e522 = (*q_2)[0u];
let _e523 = (*q_2)[0u];
let _e524 = (_e522 * _e523);
let _e526 = (*q_2)[1u];
let _e529 = (*q_2)[0u];
let _e530 = (*q_2)[1u];
let _e532 = (*q_2)[1u];
let _e538 = ssM[1u];
let _e542 = ((fract(mix(((_e526 * 0.239f) - 0.048f), (((_e529 + ((0.75f * _e530) * _e532)) * 1.05f) + 0.143f), _e538)) * 2f) - 1f);
let _e544 = abs(_e542);
let _e547 = (*q_2)[0u];
let _e548 = (0.17f * ((-4f * _e542) * (1f - _e544)));
let _e549 = (_e547 - _e548);
let _e551 = sign((_e549 + 0.00001f));
let _e553 = ssN[2u];
let _e554 = ssO;
let _e555 = (_e553 + _e554);
let _e556 = abs(_e549);
let _e557 = (*q_2)[0u];
let _e559 = ssTooth[0u];
let _e562 = ssTooth[2u];
let _e563 = (*q_2)[1u];
let _e568 = (*q_2)[1u];
let _e570 = ssTooth[1u];
let _e572 = vec2<f32>((abs(((_e557 - _e559) - (_e562 * _e563))) - 0.035f), (_e568 - _e570));
tooth = _e572;
let _e573 = (*q_2);
let _e575 = ssM[3u];
let _e577 = ssM;
let _e580 = ssN[3u];
let _e586 = (*q_2)[1u];
let _e590 = ssN[0u];
let _e595 = mix(mix((_e573 - vec2<f32>((0.05f * _e575), (dot(_e577, vec4<f32>(0.62f, 0f, 0.4f, 0.38f)) + (1.12f * _e580)))), vec2<f32>((_e556 + 1.35f), (_e586 - 0.86f)), vec2(_e590)), max(_e572, vec2<f32>(0f, 0f)), vec2(_e555));
c_7 = _e595;
let _e596 = length(_e595);
let _e598 = c_7[0u];
let _e601 = (*q_2)[0u];
let _e602 = ssTooth[0u];
let _e608 = (_e595 / vec2(max(_e596, 0.0001f)));
n = _e608;
let _e609 = ssM;
let _e612 = ssN;
let _e616 = n[0u];
let _e617 = ssN[0u];
let _e621 = n[1u];
let _e623 = c_7[0u];
let _e627 = ssN[3u];
let _e629 = c_7[1u];
let _e634 = (*q_2);
let _e639 = ssN[1u];
let _e643 = ssM[2u];
let _e644 = ssN[3u];
let _e645 = (_e643 + _e644);
let _e646 = ssM[3u];
let _e647 = ssN[1u];
let _e649 = ssM[2u];
let _e650 = ssN[3u];
let _e656 = ssM[0u];
let _e658 = ssM[1u];
let _e662 = (-(_e608) * _e645);
let _e666 = (*q_2);
let _e668 = ssM[3u];
let _e672 = ssM[3u];
let _e678 = (*q_2)[1u];
let _e681 = ((_e678 - (_e556 * 1.1f)) + 0.1f);
let _e685 = (_e681 - (floor((_e681 / 0.25f)) * 0.25f));
let _e688 = sign((_e685 + -0.124999f));
let _e692 = ((abs((_e685 - 0.125f)) - 0.02f) - (0.08f * _e556));
let _e706 = ssN[0u];
b = mix((vec3<f32>((((dot(vec3<f32>(_e645, _e649, _e650), vec3<f32>(-(_e596), 0.285f, 0.2f)) - _e656) - _e658) - _e555), _e662.x, _e662.y) + (vec3<f32>((dot(((_e666 + vec2<f32>(0.58f, 0f)) - (vec2<f32>(0.63f, 0.38f) * _e668)), vec2<f32>(-0.906f, 0.423f)) - (0.05f * _e672)), -0.906f, 0.423f) * (_e646 + _e647))), mix(vec3<f32>((_e692 * -0.67f), (_e551 * ((0.74f * _e688) + 0.05f)), (-0.67f * _e688)), vec3<f32>((_e556 - 0.085f), _e551, 0f), vec3(step((_e692 * 0.67f), (0.085f - _e556)))), vec3(_e706));
let _e710 = (1f - (_e524 * _e524));
let _e711 = (*q_2)[1u];
let _e721 = (*q_2)[0u];
let _e726 = ssM[1u];
let _e730 = b[0u];
let _e731 = (*q_2)[0u];
let _e734 = ssM[1u];
b[0u] = mix(_e730, (abs(_e731) - 1f), _e734);
let _e736 = (*q_2)[1u];
let _e738 = (*q_2)[0u];
let _e742 = ssN[2u];
let _e745 = (max((_e736 - 0.15f), (abs(_e738) - 1.1f)) + (9f * (1f - _e742)));
let _e747 = tooth[0u];
let _e749 = tooth[1u];
let _e750 = step(_e747, _e749);
let _e751 = tooth[0u];
let _e752 = tooth[1u];
let _e759 = vec3<f32>(((_e596 + min(max(_e751, _e752), 0f)) - 0.014f), (sign(((_e601 - _e602) + 0.00001f)) * (1f - _e750)), _e750);
tt = _e759;
let _e762 = tt[0u];
let _e767 = mix(mix(mix(mix(vec3<f32>(((_e596 - dot(_e609, vec4<f32>(0.76f, 0f, 0.485f, 0.86f))) - dot(_e612, vec4<f32>(1.68f, 0f, 0f, 0.38f))), (_e616 * mix(1f, _e551, _e617)), _e621), vec3<f32>((abs(_e623) - 0.38f), sign((_e598 + 0.00001f)), 0f), vec3((_e627 * step(_e629, 0f)))), vec3<f32>(dot((_e634 - vec2<f32>(0.52f, 0f)), vec2<f32>(0.986f, 0.166f)), 0.986f, 0.166f), vec3(_e639)), (vec3<f32>(((_e711 - 0.02f) - ((0.31f + _e548) * _e710)), (((1.43f * (1f - (2f * _e544))) * _e710) + ((0.56f * _e524) * _e721)), 1f) * 0.72f), vec3(_e726)), mix(_e759, vec3<f32>(_e745, 0f, 1f), vec3(step(_e745, _e762))), vec3(_e555));
a = _e767;
let _e768 = b;
let _e770 = a[0u];
let _e771 = b[0u];
return mix(_e767, _e768, vec3(step(_e770, _e771)));
}
fn ssPick_f(k: ptr<function, i32>, q_3: ptr<function, vec2<f32>>) {
var param_6: f32;
let _e517 = (*k);
ssM = select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e517) == vec4<i32>(0i, 1i, 2i, 3i)));
let _e521 = (*k);
ssN = select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e521) == vec4<i32>(4i, 5i, 6i, 7i)));
let _e525 = (*k);
ssO = select(0f, 1f, (_e525 == 9i));
let _e529 = ssN[2u];
let _e530 = mix(0.2f, 0.1375f, _e529);
let _e531 = ssN[2u];
let _e532 = mix(0.4f, 1.1f, _e531);
let _e534 = (*q_3)[0u];
let _e538 = ssN[2u];
let _e540 = clamp(floor(((_e534 + _e532) / _e530)), 0f, mix(3f, 15f, _e538));
let _e541 = ssN[2u];
let _e544 = ssN[2u];
param_6 = ((_e540 * mix(0.366f, 0.0875f, _e541)) + (0.06f * _e544));
let _e547 = ssHump_f((&param_6));
let _e562 = given.uBands[0i];
let _e565 = given.uBands[3i];
let _e568 = given.uBands[6i];
let _e571 = given.uBands[9i];
let _e576 = given.uBands[12i];
let _e579 = given.uBands[15i];
let _e587 = given.uKeys;
let _e598 = ssN[2u];
let _e602 = ssO;
ssTooth = vec3<f32>((((_e540 + 0.5f) * _e530) - _e532), mix(((_e587 * (0.45f + (0.2f * _e547))) - 0.12f), ((0.34f + (0.24f * _e547)) + ((0.5f + (0.12f * _e547)) * (dot(max((vec4<f32>(1f, 1f, 1f, 1f) - (abs((vec4(_e540) - vec4<f32>(0f, 3f, 6f, 9f))) * vec4<f32>(0.33333334f, 0.33333334f, 0.33333334f, 0.33333334f))), vec4<f32>(0f, 0f, 0f, 0f)), vec4<f32>(_e562, _e565, _e568, _e571)) + dot(max((vec2<f32>(1f, 1f) - (abs((vec2(_e540) - vec2<f32>(12f, 15f))) * vec2<f32>(0.33333334f, 0.33333334f))), vec2<f32>(0f, 0f)), vec2<f32>(_e576, _e579))))), _e598), ((0.06f * (_e540 - 1.5f)) * _e602));
return;
}
fn ssSink_f(i_1: ptr<function, i32>, k_1: ptr<function, i32>) -> f32 {
let _e518 = given.uOwn[6i];
if (_e518 != 0f) {
let _e520 = (*i_1);
let _e523 = ssOut[_e520][0u];
return _e523;
}
let _e524 = (*i_1);
let _e527 = (0.07f * f32((8i - _e524)));
let _e531 = given.uOwn[2i];
let _e536 = (*k_1);
let _e540 = (*k_1);
return ((2.4f * smoothstep(_e527, (_e527 + 0.36f), clamp(-(_e531), 0f, 1f))) * ((1f - select(0f, 1f, (_e536 == 0i))) - select(0f, 1f, (_e540 == 4i))));
}
fn ssOn_f(q_4: ptr<function, vec2<f32>>, i_2: ptr<function, i32>, k_2: ptr<function, i32>, sc: ptr<function, f32>) -> vec2<f32> {
var param_7: i32;
var param_8: i32;
var param_9: i32;
var param_10: vec2<f32>;
let _e522 = (*sc);
let _e523 = (*q_4);
(*q_4) = (_e523 / vec2(_e522));
let _e526 = (*i_2);
param_7 = _e526;
let _e527 = (*k_2);
param_8 = _e527;
let _e528 = ssSink_f((&param_7), (&param_8));
let _e530 = (*q_4)[1u];
(*q_4)[1u] = (_e530 + _e528);
let _e532 = ssGust;
let _e533 = (*q_4)[1u];
let _e535 = (*q_4)[1u];
let _e537 = (*i_2);
let _e544 = (*q_4)[0u];
(*q_4)[0u] = (_e544 - (((_e532 * _e533) * _e535) * (0.7f + (0.2f * f32((_e537 & 3i))))));
let _e546 = (*k_2);
param_9 = _e546;
let _e547 = (*q_4);
param_10 = _e547;
ssPick_f((&param_9), (&param_10));
let _e548 = (*q_4);
return _e548;
}
fn ssShade_f(ro: ptr<function, vec3<f32>>, foot: ptr<function, f32>) -> vec3<f32> {
var rd: vec3<f32>;
var q_5: vec2<f32>;
var a_1: vec4<f32>;
var ee: vec4<f32>;
var ax: vec2<f32>;
var param_11: vec2<f32>;
var param_12: i32;
var param_13: i32;
var param_14: f32;
var param_15: vec2<f32>;
var param_16: i32;
var param_17: vec3<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var phi_6355_: vec3<f32>;
var phi_6354_: i32;
var phi_6353_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: i32;
let _e537 = ssL;
rd = _e537;
(*foot) = 0f;
let _e538 = _e537.xz;
let _e541 = ssA[8i][3u];
let _e545 = ssA[8i][2u];
let _e550 = ssA[8i][1u];
let _e551 = (*ro);
let _e553 = ssA[8i][3u];
let _e555 = ssA[8i][2u];
let _e560 = ((_e550 - dot(_e551.xz, vec2<f32>(-(_e553), _e555))) / (dot(_e538, vec2<f32>(-(_e541), _e545)) + 0.00001f));
let _e561 = (*ro);
let _e566 = ssA[8i];
let _e571 = ssA[8i][0u];
let _e574 = (*ro)[1u];
let _e576 = rd[1u];
q_5 = vec2<f32>((dot((_e561.xz + (_e538 * _e560)), _e566.zw) - _e571), (_e574 + (_e576 * _e560)));
let _e582 = q_5[0u];
let _e586 = ssE[8i][0u];
let _e587 = ssGrow;
let _e590 = ssLean;
let _e593 = q_5[1u];
let _e596 = ssE[8i][1u];
let _e597 = ssGrow;
let _e600 = q_5[1u];
let _e605 = select(0i, 1i, all((vec4<f32>(-(_e560), ((abs(_e582) - (_e586 * _e587)) - _e590), (_e593 - (_e596 * _e597)), -(_e600)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e611 = ssA[7i][3u];
let _e615 = ssA[7i][2u];
let _e620 = ssA[7i][1u];
let _e621 = (*ro);
let _e623 = ssA[7i][3u];
let _e625 = ssA[7i][2u];
let _e630 = ((_e620 - dot(_e621.xz, vec2<f32>(-(_e623), _e625))) / (dot(_e538, vec2<f32>(-(_e611), _e615)) + 0.00001f));
let _e631 = (*ro);
let _e636 = ssA[7i];
let _e641 = ssA[7i][0u];
let _e643 = (*ro)[1u];
let _e644 = rd[1u];
q_5 = vec2<f32>((dot((_e631.xz + (_e538 * _e630)), _e636.zw) - _e641), (_e643 + (_e644 * _e630)));
let _e649 = q_5[0u];
let _e653 = ssE[7i][0u];
let _e654 = ssGrow;
let _e657 = ssLean;
let _e659 = q_5[1u];
let _e662 = ssE[7i][1u];
let _e663 = ssGrow;
let _e666 = q_5[1u];
let _e671 = select(0i, 1i, all((vec4<f32>(-(_e630), ((abs(_e649) - (_e653 * _e654)) - _e657), (_e659 - (_e662 * _e663)), -(_e666)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e679 = ssA[6i][3u];
let _e683 = ssA[6i][2u];
let _e688 = ssA[6i][1u];
let _e689 = (*ro);
let _e691 = ssA[6i][3u];
let _e693 = ssA[6i][2u];
let _e698 = ((_e688 - dot(_e689.xz, vec2<f32>(-(_e691), _e693))) / (dot(_e538, vec2<f32>(-(_e679), _e683)) + 0.00001f));
let _e699 = (*ro);
let _e704 = ssA[6i];
let _e709 = ssA[6i][0u];
let _e711 = (*ro)[1u];
let _e712 = rd[1u];
q_5 = vec2<f32>((dot((_e699.xz + (_e538 * _e698)), _e704.zw) - _e709), (_e711 + (_e712 * _e698)));
let _e717 = q_5[0u];
let _e721 = ssE[6i][0u];
let _e722 = ssGrow;
let _e725 = ssLean;
let _e727 = q_5[1u];
let _e730 = ssE[6i][1u];
let _e731 = ssGrow;
let _e734 = q_5[1u];
let _e739 = select(0i, 1i, all((vec4<f32>(-(_e698), ((abs(_e717) - (_e721 * _e722)) - _e725), (_e727 - (_e730 * _e731)), -(_e734)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e747 = ssA[5i][3u];
let _e751 = ssA[5i][2u];
let _e756 = ssA[5i][1u];
let _e757 = (*ro);
let _e759 = ssA[5i][3u];
let _e761 = ssA[5i][2u];
let _e766 = ((_e756 - dot(_e757.xz, vec2<f32>(-(_e759), _e761))) / (dot(_e538, vec2<f32>(-(_e747), _e751)) + 0.00001f));
let _e767 = (*ro);
let _e772 = ssA[5i];
let _e777 = ssA[5i][0u];
let _e779 = (*ro)[1u];
let _e780 = rd[1u];
q_5 = vec2<f32>((dot((_e767.xz + (_e538 * _e766)), _e772.zw) - _e777), (_e779 + (_e780 * _e766)));
let _e785 = q_5[0u];
let _e789 = ssE[5i][0u];
let _e790 = ssGrow;
let _e793 = ssLean;
let _e795 = q_5[1u];
let _e798 = ssE[5i][1u];
let _e799 = ssGrow;
let _e802 = q_5[1u];
let _e807 = select(0i, 1i, all((vec4<f32>(-(_e766), ((abs(_e785) - (_e789 * _e790)) - _e793), (_e795 - (_e798 * _e799)), -(_e802)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e815 = ssA[4i][3u];
let _e819 = ssA[4i][2u];
let _e824 = ssA[4i][1u];
let _e825 = (*ro);
let _e827 = ssA[4i][3u];
let _e829 = ssA[4i][2u];
let _e834 = ((_e824 - dot(_e825.xz, vec2<f32>(-(_e827), _e829))) / (dot(_e538, vec2<f32>(-(_e815), _e819)) + 0.00001f));
let _e835 = (*ro);
let _e840 = ssA[4i];
let _e845 = ssA[4i][0u];
let _e847 = (*ro)[1u];
let _e848 = rd[1u];
q_5 = vec2<f32>((dot((_e835.xz + (_e538 * _e834)), _e840.zw) - _e845), (_e847 + (_e848 * _e834)));
let _e853 = q_5[0u];
let _e857 = ssE[4i][0u];
let _e858 = ssGrow;
let _e861 = ssLean;
let _e863 = q_5[1u];
let _e866 = ssE[4i][1u];
let _e867 = ssGrow;
let _e870 = q_5[1u];
let _e875 = select(0i, 1i, all((vec4<f32>(-(_e834), ((abs(_e853) - (_e857 * _e858)) - _e861), (_e863 - (_e866 * _e867)), -(_e870)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e883 = ssA[3i][3u];
let _e887 = ssA[3i][2u];
let _e892 = ssA[3i][1u];
let _e893 = (*ro);
let _e895 = ssA[3i][3u];
let _e897 = ssA[3i][2u];
let _e902 = ((_e892 - dot(_e893.xz, vec2<f32>(-(_e895), _e897))) / (dot(_e538, vec2<f32>(-(_e883), _e887)) + 0.00001f));
let _e903 = (*ro);
let _e908 = ssA[3i];
let _e913 = ssA[3i][0u];
let _e915 = (*ro)[1u];
let _e916 = rd[1u];
q_5 = vec2<f32>((dot((_e903.xz + (_e538 * _e902)), _e908.zw) - _e913), (_e915 + (_e916 * _e902)));
let _e921 = q_5[0u];
let _e925 = ssE[3i][0u];
let _e926 = ssGrow;
let _e929 = ssLean;
let _e931 = q_5[1u];
let _e934 = ssE[3i][1u];
let _e935 = ssGrow;
let _e938 = q_5[1u];
let _e943 = select(0i, 1i, all((vec4<f32>(-(_e902), ((abs(_e921) - (_e925 * _e926)) - _e929), (_e931 - (_e934 * _e935)), -(_e938)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e951 = ssA[2i][3u];
let _e955 = ssA[2i][2u];
let _e960 = ssA[2i][1u];
let _e961 = (*ro);
let _e963 = ssA[2i][3u];
let _e965 = ssA[2i][2u];
let _e970 = ((_e960 - dot(_e961.xz, vec2<f32>(-(_e963), _e965))) / (dot(_e538, vec2<f32>(-(_e951), _e955)) + 0.00001f));
let _e971 = (*ro);
let _e976 = ssA[2i];
let _e981 = ssA[2i][0u];
let _e983 = (*ro)[1u];
let _e984 = rd[1u];
q_5 = vec2<f32>((dot((_e971.xz + (_e538 * _e970)), _e976.zw) - _e981), (_e983 + (_e984 * _e970)));
let _e989 = q_5[0u];
let _e993 = ssE[2i][0u];
let _e994 = ssGrow;
let _e997 = ssLean;
let _e999 = q_5[1u];
let _e1002 = ssE[2i][1u];
let _e1003 = ssGrow;
let _e1006 = q_5[1u];
let _e1011 = select(0i, 1i, all((vec4<f32>(-(_e970), ((abs(_e989) - (_e993 * _e994)) - _e997), (_e999 - (_e1002 * _e1003)), -(_e1006)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e1019 = ssA[1i][3u];
let _e1023 = ssA[1i][2u];
let _e1028 = ssA[1i][1u];
let _e1029 = (*ro);
let _e1031 = ssA[1i][3u];
let _e1033 = ssA[1i][2u];
let _e1038 = ((_e1028 - dot(_e1029.xz, vec2<f32>(-(_e1031), _e1033))) / (dot(_e538, vec2<f32>(-(_e1019), _e1023)) + 0.00001f));
let _e1039 = (*ro);
let _e1044 = ssA[1i];
let _e1049 = ssA[1i][0u];
let _e1051 = (*ro)[1u];
let _e1052 = rd[1u];
q_5 = vec2<f32>((dot((_e1039.xz + (_e538 * _e1038)), _e1044.zw) - _e1049), (_e1051 + (_e1052 * _e1038)));
let _e1057 = q_5[0u];
let _e1061 = ssE[1i][0u];
let _e1062 = ssGrow;
let _e1065 = ssLean;
let _e1067 = q_5[1u];
let _e1070 = ssE[1i][1u];
let _e1071 = ssGrow;
let _e1074 = q_5[1u];
let _e1079 = select(0i, 1i, all((vec4<f32>(-(_e1038), ((abs(_e1057) - (_e1061 * _e1062)) - _e1065), (_e1067 - (_e1070 * _e1071)), -(_e1074)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e1087 = ssA[0i][3u];
let _e1091 = ssA[0i][2u];
let _e1096 = ssA[0i][1u];
let _e1097 = (*ro);
let _e1099 = ssA[0i][3u];
let _e1101 = ssA[0i][2u];
let _e1106 = ((_e1096 - dot(_e1097.xz, vec2<f32>(-(_e1099), _e1101))) / (dot(_e538, vec2<f32>(-(_e1087), _e1091)) + 0.00001f));
let _e1107 = (*ro);
let _e1112 = ssA[0i];
let _e1117 = ssA[0i][0u];
let _e1119 = (*ro)[1u];
let _e1120 = rd[1u];
q_5 = vec2<f32>((dot((_e1107.xz + (_e538 * _e1106)), _e1112.zw) - _e1117), (_e1119 + (_e1120 * _e1106)));
let _e1125 = q_5[0u];
let _e1129 = ssE[0i][0u];
let _e1130 = ssGrow;
let _e1133 = ssLean;
let _e1135 = q_5[1u];
let _e1138 = ssE[0i][1u];
let _e1139 = ssGrow;
let _e1142 = q_5[1u];
let _e1147 = select(0i, 1i, all((vec4<f32>(-(_e1106), ((abs(_e1125) - (_e1129 * _e1130)) - _e1133), (_e1135 - (_e1138 * _e1139)), -(_e1142)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
phi_6355_ = vec3<f32>(1f, 1f, 1f);
phi_6354_ = (((((((((((((((((9i * _e605) * (1i + (15i * _e671))) + (8i * _e671)) * (1i + (15i * _e739))) + (7i * _e739)) * (1i + (15i * _e807))) + (6i * _e807)) * (1i + (15i * _e875))) + (5i * _e875)) * (1i + (15i * _e943))) + (4i * _e943)) * (1i + (15i * _e1011))) + (3i * _e1011)) * (1i + (15i * _e1079))) + (2i * _e1079)) * (1i + (15i * _e1147))) + _e1147);
phi_6353_ = 0i;
loop {
let _e1153 = phi_6355_;
let _e1155 = phi_6354_;
let _e1157 = phi_6353_;
local = _e1153;
if (_e1157 < 7i) {
if (_e1155 == 0i) {
break;
}
let _e1161 = ((_e1155 & 15i) - 1i);
let _e1165 = ssA[_e1161];
a_1 = _e1165;
let _e1167 = ssE[_e1161];
ee = _e1167;
let _e1168 = _e1165.zw;
ax = _e1168;
let _e1170 = ax[1u];
let _e1173 = ax[0u];
let _e1174 = vec2<f32>(-(_e1170), _e1173);
let _e1176 = ee[3u];
let _e1179 = ee[2u];
let _e1180 = ssGrow;
let _e1182 = ssL;
let _e1184 = dot(_e1182.xz, _e1174);
let _e1189 = a_1[1u];
let _e1190 = (*ro);
let _e1194 = ((_e1189 - dot(_e1190.xz, _e1174)) / select(_e1184, 0.001f, (abs(_e1184) < 0.001f)));
let _e1195 = (*ro);
let _e1197 = ssL;
let _e1203 = a_1[0u];
let _e1206 = ssL[1u];
param_11 = vec2<f32>((dot((_e1195.xz + (_e1197.xz * _e1194)), _e1168) - _e1203), (_e1206 * _e1194));
param_12 = _e1161;
param_13 = i32(_e1176);
param_14 = (_e1179 * _e1180);
let _e1209 = ssOn_f((&param_11), (&param_12), (&param_13), (&param_14));
q_5 = _e1209;
param_15 = _e1209;
let _e1210 = ssShape_f((&param_15));
let _e1212 = (0.012f * _e1194);
let _e1213 = (0.006f + _e1212);
param_16 = _e1161;
let _e1214 = ssDye_f((&param_16));
param_17 = _e1214;
let _e1215 = q_5;
param_18 = _e1215;
param_19 = _e1210.x;
param_20 = _e1213;
let _e1216 = ssBandDye_f((&param_17), (&param_18), (&param_19), (&param_20));
param_21 = _e1210.x;
param_22 = _e1213;
let _e1217 = ssIn_f((&param_21), (&param_22));
let _e1222 = (_e1210.x / (_e1212 + 0.018f));
let _e1225 = ((_e1210.x + 0.034f) / (_e1212 + 0.014f));
let _e1229 = (1f + (((_e1222 * _e1222) * _e1222) * _e1222));
let _e1247 = (*foot);
param_23 = _e1210.x;
param_24 = 0.05f;
let _e1248 = ssIn_f((&param_23), (&param_24));
(*foot) = max(_e1247, (_e1248 / (1f + ((_e1194 * _e1194) * 200f))));
local_1 = (((_e1153 * mix(vec3<f32>(1f, 1f, 1f), _e1216, vec3(_e1217))) * (1f - (0.45f / _e1229))) + ((((_e1214 * 0.3f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (1f / (1f + (((_e1225 * _e1225) * _e1225) * _e1225)))) / vec3((1f + (_e1194 * 0.6f)))));
local_2 = (_e1155 >> u32(4i));
continue;
} else {
break;
}
continuing {
let _e1291 = local_1;
phi_6355_ = _e1291;
let _e1294 = local_2;
phi_6354_ = _e1294;
phi_6353_ = (_e1157 + 1i);
}
}
let _e1255 = ssBall;
let _e1256 = (*ro);
let _e1257 = (_e1255 - _e1256);
let _e1258 = ssL;
let _e1260 = max(dot(_e1257, _e1258), 0f);
let _e1261 = ssL;
let _e1264 = length((_e1257 - (_e1261 * _e1260)));
param_25 = (_e1264 - 0.16f);
param_26 = (0.012f + (0.012f * _e1260));
let _e1269 = ssIn_f((&param_25), (&param_26));
let _e1273 = local;
let _e1275 = ssWet;
let _e1280 = given.uHits;
return (mix((_e1273 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.54f, 0.12f, 0.016f), vec3(_e1269))), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.75f, 0.95f, _e1275))) + ((vec3<f32>(0.98f, 0.22f, 0.03f) * (1.6f + (2f * _e1280))) * exp(((_e1264 * -16.666668f) * (_e1264 * 16.666668f)))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_254_: bool;
var phi_261_: bool;
var phi_268_: bool;
let _e516 = (*uv)[0u];
let _e517 = (_e516 < 0f);
phi_254_ = _e517;
if !(_e517) {
let _e519 = (*uv)[0u];
phi_254_ = (_e519 > 1f);
}
let _e522 = phi_254_;
phi_261_ = _e522;
if !(_e522) {
let _e525 = (*uv)[1u];
phi_261_ = (_e525 < 0f);
}
let _e528 = phi_261_;
phi_268_ = _e528;
if !(_e528) {
let _e531 = (*uv)[1u];
phi_268_ = (_e531 > 1f);
}
let _e534 = phi_268_;
if _e534 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e535 = (*uv);
let _e536 = textureSample(uMapT, uMapS, _e535);
return _e536;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
let _e520 = (*p_2);
let _e521 = floor(_e520);
let _e522 = (*p_2);
let _e523 = fract(_e522);
f = ((_e523 * _e523) * (vec2<f32>(3f, 3f) - (_e523 * 2f)));
param_27 = _e521;
let _e528 = hash21_f((&param_27));
param_28 = (_e521 + vec2<f32>(1f, 0f));
let _e530 = hash21_f((&param_28));
let _e532 = f[0u];
param_29 = (_e521 + vec2<f32>(0f, 1f));
let _e535 = hash21_f((&param_29));
param_30 = (_e521 + vec2<f32>(1f, 1f));
let _e537 = hash21_f((&param_30));
let _e538 = f[0u];
let _e541 = f[1u];
return mix(mix(_e528, _e530, _e532), mix(_e535, _e537, _e538), _e541);
}
fn ssSky_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_31: vec2<f32>;
var phi_6333_: vec3<f32>;
var phi_6334_: vec3<f32>;
var phi_6337_: vec3<f32>;
var phi_6335_: i32;
var phi_6336_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e517 = (*rd_1)[1u];
let _e519 = (*rd_1);
let _e523 = (max(_e517, 0f) / max(length(_e519.xz), 0.001f));
let _e525 = (*rd_1)[0u];
let _e527 = (*rd_1)[2u];
let _e533 = given.uTime;
param_31 = vec2<f32>(((((_e525 / max(_e527, 0.2f)) * 1.6f) + 3f) + (_e533 * 0.004f)), (_e523 * 22f));
let _e538 = noise_f((&param_31));
let _e539 = (_e538 - 0.5f);
let _e541 = given.uVar;
if (_e541 < 0.5f) {
let _e543 = ssHzn;
let _e544 = ssZen;
phi_6333_ = mix(_e543, _e544, vec3(smoothstep(-0.02f, 0.26f, (_e523 + (0.06f * _e539)))));
} else {
let _e550 = ssHzn;
let _e551 = ssZen;
phi_6333_ = mix(_e550, _e551, vec3(smoothstep(0.12f, 0.36f, (_e523 + (0.035f * _e539)))));
}
let _e558 = phi_6333_;
let _e561 = ((_e523 + (0.035f * _e539)) - 0.125f);
phi_6334_ = _e558;
if (_e541 > 0.5f) {
let _e564 = ssSun;
phi_6334_ = mix(_e558, (_e564 * 0.6f), vec3((0.92f * exp(((_e561 * -16.129032f) * (_e561 * 16.129032f))))));
}
let _e573 = phi_6334_;
let _e574 = (*rd_1);
let _e575 = ssL;
let _e577 = (*rd_1);
let _e579 = (dot(_e574, _e575) / length(_e577));
let _e580 = (_e579 * _e579);
let _e583 = (((_e580 * _e580) * _e580) * _e580);
let _e584 = ssSun;
let _e594 = (_e573 + (_e584 * (((((0.2f * step(0f, _e579)) * _e583) * _e583) * _e583) + (1.6f * smoothstep(0.9981f, 0.9986f, _e579)))));
let _e597 = given.uOwn[7i];
phi_6336_ = _e594;
if (_e597 < 0f) {
let _e599 = (*rd_1)[0u];
let _e600 = (*rd_1)[2u];
let _e605 = given.uRes[1u];
phi_6337_ = _e594;
phi_6335_ = 0i;
loop {
let _e609 = phi_6337_;
let _e611 = phi_6335_;
local_4 = _e609;
if (_e611 < 3i) {
let _e613 = f32(_e611);
let _e619 = ((((_e599 / max(_e600, 0.2f)) * (0.62f + (0.22f * _e613))) + (3.7f * _e613)) + 1.13f);
let _e623 = (_e619 + (0.07f * sin((_e619 * 4f))));
let _e626 = ((fract(_e623) * 2f) - 1f);
let _e627 = abs(_e626);
let _e643 = ((((0.185f - (0.058f * _e613)) * (1f - (_e627 * (1.45f - (0.45f * _e627))))) * (0.65f + (0.35f * sin(((floor(_e623) * 2.4f) + _e613))))) * -(_e597));
let _e645 = max((_e643 - _e523), 0f);
let _e651 = ((_e626 + (2.6f * _e645)) + (0.16f * sin((_e645 * 40f))));
let _e660 = ssSand;
let _e666 = ssHzn;
local_3 = mix(_e609, mix(((_e660 * mix(1f, 0.34f, ((smoothstep(-0.02f, (0.02f + (0.5f * _e645)), _e651) * (1f - smoothstep(0.25f, 0.95f, _e651))) * smoothstep(0.015f, 0.06f, _e643)))) * (0.8f + (0.2f * _e626))), _e666, vec3((0.56f - (0.24f * _e613)))), vec3((1f - smoothstep((-0.8333333f / _e605), (0.8333333f / _e605), (_e523 - _e643)))));
continue;
} else {
break;
}
continuing {
let _e684 = local_3;
phi_6337_ = _e684;
phi_6335_ = (_e611 + 1i);
}
}
let _e688 = local_4;
phi_6336_ = _e688;
}
let _e679 = phi_6336_;
return _e679;
}
fn ssBallAt_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, len: ptr<function, f32>, b_1: ptr<function, vec3<f32>>) -> f32 {
var n_1: vec3<f32>;
var param_32: f32;
var param_33: f32;
var phi_6338_: f32;
let _e521 = (*ro_1);
let _e522 = ssBall;
let _e523 = (_e521 - _e522);
let _e524 = (*rd_2);
let _e525 = (*len);
let _e527 = (_e524 / vec3(_e525));
let _e528 = dot(_e523, _e527);
let _e529 = dot(_e523, _e523);
let _e530 = (_e528 * _e528);
let _e535 = -(_e528);
let _e539 = given.uRes[1u];
let _e549 = ((_e523 + (_e527 * (_e535 - sqrt(max(((_e530 - _e529) + 0.0256f), 0f))))) * vec3<f32>(6.25f, 6.25f, 6.25f));
n_1 = _e549;
let _e552 = clamp(-(dot(_e549, _e527)), 0f, 1f);
let _e553 = ssL;
let _e556 = clamp(-(dot(_e549, _e553)), 0f, 1f);
let _e557 = ssL;
let _e562 = clamp(dot(_e549, normalize(((_e557 - _e527) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)))), 0f, 1f);
let _e565 = given.uKind[4i];
let _e569 = given.uKind[4i][0u];
let _e573 = given.uKind[4i][1u];
let _e578 = given.uKind[4i][2u];
let _e583 = mix(vec3<f32>(0.98f, 0.2f, 0.02f), (_e565 / vec3(max(max(_e569, _e573), max(_e578, 0.05f)))), vec3<f32>(0.2f, 0.2f, 0.2f));
let _e584 = (_e562 * _e562);
let _e585 = (_e584 * _e584);
let _e586 = (_e585 * _e585);
let _e587 = (_e586 * _e586);
let _e588 = (_e587 * _e587);
let _e589 = (_e588 * _e588);
let _e590 = ssAmb;
let _e591 = ssSun;
let _e594 = ssHzn;
let _e596 = n_1[1u];
(*b_1) = (mix((_e590 + (_e591 * 0.2f)), _e594, vec3((1f - smoothstep(-0.25f, 0.35f, _e596)))) * mix(vec3<f32>(1f, 0.62f, 0.36f), (_e583 * _e583), vec3(_e552)));
let _e605 = ssSun;
let _e612 = given.uMic;
let _e616 = given.uHits;
let _e620 = ssSun;
let _e625 = ssZen;
let _e627 = (1f - _e552);
let _e631 = (*b_1);
(*b_1) = (_e631 + ((((_e583 * _e605) * ((((((0.9f * _e556) * _e556) * _e556) + 0.08f) + (0.4f * _e612)) + (1.3f * _e616))) + (((_e620 * 1.6f) * _e589) * _e589)) + (((_e625 * 0.5f) * _e627) * _e627)));
if (_e528 < 0f) {
param_32 = (sqrt(max((_e529 - _e530), 0f)) - 0.16f);
param_33 = (max(_e535, 0.1f) / (1.5f * _e539));
let _e634 = ssIn_f((&param_32), (&param_33));
phi_6338_ = _e634;
} else {
phi_6338_ = 0f;
}
let _e636 = phi_6338_;
return _e636;
}
fn ssThrough_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, add: ptr<function, vec3<f32>>, let_: ptr<function, vec3<f32>>) {
var q_6: vec2<f32>;
var param_34: vec3<f32>;
var param_35: vec3<f32>;
var param_36: f32;
var param_37: vec3<f32>;
var a_2: vec4<f32>;
var ee_1: vec4<f32>;
var ax_1: vec2<f32>;
var param_38: vec2<f32>;
var param_39: i32;
var param_40: i32;
var param_41: f32;
var sh: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: i32;
var param_45: vec3<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var phi_6342_: f32;
var phi_6340_: i32;
var phi_6339_: i32;
var phi_2938_: bool;
var phi_6343_: f32;
var local_5: f32;
var local_6: i32;
let _e542 = (*rd_3);
let _e543 = length(_e542);
(*add) = vec3<f32>(0f, 0f, 0f);
(*let_) = vec3<f32>(1f, 1f, 1f);
let _e544 = (*rd_3);
let _e548 = ssA[8i][3u];
let _e552 = ssA[8i][2u];
let _e557 = ssA[8i][1u];
let _e558 = (*ro_2);
let _e560 = ssA[8i][3u];
let _e562 = ssA[8i][2u];
let _e567 = ((_e557 - dot(_e558.xz, vec2<f32>(-(_e560), _e562))) / (dot(_e544.xz, vec2<f32>(-(_e548), _e552)) + 0.00001f));
let _e568 = (*ro_2);
let _e570 = (*rd_3);
let _e575 = ssA[8i];
let _e580 = ssA[8i][0u];
let _e583 = (*ro_2)[1u];
let _e585 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e568.xz + (_e570.xz * _e567)), _e575.zw) - _e580), (_e583 + (_e585 * _e567)));
let _e591 = q_6[0u];
let _e595 = ssE[8i][0u];
let _e596 = ssGrow;
let _e599 = ssLean;
let _e602 = q_6[1u];
let _e605 = ssE[8i][1u];
let _e606 = ssGrow;
let _e609 = q_6[1u];
let _e614 = select(0i, 1i, all((vec4<f32>(-(_e567), ((abs(_e591) - (_e595 * _e596)) - _e599), (_e602 - (_e605 * _e606)), -(_e609)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e618 = (*rd_3);
let _e622 = ssA[7i][3u];
let _e626 = ssA[7i][2u];
let _e631 = ssA[7i][1u];
let _e632 = (*ro_2);
let _e634 = ssA[7i][3u];
let _e636 = ssA[7i][2u];
let _e641 = ((_e631 - dot(_e632.xz, vec2<f32>(-(_e634), _e636))) / (dot(_e618.xz, vec2<f32>(-(_e622), _e626)) + 0.00001f));
let _e642 = (*ro_2);
let _e644 = (*rd_3);
let _e649 = ssA[7i];
let _e654 = ssA[7i][0u];
let _e656 = (*ro_2)[1u];
let _e657 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e642.xz + (_e644.xz * _e641)), _e649.zw) - _e654), (_e656 + (_e657 * _e641)));
let _e662 = q_6[0u];
let _e666 = ssE[7i][0u];
let _e667 = ssGrow;
let _e670 = ssLean;
let _e672 = q_6[1u];
let _e675 = ssE[7i][1u];
let _e676 = ssGrow;
let _e679 = q_6[1u];
let _e684 = select(0i, 1i, all((vec4<f32>(-(_e641), ((abs(_e662) - (_e666 * _e667)) - _e670), (_e672 - (_e675 * _e676)), -(_e679)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e690 = (*rd_3);
let _e694 = ssA[6i][3u];
let _e698 = ssA[6i][2u];
let _e703 = ssA[6i][1u];
let _e704 = (*ro_2);
let _e706 = ssA[6i][3u];
let _e708 = ssA[6i][2u];
let _e713 = ((_e703 - dot(_e704.xz, vec2<f32>(-(_e706), _e708))) / (dot(_e690.xz, vec2<f32>(-(_e694), _e698)) + 0.00001f));
let _e714 = (*ro_2);
let _e716 = (*rd_3);
let _e721 = ssA[6i];
let _e726 = ssA[6i][0u];
let _e728 = (*ro_2)[1u];
let _e729 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e714.xz + (_e716.xz * _e713)), _e721.zw) - _e726), (_e728 + (_e729 * _e713)));
let _e734 = q_6[0u];
let _e738 = ssE[6i][0u];
let _e739 = ssGrow;
let _e742 = ssLean;
let _e744 = q_6[1u];
let _e747 = ssE[6i][1u];
let _e748 = ssGrow;
let _e751 = q_6[1u];
let _e756 = select(0i, 1i, all((vec4<f32>(-(_e713), ((abs(_e734) - (_e738 * _e739)) - _e742), (_e744 - (_e747 * _e748)), -(_e751)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e762 = (*rd_3);
let _e766 = ssA[5i][3u];
let _e770 = ssA[5i][2u];
let _e775 = ssA[5i][1u];
let _e776 = (*ro_2);
let _e778 = ssA[5i][3u];
let _e780 = ssA[5i][2u];
let _e785 = ((_e775 - dot(_e776.xz, vec2<f32>(-(_e778), _e780))) / (dot(_e762.xz, vec2<f32>(-(_e766), _e770)) + 0.00001f));
let _e786 = (*ro_2);
let _e788 = (*rd_3);
let _e793 = ssA[5i];
let _e798 = ssA[5i][0u];
let _e800 = (*ro_2)[1u];
let _e801 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e786.xz + (_e788.xz * _e785)), _e793.zw) - _e798), (_e800 + (_e801 * _e785)));
let _e806 = q_6[0u];
let _e810 = ssE[5i][0u];
let _e811 = ssGrow;
let _e814 = ssLean;
let _e816 = q_6[1u];
let _e819 = ssE[5i][1u];
let _e820 = ssGrow;
let _e823 = q_6[1u];
let _e828 = select(0i, 1i, all((vec4<f32>(-(_e785), ((abs(_e806) - (_e810 * _e811)) - _e814), (_e816 - (_e819 * _e820)), -(_e823)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e834 = (*rd_3);
let _e838 = ssA[4i][3u];
let _e842 = ssA[4i][2u];
let _e847 = ssA[4i][1u];
let _e848 = (*ro_2);
let _e850 = ssA[4i][3u];
let _e852 = ssA[4i][2u];
let _e857 = ((_e847 - dot(_e848.xz, vec2<f32>(-(_e850), _e852))) / (dot(_e834.xz, vec2<f32>(-(_e838), _e842)) + 0.00001f));
let _e858 = (*ro_2);
let _e860 = (*rd_3);
let _e865 = ssA[4i];
let _e870 = ssA[4i][0u];
let _e872 = (*ro_2)[1u];
let _e873 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e858.xz + (_e860.xz * _e857)), _e865.zw) - _e870), (_e872 + (_e873 * _e857)));
let _e878 = q_6[0u];
let _e882 = ssE[4i][0u];
let _e883 = ssGrow;
let _e886 = ssLean;
let _e888 = q_6[1u];
let _e891 = ssE[4i][1u];
let _e892 = ssGrow;
let _e895 = q_6[1u];
let _e900 = select(0i, 1i, all((vec4<f32>(-(_e857), ((abs(_e878) - (_e882 * _e883)) - _e886), (_e888 - (_e891 * _e892)), -(_e895)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e906 = (*rd_3);
let _e910 = ssA[3i][3u];
let _e914 = ssA[3i][2u];
let _e919 = ssA[3i][1u];
let _e920 = (*ro_2);
let _e922 = ssA[3i][3u];
let _e924 = ssA[3i][2u];
let _e929 = ((_e919 - dot(_e920.xz, vec2<f32>(-(_e922), _e924))) / (dot(_e906.xz, vec2<f32>(-(_e910), _e914)) + 0.00001f));
let _e930 = (*ro_2);
let _e932 = (*rd_3);
let _e937 = ssA[3i];
let _e942 = ssA[3i][0u];
let _e944 = (*ro_2)[1u];
let _e945 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e930.xz + (_e932.xz * _e929)), _e937.zw) - _e942), (_e944 + (_e945 * _e929)));
let _e950 = q_6[0u];
let _e954 = ssE[3i][0u];
let _e955 = ssGrow;
let _e958 = ssLean;
let _e960 = q_6[1u];
let _e963 = ssE[3i][1u];
let _e964 = ssGrow;
let _e967 = q_6[1u];
let _e972 = select(0i, 1i, all((vec4<f32>(-(_e929), ((abs(_e950) - (_e954 * _e955)) - _e958), (_e960 - (_e963 * _e964)), -(_e967)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e978 = (*rd_3);
let _e982 = ssA[2i][3u];
let _e986 = ssA[2i][2u];
let _e991 = ssA[2i][1u];
let _e992 = (*ro_2);
let _e994 = ssA[2i][3u];
let _e996 = ssA[2i][2u];
let _e1001 = ((_e991 - dot(_e992.xz, vec2<f32>(-(_e994), _e996))) / (dot(_e978.xz, vec2<f32>(-(_e982), _e986)) + 0.00001f));
let _e1002 = (*ro_2);
let _e1004 = (*rd_3);
let _e1009 = ssA[2i];
let _e1014 = ssA[2i][0u];
let _e1016 = (*ro_2)[1u];
let _e1017 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e1002.xz + (_e1004.xz * _e1001)), _e1009.zw) - _e1014), (_e1016 + (_e1017 * _e1001)));
let _e1022 = q_6[0u];
let _e1026 = ssE[2i][0u];
let _e1027 = ssGrow;
let _e1030 = ssLean;
let _e1032 = q_6[1u];
let _e1035 = ssE[2i][1u];
let _e1036 = ssGrow;
let _e1039 = q_6[1u];
let _e1044 = select(0i, 1i, all((vec4<f32>(-(_e1001), ((abs(_e1022) - (_e1026 * _e1027)) - _e1030), (_e1032 - (_e1035 * _e1036)), -(_e1039)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e1050 = (*rd_3);
let _e1054 = ssA[1i][3u];
let _e1058 = ssA[1i][2u];
let _e1063 = ssA[1i][1u];
let _e1064 = (*ro_2);
let _e1066 = ssA[1i][3u];
let _e1068 = ssA[1i][2u];
let _e1073 = ((_e1063 - dot(_e1064.xz, vec2<f32>(-(_e1066), _e1068))) / (dot(_e1050.xz, vec2<f32>(-(_e1054), _e1058)) + 0.00001f));
let _e1074 = (*ro_2);
let _e1076 = (*rd_3);
let _e1081 = ssA[1i];
let _e1086 = ssA[1i][0u];
let _e1088 = (*ro_2)[1u];
let _e1089 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e1074.xz + (_e1076.xz * _e1073)), _e1081.zw) - _e1086), (_e1088 + (_e1089 * _e1073)));
let _e1094 = q_6[0u];
let _e1098 = ssE[1i][0u];
let _e1099 = ssGrow;
let _e1102 = ssLean;
let _e1104 = q_6[1u];
let _e1107 = ssE[1i][1u];
let _e1108 = ssGrow;
let _e1111 = q_6[1u];
let _e1116 = select(0i, 1i, all((vec4<f32>(-(_e1073), ((abs(_e1094) - (_e1098 * _e1099)) - _e1102), (_e1104 - (_e1107 * _e1108)), -(_e1111)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e1122 = (*rd_3);
let _e1126 = ssA[0i][3u];
let _e1130 = ssA[0i][2u];
let _e1135 = ssA[0i][1u];
let _e1136 = (*ro_2);
let _e1138 = ssA[0i][3u];
let _e1140 = ssA[0i][2u];
let _e1145 = ((_e1135 - dot(_e1136.xz, vec2<f32>(-(_e1138), _e1140))) / (dot(_e1122.xz, vec2<f32>(-(_e1126), _e1130)) + 0.00001f));
let _e1146 = (*ro_2);
let _e1148 = (*rd_3);
let _e1153 = ssA[0i];
let _e1158 = ssA[0i][0u];
let _e1160 = (*ro_2)[1u];
let _e1161 = (*rd_3)[1u];
q_6 = vec2<f32>((dot((_e1146.xz + (_e1148.xz * _e1145)), _e1153.zw) - _e1158), (_e1160 + (_e1161 * _e1145)));
let _e1166 = q_6[0u];
let _e1170 = ssE[0i][0u];
let _e1171 = ssGrow;
let _e1174 = ssLean;
let _e1176 = q_6[1u];
let _e1179 = ssE[0i][1u];
let _e1180 = ssGrow;
let _e1183 = q_6[1u];
let _e1188 = select(0i, 1i, all((vec4<f32>(-(_e1145), ((abs(_e1166) - (_e1170 * _e1171)) - _e1174), (_e1176 - (_e1179 * _e1180)), -(_e1183)) < vec4<f32>(0f, 0f, 0f, 0.04f))));
let _e1193 = (*ro_2);
param_34 = _e1193;
let _e1194 = (*rd_3);
param_35 = _e1194;
param_36 = _e543;
let _e1195 = ssBallAt_f((&param_34), (&param_35), (&param_36), (&param_37));
let _e1196 = param_37;
phi_6342_ = 0f;
phi_6340_ = (((((((((((((((((9i * _e614) * (1i + (15i * _e684))) + (8i * _e684)) * (1i + (15i * _e756))) + (7i * _e756)) * (1i + (15i * _e828))) + (6i * _e828)) * (1i + (15i * _e900))) + (5i * _e900)) * (1i + (15i * _e972))) + (4i * _e972)) * (1i + (15i * _e1044))) + (3i * _e1044)) * (1i + (15i * _e1116))) + (2i * _e1116)) * (1i + (15i * _e1188))) + _e1188);
phi_6339_ = 0i;
loop {
let _e1198 = phi_6342_;
let _e1200 = phi_6340_;
let _e1202 = phi_6339_;
if (_e1202 < 7i) {
let _e1206 = max(((_e1200 & 15i) - 1i), 0i);
let _e1208 = ssA[_e1206];
a_2 = _e1208;
let _e1210 = ssE[_e1206];
ee_1 = _e1210;
let _e1211 = _e1208.zw;
ax_1 = _e1211;
let _e1213 = ax_1[1u];
let _e1216 = ax_1[0u];
let _e1217 = vec2<f32>(-(_e1213), _e1216);
let _e1218 = (*rd_3);
let _e1220 = dot(_e1218.xz, _e1217);
let _e1223 = select(_e1220, 0.001f, (abs(_e1220) < 0.001f));
let _e1225 = a_2[1u];
let _e1226 = (*ro_2);
let _e1230 = ((_e1225 - dot(_e1226.xz, _e1217)) / _e1223);
let _e1231 = (_e1200 == 0i);
phi_2938_ = _e1231;
if !(_e1231) {
let _e1234 = (*ro_2)[2u];
let _e1236 = (*rd_3)[2u];
let _e1240 = ssBall[2u];
phi_2938_ = ((_e1234 + (_e1236 * _e1230)) > _e1240);
}
let _e1243 = phi_2938_;
if _e1243 {
phi_6343_ = (_e1195 * (1f - _e1198));
} else {
phi_6343_ = 0f;
}
let _e1247 = phi_6343_;
let _e1250 = (*let_);
let _e1253 = (*add);
(*add) = (_e1253 + ((_e1250 * _e1196) * _e1247));
let _e1256 = (*let_);
(*let_) = (_e1256 * (1f - _e1247));
local_5 = max(_e1198, step(0.0001f, _e1247));
if _e1231 {
break;
}
let _e1261 = ee_1[3u];
let _e1264 = ee_1[2u];
let _e1265 = ssGrow;
let _e1266 = (_e1264 * _e1265);
let _e1267 = (*ro_2)[1u];
let _e1268 = (*rd_3)[1u];
let _e1270 = (_e1267 + (_e1268 * _e1230));
let _e1271 = (*ro_2);
let _e1273 = (*rd_3);
let _e1279 = a_2[0u];
param_38 = vec2<f32>((dot((_e1271.xz + (_e1273.xz * _e1230)), _e1211) - _e1279), _e1270);
param_39 = _e1206;
param_40 = i32(_e1261);
param_41 = _e1266;
let _e1282 = ssOn_f((&param_38), (&param_39), (&param_40), (&param_41));
q_6 = _e1282;
let _e1286 = given.uRes[1u];
let _e1289 = (((_e1230 * _e543) / (1.5f * _e1286)) / _e1266);
param_42 = _e1282;
let _e1290 = ssShape_f((&param_42));
sh = _e1290;
let _e1292 = sh[0u];
let _e1295 = q_6[0u];
let _e1297 = f32(_e1206);
param_43 = vec2<f32>((_e1295 * 9f), (_e1297 * 7f));
let _e1300 = noise_f((&param_43));
let _e1303 = smoothstep(0f, (0.01f + _e1289), ((_e1270 - 0.008f) - (0.016f * _e1300)));
param_44 = _e1206;
let _e1304 = ssDye_f((&param_44));
param_45 = _e1304;
let _e1305 = q_6;
param_46 = _e1305;
param_47 = _e1292;
param_48 = _e1289;
let _e1306 = ssBandDye_f((&param_45), (&param_46), (&param_47), (&param_48));
param_49 = _e1292;
param_50 = _e1289;
let _e1307 = ssIn_f((&param_49), (&param_50));
let _e1308 = _e1290.yz;
let _e1309 = (*rd_3);
let _e1312 = (*rd_3)[1u];
let _e1316 = abs(_e1223);
param_51 = (_e1292 + (dot(_e1308, vec2<f32>(dot(_e1309.xz, _e1211), _e1312)) * ((0.036f / _e1266) / _e1316)));
param_52 = _e1289;
let _e1320 = ssIn_f((&param_51), (&param_52));
let _e1321 = ssL;
let _e1325 = ssL[1u];
let _e1326 = vec2<f32>(dot(_e1321.xz, _e1211), _e1325);
let _e1331 = dot(_e1308, (_e1326 / vec2(max(length(_e1326), 0.001f))));
let _e1335 = (max(_e1307, _e1320) * _e1303);
let _e1338 = given.uTone;
let _e1343 = max(abs((_e1307 - _e1320)), ((0.75f * _e1307) * smoothstep((mix(-0.045f, -0.018f, _e1338) - _e1289), -0.01f, _e1292)));
let _e1346 = (1f - clamp((_e1316 / _e543), 0f, 1f));
let _e1350 = ((((0.6f * _e1346) * _e1346) * _e1346) * _e1346);
let _e1355 = (1f / (1f + ((90f * _e1292) * _e1292)));
let _e1358 = ssN[0u];
let _e1360 = given.uPhrase;
let _e1361 = (_e1358 * _e1360);
let _e1362 = ssHzn;
let _e1363 = ssZen;
let _e1364 = q_6[1u];
let _e1371 = ssAmb;
let _e1374 = given.uPad;
let _e1379 = ssSun;
let _e1382 = given.uLevel;
let _e1389 = given.uVar;
let _e1390 = (_e1389 < 0.5f);
let _e1395 = q_6[0u];
let _e1397 = q_6[1u];
let _e1401 = given.uTime;
let _e1407 = (fract(((((_e1395 * 0.35f) + (_e1397 * 0.55f)) - (_e1401 * 0.035f)) + (_e1297 * 0.37f))) - 0.5f);
let _e1408 = (_e1407 * 9f);
let _e1415 = clamp(_e1331, 0f, 1f);
let _e1429 = given.uHigh;
let _e1437 = given.uCue;
let _e1440 = ssSun;
let _e1442 = ssAmb;
let _e1453 = ((_e1307 * (1f - _e1303)) * step(0f, _e1270));
let _e1454 = ssMist;
let _e1458 = (1f / (1f + ((_e1454 * _e1230) * _e1230)));
let _e1460 = ssHzn;
let _e1461 = vec3((1f - _e1458));
let _e1463 = (*let_);
let _e1465 = ssSand;
let _e1469 = ssHzn;
let _e1474 = (*add);
(*add) = (_e1474 + (_e1463 * ((mix(((((mix(_e1362, _e1363, vec3(clamp((0.3f + (0.5f * _e1364)), 0f, 1f))) * (0.022f + _e1350)) + ((_e1306 * _e1371) * (0.06f + (0.1f * _e1374)))) + ((_e1306 * _e1379) * ((((_e1355 * _e1355) * (0.07f + (0.4f * _e1382))) + (0.3f * _e1361)) + select(0.05f, 0f, _e1390)))) + (((mix(_e1306, vec3<f32>(1f, 1f, 1f), vec3((0.05f + ((0.3f * _e1415) * _e1415)))) * ((_e1440 * ((((((0.22f + (0.45f * _e1382)) + _e1415) + (0.12f * _e1331)) + ((1f / (1f + ((((_e1407 * 18f) * _e1408) * _e1408) * _e1408))) * ((0.25f + (1.2f * _e1361)) + (0.3f * _e1429)))) + (0.6f * _e1361)) + (0.6f * _e1437))) + (_e1442 * 0.25f))) * _e1343) * select(1.2f, 0.85f, _e1390))), _e1460, _e1461) * _e1335) + (mix((_e1465 * (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e1306 * 0.8f))), _e1469, _e1461) * _e1453))));
let _e1486 = (*let_);
(*let_) = (_e1486 * (mix(vec3<f32>(1f, 1f, 1f), (((_e1306 * (0.978f - _e1350)) * (1f - (0.8f * _e1343))) * _e1458), vec3(_e1335)) * (1f - _e1453)));
local_6 = (_e1200 >> u32(4i));
continue;
} else {
break;
}
continuing {
let _e1491 = local_5;
phi_6342_ = _e1491;
let _e1494 = local_6;
phi_6340_ = _e1494;
phi_6339_ = (_e1202 + 1i);
}
}
return;
}
fn ssSets_f(side: ptr<function, f32>) {
var c_8: vec2<f32>;
var ax_2: vec2<f32>;
var phi_6258_: i32;
var phi_6259_: f32;
var phi_1266_: bool;
var phi_6265_: i32;
var phi_6269_: f32;
var phi_6271_: f32;
var phi_6272_: f32;
var phi_6303_: f32;
var phi_6279_: i32;
var phi_6274_: f32;
var phi_6267_: i32;
var phi_6304_: f32;
var phi_6283_: i32;
var phi_6277_: f32;
var phi_6302_: f32;
var phi_6278_: i32;
var phi_6273_: f32;
var phi_6284_: vec2<f32>;
var phi_6285_: vec2<f32>;
var phi_6286_: vec2<f32>;
var phi_6287_: vec2<f32>;
var phi_6288_: vec2<f32>;
var phi_6289_: vec2<f32>;
var phi_6317_: bool;
var phi_6331_: f32;
phi_6258_ = 0i;
loop {
let _e518 = phi_6258_;
if (_e518 < 9i) {
let _e520 = f32(_e518);
let _e521 = (_e518 * 4i);
let _e533 = given.uOwn[6i];
let _e534 = abs(_e533);
let _e535 = (_e534 < 0.5f);
if _e535 {
phi_6259_ = (_e534 * 2f);
} else {
phi_6259_ = ((_e534 * 2f) - 1f);
}
let _e540 = phi_6259_;
let _e543 = clamp(((1.6f * _e540) - (0.075f * f32((_e521 - (i32(floor((f32(_e521) / f32(9i)))) * 9i))))), 0f, 1f);
let _e546 = ssE[_e518][3u];
let _e547 = i32(_e546);
let _e551 = (select(1i, 0i, _e535) + select(0i, 1i, (_e543 > 0.5f)));
let _e552 = (_e551 == 2i);
phi_1266_ = _e552;
if _e552 {
phi_1266_ = _e535;
}
let _e554 = phi_1266_;
phi_6265_ = _e551;
if _e554 {
phi_6265_ = 1i;
}
let _e556 = phi_6265_;
ssOut[_e518] = vec2<f32>(0f, -1f);
phi_6317_ = ((_e547 == 0i) || (_e547 == 4i));
if (_e556 > 0i) {
let _e567 = (_e518 * 5i);
let _e568 = (_e567 + 4i);
ssOut[_e518][1u] = f32((_e568 - (i32(floor((f32(_e568) / f32(8i)))) * 8i)));
if (_e533 < 0f) {
if (_e556 == 1i) {
let _e587 = (_e567 - (i32(floor((f32(_e567) / f32(9i)))) * 9i));
let _e594 = (_e587 - (i32(floor((f32(_e587) / f32(3i)))) * 3i));
let _e598 = (2.75f + (0.78f * _e520));
c_8 = vec2<f32>(((0.42f + (0.3f * _e598)) * sin(((_e520 * 2.25f) + 0.75f))), _e598);
phi_6303_ = ((0.62f + (0.1f * _e520)) + (0.28f * sin(((_e520 * 2.1f) + 2f))));
phi_6279_ = select(_e594, 3i, (_e594 == 1i));
phi_6274_ = (0.3f * sin((_e520 * 2.6f)));
} else {
let _e616 = (_e518 == 8i);
let _e617 = (_e518 == 5i);
let _e621 = (2.6f + (0.8f * _e520));
if _e616 {
phi_6269_ = -0.7f;
} else {
phi_6269_ = ((select(-1f, 1f, ((_e518 & 1i) == 0i)) * (0.12f + (0.24f * _e621))) * (0.8f + (0.2f * sin((_e520 * 2.4f)))));
}
let _e634 = phi_6269_;
c_8 = vec2<f32>(_e634, _e621);
if _e616 {
phi_6272_ = 1.9f;
} else {
if _e617 {
phi_6271_ = 0.9f;
} else {
phi_6271_ = (0.95f + (0.15f * _e520));
}
let _e643 = phi_6271_;
phi_6272_ = _e643;
}
let _e645 = phi_6272_;
phi_6303_ = _e645;
phi_6279_ = select(1i, 0i, (_e616 || _e617));
phi_6274_ = (0.16f * sin(((_e520 * 1.7f) - 1.7f)));
}
let _e647 = phi_6303_;
let _e649 = phi_6279_;
let _e651 = phi_6274_;
phi_6302_ = _e647;
phi_6278_ = _e649;
phi_6273_ = _e651;
} else {
if (_e556 == 1i) {
let _e653 = (_e518 & 3i);
if (_e653 == 1i) {
phi_6267_ = 5i;
} else {
phi_6267_ = select(7i, 6i, (_e653 == 2i));
}
let _e658 = phi_6267_;
let _e660 = (2.7f + (0.72f * _e520));
let _e663 = select(1f, -1f, ((_e518 & 1i) == 0i));
c_8 = vec2<f32>(((_e663 * (0.78f + (0.16f * _e660))) + (0.12f * sin((_e520 * 3.1f)))), _e660);
phi_6304_ = (0.78f + (0.11f * _e520));
phi_6283_ = _e658;
phi_6277_ = (_e663 * -0.55f);
} else {
let _e677 = (2.5f + (0.66f * _e520));
c_8 = vec2<f32>((((fract(((_e520 * 0.618f) + 0.14f)) * 2f) - 1f) * (0.15f + (0.5f * _e677))), _e677);
phi_6304_ = ((0.62f + (0.14f * _e520)) + (0.16f * sin((_e520 * 2.6f))));
phi_6283_ = 4i;
phi_6277_ = (0.5f * sin(((_e520 * 1.9f) + 0.5f)));
}
let _e698 = phi_6304_;
let _e700 = phi_6283_;
let _e702 = phi_6277_;
phi_6302_ = _e698;
phi_6278_ = _e700;
phi_6273_ = _e702;
}
let _e704 = phi_6302_;
let _e706 = phi_6278_;
let _e708 = phi_6273_;
let _e709 = (*side);
let _e711 = c_8[0u];
c_8[0u] = (_e711 * _e709);
let _e713 = (*side);
let _e714 = (_e708 * _e713);
let _e715 = cos(_e714);
let _e716 = sin(_e714);
let _e717 = vec2<f32>(_e715, _e716);
ax_2 = _e717;
if (_e706 == 0i) {
phi_6289_ = vec2<f32>(0.8f, 1.4f);
} else {
if (_e706 == 1i) {
phi_6288_ = vec2<f32>(1.05f, 0.62f);
} else {
if (_e706 == 2i) {
phi_6287_ = vec2<f32>(0.52f, 0.92f);
} else {
if (_e706 == 3i) {
phi_6286_ = vec2<f32>(0.9f, 1.3f);
} else {
if (_e706 == 4i) {
phi_6285_ = vec2<f32>(0.6f, 1.9f);
} else {
if (_e706 == 5i) {
phi_6284_ = vec2<f32>(0.62f, 1.8f);
} else {
phi_6284_ = select(vec2<f32>(0.4f, 1.6f), vec2<f32>(1.12f, 1.3f), vec2((_e706 == 6i)));
}
let _e728 = phi_6284_;
phi_6285_ = _e728;
}
let _e730 = phi_6285_;
phi_6286_ = _e730;
}
let _e732 = phi_6286_;
phi_6287_ = _e732;
}
let _e734 = phi_6287_;
phi_6288_ = _e734;
}
let _e736 = phi_6288_;
phi_6289_ = _e736;
}
let _e738 = phi_6289_;
let _e739 = c_8;
let _e742 = ax_2[1u];
let _e745 = ax_2[0u];
ssA[_e518] = vec4<f32>(dot(_e739, _e717), dot(_e739, vec2<f32>(-(_e742), _e745)), _e715, _e716);
let _e750 = (_e738 * _e704);
ssE[_e518] = vec4<f32>(_e750.x, _e750.y, _e704, f32(_e706));
phi_6317_ = (((_e518 == 1i) || (_e518 == 4i)) || (_e518 == 6i));
}
let _e757 = phi_6317_;
let _e760 = (0.07f * f32((8i - _e518)));
if _e757 {
phi_6331_ = 0f;
} else {
let _e769 = given.uOwn[2i];
phi_6331_ = (2.4f * smoothstep(_e760, (_e760 + 0.36f), clamp(-(_e769), 0f, 1f)));
}
let _e775 = phi_6331_;
ssOut[_e518][0u] = ((2.4f * (1f - smoothstep(0f, 0.5f, abs((_e543 - 0.5f))))) + _e775);
continue;
} else {
break;
}
continuing {
phi_6258_ = (_e518 + 1i);
}
}
return;
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_53: f32;
var rd_4: vec3<f32>;
var g: vec3<f32>;
var param_54: vec2<f32>;
var wob: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var m: vec4<f32>;
var param_64: vec2<f32>;
var dye: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var phi_6357_: f32;
var phi_6358_: f32;
var phi_6359_: f32;
var phi_6360_: f32;
var phi_6361_: f32;
var phi_6362_: f32;
var phi_6363_: f32;
var phi_6364_: f32;
var phi_6396_: f32;
var phi_6389_: vec3<f32>;
var phi_6365_: i32;
var phi_6425_: vec3<f32>;
var phi_6406_: vec3<f32>;
var phi_6383_: vec3<f32>;
var phi_6378_: vec3<f32>;
var phi_6366_: i32;
var local_7: vec3<f32>;
var phi_6446_: vec3<f32>;
var phi_6445_: vec3<f32>;
var phi_6442_: vec3<f32>;
var phi_6441_: vec3<f32>;
var phi_6375_: f32;
var phi_6371_: vec3<f32>;
var phi_6369_: i32;
var phi_5271_: bool;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: vec3<f32>;
var phi_6390_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
var phi_6398_: vec3<f32>;
var phi_6399_: vec3<f32>;
var phi_6437_: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: f32;
var local_24: vec3<f32>;
let _e540 = given.uVar;
let _e541 = (_e540 > 0.5f);
let _e544 = given.uOwn[3i];
let _e545 = clamp(_e544, 0f, 1f);
let _e547 = clamp(-(_e544), 0f, 1f);
if _e541 {
phi_6357_ = 0f;
} else {
let _e550 = given.uOwn[5i];
phi_6357_ = clamp(-(_e550), 0f, 1f);
}
let _e554 = phi_6357_;
if _e541 {
let _e557 = given.uOwn[5i];
phi_6358_ = (1f - (0.95f * clamp(-(_e557), 0f, 1f)));
} else {
let _e564 = given.uOwn[5i];
phi_6358_ = (0.9f * clamp(_e564, 0f, 1f));
}
let _e568 = phi_6358_;
ssWet = _e568;
ssMist = (0.07f * _e554);
if _e541 {
let _e572 = given.uOwn[5i];
phi_6359_ = clamp(_e572, 0f, 1f);
} else {
phi_6359_ = 0f;
}
let _e575 = phi_6359_;
let _e578 = given.uOwn[2i];
ssGrow = (1f + (0.7f * clamp(_e578, 0f, 1f)));
let _e583 = given.uPad;
let _e586 = given.uTone;
let _e589 = ((0.7f * _e583) + (0.4f * (_e586 - 0.5f)));
let _e592 = given.uOwn[4i];
let _e594 = clamp(-(_e592), 0f, 1f);
let _e598 = (1f - (0.85f * _e594));
ssDeep = vec3<f32>((((1f - (0.55f * _e589)) * _e598) + (_e594 * 0.238f)), ((0.6f * _e589) * _e598), (_e594 * 0.61200005f));
let _e607 = given.uCue;
let _e614 = given.uTime;
ssGust = (((0.1f * sin((6.2831855f * (1f - _e607)))) * _e607) + (0.006f * sin((_e614 * 0.23f))));
let _e619 = ssGust;
let _e623 = ssGrow;
ssLean = ((0.07f + (4f * abs(_e619))) * _e623);
if _e541 {
phi_6360_ = 0f;
} else {
let _e627 = given.uOwn[0i];
phi_6360_ = clamp(_e627, 0f, 1f);
}
let _e630 = phi_6360_;
if _e541 {
let _e633 = given.uOwn[0i];
phi_6361_ = clamp(_e633, 0f, 1f);
} else {
let _e637 = given.uOwn[0i];
phi_6361_ = clamp(-(_e637), 0f, 1f);
}
let _e641 = phi_6361_;
if _e541 {
let _e644 = given.uOwn[0i];
phi_6362_ = clamp(-(_e644), 0f, 1f);
} else {
phi_6362_ = 0f;
}
let _e648 = phi_6362_;
let _e651 = given.uLoop;
let _e659 = ((select(0.92f, 0.36f, _e541) + (0.07f * sin((6.2831855f * _e651)))) + (0.05f * sin((_e614 * 0.021f))));
if _e541 {
let _e661 = given.uDrone;
phi_6363_ = (0.135f - (0.05f * _e661));
} else {
let _e665 = given.uDrone;
phi_6363_ = (mix(0.5f, 0.27f, clamp((0.85f * _e665), 0f, 1f)) - (0.12f * _e630));
}
let _e672 = phi_6363_;
ssL = normalize(vec3<f32>(sin(_e659), max(_e672, 0.08f), cos(_e659)));
if !(_e541) {
let _e679 = vec3(_e630);
let _e681 = vec3(_e641);
ssSun = mix(mix(vec3<f32>(1.1f, 0.98f, 0.82f), vec3<f32>(1.25f, 0.6f, 0.26f), _e679), vec3<f32>(0.16f, 0.23f, 0.36f), _e681);
ssZen = mix(mix(vec3<f32>(0.07f, 0.36f, 0.7f), vec3<f32>(0.42f, 0.3f, 0.52f), _e679), vec3<f32>(0.012f, 0.022f, 0.06f), _e681);
ssHzn = mix(mix(vec3<f32>(0.92f, 0.82f, 0.66f), vec3<f32>(1f, 0.46f, 0.24f), _e679), vec3<f32>(0.05f, 0.085f, 0.15f), _e681);
} else {
let _e687 = vec3(_e648);
let _e689 = vec3(_e641);
ssSun = mix(mix(vec3<f32>(1.3f, 0.56f, 0.16f), vec3<f32>(1f, 0.86f, 0.6f), _e687), vec3<f32>(0.26f, 0.36f, 0.5f), _e689);
ssZen = mix(mix(vec3<f32>(0.27f, 0.19f, 0.47f), vec3<f32>(0.36f, 0.52f, 0.6f), _e687), vec3<f32>(0.01f, 0.016f, 0.05f), _e689);
ssHzn = mix(mix(vec3<f32>(0.4f, 0.23f, 0.47f), vec3<f32>(0.62f, 0.6f, 0.62f), _e687), vec3<f32>(0.03f, 0.04f, 0.11f), _e689);
}
let _e696 = given.uLevel;
let _e699 = given.uEnergy;
let _e702 = ssSun;
ssSun = (_e702 * (0.94f + ((0.3f * _e696) * _e699)));
let _e704 = ssZen;
let _e705 = ssHzn;
ssAmb = (mix(_e704, _e705, vec3<f32>(0.5f, 0.5f, 0.5f)) * select(0.42f, 0.55f, _e541));
ssBall = select(vec3<f32>(0.22f, 0.15f, 3.2f), vec3<f32>(-0.35f, 0.15f, 3.1f), vec3(_e541));
let _e712 = given.uHits;
let _e713 = clamp(_e712, 0f, 1f);
let _e715 = (1f - _e713);
let _e718 = ssBall[1u];
ssBall[1u] = (_e718 + ((1.68f * _e713) * _e715));
let _e720 = vec4(_e541);
ssA[0i] = select(vec4<f32>(-0.7777f, 2.4795f, 0.9759f, 0.2182f), vec4<f32>(-0.0057f, 2.6177f, 0.8776f, -0.4794f), _e720);
ssE[0i] = select(vec4<f32>(0.8f, 1.4f, 1f, 0f), vec4<f32>(1.05f, 0.62f, 1f, 1f), _e720);
ssA[1i] = select(vec4<f32>(0.4877f, 2.5916f, 0.9553f, 0.2955f), vec4<f32>(1.2888f, 2.2779f, 0.9211f, 0.3894f), _e720);
ssE[1i] = select(vec4<f32>(0.54f, 0.792f, 1.2f, 9f), vec4<f32>(0.338f, 0.465f, 0.75f, 9f), _e720);
ssA[2i] = select(vec4<f32>(0.1618f, 2.9286f, 0.9553f, -0.2955f), vec4<f32>(0.1445f, 2.8747f, 0.9394f, 0.3429f), _e720);
ssE[2i] = select(vec4<f32>(0.997f, 0.589f, 0.95f, 1f), vec4<f32>(0.69f, 2.185f, 1.15f, 4f), _e720);
ssA[3i] = select(vec4<f32>(-1.7495f, 2.8876f, 0.9131f, -0.4078f), vec4<f32>(1.9006f, 2.9689f, 0.9004f, 0.435f), _e720);
ssE[3i] = select(vec4<f32>(0.494f, 0.874f, 0.95f, 2f), vec4<f32>(0.416f, 0.736f, 0.8f, 2f), _e720);
ssA[4i] = select(vec4<f32>(2.0237f, 3.6657f, 0.9553f, 0.2955f), vec4<f32>(-1.1844f, 4.0323f, 0.9689f, -0.2474f), _e720);
ssE[4i] = select(vec4<f32>(0.9f, 1.3f, 1f, 3f), vec4<f32>(0.4f, 1.6f, 1f, 7f), _e720);
ssA[5i] = select(vec4<f32>(-0.8281f, 4.8298f, 0.9838f, -0.179f), vec4<f32>(-0.7927f, 4.9733f, 0.9394f, 0.3429f), _e720);
ssE[5i] = select(vec4<f32>(0.612f, 1.938f, 1.02f, 4f), vec4<f32>(0.945f, 1.365f, 1.05f, 3f), _e720);
ssA[6i] = select(vec4<f32>(-0.5103f, 5.4187f, 0.8776f, -0.4794f), vec4<f32>(0.7537f, 5.0264f, 0.9928f, -0.1197f), _e720);
ssE[6i] = select(vec4<f32>(0.651f, 1.89f, 1.05f, 5f), vec4<f32>(0.84f, 1.47f, 1.05f, 0f), _e720);
ssA[7i] = select(vec4<f32>(-0.6221f, 5.8741f, 0.9872f, 0.1593f), vec4<f32>(0.4702f, 6.6917f, 0.9689f, 0.2474f), _e720);
ssE[7i] = vec4<f32>(1.12f, 1.3f, 1f, 6f);
ssA[8i] = select(vec4<f32>(-3.3613f, 6.4377f, 0.9394f, -0.3429f), vec4<f32>(1.0285f, 7.6936f, 0.9689f, -0.2474f), _e720);
ssE[8i] = select(vec4<f32>(0.46f, 1.84f, 1.15f, 7f), vec4<f32>(0.682f, 1.98f, 1.1f, 5f), _e720);
let _e758 = given.uOwn[6i];
if (_e758 != 0f) {
param_53 = select(1f, -1f, _e541);
ssSets_f((&param_53));
}
let _e766 = ((select(0.95f, 0.62f, _e541) * (1f - (0.62f * _e547))) + (1.5f * _e545));
let _e773 = given.uTravel;
let _e778 = sin((_e614 * 0.05f));
let _e781 = vec3<f32>(((0.16f * sin((_e773 * 0.035f))) + (0.06f * _e778)), _e766, 0f);
let _e783 = (*p_3)[0u];
let _e785 = (*p_3)[1u];
let _e787 = vec3<f32>(_e783, (_e785 - ((select(0.215f, 0.06f, _e541) - (0.2f * _e547)) + (0.42f * _e545))), 1.5f);
rd_4 = _e787;
let _e789 = rd_4[1u];
if (_e789 < -0.0001f) {
let _e792 = rd_4[1u];
phi_6364_ = (-(_e766) / _e792);
} else {
phi_6364_ = 10000f;
}
let _e795 = phi_6364_;
let _e798 = given.uOwn[1i];
let _e805 = mix(mix(vec3<f32>(0.8f, 0.765f, 0.7f), vec3<f32>(0.085f, 0.085f, 0.1f), vec3(clamp(-(_e798), 0f, 1f))), vec3<f32>(0.72f, 0.3f, 0.13f), vec3(clamp(_e798, 0f, 1f)));
let _e806 = ssSun;
let _e809 = ssAmb;
ssSand = (_e805 * ((_e806 * select(0.9f, 0.3f, _e541)) + (_e809 * 0.4f)));
let _e813 = min(_e795, 600f);
g = (_e781 + (_e787 * _e813));
g[1u] = 0f;
let _e817 = g;
param_54 = (_e817.xz * vec2<f32>(0.9f, 1.7f));
let _e820 = noise_f((&param_54));
let _e821 = ssWet;
let _e824 = ((_e821 > 0.01f) && (_e795 < 600f));
phi_6396_ = 0f;
phi_6389_ = vec3<f32>(0f, 1f, 1f);
phi_6365_ = 0i;
loop {
let _e826 = phi_6396_;
let _e828 = phi_6389_;
let _e830 = phi_6365_;
local_7 = _e828;
local_10 = _e828;
local_13 = _e826;
local_14 = _e826;
if (_e830 < select(0i, 1i, _e824)) {
let _e833 = ssWet;
let _e837 = smoothstep(0.25f, 0.62f, ((_e820 + (0.45f * _e833)) - 0.1f));
let _e838 = ssWet;
let _e841 = g;
param_55 = ((_e841.xz * vec2<f32>(2.2f, 6f)) + vec2((5f * sin((_e614 * 0.022f)))));
let _e849 = noise_f((&param_55));
let _e850 = g;
param_56 = ((_e850.xz * vec2<f32>(3f, 7f)) - vec2((5f * cos((_e614 * 0.017f)))));
let _e858 = noise_f((&param_56));
let _e867 = given.uTexture;
wob = (((vec2<f32>(_e849, _e858) - vec2<f32>(0.5f, 0.5f)) * (((0.02f + (0.05f * (1f - _e837))) + (0.2f * _e575)) + (0.04f * _e867))) / vec2((1f + ((0.06f * _e795) * _e795))));
let _e877 = rd_4[0u];
let _e879 = wob[0u];
let _e882 = rd_4[1u];
let _e885 = wob[1u];
local_17 = (_e838 * mix(0.55f, 1f, _e837));
local_18 = vec3<f32>((_e877 + (_e879 * 1.5f)), (abs(_e882) * (1f + (2f * _e885))), 1.5f);
continue;
} else {
break;
}
continuing {
let _e1334 = local_17;
phi_6396_ = _e1334;
let _e1337 = local_18;
phi_6389_ = _e1337;
phi_6365_ = (_e830 + 1i);
}
}
phi_6425_ = vec3<f32>();
phi_6406_ = vec3<f32>();
phi_6383_ = vec3<f32>(1f, 1f, 1f);
phi_6378_ = vec3<f32>(0f, 0f, 0f);
phi_6366_ = 0i;
loop {
let _e892 = phi_6425_;
let _e894 = phi_6406_;
let _e896 = phi_6383_;
let _e898 = phi_6378_;
let _e900 = phi_6366_;
local_11 = _e896;
local_12 = _e898;
local_15 = _e892;
local_16 = _e894;
if (_e900 < select(1i, 2i, _e824)) {
let _e903 = (_e900 == 0i);
let _e904 = g;
let _e905 = vec3(_e903);
let _e908 = local_7;
param_57 = select(_e904, _e781, _e905);
param_58 = select(_e908, _e787, _e905);
ssThrough_f((&param_57), (&param_58), (&param_59), (&param_60));
let _e910 = param_59;
let _e911 = param_60;
if _e903 {
phi_6446_ = _e911;
phi_6445_ = _e910;
phi_6442_ = _e896;
phi_6441_ = _e898;
} else {
phi_6446_ = _e892;
phi_6445_ = _e894;
phi_6442_ = _e911;
phi_6441_ = _e910;
}
let _e913 = phi_6446_;
let _e915 = phi_6445_;
let _e917 = phi_6442_;
let _e919 = phi_6441_;
local_19 = _e913;
local_20 = _e915;
local_21 = _e917;
local_22 = _e919;
continue;
} else {
break;
}
continuing {
let _e1341 = local_19;
phi_6425_ = _e1341;
let _e1344 = local_20;
phi_6406_ = _e1344;
let _e1347 = local_21;
phi_6383_ = _e1347;
let _e1350 = local_22;
phi_6378_ = _e1350;
phi_6366_ = (_e900 + 1i);
}
}
let _e921 = (_e813 * 1.5f);
let _e923 = rd_4[0u];
let _e924 = rd_4[1u];
let _e927 = rd_4[2u];
param_61 = vec3<f32>(_e923, max(_e924, 0f), _e927);
let _e929 = ssSky_f((&param_61));
let _e932 = given.uRes[1u];
let _e934 = (_e921 / (1.5f * _e932));
let _e938 = (1f / (1f + ((_e921 * _e921) * 0.02f)));
let _e939 = g;
param_62 = (_e939.xz * 7f);
let _e942 = noise_f((&param_62));
let _e944 = g[2u];
let _e947 = g[0u];
let _e972 = ssWet;
let _e977 = gl_FragCoord_1[0u];
let _e979 = gl_FragCoord_1[1u];
let _e981 = gl_FragCoord_1;
param_63 = (floor(vec4<f32>(_e977, (_e932 - _e979), _e981.z, _e981.w).xy) + vec2<f32>(3f, 3f));
let _e989 = hash21_f((&param_63));
let _e992 = given.uTexture;
let _e999 = g[0u];
let _e1000 = g[2u];
let _e1004 = g[2u];
param_64 = vec2<f32>((0.5f + (_e999 / (2f + _e1000))), clamp((1f - ((_e1004 - 1.6f) * 0.2f)), 0f, 1f));
let _e1010 = piece_f((&param_64));
m = _e1010;
let _e1013 = m[3u];
let _e1016 = (_e1010.xyz / vec3(max(_e1013, 0.004f)));
dye = _e1016;
let _e1018 = dye[0u];
let _e1020 = dye[1u];
let _e1023 = dye[2u];
let _e1027 = (_e1016 / vec3(max(max(_e1018, _e1020), max(_e1023, 0.05f))));
dye = _e1027;
let _e1031 = m[3u];
let _e1038 = mix(vec3<f32>(1f, 1f, 1f), (((_e1027 * _e1027) * 0.95f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3((0.8f * clamp((_e1031 * (0.9f + (0.8f * _e699))), 0f, 1f))));
phi_6375_ = 0f;
phi_6371_ = vec3<f32>(1f, 1f, 1f);
phi_6369_ = 0i;
loop {
let _e1041 = phi_6375_;
let _e1043 = phi_6371_;
let _e1045 = phi_6369_;
local_8 = _e1043;
local_9 = _e1041;
let _e1046 = ssWet;
let _e1047 = (_e1046 < 0.95f);
phi_5271_ = _e1047;
if _e1047 {
let _e1048 = g[2u];
phi_5271_ = (_e1048 < 12f);
}
let _e1051 = phi_5271_;
if (_e1045 < select(0i, 1i, _e1051)) {
let _e1054 = g;
param_65 = _e1054;
let _e1055 = ssShade_f((&param_65), (&param_66));
let _e1056 = param_66;
local_23 = _e1056;
local_24 = _e1055;
continue;
} else {
break;
}
continuing {
let _e1359 = local_23;
phi_6375_ = _e1359;
let _e1362 = local_24;
phi_6371_ = _e1362;
phi_6369_ = (_e1045 + 1i);
}
}
let _e1058 = ssSun;
let _e1060 = local_8;
let _e1067 = ssAmb;
let _e1075 = local_9;
let _e1079 = rd_4[1u];
let _e1084 = (1f - clamp((-(_e1079) / length(_e787)), 0f, 1f));
let _e1085 = ssWet;
if (_e1085 > 0.01f) {
let _e1088 = local_10;
param_67 = _e1088;
let _e1089 = ssSky_f((&param_67));
phi_6390_ = _e1089;
} else {
phi_6390_ = vec3<f32>(0f, 0f, 0f);
}
let _e1091 = phi_6390_;
let _e1093 = local_11;
let _e1096 = local_12;
let _e1102 = local_13;
let _e1110 = local_14;
let _e1114 = g;
let _e1115 = _e1114.xz;
let _e1116 = ssBall;
let _e1122 = ((length((_e1115 - _e1116.xz)) - 0.2f) - (1.5f * _e715));
let _e1126 = given.uKind[4i];
let _e1136 = (_e1115 * 45f);
let _e1137 = floor(_e1136);
param_68 = (_e1137 - (floor((_e1137 / vec2<f32>(211f, 211f))) * vec2<f32>(211f, 211f)));
let _e1142 = hash21_f((&param_68));
let _e1143 = ssSun;
let _e1144 = ssWet;
let _e1166 = ((mix(((((((_e805 * (1f + ((_e989 - 0.5f) * (0.06f + (0.06f * _e992))))) * _e1038) * max(((((_e1058 * _e1060) * (1f + (1.1f * ((((((0.2f * sin(((((_e944 * 34f) + (_e947 * 9f)) + (_e820 * 15f)) + (_e942 * 1.6f)))) * (0.3f + _e820)) * exp(((((-(_e934) * _e934) * _e921) * _e921) * 700f))) + ((0.34f * (_e942 - 0.5f)) * _e938)) + (0.35f * (_e820 - 0.5f))) * (1f - (0.9f * _e972)))))) * select(0.88f, 0.45f, _e541)) + (_e1067 * select(0.26f, 0.62f, _e541))), vec3<f32>(0f, 0f, 0f))) * 1.35f) * (1f - (0.3f * _e1075))) * mix(1f, 0.3f, _e1102)), (((_e1096 + (_e1093 * _e1091)) * (_e805 * vec3<f32>(1.3157895f, 1.3157895f, 1.3157895f))) * mix(vec3<f32>(1f, 1f, 1f), _e1038, vec3<f32>(0.8f, 0.8f, 0.8f))), vec3((_e1110 * (0.62f + (((0.33f * _e1084) * _e1084) * _e1084))))) * mix(vec3<f32>(1f, 1f, 1f), (_e1126 * 1.3f), vec3(((0.85f * _e713) * exp(((_e1122 * -5f) * (_e1122 * 5f))))))) + (((((_e1143 * ((0.2f - (0.12f * _e1144)) + (3f * _e992))) * smoothstep(0.975f, 0.985f, _e1142)) * _e938) * (0.5f + (0.5f * sin(((_e614 * 0.8f) + (_e1142 * 900f)))))) * (1f - smoothstep(0.1f, 0.32f, length((fract(_e1136) - vec2<f32>(0.5f, 0.5f)))))));
phi_6398_ = _e1166;
if (_e575 > 0f) {
let _e1168 = g;
param_69 = ((_e1168.xz * vec2<f32>(0.9f, 2f)) + vec2<f32>(0f, (2f * _e778)));
let _e1174 = noise_f((&param_69));
let _e1175 = g;
param_70 = ((_e1175.xz * vec2<f32>(4f, 7f)) - vec2((2f * cos((_e614 * 0.04f)))));
let _e1183 = noise_f((&param_70));
let _e1188 = ssSun;
let _e1189 = ssAmb;
phi_6398_ = mix(_e1166, ((_e1188 + _e1189) * 0.7f), vec3(((0.75f * _e575) * (1f - smoothstep(0.01f, (0.05f + (2f * _e934)), abs(((_e1174 + (0.35f * _e1183)) - 0.66f)))))));
}
let _e1201 = phi_6398_;
let _e1202 = g[0u];
let _e1208 = g[0u];
let _e1218 = (((15f + (0.8f * sin(((_e1202 * 0.35f) + 1f)))) + (0.5f * sin(((_e1208 * 0.9f) + (_e614 * 0.12f))))) + (0.5f * sin((_e614 * 0.17f))));
let _e1219 = (_e934 * 8f);
let _e1223 = g[2u];
let _e1227 = given.uOwn[7i];
let _e1230 = (1f - clamp(-(_e1227), 0f, 1f));
let _e1232 = g[0u];
let _e1234 = g[2u];
param_71 = vec2<f32>((_e1232 * 0.5f), ((_e1234 * 0.9f) + (6f * sin((_e614 * 0.04f)))));
let _e1241 = noise_f((&param_71));
let _e1242 = ssZen;
let _e1244 = ssSun;
let _e1247 = ssHzn;
let _e1249 = ssHzn;
let _e1251 = given.uMic;
let _e1257 = mix(mix(((_e1242 * 0.7f) + (vec3<f32>(0f, 0.16f, 0.15f) * _e1244)), _e1247, vec3<f32>(0.12f, 0.12f, 0.12f)), _e1249, vec3((smoothstep((0.55f - (0.2f * _e1251)), 0.85f, _e1241) * 0.6f)));
phi_6399_ = _e1257;
if _e541 {
phi_6399_ = mix((_e929 * 0.9f), (_e1257 * 0.6f), vec3<f32>(0.14f, 0.14f, 0.14f));
}
let _e1262 = phi_6399_;
let _e1265 = g[2u];
let _e1266 = (_e1265 - _e1218);
let _e1268 = ssSun;
let _e1269 = ssAmb;
let _e1280 = ssHzn;
let _e1283 = given.uSpace;
let _e1294 = rd_4[1u];
let _e1298 = mix(_e929, mix(mix(mix(_e1201, _e1262, vec3((smoothstep((_e1218 - _e1219), ((_e1218 + 0.3f) + _e1219), _e1223) * _e1230))), ((_e1268 + _e1269) * 0.75f), vec3(((select(0.8f, 0.35f, _e541) * exp(((_e1266 * -1.25f) * (_e1266 * 1.25f)))) * _e1230))), _e1280, vec3((1f - exp(((_e813 * -1.5f) * ((0.006f + (0.012f * _e1283)) + (0.22f * _e554))))))), vec3(smoothstep(0f, (2f / _e932), -(_e1294))));
phi_6437_ = _e1298;
if (_e554 > 0f) {
let _e1300 = ssHzn;
let _e1302 = rd_4[1u];
let _e1303 = abs(_e1302);
phi_6437_ = mix(_e1298, _e1300, vec3(((_e554 * 0.6f) * exp((_e1303 * -9f)))));
}
let _e1311 = phi_6437_;
let _e1313 = local_15;
let _e1316 = local_16;
return pow((vec3<f32>(1f, 1f, 1f) - exp((-(max((_e1316 + (_e1313 * _e1311)), vec3<f32>(0f, 0f, 0f))) * 1.75f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e515 = (*a_3);
let _e516 = cos(_e515);
let _e517 = (*a_3);
let _e518 = sin(_e517);
return mat2x2<f32>(vec2<f32>(_e516, -(_e518)), vec2<f32>(_e518, _e516));
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_72: f32;
var phi_6447_: f32;
let _e518 = given.uStand[0u];
param_72 = _e518;
let _e519 = rot_f((&param_72));
let _e520 = (*p_4);
(*p_4) = (_e519 * _e520);
let _e524 = given.uBend[0u];
if (_e524 > 1.5f) {
let _e526 = (6.2831855f / _e524);
let _e527 = (*p_4);
let _e528 = length(_e527);
if (_e528 > 0.00001f) {
let _e531 = (*p_4)[1u];
let _e533 = (*p_4)[0u];
phi_6447_ = atan2(_e531, _e533);
} else {
phi_6447_ = 0f;
}
let _e536 = phi_6447_;
let _e543 = abs(((_e536 - (floor((_e536 / _e526)) * _e526)) - (3.1415927f / _e524)));
(*p_4) = (vec2<f32>(cos(_e543), sin(_e543)) * _e528);
}
let _e550 = given.uBend[1u];
let _e552 = (*p_4);
let _e553 = (*p_4);
let _e558 = (*p_4);
(*p_4) = (_e558 * max(0.2f, (1f + ((0.55f * _e550) * dot(_e552, _e553)))));
let _e562 = given.uBend[2u];
let _e565 = (*p_4)[1u];
let _e568 = given.uTime;
let _e572 = (*p_4)[1u];
let _e580 = (*p_4)[0u];
let _e585 = (*p_4)[0u];
let _e594 = (*p_4);
(*p_4) = (_e594 + (vec2<f32>((sin(((_e565 * 9f) + (_e568 * 0.53f))) + (0.6f * sin(((_e572 * 21f) - (_e568 * 0.71f))))), (sin(((_e580 * 8f) - (_e568 * 0.47f))) + (0.6f * sin(((_e585 * 19f) + (_e568 * 0.67f)))))) * (0.02f * _e562)));
let _e596 = (*p_4);
let _e599 = given.uStand[3u];
let _e603 = given.uStand;
return ((_e596 / vec2(_e599)) + _e603.yz);
}
fn main_1() {
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec3<f32>;
var param_76: vec2<f32>;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: vec3<f32>;
var param_80: vec2<f32>;
var phi_6253_: vec2<f32>;
var phi_6254_: vec3<f32>;
let _e523 = gl_FragCoord_1[0u];
let _e526 = given.uRes[1u];
let _e528 = gl_FragCoord_1[1u];
let _e530 = gl_FragCoord_1;
let _e535 = vec4<f32>(_e523, (_e526 - _e528), _e530.z, _e530.w).xy;
let _e537 = given.uRes;
let _e541 = ((_e535 - (_e537 * 0.5f)) / vec2(_e526));
let _e543 = given.uSize;
let _e546 = (_e541 / vec2((0.5f + _e543)));
let _e548 = given.uWorld;
let _e549 = (_e548 > 0.5f);
phi_6253_ = _e546;
if _e549 {
param_73 = _e546;
let _e550 = worldStand_f((&param_73));
phi_6253_ = _e550;
}
let _e552 = phi_6253_;
param_74 = _e552;
let _e553 = render_f((&param_74));
let _e554 = max(_e553, vec3<f32>(0f, 0f, 0f));
phi_6254_ = _e554;
if _e549 {
param_75 = _e554;
param_76 = _e541;
let _e555 = worldColour_f((&param_75), (&param_76));
phi_6254_ = _e555;
}
let _e557 = phi_6254_;
param_77 = _e557;
let _e559 = given.uHue;
param_78 = _e559;
let _e560 = hueShift_f((&param_77), (&param_78));
param_79 = _e560;
let _e561 = grade_f((&param_79));
let _e563 = given.uTime;
param_80 = (_e535 + vec2((fract(_e563) * 91.7f)));
let _e568 = hash21_f((&param_80));
let _e573 = clamp((_e561 + vec3(((_e568 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e573.x, _e573.y, _e573.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
