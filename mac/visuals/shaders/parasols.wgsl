const table_0: array<vec3<f32>, 6> = array<vec3<f32>, 6>(vec3<f32>(0.1f, 0.33f, 0.66f), vec3<f32>(0.93f, 0.33f, 0.28f), vec3<f32>(0.97f, 0.74f, 0.2f), vec3<f32>(0.1f, 0.62f, 0.58f), vec3<f32>(0.96f, 0.94f, 0.88f), vec3<f32>(0.95f, 0.55f, 0.55f));
struct PpP {
c: vec2<f32>,
R: f32,
hh: f32,
high: f32,
lit: f32,
hit: f32,
h: vec4<f32>,
k: i32,
}
struct PpS {
c: vec2<f32>,
w: f32,
e: f32,
hh: f32,
lamp: f32,
turn: f32,
dye: vec3<f32>,
h: vec4<f32>,
}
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
var<private> ppRt: vec2<f32>;
var<private> ppFw: vec2<f32>;
var<private> ppRd: vec3<f32>;
var<private> ppRo: vec3<f32>;
var<private> ppPx: f32;
var<private> ppG: f32;
var<private> ppSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e484 = (*p);
(*p) = fract((_e484 * vec2<f32>(105.354f, 406.228f)));
let _e487 = (*p);
let _e488 = (*p);
let _e491 = (*p);
(*p) = (_e491 + vec2(dot(_e487, (_e488 + vec2<f32>(47.04f, 47.04f)))));
let _e495 = (*p)[0u];
let _e497 = (*p)[1u];
return fract((_e495 * _e497));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e484 = (*c);
let _e492 = (*c)[2u];
let _e496 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e484.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e496)) * _e492);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e486 = (*c_1);
let _e491 = (*c_1);
let _e497 = (*c_1)[2u];
let _e499 = (*c_1)[1u];
let _e502 = mix(vec4<f32>(_e486.z, _e486.y, -1f, 0.6666667f), vec4<f32>(_e491.y, _e491.z, 0f, -0.33333334f), vec4(step(_e497, _e499)));
q = _e502;
let _e505 = (*c_1)[0u];
let _e510 = (*c_1)[0u];
let _e515 = q[0u];
let _e516 = (*c_1)[0u];
r = mix(vec4<f32>(_e502.x, _e502.y, _e502.w, _e505), vec4<f32>(_e510, _e502.y, _e502.z, _e502.x), vec4(step(_e515, _e516)));
let _e521 = r[0u];
let _e523 = r[3u];
let _e525 = r[1u];
let _e527 = (_e521 - min(_e523, _e525));
let _e529 = r[2u];
let _e530 = r[3u];
let _e531 = r[1u];
let _e538 = r[0u];
let _e541 = r[0u];
return vec3<f32>(abs((_e529 + ((_e530 - _e531) / ((6f * _e527) + 0.000001f)))), (_e527 / (_e538 + 0.000001f)), _e541);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6756_: bool;
let _e488 = given.uCalm;
let _e489 = (_e488 <= 0f);
phi_6756_ = _e489;
if _e489 {
let _e491 = given.uPull;
phi_6756_ = (_e491 <= 0f);
}
let _e494 = phi_6756_;
if _e494 {
let _e495 = (*c_2);
return _e495;
}
let _e496 = (*c_2);
param = _e496;
let _e497 = gradeToHsv_f((&param));
h = _e497;
let _e499 = given.uArcMid;
let _e501 = given.uArcWide;
let _e503 = h[0u];
let _e511 = h[1u];
let _e514 = h[2u];
param_1 = vec3<f32>(fract((_e499 + (_e501 * sin((6.2831855f * (_e503 - 0.32f)))))), (_e511 * 0.9f), _e514);
let _e516 = gradeToRgb_f((&param_1));
let _e517 = (*c_2);
let _e519 = given.uPull;
(*c_2) = mix(_e517, _e516, vec3(_e519));
let _e522 = (*c_2);
let _e524 = (*c_2);
(*c_2) = mix(_e524, vec3(dot(_e522, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e488));
let _e528 = min(_e488, 0.5f);
let _e529 = (*c_2);
return ((_e529 * (1f - (0.2f * _e528))) + vec3((0.024f * _e528)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e485 = (*turn);
let _e486 = (_e485 * 6.2831855f);
let _e487 = cos(_e486);
let _e488 = (*c_3);
let _e490 = (*c_3);
let _e495 = (*c_3);
return (((_e488 * _e487) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e490) * sin(_e486))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e495)) * (1f - _e487)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e484 = (*c_4);
return dot(_e484, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7189_: f32;
var phi_7190_: vec3<f32>;
var phi_7191_: f32;
let _e488 = (*c_5);
let _e492 = given.uTouch[0u];
(*c_5) = (min(_e488, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e492)));
let _e496 = (*c_5);
let _e499 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e496, vec3((1f + (select(1.1f, 0.7f, (_e499 < 0f)) * _e499)))), vec3<f32>(0f, 0f, 0f));
let _e507 = (*c_5);
param_2 = _e507;
let _e508 = worldLight_f((&param_2));
let _e511 = given.uTouch[3u];
phi_7189_ = _e508;
if (_e511 > 0f) {
let _e513 = (*c_5);
(*c_5) = max((_e513 + vec3((_e511 * (1f - (2f * min(_e508, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e521 = (*c_5);
param_3 = _e521;
let _e522 = worldLight_f((&param_3));
phi_7189_ = _e522;
}
let _e524 = phi_7189_;
let _e526 = given.uToned;
if (_e526 > 0f) {
let _e528 = clamp(_e524, 0f, 1f);
if (_e528 < 0.5f) {
let _e532 = given.uTones[0i];
let _e535 = given.uTones[1i];
phi_7190_ = mix(_e532, _e535, vec3(smoothstep(0f, 0.5f, _e528)));
} else {
let _e541 = given.uTones[1i];
let _e544 = given.uTones[2i];
phi_7190_ = mix(_e541, _e544, vec3(smoothstep(0.5f, 1f, _e528)));
}
let _e549 = phi_7190_;
let _e550 = (*c_5);
(*c_5) = mix(_e550, _e549, vec3(_e526));
}
let _e553 = (*c_5);
param_4 = _e553;
let _e554 = worldLight_f((&param_4));
let _e556 = (*c_5);
let _e559 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e554), _e556, vec3((1f + (select(1.2f, 1f, (_e559 < 0f)) * _e559)))), vec3<f32>(0f, 0f, 0f));
let _e569 = given.uMist[3u];
if (_e569 > 0f) {
let _e572 = (*p_1)[1u];
let _e574 = clamp((0.5f + _e572), 0f, 1f);
let _e576 = given.uMistFrom;
if (_e576 < 0f) {
phi_7191_ = mix(1f, (1f - _e574), -(_e576));
} else {
phi_7191_ = mix(1f, _e574, _e576);
}
let _e583 = phi_7191_;
let _e584 = (*c_5);
let _e586 = given.uMist;
(*c_5) = mix(_e584, _e586.xyz, vec3(clamp((_e569 * mix(1f, (1.4f * _e583), abs(_e576))), 0f, 1f)));
}
let _e595 = (*c_5);
let _e597 = given.uEdge;
let _e598 = (*p_1);
return (_e595 * (1f - (_e597 * smoothstep(0.3f, 1.05f, length((_e598 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e484 = (*light);
(*light) = max(_e484, vec3<f32>(0f, 0f, 0f));
let _e486 = (*light);
let _e487 = (*light);
let _e491 = (*light);
(*light) = ((_e486 * (vec3<f32>(1f, 1f, 1f) + (_e487 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e491));
let _e494 = (*light);
return pow(_e494, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn ppKind_f(k: ptr<function, i32>) -> f32 {
var phi_6929_: f32;
var phi_6930_: f32;
var phi_6931_: f32;
let _e484 = (*k);
if (_e484 == 0i) {
let _e487 = given.uDrone;
phi_6931_ = _e487;
} else {
let _e488 = (*k);
if (_e488 == 1i) {
let _e491 = given.uPad;
phi_6930_ = _e491;
} else {
let _e492 = (*k);
if (_e492 == 2i) {
let _e495 = given.uTexture;
phi_6929_ = _e495;
} else {
let _e497 = given.uPhrase;
phi_6929_ = _e497;
}
let _e499 = phi_6929_;
phi_6930_ = _e499;
}
let _e501 = phi_6930_;
phi_6931_ = _e501;
}
let _e503 = phi_6931_;
let _e504 = ppG;
return clamp((_e503 * _e504), 0f, 1f);
}
fn ppBy_f(c_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var e: vec2<f32>;
var v: vec2<f32>;
let _e486 = ppRd;
let _e489 = max(length(_e486.xz), 0.02f);
let _e490 = ppRd;
let _e493 = (_e490.xz / vec2(_e489));
e = _e493;
let _e494 = (*c_6);
let _e495 = ppRo;
let _e497 = (_e494 - _e495.xz);
v = _e497;
let _e499 = (dot(_e497, _e493) / _e489);
let _e501 = v[0u];
let _e503 = e[1u];
let _e506 = v[1u];
let _e508 = e[0u];
let _e512 = ppRo[1u];
let _e514 = ppRd[1u];
return vec3<f32>(((_e501 * _e503) - (_e506 * _e508)), (_e512 + (_e514 * _e499)), _e499);
}
fn ppT_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e486 = (*x);
let _e487 = (*a);
let _e489 = (*b);
let _e490 = (*a);
let _e493 = clamp(((_e486 - _e487) / (_e489 - _e490)), 0f, 1f);
return ((_e493 * _e493) * (3f - (2f * _e493)));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e486 = (*p_2);
param_5 = _e486;
let _e487 = hash21_f((&param_5));
let _e488 = (*p_2);
param_6 = ((_e488 + vec2(_e487)) + vec2<f32>(17.3f, 17.3f));
let _e492 = hash21_f((&param_6));
return vec2<f32>(_e487, _e492);
}
fn ppPeople_f(col: ptr<function, vec3<f32>>, L: ptr<function, vec3<f32>>, skyC: ptr<function, vec3<f32>>, t: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var b_1: vec3<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var phi_7134_: i32;
var phi_7135_: f32;
let _e498 = ppRo[2u];
let _e500 = ppRd[2u];
let _e502 = ppRo[1u];
let _e506 = ppRd[1u];
let _e511 = floor((((_e498 + ((_e500 * (0.9f - _e502)) / _e506)) * 0.12820512f) + 0.5f));
phi_7134_ = 0i;
loop {
let _e513 = phi_7134_;
if (_e513 < 2i) {
let _e516 = given.uTravel;
let _e519 = (_e516 * select(-0.28f, 0.35f, (_e513 == 0i)));
let _e522 = f32(_e513);
let _e525 = ((_e511 * 7.8f) + ((_e522 - 0.5f) * 0.7f));
let _e526 = ppRo[2u];
let _e528 = ppRd[2u];
if (abs(_e528) < 0.02f) {
phi_7135_ = 0.02f;
} else {
let _e531 = ppRd[2u];
phi_7135_ = _e531;
}
let _e533 = phi_7135_;
let _e535 = ppRo[1u];
let _e537 = ppRd[1u];
let _e539 = (*t);
let _e540 = clamp(((_e525 - _e526) / _e533), ((1.8f - _e535) / _e537), _e539);
let _e542 = ppRo[0u];
let _e544 = ppRd[0u];
let _e549 = floor((((_e542 + (_e544 * _e540)) - _e519) * 0.6666667f));
param_7 = vec2<f32>((_e549 - (floor((_e549 / 256f)) * 256f)), (_e511 + (37f * _e522)));
let _e557 = hash22_f((&param_7));
h_1 = _e557;
let _e559 = h_1[0u];
let _e563 = given.uOwn[2i];
let _e568 = h_1[0u];
param_8 = _e568;
param_9 = (_e559 + 0.1f);
param_10 = (0.75f - (0.5f * clamp(-(_e563), 0f, 1f)));
let _e569 = ppT_f((&param_8), (&param_9), (&param_10));
if (_e569 <= 0f) {
continue;
}
let _e573 = h_1[1u];
param_11 = vec2<f32>(((((_e549 + 0.3f) + (0.4f * _e573)) * 1.5f) + _e519), _e525);
let _e579 = ppBy_f((&param_11));
b_1 = _e579;
let _e580 = h_1[1u];
let _e583 = ((1.45f + (0.2f * _e580)) * _e569);
let _e585 = b_1[1u];
let _e586 = (_e585 / _e583);
let _e588 = b_1[0u];
let _e591 = h_1[1u];
let _e596 = (_e588 - ((0.03f * _e586) * sin(((_e516 * 2.2f) + (_e591 * 40f)))));
param_12 = 0.62f;
param_13 = 0.9f;
param_14 = _e586;
let _e598 = ppT_f((&param_12), (&param_13), (&param_14));
let _e606 = b_1[1u];
let _e608 = b_1[1u];
let _e613 = b_1[1u];
let _e621 = h_1[1u];
let _e625 = h_1[0u];
let _e629 = (*col);
let _e630 = (*L);
let _e634 = (*skyC);
let _e638 = ppPx;
(*col) = mix(_e629, (mix(vec3<f32>(0.12f, 0.1f, 0.12f), vec3<f32>(0.62f, (0.25f + (0.35f * _e621)), 0.3f), vec3((_e625 * 1.3f))) * ((_e630 * (0.26f - (0.16f * _e586))) + (_e634 * 0.35f))), vec3((_e569 * clamp((0.5f - (min(max((abs(_e596) - ((0.24f * (1f - (0.75f * _e598))) * (1f - (0.25f * _e586)))), max(-(_e606), (_e608 - (_e583 * 0.86f)))), (length(vec2<f32>(_e596, (_e613 - (_e583 * 0.93f)))) - (0.125f * _e569))) / (_e540 * _e638))), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_7134_ = (_e513 + 1i);
}
}
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e484 = (*a_1);
let _e485 = cos(_e484);
let _e486 = (*a_1);
let _e487 = sin(_e486);
return mat2x2<f32>(vec2<f32>(_e485, -(_e487)), vec2<f32>(_e487, _e485));
}
fn ppGap_f(rg: ptr<function, f32>) -> f32 {
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
let _e490 = (*rg);
param_15 = 0.36f;
param_16 = 0.3f;
param_17 = abs((fract((_e490 + 0.5f)) - 0.5f));
let _e495 = ppT_f((&param_15), (&param_16), (&param_17));
param_18 = 0.4f;
param_19 = 0.6f;
let _e496 = (*rg);
param_20 = _e496;
let _e497 = ppT_f((&param_18), (&param_19), (&param_20));
let _e501 = given.uOwn[7i];
return mix(1f, (_e495 * _e497), clamp(_e501, 0f, 1f));
}
fn ppWave_f(c_7: ptr<function, vec2<f32>>) -> f32 {
let _e484 = (*c_7);
let _e485 = ppRo;
let _e488 = ppFw;
let _e492 = given.uCue;
let _e495 = ((dot((_e484 - _e485.xz), _e488) - 8f) - ((1f - _e492) * 55f));
return exp(((-(_e495) * _e495) * 0.008f));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e484 = (*x_1);
let _e486 = (clamp(_e484, 0f, 1f) * 15f);
let _e488 = i32(floor(_e486));
let _e491 = given.uBands[_e488];
let _e496 = given.uBands[min((_e488 + 1i), 15i)];
return mix(_e491, _e496, fract(_e486));
}
fn pal_f(t_1: ptr<function, f32>, a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e488 = (*a_2);
let _e489 = (*b_2);
let _e490 = (*c_8);
let _e491 = (*t_1);
let _e493 = (*d);
return (_e488 + (_e489 * cos((((_e490 * _e491) + _e493) * 6.2831855f))));
}
fn ppBright_f(x_2: ptr<function, f32>) -> vec3<f32> {
var param_21: f32;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
let _e489 = (*x_2);
param_21 = _e489;
param_22 = vec3<f32>(0.6f, 0.45f, 0.42f);
param_23 = vec3<f32>(0.4f, 0.38f, 0.35f);
param_24 = vec3<f32>(1f, 1f, 1f);
param_25 = vec3<f32>(0f, 0.25f, 0.55f);
let _e490 = pal_f((&param_21), (&param_22), (&param_23), (&param_24), (&param_25));
return _e490;
}
fn ppHold_f(k_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e484 = (*k_1);
let _e486 = (*k_1)[0u];
let _e488 = (*k_1)[1u];
let _e490 = (*k_1)[2u];
return (_e484 / vec3(max(max(_e486, max(_e488, _e490)), 0.08f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_407_: bool;
var phi_414_: bool;
var phi_421_: bool;
let _e485 = (*uv)[0u];
let _e486 = (_e485 < 0f);
phi_407_ = _e486;
if !(_e486) {
let _e488 = (*uv)[0u];
phi_407_ = (_e488 > 1f);
}
let _e491 = phi_407_;
phi_414_ = _e491;
if !(_e491) {
let _e494 = (*uv)[1u];
phi_414_ = (_e494 < 0f);
}
let _e497 = phi_414_;
phi_421_ = _e497;
if !(_e497) {
let _e500 = (*uv)[1u];
phi_421_ = (_e500 > 1f);
}
let _e503 = phi_421_;
if _e503 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e504 = (*uv);
let _e505 = textureSample(uMapT, uMapS, _e504);
return _e505;
}
fn ppMap_f(c_9: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_26: vec2<f32>;
let _e485 = (*c_9);
let _e486 = ppRo;
let _e489 = ppRt;
let _e490 = ppFw;
(*c_9) = ((_e485 - _e486.xz) * mat2x2<f32>(_e489, _e490));
let _e498 = (*c_9)[0u];
let _e500 = (*c_9)[1u];
let _e506 = (*c_9)[1u];
param_26 = vec2<f32>((0.5f + (_e498 / (14f + (1.3f * max(_e500, 0f))))), (1f - (_e506 * 0.020833334f)));
let _e510 = piece_f((&param_26));
return _e510;
}
fn ppStall_f(id: ptr<function, vec2<f32>>) -> PpS {
var o: PpS;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var m: vec4<f32>;
var param_29: vec2<f32>;
var param_30: i32;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var d_1: vec2<f32>;
var phi_3927_: bool;
var phi_7083_: i32;
var phi_7085_: f32;
var phi_7087_: vec3<f32>;
var phi_7088_: vec3<f32>;
var phi_7089_: vec3<f32>;
var phi_7093_: vec3<f32>;
var phi_7094_: f32;
var phi_4214_: bool;
let _e502 = (*id);
param_27 = (_e502 + vec2<f32>(11.3f, 11.3f));
let _e504 = hash22_f((&param_27));
let _e505 = (*id);
param_28 = (_e505 + vec2<f32>(71.9f, 71.9f));
let _e507 = hash22_f((&param_28));
o.h = vec4<f32>(_e504.x, _e504.y, _e507.x, _e507.y);
let _e514 = (*id);
o.c = ((_e514 + vec2<f32>(0.5f, 0.5f)) * 3.9f);
let _e519 = (*id)[1u];
let _e528 = o.c[1u];
o.c[1u] = (_e528 + select(-0.22f, 0.22f, ((_e519 - (floor((_e519 / 2f)) * 2f)) < 0.5f)));
let _e531 = (*id)[0u];
let _e540 = o.c[0u];
o.c[0u] = (_e540 - (0.24f * ((_e531 - (floor((_e531 / 3f)) * 3f)) - 1f)));
let _e542 = o.h;
let _e546 = o.c;
o.c = (_e546 + ((_e542.zw - vec2<f32>(0.5f, 0.5f)) * 0.24f));
let _e550 = o.h[0u];
let _e554 = o.h[1u];
let _e559 = o.c;
let _e562 = (length((_e559 - vec2<f32>(-9f, 26f))) * 0.16129033f);
let _e565 = given.uOwn[7i];
let _e566 = clamp(_e565, 0f, 1f);
let _e567 = (_e566 > 0f);
phi_3927_ = _e567;
if _e567 {
let _e568 = o.h[1u];
phi_3927_ = (_e568 < (_e566 * 1.02f));
}
let _e572 = phi_3927_;
phi_7083_ = i32((fract(((_e550 * 5.3f) + _e554)) * 4.9f));
if _e572 {
let _e574 = floor((_e562 + 0.5f));
phi_7083_ = i32((_e574 - (floor((_e574 / 5f)) * 5f)));
}
let _e581 = phi_7083_;
let _e582 = o.c;
param_29 = _e582;
let _e583 = ppMap_f((&param_29));
m = _e583;
let _e584 = (_e581 < 4i);
if _e584 {
param_30 = _e581;
let _e585 = ppKind_f((&param_30));
phi_7085_ = _e585;
} else {
let _e587 = given.uLevel;
phi_7085_ = (0.4f * _e587);
}
let _e590 = phi_7085_;
let _e593 = m[3u];
let _e595 = ppG;
let _e598 = clamp(((0.65f * _e590) + ((0.9f * _e593) * _e595)), 0f, 1f);
if (_e581 == 0i) {
phi_7089_ = vec3<f32>(0.1f, 0.35f, 1f);
} else {
if (_e581 == 1i) {
phi_7088_ = vec3<f32>(1f, 0.12f, 0.2f);
} else {
if (_e581 == 2i) {
phi_7087_ = vec3<f32>(1f, 0.5f, 0.05f);
} else {
phi_7087_ = select(vec3<f32>(1f, 0.28f, 0.12f), vec3<f32>(0.1f, 0.8f, 0.35f), vec3((_e581 == 3i)));
}
let _e606 = phi_7087_;
phi_7088_ = _e606;
}
let _e608 = phi_7088_;
phi_7089_ = _e608;
}
let _e610 = phi_7089_;
if _e584 {
let _e613 = given.uKind[_e581];
param_31 = _e613;
let _e614 = ppHold_f((&param_31));
phi_7093_ = _e614;
} else {
phi_7093_ = _e610;
}
let _e616 = phi_7093_;
o.dye = mix(_e610, (_e616 * _e616), vec3((0.12f + (0.28f * _e598))));
let _e623 = o.dye;
let _e626 = o.h[2u];
param_32 = _e626;
let _e627 = ppBright_f((&param_32));
let _e630 = given.uOwn[4i];
o.dye = mix(mix(_e623, _e627, vec3((0.8f * clamp(_e630, 0f, 1f)))), vec3<f32>(1f, 0.76f, 0.5f), vec3((0.9f * clamp(-(_e630), 0f, 1f))));
let _e642 = o.h[3u];
param_33 = -0.15f;
param_34 = 0.25f;
let _e645 = o.h[3u];
param_35 = _e645;
let _e646 = ppT_f((&param_33), (&param_34), (&param_35));
let _e649 = given.uTime;
let _e651 = o.h[1u];
let _e660 = (*id)[1u];
param_36 = clamp((_e660 * 0.0625f), 0f, 1f);
let _e663 = band_f((&param_36));
let _e665 = ppG;
o.lamp = (((((0.3f + (0.5f * _e642)) * _e646) * (0.97f + (0.06f * sin(((_e649 * 0.7f) + (_e651 * 50f)))))) + (0.75f * _e598)) + ((0.35f * _e663) * _e665));
let _e670 = given.uCue;
let _e672 = o.c;
param_37 = _e672;
let _e673 = ppWave_f((&param_37));
let _e676 = given.uHits;
let _e678 = o.h[2u];
let _e682 = o.lamp;
o.lamp = (_e682 + (((1.6f * _e670) * _e673) + ((1.8f * _e676) * step(0.9f, _e678))));
let _e684 = o.h[0u];
let _e688 = given.uOwn[2i];
param_38 = (_e684 - 0.06f);
let _e693 = o.h[0u];
param_39 = _e693;
param_40 = (0.97f - (0.62f * clamp(-(_e688), 0f, 1f)));
let _e694 = ppT_f((&param_38), (&param_39), (&param_40));
phi_7094_ = _e694;
if _e567 {
param_41 = _e562;
let _e695 = ppGap_f((&param_41));
phi_7094_ = (_e694 * _e695);
}
let _e698 = phi_7094_;
o.w = ((1.66f * _e698) * (1f + (0.1f * clamp(_e688, 0f, 1f))));
let _e705 = o.h[1u];
o.e = (2.15f + (0.25f * _e705));
let _e709 = o.h[0u];
let _e715 = given.uOwn[5i];
o.hh = ((_e698 * (0.85f + (0.35f * _e709))) * ((1f + (1.1f * clamp(-(_e715), 0f, 1f))) - (0.65f * clamp(_e715, 0f, 1f))));
let _e725 = o.h[0u];
o.turn = (0.14f * (_e725 - 0.5f));
let _e729 = (*id);
let _e730 = (_e729 - vec2<f32>(1f, 5f));
d_1 = _e730;
if all((_e730 == vec2<f32>(0f, 0f))) {
let _e734 = given.uPhrase;
let _e736 = ppG;
let _e737 = ((0.3f * _e734) * _e736);
o.w = (1.75f * (0.5f + _e737));
o.hh = (1.7f - _e737);
o.e = 2f;
o.dye = vec3<f32>(1f, 0.95f, 0.86f);
let _e744 = given.uMic;
o.lamp = ((2.6f + (0.8f * _e734)) + (0.6f * _e744));
o.turn = 0.3f;
} else {
let _e748 = d_1[0u];
let _e751 = (abs((_e748 - 0.5f)) < 1f);
phi_4214_ = _e751;
if _e751 {
let _e753 = d_1[1u];
phi_4214_ = (abs((_e753 + 0.5f)) < 1f);
}
let _e758 = phi_4214_;
if _e758 {
o.w = 0f;
o.lamp = 0f;
}
}
let _e759 = o;
return _e759;
}
fn ppCell_f(k_2: ptr<function, i32>) -> vec2<f32> {
let _e484 = (*k_2);
let _e487 = (*k_2);
return vec2<f32>(f32((_e484 & 1i)), f32((_e487 >> u32(1i))));
}
fn ppPut_f(pic: ptr<function, vec4<f32>>, c_10: ptr<function, vec3<f32>>, cov: ptr<function, f32>) {
let _e487 = (*pic)[3u];
let _e488 = (*cov);
let _e490 = (*c_10);
let _e492 = (*pic);
let _e494 = (_e492.xyz + (_e490 * (_e487 * _e488)));
(*pic)[0u] = _e494.x;
(*pic)[1u] = _e494.y;
(*pic)[2u] = _e494.z;
let _e501 = (*cov);
let _e503 = (*pic)[3u];
(*pic)[3u] = (_e503 * (1f - _e501));
return;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
let _e489 = (*p_3);
let _e490 = floor(_e489);
let _e491 = (*p_3);
let _e492 = fract(_e491);
f = ((_e492 * _e492) * (vec2<f32>(3f, 3f) - (_e492 * 2f)));
param_42 = _e490;
let _e497 = hash21_f((&param_42));
param_43 = (_e490 + vec2<f32>(1f, 0f));
let _e499 = hash21_f((&param_43));
let _e501 = f[0u];
param_44 = (_e490 + vec2<f32>(0f, 1f));
let _e504 = hash21_f((&param_44));
param_45 = (_e490 + vec2<f32>(1f, 1f));
let _e506 = hash21_f((&param_45));
let _e507 = f[0u];
let _e510 = f[1u];
return mix(mix(_e497, _e499, _e501), mix(_e504, _e506, _e507), _e510);
}
fn ppStrawC_f(a_3: ptr<function, f32>, s: ptr<function, f32>, h_2: ptr<function, f32>) -> vec3<f32> {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
let _e488 = (*a_3);
let _e490 = (*s);
let _e492 = (*h_2);
param_46 = vec2<f32>((_e488 * 14f), ((_e490 * 3f) + (_e492 * 9f)));
let _e496 = noise_f((&param_46));
let _e497 = (*s);
let _e499 = (*a_3);
let _e501 = (*h_2);
param_47 = vec2<f32>((_e499 * 4f), (_e501 * 7f));
let _e504 = noise_f((&param_47));
let _e515 = (*h_2);
return ((mix(vec3<f32>(0.56f, 0.37f, 0.2f), vec3<f32>(1f, 0.76f, 0.47f), vec3((0.25f + (0.75f * _e496)))) * (0.72f + (0.3f * fract(((_e497 * 3.2f) + (0.25f * _e504)))))) * (0.85f + (0.25f * _e515)));
}
fn ppCanopy_f(pic_1: ptr<function, vec4<f32>>, id_1: ptr<function, vec2<f32>>, skyC_1: ptr<function, vec3<f32>>) {
var o_1: PpS;
var param_48: vec2<f32>;
var param_49: f32;
var a_4: vec3<f32>;
var d_2: vec3<f32>;
var ti: vec2<f32>;
var to: vec2<f32>;
var X: vec3<f32>;
var q_1: vec2<f32>;
var aq: vec2<f32>;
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
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec4<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var phi_4252_: bool;
var phi_7097_: f32;
var phi_7096_: f32;
var phi_7095_: i32;
var phi_7119_: f32;
var phi_7121_: f32;
var phi_7122_: f32;
var phi_7133_: f32;
var phi_7132_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var phi_7098_: f32;
var phi_7100_: f32;
var phi_7106_: vec3<f32>;
var phi_7102_: vec3<f32>;
var phi_7103_: vec3<f32>;
var phi_7107_: vec3<f32>;
var phi_7108_: f32;
var phi_7118_: f32;
var phi_7110_: vec3<f32>;
var phi_7111_: f32;
var phi_7109_: vec3<f32>;
var local_6: f32;
var local_7: f32;
let _e524 = ppRo;
let _e525 = (*id_1);
let _e527 = ((_e525 + vec2<f32>(0.5f, 0.5f)) * 3.9f);
let _e532 = (_e524 - vec3<f32>(_e527.x, _e527.y, 2.6f).xzy);
let _e533 = ppRd;
let _e534 = dot(_e532, _e533);
let _e536 = (*pic_1)[3u];
let _e537 = (_e536 < 0.01f);
phi_4252_ = _e537;
if !(_e537) {
phi_4252_ = ((dot(_e532, _e532) - (_e534 * _e534)) > 8.5f);
}
let _e544 = phi_4252_;
if _e544 {
return;
}
let _e545 = (*id_1);
param_48 = _e545;
let _e546 = ppStall_f((&param_48));
o_1 = _e546;
let _e548 = o_1.w;
if (_e548 < 0.05f) {
return;
}
let _e551 = o_1.turn;
param_49 = _e551;
let _e552 = rot_f((&param_49));
let _e553 = ppRo;
let _e556 = o_1.c[0u];
let _e558 = o_1.e;
let _e561 = o_1.c[1u];
let _e563 = (_e553 - vec3<f32>(_e556, _e558, _e561));
a_4 = _e563;
let _e564 = ppRd;
d_2 = _e564;
let _e566 = (_e552 * _e563.xz);
a_4[0u] = _e566.x;
a_4[2u] = _e566.y;
let _e572 = (_e552 * _e564.xz);
d_2[0u] = _e572.x;
d_2[2u] = _e572.y;
let _e577 = d_2;
let _e578 = _e577.xz;
let _e582 = (_e578 + (step(abs(_e578), vec2<f32>(0.001f, 0.001f)) * 0.002f));
d_2[0u] = _e582.x;
d_2[2u] = _e582.y;
let _e586 = o_1.hh;
let _e587 = o_1.w;
let _e588 = (_e586 / _e587);
let _e589 = o_1.w;
let _e591 = d_2;
let _e592 = _e591.xz;
let _e593 = sign(_e592);
let _e595 = a_4;
let _e596 = _e595.xz;
ti = (((_e593 * -(_e589)) - _e596) / _e592);
let _e599 = o_1.w;
to = (((_e593 * _e599) - _e596) / _e592);
let _e604 = ti[0u];
let _e606 = ti[1u];
let _e609 = to[0u];
let _e611 = to[1u];
let _e614 = a_4[1u];
let _e617 = d_2[1u];
phi_7097_ = max(_e604, _e606);
phi_7096_ = min(min(_e609, _e611), ((-0.32f - _e614) / min(_e617, -0.01f)));
phi_7095_ = 0i;
loop {
let _e622 = phi_7097_;
let _e624 = phi_7096_;
let _e626 = phi_7095_;
local = _e624;
local_1 = _e622;
local_2 = _e622;
local_3 = _e624;
local_4 = _e622;
local_5 = _e622;
if (_e626 < 4i) {
let _e630 = select(-1f, 1f, ((_e626 & 1i) == 0i));
let _e631 = (_e626 < 2i);
if _e631 {
let _e632 = a_4[0u];
phi_7119_ = _e632;
} else {
let _e633 = a_4[2u];
phi_7119_ = _e633;
}
let _e635 = phi_7119_;
if _e631 {
let _e637 = d_2[0u];
phi_7121_ = _e637;
} else {
let _e638 = d_2[2u];
phi_7121_ = _e638;
}
let _e640 = phi_7121_;
let _e642 = a_4[1u];
let _e643 = o_1.hh;
let _e647 = d_2[1u];
let _e649 = (_e647 + (_e588 * (_e630 * _e640)));
phi_7122_ = _e649;
if (abs(_e649) < 0.001f) {
phi_7122_ = -0.001f;
}
let _e653 = phi_7122_;
let _e655 = (-(((_e642 - _e643) + (_e588 * (_e630 * _e635)))) / _e653);
if (_e653 < 0f) {
phi_7133_ = max(_e622, _e655);
phi_7132_ = _e624;
} else {
phi_7133_ = _e622;
phi_7132_ = min(_e624, _e655);
}
let _e660 = phi_7133_;
let _e662 = phi_7132_;
local_6 = _e660;
local_7 = _e662;
continue;
} else {
break;
}
continuing {
let _e1074 = local_6;
phi_7097_ = _e1074;
let _e1077 = local_7;
phi_7096_ = _e1077;
phi_7095_ = (_e626 + 1i);
}
}
let _e664 = a_4;
let _e665 = o_1.w;
let _e666 = o_1.w;
let _e670 = (_e664 - vec3<f32>(_e665, -0.2f, (-0.12f - _e666)));
let _e671 = d_2;
let _e673 = -(dot(_e670, _e671));
let _e676 = length((_e670 + (_e671 * _e673)));
let _e677 = ppPx;
let _e679 = (0.05f + (_e673 * _e677));
let _e680 = (*pic_1)[3u];
let _e683 = o_1.lamp;
let _e685 = given.uKeys;
let _e703 = o_1.h[3u];
let _e706 = (*pic_1);
let _e708 = (_e706.xyz + ((((vec3<f32>(1f, 0.7f, 0.34f) * _e680) * (_e683 + _e685)) * ((2.5f * exp(((-(_e676) * _e676) / (_e679 * _e679)))) + (0.13f * max((exp((_e676 * -5f)) - 0.02f), 0f)))) * step(0.35f, _e703)));
(*pic_1)[0u] = _e708.x;
(*pic_1)[1u] = _e708.y;
(*pic_1)[2u] = _e708.z;
let _e716 = local;
let _e718 = local_1;
if (_e716 <= _e718) {
return;
}
let _e720 = ppPx;
let _e722 = local_2;
let _e723 = (_e722 * _e720);
let _e725 = local_3;
let _e727 = local_4;
let _e731 = clamp(((_e725 - _e727) / (2.2f * _e723)), 0f, 1f);
let _e732 = a_4;
let _e733 = d_2;
let _e735 = local_5;
let _e737 = (_e732 + (_e733 * _e735));
X = _e737;
let _e738 = _e737.xz;
let _e739 = o_1.w;
let _e741 = (_e738 / vec2(_e739));
q_1 = _e741;
aq = abs(_e741);
let _e744 = aq[0u];
let _e746 = aq[1u];
let _e747 = max(_e744, _e746);
let _e748 = aq[0u];
let _e749 = aq[1u];
if (_e748 > _e749) {
let _e752 = q_1[1u];
phi_7098_ = _e752;
} else {
let _e754 = q_1[0u];
phi_7098_ = _e754;
}
let _e756 = phi_7098_;
let _e759 = o_1.h[2u];
let _e762 = o_1.hh;
let _e764 = o_1.h[3u];
let _e768 = (_e737 - vec3<f32>((0.5f * (_e759 - 0.5f)), (0.36f * _e762), (0.5f * (_e764 - 0.5f))));
let _e770 = o_1.w;
let _e781 = o_1.h[1u];
let _e785 = given.uOwn[4i];
let _e788 = (clamp((0.5f + (sin(((_e756 * _e770) * 7f)) / ((7f * _e723) + 0.05f))), 0f, 1f) * max(step(0.6f, _e781), clamp(_e785, 0f, 1f)));
let _e790 = X[1u];
if (_e790 > 0.002f) {
let _e797 = o_1.h[0u];
let _e800 = aq[0u];
let _e801 = aq[1u];
param_50 = vec2<f32>(((((_e756 / max(_e747, 0.02f)) * 5f) + (_e797 * 30f)) + select(0f, 11f, (_e800 > _e801))), (_e747 * 2f));
let _e807 = noise_f((&param_50));
let _e809 = (0.85f + (0.3f * _e807));
let _e810 = o_1.lamp;
let _e815 = given.uTone;
let _e821 = o_1.dye;
let _e824 = mix(_e821, vec3<f32>(1f, 0.86f, 0.68f), vec3((0.75f * _e788)));
let _e827 = given.uOwn[1i];
let _e832 = ((((_e810 * _e809) * 0.6f) / pow((0.22f + dot(_e768, _e768)), (1.5f + (0.5f * _e815)))) * (1f - (0.88f * clamp(-(_e827), 0f, 1f))));
let _e844 = aq[0u];
let _e845 = aq[1u];
let _e848 = o_1.w;
param_51 = (0.05f + _e723);
param_52 = 0f;
param_53 = ((abs((_e844 - _e845)) * _e848) * 0.7f);
let _e851 = ppT_f((&param_51), (&param_52), (&param_53));
let _e857 = o_1.w;
param_54 = (0.03f + _e723);
param_55 = 0f;
param_56 = (abs((_e747 - 0.55f)) * _e857);
let _e859 = ppT_f((&param_54), (&param_55), (&param_56));
let _e865 = (*skyC_1);
let _e868 = ((((pow(_e824, vec3((1.5f + (1.3f * _e747)))) * _e832) + ((((vec3<f32>(1f, 0.75f, 0.42f) * _e824) * 0.35f) * _e832) * _e832)) * ((1f - (0.6f * _e851)) - (0.3f * _e859))) + (((vec3<f32>(0.12f, 0.12f, 0.12f) + (_e824 * 0.3f)) * _e865) * 0.3f));
let _e871 = given.uOwn[7i];
let _e873 = clamp(-(_e871), 0f, 1f);
let _e874 = (_e873 > 0f);
phi_7106_ = _e868;
if _e874 {
let _e875 = aq[0u];
let _e876 = aq[1u];
if (_e875 > _e876) {
let _e879 = q_1[1u];
phi_7100_ = _e879;
} else {
let _e881 = q_1[0u];
phi_7100_ = _e881;
}
let _e883 = phi_7100_;
param_57 = (_e883 * 4f);
param_58 = _e747;
let _e885 = o_1.h[2u];
param_59 = _e885;
let _e886 = ppStrawC_f((&param_57), (&param_58), (&param_59));
let _e888 = (*skyC_1);
let _e891 = o_1.lamp;
let _e893 = o_1.dye;
param_60 = vec2<f32>((_e756 * 22f), (_e747 * 5f));
let _e905 = noise_f((&param_60));
param_61 = 0.62f;
param_62 = 0.9f;
param_63 = _e905;
let _e906 = ppT_f((&param_61), (&param_62), (&param_63));
phi_7106_ = mix(_e868, (((_e886 * _e886) * (((_e888 * 0.9f) + vec3<f32>(0.02f, 0.02f, 0.02f)) + ((mix(vec3<f32>(1f, 0.6f, 0.25f), _e893, vec3<f32>(0.35f, 0.35f, 0.35f)) * (0.3f * _e891)) * (0.35f + (0.65f * _e747))))) + ((_e868 * 0.12f) * _e906)), vec3(_e873));
}
let _e912 = phi_7106_;
let _e915 = given.uOwn[6i];
let _e917 = clamp(-(_e915), 0f, 1f);
phi_7107_ = _e912;
if (_e917 > 0f) {
let _e919 = aq[0u];
let _e920 = aq[1u];
if (_e919 > _e920) {
let _e923 = q_1[0u];
phi_7102_ = vec3<f32>((_e588 * sign(_e923)), 1f, 0f);
} else {
let _e928 = q_1[1u];
phi_7102_ = vec3<f32>(0f, 1f, (_e588 * sign(_e928)));
}
let _e933 = phi_7102_;
if _e874 {
param_64 = (_e756 * 4f);
param_65 = _e747;
let _e936 = o_1.h[2u];
param_66 = _e936;
let _e937 = ppStrawC_f((&param_64), (&param_65), (&param_66));
phi_7103_ = mix(_e824, _e937, vec3(_e873));
} else {
phi_7103_ = _e824;
}
let _e941 = phi_7103_;
let _e947 = ppSun;
let _e952 = o_1.lamp;
let _e954 = o_1.dye;
phi_7107_ = mix(_e912, ((((mix(vec3(dot(_e941, vec3<f32>(0.3f, 0.5f, 0.2f))), _e941, vec3<f32>(0.8f, 0.8f, 0.8f)) * 0.7f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * (((vec3<f32>(1.21f, 1.1f, 0.935f) * clamp(dot(normalize(_e933), _e947), 0f, 1f)) + vec3<f32>(0.13f, 0.15f, 0.2f)) + (_e954 * (0.4f * _e952)))) * (0.9f + (0.12f * _e809))), vec3((_e917 * 0.94f)));
}
let _e965 = phi_7107_;
let _e966 = (*skyC_1);
let _e970 = aq[0u];
let _e971 = aq[1u];
if (_e970 > _e971) {
let _e974 = q_1[0u];
phi_7108_ = (1f + (0.4f * sign(_e974)));
} else {
let _e979 = q_1[1u];
phi_7108_ = (1f - (0.3f * sign(_e979)));
}
let _e984 = phi_7108_;
let _e990 = o_1.h;
param_67 = ((_e738 * 2.5f) + (_e990.xy * 20f));
let _e994 = noise_f((&param_67));
let _e998 = o_1.h[2u];
param_68 = 0.4f;
param_69 = 0.7f;
param_70 = (((0.3f * _e994) + (0.6f * _e747)) + (0.2f * _e998));
let _e1001 = ppT_f((&param_68), (&param_69), (&param_70));
phi_7111_ = _e731;
phi_7109_ = mix(_e965, ((vec3<f32>(0.7f, 0.78f, 0.9f) * ((_e966 * 2.2f) + vec3<f32>(0.05f, 0.05f, 0.05f))) * _e984), vec3(((0.97f * clamp(_e827, 0f, 1f)) * _e1001)));
} else {
let _e1005 = X[1u];
let _e1007 = (_e1005 * -3.125f);
let _e1009 = o_1.dye;
let _e1011 = vec3((0.75f * _e788));
let _e1012 = mix(_e1009, vec3<f32>(1f, 0.86f, 0.68f), _e1011);
let _e1014 = o_1.lamp;
let _e1019 = (*skyC_1);
let _e1022 = o_1.dye;
let _e1029 = given.uOwn[6i];
let _e1032 = vec3(clamp(-(_e1029), 0f, 1f));
let _e1033 = mix(((((_e1012 * _e1012) * _e1014) * (0.12f + (_e1005 * -0.5f))) + (_e1019 * 0.06f)), (((mix(_e1022, vec3<f32>(1f, 0.86f, 0.68f), _e1011) * 0.6f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * 0.75f), _e1032);
let _e1036 = given.uOwn[7i];
let _e1038 = clamp(-(_e1036), 0f, 1f);
phi_7118_ = _e731;
phi_7110_ = _e1033;
if (_e1038 > 0f) {
let _e1045 = o_1.h[0u];
param_71 = vec2<f32>((_e756 * 30f), (_e1045 * 40f));
let _e1048 = noise_f((&param_71));
param_72 = (_e1007 - 0.1f);
param_73 = (_e1007 + 0.1f);
param_74 = (0.15f + (0.9f * _e1048));
let _e1051 = ppT_f((&param_72), (&param_73), (&param_74));
let _e1054 = o_1.lamp;
phi_7118_ = (_e731 * mix(1f, _e1051, _e1038));
phi_7110_ = mix(_e1033, mix((vec3<f32>(0.12f, 0.075f, 0.03f) * (_e1054 + 0.4f)), vec3<f32>(0.6f, 0.45f, 0.24f), _e1032), vec3((_e1038 * 0.8f)));
}
let _e1062 = phi_7118_;
let _e1064 = phi_7110_;
phi_7111_ = _e1062;
phi_7109_ = _e1064;
}
let _e1066 = phi_7111_;
let _e1068 = phi_7109_;
let _e1069 = (*pic_1);
param_75 = _e1069;
param_76 = _e1068;
param_77 = _e1066;
ppPut_f((&param_75), (&param_76), (&param_77));
let _e1070 = param_75;
(*pic_1) = _e1070;
return;
}
fn ppNear_f(k_3: ptr<function, i32>) -> vec2<f32> {
var param_78: i32;
let _e485 = ppRd;
let _e488 = (*k_3);
param_78 = _e488;
let _e489 = ppCell_f((&param_78));
return abs((step(_e485.xz, vec2<f32>(0f, 0f)) - _e489));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e484 = (*n);
return fract((sin((_e484 * 127.1f)) * 43758.547f));
}
fn ppHour_f(day: ptr<function, vec3<f32>>, late: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e486 = (*day);
let _e487 = (*late);
let _e490 = given.uOwn[0i];
let _e495 = (*night);
return mix(mix(_e486, _e487, vec3(clamp(-(_e490), 0f, 1f))), _e495, vec3(clamp(_e490, 0f, 1f)));
}
fn ppEye_f(p_4: ptr<function, vec2<f32>>, high: ptr<function, f32>, pitch: ptr<function, f32>, f_1: ptr<function, f32>, yaw: ptr<function, f32>) {
var d_3: vec3<f32>;
let _e489 = (*p_4);
let _e490 = (*f_1);
d_3 = normalize(vec3<f32>(_e489.x, _e489.y, _e490));
let _e496 = d_3[1u];
let _e497 = (*pitch);
let _e501 = d_3[2u];
let _e502 = (*pitch);
let _e505 = ((_e496 * cos(_e497)) - (_e501 * sin(_e502)));
let _e506 = d_3[1u];
let _e507 = (*pitch);
let _e510 = d_3[2u];
let _e511 = (*pitch);
let _e514 = ((_e506 * sin(_e507)) + (_e510 * cos(_e511)));
d_3[1u] = _e505;
d_3[2u] = _e514;
let _e516 = (*yaw);
let _e518 = (*yaw);
ppRt = vec2<f32>(cos(_e516), sin(_e518));
let _e521 = (*yaw);
let _e524 = (*yaw);
ppFw = vec2<f32>(-(sin(_e521)), cos(_e524));
let _e527 = ppRt;
let _e529 = d_3[0u];
let _e531 = ppFw;
let _e532 = d_3[2u];
let _e534 = ((_e527 * _e529) + (_e531 * _e532));
let _e535 = d_3[1u];
ppRd = vec3<f32>(_e534.x, _e534.y, _e535).xzy;
let _e540 = (*high);
ppRo = vec3<f32>(0f, _e540, 0f);
let _e542 = (*f_1);
let _e545 = given.uRes[1u];
ppPx = (1f / (_e542 * _e545));
return;
}
fn ppMarket_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var wf: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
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
var pic_2: vec4<f32>;
var param_121: i32;
var param_122: vec4<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var o_2: PpS;
var param_126: i32;
var param_127: vec2<f32>;
var q_2: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var o_3: PpS;
var param_139: i32;
var param_140: vec2<f32>;
var q_3: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: vec3<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var by: vec3<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: i32;
var param_165: vec3<f32>;
var phi_7168_: vec3<f32>;
var phi_7139_: vec3<f32>;
var phi_7138_: vec3<f32>;
var phi_7140_: f32;
var phi_7170_: vec3<f32>;
var phi_7141_: i32;
var phi_7148_: vec3<f32>;
var phi_7146_: vec3<f32>;
var phi_7145_: vec3<f32>;
var phi_7143_: f32;
var phi_7142_: i32;
var phi_7181_: f32;
var local_8: f32;
var local_9: vec3<f32>;
var phi_7151_: vec3<f32>;
var phi_7149_: i32;
var local_10: vec3<f32>;
var phi_7157_: vec3<f32>;
var phi_7160_: vec3<f32>;
var phi_7173_: vec3<f32>;
var phi_7172_: vec3<f32>;
var phi_7171_: i32;
var phi_7174_: vec2<f32>;
var phi_6211_: bool;
var phi_7186_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: vec3<f32>;
let _e580 = given.uOwn[3i];
let _e582 = clamp(-(_e580), 0f, 1f);
let _e585 = clamp(_e580, 0f, 1f);
let _e587 = ((0.36f + (0.95f * _e582)) - (0.14f * _e585));
let _e592 = (*p_5);
param_79 = _e592;
param_80 = ((11f + (6f * _e582)) - (5.4f * _e585));
param_81 = _e587;
param_82 = 0.8f;
param_83 = 0.45f;
ppEye_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
let _e593 = ppFw;
let _e596 = ppRt;
let _e599 = ppRo;
let _e601 = (_e599.xz + (((_e593 * 16f) * _e582) + (_e596 * 1.4f)));
ppRo[0u] = _e601.x;
ppRo[2u] = _e601.y;
param_84 = vec3<f32>(0.004f, 0.018f, 0.085f);
param_85 = vec3<f32>(0.1f, 0.17f, 0.4f);
param_86 = vec3<f32>(0.002f, 0.004f, 0.014f);
let _e606 = ppHour_f((&param_84), (&param_85), (&param_86));
param_87 = vec3<f32>(0.04f, 0.085f, 0.21f);
param_88 = vec3<f32>(0.8f, 0.36f, 0.16f);
param_89 = vec3<f32>(0.012f, 0.016f, 0.04f);
let _e607 = ppHour_f((&param_87), (&param_88), (&param_89));
param_90 = vec3<f32>(0.2f, 0.075f, 0.02f);
param_91 = vec3<f32>(0.9f, 0.4f, 0.1f);
param_92 = vec3<f32>(0.03f, 0.012f, 0.004f);
let _e608 = ppHour_f((&param_90), (&param_91), (&param_92));
let _e611 = given.uOwn[6i];
let _e613 = clamp(-(_e611), 0f, 1f);
let _e614 = (_e613 > 0f);
phi_7168_ = _e608;
phi_7139_ = _e607;
phi_7138_ = _e606;
if _e614 {
let _e615 = vec3(_e613);
phi_7168_ = (_e608 * (1f - _e613));
phi_7139_ = mix(_e607, vec3<f32>(0.62f, 0.6f, 0.54f), _e615);
phi_7138_ = mix(_e606, vec3<f32>(0.3f, 0.5f, 0.85f), _e615);
}
let _e621 = phi_7168_;
let _e623 = phi_7139_;
let _e625 = phi_7138_;
let _e628 = ((_e625 * 1.2f) + (_e623 * 0.5f));
let _e631 = given.uOwn[0i];
ppSun = normalize((vec3<f32>(-0.55f, 1f, -0.45f) + (vec3<f32>(0.7f, -0.35f, 0.2f) * clamp(-(_e631), 0f, 1f))));
let _e637 = ppRd;
let _e639 = ppFw;
let _e642 = (62f / max(dot(_e637.xz, _e639), 0.05f));
let _e644 = ppRo[1u];
let _e646 = ppRd[1u];
let _e648 = (_e644 + (_e646 * _e642));
let _e649 = ppRo[1u];
let _e656 = (*p_5)[0u];
let _e663 = ((62f * _e656) / (((0.8f * tan((_e587 - atan((_e649 * 0.016129032f))))) * sin(_e587)) + (0.8f * cos(_e587))));
let _e664 = ppRd[1u];
if (_e664 < -0.002f) {
let _e666 = ppRo[1u];
let _e668 = ppRd[1u];
phi_7140_ = (-(_e666) / _e668);
} else {
phi_7140_ = 10000f;
}
let _e671 = phi_7140_;
if (_e671 > _e642) {
let _e673 = ppRd[1u];
let _e674 = ppRd;
let _e678 = (_e673 / max(length(_e674.xz), 0.05f));
param_93 = 0f;
param_94 = 0.26f;
param_95 = _e678;
let _e679 = ppT_f((&param_93), (&param_94), (&param_95));
let _e682 = max(_e678, 0f);
let _e688 = (*p_5)[0u];
param_96 = vec2<f32>((_e688 * 3f), (_e678 * 24f));
let _e692 = noise_f((&param_96));
let _e697 = floor((_e663 * 0.14285715f));
param_97 = (_e697 + 5f);
let _e699 = hash11_f((&param_97));
param_98 = (_e697 + 2f);
let _e702 = hash11_f((&param_98));
param_99 = floor(((_e663 * 0.3846154f) + 0.4f));
let _e708 = hash11_f((&param_99));
let _e714 = vec2<f32>((_e663 * 0.7692308f), (_e648 * 0.4761905f));
wf = abs((fract(_e714) - vec2<f32>(0.5f, 0.5f)));
let _e718 = ppPx;
let _e720 = ((_e642 * _e718) * 0.6f);
param_100 = (0.16f + _e720);
param_101 = (0.16f - _e720);
let _e724 = wf[0u];
param_102 = _e724;
let _e725 = ppT_f((&param_100), (&param_101), (&param_102));
param_103 = (0.28f + _e720);
param_104 = (0.28f - _e720);
let _e729 = wf[1u];
param_105 = _e729;
let _e730 = ppT_f((&param_103), (&param_104), (&param_105));
param_106 = (floor(_e714) + vec2<f32>(3f, 3f));
let _e734 = hash21_f((&param_106));
param_107 = 0.72f;
param_108 = 0.95f;
param_109 = _e734;
let _e735 = ppT_f((&param_107), (&param_108), (&param_109));
let _e738 = (((_e725 * _e730) * _e735) * step(4.2f, _e648));
param_110 = 2.9f;
param_111 = 2.5f;
param_112 = _e648;
let _e739 = ppT_f((&param_110), (&param_111), (&param_112));
let _e740 = (_e663 * 0.43478262f);
param_113 = 0.44f;
param_114 = 0.38f;
param_115 = abs((fract(_e740) - 0.5f));
let _e744 = ppT_f((&param_113), (&param_114), (&param_115));
param_116 = (floor(_e740) + 70f);
let _e748 = hash11_f((&param_116));
param_117 = 0.35f;
param_118 = 1.2f;
param_119 = _e748;
let _e749 = ppT_f((&param_117), (&param_118), (&param_119));
let _e750 = ((_e739 * _e744) * _e749);
let _e757 = given.uLow;
let _e763 = (((_e623 * 0.05f) + (_e625 * 0.25f)) + (vec3<f32>(1f, 0.5f, 0.17f) * ((0.4f * _e738) + ((0.5f * _e750) * (1f + (0.5f * _e757))))));
phi_7170_ = _e763;
if _e614 {
param_120 = (_e697 + 9f);
let _e765 = hash11_f((&param_120));
phi_7170_ = mix(_e763, (mix(vec3<f32>(0.4f, 0.25f, 0.16f), vec3<f32>(0.55f, 0.44f, 0.32f), vec3(_e765)) * (1f - (0.6f * max(_e738, _e750)))), vec3(_e613));
}
let _e775 = phi_7170_;
let _e777 = ppPx;
phi_7173_ = mix(((mix(_e623, _e625, vec3(_e679)) + (_e621 * exp((_e682 * -15f)))) * (0.85f + (0.3f * _e692))), _e775, vec3(clamp((0.5f + ((((7f + ((10f * _e699) * _e702)) + (2.5f * step(0.6f, _e708))) - _e648) / (_e642 * _e777))), 0f, 1f)));
} else {
let _e784 = ppRo;
let _e786 = ppRd;
let _e789 = (_e784.xz + (_e786.xz * _e671));
let _e790 = ppPx;
pic_2 = vec4<f32>(0f, 0f, 0f, 1f);
let _e792 = ppRo[1u];
let _e794 = ppRd[1u];
let _e796 = ppRo;
let _e798 = ppRd;
phi_7141_ = 0i;
loop {
let _e806 = phi_7141_;
if (_e806 < 4i) {
param_121 = _e806;
let _e808 = ppNear_f((&param_121));
let _e810 = pic_2;
param_122 = _e810;
param_123 = (floor((((_e796.xz + (_e798.xz * ((2.5f - _e792) / _e794))) * vec2<f32>(0.25641024f, 0.25641024f)) - vec2<f32>(0.5f, 0.5f))) + _e808);
param_124 = _e628;
ppCanopy_f((&param_122), (&param_123), (&param_124));
let _e811 = param_122;
pic_2 = _e811;
continue;
} else {
break;
}
continuing {
phi_7141_ = (_e806 + 1i);
}
}
let _e814 = pic_2[3u];
phi_7160_ = vec3<f32>(0f, 0f, 0f);
if (_e814 > 0.01f) {
let _e818 = given.uOwn[1i];
let _e821 = mix(vec3<f32>(0.075f, 0.06f, 0.06f), vec3<f32>(0.5f, 0.53f, 0.6f), vec3(clamp(_e818, 0f, 1f)));
let _e824 = given.uOwn[2i];
let _e829 = (_e628 * (0.7f + (2f * clamp(-(_e824), 0f, 1f))));
let _e830 = ppSun;
let _e833 = ppSun[1u];
phi_7148_ = _e821;
phi_7146_ = _e829;
if _e614 {
param_125 = (_e789 * 3f);
let _e838 = noise_f((&param_125));
phi_7148_ = mix(_e821, (vec3<f32>(0.5f, 0.44f, 0.36f) * (0.9f + (0.12f * _e838))), vec3((_e613 * (1f - (0.6f * clamp(-(_e818), 0f, 1f))))));
phi_7146_ = (_e829 + (vec3<f32>(0.35f, 0.32f, 0.26f) * _e613));
}
let _e852 = phi_7148_;
let _e854 = phi_7146_;
phi_7145_ = _e854;
phi_7143_ = 0f;
phi_7142_ = 0i;
loop {
let _e859 = phi_7145_;
let _e861 = phi_7143_;
let _e863 = phi_7142_;
local_8 = _e861;
local_9 = _e859;
if (_e863 < 4i) {
param_126 = _e863;
let _e865 = ppCell_f((&param_126));
param_127 = (floor(((_e789 * vec2<f32>(0.25641024f, 0.25641024f)) - vec2<f32>(0.5f, 0.5f))) + _e865);
let _e867 = ppStall_f((&param_127));
o_2 = _e867;
let _e869 = o_2.turn;
param_128 = _e869;
let _e870 = rot_f((&param_128));
let _e872 = o_2.c;
q_2 = (_e870 * (_e789 - _e872));
let _e876 = q_2[0u];
let _e879 = q_2[1u];
let _e881 = max(abs(_e876), abs(_e879));
let _e883 = o_2.w;
let _e885 = max((_e881 - _e883), 0f);
let _e887 = o_2.dye;
let _e890 = o_2.lamp;
param_129 = 1.7f;
param_130 = 0.2f;
param_131 = _e881;
let _e896 = ppT_f((&param_129), (&param_130), (&param_131));
let _e904 = o_2.w;
local_12 = (_e859 + (((((mix(_e887, vec3<f32>(1f, 0.68f, 0.34f), vec3<f32>(0.55f, 0.55f, 0.55f)) * _e890) * ((0.22f * exp((_e885 * -2f))) + (2.2f * _e896))) * (1f + clamp(-(_e818), 0f, 1f))) * step(0.05f, _e904)) * (1f - (0.8f * _e613))));
phi_7181_ = _e861;
if _e614 {
let _e911 = o_2.turn;
param_132 = _e911;
let _e912 = rot_f((&param_132));
let _e915 = o_2.c;
q_2 = abs((_e912 * ((_e789 + (((_e830.xz / vec2(_e833)) * 2.4f) * 0.6f)) - _e915)));
let _e919 = o_2.w;
let _e920 = q_2[0u];
let _e921 = q_2[1u];
phi_7181_ = max(_e861, clamp((0.5f + ((_e919 - max(_e920, _e921)) / (0.1f + (_e671 * _e790)))), 0f, 1f));
}
let _e930 = phi_7181_;
local_13 = _e930;
continue;
} else {
break;
}
continuing {
let _e1157 = local_12;
phi_7145_ = _e1157;
let _e1160 = local_13;
phi_7143_ = _e1160;
phi_7142_ = (_e863 + 1i);
}
}
let _e934 = local_8;
let _e938 = local_9;
let _e939 = (_e938 * (1f - ((0.72f * _e613) * _e934)));
let _e940 = (_e852 * _e939);
let _e941 = clamp(_e611, 0f, 1f);
phi_7157_ = _e940;
if (_e941 > 0f) {
param_133 = (_e789 * vec2<f32>(3f, 2f));
let _e944 = noise_f((&param_133));
param_134 = ((_e789 * 2.3f) + vec2<f32>(9f, 9f));
let _e947 = noise_f((&param_134));
let _e950 = ppRd;
let _e952 = ppRd[1u];
let _e960 = ((_e789 + ((_e950.xz / vec2(max(-(_e952), 0.06f))) * 2.3f)) + ((vec2<f32>(_e944, _e947) - vec2<f32>(0.5f, 0.5f)) * 0.9f));
param_135 = (_e789 * 0.5f);
let _e965 = noise_f((&param_135));
param_136 = 0.2f;
param_137 = 0.5f;
param_138 = (_e965 + (0.35f * _e941));
let _e968 = ppT_f((&param_136), (&param_137), (&param_138));
phi_7151_ = vec3<f32>(0f, 0f, 0f);
phi_7149_ = 0i;
loop {
let _e970 = phi_7151_;
let _e972 = phi_7149_;
local_10 = _e970;
if (_e972 < 4i) {
param_139 = _e972;
let _e974 = ppCell_f((&param_139));
param_140 = (floor(((_e960 * vec2<f32>(0.25641024f, 0.25641024f)) - vec2<f32>(0.5f, 0.5f))) + _e974);
let _e976 = ppStall_f((&param_140));
o_3 = _e976;
let _e978 = o_3.turn;
param_141 = _e978;
let _e979 = rot_f((&param_141));
let _e981 = o_3.c;
q_3 = abs((_e979 * (_e960 - _e981)));
let _e986 = o_3.dye;
let _e987 = o_3.dye;
let _e990 = o_3.lamp;
let _e993 = o_3.w;
let _e995 = o_3.w;
let _e998 = q_3[0u];
let _e1000 = q_3[1u];
param_142 = (_e993 + 0.2f);
param_143 = (_e995 - 0.9f);
param_144 = max(_e998, _e1000);
let _e1002 = ppT_f((&param_142), (&param_143), (&param_144));
let _e1004 = o_3.w;
local_14 = (_e970 + ((((_e986 * _e987) * _e990) * _e1002) * step(0.05f, _e1004)));
continue;
} else {
break;
}
continuing {
let _e1167 = local_14;
phi_7151_ = _e1167;
phi_7149_ = (_e972 + 1i);
}
}
let _e1014 = local_10;
let _e1017 = ppRd[1u];
phi_7157_ = ((_e940 * (1f - (0.45f * _e941))) + (((_e1014 * 0.32f) + ((_e623 * 0.25f) * pow((1f - clamp(-(_e1017), 0f, 1f)), 3f))) * (_e941 * _e968)));
}
let _e1027 = phi_7157_;
param_145 = _e1027;
param_146 = _e939;
param_147 = _e628;
param_148 = _e671;
ppPeople_f((&param_145), (&param_146), (&param_147), (&param_148));
let _e1028 = param_145;
phi_7160_ = _e1028;
}
let _e1030 = phi_7160_;
let _e1031 = pic_2;
let _e1033 = pic_2[3u];
let _e1039 = given.uSpace;
param_149 = 25f;
param_150 = 80f;
param_151 = _e671;
let _e1042 = ppT_f((&param_149), (&param_150), (&param_151));
phi_7173_ = mix((_e1031.xyz + (_e1030 * _e1033)), ((_e623 * 0.25f) + vec3<f32>(0.05f, 0.025f, 0.01f)), vec3(((0.35f + (0.5f * _e1039)) * _e1042)));
}
let _e1047 = phi_7173_;
phi_7172_ = _e1047;
phi_7171_ = 0i;
loop {
let _e1049 = phi_7172_;
let _e1051 = phi_7171_;
local_11 = _e1049;
if (_e1051 < 3i) {
if (_e1051 == 0i) {
phi_7174_ = vec2<f32>(-7.4f, 21.5f);
} else {
phi_7174_ = select(vec2<f32>(5.6f, 29.5f), vec2<f32>(-3f, 37f), vec2((_e1051 == 1i)));
}
let _e1058 = phi_7174_;
param_152 = _e1058;
let _e1059 = ppBy_f((&param_152));
by = _e1059;
let _e1061 = by[1u];
let _e1062 = (_e1061 - 2.6f);
let _e1064 = by[0u];
let _e1067 = (0.35f + (0.3f * max(_e1062, 0f)));
let _e1069 = by[2u];
let _e1074 = (((_e1069 < 0f) || (_e1062 < 0f)) || (_e1062 > 8f));
phi_6211_ = _e1074;
if !(_e1074) {
phi_6211_ = (abs(_e1064) > (1.5f + (0.6f * _e1062)));
}
let _e1081 = phi_6211_;
if _e1081 {
phi_7186_ = _e1049;
continue;
}
let _e1085 = given.uTime;
let _e1088 = f32(_e1051);
let _e1095 = (_e1064 + (((0.25f * _e1062) * sin((((0.5f * _e1062) - (_e1085 * 0.3f)) + (_e1088 * 2f)))) + (0.22f * _e1062)));
param_153 = vec2<f32>(((_e1095 * 1.3f) + (_e1088 * 9f)), ((_e1062 * 0.8f) - (_e1085 * 0.55f)));
let _e1103 = noise_f((&param_153));
param_154 = (vec2<f32>(_e1095, (_e1062 - (_e1085 * 0.4f))) * 3f);
let _e1109 = noise_f((&param_154));
param_155 = 0.15f;
param_156 = 0.75f;
param_157 = ((_e1103 * 0.75f) + (_e1109 * 0.25f));
let _e1117 = ppT_f((&param_155), (&param_156), (&param_157));
param_158 = 0f;
param_159 = 0.8f;
param_160 = _e1062;
let _e1119 = ppT_f((&param_158), (&param_159), (&param_160));
param_161 = 8f;
param_162 = 1.5f;
param_163 = _e1062;
let _e1121 = ppT_f((&param_161), (&param_162), (&param_163));
param_164 = 2i;
let _e1123 = ppKind_f((&param_164));
let _e1133 = given.uLevel;
phi_7186_ = mix(_e1049, ((_e628 * 1.6f) + ((vec3<f32>(0.6f, 0.36f, 0.17f) * exp(((2.6f - _e1061) * 0.5f))) * (0.6f + (0.6f * _e1133)))), vec3(((((exp(((-(_e1095) * _e1095) / (_e1067 * _e1067))) * _e1117) * _e1119) * _e1121) * (0.55f + (0.3f * _e1123)))));
continue;
} else {
break;
}
continuing {
let _e1141 = phi_7186_;
phi_7172_ = _e1141;
phi_7171_ = (_e1051 + 1i);
}
}
let _e1144 = local_11;
param_165 = (_e1144 * 1.5f);
let _e1146 = screenOf_f((&param_165));
return _e1146;
}
fn ppDye_f(k_4: ptr<function, i32>) -> vec3<f32> {
let _e485 = (*k_4);
let _e488 = table_0[clamp(_e485, 0i, 5i)];
return _e488;
}
fn ppH_f(id_2: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_166: vec2<f32>;
var param_167: vec2<f32>;
let _e486 = (*id_2);
param_166 = (_e486 + vec2<f32>(3.1f, 3.1f));
let _e488 = hash22_f((&param_166));
let _e489 = (*id_2);
param_167 = (_e489 + vec2<f32>(41.7f, 41.7f));
let _e491 = hash22_f((&param_167));
return vec4<f32>(_e488.x, _e488.y, _e491.x, _e491.y);
}
fn ppParasol_f(id_3: ptr<function, vec2<f32>>) -> PpP {
var o_4: PpP;
var param_168: vec2<f32>;
var m_1: vec4<f32>;
var param_169: vec2<f32>;
var param_170: i32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var phi_938_: bool;
var phi_6932_: f32;
var phi_6936_: f32;
var phi_6935_: f32;
var phi_6933_: f32;
let _e494 = (*id_3);
param_168 = _e494;
let _e495 = ppH_f((&param_168));
o_4.h = _e495;
let _e497 = (*id_3);
let _e499 = o_4.h;
o_4.c = (((_e497 + vec2<f32>(0.5f, 0.5f)) + ((_e499.xy - vec2<f32>(0.5f, 0.5f)) * 0.2f)) * 3.3f);
let _e508 = o_4.h[0u];
let _e512 = o_4.h[3u];
o_4.k = i32((fract(((_e508 * 7.7f) + _e512)) * 6.4f));
let _e518 = o_4.c;
let _e521 = (length((_e518 - vec2<f32>(-12f, 14f))) * 0.18518518f);
let _e524 = given.uOwn[7i];
let _e525 = clamp(_e524, 0f, 1f);
let _e526 = (_e525 > 0f);
phi_938_ = _e526;
if _e526 {
let _e529 = o_4.h[1u];
phi_938_ = (_e529 < (_e525 * 1.02f));
}
let _e533 = phi_938_;
if _e533 {
let _e535 = floor((_e521 + 0.5f));
o_4.k = i32((_e535 - (floor((_e535 / 5f)) * 5f)));
}
let _e541 = o_4.c;
param_169 = _e541;
let _e542 = ppMap_f((&param_169));
m_1 = _e542;
let _e543 = o_4.k;
if (_e543 < 4i) {
let _e545 = o_4.k;
param_170 = _e545;
let _e546 = ppKind_f((&param_170));
phi_6932_ = (0.65f * _e546);
} else {
phi_6932_ = 0f;
}
let _e549 = phi_6932_;
let _e551 = m_1[3u];
let _e553 = ppG;
o_4.lit = clamp((_e549 + ((0.9f * _e551) * _e553)), 0f, 1f);
let _e560 = o_4.h[2u];
let _e564 = given.uOwn[2i];
let _e569 = clamp(_e564, 0f, 1f);
param_171 = (_e560 - 0.04f);
let _e572 = o_4.h[2u];
param_172 = _e572;
param_173 = ((0.88f - (0.75f * clamp(-(_e564), 0f, 1f))) + (0.2f * _e569));
let _e573 = ppT_f((&param_171), (&param_172), (&param_173));
let _e575 = (*id_3)[1u];
let _e577 = (_e573 * step(_e575, 5.5f));
phi_6936_ = _e577;
if _e526 {
param_174 = _e521;
let _e578 = ppGap_f((&param_174));
phi_6936_ = (_e577 * _e578);
}
let _e581 = phi_6936_;
let _e583 = (*id_3)[0u];
let _e584 = (_e583 + 2f);
phi_6935_ = _e581;
if ((_e584 - (floor((_e584 / 7f)) * 7f)) < 0.5f) {
phi_6935_ = 0f;
}
let _e591 = phi_6935_;
let _e592 = o_4.c;
let _e596 = given.uHits;
let _e597 = (1f - _e596);
let _e599 = (length((_e592 - vec2<f32>(0.5f, 7.5f))) - (_e597 * 16f));
let _e600 = o_4.h[3u];
let _e606 = max(step(0.8f, _e600), exp(((-(_e599) * _e599) * 0.15f)));
let _e607 = o_4.k;
if (_e607 < 4i) {
let _e609 = o_4.lit;
phi_6933_ = mix(0.66f, 1f, _e609);
} else {
phi_6933_ = 0.95f;
}
let _e612 = phi_6933_;
let _e617 = min((_e612 + (((_e606 * 1.4f) * _e596) * _e597)), 1.12f);
let _e618 = o_4.h[2u];
let _e625 = (*id_3)[1u];
param_175 = clamp((_e625 * 0.125f), 0f, 1f);
let _e628 = band_f((&param_175));
let _e630 = ppG;
o_4.R = (((((1.42f * (0.86f + (0.22f * _e618))) * (0.5f + (0.5f * _e617))) * (0.97f + ((0.09f * _e628) * _e630))) * (1f + (0.14f * _e569))) * _e591);
let _e639 = o_4.R;
let _e645 = given.uOwn[5i];
o_4.hh = (_e639 * clamp((((0.36f + (0.5f * (1f - _e617))) + (0.4f * clamp(-(_e645), 0f, 1f))) - (0.22f * clamp(_e645, 0f, 1f))), 0.12f, 0.95f));
let _e658 = o_4.h[1u];
o_4.high = ((2.25f - (0.1f * _e658)) * mix(0.3f, 1f, _e591));
o_4.hit = (_e606 * _e596);
let _e666 = o_4;
return _e666;
}
fn ppPost_f(c_11: ptr<function, vec2<f32>>, thick: ptr<function, f32>, high_1: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var b_3: vec3<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
let _e492 = (*c_11);
param_176 = _e492;
let _e493 = ppBy_f((&param_176));
b_3 = _e493;
let _e494 = (*thick);
let _e496 = b_3[0u];
let _e498 = b_3[1u];
let _e499 = (*high_1);
let _e501 = (*thick);
let _e507 = (*px);
let _e511 = (*px);
param_177 = -(_e511);
param_178 = 0f;
let _e513 = b_3[1u];
param_179 = _e513;
let _e514 = ppT_f((&param_177), (&param_178), (&param_179));
return (clamp((0.5f + ((_e494 - length(vec2<f32>(_e496, max(((_e498 - _e499) + _e501), 0f)))) / _e507)), 0f, 1f) * _e514);
}
fn ppDome_f(pic_3: ptr<function, vec4<f32>>, o_5: ptr<function, PpP>, sunC: ptr<function, vec3<f32>>, skyC_2: ptr<function, vec3<f32>>) {
var lean: vec2<f32>;
var param_180: vec2<f32>;
var n_1: vec3<f32>;
var N: vec3<f32>;
var param_181: vec2<f32>;
var param_182: i32;
var m_2: vec4<f32>;
var param_183: vec2<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: i32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: vec3<f32>;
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
var param_207: vec2<f32>;
var param_208: vec4<f32>;
var param_209: vec3<f32>;
var param_210: f32;
var phi_6967_: f32;
var phi_6938_: f32;
var phi_6937_: vec3<f32>;
var phi_6939_: vec3<f32>;
var phi_6942_: vec3<f32>;
var phi_6943_: f32;
var phi_6944_: f32;
var phi_6945_: f32;
var phi_6949_: vec3<f32>;
var phi_6954_: vec3<f32>;
var phi_6974_: vec3<f32>;
var phi_6972_: f32;
var phi_6975_: vec3<f32>;
let _e523 = given.uTime;
let _e527 = (*o_5).c[0u];
let _e532 = (*o_5).c[1u];
let _e539 = (*o_5).h[0u];
let _e546 = (*o_5).h;
let _e553 = given.uCue;
let _e558 = (*o_5).c;
param_180 = _e558;
let _e559 = ppWave_f((&param_180));
lean = ((((_e546.xy - vec2<f32>(0.5f, 0.5f)) * 0.3f) + (vec2<f32>(0.03f, 0.015f) * (sin((((_e523 * 0.43f) + (_e527 * 0.16f)) + (_e532 * 0.1f))) + (0.5f * sin(((_e523 * 1.1f) + (_e539 * 40f))))))) + (((vec2<f32>(1.68f, 0.8f) * _e553) * (1f - _e553)) * _e559));
let _e562 = (*o_5).c[0u];
let _e564 = (*o_5).high;
let _e565 = (*o_5).c[1u];
let _e566 = vec3<f32>(_e562, _e564, _e565);
let _e568 = lean[0u];
let _e570 = lean[1u];
let _e572 = normalize(vec3<f32>(_e568, 1f, _e570));
n_1 = _e572;
let _e574 = (*o_5).R;
let _e575 = (*o_5).R;
let _e578 = (*o_5).hh;
let _e579 = (*o_5).hh;
let _e582 = (*o_5).hh;
let _e584 = (((_e574 * _e575) + (_e578 * _e579)) / (2f * _e582));
let _e585 = ppRo;
let _e587 = (*o_5).hh;
let _e590 = ((_e585 - _e566) - (_e572 * (_e587 - _e584)));
let _e591 = ppRd;
let _e592 = dot(_e590, _e591);
let _e595 = (dot(_e590, _e590) - (_e592 * _e592));
let _e597 = ((_e584 * _e584) - _e595);
let _e599 = ppPx;
let _e600 = (-(_e592) * _e599);
if (_e597 <= 0f) {
return;
}
let _e602 = ppRo;
let _e603 = ppRd;
let _e604 = sqrt(_e597);
let _e608 = ((_e602 - (_e603 * (_e592 + _e604))) - _e566);
let _e609 = dot(_e608, _e572);
phi_6967_ = 0f;
phi_6938_ = _e609;
phi_6937_ = _e608;
if (_e609 < 0f) {
let _e611 = ppRd;
let _e614 = (_e608 + ((_e611 * 2f) * _e604));
let _e615 = dot(_e614, _e572);
if (_e615 < 0f) {
return;
}
phi_6967_ = 1f;
phi_6938_ = _e615;
phi_6937_ = _e614;
}
let _e618 = phi_6967_;
let _e620 = phi_6938_;
let _e622 = phi_6937_;
let _e623 = (*o_5).hh;
let _e628 = ((_e622 - (_e572 * (_e623 - _e584))) / vec3(_e584));
N = _e628;
let _e630 = (_e622 - (_e572 * _e620));
let _e632 = n_1[1u];
let _e634 = n_1[0u];
let _e637 = normalize(vec3<f32>(_e632, -(_e634), 0f));
let _e639 = length(_e630);
let _e647 = (*o_5).h[1u];
let _e648 = ((atan2(dot(_e630, cross(_e572, _e637)), (dot(_e630, _e637) + 0.00001f)) * 0.15915494f) + _e647);
let _e649 = (_e648 * 8f);
let _e651 = (fract(_e649) - 0.5f);
let _e654 = max(length(cross(_e628, _e572)), 0.12f);
let _e655 = (*o_5).hh;
let _e661 = (*o_5).h[0u];
param_181 = vec2<f32>((_e648 * 56f), (_e661 * 30f));
let _e664 = noise_f((&param_181));
let _e669 = given.uOwn[7i];
let _e671 = clamp(-(_e669), 0f, 1f);
let _e675 = ((_e620 - (_e655 * mix((0.17f * (1f - ((4f * _e651) * _e651))), (-0.05f + (0.3f * _e664)), _e671))) / _e654);
let _e687 = N;
let _e692 = (1f - _e671);
N = normalize((_e687 + (((((cross((_e630 / vec3(max(_e639, 0.0001f))), _e572) * _e651) * 0.7853982f) * 1.8f) * _e654) * _e692)));
let _e697 = (0.5f - abs(_e651));
let _e700 = ((_e697 * 0.7853982f) * _e639);
let _e701 = (*o_5).R;
let _e702 = (_e639 / _e701);
let _e703 = (*o_5).R;
let _e704 = (_e600 / _e703);
let _e706 = (*o_5).k;
param_182 = _e706;
let _e707 = ppDye_f((&param_182));
let _e708 = (*o_5).c;
param_183 = _e708;
let _e709 = ppMap_f((&param_183));
m_2 = _e709;
let _e711 = m_2[3u];
if (_e711 > 0.01f) {
param_184 = _e709.xyz;
let _e714 = ppHold_f((&param_184));
phi_6939_ = _e714;
} else {
phi_6939_ = _e707;
}
let _e716 = phi_6939_;
let _e717 = (*o_5).k;
phi_6942_ = _e716;
if (_e717 < 4i) {
let _e719 = (*o_5).k;
let _e722 = given.uKind[_e719];
param_185 = _e722;
let _e723 = ppHold_f((&param_185));
phi_6942_ = mix(_e716, _e723, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e726 = phi_6942_;
let _e729 = (*o_5).lit;
let _e735 = (*o_5).h[2u];
let _e736 = (*o_5).h[0u];
param_186 = (_e735 + (0.3f * _e736));
let _e739 = ppBright_f((&param_186));
let _e742 = given.uOwn[4i];
let _e743 = clamp(_e742, 0f, 1f);
let _e748 = clamp(-(_e742), 0f, 1f);
let _e752 = floor(_e649);
let _e762 = clamp((0.5f + (((((_e752 - (floor((_e752 / 2f)) * 2f)) * 2f) - 1f) * _e700) / _e600)), 0f, 1f);
let _e765 = (*o_5).h[3u];
let _e767 = (*o_5).h[1u];
let _e769 = fract(((_e765 * 13.7f) + _e767));
if (_e769 < 0.42f) {
phi_6945_ = 0f;
} else {
if (_e769 < 0.7f) {
phi_6944_ = _e762;
} else {
if (_e769 < 0.85f) {
param_187 = (0.74f - _e704);
param_188 = (0.74f + _e704);
param_189 = _e702;
let _e775 = ppT_f((&param_187), (&param_188), (&param_189));
phi_6943_ = _e775;
} else {
phi_6943_ = clamp((0.5f + (sin((_e702 * 21f)) / ((21f * _e704) + 0.02f))), 0f, 1f);
}
let _e784 = phi_6943_;
phi_6944_ = _e784;
}
let _e786 = phi_6944_;
phi_6945_ = _e786;
}
let _e788 = phi_6945_;
let _e790 = (*o_5).k;
if (_e790 == 4i) {
let _e792 = (*o_5).h[2u];
param_190 = i32((_e792 * 3.99f));
let _e795 = ppDye_f((&param_190));
phi_6949_ = _e795;
} else {
phi_6949_ = vec3<f32>(0.97f, 0.95f, 0.89f);
}
let _e797 = phi_6949_;
let _e801 = mix(mix(mix(mix(_e707, (_e726 * _e726), vec3((0.55f * _e729))), _e739, vec3((0.85f * _e743))), vec3<f32>(0.97f, 0.95f, 0.89f), vec3((0.9f * _e748))), mix(_e797, vec3<f32>(0.97f, 0.95f, 0.89f), vec3(_e748)), vec3(mix(_e788, _e762, _e743)));
phi_6954_ = _e801;
if (_e671 > 0f) {
param_191 = _e649;
param_192 = _e702;
let _e803 = (*o_5).h[2u];
param_193 = _e803;
let _e804 = ppStrawC_f((&param_191), (&param_192), (&param_193));
let _e807 = (*o_5).lit;
phi_6954_ = mix(_e801, (_e804 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e726 * 0.6f)), vec3((0.3f + (0.5f * _e807))))), vec3(_e671));
}
let _e816 = phi_6954_;
let _e819 = given.uKind[4i];
param_194 = _e819;
let _e820 = ppHold_f((&param_194));
let _e823 = (*o_5).hit;
let _e826 = mix(_e816, mix(_e820, vec3<f32>(1f, 0.98f, 0.85f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((0.75f * _e823)));
let _e827 = N;
let _e828 = ppSun;
let _e829 = dot(_e827, _e828);
let _e830 = (*sunC);
let _e836 = (*skyC_2);
let _e839 = N[1u];
param_195 = 0f;
param_196 = (0.03f + _e600);
param_197 = _e700;
let _e846 = ppT_f((&param_195), (&param_196), (&param_197));
param_198 = 0.02f;
param_199 = 0.1f;
param_200 = _e702;
let _e849 = ppT_f((&param_198), (&param_199), (&param_200));
let _e855 = (*o_5).R;
param_201 = (0.03f + _e704);
param_202 = 0.02f;
param_203 = ((_e675 / _e855) - 0.11f);
let _e858 = ppT_f((&param_201), (&param_202), (&param_203));
let _e862 = (*sunC);
let _e863 = (*skyC_2);
param_204 = (0.06f + _e704);
param_205 = 0.05f;
param_206 = _e702;
let _e868 = ppT_f((&param_204), (&param_205), (&param_206));
let _e871 = (*sunC);
let _e874 = given.uKeys;
let _e882 = (*o_5).c;
param_207 = _e882;
let _e883 = ppWave_f((&param_207));
let _e886 = (*o_5).hit;
let _e890 = (_e618 > 0.5f);
phi_6974_ = ((mix((((_e826 * ((_e830 * (0.22f + (0.78f * clamp((_e829 * 1.05f), 0f, 1f)))) + ((_e836 * 0.34f) * (0.6f + (0.4f * _e839))))) * (1f - (((0.2f * (1f - _e846)) * _e849) * _e692))) * (1f - (0.16f * _e858))), (vec3<f32>(1f, 0.98f, 0.93f) * (_e862 + (_e863 * 0.3f))), vec3(_e868)) + (((_e871 * 0.25f) * clamp(_e874, 0f, 1f)) * pow(clamp(_e829, 0f, 1f), 24f))) * ((1f + ((0.3f * _e553) * _e883)) + (0.35f * _e886)));
if _e890 {
let _e891 = (*skyC_2);
let _e893 = (*sunC);
phi_6974_ = (_e826 * ((_e891 * 0.6f) + (_e893 * 0.35f)));
}
let _e898 = phi_6974_;
let _e901 = given.uOwn[0i];
let _e902 = clamp(_e901, 0f, 1f);
phi_6975_ = _e898;
if (_e902 > 0f) {
let _e908 = (*o_5).lit;
let _e911 = (*o_5).hit;
if _e890 {
phi_6972_ = 1.5f;
} else {
phi_6972_ = ((0.35f + (0.75f * exp(((-2.2f * _e702) * _e702)))) + ((0.25f * _e702) * _e702));
}
let _e924 = phi_6972_;
phi_6975_ = (_e898 + (((((((_e826 * 0.75f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e902) * vec3<f32>(1.1f, 0.74f, 0.42f)) * ((0.16f + (0.62f * _e908)) + (0.4f * _e911))) * _e924) * (1f - (0.6f * _e671))));
}
let _e931 = phi_6975_;
let _e932 = (*pic_3);
param_208 = _e932;
param_209 = _e931;
param_210 = clamp((0.5f + (min(_e675, (_e584 - sqrt(max(_e595, 0f)))) / _e600)), 0f, 1f);
ppPut_f((&param_208), (&param_209), (&param_210));
let _e933 = param_208;
(*pic_3) = _e933;
return;
}
fn ppLay_f(pic_4: ptr<function, vec4<f32>>, id_4: ptr<function, vec2<f32>>, sunC_1: ptr<function, vec3<f32>>, skyC_3: ptr<function, vec3<f32>>) {
var M: vec3<f32>;
var o_6: PpP;
var param_211: vec2<f32>;
var param_212: vec4<f32>;
var param_213: PpP;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec4<f32>;
var param_221: vec3<f32>;
var param_222: f32;
var phi_1993_: bool;
var phi_1994_: bool;
let _e501 = ppRo;
let _e502 = (*id_4);
let _e504 = ((_e502 + vec2<f32>(0.5f, 0.5f)) * 3.3f);
let _e509 = (_e501 - vec3<f32>(_e504.x, _e504.y, 2.35f).xzy);
M = _e509;
let _e510 = ppRd;
let _e511 = dot(_e509, _e510);
let _e513 = M[0u];
let _e515 = ppRd[2u];
let _e518 = M[2u];
let _e520 = ppRd[0u];
let _e522 = ((_e513 * _e515) - (_e518 * _e520));
let _e524 = (*pic_4)[3u];
let _e525 = (_e524 < 0.01f);
phi_1994_ = _e525;
if !(_e525) {
let _e530 = ((dot(_e509, _e509) - (_e511 * _e511)) > 4.6f);
phi_1993_ = _e530;
if _e530 {
let _e532 = ppRd;
let _e534 = ppRd;
phi_1993_ = ((_e522 * _e522) > (0.3f * dot(_e532.xz, _e534.xz)));
}
let _e540 = phi_1993_;
phi_1994_ = _e540;
}
let _e542 = phi_1994_;
if _e542 {
return;
}
let _e543 = (*id_4);
param_211 = _e543;
let _e544 = ppParasol_f((&param_211));
o_6 = _e544;
let _e546 = o_6.R;
if (_e546 < 0.08f) {
return;
}
let _e548 = (*pic_4);
param_212 = _e548;
param_213 = _e544;
let _e549 = (*sunC_1);
param_214 = _e549;
let _e550 = (*skyC_3);
param_215 = _e550;
ppDome_f((&param_212), (&param_213), (&param_214), (&param_215));
let _e551 = param_212;
(*pic_4) = _e551;
let _e552 = (*sunC_1);
let _e554 = (*skyC_3);
let _e559 = ppPx;
let _e562 = o_6.c;
param_216 = _e562;
param_217 = 0.035f;
let _e564 = o_6.high;
param_218 = _e564;
param_219 = (-(_e511) * _e559);
let _e565 = ppPost_f((&param_216), (&param_217), (&param_218), (&param_219));
let _e566 = (*pic_4);
param_220 = _e566;
param_221 = (vec3<f32>(0.78f, 0.77f, 0.76f) * ((_e552 * 0.6f) + (_e554 * 0.4f)));
param_222 = _e565;
ppPut_f((&param_220), (&param_221), (&param_222));
let _e567 = param_220;
(*pic_4) = _e567;
return;
}
fn ppBeach_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var sh: vec2<f32>;
var param_228: f32;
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
var param_240: vec3<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var sq: vec2<f32>;
var g: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var pic_5: vec4<f32>;
var gc: vec2<f32>;
var param_254: i32;
var param_255: vec4<f32>;
var param_256: vec2<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec2<f32>;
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
var param_276: vec2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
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
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: vec2<f32>;
var param_316: vec2<f32>;
var param_317: vec2<f32>;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: vec2<f32>;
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
var id_5: vec2<f32>;
var param_350: i32;
var o_7: PpP;
var param_351: vec2<f32>;
var q_4: vec2<f32>;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: i32;
var h_3: vec4<f32>;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var tq: vec2<f32>;
var param_360: f32;
var param_361: i32;
var param_362: i32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var rd: vec3<f32>;
var rip: vec2<f32>;
var param_369: vec2<f32>;
var param_370: vec2<f32>;
var mir: vec4<f32>;
var param_371: i32;
var param_372: vec4<f32>;
var param_373: vec2<f32>;
var param_374: vec3<f32>;
var param_375: vec3<f32>;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: f32;
var param_384: f32;
var phi_7047_: vec3<f32>;
var phi_6976_: i32;
var phi_6979_: f32;
var phi_6977_: i32;
var phi_7048_: f32;
var phi_6978_: f32;
var phi_6982_: vec3<f32>;
var phi_6994_: vec3<f32>;
var phi_6984_: vec3<f32>;
var phi_6987_: vec3<f32>;
var phi_6985_: f32;
var phi_7012_: vec3<f32>;
var phi_7005_: vec3<f32>;
var phi_7002_: vec3<f32>;
var phi_6998_: f32;
var phi_6996_: i32;
var phi_3148_: bool;
var phi_7065_: vec3<f32>;
var phi_7064_: vec3<f32>;
var phi_7055_: f32;
var phi_3310_: bool;
var phi_3319_: bool;
var phi_3327_: bool;
var phi_7059_: vec3<f32>;
var phi_7058_: vec3<f32>;
var phi_7010_: vec3<f32>;
var phi_7004_: vec3<f32>;
var phi_7001_: vec3<f32>;
var phi_6997_: f32;
var phi_7014_: vec3<f32>;
var phi_7019_: vec3<f32>;
var phi_3598_: bool;
var phi_3604_: bool;
var phi_7015_: i32;
var phi_7024_: vec3<f32>;
var phi_7025_: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: f32;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: f32;
let _e661 = given.uOwn[3i];
let _e663 = clamp(-(_e661), 0f, 1f);
let _e666 = clamp(_e661, 0f, 1f);
let _e673 = (*p_6);
param_223 = _e673;
param_224 = ((7.6f + (9f * _e663)) - (3.4f * _e666));
param_225 = ((0.44f + (0.9f * _e663)) - (0.2f * _e666));
param_226 = 0.85f;
param_227 = 0.7f;
ppEye_f((&param_223), (&param_224), (&param_225), (&param_226), (&param_227));
let _e674 = ppFw;
let _e679 = ppRt;
let _e682 = ppRo;
let _e684 = (_e682.xz + ((((_e674 * 14f) * _e663) + (vec2<f32>(0f, 6f) * _e663)) - (_e679 * 1.5f)));
ppRo[0u] = _e684.x;
ppRo[2u] = _e684.y;
let _e690 = given.uLoop;
let _e695 = given.uTime;
param_228 = ((0.12f * sin((6.2831855f * _e690))) + (0.1f * sin((_e695 * 0.013f))));
let _e700 = rot_f((&param_228));
let _e704 = given.uOwn[0i];
let _e706 = clamp(-(_e704), 0f, 1f);
let _e709 = clamp(_e704, 0f, 1f);
sh = ((_e700 * vec2<f32>(0.5f, 0.16f)) * ((1f + (1.7f * _e706)) + (0.3f * _e709)));
let _e714 = sh[0u];
let _e717 = sh[1u];
ppSun = normalize(vec3<f32>(-(_e714), 1f, -(_e717)));
param_229 = vec3<f32>(1f, 0.97f, 0.9f);
param_230 = vec3<f32>(1f, 0.72f, 0.45f);
param_231 = vec3<f32>(0.24f, 0.34f, 0.55f);
let _e721 = ppHour_f((&param_229), (&param_230), (&param_231));
param_232 = vec3<f32>(0.5f, 0.66f, 0.85f);
param_233 = vec3<f32>(0.55f, 0.45f, 0.6f);
param_234 = vec3<f32>(0.1f, 0.16f, 0.32f);
let _e722 = ppHour_f((&param_232), (&param_233), (&param_234));
param_235 = vec3<f32>(0.83f, 0.92f, 0.94f);
param_236 = vec3<f32>(1f, 0.8f, 0.62f);
param_237 = vec3<f32>(0.13f, 0.2f, 0.36f);
let _e723 = ppHour_f((&param_235), (&param_236), (&param_237));
let _e725 = ppRd[1u];
let _e726 = ppRd;
let _e730 = (_e725 / max(length(_e726.xz), 0.05f));
param_238 = vec3<f32>(0.5f, 0.75f, 0.9f);
param_239 = vec3<f32>(0.65f, 0.5f, 0.62f);
param_240 = vec3<f32>(0.03f, 0.06f, 0.16f);
let _e731 = ppHour_f((&param_238), (&param_239), (&param_240));
param_241 = 0f;
param_242 = 0.3f;
param_243 = _e730;
let _e732 = ppT_f((&param_241), (&param_242), (&param_243));
let _e734 = mix(_e723, _e731, vec3(_e732));
let _e735 = ppRd[1u];
phi_7047_ = _e734;
if (_e735 > -0.02f) {
let _e737 = (_e730 + 0.05f);
let _e740 = (*p_6)[0u];
param_244 = vec2<f32>((((_e740 * 5f) * (0.12f / _e737)) + (_e695 * 0.006f)), (0.59999996f / _e737));
let _e747 = noise_f((&param_244));
param_245 = 0.46f;
param_246 = 0.8f;
param_247 = (_e747 * 0.88f);
let _e750 = ppT_f((&param_245), (&param_246), (&param_247));
param_248 = 0.01f;
param_249 = 0.06f;
param_250 = _e730;
let _e752 = ppT_f((&param_248), (&param_249), (&param_250));
let _e757 = given.uTravel;
let _e759 = ((_e757 * 0.004f) + 1.75f);
let _e765 = (*p_6)[0u];
sq = vec2<f32>((_e765 - ((_e759 - (floor((_e759 / 3f)) * 3f)) - 1.5f)), (_e730 + 0.004f));
let _e770 = sq[1u];
let _e773 = sq[0u];
let _e774 = sq[1u];
let _e779 = sq[1u];
let _e786 = given.uRes[1u];
phi_7047_ = mix(mix(_e734, mix(vec3<f32>(1f, 1f, 1f), _e721, vec3<f32>(0.8f, 0.8f, 0.8f)), vec3(((0.7f * _e750) * _e752))), (vec3<f32>(1f, 0.97f, 0.92f) * _e721), vec3(clamp((0.5f - ((max(-(_e770), (((abs((_e773 - (0.12f * _e774))) * 4f) + _e779) - 0.045f)) * _e786) * 0.5f)), 0f, 1f)));
}
let _e794 = phi_7047_;
let _e795 = ppRd[1u];
if (_e795 > -0.0015f) {
return _e794;
}
let _e798 = ppRo[1u];
let _e800 = ppRd[1u];
let _e801 = (-(_e798) / _e800);
let _e802 = ppRo;
let _e804 = ppRd;
let _e807 = (_e802.xz + (_e804.xz * _e801));
g = _e807;
let _e808 = ppPx;
let _e809 = (_e801 * _e808);
let _e810 = ppRd[1u];
let _e813 = (_e809 / max(-(_e810), 0.03f));
param_251 = 30f;
param_252 = 180f;
param_253 = _e801;
let _e814 = ppT_f((&param_251), (&param_252), (&param_253));
let _e816 = given.uSpace;
let _e819 = (_e814 * (0.5f + (0.4f * _e816)));
pic_5 = vec4<f32>(0f, 0f, 0f, 1f);
let _e820 = ppRo;
let _e822 = ppRd;
let _e824 = ppRo[1u];
let _e827 = ppRd[1u];
let _e830 = (_e820.xz + ((_e822.xz * (2.1f - _e824)) / vec2(_e827)));
gc = _e830;
let _e832 = gc[1u];
if (_e832 < 26f) {
phi_6976_ = 0i;
loop {
let _e838 = phi_6976_;
if (_e838 < 4i) {
param_254 = _e838;
let _e840 = ppNear_f((&param_254));
let _e842 = pic_5;
param_255 = _e842;
param_256 = (floor(((_e830 * vec2<f32>(0.3030303f, 0.3030303f)) - vec2<f32>(0.5f, 0.5f))) + _e840);
param_257 = _e721;
param_258 = _e722;
ppLay_f((&param_255), (&param_256), (&param_257), (&param_258));
let _e843 = param_255;
pic_5 = _e843;
continue;
} else {
break;
}
continuing {
phi_6976_ = (_e838 + 1i);
}
}
let _e846 = pic_5[3u];
if (_e846 < 0.01f) {
let _e848 = pic_5;
return mix(_e848.xyz, _e723, vec3(_e819));
}
}
let _e853 = g[1u];
let _e856 = g[0u];
let _e861 = g[0u];
let _e869 = given.uOwn[6i];
let _e870 = clamp(_e869, 0f, 1f);
let _e872 = ((((_e853 - 29f) - (1.4f * sin((_e856 * 0.09f)))) - (0.6f * sin(((_e861 * 0.23f) + 1f)))) + (46f * _e870));
let _e873 = (_e807 * 2.3f);
param_259 = _e873;
let _e874 = noise_f((&param_259));
param_260 = 0.25f;
param_261 = 0.02f;
param_262 = _e813;
let _e875 = ppT_f((&param_260), (&param_261), (&param_262));
let _e877 = (1f / (1f + _e813));
let _e880 = g[0u];
let _e886 = g[0u];
param_263 = vec2<f32>((_e886 * 0.35f), (_e695 * 0.07f));
let _e890 = noise_f((&param_263));
let _e895 = given.uLow;
let _e897 = ppG;
let _e899 = ((((_e872 - 0.5f) + (0.8f * sin(((_e695 * 0.21f) + (0.06f * _e880))))) + (1.6f * (_e890 - 0.5f))) + ((1.4f * _e895) * _e897));
phi_6994_ = vec3<f32>(0f, 0f, 0f);
if (_e899 > (-1.2f - _e813)) {
let _e902 = max(_e872, 0f);
let _e905 = (_e902 * (1f - (0.8f * _e870)));
param_264 = 0f;
param_265 = 9f;
param_266 = _e905;
let _e906 = ppT_f((&param_264), (&param_265), (&param_266));
param_267 = 6f;
param_268 = 30f;
param_269 = _e905;
let _e909 = ppT_f((&param_267), (&param_268), (&param_269));
param_270 = 25f;
param_271 = 90f;
param_272 = _e905;
let _e912 = ppT_f((&param_270), (&param_271), (&param_272));
param_273 = 0f;
param_274 = 60f;
param_275 = _e902;
let _e915 = ppT_f((&param_273), (&param_274), (&param_275));
let _e920 = clamp(-(_e869), 0f, 1f);
let _e924 = g[0u];
let _e928 = g[1u];
param_276 = vec2<f32>(((_e924 * 0.12f) + (_e695 * 0.05f)), ((_e928 * 0.5f) - (_e695 * 0.1f)));
let _e933 = noise_f((&param_276));
let _e934 = (_e933 - 0.5f);
param_277 = 0.8f;
param_278 = 0.1f;
param_279 = _e809;
let _e944 = ppT_f((&param_277), (&param_278), (&param_279));
let _e946 = (mix(mix(mix(mix(vec3<f32>(0.7f, 0.9f, 0.84f), vec3<f32>(0.22f, 0.74f, 0.74f), vec3(_e906)), vec3<f32>(0.06f, 0.52f, 0.68f), vec3(_e909)), vec3<f32>(0.1f, 0.36f, 0.62f), vec3(_e912)), (vec3<f32>(0.2f, 0.36f, 0.34f) + vec3((0.1f * _e915))), vec3((0.75f * _e920))) + ((vec3<f32>(0.03f, 0.07f, 0.07f) * (_e934 + (0.5f * sin((((_e902 * 1.1f) + (4f * _e934)) + (_e695 * 0.3f)))))) * _e944));
let _e948 = given.uTravel;
phi_6978_ = 0f;
if (_e902 < 26f) {
phi_6979_ = 0f;
phi_6977_ = 0i;
loop {
let _e953 = phi_6979_;
let _e955 = phi_6977_;
local_16 = _e953;
if (_e955 < 3i) {
let _e957 = f32(_e955);
let _e960 = (8f * ((_e957 + 1f) - fract((_e948 * 0.04f))));
let _e962 = g[0u];
param_280 = vec2<f32>(((_e962 * 0.18f) + (_e957 * 7f)), 3f);
let _e967 = noise_f((&param_280));
let _e970 = ((_e902 - _e960) - (2.5f * (_e967 - 0.5f)));
param_281 = 18f;
param_282 = 2f;
param_283 = _e960;
let _e971 = ppT_f((&param_281), (&param_282), (&param_283));
let _e974 = ((0.2f + (0.5f * _e971)) + _e813);
let _e975 = abs(_e970);
phi_7048_ = _e953;
if (_e975 < _e974) {
param_284 = _e974;
param_285 = 0f;
param_286 = _e975;
let _e977 = ppT_f((&param_284), (&param_285), (&param_286));
let _e978 = g[0u];
param_287 = vec2<f32>(((_e978 * 0.25f) + (3f * _e957)), (_e970 * 0.6f));
let _e984 = noise_f((&param_287));
param_288 = 0.35f;
param_289 = 0.6f;
param_290 = (_e984 + 0.1f);
let _e986 = ppT_f((&param_288), (&param_289), (&param_290));
param_291 = 24f;
param_292 = 18f;
param_293 = _e960;
let _e988 = ppT_f((&param_291), (&param_292), (&param_293));
param_294 = 0f;
param_295 = 3f;
param_296 = _e960;
let _e990 = ppT_f((&param_294), (&param_295), (&param_296));
phi_7048_ = max(_e953, (((_e977 * _e986) * _e988) * _e990));
}
let _e994 = phi_7048_;
local_15 = _e994;
continue;
} else {
break;
}
continuing {
let _e1658 = local_15;
phi_6979_ = _e1658;
phi_6977_ = (_e955 + 1i);
}
}
let _e1663 = local_16;
phi_6978_ = _e1663;
}
let _e997 = phi_6978_;
param_297 = (0.75f + _e813);
param_298 = 0.1f;
param_299 = abs(((_e899 - 0.25f) - (0.3f * mix(0.5f, _e874, _e877))));
let _e1004 = ppT_f((&param_297), (&param_298), (&param_299));
param_300 = 3f;
param_301 = 0f;
param_302 = _e899;
let _e1008 = ppT_f((&param_300), (&param_301), (&param_302));
param_303 = (_e807 * 1.3f);
let _e1011 = noise_f((&param_303));
param_304 = 0.5f;
param_305 = 0.75f;
param_306 = _e1011;
let _e1012 = ppT_f((&param_304), (&param_305), (&param_306));
phi_6982_ = _e946;
if (_e870 > 0f) {
param_307 = ((_e807 * 1.7f) + vec2((_e695 * 0.23f)));
let _e1020 = noise_f((&param_307));
param_308 = (_e873 - vec2<f32>((_e695 * 0.19f), 4f));
let _e1024 = noise_f((&param_308));
param_309 = 0.22f;
param_310 = 0f;
param_311 = abs(((_e1020 + _e1024) - 1f));
let _e1030 = ppT_f((&param_309), (&param_310), (&param_311));
phi_6982_ = (_e946 + ((vec3<f32>(0.1f, 0.13f, 0.11f) * (_e870 * _e875)) * _e1030));
}
let _e1034 = phi_6982_;
param_312 = 40f;
param_313 = 320f;
param_314 = (_e902 * (1f - (0.5f * _e870)));
let _e1048 = ppT_f((&param_312), (&param_313), (&param_314));
phi_6994_ = mix((mix(_e1034, vec3<f32>(0.98f, 0.99f, 0.97f), vec3(((max(max(_e997, (_e1004 * mix(1f, _e877, 0.6f))), ((0.5f * _e1008) * _e1012)) * 0.9f) * (1f - (0.8f * max(_e920, _e870)))))) * mix(vec3<f32>(1f, 1f, 1f), (_e721 * 1.1f), vec3<f32>(0.8f, 0.8f, 0.8f))), _e723, vec3(_e1048));
}
let _e1052 = phi_6994_;
phi_6987_ = vec3<f32>(0f, 0f, 0f);
if (_e899 < 1f) {
param_315 = (_e807 * 0.5f);
let _e1055 = noise_f((&param_315));
let _e1058 = given.uOwn[1i];
let _e1059 = clamp(_e1058, 0f, 1f);
let _e1064 = max(clamp(-(_e1058), 0f, 1f), _e1059);
let _e1066 = mix(vec3<f32>(0.95f, 0.87f, 0.7f), mix(vec3<f32>(0.2f, 0.19f, 0.2f), vec3<f32>(0.86f, 0.5f, 0.42f), vec3(_e1059)), vec3(_e1064));
let _e1068 = clamp(-(_e869), 0f, 1f);
phi_6984_ = _e1066;
if (_e1068 > 0f) {
param_316 = (_e807 * vec2<f32>(7f, 3f));
let _e1071 = noise_f((&param_316));
let _e1072 = (_e807 * 1.3f);
let _e1075 = floor(_e1072);
param_317 = _e1075;
let _e1076 = hash22_f((&param_317));
param_318 = 0.2f;
param_319 = 0.1f;
param_320 = length(((fract(_e1072) - vec2<f32>(0.3f, 0.3f)) - (_e1076 * 0.4f)));
let _e1080 = ppT_f((&param_318), (&param_319), (&param_320));
param_321 = (_e1075 + vec2<f32>(5f, 5f));
let _e1082 = hash21_f((&param_321));
param_322 = 0.45f;
param_323 = 0.6f;
param_324 = _e1055;
let _e1086 = ppT_f((&param_322), (&param_323), (&param_324));
phi_6984_ = mix(_e1066, ((mix(vec3<f32>(0.3f, 0.44f, 0.2f), vec3<f32>(0.56f, 0.63f, 0.3f), vec3(((0.55f * _e1055) + (0.45f * mix(0.5f, _e1071, _e875))))) * mix(vec3<f32>(1f, 1f, 1f), (_e1066 * 1.15f), vec3((0.3f * _e1064)))) + vec3((0.5f * (((_e1080 * step(0.55f, _e1082)) * _e875) * _e1086)))), vec3(_e1068));
}
let _e1105 = phi_6984_;
param_325 = 0.55f;
param_326 = 0.8f;
param_327 = _e874;
let _e1108 = ppT_f((&param_325), (&param_326), (&param_327));
let _e1112 = (_e1105 * ((0.95f + (0.08f * _e1055)) - ((0.06f * _e1108) * _e875)));
param_328 = -4f;
param_329 = -0.6f;
param_330 = (_e872 + (0.6f * _e1055));
let _e1116 = ppT_f((&param_328), (&param_329), (&param_330));
phi_6987_ = mix(_e1112, (_e1112 * vec3<f32>(0.78f, 0.73f, 0.69f)), vec3(_e1116));
}
let _e1120 = phi_6987_;
let _e1121 = ppSun;
let _e1125 = ppSun[1u];
let _e1131 = (((-(_e1121.xz) / vec2(_e1125)) * 2.2f) * (1f - (0.9f * _e709)));
param_331 = 0.15f;
param_332 = 0.5f;
param_333 = _e870;
let _e1136 = ppT_f((&param_331), (&param_332), (&param_333));
let _e1141 = g[1u];
phi_7010_ = _e1052;
phi_7004_ = vec3<f32>(0f, 0f, 0f);
phi_7001_ = _e1120;
phi_6997_ = 0f;
if (_e1141 < 24f) {
let _e1143 = g[0u];
let _e1146 = (floor((_e1143 * 0.3030303f)) + 2f);
if (abs((_e1146 - (floor((_e1146 / 7f)) * 7f))) < 0.5f) {
let _e1153 = g[0u];
phi_6985_ = (abs((fract((_e1153 * 0.3030303f)) - 0.5f)) * 3.3f);
} else {
phi_6985_ = 9f;
}
let _e1160 = phi_6985_;
let _e1161 = g[1u];
let _e1162 = (_e1161 * 3.5714285f);
param_334 = floor(_e1162);
let _e1164 = hash11_f((&param_334));
let _e1167 = (vec3<f32>(0.76f, 0.66f, 0.54f) * (0.85f + (0.2f * _e1164)));
param_335 = 0.4f;
param_336 = 0.5f;
param_337 = abs((fract(_e1162) - 0.5f));
let _e1171 = ppT_f((&param_335), (&param_336), (&param_337));
let _e1176 = (0.75f + _e809);
param_338 = _e1176;
param_339 = 0.75f;
param_340 = _e1160;
let _e1177 = ppT_f((&param_338), (&param_339), (&param_340));
param_341 = 22.5f;
param_342 = 22.3f;
let _e1178 = g[1u];
param_343 = _e1178;
let _e1179 = ppT_f((&param_341), (&param_342), (&param_343));
phi_7012_ = _e1052;
if (_e870 > 0f) {
param_344 = _e1176;
param_345 = 0.75f;
param_346 = _e1160;
let _e1184 = ppT_f((&param_344), (&param_345), (&param_346));
param_347 = 22.5f;
param_348 = 22.3f;
let _e1185 = g[1u];
param_349 = _e1185;
let _e1186 = ppT_f((&param_347), (&param_348), (&param_349));
phi_7012_ = mix(_e1052, _e1167, vec3((_e1184 * _e1186)));
}
let _e1191 = phi_7012_;
phi_7005_ = vec3<f32>(0f, 0f, 0f);
phi_7002_ = mix(_e1120, (_e1167 * (1f - ((0.35f * _e1171) * _e875))), vec3((_e1177 * _e1179)));
phi_6998_ = 0f;
phi_6996_ = 0i;
loop {
let _e1193 = phi_7005_;
let _e1195 = phi_7002_;
let _e1197 = phi_6998_;
let _e1199 = phi_6996_;
local_20 = _e1193;
local_21 = _e1195;
local_22 = _e1197;
if (_e1199 < 4i) {
param_350 = _e1199;
let _e1201 = ppCell_f((&param_350));
let _e1202 = (floor((((_e807 - _e1131) * vec2<f32>(0.3030303f, 0.3030303f)) - vec2<f32>(0.5f, 0.5f))) + _e1201);
id_5 = _e1202;
let _e1205 = (_e807 - ((_e1202 + vec2<f32>(0.5f, 0.5f)) * 3.3f));
let _e1210 = clamp((dot(_e1205, _e1131) / max(dot(_e1131, _e1131), 0.001f)), 0f, 1f);
let _e1213 = (length((_e1205 - _e1131)) < 2.3f);
phi_3148_ = _e1213;
if !(_e1213) {
phi_3148_ = (length((_e1205 - (_e1131 * _e1210))) < 0.6f);
}
let _e1220 = phi_3148_;
phi_7064_ = _e1193;
phi_7055_ = _e1197;
if _e1220 {
let _e1221 = id_5;
param_351 = _e1221;
let _e1222 = ppParasol_f((&param_351));
o_7 = _e1222;
let _e1224 = o_7.c;
let _e1225 = (_e807 - _e1224);
let _e1226 = (_e1225 - _e1131);
q_4 = _e1226;
let _e1228 = q_4[1u];
let _e1230 = q_4[0u];
let _e1236 = o_7.h[1u];
let _e1240 = (fract((((atan2(_e1228, (_e1230 + 0.00001f)) * 0.15915494f) + _e1236) * 8f)) - 0.5f);
let _e1242 = o_7.R;
let _e1252 = given.uTone;
let _e1266 = o_7.R;
phi_7065_ = _e1193;
if (_e709 > 0f) {
let _e1271 = o_7.R;
let _e1275 = o_7.lit;
param_352 = 2.3f;
param_353 = 0.1f;
param_354 = length(_e1225);
let _e1280 = ppT_f((&param_352), (&param_353), (&param_354));
phi_7065_ = (_e1193 + (((vec3<f32>(1f, 0.64f, 0.3f) * step(0.08f, _e1271)) * (0.16f + (0.9f * _e1275))) * _e1280));
}
let _e1284 = phi_7065_;
phi_7064_ = _e1284;
phi_7055_ = max(_e1197, (max(clamp((0.5f + (((_e1242 * (0.9f + ((0.4f * _e1240) * _e1240))) - length(_e1226)) / (((_e813 * 0.7f) + 0.2f) - (0.18f * _e1252)))), 0f, 1f), clamp((0.5f + ((0.04f - length((_e1225 - (_e1131 * _e1210)))) / _e809)), 0f, 1f)) * step(0.08f, _e1266)));
}
let _e1286 = phi_7064_;
let _e1288 = phi_7055_;
param_355 = _e1199;
let _e1289 = ppCell_f((&param_355));
let _e1290 = (floor(((_e807 * vec2<f32>(0.3030303f, 0.3030303f)) - vec2<f32>(0.5f, 0.5f))) + _e1289);
id_5 = _e1290;
param_356 = _e1290;
let _e1291 = ppH_f((&param_356));
h_3 = _e1291;
let _e1294 = given.uOwn[2i];
let _e1300 = h_3[2u];
let _e1307 = given.uOwn[7i];
param_357 = 0.35f;
param_358 = 0.1f;
param_359 = clamp(_e1307, 0f, 1f);
let _e1309 = ppT_f((&param_357), (&param_358), (&param_359));
let _e1310 = ((clamp((((0.9f - (0.6f * clamp(-(_e1294), 0f, 1f))) - _e1300) * 20f), 0f, 1f) * (1f - _e1136)) * _e1309);
let _e1311 = id_5;
let _e1320 = h_3[0u];
let _e1324 = ((_e807 - (((_e1311 + vec2<f32>(0.5f, 0.5f)) + ((_e1291.xy - vec2<f32>(0.5f, 0.5f)) * 0.2f)) * 3.3f)) - vec2<f32>(1.25f, (-0.5f - (0.5f * _e1320))));
tq = _e1324;
let _e1326 = (dot(_e1324, _e1324) < 1.2f);
local_17 = _e1286;
local_19 = _e1288;
phi_3310_ = _e1326;
if _e1326 {
let _e1328 = h_3[3u];
phi_3310_ = (_e1328 < 0.62f);
}
let _e1331 = phi_3310_;
let _e1333 = (_e1331 && (_e1310 > 0f));
phi_3319_ = _e1333;
if _e1333 {
let _e1335 = id_5[1u];
phi_3319_ = (_e1335 < 6f);
}
let _e1338 = phi_3319_;
phi_3327_ = _e1338;
if _e1338 {
let _e1340 = id_5[0u];
let _e1341 = (_e1340 + 2f);
phi_3327_ = ((_e1341 - (floor((_e1341 / 7f)) * 7f)) > 0.5f);
}
let _e1348 = phi_3327_;
phi_7058_ = _e1195;
if _e1348 {
let _e1350 = h_3[1u];
param_360 = (0.9f + (1.2f * (_e1350 - 0.5f)));
let _e1354 = rot_f((&param_360));
let _e1355 = tq;
tq = (_e1354 * _e1355);
let _e1357 = h_3[1u];
param_361 = i32((_e1357 * 5f));
let _e1360 = ppDye_f((&param_361));
let _e1362 = tq[1u];
let _e1367 = h_3[0u];
let _e1374 = tq[0u];
let _e1377 = tq[1u];
let _e1386 = mix(_e1195, mix(_e1360, vec3<f32>(0.97f, 0.97f, 0.97f), vec3((0.25f + ((0.4f * step(0.5f, fract((_e1362 * 2.2f)))) * step(0.4f, _e1367))))), vec3((clamp((0.5f - (max((abs(_e1374) - 0.42f), (abs(_e1377) - 0.95f)) / _e809)), 0f, 1f) * _e1310)));
let _e1388 = h_3[3u];
phi_7059_ = _e1386;
if (_e1388 < 0.36f) {
let _e1390 = tq[0u];
let _e1391 = tq[1u];
let _e1399 = tq[0u];
let _e1402 = tq[1u];
let _e1411 = tq;
let _e1416 = h_3[0u];
let _e1425 = h_3[0u];
param_362 = i32((_e1425 * 4f));
let _e1428 = ppDye_f((&param_362));
let _e1429 = tq[0u];
let _e1432 = tq[1u];
phi_7059_ = mix(mix(_e1386, mix(vec3<f32>(0.84f, 0.6f, 0.45f), vec3<f32>(0.62f, 0.42f, 0.3f), vec3(_e1416)), vec3((clamp((0.5f - (min(min((length(vec2<f32>(_e1390, max((abs((_e1391 + 0.1f)) - 0.25f), 0f))) - 0.18f), (length(vec2<f32>((abs(_e1399) - 0.1f), max((abs((_e1402 - 0.5f)) - 0.35f), 0f))) - 0.07f)), (length((_e1411 - vec2<f32>(0f, -0.66f))) - 0.13f)) / _e809)), 0f, 1f) * _e1310))), _e1428, vec3((clamp((0.5f - (max((abs(_e1429) - 0.2f), (abs((_e1432 - 0.16f)) - 0.09f)) / _e809)), 0f, 1f) * _e1310)));
}
let _e1444 = phi_7059_;
phi_7058_ = _e1444;
}
let _e1446 = phi_7058_;
local_18 = _e1446;
continue;
} else {
break;
}
continuing {
let _e1672 = local_17;
phi_7005_ = _e1672;
let _e1675 = local_18;
phi_7002_ = _e1675;
let _e1678 = local_19;
phi_6998_ = _e1678;
phi_6996_ = (_e1199 + 1i);
}
}
phi_7010_ = _e1191;
let _e1692 = local_20;
phi_7004_ = _e1692;
let _e1695 = local_21;
phi_7001_ = _e1695;
let _e1698 = local_22;
phi_6997_ = _e1698;
}
let _e1449 = phi_7010_;
let _e1451 = phi_7004_;
let _e1453 = phi_7001_;
let _e1455 = phi_6997_;
param_363 = 1.5f;
param_364 = 0.3f;
param_365 = _e813;
let _e1456 = ppT_f((&param_363), (&param_364), (&param_365));
let _e1459 = (_e1455 * (0.4f + (0.6f * _e1456)));
let _e1461 = mix(vec3<f32>(0.47f, 0.6f, 0.93f), vec3<f32>(0.55f, 0.42f, 0.6f), vec3(_e706));
let _e1463 = (1f - (0.5f * _e709));
let _e1470 = (_e1453 * (mix(vec3<f32>(1f, 1f, 1f), _e1461, vec3((_e1459 * _e1463))) * mix(vec3<f32>(1f, 1f, 1f), (_e721 * 1.05f), vec3<f32>(0.9f, 0.9f, 0.9f))));
phi_7014_ = _e1470;
if (_e709 > 0f) {
phi_7014_ = (_e1470 + ((_e1451 * _e709) * (vec3<f32>(0.28f, 0.28f, 0.28f) + _e1470)));
}
let _e1477 = phi_7014_;
let _e1478 = (_e870 > 0f);
phi_7019_ = _e1449;
if _e1478 {
param_366 = 0f;
param_367 = 0.3f;
param_368 = _e870;
let _e1481 = ppT_f((&param_366), (&param_367), (&param_368));
phi_7019_ = (_e1449 * mix(vec3<f32>(1f, 1f, 1f), _e1461, vec3((((0.75f * _e1459) * _e1463) * _e1481))));
}
let _e1487 = phi_7019_;
let _e1488 = ppRo;
let _e1489 = (_e1488 - vec3<f32>(-5.8f, 0.7f, 25.2f));
let _e1490 = ppRd;
let _e1491 = dot(_e1489, _e1490);
let _e1494 = (dot(_e1489, _e1489) - (_e1491 * _e1491));
let _e1496 = ppSun;
let _e1498 = ppSun[1u];
phi_3598_ = _e1478;
if _e1478 {
let _e1512 = pic_5[3u];
phi_3598_ = (_e1512 > 0.01f);
}
let _e1515 = phi_3598_;
phi_3604_ = _e1515;
if _e1515 {
let _e1516 = g[1u];
phi_3604_ = (_e1516 < 24f);
}
let _e1519 = phi_3604_;
phi_7024_ = _e1487;
if _e1519 {
let _e1520 = ppRo;
let _e1521 = ppRd;
rd = _e1521;
let _e1522 = ppPx;
param_369 = ((_e807 * 1.1f) + vec2((_e695 * 0.3f)));
let _e1527 = noise_f((&param_369));
param_370 = ((_e807 * vec2<f32>(1.3f, 2.1f)) - vec2((_e695 * 0.26f)));
let _e1532 = noise_f((&param_370));
rip = (vec2<f32>(_e1527, _e1532) - vec2<f32>(0.5f, 0.5f));
let _e1535 = g[0u];
let _e1536 = g[1u];
ppRo = vec3<f32>(_e1535, 0f, _e1536);
let _e1539 = rd[0u];
let _e1541 = rip[0u];
let _e1546 = rd[1u];
let _e1549 = rd[2u];
let _e1551 = rip[1u];
ppRd = normalize(vec3<f32>((_e1539 + ((0.16f * _e1541) * _e875)), -(_e1546), (_e1549 + ((0.16f * _e1551) * _e875))));
let _e1557 = ppRd[1u];
let _e1561 = ppPx;
ppPx = (_e1561 * (1f + ((_e801 * _e1557) * 0.4761905f)));
mir = vec4<f32>(0f, 0f, 0f, 1f);
let _e1563 = ppRo;
let _e1565 = ppRd;
let _e1568 = ppRd[1u];
phi_7015_ = 0i;
loop {
let _e1577 = phi_7015_;
if (_e1577 < 4i) {
param_371 = _e1577;
let _e1579 = ppNear_f((&param_371));
let _e1581 = mir;
param_372 = _e1581;
param_373 = (floor((((_e1563.xz + ((_e1565.xz * 2.1f) / vec2(max(_e1568, 0.03f)))) * vec2<f32>(0.3030303f, 0.3030303f)) - vec2<f32>(0.5f, 0.5f))) + _e1579);
param_374 = _e721;
param_375 = _e722;
ppLay_f((&param_372), (&param_373), (&param_374), (&param_375));
let _e1582 = param_372;
mir = _e1582;
continue;
} else {
break;
}
continuing {
phi_7015_ = (_e1577 + 1i);
}
}
ppRo = _e1520;
ppRd = _e1521;
ppPx = _e1522;
let _e1584 = rd[1u];
let _e1591 = mir;
let _e1594 = mir[3u];
param_376 = 0f;
param_377 = 0.4f;
param_378 = _e870;
let _e1598 = ppT_f((&param_376), (&param_377), (&param_378));
param_379 = 24f;
param_380 = 14f;
let _e1600 = g[1u];
param_381 = _e1600;
let _e1601 = ppT_f((&param_379), (&param_380), (&param_381));
phi_7024_ = mix(_e1487, (_e1591.xyz + (mix(_e1487, _e723, vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1594)), vec3((((0.34f + (0.5f * pow((1f - clamp(-(_e1584), 0f, 1f)), 3f))) * _e1598) * _e1601)));
}
let _e1606 = phi_7024_;
param_382 = (-0.12f - _e813);
param_383 = 0.12f;
param_384 = _e899;
let _e1608 = ppT_f((&param_382), (&param_383), (&param_384));
let _e1610 = mix((_e1477 * mix(vec3<f32>(1f, 1f, 1f), _e1461, vec3(clamp((0.5f + ((0.7f - length(((_e807 - vec2<f32>(-5.8f, 25.2f)) + ((_e1496.xz / vec2(_e1498)) * 0.7f)))) / _e813)), 0f, 1f)))), _e1606, vec3(_e1608));
phi_7025_ = _e1610;
if (_e1494 < 0.69f) {
let _e1612 = ppRd;
let _e1621 = ppSun;
let _e1627 = given.uMic;
let _e1637 = ppPx;
phi_7025_ = mix(_e1610, (vec3<f32>(0.9f, 0.13f, 0.1f) * ((_e722 * 0.75f) + (_e721 * ((0.25f + (clamp(dot(((_e1489 - (_e1612 * (_e1491 + sqrt(max((0.48999998f - _e1494), 0f))))) * vec3<f32>(1.4285715f, 1.4285715f, 1.4285715f)), _e1621), 0f, 1f) * 0.85f)) + (0.3f * _e1627))))), vec3(clamp((0.5f + ((0.7f - sqrt(max(_e1494, 0f))) / (-(_e1491) * _e1637))), 0f, 1f)));
}
let _e1645 = phi_7025_;
let _e1646 = pic_5;
let _e1649 = pic_5[3u];
return mix((_e1646.xyz + (_e1645 * _e1649)), _e723, vec3(_e819));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var phi_7187_: vec3<f32>;
let _e487 = given.uEnergy;
ppG = (0.6f + (0.9f * _e487));
let _e491 = given.uVar;
if (_e491 < 0.5f) {
let _e493 = (*p_7);
param_385 = _e493;
let _e494 = ppBeach_f((&param_385));
phi_7187_ = _e494;
} else {
let _e495 = (*p_7);
param_386 = _e495;
let _e496 = ppMarket_f((&param_386));
phi_7187_ = _e496;
}
let _e498 = phi_7187_;
return _e498;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_387: f32;
var phi_7188_: f32;
let _e487 = given.uStand[0u];
param_387 = _e487;
let _e488 = rot_f((&param_387));
let _e489 = (*p_8);
(*p_8) = (_e488 * _e489);
let _e493 = given.uBend[0u];
if (_e493 > 1.5f) {
let _e495 = (6.2831855f / _e493);
let _e496 = (*p_8);
let _e497 = length(_e496);
if (_e497 > 0.00001f) {
let _e500 = (*p_8)[1u];
let _e502 = (*p_8)[0u];
phi_7188_ = atan2(_e500, _e502);
} else {
phi_7188_ = 0f;
}
let _e505 = phi_7188_;
let _e512 = abs(((_e505 - (floor((_e505 / _e495)) * _e495)) - (3.1415927f / _e493)));
(*p_8) = (vec2<f32>(cos(_e512), sin(_e512)) * _e497);
}
let _e519 = given.uBend[1u];
let _e521 = (*p_8);
let _e522 = (*p_8);
let _e527 = (*p_8);
(*p_8) = (_e527 * max(0.2f, (1f + ((0.55f * _e519) * dot(_e521, _e522)))));
let _e531 = given.uBend[2u];
let _e534 = (*p_8)[1u];
let _e537 = given.uTime;
let _e541 = (*p_8)[1u];
let _e549 = (*p_8)[0u];
let _e554 = (*p_8)[0u];
let _e563 = (*p_8);
(*p_8) = (_e563 + (vec2<f32>((sin(((_e534 * 9f) + (_e537 * 0.53f))) + (0.6f * sin(((_e541 * 21f) - (_e537 * 0.71f))))), (sin(((_e549 * 8f) - (_e537 * 0.47f))) + (0.6f * sin(((_e554 * 19f) + (_e537 * 0.67f)))))) * (0.02f * _e531)));
let _e565 = (*p_8);
let _e568 = given.uStand[3u];
let _e572 = given.uStand;
return ((_e565 / vec2(_e568)) + _e572.yz);
}
fn main_1() {
var param_388: vec2<f32>;
var param_389: vec2<f32>;
var param_390: vec3<f32>;
var param_391: vec2<f32>;
var param_392: vec3<f32>;
var param_393: f32;
var param_394: vec3<f32>;
var param_395: vec2<f32>;
var phi_6927_: vec2<f32>;
var phi_6928_: vec3<f32>;
let _e492 = gl_FragCoord_1[0u];
let _e495 = given.uRes[1u];
let _e497 = gl_FragCoord_1[1u];
let _e499 = gl_FragCoord_1;
let _e504 = vec4<f32>(_e492, (_e495 - _e497), _e499.z, _e499.w).xy;
let _e506 = given.uRes;
let _e510 = ((_e504 - (_e506 * 0.5f)) / vec2(_e495));
let _e512 = given.uSize;
let _e515 = (_e510 / vec2((0.5f + _e512)));
let _e517 = given.uWorld;
let _e518 = (_e517 > 0.5f);
phi_6927_ = _e515;
if _e518 {
param_388 = _e515;
let _e519 = worldStand_f((&param_388));
phi_6927_ = _e519;
}
let _e521 = phi_6927_;
param_389 = _e521;
let _e522 = render_f((&param_389));
let _e523 = max(_e522, vec3<f32>(0f, 0f, 0f));
phi_6928_ = _e523;
if _e518 {
param_390 = _e523;
param_391 = _e510;
let _e524 = worldColour_f((&param_390), (&param_391));
phi_6928_ = _e524;
}
let _e526 = phi_6928_;
param_392 = _e526;
let _e528 = given.uHue;
param_393 = _e528;
let _e529 = hueShift_f((&param_392), (&param_393));
param_394 = _e529;
let _e530 = grade_f((&param_394));
let _e532 = given.uTime;
param_395 = (_e504 + vec2((fract(_e532) * 91.7f)));
let _e537 = hash21_f((&param_395));
let _e542 = clamp((_e530 + vec3(((_e537 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e542.x, _e542.y, _e542.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
