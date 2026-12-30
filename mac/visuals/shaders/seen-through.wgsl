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
var<private> seFlower: array<vec4<f32>, 14>;
var<private> seLeaf: array<vec4<f32>, 9>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> sePx: f32;
var<private> seSoft: f32;
var<private> seBody: f32;
var<private> sePart: f32;
var<private> seEdge: f32;
var<private> seInk: array<vec3<f32>, 5>;
var<private> seNow: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e485 = (*p);
(*p) = fract((_e485 * vec2<f32>(105.354f, 406.228f)));
let _e488 = (*p);
let _e489 = (*p);
let _e492 = (*p);
(*p) = (_e492 + vec2(dot(_e488, (_e489 + vec2<f32>(47.04f, 47.04f)))));
let _e496 = (*p)[0u];
let _e498 = (*p)[1u];
return fract((_e496 * _e498));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e485 = (*c);
let _e493 = (*c)[2u];
let _e497 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e485.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e497)) * _e493);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e487 = (*c_1);
let _e492 = (*c_1);
let _e498 = (*c_1)[2u];
let _e500 = (*c_1)[1u];
let _e503 = mix(vec4<f32>(_e487.z, _e487.y, -1f, 0.6666667f), vec4<f32>(_e492.y, _e492.z, 0f, -0.33333334f), vec4(step(_e498, _e500)));
q = _e503;
let _e506 = (*c_1)[0u];
let _e511 = (*c_1)[0u];
let _e516 = q[0u];
let _e517 = (*c_1)[0u];
r = mix(vec4<f32>(_e503.x, _e503.y, _e503.w, _e506), vec4<f32>(_e511, _e503.y, _e503.z, _e503.x), vec4(step(_e516, _e517)));
let _e522 = r[0u];
let _e524 = r[3u];
let _e526 = r[1u];
let _e528 = (_e522 - min(_e524, _e526));
let _e530 = r[2u];
let _e531 = r[3u];
let _e532 = r[1u];
let _e539 = r[0u];
let _e542 = r[0u];
return vec3<f32>(abs((_e530 + ((_e531 - _e532) / ((6f * _e528) + 0.000001f)))), (_e528 / (_e539 + 0.000001f)), _e542);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6494_: bool;
let _e489 = given.uCalm;
let _e490 = (_e489 <= 0f);
phi_6494_ = _e490;
if _e490 {
let _e492 = given.uPull;
phi_6494_ = (_e492 <= 0f);
}
let _e495 = phi_6494_;
if _e495 {
let _e496 = (*c_2);
return _e496;
}
let _e497 = (*c_2);
param = _e497;
let _e498 = gradeToHsv_f((&param));
h = _e498;
let _e500 = given.uArcMid;
let _e502 = given.uArcWide;
let _e504 = h[0u];
let _e512 = h[1u];
let _e515 = h[2u];
param_1 = vec3<f32>(fract((_e500 + (_e502 * sin((6.2831855f * (_e504 - 0.32f)))))), (_e512 * 0.9f), _e515);
let _e517 = gradeToRgb_f((&param_1));
let _e518 = (*c_2);
let _e520 = given.uPull;
(*c_2) = mix(_e518, _e517, vec3(_e520));
let _e523 = (*c_2);
let _e525 = (*c_2);
(*c_2) = mix(_e525, vec3(dot(_e523, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e489));
let _e529 = min(_e489, 0.5f);
let _e530 = (*c_2);
return ((_e530 * (1f - (0.2f * _e529))) + vec3((0.024f * _e529)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e486 = (*turn);
let _e487 = (_e486 * 6.2831855f);
let _e488 = cos(_e487);
let _e489 = (*c_3);
let _e491 = (*c_3);
let _e496 = (*c_3);
return (((_e489 * _e488) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e491) * sin(_e487))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e496)) * (1f - _e488)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e485 = (*c_4);
return dot(_e485, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6936_: f32;
var phi_6937_: vec3<f32>;
var phi_6938_: f32;
let _e489 = (*c_5);
let _e493 = given.uTouch[0u];
(*c_5) = (min(_e489, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e493)));
let _e497 = (*c_5);
let _e500 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e497, vec3((1f + (select(1.1f, 0.7f, (_e500 < 0f)) * _e500)))), vec3<f32>(0f, 0f, 0f));
let _e508 = (*c_5);
param_2 = _e508;
let _e509 = worldLight_f((&param_2));
let _e512 = given.uTouch[3u];
phi_6936_ = _e509;
if (_e512 > 0f) {
let _e514 = (*c_5);
(*c_5) = max((_e514 + vec3((_e512 * (1f - (2f * min(_e509, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e522 = (*c_5);
param_3 = _e522;
let _e523 = worldLight_f((&param_3));
phi_6936_ = _e523;
}
let _e525 = phi_6936_;
let _e527 = given.uToned;
if (_e527 > 0f) {
let _e529 = clamp(_e525, 0f, 1f);
if (_e529 < 0.5f) {
let _e533 = given.uTones[0i];
let _e536 = given.uTones[1i];
phi_6937_ = mix(_e533, _e536, vec3(smoothstep(0f, 0.5f, _e529)));
} else {
let _e542 = given.uTones[1i];
let _e545 = given.uTones[2i];
phi_6937_ = mix(_e542, _e545, vec3(smoothstep(0.5f, 1f, _e529)));
}
let _e550 = phi_6937_;
let _e551 = (*c_5);
(*c_5) = mix(_e551, _e550, vec3(_e527));
}
let _e554 = (*c_5);
param_4 = _e554;
let _e555 = worldLight_f((&param_4));
let _e557 = (*c_5);
let _e560 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e555), _e557, vec3((1f + (select(1.2f, 1f, (_e560 < 0f)) * _e560)))), vec3<f32>(0f, 0f, 0f));
let _e570 = given.uMist[3u];
if (_e570 > 0f) {
let _e573 = (*p_1)[1u];
let _e575 = clamp((0.5f + _e573), 0f, 1f);
let _e577 = given.uMistFrom;
if (_e577 < 0f) {
phi_6938_ = mix(1f, (1f - _e575), -(_e577));
} else {
phi_6938_ = mix(1f, _e575, _e577);
}
let _e584 = phi_6938_;
let _e585 = (*c_5);
let _e587 = given.uMist;
(*c_5) = mix(_e585, _e587.xyz, vec3(clamp((_e570 * mix(1f, (1.4f * _e584), abs(_e577))), 0f, 1f)));
}
let _e596 = (*c_5);
let _e598 = given.uEdge;
let _e599 = (*p_1);
return (_e596 * (1f - (_e598 * smoothstep(0.3f, 1.05f, length((_e599 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e490 = (*p_2);
let _e491 = floor(_e490);
let _e492 = (*p_2);
let _e493 = fract(_e492);
f = ((_e493 * _e493) * (vec2<f32>(3f, 3f) - (_e493 * 2f)));
param_5 = _e491;
let _e498 = hash21_f((&param_5));
param_6 = (_e491 + vec2<f32>(1f, 0f));
let _e500 = hash21_f((&param_6));
let _e502 = f[0u];
param_7 = (_e491 + vec2<f32>(0f, 1f));
let _e505 = hash21_f((&param_7));
param_8 = (_e491 + vec2<f32>(1f, 1f));
let _e507 = hash21_f((&param_8));
let _e508 = f[0u];
let _e511 = f[1u];
return mix(mix(_e498, _e500, _e502), mix(_e505, _e507, _e508), _e511);
}
fn seLine_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e486 = (*w);
let _e487 = sePx;
let _e490 = seSoft;
let _e491 = (max(_e486, (_e487 * 0.8f)) + _e490);
let _e492 = (*d);
let _e494 = (*d);
let _e499 = (*w);
return ((exp(((-(_e492) * _e494) / (_e491 * _e491))) * _e499) / _e491);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_426_: bool;
var phi_433_: bool;
var phi_440_: bool;
let _e486 = (*uv)[0u];
let _e487 = (_e486 < 0f);
phi_426_ = _e487;
if !(_e487) {
let _e489 = (*uv)[0u];
phi_426_ = (_e489 > 1f);
}
let _e492 = phi_426_;
phi_433_ = _e492;
if !(_e492) {
let _e495 = (*uv)[1u];
phi_433_ = (_e495 < 0f);
}
let _e498 = phi_433_;
phi_440_ = _e498;
if !(_e498) {
let _e501 = (*uv)[1u];
phi_440_ = (_e501 > 1f);
}
let _e504 = phi_440_;
if _e504 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e505 = (*uv);
let _e506 = textureSample(uMapT, uMapS, _e505);
return _e506;
}
fn seTaken_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e486 = (*c_6)[0u];
let _e488 = (*c_6)[1u];
let _e490 = (*c_6)[2u];
let _e494 = (*c_6);
(*c_6) = (_e494 / vec3(max(max(_e486, max(_e488, _e490)), 0.05f)));
let _e497 = (*c_6);
let _e498 = (vec3<f32>(1.75f, 1.75f, 1.75f) - _e497);
return (_e498 / vec3(max(dot(_e498, vec3<f32>(0.333f, 0.333f, 0.333f)), 0.05f)));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e485 = (*k);
(*k) = clamp(_e485, 0f, 4f);
let _e487 = (*k);
let _e489 = i32(floor(_e487));
let _e492 = given.uKind[_e489];
let _e497 = given.uKind[min((_e489 + 1i), 4i)];
let _e498 = (*k);
return mix(_e492, _e497, vec3(fract(_e498)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e485 = (*x);
let _e487 = (clamp(_e485, 0f, 1f) * 15f);
let _e489 = i32(floor(_e487));
let _e492 = given.uBands[_e489];
let _e497 = given.uBands[min((_e489 + 1i), 15i)];
return mix(_e492, _e497, fract(_e487));
}
fn sePetal_f(q_1: ptr<function, vec2<f32>>, lean: ptr<function, f32>, wid: ptr<function, f32>, hgt: ptr<function, f32>, open: ptr<function, f32>, e: ptr<function, f32>, size: ptr<function, f32>, seed: ptr<function, f32>, tone: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var phi_6737_: f32;
let _e496 = (*q_1)[1u];
let _e497 = (*hgt);
let _e498 = (_e496 / _e497);
if ((_e498 <= 0f) || (_e498 >= 1f)) {
return 0f;
}
let _e506 = (*wid);
let _e514 = (*seed);
let _e524 = ((((((_e506 * 1.12f) * sqrt(_e498)) * (1f - (_e498 * _e498))) * (1f + (0.05f * sin(((_e498 * 11f) + (_e514 * 30f)))))) * (1f + (0.35f * _e498))) + 0.0001f);
let _e526 = (*q_1)[0u];
let _e527 = (*lean);
let _e528 = (*open);
let _e535 = ((_e526 - (_e527 * (((2.1f * _e498) * (1f - (0.72f * _e498))) + (((_e528 * _e498) * _e498) * 1.5f)))) / _e524);
let _e536 = abs(_e535);
let _e538 = given.uHits;
if (_e538 > 0.004f) {
let _e541 = sePart;
let _e543 = (*wid);
let _e550 = (*size);
param_9 = (((1f - abs((_e535 + (((_e541 * 0.1f) * _e543) / _e524)))) * _e524) * _e550);
param_10 = 0.003f;
let _e552 = seLine_f((&param_9), (&param_10));
phi_6737_ = ((0.28f * _e538) * _e552);
} else {
phi_6737_ = 0f;
}
let _e555 = phi_6737_;
if (_e536 >= 1f) {
return _e555;
}
let _e559 = (*e);
let _e562 = smoothstep(0f, 1f, (((1f - _e536) * _e524) / (1.5f * _e559)));
let _e563 = (_e535 * _e535);
let _e566 = (*e);
let _e570 = sqrt(((1.03f - _e563) + ((_e566 / _e524) * 0.2f)));
let _e572 = (*seed);
let _e574 = (4.5f + (2f * _e572));
let _e576 = (0.8f * _e498);
let _e580 = (*seed);
let _e585 = (*tone);
(*tone) = (_e585 + _e562);
let _e589 = (1f - _e498);
let _e593 = seBody;
let _e596 = seEdge;
let _e600 = seEdge;
let _e602 = given.uTexture;
let _e606 = (*e);
return (_e555 + (_e562 * (((((0.05f + (0.065f / _e570)) + ((0.07f * _e589) * _e589)) * _e593) + ((0.05f / _e570) * (_e596 - 1f))) + (((_e600 * (0.05f + (0.07f * _e602))) * (1f - smoothstep(0.02f, (0.1f + ((_e606 / _e524) * 5f)), abs((fract(((_e535 * (_e574 + _e576)) + _e580)) - 0.5f))))) * smoothstep(0f, 0.2f, _e498)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e485 = (*n);
return fract((sin((_e485 * 127.1f)) * 43758.547f));
}
fn seHead_f(q_2: ptr<function, vec2<f32>>, size_1: ptr<function, f32>, n_1: ptr<function, f32>, at: ptr<function, f32>, far: ptr<function, f32>) -> vec3<f32> {
var param_11: f32;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: vec3<f32>;
var c_7: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: vec3<f32>;
var param_30: f32;
var param_31: vec3<f32>;
var c_8: vec2<f32>;
var param_32: f32;
var param_33: f32;
var phi_3083_: bool;
var phi_6740_: f32;
var phi_6739_: f32;
var phi_6738_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var phi_6741_: vec3<f32>;
var phi_6744_: vec3<f32>;
var phi_6747_: f32;
var phi_6746_: f32;
var phi_6745_: i32;
var phi_6756_: f32;
var phi_6755_: f32;
var local_3: f32;
var local_4: f32;
var phi_6752_: vec3<f32>;
var phi_3618_: bool;
var phi_3624_: bool;
var phi_3630_: bool;
var phi_6753_: vec3<f32>;
var local_5: f32;
var local_6: f32;
let _e514 = (*n_1);
param_11 = (_e514 + 3f);
let _e516 = hash11_f((&param_11));
let _e521 = given.uOwn[2i];
let _e522 = max(_e521, 0f);
let _e526 = given.uTime;
let _e528 = (*n_1);
let _e537 = (1f - (0.5f * max(-(_e521), 0f)));
let _e538 = sePx;
let _e539 = (*far);
let _e541 = (*size_1);
let _e542 = ((_e538 + _e539) / _e541);
let _e545 = given.uOwn[5i];
let _e547 = max(-(_e545), 0f);
let _e548 = (_e547 < 1f);
phi_3083_ = _e548;
if _e548 {
let _e550 = (*q_2)[1u];
phi_3083_ = (_e550 > 0f);
}
let _e553 = phi_3083_;
phi_6744_ = vec3<f32>(0f, 0f, 0f);
if _e553 {
phi_6740_ = 0f;
phi_6739_ = 0f;
phi_6738_ = 0i;
loop {
let _e555 = phi_6740_;
let _e557 = phi_6739_;
let _e559 = phi_6738_;
local = _e557;
local_1 = _e557;
local_2 = _e555;
if (_e559 < 5i) {
let _e561 = f32(_e559);
let _e562 = (*n_1);
let _e566 = fract(((_e562 * 0.377f) + (_e561 * 0.618f)));
let _e567 = (*n_1);
let _e571 = fract(((_e567 * 0.731f) + (_e561 * 0.413f)));
let _e583 = (*q_2);
param_12 = _e583;
param_13 = (_e537 * ((0.135f * (_e561 - 2f)) + (0.12f * (_e566 - 0.5f))));
param_14 = (_e537 * (0.29f + (0.09f * _e571)));
param_15 = (0.88f + (0.22f * _e566));
param_16 = (((0.22f * (_e516 - 0.5f)) + (0.8f * _e522)) + (0.02f * sin(((_e526 * 0.11f) + (_e528 * 2f)))));
param_17 = _e542;
let _e584 = (*size_1);
param_18 = _e584;
param_19 = _e571;
param_20 = _e555;
let _e585 = sePetal_f((&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
let _e586 = param_20;
local_5 = _e586;
local_6 = (_e557 + _e585);
continue;
} else {
break;
}
continuing {
let _e1084 = local_5;
phi_6740_ = _e1084;
let _e1087 = local_6;
phi_6739_ = _e1087;
phi_6738_ = (_e559 + 1i);
}
}
let _e590 = local;
phi_6741_ = vec3<f32>(0f, 0f, 0f);
if (_e590 > 0f) {
let _e592 = (*at);
let _e593 = seNow;
let _e594 = (_e592 - _e593);
let _e596 = (*n_1);
param_21 = fract((_e596 * 0.1875f));
let _e599 = band_f((&param_21));
let _e604 = given.uLoop;
let _e609 = (exp(((_e594 * -3f) * (_e594 * 3f))) * (0.5f - (0.5f * cos((6.2831855f * _e604)))));
let _e611 = seInk[1i];
let _e613 = given.uPad;
let _e618 = local_1;
let _e620 = seBody;
let _e622 = local_2;
let _e627 = seInk[1i];
let _e631 = given.uEnergy;
let _e634 = (*n_1);
param_22 = (fract((_e634 * 0.47f)) * 3f);
let _e638 = kindColour_f((&param_22));
param_23 = _e638;
let _e639 = seTaken_f((&param_23));
let _e644 = given.uHits;
let _e647 = seInk[4i];
phi_6741_ = ((mix(vec3<f32>(1f, 1f, 1f), _e611, vec3((0.5f * _e613))) * _e618) + ((((_e627 * (_e613 * (0.02f + (0.09f * _e609)))) + (_e639 * ((0.06f * _e599) * (0.4f + _e631)))) + (_e647 * ((0.1f * _e609) * _e644))) * (_e622 * _e620)));
}
let _e653 = phi_6741_;
phi_6744_ = (_e653 * (1f - _e547));
}
let _e657 = phi_6744_;
let _e660 = given.uOwn[6i];
phi_6752_ = _e657;
if (_e660 > 0f) {
let _e662 = max(_e660, 0f);
let _e665 = (*q_2);
let _e666 = (_e665 - vec2<f32>(0f, 0.5f));
c_7 = _e666;
let _e667 = length(_e666);
let _e669 = c_7[1u];
let _e671 = c_7[0u];
let _e674 = (*n_1);
let _e676 = (atan2(_e669, (_e671 + 0.00001f)) + (_e674 * 1.3f));
let _e677 = (*n_1);
param_24 = fract((_e677 * 0.1875f));
let _e680 = band_f((&param_24));
phi_6747_ = 0f;
phi_6746_ = 0f;
phi_6745_ = 0i;
loop {
let _e682 = phi_6747_;
let _e684 = phi_6746_;
let _e686 = phi_6745_;
local_3 = _e684;
local_4 = _e682;
if ((_e686 < 6i) && (_e667 < 0.64f)) {
let _e691 = f32((_e686 / 2i));
let _e692 = (9f - _e691);
let _e693 = (6.2831855f / _e692);
let _e695 = (_e676 + (_e691 * 0.4f));
let _e706 = (floor((_e695 / _e693)) + f32((_e686 - (i32(floor((f32(_e686) / f32(2i)))) * 2i))));
let _e708 = (_e695 - (_e706 * _e693));
let _e715 = (*n_1);
param_25 = (((_e706 - (floor((_e706 / _e692)) * _e692)) + (7f * _e691)) + _e715);
let _e717 = hash11_f((&param_25));
let _e728 = ((_e667 * cos(_e708)) / (((0.6f - (0.13f * _e691)) * (0.9f + (0.12f * _e717))) * (0.8f + (0.2f * _e537))));
let _e745 = ((((((_e537 * (0.15f - (0.018f * _e691))) * 1.9f) * sqrt(max(_e728, 0f))) * sqrt(max((1f - ((_e728 * _e728) * _e728)), 0f))) * (1f + (0.5f * _e522))) + 0.0001f);
let _e752 = (((_e667 * sin(_e708)) + ((0.03f * (_e717 - 0.5f)) * _e728)) / _e745);
let _e753 = abs(_e752);
if ((_e753 >= 1f) || (_e728 > 1f)) {
phi_6756_ = _e682;
phi_6755_ = _e684;
continue;
}
let _e757 = (1f - _e753);
let _e761 = smoothstep(0f, 1f, ((_e757 * _e745) / (1.5f * _e542)));
let _e762 = (_e752 * _e752);
let _e765 = sqrt((1.04f - _e762));
let _e767 = (0.05f / _e765);
let _e769 = (1f - _e728);
let _e773 = seBody;
let _e775 = seEdge;
let _e779 = seEdge;
let _e781 = given.uTexture;
let _e798 = given.uHits;
let _e800 = sePart;
let _e804 = (*size_1);
param_26 = (((_e757 - (0.1f * _e800)) * _e745) * _e804);
param_27 = 0.003f;
let _e806 = seLine_f((&param_26), (&param_27));
phi_6756_ = (_e682 + _e761);
phi_6755_ = (_e684 + (_e761 * ((((((0.05f + _e767) + ((0.1f * _e769) * _e769)) * _e773) + (_e767 * (_e775 - 1f))) + ((_e779 * (0.05f + (0.07f * _e781))) * (1f - smoothstep(0.02f, (0.1f + ((_e542 / _e745) * 5f)), abs((fract(((_e752 * 3.5f) + _e717)) - 0.5f)))))) + ((0.28f * _e798) * _e806))));
continue;
} else {
break;
}
continuing {
let _e813 = phi_6756_;
let _e815 = phi_6755_;
phi_6747_ = _e813;
phi_6746_ = _e815;
phi_6745_ = (_e686 + 1i);
}
}
let _e818 = log((_e667 + 0.02f));
let _e833 = seBody;
let _e835 = seEdge;
let _e843 = local_3;
let _e845 = (*at);
let _e846 = seNow;
let _e847 = (_e845 - _e846);
let _e853 = given.uLoop;
let _e858 = (exp(((_e847 * -3f) * (_e847 * 3f))) * (0.5f - (0.5f * cos((6.2831855f * _e853)))));
let _e862 = (*n_1);
param_28 = (fract((_e862 * 0.47f)) * 4f);
let _e866 = kindColour_f((&param_28));
param_29 = _e866;
let _e867 = seTaken_f((&param_29));
let _e869 = seInk[1i];
let _e871 = given.uPad;
let _e877 = seBody;
let _e879 = local_4;
let _e884 = seInk[1i];
let _e889 = given.uEnergy;
let _e892 = (*n_1);
param_30 = (fract((_e892 * 0.47f)) * 3f);
let _e896 = kindColour_f((&param_30));
param_31 = _e896;
let _e897 = seTaken_f((&param_31));
let _e902 = given.uHits;
let _e905 = seInk[4i];
phi_6752_ = ((_e657 * (1f - _e662)) + (((mix(vec3<f32>(1f, 1f, 1f), mix(_e867, _e869, vec3((0.4f * _e871))), vec3<f32>(0.9f, 0.9f, 0.9f)) * ((_e843 + ((1f - smoothstep(0.13f, 0.15f, _e667)) * ((0.18f * _e833) + ((0.5f * _e835) * (1f - smoothstep(0.2f, 0.4f, length((fract(vec2<f32>(((_e676 * 3.3422537f) + (_e818 * 5.58f)), ((_e676 * 2.069014f) - (_e818 * 9f)))) - vec2<f32>(0.5f, 0.5f))))))))) * 0.33f)) + ((((_e884 * (_e871 * (0.02f + (0.09f * _e858)))) + (_e897 * ((0.03f + (0.06f * _e680)) * (0.4f + _e889)))) + (_e905 * ((0.1f * _e858) * _e902))) * (_e879 * _e877))) * (_e662 * (1f - _e547))));
}
let _e913 = phi_6752_;
let _e915 = (*q_2)[0u];
let _e917 = (abs(_e915) < 0.22f);
phi_3618_ = _e917;
if _e917 {
let _e919 = (*q_2)[1u];
phi_3618_ = (_e919 < 0.72f);
}
let _e922 = phi_3618_;
phi_3624_ = _e922;
if _e922 {
let _e924 = (*q_2)[1u];
phi_3624_ = (_e924 > -0.02f);
}
let _e927 = phi_3624_;
phi_3630_ = _e927;
if _e927 {
phi_3630_ = (_e660 < 1f);
}
let _e930 = phi_3630_;
phi_6753_ = _e913;
if _e930 {
let _e931 = (0.5f * _e547);
let _e932 = (1f + _e931);
let _e934 = (*q_2)[1u];
let _e938 = ((_e934 - (0.2f * _e932)) / (0.21f * _e932));
let _e946 = (((0.062f * _e932) * _e932) * sqrt((max((1f - (_e938 * _e938)), 0f) + 0.001f)));
let _e947 = (*q_2)[0u];
let _e948 = (_e947 / _e946);
let _e956 = (1f - smoothstep(0f, 1f, (1f + (((abs(_e948) - 1f) * _e946) / (1.5f * _e542)))));
let _e957 = (*q_2)[1u];
let _e961 = abs((fract((_e957 * 22f)) - 0.5f));
let _e963 = (*q_2)[0u];
let _e970 = seBody;
let _e978 = seEdge;
let _e980 = (2f * _e542);
let _e987 = (*q_2)[0u];
let _e989 = (*q_2)[1u];
c_8 = vec2<f32>(abs(_e987), (_e989 - (0.43f * _e932)));
let _e994 = c_8[0u];
let _e998 = c_8[1u];
let _e999 = c_8[0u];
let _e1009 = (*q_2)[1u];
let _e1013 = (0.042f * (1f + (1.3f * max(_e1009, 0f))));
let _e1014 = (*q_2)[0u];
let _e1018 = clamp(floor(((_e1014 / _e1013) + 0.5f)), -2f, 2f);
let _e1019 = (*n_1);
let _e1024 = (0.1f * fract(((_e1019 * 0.17f) + (_e1018 * 0.618f))));
let _e1025 = (0.34f + _e1024);
let _e1026 = (1f - _e547);
let _e1028 = seEdge;
let _e1030 = (*q_2)[0u];
let _e1031 = (_e1013 * _e1018);
let _e1033 = (*size_1);
param_32 = ((_e1030 - _e1031) * _e1033);
param_33 = 0.0014f;
let _e1035 = seLine_f((&param_32), (&param_33));
let _e1038 = (*q_2)[1u];
let _e1042 = (*q_2)[1u];
let _e1046 = (*q_2)[0u];
let _e1049 = (*q_2)[1u];
let _e1065 = given.uHits;
let _e1071 = seInk[3i];
let _e1073 = given.uPhrase;
phi_6753_ = (_e913 + (mix(vec3<f32>(1f, 1f, 1f), _e1071, vec3((0.6f * _e1073))) * ((1f - max(_e660, 0f)) * (((((_e956 * ((((0.32f * _e970) * sqrt(max((1f - (_e948 * _e948)), 0f))) + 0.1f) + ((0.4f * _e978) * (1f - smoothstep(0.009f, (0.009f + _e980), length(vec2<f32>((abs(_e963) - (0.45f * _e946)), (_e961 * 0.07727273f)))))))) + (0.4f * (1f - smoothstep(0f, _e980, (length(vec2<f32>(((_e994 - 0.035f) * 0.8f), (_e998 - (0.25f * _e999)))) - 0.028f))))) + (((((_e1026 * 0.35f) * _e1028) * _e1035) * (1f - smoothstep(_e1025, (_e1024 + 0.36f), _e1038))) * smoothstep(0f, 0.04f, _e1042))) + ((_e1026 * 0.5f) * (1f - smoothstep(0.75f, (1f + (_e542 * 20f)), length(vec2<f32>(((_e1046 - _e1031) * 62.499996f), (((_e1049 - _e1025) - 0.07f) * 11.764706f))))))) + ((_e931 * _e1065) * _e956)))));
}
let _e1080 = phi_6753_;
return _e1080;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e485 = (*a);
let _e486 = cos(_e485);
let _e487 = (*a);
let _e488 = sin(_e487);
return mat2x2<f32>(vec2<f32>(_e486, -(_e488)), vec2<f32>(_e488, _e486));
}
fn seTube_f(x_1: ptr<function, f32>, t: ptr<function, f32>, e_1: ptr<function, f32>) -> f32 {
let _e487 = (*t);
let _e488 = (*e_1);
let _e491 = min(max(_e487, (1.6f * _e488)), 0.95f);
let _e492 = (*x_1);
let _e493 = (*x_1);
let _e496 = (1f - _e491);
let _e498 = (*x_1);
let _e499 = (*x_1);
let _e507 = (*t);
return ((sqrt(max((1f - (_e492 * _e493)), 0f)) - sqrt(max(((_e496 * _e496) - (_e498 * _e499)), 0f))) * mix(1f, (_e507 / _e491), 0.6f));
}
fn seStem_f(d_1: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
let _e493 = (*d_1);
let _e494 = (*w_1);
let _e495 = (_e493 / _e494);
if (abs(_e495) > 1f) {
return 0f;
}
let _e499 = given.uDrone;
let _e502 = seEdge;
let _e504 = sePx;
let _e505 = (*w_1);
param_34 = _e495;
param_35 = 0.22f;
param_36 = (_e504 / _e505);
let _e507 = seTube_f((&param_34), (&param_35), (&param_36));
let _e509 = seBody;
let _e512 = (*d_1);
let _e513 = (*w_1);
param_37 = (_e512 - (0.3f * _e513));
param_38 = 0.0011f;
let _e516 = seLine_f((&param_37), (&param_38));
let _e519 = (*d_1);
let _e520 = (*w_1);
param_39 = (_e519 + (0.4f * _e520));
param_40 = 0.0011f;
let _e523 = seLine_f((&param_39), (&param_40));
return ((((((0.5f + (0.35f * _e499)) * _e502) * _e507) + (0.1f * _e509)) + (0.14f * _e516)) + (0.1f * _e523));
}
fn seBulb_f(q_3: ptr<function, vec2<f32>>, n_2: ptr<function, f32>) -> f32 {
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var phi_6759_: f32;
var phi_6758_: i32;
var local_7: f32;
var local_8: f32;
phi_6759_ = 0f;
phi_6758_ = 0i;
loop {
let _e492 = phi_6759_;
let _e494 = phi_6758_;
local_7 = _e492;
if (_e494 < 4i) {
let _e496 = f32(_e494);
let _e498 = (0.085f - (0.019f * _e496));
let _e499 = (*q_3);
let _e504 = (*q_3)[1u];
let _e511 = sePx;
param_41 = (length(((_e499 + vec2<f32>(0f, (0.009f * _e496))) * vec2<f32>(1f, (0.85f - (0.9f * _e504))))) / _e498);
param_42 = 0.12f;
param_43 = (_e511 / _e498);
let _e513 = seTube_f((&param_41), (&param_42), (&param_43));
local_8 = (_e492 + (0.6f * _e513));
continue;
} else {
break;
}
continuing {
let _e567 = local_8;
phi_6759_ = _e567;
phi_6758_ = (_e494 + 1i);
}
}
let _e518 = (*q_3)[1u];
let _e523 = (0.03f + (max((-0.05f - _e518), 0f) * 0.8f));
let _e525 = (*q_3)[0u];
let _e526 = (_e525 / _e523);
let _e527 = (_e526 * 3.5f);
let _e528 = (*q_3)[1u];
let _e533 = (*n_2);
param_44 = ((abs((fract((_e527 + (0.35f * sin((((_e528 * 40f) + (floor(_e527) * 2f)) + _e533))))) - 0.5f)) * 0.2857143f) * _e523);
param_45 = 0.0016f;
let _e543 = seLine_f((&param_44), (&param_45));
let _e549 = (*q_3)[1u];
let _e557 = (*q_3)[1u];
let _e563 = local_7;
return (_e563 + ((((0.4f * _e543) * (1f - smoothstep(0.8f, 1f, abs(_e526)))) * smoothstep(0.06f, 0.075f, -(_e549))) * (1f - smoothstep(0.1f, (0.22f + (0.05f * sin((_e526 * 9f)))), -(_e557)))));
}
fn seHere_f(i: ptr<function, i32>) -> f32 {
var phi_6760_: f32;
var phi_6761_: f32;
let _e485 = (*i);
if (_e485 > 7i) {
let _e489 = given.uOwn[4i];
phi_6761_ = max(_e489, 0f);
} else {
let _e491 = (*i);
let _e493 = (*i);
let _e496 = (*i);
if (((_e491 == 1i) || (_e493 == 3i)) || (_e496 == 5i)) {
phi_6760_ = 1f;
} else {
let _e501 = given.uOwn[4i];
phi_6760_ = clamp((1f + _e501), 0f, 1f);
}
let _e505 = phi_6760_;
phi_6761_ = _e505;
}
let _e507 = phi_6761_;
return _e507;
}
fn seBed_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var l: vec4<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var near: vec3<f32>;
var who: vec3<f32>;
var f_1: vec4<f32>;
var param_52: i32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec3<f32>;
var cu: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: f32;
var v: vec2<f32>;
var u: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var f_2: vec4<f32>;
var dir: vec2<f32>;
var q_4: vec2<f32>;
var param_67: i32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var m: vec4<f32>;
var param_73: vec2<f32>;
var param_74: vec3<f32>;
var phi_6778_: vec3<f32>;
var phi_6762_: i32;
var phi_6892_: vec3<f32>;
var phi_6777_: vec3<f32>;
var phi_6771_: f32;
var phi_6763_: i32;
var phi_6829_: f32;
var phi_4316_: bool;
var phi_6765_: f32;
var phi_4413_: bool;
var phi_6766_: f32;
var phi_6887_: f32;
var phi_6835_: f32;
var phi_6779_: vec3<f32>;
var phi_6782_: vec3<f32>;
var phi_6781_: vec3<f32>;
var phi_4764_: bool;
var phi_6895_: vec3<f32>;
var phi_6783_: f32;
var phi_4914_: bool;
var phi_6797_: f32;
var phi_4939_: bool;
var local_9: vec3<f32>;
var phi_6849_: vec3<f32>;
var phi_4994_: bool;
var phi_4995_: bool;
var phi_4996_: bool;
var phi_6803_: f32;
var local_10: f32;
var phi_6820_: f32;
var phi_6819_: f32;
var phi_6869_: vec3<f32>;
var phi_6867_: vec3<f32>;
var phi_6852_: i32;
var phi_5125_: bool;
var phi_6853_: vec2<f32>;
var phi_6854_: vec2<f32>;
var phi_6855_: f32;
var phi_6856_: f32;
var phi_6858_: f32;
var phi_6859_: f32;
var local_11: vec3<f32>;
var phi_6880_: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e526 = (*p_3)[1u];
let _e527 = (_e526 + 0.5f);
let _e530 = given.uOwn[5i];
let _e538 = given.uTime;
let _e541 = (*p_3)[0u];
let _e547 = (*p_3)[0u];
(*p_3)[0u] = (_e547 - ((((0.4f * max(_e530, 0f)) * _e527) * _e527) + (((_e527 * _e527) * 0.012f) * sin(((_e538 * 0.17f) + (_e541 * 2f))))));
phi_6778_ = vec3<f32>(0f, 0f, 0f);
phi_6762_ = 0i;
loop {
let _e550 = phi_6778_;
let _e552 = phi_6762_;
local_12 = _e550;
if (_e552 < 9i) {
let _e555 = seLeaf[_e552];
l = _e555;
let _e556 = (*p_3)[1u];
let _e559 = l[3u];
let _e561 = ((_e556 + 0.56f) / (_e559 + 0.56f));
if ((_e561 <= 0f) || (_e561 >= 1f)) {
phi_6892_ = _e550;
continue;
}
let _e566 = l[0u];
let _e568 = l[1u];
let _e572 = l[2u];
let _e576 = ((_e566 + (_e568 * _e561)) + (((_e572 * _e561) * _e561) * _e561));
let _e577 = (*p_3)[0u];
if (abs((_e577 - _e576)) > 0.1f) {
phi_6892_ = _e550;
continue;
}
let _e584 = fract(((f32(_e552) * 0.618f) + 0.2f));
let _e594 = (((((0.05f + (0.03f * _e584)) * 1.5f) * sqrt((_e561 + 0.02f))) * (1f - (_e561 * _e561))) + 0.0001f);
let _e595 = (*p_3)[0u];
let _e597 = ((_e595 - _e576) / _e594);
let _e598 = abs(_e597);
if (_e598 > 1f) {
phi_6892_ = _e550;
continue;
}
let _e601 = ((1f - _e598) * _e594);
let _e602 = sePx;
let _e621 = seBody;
let _e623 = seBody;
let _e625 = sePx;
let _e627 = sePx;
let _e629 = ((_e597 - ((0.5f - (0.9f * _e584)) + (0.5f * sin(((_e561 * 3f) + (_e584 * 6f)))))) * _e594);
let _e632 = seEdge;
param_46 = _e629;
param_47 = 0.002f;
let _e634 = seLine_f((&param_46), (&param_47));
let _e639 = given.uTexture;
let _e642 = seEdge;
param_48 = ((abs((fract((_e597 * 5f)) - 0.5f)) * _e594) * 0.2f);
param_49 = 0.0014f;
let _e650 = seLine_f((&param_48), (&param_49));
let _e653 = seEdge;
param_50 = (_e601 - 0.003f);
param_51 = 0.003f;
let _e656 = seLine_f((&param_50), (&param_51));
let _e661 = seInk[2i];
phi_6892_ = (_e550 + (mix(vec3<f32>(1f, 1f, 1f), _e661, vec3((0.2f + (0.4f * _e639)))) * ((((((0.14f + (0.05f / sqrt((max((1f - (_e597 * _e597)), 0f) + 0.03f)))) * _e621) + (((0.16f * _e623) * smoothstep(-(_e625), _e627, _e629)) + ((0.2f * _e632) * _e634))) + (((0.05f + (0.05f * _e639)) * _e642) * _e650)) + ((0.16f * _e653) * _e656)) * smoothstep(0f, 1f, (_e601 / (1.5f * _e602))))));
continue;
} else {
break;
}
continuing {
let _e669 = phi_6892_;
phi_6778_ = _e669;
phi_6762_ = (_e552 + 1i);
}
}
let _e673 = given.uOwn[2i];
let _e676 = (0.42f + (0.3f * max(_e673, 0f)));
near = vec3<f32>(1f, 1f, 1f);
who = vec3<f32>(-1f, -1f, -1f);
let _e1294 = local_12;
phi_6777_ = _e1294;
phi_6771_ = 9f;
phi_6763_ = 0i;
phi_6829_ = 0.01f;
loop {
let _e678 = phi_6777_;
let _e680 = phi_6771_;
let _e682 = phi_6763_;
let _e684 = phi_6829_;
local_9 = _e678;
local_16 = _e678;
local_10 = _e680;
local_17 = _e684;
local_18 = _e680;
if (_e682 < 14i) {
let _e686 = (_e682 == 8i);
phi_4316_ = _e686;
if _e686 {
let _e689 = given.uOwn[4i];
phi_4316_ = (_e689 <= 0f);
}
let _e692 = phi_4316_;
if _e692 {
break;
}
let _e694 = seFlower[_e682];
f_1 = _e694;
let _e695 = f32(_e682);
param_52 = _e682;
let _e696 = seHere_f((&param_52));
let _e698 = f_1[1u];
let _e699 = (_e698 + 0.5f);
let _e700 = (*p_3)[1u];
let _e702 = ((_e700 + 0.5f) / _e699);
let _e703 = max(_e702, 0f);
let _e705 = f_1[2u];
let _e707 = f_1[0u];
let _e708 = f_1[2u];
let _e712 = (_e705 + (((_e707 - _e708) * _e703) * _e703));
let _e718 = given.uOwn[6i];
let _e720 = max(-(_e718), 0f);
let _e726 = (((select(0.012f, 0.0095f, (_e682 < 8i)) * _e696) * (1f - ((0.8f * _e720) * clamp(_e702, 0f, 1f)))) + 0.0001f);
let _e727 = f_1[0u];
let _e728 = f_1[2u];
let _e732 = ((((_e727 - _e728) * 2f) * _e703) / _e699);
if (_e718 > 0f) {
let _e737 = f_1[3u];
phi_6765_ = (1f + (((0.45f * max(_e718, 0f)) * _e737) / _e699));
} else {
phi_6765_ = 1f;
}
let _e742 = phi_6765_;
let _e743 = (_e702 < _e742);
phi_4413_ = _e743;
if _e743 {
let _e744 = (*p_3)[1u];
phi_4413_ = (_e744 > -0.64f);
}
let _e747 = phi_4413_;
if (_e747 && (_e696 > 0.02f)) {
let _e750 = (*p_3)[0u];
phi_6766_ = ((_e750 - _e712) / (_e726 * sqrt((1f + (_e732 * _e732)))));
} else {
phi_6766_ = 9f;
}
let _e758 = phi_6766_;
phi_6887_ = _e680;
phi_6835_ = _e684;
if (abs(_e758) < abs(_e680)) {
phi_6887_ = _e758;
phi_6835_ = _e726;
}
let _e763 = phi_6887_;
let _e765 = phi_6835_;
let _e767 = (_e696 > 0f);
local_14 = _e763;
local_15 = _e765;
phi_6781_ = _e678;
if ((_e718 < 0f) && _e767) {
let _e769 = f_1[1u];
let _e771 = f_1[3u];
let _e773 = (_e769 + (_e771 * 0.62f));
let _e774 = (*p_3)[1u];
let _e777 = ((_e774 + 0.42f) / (_e773 + 0.42f));
let _e778 = f_1[2u];
let _e779 = f_1[0u];
let _e780 = f_1[2u];
let _e785 = (*p_3)[0u];
let _e786 = (_e785 - (_e778 + (((_e779 - _e780) * _e703) * _e703)));
let _e787 = abs(_e786);
let _e788 = f_1[3u];
let _e797 = ((((_e788 * 0.8571428f) * pow(max((1f - _e777), 0.0001f), 0.8f)) * smoothstep(0f, 0.25f, _e777)) + 0.0001f);
let _e798 = (_e787 / _e797);
param_53 = _e695;
let _e799 = hash11_f((&param_53));
let _e801 = (0.046f + (0.014f * _e799));
phi_6779_ = _e678;
if (((_e777 > 0f) && (_e777 < 1f)) && (_e798 < 1f)) {
let _e807 = (*p_3)[1u];
let _e825 = abs((fract(((((_e807 - ((0.55f + (0.1f * sin(((_e538 * 0.13f) + _e695)))) * _e787)) + (((0.8f * _e787) * _e787) / _e797)) / _e801) + (0.5f * step(0f, _e786)))) - 0.5f));
let _e834 = ((0.44f * sqrt((1f - _e798))) * (0.8f + (0.2f * abs(sin((_e787 * 170f))))));
let _e835 = sePx;
let _e837 = ((_e835 / _e801) * 1.3f);
param_54 = fract((_e695 * 0.1875f));
let _e844 = band_f((&param_54));
let _e851 = seBody;
let _e853 = seEdge;
let _e861 = given.uHits;
param_55 = (fract((_e695 * 0.47f)) * 3f);
let _e871 = kindColour_f((&param_55));
param_56 = _e871;
let _e872 = seTaken_f((&param_56));
let _e874 = given.uPad;
phi_6779_ = (_e678 + (mix(vec3<f32>(1f, 1f, 1f), _e872, vec3((0.3f + (0.4f * _e874)))) * (((_e720 * _e696) * (1f - smoothstep((_e834 - _e837), (_e834 + _e837), _e825))) * (((((0.3f + (0.25f * _e844)) + (0.1f * _e825)) * _e851) + ((0.3f * _e853) * (1f - smoothstep(0f, (0.05f + _e837), _e825)))) + ((0.22f * _e861) * smoothstep((_e834 - 0.12f), _e834, _e825))))));
}
let _e882 = phi_6779_;
let _e883 = (*p_3);
let _e884 = f_1[2u];
let _e885 = f_1[0u];
let _e886 = f_1[2u];
let _e893 = f_1[0u];
let _e894 = f_1[2u];
cu = (_e883 - vec2<f32>(((_e884 + ((_e885 - _e886) * pow(((_e773 + 0.5f) / _e699), 2f))) + (0.03f * sign(((_e893 - _e894) + 0.01f)))), _e773));
let _e902 = f_1[0u];
let _e903 = f_1[2u];
let _e908 = cu[0u];
cu[0u] = (_e908 * sign(((_e902 - _e903) + 0.01f)));
let _e910 = cu;
let _e911 = length(_e910);
let _e917 = cu[1u];
let _e919 = cu[0u];
let _e925 = ((log((max(_e911, 0.0001f) * 50f)) * 1.4285715f) - fract((atan2(-(_e917), (-0.00001f - _e919)) * 0.15915494f)));
let _e928 = ((fract(_e925) * 2f) - 1f);
phi_6782_ = _e882;
if ((_e925 < 0f) && (_e911 > 0.002f)) {
let _e935 = sePx;
param_57 = clamp((_e928 * 1.25f), -1f, 1f);
param_58 = 0.25f;
param_59 = (_e935 / (_e911 * 0.3f));
let _e938 = seTube_f((&param_57), (&param_58), (&param_59));
let _e940 = seEdge;
let _e942 = seBody;
let _e950 = seInk[3i];
let _e952 = given.uPhrase;
phi_6782_ = (_e882 + (mix(vec3<f32>(1f, 1f, 1f), _e950, vec3((0.3f + (0.5f * _e952)))) * ((_e720 * _e696) * (((0.5f * _e938) * _e940) + ((0.3f * _e942) * step(abs(_e928), 0.8f))))));
}
let _e960 = phi_6782_;
phi_6781_ = _e960;
}
let _e962 = phi_6781_;
let _e963 = (*p_3)[1u];
let _e964 = (_e963 < -0.55f);
phi_4764_ = _e964;
if _e964 {
let _e965 = (*p_3)[0u];
phi_4764_ = (abs((_e965 - _e712)) < 0.2f);
}
let _e970 = phi_4764_;
phi_6895_ = _e962;
if _e970 {
let _e971 = (*p_3);
param_60 = (_e971 - vec2<f32>(_e712, -0.68f));
param_61 = _e695;
let _e974 = seBulb_f((&param_60), (&param_61));
phi_6895_ = (_e962 + vec3((_e696 * _e974)));
}
let _e979 = phi_6895_;
let _e980 = (*p_3);
let _e984 = f_1[3u];
let _e986 = f_1[0u];
let _e987 = f_1[2u];
let _e993 = ((_e980 - _e694.xy) - (normalize(vec2<f32>(((_e986 - _e987) * 2f), _e699)) * (0.52f * _e984)));
local_13 = _e979;
if _e767 {
let _e995 = f_1[3u];
let _e997 = f_1[3u];
phi_6783_ = (dot(_e993, _e993) / ((_e676 * _e995) * _e997));
} else {
phi_6783_ = 9f;
}
let _e1001 = phi_6783_;
let _e1003 = near[0u];
if (_e1001 < _e1003) {
let _e1005 = near;
near = vec3<f32>(_e1001, _e1005.x, _e1005.y);
let _e1010 = who;
who = vec3<f32>(_e695, _e1010.x, _e1010.y);
} else {
let _e1016 = near[1u];
if (_e1001 < _e1016) {
let _e1018 = near[1u];
near[1u] = _e1001;
near[2u] = _e1018;
let _e1022 = who[1u];
who[1u] = _e695;
who[2u] = _e1022;
} else {
let _e1026 = near[2u];
if (_e1001 < _e1026) {
near[2u] = _e1001;
who[2u] = _e695;
}
}
}
continue;
} else {
break;
}
continuing {
let _e1296 = local_13;
phi_6777_ = _e1296;
let _e1299 = local_14;
phi_6771_ = _e1299;
phi_6763_ = (_e682 + 1i);
let _e1303 = local_15;
phi_6829_ = _e1303;
}
}
let _e1032 = given.uOwn[6i];
if (_e1032 < 0f) {
let _e1037 = (*p_3)[0u];
(*p_3)[0u] = (_e1037 - (1.2f * max(-(_e1032), 0f)));
}
let _e1039 = (*p_3)[1u];
let _e1041 = ((_e1039 + 0.6f) * 1.3157895f);
let _e1042 = (*p_3)[1u];
let _e1046 = (1f - _e1041);
let _e1049 = ((0.525f + (0.2f * (_e1042 - 0.16f))) + ((0.07f * _e1046) * _e1046));
let _e1050 = (_e1041 < 1f);
phi_4914_ = _e1050;
if _e1050 {
let _e1051 = (*p_3)[1u];
phi_4914_ = (_e1051 > -0.64f);
}
let _e1054 = phi_4914_;
if _e1054 {
let _e1055 = (*p_3)[0u];
let _e1056 = (_e1055 - _e1049);
phi_6797_ = (_e1056 * 107.065216f);
} else {
phi_6797_ = 9f;
}
let _e1060 = phi_6797_;
let _e1061 = (*p_3)[1u];
let _e1062 = (_e1061 < -0.55f);
phi_4939_ = _e1062;
if _e1062 {
let _e1063 = (*p_3)[0u];
phi_4939_ = (abs((_e1063 - _e1049)) < 0.2f);
}
let _e1068 = phi_4939_;
let _e1322 = local_16;
phi_6849_ = _e1322;
if _e1068 {
let _e1069 = (*p_3);
param_62 = (_e1069 - vec2<f32>(_e1049, -0.68f));
param_63 = 20f;
let _e1072 = seBulb_f((&param_62), (&param_63));
let _e1075 = local_9;
phi_6849_ = (_e1075 + vec3(_e1072));
}
let _e1078 = phi_6849_;
let _e1079 = (*p_3);
v = (_e1079 - vec2<f32>(0.63f, 0.16f));
let _e1082 = v[0u];
let _e1084 = v[1u];
let _e1087 = v[1u];
let _e1088 = vec2<f32>((_e1082 - (0.2f * _e1084)), _e1087);
u = _e1088;
let _e1090 = u[0u];
let _e1092 = (abs(_e1090) < 0.13f);
phi_4996_ = _e1092;
if _e1092 {
let _e1094 = u[1u];
let _e1095 = (_e1094 > 0f);
phi_4995_ = _e1095;
if !(_e1095) {
let _e1097 = u[1u];
let _e1098 = u[0u];
let _e1100 = (_e1097 > (-0.6f * _e1098));
phi_4994_ = _e1100;
if _e1100 {
let _e1101 = u[0u];
phi_4994_ = (_e1101 > 0f);
}
let _e1104 = phi_4994_;
phi_4995_ = _e1104;
}
let _e1106 = phi_4995_;
phi_4996_ = _e1106;
}
let _e1108 = phi_4996_;
phi_6803_ = _e1060;
if _e1108 {
let _e1110 = length((_e1088 * vec2<f32>(9.523809f, 5.263158f)));
phi_6803_ = ((((_e1110 + -0.9999f) * (_e1110 + 0.0001f)) / length(((_e1088 * vec2<f32>(90.70295f, 27.70083f)) + vec2<f32>(0.0001f, 0.0001f)))) * 113.63637f);
}
let _e1120 = phi_6803_;
let _e1123 = local_10;
let _e1330 = local_17;
phi_6820_ = _e1330;
let _e1333 = local_18;
phi_6819_ = _e1333;
if (abs(_e1120) < abs(_e1123)) {
phi_6820_ = 0.0092f;
phi_6819_ = _e1120;
}
let _e1127 = phi_6820_;
let _e1129 = phi_6819_;
phi_6869_ = _e1078;
if (abs(_e1129) < 1f) {
param_64 = (_e1129 * _e1127);
param_65 = _e1127;
let _e1133 = seStem_f((&param_64), (&param_65));
phi_6869_ = (_e1078 + vec3(_e1133));
}
let _e1137 = phi_6869_;
let _e1139 = given.uPhrase;
param_66 = ((0.3f * _e1139) + (0.03f * sin((_e538 * 0.23f))));
let _e1145 = rot_f((&param_66));
let _e1146 = v;
let _e1148 = (_e1145 * (_e1146 - vec2<f32>(0.09233446f, -0.047006752f)));
v = _e1148;
let _e1149 = (_e1148 - vec2<f32>(-0.030021077f, -0.14696509f));
let _e1152 = (dot(_e1149, _e1149) / (_e676 * 0.085f));
let _e1154 = near[0u];
if (_e1152 < _e1154) {
let _e1156 = who;
who = vec3<f32>(14f, _e1156.x, _e1156.y);
} else {
let _e1162 = near[1u];
if (_e1152 < _e1162) {
let _e1165 = who[1u];
who[1u] = 14f;
who[2u] = _e1165;
} else {
let _e1169 = near[2u];
if (_e1152 < _e1169) {
who[2u] = 14f;
}
}
}
phi_6867_ = _e1137;
phi_6852_ = 0i;
loop {
let _e1173 = phi_6867_;
let _e1175 = phi_6852_;
local_11 = _e1173;
local_20 = _e1173;
if (_e1175 < 3i) {
let _e1178 = who[0u];
let _e1179 = (_e1178 < -0.5f);
phi_5125_ = _e1179;
if !(_e1179) {
phi_5125_ = (_e1032 <= -1f);
}
let _e1183 = phi_5125_;
if _e1183 {
break;
}
let _e1184 = who[0u];
let _e1186 = i32((_e1184 + 0.5f));
let _e1189 = seFlower[min(_e1186, 13i)];
f_2 = _e1189;
let _e1190 = (_e1186 == 14i);
if _e1190 {
phi_6853_ = vec2<f32>(-0.2001405f, -0.9797672f);
} else {
let _e1192 = f_2[0u];
let _e1194 = f_2[2u];
let _e1198 = f_2[1u];
phi_6853_ = normalize(vec2<f32>(((_e1192 - _e1194) * 2f), (_e1198 + 0.5f)));
}
let _e1203 = phi_6853_;
dir = _e1203;
if _e1190 {
let _e1204 = v;
phi_6854_ = _e1204;
} else {
let _e1205 = (*p_3);
phi_6854_ = (_e1205 - _e1189.xy);
}
let _e1209 = phi_6854_;
q_4 = _e1209;
if _e1190 {
phi_6855_ = 0.29f;
} else {
let _e1211 = f_2[3u];
phi_6855_ = _e1211;
}
let _e1213 = phi_6855_;
if _e1190 {
phi_6856_ = 1f;
} else {
param_67 = _e1186;
let _e1214 = seHere_f((&param_67));
phi_6856_ = _e1214;
}
let _e1216 = phi_6856_;
let _e1222 = q_4[0u];
let _e1224 = dir[1u];
let _e1227 = q_4[1u];
let _e1229 = dir[0u];
if _e1190 {
phi_6858_ = 30f;
} else {
let _e1236 = who[0u];
phi_6858_ = _e1236;
}
let _e1238 = phi_6858_;
if _e1190 {
phi_6859_ = 0.85f;
} else {
let _e1240 = f_2[0u];
phi_6859_ = ((_e1240 * 0.5555556f) + 0.5f);
}
let _e1244 = phi_6859_;
param_68 = (vec2<f32>(((_e1222 * _e1224) - (_e1227 * _e1229)), dot(_e1209, _e1203)) / vec2(_e1213));
param_69 = _e1213;
param_70 = _e1238;
param_71 = _e1244;
param_72 = select(0f, 0.003f, ((_e1186 > 7i) && !(_e1190)));
let _e1249 = seHead_f((&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
let _e1252 = who;
who = vec3<f32>(_e1252.y, _e1252.z, -1f);
local_19 = (_e1173 + (_e1249 * ((1f - max(-(_e1032), 0f)) * _e1216)));
continue;
} else {
break;
}
continuing {
let _e1337 = local_19;
phi_6867_ = _e1337;
phi_6852_ = (_e1175 + 1i);
}
}
let _e1258 = (*p_3)[0u];
let _e1262 = (*p_3)[1u];
param_73 = vec2<f32>(clamp(((_e1258 * 0.5555556f) + 0.5f), 0f, 1f), clamp((0.55f - (1.1f * _e1262)), 0f, 1f));
let _e1267 = piece_f((&param_73));
m = _e1267;
let _e1269 = m[3u];
let _e1349 = local_20;
phi_6880_ = _e1349;
if (_e1269 > 0.003f) {
param_74 = (_e1267.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e1273 = seTaken_f((&param_74));
let _e1274 = m[3u];
let _e1280 = m[3u];
let _e1285 = local_11;
phi_6880_ = (_e1285 * (mix(vec3<f32>(1f, 1f, 1f), _e1273, vec3((0.55f * clamp((_e1274 * 1.3f), 0f, 1f)))) * (1f + (0.5f * _e1280))));
}
let _e1288 = phi_6880_;
return _e1288;
}
fn seSpire_f(q_5: ptr<function, vec2<f32>>, len: ptr<function, f32>, slope: ptr<function, f32>, lg: ptr<function, f32>, turn_1: ptr<function, f32>, whelk: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var phi_670_: bool;
var phi_685_: bool;
let _e498 = (*q_5)[0u];
let _e499 = (_e498 < 0.002f);
phi_670_ = _e499;
if !(_e499) {
let _e501 = (*len);
phi_670_ = (_e498 > (_e501 * 1.06f));
}
let _e505 = phi_670_;
phi_685_ = _e505;
if !(_e505) {
let _e508 = (*q_5)[1u];
let _e510 = (*slope);
phi_685_ = (abs(_e508) > (((1.1f * _e510) * _e498) + 0.004f));
}
let _e516 = phi_685_;
if _e516 {
return 0f;
}
let _e517 = (*len);
let _e518 = (_e498 / _e517);
let _e519 = sePx;
let _e520 = (*soft);
let _e521 = (_e519 + _e520);
let _e522 = (*slope);
let _e527 = (*whelk);
let _e530 = (*whelk);
let _e537 = ((((_e522 * _e498) * mix(1f, (1.02f - (0.9f * smoothstep(0.5f, 0.98f, _e518))), _e527)) * (1f - ((0.7f * (1f - _e530)) * smoothstep(0.8f, 1.02f, _e518)))) + 0.0015f);
let _e539 = (*lg);
let _e541 = (*turn_1);
let _e542 = ((log(_e518) / _e539) + _e541);
let _e544 = (*q_5)[1u];
let _e552 = (*whelk);
let _e554 = (_e552 * smoothstep(0.55f, 0.75f, _e518));
let _e560 = (_e537 * (0.9f + (0.1f * sqrt((mix(abs(sin((3.1415927f * (_e542 + (0.25f * clamp((_e544 / _e537), -1f, 1f)))))), 1f, _e554) + 0.001f)))));
let _e561 = (*q_5)[1u];
let _e562 = (_e561 / _e560);
let _e563 = abs(_e562);
let _e564 = (1f - _e563);
let _e569 = (*len);
let _e571 = (*len);
let _e576 = (_e562 * _e562);
let _e583 = sqrt(((max((1f - _e576), 0f) + 0.012f) + ((_e521 / _e560) * 0.3f)));
let _e586 = seBody;
let _e588 = seBody;
let _e595 = (asin(clamp(_e562, -1f, 1f)) * 0.15915494f);
let _e596 = (*lg);
let _e597 = (_e498 * _e596);
let _e608 = (*soft);
param_75 = (abs((fract(((_e542 + _e595) + 0.5f)) - 0.5f)) * _e597);
param_76 = (0.0018f + _e608);
let _e610 = seLine_f((&param_75), (&param_76));
let _e612 = (1f - _e554);
let _e616 = (*soft);
param_77 = (abs((fract((_e542 - _e595)) - 0.5f)) * _e597);
param_78 = (0.0018f + _e616);
let _e618 = seLine_f((&param_77), (&param_78));
let _e633 = max(((0.25f * _e564) + 0.03f), 0.001f);
let _e637 = ((1f - (abs(((fract(((_e542 + select(0.75f, 0.25f, (_e562 > 0f))) + 0.5f)) - 0.5f) + ((0.16f * _e563) * _e564))) / _e633)) * _e612);
let _e638 = seBody;
let _e657 = (0.1f + (0.03f * sin((_e542 * 6.2831855f))));
let _e660 = (1f - (_e576 / (_e657 * _e657)));
let _e669 = (_e518 - 0.7f);
let _e670 = (*q_5)[1u];
let _e671 = (*len);
let _e678 = length((vec2<f32>(_e669, (((_e670 / _e671) + 0.06f) - (0.1f * _e669))) * vec2<f32>(4.7619047f, 15.384616f)));
let _e679 = (*whelk);
let _e682 = (*len);
let _e684 = (*soft);
param_79 = (((_e678 - 1f) * 0.07f) * _e682);
param_80 = (0.0025f + _e684);
let _e686 = seLine_f((&param_79), (&param_80));
return ((max(((((((((0.075f / _e583) + 0.04f) * _e586) + ((0.04f * (1f - _e588)) / _e583)) + (((0.3f * _e610) * _e612) + ((0.2f * _e612) * _e618))) + ((((0.34f * _e638) * smoothstep(0f, (0.1f + (_e521 / ((_e597 * _e633) + 0.0001f))), _e637)) * (0.45f + (0.55f * clamp((1f - _e637), 0f, 1f)))) * smoothstep(0f, 0.1f, _e563))) + ((0.42f * sqrt(max(_e660, 0f))) * (1f - (0.45f * smoothstep(0.35f, 0.7f, _e660))))) + (_e679 * ((0.5f * _e686) - (0.1f * (1f - smoothstep(0.8f, 1f, _e678)))))), 0f) * (smoothstep(0f, 1f, (((_e564 * _e560) / _e521) + 0.2f)) * (1f - smoothstep((_e569 - _e521), (_e571 + _e521), _e498)))) * smoothstep(0f, 0.05f, _e518));
}
fn seFill_f(c_9: ptr<function, f32>, now: ptr<function, f32>, ends: ptr<function, f32>) -> vec2<f32> {
var param_81: f32;
var param_82: f32;
let _e489 = (*c_9);
param_81 = ((_e489 * 1.37f) + 5f);
let _e492 = hash11_f((&param_81));
let _e493 = (*c_9);
let _e494 = (*now);
let _e495 = (_e493 - _e494);
let _e496 = (*ends);
let _e504 = (*c_9);
let _e507 = fract(((_e504 * 0.0625f) + 64f));
param_82 = (_e507 * 1.0666667f);
let _e510 = band_f((&param_82));
return vec2<f32>(((_e496 * exp(((-(_e495) * _e495) * 0.09f))) + (0.3f * _e492)), (_e510 * (0.1f + ((1.2f * _e492) * _e492))));
}
fn seBreak_f(x_2: ptr<function, f32>) -> f32 {
var param_83: f32;
var param_84: f32;
let _e487 = (*x_2);
let _e488 = floor(_e487);
param_83 = (_e488 + 3.1f);
let _e490 = hash11_f((&param_83));
param_84 = (_e488 + 4.1f);
let _e492 = hash11_f((&param_84));
let _e493 = (*x_2);
return (mix(_e490, _e492, (_e493 - _e488)) - 0.5f);
}
fn seChip_f(p_4: ptr<function, vec2<f32>>, turn_2: ptr<function, f32>) -> f32 {
var param_85: f32;
var param_86: f32;
var param_87: f32;
var phi_6665_: f32;
var phi_6664_: i32;
var local_21: f32;
var local_22: f32;
phi_6665_ = -1f;
phi_6664_ = 0i;
loop {
let _e490 = phi_6665_;
let _e492 = phi_6664_;
local_21 = _e490;
if (_e492 < 4i) {
let _e494 = (*turn_2);
let _e495 = f32(_e492);
let _e498 = (*turn_2);
param_85 = (_e498 + _e495);
let _e500 = hash11_f((&param_85));
let _e502 = ((_e494 + (_e495 * 1.6f)) + (0.9f * _e500));
let _e503 = (*p_4);
let _e509 = (*turn_2);
param_86 = ((_e509 * 3f) + _e495);
let _e512 = hash11_f((&param_86));
local_22 = max(_e490, ((dot(_e503, vec2<f32>(cos(_e502), sin(_e502))) - 0.03f) - (0.03f * _e512)));
continue;
} else {
break;
}
continuing {
let _e526 = local_22;
phi_6665_ = _e526;
phi_6664_ = (_e492 + 1i);
}
}
let _e517 = (*p_4);
param_87 = dot(_e517, vec2<f32>(110f, 70f));
let _e519 = seBreak_f((&param_87));
let _e522 = local_21;
return (_e522 + (0.008f * _e519));
}
fn seCoilAt_f(p_5: ptr<function, vec2<f32>>, nse: ptr<function, f32>) -> vec2<f32> {
var q_6: vec2<f32>;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var phi_6666_: f32;
let _e490 = (*p_5);
let _e491 = (_e490 - vec2<f32>(0.45f, 0.03f));
q_6 = _e491;
param_88 = ((_e491 * 9f) + vec2<f32>(3f, 3f));
let _e494 = noise_f((&param_88));
(*nse) = _e494;
param_89 = 0.35f;
let _e495 = rot_f((&param_89));
let _e496 = q_6;
q_6 = (_e495 * _e496);
let _e499 = q_6[1u];
q_6[1u] = (_e499 * 1.07f);
let _e503 = given.uOwn[5i];
let _e507 = (vec2<f32>(0.1f, -0.24f) * (1f - (1.35f * min(_e503, 0f))));
let _e508 = q_6;
let _e509 = dot(_e508, _e507);
let _e511 = (1f - dot(_e507, _e507));
let _e518 = ((sqrt(((_e509 * _e509) + (_e511 * dot(_e508, _e508)))) - _e509) / _e511);
q_6 = (_e508 - (_e507 * _e518));
let _e521 = (*nse);
param_90 = 5.9f;
let _e527 = rot_f((&param_90));
let _e528 = q_6;
q_6 = (_e527 * _e528);
let _e531 = q_6[0u];
let _e533 = q_6[1u];
if ((abs(_e531) + abs(_e533)) < 0.00001f) {
phi_6666_ = 0f;
} else {
let _e537 = q_6[1u];
let _e538 = q_6[0u];
phi_6666_ = fract((atan2(_e537, _e538) * 0.15915494f));
}
let _e543 = phi_6666_;
return vec2<f32>(max((_e518 * (1f + (0.06f * (_e521 - 0.5f)))), 0.0001f), _e543);
}
fn seLw_f() -> f32 {
let _e486 = given.uOwn[2i];
return (0.8f * exp2((_e486 * 0.75f)));
}
fn seLip_f() -> f32 {
let _e484 = seLw_f();
return (0.79f * exp((0.5f * _e484)));
}
fn seShells_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var all_: vec2<f32>;
var rt: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var am: vec2<f32>;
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
var m_1: vec4<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: vec3<f32>;
var q_7: vec2<f32>;
var q1_: vec2<f32>;
var param_127: f32;
var q2_: vec2<f32>;
var param_128: f32;
var param_129: vec2<f32>;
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
var param_140: vec2<f32>;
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
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var m_2: vec4<f32>;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: f32;
var c_10: vec2<f32>;
var q_8: vec2<f32>;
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
var m_3: vec4<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var phi_6673_: vec3<f32>;
var phi_6667_: i32;
var phi_6675_: f32;
var phi_6669_: f32;
var phi_6668_: i32;
var phi_6676_: f32;
var local_23: f32;
var local_24: f32;
var phi_6734_: vec3<f32>;
var local_25: vec3<f32>;
var phi_1980_: bool;
var phi_1987_: bool;
var phi_1998_: bool;
var phi_2005_: bool;
var phi_6685_: vec2<f32>;
var phi_6689_: f32;
var phi_6692_: f32;
var phi_6694_: f32;
var phi_6695_: f32;
var phi_6696_: vec3<f32>;
var phi_6714_: vec3<f32>;
var phi_6708_: i32;
var phi_6713_: vec3<f32>;
var phi_6715_: vec3<f32>;
var phi_6709_: f32;
var phi_6712_: vec3<f32>;
var phi_6716_: vec3<f32>;
var phi_6710_: i32;
var phi_6717_: f32;
var phi_6719_: vec2<f32>;
var phi_6720_: f32;
var phi_6736_: vec3<f32>;
var phi_6711_: vec3<f32>;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
let _e582 = (*p_6);
all_ = _e582;
let _e585 = given.uOwn[6i];
let _e586 = (_e585 != 0f);
if _e586 {
let _e589 = (*p_6);
(*p_6) = (_e589 + (vec2<f32>(-1.75f, 0.35f) * abs(_e585)));
}
let _e591 = seLw_f();
let _e592 = seLip_f();
let _e593 = (*p_6);
param_91 = _e593;
let _e594 = seCoilAt_f((&param_91), (&param_92));
let _e595 = param_92;
rt = _e594;
let _e597 = rt[0u];
let _e599 = rt[1u];
let _e607 = given.uLoop;
let _e611 = (0.5f - (0.5f * cos((6.2831855f * _e607))));
let _e614 = (-15f * (3.2f - (3f * _e607)));
let _e617 = given.uOwn[5i];
let _e618 = max(_e617, 0f);
phi_6673_ = vec3<f32>(0f, 0f, 0f);
phi_6667_ = 0i;
loop {
let _e620 = phi_6673_;
let _e622 = phi_6667_;
local_25 = _e620;
if (_e622 < 2i) {
let _e627 = ((ceil(((log((_e597 / _e592)) / _e591) - _e599)) + f32(_e622)) + _e599);
if (_e627 > 0f) {
phi_6734_ = _e620;
continue;
}
let _e631 = (_e592 * exp((_e591 * _e627)));
let _e634 = ((0.5f * _e631) * (1f - exp((-1.07f * _e591))));
let _e637 = (((_e597 - _e631) + _e634) / _e634);
if ((_e637 < -1f) || (_e634 < 0.00001f)) {
break;
}
let _e641 = sePx;
let _e642 = (_e641 / _e634);
let _e643 = (_e637 * _e637);
param_93 = (_e637 * 2.1f);
let _e645 = seBreak_f((&param_93));
param_94 = ((_e637 * 7f) + 20f);
let _e650 = seBreak_f((&param_94));
let _e658 = (((-((((0.06f + (0.05f * _e645)) + (0.022f * _e650)) + (0.6f * _e618))) - _e627) * 6.2831855f) * _e597);
let _e659 = sePx;
let _e661 = sePx;
let _e662 = smoothstep(-(_e659), _e661, _e658);
if (_e662 <= 0f) {
phi_6734_ = _e620;
continue;
}
let _e664 = sePx;
let _e666 = smoothstep(0.5f, 4f, (_e634 / _e664));
let _e670 = given.uDrone;
let _e674 = given.uLow;
let _e677 = ((0.04f + (0.02f * _e595)) * ((1f + (0.7f * _e670)) + (0.25f * _e674)));
param_95 = _e637;
param_96 = _e677;
param_97 = _e642;
let _e678 = seTube_f((&param_95), (&param_96), (&param_97));
let _e679 = (*p_6);
param_98 = (_e679 - vec2<f32>(-0.205f, -0.13f));
param_99 = 1f;
let _e681 = seChip_f((&param_98), (&param_99));
let _e682 = (*p_6);
param_100 = ((_e682 - vec2<f32>(0f, 0.345f)) * 0.8f);
param_101 = 4f;
let _e685 = seChip_f((&param_100), (&param_101));
let _e687 = (0.5f * _e618);
let _e688 = (*p_6);
param_102 = ((_e688 * 4f) + vec2<f32>(1f, 1f));
let _e691 = noise_f((&param_102));
let _e695 = (min(_e681, _e685) - (_e687 * max((_e691 - 0.45f), 0f)));
let _e696 = sePx;
let _e698 = sePx;
let _e700 = (_e662 * smoothstep(-(_e696), _e698, _e695));
let _e705 = (1f + (0.9f * exp2((_e631 * -5f))));
let _e707 = seBody;
let _e714 = given.uHits;
let _e716 = sePart;
param_103 = (_e637 + ((0.022f * _e716) / _e634));
param_104 = _e677;
param_105 = _e642;
let _e720 = seTube_f((&param_103), (&param_104), (&param_105));
let _e723 = seEdge;
param_106 = (_e695 - 0.006f);
param_107 = 0.004f;
let _e727 = seLine_f((&param_106), (&param_107));
param_108 = (_e658 - 0.003f);
param_109 = 0.0025f;
let _e731 = seLine_f((&param_108), (&param_109));
let _e753 = (1f - _e643);
let _e756 = seBody;
let _e757 = (sqrt(max(_e753, 0f)) * _e756);
let _e759 = given.uTexture;
let _e766 = sePx;
let _e776 = seBody;
param_110 = vec2<f32>((_e627 * 5f), 2f);
let _e787 = noise_f((&param_110));
let _e789 = ((((_e627 * 15f) + (0.62f * _e753)) - (0.25f * _e637)) + (0.35f * _e787));
let _e790 = floor(_e789);
let _e791 = (_e790 - 1f);
let _e796 = smoothstep(0.1f, 0.13f, ((-(_e627) - (0.02f * _e637)) - _e687));
param_111 = _e791;
param_112 = _e614;
param_113 = _e611;
let _e798 = seFill_f((&param_111), (&param_112), (&param_113));
am = _e798;
phi_6675_ = _e791;
phi_6669_ = 0f;
phi_6668_ = 0i;
loop {
let _e800 = phi_6675_;
let _e802 = phi_6669_;
let _e804 = phi_6668_;
local_23 = _e802;
local_24 = _e800;
if (_e804 < 2i) {
let _e807 = (_e790 + f32(_e804));
param_114 = ((_e807 * 0.731f) + 2f);
let _e810 = hash11_f((&param_114));
param_115 = ((_e807 * 1.913f) + 9f);
let _e813 = hash11_f((&param_115));
let _e815 = (_e810 - 0.5f);
let _e822 = ((((_e789 - _e807) - (0.55f * _e815)) - ((0.22f * (_e813 - 0.5f)) * _e637)) * (_e597 * 0.41887906f));
if (_e813 > 0.8f) {
phi_6676_ = smoothstep(-0.2f, 0f, (_e637 + (0.6f * _e815)));
} else {
phi_6676_ = 1f;
}
let _e828 = phi_6676_;
let _e829 = seEdge;
param_116 = _e822;
param_117 = (0.0022f + (0.009f * _e634));
let _e833 = seLine_f((&param_116), (&param_117));
let _e835 = seBody;
let _e841 = sePx;
let _e851 = am;
param_118 = _e807;
param_119 = _e614;
param_120 = _e611;
let _e852 = seFill_f((&param_118), (&param_119), (&param_120));
let _e853 = sePx;
let _e855 = sePx;
am = mix(_e851, _e852, vec2(smoothstep(-(_e853), _e855, _e822)));
local_26 = (_e800 + step(0f, _e822));
local_27 = (_e802 + (_e828 * (((0.75f * _e829) * _e833) + (((0.24f * _e835) * exp((-(max(-(_e822), 0f)) / ((_e597 * 0.041887905f) + _e841)))) * step(_e822, 0f)))));
continue;
} else {
break;
}
continuing {
let _e1533 = local_26;
phi_6675_ = _e1533;
let _e1536 = local_27;
phi_6669_ = _e1536;
phi_6668_ = (_e804 + 1i);
}
}
let _e863 = local_23;
param_121 = ((abs(((_e637 - 0.1f) - (0.04f * sin((_e789 * 6.2831855f))))) - 0.035f) * _e634);
param_122 = 0.0016f;
let _e881 = seLine_f((&param_121), (&param_122));
param_123 = vec2<f32>(clamp((1f + (_e627 * 0.32258067f)), 0f, 1f), (0.5f + (0.48f * _e637)));
let _e890 = piece_f((&param_123));
m_1 = _e890;
param_124 = (_e890.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e893 = seTaken_f((&param_124));
let _e896 = m_1[3u];
let _e903 = m_1[3u];
let _e908 = (_e700 * _e757);
let _e910 = ((_e908 * _e796) * _e666);
let _e911 = (_e789 - _e614);
let _e920 = seInk[4i];
let _e923 = given.uEnergy;
let _e924 = (0.4f + _e923);
let _e933 = given.uPad;
let _e935 = am[0u];
let _e940 = seInk[1i];
let _e943 = am[1u];
let _e946 = local_24;
param_125 = (fract((_e946 * 0.21f)) * 3f);
let _e950 = kindColour_f((&param_125));
param_126 = _e950;
let _e951 = seTaken_f((&param_126));
let _e957 = m_1[3u];
phi_6734_ = ((((_e620 + ((mix(vec3<f32>(1f, 1f, 1f), _e893, vec3((0.5f * clamp((_e896 * 1.3f), 0f, 1f)))) * (_e700 * (((((_e723 * (((((max((_e678 - ((1.3f * _e677) * clamp((1f - _e707), 0f, 1f))), 0f) + ((0.6f * _e714) * _e720)) * 2f) * _e705) + (0.2f * _e727)) + (0.22f * _e731))) + ((((0.012f + (0.05f * _e759)) * ((sin(((((_e627 * 402.12387f) - (22f * _e643)) - (5f * _e637)) + (4f * _e595))) * 0.6f) + (0.4f * sin((((_e627 * 936.19464f) - (50f * _e643)) - (12f * _e637)))))) * _e757) * smoothstep(1.5f, 4f, (((_e597 * 0.09817477f) / _e766) * 0.5f)))) + ((0.07f * _e757) + ((((0.14f * _e705) * _e643) * _e643) * _e776))) + (((_e863 * _e796) * _e666) * (1f - smoothstep(0.92f, 1f, abs(_e637))))) + (((_e796 * _e666) * 0.16f) * _e881)))) * (1f + (0.4f * _e903)))) + ((_e920 * ((_e910 * ((exp(((-0.25f * _e911) * _e911)) * _e611) * _e714)) * 0.6f)) * _e924)) + (((_e940 * (_e933 * (0.02f + (0.28f * _e935)))) + ((_e951 * (0.2f * _e943)) * _e924)) * (_e910 * (0.5f + (0.9f * exp((-3f * _e631))))))) + ((_e893 * ((_e908 * _e957) * 0.11f)) * (0.5f + _e923)));
continue;
} else {
break;
}
continuing {
let _e965 = phi_6734_;
phi_6673_ = _e965;
phi_6667_ = (_e622 + 1i);
}
}
let _e968 = (-(_e597) * _e597);
let _e972 = seBody;
let _e984 = local_25;
if _e586 {
(*p_6) = (_e582 + (vec2<f32>(1.4f, 0f) * abs(_e585)));
}
let _e990 = given.uSpace;
let _e993 = (*p_6);
let _e994 = (_e993 - vec2<f32>(-0.7f, 0.43f));
let _e997 = vec2<f32>(dot(_e994, vec2<f32>(0.8f, -0.6f)), dot(_e994, vec2<f32>(0.6f, 0.8f)));
q_7 = _e997;
let _e1001 = q_7[0u];
q_7 = (_e997 + ((vec2<f32>(0.05f, 0.08f) * (_e990 - 0.5f)) + vec2<f32>(0f, (0.01f * sin((_e1001 * 3f))))));
let _e1009 = given.uTime;
let _e1010 = (_e1009 * 0.006f);
let _e1013 = given.uPhrase;
let _e1014 = (0.5f * _e1013);
let _e1018 = given.uOwn[4i];
param_127 = 0.35f;
let _e1021 = rot_f((&param_127));
let _e1022 = (*p_6);
let _e1024 = (_e1021 * (_e1022 - vec2<f32>(-0.82f, -0.13f)));
q1_ = _e1024;
param_128 = -0.5f;
let _e1025 = rot_f((&param_128));
let _e1026 = (*p_6);
let _e1028 = (_e1025 * (_e1026 - vec2<f32>(-0.66f, -0.3f)));
q2_ = _e1028;
let _e1030 = q1_[0u];
let _e1031 = (_e1030 > 0f);
phi_1980_ = _e1031;
if _e1031 {
let _e1032 = q1_[0u];
phi_1980_ = (_e1032 < 0.43f);
}
let _e1035 = phi_1980_;
phi_1987_ = _e1035;
if _e1035 {
let _e1037 = q1_[1u];
phi_1987_ = (abs(_e1037) < 0.11f);
}
let _e1041 = phi_1987_;
let _e1043 = q2_[0u];
let _e1044 = (_e1043 > 0f);
phi_1998_ = _e1044;
if _e1044 {
let _e1045 = q2_[0u];
phi_1998_ = (_e1045 < 0.31f);
}
let _e1048 = phi_1998_;
phi_2005_ = _e1048;
if _e1048 {
let _e1050 = q2_[1u];
phi_2005_ = (abs(_e1050) < 0.09f);
}
let _e1054 = phi_2005_;
let _e1055 = (_e1041 || _e1054);
if _e1041 {
phi_6685_ = _e1024;
} else {
let _e1056 = q_7;
phi_6685_ = select(_e1056, _e1028, vec2(_e1054));
}
let _e1060 = phi_6685_;
if _e1041 {
phi_6689_ = 0.42f;
} else {
phi_6689_ = select(1.3f, 0.3f, _e1054);
}
let _e1063 = phi_6689_;
if _e1041 {
phi_6692_ = 0.36f;
} else {
phi_6692_ = select(0.15f, 0.3f, _e1054);
}
let _e1066 = phi_6692_;
if _e1041 {
phi_6694_ = 0.2f;
} else {
phi_6694_ = select((fract(_e1010) + _e1014), 0.45f, _e1054);
}
let _e1070 = phi_6694_;
if _e1041 {
phi_6695_ = 0f;
} else {
phi_6695_ = select((0.0015f + (0.002f * _e990)), 0.004f, _e1054);
}
let _e1074 = phi_6695_;
param_129 = _e1060;
param_130 = _e1063;
param_131 = _e1066;
param_132 = select(0.24f, 0.34f, _e1055);
param_133 = _e1070;
param_134 = select(0f, 1f, _e1055);
param_135 = _e1074;
let _e1075 = seSpire_f((&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135));
if _e1055 {
phi_6696_ = vec3<f32>(1.25f, 1.25f, 1.25f);
} else {
let _e1079 = seInk[3i];
phi_6696_ = (mix(vec3<f32>(1f, 1f, 1f), _e1079, vec3((0.15f + (0.55f * _e1013)))) * (1f + _e1014));
}
let _e1086 = phi_6696_;
let _e1088 = ((_e984 + vec3(((0.9f * exp((_e968 * 2500f))) + (_e972 * ((0.45f * exp((_e968 * 90f))) + (0.25f * exp((_e597 * -4.5f)))))))) + (_e1086 * (clamp((1f + _e1018), 0f, 1f) * _e1075)));
phi_6713_ = _e1088;
if (_e1018 > 0f) {
phi_6714_ = _e1088;
phi_6708_ = 0i;
loop {
let _e1091 = phi_6714_;
let _e1093 = phi_6708_;
local_29 = _e1091;
if (_e1093 < 9i) {
let _e1095 = f32(_e1093);
param_136 = (_e1095 + 1.7f);
let _e1097 = hash11_f((&param_136));
param_137 = (_e1095 + 5f);
let _e1099 = hash11_f((&param_137));
let _e1101 = (0.3f + (0.25f * _e1099));
param_138 = (6.2831855f * _e1097);
let _e1115 = rot_f((&param_138));
let _e1124 = (_e1095 - (floor((_e1095 / 2f)) * 2f));
param_139 = (_e1095 + 8f);
let _e1128 = hash11_f((&param_139));
param_140 = ((_e1115 * (_e582 - vec2<f32>(((-0.84f + (0.17f * _e1095)) - (0.7f * step(6f, _e1095))), (0.38f - (0.76f * fract((0.15f + (_e1095 * 0.618f)))))))) + vec2<f32>((0.5f * _e1101), 0f));
param_141 = _e1101;
param_142 = mix(0.36f, 0.17f, _e1124);
param_143 = 0.3f;
param_144 = _e1097;
param_145 = (1f - _e1124);
param_146 = (0.0005f + (0.003f * _e1128));
let _e1131 = seSpire_f((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
local_28 = (_e1091 + vec3(((_e1018 * 1.3f) * _e1131)));
continue;
} else {
break;
}
continuing {
let _e1555 = local_28;
phi_6714_ = _e1555;
phi_6708_ = (_e1093 + 1i);
}
}
let _e1559 = local_29;
phi_6713_ = _e1559;
}
let _e1137 = phi_6713_;
phi_6712_ = _e1137;
if (_e585 < 0f) {
let _e1140 = all_[0u];
let _e1144 = clamp(floor(((_e1140 + 1.02f) * 4.4444447f)), 0f, 8f);
phi_6715_ = _e1137;
phi_6709_ = (_e1144 - 1f);
loop {
let _e1147 = phi_6715_;
let _e1149 = phi_6709_;
local_31 = _e1147;
if (_e1149 < (_e1144 + 1.5f)) {
param_147 = (_e1149 + 2.3f);
let _e1153 = hash11_f((&param_147));
param_148 = ((_e1149 * 1.7f) + 6.1f);
let _e1156 = hash11_f((&param_148));
let _e1157 = all_[0u];
let _e1174 = ((0.47f - ((0.5f * _e1153) * _e1153)) - ((1.2f * (1f - max(-(_e585), 0f))) * (1f + (0.3f * _e1153))));
let _e1176 = ((_e1149 * 0.125f) - _e607);
let _e1179 = given.uOwn[2i];
let _e1182 = (_e1149 * 0.11764706f);
param_149 = _e1182;
let _e1183 = band_f((&param_149));
let _e1184 = (0.5f * _e1156);
let _e1189 = all_[1u];
let _e1193 = all_[1u];
param_150 = (_e1149 + 9f);
let _e1211 = hash11_f((&param_150));
param_151 = vec2<f32>((_e1174 - _e1193), ((((_e1157 + 0.9f) - (0.225f * _e1149)) - (0.04f * (_e1156 - 0.5f))) + ((0.1f * _e617) * (_e1174 - _e1189))));
param_152 = ((0.75f + _e1184) * 1.1f);
param_153 = ((0.115f * exp2((_e1179 * 0.8f))) * (0.9f + _e1184));
param_154 = (0.19f + (0.1f * _e1156));
param_155 = (fract((((_e1009 * 0.005f) * (_e1156 - 0.4f)) + _e1153)) + ((0.3f * _e1013) * step(0.5f, _e1156)));
param_156 = step(0.72f, _e1211);
param_157 = (0.0003f + (0.0022f * _e1156));
let _e1215 = seSpire_f((&param_151), (&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157));
let _e1217 = all_[1u];
param_158 = vec2<f32>(clamp(_e1182, 0f, 1f), clamp((0.5f - _e1217), 0f, 1f));
let _e1221 = piece_f((&param_158));
m_2 = _e1221;
let _e1223 = given.uDrone;
let _e1229 = given.uHits;
let _e1232 = (-(_e1176) * _e1176);
let _e1234 = exp((_e1232 * 40f));
let _e1238 = (_e1149 * 1.3f);
param_159 = (_e1238 - (floor((_e1238 / 4f)) * 4f));
let _e1243 = kindColour_f((&param_159));
param_160 = _e1243;
let _e1244 = seTaken_f((&param_160));
param_161 = (_e1221.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e1252 = seTaken_f((&param_161));
let _e1254 = m_2[3u];
let _e1262 = given.uPad;
let _e1265 = seInk[1i];
let _e1272 = seInk[4i];
local_30 = ((_e1147 + ((mix(vec3<f32>(1f, 1f, 1f), _e1244, vec3((0.45f + (0.3f * _e1183)))) * (_e1215 * (((1.15f + (0.4f * _e1223)) + (0.5f * _e1183)) + ((0.6f * _e1229) * _e1234)))) * mix(vec3<f32>(1f, 1f, 1f), _e1252, vec3((0.5f * clamp(_e1254, 0f, 1f)))))) + ((((_e1265 * (0.5f * _e1262)) * exp((_e1232 * 9f))) + ((_e1272 * (0.8f * _e1229)) * _e1234)) * _e1215));
continue;
} else {
break;
}
continuing {
let _e1562 = local_30;
phi_6715_ = _e1562;
phi_6709_ = (_e1149 + 1f);
}
}
let _e1566 = local_31;
phi_6712_ = _e1566;
}
let _e1280 = phi_6712_;
phi_6711_ = _e1280;
if (_e585 > 0f) {
phi_6716_ = _e1280;
phi_6710_ = 0i;
loop {
let _e1283 = phi_6716_;
let _e1285 = phi_6710_;
local_32 = _e1283;
if (_e1285 < 9i) {
let _e1287 = f32(_e1285);
param_162 = ((_e1287 * 1.3f) + 4.4f);
let _e1290 = hash11_f((&param_162));
let _e1291 = (_e1285 == 0i);
if _e1291 {
phi_6717_ = 0.35f;
} else {
phi_6717_ = ((0.08f + ((0.14f * _e1290) * _e1290)) + (0.02f * (_e1287 - (floor((_e1287 / 3f)) * 3f))));
}
let _e1302 = phi_6717_;
if _e1291 {
phi_6719_ = vec2<f32>(0.24f, 0.02f);
} else {
phi_6719_ = (vec2<f32>((((-0.86f + (0.235f * _e1287)) - (0.86f * step(5f, _e1287))) + (0.4f * step(7f, _e1287))), (0.34f - (0.74f * fract((0.2f + (_e1287 * 0.618f)))))) + vec2<f32>(select(0f, -0.1f, ((_e1285 == 3i) || (_e1285 == 4i))), 0f));
}
let _e1324 = phi_6719_;
c_10 = _e1324;
q_8 = (_e582 - _e1324);
let _e1333 = q_8[1u];
q_8[1u] = (_e1333 + ((1.3f * (1f - max(_e585, 0f))) * (1f + (0.2f * _e1290))));
let _e1335 = q_8;
let _e1336 = length(_e1335);
if (_e1336 > (_e1302 * 1.02f)) {
phi_6736_ = _e1283;
continue;
}
let _e1339 = q_8[1u];
let _e1341 = q_8[0u];
let _e1348 = ((atan2(_e1339, (_e1341 + 0.00001f)) + (_e1290 * 6f)) + (_e1010 * (_e1290 - 0.5f)));
let _e1350 = sePx;
let _e1351 = (_e1350 / _e1302);
let _e1352 = (_e1287 * 0.11111111f);
param_163 = _e1352;
let _e1353 = band_f((&param_163));
let _e1354 = (_e1352 - _e607);
let _e1356 = cos((_e1348 * 5f));
let _e1361 = ((_e1336 / _e1302) / (1f - (0.03f * (0.5f + (0.5f * _e1356)))));
let _e1365 = sqrt(max((1f - (_e1361 * _e1361)), 0f));
let _e1366 = (2f * _e1351);
let _e1367 = (1f - _e1361);
let _e1368 = smoothstep(0f, _e1366, _e1367);
let _e1372 = abs((fract((_e1348 * 0.7957747f)) - 0.5f));
let _e1377 = (((0.19f * _e1361) * smoothstep(0.02f, 0.3f, _e1361)) / max(_e1361, 0.05f));
let _e1382 = abs((fract((sqrt(_e1361) * 17f)) - 0.5f));
let _e1383 = (_e1372 - _e1377);
let _e1385 = max(_e1361, 0.2f);
let _e1397 = given.uDrone;
param_164 = _e1361;
param_165 = ((0.05f + (0.02f * _e1290)) * (1f + (0.7f * _e1397)));
param_166 = _e1351;
let _e1401 = seTube_f((&param_164), (&param_165), (&param_166));
let _e1402 = seEdge;
let _e1404 = seBody;
let _e1410 = given.uHits;
let _e1413 = sePart;
param_167 = ((_e1367 * _e1302) - (0.012f * _e1413));
param_168 = 0.003f;
let _e1416 = seLine_f((&param_167), (&param_168));
let _e1419 = seEdge;
param_169 = (((min(abs(_e1383), abs((_e1383 - (0.0275f / _e1385)))) * _e1361) * 1.256f) * _e1302);
param_170 = (0.0012f + (0.011f * _e1302));
let _e1422 = seLine_f((&param_169), (&param_170));
if (_e1372 < 0.25f) {
phi_6720_ = _e1372;
} else {
phi_6720_ = (0.5f - _e1372);
}
let _e1429 = phi_6720_;
param_171 = (((_e1429 * _e1361) * 1.256f) * _e1302);
param_172 = 0.0014f;
let _e1433 = seLine_f((&param_171), (&param_172));
let _e1439 = given.uTexture;
let _e1444 = seBody;
let _e1446 = seBody;
let _e1466 = c_10[0u];
let _e1471 = c_10[1u];
param_173 = vec2<f32>(clamp((0.5f + (_e1466 * 0.55f)), 0f, 1f), (0.5f - _e1471));
let _e1474 = piece_f((&param_173));
m_3 = _e1474;
let _e1479 = (_e1287 * 1.7f);
param_174 = (_e1479 - (floor((_e1479 / 4f)) * 4f));
let _e1484 = kindColour_f((&param_174));
param_175 = _e1484;
let _e1485 = seTaken_f((&param_175));
param_176 = (_e1474.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e1493 = seTaken_f((&param_176));
let _e1495 = m_3[3u];
let _e1504 = given.uPad;
let _e1507 = seInk[1i];
let _e1510 = (-(_e1354) * _e1354);
let _e1516 = seInk[4i];
phi_6736_ = ((_e1283 + ((mix(vec3<f32>(1f, 1f, 1f), _e1485, vec3((0.35f + (0.3f * _e1353)))) * ((_e1368 * (((((_e1401 * _e1402) + (_e1404 * ((0.13f * _e1365) + 0.08f))) + ((0.3f * _e1410) * _e1416)) + (_e1419 * (((0.6f * _e1422) * smoothstep(0.1f, 0.25f, _e1382)) + (0.12f * _e1433)))) + (((((0.02f + (0.08f * _e1439)) * smoothstep(0.25f, 0.5f, _e1382)) * _e1444) + (((0.22f * _e1446) * (1f - smoothstep((_e1377 - 0.02f), _e1377, _e1372))) * (1f - smoothstep(0.5f, 0.8f, _e1361)))) + (0.4f * (1f - smoothstep(0.07f, (0.075f + _e1366), (_e1361 * (1f + (0.25f * _e1356))))))))) * (1f + (0.5f * _e1353)))) * mix(vec3<f32>(1f, 1f, 1f), _e1493, vec3((0.5f * clamp(_e1495, 0f, 1f)))))) + ((((_e1507 * (0.3f * _e1504)) * exp((_e1510 * 9f))) + ((_e1516 * (0.5f * _e1410)) * exp((_e1510 * 30f)))) * (_e1368 * _e1365)));
continue;
} else {
break;
}
continuing {
let _e1525 = phi_6736_;
phi_6716_ = _e1525;
phi_6710_ = (_e1285 + 1i);
}
}
let _e1575 = local_32;
phi_6711_ = _e1575;
}
let _e1528 = phi_6711_;
return _e1528;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_177: vec3<f32>;
var at_1: vec2<f32>;
var s0_: vec2<f32>;
var h_1: vec2<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: f32;
var bd: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var phi_6898_: i32;
var phi_6930_: f32;
var phi_6916_: f32;
var phi_6899_: f32;
var phi_6904_: f32;
var phi_6900_: f32;
var phi_6901_: vec3<f32>;
var phi_6908_: vec3<f32>;
var phi_6909_: f32;
var phi_6923_: f32;
var phi_6922_: vec3<f32>;
var phi_6921_: vec3<f32>;
var phi_6933_: vec3<f32>;
var phi_6934_: vec3<f32>;
let _e503 = given.uRes[0u];
let _e507 = given.uRes[1u];
let _e508 = ((0.5f * _e503) / _e507);
sePx = (1f / _e507);
let _e511 = given.uLoop;
seNow = _e511;
let _e513 = given.uHits;
sePart = ((4f * _e513) * (1f - _e513));
let _e519 = given.uOwn[1i];
let _e520 = max(_e519, 0f);
seBody = (1f - (0.92f * _e520));
seEdge = (1f + (0.5f * _e520));
phi_6898_ = 0i;
loop {
let _e526 = phi_6898_;
if (_e526 < 5i) {
let _e530 = given.uKind[_e526];
param_177 = _e530;
let _e531 = seTaken_f((&param_177));
seInk[_e526] = _e531;
continue;
} else {
break;
}
continuing {
phi_6898_ = (_e526 + 1i);
}
}
let _e534 = (*p_7);
at_1 = _e534;
let _e536 = (1f - smoothstep(0.3f, 0.75f, _e508));
let _e539 = given.uOwn[7i];
let _e540 = (_e539 > 0f);
phi_6930_ = 0f;
phi_6916_ = 0f;
if _e540 {
let _e541 = (*p_7);
s0_ = ((_e541 + vec2<f32>(0.63f, 0.22f)) * vec2<f32>(2.3809524f, 1.7857143f));
let _e545 = s0_[0u];
let _e546 = floor(_e545);
let _e553 = s0_[1u];
s0_[1u] = (_e553 + (0.3f * (_e546 - (floor((_e546 / 2f)) * 2f))));
let _e555 = s0_;
let _e556 = floor(_e555);
param_178 = (_e556 + vec2<f32>(11.3f, 11.3f));
let _e561 = hash21_f((&param_178));
param_179 = (_e556 + vec2<f32>(4.7f, 4.7f));
let _e563 = hash21_f((&param_179));
h_1 = vec2<f32>(_e561, _e563);
let _e566 = h_1[0u];
let _e569 = max(_e539, 0f);
param_180 = (((_e566 - 0.5f) * 0.09f) * _e569);
let _e571 = rot_f((&param_180));
let _e572 = (_e571 * (((_e555 - _e556) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.42f, 0.56f)));
let _e578 = (((abs(_e572) - vec2<f32>(0.21f, 0.28f)) + vec2((0.022f * _e569))) + vec2<f32>(0.012f, 0.012f));
bd = _e578;
let _e582 = bd[0u];
let _e584 = bd[1u];
let _e589 = h_1[0u];
let _e592 = h_1[1u];
let _e596 = h_1[0u];
let _e597 = h_1[1u];
let _e602 = (*p_7);
(*p_7) = (_e602 + (((vec2<f32>(_e596, _e597) - vec2<f32>(0.5f, 0.5f)) * _e569) * vec2<f32>(0.14f, 0.12f)));
let _e604 = (*p_7);
let _e605 = s0_;
(*p_7) = (_e604 + ((_e572 - (((_e605 - _e556) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.42f, 0.56f))) * 1f));
phi_6930_ = ((length(max(_e578, vec2<f32>(0f, 0f))) + min(max(_e582, _e584), 0f)) - 0.012f);
phi_6916_ = fract(((_e589 * 7f) + (_e592 * 3f)));
}
let _e613 = phi_6930_;
let _e615 = phi_6916_;
let _e616 = (_e539 < 0f);
phi_6904_ = 0f;
if _e616 {
let _e618 = max(-(_e539), 0f);
let _e620 = (-0.58f + (0.42f * _e618));
let _e622 = (*p_7)[1u];
let _e623 = (_e620 - _e622);
if (_e623 > 0f) {
(*p_7)[1u] = (_e620 + _e623);
let _e633 = given.uTime;
let _e637 = (*p_7)[0u];
let _e646 = (*p_7)[0u];
(*p_7)[0u] = (_e646 + (((0.012f * _e623) + 0.0012f) * sin(((((_e623 * 95f) - ((60f * _e623) * _e623)) + (_e633 * 0.6f)) + (2f * sin(((_e637 * 6f) + (_e633 * 0.17f))))))));
}
let _e649 = given.uVar;
if (_e649 < 0.5f) {
phi_6899_ = 0f;
} else {
phi_6899_ = (0.14f * _e618);
}
let _e653 = phi_6899_;
let _e654 = (*p_7)[1u];
(*p_7)[1u] = (_e654 - _e653);
phi_6904_ = _e623;
}
let _e657 = phi_6904_;
let _e660 = given.uOwn[3i];
let _e665 = exp2((-(select(0.65f, 1f, (_e660 > 0f))) * _e660));
let _e667 = given.uVar;
let _e668 = (_e667 < 0.5f);
let _e669 = vec2(_e668);
let _e674 = mix(select(vec2<f32>(0.18f, 0.42f), vec2<f32>(0f, 0f), _e669), select(vec2<f32>(-0.3f, 0.04f), vec2<f32>(0.4f, 0.03f), _e669), vec2(smoothstep(-0.2f, 0.2f, _e660)));
let _e675 = (*p_7);
(*p_7) = (_e674 + ((_e675 - _e674) * _e665));
let _e679 = (*p_7);
let _e681 = (1f + (0.48f * _e536));
(*p_7) = ((_e679 * _e681) + (select(vec2<f32>(0.42f, 0.24f), vec2<f32>(0.22f, 0f), _e669) * _e536));
let _e687 = sePx;
sePx = (_e687 * (_e665 * _e681));
let _e690 = given.uTone;
if _e668 {
phi_6900_ = 0f;
} else {
let _e694 = given.uSpace;
phi_6900_ = (0.0005f * _e694);
}
let _e697 = phi_6900_;
seSoft = ((0.0012f * (1f - _e690)) + _e697);
if _e668 {
let _e699 = (*p_7);
param_181 = _e699;
let _e700 = seShells_f((&param_181));
phi_6901_ = _e700;
} else {
let _e701 = (*p_7);
param_182 = _e701;
let _e702 = seBed_f((&param_182));
phi_6901_ = _e702;
}
let _e704 = phi_6901_;
phi_6908_ = _e704;
if _e616 {
let _e709 = step(0f, _e657);
param_183 = _e657;
param_184 = 0.0012f;
let _e714 = seLine_f((&param_183), (&param_184));
let _e720 = at_1[0u];
let _e725 = given.uTime;
param_185 = (vec2<f32>((_e720 * 5f), (_e657 * 60f)) + vec2((_e725 * 0.1f)));
let _e729 = noise_f((&param_185));
phi_6908_ = ((_e704 * (1f - (0.45f * smoothstep(0f, 0.004f, _e657)))) + (((vec3<f32>(1.05f, 1f, 0.95f) * (_e709 * (0.1f + (0.25f * _e657)))) + vec3((0.5f * _e714))) + vec3(((0.1f * _e709) * smoothstep(0.6f, 0.95f, _e729)))));
}
let _e736 = phi_6908_;
let _e738 = given.uTime;
let _e748 = (_e534 + vec2<f32>(0.1f, 0.1f));
let _e755 = given.uOwn[0i];
let _e756 = max(_e755, 0f);
let _e761 = given.uLevel;
let _e769 = given.uMic;
let _e778 = gl_FragCoord_1[0u];
let _e780 = gl_FragCoord_1[1u];
let _e782 = gl_FragCoord_1;
let _e787 = vec4<f32>(_e778, (_e507 - _e780), _e782.z, _e782.w).xy;
param_186 = floor(_e787);
let _e789 = hash21_f((&param_186));
param_187 = (floor((_e787 * 0.5f)) + vec2<f32>(31f, 31f));
let _e794 = hash21_f((&param_187));
param_188 = ((_e534 * 2.1f) + vec2<f32>(4f, 4f));
let _e800 = noise_f((&param_188));
let _e806 = ((((((((max(_e736, vec3<f32>(0f, 0f, 0f)) * ((1f + (0.03f * sin((_e738 * 0.21f)))) + (0.02f * sin(((_e738 * 0.13f) + 1f))))) * select(1.1f, 1.2f, _e668)) * (1f - (0.3f * _e756))) * (1f + (0.35f * _e761))) * (0.88f + (0.24f * _e690))) * (1f - ((0.4f * _e769) * exp((-3f * dot(_e748, _e748)))))) * (1f + (0.16f * (_e789 - 0.5f)))) + vec3(((0.02f * _e800) + (0.06f * dot(_e534, _e534)))));
let _e808 = given.uKeys;
let _e815 = (_e806 - (clamp((_e806 * 2f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * ((_e808 * 0.5f) * step(0.97f, _e794))));
let _e822 = vec3(_e756);
let _e823 = mix(vec3<f32>(0.955f, 0.943f, 0.912f), mix(vec3<f32>(1f, 0.86f, 0.5f), vec3<f32>(0.7f, 0.27f, 0.08f), vec3(clamp((length((_e534 - vec2<f32>(-0.45f, 0.2f))) * 0.95f), 0f, 1f))), _e822);
let _e825 = max(-(_e755), 0f);
if _e668 {
phi_6909_ = length((_e534 - vec2<f32>(0.44f, 0.03f)));
} else {
let _e829 = at_1[0u];
phi_6909_ = (_e829 + min(_e508, 1f));
}
let _e833 = phi_6909_;
let _e835 = given.uCue;
let _e838 = (_e833 - (1.7f * (1f - _e835)));
let _e847 = mix(_e825, (1f - _e825), ((0.9f * smoothstep(0f, 0.3f, _e835)) * exp(((-(_e838) * _e838) * 24f))));
phi_6923_ = _e847;
phi_6922_ = _e815;
phi_6921_ = _e823;
if _e540 {
let _e849 = max(_e539, 0f);
phi_6923_ = mix(_e847, (1f - _e847), (smoothstep(0.55f, 0.6f, _e615) * _e849));
phi_6922_ = (_e815 * (1f + ((0.7f * _e849) * (fract((_e615 * 5.3f)) - 0.45f))));
phi_6921_ = (_e823 * (1f - ((0.1f * _e849) * fract((_e615 * 3.1f)))));
}
let _e867 = phi_6923_;
let _e869 = phi_6922_;
let _e871 = phi_6921_;
let _e874 = (_e871 * (1f - (0.15f * _e835)));
let _e875 = max(_e869, vec3<f32>(0f, 0f, 0f));
let _e880 = ((vec3<f32>(1f, 1f, 1f) - exp((_e875 * vec3<f32>(-0.35714287f, -0.35714287f, -0.35714287f)))) * 2.8f);
let _e881 = (1f - _e867);
let _e904 = (((_e874 * mix(vec3<f32>(0.035f, 0.04f, 0.05f), vec3<f32>(1f, 1f, 1f), vec3((_e881 * _e881)))) * exp(((_e880 * vec3<f32>(-1.06f, -1f, -0.95f)) * (1f + (0.5f * _e867))))) + ((vec3<f32>(0.93f, 0.97f, 1f) * sqrt(_e867)) * pow((vec3<f32>(1f, 1f, 1f) - exp((-(_e880.yzx) * 1.1f))), vec3(mix(4f, 1.3f, _e867)))));
phi_6933_ = _e904;
if _e540 {
let _e905 = sePx;
let _e907 = sePx;
let _e909 = max(_e539, 0f);
phi_6933_ = mix((_e904 * (1f - ((0.35f * _e909) * smoothstep(-0.006f, 0f, _e613)))), (mix(vec3<f32>(1f, 0.99f, 0.96f), vec3<f32>(0.02f, 0.022f, 0.028f), vec3(_e847)) * mix(vec3<f32>(1f, 1f, 1f), _e874, _e822)), vec3((smoothstep(-(_e905), _e907, _e613) * smoothstep(0f, 0.1f, _e909))));
}
let _e924 = phi_6933_;
let _e926 = max(-(_e519), 0f);
phi_6934_ = _e924;
if (_e926 > 0f) {
let _e928 = dot(_e924, vec3<f32>(0.33f, 0.33f, 0.33f));
phi_6934_ = mix(_e924, max((mix(mix(mix(mix(vec3<f32>(0.06f, 0.03f, 0.16f), vec3<f32>(0.45f, 0.08f, 0.36f), vec3(smoothstep(0.02f, 0.3f, _e928))), vec3<f32>(0.93f, 0.36f, 0.22f), vec3(smoothstep(0.25f, 0.52f, _e928))), vec3<f32>(0.98f, 0.78f, 0.42f), vec3(smoothstep(0.5f, 0.75f, _e928))), vec3<f32>(0.78f, 0.93f, 0.9f), vec3(smoothstep(0.74f, 0.93f, _e928))) + ((_e924 - vec3(_e928)) * 0.4f)), vec3<f32>(0f, 0f, 0f)), vec3(_e926));
}
let _e949 = phi_6934_;
return _e949;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_189: f32;
var phi_6935_: f32;
let _e488 = given.uStand[0u];
param_189 = _e488;
let _e489 = rot_f((&param_189));
let _e490 = (*p_8);
(*p_8) = (_e489 * _e490);
let _e494 = given.uBend[0u];
if (_e494 > 1.5f) {
let _e496 = (6.2831855f / _e494);
let _e497 = (*p_8);
let _e498 = length(_e497);
if (_e498 > 0.00001f) {
let _e501 = (*p_8)[1u];
let _e503 = (*p_8)[0u];
phi_6935_ = atan2(_e501, _e503);
} else {
phi_6935_ = 0f;
}
let _e506 = phi_6935_;
let _e513 = abs(((_e506 - (floor((_e506 / _e496)) * _e496)) - (3.1415927f / _e494)));
(*p_8) = (vec2<f32>(cos(_e513), sin(_e513)) * _e498);
}
let _e520 = given.uBend[1u];
let _e522 = (*p_8);
let _e523 = (*p_8);
let _e528 = (*p_8);
(*p_8) = (_e528 * max(0.2f, (1f + ((0.55f * _e520) * dot(_e522, _e523)))));
let _e532 = given.uBend[2u];
let _e535 = (*p_8)[1u];
let _e538 = given.uTime;
let _e542 = (*p_8)[1u];
let _e550 = (*p_8)[0u];
let _e555 = (*p_8)[0u];
let _e564 = (*p_8);
(*p_8) = (_e564 + (vec2<f32>((sin(((_e535 * 9f) + (_e538 * 0.53f))) + (0.6f * sin(((_e542 * 21f) - (_e538 * 0.71f))))), (sin(((_e550 * 8f) - (_e538 * 0.47f))) + (0.6f * sin(((_e555 * 19f) + (_e538 * 0.67f)))))) * (0.02f * _e532)));
let _e566 = (*p_8);
let _e569 = given.uStand[3u];
let _e573 = given.uStand;
return ((_e566 / vec2(_e569)) + _e573.yz);
}
fn main_1() {
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec3<f32>;
var param_193: vec2<f32>;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: vec2<f32>;
var phi_6662_: vec2<f32>;
var phi_6663_: vec3<f32>;
seFlower = array<vec4<f32>, 14>(vec4<f32>(-0.8f, -0.13f, -0.88f, 0.27f), vec4<f32>(-0.56f, 0.06f, -0.63f, 0.32f), vec4<f32>(-0.41f, -0.21f, -0.47f, 0.26f), vec4<f32>(-0.17f, -0.03f, -0.26f, 0.33f), vec4<f32>(0.02f, -0.26f, -0.05f, 0.25f), vec4<f32>(0.22f, -0.12f, 0.11f, 0.28f), vec4<f32>(0.37f, -0.28f, 0.3f, 0.23f), vec4<f32>(-1.06f, -0.04f, -1f, 0.3f), vec4<f32>(-0.68f, 0.16f, -0.52f, 0.22f), vec4<f32>(-0.33f, 0.17f, -0.45f, 0.2f), vec4<f32>(0.06f, 0.12f, -0.02f, 0.22f), vec4<f32>(0.4f, 0.02f, 0.46f, 0.22f), vec4<f32>(0.84f, -0.28f, 0.7f, 0.24f), vec4<f32>(1.05f, -0.06f, 0.95f, 0.25f));
seLeaf = array<vec4<f32>, 9>(vec4<f32>(-0.86f, -0.16f, 0.1f, 0.02f), vec4<f32>(-0.7f, 0.22f, 0.14f, -0.06f), vec4<f32>(-0.5f, -0.2f, -0.04f, 0.1f), vec4<f32>(-0.34f, 0.1f, 0.26f, -0.1f), vec4<f32>(-0.22f, -0.1f, -0.16f, -0.16f), vec4<f32>(0.02f, 0.16f, -0.06f, 0.08f), vec4<f32>(0.16f, 0.02f, 0.28f, -0.2f), vec4<f32>(0.48f, -0.1f, 0.36f, -0.08f), vec4<f32>(-1.06f, 0.12f, 0.2f, 0f));
let _e493 = gl_FragCoord_1[0u];
let _e496 = given.uRes[1u];
let _e498 = gl_FragCoord_1[1u];
let _e500 = gl_FragCoord_1;
let _e505 = vec4<f32>(_e493, (_e496 - _e498), _e500.z, _e500.w).xy;
let _e507 = given.uRes;
let _e511 = ((_e505 - (_e507 * 0.5f)) / vec2(_e496));
let _e513 = given.uSize;
let _e516 = (_e511 / vec2((0.5f + _e513)));
let _e518 = given.uWorld;
let _e519 = (_e518 > 0.5f);
phi_6662_ = _e516;
if _e519 {
param_190 = _e516;
let _e520 = worldStand_f((&param_190));
phi_6662_ = _e520;
}
let _e522 = phi_6662_;
param_191 = _e522;
let _e523 = render_f((&param_191));
let _e524 = max(_e523, vec3<f32>(0f, 0f, 0f));
phi_6663_ = _e524;
if _e519 {
param_192 = _e524;
param_193 = _e511;
let _e525 = worldColour_f((&param_192), (&param_193));
phi_6663_ = _e525;
}
let _e527 = phi_6663_;
param_194 = _e527;
let _e529 = given.uHue;
param_195 = _e529;
let _e530 = hueShift_f((&param_194), (&param_195));
param_196 = _e530;
let _e531 = grade_f((&param_196));
let _e533 = given.uTime;
param_197 = (_e505 + vec2((fract(_e533) * 91.7f)));
let _e538 = hash21_f((&param_197));
let _e543 = clamp((_e531 + vec3(((_e538 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e543.x, _e543.y, _e543.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
