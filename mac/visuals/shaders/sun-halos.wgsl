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
var<private> shRich: f32;
var<private> shHz: f32;
var<private> shAt: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e488 = (*p);
(*p) = fract((_e488 * vec2<f32>(105.354f, 406.228f)));
let _e491 = (*p);
let _e492 = (*p);
let _e495 = (*p);
(*p) = (_e495 + vec2(dot(_e491, (_e492 + vec2<f32>(47.04f, 47.04f)))));
let _e499 = (*p)[0u];
let _e501 = (*p)[1u];
return fract((_e499 * _e501));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e488 = (*c);
let _e496 = (*c)[2u];
let _e500 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e488.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e500)) * _e496);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e490 = (*c_1);
let _e495 = (*c_1);
let _e501 = (*c_1)[2u];
let _e503 = (*c_1)[1u];
let _e506 = mix(vec4<f32>(_e490.z, _e490.y, -1f, 0.6666667f), vec4<f32>(_e495.y, _e495.z, 0f, -0.33333334f), vec4(step(_e501, _e503)));
q = _e506;
let _e509 = (*c_1)[0u];
let _e514 = (*c_1)[0u];
let _e519 = q[0u];
let _e520 = (*c_1)[0u];
r = mix(vec4<f32>(_e506.x, _e506.y, _e506.w, _e509), vec4<f32>(_e514, _e506.y, _e506.z, _e506.x), vec4(step(_e519, _e520)));
let _e525 = r[0u];
let _e527 = r[3u];
let _e529 = r[1u];
let _e531 = (_e525 - min(_e527, _e529));
let _e533 = r[2u];
let _e534 = r[3u];
let _e535 = r[1u];
let _e542 = r[0u];
let _e545 = r[0u];
return vec3<f32>(abs((_e533 + ((_e534 - _e535) / ((6f * _e531) + 0.000001f)))), (_e531 / (_e542 + 0.000001f)), _e545);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6686_: bool;
let _e492 = given.uCalm;
let _e493 = (_e492 <= 0f);
phi_6686_ = _e493;
if _e493 {
let _e495 = given.uPull;
phi_6686_ = (_e495 <= 0f);
}
let _e498 = phi_6686_;
if _e498 {
let _e499 = (*c_2);
return _e499;
}
let _e500 = (*c_2);
param = _e500;
let _e501 = gradeToHsv_f((&param));
h = _e501;
let _e503 = given.uArcMid;
let _e505 = given.uArcWide;
let _e507 = h[0u];
let _e515 = h[1u];
let _e518 = h[2u];
param_1 = vec3<f32>(fract((_e503 + (_e505 * sin((6.2831855f * (_e507 - 0.32f)))))), (_e515 * 0.9f), _e518);
let _e520 = gradeToRgb_f((&param_1));
let _e521 = (*c_2);
let _e523 = given.uPull;
(*c_2) = mix(_e521, _e520, vec3(_e523));
let _e526 = (*c_2);
let _e528 = (*c_2);
(*c_2) = mix(_e528, vec3(dot(_e526, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e492));
let _e532 = min(_e492, 0.5f);
let _e533 = (*c_2);
return ((_e533 * (1f - (0.2f * _e532))) + vec3((0.024f * _e532)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e489 = (*turn);
let _e490 = (_e489 * 6.2831855f);
let _e491 = cos(_e490);
let _e492 = (*c_3);
let _e494 = (*c_3);
let _e499 = (*c_3);
return (((_e492 * _e491) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e494) * sin(_e490))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e499)) * (1f - _e491)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e488 = (*c_4);
return dot(_e488, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7015_: f32;
var phi_7016_: vec3<f32>;
var phi_7017_: f32;
let _e492 = (*c_5);
let _e496 = given.uTouch[0u];
(*c_5) = (min(_e492, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e496)));
let _e500 = (*c_5);
let _e503 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e500, vec3((1f + (select(1.1f, 0.7f, (_e503 < 0f)) * _e503)))), vec3<f32>(0f, 0f, 0f));
let _e511 = (*c_5);
param_2 = _e511;
let _e512 = worldLight_f((&param_2));
let _e515 = given.uTouch[3u];
phi_7015_ = _e512;
if (_e515 > 0f) {
let _e517 = (*c_5);
(*c_5) = max((_e517 + vec3((_e515 * (1f - (2f * min(_e512, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e525 = (*c_5);
param_3 = _e525;
let _e526 = worldLight_f((&param_3));
phi_7015_ = _e526;
}
let _e528 = phi_7015_;
let _e530 = given.uToned;
if (_e530 > 0f) {
let _e532 = clamp(_e528, 0f, 1f);
if (_e532 < 0.5f) {
let _e536 = given.uTones[0i];
let _e539 = given.uTones[1i];
phi_7016_ = mix(_e536, _e539, vec3(smoothstep(0f, 0.5f, _e532)));
} else {
let _e545 = given.uTones[1i];
let _e548 = given.uTones[2i];
phi_7016_ = mix(_e545, _e548, vec3(smoothstep(0.5f, 1f, _e532)));
}
let _e553 = phi_7016_;
let _e554 = (*c_5);
(*c_5) = mix(_e554, _e553, vec3(_e530));
}
let _e557 = (*c_5);
param_4 = _e557;
let _e558 = worldLight_f((&param_4));
let _e560 = (*c_5);
let _e563 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e558), _e560, vec3((1f + (select(1.2f, 1f, (_e563 < 0f)) * _e563)))), vec3<f32>(0f, 0f, 0f));
let _e573 = given.uMist[3u];
if (_e573 > 0f) {
let _e576 = (*p_1)[1u];
let _e578 = clamp((0.5f + _e576), 0f, 1f);
let _e580 = given.uMistFrom;
if (_e580 < 0f) {
phi_7017_ = mix(1f, (1f - _e578), -(_e580));
} else {
phi_7017_ = mix(1f, _e578, _e580);
}
let _e587 = phi_7017_;
let _e588 = (*c_5);
let _e590 = given.uMist;
(*c_5) = mix(_e588, _e590.xyz, vec3(clamp((_e573 * mix(1f, (1.4f * _e587), abs(_e580))), 0f, 1f)));
}
let _e599 = (*c_5);
let _e601 = given.uEdge;
let _e602 = (*p_1);
return (_e599 * (1f - (_e601 * smoothstep(0.3f, 1.05f, length((_e602 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e488 = (*light);
(*light) = max(_e488, vec3<f32>(0f, 0f, 0f));
let _e490 = (*light);
let _e491 = (*light);
let _e495 = (*light);
(*light) = ((_e490 * (vec3<f32>(1f, 1f, 1f) + (_e491 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e495));
let _e498 = (*light);
return pow(_e498, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e493 = (*p_2);
let _e494 = floor(_e493);
let _e495 = (*p_2);
let _e496 = fract(_e495);
f = ((_e496 * _e496) * (vec2<f32>(3f, 3f) - (_e496 * 2f)));
param_5 = _e494;
let _e501 = hash21_f((&param_5));
param_6 = (_e494 + vec2<f32>(1f, 0f));
let _e503 = hash21_f((&param_6));
let _e505 = f[0u];
param_7 = (_e494 + vec2<f32>(0f, 1f));
let _e508 = hash21_f((&param_7));
param_8 = (_e494 + vec2<f32>(1f, 1f));
let _e510 = hash21_f((&param_8));
let _e511 = f[0u];
let _e514 = f[1u];
return mix(mix(_e501, _e503, _e505), mix(_e508, _e510, _e511), _e514);
}
fn shS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e490 = (*x);
let _e491 = (*a);
let _e493 = (*b);
let _e494 = (*a);
(*x) = clamp(((_e490 - _e491) / (_e493 - _e494)), 0f, 1f);
let _e498 = (*x);
let _e499 = (*x);
let _e501 = (*x);
return ((_e498 * _e499) * (3f - (2f * _e501)));
}
fn shDrawn_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var d: vec2<f32>;
var param_9: vec3<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_6872_: f32;
var phi_6873_: f32;
var phi_6871_: f32;
let _e502 = (*p_3);
let _e503 = shAt;
let _e504 = (_e502 - _e503);
d = _e504;
let _e507 = given.uRes[1u];
let _e509 = length(_e504);
let _e511 = given.uVar;
let _e514 = (*c_6);
param_9 = _e514;
let _e515 = screenOf_f((&param_9));
param_10 = mix(0.46f, 0.06f, _e511);
param_11 = mix(0.97f, 0.75f, _e511);
param_12 = dot(_e515, vec3<f32>(0.299f, 0.587f, 0.114f));
let _e517 = shS_f((&param_10), (&param_11), (&param_12));
let _e518 = (*c_6);
let _e522 = given.uHits;
let _e525 = (_e509 - (0.6f * (1f - _e522)));
let _e533 = min((_e517 + ((0.5f * _e522) * exp(((_e525 * -13f) * (_e525 * 13f))))), 1f);
let _e536 = given.uOwn[7i];
if (_e536 > 0f) {
let _e538 = shHz;
let _e540 = (*p_3)[1u];
let _e542 = max((_e538 - _e540), 0f);
let _e543 = (*p_3)[1u];
let _e544 = shHz;
if (_e543 < _e544) {
phi_6872_ = (20f / (_e542 + 0.12f));
} else {
phi_6872_ = 76f;
}
let _e549 = phi_6872_;
let _e550 = (*p_3)[1u];
let _e551 = shHz;
if (_e550 < _e551) {
phi_6873_ = (20f * log((_e542 + 0.12f)));
} else {
phi_6873_ = (_e509 * 76f);
}
let _e558 = phi_6873_;
let _e559 = (*p_3);
param_13 = (_e559 * 7f);
let _e561 = noise_f((&param_13));
let _e563 = (*p_3);
param_14 = (_e563 * 45f);
let _e565 = noise_f((&param_14));
let _e574 = ((2.4f * _e549) * (1f / _e507));
let _e576 = (0.05f + (0.98f * _e533));
param_15 = (_e576 + _e574);
param_16 = (_e576 - _e574);
param_17 = (abs((fract((_e558 + ((_e561 * 0.7f) + (_e565 * 0.12f)))) - 0.5f)) * 2f);
let _e580 = shS_f((&param_15), (&param_16), (&param_17));
let _e584 = (*c_6);
let _e587 = min((_e584 / vec3(max(dot(_e518, vec3<f32>(0.299f, 0.587f, 0.114f)), 0.01f))), vec3<f32>(1.8f, 1.8f, 1.8f));
let _e588 = (*c_6);
(*c_6) = mix(_e588, mix((_e587 * 0.035f), (mix(vec3<f32>(1f, 0.97f, 0.9f), _e587, vec3<f32>(0.5f, 0.5f, 0.5f)) * 1.45f), vec3(mix(clamp(_e576, 0f, 1f), _e580, clamp((1.6f - _e574), 0f, 1f)))), vec3(_e536));
} else {
let _e596 = (_e509 * 46f);
let _e597 = floor(_e596);
if (_e597 < 0.5f) {
phi_6871_ = 3f;
} else {
phi_6871_ = floor((6.2831855f * (_e597 + 0.5f)));
}
let _e603 = phi_6871_;
let _e605 = d[1u];
let _e607 = d[0u];
let _e615 = (_e597 - (floor((_e597 / 2f)) * 2f));
let _e619 = given.uTime;
let _e635 = (0.05f + (0.5f * sqrt(_e533)));
let _e636 = (46f / _e507);
param_18 = (_e635 + _e636);
param_19 = (_e635 - _e636);
param_20 = length(vec2<f32>(((((fract(((((atan2(_e605, (_e607 + 0.000001f)) * 0.15915494f) * _e603) + (0.5f * _e615)) + ((_e619 * 0.05f) * (_e615 - 0.5f)))) - 0.5f) * 6.2831855f) * (_e597 + 0.5f)) / _e603), (fract(_e596) - 0.5f)));
let _e640 = shS_f((&param_18), (&param_19), (&param_20));
let _e641 = (*c_6);
let _e642 = (*c_6);
let _e644 = (*c_6);
(*c_6) = mix(_e641, mix((_e642 * 0.05f), (_e644 * 1.35f), vec3(_e640)), vec3(-(_e536)));
}
let _e651 = (*c_6);
return _e651;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e490 = (*p_4);
param_21 = _e490;
let _e491 = hash21_f((&param_21));
let _e492 = (*p_4);
param_22 = ((_e492 + vec2(_e491)) + vec2<f32>(17.3f, 17.3f));
let _e496 = hash21_f((&param_22));
return vec2<f32>(_e491, _e496);
}
fn shFlakes_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var h_1: vec2<f32>;
var param_23: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var phi_6870_: f32;
var phi_6869_: i32;
var local: f32;
var local_1: f32;
phi_6870_ = 0f;
phi_6869_ = 0i;
loop {
let _e494 = phi_6870_;
let _e496 = phi_6869_;
local = _e494;
if (_e496 < 4i) {
let _e498 = f32(_e496);
let _e502 = (*p_5);
let _e505 = given.uTime;
let _e517 = ((_e502 * (26f / (1f + (0.95f * _e498)))) + vec2<f32>(((0.5f * sin(((_e505 * 0.13f) + (_e498 * 2f)))) + (3.7f * _e498)), (_e505 * (0.55f + (0.1f * _e498)))));
let _e518 = floor(_e517);
param_23 = (_e518 + vec2((13f * _e498)));
let _e522 = hash22_f((&param_23));
h_1 = _e522;
let _e524 = h_1[0u];
let _e526 = h_1[0u];
let _e530 = ((0.07f + ((0.17f * _e524) * _e526)) + (0.03f * _e498));
param_24 = _e530;
param_25 = (_e530 * 0.35f);
param_26 = length((((_e517 - _e518) - vec2<f32>(0.3f, 0.3f)) - (_e522 * 0.4f)));
let _e537 = shS_f((&param_24), (&param_25), (&param_26));
let _e539 = h_1[1u];
local_1 = (_e494 + ((_e537 * step(0.3f, _e539)) * (0.95f - (0.2f * _e498))));
continue;
} else {
break;
}
continuing {
let _e551 = local_1;
phi_6870_ = _e551;
phi_6869_ = (_e496 + 1i);
}
}
let _e548 = local;
return _e548;
}
fn shDunes_f(far: ptr<function, vec3<f32>>, e: ptr<function, vec2<f32>>, sand: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_6861_: vec3<f32>;
var phi_6860_: i32;
var phi_6863_: vec3<f32>;
var local_2: vec3<f32>;
let _e502 = (*far);
let _e503 = shHz;
phi_6861_ = _e502;
phi_6860_ = 0i;
loop {
let _e506 = phi_6861_;
let _e508 = phi_6860_;
local_2 = _e506;
if (_e508 < 5i) {
let _e510 = f32(_e508);
let _e511 = (_e510 + 0.15f);
let _e512 = (_e511 * 0.21739131f);
let _e513 = shHz;
let _e522 = (*e)[0u];
let _e525 = ((_e522 * (5.2f - (0.75f * _e510))) + (_e510 * 5.7f));
let _e526 = (_e525 * 0.42f);
param_27 = vec2<f32>(_e526, _e510);
let _e528 = noise_f((&param_27));
let _e531 = abs(((2f * _e528) - 1f));
let _e533 = (_e511 * 0.02173913f);
let _e539 = (*e)[1u];
let _e540 = ((((_e513 - ((((_e503 + 0.62f) * _e512) * _e512) * 0.8f)) + 0.004f) + ((0.012f + _e533) * (0.5f - _e531))) - _e539);
let _e541 = (*px);
if (_e540 < -(_e541)) {
phi_6863_ = _e506;
continue;
}
param_28 = vec2<f32>((_e540 * 14f), _e510);
let _e546 = noise_f((&param_28));
let _e550 = (_e526 + (_e540 * (1.3f + (0.5f * _e546))));
param_29 = vec2<f32>((_e550 - 0.03f), _e510);
let _e553 = noise_f((&param_29));
param_30 = vec2<f32>((_e550 + 0.03f), _e510);
let _e559 = noise_f((&param_30));
let _e565 = shAt[0u];
let _e566 = (*e)[0u];
param_31 = 0f;
param_32 = (0.09f + _e533);
param_33 = _e540;
let _e573 = shS_f((&param_31), (&param_32), (&param_33));
param_34 = vec2<f32>((_e525 * 1.4f), (_e540 * 9f));
let _e580 = noise_f((&param_34));
let _e586 = (*sand);
let _e597 = (*sand);
let _e603 = shAt[0u];
let _e604 = (*e)[0u];
let _e606 = abs((_e603 - _e604));
let _e612 = (*far);
let _e619 = (*px);
param_35 = -(_e619);
let _e621 = (*px);
param_36 = _e621;
param_37 = _e540;
let _e622 = shS_f((&param_35), (&param_36), (&param_37));
phi_6863_ = mix(_e506, mix(_e612, ((_e586 * ((0.36f + (0.75f * clamp(((0.42f - (((abs(((2f * _e553) - 1f)) - abs(((2f * _e559) - 1f))) * 3.6f) * clamp(((_e565 - _e566) * 5f), -1f, 1f))) - (0.35f * _e573)), 0f, 1f))) + ((0.05f * sin((((_e540 * (150f - (_e511 * 17.391304f))) + (5f * _e580)) + (_e525 * 2f)))) * _e512))) + (((_e597 * 0.35f) * exp((_e540 * -40f))) * exp((_e606 * -2f)))), vec3((0.45f + (0.55f * clamp((_e511 * 0.43478262f), 0f, 1f))))), vec3(_e622));
continue;
} else {
break;
}
continuing {
let _e626 = phi_6863_;
phi_6861_ = _e626;
phi_6860_ = (_e508 + 1i);
}
}
let _e629 = local_2;
return _e629;
}
fn shDust_f(p_6: ptr<function, vec2<f32>>, g: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_38: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
let _e495 = (*p_6);
let _e496 = (*g);
let _e497 = (_e495 * _e496);
let _e498 = floor(_e497);
let _e499 = (*seed);
param_38 = (_e498 + vec2(_e499));
let _e502 = hash22_f((&param_38));
h_2 = _e502;
let _e505 = given.uTime;
let _e514 = (*g);
let _e517 = given.uRes[1u];
let _e523 = h_2[0u];
let _e525 = (0.05f + (0.04f * _e523));
let _e527 = max(_e525, (0.75f * (_e514 / _e517)));
let _e529 = h_2[1u];
let _e533 = h_2[0u];
let _e538 = max(sin(((_e505 * (0.5f + (0.9f * _e529))) + (_e533 * 18.849556f))), 0f);
let _e539 = (_e538 * _e538);
let _e541 = h_2[1u];
param_39 = _e527;
param_40 = (_e527 * 0.25f);
param_41 = length(((_e497 - _e498) - (vec2<f32>(0.5f, 0.5f) + (sin(((_e502 * 6.2831855f) + ((vec2<f32>(0.1f, 0.1f) + (_e502.yx * 0.16f)) * _e505))) * 0.26f))));
let _e551 = shS_f((&param_39), (&param_40), (&param_41));
return ((((((vec3<f32>(0.72f, 0.72f, 0.72f) + (cos(((vec3((_e541 * 1.7f)) + vec3<f32>(0f, 0.33f, 0.67f)) * 6.2831855f)) * 0.28f)) * (_e539 * _e539)) * _e551) * 1.3f) * _e525) / vec3(_e527));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e488 = (*n);
return fract((sin((_e488 * 127.1f)) * 43758.547f));
}
fn shCrag_f(x_1: ptr<function, f32>) -> f32 {
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e493 = (*x_1);
param_42 = vec2<f32>((_e493 * 1.6f), 4f);
let _e496 = noise_f((&param_42));
let _e498 = (*x_1);
(*x_1) = (_e498 + (0.28f * _e496));
let _e500 = (*x_1);
param_43 = vec2<f32>(_e500, 1.5f);
let _e502 = noise_f((&param_43));
let _e507 = (*x_1);
param_44 = vec2<f32>((_e507 * 2.7f), 8.5f);
let _e510 = noise_f((&param_44));
let _e514 = (1f - abs(((2f * _e510) - 1f)));
let _e515 = (*x_1);
param_45 = vec2<f32>((_e515 * 7.1f), 3f);
let _e518 = noise_f((&param_45));
let _e530 = (*x_1);
param_46 = vec2<f32>((_e530 * 23f), 5f);
let _e533 = noise_f((&param_46));
return (((((1f - abs(((2f * _e502) - 1f))) * (0.36f + (0.34f * _e514))) + (0.22f * _e514)) + (0.12f * (1f - abs(((2f * _e518) - 1f))))) + (0.05f * _e533));
}
fn shPeaks_f(c_7: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, air: ptr<function, vec3<f32>>, lit: ptr<function, vec3<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var phi_6858_: i32;
phi_6858_ = 0i;
loop {
let _e506 = phi_6858_;
if (_e506 < 2i) {
let _e508 = f32(_e506);
let _e512 = (*p_7)[0u];
let _e516 = (((_e512 * (2.3f + (1.5f * _e508))) + 3.2f) + (9f * _e508));
let _e519 = given.uOwn[2i];
let _e522 = (_e519 * (0.3f - (0.17f * _e508)));
let _e524 = (*p_7)[1u];
let _e525 = shHz;
if (_e524 > (_e525 + (_e522 * 1.06f))) {
continue;
}
param_47 = _e516;
let _e529 = shCrag_f((&param_47));
let _e530 = shHz;
let _e533 = (*p_7)[1u];
let _e534 = ((_e530 + (_e522 * _e529)) - _e533);
param_48 = ((_e516 + 0.05f) + (_e534 * 0.5f));
let _e538 = shCrag_f((&param_48));
let _e541 = shAt[0u];
let _e542 = (*p_7)[0u];
param_49 = vec2<f32>(((_e516 * 11f) + (_e534 * 30f)), (_e534 * 14f));
let _e552 = noise_f((&param_49));
param_50 = vec2<f32>(((_e516 * 34f) - (_e534 * 60f)), (_e534 * 46f));
let _e558 = noise_f((&param_50));
param_51 = 0.25f;
param_52 = 0.8f;
param_53 = (((0.5f - (((_e538 - _e529) * clamp(((_e541 - _e542) * 7f), -1f, 1f)) * 2.6f)) + (0.5f * (_e552 - 0.5f))) + (0.35f * (_e558 - 0.5f)));
let _e567 = shS_f((&param_51), (&param_52), (&param_53));
let _e568 = (*p_7)[1u];
let _e569 = shHz;
param_54 = -0.05f;
param_55 = 0.16f;
param_56 = (_e568 - _e569);
let _e571 = shS_f((&param_54), (&param_55), (&param_56));
let _e572 = (*air);
let _e576 = (*air);
let _e578 = (*lit);
let _e584 = (*air);
let _e587 = (*p_7)[1u];
let _e588 = shHz;
let _e590 = max((_e587 - _e588), 0f);
let _e598 = (*c_7);
let _e599 = (*px_1);
param_57 = -(_e599);
let _e601 = (*px_1);
param_58 = _e601;
param_59 = _e534;
let _e602 = shS_f((&param_57), (&param_58), (&param_59));
(*c_7) = mix(_e598, mix(((_e572 * (0.16f + (0.18f * _e558))) + ((((_e576 * 0.7f) + _e578) * _e567) * mix(0.3f, 1f, _e571))), _e584, vec3(((0.42f - (0.22f * _e508)) + (0.5f * exp((_e590 * -26f)))))), vec3(_e602));
continue;
} else {
break;
}
continuing {
phi_6858_ = (_e506 + 1i);
}
}
let _e606 = (*c_7);
return _e606;
}
fn shDisc_f(c_8: ptr<function, vec3<f32>>, d_1: ptr<function, vec2<f32>>, big: ptr<function, f32>, px_2: ptr<function, f32>, skin: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
let _e501 = (*d_1);
let _e502 = length(_e501);
let _e503 = (*big);
let _e504 = (_e502 / _e503);
let _e508 = sqrt(max((1f - (_e504 * _e504)), 0f));
let _e509 = (*d_1);
let _e510 = (*big);
let _e515 = ((_e509 / vec2(_e510)) * (1.6f - (0.5f * _e508)));
param_60 = ((_e515 * 2.3f) + vec2<f32>(11f, 11f));
let _e518 = noise_f((&param_60));
param_61 = (((_e515 * 6.5f) + vec2((2f * _e518))) + vec2<f32>(4f, 4f));
let _e524 = noise_f((&param_61));
param_62 = ((_e515 * 19f) + vec2((3f * _e524)));
let _e529 = noise_f((&param_62));
let _e530 = (*skin);
param_63 = 0.25f;
param_64 = 0.7f;
param_65 = ((0.55f * _e518) + (0.45f * _e524));
let _e537 = shS_f((&param_63), (&param_64), (&param_65));
let _e544 = (*c_8);
let _e547 = given.uOwn[5i];
let _e550 = (*px_2);
let _e552 = (*px_2);
let _e555 = (*big);
param_66 = (_e550 * 1.5f);
param_67 = (_e552 * -1.5f);
param_68 = (_e502 - _e555);
let _e557 = shS_f((&param_66), (&param_67), (&param_68));
return mix(_e544, ((_e530 * (0.34f + (0.8f * _e508))) * ((0.62f + (0.55f * _e537)) + (0.25f * (_e529 - 0.5f)))), vec3((clamp((_e547 * 1.4f), 0f, 1f) * _e557)));
}
fn shInk_f(paper: ptr<function, vec3<f32>>, light_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e489 = (*light_1);
(*light_1) = min(_e489, vec3<f32>(2f, 2f, 2f));
let _e492 = (*light_1)[0u];
let _e494 = (*light_1)[1u];
let _e496 = (*light_1)[2u];
let _e499 = (*paper);
let _e501 = (*light_1);
return (_e499 * exp(((vec3((1.25f * max(_e492, max(_e494, _e496)))) - _e501) * -2.3f)));
}
fn shPaper_f() -> vec3<f32> {
return vec3<f32>(1.85f, 1.81f, 1.72f);
}
fn shIce_f(s: ptr<function, f32>, w: ptr<function, f32>, l: ptr<function, f32>) -> vec3<f32> {
let _e490 = (*s);
let _e491 = (*w);
let _e494 = (vec3(_e490) - (vec3<f32>(0f, 1f, 2.1f) * _e491));
let _e495 = (*w);
let _e498 = (*w);
let _e505 = (*l);
return (smoothstep(vec3((_e495 * -1.1f)), vec3((_e498 * 1.1f)), _e494) * exp((-(max(_e494, vec3<f32>(0f, 0f, 0f))) / vec3(_e505))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_363_: bool;
var phi_370_: bool;
var phi_377_: bool;
let _e489 = (*uv)[0u];
let _e490 = (_e489 < 0f);
phi_363_ = _e490;
if !(_e490) {
let _e492 = (*uv)[0u];
phi_363_ = (_e492 > 1f);
}
let _e495 = phi_363_;
phi_370_ = _e495;
if !(_e495) {
let _e498 = (*uv)[1u];
phi_370_ = (_e498 < 0f);
}
let _e501 = phi_370_;
phi_377_ = _e501;
if !(_e501) {
let _e504 = (*uv)[1u];
phi_377_ = (_e504 > 1f);
}
let _e507 = phi_377_;
if _e507 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e508 = (*uv);
let _e509 = textureSample(uMapT, uMapS, _e508);
return _e509;
}
fn shTint_f(k: ptr<function, i32>, rich: ptr<function, f32>) -> vec3<f32> {
let _e489 = (*k);
let _e492 = given.uKind[_e489];
let _e493 = (*k);
let _e496 = given.uKind[_e493];
let _e497 = (_e492 * _e496);
let _e503 = (*rich);
let _e504 = shRich;
return mix(vec3<f32>(1f, 1f, 1f), min((_e497 / vec3(max(dot(_e497, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.04f))), vec3<f32>(2.2f, 2.2f, 2.2f)), vec3((_e503 + _e504)));
}
fn shCorona_f(x_2: ptr<function, f32>, rings: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e489 = (*x_2);
let _e491 = (vec3(_e489) * vec3<f32>(0.85470086f, 1f, 1.1627907f));
let _e494 = cos((min(_e491, vec3<f32>(1.22f, 1.22f, 1.22f)) * 1.2876f));
let _e495 = (_e491 - vec3<f32>(1.22f, 1.22f, 1.22f));
let _e499 = exp((-(max(_e495, vec3<f32>(0f, 0f, 0f))) * 1.05f));
(*rings) = ((step(vec3<f32>(1.22f, 1.22f, 1.22f), _e491) * (vec3<f32>(0.5f, 0.5f, 0.5f) - ((cos((_e495 * 6.2831855f)) * 0.5f) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e499 * 0.65f))))) * _e499);
return (_e494 * _e494);
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e488 = (*x_3);
let _e490 = (clamp(_e488, 0f, 1f) * 15f);
let _e492 = i32(floor(_e490));
let _e495 = given.uBands[_e492];
let _e500 = given.uBands[min((_e492 + 1i), 15i)];
return mix(_e495, _e500, fract(_e490));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e488 = (*a_1);
let _e489 = cos(_e488);
let _e490 = (*a_1);
let _e491 = sin(_e490);
return mat2x2<f32>(vec2<f32>(_e489, -(_e491)), vec2<f32>(_e491, _e489));
}
fn shMirror_f(p_8: ptr<function, vec2<f32>>, hz: ptr<function, f32>) -> vec2<f32> {
var param_69: vec2<f32>;
var param_70: vec2<f32>;
let _e491 = (*hz);
let _e493 = (*p_8)[1u];
let _e494 = (_e491 - _e493);
let _e495 = (_e494 + 0.012f);
let _e496 = (0.06f / _e495);
let _e498 = (*p_8)[0u];
let _e503 = given.uTime;
param_69 = vec2<f32>(((_e498 * _e496) * 9f), ((2.04f / _e495) + (_e503 * 0.06f)));
let _e507 = noise_f((&param_69));
let _e509 = (*p_8)[0u];
param_70 = vec2<f32>((((_e509 * _e496) * 24f) + 7f), ((5.4f / _e495) - (_e503 * 0.1f)));
let _e517 = noise_f((&param_70));
let _e522 = given.uLow;
let _e525 = (((_e507 - 0.5f) + (0.5f * (_e517 - 0.5f))) * (0.25f + (0.35f * _e522)));
let _e526 = (*p_8)[0u];
let _e530 = (*hz);
return vec2<f32>((_e526 + ((0.12f * _e525) * _e494)), (_e530 + (_e494 * (1f + (0.22f * _e525)))));
}
fn shP_f(x_4: ptr<function, f32>) -> f32 {
let _e488 = (*x_4);
return max(_e488, 0f);
}
fn shNear_f() -> f32 {
var param_71: f32;
let _e490 = given.uOwn[3i];
param_71 = _e490;
let _e494 = shP_f((&param_71));
return (exp2((0.95f * min(_e490, 0f))) * (1f + (0.1f * _e494)));
}
fn shLow_f(hz_1: ptr<function, f32>) -> f32 {
var param_72: f32;
var param_73: f32;
let _e490 = (*hz_1);
let _e493 = given.uOwn[0i];
param_72 = -(_e493);
let _e495 = shP_f((&param_72));
param_73 = _e493;
let _e498 = shP_f((&param_73));
return ((_e490 + (0.3f * _e495)) - (0.6f * _e498));
}
fn shShape_f() -> f32 {
var param_74: f32;
var param_75: f32;
var param_76: f32;
let _e492 = given.uRes[0u];
let _e495 = given.uRes[1u];
param_74 = 0.6f;
param_75 = 1.6f;
param_76 = (_e492 / _e495);
let _e497 = shS_f((&param_74), (&param_75), (&param_76));
return _e497;
}
fn shNight_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var d_2: vec2<f32>;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var c_9: vec2<f32>;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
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
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var sh: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: f32;
var param_127: i32;
var param_128: f32;
var param_129: i32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var m: vec4<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: i32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: i32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: i32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: i32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: i32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: i32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: i32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: i32;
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
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec2<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: vec2<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var g_1: vec2<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec3<f32>;
var param_252: vec2<f32>;
var param_253: vec3<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var phi_6941_: vec2<f32>;
var phi_4452_: bool;
var phi_6945_: f32;
var phi_6944_: i32;
var phi_7010_: f32;
var phi_7008_: i32;
var local_3: f32;
var local_4: f32;
var phi_6946_: f32;
var phi_6947_: f32;
var phi_6949_: f32;
var phi_6950_: vec3<f32>;
var phi_4929_: bool;
var phi_6954_: vec3<f32>;
var phi_6953_: vec3<f32>;
var phi_6955_: vec3<f32>;
var phi_6968_: vec3<f32>;
var phi_6958_: vec3<f32>;
var phi_6956_: i32;
var phi_6964_: vec3<f32>;
var phi_6957_: vec3<f32>;
var phi_6969_: vec3<f32>;
var phi_6970_: vec3<f32>;
var phi_6975_: vec3<f32>;
var phi_6976_: vec3<f32>;
var phi_6977_: vec3<f32>;
var phi_6979_: vec3<f32>;
var phi_6978_: i32;
var phi_6998_: f32;
var phi_6991_: f32;
var phi_6990_: i32;
var local_5: f32;
var phi_6980_: vec3<f32>;
var phi_6982_: vec3<f32>;
var local_6: vec3<f32>;
var phi_6986_: vec3<f32>;
var local_7: vec3<f32>;
var phi_6147_: bool;
var phi_6988_: vec3<f32>;
var phi_6989_: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: f32;
let _e677 = given.uRes[1u];
let _e678 = (1f / _e677);
let _e679 = shShape_f();
param_77 = -0.365f;
let _e680 = shLow_f((&param_77));
let _e683 = given.uOwn[0i];
param_78 = _e683;
let _e684 = shP_f((&param_78));
let _e687 = given.uOwn[4i];
param_79 = _e687;
let _e688 = shP_f((&param_79));
param_80 = -(_e687);
let _e690 = shP_f((&param_80));
let _e693 = given.uOwn[1i];
param_81 = -(_e693);
let _e695 = shP_f((&param_81));
let _e697 = shNear_f();
let _e698 = (mix(0.25f, 0.45f, _e679) * _e697);
let _e700 = given.uLoop;
let _e704 = (0.5f - (0.5f * cos((6.2831855f * _e700))));
let _e710 = vec2<f32>((mix(-0.02f, -0.27f, _e679) + (0.024f * _e704)), (0.1f + (0.012f * _e704)));
let _e711 = (*p_9);
phi_6941_ = _e710;
if (_e683 != 0f) {
param_82 = -(_e683);
let _e714 = shP_f((&param_82));
phi_6941_ = (_e710 + (vec2<f32>(0f, (0.16f * _e714)) + (((vec2<f32>(0.02f, 0f) - _e710) * _e684) * 0.9f)));
}
let _e723 = phi_6941_;
shAt = _e723;
shHz = _e680;
shRich = ((0.55f * _e690) + (0.3f * _e688));
let _e727 = (_e693 > 0f);
phi_4452_ = _e727;
if _e727 {
let _e729 = (*p_9)[1u];
phi_4452_ = (_e729 < _e680);
}
let _e732 = phi_4452_;
if _e732 {
let _e733 = (*p_9);
param_83 = _e733;
param_84 = _e680;
let _e734 = shMirror_f((&param_83), (&param_84));
(*p_9) = _e734;
}
let _e735 = (*p_9);
let _e736 = (_e735 - _e723);
d_2 = _e736;
let _e737 = length(_e736);
let _e739 = (*p_9)[1u];
let _e744 = (max((_e739 - _e680), 0f) * (1f - (0.4f * _e684)));
let _e746 = (*p_9)[0u];
param_85 = 0.45f;
let _e751 = rot_f((&param_85));
let _e755 = given.uTime;
let _e760 = given.uTravel;
let _e766 = (((_e751 * (vec2<f32>(_e746, 1f) / vec2((_e744 + 0.75f)))) * 9f) + vec2<f32>(((40f * sin((_e755 * 0.00045f))) + (44f * sin((_e760 * 0.00045f)))), 0f));
param_86 = (_e766 * 0.3f);
let _e768 = noise_f((&param_86));
param_87 = ((_e766 * 0.75f) + vec2<f32>(7f, 7f));
let _e771 = noise_f((&param_87));
param_88 = ((_e766 * 3.4f) + vec2<f32>(2f, 2f));
let _e774 = noise_f((&param_88));
let _e777 = given.uOwn[6i];
param_89 = _e777;
let _e778 = shP_f((&param_89));
let _e785 = (_e774 - 0.5f);
let _e788 = (((_e766 * (vec2<f32>(1.25f, 2.1f) + (vec2<f32>(-0.7f, 2.2f) * _e778))) + (vec2<f32>(_e771, _e768) * 0.9f)) + vec2((0.45f * _e785)));
c_9 = _e788;
let _e789 = floor(_e788);
phi_6945_ = 0f;
phi_6944_ = -1i;
loop {
let _e792 = phi_6945_;
let _e794 = phi_6944_;
local_3 = _e792;
local_4 = _e792;
local_10 = _e792;
if (_e794 <= 1i) {
phi_7010_ = _e792;
phi_7008_ = -1i;
loop {
let _e797 = phi_7010_;
let _e799 = phi_7008_;
local_8 = _e797;
if (_e799 <= 1i) {
let _e803 = vec2<f32>(f32(_e799), f32(_e794));
param_90 = (_e789 + _e803);
let _e806 = hash22_f((&param_90));
let _e809 = (((_e803 + vec2<f32>(0.1f, 0.1f)) + (_e806 * 0.8f)) - (_e788 - _e789));
let _e810 = dot(_e809, _e809);
local_9 = (_e797 + exp((_e810 * -3.6f)));
continue;
} else {
break;
}
continuing {
let _e1743 = local_9;
phi_7010_ = _e1743;
phi_7008_ = (_e799 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1739 = local_8;
phi_6945_ = _e1739;
phi_6944_ = (_e794 + 1i);
}
}
param_91 = ((_e766 * 9f) + vec2((3f * _e774)));
let _e821 = noise_f((&param_91));
param_92 = (_e766 * 21f);
let _e824 = noise_f((&param_92));
let _e826 = ((_e821 * 0.6f) + (_e824 * 0.4f));
let _e827 = (_e777 > 0f);
let _e1749 = local_10;
phi_6946_ = _e1749;
if _e827 {
let _e829 = c_9[1u];
param_93 = 0.1f;
param_94 = 0.9f;
param_95 = (0.5f + (0.5f * sin((2.6f * (_e829 + _e771)))));
let _e837 = shS_f((&param_93), (&param_94), (&param_95));
let _e840 = local_3;
let _e846 = local_4;
phi_6946_ = mix(_e846, (0.15f + ((1.1f * _e837) * (0.75f + (0.35f * _e840)))), _e777);
}
let _e849 = phi_6946_;
param_96 = 0.25f;
param_97 = 1.15f;
param_98 = ((_e849 + (0.55f * (_e826 - 0.5f))) + (0.35f * _e785));
let _e855 = shS_f((&param_96), (&param_97), (&param_98));
let _e866 = given.uLow;
param_99 = 0.22f;
param_100 = 0.8f;
param_101 = ((((0.65f * _e768) + (0.35f * _e771)) + (0.34f * exp(((-(_e737) * _e737) * 7f)))) + (0.14f * _e866));
let _e869 = shS_f((&param_99), (&param_100), (&param_101));
let _e875 = (_e869 * (0.14f + ((0.86f * _e855) * (0.7f + (0.5f * _e826)))));
phi_6947_ = _e875;
if _e827 {
phi_6947_ = mix(_e875, ((0.4f + (0.6f * _e869)) * (0.18f + ((0.82f * _e855) * (0.75f + (0.4f * _e826))))), _e777);
}
let _e886 = phi_6947_;
let _e887 = (_e777 < 0f);
phi_6949_ = _e886;
if _e887 {
phi_6949_ = mix(_e886, ((0.55f * exp((_e737 * -2.6f))) + (0.2f * _e886)), -(_e777));
}
let _e896 = phi_6949_;
let _e899 = given.uKind[0i];
let _e900 = (_e899 * _e899);
let _e903 = given.uKind[1i];
let _e904 = (_e903 * _e903);
param_102 = 0f;
param_103 = 0.8f;
param_104 = _e744;
let _e905 = shS_f((&param_102), (&param_103), (&param_104));
let _e907 = mix(vec3<f32>(0.016f, 0.034f, 0.064f), vec3<f32>(0.003f, 0.01f, 0.03f), vec3(_e905));
let _e908 = (_e688 > 0f);
phi_6950_ = _e907;
if _e908 {
param_105 = -0.04f;
param_106 = 0.5f;
param_107 = _e744;
let _e911 = shS_f((&param_105), (&param_106), (&param_107));
phi_6950_ = mix(_e907, mix((_e904 * 0.95f), (_e900 * 0.1f), vec3(_e911)), vec3(_e688));
}
let _e917 = phi_6950_;
param_108 = 0.5f;
let _e918 = rot_f((&param_108));
let _e919 = (*p_9);
let _e921 = ((_e918 * _e919) * 30f);
let _e922 = floor(_e921);
param_109 = (_e922 + vec2<f32>(3f, 3f));
let _e924 = hash22_f((&param_109));
sh = _e924;
param_110 = (_e922 + vec2<f32>(41f, 41f));
let _e926 = hash22_f((&param_110));
let _e933 = max(0.034f, (25.5f / _e677));
param_111 = _e933;
param_112 = 0f;
param_113 = length((((_e921 - _e922) - vec2<f32>(0.06f, 0.06f)) - (_e926 * 0.88f)));
let _e934 = shS_f((&param_111), (&param_112), (&param_113));
let _e937 = sh[0u];
let _e939 = sh[0u];
let _e941 = sh[0u];
let _e943 = sh[0u];
let _e946 = sh[1u];
let _e953 = sh[0u];
let _e961 = given.uHigh;
param_114 = 0.1f;
param_115 = 0.5f;
param_116 = _e737;
let _e968 = shS_f((&param_114), (&param_115), (&param_116));
param_117 = 0.5f;
param_118 = 0.1f;
param_119 = _e744;
let _e970 = shS_f((&param_117), (&param_118), (&param_119));
let _e974 = (_e917 + ((((((((((((vec3<f32>(0.8f, 0.9f, 1f) * _e934) * _e937) * _e939) * _e941) * _e943) * _e946) * min(1f, (0.003f / (_e933 * _e933)))) * (0.75f + (0.25f * sin(((_e755 * 0.7f) + (40f * _e953)))))) * (0.6f + (1.6f * _e961))) * (1f - (0.95f * _e896))) * _e968) * (1f - (_e688 * _e970))));
let _e976 = given.uEnergy;
let _e978 = (0.5f + (0.8f * _e976));
param_120 = clamp((_e737 * 1.7f), 0f, 1f);
let _e981 = band_f((&param_120));
let _e988 = given.uOwn[3i];
param_121 = _e988;
let _e989 = shP_f((&param_121));
let _e994 = given.uOwn[5i];
param_122 = _e994;
let _e995 = shP_f((&param_122));
param_123 = (_e737 / ((0.058f * (0.94f + (0.13f * _e771))) * ((1f + (0.8f * _e989)) + (2f * _e995))));
let _e1000 = shCorona_f((&param_123), (&param_124));
let _e1001 = param_124;
let _e1002 = (_e988 > 0f);
phi_4929_ = _e1002;
if !(_e1002) {
phi_4929_ = (_e994 > 0f);
}
let _e1006 = phi_4929_;
phi_6954_ = _e1001;
phi_6953_ = _e1000;
if _e1006 {
param_125 = _e988;
let _e1007 = shP_f((&param_125));
param_126 = _e994;
let _e1009 = shP_f((&param_126));
let _e1017 = vec3(min(((0.45f * _e1007) + (0.6f * _e1009)), 0.7f));
phi_6954_ = mix(_e1001, vec3(dot(_e1001, vec3<f32>(0.33f, 0.33f, 0.33f))), _e1017);
phi_6953_ = mix(_e1000, ((vec3(dot(_e1000, vec3<f32>(0.33f, 0.33f, 0.33f))) * _e904) * 1.5f), _e1017);
}
let _e1023 = phi_6954_;
let _e1025 = phi_6953_;
let _e1036 = given.uLevel;
let _e1037 = (0.4f * _e1036);
let _e1038 = (0.8f + _e1037);
param_127 = 1i;
param_128 = 0.14f;
let _e1042 = shTint_f((&param_127), (&param_128));
let _e1045 = given.uPad;
param_129 = 2i;
param_130 = 0.2f;
let _e1054 = shTint_f((&param_129), (&param_130));
let _e1057 = given.uTexture;
let _e1063 = ((((vec3<f32>(0.38f, 0.54f, 0.8f) * ((0.03f + (0.2f * exp((_e737 * -4.5f)))) + (0.35f * exp((_e737 * -13f))))) * (_e1038 + (1.4f * (_e981 * _e976)))) + ((_e1042 * _e1025) * (0.75f + ((0.75f * _e1045) * _e978)))) + (_e1023 * (vec3((0.22f + ((0.45f * _e1045) * _e978))) + (((_e1054 * 0.75f) * _e1057) * _e978))));
phi_6955_ = _e1063;
if _e908 {
param_131 = 0.6f;
param_132 = 0f;
param_133 = _e744;
let _e1065 = shS_f((&param_131), (&param_132), (&param_133));
phi_6955_ = (_e1063 + ((((_e904 * 0.55f) * _e1065) + (_e900 * 0.1f)) * _e688));
}
let _e1072 = phi_6955_;
let _e1073 = (*p_9)[0u];
param_134 = vec2<f32>(((_e1073 * 0.6f) + 0.5f), (1f - clamp((_e744 * 1.1764705f), 0f, 1f)));
let _e1080 = piece_f((&param_134));
let _e1081 = (*p_9)[0u];
param_135 = 0.83f;
param_136 = 0.4f;
param_137 = abs(_e1081);
let _e1083 = shS_f((&param_135), (&param_136), (&param_137));
let _e1084 = (_e1080 * _e1083);
m = _e1084;
let _e1085 = _e1084.xyz;
let _e1089 = m[3u];
let _e1098 = given.uHits;
let _e1099 = (1f - _e1098);
let _e1102 = ((vec3(_e737) - vec3<f32>(0.123f, 0.118f, 0.114f)) - vec3((0.36f * _e1099)));
param_138 = 4i;
param_139 = 0.15f;
let _e1103 = shTint_f((&param_138), (&param_139));
param_140 = _e994;
let _e1106 = shP_f((&param_140));
let _e1122 = ((_e1072 + ((((_e1085 * _e1085) * 0.8f) + vec3((0.1f * _e1089))) * 0.13f)) + ((((_e1103 * ((0.9f + (1.6f * _e690)) + (1.2f * _e1106))) * _e1098) * (0.3f + (0.7f * _e1098))) * exp(((-(_e1102) * _e1102) / vec3((0.0004f + (0.0022f * _e1099)))))));
phi_6964_ = _e974;
phi_6957_ = _e1122;
if (_e994 < 0f) {
phi_6968_ = _e974;
phi_6958_ = _e1122;
phi_6956_ = 0i;
loop {
let _e1125 = phi_6968_;
let _e1127 = phi_6958_;
let _e1129 = phi_6956_;
local_13 = _e1125;
local_14 = _e1127;
if (_e1129 < 2i) {
let _e1131 = f32(_e1129);
let _e1132 = (*p_9);
let _e1145 = length(((_e1132 - _e723) - vec2<f32>(((0.34f + ((0.36f * _e679) * _e1131)) - ((0.1f * (1f - _e679)) * _e1131)), (0.16f - (0.34f * _e1131)))));
param_141 = (_e1145 / (0.042f - (0.01f * _e1131)));
let _e1149 = shCorona_f((&param_141), (&param_142));
let _e1150 = param_142;
let _e1151 = -(_e994);
let _e1168 = (0.005f * _e1131);
param_143 = (0.0165f - _e1168);
param_144 = (0.014f - _e1168);
param_145 = _e1145;
let _e1171 = shS_f((&param_143), (&param_144), (&param_145));
param_146 = (3i - (2i * _e1129));
param_147 = 0.4f;
let _e1175 = shTint_f((&param_146), (&param_147));
param_148 = (_e1145 - (_e698 * (0.5f - (0.17f * _e1131))));
param_149 = 0.011f;
param_150 = 0.04f;
let _e1181 = shIce_f((&param_148), (&param_149), (&param_150));
let _e1184 = given.uPhrase;
local_11 = (_e1125 + (((vec3<f32>(1.5f, 1.47f, 1.41f) * _e1171) + (((_e1175 * 0.8f) * _e1181) * (0.1f + ((0.22f * _e1184) * _e978)))) * _e1151));
local_12 = (_e1127 + ((((_e1149 * (0.6f + ((0.5f * _e1045) * _e978))) + (_e1150 * (0.2f + ((0.6f * _e1057) * _e978)))) + (vec3<f32>(0.095f, 0.135f, 0.2f) * exp((_e1145 * -9f)))) * _e1151));
continue;
} else {
break;
}
continuing {
let _e1759 = local_11;
phi_6968_ = _e1759;
let _e1762 = local_12;
phi_6958_ = _e1762;
phi_6956_ = (_e1129 + 1i);
}
}
let _e1766 = local_13;
phi_6964_ = _e1766;
let _e1769 = local_14;
phi_6957_ = _e1769;
}
let _e1194 = phi_6964_;
let _e1196 = phi_6957_;
param_151 = 0.0215f;
param_152 = 0.0185f;
param_153 = _e737;
let _e1206 = shS_f((&param_151), (&param_152), (&param_153));
param_154 = ((_e736 * 95f) + vec2<f32>(4f, 4f));
let _e1210 = noise_f((&param_154));
param_155 = 0.2f;
param_156 = 0.7f;
param_157 = _e1210;
let _e1211 = shS_f((&param_155), (&param_156), (&param_157));
let _e1219 = given.uTone;
let _e1220 = mix(1.3f, 0.8f, _e1219);
let _e1222 = d_2[1u];
let _e1224 = d_2[0u];
let _e1226 = d_2[0u];
let _e1228 = (_e1222 - ((0.1f * _e1224) * _e1226));
let _e1229 = d_2[0u];
param_158 = 0i;
param_159 = 0.22f;
let _e1233 = shTint_f((&param_158), (&param_159));
let _e1237 = given.uSpace;
param_160 = (_e737 - _e698);
param_161 = (0.016f * _e1220);
param_162 = (0.06f + (0.03f * _e1237));
let _e1240 = shIce_f((&param_160), (&param_161), (&param_162));
let _e1243 = given.uDrone;
let _e1248 = given.uCue;
let _e1251 = ((_e1233 * _e1240) * ((0.034f + ((0.12f * _e1243) * _e978)) + (0.18f * _e1248)));
param_163 = 3i;
param_164 = 0.2f;
let _e1255 = shTint_f((&param_163), (&param_164));
let _e1258 = (0.011f * _e1220);
param_165 = ((abs(_e1229) - (_e698 * 1.02f)) - (_e1228 * _e1228));
param_166 = _e1258;
param_167 = 0.026f;
let _e1259 = shIce_f((&param_165), (&param_166), (&param_167));
let _e1267 = given.uPhrase;
let _e1275 = d_2[0u];
let _e1277 = d_2[0u];
let _e1282 = d_2[1u];
let _e1283 = abs(_e1282);
let _e1290 = given.uMic;
let _e1292 = ((mix(_e1251, vec3(dot(_e1251, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3<f32>(0.6f, 0.6f, 0.6f)) + (((_e1255 * _e1259) * exp(((-(_e1228) * _e1228) * 769.2308f))) * ((0.02f + ((0.55f * _e1267) * _e978)) + (0.35f * _e1248)))) + ((((vec3<f32>(0.8f, 0.9f, 1f) * exp(((-(_e1275) * _e1277) * 3333.3333f))) * exp((_e1283 * -6f))) * 0.25f) * _e1290));
phi_6969_ = _e1292;
if _e1002 {
param_168 = 1i;
param_169 = 0.4f;
let _e1293 = shTint_f((&param_168), (&param_169));
param_170 = (_e737 - (_e698 * 0.62f));
param_171 = _e1258;
param_172 = 0.03f;
let _e1296 = shIce_f((&param_170), (&param_171), (&param_172));
param_173 = 3i;
param_174 = 0.4f;
let _e1302 = shTint_f((&param_173), (&param_174));
param_175 = (_e737 - (_e698 * 0.8f));
param_176 = (0.012f * _e1220);
param_177 = 0.03f;
let _e1306 = shIce_f((&param_175), (&param_176), (&param_177));
param_178 = 2i;
param_179 = 0.4f;
let _e1315 = shTint_f((&param_178), (&param_179));
param_180 = (_e737 - (_e698 * 1.27f));
param_181 = (0.015f * _e1220);
param_182 = 0.04f;
let _e1319 = shIce_f((&param_180), (&param_181), (&param_182));
param_183 = 0i;
param_184 = 0.4f;
let _e1325 = shTint_f((&param_183), (&param_184));
param_185 = (_e737 - (_e698 * 1.62f));
param_186 = (0.018f * _e1220);
param_187 = 0.05f;
let _e1329 = shIce_f((&param_185), (&param_186), (&param_187));
phi_6969_ = ((_e1292 + ((((_e1293 * _e1296) * (0.07f + ((0.22f * _e1045) * _e978))) + ((_e1302 * _e1306) * (0.06f + ((0.25f * _e1267) * _e978)))) * _e988)) + ((((_e1315 * _e1319) * (0.06f + ((0.2f * _e1057) * _e978))) + ((_e1325 * _e1329) * (0.06f + ((0.16f * _e1243) * _e978)))) * _e988));
}
let _e1339 = phi_6969_;
let _e1341 = (_e690 > 0f);
phi_6970_ = _e1339;
if ((_e988 < 0f) || _e1341) {
param_188 = -(_e988);
let _e1344 = shP_f((&param_188));
phi_6970_ = (_e1339 * ((1f + (0.9f * _e1344)) + (1.5f * _e690)));
}
let _e1351 = phi_6970_;
let _e1358 = (((_e1194 + (_e1196 * (0.12f + (1.1f * _e896)))) + (vec3<f32>(1f, 0.98f, 0.94f) * ((0.1f * exp((_e737 * -22f))) + (((1.7f - (0.6f * _e896)) * _e1206) * (0.55f + (0.55f * _e1211)))))) + (_e1351 * ((0.65f + (0.5f * _e768)) - ((0.25f * _e855) * _e869))));
phi_6975_ = _e1358;
if _e1341 {
let _e1359 = shPaper_f();
param_189 = 0.1f;
param_190 = 0.8f;
param_191 = _e744;
let _e1362 = shS_f((&param_189), (&param_190), (&param_191));
param_192 = 0f;
param_193 = 0.03f;
param_194 = (_e737 - 0.012f);
let _e1369 = shS_f((&param_192), (&param_193), (&param_194));
param_195 = (_e1359 * ((1f - (0.28f * _e896)) - (0.08f * _e1362)));
param_196 = (((_e1358 - _e974) * 1.1f) * _e1369);
let _e1371 = shInk_f((&param_195), (&param_196));
phi_6975_ = mix(_e1358, _e1371, vec3(_e690));
}
let _e1375 = phi_6975_;
phi_6976_ = _e1375;
if (_e994 > 0f) {
let _e1382 = given.uKind[4i];
let _e1383 = (_e1382 * _e1382);
param_197 = _e1375;
param_198 = _e736;
param_199 = mix(0.022f, (0.21f * mix(0.75f, 1f, _e679)), _e994);
param_200 = _e678;
param_201 = (mix(vec3<f32>(1f, 0.96f, 0.9f), min((_e1383 / vec3(max(dot(_e1383, vec3<f32>(0.33f, 0.33f, 0.33f)), 0.05f))), vec3<f32>(2f, 2f, 2f)), vec3<f32>(0.6f, 0.6f, 0.6f)) * (((0.55f + (0.25f * _e690)) + (0.12f * _e1036)) + (0.22f * _e1098)));
let _e1397 = shDisc_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201));
phi_6976_ = _e1397;
}
let _e1399 = phi_6976_;
let _e1402 = given.uOwn[2i];
phi_6977_ = _e1399;
if (_e1402 > 0f) {
let _e1409 = shPaper_f();
let _e1411 = vec3(_e690);
param_202 = _e1399;
let _e1414 = (*p_9);
param_203 = _e1414;
param_204 = mix(mix(vec3<f32>(0.05f, 0.075f, 0.12f), ((_e904 * 0.4f) + (_e900 * 0.05f)), vec3(_e688)), (_e1409 * 0.7f), _e1411);
param_205 = mix(vec3<f32>(0.16f, 0.19f, 0.24f), vec3<f32>(0.4f, 0.38f, 0.35f), _e1411);
param_206 = _e678;
let _e1415 = shPeaks_f((&param_202), (&param_203), (&param_204), (&param_205), (&param_206));
phi_6977_ = _e1415;
}
let _e1417 = phi_6977_;
phi_6979_ = _e1417;
phi_6978_ = 0i;
loop {
let _e1419 = phi_6979_;
let _e1421 = phi_6978_;
local_6 = _e1419;
local_7 = _e1419;
if (_e1421 < 2i) {
let _e1423 = f32(_e1421);
let _e1424 = -(_e1402);
param_207 = _e1424;
let _e1425 = shP_f((&param_207));
let _e1430 = (1f + ((4f * _e1425) * (0.7f + (0.5f * _e1423))));
let _e1433 = ((62f - (22f * _e1423)) / _e1430);
let _e1434 = (*p_9)[0u];
let _e1436 = (*p_9)[0u];
param_208 = vec2<f32>((_e1436 * 7f), _e1423);
let _e1439 = noise_f((&param_208));
let _e1441 = ((_e1434 * _e1433) + (0.9f * _e1439));
let _e1442 = floor(_e1441);
let _e1445 = (*p_9)[0u];
param_209 = vec2<f32>((((_e1445 * 2.1f) + 2.6f) + (5f * _e1423)), 4f);
let _e1451 = noise_f((&param_209));
param_210 = (0.34f + (0.1f * _e1423));
param_211 = 0.75f;
param_212 = _e1451;
let _e1452 = shS_f((&param_210), (&param_211), (&param_212));
phi_6998_ = _e1452;
if (_e1402 < 0f) {
let _e1454 = (*p_9)[0u];
param_213 = 0.1f;
param_214 = 0.75f;
param_215 = abs(((_e1454 - 0.1f) + (0.2f * _e1423)));
let _e1459 = shS_f((&param_213), (&param_214), (&param_215));
phi_6998_ = mix(_e1452, (_e1459 * 1.15f), _e1424);
}
let _e1463 = phi_6998_;
phi_6991_ = 0f;
phi_6990_ = -1i;
loop {
let _e1465 = phi_6991_;
let _e1467 = phi_6990_;
local_5 = _e1465;
if (_e1467 <= 1i) {
let _e1469 = f32(_e1467);
param_216 = ((_e1442 + _e1469) + (31f * _e1423));
let _e1473 = hash11_f((&param_216));
let _e1482 = ((_e1430 * _e1463) * ((0.014f + (0.012f * _e1423)) + (((0.03f + (0.035f * _e1423)) * _e1473) * _e1473)));
let _e1483 = (*p_9)[1u];
let _e1487 = ((((_e1482 - _e1483) + _e680) + 0.004f) * _e1433);
let _e1494 = (*p_9)[1u];
param_217 = vec2<f32>((_e1441 * 9f), (_e1494 * 420f));
let _e1497 = noise_f((&param_217));
param_218 = (_e1433 * _e678);
param_219 = (-(_e1433) * _e678);
param_220 = (abs(((((_e1441 - _e1442) - _e1469) - 0.1f) - (0.8f * fract((_e1473 * 7f))))) - (((0.36f * _e1487) * ((0.65f + (0.5f * fract((_e1487 * (4.2f + _e1473))))) + (0.35f * (_e1497 - 0.5f)))) / (0.6f + ((_e1482 * _e1433) * 0.35f))));
let _e1519 = shS_f((&param_218), (&param_219), (&param_220));
local_16 = max(_e1465, (_e1519 * step(0f, _e1487)));
continue;
} else {
break;
}
continuing {
let _e1782 = local_16;
phi_6991_ = _e1782;
phi_6990_ = (_e1467 + 1i);
}
}
let _e1525 = (*p_9)[1u];
param_221 = _e678;
param_222 = (-1f / _e677);
param_223 = ((_e1525 - _e680) - 0.005f);
let _e1528 = shS_f((&param_221), (&param_222), (&param_223));
let _e1530 = local_5;
local_15 = mix(_e1419, (mix(vec3<f32>(0.014f, 0.022f, 0.036f), vec3<f32>(0.004f, 0.007f, 0.012f), vec3(_e1423)) + ((vec3<f32>(0.3f, 0.31f, 0.32f) * _e690) * (1f - (0.6f * _e1423)))), vec3((max(_e1530, _e1528) * (1f - _e695))));
continue;
} else {
break;
}
continuing {
let _e1777 = local_15;
phi_6979_ = _e1777;
phi_6978_ = (_e1421 + 1i);
}
}
(*p_9) = _e711;
let _e1544 = (*p_9)[1u];
let _e1546 = max((_e680 - _e1544), 0f);
let _e1547 = (_e1546 + 0.006f);
let _e1548 = (0.06f / _e1547);
let _e1549 = (*p_9)[0u];
let _e1552 = vec2<f32>(((_e1549 * _e1548) * 5f), _e1548);
g_1 = _e1552;
param_224 = ((_e1552 * vec2<f32>(1f, 2f)) + vec2<f32>(3f, 3f));
let _e1555 = noise_f((&param_224));
param_225 = (_e1552 * vec2<f32>(3.7f, 11f));
let _e1558 = noise_f((&param_225));
param_226 = (_e1552 * vec2<f32>(9f, 34f));
let _e1562 = noise_f((&param_226));
let _e1566 = g_1[0u];
let _e1569 = g_1[1u];
let _e1572 = g_1[1u];
param_227 = vec2<f32>(((_e1566 * 17f) + (9f * _e1569)), (_e1572 * 95f));
let _e1575 = noise_f((&param_227));
param_228 = 0.02f;
param_229 = 0.08f;
param_230 = _e1547;
let _e1577 = shS_f((&param_228), (&param_229), (&param_230));
param_231 = 0.006f;
param_232 = 0.022f;
param_233 = _e1547;
let _e1580 = shS_f((&param_231), (&param_232), (&param_233));
let _e1581 = mix(0.5f, ((((_e1555 * 0.5f) + (_e1558 * 0.27f)) + (_e1562 * 0.15f)) + ((_e1575 * 0.13f) * _e1577)), _e1580);
let _e1586 = d_2[0u];
let _e1587 = abs(_e1586);
let _e1596 = d_2[0u];
let _e1598 = d_2[0u];
param_234 = 0.45f;
param_235 = 0.9f;
param_236 = _e1581;
let _e1603 = shS_f((&param_234), (&param_235), (&param_236));
let _e1606 = (-0.006f - _e1546);
let _e1611 = (*p_9)[0u];
let _e1612 = (*p_9)[1u];
param_237 = vec2<f32>(_e1611, (_e1612 * 1.6f));
param_238 = 60f;
param_239 = 5f;
let _e1615 = shDust_f((&param_237), (&param_238), (&param_239));
let _e1618 = given.uKeys;
let _e1622 = (((((vec3<f32>(0.06f, 0.095f, 0.16f) * (0.1f + ((3.2f * _e1581) * _e1581))) * (0.5f + (0.8f * exp((_e1587 * -2.2f))))) * (0.85f + _e1037)) + ((((vec3<f32>(0.5f, 0.58f, 0.68f) * exp(((-(_e1596) * _e1598) * 16f))) * _e1603) * 0.22f) * exp((_e1606 * 6f)))) + ((vec3<f32>(0.6f, 0.7f, 0.85f) * _e1615) * (0.12f + (2f * _e1618))));
phi_6980_ = _e1622;
if _e908 {
phi_6980_ = mix(_e1622, ((_e1622 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e904 * 2.2f))) + ((_e904 * 0.1f) * _e1581)), vec3(_e688));
}
let _e1632 = phi_6980_;
phi_6982_ = _e1632;
if _e1341 {
let _e1633 = shPaper_f();
phi_6982_ = mix(_e1632, (_e1633 * (0.78f + (0.24f * _e1581))), vec3(_e690));
}
let _e1640 = phi_6982_;
phi_6986_ = _e1640;
if _e727 {
let _e1646 = local_6;
let _e1648 = (*p_9)[0u];
let _e1649 = (*p_9)[1u];
param_240 = vec2<f32>(_e1648, (_e1649 * 1.6f));
param_241 = 60f;
param_242 = 5f;
let _e1652 = shDust_f((&param_240), (&param_241), (&param_242));
param_243 = 0.01f;
param_244 = 0.05f;
param_245 = _e1547;
let _e1656 = shS_f((&param_243), (&param_244), (&param_245));
phi_6986_ = mix(_e1640, ((_e1646 * (0.62f + (0.34f * exp((_e1606 * 9f))))) + ((((vec3<f32>(0.6f, 0.7f, 0.85f) * _e1652) * 2f) * _e1618) * _e1656)), vec3(_e693));
}
let _e1662 = phi_6986_;
let _e1664 = (*p_9)[1u];
let _e1666 = (*p_9)[0u];
param_246 = vec2<f32>((_e1666 * 3f), 1f);
let _e1669 = noise_f((&param_246));
param_247 = _e693;
let _e1671 = shP_f((&param_247));
param_248 = _e678;
param_249 = (-1f / _e677);
param_250 = ((_e1664 - _e680) - ((0.006f * _e1669) * (1f - _e1671)));
let _e1675 = shS_f((&param_248), (&param_249), (&param_250));
let _e1678 = local_7;
let _e1679 = mix(_e1678, _e1662, vec3(_e1675));
let _e1680 = (_e695 > 0f);
phi_6147_ = _e1680;
if _e1680 {
let _e1681 = (*p_9)[1u];
phi_6147_ = (_e1681 < (_e680 + 0.05f));
}
let _e1685 = phi_6147_;
phi_6988_ = _e1679;
if _e1685 {
let _e1688 = given.uKind[2i];
let _e1695 = vec3(_e688);
let _e1699 = (mix(vec3<f32>(0.9f, 0.9f, 0.9f), ((_e1688 * _e1688) * 1.9f), vec3<f32>(0.8f, 0.8f, 0.8f)) * mix(mix((vec3<f32>(0.11f, 0.13f, 0.17f) * _e1038), ((_e904 * 0.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), _e1695), vec3<f32>(1.5f, 1.5f, 1.5f), vec3(_e690)));
param_251 = ((_e1699 * 0.5f) + mix(vec3<f32>(0.03f, 0.045f, 0.07f), (_e904 * 0.28f), _e1695));
param_252 = _e711;
param_253 = (_e1699 * (0.85f + (0.25f * _e1243)));
param_254 = _e678;
let _e1707 = shDunes_f((&param_251), (&param_252), (&param_253), (&param_254));
let _e1708 = (*p_9)[1u];
param_255 = 0.05f;
param_256 = 0f;
param_257 = (_e1708 - _e680);
let _e1710 = shS_f((&param_255), (&param_256), (&param_257));
phi_6988_ = mix(_e1679, _e1707, vec3((_e695 * _e1710)));
}
let _e1715 = phi_6988_;
phi_6989_ = _e1715;
if _e887 {
param_258 = _e711;
let _e1717 = shFlakes_f((&param_258));
phi_6989_ = (_e1715 + (mix(((vec3<f32>(0.24f, 0.27f, 0.32f) * (0.35f + (1.2f * exp((_e737 * -2f))))) + ((_e904 * 0.2f) * _e688)), (vec3<f32>(0.3f, 0.3f, 0.3f) - (_e1715 * 0.28f)), vec3(_e690)) * (-(_e777) * _e1717)));
}
let _e1734 = phi_6989_;
return _e1734;
}
fn shReeds_f(c_10: ptr<function, vec3<f32>>, e_1: ptr<function, vec2<f32>>, ink: ptr<function, vec3<f32>>, rim: ptr<function, vec3<f32>>, px_3: ptr<function, f32>) -> vec3<f32> {
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var phi_6864_: i32;
var phi_6865_: i32;
let _e509 = given.uOwn[2i];
phi_6864_ = 0i;
loop {
let _e512 = phi_6864_;
if (_e512 < 2i) {
let _e514 = f32(_e512);
let _e516 = (17f - (7f * _e514));
let _e518 = (*e_1)[0u];
phi_6865_ = -2i;
loop {
let _e522 = phi_6865_;
if (_e522 <= 2i) {
let _e525 = (floor((_e518 * _e516)) + f32(_e522));
param_259 = ((_e525 + (31f * _e514)) + 2f);
let _e529 = hash11_f((&param_259));
param_260 = (((_e525 * 1.7f) + 9f) + _e514);
let _e533 = hash11_f((&param_260));
let _e539 = (-(_e509) * ((0.3f + (0.2f * _e514)) + ((0.52f * _e529) * _e529)));
let _e542 = (*e_1)[1u];
let _e545 = ((_e542 + 0.56f) / (_e539 + 0.010999978f));
if ((_e545 > 1.02f) || (_e545 < 0f)) {
continue;
}
let _e552 = given.uTime;
let _e561 = (*e_1)[0u];
let _e570 = ((_e561 - (((_e525 + 0.5f) + (0.55f * (_e533 - 0.5f))) / _e516)) - (((((_e533 - 0.42f) * 0.17f) + (0.006f * sin(((_e552 * (0.31f + (0.2f * _e533))) + (6f * _e529))))) * _e545) * _e545));
param_261 = 0.8f;
param_262 = 0.86f;
param_263 = _e545;
let _e576 = shS_f((&param_261), (&param_262), (&param_263));
param_264 = 1.02f;
param_265 = 0.93f;
param_266 = _e545;
let _e577 = shS_f((&param_264), (&param_265), (&param_266));
let _e578 = (_e576 * _e577);
let _e583 = (*e_1)[1u];
param_267 = vec2<f32>((_e570 * 160f), ((_e583 * 240f) + (20f * _e529)));
let _e588 = noise_f((&param_267));
let _e592 = (((0.0016f + (0.0014f * _e514)) * (1.2f - (0.8f * _e545))) + ((_e578 * (0.0038f + (0.0035f * _e514))) * (0.55f + (0.75f * _e588))));
let _e593 = (*px_3);
let _e597 = (*px_3);
param_268 = _e597;
param_269 = -(_e593);
param_270 = (abs(_e570) - _e592);
let _e598 = shS_f((&param_268), (&param_269), (&param_270));
let _e601 = ((_e545 - 0.22f) - (0.3f * _e533));
let _e608 = (*px_3);
let _e623 = (*px_3);
param_271 = _e623;
param_272 = -(_e608);
param_273 = (abs((_e570 - (((select(-1f, 1f, (_e529 > 0.5f)) * _e601) * _e601) * 0.36f))) - (((0.0075f * (0.6f + (0.6f * _e514))) * sqrt(clamp((_e601 * 5f), 0f, 1f))) * clamp((1f - (_e601 * 2.3f)), 0f, 1f)));
let _e624 = shS_f((&param_271), (&param_272), (&param_273));
let _e629 = shAt[0u];
let _e630 = (*e_1)[0u];
let _e638 = clamp(((((_e570 * clamp(((_e629 - _e630) * 9f), -1f, 1f)) / _e592) * 0.6f) + 0.4f), 0f, 1f);
let _e639 = (*c_10);
let _e640 = (*ink);
let _e641 = (*rim);
(*c_10) = mix(_e639, mix(_e640, _e641, vec3((((0.1f + ((0.5f * _e638) * _e638)) * (0.5f + (0.5f * _e578))) * (1f - (0.4f * _e514))))), vec3((max(_e598, (_e624 * step(0f, _e601))) * (0.72f + (0.28f * _e514)))));
continue;
} else {
break;
}
continuing {
phi_6865_ = (_e522 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6864_ = (_e512 + 1i);
}
}
let _e660 = (*c_10);
return _e660;
}
fn shDay_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var e_2: vec2<f32>;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: f32;
var d_3: vec2<f32>;
var q_1: vec2<f32>;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var m_1: vec4<f32>;
var param_298: vec2<f32>;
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
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: i32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: i32;
var param_326: f32;
var param_327: i32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: i32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var z: vec2<f32>;
var param_343: f32;
var param_344: f32;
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
var param_355: i32;
var param_356: f32;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: i32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: i32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: i32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: i32;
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
var param_386: i32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: vec2<f32>;
var param_399: f32;
var param_400: f32;
var param_401: vec3<f32>;
var param_402: vec2<f32>;
var param_403: vec2<f32>;
var param_404: vec2<f32>;
var param_405: vec3<f32>;
var param_406: vec2<f32>;
var param_407: vec3<f32>;
var param_408: vec3<f32>;
var param_409: f32;
var param_410: vec2<f32>;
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
var param_421: vec2<f32>;
var param_422: vec2<f32>;
var param_423: f32;
var param_424: f32;
var param_425: f32;
var param_426: f32;
var param_427: vec2<f32>;
var param_428: vec2<f32>;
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
var param_444: vec2<f32>;
var param_445: f32;
var param_446: f32;
var param_447: vec2<f32>;
var param_448: f32;
var param_449: f32;
var param_450: vec2<f32>;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: f32;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: vec3<f32>;
var param_460: vec2<f32>;
var param_461: vec3<f32>;
var param_462: f32;
var param_463: f32;
var param_464: f32;
var param_465: f32;
var param_466: f32;
var b_1: vec2<f32>;
var param_467: f32;
var param_468: vec2<f32>;
var param_469: vec2<f32>;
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
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: vec2<f32>;
var param_484: f32;
var param_485: f32;
var param_486: f32;
var param_487: vec2<f32>;
var param_488: f32;
var param_489: f32;
var param_490: i32;
var param_491: f32;
var param_492: vec3<f32>;
var param_493: vec2<f32>;
var param_494: vec3<f32>;
var param_495: vec3<f32>;
var param_496: f32;
var param_497: vec2<f32>;
var phi_6874_: vec2<f32>;
var phi_2113_: bool;
var phi_6879_: f32;
var phi_6878_: f32;
var phi_6877_: f32;
var phi_6880_: vec3<f32>;
var phi_6881_: vec3<f32>;
var phi_6890_: vec3<f32>;
var phi_6891_: vec3<f32>;
var phi_6888_: vec3<f32>;
var phi_6885_: i32;
var phi_6934_: f32;
var phi_6889_: vec3<f32>;
var phi_6886_: vec3<f32>;
var phi_6897_: vec3<f32>;
var phi_6898_: vec3<f32>;
var phi_6899_: vec3<f32>;
var phi_6907_: vec3<f32>;
var phi_6902_: vec3<f32>;
var phi_6913_: vec3<f32>;
var phi_6915_: vec3<f32>;
var phi_6919_: vec3<f32>;
var phi_6926_: vec3<f32>;
var phi_3925_: bool;
var phi_6920_: vec2<f32>;
var phi_6923_: vec3<f32>;
var phi_6922_: vec3<f32>;
var phi_6921_: i32;
var phi_4005_: bool;
var phi_6939_: vec3<f32>;
var local_17: vec3<f32>;
var phi_6927_: vec3<f32>;
var phi_6928_: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
let _e720 = given.uRes[1u];
let _e721 = (1f / _e720);
let _e722 = shShape_f();
param_274 = -0.315f;
let _e723 = shLow_f((&param_274));
let _e726 = given.uOwn[0i];
param_275 = _e726;
let _e727 = shP_f((&param_275));
let _e730 = given.uOwn[4i];
param_276 = _e730;
let _e731 = shP_f((&param_276));
param_277 = -(_e730);
let _e733 = shP_f((&param_277));
let _e736 = given.uOwn[1i];
param_278 = -(_e736);
let _e738 = shP_f((&param_278));
let _e740 = shNear_f();
let _e741 = (mix(0.185f, 0.262f, _e722) * _e740);
let _e743 = given.uLoop;
let _e747 = (0.5f - (0.5f * cos((6.2831855f * _e743))));
let _e753 = vec2<f32>((mix(0.03f, 0.2f, _e722) - (0.026f * _e747)), (-0.135f + (0.01f * _e747)));
let _e754 = (*p_10);
e_2 = _e754;
phi_6874_ = _e753;
if (_e726 != 0f) {
param_279 = -(_e726);
let _e757 = shP_f((&param_279));
phi_6874_ = (_e753 + (vec2<f32>(0f, (0.3f * _e757)) + (((vec2<f32>(-0.02f, 0f) - _e753) * _e727) * 0.9f)));
}
let _e766 = phi_6874_;
shAt = _e766;
shHz = _e723;
shRich = ((0.62f * _e733) + (0.35f * _e731));
let _e770 = (_e736 > 0f);
phi_2113_ = _e770;
if _e770 {
let _e772 = (*p_10)[1u];
phi_2113_ = (_e772 < _e723);
}
let _e775 = phi_2113_;
if _e775 {
let _e776 = (*p_10);
param_280 = _e776;
param_281 = _e723;
let _e777 = shMirror_f((&param_280), (&param_281));
(*p_10) = _e777;
}
let _e778 = (*p_10);
let _e779 = (_e778 - _e766);
d_3 = _e779;
let _e780 = length(_e779);
let _e782 = (*p_10)[1u];
let _e787 = (max((_e782 - _e723), 0f) * (1f - (0.4f * _e727)));
let _e789 = (*p_10)[0u];
param_282 = 0.62f;
let _e795 = rot_f((&param_282));
let _e798 = given.uTime;
let _e801 = given.uTravel;
let _e805 = ((_e795 * (vec2<f32>((_e789 + 0.55f), 1f) / vec2((_e787 + 0.42f)))) + vec2<f32>(((_e798 * 0.0035f) + (_e801 * 0.006f)), 0f));
q_1 = _e805;
param_283 = (_e805 * vec2<f32>(0.9f, 1.6f));
let _e807 = noise_f((&param_283));
param_284 = (((_e805 * vec2<f32>(1.7f, 3f)) + vec2((5f * _e807))) + vec2<f32>(9f, 9f));
let _e813 = noise_f((&param_284));
let _e815 = q_1[0u];
let _e819 = q_1[1u];
param_285 = vec2<f32>(((_e815 * 0.9f) + _e807), ((_e819 * 4.2f) + (_e813 * 1.2f)));
let _e824 = noise_f((&param_285));
let _e825 = q_1[0u];
let _e827 = q_1[1u];
param_286 = vec2<f32>((_e825 * 1.7f), (((_e827 * 17f) + (_e807 * 2.6f)) + 3f));
let _e833 = noise_f((&param_286));
let _e834 = q_1[0u];
let _e837 = q_1[1u];
param_287 = vec2<f32>(((_e834 * 3.4f) + _e813), (((_e837 * 54f) + (_e813 * 5f)) + (_e807 * 4f)));
let _e844 = noise_f((&param_287));
let _e847 = given.uOwn[6i];
phi_6879_ = _e833;
phi_6878_ = _e824;
phi_6877_ = _e807;
if (_e847 > 0f) {
let _e849 = q_1[0u];
let _e851 = q_1[1u];
let _e861 = q_1[0u];
let _e869 = (0.5f + (0.5f * sin((((_e861 * 21f) + (6f * _e813)) + (3f * _e824)))));
param_288 = 0.15f;
param_289 = 0.85f;
param_290 = (((0.5f + (0.5f * sin(((((_e849 * 1.3f) + (_e851 * 15f)) + (2.4f * _e813)) + (1.6f * _e807))))) * (0.72f + (0.28f * _e869))) + (0.25f * (_e833 - 0.5f)));
let _e876 = shS_f((&param_288), (&param_289), (&param_290));
phi_6879_ = mix(_e833, (_e876 * (0.5f + (0.5f * _e869))), _e847);
phi_6878_ = mix(_e824, _e876, _e847);
phi_6877_ = mix(_e807, (0.25f + (0.6f * _e807)), _e847);
}
let _e886 = phi_6879_;
let _e888 = phi_6878_;
let _e890 = phi_6877_;
let _e892 = (0.45f * _e888);
param_291 = 0.2f;
param_292 = 0.85f;
param_293 = ((0.55f * _e890) + _e892);
let _e894 = shS_f((&param_291), (&param_292), (&param_293));
let _e901 = (_e894 * ((0.2f + _e892) + ((0.95f * _e886) * (0.35f + (0.9f * _e844)))));
let _e902 = (_e787 * 1.25f);
param_294 = _e902;
let _e903 = band_f((&param_294));
let _e905 = given.uEnergy;
let _e910 = given.uLow;
let _e917 = (((0.35f + ((0.5f * _e894) * _e910)) + (0.75f * _e901)) + ((_e901 * ((_e903 * _e905) * 2f)) * 0.8f));
param_295 = -0.12f;
param_296 = 0.85f;
param_297 = _e787;
let _e918 = shS_f((&param_295), (&param_296), (&param_297));
let _e925 = (*p_10)[0u];
param_298 = vec2<f32>(((_e925 * 0.6f) + 0.5f), (1f - clamp(_e902, 0f, 1f)));
let _e931 = piece_f((&param_298));
let _e932 = (*p_10)[0u];
param_299 = 0.83f;
param_300 = 0.4f;
param_301 = abs(_e932);
let _e934 = shS_f((&param_299), (&param_300), (&param_301));
let _e935 = (_e931 * _e934);
m_1 = _e935;
let _e936 = _e935.xyz;
let _e940 = m_1[3u];
let _e946 = ((mix(vec3<f32>(0.76f, 0.85f, 0.93f), vec3<f32>(0.125f, 0.27f, 0.48f), vec3(_e918)) + ((vec3<f32>(0.5f, 0.57f, 0.64f) * (_e917 - 0.4f)) * 0.55f)) + (((((_e936 * _e936) * 0.6f) + vec3((_e940 * 0.1f))) * _e901) * 0.4f));
let _e949 = given.uKind[0i];
let _e950 = (_e949 * _e949);
let _e953 = given.uKind[1i];
let _e954 = (_e953 * _e953);
let _e955 = (_e731 > 0f);
phi_6880_ = _e946;
if _e955 {
param_302 = -0.06f;
param_303 = 0.5f;
param_304 = _e787;
let _e958 = shS_f((&param_302), (&param_303), (&param_304));
phi_6880_ = mix(_e946, ((mix((_e954 * 1.15f), (_e950 * 0.2f), vec3(_e958)) * (0.45f + (0.8f * _e917))) + ((_e954 * 0.5f) * exp((_e780 * -4f)))), vec3(_e731));
}
let _e973 = phi_6880_;
let _e974 = (_e733 > 0f);
phi_6881_ = _e973;
if _e974 {
let _e975 = shPaper_f();
param_305 = 0.1f;
param_306 = 0.8f;
param_307 = _e787;
let _e978 = shS_f((&param_305), (&param_306), (&param_307));
phi_6881_ = mix(_e973, (_e975 * ((1.02f - (0.3f * _e901)) - (0.1f * _e978))), vec3(_e733));
}
let _e985 = phi_6881_;
param_308 = (_e741 + 0.012f);
param_309 = (_e741 - 0.05f);
param_310 = _e780;
let _e988 = shS_f((&param_308), (&param_309), (&param_310));
let _e1006 = given.uLevel;
let _e1010 = (1f - _e733);
param_311 = 0.028f;
param_312 = 0.006f;
param_313 = _e780;
let _e1016 = shS_f((&param_311), (&param_312), (&param_313));
let _e1019 = (((_e985 * (1f - (0.15f * _e988))) + ((((vec3<f32>(1f, 0.955f, 0.87f) * (((0.55f * exp((_e780 * -8.5f))) + (0.8f * exp((_e780 * -20f)))) + (2f * exp((_e780 * -62f))))) * (0.9f + (0.15f * _e1006))) * _e1010) * (1f - (0.45f * _e731)))) + ((vec3<f32>(1.8f, 1.764f, 1.674f) * _e1016) * _e1010));
let _e1021 = given.uTone;
let _e1022 = mix(1.25f, 0.8f, _e1021);
let _e1024 = (0.55f + (0.7f * _e905));
let _e1033 = (0.35f + (0.95f * (1f - exp((((-1.5f * _e901) - ((0.35f * _e910) * _e894)) - 0.15f)))));
let _e1035 = d_3[1u];
param_314 = 0i;
param_315 = 0.2f;
let _e1044 = shTint_f((&param_314), (&param_315));
param_316 = (_e780 - _e741);
param_317 = (0.0105f * _e1022);
param_318 = 0.055f;
let _e1047 = shIce_f((&param_316), (&param_317), (&param_318));
let _e1050 = given.uDrone;
let _e1056 = d_3[1u];
let _e1058 = d_3[0u];
let _e1060 = d_3[0u];
let _e1062 = (_e1056 - ((0.05f * _e1058) * _e1060));
let _e1063 = d_3[0u];
let _e1064 = abs(_e1063);
let _e1066 = (_e1064 - (_e741 * 1.06f));
let _e1067 = d_3[0u];
let _e1071 = given.uPad;
let _e1073 = (0.036f * mix(0.9f, 1.15f, _e1071));
let _e1077 = (0.014f * _e1022);
param_319 = (_e1066 - ((1.1f * _e1062) * _e1062));
param_320 = _e1077;
param_321 = 0.018f;
let _e1078 = shIce_f((&param_319), (&param_320), (&param_321));
let _e1080 = (-(_e1062) * _e1062);
param_322 = 0f;
param_323 = 0.03f;
param_324 = _e1066;
let _e1086 = shS_f((&param_322), (&param_323), (&param_324));
let _e1088 = max(_e1066, 0f);
param_325 = 1i;
param_326 = 0.16f;
let _e1097 = shTint_f((&param_325), (&param_326));
let _e1110 = d_3[1u];
param_327 = 3i;
param_328 = 0.18f;
let _e1117 = shTint_f((&param_327), (&param_328));
let _e1119 = (0.008f * _e1022);
param_329 = ((((_e1110 - _e741) - (sqrt((((_e1064 * _e1064) * 0.55f) + 0.006f)) - 0.0775f)) - (((0.9f * _e1064) * _e1064) * _e1064)) * 0.9f);
param_330 = _e1119;
param_331 = 0.026f;
let _e1120 = shIce_f((&param_329), (&param_330), (&param_331));
param_332 = -0.06f;
param_333 = 0.07f;
param_334 = _e1064;
let _e1127 = shS_f((&param_332), (&param_333), (&param_334));
let _e1130 = given.uPhrase;
let _e1135 = given.uCue;
let _e1140 = (*p_10)[0u];
let _e1144 = (0.015f + (0.004f * sin((_e1140 * 3f))));
param_335 = 2i;
param_336 = 0.18f;
let _e1145 = shTint_f((&param_335), (&param_336));
let _e1151 = given.uTexture;
param_337 = 0.04f;
param_338 = 0.3f;
param_339 = _e1064;
let _e1156 = shS_f((&param_337), (&param_338), (&param_339));
param_340 = 1.3f;
param_341 = 0.3f;
param_342 = _e1064;
let _e1161 = shS_f((&param_340), (&param_341), (&param_342));
let _e1171 = (*p_10);
let _e1175 = ((_e1171 - _e766) - vec2<f32>(0f, (_e741 * 3.36f)));
z = _e1175;
param_343 = ((_e741 * 1.25f) - length(_e1175));
param_344 = _e1119;
param_345 = 0.016f;
let _e1179 = shIce_f((&param_343), (&param_344), (&param_345));
let _e1181 = z[0u];
let _e1183 = z[1u];
param_346 = 0.95f;
param_347 = 0.35f;
param_348 = abs(atan2(_e1181, max(-(_e1183), 0.001f)));
let _e1188 = shS_f((&param_346), (&param_347), (&param_348));
param_349 = (_e780 - (_e741 * 2.09f));
param_350 = 0.011f;
param_351 = 0.05f;
let _e1199 = shIce_f((&param_349), (&param_350), (&param_351));
let _e1201 = given.uSpace;
param_352 = 0f;
param_353 = 0.5f;
let _e1205 = d_3[1u];
param_354 = _e1205;
let _e1206 = shS_f((&param_352), (&param_353), (&param_354));
let _e1211 = d_3[0u];
let _e1213 = d_3[0u];
let _e1218 = d_3[1u];
let _e1219 = abs(_e1218);
let _e1225 = given.uMic;
let _e1229 = (((((((((_e1044 * _e1047) * (0.24f + ((0.9f * _e1050) * _e1024))) * ((0.7f + ((0.3f * abs(_e1035)) / max(_e780, 0.001f))) * (0.5f + (0.9f * _e813)))) + (_e1097 * min(((((_e1078 * exp((_e1080 / (_e1073 * _e1073)))) * 1.5f) + (((vec3<f32>(0.198f, 0.209f, 0.22f) * _e1086) * exp((_e1088 * -11f))) * exp((_e1080 * 6944.4443f)))) * (select(0.08f, 0.45f, (_e1067 < 0f)) + ((2.3f * _e1071) * _e1024))), vec3<f32>(1.15f, 1.1f, 1.25f)))) + ((((_e1117 * _e1120) * exp(((-(_e1064) * _e1064) * 22.222221f))) * _e1127) * ((0.05f + ((1.25f * _e1130) * _e1024)) + (1.3f * _e1135)))) + ((((((_e1145 * exp((_e1080 / (_e1144 * _e1144)))) * (0.04f + ((0.85f * _e1151) * _e1024))) * _e1156) * (0.25f + (1.1f * _e813))) * _e1161) * (1f - (0.75f * exp(((-(_e1066) * _e1066) * 400f)))))) + ((_e1179 * _e1188) * ((0.1f + ((0.35f * _e1130) * _e1024)) + (2.4f * _e1135)))) + (_e1199 * ((0.03f + (0.1f * _e1201)) + ((0.35f * _e1135) * _e1206)))) + (((vec3<f32>(1f, 0.96f, 0.9f) * exp(((-(_e1211) * _e1213) * 4545.4546f))) * exp((_e1219 * -7f))) * (0.1f + (0.8f * _e1225))));
let _e1232 = given.uOwn[3i];
phi_6890_ = _e1229;
if (_e1232 > 0f) {
param_355 = 1i;
param_356 = 0.3f;
let _e1234 = shTint_f((&param_355), (&param_356));
param_357 = (_e780 - (_e741 * 0.46f));
param_358 = (0.006f * _e1022);
param_359 = 0.018f;
let _e1238 = shIce_f((&param_357), (&param_358), (&param_359));
param_360 = 2i;
param_361 = 0.3f;
let _e1244 = shTint_f((&param_360), (&param_361));
param_362 = (_e780 - (_e741 * 0.73f));
param_363 = (0.007f * _e1022);
param_364 = 0.02f;
let _e1248 = shIce_f((&param_362), (&param_363), (&param_364));
param_365 = 3i;
param_366 = 0.3f;
let _e1257 = shTint_f((&param_365), (&param_366));
param_367 = (_e780 - (_e741 * 1.36f));
param_368 = (0.009f * _e1022);
param_369 = 0.03f;
let _e1261 = shIce_f((&param_367), (&param_368), (&param_369));
param_370 = 0i;
param_371 = 0.3f;
let _e1267 = shTint_f((&param_370), (&param_371));
param_372 = (_e780 - (_e741 * 1.75f));
param_373 = (0.011f * _e1022);
param_374 = 0.04f;
let _e1271 = shIce_f((&param_372), (&param_373), (&param_374));
param_375 = 1i;
param_376 = 0.3f;
let _e1278 = shTint_f((&param_375), (&param_376));
param_377 = (_e780 - (_e741 * 2.6f));
param_378 = _e1077;
param_379 = 0.05f;
let _e1281 = shIce_f((&param_377), (&param_378), (&param_379));
phi_6890_ = ((_e1229 + ((((_e1234 * _e1238) * (0.1f + ((0.5f * _e1071) * _e1024))) + ((_e1244 * _e1248) * (0.14f + ((0.6f * _e1151) * _e1024)))) * _e1232)) + (((((_e1257 * _e1261) * (0.16f + ((0.7f * _e1130) * _e1024))) + ((_e1267 * _e1271) * (0.14f + ((0.4f * _e1050) * _e1024)))) + ((_e1278 * _e1281) * (0.12f + ((0.3f * _e1071) * _e1024)))) * _e1232));
}
let _e1291 = phi_6890_;
let _e1294 = given.uOwn[5i];
phi_6889_ = _e1291;
phi_6886_ = _e1019;
if (_e1294 < 0f) {
phi_6891_ = _e1291;
phi_6888_ = _e1019;
phi_6885_ = 0i;
loop {
let _e1297 = phi_6891_;
let _e1299 = phi_6888_;
let _e1301 = phi_6885_;
local_20 = _e1297;
local_21 = _e1299;
if (_e1301 < 2i) {
let _e1303 = f32(_e1301);
let _e1307 = (*p_10);
let _e1321 = length(((_e1307 - _e766) - vec2<f32>(((mix(-0.34f, -0.5f, _e722) + ((0.86f * _e1303) * _e722)) + ((0.5f * _e1303) * (1f - _e722))), (0.185f + (0.095f * _e1303)))));
let _e1322 = -(_e1294);
param_380 = (0.02f - (0.005f * _e1303));
param_381 = 0.005f;
param_382 = _e1321;
let _e1339 = shS_f((&param_380), (&param_381), (&param_382));
let _e1345 = shPaper_f();
let _e1349 = given.uKind[4i];
let _e1352 = given.uKind[3i];
let _e1354 = mix(_e1349, _e1352, vec3(_e1303));
param_383 = 0.022f;
param_384 = 0.018f;
param_385 = _e1321;
let _e1358 = shS_f((&param_383), (&param_384), (&param_385));
param_386 = (1i + (2i * _e1301));
param_387 = 0.3f;
let _e1364 = shTint_f((&param_386), (&param_387));
param_388 = (_e1321 - (_e741 * (0.78f - (0.26f * _e1303))));
param_389 = _e1119;
param_390 = 0.035f;
let _e1367 = shIce_f((&param_388), (&param_389), (&param_390));
local_19 = mix((_e1299 + (((vec3<f32>(1f, 0.955f, 0.87f) * (((0.22f * exp((_e1321 * -9f))) + (0.5f * exp((_e1321 * -24f)))) + (1.5f * exp((_e1321 * -80f))))) + vec3((1.6f * _e1339))) * (_e1322 * _e1010))), (((_e1345 * 0.5f) * _e1354) * _e1354), vec3(((_e1322 * _e733) * _e1358)));
if (_e1301 == 0i) {
phi_6934_ = _e1071;
} else {
phi_6934_ = _e1130;
}
let _e1371 = phi_6934_;
local_18 = (_e1297 + (((_e1364 * _e1322) * _e1367) * (0.3f + ((0.6f * _e1371) * _e1024))));
continue;
} else {
break;
}
continuing {
let _e1946 = local_18;
phi_6891_ = _e1946;
let _e1949 = local_19;
phi_6888_ = _e1949;
phi_6885_ = (_e1301 + 1i);
}
}
let _e1954 = local_20;
phi_6889_ = _e1954;
let _e1957 = local_21;
phi_6886_ = _e1957;
}
let _e1379 = phi_6889_;
let _e1381 = phi_6886_;
let _e1384 = (_e1381 + ((_e1379 * _e1033) * 0.85f));
phi_6897_ = _e1384;
if _e974 {
param_391 = _e1381;
param_392 = (min(_e1379, vec3<f32>(0.75f, 0.75f, 0.75f)) * ((0.25f + (0.3f * _e1033)) + (0.8f * _e886)));
let _e1391 = shInk_f((&param_391), (&param_392));
let _e1396 = given.uKind[4i];
param_393 = 0.034f;
param_394 = 0.031f;
param_395 = _e780;
let _e1399 = shS_f((&param_393), (&param_394), (&param_395));
param_396 = _e1294;
let _e1401 = shP_f((&param_396));
phi_6897_ = mix(mix(_e1384, _e1391, vec3(_e733)), ((_e1396 * _e1396) * 1.1f), vec3(((_e733 * _e1399) * (1f - _e1401))));
}
let _e1407 = phi_6897_;
phi_6898_ = _e1407;
if (_e1294 > 0f) {
let _e1413 = given.uKind[4i];
let _e1414 = (_e1413 * _e1413);
let _e1426 = given.uHits;
param_397 = _e1407;
param_398 = _e779;
param_399 = mix(0.03f, (0.62f * _e741), _e1294);
param_400 = _e721;
param_401 = (mix(vec3<f32>(1f, 0.96f, 0.9f), min((_e1414 / vec3(max(dot(_e1414, vec3<f32>(0.33f, 0.33f, 0.33f)), 0.05f))), vec3<f32>(2f, 2f, 2f)), vec3<f32>(0.6f, 0.6f, 0.6f)) * (((0.85f - (0.25f * _e731)) + (0.1f * _e1006)) + (0.2f * _e1426)));
let _e1430 = shDisc_f((&param_397), (&param_398), (&param_399), (&param_400), (&param_401));
phi_6898_ = _e1430;
}
let _e1432 = phi_6898_;
let _e1433 = (*p_10)[0u];
param_402 = vec2<f32>((_e1433 * 9f), 3f);
let _e1436 = noise_f((&param_402));
let _e1437 = (*p_10)[0u];
param_403 = vec2<f32>((_e1437 * 70f), 8f);
let _e1440 = noise_f((&param_403));
let _e1441 = (*p_10)[0u];
param_404 = vec2<f32>((_e1441 * 260f), 1f);
let _e1444 = noise_f((&param_404));
let _e1445 = d_3[0u];
let _e1446 = abs(_e1445);
let _e1452 = mix(vec3<f32>(0.24f, 0.29f, 0.36f), vec3<f32>(0.75f, 0.73f, 0.7f), vec3((exp((_e1446 * -5f)) * 0.55f)));
phi_6899_ = _e1452;
if _e955 {
phi_6899_ = mix(_e1452, ((_e954 * 0.1f) + (_e950 * 0.03f)), vec3(_e731));
}
let _e1459 = phi_6899_;
phi_6907_ = _e1459;
if _e974 {
phi_6907_ = mix(_e1459, vec3<f32>(0.62f, 0.64f, 0.66f), vec3(_e733));
}
let _e1463 = phi_6907_;
let _e1466 = given.uOwn[2i];
phi_6902_ = _e1432;
if (_e1466 > 0f) {
let _e1473 = shPaper_f();
param_405 = _e1432;
let _e1480 = (*p_10);
param_406 = _e1480;
param_407 = mix(mix(vec3<f32>(0.6f, 0.68f, 0.78f), mix((_e954 * 0.55f), (_e950 * 0.3f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e731)), (_e1473 * 0.72f), vec3(_e733));
param_408 = (vec3<f32>(0.42f, 0.38f, 0.32f) * (1f - (0.75f * _e731)));
param_409 = _e721;
let _e1481 = shPeaks_f((&param_405), (&param_406), (&param_407), (&param_408), (&param_409));
phi_6902_ = _e1481;
}
let _e1483 = phi_6902_;
let _e1485 = (*p_10)[0u];
param_410 = vec2<f32>(((_e1485 * 2.2f) + 4f), 0.5f);
let _e1489 = noise_f((&param_410));
let _e1493 = (-1f / _e720);
let _e1494 = (*p_10)[1u];
param_411 = _e721;
param_412 = _e1493;
param_413 = (_e1494 - ((_e723 + 0.01f) + (0.016f * _e1489)));
let _e1496 = shS_f((&param_411), (&param_412), (&param_413));
let _e1497 = (1f - _e738);
param_414 = _e1466;
let _e1499 = shP_f((&param_414));
param_415 = 0.35f;
param_416 = 0.8f;
param_417 = _e1436;
let _e1504 = shS_f((&param_415), (&param_416), (&param_417));
let _e1514 = (*p_10)[1u];
param_418 = _e721;
param_419 = _e1493;
param_420 = (_e1514 - ((_e723 + ((0.004f + (0.016f * _e1504)) * (0.6f + (0.4f * _e1440)))) + (0.003f * _e1444)));
let _e1516 = shS_f((&param_418), (&param_419), (&param_420));
let _e1520 = mix(mix(_e1483, mix(_e1432, _e1463, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((_e1496 * _e1497) * (1f - _e1499)))), (_e1463 * 0.75f), vec3(((0.85f * _e1516) * _e1497)));
let _e1522 = e_2[1u];
phi_6923_ = _e1520;
if (_e1522 < ((_e723 + 0.004f) + (0.05f * _e738))) {
let _e1527 = (*p_10)[0u];
(*p_10) = _e754;
let _e1528 = (*p_10)[1u];
let _e1530 = max((_e723 - _e1528), 0f);
let _e1531 = (_e1530 + 0.004f);
let _e1532 = (0.06f / _e1531);
let _e1533 = (*p_10)[0u];
let _e1537 = vec2<f32>((((_e1533 - 0.1f) * _e1532) * 6f), _e1532);
param_421 = ((_e1537 * vec2<f32>(1.1f, 2.2f)) + vec2<f32>(3f, 3f));
let _e1540 = noise_f((&param_421));
param_422 = (_e1537 * vec2<f32>(3.1f, 7f));
let _e1543 = noise_f((&param_422));
let _e1545 = ((_e1540 * 0.6f) + (_e1543 * 0.4f));
let _e1546 = d_3[0u];
let _e1547 = abs(_e1546);
let _e1550 = exp((_e1547 * -2.6f));
param_423 = 0.19f;
param_424 = 0f;
param_425 = _e1531;
let _e1551 = shS_f((&param_423), (&param_424), (&param_425));
let _e1560 = (-0.004f - _e1530);
let _e1564 = ((mix(vec3<f32>(0.5f, 0.64f, 0.82f), vec3<f32>(0.92f, 0.98f, 1.04f), vec3(_e1551)) * (0.78f + (0.4f * _e1545))) + (((vec3<f32>(0.75f, 0.72f, 0.6675f) * _e1550) * (0.2f + _e1545)) * exp((_e1560 * 3f))));
let _e1565 = (*p_10)[0u];
let _e1567 = ((_e1565 + 0.16f) * _e1532);
let _e1568 = (_e1567 * 46f);
let _e1571 = (*p_10)[0u];
let _e1577 = (((2.76f / _e1531) * _e721) * (1f + ((0.6f * abs((_e1571 + 0.16f))) / _e1531)));
let _e1582 = ((_e1532 / _e1531) * _e721);
let _e1583 = floor(_e1568);
param_426 = _e1583;
let _e1586 = hash11_f((&param_426));
param_427 = vec2<f32>((_e1583 * 7.3f), ((1.8f / _e1531) + (97f * _e1586)));
let _e1590 = noise_f((&param_427));
param_428 = vec2<f32>((_e1567 * 414f), (9.599999f / _e1531));
let _e1595 = noise_f((&param_428));
param_429 = 1.4f;
param_430 = 0.6f;
param_431 = (160f * _e1582);
let _e1597 = shS_f((&param_429), (&param_430), (&param_431));
param_432 = (0.26f + _e1577);
param_433 = 0.02f;
param_434 = abs((fract(_e1568) - 0.5f));
let _e1602 = shS_f((&param_432), (&param_433), (&param_434));
param_435 = 0.45f;
param_436 = 0.75f;
param_437 = (((_e1590 * 0.45f) + (mix(0.5f, _e1595, _e1597) * 0.55f)) + (0.7f * (0.5f - _e1545)));
let _e1606 = shS_f((&param_435), (&param_436), (&param_437));
param_438 = 0.004f;
param_439 = 0.02f;
param_440 = _e1531;
let _e1608 = shS_f((&param_438), (&param_439), (&param_440));
param_441 = 0.12f;
param_442 = 0.45f;
param_443 = max(_e1577, (4f * _e1582));
let _e1612 = shS_f((&param_441), (&param_442), (&param_443));
let _e1613 = mix(((_e1602 * _e1606) * _e1608), 0.1f, _e1612);
let _e1618 = (*p_10)[0u];
let _e1619 = (*p_10)[1u];
param_444 = vec2<f32>(_e1618, (_e1619 * 1.6f));
param_445 = 60f;
param_446 = 5f;
let _e1622 = shDust_f((&param_444), (&param_445), (&param_446));
let _e1624 = given.uKeys;
let _e1637 = (mix((mix(_e1564, (_e1564 * vec3<f32>(0.5f, 0.49f, 0.48f)), vec3((0.7f * _e1613))) + (_e1622 * (0.15f + (2f * _e1624)))), (_e1432 * 0.98f), vec3((exp((_e1560 * 45f)) * 0.6f))) + ((_e1379 * 0.14f) * _e1033));
phi_6913_ = _e1637;
if _e955 {
let _e1645 = (*p_10)[0u];
let _e1646 = (*p_10)[1u];
param_447 = vec2<f32>(_e1645, (_e1646 * 1.6f));
param_448 = 60f;
param_449 = 5f;
let _e1649 = shDust_f((&param_447), (&param_448), (&param_449));
phi_6913_ = mix(_e1637, (((_e1637 * ((_e954 * 0.3f) + (_e950 * 0.14f))) * (0.5f + (1.2f * _e1550))) + ((_e1649 * _e1624) * 0.6f)), vec3(_e731));
}
let _e1656 = phi_6913_;
phi_6915_ = _e1656;
if _e974 {
let _e1657 = shPaper_f();
phi_6915_ = mix(_e1656, (_e1657 * ((0.8f + (0.22f * _e1545)) - (0.3f * _e1613))), vec3(_e733));
}
let _e1666 = phi_6915_;
phi_6919_ = _e1666;
if _e770 {
let _e1672 = (*p_10)[0u];
let _e1673 = (*p_10)[1u];
param_450 = vec2<f32>(_e1672, (_e1673 * 1.6f));
param_451 = 60f;
param_452 = 5f;
let _e1676 = shDust_f((&param_450), (&param_451), (&param_452));
param_453 = 0.01f;
param_454 = 0.05f;
param_455 = _e1531;
let _e1679 = shS_f((&param_453), (&param_454), (&param_455));
phi_6919_ = mix(_e1666, ((_e1520 * (0.6f + (0.34f * exp((_e1560 * 9f))))) + (((_e1676 * 2f) * _e1624) * _e1679)), vec3(_e736));
}
let _e1685 = phi_6919_;
let _e1686 = (*p_10)[1u];
param_456 = _e721;
param_457 = _e1493;
param_458 = (_e1686 - _e723);
let _e1688 = shS_f((&param_456), (&param_457), (&param_458));
let _e1690 = mix(_e1520, _e1685, vec3(_e1688));
phi_6926_ = _e1690;
if (_e738 > 0f) {
let _e1694 = given.uKind[2i];
let _e1700 = vec3(_e731);
let _e1705 = ((mix(vec3<f32>(0.9f, 0.9f, 0.9f), ((_e1694 * _e1694) * 1.9f), vec3<f32>(0.8f, 0.8f, 0.8f)) * mix(vec3<f32>(1f, 1f, 1f), ((_e954 * 0.6f) + vec3<f32>(0.12f, 0.12f, 0.12f)), _e1700)) * (1f + (0.6f * _e733)));
param_459 = ((_e1705 * 0.45f) + mix(vec3<f32>(0.42f, 0.42f, 0.42f), (_e954 * 0.45f), _e1700));
param_460 = _e754;
param_461 = (_e1705 * (0.85f + (0.25f * _e1050)));
param_462 = _e721;
let _e1713 = shDunes_f((&param_459), (&param_460), (&param_461), (&param_462));
let _e1714 = (*p_10)[1u];
param_463 = 0.05f;
param_464 = 0f;
param_465 = (_e1714 - _e723);
let _e1716 = shS_f((&param_463), (&param_464), (&param_465));
phi_6926_ = mix(_e1690, _e1713, vec3((_e738 * _e1716)));
}
let _e1721 = phi_6926_;
let _e1722 = e_2[1u];
let _e1723 = (_e1722 < _e723);
phi_3925_ = _e1723;
if _e1723 {
phi_3925_ = _e770;
}
let _e1725 = phi_3925_;
if _e1725 {
let _e1727 = e_2[1u];
phi_6920_ = vec2<f32>(_e1527, ((2f * _e723) - _e1727));
} else {
phi_6920_ = _e754;
}
let _e1731 = phi_6920_;
(*p_10) = _e1731;
phi_6923_ = _e1721;
}
let _e1733 = phi_6923_;
phi_6922_ = _e1733;
phi_6921_ = 0i;
loop {
let _e1735 = phi_6922_;
let _e1737 = phi_6921_;
local_17 = _e1735;
if (_e1737 < 8i) {
let _e1739 = f32(_e1737);
param_466 = (_e1739 + 3f);
let _e1741 = hash11_f((&param_466));
let _e1742 = (*p_10);
b_1 = (_e1742 - vec2<f32>((((mix(-0.2f, -0.6f, _e722) + (_e1739 * 0.019f)) + (0.013f * _e1741)) + (0.03f * step(4.5f, _e1739))), (_e723 - 0.004f)));
param_467 = ((_e1739 * 1.7f) + 8f);
let _e1756 = hash11_f((&param_467));
let _e1760 = b_1[1u];
let _e1761 = (_e1760 / (0.052f + (0.036f * _e1756)));
let _e1764 = ((_e1761 < -0.1f) || (_e1761 > 1.1f));
phi_4005_ = _e1764;
if !(_e1764) {
let _e1767 = b_1[0u];
phi_4005_ = (abs(_e1767) > 0.03f);
}
let _e1771 = phi_4005_;
if _e1771 {
phi_6939_ = _e1735;
continue;
}
let _e1772 = b_1[1u];
let _e1779 = b_1[0u];
b_1[0u] = (_e1779 + (0.0012f * sin(((_e1772 * 60f) + (_e1739 * 2f)))));
let _e1789 = b_1[0u];
let _e1793 = b_1[1u];
param_468 = vec2<f32>(((_e1789 * 200f) + (_e1739 * 9f)), (_e1793 * 190f));
let _e1796 = noise_f((&param_468));
let _e1800 = b_1[0u];
let _e1801 = b_1[1u];
let _e1803 = b_1[0u];
let _e1809 = b_1[1u];
param_469 = vec2<f32>((((_e1800 - ((_e1801 * 0.3f) * sign(_e1803))) * 520f) + _e1739), (_e1809 * 110f));
let _e1812 = noise_f((&param_469));
let _e1815 = b_1[0u];
param_470 = (1.5f / _e720);
param_471 = (-2f / _e720);
param_472 = (abs(_e1815) - (((0.015f * sqrt(clamp(((_e1761 * 1.6f) - 0.25f), 0f, 1f))) * clamp((1f - _e1761), 0f, 1f)) * (0.6f + (0.8f * _e1796))));
let _e1818 = shS_f((&param_470), (&param_471), (&param_472));
let _e1824 = (0.0013f * (1f - (0.8f * _e1761)));
let _e1825 = b_1[0u];
param_473 = _e721;
param_474 = 0f;
param_475 = (abs(_e1825) - _e1824);
let _e1828 = shS_f((&param_473), (&param_474), (&param_475));
let _e1840 = e_2[1u];
let _e1842 = clamp((_e723 - _e1840), 0f, 1f);
let _e1845 = e_2[1u];
param_476 = _e736;
let _e1848 = shP_f((&param_476));
phi_6939_ = mix(_e1735, vec3<f32>(0.085f, 0.1f, 0.13f), vec3((((max((_e1818 * (0.25f + (0.65f * _e1812))), (((_e1828 * step(0f, _e1761)) * step(_e1761, 0.95f)) * min(1f, (0.4f + (_e1824 / _e721))))) * 0.88f) * _e1497) * (1f - ((((_e1842 * 4f) * step(_e1845, _e723)) * _e1848) * 0.5f)))));
continue;
} else {
break;
}
continuing {
let _e1856 = phi_6939_;
phi_6922_ = _e1856;
phi_6921_ = (_e1737 + 1i);
}
}
let _e1858 = (*p_10)[0u];
let _e1864 = ((_e1858 + mix(0.1f, 0.3f, _e722)) + (0.05f * sin((_e798 * 0.043f))));
let _e1869 = (*p_10)[1u];
param_477 = -0.4f;
param_478 = -0.25f;
param_479 = ((_e1869 - _e723) - 0.315f);
let _e1872 = shS_f((&param_477), (&param_478), (&param_479));
param_480 = 0.32f;
param_481 = -0.05f;
let _e1874 = (*p_10)[1u];
param_482 = _e1874;
let _e1875 = shS_f((&param_480), (&param_481), (&param_482));
let _e1876 = ((exp(((-(_e1864) * _e1864) * 454.54547f)) * _e1872) * _e1875);
let _e1878 = given.uHigh;
let _e1881 = (*p_10)[1u];
let _e1883 = abs((_e1881 + 0.22f));
let _e1889 = (*p_10);
param_483 = _e1889;
param_484 = 46f;
param_485 = 1f;
let _e1890 = shDust_f((&param_483), (&param_484), (&param_485));
param_486 = 0.4f;
let _e1891 = rot_f((&param_486));
let _e1892 = (*p_10);
param_487 = (_e1891 * _e1892);
param_488 = 85f;
param_489 = 2f;
let _e1894 = shDust_f((&param_487), (&param_488), (&param_489));
let _e1898 = given.uHits;
let _e1903 = local_17;
param_490 = 4i;
param_491 = 0.1f;
let _e1905 = shTint_f((&param_490), (&param_491));
let _e1909 = ((_e1903 + ((_e1890 + _e1894) * ((((0.1f + (0.9f * _e1878)) * exp((_e1883 * -6f))) * 0.6f) + ((3.5f * _e1876) * _e1898)))) + (((_e1905 * _e1876) * _e1898) * 0.3f));
phi_6927_ = _e1909;
if (_e1466 < 0f) {
let _e1912 = vec3(_e731);
param_492 = _e1909;
param_493 = _e754;
param_494 = mix(vec3<f32>(0.05f, 0.052f, 0.055f), (_e954 * 0.03f), _e1912);
param_495 = mix(vec3<f32>(0.75f, 0.72f, 0.66f), ((_e954 * 1.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)), _e1912);
param_496 = _e721;
let _e1917 = shReeds_f((&param_492), (&param_493), (&param_494), (&param_495), (&param_496));
phi_6927_ = _e1917;
}
let _e1919 = phi_6927_;
phi_6928_ = _e1919;
if (_e847 < 0f) {
param_497 = _e754;
let _e1922 = shFlakes_f((&param_497));
phi_6928_ = (_e1919 + (mix(mix(vec3<f32>(0.55f, 0.57f, 0.6f), ((_e954 * 0.6f) + vec3<f32>(0.12f, 0.12f, 0.12f)), vec3(_e731)), (vec3<f32>(0.3f, 0.3f, 0.3f) - (_e1919 * 0.28f)), vec3(_e733)) * (-(_e847) * _e1922)));
}
let _e1935 = phi_6928_;
return _e1935;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_498: vec2<f32>;
var param_499: vec2<f32>;
var param_500: vec3<f32>;
var param_501: vec2<f32>;
var param_502: vec3<f32>;
var phi_7012_: vec3<f32>;
var phi_7013_: vec3<f32>;
let _e494 = given.uVar;
if (_e494 < 0.5f) {
let _e496 = (*p_11);
param_498 = _e496;
let _e497 = shDay_f((&param_498));
phi_7012_ = _e497;
} else {
let _e498 = (*p_11);
param_499 = _e498;
let _e499 = shNight_f((&param_499));
phi_7012_ = _e499;
}
let _e501 = phi_7012_;
let _e504 = given.uOwn[7i];
phi_7013_ = _e501;
if (_e504 != 0f) {
param_500 = _e501;
let _e506 = (*p_11);
param_501 = _e506;
let _e507 = shDrawn_f((&param_500), (&param_501));
phi_7013_ = _e507;
}
let _e509 = phi_7013_;
param_502 = _e509;
let _e510 = screenOf_f((&param_502));
return _e510;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_503: f32;
var phi_7014_: f32;
let _e491 = given.uStand[0u];
param_503 = _e491;
let _e492 = rot_f((&param_503));
let _e493 = (*p_12);
(*p_12) = (_e492 * _e493);
let _e497 = given.uBend[0u];
if (_e497 > 1.5f) {
let _e499 = (6.2831855f / _e497);
let _e500 = (*p_12);
let _e501 = length(_e500);
if (_e501 > 0.00001f) {
let _e504 = (*p_12)[1u];
let _e506 = (*p_12)[0u];
phi_7014_ = atan2(_e504, _e506);
} else {
phi_7014_ = 0f;
}
let _e509 = phi_7014_;
let _e516 = abs(((_e509 - (floor((_e509 / _e499)) * _e499)) - (3.1415927f / _e497)));
(*p_12) = (vec2<f32>(cos(_e516), sin(_e516)) * _e501);
}
let _e523 = given.uBend[1u];
let _e525 = (*p_12);
let _e526 = (*p_12);
let _e531 = (*p_12);
(*p_12) = (_e531 * max(0.2f, (1f + ((0.55f * _e523) * dot(_e525, _e526)))));
let _e535 = given.uBend[2u];
let _e538 = (*p_12)[1u];
let _e541 = given.uTime;
let _e545 = (*p_12)[1u];
let _e553 = (*p_12)[0u];
let _e558 = (*p_12)[0u];
let _e567 = (*p_12);
(*p_12) = (_e567 + (vec2<f32>((sin(((_e538 * 9f) + (_e541 * 0.53f))) + (0.6f * sin(((_e545 * 21f) - (_e541 * 0.71f))))), (sin(((_e553 * 8f) - (_e541 * 0.47f))) + (0.6f * sin(((_e558 * 19f) + (_e541 * 0.67f)))))) * (0.02f * _e535)));
let _e569 = (*p_12);
let _e572 = given.uStand[3u];
let _e576 = given.uStand;
return ((_e569 / vec2(_e572)) + _e576.yz);
}
fn main_1() {
var param_504: vec2<f32>;
var param_505: vec2<f32>;
var param_506: vec3<f32>;
var param_507: vec2<f32>;
var param_508: vec3<f32>;
var param_509: f32;
var param_510: vec3<f32>;
var param_511: vec2<f32>;
var phi_6856_: vec2<f32>;
var phi_6857_: vec3<f32>;
let _e496 = gl_FragCoord_1[0u];
let _e499 = given.uRes[1u];
let _e501 = gl_FragCoord_1[1u];
let _e503 = gl_FragCoord_1;
let _e508 = vec4<f32>(_e496, (_e499 - _e501), _e503.z, _e503.w).xy;
let _e510 = given.uRes;
let _e514 = ((_e508 - (_e510 * 0.5f)) / vec2(_e499));
let _e516 = given.uSize;
let _e519 = (_e514 / vec2((0.5f + _e516)));
let _e521 = given.uWorld;
let _e522 = (_e521 > 0.5f);
phi_6856_ = _e519;
if _e522 {
param_504 = _e519;
let _e523 = worldStand_f((&param_504));
phi_6856_ = _e523;
}
let _e525 = phi_6856_;
param_505 = _e525;
let _e526 = render_f((&param_505));
let _e527 = max(_e526, vec3<f32>(0f, 0f, 0f));
phi_6857_ = _e527;
if _e522 {
param_506 = _e527;
param_507 = _e514;
let _e528 = worldColour_f((&param_506), (&param_507));
phi_6857_ = _e528;
}
let _e530 = phi_6857_;
param_508 = _e530;
let _e532 = given.uHue;
param_509 = _e532;
let _e533 = hueShift_f((&param_508), (&param_509));
param_510 = _e533;
let _e534 = grade_f((&param_510));
let _e536 = given.uTime;
param_511 = (_e508 + vec2((fract(_e536) * 91.7f)));
let _e541 = hash21_f((&param_511));
let _e546 = clamp((_e534 + vec3(((_e541 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e546.x, _e546.y, _e546.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
