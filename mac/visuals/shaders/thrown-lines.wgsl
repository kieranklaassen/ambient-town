const table_0: array<vec4<f32>, 12> = array<vec4<f32>, 12>(vec4<f32>(-0.2f, 0.1f, 0.1f, 0.0095f), vec4<f32>(0.24f, -0.2f, 0.1f, 0.0048f), vec4<f32>(0.2f, -0.34f, 0.06f, 0.0072f), vec4<f32>(0.12f, 0.26f, -0.08f, 0.0058f), vec4<f32>(0.06f, 0.02f, 0.16f, 0.0036f), vec4<f32>(-0.22f, 0.18f, -0.16f, 0.0028f), vec4<f32>(0.3f, -0.02f, -0.1f, 0.0028f), vec4<f32>(-0.16f, -0.24f, 0.34f, 0.0034f), vec4<f32>(0.26f, -0.46f, 0.16f, 0.0062f), vec4<f32>(0.34f, -0.4f, -0.02f, 0.0024f), vec4<f32>(-0.1f, 0.26f, -0.18f, 0.0042f), vec4<f32>(0.14f, -0.42f, 0.17f, 0.0085f));
const table_1: array<vec2<f32>, 12> = array<vec2<f32>, 12>(vec2<f32>(0.14f, 0f), vec2<f32>(0.18f, 0f), vec2<f32>(5.175f, -0.25f), vec2<f32>(3.115f, 0f), vec2<f32>(1.155f, 0.17f), vec2<f32>(2.175f, 0f), vec2<f32>(2.165f, 0f), vec2<f32>(3.16f, -0.15f), vec2<f32>(4.13f, 0f), vec2<f32>(5.18f, 0.2f), vec2<f32>(6.165f, 0.21f), vec2<f32>(4.17f, -0.2f));
const table_2: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(-0.1f, 0.02f, 0.86f, 0.4f), vec4<f32>(0.3f, -0.1f, 0.52f, 0.36f), vec4<f32>(-0.26f, 0.06f, 0.5f, 0.22f), vec4<f32>(0.16f, 0.04f, 0.62f, 0.19f), vec4<f32>(-0.02f, -0.05f, 0.95f, 0.55f), vec4<f32>(-0.04f, 0.02f, 0.7f, 0.3f));
const table_3: array<vec4<f32>, 6> = array<vec4<f32>, 6>(vec4<f32>(0.35f, 0.015f, 0.011f, 70f), vec4<f32>(-0.7f, 0.0125f, -0.008f, 78f), vec4<f32>(1.15f, 0.016f, 0.009f, 60f), vec4<f32>(0.1f, 0.02f, -0.0065f, 56f), vec4<f32>(-0.5f, 0.03f, 0.015f, 17f), vec4<f32>(0.75f, 0.03f, 0.02f, 16f));
const table_4: array<vec2<f32>, 6> = array<vec2<f32>, 6>(vec2<f32>(0.0052f, 0f), vec2<f32>(0.0019f, 2f), vec2<f32>(0.0032f, 1f), vec2<f32>(0.0024f, 3f), vec2<f32>(0.0034f, 6f), vec2<f32>(0.0055f, 4f));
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
var<private> tlBack: mat2x2<f32>;
var<private> tlGlow: vec3<f32>;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> tlHeard: vec4<f32>;
var<private> tlHeardToo: vec3<f32>;
var<private> tlPx: f32;
var<private> tlSoak: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> tlInk: array<vec3<f32>, 7>;
var<private> tlReach: f32;
var<private> tlShade: f32;
var<private> tlDark: f32;
var<private> tlL: vec3<f32>;
var<private> tlLow: vec2<f32>;
var<private> tlTopIs: vec3<f32>;
var<private> tlTop: vec4<f32>;
var<private> tlWob: f32;
var<private> tlH: vec3<f32>;
var<private> tlMap: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e472 = (*p);
(*p) = fract((_e472 * vec2<f32>(105.354f, 406.228f)));
let _e475 = (*p);
let _e476 = (*p);
let _e479 = (*p);
(*p) = (_e479 + vec2(dot(_e475, (_e476 + vec2<f32>(47.04f, 47.04f)))));
let _e483 = (*p)[0u];
let _e485 = (*p)[1u];
return fract((_e483 * _e485));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e472 = (*c);
let _e480 = (*c)[2u];
let _e484 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e472.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e484)) * _e480);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e474 = (*c_1);
let _e479 = (*c_1);
let _e485 = (*c_1)[2u];
let _e487 = (*c_1)[1u];
let _e490 = mix(vec4<f32>(_e474.z, _e474.y, -1f, 0.6666667f), vec4<f32>(_e479.y, _e479.z, 0f, -0.33333334f), vec4(step(_e485, _e487)));
q = _e490;
let _e493 = (*c_1)[0u];
let _e498 = (*c_1)[0u];
let _e503 = q[0u];
let _e504 = (*c_1)[0u];
r = mix(vec4<f32>(_e490.x, _e490.y, _e490.w, _e493), vec4<f32>(_e498, _e490.y, _e490.z, _e490.x), vec4(step(_e503, _e504)));
let _e509 = r[0u];
let _e511 = r[3u];
let _e513 = r[1u];
let _e515 = (_e509 - min(_e511, _e513));
let _e517 = r[2u];
let _e518 = r[3u];
let _e519 = r[1u];
let _e526 = r[0u];
let _e529 = r[0u];
return vec3<f32>(abs((_e517 + ((_e518 - _e519) / ((6f * _e515) + 0.000001f)))), (_e515 / (_e526 + 0.000001f)), _e529);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4973_: bool;
let _e476 = given.uCalm;
let _e477 = (_e476 <= 0f);
phi_4973_ = _e477;
if _e477 {
let _e479 = given.uPull;
phi_4973_ = (_e479 <= 0f);
}
let _e482 = phi_4973_;
if _e482 {
let _e483 = (*c_2);
return _e483;
}
let _e484 = (*c_2);
param = _e484;
let _e485 = gradeToHsv_f((&param));
h = _e485;
let _e487 = given.uArcMid;
let _e489 = given.uArcWide;
let _e491 = h[0u];
let _e499 = h[1u];
let _e502 = h[2u];
param_1 = vec3<f32>(fract((_e487 + (_e489 * sin((6.2831855f * (_e491 - 0.32f)))))), (_e499 * 0.9f), _e502);
let _e504 = gradeToRgb_f((&param_1));
let _e505 = (*c_2);
let _e507 = given.uPull;
(*c_2) = mix(_e505, _e504, vec3(_e507));
let _e510 = (*c_2);
let _e512 = (*c_2);
(*c_2) = mix(_e512, vec3(dot(_e510, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e476));
let _e516 = min(_e476, 0.5f);
let _e517 = (*c_2);
return ((_e517 * (1f - (0.2f * _e516))) + vec3((0.024f * _e516)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e473 = (*turn);
let _e474 = (_e473 * 6.2831855f);
let _e475 = cos(_e474);
let _e476 = (*c_3);
let _e478 = (*c_3);
let _e483 = (*c_3);
return (((_e476 * _e475) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e478) * sin(_e474))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e483)) * (1f - _e475)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e472 = (*c_4);
return dot(_e472, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5562_: f32;
var phi_5563_: vec3<f32>;
var phi_5564_: f32;
let _e476 = (*c_5);
let _e480 = given.uTouch[0u];
(*c_5) = (min(_e476, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e480)));
let _e484 = (*c_5);
let _e487 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e484, vec3((1f + (select(1.1f, 0.7f, (_e487 < 0f)) * _e487)))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_2 = _e495;
let _e496 = worldLight_f((&param_2));
let _e499 = given.uTouch[3u];
phi_5562_ = _e496;
if (_e499 > 0f) {
let _e501 = (*c_5);
(*c_5) = max((_e501 + vec3((_e499 * (1f - (2f * min(_e496, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e509 = (*c_5);
param_3 = _e509;
let _e510 = worldLight_f((&param_3));
phi_5562_ = _e510;
}
let _e512 = phi_5562_;
let _e514 = given.uToned;
if (_e514 > 0f) {
let _e516 = clamp(_e512, 0f, 1f);
if (_e516 < 0.5f) {
let _e520 = given.uTones[0i];
let _e523 = given.uTones[1i];
phi_5563_ = mix(_e520, _e523, vec3(smoothstep(0f, 0.5f, _e516)));
} else {
let _e529 = given.uTones[1i];
let _e532 = given.uTones[2i];
phi_5563_ = mix(_e529, _e532, vec3(smoothstep(0.5f, 1f, _e516)));
}
let _e537 = phi_5563_;
let _e538 = (*c_5);
(*c_5) = mix(_e538, _e537, vec3(_e514));
}
let _e541 = (*c_5);
param_4 = _e541;
let _e542 = worldLight_f((&param_4));
let _e544 = (*c_5);
let _e547 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e542), _e544, vec3((1f + (select(1.2f, 1f, (_e547 < 0f)) * _e547)))), vec3<f32>(0f, 0f, 0f));
let _e557 = given.uMist[3u];
if (_e557 > 0f) {
let _e560 = (*p_1)[1u];
let _e562 = clamp((0.5f + _e560), 0f, 1f);
let _e564 = given.uMistFrom;
if (_e564 < 0f) {
phi_5564_ = mix(1f, (1f - _e562), -(_e564));
} else {
phi_5564_ = mix(1f, _e562, _e564);
}
let _e571 = phi_5564_;
let _e572 = (*c_5);
let _e574 = given.uMist;
(*c_5) = mix(_e572, _e574.xyz, vec3(clamp((_e557 * mix(1f, (1.4f * _e571), abs(_e564))), 0f, 1f)));
}
let _e583 = (*c_5);
let _e585 = given.uEdge;
let _e586 = (*p_1);
return (_e583 * (1f - (_e585 * smoothstep(0.3f, 1.05f, length((_e586 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tlWet_f(t: ptr<function, vec4<f32>>, ink: ptr<function, vec3<f32>>, gleam: ptr<function, f32>) -> vec3<f32> {
var n: vec3<f32>;
let _e476 = (*t)[3u];
let _e478 = (*t)[2u];
let _e483 = clamp((1f + (_e478 / max((0.8f * _e476), 0.0001f))), 0f, 1f);
let _e484 = (_e483 * _e483);
let _e485 = smoothstep(0.003f, 0.012f, _e476);
let _e486 = (*t);
let _e493 = tlWob;
let _e497 = (((_e486.xy * _e483) * mix(0.95f, (0.8f + (0.4f * _e484)), _e485)) + vec2(((_e493 * 0.5f) * _e485)));
let _e505 = normalize(vec3<f32>(_e497.x, _e497.y, (sqrt((1f - (_e484 * 0.98f))) + 0.2f)));
n = _e505;
let _e507 = given.uTone;
let _e508 = mix(0.04f, 0.012f, _e507);
let _e509 = tlPx;
let _e512 = tlL;
let _e516 = tlH;
let _e519 = (*ink);
let _e524 = n[0u];
let _e528 = (*ink);
let _e533 = (*gleam);
let _e540 = (*gleam);
let _e543 = (*ink);
return (mix(((_e519 * (0.6f + (0.5f * dot(_e505, _e512)))) + ((vec3<f32>(0.5f, 0.5f, 0.5f) + _e528) * (0.05f * clamp(-(_e524), 0f, 1f)))), vec3<f32>(1f, 0.985f, 0.95f), vec3(((smoothstep((0.965f - _e508), (0.965f + _e508), dot(_e505, _e516)) * smoothstep(0.5f, 2.2f, (_e476 / _e509))) * min((0.5f + (0.45f * _e533)), 1f)))) + (((vec3<f32>(0.3f, 0.3f, 0.3f) + _e543) * (min(_e540, 1.5f) * 0.11f)) * (1f - _e484)));
}
fn tlLevel_f(k: ptr<function, f32>) -> f32 {
let _e472 = tlHeard;
let _e473 = (*k);
let _e478 = tlHeardToo;
let _e479 = (*k);
return (dot(_e472, select(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f), (vec4(_e473) == vec4<f32>(0f, 1f, 2f, 3f)))) + dot(_e478, select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (vec3(_e479) == vec3<f32>(4f, 5f, 6f)))));
}
fn tlEnamel_f(k_1: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var phi_5158_: f32;
var phi_5159_: f32;
var phi_5160_: f32;
var phi_5161_: f32;
var phi_653_: bool;
var phi_5168_: vec3<f32>;
var phi_5169_: vec3<f32>;
var phi_5148_: vec3<f32>;
var phi_5149_: vec3<f32>;
var phi_5153_: vec3<f32>;
var phi_5150_: vec3<f32>;
var phi_5151_: vec3<f32>;
var phi_5156_: vec3<f32>;
var phi_5155_: vec3<f32>;
var phi_5157_: vec3<f32>;
let _e473 = (*k_1);
let _e478 = given.uKind[i32(min(_e473, 4f))];
let _e479 = dot(_e478, vec3<f32>(0.3f, 0.59f, 0.11f));
let _e481 = given.uVar;
if (_e481 > 0.5f) {
let _e483 = (*k_1);
if (_e483 < 0.5f) {
phi_5161_ = 0.42f;
} else {
let _e485 = (*k_1);
if (_e485 < 1.5f) {
phi_5160_ = 0.8f;
} else {
let _e487 = (*k_1);
if (_e487 < 2.5f) {
phi_5159_ = 0.62f;
} else {
let _e489 = (*k_1);
if (_e489 < 3.5f) {
phi_5158_ = 0.9f;
} else {
let _e491 = (*k_1);
phi_5158_ = select(0.88f, 0.95f, (_e491 < 4.5f));
}
let _e495 = phi_5158_;
phi_5159_ = _e495;
}
let _e497 = phi_5159_;
phi_5160_ = _e497;
}
let _e499 = phi_5160_;
phi_5161_ = _e499;
}
let _e501 = phi_5161_;
let _e510 = (*k_1);
param_5 = _e510;
let _e511 = tlLevel_f((&param_5));
let _e514 = ((mix(vec3<f32>(1f, 0.98f, 0.94f), (vec3<f32>(0.45f, 0.45f, 0.45f) + (((_e478 * 0.6f) / vec3(max(_e479, 0.1f))) * 0.9f)), vec3<f32>(0.14f, 0.14f, 0.14f)) * _e501) * (0.86f + (0.16f * _e511)));
let _e517 = given.uOwn[3i];
let _e518 = (_e517 != 0f);
phi_653_ = _e518;
if !(_e518) {
let _e522 = given.uOwn[4i];
phi_653_ = (_e522 > 0f);
}
let _e525 = phi_653_;
phi_5169_ = _e514;
if _e525 {
let _e526 = (*k_1);
if (_e526 > 5.5f) {
let _e530 = given.uKind[3i];
phi_5168_ = (_e530 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e530 * 0.7f)));
} else {
phi_5168_ = (_e478 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e478 * 0.7f)));
}
let _e538 = phi_5168_;
let _e542 = given.uOwn[4i];
phi_5169_ = mix(_e514, _e538, vec3(max(abs(_e517), _e542)));
}
let _e547 = phi_5169_;
return _e547;
}
let _e550 = max(mix(vec3(_e479), _e478, vec3<f32>(0.95f, 0.95f, 0.95f)), vec3<f32>(0f, 0f, 0f));
let _e551 = (*k_1);
if (_e551 < 0.5f) {
phi_5148_ = ((_e550 * _e550) * 0.55f);
} else {
phi_5148_ = (_e550 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e550 * 0.65f)));
}
let _e559 = phi_5148_;
let _e562 = given.uOwn[3i];
phi_5153_ = vec3<f32>(0.04f, 0.038f, 0.042f);
phi_5150_ = _e559;
if (_e562 > 0f) {
let _e566 = given.uKind[1i];
let _e568 = vec3(_e562);
let _e570 = (*k_1);
if (_e570 > 4.5f) {
phi_5149_ = _e559;
} else {
let _e572 = (*k_1);
let _e576 = given.uKind[i32(_e572)];
let _e577 = (*k_1);
let _e581 = given.uKind[i32(_e577)];
phi_5149_ = mix(_e559, (_e576 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e581 * 0.6f))), _e568);
}
let _e587 = phi_5149_;
phi_5153_ = mix(vec3<f32>(0.04f, 0.038f, 0.042f), (_e566 * 0.75f), _e568);
phi_5150_ = _e587;
}
let _e589 = phi_5153_;
let _e591 = phi_5150_;
let _e594 = given.uOwn[4i];
phi_5156_ = _e591;
phi_5155_ = _e589;
if (_e594 > 0f) {
let _e596 = (*k_1);
if (_e596 > 4.5f) {
phi_5151_ = _e591;
} else {
let _e598 = (*k_1);
let _e602 = given.uKind[i32(_e598)];
phi_5151_ = mix(_e591, _e602, vec3(_e594));
}
let _e606 = phi_5151_;
let _e609 = given.uKind[0i];
phi_5156_ = _e606;
phi_5155_ = mix(_e589, _e609, vec3(_e594));
}
let _e613 = phi_5156_;
let _e615 = phi_5155_;
let _e618 = given.uKind[3i];
let _e626 = given.uOwn[5i];
let _e632 = (*k_1);
if (_e632 > 5.5f) {
phi_5157_ = mix(vec3<f32>(0.92f, 0.9f, 0.84f), (_e618 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e618 * 0.55f))), vec3(max(max(abs(_e562), _e594), max(-(_e626), 0f))));
} else {
let _e634 = (*k_1);
phi_5157_ = select(_e613, _e615, vec3((_e634 > 4.5f)));
}
let _e639 = phi_5157_;
return _e639;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e474 = (*p_2);
param_6 = _e474;
let _e475 = hash21_f((&param_6));
let _e476 = (*p_2);
param_7 = ((_e476 + vec2(_e475)) + vec2<f32>(17.3f, 17.3f));
let _e480 = hash21_f((&param_7));
return vec2<f32>(_e475, _e480);
}
fn tlPut_f(d: ptr<function, f32>, w: ptr<function, f32>, dir: ptr<function, vec2<f32>>, kind: ptr<function, f32>, gleam_1: ptr<function, f32>) {
var param_8: f32;
let _e477 = (*w);
let _e479 = tlPx;
let _e481 = clamp(((_e477 * 0.9f) / _e479), 0f, 1f);
let _e482 = (*d);
let _e484 = tlPx;
let _e488 = (clamp((0.5f - ((_e482 * 0.77f) / _e484)), 0f, 1f) * _e481);
let _e489 = (*d);
let _e490 = max(_e489, 0f);
let _e491 = tlSoak;
tlSoak = min(_e491, ((_e490 + 1f) - _e481));
let _e497 = given.uOwn[4i];
if (_e497 > 0f) {
let _e499 = (*w);
let _e502 = (_e490 / (0.006f + (1.2f * _e499)));
let _e503 = (*kind);
let _e506 = tlInk[i32(_e503)];
let _e508 = (*w);
let _e522 = (*kind);
param_8 = _e522;
let _e523 = tlLevel_f((&param_8));
let _e526 = (*gleam_1);
let _e529 = tlGlow;
tlGlow = (_e529 + ((((_e506 * _e481) * min((_e508 * 70f), 1f)) * ((0.5f * exp((_e502 * -1.6f))) + (0.06f / (1f + ((_e502 * _e502) * 0.4f))))) * ((0.4f + (0.8f * _e523)) + _e526)));
}
let _e531 = tlReach;
let _e532 = (*w);
let _e537 = clamp((1f - (_e490 / ((_e531 * _e532) + 0.0015f))), 0f, 1f);
let _e538 = tlShade;
let _e539 = tlDark;
let _e541 = (*dir);
let _e542 = tlL;
tlShade = mix((_e538 * (1f - ((((_e539 * _e481) * clamp(-(dot(_e541, _e542.xy)), 0f, 1f)) * _e537) * _e537))), 1f, _e488);
if (_e488 > 0f) {
let _e554 = tlTopIs;
tlLow = _e554.xy;
let _e556 = (*dir);
let _e557 = (*d);
let _e558 = (*w);
tlTop = vec4<f32>(_e556.x, _e556.y, _e557, _e558);
let _e562 = (*kind);
let _e563 = (*gleam_1);
tlTopIs = vec3<f32>(_e562, _e488, _e563);
}
return;
}
fn tlPeak_f(g: ptr<function, f32>) -> f32 {
let _e472 = (*g);
let _e474 = (*g);
(*g) = ((4f * _e472) * _e474);
let _e476 = (*g);
let _e477 = (*g);
(*g) = (_e477 * _e476);
let _e479 = (*g);
let _e480 = (*g);
let _e482 = (*g);
return ((_e479 * _e480) * _e482);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e472 = (*n_1);
return fract((sin((_e472 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e472 = (*a);
let _e473 = cos(_e472);
let _e474 = (*a);
let _e475 = sin(_e474);
return mat2x2<f32>(vec2<f32>(_e473, -(_e475)), vec2<f32>(_e475, _e473));
}
fn tlSwing_f(q_1: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, tilt: ptr<function, f32>, r_1: ptr<function, vec2<f32>>, die: ptr<function, f32>, turn_1: ptr<function, f32>, last: ptr<function, f32>, w_1: ptr<function, f32>, kind_1: ptr<function, f32>, swell: ptr<function, f32>, front: ptr<function, f32>) {
var v: vec2<f32>;
var param_9: f32;
var param_10: f32;
var dir_1: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var phi_5187_: f32;
var phi_5186_: i32;
var local: f32;
var phi_5190_: vec2<f32>;
var phi_5188_: vec2<f32>;
var local_1: f32;
let _e499 = (*q_1);
let _e500 = (*at);
let _e501 = (_e499 - _e500);
let _e502 = (*r_1);
let _e503 = (*r_1);
let _e505 = (vec2<f32>(1f, 1f) / (_e502 * _e503));
let _e506 = (*last);
phi_5187_ = (0.4f * _e506);
phi_5186_ = 0i;
loop {
let _e509 = phi_5187_;
let _e511 = phi_5186_;
local = _e509;
if (_e511 < 2i) {
let _e513 = (*tilt);
let _e514 = (*turn_1);
param_9 = (_e513 + (_e514 * _e509));
let _e517 = rot_f((&param_9));
let _e518 = (_e517 * _e501);
v = _e518;
let _e521 = (dot((_e518 * _e518), _e505) + 0.00001f);
let _e522 = (*die);
let _e523 = (*turn_1);
let _e526 = v[1u];
let _e528 = v[0u];
let _e537 = (*die);
let _e540 = (*die);
let _e545 = (*last);
local_1 = clamp((_e509 - (((0.5f * log(_e521)) + (_e537 * _e509)) / max((_e522 + ((_e523 * dot((_e518 * _e505), vec2<f32>(_e526, -(_e528)))) / _e521)), (0.35f * _e540)))), -8f, (_e545 + 8f));
continue;
} else {
break;
}
continuing {
let _e765 = local_1;
phi_5187_ = _e765;
phi_5186_ = (_e511 + 1i);
}
}
let _e550 = v[1u];
let _e552 = (*r_1)[1u];
let _e555 = v[0u];
let _e557 = (*r_1)[0u];
let _e560 = atan2((_e550 / _e552), ((_e555 / _e557) + 0.00001f));
let _e562 = local;
let _e568 = (_e560 + (6.2831855f * floor((((_e562 - _e560) * 0.15915494f) + 0.5f))));
let _e569 = (*tilt);
let _e570 = (*turn_1);
param_10 = (_e569 + (_e570 * _e568));
let _e573 = rot_f((&param_10));
let _e574 = (_e573 * _e501);
v = _e574;
let _e578 = sqrt((dot((_e574 * _e574), _e505) + 0.00001f));
let _e580 = vec2(_e578);
let _e581 = ((_e574 * _e505) / _e580);
let _e583 = max(length(_e581), 0.001f);
let _e585 = (*die);
let _e589 = (((log(_e578) + (_e585 * _e568)) * _e578) / _e583);
let _e590 = min(_e578, 1f);
let _e591 = (*r_1)[0u];
let _e592 = v[1u];
let _e594 = (*r_1)[1u];
let _e596 = (*r_1)[1u];
let _e597 = v[0u];
let _e599 = (*r_1)[0u];
let _e607 = (*swell);
let _e617 = (*kind_1);
let _e624 = given.uTime;
let _e631 = (*w_1);
(*w_1) = (_e631 * ((_e607 * clamp((0.36f / ((length((vec2<f32>(((_e591 * _e592) / _e594), ((_e596 * _e597) / _e599)) / _e580)) * (0.45f + (0.55f * _e590))) + 0.06f)), 0.55f, 2.2f)) * (((1f + (0.1f * sin((_e568 * 31f)))) + (0.2f * sin(((_e568 * 2.3f) + _e617)))) + (0.07f * sin(((_e568 * 0.9f) - (_e624 * 0.35f)))))));
let _e636 = (*last);
let _e641 = (*front);
let _e646 = (*w_1);
(*w_1) = (_e646 * ((clamp((0.5f + (0.5f * _e568)), 0f, 1f) * clamp(((_e636 - _e568) * 0.3f), 0f, 1f)) * clamp(((_e641 - _e568) * 1.6f), 0f, 1f)));
let _e648 = (*last);
let _e651 = given.uLoop;
let _e655 = (*kind_1);
let _e660 = abs((fract(((((_e568 / _e648) - _e651) - (_e624 * 0.012f)) + (0.2f * _e655))) - 0.5f));
let _e663 = ((_e581 / vec2(_e583)) * _e573);
dir_1 = _e663;
let _e666 = given.uOwn[5i];
if (_e666 < 0f) {
let _e675 = (*w_1);
(*w_1) = (_e675 * mix(1f, (0.25f + (1.6f * pow(abs(dot(_e663, vec2<f32>(0.38f, 0.925f))), 2f))), -(_e666)));
}
if (_e666 > 0f) {
let _e678 = (*r_1);
let _e681 = ((length(_e678) * 0.7f) * _e590);
let _e683 = (*w_1);
let _e689 = max(floor((((_e681 * 6.2831855f) / (0.016f + (7f * _e683))) + 0.5f)), 5f);
let _e691 = ((_e568 * 0.15915494f) * _e689);
let _e692 = floor(_e691);
let _e695 = (*w_1);
let _e696 = (*kind_1);
param_11 = (_e692 + (_e696 * 7f));
let _e699 = hash11_f((&param_11));
let _e702 = (_e695 * (1.2f + (1.5f * _e699)));
let _e705 = (((((_e691 - _e692) - 0.5f) * 6.2831855f) * _e681) / _e689);
let _e707 = length(vec2<f32>(_e589, _e705));
let _e709 = (*w_1);
let _e715 = (*w_1);
if (_e589 < 0f) {
phi_5190_ = -(_e663);
} else {
phi_5190_ = _e663;
}
let _e720 = phi_5190_;
let _e723 = dir_1[1u];
let _e726 = dir_1[0u];
param_12 = _e660;
let _e735 = tlPeak_f((&param_12));
let _e737 = given.uEnergy;
let _e740 = (*swell);
param_13 = mix((abs(_e589) - _e709), (_e707 - _e702), clamp((_e666 * 1.5f), 0f, 1f));
param_14 = mix(_e715, _e702, _e666);
param_15 = mix(_e720, (((_e663 * _e589) + (vec2<f32>(-(_e723), _e726) * _e705)) / vec2(max(_e707, 0.0001f))), vec2(_e666));
let _e744 = (*kind_1);
param_16 = _e744;
param_17 = ((_e735 * (0.35f + _e737)) + (0.8f * (_e740 - 0.9f)));
tlPut_f((&param_13), (&param_14), (&param_15), (&param_16), (&param_17));
return;
}
let _e746 = (*w_1);
if (_e589 < 0f) {
phi_5188_ = -(_e663);
} else {
phi_5188_ = _e663;
}
let _e751 = phi_5188_;
param_18 = _e660;
let _e752 = tlPeak_f((&param_18));
let _e754 = given.uEnergy;
let _e757 = (*swell);
param_19 = (abs(_e589) - _e746);
let _e761 = (*w_1);
param_20 = _e761;
param_21 = _e751;
let _e762 = (*kind_1);
param_22 = _e762;
param_23 = ((_e752 * (0.35f + _e754)) + (0.8f * (_e757 - 0.9f)));
tlPut_f((&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
return;
}
fn tlThrow_f(q_2: ptr<function, vec2<f32>>, way: ptr<function, vec3<f32>>, whip: ptr<function, vec4<f32>>, loop_: ptr<function, vec4<f32>>, w_2: ptr<function, f32>, end: ptr<function, f32>, kind_2: ptr<function, f32>, swell_1: ptr<function, f32>, front_1: ptr<function, f32>) {
var e: vec2<f32>;
var g_1: vec2<f32>;
var v_1: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var phi_5170_: f32;
var phi_5171_: f32;
var phi_5173_: f32;
var phi_5181_: f32;
var phi_5183_: f32;
let _e490 = (*q_2)[0u];
let _e492 = (*whip)[1u];
let _e495 = (*whip)[2u];
let _e496 = (_e495 * _e490);
let _e501 = (*whip)[3u];
let _e502 = ((_e490 * (_e492 + _e496)) + _e501);
let _e503 = sin(_e502);
let _e506 = (*way)[0u];
let _e508 = (*way)[1u];
let _e510 = (*way)[2u];
let _e514 = (*whip)[0u];
let _e519 = (*way)[1u];
let _e520 = (*way)[2u];
let _e524 = (*whip)[0u];
let _e526 = (*whip)[1u];
let _e527 = (*whip)[2u];
let _e534 = ((_e519 + ((2f * _e520) * _e490)) + (_e524 * (_e503 + ((_e490 * cos(_e502)) * (_e526 + ((2f * _e527) * _e490))))));
let _e537 = inverseSqrt((1f + (_e534 * _e534)));
let _e539 = (*q_2)[1u];
let _e543 = (*loop_)[1u];
let _e545 = (abs(_e543) + 0.0001f);
let _e546 = (0.6f * _e545);
let _e547 = (*loop_)[1u];
let _e549 = select(1f, -1f, (_e547 < 0f));
let _e550 = (((_e539 - (_e506 + (_e490 * ((_e508 + (_e510 * _e490)) + (_e514 * _e503))))) * _e537) * _e549);
let _e552 = (*loop_)[0u];
let _e556 = (*loop_)[2u];
let _e558 = (((_e490 - _e552) / _e537) + (_e556 * _e550));
let _e561 = (*loop_)[3u];
let _e562 = (*loop_)[3u];
let _e569 = vec2<f32>((_e550 + _e546), (_e558 - (_e561 * clamp(floor(((_e558 / _e562) + 0.5f)), 0f, 1f))));
e = _e569;
let _e571 = e[1u];
let _e573 = e[1u];
let _e576 = e[0u];
let _e578 = e[0u];
let _e583 = e[1u];
let _e585 = e[0u];
g_1 = vec2<f32>(((-(_e571) * _e573) - (_e576 * ((2f * _e545) + (3f * _e578)))), ((2f * _e583) * (_e546 - _e585)));
let _e589 = e[1u];
let _e590 = e[1u];
let _e592 = e[0u];
let _e595 = e[0u];
let _e596 = e[0u];
let _e598 = e[0u];
let _e601 = (((_e589 * _e590) * (_e546 - _e592)) - ((_e595 * _e596) * (_e545 + _e598)));
let _e602 = (*loop_)[2u];
let _e604 = g_1[1u];
let _e607 = g_1[0u];
g_1[0u] = (_e607 + (_e602 * _e604));
let _e609 = g_1;
let _e611 = max(length(_e609), 0.0000001f);
let _e612 = (_e601 / _e611);
let _e613 = g_1[1u];
let _e614 = g_1[0u];
g_1 = (vec2<f32>(_e613, (_e614 * _e549)) / vec2(_e611));
let _e620 = (_e569 + vec2<f32>(_e546, 0f));
let _e621 = step(0.001f, _e545);
let _e622 = dot(_e620, _e620);
let _e625 = ((_e545 * _e545) + 0.00001f);
let _e629 = (*end);
let _e630 = (_e490 / _e629);
let _e631 = (*whip)[3u];
let _e633 = (*kind_2);
let _e634 = ((_e631 * 7f) + _e633);
let _e635 = (*w_2);
let _e637 = (0.05f + (3.5f * _e635));
let _e640 = given.uOwn[5i];
let _e641 = (_e640 > 0f);
phi_5170_ = _e637;
if _e641 {
let _e642 = (*w_2);
phi_5170_ = mix(_e637, (0.014f + (2.8f * _e642)), _e640);
}
let _e647 = phi_5170_;
let _e650 = sin(((_e490 * 13.5f) + _e634));
let _e654 = (((_e490 / _e647) + _e634) + (0.55f * _e650));
let _e655 = floor(_e654);
let _e658 = fract(((_e655 + _e634) * 0.754877f));
let _e662 = fract(((_e658 * (_e658 + 37.7f)) * 11.3f));
let _e665 = fract(((_e662 * 91.3f) + _e658));
let _e669 = e[0u];
let _e676 = (clamp(((1.8f * _e630) - 0.9f), 0f, 1f) * (1f - (_e621 * clamp((0.9f - ((1.2f * _e669) / _e546)), 0f, 1f))));
let _e678 = ((_e654 - _e655) - 0.5f);
phi_5173_ = _e676;
if (_e640 != 0f) {
if _e641 {
phi_5171_ = mix(_e676, 1f, _e640);
} else {
phi_5171_ = (_e676 * (1f + _e640));
}
let _e684 = phi_5171_;
phi_5173_ = _e684;
}
let _e686 = phi_5173_;
let _e687 = (*swell_1);
let _e693 = (_e490 * 6f);
let _e695 = given.uTime;
let _e711 = (*w_2);
(*w_2) = (_e711 * ((((_e687 * (1.2f - (0.55f * _e630))) * ((1f + (0.28f * _e650)) + (0.12f * sin(((_e693 - (_e695 * 0.35f)) + _e634))))) * (0.75f + (((0.5f * _e537) * _e537) * _e537))) * (1f + (0.3f * (_e621 / (1f + ((3f * _e622) / _e625)))))));
if (_e640 < 0f) {
let _e717 = g_1[0u];
let _e718 = g_1[1u];
let _e721 = g_1[1u];
let _e722 = g_1[0u];
let _e733 = tlBack;
let _e744 = (*w_2);
(*w_2) = (_e744 * mix(1f, (0.22f + (1.7f * pow(abs(dot(normalize(((_e733 * mix((vec2<f32>(-(_e534), 1f) * _e537), (vec2<f32>((_e717 - (_e534 * _e718)), (_e721 + (_e534 * _e722))) * _e537), vec2((_e621 * clamp((1.6f - (_e622 / _e625)), 0f, 1f))))) + vec2<f32>(0.00001f, 0.00001f))), vec2<f32>(0.28f, 0.96f))), 2f))), -(_e640)));
}
let _e751 = max(_e640, 0f);
let _e753 = (1f - (0.8f * _e751));
let _e755 = mix(0.5f, ((((0.5f * _e662) * _e662) * (1.15f - (0.75f * _e630))) * _e753), _e686);
let _e767 = (*w_2);
(*w_2) = (_e767 * mix(1f, (((0.45f + (0.5f * _e665)) + (0.5f * clamp((1f - (6f * _e755)), 0f, 1f))) * (1f + (0.7f * _e678))), _e686));
let _e789 = (*front_1);
let _e797 = (*w_2);
(*w_2) = (_e797 * (((step(_e665, ((1.35f - (0.5f * _e686)) + _e751)) * clamp(((1.2f - _e630) * 10f), 0f, 1f)) * clamp(((_e789 - _e630) * 9f), 0f, 1f)) * clamp((_e693 + 4f), 0f, 1f)));
let _e799 = g_1;
if (_e601 < 0f) {
phi_5181_ = -(abs(_e612));
} else {
phi_5181_ = abs(_e612);
}
let _e805 = phi_5181_;
let _e806 = (_e799 * _e805);
let _e819 = (_e806 + vec2<f32>((((max((abs(_e678) - (_e755 + (0.4f * clamp((1f - (4f * _e686)), 0f, 1f)))), 0f) * _e647) / _e537) * sign(_e678)), (((_e686 * (1f - (0.7f * _e751))) * (0.012f + (0.03f * clamp(((_e630 * 4f) - 3.4f), 0f, 1f)))) * (_e665 - 0.5f))));
v_1 = _e819;
let _e820 = length(_e819);
let _e821 = (*w_2);
let _e829 = ((((_e821 * 0.17f) * _e753) * step(0.4f, _e662)) * clamp((6f - (6f * _e630)), 0f, 1f));
let _e830 = length(_e806);
let _e832 = (*w_2);
phi_5183_ = _e820;
if ((_e830 - _e829) < (_e820 - _e832)) {
v_1 = _e806;
(*w_2) = _e829;
phi_5183_ = _e830;
}
let _e836 = phi_5183_;
let _e838 = v_1;
v_1 = (_e838 / vec2(max(_e836, 0.00001f)));
let _e842 = given.uLoop;
let _e851 = (*w_2);
let _e853 = tlBack;
let _e856 = v_1[0u];
let _e861 = v_1[1u];
param_24 = abs((fract((((_e630 - _e842) - (_e695 * 0.012f)) + (0.13f * _e634))) - 0.5f));
let _e866 = tlPeak_f((&param_24));
let _e868 = given.uEnergy;
let _e871 = (*swell_1);
param_25 = (_e836 - _e851);
let _e875 = (*w_2);
param_26 = _e875;
param_27 = (_e853 * (((vec2<f32>(1f, _e534) * _e856) + (vec2<f32>(-(_e534), 1f) * _e861)) * _e537));
let _e876 = (*kind_2);
param_28 = _e876;
param_29 = ((_e866 * (0.35f + _e868)) + (0.8f * (_e871 - 0.9f)));
tlPut_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
return;
}
fn tlDrops_f(q_3: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, seed: ptr<function, f32>, want: ptr<function, f32>, most: ptr<function, f32>, kind_3: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var phi_5184_: f32;
var phi_5185_: f32;
let _e484 = (*q_3);
let _e486 = (*n_2);
let _e488 = (*seed);
let _e490 = (((_e484 * vec2<f32>(0.8f, 1f)) * _e486) + vec2(_e488));
let _e491 = floor(_e490);
let _e492 = (*seed);
param_30 = (_e491 + vec2(_e492));
let _e495 = hash22_f((&param_30));
h_1 = _e495;
let _e497 = h_1[0u];
let _e500 = h_1[1u];
let _e503 = fract(((_e497 * 57.3f) + (_e500 * 13.7f)));
let _e505 = h_1[1u];
let _e508 = fract(((_e503 * 91.7f) + (_e505 * 37.1f)));
let _e509 = (*most);
let _e514 = (*want);
let _e517 = ((0.05f + (((_e509 * _e503) * _e503) * _e503)) * smoothstep(0f, 0.15f, (_e514 - _e508)));
let _e523 = h_1[1u];
let _e528 = (((((_e490 - _e491) - vec2<f32>(0.5f, 0.5f)) - ((_e495 - vec2<f32>(0.5f, 0.5f)) * 0.3f)) * vec2<f32>(1f, (1f + (0.5f * _e523)))) * vec2<f32>(1.25f, 1f));
let _e529 = length(_e528);
let _e530 = (*kind_3);
if (_e530 < 0f) {
let _e533 = fract((_e508 * 91f));
if (_e533 < 0.4f) {
phi_5185_ = 5f;
} else {
if (_e533 < 0.55f) {
phi_5184_ = 6f;
} else {
phi_5184_ = floor(((_e533 - 0.55f) * 11f));
}
let _e540 = phi_5184_;
phi_5185_ = _e540;
}
let _e542 = phi_5185_;
(*kind_3) = _e542;
}
let _e544 = (*n_2);
let _e547 = (*n_2);
param_31 = ((_e529 - _e517) / _e544);
param_32 = ((0.6f * _e517) / _e547);
param_33 = (_e528 / vec2(max(_e529, 0.0001f)));
let _e552 = (*kind_3);
param_34 = _e552;
let _e554 = given.uKeys;
param_35 = _e554;
tlPut_f((&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
return;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
let _e477 = (*p_3);
let _e478 = floor(_e477);
let _e479 = (*p_3);
let _e480 = fract(_e479);
f = ((_e480 * _e480) * (vec2<f32>(3f, 3f) - (_e480 * 2f)));
param_36 = _e478;
let _e485 = hash21_f((&param_36));
param_37 = (_e478 + vec2<f32>(1f, 0f));
let _e487 = hash21_f((&param_37));
let _e489 = f[0u];
param_38 = (_e478 + vec2<f32>(0f, 1f));
let _e492 = hash21_f((&param_38));
param_39 = (_e478 + vec2<f32>(1f, 1f));
let _e494 = hash21_f((&param_39));
let _e495 = f[0u];
let _e498 = f[1u];
return mix(mix(_e485, _e487, _e489), mix(_e492, _e494, _e495), _e498);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_40: vec2<f32>;
var param_41: f32;
var phi_5147_: f32;
var phi_5146_: f32;
var phi_5145_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
phi_5147_ = 0.5f;
phi_5146_ = 0f;
phi_5145_ = 0i;
loop {
let _e475 = phi_5147_;
let _e477 = phi_5146_;
let _e479 = phi_5145_;
local_2 = _e477;
if (_e479 < 5i) {
let _e481 = (*p_4);
param_40 = _e481;
let _e482 = noise_f((&param_40));
param_41 = 0.5f;
let _e485 = rot_f((&param_41));
let _e486 = (*p_4);
(*p_4) = (((_e485 * _e486) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_3 = (_e475 * 0.5f);
local_4 = (_e477 + (_e475 * _e482));
continue;
} else {
break;
}
continuing {
let _e496 = local_3;
phi_5147_ = _e496;
let _e499 = local_4;
phi_5146_ = _e499;
phi_5145_ = (_e479 + 1i);
}
}
let _e493 = local_2;
return _e493;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_328_: bool;
var phi_335_: bool;
var phi_342_: bool;
let _e473 = (*uv)[0u];
let _e474 = (_e473 < 0f);
phi_328_ = _e474;
if !(_e474) {
let _e476 = (*uv)[0u];
phi_328_ = (_e476 > 1f);
}
let _e479 = phi_328_;
phi_335_ = _e479;
if !(_e479) {
let _e482 = (*uv)[1u];
phi_335_ = (_e482 < 0f);
}
let _e485 = phi_335_;
phi_342_ = _e485;
if !(_e485) {
let _e488 = (*uv)[1u];
phi_342_ = (_e488 > 1f);
}
let _e491 = phi_342_;
if _e491 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e492 = (*uv);
let _e493 = textureSample(uMapT, uMapS, _e492);
return _e493;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye: vec2<f32>;
var c_6: vec2<f32>;
var lies: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var g_2: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var id: vec2<f32>;
var f_1: vec2<f32>;
var linen: vec3<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var q_4: vec2<f32>;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var W: vec4<f32>;
var E: vec2<f32>;
var whip_1: vec4<f32>;
var m: mat2x2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: vec3<f32>;
var param_69: vec4<f32>;
var param_70: vec4<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var A: vec4<f32>;
var B: vec4<f32>;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var hv: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var sh: vec2<f32>;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec4<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var lit: vec3<f32>;
var param_107: f32;
var param_108: f32;
var phi_5333_: f32;
var phi_5191_: vec2<f32>;
var phi_5302_: f32;
var phi_5274_: f32;
var phi_5192_: f32;
var phi_5237_: f32;
var phi_5193_: i32;
var phi_5418_: vec3<f32>;
var phi_5419_: vec3<f32>;
var phi_5420_: vec3<f32>;
var phi_5194_: vec2<f32>;
var phi_5195_: vec2<f32>;
var phi_5196_: vec2<f32>;
var phi_5197_: f32;
var phi_5198_: f32;
var phi_5200_: vec3<f32>;
var phi_5199_: vec3<f32>;
var phi_5201_: vec3<f32>;
var phi_5202_: mat2x2<f32>;
var phi_5203_: f32;
var phi_5204_: f32;
var phi_5205_: i32;
var phi_5374_: f32;
var phi_5375_: f32;
var phi_5376_: f32;
var phi_5400_: f32;
var phi_5390_: vec2<f32>;
var phi_5380_: f32;
var phi_5381_: f32;
var phi_5382_: f32;
var phi_5403_: f32;
var phi_5404_: f32;
var phi_5206_: i32;
var phi_5342_: f32;
var phi_5364_: f32;
var phi_5346_: vec2<f32>;
var phi_5347_: vec2<f32>;
var phi_5348_: vec2<f32>;
var phi_5349_: vec2<f32>;
var phi_5370_: f32;
var phi_5371_: f32;
var phi_5207_: vec2<f32>;
var phi_5215_: vec3<f32>;
var phi_5216_: vec3<f32>;
var phi_5218_: vec3<f32>;
var phi_5246_: vec3<f32>;
var phi_5247_: vec3<f32>;
var phi_5248_: vec3<f32>;
var phi_5249_: vec3<f32>;
var phi_5338_: vec3<f32>;
var phi_5339_: vec3<f32>;
var phi_5340_: f32;
var phi_5341_: f32;
let _e564 = given.uVar;
let _e565 = (_e564 < 0.5f);
let _e568 = given.uRes[1u];
let _e571 = given.uRes[0u];
let _e573 = clamp((_e568 / _e571), 1f, 1.45f);
let _e574 = (*p_5);
(*p_5) = (_e574 * _e573);
tlPx = (_e573 / _e568);
let _e577 = (*p_5);
eye = _e577;
let _e580 = given.uOwn[6i];
phi_5333_ = 0f;
if (_e580 > 0f) {
let _e584 = (*p_5)[1u];
let _e587 = max((1f - ((1.45f * _e580) * _e584)), 0.12f);
let _e589 = (*p_5)[0u];
let _e591 = (*p_5)[1u];
(*p_5) = ((vec2<f32>((_e589 * 1.25f), ((_e591 * 1.35f) + (0.08f * _e580))) / vec2(_e587)) * mix(1f, 0.8f, _e580));
let _e600 = (*p_5);
(*p_5) = mix(_e577, _e600, vec2(clamp((_e580 * 2.5f), 0f, 1f)));
let _e608 = tlPx;
tlPx = (_e608 / _e587);
phi_5333_ = (_e580 * (1f - smoothstep(0.25f, 1f, _e587)));
}
let _e611 = phi_5333_;
let _e612 = (_e580 < 0f);
let _e613 = !(_e565);
let _e614 = (_e612 && _e613);
phi_5302_ = 0f;
phi_5274_ = 1f;
if _e614 {
let _e615 = -(_e580);
let _e617 = (0.45f / max(_e615, 0.0001f));
let _e618 = length(_e577);
let _e619 = (_e618 / _e617);
let _e623 = sqrt(max((1f - (_e619 * _e619)), 0f));
let _e624 = tlPx;
let _e626 = tlPx;
if (_e619 < 1f) {
phi_5191_ = (_e577 * mix(1f, ((asin(min(_e619, 0.999f)) / max(_e619, 0.001f)) * 0.95f), _e615));
} else {
phi_5191_ = vec2<f32>(9f, 9f);
}
let _e639 = phi_5191_;
(*p_5) = _e639;
let _e641 = tlPx;
tlPx = (_e641 / max(_e623, 0.25f));
let _e644 = (_e577 / vec2(_e617));
phi_5302_ = (1f - smoothstep(-(_e624), _e626, (_e618 - _e617)));
phi_5274_ = mix(1f, (0.16f + clamp(dot(vec3<f32>(_e644.x, _e644.y, _e623), vec3<f32>(-0.48f, 0.5f, 0.72f)), 0f, 1f)), _e615);
}
let _e653 = phi_5302_;
let _e655 = phi_5274_;
if (_e612 && _e565) {
let _e657 = -(_e580);
let _e659 = (-0.32258067f / _e580);
let _e661 = eye[0u];
let _e663 = eye[1u];
let _e669 = vec2<f32>(_e661, ((_e659 - _e663) - ((0.1f + (_e580 * -0.2f)) * _e657)));
c_6 = _e669;
let _e670 = length(_e669);
if (_e670 > 0.0001f) {
let _e673 = c_6[0u];
let _e675 = c_6[1u];
phi_5192_ = atan2(_e673, _e675);
} else {
phi_5192_ = 0f;
}
let _e678 = phi_5192_;
(*p_5) = vec2<f32>((_e678 * _e659), (_e659 - _e670));
let _e684 = (*p_5)[0u];
(*p_5)[0u] = (_e684 * mix(1f, 0.95f, _e657));
}
let _e686 = (*p_5);
lies = select(_e686, _e577, vec2(_e612));
let _e691 = given.uOwn[7i];
let _e692 = (_e691 < 0f);
if _e692 {
let _e694 = (*p_5)[0u];
let _e695 = (*p_5)[0u];
let _e696 = (*p_5)[0u];
(*p_5)[0u] = mix(_e694, ((sqrt(((_e695 * _e696) + 0.00001f)) * 1.25f) - 0.12f), -(_e691));
}
let _e704 = (_e691 > 0f);
phi_5237_ = 0f;
if _e704 {
let _e706 = (*p_5)[0u];
let _e709 = (*p_5)[1u];
param_42 = vec2<f32>((_e706 * 2.2f), ((_e709 * 0.5f) + 7f));
let _e713 = noise_f((&param_42));
let _e714 = (*p_5)[0u];
let _e718 = (*p_5)[1u];
let _e720 = (*p_5)[0u];
let _e727 = given.uTime;
let _e729 = (*p_5)[0u];
let _e734 = ((((_e714 * 8.5f) + (3.4f * _e713)) + ((0.8f * _e718) * sin(((_e720 * 2f) + 1f)))) + (0.25f * sin(((_e727 * 0.21f) + (_e729 * 2f)))));
let _e744 = (((cos(_e734) + (0.35f * cos(((_e734 * 2.3f) + 1f)))) * _e691) * (0.75f + (0.5f * _e713)));
let _e748 = (*p_5)[0u];
(*p_5)[0u] = (_e748 + ((0.05f * _e691) * sin(_e734)));
let _e751 = (*p_5)[1u];
(*p_5)[1u] = (_e751 + (0.02f * _e744));
let _e753 = (*p_5);
lies = _e753;
phi_5237_ = _e744;
}
let _e755 = phi_5237_;
let _e757 = given.uDrone;
let _e759 = given.uPad;
let _e761 = given.uTexture;
let _e763 = given.uPhrase;
tlHeard = vec4<f32>(_e757, _e759, _e761, _e763);
let _e766 = given.uHits;
let _e769 = given.uLow;
let _e771 = given.uLevel;
let _e773 = given.uMic;
tlHeardToo = vec3<f32>((0.35f * _e766), _e769, min((_e771 + (0.7f * _e773)), 1.3f));
let _e779 = given.uTime;
let _e783 = (2.2f + (0.22f * sin((_e779 * 0.07f))));
tlL = normalize(vec3<f32>(cos(_e783), sin(_e783), 0.95f));
let _e788 = tlL;
tlH = normalize((_e788 + vec3<f32>(0f, 0f, 1f)));
let _e792 = (*p_5)[0u];
let _e796 = (*p_5)[1u];
param_43 = vec2<f32>(((_e792 * 0.56179774f) + 0.5f), (0.5f - _e796));
let _e799 = piece_f((&param_43));
tlMap = _e799.w;
let _e801 = (*p_5);
param_44 = ((_e801 * 30f) + vec2<f32>(0f, (_e779 * 0.03f)));
let _e806 = noise_f((&param_44));
tlWob = (_e806 - 0.5f);
let _e809 = given.uSpace;
tlReach = mix(0.8f, 1.9f, _e809);
let _e812 = given.uTone;
tlDark = mix(0.65f, 0.85f, _e812);
tlTop = vec4<f32>(0f, 0f, 0f, 0.01f);
tlTopIs = vec3<f32>(5f, 0f, 0f);
tlLow = vec2<f32>(5f, 0f);
tlSoak = 1f;
tlShade = 1f;
phi_5193_ = 0i;
loop {
let _e815 = phi_5193_;
if (_e815 < 7i) {
let _e819 = given.uOwn[4i];
if (_e819 > 0f) {
if (_e815 < 5i) {
let _e824 = given.uKind[_e815];
phi_5419_ = _e824;
} else {
if (_e815 < 6i) {
let _e828 = given.uKind[0i];
phi_5418_ = _e828;
} else {
phi_5418_ = vec3<f32>(0.9f, 0.86f, 0.78f);
}
let _e830 = phi_5418_;
phi_5419_ = _e830;
}
let _e832 = phi_5419_;
phi_5420_ = (_e832 * _e819);
} else {
phi_5420_ = vec3<f32>(0f, 0f, 0f);
}
let _e835 = phi_5420_;
tlInk[_e815] = _e835;
continue;
} else {
break;
}
continuing {
phi_5193_ = (_e815 + 1i);
}
}
let _e838 = lies;
let _e840 = tlWob;
let _e843 = ((_e838 * 150f) + vec2((0.6f * _e840)));
g_2 = _e843;
if _e565 {
let _e845 = g_2[0u];
let _e848 = g_2[1u];
phi_5194_ = vec2<f32>((_e845 * 0.045f), (_e848 * 0.9f));
} else {
let _e851 = lies;
phi_5194_ = (_e851 * vec2<f32>(7f, 160f));
}
let _e854 = phi_5194_;
param_45 = _e854;
let _e855 = noise_f((&param_45));
if _e565 {
let _e857 = g_2[0u];
let _e861 = g_2[1u];
phi_5195_ = vec2<f32>(((_e857 * 0.9f) + 9f), (_e861 * 0.045f));
} else {
let _e864 = lies;
phi_5195_ = (_e864 * vec2<f32>(30f, 420f));
}
let _e867 = phi_5195_;
param_46 = _e867;
let _e868 = noise_f((&param_46));
if _e565 {
let _e869 = lies;
phi_5196_ = (_e869 * 5f);
} else {
let _e871 = lies;
phi_5196_ = ((_e871 * 2.6f) + vec2<f32>(4f, 4f));
}
let _e875 = phi_5196_;
param_47 = _e875;
let _e876 = noise_f((&param_47));
let _e877 = floor(_e843);
id = _e877;
f_1 = ((_e843 - _e877) - vec2<f32>(0.5f, 0.5f));
let _e881 = id[0u];
let _e883 = id[1u];
let _e884 = (_e881 + _e883);
let _e889 = ((_e884 - (floor((_e884 / 2f)) * 2f)) < 0.5f);
if _e889 {
let _e891 = f_1[0u];
let _e892 = f_1[0u];
phi_5197_ = (_e891 * _e892);
} else {
let _e895 = f_1[1u];
let _e896 = f_1[1u];
phi_5197_ = (_e895 * _e896);
}
let _e899 = phi_5197_;
let _e902 = tlPx;
let _e906 = ((0.5f - (4f * _e899)) * clamp((1.6f - (330f * _e902)), 0f, 1f));
if _e889 {
let _e913 = id[0u];
phi_5198_ = _e913;
} else {
let _e914 = id[1u];
phi_5198_ = (_e914 + 71f);
}
let _e917 = phi_5198_;
param_48 = _e917;
let _e918 = hash11_f((&param_48));
let _e925 = (vec3<f32>(0.83f, 0.78f, 0.69f) * ((((0.97f + (0.08f * _e906)) + (0.07f * ((_e855 + _e868) - 1f))) + (0.05f * (_e918 - 0.5f))) + (0.05f * (_e876 - 0.5f))));
linen = _e925;
let _e926 = (*p_5);
let _e927 = (_e926 - vec2<f32>(-0.45f, 0.35f));
let _e928 = dot(_e927, _e927);
let _e931 = exp((_e928 * -1.3f));
let _e946 = select(((vec3<f32>(0.034f, 0.033f, 0.036f) + ((vec3<f32>(0.07f, 0.074f, 0.082f) * _e931) * (0.55f + (0.45f * _e876)))) + vec3(((0.011f * ((_e855 + (0.6f * _e868)) - 0.8f)) * (0.4f + _e931)))), _e925, vec3(_e565));
let _e949 = given.uOwn[3i];
let _e950 = (_e949 > 0f);
phi_5199_ = _e946;
if _e950 {
if _e565 {
let _e953 = given.uKind[0i];
let _e958 = linen[0u];
phi_5200_ = mix(_e946, (((vec3<f32>(0.025f, 0.025f, 0.025f) + ((_e953 * 0.36f) * _e953)) * (1f + (2.2f * (_e958 - 0.8f)))) * (0.8f + (0.4f * _e876))), vec3(_e949));
} else {
let _e968 = lies;
param_49 = ((_e968 * vec2<f32>(3f, 11f)) + vec2((2f * _e876)));
let _e973 = noise_f((&param_49));
phi_5200_ = mix(_e946, (vec3<f32>(0.8f, 0.785f, 0.75f) * (((0.93f + (0.1f * _e973)) + (0.05f * _e876)) + (0.03f * (_e855 - 0.5f)))), vec3(_e949));
}
let _e985 = phi_5200_;
phi_5199_ = _e985;
}
let _e987 = phi_5199_;
phi_5201_ = _e987;
if (_e949 < 0f) {
let _e989 = lies;
param_50 = ((_e989 * 1.7f) + vec2<f32>(5f, 5f));
let _e992 = fbm_f((&param_50));
let _e993 = lies;
param_51 = floor((_e993 * 620f));
let _e996 = hash21_f((&param_51));
let _e998 = lies[1u];
let _e1000 = lies;
param_52 = (_e1000 * vec2<f32>(1.6f, 3f));
let _e1002 = noise_f((&param_52));
let _e1010 = given.uKind[1i];
phi_5201_ = mix(_e987, (((_e1010 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1010 * 0.5f))) * (((0.66f + (0.5f * _e992)) + (0.12f * (_e996 - 0.5f))) + ((0.07f * sin((((_e998 * 46f) + (5f * _e1002)) + (2f * _e876)))) * smoothstep(0.35f, 0.7f, _e992)))) + vec3((0.05f * step(0.985f, _e996)))), vec3(-(_e949)));
}
let _e1032 = phi_5201_;
if _e565 {
phi_5202_ = mat2x2<f32>(vec2<f32>(-0.848f, -0.53f), vec2<f32>(0.53f, -0.848f));
} else {
phi_5202_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
}
let _e1034 = phi_5202_;
let _e1035 = (*p_5);
if _e565 {
phi_5203_ = (0.0012f * _e906);
} else {
phi_5203_ = 0f;
}
let _e1041 = phi_5203_;
let _e1045 = tlWob;
let _e1046 = tlWob;
let _e1051 = (_e1034 * (((_e1035 - select(vec2<f32>(0f, 0f), vec2<f32>(0.95f, -0.62f), vec2(_e565))) + vec2(_e1041)) + (vec2<f32>(_e1045, (_e876 * _e1046)) * select(0.0025f, 0.004f, _e565))));
q_4 = _e1051;
let _e1052 = tlL;
let _e1053 = tlL;
let _e1055 = (_e1034 * _e1053.xy);
tlL[0u] = _e1055.x;
tlL[1u] = _e1055.y;
let _e1061 = q_4[1u];
let _e1063 = q_4[0u];
let _e1066 = (_e1061 * (3f - (0.8f * _e1063)));
if _e565 {
let _e1070 = q_4[0u];
phi_5204_ = (exp((-(_e1066) * _e1066)) * (1f - smoothstep(0.6f, 1.95f, _e1070)));
} else {
let _e1074 = (*p_5);
let _e1075 = (*p_5);
let _e1076 = dot(_e1074, _e1075);
phi_5204_ = (0.14f + (0.2f * exp((_e1076 * -5f))));
}
let _e1083 = phi_5204_;
let _e1087 = given.uKeys;
let _e1091 = (_e1083 * ((0.4f + (1.2f * _e876)) * (1f + (0.8f * _e1087))));
let _e1094 = tlMap;
let _e1097 = select(6f, -1f, _e565);
param_53 = _e1051;
param_54 = 52f;
param_55 = 13.7f;
param_56 = ((0.5f * _e1091) + (select(0.14f, 0.35f, _e565) * _e1094));
param_57 = 0.3f;
param_58 = _e1097;
tlDrops_f((&param_53), (&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
let _e1101 = tlMap;
param_59 = _e1051;
param_60 = 19f;
param_61 = 3.1f;
param_62 = ((select(0.1f, 0.28f, _e565) * _e1091) + (select(0.04f, 0.18f, _e565) * _e1101));
param_63 = 0.2f;
param_64 = _e1097;
tlDrops_f((&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
if _e565 {
let _e1105 = tlHeard[2u];
tlHeard[2u] = (_e1105 * 2.4f);
}
let _e1109 = given.uEnergy;
let _e1111 = (select(0.26f, 0.42f, _e565) + (0.36f * _e1109));
let _e1113 = tlMap;
let _e1115 = (select(1f, 0.85f, _e565) + (0.45f * _e1113));
phi_5205_ = select(12i, 0i, _e565);
loop {
let _e1118 = phi_5205_;
if (_e1118 < 12i) {
let _e1121 = table_0[_e1118];
W = _e1121;
let _e1123 = table_1[_e1118];
E = _e1123;
let _e1124 = f32(_e1118);
let _e1126 = E[0u];
let _e1127 = floor(_e1126);
let _e1128 = (_e1118 == 11i);
let _e1133 = (_e1124 * 0.382f);
let _e1136 = (_e1124 * 2.4f);
whip_1 = vec4<f32>(0.045f, (2.6f + (2.4f * fract((_e1124 * 0.618f)))), (1.8f * fract(_e1133)), _e1136);
let _e1139 = W[3u];
let _e1142 = given.uOwn[2i];
phi_5400_ = _e1139;
if (_e1142 != 0f) {
if (_e1142 > 0f) {
if _e1128 {
phi_5375_ = 2f;
} else {
let _e1148 = (_e1124 - (floor((_e1124 / 3f)) * 3f));
if (_e1148 < 0.5f) {
phi_5374_ = 3f;
} else {
phi_5374_ = select(0f, 2.4f, ((_e1148 < 1.5f) && (_e1124 > 5f)));
}
let _e1155 = phi_5374_;
phi_5375_ = _e1155;
}
let _e1157 = phi_5375_;
phi_5376_ = mix(1f, _e1157, _e1142);
} else {
phi_5376_ = exp2((1.3f * _e1142));
}
let _e1162 = phi_5376_;
phi_5400_ = (_e1139 * _e1162);
}
let _e1165 = phi_5400_;
let _e1168 = given.uOwn[0i];
phi_5390_ = _e1051;
if (_e1168 > 0f) {
param_65 = ((_e1168 * ((_e1136 - 6f) - (6.2832f * floor(_e1133)))) * select(0.75f, 0.2f, _e1128));
let _e1177 = rot_f((&param_65));
m = _e1177;
let _e1183 = W[0u];
let _e1190 = m[0][0u];
let _e1193 = m[1][0u];
let _e1196 = m[0][1u];
let _e1199 = m[1][1u];
tlBack = mat2x2<f32>(vec2<f32>(_e1190, _e1193), vec2<f32>(_e1196, _e1199));
let _e1204 = E[0u];
E[0u] = (_e1204 + (0.06f * _e1168));
phi_5390_ = ((_e1177 * (_e1051 - vec2<f32>(1.134f, -0.022f))) + vec2<f32>((1.134f - (0.12f * _e1168)), (-0.022f + (_e1183 * _e1168))));
}
let _e1207 = phi_5390_;
if (_e1168 < 0f) {
let _e1211 = W;
let _e1213 = (_e1211.xyz * (1f + (0.9f * _e1168)));
W[0u] = _e1213.x;
W[1u] = _e1213.y;
W[2u] = _e1213.z;
let _e1220 = E[0u];
E[0u] = mix(_e1220, ((_e1127 + 0.17f) + (0.002f * _e1124)), -(_e1168));
}
let _e1228 = given.uOwn[1i];
if (_e1228 > 0f) {
let _e1233 = whip_1[0u];
whip_1[0u] = (_e1233 * (1f + (0.55f * _e1228)));
let _e1238 = whip_1[1u];
whip_1[1u] = (_e1238 * (1f + (0.4f * _e1228)));
let _e1243 = W[2u];
W[2u] = (_e1243 * (1f - (0.5f * _e1228)));
let _e1246 = E[1u];
if (_e1246 == 0f) {
phi_5380_ = ((0.19f * _e1228) * select(-1f, 1f, ((_e1124 - (floor((_e1124 / 2f)) * 2f)) < 0.5f)));
} else {
let _e1256 = E[1u];
phi_5380_ = (_e1256 * (1f + (0.25f * _e1228)));
}
let _e1261 = phi_5380_;
E[1u] = _e1261;
}
if (_e1228 < 0f) {
let _e1263 = (1f + _e1228);
let _e1265 = whip_1[0u];
whip_1[0u] = (_e1265 * _e1263);
let _e1268 = W[2u];
W[2u] = (_e1268 * _e1263);
let _e1271 = E[1u];
E[1u] = (_e1271 * _e1263);
let _e1276 = W[0u];
W[0u] = (_e1276 * (1f - (0.5f * _e1228)));
}
let _e1279 = E[1u];
if (_e1279 == 0f) {
phi_5381_ = -3f;
} else {
phi_5381_ = (0.82f + (0.25f * fract((_e1124 * 0.41f))));
}
let _e1286 = phi_5381_;
let _e1287 = E[1u];
let _e1288 = E[1u];
if (abs((_e1127 - 3.5f)) < 2f) {
phi_5382_ = 9f;
} else {
let _e1299 = E[1u];
phi_5382_ = ((1.9f * abs(_e1299)) + 0.01f);
}
let _e1304 = phi_5382_;
let _e1306 = E[0u];
if _e1128 {
let _e1310 = given.uCue;
phi_5403_ = (1.2f * smoothstep(0f, 0.4f, _e1310));
} else {
param_66 = _e1127;
let _e1313 = tlLevel_f((&param_66));
phi_5403_ = (_e1115 + (_e1111 * _e1313));
}
let _e1317 = phi_5403_;
if _e1128 {
let _e1319 = given.uCue;
phi_5404_ = (0.6f + (1.1f * (1f - _e1319)));
} else {
phi_5404_ = 9f;
}
let _e1324 = phi_5404_;
param_67 = _e1207;
let _e1325 = W;
param_68 = _e1325.xyz;
let _e1327 = whip_1;
param_69 = _e1327;
param_70 = vec4<f32>(_e1286, _e1287, (sign(-(_e1288)) * (1f + (0.3f * fract((_e1124 * 0.71f))))), _e1304);
param_71 = _e1165;
param_72 = (10f * (_e1306 - _e1127));
param_73 = _e1127;
param_74 = _e1317;
param_75 = _e1324;
tlThrow_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
continue;
} else {
break;
}
continuing {
phi_5205_ = (_e1118 + 1i);
}
}
tlBack = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_5206_ = select(0i, 6i, _e565);
loop {
let _e1331 = phi_5206_;
if (_e1331 < 6i) {
let _e1334 = table_2[_e1331];
A = _e1334;
let _e1336 = table_3[_e1331];
B = _e1336;
let _e1339 = table_4[_e1331][0u];
let _e1343 = given.uOwn[2i];
phi_5364_ = _e1339;
if (_e1343 != 0f) {
if (_e1343 > 0f) {
phi_5342_ = mix(1f, select(2.6f, 0f, ((_e1331 == 1i) || (_e1331 == 3i))), _e1343);
} else {
phi_5342_ = exp2((1.2f * _e1343));
}
let _e1354 = phi_5342_;
phi_5364_ = (_e1339 * _e1354);
}
let _e1357 = phi_5364_;
let _e1360 = given.uOwn[0i];
if (_e1360 > 0f) {
let _e1362 = A;
let _e1364 = (_e1331 == 0i);
if _e1364 {
phi_5349_ = vec2<f32>(-0.48f, 0.16f);
} else {
if (_e1331 == 1i) {
phi_5348_ = vec2<f32>(0.5f, 0.2f);
} else {
if (_e1331 == 2i) {
phi_5347_ = vec2<f32>(-0.2f, -0.24f);
} else {
if (_e1331 == 3i) {
phi_5346_ = vec2<f32>(0.42f, -0.26f);
} else {
phi_5346_ = select(vec2<f32>(0.1f, 0f), vec2<f32>(0.06f, 0.22f), vec2((_e1331 == 4i)));
}
let _e1372 = phi_5346_;
phi_5347_ = _e1372;
}
let _e1374 = phi_5347_;
phi_5348_ = _e1374;
}
let _e1376 = phi_5348_;
phi_5349_ = _e1376;
}
let _e1378 = phi_5349_;
let _e1380 = mix(_e1362.xy, _e1378, vec2(_e1360));
A[0u] = _e1380.x;
A[1u] = _e1380.y;
let _e1390 = A;
let _e1392 = (_e1390.zw * (1f - (select(0.45f, 0.62f, (_e1364 || (_e1331 == 4i))) * _e1360)));
A[2u] = _e1392.x;
A[3u] = _e1392.y;
}
if (_e1360 < 0f) {
let _e1398 = (1f + _e1360);
let _e1399 = A;
let _e1401 = (_e1399.xy * _e1398);
A[0u] = _e1401.x;
A[1u] = _e1401.y;
let _e1407 = B[0u];
let _e1408 = -(_e1360);
B[0u] = mix(_e1407, 0.25f, _e1408);
let _e1410 = A;
let _e1416 = mix(_e1410.zw, (vec2<f32>(0.9f, 0.46f) * (1f - (0.15f * f32(_e1331)))), vec2(_e1408));
A[2u] = _e1416.x;
A[3u] = _e1416.y;
let _e1422 = B[2u];
B[2u] = (_e1422 * _e1398);
}
let _e1426 = given.uOwn[1i];
if (_e1426 > 0f) {
let _e1431 = B[1u];
B[1u] = (_e1431 * (1f - (0.3f * _e1426)));
let _e1433 = A;
let _e1436 = A[2u];
let _e1441 = mix(_e1433.zw, vec2((0.25f + (0.28f * _e1436))), vec2(_e1426));
A[2u] = _e1441.x;
A[3u] = _e1441.y;
let _e1448 = A[1u];
A[1u] = (_e1448 * (1f + (0.8f * _e1426)));
}
if (_e1426 < 0f) {
let _e1454 = A[3u];
A[3u] = (_e1454 * (1f + (0.55f * _e1426)));
let _e1459 = B[2u];
B[2u] = (_e1459 * (1f + (0.7f * _e1426)));
let _e1464 = A[2u];
A[2u] = (_e1464 * (1f - (0.1f * _e1426)));
}
let _e1466 = (_e1331 == 5i);
if _e1466 {
let _e1468 = given.uCue;
phi_5370_ = (1.2f * smoothstep(0f, 0.4f, _e1468));
} else {
let _e1473 = table_4[_e1331][1u];
param_76 = _e1473;
let _e1474 = tlLevel_f((&param_76));
phi_5370_ = (_e1115 + (_e1111 * _e1474));
}
let _e1478 = phi_5370_;
if _e1466 {
let _e1480 = given.uCue;
phi_5371_ = (7f + (13f * (1f - _e1480)));
} else {
phi_5371_ = 999f;
}
let _e1485 = phi_5371_;
param_77 = _e1051;
let _e1486 = A;
param_78 = _e1486.xy;
let _e1489 = B[0u];
param_79 = _e1489;
param_80 = _e1486.zw;
let _e1492 = B[1u];
param_81 = _e1492;
let _e1494 = B[2u];
param_82 = _e1494;
let _e1496 = B[3u];
param_83 = _e1496;
param_84 = _e1357;
let _e1499 = table_4[_e1331][1u];
param_85 = _e1499;
param_86 = _e1478;
param_87 = _e1485;
tlSwing_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
continue;
} else {
break;
}
continuing {
phi_5206_ = (_e1331 + 1i);
}
}
if _e565 {
phi_5207_ = vec2<f32>(1.12f, -0.27f);
} else {
phi_5207_ = vec2<f32>((-0.42f - (0.72f * min(_e691, 0f))), -0.26f);
}
let _e1506 = phi_5207_;
let _e1515 = ((_e1051 - _e1506) - vec2<f32>((0.1f * sin((_e779 * 0.11f))), (0.05f * sin((_e779 * 0.083f)))));
hv = _e1515;
let _e1517 = hv[1u];
let _e1519 = hv[0u];
let _e1521 = atan2(_e1517, (_e1519 + 0.00001f));
let _e1522 = hv[0u];
let _e1525 = (_e1522 - (0.32f * (1f - _e766)));
let _e1526 = length(_e1515);
let _e1542 = ((0.034f * sqrt(_e766)) * ((1f + (0.12f * sin(((_e1521 * 3f) + 1f)))) + ((0.09f * sin((_e1521 * 8f))) * sin(((_e1521 * 5f) + 2f)))));
param_88 = (_e1526 - _e1542);
param_89 = (0.4f * _e1542);
param_90 = (_e1515 / vec2(max(_e1526, 0.0001f)));
param_91 = 4f;
param_92 = _e766;
tlPut_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e1554 = hv[1u];
let _e1555 = hv[1u];
let _e1558 = hv[0u];
param_93 = _e1051;
param_94 = 30f;
param_95 = 29.3f;
param_96 = ((1.2f * clamp((_e766 * 1.4f), 0f, 1f)) * exp((((-(_e1525) * _e1525) * 45f) - (((_e1554 * _e1555) * 90f) / (1f + (8f * max(_e1558, 0f)))))));
param_97 = 0.32f;
param_98 = 4f;
tlDrops_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98));
let _e1566 = (_e1051 * 62f);
let _e1567 = floor(_e1566);
param_99 = (_e1567 + vec2<f32>(9f, 9f));
let _e1569 = hash22_f((&param_99));
sh = _e1569;
let _e1570 = dot(_e1515, _e1515);
let _e1577 = (_e766 * exp(((_e1570 * -30f) - ((20f * _e1525) * _e1525))));
param_100 = 4f;
let _e1584 = tlEnamel_f((&param_100));
let _e1586 = sh[1u];
let _e1588 = sh[1u];
let _e1592 = sh[0u];
let _e1600 = tlPx;
let _e1610 = mix(_e1032, _e1584, vec3(((0.85f * clamp((((((0.16f + ((0.2f * _e1586) * _e1588)) * smoothstep(0f, 0.4f, (_e1577 - (0.4f * fract((_e1592 * 57f)))))) - length((((_e1566 - _e1567) - vec2<f32>(0.5f, 0.5f)) - ((_e1569 - vec2<f32>(0.5f, 0.5f)) * 0.6f)))) / (62f * _e1600)) + 0.5f), 0f, 1f)) * clamp((8f * _e1577), 0f, 1f))));
let _e1613 = (-(_e1526) * _e1526);
let _e1618 = given.uCue;
let _e1620 = (((0.9f * _e766) * exp((_e1613 * 9f))) + (0.8f * _e1618));
let _e1621 = tlTop;
let _e1623 = (_e1621.xy * _e1034);
tlTop[0u] = _e1623.x;
tlTop[1u] = _e1623.y;
tlL = _e1052;
let _e1628 = tlSoak;
let _e1629 = tlSoak;
phi_5215_ = _e1610;
if _e565 {
phi_5215_ = mix(_e1610, (_e1610 * vec3<f32>(0.8f, 0.71f, 0.57f)), vec3((0.55f / (1f + ((_e1628 * _e1629) * mix(60000f, 16000f, _e809))))));
}
let _e1639 = phi_5215_;
let _e1641 = tlLow[0u];
param_101 = _e1641;
let _e1642 = tlEnamel_f((&param_101));
let _e1645 = tlLow[1u];
let _e1649 = tlTopIs[0u];
param_102 = _e1649;
let _e1650 = tlEnamel_f((&param_102));
let _e1652 = tlTopIs[2u];
let _e1654 = tlTop;
param_103 = _e1654;
param_104 = _e1650;
param_105 = (_e1652 + _e1620);
let _e1655 = tlWet_f((&param_103), (&param_104), (&param_105));
let _e1657 = tlTopIs[1u];
let _e1659 = mix(mix(_e1639, (_e1642 * 0.95f), vec3(_e1645)), _e1655, vec3(_e1657));
let _e1662 = given.uOwn[4i];
phi_5218_ = _e1659;
if (_e1662 < 0f) {
let _e1665 = tlTop[3u];
let _e1668 = tlTop[2u];
let _e1671 = clamp((-(_e1668) / max(_e1665, 0.0001f)), 0f, 1f);
let _e1672 = tlSoak;
let _e1674 = abs((_e1672 - 0.0018f));
let _e1678 = tlTopIs[1u];
let _e1681 = tlTop;
let _e1688 = (dot(_e1681.xy, normalize(_e1052.xy)) * (1f - (_e1671 * _e1671)));
let _e1689 = tlTopIs[0u];
if (_e1689 > 4.5f) {
phi_5216_ = vec3<f32>(0.6f, 0.6f, 0.6f);
} else {
let _e1691 = tlTopIs[0u];
let _e1696 = given.uKind[i32(min(_e1691, 4f))];
phi_5216_ = (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1696 * 0.9f));
}
let _e1700 = phi_5216_;
let _e1715 = (((_e1032 * mix(vec3<f32>(0.5f, 0.5f, 0.5f), vec3<f32>(1f, 1f, 1f), vec3((0.5f - (0.5f * _e1688))))) * (0.72f + (0.28f * (1f - _e1671)))) + (((_e1032 * 0.28f) + vec3<f32>(0.1f, 0.1f, 0.1f)) * max(-(_e1688), 0f)));
let _e1717 = tlTopIs[2u];
let _e1719 = tlTopIs[0u];
param_106 = _e1719;
let _e1720 = tlLevel_f((&param_106));
let _e1731 = tlTopIs[1u];
let _e1734 = -(_e1662);
let _e1737 = tlShade;
tlShade = mix(_e1737, 1f, _e1734);
phi_5218_ = mix(_e1659, mix((_e1032 * (1f + (0.16f * (exp((_e1674 * -520f)) * (1f - _e1678))))), mix(_e1715, (_e1715 * _e1700), vec3((0.35f + (0.35f * clamp(((_e1717 + _e1620) + (0.6f * _e1720)), 0f, 1f))))), vec3(_e1731)), vec3(_e1734));
}
let _e1740 = phi_5218_;
phi_5246_ = _e1740;
if (_e1662 > 0f) {
let _e1743 = tlGlow;
lit = ((_e1032 * 0.12f) + (_e1743 * 0.6f));
let _e1746 = tlTopIs[1u];
let _e1748 = tlTop[2u];
let _e1751 = tlTop[3u];
let _e1757 = tlTopIs[0u];
param_107 = _e1757;
let _e1758 = tlEnamel_f((&param_107));
let _e1762 = tlTopIs[0u];
param_108 = _e1762;
let _e1763 = tlLevel_f((&param_108));
let _e1766 = tlTopIs[2u];
let _e1772 = lit;
let _e1773 = (_e1772 + (((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1758 * 0.65f)) * (_e1746 * clamp((-(_e1748) / max((0.55f * _e1751), 0.0001f)), 0f, 1f))) * ((0.55f + (0.5f * _e1763)) + (0.5f * min((_e1766 + _e1620), 1f)))));
lit = _e1773;
let _e1775 = lit[0u];
let _e1777 = lit[1u];
let _e1780 = lit[2u];
let _e1788 = tlShade;
tlShade = mix(_e1788, 1f, _e1662);
phi_5246_ = mix(_e1740, (_e1773 / vec3((1f + (0.35f * max(max(_e1775, _e1777), _e1780))))), vec3(_e1662));
}
let _e1791 = phi_5246_;
phi_5247_ = _e1791;
if _e704 {
phi_5247_ = (_e1791 * clamp(((0.82f - (0.34f * _e755)) + ((0.06f * _e755) * _e755)), 0.12f, 1.12f));
}
let _e1800 = phi_5247_;
phi_5248_ = _e1800;
if _e692 {
let _e1803 = eye[0u];
let _e1804 = abs(_e1803);
phi_5248_ = (_e1800 * (1f + ((_e691 * 0.3f) * exp((_e1804 * -90f)))));
}
let _e1812 = phi_5248_;
phi_5249_ = _e1812;
if _e613 {
let _e1815 = (_e766 * exp((_e1613 * 26f)));
let _e1818 = given.uKind[4i];
let _e1822 = -(_e1662);
phi_5249_ = mix(_e1812, ((_e1818 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1818 * 0.5f))) + (_e1032 * (0.25f * max(_e1822, 0f)))), vec3((((0.75f * _e1815) * _e1815) * max(max(_e1822, abs(_e949)), abs(_e691)))));
}
let _e1837 = phi_5249_;
phi_5338_ = _e1837;
if _e614 {
let _e1843 = -(_e580);
let _e1851 = tlShade;
tlShade = mix(1f, _e1851, _e653);
phi_5338_ = mix(((_e1032 * mix(1f, (0.35f + (0.65f * smoothstep(0.3f, 0.62f, length((_e577 - vec2<f32>(0.1f, -0.12f)))))), _e1843)) * mix(1f, 0.6f, _e1843)), (_e1837 * _e655), vec3(_e653));
}
let _e1854 = phi_5338_;
phi_5339_ = _e1854;
if (_e580 != 0f) {
(*p_5) = _e577;
phi_5339_ = (_e1854 * (1f - (0.55f * _e611)));
}
let _e1860 = phi_5339_;
let _e1861 = (*p_5);
let _e1862 = (_e1861 - vec2<f32>(-0.35f, 0.22f));
let _e1863 = tlShade;
if _e565 {
phi_5341_ = (1.05f - (0.2f * min(dot(_e1862, _e1862), 2.5f)));
} else {
if _e950 {
phi_5340_ = mix((0.8f + (0.35f * _e931)), (1.05f - (0.2f * min(dot(_e1862, _e1862), 2.5f))), _e949);
} else {
phi_5340_ = (0.8f + (0.35f * _e931));
}
let _e1879 = phi_5340_;
phi_5341_ = _e1879;
}
let _e1881 = phi_5341_;
return ((_e1860 * _e1863) * _e1881);
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_109: f32;
var phi_5561_: f32;
let _e475 = given.uStand[0u];
param_109 = _e475;
let _e476 = rot_f((&param_109));
let _e477 = (*p_6);
(*p_6) = (_e476 * _e477);
let _e481 = given.uBend[0u];
if (_e481 > 1.5f) {
let _e483 = (6.2831855f / _e481);
let _e484 = (*p_6);
let _e485 = length(_e484);
if (_e485 > 0.00001f) {
let _e488 = (*p_6)[1u];
let _e490 = (*p_6)[0u];
phi_5561_ = atan2(_e488, _e490);
} else {
phi_5561_ = 0f;
}
let _e493 = phi_5561_;
let _e500 = abs(((_e493 - (floor((_e493 / _e483)) * _e483)) - (3.1415927f / _e481)));
(*p_6) = (vec2<f32>(cos(_e500), sin(_e500)) * _e485);
}
let _e507 = given.uBend[1u];
let _e509 = (*p_6);
let _e510 = (*p_6);
let _e515 = (*p_6);
(*p_6) = (_e515 * max(0.2f, (1f + ((0.55f * _e507) * dot(_e509, _e510)))));
let _e519 = given.uBend[2u];
let _e522 = (*p_6)[1u];
let _e525 = given.uTime;
let _e529 = (*p_6)[1u];
let _e537 = (*p_6)[0u];
let _e542 = (*p_6)[0u];
let _e551 = (*p_6);
(*p_6) = (_e551 + (vec2<f32>((sin(((_e522 * 9f) + (_e525 * 0.53f))) + (0.6f * sin(((_e529 * 21f) - (_e525 * 0.71f))))), (sin(((_e537 * 8f) - (_e525 * 0.47f))) + (0.6f * sin(((_e542 * 19f) + (_e525 * 0.67f)))))) * (0.02f * _e519)));
let _e553 = (*p_6);
let _e556 = given.uStand[3u];
let _e560 = given.uStand;
return ((_e553 / vec2(_e556)) + _e560.yz);
}
fn main_1() {
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var phi_5143_: vec2<f32>;
var phi_5144_: vec3<f32>;
tlBack = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
tlGlow = vec3<f32>(0f, 0f, 0f);
let _e480 = gl_FragCoord_1[0u];
let _e483 = given.uRes[1u];
let _e485 = gl_FragCoord_1[1u];
let _e487 = gl_FragCoord_1;
let _e492 = vec4<f32>(_e480, (_e483 - _e485), _e487.z, _e487.w).xy;
let _e494 = given.uRes;
let _e498 = ((_e492 - (_e494 * 0.5f)) / vec2(_e483));
let _e500 = given.uSize;
let _e503 = (_e498 / vec2((0.5f + _e500)));
let _e505 = given.uWorld;
let _e506 = (_e505 > 0.5f);
phi_5143_ = _e503;
if _e506 {
param_110 = _e503;
let _e507 = worldStand_f((&param_110));
phi_5143_ = _e507;
}
let _e509 = phi_5143_;
param_111 = _e509;
let _e510 = render_f((&param_111));
let _e511 = max(_e510, vec3<f32>(0f, 0f, 0f));
phi_5144_ = _e511;
if _e506 {
param_112 = _e511;
param_113 = _e498;
let _e512 = worldColour_f((&param_112), (&param_113));
phi_5144_ = _e512;
}
let _e514 = phi_5144_;
param_114 = _e514;
let _e516 = given.uHue;
param_115 = _e516;
let _e517 = hueShift_f((&param_114), (&param_115));
param_116 = _e517;
let _e518 = grade_f((&param_116));
let _e520 = given.uTime;
param_117 = (_e492 + vec2((fract(_e520) * 91.7f)));
let _e525 = hash21_f((&param_117));
let _e530 = clamp((_e518 + vec3(((_e525 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e530.x, _e530.y, _e530.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
