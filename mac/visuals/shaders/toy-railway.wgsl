const table_0: array<vec2<f32>, 12> = array<vec2<f32>, 12>(vec2<f32>(0.5f, 0.03f), vec2<f32>(0.5f, 0.03f), vec2<f32>(0.5f, 0.03f), vec2<f32>(0.5f, 0.03f), vec2<f32>(0.4f, 0.02f), vec2<f32>(0.8f, 0.03f), vec2<f32>(0f, 9f), vec2<f32>(0f, 9f), vec2<f32>(0.95f, 0f), vec2<f32>(0f, 9f), vec2<f32>(0f, 9f), vec2<f32>(0f, 9f));
const table_1: array<vec3<f32>, 12> = array<vec3<f32>, 12>(vec3<f32>(0.2f, 0.16f, 0.105f), vec3<f32>(0.2f, 0.16f, 0.105f), vec3<f32>(0.2f, 0.16f, 0.105f), vec3<f32>(0.2f, 0.16f, 0.105f), vec3<f32>(0.085f, 0.19f, 0.11f), vec3<f32>(0.15f, 0.12f, 0.085f), vec3<f32>(0.018f, 0.05f, 0.018f), vec3<f32>(0.38f, 0.28f, 0.16f), vec3<f32>(0.46f, 0.13f, 0.27f), vec3<f32>(0.5f, 0.12f, 0.012f), vec3<f32>(0.5f, 0.12f, 0.012f), vec3<f32>(0.03f, 0.33f, 0.03f));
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
var<private> tsFoc: f32;
var<private> tsK: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> tsCard: f32;
var<private> tsNight: f32;
var<private> tsSnow: f32;
var<private> tsPx: f32;
var<private> tsBa: array<vec2<f32>, 12>;
var<private> tsBc: array<vec3<f32>, 12>;
var<private> tsTn: f32;
var<private> tsTf: f32;
var<private> tsQ: vec3<f32>;
var<private> tsNn: vec3<f32>;
var<private> tsL: vec3<f32>;
var<private> tsHk: f32;
var<private> tsT: vec2<f32>;
var<private> tsSun: vec3<f32>;
var<private> tsSky: vec3<f32>;
var<private> tsDay: vec3<f32>;
var<private> tsPc: vec4<f32>;
var<private> tsHaze: vec3<f32>;
var<private> tsRo: vec3<f32>;
var<private> tsRd: vec3<f32>;
var<private> tsJx: vec2<f32>;
var<private> tsJy: vec2<f32>;
var<private> tsHb: array<vec4<f32>, 2>;
var<private> tsHn: array<vec3<f32>, 2>;
var<private> tsHit: array<vec3<f32>, 2>;
var<private> tsRt: vec3<f32>;
var<private> tsUp: vec3<f32>;
var<private> tsMoss: vec3<f32>;
var<private> tsGrass: vec3<f32>;
var<private> tsRim: f32;
var<private> tsLeaf: vec3<f32>;
var<private> tsGlow: vec3<f32>;
var<private> tsX0_: vec4<f32>;
var<private> tsZ0_: vec4<f32>;
var<private> tsPool: vec2<f32>;
var<private> tsP1_: vec3<f32>;
var<private> tsP2_: vec3<f32>;
var<private> tsC1_: vec3<f32>;
var<private> tsC2_: vec3<f32>;
var<private> tsRe: f32;
var<private> tsFw: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e536 = (*p);
(*p) = fract((_e536 * vec2<f32>(105.354f, 406.228f)));
let _e539 = (*p);
let _e540 = (*p);
let _e543 = (*p);
(*p) = (_e543 + vec2(dot(_e539, (_e540 + vec2<f32>(47.04f, 47.04f)))));
let _e547 = (*p)[0u];
let _e549 = (*p)[1u];
return fract((_e547 * _e549));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e536 = (*c);
let _e544 = (*c)[2u];
let _e548 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e536.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e548)) * _e544);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e538 = (*c_1);
let _e543 = (*c_1);
let _e549 = (*c_1)[2u];
let _e551 = (*c_1)[1u];
let _e554 = mix(vec4<f32>(_e538.z, _e538.y, -1f, 0.6666667f), vec4<f32>(_e543.y, _e543.z, 0f, -0.33333334f), vec4(step(_e549, _e551)));
q = _e554;
let _e557 = (*c_1)[0u];
let _e562 = (*c_1)[0u];
let _e567 = q[0u];
let _e568 = (*c_1)[0u];
r = mix(vec4<f32>(_e554.x, _e554.y, _e554.w, _e557), vec4<f32>(_e562, _e554.y, _e554.z, _e554.x), vec4(step(_e567, _e568)));
let _e573 = r[0u];
let _e575 = r[3u];
let _e577 = r[1u];
let _e579 = (_e573 - min(_e575, _e577));
let _e581 = r[2u];
let _e582 = r[3u];
let _e583 = r[1u];
let _e590 = r[0u];
let _e593 = r[0u];
return vec3<f32>(abs((_e581 + ((_e582 - _e583) / ((6f * _e579) + 0.000001f)))), (_e579 / (_e590 + 0.000001f)), _e593);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5937_: bool;
let _e540 = given.uCalm;
let _e541 = (_e540 <= 0f);
phi_5937_ = _e541;
if _e541 {
let _e543 = given.uPull;
phi_5937_ = (_e543 <= 0f);
}
let _e546 = phi_5937_;
if _e546 {
let _e547 = (*c_2);
return _e547;
}
let _e548 = (*c_2);
param = _e548;
let _e549 = gradeToHsv_f((&param));
h = _e549;
let _e551 = given.uArcMid;
let _e553 = given.uArcWide;
let _e555 = h[0u];
let _e563 = h[1u];
let _e566 = h[2u];
param_1 = vec3<f32>(fract((_e551 + (_e553 * sin((6.2831855f * (_e555 - 0.32f)))))), (_e563 * 0.9f), _e566);
let _e568 = gradeToRgb_f((&param_1));
let _e569 = (*c_2);
let _e571 = given.uPull;
(*c_2) = mix(_e569, _e568, vec3(_e571));
let _e574 = (*c_2);
let _e576 = (*c_2);
(*c_2) = mix(_e576, vec3(dot(_e574, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e540));
let _e580 = min(_e540, 0.5f);
let _e581 = (*c_2);
return ((_e581 * (1f - (0.2f * _e580))) + vec3((0.024f * _e580)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e537 = (*turn);
let _e538 = (_e537 * 6.2831855f);
let _e539 = cos(_e538);
let _e540 = (*c_3);
let _e542 = (*c_3);
let _e547 = (*c_3);
return (((_e540 * _e539) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e542) * sin(_e538))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e547)) * (1f - _e539)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e536 = (*c_4);
return dot(_e536, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6861_: f32;
var phi_6862_: vec3<f32>;
var phi_6863_: f32;
let _e540 = (*c_5);
let _e544 = given.uTouch[0u];
(*c_5) = (min(_e540, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e544)));
let _e548 = (*c_5);
let _e551 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e548, vec3((1f + (select(1.1f, 0.7f, (_e551 < 0f)) * _e551)))), vec3<f32>(0f, 0f, 0f));
let _e559 = (*c_5);
param_2 = _e559;
let _e560 = worldLight_f((&param_2));
let _e563 = given.uTouch[3u];
phi_6861_ = _e560;
if (_e563 > 0f) {
let _e565 = (*c_5);
(*c_5) = max((_e565 + vec3((_e563 * (1f - (2f * min(_e560, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e573 = (*c_5);
param_3 = _e573;
let _e574 = worldLight_f((&param_3));
phi_6861_ = _e574;
}
let _e576 = phi_6861_;
let _e578 = given.uToned;
if (_e578 > 0f) {
let _e580 = clamp(_e576, 0f, 1f);
if (_e580 < 0.5f) {
let _e584 = given.uTones[0i];
let _e587 = given.uTones[1i];
phi_6862_ = mix(_e584, _e587, vec3(smoothstep(0f, 0.5f, _e580)));
} else {
let _e593 = given.uTones[1i];
let _e596 = given.uTones[2i];
phi_6862_ = mix(_e593, _e596, vec3(smoothstep(0.5f, 1f, _e580)));
}
let _e601 = phi_6862_;
let _e602 = (*c_5);
(*c_5) = mix(_e602, _e601, vec3(_e578));
}
let _e605 = (*c_5);
param_4 = _e605;
let _e606 = worldLight_f((&param_4));
let _e608 = (*c_5);
let _e611 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e606), _e608, vec3((1f + (select(1.2f, 1f, (_e611 < 0f)) * _e611)))), vec3<f32>(0f, 0f, 0f));
let _e621 = given.uMist[3u];
if (_e621 > 0f) {
let _e624 = (*p_1)[1u];
let _e626 = clamp((0.5f + _e624), 0f, 1f);
let _e628 = given.uMistFrom;
if (_e628 < 0f) {
phi_6863_ = mix(1f, (1f - _e626), -(_e628));
} else {
phi_6863_ = mix(1f, _e626, _e628);
}
let _e635 = phi_6863_;
let _e636 = (*c_5);
let _e638 = given.uMist;
(*c_5) = mix(_e636, _e638.xyz, vec3(clamp((_e621 * mix(1f, (1.4f * _e635), abs(_e628))), 0f, 1f)));
}
let _e647 = (*c_5);
let _e649 = given.uEdge;
let _e650 = (*p_1);
return (_e647 * (1f - (_e649 * smoothstep(0.3f, 1.05f, length((_e650 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tsShadow_f(X: ptr<function, vec4<f32>>, Z: ptr<function, vec4<f32>>, y: ptr<function, f32>, R: ptr<function, vec4<f32>>, o: ptr<function, vec3<f32>>) -> f32 {
var k: vec4<f32>;
let _e542 = (*o)[0u];
let _e543 = (*X);
(*X) = (_e543 - vec4(_e542));
let _e547 = (*o)[2u];
let _e548 = (*Z);
(*Z) = (_e548 - vec4(_e547));
let _e552 = (*o)[1u];
let _e553 = (*y);
(*y) = (_e553 - _e552);
let _e555 = (*X);
let _e557 = tsL[0u];
let _e559 = (*Z);
let _e561 = tsL[2u];
let _e564 = (*y);
let _e566 = tsL[1u];
let _e569 = (((_e555 * _e557) + (_e559 * _e561)) + vec4((_e564 * _e566)));
let _e570 = (*X);
let _e571 = (*X);
let _e573 = (*Z);
let _e574 = (*Z);
let _e577 = (*y);
let _e578 = (*y);
let _e584 = (*R);
k = (vec4<f32>(1f, 1f, 1f, 1f) - ((clamp((vec4<f32>(1.5f, 1.5f, 1.5f, 1.5f) - (((((_e570 * _e571) + (_e573 * _e574)) + vec4((_e577 * _e578))) - (_e569 * _e569)) * _e584)), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f)) * 0.9f) * clamp(((_e569 * 24f) - vec4<f32>(3f, 3f, 3f, 3f)), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f))));
let _e595 = k[0u];
let _e597 = k[1u];
let _e600 = k[2u];
let _e603 = k[3u];
return (((_e595 * _e597) * _e600) * _e603);
}
fn tsLum_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e536 = (*c_6);
return dot(_e536, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn tsPaint_f(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e537 = (*c_7);
let _e538 = (*c_7);
param_5 = _e538;
let _e539 = tsLum_f((&param_5));
let _e543 = tsCard;
return mix(_e537, (vec3<f32>(0.7f, 0.68f, 0.63f) * (0.8f + (0.4f * _e539))), vec3((_e543 * 0.92f)));
}
fn tsLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_6109_: f32;
var phi_6110_: f32;
var phi_6111_: f32;
var phi_6112_: f32;
let _e536 = (*k_1);
if (_e536 == 0i) {
let _e539 = given.uDrone;
phi_6112_ = _e539;
} else {
let _e540 = (*k_1);
if (_e540 == 1i) {
let _e543 = given.uPad;
phi_6111_ = _e543;
} else {
let _e544 = (*k_1);
if (_e544 == 2i) {
let _e547 = given.uTexture;
phi_6110_ = _e547;
} else {
let _e548 = (*k_1);
if (_e548 == 3i) {
let _e551 = given.uPhrase;
phi_6109_ = _e551;
} else {
let _e553 = given.uHits;
phi_6109_ = _e553;
}
let _e555 = phi_6109_;
phi_6110_ = _e555;
}
let _e557 = phi_6110_;
phi_6111_ = _e557;
}
let _e559 = phi_6111_;
phi_6112_ = _e559;
}
let _e561 = phi_6112_;
return _e561;
}
fn tsTurn_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e537 = (*q_1)[0u];
let _e540 = (*q_1)[1u];
let _e543 = (*q_1)[0u];
let _e545 = (*q_1)[1u];
return vec2<f32>(((_e537 * 0.819f) - (_e540 * 0.574f)), ((_e543 * 0.574f) + (_e545 * 0.819f)));
}
fn kindColour_f(k_2: ptr<function, f32>) -> vec3<f32> {
let _e536 = (*k_2);
(*k_2) = clamp(_e536, 0f, 4f);
let _e538 = (*k_2);
let _e540 = i32(floor(_e538));
let _e543 = given.uKind[_e540];
let _e548 = given.uKind[min((_e540 + 1i), 4i)];
let _e549 = (*k_2);
return mix(_e543, _e548, vec3(fract(_e549)));
}
fn tsDye_f(c_8: ptr<function, vec3<f32>>, k_3: ptr<function, vec3<f32>>, a: ptr<function, f32>) -> vec3<f32> {
var param_6: vec3<f32>;
var param_7: vec3<f32>;
let _e540 = (*k_3);
let _e541 = (*k_3);
(*k_3) = ((_e540 * _e541) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e544 = (*c_8);
let _e545 = (*k_3);
let _e546 = (*c_8);
param_6 = _e546;
let _e547 = tsLum_f((&param_6));
let _e549 = (*k_3);
param_7 = _e549;
let _e550 = tsLum_f((&param_7));
let _e553 = (*a);
return mix(_e544, ((_e545 * _e547) / vec3(_e550)), vec3(clamp(_e553, 0f, 1f)));
}
fn tsLand_f(c_9: ptr<function, vec3<f32>>, snow: ptr<function, vec3<f32>>, dry: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e538 = (*c_9);
let _e539 = (*snow);
let _e540 = tsSnow;
let _e543 = (*dry);
let _e546 = given.uOwn[1i];
return mix(mix(_e538, _e539, vec3(_e540)), _e543, vec3(clamp(_e546, 0f, 1f)));
}
fn tsGrain_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e541 = (*p_2);
let _e542 = floor(_e541);
let _e543 = (*p_2);
let _e544 = fract(_e543);
let _e548 = ((_e544 * _e544) * (vec2<f32>(3f, 3f) - (_e544 * 2f)));
u = _e548;
param_8 = _e542;
let _e552 = hash21_f((&param_8));
param_9 = (_e542 + vec2<f32>(1f, 0f));
let _e554 = hash21_f((&param_9));
let _e555 = (_e554 - _e552);
param_10 = (_e542 + vec2<f32>(0f, 1f));
let _e557 = hash21_f((&param_10));
let _e558 = (_e557 - _e552);
param_11 = (_e542 + vec2<f32>(1f, 1f));
let _e560 = hash21_f((&param_11));
let _e563 = (((_e560 - _e552) - _e555) - _e558);
let _e565 = u[0u];
let _e569 = u[1u];
let _e572 = u[0u];
let _e574 = u[1u];
let _e581 = (((_e544 * 6f) * (vec2<f32>(1f, 1f) - _e544)) * (vec2<f32>(_e555, _e558) + (_e548.yx * _e563)));
return vec3<f32>((((_e552 + (_e555 * _e565)) + (_e558 * _e569)) + ((_e563 * _e572) * _e574)), _e581.x, _e581.y);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e541 = (*p_3);
let _e542 = floor(_e541);
let _e543 = (*p_3);
let _e544 = fract(_e543);
f = ((_e544 * _e544) * (vec2<f32>(3f, 3f) - (_e544 * 2f)));
param_12 = _e542;
let _e549 = hash21_f((&param_12));
param_13 = (_e542 + vec2<f32>(1f, 0f));
let _e551 = hash21_f((&param_13));
let _e553 = f[0u];
param_14 = (_e542 + vec2<f32>(0f, 1f));
let _e556 = hash21_f((&param_14));
param_15 = (_e542 + vec2<f32>(1f, 1f));
let _e558 = hash21_f((&param_15));
let _e559 = f[0u];
let _e562 = f[1u];
return mix(mix(_e549, _e551, _e553), mix(_e556, _e558, _e559), _e562);
}
fn tsS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e538 = (*x);
let _e539 = (*a_1);
let _e541 = (*b);
let _e542 = (*a_1);
(*x) = clamp(((_e538 - _e539) / (_e541 - _e542)), 0f, 1f);
let _e546 = (*x);
let _e547 = (*x);
let _e549 = (*x);
return ((_e546 * _e547) * (3f - (2f * _e549)));
}
fn tsW_f(x_1: ptr<function, f32>) -> f32 {
let _e536 = (*x_1);
(*x_1) = ((fract((_e536 * 0.159155f)) * 2f) - 1f);
let _e541 = (*x_1);
let _e543 = (*x_1);
return ((4f * _e541) * (abs(_e543) - 1f));
}
fn tsDig_f(y_1: ptr<function, f32>) -> f32 {
var phi_6115_: f32;
let _e537 = tsT[0u];
if (_e537 < 0.6f) {
let _e540 = tsT[1u];
let _e541 = tsT[1u];
let _e544 = (*y_1);
let _e545 = (*y_1);
phi_6115_ = (((0.073f - (_e540 * _e541)) - ((_e544 * _e545) * 0.25f)) * 1.85f);
} else {
phi_6115_ = -9f;
}
let _e551 = phi_6115_;
return _e551;
}
fn tsH_f(g: ptr<function, vec2<f32>>) -> f32 {
var l: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var c_10: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var t: vec2<f32>;
var phi_6113_: f32;
var phi_6114_: f32;
let _e558 = (*g)[0u];
let _e561 = ((vec4(_e558) - vec4<f32>(-1.45f, 0.42f, 2.05f, 3.6f)) * vec4<f32>(0.5555556f, 0.8333333f, 1.3333334f, 0.6666667f));
let _e563 = (*g)[1u];
let _e566 = ((vec4(_e563) - vec4<f32>(3.3f, 3.98f, 2.25f, 4.4f)) * vec4<f32>(0.5555556f, 0.8333333f, 1.3333334f, 0.6666667f));
let _e571 = max(((vec4<f32>(1f, 1f, 1f, 1f) - (_e561 * _e561)) - (_e566 * _e566)), vec4<f32>(0f, 0f, 0f, 0f));
let _e574 = tsHk;
let _e576 = (*g)[0u];
let _e578 = (*g)[1u];
let _e581 = (*g)[1u];
let _e583 = (*g)[0u];
let _e589 = ((fract(vec2<f32>(((_e576 * 0.84f) + (_e578 * 0.27f)), ((_e581 * 0.75f) - (_e583 * 0.16f)))) * 2f) - vec2<f32>(1f, 1f));
l = (_e589 * (abs(_e589) - vec2<f32>(1f, 1f)));
let _e594 = l[0u];
let _e597 = l[1u];
let _e600 = ((dot(vec4<f32>(1.4f, 0.9f, 0.52f, 1f), (_e571 * _e571)) * _e574) * (1f + ((2.6f * _e594) * _e597)));
let _e603 = given.uOwn[6i];
phi_6113_ = _e600;
if (_e603 < 0f) {
param_16 = 0.1f;
param_17 = 0.34f;
param_18 = _e600;
let _e605 = tsS_f((&param_16), (&param_17), (&param_18));
let _e609 = tsHk;
param_19 = 0f;
param_20 = 0.3f;
param_21 = _e600;
let _e612 = tsS_f((&param_19), (&param_20), (&param_21));
let _e616 = max(-(_e603), 0f);
let _e618 = (*g);
let _e619 = (_e618 - vec2<f32>(1.06f, 3.03f));
c_10 = _e619;
let _e622 = c_10[0u];
let _e625 = c_10[1u];
c_10 = abs(vec2<f32>(dot(_e619, vec2<f32>(0.6f, 0.8f)), ((_e622 * 0.8f) - (_e625 * 0.6f))));
param_22 = 0.5f;
param_23 = 0.62f;
let _e630 = c_10[0u];
param_24 = _e630;
let _e631 = tsS_f((&param_22), (&param_23), (&param_24));
param_25 = 1.9f;
param_26 = 1.2f;
let _e633 = c_10[0u];
param_27 = _e633;
let _e634 = tsS_f((&param_25), (&param_26), (&param_27));
param_28 = 0.5f;
param_29 = 0.26f;
let _e636 = c_10[1u];
param_30 = _e636;
let _e637 = tsS_f((&param_28), (&param_29), (&param_30));
phi_6113_ = (mix(_e600, (((_e605 * (0.5f + (0.16f * _e600))) * max(_e609, 0.5f)) + (0.1f * _e612)), _e616) * (1f - (((_e616 * _e631) * _e634) * _e637)));
}
let _e642 = phi_6113_;
phi_6114_ = _e642;
if (_e603 > 0f) {
let _e644 = (_e642 * 7.142857f);
let _e645 = floor(_e644);
param_31 = 0.72f;
param_32 = 1f;
param_33 = (_e644 - _e645);
let _e647 = tsS_f((&param_31), (&param_32), (&param_33));
phi_6114_ = mix(_e642, (0.14f * (_e645 + _e647)), max(_e603, 0f));
}
let _e653 = phi_6114_;
let _e654 = (*g);
(*g) = (_e654 - vec2<f32>(1.06f, 3.03f));
let _e656 = (*g);
let _e658 = (*g)[0u];
let _e660 = (*g)[1u];
tsT = abs(vec2<f32>(dot(_e656, vec2<f32>(0.6f, 0.8f)), ((_e658 * 0.8f) - (_e660 * 0.6f))));
let _e665 = tsT;
t = clamp((vec2<f32>(3.3f, 2.2f) - (vec2<f32>(6f, 4f) * _e665)), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e670 = t[0u];
let _e673 = t[0u];
let _e676 = t[1u];
let _e679 = t[1u];
return max(_e653, ((((0.74f * (2f - _e670)) * _e673) * (2f - _e676)) * _e679));
}
fn tsShade_f(id: ptr<function, i32>, t_1: ptr<function, f32>, z: ptr<function, i32>) -> vec3<f32> {
var q_2: vec3<f32>;
var n: vec3<f32>;
var bq: vec3<f32>;
var g_1: vec2<f32>;
var b_1: vec4<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var lq: vec2<f32>;
var wq: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var gr: vec3<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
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
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var v: vec2<f32>;
var k_4: vec2<f32>;
var r_1: vec2<f32>;
var a_2: vec2<f32>;
var param_85: vec2<f32>;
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
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var tq: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: i32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var param_119: i32;
var param_120: vec3<f32>;
var param_121: vec4<f32>;
var param_122: vec4<f32>;
var param_123: f32;
var param_124: vec4<f32>;
var param_125: vec3<f32>;
var param_126: vec4<f32>;
var param_127: vec4<f32>;
var param_128: f32;
var param_129: vec4<f32>;
var param_130: vec3<f32>;
var s: vec3<f32>;
var param_131: vec2<f32>;
var phi_6135_: f32;
var phi_6204_: f32;
var phi_6182_: f32;
var phi_6142_: f32;
var phi_6130_: f32;
var phi_6150_: vec2<f32>;
var phi_6159_: vec2<f32>;
var phi_6154_: vec2<f32>;
var phi_6153_: vec2<f32>;
var phi_6152_: vec2<f32>;
var phi_6147_: vec2<f32>;
var phi_6145_: f32;
var phi_6161_: vec2<f32>;
var phi_6162_: vec3<f32>;
var phi_6189_: vec3<f32>;
var phi_6188_: f32;
var phi_6191_: f32;
var phi_6190_: vec3<f32>;
var phi_6238_: f32;
var phi_6211_: vec3<f32>;
var phi_6212_: vec3<f32>;
var phi_6456_: f32;
var phi_6441_: f32;
var phi_6327_: vec3<f32>;
var phi_6236_: f32;
var phi_6233_: f32;
var phi_6231_: i32;
var phi_2889_: bool;
var phi_2890_: bool;
var phi_6468_: f32;
var phi_6465_: f32;
var phi_6467_: f32;
var phi_6464_: f32;
var phi_6458_: i32;
var phi_6497_: f32;
var phi_6496_: f32;
var phi_6462_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var phi_6240_: f32;
var phi_6422_: f32;
var phi_6389_: f32;
var phi_6347_: f32;
var phi_6324_: vec3<f32>;
var phi_6306_: f32;
var phi_6323_: vec3<f32>;
var phi_6246_: vec3<f32>;
var phi_6247_: vec3<f32>;
var phi_6248_: f32;
var phi_6322_: vec3<f32>;
var phi_6250_: vec3<f32>;
var phi_6251_: vec3<f32>;
var phi_6252_: vec3<f32>;
var phi_6253_: f32;
var phi_6268_: vec3<f32>;
var phi_6260_: f32;
var phi_6254_: vec3<f32>;
var phi_6302_: vec3<f32>;
var phi_6266_: vec3<f32>;
var phi_6258_: f32;
var phi_6300_: vec3<f32>;
var phi_6264_: vec3<f32>;
var phi_6256_: f32;
var phi_6411_: vec3<f32>;
var phi_6321_: vec3<f32>;
var phi_6338_: vec3<f32>;
var phi_6334_: f32;
var phi_6332_: f32;
var phi_6379_: f32;
var phi_6412_: f32;
var phi_6404_: f32;
var local_8: f32;
var local_9: f32;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
let _e650 = tsRo;
let _e651 = tsRd;
let _e652 = (*t_1);
let _e654 = (_e650 + (_e651 * _e652));
q_2 = _e654;
n = vec3<f32>(0f, 1f, 0f);
bq = vec3<f32>(0f, 0f, 0f);
g_1 = _e654.xz;
let _e656 = tsJx;
let _e658 = tsJy;
let _e662 = tsRd[1u];
let _e664 = (1f - abs(_e662));
let _e666 = (_e664 * (_e664 * _e664));
let _e667 = (*id);
let _e668 = (_e667 == 4i);
let _e669 = (*id);
let _e671 = ((_e669 == 1i) || _e668);
let _e672 = (*id);
let _e673 = (_e672 >= 30i);
let _e674 = (*id);
let _e677 = ((_e674 >= 10i) && !(_e673));
let _e678 = (*id);
let _e680 = (_e678 - select(10i, 30i, _e673));
phi_6135_ = 1f;
if _e673 {
let _e681 = (*z);
let _e683 = tsHb[_e681];
b_1 = _e683;
let _e684 = (*z);
let _e687 = tsHn[_e684][0u];
let _e693 = b_1[3u];
n = normalize(((((_e654 - _e683.xyz) / vec3<f32>(1f, _e687, 1f)) / vec3(_e693)) + vec3<f32>(0.001f, 0.001f, 0.001f)));
phi_6135_ = _e687;
}
let _e699 = phi_6135_;
if _e677 {
let _e700 = (*z);
let _e702 = tsHit[_e700];
bq = _e702;
let _e703 = (*z);
let _e705 = tsHn[_e703];
n = _e705;
}
phi_6204_ = 1f;
phi_6182_ = -9f;
phi_6142_ = max(length(_e656), length(_e658));
if _e668 {
let _e706 = g_1;
param_34 = _e706;
let _e707 = tsH_f((&param_34));
let _e709 = q_2[1u];
param_35 = _e709;
let _e710 = tsDig_f((&param_35));
let _e713 = g_1;
param_36 = (_e713 + vec2<f32>(0.04f, 0f));
let _e715 = tsH_f((&param_36));
let _e717 = g_1;
param_37 = (_e717 + vec2<f32>(0f, 0.04f));
let _e719 = tsH_f((&param_37));
n = normalize(vec3<f32>((_e707 - _e715), 0.04f, (_e707 - _e719)));
let _e725 = given.uOwn[6i];
if (_e725 > 0f) {
let _e727 = g_1;
param_38 = _e727;
let _e728 = tsH_f((&param_38));
let _e729 = n;
let _e730 = g_1;
param_39 = (_e730 + vec2<f32>(0.012f, 0f));
let _e732 = tsH_f((&param_39));
let _e734 = g_1;
param_40 = (_e734 + vec2<f32>(0f, 0.012f));
let _e736 = tsH_f((&param_40));
n = normalize(mix(_e729, normalize(vec3<f32>((_e728 - _e732), 0.012f, (_e728 - _e736))), vec3(max(_e725, 0f))));
}
let _e744 = q_2[1u];
let _e746 = g_1;
g_1 = (_e746 + (vec2<f32>(0.3f, 1.1f) * _e744));
phi_6204_ = select(1f, 0f, (_e710 > -0.012f));
phi_6182_ = _e710;
phi_6142_ = 0.01f;
}
let _e749 = phi_6204_;
let _e751 = phi_6182_;
let _e753 = phi_6142_;
let _e754 = g_1;
let _e755 = (_e754 - vec2<f32>(0.45f, 1.35f));
let _e757 = ((_e754 - vec2<f32>(-0.98f, 0.93f)) * vec2<f32>(1.6666666f, 1.3513514f));
wq = _e757;
lq = vec2<f32>(dot(_e755, vec2<f32>(0.819f, 0.574f)), dot(_e755, vec2<f32>(-0.574f, 0.819f)));
let _e764 = wq[0u];
param_41 = ((_e764 * 3.3f) + 1f);
let _e767 = tsW_f((&param_41));
let _e771 = wq[1u];
let _e773 = wq[0u];
param_42 = ((_e771 * 5f) + (_e773 * 4f));
let _e776 = tsW_f((&param_42));
let _e780 = (*id);
if (_e780 == 1i) {
let _e784 = given.uOwn[5i];
phi_6130_ = mix(((((length(_e757) - 1f) - (0.1f * _e767)) - (0.07f * _e776)) * 0.5f), -0.3f, clamp(_e784, 0f, 1f));
} else {
phi_6130_ = 1f;
}
let _e788 = phi_6130_;
let _e789 = g_1;
phi_6150_ = ((_e789 * 2.1f) + vec2<f32>(3f, 3f));
if (_e788 < 0.05f) {
let _e795 = g_1;
let _e798 = g_1[1u];
param_43 = (_e798 * 3f);
let _e800 = tsW_f((&param_43));
phi_6150_ = ((_e795 * vec2<f32>(5f, 22f)) + vec2((3f * _e800)));
}
let _e805 = phi_6150_;
phi_6159_ = (_e789 * 55f);
phi_6154_ = (_e789 * 9f);
if _e673 {
let _e806 = n;
let _e807 = tsRt;
let _e809 = tsUp;
let _e817 = ((vec2<f32>(dot(_e806, _e807), (dot(_e806, _e809) * _e699)) * 6f) + vec2((f32(_e680) * 7f)));
phi_6159_ = _e817;
phi_6154_ = (_e817 * 2.7f);
}
let _e820 = phi_6159_;
let _e822 = phi_6154_;
phi_6153_ = _e822;
if _e677 {
let _e824 = bq[0u];
let _e826 = bq[2u];
let _e829 = bq[1u];
phi_6153_ = (vec2<f32>((_e824 + _e826), _e829) * 30f);
}
let _e833 = phi_6153_;
let _e834 = (*id);
phi_6152_ = _e833;
phi_6147_ = _e805;
if (_e834 == 3i) {
let _e836 = g_1;
phi_6152_ = (_e836 * vec2<f32>(3f, 60f));
phi_6147_ = (_e836 * vec2<f32>(1.2f, 17f));
}
let _e840 = phi_6152_;
let _e842 = phi_6147_;
if _e671 {
param_44 = 0.035f;
param_45 = 0.008f;
param_46 = _e753;
let _e843 = tsS_f((&param_44), (&param_45), (&param_46));
phi_6145_ = _e843;
} else {
phi_6145_ = 1f;
}
let _e845 = phi_6145_;
param_47 = _e842;
let _e846 = noise_f((&param_47));
param_48 = _e840;
let _e847 = noise_f((&param_48));
let _e849 = n[1u];
let _e850 = (_e847 - 0.5f);
param_49 = 0.66f;
param_50 = 0.42f;
param_51 = (_e849 + (0.25f * _e850));
let _e853 = tsS_f((&param_49), (&param_50), (&param_51));
param_52 = _e820;
let _e854 = tsGrain_f((&param_52));
gr = _e854;
let _e856 = gr[0u];
let _e857 = mix(0.5f, _e856, _e845);
if _e673 {
let _e859 = tsL;
let _e860 = tsRt;
let _e863 = tsL[1u];
phi_6161_ = vec2<f32>(dot(_e859, _e860), _e863);
} else {
let _e865 = tsL;
phi_6161_ = _e865.xz;
}
let _e868 = phi_6161_;
let _e871 = ((dot(_e854.yz, _e868) * 0.4f) * _e845);
phi_6162_ = vec3<f32>(0f, 0f, 0f);
if _e671 {
let _e872 = tsMoss;
let _e873 = tsGrass;
let _e879 = given.uOwn[2i];
param_53 = 0.3f;
param_54 = 0.62f;
param_55 = (((_e846 * 0.65f) + (_e847 * 0.35f)) - (0.3f * max(_e879, 0f)));
let _e883 = tsS_f((&param_53), (&param_54), (&param_55));
param_56 = vec3<f32>(0.5f, 0.38f, 0.12f);
param_57 = vec3<f32>(0.9f, 0.9f, 0.9f);
param_58 = vec3<f32>(0.78f, 0.58f, 0.32f);
let _e886 = tsLand_f((&param_56), (&param_57), (&param_58));
param_59 = 0.5f;
param_60 = 0.78f;
param_61 = (((_e847 * 0.45f) + ((0.55f * _e846) * (1.2f - _e846))) - (0.25f * _e879));
let _e894 = tsS_f((&param_59), (&param_60), (&param_61));
phi_6162_ = (mix(mix(_e872, _e873, vec3(_e883)), _e886, vec3((0.85f * _e894))) * (0.65f + (0.7f * _e857)));
}
let _e902 = phi_6162_;
phi_6238_ = _e871;
phi_6211_ = _e902;
if _e668 {
let _e903 = tsPc;
let _e906 = tsPc[3u];
let _e910 = tsPc[3u];
param_62 = _e902;
param_63 = (_e903.xyz / vec3(max(_e906, 0.05f)));
param_64 = (_e910 * 0.5f);
let _e912 = tsDye_f((&param_62), (&param_63), (&param_64));
let _e915 = given.uOwn[6i];
phi_6189_ = _e912;
phi_6188_ = _e853;
if (_e915 > 0f) {
let _e918 = q_2[1u];
let _e923 = ((floor(((_e918 * 7.142857f) + 0.2f)) * 2f) + 1f);
param_65 = (_e923 - (floor((_e923 / 5f)) * 5f));
let _e928 = kindColour_f((&param_65));
let _e933 = n[1u];
let _e938 = max(_e915, 0f);
param_66 = 0.02f;
param_67 = -0.02f;
param_68 = _e751;
let _e940 = tsS_f((&param_66), (&param_67), (&param_68));
phi_6189_ = mix(_e912, (((_e928 * _e928) * (0.82f + (0.24f * _e857))) * (0.75f + (0.25f * step(0.5f, _e933)))), vec3(((0.94f * _e938) * _e940)));
phi_6188_ = (_e853 * (1f - _e938));
}
let _e947 = phi_6189_;
let _e949 = phi_6188_;
phi_6191_ = _e949;
phi_6190_ = _e947;
if (_e915 < 0f) {
let _e952 = max(-(_e915), 0f);
let _e955 = q_2[1u];
param_69 = ((_e955 * 34f) + (2f * _e847));
let _e959 = tsW_f((&param_69));
param_70 = 0.86f;
param_71 = 0.6f;
let _e967 = n[1u];
param_72 = _e967;
let _e968 = tsS_f((&param_70), (&param_71), (&param_72));
phi_6191_ = mix(_e949, 0f, _e952);
phi_6190_ = mix(_e947, (mix(vec3<f32>(0.5f, 0.25f, 0.13f), vec3<f32>(0.75f, 0.5f, 0.3f), vec3((0.5f + (0.5f * _e959)))) * (0.7f + (0.5f * _e846))), vec3((_e952 * _e968)));
}
let _e973 = phi_6191_;
let _e975 = phi_6190_;
let _e984 = given.uOwn[1i];
param_73 = -0.16f;
param_74 = -0.13f;
param_75 = _e751;
let _e994 = tsS_f((&param_73), (&param_74), (&param_75));
let _e995 = n[1u];
phi_6238_ = (_e871 * (_e749 - ((0.7f * _e973) * _e749)));
phi_6211_ = mix(mix(_e975, mix(mix(vec3<f32>(0.3f, 0.25f, 0.2f), vec3<f32>(0.58f, 0.5f, 0.4f), vec3((0.5f * (_e846 + _e847)))), vec3<f32>(0.7f, 0.42f, 0.22f), vec3((0.7f * clamp(_e984, 0f, 1f)))), vec3(_e973)), (vec3<f32>(0.34f, 0.31f, 0.29f) * (0.7f + (0.6f * _e847))), vec3((_e994 * step(_e995, 0.5f))));
}
let _e1005 = phi_6238_;
let _e1007 = phi_6211_;
let _e1010 = given.uOwn[6i];
let _e1012 = (*id);
phi_6212_ = _e1007;
if ((_e1010 > 0f) && (_e1012 == 1i)) {
let _e1017 = given.uKind[0i];
phi_6212_ = mix(_e1007, ((_e1017 * _e1017) * (0.8f + (0.3f * _e857))), vec3((0.85f * max(_e1010, 0f))));
}
let _e1027 = phi_6212_;
let _e1028 = (*id);
phi_6422_ = 0f;
phi_6389_ = _e749;
phi_6347_ = 0f;
phi_6324_ = _e1027;
phi_6306_ = _e1005;
if (_e1028 == 1i) {
param_76 = 0.1f;
param_77 = 0.04f;
param_78 = _e788;
let _e1033 = tsS_f((&param_76), (&param_77), (&param_78));
param_79 = (0.02f + _e753);
param_80 = (-0.02f - _e753);
param_81 = _e788;
let _e1038 = tsS_f((&param_79), (&param_80), (&param_81));
param_82 = 0f;
param_83 = -0.28f;
param_84 = _e788;
let _e1039 = tsS_f((&param_82), (&param_83), (&param_84));
let _e1049 = lq[0u];
let _e1051 = lq[1u];
phi_6456_ = select(-1f, 1f, ((_e1049 * _e1051) > 0f));
phi_6441_ = 0f;
phi_6327_ = mix(mix(_e1027, (vec3<f32>(0.52f, 0.42f, 0.27f) * (0.6f + (0.8f * _e847))), vec3(_e1033)), (mix(vec3<f32>(0.04f, 0.3f, 0.34f), vec3<f32>(0.015f, 0.1f, 0.17f), vec3(_e1039)) + vec3(((0.05f * _e846) * _e846))), vec3(_e1038));
phi_6236_ = _e1005;
phi_6233_ = _e1038;
phi_6231_ = 0i;
loop {
let _e1056 = phi_6456_;
let _e1058 = phi_6441_;
let _e1060 = phi_6327_;
let _e1062 = phi_6236_;
let _e1064 = phi_6233_;
let _e1066 = phi_6231_;
local_6 = _e1064;
local_7 = _e1062;
local_15 = _e1058;
local_16 = _e1064;
local_17 = _e1060;
let _e1067 = (_e1066 < 2i);
phi_2890_ = _e1067;
if _e1067 {
let _e1068 = (_e1066 == 0i);
phi_2889_ = _e1068;
if !(_e1068) {
let _e1070 = lq[0u];
phi_2889_ = (abs(_e1070) < 0.6f);
}
let _e1074 = phi_2889_;
phi_2890_ = _e1074;
}
let _e1076 = phi_2890_;
if _e1076 {
let _e1077 = lq[0u];
let _e1078 = lq[1u];
let _e1080 = vec2<f32>(_e1077, (_e1078 * _e1056));
v = _e1080;
let _e1082 = v[0u];
let _e1085 = v[0u];
let _e1087 = clamp((_e1085 * 0.3846154f), -0.99f, 0.99f);
let _e1091 = v[0u];
phi_6468_ = sqrt((1f - (_e1087 * _e1087)));
phi_6465_ = _e1087;
if (abs(_e1091) > 1.9f) {
let _e1095 = v[1u];
let _e1097 = clamp((_e1095 * 0.9090909f), -1f, 1f);
let _e1104 = (sqrt((0.5f + (0.5f * sqrt((1f - (_e1097 * _e1097)))))) * select(1f, -1f, (_e1082 < 0f)));
phi_6468_ = ((0.5f * _e1097) / _e1104);
phi_6465_ = _e1104;
}
let _e1108 = phi_6468_;
let _e1110 = phi_6465_;
phi_6467_ = _e1108;
phi_6464_ = _e1110;
phi_6458_ = 0i;
loop {
let _e1112 = phi_6467_;
let _e1114 = phi_6464_;
let _e1116 = phi_6458_;
local = _e1114;
local_1 = _e1112;
local_2 = _e1114;
local_3 = _e1112;
local_4 = _e1114;
local_5 = _e1114;
if (_e1116 < 2i) {
let _e1122 = (_e1080 - vec2<f32>((2.6f * _e1114), ((2.2f * _e1114) * _e1112)));
k_4 = _e1122;
r_1 = vec2<f32>((2.6f * _e1112), (2.2f * (1f - ((2f * _e1114) * _e1114))));
phi_6497_ = _e1112;
phi_6496_ = _e1114;
if (_e1116 < 1i) {
let _e1130 = r_1;
let _e1133 = (dot(_e1122, _e1130) / dot(_e1130, _e1130));
a_2 = normalize(vec2<f32>((_e1114 + (_e1112 * _e1133)), (_e1112 - (_e1114 * _e1133))));
let _e1141 = a_2[0u];
let _e1143 = a_2[1u];
phi_6497_ = _e1143;
phi_6496_ = _e1141;
}
let _e1145 = phi_6497_;
let _e1147 = phi_6496_;
local_13 = _e1145;
local_14 = _e1147;
continue;
} else {
break;
}
continuing {
let _e1745 = local_13;
phi_6467_ = _e1745;
let _e1748 = local_14;
phi_6464_ = _e1748;
phi_6458_ = (_e1116 + 1i);
}
}
let _e1149 = r_1;
r_1 = normalize(_e1149);
let _e1152 = k_4[1u];
let _e1154 = r_1[0u];
let _e1157 = k_4[0u];
let _e1159 = r_1[1u];
let _e1161 = ((_e1152 * _e1154) - (_e1157 * _e1159));
let _e1162 = k_4;
phi_6462_ = _e1161;
if (dot(_e1162, _e1162) > ((_e1161 * _e1161) + 0.05f)) {
phi_6462_ = 9f;
}
let _e1168 = phi_6462_;
let _e1169 = r_1[0u];
let _e1170 = r_1[1u];
param_85 = vec2<f32>(_e1169, (_e1170 * _e1056));
let _e1173 = tsTurn_f((&param_85));
r_1 = _e1173;
let _e1174 = r_1[1u];
let _e1176 = r_1[0u];
let _e1178 = (vec2<f32>(-(_e1174), _e1176) * _e1056);
let _e1179 = abs(_e1168);
let _e1181 = local;
let _e1183 = local_1;
let _e1186 = local_2;
let _e1188 = local_3;
let _e1191 = local_4;
let _e1194 = local_5;
let _e1201 = ((atan2(_e1181, _e1183) + ((_e1186 * _e1188) * (0.283f + (0.2064f * (1f - ((2f * _e1191) * _e1194)))))) * 16.55f);
let _e1202 = tsJx;
let _e1204 = tsJy;
let _e1207 = length(vec2<f32>(dot(_e1178, _e1202), dot(_e1178, _e1204)));
let _e1208 = (_e1207 + 0.0001f);
let _e1209 = tsJx;
let _e1211 = tsJy;
let _e1214 = length(vec2<f32>(dot(_e1173, _e1209), dot(_e1173, _e1211)));
let _e1215 = (_e1214 + 0.0001f);
param_86 = (_e1207 + 0.0251f);
param_87 = (-0.0251f - _e1207);
param_88 = ((_e1179 - 0.22f) - (0.06f * _e850));
let _e1221 = tsS_f((&param_86), (&param_87), (&param_88));
param_89 = 0.09f;
param_90 = 0.04f;
param_91 = _e1215;
let _e1225 = tsS_f((&param_89), (&param_90), (&param_91));
let _e1228 = tsSnow;
param_92 = ((_e1168 * 90f) + (5f * floor(_e1201)));
let _e1243 = tsW_f((&param_92));
let _e1249 = (-0.0001f - _e1207);
param_93 = _e1208;
param_94 = _e1249;
param_95 = (_e1179 - 0.165f);
let _e1251 = tsS_f((&param_93), (&param_94), (&param_95));
param_96 = _e1215;
param_97 = (-0.0001f - _e1214);
param_98 = (abs(((fract(_e1201) - 0.5f) * 0.1412f)) - 0.036f);
let _e1255 = tsS_f((&param_96), (&param_97), (&param_98));
let _e1260 = tsL;
param_99 = _e1208;
param_100 = _e1249;
param_101 = (abs((abs((_e1168 + (0.045f * dot(_e1260.xz, _e1178)))) - 0.09f)) - 0.012f);
let _e1269 = tsS_f((&param_99), (&param_100), (&param_101));
param_102 = _e1208;
param_103 = _e1249;
param_104 = (abs((_e1179 - 0.09f)) - 0.013f);
let _e1276 = tsS_f((&param_102), (&param_103), (&param_104));
local_8 = -(_e1056);
local_9 = max(_e1058, (_e1276 * clamp((0.016f / _e1208), 0f, 1f)));
local_10 = (mix(mix(_e1060, mix(mix(vec3<f32>(0.2f, 0.16f, 0.13f), vec3<f32>(0.5f, 0.43f, 0.35f), vec3(_e857)), vec3<f32>(0.75f, 0.77f, 0.8f), vec3((_e1228 * 0.6f))), vec3(_e1221)), (vec3<f32>(0.2f, 0.1f, 0.05f) * ((0.75f + (0.25f * _e1243)) + (0.3f * _e847))), vec3((_e1251 * mix(0.5f, _e1255, _e1225)))) * (1f - (0.6f * _e1269)));
local_11 = (_e1062 * (1f - (0.4f * _e1221)));
local_12 = (_e1064 * (1f - _e1221));
continue;
} else {
break;
}
continuing {
let _e1725 = local_8;
phi_6456_ = _e1725;
let _e1728 = local_9;
phi_6441_ = _e1728;
let _e1731 = local_10;
phi_6327_ = _e1731;
let _e1734 = local_11;
phi_6236_ = _e1734;
let _e1737 = local_12;
phi_6233_ = _e1737;
phi_6231_ = (_e1066 + 1i);
}
}
let _e1284 = local_6;
let _e1287 = local_7;
let _e1289 = g_1;
let _e1290 = (_e1289 - vec2<f32>(1.06f, 3.03f));
tq = _e1290;
let _e1292 = tq[0u];
let _e1295 = tq[1u];
if (abs(((_e1292 * 0.8f) - (_e1295 * 0.6f))) < 0.4f) {
param_105 = 0.2f;
param_106 = 0.55f;
param_107 = abs(dot(_e1290, vec2<f32>(0.6f, 0.8f)));
let _e1302 = tsS_f((&param_105), (&param_106), (&param_107));
phi_6240_ = _e1302;
} else {
phi_6240_ = 1f;
}
let _e1304 = phi_6240_;
let _e1764 = local_15;
phi_6422_ = _e1764;
phi_6389_ = _e1304;
let _e1768 = local_16;
phi_6347_ = _e1768;
let _e1771 = local_17;
phi_6324_ = _e1771;
phi_6306_ = (_e1287 * (1f - _e1284));
}
let _e1306 = phi_6422_;
let _e1308 = phi_6389_;
let _e1310 = phi_6347_;
let _e1312 = phi_6324_;
let _e1314 = phi_6306_;
let _e1315 = (*id);
phi_6323_ = _e1312;
if (_e1315 == 3i) {
param_108 = 0.12f;
param_109 = 0.02f;
param_110 = _e753;
let _e1320 = tsS_f((&param_108), (&param_109), (&param_110));
let _e1324 = tsRim;
phi_6323_ = (mix(vec3<f32>(0.13f, 0.055f, 0.025f), vec3<f32>(0.32f, 0.15f, 0.065f), vec3(mix(0.5f, ((_e846 * 0.6f) + (_e847 * 0.4f)), _e1320))) * _e1324);
}
let _e1327 = phi_6323_;
phi_6322_ = _e1327;
if _e673 {
let _e1334 = (_e680 - (i32(floor((f32(_e680) / f32(5i)))) * 5i));
if (_e680 < 8i) {
let _e1336 = tsLeaf;
let _e1337 = tsGrass;
param_111 = _e1334;
let _e1344 = tsLv_f((&param_111));
param_112 = mix(_e1336, _e1337, vec3((fract((f32(_e680) * 0.618f)) * 0.7f)));
let _e1349 = given.uKind[_e1334];
param_113 = _e1349;
param_114 = (min(_e1344, 1f) * 0.42f);
let _e1350 = tsDye_f((&param_112), (&param_113), (&param_114));
phi_6247_ = _e1350;
} else {
if (_e680 < 10i) {
let _e1353 = given.uHits;
phi_6246_ = (vec3<f32>(0.8f, 0.8f, 0.8f) * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(2f, 0.9f, 0.3f) * _e1353)));
} else {
let _e1357 = tsLeaf;
param_115 = (f32((_e680 - 10i)) * 0.26f);
let _e1362 = kindColour_f((&param_115));
let _e1363 = tsTn;
param_116 = (_e1357 * 0.8f);
param_117 = _e1362;
param_118 = ((0.5f * _e1363) - 1.2f);
let _e1366 = tsDye_f((&param_116), (&param_117), (&param_118));
phi_6246_ = _e1366;
}
let _e1368 = phi_6246_;
phi_6247_ = _e1368;
}
let _e1370 = phi_6247_;
if ((_e680 == 8i) || (_e680 == 9i)) {
phi_6248_ = (0.8f + (0.3f * _e857));
} else {
phi_6248_ = ((0.45f + ((1.1f * _e847) * _e857)) + (0.35f * _e847));
}
let _e1382 = phi_6248_;
phi_6322_ = (_e1370 * _e1382);
}
let _e1385 = phi_6322_;
phi_6411_ = vec3<f32>(0f, 0f, 0f);
phi_6321_ = _e1385;
if _e677 {
let _e1386 = n[1u];
let _e1387 = step(0.3f, _e1386);
let _e1389 = bq[0u];
let _e1396 = bq[1u];
let _e1403 = bq[0u];
let _e1405 = fract((_e1403 * 9.5f));
let _e1406 = (_e680 == 4i);
if _e1406 {
phi_6252_ = vec3<f32>(0.6f, 0.045f, 0.03f);
} else {
if (_e680 == 5i) {
phi_6251_ = mix(vec3<f32>(0.65f, 0.45f, 0.12f), vec3<f32>(0.05f, 0.09f, 0.065f), vec3(step(0.06f, _e1405)));
} else {
if (_e680 == 6i) {
phi_6250_ = vec3<f32>(0.02f, 0.02f, 0.02f);
} else {
phi_6250_ = select(vec3<f32>(0.42f, 0.1f, 0.06f), vec3<f32>(0.75f, 0.6f, 0.36f), vec3((_e680 == 7i)));
}
let _e1416 = phi_6250_;
phi_6251_ = _e1416;
}
let _e1418 = phi_6251_;
phi_6252_ = _e1418;
}
let _e1420 = phi_6252_;
if (_e680 < 4i) {
let _e1424 = given.uKind[_e680];
let _e1427 = bq[1u];
let _e1431 = bq[1u];
let _e1436 = tsGlow;
param_119 = _e680;
let _e1439 = tsLv_f((&param_119));
let _e1442 = given.uKeys;
phi_6268_ = (mix((_e1436 * 0.5f), _e1424, vec3<f32>(0.25f, 0.25f, 0.25f)) * ((0.3f + _e1439) + _e1442));
phi_6260_ = ((step(abs((fract((_e1389 * 10f)) - 0.5f)), 0.34f) * step(abs((_e1396 - 0.06f)), 0.036f)) * (1f - _e1387));
phi_6254_ = (mix(mix(vec3<f32>(0.6f, 0.46f, 0.25f), (_e1424 * _e1424), vec3<f32>(0.55f, 0.55f, 0.55f)), vec3<f32>(0.75f, 0.66f, 0.46f), vec3(step(0.115f, _e1427))) * (0.1f + (0.9f * step(-0.09f, _e1431))));
} else {
if _e1406 {
let _e1445 = bq[1u];
let _e1449 = bq[0u];
phi_6253_ = (step(abs((_e1445 - 0.07f)), 0.045f) * step(abs(_e1449), 0.05f));
} else {
phi_6253_ = 0f;
}
let _e1454 = phi_6253_;
phi_6268_ = vec3<f32>(0f, 0f, 0f);
phi_6260_ = _e1454;
phi_6254_ = _e1420;
}
let _e1456 = phi_6268_;
let _e1458 = phi_6260_;
let _e1460 = phi_6254_;
phi_6302_ = _e1460;
if (_e680 < 5i) {
phi_6302_ = mix(_e1460, vec3<f32>(0.18f, 0.18f, 0.18f), vec3(_e1387));
}
let _e1465 = phi_6302_;
phi_6266_ = _e1456;
phi_6258_ = _e1458;
if (_e680 == 7i) {
let _e1467 = bq[0u];
let _e1473 = bq[1u];
let _e1478 = tsGlow;
let _e1480 = given.uKeys;
phi_6266_ = (_e1478 * (0.6f + _e1480));
phi_6258_ = (step(abs((fract((_e1467 * 5.26f)) - 0.5f)), 0.26f) * step(abs((_e1473 + 0.02f)), 0.085f));
}
let _e1484 = phi_6266_;
let _e1486 = phi_6258_;
phi_6300_ = _e1465;
if (_e680 == 8i) {
let _e1494 = tsSnow;
phi_6300_ = mix((vec3<f32>(0.5f, 0.1f, 0.055f) * (0.8f + (0.35f * step(0.5f, fract((_e1405 * 2f)))))), vec3<f32>(0.85f, 0.87f, 0.92f), vec3((_e1494 * 0.8f)));
}
let _e1499 = phi_6300_;
phi_6264_ = _e1484;
phi_6256_ = _e1486;
if (_e680 == 11i) {
let _e1501 = bq[1u];
let _e1504 = given.uHits;
phi_6264_ = (vec3<f32>(3f, 0.3f, 0.1f) * (0.3f + (2f * _e1504)));
phi_6256_ = step(0.2f, _e1501);
}
let _e1509 = phi_6264_;
let _e1511 = phi_6256_;
phi_6411_ = (_e1509 * _e1511);
phi_6321_ = (mix(_e1499, vec3<f32>(0.06f, 0.06f, 0.06f), vec3(_e1511)) * (0.85f + (0.3f * _e847)));
}
let _e1519 = phi_6411_;
let _e1521 = phi_6321_;
if _e671 {
let _e1522 = n;
let _e1524 = tsL[0u];
let _e1526 = tsL[2u];
n = normalize((_e1522 - (vec3<f32>(_e1524, 0f, _e1526) * _e1314)));
}
let _e1531 = (*id);
phi_6338_ = _e1521;
if (_e1531 != 3i) {
param_120 = _e1521;
let _e1533 = tsPaint_f((&param_120));
phi_6338_ = _e1533;
}
let _e1535 = phi_6338_;
let _e1536 = n;
let _e1538 = (_e654 + (_e1536 * 0.015f));
let _e1541 = given.uOwn[2i];
param_121 = vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f);
param_122 = vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f);
param_123 = 0.2f;
param_124 = vec4((35f / (0.01f + clamp((1f + (1.6f * _e1541)), 0f, 1f))));
param_125 = _e1538;
let _e1548 = tsShadow_f((&param_121), (&param_122), (&param_123), (&param_124), (&param_125));
phi_6334_ = _e1548;
if !(_e677) {
let _e1552 = tsBc[5i][0u];
let _e1553 = tsX0_;
let _e1556 = tsX0_;
let _e1559 = ((_e1553.xz * 0.5f) + (_e1556.yw * 0.5f));
let _e1565 = tsBc[5i][2u];
let _e1566 = tsZ0_;
let _e1569 = tsZ0_;
let _e1572 = ((_e1566.xz * 0.5f) + (_e1569.yw * 0.5f));
param_126 = vec4<f32>(_e1552, 1.27f, _e1559.x, _e1559.y);
param_127 = vec4<f32>(_e1565, 1.68f, _e1572.x, _e1572.y);
param_128 = 0.16f;
param_129 = vec4<f32>(40f, 11f, 18f, 18f);
param_130 = _e1538;
let _e1576 = tsShadow_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130));
phi_6334_ = (_e1548 * _e1576);
}
let _e1579 = phi_6334_;
if _e673 {
let _e1580 = n;
let _e1581 = tsL;
phi_6332_ = clamp((((dot(_e1580, _e1581) * 0.85f) + 0.2f) - (_e1314 * 1.1f)), 0f, 1f);
} else {
let _e1588 = n;
let _e1589 = tsL;
phi_6332_ = clamp(dot(_e1588, _e1589), 0f, 1f);
}
let _e1593 = phi_6332_;
let _e1595 = g_1[1u];
phi_6379_ = _e1579;
if ((_e1595 > 0.9f) && (_e1593 > 0f)) {
let _e1599 = tsL;
let _e1601 = (_e1538 + (_e1599 * 0.45f));
s = _e1601;
param_131 = _e1601.xz;
let _e1603 = tsH_f((&param_131));
let _e1605 = s[1u];
phi_6379_ = (_e1579 * (1f - clamp(((_e1603 - _e1605) * 5f), 0f, 1f)));
}
let _e1612 = phi_6379_;
let _e1615 = given.uOwn[7i];
phi_6412_ = _e1310;
phi_6404_ = 1f;
if (_e1615 < 0f) {
let _e1617 = g_1;
let _e1618 = tsPool;
let _e1619 = (_e1617 - _e1618);
let _e1621 = given.uVar;
let _e1622 = (_e1621 < 0.5f);
let _e1633 = mix(1f, (0.012f + (select(1.1f, 2.1f, _e1622) * exp((-(dot(_e1619, _e1619)) * select(1f, 0.55f, _e1622))))), max(-(_e1615), 0f));
phi_6412_ = (_e1310 * clamp(_e1633, 0f, 1f));
phi_6404_ = _e1633;
}
let _e1637 = phi_6412_;
let _e1639 = phi_6404_;
let _e1640 = tsSun;
let _e1644 = tsSky;
let _e1645 = n[1u];
let _e1656 = tsP1_;
let _e1657 = (_e654 - _e1656);
let _e1658 = tsP2_;
let _e1659 = (_e654 - _e1658);
let _e1660 = tsC1_;
let _e1666 = tsC2_;
let _e1675 = tsSky;
let _e1677 = tsSun;
let _e1690 = tsSun;
let _e1694 = tsSky;
return mix((((((_e1535 * ((((_e1640 * _e1593) * _e1612) * 1.2f) + ((_e1644 * (0.68f + (0.42f * _e1645))) * (0.12f + (0.88f * _e1308))))) * _e1639) + _e1519) + (_e1535 * ((_e1660 / vec3((1f + (9f * dot(_e1657, _e1657))))) + (_e1666 / vec3((1f + (30f * dot(_e1659, _e1659)))))))) + (((((_e1675 * 0.5f) + ((_e1677 * 0.35f) * _e1612)) * _e1637) * (0.05f + ((_e666 * _e666) * 1.4f))) * (0.6f + (0.8f * _e846)))), ((((_e1690 * (0.03f + (0.24f * _e1612))) + (_e1694 * 0.4f)) * _e1308) * _e1639), vec3(clamp(_e1306, 0f, 1f)));
}
fn tsRoom_f(rd: ptr<function, vec3<f32>>, az: ptr<function, f32>) -> vec3<f32> {
var d: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var w: vec2<f32>;
var c_11: vec2<f32>;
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
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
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
var param_193: f32;
var param_194: f32;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec3<f32>;
var param_207: vec3<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var phi_6116_: f32;
var phi_6117_: f32;
var phi_6119_: vec3<f32>;
var phi_6120_: vec3<f32>;
let _e620 = (*az);
let _e622 = (*rd)[1u];
let _e623 = (*rd);
let _e629 = vec2<f32>(_e620, ((_e622 / max(length(_e623.xz), 0.1f)) + 0.1f));
d = _e629;
let _e630 = (*az);
param_132 = 3.0815926f;
param_133 = 3.1415927f;
param_134 = abs(_e630);
let _e632 = tsS_f((&param_132), (&param_133), (&param_134));
param_135 = 0.5f;
param_136 = -0.9f;
let _e635 = d[0u];
param_137 = _e635;
let _e636 = tsS_f((&param_135), (&param_136), (&param_137));
let _e637 = (*az);
if (_e637 > 0f) {
phi_6116_ = (_e632 * 0.5f);
} else {
phi_6116_ = (_e632 * -0.5f);
}
let _e641 = phi_6116_;
param_138 = -0.3f;
param_139 = 0.06f;
let _e646 = d[1u];
param_140 = _e646;
let _e647 = tsS_f((&param_138), (&param_139), (&param_140));
let _e651 = tsSun;
let _e653 = tsSky;
w = (abs((_e629 - vec2<f32>(0.19f, 0.33f))) - vec2<f32>(0.17f, 0.36f));
c_11 = (_e629 - vec2<f32>(-0.44f, 0.04f));
let _e661 = d[0u];
let _e663 = d[1u];
let _e665 = ((_e661 - 0.4f) - (0.1f * _e663));
let _e666 = tsDay;
let _e667 = d[0u];
param_141 = 0f;
param_142 = 0.035f;
param_143 = abs((_e667 - 0.19f));
let _e670 = tsS_f((&param_141), (&param_142), (&param_143));
let _e674 = d[1u];
param_144 = 0f;
param_145 = 0.04f;
param_146 = abs((_e674 - 0.12f));
let _e677 = tsS_f((&param_144), (&param_145), (&param_146));
let _e682 = w[0u];
let _e684 = w[1u];
param_147 = 0.05f;
param_148 = -0.04f;
param_149 = max(_e682, _e684);
let _e686 = tsS_f((&param_147), (&param_148), (&param_149));
let _e689 = tsDay;
param_150 = (_e665 * 80f);
let _e692 = tsW_f((&param_150));
param_151 = 0.13f;
param_152 = 0.07f;
param_153 = abs(_e665);
let _e697 = tsS_f((&param_151), (&param_152), (&param_153));
let _e702 = c_11[0u];
let _e707 = c_11[0u];
let _e711 = c_11[1u];
let _e719 = tsSun;
let _e721 = tsSky;
let _e724 = c_11[1u];
param_154 = 0.026f;
param_155 = -0.02f;
param_156 = max(min((abs((abs(_e702) - 0.15f)) - 0.014f), max((abs(_e707) - 0.15f), (abs((abs((_e711 - 0.03f)) - 0.09f)) - 0.02f))), (_e724 - 0.2f));
let _e727 = tsS_f((&param_154), (&param_155), (&param_156));
let _e730 = d[0u];
if (_e730 < 0f) {
let _e732 = d[0u];
let _e735 = d[0u];
phi_6117_ = min((-0.85f - _e732), (2.4f + _e735));
} else {
let _e738 = d[0u];
let _e740 = d[0u];
phi_6117_ = min((_e738 - 1f), (2.4f - _e740));
}
let _e744 = phi_6117_;
let _e745 = d[0u];
let _e747 = (abs(_e745) - 1.65f);
let _e748 = d[0u];
let _e751 = given.uTravel;
let _e754 = d[1u];
param_157 = (_e754 * 11f);
let _e756 = tsW_f((&param_157));
param_158 = (((_e748 * 7f) + (_e751 * 0.01f)) + (2f * _e756));
let _e759 = tsW_f((&param_158));
let _e761 = d[1u];
let _e763 = d[0u];
param_159 = ((_e761 * 19f) + (_e763 * 3f));
let _e766 = tsW_f((&param_159));
let _e769 = d[1u];
param_160 = 0.36f;
param_161 = 0.48f;
param_162 = (0.4f + ((0.2f * _e759) * _e766));
let _e775 = tsS_f((&param_160), (&param_161), (&param_162));
param_163 = 0f;
param_164 = 0.2f;
let _e778 = d[1u];
param_165 = _e778;
let _e779 = tsS_f((&param_163), (&param_164), (&param_165));
let _e782 = d[1u];
let _e784 = d[0u];
param_166 = (_e784 * 4f);
let _e786 = tsW_f((&param_166));
let _e789 = d[0u];
param_167 = (_e789 * 9f);
let _e791 = tsW_f((&param_167));
param_168 = 0.004f;
param_169 = -0.004f;
param_170 = (((_e782 - 0.17f) - (0.05f * _e786)) - (0.03f * _e791));
let _e794 = tsS_f((&param_168), (&param_169), (&param_170));
let _e797 = tsPc;
let _e800 = tsPc[3u];
let _e804 = tsPc[3u];
param_171 = mix(mix(mix(vec3<f32>(0.75f, 0.72f, 0.6f), vec3<f32>(0.22f, 0.42f, 0.6f), vec3(clamp(((_e769 * 2f) + 0.1f), 0f, 1f))), vec3<f32>(0.85f, 0.82f, 0.74f), vec3(_e775)), mix(vec3<f32>(0.3f, 0.4f, 0.3f), vec3<f32>(0.42f, 0.5f, 0.5f), vec3(_e779)), vec3(_e794));
param_172 = (_e797.xyz / vec3(max(_e800, 0.05f)));
param_173 = (_e804 * 0.6f);
let _e806 = tsDye_f((&param_171), (&param_172), (&param_173));
let _e808 = given.uLoop;
param_174 = 0.012f;
param_175 = -0.012f;
param_176 = (length((_e629 - vec2<f32>((-2.4f + (1.5f * _e808)), 0.3f))) - 0.07f);
let _e815 = tsS_f((&param_174), (&param_175), (&param_176));
param_177 = 0f;
param_178 = 0.06f;
param_179 = _e808;
let _e816 = tsS_f((&param_177), (&param_178), (&param_179));
param_180 = 1f;
param_181 = 0.94f;
param_182 = _e808;
let _e818 = tsS_f((&param_180), (&param_181), (&param_182));
let _e822 = tsSun;
let _e824 = tsSky;
let _e829 = abs(_e747);
param_183 = 0.5f;
param_184 = 0f;
param_185 = _e829;
let _e830 = tsS_f((&param_183), (&param_184), (&param_185));
param_186 = 0.012f;
param_187 = 0f;
param_188 = _e829;
let _e833 = tsS_f((&param_186), (&param_187), (&param_188));
param_189 = -0.015f;
param_190 = 0.015f;
param_191 = _e744;
let _e838 = tsS_f((&param_189), (&param_190), (&param_191));
param_192 = 0.95f;
param_193 = 0.93f;
let _e839 = d[1u];
param_194 = _e839;
let _e840 = tsS_f((&param_192), (&param_193), (&param_194));
let _e843 = mix(mix(mix(mix(((mix(vec3<f32>(0.5f, 0.33f, 0.2f), vec3<f32>(0.2f, 0.13f, 0.1f), vec3((_e636 + _e641))) * (0.4f + (0.6f * _e647))) * ((_e651 * 0.2f) + (_e653 * 0.7f))), ((_e666 * (0.45f + (0.55f * _e670))) * (0.5f + (0.5f * _e677))), vec3(_e686)), ((_e689 * vec3<f32>(0.6f, 0.3f, 0.17f)) * (0.5f + (0.16f * _e692))), vec3((0.9f * _e697))), (vec3<f32>(0.14f, 0.06f, 0.03f) * ((_e719 * 0.2f) + _e721)), vec3(_e727)), (mix(_e806, vec3<f32>(0.95f, 0.62f, 0.2f), vec3(((_e815 * _e816) * _e818))) * (((_e822 * 0.32f) + (_e824 * 0.8f)) * ((1f + ((0.16f * sign(_e747)) * _e830)) + (0.25f * _e833)))), vec3((_e838 * _e840)));
let _e846 = given.uOwn[7i];
phi_6119_ = _e843;
if (_e846 < 0f) {
phi_6119_ = (_e843 * (1f - (0.97f * max(-(_e846), 0f))));
}
let _e854 = phi_6119_;
phi_6120_ = _e854;
if (_e846 > 0f) {
let _e856 = (*rd)[1u];
let _e857 = (_e856 + 0.02f);
let _e858 = (*rd);
let _e863 = (_e858.xz / vec2((max(_e857, 0f) + 0.07f)));
param_195 = ((_e863 * 0.7f) + (vec2<f32>(0.01f, 0.004f) * _e751));
let _e867 = noise_f((&param_195));
param_196 = (((_e863 * 1.7f) + (vec2<f32>(0.016f, 0.006f) * _e751)) + vec2<f32>(7f, 7f));
let _e873 = noise_f((&param_196));
let _e876 = tsHaze;
let _e877 = tsSky;
let _e879 = tsHaze;
param_197 = 0f;
param_198 = 0.6f;
param_199 = _e857;
let _e882 = tsS_f((&param_197), (&param_198), (&param_199));
let _e885 = tsHaze;
param_200 = 0.5f;
param_201 = 0.75f;
param_202 = ((_e867 * 0.6f) + (0.4f * _e873));
let _e887 = tsS_f((&param_200), (&param_201), (&param_202));
param_203 = 0.02f;
param_204 = 0.12f;
param_205 = _e857;
let _e889 = tsS_f((&param_203), (&param_204), (&param_205));
let _e893 = tsPc;
let _e895 = tsPc[3u];
let _e899 = tsPc[3u];
param_206 = mix(mix(_e876, ((_e877 * 2.2f) + (_e879 * 0.25f)), vec3(_e882)), (_e885 * 1.25f), vec3(((0.7f * _e887) * _e889)));
param_207 = (_e893.xyz / vec3(max(_e895, 0.05f)));
param_208 = (_e899 * 0.4f);
let _e901 = tsDye_f((&param_206), (&param_207), (&param_208));
let _e902 = (*az);
let _e904 = (*rd)[1u];
let _e907 = length(vec2<f32>((_e902 - 0.55f), (_e904 - 0.16f)));
let _e908 = tsSun;
param_209 = 0.05f;
param_210 = 0.042f;
param_211 = _e907;
let _e909 = tsS_f((&param_209), (&param_210), (&param_211));
let _e917 = tsNight;
phi_6120_ = mix(_e854, (_e901 + ((_e908 * ((0.5f * _e909) + (0.1f * exp((_e907 * -5f))))) * (1f - (0.5f * _e917)))), vec3(max(_e846, 0f)));
}
let _e926 = phi_6120_;
return _e926;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_296_: bool;
var phi_303_: bool;
var phi_310_: bool;
let _e537 = (*uv)[0u];
let _e538 = (_e537 < 0f);
phi_296_ = _e538;
if !(_e538) {
let _e540 = (*uv)[0u];
phi_296_ = (_e540 > 1f);
}
let _e543 = phi_296_;
phi_303_ = _e543;
if !(_e543) {
let _e546 = (*uv)[1u];
phi_303_ = (_e546 < 0f);
}
let _e549 = phi_303_;
phi_310_ = _e549;
if !(_e549) {
let _e552 = (*uv)[1u];
phi_310_ = (_e552 > 1f);
}
let _e555 = phi_310_;
if _e555 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e556 = (*uv);
let _e557 = textureSample(uMapT, uMapS, _e556);
return _e557;
}
fn tsBall_f(i: ptr<function, i32>) -> vec4<f32> {
var param_212: f32;
var param_213: f32;
var param_214: f32;
var a_3: vec2<f32>;
var param_215: i32;
var phi_6121_: f32;
var phi_6122_: f32;
var phi_6123_: f32;
var phi_6129_: f32;
var phi_6127_: f32;
var phi_6128_: f32;
var phi_6126_: f32;
let _e541 = (*i);
let _e542 = f32(_e541);
let _e545 = given.uOwn[2i];
if (_e545 < 0f) {
param_212 = 0f;
param_213 = 0.3f;
param_214 = ((1f + (_e545 * 1.05f)) - (0.6f * fract((_e542 * 0.618f))));
let _e553 = tsS_f((&param_212), (&param_213), (&param_214));
phi_6121_ = _e553;
} else {
phi_6121_ = (1f + (0.35f * _e545));
}
let _e557 = phi_6121_;
let _e559 = (0.11f * min(_e557, 1f));
tsTn = 1f;
let _e560 = (*i);
if (_e560 < 4i) {
let _e562 = (*i);
let _e563 = (_e562 & 3i);
phi_6122_ = select(select(select(vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f)[0i], vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f)[1i], (1i == _e563)), vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f)[2i], (2i == _e563)), vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f)[3i], (3i == _e563));
} else {
let _e578 = (*i);
phi_6122_ = select(vec2<f32>(-2.6f, 2.35f)[0i], vec2<f32>(-2.6f, 2.35f)[1i], (1i == (_e578 & 1i)));
}
let _e587 = phi_6122_;
let _e588 = (*i);
if (_e588 < 4i) {
let _e590 = (*i);
let _e591 = (_e590 & 3i);
phi_6123_ = select(select(select(vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f)[0i], vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f)[1i], (1i == _e591)), vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f)[2i], (2i == _e591)), vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f)[3i], (3i == _e591));
} else {
let _e606 = (*i);
phi_6123_ = select(vec2<f32>(0.75f, 1f)[0i], vec2<f32>(0.75f, 1f)[1i], (1i == (_e606 & 1i)));
}
let _e615 = phi_6123_;
a_3 = vec2<f32>(_e587, _e615);
let _e617 = (*i);
if (_e617 < 8i) {
let _e623 = (*i);
param_215 = (_e623 - (i32(floor((f32(_e623) / f32(5i)))) * 5i));
let _e631 = tsLv_f((&param_215));
let _e635 = (((0.14f + (0.06f * fract((_e542 * 0.37f)))) + (0.06f * min(_e631, 1f))) * _e557);
tsTn = (1f + ((1.1f * max(_e545, 0f)) * fract((_e542 * 0.8f))));
let _e642 = tsTn;
phi_6128_ = _e635;
phi_6126_ = ((_e635 * _e642) * 0.93f);
} else {
let _e645 = (*i);
if (_e645 < 10i) {
let _e648 = tsBc[6i];
let _e651 = tsBa[6i];
let _e652 = (_e542 - 8f);
a_3 = (_e648.xz - (_e651 * (0.06f + (0.12f * _e652))));
let _e660 = given.uPhrase;
phi_6129_ = (0.0001f + ((0.04f + (0.025f * _e652)) * clamp((0.15f + _e660), 0f, 1f)));
phi_6127_ = (0.5f + (0.15f * _e652));
} else {
a_3 = vec2<f32>((-3.2f + (0.44f * (_e542 - 10f))), 3.6f);
let _e671 = (*i);
let _e676 = given.uBands[min((_e671 - 10i), 15i)];
let _e679 = given.uEnergy;
tsTn = (2.6f + (3f * min(((1.4f * _e676) * (0.4f + _e679)), 1f)));
let _e685 = tsTn;
phi_6129_ = _e559;
phi_6127_ = (_e559 * _e685);
}
let _e688 = phi_6129_;
let _e690 = phi_6127_;
phi_6128_ = _e688;
phi_6126_ = _e690;
}
let _e692 = phi_6128_;
let _e694 = phi_6126_;
let _e696 = a_3[0u];
let _e698 = a_3[1u];
return vec4<f32>(_e696, _e694, _e698, _e692);
}
fn tsBox_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, i_1: ptr<function, i32>) {
var ax: vec2<f32>;
var k_5: vec2<f32>;
var h_1: vec3<f32>;
var o_1: vec3<f32>;
var d_1: vec3<f32>;
var a_4: vec3<f32>;
var b_2: vec3<f32>;
var nl: vec3<f32>;
var den: vec2<f32>;
var r_2: vec2<f32>;
let _e550 = (*i_1);
let _e552 = tsBa[_e550];
ax = _e552;
let _e554 = ax[1u];
let _e557 = ax[0u];
let _e558 = vec2<f32>(-(_e554), _e557);
let _e559 = (*i_1);
let _e561 = table_0[_e559];
k_5 = _e561;
let _e562 = (*i_1);
let _e564 = table_1[_e562];
h_1 = _e564;
let _e565 = (*i_1);
let _e567 = tsBc[_e565];
let _e568 = (*ro);
(*ro) = (_e568 - _e567);
let _e570 = (*ro);
let _e574 = (*ro)[1u];
let _e575 = (*ro);
let _e578 = vec3<f32>(dot(_e570.xz, _e552), _e574, dot(_e575.xz, _e558));
o_1 = _e578;
let _e579 = (*rd_1);
let _e583 = (*rd_1)[1u];
let _e584 = (*rd_1);
let _e587 = vec3<f32>(dot(_e579.xz, _e552), _e583, dot(_e584.xz, _e558));
d_1 = _e587;
let _e589 = d_1[0u];
let _e593 = d_1[1u];
let _e597 = d_1[2u];
let _e601 = (_e587 + vec3<f32>(select(0.00001f, -0.00001f, (_e589 < 0f)), select(0.00001f, -0.00001f, (_e593 < 0f)), select(0.00001f, -0.00001f, (_e597 < 0f))));
d_1 = _e601;
let _e605 = (-(_e578) / _e601);
let _e606 = (_e564 * abs((vec3<f32>(1f, 1f, 1f) / _e601)));
let _e607 = (_e605 - _e606);
a_4 = _e607;
b_2 = (_e605 + _e606);
let _e610 = a_4[0u];
let _e612 = a_4[1u];
let _e614 = a_4[2u];
tsTn = max(_e610, max(_e612, _e614));
let _e618 = b_2[0u];
let _e620 = b_2[1u];
let _e622 = b_2[2u];
tsTf = min(_e618, min(_e620, _e622));
let _e627 = tsTn;
nl = (-(sign(_e601)) * select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (_e607 >= vec3(_e627))));
let _e633 = k_5[0u];
let _e634 = k_5[0u];
let _e636 = vec2<f32>(_e633, -(_e634));
let _e637 = d_1[1u];
let _e638 = d_1[2u];
let _e642 = ((vec2(_e637) + (_e636 * _e638)) + vec2<f32>(0.00001f, -0.00001f));
den = _e642;
let _e644 = h_1[1u];
let _e646 = k_5[1u];
let _e649 = o_1[1u];
let _e652 = o_1[2u];
r_2 = ((vec2(((_e644 + _e646) - _e649)) - (_e636 * _e652)) / _e642);
let _e658 = den[0u];
if (_e658 > 0f) {
let _e660 = tsTf;
let _e662 = r_2[0u];
tsTf = min(_e660, _e662);
} else {
let _e665 = r_2[0u];
let _e666 = tsTn;
if (_e665 > _e666) {
let _e668 = r_2[0u];
tsTn = _e668;
let _e669 = k_5[0u];
nl = vec3<f32>(0f, 1f, _e669);
}
}
let _e672 = den[1u];
if (_e672 > 0f) {
let _e674 = tsTf;
let _e676 = r_2[1u];
tsTf = min(_e674, _e676);
} else {
let _e679 = r_2[1u];
let _e680 = tsTn;
if (_e679 > _e680) {
let _e682 = r_2[1u];
tsTn = _e682;
let _e683 = k_5[0u];
nl = vec3<f32>(0f, 1f, -(_e683));
}
}
let _e686 = nl;
nl = normalize(_e686);
let _e688 = d_1;
let _e689 = tsTn;
tsQ = (_e578 + (_e688 * _e689));
let _e693 = nl[0u];
let _e694 = ax[0u];
let _e697 = nl[2u];
let _e698 = ax[1u];
let _e702 = nl[1u];
let _e703 = nl[0u];
let _e704 = ax[1u];
let _e706 = nl[2u];
let _e707 = ax[0u];
tsNn = vec3<f32>(((_e693 * _e694) - (_e697 * _e698)), _e702, ((_e703 * _e704) + (_e706 * _e707)));
return;
}
fn tsBit_f(m: ptr<function, i32>) -> i32 {
let _e536 = (*m);
let _e537 = (*m);
return i32((log2(f32((_e536 & -(_e537)))) + 0.5f));
}
fn tsNear_f(X_1: ptr<function, vec4<f32>>, Z_1: ptr<function, vec4<f32>>, R_1: ptr<function, vec4<f32>>, o_2: ptr<function, vec3<f32>>, d_2: ptr<function, vec2<f32>>, k_6: ptr<function, f32>, top: ptr<function, vec4<f32>>) -> i32 {
let _e543 = (*o_2)[0u];
let _e544 = (*X_1);
(*X_1) = (_e544 - vec4(_e543));
let _e548 = (*o_2)[2u];
let _e549 = (*Z_1);
(*Z_1) = (_e549 - vec4(_e548));
let _e552 = (*X_1);
let _e554 = (*d_2)[0u];
let _e556 = (*Z_1);
let _e558 = (*d_2)[1u];
let _e560 = ((_e552 * _e554) + (_e556 * _e558));
let _e562 = (*o_2)[1u];
let _e563 = (*k_6);
let _e566 = (vec4(_e562) + (_e560 * _e563));
let _e567 = (*k_6);
let _e569 = (*R_1);
let _e570 = (_e569 * abs(_e567));
let _e572 = (*X_1);
let _e573 = (*d_2)[1u];
let _e575 = (*Z_1);
let _e576 = (*d_2)[0u];
let _e580 = (*R_1);
let _e582 = (*R_1);
let _e587 = (*top);
return i32(dot((((step(abs(((_e572 * _e573) - (_e575 * _e576))), _e580) * step(-(_e582), _e560)) * step((_e566 - (_e570 + vec4<f32>(0.02f, 0.02f, 0.02f, 0.02f))), _e587)) * step((vec4<f32>(-0.02f, -0.02f, -0.02f, -0.02f) - _e570), _e566)), vec4<f32>(1f, 2f, 4f, 8f)));
}
fn tsBlur_f(z_1: ptr<function, f32>) -> f32 {
let _e536 = tsPx;
let _e539 = given.uTone;
let _e542 = tsFoc;
let _e544 = (*z_1);
let _e553 = (*z_1);
let _e555 = tsK;
return ((max((_e536 * 0.75f), min((((0.1f - (0.06f * _e539)) * abs(((1f / _e542) - (1f / max(_e544, 0.1f))))) - 0.0015f), 0.014f)) * _e553) / _e555);
}
fn rot_f(a_5: ptr<function, f32>) -> mat2x2<f32> {
let _e536 = (*a_5);
let _e537 = cos(_e536);
let _e538 = (*a_5);
let _e539 = sin(_e538);
return mat2x2<f32>(vec2<f32>(_e537, -(_e539)), vec2<f32>(_e539, _e537));
}
fn tsAt_f(a_6: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_216: vec2<f32>;
var param_217: vec2<f32>;
let _e539 = (*a_6)[0u];
let _e542 = (*a_6)[1u];
let _e543 = ((2f * _e539) * _e542);
let _e544 = (*a_6)[0u];
let _e546 = (*a_6)[0u];
let _e548 = (1f - ((2f * _e544) * _e546));
let _e563 = (-(_e543) * (((0.1467f + (0.0532f * _e548)) - (0.0214f * (3f - ((4f * _e543) * _e543)))) + ((0.0196f * _e548) * (1f - ((2f * _e543) * _e543)))));
let _e564 = (*a_6);
let _e565 = (*a_6)[1u];
let _e566 = (*a_6)[0u];
(*a_6) = ((_e564 + (vec2<f32>(_e565, -(_e566)) * _e563)) * (1f - ((0.5f * _e563) * _e563)));
let _e575 = (*a_6)[0u];
let _e576 = (*a_6)[1u];
param_216 = vec2<f32>((2.6f * _e575), ((2.2f * _e575) * _e576));
let _e581 = tsTurn_f((&param_216));
let _e582 = (vec2<f32>(0.45f, 1.35f) + _e581);
param_217 = normalize(vec2<f32>((2.6f * _e576), (2.2f * (1f - ((2f * _e575) * _e575)))));
let _e590 = tsTurn_f((&param_217));
return vec4<f32>(_e582.x, _e582.y, _e590.x, _e590.y);
}
fn tsHour_f(day: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, eve: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e538 = (*day);
let _e539 = (*night);
let _e540 = tsNight;
let _e543 = (*eve);
let _e546 = given.uOwn[0i];
return mix(mix(_e538, _e539, vec3(_e540)), _e543, vec3(clamp(_e546, 0f, 1f)));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_218: f32;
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
var ph: vec2<f32>;
var e: vec4<f32>;
var param_240: vec2<f32>;
var f_1: vec4<f32>;
var param_241: vec2<f32>;
var at: vec3<f32>;
var param_242: vec2<f32>;
var ef: vec3<f32>;
var ro_1: vec3<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var v_1: vec3<f32>;
var param_250: f32;
var rd_2: vec3<f32>;
var param_251: f32;
var g_2: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var hx: vec4<f32>;
var hz: vec4<f32>;
var q_3: vec3<f32>;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec4<f32>;
var param_265: vec4<f32>;
var param_266: vec4<f32>;
var param_267: vec3<f32>;
var param_268: vec2<f32>;
var param_269: f32;
var param_270: vec4<f32>;
var param_271: vec4<f32>;
var param_272: vec4<f32>;
var param_273: vec4<f32>;
var param_274: vec3<f32>;
var param_275: vec2<f32>;
var param_276: f32;
var param_277: vec4<f32>;
var param_278: i32;
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: i32;
var param_282: f32;
var v_2: vec2<f32>;
var param_283: vec4<f32>;
var param_284: vec4<f32>;
var param_285: vec4<f32>;
var param_286: vec3<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: vec4<f32>;
var param_290: vec4<f32>;
var param_291: vec4<f32>;
var param_292: vec4<f32>;
var param_293: vec3<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: vec4<f32>;
var param_297: i32;
var b_3: vec4<f32>;
var param_298: i32;
var o_3: vec3<f32>;
var s_1: vec3<f32>;
var param_299: f32;
var rg: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var at1_: vec3<f32>;
var param_308: vec2<f32>;
var param_309: vec3<f32>;
var param_310: f32;
var param_311: i32;
var param_312: f32;
var param_313: i32;
var phi_6503_: f32;
var phi_6504_: i32;
var phi_6511_: vec3<f32>;
var phi_6505_: vec2<f32>;
var phi_6506_: vec3<f32>;
var phi_6507_: vec3<f32>;
var phi_4476_: bool;
var phi_4483_: bool;
var phi_6561_: i32;
var phi_6521_: f32;
var phi_6633_: i32;
var phi_6601_: f32;
var phi_6582_: f32;
var phi_6629_: i32;
var phi_6597_: f32;
var phi_6578_: f32;
var phi_6559_: i32;
var phi_6519_: f32;
var phi_6628_: i32;
var phi_6596_: f32;
var phi_6577_: f32;
var phi_6558_: i32;
var phi_6518_: f32;
var phi_6516_: f32;
var phi_6515_: f32;
var phi_6697_: f32;
var phi_6533_: f32;
var phi_6531_: f32;
var phi_6529_: bool;
var phi_6527_: f32;
var phi_6525_: f32;
var phi_6524_: i32;
var phi_4691_: bool;
var phi_6699_: f32;
var phi_4724_: bool;
var phi_6731_: f32;
var phi_6725_: f32;
var phi_6694_: f32;
var phi_6857_: f32;
var phi_6727_: f32;
var phi_6722_: f32;
var phi_6716_: bool;
var phi_6711_: f32;
var phi_6707_: f32;
var local_18: bool;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var phi_6634_: i32;
var phi_6602_: f32;
var phi_6583_: f32;
var phi_6625_: i32;
var phi_6593_: f32;
var phi_6574_: f32;
var phi_6554_: i32;
var phi_6546_: f32;
var phi_6624_: i32;
var phi_6592_: f32;
var phi_6573_: f32;
var phi_6553_: i32;
var phi_6545_: f32;
var phi_6535_: i32;
var phi_6534_: i32;
var phi_4927_: bool;
var phi_4935_: bool;
var phi_4937_: bool;
var phi_4948_: bool;
var phi_4954_: bool;
var phi_4956_: bool;
var phi_6779_: i32;
var phi_6758_: f32;
var phi_6843_: i32;
var phi_6818_: f32;
var phi_6797_: f32;
var phi_6841_: i32;
var phi_6816_: f32;
var phi_6795_: f32;
var phi_6778_: i32;
var phi_6757_: f32;
var phi_6834_: i32;
var phi_6809_: f32;
var phi_6794_: f32;
var phi_6771_: i32;
var phi_6756_: f32;
var phi_6536_: f32;
var phi_5124_: bool;
var phi_6540_: i32;
var phi_6620_: i32;
var phi_6588_: f32;
var phi_6569_: f32;
var phi_6549_: i32;
var phi_6541_: f32;
var phi_6539_: i32;
var phi_6538_: i32;
var phi_6648_: i32;
var phi_5279_: bool;
var phi_6785_: i32;
var phi_6762_: f32;
var phi_6652_: f32;
var phi_6849_: i32;
var phi_6824_: f32;
var phi_6801_: f32;
var phi_6847_: i32;
var phi_6822_: f32;
var phi_6799_: f32;
var phi_6784_: i32;
var phi_6761_: f32;
var phi_6844_: i32;
var phi_6819_: f32;
var phi_6798_: f32;
var phi_6781_: i32;
var phi_6760_: f32;
var local_22: f32;
var local_23: i32;
var phi_6564_: vec2<f32>;
var phi_6611_: vec3<f32>;
var phi_6566_: i32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var phi_6607_: f32;
var local_27: i32;
var phi_6609_: vec3<f32>;
var phi_6605_: i32;
var phi_5438_: bool;
var local_28: i32;
var local_29: i32;
var local_30: f32;
var local_31: f32;
var phi_6643_: vec3<f32>;
var phi_6646_: vec3<f32>;
var local_32: vec3<f32>;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: bool;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: i32;
var local_42: f32;
var local_43: f32;
var local_44: i32;
var local_45: f32;
var local_46: i32;
var local_47: i32;
var local_48: i32;
var local_49: f32;
var local_50: f32;
var local_51: f32;
var local_52: f32;
var local_53: i32;
var local_54: i32;
var local_55: f32;
var local_56: f32;
var local_57: i32;
var local_58: vec3<f32>;
var local_59: i32;
var local_60: f32;
var local_61: vec3<f32>;
var local_62: vec3<f32>;
let _e652 = given.uRes[1u];
tsPx = (1f / _e652);
let _e656 = given.uOwn[0i];
tsNight = clamp(-(_e656), 0f, 1f);
let _e661 = given.uOwn[1i];
tsSnow = clamp(-(_e661), 0f, 1f);
let _e666 = given.uOwn[5i];
tsCard = clamp(-(_e666), 0f, 1f);
let _e671 = given.uOwn[4i];
let _e673 = clamp(-(_e671), 0f, 1f);
let _e674 = clamp(_e671, 0f, 1f);
let _e677 = given.uOwn[3i];
let _e683 = given.uDrone;
tsHk = ((1f + (select(0.9f, 0.8f, (_e677 < 0f)) * _e677)) * (1f + (0.12f * _e683)));
let _e691 = given.uTravel;
param_218 = (_e691 * 0.01f);
let _e693 = tsW_f((&param_218));
tsL = normalize(vec3<f32>(0.8f, (0.46f - (0.2f * clamp(_e656, 0f, 1f))), (0.42f + (0.05f * _e693))));
param_219 = vec3<f32>(3.1f, 2.2f, 1.25f);
param_220 = vec3<f32>(0.2f, 0.3f, 0.56f);
param_221 = vec3<f32>(2.9f, 1.05f, 0.4f);
let _e698 = tsHour_f((&param_219), (&param_220), (&param_221));
let _e700 = given.uPad;
tsSun = (_e698 * (0.9f + (0.25f * _e700)));
param_222 = vec3<f32>(0.23f, 0.27f, 0.38f);
param_223 = vec3<f32>(0.03f, 0.045f, 0.1f);
param_224 = vec3<f32>(0.24f, 0.17f, 0.34f);
let _e704 = tsHour_f((&param_222), (&param_223), (&param_224));
tsSky = _e704;
param_225 = vec3<f32>(2.2f, 2f, 1.6f);
param_226 = vec3<f32>(0.1f, 0.16f, 0.34f);
param_227 = vec3<f32>(2.4f, 0.95f, 0.4f);
let _e705 = tsHour_f((&param_225), (&param_226), (&param_227));
tsDay = (_e705 * (0.75f + (0.5f * _e700)));
param_228 = vec3<f32>(0.25f, 0.31f, 0.055f);
param_229 = vec3<f32>(0.8f, 0.84f, 0.9f);
param_230 = vec3<f32>(0.62f, 0.4f, 0.19f);
let _e709 = tsLand_f((&param_228), (&param_229), (&param_230));
tsGrass = _e709;
param_231 = vec3<f32>(0.09f, 0.165f, 0.035f);
param_232 = vec3<f32>(0.6f, 0.66f, 0.74f);
param_233 = vec3<f32>(0.45f, 0.22f, 0.1f);
let _e710 = tsLand_f((&param_231), (&param_232), (&param_233));
tsMoss = _e710;
param_234 = vec3<f32>(0.1f, 0.21f, 0.04f);
param_235 = vec3<f32>(0.6f, 0.66f, 0.7f);
param_236 = vec3<f32>(0.5f, 0.13f, 0.03f);
let _e711 = tsLand_f((&param_234), (&param_235), (&param_236));
tsLeaf = _e711;
let _e714 = given.uOwn[2i];
tsRe = (0.23f + (0.12f * max(_e714, 0f)));
let _e718 = tsNight;
let _e722 = given.uCue;
let _e723 = (1.6f * _e722);
tsGlow = (vec3<f32>(2.6f, 1.35f, 0.45f) * ((0.3f + (0.6f * _e718)) + _e723));
param_237 = vec3<f32>(0.86f, 0.84f, 0.8f);
param_238 = vec3<f32>(0.035f, 0.055f, 0.11f);
param_239 = vec3<f32>(1.15f, 0.5f, 0.26f);
let _e726 = tsHour_f((&param_237), (&param_238), (&param_239));
let _e729 = given.uKind[1i];
let _e732 = tsNight;
tsHaze = mix(_e726, (((_e729 * _e729) * 1.1f) * mix(1f, 0.2f, _e732)), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e737 = given.uVar;
let _e738 = (_e737 > 0.5f);
if _e738 {
let _e747 = given.uOwn[6i];
phi_6503_ = ((((6.2831855f * fract((_e691 * 0.012f))) + 2.4f) + (1.95f * _e677)) + (2.4f * abs(_e747)));
} else {
let _e752 = given.uLoop;
phi_6503_ = ((6.2831855f * _e752) + 3.02f);
}
let _e756 = phi_6503_;
let _e759 = vec2<f32>(sin(_e756), cos(_e756));
ph = _e759;
param_240 = _e759;
let _e760 = tsAt_f((&param_240));
e = _e760;
let _e762 = ph[0u];
let _e765 = ph[1u];
let _e768 = ph[1u];
let _e770 = ph[0u];
param_241 = vec2<f32>(((_e762 * 0.955f) + (_e765 * 0.296f)), ((_e768 * 0.955f) - (_e770 * 0.296f)));
let _e774 = tsAt_f((&param_241));
f_1 = _e774;
let _e776 = f_1[0u];
let _e778 = f_1[1u];
at = vec3<f32>(_e776, 0f, _e778);
phi_6504_ = 0i;
loop {
let _e781 = phi_6504_;
if (_e781 < 4i) {
let _e783 = ph[0u];
let _e785 = ph[1u];
let _e788 = ph[1u];
let _e790 = ph[0u];
let _e793 = vec2<f32>(((_e783 * 0.979f) - (_e785 * 0.204f)), ((_e788 * 0.979f) + (_e790 * 0.204f)));
ph = _e793;
param_242 = _e793;
let _e794 = tsAt_f((&param_242));
f_1 = _e794;
let _e795 = f_1[0u];
let _e796 = f_1[1u];
tsBc[_e781] = vec3<f32>(_e795, 0.21f, _e796);
tsBa[_e781] = _e794.zw;
tsBa[(_e781 + 4i)] = _e760.zw;
continue;
} else {
break;
}
continuing {
phi_6504_ = (_e781 + 1i);
}
}
let _e806 = e[0u];
let _e808 = e[1u];
let _e809 = vec3<f32>(_e806, 0f, _e808);
let _e811 = e[2u];
let _e813 = e[3u];
let _e814 = vec3<f32>(_e811, 0f, _e813);
ef = _e814;
tsBc[4i] = ((_e809 - (_e814 * 0.11f)) + vec3<f32>(0f, 0.24f, 0f));
tsBc[5i] = ((_e809 + (_e814 * 0.05f)) + vec3<f32>(0f, 0.18f, 0f));
tsBc[6i] = ((_e809 + (_e814 * 0.14f)) + vec3<f32>(0f, 0.36f, 0f));
tsBc[7i] = vec3<f32>(1.27f, 0.28f, 1.68f);
tsBc[8i] = vec3<f32>(1.27f, 0.6f, 1.68f);
tsBc[9i] = vec3<f32>(-1.3f, 0.12f, 1.1f);
tsBc[10i] = vec3<f32>(-1.3f, 0.12f, 1.6f);
tsBc[11i] = vec3<f32>(0.75f, 0.33f, 0.9f);
tsBa[11i] = vec2<f32>(1f, 0f);
tsBa[8i] = vec2<f32>(1f, 0f);
tsBa[7i] = vec2<f32>(1f, 0f);
tsBa[10i] = vec2<f32>(0.98f, 0.2f);
tsBa[9i] = vec2<f32>(0.98f, 0.2f);
let _e839 = tsBc[0i][0u];
let _e842 = tsBc[1i][0u];
let _e845 = tsBc[2i][0u];
let _e848 = tsBc[3i][0u];
tsX0_ = vec4<f32>(_e839, _e842, _e845, _e848);
let _e852 = tsBc[0i][2u];
let _e855 = tsBc[1i][2u];
let _e858 = tsBc[2i][2u];
let _e861 = tsBc[3i][2u];
tsZ0_ = vec4<f32>(_e852, _e855, _e858, _e861);
param_243 = (_e691 * 0.015f);
let _e864 = tsW_f((&param_243));
ro_1 = vec3<f32>((0.02f + (0.07f * _e864)), mix(mix(2f, 0.75f, _e673), 4.6f, _e674), -(mix(mix(3.6f, 3.3f, _e673), 3f, _e674)));
phi_6511_ = vec3<f32>(0.1f, mix(0.36f, 0.4f, _e673), (1.15f + (0.25f * _e674)));
if _e738 {
tsFoc = 1.8f;
tsK = 1f;
param_244 = 0f;
param_245 = 0.6f;
param_246 = _e673;
let _e877 = tsS_f((&param_244), (&param_245), (&param_246));
let _e883 = ef[2u];
param_247 = 0.5f;
param_248 = 1f;
param_249 = _e673;
let _e886 = tsS_f((&param_247), (&param_248), (&param_249));
let _e890 = ef[0u];
ro_1 = ((_e809 + (_e814 * ((0.45f * _e877) - 0.18f))) + vec3<f32>((_e883 * -0.1f), (0.49f - (0.3f * _e886)), (_e890 * 0.1f)));
let _e895 = at[0u];
let _e897 = ro_1[0u];
let _e904 = at[2u];
let _e906 = ro_1[2u];
v_1 = vec3<f32>((_e895 - _e897), ((-0.17f * (1f - _e673)) * (1f - _e674)), (_e904 - _e906));
param_250 = (3.1415927f * _e674);
let _e910 = rot_f((&param_250));
let _e911 = v_1;
let _e913 = (_e910 * _e911.xz);
v_1[0u] = _e913.x;
v_1[2u] = _e913.y;
let _e918 = ro_1;
let _e919 = v_1;
phi_6511_ = (_e918 + _e919);
}
let _e922 = phi_6511_;
if _e738 {
phi_6505_ = (_e809.xz + (_e814.xz * 1.1f));
} else {
phi_6505_ = vec2<f32>(0.1f, 1.25f);
}
let _e928 = phi_6505_;
tsPool = _e928;
if _e738 {
phi_6506_ = ((_e809 + (_e814 * 0.9f)) + vec3<f32>(0f, 0.2f, 0f));
} else {
phi_6506_ = vec3<f32>(1.1f, 0.35f, 1.2f);
}
let _e933 = phi_6506_;
tsP1_ = _e933;
if _e738 {
let _e934 = tsBc[6i];
phi_6507_ = (_e934 + vec3<f32>(0f, 0.1f, 0f));
} else {
phi_6507_ = vec3<f32>(0.75f, 0.6f, 0.85f);
}
let _e937 = phi_6507_;
tsP2_ = _e937;
let _e938 = tsNight;
let _e943 = given.uMic;
tsC1_ = (vec3<f32>(2.2f, 1.25f, 0.5f) * (((0.2f + (0.5f * _e938)) + _e723) + (0.3f * _e943)));
let _e948 = given.uHits;
tsC2_ = (vec3<f32>(3f, 0.9f, 0.3f) * (0.04f + (1.6f * _e948)));
let _e953 = given.uSpace;
let _e956 = tsK;
tsK = (_e956 * (1.06f - (0.12f * _e953)));
let _e958 = ro_1;
tsRo = _e958;
tsFw = normalize((_e922 - _e958));
let _e962 = tsFw[2u];
let _e964 = tsFw[0u];
tsRt = normalize(vec3<f32>(_e962, 0f, -(_e964)));
let _e968 = tsFw;
let _e969 = tsRt;
tsUp = cross(_e968, _e969);
let _e971 = tsFw;
let _e972 = tsK;
let _e974 = tsRt;
let _e976 = (*p_4)[0u];
let _e979 = tsUp;
let _e981 = (*p_4)[1u];
rd_2 = normalize((((_e971 * _e972) + (_e974 * _e976)) + (_e979 * _e981)));
let _e986 = rd_2[1u];
let _e990 = rd_2[1u];
rd_2[1u] = (_e990 + select(0f, 0.0001f, (abs(_e986) < 0.0001f)));
let _e992 = rd_2;
tsRd = _e992;
let _e993 = rd_2[1u];
let _e995 = max(-(_e993), 0.001f);
let _e997 = ro_1[1u];
let _e998 = (_e997 / _e995);
let _e999 = tsFw;
param_251 = (_e998 * dot(_e992, _e999));
let _e1002 = tsBlur_f((&param_251));
let _e1003 = ro_1;
let _e1005 = rd_2;
let _e1008 = (_e1003.xz + (_e1005.xz * _e998));
g_2 = _e1008;
let _e1010 = g_2[0u];
let _e1014 = g_2[1u];
let _e1022 = given.uOwn[7i];
let _e1023 = max(_e1022, 0f);
let _e1027 = g_2[1u];
let _e1030 = (min(min((4.2f - abs(_e1010)), (5.2f - _e1014)), (1.25f - dot(_e1008, vec2<f32>(0.34f, -0.94f)))) + (((60f * _e1023) * step(0.01f, _e1023)) * step(_e1027, 90f)));
param_252 = 0.07f;
param_253 = 0.16f;
param_254 = -(_e1030);
let _e1032 = tsS_f((&param_252), (&param_253), (&param_254));
tsRim = (0.2f + (0.8f * _e1032));
let _e1035 = tsRt;
let _e1037 = rd_2;
let _e1038 = _e1037.xz;
let _e1040 = tsRt[1u];
let _e1042 = rd_2[1u];
tsJx = ((_e1035.xz - ((_e1038 * _e1040) / vec2(_e1042))) * _e1002);
let _e1047 = tsUp;
let _e1050 = tsUp[1u];
let _e1052 = rd_2[1u];
tsJy = ((_e1047.xz - ((_e1038 * _e1050) / vec2(_e1052))) * _e1002);
let _e1057 = rd_2[1u];
phi_6628_ = 0i;
phi_6596_ = 0f;
phi_6577_ = 1000f;
phi_6558_ = 0i;
phi_6518_ = 1000f;
if (_e1057 < -0.004f) {
let _e1059 = g_2[1u];
let _e1060 = (_e1059 < 6.4f);
phi_4476_ = _e1060;
if _e1060 {
let _e1061 = g_2[1u];
phi_4476_ = (_e1061 > -2.7f);
}
let _e1064 = phi_4476_;
phi_4483_ = _e1064;
if _e1064 {
let _e1065 = g_2[0u];
phi_4483_ = (abs(_e1065) < 5.2f);
}
let _e1069 = phi_4483_;
phi_6561_ = 0i;
phi_6521_ = 1000f;
if _e1069 {
phi_6561_ = 3i;
phi_6521_ = _e998;
}
let _e1071 = phi_6561_;
let _e1073 = phi_6521_;
if (_e1030 > _e1002) {
phi_6629_ = 0i;
phi_6597_ = 0f;
phi_6578_ = 1000f;
phi_6559_ = 1i;
phi_6519_ = _e998;
} else {
let _e1075 = -(_e1002);
phi_6633_ = 0i;
phi_6601_ = 0f;
phi_6582_ = 1000f;
if (_e1030 > _e1075) {
param_255 = _e1075;
param_256 = _e1002;
param_257 = _e1030;
let _e1077 = tsS_f((&param_255), (&param_256), (&param_257));
phi_6633_ = 1i;
phi_6601_ = _e1077;
phi_6582_ = _e998;
}
let _e1079 = phi_6633_;
let _e1081 = phi_6601_;
let _e1083 = phi_6582_;
phi_6629_ = _e1079;
phi_6597_ = _e1081;
phi_6578_ = _e1083;
phi_6559_ = _e1071;
phi_6519_ = _e1073;
}
let _e1085 = phi_6629_;
let _e1087 = phi_6597_;
let _e1089 = phi_6578_;
let _e1091 = phi_6559_;
let _e1093 = phi_6519_;
phi_6628_ = _e1085;
phi_6596_ = _e1087;
phi_6577_ = _e1089;
phi_6558_ = _e1091;
phi_6518_ = _e1093;
}
let _e1095 = phi_6628_;
let _e1097 = phi_6596_;
let _e1099 = phi_6577_;
let _e1101 = phi_6558_;
let _e1103 = phi_6518_;
let _e1104 = rd_2;
let _e1105 = _e1104.xz;
let _e1107 = (dot(_e1105, _e1105) + 0.00001f);
let _e1109 = ro_1[0u];
let _e1111 = (vec4<f32>(-1.45f, 0.42f, 2.05f, 3.6f) - vec4(_e1109));
let _e1113 = ro_1[2u];
let _e1115 = (vec4<f32>(3.3f, 3.98f, 2.25f, 4.4f) - vec4(_e1113));
let _e1117 = rd_2[0u];
let _e1120 = rd_2[2u];
let _e1122 = ((_e1111 * _e1117) + (_e1115 * _e1120));
let _e1129 = ((_e1122 * _e1122) - ((((_e1111 * _e1111) + (_e1115 * _e1115)) - vec4<f32>(3.24f, 2.9f, 0.57f, 2.25f)) * _e1107));
let _e1130 = step(vec4<f32>(0f, 0f, 0f, 0f), _e1129);
let _e1132 = sqrt(max(_e1129, vec4<f32>(0f, 0f, 0f, 0f)));
let _e1134 = vec4(_e1107);
hx = ((((_e1122 - _e1132) / _e1134) + vec4<f32>(1000f, 1000f, 1000f, 1000f)) - (_e1130 * 1000f));
hz = (((_e1122 + _e1132) / _e1134) * _e1130);
let _e1142 = tsHk;
let _e1144 = (1.66f * max(_e1142, 0.5f));
let _e1146 = hx[0u];
let _e1148 = hx[1u];
let _e1151 = hx[2u];
let _e1153 = hx[3u];
let _e1155 = min(min(_e1146, _e1148), min(_e1151, _e1153));
let _e1157 = hz[0u];
let _e1159 = hz[1u];
let _e1162 = hz[2u];
let _e1164 = hz[3u];
let _e1166 = max(max(_e1157, _e1159), max(_e1162, _e1164));
let _e1167 = rd_2[1u];
if (_e1167 < 0f) {
let _e1169 = ro_1[1u];
phi_6516_ = _e1166;
phi_6515_ = max(_e1155, ((_e1169 - _e1144) / _e995));
} else {
let _e1173 = ro_1[1u];
let _e1175 = rd_2[1u];
phi_6516_ = min(_e1166, ((_e1144 - _e1173) / _e1175));
phi_6515_ = _e1155;
}
let _e1179 = phi_6516_;
let _e1181 = phi_6515_;
let _e1182 = max(_e1181, 0.03f);
let _e1183 = min(_e1179, _e1103);
phi_6697_ = 0f;
phi_6533_ = _e1182;
phi_6531_ = 1000f;
phi_6529_ = false;
phi_6527_ = 1f;
phi_6525_ = _e1182;
phi_6524_ = 0i;
loop {
let _e1185 = phi_6697_;
let _e1187 = phi_6533_;
let _e1189 = phi_6531_;
let _e1191 = phi_6529_;
let _e1193 = phi_6527_;
let _e1195 = phi_6525_;
let _e1197 = phi_6524_;
local_18 = _e1191;
local_19 = _e1189;
local_20 = _e1187;
local_21 = _e1187;
local_39 = _e1187;
local_40 = _e1195;
if (((_e1197 < 23i) && (_e1195 < _e1183)) && (_e1193 > 0.06f)) {
let _e1203 = ro_1;
let _e1204 = rd_2;
let _e1206 = (_e1203 + (_e1204 * _e1195));
q_3 = _e1206;
param_258 = _e1206.xz;
let _e1208 = tsH_f((&param_258));
let _e1210 = q_3[1u];
let _e1212 = q_3[1u];
param_259 = _e1212;
let _e1213 = tsDig_f((&param_259));
let _e1214 = max((_e1210 - _e1208), _e1213);
phi_4691_ = _e1191;
if !(_e1191) {
phi_4691_ = ((_e1214 < 0.002f) && (_e1208 > 0.006f));
}
let _e1220 = phi_4691_;
if _e1220 {
let _e1222 = (_e1185 * 0.5f);
if (_e1214 < 0.002f) {
phi_6699_ = (_e1185 * -0.5f);
} else {
phi_6699_ = _e1222;
}
let _e1226 = phi_6699_;
phi_6857_ = _e1222;
phi_6727_ = _e1187;
phi_6722_ = _e1189;
phi_6716_ = true;
phi_6711_ = (_e1193 * 0.5f);
phi_6707_ = (_e1195 + _e1226);
} else {
let _e1228 = (_e1214 / _e1195);
let _e1229 = (_e1228 < _e1189);
phi_4724_ = _e1229;
if _e1229 {
let _e1230 = q_3[1u];
phi_4724_ = ((_e1230 - _e1214) > 0.06f);
}
let _e1234 = phi_4724_;
phi_6731_ = _e1187;
phi_6725_ = _e1189;
if _e1234 {
phi_6731_ = _e1195;
phi_6725_ = _e1228;
}
let _e1236 = phi_6731_;
let _e1238 = phi_6725_;
let _e1240 = tsT[0u];
let _e1242 = tsT[1u];
let _e1244 = q_3[1u];
let _e1252 = max(min(_e1214, (0.1f + max((max((_e1240 + _e1242), (_e1244 + 0.3f)) - 1.1f), 0f))), (0.03f * _e1195));
if (_e1195 < (_e1183 - 0.002f)) {
phi_6694_ = min((_e1195 + _e1252), (_e1183 - 0.001f));
} else {
phi_6694_ = _e1183;
}
let _e1259 = phi_6694_;
phi_6857_ = _e1252;
phi_6727_ = _e1236;
phi_6722_ = _e1238;
phi_6716_ = _e1191;
phi_6711_ = _e1193;
phi_6707_ = _e1259;
}
let _e1261 = phi_6857_;
let _e1263 = phi_6727_;
let _e1265 = phi_6722_;
let _e1267 = phi_6716_;
let _e1269 = phi_6711_;
let _e1271 = phi_6707_;
local_33 = _e1261;
local_34 = _e1263;
local_35 = _e1265;
local_36 = _e1267;
local_37 = _e1269;
local_38 = _e1271;
continue;
} else {
break;
}
continuing {
let _e1846 = local_33;
phi_6697_ = _e1846;
let _e1849 = local_34;
phi_6533_ = _e1849;
let _e1852 = local_35;
phi_6531_ = _e1852;
let _e1855 = local_36;
phi_6529_ = _e1855;
let _e1858 = local_37;
phi_6527_ = _e1858;
let _e1861 = local_38;
phi_6525_ = _e1861;
phi_6524_ = (_e1197 + 1i);
}
}
let _e1274 = local_18;
if _e1274 {
phi_6625_ = _e1095;
phi_6593_ = _e1097;
phi_6574_ = _e1099;
phi_6554_ = 4i;
let _e1890 = local_40;
phi_6546_ = _e1890;
} else {
let _e1276 = local_19;
let _e1279 = local_20;
let _e1282 = local_21;
param_260 = _e1282;
let _e1283 = tsBlur_f((&param_260));
param_261 = 1f;
param_262 = 0f;
param_263 = (((_e1276 * 0.5f) * _e1279) / _e1283);
let _e1285 = tsS_f((&param_261), (&param_262), (&param_263));
phi_6634_ = _e1095;
phi_6602_ = _e1097;
phi_6583_ = _e1099;
if (_e1285 > 0.02f) {
phi_6634_ = 4i;
phi_6602_ = _e1285;
let _e1883 = local_39;
phi_6583_ = _e1883;
}
let _e1288 = phi_6634_;
let _e1290 = phi_6602_;
let _e1292 = phi_6583_;
phi_6625_ = _e1288;
phi_6593_ = _e1290;
phi_6574_ = _e1292;
phi_6554_ = _e1101;
phi_6546_ = _e1103;
}
let _e1294 = phi_6625_;
let _e1296 = phi_6593_;
let _e1298 = phi_6574_;
let _e1300 = phi_6554_;
let _e1302 = phi_6546_;
let _e1303 = rd_2;
let _e1305 = sqrt(_e1107);
let _e1307 = (_e1303.xz / vec2(_e1305));
let _e1308 = rd_2[1u];
let _e1309 = (_e1308 / _e1305);
let _e1312 = tsBc[5i][0u];
let _e1316 = tsBc[5i][2u];
param_264 = vec4<f32>(_e1312, 1.27f, -1.3f, 0.75f);
param_265 = vec4<f32>(_e1316, 1.68f, 1.35f, 0.9f);
param_266 = vec4<f32>(0.28f, 0.56f, 0.6f, 0.08f);
let _e1318 = ro_1;
param_267 = _e1318;
param_268 = _e1307;
param_269 = _e1309;
param_270 = vec4<f32>(0.44f, 0.75f, 0.24f, 0.66f);
let _e1319 = tsNear_f((&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269), (&param_270));
let _e1320 = tsX0_;
param_271 = _e1320;
let _e1321 = tsZ0_;
param_272 = _e1321;
param_273 = vec4<f32>(0.26f, 0.26f, 0.26f, 0.26f);
let _e1322 = ro_1;
param_274 = _e1322;
param_275 = _e1307;
param_276 = _e1309;
param_277 = vec4<f32>(0.42f, 0.42f, 0.42f, 0.42f);
let _e1323 = tsNear_f((&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276), (&param_277));
phi_6624_ = _e1294;
phi_6592_ = _e1296;
phi_6573_ = _e1298;
phi_6553_ = _e1300;
phi_6545_ = _e1302;
phi_6535_ = ((((_e1323 | ((_e1319 & 1i) * select(112i, 96i, _e738))) | ((_e1319 & 2i) * 192i)) | ((_e1319 & 4i) * 384i)) | ((_e1319 & 8i) << u32(8i)));
phi_6534_ = 0i;
loop {
let _e1339 = phi_6624_;
let _e1341 = phi_6592_;
let _e1343 = phi_6573_;
let _e1345 = phi_6553_;
let _e1347 = phi_6545_;
let _e1349 = phi_6535_;
let _e1351 = phi_6534_;
local_47 = _e1339;
local_49 = _e1341;
local_51 = _e1343;
local_53 = _e1345;
local_55 = _e1347;
if ((_e1351 < 7i) && (_e1349 != 0i)) {
param_278 = _e1349;
let _e1355 = tsBit_f((&param_278));
let _e1358 = ro_1;
param_279 = _e1358;
let _e1359 = rd_2;
param_280 = _e1359;
param_281 = _e1355;
tsBox_f((&param_279), (&param_280), (&param_281));
let _e1360 = tsTn;
param_282 = _e1360;
let _e1361 = tsBlur_f((&param_282));
let _e1363 = tsTf;
let _e1364 = tsTn;
let _e1365 = (_e1363 - _e1364);
let _e1367 = tsQ[0u];
let _e1374 = tsQ[1u];
v_2 = vec2<f32>((abs((fract((_e1367 * 5f)) - 0.5f)) * 2f), ((_e1374 * 4.166667f) + 0.5f));
let _e1378 = tsTn;
let _e1379 = (_e1378 > 0.02f);
local_46 = (_e1349 & (_e1349 - 1i));
phi_4937_ = _e1379;
if _e1379 {
let _e1382 = ((_e1355 == 9i) || (_e1355 == 10i));
phi_4927_ = _e1382;
if _e1382 {
let _e1384 = v_2[0u];
let _e1386 = v_2[1u];
phi_4927_ = (abs((_e1384 - _e1386)) > 0.16f);
}
let _e1391 = phi_4927_;
phi_4935_ = _e1391;
if _e1391 {
let _e1393 = v_2[1u];
phi_4935_ = (abs((_e1393 - 0.5f)) < 0.4f);
}
let _e1398 = phi_4935_;
phi_4937_ = !(_e1398);
}
let _e1401 = phi_4937_;
phi_4956_ = _e1401;
if _e1401 {
let _e1402 = (_e1355 == 11i);
phi_4948_ = _e1402;
if _e1402 {
let _e1403 = tsQ[0u];
phi_4948_ = (abs(_e1403) > 0.012f);
}
let _e1407 = phi_4948_;
phi_4954_ = _e1407;
if _e1407 {
let _e1408 = tsQ[1u];
phi_4954_ = (_e1408 < 0.2f);
}
let _e1411 = phi_4954_;
phi_4956_ = !(_e1411);
}
let _e1414 = phi_4956_;
phi_6834_ = _e1339;
phi_6809_ = _e1341;
phi_6794_ = _e1343;
phi_6771_ = _e1345;
phi_6756_ = _e1347;
if _e1414 {
if (_e1365 > 0f) {
let _e1416 = tsTn;
phi_6779_ = _e1345;
phi_6758_ = _e1347;
if (_e1416 < _e1347) {
let _e1418 = tsTn;
let _e1420 = tsQ;
tsHit[0i] = _e1420;
let _e1422 = tsNn;
tsHn[0i] = _e1422;
phi_6779_ = (10i + _e1355);
phi_6758_ = _e1418;
}
let _e1425 = phi_6779_;
let _e1427 = phi_6758_;
phi_6841_ = _e1339;
phi_6816_ = _e1341;
phi_6795_ = _e1343;
phi_6778_ = _e1425;
phi_6757_ = _e1427;
} else {
let _e1430 = tsTn;
phi_6843_ = _e1339;
phi_6818_ = _e1341;
phi_6797_ = _e1343;
if ((_e1365 > (_e1361 * -2.2f)) && (_e1430 < _e1343)) {
let _e1433 = tsTn;
let _e1435 = tsQ;
tsHit[1i] = _e1435;
let _e1437 = tsNn;
tsHn[1i] = _e1437;
phi_6843_ = (10i + _e1355);
phi_6818_ = (1f + (_e1365 / (2.2f * _e1361)));
phi_6797_ = _e1433;
}
let _e1442 = phi_6843_;
let _e1444 = phi_6818_;
let _e1446 = phi_6797_;
phi_6841_ = _e1442;
phi_6816_ = _e1444;
phi_6795_ = _e1446;
phi_6778_ = _e1345;
phi_6757_ = _e1347;
}
let _e1448 = phi_6841_;
let _e1450 = phi_6816_;
let _e1452 = phi_6795_;
let _e1454 = phi_6778_;
let _e1456 = phi_6757_;
phi_6834_ = _e1448;
phi_6809_ = _e1450;
phi_6794_ = _e1452;
phi_6771_ = _e1454;
phi_6756_ = _e1456;
}
let _e1458 = phi_6834_;
let _e1460 = phi_6809_;
let _e1462 = phi_6794_;
let _e1464 = phi_6771_;
let _e1466 = phi_6756_;
local_41 = _e1458;
local_42 = _e1460;
local_43 = _e1462;
local_44 = _e1464;
local_45 = _e1466;
continue;
} else {
break;
}
continuing {
let _e1893 = local_41;
phi_6624_ = _e1893;
let _e1896 = local_42;
phi_6592_ = _e1896;
let _e1899 = local_43;
phi_6573_ = _e1899;
let _e1902 = local_44;
phi_6553_ = _e1902;
let _e1905 = local_45;
phi_6545_ = _e1905;
let _e1908 = local_46;
phi_6535_ = _e1908;
phi_6534_ = (_e1351 + 1i);
}
}
let _e1468 = ro_1[0u];
let _e1469 = rd_2[0u];
let _e1470 = ro_1[2u];
let _e1473 = rd_2[2u];
if (abs(_e1473) < 0.01f) {
phi_6536_ = 0.01f;
} else {
let _e1476 = rd_2[2u];
phi_6536_ = _e1476;
}
let _e1478 = phi_6536_;
let _e1482 = (((_e1468 + ((_e1469 * (3.6f - _e1470)) / _e1478)) + 3.42f) * 2.2727273f);
let _e1483 = tsBc[6i];
let _e1486 = tsBa[6i];
let _e1489 = (_e1483.xxzz - (vec4<f32>(0.06f, 0.18f, 0.06f, 0.18f) * _e1486.xxyy));
let _e1490 = tsRe;
let _e1492 = tsRe;
param_283 = vec4<f32>(-0.25f, 1.5f, 0.5f, 1.7f);
param_284 = vec4<f32>(0.62f, -0.3f, -0.55f, 0.55f);
param_285 = vec4(_e1490);
let _e1496 = ro_1;
param_286 = _e1496;
param_287 = _e1307;
param_288 = _e1309;
param_289 = vec4(((_e1492 * 8f) - 1.3f));
let _e1497 = tsNear_f((&param_283), (&param_284), (&param_285), (&param_286), (&param_287), (&param_288), (&param_289));
let _e1506 = tsRe;
let _e1508 = tsRe;
let _e1511 = (vec2((_e1508 * 8f)) - vec2<f32>(1.3f, 1.3f));
param_290 = vec4<f32>(-2.6f, 2.35f, _e1489.x, _e1489.y);
param_291 = vec4<f32>(0.75f, 1f, _e1489.z, _e1489.w);
param_292 = vec4<f32>(_e1506, _e1506, 0.16f, 0.2f);
let _e1515 = ro_1;
param_293 = _e1515;
param_294 = _e1307;
param_295 = _e1309;
param_296 = vec4<f32>(_e1511.x, _e1511.y, 1f, 1f);
let _e1516 = tsNear_f((&param_290), (&param_291), (&param_292), (&param_293), (&param_294), (&param_295), (&param_296));
let _e1524 = (_e1497 | (((_e1516 & 3i) << u32(4i)) | ((_e1516 & 12i) << u32(6i))));
let _e1525 = rd_2[2u];
let _e1530 = (((_e1525 > 0.05f) && (_e1482 > 0f)) && (_e1482 < 16f));
phi_5124_ = _e1530;
if _e1530 {
let _e1531 = ro_1[1u];
let _e1532 = rd_2[1u];
let _e1533 = ro_1[2u];
let _e1536 = rd_2[2u];
phi_5124_ = (abs(((_e1531 + ((_e1532 * (3.6f - _e1533)) / _e1536)) - 0.55f)) < 0.75f);
}
let _e1543 = phi_5124_;
phi_6540_ = _e1524;
if _e1543 {
phi_6540_ = (_e1524 | 1024i);
}
let _e1546 = phi_6540_;
let _e1936 = local_47;
phi_6620_ = _e1936;
let _e1941 = local_49;
phi_6588_ = _e1941;
let _e1946 = local_51;
phi_6569_ = _e1946;
let _e1951 = local_53;
phi_6549_ = _e1951;
let _e1956 = local_55;
phi_6541_ = _e1956;
phi_6539_ = _e1546;
phi_6538_ = 0i;
loop {
let _e1548 = phi_6620_;
let _e1550 = phi_6588_;
let _e1552 = phi_6569_;
let _e1554 = phi_6549_;
let _e1556 = phi_6541_;
let _e1558 = phi_6539_;
let _e1560 = phi_6538_;
local_22 = _e1556;
local_23 = _e1554;
local_59 = _e1554;
local_24 = _e1552;
local_25 = _e1556;
local_26 = _e1550;
local_60 = _e1550;
local_27 = _e1554;
local_28 = _e1554;
local_29 = _e1548;
local_30 = _e1556;
local_31 = _e1552;
if ((_e1560 < 7i) && (_e1558 != 0i)) {
param_297 = _e1558;
let _e1564 = tsBit_f((&param_297));
local_57 = (_e1558 & (_e1558 - 1i));
phi_6648_ = _e1564;
if (_e1564 == 10i) {
phi_6648_ = (_e1564 + i32(_e1482));
}
let _e1571 = phi_6648_;
param_298 = _e1571;
let _e1572 = tsBall_f((&param_298));
b_3 = _e1572;
let _e1574 = ro_1;
o_3 = (_e1572.xyz - _e1574);
let _e1576 = rd_2;
s_1 = _e1576;
let _e1577 = tsTn;
let _e1579 = o_3[1u];
o_3[1u] = (_e1579 / _e1577);
let _e1581 = tsTn;
let _e1583 = s_1[1u];
s_1[1u] = (_e1583 / _e1581);
let _e1585 = s_1;
let _e1586 = length(_e1585);
let _e1588 = (_e1585 / vec3(_e1586));
s_1 = _e1588;
let _e1589 = o_3;
let _e1590 = dot(_e1589, _e1588);
let _e1595 = sqrt(max((dot(_e1589, _e1589) - (_e1590 * _e1590)), 0f));
param_299 = _e1590;
let _e1596 = tsBlur_f((&param_299));
let _e1598 = b_3[3u];
let _e1600 = max(_e1596, (_e1598 * 0.04f));
let _e1601 = b_3[3u];
let _e1602 = b_3[3u];
let _e1609 = ((_e1590 - sqrt(max(((_e1601 * _e1602) - (_e1595 * _e1595)), 0f))) / _e1586);
let _e1612 = ((_e1571 > 7i) && (_e1571 < 10i));
let _e1613 = o_3;
let _e1614 = tsRt;
let _e1616 = o_3[1u];
let _e1618 = s_1;
let _e1619 = tsRt;
let _e1621 = s_1[1u];
rg = (vec2<f32>(dot(_e1613, _e1614), _e1616) - (vec2<f32>(dot(_e1618, _e1619), _e1621) * _e1590));
let _e1625 = b_3[3u];
let _e1627 = rg[0u];
let _e1628 = b_3[3u];
param_300 = (((_e1627 / _e1628) * 13f) + f32(_e1571));
let _e1633 = tsW_f((&param_300));
let _e1636 = rg[1u];
let _e1637 = b_3[3u];
param_301 = ((_e1636 / _e1637) * 11f);
let _e1640 = tsW_f((&param_301));
let _e1643 = (_e1625 * (0.93f + ((0.05f * _e1633) * _e1640)));
let _e1644 = (_e1590 > 0.1f);
phi_5279_ = _e1644;
if _e1644 {
let _e1645 = b_3[3u];
phi_5279_ = (_e1645 > 0.012f);
}
let _e1648 = phi_5279_;
phi_6844_ = _e1548;
phi_6819_ = _e1550;
phi_6798_ = _e1552;
phi_6781_ = _e1554;
phi_6760_ = _e1556;
if _e1648 {
let _e1649 = (_e1643 - _e1600);
if ((_e1595 < _e1649) && !(_e1612)) {
phi_6785_ = _e1554;
phi_6762_ = _e1556;
if (_e1609 < _e1556) {
tsHb[0i] = _e1572;
let _e1656 = tsTn;
tsHn[0i][0u] = _e1656;
phi_6785_ = (30i + _e1571);
phi_6762_ = _e1609;
}
let _e1660 = phi_6785_;
let _e1662 = phi_6762_;
phi_6847_ = _e1548;
phi_6822_ = _e1550;
phi_6799_ = _e1552;
phi_6784_ = _e1660;
phi_6761_ = _e1662;
} else {
let _e1663 = (_e1643 + _e1600);
phi_6849_ = _e1548;
phi_6824_ = _e1550;
phi_6801_ = _e1552;
if ((_e1595 < _e1663) && (_e1609 < _e1552)) {
tsHb[1i] = _e1572;
let _e1669 = tsTn;
tsHn[1i][0u] = _e1669;
param_302 = _e1663;
param_303 = _e1649;
param_304 = _e1595;
let _e1672 = tsS_f((&param_302), (&param_303), (&param_304));
if _e1612 {
let _e1673 = b_3[3u];
let _e1675 = b_3[3u];
param_305 = _e1675;
param_306 = (_e1673 * 0.4f);
param_307 = _e1595;
let _e1676 = tsS_f((&param_305), (&param_306), (&param_307));
phi_6652_ = (0.8f * _e1676);
} else {
phi_6652_ = 1f;
}
let _e1679 = phi_6652_;
phi_6849_ = (30i + _e1571);
phi_6824_ = (_e1672 * _e1679);
phi_6801_ = _e1609;
}
let _e1682 = phi_6849_;
let _e1684 = phi_6824_;
let _e1686 = phi_6801_;
phi_6847_ = _e1682;
phi_6822_ = _e1684;
phi_6799_ = _e1686;
phi_6784_ = _e1554;
phi_6761_ = _e1556;
}
let _e1688 = phi_6847_;
let _e1690 = phi_6822_;
let _e1692 = phi_6799_;
let _e1694 = phi_6784_;
let _e1696 = phi_6761_;
phi_6844_ = _e1688;
phi_6819_ = _e1690;
phi_6798_ = _e1692;
phi_6781_ = _e1694;
phi_6760_ = _e1696;
}
let _e1698 = phi_6844_;
let _e1700 = phi_6819_;
let _e1702 = phi_6798_;
let _e1704 = phi_6781_;
let _e1706 = phi_6760_;
local_48 = _e1698;
local_50 = _e1700;
local_52 = _e1702;
local_54 = _e1704;
local_56 = _e1706;
continue;
} else {
break;
}
continuing {
let _e1938 = local_48;
phi_6620_ = _e1938;
let _e1943 = local_50;
phi_6588_ = _e1943;
let _e1948 = local_52;
phi_6569_ = _e1948;
let _e1953 = local_54;
phi_6549_ = _e1953;
let _e1958 = local_56;
phi_6541_ = _e1958;
let _e1961 = local_57;
phi_6539_ = _e1961;
phi_6538_ = (_e1560 + 1i);
}
}
let _e1708 = ro_1;
let _e1709 = rd_2;
let _e1711 = local_22;
at1_ = (_e1708 + (_e1709 * _e1711));
let _e1714 = rd_2[0u];
let _e1715 = rd_2[2u];
let _e1716 = atan2(_e1714, _e1715);
let _e1718 = local_23;
if (_e1718 == 0i) {
let _e1723 = rd_2[1u];
phi_6564_ = vec2<f32>(clamp((0.5f + (_e1716 * 0.15915494f)), 0f, 1f), clamp((0.75f - _e1723), 0f, 1f));
} else {
let _e1728 = at1_[0u];
let _e1733 = at1_[1u];
phi_6564_ = vec2<f32>(clamp((0.5f + (_e1728 * 0.13f)), 0f, 1f), clamp((1f - (_e1733 * 0.6f)), 0f, 1f));
}
let _e1739 = phi_6564_;
param_308 = _e1739;
let _e1740 = piece_f((&param_308));
tsPc = _e1740;
phi_6611_ = vec3<f32>(0f, 0f, 0f);
let _e1989 = local_59;
phi_6566_ = _e1989;
loop {
let _e1742 = phi_6611_;
let _e1744 = phi_6566_;
local_61 = _e1742;
if (_e1744 < 1i) {
let _e1746 = rd_2;
param_309 = _e1746;
param_310 = _e1716;
let _e1747 = tsRoom_f((&param_309), (&param_310));
local_58 = _e1747;
continue;
} else {
break;
}
continuing {
let _e1986 = local_58;
phi_6611_ = _e1986;
phi_6566_ = (_e1744 + 1i);
}
}
let _e1750 = local_24;
let _e1752 = local_25;
let _e1755 = local_26;
let _e1995 = local_60;
phi_6607_ = _e1995;
if ((_e1750 > _e1752) || (_e1755 < 0.06f)) {
phi_6607_ = 0f;
}
let _e1759 = phi_6607_;
let _e1761 = local_27;
let _e1999 = local_61;
phi_6609_ = _e1999;
phi_6605_ = select(1i, 0i, (_e1761 > 0i));
loop {
let _e1765 = phi_6609_;
let _e1767 = phi_6605_;
local_32 = _e1765;
let _e1768 = (_e1767 < 2i);
phi_5438_ = _e1768;
if _e1768 {
phi_5438_ = ((_e1767 == 0i) || (_e1759 > 0f));
}
let _e1773 = phi_5438_;
if _e1773 {
let _e1774 = (_e1767 == 0i);
let _e1776 = local_28;
let _e1778 = local_29;
let _e1781 = local_30;
let _e1783 = local_31;
let _e1784 = select(_e1783, _e1781, _e1774);
param_311 = select(_e1778, _e1776, _e1774);
param_312 = _e1784;
param_313 = _e1767;
let _e1785 = tsShade_f((&param_311), (&param_312), (&param_313));
phi_6643_ = _e1785;
if (_e1022 > 0f) {
let _e1787 = tsHaze;
phi_6643_ = mix(_e1785, _e1787, vec3((_e1023 * (1f - exp(-(pow((_e1784 * select(0.15f, 0.08f, (_e737 < 0.5f))), 2f)))))));
}
let _e1799 = phi_6643_;
if _e1774 {
phi_6646_ = _e1799;
} else {
phi_6646_ = mix(_e1765, _e1799, vec3(_e1759));
}
let _e1803 = phi_6646_;
local_62 = _e1803;
continue;
} else {
break;
}
continuing {
let _e2001 = local_62;
phi_6609_ = _e2001;
phi_6605_ = (_e1767 + 1i);
}
}
let _e1806 = local_32;
let _e1807 = max(_e1806, vec3<f32>(0f, 0f, 0f));
let _e1815 = sqrt(clamp(((_e1807 * (vec3<f32>(1f, 1f, 1f) + (_e1807 * 0.12f))) / (vec3<f32>(1f, 1f, 1f) + (_e1807 * 0.6f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
return (_e1815 * (vec3<f32>(1.09f, 1.09f, 1.09f) - (_e1815 * 0.09f)));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_314: f32;
var phi_6860_: f32;
let _e539 = given.uStand[0u];
param_314 = _e539;
let _e540 = rot_f((&param_314));
let _e541 = (*p_5);
(*p_5) = (_e540 * _e541);
let _e545 = given.uBend[0u];
if (_e545 > 1.5f) {
let _e547 = (6.2831855f / _e545);
let _e548 = (*p_5);
let _e549 = length(_e548);
if (_e549 > 0.00001f) {
let _e552 = (*p_5)[1u];
let _e554 = (*p_5)[0u];
phi_6860_ = atan2(_e552, _e554);
} else {
phi_6860_ = 0f;
}
let _e557 = phi_6860_;
let _e564 = abs(((_e557 - (floor((_e557 / _e547)) * _e547)) - (3.1415927f / _e545)));
(*p_5) = (vec2<f32>(cos(_e564), sin(_e564)) * _e549);
}
let _e571 = given.uBend[1u];
let _e573 = (*p_5);
let _e574 = (*p_5);
let _e579 = (*p_5);
(*p_5) = (_e579 * max(0.2f, (1f + ((0.55f * _e571) * dot(_e573, _e574)))));
let _e583 = given.uBend[2u];
let _e586 = (*p_5)[1u];
let _e589 = given.uTime;
let _e593 = (*p_5)[1u];
let _e601 = (*p_5)[0u];
let _e606 = (*p_5)[0u];
let _e615 = (*p_5);
(*p_5) = (_e615 + (vec2<f32>((sin(((_e586 * 9f) + (_e589 * 0.53f))) + (0.6f * sin(((_e593 * 21f) - (_e589 * 0.71f))))), (sin(((_e601 * 8f) - (_e589 * 0.47f))) + (0.6f * sin(((_e606 * 19f) + (_e589 * 0.67f)))))) * (0.02f * _e583)));
let _e617 = (*p_5);
let _e620 = given.uStand[3u];
let _e624 = given.uStand;
return ((_e617 / vec2(_e620)) + _e624.yz);
}
fn main_1() {
var param_315: vec2<f32>;
var param_316: vec2<f32>;
var param_317: vec3<f32>;
var param_318: vec2<f32>;
var param_319: vec3<f32>;
var param_320: f32;
var param_321: vec3<f32>;
var param_322: vec2<f32>;
var phi_6107_: vec2<f32>;
var phi_6108_: vec3<f32>;
tsFoc = 4.6f;
tsK = 1.6f;
let _e544 = gl_FragCoord_1[0u];
let _e547 = given.uRes[1u];
let _e549 = gl_FragCoord_1[1u];
let _e551 = gl_FragCoord_1;
let _e556 = vec4<f32>(_e544, (_e547 - _e549), _e551.z, _e551.w).xy;
let _e558 = given.uRes;
let _e562 = ((_e556 - (_e558 * 0.5f)) / vec2(_e547));
let _e564 = given.uSize;
let _e567 = (_e562 / vec2((0.5f + _e564)));
let _e569 = given.uWorld;
let _e570 = (_e569 > 0.5f);
phi_6107_ = _e567;
if _e570 {
param_315 = _e567;
let _e571 = worldStand_f((&param_315));
phi_6107_ = _e571;
}
let _e573 = phi_6107_;
param_316 = _e573;
let _e574 = render_f((&param_316));
let _e575 = max(_e574, vec3<f32>(0f, 0f, 0f));
phi_6108_ = _e575;
if _e570 {
param_317 = _e575;
param_318 = _e562;
let _e576 = worldColour_f((&param_317), (&param_318));
phi_6108_ = _e576;
}
let _e578 = phi_6108_;
param_319 = _e578;
let _e580 = given.uHue;
param_320 = _e580;
let _e581 = hueShift_f((&param_319), (&param_320));
param_321 = _e581;
let _e582 = grade_f((&param_321));
let _e584 = given.uTime;
param_322 = (_e556 + vec2((fract(_e584) * 91.7f)));
let _e589 = hash21_f((&param_322));
let _e594 = clamp((_e582 + vec3(((_e589 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e594.x, _e594.y, _e594.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
