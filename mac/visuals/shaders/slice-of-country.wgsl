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
var<private> scHigh: f32;
var<private> scWat: f32;
var<private> scSlip: f32;
var<private> scBase: f32;
var<private> scAB: vec2<f32>;
var<private> scSun: vec3<f32>;
var<private> scER: vec2<f32>;
var<private> scSky: vec3<f32>;
var<private> scL: vec3<f32>;
var<private> scPit: f32;
var<private> scFw: vec2<f32>;
var<private> scNR: vec2<f32>;
var<private> scNL: vec2<f32>;
var<private> scRt: vec2<f32>;
var<private> scPap: vec3<f32>;
var<private> scPx: f32;
var<private> scFallX: f32;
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
var phi_6466_: bool;
let _e540 = given.uCalm;
let _e541 = (_e540 <= 0f);
phi_6466_ = _e541;
if _e541 {
let _e543 = given.uPull;
phi_6466_ = (_e543 <= 0f);
}
let _e546 = phi_6466_;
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
var phi_6834_: f32;
var phi_6835_: vec3<f32>;
var phi_6836_: f32;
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
phi_6834_ = _e560;
if (_e563 > 0f) {
let _e565 = (*c_5);
(*c_5) = max((_e565 + vec3((_e563 * (1f - (2f * min(_e560, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e573 = (*c_5);
param_3 = _e573;
let _e574 = worldLight_f((&param_3));
phi_6834_ = _e574;
}
let _e576 = phi_6834_;
let _e578 = given.uToned;
if (_e578 > 0f) {
let _e580 = clamp(_e576, 0f, 1f);
if (_e580 < 0.5f) {
let _e584 = given.uTones[0i];
let _e587 = given.uTones[1i];
phi_6835_ = mix(_e584, _e587, vec3(smoothstep(0f, 0.5f, _e580)));
} else {
let _e593 = given.uTones[1i];
let _e596 = given.uTones[2i];
phi_6835_ = mix(_e593, _e596, vec3(smoothstep(0.5f, 1f, _e580)));
}
let _e601 = phi_6835_;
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
phi_6836_ = mix(1f, (1f - _e626), -(_e628));
} else {
phi_6836_ = mix(1f, _e626, _e628);
}
let _e635 = phi_6836_;
let _e636 = (*c_5);
let _e638 = given.uMist;
(*c_5) = mix(_e636, _e638.xyz, vec3(clamp((_e621 * mix(1f, (1.4f * _e635), abs(_e628))), 0f, 1f)));
}
let _e647 = (*c_5);
let _e649 = given.uEdge;
let _e650 = (*p_1);
return (_e647 * (1f - (_e649 * smoothstep(0.3f, 1.05f, length((_e650 * vec2<f32>(0.8f, 1.1f)))))));
}
fn smin_f(a: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e538 = (*b);
let _e539 = (*a);
let _e542 = (*k);
let _e545 = clamp((0.5f + ((0.5f * (_e538 - _e539)) / _e542)), 0f, 1f);
let _e546 = (*b);
let _e547 = (*a);
let _e549 = (*k);
return (mix(_e546, _e547, _e545) - ((_e549 * _e545) * (1f - _e545)));
}
fn scSeg_f(p_2: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, wa: ptr<function, f32>, wb: ptr<function, f32>) -> f32 {
let _e540 = (*b_1);
let _e541 = (*a_1);
let _e542 = (_e540 - _e541);
let _e543 = (*p_2);
let _e544 = (*a_1);
let _e549 = clamp((dot((_e543 - _e544), _e542) / dot(_e542, _e542)), 0f, 1f);
let _e550 = (*p_2);
let _e551 = (*a_1);
let _e556 = (*wa);
let _e557 = (*wb);
return (length(((_e550 - _e551) - (_e542 * _e549))) - mix(_e556, _e557, _e549));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e541 = (*p_3);
let _e542 = floor(_e541);
let _e543 = (*p_3);
let _e544 = fract(_e543);
f = ((_e544 * _e544) * (vec2<f32>(3f, 3f) - (_e544 * 2f)));
param_5 = _e542;
let _e549 = hash21_f((&param_5));
param_6 = (_e542 + vec2<f32>(1f, 0f));
let _e551 = hash21_f((&param_6));
let _e553 = f[0u];
param_7 = (_e542 + vec2<f32>(0f, 1f));
let _e556 = hash21_f((&param_7));
param_8 = (_e542 + vec2<f32>(1f, 1f));
let _e558 = hash21_f((&param_8));
let _e559 = f[0u];
let _e562 = f[1u];
return mix(mix(_e549, _e551, _e553), mix(_e556, _e558, _e559), _e562);
}
fn scMolten_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var c_6: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
let _e574 = (*q_1)[1u];
param_9 = vec2<f32>((_e574 * 9f), 3f);
let _e577 = noise_f((&param_9));
let _e581 = (*q_1)[1u];
param_10 = vec2<f32>((_e581 * 34f), 8f);
let _e584 = noise_f((&param_10));
let _e589 = (*q_1)[0u];
(*q_1)[0u] = (_e589 + ((-0.62f + (0.05f * (_e577 - 0.5f))) + (0.016f * (_e584 - 0.5f))));
let _e591 = (*q_1);
param_11 = (_e591 * 15f);
let _e593 = noise_f((&param_11));
let _e596 = (*q_1)[1u];
(*q_1)[1u] = (_e596 + (0.022f * (_e593 - 0.5f)));
let _e598 = (*q_1);
let _e602 = given.uOwn[2i];
let _e606 = ((_e598 + vec2<f32>(0.02f, 0.37f)) / (vec2<f32>(0.36f, 0.11f) * (1f + (0.25f * _e602))));
c_6 = _e606;
let _e608 = c_6[0u];
let _e610 = c_6[0u];
let _e618 = (*q_1);
param_12 = _e618;
param_13 = vec2<f32>(-0.02f, -0.32f);
param_14 = vec2<f32>(0.02f, -0.02f);
param_15 = 0.05f;
param_16 = 0.015f;
let _e619 = scSeg_f((&param_12), (&param_13), (&param_14), (&param_15), (&param_16));
param_17 = ((length((_e606 + vec2<f32>(0f, (((0.22f * _e608) * _e610) - 0.1f)))) - 1f) * 0.11f);
param_18 = _e619;
param_19 = 0.07f;
let _e620 = smin_f((&param_17), (&param_18), (&param_19));
let _e621 = (*q_1);
param_20 = _e621;
param_21 = vec2<f32>(0.02f, -0.02f);
param_22 = vec2<f32>(0f, 0.85f);
param_23 = 0.015f;
param_24 = 0.028f;
let _e622 = scSeg_f((&param_20), (&param_21), (&param_22), (&param_23), (&param_24));
let _e624 = (*q_1);
param_25 = _e624;
param_26 = vec2<f32>(0.01f, -0.1f);
param_27 = vec2<f32>(0.3f, 0.13f);
param_28 = 0.011f;
param_29 = 0.002f;
let _e625 = scSeg_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
let _e627 = (*q_1);
param_30 = _e627;
param_31 = vec2<f32>(0.16f, 0.02f);
param_32 = vec2<f32>(0.46f, 0.03f);
param_33 = 0.006f;
param_34 = 0.001f;
let _e628 = scSeg_f((&param_30), (&param_31), (&param_32), (&param_33), (&param_34));
let _e630 = (*q_1);
param_35 = _e630;
param_36 = vec2<f32>(0.01f, 0.06f);
param_37 = vec2<f32>(-0.2f, 0.24f);
param_38 = 0.01f;
param_39 = 0.002f;
let _e631 = scSeg_f((&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
let _e633 = (*q_1);
param_40 = _e633;
param_41 = vec2<f32>(-0.1f, 0.155f);
param_42 = vec2<f32>(-0.3f, 0.12f);
param_43 = 0.005f;
param_44 = 0.001f;
let _e634 = scSeg_f((&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
return min(min(min(min(min(_e620, _e622), _e625), _e628), _e631), _e634);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e538 = (*p_4);
param_45 = _e538;
let _e539 = hash21_f((&param_45));
let _e540 = (*p_4);
param_46 = ((_e540 + vec2(_e539)) + vec2<f32>(17.3f, 17.3f));
let _e544 = hash21_f((&param_46));
return vec2<f32>(_e539, _e544);
}
fn scS_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e538 = (*x);
let _e539 = (*a_2);
let _e541 = (*b_2);
let _e542 = (*a_2);
(*x) = clamp(((_e538 - _e539) / (_e541 - _e542)), 0f, 1f);
let _e546 = (*x);
let _e547 = (*x);
let _e549 = (*x);
return ((_e546 * _e547) * (3f - (2f * _e549)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_333_: bool;
var phi_340_: bool;
var phi_347_: bool;
let _e537 = (*uv)[0u];
let _e538 = (_e537 < 0f);
phi_333_ = _e538;
if !(_e538) {
let _e540 = (*uv)[0u];
phi_333_ = (_e540 > 1f);
}
let _e543 = phi_333_;
phi_340_ = _e543;
if !(_e543) {
let _e546 = (*uv)[1u];
phi_340_ = (_e546 < 0f);
}
let _e549 = phi_340_;
phi_347_ = _e549;
if !(_e549) {
let _e552 = (*uv)[1u];
phi_347_ = (_e552 > 1f);
}
let _e555 = phi_347_;
if _e555 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e556 = (*uv);
let _e557 = textureSample(uMapT, uMapS, _e556);
return _e557;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e536 = (*n);
return fract((sin((_e536 * 127.1f)) * 43758.547f));
}
fn scRock_f(i: ptr<function, i32>) -> vec3<f32> {
var param_47: f32;
var phi_6655_: vec3<f32>;
var phi_6656_: vec3<f32>;
var phi_6657_: vec3<f32>;
var phi_6658_: vec3<f32>;
var phi_6659_: vec3<f32>;
var phi_6660_: vec3<f32>;
let _e538 = given.uVar;
if (_e538 > 0.5f) {
let _e540 = (*i);
param_47 = ((f32(_e540) * 1.7f) + 2f);
let _e544 = hash11_f((&param_47));
return mix(vec3<f32>(0.47f, 0.485f, 0.51f), vec3<f32>(0.88f, 0.87f, 0.84f), vec3((_e544 * _e544)));
}
let _e548 = (*i);
let _e549 = (_e548 & 7i);
if (_e549 == 0i) {
phi_6660_ = vec3<f32>(0.87f, 0.75f, 0.52f);
} else {
if (_e549 == 1i) {
phi_6659_ = vec3<f32>(0.5f, 0.6f, 0.68f);
} else {
if (_e549 == 2i) {
phi_6658_ = vec3<f32>(0.91f, 0.86f, 0.72f);
} else {
if (_e549 == 3i) {
phi_6657_ = vec3<f32>(0.74f, 0.42f, 0.31f);
} else {
if (_e549 == 4i) {
phi_6656_ = vec3<f32>(0.83f, 0.64f, 0.38f);
} else {
if (_e549 == 5i) {
phi_6655_ = vec3<f32>(0.46f, 0.49f, 0.53f);
} else {
phi_6655_ = select(vec3<f32>(0.6f, 0.63f, 0.52f), vec3<f32>(0.82f, 0.63f, 0.56f), vec3((_e549 == 6i)));
}
let _e560 = phi_6655_;
phi_6656_ = _e560;
}
let _e562 = phi_6656_;
phi_6657_ = _e562;
}
let _e564 = phi_6657_;
phi_6658_ = _e564;
}
let _e566 = phi_6658_;
phi_6659_ = _e566;
}
let _e568 = phi_6659_;
phi_6660_ = _e568;
}
let _e570 = phi_6660_;
return _e570;
}
fn scWash_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
let _e539 = (*q_2);
param_48 = (_e539 * 7f);
let _e541 = noise_f((&param_48));
let _e543 = (*q_2);
param_49 = ((_e543 * 19f) + vec2<f32>(4f, 4f));
let _e546 = noise_f((&param_49));
let _e549 = (*q_2);
param_50 = (_e549 * 70f);
let _e551 = noise_f((&param_50));
return (((0.55f * _e541) + (0.3f * _e546)) + (0.15f * _e551));
}
fn scSq_f(x_1: ptr<function, f32>) -> f32 {
let _e536 = (*x_1);
let _e537 = (*x_1);
return (_e536 * _e537);
}
fn scHill_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_51: f32;
var a_3: vec2<f32>;
let _e539 = given.uVar;
if (_e539 > 0.5f) {
let _e541 = (*q_3);
let _e543 = length((_e541 - vec2<f32>(0.62f, 0.05f)));
let _e544 = (*q_3);
let _e545 = (_e544 - vec2<f32>(1.95f, 0.55f));
param_51 = (1f + (9f * dot(_e545, _e545)));
let _e553 = scSq_f((&param_51));
return ((0.86f * exp((_e543 * -2.4f))) + (0.2f / _e553));
}
let _e556 = (*q_3);
a_3 = (_e556 - vec2<f32>(1.16f, 0.5f));
let _e558 = (*q_3);
let _e559 = (_e558 - vec2<f32>(-0.02f, 0.98f));
let _e561 = a_3[0u];
let _e563 = a_3[0u];
let _e567 = a_3[1u];
let _e569 = a_3[1u];
let _e572 = a_3[0u];
let _e574 = a_3[1u];
let _e576 = (((1f + ((7f * _e561) * _e563)) + ((1.6f * _e567) * _e569)) + ((2f * _e572) * _e574));
let _e580 = (1f + (9f * dot(_e559, _e559)));
return (((0.37f / _e576) * (1f / _e576)) + ((0.24f / _e580) * (1f / _e580)));
}
fn scFace_f(P: ptr<function, vec3<f32>>, s: ptr<function, f32>, px: ptr<function, f32>, lit: ptr<function, f32>, h_1: ptr<function, f32>) -> vec3<f32> {
var f2_: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var w: array<f32, 16>;
var param_55: f32;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: i32;
var param_59: f32;
var param_60: f32;
var m: vec4<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var hue: vec3<f32>;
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
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var e: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var e_1: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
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
var phi_6661_: f32;
var phi_6662_: f32;
var phi_6664_: f32;
var phi_6665_: f32;
var phi_6669_: f32;
var phi_6667_: i32;
var local: f32;
var phi_6671_: f32;
var phi_6670_: i32;
var phi_6673_: i32;
var local_1: f32;
var local_2: f32;
var phi_6681_: vec3<f32>;
var phi_6677_: f32;
var phi_1809_: bool;
var phi_6691_: f32;
var phi_6690_: f32;
var phi_6689_: f32;
var phi_6687_: f32;
var phi_6693_: f32;
var phi_6697_: vec3<f32>;
var phi_6699_: f32;
var phi_6698_: vec3<f32>;
var local_3: f32;
var local_4: f32;
let _e634 = (*s);
let _e636 = (*P)[1u];
let _e637 = vec2<f32>(_e634, _e636);
f2_ = _e637;
let _e640 = given.uOwn[2i];
let _e641 = (*P);
param_52 = _e641.xz;
let _e643 = scHill_f((&param_52));
let _e644 = scHigh;
let _e645 = (_e643 * _e644);
let _e647 = (*P)[0u];
let _e649 = (*P)[1u];
let _e653 = (*P)[2u];
let _e657 = given.uVar;
let _e658 = (_e657 < 0.5f);
let _e660 = ((((_e647 * 0.94f) - (_e649 * 0.34f)) - (_e653 * 0.25f)) - select(1.12f, 0.74f, _e658));
let _e661 = (_e640 < 0f);
if _e661 {
phi_6661_ = (1f + _e640);
} else {
phi_6661_ = (1f + (1.8f * _e640));
}
let _e666 = phi_6661_;
let _e667 = (*P)[0u];
let _e669 = (*P)[2u];
let _e675 = (*P)[0u];
let _e677 = (*P)[2u];
let _e684 = max(_e640, 0f);
let _e686 = (*P)[0u];
let _e688 = (*P)[2u];
let _e691 = (*P)[1u];
let _e698 = given.uDrone;
let _e700 = (*P)[0u];
let _e701 = (*P)[2u];
let _e707 = (((_e666 * ((0.045f * sin((((2.6f * _e667) - (2.1f * _e669)) + 0.9f))) + (0.02f * sin(((6.1f * _e675) + (4.3f * _e677)))))) + ((_e684 * 0.09f) * sin((((7f * _e686) - (6f * _e688)) + (2f * _e691))))) + ((0.055f * _e698) * cos(((2.4f * (_e700 - _e701)) - 1.2f))));
let _e708 = (*P)[1u];
if _e658 {
if _e661 {
phi_6662_ = (1f + _e640);
} else {
phi_6662_ = 1f;
}
let _e712 = phi_6662_;
phi_6664_ = (_e708 - (((mix(0.8f, 0.95f, _e684) * _e712) * _e645) + _e707));
} else {
phi_6664_ = (_e708 - ((((_e645 * clamp(((_e708 + 0.9f) * 0.5263158f), 0f, 1f)) * 0.85f) * (1f + (0.9f * min(_e640, 0f)))) + (_e707 * 0.7f)));
}
let _e730 = phi_6664_;
let _e732 = scSlip;
param_53 = (_e637 * 11f);
let _e736 = noise_f((&param_53));
param_54 = (_e637 * 40f);
let _e740 = noise_f((&param_54));
if _e658 {
let _e745 = scBase;
phi_6665_ = (0.33f - _e745);
} else {
phi_6665_ = 1.8f;
}
let _e748 = phi_6665_;
phi_6669_ = 0f;
phi_6667_ = 0i;
loop {
let _e753 = phi_6669_;
let _e755 = phi_6667_;
local = _e753;
local_2 = _e753;
if (_e755 < 16i) {
param_55 = ((f32(_e755) * 3.1f) + 5f);
let _e760 = hash11_f((&param_55));
param_56 = _e760;
let _e761 = scSq_f((&param_56));
let _e767 = given.uBands[(15i - _e755)];
w[_e755] = ((0.25f + (1.9f * _e761)) * (1f + (1.1f * _e767)));
let _e772 = w[_e755];
local_3 = (_e753 + _e772);
continue;
} else {
break;
}
continuing {
let _e1340 = local_3;
phi_6669_ = _e1340;
phi_6667_ = (_e755 + 1i);
}
}
let _e781 = local;
phi_6671_ = (clamp((1f - abs((1f - abs(((select(0.5f, 0.13f, _e658) - ((_e730 + (step(0f, _e660) * _e732)) + ((0.007f * (_e736 - 0.5f)) + (0.003f * (_e740 - 0.5f))))) / _e748))))), 0f, 0.9999f) * _e781);
phi_6670_ = 0i;
loop {
let _e784 = phi_6671_;
let _e786 = phi_6670_;
local_1 = _e784;
phi_6673_ = 0i;
if (_e786 < 16i) {
let _e789 = w[_e786];
if ((_e784 < _e789) || (_e786 == 15i)) {
phi_6673_ = _e786;
break;
}
let _e793 = w[_e786];
local_4 = (_e784 - _e793);
continue;
} else {
break;
}
continuing {
let _e1345 = local_4;
phi_6671_ = _e1345;
phi_6670_ = (_e786 + 1i);
}
}
let _e797 = phi_6673_;
let _e799 = w[_e797];
let _e801 = local_1;
let _e803 = clamp((_e801 / _e799), 0f, 1f);
let _e804 = w[_e797];
let _e806 = local_2;
let _e808 = ((_e804 / _e806) * _e748);
let _e809 = (_e803 * _e808);
let _e812 = f32(_e797);
param_57 = (_e637 + vec2((_e812 * 3f)));
let _e816 = scWash_f((&param_57));
param_58 = _e797;
let _e817 = scRock_f((&param_58));
let _e820 = given.uOwn[6i];
let _e822 = (abs(_e820) * 0.8f);
phi_6681_ = _e817;
if (_e822 > 0f) {
let _e825 = ((_e797 * 3i) + 1i);
let _e835 = given.uKind[(_e825 - (i32(floor((f32(_e825) / f32(5i)))) * 5i))];
param_59 = ((_e812 * 2.3f) + 1f);
let _e838 = hash11_f((&param_59));
param_60 = _e838;
let _e839 = scSq_f((&param_60));
phi_6681_ = mix(_e817, mix(_e835, vec3<f32>(0.97f, 0.94f, 0.88f), vec3((0.55f * _e839))), vec3(_e822));
}
let _e846 = phi_6681_;
let _e847 = (*s);
let _e849 = (*s);
if (_e849 > 0f) {
let _e852 = scAB[0u];
phi_6677_ = _e852;
} else {
let _e854 = scAB[1u];
phi_6677_ = _e854;
}
let _e856 = phi_6677_;
param_61 = vec2<f32>((0.5f + ((0.5f * _e847) / _e856)), ((_e812 + _e803) * 0.0625f));
let _e862 = piece_f((&param_61));
m = _e862;
let _e864 = m[3u];
let _e866 = given.uEnergy;
let _e870 = clamp((_e864 * (1f + (1.3f * _e866))), 0f, 1f);
param_62 = 0.3f;
param_63 = 0.7f;
param_64 = (_e816 + (0.3f * _e870));
let _e873 = scS_f((&param_62), (&param_63), (&param_64));
let _e877 = clamp((_e870 * (0.75f + (0.5f * _e873))), 0f, 1f);
let _e879 = m[3u];
let _e882 = (_e862.xyz / vec3(max(_e879, 0.04f)));
hue = _e882;
let _e884 = hue[0u];
let _e886 = hue[1u];
let _e888 = hue[2u];
hue = (_e882 / vec3(max(max(_e884, max(_e886, _e888)), 0.2f)));
param_65 = 0.3f;
param_66 = 0.7f;
param_67 = _e816;
let _e894 = scS_f((&param_65), (&param_66), (&param_67));
let _e899 = ((_e846 * _e846) * select(0.85f, 1.02f, _e658));
let _e900 = hue;
let _e905 = mix(_e900, vec3(dot(_e900, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3(select(0.5f, 0.35f, _e658)));
hue = _e905;
param_68 = 0.15f;
param_69 = 1f;
param_70 = _e803;
let _e915 = scS_f((&param_68), (&param_69), (&param_70));
let _e917 = given.uTone;
let _e930 = mix((mix(_e846, vec3<f32>(0.97f, 0.94f, 0.88f), vec3(((0.22f + (0.32f * _e894)) * 0.8f))) * (1f - (((0.14f + (0.12f * _e917)) * _e915) * _e915))), (mix(_e899, (((_e899 * _e905) * 1.15f) + ((_e905 * 0.08f) * _e905)), vec3<f32>(0.75f, 0.75f, 0.75f)) * (1f - ((0.25f * _e915) * _e915))), vec3((_e877 * 0.88f)));
let _e931 = (*px);
let _e932 = (_e931 * 1.2f);
param_71 = (_e932 + 0.0065f);
param_72 = 0f;
param_73 = min(((1f - _e803) * _e808), (_e809 * 1.6f));
let _e939 = scS_f((&param_71), (&param_72), (&param_73));
param_74 = (_e932 + 0.0045f);
param_75 = 0f;
param_76 = abs(((_e809 - 0.006f) - (_e932 + 0.0015f)));
let _e949 = scS_f((&param_74), (&param_75), (&param_76));
let _e952 = mix((_e930 * (vec3<f32>(1f, 1f, 1f) - (((vec3<f32>(1f, 1f, 1f) - _e930) * 0.62f) * _e939))), vec3<f32>(0.97f, 0.94f, 0.88f), vec3(((0.6f * (1f - _e877)) * _e949)));
let _e953 = (*s);
let _e956 = ((_e797 * 5i) + 1i);
let _e963 = (_e956 - (i32(floor((f32(_e956) / f32(4i)))) * 4i));
let _e964 = (_e963 == 0i);
phi_1809_ = _e964;
if !(_e964) {
phi_1809_ = (_e657 > 0.5f);
}
let _e968 = phi_1809_;
if _e968 {
let _e969 = (vec2<f32>(_e953, _e809) * 52f);
let _e970 = floor(_e969);
param_77 = (_e970 + vec2((_e812 * 7f)));
let _e974 = hash22_f((&param_77));
param_78 = (_e970 + vec2<f32>(9f, 9f));
let _e976 = hash21_f((&param_78));
let _e980 = given.uTexture;
param_79 = ((0.1f + (0.14f * _e976)) + (0.1f * _e980));
param_80 = 0.08f;
param_81 = length(((fract(_e969) - vec2<f32>(0.3f, 0.3f)) - (_e974 * 0.4f)));
let _e988 = scS_f((&param_79), (&param_80), (&param_81));
let _e989 = (0.5f * _e980);
param_82 = (_e970 + vec2<f32>(3f, 3f));
let _e992 = hash21_f((&param_82));
phi_6689_ = ((_e988 * step((0.55f - _e989), _e992)) * (0.45f + _e989));
} else {
if (_e963 == 1i) {
param_83 = ((_e812 * 3.1f) + 5f);
let _e1000 = hash11_f((&param_83));
param_84 = _e1000;
let _e1001 = scSq_f((&param_84));
let _e1012 = (_e809 / max((_e808 / max(floor((((((0.25f + (1.9f * _e1001)) * 0.071428575f) * _e748) * 33.333336f) + 0.5f)), 1f)), 0.012f));
let _e1013 = floor(_e1012);
let _e1014 = (*s);
param_85 = (_e1013 + _e812);
let _e1023 = hash11_f((&param_85));
e = abs((fract(vec2<f32>((((_e1014 * 13.333333f) + (0.5f * (_e1013 - (floor((_e1013 / 2f)) * 2f)))) + (0.3f * _e1023)), _e1012)) - vec2<f32>(0.5f, 0.5f)));
let _e1031 = e[0u];
let _e1034 = e[1u];
param_86 = 0.42f;
param_87 = 0.5f;
param_88 = max((_e1031 + 0.02f), _e1034);
let _e1036 = scS_f((&param_86), (&param_87), (&param_88));
phi_6690_ = (0.4f * _e1036);
} else {
phi_6691_ = 0f;
if (_e963 == 2i) {
let _e1039 = (*s);
let _e1041 = (_e809 * 55f);
param_89 = floor(_e1041);
let _e1043 = hash11_f((&param_89));
let _e1046 = vec2<f32>(((_e1039 * 14f) + (7f * _e1043)), _e1041);
e_1 = abs((fract(_e1046) - vec2<f32>(0.5f, 0.5f)));
param_90 = 0.22f;
param_91 = 0.12f;
let _e1051 = e_1[1u];
param_92 = _e1051;
let _e1052 = scS_f((&param_90), (&param_91), (&param_92));
param_93 = 0.36f;
param_94 = 0.3f;
let _e1055 = e_1[0u];
param_95 = _e1055;
let _e1056 = scS_f((&param_93), (&param_94), (&param_95));
param_96 = floor(_e1046);
let _e1059 = hash21_f((&param_96));
phi_6691_ = (((0.42f * _e1052) * _e1056) * step(0.4f, _e1059));
}
let _e1063 = phi_6691_;
phi_6690_ = _e1063;
}
let _e1065 = phi_6690_;
phi_6689_ = _e1065;
}
let _e1067 = phi_6689_;
if ((_e657 > 0.5f) || _e964) {
let _e1074 = given.uTexture;
phi_6687_ = ((0.5f - (0.25f * _e657)) * _e1074);
} else {
phi_6687_ = 0.1f;
}
let _e1077 = phi_6687_;
param_97 = 0.011f;
param_98 = 0.003f;
let _e1078 = (*px);
param_99 = _e1078;
let _e1079 = scS_f((&param_97), (&param_98), (&param_99));
param_100 = (_e637 * 130f);
let _e1084 = noise_f((&param_100));
let _e1088 = abs(_e660);
let _e1089 = (*px);
param_101 = (0.0025f + _e1089);
param_102 = 0f;
param_103 = _e1088;
let _e1091 = scS_f((&param_101), (&param_102), (&param_103));
let _e1097 = given.uKind[4i];
let _e1101 = given.uHits;
let _e1109 = scSun;
let _e1113 = given.uKind[0i];
let _e1117 = given.uCue;
let _e1119 = (*s);
let _e1120 = abs(_e1119);
let _e1125 = ((mix((mix(_e952, (_e952 * vec3<f32>(0.5f, 0.46f, 0.44f)), vec3(mix(_e1077, _e1067, _e1079))) * (0.94f + (0.1f * _e1084))), vec3<f32>(0.2f, 0.16f, 0.14f), vec3((0.75f * _e1091))) + (((((_e1097 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1101) * 0.6f) * exp((_e1088 * -15f)))) + ((((_e1109 * 0.4f) + (_e1113 * 0.2f)) * _e1117) * exp((_e1120 * -7f))));
if _e658 {
let _e1126 = (*h_1);
let _e1127 = (*P)[1u];
let _e1128 = (_e1126 - _e1127);
param_104 = (_e637 * 20f);
let _e1130 = noise_f((&param_104));
let _e1131 = (0.008f * _e1130);
param_105 = (_e1131 + 0.022f);
param_106 = (_e1131 + 0.013999999f);
param_107 = _e1128;
let _e1135 = scS_f((&param_105), (&param_106), (&param_107));
let _e1139 = (*px);
param_108 = (0.006f + _e1139);
param_109 = 0.004f;
param_110 = _e1128;
let _e1141 = scS_f((&param_108), (&param_109), (&param_110));
phi_6699_ = 0f;
phi_6698_ = mix(mix(_e1125, vec3<f32>(0.36f, 0.26f, 0.19f), vec3((0.85f * _e1135))), vec3<f32>(0.38f, 0.42f, 0.22f), vec3(_e1141));
} else {
let _e1144 = (*P);
let _e1146 = scER;
let _e1148 = (*P)[1u];
param_111 = vec2<f32>(dot(_e1144.xz, _e1146), _e1148);
let _e1150 = scMolten_f((&param_111));
let _e1151 = (*s);
phi_6693_ = _e1150;
if (_e1151 < 0f) {
let _e1153 = (*s);
phi_6693_ = (_e1150 - (2.2f * _e1153));
}
let _e1157 = phi_6693_;
let _e1158 = (*P)[1u];
let _e1161 = given.uTime;
let _e1167 = (0.5f + (0.5f * sin((6.2831855f * ((_e1158 * 2f) - (_e1161 * 0.12f))))));
let _e1170 = given.uLow;
let _e1178 = given.uPhrase;
let _e1185 = ((((0.34f + ((0.22f * _e866) * _e1170)) + (0.08f * sin((_e1161 * 0.25f)))) + (_e1178 * (0.35f + ((0.55f * _e1167) * _e1167)))) + (0.5f * _e1117));
param_112 = 0f;
param_113 = -0.1f;
param_114 = _e1157;
let _e1186 = scS_f((&param_112), (&param_113), (&param_114));
param_115 = ((_e637 * 1.3f) + vec2<f32>(9f, 9f));
let _e1196 = scWash_f((&param_115));
let _e1199 = (mix((mix(vec3<f32>(0.83f, 0.43f, 0.37f), vec3<f32>(0.95f, 0.7f, 0.6f), vec3(_e1186)) * 0.93f), vec3<f32>(1f, 0.78f, 0.56f), vec3((0.6f * clamp(_e1185, 0f, 1f)))) * (0.9f + (0.16f * _e1196)));
let _e1201 = max(-(_e820), 0f);
phi_6697_ = _e1199;
if (_e1201 > 0f) {
param_116 = -0.1f;
param_117 = 0f;
param_118 = _e1157;
let _e1204 = scS_f((&param_116), (&param_117), (&param_118));
param_119 = (_e637 * 2f);
let _e1211 = scWash_f((&param_119));
phi_6697_ = mix(_e1199, (mix(vec3<f32>(0.16f, 0.46f, 0.52f), vec3<f32>(0.62f, 0.86f, 0.84f), vec3(clamp(((0.35f * _e1185) + (0.6f * _e1204)), 0f, 1f))) * (0.92f + (0.1f * _e1211))), vec3(_e1201));
}
let _e1218 = phi_6697_;
let _e1220 = f2_[0u];
let _e1223 = f2_[1u];
let _e1226 = f2_[0u];
let _e1228 = f2_[1u];
param_120 = (_e637 * 13f);
let _e1233 = noise_f((&param_120));
param_121 = (vec2<f32>(((_e1220 * 3f) - (_e1223 * 5f)), ((_e1226 * 11f) + (_e1228 * 8f))) + vec2((0.8f * _e1233)));
let _e1237 = noise_f((&param_121));
let _e1240 = max(_e1157, 0f);
let _e1243 = exp((_e1240 * -8f));
let _e1258 = (*px);
param_122 = (0.022f + _e1258);
param_123 = 0f;
param_124 = abs((_e1237 - 0.5f));
let _e1260 = scS_f((&param_122), (&param_123), (&param_124));
param_125 = 0.3f;
param_126 = 0.8f;
param_127 = _e1243;
let _e1261 = scS_f((&param_125), (&param_126), (&param_127));
let _e1270 = (*px);
param_128 = (0.006f + _e1270);
param_129 = 0.002f;
param_130 = _e1157;
let _e1272 = scS_f((&param_128), (&param_129), (&param_130));
let _e1275 = (*px);
let _e1278 = (*px);
param_131 = _e1278;
param_132 = -(_e1275);
param_133 = (_e1157 + 0.003f);
let _e1279 = scS_f((&param_131), (&param_132), (&param_133));
let _e1285 = (*h_1);
let _e1286 = (*P)[1u];
param_134 = 0.02f;
param_135 = 0f;
param_136 = (_e1285 - _e1286);
let _e1288 = scS_f((&param_134), (&param_135), (&param_136));
phi_6699_ = max(_e1279, ((0.6f * _e1243) * _e1243));
phi_6698_ = mix(mix(mix(mix(mix(_e1125, mix(((_e1125 * vec3<f32>(1.2f, 0.76f, 0.68f)) + vec3<f32>(0.07f, 0.015f, 0f)), ((_e1125 * vec3<f32>(0.7f, 1f, 1.02f)) + vec3<f32>(0f, 0.04f, 0.05f)), vec3(_e1201)), vec3(clamp(((_e1243 * _e1243) * (0.45f + (0.6f * _e1185))), 0f, 1f))), (_e1218 * 1.05f), vec3((((_e1260 * _e1261) * clamp((0.25f + _e1185), 0f, 1f)) * 0.8f))), (_e1218 * 0.55f), vec3(_e1272)), _e1218, vec3(_e1279)), vec3<f32>(0.35f, 0.33f, 0.33f), vec3((_e1288 * 0.6f)));
}
let _e1293 = phi_6699_;
let _e1295 = phi_6698_;
let _e1296 = (*P)[1u];
let _e1297 = (*h_1);
if (_e1296 > _e1297) {
let _e1299 = scWat;
let _e1300 = (*P)[1u];
let _e1309 = (*px);
let _e1311 = scWat;
let _e1312 = (*P)[1u];
param_137 = (0.006f + _e1309);
param_138 = 0.002f;
param_139 = (_e1311 - _e1312);
let _e1314 = scS_f((&param_137), (&param_138), (&param_139));
let _e1318 = scSky;
let _e1321 = (*lit);
return ((mix((mix(vec3<f32>(0.62f, 0.76f, 0.79f), vec3<f32>(0.3f, 0.47f, 0.56f), vec3(clamp(((_e1299 - _e1300) * 3.3333333f), 0f, 1f))) * (0.95f + (0.1f * _e816))), vec3<f32>(0.95f, 0.95f, 0.95f), vec3((0.6f * _e1314))) * mix(vec3<f32>(1f, 1f, 1f), _e1318, vec3<f32>(0.2f, 0.2f, 0.2f))) * (0.8f + (0.25f * _e1321)));
}
let _e1325 = scSky;
let _e1327 = scSun;
let _e1328 = (*lit);
return (_e1295 * mix(mix((_e1325 * vec3<f32>(0.87f, 0.85f, 0.85f)), _e1327, vec3(_e1328)), vec3<f32>(1f, 1f, 1f), vec3(_e1293)));
}
fn scDay_f(q_4: ptr<function, vec2<f32>>, n_1: ptr<function, vec3<f32>>, sun: ptr<function, f32>, cs: ptr<function, f32>, patchy: ptr<function, f32>) -> f32 {
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
let _e546 = given.uLoop;
let _e547 = (6.2831855f * _e546);
let _e553 = given.uTime;
let _e559 = ((vec2<f32>(cos(_e547), sin(_e547)) * 0.2f) + vec2<f32>(sin((_e553 * 0.011f)), cos((_e553 * 0.013f))));
let _e560 = (*q_4);
let _e570 = (_e560 - vec2<f32>((0.75f + (0.5f * sin((_e553 * 0.09f)))), (0.55f + (0.3f * cos((_e553 * 0.067f))))));
let _e572 = given.uPad;
let _e573 = dot(_e570, _e570);
(*patchy) = (_e572 * exp((_e573 * -5f)));
let _e578 = (*q_4);
param_140 = (((_e578 * 2.1f) + _e559) + vec2<f32>(3f, 3f));
let _e582 = noise_f((&param_140));
let _e584 = (*q_4);
param_141 = ((_e584 * 5.3f) + (_e559 * 2f));
let _e588 = noise_f((&param_141));
param_142 = 0.48f;
param_143 = 0.62f;
param_144 = ((_e582 * 0.7f) + (_e588 * 0.3f));
let _e591 = scS_f((&param_142), (&param_143), (&param_144));
(*cs) = _e591;
let _e592 = (*n_1);
let _e593 = scL;
let _e596 = (*sun);
let _e598 = (*cs);
let _e600 = (*patchy);
return ((clamp(dot(_e592, _e593), 0f, 1f) * _e596) * (1f - ((0.5f * _e598) * (1f - (0.5f * _e600)))));
}
fn scScree_f(P_1: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, sun_1: ptr<function, f32>) -> vec3<f32> {
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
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
var phi_6767_: vec3<f32>;
var phi_6769_: vec3<f32>;
var phi_6768_: vec3<f32>;
let _e580 = (*P_1);
let _e582 = (_e580.xz - vec2<f32>(0.62f, 0.05f));
let _e583 = length(_e582);
let _e586 = (_e582 / vec2(max(_e583, 0.001f)));
param_145 = ((_e586 * 5f) + vec2((_e583 * 2f)));
let _e591 = noise_f((&param_145));
param_146 = ((_e586 * 13f) + vec2((_e583 * 4f)));
let _e597 = noise_f((&param_146));
let _e599 = ((_e591 * 0.6f) + (_e597 * 0.4f));
let _e602 = (*P_1);
param_147 = (_e602.xz * 60f);
let _e605 = noise_f((&param_147));
let _e611 = given.uOwn[0i];
let _e616 = (*P_1)[1u];
let _e617 = (_e599 - 0.5f);
param_148 = 0.05f;
param_149 = 0.35f;
param_150 = (_e616 + (0.25f * _e617));
let _e620 = scS_f((&param_148), (&param_149), (&param_150));
let _e624 = (*P_1);
param_151 = (_e624.xz * 14f);
let _e627 = noise_f((&param_151));
let _e630 = (*P_1)[1u];
param_152 = 0.66f;
param_153 = 0.35f;
param_154 = (_e630 + (0.3f * _e617));
let _e633 = scS_f((&param_152), (&param_153), (&param_154));
let _e637 = scWat;
let _e638 = (*P_1)[1u];
param_155 = -0.05f;
param_156 = -0.012f;
param_157 = (_e637 - _e638);
let _e640 = scS_f((&param_155), (&param_156), (&param_157));
let _e642 = mix(mix(mix((mix(vec3<f32>(0.53f, 0.53f, 0.54f), vec3<f32>(0.72f, 0.71f, 0.69f), vec3(_e599)) * (0.88f + (0.22f * _e605))), vec3<f32>(0.95f, 0.96f, 0.98f), vec3((max(-(_e611), 0f) * _e620))), mix(vec3<f32>(0.46f, 0.56f, 0.33f), vec3<f32>(0.62f, 0.66f, 0.4f), vec3(_e627)), vec3((max(_e611, 0f) * _e633))), vec3<f32>(0.8f, 0.76f, 0.66f), vec3(_e640));
let _e643 = (*P_1);
param_158 = _e643.xz;
let _e645 = (*n_2);
param_159 = _e645;
let _e646 = (*sun_1);
param_160 = _e646;
let _e647 = scDay_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162));
let _e648 = param_162;
let _e651 = given.uOwn[6i];
let _e653 = max(-(_e651), 0f);
phi_6767_ = _e642;
if (_e653 > 0f) {
phi_6767_ = mix(_e642, (vec3<f32>(0.9f, 0.9f, 0.86f) * (0.8f + (0.25f * _e599))), vec3((_e653 * 0.8f)));
}
let _e662 = phi_6767_;
let _e663 = max(_e651, 0f);
phi_6769_ = _e662;
phi_6768_ = vec3<f32>(0f, 0f, 0f);
if (_e663 > 0f) {
param_163 = ((_e586 * 2.6f) + vec2<f32>(0f, (_e583 * 1.3f)));
let _e669 = noise_f((&param_163));
let _e671 = (*P_1);
param_164 = (_e671.xz * 5f);
let _e674 = noise_f((&param_164));
let _e679 = abs((fract(((_e669 * 4.5f) + (_e674 * 0.45f))) - 0.5f));
param_165 = (_e586 * 4f);
let _e681 = noise_f((&param_165));
param_166 = 1.05f;
param_167 = 0.55f;
param_168 = (_e583 + (0.4f * _e681));
let _e684 = scS_f((&param_166), (&param_167), (&param_168));
param_169 = 0.05f;
param_170 = 0.13f;
param_171 = _e583;
let _e685 = scS_f((&param_169), (&param_170), (&param_171));
let _e687 = ((_e684 * _e685) * _e663);
param_172 = 0.1f;
param_173 = 0.7f;
param_174 = _e583;
let _e688 = scS_f((&param_172), (&param_173), (&param_174));
let _e692 = max(((0.05f + (0.1f * _e688)) * _e687), 0.002f);
let _e695 = given.uTime;
let _e704 = given.uPhrase;
let _e708 = given.uCue;
let _e710 = (((0.55f + (0.3f * sin((((_e583 * 16f) - (_e695 * 0.35f)) + (_e669 * 9f))))) + (0.6f * _e704)) + (0.4f * _e708));
param_175 = _e692;
param_176 = (_e692 * 0.35f);
param_177 = _e679;
let _e712 = scS_f((&param_175), (&param_176), (&param_177));
let _e716 = (_e692 * 3f);
param_178 = _e716;
param_179 = _e692;
param_180 = _e679;
let _e717 = scS_f((&param_178), (&param_179), (&param_180));
param_181 = _e716;
param_182 = _e692;
param_183 = _e679;
let _e723 = scS_f((&param_181), (&param_182), (&param_183));
phi_6769_ = (_e662 * (1f - ((0.6f * _e687) * _e723)));
phi_6768_ = ((((vec3<f32>(1.2f, 0.42f, 0.18f) * _e712) * _e710) * _e687) + (((vec3<f32>(0.4f, 0.1f, 0.05f) * _e717) * _e710) * _e687));
}
let _e728 = phi_6769_;
let _e730 = phi_6768_;
let _e731 = scSky;
let _e733 = scSun;
let _e739 = given.uKind[1i];
param_184 = 0.16f;
param_185 = 0.02f;
param_186 = _e583;
let _e748 = scS_f((&param_184), (&param_185), (&param_186));
let _e751 = given.uPhrase;
let _e755 = given.uCue;
return ((_e730 + ((_e728 * ((_e731 * 0.46f) + (_e733 * _e647))) * (vec3<f32>(1f, 1f, 1f) + ((vec3<f32>(0.15f, 0.15f, 0.15f) + (_e739 * 0.5f)) * _e648)))) + ((mix(vec3<f32>(0.55f, 0.16f, 0.1f), vec3<f32>(0.06f, 0.3f, 0.34f), vec3(_e653)) * _e748) * ((0.35f + (0.5f * _e751)) + (0.8f * _e755))));
}
fn scRiver_f(q_5: ptr<function, vec2<f32>>) -> f32 {
let _e537 = (*q_5)[1u];
let _e539 = (*q_5)[0u];
let _e546 = ((6.6f * (_e537 + (0.05f * sin(((8f * _e539) + 1f))))) + 0.2f);
let _e551 = ((2.2f * _e546) + 1f);
let _e559 = ((0.99f * cos(_e546)) + (0.43f * cos(_e551)));
let _e560 = (*q_5)[0u];
return ((_e560 - ((0.43f + (0.15f * sin(_e546))) + (0.03f * sin(_e551)))) / sqrt((1f + (_e559 * _e559))));
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e536 = (*a_4);
let _e537 = cos(_e536);
let _e538 = (*a_4);
let _e539 = sin(_e538);
return mat2x2<f32>(vec2<f32>(_e537, -(_e539)), vec2<f32>(_e539, _e537));
}
fn scFields_f(P_2: ptr<function, vec3<f32>>, n_3: ptr<function, vec3<f32>>, px_1: ptr<function, f32>, sun_2: ptr<function, f32>) -> vec3<f32> {
var q_6: vec2<f32>;
var v: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var c_7: vec2<f32>;
var f_1: vec2<f32>;
var sz: vec2<f32>;
var param_190: vec2<f32>;
var e0_: vec2<f32>;
var e1_: vec2<f32>;
var col: vec3<f32>;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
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
var param_235: vec2<f32>;
var param_236: vec3<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var hs: vec2<f32>;
var param_240: vec2<f32>;
var at: vec2<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var u: vec2<f32>;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var U_1: vec2<f32>;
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
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var u_1: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var phi_6701_: f32;
var phi_6700_: f32;
var phi_6702_: vec3<f32>;
var phi_6703_: vec3<f32>;
var phi_6704_: vec3<f32>;
var phi_6705_: f32;
var phi_6715_: vec3<f32>;
var phi_6713_: f32;
var phi_6712_: f32;
var phi_6711_: i32;
var phi_6742_: f32;
var phi_6738_: vec3<f32>;
var phi_6734_: f32;
var phi_6728_: i32;
var phi_6730_: f32;
var phi_6731_: f32;
var phi_3481_: bool;
var phi_6766_: f32;
var phi_6764_: vec3<f32>;
var phi_6765_: f32;
var phi_6763_: vec3<f32>;
var phi_6760_: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_6717_: vec3<f32>;
var phi_6716_: i32;
var phi_6718_: vec2<f32>;
var phi_3879_: bool;
var phi_3887_: bool;
var phi_3894_: bool;
var phi_6754_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
let _e674 = (*P_2);
let _e675 = _e674.xz;
q_6 = _e675;
let _e676 = (*px_1);
let _e677 = scPit;
let _e678 = (_e676 / _e677);
param_187 = 0.42f;
let _e679 = rot_f((&param_187));
let _e680 = (_e679 * _e675);
let _e681 = _e680.yx;
v = ((_e680 + ((sin(((_e681 * vec2<f32>(6f, 5f)) + vec2<f32>(1f, 2f))) * 0.035f) + (sin((_e681 * 17f)) * 0.012f))) * vec2<f32>(4.6f, 7.2f));
let _e693 = v[1u];
let _e694 = floor(_e693);
param_188 = (_e694 + 11f);
let _e696 = hash11_f((&param_188));
let _e698 = (0.75f + (0.6f * _e696));
let _e700 = v[0u];
param_189 = (_e694 + 3f);
let _e703 = hash11_f((&param_189));
let _e705 = ((_e700 * _e698) + (9f * _e703));
let _e707 = vec2<f32>(floor(_e705), _e694);
c_7 = _e707;
let _e709 = c_7[0u];
let _e711 = v[1u];
f_1 = vec2<f32>((_e705 - _e709), (_e711 - _e694));
sz = vec2<f32>((0.21739131f / _e698), 0.1388889f);
param_190 = (_e707 + vec2<f32>(5f, 5f));
let _e718 = hash21_f((&param_190));
if (_e718 > 0.55f) {
let _e721 = f_1[0u];
f_1[0u] = (_e721 * 2f);
let _e724 = sz[0u];
sz[0u] = (_e724 * 0.5f);
let _e727 = f_1[0u];
let _e732 = f_1[0u];
f_1[0u] = fract(_e732);
phi_6700_ = fract(((_e718 * 7.3f) + (floor(_e727) * 0.37f)));
} else {
phi_6701_ = _e718;
if (_e718 > 0.4f) {
let _e736 = f_1[1u];
f_1[1u] = (_e736 * 2f);
let _e739 = sz[1u];
sz[1u] = (_e739 * 0.5f);
let _e742 = f_1[1u];
let _e747 = f_1[1u];
f_1[1u] = fract(_e747);
phi_6701_ = fract(((_e718 * 5.1f) + (floor(_e742) * 0.41f)));
}
let _e750 = phi_6701_;
phi_6700_ = _e750;
}
let _e752 = phi_6700_;
let _e753 = f_1;
let _e754 = sz;
e0_ = (_e753 * _e754);
e1_ = ((vec2<f32>(1f, 1f) - _e753) * _e754);
let _e759 = e0_[0u];
let _e761 = e0_[1u];
let _e764 = e1_[0u];
let _e766 = e1_[1u];
let _e770 = fract((_e752 * 17.7f));
let _e773 = given.uOwn[0i];
let _e774 = max(_e773, 0f);
let _e776 = max(-(_e773), 0f);
let _e777 = vec3(_e770);
if (_e752 < 0.34f) {
phi_6704_ = mix(vec3<f32>(0.58f, 0.66f, 0.38f), vec3<f32>(0.7f, 0.73f, 0.46f), _e777);
} else {
if (_e752 < 0.52f) {
phi_6703_ = vec3<f32>(0.89f, 0.79f, 0.5f);
} else {
if (_e752 < 0.66f) {
phi_6702_ = vec3<f32>(0.66f, 0.5f, 0.4f);
} else {
phi_6702_ = select(vec3<f32>(0.44f, 0.57f, 0.37f), vec3<f32>(0.8f, 0.81f, 0.6f), vec3((_e752 < 0.84f)));
}
let _e786 = phi_6702_;
phi_6703_ = _e786;
}
let _e788 = phi_6703_;
phi_6704_ = _e788;
}
let _e790 = phi_6704_;
col = _e790;
let _e792 = col[0u];
let _e794 = col[1u];
let _e797 = vec3(_e774);
col = mix(_e790, (vec3<f32>(0.63f, 0.48f, 0.22f) * (_e792 + _e794)), _e797);
let _e801 = given.uOwn[6i];
let _e802 = max(_e801, 0f);
let _e803 = (_e802 > 0f);
if _e803 {
let _e804 = col;
col = mix(_e804, mix(vec3<f32>(0.82f, 0.77f, 0.68f), vec3<f32>(0.7f, 0.66f, 0.6f), _e777), vec3((_e802 * 0.85f)));
}
if (_e770 > 0.5f) {
let _e811 = f_1[0u];
let _e813 = sz[0u];
phi_6705_ = (_e811 * _e813);
} else {
let _e816 = f_1[1u];
let _e818 = sz[1u];
phi_6705_ = (_e816 * _e818);
}
let _e821 = phi_6705_;
param_191 = 0.006f;
param_192 = 0.002f;
param_193 = _e678;
let _e823 = scS_f((&param_191), (&param_192), (&param_193));
param_194 = 0.2f;
param_195 = 0.5f;
param_196 = abs((fract((_e821 * 83.333336f)) - 0.5f));
let _e832 = scS_f((&param_194), (&param_195), (&param_196));
let _e835 = col;
col = (_e835 * (1f - ((select(0.05f, 0.16f, ((_e752 > 0.34f) && (_e752 < 0.66f))) * _e823) * _e832)));
param_197 = ((_e675 * 1.5f) + vec2((_e752 * 9f)));
let _e841 = scWash_f((&param_197));
let _e844 = col;
col = (_e844 * (0.9f + (0.2f * _e841)));
let _e847 = (*P_2)[1u];
param_198 = (_e675 * 6f);
let _e849 = noise_f((&param_198));
param_199 = 0.17f;
param_200 = 0.26f;
param_201 = (_e847 + (0.1f * _e849));
let _e852 = scS_f((&param_199), (&param_200), (&param_201));
param_202 = (_e675 * 9f);
let _e854 = noise_f((&param_202));
let _e858 = scHigh;
let _e861 = (*n_3);
param_203 = (_e675 * 13f);
let _e865 = noise_f((&param_203));
param_204 = 0.45f;
param_205 = 0.8f;
param_206 = (length(_e861.xz) + (0.3f * _e865));
let _e868 = scS_f((&param_204), (&param_205), (&param_206));
let _e872 = col;
param_207 = (_e675 * vec2<f32>(34f, 22f));
let _e874 = noise_f((&param_207));
col = mix(_e872, (mix(mix(mix(vec3<f32>(0.6f, 0.58f, 0.4f), vec3<f32>(0.58f, 0.5f, 0.46f), vec3(_e854)), vec3<f32>(0.72f, 0.48f, 0.3f), _e797), vec3<f32>(0.62f, 0.61f, 0.6f), vec3((max((_e858 - 1f), 0f) * _e868))) * (0.85f + (0.3f * _e874))), vec3(_e852));
param_208 = (_e675 * 60f);
let _e881 = noise_f((&param_208));
let _e883 = (0.0042f + (0.003f * _e881));
let _e884 = (_e678 * 0.6f);
param_209 = (_e883 + _e884);
param_210 = (_e883 - _e884);
param_211 = min(min(_e759, _e761), min(_e764, _e766));
let _e887 = scS_f((&param_209), (&param_210), (&param_211));
let _e895 = col;
param_212 = (_e675 * 25f);
let _e897 = noise_f((&param_212));
let _e907 = vec3(_e776);
col = mix(mix(_e895, (vec3<f32>(0.97f, 0.975f, 0.98f) * (0.95f + (0.07f * _e897))), vec3((_e776 * 0.9f))), mix(mix(vec3<f32>(0.25f, 0.34f, 0.2f), vec3<f32>(0.5f, 0.33f, 0.18f), vec3((_e774 * 0.7f))), vec3<f32>(0.37f, 0.34f, 0.32f), _e907), vec3((((_e887 * (1f - _e852)) * min(1f, ((2f * _e883) / max(_e678, 0.001f)))) * 0.85f)));
let _e913 = max(-(_e801), 0f);
let _e914 = (_e913 > 0f);
if _e914 {
let _e916 = q_6[0u];
let _e919 = q_6[1u];
param_213 = (_e675 * 5f);
let _e924 = noise_f((&param_213));
param_214 = (_e675 * 3f);
let _e929 = noise_f((&param_214));
let _e937 = col;
param_215 = 0.008f;
param_216 = 0.002f;
param_217 = _e678;
let _e939 = scS_f((&param_215), (&param_216), (&param_217));
param_218 = (_e675 * 40f);
let _e943 = noise_f((&param_218));
col = mix(_e937, (mix(mix(vec3<f32>(0.9f, 0.76f, 0.54f), vec3<f32>(0.8f, 0.6f, 0.42f), vec3(_e929)), mix(vec3<f32>(0.93f, 0.93f, 0.93f), vec3<f32>(0.8f, 0.5f, 0.34f), _e797), vec3((max(_e774, _e776) * 0.8f))) * ((0.95f + ((0.05f * sin(((((_e916 * 3.1f) + (_e919 * 1.4f)) * 46f) + (5f * _e924)))) * _e939)) + (0.08f * (_e943 - 0.5f)))), vec3(_e913));
}
param_219 = _e675;
let _e950 = scRiver_f((&param_219));
let _e951 = abs(_e950);
let _e953 = q_6[1u];
let _e956 = (0.006f * sin((_e953 * 11f)));
let _e957 = (0.019f + _e956);
let _e958 = (_e678 * 0.5f);
param_220 = (_e957 + _e958);
param_221 = (_e957 - _e958);
param_222 = _e951;
let _e961 = scS_f((&param_220), (&param_221), (&param_222));
let _e962 = (1f - _e913);
let _e964 = q_6[1u];
let _e967 = given.uTime;
let _e970 = fract(((_e964 * 2.2f) + (_e967 * 0.16f)));
param_223 = 0f;
param_224 = 0.5f;
param_225 = _e970;
let _e971 = scS_f((&param_223), (&param_224), (&param_225));
param_226 = 1f;
param_227 = 0.6f;
param_228 = _e970;
let _e972 = scS_f((&param_226), (&param_227), (&param_228));
let _e974 = q_6[1u];
let _e984 = given.uKind[3i];
let _e987 = given.uPhrase;
let _e992 = mix(mix(vec3<f32>(0.44f, 0.6f, 0.7f), vec3<f32>(0.7f, 0.8f, 0.84f), vec3((0.5f + (0.5f * sin(((_e974 * 9f) + 1f)))))), mix(vec3<f32>(1.06f, 1.06f, 1.06f), _e984, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(clamp((_e987 * (0.45f + (_e971 * _e972))), 0f, 1f)));
let _e993 = col;
param_229 = ((_e956 + 0.024f) + _e678);
param_230 = (_e956 + 0.021f);
param_231 = _e951;
let _e998 = scS_f((&param_229), (&param_230), (&param_231));
let _e1002 = mix(_e993, (_e992 * vec3<f32>(0.6f, 0.62f, 0.65f)), vec3(((_e998 * 0.6f) * _e962)));
col = _e1002;
let _e1003 = scWat;
let _e1004 = (*P_2)[1u];
param_232 = -0.045f;
param_233 = -0.012f;
param_234 = (_e1003 - _e1004);
let _e1006 = scS_f((&param_232), (&param_233), (&param_234));
col = mix(_e1002, vec3<f32>(0.9f, 0.83f, 0.66f), vec3(_e1006));
param_235 = _e675;
let _e1009 = (*n_3);
param_236 = _e1009;
let _e1010 = (*sun_2);
param_237 = _e1010;
let _e1011 = scDay_f((&param_235), (&param_236), (&param_237), (&param_238), (&param_239));
let _e1012 = param_238;
let _e1013 = param_239;
let _e1014 = col;
let _e1015 = scSky;
let _e1017 = (*n_3)[1u];
let _e1021 = scSun;
let _e1028 = given.uKind[1i];
let _e1033 = given.uEnergy;
let _e1039 = scSun;
let _e1040 = scSky;
let _e1050 = scFw;
let _e1051 = scPit;
let _e1053 = scPit;
let _e1054 = scPit;
let _e1061 = (*n_3);
let _e1063 = (*n_3)[1u];
let _e1067 = (((_e1050 * _e1051) / vec2(sqrt(max((1f - (_e1053 * _e1054)), 0.01f)))) - (_e1061.xz / vec2(max(_e1063, 0.2f))));
phi_6715_ = vec3<f32>(0f, 0f, 0f);
phi_6713_ = 0f;
phi_6712_ = 0f;
phi_6711_ = -1i;
loop {
let _e1069 = phi_6715_;
let _e1071 = phi_6713_;
let _e1073 = phi_6712_;
let _e1075 = phi_6711_;
local_5 = _e1073;
local_6 = _e1071;
local_7 = _e1069;
local_8 = _e1071;
local_9 = _e1071;
local_10 = _e1071;
if (_e1075 <= 1i) {
phi_6742_ = _e1071;
phi_6738_ = _e1069;
phi_6734_ = _e1073;
phi_6728_ = -1i;
loop {
let _e1078 = phi_6742_;
let _e1080 = phi_6738_;
let _e1082 = phi_6734_;
let _e1084 = phi_6728_;
local_12 = _e1080;
local_13 = _e1078;
local_14 = _e1082;
if (_e1084 <= 1i) {
let _e1089 = (floor((_e675 * vec2<f32>(20f, 20f))) + vec2<f32>(f32(_e1084), f32(_e1075)));
param_240 = (_e1089 + vec2<f32>(7f, 7f));
let _e1091 = hash22_f((&param_240));
hs = _e1091;
let _e1095 = (((_e1089 + vec2<f32>(0.25f, 0.25f)) + (_e1091 * 0.5f)) * 0.05f);
at = _e1095;
param_241 = ((_e1095 * 3.2f) + vec2<f32>(8f, 8f));
let _e1098 = noise_f((&param_241));
let _e1101 = hs[0u];
param_242 = 0.5f;
param_243 = 0.2f;
let _e1105 = at[0u];
param_244 = _e1105;
let _e1106 = scS_f((&param_242), (&param_243), (&param_244));
param_245 = 0.58f;
param_246 = 0.63f;
param_247 = (((_e1098 * 0.75f) + (0.25f * _e1101)) - (0.12f * _e1106));
let _e1109 = scS_f((&param_245), (&param_246), (&param_247));
param_248 = (_e1089 + vec2<f32>(31f, 31f));
let _e1111 = hash21_f((&param_248));
param_249 = _e1095;
let _e1114 = scRiver_f((&param_249));
param_250 = 0.03f;
param_251 = 0.05f;
param_252 = abs(_e1114);
let _e1116 = scS_f((&param_250), (&param_251), (&param_252));
let _e1117 = scNR;
let _e1122 = scNL;
let _e1127 = ((_e1109 + step(0.95f, _e1111)) * ((_e1116 * step(0f, (dot(_e1095, _e1117) - 0.01f))) * step(0f, (dot(_e1095, _e1122) - 0.01f))));
phi_6730_ = _e1127;
if _e803 {
param_253 = (_e1089 + vec2<f32>(13f, 13f));
let _e1129 = hash21_f((&param_253));
param_254 = ((_e1095 * 2.6f) + vec2<f32>(3f, 3f));
let _e1133 = noise_f((&param_254));
param_255 = 0.72f;
param_256 = 0.58f;
param_257 = _e1133;
let _e1134 = scS_f((&param_255), (&param_256), (&param_257));
param_258 = _e1095;
let _e1136 = scRiver_f((&param_258));
param_259 = 0.032f;
param_260 = 0.045f;
param_261 = abs(_e1136);
let _e1138 = scS_f((&param_259), (&param_260), (&param_261));
let _e1140 = scNR;
let _e1145 = scNL;
phi_6730_ = mix(_e1127, ((((step(0.28f, _e1129) * _e1134) * _e1138) * step(0f, (dot(_e1095, _e1140) - 0.02f))) * step(0f, (dot(_e1095, _e1145) - 0.02f))), _e802);
}
let _e1152 = phi_6730_;
phi_6731_ = _e1152;
if _e914 {
param_262 = 0.1f;
param_263 = 0.6f;
param_264 = _e913;
let _e1153 = scS_f((&param_262), (&param_263), (&param_264));
phi_6731_ = (_e1152 * (1f - _e1153));
}
let _e1157 = phi_6731_;
if (_e1157 < 0.4f) {
phi_6765_ = _e1078;
phi_6763_ = _e1080;
phi_6760_ = _e1082;
continue;
}
let _e1160 = hs[1u];
let _e1164 = ((0.012f + (0.01f * _e1160)) * clamp(_e1157, 0f, 1f));
let _e1165 = (_e675 - _e1095);
let _e1166 = scRt;
let _e1169 = (_e1164 * 1.05f);
let _e1171 = vec2<f32>(dot(_e1165, _e1166), (dot(_e1165, _e1067) - _e1169));
u = _e1171;
let _e1172 = scL;
let _e1175 = (_e1165 + (_e1172.xz * 0.022f));
let _e1176 = scRt;
let _e1179 = scFw;
param_265 = 1.25f;
param_266 = 0.6f;
param_267 = (length(vec2<f32>((dot(_e1175, _e1176) * 0.7f), dot(_e1175, _e1179))) / _e1164);
let _e1184 = scS_f((&param_265), (&param_266), (&param_267));
let _e1185 = max(_e1082, _e1184);
phi_3481_ = _e803;
if _e803 {
param_268 = (_e1089 + vec2<f32>(5f, 5f));
let _e1187 = hash21_f((&param_268));
phi_3481_ = (_e1187 < _e802);
}
let _e1190 = phi_3481_;
if _e1190 {
let _e1191 = hs[0u];
let _e1193 = hs[0u];
let _e1196 = (_e1164 * (0.95f + ((0.6f * _e1191) * _e1193)));
param_269 = (_e1089 + vec2<f32>(2f, 2f));
let _e1198 = hash21_f((&param_269));
let _e1200 = (0.35f + (0.75f * _e1198));
let _e1201 = (*px_1);
let _e1202 = (_e1201 / _e1196);
let _e1204 = u[0u];
let _e1206 = u[1u];
U_1 = (vec2<f32>(_e1204, (_e1206 + _e1169)) / vec2(_e1196));
let _e1211 = -(_e1202);
let _e1213 = U_1[0u];
let _e1217 = U_1[1u];
param_270 = _e1202;
param_271 = _e1211;
param_272 = max((abs(_e1213) - 0.92f), (abs((_e1217 - _e1200)) - _e1200));
let _e1222 = scS_f((&param_270), (&param_271), (&param_272));
let _e1223 = U_1[0u];
let _e1226 = U_1[1u];
let _e1227 = (2f * _e1200);
let _e1232 = U_1[1u];
param_273 = _e1202;
param_274 = _e1211;
param_275 = max(((abs(_e1223) - 1.05f) + (0.75f * max((_e1226 - _e1227), 0f))), (abs(((_e1232 - _e1227) - 0.38f)) - 0.4f));
let _e1238 = scS_f((&param_273), (&param_274), (&param_275));
let _e1239 = hs[0u];
let _e1244 = given.uKind[i32((_e1239 * 4.99f))];
let _e1246 = U_1[0u];
param_276 = _e1211;
param_277 = _e1202;
param_278 = (_e1246 - 0.2f);
let _e1248 = scS_f((&param_276), (&param_277), (&param_278));
let _e1250 = mix(mix(vec3<f32>(0.97f, 0.93f, 0.85f), _e1244, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0.66f, 0.62f, 0.68f), vec3(_e1248));
let _e1251 = U_1[0u];
let _e1257 = U_1[1u];
param_279 = 0.02f;
param_280 = 0.006f;
let _e1264 = (*px_1);
param_281 = _e1264;
let _e1265 = scS_f((&param_279), (&param_280), (&param_281));
let _e1269 = given.uKeys;
let _e1271 = given.uLevel;
let _e1273 = hs[1u];
let _e1278 = given.uOwn[1i];
let _e1281 = hs[0u];
let _e1290 = hs[1u];
let _e1294 = hs[1u];
let _e1299 = given.uKind[i32((_e1294 * 4.99f))];
let _e1306 = U_1[0u];
phi_6765_ = max(max(_e1078, _e1222), _e1238);
phi_6763_ = mix(mix(_e1080, mix(_e1250, mix((_e1250 * 0.45f), vec3<f32>(1.6f, 1.1f, 0.5f), vec3(clamp(((_e1269 + ((0.25f * _e1271) * _e1273)) + (max(-(_e1278), 0f) * step(0.35f, _e1281))), 0f, 1f))), vec3(((step(abs((abs((_e1251 + 0.1f)) - 0.4f)), 0.13f) * step(abs((fract((_e1257 * 1.6f)) - 0.5f)), 0.22f)) * _e1265))), vec3(_e1222)), (mix(mix(vec3<f32>(0.72f, 0.38f, 0.28f), vec3<f32>(0.45f, 0.46f, 0.52f), vec3(step(0.6f, _e1290))), mix((_e1299 * 0.85f), vec3<f32>(0.95f, 0.95f, 0.95f), _e907), vec3(select(0.55f, 0.85f, (_e776 > 0f)))) * select(1.05f, 0.78f, (_e1306 > 0.2f))), vec3(_e1238));
phi_6760_ = _e1185;
continue;
}
let _e1320 = u[0u];
let _e1323 = hs[0u];
let _e1329 = u[1u];
let _e1335 = (*px_1);
let _e1338 = (*px_1);
param_282 = (1f + (_e1335 / _e1164));
param_283 = (1f - (_e1338 / _e1164));
param_284 = ((length((_e1171 * vec2<f32>(1f, 0.95f))) / _e1164) + ((0.12f * sin((((_e1320 / _e1164) * 5f) + (_e1323 * 20f)))) * sin(((_e1329 / _e1164) * 5f))));
let _e1341 = scS_f((&param_282), (&param_283), (&param_284));
phi_6766_ = _e1078;
phi_6764_ = _e1080;
if (_e1341 > 0f) {
let _e1343 = hs[0u];
let _e1346 = hs[0u];
let _e1350 = u[1u];
param_285 = -0.1f;
param_286 = 0.7f;
param_287 = (_e1350 / _e1164);
let _e1352 = scS_f((&param_285), (&param_286), (&param_287));
let _e1356 = u[0u];
let _e1357 = u[1u];
param_288 = 1f;
param_289 = -1f;
param_290 = ((_e1356 - (_e1357 * 0.8f)) / _e1164);
let _e1361 = scS_f((&param_288), (&param_289), (&param_290));
phi_6766_ = max(_e1078, _e1341);
phi_6764_ = mix(_e1080, (mix(mix(mix(vec3<f32>(0.27f, 0.37f, 0.23f), vec3<f32>(0.48f, 0.53f, 0.29f), vec3(_e1343)), mix(vec3<f32>(0.62f, 0.25f, 0.12f), vec3<f32>(0.8f, 0.55f, 0.2f), vec3(_e1346)), _e797), mix(vec3<f32>(0.42f, 0.38f, 0.36f), vec3<f32>(0.9f, 0.91f, 0.93f), vec3(_e1352)), _e907) * (0.62f + (0.5f * _e1361))), vec3(select(1f, _e1341, (_e1078 > 0f))));
}
let _e1371 = phi_6766_;
let _e1373 = phi_6764_;
phi_6765_ = _e1371;
phi_6763_ = _e1373;
phi_6760_ = _e1185;
continue;
} else {
break;
}
continuing {
let _e1375 = phi_6765_;
let _e1377 = phi_6763_;
let _e1379 = phi_6760_;
phi_6742_ = _e1375;
phi_6738_ = _e1377;
phi_6734_ = _e1379;
phi_6728_ = (_e1084 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1569 = local_12;
phi_6715_ = _e1569;
let _e1572 = local_13;
phi_6713_ = _e1572;
let _e1575 = local_14;
phi_6712_ = _e1575;
phi_6711_ = (_e1075 + 1i);
}
}
let _e1383 = local_5;
let _e1386 = local_6;
let _e1391 = scSky;
let _e1393 = scSun;
let _e1400 = local_7;
let _e1403 = local_8;
let _e1405 = local_9;
let _e1407 = local_10;
phi_6717_ = mix((mix(((_e1014 * ((_e1015 * (0.56f + (0.08f * _e1017))) + ((_e1021 * 0.7f) * _e1011))) * (vec3<f32>(1f, 1f, 1f) + (((vec3<f32>(0.2f, 0.2f, 0.2f) + (_e1028 * 0.5f)) * _e1013) * (0.4f + (0.6f * _e1033))))), ((_e992 * mix(_e1039, _e1040, vec3<f32>(0.5f, 0.5f, 0.5f))) * (1f - (0.2f * _e1012))), vec3((_e961 * _e962))) * (1f - ((0.38f * _e1383) * (1f - _e1386)))), (_e1400 * ((_e1391 * 0.35f) + ((_e1393 * 0.7f) * (1f - (0.4f * _e1012))))), vec3<f32>(_e1403, _e1405, _e1407));
phi_6716_ = 0i;
loop {
let _e1411 = phi_6717_;
let _e1413 = phi_6716_;
local_11 = _e1411;
if (_e1413 < 3i) {
let _e1415 = (_e1413 == 0i);
if _e1415 {
phi_6718_ = vec2<f32>(0.66f, 0.52f);
} else {
phi_6718_ = select(vec2<f32>(0.82f, 1.02f), vec2<f32>(0.16f, 0.4f), vec2((_e1413 == 1i)));
}
let _e1420 = phi_6718_;
let _e1421 = select(0.03f, 0.045f, _e1415);
let _e1422 = (_e675 - _e1420);
let _e1423 = scRt;
let _e1428 = (vec2<f32>(dot(_e1422, _e1423), dot(_e1422, _e1067)) / vec2(_e1421));
u_1 = _e1428;
let _e1429 = (*px_1);
let _e1430 = (_e1429 / _e1421);
let _e1431 = (_e913 > 0.3f);
phi_3879_ = _e1431;
if !(_e1431) {
let _e1434 = u_1[0u];
phi_3879_ = (abs(_e1434) > 3f);
}
let _e1438 = phi_3879_;
phi_3887_ = _e1438;
if !(_e1438) {
let _e1441 = u_1[1u];
phi_3887_ = (_e1441 < -2f);
}
let _e1444 = phi_3887_;
phi_3894_ = _e1444;
if !(_e1444) {
let _e1447 = u_1[1u];
phi_3894_ = (_e1447 > 3f);
}
let _e1450 = phi_3894_;
if _e1450 {
phi_6754_ = _e1411;
continue;
}
let _e1452 = u_1[0u];
let _e1457 = u_1[1u];
param_291 = 0.15f;
param_292 = -0.1f;
param_293 = max((abs((_e1452 - 1.4f)) - 0.75f), (abs((_e1457 - 0.12f)) - 0.25f));
let _e1462 = scS_f((&param_291), (&param_292), (&param_293));
let _e1466 = -(_e1430);
let _e1467 = u_1[0u];
let _e1470 = u_1[1u];
param_294 = _e1430;
param_295 = _e1466;
param_296 = max((abs(_e1467) - 1f), (abs((_e1470 - 0.4f)) - 0.42f));
let _e1475 = scS_f((&param_294), (&param_295), (&param_296));
let _e1476 = u_1[0u];
let _e1479 = u_1[1u];
let _e1483 = u_1[1u];
param_297 = _e1430;
param_298 = _e1466;
param_299 = max(((abs(_e1476) - 1.12f) + (0.3f * (_e1479 - 0.8f))), (abs((_e1483 - 1.1f)) - 0.32f));
let _e1488 = scS_f((&param_297), (&param_298), (&param_299));
let _e1489 = u_1[0u];
param_300 = _e1466;
param_301 = _e1430;
param_302 = (_e1489 - 0.35f);
let _e1491 = scS_f((&param_300), (&param_301), (&param_302));
let _e1494 = scSky;
let _e1495 = scSun;
let _e1501 = scSun;
let _e1503 = u_1[0u];
let _e1511 = u_1[0u];
param_303 = (0.15f + _e1430);
param_304 = (0.15f - _e1430);
param_305 = abs((abs(_e1511) - 0.5f));
let _e1515 = scS_f((&param_303), (&param_304), (&param_305));
let _e1519 = u_1[1u];
param_306 = (0.22f + _e1430);
param_307 = (0.2f - _e1430);
param_308 = abs((_e1519 - 0.38f));
let _e1522 = scS_f((&param_306), (&param_307), (&param_308));
let _e1525 = given.uKeys;
let _e1527 = given.uMic;
let _e1530 = given.uLevel;
let _e1535 = given.uOwn[1i];
let _e1549 = dot(_e1428, _e1428);
phi_6754_ = (mix(mix(mix((_e1411 * (1f - (0.4f * _e1462))), (mix(vec3<f32>(1f, 0.985f, 0.95f), vec3<f32>(0.72f, 0.73f, 0.78f), vec3(_e1491)) * mix(_e1494, _e1495, vec3<f32>(0.7f, 0.7f, 0.7f))), vec3(_e1475)), ((mix(vec3<f32>(0.6f, 0.34f, 0.26f), vec3<f32>(0.93f, 0.94f, 0.96f), _e907) * _e1501) * select(1f, 0.85f, (_e1503 > 0.4f))), vec3(_e1488)), mix(vec3<f32>(0.32f, 0.33f, 0.36f), vec3<f32>(1f, 0.78f, 0.32f), vec3(clamp((((_e1525 + _e1527) + (0.25f * _e1530)) + (max(-(_e1535), 0f) * 0.6f)), 0f, 1f))), vec3((((_e1475 * _e1515) * _e1522) * 0.9f))) + (((vec3<f32>(0.5f, 0.3f, 0.08f) * (_e1525 + (0.6f * _e1527))) * exp((_e1549 * -0.35f))) * 0.7f));
continue;
} else {
break;
}
continuing {
let _e1557 = phi_6754_;
phi_6717_ = _e1557;
phi_6716_ = (_e1413 + 1i);
}
}
let _e1560 = local_11;
return _e1560;
}
fn scLand_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_309: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: vec2<f32>;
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
var phi_6640_: f32;
var phi_6642_: f32;
var phi_6641_: i32;
var phi_6643_: f32;
var phi_6645_: vec2<f32>;
var phi_6646_: vec2<f32>;
var phi_6647_: vec2<f32>;
var local_15: f32;
var local_16: f32;
let _e557 = (*q_7);
param_309 = _e557;
let _e558 = scHill_f((&param_309));
let _e560 = given.uVar;
if (_e560 > 0.5f) {
let _e562 = (*q_7);
let _e564 = length((_e562 - vec2<f32>(0.62f, 0.05f)));
let _e566 = (*q_7)[1u];
let _e570 = (*q_7)[0u];
let _e572 = atan2((_e566 + -0.0499f), (_e570 - 0.62f));
param_310 = 0.05f;
param_311 = 0.3f;
param_312 = _e564;
let _e580 = scS_f((&param_310), (&param_311), (&param_312));
let _e585 = (*q_7)[0u];
let _e587 = (*q_7)[1u];
param_313 = 0.2f;
param_314 = 0.8f;
param_315 = _e564;
let _e592 = scS_f((&param_313), (&param_314), (&param_315));
let _e596 = scHigh;
param_316 = (_e558 + ((((0.012f * sin(((_e572 * 13f) + (3f * sin((_e564 * 9f)))))) * _e580) * exp(-(_e564))) + ((0.02f * sin(((_e585 * 7f) + (3f * _e587)))) * _e592)));
param_317 = ((0.56f + ((14f * _e564) * _e564)) + (0.02f * sin((_e572 * 3f))));
param_318 = 0.03f;
let _e604 = smin_f((&param_316), (&param_317), (&param_318));
return (_e596 * _e604);
}
let _e606 = (*q_7);
param_319 = _e606;
let _e607 = scRiver_f((&param_319));
let _e608 = scHigh;
let _e611 = (*q_7)[0u];
let _e617 = (*q_7)[1u];
let _e619 = (*q_7)[0u];
let _e624 = (*q_7)[1u];
let _e627 = ((_e558 * _e608) + (((0.02f * sin(((_e611 * 5.1f) + 1.3f))) * sin(((_e617 * 4.3f) + (_e619 * 1.7f)))) + (0.04f * _e624)));
let _e628 = scHigh;
let _e630 = max((_e628 - 1f), 0f);
phi_6640_ = _e627;
if (_e630 > 0f) {
let _e633 = (*q_7)[0u];
let _e635 = (*q_7)[1u];
let _e642 = (*q_7)[1u];
let _e644 = (*q_7)[0u];
param_320 = 0.1f;
param_321 = 0.5f;
param_322 = abs(_e607);
let _e654 = scS_f((&param_320), (&param_321), (&param_322));
phi_6640_ = (_e627 + (((_e630 * 0.16f) * (0.5f - abs(((sin(((_e633 * 6.3f) + (1.6f * sin((_e635 * 5f))))) * 0.5f) + (sin(((_e642 * 8f) - (_e644 * 3f))) * 0.35f))))) * _e654));
}
let _e658 = phi_6640_;
let _e661 = given.uOwn[6i];
let _e663 = max(-(_e661), 0f);
if (_e663 > 0f) {
let _e665 = (*q_7)[0u];
let _e667 = (*q_7)[1u];
let _e670 = (*q_7)[1u];
let _e676 = (*q_7)[0u];
let _e678 = (*q_7)[1u];
let _e685 = fract((((((_e665 * 3.1f) + (_e667 * 1.4f)) + (0.5f * sin(((_e670 * 3f) + 1f)))) + (0.25f * sin(((_e676 * 7f) - (_e678 * 5f))))) * 0.8f));
param_323 = 1f;
param_324 = 0.82f;
param_325 = _e685;
let _e687 = scS_f((&param_323), (&param_324), (&param_325));
phi_6642_ = (_e658 + (_e663 * (((0.075f * _e685) * _e687) - 0.02f)));
phi_6641_ = 0i;
loop {
let _e693 = phi_6642_;
let _e695 = phi_6641_;
local_15 = _e693;
if (_e695 < 5i) {
let _e698 = (_e695 == 0i);
if _e698 {
phi_6643_ = 0.3f;
} else {
phi_6643_ = (0.1f + (0.09f * fract((f32(_e695) * 0.618f))));
}
let _e704 = phi_6643_;
let _e705 = (*q_7);
if _e698 {
phi_6647_ = vec2<f32>(0.46f, 0.62f);
} else {
if (_e695 == 1i) {
phi_6646_ = vec2<f32>(1.02f, 0.25f);
} else {
if (_e695 == 2i) {
phi_6645_ = vec2<f32>(0.2f, 1.05f);
} else {
phi_6645_ = select(vec2<f32>(0.14f, 0.25f), vec2<f32>(0.95f, 0.78f), vec2((_e695 == 3i)));
}
let _e712 = phi_6645_;
phi_6646_ = _e712;
}
let _e714 = phi_6646_;
phi_6647_ = _e714;
}
let _e716 = phi_6647_;
let _e719 = (length((_e705 - _e716)) / _e704);
param_326 = ((_e719 - 1f) * 4f);
let _e723 = scSq_f((&param_326));
param_327 = 1f;
param_328 = 0.2f;
param_329 = _e719;
let _e727 = scS_f((&param_327), (&param_328), (&param_329));
local_16 = (_e693 + ((_e663 * _e704) * ((0.22f * exp(-(_e723))) - (0.42f * _e727))));
continue;
} else {
break;
}
continuing {
let _e760 = local_16;
phi_6642_ = _e760;
phi_6641_ = (_e695 + 1i);
}
}
let _e745 = local_15;
return (_e745 - ((1f - _e663) * ((0.05f / (1f + ((45f * _e607) * _e607))) + (0.02f / (1f + ((2600f * _e607) * _e607))))));
}
return (_e658 - ((0.05f / (1f + ((45f * _e607) * _e607))) + (0.02f / (1f + ((2600f * _e607) * _e607)))));
}
fn scTopColour_f(P_3: ptr<function, vec3<f32>>, px_2: ptr<function, f32>) -> vec3<f32> {
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var s_1: vec3<f32>;
var param_333: vec2<f32>;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: vec3<f32>;
var param_338: vec3<f32>;
var param_339: f32;
var param_340: f32;
var param_341: vec3<f32>;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: vec2<f32>;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var phi_6771_: f32;
var phi_6770_: i32;
var local_17: f32;
var local_18: f32;
var phi_6772_: vec3<f32>;
var phi_6773_: vec3<f32>;
var phi_6774_: vec3<f32>;
var local_19: f32;
let _e565 = (*P_3);
param_330 = _e565.xz;
let _e567 = scLand_f((&param_330));
let _e568 = scWat;
let _e570 = (*P_3);
param_331 = (_e570.xz + vec2<f32>(0.006f, 0f));
let _e573 = scLand_f((&param_331));
let _e575 = (*P_3);
param_332 = (_e575.xz + vec2<f32>(0f, 0.006f));
let _e578 = scLand_f((&param_332));
let _e581 = normalize(vec3<f32>((_e567 - _e573), 0.006f, (_e567 - _e578)));
phi_6771_ = 1f;
phi_6770_ = 1i;
loop {
let _e583 = phi_6771_;
let _e585 = phi_6770_;
local_17 = _e583;
local_18 = _e583;
if (_e585 < 4i) {
let _e591 = (*P_3)[0u];
let _e593 = (*P_3)[2u];
let _e595 = scL;
let _e597 = (vec3<f32>(_e591, max(_e567, _e568), _e593) + (_e595 * (0.07f * f32((_e585 * _e585)))));
s_1 = _e597;
let _e599 = s_1[1u];
param_333 = _e597.xz;
let _e601 = scLand_f((&param_333));
param_334 = -0.03f;
param_335 = 0.03f;
param_336 = (_e599 - _e601);
let _e603 = scS_f((&param_334), (&param_335), (&param_336));
local_19 = min(_e583, _e603);
continue;
} else {
break;
}
continuing {
let _e713 = local_19;
phi_6771_ = _e713;
phi_6770_ = (_e585 + 1i);
}
}
(*P_3)[1u] = _e567;
let _e608 = given.uVar;
let _e609 = (_e608 < 0.5f);
if _e609 {
let _e610 = (*P_3);
param_337 = _e610;
param_338 = _e581;
let _e611 = (*px_2);
param_339 = _e611;
let _e613 = local_17;
param_340 = _e613;
let _e614 = scFields_f((&param_337), (&param_338), (&param_339), (&param_340));
phi_6772_ = _e614;
} else {
let _e615 = (*P_3);
param_341 = _e615;
param_342 = _e581;
let _e617 = local_18;
param_343 = _e617;
let _e618 = scScree_f((&param_341), (&param_342), (&param_343));
phi_6772_ = _e618;
}
let _e620 = phi_6772_;
let _e623 = given.uOwn[4i];
phi_6773_ = _e620;
if (_e623 < 0f) {
let _e626 = (*P_3)[0u];
let _e628 = (*P_3)[1u];
let _e632 = (*P_3)[2u];
let _e637 = abs(((((_e626 * 0.94f) - (_e628 * 0.34f)) - (_e632 * 0.25f)) - select(1.12f, 0.74f, _e609)));
let _e640 = given.uKind[4i];
let _e644 = given.uHits;
let _e650 = exp((_e637 * -13f));
let _e653 = exp((_e637 * -90f));
phi_6773_ = (_e620 + (((((_e640 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e644) * -(_e623)) * (0.5f * (_e650 + _e653))));
}
let _e660 = phi_6773_;
let _e661 = scWat;
let _e662 = (_e661 - _e567);
phi_6774_ = _e660;
if (_e662 > -0.002f) {
let _e664 = (*P_3);
let _e668 = given.uTime;
param_344 = ((_e664.xz * vec2<f32>(30f, 60f)) + vec2((_e668 * 0.1f)));
let _e672 = noise_f((&param_344));
param_345 = 0f;
param_346 = 0.22f;
param_347 = _e662;
let _e673 = scS_f((&param_345), (&param_346), (&param_347));
let _e679 = scSky;
let _e680 = scSun;
let _e685 = (*P_3)[0u];
param_348 = 0.014f;
param_349 = 0.004f;
param_350 = (_e662 + (0.006f * sin(((_e668 * 0.5f) + (_e685 * 20f)))));
let _e691 = scS_f((&param_348), (&param_349), (&param_350));
let _e697 = given.uKind[3i];
let _e700 = given.uPhrase;
param_351 = 0.6f;
param_352 = 0.85f;
param_353 = _e672;
let _e702 = scS_f((&param_351), (&param_352), (&param_353));
param_354 = -0.002f;
param_355 = 0.003f;
param_356 = _e662;
let _e706 = scS_f((&param_354), (&param_355), (&param_356));
phi_6774_ = mix(_e660, mix(mix(((mix(vec3<f32>(0.58f, 0.75f, 0.76f), vec3<f32>(0.3f, 0.47f, 0.57f), vec3(_e673)) * (0.94f + (0.1f * _e672))) * mix(_e679, _e680, vec3<f32>(0.6f, 0.6f, 0.6f))), vec3<f32>(0.96f, 0.96f, 0.96f), vec3((_e691 * 0.7f))), mix(vec3<f32>(1f, 1f, 1f), _e697, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(((_e700 * 0.4f) * _e702))), vec3(_e706));
}
let _e710 = phi_6774_;
return _e710;
}
fn scTop_f(q_8: ptr<function, vec2<f32>>) -> f32 {
var param_357: vec2<f32>;
let _e537 = (*q_8);
param_357 = _e537;
let _e538 = scLand_f((&param_357));
let _e539 = scWat;
return max(_e538, _e539);
}
fn scSmoke_f(p_5: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var q_9: vec2<f32>;
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var param_360: vec2<f32>;
var param_361: vec2<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
let _e557 = (*p_5);
let _e558 = (*at_1);
q_9 = (_e557 - _e558);
let _e561 = q_9[1u];
let _e562 = (_e561 + 0.01f);
if (_e562 < -0.03f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e569 = ((0.022f + (0.26f * _e562)) + (0.1f * sqrt(max(_e562, 0f))));
let _e571 = (1.9f * _e562);
let _e577 = given.uTime;
let _e584 = q_9[0u];
q_9[0u] = (_e584 - ((_e562 * (0.6f + _e571)) + (0.02f * sin(((_e562 * 11f) - (_e577 * 0.22f))))));
let _e586 = q_9[0u];
let _e591 = vec2<f32>((_e586 * 8f), ((_e562 * 8f) - (_e577 * 0.09f)));
param_358 = ((_e591 * 1.3f) + vec2<f32>(4f, 4f));
let _e594 = noise_f((&param_358));
param_359 = (_e591 + vec2((0.9f * _e594)));
let _e598 = noise_f((&param_359));
param_360 = ((_e591 * 2.6f) + vec2<f32>(2f, 2f));
let _e602 = noise_f((&param_360));
param_361 = ((_e591 * 6f) + vec2<f32>(1f, 1f));
let _e607 = noise_f((&param_361));
let _e610 = q_9[0u];
let _e614 = ((((_e598 * 0.55f) + (_e602 * 0.3f)) + (_e607 * 0.15f)) - 0.5f);
let _e617 = ((1f - (abs(_e610) / _e569)) + min((_e614 * 2.8f), 0.25f));
param_362 = 0f;
param_363 = 0.22f;
param_364 = _e617;
let _e618 = scS_f((&param_362), (&param_363), (&param_364));
param_365 = -0.02f;
param_366 = 0.01f;
param_367 = _e562;
let _e619 = scS_f((&param_365), (&param_366), (&param_367));
param_368 = 0.8f;
param_369 = 0.15f;
param_370 = _e562;
let _e621 = scS_f((&param_368), (&param_369), (&param_370));
param_371 = 0f;
param_372 = 0.1f;
param_373 = _e617;
let _e623 = scS_f((&param_371), (&param_372), (&param_373));
param_374 = 0.35f;
param_375 = 0.1f;
param_376 = _e617;
let _e624 = scS_f((&param_374), (&param_375), (&param_376));
let _e628 = q_9[0u];
let _e637 = given.uOwn[6i];
let _e643 = given.uPhrase;
let _e647 = given.uCue;
let _e650 = given.uKeys;
let _e661 = scPap;
let _e663 = (((mix(vec3<f32>(0.44f, 0.44f, 0.48f), vec3<f32>(0.92f, 0.91f, 0.89f), vec3(clamp(((0.5f + (2.2f * _e614)) - ((0.5f * _e628) / _e569)), 0f, 1f))) + ((mix(vec3<f32>(0.35f, 0.08f, 0.03f), vec3<f32>(0.1f, 0.1f, 0.1f), vec3(max(-(_e637), 0f))) * (((0.15f + (0.6f * _e643)) + _e647) + _e650)) * exp(((-0.01f - _e561) * 16f)))) * (1f - (0.14f * (_e623 * _e624)))) * mix(_e661, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)));
let _e665 = given.uLow;
return vec4<f32>(_e663.x, _e663.y, _e663.z, (((_e618 * _e619) * _e621) * (0.75f + (0.2f * _e665))));
}
fn scPage_f(p_6: ptr<function, vec2<f32>>, o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_377: vec2<f32>;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var phi_6775_: vec3<f32>;
let _e544 = (*p_6);
param_377 = (_e544 * 230f);
let _e546 = noise_f((&param_377));
let _e548 = (*p_6);
param_378 = ((_e548 * 97f) + vec2<f32>(3f, 3f));
let _e551 = noise_f((&param_378));
let _e553 = (_e546 + _e551);
let _e555 = scPap;
let _e559 = (*p_6);
let _e564 = ((_e555 * (0.97f + (_e553 * 0.0225f))) * (1.01f - (0.05f * length((_e559 - vec2<f32>(-0.3f, 0.25f))))));
let _e566 = given.uSpace;
let _e568 = (0.26f + (0.2f * _e566));
let _e569 = scBase;
let _e572 = (*o)[1u];
let _e575 = (*d)[1u];
let _e578 = (*o);
let _e579 = (*d);
let _e583 = scL;
let _e586 = scL[1u];
let _e591 = ((_e578 + (_e579 * (((_e569 - _e568) - _e572) / min(_e575, -0.05f)))).xz + (((_e583.xz / vec2(_e586)) * _e568) * 0.55f));
let _e592 = scNR;
let _e595 = scNL;
let _e599 = scAB;
let _e606 = given.uVar;
if (_e606 > 0.5f) {
phi_6775_ = _e564;
} else {
param_379 = (0.34f + (0.15f * _e566));
param_380 = -0.3f;
param_381 = max(max(-(dot(_e591, _e592)), -(dot(_e591, _e595))), ((length((_e591 / _e599)) - 1f) * 1.2f));
let _e610 = scS_f((&param_379), (&param_380), (&param_381));
param_382 = _e610;
let _e611 = scSq_f((&param_382));
phi_6775_ = (_e564 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.58f, 0.62f), vec3((0.85f * _e611))));
}
let _e617 = phi_6775_;
return _e617;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var look: vec3<f32>;
var o_1: vec3<f32>;
var d_1: vec3<f32>;
var param_389: vec2<f32>;
var param_390: vec2<f32>;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var s_2: vec4<f32>;
var param_393: vec2<f32>;
var param_394: vec2<f32>;
var P_4: vec3<f32>;
var param_395: vec2<f32>;
var q_10: vec3<f32>;
var param_396: vec2<f32>;
var param_397: vec3<f32>;
var param_398: f32;
var param_399: vec3<f32>;
var param_400: f32;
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
var F: vec3<f32>;
var param_413: vec2<f32>;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: f32;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var phi_6776_: f32;
var phi_6777_: f32;
var phi_6778_: f32;
var phi_6779_: f32;
var phi_6780_: f32;
var phi_6781_: f32;
var phi_6783_: vec3<f32>;
var phi_6782_: vec3<f32>;
var phi_6784_: i32;
var phi_6822_: vec3<f32>;
var phi_6785_: f32;
var phi_6786_: f32;
var phi_5596_: bool;
var phi_6789_: f32;
var phi_6788_: f32;
var phi_6787_: i32;
var phi_6812_: f32;
var phi_6794_: f32;
var phi_6793_: f32;
var phi_6796_: f32;
var phi_6813_: f32;
var phi_6804_: f32;
var phi_6811_: f32;
var phi_6802_: f32;
var phi_6798_: bool;
var phi_6795_: f32;
var phi_6797_: bool;
var phi_6805_: f32;
var phi_6826_: vec3<f32>;
var phi_6825_: vec3<f32>;
var phi_6830_: vec3<f32>;
var phi_6829_: vec3<f32>;
var phi_6828_: vec3<f32>;
var phi_5919_: bool;
var phi_6832_: vec3<f32>;
var phi_6831_: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
let _e596 = given.uVar;
let _e597 = (_e596 > 0.5f);
let _e600 = given.uRes[0u];
let _e603 = given.uRes[1u];
let _e607 = given.uOwn[4i];
let _e610 = given.uOwn[1i];
let _e613 = given.uOwn[3i];
let _e616 = given.uOwn[5i];
let _e617 = select(0.75f, 0.3f, _e597);
param_383 = 1.3f;
param_384 = 0.5f;
param_385 = (_e600 / _e603);
let _e618 = scS_f((&param_383), (&param_384), (&param_385));
let _e620 = (1f + (_e617 * _e618));
let _e621 = (*p_7);
let _e622 = (*p_7);
(*p_7) = (_e622 * _e620);
let _e625 = given.uCue;
let _e630 = given.uHits;
let _e635 = max(-(_e610), 0f);
let _e637 = (2f * _e635);
let _e645 = vec3(max(_e610, 0f));
scPap = mix(mix(mix(vec3<f32>(0.955f, 0.925f, 0.855f), vec3<f32>(0.46f, 0.54f, 0.64f), vec3(clamp(_e637, 0f, 1f))), vec3<f32>(0.085f, 0.105f, 0.165f), vec3(clamp((_e637 - 1f), 0f, 1f))), vec3<f32>(0.88f, 0.55f, 0.4f), _e645);
let _e647 = vec3(_e635);
scSun = mix(mix(vec3<f32>(1.06f, 1.02f, 0.94f), vec3<f32>(0.72f, 0.82f, 1.04f), _e647), vec3<f32>(1.15f, 0.84f, 0.58f), _e645);
scSky = mix(mix(vec3<f32>(0.86f, 0.9f, 0.97f), vec3<f32>(0.4f, 0.47f, 0.68f), _e647), vec3<f32>(0.7f, 0.62f, 0.78f), _e645);
let _e654 = given.uOwn[0i];
let _e661 = scPap;
scPap = (_e661 * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.98f, 0.91f, 0.74f), vec3<f32>(0.93f, 0.985f, 1.08f), vec3((_e654 < 0f))), vec3(abs(_e654))));
if _e597 {
phi_6776_ = 0f;
} else {
let _e667 = given.uOwn[7i];
phi_6776_ = select(0.7f, 0.42f, (_e667 < 0f));
}
let _e671 = phi_6776_;
let _e674 = given.uOwn[7i];
let _e676 = ((select(0.09f, 0.04f, _e597) * ((4f * _e625) * (1f - _e625))) + (_e671 * _e674));
if _e597 {
phi_6777_ = (select(1.3f, 0.5f, (_e674 < 0f)) * _e674);
} else {
phi_6777_ = 0f;
}
let _e681 = phi_6777_;
let _e682 = (_e676 + _e681);
let _e683 = cos(_e676);
let _e684 = sin(_e676);
scER = vec2<f32>(_e683, -(_e684));
scNR = vec2<f32>(_e684, _e683);
scNL = vec2<f32>(cos(_e682), sin(_e682));
let _e694 = max(_e616, 0f);
scAB = (select(vec2<f32>(1.62f, 1.36f), vec2<f32>(3.3f, 1.5f), vec2(_e597)) * (1f - (select(0.4f, 0.52f, _e597) * _e694)));
if _e597 {
phi_6778_ = ((-1.5f + (0.85f * max(-(_e616), 0f))) + (0.4f * _e694));
} else {
phi_6778_ = (-0.52f - (0.32f * _e616));
}
let _e707 = phi_6778_;
scBase = _e707;
if _e597 {
phi_6779_ = 0.25f;
} else {
phi_6779_ = select(0.3f, 0.65f, (_e613 < 0f));
}
let _e711 = phi_6779_;
scHigh = (1f - (_e711 * _e613));
if (_e613 > 0f) {
param_386 = 0f;
param_387 = 1f;
param_388 = _e613;
let _e716 = scS_f((&param_386), (&param_387), (&param_388));
phi_6780_ = mix(-0.3f, select(0.085f, 0.12f, _e597), _e716);
} else {
phi_6780_ = -9f;
}
let _e719 = phi_6780_;
scWat = _e719;
scSlip = (select(0.085f, 0.07f, _e597) + (0.05f * ((4f * _e630) * (1f - _e630))));
let _e725 = given.uTravel;
let _e729 = (select(0.56f, 0.42f, _e597) + (0.06f * sin((_e725 * 0.021f))));
let _e734 = (select(0.47f, 0.36f, _e597) - (select(0.24f, 0.55f, (_e607 < 0f)) * _e607));
scFw = vec2<f32>(sin(_e729), cos(_e729));
let _e739 = scFw[1u];
let _e741 = scFw[0u];
scRt = vec2<f32>(_e739, -(_e741));
scPit = sin(_e734);
let _e745 = cos(_e734);
let _e746 = scFw[0u];
let _e748 = scPit;
let _e750 = scFw[1u];
let _e752 = vec3<f32>((_e746 * _e745), -(_e748), (_e750 * _e745));
let _e754 = scRt[0u];
let _e756 = scRt[1u];
let _e757 = vec3<f32>(_e754, 0f, _e756);
let _e758 = scFw[0u];
let _e759 = scPit;
let _e761 = scFw[1u];
let _e762 = scPit;
let _e764 = vec3<f32>((_e758 * _e759), _e745, (_e761 * _e762));
let _e765 = scFw[0u];
let _e766 = scFw[1u];
let _e767 = vec3<f32>(_e765, 0f, _e766);
look = ((_e757 * select(0.33f, 0.78f, _e597)) + (_e767 * select(0.62f, 0.3f, _e597)));
if _e597 {
phi_6781_ = (0.16f + (0.02f * _e694));
} else {
phi_6781_ = (-0.07f - (0.26f * _e694));
}
let _e778 = phi_6781_;
look[1u] = _e778;
if (_e674 != 0f) {
if !(_e597) {
if (_e674 > 0f) {
phi_6783_ = ((_e757 * 0.1f) - (_e767 * 0.06f));
} else {
phi_6783_ = ((-(_e757) * 0.12f) + (_e767 * 0.16f));
}
let _e791 = phi_6783_;
let _e794 = look;
look = (_e794 + (_e791 * abs(_e674)));
} else {
if (_e674 > 0f) {
phi_6782_ = (-(_e757) * 0.12f);
} else {
phi_6782_ = vec3<f32>();
}
let _e800 = phi_6782_;
let _e803 = look;
look = (_e803 + (_e800 * abs(_e674)));
}
}
let _e817 = look[1u];
look[1u] = (_e817 - (select(0.26f, 0.13f, _e597) * _e694));
let _e819 = look;
let _e821 = (_e819 - (_e752 * (((select(3.75f, 3.9f, _e597) + (_e617 * max(_e674, 0f))) - (0.5f * min(_e613, 0f))) - (0.7f * min(_e607, 0f)))));
o_1 = _e821;
let _e823 = (*p_7)[0u];
let _e826 = (*p_7)[1u];
let _e831 = normalize((_e752 + (((_e757 * _e823) + (_e764 * _e826)) * 0.42f)));
d_1 = _e831;
scPx = ((0.42f / _e603) * _e620);
scL = normalize(((vec3<f32>(0f, 0.62f, 0f) - (_e757 * 0.8f)) - (_e767 * 0.12f)));
scFallX = 0.5f;
phi_6784_ = 0i;
loop {
let _e840 = phi_6784_;
if (_e840 < 3i) {
let _e842 = scER;
let _e843 = scFallX;
param_389 = (_e842 * _e843);
let _e845 = scRiver_f((&param_389));
let _e847 = scFallX;
scFallX = (_e847 - (_e845 * 1.1f));
continue;
} else {
break;
}
continuing {
phi_6784_ = (_e840 + 1i);
}
}
param_390 = _e621;
param_391 = _e821;
param_392 = _e831;
let _e850 = scPage_f((&param_390), (&param_391), (&param_392));
phi_6822_ = _e850;
if _e597 {
let _e851 = scHigh;
let _e854 = (vec3<f32>(0.62f, (0.58f * _e851), 0.08f) - _e821);
let _e863 = (*p_7);
param_393 = _e863;
param_394 = (vec2<f32>(dot(_e854, _e757), dot(_e854, _e764)) / vec2((max(dot(_e854, _e752), 0.1f) * 0.42f)));
let _e864 = scSmoke_f((&param_393), (&param_394));
s_2 = _e864;
let _e867 = s_2[3u];
phi_6822_ = mix(_e850, _e864.xyz, vec3(_e867));
}
let _e871 = phi_6822_;
let _e872 = _e821.xz;
let _e873 = scAB;
let _e874 = (_e872 / _e873);
let _e875 = _e831.xz;
let _e876 = scAB;
let _e877 = (_e875 / _e876);
let _e879 = max(dot(_e877, _e877), 0.00001f);
let _e880 = dot(_e874, _e877);
let _e885 = ((_e880 * _e880) - (_e879 * (dot(_e874, _e874) - 1f)));
let _e886 = scNR;
let _e889 = scNR;
let _e892 = (-(dot(_e872, _e886)) / max(dot(_e875, _e889), 0.001f));
let _e893 = scNL;
let _e896 = scNL;
let _e899 = (-(dot(_e872, _e893)) / max(dot(_e875, _e896), 0.001f));
let _e900 = max(_e892, _e899);
if (_e885 > 0f) {
phi_6785_ = ((-(_e880) + sqrt(_e885)) / _e879);
} else {
phi_6785_ = -1f;
}
let _e907 = phi_6785_;
phi_6828_ = _e871;
if (_e907 > _e900) {
let _e909 = (_e892 > _e899);
let _e911 = (_e821 + (_e831 * _e900));
P_4 = _e911;
let _e912 = scPx;
let _e913 = (_e900 * _e912);
let _e914 = _e911.xz;
param_395 = _e914;
let _e915 = scLand_f((&param_395));
let _e916 = scWat;
if _e909 {
let _e918 = scER;
phi_6786_ = dot(_e914, _e918);
} else {
phi_6786_ = -(length(_e914));
}
let _e923 = phi_6786_;
let _e925 = P_4[1u];
let _e930 = clamp((0.5f + ((max(_e915, _e916) - _e925) / (_e913 * 0.8f))), 0f, 1f);
let _e931 = (_e930 < 1f);
phi_5596_ = _e931;
if _e931 {
let _e932 = P_4[1u];
let _e933 = scBase;
phi_5596_ = (_e932 > _e933);
}
let _e936 = phi_5596_;
phi_6825_ = _e871;
if _e936 {
let _e938 = scHigh;
let _e942 = o_1[1u];
let _e945 = d_1[1u];
let _e948 = max(_e900, ((((select(0.46f, 0.8f, _e597) * _e938) + 0.12f) - _e942) / min(_e945, -0.02f)));
let _e949 = d_1[1u];
phi_6789_ = 1000f;
phi_6788_ = _e948;
phi_6787_ = 0i;
phi_6812_ = _e948;
phi_6794_ = 1f;
phi_6793_ = 0f;
loop {
let _e956 = phi_6789_;
let _e958 = phi_6788_;
let _e960 = phi_6787_;
let _e962 = phi_6812_;
let _e964 = phi_6794_;
let _e966 = phi_6793_;
phi_6811_ = _e962;
phi_6802_ = _e956;
phi_6798_ = false;
phi_6795_ = _e958;
if (_e960 < 30i) {
let _e969 = (_e821 + (_e831 * _e958));
q_10 = _e969;
let _e971 = q_10[1u];
param_396 = _e969.xz;
let _e973 = scTop_f((&param_396));
let _e974 = (_e971 - _e973);
let _e975 = scPx;
local_23 = _e974;
if (_e974 < ((_e958 * _e975) * 0.4f)) {
phi_6796_ = _e958;
if (_e974 < 0f) {
phi_6796_ = (_e958 + ((_e966 * _e974) / max((_e964 - _e974), 0.0001f)));
}
let _e986 = phi_6796_;
phi_6811_ = _e962;
phi_6802_ = _e956;
phi_6798_ = true;
phi_6795_ = _e986;
break;
}
let _e987 = (_e974 / _e958);
phi_6813_ = _e962;
phi_6804_ = _e956;
if (_e987 < _e956) {
phi_6813_ = _e958;
phi_6804_ = _e987;
}
let _e990 = phi_6813_;
let _e992 = phi_6804_;
local_20 = _e992;
local_22 = _e990;
if (_e958 >= _e907) {
phi_6811_ = _e990;
phi_6802_ = _e992;
phi_6798_ = false;
phi_6795_ = _e958;
break;
}
let _e997 = min(max((_e974 * (1f / (-(_e949) + (0.8f * length(_e875))))), 0.004f), (_e907 - _e958));
local_21 = (_e958 + _e997);
local_24 = _e997;
continue;
} else {
break;
}
continuing {
let _e1208 = local_20;
phi_6789_ = _e1208;
let _e1211 = local_21;
phi_6788_ = _e1211;
phi_6787_ = (_e960 + 1i);
let _e1215 = local_22;
phi_6812_ = _e1215;
let _e1218 = local_23;
phi_6794_ = _e1218;
let _e1221 = local_24;
phi_6793_ = _e1221;
}
}
let _e1001 = phi_6811_;
let _e1003 = phi_6802_;
let _e1005 = phi_6798_;
let _e1007 = phi_6795_;
phi_6797_ = _e1005;
if (_e1007 < (_e907 - 0.01f)) {
phi_6797_ = true;
}
let _e1011 = phi_6797_;
if _e1011 {
phi_6805_ = 1f;
} else {
let _e1012 = scPx;
phi_6805_ = clamp((1f - ((_e1003 / _e1012) * 1.2f)), 0f, 1f);
}
let _e1018 = phi_6805_;
phi_6826_ = _e871;
if (_e1018 > 0.02f) {
let _e1023 = scPx;
param_397 = (_e821 + (_e831 * select(_e1001, _e1007, _e1011)));
param_398 = (_e1007 * _e1023);
let _e1025 = scTopColour_f((&param_397), (&param_398));
phi_6826_ = mix(_e871, _e1025, vec3(_e1018));
}
let _e1029 = phi_6826_;
phi_6825_ = _e1029;
}
let _e1031 = phi_6825_;
phi_6829_ = _e1031;
if (_e930 > 0f) {
let _e1034 = (_e913 * 2.5f);
let _e1036 = P_4[1u];
let _e1037 = scBase;
let _e1043 = (clamp((0.5f + ((_e1036 - _e1037) / _e913)), 0f, 1f) * clamp(((_e907 - _e900) / _e1034), 0f, 1f));
phi_6830_ = _e1031;
if (_e1043 > 0f) {
let _e1046 = scNR;
let _e1047 = scNL;
param_399 = _e911;
param_400 = _e923;
param_401 = (_e913 / max(abs(dot(_e875, select(_e1047, _e1046, vec2(_e909)))), 0.2f));
param_402 = select(0.97f, 0.3f, _e909);
param_403 = _e915;
let _e1054 = scFace_f((&param_399), (&param_400), (&param_401), (&param_402), (&param_403));
let _e1055 = P_4[1u];
let _e1056 = scBase;
param_404 = 0.1f;
param_405 = 0f;
param_406 = (_e1055 - _e1056);
let _e1058 = scS_f((&param_404), (&param_405), (&param_406));
let _e1061 = P_4[1u];
let _e1062 = scBase;
param_407 = _e1034;
param_408 = 0f;
param_409 = (_e1061 - _e1062);
let _e1064 = scS_f((&param_407), (&param_408), (&param_409));
param_410 = (_e913 * 1.6f);
param_411 = 0f;
param_412 = abs(_e923);
let _e1070 = scS_f((&param_410), (&param_411), (&param_412));
phi_6830_ = mix(_e1031, mix((_e1054 * ((1f - (0.2f * _e1058)) - (0.3f * _e1064))), vec3<f32>(0.2f, 0.16f, 0.15f), vec3((0.55f * _e1070))), vec3((_e930 * _e1043)));
}
let _e1078 = phi_6830_;
phi_6829_ = _e1078;
}
let _e1080 = phi_6829_;
phi_6828_ = _e1080;
}
let _e1082 = phi_6828_;
phi_6831_ = _e1082;
if !(_e597) {
let _e1085 = (_e821 + (_e831 * _e892));
F = _e1085;
let _e1087 = scER;
let _e1089 = scPx;
let _e1090 = (_e892 * _e1089);
let _e1091 = scER;
let _e1092 = scFallX;
param_413 = (_e1091 * _e1092);
let _e1094 = scTop_f((&param_413));
let _e1096 = F[1u];
let _e1097 = (_e1094 - _e1096);
let _e1098 = scFallX;
let _e1100 = F[1u];
let _e1103 = given.uTime;
let _e1111 = ((dot(_e1085.xz, _e1087) - _e1098) + ((0.004f * sin(((_e1100 * 24f) + (_e1103 * 0.8f)))) * clamp((_e1097 * 2f), 0f, 1f)));
let _e1112 = scBase;
let _e1114 = (-(_e1112) + _e1094);
let _e1115 = (_e1114 + 0.16f);
let _e1118 = ((_e1097 > 0f) && (_e1097 < _e1115));
phi_5919_ = _e1118;
if _e1118 {
phi_5919_ = (abs(_e1111) < 0.1f);
}
let _e1122 = phi_5919_;
phi_6832_ = _e1082;
if _e1122 {
param_414 = 0.3f;
param_415 = 0f;
param_416 = _e1097;
let _e1123 = scS_f((&param_414), (&param_415), (&param_416));
let _e1125 = (0.013f + (0.006f * _e1123));
let _e1127 = F[1u];
let _e1137 = F[1u];
let _e1141 = fract(((_e1137 * 1.4f) + (_e1103 * 0.3f)));
param_417 = 0f;
param_418 = 0.4f;
param_419 = _e1141;
let _e1142 = scS_f((&param_417), (&param_418), (&param_419));
param_420 = 1f;
param_421 = 0.5f;
param_422 = _e1141;
let _e1143 = scS_f((&param_420), (&param_421), (&param_422));
param_423 = (_e1125 + _e1090);
param_424 = (_e1125 - _e1090);
param_425 = abs(_e1111);
let _e1148 = scS_f((&param_423), (&param_424), (&param_425));
param_426 = _e1115;
param_427 = (_e1114 + -0.14000002f);
param_428 = _e1097;
let _e1151 = scS_f((&param_426), (&param_427), (&param_428));
param_429 = 0.03f;
param_430 = 0f;
param_431 = abs((_e1111 - 0.022f));
let _e1155 = scS_f((&param_429), (&param_430), (&param_431));
let _e1156 = scBase;
let _e1157 = F[1u];
param_432 = 0f;
param_433 = 0.05f;
param_434 = _e1097;
let _e1160 = scS_f((&param_432), (&param_433), (&param_434));
let _e1164 = given.uOwn[6i];
let _e1167 = (1f - max(-(_e1164), 0f));
let _e1174 = given.uPhrase;
let _e1180 = scSun;
phi_6832_ = mix((_e1082 * (1f - ((0.25f * ((_e1155 * step(_e1156, _e1157)) * _e1160)) * _e1167))), (mix(vec3<f32>(0.84f, 0.91f, 0.93f), vec3<f32>(1f, 1f, 1f), vec3(clamp(((_e1174 * (_e1142 * _e1143)) * 1.4f), 0f, 1f))) * mix(vec3<f32>(1f, 1f, 1f), _e1180, vec3<f32>(0.8f, 0.8f, 0.8f))), vec3(((((_e1148 * (0.78f + (0.22f * sin(((_e1111 * 420f) + (3f * sin(((_e1127 * 13f) + (_e1103 * 1.7f))))))))) * _e1151) * _e1167) * (0.8f + (0.2f * _e1174)))));
}
let _e1189 = phi_6832_;
phi_6831_ = _e1189;
}
let _e1191 = phi_6831_;
return clamp(_e1191, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_435: f32;
var phi_6833_: f32;
let _e539 = given.uStand[0u];
param_435 = _e539;
let _e540 = rot_f((&param_435));
let _e541 = (*p_8);
(*p_8) = (_e540 * _e541);
let _e545 = given.uBend[0u];
if (_e545 > 1.5f) {
let _e547 = (6.2831855f / _e545);
let _e548 = (*p_8);
let _e549 = length(_e548);
if (_e549 > 0.00001f) {
let _e552 = (*p_8)[1u];
let _e554 = (*p_8)[0u];
phi_6833_ = atan2(_e552, _e554);
} else {
phi_6833_ = 0f;
}
let _e557 = phi_6833_;
let _e564 = abs(((_e557 - (floor((_e557 / _e547)) * _e547)) - (3.1415927f / _e545)));
(*p_8) = (vec2<f32>(cos(_e564), sin(_e564)) * _e549);
}
let _e571 = given.uBend[1u];
let _e573 = (*p_8);
let _e574 = (*p_8);
let _e579 = (*p_8);
(*p_8) = (_e579 * max(0.2f, (1f + ((0.55f * _e571) * dot(_e573, _e574)))));
let _e583 = given.uBend[2u];
let _e586 = (*p_8)[1u];
let _e589 = given.uTime;
let _e593 = (*p_8)[1u];
let _e601 = (*p_8)[0u];
let _e606 = (*p_8)[0u];
let _e615 = (*p_8);
(*p_8) = (_e615 + (vec2<f32>((sin(((_e586 * 9f) + (_e589 * 0.53f))) + (0.6f * sin(((_e593 * 21f) - (_e589 * 0.71f))))), (sin(((_e601 * 8f) - (_e589 * 0.47f))) + (0.6f * sin(((_e606 * 19f) + (_e589 * 0.67f)))))) * (0.02f * _e583)));
let _e617 = (*p_8);
let _e620 = given.uStand[3u];
let _e624 = given.uStand;
return ((_e617 / vec2(_e620)) + _e624.yz);
}
fn main_1() {
var param_436: vec2<f32>;
var param_437: vec2<f32>;
var param_438: vec3<f32>;
var param_439: vec2<f32>;
var param_440: vec3<f32>;
var param_441: f32;
var param_442: vec3<f32>;
var param_443: vec2<f32>;
var phi_6638_: vec2<f32>;
var phi_6639_: vec3<f32>;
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
phi_6638_ = _e567;
if _e570 {
param_436 = _e567;
let _e571 = worldStand_f((&param_436));
phi_6638_ = _e571;
}
let _e573 = phi_6638_;
param_437 = _e573;
let _e574 = render_f((&param_437));
let _e575 = max(_e574, vec3<f32>(0f, 0f, 0f));
phi_6639_ = _e575;
if _e570 {
param_438 = _e575;
param_439 = _e562;
let _e576 = worldColour_f((&param_438), (&param_439));
phi_6639_ = _e576;
}
let _e578 = phi_6639_;
param_440 = _e578;
let _e580 = given.uHue;
param_441 = _e580;
let _e581 = hueShift_f((&param_440), (&param_441));
param_442 = _e581;
let _e582 = grade_f((&param_442));
let _e584 = given.uTime;
param_443 = (_e556 + vec2((fract(_e584) * 91.7f)));
let _e589 = hash21_f((&param_443));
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
