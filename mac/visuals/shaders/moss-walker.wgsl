const table_0: array<vec4<f32>, 7> = array<vec4<f32>, 7>(vec4<f32>(-0.62f, 0.02f, 0.1f, 0.75f), vec4<f32>(0.22f, 0.2f, 0.09f, 0.8f), vec4<f32>(0.62f, 0.1f, 0.12f, 0.7f), vec4<f32>(-0.3f, 0.16f, 0.13f, 0.5f), vec4<f32>(0.42f, 0.33f, 0.2f, 0.25f), vec4<f32>(-0.64f, 0.26f, 0.25f, 0f), vec4<f32>(0.8f, 0.2f, 0.2f, 0f));
const table_1: array<vec4<f32>, 7> = array<vec4<f32>, 7>(vec4<f32>(-0.75f, -0.75f, -0.36f, 0.38f), vec4<f32>(0.38f, -0.8f, 0.24f, 0.46f), vec4<f32>(1.12f, -0.7f, 0.66f, 0.26f), vec4<f32>(0.74f, -0.8f, 0.86f, 0.42f), vec4<f32>(-0.1f, -0.78f, -0.42f, -0.17f), vec4<f32>(0.36f, -0.8f, 0.06f, -0.17f), vec4<f32>(0.66f, -0.75f, 0.5f, -0.12f));
const table_2: array<vec2<f32>, 7> = array<vec2<f32>, 7>(vec2<f32>(0.06f, 0.22f), vec2<f32>(0.07f, 0.22f), vec2<f32>(0.08f, 0.17f), vec2<f32>(-0.08f, 0.2f), vec2<f32>(0.13f, 0.17f), vec2<f32>(-0.11f, 0.17f), vec2<f32>(-0.1f, 0.17f));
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
var<private> mwBase: f32;
var<private> mwBow: f32;
var<private> mwRear: f32;
var<private> mwHx: vec4<f32>;
var<private> mwWalk: f32;
var<private> mwHy: vec4<f32>;
var<private> mwTun: f32;
var<private> mwHz: vec4<f32>;
var<private> mwDoze: f32;
var<private> mwLen: f32;
var<private> mwThin: f32;
var<private> mwGirth: f32;
var<private> mwSlow: f32;
var<private> mwArm: f32;
var<private> mwId: f32;
var<private> mwAx: vec4<f32>;
var<private> mwAy: vec4<f32>;
var<private> mwAz: vec4<f32>;
var<private> mwBx: vec4<f32>;
var<private> mwBy: vec4<f32>;
var<private> mwBz: vec4<f32>;
var<private> mwSn: vec3<f32>;
var<private> mwFold: f32;
var<private> mwR: vec3<f32>;
var<private> mwB: vec3<f32>;
var<private> mwU: vec3<f32>;
var<private> mwV: vec3<f32>;
var<private> mwCov: f32;
var<private> mwQ: vec3<f32>;
var<private> mwN: vec3<f32>;
var<private> mwAo: f32;
var<private> mwBig: f32;
var<private> mwRust: f32;
var<private> mwFrost: f32;
var<private> mwSunC: vec3<f32>;
var<private> mwM: vec3<f32>;
var<private> mwPlain: vec3<f32>;
var<private> mwGrain: f32;
var<private> mwMist: f32;
var<private> mwPx: f32;
var<private> mwNight: f32;
var<private> mwBare: f32;
var<private> mwLots: f32;
var<private> mwS1_: vec3<f32>;
var<private> mwS2_: vec3<f32>;
var<private> mwI1_: vec3<f32>;
var<private> mwI2_: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e534 = (*p);
(*p) = fract((_e534 * vec2<f32>(105.354f, 406.228f)));
let _e537 = (*p);
let _e538 = (*p);
let _e541 = (*p);
(*p) = (_e541 + vec2(dot(_e537, (_e538 + vec2<f32>(47.04f, 47.04f)))));
let _e545 = (*p)[0u];
let _e547 = (*p)[1u];
return fract((_e545 * _e547));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e534 = (*c);
let _e542 = (*c)[2u];
let _e546 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e534.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e546)) * _e542);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e536 = (*c_1);
let _e541 = (*c_1);
let _e547 = (*c_1)[2u];
let _e549 = (*c_1)[1u];
let _e552 = mix(vec4<f32>(_e536.z, _e536.y, -1f, 0.6666667f), vec4<f32>(_e541.y, _e541.z, 0f, -0.33333334f), vec4(step(_e547, _e549)));
q = _e552;
let _e555 = (*c_1)[0u];
let _e560 = (*c_1)[0u];
let _e565 = q[0u];
let _e566 = (*c_1)[0u];
r = mix(vec4<f32>(_e552.x, _e552.y, _e552.w, _e555), vec4<f32>(_e560, _e552.y, _e552.z, _e552.x), vec4(step(_e565, _e566)));
let _e571 = r[0u];
let _e573 = r[3u];
let _e575 = r[1u];
let _e577 = (_e571 - min(_e573, _e575));
let _e579 = r[2u];
let _e580 = r[3u];
let _e581 = r[1u];
let _e588 = r[0u];
let _e591 = r[0u];
return vec3<f32>(abs((_e579 + ((_e580 - _e581) / ((6f * _e577) + 0.000001f)))), (_e577 / (_e588 + 0.000001f)), _e591);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6343_: bool;
let _e538 = given.uCalm;
let _e539 = (_e538 <= 0f);
phi_6343_ = _e539;
if _e539 {
let _e541 = given.uPull;
phi_6343_ = (_e541 <= 0f);
}
let _e544 = phi_6343_;
if _e544 {
let _e545 = (*c_2);
return _e545;
}
let _e546 = (*c_2);
param = _e546;
let _e547 = gradeToHsv_f((&param));
h = _e547;
let _e549 = given.uArcMid;
let _e551 = given.uArcWide;
let _e553 = h[0u];
let _e561 = h[1u];
let _e564 = h[2u];
param_1 = vec3<f32>(fract((_e549 + (_e551 * sin((6.2831855f * (_e553 - 0.32f)))))), (_e561 * 0.9f), _e564);
let _e566 = gradeToRgb_f((&param_1));
let _e567 = (*c_2);
let _e569 = given.uPull;
(*c_2) = mix(_e567, _e566, vec3(_e569));
let _e572 = (*c_2);
let _e574 = (*c_2);
(*c_2) = mix(_e574, vec3(dot(_e572, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e538));
let _e578 = min(_e538, 0.5f);
let _e579 = (*c_2);
return ((_e579 * (1f - (0.2f * _e578))) + vec3((0.024f * _e578)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e535 = (*turn);
let _e536 = (_e535 * 6.2831855f);
let _e537 = cos(_e536);
let _e538 = (*c_3);
let _e540 = (*c_3);
let _e545 = (*c_3);
return (((_e538 * _e537) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e540) * sin(_e536))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e545)) * (1f - _e537)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e534 = (*c_4);
return dot(_e534, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6812_: f32;
var phi_6813_: vec3<f32>;
var phi_6814_: f32;
let _e538 = (*c_5);
let _e542 = given.uTouch[0u];
(*c_5) = (min(_e538, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e542)));
let _e546 = (*c_5);
let _e549 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e546, vec3((1f + (select(1.1f, 0.7f, (_e549 < 0f)) * _e549)))), vec3<f32>(0f, 0f, 0f));
let _e557 = (*c_5);
param_2 = _e557;
let _e558 = worldLight_f((&param_2));
let _e561 = given.uTouch[3u];
phi_6812_ = _e558;
if (_e561 > 0f) {
let _e563 = (*c_5);
(*c_5) = max((_e563 + vec3((_e561 * (1f - (2f * min(_e558, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e571 = (*c_5);
param_3 = _e571;
let _e572 = worldLight_f((&param_3));
phi_6812_ = _e572;
}
let _e574 = phi_6812_;
let _e576 = given.uToned;
if (_e576 > 0f) {
let _e578 = clamp(_e574, 0f, 1f);
if (_e578 < 0.5f) {
let _e582 = given.uTones[0i];
let _e585 = given.uTones[1i];
phi_6813_ = mix(_e582, _e585, vec3(smoothstep(0f, 0.5f, _e578)));
} else {
let _e591 = given.uTones[1i];
let _e594 = given.uTones[2i];
phi_6813_ = mix(_e591, _e594, vec3(smoothstep(0.5f, 1f, _e578)));
}
let _e599 = phi_6813_;
let _e600 = (*c_5);
(*c_5) = mix(_e600, _e599, vec3(_e576));
}
let _e603 = (*c_5);
param_4 = _e603;
let _e604 = worldLight_f((&param_4));
let _e606 = (*c_5);
let _e609 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e604), _e606, vec3((1f + (select(1.2f, 1f, (_e609 < 0f)) * _e609)))), vec3<f32>(0f, 0f, 0f));
let _e619 = given.uMist[3u];
if (_e619 > 0f) {
let _e622 = (*p_1)[1u];
let _e624 = clamp((0.5f + _e622), 0f, 1f);
let _e626 = given.uMistFrom;
if (_e626 < 0f) {
phi_6814_ = mix(1f, (1f - _e624), -(_e626));
} else {
phi_6814_ = mix(1f, _e624, _e626);
}
let _e633 = phi_6814_;
let _e634 = (*c_5);
let _e636 = given.uMist;
(*c_5) = mix(_e634, _e636.xyz, vec3(clamp((_e619 * mix(1f, (1.4f * _e633), abs(_e626))), 0f, 1f)));
}
let _e645 = (*c_5);
let _e647 = given.uEdge;
let _e648 = (*p_1);
return (_e645 * (1f - (_e647 * smoothstep(0.3f, 1.05f, length((_e648 * vec2<f32>(0.8f, 1.1f)))))));
}
fn mwSq_f(x: ptr<function, f32>) -> f32 {
let _e534 = (*x);
let _e535 = (*x);
return (_e534 * _e535);
}
fn mwSem_f(lit: ptr<function, f32>, nv: ptr<function, f32>, deep: ptr<function, f32>) -> f32 {
var param_5: f32;
let _e537 = mwNight;
let _e539 = mwMist;
let _e541 = mwNight;
let _e543 = (*lit);
let _e547 = given.uTone;
let _e550 = mwMist;
let _e552 = (*nv);
param_5 = (1f - _e552);
let _e554 = mwSq_f((&param_5));
let _e557 = (*deep);
return (((mix(mix(0.07f, 0.02f, _e537), 0.5f, _e539) + (mix(0.34f, 0.05f, _e541) * _e543)) + (mix((0.65f + (0.3f * _e547)), -0.45f, _e550) * _e554)) * (1f - (0.65f * _e557)));
}
fn mwRing_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_6: f32;
let _e536 = given.uHits;
let _e537 = (*q_1);
param_6 = ((length((_e537 * vec2<f32>(1f, 1.6f))) - (0.9f * (1f - _e536))) * 4.5454545f);
let _e544 = mwSq_f((&param_6));
return (_e536 * exp(-(_e544)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e534 = (*a);
let _e535 = cos(_e534);
let _e536 = (*a);
let _e537 = sin(_e536);
return mat2x2<f32>(vec2<f32>(_e535, -(_e537)), vec2<f32>(_e537, _e535));
}
fn mwOther_f(S: ptr<function, vec3<f32>>, seed: ptr<function, f32>) -> vec3<f32> {
var q_2: vec2<f32>;
var o: vec2<f32>;
var param_7: f32;
var k: vec2<f32>;
var uv: vec2<f32>;
var param_8: f32;
var o_1: vec2<f32>;
var param_9: f32;
let _e543 = (*S);
let _e544 = _e543.xy;
q_2 = _e544;
let _e545 = mwM;
let _e547 = mwM[0u];
let _e549 = mwM[1u];
let _e551 = mwM[2u];
let _e556 = given.uEnergy;
let _e560 = given.uKeys;
let _e563 = (*seed);
let _e568 = (((_e545 * max(_e547, max(_e549, _e551))) * (0.4f + _e556)) + (((vec3<f32>(1f, 0.9f, 0.7f) * _e560) * 0.4f) * step(0.5f, fract((_e563 * 31.7f)))));
let _e570 = (*S)[2u];
let _e571 = smoothstep(0.012f, 0.035f, _e570);
let _e573 = q_2[1u];
let _e576 = (0.2f + (0.8f * smoothstep(-1f, 0.5f, _e573)));
let _e579 = given.uOwn[7i];
if (_e579 < 0f) {
let _e581 = (*seed);
param_7 = (3f * _e581);
let _e583 = rot_f((&param_7));
let _e584 = (_e583 * _e544);
o = _e584;
let _e586 = o[1u];
let _e588 = o[0u];
let _e593 = (((atan2(_e586, (_e588 + 0.00001f)) * 0.15915494f) + 0.16666667f) * 3f);
let _e594 = floor(_e593);
let _e596 = (fract(_e593) - 0.5f);
let _e598 = (_e596 * 2.0943952f);
k = (vec2<f32>(cos(_e598), sin(_e598)) * length(_e584));
let _e605 = k[0u];
let _e607 = k[1u];
let _e610 = k[0u];
let _e611 = k[1u];
uv = (vec2<f32>((_e605 + (_e607 * 0.577f)), (_e610 - (_e611 * 0.577f))) * vec2<f32>(0.9345794f, 0.9345794f));
let _e617 = uv[0u];
let _e621 = uv[1u];
let _e624 = max(abs((_e617 - 0.5f)), abs((_e621 - 0.5f)));
let _e625 = (_e624 * 2f);
let _e630 = (*seed);
param_8 = (-3f * _e630);
let _e632 = rot_f((&param_8));
let _e634 = (_e594 * 2.0943952f);
let _e639 = mwMist;
let _e653 = (1f - _e625);
return (vec3(((((((0.16f + (0.3f * _e639)) + (0.3f * clamp((0.5f + (0.9f * dot((_e632 * vec2<f32>(cos(_e634), sin(_e634))), vec2<f32>(-0.5f, 0.75f)))), 0f, 1f))) + (0.35f * smoothstep(0.9f, 1f, _e625))) + (0.28f * (smoothstep(0.75f, 1f, fract((_e624 * 8f))) * _e571))) - ((0.12f * _e653) * _e571)) * _e576)) + ((_e568 * _e653) * _e571));
}
let _e662 = (*seed);
param_9 = (6f * _e662);
let _e664 = rot_f((&param_9));
o_1 = (_e664 * _e544);
let _e668 = (*seed);
let _e674 = o_1[1u];
o_1[1u] = (_e674 * (1f + ((1.1f * max(_e579, 0f)) * fract((_e668 * 57.3f)))));
let _e676 = o_1;
let _e677 = length(_e676);
let _e678 = (*seed);
let _e684 = o_1[1u];
let _e686 = o_1[0u];
let _e707 = ((((smoothstep(0.16f, 0.26f, (0.5f - abs((fract(((atan2(_e684, (_e686 + 0.00001f)) * 0.15915494f) * (9f + floor((9f * fract((_e678 * 31.7f))))))) - 0.5f)))) * smoothstep(0.08f, 0.2f, (0.5f - abs((fract((_e677 * 4f)) - 0.5f))))) * _e571) * step(_e677, 0.93f)) * step(0.2f, _e677));
let _e712 = (0.3f + (0.35f * clamp((0.5f + dot(_e544, vec2<f32>(-0.5f, 0.6f))), 0f, 1f)));
return (vec3((((_e712 + (0.4f * smoothstep(0.9f, 1f, _e677))) - ((0.75f * _e707) * _e712)) * _e576)) + (_e568 * _e707));
}
fn mwShell_f(S_1: ptr<function, vec3<f32>>, seed_1: ptr<function, f32>) -> vec3<f32> {
var param_10: vec3<f32>;
var param_11: f32;
var q_3: vec2<f32>;
var o_2: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var phi_6742_: vec3<f32>;
let _e545 = given.uOwn[7i];
if (_e545 != 0f) {
let _e547 = (*S_1);
param_10 = _e547;
let _e548 = (*seed_1);
param_11 = _e548;
let _e549 = mwOther_f((&param_10), (&param_11));
if (abs(_e545) > 0.3f) {
return _e549;
}
}
let _e552 = (*S_1);
let _e553 = _e552.xy;
q_3 = _e553;
let _e557 = sqrt((1f - min(dot(_e553, _e553), 1f)));
let _e558 = (*seed_1);
let _e560 = fract((_e558 * 31.7f));
let _e563 = vec3<f32>(_e552.x, _e552.y, _e557);
let _e564 = (6f * _e560);
let _e571 = q_3[0u];
let _e574 = q_3[1u];
let _e588 = (step(_e560, 0.3f) * smoothstep(0.57f, 0.6f, ((dot(_e563, normalize(vec3<f32>((_e564 - 1f), 0.75f, 0.8f))) + (0.1f * abs((fract(((_e571 * 2.3f) + (2f * abs((fract((_e574 * 1.7f)) - 0.5f))))) - 0.5f)))) - 0.025f)));
let _e592 = mix(_e563, vec3<f32>(_e552.x, _e552.y, -(_e557)), vec3(_e588));
if (_e560 > 0.6f) {
phi_6742_ = _e592.yxz;
} else {
phi_6742_ = _e592;
}
let _e596 = phi_6742_;
o_2 = _e596;
param_12 = 0.5f;
let _e597 = rot_f((&param_12));
let _e598 = o_2;
let _e600 = (_e597 * _e598.xy);
o_2[0u] = _e600.x;
o_2[1u] = _e600.y;
param_13 = 0.8f;
let _e605 = rot_f((&param_13));
let _e606 = o_2;
let _e608 = (_e605 * _e606.yz);
o_2[1u] = _e608.x;
o_2[2u] = _e608.y;
let _e613 = (7f + floor(_e564));
let _e614 = o_2[1u];
let _e618 = ((asin(clamp(_e614, -1f, 1f)) * 0.31830987f) * _e613);
param_14 = ((floor(_e618) + 0.5f) / _e613);
let _e623 = mwSq_f((&param_14));
let _e629 = o_2[2u];
let _e630 = o_2[0u];
let _e642 = (1f - smoothstep(0.28f, 0.36f, length((vec2<f32>(fract((((atan2(_e629, (_e630 + 0.00001f)) * 0.15915494f) + 0.5f) * max(floor(((2f * _e613) * (1f - (4f * _e623)))), 3f))), fract(_e618)) - vec2<f32>(0.5f, 0.5f)))));
let _e644 = (*S_1)[2u];
let _e647 = (smoothstep(0.012f, 0.035f, _e644) * smoothstep(0.05f, 0.4f, _e557));
param_15 = (1f - _e557);
let _e653 = mwSq_f((&param_15));
let _e665 = q_3[1u];
let _e671 = mwM;
let _e673 = mwM[0u];
let _e675 = mwM[1u];
let _e677 = mwM[2u];
let _e682 = given.uEnergy;
let _e686 = given.uKeys;
return (vec3(((mix(((0.2f + (0.42f * clamp(dot(_e563, vec3<f32>(-0.5f, 0.6f, 0.6f)), 0f, 1f))) + (0.7f * _e653)), (0.05f + (0.2f * clamp(dot(_e592, vec3<f32>(0.5f, -0.6f, -0.6f)), 0f, 1f))), _e588) * (1f - ((0.88f * _e642) * _e647))) * (0.12f + (0.88f * smoothstep(-1f, 0.4f, _e665))))) + (((((_e671 * max(_e673, max(_e675, _e677))) * (0.4f + _e682)) + (((vec3<f32>(1f, 0.9f, 0.7f) * _e686) * 0.4f) * step(0.5f, _e560))) * _e642) * _e647));
}
fn mwHeap_f(p_2: ptr<function, vec2<f32>>) {
var param_16: vec2<f32>;
var o_3: vec2<f32>;
var param_17: f32;
var param_18: f32;
var phi_6721_: i32;
var phi_4162_: bool;
var phi_6722_: i32;
var phi_6725_: i32;
var phi_6728_: f32;
var phi_6727_: f32;
mwS2_ = vec3<f32>(0f, 0f, 1f);
mwS1_ = vec3<f32>(0f, 0f, 1f);
mwI2_ = vec3<f32>(0f, 0f, 0f);
mwI1_ = vec3<f32>(0f, 0f, 0f);
phi_6721_ = 0i;
loop {
let _e539 = phi_6721_;
if (_e539 < 8i) {
let _e541 = f32(_e539);
let _e542 = (_e541 * 0.14285715f);
let _e544 = mix(0.05f, 0.3f, (_e542 * _e542));
let _e546 = (*p_2)[1u];
let _e549 = ((_e546 - mix(0.15f, -0.45f, _e542)) / _e544);
let _e551 = (*p_2)[0u];
let _e554 = ((_e551 / _e544) + (7.3f * _e541));
let _e556 = (abs(_e549) < 0.92f);
phi_4162_ = _e556;
if _e556 {
let _e558 = mwCov;
phi_4162_ = ((_e539 > 5i) || (_e558 < 1f));
}
let _e562 = phi_4162_;
phi_6722_ = select(0i, 1i, _e562);
loop {
let _e565 = phi_6722_;
if (_e565 > 0i) {
phi_6725_ = 0i;
loop {
let _e568 = phi_6725_;
if (_e568 < 2i) {
let _e573 = (floor((_e554 - 0.5f)) + f32(_e568));
param_16 = vec2<f32>(_e573, (_e541 + 0.5f));
let _e576 = hash21_f((&param_16));
let _e578 = fract((_e576 * 57.3f));
let _e582 = mwLots;
let _e587 = mwBare;
let _e591 = (((0.3f + ((0.27f * _e576) * _e576)) + (0.1f * _e582)) * smoothstep(0f, 0.3f, (((_e578 * 0.97f) + 0.3f) - (1.25f * _e587))));
let _e603 = max(_e591, 0.001f);
let _e605 = (vec2<f32>((((_e554 - _e573) - 0.5f) - (0.35f * (_e578 - 0.5f))), (_e549 - (0.6f * (fract((_e576 * 91f)) - 0.5f)))) / vec2(_e603));
let _e606 = length(_e605);
let _e609 = given.uOwn[7i];
phi_6728_ = _e606;
if (_e609 < 0f) {
param_17 = (3f * _e576);
let _e612 = rot_f((&param_17));
o_3 = abs((_e612 * _e605));
let _e616 = o_3[0u];
let _e619 = o_3[1u];
let _e622 = o_3[1u];
phi_6728_ = mix(_e606, (max(((_e616 * 0.866f) + (_e619 * 0.5f)), _e622) * 1.08f), max(-(_e609), 0f));
}
let _e629 = phi_6728_;
phi_6727_ = _e629;
if (_e609 > 0f) {
param_18 = (6f * _e576);
let _e632 = rot_f((&param_18));
phi_6727_ = length(((_e632 * _e605) * vec2<f32>(1f, (1f + ((1.1f * max(_e609, 0f)) * _e578)))));
}
let _e642 = phi_6727_;
let _e643 = mwPx;
let _e649 = (1f - smoothstep((1f - ((3f * _e643) / (_e544 * _e603))), 1f, _e642));
let _e650 = (_e649 > 0f);
if (_e650 && (_e539 < 6i)) {
let _e654 = mwI1_[0u];
mwI1_ = vec3<f32>(max(_e649, _e654), _e542, _e576);
mwS1_ = vec3<f32>(_e605.x, _e605.y, (_e591 * _e544));
}
if (_e650 && (_e539 > 5i)) {
let _e664 = mwI2_[0u];
mwI2_ = vec3<f32>(max(_e649, _e664), _e542, _e576);
mwS2_ = vec3<f32>(_e605.x, _e605.y, (_e591 * _e544));
}
continue;
} else {
break;
}
continuing {
phi_6725_ = (_e568 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6722_ = (_e565 - 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6721_ = (_e539 + 1i);
}
}
return;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e539 = (*p_3);
let _e540 = floor(_e539);
let _e541 = (*p_3);
let _e542 = fract(_e541);
f = ((_e542 * _e542) * (vec2<f32>(3f, 3f) - (_e542 * 2f)));
param_19 = _e540;
let _e547 = hash21_f((&param_19));
param_20 = (_e540 + vec2<f32>(1f, 0f));
let _e549 = hash21_f((&param_20));
let _e551 = f[0u];
param_21 = (_e540 + vec2<f32>(0f, 1f));
let _e554 = hash21_f((&param_21));
param_22 = (_e540 + vec2<f32>(1f, 1f));
let _e556 = hash21_f((&param_22));
let _e557 = f[0u];
let _e560 = f[1u];
return mix(mix(_e547, _e549, _e551), mix(_e554, _e556, _e557), _e560);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_23: vec2<f32>;
var param_24: f32;
var phi_6516_: f32;
var phi_6515_: f32;
var phi_6514_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6516_ = 0.5f;
phi_6515_ = 0f;
phi_6514_ = 0i;
loop {
let _e537 = phi_6516_;
let _e539 = phi_6515_;
let _e541 = phi_6514_;
local = _e539;
if (_e541 < 5i) {
let _e543 = (*p_4);
param_23 = _e543;
let _e544 = noise_f((&param_23));
param_24 = 0.5f;
let _e547 = rot_f((&param_24));
let _e548 = (*p_4);
(*p_4) = (((_e547 * _e548) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e537 * 0.5f);
local_2 = (_e539 + (_e537 * _e544));
continue;
} else {
break;
}
continuing {
let _e558 = local_1;
phi_6516_ = _e558;
let _e561 = local_2;
phi_6515_ = _e561;
phi_6514_ = (_e541 + 1i);
}
}
let _e555 = local;
return _e555;
}
fn mwAsh_f(p_5: ptr<function, vec2<f32>>, scr: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_4: vec2<f32>;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec3<f32>;
var param_29: f32;
var param_30: vec2<f32>;
var e: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var dir: vec2<f32>;
var param_40: f32;
var phi_6755_: vec3<f32>;
var phi_6751_: vec3<f32>;
var phi_6744_: vec3<f32>;
var phi_6746_: vec3<f32>;
var phi_6752_: vec3<f32>;
var phi_6747_: i32;
var phi_6781_: f32;
var local_3: vec3<f32>;
var phi_6757_: vec3<f32>;
var phi_6756_: i32;
var phi_6760_: vec4<f32>;
var phi_6764_: vec3<f32>;
var phi_6762_: i32;
var phi_5329_: bool;
var phi_6778_: f32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var phi_6759_: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
let _e554 = mwMist;
let _e556 = vec3(mix(0.01f, 0.52f, _e554));
let _e557 = mwRust;
let _e560 = mwFrost;
let _e562 = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.2f, 0.85f, 0.55f), vec3(_e557)), vec3<f32>(1.2f, 0.78f, 0.6f), vec3(_e560));
let _e563 = mwRust;
let _e566 = mwFrost;
let _e568 = mix(mix(vec3<f32>(0.96f, 1f, 1.03f), vec3<f32>(1.1f, 0.72f, 0.45f), vec3(_e563)), vec3<f32>(0.55f, 0.95f, 1.1f), vec3(_e566));
let _e571 = given.uOwn[7i];
phi_6755_ = _e562;
phi_6751_ = _e556;
phi_6744_ = _e568;
if (_e571 != 0f) {
let _e575 = given.uKind[4i];
let _e577 = abs(_e571);
let _e579 = vec3((0.85f * _e577));
let _e583 = given.uKind[2i];
let _e588 = given.uKind[1i];
let _e589 = mwMist;
phi_6755_ = mix(_e562, (_e575 * 1.5f), _e579);
phi_6751_ = mix(_e556, (_e588 * (0.06f + (0.8f * _e589))), vec3((0.8f * _e577)));
phi_6744_ = mix(_e568, (_e583 * 1.5f), _e579);
}
let _e597 = phi_6755_;
let _e599 = phi_6751_;
let _e601 = phi_6744_;
phi_6746_ = _e599;
if (_e571 > 0f) {
let _e603 = (*p_5);
let _e604 = (_e603 - vec2<f32>(-0.3f, 0.27f));
q_4 = _e604;
let _e605 = length(_e604);
param_25 = 0.6f;
let _e606 = rot_f((&param_25));
param_26 = (((_e606 * _e604) * 8f) + vec2<f32>(4f, 4f));
let _e610 = fbm_f((&param_26));
let _e611 = (0.3f * _e610);
let _e614 = mwMist;
let _e621 = max(_e571, 0f);
let _e628 = q_4[0u];
let _e633 = given.uPad;
let _e641 = (*p_5)[1u];
phi_6746_ = mix((_e599 + vec3(((0.09f * exp((-5f * max((_e605 - 0.27f), 0f)))) * _e621))), ((vec3(mix((0.16f + _e611), (0.62f + _e611), _e614)) * _e601) * ((1f + (_e628 * -1.2f)) + (0.4f * _e633))), vec3(((_e621 * (1f - smoothstep(0.267f, 0.273f, _e605))) * smoothstep(0.15f, 0.32f, _e641))));
}
let _e647 = phi_6746_;
let _e649 = (*p_5)[1u];
let _e653 = given.uTexture;
let _e657 = mwGrain;
let _e661 = (*p_5);
param_27 = _e661;
mwHeap_f((&param_27));
let _e663 = mwI2_[0u];
let _e664 = (_e663 > 0f);
let _e666 = mwI1_[0u];
let _e667 = mwI2_[0u];
phi_6752_ = vec3<f32>(0f, 0f, 0f);
phi_6747_ = select(0i, 1i, (max(_e666, _e667) > 0f));
loop {
let _e672 = phi_6752_;
let _e674 = phi_6747_;
local_3 = _e672;
local_5 = _e672;
if (_e674 > 0i) {
let _e676 = mwS2_;
let _e677 = mwS1_;
if _e664 {
let _e681 = mwI2_[2u];
phi_6781_ = _e681;
} else {
let _e683 = mwI1_[2u];
phi_6781_ = _e683;
}
let _e685 = phi_6781_;
param_28 = select(_e677, _e676, vec3(_e664));
param_29 = _e685;
let _e686 = mwShell_f((&param_28), (&param_29));
let _e688 = (*p_5);
param_30 = (_e688 + vec2<f32>(0.1f, 0.3f));
let _e690 = mwRing_f((&param_30));
local_7 = ((_e686 * _e601) * (1f + (2.2f * _e690)));
continue;
} else {
break;
}
continuing {
let _e982 = local_7;
phi_6752_ = _e982;
phi_6747_ = (_e674 - 1i);
}
}
let _e696 = given.uSpace;
let _e700 = mwI1_[1u];
let _e703 = given.uPad;
let _e709 = local_3;
let _e715 = mwI1_[0u];
param_31 = -0.25f;
let _e718 = rot_f((&param_31));
let _e719 = (*p_5);
let _e723 = given.uTime;
e = ((_e718 * (_e719 - vec2<f32>(0.64f, 0.06f))) / (vec2<f32>(0.125f, 0.08f) * (1f + (0.012f * sin((_e723 * 0.6f))))));
let _e731 = e[0u];
let _e737 = e[1u];
e[1u] = (_e737 * (1f - (0.06f * cos((_e731 * 9f)))));
let _e739 = e;
let _e743 = sqrt(max((1f - dot(_e739, _e739)), 0f));
let _e744 = e[0u];
let _e746 = e[1u];
let _e747 = e[1u];
let _e755 = fract((((_e744 * 2.2f) / sqrt((1f - (0.35f * min((_e746 * _e747), 1f))))) + 0.3f));
let _e759 = e[0u];
let _e763 = e[1u];
param_32 = (1f - min((((4f * _e755) * (1f - _e755)) * 1.6f), 1f));
let _e770 = mwSq_f((&param_32));
param_33 = clamp(dot(vec3<f32>((_e759 + (0.5f * (_e755 - 0.5f))), _e763, _e743), vec3<f32>(-0.55f, 0.6f, 0.5f)), 0f, 1f);
param_34 = _e743;
param_35 = _e770;
let _e771 = mwSem_f((&param_33), (&param_34), (&param_35));
let _e773 = e[1u];
let _e777 = mwPx;
let _e780 = e;
let _e785 = given.uOwn[6i];
phi_6757_ = mix(mix((_e647 + (_e601 * (((0.05f + (0.1f * _e653)) * (1f - smoothstep(-0.5f, 0.22f, _e649))) * _e657))), mix(_e599, (select(_e709, vec3<f32>(0.06f, 0.06f, 0.06f), vec3(_e664)) * 0.8f), vec3(clamp((smoothstep((-0.1f - (0.1f * _e696)), 0.95f, _e700) * (0.8f + (0.5f * _e703))), 0f, 1f))), vec3(_e715)), mix(_e599, ((_e597 * _e771) * smoothstep(-1f, 0.1f, _e773)), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((1f - (smoothstep((1f - (25f * _e777)), 1f, dot(_e780, _e780)) * (1f - max(_e785, 0f))))));
phi_6756_ = 0i;
loop {
let _e793 = phi_6757_;
let _e795 = phi_6756_;
local_6 = _e793;
local_10 = _e793;
if (_e795 < 3i) {
if (_e795 == 0i) {
phi_6760_ = vec4<f32>(-0.62f, -0.22f, -0.8f, 0.12f);
} else {
phi_6760_ = select(vec4<f32>(0.36f, -0.62f, 0.84f, -0.27f), vec4<f32>(0.8f, -0.2f, 0.42f, 0.03f), vec4((_e795 == 1i)));
}
let _e802 = phi_6760_;
let _e804 = mwCov;
phi_6764_ = _e793;
phi_6762_ = select(0i, 1i, ((_e795 == 2i) && (_e804 > 0f)));
loop {
let _e809 = phi_6764_;
let _e811 = phi_6762_;
local_4 = _e809;
if (_e811 > 0i) {
let _e813 = mwN;
let _e814 = mwR;
let _e817 = mwU;
let _e820 = mwB;
let _e826 = mwN;
let _e827 = mwV;
param_36 = clamp(dot(_e813, normalize((((-(_e814) * 0.6f) + (_e817 * 0.6f)) + (_e820 * 0.5f)))), 0f, 1f);
param_37 = clamp(dot(_e826, _e827), 0f, 1f);
let _e830 = mwBig;
param_38 = _e830;
let _e831 = mwSem_f((&param_36), (&param_37), (&param_38));
let _e832 = mwAo;
let _e834 = mwGrain;
let _e837 = ((_e831 * _e832) * (0.86f + (0.28f * _e834)));
let _e840 = given.uOwn[4i];
let _e841 = (_e840 < 0f);
phi_5329_ = _e841;
if !(_e841) {
phi_5329_ = (_e785 > 0f);
}
let _e845 = phi_5329_;
phi_6778_ = _e837;
if _e845 {
let _e846 = (*p_5);
param_39 = (_e846 + vec2<f32>(0.1f, 0.1f));
let _e848 = mwRing_f((&param_39));
phi_6778_ = (_e837 * (1f + (1.6f * _e848)));
}
let _e853 = phi_6778_;
let _e856 = mwQ[1u];
let _e860 = mwCov;
local_9 = mix(_e809, ((_e597 * _e853) * mix(0.35f, 1f, smoothstep(-0.7f, -0.2f, _e856))), vec3(_e860));
continue;
} else {
break;
}
continuing {
let _e993 = local_9;
phi_6764_ = _e993;
phi_6762_ = (_e811 - 1i);
}
}
let _e865 = _e802.xy;
let _e866 = (_e802.zw - _e865);
let _e867 = length(_e866);
let _e869 = (_e866 / vec2(_e867));
dir = _e869;
let _e870 = (*p_5);
let _e872 = dot((_e870 - _e865), _e869);
let _e873 = (_e872 / _e867);
let _e874 = (*p_5);
let _e877 = dir[1u];
let _e880 = dir[0u];
let _e882 = dot((_e874 - _e865), vec2<f32>(-(_e877), _e880));
let _e883 = (_e795 < 2i);
let _e887 = (select(0.034f, 0.022f, _e883) * (1f - (0.35f * _e873)));
let _e889 = (_e882 / max(_e887, 0.001f));
let _e896 = abs((fract(((_e889 * 0.7f) + (0.3f * f32(_e795)))) - 0.5f));
let _e902 = mwPx;
let _e903 = (1.2f * _e902);
let _e918 = (((1f - (_e896 * 0.12f)) - (0.05f * _e889)) - _e873);
let _e926 = ((((select(0.34f, 0.2f, _e883) * ((0.5f + ((0.5f * _e889) * _e889)) + (0.35f * abs((fract((_e872 * 45f)) - 0.5f))))) * (0.5f + (0.5f * _e873))) + (0.3f * (1f - smoothstep(0f, 0.03f, _e918)))) + (0.14f * smoothstep(0.75f, 1f, abs(_e889))));
let _e929 = mwMist;
let _e932 = (_e902 * -1.2f);
let _e941 = mwBare;
let _e946 = local_4;
local_8 = mix(_e946, (_e601 * mix(_e926, (0.4f + (0.6f * _e926)), _e929)), vec3((((smoothstep(_e932, _e903, (_e887 - abs(_e882))) * smoothstep(_e932, _e903, (_e918 * _e867))) * step(0f, _e873)) * (1f - _e941))));
continue;
} else {
break;
}
continuing {
let _e988 = local_8;
phi_6757_ = _e988;
phi_6756_ = (_e795 + 1i);
}
}
let _e1002 = local_10;
phi_6759_ = _e1002;
if _e664 {
let _e950 = local_5;
let _e952 = mwI2_[0u];
let _e955 = local_6;
phi_6759_ = mix(_e955, (_e950 * 0.55f), vec3(_e952));
}
let _e958 = phi_6759_;
let _e960 = given.uCue;
let _e963 = (*scr)[1u];
param_40 = (((_e963 - (0.72f * _e960)) + 0.55f) * 10f);
let _e968 = mwSq_f((&param_40));
return pow(clamp((_e958 * (1f + ((1.8f * _e960) * exp(-(_e968))))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.72f, 0.72f, 0.72f));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e534 = (*light);
(*light) = max(_e534, vec3<f32>(0f, 0f, 0f));
let _e536 = (*light);
let _e537 = (*light);
let _e541 = (*light);
(*light) = ((_e536 * (vec3<f32>(1f, 1f, 1f) + (_e537 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e541));
let _e544 = (*light);
return pow(_e544, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn mwDropCol_f(q_5: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var s: vec2<f32>;
let _e536 = (*q_5);
let _e537 = (*q_5);
let _e541 = sqrt(max((1f - dot(_e536, _e537)), 0f));
let _e542 = (*c_6);
let _e544 = normalize((vec2<f32>(0.46f, 0.3f) - _e542));
let _e545 = (*q_5);
s = (_e545 / vec2((0.3f + (0.7f * _e541))));
let _e551 = s[0u];
let _e554 = s[1u];
let _e560 = (*c_6)[0u];
let _e567 = mwPlain;
let _e569 = (*q_5);
let _e579 = mwSunC;
let _e581 = (*q_5);
let _e582 = (_e544 * 0.5f);
let _e584 = (*q_5);
let _e586 = dot((_e581 + _e582), (_e584 + _e582));
let _e592 = given.uPad;
let _e596 = given.uCue;
let _e605 = (*q_5);
let _e613 = mwSunC;
return (((mix(vec3<f32>(0.004f, 0.028f, 0.012f), (_e567 * 0.75f), vec3((clamp((0.4f - (0.75f * dot(_e569, _e544))), 0f, 1f) * (0.25f + (0.75f * smoothstep(0.2f, 0.8f, (0.5f + (0.5f * sin((((_e551 * 5f) + (1.5f * sin((_e554 * 1.5f)))) + (_e560 * 30f))))))))))) + (((vec3<f32>(1f, 0.85f, 0.5f) * _e579) * exp((_e586 * -8f))) * ((0.7f + (0.6f * _e592)) + (2.5f * _e596)))) * (0.15f + (0.85f * smoothstep(0f, 0.45f, _e541)))) + ((vec3<f32>(1f, 0.95f, 0.85f) * (1f - smoothstep(0.06f, 0.17f, length(((_e605 - (_e544 * 0.55f)) * vec2<f32>(1f, 1.4f)))))) * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e613)));
}
fn mwFlesh_f() -> vec3<f32> {
var param_41: vec2<f32>;
var n: vec3<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var phi_6577_: vec3<f32>;
let _e538 = mwR;
let _e540 = mwU;
let _e543 = mwB;
let _e547 = mwR;
let _e550 = mwU;
let _e553 = mwB;
let _e556 = normalize((((-(_e547) * 0.5f) + (_e550 * 0.6f)) + (_e553 * 0.7f)));
let _e558 = mwQ[0u];
let _e560 = mwQ[1u];
let _e562 = mwQ[2u];
let _e566 = (vec2<f32>(_e558, (_e560 - (0.6f * _e562))) * 15f);
let _e567 = floor(_e566);
param_41 = _e567;
let _e568 = hash21_f((&param_41));
let _e569 = mwGrain;
let _e582 = mwN;
let _e587 = normalize((_e582 + (vec3<f32>(1f, 0.3f, 0.3f) * (0.22f * (_e569 - 0.5f)))));
n = _e587;
let _e588 = mwV;
let _e590 = clamp(dot(_e587, _e588), 0f, 1f);
let _e591 = dot(_e587, normalize((((_e538 * 0.6f) + (_e540 * 0.75f)) - (_e543 * 0.3f))));
let _e594 = clamp(((_e591 + 0.4f) * 0.71428573f), 0f, 1f);
let _e598 = clamp((0.5f + (0.5f * dot(_e587, _e556))), 0f, 1f);
let _e599 = mwQ[1u];
let _e600 = smoothstep(-0.75f, -0.15f, _e599);
let _e603 = mwArm;
let _e606 = mix(mix(vec3<f32>(0.62f, 0.29f, 0.13f), vec3<f32>(0.7f, 0.42f, 0.22f), vec3(_e569)), vec3<f32>(0.75f, 0.2f, 0.07f), vec3((0.7f * _e603)));
let _e609 = given.uOwn[7i];
phi_6577_ = _e606;
if (_e609 != 0f) {
let _e613 = given.uKind[4i];
phi_6577_ = mix(_e606, (_e613 * (0.45f + (0.5f * _e569))), vec3((0.75f * abs(_e609))));
}
let _e622 = phi_6577_;
let _e625 = mwSunC;
let _e629 = mwSunC;
let _e633 = mwMist;
let _e639 = mwAo;
let _e640 = mwBig;
let _e645 = n[1u];
let _e653 = mwBig;
let _e660 = mwSunC;
param_42 = (1f - _e590);
let _e664 = mwSq_f((&param_42));
let _e670 = mwSunC;
let _e673 = n[1u];
let _e682 = mwSunC;
let _e685 = mwV;
param_43 = (1f / (1f + (30f * (1f - dot(_e587, normalize((_e556 + _e685)))))));
let _e693 = mwSq_f((&param_43));
param_44 = _e693;
let _e694 = mwSq_f((&param_44));
let _e697 = given.uTone;
let _e701 = given.uMic;
let _e705 = mwBig;
let _e708 = mwSunC;
let _e713 = mwBig;
let _e718 = mwSunC;
let _e720 = mwM;
let _e721 = mwM;
let _e725 = given.uEnergy;
return ((((((((_e622 * ((((vec3<f32>(2.3f, 1.84f, 1.035f) * _e594) * _e594) * _e625) + ((((vec3<f32>(0.09f, 0.17f, 0.13f) * _e598) * _e598) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e629 * 0.65f))) * (1f + (2f * _e633))))) * ((_e639 * (1f - (0.6f * _e640))) * (0.55f + (0.45f * clamp((0.6f + _e645), 0f, 1f))))) + (((_e622 * vec3<f32>(1f, 0.28f, 0.07f)) * (((0.3f * _e653) * _e594) + (0.16f * (1f - _e600)))) * _e660)) + ((((vec3<f32>(1f, 0.82f, 0.45f) * _e664) * clamp((_e591 + 0.5f), 0f, 1f)) * 1.6f) * _e670)) + ((((vec3<f32>(0.1f, 0.25f, 0.03f) * clamp((0.2f - _e673), 0f, 1f)) * 0.35f) * (1f - max(_e609, 0f))) * _e682)) + ((((vec3<f32>(0.9f, 0.95f, 0.85f) * _e694) * ((0.15f + (0.4f * _e697)) + (0.4f * _e701))) * (1f - _e705)) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e708 * 0.7f)))) + ((((_e622 * 0.05f) * _e718) + (((_e720 * _e721) * 0.5f) * _e725)) * ((((1f - smoothstep(0.2f, 0.34f, length((((_e566 - _e567) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e568, fract((_e568 * 57f))) - vec2<f32>(0.5f, 0.5f)) * 0.3f))))) * _e568) * (1f - _e713)) * _e590))) * mix(0.3f, 1f, _e600));
}
fn mwThinC_f(g: ptr<function, f32>, h_1: ptr<function, f32>) -> vec3<f32> {
let _e535 = (*g);
let _e538 = (*h_1);
let _e545 = (*g);
let _e546 = (*h_1);
let _e552 = mwRust;
let _e555 = (*g);
let _e556 = (*h_1);
let _e563 = mwFrost;
return mix(mix(mix(vec3<f32>(0.03f, 0.3f, 0.04f), vec3<f32>(0.6f, 0.74f, 0.03f), vec3(clamp(((0.1f + (0.95f * _e535)) + (0.5f * (_e538 - 0.5f))), 0f, 1f))), mix(vec3<f32>(0.3f, 0.05f, 0.02f), vec3<f32>(0.95f, 0.4f, 0.04f), vec3(clamp((_e545 + (0.5f * _e546)), 0f, 1f))), vec3(_e552)), mix(vec3<f32>(0.16f, 0.3f, 0.38f), vec3<f32>(0.75f, 0.85f, 0.82f), vec3(clamp((_e555 + (0.4f * (_e556 - 0.3f))), 0f, 1f))), vec3((0.85f * _e563)));
}
fn mwLeafCol_f(p_6: ptr<function, vec2<f32>>, g_1: ptr<function, f32>, l: ptr<function, vec4<f32>>, seed_2: ptr<function, f32>, L: ptr<function, f32>, fine: ptr<function, f32>) -> vec3<f32> {
var param_45: vec2<f32>;
var f_1: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
let _e546 = (*l)[2u];
let _e548 = (*l)[3u];
let _e550 = ((_e546 * _e548) * 86.95652f);
let _e551 = floor(_e550);
let _e553 = (*l)[1u];
let _e554 = (*L);
let _e558 = (((_e553 * _e554) * 40f) + (0.5f * _e551));
let _e561 = (*seed_2);
param_45 = (vec2<f32>(floor(_e558), _e551) + vec2(_e561));
let _e564 = hash21_f((&param_45));
let _e569 = abs((vec2<f32>(fract(_e558), fract(_e550)) - vec2<f32>(0.5f, 0.5f)));
f_1 = _e569;
let _e571 = f_1[1u];
let _e573 = f_1[0u];
let _e574 = f_1[1u];
let _e579 = (*fine);
let _e580 = (smoothstep(0.3f, 0.46f, max(_e571, (_e573 + (_e574 * 0.3f)))) * _e579);
let _e581 = (*l)[1u];
let _e583 = (*l)[2u];
let _e584 = (*l)[3u];
param_46 = ((_e583 * _e584) * 249.99998f);
let _e587 = mwSq_f((&param_46));
param_47 = _e587;
let _e588 = mwSq_f((&param_47));
let _e591 = (*l)[2u];
let _e593 = smoothstep(0.8f, 1f, abs(_e591));
let _e594 = (*l)[2u];
let _e597 = (*l)[2u];
let _e598 = (*l)[2u];
let _e605 = (*seed_2);
let _e608 = (*g_1);
param_48 = _e608;
param_49 = fract((_e605 * 0.39f));
let _e609 = mwThinC_f((&param_48), (&param_49));
let _e610 = mwSunC;
let _e613 = given.uPad;
let _e616 = (*g_1);
let _e622 = (*l)[1u];
let _e630 = (*fine);
let _e638 = (*g_1);
let _e642 = mwSunC;
let _e645 = given.uTexture;
let _e649 = mwFrost;
let _e656 = mwSunC;
let _e662 = mwM;
let _e663 = mwM;
let _e675 = (*fine);
let _e678 = given.uEnergy;
return ((((((((((_e609 * _e610) * (0.015f + ((1.1f + (0.8f * _e613)) * _e616))) * mix(0.5f, 1.15f, smoothstep(-0.06f, 0.06f, _e594))) * (0.6f + (0.55f * sqrt(max((1f - (_e597 * _e598)), 0f))))) * (0.12f + (0.88f * _e622))) * (1f + (0.4f * _e580))) * (0.82f + ((0.36f * _e564) * _e630))) * (1f - (0.65f * ((1f - _e581) / (1f + _e588))))) + (((((_e609 * _e593) * (0.04f + (0.4f * _e638))) * _e642) * (0.8f + (0.8f * _e645))) + (((vec3<f32>(0.6f, 0.75f, 0.8f) * _e649) * ((_e593 * 0.35f) + ((0.12f * _e564) * _e580))) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e656 * 0.7f))))) + (((((((_e662 * _e663) * (1f - _e580)) * (0.25f + ((0.75f * _e564) * _e564))) * (1f - smoothstep(0.1f, 0.55f, length(_e569)))) * _e675) * (0.4f + (1.2f * _e678))) * 1.3f));
}
fn mwLeaf_f(p_7: ptr<function, vec2<f32>>, base: ptr<function, vec2<f32>>, tip: ptr<function, vec2<f32>>, bow: ptr<function, f32>, W: ptr<function, f32>, soft: ptr<function, f32>) -> vec4<f32> {
var ab: vec2<f32>;
let _e540 = (*tip);
let _e541 = (*base);
let _e542 = (_e540 - _e541);
let _e543 = length(_e542);
let _e545 = (_e542 / vec2(_e543));
ab = _e545;
let _e546 = (*base);
let _e547 = (*p_7);
(*p_7) = (_e547 - _e546);
let _e549 = (*p_7);
let _e550 = dot(_e549, _e545);
let _e551 = (_e550 / _e543);
let _e552 = (*p_7);
let _e554 = ab[1u];
let _e557 = ab[0u];
let _e560 = (*bow);
let _e566 = (dot(_e552, vec2<f32>(-(_e554), _e557)) - ((((_e560 * _e543) * 4f) * _e551) * (1f - _e551)));
let _e567 = clamp(_e551, 0f, 1f);
let _e568 = (*W);
let _e578 = given.uTexture;
let _e585 = (*soft);
let _e589 = ((((_e568 * (0.5f + (2.8f * _e567))) * (1f - _e567)) * (1f - (0.3f * _e567))) * (1f + (((0.12f * _e578) * abs((fract((_e550 * 55f)) - 0.5f))) * step(_e585, 0.005f))));
let _e593 = (*soft);
return vec4<f32>((clamp((0.5f + ((0.5f * (_e589 - abs(_e566))) / _e593)), 0f, 1f) * step(_e551, 1f)), _e567, (_e566 / max(_e589, 0.001f)), _e589);
}
fn hash22_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_50: vec2<f32>;
var param_51: vec2<f32>;
let _e536 = (*p_8);
param_50 = _e536;
let _e537 = hash21_f((&param_50));
let _e538 = (*p_8);
param_51 = ((_e538 + vec2(_e537)) + vec2<f32>(17.3f, 17.3f));
let _e542 = hash21_f((&param_51));
return vec2<f32>(_e537, _e542);
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e534 = (*k_1);
(*k_1) = clamp(_e534, 0f, 4f);
let _e536 = (*k_1);
let _e538 = i32(floor(_e536));
let _e541 = given.uKind[_e538];
let _e546 = given.uKind[min((_e538 + 1i), 4i)];
let _e547 = (*k_1);
return mix(_e541, _e546, vec3(fract(_e547)));
}
fn mwStools_f(p_9: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>, g_2: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var c_7: vec2<f32>;
var q_6: vec2<f32>;
var param_52: f32;
var param_53: vec2<f32>;
var k_2: vec2<f32>;
var sh: vec2<f32>;
var param_54: vec2<f32>;
var phi_6575_: i32;
phi_6575_ = 0i;
loop {
let _e546 = phi_6575_;
if (_e546 < 7i) {
let _e549 = table_0[_e546];
m = _e549;
let _e550 = f32(_e546);
let _e552 = m[2u];
let _e555 = given.uOwn[7i];
let _e557 = max(-(_e555), 0f);
let _e558 = (_e552 * _e557);
let _e570 = given.uTime;
let _e576 = (_e549.xy + vec2<f32>((0.008f * sin(((_e570 * 0.23f) + _e550))), 0f));
c_7 = _e576;
let _e577 = (*p_9);
let _e580 = ((_e577 - _e576) / vec2(_e558));
q_6 = _e580;
let _e582 = q_6[0u];
if (abs(_e582) > 1.6f) {
continue;
}
param_52 = (1f + (fract((_e550 * 0.618f)) * 1.6f));
let _e589 = kindColour_f((&param_52));
let _e590 = (*col);
let _e592 = c_7[1u];
let _e594 = (*p_9)[1u];
let _e596 = c_7[1u];
let _e599 = clamp(((_e592 - _e594) / (_e596 + 0.55f)), 0f, 1f);
let _e601 = (*p_9)[0u];
let _e603 = c_7[0u];
let _e613 = (((_e601 - _e603) - (((select(-1f, 1f, ((_e546 - (i32(floor((f32(_e546) / f32(2i)))) * 2i)) == 0i)) * 0.1f) * _e599) * _e599)) / (_e558 * (0.13f + ((0.12f * _e599) * _e599))));
let _e614 = mwPx;
let _e618 = m[3u];
let _e620 = (((1.5f * _e614) / _e558) + (0.06f * _e618));
let _e622 = given.uTexture;
let _e626 = given.uKeys;
let _e628 = ((0.25f + (0.9f * _e622)) + (1.2f * _e626));
let _e636 = m[3u];
let _e639 = (*col);
(*col) = (_e639 + (((((_e589 * _e628) * 0.12f) * _e557) * exp((-3f * dot(_e580, _e580)))) * (1f - _e636)));
let _e642 = (*g_2);
let _e662 = (*p_9)[1u];
param_53 = vec2<f32>(((_e613 * 4f) + _e550), (_e662 * 12f));
let _e665 = noise_f((&param_53));
let _e668 = (*col);
let _e669 = (4f * _e620);
let _e675 = (*p_9)[1u];
let _e676 = c_7[1u];
(*col) = mix(_e668, (((mix(_e589, vec3<f32>(0.9f, 0.85f, 0.7f), vec3<f32>(0.6f, 0.6f, 0.6f)) * ((0.04f + (0.75f * _e642)) + ((0.3f * _e628) * exp((_e599 * -6f))))) * ((0.35f + (0.5f * clamp((1f - (_e613 * _e613)), 0f, 1f))) + (0.35f * _e613))) * mix(0.8f, 1.15f, _e665)), vec3(((1f - smoothstep((1f - _e669), (1f + _e669), abs(_e613))) * step(_e675, _e676))));
let _e681 = q_6[0u];
let _e683 = q_6[1u];
let _e688 = q_6[0u];
let _e689 = q_6[0u];
let _e690 = q_6[0u];
let _e702 = (*col);
let _e705 = (*g_2);
let _e711 = (1f - _e620);
let _e712 = (1f + _e620);
(*col) = mix(_e702, ((_e589 * ((0.1f + (0.55f * _e628)) + (0.3f * _e705))) * (0.45f + abs((fract(((_e688 / (0.25f + (0.75f * sqrt(max((1f - (_e689 * _e690)), 0f))))) * 9f)) - 0.5f)))), vec3((1f - smoothstep(_e711, _e712, length(vec2<f32>(_e681, ((_e683 + 0.02f) * 4.2f)))))));
let _e717 = q_6[0u];
let _e718 = q_6[1u];
let _e719 = q_6[0u];
let _e720 = q_6[0u];
let _e729 = ((_e718 + (0.12f * (1f - (_e719 * _e720)))) / (0.62f + (0.25f * fract((_e550 * 0.37f)))));
let _e730 = vec2<f32>(_e717, _e729);
k_2 = _e730;
let _e731 = length(_e730);
let _e735 = sqrt(max((1f - (_e731 * _e731)), 0f));
let _e737 = k_2[0u];
let _e742 = k_2[1u];
let _e745 = vec2(_e550);
let _e746 = ((vec2<f32>((_e737 / (0.35f + (0.65f * _e735))), _e742) * 3.2f) + _e745);
let _e747 = floor(_e746);
param_54 = (_e747 + _e745);
let _e749 = hash22_f((&param_54));
sh = _e749;
let _e758 = sh[0u];
let _e763 = (vec2<f32>(0.46f, 0.3f) - _e576);
let _e771 = clamp(((dot(vec3<f32>(_e717, _e729, _e735), normalize(vec3<f32>(_e763.x, _e763.y, 0.35f))) * 0.6f) + 0.4f), 0f, 1f);
let _e776 = (*g_2);
let _e783 = mwSunC;
let _e786 = (*g_2);
let _e789 = (1f - _e735);
let _e795 = (*col);
let _e799 = q_6[1u];
let _e800 = q_6[0u];
let _e801 = q_6[0u];
(*col) = mix(_e795, (((mix((_e589 * 0.85f), vec3<f32>(0.95f, 0.9f, 0.8f), vec3((0.8f * (((1f - smoothstep(0.26f, 0.32f, length((((_e746 - _e747) - vec2<f32>(0.35f, 0.35f)) - (_e749 * 0.3f))))) * step(0.35f, _e758)) * _e735)))) * (0.05f + (((0.25f + (1.2f * _e776)) * _e771) * _e771))) * mix(vec3<f32>(1f, 1f, 1f), _e783, vec3<f32>(0.7f, 0.7f, 0.7f))) + (((((_e589 * (0.5f + _e786)) * _e789) * _e789) * 0.5f) * _e771)), vec3(((1f - smoothstep(_e711, _e712, _e731)) * smoothstep(-(_e620), _e620, (_e799 + (0.1f * (1f - (_e800 * _e801))))))));
let _e810 = (*col);
let _e811 = m[3u];
(*col) = mix(_e810, _e590, vec3((_e811 * 0.55f)));
continue;
} else {
break;
}
continuing {
phi_6575_ = (_e546 + 1i);
}
}
let _e816 = (*col);
return _e816;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e534 = (*n_1);
return fract((sin((_e534 * 127.1f)) * 43758.547f));
}
fn mwBack_f(p_10: ptr<function, vec2<f32>>, g_3: ptr<function, f32>) -> vec3<f32> {
var q_7: vec2<f32>;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var phi_6574_: vec3<f32>;
var phi_6573_: vec3<f32>;
var phi_6572_: i32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
let _e542 = (*p_10);
let _e545 = length(((_e542 - vec2<f32>(0.46f, 0.3f)) * vec2<f32>(0.8f, 1f)));
let _e546 = mwGrain;
let _e549 = (0.2f + (1.6f * smoothstep(0.2f, 0.85f, _e546)));
let _e550 = mwRust;
let _e559 = mwSunC;
let _e564 = (*p_10)[0u];
let _e566 = (*p_10)[1u];
let _e582 = given.uPad;
let _e586 = mwSunC;
let _e589 = mwFrost;
let _e593 = (*g_3);
let _e597 = mwRust;
let _e601 = mwMist;
let _e604 = mix((((((mix(vec3<f32>(0.002f, 0.016f, 0.014f), mix(vec3<f32>(0.1f, 0.32f, 0.015f), vec3<f32>(0.4f, 0.16f, 0.03f), vec3(_e550)), vec3(exp((_e545 * -1.9f)))) * _e549) * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e559 * 0.7f))) * smoothstep(-1.2f, 0.5f, (_e564 + (0.6f * _e566)))) + (((vec3<f32>(1f, 0.85f, 0.2f) * ((2.2f * exp(((-(_e545) * _e545) * 14f))) + ((0.3f * exp((_e545 * -2.8f))) * _e549))) * (0.75f + (0.5f * _e582))) * _e586)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.65f, 0.85f, 1.1f), vec3(_e589))), ((vec3<f32>(0.5f, 0.62f, 0.52f) * (0.55f + (0.5f * _e593))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.1f, 0.95f, 0.85f), vec3(_e597))), vec3((_e601 * 0.85f)));
let _e607 = given.uOwn[7i];
phi_6574_ = _e604;
if (_e607 > 0f) {
let _e609 = (*p_10);
let _e610 = (_e609 - vec2<f32>(0.06f, 0.05f));
q_7 = _e610;
let _e611 = length(_e610);
param_55 = 0.6f;
let _e612 = rot_f((&param_55));
param_56 = (((_e612 * _e610) * 6f) + vec2<f32>(4f, 4f));
let _e616 = fbm_f((&param_56));
let _e619 = given.uKind[1i];
let _e624 = given.uKind[0i];
let _e627 = (*p_10)[1u];
let _e631 = (*p_10);
let _e633 = floor((_e631 * 26f));
param_57 = _e633;
let _e634 = hash21_f((&param_57));
let _e637 = given.uKind[3i];
let _e640 = (*p_10);
let _e661 = (*p_10)[1u];
let _e667 = given.uKind[2i];
let _e678 = q_7[1u];
let _e681 = (((mix(((_e667 * _e667) * 1.2f), vec3<f32>(1f, 1f, 1f), vec3<f32>(0.08f, 0.08f, 0.08f)) * (0.6f + (0.5f * _e616))) * (0.75f + (0.35f * _e582))) * (1f + (0.5f * _e678)));
let _e683 = (_e611 - 0.38f);
let _e694 = given.uHits;
let _e697 = (1f - _e694);
param_58 = ((_e683 - (0.3f * _e697)) * 28.571428f);
let _e701 = mwSq_f((&param_58));
param_59 = ((_e611 - (0.36f * _e697)) * 10f);
let _e712 = mwSq_f((&param_59));
let _e718 = mwSunC;
phi_6574_ = mix(_e604, ((mix(((mix(((_e619 * _e619) * 0.9f), ((_e624 * _e624) * 0.4f), vec3(smoothstep(-0.35f, 0.5f, _e627))) + ((((_e637 * step(0.8f, _e634)) * (1f - smoothstep(0.04f, 0.09f, length(((((_e640 * 26f) - _e633) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(((_e634 * 7f) - 5.6f), fract((_e634 * 91f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f)))))) * (0.3f + (0.7f * fract((_e634 * 41f))))) * smoothstep(-0.2f, 0.2f, _e661))) + ((_e667 * 0.35f) * exp((-3f * max(_e683, 0f))))), _e681, vec3((1f - smoothstep(0.377f, 0.383f, _e611)))) + ((((_e637 * _e694) * 0.7f) * exp(-(_e701))) + ((((_e681 * 0.5f) * _e694) * step(_e611, 0.38f)) * exp(-(_e712))))) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e718 * 0.65f))), vec3(max(_e607, 0f)));
}
let _e726 = phi_6574_;
let _e727 = (*p_10)[0u];
let _e730 = given.uTravel;
let _e732 = ((_e727 * 5.263158f) + (_e730 * 0.006f));
phi_6573_ = _e726;
phi_6572_ = 0i;
loop {
let _e734 = phi_6573_;
let _e736 = phi_6572_;
local_11 = _e734;
if (_e736 < 2i) {
let _e741 = (floor((_e732 - 0.5f)) + f32(_e736));
param_60 = ((_e741 - (floor((_e741 / 997f)) * 997f)) + 3.1f);
let _e747 = hash11_f((&param_60));
let _e748 = (*p_10)[1u];
let _e752 = ((_e748 + 0.6f) / (0.55f + (0.5f * _e747)));
let _e759 = (((_e732 - _e741) - 0.5f) - ((((_e747 - 0.5f) * 1.2f) * _e752) * _e752));
let _e764 = mwPlain;
let _e768 = (*g_3);
let _e770 = (*g_3);
let _e778 = mwMist;
local_12 = mix(_e734, mix((((_e764 * (0.6f + (0.8f * _e747))) * (0.012f + ((0.9f * _e768) * _e770))) * (0.7f + (0.4f * smoothstep(-0.1f, 0.1f, _e759)))), _e734, vec3((0.55f * _e778))), vec3((((0.8f * (1f - max(_e607, 0f))) * smoothstep(-0.14f, 0.14f, (((0.66f * (1f - _e752)) * (0.6f + _e752)) - abs(_e759)))) * (1f - smoothstep(0.9f, 1f, _e752)))));
continue;
} else {
break;
}
continuing {
let _e800 = local_12;
phi_6573_ = _e800;
phi_6572_ = (_e736 + 1i);
}
}
let _e796 = local_11;
return _e796;
}
fn mwGlow_f(p_11: ptr<function, vec2<f32>>) -> f32 {
let _e534 = (*p_11);
let _e536 = length((_e534 - vec2<f32>(0.46f, 0.3f)));
return exp((_e536 * -1.5f));
}
fn mwMoss_f(p_12: ptr<function, vec2<f32>>, scr_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_61: vec2<f32>;
var sway: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var cp: vec2<f32>;
var param_69: f32;
var L_1: vec4<f32>;
var F: vec4<f32>;
var l_1: vec4<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: vec4<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var dr: vec4<f32>;
var d: vec3<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var l_2: vec4<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: vec3<f32>;
var phi_6579_: vec3<f32>;
var phi_6578_: i32;
var local_13: vec3<f32>;
var phi_6587_: vec3<f32>;
var phi_6586_: vec3<f32>;
var phi_6580_: i32;
var phi_6655_: f32;
var phi_6657_: f32;
var phi_6633_: f32;
var phi_6631_: f32;
var phi_6629_: f32;
var phi_6627_: f32;
var phi_6581_: i32;
var phi_3423_: bool;
var phi_3433_: bool;
var phi_6634_: bool;
var phi_6635_: i32;
var phi_6710_: f32;
var phi_6700_: f32;
var phi_6690_: f32;
var phi_6680_: f32;
var phi_6640_: f32;
var phi_6642_: f32;
var phi_6643_: f32;
var phi_6646_: f32;
var phi_6705_: f32;
var phi_6685_: f32;
var phi_6714_: f32;
var phi_6694_: f32;
var phi_6583_: vec3<f32>;
var phi_6582_: i32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: vec3<f32>;
var phi_6588_: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var phi_6593_: vec3<f32>;
var phi_6590_: i32;
var phi_6592_: vec3<f32>;
var phi_6591_: i32;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
var phi_6599_: vec3<f32>;
var phi_6600_: f32;
var phi_6597_: i32;
var phi_6603_: vec3<f32>;
var phi_6604_: vec3<f32>;
var phi_6605_: vec3<f32>;
var phi_6609_: f32;
var phi_6617_: f32;
var phi_6613_: i32;
var local_24: f32;
var phi_6602_: vec3<f32>;
var phi_6601_: i32;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: vec3<f32>;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: vec3<f32>;
var local_41: vec3<f32>;
var local_42: f32;
var local_43: f32;
var local_44: vec3<f32>;
let _e580 = (*scr_1);
param_61 = _e580;
let _e581 = mwGlow_f((&param_61));
let _e583 = given.uTime;
let _e585 = sin((_e583 * 0.31f));
let _e586 = mwWalk;
let _e590 = given.uTravel;
let _e597 = given.uLow;
sway = vec2<f32>(((0.006f + (0.022f * _e586)) * sin((6.2831855f * fract((_e590 * 0.2f))))), ((0.006f + (0.012f * _e597)) * _e585));
param_62 = _e581;
param_63 = 0.5f;
let _e602 = mwThinC_f((&param_62), (&param_63));
let _e603 = mwSunC;
mwPlain = (_e602 * _e603);
let _e605 = mwCov;
phi_6579_ = vec3<f32>(0f, 0f, 0f);
phi_6578_ = select(0i, 1i, (_e605 < 1f));
loop {
let _e609 = phi_6579_;
let _e611 = phi_6578_;
local_13 = _e609;
local_27 = _e609;
if (_e611 > 0i) {
let _e613 = (*scr_1);
param_64 = _e613;
param_65 = _e581;
let _e614 = mwBack_f((&param_64), (&param_65));
local_26 = _e614;
continue;
} else {
break;
}
continuing {
let _e1197 = local_26;
phi_6579_ = _e1197;
phi_6578_ = (_e611 - 1i);
}
}
let _e618 = given.uOwn[7i];
let _e620 = mwCov;
let _e1202 = local_27;
phi_6587_ = _e1202;
if ((_e618 < 0f) && (_e620 < 1f)) {
let _e623 = (*p_12);
param_66 = _e623;
let _e625 = local_13;
param_67 = _e625;
param_68 = _e581;
let _e626 = mwStools_f((&param_66), (&param_67), (&param_68));
phi_6587_ = _e626;
}
let _e628 = phi_6587_;
phi_6586_ = _e628;
phi_6580_ = 0i;
loop {
let _e630 = phi_6586_;
let _e632 = phi_6580_;
local_20 = _e630;
local_21 = _e630;
if (_e632 < 3i) {
let _e634 = (_e632 == 0i);
if _e634 {
phi_6655_ = -0.24f;
} else {
phi_6655_ = select(0.46f, 0.34f, (_e632 == 1i));
}
let _e638 = phi_6655_;
if _e634 {
phi_6657_ = 0.36f;
} else {
phi_6657_ = select(0.26f, 0.41f, (_e632 == 1i));
}
let _e642 = phi_6657_;
let _e644 = (*p_12)[0u];
let _e647 = (*p_12)[1u];
let _e650 = (*p_12)[1u];
let _e655 = (*p_12)[1u];
let _e659 = (((_e644 - _e638) - ((0.1f * (_e647 - _e642)) * ((1f + _e650) - _e642))) - ((0.012f * (_e655 + 0.5f)) * _e585));
let _e661 = given.uKeys;
let _e663 = mwNight;
let _e665 = ((_e661 * 1.6f) + (0.9f * _e663));
let _e666 = mwBare;
let _e670 = (1f - max(_e666, max(-(_e618), 0f)));
let _e673 = mwSunC;
let _e683 = (*p_12)[1u];
param_69 = 0.8f;
let _e689 = rot_f((&param_69));
let _e691 = (*p_12)[1u];
let _e695 = (_e689 * vec2<f32>((_e659 - 0.028f), ((_e691 - _e642) + 0.004f)));
cp = _e695;
let _e697 = cp[0u];
let _e704 = length((_e695 / vec2<f32>(0.055f, (0.026f * (1f - (7f * clamp(_e697, -0.05f, 0.06f)))))));
let _e705 = cp[0u];
let _e706 = smoothstep(0.024f, 0.03f, _e705);
let _e708 = cp[1u];
let _e720 = mwSunC;
local_28 = mix((mix(_e630, (((vec3<f32>(0.42f, 0.04f, 0.012f) * (0.1f + _e581)) * _e673) * (1f + (0.8f * clamp((_e659 * 499.99997f), -1f, 1f)))), vec3((((1f - smoothstep(0.0035f, 0.0055f, abs(_e659))) * step(_e683, _e642)) * _e670))) + (((vec3<f32>(0.3f, 0.15f, 0.036f) * _e665) / vec3((1f + ((_e704 * _e704) * _e704)))) * _e670)), ((((mix(vec3<f32>(0.16f, 0.05f, 0.008f), vec3<f32>(1f, 0.5f, 0.05f), vec3(clamp((0.5f + (_e708 * 18f)), 0f, 1f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.15f, 0.3f), vec3(_e706))) * (0.1f + (1.3f * _e581))) * _e720) + (((vec3<f32>(1f, 0.55f, 0.16f) * _e665) * (1f - _e706)) * clamp((1f - ((0.6f * _e704) * _e704)), 0f, 1f))), vec3(((1f - smoothstep(0.94f, 1.06f, _e704)) * _e670)));
continue;
} else {
break;
}
continuing {
let _e1205 = local_28;
phi_6586_ = _e1205;
phi_6580_ = (_e632 + 1i);
}
}
L_1 = vec4<f32>(0f, 0f, 0f, 0f);
F = vec4<f32>(0f, 0f, 0f, 0f);
phi_6633_ = 1f;
phi_6631_ = 1f;
phi_6629_ = 0f;
phi_6627_ = 0f;
phi_6581_ = 0i;
loop {
let _e746 = phi_6633_;
let _e748 = phi_6631_;
let _e750 = phi_6629_;
let _e752 = phi_6627_;
let _e754 = phi_6581_;
local_14 = _e752;
local_15 = _e750;
local_16 = _e748;
local_17 = _e746;
local_18 = _e750;
if (_e754 < 7i) {
let _e756 = (_e754 > 3i);
if _e756 {
let _e758 = (*p_12)[1u];
let _e759 = (_e758 < 0f);
phi_3423_ = _e759;
if _e759 {
phi_3423_ = (_e618 < 0.99f);
}
let _e762 = phi_3423_;
phi_6634_ = _e762;
} else {
let _e763 = mwCov;
let _e764 = (_e763 < 1f);
phi_3433_ = _e764;
if _e764 {
phi_3433_ = (abs(_e618) < 0.99f);
}
let _e768 = phi_3433_;
phi_6634_ = _e768;
}
let _e770 = phi_6634_;
phi_6635_ = select(0i, 1i, _e770);
phi_6710_ = _e746;
phi_6700_ = _e748;
phi_6690_ = _e750;
phi_6680_ = _e752;
loop {
let _e773 = phi_6635_;
let _e775 = phi_6710_;
let _e777 = phi_6700_;
let _e779 = phi_6690_;
let _e781 = phi_6680_;
local_29 = _e775;
local_30 = _e777;
local_31 = _e779;
local_32 = _e781;
if (_e773 > 0i) {
let _e784 = table_1[_e754];
let _e785 = _e784.xy;
let _e787 = table_1[_e754];
if _e756 {
let _e799 = sway[0u];
phi_6640_ = _e799;
} else {
let _e801 = sway[1u];
phi_6640_ = _e801;
}
let _e803 = phi_6640_;
let _e806 = (_e787.zw + vec2<f32>((select(-1f, 1f, ((_e754 - (i32(floor((f32(_e754) / f32(2i)))) * 2i)) == 0i)) * _e803), 0f));
let _e809 = table_2[_e754][1u];
let _e810 = mwLots;
if ((_e754 - (i32(floor((f32(_e754) / f32(3i)))) * 3i)) == 0i) {
phi_6642_ = 0f;
} else {
let _e821 = mwBare;
phi_6642_ = (0.93f * _e821);
}
let _e824 = phi_6642_;
if _e756 {
phi_6643_ = max(_e618, 0f);
} else {
phi_6643_ = max(max(_e618, 0f), max(-(_e618), 0f));
}
let _e833 = phi_6643_;
if (_e754 < 2i) {
let _e838 = given.uSpace;
phi_6646_ = (0.003f + (0.006f * _e838));
} else {
let _e841 = mwPx;
phi_6646_ = (1.2f * _e841);
}
let _e844 = phi_6646_;
let _e845 = (*p_12);
param_70 = _e845;
param_71 = _e785;
param_72 = _e806;
let _e848 = table_2[_e754][0u];
param_73 = _e848;
param_74 = ((_e809 * ((1f + (0.4f * _e810)) - _e824)) * (1f - _e833));
param_75 = _e844;
let _e849 = mwLeaf_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
l_1 = _e849;
let _e851 = l_1[0u];
phi_6705_ = _e777;
phi_6685_ = _e781;
if ((_e851 > 0.01f) && _e756) {
F = _e849;
phi_6705_ = length((_e806 - _e785));
phi_6685_ = f32(_e754);
}
let _e858 = phi_6705_;
let _e860 = phi_6685_;
let _e861 = l_1[0u];
local_34 = _e858;
local_36 = _e860;
phi_6714_ = _e775;
phi_6694_ = _e779;
if ((_e861 > 0.01f) && !(_e756)) {
L_1 = _e849;
phi_6714_ = length((_e806 - _e785));
phi_6694_ = f32(_e754);
}
let _e869 = phi_6714_;
let _e871 = phi_6694_;
local_33 = _e869;
local_35 = _e871;
continue;
} else {
break;
}
continuing {
phi_6635_ = (_e773 - 1i);
let _e1228 = local_33;
phi_6710_ = _e1228;
let _e1231 = local_34;
phi_6700_ = _e1231;
let _e1234 = local_35;
phi_6690_ = _e1234;
let _e1237 = local_36;
phi_6680_ = _e1237;
}
}
continue;
} else {
break;
}
continuing {
let _e1211 = local_29;
phi_6633_ = _e1211;
let _e1214 = local_30;
phi_6631_ = _e1214;
let _e1217 = local_31;
phi_6629_ = _e1217;
let _e1220 = local_32;
phi_6627_ = _e1220;
phi_6581_ = (_e754 + 1i);
}
}
let _e875 = F[0u];
let _e876 = (_e875 > 0.02f);
let _e878 = L_1[0u];
let _e879 = F[0u];
phi_6583_ = vec3<f32>(0f, 0f, 0f);
phi_6582_ = select(0i, 1i, (max(_e878, _e879) > 0f));
loop {
let _e884 = phi_6583_;
let _e886 = phi_6582_;
local_19 = _e884;
if (_e886 > 0i) {
let _e888 = F;
let _e889 = L_1;
let _e893 = local_14;
let _e895 = local_15;
let _e898 = local_16;
let _e900 = local_17;
let _e903 = local_18;
let _e907 = (*p_12);
param_76 = _e907;
param_77 = _e581;
param_78 = select(_e889, _e888, vec4(_e876));
param_79 = select(_e895, _e893, _e876);
param_80 = select(_e900, _e898, _e876);
param_81 = select(0.5f, 1f, (_e876 || (_e903 > 1.5f)));
let _e908 = mwLeafCol_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
local_37 = _e908;
continue;
} else {
break;
}
continuing {
let _e1248 = local_37;
phi_6583_ = _e1248;
phi_6582_ = (_e886 - 1i);
}
}
let _e910 = (*p_12);
param_82 = (_e910 - vec2<f32>(0.56f, -0.28f));
let _e912 = mwRing_f((&param_82));
let _e916 = local_19;
let _e917 = (_e916 * (1f + (1.6f * _e912)));
if _e876 {
let _e918 = mwPlain;
phi_6588_ = ((_e918 * _e581) * 0.4f);
} else {
phi_6588_ = _e917;
}
let _e922 = phi_6588_;
let _e924 = local_20;
let _e927 = L_1[0u];
let _e930 = local_21;
let _e932 = mwCov;
phi_6593_ = mix(_e930, (_e922 + (_e924 * 0.2f)), vec3(_e927));
phi_6590_ = select(0i, 1i, (_e932 > 0f));
loop {
let _e936 = phi_6593_;
let _e938 = phi_6590_;
local_39 = _e936;
if (_e938 > 0i) {
let _e940 = mwFlesh_f();
let _e941 = mwCov;
local_38 = mix(_e936, _e940, vec3(_e941));
continue;
} else {
break;
}
continuing {
let _e1261 = local_38;
phi_6593_ = _e1261;
phi_6590_ = (_e938 - 1i);
}
}
let _e946 = (*p_12)[0u];
let _e951 = abs((fract(((_e946 * 2.3f) + 0.15f)) - 0.5f));
let _e952 = (*p_12)[0u];
let _e958 = abs((fract(((_e952 * 31f) + (3f * _e951))) - 0.5f));
let _e959 = (*p_12)[0u];
let _e967 = max(_e618, 0f);
let _e971 = (*p_12)[1u];
let _e972 = ((((-0.395f + (0.11f * smoothstep(0f, 0.36f, _e959))) + (0.1f * (0.25f - (_e951 * _e951)))) + (0.025f * _e967)) - _e971);
let _e1265 = local_39;
phi_6592_ = _e1265;
phi_6591_ = select(0i, 1i, (_e972 > -0.02f));
loop {
let _e976 = phi_6592_;
let _e978 = phi_6591_;
local_22 = _e976;
local_23 = _e976;
local_41 = _e976;
if (_e978 > 0i) {
let _e980 = (*p_12);
param_83 = (_e980 * vec2<f32>(70f, 45f));
let _e982 = noise_f((&param_83));
let _e985 = mwPlain;
let _e988 = given.uKind[1i];
let _e991 = mwSunC;
local_40 = mix(_e976, ((((mix(_e985, (((_e988 * 0.5f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e991), vec3(_e967)) * (0.1f + (0.9f * _e581))) * (1f - (0.85f * clamp((_e972 * 9f), 0f, 1f)))) * (0.35f + (0.9f * _e982))) * (1f + (0.8f * _e958))), vec3(smoothstep(-0.006f, 0.006f, (_e972 - ((0.022f * (1f - _e958)) * _e982)))));
continue;
} else {
break;
}
continuing {
let _e1267 = local_40;
phi_6592_ = _e1267;
phi_6591_ = (_e978 - 1i);
}
}
let _e1273 = local_41;
phi_6599_ = _e1273;
if _e876 {
let _e1017 = local_22;
let _e1020 = F[0u];
let _e1023 = local_23;
phi_6599_ = mix(_e1023, ((_e917 * 0.9f) + (_e1017 * 0.12f)), vec3(_e1020));
}
let _e1026 = phi_6599_;
dr = vec4<f32>(0f, 0f, 1f, 9f);
phi_6600_ = 0f;
phi_6597_ = 0i;
loop {
let _e1028 = phi_6600_;
let _e1030 = phi_6597_;
local_24 = _e1028;
if (_e1030 < 5i) {
if (_e1030 == 0i) {
phi_6605_ = vec3<f32>(0.56f, -0.28f, 0.085f);
} else {
if (_e1030 == 1i) {
phi_6604_ = vec3<f32>(-0.42f, -0.185f, 0.03f);
} else {
if (_e1030 == 2i) {
phi_6603_ = vec3<f32>(0.06f, -0.185f, 0.026f);
} else {
phi_6603_ = select(vec3<f32>(0.79f, 0.4f, 0.035f), vec3<f32>(0.665f, 0.235f, 0.034f), vec3((_e1030 == 3i)));
}
let _e1039 = phi_6603_;
phi_6604_ = _e1039;
}
let _e1041 = phi_6604_;
phi_6605_ = _e1041;
}
let _e1043 = phi_6605_;
d = _e1043;
let _e1044 = mwBare;
let _e1046 = mwLots;
let _e1050 = d[2u];
d[2u] = (_e1050 * ((1f - _e1044) + (0.7f * _e1046)));
if ((_e618 != 0f) && (_e1030 != 4i)) {
if (_e1030 == 3i) {
phi_6609_ = max(-(_e618), 0f);
} else {
phi_6609_ = 0f;
}
let _e1059 = phi_6609_;
let _e1062 = d[2u];
d[2u] = (_e1062 * (1f - max(_e967, _e1059)));
}
if (_e1030 == 3i) {
let _e1070 = d;
let _e1072 = (_e1070.xy + (vec2<f32>(0.008f, -0.12f) * (0.5f - (0.5f * cos((_e583 * 0.06f))))));
d[0u] = _e1072.x;
d[1u] = _e1072.y;
}
if (_e1030 == 4i) {
let _e1079 = given.uHits;
let _e1080 = (1f - _e1079);
let _e1084 = d[1u];
d[1u] = (_e1084 - ((0.8f * _e1080) * _e1080));
let _e1087 = d[2u];
d[2u] = (_e1087 * smoothstep(0f, 0.3f, _e1079));
}
let _e1089 = (*p_12);
let _e1090 = d;
let _e1094 = d[2u];
let _e1096 = (length((_e1089 - _e1090.xy)) / max(_e1094, 0.001f));
let _e1098 = dr[3u];
if (_e1096 < _e1098) {
let _e1100 = d;
dr = vec4<f32>(_e1100.x, _e1100.y, _e1100.z, _e1096);
}
let _e1106 = given.uCue;
phi_6617_ = _e1028;
phi_6613_ = select(0i, 1i, (_e1106 > 0f));
loop {
let _e1110 = phi_6617_;
let _e1112 = phi_6613_;
local_42 = _e1110;
if (_e1112 > 0i) {
let _e1114 = (*p_12);
let _e1115 = d;
let _e1118 = d[2u];
let _e1121 = d[2u];
let _e1125 = (((_e1114 - _e1115.xy) + (vec2<f32>(0.9f, 1.1f) * _e1118)) / vec2(((2f * _e1121) + 0.001f)));
param_84 = (1.5f * dot(_e1125, _e1125));
let _e1128 = mwSq_f((&param_84));
local_43 = (_e1110 + (1f / (1f + _e1128)));
continue;
} else {
break;
}
continuing {
let _e1284 = local_43;
phi_6617_ = _e1284;
phi_6613_ = (_e1112 - 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1276 = local_42;
phi_6600_ = _e1276;
phi_6597_ = (_e1030 + 1i);
}
}
let _e1135 = local_24;
let _e1138 = given.uCue;
let _e1143 = dr[3u];
phi_6602_ = (_e1026 + (((_e1026 * _e1135) * _e1138) * vec3<f32>(3f, 2.4f, 1.2f)));
phi_6601_ = select(0i, 1i, (_e1143 < 1f));
loop {
let _e1147 = phi_6602_;
let _e1149 = phi_6601_;
local_25 = _e1147;
if (_e1149 > 0i) {
let _e1151 = (*p_12);
let _e1152 = dr;
let _e1153 = _e1152.xy;
let _e1156 = dr[2u];
param_85 = ((_e1151 - _e1153) / vec2(max(_e1156, 0.001f)));
param_86 = _e1153;
let _e1160 = mwDropCol_f((&param_85), (&param_86));
let _e1161 = mwPx;
let _e1163 = dr[2u];
let _e1167 = dr[3u];
local_44 = mix(_e1147, _e1160, vec3((1f - smoothstep((1f - ((3f * _e1161) / max(_e1163, 0.001f))), 1f, _e1167))));
continue;
} else {
break;
}
continuing {
let _e1289 = local_44;
phi_6602_ = _e1289;
phi_6601_ = (_e1149 - 1i);
}
}
let _e1173 = (*p_12);
param_87 = _e1173;
param_88 = vec2<f32>(-1.22f, -0.8f);
param_89 = vec2<f32>(-0.62f, 0.6f);
param_90 = -0.1f;
param_91 = 0.22f;
param_92 = 0.04f;
let _e1174 = mwLeaf_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
l_2 = _e1174;
let _e1175 = mwPlain;
let _e1178 = l_2[2u];
let _e1184 = l_2[0u];
let _e1189 = local_25;
param_93 = max(((mix(_e1189, (vec3<f32>(0.002f, 0.009f, 0.005f) + ((_e1175 * 0.2f) * smoothstep(0.2f, 1f, -(_e1178)))), vec3((_e1184 * (1f - _e967)))) * 1.3f) - vec3<f32>(0.004f, 0.004f, 0.004f)), vec3<f32>(0f, 0f, 0f));
let _e1194 = screenOf_f((&param_93));
return _e1194;
}
fn piece_f(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_398_: bool;
var phi_405_: bool;
var phi_412_: bool;
let _e535 = (*uv_1)[0u];
let _e536 = (_e535 < 0f);
phi_398_ = _e536;
if !(_e536) {
let _e538 = (*uv_1)[0u];
phi_398_ = (_e538 > 1f);
}
let _e541 = phi_398_;
phi_405_ = _e541;
if !(_e541) {
let _e544 = (*uv_1)[1u];
phi_405_ = (_e544 < 0f);
}
let _e547 = phi_405_;
phi_412_ = _e547;
if !(_e547) {
let _e550 = (*uv_1)[1u];
phi_412_ = (_e550 > 1f);
}
let _e553 = phi_412_;
if _e553 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e554 = (*uv_1);
let _e555 = textureSample(uMapT, uMapS, _e554);
return _e555;
}
fn smin_f(a_1: ptr<function, f32>, b: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e536 = (*b);
let _e537 = (*a_1);
let _e540 = (*k_3);
let _e543 = clamp((0.5f + ((0.5f * (_e536 - _e537)) / _e540)), 0f, 1f);
let _e544 = (*b);
let _e545 = (*a_1);
let _e547 = (*k_3);
return (mix(_e544, _e545, _e543) - ((_e547 * _e543) * (1f - _e543)));
}
fn mwSpine_f(a_2: ptr<function, f32>) -> f32 {
let _e534 = (*a_2);
let _e537 = clamp(((0.45f - _e534) * 0.77f), 0f, 1f);
let _e538 = mwBase;
let _e539 = mwBow;
let _e540 = (*a_2);
let _e542 = (*a_2);
let _e545 = mwRear;
return ((_e538 - ((_e539 * _e540) * _e542)) + (((_e545 * 0.75f) * _e537) * _e537));
}
fn mwMap_f(q_8: ptr<function, vec3<f32>>) -> f32 {
var param_94: f32;
var d_1: vec3<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var l_3: vec4<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var k_4: vec3<f32>;
var phi_6518_: f32;
var phi_6517_: i32;
var phi_6521_: f32;
var phi_6519_: i32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
let _e548 = (*q_8)[0u];
let _e549 = mwLen;
let _e551 = mwLen;
let _e553 = clamp(_e548, (-0.8f * _e549), (0.64f * _e551));
param_94 = _e553;
let _e554 = mwSpine_f((&param_94));
let _e555 = mwLen;
let _e556 = (_e553 / _e555);
let _e557 = (*q_8);
let _e559 = (_e557 - vec3<f32>(_e553, _e554, 0f));
d_1 = _e559;
let _e561 = (*q_8)[0u];
let _e562 = mwLen;
let _e565 = d_1[1u];
let _e567 = d_1[1u];
let _e572 = ((((_e561 / _e562) + ((0.15f * _e565) * (1f - _e567))) * 2.35f) + 0.28f);
let _e573 = fract(_e572);
let _e576 = ((4f * _e573) * (1f - _e573));
let _e578 = d_1[1u];
let _e581 = d_1[2u];
let _e590 = fract(((3f * _e572) + abs((fract((((_e578 * 1.6f) + (_e581 * 0.8f)) + (0.5f * _e572))) - 0.5f))));
let _e594 = (*q_8)[0u];
let _e595 = mwLen;
let _e597 = smoothstep(-0.94f, -0.75f, (_e594 / _e595));
param_95 = (1f - min((_e576 * 1.3f), 1f));
let _e601 = mwSq_f((&param_95));
param_96 = _e601;
let _e602 = mwSq_f((&param_96));
let _e603 = (_e602 * _e597);
param_97 = (1f - min((((4f * _e590) * (1f - _e590)) * 1.7f), 1f));
let _e607 = mwSq_f((&param_97));
let _e608 = d_1[1u];
let _e613 = ((_e607 * clamp((0.85f - (1.8f * _e608)), 0f, 1f)) * _e576);
let _e620 = mwGirth;
let _e623 = mwThin;
let _e628 = mwThin;
let _e633 = mwArm;
let _e637 = d_1[1u];
mwFold = (_e603 + (0.35f * _e613));
let _e650 = (*q_8);
let _e651 = mwSn;
let _e655 = (*q_8)[0u];
let _e657 = mwSn[0u];
param_98 = (length(_e559) - ((((0.26f + (0.2f * smoothstep(-0.95f, -0.15f, _e556))) - (0.07f * smoothstep(0.25f, 0.7f, _e556))) * _e620) + ((((0.035f * _e576) - ((0.05f - (0.025f * _e623)) * _e603)) - ((0.018f * (1f - _e628)) * _e613)) + (((((_e633 * 0.2f) * (_e573 - 0.5f)) * clamp((0.6f + (2.2f * _e637)), 0f, 1f)) * _e597) * (1f - _e603)))));
param_99 = ((length((_e650 - _e651)) - 0.1f) - (0.06f * clamp((_e655 - _e657), 0f, 1f)));
param_100 = 0.17f;
let _e662 = smin_f((&param_98), (&param_99), (&param_100));
let _e663 = (*q_8);
let _e664 = mwSn;
let _e671 = (*q_8)[1u];
phi_6518_ = max(_e662, (0.042f - length(((_e663 - _e664) + vec3<f32>(0.105f, 0f, 0f)))));
phi_6517_ = select(0i, 1i, (_e671 < (_e554 + 0.1f)));
loop {
let _e676 = phi_6518_;
let _e678 = phi_6517_;
local_45 = _e676;
if (_e678 > 0i) {
let _e681 = (*q_8)[2u];
let _e682 = abs(_e681);
let _e683 = (*q_8)[2u];
let _e685 = mwAx;
let _e686 = mwBx;
let _e687 = vec4(step(0f, _e683));
let _e688 = mix(_e685, _e686, _e687);
let _e689 = mwAy;
let _e690 = mwBy;
let _e691 = mix(_e689, _e690, _e687);
let _e692 = mwAz;
let _e693 = mwBz;
let _e694 = mix(_e692, _e693, _e687);
let _e695 = (*q_8)[0u];
let _e696 = mwHx;
let _e698 = (vec4(_e695) - _e696);
let _e699 = (*q_8)[1u];
let _e700 = mwHy;
let _e702 = (vec4(_e699) - _e700);
let _e703 = mwHz;
let _e705 = (vec4(_e682) - _e703);
let _e706 = mwHx;
let _e707 = (_e688 - _e706);
let _e708 = mwHy;
let _e709 = (_e691 - _e708);
let _e710 = mwHz;
let _e711 = (_e694 - _e710);
let _e724 = clamp(((((_e698 * _e707) + (_e702 * _e709)) + (_e705 * _e711)) / ((((_e707 * _e707) + (_e709 * _e709)) + (_e711 * _e711)) + vec4<f32>(0.001f, 0.001f, 0.001f, 0.001f))), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e726 = (_e698 - (_e707 * _e724));
let _e728 = (_e702 - (_e709 * _e724));
let _e730 = (_e705 - (_e711 * _e724));
let _e746 = mwThin;
let _e749 = (((sqrt((((_e726 * _e726) + (_e728 * _e728)) + (_e730 * _e730))) - vec4<f32>(0.19f, 0.19f, 0.19f, 0.19f)) + ((vec4<f32>(0.085f, 0.085f, 0.085f, 0.085f) + (abs((fract((_e724 * 4.5f)) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f))) * 0.022f)) * _e724)) + vec4((0.045f * _e746)));
l_3 = _e749;
let _e751 = l_3[0u];
let _e753 = l_3[1u];
let _e756 = l_3[2u];
let _e758 = l_3[3u];
let _e760 = min(min(_e751, _e753), min(_e756, _e758));
param_101 = _e676;
param_102 = _e760;
param_103 = 0.1f;
let _e761 = smin_f((&param_101), (&param_102), (&param_103));
let _e764 = select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (_e749 == vec4(_e760)));
let _e765 = dot(_e764, _e691);
let _e767 = max(dot(_e764, vec4<f32>(1f, 1f, 1f, 1f)), 1f);
let _e770 = (*q_8)[1u];
phi_6521_ = min(_e761, 0.3f);
phi_6519_ = select(0i, 1i, (_e770 < ((_e765 / _e767) + 0.25f)));
loop {
let _e775 = phi_6521_;
let _e777 = phi_6519_;
local_46 = _e775;
if (_e777 > 0i) {
let _e779 = (*q_8)[0u];
let _e782 = (*q_8)[1u];
k_4 = (vec3<f32>((_e779 - dot(_e764, _e688)), (_e782 - _e765), (_e682 - dot(_e764, _e694))) / vec3(_e767));
let _e790 = k_4[0u];
k_4[0u] = abs((abs((_e790 + 0.02f)) - 0.035f));
let _e795 = k_4;
let _e796 = (_e795 - vec3<f32>(0f, -0.06f, 0.02f));
k_4 = _e796;
let _e799 = clamp((dot(_e796, vec3<f32>(0.03f, -0.12f, 0.06f)) * 52.910053f), 0f, 1f);
local_47 = min(_e775, (length((_e796 - (vec3<f32>(0.03f, -0.12f, 0.06f) * _e799))) - (0.018f * (1f - (0.6f * _e799)))));
continue;
} else {
break;
}
continuing {
let _e818 = local_47;
phi_6521_ = _e818;
phi_6519_ = (_e777 - 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e814 = local_46;
phi_6518_ = _e814;
phi_6517_ = (_e678 - 1i);
}
}
let _e811 = local_45;
return _e811;
}
fn mwLook_f(q_9: ptr<function, vec2<f32>>, th: ptr<function, f32>, ps: ptr<function, f32>, pix: ptr<function, f32>) {
var param_104: vec3<f32>;
var phi_6548_: f32;
var phi_6533_: vec3<f32>;
var phi_6530_: f32;
var phi_6525_: f32;
var phi_6523_: i32;
var phi_6522_: i32;
var phi_6524_: vec3<f32>;
var phi_6526_: vec3<f32>;
var phi_6546_: f32;
var phi_6544_: f32;
var phi_1467_: bool;
var phi_6554_: i32;
var phi_6569_: f32;
var phi_6564_: vec3<f32>;
var phi_6561_: f32;
var phi_6557_: f32;
var phi_6553_: i32;
var local_48: f32;
var local_49: vec3<f32>;
var local_50: f32;
var local_51: f32;
var local_52: i32;
var local_53: vec3<f32>;
var local_54: i32;
let _e538 = (*ps);
let _e540 = (*ps);
mwR = vec3<f32>(cos(_e538), 0f, sin(_e540));
let _e543 = (*ps);
let _e546 = (*th);
let _e549 = (*th);
let _e551 = (*ps);
let _e553 = (*th);
mwB = vec3<f32>((-(sin(_e543)) * cos(_e546)), sin(_e549), (cos(_e551) * cos(_e553)));
let _e557 = mwB;
let _e558 = mwR;
mwU = cross(_e557, _e558);
let _e560 = mwB;
let _e561 = (_e560 * 6f);
let _e562 = mwR;
let _e564 = (*q_9)[0u];
let _e566 = mwU;
let _e568 = (*q_9)[1u];
let _e572 = normalize((((_e562 * _e564) + (_e566 * _e568)) - _e561));
let _e573 = (*ps);
let _e575 = (*q_9)[0u];
let _e576 = (*ps);
let _e581 = (6f + (sin(_e573) * clamp((_e575 / cos(_e576)), -0.95f, 0.95f)));
let _e582 = (*ps);
let _e584 = (0.62f / cos(_e582));
let _e585 = (_e581 - _e584);
let _e586 = (*pix);
let _e589 = -(_e572);
mwV = _e589;
mwCov = 0f;
mwQ = _e561;
mwN = _e589;
mwAo = 1f;
mwBig = 0f;
phi_6548_ = _e585;
phi_6533_ = vec3<f32>(0f, 0f, 0f);
phi_6530_ = 9f;
phi_6525_ = _e585;
phi_6523_ = 0i;
phi_6522_ = 0i;
loop {
let _e591 = phi_6548_;
let _e593 = phi_6533_;
let _e595 = phi_6530_;
let _e597 = phi_6525_;
let _e599 = phi_6523_;
let _e601 = phi_6522_;
if (_e601 < 24i) {
let _e605 = select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (vec3(_e599) == vec3<i32>(1i, 2i, 3i)));
let _e606 = (_e599 == 0i);
if _e606 {
phi_6526_ = (_e561 + (_e572 * _e597));
} else {
if (_e599 < 4i) {
let _e610 = mwQ;
phi_6524_ = (_e610 + (_e605 * max(0.007f, (1.1f * _e586))));
} else {
let _e613 = mwQ;
let _e614 = mwN;
phi_6524_ = (_e613 + (_e614 * 0.12f));
}
let _e618 = phi_6524_;
phi_6526_ = _e618;
}
let _e620 = phi_6526_;
param_104 = _e620;
let _e621 = mwMap_f((&param_104));
if _e606 {
phi_6546_ = _e591;
phi_6544_ = _e595;
if (_e621 < _e595) {
phi_6546_ = _e597;
phi_6544_ = _e621;
}
let _e624 = phi_6546_;
let _e626 = phi_6544_;
let _e627 = mwSlow;
let _e629 = (_e597 + (_e621 * _e627));
let _e630 = (*pix);
let _e632 = (_e621 < (0.5f * _e630));
phi_1467_ = _e632;
if !(_e632) {
phi_1467_ = (_e629 > (_e581 + _e584));
}
let _e637 = phi_1467_;
phi_6554_ = _e599;
if (_e637 || (_e601 > 18i)) {
let _e640 = (*pix);
let _e642 = (*pix);
mwCov = (1f - smoothstep((0.55f * _e640), _e642, _e626));
mwQ = (_e561 + (_e572 * _e624));
let _e647 = mwCov;
if (_e647 <= 0f) {
break;
}
phi_6554_ = 1i;
}
let _e650 = phi_6554_;
phi_6569_ = _e624;
phi_6564_ = _e593;
phi_6561_ = _e626;
phi_6557_ = _e629;
phi_6553_ = _e650;
} else {
if (_e599 < 4i) {
let _e654 = (_e593 + (_e605 * (_e621 - _e595)));
let _e655 = mwFold;
let _e658 = mwBig;
mwBig = (_e658 + (0.33f * clamp(_e655, 0f, 1f)));
local_53 = _e654;
if (_e599 == 3i) {
mwN = normalize((_e654 + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
}
local_54 = (_e599 + 1i);
} else {
mwAo = clamp((0.4f + (5f * _e621)), 0f, 1f);
break;
}
phi_6569_ = _e591;
let _e703 = local_53;
phi_6564_ = _e703;
phi_6561_ = _e595;
phi_6557_ = _e597;
let _e708 = local_54;
phi_6553_ = _e708;
}
let _e668 = phi_6569_;
let _e670 = phi_6564_;
let _e672 = phi_6561_;
let _e674 = phi_6557_;
let _e676 = phi_6553_;
local_48 = _e668;
local_49 = _e670;
local_50 = _e672;
local_51 = _e674;
local_52 = _e676;
continue;
} else {
break;
}
continuing {
let _e680 = local_48;
phi_6548_ = _e680;
let _e683 = local_49;
phi_6533_ = _e683;
let _e686 = local_50;
phi_6530_ = _e686;
let _e689 = local_51;
phi_6525_ = _e689;
let _e692 = local_52;
phi_6523_ = _e692;
phi_6522_ = (_e601 + 1i);
}
}
return;
}
fn mwFoot_f(cs: ptr<function, vec4<f32>>, sn: ptr<function, vec4<f32>>, bands: ptr<function, vec4<f32>>, hung: ptr<function, vec4<f32>>, fy: ptr<function, vec4<f32>>, fz: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e539 = (*sn);
let _e540 = max(_e539, vec4<f32>(0f, 0f, 0f, 0f));
let _e541 = mwHx;
let _e543 = mwWalk;
let _e545 = (*cs);
let _e548 = mwWalk;
let _e550 = (*bands);
(*fy) = (vec4<f32>(-0.58f, -0.58f, -0.58f, -0.58f) + ((((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) + (_e550 * 0.7f)) * (0.2f * _e548)) * _e540) * _e540));
let _e557 = mwHx;
let _e559 = (*cs);
let _e562 = (*hung);
let _e564 = (*fy);
let _e565 = mwHy;
let _e567 = (*hung);
let _e569 = mwHy;
let _e571 = mwTun;
(*fy) = mix(mix(_e564, (_e565 - vec4<f32>(0.3f, 0.3f, 0.3f, 0.3f)), _e567), (_e569 - vec4<f32>(0.15f, 0.15f, 0.15f, 0.15f)), vec4((0.85f * _e571)));
let _e575 = mwHz;
let _e577 = (*hung);
let _e579 = mwHz;
let _e581 = mwTun;
(*fz) = mix(mix(vec4<f32>(0.42f, 0.44f, 0.44f, 0.26f), (_e575 + vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f)), _e577), (_e579 + vec4<f32>(0.1f, 0.1f, 0.1f, 0.1f)), vec4((0.85f * _e581)));
let _e585 = mwHx;
let _e586 = mwTun;
return mix(mix(((_e541 + vec4<f32>(-0.05f, -0.05f, -0.05f, 0.2f)) + (_e545 * (0.15f * _e543))), ((_e557 - vec4<f32>(0.16f, 0.16f, 0.16f, 0.16f)) - (_e559 * 0.04f)), _e562), _e585, vec4((0.85f * _e586)));
}
fn mwBegin_f() {
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec4<f32>;
var param_110: vec4<f32>;
var param_111: vec4<f32>;
var param_112: vec4<f32>;
var param_113: vec4<f32>;
var param_114: vec4<f32>;
var param_115: vec4<f32>;
var param_116: vec4<f32>;
var param_117: vec4<f32>;
var param_118: vec4<f32>;
var param_119: vec4<f32>;
var param_120: vec4<f32>;
var param_121: f32;
let _e551 = given.uLevel;
mwDoze = (0.6f * (1f - smoothstep(0.02f, 0.3f, _e551)));
let _e555 = mwDoze;
let _e558 = mwTun;
let _e561 = mwThin;
mwLen = (((1f - (0.1f * _e555)) - (0.24f * _e558)) + (0.12f * _e561));
let _e564 = mwDoze;
let _e567 = mwTun;
mwBase = ((0.03f - (0.1f * _e564)) - (0.2f * _e567));
let _e570 = mwDoze;
let _e573 = mwTun;
mwBow = ((0.05f + (0.24f * _e570)) + (0.15f * _e573));
let _e577 = given.uTime;
let _e583 = given.uDrone;
let _e589 = mwThin;
let _e593 = mwTun;
let _e596 = mwDoze;
mwGirth = ((((1f + ((0.014f * sin((_e577 * 0.89759797f))) * (1f + _e583))) + (0.07f * _e583)) * (1f - (0.24f * _e589))) * ((1f + (0.08f * _e593)) + (0.04f * _e596)));
let _e600 = mwRear;
let _e601 = mwArm;
mwSlow = mix(0.95f, 0.75f, max(_e600, (0.6f * _e601)));
let _e605 = mwLen;
mwHx = (vec4<f32>(-0.58f, -0.15f, 0.28f, 0.68f) * _e605);
let _e608 = mwHx[0u];
param_105 = _e608;
let _e609 = mwSpine_f((&param_105));
let _e611 = mwHx[1u];
param_106 = _e611;
let _e612 = mwSpine_f((&param_106));
let _e614 = mwHx[2u];
param_107 = _e614;
let _e615 = mwSpine_f((&param_107));
let _e617 = mwHx[3u];
param_108 = _e617;
let _e618 = mwSpine_f((&param_108));
let _e620 = mwGirth;
mwHy = (vec4<f32>(_e609, _e612, _e615, _e618) - vec4((0.2f * _e620)));
let _e624 = mwGirth;
mwHz = (vec4<f32>(0.23f, 0.23f, 0.23f, 0.15f) * _e624);
let _e627 = given.uTravel;
let _e629 = mwId;
let _e635 = ((vec4(fract(((_e627 * 0.2f) + (0.37f * _e629)))) - vec4<f32>(0f, 0.23f, 0.46f, 0.69f)) * 6.2831855f);
let _e636 = mwRear;
let _e637 = mwHx;
let _e640 = ((vec4<f32>(1f, 1f, 1f, 1f) - smoothstep(vec4<f32>(-0.4f, -0.4f, -0.4f, -0.4f), vec4<f32>(0.1f, 0.1f, 0.1f, 0.1f), _e637)) * _e636);
let _e641 = cos(_e635);
let _e642 = sin(_e635);
let _e645 = given.uBands[1i];
let _e648 = given.uBands[4i];
let _e651 = given.uBands[7i];
let _e654 = given.uBands[10i];
param_109 = _e641;
param_110 = _e642;
param_111 = vec4<f32>(_e645, _e648, _e651, _e654);
param_112 = _e640;
let _e656 = mwFoot_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e657 = param_113;
mwAy = _e657;
let _e658 = param_114;
mwAz = _e658;
mwAx = _e656;
let _e663 = given.uBands[2i];
let _e666 = given.uBands[5i];
let _e669 = given.uBands[8i];
let _e672 = given.uBands[12i];
param_115 = -(_e641);
param_116 = -(_e642);
param_117 = vec4<f32>(_e663, _e666, _e669, _e672);
param_118 = _e640;
let _e674 = mwFoot_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120));
let _e675 = param_119;
mwBy = _e675;
let _e676 = param_120;
mwBz = _e676;
mwBx = _e674;
let _e677 = mwLen;
let _e680 = mwTun;
let _e683 = mwLen;
param_121 = (-0.84f * _e683);
let _e685 = mwSpine_f((&param_121));
let _e687 = given.uPhrase;
let _e690 = mwDoze;
mwSn = vec3<f32>((((-0.84f * _e677) - 0.29f) + (0.12f * _e680)), ((((_e685 + (0.18f * _e687)) - (0.05f * _e690)) + (0.015f * sin((_e577 * 0.37f)))) - 0.04f), 0f);
return;
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var q_10: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var phi_6795_: f32;
var phi_6810_: f32;
var phi_6796_: f32;
var phi_6797_: f32;
var phi_6798_: f32;
var phi_6799_: i32;
var phi_6800_: vec2<f32>;
var phi_6801_: vec2<f32>;
var phi_6805_: vec3<f32>;
var phi_6802_: i32;
var phi_6804_: vec3<f32>;
var phi_6803_: i32;
var local_55: vec3<f32>;
var local_56: vec3<f32>;
var local_57: vec3<f32>;
var local_58: vec3<f32>;
let _e552 = given.uOwn[0i];
mwNight = clamp(-(_e552), 0f, 1f);
mwMist = clamp(_e552, 0f, 1f);
let _e558 = given.uOwn[1i];
mwRust = clamp(-(_e558), 0f, 1f);
mwFrost = clamp(_e558, 0f, 1f);
let _e564 = given.uOwn[2i];
mwArm = clamp(_e564, 0f, 1f);
mwThin = clamp(-(_e564), 0f, 1f);
let _e570 = given.uOwn[4i];
mwBare = clamp(-(_e570), 0f, 1f);
mwLots = clamp(_e570, 0f, 1f);
let _e576 = given.uOwn[5i];
mwRear = clamp(_e576, 0f, 1f);
mwTun = clamp(-(_e576), 0f, 1f);
let _e580 = mwNight;
mwSunC = mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.13f, 0.28f, 0.62f), vec3(_e580));
let _e584 = given.uLevel;
mwWalk = smoothstep(0.04f, 0.4f, _e584);
let _e587 = given.uVar;
let _e588 = (_e587 < 0.5f);
let _e591 = given.uOwn[3i];
if (_e591 > 0f) {
phi_6795_ = (0.6f * _e591);
} else {
phi_6795_ = (0.7f * _e591);
}
let _e596 = phi_6795_;
let _e600 = given.uRes[0u];
let _e603 = given.uRes[1u];
let _e607 = (exp2(_e596) * clamp(((_e600 / _e603) * 0.7692308f), 0.5f, 1f));
let _e608 = (*p_13);
let _e618 = mwRear;
let _e621 = (((_e608 / vec2(_e607)) + (select(vec2<f32>(0f, -0.48f), vec2<f32>(-0.7f, -0.02f), vec2((_e607 > 1f))) * (1f - (1f / _e607)))) + vec2<f32>(0f, (0.1f * _e618)));
s_1 = _e621;
mwPx = (1f / (_e603 * _e607));
let _e624 = select(2.1f, 2.35f, _e588);
q_10 = ((_e621 - select(vec2<f32>(0f, 0.01f), vec2<f32>(-0.02f, -0.035f), vec2(_e588))) * _e624);
mwCov = 0f;
let _e631 = given.uOwn[6i];
phi_6810_ = _e624;
if (_e631 < 0f) {
let _e634 = max(-(_e631), 0f);
let _e635 = mix(9f, 2.3f, _e634);
let _e637 = (1f + (1.1f * _e634));
let _e639 = q_10[1u];
q_10[1u] = (((_e639 + 0.72f) * _e637) - 0.72f);
let _e644 = q_10[0u];
q_10[0u] = (_e644 * _e637);
let _e646 = q_10[0u];
mwId = floor(((_e646 / _e635) + 0.5f));
let _e650 = mwId;
let _e652 = q_10[0u];
q_10[0u] = (_e652 - (_e635 * _e650));
let _e654 = mwId;
param_122 = (_e654 + 4f);
let _e656 = hash11_f((&param_122));
let _e659 = (_e634 * (0.2f + (0.5f * _e656)));
let _e660 = (1f + _e659);
let _e661 = q_10;
q_10 = (_e661 * _e660);
let _e664 = q_10[1u];
q_10[1u] = (_e664 + (0.72f * _e659));
let _e667 = mwId;
param_123 = (_e667 + 9f);
let _e669 = hash11_f((&param_123));
let _e671 = q_10[1u];
q_10[1u] = (_e671 + ((0.16f * _e634) * _e669));
phi_6810_ = (_e624 * (_e637 * _e660));
}
let _e676 = phi_6810_;
let _e677 = mwRear;
let _e680 = q_10[0u];
let _e684 = q_10[0u];
if _e588 {
phi_6796_ = 0.75f;
} else {
phi_6796_ = (0.45f + (0.3f * max(_e631, 0f)));
}
let _e691 = phi_6796_;
let _e695 = q_10[1u];
if (_e695 < 0f) {
let _e697 = q_10[1u];
phi_6797_ = (_e697 * select(0.5f, 0.6f, _e588));
} else {
let _e700 = q_10[1u];
phi_6797_ = max((_e700 - ((0.75f * _e677) * (1f - smoothstep(-0.4f, 0.6f, _e680)))), 0f);
}
let _e704 = phi_6797_;
let _e707 = mwArm;
if _e588 {
phi_6798_ = 0f;
} else {
phi_6798_ = (0.25f * max(_e631, 0f));
}
let _e713 = phi_6798_;
phi_6799_ = select(0i, 1i, (length(vec2<f32>(max((abs((_e684 + 0.08f)) - _e691), 0f), _e704)) < ((0.6f + (0.15f * _e707)) + _e713)));
loop {
let _e718 = phi_6799_;
if (_e718 > 0i) {
mwBegin_f();
let _e722 = max(_e631, 0f);
let _e729 = mwPx;
let _e732 = q_10;
param_124 = _e732;
param_125 = (select(0.3f, 0.12f, _e588) + (select(0.65f, 0.08f, _e588) * _e722));
param_126 = (select(0.95f, 0.5f, _e588) + (select(-0.75f, 0.75f, _e588) * _e722));
param_127 = ((1.5f * _e729) * _e676);
mwLook_f((&param_124), (&param_125), (&param_126), (&param_127));
continue;
} else {
break;
}
continuing {
phi_6799_ = (_e718 - 1i);
}
}
let _e735 = s_1[0u];
let _e739 = s_1[1u];
param_128 = vec2<f32>((0.5f + (_e735 * 0.58823526f)), (0.5f - _e739));
let _e742 = piece_f((&param_128));
mwM = _e742.xyz;
let _e744 = mwCov;
if (_e744 > 0.5f) {
let _e747 = mwQ[0u];
let _e749 = mwQ[1u];
let _e751 = mwQ[2u];
phi_6801_ = (vec2<f32>(_e747, (_e749 - (0.6f * _e751))) * vec2<f32>(90f, 65f));
} else {
if _e588 {
param_129 = 0.35f;
let _e756 = rot_f((&param_129));
let _e757 = (*p_13);
let _e761 = given.uTravel;
phi_6800_ = (((_e756 * _e757) * vec2<f32>(3.4f, 1.9f)) + vec2<f32>((_e761 * 0.004f), 2f));
} else {
param_130 = 0.6f;
let _e765 = rot_f((&param_130));
let _e766 = s_1[0u];
let _e767 = s_1[1u];
phi_6800_ = ((_e765 * vec2<f32>(_e766, (_e767 * 1.8f))) * 90f);
}
let _e773 = phi_6800_;
phi_6801_ = _e773;
}
let _e775 = phi_6801_;
param_131 = _e775;
let _e776 = noise_f((&param_131));
mwGrain = _e776;
phi_6805_ = vec3<f32>(0f, 0f, 0f);
phi_6802_ = select(0i, 1i, _e588);
loop {
let _e779 = phi_6805_;
let _e781 = phi_6802_;
local_57 = _e779;
if (_e781 > 0i) {
param_132 = _e621;
let _e783 = (*p_13);
param_133 = _e783;
let _e784 = mwMoss_f((&param_132), (&param_133));
local_56 = _e784;
continue;
} else {
break;
}
continuing {
let _e808 = local_56;
phi_6805_ = _e808;
phi_6802_ = (_e781 - 1i);
}
}
let _e812 = local_57;
phi_6804_ = _e812;
phi_6803_ = select(0i, 1i, !(_e588));
loop {
let _e789 = phi_6804_;
let _e791 = phi_6803_;
local_55 = _e789;
if (_e791 > 0i) {
param_134 = _e621;
let _e793 = (*p_13);
param_135 = _e793;
let _e794 = mwAsh_f((&param_134), (&param_135));
local_58 = _e794;
continue;
} else {
break;
}
continuing {
let _e814 = local_58;
phi_6804_ = _e814;
phi_6803_ = (_e791 - 1i);
}
}
let _e797 = local_55;
return _e797;
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_136: f32;
var phi_6811_: f32;
let _e537 = given.uStand[0u];
param_136 = _e537;
let _e538 = rot_f((&param_136));
let _e539 = (*p_14);
(*p_14) = (_e538 * _e539);
let _e543 = given.uBend[0u];
if (_e543 > 1.5f) {
let _e545 = (6.2831855f / _e543);
let _e546 = (*p_14);
let _e547 = length(_e546);
if (_e547 > 0.00001f) {
let _e550 = (*p_14)[1u];
let _e552 = (*p_14)[0u];
phi_6811_ = atan2(_e550, _e552);
} else {
phi_6811_ = 0f;
}
let _e555 = phi_6811_;
let _e562 = abs(((_e555 - (floor((_e555 / _e545)) * _e545)) - (3.1415927f / _e543)));
(*p_14) = (vec2<f32>(cos(_e562), sin(_e562)) * _e547);
}
let _e569 = given.uBend[1u];
let _e571 = (*p_14);
let _e572 = (*p_14);
let _e577 = (*p_14);
(*p_14) = (_e577 * max(0.2f, (1f + ((0.55f * _e569) * dot(_e571, _e572)))));
let _e581 = given.uBend[2u];
let _e584 = (*p_14)[1u];
let _e587 = given.uTime;
let _e591 = (*p_14)[1u];
let _e599 = (*p_14)[0u];
let _e604 = (*p_14)[0u];
let _e613 = (*p_14);
(*p_14) = (_e613 + (vec2<f32>((sin(((_e584 * 9f) + (_e587 * 0.53f))) + (0.6f * sin(((_e591 * 21f) - (_e587 * 0.71f))))), (sin(((_e599 * 8f) - (_e587 * 0.47f))) + (0.6f * sin(((_e604 * 19f) + (_e587 * 0.67f)))))) * (0.02f * _e581)));
let _e615 = (*p_14);
let _e618 = given.uStand[3u];
let _e622 = given.uStand;
return ((_e615 / vec2(_e618)) + _e622.yz);
}
fn main_1() {
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: vec3<f32>;
var param_140: vec2<f32>;
var param_141: vec3<f32>;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: vec2<f32>;
var phi_6512_: vec2<f32>;
var phi_6513_: vec3<f32>;
let _e542 = gl_FragCoord_1[0u];
let _e545 = given.uRes[1u];
let _e547 = gl_FragCoord_1[1u];
let _e549 = gl_FragCoord_1;
let _e554 = vec4<f32>(_e542, (_e545 - _e547), _e549.z, _e549.w).xy;
let _e556 = given.uRes;
let _e560 = ((_e554 - (_e556 * 0.5f)) / vec2(_e545));
let _e562 = given.uSize;
let _e565 = (_e560 / vec2((0.5f + _e562)));
let _e567 = given.uWorld;
let _e568 = (_e567 > 0.5f);
phi_6512_ = _e565;
if _e568 {
param_137 = _e565;
let _e569 = worldStand_f((&param_137));
phi_6512_ = _e569;
}
let _e571 = phi_6512_;
param_138 = _e571;
let _e572 = render_f((&param_138));
let _e573 = max(_e572, vec3<f32>(0f, 0f, 0f));
phi_6513_ = _e573;
if _e568 {
param_139 = _e573;
param_140 = _e560;
let _e574 = worldColour_f((&param_139), (&param_140));
phi_6513_ = _e574;
}
let _e576 = phi_6513_;
param_141 = _e576;
let _e578 = given.uHue;
param_142 = _e578;
let _e579 = hueShift_f((&param_141), (&param_142));
param_143 = _e579;
let _e580 = grade_f((&param_143));
let _e582 = given.uTime;
param_144 = (_e554 + vec2((fract(_e582) * 91.7f)));
let _e587 = hash21_f((&param_144));
let _e592 = clamp((_e580 + vec3(((_e587 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e592.x, _e592.y, _e592.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
