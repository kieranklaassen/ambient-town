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
var<private> ocHz: f32;
var<private> ocSunAt: vec2<f32>;
var<private> ocLow: vec3<f32>;
var<private> ocTop: vec3<f32>;
var<private> ocMist: vec3<f32>;
var<private> ocSun: vec3<f32>;
var<private> ocK: f32;
var<private> ocR: f32;
var<private> ocSide: f32;
var<private> ocV: vec2<f32>;
var<private> ocBend: f32;
var<private> ocForm: f32;
var<private> ocWood: f32;
var<private> ocH: f32;
var<private> ocPx: f32;
var<private> ocDay: vec3<f32>;
var<private> ocWet: f32;
var<private> ocGold: f32;
var<private> ocCold: f32;
var<private> ocPoint: vec3<f32>;
var<private> ocHour: f32;
var<private> ocHigh: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e502 = (*p);
(*p) = fract((_e502 * vec2<f32>(105.354f, 406.228f)));
let _e505 = (*p);
let _e506 = (*p);
let _e509 = (*p);
(*p) = (_e509 + vec2(dot(_e505, (_e506 + vec2<f32>(47.04f, 47.04f)))));
let _e513 = (*p)[0u];
let _e515 = (*p)[1u];
return fract((_e513 * _e515));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e502 = (*c);
let _e510 = (*c)[2u];
let _e514 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e502.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e514)) * _e510);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e504 = (*c_1);
let _e509 = (*c_1);
let _e515 = (*c_1)[2u];
let _e517 = (*c_1)[1u];
let _e520 = mix(vec4<f32>(_e504.z, _e504.y, -1f, 0.6666667f), vec4<f32>(_e509.y, _e509.z, 0f, -0.33333334f), vec4(step(_e515, _e517)));
q = _e520;
let _e523 = (*c_1)[0u];
let _e528 = (*c_1)[0u];
let _e533 = q[0u];
let _e534 = (*c_1)[0u];
r = mix(vec4<f32>(_e520.x, _e520.y, _e520.w, _e523), vec4<f32>(_e528, _e520.y, _e520.z, _e520.x), vec4(step(_e533, _e534)));
let _e539 = r[0u];
let _e541 = r[3u];
let _e543 = r[1u];
let _e545 = (_e539 - min(_e541, _e543));
let _e547 = r[2u];
let _e548 = r[3u];
let _e549 = r[1u];
let _e556 = r[0u];
let _e559 = r[0u];
return vec3<f32>(abs((_e547 + ((_e548 - _e549) / ((6f * _e545) + 0.000001f)))), (_e545 / (_e556 + 0.000001f)), _e559);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7485_: bool;
let _e506 = given.uCalm;
let _e507 = (_e506 <= 0f);
phi_7485_ = _e507;
if _e507 {
let _e509 = given.uPull;
phi_7485_ = (_e509 <= 0f);
}
let _e512 = phi_7485_;
if _e512 {
let _e513 = (*c_2);
return _e513;
}
let _e514 = (*c_2);
param = _e514;
let _e515 = gradeToHsv_f((&param));
h = _e515;
let _e517 = given.uArcMid;
let _e519 = given.uArcWide;
let _e521 = h[0u];
let _e529 = h[1u];
let _e532 = h[2u];
param_1 = vec3<f32>(fract((_e517 + (_e519 * sin((6.2831855f * (_e521 - 0.32f)))))), (_e529 * 0.9f), _e532);
let _e534 = gradeToRgb_f((&param_1));
let _e535 = (*c_2);
let _e537 = given.uPull;
(*c_2) = mix(_e535, _e534, vec3(_e537));
let _e540 = (*c_2);
let _e542 = (*c_2);
(*c_2) = mix(_e542, vec3(dot(_e540, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e506));
let _e546 = min(_e506, 0.5f);
let _e547 = (*c_2);
return ((_e547 * (1f - (0.2f * _e546))) + vec3((0.024f * _e546)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e503 = (*turn);
let _e504 = (_e503 * 6.2831855f);
let _e505 = cos(_e504);
let _e506 = (*c_3);
let _e508 = (*c_3);
let _e513 = (*c_3);
return (((_e506 * _e505) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e508) * sin(_e504))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e513)) * (1f - _e505)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e502 = (*c_4);
return dot(_e502, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8323_: f32;
var phi_8324_: vec3<f32>;
var phi_8325_: f32;
let _e506 = (*c_5);
let _e510 = given.uTouch[0u];
(*c_5) = (min(_e506, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e510)));
let _e514 = (*c_5);
let _e517 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e514, vec3((1f + (select(1.1f, 0.7f, (_e517 < 0f)) * _e517)))), vec3<f32>(0f, 0f, 0f));
let _e525 = (*c_5);
param_2 = _e525;
let _e526 = worldLight_f((&param_2));
let _e529 = given.uTouch[3u];
phi_8323_ = _e526;
if (_e529 > 0f) {
let _e531 = (*c_5);
(*c_5) = max((_e531 + vec3((_e529 * (1f - (2f * min(_e526, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e539 = (*c_5);
param_3 = _e539;
let _e540 = worldLight_f((&param_3));
phi_8323_ = _e540;
}
let _e542 = phi_8323_;
let _e544 = given.uToned;
if (_e544 > 0f) {
let _e546 = clamp(_e542, 0f, 1f);
if (_e546 < 0.5f) {
let _e550 = given.uTones[0i];
let _e553 = given.uTones[1i];
phi_8324_ = mix(_e550, _e553, vec3(smoothstep(0f, 0.5f, _e546)));
} else {
let _e559 = given.uTones[1i];
let _e562 = given.uTones[2i];
phi_8324_ = mix(_e559, _e562, vec3(smoothstep(0.5f, 1f, _e546)));
}
let _e567 = phi_8324_;
let _e568 = (*c_5);
(*c_5) = mix(_e568, _e567, vec3(_e544));
}
let _e571 = (*c_5);
param_4 = _e571;
let _e572 = worldLight_f((&param_4));
let _e574 = (*c_5);
let _e577 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e572), _e574, vec3((1f + (select(1.2f, 1f, (_e577 < 0f)) * _e577)))), vec3<f32>(0f, 0f, 0f));
let _e587 = given.uMist[3u];
if (_e587 > 0f) {
let _e590 = (*p_1)[1u];
let _e592 = clamp((0.5f + _e590), 0f, 1f);
let _e594 = given.uMistFrom;
if (_e594 < 0f) {
phi_8325_ = mix(1f, (1f - _e592), -(_e594));
} else {
phi_8325_ = mix(1f, _e592, _e594);
}
let _e601 = phi_8325_;
let _e602 = (*c_5);
let _e604 = given.uMist;
(*c_5) = mix(_e602, _e604.xyz, vec3(clamp((_e587 * mix(1f, (1.4f * _e601), abs(_e594))), 0f, 1f)));
}
let _e613 = (*c_5);
let _e615 = given.uEdge;
let _e616 = (*p_1);
return (_e613 * (1f - (_e615 * smoothstep(0.3f, 1.05f, length((_e616 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ocUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e504 = (*x);
let _e505 = (*a);
let _e507 = (*b);
let _e508 = (*a);
(*x) = clamp(((_e504 - _e505) / (_e507 - _e508)), 0f, 1f);
let _e512 = (*x);
let _e513 = (*x);
let _e515 = (*x);
return ((_e512 * _e513) * (3f - (2f * _e515)));
}
fn ocIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e506 = (*w);
let _e508 = (*w);
param_5 = _e508;
param_6 = -(_e506);
let _e509 = (*d);
param_7 = _e509;
let _e510 = ocUp_f((&param_5), (&param_6), (&param_7));
return _e510;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e502 = (*n);
return fract((sin((_e502 * 127.1f)) * 43758.547f));
}
fn ocBirds_f(c_6: ptr<function, vec3<f32>>, p_2: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var phi_7662_: i32;
let _e511 = given.uKeys;
if (_e511 < 0.01f) {
let _e513 = (*c_6);
return _e513;
}
phi_7662_ = 0i;
loop {
let _e515 = phi_7662_;
if (_e515 < 5i) {
let _e517 = f32(_e515);
let _e519 = (0.016f - (0.0015f * _e517));
let _e520 = (*p_2);
let _e522 = given.uTime;
param_8 = (_e517 + 2f);
let _e531 = hash11_f((&param_8));
let _e539 = ((_e520 - vec2<f32>((1.3f - (2.6f * fract((((_e522 * 0.009f) + 0.37f) + (0.19f * _e517))))), (((0.11f * _e531) + (0.02f * _e517)) - 0.06f))) / vec2(_e519));
q_1 = _e539;
let _e544 = (0.5f * sin(((_e522 * 2.1f) + (_e517 * 1.9f))));
let _e546 = q_1[0u];
let _e547 = abs(_e546);
let _e549 = q_1[1u];
let _e563 = ocPx;
param_9 = (abs(((_e549 - (_e544 * _e547)) + ((((0.35f + (0.6f * abs(_e544))) * _e547) * _e547) * 0.7f))) - (0.16f * (1f - _e547)));
param_10 = (_e563 / _e519);
let _e565 = ocIn_f((&param_9), (&param_10));
let _e571 = ocPx;
param_11 = (length((_e539 * vec2<f32>(0.6f, 1f))) - 0.2f);
param_12 = (_e571 / _e519);
let _e573 = ocIn_f((&param_11), (&param_12));
let _e575 = (*c_6);
let _e576 = (*tint);
(*c_6) = mix(_e575, _e576, vec3((max((_e565 * step(_e547, 1f)), _e573) * _e511)));
continue;
} else {
break;
}
continuing {
phi_7662_ = (_e515 + 1i);
}
}
let _e581 = (*c_6);
return _e581;
}
fn ocShoots_f(a_1: ptr<function, f32>, r_1: ptr<function, f32>, n_1: ptr<function, f32>, r0_: ptr<function, f32>, len: ptr<function, f32>, thick: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
var param_15: f32;
var phi_8113_: f32;
let _e510 = (*a_1);
let _e511 = (*n_1);
let _e513 = (*r_1);
let _e515 = (*n_1);
let _e519 = (*r_1);
let _e521 = ((_e510 * _e511) + ((1.3f * sin(((_e513 * 9f) + _e515))) * _e519));
let _e522 = floor(_e521);
let _e523 = (*n_1);
param_13 = (_e522 + (_e523 * 3f));
let _e526 = hash11_f((&param_13));
let _e527 = (*len);
let _e531 = (*r_1);
let _e532 = (*r0_);
let _e534 = ((_e531 - _e532) / (_e527 * (0.45f + (0.55f * _e526))));
let _e541 = (*r_1);
let _e543 = (*n_1);
let _e548 = (*r_1);
if (((_e534 < 0f) || (_e534 > 1f)) || (_e548 < 0.01f)) {
phi_8113_ = 0f;
} else {
let _e551 = (*thick);
param_14 = (((abs((((_e521 - _e522) - 0.5f) + (0.5f * (_e526 - 0.5f)))) * _e541) / _e543) - (_e551 * (1f - _e534)));
let _e555 = ocPx;
param_15 = _e555;
let _e556 = ocIn_f((&param_14), (&param_15));
phi_8113_ = _e556;
}
let _e558 = phi_8113_;
return _e558;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e502 = (*a_2);
let _e503 = cos(_e502);
let _e504 = (*a_2);
let _e505 = sin(_e504);
return mat2x2<f32>(vec2<f32>(_e503, -(_e505)), vec2<f32>(_e505, _e503));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e507 = (*p_3);
let _e508 = floor(_e507);
let _e509 = (*p_3);
let _e510 = fract(_e509);
f = ((_e510 * _e510) * (vec2<f32>(3f, 3f) - (_e510 * 2f)));
param_16 = _e508;
let _e515 = hash21_f((&param_16));
param_17 = (_e508 + vec2<f32>(1f, 0f));
let _e517 = hash21_f((&param_17));
let _e519 = f[0u];
param_18 = (_e508 + vec2<f32>(0f, 1f));
let _e522 = hash21_f((&param_18));
param_19 = (_e508 + vec2<f32>(1f, 1f));
let _e524 = hash21_f((&param_19));
let _e525 = f[0u];
let _e528 = f[1u];
return mix(mix(_e515, _e517, _e519), mix(_e522, _e524, _e525), _e528);
}
fn ocSky_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e516 = (*p_4)[1u];
let _e517 = ocHz;
let _e519 = max((_e516 - _e517), 0f);
let _e520 = (*p_4);
let _e521 = ocSunAt;
let _e524 = length(((_e520 - _e521) * vec2<f32>(0.62f, 1f)));
let _e525 = ocLow;
let _e526 = ocTop;
param_20 = -0.03f;
param_21 = 0.34f;
param_22 = _e519;
let _e527 = ocUp_f((&param_20), (&param_21), (&param_22));
let _e531 = (*p_4)[0u];
let _e533 = (*p_4)[1u];
let _e536 = given.uTime;
param_23 = vec2<f32>((((_e531 * 1.7f) + _e533) + (_e536 * 0.006f)), (_e519 * 22f));
let _e541 = noise_f((&param_23));
let _e543 = (*p_4)[0u];
let _e548 = (*p_4)[0u];
param_24 = vec2<f32>(((_e543 * 5f) - (_e536 * 0.004f)), ((_e519 * 60f) + (_e548 * 3f)));
let _e552 = noise_f((&param_24));
let _e555 = ocMist;
let _e556 = ocSun;
param_25 = 0.5f;
param_26 = 0.85f;
param_27 = ((_e541 * 0.65f) + (_e552 * 0.35f));
let _e558 = ocUp_f((&param_25), (&param_26), (&param_27));
param_28 = 0f;
param_29 = 0.1f;
param_30 = _e519;
let _e560 = ocUp_f((&param_28), (&param_29), (&param_30));
let _e564 = ocSun;
let _e566 = given.uPad;
let _e579 = ocSun;
let _e582 = (*p_4);
let _e583 = ocSunAt;
param_31 = (length((_e582 - _e583)) - 0.021f);
param_32 = 0.0025f;
let _e587 = ocIn_f((&param_31), (&param_32));
return mix(mix(mix(mix(_e525, _e526, vec3(_e527)), mix(_e555, _e556, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(((0.5f * _e558) * _e560))), _e564, vec3((((0.5f + (0.2f * _e566)) * exp((_e524 * -4.6f))) + (0.45f * exp((_e524 * -15f)))))), min((_e579 + vec3<f32>(0.07f, 0.07f, 0.07f)), vec3<f32>(1f, 1f, 1f)), vec3((0.85f * _e587)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_403_: bool;
var phi_410_: bool;
var phi_417_: bool;
let _e503 = (*uv)[0u];
let _e504 = (_e503 < 0f);
phi_403_ = _e504;
if !(_e504) {
let _e506 = (*uv)[0u];
phi_403_ = (_e506 > 1f);
}
let _e509 = phi_403_;
phi_410_ = _e509;
if !(_e509) {
let _e512 = (*uv)[1u];
phi_410_ = (_e512 < 0f);
}
let _e515 = phi_410_;
phi_417_ = _e515;
if !(_e515) {
let _e518 = (*uv)[1u];
phi_417_ = (_e518 > 1f);
}
let _e521 = phi_417_;
if _e521 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e522 = (*uv);
let _e523 = textureSample(uMapT, uMapS, _e522);
return _e523;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e502 = (*k);
(*k) = clamp(_e502, 0f, 4f);
let _e504 = (*k);
let _e506 = i32(floor(_e504));
let _e509 = given.uKind[_e506];
let _e514 = given.uKind[min((_e506 + 1i), 4i)];
let _e515 = (*k);
return mix(_e509, _e514, vec3(fract(_e515)));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e502 = (*x_1);
let _e504 = (clamp(_e502, 0f, 1f) * 15f);
let _e506 = i32(floor(_e504));
let _e509 = given.uBands[_e506];
let _e514 = given.uBands[min((_e506 + 1i), 15i)];
return mix(_e509, _e514, fract(_e504));
}
fn ocHump_f(x_2: ptr<function, f32>) -> f32 {
let _e502 = (*x_2);
let _e504 = (*x_2);
return exp(((-2f * _e502) * _e504));
}
fn ocTwigs_f(u: ptr<function, f32>, v: ptr<function, f32>, seed: ptr<function, f32>, wide: ptr<function, f32>, tip: ptr<function, f32>, off: ptr<function, f32>, soft: ptr<function, f32>) -> vec2<f32> {
var best: vec2<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var d_1: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var phi_8102_: i32;
var phi_4070_: bool;
var phi_8103_: f32;
var phi_8104_: f32;
var phi_8105_: f32;
best = vec2<f32>(0f, 0f);
phi_8102_ = 0i;
loop {
let _e548 = phi_8102_;
if (_e548 < 2i) {
let _e550 = f32(_e548);
let _e551 = (*u);
let _e553 = (_e551 + (_e550 * 0.5f));
let _e554 = floor(_e553);
let _e555 = (*seed);
param_33 = vec2<f32>(_e554, (_e555 + (_e550 * 31f)));
let _e559 = hash21_f((&param_33));
let _e561 = fract((_e559 * 57.31f));
let _e566 = ocWood;
param_34 = 0.14f;
param_35 = 0.2f;
param_36 = (_e561 + (0.14f * _e566));
let _e569 = ocUp_f((&param_34), (&param_35), (&param_36));
let _e570 = ((0.45f + (0.55f * fract((_e559 * 13.7f)))) * _e569);
let _e572 = ((_e553 - _e554) - 0.5f);
let _e575 = (_e572 - (0.2f * (_e561 - 0.5f)));
let _e576 = (*wide);
let _e578 = (*off);
let _e582 = given.uOwn[7i];
let _e583 = max(_e582, 0f);
let _e587 = (*v);
let _e588 = (*tip);
d_1 = (vec2<f32>((((_e575 * _e576) + _e578) * (1f + (2.8f * _e583))), (_e587 + (_e575 * _e588))) / vec2(max(_e570, 0.05f)));
let _e597 = d_1[1u];
d_1[1u] = (_e597 * (1f + _e583));
let _e599 = d_1[1u];
d_1[1u] = (_e599 - _e583);
let _e601 = d_1;
let _e602 = length(_e601);
let _e603 = (_e602 > 1f);
phi_4070_ = _e603;
if !(_e603) {
let _e605 = d_1[1u];
phi_4070_ = (_e605 < (-0.02f - _e583));
}
let _e609 = phi_4070_;
if _e609 {
continue;
}
let _e611 = d_1[0u];
let _e612 = d_1[1u];
let _e616 = (_e559 * 40f);
let _e620 = (atan2(_e611, (_e612 + 0.16f)) + (0.12f * sin(((_e602 * 7f) + _e616))));
param_37 = 1.35f;
param_38 = 0.9f;
param_39 = abs(_e620);
let _e622 = ocUp_f((&param_37), (&param_38), (&param_39));
param_40 = vec2<f32>(((_e620 * 12f) + (_e561 * 90f)), (_e602 * 1.6f));
let _e631 = noise_f((&param_40));
let _e632 = (*soft);
phi_8103_ = 0.62f;
if (_e632 < 0.9f) {
param_41 = 0.5f;
param_42 = 0.66f;
param_43 = _e631;
let _e634 = ocUp_f((&param_41), (&param_42), (&param_43));
param_44 = 1f;
param_45 = 0.5f;
param_46 = _e602;
let _e635 = ocUp_f((&param_44), (&param_45), (&param_46));
param_47 = vec2<f32>(((_e620 * (20f + (16f * _e602))) + (_e559 * 70f)), (_e602 * 5f));
let _e644 = noise_f((&param_47));
param_48 = 0.4f;
param_49 = 0.66f;
param_50 = _e644;
let _e645 = ocUp_f((&param_48), (&param_49), (&param_50));
param_51 = 0.05f;
param_52 = 0.5f;
param_53 = _e602;
let _e648 = ocUp_f((&param_51), (&param_52), (&param_53));
let _e651 = (*soft);
phi_8103_ = mix(max((_e634 * _e635), ((0.2f + (0.8f * _e645)) * _e648)), 0.62f, _e651);
}
let _e654 = phi_8103_;
let _e656 = max(-(_e582), 0f);
phi_8104_ = _e654;
if (_e656 > 0f) {
phi_8104_ = mix(_e654, (0.75f + (0.4f * _e631)), _e656);
}
let _e662 = phi_8104_;
phi_8105_ = _e662;
if (_e583 > 0f) {
let _e664 = d_1;
param_54 = ((_e664 * vec2<f32>(9f, 7f)) + vec2(_e616));
let _e668 = noise_f((&param_54));
param_55 = 0.5f;
param_56 = 0.8f;
param_57 = _e668;
let _e669 = ocUp_f((&param_55), (&param_56), (&param_57));
phi_8105_ = mix(_e662, (1f - (0.5f * _e669)), _e583);
}
let _e674 = phi_8105_;
param_58 = 1f;
param_59 = (0.55f + (0.25f * _e583));
param_60 = (_e602 + (0.25f * (_e631 - 0.5f)));
let _e681 = ocUp_f((&param_58), (&param_59), (&param_60));
param_61 = 0.2f;
param_62 = 0.05f;
param_63 = _e602;
let _e683 = ocUp_f((&param_61), (&param_62), (&param_63));
param_64 = 0.05f;
param_65 = 0.1f;
param_66 = _e570;
let _e686 = ocUp_f((&param_64), (&param_65), (&param_66));
param_67 = 0.5f;
param_68 = 0.34f;
param_69 = abs(_e572);
let _e689 = ocUp_f((&param_67), (&param_68), (&param_69));
let _e690 = ((max(((_e674 * ((_e622 * (1f - _e583)) + _e583)) * _e681), (_e683 * 0.8f)) * _e686) * _e689);
let _e692 = best[0u];
if (_e690 > _e692) {
best = vec2<f32>(_e690, _e602);
}
if (_e690 > 0.8f) {
break;
}
continue;
} else {
break;
}
continuing {
phi_8102_ = (_e548 + 1i);
}
}
let _e697 = best;
return _e697;
}
fn ocBank_f(i: ptr<function, i32>) -> vec3<f32> {
var phi_8114_: vec3<f32>;
let _e502 = (*i);
let _e503 = f32(_e502);
let _e504 = (*i);
if (_e504 < 4i) {
phi_8114_ = vec3<f32>((0.8f + (0.12f * _e503)), (3.1f + (0.2f * _e503)), (2.3f + (0.42f * _e503)));
} else {
let _e513 = ocPoint;
let _e515 = (_e503 - 4f);
let _e517 = (_e513.xy + (vec2<f32>(0.1f, 0.06f) * _e515));
let _e519 = ocPoint[2u];
phi_8114_ = vec3<f32>(_e517.x, _e517.y, (_e519 * (1f - (0.17f * _e515))));
}
let _e527 = phi_8114_;
return _e527;
}
fn ocLake_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var g: vec2<f32>;
var b0_: vec3<f32>;
var param_70: i32;
var b4_: vec3<f32>;
var param_71: i32;
var b_1: vec3<f32>;
var param_72: i32;
var h_1: vec2<f32>;
var e: vec2<f32>;
var m: vec2<f32>;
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
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var snd: vec4<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var b_2: vec3<f32>;
var param_116: i32;
var h_2: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var k_1: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec2<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var b_3: vec3<f32>;
var h_3: vec2<f32>;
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
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var w_1: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var r_2: vec2<f32>;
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
var param_218: vec2<f32>;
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
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec3<f32>;
var param_241: vec2<f32>;
var param_242: vec3<f32>;
var phi_8115_: f32;
var phi_8198_: vec3<f32>;
var phi_8179_: f32;
var phi_8118_: i32;
var phi_8116_: i32;
var phi_8117_: i32;
var phi_8157_: f32;
var phi_8152_: f32;
var phi_8146_: f32;
var phi_8140_: f32;
var phi_8135_: i32;
var phi_8119_: i32;
var phi_8120_: i32;
var phi_8121_: i32;
var phi_8125_: f32;
var phi_8156_: f32;
var phi_8151_: f32;
var phi_8145_: f32;
var phi_8139_: f32;
var phi_8134_: i32;
var phi_8128_: bool;
var local: i32;
var phi_8137_: i32;
var phi_8142_: f32;
var phi_8147_: f32;
var phi_8162_: vec3<f32>;
var phi_8170_: vec3<f32>;
var phi_8187_: f32;
var phi_8304_: vec3<f32>;
var phi_8303_: f32;
var phi_8243_: vec3<f32>;
var phi_8218_: f32;
var phi_8252_: vec3<f32>;
var phi_8222_: f32;
var phi_8220_: i32;
var phi_8289_: f32;
var phi_8292_: f32;
var phi_8305_: f32;
var phi_8221_: f32;
var phi_8226_: vec3<f32>;
var phi_8225_: i32;
var local_1: vec3<f32>;
var phi_8234_: vec3<f32>;
var phi_8235_: vec3<f32>;
var phi_8228_: i32;
var phi_8310_: vec3<f32>;
var phi_8233_: vec3<f32>;
var phi_8240_: vec3<f32>;
var phi_8251_: vec3<f32>;
var phi_8282_: vec3<f32>;
var phi_8277_: i32;
var phi_8281_: vec3<f32>;
var phi_6468_: bool;
var phi_8283_: f32;
var phi_8286_: vec3<f32>;
var phi_8284_: i32;
var phi_8285_: vec3<f32>;
var phi_8287_: vec3<f32>;
var local_2: i32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: i32;
var local_8: f32;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e690 = ocHz;
let _e692 = (*p_5)[1u];
let _e693 = (_e690 - _e692);
let _e694 = -(_e693);
let _e695 = max(_e694, 0f);
let _e698 = given.uOwn[1i];
let _e699 = max(_e698, 0f);
let _e701 = max(-(_e698), 0f);
let _e702 = ocLow;
let _e703 = ocMist;
let _e705 = ocSun;
let _e707 = given.uPad;
let _e711 = (*p_5)[0u];
let _e713 = ocSunAt[0u];
let _e715 = abs((_e711 - _e713));
let _e721 = mix(mix(_e702, _e703, vec3<f32>(0.5f, 0.5f, 0.5f)), _e705, vec3(((0.4f + (0.2f * _e707)) * exp((_e715 * -2.4f)))));
let _e722 = (*p_5)[0u];
let _e724 = vec2<f32>((_e722 * 1.0526316f), 1f);
let _e725 = ocSunAt[0u];
let _e728 = normalize(vec2<f32>((_e725 * 1.0526316f), 1f));
let _e729 = (_e693 > 0.01f);
if _e729 {
let _e730 = ocH;
phi_8115_ = ((0.95f * _e730) / _e693);
} else {
let _e733 = ocH;
phi_8115_ = (95f * _e733);
}
let _e736 = phi_8115_;
let _e737 = dot(_e724, _e724);
let _e738 = sqrt(_e737);
let _e739 = (_e724 * _e736);
g = _e739;
let _e740 = ocPx;
let _e745 = (((_e740 * _e736) * 1.0526316f) * (1f + (0.4f * _e736)));
param_70 = 0i;
let _e746 = ocBank_f((&param_70));
b0_ = _e746;
param_71 = 4i;
let _e747 = ocBank_f((&param_71));
b4_ = _e747;
let _e749 = clamp((_e701 * 1.5f), 0f, 1f);
let _e754 = given.uTexture;
let _e758 = mix(mix(vec3<f32>(0.58f, 0.35f, 0.24f), vec3<f32>(0.62f, 0.64f, 0.22f), vec3(_e749)), vec3<f32>(0.9f, 0.92f, 0.95f), vec3(max((0.85f * _e699), (0.5f * _e754))));
let _e761 = mix(vec3<f32>(0.22f, 0.18f, 0.2f), vec3<f32>(0.6f, 0.63f, 0.7f), vec3((0.7f * _e699)));
let _e764 = given.uOwn[7i];
let _e765 = max(_e764, 0f);
let _e766 = (_e765 > 0f);
phi_8198_ = vec3<f32>(0f, 0f, 0f);
phi_8179_ = 1f;
phi_8118_ = select(14i, 13i, _e766);
phi_8116_ = 0i;
loop {
let _e769 = phi_8198_;
let _e771 = phi_8179_;
let _e773 = phi_8118_;
let _e775 = phi_8116_;
phi_8243_ = _e769;
phi_8218_ = _e771;
if (_e775 < 8i) {
b_1 = _e746;
phi_8117_ = _e773;
phi_8157_ = 0f;
phi_8152_ = 0f;
phi_8146_ = 0f;
phi_8140_ = 0f;
phi_8135_ = 0i;
loop {
let _e778 = phi_8117_;
let _e780 = phi_8157_;
let _e782 = phi_8152_;
let _e784 = phi_8146_;
let _e786 = phi_8140_;
let _e788 = phi_8135_;
local = _e778;
phi_8156_ = _e780;
phi_8151_ = _e782;
phi_8145_ = _e784;
phi_8139_ = _e786;
phi_8134_ = _e788;
phi_8128_ = false;
if (_e778 >= 0i) {
if (_e778 == 14i) {
phi_8121_ = 0i;
} else {
if (_e778 < 4i) {
phi_8120_ = (3i - _e778);
} else {
if (_e778 < 9i) {
phi_8119_ = _e778;
} else {
phi_8119_ = (17i - _e778);
}
let _e796 = phi_8119_;
phi_8120_ = _e796;
}
let _e798 = phi_8120_;
phi_8121_ = _e798;
}
let _e800 = phi_8121_;
param_72 = _e800;
let _e801 = ocBank_f((&param_72));
b_1 = _e801;
local_7 = _e800;
if (_e778 > 13i) {
phi_8125_ = 0.22f;
} else {
phi_8125_ = select(0.3f, 0.36f, (_e800 < 4i));
}
let _e806 = phi_8125_;
let _e807 = ocWood;
let _e817 = ((_e806 * (1f + (0.45f * _e807))) * ((1f - (0.45f * max(-(_e764), 0f))) + (0.85f * _e765)));
let _e818 = b_1;
let _e819 = _e818.xy;
let _e820 = dot(_e724, _e819);
let _e824 = b_1[2u];
let _e825 = b_1[2u];
let _e829 = ((_e820 * _e820) - (_e737 * (dot(_e819, _e819) - (_e824 * _e825))));
let _e836 = ((_e820 + (select(-1f, 1f, (_e778 < 9i)) * sqrt(max(_e829, 0f)))) / _e737);
let _e837 = ocH;
let _e840 = (_e837 - ((_e836 * _e693) * 1.0526316f));
local_3 = _e840;
local_4 = _e817;
local_5 = _e829;
local_6 = _e836;
if ((((_e829 > (-0.7f * _e737)) && (_e836 > 0.4f)) && (_e840 > -0.01f)) && (_e840 < _e817)) {
phi_8156_ = _e840;
phi_8151_ = _e817;
phi_8145_ = _e829;
phi_8139_ = _e836;
phi_8134_ = _e800;
phi_8128_ = true;
break;
}
continue;
} else {
break;
}
continuing {
phi_8117_ = (_e778 - 1i);
let _e2152 = local_3;
phi_8157_ = _e2152;
let _e2155 = local_4;
phi_8152_ = _e2155;
let _e2158 = local_5;
phi_8146_ = _e2158;
let _e2161 = local_6;
phi_8140_ = _e2161;
let _e2164 = local_7;
phi_8135_ = _e2164;
}
}
let _e851 = phi_8156_;
let _e853 = phi_8151_;
let _e855 = phi_8145_;
let _e857 = phi_8139_;
let _e859 = phi_8134_;
let _e861 = phi_8128_;
let _e863 = local;
local_2 = (_e863 - 1i);
if !(_e861) {
phi_8243_ = _e769;
phi_8218_ = _e771;
break;
}
let _e866 = (_e859 < 4i);
if _e866 {
phi_8137_ = (3i - _e859);
} else {
phi_8137_ = _e859;
}
let _e869 = phi_8137_;
let _e870 = f32(_e869);
let _e871 = (_e870 * 0.11111111f);
let _e873 = b_1;
let _e875 = ((_e724 * _e857) - _e873.xy);
h_1 = _e875;
let _e877 = b_1[2u];
let _e879 = (_e875 / vec2(_e877));
e = _e879;
if _e866 {
phi_8142_ = (2.3f + (0.42f * f32(_e859)));
} else {
phi_8142_ = (1.6f - (0.272f * f32((_e859 - 4i))));
}
let _e888 = phi_8142_;
let _e890 = max(-(_e764), 0f);
let _e896 = floor((_e888 * ((24f + (22f * _e890)) - (9f * _e765))));
let _e897 = b_1[2u];
let _e899 = ((6.2831855f * _e897) / _e896);
let _e901 = h_1[1u];
let _e903 = h_1[0u];
let _e906 = ((atan2(_e901, _e903) * 0.15915494f) + 0.5f);
if (_e855 < 0f) {
let _e909 = b_1[2u];
phi_8147_ = (length(_e875) - _e909);
} else {
phi_8147_ = 0f;
}
let _e912 = phi_8147_;
if (_e912 > (0.4f * _e853)) {
phi_8304_ = _e769;
phi_8303_ = _e771;
continue;
}
let _e917 = (abs(dot(_e879, _e724)) / _e738);
let _e919 = e[1u];
let _e922 = e[0u];
let _e926 = (_e906 * _e896);
let _e928 = f32(_e859);
let _e938 = (_e912 / _e853);
let _e939 = ocPx;
param_73 = _e926;
param_74 = (_e851 / _e853);
param_75 = (_e928 * 13f);
param_76 = (((_e899 * (_e917 + 0.2f)) / _e853) * 1.1f);
param_77 = ((((_e899 * (dot(vec2<f32>(-(_e919), _e922), _e724) / _e737)) * _e693) * 1.0526316f) / _e853);
param_78 = _e938;
param_79 = ((_e939 * _e857) * 14f);
let _e942 = ocTwigs_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
m = _e942;
param_80 = 0.4f;
param_81 = 0.2f;
param_82 = _e938;
let _e943 = ocUp_f((&param_80), (&param_81), (&param_82));
let _e945 = m[0u];
m[0u] = (_e945 * _e943);
if _e766 {
param_83 = 0.05f;
param_84 = 0.5f;
param_85 = _e917;
let _e947 = ocUp_f((&param_83), (&param_84), (&param_85));
let _e949 = m[0u];
m[0u] = (_e949 * mix(1f, _e947, _e765));
}
let _e951 = m[0u];
if (_e951 < 0.01f) {
phi_8304_ = _e769;
phi_8303_ = _e771;
continue;
}
let _e954 = given.uCue;
param_86 = (((_e871 - 1f) + _e954) * 2.83f);
let _e958 = ocHump_f((&param_86));
let _e959 = (_e954 * _e958);
let _e961 = given.uLoop;
param_87 = abs(((fract((_e906 * 2f)) * 2f) - 1f));
let _e973 = band_f((&param_87));
param_88 = 0.1f;
param_89 = 0.8f;
let _e978 = m[1u];
param_90 = _e978;
let _e979 = ocUp_f((&param_88), (&param_89), (&param_90));
let _e981 = mix(_e761, _e758, vec3(_e979));
phi_8162_ = _e981;
if (_e890 > 0f) {
let _e983 = (_e870 * 1.3f);
param_91 = (_e983 - (floor((_e983 / 4f)) * 4f));
let _e988 = kindColour_f((&param_91));
let _e989 = m[1u];
phi_8162_ = mix(_e981, (_e988 * (0.35f + (0.75f * _e989))), vec3(_e890));
}
let _e996 = phi_8162_;
phi_8170_ = _e996;
if _e766 {
param_92 = (floor(_e926) + _e871);
let _e999 = hash11_f((&param_92));
param_93 = (0.5f + (2.5f * _e999));
let _e1002 = kindColour_f((&param_93));
let _e1003 = m[1u];
phi_8170_ = mix(_e996, (_e1002 * (0.14f + (((0.9f * _e1003) * _e851) / _e853))), vec3((0.8f * _e765)));
}
let _e1013 = phi_8170_;
let _e1014 = (*p_5)[0u];
param_94 = vec2<f32>((0.5f + (_e1014 * 0.56f)), (0.12f + (0.76f * (1f - (_e857 * 0.14285715f)))));
let _e1022 = piece_f((&param_94));
snd = _e1022;
let _e1025 = snd[3u];
let _e1030 = snd[3u];
let _e1033 = given.uEnergy;
let _e1043 = m[1u];
let _e1046 = ocSun;
let _e1047 = (*p_5)[0u];
let _e1048 = ocSunAt[0u];
let _e1050 = abs((_e1047 - _e1048));
let _e1057 = m[1u];
let _e1061 = ocDay;
let _e1064 = max((_e857 - 1.5f), 0f);
if _e866 {
phi_8187_ = (_e928 * 0.25f);
} else {
phi_8187_ = (f32((_e859 - 4i)) * 0.2f);
}
let _e1076 = phi_8187_;
param_95 = -1f;
param_96 = -0.6f;
let _e1080 = ocWood;
param_97 = _e1080;
let _e1081 = ocUp_f((&param_95), (&param_96), (&param_97));
let _e1083 = m[0u];
m[0u] = (_e1083 * ((_e771 * (1f - (0.5f * _e1076))) * _e1081));
let _e1085 = m[0u];
let _e1087 = (_e769 + (mix((mix((mix(_e1013, ((_e1022.xyz / vec3(max(_e1025, 0.05f))) * 0.8f), vec3((clamp(_e1030, 0f, 1f) * (0.4f + (0.6f * _e1033))))) + (((_e758 * (((0.3f * (0.5f + (0.5f * cos((6.2831855f * (_e961 - _e871)))))) + (0.5f * _e973)) + _e959)) * (0.15f + (0.4f * _e1033))) * _e1043)), _e1046, vec3((clamp(((0.6f * exp((_e1050 * -3f))) + _e959), 0f, 1f) * _e1057))) * _e1061), _e721, vec3((1f - exp((_e1064 * -0.13f))))) * _e1085));
let _e1088 = m[0u];
let _e1089 = (_e771 - _e1088);
if (_e1089 < 0.08f) {
phi_8243_ = _e1087;
phi_8218_ = _e1089;
break;
}
phi_8304_ = _e1087;
phi_8303_ = _e1089;
continue;
} else {
break;
}
continuing {
let _e1092 = phi_8304_;
let _e1094 = phi_8303_;
phi_8198_ = _e1092;
phi_8179_ = _e1094;
let _e2147 = local_2;
phi_8118_ = _e2147;
phi_8116_ = (_e775 + 1i);
}
}
let _e1097 = phi_8243_;
let _e1099 = phi_8218_;
let _e1101 = (_e1099 > 0.08f);
phi_8252_ = vec3<f32>(0f, 0f, 0f);
if ((_e693 <= 0.02f) && _e1101) {
let _e1103 = (*p_5);
param_98 = _e1103;
let _e1104 = ocSky_f((&param_98));
param_99 = 0.09f;
param_100 = 0f;
param_101 = _e695;
let _e1105 = ocUp_f((&param_99), (&param_100), (&param_101));
let _e1108 = (*p_5)[0u];
param_102 = vec2<f32>((_e1108 * 5f), 3f);
let _e1111 = noise_f((&param_102));
let _e1114 = (*p_5)[0u];
let _e1119 = ocTop;
param_103 = (_e695 - ((0.008f + (0.016f * _e1111)) + (0.001f * sin((_e1114 * 90f)))));
param_104 = 0.003f;
let _e1123 = ocIn_f((&param_103), (&param_104));
param_105 = -0.02f;
param_106 = 0.004f;
param_107 = _e694;
let _e1125 = ocUp_f((&param_105), (&param_106), (&param_107));
phi_8252_ = mix(mix(_e1104, _e721, vec3(_e1105)), mix(_e721, (_e1119 * 0.8f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((0.6f * _e1123) * _e1125)));
}
let _e1130 = phi_8252_;
phi_8251_ = _e1130;
if (_e729 && _e1101) {
param_108 = (_e739 * 1.2f);
let _e1133 = noise_f((&param_108));
param_109 = ((_e739 * 5f) + vec2<f32>(3f, 3f));
let _e1136 = noise_f((&param_109));
param_110 = (_e739 * 31f);
let _e1138 = noise_f((&param_110));
let _e1140 = given.uTime;
let _e1145 = ocWet;
let _e1148 = ocWet;
let _e1150 = ((0.16f - (0.03f * sin((_e1140 * 0.017f)))) - (select(0.34f, 0.3f, (_e1145 > 0f)) * _e1148));
let _e1155 = b0_[2u];
let _e1159 = b4_[2u];
let _e1169 = (_e1136 - 0.5f);
let _e1170 = (0.03f * _e1169);
let _e1171 = ((max(((length((_e739 - _e746.xy)) - _e1155) + _e1150), ((_e1159 + _e1150) - length((_e739 - _e747.xy)))) + (0.12f * (_e1133 - 0.5f))) + _e1170);
param_111 = _e1171;
param_112 = _e745;
let _e1172 = ocIn_f((&param_111), (&param_112));
param_113 = 0.25f;
param_114 = 0.6f;
param_115 = (((_e701 * 1.4f) + (0.5f * (_e1133 - 0.6f))) + (0.25f * _e1169));
let _e1195 = ocUp_f((&param_113), (&param_114), (&param_115));
let _e1197 = mix(mix(vec3<f32>(0.58f, 0.65f, 0.8f), vec3<f32>(0.95f, 0.92f, 0.9f), vec3(clamp((((0.42f + (0.5f * _e1133)) + (0.3f * _e1169)) + (0.14f * (_e1138 - 0.5f))), 0f, 1f))), mix(vec3<f32>(0.42f, 0.45f, 0.27f), vec3<f32>(0.72f, 0.66f, 0.45f), vec3(clamp(((_e1136 * 0.7f) + (_e1138 * 0.4f)), 0f, 1f))), vec3(_e1195));
phi_8221_ = 0f;
if (_e736 < 8f) {
phi_8222_ = 0f;
phi_8220_ = 0i;
loop {
let _e1200 = phi_8222_;
let _e1202 = phi_8220_;
local_8 = _e1200;
if (_e1202 < 9i) {
param_116 = _e1202;
let _e1204 = ocBank_f((&param_116));
b_2 = _e1204;
let _e1206 = (_e739 - _e1204.xy);
let _e1207 = dot(_e1206, _e728);
let _e1212 = b_2[2u];
let _e1213 = b_2[2u];
let _e1215 = (((_e1207 * _e1207) - dot(_e1206, _e1206)) + (_e1212 * _e1213));
if (_e1215 < 0f) {
phi_8305_ = _e1200;
continue;
}
let _e1217 = sqrt(_e1215);
let _e1219 = (-(_e1207) - _e1217);
if (_e1219 > 0f) {
phi_8289_ = _e1219;
} else {
phi_8289_ = (_e1217 - _e1207);
}
let _e1223 = phi_8289_;
let _e1224 = (_e1223 * 1.5f);
if ((_e1223 < 0f) || (_e1224 > 1f)) {
phi_8305_ = _e1200;
continue;
}
h_2 = (_e1206 + (_e728 * _e1223));
param_117 = 0f;
param_118 = 0.07f;
param_119 = _e1223;
let _e1231 = ocUp_f((&param_117), (&param_118), (&param_119));
let _e1234 = h_2[1u];
let _e1236 = h_2[0u];
let _e1238 = b_2[2u];
param_120 = vec2<f32>(((atan2(_e1234, _e1236) * _e1238) * 19f), ((f32(_e1202) * 9f) + (_e1223 * 2.25f)));
let _e1246 = noise_f((&param_120));
param_121 = 0.25f;
param_122 = 0.75f;
param_123 = _e1246;
let _e1247 = ocUp_f((&param_121), (&param_122), (&param_123));
if (_e1202 < 4i) {
phi_8292_ = 1f;
} else {
phi_8292_ = (1.1f - (0.14f * f32((_e1202 - 4i))));
}
let _e1255 = phi_8292_;
phi_8305_ = max(_e1200, ((((1f - _e1224) * _e1231) * _e1247) * _e1255));
continue;
} else {
break;
}
continuing {
let _e1259 = phi_8305_;
phi_8222_ = _e1259;
phi_8220_ = (_e1202 + 1i);
}
}
let _e2194 = local_8;
phi_8221_ = _e2194;
}
let _e1262 = phi_8221_;
let _e1263 = ocWood;
let _e1266 = (_e1262 * clamp((1f + _e1263), 0f, 1f));
param_124 = floor((_e739 * 240f));
let _e1277 = hash21_f((&param_124));
param_125 = 0.93f;
param_126 = 1f;
param_127 = _e1277;
let _e1278 = ocUp_f((&param_125), (&param_126), (&param_127));
let _e1292 = ((_e1197 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.67f, 0.86f), vec3((_e1266 * 0.8f)))) + vec3((((((1f - _e749) * (0.1f + (0.9f * _e754))) * _e1278) * clamp((1f - (_e745 * 60f)), 0f, 1f)) * (0.5f + (0.5f * sin(((_e1140 * 0.7f) + (40f * _e1136))))))));
phi_8240_ = _e1292;
if (_e1172 > 0f) {
let _e1294 = ocLow;
let _e1295 = ocTop;
let _e1300 = ocTop;
param_128 = 0.3f;
param_129 = 0.6f;
param_130 = ((_e1133 * 0.7f) + (_e1136 * 0.3f));
let _e1311 = ocUp_f((&param_128), (&param_129), (&param_130));
param_131 = 0.1f;
param_132 = 0.7f;
param_133 = _e701;
let _e1320 = ocUp_f((&param_131), (&param_132), (&param_133));
let _e1321 = (1f - _e1320);
phi_8226_ = (mix(vec3<f32>(0.3f, 0.4f, 0.46f), mix(mix(_e1294, _e1295, vec3(clamp((0.2f + _e693), 0f, 1f))), (_e1300 * 0.6f), vec3((0.2f + (0.3f * clamp(_e693, 0f, 1f))))), vec3<f32>(0.55f, 0.55f, 0.55f)) * (mix(1.05f, 0.66f, _e1311) + (0.07f * sin(((_e1171 * 24f) + (6f * _e1133))))));
phi_8225_ = 0i;
loop {
let _e1323 = phi_8226_;
let _e1325 = phi_8225_;
local_1 = _e1323;
if (_e1325 < 3i) {
let _e1327 = f32(_e1325);
param_134 = (0.5f + (_e1327 * 1.9f));
let _e1330 = rot_f((&param_134));
k_1 = (_e1330 * (_e739 - vec2<f32>((-0.1f + (0.3f * _e1327)), (1.7f + (0.5f * _e1327)))));
let _e1339 = k_1[1u];
let _e1341 = k_1[0u];
let _e1348 = k_1[0u];
let _e1357 = abs((((_e1339 + (0.05f * sin(((_e1341 * 4.1f) + (_e1327 * 3f))))) + (0.02f * sin(((_e1348 * 13f) + (3f * _e1136))))) + (0.03f * _e1136)));
let _e1358 = k_1[0u];
let _e1361 = given.uHits;
param_135 = (((_e1358 + 0.5f) - (1.3f * (1f - _e1361))) * 1.41f);
let _e1366 = ocHump_f((&param_135));
let _e1370 = ((_e1366 * _e1361) * select(0f, 1f, (_e1325 == 1i)));
let _e1373 = given.uKind[4i];
let _e1380 = (0.005f + _e745);
param_136 = (_e1357 - 0.005f);
param_137 = _e1380;
let _e1381 = ocIn_f((&param_136), (&param_137));
let _e1394 = k_1[0u];
param_138 = 1.6f;
param_139 = 0.6f;
param_140 = abs((_e1394 - 0.3f));
let _e1397 = ocUp_f((&param_138), (&param_139), (&param_140));
local_9 = mix(_e1323, mix(vec3<f32>(0.96f, 0.96f, 0.96f), _e1373, vec3((0.45f * _e1370))), vec3(((_e1321 * clamp((((((0.75f + (2f * _e1370)) * _e1381) * 0.005f) / _e1380) + ((0.14f + (0.8f * _e1370)) * exp((_e1357 * -30f)))), 0f, 1f)) * _e1397)));
continue;
} else {
break;
}
continuing {
let _e2197 = local_9;
phi_8226_ = _e2197;
phi_8225_ = (_e1325 + 1i);
}
}
param_141 = 0.6f;
let _e1402 = rot_f((&param_141));
param_142 = ((_e1402 * _e739) * vec2<f32>(1.1f, 4.5f));
let _e1405 = noise_f((&param_142));
param_143 = -0.35f;
param_144 = 0f;
param_145 = _e1171;
let _e1409 = ocUp_f((&param_143), (&param_144), (&param_145));
param_146 = 0.58f;
param_147 = 0.76f;
param_148 = ((((_e1405 * 0.7f) + (0.3f * _e1136)) + (0.4f * _e1409)) + (0.35f * _e699));
let _e1414 = ocUp_f((&param_146), (&param_147), (&param_148));
let _e1415 = (_e1321 * _e1414);
param_149 = -0.05f;
param_150 = -0.01f;
param_151 = _e1171;
let _e1417 = ocUp_f((&param_149), (&param_150), (&param_151));
let _e1421 = local_1;
let _e1423 = (*p_5)[0u];
let _e1424 = ocSunAt[0u];
let _e1428 = ((_e1423 - _e1424) / (0.09f + (0.2f * _e693)));
let _e1429 = ocSun;
let _e1431 = given.uDrone;
let _e1447 = mix(mix(_e1421, _e1197, vec3(max((_e1415 * 0.85f), _e1417))), _e1429, vec3((((((0.6f + (0.2f * _e1431)) + (0.3f * _e707)) * exp((-(_e1428) * _e1428))) * (0.4f + (0.7f * _e1136))) * (1f - (0.5f * _e1415)))));
let _e1448 = (_e701 + _e765);
phi_8234_ = _e1447;
if (_e1448 > 0f) {
let _e1453 = given.uHits;
let _e1456 = (length((_e739 - vec2<f32>(0.2f, 2.1f))) - (1.5f * (1f - _e1453)));
let _e1459 = given.uKind[4i];
phi_8234_ = mix(_e1447, mix(vec3<f32>(1f, 1f, 1f), _e1459, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((min(_e1448, 1f) * _e1453) * ((0.7f * exp(((-(_e1456) * _e1456) * 500f))) + (0.35f * exp((((-0.16f - _e1456) * (_e1456 + 0.16f)) * 700f)))))));
}
let _e1479 = phi_8234_;
phi_8233_ = _e1479;
if _e766 {
phi_8235_ = _e1479;
phi_8228_ = 0i;
loop {
let _e1481 = phi_8235_;
let _e1483 = phi_8228_;
local_10 = _e1481;
if (_e1483 < 2i) {
let _e1485 = (_e1483 < 1i);
let _e1487 = select(_e747, _e746, vec3(_e1485));
b_3 = _e1487;
let _e1488 = _e1487.xy;
let _e1489 = dot(_e724, _e1488);
let _e1493 = b_3[2u];
let _e1494 = b_3[2u];
let _e1498 = ((_e1489 * _e1489) - (_e737 * (dot(_e1488, _e1488) - (_e1493 * _e1494))));
let _e1500 = ocWood;
let _e1506 = ((select(0.3f, 0.36f, _e1485) * (1f + (0.45f * _e1500))) * (1f + (0.85f * _e765)));
let _e1512 = ((_e1489 + (select(-1f, 1f, _e1485) * sqrt(max(_e1498, 0f)))) / _e737);
let _e1515 = ocH;
let _e1516 = (((_e1512 * _e693) * 1.0526316f) - _e1515);
if (((_e1498 < 0f) || (_e1516 < -0.02f)) || (_e1516 > _e1506)) {
phi_8310_ = _e1481;
continue;
}
let _e1523 = ((_e724 * _e1512) - _e1488);
h_3 = _e1523;
let _e1528 = floor((select(1.6f, 2.3f, _e1485) * (24f - (9f * _e765))));
let _e1530 = h_3[1u];
let _e1532 = h_3[0u];
let _e1546 = b_3[2u];
let _e1549 = b_3[2u];
param_152 = ((((atan2(_e1530, _e1532) * 0.15915494f) + 0.5f) * _e1528) + (0.03f * sin(((_e736 * 50f) + (_e1133 * 9f)))));
param_153 = ((_e1516 / _e1506) + _e1170);
param_154 = select(52f, 0f, _e1485);
param_155 = (((((6.2831855f * _e1546) / _e1528) * ((abs(dot((_e1523 / vec2(_e1549)), _e724)) / _e738) + 0.2f)) / _e1506) * 1.1f);
param_156 = 0f;
param_157 = 0f;
param_158 = 1f;
let _e1559 = ocTwigs_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158));
let _e1561 = b_3[2u];
param_159 = 0.05f;
param_160 = 0.5f;
param_161 = (abs(dot((_e1523 / vec2(_e1561)), _e724)) / _e738);
let _e1567 = ocUp_f((&param_159), (&param_160), (&param_161));
param_162 = 1.5f;
let _e1571 = kindColour_f((&param_162));
let _e1574 = ocDay;
phi_8310_ = mix(_e1481, (((mix(_e761, _e758, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.5f) * mix(vec3<f32>(1f, 1f, 1f), _e1571, vec3<f32>(0.4f, 0.4f, 0.4f))) * _e1574), vec3((((0.75f * _e765) * clamp((_e1559.x * _e1567), 0f, 1f)) * (1f - (0.8f * _e1415)))));
continue;
} else {
break;
}
continuing {
let _e1585 = phi_8310_;
phi_8235_ = _e1585;
phi_8228_ = (_e1483 + 1i);
}
}
let _e2206 = local_10;
phi_8233_ = _e2206;
}
let _e1588 = phi_8233_;
phi_8240_ = mix(_e1292, (_e1588 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.75f, 0.8f, 0.93f), vec3((_e1266 * 0.7f)))), vec3(_e1172));
}
let _e1596 = phi_8240_;
let _e1598 = g[1u];
let _e1602 = g[1u];
let _e1607 = g[1u];
let _e1608 = (_e1607 * 16.666668f);
let _e1609 = floor(_e1608);
let _e1611 = g[0u];
param_163 = (length((vec2<f32>(((_e1611 - ((-0.62f + (0.34f * (_e1598 - 1f))) + (0.1f * sin((_e1602 * 2.1f))))) + (((_e1609 - (floor((_e1609 / 2f)) * 2f)) - 0.5f) * 0.016f)), (((_e1608 - _e1609) - 0.5f) * 0.06f)) * vec2<f32>(1f, 0.8f))) - 0.009f);
param_164 = (_e745 * 0.5f);
let _e1637 = ocIn_f((&param_163), (&param_164));
param_165 = 7f;
param_166 = 5f;
let _e1643 = g[1u];
param_167 = _e1643;
let _e1644 = ocUp_f((&param_165), (&param_166), (&param_167));
let _e1648 = ocDay;
param_168 = ((_e739 * vec2<f32>(0.7f, 1.6f)) + vec2<f32>((_e1140 * 0.02f), 0f));
let _e1654 = noise_f((&param_168));
let _e1662 = given.uSpace;
let _e1669 = given.uDrone;
param_169 = 0.4f;
param_170 = 0.75f;
param_171 = ((_e1654 * 0.8f) + (0.2f * _e1136));
let _e1673 = ocUp_f((&param_169), (&param_170), (&param_171));
phi_8251_ = mix((mix(_e1596, (_e1596 * vec3<f32>(0.42f, 0.48f, 0.6f)), vec3((((((0.9f * (1f - clamp((_e701 * 2f), 0f, 1f))) * (1f - max(-(_e764), 0f))) * _e1637) * clamp((0.018f / (_e745 + 0.01f)), 0f, 1f)) * _e1644))) * _e1648), _e721, vec3(max((1f - exp((-(max((_e736 - 1.5f), 0f)) * (0.06f + (0.04f * _e1662))))), (((0.2f + (0.5f * _e1669)) * _e1172) * _e1673))));
}
let _e1679 = phi_8251_;
let _e1681 = (_e1097 + (_e1679 * _e1099));
let _e1682 = (*p_5);
let _e1685 = given.uRes[0u];
let _e1689 = given.uRes[1u];
let _e1691 = clamp(((0.5f * _e1685) / _e1689), 0.28f, 0.89f);
w_1 = (_e1682 - vec2<f32>((0.06f - _e1691), -0.03f));
let _e1698 = given.uOwn[6i];
let _e1700 = max(-(_e1698), 0f);
let _e1701 = max(_e1698, 0f);
phi_8281_ = _e1681;
if (_e1700 > 0f) {
let _e1703 = (*p_5);
let _e1705 = given.uHits;
let _e1706 = (1f - _e1705);
let _e1710 = (_e1703 - vec2<f32>(0.45f, (-0.1f - (0.16f * _e1706))));
let _e1713 = given.uKind[4i];
let _e1715 = ocDay;
let _e1719 = dot(_e1710, _e1710);
let _e1724 = (*p_5);
param_172 = ((_e1724 * vec2<f32>(90f, 60f)) + vec2<f32>(0f, (9f * _e1706)));
let _e1729 = noise_f((&param_172));
param_173 = 0.4f;
param_174 = 0.75f;
param_175 = ((_e1729 * 0.8f) + 0.1f);
let _e1732 = ocUp_f((&param_173), (&param_174), (&param_175));
phi_8282_ = mix(_e1681, (mix(vec3<f32>(0.97f, 0.97f, 0.97f), _e1713, vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1715), vec3(((((0.9f * _e1700) * _e1705) * exp((_e1719 * -22f))) * _e1732)));
phi_8277_ = 0i;
loop {
let _e1737 = phi_8282_;
let _e1739 = phi_8277_;
local_12 = _e1737;
if (_e1739 < 2i) {
let _e1741 = f32(_e1739);
let _e1743 = (16f + (9f * _e1741));
let _e1745 = given.uTime;
let _e1747 = (*p_5)[0u];
let _e1755 = given.uPhrase;
let _e1758 = (*p_5)[0u];
let _e1759 = (*p_5)[1u];
let _e1761 = (*p_5)[1u];
let _e1768 = (*p_5)[1u];
let _e1772 = (*p_5)[1u];
r_2 = vec2<f32>(((_e1758 + (((_e1759 + 0.5f) * (_e1761 + 0.5f)) * (0.22f - (0.3f * _e1741)))) + (((0.02f * sin((((_e1745 * 0.31f) + (_e1747 * 3f)) + (_e1741 * 2f)))) * (1f + _e1755)) * (_e1768 + 0.5f))), (_e1772 + 0.52f));
let _e1776 = r_2[0u];
let _e1778 = floor((_e1776 * _e1743));
param_176 = (_e1778 + (_e1741 * 51f));
let _e1781 = hash11_f((&param_176));
let _e1782 = r_2[0u];
let _e1791 = (((((_e1782 * _e1743) - _e1778) - 0.5f) + (0.6f * (fract((_e1781 * 9f)) - 0.5f))) / _e1743);
param_177 = -0.1f;
param_178 = 0.75f;
let _e1797 = r_2[0u];
param_179 = _e1797;
let _e1798 = ocUp_f((&param_177), (&param_178), (&param_179));
let _e1799 = (((0.2f + (0.42f * fract((_e1781 * 31f)))) * _e1700) * _e1798);
let _e1801 = r_2[1u];
let _e1803 = (_e1801 / max(_e1799, 0.02f));
param_180 = (abs(_e1791) - (0.0022f * (1.1f - (0.5f * _e1803))));
let _e1809 = ocPx;
param_181 = _e1809;
let _e1810 = ocIn_f((&param_180), (&param_181));
let _e1811 = step(_e1803, 1f);
let _e1813 = r_2[1u];
param_182 = (length(vec2<f32>(_e1791, ((_e1813 - (_e1799 * 0.86f)) * 0.2f))) - 0.0085f);
let _e1820 = ocPx;
param_183 = _e1820;
let _e1821 = ocIn_f((&param_182), (&param_183));
let _e1823 = (_e1821 * step(0.45f, _e1781));
param_184 = (abs((_e1791 + ((((fract((_e1781 * 77f)) - 0.5f) * 0.16f) * _e1803) * _e1803))) - (0.005f * (1f - _e1803)));
let _e1835 = ocPx;
param_185 = _e1835;
let _e1836 = ocIn_f((&param_184), (&param_185));
let _e1844 = ocDay;
let _e1848 = given.uKind[3i];
let _e1849 = ocDay;
local_11 = mix(_e1737, mix((mix((mix(_e758, vec3<f32>(0.75f, 0.66f, 0.42f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (0.5f + (0.4f * _e1741))), vec3<f32>(0.28f, 0.17f, 0.1f), vec3(_e1823)) * _e1844), (_e1848 * _e1849), vec3(((0.35f * _e1823) * _e1755))), vec3((max(max((_e1810 * _e1811), _e1823), (_e1836 * _e1811)) * step(0.02f, _e1799))));
continue;
} else {
break;
}
continuing {
let _e2211 = local_11;
phi_8282_ = _e2211;
phi_8277_ = (_e1739 + 1i);
}
}
let _e2215 = local_12;
phi_8281_ = _e2215;
}
let _e1863 = phi_8281_;
let _e1866 = w_1[0u];
w_1[0u] = (_e1866 + (0.9f * _e1700));
let _e1868 = w_1[0u];
phi_8287_ = _e1863;
if (_e1868 < 0.55f) {
let _e1870 = w_1[0u];
let _e1872 = w_1[1u];
let _e1877 = w_1[1u];
let _e1882 = w_1[1u];
let _e1885 = w_1[1u];
param_186 = -0.3f;
param_187 = -0.5f;
let _e1892 = w_1[1u];
param_188 = _e1892;
let _e1893 = ocUp_f((&param_186), (&param_187), (&param_188));
let _e1896 = w_1[1u];
param_189 = max((((abs(((_e1870 + (0.02f * sin((_e1872 * 9f)))) + (0.05f * _e1877))) - 0.038f) - (0.034f * exp((((-0.02f - _e1882) * (_e1885 + 0.02f)) * 260f)))) - (0.02f * _e1893)), (_e1896 - 0.03f));
let _e1899 = ocPx;
param_190 = _e1899;
let _e1900 = ocIn_f((&param_189), (&param_190));
let _e1901 = w_1[0u];
let _e1902 = w_1[1u];
let _e1905 = w_1;
let _e1907 = length((_e1905 + vec2<f32>(0f, 0.06f)));
let _e1909 = given.uPhrase;
let _e1913 = given.uTime;
let _e1919 = (atan2(_e1901, (_e1902 + 0.06001f)) - (((_e1909 * 0.06f) * _e1907) * sin(((_e1913 * 0.9f) + (_e1907 * 3f)))));
let _e1920 = w_1[1u];
let _e1921 = (_e1920 > -0.1f);
phi_6468_ = _e1921;
if _e1921 {
phi_6468_ = (abs(_e1919) < 1.35f);
}
let _e1925 = phi_6468_;
phi_8283_ = _e1900;
if _e1925 {
param_191 = _e1919;
param_192 = _e1907;
param_193 = 4.5f;
param_194 = 0.02f;
param_195 = 0.6f;
param_196 = 0.011f;
let _e1926 = ocShoots_f((&param_191), (&param_192), (&param_193), (&param_194), (&param_195), (&param_196));
param_197 = (_e1919 + 0.1f);
param_198 = _e1907;
param_199 = 8f;
param_200 = 0.1f;
param_201 = 0.5f;
param_202 = 0.0045f;
let _e1928 = ocShoots_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
param_203 = _e1919;
param_204 = _e1907;
param_205 = 17f;
param_206 = 0.2f;
param_207 = 0.36f;
param_208 = 0.0024f;
let _e1930 = ocShoots_f((&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208));
param_209 = (_e1919 - 0.02f);
param_210 = _e1907;
param_211 = 29f;
param_212 = 0.25f;
param_213 = 0.28f;
param_214 = 0.0016f;
let _e1932 = ocShoots_f((&param_209), (&param_210), (&param_211), (&param_212), (&param_213), (&param_214));
phi_8283_ = max(_e1900, max(max(_e1926, _e1928), max(_e1930, _e1932)));
}
let _e1937 = phi_8283_;
param_215 = 0.1f;
param_216 = 0.5f;
param_217 = _e1907;
let _e1938 = ocUp_f((&param_215), (&param_216), (&param_217));
let _e1942 = w_1[0u];
let _e1948 = w_1;
param_218 = (_e1948 * vec2<f32>(90f, 20f));
let _e1950 = noise_f((&param_218));
param_219 = 0.1f;
param_220 = 0.4f;
let _e1955 = w_1[1u];
param_221 = _e1955;
let _e1956 = ocUp_f((&param_219), (&param_220), (&param_221));
let _e1960 = ocDay;
let _e1963 = mix(_e1863, (mix((mix(vec3<f32>(0.12f, 0.11f, 0.13f), mix(vec3<f32>(0.45f, 0.28f, 0.18f), _e758, vec3((0.5f * _e1938))), vec3(clamp(((_e1942 * 9f) + 0.2f), 0f, 1f))) * (0.8f + (0.4f * _e1950))), vec3<f32>(0.85f, 0.88f, 0.93f), vec3(((_e699 * 0.6f) * _e1956))) * _e1960), vec3(_e1937));
phi_8285_ = _e1963;
if (_e1701 > 0f) {
phi_8286_ = _e1963;
phi_8284_ = 0i;
loop {
let _e1966 = phi_8286_;
let _e1968 = phi_8284_;
local_14 = _e1966;
if (_e1968 < 3i) {
let _e1970 = f32(_e1968);
let _e1972 = (30f + (12f * _e1970));
let _e1973 = w_1[0u];
let _e1976 = w_1[0u];
let _e1980 = w_1[0u];
let _e1985 = ((0.34f - ((2.2f * (_e1973 - 0.03f)) * (_e1976 - 0.03f))) + (0.02f * sin(((_e1980 * 31f) + _e1970))));
let _e1986 = w_1[0u];
let _e1990 = w_1[1u];
let _e1995 = w_1[0u];
let _e2000 = w_1[1u];
let _e2004 = w_1[1u];
let _e2010 = (((_e1986 + (((0.012f + (0.03f * _e1909)) * sin(((((_e1913 * 0.37f) + (_e1990 * 5f)) + (_e1970 * 2f)) + (_e1995 * 6f)))) * (_e1985 - _e2000))) + (0.01f * sin(((_e2004 * 11f) + _e1970)))) * _e1972);
let _e2011 = floor(_e2010);
param_222 = (_e2011 + (_e1970 * 17f));
let _e2014 = hash11_f((&param_222));
let _e2017 = (((_e2010 - _e2011) - 0.5f) / _e1972);
let _e2018 = w_1[1u];
let _e2021 = ((_e1985 - _e2018) + (0.05f * _e2014));
let _e2023 = w_1[0u];
param_223 = 0.46f;
param_224 = 0.2f;
let _e2030 = w_1[0u];
param_225 = _e2030;
let _e2031 = ocUp_f((&param_223), (&param_224), (&param_225));
let _e2034 = ((((0.16f + ((0.62f * _e2014) * clamp((0.4f + (3f * abs(_e2023))), 0f, 1f))) * _e2031) * _e1701) + 0.001f);
let _e2035 = w_1[1u];
let _e2041 = abs((fract(((_e2035 * 34f) + (_e2014 * 9f))) - 0.5f));
let _e2042 = w_1[1u];
param_226 = (abs(_e2017) - 0.0012f);
let _e2052 = ocPx;
param_227 = _e2052;
let _e2053 = ocIn_f((&param_226), (&param_227));
param_228 = ((abs((_e2017 - ((((step(0.5f, fract(((_e2042 * 17f) + (_e2014 * 4.5f)))) * 2f) - 1f) * (0.5f - _e2041)) * 0.015f))) - (0.004f * clamp((1f - (2.1f * _e2041)), 0f, 1f))) - 0.0006f);
let _e2065 = ocPx;
param_229 = _e2065;
let _e2066 = ocIn_f((&param_228), (&param_229));
param_230 = _e2034;
param_231 = (_e2034 * 0.8f);
param_232 = _e2021;
let _e2071 = ocUp_f((&param_230), (&param_231), (&param_232));
let _e2081 = given.uKind[2i];
let _e2086 = (*p_5)[0u];
let _e2087 = ocSunAt[0u];
param_233 = 0.3f;
param_234 = 0f;
param_235 = abs((_e2086 - _e2087));
let _e2090 = ocUp_f((&param_233), (&param_234), (&param_235));
let _e2094 = ocDay;
let _e2096 = w_1[0u];
local_13 = mix(_e1966, ((mix(mix(mix(vec3<f32>(0.2f, 0.27f, 0.1f), vec3<f32>(0.62f, 0.66f, 0.22f), vec3(((0.25f + (0.35f * _e1970)) + (0.3f * _e2014)))), _e2081, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0.85f, 0.6f, 0.2f), vec3(clamp(_e699, 0f, 1f))) * (0.8f + (0.5f * _e2090))) * _e2094), vec3((((max(_e2053, _e2066) * step(0f, _e2021)) * _e2071) * step(_e2096, 0.5f))));
continue;
} else {
break;
}
continuing {
let _e2220 = local_13;
phi_8286_ = _e2220;
phi_8284_ = (_e1968 + 1i);
}
}
let _e2224 = local_14;
phi_8285_ = _e2224;
}
let _e2103 = phi_8285_;
let _e2104 = w_1;
let _e2106 = given.uHits;
let _e2107 = (1f - _e2106);
let _e2111 = (_e2104 - vec2<f32>(0.13f, (0.2f - (0.22f * _e2107))));
let _e2114 = given.uKind[4i];
let _e2117 = ocDay;
let _e2122 = dot((_e2111 * vec2<f32>(1.4f, 1f)), _e2111);
param_236 = ((_e2104 * vec2<f32>(120f, 80f)) + vec2<f32>(0f, (9f * _e2107)));
let _e2131 = noise_f((&param_236));
param_237 = 0.45f;
param_238 = 0.75f;
param_239 = ((_e2131 * 0.8f) + 0.1f);
let _e2134 = ocUp_f((&param_237), (&param_238), (&param_239));
phi_8287_ = mix(_e2103, (mix(vec3<f32>(0.97f, 0.97f, 0.97f), _e2114, vec3(_e1701)) * _e2117), vec3(((((1f - _e1700) * _e2106) * exp((_e2122 * -45f))) * _e2134)));
}
let _e2139 = phi_8287_;
param_240 = _e2139;
let _e2140 = (*p_5);
param_241 = _e2140;
param_242 = vec3<f32>(0.16f, 0.15f, 0.18f);
let _e2141 = ocBirds_f((&param_240), (&param_241), (&param_242));
return _e2141;
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_243: vec2<f32>;
var param_244: f32;
var phi_7659_: f32;
var phi_7658_: f32;
var phi_7657_: i32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
phi_7659_ = 0.5f;
phi_7658_ = 0f;
phi_7657_ = 0i;
loop {
let _e505 = phi_7659_;
let _e507 = phi_7658_;
let _e509 = phi_7657_;
local_15 = _e507;
if (_e509 < 5i) {
let _e511 = (*p_6);
param_243 = _e511;
let _e512 = noise_f((&param_243));
param_244 = 0.5f;
let _e515 = rot_f((&param_244));
let _e516 = (*p_6);
(*p_6) = (((_e515 * _e516) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_16 = (_e505 * 0.5f);
local_17 = (_e507 + (_e505 * _e512));
continue;
} else {
break;
}
continuing {
let _e526 = local_16;
phi_7659_ = _e526;
let _e529 = local_17;
phi_7658_ = _e529;
phi_7657_ = (_e509 + 1i);
}
}
let _e523 = local_15;
return _e523;
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_245: vec2<f32>;
var param_246: vec2<f32>;
let _e504 = (*p_7);
param_245 = _e504;
let _e505 = hash21_f((&param_245));
let _e506 = (*p_7);
param_246 = ((_e506 + vec2(_e505)) + vec2<f32>(17.3f, 17.3f));
let _e510 = hash21_f((&param_246));
return vec2<f32>(_e505, _e510);
}
fn ocScrub_f(g_1: ptr<function, vec2<f32>>, f_1: ptr<function, f32>, want: ptr<function, f32>, soft_1: ptr<function, f32>) -> vec2<f32> {
var j: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
let _e512 = (*g_1);
let _e513 = (*f_1);
let _e515 = floor((_e512 * _e513));
param_247 = _e515;
let _e516 = hash22_f((&param_247));
j = _e516;
let _e517 = (*g_1);
let _e518 = (*f_1);
let _e524 = ((((_e517 * _e518) - _e515) - vec2<f32>(0.5f, 0.5f)) - ((_e516 - vec2<f32>(0.5f, 0.5f)) * 0.56f));
let _e526 = j[0u];
let _e528 = (0.1f + (0.2f * _e526));
param_248 = (_e515 + vec2<f32>(11f, 11f));
let _e530 = hash21_f((&param_248));
let _e531 = (*want);
let _e536 = (*soft_1);
let _e537 = (*f_1);
param_249 = (length((_e524 * vec2<f32>(1f, 0.7f))) - _e528);
param_250 = ((_e536 * _e537) + 0.05f);
let _e540 = ocIn_f((&param_249), (&param_250));
let _e545 = (*soft_1);
let _e546 = (*f_1);
param_251 = (length(((_e524 * vec2<f32>(1f, 0.5f)) + vec2<f32>(0.04f, 0.16f))) - _e528);
param_252 = ((_e545 * _e546) + 0.12f);
let _e549 = ocIn_f((&param_251), (&param_252));
return (vec2<f32>(_e540, _e549) * step(_e530, _e531));
}
fn ocGrey_f(c_7: ptr<function, vec3<f32>>) -> f32 {
let _e502 = (*c_7);
return dot(_e502, vec3<f32>(0.3f, 0.55f, 0.15f));
}
fn ocDye_f(j_1: ptr<function, f32>, q_2: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> vec3<f32> {
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
let _e509 = (*j_1);
let _e510 = (_e509 * 1.7f);
param_253 = (_e510 - (floor((_e510 / 4f)) * 4f));
let _e515 = kindColour_f((&param_253));
let _e516 = (*j_1);
let _e521 = (*q_2);
let _e523 = (*j_1);
param_254 = ((_e521 * vec2<f32>(7f, 9f)) + vec2(_e523));
let _e526 = noise_f((&param_254));
let _e529 = (*j_1);
let _e535 = (*q_2)[0u];
let _e537 = (*q_2)[1u];
let _e545 = given.uLoop;
let _e546 = (*j_1);
let _e553 = given.uTexture;
let _e558 = (*s);
param_255 = 0.05f;
param_256 = 0.058f;
param_257 = abs(_e558);
let _e560 = ocUp_f((&param_255), (&param_256), (&param_257));
return (((mix(_e515, vec3<f32>(0.94f, 0.9f, 0.8f), vec3((0.18f + (0.04f * _e516)))) * ((0.9f + (0.18f * _e526)) + ((0.1f * step(0.5f, fract((_e529 * 0.5f)))) * cos(((_e535 - _e537) * 190f))))) * (1f + ((0.25f * cos((6.2831855f * (_e545 - (_e546 * 0.11111111f))))) * (0.3f + _e553)))) * (1f - (0.6f * _e560)));
}
fn ocRow_f(h_4: ptr<function, f32>, v_1: ptr<function, vec2<f32>>, r_3: ptr<function, f32>, n_2: ptr<function, f32>, seed_1: ptr<function, f32>, px: ptr<function, f32>) -> vec2<f32> {
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var e_1: vec2<f32>;
var along: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
let _e523 = ocV[1u];
let _e525 = ocV[0u];
let _e530 = (*n_2);
let _e531 = (((atan2(_e523, (_e525 + 0.00001f)) * 0.15915494f) + 0.5f) * _e530);
let _e532 = floor(_e531);
let _e533 = (*seed_1);
param_258 = vec2<f32>(_e532, _e533);
let _e535 = hash21_f((&param_258));
let _e536 = ocR;
let _e538 = (*n_2);
let _e540 = ocSide;
let _e541 = ocWood;
let _e546 = (*seed_1);
param_259 = vec2<f32>((_e531 * 0.09f), _e546);
let _e548 = noise_f((&param_259));
let _e549 = ocWood;
param_260 = 0.36f;
param_261 = 0.42f;
param_262 = (_e548 + (0.55f * _e549));
let _e552 = ocUp_f((&param_260), (&param_261), (&param_262));
let _e553 = (step((0.14f - (0.14f * _e541)), _e535) * _e552);
let _e554 = ocV;
let _e555 = ocV;
e_1 = (_e554 / vec2(max(length(_e555), 0.01f)));
let _e561 = e_1[1u];
let _e564 = e_1[0u];
let _e566 = vec2<f32>(-(_e561), (_e564 * _e540));
along = _e566;
let _e569 = (((_e531 - _e532) - 0.5f) * ((6.2831855f * _e536) / _e538));
let _e572 = given.uOwn[7i];
let _e583 = ((((0.09f + (0.08f * max(-(_e572), 0f))) * (0.4f + (0.6f * fract((_e535 * 7f))))) * _e553) + 0.0001f);
let _e584 = (*h_4);
let _e585 = ocH;
let _e587 = (*v_1);
let _e590 = (*r_3);
let _e593 = ((_e584 + (((_e585 * _e569) * dot(_e566, _e587)) / _e590)) / _e583);
let _e595 = along[0u];
let _e597 = (*v_1)[1u];
let _e600 = along[1u];
let _e602 = (*v_1)[0u];
param_263 = 0f;
param_264 = 0.3f;
param_265 = _e593;
let _e617 = ocUp_f((&param_263), (&param_264), (&param_265));
param_266 = -0.03f;
param_267 = 0.02f;
param_268 = _e593;
let _e621 = ocUp_f((&param_266), (&param_267), (&param_268));
param_269 = (abs((_e569 * (abs(((_e595 * _e597) - (_e600 * _e602))) + 0.12f))) - ((((_e583 * (0.17f + (0.13f * fract((_e535 * 37f))))) * pow(clamp((1f - _e593), 0f, 1f), 0.6f)) * (0.25f + (0.75f * _e617))) * _e621));
let _e625 = (*px);
param_270 = _e625;
let _e626 = ocIn_f((&param_269), (&param_270));
return vec2<f32>((((_e553 * _e626) * step(_e593, 1f)) * step(-0.03f, _e593)), clamp(_e593, 0f, 1f));
}
fn ocBed_f(q_3: ptr<function, vec2<f32>>, h_5: ptr<function, f32>) -> f32 {
var phi_7661_: f32;
let _e504 = (*q_3)[1u];
let _e506 = select(-1f, 1f, (_e504 > 0f));
if (_e506 > 0f) {
let _e509 = (*q_3)[0u];
phi_7661_ = (2f * floor(((_e509 * 0.5f) + 0.5f)));
} else {
let _e515 = (*q_3)[0u];
phi_7661_ = ((2f * floor((((_e515 - 1f) * 0.5f) + 0.5f))) + 1f);
}
let _e523 = phi_7661_;
ocK = _e523;
let _e524 = (*h_5);
let _e525 = (*h_5);
ocR = sqrt((0.25f + (_e524 * _e525)));
ocSide = _e506;
let _e530 = (*q_3)[0u];
let _e531 = ocK;
let _e533 = (*q_3)[1u];
let _e535 = (*h_5);
ocV = vec2<f32>((_e530 - _e531), (abs(_e533) - _e535));
let _e538 = ocV;
let _e540 = ocR;
return ((length(_e538) - _e540) * _e506);
}
fn ocAge_f(j_2: ptr<function, f32>) -> vec2<f32> {
let _e503 = given.uLoop;
let _e504 = (*j_2);
let _e508 = sin((6.2831855f * (_e503 - (_e504 * 0.11111111f))));
let _e509 = ocForm;
let _e512 = ocForm;
let _e515 = (*j_2);
let _e521 = given.uTime;
let _e523 = (*j_2);
let _e529 = (*j_2);
return vec2<f32>(((((0.32f + (select(0.5f, 0.15f, (_e509 > 0f)) * _e512)) - (_e515 * 0.052f)) + (0.014f * _e508)) + (0.02f * sin(((_e521 * 0.021f) - (_e523 * 0.7f))))), ((_e529 * 0.052f) + (0.012f * _e508)));
}
fn ocValley_f(g_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var q_4: vec2<f32>;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
param_271 = -1.02f;
let _e508 = rot_f((&param_271));
let _e509 = (*g_2);
q_4 = (_e508 * (_e509 - vec2<f32>(0.45f, 1.25f)));
let _e513 = q_4[0u];
let _e515 = q_4[1u];
let _e521 = q_4[0u];
let _e527 = q_4[1u];
let _e528 = q_4[0u];
let _e534 = q_4[0u];
q_4 = vec2<f32>(((_e513 + (0.2f * sin(((_e515 * 1.1f) + 0.6f)))) + (0.16f * sin(((_e521 * 1.7f) + 1f)))), ((_e527 + (0.36f * sin(((_e528 * 0.62f) + 0.4f)))) + (0.1f * sin((_e534 * 2.3f)))));
let _e540 = q_4[0u];
let _e541 = q_4[1u];
let _e542 = q_4[0u];
let _e548 = ocBend;
let _e549 = q_4[0u];
param_272 = (_e549 + 1f);
let _e551 = ocHump_f((&param_272));
let _e555 = given.uLow;
let _e557 = q_4[0u];
param_273 = _e557;
let _e558 = ocHump_f((&param_273));
let _e562 = given.uMid;
let _e564 = q_4[0u];
param_274 = (_e564 + 2f);
let _e566 = ocHump_f((&param_274));
let _e570 = given.uHigh;
let _e572 = q_4[0u];
param_275 = (_e572 + 3.4f);
let _e574 = ocHump_f((&param_275));
return vec2<f32>(_e540, (_e541 / (((((1f + (0.2f * sin(((_e542 * 1.05f) + 1.9f)))) + (_e548 * _e551)) + ((0.12f * _e555) * _e558)) + ((0.2f * _e562) * _e566)) + ((0.3f * _e570) * _e574))));
}
fn ocPlain_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_276: vec2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var g_3: vec2<f32>;
var q_5: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: f32;
var a_3: vec2<f32>;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: f32;
var m_1: vec2<f32>;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: vec2<f32>;
var param_302: vec2<f32>;
var a_4: vec2<f32>;
var param_303: f32;
var b_4: vec2<f32>;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: vec2<f32>;
var param_313: vec2<f32>;
var param_314: f32;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: vec2<f32>;
var param_318: vec2<f32>;
var a_5: vec2<f32>;
var param_319: f32;
var param_320: vec2<f32>;
var param_321: f32;
var param_322: f32;
var param_323: vec2<f32>;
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
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var o: vec2<f32>;
var cell: vec2<f32>;
var f_2: vec2<f32>;
var param_341: f32;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: vec3<f32>;
var param_348: vec2<f32>;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var snd_1: vec4<f32>;
var param_352: vec2<f32>;
var param_353: vec3<f32>;
var lq: vec2<f32>;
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
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var sc: vec2<f32>;
var param_370: vec2<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: vec3<f32>;
var param_375: f32;
var param_376: vec2<f32>;
var param_377: vec2<f32>;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: vec2<f32>;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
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
var param_413: f32;
var param_414: f32;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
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
var param_435: vec2<f32>;
var param_436: vec2<f32>;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: vec3<f32>;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: vec3<f32>;
var param_452: vec3<f32>;
var param_453: vec2<f32>;
var param_454: vec3<f32>;
var phi_7733_: f32;
var phi_7722_: f32;
var phi_7665_: i32;
var phi_7663_: i32;
var phi_7954_: f32;
var phi_7664_: i32;
var phi_7713_: f32;
var phi_7707_: f32;
var phi_7700_: bool;
var phi_7696_: f32;
var phi_7692_: f32;
var phi_7666_: f32;
var phi_7667_: f32;
var phi_7668_: f32;
var phi_7669_: f32;
var phi_1586_: bool;
var phi_1587_: bool;
var phi_7712_: f32;
var phi_7706_: f32;
var phi_7699_: bool;
var phi_7695_: f32;
var phi_7691_: f32;
var phi_7683_: bool;
var local_18: i32;
var phi_7703_: vec2<f32>;
var phi_7716_: f32;
var phi_8040_: f32;
var phi_7966_: f32;
var phi_8041_: f32;
var phi_8039_: f32;
var phi_7955_: f32;
var phi_7952_: f32;
var phi_7830_: f32;
var phi_7752_: f32;
var phi_7993_: f32;
var phi_7968_: f32;
var phi_7755_: f32;
var phi_7754_: i32;
var phi_7994_: f32;
var phi_7969_: f32;
var phi_7929_: f32;
var phi_8095_: f32;
var phi_8088_: f32;
var phi_8043_: f32;
var phi_7992_: f32;
var phi_7967_: f32;
var phi_7928_: f32;
var phi_7991_: f32;
var phi_7951_: f32;
var phi_7927_: f32;
var phi_8015_: f32;
var phi_7905_: vec3<f32>;
var phi_7886_: f32;
var phi_7778_: f32;
var phi_7769_: f32;
var phi_7758_: f32;
var phi_7757_: f32;
var phi_7756_: i32;
var phi_2068_: bool;
var phi_8080_: vec3<f32>;
var phi_8074_: f32;
var phi_8018_: f32;
var phi_2116_: bool;
var phi_8056_: f32;
var phi_8054_: f32;
var phi_8076_: vec3<f32>;
var phi_8070_: f32;
var phi_8055_: f32;
var phi_8053_: f32;
var phi_8050_: f32;
var phi_8044_: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var phi_7790_: f32;
var phi_7759_: vec2<f32>;
var phi_7760_: vec2<f32>;
var phi_7761_: vec3<f32>;
var phi_7762_: vec3<f32>;
var phi_7763_: vec3<f32>;
var phi_7792_: f32;
var phi_7789_: f32;
var phi_7785_: f32;
var phi_7765_: vec3<f32>;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var phi_7852_: f32;
var phi_7809_: vec3<f32>;
var local_31: f32;
var phi_7822_: vec2<f32>;
var phi_7842_: vec3<f32>;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var phi_7864_: vec3<f32>;
var local_35: f32;
var phi_7856_: vec3<f32>;
var phi_7857_: f32;
var phi_7858_: vec3<f32>;
var local_36: f32;
var local_37: f32;
var phi_7867_: vec3<f32>;
var phi_7940_: vec3<f32>;
var local_38: f32;
var local_39: f32;
var local_40: vec3<f32>;
var phi_7980_: vec3<f32>;
var phi_8009_: vec3<f32>;
var phi_8012_: f32;
var phi_8011_: vec3<f32>;
var local_41: f32;
var local_42: f32;
var local_43: i32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: bool;
var local_48: f32;
var local_49: f32;
var local_50: f32;
var local_51: f32;
var local_52: f32;
var local_53: f32;
var local_54: vec3<f32>;
var local_55: f32;
var local_56: f32;
var local_57: f32;
var local_58: f32;
var local_59: f32;
let _e694 = ocHz;
let _e696 = (*p_8)[1u];
let _e697 = (_e694 - _e696);
let _e698 = ocLow;
let _e699 = ocMist;
let _e701 = ocSun;
let _e703 = (*p_8)[0u];
let _e705 = ocSunAt[0u];
let _e707 = abs((_e703 - _e705));
let _e713 = mix(mix(_e698, _e699, vec3<f32>(0.5f, 0.5f, 0.5f)), _e701, vec3((0.5f * exp((_e707 * -2.4f)))));
if (_e697 < 0.004f) {
let _e715 = (*p_8);
param_276 = _e715;
let _e716 = ocSky_f((&param_276));
param_277 = 0.06f;
param_278 = 0f;
param_279 = -(_e697);
let _e718 = ocUp_f((&param_277), (&param_278), (&param_279));
let _e723 = given.uOwn[6i];
let _e725 = max(-(_e723), 0f);
let _e730 = ocDay;
return ((mix(_e716, _e713, vec3(_e718)) * (1f - _e725)) + (((vec3<f32>(0.95f, 0.91f, 0.82f) * _e725) * 0.97f) * mix(vec3<f32>(1f, 1f, 1f), _e730, vec3<f32>(0.3f, 0.3f, 0.3f))));
}
let _e734 = ocH;
let _e736 = ((0.95f * _e734) / _e697);
let _e737 = (*p_8)[0u];
let _e740 = vec2<f32>(((_e737 * _e736) * 1.0526316f), _e736);
g_3 = _e740;
let _e741 = ocPx;
let _e742 = (_e741 * _e736);
let _e746 = ((_e742 * 1.0526316f) * (1f + (0.45f * _e736)));
param_280 = _e740;
let _e747 = ocValley_f((&param_280));
q_5 = _e747;
let _e750 = given.uOwn[7i];
let _e752 = max(-(_e750), 0f);
let _e754 = (0.09f + (0.08f * _e752));
let _e755 = ocH;
param_281 = (_e740 * (1f - (_e754 / _e755)));
let _e759 = ocValley_f((&param_281));
param_282 = (_e740 + vec2<f32>(0.07f, 0.343f));
let _e761 = ocValley_f((&param_282));
param_283 = -1.02f;
let _e762 = rot_f((&param_283));
param_284 = -1.02f;
let _e765 = rot_f((&param_284));
phi_7952_ = 0f;
phi_7830_ = 0f;
phi_7752_ = 0f;
if (_e752 < 1f) {
phi_7733_ = 0f;
phi_7722_ = 0f;
phi_7665_ = 0i;
phi_7663_ = 0i;
phi_7954_ = 0f;
loop {
let _e770 = phi_7733_;
let _e772 = phi_7722_;
let _e774 = phi_7665_;
let _e776 = phi_7663_;
let _e778 = phi_7954_;
local_50 = _e778;
local_51 = _e770;
local_52 = _e772;
if (_e776 < 6i) {
a_3 = vec2<f32>(0f, 0f);
phi_7664_ = _e774;
phi_7713_ = 0f;
phi_7707_ = 0f;
phi_7700_ = false;
phi_7696_ = 0f;
phi_7692_ = 0f;
loop {
let _e781 = phi_7664_;
let _e783 = phi_7713_;
let _e785 = phi_7707_;
let _e787 = phi_7700_;
let _e789 = phi_7696_;
let _e791 = phi_7692_;
local_18 = _e781;
phi_7712_ = _e783;
phi_7706_ = _e785;
phi_7699_ = _e787;
phi_7695_ = _e789;
phi_7691_ = _e791;
phi_7683_ = false;
if (_e781 < 8i) {
let _e793 = (_e781 > 3i);
let _e794 = (_e781 & 3i);
let _e795 = (_e794 == 0i);
local_47 = _e793;
if _e795 {
phi_7667_ = 3f;
} else {
if (_e794 == 1i) {
phi_7666_ = 7f;
} else {
phi_7666_ = select(-8f, -3f, (_e794 == 2i));
}
let _e800 = phi_7666_;
phi_7667_ = _e800;
}
let _e802 = phi_7667_;
local_46 = _e802;
if _e795 {
phi_7669_ = 33f;
} else {
if (_e794 == 1i) {
phi_7668_ = 30f;
} else {
phi_7668_ = select(52f, 40f, (_e794 == 2i));
}
let _e807 = phi_7668_;
phi_7669_ = _e807;
}
let _e809 = phi_7669_;
param_285 = _e802;
let _e810 = ocAge_f((&param_285));
a_3 = _e810;
let _e812 = a_3[1u];
param_286 = (_e747 - vec2<f32>(_e812, 0f));
let _e816 = a_3[0u];
param_287 = _e816;
let _e817 = ocBed_f((&param_286), (&param_287));
let _e820 = a_3[1u];
param_288 = (select(_e759, _e761, vec2(_e793)) - vec2<f32>(_e820, 0f));
let _e823 = a_3[0u];
param_289 = _e823;
let _e824 = ocBed_f((&param_288), (&param_289));
let _e826 = ((_e817 * _e824) < 0f);
local_45 = _e809;
local_48 = _e824;
local_49 = _e817;
phi_1587_ = _e826;
if !(_e826) {
let _e828 = !(_e793);
phi_1586_ = _e828;
if _e828 {
phi_1586_ = (min(abs(_e817), abs(_e824)) < 0.012f);
}
let _e834 = phi_1586_;
phi_1587_ = _e834;
}
let _e836 = phi_1587_;
if _e836 {
phi_7712_ = _e809;
phi_7706_ = _e802;
phi_7699_ = _e793;
phi_7695_ = _e824;
phi_7691_ = _e817;
phi_7683_ = true;
break;
}
continue;
} else {
break;
}
continuing {
phi_7664_ = (_e781 + 1i);
let _e2267 = local_45;
phi_7713_ = _e2267;
let _e2270 = local_46;
phi_7707_ = _e2270;
let _e2273 = local_47;
phi_7700_ = _e2273;
let _e2276 = local_48;
phi_7696_ = _e2276;
let _e2279 = local_49;
phi_7692_ = _e2279;
}
}
let _e839 = phi_7712_;
let _e841 = phi_7706_;
let _e843 = phi_7699_;
let _e845 = phi_7695_;
let _e847 = phi_7691_;
let _e849 = phi_7683_;
let _e851 = local_18;
local_43 = (_e851 + 1i);
if !(_e849) {
break;
}
let _e859 = clamp((_e847 / ((_e847 - _e845) + select(-0.0001f, 0.0001f, (_e847 > _e845)))), 0f, 1f);
let _e860 = (_e754 * _e859);
if _e843 {
phi_7703_ = _e747;
} else {
let _e861 = ocH;
param_290 = (_e740 * (1f - (_e860 / _e861)));
let _e865 = ocValley_f((&param_290));
phi_7703_ = _e865;
}
let _e867 = phi_7703_;
let _e869 = a_3[1u];
param_291 = (_e867 - vec2<f32>(_e869, 0f));
let _e873 = a_3[0u];
param_292 = _e873;
let _e874 = ocBed_f((&param_291), (&param_292));
let _e878 = ocK;
if _e843 {
phi_7716_ = 0.012f;
} else {
phi_7716_ = (_e742 * 0.7368421f);
}
let _e883 = phi_7716_;
param_293 = _e860;
param_294 = select((_e762 * normalize(_e740)), (_e765 * vec2<f32>(0.2f, 0.98f)), vec2(_e843));
param_295 = select(length(_e740), 1000f, _e843);
param_296 = _e839;
param_297 = ((_e878 * 7f) + _e841);
param_298 = _e883;
let _e884 = ocRow_f((&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298));
m_1 = _e884;
if _e843 {
let _e886 = m_1[0u];
phi_8041_ = max(_e770, (_e886 * (1f - (0.6f * _e859))));
phi_8039_ = _e772;
phi_7955_ = _e778;
} else {
param_299 = (abs(_e874) - 0.025f);
param_300 = 0.015f;
let _e893 = ocIn_f((&param_299), (&param_300));
let _e895 = m_1[0u];
m_1[0u] = (_e895 * _e893);
let _e897 = m_1[0u];
phi_8040_ = _e772;
phi_7966_ = _e778;
if (_e897 > _e772) {
let _e899 = m_1[0u];
let _e901 = m_1[1u];
phi_8040_ = _e899;
phi_7966_ = _e901;
}
let _e903 = phi_8040_;
let _e905 = phi_7966_;
phi_8041_ = _e770;
phi_8039_ = _e903;
phi_7955_ = _e905;
}
let _e907 = phi_8041_;
let _e909 = phi_8039_;
let _e911 = phi_7955_;
local_41 = _e907;
local_42 = _e909;
local_44 = _e911;
continue;
} else {
break;
}
continuing {
let _e2253 = local_41;
phi_7733_ = _e2253;
let _e2256 = local_42;
phi_7722_ = _e2256;
let _e2259 = local_43;
phi_7665_ = _e2259;
phi_7663_ = (_e776 + 1i);
let _e2263 = local_44;
phi_7954_ = _e2263;
}
}
let _e2302 = local_50;
phi_7952_ = _e2302;
let _e2305 = local_51;
phi_7830_ = _e2305;
let _e2308 = local_52;
phi_7752_ = _e2308;
}
let _e914 = phi_7952_;
let _e916 = phi_7830_;
let _e918 = phi_7752_;
let _e919 = (_e752 > 0f);
phi_7991_ = 1f;
phi_7951_ = _e914;
phi_7927_ = _e918;
if _e919 {
phi_7993_ = 1f;
phi_7968_ = _e914;
phi_7755_ = (_e918 * (1f - _e752));
phi_7754_ = 0i;
loop {
let _e923 = phi_7993_;
let _e925 = phi_7968_;
let _e927 = phi_7755_;
let _e929 = phi_7754_;
phi_7992_ = _e923;
phi_7967_ = _e925;
phi_7928_ = _e927;
if (_e929 < 20i) {
let _e931 = f32(_e929);
let _e932 = ocH;
let _e936 = ((0.85f * _e932) * exp2((_e931 * 0.17f)));
let _e937 = ocH;
let _e942 = (((((0.95f * _e937) / _e936) - _e697) * _e936) * 1.0526316f);
if ((_e942 < 0f) || (_e942 > 0.3f)) {
phi_8095_ = _e923;
phi_8088_ = _e925;
phi_8043_ = _e927;
continue;
}
let _e946 = (*p_8)[0u];
let _e947 = (_e946 * _e936);
let _e950 = (0.37f * _e931);
let _e951 = ((_e947 * 8.097167f) + _e950);
let _e952 = floor(_e951);
param_301 = vec2<f32>(_e952, (_e931 + 5f));
let _e955 = hash21_f((&param_301));
let _e961 = ((_e952 + 0.5f) + (0.5f * (_e955 - 0.5f)));
param_302 = vec2<f32>(((_e961 - _e950) * 0.13f), _e936);
let _e965 = ocValley_f((&param_302));
param_303 = 3f;
let _e966 = ocAge_f((&param_303));
a_4 = _e966;
param_304 = 7f;
let _e967 = ocAge_f((&param_304));
b_4 = _e967;
let _e969 = a_4[1u];
param_305 = (_e965 - vec2<f32>(_e969, 0f));
let _e973 = a_4[0u];
param_306 = _e973;
let _e974 = ocBed_f((&param_305), (&param_306));
let _e977 = b_4[1u];
param_307 = (_e965 - vec2<f32>(_e977, 0f));
let _e981 = b_4[0u];
param_308 = _e981;
let _e982 = ocBed_f((&param_307), (&param_308));
param_309 = 0.16f;
param_310 = 0.09f;
param_311 = min(abs(_e974), abs(_e982));
let _e989 = ocUp_f((&param_309), (&param_310), (&param_311));
let _e991 = ((((0.29f * _e752) * (0.55f + (0.45f * fract((_e955 * 57.3f))))) * _e989) + 0.001f);
let _e992 = (_e942 / _e991);
let _e995 = (((_e951 - _e961) * 0.13f) / _e991);
if ((_e992 > 1f) || (_e991 < 0.06f)) {
phi_8095_ = _e923;
phi_8088_ = _e925;
phi_8043_ = _e927;
continue;
}
let _e1003 = abs(_e995);
param_312 = vec2<f32>(((_e995 * 24f) + (_e955 * 40f)), ((_e992 * 17f) - (_e1003 * 30f)));
let _e1007 = noise_f((&param_312));
param_313 = vec2<f32>(((_e995 * 70f) + (_e955 * 90f)), ((_e992 * 40f) - (_e1003 * 60f)));
let _e1016 = noise_f((&param_313));
let _e1018 = ((0.6f * _e1007) + (0.5f * _e1016));
let _e1026 = (((0.11f + (0.04f * _e955)) * pow((1f - _e992), 0.6f)) * (0.7f + (0.6f * _e1018)));
let _e1028 = ocPx;
param_314 = (_e1003 - _e1026);
param_315 = (((_e1028 * _e936) * 1.0526316f) / _e991);
let _e1032 = ocIn_f((&param_314), (&param_315));
phi_7994_ = _e923;
phi_7969_ = _e925;
phi_7929_ = _e927;
if (_e1032 > _e927) {
phi_7994_ = ((0.35f + (0.9f * _e1018)) + (0.5f * clamp((0.5f + ((0.7f * _e995) / max(_e1026, 0.01f))), 0f, 1f)));
phi_7969_ = _e992;
phi_7929_ = _e1032;
}
let _e1044 = phi_7994_;
let _e1046 = phi_7969_;
let _e1048 = phi_7929_;
if (_e1032 > 0.9f) {
phi_7992_ = _e1044;
phi_7967_ = _e1046;
phi_7928_ = _e1048;
break;
}
phi_8095_ = _e1044;
phi_8088_ = _e1046;
phi_8043_ = _e1048;
continue;
} else {
break;
}
continuing {
let _e1051 = phi_8095_;
let _e1053 = phi_8088_;
let _e1055 = phi_8043_;
phi_7993_ = _e1051;
phi_7968_ = _e1053;
phi_7755_ = _e1055;
phi_7754_ = (_e929 + 1i);
}
}
let _e1058 = phi_7992_;
let _e1060 = phi_7967_;
let _e1062 = phi_7928_;
phi_7991_ = _e1058;
phi_7951_ = _e1060;
phi_7927_ = _e1062;
}
let _e1064 = phi_7991_;
let _e1066 = phi_7951_;
let _e1068 = phi_7927_;
let _e1070 = given.uCue;
let _e1073 = ((4f * _e1070) * (1f - _e1070));
let _e1075 = given.uDrone;
let _e1080 = ocWet;
let _e1083 = ocWet;
param_316 = (_e740 * 2.3f);
let _e1087 = noise_f((&param_316));
param_317 = (_e740 * 9f);
let _e1089 = noise_f((&param_317));
param_318 = (_e747 * vec2<f32>(40f, 60f));
let _e1091 = noise_f((&param_318));
let _e1095 = (_e1091 * clamp((1f - (_e746 * 30f)), 0f, 1f));
phi_8015_ = 0f;
phi_7905_ = vec3<f32>(0.5f, 0.5f, 0.5f);
phi_7886_ = 0f;
phi_7778_ = 0f;
phi_7769_ = 0f;
phi_7758_ = 20f;
phi_7757_ = 0f;
phi_7756_ = 0i;
loop {
let _e1097 = phi_8015_;
let _e1099 = phi_7905_;
let _e1101 = phi_7886_;
let _e1103 = phi_7778_;
let _e1105 = phi_7769_;
let _e1107 = phi_7758_;
let _e1109 = phi_7757_;
let _e1111 = phi_7756_;
local_19 = _e1109;
local_20 = _e1107;
local_21 = _e1107;
local_22 = _e1107;
local_23 = _e1107;
local_24 = _e1107;
local_25 = _e1107;
local_26 = _e1107;
local_27 = _e1105;
local_28 = _e1103;
local_29 = _e1109;
local_30 = _e1105;
local_31 = _e1105;
local_32 = _e1103;
local_33 = _e1105;
local_34 = _e1105;
local_35 = _e1109;
local_36 = _e1109;
local_37 = _e1109;
local_38 = _e1101;
local_39 = _e1101;
local_40 = _e1099;
if (_e1111 < 9i) {
let _e1113 = f32(_e1111);
param_319 = _e1113;
let _e1114 = ocAge_f((&param_319));
a_5 = _e1114;
let _e1116 = a_5[1u];
param_320 = (_e747 - vec2<f32>(_e1116, 0f));
let _e1120 = a_5[0u];
param_321 = _e1120;
let _e1121 = ocBed_f((&param_320), (&param_321));
local_53 = _e1121;
if (_e1111 == 0i) {
phi_8076_ = _e1099;
phi_8070_ = _e1101;
phi_8055_ = _e1103;
phi_8053_ = _e1105;
phi_8050_ = _e1107;
phi_8044_ = _e1121;
} else {
let _e1125 = given.uOwn[6i];
let _e1130 = ((max(-(_e1125), 0f) > 0f) && (_e1101 < 0.5f));
phi_2068_ = _e1130;
if _e1130 {
phi_2068_ = (abs(_e1121) < 0.062f);
}
let _e1134 = phi_2068_;
phi_8080_ = _e1099;
phi_8074_ = _e1101;
if _e1134 {
param_322 = _e1113;
param_323 = _e747;
param_324 = _e1121;
let _e1135 = ocDye_f((&param_322), (&param_323), (&param_324));
phi_8080_ = _e1135;
phi_8074_ = 1f;
}
let _e1137 = phi_8080_;
let _e1139 = phi_8074_;
phi_8018_ = _e1107;
if (((_e1097 * _e1121) < 0f) && (_e1107 > 10f)) {
phi_8018_ = ((_e1113 - 1f) + (_e1097 / (_e1097 - _e1121)));
}
let _e1149 = phi_8018_;
let _e1151 = (0.011f + (0.01f * _e1089));
let _e1154 = (_e1149 > 10f);
phi_2116_ = _e1154;
if !(_e1154) {
phi_2116_ = (_e1149 > (_e1113 - 0.6f));
}
let _e1159 = phi_2116_;
phi_8056_ = _e1103;
phi_8054_ = _e1105;
if _e1159 {
param_325 = (abs(_e1121) - _e1151);
param_326 = (_e746 + (_e1151 * 0.7f));
let _e1164 = ocIn_f((&param_325), (&param_326));
let _e1168 = ((_e1164 * (_e1151 / (_e1151 + _e746))) * (1f - (_e1113 * 0.083333336f)));
let _e1171 = given.uLoop;
phi_8056_ = (_e1103 + (_e1168 * (0.5f + (0.5f * cos((6.2831855f * (_e1171 - (_e1113 * 0.11111111f))))))));
phi_8054_ = max(_e1105, _e1168);
}
let _e1181 = phi_8056_;
let _e1183 = phi_8054_;
phi_8076_ = _e1137;
phi_8070_ = _e1139;
phi_8055_ = _e1181;
phi_8053_ = _e1183;
phi_8050_ = _e1149;
phi_8044_ = _e1109;
}
let _e1185 = phi_8076_;
let _e1187 = phi_8070_;
let _e1189 = phi_8055_;
let _e1191 = phi_8053_;
let _e1193 = phi_8050_;
let _e1195 = phi_8044_;
local_54 = _e1185;
local_55 = _e1187;
local_56 = _e1189;
local_57 = _e1191;
local_58 = _e1193;
local_59 = _e1195;
continue;
} else {
break;
}
continuing {
let _e2327 = local_53;
phi_8015_ = _e2327;
let _e2330 = local_54;
phi_7905_ = _e2330;
let _e2333 = local_55;
phi_7886_ = _e2333;
let _e2336 = local_56;
phi_7778_ = _e2336;
let _e2339 = local_57;
phi_7769_ = _e2339;
let _e2342 = local_58;
phi_7758_ = _e2342;
let _e2345 = local_59;
phi_7757_ = _e2345;
phi_7756_ = (_e1111 + 1i);
}
}
let _e1198 = q_5[1u];
let _e1200 = local_19;
let _e1203 = select(0f, 1f, ((_e1200 * _e1198) < 0f));
let _e1205 = local_20;
let _e1206 = (_e1205 < 10f);
if _e1206 {
let _e1208 = local_21;
let _e1209 = floor(_e1208);
let _e1214 = (_e1209 + 1f);
param_327 = 0.2f;
param_328 = 0.9f;
param_329 = (fract((_e1214 * 0.37f)) + (0.5f * (_e1087 - 0.5f)));
let _e1220 = ocUp_f((&param_327), (&param_328), (&param_329));
param_330 = _e1214;
let _e1223 = hash11_f((&param_330));
param_331 = 0.3f;
param_332 = 0.9f;
param_333 = _e1223;
let _e1224 = ocUp_f((&param_331), (&param_332), (&param_333));
let _e1233 = local_22;
let _e1236 = local_23;
let _e1241 = local_24;
let _e1254 = local_25;
param_334 = 0.85f;
param_335 = 0.1f;
param_336 = (_e1254 + (0.3f * (_e1089 - 0.5f)));
let _e1256 = ocUp_f((&param_334), (&param_335), (&param_336));
phi_7790_ = 1f;
if (max(_e750, 0f) > 0f) {
let _e1263 = ocV[1u];
let _e1265 = ocV[0u];
let _e1269 = ocK;
param_337 = (_e1214 + _e1269);
let _e1271 = hash11_f((&param_337));
let _e1272 = ((atan2(_e1263, (_e1265 + 0.00001f)) * 3.2f) + _e1271);
let _e1275 = local_26;
let _e1276 = (_e1275 * 2f);
param_338 = ((0.006f - (0.5f * _e746)) - abs(min((abs((fract(_e1276) - 0.5f)) * 0.09f), ((0.5f - abs((fract(_e1272) - 0.5f))) * 0.12f))));
param_339 = (0.004f + _e746);
let _e1291 = ocIn_f((&param_338), (&param_339));
param_340 = vec2<f32>(floor(_e1272), (floor((_e1276 + 0.5f)) + (3f * _e1214)));
let _e1298 = hash21_f((&param_340));
phi_7790_ = (_e1291 * step(0.2f, _e1298));
}
let _e1302 = phi_7790_;
phi_7789_ = _e1302;
phi_7785_ = (_e1209 - (floor((_e1209 / 2f)) * 2f));
phi_7765_ = mix((mix(mix(vec3<f32>(0.87f, 0.79f, 0.6f), vec3<f32>(0.63f, 0.65f, 0.51f), vec3(_e1220)), vec3<f32>(0.7f, 0.6f, 0.48f), vec3((0.5f * _e1224))) * (1f + (clamp(((0.06f / (_e746 + 0.03f)) - 0.3f), 0f, 1f) * ((0.2f * cos((_e1236 * 12.566371f))) + (0.1f * cos(((_e1241 * 31.415928f) + (3f * _e1087)))))))), vec3<f32>(0.93f, 0.86f, 0.7f), vec3((0.9f * _e1256)));
} else {
let _e1303 = q_5[1u];
if (_e1303 > 2.3f) {
phi_7760_ = vec2<f32>(5f, -2f);
} else {
let _e1305 = q_5[1u];
if (_e1305 > 0f) {
phi_7759_ = vec2<f32>(3.1f, 2.2f);
} else {
let _e1307 = q_5[1u];
phi_7759_ = select(vec2<f32>(-4f, 6f), vec2<f32>(-1.5f, 0.4f), vec2((_e1307 > -1.9f)));
}
let _e1312 = phi_7759_;
phi_7760_ = _e1312;
}
let _e1314 = phi_7760_;
let _e1315 = (_e740 - _e1314);
o = _e1315;
let _e1318 = g_3[0u];
let _e1321 = g_3[1u];
let _e1328 = ((length(_e1315) + (0.12f * sin(((_e1318 * 1.3f) + _e1321)))) + (0.05f * (_e1087 - 0.5f)));
let _e1330 = o[1u];
let _e1332 = o[0u];
let _e1335 = (_e1328 * 7f);
let _e1339 = vec2<f32>(((atan2(_e1330, _e1332) * 3f) + (0.37f * floor(_e1335))), _e1335);
let _e1340 = floor(_e1339);
cell = _e1340;
f_2 = (_e1339 - _e1340);
let _e1343 = cell[1u];
param_341 = (_e1343 + 3f);
let _e1345 = hash11_f((&param_341));
param_342 = _e1340;
let _e1346 = hash21_f((&param_342));
if (_e1345 < 0.4f) {
phi_7762_ = mix(vec3<f32>(0.87f, 0.79f, 0.6f), vec3<f32>(0.7f, 0.6f, 0.48f), vec3((_e1345 * 2f)));
} else {
if (_e1345 < 0.8f) {
phi_7761_ = vec3<f32>(0.63f, 0.65f, 0.51f);
} else {
phi_7761_ = vec3<f32>(0.522f, 0.554f, 0.45f);
}
let _e1353 = phi_7761_;
phi_7762_ = _e1353;
}
let _e1355 = phi_7762_;
let _e1358 = given.uOwn[2i];
let _e1363 = given.uOwn[3i];
let _e1366 = (max(-(_e1358), 0f) * max(-(_e1363), 0f));
phi_7763_ = _e1355;
if (_e1366 > 0f) {
phi_7763_ = mix(_e1355, mix(vec3<f32>(0.87f, 0.79f, 0.6f), vec3<f32>(0.7f, 0.6f, 0.48f), vec3(_e1087)), vec3((0.9f * _e1366)));
}
let _e1374 = phi_7763_;
phi_7792_ = 1f;
if (max(_e750, 0f) > 0f) {
let _e1399 = f_2[0u];
let _e1400 = f_2[0u];
let _e1406 = f_2[1u];
let _e1407 = f_2[1u];
param_343 = ((0.012f - min(((min(_e1399, (1f - _e1400)) * _e1328) * 0.33333334f), (min(_e1406, (1f - _e1407)) * 0.14285715f))) + (0.014f * (_e1089 - 0.5f)));
param_344 = (0.004f + _e746);
let _e1417 = ocIn_f((&param_343), (&param_344));
phi_7792_ = (_e1417 * step(0.25f, _e1346));
}
let _e1421 = phi_7792_;
let _e1426 = f_2[0u];
let _e1427 = f_2[0u];
let _e1433 = f_2[1u];
let _e1434 = f_2[1u];
param_345 = (min(((min(_e1426, (1f - _e1427)) * _e1328) * 0.33333334f), (min(_e1433, (1f - _e1434)) * 0.14285715f)) - 0.008f);
param_346 = _e746;
let _e1440 = ocIn_f((&param_345), (&param_346));
phi_7789_ = _e1421;
phi_7785_ = step(0.45f, _e1346);
phi_7765_ = ((mix(_e1374, select(vec3<f32>(0.63f, 0.65f, 0.51f), vec3<f32>(0.87f, 0.79f, 0.6f), vec3((_e1346 < 0.5f))), vec3(((0.45f * _e1346) * (1f - _e1366)))) * (1f + (((0.1f * cos((_e1328 * 88f))) * clamp((1f - (_e746 * 26f)), 0f, 1f)) * (1f - (0.85f * _e1366))))) * (1f - (((0.3f * (1f - (0.9f * _e1366))) * _e1440) * clamp((0.03f / _e746), 0f, 1f))));
}
let _e1448 = phi_7789_;
let _e1450 = phi_7785_;
let _e1452 = phi_7765_;
let _e1459 = (_e1452 * (((0.84f + (0.22f * _e1089)) + (0.16f * _e1095)) + (0.1f * _e1087)));
let _e1461 = ocGold;
let _e1464 = mix(_e1459, (vec3<f32>(1.15f, 0.75f, 0.5f) * _e1459), vec3((0.7f * _e1461)));
param_347 = _e1464;
let _e1465 = ocGrey_f((&param_347));
let _e1469 = ocCold;
let _e1476 = given.uTime;
param_348 = (((_e740 * 0.62f) + vec2<f32>(2f, 2f)) + vec2<f32>((_e1476 * 0.006f), 0f));
let _e1480 = noise_f((&param_348));
param_349 = 0.3f;
param_350 = 0.7f;
param_351 = _e1480;
let _e1481 = ocUp_f((&param_349), (&param_350), (&param_351));
let _e1486 = local_27;
let _e1491 = local_28;
let _e1494 = given.uTexture;
let _e1500 = mix(mix((mix(_e1464, (vec3<f32>(0.96f, 1f, 1.06f) * (0.72f + (0.36f * _e1465))), vec3((0.92f * _e1469))) * (0.84f + (0.3f * _e1481))), vec3<f32>(0.21600002f, 0.246f, 0.21600002f), vec3((_e1486 * 0.8f))), vec3<f32>(0.98f, 0.9f, 0.68f), vec3(min(((0.5f * _e1491) * (0.3f + (3f * _e1494))), 0.9f)));
let _e1501 = (*p_8)[0u];
let _e1504 = (*p_8)[1u];
param_352 = vec2<f32>((0.5f + (_e1501 * 0.56f)), (0.5f - (_e1504 * 0.95f)));
let _e1508 = piece_f((&param_352));
snd_1 = _e1508;
let _e1509 = _e1508.xyz;
let _e1511 = snd_1[3u];
param_353 = _e1500;
let _e1515 = ocGrey_f((&param_353));
let _e1519 = snd_1[3u];
let _e1523 = given.uEnergy;
let _e1528 = mix(_e1500, ((_e1509 / vec3(max(_e1511, 0.05f))) * (0.35f + (0.8f * _e1515))), vec3(((_e1450 * clamp(_e1519, 0f, 1f)) * (0.2f + (0.45f * _e1523)))));
let _e1530 = q_5[0u];
let _e1531 = q_5[0u];
let _e1537 = q_5[1u];
lq = vec2<f32>((_e1530 - ((2f * floor((_e1531 * 0.5f))) + 1f)), abs(_e1537));
let _e1540 = q_5[1u];
if (_e1540 < 0f) {
let _e1542 = q_5[0u];
let _e1543 = q_5[0u];
lq[0u] = (_e1542 - (2f * floor(((_e1543 * 0.5f) + 0.5f))));
}
let _e1550 = lq;
let _e1551 = (_e1550 - vec2<f32>(0.08f, 1.02f));
lq = _e1551;
let _e1561 = (max((length(_e1551) - 0.34f), (0.27f - length((_e1550 - vec2<f32>(0.099999994f, 0.91999996f))))) + (0.02f * sin((_e1476 * 0.013f))));
let _e1562 = ocWet;
let _e1564 = max(-(_e1562), 0f);
let _e1565 = max(_e750, 0f);
let _e1566 = (_e1565 * _e1448);
let _e1568 = local_29;
let _e1569 = abs(_e1568);
let _e1570 = (_e1569 - (((0.05f + (0.022f * _e1075)) + (0.05f * _e1073)) + (select(0.036f, 0.06f, (_e1080 > 0f)) * _e1083)));
let _e1573 = min(_e1570, (_e1561 + (0.06f * _e1564)));
param_354 = _e1573;
param_355 = _e746;
let _e1574 = ocIn_f((&param_354), (&param_355));
let _e1576 = ocWet;
let _e1582 = local_30;
let _e1586 = ocWet;
let _e1594 = q_5[1u];
param_356 = 0f;
param_357 = 0.07f;
param_358 = (((((0.7f * _e1073) + (0.5f * max(_e1586, 0f))) - (0.65f * _e1087)) - (0.3f * _e1089)) - (0.12f * abs(_e1594)));
let _e1598 = ocUp_f((&param_356), (&param_357), (&param_358));
let _e1600 = max(max(_e1574, (_e1582 * clamp((((_e1073 * 1.4f) + (1.2f * _e1576)) - 0.2f), 0f, 1f))), (0.95f * _e1598));
phi_7852_ = _e1600;
phi_7809_ = _e1528;
if (_e1565 > 0f) {
phi_7852_ = max(_e1600, (_e1566 * 0.95f));
phi_7809_ = mix(_e1528, (vec3<f32>(0.4f, 0.46f, 0.24f) * (0.7f + (0.6f * _e1089))), vec3(((0.75f * _e1565) * step(0.5f, (1f - _e1566)))));
}
let _e1614 = phi_7852_;
let _e1616 = phi_7809_;
let _e1618 = (_e1089 - 0.5f);
param_359 = ((_e1569 - 0.085f) + (0.03f * _e1618));
param_360 = (0.01f + _e746);
let _e1622 = ocIn_f((&param_359), (&param_360));
param_361 = 0.05f;
param_362 = 0f;
param_363 = (_e1573 + (0.09f * _e1618));
let _e1628 = ocUp_f((&param_361), (&param_362), (&param_363));
param_364 = 0.62f;
param_365 = 0.75f;
param_366 = _e1087;
let _e1637 = ocUp_f((&param_364), (&param_365), (&param_366));
param_367 = 0.13f;
param_368 = 0.03f;
param_369 = _e1573;
let _e1639 = ocUp_f((&param_367), (&param_368), (&param_369));
let _e1645 = local_31;
let _e1647 = (((select(0.5f, 0.22f, _e1206) * _e1637) + ((0.6f * _e1639) * (1f - _e1203))) + (0.2f * _e1645));
if (_e736 < 7f) {
let _e1653 = ocWood;
let _e1656 = ocWood;
param_370 = (_e740 + (vec2<f32>(_e1089, (3f * _e1087)) * 0.07f));
param_371 = 34f;
param_372 = ((_e1647 * (1f + _e1653)) + (0.5f * max(_e1656, 0f)));
param_373 = _e746;
let _e1660 = ocScrub_f((&param_370), (&param_371), (&param_372), (&param_373));
phi_7822_ = _e1660;
} else {
phi_7822_ = vec2<f32>((_e1647 * 0.4f), 0f);
}
let _e1664 = phi_7822_;
sc = _e1664;
let _e1666 = sc[1u];
let _e1670 = (mix(mix(_e1616, vec3<f32>(0.9f, 0.83f, 0.68f), vec3((_e1564 * _e1622))), vec3<f32>(0.252f, 0.287f, 0.252f), vec3(((0.75f * _e1628) * (1f - (_e1203 * step(_e1570, _e1561)))))) * (1f - (0.5f * max(_e916, _e1666))));
let _e1677 = sc[0u];
let _e1680 = mix(_e1670, (mix(vec3<f32>(0.27f, 0.3f, 0.2f), (_e1670 * 0.7f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.75f + (0.6f * _e1095))), vec3((_e1677 * 0.85f)));
let _e1683 = given.uOwn[6i];
let _e1684 = max(_e1683, 0f);
let _e1685 = (_e1684 > 0f);
phi_7842_ = _e1680;
if _e1685 {
param_374 = _e1680;
let _e1686 = ocGrey_f((&param_374));
phi_7842_ = mix(_e1680, (vec3<f32>(0.16f, 0.15f, 0.16f) * (0.5f + _e1686)), vec3((0.9f * _e1684)));
}
let _e1693 = phi_7842_;
let _e1694 = ocDay;
let _e1701 = (_e1693 * (_e1694 * mix(vec3<f32>(1.05f, 1f, 0.94f), vec3<f32>(0.84f, 0.87f, 0.95f), vec3(clamp(((_e697 * 1.1f) - 0.12f), 0f, 1f)))));
phi_7864_ = _e1701;
if _e1685 {
let _e1702 = q_5[0u];
let _e1705 = given.uHits;
param_375 = (((_e1702 + 0.55f) + (1.2f * (1f - _e1705))) * 1.5f);
let _e1710 = ocHump_f((&param_375));
let _e1714 = given.uKind[0i];
let _e1717 = given.uKind[1i];
let _e1719 = max(_e1573, 0f);
let _e1725 = local_32;
let _e1731 = local_33;
let _e1737 = given.uKind[4i];
let _e1743 = local_34;
phi_7864_ = (_e1701 + (((mix(_e1714, _e1717, vec3<f32>(0.4f, 0.4f, 0.4f)) * ((0.45f * exp((_e1719 * -9f))) + (_e1731 * (0.2f + ((0.9f * _e1725) * (0.4f + _e1494)))))) + ((_e1737 * (_e1710 * _e1705)) * ((0.5f * exp((_e1719 * -16f))) + _e1743))) * _e1684));
}
let _e1750 = phi_7864_;
phi_7940_ = _e1750;
if (_e1614 > 0f) {
let _e1752 = q_5[0u];
let _e1755 = local_35;
param_376 = vec2<f32>((_e1752 * 5f), (_e1755 * 30f));
let _e1758 = noise_f((&param_376));
let _e1759 = (*p_8)[0u];
let _e1761 = (*p_8)[1u];
param_377 = vec2<f32>((_e1759 * 190f), ((_e1761 * 480f) + (60f * sin((_e1476 * 0.005f)))));
let _e1768 = noise_f((&param_377));
let _e1769 = (*p_8)[0u];
let _e1770 = ocHz;
param_378 = vec2<f32>(_e1769, (_e1770 + (_e697 * 0.5f)));
let _e1774 = ocSky_f((&param_378));
let _e1775 = ocTop;
let _e1776 = ocLow;
let _e1788 = (mix(_e1774, (mix(_e1775, _e1776, vec3<f32>(0.3f, 0.3f, 0.3f)) * 0.8f), vec3((0.1f + (0.5f * clamp(((_e697 * 1.2f) - 0.1f), 0f, 1f))))) * (0.93f + (0.14f * _e1758)));
phi_7858_ = _e1788;
if (_e1573 < 0.01f) {
let _e1790 = (_e1203 > 0.5f);
if (_e1790 && (_e1573 < _e1561)) {
let _e1793 = ocDay;
phi_7856_ = (vec3<f32>(0.8f, 0.73f, 0.6f) * _e1793);
} else {
phi_7856_ = (_e1788 * 0.5f);
}
let _e1797 = phi_7856_;
if _e1790 {
phi_7857_ = -0.03f;
} else {
phi_7857_ = (-0.012f - (0.014f * _e1089));
}
let _e1801 = phi_7857_;
param_379 = _e1801;
param_380 = 0.004f;
param_381 = _e1573;
let _e1802 = ocUp_f((&param_379), (&param_380), (&param_381));
phi_7858_ = mix(_e1788, _e1797, vec3((_e1802 * 0.8f)));
}
let _e1807 = phi_7858_;
let _e1808 = ocCold;
let _e1812 = (*p_8)[0u];
let _e1813 = ocSunAt[0u];
let _e1817 = ((_e1812 - _e1813) / (0.07f + (0.12f * _e697)));
let _e1818 = ocSun;
let _e1823 = given.uPad;
let _e1835 = q_5[0u];
let _e1838 = given.uHits;
let _e1841 = ((_e1835 + 0.55f) + (1.2f * (1f - _e1838)));
param_382 = 0.45f;
param_383 = 0.8f;
param_384 = _e1768;
let _e1847 = ocUp_f((&param_382), (&param_383), (&param_384));
let _e1848 = ((_e1838 * exp(((-(_e1841) * _e1841) * 12f))) * _e1847);
let _e1851 = given.uKind[4i];
let _e1859 = mix(mix((_e1807 * (1f - (0.3f * _e1808))), _e1818, vec3(clamp(((exp((-(_e1817) * _e1817)) * (1.05f + (0.35f * _e1823))) * ((0.6f + (0.5f * _e1768)) + (0.2f * _e1758))), 0f, 1f))), mix(vec3<f32>(1f, 0.97f, 0.9f), _e1851, vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(clamp(((_e1848 * 1.6f) + ((0.5f * _e1070) * _e1758)), 0f, 1f)));
phi_7867_ = _e1859;
if _e1685 {
let _e1860 = q_5[0u];
let _e1865 = local_36;
param_385 = vec2<f32>(((_e1860 * 7f) - (_e1476 * 0.05f)), (_e1865 * 26f));
let _e1868 = noise_f((&param_385));
let _e1870 = q_5[0u];
let _e1875 = local_37;
param_386 = vec2<f32>(((_e1870 * 19f) - (_e1476 * 0.09f)), (_e1875 * 70f));
let _e1878 = noise_f((&param_386));
let _e1880 = ((_e1868 * 0.6f) + (_e1878 * 0.4f));
let _e1883 = given.uKind[0i];
let _e1886 = given.uKind[1i];
let _e1891 = given.uKind[3i];
let _e1893 = given.uPhrase;
param_387 = 0.45f;
param_388 = 0.8f;
param_389 = (_e1880 + (0.2f * _e1893));
let _e1896 = ocUp_f((&param_387), (&param_388), (&param_389));
let _e1902 = given.uLow;
phi_7867_ = mix(_e1859, ((mix(mix(_e1883, _e1886, vec3(_e1880)), _e1891, vec3(_e1896)) * ((0.55f + (0.9f * _e1880)) + (0.3f * _e1902))) + (_e1851 * _e1848)), vec3(_e1684));
}
let _e1911 = phi_7867_;
phi_7940_ = mix(_e1750, (_e1911 * (1f - ((0.45f * _e916) * (1f - _e1684)))), vec3(_e1614));
}
let _e1920 = phi_7940_;
let _e1922 = max(-(_e1683), 0f);
phi_7980_ = _e1920;
if (_e1922 > 0f) {
param_390 = ((_e740 * 0.5f) + vec2<f32>(4f, 4f));
let _e1931 = fbm_f((&param_390));
let _e1932 = (_e1931 * 13f);
let _e1936 = fwidth(_e1932);
param_391 = ((abs((fract(_e1932) - 0.5f)) / max(_e1936, 0.001f)) - 0.7f);
param_392 = 0.6f;
let _e1940 = ocIn_f((&param_391), (&param_392));
let _e1943 = local_38;
let _e1944 = (1f - _e1943);
param_393 = 6f;
param_394 = 3f;
param_395 = _e736;
let _e1946 = ocUp_f((&param_393), (&param_394), (&param_395));
let _e1950 = snd_1[3u];
let _e1954 = snd_1[3u];
let _e1961 = local_39;
let _e1965 = local_40;
let _e1967 = min(_e1570, _e1561);
let _e1970 = given.uKind[0i];
param_396 = _e1967;
param_397 = _e746;
let _e1975 = ocIn_f((&param_396), (&param_397));
param_398 = (abs(_e1967) - 0.005f);
param_399 = (0.003f + _e746);
let _e1981 = ocIn_f((&param_398), (&param_399));
param_400 = (abs((fract((_e1967 * 55f)) - 0.5f)) - 0.12f);
param_401 = (0.1f + (_e746 * 50f));
let _e1989 = ocIn_f((&param_400), (&param_401));
param_402 = -0.045f;
param_403 = -0.01f;
param_404 = _e1967;
let _e1991 = ocUp_f((&param_402), (&param_403), (&param_404));
let _e2001 = given.uKind[4i];
let _e2004 = given.uHits;
param_405 = _e1570;
param_406 = _e746;
let _e2005 = ocIn_f((&param_405), (&param_406));
let _e2007 = q_5[0u];
param_407 = (((_e2007 + 0.55f) + (1.2f * (1f - _e2004))) * 2f);
let _e2013 = ocHump_f((&param_407));
let _e2019 = given.uKind[1i];
param_408 = 0.12f;
param_409 = 0f;
param_410 = _e1967;
let _e2021 = ocUp_f((&param_408), (&param_409), (&param_410));
let _e2027 = sc[0u];
param_411 = 4f;
param_412 = 11f;
param_413 = _e736;
let _e2033 = ocUp_f((&param_411), (&param_412), (&param_413));
let _e2036 = ocDay;
param_414 = 0f;
param_415 = 0.8f;
param_416 = _e1922;
let _e2039 = ocUp_f((&param_414), (&param_415), (&param_416));
phi_7980_ = mix(_e1920, (mix(mix(mix(mix(mix(mix(mix(mix(mix((vec3<f32>(0.95f, 0.91f, 0.82f) * ((0.95f + (0.05f * _e1089)) + (0.03f * _e1095))), vec3<f32>(0.2f, 0.17f, 0.16f), vec3((((0.3f * _e1940) * _e1944) * _e1946))), (_e1509 / vec3(max(_e1950, 0.05f))), vec3(((0.3f * clamp(_e1954, 0f, 1f)) * _e1944))), _e1965, vec3((_e1961 * 0.9f))), mix(vec3<f32>(0.97f, 0.96f, 0.9f), _e1970, vec3((0.16f + (0.5f * _e1075)))), vec3(_e1975)), vec3<f32>(0.2f, 0.17f, 0.16f), vec3((0.85f * max(_e1981, (((0.45f * _e1989) * _e1991) * step(_e1967, 0f)))))), mix(vec3<f32>(0.2f, 0.17f, 0.16f), _e2001, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(((_e2004 * _e2005) * _e2013))), _e2019, vec3((((0.4f * _e1073) * _e2021) * step(0f, _e1967)))), vec3<f32>(0.2f, 0.17f, 0.16f), vec3(((_e2027 * 0.5f) + (_e1068 * 0.6f)))), vec3<f32>(0.9215f, 0.8827f, 0.7954f), vec3(_e2033)) * mix(vec3<f32>(1f, 1f, 1f), _e2036, vec3<f32>(0.3f, 0.3f, 0.3f))), vec3(_e2039));
}
let _e2043 = phi_7980_;
let _e2044 = ocGold;
let _e2049 = ocDay;
param_417 = 9f;
param_418 = 4.5f;
param_419 = _e736;
let _e2052 = ocUp_f((&param_417), (&param_418), (&param_419));
let _e2054 = (1f - _e1922);
let _e2057 = mix(_e2043, ((mix(vec3<f32>(0.1f, 0.12f, 0.11f), mix(vec3<f32>(0.34f, 0.3f, 0.18f), vec3<f32>(0.75f, 0.4f, 0.14f), vec3(_e2044)), vec3(_e1066)) * _e2049) * _e1064), vec3(((_e1068 * _e2052) * _e2054)));
let _e2062 = given.uSpace;
let _e2067 = (1f - exp((-(max((_e736 - 1.3f), 0f)) * (0.09f + (0.05f * _e2062)))));
param_420 = ((_e740 * 0.55f) + vec2<f32>((_e1476 * 0.012f), 0f));
let _e2072 = noise_f((&param_420));
param_421 = ((_e740 * vec2<f32>(1.4f, 2.4f)) - vec2<f32>((_e1476 * 0.009f), 3f));
let _e2078 = noise_f((&param_421));
let _e2081 = q_5[1u];
let _e2083 = q_5[1u];
let _e2086 = exp(((-(_e2081) * _e2083) * 0.7f));
let _e2090 = given.uPad;
param_422 = 0.42f;
param_423 = 0.72f;
param_424 = (((((_e2072 * 0.6f) + (_e2078 * 0.4f)) + (0.12f * _e2086)) + (0.05f * _e736)) - 0.12f);
let _e2098 = ocUp_f((&param_422), (&param_423), (&param_424));
param_425 = 1f;
param_426 = 2.4f;
param_427 = _e736;
let _e2100 = ocUp_f((&param_425), (&param_426), (&param_427));
let _e2110 = ((((((0.25f + (0.45f * _e2086)) + (0.4f * _e2090)) * _e2098) * _e2100) * (1f - (0.7f * _e1066))) * ((1f - (0.85f * _e1684)) * (1f - (0.75f * _e1564))));
phi_8009_ = _e2057;
if (_e1564 > 0f) {
let _e2114 = given.uKind[4i];
let _e2115 = ocSun;
let _e2119 = given.uHits;
let _e2121 = q_5[0u];
param_428 = (((_e2121 + 0.55f) + (1.2f * (1f - _e2119))) * 1.8f);
let _e2127 = ocHump_f((&param_428));
param_429 = 0.16f;
param_430 = 0.02f;
param_431 = _e1569;
let _e2129 = ocUp_f((&param_429), (&param_430), (&param_431));
phi_8009_ = mix(_e2057, mix(_e2114, _e2115, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((((((0.7f * _e1564) * _e2119) * _e2127) * _e2129) * (0.5f + (0.6f * _e1089)))));
}
let _e2137 = phi_8009_;
phi_8012_ = _e2110;
phi_8011_ = _e2137;
if _e919 {
param_432 = 0.3f;
param_433 = 0.5f;
param_434 = _e1066;
let _e2138 = ocUp_f((&param_432), (&param_433), (&param_434));
let _e2143 = ((_e740 + vec2<f32>((_e1476 * 0.02f), 0f)) * vec2<f32>(0.9f, 1.5f));
param_435 = _e2143;
let _e2144 = fbm_f((&param_435));
param_436 = (_e2143 + vec2<f32>(-0.03f, -0.12f));
let _e2146 = fbm_f((&param_436));
param_437 = 1.15f;
param_438 = 0.5f;
param_439 = (((_e1066 * step(0.01f, (_e1068 * _e2138))) * 1.5f) + (0.2f * (1f - _e2144)));
let _e2157 = ocUp_f((&param_437), (&param_438), (&param_439));
let _e2158 = (1.1f * _e752);
param_440 = (1.02f - _e2158);
param_441 = (1.5f - _e2158);
param_442 = ((_e2144 + (0.12f * _e736)) + 0.3f);
let _e2164 = ocUp_f((&param_440), (&param_441), (&param_442));
let _e2166 = ocTop;
let _e2170 = ocSun;
param_443 = -0.14f;
param_444 = 0.16f;
param_445 = (_e2144 - _e2146);
let _e2175 = ocUp_f((&param_443), (&param_444), (&param_445));
let _e2181 = snd_1[3u];
param_446 = _e713;
let _e2185 = ocGrey_f((&param_446));
let _e2189 = snd_1[3u];
let _e2194 = (*p_8)[0u];
let _e2195 = ocSunAt[0u];
let _e2199 = ((_e2194 - _e2195) / (0.12f + (0.25f * _e697)));
let _e2200 = ocSun;
param_447 = 0.35f;
param_448 = 0.65f;
param_449 = _e2144;
let _e2205 = ocUp_f((&param_447), (&param_448), (&param_449));
let _e2209 = ocSun;
let _e2212 = given.uKind[4i];
let _e2215 = given.uHits;
let _e2217 = q_5[0u];
param_450 = (((_e2217 + 0.55f) + (1.2f * (1f - _e2215))) * 1.5f);
let _e2223 = ocHump_f((&param_450));
phi_8012_ = (_e2110 * (1f - _e752));
phi_8011_ = mix(_e2137, mix(mix(mix((mix((mix(_e713, _e2166, vec3<f32>(0.55f, 0.55f, 0.55f)) * 0.66f), min(((_e713 * 1.1f) + (_e2170 * 0.08f)), vec3<f32>(1f, 1f, 1f)), vec3(_e2175)) * (0.72f + (0.4f * ((0.42f + (0.5f * _e2144)) - (0.18f * _e2090))))), ((_e1509 / vec3(max(_e2181, 0.05f))) * (0.4f + (0.6f * _e2185))), vec3((0.3f * clamp(_e2189, 0f, 1f)))), _e2200, vec3(((0.4f * exp((-(_e2199) * _e2199))) * _e2205))), mix(_e2209, _e2212, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((((0.5f * _e2215) * _e2223) + (0.25f * _e1073)))), vec3((_e2157 * _e2164)));
}
let _e2234 = phi_8012_;
let _e2236 = phi_8011_;
let _e2244 = ocDay;
param_451 = _e2244;
let _e2245 = ocGrey_f((&param_451));
param_452 = mix(_e2236, _e713, vec3((_e2054 * clamp(((_e2067 + _e2234) - (_e2067 * _e2234)), 0f, 1f))));
let _e2249 = (*p_8);
param_453 = _e2249;
param_454 = (vec3<f32>(0.97f, 0.96f, 0.93f) * (0.4f + (0.6f * _e2245)));
let _e2250 = ocBirds_f((&param_452), (&param_453), (&param_454));
return _e2250;
}
fn ocBy_f(low: ptr<function, vec3<f32>>, mid: ptr<function, vec3<f32>>, high: ptr<function, vec3<f32>>, q_6: ptr<function, f32>) -> vec3<f32> {
var phi_7660_: vec3<f32>;
let _e505 = (*q_6);
if (_e505 < 0f) {
let _e507 = (*mid);
let _e508 = (*low);
let _e509 = (*q_6);
phi_7660_ = mix(_e507, _e508, vec3(-(_e509)));
} else {
let _e513 = (*mid);
let _e514 = (*high);
let _e515 = (*q_6);
phi_7660_ = mix(_e513, _e514, vec3(_e515));
}
let _e519 = phi_7660_;
return _e519;
}
fn ocWorld_f() {
var param_455: vec3<f32>;
var param_456: vec3<f32>;
var param_457: vec3<f32>;
var param_458: f32;
var param_459: vec3<f32>;
var param_460: vec3<f32>;
var param_461: vec3<f32>;
var param_462: f32;
var param_463: vec3<f32>;
var param_464: vec3<f32>;
var param_465: vec3<f32>;
var param_466: f32;
var param_467: vec3<f32>;
var param_468: vec3<f32>;
var param_469: vec3<f32>;
var param_470: f32;
var param_471: vec3<f32>;
var param_472: vec3<f32>;
var param_473: vec3<f32>;
var param_474: f32;
var phi_8320_: vec3<f32>;
let _e523 = given.uRes[1u];
ocPx = (1f / _e523);
let _e527 = given.uOwn[0i];
ocHour = _e527;
let _e530 = given.uOwn[1i];
ocCold = max(-(_e530), 0f);
ocGold = max(_e530, 0f);
let _e536 = given.uOwn[2i];
ocWet = _e536;
let _e539 = given.uOwn[3i];
ocWood = _e539;
let _e542 = given.uOwn[4i];
ocForm = _e542;
let _e545 = given.uOwn[5i];
ocHigh = _e545;
let _e547 = given.uVar;
let _e548 = (_e547 > 0.5f);
let _e550 = ocHigh;
let _e554 = ocHigh;
ocHz = ((select(0.35f, 0.37f, _e548) + (0.5f * max(_e550, 0f))) + (0.16f * min(_e554, 0f)));
let _e558 = ocHigh;
let _e562 = ocHigh;
ocH = ((1f + (1.1f * max(_e558, 0f))) + (0.4f * min(_e562, 0f)));
let _e567 = given.uPhrase;
ocBend = (0.24f * _e567);
let _e569 = ocForm;
if (_e569 > 0f) {
let _e571 = ocForm;
phi_8320_ = (vec3<f32>(-0.2f, -0.1f, 0.22f) * _e571);
} else {
let _e573 = ocForm;
phi_8320_ = (vec3<f32>(0.55f, 0.25f, 0.95f) * _e573);
}
let _e576 = phi_8320_;
ocPoint = (vec3<f32>(1.85f, 3.45f, 1.6f) + _e576);
let _e579 = ocHz;
let _e581 = ocHour;
ocSunAt = vec2<f32>(select(0.14f, -0.14f, _e548), ((_e579 + 0.06f) + ((0.25f * max(_e581, 0f)) * select(1f, 0f, _e548))));
let _e588 = vec3(_e548);
param_455 = vec3<f32>(0.05f, 0.08f, 0.17f);
param_456 = select(vec3<f32>(0.5f, 0.61f, 0.72f), vec3<f32>(0.46f, 0.56f, 0.74f), _e588);
param_457 = select(vec3<f32>(0.34f, 0.54f, 0.78f), vec3<f32>(0.3f, 0.27f, 0.46f), _e588);
let _e591 = ocHour;
param_458 = _e591;
let _e592 = ocBy_f((&param_455), (&param_456), (&param_457), (&param_458));
ocTop = _e592;
param_459 = vec3<f32>(0.2f, 0.25f, 0.36f);
param_460 = select(vec3<f32>(0.96f, 0.84f, 0.74f), vec3<f32>(0.91f, 0.82f, 0.81f), _e588);
param_461 = select(vec3<f32>(0.84f, 0.91f, 0.95f), vec3<f32>(0.93f, 0.55f, 0.4f), _e588);
let _e595 = ocHour;
param_462 = _e595;
let _e596 = ocBy_f((&param_459), (&param_460), (&param_461), (&param_462));
ocLow = _e596;
param_463 = vec3<f32>(0.8f, 0.87f, 1f);
param_464 = select(vec3<f32>(1f, 0.88f, 0.64f), vec3<f32>(1f, 0.88f, 0.7f), _e588);
param_465 = select(vec3<f32>(1f, 0.98f, 0.92f), vec3<f32>(1f, 0.62f, 0.34f), _e588);
let _e599 = ocHour;
param_466 = _e599;
let _e600 = ocBy_f((&param_463), (&param_464), (&param_465), (&param_466));
ocSun = _e600;
param_467 = vec3<f32>(0.26f, 0.32f, 0.44f);
param_468 = select(vec3<f32>(0.93f, 0.89f, 0.84f), vec3<f32>(0.9f, 0.9f, 0.93f), _e588);
param_469 = select(vec3<f32>(0.92f, 0.95f, 0.97f), vec3<f32>(0.7f, 0.47f, 0.5f), _e588);
let _e603 = ocHour;
param_470 = _e603;
let _e604 = ocBy_f((&param_467), (&param_468), (&param_469), (&param_470));
ocMist = _e604;
param_471 = vec3<f32>(0.22f, 0.29f, 0.44f);
param_472 = select(vec3<f32>(0.95f, 0.89f, 0.8f), vec3<f32>(0.98f, 0.96f, 0.95f), _e588);
param_473 = select(vec3<f32>(1.06f, 1.06f, 1.06f), vec3<f32>(0.86f, 0.62f, 0.62f), _e588);
let _e607 = ocHour;
param_474 = _e607;
let _e608 = ocBy_f((&param_471), (&param_472), (&param_473), (&param_474));
ocDay = _e608;
return;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var phi_8321_: vec3<f32>;
ocWorld_f();
let _e505 = given.uVar;
if (_e505 < 0.5f) {
let _e507 = (*p_9);
param_475 = _e507;
let _e508 = ocPlain_f((&param_475));
phi_8321_ = _e508;
} else {
let _e509 = (*p_9);
param_476 = _e509;
let _e510 = ocLake_f((&param_476));
phi_8321_ = _e510;
}
let _e512 = phi_8321_;
let _e513 = clamp(_e512, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e519 = given.uTone;
return clamp(mix(_e513, ((_e513 * _e513) * (vec3<f32>(3f, 3f, 3f) - (_e513 * 2f))), vec3((0.12f + (0.2f * _e519)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_477: f32;
var phi_8322_: f32;
let _e505 = given.uStand[0u];
param_477 = _e505;
let _e506 = rot_f((&param_477));
let _e507 = (*p_10);
(*p_10) = (_e506 * _e507);
let _e511 = given.uBend[0u];
if (_e511 > 1.5f) {
let _e513 = (6.2831855f / _e511);
let _e514 = (*p_10);
let _e515 = length(_e514);
if (_e515 > 0.00001f) {
let _e518 = (*p_10)[1u];
let _e520 = (*p_10)[0u];
phi_8322_ = atan2(_e518, _e520);
} else {
phi_8322_ = 0f;
}
let _e523 = phi_8322_;
let _e530 = abs(((_e523 - (floor((_e523 / _e513)) * _e513)) - (3.1415927f / _e511)));
(*p_10) = (vec2<f32>(cos(_e530), sin(_e530)) * _e515);
}
let _e537 = given.uBend[1u];
let _e539 = (*p_10);
let _e540 = (*p_10);
let _e545 = (*p_10);
(*p_10) = (_e545 * max(0.2f, (1f + ((0.55f * _e537) * dot(_e539, _e540)))));
let _e549 = given.uBend[2u];
let _e552 = (*p_10)[1u];
let _e555 = given.uTime;
let _e559 = (*p_10)[1u];
let _e567 = (*p_10)[0u];
let _e572 = (*p_10)[0u];
let _e581 = (*p_10);
(*p_10) = (_e581 + (vec2<f32>((sin(((_e552 * 9f) + (_e555 * 0.53f))) + (0.6f * sin(((_e559 * 21f) - (_e555 * 0.71f))))), (sin(((_e567 * 8f) - (_e555 * 0.47f))) + (0.6f * sin(((_e572 * 19f) + (_e555 * 0.67f)))))) * (0.02f * _e549)));
let _e583 = (*p_10);
let _e586 = given.uStand[3u];
let _e590 = given.uStand;
return ((_e583 / vec2(_e586)) + _e590.yz);
}
fn main_1() {
var param_478: vec2<f32>;
var param_479: vec2<f32>;
var param_480: vec3<f32>;
var param_481: vec2<f32>;
var param_482: vec3<f32>;
var param_483: f32;
var param_484: vec3<f32>;
var param_485: vec2<f32>;
var phi_7655_: vec2<f32>;
var phi_7656_: vec3<f32>;
let _e510 = gl_FragCoord_1[0u];
let _e513 = given.uRes[1u];
let _e515 = gl_FragCoord_1[1u];
let _e517 = gl_FragCoord_1;
let _e522 = vec4<f32>(_e510, (_e513 - _e515), _e517.z, _e517.w).xy;
let _e524 = given.uRes;
let _e528 = ((_e522 - (_e524 * 0.5f)) / vec2(_e513));
let _e530 = given.uSize;
let _e533 = (_e528 / vec2((0.5f + _e530)));
let _e535 = given.uWorld;
let _e536 = (_e535 > 0.5f);
phi_7655_ = _e533;
if _e536 {
param_478 = _e533;
let _e537 = worldStand_f((&param_478));
phi_7655_ = _e537;
}
let _e539 = phi_7655_;
param_479 = _e539;
let _e540 = render_f((&param_479));
let _e541 = max(_e540, vec3<f32>(0f, 0f, 0f));
phi_7656_ = _e541;
if _e536 {
param_480 = _e541;
param_481 = _e528;
let _e542 = worldColour_f((&param_480), (&param_481));
phi_7656_ = _e542;
}
let _e544 = phi_7656_;
param_482 = _e544;
let _e546 = given.uHue;
param_483 = _e546;
let _e547 = hueShift_f((&param_482), (&param_483));
param_484 = _e547;
let _e548 = grade_f((&param_484));
let _e550 = given.uTime;
param_485 = (_e522 + vec2((fract(_e550) * 91.7f)));
let _e555 = hash21_f((&param_485));
let _e560 = clamp((_e548 + vec3(((_e555 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e560.x, _e560.y, _e560.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
