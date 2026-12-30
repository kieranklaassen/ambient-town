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
var<private> bcPx: f32;
var<private> bcTop: vec3<f32>;
var<private> bcLoss: vec3<f32>;
var<private> bcDeep: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e528 = (*p);
(*p) = fract((_e528 * vec2<f32>(105.354f, 406.228f)));
let _e531 = (*p);
let _e532 = (*p);
let _e535 = (*p);
(*p) = (_e535 + vec2(dot(_e531, (_e532 + vec2<f32>(47.04f, 47.04f)))));
let _e539 = (*p)[0u];
let _e541 = (*p)[1u];
return fract((_e539 * _e541));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e528 = (*c);
let _e536 = (*c)[2u];
let _e540 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e528.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e540)) * _e536);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e530 = (*c_1);
let _e535 = (*c_1);
let _e541 = (*c_1)[2u];
let _e543 = (*c_1)[1u];
let _e546 = mix(vec4<f32>(_e530.z, _e530.y, -1f, 0.6666667f), vec4<f32>(_e535.y, _e535.z, 0f, -0.33333334f), vec4(step(_e541, _e543)));
q = _e546;
let _e549 = (*c_1)[0u];
let _e554 = (*c_1)[0u];
let _e559 = q[0u];
let _e560 = (*c_1)[0u];
r = mix(vec4<f32>(_e546.x, _e546.y, _e546.w, _e549), vec4<f32>(_e554, _e546.y, _e546.z, _e546.x), vec4(step(_e559, _e560)));
let _e565 = r[0u];
let _e567 = r[3u];
let _e569 = r[1u];
let _e571 = (_e565 - min(_e567, _e569));
let _e573 = r[2u];
let _e574 = r[3u];
let _e575 = r[1u];
let _e582 = r[0u];
let _e585 = r[0u];
return vec3<f32>(abs((_e573 + ((_e574 - _e575) / ((6f * _e571) + 0.000001f)))), (_e571 / (_e582 + 0.000001f)), _e585);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6549_: bool;
let _e532 = given.uCalm;
let _e533 = (_e532 <= 0f);
phi_6549_ = _e533;
if _e533 {
let _e535 = given.uPull;
phi_6549_ = (_e535 <= 0f);
}
let _e538 = phi_6549_;
if _e538 {
let _e539 = (*c_2);
return _e539;
}
let _e540 = (*c_2);
param = _e540;
let _e541 = gradeToHsv_f((&param));
h = _e541;
let _e543 = given.uArcMid;
let _e545 = given.uArcWide;
let _e547 = h[0u];
let _e555 = h[1u];
let _e558 = h[2u];
param_1 = vec3<f32>(fract((_e543 + (_e545 * sin((6.2831855f * (_e547 - 0.32f)))))), (_e555 * 0.9f), _e558);
let _e560 = gradeToRgb_f((&param_1));
let _e561 = (*c_2);
let _e563 = given.uPull;
(*c_2) = mix(_e561, _e560, vec3(_e563));
let _e566 = (*c_2);
let _e568 = (*c_2);
(*c_2) = mix(_e568, vec3(dot(_e566, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e532));
let _e572 = min(_e532, 0.5f);
let _e573 = (*c_2);
return ((_e573 * (1f - (0.2f * _e572))) + vec3((0.024f * _e572)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e529 = (*turn);
let _e530 = (_e529 * 6.2831855f);
let _e531 = cos(_e530);
let _e532 = (*c_3);
let _e534 = (*c_3);
let _e539 = (*c_3);
return (((_e532 * _e531) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e534) * sin(_e530))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e539)) * (1f - _e531)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e528 = (*c_4);
return dot(_e528, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6867_: f32;
var phi_6868_: vec3<f32>;
var phi_6869_: f32;
let _e532 = (*c_5);
let _e536 = given.uTouch[0u];
(*c_5) = (min(_e532, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e536)));
let _e540 = (*c_5);
let _e543 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e540, vec3((1f + (select(1.1f, 0.7f, (_e543 < 0f)) * _e543)))), vec3<f32>(0f, 0f, 0f));
let _e551 = (*c_5);
param_2 = _e551;
let _e552 = worldLight_f((&param_2));
let _e555 = given.uTouch[3u];
phi_6867_ = _e552;
if (_e555 > 0f) {
let _e557 = (*c_5);
(*c_5) = max((_e557 + vec3((_e555 * (1f - (2f * min(_e552, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e565 = (*c_5);
param_3 = _e565;
let _e566 = worldLight_f((&param_3));
phi_6867_ = _e566;
}
let _e568 = phi_6867_;
let _e570 = given.uToned;
if (_e570 > 0f) {
let _e572 = clamp(_e568, 0f, 1f);
if (_e572 < 0.5f) {
let _e576 = given.uTones[0i];
let _e579 = given.uTones[1i];
phi_6868_ = mix(_e576, _e579, vec3(smoothstep(0f, 0.5f, _e572)));
} else {
let _e585 = given.uTones[1i];
let _e588 = given.uTones[2i];
phi_6868_ = mix(_e585, _e588, vec3(smoothstep(0.5f, 1f, _e572)));
}
let _e593 = phi_6868_;
let _e594 = (*c_5);
(*c_5) = mix(_e594, _e593, vec3(_e570));
}
let _e597 = (*c_5);
param_4 = _e597;
let _e598 = worldLight_f((&param_4));
let _e600 = (*c_5);
let _e603 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e598), _e600, vec3((1f + (select(1.2f, 1f, (_e603 < 0f)) * _e603)))), vec3<f32>(0f, 0f, 0f));
let _e613 = given.uMist[3u];
if (_e613 > 0f) {
let _e616 = (*p_1)[1u];
let _e618 = clamp((0.5f + _e616), 0f, 1f);
let _e620 = given.uMistFrom;
if (_e620 < 0f) {
phi_6869_ = mix(1f, (1f - _e618), -(_e620));
} else {
phi_6869_ = mix(1f, _e618, _e620);
}
let _e627 = phi_6869_;
let _e628 = (*c_5);
let _e630 = given.uMist;
(*c_5) = mix(_e628, _e630.xyz, vec3(clamp((_e613 * mix(1f, (1.4f * _e627), abs(_e620))), 0f, 1f)));
}
let _e639 = (*c_5);
let _e641 = given.uEdge;
let _e642 = (*p_1);
return (_e639 * (1f - (_e641 * smoothstep(0.3f, 1.05f, length((_e642 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e528 = (*light);
(*light) = max(_e528, vec3<f32>(0f, 0f, 0f));
let _e530 = (*light);
let _e531 = (*light);
let _e535 = (*light);
(*light) = ((_e530 * (vec3<f32>(1f, 1f, 1f) + (_e531 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e535));
let _e538 = (*light);
return pow(_e538, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bcIn_f(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e529 = (*e);
let _e531 = (*e);
let _e532 = (*d);
return (1f - smoothstep(-(_e529), _e531, _e532));
}
fn bcDot_f(d_1: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
let _e531 = (*r_1);
let _e532 = bcPx;
(*r_1) = max(_e531, (0.7f * _e532));
let _e535 = (*d_1);
let _e536 = (*r_1);
param_5 = (_e535 - _e536);
let _e538 = bcPx;
param_6 = _e538;
let _e539 = bcIn_f((&param_5), (&param_6));
return _e539;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e530 = (*p_2);
param_7 = _e530;
let _e531 = hash21_f((&param_7));
let _e532 = (*p_2);
param_8 = ((_e532 + vec2(_e531)) + vec2<f32>(17.3f, 17.3f));
let _e536 = hash21_f((&param_8));
return vec2<f32>(_e531, _e536);
}
fn bcRun_f(x: ptr<function, f32>) -> f32 {
let _e528 = (*x);
return (_e528 - (floor((_e528 / 64f)) * 64f));
}
fn bcSpecks_f(p_3: ptr<function, vec2<f32>>, freq: ptr<function, f32>, fall: ptr<function, f32>, seed: ptr<function, f32>, size: ptr<function, f32>, some: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
var param_9: f32;
var id: vec2<f32>;
var h_1: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
let _e541 = (*p_3);
let _e542 = (*freq);
q_1 = (_e541 * _e542);
let _e545 = given.uTime;
let _e547 = (*seed);
let _e552 = q_1[0u];
q_1[0u] = (_e552 + (0.35f * sin(((_e545 * 0.13f) + _e547))));
let _e554 = (*fall);
let _e555 = (*freq);
param_9 = (_e554 * _e555);
let _e557 = bcRun_f((&param_9));
let _e559 = q_1[1u];
q_1[1u] = (_e559 + _e557);
let _e561 = q_1;
let _e562 = floor(_e561);
id = _e562;
let _e565 = id[1u];
id[1u] = (_e565 - (floor((_e565 / 64f)) * 64f));
let _e570 = id;
let _e571 = (*seed);
param_10 = (_e570 + vec2(_e571));
let _e574 = hash22_f((&param_10));
h_1 = _e574;
let _e575 = (*size);
let _e577 = h_1[0u];
let _e578 = h_1[0u];
let _e582 = (*some);
let _e583 = id;
let _e585 = (*seed);
param_11 = (_e583.yx + vec2((_e585 * 1.7f)));
let _e589 = hash21_f((&param_11));
let _e592 = ((_e575 * (0.45f + (_e577 * _e578))) * smoothstep(0f, 0.2f, (_e582 - _e589)));
let _e593 = bcPx;
let _e595 = max(_e592, (0.7f * _e593));
let _e602 = (*freq);
param_12 = (length((((_e561 - _e562) - vec2<f32>(0.5f, 0.5f)) - ((_e574 - vec2<f32>(0.5f, 0.5f)) * 0.7f))) / _e602);
param_13 = _e595;
let _e604 = bcDot_f((&param_12), (&param_13));
return ((_e592 / _e595) * _e604);
}
fn bcCap_f(q_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, r_2: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
let _e532 = (*b);
let _e533 = (*a);
let _e534 = (_e532 - _e533);
let _e535 = (*q_2);
let _e536 = (*a);
let _e541 = clamp((dot((_e535 - _e536), _e534) / dot(_e534, _e534)), 0f, 1f);
let _e542 = (*q_2);
let _e543 = (*a);
let _e548 = (*r_2);
let _e549 = (*s);
return (length(((_e542 - _e543) - (_e534 * _e541))) - mix(_e548, _e549, _e541));
}
fn bcDiver_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
let _e569 = given.uTime;
let _e571 = sin((_e569 * 0.5f));
let _e573 = (*q_3);
let _e578 = (*q_3);
param_14 = _e578;
param_15 = vec2<f32>(0.02f, 0.7f);
param_16 = vec2<f32>(0f, 0f);
param_17 = 0.07f;
param_18 = 0.1f;
let _e579 = bcCap_f((&param_14), (&param_15), (&param_16), (&param_17), (&param_18));
let _e581 = (*q_3);
param_19 = _e581;
param_20 = vec2<f32>(-0.02f, 0.48f);
param_21 = vec2<f32>(-0.01f, 0.1f);
param_22 = 0.19f;
param_23 = 0.12f;
let _e582 = bcCap_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
let _e584 = (*q_3);
param_24 = _e584;
param_25 = vec2<f32>(0.12f, 0.53f);
param_26 = vec2<f32>(0.3f, 0.44f);
param_27 = 0.055f;
param_28 = 0.045f;
let _e585 = bcCap_f((&param_24), (&param_25), (&param_26), (&param_27), (&param_28));
let _e586 = (*q_3);
param_29 = _e586;
param_30 = vec2<f32>(0.3f, 0.44f);
param_31 = vec2<f32>(0.46f, 0.76f);
param_32 = 0.045f;
param_33 = 0.03f;
let _e587 = bcCap_f((&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
let _e591 = vec2<f32>((-0.05f - (0.05f * _e571)), -0.9f);
let _e594 = vec2<f32>((0.07f + (_e571 * 0.030000001f)), -0.8f);
let _e595 = (*q_3);
param_34 = _e595;
param_35 = vec2<f32>(-0.04f, 0f);
param_36 = _e591;
param_37 = 0.09f;
param_38 = 0.035f;
let _e596 = bcCap_f((&param_34), (&param_35), (&param_36), (&param_37), (&param_38));
let _e597 = (*q_3);
param_39 = _e597;
param_40 = vec2<f32>(0.05f, 0f);
param_41 = _e594;
param_42 = 0.09f;
param_43 = 0.035f;
let _e598 = bcCap_f((&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
let _e604 = (*q_3);
param_44 = _e604;
param_45 = _e591;
param_46 = vec2<f32>((-0.16f - (_e571 * 0.15f)), -1.85f);
param_47 = 0.02f;
param_48 = 0.085f;
let _e605 = bcCap_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
let _e609 = (*q_3);
param_49 = _e609;
param_50 = _e594;
param_51 = vec2<f32>((0.2f + (_e571 * 0.1f)), -1.72f);
param_52 = 0.02f;
param_53 = 0.085f;
let _e610 = bcCap_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
return min(min(min(min(min((length(((_e573 - vec2<f32>(0.03f, 0.8f)) * vec2<f32>(1.15f, 1f))) - 0.12f), _e579), _e582), min(_e585, _e587)), min(_e596, _e598)), min(_e605, _e610));
}
fn bcGlow_f(k: ptr<function, i32>) -> vec3<f32> {
let _e528 = (*k);
let _e531 = given.uKind[_e528];
return ((pow(_e531, vec3<f32>(1.3f, 1.3f, 1.3f)) * vec3<f32>(0.8f, 1.05f, 1.25f)) + vec3<f32>(0.05f, 0.05f, 0.05f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_339_: bool;
var phi_346_: bool;
var phi_353_: bool;
let _e529 = (*uv)[0u];
let _e530 = (_e529 < 0f);
phi_339_ = _e530;
if !(_e530) {
let _e532 = (*uv)[0u];
phi_339_ = (_e532 > 1f);
}
let _e535 = phi_339_;
phi_346_ = _e535;
if !(_e535) {
let _e538 = (*uv)[1u];
phi_346_ = (_e538 < 0f);
}
let _e541 = phi_346_;
phi_353_ = _e541;
if !(_e541) {
let _e544 = (*uv)[1u];
phi_353_ = (_e544 > 1f);
}
let _e547 = phi_353_;
if _e547 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e548 = (*uv);
let _e549 = textureSample(uMapT, uMapS, _e548);
return _e549;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e528 = (*n);
return fract((sin((_e528 * 127.1f)) * 43758.547f));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
let _e533 = (*p_4);
let _e534 = floor(_e533);
let _e535 = (*p_4);
let _e536 = fract(_e535);
f = ((_e536 * _e536) * (vec2<f32>(3f, 3f) - (_e536 * 2f)));
param_54 = _e534;
let _e541 = hash21_f((&param_54));
param_55 = (_e534 + vec2<f32>(1f, 0f));
let _e543 = hash21_f((&param_55));
let _e545 = f[0u];
param_56 = (_e534 + vec2<f32>(0f, 1f));
let _e548 = hash21_f((&param_56));
param_57 = (_e534 + vec2<f32>(1f, 1f));
let _e550 = hash21_f((&param_57));
let _e551 = f[0u];
let _e554 = f[1u];
return mix(mix(_e541, _e543, _e545), mix(_e548, _e550, _e551), _e554);
}
fn bcN_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f_1: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
let _e534 = (*p_5);
let _e535 = floor(_e534);
i = _e535;
let _e536 = (*p_5);
let _e537 = (_e536 - _e535);
f_1 = ((_e537 * _e537) * (vec2<f32>(3f, 3f) - (_e537 * 2f)));
let _e543 = i[1u];
let _e547 = (_e543 - (floor((_e543 / 64f)) * 64f));
let _e548 = i[1u];
let _e549 = (_e548 + 1f);
let _e553 = (_e549 - (floor((_e549 / 64f)) * 64f));
let _e555 = i[0u];
param_58 = vec2<f32>(_e555, _e547);
let _e557 = hash21_f((&param_58));
let _e558 = i[0u];
param_59 = vec2<f32>((_e558 + 1f), _e547);
let _e561 = hash21_f((&param_59));
let _e563 = f_1[0u];
let _e565 = i[0u];
param_60 = vec2<f32>(_e565, _e553);
let _e567 = hash21_f((&param_60));
let _e568 = i[0u];
param_61 = vec2<f32>((_e568 + 1f), _e553);
let _e571 = hash21_f((&param_61));
let _e572 = f_1[0u];
let _e575 = f_1[1u];
return mix(mix(_e557, _e561, _e563), mix(_e567, _e571, _e572), _e575);
}
fn bcNet_f(s_1: ptr<function, vec2<f32>>) -> f32 {
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
let _e534 = given.uTime;
param_62 = (_e534 * 0.16f);
let _e536 = bcRun_f((&param_62));
let _e537 = (*s_1);
param_63 = ((_e537 * 0.8f) + vec2<f32>(3f, _e536));
let _e541 = bcN_f((&param_63));
let _e542 = (*s_1);
let _e545 = (64f - _e536);
param_64 = ((_e542.yx * 0.8f) + vec2<f32>(9f, _e545));
let _e548 = bcN_f((&param_64));
let _e551 = (*s_1);
(*s_1) = (_e551 + (vec2<f32>(_e541, _e548) * 0.4f));
let _e553 = (*s_1);
param_65 = ((_e553 * 1.25f) + vec2<f32>(0f, _e536));
let _e557 = bcN_f((&param_65));
let _e558 = (*s_1);
param_66 = ((_e558 * 1.7f) + vec2<f32>(31f, _e545));
let _e562 = bcN_f((&param_66));
let _e567 = clamp((1f - (abs((_e557 - _e562)) * 3.6f)), 0f, 1f);
return ((_e567 * _e567) * _e567);
}
fn bcEdge_f(a_1: ptr<function, f32>, R: ptr<function, f32>, rough: ptr<function, f32>) -> f32 {
let _e530 = (*R);
let _e531 = (*rough);
let _e532 = (*a_1);
let _e537 = (*a_1);
let _e543 = (*a_1);
return (_e530 * (1f + (_e531 * (((0.03f * sin(((3f * _e532) + 1f))) + (0.02f * sin(((7f * _e537) + 2.2f)))) + (0.014f * sin((17f * _e543)))))));
}
fn bcRim_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd: vec3<f32>;
var C: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var w: vec2<f32>;
var rel: vec2<f32>;
var g: vec2<f32>;
var h_2: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var e_1: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var e_2: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var pc: vec4<f32>;
var param_97: vec2<f32>;
var down: vec3<f32>;
var param_98: i32;
var param_99: f32;
var id_1: vec2<f32>;
var h_3: vec2<f32>;
var param_100: vec2<f32>;
var f_2: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var q_4: vec2<f32>;
var param_107: i32;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var phi_6755_: vec3<f32>;
var phi_6857_: f32;
var phi_6760_: f32;
var phi_6758_: vec2<f32>;
var phi_6757_: i32;
var phi_6864_: f32;
var phi_6860_: f32;
var phi_6859_: vec2<f32>;
var local: vec2<f32>;
var local_1: vec2<f32>;
var phi_6826_: f32;
var phi_6759_: f32;
var phi_6762_: f32;
var phi_6765_: vec3<f32>;
var phi_6771_: vec3<f32>;
var phi_6772_: f32;
var phi_6769_: f32;
var phi_6768_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var phi_6773_: vec3<f32>;
var phi_6856_: f32;
var phi_6788_: f32;
var phi_6784_: f32;
var phi_6783_: i32;
var local_7: f32;
var phi_6789_: f32;
var phi_6786_: f32;
var phi_6787_: f32;
var phi_6785_: f32;
var phi_6799_: f32;
var phi_6795_: i32;
var local_8: f32;
var phi_6816_: vec3<f32>;
var phi_6815_: vec3<f32>;
var phi_6840_: vec3<f32>;
var phi_6845_: vec3<f32>;
var phi_5866_: bool;
var phi_6855_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: vec2<f32>;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
let _e594 = given.uOwn[3i];
let _e597 = given.uOwn[4i];
let _e600 = given.uOwn[5i];
let _e603 = given.uOwn[6i];
let _e606 = given.uOwn[7i];
let _e609 = given.uOwn[2i];
let _e611 = max(-(_e609), 0f);
let _e612 = max(_e609, 0f);
let _e614 = given.uTime;
let _e622 = (((3f - (1.7f * _e611)) + (7.5f * _e612)) + (0.08f * sin((_e614 * 0.23f))));
let _e626 = ((0.42f - (0.17f * _e611)) + (0.5f * _e612));
let _e627 = sin(_e626);
let _e628 = cos(_e626);
let _e630 = (*p_6)[0u];
let _e632 = (*p_6)[1u];
let _e636 = (*p_6)[1u];
let _e641 = normalize(vec3<f32>(_e630, ((_e632 * _e628) - (0.92f * _e627)), ((_e636 * _e627) + (0.92f * _e628))));
rd = _e641;
let _e645 = exp((select(0.5f, 0.75f, (_e594 < 0f)) * _e594));
let _e646 = (8.3f * _e645);
let _e652 = ((0.35f + (0.75f * max(_e600, 0f))) + (0.35f * min(_e600, 0f)));
let _e658 = min(_e594, 0f);
C = vec2<f32>((((3.1f - (2.2f * _e612)) + (1.5f * max(_e594, 0f))) + (1.2f * _e658)), ((((3.3f - (1.6f * _e658)) + _e646) + (0.8f * _e612)) + (0.4f * _e611)));
let _e669 = bcTop;
let _e672 = bcTop;
let _e673 = mix(vec3(dot(_e669, vec3<f32>(0.33f, 0.33f, 0.33f))), _e672, vec3<f32>(0.36f, 0.36f, 0.36f));
let _e674 = bcLoss;
let _e677 = given.uSpace;
let _e680 = ((_e674 * vec3<f32>(0.0075f, 0.007f, 0.0095f)) * (1.2f - (0.4f * _e677)));
let _e682 = rd[1u];
let _e683 = max(_e682, 0f);
let _e684 = bcTop;
let _e689 = bcTop;
let _e693 = (*p_6)[0u];
param_67 = (_e614 * 0.2f);
let _e700 = bcRun_f((&param_67));
param_68 = ((vec2<f32>((_e693 * 1.4f), 1.9f) / vec2((_e683 + 0.06f))) + vec2<f32>(0f, _e700));
let _e703 = bcN_f((&param_68));
let _e706 = ((_e684 * mix(vec3<f32>(0.1f, 0.3f, 0.46f), vec3<f32>(0.45f, 0.62f, 0.66f), vec3(smoothstep(0f, 0.3f, _e683)))) + (((_e689 * 0.4f) * smoothstep(0.03f, 0.2f, _e683)) * smoothstep(0.45f, 0.85f, _e703)));
let _e707 = (_e606 < 0f);
phi_6755_ = _e706;
if _e707 {
phi_6755_ = (_e706 * (1f + (0.7f * _e606)));
}
let _e712 = phi_6755_;
let _e713 = rd[1u];
let _e717 = min((_e622 / max(-(_e713), 0.001f)), 300f);
let _e720 = given.uRes[1u];
let _e721 = (0.92f * _e720);
let _e722 = (_e717 / _e721);
let _e723 = rd[1u];
let _e726 = (_e722 / max(-(_e723), 0.05f));
let _e727 = _e641.xz;
let _e728 = (_e727 * _e717);
w = _e728;
let _e729 = C;
rel = (_e728 - _e729);
let _e733 = max(-(_e603), 0f);
let _e734 = ((_e645 * 5.1460004f) * _e733);
phi_6826_ = _e646;
phi_6759_ = _e646;
if (_e603 > 0f) {
let _e738 = (_e646 * (1f - (0.42f * _e603)));
let _e739 = rel;
let _e742 = C;
phi_6857_ = (length(_e739) - _e738);
phi_6760_ = _e738;
phi_6758_ = _e742;
phi_6757_ = 0i;
loop {
let _e744 = phi_6857_;
let _e746 = phi_6760_;
let _e748 = phi_6758_;
let _e750 = phi_6757_;
local = _e748;
local_1 = _e748;
local_12 = _e746;
if (_e750 < 12i) {
let _e752 = f32(_e750);
let _e759 = vec2<f32>((_e752 - (floor((_e752 / 3f)) * 3f)), floor((_e752 * 0.33333334f)));
g = _e759;
param_69 = (_e759 + vec2<f32>(5f, 5f));
let _e761 = hash22_f((&param_69));
h_2 = _e761;
let _e762 = C;
let _e765 = g[0u];
let _e768 = g[1u];
let _e775 = g[1u];
let _e782 = (_e762 + ((vec2<f32>(((_e765 - 1.5f) + ((_e768 - (floor((_e768 / 2f)) * 2f)) * 0.5f)), (_e775 - 1f)) + ((_e761 - vec2<f32>(0.5f, 0.5f)) * 0.3f)) * (2.15f * _e738)));
let _e784 = h_2[1u];
let _e788 = ((_e738 * (0.25f + (0.6f * _e784))) * _e603);
let _e791 = (length((_e728 - _e782)) - _e788);
let _e792 = g[1u];
let _e794 = g[0u];
phi_6864_ = _e744;
phi_6860_ = _e746;
phi_6859_ = _e748;
if ((((_e792 * 4f) + _e794) != 5f) && (_e791 < _e744)) {
phi_6864_ = _e791;
phi_6860_ = _e788;
phi_6859_ = _e782;
}
let _e800 = phi_6864_;
let _e802 = phi_6860_;
let _e804 = phi_6859_;
local_9 = _e800;
local_10 = _e802;
local_11 = _e804;
continue;
} else {
break;
}
continuing {
let _e1708 = local_9;
phi_6857_ = _e1708;
let _e1711 = local_10;
phi_6760_ = _e1711;
let _e1714 = local_11;
phi_6758_ = _e1714;
phi_6757_ = (_e750 + 1i);
}
}
let _e807 = local;
C = _e807;
let _e809 = local_1;
rel = (_e728 - _e809);
phi_6826_ = _e738;
let _e1724 = local_12;
phi_6759_ = _e1724;
}
let _e812 = phi_6826_;
let _e814 = phi_6759_;
let _e815 = rel;
let _e816 = length(_e815);
let _e818 = rel[0u];
let _e821 = rel[1u];
let _e823 = atan2(-(_e818), (_e821 + 0.000001f));
param_70 = _e823;
param_71 = _e814;
param_72 = _e652;
let _e824 = bcEdge_f((&param_70), (&param_71), (&param_72));
let _e825 = (_e816 - _e824);
let _e826 = (_e603 < 0f);
phi_6762_ = _e825;
if _e826 {
phi_6762_ = max(_e825, (_e734 - _e816));
}
let _e830 = phi_6762_;
phi_6765_ = vec3<f32>(0f, 0f, 0f);
if _e707 {
let _e834 = given.uKind[0i];
let _e837 = given.uKind[1i];
let _e847 = given.uDrone;
let _e851 = given.uPad;
let _e855 = given.uHits;
phi_6765_ = ((pow(mix(_e834, _e837, vec3((0.5f + (0.5f * sin((_e614 * 0.05f)))))), vec3<f32>(1.6f, 1.6f, 1.6f)) * -(_e606)) * (((0.8f + (0.6f * _e847)) + (0.4f * _e851)) + (0.4f * _e855)));
}
let _e860 = phi_6765_;
phi_6840_ = _e712;
if (_e717 < 299f) {
let _e862 = smoothstep(0f, 1.1f, _e830);
let _e863 = (1f - _e862);
let _e865 = w[1u];
let _e868 = w[0u];
param_73 = ((_e728 * 0.4f) + vec2<f32>(40f, 40f));
let _e874 = bcN_f((&param_73));
param_74 = ((_e728 * 1.3f) + vec2<f32>(90f, 90f));
let _e879 = bcN_f((&param_74));
let _e881 = (((((_e865 * 0.9f) + (_e868 * 0.35f)) * 19f) + (9f * _e874)) + (3f * _e879));
let _e898 = (_e823 * _e814);
let _e901 = (_e614 * 0.5f);
param_75 = _e901;
let _e902 = bcRun_f((&param_75));
param_76 = vec2<f32>((_e898 * 2.6f), ((_e830 * 1.1f) + _e902));
let _e905 = bcN_f((&param_76));
let _e914 = rel;
let _e923 = ((1f + ((((0.42f * sin((_e881 + (0.6f * sin(_e881))))) * _e862) * exp((_e726 * -22f))) * (1f - (0.6f * max(-(_e600), 0f))))) + ((((0.5f * (_e905 - 0.5f)) * _e863) * (1f - smoothstep(2.6f, 3f, abs(_e823)))) - ((_e863 * _e863) * (0.15f + (0.25f * dot((_e914 / vec2(max(_e816, 0.01f))), vec2<f32>(-0.7f, -0.7f)))))));
param_77 = (_e728 * 1.7f);
let _e925 = bcNet_f((&param_77));
param_78 = ((_e728 * 0.9f) + vec2<f32>(17f, 17f));
let _e928 = bcNet_f((&param_78));
let _e935 = given.uTone;
let _e938 = (((_e925 + (0.5f * _e928)) * exp((_e726 * -4f))) * (0.6f + (0.8f * _e935)));
let _e941 = given.uLevel;
let _e945 = given.uPad;
let _e946 = (0.6f * _e945);
let _e949 = given.uKeys;
let _e955 = ((((vec3<f32>(0.8f, 0.75f, 0.62f) * _e923) * ((0.58f + (0.12f * _e941)) + (((0.5f + _e946) + _e949) * _e938))) * _e673) * 1.3f);
phi_6771_ = _e955;
if _e707 {
let _e960 = max(_e830, 0f);
phi_6771_ = ((_e955 * (1f + (0.98f * _e606))) + (((_e860 * 0.15f) * exp((_e960 * -0.9f))) * _e923));
}
let _e968 = phi_6771_;
phi_6773_ = _e968;
if (_e606 > 0f) {
param_79 = vec2<f32>((_e898 * 0.7f), 2f);
let _e973 = bcN_f((&param_79));
param_80 = ((_e728 * 0.28f) + vec2<f32>(9f, 9f));
let _e978 = bcN_f((&param_80));
let _e983 = rd[1u];
let _e988 = w[0u];
let _e990 = w[1u];
phi_6772_ = 0f;
phi_6769_ = 0f;
phi_6768_ = 0i;
loop {
let _e997 = phi_6772_;
let _e999 = phi_6769_;
let _e1001 = phi_6768_;
local_2 = _e999;
local_3 = _e999;
local_4 = _e997;
local_5 = _e997;
local_6 = _e997;
if (_e1001 < 5i) {
let _e1005 = (1f - (f32(_e1001) * 0.2f));
let _e1012 = ((_e728 - ((((_e727 / vec2(max(-(_e983), 0.08f))) * _e1005) * 0.5f) * _e606)) + (((vec2<f32>(0.22f, 0.06f) * sin((((_e988 * 0.5f) + (_e990 * 0.35f)) + _e901))) * _e1005) * _e1005));
param_81 = (_e1012 * vec2<f32>(13f, 9f));
let _e1014 = noise_f((&param_81));
param_82 = ((_e1012 * 1.7f) + vec2<f32>(40f, 40f));
let _e1017 = noise_f((&param_82));
let _e1024 = (smoothstep(0.42f, 0.62f, ((_e1014 + (0.5f * _e1017)) - (0.42f * _e1005))) * (1f - _e997));
local_13 = (_e997 + _e1024);
local_14 = (_e999 + (_e1024 * _e1005));
continue;
} else {
break;
}
continuing {
let _e1730 = local_13;
phi_6772_ = _e1730;
let _e1733 = local_14;
phi_6769_ = _e1733;
phi_6768_ = (_e1001 + 1i);
}
}
let _e1030 = local_2;
let _e1032 = local_3;
let _e1045 = local_4;
let _e1047 = local_5;
let _e1049 = local_6;
phi_6773_ = mix(_e968, mix((vec3<f32>(0.015f, 0.035f, 0.022f) * _e673), ((mix(vec3<f32>(0.02f, 0.06f, 0.03f), vec3<f32>(0.26f, 0.42f, 0.13f), vec3((_e1030 * _e1032))) * ((0.4f + (0.35f * _e941)) + ((0.7f + _e946) * _e938))) * _e673), vec3<f32>(_e1045, _e1047, _e1049)), vec3((clamp((1.6f * _e606), 0f, 1f) * smoothstep(0f, 0.8f, (((_e830 - 0.25f) - (0.9f * _e973)) - (1.2f * smoothstep(0.55f, 0.9f, _e978)))))));
}
let _e1058 = phi_6773_;
let _e1059 = -(_e680);
let _e1061 = exp((_e1059 * _e717));
let _e1065 = ((_e1058 * _e1061) + (_e712 * (vec3<f32>(1f, 1f, 1f) - _e1061)));
phi_6815_ = _e1065;
if (_e830 < (_e722 * 3f)) {
let _e1069 = max(dot(_e727, _e727), 0.0001f);
let _e1070 = rel;
let _e1071 = dot(_e1070, _e727);
phi_6856_ = (_e816 - _e830);
phi_6788_ = _e823;
phi_6784_ = 0f;
phi_6783_ = 0i;
loop {
let _e1074 = phi_6856_;
let _e1076 = phi_6788_;
let _e1078 = phi_6784_;
let _e1080 = phi_6783_;
local_7 = _e1078;
local_18 = _e1076;
local_19 = _e1078;
local_20 = _e1076;
local_21 = _e1078;
if (_e1080 < 2i) {
let _e1084 = rel;
let _e1094 = (max((-(_e1071) + sqrt(max(((_e1071 * _e1071) - (_e1069 * (dot(_e1084, _e1084) - (_e1074 * _e1074)))), 0f))), 0f) / _e1069);
e_1 = (_e1084 + (_e727 * _e1094));
let _e1098 = e_1[0u];
let _e1101 = e_1[1u];
let _e1103 = atan2(-(_e1098), (_e1101 + 0.000001f));
param_83 = _e1103;
param_84 = _e814;
param_85 = _e652;
let _e1104 = bcEdge_f((&param_83), (&param_84), (&param_85));
local_15 = _e1104;
local_16 = _e1103;
local_17 = _e1094;
continue;
} else {
break;
}
continuing {
let _e1743 = local_15;
phi_6856_ = _e1743;
let _e1746 = local_16;
phi_6788_ = _e1746;
let _e1749 = local_17;
phi_6784_ = _e1749;
phi_6783_ = (_e1080 + 1i);
}
}
let _e1760 = local_20;
phi_6787_ = _e1760;
let _e1763 = local_21;
phi_6785_ = _e1763;
if _e826 {
let _e1107 = rel;
let _e1112 = ((_e1071 * _e1071) - (_e1069 * (dot(_e1107, _e1107) - (_e734 * _e734))));
let _e1117 = ((-(_e1071) - sqrt(max(_e1112, 0f))) / _e1069);
let _e1122 = local_7;
let _e1754 = local_18;
phi_6789_ = _e1754;
let _e1757 = local_19;
phi_6786_ = _e1757;
if (((_e1112 > 0f) && (_e1117 > 0f)) && (_e1117 < _e1122)) {
let _e1125 = rel;
e_2 = (_e1125 + (_e727 * _e1117));
let _e1129 = e_2[0u];
let _e1131 = e_2[1u];
phi_6789_ = atan2(_e1129, (-0.000001f - _e1131));
phi_6786_ = _e1117;
}
let _e1136 = phi_6789_;
let _e1138 = phi_6786_;
phi_6787_ = _e1136;
phi_6785_ = _e1138;
}
let _e1140 = phi_6787_;
let _e1142 = phi_6785_;
let _e1143 = rd[1u];
let _e1145 = (-(_e1143) * _e1142);
let _e1146 = (_e717 + _e1142);
let _e1147 = (_e1140 * _e814);
let _e1148 = (_e1147 * 0.22f);
let _e1149 = (_e1145 * 1.5f);
param_86 = vec2<f32>(_e1148, (_e1149 + 3f));
let _e1152 = bcN_f((&param_86));
let _e1154 = ((_e1147 * 0.8f) + 20f);
let _e1155 = (_e1145 * 3.6f);
param_87 = vec2<f32>(_e1154, _e1155);
let _e1157 = bcN_f((&param_87));
param_88 = vec2<f32>(_e1148, (_e1149 + 3.3f));
let _e1162 = bcN_f((&param_88));
param_89 = vec2<f32>(_e1154, (_e1155 + 0.8f));
let _e1166 = bcN_f((&param_89));
let _e1171 = ((((_e1152 + (0.5f * _e1157)) - _e1162) - (0.5f * _e1166)) * (1f + (0.7f * _e600)));
let _e1181 = (_e1145 * 2f);
param_90 = vec2<f32>((_e1147 * 2.3f), _e1181);
let _e1183 = bcN_f((&param_90));
let _e1197 = (_e1140 * 4.774648f);
let _e1198 = floor(_e1197);
phi_6799_ = 0f;
phi_6795_ = -1i;
loop {
let _e1200 = phi_6799_;
let _e1202 = phi_6795_;
local_8 = _e1200;
if (_e1202 <= 1i) {
let _e1204 = f32(_e1202);
let _e1205 = (_e1198 + _e1204);
let _e1206 = (_e1205 + 8f);
param_91 = (_e1205 + 13f);
let _e1208 = hash11_f((&param_91));
param_92 = (_e1205 + 27f);
let _e1210 = hash11_f((&param_92));
let _e1216 = ((((_e1197 - _e1198) - _e1204) - 0.5f) - (0.6f * (_e1208 - 0.5f)));
let _e1223 = given.uLow;
let _e1231 = (((0.05f + (0.15f * _e1210)) * ((1f + (0.5f * _e1223)) + (1.2f * max(_e597, 0f)))) + (0.035f * _e1145));
let _e1232 = (((_e1216 * 0.20943953f) * _e814) / _e1231);
param_93 = (_e614 * 1.1f);
let _e1239 = bcRun_f((&param_93));
param_94 = vec2<f32>(((_e1232 * 1.6f) + (_e1206 * 9f)), (((_e1145 * 0.8f) + 64f) - _e1239));
let _e1242 = bcN_f((&param_94));
param_95 = (_e614 * 2.4f);
let _e1248 = bcRun_f((&param_95));
param_96 = vec2<f32>(((_e1232 * 4f) + (_e1206 * 5f)), ((_e1181 + 64f) - _e1248));
let _e1251 = bcN_f((&param_96));
let _e1267 = given.uBands[i32(clamp(_e1206, 0f, 15f))];
local_22 = (_e1200 + ((((((smoothstep(0f, 0.3f, ((0.68f + (0.6f * _e597)) - _e1208)) * (0.25f + (0.9f * _e1210))) * ((0.5f + (0.4f * _e1223)) + (0.6f * _e1267))) * exp((-(_e1232) * _e1232))) * (0.25f + (0.75f * (_e1242 + (0.6f * _e1251))))) * (0.12f + (0.2f * exp((_e1145 * -0.6f))))) / (0.06f + (0.4f * _e1231))));
continue;
} else {
break;
}
continuing {
let _e1766 = local_22;
phi_6799_ = _e1766;
phi_6795_ = (_e1202 + 1i);
}
}
let _e1289 = given.uHits;
let _e1297 = (((_e1140 - 0.18f) - (0.5f * sin((_e614 * 0.09f)))) * _e814);
let _e1301 = (_e1145 - ((1f - _e1289) * 5f));
let _e1309 = (smoothstep(0f, 0.15f, _e1289) * exp((-((((_e1297 * _e1297) * 0.12f) + ((_e1301 * _e1301) * 0.6f))) / (2.2f - _e1289))));
param_97 = vec2<f32>((0.5f - (_e1140 * 0.41666666f)), clamp((_e1145 * 0.11111111f), 0f, 1f));
let _e1315 = piece_f((&param_97));
let _e1319 = (_e1315 * (1f - smoothstep(0.8f, 1.2f, abs(_e1140))));
pc = _e1319;
let _e1320 = bcLoss;
let _e1327 = exp((((_e1320 * vec3<f32>(-0.03f, -0.04f, -0.04f)) * _e1145) * (1f + (0.08f * _e1145))));
down = _e1327;
let _e1330 = bcTop;
let _e1335 = (((_e673 * 1.1f) * _e1327) + ((_e1330 * 0.01f) * exp((_e1145 * -0.2f))));
let _e1336 = _e1319.xyz;
let _e1339 = given.uEnergy;
let _e1345 = local_8;
param_98 = 4i;
let _e1348 = bcGlow_f((&param_98));
let _e1354 = down[2u];
let _e1364 = given.uTravel;
param_99 = (_e1364 * 0.2f);
let _e1366 = bcRun_f((&param_99));
let _e1370 = ((vec2<f32>(_e1145, _e1147) * vec2<f32>(1.5f, 0.55f)) + vec2<f32>(0f, _e1366));
let _e1371 = floor(_e1370);
id_1 = _e1371;
let _e1373 = id_1[0u];
let _e1375 = id_1[1u];
param_100 = (vec2<f32>(_e1373, (_e1375 - (floor((_e1375 / 64f)) * 64f))) + vec2<f32>(4f, 4f));
let _e1382 = hash22_f((&param_100));
h_3 = _e1382;
f_2 = ((((_e1370 - _e1371) - vec2<f32>(0.5f, 0.5f)) - ((_e1382 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * vec2<f32>(0.6666667f, 1.8181818f));
let _e1390 = h_3[0u];
let _e1392 = (0.2f + (0.16f * _e1390));
let _e1394 = f_2[1u];
let _e1395 = f_2[1u];
let _e1404 = f_2[0u];
param_101 = (abs(_e1404) - (0.07f * clamp((1f - ((_e1394 * _e1395) / (_e1392 * _e1392))), 0f, 1f)));
param_102 = (_e1146 / _e721);
let _e1407 = bcIn_f((&param_101), (&param_102));
let _e1408 = f_2[1u];
param_103 = (_e1371 + vec2<f32>(9f, 9f));
let _e1415 = hash21_f((&param_103));
let _e1420 = (((_e1407 * step(abs(_e1408), _e1392)) * smoothstep(0f, 0.2f, ((0.42f + (0.4f * _e597)) - _e1415))) * smoothstep(0.4f, 1f, _e1145));
let _e1422 = pc[3u];
let _e1426 = pc[3u];
let _e1433 = pc[3u];
let _e1443 = exp(((_e1059 * 0.8f) * _e1146));
let _e1447 = bcDeep;
let _e1457 = (((((((((((vec3<f32>(0.34f, 0.33f, 0.28f) * max(((0.65f + (0.3f * cos((_e1140 + 2.19f)))) + (1.1f * _e1171)), 0.08f)) * (0.6f + (0.6f * _e1183))) + (vec3<f32>(0.3f, 0.28f, 0.23f) * smoothstep(0.16f, 0.26f, _e1171))) * (1f - (0.6f * exp((_e1145 * -2f))))) * (_e1335 + ((_e1336 * 0.3f) * (0.4f + _e1339)))) + (((vec3<f32>(0.8f, 0.75f, 0.62f) * (_e1345 + _e1309)) + ((_e1348 * 0.3f) * _e1309)) * (_e1335 + ((_e673 * 0.12f) * _e1354)))) + (((_e673 * 0.3f) * _e1309) * _e1309)) + ((mix(vec3<f32>(0.7f, 0.9f, 1f), (_e1336 / vec3(max(_e1422, 0.01f))), vec3(clamp((_e1426 * 2.5f), 0f, 1f))) * _e1420) * ((_e1335 * 0.3f) + vec3((_e1433 * (0.4f + (0.9f * _e1339))))))) * _e1443) + ((((_e712 * 0.7f) * _e1327) + _e1447) * (vec3<f32>(1f, 1f, 1f) - _e1443))) + (((_e1058 * 0.25f) * exp((_e1145 * -9f))) * _e1443));
phi_6816_ = _e1457;
if _e707 {
phi_6816_ = ((_e1457 * (1f + (0.7f * _e606))) + ((((_e860 * 2.2f) * (1f - exp((_e1145 * -0.09f)))) * max((0.75f + (0.6f * _e1171)), 0f)) * (1f - (0.9f * _e1420))));
}
let _e1475 = phi_6816_;
phi_6815_ = _e1475;
}
let _e1477 = phi_6815_;
let _e1479 = rd[1u];
phi_6840_ = mix(_e1477, _e1065, vec3(smoothstep(-(_e722), _e722, (_e830 * max(-(_e1479), 0.15f)))));
}
let _e1487 = phi_6840_;
C = _e729;
phi_6845_ = _e1487;
if _e707 {
let _e1489 = (*p_6)[0u];
let _e1491 = C[0u];
let _e1494 = C[1u];
let _e1499 = C[1u];
let _e1507 = (*p_6)[1u];
let _e1510 = (*p_6)[1u];
let _e1511 = max(_e1510, 0f);
let _e1516 = (*p_6)[0u];
let _e1518 = (*p_6)[1u];
param_104 = (_e614 * 0.15f);
let _e1522 = bcRun_f((&param_104));
param_105 = vec2<f32>((_e1516 * 12f), (((_e1518 * 3f) + 64f) - _e1522));
let _e1525 = bcN_f((&param_105));
phi_6845_ = (_e1487 + (((((_e860 * 0.2f) * exp(-(pow(((abs((_e1489 - ((0.92f * _e1491) / max(_e1494, 1f)))) * _e1499) / (_e812 * 0.8f)), 2f)))) * smoothstep(-0.25f, 0.1f, _e1507)) * exp((_e1511 * -2.5f))) * (0.5f + _e1525)));
}
let _e1530 = phi_6845_;
let _e1531 = (*p_6)[0u];
let _e1532 = (*p_6)[1u];
let _e1540 = given.uCue;
param_106 = vec2<f32>((((((_e1531 + (0.35f * _e1532)) - (0.05f * sin((_e614 * 0.07f)))) + ((0.9f * _e1540) * (1f - _e1540))) * 7f) + 20f), (4f + (0.6f * sin((_e614 * 0.06f)))));
let _e1552 = bcN_f((&param_106));
let _e1553 = bcTop;
let _e1556 = given.uPad;
let _e1564 = (*p_6)[1u];
let _e1567 = (_e1530 + ((((_e1553 * vec3<f32>(0.5f, 0.9f, 1f)) * ((0.05f + (0.04f * _e1556)) + (0.14f * _e1540))) * smoothstep(0.4f, 0.95f, _e1552)) * smoothstep(-0.5f, 0.5f, _e1564)));
let _e1569 = C[1u];
let _e1575 = (_e1569 - (_e812 * ((0.25f + (0.2f * _e612)) + (0.55f * _e733))));
let _e1576 = (*p_6)[1u];
let _e1577 = (_e1576 * 1.0869565f);
let _e1581 = (1f / max((_e628 + (_e1577 * _e627)), 0.05f));
let _e1582 = (_e1575 * _e1581);
let _e1583 = (_e1582 / _e721);
let _e1584 = (*p_6)[0u];
let _e1588 = C[0u];
q_4 = vec2<f32>(((((_e1584 * _e1582) * 1.0869565f) - _e1588) + (_e812 * (0.36f - (0.1f * _e612)))), (_e622 + ((_e1575 * ((_e1577 * _e628) - _e627)) * _e1581)));
let _e1600 = (_e830 < 0f);
phi_5866_ = _e1600;
if !(_e1600) {
let _e1603 = w[1u];
phi_5866_ = (_e1603 > _e1575);
}
let _e1606 = phi_5866_;
phi_6855_ = _e1567;
if (_e1606 || (_e717 > 299f)) {
let _e1610 = q_4[0u];
let _e1616 = q_4[1u];
let _e1618 = max(-(_e1616), 0f);
let _e1622 = ((1f - smoothstep(0f, _e1583, (abs(_e1610) - 0.004f))) * exp((_e1618 * -0.16f)));
let _e1623 = q_4[1u];
let _e1628 = (fract(((0.06f * _e1623) + (0.11f * _e614))) - 0.5f);
param_107 = 3i;
let _e1633 = bcGlow_f((&param_107));
let _e1636 = given.uPhrase;
let _e1644 = q_4;
let _e1651 = ((_e1644 - vec2<f32>(-0.58f, (-0.55f + (0.06f * sin((_e614 * 0.31f)))))) * vec2<f32>(0.8f, 0.8f));
q_4 = _e1651;
param_108 = _e1651;
let _e1652 = bcDiver_f((&param_108));
let _e1655 = exp((-(_e680) * _e1582));
let _e1656 = bcTop;
let _e1659 = q_4[1u];
let _e1660 = q_4[0u];
param_109 = (_e1652 * 1.25f);
param_110 = _e1583;
let _e1673 = bcIn_f((&param_109), (&param_110));
let _e1677 = given.uMic;
let _e1679 = q_4;
let _e1681 = length((_e1679 - vec2<f32>(0.1f, 0.8f)));
phi_6855_ = (mix((mix(_e1567, (_e673 * 0.45f), vec3((_e1622 * 0.55f))) + ((((_e1633 * _e1622) * _e1636) * 2f) * exp(((-60f * _e1628) * _e1628)))), (((_e1656 * (0.004f + ((0.12f * smoothstep(-0.06f, 0.02f, _e1652)) * smoothstep(-0.4f, 0.9f, (_e1659 - (0.5f * _e1660)))))) * _e1655) + ((_e712 * 0.12f) * (vec3<f32>(1f, 1f, 1f) - _e1655))), vec3(_e1673)) + ((vec3<f32>(0.8f, 0.64f, 0.4f) * _e1677) * exp((_e1681 * -5f))));
}
let _e1688 = phi_6855_;
let _e1692 = given.uTexture;
let _e1695 = (*p_6);
let _e1698 = given.uTravel;
param_111 = (_e1695 + vec2<f32>(7f, 7f));
param_112 = 22f;
param_113 = (_e1698 * 0.008f);
param_114 = 3f;
param_115 = 0.002f;
param_116 = ((0.32f + (0.4f * _e597)) + (0.4f * _e1692));
let _e1700 = bcSpecks_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116));
let _e1701 = bcTop;
return (_e1688 + ((_e1701 * _e1700) * vec3<f32>(0.1f, 0.2f, 0.25f)));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e528 = (*a_2);
let _e529 = cos(_e528);
let _e530 = (*a_2);
let _e531 = sin(_e530);
return mat2x2<f32>(vec2<f32>(_e529, -(_e531)), vec2<f32>(_e531, _e529));
}
fn bcLamp_f(d_2: ptr<function, f32>, r_3: ptr<function, f32>) -> f32 {
var param_117: f32;
var param_118: f32;
let _e531 = (*d_2);
param_117 = _e531;
let _e532 = (*r_3);
param_118 = _e532;
let _e533 = bcDot_f((&param_117), (&param_118));
let _e535 = (*d_2);
let _e540 = (*d_2);
return ((1.8f * _e533) + ((0.4f * exp((_e535 * -160f))) * (1f - smoothstep(0.014f, 0.024f, _e540))));
}
fn bcLife_f(p_7: ptr<function, vec2<f32>>, many: ptr<function, f32>) -> vec3<f32> {
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: i32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var q_5: vec2<f32>;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: i32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: i32;
var param_140: i32;
var param_141: f32;
var param_142: f32;
var param_143: i32;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var g_1: vec2<f32>;
var param_153: f32;
var id_2: vec2<f32>;
var f_3: vec2<f32>;
var h_4: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: i32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: i32;
var param_162: f32;
var param_163: f32;
var param_164: i32;
var param_165: f32;
var param_166: i32;
var param_167: f32;
var param_168: f32;
var G: vec2<f32>;
var id_3: vec2<f32>;
var h_5: vec2<f32>;
var param_169: vec2<f32>;
var at: vec2<f32>;
var pc_1: vec4<f32>;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var phi_6721_: vec3<f32>;
var phi_6723_: vec3<f32>;
var phi_1117_: bool;
var phi_6724_: vec3<f32>;
var phi_6725_: vec3<f32>;
var phi_6726_: vec3<f32>;
let _e596 = given.uTime;
let _e598 = (*p_7)[1u];
let _e602 = given.uOwn[7i];
let _e607 = (*p_7)[0u];
let _e612 = max(-(_e602), 0f);
let _e615 = (*p_7)[0u];
let _e622 = (*p_7)[0u];
let _e626 = (((((_e598 + 0.405f) - ((_e602 * select(0.1f, 0.62f, (_e602 < 0f))) * (_e607 - 0.35f))) - (0.1f * _e612)) - (0.028f * sin(((_e615 * 4.2f) + (_e596 * 0.1f))))) - (0.016f * sin((_e622 * 9f))));
let _e627 = abs(_e626);
phi_6721_ = vec3<f32>(0f, 0f, 0f);
if (_e627 < 0.09f) {
let _e629 = (*p_7)[0u];
let _e630 = (_e629 * 60f);
let _e631 = floor(_e630);
param_119 = (_e631 + 40f);
let _e633 = hash11_f((&param_119));
param_120 = (_e631 + 11f);
let _e637 = hash11_f((&param_120));
let _e641 = ((((_e630 - _e631) - 0.5f) - (0.5f * (_e637 - 0.5f))) * 0.016666668f);
let _e642 = (*p_7)[0u];
let _e644 = (*p_7)[0u];
let _e648 = (*p_7)[0u];
let _e656 = given.uDrone;
let _e661 = ((0.06f * _e633) * _e633);
param_121 = abs((_e641 + (0.004f * sin(((_e626 * 60f) + _e631)))));
param_122 = 0.0005f;
let _e669 = bcDot_f((&param_121), (&param_122));
param_123 = 0i;
let _e676 = bcGlow_f((&param_123));
param_124 = length(vec2<f32>(_e641, (_e626 - (0.007f * (_e633 - 0.5f)))));
param_125 = (0.0018f + ((0.0042f * _e633) * _e633));
let _e687 = bcLamp_f((&param_124), (&param_125));
param_126 = _e627;
param_127 = 0.0009f;
let _e689 = bcDot_f((&param_126), (&param_127));
phi_6721_ = ((_e676 * ((smoothstep(-0.82f, -0.66f, _e642) * (1f - smoothstep(0.42f, 0.62f, _e644))) * (0.16f + ((0.8f + (0.35f * sin(((_e648 * 7f) - (_e596 * 0.5f))))) * _e656)))) * ((((0.5f + _e633) * _e687) + (0.22f * _e689)) + (0.4f * ((_e669 * smoothstep((-0.02f - _e661), (-0.3f * (0.02f + _e661)), _e626)) * step(_e626, 0f)))));
}
let _e696 = phi_6721_;
param_128 = (-0.42f + (0.06f * sin((_e596 * 0.07f))));
let _e701 = rot_f((&param_128));
let _e702 = (*p_7);
let _e705 = given.uOwn[6i];
let _e706 = max(_e705, 0f);
let _e710 = max(-(_e705), 0f);
let _e719 = (_e701 * (_e702 - vec2<f32>((0.6f - (0.42f * _e706)), ((-0.235f + (0.3f * _e710)) + (0.012f * sin((_e596 * 0.11f)))))));
q_5 = _e719;
param_129 = _e719;
param_130 = vec2<f32>(-0.065f, 0f);
param_131 = vec2<f32>(0.075f, 0f);
param_132 = 0.033f;
param_133 = 0.021f;
let _e720 = bcCap_f((&param_129), (&param_130), (&param_131), (&param_132), (&param_133));
phi_6723_ = _e696;
if (_e720 < 0f) {
let _e723 = q_5[0u];
let _e726 = (0.032f - (0.011f * smoothstep(-0.02f, 0.1f, _e723)));
let _e728 = q_5[1u];
let _e730 = clamp((_e728 / _e726), -1f, 1f);
let _e734 = floor(((asin(_e730) * 2.631579f) + 0.5f));
let _e735 = q_5[0u];
param_134 = 1i;
let _e752 = bcGlow_f((&param_134));
let _e757 = given.uPad;
let _e758 = q_5[0u];
param_135 = length(vec2<f32>(((fract(((_e735 * 86.95652f) + (0.5f * (_e734 - (floor((_e734 / 2f)) * 2f))))) - 0.5f) * 0.0115f), ((sin((_e734 * 0.38f)) - _e730) * _e726)));
param_136 = (0.0014f + (0.0016f * sqrt((1f - (_e730 * _e730)))));
let _e773 = bcDot_f((&param_135), (&param_136));
phi_6723_ = (_e696 + (((_e752 * smoothstep(0f, 0.0025f, -(_e720))) * (0.2f + (_e757 * (0.9f + (0.4f * sin(((_e758 * 34f) + (_e596 * 0.6f)))))))) * (((1.5f * _e773) + 0.12f) + (0.35f * smoothstep(-0.008f, 0f, _e720)))));
}
let _e782 = phi_6723_;
let _e783 = (*p_7);
q_5 = (_e783 - vec2<f32>(((0.17f + (0.42f * min(_e705, 0f))) + (0.03f * sin((_e596 * 0.05f)))), (-0.265f + (0.5f * _e710))));
let _e796 = q_5[0u];
let _e798 = (abs(_e796) < 0.2f);
phi_1117_ = _e798;
if _e798 {
let _e800 = q_5[1u];
phi_1117_ = (abs(_e800) < 0.11f);
}
let _e804 = phi_1117_;
phi_6724_ = _e782;
if _e804 {
let _e805 = q_5[0u];
let _e811 = q_5[0u];
let _e814 = q_5[0u];
let _e818 = q_5[1u];
q_5[1u] = (_e818 + (((0.01f * sin(((_e805 * 18f) + (_e596 * 0.5f)))) * smoothstep(-0.08f, 0.12f, _e811)) + (_e814 * 0.1f)));
let _e820 = q_5[0u];
let _e821 = (_e820 + 0.11f);
let _e822 = (_e821 * 4.347826f);
let _e823 = clamp(_e822, 0f, 1f);
let _e835 = ((((0.019f * sqrt(clamp((_e823 * 9f), 0f, 1f))) * (1f - _e823)) * (1f + (0.5f * _e823))) + (0.016f * smoothstep(0.92f, 1f, _e823)));
let _e839 = q_5[1u];
param_137 = (abs(_e839) - _e835);
let _e842 = bcPx;
param_138 = _e842;
let _e843 = bcIn_f((&param_137), (&param_138));
let _e845 = (_e821 * 91.304344f);
let _e850 = given.uPhrase;
let _e862 = (0.28f + (_e850 * (0.4f + (1.3f * exp((-8f * pow(abs((fract((_e823 - (_e596 * 0.22f))) - 0.5f)), 2f)))))));
param_139 = 3i;
let _e863 = bcGlow_f((&param_139));
param_140 = 3i;
let _e869 = bcGlow_f((&param_140));
let _e873 = q_5[1u];
param_141 = length(vec2<f32>((((_e845 - clamp(floor(_e845), 1f, 18f)) - 0.5f) * 0.011f), (_e873 + (_e835 * 0.45f))));
param_142 = (0.0026f - (0.0013f * _e823));
let _e880 = bcLamp_f((&param_141), (&param_142));
let _e887 = vec2<f32>((-0.127f + (0.006f * sin((_e596 * 0.4f)))), -0.066f);
param_143 = 3i;
let _e888 = bcGlow_f((&param_143));
let _e889 = q_5;
param_144 = _e889;
param_145 = vec2<f32>(-0.1f, -0.01f);
param_146 = _e887;
param_147 = 0f;
param_148 = 0f;
let _e890 = bcCap_f((&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
param_149 = _e890;
param_150 = 0.0006f;
let _e891 = bcDot_f((&param_149), (&param_150));
let _e895 = q_5;
param_151 = length((_e895 - _e887));
param_152 = 0.0042f;
let _e898 = bcLamp_f((&param_151), (&param_152));
phi_6724_ = (((_e782 + ((vec3<f32>(0.006f, 0.014f, 0.022f) + ((_e863 * _e862) * 0.07f)) * ((smoothstep(0f, 0.03f, _e822) * step(_e822, 1f)) * _e843))) + ((_e869 * _e862) * _e880)) + (_e888 * ((0.28f * _e891) + ((0.5f + (1.2f * _e850)) * _e898))));
}
let _e904 = phi_6724_;
let _e905 = (*p_7);
let _e913 = (_e905 - vec2<f32>(((-0.36f + (0.5f * _e612)) + (0.95f * _e706)), (0.165f - (0.2f * _e706))));
q_5 = _e913;
let _e917 = (1f - smoothstep(0.45f, 1f, length((_e913 * vec2<f32>(2.5f, 8.695652f)))));
phi_6725_ = _e904;
if (_e917 > 0f) {
let _e919 = q_5;
g_1 = (_e919 * vec2<f32>(30f, 62f));
let _e921 = q_5[0u];
let _e926 = g_1[1u];
g_1[1u] = (_e926 + (1.2f * sin((_e921 * 8f))));
param_153 = (_e596 * 0.12f);
let _e929 = bcRun_f((&param_153));
let _e930 = g_1[1u];
let _e931 = floor(_e930);
let _e939 = g_1[0u];
g_1[0u] = (_e939 + (_e929 + (0.5f * (_e931 - (floor((_e931 / 2f)) * 2f)))));
let _e941 = g_1;
let _e942 = floor(_e941);
id_2 = _e942;
f_3 = ((_e941 - _e942) - vec2<f32>(0.5f, 0.5f));
let _e946 = id_2[0u];
let _e952 = id_2[1u];
param_154 = (vec2<f32>((_e946 - (floor((_e946 / 64f)) * 64f)), _e952) + vec2<f32>(7f, 7f));
let _e955 = hash22_f((&param_154));
h_4 = _e955;
let _e956 = f_3;
f_3 = ((_e956 - ((_e955 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.4f, 0.45f))) * vec2<f32>(0.033333335f, 0.016129032f));
let _e962 = h_4[1u];
let _e964 = (0.0085f + (0.004f * _e962));
let _e966 = f_3[0u];
let _e976 = h_4[0u];
let _e979 = q_5[0u];
let _e986 = f_3[1u];
param_155 = (abs(_e986) - (0.0026f * clamp((1f - (abs((_e966 + (0.2f * _e964))) / _e964)), 0f, 1f)));
let _e989 = bcPx;
param_156 = _e989;
let _e990 = bcIn_f((&param_155), (&param_156));
let _e991 = f_3[0u];
let _e995 = h_4[0u];
param_157 = 2i;
let _e1000 = bcGlow_f((&param_157));
let _e1002 = given.uTexture;
let _e1009 = f_3[1u];
phi_6725_ = (_e904 + ((vec3<f32>(0.02f, 0.05f, 0.06f) + (((_e1000 * (0.2f + (1.2f * _e1002))) * (0.4f + (0.9f * (0.5f + (0.5f * sin((((_e596 * 0.4f) + (_e976 * 30f)) + (_e979 * 12f)))))))) * smoothstep(-0.0015f, 0.001f, _e1009))) * ((_e990 * step(abs(_e991), _e964)) * smoothstep(0f, 0.3f, (_e917 - (0.75f * _e995))))));
}
let _e1016 = phi_6725_;
param_158 = (0.35f + (0.1f * sin((_e596 * 0.06f))));
let _e1021 = rot_f((&param_158));
let _e1022 = (*p_7);
let _e1024 = (_e1021 * (_e1022 - vec2<f32>(-0.02f, -0.2f)));
q_5 = _e1024;
let _e1025 = length(_e1024);
phi_6726_ = _e1016;
if (_e1025 < 0.22f) {
let _e1027 = q_5;
let _e1029 = length((_e1027 * vec2<f32>(1.3f, 0.95f)));
let _e1031 = q_5[1u];
let _e1032 = (_e1031 * 24.390244f);
let _e1038 = ((0.03f * sqrt(max((1f - (_e1032 * _e1032)), 0f))) + 0.0001f);
let _e1039 = q_5[0u];
let _e1041 = clamp((_e1039 / _e1038), -1f, 1f);
let _e1045 = floor(((asin(_e1041) * 1.923077f) + 0.5f));
let _e1054 = q_5[1u];
param_159 = (_e1029 - 0.039f);
param_160 = 0.001f;
let _e1067 = bcIn_f((&param_159), (&param_160));
param_161 = 4i;
let _e1068 = bcGlow_f((&param_161));
param_162 = (_e1029 - 0.0355f);
param_163 = 0.003f;
let _e1071 = bcIn_f((&param_162), (&param_163));
let _e1074 = given.uHits;
param_164 = 4i;
let _e1078 = bcGlow_f((&param_164));
let _e1088 = (0.05f + (0.13f * (1f - _e1074)));
let _e1089 = q_5[1u];
let _e1090 = q_5[0u];
let _e1092 = atan2(_e1089, (_e1090 + 0.00001f));
let _e1094 = (_e1092 * 2.8647888f);
let _e1095 = floor(_e1094);
param_165 = ((_e1095 - (floor((_e1095 / 18f)) * 18f)) + 3f);
let _e1101 = hash11_f((&param_165));
param_166 = 4i;
let _e1105 = bcGlow_f((&param_166));
let _e1110 = (fract(_e1094) - 0.5f);
param_167 = length(vec2<f32>(((_e1110 * 0.34906587f) * _e1025), (_e1025 - (_e1088 * (0.7f + (0.45f * _e1101))))));
param_168 = 0.0034f;
let _e1117 = bcLamp_f((&param_167), (&param_168));
let _e1120 = abs((_e1025 - _e1088));
phi_6726_ = ((_e1016 + (((((_e1068 * ((clamp((1f - ((abs((sin((_e1045 * 0.52f)) - _e1041)) * _e1038) * 454.54547f)), 0f, 1f) * (0.55f + (0.45f * sin(((_e1054 * 520f) + (_e1045 * 2f)))))) * (1f - smoothstep(0.6f, 0.95f, abs(_e1032))))) * _e1071) * (0.45f + (2.4f * _e1074))) + ((_e1078 * 0.06f) * (1f + (2f * _e1074)))) * _e1067)) + (((_e1105 + vec3<f32>(0.25f, 0.25f, 0.25f)) * smoothstep(0f, 0.25f, _e1074)) * (((1.2f * _e1117) + ((0.18f * exp((_e1120 * -60f))) * _e1074)) + ((0.35f * _e1074) * (exp(((-(_e1025) * _e1025) * 70f)) - 0.033f)))));
}
let _e1138 = phi_6726_;
G = vec2<f32>(13f, 17f);
let _e1139 = (*p_7);
let _e1141 = (*p_7)[1u];
let _e1143 = G[1u];
let _e1145 = floor((_e1141 * _e1143));
let _e1153 = floor(((_e1139 * vec2<f32>(13f, 17f)) + vec2<f32>((0.5f * (_e1145 - (floor((_e1145 / 2f)) * 2f))), 0f)));
id_3 = _e1153;
param_169 = (_e1153 + vec2<f32>(21f, 21f));
let _e1155 = hash22_f((&param_169));
h_5 = _e1155;
let _e1161 = id_3[1u];
let _e1176 = (((((_e1153 + vec2<f32>(0.5f, 0.5f)) + ((_e1155 - vec2<f32>(0.5f, 0.5f)) * 0.35f)) - vec2<f32>((0.5f * (_e1161 - (floor((_e1161 / 2f)) * 2f))), 0f)) * vec2<f32>(0.07692308f, 0.05882353f)) + (sin((vec2((_e596 * 0.09f)) + (_e1155 * 9f))) * 0.005f));
at = _e1176;
let _e1178 = at[0u];
let _e1182 = at[1u];
param_170 = vec2<f32>(((_e1178 * 0.58823526f) + 0.5f), (0.5f - _e1182));
let _e1185 = piece_f((&param_170));
pc_1 = _e1185;
let _e1187 = h_5[0u];
param_171 = (0.9f * (_e1187 - 0.5f));
let _e1190 = rot_f((&param_171));
let _e1191 = (*p_7);
q_5 = (_e1190 * (_e1191 - _e1176));
let _e1194 = q_5[0u];
let _e1195 = q_5[0u];
let _e1199 = h_5[1u];
let _e1203 = q_5[1u];
q_5[1u] = (_e1203 + (((_e1194 * _e1195) * 14f) * (_e1199 - 0.5f)));
let _e1205 = h_5[1u];
let _e1207 = floor((_e1205 * 3.9f));
let _e1208 = q_5[0u];
let _e1215 = pc_1[3u];
let _e1218 = given.uEnergy;
let _e1224 = given.uKeys;
let _e1226 = h_5[0u];
let _e1233 = (*many);
param_172 = (_e1153 + vec2<f32>(3.3f, 3.3f));
let _e1237 = hash21_f((&param_172));
let _e1240 = at[1u];
let _e1246 = pc_1[3u];
let _e1250 = pc_1[3u];
let _e1256 = q_5[0u];
let _e1259 = q_5[1u];
let _e1262 = h_5[0u];
let _e1264 = h_5[0u];
param_173 = length(vec2<f32>((_e1256 - (clamp(floor(((_e1208 * 133.33334f) + 0.5f)), -(_e1207), _e1207) * 0.0075f)), _e1259));
param_174 = (0.0011f + ((0.0017f * _e1262) * _e1264));
let _e1267 = bcDot_f((&param_173), (&param_174));
let _e1269 = (*p_7);
return (_e1138 + ((mix(vec3<f32>(0.35f, 0.8f, 1f), (_e1185.xyz / vec3(max(_e1246, 0.01f))), vec3(clamp((_e1250 * 3f), 0f, 1f))) * (((0.07f + ((1.5f * _e1215) * (0.6f + (0.9f * _e1218)))) + (_e1224 * clamp(sin(((_e596 * 2f) + (_e1226 * 40f))), 0f, 1f))) * (smoothstep(0f, 0.25f, ((0.34f + (0.5f * _e1233)) - _e1237)) * (1f - smoothstep(-0.05f, 0.28f, _e1240))))) * ((1.8f * _e1267) + (0.3f * pow(clamp((1f - (length((_e1269 - _e1176)) * 52.63158f)), 0f, 1f), 2f)))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e528 = (*x_1);
let _e530 = (clamp(_e528, 0f, 1f) * 15f);
let _e532 = i32(floor(_e530));
let _e535 = given.uBands[_e532];
let _e540 = given.uBands[min((_e532 + 1i), 15i)];
return mix(_e535, _e540, fract(_e530));
}
fn bcCliff_f(x_2: ptr<function, f32>, y: ptr<function, f32>, n_1: ptr<function, f32>, seed_1: ptr<function, f32>) -> f32 {
var param_175: f32;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
let _e535 = (*y);
let _e536 = (*n_1);
let _e539 = given.uTravel;
param_175 = (_e539 * 0.02f);
let _e541 = bcRun_f((&param_175));
let _e542 = ((_e535 * _e536) + _e541);
let _e543 = floor(_e542);
let _e544 = (_e542 - _e543);
let _e549 = (*seed_1);
param_176 = vec2<f32>((_e543 - (floor((_e543 / 64f)) * 64f)), _e549);
let _e551 = hash21_f((&param_176));
let _e552 = (_e543 + 1f);
let _e557 = (*seed_1);
param_177 = vec2<f32>((_e552 - (floor((_e552 / 64f)) * 64f)), _e557);
let _e559 = hash21_f((&param_177));
let _e560 = (*x_2);
let _e561 = (*n_1);
let _e573 = (*seed_1);
param_178 = vec2<f32>(_e573, (_e542 * 4f));
let _e576 = bcN_f((&param_178));
let _e579 = (*y);
let _e581 = (*seed_1);
return (((_e560 + ((0.55f / _e561) * mix(((0.2f * _e551) + (((_e551 * _e544) * _e544) * _e544)), (0.2f * _e559), smoothstep(0.86f, 1f, _e544)))) + (0.02f * _e576)) + (0.05f * sin(((_e579 * 4f) + _e581))));
}
fn bcWater_f(d_3: ptr<function, f32>) -> vec3<f32> {
let _e528 = (*d_3);
(*d_3) = max(_e528, 0f);
let _e530 = bcTop;
let _e531 = bcLoss;
let _e533 = (*d_3);
let _e535 = (*d_3);
let _e541 = bcDeep;
let _e542 = (*d_3);
return ((_e530 * exp(((-(_e531) * _e533) * (0.75f + (0.75f * _e535))))) + (_e541 * smoothstep(0.1f, 1f, _e542)));
}
fn bcCable_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_179: vec2<f32>;
var param_180: f32;
var hull: vec2<f32>;
var hq: vec2<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: i32;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var d_4: vec2<f32>;
var e_3: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var C_1: vec2<f32>;
var q_6: vec2<f32>;
var dir: vec2<f32>;
var nrm: vec2<f32>;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: i32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var j: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: i32;
var param_230: i32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: i32;
var param_241: f32;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var k_1: vec2<f32>;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var n_2: vec3<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var o: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var phi_6731_: vec3<f32>;
var phi_6727_: i32;
var phi_6730_: vec3<f32>;
var phi_6732_: vec3<f32>;
var phi_6728_: i32;
var phi_6729_: vec3<f32>;
var phi_6741_: vec3<f32>;
var phi_6737_: f32;
var phi_6749_: vec3<f32>;
var phi_6746_: f32;
var phi_6750_: vec3<f32>;
var phi_6747_: f32;
var phi_6744_: i32;
var phi_6748_: vec3<f32>;
var phi_6745_: f32;
var phi_6754_: vec3<f32>;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: f32;
var local_29: vec3<f32>;
var local_30: f32;
let _e653 = given.uOwn[2i];
let _e656 = given.uOwn[3i];
let _e659 = given.uOwn[4i];
let _e662 = given.uOwn[5i];
let _e665 = given.uOwn[6i];
let _e668 = given.uOwn[7i];
let _e670 = max(-(_e662), 0f);
let _e672 = given.uTime;
let _e674 = (*p_8)[1u];
let _e676 = max((0.5f - _e674), 0f);
let _e678 = (*p_8)[0u];
let _e680 = abs((_e678 - 0.28f));
let _e681 = (*p_8)[0u];
let _e684 = (*p_8)[1u];
param_179 = vec2<f32>(((_e681 * 2.2f) + 4f), (_e684 * 26f));
let _e687 = bcN_f((&param_179));
let _e695 = ((_e676 + ((0.026f * (_e687 - 0.5f)) * smoothstep(0f, 0.2f, _e676))) + ((0.05f * _e680) * _e680));
param_180 = _e695;
let _e696 = bcWater_f((&param_180));
hull = vec2<f32>(0.315f, 0.425f);
let _e697 = (*p_8);
let _e698 = (_e697 - vec2<f32>(0.315f, 0.425f));
hq = _e698;
let _e699 = (_e698 * vec2<f32>(3.2f, 7.5f));
let _e701 = hq[0u];
let _e711 = sin((_e672 * 0.07f));
param_181 = vec2<f32>(((((_e701 / (0.16f + _e676)) * 5f) + 20f) + (0.4f * sin((_e672 * 0.05f)))), (1f + (0.5f * _e711)));
let _e715 = bcN_f((&param_181));
let _e716 = (*p_8)[0u];
let _e719 = sin((_e672 * 0.11f));
let _e722 = (_e672 * 0.3f);
param_182 = _e722;
let _e723 = bcRun_f((&param_182));
param_183 = vec2<f32>(((_e716 * 11f) + _e719), ((_e676 * 60f) + _e723));
let _e726 = bcN_f((&param_183));
let _e727 = bcTop;
let _e736 = given.uHigh;
let _e749 = given.uPad;
let _e760 = ((_e696 + (_e727 * (((0.9f * exp(-(dot(_e699, _e699)))) * (0.7f + (0.5f * _e726))) + (((0.16f + (0.35f * _e736)) * smoothstep(0.6f, 0.95f, _e726)) * exp((_e676 * -18f)))))) * (1f + (((0.45f + (1.2f * _e749)) * (_e715 - 0.45f)) * exp(((_e676 * -3.2f) - (_e680 * 1.1f))))));
let _e761 = (*p_8)[0u];
let _e763 = (*p_8)[1u];
let _e766 = given.uTravel;
param_184 = (_e766 * 0.136f);
let _e768 = bcRun_f((&param_184));
param_185 = vec2<f32>((_e761 * 24f), ((_e763 * 34f) + _e768));
let _e771 = bcN_f((&param_185));
let _e775 = (*p_8)[0u];
param_186 = (((_e775 - 0.79f) + (0.3f * max(_e662, 0f))) - (0.5f * _e670));
let _e782 = (*p_8)[1u];
param_187 = _e782;
param_188 = 5f;
param_189 = 3f;
let _e783 = bcCliff_f((&param_186), (&param_187), (&param_188), (&param_189));
let _e786 = mix(_e760, (_e760 * (0.5f + (0.22f * _e771))), vec3(smoothstep(-0.01f, 0.012f, _e783)));
phi_6730_ = _e786;
if (_e665 < 0f) {
let _e795 = (*p_8)[0u];
let _e801 = (*p_8)[0u];
param_190 = vec2<f32>((_e801 * 9f), 3f);
let _e804 = bcN_f((&param_190));
let _e806 = ((((-0.6f + (0.12f * min((_e665 * -2f), 1f))) - (0.15f * _e665)) + (0.06f * sin(((_e795 * 2.6f) + 1.3f)))) + (0.04f * _e804));
param_191 = 0i;
let _e807 = bcGlow_f((&param_191));
let _e810 = given.uDrone;
let _e813 = ((_e807 * vec3<f32>(1.5f, 0.9f, 0.5f)) * (0.5f + (0.9f * _e810)));
let _e816 = (*p_8);
let _e818 = (*p_8);
param_192 = ((_e816 * 40f) + (_e818.yx * 26f));
let _e822 = bcN_f((&param_192));
let _e825 = (((_e760 * 0.6f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (0.4f + (1.1f * _e822)));
let _e826 = (*p_8)[1u];
let _e831 = (*p_8)[1u];
param_193 = (_e831 - _e806);
param_194 = 0.002f;
let _e833 = bcIn_f((&param_193), (&param_194));
phi_6731_ = mix(_e786, (_e825 * (1f - (1.6f * (_e806 - _e826)))), vec3(_e833));
phi_6727_ = 0i;
loop {
let _e837 = phi_6731_;
let _e839 = phi_6727_;
local_24 = _e837;
if (_e839 < 2i) {
let _e841 = f32(_e839);
let _e842 = (*p_8)[0u];
let _e845 = ((_e842 * 2.3255813f) + (0.45f * _e841));
let _e846 = floor(_e845);
param_195 = ((_e846 + 31f) + (7f * _e841));
let _e850 = hash11_f((&param_195));
let _e853 = (((_e845 - _e846) - 0.5f) * 0.43f);
let _e858 = (_e806 - (_e665 * (0.08f + ((0.34f * _e850) * _e850))));
let _e859 = (*p_8)[1u];
let _e861 = max((_e859 - _e858), 0f);
let _e862 = (*p_8)[1u];
let _e868 = (*p_8)[1u];
param_196 = vec2<f32>((_e868 * 30f), (_e846 * 3f));
let _e872 = bcN_f((&param_196));
let _e874 = ((0.013f + (0.028f * clamp(((_e858 - _e862) * 3f), 0f, 1f))) + (0.012f * _e872));
let _e876 = (0.02f + (0.34f * _e861));
let _e880 = (_e861 * 14f);
let _e890 = ((_e853 - ((0.3f * _e861) * _e861)) - ((0.04f * sin(((_e880 - (_e672 * 0.35f)) + (_e850 * 6f)))) * clamp((_e861 * 6f), 0f, 1f)));
param_197 = _e722;
let _e896 = bcRun_f((&param_197));
param_198 = vec2<f32>((((_e890 / _e876) * 2f) + (7f * _e846)), ((_e880 + 64f) - _e896));
let _e899 = bcN_f((&param_198));
let _e915 = (*p_8)[1u];
let _e927 = (_e813 * 0.3f);
let _e928 = (*p_8)[1u];
param_199 = (abs(_e853) - _e874);
param_200 = 0.0015f;
let _e936 = bcIn_f((&param_199), (&param_200));
let _e937 = (*p_8)[1u];
param_201 = (_e937 - _e858);
param_202 = 0.002f;
let _e939 = bcIn_f((&param_201), (&param_202));
let _e944 = (*p_8)[1u];
let _e947 = length(vec2<f32>(_e853, (_e858 - _e944)));
local_23 = (mix(mix(_e837, (((_e760 * 0.3f) + (_e813 * exp((_e861 * -9f)))) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(((((0.9f * exp((((-(_e890) * _e890) / (_e876 * _e876)) - (_e861 * 2.6f)))) * step(_e858, _e915)) * smoothstep(0.15f, 0.7f, _e899)) * -(_e665)))), ((_e825 * mix(0.5f, 1.6f, smoothstep(-(_e874), _e874, _e853))) + (_e927 * exp((-30f * (_e858 - _e928))))), vec3((_e936 * _e939))) - ((_e927 * _e665) * exp((_e947 * -26f))));
continue;
} else {
break;
}
continuing {
let _e1919 = local_23;
phi_6731_ = _e1919;
phi_6727_ = (_e839 + 1i);
}
}
let _e1923 = local_24;
phi_6730_ = _e1923;
}
let _e955 = phi_6730_;
phi_6729_ = _e955;
if (_e665 > 0f) {
phi_6732_ = _e955;
phi_6728_ = 0i;
loop {
let _e958 = phi_6732_;
let _e960 = phi_6728_;
local_26 = _e958;
if (_e960 < 7i) {
let _e962 = f32(_e960);
param_203 = (_e962 + 2f);
let _e964 = hash11_f((&param_203));
let _e969 = ((0.36f + (0.4f * _e964)) * min((_e665 * 1.6f), 1f));
let _e972 = (0.052f * _e969);
let _e974 = min((_e665 * 3f), 1f);
let _e975 = (*p_8);
let _e993 = ((_e975 - vec2<f32>(((-0.95f + (0.295f * _e962)) + (0.13f * step(3.5f, _e962))), (0.18f - (0.52f * fract(((_e962 * 0.382f) + 0.2f)))))) - vec2((0.004f * sin(((_e672 * 0.15f) + _e962)))));
d_4 = _e993;
let _e995 = d_4[0u];
let _e996 = (*p_8)[1u];
let _e998 = vec2<f32>(_e995, (_e996 - (0.44f + (0.03f * _e964))));
e_3 = _e998;
let _e1000 = d_4[0u];
param_204 = abs(_e1000);
param_205 = 0.0007f;
let _e1002 = bcDot_f((&param_204), (&param_205));
let _e1005 = d_4[1u];
let _e1009 = e_3[1u];
param_206 = (length(((_e998 * vec2<f32>(3.2f, 8f)) / vec2(_e969))) - 0.12f);
param_207 = 0.02f;
let _e1017 = bcIn_f((&param_206), (&param_207));
let _e1022 = d_4[1u];
let _e1024 = (-(_e1022) - _e972);
let _e1027 = ((0.3f * max(_e1024, 0f)) + 0.006f);
let _e1029 = given.uLevel;
param_208 = (_e962 * 0.16666667f);
let _e1033 = band_f((&param_208));
let _e1036 = (_e974 * ((0.55f + (0.6f * _e1029)) + (0.7f * _e1033)));
let _e1038 = d_4[0u];
let _e1039 = d_4[0u];
let _e1052 = length(_e993);
let _e1062 = d_4[1u];
param_209 = (_e1052 - _e972);
let _e1068 = bcPx;
param_210 = _e1068;
let _e1069 = bcIn_f((&param_209), (&param_210));
param_211 = length((_e993 + vec2<f32>(0f, (_e969 * 0.039f))));
param_212 = (0.004f * _e969);
let _e1078 = bcDot_f((&param_211), (&param_212));
local_25 = (mix((mix(_e958, (_e760 * 0.1f), vec3((_e974 * max((((0.8f * _e1002) * step(0f, _e1005)) * step(_e1009, 0f)), _e1017)))) + ((vec3<f32>(1f, 0.88f, 0.62f) * _e1036) * ((exp((vec3<f32>(9f, 6f, 6f) * -(_e1024))) * ((0.28f * max((1f - ((_e1038 * _e1039) / (_e1027 * _e1027))), 0f)) * step(0f, _e1024))) + vec3((0.1f * exp((_e1052 * -26f))))))), (_e760 * (0.5f + (1.1f * smoothstep((_e969 * -0.052f), _e972, _e1062)))), vec3(_e1069)) + ((vec3<f32>(1.6f, 1.25f, 0.7f) * _e1036) * _e1078));
continue;
} else {
break;
}
continuing {
let _e1926 = local_25;
phi_6732_ = _e1926;
phi_6728_ = (_e960 + 1i);
}
}
let _e1930 = local_26;
phi_6729_ = _e1930;
}
let _e1083 = phi_6729_;
let _e1085 = exp((-0.75f * _e653));
let _e1088 = (0.05f * max(-(_e653), 0f));
let _e1100 = ((vec2<f32>(0.36f, -0.02f) + vec2<f32>(_e1088, (_e1088 - (0.1f * max(_e653, 0f))))) + (vec2<f32>(sin((_e672 * 0.17f)), sin((_e672 * 0.13f))) * 0.004f));
C_1 = _e1100;
let _e1101 = (*p_8);
let _e1104 = ((_e1101 - _e1100) / vec2(_e1085));
let _e1105 = (_e1104 + vec2<f32>(0.36f, -0.02f));
q_6 = _e1105;
let _e1106 = bcPx;
let _e1107 = (_e1106 / _e1085);
let _e1111 = given.uCue;
let _e1117 = (((0.13f + (0.05f * _e719)) + ((1.7f * _e1111) * (1f - _e1111))) + (0.95f * _e670));
let _e1122 = vec2<f32>(-(cos(_e1117)), -(sin(_e1117)));
dir = _e1122;
let _e1124 = dir[1u];
let _e1127 = dir[0u];
let _e1128 = vec2<f32>(-(_e1124), _e1127);
nrm = _e1128;
let _e1130 = (_e1104 - (_e1122 * 0.054f));
let _e1131 = dot(_e1130, _e1122);
let _e1132 = dot(_e1130, _e1128);
let _e1133 = max(_e1131, 0f);
let _e1136 = given.uSpace;
let _e1143 = (0.01f + (((0.135f * _e1133) * (0.85f + (0.3f * _e1136))) * exp((0.75f * _e656))));
let _e1145 = given.uLevel;
let _e1149 = given.uMic;
let _e1155 = given.uTone;
let _e1158 = ((((0.75f + (0.5f * _e1145)) + (0.6f * _e1149)) + (0.5f * _e1111)) * (0.8f + (0.4f * _e1155)));
let _e1163 = max((1f - ((_e1132 * _e1132) / (_e1143 * _e1143))), 0f);
let _e1177 = ((((((vec3<f32>(1f, 0.92f, 0.7f) * exp((vec3<f32>(2.3f, 0.75f, 0.75f) * -(_e1133)))) * _e1163) * sqrt(_e1163)) * smoothstep(-0.004f, 0.012f, _e1131)) * _e1158) / vec3((1f + (4f * _e1133))));
let _e1179 = q_6[0u];
let _e1180 = (_e1179 + 1f);
let _e1194 = (((-0.055f - ((0.21f * _e1180) * _e1180)) + (((0.02f * _e1180) * _e1180) * sin(((_e672 * 0.15f) - (_e1180 * 2f))))) + (0.1f * max(_e656, 0f)));
let _e1202 = (_e1179 + 0.029999971f);
let _e1211 = mix((((0.3f * exp((1.1f * _e656))) * pow(max(-(_e1179), 0f), 0.8f)) + (0.035f * exp(((-400f * _e1202) * _e1202)))), -0.02f, max(abs(_e668), max(_e665, 0f)));
let _e1213 = q_6[1u];
let _e1216 = ((_e1213 - _e1194) / max(_e1211, 0.001f));
let _e1217 = q_6[1u];
let _e1224 = (smoothstep(-0.012f, 0.016f, (_e1211 - abs((_e1217 - _e1194)))) * (1f - smoothstep(0.98f, 1.06f, _e1180)));
phi_6741_ = _e1083;
if (_e1224 > 0f) {
let _e1231 = asin(clamp(_e1216, -1f, 1f));
let _e1243 = q_6[0u];
param_213 = vec2<f32>((_e1243 * 26f), (_e1231 * 9f));
let _e1247 = noise_f((&param_213));
let _e1248 = q_6[0u];
param_214 = vec2<f32>((_e1248 * 90f), (_e1231 * 22f));
let _e1252 = noise_f((&param_214));
let _e1256 = q_6[0u];
let _e1279 = (_e1180 * 26f);
param_215 = (floor(_e1279) + 70f);
let _e1286 = hash11_f((&param_215));
param_216 = 3i;
let _e1301 = bcGlow_f((&param_216));
param_217 = _e1180;
let _e1304 = band_f((&param_217));
let _e1308 = given.uPhrase;
param_218 = length(vec2<f32>(((fract(_e1279) - 0.5f) * 0.03846154f), (((_e1216 + 0.18f) - (0.05f * _e1286)) * _e1211)));
param_219 = (0.0008f + (0.0018f * smoothstep(0.05f, 0.14f, _e1211)));
let _e1318 = bcLamp_f((&param_218), (&param_219));
phi_6741_ = ((mix(_e1083, (_e760 * mix(0.5f, 0.75f, smoothstep(0.2f, 1f, _e1216))), vec3(((_e1224 * 0.9f) * exp(((-(_e1132) * _e1132) * 28f))))) + (((((_e1177 * _e1224) * 3.4f) * (((0.34f + (0.3f * _e1247)) + (0.16f * _e1252)) * mix(1f, (0.6f + (0.5f * smoothstep(-0.8f, 0.6f, sin((((_e1231 * 46f) + (2.2f * _e1247)) + (_e1256 * 4f)))))), smoothstep(0.05f, 0.3f, -(_e1216))))) * (0.15f + (0.85f * sqrt(max((1f - (_e1216 * _e1216)), 0f))))) * vec3<f32>(0.8f, 1f, 1.08f))) + ((((mix(vec3<f32>(0.4f, 0.85f, 1f), _e1301, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1224) * ((0.12f + (1.1f * _e1304)) + ((0.9f * _e1308) * exp((-30f * pow(abs((fract(((_e1180 * 0.8f) - (_e672 * 0.09f))) - 0.5f)), 2f)))))) * smoothstep(0.03f, 0.12f, _e1211)) * _e1318));
}
let _e1322 = phi_6741_;
phi_6749_ = _e1322;
phi_6746_ = _e1224;
if (_e668 < 0f) {
let _e1332 = (((-0.3f * _e668) * exp((0.45f * _e656))) * (1f - (0.035f * sin((_e672 * 0.42f)))));
param_220 = (-0.26f + (0.04f * sin((_e672 * 0.09f))));
let _e1337 = rot_f((&param_220));
j = ((_e1337 * (_e1104 + vec2<f32>(0.76f, -0.08f))) / vec2(max(_e1332, 0.0001f)));
let _e1344 = j[1u];
let _e1345 = (_e1344 * 1.25f);
let _e1346 = j[1u];
if (_e1346 > 0f) {
phi_6737_ = sqrt(max((1f - (_e1345 * _e1345)), 0.0001f));
} else {
phi_6737_ = (1f - ((_e1344 * 0.125f) * _e1345));
}
let _e1356 = phi_6737_;
let _e1358 = j[0u];
let _e1359 = (_e1358 / _e1356);
let _e1361 = asin(clamp(_e1359, -1f, 1f));
let _e1368 = ((-0.16f - (0.035f * cos((_e1361 * 12f)))) + ((0.05f * _e1359) * _e1359));
let _e1369 = j[1u];
let _e1371 = max((_e1368 - _e1369), 0f);
let _e1372 = j[0u];
param_221 = (abs(_e1372) - _e1356);
param_222 = 0.008f;
let _e1375 = bcIn_f((&param_221), (&param_222));
let _e1376 = j[1u];
param_223 = (_e1345 - 1f);
param_224 = 0.01f;
let _e1381 = bcIn_f((&param_223), (&param_224));
let _e1382 = ((_e1375 * smoothstep(-0.01f, 0.01f, (_e1376 - _e1368))) * _e1381);
let _e1383 = j[0u];
let _e1384 = j[1u];
let _e1392 = j[1u];
let _e1404 = ((_e1383 - (((0.16f * sin(((_e1384 * 2f) + _e722))) * clamp((_e1371 * 0.9f), 0f, 1f)) + (0.06f * sin(((_e1392 * 5.7f) + (_e672 * 0.5f)))))) / (1f + (0.35f * clamp((_e1371 * 0.36f), 0f, 1f))));
let _e1405 = (_e1404 * 13f);
let _e1406 = floor(_e1405);
param_225 = (_e1406 + 90f);
let _e1408 = hash11_f((&param_225));
param_226 = ((abs((((_e1405 - _e1406) - 0.5f) - (0.5f * (_e1408 - 0.5f)))) * _e1332) * 0.07692308f);
param_227 = 0.0008f;
let _e1417 = bcDot_f((&param_226), (&param_227));
let _e1429 = j[1u];
param_228 = vec2<f32>(((_e1404 * 7f) + 3f), ((_e1429 * 4.8f) + (_e672 * 0.12f)));
let _e1434 = bcN_f((&param_228));
param_229 = 1i;
let _e1443 = bcGlow_f((&param_229));
let _e1446 = (_e1443 * (0.75f + (1.1f * _e749)));
let _e1449 = ((_e1177 * 5f) + (_e760 * 0.5f));
let _e1450 = j[1u];
let _e1465 = (_e1322 + (((((_e1446 * 0.34f) + (_e1449 * 0.35f)) * ((_e1417 * step(abs(_e1404), 0.97f)) * (1f - smoothstep(0.4f, 1f, (_e1371 / (1f + (1.8f * _e1408))))))) + (((_e1446 * 0.2f) + (_e1449 * 0.3f)) * (exp((((-(_e1404) * _e1404) * 8.6f) - (_e1371 * 1.5f))) * smoothstep(0.35f, 0.8f, _e1434)))) * (step(_e1450, (_e1368 + 0.06f)) * (1f - _e1382))));
let _e1468 = j[1u];
let _e1472 = j[1u];
let _e1475 = (((smoothstep(0.55f, 1f, abs(_e1359)) * step(0f, _e1468)) + 1f) - smoothstep(0f, 0.1f, (_e1472 - _e1368)));
let _e1482 = (1f - smoothstep(0f, 0.16f, abs((fract(((_e1361 * 5.1f) + 0.5f)) - 0.5f))));
let _e1483 = j[1u];
let _e1485 = ((_e1483 - 0.22f) * 1.5f);
let _e1493 = j[0u];
let _e1494 = j[0u];
param_230 = 3i;
let _e1511 = bcGlow_f((&param_230));
param_231 = clamp(((_e1361 * 0.31830987f) + 0.5f), 0f, 1f);
let _e1517 = band_f((&param_231));
let _e1528 = j[1u];
param_232 = length((vec2<f32>(((sin(((floor((_e1361 * 7f)) + 0.5f) * 0.14285715f)) - _e1359) * _e1356), ((_e1528 - _e1368) - 0.04f)) * _e1332));
param_233 = (-0.0032f * _e668);
let _e1535 = bcLamp_f((&param_232), (&param_233));
phi_6749_ = ((mix(_e1465, (_e1465 * 0.72f), vec3(_e1382)) + (((_e1446 * (((0.1f + (0.22f * _e1475)) + (0.18f * _e1482)) + (0.3f * exp((-6.2f * ((_e1493 * _e1494) + (_e1485 * _e1485))))))) + (_e1449 * ((0.15f + (0.3f * _e1475)) + (0.14f * _e1482)))) * _e1382)) + ((((_e1511 + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e1382) * (0.35f + (1.3f * _e1517))) * _e1535));
phi_6746_ = max(_e1224, _e1382);
}
let _e1540 = phi_6749_;
let _e1542 = phi_6746_;
phi_6748_ = _e1540;
phi_6745_ = _e1542;
if (_e668 > 0f) {
phi_6750_ = _e1540;
phi_6747_ = _e1542;
phi_6744_ = 0i;
loop {
let _e1545 = phi_6750_;
let _e1547 = phi_6747_;
let _e1549 = phi_6744_;
local_29 = _e1545;
local_30 = _e1547;
if (_e1549 < 2i) {
let _e1551 = f32(_e1549);
let _e1552 = q_6[0u];
let _e1555 = clamp(((_e1552 + 1.05f) * 1.0526316f), 0f, 1f);
let _e1556 = (_e1555 - 0.6f);
let _e1560 = (0.03f * _e1551);
let _e1561 = ((-0.4f + ((0.22f * _e1556) * _e1556)) + _e1560);
let _e1574 = q_6[1u];
let _e1577 = ((_e1574 - _e1561) / max(((((0.52f - (0.06f * _e1551)) * _e668) * exp((0.3f * _e656))) * sin((3.1415927f * sqrt(((_e1555 * 0.97f) + 0.01f))))), 0.001f));
let _e1578 = q_6[0u];
let _e1585 = ((((_e1578 - ((0.1f * _e1577) * _e1577)) + (0.15f * _e1577)) - _e1560) * 12.048193f);
let _e1589 = floor(_e1585);
param_234 = (_e1589 + 8f);
let _e1591 = hash11_f((&param_234));
let _e1594 = ((0.011f - (0.007f * clamp(_e1577, 0f, 1f))) * (0.8f + (0.4f * _e1591)));
let _e1598 = (abs(((_e1585 - _e1589) - 0.5f)) * 0.083f);
param_235 = (_e1598 - _e1594);
param_236 = 0.0015f;
let _e1600 = bcIn_f((&param_235), (&param_236));
param_237 = (_e1589 + 3f);
let _e1604 = hash11_f((&param_237));
let _e1610 = q_6[1u];
let _e1618 = q_6[0u];
param_238 = ((abs((_e1610 - _e1561)) - (0.02f * min((6f - (6f * _e1555)), 1f))) - (0.006f * sin((_e1618 * 150f))));
param_239 = 0.002f;
let _e1623 = bcIn_f((&param_238), (&param_239));
let _e1628 = ((max(((_e1600 * step(0f, _e1577)) * step(_e1577, (1f - (0.3f * step(0.8f, _e1604))))), _e1623) * step(0.001f, _e1555)) * step(_e1555, 0.999f));
param_240 = 3i;
let _e1637 = bcGlow_f((&param_240));
param_241 = _e1555;
let _e1638 = band_f((&param_241));
param_242 = (_e1105 * 70f);
let _e1656 = noise_f((&param_242));
local_27 = mix(_e1545, ((((((((_e760 * 1.1f) + (_e1177 * 3f)) + (vec3<f32>(0.3f, 0.28f, 0.22f) * exp((-2.6f * length(_e1130))))) + (_e1637 * (0.03f + ((0.35f * _e1638) * exp((-9f * fract(((_e1577 * 0.5f) - (_e672 * 0.06f))))))))) * (1f - (0.55f * clamp((_e1598 / _e1594), 0f, 1f)))) * (0.6f + (0.5f * _e1656))) * (1f - (0.45f * _e1551))) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3(_e1628));
local_28 = max(_e1547, (_e1628 * 0.8f));
continue;
} else {
break;
}
continuing {
let _e1937 = local_27;
phi_6750_ = _e1937;
let _e1940 = local_28;
phi_6747_ = _e1940;
phi_6744_ = (_e1549 + 1i);
}
}
let _e1944 = local_29;
phi_6748_ = _e1944;
let _e1947 = local_30;
phi_6745_ = _e1947;
}
let _e1670 = phi_6748_;
let _e1672 = phi_6745_;
param_243 = (_e672 * 0.03f);
let _e1680 = bcRun_f((&param_243));
param_244 = vec2<f32>(((_e1131 * 7f) - (0.3f * _e711)), ((_e1132 * 22f) + _e1680));
let _e1683 = bcN_f((&param_244));
let _e1693 = length(_e1130);
let _e1705 = (0.5f * _e659);
let _e1708 = given.uTexture;
let _e1710 = ((0.5f + _e1705) + (0.18f * _e1708));
let _e1711 = exp(_e1705);
let _e1712 = (*p_8);
param_245 = (_e1712 + vec2<f32>(3f, 3f));
param_246 = 46f;
param_247 = (_e766 * 0.007f);
param_248 = 1f;
param_249 = (0.0016f * _e1711);
param_250 = _e1710;
let _e1716 = bcSpecks_f((&param_245), (&param_246), (&param_247), (&param_248), (&param_249), (&param_250));
let _e1718 = (*p_8);
param_251 = (_e1718 + vec2<f32>(5f, 5f));
param_252 = 30f;
param_253 = (_e766 * 0.0112000005f);
param_254 = 2f;
param_255 = (0.0021f * _e1711);
param_256 = _e1710;
let _e1722 = bcSpecks_f((&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256));
let _e1725 = (*p_8);
param_257 = (_e1725 + vec2<f32>(7f, 7f));
param_258 = 19f;
param_259 = (_e766 * 0.016800001f);
param_260 = 3f;
param_261 = (0.0028f * _e1711);
param_262 = _e1710;
let _e1729 = bcSpecks_f((&param_257), (&param_258), (&param_259), (&param_260), (&param_261), (&param_262));
let _e1732 = (*p_8);
param_263 = (_e1732 + vec2<f32>(9f, 9f));
param_264 = 8f;
param_265 = (_e766 * 0.026600001f);
param_266 = 4f;
param_267 = (0.005f * _e1711);
param_268 = ((0.75f * _e1710) + 0.1f);
let _e1738 = bcSpecks_f((&param_263), (&param_264), (&param_265), (&param_266), (&param_267), (&param_268));
let _e1746 = (*p_8);
param_269 = _e1746;
param_270 = _e659;
let _e1747 = bcLife_f((&param_269), (&param_270));
let _e1757 = given.uEnergy;
let _e1763 = C_1[1u];
let _e1766 = (_e1763 + (_e1085 * 0.0756f));
let _e1767 = (*p_8)[1u];
let _e1770 = hull[1u];
let _e1773 = clamp(((_e1767 - _e1766) / (_e1770 - _e1766)), 0f, 1f);
let _e1775 = C_1[0u];
let _e1777 = hull[0u];
let _e1784 = (*p_8)[0u];
param_271 = abs((_e1784 - (mix(_e1775, (_e1777 + 0.012f), _e1773) - (0.01f * sin((3.1415927f * _e1773))))));
param_272 = (0.0013f * mix(_e1085, 0.6f, _e1773));
let _e1789 = bcDot_f((&param_271), (&param_272));
let _e1791 = (*p_8)[1u];
let _e1794 = (*p_8)[1u];
let _e1795 = hull[1u];
let _e1807 = hq[0u];
let _e1809 = hq[1u];
param_273 = (length(vec2<f32>(_e1807, (abs(_e1809) + 0.135f))) - 0.1495f);
let _e1815 = bcPx;
param_274 = _e1815;
let _e1816 = bcIn_f((&param_273), (&param_274));
let _e1818 = mix(mix(((((_e1670 + ((_e1177 * (exp((0.7f * _e659)) * (0.34f + (0.45f * _e1683)))) * (1f - (0.75f * _e1672)))) + ((vec3<f32>(1f, 0.86f, 0.6f) * _e1158) * ((0.35f * exp((_e1693 * -24f))) + (0.05f * exp((_e1693 * -6f)))))) + ((((_e760 * 0.55f) + vec3<f32>(0.02f, 0.035f, 0.05f)) + (_e1177 * 5.5f)) * ((((0.35f * _e1716) + (0.55f * _e1722)) + (0.8f * _e1729)) + _e1738))) + (((_e1747 * (1f - (0.6f * _e1672))) * (1f - (0.45f * max(-(_e659), 0f)))) * (0.75f + (0.5f * _e1757)))), mix(vec3<f32>(0.16f, 0.2f, 0.2f), (_e760 * 0.12f), vec3(smoothstep(0f, 0.5f, _e1773))), vec3((((_e1789 * smoothstep((_e1766 - 0.004f), _e1766, _e1791)) * step(_e1794, _e1795)) * 0.9f))), ((_e760 * 0.02f) + vec3<f32>(0f, 0.004f, 0.007f)), vec3(_e1816));
k_1 = _e1104;
let _e1819 = length(_e1104);
phi_6754_ = _e1818;
if (_e1819 < 0.0972f) {
param_275 = (_e695 * 0.75f);
let _e1822 = bcWater_f((&param_275));
let _e1824 = ((_e1822 * 1.5f) + vec3<f32>(0.02f, 0.03f, 0.04f));
let _e1826 = k_1[0u];
let _e1829 = k_1[1u];
param_276 = vec2<f32>(abs(_e1826), _e1829);
param_277 = vec2<f32>(0.036f, -0.062f);
param_278 = vec2<f32>(0.022f, -0.045f);
param_279 = 0.0026f;
param_280 = 0.0026f;
let _e1831 = bcCap_f((&param_276), (&param_277), (&param_278), (&param_279), (&param_280));
param_281 = min(_e1831, (abs((length((_e1104 - vec2<f32>(0f, 0.06588f))) - 0.008f)) - 0.0026f));
param_282 = _e1107;
let _e1840 = bcIn_f((&param_281), (&param_282));
let _e1843 = (_e1104 * vec2<f32>(18.518518f, 18.518518f));
let _e1846 = vec3<f32>(_e1843.x, _e1843.y, 0f);
n_2 = _e1846;
let _e1847 = _e1846.xy;
n_2[2u] = sqrt(max((1f - dot(_e1847, _e1847)), 0f));
let _e1854 = n_2[1u];
let _e1856 = (0.5f + (0.5f * _e1854));
param_283 = (_e1104 * 120f);
let _e1862 = noise_f((&param_283));
let _e1867 = n_2;
param_284 = (_e1819 - 0.054f);
param_285 = _e1107;
let _e1874 = bcIn_f((&param_284), (&param_285));
let _e1880 = vec2<f32>((dot(_e1104, _e1122) - 0.03348f), dot(_e1104, _e1128));
o = _e1880;
let _e1884 = (length(((_e1880 - vec2<f32>(0.0025f, 0f)) * vec2<f32>(1.4f, 1f))) - 0.0165f);
let _e1886 = o[1u];
let _e1888 = nrm[1u];
let _e1891 = o[0u];
let _e1892 = dir[1u];
param_286 = (length((_e1880 * vec2<f32>(1.35f, 1f))) - 0.0245f);
param_287 = _e1107;
let _e1902 = bcIn_f((&param_286), (&param_287));
param_288 = _e1884;
param_289 = _e1107;
let _e1912 = bcIn_f((&param_288), (&param_289));
phi_6754_ = mix(mix(mix(mix(_e1818, ((_e1824 * 0.16f) + vec3<f32>(0.006f, 0.006f, 0.006f)), vec3(_e1840)), (((_e1824 * (0.1f + ((0.8f * _e1856) * _e1856))) * (0.7f + (0.5f * _e1862))) + ((_e1824 * 0.9f) * pow(clamp(dot(_e1867, vec3<f32>(-0.25f, 0.8f, 0.546f)), 0f, 1f), 18f))), vec3(_e1874)), (_e1824 * (0.22f + (0.5f * smoothstep(-0.02f, 0.02f, ((_e1886 * _e1888) + (_e1891 * _e1892)))))), vec3(_e1902)), ((vec3<f32>(2.6f, 2.1f, 1.25f) * (0.7f + (0.5f * _e1158))) * (1f - (0.35f * smoothstep(-0.012f, 0f, _e1884)))), vec3(_e1912));
}
let _e1916 = phi_6754_;
return _e1916;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var phi_6865_: vec3<f32>;
let _e533 = given.uRes[1u];
bcPx = (0.7f / _e533);
let _e536 = given.uVar;
let _e541 = given.uRes[0u];
let _e547 = (*p_9)[0u];
(*p_9)[0u] = (_e547 + ((0.22f - (0.32f * _e536)) * (1f - smoothstep(0.6f, 1.3f, (_e541 / _e533)))));
let _e551 = given.uOwn[0i];
let _e554 = given.uOwn[1i];
let _e559 = max(-(_e554), 0f);
let _e560 = max(_e554, 0f);
let _e561 = vec3(max(-(_e551), 0f));
let _e563 = vec3(max(_e551, 0f));
bcTop = (mix(mix(vec3<f32>(0.55f, 1.5f, 1.4f), vec3<f32>(0.95f, 1.3f, 0.85f), _e561), vec3<f32>(1.9f, 1.05f, 0.8f), _e563) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.14f, 0.2f, 0.3f), vec3(_e560)));
let _e571 = given.uDrone;
let _e580 = given.uOwn[4i];
bcLoss = (mix(mix(vec3<f32>(14f, 5f, 2.9f), vec3<f32>(8f, 3.5f, 5f), _e561), vec3<f32>(4f, 5.2f, 3.3f), _e563) * exp(((((0.14f - (0.3f * _e571)) - (0.75f * _e559)) + (0.6f * _e560)) + (0.3f * _e580))));
bcDeep = (mix(mix(vec3<f32>(0.0065f, 0.0015f, 0.0085f), vec3<f32>(0.002f, 0.007f, 0.004f), _e561), vec3<f32>(0.013f, 0.001f, 0.01f), _e563) * (1f + (2f * _e559)));
if (_e536 < 0.5f) {
let _e591 = (*p_9);
param_290 = _e591;
let _e592 = bcCable_f((&param_290));
phi_6865_ = _e592;
} else {
let _e593 = (*p_9);
param_291 = _e593;
let _e594 = bcRim_f((&param_291));
phi_6865_ = _e594;
}
let _e596 = phi_6865_;
param_292 = _e596;
let _e597 = screenOf_f((&param_292));
return _e597;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_293: f32;
var phi_6866_: f32;
let _e531 = given.uStand[0u];
param_293 = _e531;
let _e532 = rot_f((&param_293));
let _e533 = (*p_10);
(*p_10) = (_e532 * _e533);
let _e537 = given.uBend[0u];
if (_e537 > 1.5f) {
let _e539 = (6.2831855f / _e537);
let _e540 = (*p_10);
let _e541 = length(_e540);
if (_e541 > 0.00001f) {
let _e544 = (*p_10)[1u];
let _e546 = (*p_10)[0u];
phi_6866_ = atan2(_e544, _e546);
} else {
phi_6866_ = 0f;
}
let _e549 = phi_6866_;
let _e556 = abs(((_e549 - (floor((_e549 / _e539)) * _e539)) - (3.1415927f / _e537)));
(*p_10) = (vec2<f32>(cos(_e556), sin(_e556)) * _e541);
}
let _e563 = given.uBend[1u];
let _e565 = (*p_10);
let _e566 = (*p_10);
let _e571 = (*p_10);
(*p_10) = (_e571 * max(0.2f, (1f + ((0.55f * _e563) * dot(_e565, _e566)))));
let _e575 = given.uBend[2u];
let _e578 = (*p_10)[1u];
let _e581 = given.uTime;
let _e585 = (*p_10)[1u];
let _e593 = (*p_10)[0u];
let _e598 = (*p_10)[0u];
let _e607 = (*p_10);
(*p_10) = (_e607 + (vec2<f32>((sin(((_e578 * 9f) + (_e581 * 0.53f))) + (0.6f * sin(((_e585 * 21f) - (_e581 * 0.71f))))), (sin(((_e593 * 8f) - (_e581 * 0.47f))) + (0.6f * sin(((_e598 * 19f) + (_e581 * 0.67f)))))) * (0.02f * _e575)));
let _e609 = (*p_10);
let _e612 = given.uStand[3u];
let _e616 = given.uStand;
return ((_e609 / vec2(_e612)) + _e616.yz);
}
fn main_1() {
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var param_298: vec3<f32>;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec2<f32>;
var phi_6719_: vec2<f32>;
var phi_6720_: vec3<f32>;
let _e536 = gl_FragCoord_1[0u];
let _e539 = given.uRes[1u];
let _e541 = gl_FragCoord_1[1u];
let _e543 = gl_FragCoord_1;
let _e548 = vec4<f32>(_e536, (_e539 - _e541), _e543.z, _e543.w).xy;
let _e550 = given.uRes;
let _e554 = ((_e548 - (_e550 * 0.5f)) / vec2(_e539));
let _e556 = given.uSize;
let _e559 = (_e554 / vec2((0.5f + _e556)));
let _e561 = given.uWorld;
let _e562 = (_e561 > 0.5f);
phi_6719_ = _e559;
if _e562 {
param_294 = _e559;
let _e563 = worldStand_f((&param_294));
phi_6719_ = _e563;
}
let _e565 = phi_6719_;
param_295 = _e565;
let _e566 = render_f((&param_295));
let _e567 = max(_e566, vec3<f32>(0f, 0f, 0f));
phi_6720_ = _e567;
if _e562 {
param_296 = _e567;
param_297 = _e554;
let _e568 = worldColour_f((&param_296), (&param_297));
phi_6720_ = _e568;
}
let _e570 = phi_6720_;
param_298 = _e570;
let _e572 = given.uHue;
param_299 = _e572;
let _e573 = hueShift_f((&param_298), (&param_299));
param_300 = _e573;
let _e574 = grade_f((&param_300));
let _e576 = given.uTime;
param_301 = (_e548 + vec2((fract(_e576) * 91.7f)));
let _e581 = hash21_f((&param_301));
let _e586 = clamp((_e574 + vec3(((_e581 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e586.x, _e586.y, _e586.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
