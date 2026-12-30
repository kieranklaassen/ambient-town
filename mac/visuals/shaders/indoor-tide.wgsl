const table_0: array<vec2<f32>, 7> = array<vec2<f32>, 7>(vec2<f32>(-1.3f, -1.5f), vec2<f32>(2.75f, 0.7f), vec2<f32>(3.4f, -0.9f), vec2<f32>(1.15f, 1.5f), vec2<f32>(0.1f, -2.3f), vec2<f32>(3.1f, 2.1f), vec2<f32>(-0.3f, 0.05f));
const table_1: array<vec2<f32>, 7> = array<vec2<f32>, 7>(vec2<f32>(-1.75f, 0.5f), vec2<f32>(-0.35f, 2.1f), vec2<f32>(1.2f, 0.5f), vec2<f32>(2.5f, 1.7f), vec2<f32>(0.3f, -1.35f), vec2<f32>(1.75f, 2.6f), vec2<f32>(-1.5f, 2.7f));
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
var<private> itPx: f32;
var<private> itB: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> itRy: f32;
var<private> itNight: f32;
var<private> itH: f32;
var<private> itLive: f32;
var<private> itSun: vec3<f32>;
var<private> itSunC: vec3<f32>;
var<private> itDay: vec3<f32>;
var<private> itHor: vec3<f32>;
var<private> itZen: vec3<f32>;
var<private> itSea: vec3<f32>;
var<private> itWall: vec3<f32>;
var<private> itLo: vec3<f32>;
var<private> itHi: vec3<f32>;
var<private> itFrom: vec3<f32>;
var<private> itGlobe: vec3<f32>;
var<private> itRing: vec2<f32>;
var<private> itT: f32;
var<private> itId: i32;
var<private> itN: vec3<f32>;
var<private> itBend: vec2<f32>;
var<private> itCue: f32;
var<private> itUpSun: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e573 = (*p);
(*p) = fract((_e573 * vec2<f32>(105.354f, 406.228f)));
let _e576 = (*p);
let _e577 = (*p);
let _e580 = (*p);
(*p) = (_e580 + vec2(dot(_e576, (_e577 + vec2<f32>(47.04f, 47.04f)))));
let _e584 = (*p)[0u];
let _e586 = (*p)[1u];
return fract((_e584 * _e586));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e573 = (*c);
let _e581 = (*c)[2u];
let _e585 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e573.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e585)) * _e581);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e575 = (*c_1);
let _e580 = (*c_1);
let _e586 = (*c_1)[2u];
let _e588 = (*c_1)[1u];
let _e591 = mix(vec4<f32>(_e575.z, _e575.y, -1f, 0.6666667f), vec4<f32>(_e580.y, _e580.z, 0f, -0.33333334f), vec4(step(_e586, _e588)));
q = _e591;
let _e594 = (*c_1)[0u];
let _e599 = (*c_1)[0u];
let _e604 = q[0u];
let _e605 = (*c_1)[0u];
r = mix(vec4<f32>(_e591.x, _e591.y, _e591.w, _e594), vec4<f32>(_e599, _e591.y, _e591.z, _e591.x), vec4(step(_e604, _e605)));
let _e610 = r[0u];
let _e612 = r[3u];
let _e614 = r[1u];
let _e616 = (_e610 - min(_e612, _e614));
let _e618 = r[2u];
let _e619 = r[3u];
let _e620 = r[1u];
let _e627 = r[0u];
let _e630 = r[0u];
return vec3<f32>(abs((_e618 + ((_e619 - _e620) / ((6f * _e616) + 0.000001f)))), (_e616 / (_e627 + 0.000001f)), _e630);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6398_: bool;
let _e577 = given.uCalm;
let _e578 = (_e577 <= 0f);
phi_6398_ = _e578;
if _e578 {
let _e580 = given.uPull;
phi_6398_ = (_e580 <= 0f);
}
let _e583 = phi_6398_;
if _e583 {
let _e584 = (*c_2);
return _e584;
}
let _e585 = (*c_2);
param = _e585;
let _e586 = gradeToHsv_f((&param));
h = _e586;
let _e588 = given.uArcMid;
let _e590 = given.uArcWide;
let _e592 = h[0u];
let _e600 = h[1u];
let _e603 = h[2u];
param_1 = vec3<f32>(fract((_e588 + (_e590 * sin((6.2831855f * (_e592 - 0.32f)))))), (_e600 * 0.9f), _e603);
let _e605 = gradeToRgb_f((&param_1));
let _e606 = (*c_2);
let _e608 = given.uPull;
(*c_2) = mix(_e606, _e605, vec3(_e608));
let _e611 = (*c_2);
let _e613 = (*c_2);
(*c_2) = mix(_e613, vec3(dot(_e611, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e577));
let _e617 = min(_e577, 0.5f);
let _e618 = (*c_2);
return ((_e618 * (1f - (0.2f * _e617))) + vec3((0.024f * _e617)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e574 = (*turn);
let _e575 = (_e574 * 6.2831855f);
let _e576 = cos(_e575);
let _e577 = (*c_3);
let _e579 = (*c_3);
let _e584 = (*c_3);
return (((_e577 * _e576) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e579) * sin(_e575))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e584)) * (1f - _e576)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e573 = (*c_4);
return dot(_e573, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7046_: f32;
var phi_7047_: vec3<f32>;
var phi_7048_: f32;
let _e577 = (*c_5);
let _e581 = given.uTouch[0u];
(*c_5) = (min(_e577, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e581)));
let _e585 = (*c_5);
let _e588 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e585, vec3((1f + (select(1.1f, 0.7f, (_e588 < 0f)) * _e588)))), vec3<f32>(0f, 0f, 0f));
let _e596 = (*c_5);
param_2 = _e596;
let _e597 = worldLight_f((&param_2));
let _e600 = given.uTouch[3u];
phi_7046_ = _e597;
if (_e600 > 0f) {
let _e602 = (*c_5);
(*c_5) = max((_e602 + vec3((_e600 * (1f - (2f * min(_e597, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e610 = (*c_5);
param_3 = _e610;
let _e611 = worldLight_f((&param_3));
phi_7046_ = _e611;
}
let _e613 = phi_7046_;
let _e615 = given.uToned;
if (_e615 > 0f) {
let _e617 = clamp(_e613, 0f, 1f);
if (_e617 < 0.5f) {
let _e621 = given.uTones[0i];
let _e624 = given.uTones[1i];
phi_7047_ = mix(_e621, _e624, vec3(smoothstep(0f, 0.5f, _e617)));
} else {
let _e630 = given.uTones[1i];
let _e633 = given.uTones[2i];
phi_7047_ = mix(_e630, _e633, vec3(smoothstep(0.5f, 1f, _e617)));
}
let _e638 = phi_7047_;
let _e639 = (*c_5);
(*c_5) = mix(_e639, _e638, vec3(_e615));
}
let _e642 = (*c_5);
param_4 = _e642;
let _e643 = worldLight_f((&param_4));
let _e645 = (*c_5);
let _e648 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e643), _e645, vec3((1f + (select(1.2f, 1f, (_e648 < 0f)) * _e648)))), vec3<f32>(0f, 0f, 0f));
let _e658 = given.uMist[3u];
if (_e658 > 0f) {
let _e661 = (*p_1)[1u];
let _e663 = clamp((0.5f + _e661), 0f, 1f);
let _e665 = given.uMistFrom;
if (_e665 < 0f) {
phi_7048_ = mix(1f, (1f - _e663), -(_e665));
} else {
phi_7048_ = mix(1f, _e663, _e665);
}
let _e672 = phi_7048_;
let _e673 = (*c_5);
let _e675 = given.uMist;
(*c_5) = mix(_e673, _e675.xyz, vec3(clamp((_e658 * mix(1f, (1.4f * _e672), abs(_e665))), 0f, 1f)));
}
let _e684 = (*c_5);
let _e686 = given.uEdge;
let _e687 = (*p_1);
return (_e684 * (1f - (_e686 * smoothstep(0.3f, 1.05f, length((_e687 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e573 = (*light);
(*light) = max(_e573, vec3<f32>(0f, 0f, 0f));
let _e575 = (*light);
let _e576 = (*light);
let _e580 = (*light);
(*light) = ((_e575 * (vec3<f32>(1f, 1f, 1f) + (_e576 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e580));
let _e583 = (*light);
return pow(_e583, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn itIn_f(d: ptr<function, f32>) -> f32 {
let _e573 = (*d);
let _e574 = itPx;
return clamp(((_e573 * _e574) + 0.5f), 0f, 1f);
}
fn itBan_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
let _e579 = (*q_1)[0u];
let _e585 = (*q_1)[0u];
let _e588 = (1.06f + ((_e585 - 0.5f) * 0.6481481f));
let _e590 = (*q_1)[1u];
param_5 = (0.03f - abs((_e590 - _e588)));
let _e594 = itIn_f((&param_5));
let _e595 = (*q_1)[0u];
param_6 = (_e595 + -0.44f);
let _e598 = itIn_f((&param_6));
let _e600 = (*q_1)[0u];
param_7 = (2.7f - _e600);
let _e602 = itIn_f((&param_7));
let _e604 = (*q_1)[0u];
let _e605 = (_e604 - 0.5f);
let _e611 = abs((fract(((_e605 * 7.4074073f) - 0.5f)) - 0.5f));
param_8 = (0.013f - (_e611 * 0.135f));
let _e615 = itIn_f((&param_8));
let _e617 = (*q_1)[1u];
let _e620 = (*q_1)[1u];
let _e623 = (*q_1)[0u];
let _e626 = (*q_1)[0u];
let _e630 = (*q_1)[0u];
param_9 = (0.048f - abs((_e630 + -0.48f)));
let _e635 = itIn_f((&param_9));
let _e636 = (*q_1)[1u];
let _e639 = (*q_1)[1u];
return max(max(((_e594 * _e598) * _e602), ((((_e615 * step(((0.175f * (floor(((_e579 - 0.5f) * 3.7037036f)) + 1f)) - 0.01f), _e617)) * step(_e620, _e588)) * step(0.5f, _e623)) * step(_e626, 2.66f))), ((_e635 * step(_e636, 1.24f)) * step(0f, _e639)));
}
fn itInv_f(d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e573 = (*d_1);
let _e574 = (*d_1);
return (vec3<f32>(1f, 1f, 1f) / (_e573 + ((step(vec3<f32>(0f, 0f, 0f), _e574) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.00002f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_263_: bool;
var phi_270_: bool;
var phi_277_: bool;
let _e574 = (*uv)[0u];
let _e575 = (_e574 < 0f);
phi_263_ = _e575;
if !(_e575) {
let _e577 = (*uv)[0u];
phi_263_ = (_e577 > 1f);
}
let _e580 = phi_263_;
phi_270_ = _e580;
if !(_e580) {
let _e583 = (*uv)[1u];
phi_270_ = (_e583 < 0f);
}
let _e586 = phi_270_;
phi_277_ = _e586;
if !(_e586) {
let _e589 = (*uv)[1u];
phi_277_ = (_e589 > 1f);
}
let _e592 = phi_277_;
if _e592 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e593 = (*uv);
let _e594 = textureSample(uMapT, uMapS, _e593);
return _e594;
}
fn itRamp_f(x: ptr<function, f32>) -> f32 {
let _e573 = (*x);
(*x) = clamp(_e573, 0f, 1f);
let _e575 = (*x);
let _e576 = (*x);
let _e578 = (*x);
return ((_e575 * _e576) * (3f - (2f * _e578)));
}
fn itNoise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f: vec2<f32>;
var n: vec4<f32>;
let _e576 = (*p_2);
let _e577 = floor(_e576);
i = _e577;
let _e578 = (*p_2);
let _e579 = (_e578 - _e577);
f = ((_e579 * _e579) * (vec2<f32>(3f, 3f) - (_e579 * 2f)));
let _e585 = i[0u];
let _e587 = i[1u];
let _e593 = fract(((vec4((_e585 + (_e587 * 57f))) + vec4<f32>(0f, 1f, 57f, 58f)) * 0.1031f));
let _e595 = (_e593 * (_e593 + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)));
let _e598 = fract((_e595 * (_e595 + _e595)));
n = _e598;
let _e602 = f[1u];
let _e604 = mix(_e598.xy, _e598.zw, vec2(_e602));
n[0u] = _e604.x;
n[1u] = _e604.y;
let _e609 = n[0u];
let _e610 = n[1u];
let _e612 = f[0u];
return mix(_e609, _e610, _e612);
}
fn itCut_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e576 = (*q_2)[0u];
let _e579 = (*q_2)[2u];
let _e581 = ((_e576 * 0.9f) + (_e579 * 1.1f));
let _e583 = itHi[1u];
let _e586 = given.uOwn[7i];
param_10 = vec2<f32>(_e581, 3f);
let _e593 = itNoise_f((&param_10));
param_11 = vec2<f32>(floor((_e581 * 6f)), 9f);
let _e599 = itNoise_f((&param_11));
return (_e583 * (1f - (clamp(((2f * max(-(_e586), 0f)) - 1f), 0f, 1f) * ((0.12f + (0.62f * _e593)) + (0.07f * _e599)))));
}
fn itWrap_f(z: ptr<function, f32>) -> f32 {
let _e575 = given.uOwn[6i];
let _e577 = itB;
if ((_e575 > 0f) && !(_e577)) {
let _e580 = (*z);
let _e586 = itHi[2u];
let _e592 = (*z);
(*z) = (_e592 - (3.7f * clamp(floor(((_e580 + 1.6f) * 0.27027026f)), 0f, floor(((_e586 - 2.3f) * 0.27027026f)))));
}
let _e594 = (*z);
return _e594;
}
fn itSunIn_f(q_3: ptr<function, vec3<f32>>) -> f32 {
var param_12: f32;
var u: vec2<f32>;
var a: vec4<f32>;
var k: vec3<f32>;
var param_13: vec3<f32>;
var param_14: f32;
var phi_6660_: vec4<f32>;
var phi_6662_: f32;
let _e580 = (*q_3)[0u];
let _e582 = itLo[0u];
let _e585 = itSun[0u];
let _e587 = ((_e580 - _e582) / -(_e585));
let _e590 = (1f / (0.012f + (0.02f * _e587)));
let _e592 = (*q_3)[2u];
let _e594 = itSun[2u];
param_12 = (_e592 + (_e594 * _e587));
let _e597 = itWrap_f((&param_12));
let _e598 = (*q_3)[0u];
let _e599 = (*q_3)[2u];
let _e604 = (*q_3)[1u];
let _e605 = (*q_3)[2u];
let _e609 = vec2<f32>(((_e598 - (0.625f * _e599)) + 1.15f), ((_e604 + (0.65f * _e605)) - 2.15f));
u = _e609;
let _e610 = itB;
if _e610 {
let _e612 = (vec2<f32>(0.95f, 1f) - abs(_e609));
let _e614 = u[0u];
let _e618 = u[1u];
phi_6660_ = (vec4<f32>(_e612.x, _e612.y, (abs(_e614) - 0.035f), (abs((abs(_e618) - 0.33f)) - 0.03f)) * 16f);
} else {
let _e629 = given.uOwn[6i];
let _e633 = (*q_3)[1u];
let _e636 = itSun[1u];
phi_6660_ = (vec4<f32>(1f, (((2.38f + (0.9f * max(_e629, 0f))) - _e633) - (_e636 * _e587)), (_e597 - -0.8f), (2.1f - _e597)) * _e590);
}
let _e644 = phi_6660_;
a = clamp((_e644 + vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e647 = (*q_3)[1u];
let _e649 = itSun[1u];
let _e651 = (_e647 - (_e649 * _e587));
let _e652 = itH;
let _e658 = given.uOwn[6i];
let _e667 = a[2u];
let _e670 = a[3u];
itUpSun = (((clamp(((_e651 - _e652) * _e590), 0f, 1f) * clamp((((2.38f + (0.9f * max(_e658, 0f))) - _e651) * _e590), 0f, 1f)) * _e667) * _e670);
let _e673 = a[0u];
let _e675 = a[1u];
let _e677 = a[2u];
let _e679 = a[3u];
let _e680 = (((_e673 * _e675) * _e677) * _e679);
let _e683 = given.uOwn[7i];
phi_6662_ = _e680;
if (_e683 < 0f) {
let _e685 = (*q_3)[2u];
let _e687 = itLo[2u];
let _e689 = itSun[2u];
let _e693 = (*q_3);
let _e694 = itSun;
let _e696 = (_e693 + (_e694 * min(_e587, ((_e685 - _e687) / -(_e689)))));
k = _e696;
let _e704 = k[1u];
param_13 = _e696;
let _e705 = itCut_f((&param_13));
param_14 = ((_e704 - _e705) * 3f);
let _e708 = itRamp_f((&param_14));
phi_6662_ = max(_e680, ((clamp(((1.4f * max(-(_e683), 0f)) - 0.4f), 0f, 1f) * 0.5f) * _e708));
}
let _e712 = phi_6662_;
return _e712;
}
fn itRow_f(z_1: ptr<function, f32>) -> f32 {
var phi_6577_: f32;
let _e575 = given.uOwn[6i];
let _e577 = itB;
if ((_e575 > 0f) && !(_e577)) {
let _e580 = (*z_1);
phi_6577_ = (3.7f * clamp(floor((((_e580 - 0.75f) * 0.27027026f) + 0.5f)), 0f, 3f));
} else {
phi_6577_ = 0f;
}
let _e588 = phi_6577_;
return _e588;
}
fn itStepH_f(x_1: ptr<function, f32>) -> f32 {
let _e573 = (*x_1);
return (0.175f * (floor((_e573 * 3.7037036f)) + 1f));
}
fn itP_f(x_2: ptr<function, f32>) -> f32 {
let _e573 = (*x_2);
let _e574 = (*x_2);
(*x_2) = (_e574 * _e573);
let _e576 = (*x_2);
let _e577 = (*x_2);
return (_e576 * _e577);
}
fn itArch_f(u_1: ptr<function, vec2<f32>>) -> f32 {
var phi_6580_: f32;
let _e574 = (*u_1)[1u];
if (_e574 < 0f) {
let _e577 = (*u_1)[0u];
phi_6580_ = abs(_e577);
} else {
let _e579 = (*u_1);
phi_6580_ = length(_e579);
}
let _e582 = phi_6580_;
let _e583 = itB;
let _e587 = given.uOwn[7i];
return (_e582 - (select(0.76f, 0.92f, _e583) * max(_e587, 0f)));
}
fn itArchAt_f(q_4: ptr<function, vec3<f32>>) -> vec2<f32> {
var phi_6578_: f32;
var phi_6579_: vec2<f32>;
let _e574 = (*q_4)[0u];
let _e579 = itB;
if _e579 {
let _e582 = given.uOwn[6i];
phi_6578_ = step(0.2f, _e582);
} else {
phi_6578_ = 0f;
}
let _e585 = phi_6578_;
let _e586 = (clamp(floor(((_e574 - 1f) * 0.37037036f)), 0f, 1f) * _e585);
let _e587 = itB;
if _e587 {
let _e588 = (*q_4)[0u];
let _e593 = (*q_4)[1u];
phi_6579_ = vec2<f32>(((_e588 - 2.3f) - (2.7f * _e586)), ((_e593 - 1.1f) - _e586));
} else {
let _e597 = (*q_4)[0u];
let _e598 = (_e597 + 0.7f);
let _e605 = (*q_4)[1u];
let _e609 = given.uOwn[6i];
phi_6579_ = vec2<f32>(((_e598 - (floor((_e598 / 1.9f)) * 1.9f)) - 0.95f), ((_e605 - 1.35f) - (1.2f * max(_e609, 0f))));
}
let _e615 = phi_6579_;
return _e615;
}
fn hash31_f(p_3: ptr<function, vec3<f32>>) -> f32 {
let _e573 = (*p_3);
(*p_3) = fract((_e573 * 0.1031f));
let _e576 = (*p_3);
let _e577 = (*p_3);
let _e581 = (*p_3);
(*p_3) = (_e581 + vec3(dot(_e576, (_e577.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e585 = (*p_3)[0u];
let _e587 = (*p_3)[1u];
let _e590 = (*p_3)[2u];
return fract(((_e585 + _e587) * _e590));
}
fn itAw_f(x_3: ptr<function, f32>) -> f32 {
let _e573 = (*x_3);
(*x_3) = clamp((1f - (0.22f * _e573)), 0f, 1f);
let _e577 = (*x_3);
let _e578 = (*x_3);
(*x_3) = (_e578 * _e577);
let _e580 = (*x_3);
let _e581 = (*x_3);
return (_e580 * _e581);
}
fn itTri_f(x_4: ptr<function, f32>) -> f32 {
let _e573 = (*x_4);
(*x_4) = (abs((fract(_e573) - 0.5f)) * 2f);
let _e578 = (*x_4);
let _e579 = (*x_4);
let _e581 = (*x_4);
return (((_e578 * _e579) * (6f - (4f * _e581))) - 1f);
}
fn itShade_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, full: ptr<function, bool>, bend: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_5: vec3<f32>;
var n_1: vec3<f32>;
var param_15: f32;
var u1_: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var kk: vec3<f32>;
var param_22: f32;
var param_23: f32;
var wb: vec2<f32>;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var k_1: vec2<f32>;
var param_34: f32;
var param_35: f32;
var t: vec2<f32>;
var param_36: f32;
var dd: vec2<f32>;
var lf: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: f32;
var pq: vec2<f32>;
var pd: vec2<f32>;
var param_48: f32;
var param_49: f32;
var l: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var wr: vec3<f32>;
var wh: vec2<f32>;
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
var c_6: vec2<f32>;
var k_2: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var v: vec3<f32>;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: vec2<f32>;
var lv: vec3<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var phi_2987_: bool;
var phi_2996_: bool;
var phi_3004_: bool;
var phi_6663_: vec2<f32>;
var phi_6664_: vec2<f32>;
var phi_6665_: f32;
var phi_6666_: vec2<f32>;
var phi_6667_: vec2<f32>;
var phi_6668_: vec2<f32>;
var phi_6673_: vec2<f32>;
var phi_6674_: vec2<f32>;
var phi_6675_: vec2<f32>;
var phi_3337_: bool;
var phi_3375_: bool;
var phi_3376_: bool;
var phi_3377_: bool;
var phi_6677_: f32;
var phi_6678_: vec3<f32>;
var phi_6832_: vec3<f32>;
var phi_6679_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6681_: vec3<f32>;
var phi_6682_: f32;
var phi_6683_: f32;
var phi_6801_: vec3<f32>;
var phi_6684_: f32;
var phi_6800_: vec3<f32>;
var phi_6769_: f32;
var phi_6687_: f32;
var phi_6688_: f32;
var phi_6689_: vec4<f32>;
var phi_6690_: vec2<f32>;
var phi_6691_: f32;
var phi_6704_: f32;
var phi_6692_: f32;
var phi_3959_: bool;
var phi_6713_: vec3<f32>;
var phi_6711_: f32;
var phi_4000_: bool;
var phi_6714_: vec3<f32>;
var phi_6715_: vec3<f32>;
var phi_6716_: vec3<f32>;
var phi_6803_: vec3<f32>;
var phi_6771_: f32;
var phi_6802_: vec3<f32>;
var phi_6770_: f32;
var phi_6799_: vec3<f32>;
var phi_6768_: f32;
var phi_6798_: vec3<f32>;
var phi_6797_: vec3<f32>;
var phi_6766_: f32;
var phi_6717_: f32;
var phi_6718_: f32;
var phi_6719_: vec3<f32>;
var phi_6720_: f32;
var phi_6721_: f32;
var phi_6722_: f32;
var phi_6723_: f32;
var phi_6724_: f32;
var phi_6725_: f32;
var phi_6726_: vec3<f32>;
var phi_6728_: f32;
var phi_6794_: vec3<f32>;
var phi_6763_: f32;
var phi_4574_: bool;
var phi_6729_: f32;
var phi_6730_: f32;
var phi_6806_: vec3<f32>;
var phi_6792_: vec3<f32>;
var phi_6761_: f32;
var phi_6731_: vec3<f32>;
var phi_6741_: vec3<f32>;
var phi_6732_: f32;
var phi_6733_: f32;
var phi_6747_: f32;
var phi_6737_: f32;
var phi_6736_: f32;
var phi_6750_: vec3<f32>;
var phi_6744_: f32;
var phi_6779_: vec3<f32>;
var phi_6810_: vec3<f32>;
var phi_6780_: vec3<f32>;
var phi_6867_: vec3<f32>;
let _e669 = (*ro);
let _e670 = (*rd);
let _e671 = itT;
q_5 = (_e669 + (_e670 * _e671));
let _e674 = itN;
n_1 = _e674;
let _e676 = itSun[0u];
let _e678 = itSun[1u];
let _e681 = itSun[2u];
let _e683 = itT;
let _e684 = itRy;
let _e687 = q_5[2u];
param_15 = _e687;
let _e688 = itWrap_f((&param_15));
let _e689 = q_5[2u];
let _e694 = min(floor(((_e689 + -0.49f) * 3.7037036f)), 8f);
let _e695 = itId;
itPx = (0.6f / (_e683 * _e684));
let _e698 = q_5[1u];
let _e699 = itH;
if (_e698 < _e699) {
let _e701 = (*bend);
let _e702 = itH;
let _e703 = q_5[1u];
let _e706 = q_5;
let _e708 = (_e706.xz + (_e701 * (_e702 - _e703)));
q_5[0u] = _e708.x;
q_5[2u] = _e708.y;
}
let _e712 = (_e695 == 1i);
phi_2987_ = _e712;
if _e712 {
let _e714 = n_1[1u];
phi_2987_ = (_e714 > 0.5f);
}
let _e717 = phi_2987_;
let _e718 = (_e695 == 11i);
phi_2996_ = _e718;
if _e718 {
let _e720 = n_1[0u];
phi_2996_ = (_e720 < 0.5f);
}
let _e723 = phi_2996_;
phi_3004_ = _e723;
if _e723 {
let _e725 = n_1[1u];
phi_3004_ = (_e725 > 0.5f);
}
let _e728 = phi_3004_;
let _e729 = q_5[1u];
let _e730 = itH;
let _e731 = (_e729 < _e730);
let _e733 = given.uTime;
if _e731 {
let _e735 = q_5;
phi_6664_ = (_e735.xz * 2.4f);
} else {
let _e739 = n_1[1u];
if (_e739 < -0.5f) {
let _e741 = q_5;
phi_6663_ = (_e741.xz * vec2<f32>(1.5f, 2.2f));
} else {
let _e745 = q_5[0u];
let _e747 = q_5[2u];
let _e749 = q_5[1u];
phi_6663_ = vec2<f32>(((_e745 * 1.8f) + _e747), (_e749 * 2f));
}
let _e753 = phi_6663_;
phi_6664_ = _e753;
}
let _e755 = phi_6664_;
u1_ = _e755;
let _e757 = u1_[1u];
param_16 = ((_e757 * 0.175f) + (_e733 * 0.0432f));
let _e761 = itTri_f((&param_16));
let _e763 = u1_[0u];
param_17 = ((_e763 * 0.2f) - (_e733 * 0.032f));
let _e767 = itTri_f((&param_17));
let _e769 = (vec2<f32>(_e761, _e767) * 0.8f);
let _e770 = u1_;
u1_ = (_e770 + (_e769 + vec2<f32>((_e733 * 0.096f), 0f)));
if _e728 {
let _e780 = q_5[2u];
phi_6665_ = ((_e780 - 0.5f) - (_e694 * 0.27f));
} else {
let _e784 = q_5[1u];
phi_6665_ = (_e784 - (0.175f * _e694));
}
let _e788 = phi_6665_;
if _e728 {
let _e793 = q_5[0u];
phi_6668_ = vec2<f32>(((_e788 * 9f) + (_e733 * 0.9f)), ((_e793 * 5.6f) + (_e694 * 3f)));
} else {
if _e723 {
let _e802 = q_5[0u];
phi_6667_ = vec2<f32>(((_e788 * 2.5f) + (_e733 * 1.1f)), ((_e802 * 16f) + (_e694 * 3.7f)));
} else {
if (_e695 == 2i) {
let _e808 = (*rd);
let _e811 = (*rd)[1u];
phi_6666_ = (((_e808.xz / vec2((max(_e811, 0f) + 0.1f))) * vec2<f32>(0.9f, 0.6f)) + vec2((_e733 * 0.01f)));
} else {
let _e820 = u1_;
phi_6666_ = _e820;
}
let _e822 = phi_6666_;
phi_6667_ = _e822;
}
let _e824 = phi_6667_;
phi_6668_ = _e824;
}
let _e826 = phi_6668_;
u1_ = _e826;
if _e728 {
let _e827 = u1_;
phi_6675_ = (_e827 + vec2<f32>(0.35f, 0.2f));
} else {
if _e723 {
let _e833 = q_5[0u];
phi_6674_ = vec2<f32>(((_e788 * 4f) + (_e733 * 1.9f)), ((_e833 * 47f) + (_e788 * 9f)));
} else {
if (_e695 == 2i) {
let _e839 = u1_;
phi_6673_ = ((_e839 * 2.7f) + vec2<f32>(5f, 5f));
} else {
phi_6673_ = (((_e770 * 1.13f) - _e769) + vec2<f32>(17f, (_e733 * 0.111999996f)));
}
let _e843 = phi_6673_;
phi_6674_ = _e843;
}
let _e845 = phi_6674_;
phi_6675_ = _e845;
}
let _e847 = phi_6675_;
let _e848 = u1_;
param_18 = _e848;
let _e849 = itNoise_f((&param_18));
param_19 = _e847;
let _e850 = itNoise_f((&param_19));
let _e851 = (_e849 - _e850);
param_20 = (abs(_e851) * 15f);
let _e854 = itAw_f((&param_20));
param_21 = (abs(((_e849 + _e850) - 1f)) * 15f);
let _e859 = itAw_f((&param_21));
let _e862 = select((_e854 + (0.6f * _e859)), 0.5f, _e723);
let _e863 = q_5;
let _e864 = itLo;
let _e866 = itHi;
let _e871 = max((vec3<f32>(1f, 1f, 1f) - (min((_e863 - _e864), (_e866 - _e863)) * 0.8f)), vec3<f32>(0f, 0f, 0f));
kk = (vec3<f32>(1f, 1f, 1f) - (((_e871 * 0.4f) * _e871) * _e871));
let _e876 = itHor;
let _e877 = itZen;
let _e879 = (*rd)[1u];
param_22 = (max(_e879, 0f) * 1.8181819f);
let _e882 = itRamp_f((&param_22));
let _e885 = itHor;
let _e887 = itSunC;
let _e892 = given.uKind[2i];
let _e893 = itHor;
let _e897 = given.uTexture;
param_23 = ((((_e849 * 0.68f) + (_e850 * 0.32f)) - 0.5f) * 3.5714285f);
let _e906 = itRamp_f((&param_23));
let _e911 = mix(mix(_e876, _e877, vec3(_e882)), mix(((_e885 * 1.15f) + (_e887 * 0.12f)), (_e892 * dot(_e893, vec3<f32>(0.9f, 0.9f, 0.9f))), vec3((0.55f * _e897))), vec3((_e906 * (0.5f + (0.3f * _e897)))));
let _e912 = q_5;
let _e916 = given.uOwn[6i];
let _e917 = max(_e916, 0f);
let _e919 = mix(vec4<f32>(-0.7f, 3.2f, 0.66f, 1.05f), vec4<f32>(-2.1f, 4.9f, 1.3f, 2.1f), vec4(_e917));
let _e920 = _e919.xy;
wb = (abs((fract((((_e912.xy - _e920) * vec2<f32>(1.515f, 1.4286f)) + vec2<f32>(0f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * 0.66f);
let _e930 = given.uOwn[7i];
let _e931 = (_e930 >= 0f);
phi_3337_ = _e931;
if !(_e931) {
let _e933 = q_5[2u];
phi_3337_ = (_e933 < 4.2f);
}
let _e936 = phi_3337_;
phi_6678_ = _e911;
if _e936 {
let _e937 = itDay;
let _e940 = itB;
phi_3377_ = _e940;
if _e940 {
let _e941 = (_e930 == 0f);
phi_3376_ = _e941;
if !(_e941) {
let _e943 = q_5[2u];
let _e944 = (_e943 < 4.2f);
phi_3375_ = _e944;
if _e944 {
let _e945 = q_5[1u];
phi_3375_ = (_e945 > (_e919.y - _e919.w));
}
let _e951 = phi_3375_;
phi_3376_ = _e951;
}
let _e953 = phi_3376_;
phi_3377_ = _e953;
}
let _e955 = phi_3377_;
if _e955 {
let _e957 = wb[0u];
let _e959 = wb[1u];
param_24 = (0.018f - min(_e957, _e959));
let _e962 = itIn_f((&param_24));
phi_6677_ = _e962;
} else {
phi_6677_ = 0f;
}
let _e964 = phi_6677_;
phi_6678_ = mix(_e911, ((vec3<f32>(0.82f, 0.8f, 0.76f) * _e937) * 0.8f), vec3(_e964));
}
let _e968 = phi_6678_;
let _e970 = (_e695 == 2i);
phi_6832_ = _e968;
if ((_e930 < 0f) && _e970) {
let _e972 = (*rd);
let _e973 = (_e972 * 70f);
let _e974 = floor(_e973);
param_25 = _e974;
let _e975 = hash31_f((&param_25));
let _e976 = (*rd);
let _e977 = itB;
let _e982 = length((_e976 - normalize(select(vec3<f32>(-0.12f, 0.36f, 0.93f), vec3<f32>(-0.347f, 0.246f, 0.905f), vec3(_e977)))));
let _e983 = itNight;
param_26 = ((length(((_e973 - _e974) - vec3<f32>(0.5f, 0.5f, 0.5f))) - 0.4f) * -2.857143f);
let _e991 = itRamp_f((&param_26));
let _e999 = (*rd)[1u];
let _e1004 = itHor;
let _e1006 = itNight;
let _e1009 = (*rd);
param_27 = (_e1009.xy * 70f);
let _e1012 = itNoise_f((&param_27));
param_28 = ((_e982 - 0.066f) * -200f);
let _e1018 = itRamp_f((&param_28));
let _e1020 = max(-(_e930), 0f);
let _e1026 = itHor;
param_29 = (_e982 * 5f);
let _e1030 = itAw_f((&param_29));
phi_6832_ = (mix((_e968 + (((vec3<f32>(0.8f, 0.9f, 1f) * ((_e983 * step(0.965f, _e975)) * _e991)) * (0.3f + (0.7f * fract((_e975 * 91f))))) * clamp((_e999 * 8f), 0f, 1f))), (mix((_e1004 * 1.9f), vec3<f32>(1f, 1.05f, 1.1f), vec3(_e1006)) * (0.75f + (0.35f * _e1012))), vec3((_e1018 * clamp((2f * _e1020), 0f, 1f)))) + (((((_e1026 * 0.5f) + vec3<f32>(0.05f, 0.05f, 0.05f)) * _e1030) * _e1020) * 0.6f));
}
let _e1036 = phi_6832_;
if (_e695 == 4i) {
phi_6681_ = vec3<f32>(0.5f, 0.38f, 0.26f);
} else {
if (_e695 == 5i) {
phi_6680_ = vec3<f32>(0.34f, 0.2f, 0.1f);
} else {
if (_e695 == 9i) {
let _e1042 = given.uKind[3i];
let _e1045 = given.uPhrase;
phi_6679_ = mix(vec3<f32>(0.05f, 0.14f, 0.28f), (_e1042 * 0.5f), vec3((0.4f * _e1045)));
} else {
phi_6679_ = vec3<f32>(0.82f, 0.8f, 0.76f);
}
let _e1050 = phi_6679_;
phi_6680_ = _e1050;
}
let _e1052 = phi_6680_;
phi_6681_ = _e1052;
}
let _e1054 = phi_6681_;
let _e1056 = select(1f, 0.55f, (_e695 == 8i));
phi_6800_ = _e1054;
phi_6769_ = _e1056;
if _e717 {
let _e1057 = q_5[2u];
let _e1063 = q_5[2u];
let _e1067 = fract((floor((_e1063 * 6.4516f)) * 0.618f));
let _e1069 = q_5[0u];
let _e1073 = fract(((_e1069 * 0.4f) + (_e1067 * 7.3f)));
let _e1079 = q_5[2u];
let _e1081 = q_5[0u];
param_30 = (_e1081 * 0.7f);
let _e1083 = itTri_f((&param_30));
param_31 = ((_e1079 * 41f) + (0.4f * _e1083));
let _e1086 = itTri_f((&param_31));
param_32 = ((abs((fract((_e1057 * 6.4516f)) - 0.5f)) * 0.155f) - 0.0742f);
let _e1091 = itIn_f((&param_32));
param_33 = (0.0032f - (min(_e1073, (1f - _e1073)) * 2.5f));
let _e1093 = itIn_f((&param_33));
let _e1098 = q_5;
let _e1106 = itPx;
k_1 = clamp((((abs((fract((_e1098.xz * 1.19f)) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.25f, 0.25f)) * 1.4f) * _e1106), vec2<f32>(-1f, -1f), vec2<f32>(1f, 1f));
let _e1111 = given.uOwn[5i];
let _e1112 = itB;
if _e1112 {
phi_6682_ = max(_e1111, 0f);
} else {
phi_6682_ = 0f;
}
let _e1115 = phi_6682_;
let _e1119 = k_1[0u];
let _e1122 = k_1[1u];
let _e1127 = itB;
if _e1127 {
phi_6683_ = (1f - max(-(_e1111), 0f));
} else {
phi_6683_ = max(_e1111, 0f);
}
let _e1133 = phi_6683_;
let _e1135 = mix(((mix(vec3<f32>(0.5f, 0.37f, 0.24f), vec3<f32>(0.66f, 0.52f, 0.36f), vec3(_e1067)) * (0.93f + (0.07f * _e1086))) * (1f - (0.55f * max(_e1091, _e1093)))), mix(mix(vec3<f32>(0.07f, 0.1f, 0.12f), vec3<f32>(0.36f, 0.08f, 0.04f), vec3(_e1115)), vec3<f32>(0.8f, 0.78f, 0.72f), vec3((0.5f + ((0.5f * _e1119) * _e1122)))), vec3(_e1133));
let _e1136 = itB;
phi_6801_ = _e1135;
phi_6684_ = _e1056;
if !(_e1136) {
let _e1138 = q_5[0u];
let _e1140 = q_5[2u];
param_34 = (_e1140 * 0.7f);
let _e1142 = itTri_f((&param_34));
param_35 = ((_e1138 * 4f) + (0.5f * _e1142));
let _e1145 = itTri_f((&param_35));
let _e1153 = q_5;
t = (abs((_e1153.xz - vec2<f32>(0.95f, 0.7f))) - vec2<f32>(0.9f, 0.48f));
let _e1159 = t[0u];
let _e1161 = t[1u];
param_36 = (max(_e1159, _e1161) * 5f);
let _e1164 = itAw_f((&param_36));
phi_6801_ = mix(_e1135, (vec3<f32>(0.8f, 0.69f, 0.5f) * (0.93f + (0.07f * _e1145))), vec3(max(-(_e1111), 0f)));
phi_6684_ = (1f - (0.5f * _e1164));
}
let _e1168 = phi_6801_;
let _e1170 = phi_6684_;
let _e1172 = kk[0u];
let _e1174 = kk[2u];
phi_6800_ = _e1168;
phi_6769_ = (_e1170 * (_e1172 * _e1174));
}
let _e1178 = phi_6800_;
let _e1180 = phi_6769_;
phi_6799_ = _e1178;
phi_6768_ = _e1180;
if (_e712 && !(_e717)) {
let _e1184 = n_1[0u];
if (abs(_e1184) > 0.5f) {
let _e1188 = kk[1u];
let _e1190 = kk[2u];
phi_6688_ = (_e1188 * _e1190);
} else {
let _e1193 = n_1[1u];
if (abs(_e1193) > 0.5f) {
let _e1197 = kk[0u];
let _e1199 = kk[2u];
phi_6687_ = (_e1197 * _e1199);
} else {
let _e1202 = kk[0u];
let _e1204 = kk[1u];
phi_6687_ = (_e1202 * _e1204);
}
let _e1207 = phi_6687_;
phi_6688_ = _e1207;
}
let _e1209 = phi_6688_;
let _e1210 = itWall;
let _e1213 = n_1[1u];
phi_6802_ = mix(vec3<f32>(0.84f, 0.83f, 0.8f), _e1210, vec3<f32>(0.2f, 0.2f, 0.2f));
phi_6770_ = _e1209;
if (_e1213 > -0.5f) {
let _e1215 = itWall;
let _e1216 = q_5[1u];
let _e1218 = itB;
if _e1218 {
phi_6689_ = vec4<f32>(_e919.x, _e919.y, _e919.z, _e919.w);
} else {
phi_6689_ = vec4<f32>(0.65f, 0f, 1.45f, (2.38f + (0.9f * _e917)));
}
let _e1229 = phi_6689_;
let _e1230 = itB;
if _e1230 {
let _e1231 = q_5;
phi_6690_ = _e1231.xy;
} else {
let _e1233 = q_5[1u];
phi_6690_ = vec2<f32>(_e688, _e1233);
}
let _e1236 = phi_6690_;
let _e1241 = (abs((_e1236 - _e1229.xy)) - _e1229.zw);
dd = _e1241;
let _e1242 = itB;
if _e1242 {
let _e1244 = n_1[2u];
phi_6691_ = -(_e1244);
} else {
let _e1246 = n_1[0u];
phi_6691_ = _e1246;
}
let _e1248 = phi_6691_;
phi_6704_ = 1f;
if (_e1248 > 0.5f) {
let _e1251 = dd[0u];
let _e1253 = dd[1u];
phi_6704_ = max(_e1251, _e1253);
}
let _e1256 = phi_6704_;
let _e1257 = (0.9f * _e917);
lf = (abs((_e1241 - vec2<f32>(0.63f, ((-2.38f - _e1257) * 0.5f)))) - vec2<f32>(0.62f, (((2.38f + _e1257) * 0.5f) - 0.03f)));
let _e1268 = n_1[0u];
let _e1270 = itB;
if ((_e1268 > 0.5f) && !(_e1270)) {
let _e1274 = lf[0u];
let _e1276 = lf[1u];
phi_6692_ = max(_e1274, _e1276);
} else {
phi_6692_ = 9f;
}
let _e1279 = phi_6692_;
param_37 = (max(_e1279, 0f) * 14f);
let _e1282 = itAw_f((&param_37));
param_38 = (abs((_e1279 + 0.16f)) * 70f);
let _e1289 = itAw_f((&param_38));
param_39 = (0.2f - _e1216);
let _e1294 = itIn_f((&param_39));
param_40 = -(_e1279);
let _e1296 = itIn_f((&param_40));
param_41 = (0.11f - _e1256);
let _e1299 = itIn_f((&param_41));
let _e1302 = mix(_e1215, vec3<f32>(0.82f, 0.8f, 0.76f), vec3(max(max(_e1294, _e1296), _e1299)));
param_42 = (abs((_e1216 - 0.2f)) * 60f);
let _e1305 = itAw_f((&param_42));
param_43 = (abs((_e1256 - 0.11f)) * 50f);
let _e1311 = itAw_f((&param_43));
let _e1316 = (((_e1209 * (1f - (0.3f * _e1282))) * (1f - (0.35f * _e1289))) * ((1f - (0.35f * _e1305)) - ((0.25f * _e1311) * step(0f, _e1279))));
let _e1317 = (_e930 > 0f);
phi_3959_ = _e1317;
if _e1317 {
let _e1319 = n_1[2u];
phi_3959_ = (_e1319 < -0.5f);
}
let _e1322 = phi_3959_;
let _e1323 = itB;
phi_6713_ = _e1302;
phi_6711_ = _e1316;
if (_e1322 && !(_e1323)) {
let _e1326 = q_5;
param_44 = _e1326;
let _e1327 = itArchAt_f((&param_44));
param_45 = _e1327;
let _e1328 = itArch_f((&param_45));
param_46 = (0.1f - _e1328);
let _e1330 = itIn_f((&param_46));
param_47 = (abs((_e1328 - 0.1f)) * 40f);
let _e1336 = itAw_f((&param_47));
phi_6713_ = mix(_e1302, vec3<f32>(0.82f, 0.8f, 0.76f), vec3(_e1330));
phi_6711_ = (_e1316 * (1f - (0.3f * _e1336)));
}
let _e1341 = phi_6713_;
let _e1343 = phi_6711_;
let _e1345 = n_1[2u];
let _e1347 = itB;
let _e1349 = ((_e1345 < -0.5f) && !(_e1347));
phi_4000_ = _e1349;
if _e1349 {
phi_4000_ = (_e930 == 0f);
}
let _e1352 = phi_4000_;
phi_6803_ = _e1341;
phi_6771_ = _e1343;
if _e1352 {
let _e1353 = q_5;
let _e1355 = (_e1353.xy - vec2<f32>(1.75f, 1.72f));
pq = _e1355;
pd = (abs(_e1355) - vec2<f32>(0.42f, 0.31f));
let _e1359 = pd[0u];
let _e1361 = pd[1u];
let _e1362 = max(_e1359, _e1361);
param_48 = (_e1362 * 25f);
let _e1364 = itAw_f((&param_48));
if (_e1362 > -0.035f) {
phi_6716_ = vec3<f32>(0.34f, 0.24f, 0.15f);
} else {
if (_e1362 > -0.1f) {
phi_6715_ = vec3<f32>(0.78f, 0.75f, 0.66f);
} else {
let _e1373 = pq[1u];
if (_e1373 > -0.03f) {
let _e1375 = pq[1u];
phi_6714_ = (vec3<f32>(0.3f, 0.4f, 0.43f) + vec3(_e1375));
} else {
phi_6714_ = vec3<f32>(0.1f, 0.2f, 0.24f);
}
let _e1379 = phi_6714_;
phi_6715_ = _e1379;
}
let _e1381 = phi_6715_;
phi_6716_ = _e1381;
}
let _e1383 = phi_6716_;
param_49 = -(_e1362);
let _e1385 = itIn_f((&param_49));
phi_6803_ = mix(_e1341, _e1383, vec3(_e1385));
phi_6771_ = (_e1343 * (1f - ((0.3f * _e1364) * step(0f, _e1362))));
}
let _e1389 = phi_6803_;
let _e1391 = phi_6771_;
phi_6802_ = _e1389;
phi_6770_ = _e1391;
}
let _e1393 = phi_6802_;
let _e1395 = phi_6770_;
phi_6799_ = _e1393;
phi_6768_ = _e1395;
}
let _e1397 = phi_6799_;
let _e1399 = phi_6768_;
phi_6798_ = _e1397;
if (_e695 == 3i) {
let _e1401 = q_5;
l = (_e1401.xz - vec2<f32>(0.95f, 0.7f));
let _e1405 = l[0u];
let _e1409 = l[1u];
let _e1412 = length(vec2<f32>((abs(_e1405) - 0.5f), (_e1409 + 0.27f)));
let _e1413 = q_5[1u];
let _e1416 = n_1[1u];
let _e1417 = step(0.5f, _e1416);
let _e1418 = l[0u];
let _e1420 = l[1u];
let _e1423 = l[0u];
param_50 = (_e1423 * 1.1f);
let _e1425 = itTri_f((&param_50));
param_51 = (((_e1418 * 3.7f) + (_e1420 * 4.3f)) + (0.3f * _e1425));
let _e1428 = itTri_f((&param_51));
param_52 = ((_e1413 - 0.75f) * -5f);
let _e1433 = itRamp_f((&param_52));
param_53 = (abs((_e1412 - 0.13f)) * 50f);
let _e1439 = itAw_f((&param_53));
let _e1446 = given.uKind[3i];
param_54 = (0.007f - abs(mix((_e1413 + -0.54999995f), (_e1412 - 0.115f), _e1417)));
let _e1456 = itIn_f((&param_54));
phi_6798_ = mix((vec3<f32>(0.88f, 0.87f, 0.84f) * mix((1f - ((0.1f + (0.12f * _e1428)) * _e1433)), (1f - (0.3f * _e1439)), _e1417)), mix(vec3<f32>(0.3f, 0.42f, 0.55f), (_e1446 * 0.6f), vec3((0.4f * _e1417))), vec3((_e1456 * 0.85f)));
}
let _e1461 = phi_6798_;
phi_6797_ = _e1461;
phi_6766_ = _e1399;
if ((_e916 < 0f) && (_e695 == 14i)) {
let _e1466 = n_1[0u];
let _e1469 = q_5[0u];
let _e1472 = q_5[1u];
param_55 = vec2<f32>(((_e1466 * 2f) + (_e1469 * 0.5f)), (_e1472 * 21f));
let _e1475 = itNoise_f((&param_55));
let _e1477 = n_1[0u];
let _e1479 = q_5[1u];
param_56 = vec2<f32>((_e1477 * 7f), (_e1479 * 47f));
let _e1482 = itNoise_f((&param_56));
let _e1484 = ((_e1475 * 0.65f) + (0.35f * _e1482));
let _e1486 = n_1[2u];
let _e1488 = q_5[2u];
let _e1490 = q_5[1u];
param_57 = vec2<f32>(((_e1486 * 1.5f) + _e1488), (_e1490 * 2.3f));
let _e1493 = itNoise_f((&param_57));
let _e1498 = (_e1484 + (0.35f * _e1493));
param_58 = ((_e1498 - 0.82f) * 8.333333f);
let _e1502 = itRamp_f((&param_58));
let _e1505 = q_5[1u];
let _e1506 = itH;
param_59 = (((_e1505 - _e1506) - 0.9f) * -1.4285715f);
let _e1510 = itRamp_f((&param_59));
let _e1514 = n_1[0u];
param_60 = ((_e1514 - 1f) * -0.625f);
let _e1517 = itRamp_f((&param_60));
phi_6797_ = mix(mix((vec3<f32>(0.84f, 0.82f, 0.77f) * (0.9f + (0.2f * _e1484))), vec3<f32>(0.09f, 0.08f, 0.08f), vec3(_e1502)), vec3<f32>(0.16f, 0.15f, 0.12f), vec3((_e1510 * 0.6f)));
phi_6766_ = (0.55f + (0.45f * _e1517));
}
let _e1521 = phi_6797_;
let _e1523 = phi_6766_;
let _e1525 = (*rd)[0u];
let _e1528 = (*rd)[1u];
let _e1531 = (*rd)[2u];
let _e1535 = vec3<f32>((_e1525 + (_e851 * 0.5f)), abs(_e1528), (_e1531 + ((_e850 - _e849) * 0.4f)));
wr = _e1535;
let _e1536 = q_5;
let _e1539 = q_5[2u];
let _e1543 = wr[2u];
wh = (abs(((_e1536.xy + ((_e1535.xy * (4f - _e1539)) / vec2(max(_e1543, 0.05f)))) - _e920)) - _e919.zw);
let _e1552 = !(_e723);
if _e1552 {
phi_6718_ = 0f;
} else {
if _e728 {
let _e1553 = (*rd)[1u];
param_61 = (1f - abs(_e1553));
let _e1556 = itP_f((&param_61));
phi_6717_ = (0.06f + (0.94f * _e1556));
} else {
phi_6717_ = 0.1f;
}
let _e1560 = phi_6717_;
phi_6718_ = _e1560;
}
let _e1562 = phi_6718_;
if _e728 {
let _e1564 = itDay;
let _e1565 = itWall;
let _e1568 = itHor;
let _e1571 = wh[0u];
let _e1573 = wh[1u];
let _e1574 = max(_e1571, _e1573);
param_62 = ((0.25f - _e1574) * 2f);
let _e1578 = itRamp_f((&param_62));
phi_6719_ = mix(((_e1564 * _e1565) * 0.6f), (_e1568 * 1.5f), vec3(_e1578));
} else {
let _e1581 = itHor;
phi_6719_ = _e1581;
}
let _e1583 = phi_6719_;
phi_6794_ = _e1521;
phi_6763_ = _e1523;
if _e723 {
if (_e694 < 2.5f) {
let _e1587 = given.uBands[1i];
phi_6722_ = _e1587;
} else {
if (_e694 < 4.5f) {
let _e1591 = given.uBands[4i];
phi_6721_ = _e1591;
} else {
if (_e694 < 6.5f) {
let _e1595 = given.uBands[8i];
phi_6720_ = _e1595;
} else {
let _e1598 = given.uBands[12i];
phi_6720_ = _e1598;
}
let _e1600 = phi_6720_;
phi_6721_ = _e1600;
}
let _e1602 = phi_6721_;
phi_6722_ = _e1602;
}
let _e1604 = phi_6722_;
let _e1606 = given.uEnergy;
let _e1610 = clamp((_e1604 * (0.6f + (0.8f * _e1606))), 0f, 1f);
let _e1613 = ((_e849 * 0.75f) + (_e850 * 0.25f));
let _e1616 = given.uOwn[5i];
if _e728 {
if (_e694 > 7.5f) {
phi_6723_ = 0f;
} else {
param_63 = ((0.14000002f - _e788) * -7.6923075f);
let _e1620 = itRamp_f((&param_63));
param_64 = (((_e849 + (0.3f * _e1610)) - 0.3f) * 2.2222223f);
let _e1625 = itRamp_f((&param_64));
phi_6723_ = (_e1620 * _e1625);
}
let _e1628 = phi_6723_;
param_65 = ((_e788 - 0.03f) * -33.333332f);
let _e1631 = itRamp_f((&param_65));
phi_6724_ = (_e1628 + (0.6f * _e1631));
} else {
param_66 = ((0.153f - _e788) * -58.82353f);
let _e1637 = itRamp_f((&param_66));
param_67 = ((_e788 - 0.07f) * -14.285714f);
let _e1640 = itRamp_f((&param_67));
param_68 = (((_e1613 + (0.3f * _e1610)) - 0.4f) * 1.1764706f);
let _e1648 = itRamp_f((&param_68));
phi_6724_ = ((_e1637 + (_e1640 * (0.3f + _e1613))) + (_e1648 * (0.35f + (0.6f * _e1610))));
}
let _e1654 = phi_6724_;
let _e1655 = (_e1616 < 0f);
if _e1655 {
phi_6725_ = -(_e1616);
} else {
let _e1660 = q_5[0u];
let _e1662 = itLo[0u];
param_69 = (0.8f - abs((_e1660 - (0.5f * (_e1662 + 0.6f)))));
let _e1668 = itIn_f((&param_69));
phi_6725_ = (_e1616 * _e1668);
}
let _e1671 = phi_6725_;
if _e728 {
phi_6726_ = vec3<f32>(0.72f, 0.92f, 0.93f);
} else {
param_70 = ((_e1613 - 0.15f) * 1.4285715f);
let _e1676 = itRamp_f((&param_70));
phi_6726_ = mix(vec3<f32>(0.56f, 0.81f, 0.84f), vec3<f32>(0.82f, 0.96f, 0.96f), vec3(_e1676));
}
let _e1680 = phi_6726_;
let _e1688 = given.uOwn[1i];
let _e1697 = kk[0u];
if _e728 {
param_71 = ((0.17000002f - _e788) * -10f);
let _e1700 = itRamp_f((&param_71));
phi_6728_ = (1f - (0.2f * _e1700));
} else {
phi_6728_ = 1f;
}
let _e1704 = phi_6728_;
phi_6794_ = mix((mix(vec3<f32>(0.82f, 0.8f, 0.76f), select(vec3<f32>(0.42f, 0.06f, 0.06f), vec3<f32>(0.2f, 0.12f, 0.07f), vec3(_e1655)), vec3(_e1671)) * _e1680), mix(vec3<f32>(0.94f, 0.97f, 0.96f), (_e892 * 1.1f), vec3((0.4f * _e1610))), vec3((clamp((_e1654 * (1f + (0.6f * _e1688))), 0f, 1f) * 0.9f)));
phi_6763_ = (_e1697 * _e1704);
}
let _e1707 = phi_6794_;
let _e1709 = phi_6763_;
let _e1710 = (_e695 == 13i);
phi_4574_ = _e1710;
if !(_e1710) {
phi_4574_ = (_e718 && _e1552);
}
let _e1714 = phi_4574_;
phi_6792_ = _e1707;
phi_6761_ = _e1709;
if _e1714 {
if _e718 {
let _e1715 = q_5[2u];
phi_6729_ = (_e1715 - 0.5f);
} else {
let _e1718 = q_5[0u];
phi_6729_ = (_e1718 - 0.6f);
}
let _e1721 = phi_6729_;
if _e718 {
let _e1722 = q_5[1u];
phi_6730_ = _e1722;
} else {
let _e1723 = q_5[1u];
phi_6730_ = (_e1723 - 1.575f);
}
let _e1726 = phi_6730_;
param_72 = _e1721;
let _e1727 = itStepH_f((&param_72));
let _e1731 = (((_e1721 * 0.6481481f) - 0.12f) - _e1726);
let _e1732 = itWall;
param_73 = _e1731;
let _e1733 = itIn_f((&param_73));
let _e1735 = mix(vec3<f32>(0.7626f, 0.744f, 0.7068f), _e1732, vec3(_e1733));
param_74 = (abs(_e1731) * 50f);
let _e1738 = itAw_f((&param_74));
phi_6806_ = _e1735;
if _e1710 {
param_75 = ((fract((_e1721 * 3.7037036f)) - 0.12f) * -8.333333f);
let _e1745 = itRamp_f((&param_75));
param_76 = ((0.04f + (0.05f * _e1745)) - (_e1727 - _e1726));
let _e1751 = itIn_f((&param_76));
let _e1754 = q_5;
let _e1760 = (_e1754.xy - vec2<f32>(2.05f, (1.68f + (9f * step(0.05f, _e930)))));
c_6 = _e1760;
k_2 = (_e1760 + vec2<f32>(0.05f, 0f));
let _e1763 = c_6[1u];
param_77 = (0.045f - abs(_e1763));
let _e1766 = itIn_f((&param_77));
let _e1768 = c_6[0u];
param_78 = (0.62f - abs((_e1768 - 0.1f)));
let _e1772 = itIn_f((&param_78));
let _e1777 = k_2[1u];
param_79 = (_e1777 * -5f);
let _e1779 = itRamp_f((&param_79));
let _e1782 = k_2[1u];
param_80 = ((_e1782 - -0.2f) * -1.1111112f);
let _e1785 = itRamp_f((&param_80));
let _e1789 = k_2[0u];
let _e1791 = k_2[1u];
let _e1793 = k_2[1u];
param_81 = ((_e1789 * 4.1f) + ((0.3f * _e1791) * _e1793));
let _e1796 = itTri_f((&param_81));
let _e1797 = k_2[0u];
let _e1800 = k_2[1u];
let _e1802 = k_2[1u];
let _e1807 = min((((0.03f + (0.17f * _e1779)) + (0.09f * _e1785)) - abs(_e1797)), min((0.01f - _e1800), ((_e1802 + 1.05f) + (0.03f * _e1796))));
param_82 = (max(-(_e1807), 0f) * 22f);
let _e1811 = itAw_f((&param_82));
let _e1813 = k_2[1u];
let _e1816 = k_2[1u];
param_83 = _e1807;
let _e1824 = itIn_f((&param_83));
phi_6806_ = mix((mix(mix(_e1735, mix(vec3<f32>(0.58f, 0.84f, 0.86f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3(_e1745)), vec3(_e1751)), vec3<f32>(0.34f, 0.22f, 0.13f), vec3((_e1766 * _e1772))) * (1f - (((0.3f * _e1811) * step(_e1813, 0f)) * step(-1.1f, _e1816)))), (vec3<f32>(0.1f, 0.13f, 0.17f) * (0.9f + (0.4f * _e1796))), vec3(_e1824));
}
let _e1828 = phi_6806_;
phi_6792_ = _e1828;
phi_6761_ = (1f - (0.3f * _e1738));
}
let _e1830 = phi_6792_;
let _e1832 = phi_6761_;
let _e1833 = itFrom;
let _e1834 = q_5;
v = (_e1833 - _e1834);
let _e1836 = (_e916 > 0f);
if _e1836 {
let _e1837 = q_5[2u];
param_84 = _e1837;
let _e1838 = itRow_f((&param_84));
let _e1840 = v[2u];
v[2u] = (_e1840 + _e1838);
}
let _e1842 = v;
let _e1843 = dot(_e1842, _e1842);
let _e1849 = max((((dot(_e674, _e1842) * inverseSqrt(_e1843)) * 0.74f) + 0.26f), 0f);
let _e1850 = itDay;
let _e1852 = n_1[1u];
let _e1854 = n_1[1u];
let _e1857 = itB;
let _e1864 = itB;
let _e1867 = n_1[2u];
let _e1873 = itSunC;
let _e1876 = n_1[0u];
let _e1880 = ((_e1850 * (((0.15f + ((0.09f * _e1852) * _e1854)) + ((select(4.5f, 6f, _e1857) * _e1849) / (1f + (0.34f * _e1843)))) + (select(0f, 0.4f, _e1864) * max(-(_e1867), 0f)))) + ((_e1873 * 0.085f) * (1f + (0.3f * _e1876))));
phi_6731_ = _e1880;
if (_e930 != 0f) {
let _e1882 = itDay;
let _e1885 = n_1[1u];
let _e1891 = n_1[1u];
let _e1894 = n_1[2u];
phi_6731_ = (_e1880 + (_e1882 * ((max(-(_e930), 0f) * (0.35f + (0.4f * _e1885))) + ((max(_e930, 0f) * 0.3f) * max((((_e1891 * 0.5f) + 0.6f) - (_e1894 * 0.2f)), 0f)))));
}
let _e1903 = phi_6731_;
let _e1904 = itB;
phi_6741_ = _e1903;
if (_e1836 && _e1904) {
let _e1906 = itDay;
phi_6741_ = (_e1903 + (((_e1906 * 0.5f) * _e917) * (0.5f + _e1849)));
}
let _e1913 = phi_6741_;
let _e1914 = q_5;
param_85 = _e1914;
let _e1915 = itSunIn_f((&param_85));
if (_e695 != 8i) {
let _e1917 = itSun;
phi_6732_ = max(dot(_e674, _e1917), 0f);
} else {
phi_6732_ = 0f;
}
let _e1921 = phi_6732_;
let _e1922 = (_e1915 * _e1921);
phi_6747_ = 0f;
if !(_e731) {
let _e1924 = itB;
if _e1924 {
let _e1925 = q_5[1u];
let _e1926 = itH;
param_86 = (0.6f * (_e1925 - _e1926));
let _e1929 = itAw_f((&param_86));
phi_6733_ = (0.28f * _e1929);
} else {
let _e1931 = itUpSun;
let _e1932 = dot(_e674, vec3<f32>(_e676, -(_e678), _e681));
phi_6733_ = ((_e1931 * max((0.6f + (0.5f * _e1932)), 0f)) * step(-0.1f, _e1932));
}
let _e1940 = phi_6733_;
phi_6747_ = _e1940;
}
let _e1942 = phi_6747_;
let _e1943 = itB;
phi_6736_ = _e1922;
if _e1943 {
let _e1945 = q_5[0u];
let _e1946 = (_e1945 - 0.6f);
phi_6737_ = _e1922;
if ((_e1946 * 1.06f) > 0.001f) {
let _e1949 = q_5[2u];
let _e1953 = q_5[1u];
param_87 = vec2<f32>((_e1949 - (_e1946 * 1.600176f)), (_e1953 + (_e1946 * 1.0401143f)));
let _e1958 = itBan_f((&param_87));
phi_6737_ = (_e1922 * (1f - (0.85f * _e1958)));
}
let _e1963 = phi_6737_;
phi_6736_ = _e1963;
}
let _e1965 = phi_6736_;
phi_6750_ = _e1913;
phi_6744_ = _e1965;
if _e731 {
phi_6750_ = (_e1913 * (0.84f + (0.24f * _e862)));
phi_6744_ = (_e1965 * (0.4f + (0.95f * _e862)));
}
let _e1973 = phi_6750_;
let _e1975 = phi_6744_;
let _e1976 = itSunC;
let _e1978 = itSunC;
let _e1982 = given.uKind[1i];
let _e1985 = given.uPad;
let _e1988 = given.uEnergy;
let _e1995 = (_e1973 + ((_e1976 * _e1975) + ((((_e1978 * 0.15f) + (((_e1982 * 1.5f) * _e1985) * (0.4f + _e1988))) * _e1942) * _e862)));
let _e1996 = itGlobe;
let _e1997 = q_5;
lv = (_e1996 - _e1997);
if _e1836 {
let _e1999 = q_5[2u];
param_88 = _e1999;
let _e2000 = itRow_f((&param_88));
let _e2002 = lv[2u];
lv[2u] = (_e2002 + _e2000);
}
let _e2004 = lv;
let _e2005 = dot(_e2004, _e2004);
phi_6779_ = _e1995;
if (_e695 != 6i) {
let _e2009 = given.uKind[3i];
let _e2012 = given.uPhrase;
let _e2016 = itNight;
let _e2022 = lv;
phi_6779_ = (_e1995 + (((mix(vec3<f32>(1.5f, 0.85f, 0.38f), (_e2009 * 1.5f), vec3((0.5f * _e2012))) * ((1.3f * _e2016) + ((0.35f * _e2012) * _e1988))) * max(((dot(_e674, _e2022) * inverseSqrt(_e2005)) + 0.15f), 0f)) / vec3((0.3f + _e2005))));
}
let _e2034 = phi_6779_;
let _e2035 = (_e2034 * _e1832);
let _e2036 = (*full);
phi_6810_ = _e2035;
if (_e731 && _e2036) {
let _e2039 = q_5[0u];
let _e2041 = itLo[0u];
let _e2044 = itHi[0u];
let _e2045 = itLo[0u];
let _e2048 = q_5[2u];
param_89 = vec2<f32>(((_e2039 - _e2041) / (_e2044 - _e2045)), ((2f - _e2048) * 0.2f));
let _e2052 = piece_f((&param_89));
phi_6810_ = (_e2035 + ((_e2052.xyz * (0.6f + (1.4f * _e1988))) * (0.25f + (0.55f * _e862))));
}
let _e2062 = phi_6810_;
if (_e695 == 6i) {
let _e2064 = n_1[1u];
let _e2066 = n_1[1u];
let _e2071 = given.uKind[3i];
let _e2074 = given.uPhrase;
let _e2079 = itNight;
let _e2082 = given.uKeys;
let _e2086 = given.uMic;
phi_6780_ = ((mix(vec3<f32>(1.5f, 0.95f, 0.45f), (_e2071 * 1.5f), vec3((0.55f * _e2074))) * (0.55f + ((0.45f * _e2064) * _e2066))) * ((1.5f * _e2079) + ((0.5f * ((_e2074 + (0.6f * _e2082)) + (0.6f * _e2086))) * (0.5f + _e1988))));
} else {
phi_6780_ = vec3<f32>(0f, 0f, 0f);
}
let _e2095 = phi_6780_;
if _e970 {
phi_6867_ = _e1036;
} else {
phi_6867_ = mix(((_e1830 * _e2062) + _e2095), _e1583, vec3(_e1562));
}
let _e2101 = phi_6867_;
return _e2101;
}
fn itBall_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, r_1: ptr<function, vec2<f32>>, id: ptr<function, i32>) {
var phi_6582_: vec3<f32>;
let _e577 = (*r_1);
let _e579 = (vec3<f32>(1f, 1f, 1f) / _e577.xyx);
let _e580 = (*ro_1);
let _e581 = (*c_7);
let _e583 = ((_e580 - _e581) * _e579);
let _e584 = (*rd_1);
let _e585 = (_e584 * _e579);
let _e586 = dot(_e585, _e585);
let _e587 = dot(_e583, _e585);
let _e592 = ((_e587 * _e587) - (_e586 * (dot(_e583, _e583) - 1f)));
let _e597 = ((-(_e587) - sqrt(max(_e592, 0f))) / _e586);
let _e601 = itT;
let _e603 = (((_e592 > 0f) && (_e597 > 0.001f)) && (_e597 < _e601));
let _e604 = itT;
itT = select(_e604, _e597, _e603);
let _e606 = (*id);
let _e607 = itId;
itId = select(_e607, _e606, _e603);
if _e603 {
phi_6582_ = normalize(((_e583 + (_e585 * _e597)) * _e579));
} else {
let _e613 = itN;
phi_6582_ = _e613;
}
let _e615 = phi_6582_;
itN = _e615;
return;
}
fn itBox_f(o: ptr<function, vec3<f32>>, iv: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>, h_1: ptr<function, vec3<f32>>, id_1: ptr<function, i32>) {
var u_2: vec3<f32>;
var v_1: vec3<f32>;
var phi_6581_: vec3<f32>;
let _e579 = (*c_8);
let _e580 = (*o);
let _e582 = (*iv);
let _e583 = ((_e579 - _e580) * _e582);
let _e584 = (*iv);
let _e586 = (*h_1);
let _e587 = (abs(_e584) * _e586);
u_2 = (_e583 - _e587);
v_1 = (_e583 + _e587);
let _e591 = u_2[0u];
let _e593 = u_2[1u];
let _e595 = u_2[2u];
let _e597 = max(_e591, max(_e593, _e595));
let _e599 = v_1[0u];
let _e601 = v_1[1u];
let _e603 = v_1[2u];
let _e609 = itT;
let _e611 = (((_e597 < min(_e599, min(_e601, _e603))) && (_e597 > 0.001f)) && (_e597 < _e609));
let _e612 = itT;
itT = select(_e612, _e597, _e611);
let _e614 = (*id_1);
let _e615 = itId;
itId = select(_e615, _e614, _e611);
if _e611 {
let _e617 = (*iv);
let _e620 = u_2[0u];
let _e623 = u_2[1u];
let _e626 = u_2[2u];
phi_6581_ = (-(sign(_e617)) * vec3<f32>(select(0f, 1f, (_e597 == _e620)), select(0f, 1f, (_e597 == _e623)), select(0f, 1f, (_e597 == _e626))));
} else {
let _e631 = itN;
phi_6581_ = _e631;
}
let _e633 = phi_6581_;
itN = _e633;
return;
}
fn itNear_f(o_1: ptr<function, vec3<f32>>, iv_1: ptr<function, vec3<f32>>, c_9: ptr<function, vec3<f32>>, h_2: ptr<function, vec3<f32>>) -> bool {
var u_3: vec3<f32>;
var v_2: vec3<f32>;
let _e578 = (*c_9);
let _e579 = (*o_1);
let _e581 = (*iv_1);
let _e582 = ((_e578 - _e579) * _e581);
let _e583 = (*iv_1);
let _e585 = (*h_2);
let _e586 = (abs(_e583) * _e585);
u_3 = (_e582 - _e586);
v_2 = (_e582 + _e586);
let _e590 = u_3[0u];
let _e592 = u_3[1u];
let _e594 = u_3[2u];
let _e596 = max(_e590, max(_e592, _e594));
let _e598 = v_2[0u];
let _e600 = v_2[1u];
let _e602 = v_2[2u];
let _e604 = min(_e598, min(_e600, _e602));
let _e608 = itT;
return (((_e596 < _e604) && (_e604 > 0f)) && (_e596 < _e608));
}
fn itTrace_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) {
var sg: vec3<f32>;
var m: vec3<f32>;
var param_90: vec3<f32>;
var q_6: vec3<f32>;
var w: vec2<f32>;
var a_1: vec3<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec3<f32>;
var u_4: vec2<f32>;
var param_95: vec3<f32>;
var w2_: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var k_3: vec4<f32>;
var o_2: vec3<f32>;
var d_2: vec3<f32>;
var iv_2: vec3<f32>;
var param_103: vec3<f32>;
var z_2: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var c_10: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: i32;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var param_117: i32;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var param_122: i32;
var m2_: vec2<f32>;
var phi_6583_: vec3<f32>;
var phi_6584_: vec3<f32>;
var phi_1339_: bool;
var phi_1352_: bool;
var phi_1366_: bool;
var phi_1375_: bool;
var phi_1393_: bool;
var phi_6585_: f32;
var phi_1468_: bool;
var phi_1477_: bool;
var phi_1478_: bool;
var phi_6586_: i32;
var phi_6587_: i32;
var phi_6588_: f32;
var phi_6589_: f32;
var phi_6590_: vec3<f32>;
var phi_6591_: vec3<f32>;
var phi_6592_: vec3<f32>;
var phi_6593_: bool;
var phi_1579_: bool;
var phi_1601_: bool;
var phi_6594_: bool;
var phi_1603_: bool;
var phi_1642_: bool;
var phi_6595_: vec3<f32>;
var phi_6596_: f32;
var phi_6597_: i32;
var phi_1709_: bool;
var phi_6598_: i32;
var phi_6605_: vec4<f32>;
var phi_6606_: vec4<f32>;
var phi_1870_: bool;
var phi_6607_: f32;
var phi_6608_: i32;
var phi_6609_: i32;
var phi_6610_: i32;
var phi_6611_: i32;
var phi_6623_: vec3<f32>;
var phi_6624_: vec3<f32>;
var phi_6622_: vec3<f32>;
var phi_6625_: vec3<f32>;
var phi_6626_: vec3<f32>;
var phi_6627_: vec3<f32>;
var phi_6628_: vec3<f32>;
var phi_6629_: vec3<f32>;
var phi_6630_: vec3<f32>;
var phi_6631_: i32;
var phi_6632_: i32;
var phi_6612_: vec2<f32>;
var phi_2198_: bool;
var phi_2205_: bool;
var phi_6599_: vec3<f32>;
var phi_6600_: i32;
var phi_6601_: i32;
var phi_6602_: vec2<f32>;
let _e623 = (*rd_2);
let _e624 = step(vec3<f32>(0f, 0f, 0f), _e623);
sg = _e624;
let _e625 = itLo;
let _e626 = itHi;
let _e628 = (*ro_2);
let _e630 = (*rd_2);
param_90 = _e630;
let _e631 = itInv_f((&param_90));
m = ((mix(_e625, _e626, _e624) - _e628) * _e631);
let _e634 = m[0u];
let _e636 = m[1u];
let _e638 = m[2u];
itT = min(_e634, min(_e636, _e638));
itId = 1i;
let _e641 = itT;
let _e642 = m[2u];
if (_e641 == _e642) {
let _e645 = sg[2u];
phi_6584_ = vec3<f32>(0f, 0f, (1f - (2f * _e645)));
} else {
let _e649 = itT;
let _e650 = m[0u];
if (_e649 == _e650) {
let _e653 = sg[0u];
phi_6583_ = vec3<f32>((1f - (2f * _e653)), 0f, 0f);
} else {
let _e658 = sg[1u];
phi_6583_ = vec3<f32>(0f, (1f - (2f * _e658)), 0f);
}
let _e663 = phi_6583_;
phi_6584_ = _e663;
}
let _e665 = phi_6584_;
itN = _e665;
let _e666 = (*ro_2);
let _e667 = (*rd_2);
let _e668 = itT;
let _e670 = (_e666 + (_e667 * _e668));
q_6 = _e670;
let _e674 = given.uOwn[6i];
let _e675 = max(_e674, 0f);
let _e677 = mix(vec4<f32>(-0.7f, 3.2f, 0.66f, 1.05f), vec4<f32>(-2.1f, 4.9f, 1.3f, 2.1f), vec4(_e675));
w = (abs((_e670.xy - _e677.xy)) - _e677.zw);
let _e684 = (*ro_2)[2u];
let _e687 = (*rd_2)[2u];
let _e689 = ((2.66f - _e684) / max(_e687, 0.00001f));
let _e690 = (*ro_2);
let _e691 = (*rd_2);
a_1 = (_e690 + (_e691 * _e689));
let _e695 = q_6[2u];
param_91 = _e695;
let _e696 = itWrap_f((&param_91));
let _e697 = itB;
phi_1339_ = _e697;
if _e697 {
let _e698 = (*rd_2)[2u];
phi_1339_ = (_e698 > 0f);
}
let _e701 = phi_1339_;
let _e704 = itT;
let _e706 = ((_e701 && (_e689 > 0f)) && (_e689 < _e704));
phi_1352_ = _e706;
if _e706 {
let _e708 = a_1[0u];
phi_1352_ = (_e708 > 0.6f);
}
let _e711 = phi_1352_;
phi_1366_ = _e711;
if _e711 {
let _e713 = a_1[1u];
let _e715 = a_1[0u];
param_92 = (_e715 - 0.6f);
let _e717 = itStepH_f((&param_92));
phi_1366_ = (_e713 < (_e717 + 1.615f));
}
let _e722 = phi_1366_;
let _e723 = itB;
let _e724 = !(_e723);
phi_1375_ = _e724;
if _e724 {
let _e726 = itN[0u];
phi_1375_ = (_e726 > 0.5f);
}
let _e729 = phi_1375_;
let _e733 = ((_e729 && (_e696 > -0.8f)) && (_e696 < 2.1f));
phi_1393_ = _e733;
if _e733 {
let _e735 = q_6[1u];
phi_1393_ = (_e735 < (2.38f + (0.9f * _e675)));
}
let _e740 = phi_1393_;
let _e742 = (*rd_2)[0u];
let _e746 = (*rd_2)[2u];
let _e750 = (*rd_2)[2u];
let _e752 = sg[2u];
let _e756 = ((select(-0.8f, 2.1f, (_e746 > 0f)) - _e696) / (_e750 + ((_e752 - 0.5f) * 0.002f)));
let _e758 = (*rd_2)[1u];
if (_e758 > 0f) {
let _e763 = q_6[1u];
let _e765 = (*rd_2)[1u];
phi_6585_ = (((2.38f + (0.9f * _e675)) - _e763) / max(_e765, 0.001f));
} else {
phi_6585_ = 9f;
}
let _e769 = phi_6585_;
let _e770 = min(_e756, _e769);
let _e772 = (_e740 && (_e770 < (0.22f / max(-(_e742), 0.001f))));
if _e722 {
phi_6587_ = 13i;
} else {
if _e772 {
phi_6586_ = 8i;
} else {
phi_1478_ = _e740;
if !(_e740) {
let _e774 = itB;
phi_1468_ = _e774;
if _e774 {
let _e776 = itN[2u];
phi_1468_ = (_e776 < -0.5f);
}
let _e779 = phi_1468_;
phi_1477_ = _e779;
if _e779 {
let _e781 = w[0u];
let _e783 = w[1u];
phi_1477_ = (max(_e781, _e783) < 0f);
}
let _e787 = phi_1477_;
phi_1478_ = _e787;
}
let _e789 = phi_1478_;
phi_6586_ = select(1i, 2i, _e789);
}
let _e792 = phi_6586_;
phi_6587_ = _e792;
}
let _e794 = phi_6587_;
itId = _e794;
if _e722 {
phi_6589_ = _e689;
} else {
if _e772 {
let _e795 = itT;
phi_6588_ = (_e795 + _e770);
} else {
let _e797 = itT;
phi_6588_ = _e797;
}
let _e799 = phi_6588_;
phi_6589_ = _e799;
}
let _e801 = phi_6589_;
itT = _e801;
if _e722 {
phi_6592_ = vec3<f32>(0f, 0f, -1f);
} else {
if _e772 {
if (_e756 < _e769) {
let _e803 = (*rd_2)[2u];
phi_6590_ = vec3<f32>(0f, 0f, -(sign(_e803)));
} else {
phi_6590_ = vec3<f32>(0f, -1f, 0f);
}
let _e808 = phi_6590_;
phi_6591_ = _e808;
} else {
let _e809 = itN;
phi_6591_ = _e809;
}
let _e811 = phi_6591_;
phi_6592_ = _e811;
}
let _e813 = phi_6592_;
itN = _e813;
let _e816 = given.uOwn[7i];
let _e818 = itId;
let _e820 = ((_e816 < 0f) && (_e818 != 13i));
phi_1579_ = _e820;
if _e820 {
let _e822 = itN[1u];
let _e824 = itId;
if ((_e822 < -0.5f) && (_e824 == 1i)) {
let _e827 = _e670.xz;
let _e831 = max(-(_e816), 0f);
param_93 = (_e827 * 2f);
let _e835 = itNoise_f((&param_93));
phi_6593_ = (length((_e827 - vec2<f32>(0.3f, 1f))) < (((48f * _e831) * _e831) * (0.8f + (0.4f * _e835))));
} else {
let _e841 = q_6[1u];
param_94 = _e670;
let _e842 = itCut_f((&param_94));
phi_6593_ = (_e841 > _e842);
}
let _e845 = phi_6593_;
phi_1579_ = _e845;
}
let _e847 = phi_1579_;
if _e847 {
itId = 2i;
itT = 60f;
}
let _e848 = (_e816 > 0f);
phi_1603_ = _e848;
if _e848 {
let _e849 = itB;
if _e849 {
phi_6594_ = _e722;
} else {
let _e850 = itId;
let _e851 = (_e850 == 1i);
phi_1601_ = _e851;
if _e851 {
let _e853 = itN[2u];
phi_1601_ = (_e853 < -0.5f);
}
let _e856 = phi_1601_;
phi_6594_ = _e856;
}
let _e858 = phi_6594_;
phi_1603_ = _e858;
}
let _e860 = phi_1603_;
if _e860 {
let _e861 = (*ro_2);
let _e862 = (*rd_2);
let _e863 = itT;
let _e865 = (_e861 + (_e862 * _e863));
let _e866 = (*rd_2);
let _e867 = (*rd_2)[2u];
param_95 = _e865;
let _e872 = itArchAt_f((&param_95));
u_4 = _e872;
let _e875 = (_e872 + ((_e865 + (_e866 * (0.24f / max(_e867, 0.05f)))) - _e865).xy);
w2_ = _e875;
param_96 = _e872;
let _e876 = itArch_f((&param_96));
let _e877 = (_e876 < 0f);
phi_1642_ = _e877;
if _e877 {
let _e879 = u_4[1u];
phi_1642_ = (_e879 > -9f);
}
let _e882 = phi_1642_;
if _e882 {
param_97 = _e875;
let _e883 = itArch_f((&param_97));
let _e884 = (_e883 < 0f);
itId = select(8i, 2i, _e884);
if _e884 {
let _e886 = itN;
phi_6595_ = _e886;
} else {
let _e888 = w2_[0u];
let _e891 = w2_[1u];
phi_6595_ = normalize(vec3<f32>(-(_e888), -(max(_e891, 0f)), -0.3f));
}
let _e897 = phi_6595_;
itN = _e897;
if _e884 {
phi_6596_ = 60f;
} else {
let _e898 = itT;
phi_6596_ = (_e898 + 0.1f);
}
let _e901 = phi_6596_;
itT = _e901;
}
}
let _e902 = itB;
if _e902 {
phi_6597_ = 1i;
} else {
phi_6597_ = select(4i, 0i, (_e674 < -0.9f));
}
let _e906 = phi_6597_;
let _e907 = itB;
phi_1709_ = _e907;
if !(_e907) {
let _e909 = (*rd_2);
param_98 = _e909;
let _e910 = itInv_f((&param_98));
let _e911 = (*ro_2);
param_99 = _e911;
param_100 = _e910;
param_101 = vec3<f32>(0.85f, 0.55f, 0.34f);
param_102 = vec3<f32>(1.75f, 0.56f, 1.12f);
let _e912 = itNear_f((&param_99), (&param_100), (&param_101), (&param_102));
phi_1709_ = _e912;
}
let _e914 = phi_1709_;
phi_6598_ = select(3i, 0i, _e914);
loop {
let _e917 = phi_6598_;
if (_e917 < _e906) {
let _e919 = (_e917 > 0i);
if !(_e919) {
phi_6606_ = vec4<f32>(0f, 0f, 0f, 1f);
} else {
if (_e917 == 1i) {
phi_6605_ = vec4<f32>(-0.52f, 0.62f, -0.9927f, 0.1205f);
} else {
phi_6605_ = select(vec4<f32>(2.2f, 0.1f, 0.8085f, -0.5885f), vec4<f32>(0.62f, -0.42f, 0.2182f, 0.9759f), vec4((_e917 == 2i)));
}
let _e926 = phi_6605_;
phi_6606_ = _e926;
}
let _e928 = phi_6606_;
k_3 = _e928;
let _e930 = k_3[3u];
let _e932 = k_3[2u];
let _e933 = k_3[2u];
let _e935 = k_3[3u];
let _e938 = mat2x2<f32>(vec2<f32>(_e930, _e932), vec2<f32>(-(_e933), _e935));
let _e939 = (*ro_2);
o_2 = _e939;
let _e940 = (*rd_2);
d_2 = _e940;
let _e944 = (_e938 * (_e939.xz - _e928.xy));
o_2[0u] = _e944.x;
o_2[2u] = _e944.y;
let _e950 = (_e938 * _e940.xz);
d_2[0u] = _e950.x;
d_2[2u] = _e950.y;
let _e955 = d_2;
param_103 = _e955;
let _e956 = itInv_f((&param_103));
iv_2 = _e956;
let _e957 = itT;
let _e959 = (*ro_2)[1u];
let _e960 = (*ro_2)[2u];
let _e963 = (_e959 - (0.6481481f * (_e960 - 0.5f)));
let _e964 = (*rd_2)[1u];
let _e965 = (*rd_2)[2u];
let _e967 = (_e964 - (0.6481481f * _e965));
let _e969 = (*ro_2)[0u];
let _e972 = iv_2[0u];
let _e973 = ((0.6f - _e969) * _e972);
let _e978 = (1f / (_e967 + ((step(0f, _e967) - 0.5f) * 0.001f)));
let _e979 = (*ro_2)[2u];
let _e981 = (*rd_2)[2u];
z_2 = (vec3((_e979 - 0.5f)) + (clamp(vec3<f32>(((0.175f - _e963) * _e978), (-(_e963) * _e978), _e973), vec3<f32>(0f, 0f, 0f), vec3<f32>(50f, 50f, 50f)) * _e981));
let _e991 = (_e973 < 0f);
phi_1870_ = _e991;
if !(_e991) {
let _e993 = (*ro_2)[1u];
let _e994 = (*rd_2)[1u];
let _e998 = z_2[2u];
phi_1870_ = ((_e993 + (_e994 * _e973)) > ((0.6481481f * _e998) + 0.175f));
}
let _e1003 = phi_1870_;
if _e1003 {
let _e1005 = z_2[0u];
phi_6607_ = _e1005;
} else {
let _e1007 = z_2[2u];
phi_6607_ = _e1007;
}
let _e1009 = phi_6607_;
z_2[2u] = _e1009;
let _e1011 = z_2;
z_2 = clamp(floor((_e1011 * 3.7037036f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(8f, 8f, 8f));
let _e1015 = select(5i, 7i, _e919);
let _e1016 = itB;
if _e1016 {
let _e1018 = z_2[0u];
let _e1020 = z_2[1u];
let _e1021 = z_2[2u];
phi_6608_ = (i32(max(_e1018, max(_e1020, _e1021))) + 1i);
} else {
phi_6608_ = _e1015;
}
let _e1027 = phi_6608_;
let _e1028 = itB;
if _e1028 {
let _e1030 = z_2[0u];
let _e1032 = z_2[1u];
let _e1033 = z_2[2u];
phi_6610_ = i32(min(_e1030, min(_e1032, _e1033)));
} else {
let _e1037 = vec3(_e919);
let _e1040 = o_2;
param_104 = _e1040;
param_105 = _e956;
param_106 = select(vec3<f32>(0.95f, 0.39f, 0.7f), vec3<f32>(0f, 0.48f, 0f), _e1037);
param_107 = select(vec3<f32>(0.95f, 0.39f, 0.53f), vec3<f32>(0.22f, 0.49f, 0.24f), _e1037);
let _e1041 = itNear_f((&param_104), (&param_105), (&param_106), (&param_107));
if _e1041 {
phi_6609_ = 0i;
} else {
phi_6609_ = (_e1015 - 1i);
}
let _e1044 = phi_6609_;
phi_6610_ = _e1044;
}
let _e1046 = phi_6610_;
phi_6611_ = _e1046;
loop {
let _e1048 = phi_6611_;
if (_e1048 < _e1027) {
let _e1050 = f32(_e1048);
let _e1053 = select(-1f, 1f, ((_e1048 & 1i) == 0i));
let _e1054 = (_e1050 + 1f);
let _e1056 = (_e1054 * 0.0875f);
let _e1057 = (_e1050 * 0.27f);
let _e1059 = (_e1048 == 0i);
let _e1060 = (_e1048 > 4i);
let _e1061 = (_e1048 < 3i);
let _e1062 = itB;
if _e1062 {
let _e1064 = itLo[0u];
phi_6626_ = vec3<f32>((0.5f * (_e1064 + 0.6f)), _e1056, (0.5f * (_e1057 + 4.5f)));
} else {
if _e919 {
if _e1059 {
phi_6624_ = vec3<f32>(0f, 0.455f, 0f);
} else {
if _e1060 {
phi_6623_ = vec3<f32>(0f, (0.775f + (0.105f * _e1053)), -0.2f);
} else {
phi_6623_ = vec3<f32>((0.185f * _e1053), select(0.22f, 0.48f, _e1061), select(0.185f, -0.2f, _e1061));
}
let _e1078 = phi_6623_;
phi_6624_ = _e1078;
}
let _e1080 = phi_6624_;
phi_6625_ = _e1080;
} else {
if _e1059 {
phi_6622_ = vec3<f32>(0.95f, 0.65f, 0.7f);
} else {
phi_6622_ = (vec3<f32>(0.95f, 0.65f, 0.7f) + vec3<f32>((0.82f * _e1053), -0.38f, select(0.41f, -0.41f, _e1061)));
}
let _e1086 = phi_6622_;
phi_6625_ = _e1086;
}
let _e1088 = phi_6625_;
phi_6626_ = _e1088;
}
let _e1090 = phi_6626_;
c_10 = _e1090;
let _e1091 = itB;
if _e1091 {
let _e1093 = itLo[0u];
phi_6630_ = vec3<f32>((0.5f * (0.6f - _e1093)), _e1056, (0.5f * (3.5f - _e1057)));
} else {
if _e919 {
if _e1059 {
phi_6628_ = vec3<f32>(0.21f, 0.018f, 0.21f);
} else {
if _e1060 {
phi_6627_ = vec3<f32>(0.18f, 0.04f, 0.01f);
} else {
let _e1100 = c_10[1u];
phi_6627_ = vec3<f32>(0.018f, _e1100, 0.018f);
}
let _e1103 = phi_6627_;
phi_6628_ = _e1103;
}
let _e1105 = phi_6628_;
phi_6629_ = _e1105;
} else {
phi_6629_ = select(vec3<f32>(0.035f, 0.27f, 0.035f), vec3<f32>(0.95f, 0.13f, 0.53f), vec3(_e1059));
}
let _e1109 = phi_6629_;
phi_6630_ = _e1109;
}
let _e1111 = phi_6630_;
let _e1113 = itB;
if ((_e674 < 0f) && !(_e1113)) {
let _e1120 = c_10[1u];
c_10[1u] = (_e1120 - (1.4f * max(-(_e674), 0f)));
}
let _e1122 = itB;
if _e1122 {
phi_6632_ = 11i;
} else {
if _e919 {
phi_6631_ = 5i;
} else {
phi_6631_ = select(4i, 3i, _e1059);
}
let _e1125 = phi_6631_;
phi_6632_ = _e1125;
}
let _e1127 = phi_6632_;
let _e1128 = o_2;
param_108 = _e1128;
param_109 = _e956;
let _e1129 = c_10;
param_110 = _e1129;
param_111 = _e1111;
param_112 = _e1127;
itBox_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
continue;
} else {
break;
}
continuing {
phi_6611_ = (_e1048 + 1i);
}
}
let _e1131 = itT;
if (_e1131 < _e957) {
let _e1133 = itN;
phi_6612_ = (_e1133.xz * _e938);
} else {
let _e1136 = itN;
phi_6612_ = _e1136.xz;
}
let _e1139 = phi_6612_;
itN[0u] = _e1139.x;
itN[2u] = _e1139.y;
continue;
} else {
break;
}
continuing {
phi_6598_ = (_e917 + 1i);
}
}
let _e1146 = itGlobe[2u];
let _e1147 = (*ro_2)[2u];
let _e1149 = (*rd_2)[2u];
let _e1150 = sg[2u];
let _e1155 = itB;
let _e1156 = !(_e1155);
phi_2198_ = _e1156;
if _e1156 {
let _e1158 = (*ro_2)[1u];
let _e1159 = (*rd_2)[1u];
phi_2198_ = ((_e1158 + (_e1159 * ((_e1146 - _e1147) / (_e1149 + ((_e1150 - 0.5f) * 0.001f))))) < 1.45f);
}
let _e1164 = phi_2198_;
phi_2205_ = _e1164;
if _e1164 {
phi_2205_ = (_e816 > -0.1f);
}
let _e1167 = phi_2205_;
if _e1167 {
phi_6599_ = vec3<f32>(1.05f, (0.97f - (1.4f * max(-(_e674), 0f))), 0.75f);
} else {
let _e1173 = itGlobe;
phi_6599_ = _e1173;
}
let _e1175 = phi_6599_;
let _e1179 = (*ro_2);
param_113 = _e1179;
let _e1180 = (*rd_2);
param_114 = _e1180;
param_115 = _e1175;
param_116 = select(vec2<f32>(0.19f, 0.19f), vec2<f32>(0.085f, 0.19f), vec2(_e1167));
param_117 = select(6i, 9i, _e1167);
itBall_f((&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
let _e1182 = itB;
if ((_e674 > 0f) && !(_e1182)) {
phi_6600_ = 1i;
loop {
let _e1186 = phi_6600_;
if (_e1186 < 4i) {
let _e1188 = itGlobe;
let _e1193 = (*ro_2);
param_118 = _e1193;
let _e1194 = (*rd_2);
param_119 = _e1194;
param_120 = (_e1188 + vec3<f32>(0f, 0f, (3.7f * f32(_e1186))));
param_121 = vec2<f32>(0.19f, 0.19f);
param_122 = 6i;
itBall_f((&param_118), (&param_119), (&param_120), (&param_121), (&param_122));
continue;
} else {
break;
}
continuing {
phi_6600_ = (_e1186 + 1i);
}
}
}
if (_e674 < 0f) {
phi_6601_ = 0i;
loop {
let _e1198 = phi_6601_;
if (_e1198 < 7i) {
let _e1200 = f32(_e1198);
let _e1207 = ((0.075f + (0.05f * fract((_e1200 * 0.618f)))) * max(-(_e674), 0f));
let _e1208 = itB;
if _e1208 {
let _e1210 = table_0[_e1198];
phi_6602_ = _e1210;
} else {
let _e1212 = table_1[_e1198];
phi_6602_ = _e1212;
}
let _e1214 = phi_6602_;
let _e1220 = (vec2<f32>(sin((_e1200 * 2.3f)), cos((_e1200 * 3.1f))) * 0.05f);
let _e1221 = (*ro_2);
let _e1225 = (*ro_2)[1u];
let _e1227 = ((_e1221.xz - _e1214) - (_e1220 * _e1225));
let _e1228 = (*rd_2);
let _e1230 = (*rd_2)[1u];
let _e1232 = (_e1228.xz - (_e1220 * _e1230));
let _e1234 = (dot(_e1232, _e1232) + 0.00001f);
let _e1235 = dot(_e1227, _e1232);
let _e1241 = ((_e1235 * _e1235) - (_e1234 * (dot(_e1227, _e1227) - (_e1207 * _e1207))));
let _e1246 = ((-(_e1235) - sqrt(max(_e1241, 0f))) / _e1234);
let _e1250 = itT;
if (((_e1241 > 0f) && (_e1246 > 0.001f)) && (_e1246 < _e1250)) {
itT = _e1246;
itId = 14i;
m2_ = ((_e1227 + (_e1232 * _e1246)) / vec2(_e1207));
let _e1258 = m2_[0u];
let _e1260 = m2_[1u];
itN = normalize(vec3<f32>(_e1258, 0.05f, _e1260));
}
continue;
} else {
break;
}
continuing {
phi_6601_ = (_e1198 + 1i);
}
}
}
return;
}
fn itSlope_f(x_5: ptr<function, vec2<f32>>, far: ptr<function, f32>) -> vec3<f32> {
var g: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var phi_6657_: vec2<f32>;
var phi_6658_: f32;
var phi_6659_: vec2<f32>;
let _e581 = itB;
if _e581 {
let _e582 = (*x_5);
(*x_5) = (_e582.yx * vec2<f32>(-1f, 1f));
}
let _e586 = given.uLow;
let _e589 = itLive;
let _e591 = itB;
let _e595 = (*x_5)[0u];
let _e598 = (*x_5)[1u];
let _e602 = given.uTime;
param_123 = (((0.41f * _e595) + (0.18f * _e598)) - (_e602 * 0.14f));
let _e605 = itTri_f((&param_123));
let _e607 = (*x_5)[0u];
let _e609 = (*x_5)[1u];
param_124 = (((0.73f * _e607) - (0.27f * _e609)) - (_e602 * 0.21f));
let _e614 = itTri_f((&param_124));
g = (((vec2<f32>(0.92f, 0.38f) * _e605) + (vec2<f32>(0.564f, -0.204f) * _e614)) * (((0.02f + (0.05f * _e586)) * _e589) * select(1f, 0.6f, _e591)));
let _e618 = itB;
if _e618 {
let _e620 = g[1u];
let _e622 = g[0u];
phi_6657_ = vec2<f32>(_e620, -(_e622));
} else {
let _e625 = g;
phi_6657_ = _e625;
}
let _e627 = phi_6657_;
itBend = _e627;
let _e628 = (*x_5);
let _e629 = itB;
let _e633 = (_e602 * 0.5f);
let _e635 = ((_e628 * vec2<f32>(5f, select(4f, 1.6f, _e629))) - vec2<f32>(_e633, 0f));
param_125 = _e635;
let _e636 = itNoise_f((&param_125));
param_126 = (((_e635 * 2.7f) + vec2<f32>(9f, 9f)) - vec2<f32>(_e633, (_e602 * 0.3f)));
let _e642 = itNoise_f((&param_126));
let _e643 = (*far);
param_127 = (_e643 * 0.14f);
let _e645 = itAw_f((&param_127));
let _e646 = itLive;
let _e651 = itB;
let _e660 = g;
g = (_e660 + (((vec2<f32>((_e636 + _e642), (_e642 - _e636)) * 0.8f) - vec2<f32>(0.8f, 0f)) * (((_e645 * _e646) * (0.1f + (0.12f * _e586))) * select(1f, 0.5f, _e651))));
let _e662 = itB;
if _e662 {
let _e663 = (*x_5)[0u];
let _e666 = given.uCue;
phi_6658_ = ((_e663 + 1.5f) - (5f * (1f - _e666)));
} else {
let _e670 = (*x_5)[0u];
let _e672 = (*x_5)[1u];
let _e677 = given.uCue;
phi_6658_ = ((((_e670 * 0.75f) + (_e672 * 0.55f)) + 2.7f) - (5.5f * (1f - _e677)));
}
let _e682 = phi_6658_;
itCue = _e682;
let _e683 = itCue;
let _e687 = itCue;
let _e688 = itCue;
param_128 = ((_e687 * _e688) * 5f);
let _e691 = itAw_f((&param_128));
let _e694 = given.uCue;
let _e699 = g;
g = (_e699 + ((((((vec2<f32>(0.8f, 0.6f) * -(_e683)) * 2.4f) * _e691) * _e694) * (1f - _e694)) * 0.9f));
let _e701 = itB;
if _e701 {
let _e703 = g[1u];
let _e705 = g[0u];
phi_6659_ = vec2<f32>(_e703, -(_e705));
} else {
let _e708 = g;
phi_6659_ = _e708;
}
let _e710 = phi_6659_;
return vec3<f32>(_e710.x, _e710.y, ((_e636 * 0.6f) + (_e642 * 0.4f)));
}
fn itSet_f() {
var param_129: f32;
var phi_6571_: f32;
var phi_6572_: vec3<f32>;
var phi_6573_: vec3<f32>;
var phi_6574_: vec3<f32>;
var phi_6575_: vec3<f32>;
var phi_6576_: vec2<f32>;
let _e574 = given.uVar;
itB = (_e574 > 0.5f);
let _e578 = given.uRes[1u];
itRy = (1f / _e578);
let _e582 = given.uOwn[0i];
itNight = max(_e582, 0f);
let _e586 = itB;
let _e589 = given.uDrone;
let _e591 = given.uPad;
let _e596 = given.uTime;
param_129 = (_e596 * 0.05f);
let _e598 = itTri_f((&param_129));
itH = ((select(0.17f, 0.13f, _e586) + (0.045f * (_e589 + _e591))) + (0.008f * _e598));
let _e603 = given.uOwn[1i];
if (_e603 > 0f) {
phi_6571_ = (_e603 * 0.42f);
} else {
phi_6571_ = (_e603 * 0.12f);
}
let _e608 = phi_6571_;
let _e609 = itH;
itH = (_e609 + _e608);
let _e613 = given.uOwn[2i];
itLive = (1f + (0.5f * _e613));
let _e616 = itLive;
let _e617 = itLive;
itLive = (_e617 * _e616);
let _e619 = itB;
itSun = select(vec3<f32>(-0.809452f, 0.3453662f, -0.47487852f), vec3<f32>(-0.46415833f, 0.48272467f, -0.7426533f), vec3(_e619));
let _e622 = vec3((_e582 < 0f));
let _e624 = vec3(abs(_e582));
let _e627 = given.uTone;
itSunC = (mix(vec3<f32>(4.3f, 3.5f, 2.4f), select(vec3<f32>(0.2f, 0.3f, 0.5f), vec3<f32>(3.5f, 1.45f, 0.5f), _e622), _e624) * mix(vec3<f32>(1.06f, 1f, 0.88f), vec3<f32>(0.94f, 1f, 1.12f), vec3(_e627)));
itDay = mix(vec3<f32>(0.6f, 0.71f, 0.8f), select(vec3<f32>(0.05f, 0.078f, 0.13f), vec3<f32>(0.7f, 0.47f, 0.45f), _e622), _e624);
itHor = mix(vec3<f32>(0.9f, 0.96f, 0.95f), select(vec3<f32>(0.06f, 0.1f, 0.17f), vec3<f32>(1.6f, 0.72f, 0.34f), _e622), _e624);
itZen = mix(vec3<f32>(0.12f, 0.36f, 0.68f), select(vec3<f32>(0.008f, 0.016f, 0.045f), vec3<f32>(0.3f, 0.28f, 0.5f), _e622), _e624);
itSea = mix(vec3<f32>(0.02f, 0.17f, 0.27f), select(vec3<f32>(0.006f, 0.02f, 0.04f), vec3<f32>(0.16f, 0.15f, 0.22f), _e622), _e624);
let _e639 = itSea;
let _e642 = given.uKind[0i];
let _e643 = itSea;
itSea = mix(_e639, (_e642 * dot(_e643, vec3<f32>(1.2f, 1.2f, 1.2f))), vec3((0.75f * _e589)));
let _e651 = given.uOwn[3i];
itWall = mix(vec3<f32>(0.82f, 0.8f, 0.75f), select(vec3<f32>(0.82f, 0.5f, 0.42f), vec3<f32>(0.13f, 0.25f, 0.23f), vec3((_e651 > 0f))), vec3(abs(_e651)));
let _e658 = itB;
if _e658 {
let _e661 = given.uOwn[6i];
phi_6572_ = mix(vec3<f32>(-1.9f, 0f, -6f), vec3<f32>(-4.6f, 0f, -9f), vec3(max(_e661, 0f)));
} else {
phi_6572_ = vec3<f32>(-2.8f, 0f, -4.6f);
}
let _e666 = phi_6572_;
itLo = _e666;
let _e667 = itB;
if _e667 {
let _e670 = given.uOwn[6i];
phi_6573_ = mix(vec3<f32>(3.9f, 5.2f, 4f), vec3<f32>(7f, 8.8f, 4f), vec3(max(_e670, 0f)));
} else {
let _e676 = given.uOwn[6i];
phi_6573_ = mix(vec3<f32>(3.3f, 2.9f, 3.2f), vec3<f32>(4.2f, 4.4f, 17.5f), vec3(max(_e676, 0f)));
}
let _e681 = phi_6573_;
itHi = _e681;
let _e682 = itB;
if _e682 {
let _e685 = given.uOwn[6i];
let _e688 = mix(vec4<f32>(-0.7f, 3.2f, 0.66f, 1.05f), vec4<f32>(-2.1f, 4.9f, 1.3f, 2.1f), vec4(max(_e685, 0f)));
phi_6574_ = vec3<f32>(_e688.x, _e688.y, 4.1f);
} else {
phi_6574_ = vec3<f32>(-2.9f, 1.35f, 0.7f);
}
let _e694 = phi_6574_;
itFrom = _e694;
let _e695 = itB;
itGlobe = select(vec3<f32>(0.95f, 2.02f, 0.75f), vec3<f32>(1.75f, 3.1f, 1.5f), vec3(_e695));
let _e700 = given.uOwn[6i];
if (_e700 > 0f) {
let _e702 = itB;
let _e707 = itGlobe[1u];
itGlobe[1u] = (_e707 + (select(0.8f, 1.6f, _e702) * max(_e700, 0f)));
}
let _e711 = given.uOwn[7i];
if (_e711 < 0f) {
let _e713 = itGlobe;
let _e714 = itB;
if _e714 {
let _e715 = itH;
phi_6575_ = vec3<f32>(1.1f, (_e715 + 0.11f), -0.4f);
} else {
let _e718 = itH;
phi_6575_ = vec3<f32>(-0.95f, ((_e718 + 0.11f) - (3f * max(-(_e700), 0f))), 0.1f);
}
let _e726 = phi_6575_;
itGlobe = mix(_e713, _e726, vec3(clamp((3f * max(-(_e711), 0f)), 0f, 1f)));
}
let _e733 = itB;
if _e733 {
phi_6576_ = vec2<f32>(1.35f, (-0.5f - (2f * max(_e700, 0f))));
} else {
phi_6576_ = vec2<f32>(-0.15f, -0.75f);
}
let _e739 = phi_6576_;
itRing = _e739;
return;
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var cs: vec2<f32>;
var w_1: vec3<f32>;
var rf: vec3<f32>;
var g_1: vec3<f32>;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var gg: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: bool;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: vec3<f32>;
var b: vec3<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec3<f32>;
var phi_6868_: vec3<f32>;
var phi_6869_: f32;
var phi_6893_: vec3<f32>;
var phi_6892_: vec3<f32>;
var phi_6876_: vec3<f32>;
var phi_6873_: f32;
var phi_6872_: bool;
var phi_6871_: bool;
var phi_6870_: i32;
var phi_5392_: bool;
var phi_5393_: bool;
var phi_5394_: bool;
var phi_5395_: bool;
var phi_6894_: bool;
var phi_6900_: bool;
var phi_5437_: bool;
var phi_5438_: bool;
var phi_5439_: bool;
var phi_6901_: bool;
var phi_6902_: vec2<f32>;
var phi_6910_: f32;
var phi_6911_: f32;
var phi_6912_: f32;
var phi_6963_: vec2<f32>;
var phi_6985_: vec3<f32>;
var phi_6989_: vec3<f32>;
var phi_6999_: f32;
var phi_7000_: f32;
var local: f32;
var phi_5753_: bool;
var phi_5760_: bool;
var local_1: vec3<f32>;
var phi_6886_: vec3<f32>;
var phi_6885_: vec3<f32>;
var local_2: bool;
var phi_6887_: vec3<f32>;
var phi_6890_: vec3<f32>;
var phi_6891_: vec3<f32>;
var phi_6888_: i32;
var phi_6889_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: bool;
var local_7: bool;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
itSet_f();
let _e604 = given.uRes[0u];
let _e607 = given.uRes[1u];
let _e611 = clamp(((1.2f - (_e604 / _e607)) * 1.5f), 0f, 1f);
let _e612 = itB;
let _e616 = (*p_4)[0u];
(*p_4)[0u] = (_e616 - (select(0.06f, 0.1f, _e612) * _e611));
let _e618 = itB;
let _e619 = select(0.04f, 0.08f, _e618);
let _e620 = itB;
let _e622 = itB;
let _e625 = (select(0.95f, 1.3f, _e620) - (select(0.42f, 0.3f, _e622) * _e611));
let _e626 = itB;
let _e630 = given.uOwn[4i];
let _e636 = itH;
let _e638 = max((select(1.45f, 1.65f, _e626) - ((0.75f * _e630) * select(1f, 0.7f, (_e630 > 0f)))), (_e636 + 0.35f));
let _e639 = itB;
if _e639 {
let _e642 = given.uOwn[6i];
phi_6868_ = vec3<f32>(1.7f, _e638, (-4.4f - (1.9f * max(_e642, 0f))));
} else {
phi_6868_ = vec3<f32>(1f, _e638, -3.3f);
}
let _e649 = phi_6868_;
ro_3 = _e649;
let _e650 = (*p_4)[0u];
let _e652 = (*p_4)[1u];
rd_3 = normalize(vec3<f32>(_e650, (_e652 - _e619), _e625));
let _e656 = itB;
let _e658 = select(vec2<f32>(0.9597f, 0.2812f), vec2<f32>(0.9928f, 0.1197f), vec2(_e656));
cs = _e658;
let _e660 = cs[0u];
let _e662 = rd_3[0u];
let _e665 = cs[1u];
let _e667 = rd_3[2u];
let _e669 = ((_e660 * _e662) - (_e665 * _e667));
let _e670 = cs[1u];
let _e671 = rd_3[0u];
let _e673 = cs[0u];
let _e674 = rd_3[2u];
let _e676 = ((_e670 * _e671) + (_e673 * _e674));
rd_3[0u] = _e669;
rd_3[2u] = _e676;
let _e679 = rd_3[1u];
if (_e679 < 0f) {
let _e682 = ro_3[1u];
let _e683 = itH;
let _e685 = rd_3[1u];
phi_6869_ = ((_e682 - _e683) / -(_e685));
} else {
phi_6869_ = 100000f;
}
let _e689 = phi_6869_;
let _e690 = rd_3;
let _e692 = (_e649 + (_e690 * _e689));
w_1 = _e692;
rf = _e690;
let _e694 = _e692.xz;
param_130 = _e694;
param_131 = min(_e689, 99f);
let _e695 = itSlope_f((&param_130), (&param_131));
g_1 = _e695;
let _e698 = given.uOwn[2i];
let _e700 = max(-(_e698), 0f);
let _e701 = max(_e698, 0f);
phi_6893_ = _e690;
phi_6892_ = _e649;
phi_6876_ = vec3<f32>(0f, 0f, 0f);
phi_6873_ = 0f;
phi_6872_ = false;
phi_6871_ = false;
phi_6870_ = 0i;
loop {
let _e703 = phi_6893_;
let _e705 = phi_6892_;
let _e707 = phi_6876_;
let _e709 = phi_6873_;
let _e711 = phi_6872_;
let _e713 = phi_6871_;
let _e715 = phi_6870_;
local = _e709;
local_1 = _e707;
local_8 = _e707;
local_9 = _e707;
let _e717 = (_e713 && !(_e711));
local_2 = _e717;
if (_e715 < select(1i, 2i, _e717)) {
param_132 = _e705;
param_133 = _e703;
itTrace_f((&param_132), (&param_133));
let _e720 = itT;
let _e721 = (_e715 == 0i);
let _e722 = itT;
local_5 = select(_e709, _e722, _e721);
if _e721 {
let _e724 = (_e689 < 300f);
phi_5395_ = _e724;
if _e724 {
let _e725 = itT;
let _e726 = (_e689 < _e725);
phi_5394_ = _e726;
if !(_e726) {
let _e728 = itId;
let _e729 = (_e728 == 2i);
phi_5393_ = _e729;
if _e729 {
let _e730 = itB;
let _e731 = !(_e730);
phi_5392_ = _e731;
if !(_e731) {
let _e735 = given.uOwn[7i];
phi_5392_ = (_e735 > 0f);
}
let _e738 = phi_5392_;
phi_5393_ = _e738;
}
let _e740 = phi_5393_;
phi_5394_ = _e740;
}
let _e742 = phi_5394_;
phi_5395_ = _e742;
}
let _e744 = phi_5395_;
phi_6894_ = _e744;
} else {
phi_6894_ = _e713;
}
let _e746 = phi_6894_;
local_7 = _e746;
if _e721 {
phi_5439_ = _e746;
if _e746 {
let _e748 = w_1[0u];
let _e750 = itLo[0u];
let _e752 = (_e748 < (_e750 - 0.2f));
phi_5438_ = _e752;
if !(_e752) {
let _e756 = given.uOwn[7i];
let _e757 = (_e756 > 0f);
phi_5437_ = _e757;
if _e757 {
let _e758 = itB;
if _e758 {
let _e760 = w_1[2u];
let _e762 = itId;
phi_6900_ = ((_e760 > 2.66f) && (_e762 == 2i));
} else {
let _e766 = w_1[2u];
let _e768 = itHi[2u];
phi_6900_ = (_e766 > _e768);
}
let _e771 = phi_6900_;
phi_5437_ = _e771;
}
let _e773 = phi_5437_;
phi_5438_ = _e773;
}
let _e775 = phi_5438_;
phi_5439_ = _e775;
}
let _e777 = phi_5439_;
phi_6901_ = _e777;
} else {
phi_6901_ = _e711;
}
let _e779 = phi_6901_;
local_6 = _e779;
if _e779 {
phi_6902_ = (_e695.xy / vec2((1f + (_e689 * 0.06f))));
} else {
phi_6902_ = _e695.xy;
}
let _e787 = phi_6902_;
gg = _e787;
let _e789 = gg[0u];
let _e792 = gg[1u];
let _e795 = normalize(vec3<f32>(-(_e789), 1f, -(_e792)));
let _e796 = rd_3;
rf = reflect(_e796, _e795);
let _e803 = rf[1u];
rf[1u] = max(_e803, 0.003f);
let _e805 = rf;
rf = normalize(_e805);
if _e746 {
param_134 = (1f - clamp(dot(_e795, -(_e796)), 0f, 1f));
let _e809 = itP_f((&param_134));
phi_6910_ = min(((0.02f + (0.4f * _e700)) + (0.98f * _e809)), select(1f, 0.5f, _e779));
} else {
phi_6910_ = 1f;
}
let _e815 = phi_6910_;
let _e816 = itSea;
let _e817 = itSea;
let _e819 = itDay;
param_135 = ((_e689 - 5f) * 0.1f);
let _e829 = itAw_f((&param_135));
let _e831 = mix(_e816, (mix((_e817 * 1.7f), (vec3<f32>(0.06f, 0.4f, 0.4f) * _e819), vec3((0.7f * _e701))) * (1f - (0.6f * _e700))), vec3(_e829));
let _e832 = itB;
if !(_e832) {
let _e835 = itHi[2u];
let _e837 = w_1[2u];
let _e840 = itHi[0u];
let _e842 = w_1[0u];
phi_6912_ = min((_e835 - _e837), (_e840 - _e842));
} else {
let _e846 = itHi[0u];
let _e848 = w_1[0u];
let _e850 = w_1[0u];
if (_e850 < 0.6f) {
let _e853 = w_1[2u];
phi_6911_ = (max((0.5f - _e853), 0f) * 0.5f);
} else {
let _e858 = w_1[2u];
phi_6911_ = (2.66f - _e858);
}
let _e861 = phi_6911_;
phi_6912_ = min((_e846 - _e848), _e861);
}
let _e864 = phi_6912_;
let _e867 = given.uTime;
let _e870 = w_1[0u];
param_136 = ((_e867 * 0.1f) + (_e870 * 0.2f));
let _e873 = itTri_f((&param_136));
let _e877 = given.uLow;
param_137 = (((((_e864 * 6f) - (0.5f * _e873)) - _e877) - 1f) * -1f);
let _e881 = itRamp_f((&param_137));
let _e883 = g_1[2u];
param_138 = (_e864 * 20f);
let _e885 = itAw_f((&param_138));
param_139 = (((_e883 + (0.35f * _e885)) - 0.35f) * 3.3333333f);
let _e890 = itRamp_f((&param_139));
let _e893 = itId;
itId = select(_e893, 2i, _e779);
let _e895 = rf;
if _e746 {
let _e898 = itBend;
phi_6963_ = (_e898 * 3.2f);
} else {
phi_6963_ = vec2<f32>(0f, 0f);
}
let _e901 = phi_6963_;
param_140 = _e705;
param_141 = select(_e703, _e895, vec3(_e779));
param_142 = _e721;
param_143 = _e901;
let _e902 = itShade_f((&param_140), (&param_141), (&param_142), (&param_143));
let _e903 = (_e720 - _e689);
let _e907 = itSea;
let _e909 = itDay;
param_144 = (_e903 * (0.12f + (0.5f * _e701)));
let _e916 = itAw_f((&param_144));
let _e923 = itDay;
let _e925 = itSunC;
if _e779 {
phi_6989_ = mix(_e831, _e902, vec3(_e815));
} else {
if (_e746 && _e721) {
let _e933 = itId;
phi_6985_ = select(mix(mix((_e902 / (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(1.1f, 0.16f, 0.1f) * _e903))), mix((_e907 * 2.5f), (vec3<f32>(0.12f, 0.75f, 0.7f) * _e909), vec3(_e701)), vec3((1f - (_e916 * (1f - (0.8f * _e700)))))), ((_e923 * 1.1f) + (_e925 * 0.12f)), vec3(((_e881 * _e890) * 0.8f))), _e831, vec3((_e933 == 2i)));
} else {
phi_6985_ = _e902;
}
let _e938 = phi_6985_;
phi_6989_ = _e938;
}
let _e940 = phi_6989_;
if (!(_e746) || _e779) {
phi_7000_ = 1f;
} else {
if _e721 {
phi_6999_ = (1f - _e815);
} else {
phi_6999_ = _e815;
}
let _e945 = phi_6999_;
phi_7000_ = _e945;
}
let _e947 = phi_7000_;
let _e950 = rf;
local_3 = _e950;
local_4 = (_e707 + (_e940 * _e947));
continue;
} else {
break;
}
continuing {
let _e1139 = local_3;
phi_6893_ = _e1139;
phi_6892_ = _e692;
let _e1143 = local_4;
phi_6876_ = _e1143;
let _e1146 = local_5;
phi_6873_ = _e1146;
let _e1149 = local_6;
phi_6872_ = _e1149;
let _e1152 = local_7;
phi_6871_ = _e1152;
phi_6870_ = (_e715 + 1i);
}
}
let _e952 = itB;
let _e1182 = local_9;
phi_6885_ = _e1182;
if _e952 {
let _e954 = ro_3[0u];
let _e956 = rd_3;
param_145 = _e956;
let _e957 = itInv_f((&param_145));
let _e959 = ((0.62f - _e954) * _e957.x);
let _e960 = rd_3;
let _e962 = (_e649 + (_e960 * _e959));
b = _e962;
let _e963 = itRy;
itPx = (0.6f / (_e959 * _e963));
let _e966 = (_e959 > 0f);
phi_5753_ = _e966;
if _e966 {
let _e968 = local;
phi_5753_ = (_e959 < (_e968 + 0.05f));
}
let _e972 = phi_5753_;
phi_5760_ = _e972;
if _e972 {
let _e974 = b[1u];
let _e975 = itH;
phi_5760_ = (_e974 > _e975);
}
let _e978 = phi_5760_;
let _e1179 = local_8;
phi_6886_ = _e1179;
if _e978 {
let _e979 = itDay;
let _e981 = itSunC;
param_146 = _e962.zy;
let _e986 = itBan_f((&param_146));
let _e989 = local_1;
phi_6886_ = mix(_e989, (vec3<f32>(0.36f, 0.25f, 0.17f) * ((_e979 * 0.8f) + (_e981 * 0.14f))), vec3(_e986));
}
let _e992 = phi_6886_;
phi_6885_ = _e992;
}
let _e994 = phi_6885_;
let _e995 = itRing;
let _e997 = length((_e694 - _e995));
let _e1000 = given.uHits;
let _e1004 = (((_e997 - 0.22f) - (1.2f * (1f - _e1000))) * 9f);
let _e1006 = local_2;
phi_6887_ = _e994;
if _e1006 {
let _e1007 = itDay;
let _e1010 = given.uKind[4i];
param_147 = (_e1004 * _e1004);
let _e1014 = itAw_f((&param_147));
param_148 = ((_e997 * _e997) * 3f);
let _e1018 = itAw_f((&param_148));
let _e1022 = itDay;
let _e1023 = itSunC;
let _e1027 = given.uCue;
let _e1029 = itCue;
let _e1030 = itCue;
param_149 = ((_e1029 * _e1030) * 5f);
let _e1033 = itAw_f((&param_149));
phi_6887_ = (_e994 + (((mix(_e1007, _e1010, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1000) * ((_e1014 * 0.9f) + (0.35f * _e1018))) + ((((_e1022 + (_e1023 * 0.1f)) * _e1027) * _e1033) * 1.1f)));
}
let _e1039 = phi_6887_;
let _e1040 = itGlobe;
let _e1042 = (_e1040 - _e649).xz;
let _e1043 = cs[1u];
let _e1045 = cs[0u];
let _e1048 = (dot(_e1042, vec2<f32>(-(_e1043), _e1045)) / _e625);
let _e1050 = ro_3[1u];
let _e1051 = (*p_4)[1u];
let _e1054 = (_e1050 + ((_e1051 - _e619) * _e1048));
let _e1057 = given.uOwn[7i];
phi_6890_ = _e1039;
if (_e1057 > -0.02f) {
let _e1061 = itGlobe[1u];
let _e1065 = itHi[1u];
let _e1068 = (*p_4)[0u];
phi_6890_ = mix(_e1039, (_e1039 * 0.35f), vec3(((step((_e1061 + 0.15f), _e1054) * step(_e1054, _e1065)) * clamp((1.2f - (abs((_e1068 - (dot(_e1042, _e658) / _e1048))) * _e607)), 0f, 1f))));
}
let _e1080 = phi_6890_;
let _e1083 = given.uOwn[6i];
let _e1085 = itB;
phi_6889_ = _e1080;
if ((_e1083 > 0f) && !(_e1085)) {
phi_6891_ = _e1080;
phi_6888_ = 1i;
loop {
let _e1089 = phi_6891_;
let _e1091 = phi_6888_;
local_11 = _e1089;
if (_e1091 < 4i) {
let _e1093 = itGlobe;
let _e1099 = ((_e1093 + vec3<f32>(0f, 0f, (3.7f * f32(_e1091)))) - _e649).xz;
let _e1100 = cs[1u];
let _e1102 = cs[0u];
let _e1105 = (dot(_e1099, vec2<f32>(-(_e1100), _e1102)) / _e625);
let _e1106 = ro_3[1u];
let _e1107 = (*p_4)[1u];
let _e1110 = (_e1106 + ((_e1107 - _e619) * _e1105));
let _e1113 = itGlobe[1u];
let _e1117 = itHi[1u];
let _e1120 = (*p_4)[0u];
local_10 = mix(_e1089, (_e1089 * 0.5f), vec3(((step((_e1113 + 0.15f), _e1110) * step(_e1110, _e1117)) * clamp((1.2f - (abs((_e1120 - (dot(_e1099, _e658) / _e1105))) * _e607)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e1188 = local_10;
phi_6891_ = _e1188;
phi_6888_ = (_e1091 + 1i);
}
}
let _e1192 = local_11;
phi_6889_ = _e1192;
}
let _e1133 = phi_6889_;
param_150 = _e1133;
let _e1134 = screenOf_f((&param_150));
return _e1134;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e573 = (*a_2);
let _e574 = cos(_e573);
let _e575 = (*a_2);
let _e576 = sin(_e575);
return mat2x2<f32>(vec2<f32>(_e574, -(_e576)), vec2<f32>(_e576, _e574));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_151: f32;
var phi_7045_: f32;
let _e576 = given.uStand[0u];
param_151 = _e576;
let _e577 = rot_f((&param_151));
let _e578 = (*p_5);
(*p_5) = (_e577 * _e578);
let _e582 = given.uBend[0u];
if (_e582 > 1.5f) {
let _e584 = (6.2831855f / _e582);
let _e585 = (*p_5);
let _e586 = length(_e585);
if (_e586 > 0.00001f) {
let _e589 = (*p_5)[1u];
let _e591 = (*p_5)[0u];
phi_7045_ = atan2(_e589, _e591);
} else {
phi_7045_ = 0f;
}
let _e594 = phi_7045_;
let _e601 = abs(((_e594 - (floor((_e594 / _e584)) * _e584)) - (3.1415927f / _e582)));
(*p_5) = (vec2<f32>(cos(_e601), sin(_e601)) * _e586);
}
let _e608 = given.uBend[1u];
let _e610 = (*p_5);
let _e611 = (*p_5);
let _e616 = (*p_5);
(*p_5) = (_e616 * max(0.2f, (1f + ((0.55f * _e608) * dot(_e610, _e611)))));
let _e620 = given.uBend[2u];
let _e623 = (*p_5)[1u];
let _e626 = given.uTime;
let _e630 = (*p_5)[1u];
let _e638 = (*p_5)[0u];
let _e643 = (*p_5)[0u];
let _e652 = (*p_5);
(*p_5) = (_e652 + (vec2<f32>((sin(((_e623 * 9f) + (_e626 * 0.53f))) + (0.6f * sin(((_e630 * 21f) - (_e626 * 0.71f))))), (sin(((_e638 * 8f) - (_e626 * 0.47f))) + (0.6f * sin(((_e643 * 19f) + (_e626 * 0.67f)))))) * (0.02f * _e620)));
let _e654 = (*p_5);
let _e657 = given.uStand[3u];
let _e661 = given.uStand;
return ((_e654 / vec2(_e657)) + _e661.yz);
}
fn main_1() {
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec2<f32>;
var phi_6569_: vec2<f32>;
var phi_6570_: vec3<f32>;
let _e581 = gl_FragCoord_1[0u];
let _e584 = given.uRes[1u];
let _e586 = gl_FragCoord_1[1u];
let _e588 = gl_FragCoord_1;
let _e593 = vec4<f32>(_e581, (_e584 - _e586), _e588.z, _e588.w).xy;
let _e595 = given.uRes;
let _e599 = ((_e593 - (_e595 * 0.5f)) / vec2(_e584));
let _e601 = given.uSize;
let _e604 = (_e599 / vec2((0.5f + _e601)));
let _e606 = given.uWorld;
let _e607 = (_e606 > 0.5f);
phi_6569_ = _e604;
if _e607 {
param_152 = _e604;
let _e608 = worldStand_f((&param_152));
phi_6569_ = _e608;
}
let _e610 = phi_6569_;
param_153 = _e610;
let _e611 = render_f((&param_153));
let _e612 = max(_e611, vec3<f32>(0f, 0f, 0f));
phi_6570_ = _e612;
if _e607 {
param_154 = _e612;
param_155 = _e599;
let _e613 = worldColour_f((&param_154), (&param_155));
phi_6570_ = _e613;
}
let _e615 = phi_6570_;
param_156 = _e615;
let _e617 = given.uHue;
param_157 = _e617;
let _e618 = hueShift_f((&param_156), (&param_157));
param_158 = _e618;
let _e619 = grade_f((&param_158));
let _e621 = given.uTime;
param_159 = (_e593 + vec2((fract(_e621) * 91.7f)));
let _e626 = hash21_f((&param_159));
let _e631 = clamp((_e619 + vec3(((_e626 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e631.x, _e631.y, _e631.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
