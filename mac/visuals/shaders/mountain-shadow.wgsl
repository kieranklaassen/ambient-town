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
var<private> msPx: f32;
var<private> msForm: f32;
var<private> msNight: f32;
var<private> msWin: f32;
var<private> msSun: vec3<f32>;
var<private> msTop: vec3<f32>;
var<private> msMid: vec3<f32>;
var<private> msLow: vec3<f32>;
var<private> msAmb: vec3<f32>;
var<private> msRock: vec3<f32>;
var<private> msSnow: f32;
var<private> msFog: f32;
var<private> msAsp: f32;
var<private> msLc: f32;
var<private> msAy: f32;
var<private> msAx: f32;
var<private> msKl: f32;
var<private> msKr: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e489 = (*p);
(*p) = fract((_e489 * vec2<f32>(105.354f, 406.228f)));
let _e492 = (*p);
let _e493 = (*p);
let _e496 = (*p);
(*p) = (_e496 + vec2(dot(_e492, (_e493 + vec2<f32>(47.04f, 47.04f)))));
let _e500 = (*p)[0u];
let _e502 = (*p)[1u];
return fract((_e500 * _e502));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e489 = (*c);
let _e497 = (*c)[2u];
let _e501 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e489.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e501)) * _e497);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e491 = (*c_1);
let _e496 = (*c_1);
let _e502 = (*c_1)[2u];
let _e504 = (*c_1)[1u];
let _e507 = mix(vec4<f32>(_e491.z, _e491.y, -1f, 0.6666667f), vec4<f32>(_e496.y, _e496.z, 0f, -0.33333334f), vec4(step(_e502, _e504)));
q = _e507;
let _e510 = (*c_1)[0u];
let _e515 = (*c_1)[0u];
let _e520 = q[0u];
let _e521 = (*c_1)[0u];
r = mix(vec4<f32>(_e507.x, _e507.y, _e507.w, _e510), vec4<f32>(_e515, _e507.y, _e507.z, _e507.x), vec4(step(_e520, _e521)));
let _e526 = r[0u];
let _e528 = r[3u];
let _e530 = r[1u];
let _e532 = (_e526 - min(_e528, _e530));
let _e534 = r[2u];
let _e535 = r[3u];
let _e536 = r[1u];
let _e543 = r[0u];
let _e546 = r[0u];
return vec3<f32>(abs((_e534 + ((_e535 - _e536) / ((6f * _e532) + 0.000001f)))), (_e532 / (_e543 + 0.000001f)), _e546);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5998_: bool;
let _e493 = given.uCalm;
let _e494 = (_e493 <= 0f);
phi_5998_ = _e494;
if _e494 {
let _e496 = given.uPull;
phi_5998_ = (_e496 <= 0f);
}
let _e499 = phi_5998_;
if _e499 {
let _e500 = (*c_2);
return _e500;
}
let _e501 = (*c_2);
param = _e501;
let _e502 = gradeToHsv_f((&param));
h = _e502;
let _e504 = given.uArcMid;
let _e506 = given.uArcWide;
let _e508 = h[0u];
let _e516 = h[1u];
let _e519 = h[2u];
param_1 = vec3<f32>(fract((_e504 + (_e506 * sin((6.2831855f * (_e508 - 0.32f)))))), (_e516 * 0.9f), _e519);
let _e521 = gradeToRgb_f((&param_1));
let _e522 = (*c_2);
let _e524 = given.uPull;
(*c_2) = mix(_e522, _e521, vec3(_e524));
let _e527 = (*c_2);
let _e529 = (*c_2);
(*c_2) = mix(_e529, vec3(dot(_e527, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e493));
let _e533 = min(_e493, 0.5f);
let _e534 = (*c_2);
return ((_e534 * (1f - (0.2f * _e533))) + vec3((0.024f * _e533)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e490 = (*turn);
let _e491 = (_e490 * 6.2831855f);
let _e492 = cos(_e491);
let _e493 = (*c_3);
let _e495 = (*c_3);
let _e500 = (*c_3);
return (((_e493 * _e492) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e495) * sin(_e491))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e500)) * (1f - _e492)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e489 = (*c_4);
return dot(_e489, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6535_: f32;
var phi_6536_: vec3<f32>;
var phi_6537_: f32;
let _e493 = (*c_5);
let _e497 = given.uTouch[0u];
(*c_5) = (min(_e493, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e497)));
let _e501 = (*c_5);
let _e504 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e501, vec3((1f + (select(1.1f, 0.7f, (_e504 < 0f)) * _e504)))), vec3<f32>(0f, 0f, 0f));
let _e512 = (*c_5);
param_2 = _e512;
let _e513 = worldLight_f((&param_2));
let _e516 = given.uTouch[3u];
phi_6535_ = _e513;
if (_e516 > 0f) {
let _e518 = (*c_5);
(*c_5) = max((_e518 + vec3((_e516 * (1f - (2f * min(_e513, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e526 = (*c_5);
param_3 = _e526;
let _e527 = worldLight_f((&param_3));
phi_6535_ = _e527;
}
let _e529 = phi_6535_;
let _e531 = given.uToned;
if (_e531 > 0f) {
let _e533 = clamp(_e529, 0f, 1f);
if (_e533 < 0.5f) {
let _e537 = given.uTones[0i];
let _e540 = given.uTones[1i];
phi_6536_ = mix(_e537, _e540, vec3(smoothstep(0f, 0.5f, _e533)));
} else {
let _e546 = given.uTones[1i];
let _e549 = given.uTones[2i];
phi_6536_ = mix(_e546, _e549, vec3(smoothstep(0.5f, 1f, _e533)));
}
let _e554 = phi_6536_;
let _e555 = (*c_5);
(*c_5) = mix(_e555, _e554, vec3(_e531));
}
let _e558 = (*c_5);
param_4 = _e558;
let _e559 = worldLight_f((&param_4));
let _e561 = (*c_5);
let _e564 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e559), _e561, vec3((1f + (select(1.2f, 1f, (_e564 < 0f)) * _e564)))), vec3<f32>(0f, 0f, 0f));
let _e574 = given.uMist[3u];
if (_e574 > 0f) {
let _e577 = (*p_1)[1u];
let _e579 = clamp((0.5f + _e577), 0f, 1f);
let _e581 = given.uMistFrom;
if (_e581 < 0f) {
phi_6537_ = mix(1f, (1f - _e579), -(_e581));
} else {
phi_6537_ = mix(1f, _e579, _e581);
}
let _e588 = phi_6537_;
let _e589 = (*c_5);
let _e591 = given.uMist;
(*c_5) = mix(_e589, _e591.xyz, vec3(clamp((_e574 * mix(1f, (1.4f * _e588), abs(_e581))), 0f, 1f)));
}
let _e600 = (*c_5);
let _e602 = given.uEdge;
let _e603 = (*p_1);
return (_e600 * (1f - (_e602 * smoothstep(0.3f, 1.05f, length((_e603 * vec2<f32>(0.8f, 1.1f)))))));
}
fn msLamp_f(q_1: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
let _e490 = (*q_1);
let _e492 = (*r_1);
let _e493 = (*r_1);
let _e497 = (*q_1);
let _e499 = (*r_1);
let _e500 = (*r_1);
let _e508 = given.uKeys;
let _e510 = (*q_1);
let _e512 = (*r_1);
let _e513 = (*r_1);
return ((exp((-(_e490) / (_e492 * _e493))) + (0.16f * exp((-(_e497) / ((_e499 * _e500) * 36f))))) + ((0.09f * _e508) * exp((-(_e510) / ((_e512 * _e513) * 160f)))));
}
fn msGlint_f(d: ptr<function, vec2<f32>>) -> f32 {
let _e489 = (*d);
let _e490 = length(_e489);
let _e501 = (*d)[1u];
let _e502 = abs(_e501);
let _e506 = (*d)[0u];
let _e513 = (*d)[0u];
let _e514 = abs(_e513);
let _e517 = (*d)[1u];
return ((((exp(((-(_e490) * _e490) * 22000f)) * 1.5f) + (0.5f * exp((_e490 * -22f)))) + (0.6f * exp(((_e502 * -500f) - (abs(_e506) * 20f))))) + (0.4f * exp(((_e514 * -500f) - (abs(_e517) * 30f)))));
}
fn msDown_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e491 = (*a);
let _e492 = (*b);
let _e493 = (*x);
return (1f - smoothstep(_e491, _e492, _e493));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e494 = (*p_2);
let _e495 = floor(_e494);
let _e496 = (*p_2);
let _e497 = fract(_e496);
f = ((_e497 * _e497) * (vec2<f32>(3f, 3f) - (_e497 * 2f)));
param_5 = _e495;
let _e502 = hash21_f((&param_5));
param_6 = (_e495 + vec2<f32>(1f, 0f));
let _e504 = hash21_f((&param_6));
let _e506 = f[0u];
param_7 = (_e495 + vec2<f32>(0f, 1f));
let _e509 = hash21_f((&param_7));
param_8 = (_e495 + vec2<f32>(1f, 1f));
let _e511 = hash21_f((&param_8));
let _e512 = f[0u];
let _e515 = f[1u];
return mix(mix(_e502, _e504, _e506), mix(_e509, _e511, _e512), _e515);
}
fn msVeil_f(c_6: ptr<function, vec3<f32>>, q_2: ptr<function, vec2<f32>>, light: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
let _e497 = given.uCue;
if (_e497 < 0.004f) {
let _e499 = (*c_6);
return _e499;
}
let _e500 = (1f - _e497);
let _e502 = (*q_2)[1u];
let _e504 = (_e502 * -5f);
let _e511 = ((0.07f + (0.13f * clamp(_e504, 0f, 1f))) + (0.1f * clamp((_e502 * 5f), 0f, 1f)));
let _e513 = (*q_2)[0u];
let _e515 = (*q_2)[1u];
let _e518 = (*q_2)[1u];
param_9 = vec2<f32>(((_e513 * 15f) - (_e515 * 6f)), ((_e518 * 12f) + (_e500 * 2f)));
let _e523 = noise_f((&param_9));
let _e525 = (*q_2)[0u];
let _e527 = (*q_2)[1u];
param_10 = vec2<f32>((_e525 * 34f), ((_e527 * 30f) + (_e500 * 4f)));
let _e532 = noise_f((&param_10));
let _e534 = ((0.6f * _e523) + (0.4f * _e532));
let _e535 = (_e534 - 0.5f);
let _e537 = (_e504 + (0.7f * _e535));
let _e539 = (*q_2)[0u];
(*q_2)[0u] = (_e539 + (0.06f * _e535));
param_11 = _e500;
param_12 = (1.55f - _e497);
param_13 = _e537;
let _e543 = msDown_f((&param_11), (&param_12), (&param_13));
let _e545 = (*q_2)[0u];
let _e547 = (*q_2)[0u];
let _e553 = (*c_6);
let _e554 = (*light);
return mix(_e553, (mix(_e554, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.8f + (0.3f * _e534))), vec3(clamp((((((smoothstep(-0.3f, 0.1f, _e537) * _e543) * exp(((-(_e545) * _e547) / (_e511 * _e511)))) * _e497) * 2.2f) * (0.15f + (1.1f * _e534))), 0f, 1f)));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e491 = (*p_3);
param_14 = _e491;
let _e492 = hash21_f((&param_14));
let _e493 = (*p_3);
param_15 = ((_e493 + vec2(_e492)) + vec2<f32>(17.3f, 17.3f));
let _e497 = hash21_f((&param_15));
return vec2<f32>(_e492, _e497);
}
fn msStars_f(p_4: ptr<function, vec2<f32>>, c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
let _e495 = (*p_4);
let _e496 = (_e495 * 46f);
let _e497 = floor(_e496);
param_16 = (_e497 + vec2<f32>(3f, 3f));
let _e499 = hash21_f((&param_16));
param_17 = _e497;
let _e500 = hash22_f((&param_17));
let _e503 = (*c_7);
let _e504 = msNight;
param_18 = 0f;
param_19 = 0.07f;
param_20 = length(((_e496 - _e497) - (vec2<f32>(0.2f, 0.2f) + (_e500 * 0.6f))));
let _e510 = msDown_f((&param_18), (&param_19), (&param_20));
return (_e503 + (((vec3<f32>(0.8f, 0.87f, 1f) * ((_e504 * step(0.8f, _e499)) * _e510)) * (_e499 - 0.6f)) * 2.2f));
}
fn msKind_f(k: ptr<function, i32>) -> f32 {
var phi_6170_: f32;
var phi_6171_: f32;
var phi_6172_: f32;
var phi_6173_: f32;
let _e489 = (*k);
if (_e489 == 0i) {
let _e492 = given.uDrone;
phi_6173_ = _e492;
} else {
let _e493 = (*k);
if (_e493 == 1i) {
let _e496 = given.uPad;
phi_6172_ = _e496;
} else {
let _e497 = (*k);
if (_e497 == 2i) {
let _e500 = given.uTexture;
phi_6171_ = _e500;
} else {
let _e501 = (*k);
if (_e501 == 3i) {
let _e504 = given.uPhrase;
phi_6170_ = _e504;
} else {
let _e506 = given.uHits;
phi_6170_ = _e506;
}
let _e508 = phi_6170_;
phi_6171_ = _e508;
}
let _e510 = phi_6171_;
phi_6172_ = _e510;
}
let _e512 = phi_6172_;
phi_6173_ = _e512;
}
let _e514 = phi_6173_;
return _e514;
}
fn msH_f(n: ptr<function, f32>) -> f32 {
let _e489 = (*n);
(*n) = fract((_e489 * 0.1031f));
let _e492 = (*n);
let _e494 = (*n);
(*n) = (_e494 * (_e492 + 33.33f));
let _e496 = (*n);
let _e497 = (*n);
let _e499 = (*n);
(*n) = (_e499 * (_e496 + _e497));
let _e501 = (*n);
return fract(_e501);
}
fn msN1_f(x_1: ptr<function, f32>) -> vec2<f32> {
var param_21: f32;
var param_22: f32;
let _e491 = (*x_1);
let _e492 = floor(_e491);
let _e493 = (*x_1);
let _e494 = (_e493 - _e492);
param_21 = _e492;
let _e495 = msH_f((&param_21));
param_22 = (_e492 + 1f);
let _e497 = msH_f((&param_22));
return vec2<f32>(mix(_e495, _e497, ((_e494 * _e494) * (3f - (2f * _e494)))), ((((_e497 - _e495) * 6f) * _e494) * (1f - _e494)));
}
fn msBand_f(y: ptr<function, f32>) -> f32 {
var param_23: f32;
var param_24: f32;
var param_25: f32;
let _e492 = (*y);
param_23 = _e492;
let _e493 = msN1_f((&param_23));
let _e496 = (*y);
param_24 = ((_e496 * 2.7f) + 9f);
let _e499 = msN1_f((&param_24));
let _e503 = (*y);
param_25 = (_e503 * 5.3f);
let _e505 = msN1_f((&param_25));
return ((0.62f + ((0.5f * _e493.x) * _e499.x)) + (0.3f * (_e505.x - 0.5f)));
}
fn msDye_f(k_1: ptr<function, i32>) -> vec3<f32> {
var c_8: vec3<f32>;
let _e490 = (*k_1);
let _e493 = given.uKind[_e490];
c_8 = _e493;
let _e495 = c_8[0u];
let _e497 = c_8[1u];
let _e499 = c_8[2u];
return mix(vec3<f32>(0.8f, 0.8f, 0.8f), (_e493 / vec3(max(max(_e495, max(_e497, _e499)), 0.2f))), vec3<f32>(0.6f, 0.6f, 0.6f));
}
fn msTrees_f(q_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var phi_6175_: vec2<f32>;
var phi_6174_: i32;
var local: vec2<f32>;
var local_1: vec2<f32>;
let _e494 = (*q_3)[0u];
param_26 = (_e494 * 0.31f);
let _e496 = msN1_f((&param_26));
let _e499 = (*q_3)[0u];
param_27 = (_e499 * 1.3f);
let _e501 = msN1_f((&param_27));
let _e506 = (*q_3)[1u];
(*q_3)[1u] = (_e506 + ((1.6f * _e496.x) + (0.5f * _e501.x)));
let _e508 = (*q_3)[1u];
phi_6175_ = vec2<f32>(0.3f, 0.5f);
phi_6174_ = 0i;
loop {
let _e511 = phi_6175_;
let _e513 = phi_6174_;
local = _e511;
if (_e513 < 3i) {
let _e516 = (floor(_e508) - f32(_e513));
let _e517 = (*q_3)[0u];
param_28 = (_e516 + 11f);
let _e519 = msH_f((&param_28));
let _e521 = (_e517 + (_e519 * 9f));
let _e522 = floor(_e521);
param_29 = (_e522 + (_e516 * 57f));
let _e525 = msH_f((&param_29));
let _e526 = (*q_3)[1u];
let _e530 = ((_e526 - _e516) / (1.7f + (1.2f * _e525)));
let _e535 = (((_e521 - _e522) - 0.5f) + ((_e525 - 0.5f) * 0.4f));
local_1 = mix(_e511, vec2<f32>((((0.5f + (0.55f * _e530)) - (_e535 * 0.7f)) * (0.75f + (0.5f * _e525))), fract((_e525 * 7.3f))), vec2((smoothstep(0f, 0.16f, ((0.85f * (1f - _e530)) - abs((_e535 * 2f)))) * step(_e530, 1f))));
continue;
} else {
break;
}
continuing {
let _e561 = local_1;
phi_6175_ = _e561;
phi_6174_ = (_e513 + 1i);
}
}
let _e558 = local;
return _e558;
}
fn msN2_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
let _e494 = (*p_5);
let _e495 = floor(_e494);
let _e496 = (*p_5);
let _e497 = (_e496 - _e495);
let _e501 = ((_e497 * _e497) * (vec2<f32>(3f, 3f) - (_e497 * 2f)));
u = _e501;
param_30 = _e495;
let _e505 = hash21_f((&param_30));
param_31 = (_e495 + vec2<f32>(1f, 0f));
let _e507 = hash21_f((&param_31));
param_32 = (_e495 + vec2<f32>(0f, 1f));
let _e509 = hash21_f((&param_32));
param_33 = (_e495 + vec2<f32>(1f, 1f));
let _e511 = hash21_f((&param_33));
let _e514 = (((_e505 - _e507) - _e509) + _e511);
let _e515 = (_e507 - _e505);
let _e517 = u[0u];
let _e520 = (_e509 - _e505);
let _e522 = u[1u];
let _e525 = u[0u];
let _e527 = u[1u];
let _e534 = (((_e497 * 6f) * (vec2<f32>(1f, 1f) - _e497)) * (vec2<f32>(_e515, _e520) + (_e501.yx * _e514)));
return vec3<f32>((((_e505 + (_e515 * _e517)) + (_e520 * _e522)) + ((_e514 * _e525) * _e527)), _e534.x, _e534.y);
}
fn msFace_f(q_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var n_1: vec3<f32>;
var param_34: vec2<f32>;
var phi_6181_: f32;
var phi_6180_: f32;
var phi_6179_: mat2x2<f32>;
var phi_6178_: vec3<f32>;
var phi_6177_: i32;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: mat2x2<f32>;
var local_6: vec3<f32>;
phi_6181_ = 1f;
phi_6180_ = 0.5f;
phi_6179_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_6178_ = vec3<f32>(0f, 0f, 0f);
phi_6177_ = 0i;
loop {
let _e492 = phi_6181_;
let _e494 = phi_6180_;
let _e496 = phi_6179_;
let _e498 = phi_6178_;
let _e500 = phi_6177_;
local_2 = _e498;
if (_e500 < 4i) {
let _e502 = (*q_4);
param_34 = _e502;
let _e503 = msN2_f((&param_34));
n_1 = _e503;
let _e505 = n_1[0u];
let _e508 = n_1[0u];
let _e518 = ((((_e503.yz * (select(1f, -1f, (_e505 > 0.5f)) * 2f)) * _e496) * _e494) * _e492);
let _e524 = (*q_4);
(*q_4) = (((mat2x2<f32>(vec2<f32>(0.96f, 0.28f), vec2<f32>(-0.28f, 0.96f)) * _e524) * 2.07f) + vec2<f32>(3.7f, 3.7f));
local_3 = (_e492 * 1.7f);
local_4 = (_e494 * 0.5f);
local_5 = (mat2x2<f32>(vec2<f32>(0.96f, 0.28f), vec2<f32>(-0.28f, 0.96f)) * _e496);
local_6 = (_e498 + vec3<f32>(_e518.x, _e518.y, ((1f - abs(((2f * _e508) - 1f))) * _e494)));
continue;
} else {
break;
}
continuing {
let _e536 = local_3;
phi_6181_ = _e536;
let _e539 = local_4;
phi_6180_ = _e539;
let _e542 = local_5;
phi_6179_ = _e542;
let _e545 = local_6;
phi_6178_ = _e545;
phi_6177_ = (_e500 + 1i);
}
}
let _e533 = local_2;
return _e533;
}
fn msIn_f(d_1: ptr<function, f32>) -> f32 {
let _e489 = msPx;
let _e491 = msPx;
let _e492 = (*d_1);
return (1f - smoothstep(-(_e489), _e491, _e492));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e489 = (*x_2);
let _e491 = (clamp(_e489, 0f, 1f) * 15f);
let _e493 = i32(floor(_e491));
let _e496 = given.uBands[_e493];
let _e501 = given.uBands[min((_e493 + 1i), 15i)];
return mix(_e496, _e501, fract(_e491));
}
fn msStep_f(v: ptr<function, vec2<f32>>, n_2: ptr<function, f32>) -> vec2<f32> {
let _e491 = (*v)[0u];
let _e492 = (*n_2);
let _e493 = (_e491 * _e492);
let _e494 = floor(_e493);
let _e495 = (_e493 - _e494);
let _e497 = (*v);
let _e499 = (*n_2);
let _e502 = (*v)[1u];
let _e509 = given.uOwn[7i];
return mix(_e497, vec2<f32>(((_e494 + smoothstep(0f, 0.32f, _e495)) / _e499), (_e502 * select(0.12f, 2.6f, (_e495 < 0.32f)))), vec2(max(-(_e509), 0f)));
}
fn msRidge_f(x_3: ptr<function, f32>) -> vec2<f32> {
var n_3: vec2<f32>;
var param_35: f32;
var m: vec2<f32>;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: f32;
var phi_6176_: vec2<f32>;
let _e495 = (*x_3);
param_35 = _e495;
let _e496 = msN1_f((&param_35));
n_3 = _e496;
let _e498 = n_3[0u];
let _e503 = n_3[0u];
let _e506 = sign(((2f * _e503) - 1f));
let _e510 = n_3[1u];
let _e512 = msForm;
let _e516 = (0.12f + (0.75f * max(-(_e512), 0f)));
let _e517 = n_3[0u];
let _e520 = mix((1f - abs(((2f * _e498) - 1f))), (0.2f + (0.8f * _e517)), _e516);
let _e521 = n_3[1u];
let _e524 = (*x_3);
param_36 = ((_e524 * 2.7f) + 5.3f);
let _e527 = msN1_f((&param_36));
m = _e527;
let _e529 = m[0u];
let _e534 = m[0u];
let _e537 = sign(((2f * _e534) - 1f));
let _e541 = m[1u];
let _e543 = msForm;
let _e546 = (0.42f * (1f + (0.5f * _e543)));
let _e548 = (0.75f + (_e546 * (1f - abs(((2f * _e529) - 1f)))));
let _e554 = vec2<f32>((_e520 * _e548), ((mix(((_e506 * -2f) * _e510), (0.8f * _e521), _e516) * _e548) + ((_e520 * _e546) * ((_e537 * -5.4f) * _e541))));
let _e557 = given.uOwn[7i];
phi_6176_ = _e554;
if (_e557 < 0f) {
param_37 = _e554;
param_38 = 3.1f;
let _e559 = msStep_f((&param_37), (&param_38));
phi_6176_ = _e559;
}
let _e561 = phi_6176_;
return _e561;
}
fn msHorn_f(x_4: ptr<function, f32>, at: ptr<function, f32>, top: ptr<function, f32>, steep: ptr<function, f32>, fall: ptr<function, f32>) -> vec2<f32> {
var phi_6264_: f32;
let _e493 = (*x_4);
let _e494 = (*at);
let _e495 = (_e493 - _e494);
if (_e495 < 0f) {
let _e497 = (*steep);
phi_6264_ = _e497;
} else {
let _e498 = (*steep);
let _e499 = (*fall);
phi_6264_ = (_e498 * _e499);
}
let _e502 = phi_6264_;
let _e507 = exp(((-(abs(_e495)) * _e502) * 2.9411764f));
let _e508 = (*top);
return vec2<f32>((_e508 - (0.34f * (1f - _e507))), ((-(sign(_e495)) * _e502) * _e507));
}
fn msWall_f(x_5: ptr<function, f32>) -> vec2<f32> {
var a_1: vec2<f32>;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var b_1: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var c_9: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var d_2: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var m_1: vec2<f32>;
var r_2: vec2<f32>;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
let _e518 = msForm;
let _e520 = (1f + (0.45f * _e518));
let _e522 = (*x_5);
param_39 = _e522;
param_40 = -0.2f;
param_41 = 0.36f;
param_42 = (1.5f * _e520);
param_43 = 0.85f;
let _e523 = msHorn_f((&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
a_1 = _e523;
let _e525 = (*x_5);
param_44 = _e525;
param_45 = 0.27f;
param_46 = 0.235f;
param_47 = (1.1f * _e520);
param_48 = 0.8f;
let _e526 = msHorn_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
b_1 = _e526;
let _e528 = (*x_5);
param_49 = _e528;
param_50 = -0.74f;
param_51 = 0.24f;
param_52 = (0.8f * _e520);
param_53 = 1.5f;
let _e529 = msHorn_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
c_9 = _e529;
let _e531 = (*x_5);
param_54 = _e531;
param_55 = 0.82f;
param_56 = 0.26f;
param_57 = (0.75f * _e520);
param_58 = 1.2f;
let _e532 = msHorn_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
d_2 = _e532;
let _e534 = a_1[0u];
let _e536 = b_1[0u];
let _e539 = select(_e526, _e523, vec2((_e534 > _e536)));
m_1 = _e539;
let _e541 = m_1[0u];
let _e543 = c_9[0u];
let _e546 = select(_e529, _e539, vec2((_e541 > _e543)));
m_1 = _e546;
let _e547 = m_1[0u];
let _e549 = d_2[0u];
m_1 = select(_e532, _e546, vec2((_e547 > _e549)));
let _e553 = (*x_5);
param_59 = ((_e553 * 5.3f) + 2.4f);
let _e556 = msRidge_f((&param_59));
r_2 = _e556;
let _e559 = given.uOwn[7i];
if (_e559 < 0f) {
let _e561 = m_1;
let _e563 = r_2[0u];
let _e566 = r_2[1u];
param_60 = (_e561 + vec2<f32>((0.03f * _e563), (0.03f * _e566)));
param_61 = 8.5f;
let _e570 = msStep_f((&param_60), (&param_61));
return _e570;
}
let _e571 = m_1[0u];
let _e573 = r_2[0u];
let _e578 = m_1[1u];
let _e580 = r_2[1u];
return vec2<f32>((_e571 + (0.055f * (_e573 - 0.45f))), (_e578 + (_e580 * 0.1166f)));
}
fn msDip_f(x_6: ptr<function, f32>) -> f32 {
var param_62: f32;
let _e490 = (*x_6);
param_62 = _e490;
let _e491 = msN1_f((&param_62));
return (_e491.x - 0.5f);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_374_: bool;
var phi_381_: bool;
var phi_388_: bool;
let _e490 = (*uv)[0u];
let _e491 = (_e490 < 0f);
phi_374_ = _e491;
if !(_e491) {
let _e493 = (*uv)[0u];
phi_374_ = (_e493 > 1f);
}
let _e496 = phi_374_;
phi_381_ = _e496;
if !(_e496) {
let _e499 = (*uv)[1u];
phi_381_ = (_e499 < 0f);
}
let _e502 = phi_381_;
phi_388_ = _e502;
if !(_e502) {
let _e505 = (*uv)[1u];
phi_388_ = (_e505 > 1f);
}
let _e508 = phi_388_;
if _e508 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e509 = (*uv);
let _e510 = textureSample(uMapT, uMapS, _e509);
return _e510;
}
fn msTorn_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
let _e493 = (*p_6);
let _e496 = given.uTravel;
param_63 = ((_e493 * vec2<f32>(3.1f, 9f)) + vec2((_e496 * 0.012f)));
let _e500 = noise_f((&param_63));
let _e501 = (*p_6);
param_64 = ((_e501 * vec2<f32>(4f, 7f)) + vec2<f32>(5f, 5f));
let _e504 = noise_f((&param_64));
let _e508 = (*p_6);
param_65 = ((_e508 * vec2<f32>(13f, 31f)) + vec2<f32>(2f, 2f));
let _e511 = noise_f((&param_65));
let _e512 = (*p_6);
param_66 = ((_e512 * vec2<f32>(15f, 27f)) + vec2<f32>(8f, 8f));
let _e515 = noise_f((&param_66));
return (((vec2<f32>(_e500, _e504) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.42f, 0.2f)) + ((vec2<f32>(_e511, _e515) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.12f, 0.07f)));
}
fn msTerrace_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var p0_: vec2<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var hut: vec2<f32>;
var hp: vec2<f32>;
var param_69: vec2<f32>;
var heard: vec4<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var m2_: vec2<f32>;
var param_76: f32;
var m3_: vec2<f32>;
var param_77: f32;
var m4_: vec2<f32>;
var param_78: f32;
var param_79: f32;
var tops: array<f32, 5>;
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
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var g: vec3<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var tr: vec2<f32>;
var param_104: vec2<f32>;
var param_105: i32;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: vec2<f32>;
var tr_1: vec2<f32>;
var param_109: vec2<f32>;
var param_110: i32;
var param_111: vec2<f32>;
var param_112: i32;
var param_113: i32;
var param_114: i32;
var param_115: i32;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec3<f32>;
var param_121: i32;
var param_122: i32;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: vec3<f32>;
var q_5: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var wq: vec2<f32>;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var hd: vec4<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var phi_3642_: bool;
var phi_6471_: f32;
var phi_6429_: f32;
var phi_6265_: i32;
var phi_6269_: i32;
var phi_6266_: i32;
var phi_4019_: bool;
var phi_6507_: i32;
var phi_6372_: vec3<f32>;
var phi_6345_: f32;
var phi_6268_: i32;
var phi_6267_: i32;
var phi_6270_: f32;
var phi_6271_: f32;
var phi_6274_: f32;
var phi_6276_: f32;
var phi_6277_: f32;
var phi_6278_: f32;
var phi_6279_: f32;
var phi_6284_: f32;
var phi_6285_: f32;
var phi_6286_: f32;
var phi_6291_: f32;
var phi_6292_: f32;
var phi_6295_: vec3<f32>;
var phi_6299_: vec3<f32>;
var phi_6305_: vec3<f32>;
var phi_6308_: f32;
var phi_6304_: vec3<f32>;
var phi_6307_: f32;
var phi_6314_: vec3<f32>;
var phi_6317_: f32;
var phi_6316_: vec3<f32>;
var phi_6321_: vec3<f32>;
var phi_6323_: vec3<f32>;
var phi_6325_: f32;
var phi_6354_: vec3<f32>;
var phi_6407_: i32;
var phi_6382_: i32;
var phi_4938_: bool;
var phi_6520_: i32;
var phi_6415_: vec3<f32>;
var phi_6413_: f32;
var phi_6414_: vec3<f32>;
var phi_6411_: i32;
var phi_6501_: vec3<f32>;
var local_7: vec3<f32>;
var phi_6419_: f32;
var phi_6418_: f32;
var phi_6417_: f32;
var phi_6416_: i32;
var phi_6523_: f32;
var phi_6522_: f32;
var phi_6521_: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var phi_6457_: vec2<f32>;
var phi_6458_: f32;
var phi_6462_: vec3<f32>;
var local_11: i32;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: i32;
var local_15: i32;
var local_16: i32;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
let _e579 = (*p_7);
p0_ = _e579;
let _e582 = given.uOwn[6i];
let _e587 = given.uOwn[4i];
let _e588 = (0.1f * _e587);
let _e589 = (mix(-0.75f, -0.205f, max(_e582, 0f)) + _e588);
let _e590 = (_e582 > 0f);
phi_3642_ = _e590;
if _e590 {
let _e592 = (*p_7)[1u];
phi_3642_ = (_e592 < _e589);
}
let _e595 = phi_3642_;
phi_6471_ = 0f;
phi_6429_ = 0f;
if _e595 {
let _e597 = (*p_7)[1u];
let _e598 = (_e589 - _e597);
let _e600 = (*p_7)[0u];
let _e604 = (1f + (6f * _e598));
let _e607 = given.uTime;
param_67 = vec2<f32>((_e600 * 9f), (((_e598 * 90f) / _e604) + (_e607 * 0.3f)));
let _e611 = noise_f((&param_67));
let _e613 = (*p_7)[0u];
param_68 = vec2<f32>((_e613 * 31f), (((_e598 * 210f) / _e604) - (_e607 * 0.4f)));
let _e620 = noise_f((&param_68));
let _e623 = ((_e611 - 0.5f) + (0.5f * (_e620 - 0.5f)));
let _e629 = given.uMid;
(*p_7)[1u] = ((_e589 + _e598) + ((_e623 * (0.006f + (0.05f * _e598))) * (0.6f + _e629)));
let _e634 = (*p_7)[0u];
(*p_7)[0u] = (_e634 + (_e623 * 0.01f));
phi_6471_ = _e623;
phi_6429_ = 1f;
}
let _e637 = phi_6471_;
let _e639 = phi_6429_;
let _e640 = msAsp;
let _e641 = smoothstep(0.5f, 1.4f, _e640);
let _e644 = vec2<f32>(mix(0.13f, 0.37f, _e641), (-0.185f + _e588));
hut = _e644;
let _e645 = (*p_7);
hp = _e645;
let _e648 = given.uOwn[3i];
if (_e648 > 0f) {
let _e650 = msFog;
let _e651 = (*p_7);
param_69 = _e651;
let _e652 = msTorn_f((&param_69));
let _e654 = hp;
hp = (_e654 + (_e652 * _e650));
}
let _e657 = hp[0u];
let _e661 = hp[1u];
param_70 = vec2<f32>(((_e657 * 0.56179774f) + 0.5f), clamp(((0.12f - _e661) * 2f), 0f, 1f));
let _e666 = piece_f((&param_70));
heard = _e666;
if (_e648 != 0f) {
let _e668 = hp[0u];
param_71 = 0.38f;
param_72 = 0.5f;
param_73 = abs((_e668 * 0.56179774f));
let _e671 = msDown_f((&param_71), (&param_72), (&param_73));
let _e672 = heard;
heard = (_e672 * _e671);
}
let _e676 = given.uOwn[5i];
let _e679 = msLc;
let _e683 = (*p_7)[0u];
let _e686 = (*p_7)[0u];
param_74 = ((_e686 * 2.3f) + 8f);
let _e689 = msDip_f((&param_74));
let _e692 = (*p_7)[0u];
param_75 = (_e692 * 9f);
let _e694 = msDip_f((&param_75));
let _e697 = heard;
let _e698 = _e697.xyz;
let _e702 = msLow;
let _e703 = msAmb;
let _e704 = mix(_e702, _e703, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e705 = (*p_7)[0u];
let _e707 = hut[0u];
let _e708 = (_e705 - _e707);
let _e710 = given.uTone;
let _e711 = mix(0.03f, 0.006f, _e710);
let _e712 = (*p_7)[0u];
param_76 = ((_e712 * 2.3f) + 1.2f);
let _e715 = msRidge_f((&param_76));
m2_ = _e715;
let _e716 = (*p_7)[0u];
param_77 = _e716;
let _e717 = msWall_f((&param_77));
m3_ = _e717;
let _e718 = (*p_7)[0u];
param_78 = ((_e718 * 2.9f) + 7.7f);
let _e721 = msRidge_f((&param_78));
m4_ = _e721;
let _e722 = (*p_7)[0u];
param_79 = (_e722 * 37f);
let _e724 = msDip_f((&param_79));
let _e726 = hut[1u];
param_80 = -0.85f;
param_81 = -0.02f;
param_82 = _e708;
let _e728 = msDown_f((&param_80), (&param_81), (&param_82));
let _e734 = (*p_7)[0u];
param_83 = (_e734 * 7f);
let _e736 = msDip_f((&param_83));
tops[0i] = ((((_e726 - 0.004f) - (0.5f * _e728)) + (0.12f * smoothstep(0.08f, 0.6f, _e708))) + ((0.014f * _e736) * smoothstep(0.04f, 0.12f, abs(_e708))));
param_84 = -1f;
param_85 = 0.25f;
let _e744 = (*p_7)[0u];
param_86 = _e744;
let _e745 = msDown_f((&param_84), (&param_85), (&param_86));
let _e748 = (*p_7)[0u];
param_87 = (_e748 * 3.1f);
let _e750 = msN1_f((&param_87));
tops[1i] = (((-0.43f + _e588) + (0.34f * _e745)) + (0.05f * _e750.x));
let _e755 = (*p_7)[0u];
param_88 = (_e755 * 20f);
let _e757 = msN1_f((&param_88));
phi_6265_ = 0i;
loop {
let _e761 = phi_6265_;
if (_e761 < 2i) {
let _e763 = (*p_7)[0u];
let _e764 = f32(_e761);
let _e768 = ((_e763 * (70f + (43f * _e764))) + (1.5f * _e757.x));
let _e771 = (floor(_e768) + (91f * _e764));
param_89 = (_e771 + 3f);
let _e773 = msH_f((&param_89));
param_90 = _e771;
let _e782 = msH_f((&param_90));
let _e788 = tops[1i];
tops[1i] = (_e788 + (((0.02f * max(0f, (1f - ((2.3f + _e773) * abs((fract(_e768) - 0.5f)))))) * (0.25f + _e782)) * select(0.6f, 1f, (_e761 == 0i))));
continue;
} else {
break;
}
continuing {
phi_6265_ = (_e761 + 1i);
}
}
let _e792 = m2_[0u];
tops[2i] = ((-0.21f + (0.17f * _e792)) + (0.02f * _e724));
let _e799 = m3_[0u];
let _e802 = (*p_7)[0u];
param_91 = (_e802 * 91f);
let _e804 = msDip_f((&param_91));
let _e807 = (*p_7)[0u];
param_92 = ((_e807 * 0.5f) + 0.5f);
let _e810 = band_f((&param_92));
tops[3i] = (((_e799 + (0.016f * _e724)) + (0.01f * _e804)) + (0.008f * _e810));
let _e815 = m4_[0u];
tops[4i] = ((0.06f + (0.16f * _e815)) + (0.01f * _e724));
phi_6269_ = 0i;
phi_6266_ = 0i;
loop {
let _e822 = phi_6269_;
let _e824 = phi_6266_;
local_14 = _e822;
if (_e824 < 5i) {
let _e826 = (_e822 == _e824);
phi_4019_ = _e826;
if _e826 {
let _e828 = tops[_e824];
let _e830 = (*p_7)[1u];
let _e831 = msPx;
phi_4019_ = (_e828 < (_e830 - _e831));
}
let _e835 = phi_4019_;
phi_6507_ = _e822;
if _e835 {
phi_6507_ = (_e822 + 1i);
}
let _e838 = phi_6507_;
local_11 = _e838;
continue;
} else {
break;
}
continuing {
let _e1827 = local_11;
phi_6269_ = _e1827;
phi_6266_ = (_e824 + 1i);
}
}
phi_6372_ = vec3<f32>(0f, 0f, 0f);
phi_6345_ = 1f;
let _e1839 = local_14;
phi_6268_ = _e1839;
phi_6267_ = 0i;
loop {
let _e841 = phi_6372_;
let _e843 = phi_6345_;
let _e845 = phi_6268_;
let _e847 = phi_6267_;
phi_6415_ = _e841;
phi_6413_ = _e843;
if ((_e847 < 2i) && (_e845 < 5i)) {
let _e851 = f32(_e845);
let _e853 = tops[_e845];
let _e854 = (_e845 < 2i);
if _e854 {
phi_6271_ = -0.3f;
} else {
if (_e845 == 2i) {
phi_6270_ = -0.22f;
} else {
phi_6270_ = select(0f, -0.12f, (_e845 == 3i));
}
let _e859 = phi_6270_;
phi_6271_ = _e859;
}
let _e861 = phi_6271_;
let _e862 = (_e845 == 2i);
if _e862 {
phi_6274_ = 0.16f;
} else {
phi_6274_ = select(0.2f, 0.4f, (_e845 == 3i));
}
let _e866 = phi_6274_;
let _e867 = (_e845 == 0i);
if _e867 {
phi_6279_ = 0f;
} else {
if (_e845 == 1i) {
phi_6278_ = 0.06f;
} else {
if _e862 {
phi_6277_ = 0.28f;
} else {
if (_e845 == 4i) {
phi_6276_ = 0.4f;
} else {
param_93 = -0.15f;
param_94 = 0.12f;
let _e871 = (*p_7)[1u];
param_95 = _e871;
let _e872 = msDown_f((&param_93), (&param_94), (&param_95));
param_96 = -0.4f;
param_97 = -0.1f;
let _e875 = (*p_7)[1u];
param_98 = _e875;
let _e876 = msDown_f((&param_96), (&param_97), (&param_98));
phi_6276_ = ((0.06f + (0.36f * _e872)) + (0.25f * _e876));
}
let _e880 = phi_6276_;
phi_6277_ = _e880;
}
let _e882 = phi_6277_;
phi_6278_ = _e882;
}
let _e884 = phi_6278_;
phi_6279_ = _e884;
}
let _e886 = phi_6279_;
let _e888 = (*p_7)[1u];
param_99 = (_e888 - _e853);
let _e890 = msIn_f((&param_99));
let _e891 = (*p_7)[1u];
let _e892 = (_e853 - _e891);
let _e894 = clamp((_e892 / _e866), 0f, 1f);
let _e896 = (_e851 * 7f);
param_100 = ((_e892 * 13f) + _e896);
let _e898 = msDip_f((&param_100));
let _e902 = (_e845 == 3i);
if _e902 {
let _e903 = (*p_7)[0u];
param_101 = (_e903 + ((_e898 * 0.07f) * smoothstep(0f, 0.15f, _e892)));
let _e905 = msWall_f((&param_101));
phi_6286_ = _e905.y;
} else {
if _e862 {
let _e908 = m2_[1u];
phi_6285_ = (_e908 * 0.5f);
} else {
if (_e845 == 4i) {
let _e912 = m4_[1u];
phi_6284_ = _e912;
} else {
phi_6284_ = 0f;
}
let _e914 = phi_6284_;
phi_6285_ = _e914;
}
let _e916 = phi_6285_;
phi_6286_ = _e916;
}
let _e918 = phi_6286_;
let _e922 = (_e918 * (1f - (0.85f * smoothstep(0.14f, 0.34f, _e892))));
let _e923 = abs(_e922);
let _e926 = (*p_7)[0u];
let _e933 = (*p_7)[1u];
let _e936 = (*p_7)[0u];
param_102 = vec2<f32>(((_e926 - ((min(_e892, 0.22f) * 0.42f) * (_e922 / (_e923 + 0.7f)))) * select(8f, 3f, _e867)), (((_e933 * select(3.4f, 2.6f, _e902)) + (_e936 * 1.4f)) + (_e851 * 3f)));
let _e942 = msFace_f((&param_102));
g = _e942;
let _e948 = g[0u];
let _e952 = g[1u];
let _e954 = ((((_e922 * 0.7f) * (1f - (0.3f * _e894))) + (_e948 * 0.65f)) + (_e952 * 0.3f));
let _e961 = msSnow;
let _e972 = g[2u];
let _e976 = smoothstep(0.3f, 0.5f, ((((((_e961 * 0.9f) - (0.25f * _e894)) - (0.3f * length(_e942.xy))) - (0.12f * _e923)) + (0.5f * _e972)) + 0.1f));
phi_6291_ = _e976;
if _e867 {
let _e977 = msSnow;
phi_6291_ = mix(_e976, 1f, (clamp((_e977 * 1.3f), 0f, 1f) * 0.9f));
}
let _e983 = phi_6291_;
let _e984 = (_e582 < 0f);
let _e985 = (_e845 > 1i);
let _e986 = (_e984 && _e985);
phi_6292_ = _e983;
if _e986 {
let _e989 = (*p_7)[1u];
let _e990 = g[0u];
phi_6292_ = (_e983 * (1f - (max(-(_e582), 0f) * (1f - smoothstep(-0.1f, 0.16f, ((_e989 + (0.1f * _e990)) - select(0.1f, 0f, _e902)))))));
}
let _e1001 = phi_6292_;
let _e1002 = msRock;
let _e1005 = mix((_e1002 * 0.62f), vec3<f32>(0.97f, 0.98f, 1f), vec3(_e1001));
phi_6295_ = _e1005;
if (_e984 && _e867) {
let _e1007 = (*p_7);
param_103 = (_e1007 * vec2<f32>(60f, 190f));
let _e1009 = noise_f((&param_103));
phi_6295_ = mix(_e1005, (vec3<f32>(0.5f, 0.42f, 0.16f) * (0.8f + (0.4f * _e1009))), vec3((max(-(_e582), 0f) * 0.85f)));
}
let _e1019 = phi_6295_;
phi_6299_ = _e1019;
if _e986 {
let _e1020 = (*p_7);
param_104 = ((_e1020 * vec2<f32>(105f, 120f)) * select(1.15f, 0.8f, _e862));
let _e1024 = msTrees_f((&param_104));
tr = _e1024;
param_105 = 2i;
let _e1025 = msDye_f((&param_105));
let _e1029 = (*p_7);
param_106 = ((_e1029 * vec2<f32>(9f, 14f)) + vec2(_e851));
let _e1033 = noise_f((&param_106));
let _e1036 = tr[1u];
let _e1044 = tr[0u];
let _e1048 = (*p_7)[1u];
let _e1049 = g[0u];
phi_6299_ = mix(_e1019, (mix(vec3<f32>(0.17f, 0.24f, 0.1f), (vec3<f32>(1.4f, 0.8f, 0.17f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1025 * 0.7f))), vec3(smoothstep(0.2f, 0.5f, (((0.75f * _e1033) + (0.35f * _e1036)) - 0.1f)))) * _e1044), vec3(((max(-(_e582), 0f) * (1f - smoothstep(-0.06f, 0.14f, ((_e1048 + (0.12f * _e1049)) + select(0f, 0.08f, _e902))))) * (1f - (0.5f * _e1001)))));
}
let _e1063 = phi_6299_;
let _e1066 = given.uOwn[7i];
phi_6305_ = _e1063;
if ((_e1066 < 0f) && _e985) {
let _e1069 = (*p_7)[1u];
let _e1070 = g[0u];
param_107 = (((_e1069 + (0.006f * _e1070)) * select(60f, 42f, _e902)) + _e896);
let _e1076 = msBand_f((&param_107));
phi_6305_ = (_e1063 * mix(1f, _e1076, (max(-(_e1066), 0f) * (1f - (0.7f * _e1001)))));
}
let _e1085 = phi_6305_;
let _e1086 = (_e845 == 1i);
phi_6308_ = (0.5f + ((0.5f * _e954) / sqrt((1f + (_e954 * _e954)))));
phi_6304_ = _e1085;
if _e1086 {
let _e1087 = msRock;
let _e1089 = msSnow;
let _e1092 = g[2u];
let _e1095 = msWin;
let _e1096 = g[2u];
let _e1105 = g[2u];
let _e1108 = (*p_7)[0u];
let _e1110 = (*p_7)[1u];
param_108 = vec2<f32>((_e1108 * 120f), (_e1110 * 55f));
let _e1113 = noise_f((&param_108));
let _e1116 = msWin;
phi_6308_ = (0.3f + (0.4f * _e1105));
phi_6304_ = (mix((_e1087 * vec3<f32>(0.2f, 0.27f, 0.27f)), vec3<f32>(0.8f, 0.84f, 0.9f), vec3(clamp((((0.3f * clamp(_e1089, 0f, 1f)) * smoothstep(0.5f, 0.8f, _e1092)) + (_e1095 * (0.3f + (0.5f * smoothstep(0.35f, 0.7f, _e1096))))), 0f, 1f))) * mix((0.45f + (1.1f * _e1113)), 0.8f, (0.6f * _e1116)));
}
let _e1121 = phi_6308_;
let _e1123 = phi_6304_;
phi_6307_ = _e1121;
if _e867 {
let _e1124 = g[0u];
phi_6307_ = ((0.42f + (0.07f * _e1124)) + (0.25f * exp((_e892 * -14f))));
}
let _e1133 = phi_6307_;
phi_6314_ = _e1123;
if (_e984 && _e1086) {
let _e1135 = (*p_7);
param_109 = (_e1135 * vec2<f32>(62f, 70f));
let _e1137 = msTrees_f((&param_109));
tr_1 = _e1137;
param_110 = 2i;
let _e1138 = msDye_f((&param_110));
let _e1143 = tr_1[1u];
let _e1148 = tr_1[0u];
let _e1150 = g[2u];
phi_6314_ = mix(_e1123, ((mix(vec3<f32>(0.2f, 0.24f, 0.08f), (vec3<f32>(1.6f, 0.92f, 0.2f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1138 * 0.6f))), vec3(smoothstep(0.1f, 0.5f, _e1143))) * _e1148) * (0.9f + (0.5f * _e1150))), vec3(max(-(_e582), 0f)));
}
let _e1159 = phi_6314_;
let _e1160 = (_e1066 > 0f);
phi_6317_ = _e1133;
phi_6316_ = _e1159;
if _e1160 {
let _e1161 = (*p_7);
param_111 = (_e1161 * vec2<f32>(310f, 240f));
let _e1163 = noise_f((&param_111));
let _e1171 = max(_e1066, 0f);
let _e1173 = (_e845 + 1i);
let _e1180 = (_e1173 - (i32(floor((f32(_e1173) / f32(5i)))) * 5i));
param_112 = _e1180;
let _e1181 = msDye_f((&param_112));
param_113 = _e1180;
let _e1182 = msDye_f((&param_113));
phi_6317_ = mix(_e1133, ((0.6f + (0.1f * (_e1163 - 0.5f))) + (0.16f * (1f - smoothstep(0f, 0.005f, _e892)))), _e1171);
phi_6316_ = mix(_e1159, (mix((_e1181 * _e1182), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((0.2f + (0.1f * _e851)))) * (0.35f + (0.14f * _e851))), vec3(_e1171));
}
let _e1194 = phi_6317_;
let _e1196 = phi_6316_;
let _e1198 = (*p_7)[1u];
let _e1200 = g[2u];
let _e1208 = (smoothstep(-(_e711), _e711, (((_e1198 - (((((0.09f + (0.15f * _e676)) + (0.09f * _e679)) + (0.05f * _e683)) + (0.07f * _e689)) + (0.02f * _e694))) + ((_e1200 - 0.45f) * 0.06f)) + (_e954 * 0.012f))) * step(1.5f, _e851));
let _e1209 = msAmb;
let _e1214 = msSun;
let _e1218 = msAmb;
let _e1225 = mix(((_e1196 * _e1209) * (0.4f + (0.8f * _e1194))), (_e1196 * ((_e1214 * (0.02f + (1.12f * _e1194))) + ((_e1218 * 0.6f) * (1f - _e1194)))), vec3(_e1208));
phi_6321_ = _e1225;
if _e1160 {
let _e1226 = msAmb;
phi_6321_ = mix(_e1225, ((_e1196 * ((_e1226 * 1.15f) + vec3<f32>(0.1f, 0.1f, 0.1f))) * (0.6f + (0.7f * _e1194))), vec3((max(_e1066, 0f) * (1f - _e1208))));
}
let _e1239 = phi_6321_;
phi_6323_ = _e1239;
if (_e845 > 2i) {
let _e1241 = msSun;
let _e1247 = given.uLevel;
let _e1250 = given.uEnergy;
let _e1255 = (*p_7)[0u];
let _e1260 = clamp((((_e1255 / mix(0.35f, 1f, _e641)) + 0.95f) * 2.7777777f), 0f, 4.999f);
let _e1264 = (2f * abs((fract(_e1260) - 0.5f)));
let _e1266 = i32(floor(_e1260));
let _e1268 = (1f - (_e1264 * _e1264));
param_114 = _e1266;
let _e1269 = msDye_f((&param_114));
param_115 = _e1266;
let _e1271 = msKind_f((&param_115));
phi_6323_ = ((_e1239 + ((((_e1241 * _e1196) * _e1208) * (1f - _e1208)) * (0.2f + ((2.2f * _e1247) * _e1250)))) + ((((((((_e1196 * _e1269) * _e1271) * _e1250) * 0.8f) * _e1268) * _e1268) * exp((_e892 * -7f))) * (0.15f + _e1194)));
}
let _e1285 = phi_6323_;
let _e1287 = given.uSpace;
let _e1295 = mix(_e1285, _e704, vec3(((_e886 * mix(0.7f, 1.3f, _e1287)) * (1f - (0.5f * max(_e1066, 0f))))));
let _e1299 = msFog;
let _e1303 = given.uLow;
let _e1306 = (*p_7)[1u];
if _e1086 {
let _e1309 = (*p_7)[0u];
let _e1315 = msFog;
phi_6325_ = (((2.8f - (1.2f * smoothstep(-0.3f, 0.2f, _e1309))) + clamp(_e587, 0f, 1f)) + (1.3f * clamp(_e1315, 0f, 1f)));
} else {
phi_6325_ = 0f;
}
let _e1320 = phi_6325_;
let _e1321 = (((_e1306 - (((_e861 + (_e588 * select(0.35f, 1f, _e854))) + (0.16f * _e1299)) + (0.05f * _e1303))) * 8.333334f) + _e1320);
phi_6354_ = _e1295;
if ((_e845 > 0i) && (_e1321 < 2.6f)) {
let _e1325 = (*p_7)[0u];
let _e1330 = given.uTravel;
let _e1334 = (*p_7)[1u];
let _e1338 = vec2<f32>((((_e1325 * (3.4f - (_e851 * 0.4f))) + (_e1330 * 0.012f)) + _e851), ((_e1334 * 8f) + (_e851 * 2f)));
param_116 = _e1338;
let _e1339 = noise_f((&param_116));
param_117 = ((_e1338 * 2.2f) + vec2<f32>((_e1330 * 0.02f), 2f));
let _e1345 = noise_f((&param_117));
param_118 = (_e1338 * 4.6f);
let _e1349 = noise_f((&param_118));
let _e1351 = (((0.55f * _e1339) + (0.3f * _e1345)) + (0.15f * _e1349));
let _e1357 = msMid;
let _e1361 = (mix(_e704, _e1357, vec3<f32>(0.2f, 0.2f, 0.2f)) * (0.75f + (0.5f * _e1351)));
let _e1366 = heard[3u];
let _e1368 = given.uEnergy;
phi_6354_ = mix(_e1295, mix(_e1361, ((mix(vec3(dot(_e698, vec3<f32>(0.33f, 0.33f, 0.33f))), _e698, vec3<f32>(0.72f, 0.72f, 0.72f)) * 0.55f) + (_e1361 * 0.7f)), vec3(min(((_e1366 * (0.2f + (0.45f * _e1368))) * (0.4f + (0.9f * _e1351))), 0.62f))), vec3((smoothstep(-0.2f, 0.9f, ((1f - _e1321) + ((_e1351 - 0.5f) * 2.6f))) * 0.95f)));
}
let _e1382 = phi_6354_;
let _e1385 = (_e841 + (_e1382 * (_e843 * _e890)));
let _e1387 = (_e843 * (1f - _e890));
local_12 = _e1385;
local_13 = _e1387;
if (_e1387 < 0.01f) {
phi_6415_ = _e1385;
phi_6413_ = _e1387;
break;
}
phi_6407_ = (_e845 + 1i);
phi_6382_ = 0i;
loop {
let _e1391 = phi_6407_;
let _e1393 = phi_6382_;
local_15 = _e1391;
if (_e1393 < 5i) {
let _e1395 = (_e1391 == _e1393);
phi_4938_ = _e1395;
if _e1395 {
let _e1397 = tops[_e1393];
let _e1398 = (*p_7)[1u];
let _e1399 = msPx;
phi_4938_ = (_e1397 < (_e1398 - _e1399));
}
let _e1403 = phi_4938_;
phi_6520_ = _e1391;
if _e1403 {
phi_6520_ = (_e1391 + 1i);
}
let _e1406 = phi_6520_;
local_16 = _e1406;
continue;
} else {
break;
}
continuing {
let _e1870 = local_16;
phi_6407_ = _e1870;
phi_6382_ = (_e1393 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1833 = local_12;
phi_6372_ = _e1833;
let _e1836 = local_13;
phi_6345_ = _e1836;
let _e1841 = local_15;
phi_6268_ = _e1841;
phi_6267_ = (_e847 + 1i);
}
}
let _e1410 = phi_6415_;
let _e1412 = phi_6413_;
phi_6414_ = _e1410;
phi_6411_ = 0i;
loop {
let _e1414 = phi_6414_;
let _e1416 = phi_6411_;
local_7 = _e1414;
if ((_e1416 < 1i) && (_e1412 > 0f)) {
let _e1420 = msMid;
let _e1421 = msMid;
let _e1422 = msTop;
let _e1425 = (*p_7)[1u];
let _e1429 = msTop;
let _e1430 = (*p_7)[1u];
let _e1434 = (*p_7);
param_119 = _e1434;
param_120 = mix(mix(_e1420, mix(_e1421, _e1422, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3(smoothstep(-0.02f, 0.24f, _e1425))), _e1429, vec3(smoothstep(0.15f, 0.55f, _e1430)));
let _e1435 = msStars_f((&param_119), (&param_120));
let _e1438 = given.uOwn[7i];
phi_6501_ = _e1435;
if (_e1438 > 0f) {
let _e1440 = msMid;
param_121 = 1i;
let _e1442 = msDye_f((&param_121));
let _e1445 = msTop;
param_122 = 0i;
let _e1447 = msDye_f((&param_122));
let _e1451 = (*p_7)[1u];
let _e1455 = (*p_7);
param_123 = (_e1455 * vec2<f32>(310f, 240f));
let _e1457 = noise_f((&param_123));
phi_6501_ = mix(_e1435, (mix(((_e1440 * 0.5f) + (_e1442 * 0.5f)), ((_e1445 * 0.5f) + ((_e1447 * 0.5f) * 0.8f)), vec3(smoothstep(0f, 0.4f, _e1451))) * (0.9f + (0.1f * _e1457))), vec3((0.75f * max(_e1438, 0f))));
}
let _e1466 = phi_6501_;
local_17 = (_e1414 + (_e1466 * _e1412));
continue;
} else {
break;
}
continuing {
let _e1878 = local_17;
phi_6414_ = _e1878;
phi_6411_ = (_e1416 + 1i);
}
}
let _e1470 = (*p_7);
let _e1472 = msMid;
let _e1473 = msSun;
let _e1476 = local_7;
param_124 = _e1476;
param_125 = (_e1470 - vec2<f32>(0.08f, 0.16f));
param_126 = mix(_e1472, _e1473, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e1477 = msVeil_f((&param_124), (&param_125), (&param_126));
let _e1478 = (*p_7);
let _e1479 = (_e1478 - _e644);
q_5 = _e1479;
let _e1481 = q_5[0u];
let _e1482 = abs(_e1481);
let _e1484 = (0.034f - (0.5f * _e1482));
let _e1485 = (_e1482 - 0.036f);
let _e1487 = q_5[1u];
let _e1490 = q_5[1u];
let _e1495 = q_5[1u];
let _e1501 = q_5[1u];
let _e1504 = q_5[1u];
let _e1509 = msRock;
let _e1511 = q_5[1u];
param_127 = (_e1479 * vec2<f32>(40f, 600f));
let _e1516 = noise_f((&param_127));
let _e1520 = msAmb;
param_128 = max(min(max(_e1485, max((-0.01f - _e1487), (_e1490 - 0.02f))), max(((_e1501 - _e1484) - 0.006f), -(_e1504))), _e1485);
let _e1523 = msIn_f((&param_128));
let _e1526 = msRock;
let _e1528 = msSnow;
let _e1532 = msAmb;
param_129 = max((_e1482 - 0.046f), (abs(((_e1495 - _e1484) - 0.006f)) - 0.0045f));
let _e1535 = msIn_f((&param_129));
let _e1538 = q_5[0u];
let _e1542 = q_5[1u];
let _e1547 = msRock;
let _e1548 = msAmb;
param_130 = max((abs((_e1538 - 0.018f)) - 0.004f), (abs((_e1542 - 0.034f)) - 0.009f));
let _e1551 = msIn_f((&param_130));
let _e1554 = (_e1479 - vec2<f32>(-0.012f, 0.009f));
wq = _e1554;
let _e1556 = wq[0u];
let _e1560 = wq[1u];
let _e1564 = wq[1u];
param_131 = max((abs(_e1556) - 0.0075f), (abs(_e1560) - 0.0065f));
let _e1569 = msIn_f((&param_131));
let _e1573 = given.uMic;
let _e1576 = length(_e1554);
let _e1582 = given.uHits;
param_132 = _e1554;
let _e1583 = msGlint_f((&param_132));
phi_6419_ = 0f;
phi_6418_ = 0.002f;
phi_6417_ = 1f;
phi_6416_ = 0i;
loop {
let _e1589 = phi_6419_;
let _e1591 = phi_6418_;
let _e1593 = phi_6417_;
let _e1595 = phi_6416_;
local_8 = _e1593;
local_9 = _e1591;
local_10 = _e1589;
if (_e1595 < 9i) {
let _e1598 = (f32(_e1595) + 1f);
let _e1599 = (_e1598 * 0.11111111f);
let _e1613 = (_e644 + vec2<f32>(((-0.05f - (_e1598 * 0.037777778f)) - ((0.05f * sin((_e1598 * 0.8888889f))) * _e1599)), ((-0.02f - (_e1598 * 0.018888889f)) - ((_e1598 * 0.0055555557f) * _e1599))));
let _e1614 = (*p_7);
let _e1616 = (*p_7);
let _e1618 = dot((_e1614 - _e1613), (_e1616 - _e1613));
phi_6523_ = _e1589;
phi_6522_ = _e1591;
phi_6521_ = _e1593;
if (_e1618 < _e1593) {
let _e1622 = msLc;
let _e1626 = given.uKeys;
let _e1629 = msNight;
phi_6523_ = clamp((((1.6f * (((0.3f + (0.35f * _e1622)) + (0.8f * _e1626)) + _e1629)) - _e1599) + 0.45f), 0f, 1f);
phi_6522_ = (0.0022f + (_e1598 * 0.00013333333f));
phi_6521_ = _e1618;
}
let _e1636 = phi_6523_;
let _e1638 = phi_6522_;
let _e1640 = phi_6521_;
local_18 = _e1636;
local_19 = _e1638;
local_20 = _e1640;
continue;
} else {
break;
}
continuing {
let _e1884 = local_18;
phi_6419_ = _e1884;
let _e1887 = local_19;
phi_6418_ = _e1887;
let _e1890 = local_20;
phi_6417_ = _e1890;
phi_6416_ = (_e1595 + 1i);
}
}
let _e1643 = local_8;
param_133 = _e1643;
let _e1645 = local_9;
param_134 = _e1645;
let _e1646 = msLamp_f((&param_133), (&param_134));
let _e1649 = local_10;
let _e1652 = (*p_7)[1u];
let _e1653 = tops[0i];
param_135 = 0f;
param_136 = 0.02f;
param_137 = (_e1652 - _e1653);
let _e1655 = msDown_f((&param_135), (&param_136), (&param_137));
let _e1657 = ((mix(mix(mix(mix(_e1477, ((mix((_e1509 * 0.35f), vec3<f32>(0.2f, 0.13f, 0.11f), vec3(step(0.004f, _e1511))) * (0.8f + (0.3f * _e1516))) * (vec3<f32>(0.5f, 0.5f, 0.5f) + _e1520)), vec3(_e1523)), ((mix((_e1526 * 0.5f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3(clamp(_e1528, 0f, 1f))) * _e1532) * 1.25f), vec3(_e1535)), ((_e1547 * _e1548) * 0.7f), vec3(_e1551)), (mix(vec3<f32>(1f, 0.6f, 0.3f), vec3<f32>(1f, 0.85f, 0.6f), vec3(smoothstep(-0.007f, 0.007f, _e1564))) * 0.8f), vec3(_e1569)) + (vec3<f32>(1f, 0.55f, 0.25f) * (((0.22f + (0.35f * _e1573)) * exp((_e1576 * -26f))) + (_e1582 * _e1583)))) + (((vec3<f32>(1f, 0.7f, 0.36f) * _e1646) * _e1649) * _e1655));
if (_e639 > 0f) {
let _e1660 = p0_[1u];
let _e1661 = (_e589 - _e1660);
let _e1669 = (length(((_e579 - vec2<f32>(0.05f, (_e589 - 0.12f))) * vec2<f32>(1f, 3.2f))) - (0.5f * (1f - _e1582)));
let _e1671 = p0_[0u];
let _e1674 = (_e1661 * 2f);
param_138 = vec2<f32>(((_e1671 * 0.56179774f) + 0.5f), clamp((1f - _e1674), 0f, 1f));
let _e1678 = piece_f((&param_138));
hd = _e1678;
let _e1683 = msAmb;
let _e1691 = hd[3u];
let _e1694 = given.uEnergy;
let _e1700 = msMid;
let _e1703 = given.uHigh;
let _e1708 = msMid;
let _e1718 = msMid;
let _e1720 = msAmb;
return mix((mix((_e1657 * mix(vec3<f32>(0.82f, 0.88f, 0.92f), vec3<f32>(0.6f, 0.68f, 0.74f), vec3(clamp(_e1674, 0f, 1f)))), (_e1683 * 0.3f), vec3(clamp((_e1661 * 0.9f), 0f, 1f))) + (((((_e1678.xyz * _e1691) * (0.1f + (0.25f * _e1694))) * (0.6f + _e637)) + (((_e1700 * 0.12f) * _e1703) * smoothstep(0.2f, 0.45f, _e637))) + (((_e1708 * _e1582) * 0.5f) * exp(((-(_e1669) * _e1669) * 900f))))), ((_e1718 * 0.8f) + (_e1720 * 0.3f)), vec3((0.5f * (1f - smoothstep(0f, 0.004f, _e1661)))));
}
let _e1728 = (*p_7)[1u];
let _e1730 = (*p_7)[0u];
let _e1733 = (*p_7)[0u];
param_139 = (_e1733 * 5f);
let _e1735 = msDip_f((&param_139));
let _e1737 = (((_e1728 + 0.41f) - (0.035f * _e1730)) + (0.004f * _e1735));
let _e1738 = (*p_7)[0u];
let _e1740 = (0.032f - (0.008f * _e1738));
let _e1741 = (*p_7)[0u];
let _e1742 = (_e1741 + 0.17f);
let _e1751 = (abs(_e1737) - _e1740);
let _e1755 = (abs((_e1737 + 0.11f)) - (_e1740 * 0.45f));
let _e1758 = min(min(_e1751, _e1755), max((abs(((_e1742 - (floor((_e1742 / 0.62f)) * 0.62f)) - 0.31f)) - 0.03f), _e1737));
let _e1759 = msPx;
phi_6462_ = _e1657;
if (_e1758 < _e1759) {
let _e1761 = msPx;
let _e1763 = (_e1751 < (_e1761 * 2f));
if (_e1763 || (_e1755 < 0f)) {
let _e1766 = (*p_7)[0u];
phi_6457_ = vec2<f32>((_e1766 * 4f), (_e1737 * 190f));
} else {
let _e1770 = (*p_7)[1u];
let _e1772 = (*p_7)[0u];
phi_6457_ = vec2<f32>((_e1770 * 5f), (_e1772 * 190f));
}
let _e1776 = phi_6457_;
param_140 = _e1776;
let _e1777 = noise_f((&param_140));
param_141 = (_e1776 * 2.6f);
let _e1780 = noise_f((&param_141));
let _e1782 = ((0.6f * _e1777) + (0.4f * _e1780));
let _e1783 = msAmb;
if _e1763 {
phi_6458_ = smoothstep((_e1740 * 0.25f), (_e1740 * 0.4f), _e1737);
} else {
phi_6458_ = 0f;
}
let _e1792 = phi_6458_;
let _e1793 = msAmb;
let _e1797 = msMid;
let _e1800 = msAmb;
let _e1802 = msMid;
let _e1805 = msWin;
param_142 = _e1758;
let _e1816 = msIn_f((&param_142));
phi_6462_ = mix(_e1657, (mix(((_e1783 * vec3<f32>(0.5f, 0.44f, 0.42f)) * (0.2f + (0.85f * _e1782))), mix(((_e1793 * (0.35f + (0.6f * _e1782))) + (_e1797 * 0.14f)), ((_e1800 * 0.8f) + (_e1802 * 0.35f)), vec3(_e1805)), vec3(_e1792)) * (0.5f + (0.5f * smoothstep(0f, 0.03f, abs((_e1737 + _e1740)))))), vec3(_e1816));
}
let _e1820 = phi_6462_;
return _e1820;
}
fn msSeg_f(p_8: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
let _e492 = (*b_2);
let _e493 = (*a_2);
let _e494 = (_e492 - _e493);
let _e495 = (*p_8);
let _e496 = (*a_2);
let _e498 = (*p_8);
let _e499 = (*a_2);
let _e508 = (*r_3);
return (length(((_e495 - _e496) - (_e494 * clamp((dot((_e498 - _e499), _e494) / dot(_e494, _e494)), 0f, 1f)))) - _e508);
}
fn msFigure_f(q_6: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>) -> f32 {
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: f32;
let _e514 = (*turn_1);
let _e516 = (*q_6)[0u];
(*q_6)[0u] = (_e516 * _e514);
let _e518 = (*q_6);
let _e522 = (*q_6);
param_143 = _e522;
param_144 = vec2<f32>(0f, 0.5f);
param_145 = vec2<f32>(0f, 0.72f);
param_146 = 0.13f;
let _e523 = msSeg_f((&param_143), (&param_144), (&param_145), (&param_146));
let _e525 = (*q_6);
param_147 = _e525;
param_148 = vec2<f32>(-0.13f, 0.56f);
param_149 = vec2<f32>(-0.16f, 0.68f);
param_150 = 0.11f;
let _e526 = msSeg_f((&param_147), (&param_148), (&param_149), (&param_150));
let _e528 = (*q_6);
param_151 = _e528;
param_152 = vec2<f32>(0.02f, 0.45f);
param_153 = vec2<f32>(0.11f, 0f);
param_154 = 0.06f;
let _e529 = msSeg_f((&param_151), (&param_152), (&param_153), (&param_154));
let _e531 = (*q_6);
param_155 = _e531;
param_156 = vec2<f32>(-0.04f, 0.45f);
param_157 = vec2<f32>(-0.1f, 0f);
param_158 = 0.06f;
let _e532 = msSeg_f((&param_155), (&param_156), (&param_157), (&param_158));
let _e534 = (*q_6);
param_159 = _e534;
param_160 = vec2<f32>(0.06f, 0.7f);
param_161 = vec2<f32>(0.27f, 0.47f);
param_162 = 0.04f;
let _e535 = msSeg_f((&param_159), (&param_160), (&param_161), (&param_162));
let _e537 = (*q_6);
param_163 = _e537;
param_164 = vec2<f32>(0.27f, 0.6f);
param_165 = vec2<f32>(0.36f, 0f);
param_166 = 0.014f;
let _e538 = msSeg_f((&param_163), (&param_164), (&param_165), (&param_166));
return min(min(min(min(min(min((length((_e518 - vec2<f32>(0.02f, 0.9f))) - 0.1f), _e523), _e526), _e529), _e532), _e535), _e538);
}
fn msStand_f(x_7: ptr<function, f32>) -> f32 {
var param_167: f32;
var param_168: f32;
let _e491 = (*x_7);
let _e495 = (*x_7);
let _e499 = (*x_7);
let _e503 = (*x_7);
param_167 = ((_e503 * 11f) + 3.6f);
let _e506 = msDip_f((&param_167));
let _e511 = (*x_7);
param_168 = (_e511 * 47f);
let _e513 = msN1_f((&param_168));
return (((((-0.3f - (0.085f * smoothstep(0.06f, 0.2f, _e491))) - (0.05f * smoothstep(0.26f, 0.34f, _e495))) - (0.25f * smoothstep(0.38f, 0.62f, _e499))) + (0.05f * (abs(_e506) - 0.2f))) + (0.012f * _e513.x));
}
fn msWedge_f(p_9: ptr<function, vec2<f32>>, bend: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e491 = msAy;
let _e493 = (*p_9)[1u];
let _e494 = (_e491 - _e493);
let _e496 = (*p_9)[0u];
let _e497 = msAx;
let _e498 = (_e496 - _e497);
let _e499 = msKl;
let _e502 = msKl;
let _e503 = msKl;
let _e508 = msKr;
let _e511 = msKr;
let _e512 = msKr;
let _e518 = (*w);
let _e520 = (*w);
let _e521 = (*bend);
return smoothstep(-(_e518), _e520, (min(((_e498 + (_e499 * _e494)) / sqrt((1f + (_e502 * _e503)))), (((_e508 * _e494) - _e498) / sqrt((1f + (_e511 * _e512))))) + _e521));
}
fn msRange_f(i: ptr<function, i32>, p_10: ptr<function, vec2<f32>>, hz: ptr<function, f32>, m_2: ptr<function, vec4<f32>>) -> i32 {
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
(*m_2) = vec4<f32>(0f, 0f, 0f, 0f);
loop {
let _e496 = (*i);
if (_e496 < 8i) {
let _e498 = (*i);
let _e499 = f32(_e498);
let _e500 = (_e499 * 0.14285715f);
let _e501 = (*hz);
let _e503 = (1f - _e500);
let _e509 = given.uOwn[4i];
let _e513 = ((_e501 - 0.015f) - (((0.6f * _e503) * sqrt(_e503)) * (1f - (0.3f * _e509))));
let _e519 = msForm;
let _e523 = (mix(0.24f, 0.026f, sqrt((_e500 * sqrt(_e500)))) * (1f + (0.45f * max(_e519, 0f))));
let _e525 = (*p_10)[0u];
let _e526 = (_e499 * 0.37f);
let _e530 = (((_e525 + _e526) * mix(1.2f, 5.2f, _e500)) + (_e499 * 13.7f));
param_169 = (_e530 * 7f);
let _e532 = msDip_f((&param_169));
param_170 = (_e530 * 19f);
let _e535 = msDip_f((&param_170));
param_171 = _e530;
let _e538 = msRidge_f((&param_171));
let _e540 = msForm;
param_172 = fract(_e526);
let _e547 = band_f((&param_172));
(*m_2) = vec4<f32>((_e513 + (_e523 * (((_e538.x + (((_e532 * 0.17f) + (_e535 * 0.08f)) * (0.7f + (0.4f * _e540)))) - 0.3f) + (0.07f * _e547)))), _e513, _e523, _e530);
let _e554 = (*m_2)[0u];
let _e556 = (*p_10)[1u];
let _e558 = msPx;
if ((_e554 - _e556) > -(_e558)) {
break;
}
continue;
} else {
break;
}
continuing {
let _e561 = (*i);
(*i) = (_e561 + 1i);
}
}
let _e563 = (*i);
return _e563;
}
fn msCone_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var hp_1: vec2<f32>;
var param_173: vec2<f32>;
var heard_1: vec4<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var cm: vec4<f32>;
var param_178: i32;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: vec4<f32>;
var param_182: i32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var g_1: vec3<f32>;
var param_187: vec2<f32>;
var param_188: i32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: i32;
var param_194: i32;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
var param_198: i32;
var param_199: i32;
var n1_: vec3<f32>;
var param_200: vec2<f32>;
var n2_: vec3<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: i32;
var param_207: vec2<f32>;
var param_208: f32;
var param_209: vec4<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec2<f32>;
var param_217: vec3<f32>;
var param_218: i32;
var param_219: i32;
var param_220: vec2<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec2<f32>;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: vec3<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var f1_: vec2<f32>;
var f2_: vec2<f32>;
var param_239: vec2<f32>;
var param_240: f32;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var g_2: vec3<f32>;
var param_245: vec2<f32>;
var q_7: vec2<f32>;
var param_246: f32;
var phi_6233_: vec3<f32>;
var phi_6222_: f32;
var phi_6183_: i32;
var phi_6182_: i32;
var phi_6184_: f32;
var phi_6185_: f32;
var phi_6187_: vec3<f32>;
var phi_6192_: vec3<f32>;
var phi_6198_: f32;
var phi_6197_: vec3<f32>;
var phi_6204_: f32;
var phi_6207_: f32;
var phi_6212_: f32;
var phi_6211_: vec3<f32>;
var phi_6223_: vec3<f32>;
var phi_6252_: vec3<f32>;
var phi_6250_: f32;
var phi_6251_: vec3<f32>;
var phi_6248_: i32;
var phi_6260_: vec3<f32>;
var local_21: vec3<f32>;
var phi_6254_: f32;
var phi_6253_: i32;
var local_22: f32;
var phi_3174_: bool;
var phi_6258_: vec3<f32>;
var phi_6257_: i32;
var local_23: vec3<f32>;
var phi_6259_: vec3<f32>;
var local_24: vec3<f32>;
var local_25: f32;
var local_26: i32;
var local_27: vec3<f32>;
var local_28: f32;
var local_29: vec3<f32>;
let _e573 = msAsp;
let _e574 = smoothstep(0.5f, 1.4f, _e573);
let _e577 = given.uOwn[4i];
let _e578 = (0.15f * _e577);
let _e579 = (0.1f - _e578);
let _e582 = given.uOwn[5i];
let _e586 = (exp((0.5f * _e582)) * mix(0.5f, 1f, _e574));
msAx = (0.18f * _e574);
let _e589 = msLc;
msAy = ((0.215f - _e578) - (0.065f * _e589));
msKl = (0.98f * _e586);
msKr = (0.76f * _e586);
let _e594 = (*p_11);
hp_1 = _e594;
let _e597 = given.uOwn[3i];
if (_e597 > 0f) {
let _e599 = msFog;
let _e600 = (*p_11);
param_173 = _e600;
let _e601 = msTorn_f((&param_173));
let _e603 = hp_1;
hp_1 = (_e603 + (_e601 * _e599));
}
let _e606 = hp_1[0u];
let _e611 = hp_1[1u];
param_174 = vec2<f32>(((_e606 * 0.56179774f) + 0.5f), clamp((((0.120000005f - _e578) - _e611) / (0.6f - _e578)), 0f, 1f));
let _e617 = piece_f((&param_174));
heard_1 = _e617;
if (_e597 != 0f) {
let _e619 = hp_1[0u];
param_175 = 0.38f;
param_176 = 0.5f;
param_177 = abs((_e619 * 0.56179774f));
let _e622 = msDown_f((&param_175), (&param_176), (&param_177));
let _e623 = heard_1;
heard_1 = (_e623 * _e622);
}
let _e626 = given.uTone;
let _e627 = mix(0.022f, 0.004f, _e626);
let _e629 = (*p_11)[1u];
let _e630 = (_e629 - _e579);
let _e631 = heard_1;
let _e632 = _e631.xyz;
let _e635 = mix(vec3(dot(_e632, vec3<f32>(0.33f, 0.33f, 0.33f))), _e632, vec3<f32>(0.72f, 0.72f, 0.72f));
let _e636 = msLow;
let _e638 = msSun;
let _e639 = mix((_e636 * 0.92f), _e638, vec3<f32>(0.28f, 0.28f, 0.28f));
let _e640 = msLow;
let _e642 = msAmb;
let _e644 = mix((_e640 * 0.62f), (_e642 * 0.85f), vec3<f32>(0.65f, 0.65f, 0.65f));
param_178 = 0i;
let _e645 = (*p_11);
param_179 = _e645;
param_180 = _e579;
let _e646 = msRange_f((&param_178), (&param_179), (&param_180), (&param_181));
let _e647 = param_181;
cm = _e647;
phi_6233_ = vec3<f32>(0f, 0f, 0f);
phi_6222_ = 1f;
phi_6183_ = _e646;
phi_6182_ = 0i;
loop {
let _e649 = phi_6233_;
let _e651 = phi_6222_;
let _e653 = phi_6183_;
let _e655 = phi_6182_;
phi_6252_ = _e649;
phi_6250_ = _e651;
if ((_e655 < 2i) && (_e653 < 8i)) {
let _e659 = f32(_e653);
let _e660 = (_e659 * 0.14285715f);
let _e661 = (1f - _e660);
let _e663 = cm[0u];
let _e665 = cm[1u];
let _e667 = cm[2u];
let _e669 = cm[3u];
let _e671 = clamp((_e653 - 1i), 0i, 4i);
if ((_e653 > 0i) && (_e653 < 6i)) {
param_182 = _e671;
let _e675 = msKind_f((&param_182));
phi_6184_ = _e675;
} else {
phi_6184_ = 0f;
}
let _e677 = phi_6184_;
let _e678 = (*p_11)[1u];
param_183 = (_e678 - _e663);
let _e680 = msIn_f((&param_183));
let _e681 = (*p_11)[1u];
let _e682 = (_e663 - _e681);
let _e683 = (_e682 / _e667);
let _e684 = clamp(_e683, 0f, 1f);
let _e686 = (_e659 * 3f);
param_184 = ((_e683 * 4f) + _e686);
let _e688 = msDip_f((&param_184));
let _e689 = (_e688 * 0.4f);
param_185 = (_e683 * 11f);
let _e692 = msDip_f((&param_185));
let _e693 = (_e692 * 0.06f);
param_186 = (_e669 + (_e684 * (_e689 + _e693)));
let _e698 = msRidge_f((&param_186));
let _e714 = (_e659 * 5f);
param_187 = (vec2<f32>(((_e669 - ((_e683 * 0.45f) * (_e698.y / (abs(_e698.y) + 1f)))) * 3.2f), (((_e683 * 1.1f) + (_e669 * 0.7f)) + _e714)) * mix(1f, 1.35f, _e661));
let _e719 = msFace_f((&param_187));
g_1 = _e719;
let _e721 = g_1[0u];
let _e724 = g_1[1u];
let _e727 = (((_e698.y * 0.4f) * (1f - (0.6f * _e684))) + ((_e721 * 0.6f) + (_e724 * 0.3f)));
let _e733 = (0.5f + ((0.5f * _e727) / sqrt((1f + (_e727 * _e727)))));
let _e734 = msSnow;
let _e743 = g_1[2u];
let _e747 = smoothstep(0.4f, 0.7f, (((((_e734 * 1.2f) - (0.5f * _e684)) - (0.12f * length(_e719.xy))) + (0.3f * _e743)) + 0.2f));
let _e750 = given.uOwn[6i];
let _e751 = (_e750 < 0f);
phi_6185_ = _e747;
if _e751 {
phi_6185_ = (_e747 * (1f - (max(-(_e750), 0f) * smoothstep(0.15f, 0.5f, (_e684 + 0.25f)))));
}
let _e760 = phi_6185_;
let _e761 = msRock;
let _e766 = mix((_e761 * mix(vec3<f32>(0.5f, 0.5f, 0.52f), vec3<f32>(0.8f, 0.8f, 0.8f), vec3(_e660))), vec3<f32>(0.97f, 0.98f, 1f), vec3(_e760));
phi_6187_ = _e766;
if _e751 {
param_188 = 2i;
let _e767 = msDye_f((&param_188));
param_189 = vec2<f32>((_e669 * 2.1f), ((_e683 * 2f) + _e659));
let _e775 = noise_f((&param_189));
param_190 = vec2<f32>((_e669 * 70f), (_e683 * 38f));
let _e782 = noise_f((&param_190));
let _e788 = g_1[0u];
phi_6187_ = mix(_e766, (mix(vec3<f32>(0.13f, 0.21f, 0.09f), (vec3<f32>(0.85f, 0.5f, 0.12f) * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e767 * 0.7f))), vec3(smoothstep(0.3f, 0.6f, _e775))) * (0.55f + (0.75f * _e782))), vec3(((max(-(_e750), 0f) * smoothstep(0.05f, 0.3f, ((_e684 + (0.1f * _e788)) + 0.06f))) * (1f - (0.6f * _e760)))));
}
let _e800 = phi_6187_;
let _e803 = given.uOwn[7i];
phi_6192_ = _e800;
if (_e803 < 0f) {
let _e805 = g_1[0u];
param_191 = (((((_e663 - (_e682 * (1f + (0.1f * _e805)))) - _e665) / _e667) * 9f) + _e714);
let _e814 = msBand_f((&param_191));
phi_6192_ = (_e800 * mix(1f, _e814, (max(-(_e803), 0f) * (1f - (0.7f * _e760)))));
}
let _e823 = phi_6192_;
let _e824 = (_e803 > 0f);
phi_6198_ = _e733;
phi_6197_ = _e823;
if _e824 {
let _e825 = (*p_11);
param_192 = (_e825 * vec2<f32>(310f, 240f));
let _e827 = noise_f((&param_192));
let _e831 = (*p_11)[1u];
let _e837 = max(_e803, 0f);
let _e845 = (_e653 - (i32(floor((f32(_e653) / f32(5i)))) * 5i));
param_193 = _e845;
let _e846 = msDye_f((&param_193));
param_194 = _e845;
let _e847 = msDye_f((&param_194));
phi_6198_ = mix(_e733, ((0.62f + (0.1f * (_e827 - 0.5f))) + (0.14f * (1f - smoothstep(0f, 0.006f, (_e663 - _e831))))), _e837);
phi_6197_ = mix(_e823, (mix((_e846 * _e847), vec3<f32>(0.9f, 0.9f, 0.9f), vec3((0.25f + (_e659 * 0.05714286f)))) * (0.45f + (_e659 * 0.071428575f))), vec3(_e837));
}
let _e859 = phi_6198_;
let _e861 = phi_6197_;
let _e865 = g_1[2u];
let _e873 = (*p_11);
param_195 = _e873;
param_196 = ((((0.5f - _e684) * 0.024f) * _e661) - (((_e865 - 0.45f) * 0.04f) * (1.2f - _e660)));
param_197 = (_e627 + (0.012f * _e661));
let _e874 = msWedge_f((&param_195), (&param_196), (&param_197));
let _e875 = msSun;
let _e880 = msAmb;
let _e884 = msAmb;
let _e889 = vec3(_e874);
phi_6204_ = _e677;
if _e824 {
phi_6204_ = (_e677 * (1f - (0.5f * max(_e803, 0f))));
}
let _e896 = phi_6204_;
param_198 = _e671;
let _e897 = msDye_f((&param_198));
param_199 = _e671;
let _e898 = msDye_f((&param_199));
let _e899 = msSun;
let _e900 = msAmb;
let _e908 = given.uEnergy;
let _e922 = mix(_e639, _e644, _e889);
let _e932 = given.uSpace;
let _e936 = max(_e803, 0f);
let _e942 = (*p_11)[1u];
let _e944 = ((_e942 - _e665) / _e667);
let _e945 = msFog;
let _e949 = given.uLow;
let _e954 = given.uTravel;
let _e959 = vec2<f32>(((_e669 * 1.3f) + (_e954 * 0.01f)), ((_e944 * 1.1f) + _e686));
param_200 = _e959;
let _e960 = msN2_f((&param_200));
n1_ = _e960;
param_201 = ((_e959 * 2.3f) + vec2<f32>((_e954 * 0.012f), 3f));
let _e965 = msN2_f((&param_201));
n2_ = _e965;
param_202 = ((_e959 * 5.1f) + vec2<f32>(1.7f, 1.7f));
let _e968 = noise_f((&param_202));
let _e970 = n1_[0u];
let _e973 = n2_[0u];
let _e977 = (((0.55f * _e970) + (0.3f * _e973)) + (0.15f * _e968));
let _e982 = smoothstep(0f, 0.3f, ((((-0.2f + (0.8f * _e945)) + (0.14f * _e949)) - _e944) + ((_e977 - 0.42f) * 2f)));
let _e986 = n1_[2u];
let _e990 = n2_[2u];
let _e994 = n2_[1u];
let _e997 = msLow;
let _e998 = msMid;
let _e999 = msSun;
let _e1004 = vec3(clamp(((((((0.86f + (0.2f * _e968)) + (0.1f * _e986)) + (0.06f * _e990)) - (0.05f * _e994)) * 2.6f) - 1.75f), 0f, 1f));
let _e1007 = msAmb;
let _e1010 = mix(mix(_e997, mix(_e998, _e999, vec3<f32>(0.5f, 0.5f, 0.5f)), _e1004), mix((_e644 * 0.85f), (_e1007 * 1.15f), _e1004), _e889);
let _e1015 = heard_1[3u];
let _e1023 = mix(_e1010, ((_e635 * 0.62f) + (_e1010 * 0.66f)), vec3(min(((_e1015 * (0.3f + (0.5f * _e908))) * (0.35f + _e977)), 0.62f)));
let _e1024 = (_e750 > 0f);
phi_6207_ = _e982;
if _e1024 {
let _e1026 = msFog;
phi_6207_ = (_e982 * (1f - ((max(_e750, 0f) * (1f - smoothstep(-0.2f, 1f, _e1026))) * 0.9f)));
}
let _e1034 = phi_6207_;
phi_6212_ = _e1034;
phi_6211_ = _e1023;
if _e824 {
let _e1035 = msFog;
let _e1042 = heard_1[3u];
phi_6212_ = mix(_e1034, (0.55f * (1f - smoothstep(-0.5f, 0.3f, (_e944 - (0.4f * _e1035))))), _e936);
phi_6211_ = mix(_e1023, (((_e635 * _e1042) * 0.4f) + _e922), vec3(_e936));
}
let _e1049 = phi_6212_;
let _e1051 = phi_6211_;
let _e1054 = mix(mix((mix((_e861 * ((_e875 * (0.1f + ((1.25f * _e859) * _e859))) + (_e880 * 0.25f))), ((_e861 * _e884) * (0.25f + (0.8f * _e859))), _e889) + ((((((_e861 * mix(_e897, (_e898 * mix(_e899, (_e900 * 1.6f), _e889)), vec3<f32>(0.6f, 0.6f, 0.6f))) * _e896) * _e908) / vec3((1f + ((0.9f * _e896) * _e908)))) * exp((_e684 * -3f))) * (0.2f + _e859))), _e922, vec3((clamp((((0.05f + (_e659 * 0.085714296f)) + ((0.45f * smoothstep(0.25f, 1.1f, _e683)) * (0.5f + (_e659 * 0.071428575f)))) * mix(0.8f, 1.1f, _e932)), 0f, 1f) * (1f - (0.55f * _e936))))), _e1051, vec3((_e1049 * 0.92f)));
phi_6223_ = _e1054;
if _e1024 {
param_203 = (_e669 * 3f);
let _e1060 = msDip_f((&param_203));
let _e1063 = msFog;
let _e1066 = (((mix(-0.6f, (0.5f - (0.12f * _e661)), max(_e750, 0f)) + (0.03f * _e1060)) + (0.05f * _e1063)) - _e944);
let _e1069 = (*p_11)[0u];
let _e1073 = (*p_11)[1u];
let _e1080 = given.uTime;
param_204 = vec2<f32>((_e1069 * (30f + (_e659 * 12.857143f))), (((_e1073 - _e579) * (160f + ((_e659 * 71.42857f) * _e660))) + (_e1080 * 0.25f)));
let _e1084 = noise_f((&param_204));
let _e1085 = (*p_11)[0u];
let _e1089 = (*p_11)[1u];
param_205 = vec2<f32>(((_e1085 * 2.2f) + (_e1080 * 0.01f)), ((_e1089 - _e579) * 22f));
let _e1093 = noise_f((&param_205));
let _e1094 = msLow;
let _e1095 = msMid;
let _e1097 = msSun;
let _e1099 = msTop;
let _e1101 = (*p_11)[1u];
let _e1111 = msAmb;
let _e1113 = msTop;
let _e1119 = msSun;
let _e1124 = given.uHigh;
let _e1131 = (mix((mix(mix(mix(_e1094, _e1095, vec3<f32>(0.35f, 0.35f, 0.35f)), _e1097, vec3<f32>(0.12f, 0.12f, 0.12f)), (_e1099 * 0.62f), vec3(clamp((0.12f + ((_e579 - _e1101) * 1.5f)), 0f, 1f))) * (0.88f + (0.2f * _e1093))), ((_e1111 * 0.62f) + (_e1113 * 0.12f)), vec3((_e874 * 0.85f))) + ((((_e1119 * (1f - (0.75f * _e874))) * (0.02f + (0.1f * _e1124))) * smoothstep(0.62f, 0.95f, _e1084)) * _e661));
let _e1135 = heard_1[3u];
let _e1145 = max(_e1066, 0f);
let _e1166 = msSun;
let _e1167 = msAmb;
phi_6223_ = (mix(_e1054, mix((mix(_e1131, ((_e635 * 0.55f) + (_e1131 * 0.7f)), vec3(min(((_e1135 * (0.25f + (0.45f * _e908))) * (0.5f + (0.7f * _e1093))), 0.6f))) * (1f - ((0.45f * exp((_e1145 * -9f))) * smoothstep(0.3f, 0.6f, select(0f, 1f, (((_e663 - _e665) + (0.2f * _e1084)) > 0f)))))), _e639, vec3(((_e659 * 0.042857148f) * (1f - _e874)))), vec3(smoothstep(-0.03f, 0.03f, _e1066))) + (((((mix(_e1166, (_e1167 * 1.5f), _e889) * 0.3f) * exp(((-(_e1066) * _e1066) * 1500f))) * _e661) * _e661) * smoothstep(0.35f, 0.7f, _e1084)));
}
let _e1182 = phi_6223_;
let _e1185 = (_e649 + (_e1182 * (_e651 * _e680)));
let _e1187 = (_e651 * (1f - _e680));
local_24 = _e1185;
local_25 = _e1187;
if (_e1187 < 0.01f) {
phi_6252_ = _e1185;
phi_6250_ = _e1187;
break;
}
param_206 = (_e653 + 1i);
let _e1190 = (*p_11);
param_207 = _e1190;
param_208 = _e579;
let _e1191 = msRange_f((&param_206), (&param_207), (&param_208), (&param_209));
let _e1192 = param_209;
cm = _e1192;
local_26 = _e1191;
continue;
} else {
break;
}
continuing {
let _e1574 = local_24;
phi_6233_ = _e1574;
let _e1577 = local_25;
phi_6222_ = _e1577;
let _e1580 = local_26;
phi_6183_ = _e1580;
phi_6182_ = (_e655 + 1i);
}
}
let _e1195 = phi_6252_;
let _e1197 = phi_6250_;
phi_6251_ = _e1195;
phi_6248_ = 0i;
loop {
let _e1199 = phi_6251_;
let _e1201 = phi_6248_;
local_21 = _e1199;
if ((_e1201 < 1i) && (_e1197 > 0f)) {
let _e1205 = msLow;
let _e1206 = msMid;
let _e1210 = msMid;
let _e1211 = msTop;
let _e1216 = msTop;
let _e1221 = (*p_11)[0u];
let _e1223 = (*p_11)[1u];
let _e1227 = given.uTravel;
let _e1230 = (*p_11)[1u];
let _e1232 = (*p_11)[0u];
let _e1235 = vec2<f32>((((_e1221 * 1.1f) + (_e1223 * 1.5f)) + (_e1227 * 0.004f)), ((_e1230 * 11f) - (_e1232 * 0.8f)));
param_210 = _e1235;
let _e1236 = noise_f((&param_210));
param_211 = ((_e1235 * vec2<f32>(2.1f, 2.7f)) + vec2<f32>(4f, 4f));
let _e1240 = noise_f((&param_211));
param_212 = (_e1235 * vec2<f32>(6f, 4f));
let _e1244 = noise_f((&param_212));
let _e1247 = msMid;
let _e1248 = msSun;
param_213 = 0.24f;
param_214 = 0.6f;
param_215 = _e630;
let _e1254 = msDown_f((&param_213), (&param_214), (&param_215));
let _e1258 = (*p_11);
param_216 = _e1258;
param_217 = mix(mix(mix(mix(_e1205, _e1206, vec3(smoothstep(0.015f, 0.15f, _e630))), mix(_e1210, _e1211, vec3<f32>(0.62f, 0.62f, 0.62f)), vec3(smoothstep(0.13f, 0.3f, _e630))), _e1216, vec3(smoothstep(0.25f, 0.6f, _e630))), mix(_e1247, _e1248, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((((0.4f * smoothstep(0.46f, 0.8f, (((0.6f * _e1236) + (0.3f * _e1240)) + (0.1f * _e1244)))) * smoothstep(0.1f, 0.24f, _e630)) * _e1254)));
let _e1259 = msStars_f((&param_216), (&param_217));
let _e1262 = given.uOwn[7i];
phi_6260_ = _e1259;
if (_e1262 > 0f) {
let _e1264 = msMid;
param_218 = 1i;
let _e1266 = msDye_f((&param_218));
let _e1269 = msTop;
param_219 = 0i;
let _e1271 = msDye_f((&param_219));
let _e1278 = (*p_11);
param_220 = (_e1278 * vec2<f32>(310f, 240f));
let _e1280 = noise_f((&param_220));
phi_6260_ = mix(_e1259, (mix(((_e1264 * 0.5f) + (_e1266 * 0.5f)), ((_e1269 * 0.5f) + ((_e1271 * 0.5f) * 0.8f)), vec3(smoothstep(0f, 0.4f, _e630))) * (0.9f + (0.1f * _e1280))), vec3((0.75f * max(_e1262, 0f))));
}
let _e1289 = phi_6260_;
let _e1291 = (*p_11);
param_221 = _e1291;
param_222 = 0f;
param_223 = (_e627 + 0.008f);
let _e1292 = msWedge_f((&param_221), (&param_222), (&param_223));
let _e1294 = max(_e630, 0f);
local_27 = (_e1199 + (mix(_e1289, _e644, vec3(((0.8f * _e1292) * exp((_e1294 * -6f))))) * _e1197));
continue;
} else {
break;
}
continuing {
let _e1597 = local_27;
phi_6251_ = _e1597;
phi_6248_ = (_e1201 + 1i);
}
}
let _e1304 = (*p_11);
param_224 = _e1304;
param_225 = 0f;
param_226 = 0.025f;
let _e1305 = msWedge_f((&param_224), (&param_225), (&param_226));
let _e1308 = msSun;
param_227 = 0f;
param_228 = 0.1f;
param_229 = _e630;
let _e1310 = msDown_f((&param_227), (&param_228), (&param_229));
let _e1313 = given.uLevel;
let _e1316 = given.uEnergy;
let _e1321 = local_21;
let _e1323 = (*p_11);
param_230 = (_e1323 - vec2<f32>(mix(0.16f, 0.43f, _e574), (0.015000001f - _e578)));
let _e1328 = msGlint_f((&param_230));
let _e1331 = given.uHits;
let _e1334 = (*p_11);
let _e1335 = msAx;
param_231 = ((_e1321 + (((_e1308 * (_e1305 * (1f - _e1305))) * _e1310) * (0.04f + ((0.5f * _e1313) * _e1316)))) + ((vec3<f32>(1f, 0.85f, 0.6f) * _e1328) * _e1331));
param_232 = (_e1334 - vec2<f32>((_e1335 + 0.02f), (-0.1f - _e578)));
param_233 = mix(_e639, _e644, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1341 = msVeil_f((&param_231), (&param_232), (&param_233));
phi_6254_ = 1f;
phi_6253_ = 0i;
loop {
let _e1343 = phi_6254_;
let _e1345 = phi_6253_;
local_22 = _e1343;
if (_e1345 < 12i) {
let _e1347 = f32(_e1345);
let _e1349 = select(1f, 0f, (_e1347 < 7f));
let _e1350 = (*p_11);
let _e1351 = msAx;
param_234 = (_e1347 + 2f);
let _e1355 = msH_f((&param_234));
param_235 = (_e1347 + 40f);
let _e1362 = msH_f((&param_235));
let _e1367 = (_e1350 - vec2<f32>(((_e1351 + mix(-0.1f, 0.1f, _e1349)) + (0.1f * (_e1355 - 0.5f))), ((_e579 + mix(-0.2f, -0.115f, _e1349)) + (0.018f * (_e1362 - 0.5f)))));
local_28 = min(_e1343, dot(_e1367, _e1367));
continue;
} else {
break;
}
continuing {
let _e1603 = local_28;
phi_6254_ = _e1603;
phi_6253_ = (_e1345 + 1i);
}
}
let _e1372 = local_22;
param_236 = _e1372;
param_237 = 0.002f;
let _e1373 = msLamp_f((&param_236), (&param_237));
let _e1375 = msNight;
let _e1379 = given.uKeys;
let _e1383 = (_e1341 + ((vec3<f32>(1f, 0.74f, 0.4f) * _e1373) * ((0.35f + (0.35f * _e1375)) + (0.9f * _e1379))));
let _e1385 = (*p_11)[0u];
let _e1386 = msAsp;
let _e1389 = (_e1385 + min((0.5f * _e1386), 0.95f));
let _e1390 = (_e1389 < 0.7f);
phi_3174_ = _e1390;
if _e1390 {
let _e1391 = (*p_11)[1u];
phi_3174_ = (_e1391 < -0.2f);
}
let _e1394 = phi_3174_;
phi_6259_ = _e1383;
if _e1394 {
param_238 = _e1389;
let _e1395 = msStand_f((&param_238));
let _e1397 = (*p_11)[1u];
let _e1399 = vec2<f32>((_e1389 - 0.235f), (_e1397 + 0.3769f));
f1_ = _e1399;
let _e1401 = (*p_11)[1u];
let _e1403 = vec2<f32>((_e1389 - 0.305f), (_e1401 + 0.4042f));
f2_ = _e1403;
param_239 = (_e1399 * vec2<f32>(15.151515f, 15.151515f));
param_240 = 1f;
let _e1405 = msFigure_f((&param_239), (&param_240));
param_241 = (_e1403 * vec2<f32>(16.129032f, 16.129032f));
param_242 = -1f;
let _e1408 = msFigure_f((&param_241), (&param_242));
let _e1411 = f1_[1u];
let _e1416 = f2_[1u];
let _e1420 = msSun;
let _e1423 = f1_[0u];
param_243 = (_e1405 * 0.066f);
let _e1427 = msIn_f((&param_243));
let _e1430 = msSun;
let _e1433 = f2_[0u];
param_244 = (_e1408 * 0.062f);
let _e1437 = msIn_f((&param_244));
let _e1441 = (*p_11)[1u];
let _e1444 = (*p_11)[1u];
param_245 = vec2<f32>(((_e1389 * 5f) - (_e1441 * 5f)), ((_e1444 * 8f) + (_e1389 * 6f)));
let _e1449 = msFace_f((&param_245));
g_2 = _e1449;
let _e1451 = g_2[0u];
let _e1455 = g_2[1u];
let _e1459 = _e1449.xy;
let _e1465 = (0.5f + ((0.5f * ((_e1451 * -0.5f) + (_e1455 * 0.6f))) / sqrt((1f + (dot(_e1459, _e1459) * 0.4f)))));
let _e1466 = (*p_11)[1u];
let _e1467 = (_e1395 - _e1466);
let _e1468 = msRock;
let _e1469 = msAmb;
let _e1471 = msSun;
let _e1473 = given.uMic;
let _e1487 = g_2[2u];
let _e1491 = msAmb;
let _e1493 = msSun;
let _e1498 = msWin;
let _e1499 = g_2[1u];
phi_6258_ = mix(mix(_e1383, ((mix(vec3<f32>(0.2f, 0.15f, 0.15f), vec3<f32>(0.66f, 0.24f, 0.17f), vec3(smoothstep(0.027f, 0.031f, _e1411))) * _e1420) * (0.75f - (9f * _e1423))), vec3(_e1427)), ((mix(vec3<f32>(0.14f, 0.14f, 0.18f), vec3<f32>(0.68f, 0.48f, 0.26f), vec3(smoothstep(0.025f, 0.029f, _e1416))) * _e1430) * (0.75f - (9f * _e1433))), vec3(_e1437));
phi_6257_ = 0i;
loop {
let _e1508 = phi_6258_;
let _e1510 = phi_6257_;
local_23 = _e1508;
if (_e1510 < 5i) {
let _e1512 = f32(_e1510);
let _e1514 = (0.027f - (0.004f * _e1512));
let _e1516 = (0.0105f - (0.001f * _e1512));
let _e1522 = (*p_11)[1u];
q_7 = vec2<f32>(((_e1389 - 0.1f) - (0.004f * sin((_e1512 * 2.4f)))), ((_e1522 + 0.3023f) - (0.017f * _e1512)));
let _e1528 = q_7[0u];
let _e1535 = q_7[1u];
q_7[1u] = (_e1535 + ((_e1528 * 0.22f) * sin(((_e1512 * 1.9f) + 1f))));
let _e1537 = q_7;
let _e1548 = msRock;
let _e1549 = msAmb;
let _e1551 = msSun;
let _e1552 = q_7[1u];
let _e1555 = q_7[0u];
local_29 = mix(_e1508, (_e1548 * ((_e1549 * 0.3f) + (_e1551 * clamp(((0.45f + (28f * _e1552)) - (9f * _e1555)), 0f, 1f)))), vec3((1f - smoothstep(-0.12f, 0.12f, (sqrt(length(((_e1537 * _e1537) / vec2<f32>((_e1514 * _e1514), (_e1516 * _e1516))))) - 1f)))));
continue;
} else {
break;
}
continuing {
let _e1609 = local_29;
phi_6258_ = _e1609;
phi_6257_ = (_e1510 + 1i);
}
}
param_246 = -(_e1467);
let _e1565 = msIn_f((&param_246));
let _e1568 = local_23;
phi_6259_ = mix(_e1568, mix(((_e1468 * ((_e1469 * 0.25f) + ((_e1471 * (0.06f + (((1.1f + (1.2f * _e1473)) * _e1465) * _e1465))) * exp((_e1467 * -5f))))) * (0.6f + (0.5f * _e1487))), (((_e1491 * 0.6f) + ((_e1493 * 0.5f) * _e1465)) * 0.95f), vec3((_e1498 * smoothstep(0.1f, 0.5f, ((_e1499 + 0.6f) - (4f * _e1467)))))), vec3(_e1565));
}
let _e1571 = phi_6259_;
return _e1571;
}
fn msHour_f(a_3: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>, day: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e493 = given.uVar;
let _e495 = (*a_3);
let _e496 = (*b_3);
let _e499 = (*night);
let _e500 = msNight;
let _e503 = (*day);
let _e506 = given.uOwn[0i];
return mix(mix(select(_e496, _e495, vec3((_e493 < 0.5f))), _e499, vec3(_e500)), _e503, vec3(max(_e506, 0f)));
}
fn msSet_f() {
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: i32;
var param_268: i32;
let _e512 = given.uOwn[0i];
msNight = max(-(_e512), 0f);
let _e517 = given.uOwn[1i];
msWin = max(_e517, 0f);
let _e520 = max(-(_e517), 0f);
param_247 = vec3<f32>(1.12f, 0.79f, 0.55f);
param_248 = vec3<f32>(1.16f, 0.64f, 0.5f);
param_249 = vec3<f32>(0.46f, 0.53f, 0.64f);
param_250 = vec3<f32>(1.1f, 1.03f, 0.9f);
let _e521 = msHour_f((&param_247), (&param_248), (&param_249), (&param_250));
msSun = _e521;
param_251 = vec3<f32>(0.33f, 0.45f, 0.63f);
param_252 = vec3<f32>(0.17f, 0.3f, 0.47f);
param_253 = vec3<f32>(0.025f, 0.045f, 0.1f);
param_254 = vec3<f32>(0.2f, 0.42f, 0.7f);
let _e522 = msHour_f((&param_251), (&param_252), (&param_253), (&param_254));
msTop = _e522;
param_255 = vec3<f32>(0.9f, 0.71f, 0.69f);
param_256 = vec3<f32>(0.84f, 0.6f, 0.6f);
param_257 = vec3<f32>(0.11f, 0.16f, 0.27f);
param_258 = vec3<f32>(0.8f, 0.87f, 0.9f);
let _e523 = msHour_f((&param_255), (&param_256), (&param_257), (&param_258));
msMid = _e523;
param_259 = vec3<f32>(0.56f, 0.54f, 0.66f);
param_260 = vec3<f32>(0.5f, 0.5f, 0.63f);
param_261 = vec3<f32>(0.11f, 0.15f, 0.25f);
param_262 = vec3<f32>(0.66f, 0.76f, 0.84f);
let _e524 = msHour_f((&param_259), (&param_260), (&param_261), (&param_262));
msLow = _e524;
param_263 = vec3<f32>(0.31f, 0.41f, 0.58f);
param_264 = vec3<f32>(0.31f, 0.41f, 0.58f);
param_265 = vec3<f32>(0.06f, 0.1f, 0.18f);
param_266 = vec3<f32>(0.34f, 0.47f, 0.64f);
let _e525 = msHour_f((&param_263), (&param_264), (&param_265), (&param_266));
msAmb = _e525;
msRock = mix(vec3<f32>(0.5f, 0.46f, 0.45f), vec3<f32>(0.8f, 0.42f, 0.27f), vec3(_e520));
let _e529 = given.uVar;
let _e532 = msWin;
msSnow = ((select(0.68f, 0.42f, (_e529 < 0.5f)) + (1.5f * _e532)) - (1.1f * _e520));
let _e539 = given.uOwn[2i];
msForm = _e539;
let _e542 = given.uOwn[3i];
msFog = _e542;
let _e543 = msTop;
let _e544 = msTop;
param_267 = 1i;
let _e545 = msDye_f((&param_267));
let _e550 = given.uPad;
msTop = mix(_e543, (_e544 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e545 * 0.75f))), vec3((0.5f * _e550)));
let _e554 = msLow;
let _e555 = msLow;
param_268 = 0i;
let _e556 = msDye_f((&param_268));
let _e561 = given.uDrone;
msLow = mix(_e554, (_e555 * (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e556 * 0.75f))), vec3((0.55f * _e561)));
let _e567 = given.uRes[0u];
let _e570 = given.uRes[1u];
msAsp = (_e567 / _e570);
msPx = (1.1f / _e570);
let _e574 = given.uLoop;
msLc = (0.5f - (0.5f * cos((6.2831855f * _e574))));
return;
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var phi_6533_: vec3<f32>;
msSet_f();
let _e492 = given.uVar;
if (_e492 < 0.5f) {
let _e494 = (*p_12);
param_269 = _e494;
let _e495 = msCone_f((&param_269));
phi_6533_ = _e495;
} else {
let _e496 = (*p_12);
param_270 = _e496;
let _e497 = msTerrace_f((&param_270));
phi_6533_ = _e497;
}
let _e499 = phi_6533_;
return clamp(_e499, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e489 = (*a_4);
let _e490 = cos(_e489);
let _e491 = (*a_4);
let _e492 = sin(_e491);
return mat2x2<f32>(vec2<f32>(_e490, -(_e492)), vec2<f32>(_e492, _e490));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_271: f32;
var phi_6534_: f32;
let _e492 = given.uStand[0u];
param_271 = _e492;
let _e493 = rot_f((&param_271));
let _e494 = (*p_13);
(*p_13) = (_e493 * _e494);
let _e498 = given.uBend[0u];
if (_e498 > 1.5f) {
let _e500 = (6.2831855f / _e498);
let _e501 = (*p_13);
let _e502 = length(_e501);
if (_e502 > 0.00001f) {
let _e505 = (*p_13)[1u];
let _e507 = (*p_13)[0u];
phi_6534_ = atan2(_e505, _e507);
} else {
phi_6534_ = 0f;
}
let _e510 = phi_6534_;
let _e517 = abs(((_e510 - (floor((_e510 / _e500)) * _e500)) - (3.1415927f / _e498)));
(*p_13) = (vec2<f32>(cos(_e517), sin(_e517)) * _e502);
}
let _e524 = given.uBend[1u];
let _e526 = (*p_13);
let _e527 = (*p_13);
let _e532 = (*p_13);
(*p_13) = (_e532 * max(0.2f, (1f + ((0.55f * _e524) * dot(_e526, _e527)))));
let _e536 = given.uBend[2u];
let _e539 = (*p_13)[1u];
let _e542 = given.uTime;
let _e546 = (*p_13)[1u];
let _e554 = (*p_13)[0u];
let _e559 = (*p_13)[0u];
let _e568 = (*p_13);
(*p_13) = (_e568 + (vec2<f32>((sin(((_e539 * 9f) + (_e542 * 0.53f))) + (0.6f * sin(((_e546 * 21f) - (_e542 * 0.71f))))), (sin(((_e554 * 8f) - (_e542 * 0.47f))) + (0.6f * sin(((_e559 * 19f) + (_e542 * 0.67f)))))) * (0.02f * _e536)));
let _e570 = (*p_13);
let _e573 = given.uStand[3u];
let _e577 = given.uStand;
return ((_e570 / vec2(_e573)) + _e577.yz);
}
fn main_1() {
var param_272: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec3<f32>;
var param_275: vec2<f32>;
var param_276: vec3<f32>;
var param_277: f32;
var param_278: vec3<f32>;
var param_279: vec2<f32>;
var phi_6168_: vec2<f32>;
var phi_6169_: vec3<f32>;
let _e497 = gl_FragCoord_1[0u];
let _e500 = given.uRes[1u];
let _e502 = gl_FragCoord_1[1u];
let _e504 = gl_FragCoord_1;
let _e509 = vec4<f32>(_e497, (_e500 - _e502), _e504.z, _e504.w).xy;
let _e511 = given.uRes;
let _e515 = ((_e509 - (_e511 * 0.5f)) / vec2(_e500));
let _e517 = given.uSize;
let _e520 = (_e515 / vec2((0.5f + _e517)));
let _e522 = given.uWorld;
let _e523 = (_e522 > 0.5f);
phi_6168_ = _e520;
if _e523 {
param_272 = _e520;
let _e524 = worldStand_f((&param_272));
phi_6168_ = _e524;
}
let _e526 = phi_6168_;
param_273 = _e526;
let _e527 = render_f((&param_273));
let _e528 = max(_e527, vec3<f32>(0f, 0f, 0f));
phi_6169_ = _e528;
if _e523 {
param_274 = _e528;
param_275 = _e515;
let _e529 = worldColour_f((&param_274), (&param_275));
phi_6169_ = _e529;
}
let _e531 = phi_6169_;
param_276 = _e531;
let _e533 = given.uHue;
param_277 = _e533;
let _e534 = hueShift_f((&param_276), (&param_277));
param_278 = _e534;
let _e535 = grade_f((&param_278));
let _e537 = given.uTime;
param_279 = (_e509 + vec2((fract(_e537) * 91.7f)));
let _e542 = hash21_f((&param_279));
let _e547 = clamp((_e535 + vec3(((_e542 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e547.x, _e547.y, _e547.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
