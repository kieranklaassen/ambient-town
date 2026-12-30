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
var<private> cnT: array<vec3<f32>, 5>;
var<private> cnF: vec3<f32>;
var<private> cnRt: vec3<f32>;
var<private> cnV: vec3<f32>;
var<private> cnSP: f32;
var<private> cnW: f32;
var<private> cnRi: f32;
var<private> cnL: vec3<f32>;
var<private> cnI: f32;
var<private> cnBend: f32;
var<private> cnHit: f32;
var<private> cnLamp: vec3<f32>;
var<private> cnHgt: f32;
var<private> cnGap: f32;
var<private> cnSz: f32;
var<private> cnH: f32;
var<private> cnLv: array<f32, 5>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e486 = (*p);
(*p) = fract((_e486 * vec2<f32>(105.354f, 406.228f)));
let _e489 = (*p);
let _e490 = (*p);
let _e493 = (*p);
(*p) = (_e493 + vec2(dot(_e489, (_e490 + vec2<f32>(47.04f, 47.04f)))));
let _e497 = (*p)[0u];
let _e499 = (*p)[1u];
return fract((_e497 * _e499));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e486 = (*c);
let _e494 = (*c)[2u];
let _e498 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e486.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e498)) * _e494);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e488 = (*c_1);
let _e493 = (*c_1);
let _e499 = (*c_1)[2u];
let _e501 = (*c_1)[1u];
let _e504 = mix(vec4<f32>(_e488.z, _e488.y, -1f, 0.6666667f), vec4<f32>(_e493.y, _e493.z, 0f, -0.33333334f), vec4(step(_e499, _e501)));
q = _e504;
let _e507 = (*c_1)[0u];
let _e512 = (*c_1)[0u];
let _e517 = q[0u];
let _e518 = (*c_1)[0u];
r = mix(vec4<f32>(_e504.x, _e504.y, _e504.w, _e507), vec4<f32>(_e512, _e504.y, _e504.z, _e504.x), vec4(step(_e517, _e518)));
let _e523 = r[0u];
let _e525 = r[3u];
let _e527 = r[1u];
let _e529 = (_e523 - min(_e525, _e527));
let _e531 = r[2u];
let _e532 = r[3u];
let _e533 = r[1u];
let _e540 = r[0u];
let _e543 = r[0u];
return vec3<f32>(abs((_e531 + ((_e532 - _e533) / ((6f * _e529) + 0.000001f)))), (_e529 / (_e540 + 0.000001f)), _e543);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7294_: bool;
let _e490 = given.uCalm;
let _e491 = (_e490 <= 0f);
phi_7294_ = _e491;
if _e491 {
let _e493 = given.uPull;
phi_7294_ = (_e493 <= 0f);
}
let _e496 = phi_7294_;
if _e496 {
let _e497 = (*c_2);
return _e497;
}
let _e498 = (*c_2);
param = _e498;
let _e499 = gradeToHsv_f((&param));
h = _e499;
let _e501 = given.uArcMid;
let _e503 = given.uArcWide;
let _e505 = h[0u];
let _e513 = h[1u];
let _e516 = h[2u];
param_1 = vec3<f32>(fract((_e501 + (_e503 * sin((6.2831855f * (_e505 - 0.32f)))))), (_e513 * 0.9f), _e516);
let _e518 = gradeToRgb_f((&param_1));
let _e519 = (*c_2);
let _e521 = given.uPull;
(*c_2) = mix(_e519, _e518, vec3(_e521));
let _e524 = (*c_2);
let _e526 = (*c_2);
(*c_2) = mix(_e526, vec3(dot(_e524, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e490));
let _e530 = min(_e490, 0.5f);
let _e531 = (*c_2);
return ((_e531 * (1f - (0.2f * _e530))) + vec3((0.024f * _e530)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e487 = (*turn);
let _e488 = (_e487 * 6.2831855f);
let _e489 = cos(_e488);
let _e490 = (*c_3);
let _e492 = (*c_3);
let _e497 = (*c_3);
return (((_e490 * _e489) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e492) * sin(_e488))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e497)) * (1f - _e489)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e486 = (*c_4);
return dot(_e486, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7900_: f32;
var phi_7901_: vec3<f32>;
var phi_7902_: f32;
let _e490 = (*c_5);
let _e494 = given.uTouch[0u];
(*c_5) = (min(_e490, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e494)));
let _e498 = (*c_5);
let _e501 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e498, vec3((1f + (select(1.1f, 0.7f, (_e501 < 0f)) * _e501)))), vec3<f32>(0f, 0f, 0f));
let _e509 = (*c_5);
param_2 = _e509;
let _e510 = worldLight_f((&param_2));
let _e513 = given.uTouch[3u];
phi_7900_ = _e510;
if (_e513 > 0f) {
let _e515 = (*c_5);
(*c_5) = max((_e515 + vec3((_e513 * (1f - (2f * min(_e510, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e523 = (*c_5);
param_3 = _e523;
let _e524 = worldLight_f((&param_3));
phi_7900_ = _e524;
}
let _e526 = phi_7900_;
let _e528 = given.uToned;
if (_e528 > 0f) {
let _e530 = clamp(_e526, 0f, 1f);
if (_e530 < 0.5f) {
let _e534 = given.uTones[0i];
let _e537 = given.uTones[1i];
phi_7901_ = mix(_e534, _e537, vec3(smoothstep(0f, 0.5f, _e530)));
} else {
let _e543 = given.uTones[1i];
let _e546 = given.uTones[2i];
phi_7901_ = mix(_e543, _e546, vec3(smoothstep(0.5f, 1f, _e530)));
}
let _e551 = phi_7901_;
let _e552 = (*c_5);
(*c_5) = mix(_e552, _e551, vec3(_e528));
}
let _e555 = (*c_5);
param_4 = _e555;
let _e556 = worldLight_f((&param_4));
let _e558 = (*c_5);
let _e561 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e556), _e558, vec3((1f + (select(1.2f, 1f, (_e561 < 0f)) * _e561)))), vec3<f32>(0f, 0f, 0f));
let _e571 = given.uMist[3u];
if (_e571 > 0f) {
let _e574 = (*p_1)[1u];
let _e576 = clamp((0.5f + _e574), 0f, 1f);
let _e578 = given.uMistFrom;
if (_e578 < 0f) {
phi_7902_ = mix(1f, (1f - _e576), -(_e578));
} else {
phi_7902_ = mix(1f, _e576, _e578);
}
let _e585 = phi_7902_;
let _e586 = (*c_5);
let _e588 = given.uMist;
(*c_5) = mix(_e586, _e588.xyz, vec3(clamp((_e571 * mix(1f, (1.4f * _e585), abs(_e578))), 0f, 1f)));
}
let _e597 = (*c_5);
let _e599 = given.uEdge;
let _e600 = (*p_1);
return (_e597 * (1f - (_e599 * smoothstep(0.3f, 1.05f, length((_e600 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e486 = (*light);
(*light) = max(_e486, vec3<f32>(0f, 0f, 0f));
let _e488 = (*light);
let _e489 = (*light);
let _e493 = (*light);
(*light) = ((_e488 * (vec3<f32>(1f, 1f, 1f) + (_e489 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e493));
let _e496 = (*light);
return pow(_e496, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e486 = (*p_2);
(*p_2) = fract((_e486 * 0.1031f));
let _e489 = (*p_2);
let _e490 = (*p_2);
let _e494 = (*p_2);
(*p_2) = (_e494 + vec3(dot(_e489, (_e490.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e498 = (*p_2)[0u];
let _e500 = (*p_2)[1u];
let _e503 = (*p_2)[2u];
return fract(((_e498 + _e500) * _e503));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_5: vec3<f32>;
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
let _e495 = (*p_3);
let _e496 = floor(_e495);
let _e497 = (*p_3);
let _e498 = fract(_e497);
f = ((_e498 * _e498) * (vec3<f32>(3f, 3f, 3f) - (_e498 * 2f)));
param_5 = _e496;
let _e503 = hash31_f((&param_5));
param_6 = (_e496 + vec3<f32>(1f, 0f, 0f));
let _e505 = hash31_f((&param_6));
let _e507 = f[0u];
param_7 = (_e496 + vec3<f32>(0f, 1f, 0f));
let _e510 = hash31_f((&param_7));
param_8 = (_e496 + vec3<f32>(1f, 1f, 0f));
let _e512 = hash31_f((&param_8));
let _e513 = f[0u];
let _e516 = f[1u];
param_9 = (_e496 + vec3<f32>(0f, 0f, 1f));
let _e519 = hash31_f((&param_9));
param_10 = (_e496 + vec3<f32>(1f, 0f, 1f));
let _e521 = hash31_f((&param_10));
let _e522 = f[0u];
param_11 = (_e496 + vec3<f32>(0f, 1f, 1f));
let _e525 = hash31_f((&param_11));
param_12 = (_e496 + vec3<f32>(1f, 1f, 1f));
let _e527 = hash31_f((&param_12));
let _e528 = f[0u];
let _e530 = f[1u];
let _e533 = f[2u];
return mix(mix(mix(_e503, _e505, _e507), mix(_e510, _e512, _e513), _e516), mix(mix(_e519, _e521, _e522), mix(_e525, _e527, _e528), _e530), _e533);
}
fn cnWarm_f(e: ptr<function, f32>) -> vec3<f32> {
let _e486 = (*e);
(*e) = max(_e486, 0f);
let _e488 = (*e);
let _e489 = (*e);
let _e491 = (*e);
(*e) = ((_e488 * _e489) / (_e491 + 0.05f));
let _e494 = (*e);
let _e495 = (*e);
let _e498 = (_e494 / (1f + (_e495 * 0.25f)));
let _e507 = given.uTone;
return vec3<f32>(_e498, (_e498 * mix(0.4f, 0.66f, clamp(_e498, 0f, 1f))), ((_e498 * mix(0.12f, 0.33f, clamp((_e498 * 0.6f), 0f, 1f))) * (0.85f + (0.3f * _e507))));
}
fn cnS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e488 = (*x);
let _e489 = (*a);
let _e491 = (*b);
let _e492 = (*a);
(*x) = clamp(((_e488 - _e489) / (_e491 - _e492)), 0f, 1f);
let _e496 = (*x);
let _e497 = (*x);
let _e499 = (*x);
return ((_e496 * _e497) * (3f - (2f * _e499)));
}
fn cnBump_f(x_1: ptr<function, f32>) -> f32 {
let _e486 = (*x_1);
let _e488 = (*x_1);
return exp((-(_e486) * _e488));
}
fn cnTint_f(k: ptr<function, i32>, m: ptr<function, f32>) -> vec3<f32> {
let _e487 = (*k);
let _e489 = cnT[_e487];
let _e490 = (*m);
return mix(vec3<f32>(1f, 1f, 1f), _e489, vec3(clamp(_e490, 0f, 1f)));
}
fn noise_ff(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e491 = (*p_4);
let _e492 = floor(_e491);
let _e493 = (*p_4);
let _e494 = fract(_e493);
f_1 = ((_e494 * _e494) * (vec2<f32>(3f, 3f) - (_e494 * 2f)));
param_13 = _e492;
let _e499 = hash21_f((&param_13));
param_14 = (_e492 + vec2<f32>(1f, 0f));
let _e501 = hash21_f((&param_14));
let _e503 = f_1[0u];
param_15 = (_e492 + vec2<f32>(0f, 1f));
let _e506 = hash21_f((&param_15));
param_16 = (_e492 + vec2<f32>(1f, 1f));
let _e508 = hash21_f((&param_16));
let _e509 = f_1[0u];
let _e512 = f_1[1u];
return mix(mix(_e499, _e501, _e503), mix(_e506, _e508, _e509), _e512);
}
fn cnFlame_f(q_1: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec2<f32> {
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
let _e500 = (*q_1)[1u];
let _e501 = clamp(_e500, 0f, 1f);
let _e509 = (*q_1)[0u];
let _e511 = (abs(_e509) / (((0.46f * sqrt(_e501)) * pow((1f - _e501), 0.8f)) + 0.02f));
let _e512 = (*soft);
let _e514 = (*soft);
param_17 = (1f + _e512);
param_18 = (1f - _e514);
param_19 = _e511;
let _e516 = cnS_f((&param_17), (&param_18), (&param_19));
param_20 = -0.03f;
param_21 = 0.03f;
let _e517 = (*q_1)[1u];
param_22 = _e517;
let _e518 = cnS_f((&param_20), (&param_21), (&param_22));
param_23 = 1.02f;
param_24 = 0.96f;
let _e520 = (*q_1)[1u];
param_25 = _e520;
let _e521 = cnS_f((&param_23), (&param_24), (&param_25));
param_26 = 0f;
param_27 = 0.4f;
param_28 = _e501;
let _e523 = cnS_f((&param_26), (&param_27), (&param_28));
return vec2<f32>(((_e516 * _e518) * _e521), ((_e523 * (1f - (0.45f * _e501))) * (1f - (0.4f * min((_e511 * _e511), 1f)))));
}
fn cnWaver_f(s: ptr<function, f32>) -> f32 {
let _e487 = given.uTime;
let _e489 = (*s);
let _e495 = (*s);
return ((0.6f * sin(((_e487 * 1.31f) + (_e489 * 5.1f)))) + (0.4f * sin(((_e487 * 2.27f) + (_e495 * 9.7f)))));
}
fn cU_f(x_2: ptr<function, f32>) -> f32 {
let _e486 = (*x_2);
return max(_e486, 0f);
}
fn cnShade_f(p_5: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, far: ptr<function, f32>, c_6: ptr<function, vec3<f32>>, r_1: ptr<function, f32>) -> f32 {
var oc: vec3<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var phi_7470_: f32;
let _e494 = (*p_5);
let _e495 = (*c_6);
oc = (_e494 - _e495);
let _e499 = given.uOwn[5i];
if (_e499 > 0f) {
let _e502 = (1f - (0.65f * _e499));
let _e504 = oc[1u];
oc[1u] = (_e504 * _e502);
let _e507 = (*d)[1u];
(*d)[1u] = (_e507 * _e502);
let _e509 = (*d);
(*d) = normalize(_e509);
}
let _e511 = oc;
let _e512 = (*d);
let _e513 = dot(_e511, _e512);
let _e514 = -(_e513);
let _e521 = (*far);
if ((_e514 < 0f) || (_e514 > _e521)) {
phi_7470_ = 1f;
} else {
let _e526 = (*r_1);
param_29 = -0.035f;
param_30 = (0.03f + (_e513 * -0.12f));
param_31 = (sqrt(max((dot(_e511, _e511) - (_e514 * _e514)), 0f)) - _e526);
let _e528 = cnS_f((&param_29), (&param_30), (&param_31));
phi_7470_ = _e528;
}
let _e530 = phi_7470_;
return _e530;
}
fn cnArch_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var phi_7467_: f32;
let _e487 = (*q_2)[0u];
(*q_2)[0u] = (_e487 - 0.02f);
let _e490 = (*q_2)[1u];
let _e491 = cnSP;
if (_e490 < _e491) {
let _e493 = (*q_2)[0u];
let _e495 = cnW;
phi_7467_ = (abs(_e493) - _e495);
} else {
let _e497 = (*q_2)[0u];
let _e498 = (*q_2)[1u];
let _e499 = cnSP;
let _e501 = cnRi;
let _e505 = cnW;
phi_7467_ = (length(vec2<f32>(_e497, ((_e498 - _e499) * _e501))) - _e505);
}
let _e508 = phi_7467_;
return _e508;
}
fn cnDay_f(p_6: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, self_: ptr<function, i32>) -> vec3<f32> {
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: f32;
var phi_7483_: f32;
var phi_7484_: f32;
let _e497 = (*n);
let _e505 = (*p_6)[2u];
if (_e505 > -0.5f) {
let _e507 = (*p_6);
let _e508 = (*p_6)[2u];
param_32 = (_e507 + (vec3<f32>(-0.5f, 0.62f, -0.604f) * ((_e508 - -0.5f) * 1.6556292f))).xy;
let _e514 = cnArch_f((&param_32));
param_33 = 0.5f;
param_34 = -0.4f;
param_35 = _e514;
let _e515 = cnS_f((&param_33), (&param_34), (&param_35));
phi_7483_ = _e515;
} else {
phi_7483_ = 1f;
}
let _e517 = phi_7483_;
let _e518 = (*self_);
phi_7484_ = _e517;
if (_e518 != 1i) {
let _e520 = (*p_6);
param_36 = _e520;
param_37 = vec3<f32>(-0.5f, 0.62f, -0.604f);
param_38 = 9f;
param_39 = vec3<f32>(-0.16f, 0.38f, 0f);
param_40 = 0.4f;
let _e521 = cnShade_f((&param_36), (&param_37), (&param_38), (&param_39), (&param_40));
phi_7484_ = (_e517 * (0.25f + (0.75f * _e521)));
}
let _e526 = phi_7484_;
let _e534 = given.uLevel;
let _e540 = given.uOwn[3i];
return ((((mix(vec3<f32>(0.5f, 0.6f, 0.78f), vec3<f32>(0.95f, 0.97f, 1f), vec3(_e526)) * (0.22f + (0.78f * clamp(((dot(_e497, vec3<f32>(-0.5f, 0.62f, -0.604f)) * 0.8f) + 0.2f), 0f, 1f)))) * (0.3f + (0.7f * _e526))) * (0.5f + (0.25f * _e534))) * _e540);
}
fn cnNo_f(x_3: ptr<function, f32>) -> f32 {
let _e486 = (*x_3);
return clamp(floor(((_e486 * 1.5151515f) + 0.5f)), -1f, 2f);
}
fn cnLight_f(p_7: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, wrap: ptr<function, f32>, self_1: ptr<function, i32>) -> f32 {
var v: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var j: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: f32;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var phi_7471_: f32;
var phi_7476_: f32;
var phi_7474_: f32;
var phi_7473_: f32;
var phi_7480_: f32;
var phi_7478_: f32;
var phi_1266_: bool;
var phi_7482_: f32;
let _e526 = cnL;
let _e527 = (*p_7);
let _e528 = (_e526 - _e527);
let _e529 = dot(_e528, _e528);
let _e530 = sqrt(_e529);
let _e532 = (_e528 / vec3(_e530));
v = _e532;
let _e533 = (*n_1);
let _e535 = (*wrap);
let _e537 = (*wrap);
let _e545 = (clamp(((dot(_e533, _e532) + _e535) / (1f + _e537)), 0f, 1f) / ((_e529 * (0.65f + (0.35f * _e529))) + 0.06f));
let _e547 = (*p_7)[1u];
let _e549 = v[1u];
let _e550 = (*p_7);
let _e555 = (*self_1);
phi_7471_ = _e545;
if (_e555 != 1i) {
let _e557 = (*p_7);
param_41 = _e557;
param_42 = _e532;
param_43 = _e530;
param_44 = vec3<f32>(-0.16f, 0.48f, 0f);
param_45 = 0.5f;
let _e558 = cnShade_f((&param_41), (&param_42), (&param_43), (&param_44), (&param_45));
param_46 = 0.56f;
param_47 = 0.4f;
param_48 = (_e547 - (_e549 * dot((_e550 - vec3<f32>(-0.16f, 0.48f, 0f)), _e532)));
let _e559 = cnS_f((&param_46), (&param_47), (&param_48));
phi_7471_ = (_e545 * mix(1f, _e558, _e559));
}
let _e563 = phi_7471_;
let _e566 = given.uOwn[0i];
param_49 = -(_e566);
let _e568 = cU_f((&param_49));
let _e569 = (1f - _e568);
let _e570 = (*self_1);
phi_7476_ = _e563;
if (_e570 != 2i) {
let _e572 = (*p_7);
param_50 = _e572;
param_51 = _e532;
param_52 = _e530;
param_53 = vec3<f32>(-0.98f, 0.2f, 0.46f);
param_54 = 0.2f;
let _e573 = cnShade_f((&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
let _e576 = given.uOwn[1i];
param_55 = _e576;
let _e577 = cU_f((&param_55));
param_56 = (_e569 - _e577);
let _e579 = cU_f((&param_56));
phi_7476_ = (_e563 * mix(1f, _e573, _e579));
}
let _e583 = phi_7476_;
let _e584 = (*self_1);
phi_7480_ = _e583;
if ((_e584 != 3i) && (_e569 > 0f)) {
j = vec3<f32>(-0.5f, 0.32f, 1.08f);
phi_7473_ = _e569;
if (_e566 > 0f) {
let _e590 = (*p_7)[0u];
let _e592 = v[0u];
let _e594 = j[2u];
let _e596 = (*p_7)[2u];
let _e599 = v[2u];
let _e600 = v[2u];
param_57 = ((_e594 - _e596) / (_e599 + select(0.02f, -0.02f, (_e600 < 0f))));
let _e605 = cU_f((&param_57));
let _e609 = j[0u];
param_58 = ((_e590 + (_e592 * _e605)) - _e609);
let _e611 = cnNo_f((&param_58));
let _e613 = j[0u];
j[0u] = (_e613 + (0.66f * _e611));
phi_7474_ = _e569;
if (_e611 != 0f) {
phi_7474_ = _e566;
}
let _e617 = phi_7474_;
phi_7473_ = _e617;
}
let _e619 = phi_7473_;
param_59 = _e566;
let _e620 = cU_f((&param_59));
let _e623 = (*p_7);
param_60 = _e623;
param_61 = _e532;
param_62 = _e530;
let _e624 = j;
param_63 = _e624;
param_64 = (0.3f - (0.12f * _e620));
let _e625 = cnShade_f((&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
phi_7480_ = (_e583 * mix(1f, _e625, _e619));
}
let _e629 = phi_7480_;
let _e631 = (*p_7)[2u];
if (_e631 < -0.5f) {
let _e633 = (*p_7);
let _e634 = (*p_7)[2u];
let _e637 = v[2u];
param_65 = (_e633 + (_e532 * ((-0.5f - _e634) / max(_e637, 0.02f)))).xy;
let _e643 = cnArch_f((&param_65));
param_66 = 0.02f;
param_67 = -0.1f;
param_68 = _e643;
let _e644 = cnS_f((&param_66), (&param_67), (&param_68));
phi_7478_ = _e644;
} else {
phi_7478_ = 1f;
}
let _e646 = phi_7478_;
param_69 = -0.4f;
param_70 = -0.7f;
let _e648 = cnL[2u];
param_71 = _e648;
let _e649 = cnS_f((&param_69), (&param_70), (&param_71));
let _e651 = (_e629 * mix(_e646, 1f, _e649));
let _e652 = cnL[2u];
let _e653 = (_e652 < -0.5f);
phi_1266_ = _e653;
if _e653 {
let _e654 = (*p_7)[2u];
phi_1266_ = (_e654 > -0.5f);
}
let _e657 = phi_1266_;
phi_7482_ = _e651;
if _e657 {
let _e658 = (*p_7);
let _e659 = (*p_7)[2u];
let _e662 = v[2u];
param_72 = (_e658 + (_e532 * ((-0.5f - _e659) / min(_e662, -0.02f)))).xy;
let _e668 = cnArch_f((&param_72));
param_73 = 0.1f;
param_74 = -0.15f;
param_75 = _e668;
let _e669 = cnS_f((&param_73), (&param_74), (&param_75));
phi_7482_ = (_e651 * _e669);
}
let _e672 = phi_7482_;
return _e672;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e486 = (*a_1);
let _e487 = cos(_e486);
let _e488 = (*a_1);
let _e489 = sin(_e488);
return mat2x2<f32>(vec2<f32>(_e487, -(_e489)), vec2<f32>(_e489, _e487));
}
fn cnEgg_f(q_3: ptr<function, vec3<f32>>, r_2: ptr<function, vec3<f32>>) -> f32 {
let _e487 = (*q_3);
let _e488 = (*r_2);
let _e493 = (*r_2)[1u];
let _e495 = (*r_2)[2u];
return ((length((_e487 / _e488)) - 1f) * min(_e493, _e495));
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e488 = (*b_1);
let _e489 = (*a_2);
let _e492 = (*k_1);
let _e495 = clamp((0.5f + ((0.5f * (_e488 - _e489)) / _e492)), 0f, 1f);
let _e496 = (*b_1);
let _e497 = (*a_2);
let _e499 = (*k_1);
return (mix(_e496, _e497, _e495) - ((_e499 * _e495) * (1f - _e495)));
}
fn cnBot_f(c_7: ptr<function, vec2<f32>>, b_2: ptr<function, vec4<f32>>) -> f32 {
var param_76: f32;
var param_77: f32;
var param_78: f32;
let _e491 = (*c_7)[0u];
let _e493 = (*b_2)[0u];
let _e497 = (*c_7)[1u];
let _e499 = (*b_2)[1u];
let _e503 = (*b_2)[1u];
let _e511 = (*c_7)[0u];
let _e513 = (*b_2)[2u];
let _e515 = (*c_7)[1u];
let _e517 = (*b_2)[3u];
let _e521 = (*b_2)[3u];
param_76 = (length(max(vec2<f32>(((_e491 - _e493) + 0.1f), ((abs((_e497 - (_e499 * 0.5f))) - (_e503 * 0.5f)) + 0.1f)), vec2<f32>(0f, 0f))) - 0.1f);
param_77 = (length(max(vec2<f32>((_e511 - _e513), (abs((_e515 - (_e517 * 0.5f))) - (_e521 * 0.5f))), vec2<f32>(0f, 0f))) - 0.012f);
param_78 = 0.16f;
let _e528 = smin_f((&param_76), (&param_77), (&param_78));
return (_e528 + 0.004f);
}
fn cnMap_f(p_8: ptr<function, vec3<f32>>) -> vec2<f32> {
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var q_4: vec3<f32>;
var c_8: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: vec4<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var best: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec2<f32>;
var param_103: vec4<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: vec4<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var phi_7546_: f32;
var phi_7547_: f32;
var phi_7548_: f32;
var phi_7549_: f32;
var phi_7553_: f32;
var phi_7554_: f32;
var phi_7555_: f32;
var phi_7556_: f32;
var phi_7557_: f32;
var phi_7560_: vec2<f32>;
let _e524 = given.uOwn[5i];
param_79 = _e524;
let _e525 = cU_f((&param_79));
param_80 = -(_e524);
let _e527 = cU_f((&param_80));
let _e530 = given.uOwn[0i];
param_81 = -(_e530);
let _e532 = cU_f((&param_81));
let _e533 = (1f - _e532);
param_82 = _e530;
let _e534 = cU_f((&param_82));
let _e535 = (*p_8);
q_4 = (_e535 - vec3<f32>(-0.16f, 0.48f, 0f));
let _e538 = q_4[1u];
q_4[1u] = (_e538 * 1.1627907f);
let _e540 = q_4;
let _e543 = q_4[1u];
c_8 = vec2<f32>(length(_e540.xz), _e543);
let _e546 = c_8[1u];
let _e548 = c_8[0u];
if (_e546 > (-0.0408f * _e548)) {
let _e551 = c_8;
phi_7546_ = length((_e551 - vec2<f32>(0.4896f, -0.02f)));
} else {
let _e554 = c_8;
phi_7546_ = abs((length(_e554) - 0.49f));
}
let _e559 = phi_7546_;
let _e561 = c_8[0u];
let _e563 = c_8[1u];
param_83 = (_e559 - 0.017f);
param_84 = (length(vec2<f32>((_e561 - 0.19f), (_e563 + 0.5f))) - 0.04f);
param_85 = 0.05f;
let _e568 = smin_f((&param_83), (&param_84), (&param_85));
let _e569 = (_e568 * 0.86f);
let _e570 = (_e525 > 0f);
phi_7547_ = _e569;
if _e570 {
let _e571 = c_8[0u];
let _e573 = (*p_8)[1u];
param_86 = vec2<f32>(_e571, _e573);
param_87 = vec4<f32>(0.3f, 0.42f, 0.06f, 0.92f);
let _e575 = cnBot_f((&param_86), (&param_87));
phi_7547_ = mix(_e569, _e575, _e525);
}
let _e578 = phi_7547_;
let _e579 = (_e527 > 0f);
phi_7548_ = _e578;
if _e579 {
let _e580 = (*p_8);
param_88 = (_e580 + vec3<f32>(0.16f, -0.22f, 0f));
param_89 = vec3<f32>(0.56f, 0.23f, 0.46f);
let _e583 = cnEgg_f((&param_88), (&param_89));
param_90 = (_e580 - vec3<f32>(-0.12f, 0.59499997f, 0f));
param_91 = vec3<f32>(0.36f, 0.145f, 0.3f);
let _e585 = cnEgg_f((&param_90), (&param_91));
param_92 = (_e580 - vec3<f32>(-0.19f, 0.83f, 0.02f));
param_93 = vec3<f32>(0.2f, 0.1f, 0.18f);
let _e587 = cnEgg_f((&param_92), (&param_93));
phi_7548_ = mix(_e578, min(_e583, min(_e585, _e587)), _e527);
}
let _e592 = phi_7548_;
best = vec2<f32>(_e592, 1f);
let _e594 = (*p_8);
q_4 = (_e594 - vec3<f32>(-0.98f, 0.2f, 0.46f));
let _e598 = given.uOwn[1i];
param_94 = _e598;
let _e599 = cU_f((&param_94));
let _e601 = max((_e533 - _e599), 0.02f);
let _e602 = q_4[1u];
q_4[1u] = (((_e602 + 0.2f) / _e601) - 0.2f);
let _e606 = q_4;
let _e609 = (_e606.xz / vec2(_e601));
q_4[0u] = _e609.x;
q_4[2u] = _e609.y;
param_95 = 0.22f;
let _e614 = rot_f((&param_95));
let _e615 = q_4;
let _e617 = (_e614 * _e615.xy);
q_4[0u] = _e617.x;
q_4[1u] = _e617.y;
if _e570 {
param_96 = (-0.22f * _e525);
let _e621 = rot_f((&param_96));
let _e622 = q_4;
let _e624 = (_e621 * _e622.xy);
q_4[0u] = _e624.x;
q_4[1u] = _e624.y;
}
let _e627 = q_4;
param_97 = (length(_e627) - 0.2f);
param_98 = (length((_e627 - vec3<f32>(0f, 0.23f, 0f))) - 0.085f);
param_99 = 0.16f;
let _e633 = smin_f((&param_97), (&param_98), (&param_99));
if _e579 {
let _e634 = q_4;
param_100 = (_e634 + vec3<f32>(0f, 0.08f, 0f));
param_101 = vec3<f32>(0.26f, 0.12f, 0.2f);
let _e636 = cnEgg_f((&param_100), (&param_101));
phi_7549_ = mix(_e633, _e636, _e527);
} else {
let _e638 = q_4;
let _e641 = q_4[1u];
c_8 = vec2<f32>(length(_e638.xz), (_e641 - 0.3f));
let _e644 = c_8[1u];
let _e648 = c_8[1u];
c_8[1u] = (_e648 - (clamp((_e644 * 10f), 0f, 1f) * 0.1f));
let _e650 = c_8;
phi_7549_ = min(_e633, (length(_e650) - 0.011f));
}
let _e655 = phi_7549_;
phi_7553_ = _e655;
if _e570 {
let _e656 = q_4;
let _e659 = q_4[1u];
param_102 = vec2<f32>(length(_e656.xz), (_e659 + 0.2f));
param_103 = vec4<f32>(0.15f, 0.34f, 0.05f, 0.56f);
let _e662 = cnBot_f((&param_102), (&param_103));
phi_7553_ = mix(_e655, _e662, _e525);
}
let _e665 = phi_7553_;
let _e666 = (_e665 * _e601);
let _e668 = best[0u];
if (_e666 < _e668) {
best = vec2<f32>(_e666, 2f);
}
let _e671 = (*p_8);
q_4 = (_e671 - vec3<f32>(-0.5f, 0.42f, 1.08f));
phi_7555_ = 1f;
if (_e534 > 0f) {
let _e674 = q_4[0u];
param_104 = _e674;
let _e675 = cnNo_f((&param_104));
let _e677 = q_4[0u];
q_4[0u] = (_e677 - (0.66f * _e675));
let _e684 = q_4[2u];
q_4[2u] = (_e684 + (((0.1f * _e675) * _e675) - (0.1f * abs(_e675))));
if (_e675 == 0f) {
phi_7554_ = 1f;
} else {
phi_7554_ = (_e534 * (0.82f + (0.3f * fract(((_e675 * 0.618f) + 0.3f)))));
}
let _e694 = phi_7554_;
phi_7555_ = _e694;
}
let _e696 = phi_7555_;
let _e698 = (_e696 * max(_e533, 0.02f));
let _e699 = q_4[1u];
q_4[1u] = (((_e699 + 0.42f) / _e698) - 0.42f);
let _e703 = q_4;
let _e706 = (_e703.xz / vec2(_e698));
q_4[0u] = _e706.x;
q_4[2u] = _e706.y;
let _e709 = q_4;
let _e712 = q_4[1u];
let _e713 = vec2<f32>(length(_e709.xz), _e712);
c_8 = _e713;
let _e718 = c_8[0u];
let _e720 = c_8[1u];
let _e725 = c_8[1u];
param_105 = (length(((_e713 * vec2<f32>(1f, 0.84f)) - vec2<f32>(0f, -0.11f))) - 0.31f);
param_106 = max(((_e718 - 0.116f) - (0.35f * max((_e720 - 0.3f), 0f))), (abs((_e725 - 0.24f)) - 0.2f));
param_107 = 0.1f;
let _e730 = smin_f((&param_105), (&param_106), (&param_107));
let _e731 = q_4;
let _e736 = q_4[2u];
let _e741 = (min(_e730, (length(vec2<f32>((length((_e731.xy - vec2<f32>(-0.2f, 0.2f))) - 0.15f), _e736)) - 0.028f)) * 0.85f);
phi_7556_ = _e741;
if _e570 {
let _e742 = c_8[0u];
let _e743 = q_4[1u];
param_108 = vec2<f32>(_e742, (_e743 + 0.42f));
param_109 = vec4<f32>(0.21f, 0.66f, 0.055f, 1.16f);
let _e746 = cnBot_f((&param_108), (&param_109));
phi_7556_ = mix(_e741, _e746, _e525);
}
let _e749 = phi_7556_;
phi_7557_ = _e749;
if _e579 {
let _e750 = q_4;
param_110 = (_e750 + vec3<f32>(0f, 0.06f, 0f));
param_111 = vec3<f32>(0.42f, 0.46f, 0.36f);
let _e752 = cnEgg_f((&param_110), (&param_111));
phi_7557_ = mix(_e749, _e752, _e527);
}
let _e755 = phi_7557_;
let _e758 = (*p_8)[1u];
let _e760 = max((_e755 * _e698), -(_e758));
let _e761 = best[0u];
if (_e760 < _e761) {
phi_7560_ = vec2<f32>(_e760, 3f);
} else {
let _e764 = best;
phi_7560_ = _e764;
}
let _e766 = phi_7560_;
return _e766;
}
fn cnThing_f(pos: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, id: ptr<function, i32>) -> vec4<f32> {
var n_2: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: i32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: i32;
var w: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: i32;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: i32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var phi_7566_: vec3<f32>;
var phi_7575_: f32;
var phi_7565_: vec3<f32>;
var phi_7563_: vec3<f32>;
var phi_7561_: f32;
var phi_7572_: vec3<f32>;
var phi_7569_: vec3<f32>;
var phi_7570_: vec3<f32>;
let _e529 = (*pos);
param_112 = (_e529 + vec3<f32>(0.0015f, -0.0015f, -0.0015f));
let _e531 = cnMap_f((&param_112));
let _e534 = (*pos);
param_113 = (_e534 + vec3<f32>(-0.0015f, -0.0015f, 0.0015f));
let _e536 = cnMap_f((&param_113));
let _e540 = (*pos);
param_114 = (_e540 + vec3<f32>(-0.0015f, 0.0015f, -0.0015f));
let _e542 = cnMap_f((&param_114));
let _e546 = (*pos);
param_115 = (_e546 + vec3<f32>(0.0015f, 0.0015f, 0.0015f));
let _e548 = cnMap_f((&param_115));
let _e553 = normalize((((((vec3<f32>(0.0015f, -0.0015f, -0.0015f) * _e531.x) + (vec3<f32>(-0.0015f, -0.0015f, 0.0015f) * _e536.x)) + (vec3<f32>(-0.0015f, 0.0015f, -0.0015f) * _e542.x)) + (vec3<f32>(0.0015f, 0.0015f, 0.0015f) * _e548.x)) + vec3<f32>(0.000000001f, 0.000000001f, 0.000000001f)));
n_2 = _e553;
let _e554 = cnL;
let _e555 = (*pos);
let _e556 = (_e554 - _e555);
let _e557 = cnI;
let _e560 = (_e557 / (dot(_e556, _e556) + 0.06f));
let _e562 = (*id);
if (_e562 == 1i) {
let _e564 = (*pos);
param_116 = (_e564 * 14f);
let _e566 = noise_f((&param_116));
let _e570 = (*pos)[1u];
param_117 = vec2<f32>((_e570 * 60f), 1f);
let _e573 = noise_ff((&param_117));
let _e578 = given.uDrone;
param_118 = 0i;
param_119 = (0.45f * _e578);
let _e580 = cnTint_f((&param_118), (&param_119));
param_120 = 0.02f;
param_121 = 0.5f;
let _e581 = (*pos)[1u];
param_122 = _e581;
let _e582 = cnS_f((&param_120), (&param_121), (&param_122));
let _e586 = (*pos)[0u];
let _e588 = cnL[0u];
param_123 = (((_e586 - _e588) + 0.06f) * 2f);
let _e592 = cnBump_f((&param_123));
phi_7575_ = 0.6f;
phi_7565_ = (vec3<f32>(0.7f, 0.62f, 0.5f) * ((0.85f + (0.1f * _e566)) + (0.1f * _e573)));
phi_7563_ = _e580;
phi_7561_ = (((0.32f * pow(_e582, 4f)) * _e592) * (0.35f + (0.65f * _e578)));
} else {
let _e597 = (*id);
if (_e597 == 2i) {
let _e599 = (*pos);
param_124 = (_e599 * 4f);
let _e601 = noise_f((&param_124));
param_125 = 0.35f;
param_126 = 0.75f;
param_127 = _e601;
let _e602 = cnS_f((&param_125), (&param_126), (&param_127));
phi_7566_ = mix(vec3<f32>(0.5f, 0.36f, 0.1f), vec3<f32>(0.45f, 0.16f, 0.07f), vec3(_e602));
} else {
let _e605 = (*pos);
param_128 = (_e605 * 9f);
let _e607 = noise_f((&param_128));
phi_7566_ = (vec3<f32>(0.32f, 0.16f, 0.09f) * (0.7f + (0.5f * _e607)));
}
let _e612 = phi_7566_;
phi_7575_ = 0.2f;
phi_7565_ = _e612;
phi_7563_ = vec3<f32>(1f, 1f, 1f);
phi_7561_ = 0f;
}
let _e614 = phi_7575_;
let _e616 = phi_7565_;
let _e618 = phi_7563_;
let _e620 = phi_7561_;
let _e621 = (*pos);
param_129 = (_e621 + (_e553 * 0.006f));
param_130 = _e553;
param_131 = 0.06f;
let _e624 = (*id);
param_132 = _e624;
let _e625 = cnLight_f((&param_129), (&param_130), (&param_131), (&param_132));
let _e626 = cnI;
let _e627 = (_e625 * _e626);
let _e629 = (*pos)[2u];
let _e632 = (*pos)[0u];
let _e634 = cnL[0u];
w = vec2<f32>((1.45f - _e629), (_e632 - _e634));
let _e638 = n_2[2u];
let _e644 = w[0u];
let _e645 = w[0u];
let _e650 = n_2[1u];
let _e655 = (*pos)[0u];
param_133 = -0.1f;
param_134 = 0.75f;
param_135 = (_e655 - -0.16f);
let _e657 = cnS_f((&param_133), (&param_134), (&param_135));
let _e660 = w[1u];
let _e661 = w[1u];
param_136 = _e627;
let _e666 = cnWarm_f((&param_136));
param_137 = ((_e560 * _e620) * 1.6f);
let _e669 = cnWarm_f((&param_137));
let _e672 = cnI;
param_138 = ((((0.1f * clamp((0.1f + (0.9f * _e638)), 0f, 1f)) / (0.5f + (_e644 * _e645))) + (((0.11f * clamp((0.5f - (0.5f * _e650)), 0f, 1f)) * _e657) / (0.4f + (_e660 * _e661)))) * _e672);
let _e674 = cnWarm_f((&param_138));
let _e676 = cnI;
let _e678 = n_2[1u];
let _e682 = (((_e666 + (_e669 * vec3<f32>(1f, 0.5f, 0.24f))) + _e674) + ((vec3<f32>(0.007f, 0.0036f, 0.002f) * _e676) * (0.6f + (0.4f * _e678))));
let _e683 = (*rd);
let _e694 = (*rd);
let _e702 = given.uOwn[5i];
phi_7572_ = _e618;
phi_7569_ = _e616;
if (_e702 != 0f) {
let _e704 = (*id);
param_139 = (_e704 - 1i);
param_140 = 0.6f;
let _e706 = cnTint_f((&param_139), (&param_140));
let _e710 = (*pos);
param_141 = (_e710 * 9f);
let _e712 = noise_f((&param_141));
let _e715 = (*pos);
param_142 = (_e715 * 31f);
let _e717 = noise_f((&param_142));
param_143 = -(_e702);
let _e722 = cU_f((&param_143));
phi_7572_ = mix(_e618, _e706, vec3(abs(_e702)));
phi_7569_ = mix(_e616, (vec3<f32>(0.45f, 0.42f, 0.38f) * ((0.6f + (0.5f * _e712)) + (0.3f * _e717))), vec3(_e722));
}
let _e726 = phi_7572_;
let _e728 = phi_7569_;
let _e731 = given.uOwn[3i];
phi_7570_ = _e682;
if (_e731 > 0f) {
let _e733 = (*pos);
param_144 = _e733;
param_145 = _e553;
let _e734 = (*id);
param_146 = _e734;
let _e735 = cnDay_f((&param_144), (&param_145), (&param_146));
phi_7570_ = (_e682 + _e735);
}
let _e738 = phi_7570_;
let _e744 = cnI;
let _e747 = n_2[1u];
let _e748 = n_2[2u];
param_147 = (((((pow(clamp(dot(_e553, normalize(((normalize(_e556) - _e683) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)))), 0f, 1f), 60f) * step(0.0001f, _e627)) * min(_e560, 4f)) * _e614) * 1.2f) + ((((pow((1f - clamp(-(dot(_e553, _e694)), 0f, 1f)), 4f) * _e614) * _e744) * 0.14f) * clamp(((_e747 + _e748) + 0.4f), 0f, 1f)));
let _e754 = cnWarm_f((&param_147));
let _e755 = (((_e728 * _e738) * _e726) + _e754);
let _e756 = (*rd);
param_148 = 0f;
param_149 = 0.14f;
param_150 = -(dot(_e553, _e756));
let _e759 = cnS_f((&param_148), (&param_149), (&param_150));
return vec4<f32>(_e755.x, _e755.y, _e755.z, _e759);
}
fn cnSky_f(d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_5: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var phi_7469_: vec3<f32>;
var phi_7468_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e499 = (*d_1);
let _e502 = (*d_1)[2u];
let _e505 = (_e499.xy / vec2(max(_e502, 0.2f)));
q_5 = _e505;
let _e508 = given.uKind[1i];
let _e512 = given.uKind[0i];
let _e513 = (_e512 * _e512);
let _e515 = given.uLevel;
let _e521 = given.uKind[2i];
let _e525 = q_5[1u];
param_151 = ((_e525 - 0.03f) * 9f);
let _e528 = cnBump_f((&param_151));
param_152 = -0.02f;
param_153 = 0.5f;
let _e532 = q_5[1u];
param_154 = _e532;
let _e533 = cnS_f((&param_152), (&param_153), (&param_154));
let _e538 = given.uTime;
param_155 = ((_e505 * vec2<f32>(3f, 11f)) + vec2<f32>((_e538 * 0.01f), 0f));
let _e542 = noise_ff((&param_155));
let _e547 = length((_e505 - vec2<f32>(0.06f, 0.27f)));
param_156 = 0.037f;
param_157 = 0.033f;
param_158 = _e547;
let _e548 = cnS_f((&param_156), (&param_157), (&param_158));
phi_7469_ = ((mix((((_e508 * _e508) * (1.1f + (0.5f * _e515))) + (((_e521 * _e521) * 0.7f) * _e528)), (_e513 * 0.4f), vec3(_e533)) * (0.75f + (0.6f * _e542))) + (vec3<f32>(1f, 0.93f, 0.8f) * ((2f * _e548) + (0.05f / (0.1f + (_e547 * 4f))))));
phi_7468_ = 0i;
loop {
let _e557 = phi_7469_;
let _e559 = phi_7468_;
local = _e557;
if (_e559 < 2i) {
let _e561 = f32(_e559);
let _e568 = q_5[0u];
param_159 = vec2<f32>((_e568 * (3f + (2f * _e561))), (_e561 * 7f));
let _e574 = noise_ff((&param_159));
let _e577 = q_5[1u];
param_160 = -0.005f;
param_161 = 0.005f;
param_162 = (((0.035f - (0.05f * _e561)) + (0.09f * _e574)) - _e577);
let _e579 = cnS_f((&param_160), (&param_161), (&param_162));
local_1 = mix(_e557, (_e513 * (0.1f - (0.07f * _e561))), vec3(_e579));
continue;
} else {
break;
}
continuing {
let _e587 = local_1;
phi_7469_ = _e587;
phi_7468_ = (_e559 + 1i);
}
}
let _e584 = local;
return _e584;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_474_: bool;
var phi_481_: bool;
var phi_488_: bool;
let _e487 = (*uv)[0u];
let _e488 = (_e487 < 0f);
phi_474_ = _e488;
if !(_e488) {
let _e490 = (*uv)[0u];
phi_474_ = (_e490 > 1f);
}
let _e493 = phi_474_;
phi_481_ = _e493;
if !(_e493) {
let _e496 = (*uv)[1u];
phi_481_ = (_e496 < 0f);
}
let _e499 = phi_481_;
phi_488_ = _e499;
if !(_e499) {
let _e502 = (*uv)[1u];
phi_488_ = (_e502 > 1f);
}
let _e505 = phi_488_;
if _e505 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e506 = (*uv);
let _e507 = textureSample(uMapT, uMapS, _e506);
return _e507;
}
fn cnCaustic_f(p_9: ptr<function, vec3<f32>>) -> vec2<f32> {
var d_2: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
let _e497 = cnL;
let _e500 = normalize((vec2<f32>(0.74f, 0f) - _e497.xz));
d_2 = _e500;
let _e501 = (*p_9);
let _e503 = (_e501.xz - vec2<f32>(0.74f, 0f));
let _e504 = dot(_e503, _e500);
let _e506 = d_2[1u];
let _e509 = d_2[0u];
let _e511 = dot(_e503, vec2<f32>(-(_e506), _e509));
let _e515 = (0.02f + (0.13f * abs((_e504 - 0.35f))));
let _e518 = exp(-(max(_e504, 0f)));
param_163 = (0.15f * (1f + (0.5f * _e504)));
param_164 = 0.105f;
param_165 = abs(_e511);
let _e523 = cnS_f((&param_163), (&param_164), (&param_165));
param_166 = -0.02f;
param_167 = 0.06f;
param_168 = _e504;
let _e524 = cnS_f((&param_166), (&param_167), (&param_168));
param_169 = 0f;
param_170 = 0.1f;
param_171 = _e504;
let _e529 = cnS_f((&param_169), (&param_170), (&param_171));
param_172 = (_e511 / _e515);
let _e532 = cnBump_f((&param_172));
return vec2<f32>((1f - ((0.75f * (_e523 * _e524)) * _e518)), ((((_e529 * _e518) * _e532) * 0.05f) / _e515));
}
fn cnPlaster_f(q_6: ptr<function, vec2<f32>>) -> f32 {
var param_173: vec2<f32>;
var phi_7487_: f32;
var phi_7486_: f32;
var phi_7485_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
let _e487 = (*q_6);
(*q_6) = (_e487 * 1.9f);
phi_7487_ = 0.5f;
phi_7486_ = 0f;
phi_7485_ = 0i;
loop {
let _e490 = phi_7487_;
let _e492 = phi_7486_;
let _e494 = phi_7485_;
local_2 = _e492;
if (_e494 < 4i) {
let _e496 = (*q_6);
param_173 = _e496;
let _e497 = noise_ff((&param_173));
let _e500 = (*q_6);
(*q_6) = ((mat2x2<f32>(vec2<f32>(1.68f, 1.26f), vec2<f32>(-1.26f, 1.68f)) * _e500) + vec2<f32>(3.7f, 3.7f));
local_3 = (_e490 * 0.55f);
local_4 = (_e492 + (_e490 * _e497));
continue;
} else {
break;
}
continuing {
let _e509 = local_3;
phi_7487_ = _e509;
let _e512 = local_4;
phi_7486_ = _e512;
phi_7485_ = (_e494 + 1i);
}
}
let _e506 = local_2;
return _e506;
}
fn cnLinen_f(q_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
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
var param_190: vec2<f32>;
var param_191: f32;
param_174 = -0.4f;
param_175 = -0.95f;
let _e505 = (*q_7)[1u];
param_176 = _e505;
let _e506 = cnS_f((&param_174), (&param_175), (&param_176));
let _e507 = (*q_7);
param_177 = ((_e507 * vec2<f32>(2.6f, 1.4f)) + vec2<f32>(4f, 4f));
let _e510 = noise_ff((&param_177));
let _e512 = (*q_7)[0u];
let _e514 = (*q_7)[1u];
let _e521 = (((_e512 - 0.5f) + (0.1f * _e514)) + ((0.16f * (_e510 - 0.5f)) * (1f + _e506)));
let _e525 = (*q_7)[1u];
let _e529 = (((_e525 + 0.2f) - (0.06f * _e521)) * 34f);
let _e532 = given.uOwn[0i];
param_178 = -0.6f;
param_179 = -0.5f;
param_180 = (_e532 * 0.8f);
let _e534 = cnS_f((&param_178), (&param_179), (&param_180));
param_181 = -0.4f;
param_182 = -0.1f;
let _e537 = given.uOwn[3i];
param_183 = _e537;
let _e538 = cnS_f((&param_181), (&param_182), (&param_183));
param_184 = 0.5f;
param_185 = 0.494f;
param_186 = abs(_e521);
let _e541 = cnS_f((&param_184), (&param_185), (&param_186));
let _e543 = (*q_7)[1u];
param_187 = 0.27f;
param_188 = 0.264f;
param_189 = ((_e543 + (0.07f * _e521)) + (0.06f * _e510));
let _e548 = cnS_f((&param_187), (&param_188), (&param_189));
let _e554 = (*q_7);
param_190 = (_e554 * 6f);
let _e556 = noise_ff((&param_190));
param_191 = _e529;
let _e559 = cnBump_f((&param_191));
return vec3<f32>((((_e534 * _e538) * _e541) * _e548), (cos(((_e521 * 13f) + (4f * _e510))) * (0.3f + (0.6f * _e506))), ((0.9f * (_e556 - 0.5f)) + ((0.7f * _e559) * _e529)));
}
fn cnRoom_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, px: ptr<function, f32>, tb: ptr<function, f32>) -> vec3<f32> {
var e_1: vec3<f32>;
var param_192: vec3<f32>;
var param_193: vec3<f32>;
var param_194: f32;
var param_195: i32;
var param_196: f32;
var li: vec3<f32>;
var param_197: vec2<f32>;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: i32;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: i32;
var fw: vec3<f32>;
var param_207: vec2<f32>;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: i32;
var param_215: vec2<f32>;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: i32;
var param_220: f32;
var n_3: vec3<f32>;
var pos_1: vec3<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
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
var li_1: vec3<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var gd: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: i32;
var param_259: f32;
var ca: vec2<f32>;
var param_260: vec3<f32>;
var param_261: i32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: i32;
var param_268: f32;
var param_269: i32;
var param_270: f32;
var param_271: vec2<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: i32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec3<f32>;
var phi_7488_: f32;
var phi_1639_: bool;
var phi_7545_: vec3<f32>;
var phi_7489_: f32;
var phi_7490_: f32;
var phi_7491_: vec3<f32>;
var phi_7535_: vec3<f32>;
var phi_7534_: vec3<f32>;
var phi_7492_: f32;
var phi_7493_: f32;
var phi_7494_: vec2<f32>;
var phi_7495_: vec3<f32>;
var phi_7504_: f32;
var phi_7514_: f32;
var phi_7512_: f32;
var phi_7509_: vec3<f32>;
var phi_7524_: vec3<f32>;
var phi_7520_: vec3<f32>;
var phi_7521_: vec3<f32>;
var phi_7525_: vec3<f32>;
var phi_7543_: vec3<f32>;
var phi_7544_: vec3<f32>;
let _e585 = (*ro)[2u];
let _e588 = (*rd_1)[2u];
let _e590 = ((-0.85f - _e585) / max(_e588, 0.001f));
let _e592 = (*rd_1)[1u];
if (_e592 < -0.0001f) {
let _e595 = (*ro)[1u];
let _e597 = (*rd_1)[1u];
phi_7488_ = (-(_e595) / _e597);
} else {
phi_7488_ = 100000f;
}
let _e600 = phi_7488_;
let _e601 = (*ro);
let _e602 = (*rd_1);
let _e604 = (_e601 + (_e602 * _e590));
e_1 = _e604;
let _e605 = (_e590 > 0f);
phi_1639_ = _e605;
if _e605 {
let _e607 = e_1[1u];
phi_1639_ = (_e607 < 0f);
}
let _e610 = phi_1639_;
if _e610 {
(*tb) = _e590;
let _e612 = e_1[0u];
param_192 = vec3<f32>(_e612, 0f, -0.85f);
param_193 = vec3<f32>(0f, 1f, 0f);
param_194 = 0.12f;
param_195 = 0i;
let _e614 = cnLight_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e615 = cnI;
let _e616 = (_e614 * _e615);
let _e618 = e_1[1u];
let _e622 = e_1[1u];
param_196 = (_e616 * ((6f * exp((_e618 * 70f))) + (0.12f * exp((_e622 * 5f)))));
let _e628 = cnWarm_f((&param_196));
let _e630 = cnI;
let _e633 = e_1[0u];
let _e634 = e_1[1u];
param_197 = vec2<f32>(_e633, (-0.85f + (_e634 * 0.8f)));
let _e638 = cnLinen_f((&param_197));
li = _e638;
let _e640 = li[1u];
let _e643 = clamp((0.45f + (0.9f * _e640)), 0f, 1f);
param_198 = -0.36f;
param_199 = -0.354f;
let _e644 = e_1[1u];
param_200 = _e644;
let _e645 = cnS_f((&param_198), (&param_199), (&param_200));
let _e646 = e_1[1u];
let _e652 = e_1[1u];
param_201 = ((_e616 * ((4f * exp((_e646 * 12f))) + 0.8f)) * mix(_e643, 1f, exp((_e652 * 40f))));
let _e657 = cnWarm_f((&param_201));
let _e659 = cnI;
let _e665 = given.uPad;
param_202 = 1i;
param_203 = (0.4f * _e665);
let _e667 = cnTint_f((&param_202), (&param_203));
let _e673 = li[0u];
let _e676 = mix(((_e628 * 0.3f) + (vec3<f32>(0.005f, 0.0028f, 0.0015f) * _e630)), ((((_e657 * 0.75f) + ((vec3<f32>(0.01f, 0.006f, 0.0036f) * _e659) * (0.4f + _e643))) * _e667) * (1f + (0.6f * _e665))), vec3((_e673 * _e645)));
let _e679 = given.uOwn[3i];
phi_7545_ = _e676;
if (_e679 > 0f) {
param_204 = _e604;
param_205 = vec3<f32>(0f, 0f, -1f);
param_206 = 0i;
let _e681 = cnDay_f((&param_204), (&param_205), (&param_206));
let _e685 = li[0u];
phi_7545_ = (_e676 + ((_e681 * vec3<f32>(0.8f, 0.79f, 0.77f)) * mix(0.85f, (0.6f + (0.4f * _e643)), (_e685 * _e645))));
}
let _e691 = phi_7545_;
return _e691;
}
let _e692 = (*rd_1)[2u];
if (_e692 > 0f) {
let _e694 = (*ro)[2u];
let _e696 = (*rd_1)[2u];
phi_7489_ = ((-0.5f - _e694) / _e696);
} else {
phi_7489_ = -1f;
}
let _e699 = phi_7489_;
let _e700 = (*ro);
let _e701 = (*rd_1);
let _e703 = (_e700 + (_e701 * _e699));
fw = _e703;
if (_e699 > 0f) {
param_207 = _e703.xy;
let _e706 = cnArch_f((&param_207));
phi_7490_ = _e706;
} else {
phi_7490_ = -1f;
}
let _e708 = phi_7490_;
let _e709 = (*px);
let _e711 = (*px);
param_208 = _e711;
param_209 = -(_e709);
param_210 = _e708;
let _e712 = cnS_f((&param_208), (&param_209), (&param_210));
phi_7534_ = vec3<f32>(0f, 0f, 0f);
if ((_e712 < 1f) && (_e699 < _e600)) {
let _e716 = cnI;
let _e720 = max(_e708, 0f);
let _e726 = cnI;
param_211 = (0.04f * _e726);
let _e728 = cnWarm_f((&param_211));
let _e733 = (((vec3<f32>(0.0075f, 0.0042f, 0.0024f) * (0.5f + (0.5f * _e716))) * (0.35f + exp((_e720 * -2f)))) + ((_e728 * exp((_e720 * -60f))) * 0.25f));
let _e736 = given.uOwn[3i];
phi_7491_ = _e733;
if (_e736 > 0f) {
param_212 = _e703;
param_213 = vec3<f32>(0f, 0f, -1f);
param_214 = 0i;
let _e738 = cnDay_f((&param_212), (&param_213), (&param_214));
param_215 = _e703.xy;
let _e740 = cnPlaster_f((&param_215));
let _e745 = fw[0u];
phi_7491_ = (_e733 + ((_e738 * (0.85f + (0.3f * _e740))) / vec3((1f + exp(((_e745 * 0.9f) - 0.6f))))));
}
let _e754 = phi_7491_;
let _e756 = cnL[2u];
phi_7535_ = _e754;
if (_e756 < -0.5f) {
param_216 = _e703;
param_217 = vec3<f32>(0f, 0f, -1f);
param_218 = 0.1f;
param_219 = 0i;
let _e758 = cnLight_f((&param_216), (&param_217), (&param_218), (&param_219));
let _e759 = cnI;
param_220 = (_e758 * _e759);
let _e761 = cnWarm_f((&param_220));
phi_7535_ = (_e754 + (_e761 * 0.16f));
}
let _e765 = phi_7535_;
(*tb) = _e699;
if (_e712 <= 0f) {
return _e765;
}
phi_7534_ = _e765;
}
let _e768 = phi_7534_;
n_3 = vec3<f32>(0f, 0f, -1f);
let _e769 = (*rd_1)[2u];
if (_e769 > 0.001f) {
let _e771 = (*ro)[2u];
let _e773 = (*rd_1)[2u];
phi_7492_ = ((1.45f - _e771) / _e773);
} else {
phi_7492_ = 10000f;
}
let _e776 = phi_7492_;
(*tb) = _e776;
let _e777 = (*ro);
let _e778 = (*rd_1);
let _e779 = (*tb);
let _e782 = (_e777 + (_e778 * min(_e779, 50f)));
pos_1 = _e782;
param_221 = _e782.xy;
let _e784 = cnArch_f((&param_221));
if (_e784 > 0f) {
let _e787 = (*rd_1)[0u];
let _e789 = select(-1f, 1f, (_e787 > 0f));
let _e790 = cnW;
let _e794 = (*ro)[0u];
let _e796 = (*rd_1)[0u];
let _e800 = (((0.02f + (_e789 * _e790)) - _e794) / (_e789 * max(abs(_e796), 0.0001f)));
(*tb) = _e800;
n_3 = vec3<f32>(-(_e789), 0f, 0f);
let _e804 = (*ro)[1u];
let _e805 = (*rd_1)[1u];
let _e808 = cnSP;
if ((_e804 + (_e805 * _e800)) > _e808) {
let _e810 = (*ro)[0u];
let _e812 = (*ro)[1u];
let _e813 = cnSP;
let _e815 = cnRi;
let _e817 = vec2<f32>((_e810 - 0.02f), ((_e812 - _e813) * _e815));
let _e818 = (*rd_1);
let _e820 = cnRi;
let _e822 = (_e818.xy * vec2<f32>(1f, _e820));
let _e824 = (dot(_e822, _e822) + 0.000001f);
let _e825 = dot(_e817, _e822);
let _e829 = cnW;
let _e830 = cnW;
(*tb) = ((-(_e825) + sqrt(max(((_e825 * _e825) - (_e824 * (dot(_e817, _e817) - (_e829 * _e830)))), 0f))) / _e824);
let _e839 = (*tb);
let _e843 = cnW;
let _e845 = (-((_e817 + (_e822 * _e839))) / vec2(_e843));
n_3 = vec3<f32>(_e845.x, _e845.y, 0f);
let _e849 = cnRi;
if (_e849 != 1f) {
let _e851 = n_3;
let _e852 = cnRi;
n_3 = normalize(((_e851 * vec3<f32>(1f, _e852, 0f)) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
}
}
}
let _e857 = (*tb);
let _e859 = (_e600 < _e699);
let _e860 = ((_e600 < _e857) || _e859);
let _e862 = n_3[2u];
let _e865 = ((_e862 < -0.5f) && !(_e860));
if _e860 {
(*tb) = _e600;
n_3 = vec3<f32>(0f, 1f, 0f);
}
let _e866 = (*ro);
let _e867 = (*rd_1);
let _e868 = (*tb);
pos_1 = (_e866 + (_e867 * _e868));
param_222 = -1.7f;
param_223 = -0.1f;
let _e872 = pos_1[0u];
param_224 = _e872;
let _e873 = cnS_f((&param_222), (&param_223), (&param_224));
let _e875 = (0.25f + (0.75f * _e873));
if _e860 {
let _e876 = pos_1[0u];
let _e878 = pos_1;
param_225 = (_e878.xz * 0.7f);
let _e881 = noise_ff((&param_225));
let _e885 = pos_1[2u];
param_226 = vec2<f32>(((_e876 * 1.6f) + (2f * _e881)), (_e885 * 34f));
let _e888 = noise_ff((&param_226));
let _e892 = pos_1;
param_227 = 0.02f;
param_228 = 0.3f;
param_229 = length((_e892.xz - vec2<f32>(-0.16f, 0f)));
let _e896 = cnS_f((&param_227), (&param_228), (&param_229));
let _e897 = pos_1;
param_230 = 0.02f;
param_231 = 0.24f;
param_232 = length((_e897.xz - vec2<f32>(-0.98f, 0.46f)));
let _e901 = cnS_f((&param_230), (&param_231), (&param_232));
let _e903 = pos_1;
param_233 = 0.05f;
param_234 = 0.36f;
param_235 = length((_e903.xz - vec2<f32>(-0.5f, 1.08f)));
let _e907 = cnS_f((&param_233), (&param_234), (&param_235));
let _e909 = pos_1[2u];
param_236 = -0.2f;
param_237 = 0.3f;
param_238 = (1.45f - _e909);
let _e911 = cnS_f((&param_236), (&param_237), (&param_238));
let _e914 = pos_1;
param_239 = _e914.xz;
let _e916 = cnLinen_f((&param_239));
li_1 = _e916;
let _e918 = li_1[0u];
let _e919 = pos_1[0u];
let _e921 = pos_1[2u];
param_240 = vec2<f32>((_e919 * 90f), (_e921 * 5f));
let _e924 = noise_ff((&param_240));
let _e927 = pos_1[0u];
param_241 = 0.0045f;
param_242 = 0.002f;
let _e931 = (*px);
param_243 = _e931;
let _e932 = cnS_f((&param_241), (&param_242), (&param_243));
let _e938 = n_3;
let _e940 = li_1[1u];
let _e942 = li_1[2u];
n_3 = normalize((_e938 - ((vec3<f32>(_e940, 0f, _e942) * 0.4f) * _e918)));
phi_7514_ = _e918;
phi_7512_ = (_e875 * (((_e896 * _e901) * _e907) * _e911));
phi_7509_ = mix((vec3<f32>(0.4f, 0.26f, 0.15f) * (0.6f + (0.7f * _e888))), (vec3<f32>(0.8f, 0.72f, 0.6f) * ((0.8f + (0.12f * _e924)) + ((0.1f * sin((_e927 * 330f))) * _e932))), vec3(_e918));
} else {
let _e948 = n_3[2u];
let _e949 = (_e948 < -0.5f);
if _e949 {
let _e950 = pos_1;
phi_7494_ = _e950.xy;
} else {
let _e953 = pos_1[2u];
let _e955 = pos_1[1u];
let _e956 = cnSP;
if (_e955 < _e956) {
let _e958 = pos_1[1u];
phi_7493_ = _e958;
} else {
let _e959 = cnSP;
let _e960 = cnW;
let _e961 = pos_1[1u];
let _e962 = cnSP;
let _e964 = pos_1[0u];
phi_7493_ = (_e959 + (_e960 * atan2((_e961 - _e962), (abs((_e964 - 0.02f)) + 0.0001f))));
}
let _e972 = phi_7493_;
phi_7494_ = vec2<f32>(_e953, _e972);
}
let _e975 = phi_7494_;
param_244 = _e975;
let _e976 = cnPlaster_f((&param_244));
param_245 = (_e975 + vec2<f32>(0.04f, 0f));
let _e978 = cnPlaster_f((&param_245));
param_246 = (_e975 + vec2<f32>(0f, 0.04f));
let _e981 = cnPlaster_f((&param_246));
let _e984 = (vec2<f32>((_e976 - _e978), (_e976 - _e981)) * vec2<f32>(25f, 25f));
gd = _e984;
let _e985 = n_3;
if _e949 {
phi_7495_ = vec3<f32>(_e984.x, _e984.y, 0f);
} else {
let _e990 = n_3[1u];
let _e992 = gd[1u];
let _e995 = n_3[0u];
let _e997 = gd[1u];
let _e1000 = gd[0u];
phi_7495_ = vec3<f32>((_e990 * _e992), (-(_e995) * _e997), _e1000);
}
let _e1003 = phi_7495_;
n_3 = normalize((_e985 + (_e1003 * 0.11f)));
param_247 = 0f;
param_248 = 0.35f;
let _e1012 = pos_1[1u];
param_249 = _e1012;
let _e1013 = cnS_f((&param_247), (&param_248), (&param_249));
if _e949 {
let _e1016 = pos_1;
param_250 = _e1016.xy;
let _e1018 = cnArch_f((&param_250));
phi_7504_ = -(_e1018);
} else {
let _e1021 = pos_1[2u];
phi_7504_ = (1.45f - _e1021);
}
let _e1024 = phi_7504_;
param_251 = 0f;
param_252 = 0.5f;
param_253 = _e1024;
let _e1025 = cnS_f((&param_251), (&param_252), (&param_253));
phi_7514_ = 0f;
phi_7512_ = (_e875 * ((0.5f + (0.5f * _e1013)) * (0.6f + (0.4f * _e1025))));
phi_7509_ = (vec3<f32>(0.66f, 0.55f, 0.43f) * (vec3<f32>(1f, 0.9f, 0.8f) * (0.7f + (0.5f * _e976))));
}
let _e1031 = phi_7514_;
let _e1033 = phi_7512_;
let _e1035 = phi_7509_;
let _e1038 = given.uOwn[3i];
let _e1039 = (_e1038 > 0f);
phi_7524_ = _e1035;
if _e1039 {
let _e1040 = pos_1;
let _e1044 = pos_1[1u];
param_254 = ((_e1040.xz * 5f) + vec2((_e1044 * 3f)));
let _e1048 = noise_ff((&param_254));
phi_7524_ = mix(_e1035, (vec3<f32>(0.84f, 0.82f, 0.78f) * (0.85f + (0.2f * _e1048))), vec3(_e1038));
}
let _e1055 = phi_7524_;
let _e1056 = pos_1;
let _e1057 = n_3;
param_255 = (_e1056 + (_e1057 * 0.004f));
param_256 = _e1057;
param_257 = 0.12f;
param_258 = 0i;
let _e1060 = cnLight_f((&param_255), (&param_256), (&param_257), (&param_258));
let _e1061 = cnI;
param_259 = ((_e1060 * _e1061) * _e1033);
let _e1064 = cnWarm_f((&param_259));
if _e860 {
let _e1065 = pos_1;
param_260 = _e1065;
let _e1066 = cnCaustic_f((&param_260));
ca = _e1066;
let _e1067 = cnL;
let _e1068 = pos_1;
let _e1069 = (_e1067 - _e1068);
let _e1071 = pos_1[2u];
let _e1077 = ca[0u];
let _e1079 = given.uPad;
param_261 = 1i;
param_262 = (0.4f * _e1079);
let _e1081 = cnTint_f((&param_261), (&param_262));
param_263 = -0.2f;
param_264 = -0.8f;
let _e1087 = pos_1[2u];
param_265 = _e1087;
let _e1088 = cnS_f((&param_263), (&param_264), (&param_265));
let _e1099 = cnI;
let _e1101 = ca[1u];
param_266 = (((_e1099 * _e1101) * 2f) / (dot(_e1069, _e1069) + 0.3f));
let _e1107 = cnWarm_f((&param_266));
let _e1109 = given.uPhrase;
param_267 = 3i;
param_268 = (0.3f * _e1109);
let _e1111 = cnTint_f((&param_267), (&param_268));
phi_7520_ = ((_e1064 * (((mix(vec3<f32>(1f, 1f, 1f), (_e1081 * (1.3f + _e1079)), vec3(_e1031)) * _e1077) * (1f + (1.1f * _e1088))) * (1f + ((3.2f * exp(((-0.85f - _e1071) * 34f))) * (1f - (0.5f * _e1031)))))) + ((_e1107 * _e1111) * (0.6f + (1.6f * _e1109))));
} else {
let _e1118 = given.uTexture;
let _e1119 = (0.3f * _e1118);
param_269 = 2i;
param_270 = _e1119;
let _e1120 = cnTint_f((&param_269), (&param_270));
let _e1123 = pos_1[0u];
let _e1129 = pos_1[1u];
param_271 = vec2<f32>(clamp((0.5f + ((_e1123 - 0.02f) * 0.36f)), 0f, 1f), clamp((1f - (_e1129 * 0.55f)), 0f, 1f));
let _e1134 = piece_f((&param_271));
let _e1137 = given.uEnergy;
phi_7520_ = (_e1064 * ((_e1120 * (1f + _e1119)) * (vec3<f32>(1f, 1f, 1f) + (_e1134.xyz * (0.4f + _e1137)))));
}
let _e1144 = phi_7520_;
let _e1145 = cnI;
let _e1149 = given.uSpace;
let _e1152 = (_e1144 + (((vec3<f32>(0.011f, 0.0062f, 0.0035f) * _e1145) * _e1033) * (0.6f + _e1149)));
phi_7521_ = _e1152;
if _e1039 {
let _e1153 = pos_1;
param_272 = _e1153;
let _e1154 = n_3;
param_273 = _e1154;
param_274 = 0i;
let _e1155 = cnDay_f((&param_272), (&param_273), (&param_274));
phi_7521_ = (_e1152 + (_e1155 * (0.4f + (0.6f * _e1033))));
}
let _e1161 = phi_7521_;
let _e1162 = (_e1055 * _e1161);
let _e1165 = given.uOwn[4i];
phi_7543_ = _e1162;
if (_e1165 > 0f) {
let _e1172 = given.uKind[1i];
param_275 = 0.4f;
param_276 = 1.45f;
let _e1177 = pos_1[2u];
param_277 = _e1177;
let _e1178 = cnS_f((&param_275), (&param_276), (&param_277));
let _e1180 = n_3[2u];
let _e1183 = n_3[1u];
if _e865 {
let _e1189 = (*rd_1);
let _e1192 = ((_e1189.xy * 2.6f) + vec2<f32>(0f, 0.1f));
let _e1193 = (*rd_1)[2u];
param_278 = vec3<f32>(_e1192.x, _e1192.y, _e1193);
let _e1197 = cnSky_f((&param_278));
phi_7525_ = _e1197;
} else {
phi_7525_ = _e1162;
}
let _e1199 = phi_7525_;
phi_7543_ = mix((_e1162 + (((((((_e1162 * _e1165) / (_e1161 + vec3<f32>(0.1f, 0.1f, 0.1f))) * _e1172) * _e1172) * 0.5f) * _e1178) * clamp((((_e1180 * -0.2f) + _e1183) + 0.6f), 0f, 1f))), _e1199, vec3((_e1165 * select(0f, 1f, _e865))));
}
let _e1205 = phi_7543_;
if (_e860 && _e859) {
phi_7544_ = _e1205;
} else {
phi_7544_ = mix(_e768, _e1205, vec3(_e712));
}
let _e1210 = phi_7544_;
return _e1210;
}
fn cnSee_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, px_1: ptr<function, f32>, t: ptr<function, f32>, far_1: ptr<function, f32>, maybe: ptr<function, bool>, tb_1: ptr<function, f32>) -> vec3<f32> {
var param_279: vec3<f32>;
var param_280: vec3<f32>;
var param_281: f32;
var param_282: f32;
var m_1: vec2<f32>;
var param_283: vec3<f32>;
var th: vec4<f32>;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: i32;
var param_287: vec3<f32>;
var fp: vec3<f32>;
var q_8: vec3<f32>;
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
var param_298: f32;
var param_299: f32;
var fq: vec2<f32>;
var param_300: f32;
var fm: vec2<f32>;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: f32;
var g: vec2<f32>;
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
var param_316: i32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var phi_7577_: i32;
var phi_7579_: f32;
var phi_7578_: f32;
var phi_3554_: bool;
var phi_7586_: f32;
var phi_7583_: f32;
var phi_7582_: i32;
var phi_3594_: bool;
var phi_7606_: f32;
var phi_7596_: vec3<f32>;
var phi_3681_: bool;
var phi_3682_: bool;
var phi_7598_: vec3<f32>;
var phi_7601_: vec3<f32>;
var phi_7600_: vec3<f32>;
var phi_3886_: bool;
var phi_7602_: vec3<f32>;
var local_5: f32;
var local_6: f32;
let _e541 = (*ro_1);
param_279 = _e541;
let _e542 = (*rd_2);
param_280 = _e542;
let _e543 = (*px_1);
param_281 = _e543;
let _e544 = cnRoom_f((&param_279), (&param_280), (&param_281), (&param_282));
let _e545 = param_282;
(*tb_1) = _e545;
let _e546 = (*maybe);
phi_7578_ = 0f;
if _e546 {
phi_7577_ = 0i;
loop {
let _e548 = phi_7577_;
phi_7579_ = 0f;
if (_e548 < 44i) {
let _e550 = (*ro_1);
let _e551 = (*rd_2);
let _e552 = (*t);
param_283 = (_e550 + (_e551 * _e552));
let _e555 = cnMap_f((&param_283));
m_1 = _e555;
let _e557 = m_1[0u];
if (_e557 < 0.0016f) {
let _e560 = m_1[1u];
phi_7579_ = _e560;
break;
}
let _e561 = m_1[0u];
let _e562 = (*t);
(*t) = (_e562 + _e561);
let _e564 = (*t);
let _e565 = (*tb_1);
let _e566 = (*far_1);
if (_e564 > min(_e565, _e566)) {
phi_7579_ = 0f;
break;
}
continue;
} else {
break;
}
continuing {
phi_7577_ = (_e548 + 1i);
}
}
let _e571 = phi_7579_;
phi_7578_ = _e571;
}
let _e573 = phi_7578_;
let _e574 = (_e573 > 0f);
phi_3554_ = _e574;
if _e574 {
let _e575 = (*t);
let _e576 = (*tb_1);
phi_3554_ = (_e575 < (_e576 + 0.01f));
}
let _e580 = phi_3554_;
phi_7596_ = _e544;
if _e580 {
let _e581 = (*ro_1);
let _e582 = (*rd_2);
let _e583 = (*t);
param_284 = (_e581 + (_e582 * _e583));
let _e588 = (*rd_2);
param_285 = _e588;
param_286 = i32((_e573 + 0.5f));
let _e589 = cnThing_f((&param_284), (&param_285), (&param_286));
th = _e589;
let _e590 = (*t);
let _e592 = th[3u];
if (_e592 < 0.98f) {
phi_7586_ = 0f;
phi_7583_ = _e590;
phi_7582_ = 0i;
loop {
let _e595 = phi_7586_;
let _e597 = phi_7583_;
let _e599 = phi_7582_;
let _e600 = (_e599 < 24i);
phi_3594_ = _e600;
if _e600 {
let _e601 = (*tb_1);
phi_3594_ = (_e597 < _e601);
}
let _e604 = phi_3594_;
if _e604 {
let _e605 = (*ro_1);
let _e606 = (*rd_2);
param_287 = (_e605 + (_e606 * _e597));
let _e609 = cnMap_f((&param_287));
if (_e609.x > 0.006f) {
phi_7606_ = 1f;
} else {
if ((_e595 > 0f) && (_e609.x < 0.0016f)) {
th[3u] = 1f;
break;
}
phi_7606_ = _e595;
}
let _e616 = phi_7606_;
local_5 = _e616;
local_6 = (_e597 + (abs(_e609.x) + 0.003f));
continue;
} else {
break;
}
continuing {
let _e868 = local_5;
phi_7586_ = _e868;
let _e871 = local_6;
phi_7583_ = _e871;
phi_7582_ = (_e599 + 1i);
}
}
}
let _e621 = th;
let _e623 = th[3u];
let _e626 = (*t);
(*tb_1) = _e626;
phi_7596_ = mix(_e544, _e621.xyz, vec3(_e623));
}
let _e628 = phi_7596_;
let _e629 = cnBend;
let _e630 = cnHit;
let _e631 = cnLamp;
fp = _e631;
let _e633 = fp[2u];
let _e635 = (*ro_1)[2u];
let _e638 = (*rd_2)[2u];
let _e639 = ((_e633 - _e635) / _e638);
if (_e639 < 0f) {
return _e628;
}
let _e641 = (*ro_1);
let _e642 = (*rd_2);
let _e645 = ((_e641 + (_e642 * _e639)) - _e631);
q_8 = _e645;
let _e646 = (*tb_1);
let _e647 = (_e639 < _e646);
phi_3682_ = _e647;
if _e647 {
let _e650 = given.uOwn[2i];
let _e651 = (_e650 < 0f);
phi_3681_ = _e651;
if !(_e651) {
let _e655 = given.uOwn[6i];
phi_3681_ = (_e655 > 0f);
}
let _e658 = phi_3681_;
phi_3682_ = _e658;
}
let _e660 = phi_3682_;
phi_7598_ = _e628;
if _e660 {
let _e662 = q_8[0u];
let _e664 = (abs(_e662) * 20f);
let _e665 = cnI;
let _e667 = q_8[1u];
param_288 = (_e665 * ((1.6f * exp((min(_e667, 0f) * 8f))) + 0.16f));
let _e674 = cnWarm_f((&param_288));
param_289 = 1.05f;
param_290 = 0.95f;
param_291 = _e664;
let _e682 = cnS_f((&param_289), (&param_290), (&param_291));
param_292 = 0.005f;
param_293 = -0.005f;
let _e683 = q_8[1u];
param_294 = _e683;
let _e684 = cnS_f((&param_292), (&param_293), (&param_294));
let _e688 = given.uOwn[2i];
param_295 = -(_e688);
let _e690 = cU_f((&param_295));
let _e693 = given.uOwn[6i];
param_296 = _e693;
let _e694 = cU_f((&param_296));
param_297 = 0f;
param_298 = 0.2f;
param_299 = (_e690 + _e694);
let _e696 = cnS_f((&param_297), (&param_298), (&param_299));
phi_7598_ = mix(_e628, (_e674 * (0.45f + (0.55f * sqrt(clamp((1f - (_e664 * _e664)), 0f, 1f))))), vec3(((_e682 * _e684) * _e696)));
}
let _e701 = phi_7598_;
let _e702 = _e645.xy;
let _e703 = cnHgt;
fq = (_e702 / vec2(_e703));
let _e708 = fq[1u];
let _e710 = fq[1u];
param_300 = 2f;
let _e712 = cnWaver_f((&param_300));
let _e714 = fq[1u];
let _e719 = fq[0u];
fq[0u] = (_e719 - ((((_e629 * 0.9f) * _e708) * _e710) + ((0.05f * _e712) * clamp(_e714, 0f, 1f))));
let _e721 = fq;
param_301 = _e721;
param_302 = 0.3f;
let _e722 = cnFlame_f((&param_301), (&param_302));
fm = _e722;
let _e725 = given.uOwn[2i];
param_303 = _e725;
let _e726 = cU_f((&param_303));
let _e727 = (*tb_1);
phi_7600_ = _e701;
if (_e639 < _e727) {
let _e730 = fm[1u];
let _e734 = fm[0u];
let _e738 = mix(_e701, (vec3<f32>(6f, 4.2f, 2f) * (0.35f + _e730)), vec3((_e734 * (1f - _e726))));
phi_7601_ = _e738;
if (_e726 > 0f) {
param_304 = 2f;
let _e740 = cnWaver_f((&param_304));
let _e748 = ((_e702 - vec2<f32>(((0.02f * _e740) + (0.06f * _e629)), 0.3f)) / vec2((0.31f * _e726)));
g = _e748;
let _e749 = length(_e748);
let _e754 = cnI;
let _e756 = (_e748 - vec2<f32>(0f, -0.25f));
let _e764 = g[1u];
param_305 = (((_e754 * (0.55f + ((0.9f * sqrt(clamp((1f - (_e749 * _e749)), 0f, 1f))) * exp((-2.2f * dot(_e756, _e756)))))) * (0.84f + (0.16f * cos((asin(clamp(_e764, -1f, 1f)) * 22f))))) * 1.15f);
let _e773 = cnWarm_f((&param_305));
param_306 = 1f;
param_307 = 0.97f;
param_308 = _e749;
let _e774 = cnS_f((&param_306), (&param_307), (&param_308));
let _e775 = g[1u];
param_309 = 0.93f;
param_310 = 0.9f;
param_311 = abs(_e775);
let _e777 = cnS_f((&param_309), (&param_310), (&param_311));
phi_7601_ = mix(_e738, _e773, vec3((_e774 * _e777)));
}
let _e782 = phi_7601_;
phi_7600_ = _e782;
}
let _e784 = phi_7600_;
let _e786 = q_8[1u];
let _e787 = cnHgt;
let _e789 = (_e786 - (_e787 * 0.7f));
let _e790 = (_e789 > 0f);
phi_3886_ = _e790;
if _e790 {
let _e791 = (*tb_1);
phi_3886_ = (_e639 < _e791);
}
let _e794 = phi_3886_;
phi_7602_ = _e784;
if (_e794 && (_e726 < 1f)) {
let _e798 = q_8[0u];
let _e804 = given.uTime;
let _e817 = (((_e798 - (_e629 * 0.12f)) - ((0.05f * _e789) * sin(((_e789 * 5f) - (_e804 * 0.5f))))) - ((0.035f * _e789) * sin((((_e789 * 11f) - (_e804 * 0.83f)) + 1f))));
let _e819 = (0.006f + (0.022f * _e789));
param_312 = (_e817 / _e819);
let _e821 = cnBump_f((&param_312));
param_313 = ((_e817 + ((0.04f * _e789) * sin(((_e789 * 7f) - (_e804 * 0.6f))))) / (_e819 * 1.6f));
let _e831 = cnBump_f((&param_313));
param_314 = (((_e789 - 0.1f) - (0.9f * (1f - _e630))) * 3.3333333f);
let _e839 = cnBump_f((&param_314));
let _e841 = cnI;
param_315 = (((_e841 * (_e821 + (0.35f * _e831))) * (0.06f + (2f * (_e839 * _e630)))) / (0.35f + ((3f * _e789) * _e789)));
let _e850 = cnWarm_f((&param_315));
param_316 = 4i;
param_317 = 0.3f;
let _e852 = cnTint_f((&param_316), (&param_317));
param_318 = 0f;
param_319 = 0.05f;
param_320 = _e789;
let _e855 = cnS_f((&param_318), (&param_319), (&param_320));
phi_7602_ = (_e784 + (((((_e850 * vec3<f32>(0.8f, 0.95f, 1.2f)) * _e852) * 0.4f) * _e855) * (1f - _e726)));
}
let _e861 = phi_7602_;
return _e861;
}
fn cnEye_f(f_2: ptr<function, vec3<f32>>, foc: ptr<function, f32>, p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e488 = (*f_2);
cnF = normalize(_e488);
let _e491 = (*f_2)[2u];
let _e493 = (*f_2)[0u];
cnRt = normalize(vec3<f32>(_e491, 0f, -(_e493)));
let _e497 = cnF;
let _e498 = cnRt;
cnV = cross(_e497, _e498);
let _e500 = cnF;
let _e501 = (*foc);
let _e503 = cnRt;
let _e505 = (*p_10)[0u];
let _e508 = cnV;
let _e510 = (*p_10)[1u];
return normalize((((_e500 * _e501) + (_e503 * _e505)) + (_e508 * _e510)));
}
fn cnQuick_f(s_1: ptr<function, f32>) -> f32 {
let _e487 = given.uTime;
let _e489 = (*s_1);
let _e495 = (*s_1);
return ((0.6f * sin(((_e487 * 9.1f) + (_e489 * 4f)))) + (0.4f * sin(((_e487 * 13.7f) + (_e495 * 7f)))));
}
fn cnOne_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var ro_2: vec3<f32>;
var rd_3: vec3<f32>;
var param_327: vec3<f32>;
var param_328: f32;
var param_329: vec2<f32>;
var param_330: vec3<f32>;
var param_331: vec3<f32>;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: bool;
var param_336: f32;
var at: vec3<f32>;
var r_3: vec3<f32>;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
var param_339: vec3<f32>;
var param_340: vec3<f32>;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: bool;
var param_345: f32;
var param_346: f32;
var g0_: vec3<f32>;
var g1_: vec3<f32>;
var n_4: vec3<f32>;
var param_347: i32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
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
var param_379: vec3<f32>;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var phi_7608_: vec3<f32>;
var phi_7609_: vec3<f32>;
var phi_4229_: bool;
var phi_4236_: bool;
var phi_7611_: f32;
var phi_4273_: bool;
var phi_4274_: bool;
var phi_4304_: bool;
var phi_4310_: bool;
var phi_7615_: vec3<f32>;
var phi_4462_: bool;
var phi_7617_: vec3<f32>;
var phi_7623_: vec3<f32>;
var phi_7622_: vec3<f32>;
var phi_7626_: vec3<f32>;
var phi_7624_: f32;
let _e558 = given.uHits;
let _e561 = ((4f * _e558) * (1f - _e558));
let _e564 = given.uOwn[7i];
param_321 = _e564;
let _e565 = cU_f((&param_321));
param_322 = -(_e564);
let _e567 = cU_f((&param_322));
cnBend = _e561;
cnHit = _e558;
let _e569 = given.uLevel;
cnHgt = (0.13f + (0.17f * _e569));
cnLamp = vec3<f32>(0.1f, 0.27f, 0.66f);
let _e574 = given.uOwn[2i];
if (_e574 < 0f) {
let _e578 = cnLamp[1u];
cnLamp[1u] = (_e578 - (0.42f * _e574));
}
let _e582 = given.uOwn[6i];
if (_e582 != 0f) {
if (_e582 > 0f) {
let _e585 = cnLamp;
let _e587 = cnLamp[1u];
phi_7608_ = mix(_e585, vec3<f32>(0.42f, (_e587 + 0.03f), -0.38f), vec3(_e582));
} else {
let _e592 = cnLamp;
phi_7608_ = mix(_e592, vec3<f32>(-1.9f, 1.05f, -1.7f), vec3(-(_e582)));
}
let _e597 = phi_7608_;
cnLamp = _e597;
}
let _e598 = cnLamp;
param_323 = 2f;
let _e599 = cnWaver_f((&param_323));
let _e603 = cnHgt;
cnL = (_e598 + vec3<f32>(((0.012f * _e599) + (0.14f * _e561)), (_e603 * 0.55f), 0f));
param_324 = _e574;
let _e607 = cU_f((&param_324));
let _e610 = cnL[1u];
cnL[1u] = (_e610 + (0.2f * _e607));
let _e613 = given.uEnergy;
let _e621 = given.uCue;
let _e625 = given.uMic;
param_325 = 1f;
let _e628 = cnWaver_f((&param_325));
let _e632 = given.uKeys;
param_326 = 1f;
let _e635 = cnQuick_f((&param_326));
cnI = (((((0.7f + ((0.75f + (0.5f * _e613)) * _e569)) + (0.15f * _e558)) + (0.9f * _e621)) + (0.15f * _e625)) * ((1f + (0.03f * _e628)) + ((0.006f + (0.07f * _e632)) * _e635)));
let _e639 = (_e582 < 0f);
if _e639 {
let _e642 = cnI;
cnI = (_e642 * (1f - (4f * _e582)));
}
let _e646 = given.uRes[0u];
let _e649 = given.uRes[1u];
let _e654 = (1f + (0.75f * clamp((1.2f - (_e646 / _e649)), 0f, 1f)));
let _e655 = (*p_11);
(*p_11) = (_e655 * _e654);
let _e658 = given.uTime;
ro_2 = vec3<f32>(((0.12f * sin((_e658 * 0.041f))) - 0.1f), (0.98f + (0.03f * sin((_e658 * 0.057f)))), -4.7f);
let _e668 = (_e564 != 0f);
phi_7609_ = vec3<f32>(0.26f, 0.58f, 0f);
if _e668 {
let _e672 = ro_2;
ro_2 = (_e672 + ((vec3<f32>(0f, 1.75f, 0.75f) * _e565) + (vec3<f32>(-0.55f, -0.72f, 1.2f) * _e567)));
phi_7609_ = (vec3<f32>(0.26f, 0.58f, 0f) + ((vec3<f32>(-0.12f, -0.28f, 0.1f) * _e565) + (vec3<f32>(-0.2f, 0.02f, 0f) * _e567)));
}
let _e679 = phi_7609_;
let _e680 = ro_2;
param_327 = (_e679 - _e680);
param_328 = (2.3f - (0.25f * _e567));
let _e684 = (*p_11);
param_329 = _e684;
let _e685 = cnEye_f((&param_327), (&param_328), (&param_329));
rd_3 = _e685;
let _e687 = ((2.6f * _e654) / _e649);
let _e690 = given.uOwn[0i];
let _e691 = (_e690 != 0f);
phi_4229_ = _e691;
if !(_e691) {
let _e695 = given.uOwn[5i];
phi_4229_ = (_e695 != 0f);
}
let _e698 = phi_4229_;
phi_4236_ = _e698;
if !(_e698) {
phi_4236_ = _e668;
}
let _e701 = phi_4236_;
if _e701 {
phi_7611_ = ((4f - (0.3f * _e565)) - (1.5f * _e567));
} else {
phi_7611_ = 4f;
}
let _e707 = phi_7611_;
phi_4274_ = _e701;
if !(_e701) {
let _e710 = ro_2[1u];
let _e712 = rd_3[1u];
let _e715 = ((_e710 + (_e712 * 5.6f)) < 1f);
phi_4273_ = _e715;
if _e715 {
let _e716 = ro_2[1u];
let _e717 = rd_3[1u];
phi_4273_ = ((_e716 + (_e717 * 4f)) > -0.3f);
}
let _e722 = phi_4273_;
phi_4274_ = _e722;
}
let _e724 = phi_4274_;
let _e725 = ro_2;
param_330 = _e725;
param_331 = _e685;
param_332 = _e687;
param_333 = _e707;
param_334 = 6.4f;
param_335 = _e724;
let _e726 = cnSee_f((&param_330), (&param_331), (&param_332), (&param_333), (&param_334), (&param_335), (&param_336));
let _e727 = param_336;
let _e728 = ro_2;
let _e730 = (_e728 + (_e685 * _e727));
at = _e730;
let _e733 = given.uOwn[3i];
let _e734 = (_e733 < 0f);
phi_4304_ = _e734;
if _e734 {
let _e736 = at[1u];
phi_4304_ = (abs(_e736) < 0.004f);
}
let _e740 = phi_4304_;
phi_4310_ = _e740;
if _e740 {
let _e742 = rd_3[1u];
phi_4310_ = (_e742 < 0f);
}
let _e745 = phi_4310_;
phi_7615_ = _e726;
if _e745 {
let _e750 = ((_e730.xz * vec2<f32>(5f, 16f)) + vec2<f32>(0f, (_e658 * 0.25f)));
param_337 = _e750;
let _e751 = noise_ff((&param_337));
param_338 = (_e750 + vec2<f32>(9f, 9f));
let _e757 = noise_ff((&param_338));
let _e763 = normalize(reflect(_e685, normalize(vec3<f32>((0.05f * (_e751 - 0.5f)), 1f, ((0.1f + (0.3f * _e561)) * (_e757 - 0.5f))))));
r_3 = _e763;
let _e767 = r_3[1u];
param_339 = (_e730 + (_e763 * 0.01f));
param_340 = _e763;
param_341 = _e687;
param_342 = 0.02f;
param_343 = 3f;
param_344 = (_e767 < 0.75f);
let _e769 = cnSee_f((&param_339), (&param_340), (&param_341), (&param_342), (&param_343), (&param_344), (&param_345));
let _e771 = rd_3[1u];
phi_7615_ = mix(_e726, (((_e769 * (0.25f + (0.7f * pow((1f - clamp(-(_e771), 0f, 1f)), 3f)))) * vec3<f32>(0.92f, 0.97f, 1f)) + vec3<f32>(0.002f, 0.0018f, 0.0015f)), vec3(-(_e733)));
}
let _e785 = phi_7615_;
let _e786 = ro_2;
let _e788 = (_e786.xz - vec2<f32>(0.74f, 0f));
let _e789 = _e685.xz;
let _e790 = dot(_e789, _e789);
let _e791 = dot(_e788, _e789);
let _e796 = ((_e791 * _e791) - (_e790 * (dot(_e788, _e788) - 0.0225f)));
param_346 = -(_e690);
let _e798 = cU_f((&param_346));
let _e799 = (1f - _e798);
phi_7622_ = _e785;
if ((_e796 > 0f) && (_e799 > 0f)) {
let _e803 = sqrt(_e796);
let _e804 = ro_2;
let _e805 = -(_e791);
let _e809 = (_e804 + (_e685 * ((_e805 - _e803) / _e790)));
g0_ = _e809;
g1_ = (_e804 + (_e685 * ((_e805 + _e803) / _e790)));
let _e815 = g0_[1u];
let _e816 = (_e815 > 0f);
phi_4462_ = _e816;
if _e816 {
let _e818 = g1_[1u];
phi_4462_ = (_e818 < 0.632f);
}
let _e821 = phi_4462_;
phi_7623_ = _e785;
if _e821 {
let _e824 = ((_e809.xz - vec2<f32>(0.74f, 0f)) * vec2<f32>(6.6666665f, 6.6666665f));
let _e827 = vec3<f32>(_e824.x, _e824.y, 0f);
let _e828 = _e827.xzy;
n_4 = _e828;
let _e830 = given.uPhrase;
param_347 = 3i;
param_348 = (0.3f * _e830);
let _e832 = cnTint_f((&param_347), (&param_348));
let _e834 = (_e832 * (0.85f + _e830));
let _e836 = rd_3[0u];
let _e838 = rd_3[2u];
let _e843 = clamp(-(dot(_e828, normalize(vec3<f32>(_e836, 0f, _e838)))), 0f, 1f);
let _e845 = pow((1f - _e843), 3f);
let _e847 = cnL;
let _e852 = clamp(dot(_e827.xy, normalize((_e847.xz - vec2<f32>(0.74f, 0f)))), 0f, 1f);
let _e853 = g0_[1u];
phi_7617_ = _e785;
if (_e853 < 0.4f) {
let _e859 = cnI;
let _e861 = n_4[0u];
param_349 = ((_e861 - 0.6f) * 12.5f);
let _e864 = cnBump_f((&param_349));
let _e865 = g0_[1u];
let _e867 = cnHgt;
param_350 = ((_e865 - 0.22f) / (_e867 * 0.5f));
let _e870 = cnBump_f((&param_350));
let _e873 = n_4[0u];
param_351 = ((_e873 - 0.7f) * 4.5454545f);
let _e876 = cnBump_f((&param_351));
param_352 = -0.4f;
param_353 = 0.9f;
let _e879 = n_4[0u];
param_354 = _e879;
let _e880 = cnS_f((&param_352), (&param_353), (&param_354));
param_355 = 0f;
param_356 = 0.4f;
let _e882 = g0_[1u];
param_357 = _e882;
let _e883 = cnS_f((&param_355), (&param_356), (&param_357));
param_358 = (_e859 * ((((_e864 * _e870) * 2.4f) + (0.3f * _e876)) + ((0.12f * _e880) * _e883)));
let _e887 = cnWarm_f((&param_358));
phi_7617_ = ((((_e785 * 0.5f) * (0.2f + (0.8f * _e843))) + _e887) * _e834);
}
let _e891 = phi_7617_;
let _e895 = g0_[1u];
param_359 = 0.012f;
param_360 = 0f;
param_361 = abs((0.62f - _e895));
let _e898 = cnS_f((&param_359), (&param_360), (&param_361));
let _e900 = g1_[1u];
param_362 = 0.01f;
param_363 = 0f;
param_364 = abs((0.62f - _e900));
let _e903 = cnS_f((&param_362), (&param_363), (&param_364));
let _e911 = g0_[1u];
param_365 = 0.012f;
param_366 = 0f;
param_367 = abs((_e911 - 0.4f));
let _e914 = cnS_f((&param_365), (&param_366), (&param_367));
let _e917 = g1_[1u];
param_368 = 0.01f;
param_369 = 0f;
param_370 = abs((_e917 - 0.4f));
let _e920 = cnS_f((&param_368), (&param_369), (&param_370));
param_371 = 0.05f;
param_372 = 0f;
let _e923 = g0_[1u];
param_373 = _e923;
let _e924 = cnS_f((&param_371), (&param_372), (&param_373));
let _e927 = g0_[1u];
let _e930 = g1_[1u];
let _e934 = cnI;
param_374 = (_e934 * ((0.5f * ((((((_e898 + (0.7f * _e903)) * ((0.2f + (0.8f * _e845)) + (0.5f * _e852))) + (0.3f * _e914)) + (0.45f * _e920)) + (0.2f * _e924)) + ((0.15f * step(0.4f, _e927)) * step(_e930, 0.4f)))) + ((0.9f * _e845) * _e852)));
let _e940 = cnWarm_f((&param_374));
param_375 = 0f;
param_376 = 0.03f;
param_377 = _e803;
let _e944 = cnS_f((&param_375), (&param_376), (&param_377));
phi_7623_ = mix(_e785, ((_e891 * (1f - (0.75f * _e845))) + ((_e940 * _e834) * 0.55f)), vec3((_e944 * _e799)));
}
let _e949 = phi_7623_;
phi_7622_ = _e949;
}
let _e951 = phi_7622_;
let _e952 = ro_2;
let _e953 = cnL;
let _e954 = (_e952 - _e953);
let _e955 = dot(_e954, _e685);
let _e958 = given.uOwn[4i];
param_378 = -(_e958);
let _e960 = cU_f((&param_378));
let _e963 = (dot(_e954, _e954) - (_e955 * _e955));
phi_7626_ = _e951;
if (_e960 > 0f) {
let _e967 = given.uKind[1i];
let _e972 = cnI;
let _e979 = (*p_11);
let _e980 = (_e979 * 2.5f);
param_379 = vec3<f32>(_e980.x, _e980.y, (_e658 * 0.07f));
let _e985 = noise_f((&param_379));
param_380 = (_e727 - 4.2f);
let _e990 = cU_f((&param_380));
phi_7626_ = mix(_e951, ((((_e967 * _e967) + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((0.12f + (0.4f * _e569)) + ((0.5f * _e972) / (1f + (2f * _e963))))) * (0.7f + (0.5f * _e985))), vec3((_e960 * (1f - (0.72f * exp((-0.7f * _e990)))))));
}
let _e999 = phi_7626_;
let _e1000 = cnI;
let _e1002 = given.uSpace;
param_381 = (((_e1000 * (0.018f + (0.03f * _e1002))) * (1f + (1.2f * _e558))) / ((_e963 + 0.03f) + (0.05f * _e1002)));
let _e1013 = cnWarm_f((&param_381));
let _e1015 = ro_2[2u];
let _e1017 = rd_3[2u];
param_382 = 0.15f;
param_383 = 0.6f;
param_384 = (_e1015 + (_e1017 * _e727));
let _e1020 = cnS_f((&param_382), (&param_383), (&param_384));
if _e639 {
phi_7624_ = (1f + (0.9f * _e582));
} else {
phi_7624_ = 1f;
}
let _e1027 = phi_7624_;
return (_e999 + ((_e1013 * (0.1f + (0.9f * _e1020))) * _e1027));
}
fn cnGust_f(b_3: ptr<function, vec3<f32>>, row: ptr<function, f32>) -> f32 {
var param_385: f32;
var phi_7640_: f32;
let _e489 = given.uHits;
if (_e489 < 0.004f) {
phi_7640_ = 0f;
} else {
let _e492 = (*b_3)[0u];
param_385 = ((((_e492 * 0.22f) - 0.5f) + _e489) * 4f);
let _e497 = cnBump_f((&param_385));
let _e498 = (*row);
let _e500 = abs((_e498 - 2f));
phi_7640_ = ((_e497 * exp((_e500 * -0.4f))) * _e489);
}
let _e507 = phi_7640_;
return _e507;
}
fn cnOwn_f(c_9: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_386: i32;
var param_387: f32;
let _e489 = (*c_9)[3u];
let _e490 = i32(_e489);
let _e492 = cnLv[_e490];
param_386 = _e490;
param_387 = (0.05f + (0.17f * _e492));
let _e495 = cnTint_f((&param_386), (&param_387));
return _e495;
}
fn cnHow_f(b_4: ptr<function, vec3<f32>>, c_10: ptr<function, vec4<f32>>, row_1: ptr<function, f32>) -> f32 {
var param_388: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var phi_7641_: f32;
var phi_7642_: f32;
let _e499 = (*b_4)[0u];
let _e500 = (*row_1);
let _e506 = (*row_1);
param_388 = vec2<f32>(clamp((0.5f + ((_e499 + (0.4f * _e500)) * 0.13f)), 0f, 1f), clamp((1f - (_e506 * 0.08f)), 0f, 1f));
let _e511 = piece_f((&param_388));
let _e514 = (*c_10)[3u];
let _e517 = cnLv[i32(_e514)];
let _e520 = (*c_10)[2u];
let _e521 = (_e520 + 160f);
let _e529 = given.uBands[i32((_e521 - (floor((_e521 / 16f)) * 16f)))];
let _e535 = given.uEnergy;
let _e540 = (*c_10)[2u];
param_389 = _e540;
let _e541 = cnWaver_f((&param_389));
let _e544 = ((0.3f + ((((0.7f * _e517) + (0.3f * _e529)) + (0.6f * _e511.w)) * (0.55f + (0.5f * _e535)))) * (1f + (0.05f * _e541)));
let _e546 = given.uKeys;
phi_7641_ = _e544;
if (_e546 > 0.004f) {
let _e549 = (*c_10)[2u];
param_390 = _e549;
let _e550 = cnQuick_f((&param_390));
phi_7641_ = (_e544 * (1f + ((0.09f * _e546) * _e550)));
}
let _e555 = phi_7641_;
let _e556 = (*b_4);
param_391 = _e556;
let _e557 = (*row_1);
param_392 = _e557;
let _e558 = cnGust_f((&param_391), (&param_392));
let _e560 = (_e555 + (1.6f * _e558));
let _e562 = given.uCue;
phi_7642_ = _e560;
if (_e562 > 0.004f) {
let _e564 = (*row_1);
param_393 = ((((_e564 * 0.09f) - 1f) + _e562) * 1.3f);
let _e569 = cnBump_f((&param_393));
phi_7642_ = (_e560 + (_e562 * _e569));
}
let _e573 = phi_7642_;
param_394 = 13f;
param_395 = 4f;
let _e574 = (*row_1);
param_396 = _e574;
let _e575 = cnS_f((&param_394), (&param_395), (&param_396));
let _e580 = given.uOwn[2i];
param_397 = _e580;
let _e581 = cU_f((&param_397));
return (_e573 * mix((0.06f + (0.94f * _e575)), 0.8f, (0.6f * _e581)));
}
fn cnOff_f(row_2: ptr<function, f32>) -> f32 {
var phi_7627_: f32;
let _e486 = (*row_2);
let _e490 = cnGap;
let _e494 = given.uOwn[6i];
if (_e494 < 0f) {
phi_7627_ = (1f + _e494);
} else {
phi_7627_ = 1f;
}
let _e498 = phi_7627_;
return ((fract(((_e486 * 0.618f) + 0.1f)) * _e490) * _e498);
}
fn cnStand_f(cell: ptr<function, f32>, row_3: ptr<function, f32>, c_11: ptr<function, vec4<f32>>) -> vec3<f32> {
var j_1: vec4<f32>;
var param_398: f32;
var param_399: f32;
var param_400: vec2<f32>;
var param_401: f32;
var phi_7628_: f32;
var phi_7629_: f32;
var phi_7638_: f32;
var phi_7633_: f32;
var phi_4965_: bool;
let _e493 = (*cell);
let _e494 = (*row_3);
let _e495 = (*cell);
let _e496 = (*row_3);
let _e500 = fract(((vec4<f32>(_e493, _e494, _e495, _e496) * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)) + vec4<f32>(0.37f, 0.37f, 0.37f, 0.37f)));
let _e505 = (_e500 + vec4(dot(_e500, (_e500.wzxy + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)))));
j_1 = fract(((_e505.xxyz + _e505.yzzw) * _e505.zywx));
let _e513 = j_1[3u];
let _e514 = (*row_3);
let _e518 = (*row_3);
if ((_e513 > (0.9f - (0.02f * _e514))) || (_e518 > 12f)) {
phi_7628_ = 0f;
} else {
let _e522 = j_1[2u];
let _e524 = j_1[2u];
phi_7628_ = (0.1f + ((0.34f * _e522) * _e524));
}
let _e528 = phi_7628_;
let _e530 = j_1[1u];
let _e533 = (*cell);
let _e535 = (*row_3);
let _e538 = (*cell);
let _e540 = (*row_3);
let _e543 = (((_e538 * 2f) + (_e540 * 3f)) + 200f);
(*c_11) = vec4<f32>(_e528, (0.05f + (0.03f * _e530)), ((_e533 * 3f) + (_e535 * 7f)), (_e543 - (floor((_e543 / 5f)) * 5f)));
let _e551 = given.uOwn[6i];
phi_7638_ = 0.35f;
phi_7633_ = 0.44f;
if (_e551 != 0f) {
param_398 = _e551;
let _e553 = cU_f((&param_398));
param_399 = -(_e551);
let _e555 = cU_f((&param_399));
let _e556 = (*cell);
let _e557 = cnGap;
let _e561 = (*row_3);
param_400 = vec2<f32>((((_e556 * _e557) * 0.9f) + 3f), (_e561 * 0.8f));
let _e564 = noise_ff((&param_400));
let _e565 = (1f - _e555);
let _e573 = (*c_11)[0u];
let _e574 = (*row_3);
let _e579 = (*row_3);
if ((_e564 < 0.45f) || (_e579 > 12f)) {
phi_7629_ = 0f;
} else {
let _e583 = j_1[2u];
let _e585 = j_1[2u];
phi_7629_ = (0.1f + ((0.1f + ((1.1f * _e583) * _e585)) * (_e564 - 0.3f)));
}
let _e592 = phi_7629_;
(*c_11)[0u] = mix(mix(_e573, select(0.2f, 0f, (_e574 > 12f)), _e555), _e592, _e553);
phi_7638_ = (0.35f * (_e565 + (0.2f * _e553)));
phi_7633_ = (0.44f * (_e565 + (0.25f * _e553)));
}
let _e595 = phi_7638_;
let _e597 = phi_7633_;
let _e600 = given.uOwn[2i];
let _e601 = (_e600 < 0f);
phi_4965_ = _e601;
if _e601 {
let _e603 = (*c_11)[0u];
phi_4965_ = (_e603 > 0f);
}
let _e606 = phi_4965_;
if _e606 {
let _e610 = (*c_11)[0u];
(*c_11)[0u] = (_e610 * (1f - (1.9f * _e600)));
let _e613 = (*c_11)[0u];
(*c_11)[0u] = (_e613 - (0.2f * _e600));
let _e618 = (*c_11)[1u];
(*c_11)[1u] = (_e618 * (1f + (0.5f * _e600)));
}
let _e622 = given.uOwn[0i];
if (_e622 != 0f) {
let _e624 = cnSz;
let _e625 = (*c_11);
let _e627 = (_e625.xy * _e624);
(*c_11)[0u] = _e627.x;
(*c_11)[1u] = _e627.y;
}
let _e632 = (*cell);
let _e635 = j_1[0u];
let _e639 = cnGap;
let _e641 = (*row_3);
param_401 = _e641;
let _e642 = cnOff_f((&param_401));
let _e644 = cnH;
let _e645 = (*row_3);
let _e647 = (*row_3);
let _e650 = j_1[1u];
return vec3<f32>(((((_e632 + 0.5f) + ((_e635 - 0.5f) * _e597)) * _e639) + _e642), (_e644 * _e645), (((0.8f * _e647) + 0.4f) + ((_e650 - 0.4f) * _e595)));
}
fn cnMany_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var ro_3: vec3<f32>;
var rd_4: vec3<f32>;
var param_409: vec3<f32>;
var param_410: f32;
var param_411: vec2<f32>;
var sl: vec2<f32>;
var pos_2: vec3<f32>;
var n_5: vec3<f32>;
var param_412: vec2<f32>;
var param_413: vec2<f32>;
var param_414: f32;
var c_12: vec4<f32>;
var param_415: f32;
var param_416: f32;
var param_417: vec4<f32>;
var v_1: vec3<f32>;
var param_418: vec3<f32>;
var param_419: vec4<f32>;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec4<f32>;
var b_5: vec3<f32>;
var param_426: f32;
var c_13: vec4<f32>;
var param_427: f32;
var param_428: f32;
var param_429: vec4<f32>;
var o: vec2<f32>;
var param_430: f32;
var param_431: vec4<f32>;
var param_432: vec3<f32>;
var param_433: vec4<f32>;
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
var fq_1: vec2<f32>;
var param_449: f32;
var param_450: vec3<f32>;
var param_451: f32;
var fm_1: vec2<f32>;
var param_452: vec2<f32>;
var param_453: f32;
var g_1: vec2<f32>;
var param_454: f32;
var param_455: vec3<f32>;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: f32;
var param_464: vec3<f32>;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: f32;
var param_472: vec2<f32>;
var param_473: f32;
var r_4: vec3<f32>;
var param_474: vec2<f32>;
var param_475: vec2<f32>;
var param_476: f32;
var c_14: vec4<f32>;
var param_477: f32;
var param_478: f32;
var param_479: vec4<f32>;
var off: vec3<f32>;
var param_480: vec3<f32>;
var param_481: vec4<f32>;
var param_482: f32;
var param_483: f32;
var param_484: vec4<f32>;
var param_485: vec3<f32>;
var param_486: f32;
var param_487: f32;
var param_488: f32;
var param_489: vec3<f32>;
var param_490: f32;
var phi_5303_: bool;
var phi_5310_: bool;
var phi_5317_: bool;
var phi_7666_: f32;
var phi_7643_: f32;
var phi_5434_: bool;
var phi_7649_: bool;
var phi_5454_: bool;
var phi_7646_: f32;
var phi_7650_: f32;
var phi_7652_: f32;
var phi_5540_: bool;
var phi_7773_: vec3<f32>;
var phi_7654_: i32;
var phi_5595_: bool;
var phi_7860_: f32;
var phi_7890_: vec3<f32>;
var phi_7768_: vec3<f32>;
var phi_7707_: f32;
var phi_7693_: vec3<f32>;
var phi_7677_: vec3<f32>;
var phi_7655_: i32;
var phi_5730_: bool;
var phi_7671_: f32;
var phi_5828_: bool;
var phi_7672_: f32;
var phi_5905_: bool;
var phi_7714_: f32;
var phi_7700_: vec3<f32>;
var phi_7883_: f32;
var phi_7879_: vec3<f32>;
var phi_7875_: vec3<f32>;
var phi_7736_: vec3<f32>;
var phi_7790_: vec3<f32>;
var phi_7785_: vec3<f32>;
var phi_7739_: f32;
var phi_7740_: f32;
var phi_7741_: f32;
var phi_7759_: f32;
var phi_7793_: vec3<f32>;
var phi_7804_: vec3<f32>;
var phi_7803_: vec3<f32>;
var phi_7805_: vec3<f32>;
var phi_7801_: i32;
var phi_7892_: vec3<f32>;
var phi_7806_: vec3<f32>;
var local_7: vec3<f32>;
var phi_7807_: vec3<f32>;
var phi_7811_: f32;
var phi_7812_: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
let _e593 = given.uOwn[7i];
param_402 = _e593;
let _e594 = cU_f((&param_402));
param_403 = -(_e593);
let _e596 = cU_f((&param_403));
let _e599 = given.uOwn[2i];
param_404 = _e599;
let _e600 = cU_f((&param_404));
let _e603 = given.uOwn[4i];
param_405 = -(_e603);
let _e605 = cU_f((&param_405));
let _e608 = given.uOwn[3i];
param_406 = -(_e608);
let _e610 = cU_f((&param_406));
param_407 = _e608;
let _e611 = cU_f((&param_407));
let _e614 = given.uOwn[1i];
param_408 = -(_e614);
let _e616 = cU_f((&param_408));
let _e617 = (_e614 > 0f);
cnH = (0.3f + (_e614 * select(0.298f, 0.36f, _e617)));
let _e623 = given.uOwn[0i];
let _e625 = (_e623 > 0f);
cnGap = (1.6f * exp2((-(_e623) * select(1.25f, 0.95f, _e625))));
cnSz = exp2((-0.6f * _e623));
let _e632 = cnGap;
let _e633 = cnGap;
let _e636 = min(1f, ((_e632 * _e633) * 0.390625f));
let _e638 = given.uTime;
let _e653 = (vec3<f32>((0.12f * sin((_e638 * 0.037f))), (2.3f + (0.04f * sin((_e638 * 0.051f)))), -1.9f) + vec3<f32>((0.3f * _e594), ((2.6f * _e594) - (1.55f * _e596)), (-0.4f * _e594)));
ro_3 = _e653;
let _e654 = (_e614 != 0f);
phi_5303_ = _e654;
if !(_e654) {
phi_5303_ = (_e599 != 0f);
}
let _e658 = phi_5303_;
phi_5310_ = _e658;
if !(_e658) {
phi_5310_ = (_e593 != 0f);
}
let _e662 = phi_5310_;
phi_5317_ = _e662;
if !(_e662) {
phi_5317_ = (_e623 < 0f);
}
let _e666 = phi_5317_;
phi_7666_ = 5f;
if _e666 {
phi_7666_ = (11f - (3f * _e594));
}
let _e670 = phi_7666_;
param_409 = vec3<f32>(-0.42f, (((-0.11f + (_e614 * select(0.1f, 0.24f, _e617))) - (0.62f * _e594)) + (0.2f * _e596)), 1f);
param_410 = 1.5f;
let _e679 = (*p_12);
param_411 = _e679;
let _e680 = cnEye_f((&param_409), (&param_410), (&param_411));
rd_4 = _e680;
let _e681 = cnH;
let _e684 = cnH;
sl = (vec2<f32>(-(_e681), 0.8f) / vec2(length(vec2<f32>(_e684, 0.8f))));
let _e690 = rd_4[2u];
let _e692 = sl[0u];
let _e695 = rd_4[1u];
let _e697 = sl[1u];
let _e699 = ((_e690 * _e692) + (_e695 * _e697));
let _e701 = ro_3[2u];
let _e702 = sl[0u];
let _e705 = ro_3[1u];
let _e706 = sl[1u];
let _e712 = (_e699 < -0.002f);
if _e712 {
let _e713 = ro_3[2u];
let _e714 = rd_4[2u];
phi_7643_ = floor(((_e713 + (_e714 * (-(((_e701 * _e702) + (_e705 * _e706))) / min(_e699, -0.001f)))) * 1.25f));
} else {
phi_7643_ = 40f;
}
let _e720 = phi_7643_;
let _e721 = cnH;
let _e723 = ro_3[1u];
let _e725 = rd_4[1u];
let _e727 = (((_e720 * _e721) - _e723) / min(_e725, -0.0001f));
let _e728 = (_e720 + 1f);
let _e730 = ro_3[2u];
let _e732 = rd_4[2u];
let _e734 = (((_e728 * 0.8f) - _e730) / max(_e732, 0.001f));
let _e735 = (_e603 > 0f);
phi_5434_ = _e735;
if !(_e735) {
phi_5434_ = (_e608 > 0f);
}
let _e739 = phi_5434_;
phi_7649_ = _e712;
if _e739 {
phi_7649_ = (_e712 && (_e720 < 14.5f));
}
let _e743 = phi_7649_;
let _e744 = rd_4[1u];
let _e745 = (_e744 < 0f);
phi_5454_ = _e745;
if _e745 {
let _e747 = cnH;
phi_5454_ = ((_e727 < _e734) || (_e747 < 0.01f));
}
let _e751 = phi_5454_;
let _e752 = select(_e734, _e727, _e751);
let _e755 = given.uRes[1u];
let _e758 = (_e653 + (_e680 * _e752));
pos_2 = _e758;
n_5 = select(vec3<f32>(0f, 0f, -1f), vec3<f32>(0f, 1f, 0f), vec3(_e751));
let _e762 = pos_2[0u];
if _e751 {
let _e764 = pos_2[2u];
phi_7646_ = _e764;
} else {
let _e766 = pos_2[1u];
phi_7646_ = (_e766 + (5f * _e720));
}
let _e770 = phi_7646_;
let _e771 = vec2<f32>(_e762, _e770);
if _e743 {
param_412 = (_e771 * 9f);
let _e773 = noise_ff((&param_412));
phi_7650_ = _e773;
} else {
phi_7650_ = 0f;
}
let _e775 = phi_7650_;
if _e743 {
param_413 = (_e771 * 3f);
let _e777 = noise_ff((&param_413));
phi_7652_ = ((0.35f + (0.6f * _e777)) + (0.4f * _e775));
} else {
phi_7652_ = 0f;
}
let _e783 = phi_7652_;
let _e784 = n_5;
n_5 = normalize((_e784 + (vec3<f32>((_e775 - 0.5f), 0f, 0f) * 0.4f)));
let _e791 = (_e743 && (_e720 < 14f));
phi_5540_ = _e791;
if _e791 {
phi_5540_ = ((_e610 * _e616) < 1f);
}
let _e795 = phi_5540_;
phi_7768_ = vec3<f32>(0f, 0f, 0f);
if _e795 {
phi_7773_ = vec3<f32>(0f, 0f, 0f);
phi_7654_ = 0i;
loop {
let _e797 = phi_7773_;
let _e799 = phi_7654_;
local_13 = _e797;
if (_e799 < 2i) {
let _e801 = pos_2[0u];
param_414 = _e720;
let _e802 = cnOff_f((&param_414));
let _e804 = cnGap;
param_415 = (floor((((_e801 - _e802) / _e804) - 0.5f)) + f32(_e799));
param_416 = _e720;
let _e810 = cnStand_f((&param_415), (&param_416), (&param_417));
let _e811 = param_417;
c_12 = _e811;
let _e813 = c_12[0u];
let _e817 = ((_e810 + vec3<f32>(0f, (_e813 + 0.09f), 0f)) - _e758);
v_1 = _e817;
let _e818 = dot(_e817, _e817);
let _e819 = c_12[0u];
let _e820 = (_e819 == 0f);
phi_5595_ = _e820;
if !(_e820) {
phi_5595_ = (_e818 > (1.5f * _e636));
}
let _e825 = phi_5595_;
if _e825 {
phi_7890_ = _e797;
continue;
}
param_418 = _e810;
param_419 = _e811;
param_420 = _e720;
let _e826 = cnHow_f((&param_418), (&param_419), (&param_420));
let _e827 = n_5;
let _e835 = c_12[1u];
let _e837 = v_1[1u];
let _e839 = (_e835 * max(_e837, 0f));
param_421 = (_e839 * 3.2f);
param_422 = ((_e839 * 19.2f) + 0.04f);
param_423 = length((_e758.xz - _e810.xz));
let _e848 = cnS_f((&param_421), (&param_422), (&param_423));
let _e854 = (1f - (_e818 / (1.5f * _e636)));
phi_7860_ = _e854;
if _e625 {
phi_7860_ = (_e854 * mix(1f, _e854, _e623));
}
let _e858 = phi_7860_;
param_424 = (((((clamp((dot(_e827, _e817) * inverseSqrt(_e818)), 0f, 1f) / (_e818 + 0.03f)) * (0.3f + (0.7f * _e848))) * _e826) * 0.24f) * _e858);
let _e862 = cnWarm_f((&param_424));
param_425 = _e811;
let _e863 = cnOwn_f((&param_425));
phi_7890_ = (_e797 + (_e862 * _e863));
continue;
} else {
break;
}
continuing {
let _e867 = phi_7890_;
phi_7773_ = _e867;
phi_7654_ = (_e799 + 1i);
}
}
let _e1542 = local_13;
phi_7768_ = _e1542;
}
let _e870 = phi_7768_;
phi_7707_ = 0f;
phi_7693_ = vec3<f32>(0f, 0f, 0f);
phi_7677_ = vec3<f32>(0f, 0f, 0f);
phi_7655_ = 0i;
loop {
let _e872 = phi_7707_;
let _e874 = phi_7693_;
let _e876 = phi_7677_;
let _e878 = phi_7655_;
local_8 = _e872;
local_9 = _e872;
local_10 = _e872;
local_11 = _e874;
local_12 = _e876;
if (_e878 < 13i) {
let _e880 = f32(_e878);
if (_e880 >= _e670) {
break;
}
let _e883 = (min(_e720, 12f) - _e880);
let _e886 = ro_3[2u];
let _e888 = rd_4[2u];
let _e890 = (((0.8f * (_e883 + 0.5f)) - _e886) / max(_e888, 0.05f));
let _e891 = (_e890 < 0f);
phi_5730_ = _e891;
if !(_e891) {
let _e893 = ro_3[1u];
let _e894 = rd_4[1u];
let _e897 = cnH;
phi_5730_ = (((_e893 + (_e894 * _e890)) - (_e897 * _e883)) > select(1.25f, 2.4f, (_e670 > 5f)));
}
let _e904 = phi_5730_;
if _e904 {
phi_7883_ = _e872;
phi_7879_ = _e874;
phi_7875_ = _e876;
continue;
}
let _e906 = ro_3[0u];
let _e908 = rd_4[0u];
param_426 = _e883;
let _e911 = cnOff_f((&param_426));
let _e913 = cnGap;
param_427 = floor((((_e906 + (_e908 * _e890)) - _e911) / _e913));
param_428 = _e883;
let _e916 = cnStand_f((&param_427), (&param_428), (&param_429));
let _e917 = param_429;
c_13 = _e917;
b_5 = _e916;
let _e919 = c_13[0u];
let _e923 = ((_e916 + vec3<f32>(0f, (_e919 + 0.07f), 0f)) - _e653);
let _e924 = cnF;
let _e925 = dot(_e923, _e924);
let _e926 = c_13[0u];
if ((_e926 == 0f) || (_e925 < 0.4f)) {
phi_7883_ = _e872;
phi_7879_ = _e874;
phi_7875_ = _e876;
continue;
}
let _e930 = (1.5f / _e925);
let _e931 = ((1.2f / _e755) / _e930);
let _e932 = (*p_12);
let _e935 = cnRt;
let _e937 = cnV;
let _e940 = ((_e932 / vec2(_e930)) - vec2<f32>(dot(_e923, _e935), dot(_e923, _e937)));
o = _e940;
let _e941 = dot(_e940, _e940);
if _e625 {
phi_7671_ = (0.22f * _e636);
} else {
phi_7671_ = 0.22f;
}
let _e944 = phi_7671_;
let _e947 = clamp((1f - (_e941 / _e944)), 0f, 1f);
let _e948 = (_e947 == 0f);
phi_5828_ = _e948;
if _e948 {
let _e950 = o[0u];
phi_5828_ = (abs(_e950) > (0.1f + (0.3f * _e600)));
}
let _e956 = phi_5828_;
if _e956 {
phi_7883_ = _e872;
phi_7879_ = _e874;
phi_7875_ = _e876;
continue;
}
if (_e605 > 0f) {
param_430 = (_e925 - 2f);
let _e961 = cU_f((&param_430));
phi_7672_ = exp(((_e605 * -0.16f) * _e961));
} else {
phi_7672_ = 1f;
}
let _e965 = phi_7672_;
param_431 = _e917;
let _e966 = cnOwn_f((&param_431));
param_432 = _e916;
param_433 = _e917;
param_434 = _e883;
let _e967 = cnHow_f((&param_432), (&param_433), (&param_434));
let _e974 = given.uSpace;
let _e984 = (_e876 + (((vec3<f32>(1f, 0.5f, 0.17f) * ((1f + _e605) * _e965)) * _e966) * ((((((_e967 * 0.012f) * (0.6f + (0.8f * _e974))) * _e947) * _e947) * _e947) / (_e941 + 0.022f))));
let _e986 = o[0u];
let _e990 = (abs(_e986) > (0.12f + (0.3f * _e600)));
phi_5905_ = _e990;
if !(_e990) {
let _e993 = o[1u];
phi_5905_ = (abs(_e993) > select(0.6f, 1.9f, (_e670 > 5f)));
}
let _e999 = phi_5905_;
if _e999 {
phi_7883_ = _e872;
phi_7879_ = _e874;
phi_7875_ = _e984;
continue;
}
let _e1000 = min(_e967, 1.5f);
let _e1003 = cnSz;
let _e1004 = ((0.1f + (0.08f * _e1000)) * _e1003);
let _e1006 = c_13[1u];
let _e1007 = o[0u];
let _e1008 = o[0u];
let _e1014 = sqrt(max(0f, (1f - ((_e1007 * _e1008) / (_e1006 * _e1006)))));
let _e1016 = ro_3[1u];
let _e1018 = b_5[1u];
let _e1022 = ((_e1014 * _e1006) * clamp(((_e1016 - _e1018) / _e925), 0f, 1f));
let _e1023 = b_5[1u];
let _e1024 = ro_3[1u];
let _e1029 = b_5[2u];
let _e1034 = -(_e931);
let _e1035 = o[0u];
param_435 = _e931;
param_436 = _e1034;
param_437 = (abs(_e1035) - _e1006);
let _e1038 = cnS_f((&param_435), (&param_436), (&param_437));
let _e1040 = o[1u];
let _e1041 = c_13[0u];
param_438 = _e1034;
param_439 = _e931;
param_440 = ((_e1040 - ((-0.07f - _e1041) + ((max(0f, ((_e1023 - _e1024) / _e925)) * (_e1029 - (0.8f * _e883))) * 0.9f))) + _e1022);
let _e1046 = cnS_f((&param_438), (&param_439), (&param_440));
let _e1048 = o[1u];
param_441 = _e931;
param_442 = _e1034;
param_443 = ((_e1048 - -0.07f) - _e1022);
let _e1051 = cnS_f((&param_441), (&param_442), (&param_443));
let _e1053 = (1f - _e600);
let _e1055 = ((((_e1038 * _e1046) * _e1051) * _e1053) * _e965);
let _e1056 = o[1u];
let _e1058 = max((-0.07f - _e1056), 0f);
param_444 = (((((1.7f * exp((_e1058 * -10f))) + 0.22f) * (0.45f + (0.55f * _e1014))) * _e967) * 1.2f);
let _e1069 = cnWarm_f((&param_444));
param_445 = (_e967 * 1.8f);
let _e1074 = cnWarm_f((&param_445));
let _e1075 = o[1u];
param_446 = _e931;
param_447 = _e1034;
param_448 = (abs((_e1075 - -0.07f)) - _e1022);
let _e1079 = cnS_f((&param_446), (&param_447), (&param_448));
let _e1085 = mix(_e874, (mix(((_e1069 * vec3<f32>(1f, 0.84f, 0.68f)) + (vec3<f32>(0.4f, 0.4f, 0.39f) * _e611)), _e1074, vec3((0.8f * _e1079))) * _e966), vec3(_e1055));
let _e1086 = o[0u];
let _e1088 = o[1u];
fq_1 = (vec2<f32>((_e1086 * 1.2f), (_e1088 - -0.07f)) / vec2(_e1004));
let _e1094 = c_13[2u];
param_449 = (_e1094 + 3f);
let _e1096 = cnWaver_f((&param_449));
param_450 = _e916;
param_451 = _e883;
let _e1098 = cnGust_f((&param_450), (&param_451));
let _e1101 = given.uHits;
let _e1106 = fq_1[1u];
let _e1108 = fq_1[1u];
let _e1111 = fq_1[0u];
fq_1[0u] = (_e1111 - ((((0.06f * _e1096) + ((2.5f * _e1098) * (1f - _e1101))) * _e1106) * _e1108));
let _e1116 = fq_1;
param_452 = _e1116;
param_453 = (0.25f + ((_e931 / _e1004) * 3f));
let _e1117 = cnFlame_f((&param_452), (&param_453));
fm_1 = _e1117;
let _e1120 = fm_1[0u];
fm_1[0u] = (_e1120 * (_e1053 * _e965));
phi_7714_ = _e1055;
phi_7700_ = _e1085;
if (_e600 > 0f) {
let _e1125 = ((0.11f + (1.6f * _e1006)) * _e600);
let _e1126 = c_13[2u];
param_454 = (_e1126 + 3f);
let _e1128 = cnWaver_f((&param_454));
param_455 = _e916;
param_456 = _e883;
let _e1130 = cnGust_f((&param_455), (&param_456));
let _e1138 = ((_e940 - vec2<f32>(((0.02f * _e1128) + (0.3f * _e1130)), ((_e1125 * 0.9f) - 0.16f))) / vec2(_e1125));
g_1 = _e1138;
let _e1140 = (_e931 / _e1125);
let _e1141 = (_e1034 / _e1125);
let _e1142 = (length(_e1138) - 1f);
param_457 = _e1140;
param_458 = _e1141;
param_459 = _e1142;
let _e1143 = cnS_f((&param_457), (&param_458), (&param_459));
let _e1147 = g_1[1u];
g_1[1u] = (_e1147 + 0.25f);
let _e1149 = g_1;
let _e1156 = g_1[1u];
param_460 = (((_e967 * (0.35f + (1.1f * exp((-1.8f * dot(_e1149, _e1149)))))) * (0.86f + (0.14f * cos((asin(clamp((_e1156 - 0.25f), -1f, 1f)) * 19f))))) * 1.5f);
let _e1166 = cnWarm_f((&param_460));
param_461 = _e1140;
param_462 = _e1141;
param_463 = _e1142;
let _e1168 = cnS_f((&param_461), (&param_462), (&param_463));
phi_7714_ = max(_e1055, (_e1143 * _e965));
phi_7700_ = mix(_e1085, (_e1166 * _e966), vec3((_e1168 * _e965)));
}
let _e1173 = phi_7714_;
let _e1175 = phi_7700_;
let _e1177 = fm_1[1u];
let _e1183 = fm_1[0u];
let _e1187 = fm_1[0u];
phi_7883_ = mix(mix(_e872, 1f, _e1173), 1f, _e1187);
phi_7879_ = mix(_e1175, (mix(vec3<f32>(0.8f, 0.28f, 0.06f), vec3<f32>(5f, 3.6f, 1.8f), vec3(_e1177)) * (0.6f + (0.4f * _e1000))), vec3(_e1183));
phi_7875_ = (_e984 * (1f - (0.7f * _e1173)));
continue;
} else {
break;
}
continuing {
let _e1193 = phi_7883_;
let _e1195 = phi_7879_;
let _e1197 = phi_7875_;
phi_7707_ = _e1193;
phi_7693_ = _e1195;
phi_7677_ = _e1197;
phi_7655_ = (_e878 + 1i);
}
}
phi_7736_ = vec3<f32>(0.002f, 0.0012f, 0.0008f);
if (_e735 && !(_e743)) {
param_464 = (_e680 + vec3<f32>(0.36f, 0.14f, 0f));
let _e1202 = cnSky_f((&param_464));
phi_7736_ = mix(vec3<f32>(0.002f, 0.0012f, 0.0008f), _e1202, vec3(_e603));
}
let _e1206 = phi_7736_;
let _e1207 = (_e611 > 0f);
phi_7790_ = vec3<f32>(0f, 0f, 0f);
phi_7785_ = _e1206;
if _e1207 {
let _e1208 = rd_4[1u];
let _e1215 = given.uLevel;
let _e1218 = (mix(vec3<f32>(0.5f, 0.6f, 0.76f), vec3<f32>(0.8f, 0.82f, 0.84f), vec3(clamp((0.5f - (_e1208 * 1.5f)), 0f, 1f))) * (0.75f + (0.2f * _e1215)));
param_465 = _e603;
let _e1219 = cU_f((&param_465));
phi_7790_ = _e1218;
phi_7785_ = mix(_e1206, _e1218, vec3((_e611 * (1f - _e1219))));
}
let _e1225 = phi_7790_;
let _e1227 = phi_7785_;
phi_7803_ = _e1227;
if _e743 {
if _e751 {
let _e1229 = pos_2[2u];
phi_7739_ = (_e1229 - (0.8f * _e720));
} else {
let _e1232 = cnH;
let _e1235 = pos_2[1u];
phi_7739_ = ((_e728 * _e1232) - _e1235);
}
let _e1238 = phi_7739_;
if _e751 {
phi_7740_ = (0.8f - _e1238);
} else {
let _e1240 = cnH;
phi_7740_ = (_e1240 - _e1238);
}
let _e1243 = phi_7740_;
if _e751 {
let _e1246 = rd_4[1u];
phi_7741_ = (0.02f - _e1246);
} else {
phi_7741_ = 1f;
}
let _e1250 = phi_7741_;
param_466 = 0f;
param_467 = (((3f / _e755) * _e752) / (1.5f * _e1250));
param_468 = _e1238;
let _e1253 = cnS_f((&param_466), (&param_467), (&param_468));
param_469 = 0f;
param_470 = 0.08f;
param_471 = _e1243;
let _e1256 = cnS_f((&param_469), (&param_470), (&param_471));
let _e1260 = (_e783 * ((0.2f + (0.8f * _e1253)) * (0.5f + (0.5f * _e1256))));
phi_7759_ = _e1260;
if (_e616 > 0f) {
param_472 = (_e771 * 3f);
let _e1263 = noise_ff((&param_472));
phi_7759_ = mix(_e1260, ((0.35f + (0.6f * _e1263)) + (0.4f * _e775)), _e616);
}
let _e1270 = phi_7759_;
let _e1284 = given.uLevel;
let _e1289 = (_e1227 + (((vec3<f32>(0.42f, 0.33f, 0.26f) * _e1270) * (1f + (0.5f * exp((-(_e1238) * select(60f, 40f, _e751)))))) * (_e870 + ((vec3<f32>(0.034f, 0.018f, 0.009f) * exp((_e752 * -0.16f))) * (0.5f + _e1284)))));
phi_7793_ = _e1289;
if _e1207 {
let _e1291 = n_5;
param_473 = (_e752 - 3f);
let _e1308 = cU_f((&param_473));
phi_7793_ = mix(mix(_e1289, ((((_e870 * 0.55f) + ((vec3<f32>(0.5f, 0.6f, 0.78f) * (0.28f + (0.5f * clamp(dot(_e1291, vec3<f32>(-0.36f, 0.8f, -0.48f)), 0f, 1f)))) * (0.7f + (0.3f * _e1284)))) * (0.72f + (0.28f * _e1270))) * 0.95f), vec3(_e611)), _e1225, vec3((_e611 * (1f - exp((_e1308 * -0.07f))))));
}
let _e1317 = phi_7793_;
phi_7804_ = _e1317;
if _e735 {
let _e1320 = given.uKind[1i];
let _e1326 = n_5[1u];
phi_7804_ = (_e1317 + (((((_e1320 * _e603) * _e1320) * 0.2f) * _e1270) * clamp((_e1326 + 0.2f), 0f, 1f)));
}
let _e1332 = phi_7804_;
phi_7803_ = _e1332;
}
let _e1334 = phi_7803_;
phi_7807_ = _e1334;
if (((_e610 > 0f) && _e743) && _e751) {
let _e1342 = ((_e758.xz * vec2<f32>(3f, 9f)) + vec2<f32>(0f, (_e638 * 0.3f)));
let _e1344 = rd_4[0u];
param_474 = _e1342;
let _e1345 = noise_ff((&param_474));
let _e1349 = rd_4[1u];
param_475 = (_e1342 + vec2<f32>(5f, 5f));
let _e1352 = noise_ff((&param_475));
let _e1356 = rd_4[2u];
let _e1358 = normalize(vec3<f32>((_e1344 + (0.05f * (_e1345 - 0.5f))), (-(_e1349) + (0.16f * (_e1352 - 0.5f))), _e1356));
r_4 = _e1358;
phi_7805_ = vec3<f32>(0f, 0f, 0f);
phi_7801_ = 0i;
loop {
let _e1360 = phi_7805_;
let _e1362 = phi_7801_;
local_7 = _e1360;
if (_e1362 < 3i) {
let _e1365 = (_e720 + f32(_e1362));
let _e1366 = pos_2[0u];
let _e1368 = r_4[0u];
let _e1372 = pos_2[2u];
let _e1376 = r_4[2u];
param_476 = _e1365;
let _e1380 = cnOff_f((&param_476));
let _e1382 = cnGap;
param_477 = floor((((_e1366 + ((_e1368 * ((0.8f * (_e1365 + 0.5f)) - _e1372)) / max(_e1376, 0.1f))) - _e1380) / _e1382));
param_478 = _e1365;
let _e1385 = cnStand_f((&param_477), (&param_478), (&param_479));
let _e1386 = param_479;
c_14 = _e1386;
let _e1388 = c_14[0u];
if ((_e1388 == 0f) || (_e1365 > 12f)) {
phi_7892_ = _e1360;
continue;
}
let _e1392 = c_14[0u];
let _e1398 = ((_e1385 + vec3<f32>(0f, ((_e1392 + 0.1f) + (0.12f * _e600)), 0f)) - _e758);
let _e1399 = dot(_e1398, _e1358);
let _e1401 = (_e1398 - (_e1358 * _e1399));
off = _e1401;
if (_e1399 < 0f) {
phi_7892_ = _e1360;
continue;
}
let _e1403 = _e1401.xz;
let _e1406 = off[1u];
let _e1414 = (vec2<f32>(length(_e1403), _e1406) / ((vec2<f32>(0.03f, 0.08f) + (vec2<f32>(0.3f, 1f) * (0.02f * _e1399))) + vec2((0.13f * _e600))));
param_480 = _e1385;
param_481 = _e1386;
param_482 = _e1365;
let _e1415 = cnHow_f((&param_480), (&param_481), (&param_482));
let _e1424 = off[1u];
let _e1426 = off[1u];
param_483 = (_e1415 * ((2.6f * exp(-(dot(_e1414, _e1414)))) + ((0.06f / (0.08f + (dot(_e1403, _e1403) * 20f))) * exp(((-(_e1424) * _e1426) * 9f)))));
let _e1433 = cnWarm_f((&param_483));
param_484 = _e1386;
let _e1434 = cnOwn_f((&param_484));
phi_7892_ = (_e1360 + (_e1433 * _e1434));
continue;
} else {
break;
}
continuing {
let _e1438 = phi_7892_;
phi_7805_ = _e1438;
phi_7801_ = (_e1362 + 1i);
}
}
if _e735 {
param_485 = (_e1358 + vec3<f32>(0.36f, 0.14f, 0f));
let _e1442 = cnSky_f((&param_485));
phi_7806_ = ((_e1442 * _e603) * 0.6f);
} else {
phi_7806_ = vec3<f32>(0f, 0f, 0f);
}
let _e1446 = phi_7806_;
let _e1448 = local_7;
let _e1450 = rd_4[1u];
let _e1460 = pos_2[2u];
param_486 = 0f;
param_487 = 0.06f;
param_488 = (_e1460 - (0.8f * _e720));
let _e1463 = cnS_f((&param_486), (&param_487), (&param_488));
phi_7807_ = mix(_e1334, ((_e1334 * 0.12f) + ((_e1448 + _e1446) * (0.35f + (0.65f * pow((1f - clamp(-(_e1450), 0f, 1f)), 3f))))), vec3((_e610 * max(_e616, _e1463))));
}
let _e1469 = phi_7807_;
phi_7812_ = _e1469;
if (_e605 > 0f) {
let _e1473 = given.uKind[1i];
let _e1477 = given.uLevel;
let _e1482 = (*p_12)[1u];
let _e1485 = (*p_12);
let _e1486 = (_e1485 * 1.5f);
param_489 = vec3<f32>(_e1486.x, _e1486.y, (_e638 * 0.06f));
let _e1491 = noise_f((&param_489));
if _e743 {
param_490 = (_e752 - 1.5f);
let _e1499 = cU_f((&param_490));
phi_7811_ = exp(((_e605 * -0.24f) * _e1499));
} else {
let _e1502 = (1f - _e605);
phi_7811_ = (_e1502 * _e1502);
}
let _e1505 = phi_7811_;
phi_7812_ = mix((((((_e1473 * _e1473) + vec3<f32>(0.08f, 0.08f, 0.08f)) * (0.16f + (0.4f * _e1477))) * ((0.8f + (0.5f * _e1482)) + (0.2f * _e1491))) * _e605), _e1469, vec3(_e1505));
}
let _e1509 = phi_7812_;
let _e1511 = local_8;
let _e1513 = local_9;
let _e1515 = local_10;
let _e1518 = local_11;
let _e1521 = local_12;
return (mix(_e1509, _e1518, vec3<f32>(_e1511, _e1513, _e1515)) + _e1521);
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_491: vec2<f32>;
var param_492: vec2<f32>;
var param_493: vec3<f32>;
var phi_7897_: i32;
var phi_7898_: vec3<f32>;
let _e491 = given.uOwn[1i];
let _e492 = (_e491 > 0f);
cnW = (1.42f * (1f + (_e491 * select(-0.7f, -0.22f, _e492))));
cnSP = (0.8f + (_e491 * select(0.1f, 0.6f, _e492)));
cnRi = exp2((-(_e491) * select(2.2f, 0.25f, _e492)));
phi_7897_ = 0i;
loop {
let _e505 = phi_7897_;
if (_e505 < 5i) {
let _e509 = given.uKind[_e505];
let _e510 = (_e509 * _e509);
cnT[_e505] = (min((_e510 / vec3(max(dot(_e510, vec3<f32>(0.35f, 0.5f, 0.15f)), 0.08f))), vec3<f32>(1.7f, 1.7f, 1.7f)) * vec3<f32>(1.06f, 0.92f, 1f));
continue;
} else {
break;
}
continuing {
phi_7897_ = (_e505 + 1i);
}
}
let _e520 = given.uDrone;
let _e522 = given.uPad;
let _e524 = given.uTexture;
let _e526 = given.uPhrase;
let _e528 = given.uLevel;
cnLv = array<f32, 5>(_e520, _e522, _e524, _e526, _e528);
let _e531 = given.uVar;
if (_e531 > 0.5f) {
let _e533 = (*p_13);
param_491 = _e533;
let _e534 = cnMany_f((&param_491));
phi_7898_ = _e534;
} else {
let _e535 = (*p_13);
param_492 = _e535;
let _e536 = cnOne_f((&param_492));
phi_7898_ = _e536;
}
let _e538 = phi_7898_;
param_493 = _e538;
let _e539 = screenOf_f((&param_493));
return _e539;
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_494: f32;
var phi_7899_: f32;
let _e489 = given.uStand[0u];
param_494 = _e489;
let _e490 = rot_f((&param_494));
let _e491 = (*p_14);
(*p_14) = (_e490 * _e491);
let _e495 = given.uBend[0u];
if (_e495 > 1.5f) {
let _e497 = (6.2831855f / _e495);
let _e498 = (*p_14);
let _e499 = length(_e498);
if (_e499 > 0.00001f) {
let _e502 = (*p_14)[1u];
let _e504 = (*p_14)[0u];
phi_7899_ = atan2(_e502, _e504);
} else {
phi_7899_ = 0f;
}
let _e507 = phi_7899_;
let _e514 = abs(((_e507 - (floor((_e507 / _e497)) * _e497)) - (3.1415927f / _e495)));
(*p_14) = (vec2<f32>(cos(_e514), sin(_e514)) * _e499);
}
let _e521 = given.uBend[1u];
let _e523 = (*p_14);
let _e524 = (*p_14);
let _e529 = (*p_14);
(*p_14) = (_e529 * max(0.2f, (1f + ((0.55f * _e521) * dot(_e523, _e524)))));
let _e533 = given.uBend[2u];
let _e536 = (*p_14)[1u];
let _e539 = given.uTime;
let _e543 = (*p_14)[1u];
let _e551 = (*p_14)[0u];
let _e556 = (*p_14)[0u];
let _e565 = (*p_14);
(*p_14) = (_e565 + (vec2<f32>((sin(((_e536 * 9f) + (_e539 * 0.53f))) + (0.6f * sin(((_e543 * 21f) - (_e539 * 0.71f))))), (sin(((_e551 * 8f) - (_e539 * 0.47f))) + (0.6f * sin(((_e556 * 19f) + (_e539 * 0.67f)))))) * (0.02f * _e533)));
let _e567 = (*p_14);
let _e570 = given.uStand[3u];
let _e574 = given.uStand;
return ((_e567 / vec2(_e570)) + _e574.yz);
}
fn main_1() {
var param_495: vec2<f32>;
var param_496: vec2<f32>;
var param_497: vec3<f32>;
var param_498: vec2<f32>;
var param_499: vec3<f32>;
var param_500: f32;
var param_501: vec3<f32>;
var param_502: vec2<f32>;
var phi_7465_: vec2<f32>;
var phi_7466_: vec3<f32>;
let _e494 = gl_FragCoord_1[0u];
let _e497 = given.uRes[1u];
let _e499 = gl_FragCoord_1[1u];
let _e501 = gl_FragCoord_1;
let _e506 = vec4<f32>(_e494, (_e497 - _e499), _e501.z, _e501.w).xy;
let _e508 = given.uRes;
let _e512 = ((_e506 - (_e508 * 0.5f)) / vec2(_e497));
let _e514 = given.uSize;
let _e517 = (_e512 / vec2((0.5f + _e514)));
let _e519 = given.uWorld;
let _e520 = (_e519 > 0.5f);
phi_7465_ = _e517;
if _e520 {
param_495 = _e517;
let _e521 = worldStand_f((&param_495));
phi_7465_ = _e521;
}
let _e523 = phi_7465_;
param_496 = _e523;
let _e524 = render_f((&param_496));
let _e525 = max(_e524, vec3<f32>(0f, 0f, 0f));
phi_7466_ = _e525;
if _e520 {
param_497 = _e525;
param_498 = _e512;
let _e526 = worldColour_f((&param_497), (&param_498));
phi_7466_ = _e526;
}
let _e528 = phi_7466_;
param_499 = _e528;
let _e530 = given.uHue;
param_500 = _e530;
let _e531 = hueShift_f((&param_499), (&param_500));
param_501 = _e531;
let _e532 = grade_f((&param_501));
let _e534 = given.uTime;
param_502 = (_e506 + vec2((fract(_e534) * 91.7f)));
let _e539 = hash21_f((&param_502));
let _e544 = clamp((_e532 + vec3(((_e539 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e544.x, _e544.y, _e544.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
