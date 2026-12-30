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
var<private> lsW: f32;
var<private> lsPx: f32;
var<private> lsHalo: f32;
var<private> lsDye: f32;
var<private> lsPale: f32;
var<private> lsKl: vec4<f32>;
var<private> lsRope: f32;
var<private> lsMany: f32;
var<private> lsPh: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e464 = (*p);
(*p) = fract((_e464 * vec2<f32>(105.354f, 406.228f)));
let _e467 = (*p);
let _e468 = (*p);
let _e471 = (*p);
(*p) = (_e471 + vec2(dot(_e467, (_e468 + vec2<f32>(47.04f, 47.04f)))));
let _e475 = (*p)[0u];
let _e477 = (*p)[1u];
return fract((_e475 * _e477));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e464 = (*c);
let _e472 = (*c)[2u];
let _e476 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e464.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e476)) * _e472);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e466 = (*c_1);
let _e471 = (*c_1);
let _e477 = (*c_1)[2u];
let _e479 = (*c_1)[1u];
let _e482 = mix(vec4<f32>(_e466.z, _e466.y, -1f, 0.6666667f), vec4<f32>(_e471.y, _e471.z, 0f, -0.33333334f), vec4(step(_e477, _e479)));
q = _e482;
let _e485 = (*c_1)[0u];
let _e490 = (*c_1)[0u];
let _e495 = q[0u];
let _e496 = (*c_1)[0u];
r = mix(vec4<f32>(_e482.x, _e482.y, _e482.w, _e485), vec4<f32>(_e490, _e482.y, _e482.z, _e482.x), vec4(step(_e495, _e496)));
let _e501 = r[0u];
let _e503 = r[3u];
let _e505 = r[1u];
let _e507 = (_e501 - min(_e503, _e505));
let _e509 = r[2u];
let _e510 = r[3u];
let _e511 = r[1u];
let _e518 = r[0u];
let _e521 = r[0u];
return vec3<f32>(abs((_e509 + ((_e510 - _e511) / ((6f * _e507) + 0.000001f)))), (_e507 / (_e518 + 0.000001f)), _e521);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_7370_: bool;
let _e468 = given.uCalm;
let _e469 = (_e468 <= 0f);
phi_7370_ = _e469;
if _e469 {
let _e471 = given.uPull;
phi_7370_ = (_e471 <= 0f);
}
let _e474 = phi_7370_;
if _e474 {
let _e475 = (*c_2);
return _e475;
}
let _e476 = (*c_2);
param = _e476;
let _e477 = gradeToHsv_f((&param));
h = _e477;
let _e479 = given.uArcMid;
let _e481 = given.uArcWide;
let _e483 = h[0u];
let _e491 = h[1u];
let _e494 = h[2u];
param_1 = vec3<f32>(fract((_e479 + (_e481 * sin((6.2831855f * (_e483 - 0.32f)))))), (_e491 * 0.9f), _e494);
let _e496 = gradeToRgb_f((&param_1));
let _e497 = (*c_2);
let _e499 = given.uPull;
(*c_2) = mix(_e497, _e496, vec3(_e499));
let _e502 = (*c_2);
let _e504 = (*c_2);
(*c_2) = mix(_e504, vec3(dot(_e502, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e468));
let _e508 = min(_e468, 0.5f);
let _e509 = (*c_2);
return ((_e509 * (1f - (0.2f * _e508))) + vec3((0.024f * _e508)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e465 = (*turn);
let _e466 = (_e465 * 6.2831855f);
let _e467 = cos(_e466);
let _e468 = (*c_3);
let _e470 = (*c_3);
let _e475 = (*c_3);
return (((_e468 * _e467) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e470) * sin(_e466))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e475)) * (1f - _e467)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e464 = (*c_4);
return dot(_e464, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7908_: f32;
var phi_7909_: vec3<f32>;
var phi_7910_: f32;
let _e468 = (*c_5);
let _e472 = given.uTouch[0u];
(*c_5) = (min(_e468, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e472)));
let _e476 = (*c_5);
let _e479 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e476, vec3((1f + (select(1.1f, 0.7f, (_e479 < 0f)) * _e479)))), vec3<f32>(0f, 0f, 0f));
let _e487 = (*c_5);
param_2 = _e487;
let _e488 = worldLight_f((&param_2));
let _e491 = given.uTouch[3u];
phi_7908_ = _e488;
if (_e491 > 0f) {
let _e493 = (*c_5);
(*c_5) = max((_e493 + vec3((_e491 * (1f - (2f * min(_e488, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e501 = (*c_5);
param_3 = _e501;
let _e502 = worldLight_f((&param_3));
phi_7908_ = _e502;
}
let _e504 = phi_7908_;
let _e506 = given.uToned;
if (_e506 > 0f) {
let _e508 = clamp(_e504, 0f, 1f);
if (_e508 < 0.5f) {
let _e512 = given.uTones[0i];
let _e515 = given.uTones[1i];
phi_7909_ = mix(_e512, _e515, vec3(smoothstep(0f, 0.5f, _e508)));
} else {
let _e521 = given.uTones[1i];
let _e524 = given.uTones[2i];
phi_7909_ = mix(_e521, _e524, vec3(smoothstep(0.5f, 1f, _e508)));
}
let _e529 = phi_7909_;
let _e530 = (*c_5);
(*c_5) = mix(_e530, _e529, vec3(_e506));
}
let _e533 = (*c_5);
param_4 = _e533;
let _e534 = worldLight_f((&param_4));
let _e536 = (*c_5);
let _e539 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e534), _e536, vec3((1f + (select(1.2f, 1f, (_e539 < 0f)) * _e539)))), vec3<f32>(0f, 0f, 0f));
let _e549 = given.uMist[3u];
if (_e549 > 0f) {
let _e552 = (*p_1)[1u];
let _e554 = clamp((0.5f + _e552), 0f, 1f);
let _e556 = given.uMistFrom;
if (_e556 < 0f) {
phi_7910_ = mix(1f, (1f - _e554), -(_e556));
} else {
phi_7910_ = mix(1f, _e554, _e556);
}
let _e563 = phi_7910_;
let _e564 = (*c_5);
let _e566 = given.uMist;
(*c_5) = mix(_e564, _e566.xyz, vec3(clamp((_e549 * mix(1f, (1.4f * _e563), abs(_e556))), 0f, 1f)));
}
let _e575 = (*c_5);
let _e577 = given.uEdge;
let _e578 = (*p_1);
return (_e575 * (1f - (_e577 * smoothstep(0.3f, 1.05f, length((_e578 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e464 = (*light);
(*light) = max(_e464, vec3<f32>(0f, 0f, 0f));
let _e466 = (*light);
let _e467 = (*light);
let _e471 = (*light);
(*light) = ((_e466 * (vec3<f32>(1f, 1f, 1f) + (_e467 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e471));
let _e474 = (*light);
return pow(_e474, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e464 = (*n);
return fract((sin((_e464 * 127.1f)) * 43758.547f));
}
fn lsDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e466 = (*b);
let _e467 = (*a);
let _e468 = (*x);
return (1f - smoothstep(_e466, _e467, _e468));
}
fn lsHue_f(k: ptr<function, i32>) -> vec3<f32> {
let _e464 = (*k);
let _e467 = given.uKind[_e464];
let _e468 = (*k);
let _e471 = given.uKind[_e468];
let _e474 = (*k);
let _e477 = given.uKind[_e474];
return ((((_e467 * _e471) * 1.2f) + (_e477 * 0.1f)) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e464 = (*a_1);
let _e465 = cos(_e464);
let _e466 = (*a_1);
let _e467 = sin(_e466);
return mat2x2<f32>(vec2<f32>(_e465, -(_e467)), vec2<f32>(_e467, _e465));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e469 = (*p_2);
let _e470 = floor(_e469);
let _e471 = (*p_2);
let _e472 = fract(_e471);
f = ((_e472 * _e472) * (vec2<f32>(3f, 3f) - (_e472 * 2f)));
param_5 = _e470;
let _e477 = hash21_f((&param_5));
param_6 = (_e470 + vec2<f32>(1f, 0f));
let _e479 = hash21_f((&param_6));
let _e481 = f[0u];
param_7 = (_e470 + vec2<f32>(0f, 1f));
let _e484 = hash21_f((&param_7));
param_8 = (_e470 + vec2<f32>(1f, 1f));
let _e486 = hash21_f((&param_8));
let _e487 = f[0u];
let _e490 = f[1u];
return mix(mix(_e477, _e479, _e481), mix(_e484, _e486, _e487), _e490);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_7545_: f32;
var phi_7544_: f32;
var phi_7543_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_7545_ = 0.5f;
phi_7544_ = 0f;
phi_7543_ = 0i;
loop {
let _e467 = phi_7545_;
let _e469 = phi_7544_;
let _e471 = phi_7543_;
local = _e469;
if (_e471 < 5i) {
let _e473 = (*p_3);
param_9 = _e473;
let _e474 = noise_f((&param_9));
param_10 = 0.5f;
let _e477 = rot_f((&param_10));
let _e478 = (*p_3);
(*p_3) = (((_e477 * _e478) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e467 * 0.5f);
local_2 = (_e469 + (_e467 * _e474));
continue;
} else {
break;
}
continuing {
let _e488 = local_1;
phi_7545_ = _e488;
let _e491 = local_2;
phi_7544_ = _e491;
phi_7543_ = (_e471 + 1i);
}
}
let _e485 = local;
return _e485;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_387_: bool;
var phi_394_: bool;
var phi_401_: bool;
let _e465 = (*uv)[0u];
let _e466 = (_e465 < 0f);
phi_387_ = _e466;
if !(_e466) {
let _e468 = (*uv)[0u];
phi_387_ = (_e468 > 1f);
}
let _e471 = phi_387_;
phi_394_ = _e471;
if !(_e471) {
let _e474 = (*uv)[1u];
phi_394_ = (_e474 < 0f);
}
let _e477 = phi_394_;
phi_401_ = _e477;
if !(_e477) {
let _e480 = (*uv)[1u];
phi_401_ = (_e480 > 1f);
}
let _e483 = phi_401_;
if _e483 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e484 = (*uv);
let _e485 = textureSample(uMapT, uMapS, _e484);
return _e485;
}
fn lsGround_f(col: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, q_1: ptr<function, vec2<f32>>, lamp: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: i32;
var param_18: i32;
var param_19: i32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: i32;
var param_28: i32;
var param_29: i32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_7549_: i32;
var phi_1529_: bool;
var phi_7558_: vec3<f32>;
var phi_7550_: i32;
var phi_1770_: bool;
var phi_7552_: i32;
var phi_7554_: f32;
let _e491 = (*p_4)[0u];
let _e495 = (*p_4)[1u];
param_11 = vec2<f32>(((_e491 + 0.86f) * 0.5813953f), clamp(((_e495 + 0.5f) * 3f), 0f, 1f));
let _e500 = piece_f((&param_11));
m = _e500;
let _e501 = (*q_1);
let _e502 = (*q_1);
let _e506 = (1f / (1f + (dot(_e501, _e502) * 5f)));
let _e509 = given.uOwn[2i];
if (_e509 > 0f) {
phi_7549_ = 0i;
loop {
let _e512 = phi_7549_;
let _e513 = (_e512 < 2i);
phi_1529_ = _e513;
if _e513 {
let _e514 = (*p_4)[1u];
phi_1529_ = (_e514 < -0.05f);
}
let _e517 = phi_1529_;
if _e517 {
let _e518 = f32(_e512);
let _e523 = (*p_4)[0u];
let _e532 = (*p_4)[0u];
param_12 = vec2<f32>((_e532 * 5f), (3f + _e518));
let _e536 = noise_f((&param_12));
let _e538 = (((-0.75f + (_e509 * (0.55f - (0.1f * _e518)))) + (0.05f * sin((((_e523 * (2.2f + _e518)) + 1f) + (2.6f * _e518))))) + (0.03f * _e536));
let _e539 = (*p_4)[1u];
let _e540 = (_e538 - _e539);
if (_e540 > -0.02f) {
let _e542 = (*p_4)[0u];
let _e545 = vec2<f32>(_e542, ((_e540 * 3f) + _e518));
param_13 = (_e545 * vec2<f32>(3f, 5f));
let _e547 = fbm_f((&param_13));
param_14 = ((_e545 + vec2<f32>(0.02f, 0f)) * vec2<f32>(3f, 5f));
let _e550 = fbm_f((&param_14));
param_15 = ((_e545 + vec2<f32>(0f, 0.02f)) * vec2<f32>(3f, 5f));
let _e554 = fbm_f((&param_15));
let _e558 = (*q_1)[0u];
let _e562 = (*q_1)[0u];
let _e575 = clamp((((0.5f - (((9f * (_e550 - _e547)) * sign((_e558 + 0.00001f))) * min((abs(_e562) * 6f), 1f))) + (5f * (_e554 - _e547))) + (0.3f * exp((_e540 * -20f)))), 0f, 1f);
let _e576 = (*p_4);
param_16 = floor((_e576 * 380f));
let _e579 = hash21_f((&param_16));
param_17 = 0i;
let _e581 = lsHue_f((&param_17));
let _e588 = given.uLevel;
let _e591 = lsDye;
let _e595 = (*lamp);
let _e601 = _e500.xyz;
let _e606 = ((((((_e581 * 0.14f) + vec3<f32>(0.012f, 0.012f, 0.012f)) * (0.4f + (0.8f * _e547))) * ((0.6f + (0.4f * _e588)) + _e591)) + ((((vec3<f32>(0.5f, 0.26f, 0.11f) * _e595) * _e575) * _e506) * _e506)) + (((_e601 * _e601) * 0.35f) * (0.3f + _e575)));
let _e609 = given.uOwn[4i];
phi_7558_ = _e606;
if (_e609 > 0f) {
param_18 = 3i;
let _e611 = lsHue_f((&param_18));
phi_7558_ = (_e606 + (((_e611 * 0.14f) * _e609) * _e575));
}
let _e617 = phi_7558_;
let _e619 = given.uHigh;
param_19 = 0i;
let _e627 = lsHue_f((&param_19));
let _e629 = m[3u];
let _e638 = lsPale;
let _e641 = (*col);
let _e642 = lsPx;
let _e644 = lsPx;
let _e647 = (*p_4)[1u];
param_20 = (_e642 * 2f);
param_21 = (_e644 * -2f);
param_22 = (_e647 - _e538);
let _e649 = lsDn_f((&param_20), (&param_21), (&param_22));
(*col) = mix(_e641, mix((_e617 + (vec3<f32>(1f, 0.8f, 0.6f) * (((step(0.985f, _e579) * (0.25f + (1.5f * _e619))) * _e575) * _e506))), (mix(vec3<f32>(1.7f, 1.7f, 1.7f), _e627, vec3((0.22f + (0.25f * clamp(_e629, 0f, 1f))))) * (0.5f + (0.55f * _e575))), vec3(_e638)), vec3(_e649));
}
continue;
} else {
break;
}
continuing {
phi_7549_ = (_e512 + 1i);
}
}
}
if (_e509 < 0f) {
phi_7550_ = 0i;
loop {
let _e655 = phi_7550_;
let _e656 = (_e655 < 5i);
phi_1770_ = _e656;
if _e656 {
let _e657 = (*p_4)[1u];
phi_1770_ = (_e657 < 0.02f);
}
let _e660 = phi_1770_;
if _e660 {
let _e661 = f32(_e655);
let _e663 = (0.011f + (0.0045f * _e661));
phi_7552_ = -2i;
loop {
let _e665 = phi_7552_;
if (_e665 <= 2i) {
let _e667 = (*p_4)[0u];
let _e671 = (floor((_e667 / _e663)) + f32(_e665));
param_23 = ((_e671 * 1.3f) + (41f * _e661));
let _e675 = hash11_f((&param_23));
let _e677 = fract((_e675 * 57.1f));
let _e687 = (_e671 * _e663);
let _e694 = (*p_4)[1u];
let _e697 = ((_e694 - (-0.56f - (0.02f * _e661))) / max((((-(_e509) * (0.2f + (0.24f * _e677))) * (1.05f - (0.1f * _e661))) * (0.8f + (0.35f * sin(((_e687 * 5f) + _e661))))), 0.001f));
if ((_e697 > 0f) && (_e697 < 1f)) {
let _e702 = given.uTime;
let _e709 = (_e675 - 0.5f);
let _e712 = (*p_4)[0u];
let _e721 = ((_e712 - (((_e671 + 0.5f) + (0.5f * _e709)) * _e663)) - (((((0.012f * sin((((_e702 * 0.6f) + (_e687 * 6f)) + _e661))) + (0.05f * _e709)) * _e697) * _e697) * 1.6f));
let _e725 = ((0.0026f + (0.0006f * _e661)) * (1f - _e697));
phi_7554_ = _e725;
if (_e677 > 0.8f) {
param_24 = 1f;
param_25 = 0.9f;
param_26 = _e697;
let _e729 = lsDn_f((&param_24), (&param_25), (&param_26));
phi_7554_ = max(_e725, ((0.0042f * smoothstep(0.72f, 0.8f, _e697)) * _e729));
}
let _e733 = phi_7554_;
let _e738 = i32((_e671 - (floor((_e671 / 3f)) * 3f)));
param_27 = _e738;
let _e739 = lsHue_f((&param_27));
let _e740 = lsDye;
param_28 = 2i;
let _e746 = lsHue_f((&param_28));
let _e749 = (*lamp);
let _e756 = (*q_1)[0u];
let _e767 = _e500.xyz;
param_29 = _e738;
let _e775 = lsHue_f((&param_29));
let _e779 = lsPale;
let _e782 = (*col);
let _e783 = lsPx;
let _e785 = lsPx;
param_30 = (_e733 + _e783);
param_31 = (_e733 - _e785);
param_32 = abs(_e721);
let _e788 = lsDn_f((&param_30), (&param_31), (&param_32));
(*col) = mix(_e782, mix(((((_e739 * (0.01f + ((0.03f + (0.12f * _e740)) * _e697))) + (((((vec3<f32>(0.3f, 0.165f, 0.066f) + (_e746 * 0.35f)) * _e749) * _e506) * _e697) * (0.35f + (0.65f * clamp((0.5f - (((_e721 / (_e733 + 0.0001f)) * sign((_e756 + 0.00001f))) * 0.8f)), 0f, 1f))))) + (((_e767 * _e767) * 0.5f) * _e697)) * (1.15f - (0.16f * _e661))), (_e775 * (0.2f + (0.4f * _e697))), vec3(_e779)), vec3(_e788));
}
continue;
} else {
break;
}
continuing {
phi_7552_ = (_e665 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_7550_ = (_e655 + 1i);
}
}
}
let _e793 = (*col);
return _e793;
}
fn lsBump_f(x_1: ptr<function, f32>) -> f32 {
let _e464 = (*x_1);
let _e466 = (*x_1);
return exp((-(_e464) * _e466));
}
fn lsDrop_f(q_2: ptr<function, vec2<f32>>, R: ptr<function, f32>, st: ptr<function, f32>, heat: ptr<function, f32>, pale: ptr<function, f32>) -> vec4<f32> {
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: i32;
var param_40: f32;
var phi_7567_: vec3<f32>;
let _e476 = (*st);
let _e478 = (*q_2)[1u];
(*q_2)[1u] = (_e478 / _e476);
let _e480 = (*q_2)[1u];
let _e481 = (*R);
let _e483 = smoothstep(0.1f, 1.7f, (_e480 / _e481));
let _e487 = (*q_2)[0u];
(*q_2)[0u] = (_e487 / (1f - (0.5f * _e483)));
let _e489 = (*q_2)[0u];
let _e490 = (*q_2)[1u];
let _e495 = length(vec2<f32>(_e489, (_e490 * (1f - (0.28f * _e483)))));
let _e496 = (*R);
let _e497 = lsPx;
let _e499 = (*R);
let _e500 = lsPx;
param_33 = (_e496 + _e497);
param_34 = (_e499 - _e500);
param_35 = _e495;
let _e502 = lsDn_f((&param_33), (&param_34), (&param_35));
let _e504 = (*R);
let _e505 = (*R);
let _e510 = sqrt(max((1f - ((_e495 * _e495) / (_e504 * _e505))), 0f));
if (_e502 <= 0f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e512 = (*q_2);
let _e513 = (*R);
let _e519 = ((_e512 / vec2(_e513)) / vec2((0.6f + (0.4f * _e510))));
let _e522 = given.uTime;
param_36 = ((_e519 * 1.6f) + vec2<f32>(3f, (7f * sin((_e522 * 0.016f)))));
let _e528 = noise_f((&param_36));
param_37 = ((_e519 * 3.7f) - vec2<f32>((5f * sin((_e522 * 0.013f))), (9f * sin((_e522 * 0.015f)))));
let _e539 = noise_f((&param_37));
let _e542 = (*heat);
let _e550 = (*q_2)[1u];
let _e551 = (*R);
param_38 = (((_e550 / _e551) + 0.55f) * 1.6f);
let _e555 = lsBump_f((&param_38));
let _e558 = ((((_e542 * 0.82f) * (0.2f + (0.8f * _e510))) * (0.42f + (1.15f * ((_e528 * 0.75f) + (_e539 * 0.25f))))) + ((0.25f * _e555) * _e510));
let _e562 = (*pale);
let _e567 = mix(mix(vec3<f32>(0.5f, 0.06f, 0.008f), vec3<f32>(1.6f, 0.42f, 0.05f), vec3(smoothstep(0.15f, 0.6f, _e558))), (vec3<f32>(3.2f, 1.5f, 0.38f) + (vec3<f32>(0f, 0.4f, 0.5f) * _e562)), vec3(smoothstep(0.5f, 1.15f, _e558)));
let _e568 = lsPale;
phi_7567_ = _e567;
if (_e568 > 0f) {
param_39 = 3i;
let _e570 = lsHue_f((&param_39));
param_40 = ((_e558 - 1.2f) * 2f);
let _e576 = lsBump_f((&param_40));
let _e580 = lsPale;
phi_7567_ = mix(_e567, ((_e570 * (0.2f + (0.75f * _e558))) + vec3((0.25f * _e576))), vec3(_e580));
}
let _e584 = phi_7567_;
return vec4<f32>(_e584.x, _e584.y, _e584.z, _e502);
}
fn lsOver_f(col_1: ptr<function, vec3<f32>>, sp: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e465 = lsPale;
if (_e465 <= 0f) {
let _e467 = (*col_1);
let _e468 = (*sp);
return (_e467 + _e468);
}
let _e471 = (*sp)[0u];
let _e473 = (*sp)[1u];
let _e475 = (*sp)[2u];
let _e477 = max(_e471, max(_e473, _e475));
let _e478 = (*col_1);
let _e479 = (*sp);
let _e480 = lsPale;
let _e484 = (*sp);
let _e490 = lsPale;
return mix((_e478 + (_e479 * (1f - _e480))), mix(vec3<f32>(0.05f, 0.04f, 0.05f), ((_e484 / vec3(max(_e477, 0.001f))) * 0.6f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((_e490 * clamp((_e477 * 0.8f), 0f, 1f))));
}
fn lsRoped_f(str: ptr<function, vec4<f32>>, q_3: ptr<function, vec2<f32>>, mid: ptr<function, f32>, gap: ptr<function, f32>, sag: ptr<function, f32>, lamp_1: ptr<function, f32>) -> vec4<f32> {
var rope: vec4<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
let _e474 = (*q_3)[0u];
let _e475 = (*mid);
let _e477 = (*gap);
let _e478 = ((_e474 - _e475) / _e477);
let _e480 = (*q_3)[1u];
let _e481 = (*sag);
let _e486 = (*q_3)[0u];
let _e490 = (((_e480 - ((_e481 * _e478) * _e478)) - 0.002f) - (0.004f * sin((_e486 * 9f))));
let _e491 = (*q_3)[0u];
let _e498 = lsRope;
let _e501 = (*str)[3u];
(*str)[3u] = (_e501 * (1f - _e498));
let _e503 = (*lamp_1);
let _e521 = lsPale;
let _e523 = mix((((vec3<f32>(0.5f, 0.36f, 0.22f) * (0.03f + ((0.4f * _e503) / (1f + (((30f * _e478) * _e478) * 0.02f))))) * (0.35f + (0.65f * (0.5f + (0.5f * sin(((_e491 * 420f) + (_e490 * 500f)))))))) * (0.5f + (0.5f * clamp((_e490 * -333.33334f), 0f, 1f)))), vec3<f32>(0.2f, 0.16f, 0.13f), vec3(_e521));
let _e524 = lsRope;
let _e525 = lsPx;
let _e527 = lsPx;
param_41 = (0.003f + _e525);
param_42 = (0.003f - _e527);
param_43 = abs(_e490);
let _e530 = lsDn_f((&param_41), (&param_42), (&param_43));
let _e535 = vec4<f32>(_e523.x, _e523.y, _e523.z, (_e524 * _e530));
rope = _e535;
let _e537 = rope[3u];
let _e538 = (*str)[3u];
let _e540 = (*str);
return select(_e540, _e535, vec4((_e537 > _e538)));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e464 = (*k_1);
(*k_1) = clamp(_e464, 0f, 4f);
let _e466 = (*k_1);
let _e468 = i32(floor(_e466));
let _e471 = given.uKind[_e468];
let _e476 = given.uKind[min((_e468 + 1i), 4i)];
let _e477 = (*k_1);
return mix(_e471, _e476, vec3(fract(_e477)));
}
fn lsString_f(x_2: ptr<function, f32>, h_1: ptr<function, f32>, w0_: ptr<function, f32>, lit: ptr<function, f32>) -> vec4<f32> {
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e471 = (*w0_);
let _e472 = (*h_1);
let _e476 = (_e471 * (0.75f + (1.5f * max(_e472, 0f))));
let _e477 = (*x_2);
let _e478 = (_e477 / _e476);
let _e479 = lsPx;
let _e481 = lsPx;
let _e483 = (*x_2);
param_44 = (_e476 + _e479);
param_45 = (_e476 - _e481);
param_46 = abs(_e483);
let _e485 = lsDn_f((&param_44), (&param_45), (&param_46));
let _e486 = (*h_1);
let _e488 = (_e485 * smoothstep(-0.004f, 0.004f, _e486));
if (_e488 <= 0f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e490 = (*h_1);
let _e491 = (*w0_);
let _e498 = (0.5f + (0.5f * sin((((_e490 / _e491) * 0.55f) + (_e478 * 1.1f)))));
let _e503 = (*h_1);
param_47 = min((_e503 * 6f), 3f);
let _e506 = kindColour_f((&param_47));
let _e508 = (*lit);
let _e509 = (*h_1);
let _e514 = (*h_1);
let _e529 = (*w0_);
let _e531 = (*w0_);
let _e533 = (*h_1);
let _e536 = (*h_1);
let _e538 = (*w0_);
let _e546 = (((((mix(vec3<f32>(0.8f, 0.68f, 0.5f), _e506, vec3<f32>(0.5f, 0.5f, 0.5f)) * ((_e508 * ((0.7f * exp((_e509 * -16f))) + (0.08f * exp((_e514 * -5f))))) + 0.004f)) * (0.3f + (0.7f * sqrt(max((1f - (_e478 * _e478)), 0f))))) * (0.3f + (0.9f * _e498))) * smoothstep((_e529 * 2f), (_e531 * 8f), _e533)) + ((vec3<f32>(1.2f, 0.24f, 0.03f) * exp((-(_e536) / (_e538 * 2.2f)))) * (0.4f + (0.6f * _e498))));
return vec4<f32>(_e546.x, _e546.y, _e546.z, _e488);
}
fn lsStain_f(q_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_48: vec2<f32>;
let _e466 = given.uLoop;
let _e468 = (*q_4)[1u];
let _e474 = (*q_4)[0u];
param_48 = vec2<f32>(fract((_e466 - (0.55f * max(_e468, 0f)))), clamp((0.5f - (_e474 * 2f)), 0f, 1f));
let _e479 = piece_f((&param_48));
let _e482 = given.uKind[0i];
let _e484 = lsKl[0u];
let _e488 = given.uKind[1i];
let _e490 = lsKl[1u];
let _e495 = given.uKind[2i];
let _e497 = lsKl[2u];
let _e502 = given.uKind[3i];
let _e504 = lsKl[3u];
let _e507 = lsKl;
let _e513 = lsKl;
return ((mix(vec3<f32>(0.8f, 0.55f, 0.4f), ((((((_e482 * _e484) + (_e488 * _e490)) + (_e495 * _e497)) + (_e502 * _e504)) / vec3(max(dot(_e507, vec4<f32>(1f, 1f, 1f, 1f)), 0.2f))) * 1.3f), vec3((0.75f * clamp(dot(_e513, vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)), 0f, 1f)))) * 0.6f) + (_e479.xyz * 2.6f));
}
fn lsSmoke_f(q_5: ptr<function, vec2<f32>>, wide: ptr<function, f32>) -> f32 {
var phi_2865_: bool;
var phi_7569_: f32;
var phi_7568_: i32;
var local_3: f32;
var local_4: f32;
let _e466 = (*q_5)[1u];
let _e467 = (_e466 < 0f);
phi_2865_ = _e467;
if !(_e467) {
let _e470 = (*q_5)[0u];
let _e471 = (*q_5)[1u];
phi_2865_ = (abs((_e470 + (0.5f * _e471))) > 0.3f);
}
let _e477 = phi_2865_;
if _e477 {
return 0f;
}
let _e479 = given.uTime;
let _e480 = (*q_5)[1u];
let _e486 = (*q_5)[0u];
let _e489 = (*wide);
let _e490 = (sqrt(_e480) * _e489);
phi_7569_ = 0f;
phi_7568_ = 0i;
loop {
let _e506 = phi_7569_;
let _e508 = phi_7568_;
local_3 = _e506;
if (_e508 < 3i) {
let _e510 = f32(_e508);
let _e527 = ((((_e486 - (((-0.5f * _e480) * _e480) / (_e480 + 0.12f))) + (_e490 * ((0.5f * sin(((_e480 * 9f) - (_e479 * 0.42f)))) + (0.35f * sin((((_e480 * 17f) - (_e479 * 0.71f)) + 1.3f)))))) - (_e490 * sin((((_e480 * (6f + (2.3f * _e510))) - (_e479 * (0.3f + (0.09f * _e510)))) + (_e510 * 2.1f))))) / (0.0016f + (_e490 * (0.04f + (0.06f * _e510)))));
local_4 = (_e506 + (exp((-(abs(_e527)) * select(0.5f, 1.6f, (_e527 > 0f)))) * (0.75f - (0.15f * _e510))));
continue;
} else {
break;
}
continuing {
let _e553 = local_4;
phi_7569_ = _e553;
phi_7568_ = (_e508 + 1i);
}
}
let _e541 = local_3;
return (((_e541 * smoothstep(0f, 0.05f, _e480)) * exp((_e480 * -3.2f))) / (1f + (7f * _e490)));
}
fn lsHead_f(r_1: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var phi_7546_: f32;
var phi_7547_: f32;
let _e478 = given.uOwn[1i];
let _e479 = max(_e478, 0f);
let _e481 = max(-(_e478), 0f);
let _e482 = (*r_1);
let _e483 = length(_e482);
let _e484 = (*R_1);
if (_e483 > (1.25f * _e484)) {
return 0f;
}
phi_7546_ = 0f;
if (_e479 > 0f) {
let _e489 = (*r_1)[1u];
let _e491 = (*r_1)[0u];
let _e494 = (*seed);
let _e499 = abs(cos(((atan2(_e489, (_e491 + 0.000001f)) + (_e494 * 40f)) * 2.5f)));
let _e500 = (*R_1);
let _e501 = (_e483 / _e500);
let _e507 = ((0.5f + (0.5f * pow(_e499, 0.7f))) - (0.16f * smoothstep(0.93f, 1f, _e499)));
let _e508 = lsPx;
let _e510 = (*R_1);
let _e511 = ((_e508 * 2f) / _e510);
param_49 = (_e507 + _e511);
param_50 = (_e507 - _e511);
param_51 = _e501;
let _e514 = lsDn_f((&param_49), (&param_50), (&param_51));
param_52 = (0.07f + _e511);
param_53 = 0f;
param_54 = abs(((_e501 - _e507) + 0.03f));
let _e529 = lsDn_f((&param_52), (&param_53), (&param_54));
param_55 = (_e501 * 7f);
let _e533 = lsBump_f((&param_55));
phi_7546_ = ((_e479 * _e514) * ((((0.05f + ((0.2f * _e501) * _e501)) + ((0.14f * (1f - smoothstep(0f, 0.2f, (1f - _e499)))) * _e501)) + (0.3f * _e529)) + (0.6f * _e533)));
}
let _e538 = phi_7546_;
phi_7547_ = _e538;
if (_e481 > 0f) {
let _e540 = (*R_1);
param_56 = 1f;
param_57 = 0.8f;
param_58 = (_e483 / _e540);
let _e542 = lsDn_f((&param_56), (&param_57), (&param_58));
let _e544 = (*R_1);
phi_7547_ = (_e538 + ((_e481 * _e542) * (0.28f + (0.3f * smoothstep(0.5f, 0.9f, (_e483 / _e544))))));
}
let _e552 = phi_7547_;
return _e552;
}
fn lsLine_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_59: f32;
var param_60: f32;
var param_61: f32;
let _e468 = lsW;
let _e469 = (*w);
(*w) = (_e469 * _e468);
let _e471 = (*w);
let _e472 = (2.2f * _e471);
let _e473 = (*w);
let _e474 = lsPx;
let _e476 = (*d);
let _e478 = lsPx;
let _e482 = (*w);
let _e483 = lsPx;
let _e488 = lsHalo;
let _e491 = (*d);
let _e492 = (*d);
param_59 = 0.014f;
param_60 = 0f;
let _e497 = (*d);
param_61 = _e497;
let _e498 = lsDn_f((&param_59), (&param_60), (&param_61));
return ((clamp((((_e473 + _e474) - _e476) / (2f * _e478)), 0f, 1f) * min(1f, ((_e482 / _e483) + 0.1f))) + ((((_e488 * _e472) * _e472) / ((_e491 * _e492) + (_e472 * _e472))) * _e498));
}
fn lsOthers_f(col_2: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, willow: ptr<function, f32>) -> vec3<f32> {
var param_62: f32;
var q_6: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: i32;
var k_2: vec2<f32>;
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
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: i32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var phi_7574_: i32;
var phi_7576_: f32;
var phi_7575_: f32;
phi_7574_ = 0i;
loop {
let _e494 = phi_7574_;
if (_e494 < 9i) {
let _e496 = f32(_e494);
param_62 = ((_e496 * 3.1f) + 5f);
let _e499 = hash11_f((&param_62));
let _e505 = (0.65f * fract(((_e496 * 0.618f) + 0.1f)));
let _e506 = (0.35f + _e505);
let _e507 = lsMany;
let _e511 = smoothstep(0f, 0.25f, ((_e507 * 1.25f) - (0.1f * _e496)));
let _e518 = (_e494 - (i32(floor((f32(_e494) / f32(4i)))) * 4i));
let _e520 = lsKl[_e518];
let _e524 = given.uBands[(_e494 + 3i)];
let _e530 = (((_e496 - 4f) * 0.215f) + (0.07f * (_e499 - 0.5f)));
let _e532 = (*willow);
let _e534 = ((_e530 + 0.12f) - (0.27f * _e532));
let _e543 = (*p_5);
q_6 = (_e543 - vec2<f32>((_e530 + ((0.11f * select(1f, -1f, (_e534 < 0f))) * (1f - smoothstep(0f, 0.2f, abs(_e534))))), (((0.02f + (0.34f * (fract((_e499 * 43.7f)) - 0.5f))) + (0.08f * (0.65f - _e505))) + (0.6f * (1f - _e511)))));
let _e556 = given.uTime;
let _e565 = q_6[1u];
let _e569 = q_6[0u];
q_6[0u] = (_e569 + ((0.006f * sin(((_e556 * (0.4f + (0.2f * _e499))) + (_e496 * 2f)))) * (0.3f - _e565)));
let _e573 = clamp((_e520 + _e524), 0f, 1f);
let _e580 = given.uOwn[6i];
let _e583 = ((((0.006f + (0.012f * _e506)) * (0.8f + (0.4f * _e573))) * _e511) * exp2((0.7f * _e580)));
let _e584 = q_6;
let _e585 = q_6[1u];
let _e590 = length((_e584 * vec2<f32>(1f, select(1f, 0.75f, (_e585 > 0f)))));
let _e594 = given.uCue;
let _e596 = ((0.3f + (0.7f * _e573)) + (0.5f * _e594));
if (_e511 < 0.01f) {
continue;
}
let _e598 = (*col_2);
let _e600 = q_6[1u];
let _e606 = lsPale;
let _e609 = (_e583 * 0.14f);
let _e610 = lsPx;
let _e612 = lsPx;
let _e614 = q_6[0u];
let _e615 = q_6[1u];
param_63 = (_e609 + _e610);
param_64 = (_e609 - _e612);
param_65 = abs((_e614 - (0.004f * sin(((_e615 * 20f) + _e496)))));
let _e622 = lsDn_f((&param_63), (&param_64), (&param_65));
let _e623 = q_6[1u];
(*col_2) = mix(_e598, mix((vec3<f32>(0.02f, 0.016f, 0.012f) + ((vec3<f32>(0.35f, 0.175f, 0.07f) * _e596) * exp((_e600 * -14f)))), vec3<f32>(0.15f, 0.13f, 0.12f), vec3(_e606)), vec3(((_e622 * step(0f, _e623)) * 0.9f)));
param_66 = _e518;
let _e629 = lsHue_f((&param_66));
let _e632 = mix(vec3<f32>(1f, 0.5f, 0.17f), ((_e629 * 1.6f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.45f, 0.45f, 0.45f));
let _e633 = lsPale;
let _e642 = (_e590 * _e590);
let _e647 = (*col_2);
(*col_2) = (_e647 + (((_e632 * (1f - _e633)) * _e596) * ((0.22f * exp(((-(_e590) / _e583) * 0.45f))) + (0.00025f / (_e642 + 0.002f)))));
let _e654 = given.uHits;
let _e657 = ((0.05f + (0.11f * _e506)) * ((0.6f + (0.5f * _e573)) + (0.3f * _e654)));
let _e658 = q_6;
k_2 = _e658;
let _e659 = (*willow);
let _e664 = given.uOwn[5i];
let _e667 = ((0.8f + (0.9f * _e659)) + (2.6f * min(_e664, 0f)));
let _e671 = k_2[1u];
k_2[1u] = (_e671 + (_e667 * dot(_e658, _e658)));
let _e673 = k_2;
let _e674 = length(_e673);
let _e675 = k_2[1u];
let _e677 = k_2[0u];
let _e679 = atan2(_e675, (_e677 + 0.000001f));
phi_7575_ = 0f;
if (_e674 < (_e657 * 1.2f)) {
let _e683 = (_e679 * 2.069014f);
let _e684 = floor(_e683);
let _e688 = (_e684 - (floor((_e684 / 13f)) * 13f));
param_67 = (_e688 + (9f * _e496));
let _e691 = hash11_f((&param_67));
let _e696 = ((_e556 / (2.2f + (1.8f * _e691))) + (9f * _e691));
let _e697 = fract(_e696);
let _e698 = floor(_e696);
param_68 = ((_e698 - (floor((_e698 / 977f)) * 977f)) + _e688);
let _e704 = hash11_f((&param_68));
let _e706 = fract((_e704 * 7.7f));
let _e709 = (_e657 * (0.3f + (0.7f * _e706)));
let _e712 = given.uOwn[1i];
let _e713 = abs(_e712);
let _e716 = (0.25f + (0.5f * mix(_e706, 0.5f, _e713)));
let _e719 = abs((fract(_e683) - _e716));
let _e724 = (_e709 * smoothstep(0f, 0.35f, _e697));
param_69 = ((_e719 * 0.48332196f) * _e674);
param_70 = 0.0006f;
let _e725 = lsLine_f((&param_69), (&param_70));
param_71 = (_e724 + 0.001f);
param_72 = (_e724 - 0.02f);
param_73 = _e674;
let _e728 = lsDn_f((&param_71), (&param_72), (&param_73));
param_74 = 1f;
param_75 = 0.4f;
param_76 = _e697;
let _e732 = lsDn_f((&param_74), (&param_75), (&param_76));
let _e734 = step(0.3f, _e691);
let _e738 = (((((_e725 * _e728) * smoothstep(0f, _e709, _e674)) * _e732) * _e734) * (1f - (0.8f * _e713)));
let _e739 = (_e684 + _e716);
let _e741 = (_e739 * 0.48332196f);
let _e745 = (vec2<f32>(cos(_e741), sin(_e741)) * _e709);
phi_7576_ = _e738;
if (_e712 != 0f) {
let _e747 = q_6;
param_77 = ((_e747 - _e745) + vec2<f32>(0f, (_e667 * dot(_e745, _e745))));
param_78 = (_e709 * 0.19f);
param_79 = _e691;
let _e754 = lsHead_f((&param_77), (&param_78), (&param_79));
param_80 = 1f;
param_81 = 0.6f;
param_82 = _e697;
let _e757 = lsDn_f((&param_80), (&param_81), (&param_82));
phi_7576_ = (_e738 + ((((_e754 * smoothstep(0.2f, 0.4f, _e697)) * _e757) * _e734) * 1.3f));
}
let _e763 = phi_7576_;
phi_7575_ = _e763;
}
let _e765 = phi_7575_;
let _e766 = (*col_2);
let _e767 = lsPale;
param_83 = _e518;
let _e774 = lsHue_f((&param_83));
let _e776 = lsPale;
(*col_2) = mix((_e766 + ((((_e632 * (1f - _e767)) * _e765) * _e596) * 1.9f)), mix(vec3<f32>(0.12f, 0.1f, 0.1f), _e774, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3((_e776 * clamp(((_e765 * _e596) * 1.3f), 0f, 1f))));
let _e783 = lsPx;
let _e785 = lsPx;
param_84 = (_e583 + _e783);
param_85 = (_e583 - _e785);
param_86 = _e590;
let _e787 = lsDn_f((&param_84), (&param_85), (&param_86));
let _e793 = (*col_2);
(*col_2) = mix(_e793, mix(vec3<f32>(1.3f, 0.3f, 0.04f), vec3<f32>(2.6f, 1.3f, 0.4f), vec3((sqrt(max((1f - (_e642 / (_e583 * _e583))), 0f)) * (0.4f + (0.6f * _e596))))), vec3(_e787));
continue;
} else {
break;
}
continuing {
phi_7574_ = (_e494 + 1i);
}
}
let _e802 = (*col_2);
return _e802;
}
fn hash22_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_87: vec2<f32>;
var param_88: vec2<f32>;
let _e466 = (*p_6);
param_87 = _e466;
let _e467 = hash21_f((&param_87));
let _e468 = (*p_6);
param_88 = ((_e468 + vec2(_e467)) + vec2<f32>(17.3f, 17.3f));
let _e472 = hash21_f((&param_88));
return vec2<f32>(_e467, _e472);
}
fn lsSky_f(col_3: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, q_7: ptr<function, vec2<f32>>, up: ptr<function, f32>, lamp_2: ptr<function, f32>) -> vec3<f32> {
var param_89: vec2<f32>;
var param_90: i32;
var param_91: i32;
var param_92: i32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var h_2: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var m_1: vec4<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: i32;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: i32;
var param_111: vec2<f32>;
var param_112: i32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: i32;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: i32;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var phi_7548_: i32;
let _e506 = given.uTime;
let _e508 = lsDye;
if (_e508 > 0f) {
let _e511 = (*p_7)[0u];
let _e513 = (_e506 * 0.012f);
let _e515 = (*up);
param_89 = vec2<f32>(((_e511 * 1.3f) + _e513), (_e515 * 4.5f));
let _e518 = fbm_f((&param_89));
let _e519 = (*up);
let _e524 = clamp(((_e519 * 1.15f) + (0.35f * (_e518 - 0.5f))), 0f, 1f);
param_90 = 1i;
let _e525 = lsHue_f((&param_90));
let _e527 = given.uPad;
param_91 = 0i;
let _e531 = lsHue_f((&param_91));
let _e533 = given.uDrone;
param_92 = 2i;
let _e540 = lsHue_f((&param_92));
let _e542 = given.uTexture;
param_93 = 0.7f;
param_94 = 0.1f;
param_95 = _e524;
let _e548 = lsDn_f((&param_93), (&param_94), (&param_95));
let _e551 = (*p_7)[0u];
let _e554 = (*up);
let _e558 = (*p_7)[0u];
let _e561 = (*up);
param_96 = vec2<f32>(((_e558 * 3f) + _e513), (_e561 * 9f));
let _e564 = noise_f((&param_96));
param_97 = clamp((vec2<f32>(((_e551 + 0.86f) * 0.5813953f), (0.95f - (_e554 * 1.2f))) + ((vec2<f32>(_e518, _e564) - vec2<f32>(0.5f, 0.5f)) * 0.3f)), vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e570 = piece_f((&param_97));
let _e571 = _e570.xyz;
let _e576 = (*p_7)[0u];
let _e582 = (*p_7);
let _e583 = (_e582 * 46f);
param_98 = floor(_e583);
let _e585 = hash22_f((&param_98));
h_2 = _e585;
let _e587 = h_2[0u];
param_99 = 0.12f;
param_100 = 0.02f;
param_101 = length(((fract(_e583) - vec2<f32>(0.5f, 0.5f)) - ((_e585.yx - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e597 = lsDn_f((&param_99), (&param_100), (&param_101));
let _e602 = h_2[1u];
let _e605 = h_2[1u];
let _e614 = (*col_3);
let _e615 = (*col_3);
let _e617 = lsDye;
(*col_3) = mix(_e614, (_e615 + (((mix((_e525 * (0.28f + (0.3f * _e527))), (_e531 * (0.1f + (0.1f * _e533))), vec3(smoothstep(0f, 0.55f, _e524))) + (((_e540 * (0.05f + (0.2f * _e542))) * smoothstep(0.45f, 0.75f, _e518)) * _e548)) + ((((_e571 * _e571) * 0.5f) * smoothstep(0.38f, 0.7f, _e518)) * (1f - smoothstep(0.6f, 1f, abs(_e576))))) + vec3(((((0.5f * step(0.93f, _e587)) * _e597) * smoothstep(0.25f, 0.6f, _e524)) * (0.5f + (0.5f * sin(((_e506 * (0.3f + _e602)) + (_e605 * 40f))))))))), vec3(_e617));
}
let _e620 = lsPale;
if (_e620 > 0f) {
let _e623 = (*p_7)[0u];
let _e628 = (*p_7)[1u];
param_102 = vec2<f32>(((_e623 * 1.1f) + (_e506 * 0.012f)), ((_e628 * 2.6f) + 3f));
let _e632 = fbm_f((&param_102));
let _e633 = (*p_7)[0u];
let _e636 = (*p_7)[1u];
let _e639 = (*p_7);
param_103 = ((_e639 * 2.3f) - vec2((_e506 * 0.004f)));
let _e643 = fbm_f((&param_103));
param_104 = clamp((vec2<f32>(((_e633 + 0.86f) * 0.5813953f), (0.5f - _e636)) + ((vec2<f32>(_e632, _e643) - vec2<f32>(0.5f, 0.5f)) * 0.35f)), vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e649 = piece_f((&param_104));
let _e650 = (*p_7)[0u];
let _e654 = (_e649 * (1f - smoothstep(0.55f, 0.95f, abs(_e650))));
m_1 = _e654;
let _e655 = (*col_3);
let _e658 = m_1[3u];
let _e662 = m_1[3u];
param_105 = 1i;
let _e669 = lsHue_f((&param_105));
let _e676 = given.uPad;
let _e683 = given.uLevel;
let _e687 = lsPale;
(*col_3) = mix(_e655, ((mix(vec3<f32>(1.75f, 1.7f, 1.6f), (_e654.xyz / vec3(max(_e658, 0.05f))), vec3(((0.4f * clamp(_e662, 0f, 1f)) * (0.5f + _e632)))) * mix(vec3<f32>(1f, 1f, 1f), min((_e669 + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(1.1f, 1.1f, 1.1f)), vec3(((0.1f + (0.35f * smoothstep(0.4f, 0.7f, _e632))) + (0.15f * _e676))))) * (0.88f + (0.12f * _e683))), vec3(_e687));
}
let _e692 = given.uOwn[4i];
if (_e692 > 0f) {
let _e694 = (*p_7);
let _e695 = (_e694 - vec2<f32>(0.05f, 0.1f));
let _e697 = given.uPad;
let _e699 = (0.27f + (0.02f * _e697));
let _e700 = length(_e695);
param_106 = ((_e695 * 5f) + vec2<f32>(4f, 4f));
let _e703 = fbm_f((&param_106));
let _e704 = lsPx;
let _e707 = lsPx;
param_107 = (_e699 + (1.5f * _e704));
param_108 = (_e699 - (1.5f * _e707));
param_109 = _e700;
let _e710 = lsDn_f((&param_107), (&param_108), (&param_109));
param_110 = 3i;
let _e711 = lsHue_f((&param_110));
let _e719 = given.uLevel;
let _e722 = ((((_e711 * 0.75f) + vec3<f32>(0.06f, 0.06f, 0.06f)) * (0.5f + (0.35f * smoothstep(0.35f, 0.65f, _e703)))) * (0.75f + (0.35f * _e719)));
let _e724 = (*p_7)[0u];
let _e729 = (*p_7)[1u];
param_111 = vec2<f32>(((_e724 * 1.6f) - (_e506 * 0.016f)), (_e729 * 7f));
let _e732 = fbm_f((&param_111));
let _e737 = max((_e700 - _e699), 0f);
let _e742 = lsPale;
let _e745 = (*col_3);
(*col_3) = (_e745 + ((((_e722 * _e692) * 0.12f) * exp((_e737 * -7f))) * (1f - _e742)));
let _e748 = lsKl[0u];
let _e751 = lsKl[1u];
let _e756 = lsKl[3u];
let _e763 = (*col_3);
param_112 = 3i;
let _e764 = lsHue_f((&param_112));
let _e766 = lsPale;
(*col_3) = mix(_e763, (mix((_e722 * (0.8f + (0.5f * clamp(((0.3f * (_e748 + _e751)) + (_e756 * 0.6f)), 0f, 1f)))), (_e764 * 1.5f), vec3(_e766)) * (1f - (0.55f * smoothstep(0.42f, 0.62f, _e732)))), vec3((_e710 * _e692)));
}
if (_e692 < 0f) {
phi_7548_ = 0i;
loop {
let _e777 = phi_7548_;
if (_e777 < 3i) {
let _e779 = f32(_e777);
let _e781 = (0.34f - (0.085f * _e779));
let _e783 = (*p_7)[0u];
let _e790 = ((_e783 + (0.04f * sin(((_e506 * 0.02f) + _e779)))) + (0.02f * _e779));
let _e792 = floor((_e790 / _e781));
param_113 = ((_e792 + (17f * _e779)) + 2f);
let _e796 = hash11_f((&param_113));
let _e798 = fract((_e796 * 37.7f));
let _e807 = (((0.034f * (0.6f + (0.6f * _e798))) * (1f - (0.28f * (2f - _e779)))) * step(0.28f, _e796));
let _e816 = (*p_7)[1u];
let _e824 = (*p_7)[1u];
let _e830 = (*p_7)[1u];
let _e834 = (_e796 * 9f);
let _e835 = ((_e830 * (4f + (3f * _e796))) + _e834);
let _e836 = fract(_e835);
param_114 = ((_e836 - 0.5f) * 33.333336f);
let _e839 = lsBump_f((&param_114));
let _e840 = lsPale;
let _e842 = (_e839 * (1f - _e840));
let _e845 = (((((_e790 - (((_e792 + 0.3f) + (0.4f * _e798)) * _e781)) - (((0.02f * (_e796 - 0.5f)) * _e816) * 4f)) - ((0.006f * sin(((_e506 * 0.21f) + _e792))) * (_e824 + 0.5f))) / max(_e807, 0.001f)) / (1f + (0.12f * _e842)));
let _e846 = lsPx;
let _e849 = lsPx;
param_115 = (1f + (_e846 / _e807));
param_116 = (1f - (_e849 / _e807));
param_117 = abs(_e845);
let _e853 = lsDn_f((&param_115), (&param_116), (&param_117));
let _e859 = sqrt(max((1f - (_e845 * _e845)), 0f));
let _e861 = (*q_7)[0u];
let _e869 = (*q_7);
let _e870 = (*q_7);
let _e877 = (_e792 + _e779);
let _e882 = i32((_e877 - (floor((_e877 / 3f)) * 3f)));
param_118 = _e882;
let _e883 = lsHue_f((&param_118));
let _e885 = lsKl[_e882];
let _e889 = (*lamp_2);
let _e892 = (0.25f * _e779);
param_119 = vec2<f32>((_e845 * 6f), (_e835 * 4f));
let _e901 = noise_f((&param_119));
param_120 = ((_e836 - 0.53f) * 50f);
let _e907 = lsBump_f((&param_120));
param_121 = 0i;
let _e915 = lsHue_f((&param_121));
let _e926 = (*p_7)[1u];
param_122 = vec2<f32>(((_e845 * 1.6f) + (_e796 * 30f)), ((_e926 * (70f - (12f * _e779))) + (_e796 * 50f)));
let _e933 = noise_f((&param_122));
let _e936 = (*p_7)[1u];
param_123 = vec2<f32>(_e834, (_e936 * 7f));
let _e939 = noise_f((&param_123));
let _e944 = lsPale;
let _e947 = (*col_3);
let _e956 = lsPale;
(*col_3) = mix(_e947, mix((((((_e883 * (vec3((0.006f + (0.04f * _e885))) + ((((vec3<f32>(1f, 0.6f, 0.3f) * (clamp((0.35f + ((0.65f * select(1f, -1f, (_e861 > 0f))) * _e845)), 0f, 1f) * _e859)) * _e889) * (1f / (1f + (dot(_e869, _e870) * (22f - (5f * _e779)))))) * (0.5f + _e892)))) * (0.75f + (0.5f * _e901))) * (1f - (0.45f * _e907))) * (1f + (0.8f * _e842))) + vec3<f32>(0.0006f, 0.0006f, 0.0006f)), ((mix(vec3<f32>(1.3f, 1.3f, 1.3f), (_e915 + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((0.65f - _e892))) * (0.35f + (0.65f * _e859))) * (1f - ((0.85f * smoothstep(0.62f, 0.7f, _e933)) * smoothstep(0.35f, 0.6f, _e939)))), vec3(_e944)), vec3((((_e853 * step(0.001f, _e807)) * clamp((_e692 * -1.3f), 0f, 1f)) * mix((0.55f + (0.225f * _e779)), (0.25f + (0.36f * _e779)), _e956))));
continue;
} else {
break;
}
continuing {
phi_7548_ = (_e777 + 1i);
}
}
}
let _e962 = (*col_3);
return _e962;
}
fn lsCrown_f(q_8: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, reach: ptr<function, f32>) -> f32 {
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var phi_7573_: f32;
var phi_7572_: i32;
var local_5: f32;
var local_6: f32;
let _e473 = (*q_8);
let _e474 = length(_e473);
let _e476 = (*q_8)[1u];
let _e478 = (*q_8)[0u];
let _e482 = (*r0_);
let _e483 = (*reach);
if (_e474 > (_e482 + (0.14f * _e483))) {
return 0f;
}
phi_7573_ = 0f;
phi_7572_ = 0i;
loop {
let _e488 = phi_7573_;
let _e490 = phi_7572_;
local_5 = _e488;
if (_e490 < 2i) {
let _e492 = f32(_e490);
let _e494 = (19f + (10f * _e492));
let _e495 = ((atan2(_e476, (_e478 + 0.000001f)) * 0.15915494f) * _e494);
let _e496 = floor(_e495);
let _e500 = (_e496 - (floor((_e496 / _e494)) * _e494));
param_124 = ((_e500 + 31f) + (60f * _e492));
let _e504 = hash11_f((&param_124));
let _e506 = given.uTime;
let _e511 = ((_e506 / (1.1f + (0.9f * _e504))) + (7f * _e504));
let _e512 = fract(_e511);
let _e513 = floor(_e511);
param_125 = ((_e513 - (floor((_e513 / 977f)) * 977f)) + (_e500 * 3.1f));
let _e520 = hash11_f((&param_125));
let _e522 = fract((_e520 * 31.7f));
let _e531 = (*r0_);
let _e535 = (*reach);
let _e537 = (1f - _e512);
let _e545 = ((_e531 + (((0.02f + ((0.11f * _e520) * _e520)) * _e535) * (1f - (_e537 * _e537)))) - _e474);
param_126 = (((abs(((fract(_e495) - 0.25f) - (0.5f * _e522))) * 6.2831855f) / _e494) * _e474);
param_127 = 0.0005f;
let _e546 = lsLine_f((&param_126), (&param_127));
param_128 = (0.014f + ((0.05f * _e522) * _e522));
param_129 = 0f;
param_130 = _e545;
let _e549 = lsDn_f((&param_128), (&param_129), (&param_130));
local_6 = (_e488 + ((((_e546 * smoothstep(0f, 0.003f, _e545)) * _e549) * sin((3.1415927f * _e512))) * step(0.35f, _e522)));
continue;
} else {
break;
}
continuing {
let _e562 = local_6;
phi_7573_ = _e562;
phi_7572_ = (_e490 + 1i);
}
}
let _e559 = local_5;
return _e559;
}
fn lsRing_f(q_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_131: f32;
var param_132: f32;
var param_133: f32;
var phi_7571_: f32;
var phi_7570_: i32;
var local_7: f32;
var local_8: f32;
let _e467 = (*q_9);
let _e468 = length(_e467);
let _e470 = (*q_9)[1u];
let _e472 = (*q_9)[0u];
let _e477 = given.uCue;
if ((_e477 < 0.01f) || (_e468 > 0.5f)) {
return vec3<f32>(0f, 0f, 0f);
}
phi_7571_ = 0f;
phi_7570_ = 0i;
loop {
let _e482 = phi_7571_;
let _e484 = phi_7570_;
local_7 = _e482;
if (_e484 < 3i) {
let _e486 = f32(_e484);
let _e488 = (41f + (22f * _e486));
let _e489 = ((atan2(_e470, (_e472 + 0.000001f)) * 0.15915494f) * _e488);
let _e490 = floor(_e489);
param_131 = (((_e490 - (floor((_e490 / _e488)) * _e488)) + 9f) + (70f * _e486));
let _e498 = hash11_f((&param_131));
let _e500 = fract((_e498 * 51.3f));
let _e519 = ((_e468 - ((0.06f + (0.27f * (1f - _e477))) * (0.62f + (0.75f * _e498)))) / (0.008f + ((0.03f * _e500) * _e500)));
param_132 = (((abs(((fract(_e489) - 0.3f) - (0.4f * _e500))) * 6.2831855f) / _e488) * _e468);
param_133 = 0.00055f;
let _e522 = lsLine_f((&param_132), (&param_133));
local_8 = (_e482 + ((((2.4f - (1.2f * _e498)) * _e522) * exp((-(_e519) * _e519))) * step(0.35f, _e500)));
continue;
} else {
break;
}
continuing {
let _e538 = local_8;
phi_7571_ = _e538;
phi_7570_ = (_e484 + 1i);
}
}
let _e534 = local_7;
return ((vec3<f32>(1f, 0.56f, 0.2f) * _e477) * _e534);
}
fn lsThread_f(q_10: ptr<function, vec2<f32>>, X: ptr<function, f32>, Y: ptr<function, f32>, a_2: ptr<function, f32>, seed_1: ptr<function, f32>, u: ptr<function, f32>) -> vec2<f32> {
var res: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var e: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var phi_5363_: bool;
var phi_5401_: bool;
var phi_7689_: f32;
let _e497 = (*q_10)[0u];
let _e498 = (_e497 < 0f);
phi_5363_ = _e498;
if !(_e498) {
let _e500 = (*q_10)[0u];
let _e501 = (*X);
phi_5363_ = (_e500 > (_e501 + 0.05f));
}
let _e505 = phi_5363_;
if _e505 {
return vec2<f32>(0f, 0f);
}
let _e506 = (*u);
let _e509 = (*Y);
(*Y) = (_e509 * (0.9f + (0.22f * _e506)));
let _e511 = (*a_2);
let _e512 = (*X);
let _e514 = (*Y);
let _e516 = (*X);
let _e517 = (*X);
let _e519 = (((_e511 * _e512) + _e514) / (_e516 * _e517));
let _e521 = (*q_10)[1u];
let _e522 = (*Y);
let _e525 = (_e521 < (-0.07f - _e522));
phi_5401_ = _e525;
if !(_e525) {
let _e527 = (*q_10)[1u];
let _e528 = (*a_2);
let _e530 = (*a_2);
phi_5401_ = (_e527 > ((((0.25f * _e528) * _e530) / _e519) + 0.014f));
}
let _e536 = phi_5401_;
if _e536 {
return vec2<f32>(0f, 0f);
}
let _e537 = (*q_10)[0u];
let _e538 = (*X);
let _e539 = min(_e537, _e538);
let _e540 = (*q_10)[1u];
let _e541 = (*a_2);
let _e545 = (_e540 - (_e539 * (_e541 - (_e519 * _e539))));
let _e546 = (*a_2);
let _e547 = (2f * _e519);
let _e549 = (_e546 - (_e547 * _e539));
let _e550 = (*X);
let _e551 = (_e539 / _e550);
let _e552 = (*u);
let _e554 = (*X);
let _e556 = ((smoothstep(0f, 0.42f, _e552) * _e554) * 1.02f);
let _e562 = (*q_10)[0u];
let _e563 = (*X);
phi_7689_ = (abs(_e545) * inverseSqrt((1f + (_e549 * _e549))));
if (_e562 > _e563) {
let _e565 = (*q_10)[0u];
let _e566 = (*X);
phi_7689_ = length(vec2<f32>((_e565 - _e566), _e545));
}
let _e571 = phi_7689_;
res = vec2<f32>(0f, 0f);
if (_e571 < 0.02f) {
let _e573 = (*u);
let _e579 = (*u);
param_134 = (0.3f + (0.62f * _e551));
param_135 = (0.12f + (0.3f * _e551));
param_136 = (_e579 - (0.06f * _e551));
let _e582 = lsDn_f((&param_134), (&param_135), (&param_136));
param_137 = _e571;
param_138 = 0.001f;
let _e584 = lsLine_f((&param_137), (&param_138));
param_139 = (_e556 + 0.001f);
param_140 = (_e556 - 0.06f);
param_141 = _e539;
let _e587 = lsDn_f((&param_139), (&param_140), (&param_141));
let _e597 = (*seed_1);
res[0u] = ((((_e584 * _e587) * (0.1f + (0.9f * _e551))) * (smoothstep(0f, 0.05f, _e573) * _e582)) * (0.75f + (0.25f * sin((((_e539 * 260f) / (1f + abs(_e549))) + (_e597 * 40f))))));
}
let _e605 = (*q_10)[0u];
let _e606 = (*X);
let _e608 = (*q_10)[1u];
let _e609 = (*Y);
let _e611 = vec2<f32>((_e605 - _e606), (_e608 + _e609));
e = _e611;
let _e612 = length(_e611);
let _e613 = (*u);
let _e614 = (_e613 - 0.38f);
if (_e612 < 0.07f) {
let _e619 = e[1u];
e[1u] = (_e619 + ((3f * _e612) * _e612));
let _e621 = e[1u];
let _e623 = e[0u];
let _e626 = (*a_2);
let _e627 = (*X);
let _e631 = (atan2(_e621, (_e623 + 0.000001f)) - atan((_e626 - (_e547 * _e627))));
let _e635 = clamp(floor(((_e631 * 3.3333333f) + 0.5f)), -3f, 3f);
let _e636 = (*seed_1);
let _e640 = fract(((_e636 * 7.1f) + (_e635 * 0.377f)));
let _e647 = min(abs(((_e631 - (0.3f * _e635)) - (0.22f * (_e640 - 0.5f)))), 1.5f);
let _e653 = ((0.012f + (0.034f * _e640)) * (1f - (0.24f * abs(_e635))));
let _e655 = (_e612 * cos(_e647));
let _e657 = (_e653 * smoothstep(0f, 0.15f, _e614));
param_142 = 0.5f;
param_143 = 0.12f;
param_144 = _e614;
let _e659 = lsDn_f((&param_142), (&param_143), (&param_144));
let _e663 = given.uOwn[1i];
if (_e663 != 0f) {
param_145 = 0.62f;
param_146 = 0.3f;
param_147 = _e614;
let _e666 = lsDn_f((&param_145), (&param_146), (&param_147));
let _e667 = (smoothstep(0f, 0.2f, _e614) * _e666);
let _e669 = (*q_10)[0u];
let _e670 = (*X);
let _e672 = (*q_10)[1u];
let _e673 = (*Y);
let _e676 = (*seed_1);
param_148 = vec2<f32>((_e669 - _e670), (_e672 + _e673));
param_149 = ((0.022f + (0.032f * fract((_e676 * 5.3f)))) * (0.4f + (0.6f * _e667)));
let _e684 = (*seed_1);
param_150 = _e684;
let _e685 = lsHead_f((&param_148), (&param_149), (&param_150));
res[1u] = ((1.5f * _e667) * _e685);
}
param_151 = ((_e612 * sin(_e647)) + max((_e655 - _e653), 0f));
param_152 = ((0.0006f * (1f - (0.8f * clamp((_e655 / _e653), 0f, 1f)))) + 0.00001f);
let _e702 = lsLine_f((&param_151), (&param_152));
param_153 = (_e657 + 0.002f);
param_154 = (_e657 - 0.005f);
param_155 = _e655;
let _e705 = lsDn_f((&param_153), (&param_154), (&param_155));
param_156 = 0.25f;
param_157 = 0f;
param_158 = _e614;
let _e712 = lsDn_f((&param_156), (&param_157), (&param_158));
let _e717 = res[1u];
res[1u] = (_e717 + (((1f - abs(_e663)) * (smoothstep(0f, 0.04f, _e614) * _e659)) * ((_e702 * _e705) + ((0.8f * exp(((-(_e612) * _e612) * 142857.14f))) * _e712))));
}
let _e719 = res;
return _e719;
}
fn lsGroup_f(i: ptr<function, i32>) -> f32 {
let _e464 = (*i);
let _e468 = given.uBands[(_e464 * 4i)];
let _e469 = (*i);
let _e474 = given.uBands[((_e469 * 4i) + 1i)];
let _e476 = (*i);
let _e481 = given.uBands[((_e476 * 4i) + 2i)];
let _e483 = (*i);
let _e488 = given.uBands[((_e483 * 4i) + 3i)];
return (0.25f * (((_e468 + _e474) + _e481) + _e488));
}
fn lsWillow_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var w_1: vec2<f32>;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var T: vec2<f32>;
var q_11: vec2<f32>;
var qs: vec2<f32>;
var param_164: f32;
var param_165: i32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var qn: vec2<f32>;
var param_170: f32;
var l: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var l_1: vec2<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: i32;
var str_1: vec4<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: vec4<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var dr: vec4<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: i32;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: f32;
var phi_7744_: f32;
var phi_7695_: f32;
var phi_7699_: f32;
var phi_7706_: f32;
var phi_7702_: vec3<f32>;
var phi_7690_: i32;
var phi_7751_: f32;
var phi_7760_: f32;
var phi_7801_: f32;
var phi_6061_: bool;
var phi_6067_: bool;
var phi_6075_: bool;
var phi_7812_: vec3<f32>;
var phi_7761_: i32;
var phi_6094_: bool;
var phi_6111_: bool;
var phi_7767_: f32;
var phi_7771_: f32;
var phi_7773_: f32;
var phi_7803_: f32;
var phi_7905_: vec3<f32>;
var phi_7859_: vec3<f32>;
var phi_7704_: vec3<f32>;
var phi_7691_: i32;
var phi_7701_: vec3<f32>;
var local_9: f32;
var phi_7710_: vec3<f32>;
var phi_6541_: bool;
var phi_7711_: vec3<f32>;
var phi_7712_: vec3<f32>;
var phi_7717_: vec3<f32>;
var phi_7722_: vec3<f32>;
var phi_7748_: vec3<f32>;
var phi_7750_: vec3<f32>;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
let _e549 = (*p_8);
w_1 = _e549;
let _e550 = lsPx;
let _e553 = (*p_8)[1u];
let _e555 = lsPx;
param_159 = _e555;
param_160 = -(_e550);
param_161 = (_e553 - -0.285f);
let _e556 = lsDn_f((&param_159), (&param_160), (&param_161));
let _e557 = (*p_8)[1u];
let _e559 = max((-0.285f - _e557), 0f);
let _e560 = (*p_8)[1u];
phi_7744_ = 0f;
if (_e560 < -0.285f) {
let _e562 = (0.02f + _e559);
let _e564 = (*p_8)[0u];
let _e569 = given.uTime;
param_162 = vec2<f32>(((_e564 * 1.2f) / _e562), ((5f / _e562) - (50f * sin((_e569 * 0.007f)))));
let _e575 = noise_f((&param_162));
let _e577 = (*p_8)[0u];
param_163 = vec2<f32>((((_e577 * 3.1f) / _e562) + 9f), ((11f / _e562) - (45f * sin(((_e569 * 0.0133f) + 1f)))));
let _e588 = noise_f((&param_163));
let _e591 = ((_e575 - 0.5f) + (0.5f * (_e588 - 0.5f)));
let _e592 = (*p_8)[0u];
w_1 = vec2<f32>((_e592 + ((_e591 * 0.12f) * (0.25f + (2f * _e559)))), ((-0.285f + (2.5f * _e559)) + (_e591 * 0.09f)));
phi_7744_ = _e591;
}
let _e604 = phi_7744_;
let _e606 = given.uTime;
let _e615 = given.uCue;
let _e626 = ((vec2<f32>(sin((_e606 * 4.1f)), sin(((_e606 * 5.3f) + 1f))) * 0.001f) + (vec2<f32>(sin((_e606 * 13f)), sin(((_e606 * 17f) + 2f))) * ((0.02f * _e615) * (1f - _e615))));
T = _e626;
let _e630 = (0.5f + (0.5f * sin((_e606 * 0.47f))));
let _e634 = given.uLevel;
let _e637 = lsPh;
let _e642 = given.uOwn[6i];
let _e645 = ((((0.0235f + (0.0014f * _e630)) + (0.004f * _e634)) - (0.002f * _e637)) * exp2((1.5f * _e642)));
let _e646 = lsRope;
phi_7695_ = _e645;
if (_e646 > 0f) {
let _e648 = lsRope;
phi_7695_ = (_e645 * (1f - (0.6f * _e648)));
}
let _e653 = phi_7695_;
let _e661 = given.uMic;
let _e663 = ((((0.74f + (0.08f * _e630)) + (0.2f * _e634)) + (0.25f * _e615)) + (0.25f * _e661));
let _e664 = w_1;
let _e665 = (_e664 - vec2<f32>(0.15f, 0.15f));
q_11 = _e665;
let _e666 = length(_e665);
let _e668 = given.uSpace;
let _e671 = lsPh;
let _e674 = ((0.85f + (0.3f * _e668)) * (0.92f + (0.14f * _e671)));
qs = _e665;
let _e677 = given.uOwn[5i];
phi_7699_ = _e674;
if (_e677 != 0f) {
phi_7699_ = (_e674 * (1f + (0.6f * max(_e677, 0f))));
}
let _e684 = phi_7699_;
phi_7706_ = 0f;
phi_7702_ = vec3<f32>(0f, 0f, 0f);
phi_7690_ = 0i;
loop {
let _e686 = phi_7706_;
let _e688 = phi_7702_;
let _e690 = phi_7690_;
local_12 = _e688;
local_14 = _e688;
local_9 = _e686;
if (_e690 < 4i) {
let _e692 = f32(_e690);
let _e697 = ((_e606 / (6.1f + (1.3f * _e692))) + (0.27f * _e692));
let _e698 = floor(_e697);
let _e702 = (_e698 - (floor((_e698 / 991f)) * 991f));
let _e704 = (fract(_e697) * 1.12f);
param_164 = ((_e702 + (_e692 * 23f)) + 4f);
let _e708 = hash11_f((&param_164));
let _e710 = select(1f, -1f, (_e708 < 0.5f));
let _e712 = lsKl[_e690];
param_165 = _e690;
let _e713 = lsGroup_f((&param_165));
let _e715 = (_e712 + (0.8f * _e713));
if (_e690 == 0i) {
phi_7751_ = 1.3f;
} else {
phi_7751_ = select(0.12f, 0.9f, (_e690 == 2i));
}
let _e720 = phi_7751_;
let _e722 = given.uEnergy;
let _e726 = (_e720 + (((0.4f + _e722) * 0.9f) * _e715));
param_166 = 0.95f;
param_167 = 0.5f;
param_168 = _e704;
let _e729 = lsDn_f((&param_166), (&param_167), (&param_168));
local_10 = (_e686 + ((_e726 * smoothstep(0f, 0.2f, _e704)) * _e729));
phi_7760_ = _e710;
if (_e692 > 1.5f) {
param_169 = ((_e702 * 1.7f) + 2f);
let _e736 = hash11_f((&param_169));
phi_7760_ = (-(_e710) * sign((_e736 - 0.3f)));
}
let _e741 = phi_7760_;
let _e744 = given.uKind[_e690];
let _e748 = given.uOwn[1i];
let _e749 = abs(_e748);
let _e752 = lsKl[_e690];
let _e764 = given.uOwn[7i];
phi_7801_ = _e726;
if (_e764 < 0f) {
phi_7801_ = (_e726 * (1f + _e764));
}
let _e769 = phi_7801_;
let _e770 = lsRope;
let _e771 = (_e770 <= 0f);
phi_6061_ = _e771;
if _e771 {
phi_6061_ = (_e764 <= 0f);
}
let _e774 = phi_6061_;
phi_6067_ = _e774;
if _e774 {
phi_6067_ = (_e677 >= 0f);
}
let _e777 = phi_6067_;
phi_6075_ = _e777;
if _e777 {
let _e779 = qs[0u];
phi_6075_ = ((_e779 * _e741) < 0f);
}
let _e783 = phi_6075_;
if _e783 {
phi_7859_ = _e688;
continue;
}
phi_7812_ = _e688;
phi_7761_ = 0i;
loop {
let _e785 = phi_7812_;
let _e787 = phi_7761_;
local_11 = _e785;
if (_e787 < 5i) {
let _e789 = (_e787 > 2i);
phi_6094_ = _e789;
if _e789 {
phi_6094_ = (_e764 <= 0f);
}
let _e792 = phi_6094_;
if _e792 {
break;
}
qn = _e665;
let _e793 = (_e764 > 0f);
phi_6111_ = _e793;
if _e793 {
phi_6111_ = ((_e787 == 4i) || (_e787 == 1i));
}
let _e798 = phi_6111_;
if _e798 {
phi_7767_ = -(_e741);
} else {
phi_7767_ = _e741;
}
let _e801 = phi_7767_;
let _e802 = lsRope;
if (_e802 > 0f) {
let _e805 = f32(_e787);
let _e806 = ((_e692 * 3f) + _e805);
let _e816 = (((_e692 * 7f) + (_e805 * 5f)) + (3f * _e702));
let _e824 = mix(((_e806 - (floor((_e806 / 12f)) * 12f)) - 5.5f), (((_e816 - (floor((_e816 / 28f)) * 28f)) - 13.5f) * 0.43f), max(_e764, 0f));
let _e825 = lsRope;
let _e830 = qn[0u];
qn[0u] = (_e830 - (_e825 * ((_e824 * 0.125f) - 0.15f)));
let _e832 = lsRope;
let _e837 = qn[1u];
qn[1u] = (_e837 - (((_e832 * 0.0035f) * _e824) * _e824));
}
let _e839 = f32(_e787);
let _e845 = fract(((_e708 * (17.3f + (11f * _e839))) + (0.37f * _e839)));
let _e847 = fract((_e845 * 9.7f));
let _e849 = (_e704 - (0.05f * _e839));
if (_e787 == 0i) {
phi_7771_ = 1f;
} else {
phi_7771_ = (smoothstep(0.02f, 0.35f, _e715) * (0.9f - (0.2f * _e839)));
}
let _e856 = phi_7771_;
phi_7773_ = _e856;
if _e789 {
phi_7773_ = (_e764 * (0.25f + (0.6f * clamp(_e715, 0f, 1f))));
}
let _e862 = phi_7773_;
let _e863 = lsRope;
phi_7803_ = _e862;
if (_e863 > 0f) {
let _e866 = lsRope;
phi_7803_ = mix(_e862, (1f + _e715), _e866);
}
let _e869 = phi_7803_;
let _e871 = qn[0u];
qn[0u] = (_e871 * _e801);
if (_e677 < 0f) {
param_170 = (2.5f * _e677);
let _e875 = rot_f((&param_170));
let _e876 = qn;
qn = (_e875 * _e876);
}
let _e878 = qn[0u];
if (_e878 < 0f) {
phi_7905_ = _e785;
continue;
}
let _e883 = lsRope;
let _e889 = lsRope;
let _e900 = qn;
param_171 = _e900;
param_172 = (((0.14f + (0.4f * _e845)) * _e684) * (1f - (0.72f * _e883)));
param_173 = ((0.1f + (0.36f * _e847)) * (1f + (0.1f * _e889)));
param_174 = (0.25f + ((1.7f * fract((_e847 * 5.3f))) * (1f - (0.6f * _e845))));
param_175 = _e845;
param_176 = _e849;
let _e901 = lsThread_f((&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176));
l = _e901;
param_177 = 0.7f;
param_178 = 0.2f;
param_179 = _e849;
let _e904 = lsDn_f((&param_177), (&param_178), (&param_179));
let _e908 = l[0u];
let _e912 = l[1u];
phi_7905_ = (_e785 + ((((mix(vec3<f32>(0.95f, 0.24f, 0.05f), vec3<f32>(1f, 0.56f, 0.2f), vec3(_e904)) * _e908) * 1.7f) + (((vec3<f32>(1f, 0.6f, 0.22f) * mix(vec3<f32>(1f, 1f, 1f), (_e744 * 1.7f), vec3(((0.25f + (0.6f * _e749)) * clamp((2f * (_e752 + _e749)), 0f, 1f))))) * _e912) * 2.2f)) * (min(_e769, 1.8f) * _e869)));
continue;
} else {
break;
}
continuing {
let _e919 = phi_7905_;
phi_7812_ = _e919;
phi_7761_ = (_e787 + 1i);
}
}
let _e1304 = local_11;
phi_7859_ = _e1304;
continue;
} else {
break;
}
continuing {
let _e922 = phi_7859_;
let _e1284 = local_10;
phi_7706_ = _e1284;
phi_7702_ = _e922;
phi_7690_ = (_e690 + 1i);
}
}
let _e925 = given.uHits;
let _e1313 = local_14;
phi_7701_ = _e1313;
if (_e925 > 0.01f) {
let _e928 = qs[0u];
let _e930 = select(1f, -1f, (_e928 < 0f));
let _e1307 = local_12;
phi_7704_ = _e1307;
phi_7691_ = 0i;
loop {
let _e935 = phi_7704_;
let _e937 = phi_7691_;
local_15 = _e935;
if (_e937 < 5i) {
param_180 = ((f32(_e937) + (8f * _e930)) + 20f);
let _e943 = hash11_f((&param_180));
let _e945 = fract((_e943 * 23f));
let _e946 = qs[0u];
let _e949 = qs[1u];
param_181 = vec2<f32>((_e946 * _e930), _e949);
param_182 = ((0.08f + (0.3f * _e943)) * _e684);
param_183 = (0.05f + (0.25f * _e945));
param_184 = (0.2f + ((2f * fract((_e945 * 7f))) * (1f - _e943)));
param_185 = _e943;
param_186 = (0.42f + (0.36f * (1f - _e925)));
let _e962 = lsThread_f((&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186));
l_1 = _e962;
let _e967 = l_1[0u];
let _e971 = given.uKind[4i];
let _e975 = l_1[1u];
local_13 = (_e935 + ((mix(vec3<f32>(1f, 0.3f, 0.06f), vec3<f32>(1f, 0.64f, 0.26f), vec3(_e925)) * _e925) * (vec3((_e967 * 3f)) + ((mix(vec3<f32>(1f, 1f, 1f), (_e971 * 1.6f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e975) * 3f))));
continue;
} else {
break;
}
continuing {
let _e1309 = local_13;
phi_7704_ = _e1309;
phi_7691_ = (_e937 + 1i);
}
}
let _e1315 = local_15;
phi_7701_ = _e1315;
}
let _e984 = phi_7701_;
param_187 = _e665;
let _e985 = lsRing_f((&param_187));
param_188 = _e665;
param_189 = _e653;
param_190 = _e684;
let _e986 = lsCrown_f((&param_188), (&param_189), (&param_190));
let _e989 = given.uHigh;
let _e993 = given.uKeys;
let _e1003 = local_9;
let _e1010 = (((0.4f + (0.5f * _e634)) + (0.16f * _e630)) + (0.25f * (_e1003 + ((1.6f * _e925) + (1.2f * _e615)))));
let _e1012 = w_1[1u];
let _e1013 = (_e1012 - -0.285f);
let _e1014 = (*p_8);
param_191 = (_e1014 * vec2<f32>(1.5f, 4f));
let _e1016 = noise_f((&param_191));
let _e1025 = given.uKind[0i];
let _e1027 = given.uDrone;
let _e1036 = given.uKind[1i];
let _e1038 = given.uPad;
let _e1044 = (mix(vec3<f32>(0.0035f, 0.0052f, 0.0085f), vec3<f32>(0.0008f, 0.0011f, 0.0022f), vec3(smoothstep(0f, 0.55f, (_e1013 + (0.06f * (_e1016 - 0.5f)))))) + ((((_e1025 * _e1027) * 0.0045f) * exp(((-0.285f - _e1012) * 9f))) + (((_e1036 * _e1038) * 0.0022f) * smoothstep(0.1f, 0.7f, _e1013))));
phi_7710_ = _e1044;
if (_e1013 < 0.06f) {
let _e1048 = w_1[0u];
param_192 = vec2<f32>((_e1048 * 2.3f), 3f);
let _e1051 = noise_f((&param_192));
let _e1054 = w_1[0u];
param_193 = vec2<f32>((_e1054 * 17f), 8f);
let _e1057 = noise_f((&param_193));
param_194 = 0.004f;
param_195 = -0.004f;
param_196 = (((_e1012 - -0.269f) - (0.03f * _e1051)) - (0.008f * _e1057));
let _e1060 = lsDn_f((&param_194), (&param_195), (&param_196));
phi_7710_ = mix(_e1044, vec3<f32>(0.0006f, 0.0007f, 0.001f), vec3(_e1060));
}
let _e1064 = phi_7710_;
let _e1067 = given.uOwn[3i];
let _e1068 = (_e1067 != 0f);
phi_6541_ = _e1068;
if !(_e1068) {
let _e1072 = given.uOwn[4i];
phi_6541_ = (_e1072 != 0f);
}
let _e1075 = phi_6541_;
phi_7711_ = _e1064;
if _e1075 {
let _e1077 = w_1[0u];
param_197 = _e1064;
param_198 = vec2<f32>(_e1077, _e1012);
param_199 = _e665;
param_200 = _e1013;
param_201 = _e1010;
let _e1079 = lsSky_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201));
phi_7711_ = _e1079;
}
let _e1081 = phi_7711_;
let _e1082 = lsMany;
phi_7712_ = _e1081;
if (_e1082 > 0f) {
param_202 = _e1081;
let _e1084 = w_1;
param_203 = _e1084;
param_204 = 1f;
let _e1085 = lsOthers_f((&param_202), (&param_203), (&param_204));
phi_7712_ = _e1085;
}
let _e1087 = phi_7712_;
let _e1088 = lsPale;
let _e1092 = (_e666 * _e666);
let _e1101 = (_e1087 + (((vec3<f32>(1f, 0.4f, 0.12f) * (1f - _e1088)) * _e1010) * ((0.03f / (1f + (_e1092 * 160f))) + (0.003f / (1f + (_e1092 * 14f))))));
let _e1104 = ((_e665 * vec2<f32>(-1f, 1f)) - vec2<f32>(0f, _e653));
param_205 = _e1104;
param_206 = (0.04f + (0.03f * _e668));
let _e1107 = lsSmoke_f((&param_205), (&param_206));
phi_7722_ = _e1101;
if (_e1107 > 0f) {
param_207 = _e1104;
let _e1109 = lsStain_f((&param_207));
let _e1113 = given.uEnergy;
let _e1123 = (((_e1109 * _e1107) * ((0.05f + ((0.13f * _e634) * _e1113)) + (0.2f / (1f + (_e666 * 9f))))) * (0.3f + (0.35f * _e1010)));
let _e1124 = lsPale;
if (_e1124 > 0f) {
let _e1126 = lsPale;
param_208 = 1i;
let _e1130 = lsHue_f((&param_208));
let _e1133 = lsPale;
phi_7717_ = mix((_e1101 + (_e1123 * (1f - _e1126))), ((_e1130 * 0.5f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((_e1133 * clamp((_e1107 * 0.3f), 0f, 1f))));
} else {
phi_7717_ = (_e1101 + _e1123);
}
let _e1141 = phi_7717_;
phi_7722_ = _e1141;
}
let _e1143 = phi_7722_;
let _e1145 = q_11[1u];
let _e1147 = (_e1145 - (_e653 * 1.15f));
let _e1149 = q_11[0u];
let _e1151 = T[0u];
param_209 = ((((_e1149 - (_e1151 * exp((_e1147 * -6f)))) + (0.3f * _e1147)) + ((0.1f * _e1147) * _e1147)) - (0.004f * sin((_e1147 * 11f))));
param_210 = _e1147;
param_211 = 0.005f;
param_212 = (0.5f + (0.6f * _e1010));
let _e1168 = lsString_f((&param_209), (&param_210), (&param_211), (&param_212));
str_1 = _e1168;
let _e1169 = lsPale;
if (_e1169 > 0f) {
let _e1171 = lsPale;
let _e1173 = str_1;
let _e1175 = (_e1173.xyz + (vec3<f32>(0.3f, 0.27f, 0.24f) * _e1171));
str_1[0u] = _e1175.x;
str_1[1u] = _e1175.y;
str_1[2u] = _e1175.z;
}
let _e1182 = lsRope;
if (_e1182 > 0f) {
let _e1184 = str_1;
param_213 = _e1184;
param_214 = _e665;
param_215 = -0.15f;
param_216 = 0.125f;
param_217 = 0.0035f;
param_218 = _e1010;
let _e1185 = lsRoped_f((&param_213), (&param_214), (&param_215), (&param_216), (&param_217), (&param_218));
str_1 = _e1185;
}
let _e1186 = str_1;
let _e1189 = str_1[3u];
param_219 = mix(_e1143, _e1186.xyz, vec3(_e1189));
param_220 = (_e984 + (_e985 + ((vec3<f32>(1f, 0.6f, 0.24f) * _e986) * ((0.2f + (1.3f * _e989)) + (1.5f * _e993)))));
let _e1192 = lsOver_f((&param_219), (&param_220));
let _e1199 = lsPale;
let _e1202 = lsRope;
let _e1208 = given.uLow;
param_221 = (_e665 - _e626);
param_222 = _e653;
param_223 = (1.1f + (0.5f * _e1208));
param_224 = _e663;
param_225 = 1f;
let _e1211 = lsDrop_f((&param_221), (&param_222), (&param_223), (&param_224), (&param_225));
dr = _e1211;
let _e1212 = lsRope;
let _e1215 = dr[3u];
dr[3u] = (_e1215 * (1f - _e1212));
let _e1217 = dr;
let _e1219 = dr[3u];
let _e1221 = mix((_e1192 + ((((vec3<f32>(0.3f, 0.114f, 0.03f) * exp(((-(_e666) / _e653) * 1.6f))) * _e663) * (1f - _e1199)) * (1f - _e1202))), _e1217.xyz, vec3(_e1219));
let _e1228 = (((_e1221 * (0.5f - (0.5f * _e559))) * (0.7f + (0.8f * _e604))) + vec3<f32>(0.0006f, 0.001f, 0.0018f));
let _e1229 = lsDye;
let _e1230 = lsPale;
phi_7748_ = _e1228;
if ((_e1229 + _e1230) > 0f) {
let _e1233 = lsDye;
let _e1235 = lsPale;
param_226 = 0i;
let _e1238 = lsHue_f((&param_226));
phi_7748_ = (_e1228 + (_e1238 * ((_e1233 * 0.02f) + (_e1235 * 0.1f))));
}
let _e1242 = phi_7748_;
let _e1244 = (*p_8)[0u];
param_227 = vec2<f32>((((_e1244 + 0.86f) + (0.15f * _e604)) * 0.5813953f), clamp((0.1f + (_e559 * 3.9f)), 0f, 1f));
let _e1253 = piece_f((&param_227));
let _e1254 = _e1253.xyz;
let _e1257 = given.uEnergy;
let _e1264 = (*p_8)[0u];
param_228 = 0.88f;
param_229 = 0.65f;
param_230 = abs(_e1264);
let _e1266 = lsDn_f((&param_228), (&param_229), (&param_230));
let _e1270 = mix(_e1221, (_e1242 + (((((_e1254 * _e1254) * (0.25f + (0.75f * _e1257))) * 0.095f) * smoothstep(-0.35f, 0.5f, _e604)) * _e1266)), vec3(_e556));
let _e1273 = given.uOwn[2i];
if (_e1273 != 0f) {
param_231 = _e1270;
let _e1275 = (*p_8);
param_232 = _e1275;
param_233 = _e665;
param_234 = _e1010;
let _e1276 = lsGround_f((&param_231), (&param_232), (&param_233), (&param_234));
phi_7750_ = _e1276;
} else {
phi_7750_ = _e1270;
}
let _e1278 = phi_7750_;
return _e1278;
}
fn lsNeedle_f(q_12: ptr<function, vec2<f32>>, d_1: ptr<function, vec2<f32>>, L: ptr<function, f32>, seed_2: ptr<function, f32>, u_1: ptr<function, f32>) -> vec2<f32> {
var r_2: vec2<f32>;
var res_1: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var c_6: vec2<f32>;
var param_255: vec2<f32>;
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
var phi_7563_: i32;
let _e514 = (*d_1)[1u];
let _e517 = (*d_1)[0u];
let _e519 = (*q_12);
let _e520 = (*d_1);
let _e521 = (*L);
let _e523 = (_e519 - (_e520 * _e521));
r_2 = _e523;
res_1 = vec2<f32>(0f, 0f);
let _e524 = (*q_12);
let _e525 = (*d_1);
let _e527 = (*L);
let _e528 = clamp(dot(_e524, _e525), 0f, _e527);
let _e529 = (*q_12);
let _e530 = (*d_1);
let _e533 = length((_e529 - (_e530 * _e528)));
let _e534 = (*L);
let _e535 = (1.15f * _e534);
let _e536 = (*L);
let _e537 = (_e528 / _e536);
let _e540 = (dot(_e523, _e523) > (_e535 * _e535));
if ((_e533 > 0.03f) && _e540) {
let _e543 = res_1;
return _e543;
}
let _e544 = (*L);
let _e545 = (*u_1);
let _e547 = (_e544 * smoothstep(0f, 0.2f, _e545));
param_235 = 1f;
param_236 = 0.6f;
let _e548 = (*u_1);
param_237 = _e548;
let _e549 = lsDn_f((&param_235), (&param_236), (&param_237));
param_238 = _e533;
param_239 = 0.0009f;
let _e550 = lsLine_f((&param_238), (&param_239));
param_240 = (_e547 + 0.001f);
param_241 = (_e547 - 0.03f);
param_242 = _e528;
let _e553 = lsDn_f((&param_240), (&param_241), (&param_242));
param_243 = (0.3f + (0.6f * _e537));
param_244 = (0.1f + (0.25f * _e537));
let _e563 = (*u_1);
param_245 = _e563;
let _e564 = lsDn_f((&param_243), (&param_244), (&param_245));
let _e566 = (*u_1);
let _e570 = res_1[0u];
res_1[0u] = (_e570 + ((((_e550 * _e553) * (0.12f + ((0.88f * _e537) * _e537))) * _e564) * smoothstep(0f, 0.05f, _e566)));
if _e540 {
let _e572 = res_1;
return _e572;
}
let _e573 = (*u_1);
param_246 = 0.98f;
param_247 = 0.6f;
let _e575 = (*u_1);
param_248 = _e575;
let _e576 = lsDn_f((&param_246), (&param_247), (&param_248));
let _e577 = (smoothstep(0.12f, 0.4f, _e573) * _e576);
let _e580 = given.uOwn[1i];
let _e581 = (_e580 != 0f);
if _e581 {
let _e585 = res_1[0u];
res_1[0u] = (_e585 * (1f - (0.35f * abs(_e580))));
let _e588 = (*L);
let _e589 = (*seed_2);
let _e598 = r_2;
param_249 = _e598;
param_250 = ((_e588 * (0.5f + (0.25f * fract((_e589 * 9.1f))))) * (0.4f + (0.6f * _e577)));
let _e599 = (*seed_2);
param_251 = _e599;
let _e600 = lsHead_f((&param_249), (&param_250), (&param_251));
let _e603 = res_1[1u];
res_1[1u] = (_e603 + ((1.3f * _e577) * _e600));
}
let _e605 = r_2;
let _e608 = lsW;
let _e612 = (*u_1);
param_252 = 0.6f;
param_253 = 0.22f;
let _e615 = (*u_1);
param_254 = _e615;
let _e616 = lsDn_f((&param_252), (&param_253), (&param_254));
let _e620 = res_1[1u];
res_1[1u] = (_e620 + (((exp((-(dot(_e605, _e605)) / (0.00002f * _e608))) * smoothstep(0.14f, 0.2f, _e612)) * _e616) * 1.6f));
let _e622 = r_2;
let _e625 = (*u_1);
let _e628 = r_2[1u];
r_2[1u] = (_e628 + ((0.5f * dot(_e622, _e622)) * _e625));
phi_7563_ = 0i;
loop {
let _e631 = phi_7563_;
if (_e631 < 8i) {
let _e633 = f32(_e631);
let _e634 = (*seed_2);
let _e639 = (*seed_2);
let _e642 = fract((((_e634 * 37.3f) + (_e633 * 0.618f)) + ((0.21f * _e633) * _e639)));
let _e644 = (*seed_2);
let _e647 = fract(((_e642 * 13.7f) + (_e644 * 5f)));
let _e652 = (((_e633 - 3.5f) * 0.56f) + (0.62f * (_e642 - 0.5f)));
let _e653 = cos(_e652);
let _e655 = (*d_1);
let _e658 = ((_e655 * _e653) + (vec2<f32>(-(_e514), _e517) * sin(_e652)));
c_6 = _e658;
let _e659 = (*L);
let _e665 = (_e659 * (0.14f + ((0.52f * _e647) * (0.6f + (0.4f * _e653)))));
let _e666 = r_2;
let _e667 = dot(_e666, _e658);
let _e669 = c_6[1u];
let _e672 = c_6[0u];
let _e674 = dot(_e666, vec2<f32>(-(_e669), _e672));
let _e675 = clamp(_e667, 0f, _e665);
let _e676 = (*u_1);
let _e679 = ((_e676 - 0.14f) - (0.06f * _e642));
let _e680 = (_e675 / _e665);
let _e682 = (_e665 * smoothstep(0f, 0.22f, _e679));
if _e581 {
let _e683 = r_2;
param_255 = (_e683 - ((_e658 * _e665) * 1.15f));
param_256 = ((0.012f + (0.03f * _e647)) * (0.4f + (0.6f * _e577)));
param_257 = _e642;
let _e692 = lsHead_f((&param_255), (&param_256), (&param_257));
let _e694 = res_1[1u];
res_1[1u] = (_e694 + (_e577 * _e692));
}
let _e696 = abs(_e580);
param_258 = length(vec2<f32>((_e667 - _e675), _e674));
param_259 = (0.0008f * (0.5f + (0.5f * _e680)));
let _e705 = lsLine_f((&param_258), (&param_259));
param_260 = (_e682 + 0.001f);
param_261 = (_e682 - 0.02f);
param_262 = _e675;
let _e709 = lsDn_f((&param_260), (&param_261), (&param_262));
param_263 = 0.75f;
param_264 = 0.2f;
param_265 = (_e679 - (0.2f * _e680));
let _e715 = lsDn_f((&param_263), (&param_264), (&param_265));
let _e721 = res_1[0u];
res_1[0u] = (_e721 + (((((((1f - (0.8f * _e696)) * _e705) * _e709) * smoothstep(0f, 0.05f, _e679)) * _e715) * (0.35f + (0.65f * _e680))) * _e549));
let _e723 = (_e667 - _e665);
let _e725 = length(vec2<f32>(_e723, _e674));
let _e731 = (min((0.8f * _e665), 0.07f) * step(0.25f, fract((_e647 * 5.7f))));
let _e732 = (_e731 + 0.0001f);
if (_e725 < (_e731 + 0.0081f)) {
let _e736 = atan2(_e674, (_e723 + 0.000001f));
let _e740 = clamp(floor(((_e736 * 2.7777777f) + 0.5f)), -5f, 5f);
let _e748 = fract((((_e642 * 7.1f) + (_e740 * 0.377f)) + (((0.11f * _e740) * _e740) * _e647)));
let _e755 = min(abs(((_e736 - (0.36f * _e740)) - (0.3f * (_e748 - 0.5f)))), 1.5f);
let _e759 = (_e732 * (0.08f + ((0.92f * _e748) * _e748)));
let _e760 = (_e679 - 0.15f);
let _e762 = (_e725 * cos(_e755));
let _e764 = (_e759 * smoothstep(0f, 0.2f, _e760));
param_266 = ((_e725 * sin(_e755)) + max((_e762 - _e759), 0f));
param_267 = ((0.0007f * (1f - (0.8f * clamp((_e762 / _e759), 0f, 1f)))) + 0.00001f);
let _e777 = lsLine_f((&param_266), (&param_267));
param_268 = (_e764 + 0.002f);
param_269 = (_e764 - 0.006f);
param_270 = _e762;
let _e781 = lsDn_f((&param_268), (&param_269), (&param_270));
let _e783 = smoothstep(0f, 0.05f, _e760);
param_271 = 0.56f;
param_272 = 0.15f;
param_273 = (_e760 - ((0.2f * _e762) / _e732));
let _e788 = lsDn_f((&param_271), (&param_272), (&param_273));
let _e791 = res_1[1u];
res_1[1u] = (_e791 + ((((((1f - _e696) * _e777) * _e781) * _e783) * _e788) * _e549));
let _e795 = lsW;
param_274 = 0.3f;
param_275 = 0.05f;
param_276 = _e760;
let _e801 = lsDn_f((&param_274), (&param_275), (&param_276));
let _e803 = res_1[1u];
res_1[1u] = (_e803 + (((0.4f * exp(((-(_e725) * _e725) / (0.000003f * _e795)))) * _e783) * _e801));
}
continue;
} else {
break;
}
continuing {
phi_7563_ = (_e631 + 1i);
}
}
let _e806 = res_1;
return _e806;
}
fn lsPine_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var C: vec2<f32>;
var T_1: vec2<f32>;
var q_13: vec2<f32>;
var qs_1: vec2<f32>;
var param_277: f32;
var param_278: i32;
var qn_1: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var l_2: vec2<f32>;
var param_282: vec2<f32>;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: i32;
var l_3: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var l_4: vec2<f32>;
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: vec3<f32>;
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: vec2<f32>;
var param_318: vec2<f32>;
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
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: vec2<f32>;
var param_340: vec3<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: vec2<f32>;
var param_344: f32;
var param_345: vec3<f32>;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: vec2<f32>;
var param_350: i32;
var str_2: vec4<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: vec4<f32>;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: vec3<f32>;
var param_362: vec3<f32>;
var dr_1: vec4<f32>;
var param_363: vec2<f32>;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var phi_7589_: f32;
var phi_7580_: f32;
var phi_7595_: f32;
var phi_7605_: f32;
var phi_7600_: vec3<f32>;
var phi_7581_: i32;
var phi_7655_: f32;
var phi_7657_: f32;
var phi_7660_: f32;
var phi_7685_: vec3<f32>;
var phi_7601_: vec3<f32>;
var phi_7582_: i32;
var phi_7651_: f32;
var phi_7599_: vec3<f32>;
var phi_7602_: vec3<f32>;
var phi_7583_: i32;
var phi_7647_: f32;
var phi_7598_: vec3<f32>;
var local_16: f32;
var phi_7611_: f32;
var phi_4814_: bool;
var phi_7613_: vec3<f32>;
var phi_7614_: vec3<f32>;
var phi_7615_: vec3<f32>;
var phi_7619_: vec3<f32>;
var phi_7620_: vec3<f32>;
var phi_7634_: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
C = vec2<f32>(-0.12f, 0.085f);
let _e566 = given.uTime;
let _e575 = given.uCue;
let _e587 = ((vec2<f32>(sin((_e566 * 5.3f)), sin(((_e566 * 6.7f) + 1f))) * 0.0009f) + (vec2<f32>(sin((_e566 * 15f)), sin(((_e566 * 19f) + 2f))) * (0.004f * ((4f * _e575) * (1f - _e575)))));
T_1 = _e587;
let _e591 = (0.5f + (0.5f * sin((_e566 * 0.61f))));
let _e595 = given.uLevel;
let _e598 = lsPh;
let _e603 = given.uOwn[6i];
let _e606 = ((((0.0135f + (0.0012f * _e591)) + (0.004f * _e595)) + (0.0015f * _e598)) * exp2((1.9f * _e603)));
let _e607 = lsRope;
phi_7589_ = _e606;
if (_e607 > 0f) {
let _e609 = lsRope;
phi_7589_ = (_e606 * (1f - (0.6f * _e609)));
}
let _e614 = phi_7589_;
let _e622 = given.uMic;
let _e624 = ((((0.72f + (0.1f * _e591)) + (0.25f * _e595)) + (0.3f * _e575)) + (0.25f * _e622));
let _e625 = (*p_9);
let _e626 = (_e625 - vec2<f32>(-0.12f, 0.085f));
q_13 = _e626;
let _e627 = dot(_e626, _e626);
let _e629 = given.uSpace;
let _e632 = lsPh;
let _e634 = ((0.95f + (0.3f * _e629)) + (0.18f * _e632));
qs_1 = _e626;
let _e637 = given.uOwn[5i];
phi_7580_ = _e634;
if (_e637 != 0f) {
let _e647 = qs_1[1u];
qs_1[1u] = (_e647 + ((1.3f * min(_e637, 0f)) * _e627));
phi_7580_ = (_e634 * (1f + (0.9f * max(_e637, 0f))));
}
let _e650 = phi_7580_;
phi_7595_ = _e650;
if (_e603 > 0f) {
phi_7595_ = (_e650 * (1f + (0.4f * _e603)));
}
let _e656 = phi_7595_;
phi_7605_ = 0f;
phi_7600_ = vec3<f32>(0f, 0f, 0f);
phi_7581_ = 0i;
loop {
let _e658 = phi_7605_;
let _e660 = phi_7600_;
let _e662 = phi_7581_;
local_18 = _e660;
local_20 = _e660;
local_16 = _e658;
if (_e662 < 4i) {
let _e664 = f32(_e662);
let _e669 = ((_e566 / (2.9f + (0.53f * _e664))) + (0.31f * _e664));
let _e670 = floor(_e669);
let _e676 = (fract(_e669) * 1.08f);
param_277 = ((_e670 - (floor((_e670 / 991f)) * 991f)) + (_e664 * 17f));
let _e679 = hash11_f((&param_277));
let _e681 = fract((_e679 * 91.7f));
if (_e662 == 0i) {
phi_7655_ = 1.6f;
} else {
phi_7655_ = select(0.35f, 1.2f, (_e662 == 2i));
}
let _e686 = phi_7655_;
let _e688 = given.uEnergy;
let _e691 = lsKl[_e662];
param_278 = _e662;
let _e693 = lsGroup_f((&param_278));
let _e697 = (_e686 + ((0.4f + _e688) * ((0.9f * _e691) + (0.8f * _e693))));
let _e700 = given.uOwn[7i];
phi_7660_ = _e697;
if (_e700 != 0f) {
if (_e700 < 0f) {
phi_7657_ = (1f + _e700);
} else {
phi_7657_ = (1f + (0.5f * _e700));
}
let _e707 = phi_7657_;
phi_7660_ = (_e697 * _e707);
}
let _e710 = phi_7660_;
let _e711 = qs_1;
qn_1 = _e711;
let _e712 = lsRope;
if (_e712 > 0f) {
let _e714 = lsRope;
let _e715 = (_e664 - 1.5f);
let _e720 = qn_1[0u];
qn_1[0u] = (_e720 - (_e714 * ((_e715 * 0.36f) + 0.1f)));
let _e722 = lsRope;
let _e728 = qn_1[1u];
qn_1[1u] = (_e728 - ((((_e722 * 0.12f) * _e715) * _e715) * 0.35f));
}
param_279 = 0.9f;
param_280 = 0.4f;
param_281 = _e676;
let _e732 = lsDn_f((&param_279), (&param_280), (&param_281));
let _e740 = ((0.5f + (_e664 * 1.5707964f)) + ((_e679 - 0.5f) * 1.5f));
let _e743 = ((0.15f + (0.07f * _e681)) * _e656);
let _e744 = qn_1;
local_17 = (_e658 + ((_e710 * smoothstep(0f, 0.2f, _e676)) * _e732));
if (dot(_e744, _e744) > ((4.9f * _e743) * _e743)) {
phi_7685_ = _e660;
continue;
}
let _e752 = qn_1;
param_282 = _e752;
param_283 = vec2<f32>(cos(_e740), sin(_e740));
param_284 = _e743;
param_285 = _e681;
param_286 = _e676;
let _e753 = lsNeedle_f((&param_282), (&param_283), (&param_284), (&param_285), (&param_286));
l_2 = _e753;
let _e756 = given.uKind[_e662];
let _e760 = given.uOwn[1i];
let _e761 = abs(_e760);
let _e764 = lsKl[_e662];
param_287 = 0.6f;
param_288 = 0.1f;
param_289 = _e676;
let _e775 = lsDn_f((&param_287), (&param_288), (&param_289));
let _e779 = l_2[0u];
let _e783 = l_2[1u];
phi_7685_ = (_e660 + ((((mix(vec3<f32>(1f, 0.33f, 0.07f), vec3<f32>(1f, 0.6f, 0.2f), vec3(_e775)) * _e779) * 1.8f) + (((vec3<f32>(1f, 0.57f, 0.18f) * mix(vec3<f32>(1f, 1f, 1f), (_e756 * 1.7f), vec3(((0.25f + (0.6f * _e761)) * clamp((2f * (_e764 + _e761)), 0f, 1f))))) * _e783) * 2f)) * min(_e710, 1.9f)));
continue;
} else {
break;
}
continuing {
let _e790 = phi_7685_;
let _e1373 = local_17;
phi_7605_ = _e1373;
phi_7600_ = _e790;
phi_7581_ = (_e662 + 1i);
}
}
let _e794 = given.uOwn[7i];
let _e795 = (_e794 > 0f);
let _e1389 = local_20;
phi_7599_ = _e1389;
if (_e795 && (_e627 < 0.3f)) {
let _e1382 = local_18;
phi_7601_ = _e1382;
phi_7582_ = 0i;
loop {
let _e799 = phi_7601_;
let _e801 = phi_7582_;
local_21 = _e799;
if ((_e801 < 2i) && (_e627 < 0.2f)) {
let _e806 = qs_1[1u];
let _e808 = qs_1[0u];
let _e810 = atan2(_e806, (_e808 + 0.000001f));
let _e813 = (_e566 * 0.011f);
let _e814 = ((_e810 * 1.4323944f) + _e813);
if (_e801 == 0i) {
phi_7651_ = 0f;
} else {
phi_7651_ = select(-1f, 1f, (fract(_e814) > 0.5f));
}
let _e821 = phi_7651_;
let _e822 = (floor(_e814) + _e821);
let _e826 = (_e822 - (floor((_e822 / 9f)) * 9f));
param_290 = (_e826 + 32f);
let _e829 = hash11_f((&param_290));
let _e834 = ((_e566 / (4.3f + (2f * _e829))) + (5f * _e829));
let _e835 = floor(_e834);
param_291 = ((_e835 - (floor((_e835 / 977f)) * 977f)) + (_e826 * 3.3f));
let _e842 = hash11_f((&param_291));
let _e847 = (((_e822 + 0.5f) + (0.5f * (_e842 - 0.5f))) - _e813);
let _e849 = (_e847 * 0.69813174f);
let _e852 = i32(_e826);
let _e859 = (_e852 - (i32(floor((f32(_e852) / f32(4i)))) * 4i));
let _e861 = lsKl[_e859];
param_292 = _e859;
let _e863 = lsGroup_f((&param_292));
let _e871 = qs_1;
param_293 = _e871;
param_294 = vec2<f32>(cos(_e849), sin(_e849));
param_295 = ((0.11f + (0.14f * _e842)) * _e656);
param_296 = _e842;
param_297 = (fract(_e834) * 1.08f);
let _e872 = lsNeedle_f((&param_293), (&param_294), (&param_295), (&param_296), (&param_297));
l_3 = _e872;
let _e876 = l_3[0u];
let _e881 = given.uKind[_e859];
let _e886 = l_3[1u];
local_19 = (_e799 + ((((vec3<f32>(1f, 0.45f, 0.13f) * _e876) * 1.6f) + (((vec3<f32>(1f, 0.57f, 0.18f) * mix(vec3<f32>(1f, 1f, 1f), (_e881 * 1.8f), vec3<f32>(0.5f, 0.5f, 0.5f))) * _e886) * 1.8f)) * ((_e794 * ((0.5f + _e861) + _e863)) * 0.8f)));
continue;
} else {
break;
}
continuing {
let _e1384 = local_19;
phi_7601_ = _e1384;
phi_7582_ = (_e801 + 1i);
}
}
let _e1391 = local_21;
phi_7599_ = _e1391;
}
let _e894 = phi_7599_;
let _e896 = given.uHits;
phi_7598_ = _e894;
if ((_e896 > 0.01f) && (_e627 < 0.2f)) {
let _e901 = qs_1[1u];
let _e903 = qs_1[0u];
let _e905 = atan2(_e901, (_e903 + 0.000001f));
let _e908 = (_e566 * 0.013f);
let _e909 = ((_e905 * 1.2732395f) + _e908);
phi_7602_ = _e894;
phi_7583_ = 0i;
loop {
let _e915 = phi_7602_;
let _e917 = phi_7583_;
local_23 = _e915;
if (_e917 < 2i) {
if (_e917 == 0i) {
phi_7647_ = 0f;
} else {
phi_7647_ = select(-1f, 1f, (fract(_e909) > 0.5f));
}
let _e924 = phi_7647_;
let _e925 = (floor(_e909) + _e924);
param_298 = ((_e925 - (floor((_e925 / 8f)) * 8f)) + 3.3f);
let _e931 = hash11_f((&param_298));
let _e936 = (((_e925 + 0.5f) + (0.8f * (_e931 - 0.5f))) - _e908);
let _e938 = (_e936 * 0.7853982f);
let _e947 = qs_1;
param_299 = _e947;
param_300 = vec2<f32>(cos(_e938), sin(_e938));
param_301 = ((0.07f + (0.15f * fract((_e931 * 17f)))) * _e656);
param_302 = _e931;
param_303 = (0.42f + (0.36f * (1f - _e896)));
let _e948 = lsNeedle_f((&param_299), (&param_300), (&param_301), (&param_302), (&param_303));
l_4 = _e948;
let _e953 = l_4[0u];
let _e957 = given.uKind[4i];
let _e961 = l_4[1u];
local_22 = (_e915 + ((mix(vec3<f32>(1f, 0.3f, 0.06f), vec3<f32>(1f, 0.64f, 0.26f), vec3(_e896)) * _e896) * (vec3((_e953 * 2.4f)) + ((mix(vec3<f32>(1f, 1f, 1f), (_e957 * 1.6f), vec3<f32>(0.4f, 0.4f, 0.4f)) * _e961) * 3f))));
continue;
} else {
break;
}
continuing {
let _e1394 = local_22;
phi_7602_ = _e1394;
phi_7583_ = (_e917 + 1i);
}
}
let _e1399 = local_23;
phi_7598_ = _e1399;
}
let _e970 = phi_7598_;
param_304 = _e626;
let _e971 = lsRing_f((&param_304));
param_305 = _e626;
param_306 = _e614;
param_307 = _e656;
let _e972 = lsCrown_f((&param_305), (&param_306), (&param_307));
let _e975 = given.uEnergy;
let _e978 = given.uHigh;
let _e982 = given.uKeys;
let _e992 = local_16;
let _e999 = (((0.35f + (0.5f * _e595)) + (0.16f * _e591)) + (0.35f * (_e992 + ((1.6f * _e896) + (1.2f * _e575)))));
let _e1000 = length(_e626);
let _e1002 = (*p_9)[1u];
let _e1003 = (*p_9);
param_308 = ((_e1003 * 2f) + vec2((0.3f * sin((_e566 * 0.03f)))));
let _e1010 = noise_f((&param_308));
let _e1019 = given.uKind[0i];
let _e1021 = given.uDrone;
param_309 = 0.35f;
param_310 = -0.35f;
let _e1024 = (*p_9)[1u];
param_311 = _e1024;
let _e1025 = lsDn_f((&param_309), (&param_310), (&param_311));
let _e1029 = given.uKind[1i];
let _e1031 = given.uPad;
let _e1034 = (*p_9)[1u];
let _e1040 = (_e1000 * _e1000);
let _e1049 = ((mix(vec3<f32>(0.003f, 0.0017f, 0.0013f), vec3<f32>(0.001f, 0.0013f, 0.0024f), vec3(smoothstep(-0.3f, 0.45f, (_e1002 + (0.1f * (_e1010 - 0.5f)))))) + ((((_e1019 * _e1021) * 0.0016f) * _e1025) + (((_e1029 * _e1031) * 0.003f) * smoothstep(-0.1f, 0.5f, _e1034)))) + ((vec3<f32>(1f, 0.36f, 0.1f) * _e999) * ((0.03f / (1f + (_e1040 * 400f))) + (0.004f / (1f + (_e1040 * 18f))))));
phi_7611_ = _e999;
if _e795 {
phi_7611_ = (_e999 * (1f + (0.3f * _e794)));
}
let _e1054 = phi_7611_;
let _e1057 = given.uOwn[3i];
let _e1058 = (_e1057 != 0f);
phi_4814_ = _e1058;
if !(_e1058) {
let _e1062 = given.uOwn[4i];
phi_4814_ = (_e1062 != 0f);
}
let _e1065 = phi_4814_;
phi_7613_ = _e1049;
if _e1065 {
let _e1066 = (*p_9)[1u];
param_312 = _e1049;
let _e1068 = (*p_9);
param_313 = _e1068;
param_314 = _e626;
param_315 = (_e1066 + 0.34f);
param_316 = _e1054;
let _e1069 = lsSky_f((&param_312), (&param_313), (&param_314), (&param_315), (&param_316));
phi_7613_ = _e1069;
}
let _e1071 = phi_7613_;
let _e1074 = given.uOwn[2i];
let _e1076 = lsPale;
let _e1080 = clamp((1f - (1.5f * max(abs(_e1074), _e1076))), 0f, 1f);
let _e1082 = (0.35f * (1f - _e1080));
let _e1083 = (*p_9)[1u];
let _e1086 = (*p_9)[0u];
let _e1089 = (((_e1083 + 0.362f) - (0.035f * _e1086)) + _e1082);
let _e1090 = (*p_9)[0u];
let _e1092 = C[0u];
let _e1093 = (_e1090 - _e1092);
let _e1097 = (1f / (1f + ((_e1093 * _e1093) * 6f)));
let _e1099 = (_e1097 * sqrt(_e1097));
phi_7614_ = _e1071;
if ((_e1089 < 0.12f) && (_e1080 > 0f)) {
let _e1103 = (*p_9)[0u];
param_317 = vec2<f32>((_e1103 * 5f), (_e1089 * 190f));
let _e1107 = noise_f((&param_317));
let _e1109 = (*p_9)[0u];
param_318 = vec2<f32>(((_e1109 * 13f) + 7f), (_e1089 * 460f));
let _e1114 = noise_f((&param_318));
let _e1116 = ((_e1107 * 0.6f) + (_e1114 * 0.4f));
let _e1125 = (*p_9)[0u];
param_319 = vec2<f32>(((_e1125 + 0.86f) * 0.5813953f), clamp((0.15f - (_e1089 * 8f)), 0f, 1f));
let _e1132 = piece_f((&param_319));
let _e1133 = _e1132.xyz;
let _e1147 = (*p_9)[0u];
param_320 = 0.86f;
param_321 = 0.6f;
param_322 = abs(_e1147);
let _e1149 = lsDn_f((&param_320), (&param_321), (&param_322));
let _e1151 = (((((vec3<f32>(0.32f, 0.13f, 0.05f) + ((_e1019 * 0.06f) * _e1021)) * (0.3f + (1.2f * _e1116))) * _e1054) * _e1099) + (((((((_e1133 * _e1133) * (0.4f + (0.6f * _e975))) * (0.35f + ((1.5f * _e1116) * _e1116))) * vec3<f32>(1.15f, 0.85f, 0.65f)) * (0.5f + (0.5f * _e1099))) * 2f) * _e1149));
let _e1152 = lsPx;
let _e1155 = lsPx;
param_323 = _e1155;
param_324 = -(_e1152);
param_325 = (_e1089 + 0.03f);
let _e1156 = lsDn_f((&param_323), (&param_324), (&param_325));
param_326 = ((_e1089 + 0.028f) * 454.54547f);
let _e1163 = lsBump_f((&param_326));
let _e1166 = lsPx;
let _e1168 = lsPx;
param_327 = _e1168;
param_328 = -(_e1166);
param_329 = _e1089;
let _e1169 = lsDn_f((&param_327), (&param_328), (&param_329));
let _e1180 = lsPx;
let _e1183 = lsPx;
param_330 = _e1183;
param_331 = -(_e1180);
param_332 = (_e1089 + 0.088f);
let _e1184 = lsDn_f((&param_330), (&param_331), (&param_332));
let _e1187 = (*p_9)[0u];
let _e1191 = (*p_9)[1u];
param_333 = 0.003f;
param_334 = 0f;
param_335 = (abs((_e1191 + 0.262f)) - 0.008f);
let _e1195 = lsDn_f((&param_333), (&param_334), (&param_335));
let _e1198 = (*p_9)[0u];
let _e1199 = (_e1198 - 0.475f);
let _e1201 = lsPx;
let _e1203 = (*p_9)[1u];
let _e1209 = lsPx;
param_336 = _e1209;
param_337 = -(_e1201);
param_338 = max(((abs((_e1187 - 0.475f)) - 0.026f) - (0.008f * _e1195)), (((_e1203 + 0.25f) + (_e1199 * (_e1199 * 33.333336f))) + _e1082));
let _e1210 = lsDn_f((&param_336), (&param_337), (&param_338));
let _e1211 = (*p_9)[0u];
let _e1213 = (*p_9)[1u];
param_339 = vec2<f32>((_e1211 * 210f), (_e1213 * 6f));
let _e1216 = noise_f((&param_339));
let _e1219 = clamp((-0.2f - (_e1199 * 30.000002f)), 0f, 1f);
let _e1228 = (*p_9)[1u];
phi_7614_ = mix(mix(mix(mix(_e1071, ((_e1151 * 0.62f) + ((((vec3<f32>(0.26f, 0.13f, 0.052f) * _e1054) * _e1099) * _e1099) * _e1163)), vec3(_e1169)), ((_e1151 * mix(0.1f, 0.05f, clamp((_e1089 * -10f), 0f, 1f))) + vec3<f32>(0.0004f, 0.0003f, 0.0003f)), vec3(_e1156)), vec3<f32>(0.0013f, 0.0009f, 0.0008f), vec3(_e1184)), ((((((vec3<f32>(0.32f, 0.13f, 0.05f) * (0.4f + _e1216)) * _e1054) * 0.4f) * (((_e1219 * _e1219) * 0.5f) + 0.03f)) * exp((-2f * max((-0.25f - _e1228), 0f)))) + vec3<f32>(0.0004f, 0.0003f, 0.0003f)), vec3(_e1210));
}
let _e1239 = phi_7614_;
let _e1240 = lsMany;
phi_7615_ = _e1239;
if (_e1240 > 0f) {
param_340 = _e1239;
let _e1242 = (*p_9);
param_341 = _e1242;
param_342 = 0f;
let _e1243 = lsOthers_f((&param_340), (&param_341), (&param_342));
phi_7615_ = _e1243;
}
let _e1245 = phi_7615_;
let _e1246 = (_e625 - vec2<f32>(-0.12f, 0.097f));
param_343 = _e1246;
param_344 = (0.03f + (0.03f * _e629));
let _e1249 = lsSmoke_f((&param_343), (&param_344));
phi_7619_ = _e1245;
if (_e1074 != 0f) {
param_345 = _e1245;
let _e1251 = (*p_9);
param_346 = _e1251;
param_347 = _e626;
param_348 = _e1054;
let _e1252 = lsGround_f((&param_345), (&param_346), (&param_347), (&param_348));
phi_7619_ = _e1252;
}
let _e1254 = phi_7619_;
phi_7634_ = _e1254;
if (_e1249 > 0f) {
param_349 = _e1246;
let _e1256 = lsStain_f((&param_349));
let _e1268 = (((_e1256 * _e1249) * ((0.05f + ((0.13f * _e595) * _e975)) + (0.3f / (1f + (_e1000 * 12f))))) * (0.3f + (0.35f * _e1054)));
let _e1269 = lsPale;
if (_e1269 > 0f) {
let _e1271 = lsPale;
param_350 = 1i;
let _e1275 = lsHue_f((&param_350));
let _e1278 = lsPale;
phi_7620_ = mix((_e1254 + (_e1268 * (1f - _e1271))), ((_e1275 * 0.5f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((_e1278 * clamp((_e1249 * 0.3f), 0f, 1f))));
} else {
phi_7620_ = (_e1254 + _e1268);
}
let _e1286 = phi_7620_;
phi_7634_ = _e1286;
}
let _e1288 = phi_7634_;
let _e1290 = q_13[1u];
let _e1292 = (_e1290 - (_e614 * 1.1f));
let _e1294 = q_13[0u];
let _e1296 = T_1[0u];
param_351 = ((((_e1294 - (_e1296 * exp((_e1292 * -6f)))) - (0.16f * _e1292)) - ((0.05f * _e1292) * _e1292)) - (0.004f * sin((_e1292 * 14f))));
param_352 = _e1292;
param_353 = 0.0035f;
param_354 = (0.5f + (0.6f * _e1054));
let _e1313 = lsString_f((&param_351), (&param_352), (&param_353), (&param_354));
str_2 = _e1313;
let _e1314 = lsPale;
if (_e1314 > 0f) {
let _e1316 = lsPale;
let _e1318 = str_2;
let _e1320 = (_e1318.xyz + (vec3<f32>(0.3f, 0.27f, 0.24f) * _e1316));
str_2[0u] = _e1320.x;
str_2[1u] = _e1320.y;
str_2[2u] = _e1320.z;
}
let _e1327 = lsRope;
if (_e1327 > 0f) {
let _e1329 = str_2;
param_355 = _e1329;
param_356 = _e626;
param_357 = 0.1f;
param_358 = 0.36f;
param_359 = 0.042f;
param_360 = _e1054;
let _e1330 = lsRoped_f((&param_355), (&param_356), (&param_357), (&param_358), (&param_359), (&param_360));
str_2 = _e1330;
}
let _e1331 = str_2;
let _e1334 = str_2[3u];
param_361 = mix(_e1288, _e1331.xyz, vec3(_e1334));
param_362 = (_e970 + (_e971 + ((vec3<f32>(1f, 0.6f, 0.24f) * _e972) * ((0.6f + ((1.2f + _e975) * _e978)) + (1.5f * _e982)))));
let _e1337 = lsOver_f((&param_361), (&param_362));
let _e1340 = given.uLow;
param_363 = (_e626 - _e587);
param_364 = _e614;
param_365 = (1.04f + (0.5f * _e1340));
param_366 = _e624;
param_367 = 0f;
let _e1343 = lsDrop_f((&param_363), (&param_364), (&param_365), (&param_366), (&param_367));
dr_1 = _e1343;
let _e1350 = lsPale;
let _e1354 = lsRope;
let _e1358 = lsRope;
let _e1361 = dr_1[3u];
dr_1[3u] = (_e1361 * (1f - _e1358));
let _e1363 = dr_1;
let _e1365 = dr_1[3u];
return mix((_e1337 + ((((vec3<f32>(0.3f, 0.105f, 0.021f) * exp(((-(_e1000) / _e614) * 1.6f))) * _e624) * (1f - (0.8f * _e1350))) * (1f - _e1354))), _e1363.xyz, vec3(_e1365));
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_368: vec2<f32>;
var param_369: vec2<f32>;
var param_370: vec3<f32>;
var phi_7906_: vec3<f32>;
let _e469 = given.uRes[1u];
lsPx = (0.6f / _e469);
let _e472 = given.uTone;
lsW = (1.25f - (0.4f * _e472));
lsHalo = (0.34f - (0.2f * _e472));
let _e479 = given.uOwn[3i];
let _e480 = max(_e479, 0f);
let _e485 = given.uOwn[5i];
let _e489 = lsW;
lsW = (_e489 * ((1f + (0.9f * _e480)) + (0.5f * max(_e485, 0f))));
let _e492 = given.uLoop;
lsPh = (0.5f - (0.5f * cos((6.2831855f * _e492))));
let _e498 = given.uDrone;
let _e500 = given.uPad;
let _e502 = given.uTexture;
let _e504 = given.uPhrase;
lsKl = vec4<f32>(_e498, _e500, _e502, _e504);
lsPale = _e480;
lsDye = max(-(_e479), 0f);
let _e510 = given.uOwn[0i];
lsMany = max(_e510, 0f);
lsRope = max(-(_e510), 0f);
let _e515 = given.uVar;
if (_e515 < 0.5f) {
let _e517 = (*p_10);
param_368 = _e517;
let _e518 = lsPine_f((&param_368));
phi_7906_ = _e518;
} else {
let _e519 = (*p_10);
param_369 = _e519;
let _e520 = lsWillow_f((&param_369));
phi_7906_ = _e520;
}
let _e522 = phi_7906_;
param_370 = _e522;
let _e523 = screenOf_f((&param_370));
return _e523;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_371: f32;
var phi_7907_: f32;
let _e467 = given.uStand[0u];
param_371 = _e467;
let _e468 = rot_f((&param_371));
let _e469 = (*p_11);
(*p_11) = (_e468 * _e469);
let _e473 = given.uBend[0u];
if (_e473 > 1.5f) {
let _e475 = (6.2831855f / _e473);
let _e476 = (*p_11);
let _e477 = length(_e476);
if (_e477 > 0.00001f) {
let _e480 = (*p_11)[1u];
let _e482 = (*p_11)[0u];
phi_7907_ = atan2(_e480, _e482);
} else {
phi_7907_ = 0f;
}
let _e485 = phi_7907_;
let _e492 = abs(((_e485 - (floor((_e485 / _e475)) * _e475)) - (3.1415927f / _e473)));
(*p_11) = (vec2<f32>(cos(_e492), sin(_e492)) * _e477);
}
let _e499 = given.uBend[1u];
let _e501 = (*p_11);
let _e502 = (*p_11);
let _e507 = (*p_11);
(*p_11) = (_e507 * max(0.2f, (1f + ((0.55f * _e499) * dot(_e501, _e502)))));
let _e511 = given.uBend[2u];
let _e514 = (*p_11)[1u];
let _e517 = given.uTime;
let _e521 = (*p_11)[1u];
let _e529 = (*p_11)[0u];
let _e534 = (*p_11)[0u];
let _e543 = (*p_11);
(*p_11) = (_e543 + (vec2<f32>((sin(((_e514 * 9f) + (_e517 * 0.53f))) + (0.6f * sin(((_e521 * 21f) - (_e517 * 0.71f))))), (sin(((_e529 * 8f) - (_e517 * 0.47f))) + (0.6f * sin(((_e534 * 19f) + (_e517 * 0.67f)))))) * (0.02f * _e511)));
let _e545 = (*p_11);
let _e548 = given.uStand[3u];
let _e552 = given.uStand;
return ((_e545 / vec2(_e548)) + _e552.yz);
}
fn main_1() {
var param_372: vec2<f32>;
var param_373: vec2<f32>;
var param_374: vec3<f32>;
var param_375: vec2<f32>;
var param_376: vec3<f32>;
var param_377: f32;
var param_378: vec3<f32>;
var param_379: vec2<f32>;
var phi_7541_: vec2<f32>;
var phi_7542_: vec3<f32>;
let _e472 = gl_FragCoord_1[0u];
let _e475 = given.uRes[1u];
let _e477 = gl_FragCoord_1[1u];
let _e479 = gl_FragCoord_1;
let _e484 = vec4<f32>(_e472, (_e475 - _e477), _e479.z, _e479.w).xy;
let _e486 = given.uRes;
let _e490 = ((_e484 - (_e486 * 0.5f)) / vec2(_e475));
let _e492 = given.uSize;
let _e495 = (_e490 / vec2((0.5f + _e492)));
let _e497 = given.uWorld;
let _e498 = (_e497 > 0.5f);
phi_7541_ = _e495;
if _e498 {
param_372 = _e495;
let _e499 = worldStand_f((&param_372));
phi_7541_ = _e499;
}
let _e501 = phi_7541_;
param_373 = _e501;
let _e502 = render_f((&param_373));
let _e503 = max(_e502, vec3<f32>(0f, 0f, 0f));
phi_7542_ = _e503;
if _e498 {
param_374 = _e503;
param_375 = _e490;
let _e504 = worldColour_f((&param_374), (&param_375));
phi_7542_ = _e504;
}
let _e506 = phi_7542_;
param_376 = _e506;
let _e508 = given.uHue;
param_377 = _e508;
let _e509 = hueShift_f((&param_376), (&param_377));
param_378 = _e509;
let _e510 = grade_f((&param_378));
let _e512 = given.uTime;
param_379 = (_e484 + vec2((fract(_e512) * 91.7f)));
let _e517 = hash21_f((&param_379));
let _e522 = clamp((_e510 + vec3(((_e517 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e522.x, _e522.y, _e522.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
