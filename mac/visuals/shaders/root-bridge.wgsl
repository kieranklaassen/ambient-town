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
var<private> rbNight: f32;
var<private> rbOld: f32;
var<private> rbFog: f32;
var<private> rbAir: vec3<f32>;
var<private> rbSun: vec3<f32>;
var<private> rbLeaf: vec3<f32>;
var<private> rbRock: vec3<f32>;
var<private> rbBark: vec3<f32>;
var<private> rbMoss: vec3<f32>;
var<private> rbAt: f32;
var<private> rbHit: vec3<f32>;
var<private> rbPx: f32;
var<private> rbTop: f32;
var<private> rbV: f32;
var<private> rbId: f32;
var<private> rbCov: f32;
var<private> rbMist: f32;
var<private> rbGrain: f32;
var<private> rbRip: f32;
var<private> rbFeet: vec3<f32>;
var<private> rbSee: f32;
var<private> rbSky: vec3<f32>;
var<private> rbSink: f32;
var<private> rbGo: f32;
var<private> rbThin: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e505 = (*p);
(*p) = fract((_e505 * vec2<f32>(105.354f, 406.228f)));
let _e508 = (*p);
let _e509 = (*p);
let _e512 = (*p);
(*p) = (_e512 + vec2(dot(_e508, (_e509 + vec2<f32>(47.04f, 47.04f)))));
let _e516 = (*p)[0u];
let _e518 = (*p)[1u];
return fract((_e516 * _e518));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e505 = (*c);
let _e513 = (*c)[2u];
let _e517 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e505.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e517)) * _e513);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e507 = (*c_1);
let _e512 = (*c_1);
let _e518 = (*c_1)[2u];
let _e520 = (*c_1)[1u];
let _e523 = mix(vec4<f32>(_e507.z, _e507.y, -1f, 0.6666667f), vec4<f32>(_e512.y, _e512.z, 0f, -0.33333334f), vec4(step(_e518, _e520)));
q = _e523;
let _e526 = (*c_1)[0u];
let _e531 = (*c_1)[0u];
let _e536 = q[0u];
let _e537 = (*c_1)[0u];
r = mix(vec4<f32>(_e523.x, _e523.y, _e523.w, _e526), vec4<f32>(_e531, _e523.y, _e523.z, _e523.x), vec4(step(_e536, _e537)));
let _e542 = r[0u];
let _e544 = r[3u];
let _e546 = r[1u];
let _e548 = (_e542 - min(_e544, _e546));
let _e550 = r[2u];
let _e551 = r[3u];
let _e552 = r[1u];
let _e559 = r[0u];
let _e562 = r[0u];
return vec3<f32>(abs((_e550 + ((_e551 - _e552) / ((6f * _e548) + 0.000001f)))), (_e548 / (_e559 + 0.000001f)), _e562);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7322_: bool;
let _e509 = given.uCalm;
let _e510 = (_e509 <= 0f);
phi_7322_ = _e510;
if _e510 {
let _e512 = given.uPull;
phi_7322_ = (_e512 <= 0f);
}
let _e515 = phi_7322_;
if _e515 {
let _e516 = (*c_2);
return _e516;
}
let _e517 = (*c_2);
param = _e517;
let _e518 = gradeToHsv_f((&param));
h = _e518;
let _e520 = given.uArcMid;
let _e522 = given.uArcWide;
let _e524 = h[0u];
let _e532 = h[1u];
let _e535 = h[2u];
param_1 = vec3<f32>(fract((_e520 + (_e522 * sin((6.2831855f * (_e524 - 0.32f)))))), (_e532 * 0.9f), _e535);
let _e537 = gradeToRgb_f((&param_1));
let _e538 = (*c_2);
let _e540 = given.uPull;
(*c_2) = mix(_e538, _e537, vec3(_e540));
let _e543 = (*c_2);
let _e545 = (*c_2);
(*c_2) = mix(_e545, vec3(dot(_e543, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e509));
let _e549 = min(_e509, 0.5f);
let _e550 = (*c_2);
return ((_e550 * (1f - (0.2f * _e549))) + vec3((0.024f * _e549)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e506 = (*turn);
let _e507 = (_e506 * 6.2831855f);
let _e508 = cos(_e507);
let _e509 = (*c_3);
let _e511 = (*c_3);
let _e516 = (*c_3);
return (((_e509 * _e508) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e511) * sin(_e507))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e516)) * (1f - _e508)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e505 = (*c_4);
return dot(_e505, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7771_: f32;
var phi_7772_: vec3<f32>;
var phi_7773_: f32;
let _e509 = (*c_5);
let _e513 = given.uTouch[0u];
(*c_5) = (min(_e509, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e513)));
let _e517 = (*c_5);
let _e520 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e517, vec3((1f + (select(1.1f, 0.7f, (_e520 < 0f)) * _e520)))), vec3<f32>(0f, 0f, 0f));
let _e528 = (*c_5);
param_2 = _e528;
let _e529 = worldLight_f((&param_2));
let _e532 = given.uTouch[3u];
phi_7771_ = _e529;
if (_e532 > 0f) {
let _e534 = (*c_5);
(*c_5) = max((_e534 + vec3((_e532 * (1f - (2f * min(_e529, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e542 = (*c_5);
param_3 = _e542;
let _e543 = worldLight_f((&param_3));
phi_7771_ = _e543;
}
let _e545 = phi_7771_;
let _e547 = given.uToned;
if (_e547 > 0f) {
let _e549 = clamp(_e545, 0f, 1f);
if (_e549 < 0.5f) {
let _e553 = given.uTones[0i];
let _e556 = given.uTones[1i];
phi_7772_ = mix(_e553, _e556, vec3(smoothstep(0f, 0.5f, _e549)));
} else {
let _e562 = given.uTones[1i];
let _e565 = given.uTones[2i];
phi_7772_ = mix(_e562, _e565, vec3(smoothstep(0.5f, 1f, _e549)));
}
let _e570 = phi_7772_;
let _e571 = (*c_5);
(*c_5) = mix(_e571, _e570, vec3(_e547));
}
let _e574 = (*c_5);
param_4 = _e574;
let _e575 = worldLight_f((&param_4));
let _e577 = (*c_5);
let _e580 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e575), _e577, vec3((1f + (select(1.2f, 1f, (_e580 < 0f)) * _e580)))), vec3<f32>(0f, 0f, 0f));
let _e590 = given.uMist[3u];
if (_e590 > 0f) {
let _e593 = (*p_1)[1u];
let _e595 = clamp((0.5f + _e593), 0f, 1f);
let _e597 = given.uMistFrom;
if (_e597 < 0f) {
phi_7773_ = mix(1f, (1f - _e595), -(_e597));
} else {
phi_7773_ = mix(1f, _e595, _e597);
}
let _e604 = phi_7773_;
let _e605 = (*c_5);
let _e607 = given.uMist;
(*c_5) = mix(_e605, _e607.xyz, vec3(clamp((_e590 * mix(1f, (1.4f * _e604), abs(_e597))), 0f, 1f)));
}
let _e616 = (*c_5);
let _e618 = given.uEdge;
let _e619 = (*p_1);
return (_e616 * (1f - (_e618 * smoothstep(0.3f, 1.05f, length((_e619 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e505 = (*light);
(*light) = max(_e505, vec3<f32>(0f, 0f, 0f));
let _e507 = (*light);
let _e508 = (*light);
let _e512 = (*light);
(*light) = ((_e507 * (vec3<f32>(1f, 1f, 1f) + (_e508 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e512));
let _e515 = (*light);
return pow(_e515, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rbS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e507 = (*x);
let _e508 = (*a);
let _e510 = (*b);
let _e511 = (*a);
(*x) = clamp(((_e507 - _e508) / (_e510 - _e511)), 0f, 1f);
let _e515 = (*x);
let _e516 = (*x);
let _e518 = (*x);
return ((_e515 * _e516) * (3f - (2f * _e518)));
}
fn rbIn_f(d: ptr<function, f32>, a_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
let _e509 = (*a_1);
let _e511 = (*a_1);
param_5 = _e511;
param_6 = -(_e509);
let _e512 = (*d);
param_7 = _e512;
let _e513 = rbS_f((&param_5), (&param_6), (&param_7));
return _e513;
}
fn rbRain_f(p_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_7526_: f32;
var phi_7525_: i32;
var phi_7527_: f32;
var local: f32;
var local_1: f32;
phi_7526_ = 0f;
phi_7525_ = 0i;
loop {
let _e519 = phi_7526_;
let _e521 = phi_7525_;
local = _e519;
if (_e521 < 2i) {
let _e523 = f32(_e521);
let _e525 = (*p_2)[0u];
let _e527 = (*p_2)[1u];
let _e532 = ((_e525 + (0.05f * _e527)) * (70f - (26f * _e523)));
param_8 = vec2<f32>(floor(_e532), (_e523 + 2f));
let _e536 = hash21_f((&param_8));
let _e537 = (*p_2)[1u];
let _e542 = given.uTime;
let _e550 = fract((((_e537 * (1.2f - (0.4f * _e523))) + fract((_e542 * (0.55f + (0.3f * _e536))))) + (_e536 * 9f)));
let _e553 = given.uOwn[1i];
phi_7527_ = _e519;
if (_e553 < 0f) {
let _e555 = (*p_2);
let _e557 = (*p_2)[1u];
let _e569 = ((_e555 + vec2<f32>((0.02f * sin(((_e542 * 0.3f) + (_e557 * 7f)))), (_e542 * (0.035f + (0.012f * _e523))))) * (19f + (13f * _e523)));
param_9 = (floor(_e569) + vec2((3f * _e523)));
let _e574 = hash21_f((&param_9));
let _e578 = given.uTexture;
param_10 = 0.14f;
param_11 = 0.04f;
param_12 = length(((fract(_e569) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e574, fract((_e574 * 31f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e591 = rbS_f((&param_10), (&param_11), (&param_12));
phi_7527_ = (_e519 + (((max(-(_e553), 0f) * (0.35f + (0.6f * _e578))) * _e591) * step(0.45f, fract((_e574 * 7f)))));
}
let _e599 = phi_7527_;
let _e604 = given.uOwn[4i];
let _e611 = given.uTexture;
param_13 = (abs((fract(_e532) - 0.5f)) - 0.05f);
param_14 = 0.1f;
let _e619 = rbIn_f((&param_13), (&param_14));
param_15 = 0f;
param_16 = 0.1f;
param_17 = _e550;
let _e621 = rbS_f((&param_15), (&param_16), (&param_17));
param_18 = (0.14f + (0.1f * _e536));
param_19 = 0.1f;
param_20 = _e550;
let _e625 = rbS_f((&param_18), (&param_19), (&param_20));
local_1 = (_e599 + (((((((1f + min(_e553, 0f)) * (1f - (0.85f * max(-(_e604), 0f)))) * (0.03f + (0.18f * _e611))) * _e619) * _e621) * _e625) * step(0.35f, _e536)));
continue;
} else {
break;
}
continuing {
let _e637 = local_1;
phi_7526_ = _e637;
phi_7525_ = (_e521 + 1i);
}
}
let _e631 = rbAir;
let _e633 = local;
return (_e631 * _e633);
}
fn rbKc_f(k: ptr<function, i32>) -> vec3<f32> {
let _e505 = (*k);
let _e508 = given.uKind[_e505];
return (((_e508 * _e508) * 1.3f) + (_e508 * 0.1f));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e505 = (*a_2);
let _e506 = cos(_e505);
let _e507 = (*a_2);
let _e508 = sin(_e507);
return mat2x2<f32>(vec2<f32>(_e506, -(_e508)), vec2<f32>(_e508, _e506));
}
fn rbWalker_f(w: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec4<f32> {
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var u: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: i32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
let _e528 = given.uTime;
param_21 = 0.45f;
param_22 = 0f;
let _e533 = (*w)[1u];
param_23 = _e533;
let _e534 = rbS_f((&param_21), (&param_22), (&param_23));
let _e535 = ((0.07f * sin((_e528 * 2.2f))) * _e534);
let _e537 = (*w)[0u];
let _e540 = (*w)[0u];
let _e545 = (*w)[1u];
let _e550 = (*w)[0u];
param_24 = 0.85f;
param_25 = 0.25f;
let _e553 = (*w)[1u];
param_26 = _e553;
let _e554 = rbS_f((&param_24), (&param_25), (&param_26));
let _e557 = (*w)[1u];
param_27 = min(max((min(abs((_e537 - _e535)), abs((_e540 + _e535))) - 0.045f), (abs((_e545 - 0.15f)) - 0.18f)), max(((abs(_e550) - 0.09f) - (0.07f * _e554)), (abs((_e557 - 0.56f)) - 0.3f)));
let _e563 = (*px);
param_28 = _e563;
let _e564 = rbIn_f((&param_27), (&param_28));
let _e565 = (*w);
param_29 = (length((_e565 - vec2<f32>(0f, 0.95f))) - 0.095f);
let _e569 = (*px);
param_30 = _e569;
let _e570 = rbIn_f((&param_29), (&param_30));
param_31 = 0.12f;
let _e572 = rot_f((&param_31));
let _e573 = (*w);
let _e575 = (_e572 * (_e573 - vec2<f32>(0.03f, 1.02f)));
u = _e575;
let _e580 = u[1u];
let _e583 = u[0u];
param_32 = max((length((_e575 * vec2<f32>(1f, 1.35f))) - 0.46f), (-(_e580) - (0.03f * sin((_e583 * 27f)))));
let _e589 = (*px);
param_33 = _e589;
let _e590 = rbIn_f((&param_32), (&param_33));
param_34 = 3i;
let _e591 = rbKc_f((&param_34));
let _e594 = rbNight;
let _e597 = u[0u];
let _e599 = u[0u];
let _e600 = u[0u];
param_35 = -0.1f;
param_36 = 0.4f;
let _e610 = u[1u];
param_37 = _e610;
let _e611 = rbS_f((&param_35), (&param_36), (&param_37));
let _e615 = given.uPhrase;
let _e619 = given.uMic;
param_38 = 0f;
param_39 = 0.2f;
param_40 = abs((fract(((_e597 * 3.2f) / (0.3f + sqrt(max((0.25f - (_e599 * _e600)), 0f))))) - 0.5f));
let _e623 = rbS_f((&param_38), (&param_39), (&param_40));
let _e628 = mix(vec3<f32>(0.02f, 0.024f, 0.032f), (((mix(vec3<f32>(0.62f, 0.045f, 0.03f), (_e591 * 0.9f), vec3<f32>(0.4f, 0.4f, 0.4f)) * mix(1f, 0.45f, _e594)) * (((0.55f + (1.1f * _e611)) + (1.4f * _e615)) + (0.8f * _e619))) * (0.85f + (0.25f * _e623))), vec3(_e590));
return vec4<f32>(_e628.x, _e628.y, _e628.z, max(max(_e564, _e570), _e590));
}
fn rbH_f(n: ptr<function, f32>) -> f32 {
let _e505 = (*n);
(*n) = fract((_e505 * 0.1031f));
let _e508 = (*n);
let _e510 = (*n);
(*n) = (_e510 * (_e508 + 33.33f));
let _e512 = (*n);
let _e513 = (*n);
let _e514 = (*n);
return fract((_e512 * (_e513 + _e514)));
}
fn rbG_f(x_1: ptr<function, f32>) -> f32 {
let _e505 = (*x_1);
let _e507 = (*x_1);
return exp((-(_e505) * _e507));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_330_: bool;
var phi_337_: bool;
var phi_344_: bool;
let _e506 = (*uv)[0u];
let _e507 = (_e506 < 0f);
phi_330_ = _e507;
if !(_e507) {
let _e509 = (*uv)[0u];
phi_330_ = (_e509 > 1f);
}
let _e512 = phi_330_;
phi_337_ = _e512;
if !(_e512) {
let _e515 = (*uv)[1u];
phi_337_ = (_e515 < 0f);
}
let _e518 = phi_337_;
phi_344_ = _e518;
if !(_e518) {
let _e521 = (*uv)[1u];
phi_344_ = (_e521 > 1f);
}
let _e524 = phi_344_;
if _e524 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e525 = (*uv);
let _e526 = textureSample(uMapT, uMapS, _e525);
return _e526;
}
fn rbRidge_f(p_3: ptr<function, vec2<f32>>, f: ptr<function, f32>) -> f32 {
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_7497_: f32;
var phi_7498_: f32;
let _e513 = (*p_3)[0u];
let _e515 = (*f);
let _e519 = ((_e513 - 0.13f) - (0.03f * sin((_e515 * 2.4f))));
let _e520 = (*f);
param_41 = 2.5f;
param_42 = 3f;
let _e524 = (*f);
param_43 = _e524;
let _e525 = rbS_f((&param_41), (&param_42), (&param_43));
let _e528 = (*f);
let _e537 = ((mix(-0.5f, 0.03f, pow((_e520 * 0.33333334f), 0.65f)) + (0.39f * _e525)) + (((1.45f - (0.22f * _e528)) * pow(abs(_e519), 1.12f)) * select(0.86f, 1f, (_e519 < 0f))));
let _e540 = given.uOwn[6i];
phi_7497_ = _e537;
if (_e540 < 0f) {
let _e542 = (*p_3)[0u];
let _e543 = (*f);
let _e547 = (*f);
let _e550 = (*p_3)[0u];
let _e552 = (*f);
let _e556 = (((_e542 * (0.75f + (0.22f * _e543))) + (0.41f * _e547)) + (0.04f * sin(((_e550 * 9f) + _e552))));
let _e560 = abs(((2f * fract(_e556)) - 1f));
let _e564 = (*f);
let _e572 = (*f);
let _e579 = (*p_3)[0u];
let _e581 = (*f);
phi_7497_ = mix(_e537, (((-0.27f + (0.045f * _e572)) + ((0.24f + (0.5f * fract((sin(((floor(_e556) * 7.1f) + (_e564 * 3f))) * 43.7f)))) * pow((1.001f - _e560), 1.5f))) + ((0.014f * sin(((_e579 * 41f) + (3f * _e581)))) * (1f - _e560))), max(-(_e540), 0f));
}
let _e592 = phi_7497_;
phi_7498_ = _e592;
if (_e540 > 0f) {
let _e594 = (_e592 * 6f);
param_44 = 0.3f;
param_45 = 0.7f;
param_46 = fract(_e594);
let _e597 = rbS_f((&param_44), (&param_45), (&param_46));
phi_7498_ = mix(_e592, (((floor(_e594) + _e597) * 0.16666667f) + 0.03f), max(_e540, 0f));
}
let _e604 = phi_7498_;
let _e605 = (*f);
let _e609 = (*f);
let _e616 = (*p_3)[0u];
let _e618 = (*f);
return (min(_e604, ((0.3f + (0.05f * _e605)) + (0.1f * sin(((_e519 * 5f) + (_e609 * 2f)))))) + (0.017f * sin(((_e616 * 23f) + (_e618 * 5f)))));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
let _e510 = (*p_4);
let _e511 = floor(_e510);
let _e512 = (*p_4);
let _e513 = fract(_e512);
f_1 = ((_e513 * _e513) * (vec2<f32>(3f, 3f) - (_e513 * 2f)));
param_47 = _e511;
let _e518 = hash21_f((&param_47));
param_48 = (_e511 + vec2<f32>(1f, 0f));
let _e520 = hash21_f((&param_48));
let _e522 = f_1[0u];
param_49 = (_e511 + vec2<f32>(0f, 1f));
let _e525 = hash21_f((&param_49));
param_50 = (_e511 + vec2<f32>(1f, 1f));
let _e527 = hash21_f((&param_50));
let _e528 = f_1[0u];
let _e531 = f_1[1u];
return mix(mix(_e518, _e520, _e522), mix(_e525, _e527, _e528), _e531);
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_51: vec2<f32>;
var param_52: vec2<f32>;
let _e507 = (*p_5);
param_51 = _e507;
let _e508 = hash21_f((&param_51));
let _e509 = (*p_5);
param_52 = ((_e509 + vec2(_e508)) + vec2<f32>(17.3f, 17.3f));
let _e513 = hash21_f((&param_52));
return vec2<f32>(_e508, _e513);
}
fn rbCrowns_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var best: vec2<f32>;
var h_1: vec2<f32>;
var param_53: vec2<f32>;
var d_1: vec2<f32>;
var phi_7495_: i32;
let _e509 = (*q_1);
let _e511 = floor((_e509 - vec2<f32>(0.5f, 0.5f)));
let _e512 = (*q_1);
best = vec2<f32>(0f, 0f);
phi_7495_ = 0i;
loop {
let _e515 = phi_7495_;
if (_e515 < 4i) {
let _e522 = vec2<f32>(f32((_e515 & 1i)), f32((_e515 >> u32(1i))));
param_53 = (_e511 + _e522);
let _e524 = hash22_f((&param_53));
h_1 = _e524;
let _e528 = ((((_e512 - _e511) - _e522) - vec2<f32>(0.25f, 0.25f)) - (_e524 * 0.5f));
d_1 = _e528;
let _e530 = h_1[0u];
let _e534 = (0.5f + (0.24f * fract((_e530 * 37f))));
let _e537 = (dot(_e528, _e528) / (_e534 * _e534));
let _e541 = h_1[1u];
let _e547 = ((1.1f - (1.1f * _e537)) + ((0.25f * _e541) * clamp((2f - (2f * _e537)), 0f, 1f)));
let _e549 = best[0u];
if (_e547 > _e549) {
let _e552 = d_1[1u];
best = vec2<f32>(_e547, (_e552 / _e534));
}
continue;
} else {
break;
}
continuing {
phi_7495_ = (_e515 + 1i);
}
}
let _e556 = best;
return _e556;
}
fn smin_f(a_3: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e507 = (*b_1);
let _e508 = (*a_3);
let _e511 = (*k_1);
let _e514 = clamp((0.5f + ((0.5f * (_e507 - _e508)) / _e511)), 0f, 1f);
let _e515 = (*b_1);
let _e516 = (*a_3);
let _e518 = (*k_1);
return (mix(_e515, _e516, _e514) - ((_e518 * _e514) * (1f - _e514)));
}
fn rbW_f(x_2: ptr<function, f32>) -> f32 {
let _e505 = (*x_2);
(*x_2) = ((2f * fract((_e505 * 0.15915f))) - 1f);
let _e510 = (*x_2);
let _e512 = (*x_2);
return ((4f * _e510) * (abs(_e512) - 1f));
}
fn rbMap_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var e: vec2<f32>;
var param_54: f32;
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
var b_2: vec2<f32>;
var phi_7628_: f32;
var phi_7632_: f32;
var phi_7629_: i32;
var phi_7637_: f32;
var phi_7642_: f32;
var phi_7630_: f32;
var local_2: f32;
var phi_7636_: f32;
var phi_7635_: f32;
var phi_7634_: f32;
var phi_7633_: i32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
let _e534 = (*q_2)[0u];
let _e537 = (*q_2)[1u];
let _e540 = vec2<f32>((_e534 * 1.1627907f), ((_e537 + 0.12f) * 0.8196721f));
e = _e540;
let _e541 = length(_e540);
let _e542 = (*q_2)[1u];
let _e544 = (_e541 > 0.78f);
if _e544 {
phi_7628_ = 0.5f;
} else {
phi_7628_ = (0.95f - _e541);
}
let _e547 = phi_7628_;
let _e550 = ((_e542 + 1f) > 0.4f);
let _e553 = min(_e547, (max((_e542 + 0.9f), 0f) + select(0.5f, 0f, _e550)));
let _e555 = (*q_2)[2u];
let _e556 = rbGo;
let _e557 = (_e555 + _e556);
phi_7635_ = _e553;
if _e544 {
let _e559 = e[0u];
let _e561 = e[1u];
let _e564 = atan2(_e559, (0.00001f - _e561));
let _e565 = abs(_e564);
param_54 = 1.1f;
param_55 = 2.6f;
param_56 = _e565;
let _e566 = rbS_f((&param_54), (&param_55), (&param_56));
let _e568 = (_e557 * 0.903236f);
param_57 = _e568;
let _e569 = rbW_f((&param_57));
param_58 = (_e568 + 1.5708f);
let _e571 = rbW_f((&param_58));
phi_7632_ = _e553;
phi_7629_ = 0i;
loop {
let _e573 = phi_7632_;
let _e575 = phi_7629_;
local_2 = _e573;
if (_e575 < 2i) {
let _e577 = f32(_e575);
let _e579 = ((_e577 * 2f) - 1f);
param_59 = ((_e557 * 2.317f) + (_e579 * 2f));
let _e586 = rbW_f((&param_59));
let _e590 = (((_e564 + ((_e579 * 0.24f) * _e569)) + (0.06f * _e586)) + (0.1f * _e577));
let _e593 = floor(((_e590 * 4.774648f) + 0.5f));
param_60 = (((_e593 - (floor((_e593 / 30f)) * 30f)) + (30f * _e577)) + 1f);
let _e601 = rbH_f((&param_60));
param_61 = ((_e557 * 3.10242f) + (_e593 * 2f));
let _e608 = rbW_f((&param_61));
let _e616 = (((0.014f + ((0.046f * _e601) * _e601)) * (1f + (0.3f * _e608))) * mix(1f, (0.2f + (0.7f * step(0.6f, _e601))), _e566));
let _e619 = given.uOwn[7i];
phi_7642_ = _e616;
if (_e619 != 0f) {
if (_e619 > 0f) {
let _e622 = max(_e619, 0f);
phi_7637_ = ((_e616 * (1f + (0.35f * _e622))) + (0.02f * _e622));
} else {
let _e629 = max(-(_e619), 0f);
param_62 = (3.3f - (2.35f * _e629));
param_63 = (3.9f - (2.4f * _e629));
param_64 = _e565;
let _e636 = rbS_f((&param_62), (&param_63), (&param_64));
phi_7637_ = mix(_e616, -0.12f, (min((4f * _e629), 1f) * _e636));
}
let _e640 = phi_7637_;
phi_7642_ = _e640;
}
let _e642 = phi_7642_;
let _e653 = rbThin;
local_4 = min(_e573, (length(vec2<f32>((_e590 - (_e593 * 0.20943952f)), (((_e541 - 1.06f) - ((_e579 * 0.06f) * _e571)) - (0.08f * (_e601 - 0.5f))))) - (_e642 * _e653)));
continue;
} else {
break;
}
continuing {
let _e816 = local_4;
phi_7632_ = _e816;
phi_7629_ = (_e575 + 1i);
}
}
let _e660 = floor(((_e557 * 0.8f) + 0.5f));
let _e664 = (_e660 - (floor((_e660 / 128f)) * 128f));
param_65 = ((_e564 * 1.3f) + (_e664 * 2.4f));
let _e670 = rbW_f((&param_65));
param_66 = ((_e564 * 7f) + (_e664 * 3f));
let _e681 = rbW_f((&param_66));
let _e685 = rbThin;
let _e690 = given.uOwn[7i];
if (_e690 < 0f) {
let _e693 = max(-(_e690), 0f);
param_67 = (3.3f - (2.35f * _e693));
param_68 = (3.9f - (2.4f * _e693));
param_69 = _e565;
let _e700 = rbS_f((&param_67), (&param_68), (&param_69));
phi_7630_ = (0.2f * (min((4f * _e693), 1f) * _e700));
} else {
phi_7630_ = 0f;
}
let _e704 = phi_7630_;
let _e707 = local_2;
param_70 = _e707;
param_71 = ((length(vec2<f32>((_e541 - 1.1199999f), ((_e557 - (_e660 * 1.25f)) + (0.2f * _e670)))) - (((0.05f - (0.025f * _e566)) * (1f + (0.3f * _e681))) * _e685)) + _e704);
param_72 = 0.045f;
let _e708 = smin_f((&param_70), (&param_71), (&param_72));
phi_7636_ = _e708;
if (_e690 > 0f) {
phi_7636_ = min(_e708, ((1.6f - (0.5f * max(_e690, 0f))) - _e541));
}
let _e716 = phi_7636_;
phi_7635_ = _e716;
}
let _e718 = phi_7635_;
if _e550 {
return (0.92f * _e718);
}
phi_7634_ = _e718;
phi_7633_ = 0i;
loop {
let _e721 = phi_7634_;
let _e723 = phi_7633_;
local_3 = _e721;
if (_e723 < 2i) {
let _e725 = f32(_e723);
let _e727 = ((_e725 * 2f) - 1f);
let _e730 = ((_e557 * 1.29595f) + (_e727 * 0.6f));
let _e731 = (*q_2)[0u];
param_73 = _e730;
let _e733 = rbW_f((&param_73));
let _e737 = ((_e731 + ((_e727 * 0.13f) * _e733)) + (0.08f * _e725));
let _e740 = floor(((_e737 * 6.25f) + 0.5f));
param_74 = ((_e740 + 39f) + (20f * _e725));
let _e744 = rbH_f((&param_74));
param_75 = (_e730 + 1.5708f);
let _e750 = rbW_f((&param_75));
let _e760 = rbThin;
param_76 = _e721;
param_77 = (length(vec2<f32>((_e737 - (_e740 * 0.16f)), (((_e542 + 1.03f) - ((_e727 * 0.04f) * _e750)) - (0.03f * (_e744 - 0.5f))))) - ((0.03f + (0.045f * _e744)) * _e760));
param_78 = 0.04f;
let _e763 = smin_f((&param_76), (&param_77), (&param_78));
local_5 = _e763;
continue;
} else {
break;
}
continuing {
let _e826 = local_5;
phi_7634_ = _e826;
phi_7633_ = (_e723 + 1i);
}
}
let _e767 = floor(((_e557 * 1.25f) + 0.5f));
param_79 = ((_e767 - (floor((_e767 / 200f)) * 200f)) + 3f);
let _e773 = rbH_f((&param_79));
let _e774 = (*q_2)[0u];
let _e775 = (_e773 - 0.5f);
let _e780 = vec2<f32>((_e774 - (0.34f * _e775)), (_e557 - (_e767 * 0.8f)));
b_2 = _e780;
let _e783 = b_2[1u];
let _e785 = b_2[0u];
let _e789 = (_e780 + (vec2<f32>(_e783, -(_e785)) * (0.9f * _e775)));
b_2 = _e789;
let _e793 = b_2[1u];
let _e796 = b_2[0u];
let _e810 = local_3;
return (0.92f * min(_e810, (length(max(vec2<f32>(max((length((_e789 * vec2<f32>(0.9f, 1.15f))) - 0.24f), (((abs(_e793) * 0.8f) + (abs(_e796) * 0.5f)) - 0.24f)), (abs((_e542 + 0.95f)) - 0.01f)), vec2<f32>(0f, 0f))) - 0.025f)));
}
fn rbBent_f(q_3: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e506 = (*q_3)[2u];
let _e507 = (_e506 * 0.07692308f);
let _e509 = (*q_3)[0u];
let _e514 = (*q_3)[1u];
let _e515 = rbSink;
let _e521 = (*q_3)[2u];
return vec3<f32>((_e509 - ((_e506 * 0.08461539f) * _e507)), (_e514 + (((_e515 * 4f) * _e507) * (1f - _e507))), _e521);
}
fn rbDisc_f(d_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> vec3<f32> {
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var phi_7524_: vec3<f32>;
let _e510 = (*d_2);
let _e511 = length(_e510);
let _e514 = given.uOwn[0i];
if (_e514 > 0f) {
phi_7524_ = vec3<f32>(2.4f, 1.5f, 0.7f);
} else {
let _e517 = (*d_2);
param_80 = (_e517 * 60f);
let _e519 = noise_f((&param_80));
phi_7524_ = (vec3<f32>(0.75f, 0.85f, 0.95f) * (0.8f + (0.3f * _e519)));
}
let _e524 = phi_7524_;
let _e526 = (*r_1);
let _e528 = (*r_1);
param_81 = (_e526 + 0.004f);
param_82 = (_e528 - 0.004f);
param_83 = _e511;
let _e530 = rbS_f((&param_81), (&param_82), (&param_83));
let _e531 = (*r_1);
let _e533 = max((_e511 - _e531), 0f);
return ((_e524 * abs(_e514)) * (_e530 + (0.13f * exp((_e533 * -9f)))));
}
fn rbOver_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var vp: vec2<f32>;
var rd: vec3<f32>;
var param_84: vec2<f32>;
var param_85: f32;
var b_3: vec3<f32>;
var param_86: vec3<f32>;
var b_4: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var c_6: vec2<f32>;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var o: vec2<f32>;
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
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var b_5: vec3<f32>;
var param_147: vec3<f32>;
var n_1: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var mp: vec4<f32>;
var param_153: vec2<f32>;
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
var x_3: vec2<f32>;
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
var dp: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var phi_7645_: f32;
var phi_7688_: vec3<f32>;
var phi_7649_: f32;
var phi_7646_: i32;
var phi_7650_: f32;
var phi_7648_: f32;
var phi_7647_: i32;
var phi_7676_: f32;
var phi_7671_: f32;
var phi_7681_: f32;
var phi_7669_: f32;
var phi_5455_: bool;
var phi_5462_: bool;
var phi_7652_: f32;
var phi_7675_: f32;
var phi_7670_: f32;
var phi_7665_: f32;
var local_6: bool;
var local_7: f32;
var phi_7673_: f32;
var phi_7713_: f32;
var phi_7762_: f32;
var phi_7693_: vec3<f32>;
var phi_7700_: vec3<f32>;
var phi_7695_: f32;
var phi_7699_: vec3<f32>;
var phi_7696_: f32;
var phi_7701_: vec3<f32>;
var phi_7733_: vec3<f32>;
var phi_7728_: f32;
var phi_7730_: f32;
var phi_7754_: vec3<f32>;
var phi_7753_: vec3<f32>;
var phi_7752_: i32;
var phi_6512_: bool;
var phi_7763_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
vp = vec2<f32>(-0.1f, 0.07f);
let _e628 = given.uTravel;
let _e629 = (_e628 * 0.1f);
rbGo = (_e629 - (floor((_e629 / 160f)) * 160f));
let _e635 = given.uLevel;
let _e638 = rbOld;
rbThin = ((1f + (0.1f * _e635)) * exp2((0.6f * _e638)));
let _e644 = given.uOwn[5i];
if (_e644 < 0f) {
phi_7645_ = (2.5f * _e644);
} else {
phi_7645_ = (0.7f * _e644);
}
let _e649 = phi_7645_;
rbSink = (0.55f * exp2(_e649));
let _e654 = given.uOwn[3i];
let _e656 = exp2((0.45f * _e654));
let _e657 = (0.86f * _e656);
let _e659 = given.uTime;
let _e668 = vec3<f32>((0.07f + (0.015f * sin((_e659 * 0.2f)))), (0.14f + (0.012f * sin((_e659 * 0.31f)))), 0f);
let _e669 = (*p_6);
let _e670 = (_e669 - vec2<f32>(-0.1f, 0.07f));
let _e674 = normalize(vec3<f32>(_e670.x, _e670.y, _e657));
rd = _e674;
let _e675 = (*p_6);
let _e679 = length(((_e675 - vec2<f32>(-0.024999999f, 0.010000002f)) * vec2<f32>(1f, 0.85f)));
let _e682 = exp((_e679 * -4.2f));
let _e683 = rbMist;
let _e684 = rbAir;
let _e686 = given.uTone;
let _e694 = rbSun;
let _e698 = given.uCue;
let _e701 = ((_e684 * ((0.22f + ((0.85f + (0.3f * _e686)) * _e682)) + (0.2f * _e683))) + (((_e694 * _e682) * _e682) * (0.7f + _e698)));
let _e704 = given.uOwn[0i];
phi_7688_ = _e701;
if (_e704 != 0f) {
let _e706 = (*p_6);
let _e710 = given.uOwn[7i];
param_84 = ((_e706 - vec2<f32>(-0.1f, 0.07f)) - vec2<f32>(0.04f, (0.04f + (0.12f * max(-(_e710), 0f)))));
param_85 = 0.1f;
let _e717 = rbDisc_f((&param_84), (&param_85));
phi_7688_ = (_e701 + _e717);
}
let _e720 = phi_7688_;
phi_7649_ = 0.4f;
phi_7646_ = 0i;
loop {
let _e722 = phi_7649_;
let _e724 = phi_7646_;
local_11 = _e722;
if (_e724 < 5i) {
param_86 = (_e668 + (_e674 * _e722));
let _e728 = rbBent_f((&param_86));
b_3 = _e728;
let _e730 = b_3[1u];
let _e733 = b_3[0u];
let _e735 = b_3[1u];
local_9 = (_e722 + max(min((_e730 + 0.88f), ((0.86f - length(vec2<f32>((_e733 * 1.1627907f), ((_e735 + 0.12f) * 0.8196721f)))) * 0.86f)), 0f));
continue;
} else {
break;
}
continuing {
let _e1584 = local_9;
phi_7649_ = _e1584;
phi_7646_ = (_e724 + 1i);
}
}
phi_7650_ = 1f;
let _e1591 = local_11;
phi_7648_ = _e1591;
phi_7647_ = 0i;
phi_7676_ = 0f;
phi_7671_ = 1f;
loop {
let _e747 = phi_7650_;
let _e749 = phi_7648_;
let _e751 = phi_7647_;
let _e753 = phi_7676_;
let _e755 = phi_7671_;
local_7 = _e749;
local_15 = _e749;
let _e757 = (_e749 < 11.5f);
phi_7675_ = _e753;
phi_7670_ = _e755;
phi_7665_ = _e747;
local_6 = _e757;
if ((_e751 < 16i) && _e757) {
param_87 = (_e668 + (_e674 * _e749));
let _e761 = rbBent_f((&param_87));
b_4 = _e761;
param_88 = _e761;
let _e762 = rbMap_f((&param_88));
phi_7681_ = _e753;
phi_7669_ = _e747;
if (_e762 < (_e747 * _e749)) {
phi_7681_ = _e749;
phi_7669_ = (_e762 / _e749);
}
let _e767 = phi_7681_;
let _e769 = phi_7669_;
let _e771 = b_4[1u];
let _e772 = (_e771 < -1.3f);
local_10 = _e769;
local_13 = _e767;
phi_5455_ = _e772;
if !(_e772) {
let _e775 = b_4[0u];
phi_5455_ = (abs(_e775) > 1.2f);
}
let _e779 = phi_5455_;
phi_5462_ = _e779;
if !(_e779) {
let _e781 = b_4[1u];
phi_5462_ = (_e781 > 1.4f);
}
let _e784 = phi_5462_;
phi_7652_ = _e762;
if _e784 {
phi_7652_ = 9f;
}
let _e786 = phi_7652_;
local_14 = _e786;
if ((_e786 < (0.003f * _e749)) || (_e786 > 8f)) {
phi_7675_ = _e767;
phi_7670_ = _e786;
phi_7665_ = _e769;
break;
}
local_12 = (_e749 + (_e786 * 1.08f));
continue;
} else {
break;
}
continuing {
let _e1588 = local_10;
phi_7650_ = _e1588;
let _e1593 = local_12;
phi_7648_ = _e1593;
phi_7647_ = (_e751 + 1i);
let _e1597 = local_13;
phi_7676_ = _e1597;
let _e1600 = local_14;
phi_7671_ = _e1600;
}
}
let _e795 = phi_7675_;
let _e797 = phi_7670_;
let _e799 = phi_7665_;
let _e801 = local_6;
if _e801 {
param_89 = 0.0065f;
param_90 = 0.003f;
param_91 = _e799;
let _e802 = rbS_f((&param_89), (&param_90), (&param_91));
let _e804 = local_7;
param_92 = 0.018f;
param_93 = 0.009f;
param_94 = (_e797 / _e804);
let _e806 = rbS_f((&param_92), (&param_93), (&param_94));
phi_7673_ = max(_e802, _e806);
} else {
param_95 = 0.0065f;
param_96 = 0.003f;
param_97 = _e799;
let _e808 = rbS_f((&param_95), (&param_96), (&param_97));
phi_7673_ = _e808;
}
let _e810 = phi_7673_;
let _e811 = (_e810 > 0f);
let _e1614 = local_15;
phi_7713_ = _e1614;
if _e811 {
phi_7713_ = _e795;
}
let _e813 = phi_7713_;
phi_7733_ = _e701;
if (_e810 < 0.99f) {
param_98 = 0.6f;
let _e815 = rot_f((&param_98));
let _e816 = (*p_6);
param_99 = ((((_e815 * _e816) * vec2<f32>(11f, 15f)) + vec2<f32>(3f, 3f)) + vec2((2.5f * _e683)));
let _e823 = rbCrowns_f((&param_99));
c_6 = _e823;
let _e824 = (*p_6);
param_100 = (_e824 * 90f);
let _e826 = noise_f((&param_100));
let _e828 = c_6[1u];
let _e833 = c_6[0u];
let _e842 = (*p_6)[0u];
let _e844 = vp[0u];
let _e849 = (*p_6)[0u];
let _e854 = c_6[0u];
let _e858 = (*p_6)[1u];
let _e859 = ((((0.2f + (0.5f * abs((_e842 - _e844)))) + (0.03f * sin((_e849 * 17f)))) + (0.03f * _e854)) - _e858);
let _e861 = vp[1u];
let _e863 = (*p_6)[1u];
let _e865 = max(((_e861 - 0.12f) - _e863), 0f);
let _e866 = rbLeaf;
let _e870 = rbFog;
param_101 = -0.004f;
param_102 = 0.01f;
param_103 = _e859;
let _e880 = rbS_f((&param_101), (&param_102), (&param_103));
let _e882 = mix(_e720, mix(_e720, (_e866 * (0.04f + (1.6f * ((clamp((0.45f + (0.6f * _e828)), 0f, 1f) * clamp((0.15f + _e833), 0f, 1f)) * (0.2f + ((1.5f * _e826) * _e826)))))), vec3(exp((-(_e870) * ((0.35f + (1.4f * _e682)) + (0.6f * _e683)))))), vec3(_e880));
let _e885 = given.uOwn[6i];
phi_7762_ = _e826;
phi_7693_ = _e882;
if (_e885 > 0f) {
param_104 = 0.7f;
let _e887 = rot_f((&param_104));
let _e888 = (*p_6);
param_105 = ((_e887 * _e888) * 61f);
let _e891 = noise_f((&param_105));
param_106 = 2f;
let _e893 = rot_f((&param_106));
let _e894 = (*p_6);
param_107 = ((_e893 * _e894) * 131f);
let _e897 = noise_f((&param_107));
let _e899 = ((0.6f * _e891) + (0.4f * _e897));
let _e900 = (*p_6);
param_108 = (_e900 * 7f);
let _e902 = noise_f((&param_108));
let _e903 = (*p_6)[1u];
let _e907 = (*p_6)[0u];
let _e911 = (((_e903 * 19f) + (1.1f * _e902)) + (0.8f * sin((_e907 * 4f))));
param_109 = vec2<f32>(_e911, 1f);
let _e913 = noise_f((&param_109));
let _e916 = (*p_6)[0u];
param_110 = vec2<f32>((_e911 * 3.1f), ((_e916 * 1.5f) + 4f));
let _e920 = noise_f((&param_110));
param_111 = 0.15f;
param_112 = 0.85f;
param_113 = (((_e913 * 0.55f) + (0.3f * _e920)) + (0.08f * _e899));
let _e925 = rbS_f((&param_111), (&param_112), (&param_113));
let _e926 = (*p_6)[0u];
let _e930 = (*p_6)[1u];
param_114 = vec2<f32>(((_e926 * 17f) + (6f * _e902)), (_e930 * 4f));
let _e933 = noise_f((&param_114));
let _e938 = (((0.45f + (0.4f * _e933)) + (0.12f * _e899)) + 0.1f);
let _e939 = c_6[0u];
let _e942 = (*p_6)[0u];
let _e943 = vp[0u];
let _e948 = rbRock;
let _e955 = rbFog;
let _e964 = fract(((abs((_e942 - _e943)) * 7f) + _e902));
param_115 = 0.3f;
param_116 = 0.7f;
param_117 = _e964;
let _e965 = rbS_f((&param_115), (&param_116), (&param_117));
param_118 = -0.003f;
param_119 = 0.003f;
param_120 = ((_e859 - (0.03f * _e939)) + (0.09f * (_e965 - _e964)));
let _e969 = rbS_f((&param_118), (&param_119), (&param_120));
phi_7762_ = _e899;
phi_7693_ = mix(_e882, mix(_e720, ((((_e948 * mix(vec3<f32>(0.3f, 0.085f, 0.035f), vec3<f32>(0.8f, 0.42f, 0.2f), vec3(_e925))) * _e938) * _e938) * 1.25f), vec3(exp((-(_e955) * (0.1f + (0.8f * _e682)))))), vec3((max(_e885, 0f) * _e969)));
}
let _e974 = phi_7762_;
let _e976 = phi_7693_;
let _e977 = (_e885 < 0f);
phi_7699_ = _e976;
if _e977 {
let _e978 = (*p_6);
let _e980 = (_e978 + vec2<f32>(0.16f, 0.049999997f));
o = _e980;
let _e982 = max(-(_e885), 0f);
phi_7700_ = mix(_e976, _e720, vec3(_e982));
phi_7695_ = 3f;
loop {
let _e986 = phi_7700_;
let _e988 = phi_7695_;
local_17 = _e986;
if (_e988 > -0.5f) {
param_121 = _e980;
param_122 = _e988;
let _e990 = rbRidge_f((&param_121), (&param_122));
let _e992 = o[1u];
let _e993 = (_e990 - _e992);
let _e994 = rbRock;
param_123 = -0.002f;
param_124 = 0.003f;
param_125 = _e993;
let _e1002 = rbS_f((&param_123), (&param_124), (&param_125));
param_126 = 0.4f;
param_127 = 0.05f;
param_128 = _e993;
let _e1004 = rbS_f((&param_126), (&param_127), (&param_128));
local_16 = mix(_e986, mix(((_e994 * vec3<f32>(0.2f, 0.24f, 0.3f)) * (0.5f + _e974)), _e720, vec3((0.25f + (0.2f * _e988)))), vec3(((_e982 * _e1002) * _e1004)));
continue;
} else {
break;
}
continuing {
let _e1619 = local_16;
phi_7700_ = _e1619;
phi_7695_ = (_e988 - 1f);
}
}
let _e1623 = local_17;
phi_7699_ = _e1623;
}
let _e1010 = phi_7699_;
let _e1011 = rbAir;
param_129 = 0.5f;
param_130 = 0.8f;
let _e1013 = rbRip;
param_131 = _e1013;
let _e1014 = rbS_f((&param_129), (&param_130), (&param_131));
let _e1017 = rbMoss;
let _e1021 = rbRock;
let _e1024 = (*p_6);
param_132 = (_e1024 * vec2<f32>(23f, 60f));
let _e1026 = noise_f((&param_132));
let _e1033 = given.uOwn[7i];
if (_e1033 < 0f) {
param_133 = 0.5f;
param_134 = 0.6f;
param_135 = _e683;
let _e1035 = rbS_f((&param_133), (&param_134), (&param_135));
phi_7696_ = (_e1035 * (1f - max(-(_e1033), 0f)));
} else {
param_136 = 0.5f;
param_137 = 0.6f;
param_138 = _e683;
let _e1040 = rbS_f((&param_136), (&param_137), (&param_138));
phi_7696_ = _e1040;
}
let _e1042 = phi_7696_;
let _e1044 = mix(((_e1011 * vec3<f32>(0.3f, 0.54f, 0.66f)) * (0.45f + _e1014)), ((vec3<f32>(0.01f, 0.016f, 0.016f) + (_e1017 * 0.08f)) + (((_e1021 * max(_e885, 0f)) * vec3<f32>(0.16f, 0.06f, 0.025f)) * (0.35f + (0.9f * _e1026)))), vec3(_e1042));
phi_7701_ = _e1044;
if _e977 {
let _e1045 = (*p_6)[0u];
let _e1050 = log((_e865 + 0.05f));
param_139 = vec2<f32>(((_e1045 * 5f) + (_e659 * 0.01f)), (_e1050 * 5f));
let _e1053 = noise_f((&param_139));
let _e1054 = (*p_6)[0u];
param_140 = vec2<f32>((_e1054 * 17f), (_e1050 * 13f));
let _e1058 = noise_f((&param_140));
let _e1059 = rbAir;
let _e1061 = rbAir;
let _e1062 = rbSun;
param_141 = 0.3f;
param_142 = 0.75f;
param_143 = ((_e1053 * 0.7f) + (_e1058 * 0.3f));
let _e1068 = rbS_f((&param_141), (&param_142), (&param_143));
phi_7701_ = mix(_e1044, mix((_e1059 * 0.5f), (_e1061 + (_e1062 * 0.12f)), vec3(_e1068)), vec3(max(-(_e885), 0f)));
}
let _e1076 = phi_7701_;
let _e1079 = rbFog;
param_144 = 0f;
param_145 = 0.05f;
param_146 = _e865;
let _e1089 = rbS_f((&param_144), (&param_145), (&param_146));
phi_7733_ = mix(_e1010, mix(_e1076, _e720, vec3(clamp((((exp(((_e865 * -6f) / _e1079)) * 0.8f) + (2.4f * _e682)) - 0.5f), 0f, 1f))), vec3(_e1089));
}
let _e1093 = phi_7733_;
phi_7754_ = _e1093;
if _e811 {
param_147 = (_e668 + (_e674 * _e813));
let _e1096 = rbBent_f((&param_147));
b_5 = _e1096;
let _e1099 = vec2<f32>((0.004f + (0.0015f * _e813)), 0f);
param_148 = (_e1096 + _e1099.xyy);
let _e1102 = rbMap_f((&param_148));
param_149 = (_e1096 + _e1099.yxy);
let _e1105 = rbMap_f((&param_149));
param_150 = (_e1096 + _e1099.yyx);
let _e1108 = rbMap_f((&param_150));
n_1 = normalize(((vec3<f32>(_e1102, _e1105, _e1108) - vec3((_e799 * _e813))) + vec3<f32>(0f, 0.000001f, 0f)));
let _e1116 = b_5[2u];
let _e1117 = rbGo;
let _e1118 = (_e1116 + _e1117);
let _e1124 = abs(((_e1118 - (floor((_e1118 / 160f)) * 160f)) - 80f));
let _e1126 = b_5[1u];
let _e1127 = (_e1126 + 1f);
let _e1128 = (_e1127 < 0.2f);
if _e1128 {
let _e1130 = b_5[0u];
phi_7728_ = (_e1130 * 1.3f);
} else {
let _e1133 = b_5[0u];
let _e1134 = b_5[1u];
phi_7728_ = (2.2f * atan2(_e1133, (0.5f - _e1134)));
}
let _e1139 = phi_7728_;
param_151 = vec2<f32>((_e1139 * 13f), (_e1124 * 2.6f));
let _e1143 = noise_f((&param_151));
param_152 = vec2<f32>(((_e1139 * 48f) + (4f * _e1143)), (_e1124 * 6f));
let _e1149 = noise_f((&param_152));
let _e1154 = mix(0.5f, _e1149, (1f / (1f + ((0.06f * _e813) * _e813))));
let _e1155 = rbFog;
let _e1157 = (0.002f * _e813);
let _e1160 = ((0.001f * _e813) * _e813);
let _e1165 = exp((-(_e1155) * (_e813 * (_e1157 + _e1160))));
let _e1166 = n_1;
n_1 = normalize((_e1166 + (vec3<f32>((_e1154 - 0.5f), (0.6f * (_e1143 - 0.5f)), 0f) * (select(0.8f, 0.4f, _e1128) * _e1165))));
if (_e1127 < 0.15f) {
phi_7730_ = (0.55f + (7f * _e1127));
} else {
let _e1180 = b_5[0u];
let _e1182 = b_5[1u];
phi_7730_ = (1f - (6f * (length(vec2<f32>((_e1180 * 1.1627907f), ((_e1182 + 0.12f) * 0.8196721f))) - 1f)));
}
let _e1191 = phi_7730_;
let _e1194 = ((clamp(_e1191, 0f, 1f) * 0.85f) + 0.15f);
let _e1196 = n_1[1u];
let _e1199 = clamp((0.5f + (0.5f * _e1196)), 0f, 1f);
let _e1201 = n_1[2u];
let _e1205 = b_5[2u];
let _e1208 = b_5[1u];
param_153 = vec2<f32>(clamp((_e1205 * 0.07692308f), 0f, 1f), clamp((0.5f - (0.5f * _e1208)), 0f, 1f));
let _e1213 = piece_f((&param_153));
mp = _e1213;
let _e1215 = mp[3u];
param_154 = 0.06f;
param_155 = 0.07f;
param_156 = _e1127;
let _e1217 = rbS_f((&param_154), (&param_155), (&param_156));
param_157 = 0.115f;
param_158 = 0.1f;
param_159 = _e1127;
let _e1218 = rbS_f((&param_157), (&param_158), (&param_159));
let _e1221 = b_5[0u];
param_160 = 0.75f;
param_161 = 0.6f;
param_162 = abs(_e1221);
let _e1223 = rbS_f((&param_160), (&param_161), (&param_162));
param_163 = 0.6f;
param_164 = 0.9f;
let _e1225 = n_1[1u];
param_165 = _e1225;
let _e1226 = rbS_f((&param_163), (&param_164), (&param_165));
let _e1227 = (((_e1217 * _e1218) * _e1223) * _e1226);
let _e1228 = rbBark;
let _e1233 = rbMoss;
param_166 = 0.6f;
param_167 = 0.9f;
param_168 = ((_e1199 + (0.6f * _e1143)) - 0.3f);
let _e1240 = rbS_f((&param_166), (&param_167), (&param_168));
let _e1248 = rbAir;
let _e1255 = rbAir;
let _e1260 = rbSun;
let _e1263 = b_5[2u];
let _e1265 = abs((_e1263 - 13f));
let _e1275 = n_1;
let _e1281 = rbAir;
let _e1283 = rbSun;
let _e1294 = given.uTexture;
let _e1307 = _e1213.xyz;
let _e1310 = given.uEnergy;
let _e1315 = (0.1f + (0.9f * _e1199));
let _e1323 = rbHit;
let _e1324 = rbAt;
let _e1330 = given.uHits;
param_169 = ((length((_e1096 - vec3<f32>((0.2f * _e1324), -0.95f, 2.4f))) - (2.2f * (1f - _e1330))) * 2.6f);
let _e1335 = rbG_f((&param_169));
let _e1345 = given.uOwn[7i];
phi_7754_ = mix(_e1093, mix(_e720, (((((mix((mix((_e1228 * (0.12f + ((1.8f * _e1143) * _e1154))), (_e1233 * (0.1f + (0.9f * _e1154))), vec3((_e1240 * 0.9f))) * mix(1f, (0.3f + (1.3f * _e1154)), _e1165)), ((_e1248 * 0.11f) * (0.5f + (0.7f * _e1143))), vec3(_e1227)) * ((_e1255 * (0.1f + ((0.75f * _e1199) * _e1199))) + ((((_e1260 * 1.6f) * clamp((0.1f + (0.9f * _e1201)), 0f, 1f)) * exp((_e1265 * -0.16f))) * (1f + _e698)))) * _e1194) + (((((_e1281 * 0.5f) + (_e1283 * (0.4f + (1.2f * _e698)))) * (pow(clamp(dot(reflect(_e674, _e1275), vec3<f32>(0.14552137f, 0.1940285f, 0.9701425f)), 0f, 1f), 12f) * _e1194)) * (((0.04f + (0.22f * clamp(_e1215, 0f, 1f))) + (0.5f * _e1227)) + (0.12f * _e1294))) * mix((0.1f + (((1.4f * _e1154) * _e1154) * 2f)), (0.25f + (0.5f * _e1143)), _e1227))) + (((((_e1307 * _e1307) * (0.1f + (0.75f * _e1310))) * _e1315) * (0.1f + ((1.6f * _e1154) * _e1154))) * _e1194)) + (((((_e1323 * _e1335) * _e1315) * (0.1f + ((_e1154 * _e1154) * 1.5f))) * _e1194) * (0.8f + (2.2f * max(_e1345, 0f))))), vec3(_e1165)), vec3(_e810));
}
let _e1356 = phi_7754_;
let _e1361 = rbSink;
let _e1365 = _e668.xy;
let _e1369 = (vec2<f32>(-0.1f, 0.07f) + (((vec2<f32>((0.341f + (0.1f * sin((_e659 * 0.05f)))), (-0.95f - (_e1361 * 0.985f))) - _e1365) * vec2<f32>(0.1388889f, 0.1388889f)) * _e657));
rbFeet = vec3<f32>(_e1369.x, _e1369.y, (_e656 * 0.12541667f));
let _e1375 = rd[2u];
rbSee = select(0f, 0.85f, ((_e813 * _e1375) > 6.6f));
rbSky = _e720;
phi_7753_ = _e1356;
phi_7752_ = 0i;
loop {
let _e1380 = phi_7753_;
let _e1382 = phi_7752_;
local_8 = _e1380;
if (_e1382 < 8i) {
let _e1384 = f32(_e1382);
param_170 = (_e1384 + 2f);
let _e1386 = rbH_f((&param_170));
let _e1388 = rbGo;
let _e1389 = ((_e1384 * 1.25f) - _e1388);
let _e1394 = ((_e1389 - (floor((_e1389 / 10f)) * 10f)) + 0.9f);
let _e1395 = (_e1394 * 0.07692308f);
let _e1396 = (_e657 / _e1394);
let _e1397 = (*p_6);
let _e1406 = rbSink;
x_3 = ((((_e1397 - vec2<f32>(-0.1f, 0.07f)) / vec2(_e1396)) + _e1365) - vec2<f32>(((_e1394 * 0.08461539f) * _e1395), ((1f - (0.75f * _e1386)) - (((_e1406 * 4f) * _e1395) * (1f - _e1395)))));
let _e1415 = x_3[0u];
let _e1417 = select(1f, 0f, (_e1415 < 0f));
let _e1423 = given.uBands[((2i * _e1382) + i32(_e1417))];
let _e1425 = x_3[1u];
let _e1436 = rbOld;
let _e1440 = (-(_e1425) / (((0.25f + (0.3f * fract(((_e1386 * 7f) + (0.4f * _e1417))))) * (1f + (0.1f * _e1423))) * exp2((0.5f * _e1436))));
let _e1443 = ((_e1440 < -0.1f) || (_e1440 > 1.1f));
phi_6512_ = _e1443;
if !(_e1443) {
let _e1445 = rd[2u];
phi_6512_ = (_e1394 > (_e813 * _e1445));
}
let _e1449 = phi_6512_;
if _e1449 {
phi_7763_ = _e1380;
continue;
}
let _e1450 = x_3[0u];
let _e1470 = x_3[1u];
x_3[0u] = (((((abs(_e1450) - 0.1f) - (0.55f * _e1386)) - (0.06f * _e1417)) + ((((0.012f + (0.06f * _e1423)) * sin((((_e659 * (0.6f + (0.4f * _e1386))) + (_e1384 * 2f)) + _e1417))) * _e1440) * _e1440)) + (0.01f * sin(((_e1470 * 30f) + _e1384))));
let _e1476 = rbPx;
let _e1477 = (_e1476 / _e1396);
let _e1480 = given.uOwn[7i];
param_171 = 0.9f;
param_172 = 1.6f;
param_173 = _e1394;
let _e1486 = rbS_f((&param_171), (&param_172), (&param_173));
param_174 = 10.8f;
param_175 = 8f;
param_176 = _e1394;
let _e1488 = rbS_f((&param_174), (&param_175), (&param_176));
let _e1489 = (((1f - min((3f * max(-(_e1480), 0f)), 1f)) * _e1486) * _e1488);
let _e1490 = x_3[0u];
let _e1500 = rbBark;
let _e1502 = rbFog;
param_177 = (abs((abs(_e1490) - (0.018f * (1f - (0.6f * _e1440))))) - (0.0045f * (1.1f - _e1440)));
param_178 = _e1477;
let _e1511 = rbIn_f((&param_177), (&param_178));
param_179 = -0.05f;
param_180 = 0f;
param_181 = _e1440;
let _e1513 = rbS_f((&param_179), (&param_180), (&param_181));
param_182 = 1f;
param_183 = 0.9f;
param_184 = _e1440;
let _e1515 = rbS_f((&param_182), (&param_183), (&param_184));
let _e1519 = rbAir;
let _e1524 = given.uKeys;
param_185 = 0f;
param_186 = 1f;
param_187 = sin((((_e659 * 1.7f) + (_e1384 * 3f)) + _e1417));
let _e1531 = rbS_f((&param_185), (&param_186), (&param_187));
let _e1535 = x_3[0u];
param_188 = (length(vec2<f32>(_e1535, ((_e1440 - 1f) * 0.4f))) - 0.007f);
param_189 = _e1477;
let _e1541 = rbIn_f((&param_188), (&param_189));
phi_7763_ = (mix(_e1380, mix((_e1500 * 0.5f), _e720, vec3((1f - exp((((_e1502 * -0.01f) * _e1394) * _e1394))))), vec3((((_e1489 * _e1511) * _e1513) * _e1515))) + (((_e1519 * _e1489) * ((0.5f + (2f * _e1423)) + ((4f * _e1524) * _e1531))) * _e1541));
continue;
} else {
break;
}
continuing {
let _e1545 = phi_7763_;
phi_7753_ = _e1545;
phi_7752_ = (_e1382 + 1i);
}
}
let _e1548 = given.uHits;
let _e1549 = (1f - _e1548);
let _e1550 = (*p_6);
let _e1552 = rbAt;
dp = ((_e1550 - vec2<f32>(-0.1f, 0.07f)) - (((vec2<f32>((0.2f * _e1552), mix(0.9f, -0.95f, (_e1549 * _e1549))) - _e1365) * vec2<f32>(0.41666666f, 0.41666666f)) * _e657));
let _e1561 = rbHit;
let _e1566 = dp[0u];
param_190 = (abs(_e1566) - 0.004f);
param_191 = 0.002f;
let _e1569 = rbIn_f((&param_190), (&param_191));
let _e1572 = dp[1u];
param_192 = 0.05f;
param_193 = 0f;
param_194 = abs(_e1572);
let _e1574 = rbS_f((&param_192), (&param_193), (&param_194));
let _e1578 = local_8;
return (_e1578 + ((((_e1561 + vec3((0.6f * _e1548))) * _e1569) * _e1574) * 1.3f));
}
fn rbSkin_f(along: ptr<function, f32>, lit: ptr<function, vec3<f32>>, wet: ptr<function, f32>, mossy: ptr<function, f32>) -> vec3<f32> {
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
let _e519 = (*along);
let _e521 = rbId;
let _e524 = rbV;
let _e526 = rbId;
param_195 = vec2<f32>(((_e519 * 70f) + (_e521 * 11f)), ((_e524 * 2.5f) + (_e526 * 5f)));
let _e530 = noise_f((&param_195));
let _e531 = (*along);
let _e533 = rbId;
let _e536 = rbV;
let _e537 = rbId;
param_196 = vec2<f32>(((_e531 * 19f) + (_e533 * 7f)), (_e536 + (_e537 * 3f)));
let _e541 = noise_f((&param_196));
let _e542 = rbV;
let _e544 = (0.5f + (0.5f * _e542));
let _e545 = rbBark;
let _e546 = (*wet);
let _e553 = (0.9f * _e530);
let _e556 = rbMoss;
let _e566 = (*mossy);
param_197 = 0.5f;
param_198 = 0.85f;
param_199 = ((((_e544 * 0.8f) + (0.65f * _e541)) - 0.35f) + _e566);
let _e568 = rbS_f((&param_197), (&param_198), (&param_199));
let _e572 = rbAir;
let _e573 = (*wet);
param_200 = 0.66f;
param_201 = 0.9f;
param_202 = _e544;
let _e577 = rbS_f((&param_200), (&param_201), (&param_202));
param_203 = 0.35f;
param_204 = 0.8f;
param_205 = _e530;
let _e579 = rbS_f((&param_203), (&param_204), (&param_205));
let _e581 = rbV;
let _e582 = rbV;
let _e589 = (*lit);
return ((mix(((_e545 * (0.05f + (((0.9f + (0.5f * _e546)) * _e544) * _e544))) * (0.55f + _e553)), ((_e556 * (0.08f + (_e544 * _e544))) * (0.5f + _e553)), vec3((0.9f * _e568))) + ((((_e572 * (0.03f + (0.3f * _e573))) * _e577) * _e579) * sqrt(max((1f - (_e581 * _e582)), 0f)))) + ((_e589 * (0.2f + (0.8f * _e544))) * (0.3f + _e553)));
}
fn rbSag_f() -> f32 {
var phi_7523_: f32;
let _e506 = given.uOwn[5i];
if (_e506 < 0f) {
phi_7523_ = (1.6f * _e506);
} else {
phi_7523_ = (0.75f * _e506);
}
let _e511 = phi_7523_;
return (0.155f * exp2(_e511));
}
fn rbDeck_f(x_4: ptr<function, f32>) -> f32 {
let _e505 = (*x_4);
let _e506 = (_e505 * 1.6129032f);
let _e509 = rbSag_f();
return ((0.085f - (_e505 * 0.07258065f)) - (_e509 * (1f - (_e506 * _e506))));
}
fn rbStrand_f(d_3: ptr<function, f32>, r_2: ptr<function, f32>, z: ptr<function, f32>, id: ptr<function, f32>) {
var param_206: f32;
var param_207: f32;
let _e510 = (*r_2);
(*r_2) = max(_e510, 0.0001f);
let _e512 = (*d_3);
let _e514 = (*r_2);
param_206 = (abs(_e512) - _e514);
let _e516 = rbPx;
param_207 = _e516;
let _e517 = rbIn_f((&param_206), (&param_207));
let _e518 = (*z);
let _e520 = (*r_2);
let _e522 = (*d_3);
let _e523 = (*d_3);
let _e525 = (*r_2);
let _e526 = (*r_2);
let _e534 = (((2f + _e518) + ((36f * _e520) * sqrt(max((1f - ((_e522 * _e523) / (_e525 * _e526))), 0f)))) * _e517);
let _e535 = rbTop;
if (_e534 > _e535) {
rbTop = _e534;
let _e537 = (*d_3);
let _e538 = (*r_2);
rbV = clamp((_e537 / _e538), -1f, 1f);
let _e541 = (*id);
rbId = _e541;
}
let _e542 = rbCov;
rbCov = max(_e542, _e517);
return;
}
fn rbGorge_f(p_7: ptr<function, vec2<f32>>, sky: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_208: vec2<f32>;
var param_209: f32;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: vec2<f32>;
var c_7: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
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
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: vec2<f32>;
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
var phi_7501_: f32;
var phi_7499_: i32;
var phi_7520_: f32;
var phi_7504_: vec3<f32>;
var phi_7502_: f32;
var phi_7500_: f32;
var phi_7506_: vec3<f32>;
var phi_7516_: f32;
var phi_7513_: vec3<f32>;
var phi_7512_: f32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: vec3<f32>;
var local_22: f32;
var local_23: f32;
phi_7501_ = 0f;
phi_7499_ = 0i;
loop {
let _e543 = phi_7501_;
let _e545 = phi_7499_;
local_23 = _e543;
if (_e545 < 4i) {
let _e548 = (*p_7)[1u];
let _e549 = (*p_7);
param_208 = _e549;
param_209 = _e543;
let _e550 = rbRidge_f((&param_208), (&param_209));
phi_7520_ = _e543;
if (_e548 > (_e550 + (0.66f / (10f + (7f * _e543))))) {
phi_7520_ = (_e543 + select(0f, 1f, (_e543 < (f32(_e545) + 0.5f))));
}
let _e562 = phi_7520_;
local_20 = _e562;
continue;
} else {
break;
}
continuing {
let _e769 = local_20;
phi_7501_ = _e769;
phi_7499_ = (_e545 + 1i);
}
}
phi_7504_ = vec3<f32>(0f, 0f, 0f);
phi_7502_ = 1f;
let _e780 = local_23;
phi_7500_ = _e780;
loop {
let _e565 = phi_7504_;
let _e567 = phi_7502_;
let _e569 = phi_7500_;
local_18 = _e567;
local_19 = _e565;
if ((_e569 < 3.5f) && (_e567 > 0.02f)) {
let _e574 = (10f + (7f * _e569));
let _e575 = (*p_7);
param_210 = _e575;
param_211 = _e569;
let _e576 = rbRidge_f((&param_210), (&param_211));
param_212 = (0.6f + _e569);
let _e578 = rot_f((&param_212));
let _e579 = (*p_7);
let _e584 = (((_e578 * _e579) * _e574) + vec2((_e569 * 13.7f)));
param_213 = (_e584 * 1.9f);
let _e586 = noise_f((&param_213));
param_214 = (_e584 + (vec2<f32>(_e586, (0.8f - _e586)) * 0.9f));
let _e591 = rbCrowns_f((&param_214));
c_7 = _e591;
let _e593 = c_7[0u];
let _e599 = (*p_7)[1u];
let _e600 = (((((_e593 - 0.25f) * 0.6f) / _e574) + _e576) - _e599);
param_215 = (_e584 * 8f);
let _e602 = noise_f((&param_215));
let _e604 = c_7[1u];
let _e608 = c_7[0u];
let _e616 = ((clamp((0.45f + (0.62f * _e604)), 0f, 1f) * clamp((0.15f + (0.95f * _e608)), 0f, 1f)) * (0.25f + ((1.5f * _e602) * _e602)));
param_216 = -0.003f;
param_217 = 0.006f;
param_218 = _e600;
let _e617 = rbS_f((&param_216), (&param_217), (&param_218));
param_219 = 0.1f;
param_220 = 0.35f;
param_221 = (_e602 + (18f * _e600));
let _e620 = rbS_f((&param_219), (&param_220), (&param_221));
let _e621 = (_e617 * _e620);
let _e622 = rbFog;
let _e626 = (*p_7)[1u];
param_222 = 0.12f;
param_223 = -0.45f;
param_224 = (_e626 - _e576);
let _e628 = rbS_f((&param_222), (&param_223), (&param_224));
let _e636 = (1f - exp((-(_e622) * ((0.1f + (0.42f * _e569)) + ((0.75f * _e628) * (0.5f + (0.2f * _e569)))))));
let _e637 = rbLeaf;
let _e639 = given.uCue;
let _e646 = rbSun;
let _e647 = rbLeaf;
let _e651 = c_7[0u];
param_225 = 0.5f;
param_226 = 1.1f;
param_227 = (_e651 + (0.3f * _e602));
let _e654 = rbS_f((&param_225), (&param_226), (&param_227));
let _e656 = ((_e637 * (0.05f + (((1.3f + (1.4f * _e639)) * _e616) * _e616))) + ((((_e646 * _e647) * 0.9f) * _e616) * _e654));
let _e659 = given.uOwn[6i];
phi_7516_ = _e636;
phi_7513_ = _e656;
phi_7512_ = _e621;
if (_e659 != 0f) {
let _e661 = (*p_7)[1u];
let _e668 = (*p_7)[0u];
let _e673 = (((_e661 * (30f - (4f * _e569))) + (1.6f * _e586)) + (0.7f * sin(((_e668 * 3f) + _e569))));
let _e674 = (*p_7)[0u];
let _e680 = (*p_7)[1u];
param_228 = vec2<f32>(((((_e674 * _e574) * 1.7f) + _e569) + (2f * _e586)), (_e680 * 11f));
let _e683 = noise_f((&param_228));
let _e684 = (0.75f * _e683);
let _e685 = (0.25f + _e684);
param_229 = vec2<f32>(_e673, (_e569 * 3f));
let _e688 = noise_f((&param_229));
param_230 = vec2<f32>((_e673 * 3.1f), (_e569 + 7f));
let _e693 = noise_f((&param_230));
let _e696 = (_e659 > 0f);
if _e696 {
param_231 = 0.2f;
param_232 = 0.8f;
param_233 = ((_e688 * 0.65f) + (0.35f * _e693));
let _e697 = rbS_f((&param_231), (&param_232), (&param_233));
phi_7506_ = mix(vec3<f32>(0.3f, 0.085f, 0.035f), vec3<f32>(0.8f, 0.42f, 0.2f), vec3(_e697));
} else {
let _e704 = (*p_7)[1u];
param_234 = 0.35f;
param_235 = 0.75f;
param_236 = (((0.5f * (_e602 + _e586)) + (0.6f * (_e704 - _e576))) + 0.15f);
let _e709 = rbS_f((&param_234), (&param_235), (&param_236));
phi_7506_ = mix(vec3<f32>(0.16f, 0.19f, 0.25f), vec3<f32>(0.55f, 0.58f, 0.62f), vec3(_e709));
}
let _e713 = phi_7506_;
let _e721 = rbSun;
param_237 = 0.5f;
param_238 = 0.9f;
param_239 = _e685;
let _e724 = rbS_f((&param_237), (&param_238), (&param_239));
let _e727 = rbRock;
let _e729 = abs(_e659);
let _e732 = (*p_7)[1u];
param_240 = -0.002f;
param_241 = 0.002f;
param_242 = ((_e576 - _e732) + (0.008f * (_e684 + -0.25f)));
let _e737 = rbS_f((&param_240), (&param_241), (&param_242));
phi_7516_ = mix(_e636, (_e636 * select(0.5f, 0.62f, _e696)), _e729);
phi_7513_ = mix(_e656, ((((_e713 * (0.18f + ((0.9f * _e685) * _e685))) * (1f + (1.2f * _e639))) + (((_e721 * _e713) * 0.35f) * _e724)) * _e727), vec3(_e729));
phi_7512_ = mix(_e621, _e737, _e729);
}
let _e743 = phi_7516_;
let _e745 = phi_7513_;
let _e747 = phi_7512_;
let _e749 = (*sky);
local_21 = (_e565 + (mix(_e745, (_e749 * mix(0.94f, 1f, (_e569 * 0.33333334f))), vec3(_e743)) * (_e567 * _e747)));
local_22 = (_e567 * (1f - _e747));
continue;
} else {
break;
}
continuing {
let _e774 = local_21;
phi_7504_ = _e774;
let _e777 = local_22;
phi_7502_ = _e777;
phi_7500_ = (_e569 + 1f);
}
}
let _e760 = (*sky);
let _e762 = local_18;
let _e765 = local_19;
return (_e765 + (_e760 * _e762));
}
fn rbZoom_f() -> f32 {
let _e506 = given.uOwn[3i];
return (1f - (select(0.42f, 0.35f, (_e506 < 0f)) * _e506));
}
fn rbStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e505 = (*p_8);
let _e507 = rbZoom_f();
return (vec2<f32>(0.1f, -0.02f) + ((_e505 - vec2<f32>(0.1f, -0.02f)) * _e507));
}
fn rbAcross_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_243: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: vec3<f32>;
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
var param_289: vec2<f32>;
var param_290: f32;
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
var d_4: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var q_4: vec2<f32>;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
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
var mp_1: vec4<f32>;
var param_351: vec2<f32>;
var param_352: vec2<f32>;
var param_353: f32;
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
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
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
var param_401: vec3<f32>;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: vec2<f32>;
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
var param_435: f32;
var param_436: f32;
var param_437: f32;
var param_438: f32;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: vec2<f32>;
var param_455: vec2<f32>;
var param_456: vec2<f32>;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var w_1: vec2<f32>;
var param_464: f32;
var param_465: f32;
var d_5: vec2<f32>;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: f32;
var param_473: f32;
var param_474: f32;
var param_475: f32;
var param_476: f32;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var phi_7529_: vec3<f32>;
var phi_7531_: vec3<f32>;
var phi_2169_: bool;
var phi_7535_: vec3<f32>;
var phi_7536_: vec3<f32>;
var phi_7533_: i32;
var phi_7620_: f32;
var phi_7619_: i32;
var local_24: f32;
var phi_7534_: vec3<f32>;
var phi_7547_: f32;
var phi_7546_: f32;
var phi_7543_: f32;
var phi_7542_: i32;
var phi_7627_: f32;
var phi_7624_: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var phi_7548_: vec3<f32>;
var phi_7550_: i32;
var phi_3023_: bool;
var phi_3029_: bool;
var phi_7551_: i32;
var phi_3290_: bool;
var phi_7562_: i32;
var phi_3464_: bool;
var phi_7563_: i32;
var local_34: bool;
var phi_7564_: i32;
var phi_3798_: bool;
var phi_7566_: f32;
var phi_7567_: f32;
var phi_7582_: f32;
var phi_7583_: f32;
var phi_7593_: f32;
var phi_7584_: i32;
var phi_7594_: f32;
var phi_7592_: f32;
var phi_7585_: i32;
var local_35: bool;
var local_36: f32;
var local_37: f32;
var phi_7602_: vec3<f32>;
var phi_7604_: vec3<f32>;
var phi_7596_: i32;
var phi_4367_: bool;
var phi_7601_: vec3<f32>;
var phi_7600_: vec3<f32>;
var phi_7597_: i32;
var phi_4537_: bool;
var phi_4544_: bool;
var phi_4647_: bool;
var phi_7607_: f32;
var local_38: vec3<f32>;
var local_39: vec3<f32>;
var local_40: f32;
var local_41: vec3<f32>;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: vec3<f32>;
var local_50: vec3<f32>;
var local_51: vec3<f32>;
let _e749 = given.uRes[0u];
let _e753 = given.uRes[1u];
let _e756 = (*p_9);
let _e757 = (*p_9);
param_243 = _e757;
let _e758 = rbStand_f((&param_243));
(*p_9) = _e758;
let _e759 = rbZoom_f();
let _e760 = rbPx;
rbPx = (_e760 * _e759);
let _e762 = (*p_9);
let _e765 = length(((_e762 - vec2<f32>(0.2f, 0.22f)) * vec2<f32>(1.15f, 0.8f)));
let _e768 = exp((_e765 * -3.2f));
let _e769 = rbMist;
let _e771 = (*p_9)[0u];
let _e774 = (*p_9)[1u];
let _e777 = ((_e771 - 0.3f) / max((0.75f - _e774), 0.05f));
let _e778 = rbSun;
let _e780 = given.uCue;
let _e784 = given.uTime;
param_244 = ((_e777 * 17f) + (_e784 * 0.05f));
let _e787 = rbW_f((&param_244));
param_245 = ((_e777 * 41f) - (_e784 * 0.07f));
let _e791 = rbW_f((&param_245));
param_246 = -0.3f;
param_247 = 1.2f;
param_248 = (_e787 + (0.6f * _e791));
let _e794 = rbS_f((&param_246), (&param_247), (&param_248));
let _e798 = abs((_e777 + 0.3f));
param_249 = -0.55f;
param_250 = 0.45f;
let _e803 = (*p_9)[1u];
param_251 = _e803;
let _e804 = rbS_f((&param_249), (&param_250), (&param_251));
let _e806 = (((((_e778 * _e780) * (0.15f + _e794)) * exp((_e798 * -2.2f))) * _e804) * 0.8f);
let _e807 = rbAir;
let _e809 = given.uTone;
let _e817 = rbSun;
let _e823 = (((_e807 * ((0.25f + ((0.85f + (0.25f * _e809)) * _e768)) + (0.24f * _e769))) + (((_e817 * _e768) * _e768) * 0.35f)) + (_e806 * 0.5f));
let _e826 = given.uOwn[0i];
phi_7529_ = _e823;
if (_e826 != 0f) {
let _e828 = (*p_9);
param_252 = (_e828 - vec2<f32>(0.2f, 0.2f));
param_253 = 0.075f;
let _e830 = rbDisc_f((&param_252), (&param_253));
phi_7529_ = (_e823 + _e830);
}
let _e833 = phi_7529_;
let _e834 = (*p_9)[1u];
phi_7531_ = _e823;
if (_e834 > -0.21f) {
let _e836 = (*p_9);
param_254 = _e836;
param_255 = _e833;
let _e837 = rbGorge_f((&param_254), (&param_255));
phi_7531_ = _e837;
}
let _e839 = phi_7531_;
let _e840 = (*p_9)[0u];
let _e842 = (*p_9)[1u];
let _e846 = ((_e840 - 0.215f) - (0.006f * sin((_e842 * 40f))));
param_256 = 0.24f;
param_257 = 0f;
let _e847 = (*p_9)[1u];
param_258 = _e847;
let _e848 = rbS_f((&param_256), (&param_257), (&param_258));
let _e852 = (abs(_e846) < 0.04f);
phi_2169_ = _e852;
if _e852 {
let _e853 = (*p_9)[1u];
phi_2169_ = (_e853 > -0.12f);
}
let _e856 = phi_2169_;
phi_7535_ = _e839;
if _e856 {
let _e857 = rbAir;
param_259 = (_e846 / (0.0035f + (0.01f * _e848)));
let _e861 = rbG_f((&param_259));
param_260 = 0.185f;
param_261 = 0.16f;
let _e863 = (*p_9)[1u];
param_262 = _e863;
let _e864 = rbS_f((&param_260), (&param_261), (&param_262));
param_263 = -0.12f;
param_264 = 0.05f;
let _e866 = (*p_9)[1u];
param_265 = _e866;
let _e867 = rbS_f((&param_263), (&param_264), (&param_265));
let _e869 = (*p_9)[1u];
let _e873 = (*p_9)[0u];
param_266 = (_e873 * 300f);
let _e875 = rbW_f((&param_266));
param_267 = (((_e869 * 90f) + (_e784 * 4f)) + (5f * _e875));
let _e878 = rbW_f((&param_267));
phi_7535_ = mix(_e839, ((_e857 * 1.15f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(((((0.8f * _e861) * _e864) * _e867) * (0.8f + (0.2f * _e878)))));
}
let _e885 = phi_7535_;
let _e888 = given.uOwn[7i];
phi_7534_ = _e885;
if (_e888 > 0f) {
phi_7536_ = _e885;
phi_7533_ = 0i;
loop {
let _e891 = phi_7536_;
let _e893 = phi_7533_;
local_41 = _e891;
if (_e893 < 5i) {
let _e895 = f32(_e893);
let _e897 = (0.95f - (0.13f * _e895));
let _e898 = (*p_9)[0u];
param_268 = (_e895 + 8f);
let _e901 = rbH_f((&param_268));
let _e904 = (((_e898 + 0.12f) - (0.11f * _e901)) / _e897);
let _e905 = (_e904 * 1.6129032f);
let _e906 = (*p_9)[1u];
let _e909 = (0.12f * _e895);
let _e917 = rbSag_f();
param_269 = (_e895 + 3f);
let _e920 = rbH_f((&param_269));
let _e926 = (((((_e906 - 0.02f) - ((0.085f * _e895) * (1f + _e909))) - select(0f, -0.2f, (_e893 == 2i))) / _e897) + (((_e917 * 0.9f) + (0.03f * _e920)) * (1f - (_e905 * _e905))));
let _e927 = (_e904 * 33.333336f);
phi_7620_ = 9f;
phi_7619_ = 0i;
loop {
let _e929 = phi_7620_;
let _e931 = phi_7619_;
local_24 = _e929;
if (_e931 < 3i) {
param_270 = (((_e904 * 17f) + (2.1f * f32(_e931))) + _e895);
let _e938 = rbW_f((&param_270));
local_40 = min(_e929, (abs((_e926 - (0.008f * _e938))) - 0.0075f));
continue;
} else {
break;
}
continuing {
let _e2336 = local_40;
phi_7620_ = _e2336;
phi_7619_ = (_e931 + 1i);
}
}
param_271 = (_e904 * 30f);
let _e947 = rbW_f((&param_271));
let _e953 = local_24;
param_272 = floor(_e927);
let _e958 = rbH_f((&param_272));
let _e972 = (_e904 * 166.66667f);
param_273 = floor(_e972);
let _e974 = rbH_f((&param_273));
param_274 = ((_e904 * 19f) + _e895);
let _e979 = rbW_f((&param_274));
let _e982 = ((0.02f + (0.07f * _e974)) * (0.4f + (0.6f * _e979)));
let _e988 = rbPx;
param_275 = ((abs((fract(_e972) - 0.5f)) * 0.006f) - 0.0009f);
param_276 = (_e988 * 1.5f);
let _e990 = rbIn_f((&param_275), (&param_276));
param_277 = _e982;
param_278 = (_e982 * 0.4f);
param_279 = -(_e926);
let _e996 = rbS_f((&param_277), (&param_278), (&param_279));
let _e998 = rbBark;
let _e1000 = rbMoss;
param_280 = -0.004f;
param_281 = 0.006f;
param_282 = _e926;
let _e1002 = rbS_f((&param_280), (&param_281), (&param_282));
let _e1005 = rbAir;
let _e1011 = rbFog;
param_283 = (min(min(_e953, (abs(((_e926 - 0.05f) - (0.003f * _e947))) - 0.0018f)), max(((abs((fract((_e927 + ((_e926 * 12f) * (_e958 - 0.5f)))) - 0.5f)) * 0.03f) - 0.0012f), (abs((_e926 - 0.025f)) - 0.025f))) * _e897);
let _e1019 = rbPx;
param_284 = _e1019;
let _e1020 = rbIn_f((&param_283), (&param_284));
param_285 = 1.1f;
param_286 = 0.9f;
param_287 = abs(_e905);
let _e1022 = rbS_f((&param_285), (&param_286), (&param_287));
local_39 = mix(_e891, mix(((_e998 * 0.7f) + ((_e1000 * 0.12f) * _e1002)), ((_e1005 * 0.45f) + (_e833 * 0.3f)), vec3((clamp((0.02f + _e909), 0f, 1f) * clamp((_e1011 + 0.1f), 0f, 1f)))), vec3((max(_e888, 0f) * max(_e1020, ((((0.45f * _e990) * step(_e926, 0f)) * _e996) * _e1022)))));
continue;
} else {
break;
}
continuing {
let _e2332 = local_39;
phi_7536_ = _e2332;
phi_7533_ = (_e893 + 1i);
}
}
let _e2341 = local_41;
phi_7534_ = _e2341;
}
let _e1030 = phi_7534_;
let _e1031 = rbGrain;
param_288 = -0.3f;
let _e1032 = rot_f((&param_288));
let _e1033 = (*p_9);
param_289 = ((_e1032 * _e1033) * vec2<f32>(70f, 130f));
let _e1036 = noise_f((&param_289));
let _e1037 = (*p_9)[1u];
let _e1039 = max((-0.185f - _e1037), 0f);
let _e1040 = rbAt;
let _e1042 = (0.1f + (0.3f * _e1040));
let _e1044 = given.uHits;
let _e1045 = (1f - _e1044);
let _e1046 = (*p_9)[1u];
phi_7548_ = _e1030;
if (_e1046 < -0.12f) {
let _e1048 = rbRip;
let _e1049 = (_e1048 - 0.5f);
let _e1050 = (*p_9)[0u];
let _e1057 = rbAir;
let _e1062 = rbLeaf;
let _e1064 = rbAir;
param_290 = 0.04f;
param_291 = 0.26f;
param_292 = (abs(((_e1050 - 0.14f) + ((_e1049 * 0.1f) * (0.4f + (_e1039 * 3f))))) - (0.25f * _e1039));
let _e1070 = rbS_f((&param_290), (&param_291), (&param_292));
let _e1073 = rbAir;
param_293 = 0.24f;
param_294 = 0.42f;
param_295 = _e1049;
let _e1075 = rbS_f((&param_293), (&param_294), (&param_295));
let _e1080 = (*p_9);
let _e1084 = length(((_e1080 - vec2<f32>(_e1042, -0.35f)) * vec2<f32>(1f, 2.7f)));
let _e1085 = rbHit;
param_296 = (((_e1084 - 0.015f) - (0.22f * _e1045)) * 45f);
let _e1090 = rbG_f((&param_296));
param_297 = (((_e1084 - 0.01f) - (0.13f * _e1045)) * 70f);
let _e1095 = rbG_f((&param_297));
param_298 = (_e1084 * 4.5f);
let _e1099 = rbG_f((&param_298));
let _e1106 = rbFog;
let _e1112 = (*p_9)[1u];
param_299 = 0.01f;
param_300 = -0.01f;
param_301 = ((_e1112 - -0.185f) - (0.01f * _e769));
let _e1116 = rbS_f((&param_299), (&param_300), (&param_301));
phi_7547_ = 0f;
phi_7546_ = 0f;
phi_7543_ = 0f;
phi_7542_ = 0i;
loop {
let _e1120 = phi_7547_;
let _e1122 = phi_7546_;
let _e1124 = phi_7543_;
let _e1126 = phi_7542_;
local_25 = _e1124;
local_26 = _e1124;
local_27 = _e1124;
local_28 = _e1124;
local_29 = _e1124;
local_30 = _e1122;
local_31 = _e1120;
local_32 = _e1120;
local_33 = _e1120;
if (_e1126 < 12i) {
let _e1128 = f32(_e1126);
param_302 = ((_e1128 * 1.7f) + 12f);
let _e1131 = rbH_f((&param_302));
param_303 = ((_e1128 * 3.1f) + 17f);
let _e1134 = rbH_f((&param_303));
let _e1135 = (_e1128 * 0.09090909f);
let _e1143 = (mix(0.024f, 0.145f, (((_e1135 * _e1135) * 0.6f) + (_e1128 * 0.03636364f))) * (0.6f + (0.7f * _e1131)));
let _e1144 = (*p_9);
let _e1163 = ((_e1144 - vec2<f32>((0.12f + ((1f - (2f * f32((_e1126 & 1i)))) * (0.03f + ((0.06f + (_e1128 * 0.045454547f)) * (0.2f + (1.3f * _e1134)))))), mix(-0.205f, -0.52f, _e1135))) / vec2<f32>((_e1143 * (1.4f + _e1134)), _e1143));
d_4 = _e1163;
let _e1165 = (_e1031 - 0.5f);
let _e1169 = rbPx;
param_304 = ((length(_e1163) + (0.3f * _e1165)) - 1f);
param_305 = (0.012f + (_e1169 / _e1143));
let _e1172 = rbIn_f((&param_304), (&param_305));
let _e1174 = d_4[1u];
let _e1176 = d_4[0u];
let _e1178 = d_4[0u];
param_306 = -0.32f;
param_307 = -0.26f;
param_308 = (_e1174 + ((0.15f * _e1176) * _e1178));
let _e1181 = rbS_f((&param_306), (&param_307), (&param_308));
let _e1182 = (_e1172 * _e1181);
phi_7627_ = _e1122;
phi_7624_ = _e1124;
if ((_e1182 > 0.5f) || (_e1182 > _e1120)) {
let _e1186 = d_4[1u];
phi_7627_ = _e1135;
phi_7624_ = clamp((((_e1186 * 1.1f) + 0.1f) + (0.6f * _e1165)), 0f, 1f);
}
let _e1193 = phi_7627_;
let _e1195 = phi_7624_;
local_42 = max(_e1120, _e1182);
local_43 = _e1193;
local_44 = _e1195;
continue;
} else {
break;
}
continuing {
let _e2344 = local_42;
phi_7547_ = _e2344;
let _e2347 = local_43;
phi_7546_ = _e2347;
let _e2350 = local_44;
phi_7543_ = _e2350;
phi_7542_ = (_e1126 + 1i);
}
}
let _e1198 = rbAir;
let _e1200 = local_25;
let _e1203 = local_26;
let _e1209 = local_27;
param_309 = 0.62f;
param_310 = 0.78f;
param_311 = (_e1209 + (0.2f * _e1036));
let _e1211 = rbS_f((&param_309), (&param_310), (&param_311));
let _e1216 = rbMoss;
let _e1218 = local_28;
let _e1225 = local_29;
param_312 = 0.5f;
param_313 = 0.9f;
param_314 = ((_e1225 + (0.4f * _e1036)) - 0.1f);
let _e1228 = rbS_f((&param_312), (&param_313), (&param_314));
let _e1233 = local_30;
let _e1234 = (1f - _e1233);
let _e1237 = rbFog;
let _e1243 = local_31;
let _e1245 = local_32;
let _e1247 = local_33;
phi_7548_ = mix(mix(_e1030, mix(((mix(((_e1057 * vec3<f32>(0.36f, 0.6f, 0.72f)) * (0.75f + (0.5f * _e769))), ((_e1062 * 0.35f) + (_e1064 * vec3<f32>(0.012f, 0.045f, 0.055f))), vec3(_e1070)) + (((_e1073 * 0.22f) * _e1075) + (_e806 * 0.4f))) + (_e1085 * ((_e1090 + (0.6f * _e1095)) + (0.45f * _e1099)))), _e833, vec3((0.75f * exp(((_e1039 * -12f) / _e1106))))), vec3(_e1116)), mix(mix((vec3<f32>(0.012f, 0.017f, 0.018f) + (_e1198 * ((((0.1f * _e1200) * _e1203) * (0.4f + _e1036)) + (0.22f * _e1211)))), ((_e1216 * _e1218) * (0.4f + (0.8f * _e1036))), vec3((_e1228 * 0.6f))), _e833, vec3((((_e1234 * _e1234) * 0.5f) * clamp(_e1237, 0f, 1f)))), vec3<f32>(_e1243, _e1245, _e1247));
}
let _e1251 = phi_7548_;
let _e1252 = rbFog;
let _e1255 = (*p_9)[1u];
param_315 = ((_e1255 + 0.17f) * 8f);
let _e1258 = rbG_f((&param_315));
let _e1263 = (*p_9)[0u];
let _e1265 = select(1f, -1f, (_e1263 < 0f));
let _e1266 = (*p_9)[0u];
let _e1269 = (*p_9)[0u];
let _e1272 = rbFog;
let _e1274 = (select(0.14f, 0.02f, (_e1269 < 0f)) * clamp(_e1272, 0f, 1f));
let _e1275 = (*p_9)[0u];
let _e1277 = (*p_9)[0u];
let _e1281 = (*p_9)[1u];
let _e1282 = (*p_9)[0u];
q_4 = (vec2<f32>((abs(_e1275) - select(0.62f, 0.6f, (_e1277 < 0f))), (_e1281 - select(0.05f, 0.115f, (_e1282 < 0f)))) / vec2(select(0.72f, 1f, (_e1266 < 0f))));
let _e1290 = q_4[0u];
param_316 = 0f;
param_317 = -0.6f;
let _e1293 = q_4[1u];
param_318 = _e1293;
let _e1294 = rbS_f((&param_316), (&param_317), (&param_318));
let _e1297 = q_4[1u];
let _e1303 = (_e1031 - 0.5f);
let _e1305 = ((((_e1290 - 0.02f) + (0.26f * _e1294)) + (0.05f * sin(((_e1297 * 11f) + _e1265)))) + (0.075f * _e1303));
let _e1308 = given.uOwn[6i];
let _e1310 = rbRock;
let _e1317 = rbAir;
param_319 = 0.05f;
param_320 = 0f;
param_321 = _e1305;
let _e1318 = rbS_f((&param_319), (&param_320), (&param_321));
param_322 = 0.05f;
param_323 = 0f;
param_324 = abs(_e1303);
let _e1323 = rbS_f((&param_322), (&param_323), (&param_324));
let _e1329 = rbMoss;
param_325 = 0.4f;
param_326 = 0.85f;
param_327 = ((_e1031 + (0.35f * _e1036)) - 0.15f);
let _e1334 = rbS_f((&param_325), (&param_326), (&param_327));
let _e1343 = max(-(_e888), 0f);
let _e1344 = (1f - _e1343);
param_328 = -0.004f;
param_329 = 0.004f;
param_330 = _e1305;
let _e1345 = rbS_f((&param_328), (&param_329), (&param_330));
let _e1347 = q_4[1u];
let _e1348 = q_4[0u];
param_331 = 0.03f;
param_332 = 0f;
param_333 = (_e1347 - (0.05f * sin((_e1348 * 9f))));
let _e1353 = rbS_f((&param_331), (&param_332), (&param_333));
rbCov = 0f;
rbId = 0f;
rbV = 0f;
rbTop = 0f;
param_334 = 0.22f;
param_335 = -0.5f;
let _e1357 = q_4[1u];
param_336 = _e1357;
let _e1358 = rbS_f((&param_334), (&param_335), (&param_336));
let _e1369 = rbOld;
phi_7550_ = 0i;
loop {
let _e1374 = phi_7550_;
let _e1375 = (_e1374 < 9i);
phi_3023_ = _e1375;
if _e1375 {
let _e1376 = q_4[0u];
phi_3023_ = (_e1376 > -0.3f);
}
let _e1379 = phi_3023_;
phi_3029_ = _e1379;
if _e1379 {
phi_3029_ = (_e888 > -1f);
}
let _e1382 = phi_3029_;
if _e1382 {
let _e1383 = f32(_e1374);
let _e1384 = (_e1383 * 2.3f);
param_337 = ((_e1384 + (_e1265 * 5f)) + 30f);
let _e1388 = rbH_f((&param_337));
let _e1391 = q_4[1u];
param_338 = ((_e1391 * 9f) + (_e1383 * 2f));
let _e1395 = rbW_f((&param_338));
let _e1403 = q_4[1u];
param_339 = ((_e1403 * (11f + (5f * _e1388))) + _e1384);
let _e1408 = rbW_f((&param_339));
let _e1412 = q_4[0u];
let _e1418 = q_4[1u];
param_340 = ((_e1418 * 17f) + (_e1383 * 4f));
let _e1422 = rbW_f((&param_340));
let _e1426 = q_4[1u];
param_341 = ((_e1426 * 5f) + (_e1383 * 1.9f));
let _e1430 = rbW_f((&param_341));
param_342 = ((mix(((0.12f + (0.021f * _e1383)) + (0.02f * _e1395)), (((-0.05f + (0.066f * _e1383)) + (0.06f * (_e1388 - 0.5f))) + (0.028f * _e1408)), ((((_e1358 * _e1358) * (3f - (2f * _e1358))) * 0.6f) + (0.4f * _e1358))) - _e1412) * 0.95f);
param_343 = ((((_e1344 * mix(0.026f, 0.007f, sqrt(_e1358))) * exp2((0.9f * _e1369))) * (0.6f + (0.8f * _e1388))) * (0.85f + (0.3f * _e1422)));
param_344 = ((1.5f * _e1430) + _e1388);
param_345 = ((_e1383 + 20f) + (10f * _e1265));
rbStrand_f((&param_342), (&param_343), (&param_344), (&param_345));
continue;
} else {
break;
}
continuing {
phi_7550_ = (_e1374 + 1i);
}
}
let _e1437 = (*p_9)[0u];
let _e1438 = (_e1437 * 1.6129032f);
let _e1439 = abs(_e1438);
let _e1440 = (*p_9)[0u];
param_346 = _e1440;
let _e1441 = rbDeck_f((&param_346));
let _e1442 = (*p_9)[1u];
let _e1443 = (_e1442 - _e1441);
let _e1444 = rbSag_f();
let _e1448 = ((((_e1444 * 2f) * _e1438) - 0.045f) * 1.6129032f);
param_347 = 0.66f;
param_348 = 1.12f;
param_349 = _e1439;
let _e1449 = rbS_f((&param_347), (&param_348), (&param_349));
rbFeet = vec3<f32>((0.13f + (0.2f * sin((_e784 * 0.021f)))), 0f, 0.056f);
let _e1456 = rbFeet[0u];
param_350 = _e1456;
let _e1457 = rbDeck_f((&param_350));
rbFeet[1u] = (_e1457 + 0.013f);
let _e1460 = (_e1437 * 0.8064516f);
let _e1461 = (0.5f + _e1460);
param_351 = vec2<f32>(_e1461, 0.3f);
let _e1463 = piece_f((&param_351));
param_352 = vec2<f32>(_e1461, 0.72f);
let _e1465 = piece_f((&param_352));
let _e1467 = ((_e1463 + _e1465) * 0.8f);
mp_1 = _e1467;
let _e1469 = mp_1[3u];
let _e1470 = clamp(_e1469, 0f, 1f);
let _e1471 = (*p_9)[0u];
param_353 = ((abs((_e1471 - _e1042)) - (0.3f * _e1045)) * 13f);
let _e1477 = rbG_f((&param_353));
let _e1480 = rbOld;
let _e1483 = ((1f + (0.1f * _e1470)) * exp2((1.2f * _e1480)));
let _e1486 = rbFog;
let _e1488 = (mix(0.02f, 0.08f, clamp(_e1461, 0f, 1f)) * clamp(_e1486, 0f, 1f));
param_354 = 1.28f;
param_355 = 1.14f;
param_356 = _e1439;
let _e1489 = rbS_f((&param_354), (&param_355), (&param_356));
let _e1492 = (_e1489 * step(0f, (1.28f - _e1439)));
let _e1493 = _e1467.xyz;
let _e1496 = given.uEnergy;
let _e1500 = mp_1[3u];
let _e1504 = rbHit;
let _e1506 = ((((_e1493 * _e1493) * (0.2f + (0.9f * _e1496))) / vec3((0.35f + _e1500))) + (_e1504 * _e1477));
let _e1511 = ((0.115f + ((_e1437 * 0.1451613f) * _e1438)) + (0.6f * _e1343));
phi_7551_ = 0i;
loop {
let _e1513 = phi_7551_;
let _e1516 = ((_e1513 < 4i) && (_e1439 < 1.2f));
phi_3290_ = _e1516;
if _e1516 {
phi_3290_ = (abs((_e1443 - _e1511)) < (0.03f + (0.06f * _e1449)));
}
let _e1523 = phi_3290_;
if _e1523 {
let _e1524 = f32(_e1513);
let _e1526 = (*p_9)[0u];
let _e1529 = (*p_9)[0u];
param_357 = ((_e1529 * 9f) + (_e1524 * 2f));
let _e1533 = rbW_f((&param_357));
let _e1534 = (((_e1524 * 1.57f) + (_e1526 * 31f)) + _e1533);
param_358 = _e1534;
let _e1539 = rbW_f((&param_358));
param_359 = (_e1524 + 1f);
let _e1548 = rbH_f((&param_359));
let _e1552 = (*p_9)[0u];
param_360 = ((_e1552 * 23f) + (_e1524 * 5f));
let _e1556 = rbW_f((&param_360));
param_361 = (_e1534 + 1.57f);
let _e1563 = rbW_f((&param_361));
param_362 = (((_e1443 - _e1511) - ((0.0055f * (1f + (3f * _e1449))) * _e1539)) - ((((_e1524 - 1.5f) * 0.03f) * _e1449) * _e1449));
param_363 = ((((0.0026f * (0.7f + (0.5f * _e1548))) * (1f + (0.4f * _e1556))) * _e1483) * _e1492);
param_364 = (10f + _e1563);
param_365 = (_e1524 + 40f);
rbStrand_f((&param_362), (&param_363), (&param_364), (&param_365));
continue;
} else {
break;
}
continuing {
phi_7551_ = (_e1513 + 1i);
}
}
let _e1567 = (*p_9)[0u];
let _e1568 = (_e1567 * 43.47826f);
param_366 = (floor(_e1568) + 99f);
let _e1571 = rbH_f((&param_366));
let _e1576 = rbOld;
let _e1580 = ((_e1511 - _e1443) / ((0.02f + ((0.14f * _e1571) * _e1571)) * (0.8f + (0.4f * _e1576))));
let _e1586 = (*p_9)[1u];
param_367 = ((abs((((fract(_e1568) - 0.5f) - (0.5f * (_e1571 - 0.5f))) - (0.1f * sin((40f * (_e1586 + _e1571)))))) * 0.023f) - 0.0009f);
let _e1597 = rbPx;
param_368 = _e1597;
let _e1598 = rbIn_f((&param_367), (&param_368));
param_369 = 1f;
param_370 = 0.5f;
param_371 = _e1580;
let _e1601 = rbS_f((&param_369), (&param_370), (&param_371));
let _e1603 = step(_e1439, 1f);
let _e1606 = rbBark;
let _e1608 = rbFog;
let _e1615 = rbCov;
rbCov = 0f;
phi_7562_ = 0i;
loop {
let _e1617 = phi_7562_;
let _e1619 = (_e1439 < 1.28f);
let _e1620 = ((_e1617 < 7i) && _e1619);
phi_3464_ = _e1620;
local_34 = _e1619;
if _e1620 {
phi_3464_ = (abs(_e1443) < (0.05f + (0.16f * _e1449)));
}
let _e1626 = phi_3464_;
if _e1626 {
let _e1627 = f32(_e1617);
param_372 = (_e1627 + 1.3f);
let _e1629 = rbH_f((&param_372));
let _e1630 = (*p_9)[0u];
let _e1633 = ((_e1630 * 6f) + (_e1627 * 1.7f));
let _e1635 = (*p_9)[0u];
param_373 = _e1633;
let _e1638 = rbW_f((&param_373));
let _e1640 = (((_e1627 * 0.898f) + (_e1635 * 15f)) + (1.1f * _e1638));
let _e1641 = (*p_9)[0u];
param_374 = ((_e1641 * 8f) + _e1627);
let _e1644 = rbW_f((&param_374));
let _e1653 = (((0.0135f * (1f + (0.35f * _e1644))) * (1f + (2.4f * _e1449))) * (0.75f + (0.25f * _e1483)));
param_375 = (_e1640 + 1.5708f);
let _e1655 = rbW_f((&param_375));
let _e1659 = (*p_9)[0u];
param_376 = ((_e1659 * 29f) + (_e1627 * 2.6f));
let _e1663 = rbW_f((&param_376));
let _e1666 = (*p_9)[0u];
param_377 = ((_e1666 * 67f) + (_e1627 * 4.1f));
let _e1670 = rbW_f((&param_377));
param_378 = (_e1633 + 1.5708f);
let _e1683 = rbW_f((&param_378));
let _e1687 = (_e1448 + ((_e1653 * _e1655) * (15f + (6.6f * _e1683))));
param_379 = _e1640;
let _e1688 = rbW_f((&param_379));
param_380 = (((_e1443 - (_e1653 * _e1688)) - ((((_e1627 - 3f) * 0.045f) * _e1449) * _e1449)) / sqrt((1f + (_e1687 * _e1687))));
param_381 = ((((((0.0078f * (0.6f + (0.75f * _e1629))) * ((1.05f + (0.2f * _e1663)) + (0.15f * _e1670))) * _e1483) * mix(1f, 0.75f, _e1449)) * (1.1f - (_e1437 * 0.4032258f))) * _e1492);
param_382 = (20f + _e1655);
param_383 = _e1627;
rbStrand_f((&param_380), (&param_381), (&param_382), (&param_383));
continue;
} else {
break;
}
continuing {
phi_7562_ = (_e1617 + 1i);
}
}
phi_7563_ = 0i;
loop {
let _e1703 = phi_7563_;
let _e1706 = local_34;
if ((_e1703 < 2i) && _e1706) {
let _e1708 = f32(_e1703);
let _e1710 = (*p_9)[0u];
let _e1713 = (*p_9)[0u];
param_384 = (_e1713 * 11f);
let _e1715 = rbW_f((&param_384));
let _e1716 = (((_e1708 * 3.14f) + (_e1710 * 48f)) + _e1715);
let _e1718 = (*p_9)[0u];
param_385 = (_e1718 * 21f);
let _e1720 = rbW_f((&param_385));
param_386 = _e1716;
let _e1725 = rbW_f((&param_386));
let _e1736 = (*p_9)[0u];
param_387 = ((_e1736 * 29f) + (_e1708 * 3f));
let _e1740 = rbW_f((&param_387));
param_388 = (_e1716 + 1.57f);
let _e1747 = rbW_f((&param_388));
param_389 = ((((((_e1443 - 0.043f) - (0.004f * _e1720)) - (0.02f * _e1449)) - (0.0035f * _e1725)) - (((_e1708 * 0.06f) * _e1449) * _e1449)) / sqrt((1f + (_e1448 * _e1448))));
param_390 = (((0.0027f * (1f + (0.35f * _e1740))) * _e1483) * _e1492);
param_391 = (21.4f + _e1747);
param_392 = (8f + _e1708);
rbStrand_f((&param_389), (&param_390), (&param_391), (&param_392));
continue;
} else {
break;
}
continuing {
phi_7563_ = (_e1703 + 1i);
}
}
let _e1752 = clamp((_e1443 * 22.222221f), 0f, 1f);
let _e1753 = (*p_9)[0u];
phi_7564_ = -1i;
loop {
let _e1757 = phi_7564_;
if ((((_e1757 < 2i) && (_e1443 > -0.005f)) && (_e1443 < 0.05f)) && (_e1439 < 1.02f)) {
let _e1766 = (floor((_e1753 * 37.037037f)) + f32(_e1757));
param_393 = (_e1766 + 105f);
let _e1768 = rbH_f((&param_393));
let _e1769 = (*p_9)[0u];
param_394 = (_e1766 + 177f);
let _e1775 = rbH_f((&param_394));
param_395 = ((_e1752 * 5f) + _e1766);
let _e1782 = rbW_f((&param_395));
param_396 = (_e1769 - (((((_e1766 + 0.5f) + (0.5f * (_e1768 - 0.5f))) + (((_e1775 - 0.5f) * 1.7f) * _e1752)) + (0.25f * _e1782)) * 0.027f));
param_397 = ((0.0014f * (0.6f + _e1768)) * _e1483);
param_398 = 21.1f;
param_399 = (12f + (_e1768 * 7f));
rbStrand_f((&param_396), (&param_397), (&param_398), (&param_399));
continue;
} else {
break;
}
continuing {
phi_7564_ = (_e1757 + 1i);
}
}
let _e1793 = rbCov;
rbSee = (1f - _e1793);
let _e1795 = rbCov;
rbCov = max(_e1795, _e1615);
let _e1797 = rbTop;
let _e1798 = (_e1797 < 8f);
phi_3798_ = _e1798;
if _e1798 {
let _e1799 = rbId;
phi_3798_ = (abs((_e1799 - 24.5f)) < 15f);
}
let _e1804 = phi_3798_;
let _e1805 = rbId;
let _e1806 = (_e1805 > 39.5f);
if _e1804 {
let _e1807 = q_4[1u];
phi_7566_ = _e1807;
} else {
let _e1808 = (*p_9)[0u];
phi_7566_ = _e1808;
}
let _e1810 = phi_7566_;
if _e1804 {
phi_7567_ = 0.04f;
} else {
phi_7567_ = select(0.06f, -0.1f, _e1806);
}
let _e1816 = phi_7567_;
param_400 = _e1810;
param_401 = select(_e1506, vec3<f32>(0f, 0f, 0f), vec3(_e1804));
param_402 = select(_e1470, 0.2f, _e1804);
param_403 = _e1816;
let _e1817 = rbSkin_f((&param_400), (&param_401), (&param_402), (&param_403));
if _e1804 {
phi_7583_ = _e1274;
} else {
if _e1806 {
let _e1818 = rbFog;
phi_7582_ = (_e1488 + (0.25f * clamp(_e1818, 0f, 1f)));
} else {
phi_7582_ = _e1488;
}
let _e1823 = phi_7582_;
phi_7583_ = _e1823;
}
let _e1825 = phi_7583_;
let _e1828 = rbCov;
let _e1829 = (*p_9)[1u];
param_404 = -0.62f;
param_405 = -0.5f;
param_406 = (_e1829 * 1.2f);
let _e1831 = rbS_f((&param_404), (&param_405), (&param_406));
let _e1835 = -(_e1443);
let _e1839 = clamp(floor(((_e1460 + 0.5f) * 16f)), 0f, 15f);
let _e1843 = given.uBands[i32(_e1839)];
param_407 = (_e1839 + 4f);
let _e1845 = rbH_f((&param_407));
phi_7593_ = 0f;
phi_7584_ = 0i;
loop {
let _e1847 = phi_7593_;
let _e1849 = phi_7584_;
local_47 = _e1847;
let _e1855 = (_e1439 < 1f);
local_35 = _e1855;
if ((((_e1849 < 2i) && (_e1835 > 0f)) && (_e1835 < 0.2f)) && _e1855) {
let _e1858 = select(0.0083f, 0.0052f, (_e1849 == 0i));
let _e1859 = (*p_9)[0u];
let _e1862 = f32(_e1849);
let _e1866 = ((_e1859 / _e1858) + (0.35f * sin(((_e1443 * -60f) + _e1862))));
param_408 = vec2<f32>(floor(_e1866), _e1862);
let _e1869 = hash21_f((&param_408));
let _e1873 = (*p_9)[0u];
let _e1875 = (*p_9)[0u];
param_409 = (_e1875 * 23f);
let _e1877 = rbW_f((&param_409));
param_410 = ((_e1873 * 61f) + (2f * _e1877));
let _e1880 = rbW_f((&param_410));
let _e1884 = rbOld;
let _e1888 = (0.012f + (((0.02f + ((0.08f * _e1869) * _e1869)) * (0.5f + (0.5f * _e1880))) * exp2((1.1f * _e1884))));
param_411 = ((abs((fract(_e1866) - 0.5f)) * _e1858) - 0.0007f);
let _e1894 = rbPx;
param_412 = _e1894;
let _e1895 = rbIn_f((&param_411), (&param_412));
param_413 = _e1888;
param_414 = (_e1888 * 0.6f);
param_415 = _e1835;
let _e1897 = rbS_f((&param_413), (&param_414), (&param_415));
local_45 = max(_e1847, ((_e1895 * _e1897) * 0.75f));
continue;
} else {
break;
}
continuing {
let _e2381 = local_45;
phi_7593_ = _e2381;
phi_7584_ = (_e1849 + 1i);
}
}
let _e1907 = rbOld;
let _e1910 = (((0.055f + (0.1f * _e1845)) * (1f + (0.1f * _e1843))) * exp2((1.1f * _e1907)));
let _e1917 = (((((_e1839 + 0.5f) + (0.35f * (_e1845 - 0.5f))) * 0.125f) - 1f) * 0.62f);
let _e1918 = (_e1835 / _e1910);
param_416 = ((_e1917 - _e1042) * 14f);
let _e1932 = rbG_f((&param_416));
phi_7594_ = 0f;
let _e2388 = local_47;
phi_7592_ = _e2388;
phi_7585_ = 0i;
loop {
let _e1934 = phi_7594_;
let _e1936 = phi_7592_;
let _e1938 = phi_7585_;
local_36 = _e1936;
local_37 = _e1934;
let _e1945 = local_35;
if ((((_e1938 < 7i) && (_e1918 > 0f)) && (_e1918 < 1.1f)) && _e1945) {
let _e1947 = f32(_e1938);
param_417 = (((_e1947 * 5f) + _e1839) + 1f);
let _e1951 = rbH_f((&param_417));
let _e1963 = (_e1947 * 2f);
let _e1967 = (((_e1917 + (((_e1947 - 3f) * 0.0032f) * (1f - (0.45f * _e1918)))) + (((((0.0025f + (0.012f * _e1843)) * sin(((_e784 * (0.7f + (0.4f * _e1845))) + (_e1839 * 2.1f)))) * _e1918) * _e1918) * (0.7f + (0.6f * _e1951)))) + (0.0022f * sin(((_e1443 * -45f) + _e1963))));
let _e1968 = (0.5f * _e1951);
let _e1969 = (0.5f + _e1968);
let _e1970 = (*p_9)[0u];
param_418 = (abs((_e1970 - _e1967)) - (0.0011f * (1.2f - _e1918)));
let _e1976 = rbPx;
param_419 = _e1976;
let _e1977 = rbIn_f((&param_418), (&param_419));
param_420 = _e1969;
param_421 = (_e1968 + 0.35f);
param_422 = _e1918;
let _e1979 = rbS_f((&param_420), (&param_421), (&param_422));
let _e1982 = (*p_9)[0u];
param_423 = (length(vec2<f32>((_e1982 - _e1967), ((_e1835 - (_e1969 * _e1910)) * 0.75f))) - 0.0017f);
let _e1990 = rbPx;
param_424 = _e1990;
let _e1991 = rbIn_f((&param_423), (&param_424));
let _e1995 = given.uKeys;
param_425 = 0.3f;
param_426 = 1f;
param_427 = sin((((_e784 * 1.7f) + _e1963) + (_e1839 * 3f)));
let _e2002 = rbS_f((&param_425), (&param_426), (&param_427));
local_46 = (_e1934 + (_e1991 * ((0.35f + (0.5f * _e1843)) + ((4f * _e1995) * _e2002))));
local_48 = max(_e1936, (_e1977 * _e1979));
continue;
} else {
break;
}
continuing {
let _e2385 = local_46;
phi_7594_ = _e2385;
let _e2390 = local_48;
phi_7592_ = _e2390;
phi_7585_ = (_e1938 + 1i);
}
}
let _e2008 = rbBark;
let _e2014 = rbHit;
param_428 = 1f;
param_429 = 0.94f;
param_430 = _e1439;
let _e2021 = rbS_f((&param_428), (&param_429), (&param_430));
let _e2023 = local_36;
let _e2027 = rbAir;
let _e2029 = local_37;
param_431 = 1f;
param_432 = 0.94f;
param_433 = _e1439;
let _e2031 = rbS_f((&param_431), (&param_432), (&param_433));
let _e2043 = fract(((_e784 * (0.09f + (0.05f * _e1845))) + (_e1845 * 7f)));
let _e2047 = ((_e1441 - 0.1f) - ((0.9f * _e2043) * _e2043));
let _e2048 = rbAir;
let _e2050 = given.uTexture;
let _e2054 = (*p_9)[0u];
param_434 = (abs(((_e2054 - _e1917) - 0.003f)) - 0.0009f);
let _e2059 = rbPx;
param_435 = _e2059;
let _e2060 = rbIn_f((&param_434), (&param_435));
let _e2062 = (*p_9)[1u];
param_436 = 0.012f;
param_437 = 0f;
param_438 = abs((_e2062 - _e2047));
let _e2065 = rbS_f((&param_436), (&param_437), (&param_438));
param_439 = -0.45f;
param_440 = -0.3f;
param_441 = _e2047;
let _e2068 = rbS_f((&param_439), (&param_440), (&param_441));
param_442 = _e1042;
let _e2071 = rbDeck_f((&param_442));
let _e2075 = rbHit;
let _e2079 = (*p_9)[0u];
param_443 = (abs((_e2079 - _e1042)) - 0.0022f);
param_444 = 0.0015f;
let _e2083 = rbIn_f((&param_443), (&param_444));
let _e2085 = (*p_9)[1u];
param_445 = 0.02f;
param_446 = 0f;
param_447 = abs((_e2085 - mix((_e2071 - 0.1f), -0.35f, (_e1045 * _e1045))));
let _e2088 = rbS_f((&param_445), (&param_446), (&param_447));
let _e2093 = ((((mix(mix(mix(mix(mix(_e1251, _e833, vec3(clamp((((_e1252 * 0.5f) * _e769) * _e1258), 0f, 1f))), mix(((((vec3<f32>(0.008f, 0.012f, 0.011f) + ((_e1310 * max(_e1308, 0f)) * vec3<f32>(0.12f, 0.045f, 0.02f))) * ((0.4f + _e1031) + _e1036)) + (_e1317 * (((0.09f * _e1318) * (0.2f + _e1036)) + ((0.05f * _e1323) * _e1036)))) + (((_e1329 * 0.35f) * _e1334) * (0.2f + (_e1036 * _e1036)))), _e833, vec3(_e1274)), vec3(((_e1344 * _e1345) * _e1353))), mix((_e1606 * 0.5f), _e833, vec3((0.35f * clamp(_e1608, 0f, 1f)))), vec3(((((_e1598 * step(0f, _e1580)) * _e1601) * _e1603) * 0.6f))), mix(_e1817, _e833, vec3(_e1825)), vec3((_e1828 * _e1831))), mix((((_e2008 * (0.5f + (1.2f * _e1470))) + (_e1506 * 0.6f)) + ((_e2014 * _e1932) * 0.8f)), _e833, vec3((_e1488 + 0.06f))), vec3((_e2023 * _e2021))) + (((_e2027 * _e2029) * _e2031) * (1f + ((4f * _e1044) * _e1932)))) + (((((_e2048 * (0.25f + (0.6f * _e2050))) * _e2060) * _e2065) * _e1603) * _e2068)) + ((((_e2075 + vec3((0.6f * _e1044))) * _e2083) * _e2088) * 1.5f)) + (_e806 * 0.35f));
rbSky = _e833;
phi_7602_ = _e2093;
if (_e888 < 0f) {
param_448 = 0.62f;
param_449 = 1.2f;
param_450 = _e1439;
let _e2095 = rbS_f((&param_448), (&param_449), (&param_450));
let _e2097 = (*p_9)[1u];
param_451 = -0.5f;
param_452 = 0.1f;
param_453 = (_e2097 + 0.2f);
let _e2099 = rbS_f((&param_451), (&param_452), (&param_453));
phi_7602_ = mix(_e2093, _e833, vec3(((_e1343 * _e2095) * _e2099)));
}
let _e2104 = phi_7602_;
phi_7601_ = _e2104;
if (_e1308 < 0f) {
phi_7604_ = _e2104;
phi_7596_ = 0i;
loop {
let _e2107 = phi_7604_;
let _e2109 = phi_7596_;
local_50 = _e2107;
let _e2110 = (_e2109 < 3i);
phi_4367_ = _e2110;
if _e2110 {
let _e2111 = (*p_9)[1u];
phi_4367_ = (_e2111 < 0f);
}
let _e2114 = phi_4367_;
if _e2114 {
let _e2115 = f32(_e2109);
let _e2117 = (5f - (1.2f * _e2115));
let _e2120 = ((_e784 * 0.004f) * (1f + _e2115));
let _e2121 = (*p_9)[0u];
param_454 = vec2<f32>((((_e2121 * _e2117) + _e2120) + (9f * _e2115)), _e2115);
let _e2127 = noise_f((&param_454));
let _e2128 = (*p_9)[0u];
let _e2132 = (*p_9)[1u];
param_455 = vec2<f32>((((_e2128 * _e2117) * 2.7f) - _e2120), ((_e2132 * 9f) + (_e2115 * 5f)));
let _e2137 = noise_f((&param_455));
let _e2138 = (*p_9);
param_456 = ((_e2138 * vec2<f32>(27f, 40f)) + vec2(_e2115));
let _e2142 = noise_f((&param_456));
let _e2154 = (*p_9)[1u];
let _e2155 = (((((-0.16f - (0.1f * _e2115)) + (0.1f * (_e2127 - 0.4f))) + (0.045f * (_e2137 - 0.5f))) + (0.012f * (_e2142 - 0.5f))) - _e2154);
let _e2156 = rbAir;
let _e2158 = rbSun;
let _e2163 = rbAir;
let _e2165 = rbAir;
param_457 = -0.01f;
param_458 = 0.14f;
param_459 = (_e2155 + (0.05f * (_e2137 - _e2142)));
let _e2172 = rbS_f((&param_457), (&param_458), (&param_459));
let _e2175 = rbHit;
let _e2177 = (*p_9);
param_460 = (length(((_e2177 - vec2<f32>(_e1042, -0.28f)) * vec2<f32>(1f, 2f))) * 5.5f);
let _e2183 = rbG_f((&param_460));
param_461 = -0.012f;
param_462 = (0.03f + (0.02f * _e2115));
param_463 = _e2155;
let _e2190 = rbS_f((&param_461), (&param_462), (&param_463));
local_49 = mix(_e2107, (mix(((_e2156 * 1.02f) + (_e2158 * (0.06f + (0.25f * _e768)))), ((_e2163 * 0.62f) + ((_e2165 * 0.1f) * _e769)), vec3(_e2172)) + ((_e2175 * 0.7f) * _e2183)), vec3(((max(-(_e1308), 0f) * _e2190) * select(0.85f, 0.95f, (_e2109 == 0i)))));
continue;
} else {
break;
}
continuing {
let _e2398 = local_49;
phi_7604_ = _e2398;
phi_7596_ = (_e2109 + 1i);
}
}
let _e2403 = local_50;
phi_7601_ = _e2403;
}
let _e2199 = phi_7601_;
w_1 = (vec2<f32>(min(((0.5f * _e749) / _e753), 0.89f), 0.5f) - _e756);
let _e2204 = w_1[1u];
w_1[1u] = (_e2204 + (0.7f * _e1343));
phi_7600_ = _e2199;
phi_7597_ = 0i;
loop {
let _e2207 = phi_7600_;
let _e2209 = phi_7597_;
local_38 = _e2207;
let _e2210 = (_e2209 < 7i);
phi_4537_ = _e2210;
if _e2210 {
let _e2212 = w_1[0u];
phi_4537_ = (_e2212 < 0.6f);
}
let _e2215 = phi_4537_;
phi_4544_ = _e2215;
if _e2215 {
let _e2216 = w_1[1u];
phi_4544_ = (_e2216 < 0.38f);
}
let _e2219 = phi_4544_;
if _e2219 {
let _e2220 = f32(_e2209);
param_464 = (_e2220 + 5f);
let _e2222 = rbH_f((&param_464));
param_465 = (_e2220 + 41f);
let _e2224 = rbH_f((&param_465));
let _e2225 = mix(0.14f, 0.31f, _e2222);
param_466 = ((-2.5f + (1.25f * _e2224)) + (0.02f * sin(((_e784 * (0.31f + (0.2f * _e2222))) + (_e2220 * 2f)))));
let _e2236 = rot_f((&param_466));
let _e2237 = w_1;
d_5 = (_e2236 * (-(_e2237) - vec2<f32>(((0.05f - (0.085f * _e2220)) - (0.02f * _e2222)), (0.06f - (0.1f * fract((_e2220 * 0.618f)))))));
let _e2251 = d_5[0u];
let _e2253 = d_5[0u];
let _e2259 = d_5[1u];
d_5[1u] = (_e2259 + ((((0.3f * _e2251) * _e2253) * (_e2224 - 0.5f)) / _e2225));
let _e2261 = d_5[0u];
let _e2263 = clamp((_e2261 / _e2225), 0f, 1f);
let _e2264 = d_5[1u];
let _e2265 = abs(_e2264);
let _e2272 = abs((fract(((_e2263 - ((_e2265 / _e2225) * 0.75f)) * 9f)) - 0.5f));
let _e2273 = d_5[0u];
let _e2274 = (_e2273 < 0f);
phi_4647_ = _e2274;
if !(_e2274) {
let _e2276 = d_5[0u];
phi_4647_ = (_e2276 > (1.1f * _e2225));
}
let _e2280 = phi_4647_;
if _e2280 {
phi_7607_ = -0.01f;
} else {
let _e2286 = d_5[0u];
param_467 = 1.15f;
param_468 = 0.9f;
param_469 = (_e2286 / _e2225);
let _e2288 = rbS_f((&param_467), (&param_468), (&param_469));
phi_7607_ = (_e2225 * (((0.6f * sqrt(_e2263)) * pow((1f - _e2263), 0.85f)) + (0.012f * _e2288)));
}
let _e2293 = phi_7607_;
let _e2294 = rbLeaf;
let _e2298 = d_5[1u];
param_470 = 0f;
param_471 = 0.3f;
param_472 = _e2272;
let _e2303 = rbS_f((&param_470), (&param_471), (&param_472));
param_473 = (_e2265 - (0.0035f * (1.1f - _e2263)));
param_474 = 0.003f;
let _e2309 = rbIn_f((&param_473), (&param_474));
param_475 = 0.08f;
param_476 = 0f;
param_477 = _e2272;
let _e2312 = rbS_f((&param_475), (&param_476), (&param_477));
param_478 = (_e2265 - _e2293);
param_479 = 0.004f;
let _e2320 = rbIn_f((&param_478), (&param_479));
local_51 = mix(_e2207, (((_e2294 * ((0.16f + ((0.9f * _e2222) * _e2224)) + (0.28f * step(0f, _e2298)))) * (((0.45f + (0.4f * _e2303)) + (0.5f * _e2309)) + (0.3f * _e2312))) * (1f + (1.2f * _e780))), vec3(_e2320));
continue;
} else {
break;
}
continuing {
let _e2406 = local_51;
phi_7600_ = _e2406;
phi_7597_ = (_e2209 + 1i);
}
}
let _e2325 = local_38;
return _e2325;
}
fn rbWorld_f() {
var param_480: i32;
var param_481: i32;
let _e508 = given.uOwn[0i];
let _e512 = given.uOwn[1i];
let _e514 = max(-(_e512), 0f);
let _e515 = max(_e512, 0f);
rbNight = max(-(_e508), 0f);
let _e520 = given.uOwn[2i];
rbOld = _e520;
let _e523 = given.uOwn[4i];
let _e527 = given.uDrone;
let _e531 = given.uSpace;
rbFog = (exp2((1.4f * _e523)) * ((0.8f + (0.35f * _e527)) + (0.12f * _e531)));
let _e535 = vec3(max(_e508, 0f));
let _e537 = rbNight;
rbAir = mix(mix(vec3<f32>(0.86f, 1.12f, 1.03f), vec3<f32>(1.5f, 0.92f, 0.46f), _e535), vec3<f32>(0.07f, 0.13f, 0.22f), vec3(_e537));
let _e540 = rbAir;
let _e541 = rbNight;
let _e548 = vec3(_e515);
rbAir = (mix(_e540, (vec3<f32>(0.98f, 1.02f, 1.1f) * (1f - (0.8f * _e541))), vec3((0.5f * _e514))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.16f, 0.9f, 0.88f), _e548));
let _e552 = rbNight;
rbSun = mix(mix(vec3<f32>(1.9f, 1.75f, 1.2f), vec3<f32>(2.6f, 1.35f, 0.45f), _e535), vec3<f32>(0.45f, 0.65f, 1f), vec3(_e552));
let _e556 = rbNight;
let _e558 = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.35f, 0.95f, 0.5f), _e535), vec3<f32>(0.16f, 0.22f, 0.36f), vec3(_e556));
param_480 = 1i;
let _e559 = rbKc_f((&param_480));
rbLeaf = (mix(mix(vec3<f32>(0.08f, 0.27f, 0.045f), vec3<f32>(0.34f, 0.085f, 0.07f), _e548), vec3<f32>(0.5f, 0.56f, 0.62f), vec3((0.75f * _e514))) * _e558);
if (_e512 > 0f) {
let _e568 = rbLeaf;
rbLeaf = (_e568 * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(0.9f, 0.2f, 0.1f) * _e515)));
}
rbRock = (_e558 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.9f, 1f, 1.15f), vec3((0.7f * _e514))));
let _e579 = given.uPad;
let _e586 = rbLeaf;
rbLeaf = (_e586 * (mix(vec3<f32>(1f, 1f, 1f), (_e559 / vec3((0.15f + dot(_e559, vec3<f32>(0.333f, 0.333f, 0.333f))))), vec3((0.25f * _e579))) * (0.8f + (0.75f * _e579))));
let _e590 = rbNight;
rbBark = mix((vec3<f32>(0.085f, 0.066f, 0.048f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.3f, 0.9f, 0.6f), _e535)), vec3<f32>(0.03f, 0.035f, 0.05f), vec3(_e590));
let _e599 = rbNight;
rbMoss = (mix(mix(vec3<f32>(0.13f, 0.23f, 0.03f), vec3<f32>(0.34f, 0.09f, 0.06f), vec3((0.8f * _e515))), vec3<f32>(0.75f, 0.82f, 0.9f), vec3((0.9f * _e514))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.28f, 0.45f), vec3(_e599)));
let _e604 = given.uLoop;
rbAt = -(cos((6.2831855f * _e604)));
param_481 = 4i;
let _e608 = rbKc_f((&param_481));
let _e611 = given.uHits;
rbHit = ((_e608 + vec3<f32>(0.4f, 0.4f, 0.4f)) * _e611);
return;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_482: vec2<f32>;
var param_483: vec2<f32>;
var at: vec2<f32>;
var param_484: vec2<f32>;
var param_485: f32;
var param_486: vec2<f32>;
var param_487: vec2<f32>;
var param_488: vec2<f32>;
var param_489: vec2<f32>;
var one: vec4<f32>;
var param_490: vec2<f32>;
var param_491: f32;
var param_492: i32;
var param_493: vec2<f32>;
var param_494: vec3<f32>;
var phi_7767_: vec2<f32>;
var phi_7769_: vec3<f32>;
let _e522 = given.uRes[1u];
rbPx = (0.75f / _e522);
rbWorld_f();
let _e525 = (*p_10)[0u];
let _e528 = given.uTime;
let _e532 = (*p_10)[1u];
param_482 = vec2<f32>(((_e525 * 2.1f) - (_e528 * 0.012f)), ((_e532 * 4f) + (0.3f * sin((_e528 * 0.03f)))));
let _e539 = noise_f((&param_482));
let _e541 = (*p_10)[0u];
let _e545 = (*p_10)[1u];
param_483 = vec2<f32>(((_e541 * 5f) + (_e528 * 0.02f)), (_e545 * 9f));
let _e548 = noise_f((&param_483));
rbMist = ((0.6f * _e539) + (0.4f * _e548));
let _e552 = given.uVar;
let _e553 = (_e552 < 0.5f);
if _e553 {
let _e554 = (*p_10);
param_484 = _e554;
let _e555 = rbStand_f((&param_484));
phi_7767_ = _e555;
} else {
let _e556 = (*p_10);
phi_7767_ = _e556;
}
let _e558 = phi_7767_;
at = _e558;
if _e553 {
param_485 = 0.5f;
let _e559 = rot_f((&param_485));
param_486 = (((_e559 * _e558) * vec2<f32>(19f, 30f)) + vec2<f32>(4f, 4f));
let _e563 = noise_f((&param_486));
rbGrain = _e563;
}
let _e565 = at[0u];
let _e569 = at[1u];
param_487 = vec2<f32>((_e565 * 13f), ((log(max((select(0f, -0.155f, _e553) - _e569), 0.03f)) * select(18f, 22f, _e553)) + (40f * sin((_e528 * 0.00275f)))));
let _e580 = noise_f((&param_487));
rbRip = _e580;
if _e553 {
let _e581 = (*p_10);
param_488 = _e581;
let _e582 = rbAcross_f((&param_488));
phi_7769_ = _e582;
} else {
let _e583 = (*p_10);
param_489 = _e583;
let _e584 = rbOver_f((&param_489));
phi_7769_ = _e584;
}
let _e586 = phi_7769_;
let _e587 = rbFeet;
let _e591 = rbFeet[2u];
let _e593 = ((_e558 - _e587.xy) / vec2(_e591));
one = vec4<f32>(0f, 0f, 0f, 0f);
let _e594 = dot(_e593, _e593);
if (_e594 < 3f) {
let _e596 = rbPx;
let _e597 = rbFeet[2u];
param_490 = _e593;
param_491 = (_e596 / _e597);
let _e599 = rbWalker_f((&param_490), (&param_491));
one = _e599;
}
let _e600 = one;
let _e602 = rbSky;
let _e607 = one[3u];
let _e608 = rbSee;
param_492 = 3i;
let _e612 = rbKc_f((&param_492));
let _e613 = rbSun;
let _e617 = given.uPhrase;
let _e620 = given.uMic;
let _e630 = (*p_10);
param_493 = _e630;
let _e631 = rbRain_f((&param_493));
let _e634 = (*p_10);
let _e635 = (*p_10);
param_494 = ((mix(_e586, mix(_e600.xyz, _e602, vec3((0.12f * _e552))), vec3((_e607 * _e608))) + (((((((_e612 + _e613) * 0.16f) * _e617) + (vec3<f32>(0.5f, 0.3f, 0.1f) * _e620)) * exp((_e594 * -0.3f))) * (1f - (0.4f * _e552))) + _e631)) * (1f - (0.3f * dot(_e634, _e635))));
let _e640 = screenOf_f((&param_494));
return _e640;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_495: f32;
var phi_7770_: f32;
let _e508 = given.uStand[0u];
param_495 = _e508;
let _e509 = rot_f((&param_495));
let _e510 = (*p_11);
(*p_11) = (_e509 * _e510);
let _e514 = given.uBend[0u];
if (_e514 > 1.5f) {
let _e516 = (6.2831855f / _e514);
let _e517 = (*p_11);
let _e518 = length(_e517);
if (_e518 > 0.00001f) {
let _e521 = (*p_11)[1u];
let _e523 = (*p_11)[0u];
phi_7770_ = atan2(_e521, _e523);
} else {
phi_7770_ = 0f;
}
let _e526 = phi_7770_;
let _e533 = abs(((_e526 - (floor((_e526 / _e516)) * _e516)) - (3.1415927f / _e514)));
(*p_11) = (vec2<f32>(cos(_e533), sin(_e533)) * _e518);
}
let _e540 = given.uBend[1u];
let _e542 = (*p_11);
let _e543 = (*p_11);
let _e548 = (*p_11);
(*p_11) = (_e548 * max(0.2f, (1f + ((0.55f * _e540) * dot(_e542, _e543)))));
let _e552 = given.uBend[2u];
let _e555 = (*p_11)[1u];
let _e558 = given.uTime;
let _e562 = (*p_11)[1u];
let _e570 = (*p_11)[0u];
let _e575 = (*p_11)[0u];
let _e584 = (*p_11);
(*p_11) = (_e584 + (vec2<f32>((sin(((_e555 * 9f) + (_e558 * 0.53f))) + (0.6f * sin(((_e562 * 21f) - (_e558 * 0.71f))))), (sin(((_e570 * 8f) - (_e558 * 0.47f))) + (0.6f * sin(((_e575 * 19f) + (_e558 * 0.67f)))))) * (0.02f * _e552)));
let _e586 = (*p_11);
let _e589 = given.uStand[3u];
let _e593 = given.uStand;
return ((_e586 / vec2(_e589)) + _e593.yz);
}
fn main_1() {
var param_496: vec2<f32>;
var param_497: vec2<f32>;
var param_498: vec3<f32>;
var param_499: vec2<f32>;
var param_500: vec3<f32>;
var param_501: f32;
var param_502: vec3<f32>;
var param_503: vec2<f32>;
var phi_7493_: vec2<f32>;
var phi_7494_: vec3<f32>;
let _e513 = gl_FragCoord_1[0u];
let _e516 = given.uRes[1u];
let _e518 = gl_FragCoord_1[1u];
let _e520 = gl_FragCoord_1;
let _e525 = vec4<f32>(_e513, (_e516 - _e518), _e520.z, _e520.w).xy;
let _e527 = given.uRes;
let _e531 = ((_e525 - (_e527 * 0.5f)) / vec2(_e516));
let _e533 = given.uSize;
let _e536 = (_e531 / vec2((0.5f + _e533)));
let _e538 = given.uWorld;
let _e539 = (_e538 > 0.5f);
phi_7493_ = _e536;
if _e539 {
param_496 = _e536;
let _e540 = worldStand_f((&param_496));
phi_7493_ = _e540;
}
let _e542 = phi_7493_;
param_497 = _e542;
let _e543 = render_f((&param_497));
let _e544 = max(_e543, vec3<f32>(0f, 0f, 0f));
phi_7494_ = _e544;
if _e539 {
param_498 = _e544;
param_499 = _e531;
let _e545 = worldColour_f((&param_498), (&param_499));
phi_7494_ = _e545;
}
let _e547 = phi_7494_;
param_500 = _e547;
let _e549 = given.uHue;
param_501 = _e549;
let _e550 = hueShift_f((&param_500), (&param_501));
param_502 = _e550;
let _e551 = grade_f((&param_502));
let _e553 = given.uTime;
param_503 = (_e525 + vec2((fract(_e553) * 91.7f)));
let _e558 = hash21_f((&param_503));
let _e563 = clamp((_e551 + vec3(((_e558 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e563.x, _e563.y, _e563.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
