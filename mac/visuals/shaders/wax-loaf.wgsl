const table_0: array<i32, 5> = array<i32, 5>(4i, 1i, 5i, 2i, 3i);
const table_1: array<i32, 5> = array<i32, 5>(4i, 6i, 5i, 2i, 3i);
const table_2: array<vec4<f32>, 3> = array<vec4<f32>, 3>(vec4<f32>(0.05f, 0.07f, 0.44f, 0.75f), vec4<f32>(-0.43f, -0.1f, 0.27f, -0.9f), vec4<f32>(0.14f, 0.06f, 0.26f, 0.1f));
const table_3: array<vec2<i32>, 3> = array<vec2<i32>, 3>(vec2<i32>(2i, 4i), vec2<i32>(6i, 5i), vec2<i32>(5i, 2i));
const table_4: array<vec2<f32>, 4> = array<vec2<f32>, 4>(vec2<f32>(0.1f, 0.385f), vec2<f32>(0.4f, -0.05f), vec2<f32>(-0.4f, 0.37f), vec2<f32>(-0.2f, -0.17f));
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
var<private> wlC: array<vec3<f32>, 7>;
var<private> wlHoney: vec3<f32>;
var<private> wlSkin: vec3<f32>;
var<private> wlH: vec2<f32>;
var<private> wlR: f32;
var<private> wlL: vec3<f32>;
var<private> wlSun: vec3<f32>;
var<private> wlSky: vec3<f32>;
var<private> wlDip: f32;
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
var phi_6374_: bool;
let _e468 = given.uCalm;
let _e469 = (_e468 <= 0f);
phi_6374_ = _e469;
if _e469 {
let _e471 = given.uPull;
phi_6374_ = (_e471 <= 0f);
}
let _e474 = phi_6374_;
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
var phi_7063_: f32;
var phi_7064_: vec3<f32>;
var phi_7065_: f32;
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
phi_7063_ = _e488;
if (_e491 > 0f) {
let _e493 = (*c_5);
(*c_5) = max((_e493 + vec3((_e491 * (1f - (2f * min(_e488, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e501 = (*c_5);
param_3 = _e501;
let _e502 = worldLight_f((&param_3));
phi_7063_ = _e502;
}
let _e504 = phi_7063_;
let _e506 = given.uToned;
if (_e506 > 0f) {
let _e508 = clamp(_e504, 0f, 1f);
if (_e508 < 0.5f) {
let _e512 = given.uTones[0i];
let _e515 = given.uTones[1i];
phi_7064_ = mix(_e512, _e515, vec3(smoothstep(0f, 0.5f, _e508)));
} else {
let _e521 = given.uTones[1i];
let _e524 = given.uTones[2i];
phi_7064_ = mix(_e521, _e524, vec3(smoothstep(0.5f, 1f, _e508)));
}
let _e529 = phi_7064_;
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
phi_7065_ = mix(1f, (1f - _e554), -(_e556));
} else {
phi_7065_ = mix(1f, _e554, _e556);
}
let _e563 = phi_7065_;
let _e564 = (*c_5);
let _e566 = given.uMist;
(*c_5) = mix(_e564, _e566.xyz, vec3(clamp((_e549 * mix(1f, (1.4f * _e563), abs(_e556))), 0f, 1f)));
}
let _e575 = (*c_5);
let _e577 = given.uEdge;
let _e578 = (*p_1);
return (_e575 * (1f - (_e577 * smoothstep(0.3f, 1.05f, length((_e578 * vec2<f32>(0.8f, 1.1f)))))));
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
fn wlThree_f(k: ptr<function, f32>, a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_6545_: vec3<f32>;
let _e467 = (*k);
if (_e467 < 0f) {
let _e469 = (*b);
let _e470 = (*a);
let _e471 = (*k);
phi_6545_ = mix(_e469, _e470, vec3(-(_e471)));
} else {
let _e475 = (*b);
let _e476 = (*c_6);
let _e477 = (*k);
phi_6545_ = mix(_e475, _e476, vec3(_e477));
}
let _e481 = phi_6545_;
return _e481;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e464 = (*x);
let _e466 = (clamp(_e464, 0f, 1f) * 15f);
let _e468 = i32(floor(_e466));
let _e471 = given.uBands[_e468];
let _e476 = given.uBands[min((_e468 + 1i), 15i)];
return mix(_e471, _e476, fract(_e466));
}
fn wlTo_f(n: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>) -> f32 {
let _e465 = (*n);
let _e466 = (*l);
return max(dot(_e465, _e466), 0f);
}
fn wlIn_f(px: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e465 = (*px);
let _e467 = (*px);
let _e468 = (*d);
return (1f - smoothstep(-(_e465), _e467, _e468));
}
fn wlPane_f(pos: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> f32 {
var g: vec2<f32>;
var b_1: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e471 = wlL;
let _e473 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e471));
let _e474 = wlL;
let _e476 = (*pos);
let _e478 = (*pos);
let _e481 = (vec2<f32>(dot(_e476, _e473), dot(_e478, cross(_e474, _e473))) - vec2<f32>(0.3f, 0.62f));
g = _e481;
b_1 = (abs(_e481) - vec2<f32>(1.5f, 1.15f));
let _e485 = g[0u];
let _e490 = g[1u];
let _e494 = (*soft);
param_9 = _e494;
let _e496 = b_1[0u];
param_10 = _e496;
let _e497 = wlIn_f((&param_9), (&param_10));
let _e498 = (*soft);
param_11 = _e498;
let _e500 = b_1[1u];
param_12 = _e500;
let _e501 = wlIn_f((&param_11), (&param_12));
let _e503 = (*soft);
return ((_e497 * _e501) * mix(0.45f, 1f, smoothstep(0.012f, (0.03f + (_e503 * 0.6f)), min(abs((abs(_e485) - 0.5f)), abs((_e490 + 0.62f))))));
}
fn wlFace_f(m: ptr<function, vec4<f32>>, q_1: ptr<function, vec2<f32>>, z: ptr<function, f32>, px_1: ptr<function, f32>, sd: ptr<function, f32>) -> vec3<f32> {
let _e468 = (*m);
let _e470 = wlHoney;
let _e471 = (*px_1);
let _e473 = (*px_1);
let _e475 = (*sd);
let _e477 = (*q_1)[0u];
let _e479 = (*z);
let _e484 = (*q_1)[1u];
let _e486 = (*z);
let _e494 = wlHoney;
let _e496 = (*sd);
let _e500 = mix(mix(_e468.xyz, _e470, vec3(smoothstep((-0.038f - _e471), (-0.038f + _e473), (_e475 + ((0.008f * sin(((_e477 * 9f) + _e479))) * sin(((_e484 * 11f) - _e486))))))), (_e494 * 1.15f), vec3((0.35f * smoothstep(-0.09f, 0f, _e496))));
let _e504 = given.uKind[4i];
let _e507 = (*m)[3u];
return mix((_e500 * _e500), mix(vec3<f32>(1.7f, 1.25f, 0.6f), _e504, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3((clamp(_e507, 0f, 1f) * 0.85f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_351_: bool;
var phi_358_: bool;
var phi_365_: bool;
let _e465 = (*uv)[0u];
let _e466 = (_e465 < 0f);
phi_351_ = _e466;
if !(_e466) {
let _e468 = (*uv)[0u];
phi_351_ = (_e468 > 1f);
}
let _e471 = phi_351_;
phi_358_ = _e471;
if !(_e471) {
let _e474 = (*uv)[1u];
phi_358_ = (_e474 < 0f);
}
let _e477 = phi_358_;
phi_365_ = _e477;
if !(_e477) {
let _e480 = (*uv)[1u];
phi_365_ = (_e480 > 1f);
}
let _e483 = phi_365_;
if _e483 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e484 = (*uv);
let _e485 = textureSample(uMapT, uMapS, _e484);
return _e485;
}
fn wlLay_f(c_7: ptr<function, vec3<f32>>, d_1: ptr<function, f32>, rind: ptr<function, f32>, px_2: ptr<function, f32>, rc: ptr<function, vec3<f32>>, bc: ptr<function, vec3<f32>>) {
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e473 = (*c_7);
let _e474 = (*rc);
let _e475 = (*d_1);
let _e476 = (*rind);
let _e478 = (*px_2);
param_13 = _e478;
param_14 = (_e475 - _e476);
let _e479 = wlIn_f((&param_13), (&param_14));
(*c_7) = mix(_e473, _e474, vec3(_e479));
let _e482 = (*c_7);
let _e483 = (*bc);
let _e484 = (*px_2);
param_15 = _e484;
let _e485 = (*d_1);
param_16 = _e485;
let _e486 = wlIn_f((&param_15), (&param_16));
(*c_7) = mix(_e482, _e483, vec3(_e486));
return;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e464 = (*a_1);
let _e465 = cos(_e464);
let _e466 = (*a_1);
let _e467 = sin(_e466);
return mat2x2<f32>(vec2<f32>(_e465, -(_e467)), vec2<f32>(_e467, _e465));
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e464 = (*n_1);
return fract((sin((_e464 * 127.1f)) * 43758.547f));
}
fn wlLand_f(q_2: ptr<function, vec2<f32>>, z_1: ptr<function, f32>, px_3: ptr<function, f32>, hit: ptr<function, f32>) -> vec4<f32> {
var param_17: vec3<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: f32;
var param_32: f32;
var m_1: vec4<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var phi_6553_: vec3<f32>;
var phi_6550_: i32;
var phi_6552_: vec3<f32>;
var phi_6551_: i32;
var phi_6557_: vec3<f32>;
var phi_6566_: vec3<f32>;
var phi_6563_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e507 = wlC[0i];
let _e509 = wlC[6i];
let _e511 = (*q_2)[1u];
let _e515 = (*q_2);
let _e516 = (*z_1);
let _e521 = (*z_1);
let _e528 = length((_e515 - vec2<f32>((-0.1f + (0.04f * sin((_e516 * 0.5f)))), (0.24f + (0.02f * cos((_e521 * 0.7f)))))));
let _e530 = given.uDrone;
let _e534 = (_e528 - (0.1f * (0.8f + (0.5f * _e530))));
let _e535 = (*hit);
let _e536 = max(_e534, 0f);
let _e542 = given.uLevel;
param_17 = mix(_e507, _e509, vec3(smoothstep(-0.1f, 0.5f, _e511)));
param_18 = _e534;
param_19 = (0.03f + (0.03f * _e542));
let _e545 = (*px_3);
param_20 = _e545;
let _e547 = wlC[1i];
param_21 = _e547;
let _e549 = wlC[2i];
param_22 = _e549;
wlLay_f((&param_17), (&param_18), (&param_19), (&param_20), (&param_21), (&param_22));
let _e550 = param_17;
let _e552 = wlC[5i];
let _e554 = (*px_3);
param_23 = _e554;
param_24 = (_e534 + 0.045f);
let _e555 = wlIn_f((&param_23), (&param_24));
phi_6553_ = mix(_e550, _e552, vec3(_e555));
phi_6550_ = 0i;
loop {
let _e559 = phi_6553_;
let _e561 = phi_6550_;
local_2 = _e559;
if (_e561 < 3i) {
let _e563 = f32(_e561);
let _e564 = (*q_2)[1u];
let _e569 = (*q_2)[0u];
let _e573 = (*z_1);
let _e578 = (*q_2)[0u];
let _e580 = (*z_1);
let _e586 = (_e578 - (0.34f * sin((((_e563 * 2.4f) + (_e580 * 0.3f)) + 0.8f))));
let _e589 = given.uPad;
param_25 = _e559;
param_26 = ((abs((((_e564 - 0.37f) + (0.085f * _e563)) - (0.014f * sin((((_e569 * 7f) + (_e563 * 3f)) + _e573))))) - ((0.012f + (0.016f * _e589)) * clamp((1f - ((_e586 * _e586) * 22f)), 0f, 1f))) + (max((abs(_e586) - 0.22f), 0f) * 0.3f));
param_27 = 0.006f;
let _e603 = (*px_3);
param_28 = _e603;
let _e604 = wlC[1i];
param_29 = _e604;
let _e605 = wlC[6i];
param_30 = _e605;
wlLay_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
let _e606 = param_25;
local_1 = _e606;
continue;
} else {
break;
}
continuing {
let _e809 = local_1;
phi_6553_ = _e809;
phi_6550_ = (_e561 + 1i);
}
}
let _e813 = local_2;
phi_6552_ = _e813;
phi_6551_ = 0i;
loop {
let _e609 = phi_6552_;
let _e611 = phi_6551_;
local = _e609;
if (_e611 < 5i) {
let _e613 = f32(_e611);
let _e619 = given.uBands[(_e611 * 3i)];
let _e623 = (*q_2)[0u];
let _e629 = (*z_1);
let _e637 = (*q_2)[0u];
let _e640 = (*z_1);
let _e646 = (*q_2)[1u];
let _e647 = ((((0.1f - (0.125f * _e613)) + ((0.05f + (0.03f * _e619)) * sin((((_e623 * (6.5f - (0.7f * _e613))) + (_e613 * 2.3f)) + (_e629 * (0.5f + (0.1f * _e613))))))) + (0.03f * sin((((_e637 * 13f) + _e613) - (_e640 * 0.7f))))) - _e646);
let _e649 = (_e647 * -0.85f);
let _e651 = table_0[_e611];
let _e653 = wlC[_e651];
phi_6557_ = _e653;
if ((_e611 == 1i) || (_e611 == 3i)) {
let _e657 = wlC[6i];
let _e664 = (*px_3);
param_31 = _e664;
param_32 = ((abs((fract((_e647 * 22f)) - 0.5f)) - 0.16f) * 0.045454547f);
let _e665 = wlIn_f((&param_31), (&param_32));
phi_6557_ = mix(_e653, _e657, vec3((0.75f * _e665)));
}
let _e670 = phi_6557_;
phi_6566_ = _e670;
if (_e611 == 2i) {
let _e672 = (*q_2)[0u];
param_33 = vec2<f32>(clamp((_e672 + 0.5f), 0f, 1f), clamp((_e647 * 5f), 0f, 1f));
let _e678 = piece_f((&param_33));
m_1 = _e678;
let _e681 = m_1[3u];
let _e685 = m_1[3u];
phi_6566_ = mix(_e670, (_e678.xyz / vec3(max(_e681, 0.01f))), vec3((clamp((_e685 * 2f), 0f, 1f) * 0.9f)));
}
let _e692 = phi_6566_;
phi_6563_ = _e609;
if ((_e611 > 0i) && (_e611 < 4i)) {
let _e697 = (15f - (2f * _e613));
let _e698 = (*q_2)[0u];
let _e700 = floor((_e698 * _e697));
param_34 = (_e700 + (_e613 * 31f));
let _e703 = hash11_f((&param_34));
let _e704 = (*q_2)[0u];
let _e710 = given.uTexture;
let _e714 = (-(_e647) / (0.05f + ((0.045f * _e710) * _e703)));
let _e731 = wlC[3i];
let _e732 = (*px_3);
param_35 = _e732;
param_36 = max((abs(((((_e704 * _e697) - _e700) - 0.5f) / _e697)) - (((0.016f * sqrt(clamp(_e714, 0f, 1f))) * sqrt(clamp((1f - _e714), 0f, 1f))) * 2.2f)), ((abs((_e714 - 0.5f)) * 0.06f) - 0.03f));
let _e733 = wlIn_f((&param_35), (&param_36));
let _e737 = (*px_3);
param_37 = _e737;
param_38 = (_e649 - 0.1f);
let _e738 = wlIn_f((&param_37), (&param_38));
phi_6563_ = mix(_e609, _e731, vec3(((_e733 * step(0.45f, _e703)) * _e738)));
}
let _e743 = phi_6563_;
param_39 = _e743;
param_40 = _e649;
param_41 = 0.012f;
let _e744 = (*px_3);
param_42 = _e744;
let _e745 = wlC[6i];
param_43 = _e745;
param_44 = _e692;
wlLay_f((&param_39), (&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
let _e746 = param_39;
local_3 = _e746;
continue;
} else {
break;
}
continuing {
let _e815 = local_3;
phi_6552_ = _e815;
phi_6551_ = (_e611 + 1i);
}
}
let _e748 = (*q_2)[1u];
let _e750 = clamp((0.12f - _e748), 0f, 1f);
let _e752 = (*q_2)[0u];
let _e754 = (*q_2)[1u];
let _e756 = (*z_1);
let _e768 = given.uPhrase;
let _e773 = (*q_2)[1u];
let _e777 = wlC[4i];
let _e780 = given.uKind[3i];
let _e783 = local;
param_45 = _e783;
param_46 = max((abs(((_e752 - 0.17f) - ((0.13f * sin(((_e754 * 9f) + (_e756 * 0.4f)))) * (0.3f + _e750)))) - ((0.012f + (0.05f * _e750)) * (0.7f + (0.7f * _e768)))), (_e773 - 0.02f));
param_47 = 0.012f;
let _e784 = (*px_3);
param_48 = _e784;
let _e785 = wlC[6i];
param_49 = _e785;
param_50 = mix(_e777, _e780, vec3<f32>(0.6f, 0.6f, 0.6f));
wlLay_f((&param_45), (&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
let _e786 = param_45;
let _e787 = (*hit);
let _e789 = (*px_3);
param_51 = _e789;
param_52 = (_e528 - 0.1f);
let _e790 = wlIn_f((&param_51), (&param_52));
let _e793 = (*q_2);
let _e795 = (*z_1);
param_53 = ((_e793 * 30f) + vec2((_e795 * 0.4f)));
let _e799 = noise_f((&param_53));
let _e802 = (_e786 * (0.955f + (0.08f * _e799)));
return vec4<f32>(_e802.x, _e802.y, _e802.z, ((_e535 * exp((_e536 * -11f))) + (_e787 * _e790)));
}
fn wlClay_f(q_3: ptr<function, vec2<f32>>, z_2: ptr<function, f32>, px_4: ptr<function, f32>, hit_1: ptr<function, f32>) -> vec4<f32> {
var param_54: f32;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var q0_: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var p_3: vec2<f32>;
var t: vec2<f32>;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: f32;
var m_2: vec4<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: vec3<f32>;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var m4_: vec4<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var phi_6572_: vec3<f32>;
var phi_6571_: i32;
var phi_6603_: vec3<f32>;
var phi_6604_: vec3<f32>;
var phi_6606_: vec3<f32>;
var local_4: vec3<f32>;
var phi_6576_: vec3<f32>;
var phi_6573_: i32;
var phi_6597_: vec3<f32>;
var phi_6575_: vec3<f32>;
var phi_6574_: i32;
var local_5: vec3<f32>;
var phi_6580_: vec3<f32>;
var phi_6578_: f32;
var phi_6577_: i32;
var phi_6588_: f32;
var phi_6592_: vec3<f32>;
var phi_6594_: vec3<f32>;
var phi_6608_: f32;
var local_6: f32;
var phi_6581_: f32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
let _e550 = (*q_3);
let _e551 = length(_e550);
param_54 = (_e551 * 1.5f);
let _e553 = band_f((&param_54));
let _e557 = (*q_3)[1u];
let _e559 = (*q_3)[0u];
let _e563 = (*z_2);
let _e572 = (*q_3);
(*q_3) = (_e572 * (1f - (((0.1f * (_e553 - 0.25f)) * (0.35f + (0.65f * cos(((5f * atan2(_e557, (_e559 + 0.00001f))) + _e563))))) * smoothstep(0f, 0.1f, _e551))));
let _e574 = (*q_3);
let _e577 = (*z_2);
let _e579 = (*z_2);
let _e586 = (*q_3);
let _e589 = (*z_2);
let _e591 = (*z_2);
let _e598 = (*q_3);
param_55 = ((_e598 * 46f) + vec2<f32>(3f, 3f));
let _e601 = noise_f((&param_55));
let _e605 = (*q_3);
(*q_3) = (_e605 + (((sin(((_e574.yx * 5f) + vec2<f32>((_e577 * 0.9f), (1.7f - (_e579 * 0.7f))))) * 0.036f) + (sin(((_e586.yx * 11f) + vec2<f32>((2f - _e589), (_e591 * 1.3f)))) * 0.016f)) + vec2((0.0035f * _e601))));
let _e609 = given.uOwn[6i];
if (_e609 > 0.99f) {
let _e611 = (*px_4);
let _e614 = (*q_3);
param_56 = _e614;
let _e615 = (*z_2);
param_57 = _e615;
param_58 = ((_e611 * 1.2f) + 0.0012f);
let _e616 = (*hit_1);
param_59 = _e616;
let _e617 = wlLand_f((&param_56), (&param_57), (&param_58), (&param_59));
return _e617;
}
let _e618 = (_e609 < 0f);
if _e618 {
let _e619 = (*q_3);
let _e621 = (*q_3)[1u];
let _e622 = (*q_3)[0u];
let _e625 = (*z_2);
let _e629 = (atan2(_e621, (_e622 + 0.00001f)) + (0.12f * sin((_e625 * 0.5f))));
let _e636 = (abs(((_e629 - (floor((_e629 / 0.7853982f)) * 0.7853982f)) - 0.3926991f)) + 2.42f);
let _e637 = (*q_3);
(*q_3) = mix(_e637, (vec2<f32>(cos(_e636), sin(_e636)) * length(_e619)), vec2(min((-1.6f * _e609), 1f)));
}
let _e646 = (*q_3);
q0_ = _e646;
let _e647 = (*px_4);
let _e650 = given.uOwn[2i];
let _e654 = (1f + (_e650 * select(0.95f, 0.42f, (_e650 < 0f))));
let _e657 = given.uOwn[1i];
let _e659 = clamp(-(_e657), 0f, 1f);
let _e660 = clamp(_e657, 0f, 1f);
let _e661 = (*q_3);
(*q_3) = ((_e661 * _e654) + (vec2<f32>(0.1f, -0.06f) * _e650));
if (_e650 > 0f) {
let _e666 = (*q_3);
let _e667 = (_e666 + vec2<f32>(0.5f, 0.5f));
(*q_3) = (vec2<f32>(0.5f, 0.5f) - abs(((_e667 - (floor((_e667 / vec2<f32>(2f, 2f))) * vec2<f32>(2f, 2f))) - vec2<f32>(1f, 1f))));
}
let _e675 = (*px_4);
(*px_4) = (((_e675 * _e654) * 1.2f) + 0.0012f);
let _e680 = wlC[1i];
let _e682 = wlC[0i];
let _e684 = wlC[0i];
let _e685 = (*q_3)[1u];
let _e687 = (*q_3)[0u];
let _e689 = (*z_2);
let _e695 = (*q_3)[0u];
let _e698 = (*px_4);
param_60 = _e698;
param_61 = (((_e685 - 0.12f) - (0.16f * sin(((_e687 * 3.4f) + (_e689 * 0.5f))))) - (0.35f * _e695));
let _e699 = wlIn_f((&param_60), (&param_61));
let _e703 = wlC[2i];
let _e704 = wlC[0i];
let _e706 = (*q_3)[1u];
let _e708 = (*q_3)[0u];
let _e710 = (*z_2);
let _e717 = (*q_3)[0u];
let _e720 = (*px_4);
param_62 = _e720;
param_63 = (((_e706 + 0.2f) + (0.1f * sin((((_e708 * 4.6f) - (_e710 * 0.6f)) + 1f)))) - (0.22f * _e717));
let _e721 = wlIn_f((&param_62), (&param_63));
let _e724 = (*q_3);
let _e726 = (*z_2);
let _e729 = (*z_2);
p_3 = ((_e724 - vec2<f32>(0.36f, -0.4f)) - (vec2<f32>(sin((_e726 * 0.7f)), cos((_e729 * 0.9f))) * 0.05f));
phi_6572_ = mix(mix(mix(_e680, _e682, vec3<f32>(0.25f, 0.25f, 0.25f)), _e684, vec3(_e699)), mix(_e703, _e704, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e721));
phi_6571_ = 0i;
loop {
let _e736 = phi_6572_;
let _e738 = phi_6571_;
local_4 = _e736;
if (_e738 < 3i) {
let _e740 = f32(_e738);
let _e741 = (_e740 - 1f);
let _e742 = (*z_2);
let _e746 = sin(((_e742 * 0.7f) + (_e741 * 2f)));
let _e757 = (((0.46f - (0.07f * abs((_e740 - 1.2f)))) + (0.05f * _e746)) * ((1f - (0.5f * _e659)) + (0.35f * _e660)));
let _e763 = given.uPad;
let _e768 = (((0.072f + (0.03f * _e659)) - (0.02f * _e660)) * ((0.8f + (0.5f * _e763)) + (0.08f * _e746)));
param_64 = ((2.15f + (0.42f * _e741)) + (0.16f * _e746));
let _e773 = rot_f((&param_64));
let _e774 = p_3;
let _e775 = (_e773 * _e774);
t = _e775;
let _e777 = t[0u];
let _e779 = clamp((_e777 / _e757), 0f, 1f);
let _e789 = (length((_e775 - vec2<f32>((_e779 * _e757), (((0.07f * _e746) * _e779) * _e779)))) - mix(0.028f, _e768, (_e779 * _e779)));
let _e790 = (_e738 == 1i);
if _e790 {
let _e792 = wlC[6i];
phi_6603_ = _e792;
} else {
let _e794 = wlC[5i];
phi_6603_ = _e794;
}
let _e796 = phi_6603_;
if _e790 {
let _e798 = wlC[3i];
phi_6604_ = _e798;
} else {
let _e799 = wlC[1i];
phi_6604_ = _e799;
}
let _e801 = phi_6604_;
param_65 = _e736;
param_66 = _e789;
param_67 = 0.014f;
let _e802 = (*px_4);
param_68 = _e802;
param_69 = _e796;
param_70 = _e801;
wlLay_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70));
let _e803 = param_65;
if _e790 {
let _e804 = wlC[2i];
phi_6606_ = _e804;
} else {
let _e806 = wlC[6i];
phi_6606_ = _e806;
}
let _e808 = phi_6606_;
let _e811 = (*px_4);
param_71 = _e811;
param_72 = (_e789 + (0.55f * _e768));
let _e812 = wlIn_f((&param_71), (&param_72));
local_8 = mix(_e803, _e808, vec3(_e812));
continue;
} else {
break;
}
continuing {
let _e1337 = local_8;
phi_6572_ = _e1337;
phi_6571_ = (_e738 + 1i);
}
}
let _e816 = (*z_2);
param_73 = (-0.28f - (0.1f * sin((_e816 * 0.4f))));
let _e821 = rot_f((&param_73));
let _e822 = (*q_3);
p_3 = (_e821 * (_e822 - vec2<f32>(-0.2f, -0.33f)));
let _e826 = given.uPhrase;
let _e831 = ((0.055f + (0.04f * _e826)) * (1f - (0.6f * _e659)));
let _e833 = (19f - (5f * _e660));
let _e835 = p_3[0u];
let _e837 = (*z_2);
let _e839 = ((_e833 * _e835) + (_e837 * 1.1f));
let _e842 = ((_e831 * _e833) * cos(_e839));
let _e844 = p_3[1u];
let _e855 = p_3[0u];
let _e861 = p_3[0u];
let _e867 = local_4;
param_74 = _e867;
param_75 = max(((abs((_e844 - (_e831 * sin(_e839)))) / sqrt((1f + (_e842 * _e842)))) - ((0.018f + (0.018f * _e826)) * (1f - smoothstep(0.1f, 0.34f, abs(_e855))))), (abs((_e861 + 0.05f)) - 0.2f));
param_76 = 0.01f;
let _e868 = (*px_4);
param_77 = _e868;
let _e870 = wlC[6i];
param_78 = _e870;
let _e872 = wlC[3i];
param_79 = _e872;
wlLay_f((&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
let _e873 = param_74;
let _e875 = given.uDrone;
let _e878 = (*z_2);
let _e882 = ((0.84f + (0.34f * _e875)) + (0.13f * sin((_e878 * 0.5f))));
let _e884 = (*z_2);
param_80 = (0.5f + (0.3f * sin((_e884 * 0.35f))));
let _e889 = rot_f((&param_80));
let _e890 = (*q_3);
let _e892 = (*z_2);
let _e896 = (*z_2);
p_3 = ((_e889 * ((_e890 - vec2<f32>(-0.17f, 0.13f)) - (vec2<f32>(sin(((_e892 * 0.6f) + 1f)), cos((_e896 * 0.5f))) * 0.06f))) * vec2<f32>((1f - (0.3f * _e660)), (1.12f + (1.5f * _e660))));
let _e910 = (*z_2);
let _e913 = (*z_2);
let _e918 = p_3[1u];
let _e919 = p_3[0u];
let _e923 = (*z_2);
phi_6576_ = _e873;
phi_6573_ = 0i;
loop {
let _e926 = phi_6576_;
let _e928 = phi_6573_;
local_10 = _e926;
if (_e928 < 5i) {
let _e930 = f32(_e928);
let _e931 = (0.2f * _e930);
let _e932 = p_3;
let _e939 = given.uBands[(_e928 * 3i)];
let _e955 = (length((_e932 - ((vec2<f32>(cos((_e910 * 0.7f)), sin((_e913 * 0.9f))) * (_e882 * 0.044999998f)) * _e931))) - (((0.225f * _e882) * (1f - (_e931 * (0.95f - (0.12f * _e939))))) * (1f + (((0.035f * (1f - _e659)) * (1f - _e931)) * sin((((7f * atan2(_e918, (_e919 + 0.00001f))) + _e923) + (_e930 * 2f)))))));
phi_6597_ = _e926;
if (_e928 == 0i) {
let _e957 = wlC[1i];
let _e959 = (*px_4);
param_81 = _e959;
param_82 = (_e955 - 0.013f);
let _e960 = wlIn_f((&param_81), (&param_82));
phi_6597_ = mix(_e926, _e957, vec3(_e960));
}
let _e964 = phi_6597_;
let _e966 = table_1[_e928];
let _e968 = wlC[_e966];
let _e969 = (*px_4);
param_83 = _e969;
param_84 = _e955;
let _e970 = wlIn_f((&param_83), (&param_84));
local_9 = mix(_e964, _e968, vec3(_e970));
continue;
} else {
break;
}
continuing {
let _e1345 = local_9;
phi_6576_ = _e1345;
phi_6573_ = (_e928 + 1i);
}
}
let _e1350 = local_10;
phi_6575_ = _e1350;
phi_6574_ = 0i;
loop {
let _e975 = phi_6575_;
let _e977 = phi_6574_;
local_5 = _e975;
if (_e977 < 3i) {
let _e979 = (*z_2);
let _e984 = sin(((_e979 * 0.6f) + (f32(_e977) * 2f)));
let _e987 = table_2[_e977][2u];
let _e992 = (_e987 * ((1f - (0.25f * _e659)) + (0.35f * _e660)));
let _e995 = table_2[_e977][3u];
param_85 = (_e995 - (0.3f * _e984));
let _e998 = rot_f((&param_85));
let _e999 = (*q_3);
let _e1001 = table_2[_e977];
p_3 = (_e998 * ((_e999 - _e1001.xy) - (vec2<f32>(_e984, -(_e984)) * 0.035f)));
let _e1009 = p_3[0u];
let _e1010 = (_e1009 / _e992);
let _e1011 = clamp(_e1010, 0f, 1f);
let _e1012 = p_3[1u];
let _e1015 = (1f - _e1011);
let _e1020 = abs((_e1012 - (((((0.16f * _e992) * _e1011) * _e1015) * 4f) * _e984)));
let _e1021 = (_e1011 * _e1015);
let _e1035 = given.uTexture;
let _e1045 = max(((_e1020 - (((mix((_e1021 * (4.8f - (2.4f * _e1011))), (2f * sqrt(_e1021)), _e659) * _e992) * ((0.22f + (0.36f * _e659)) - (0.09f * _e660))) * (0.78f + (0.55f * _e1035)))) * 0.82f), ((abs((_e1010 - 0.5f)) - 0.5f) * _e992));
let _e1048 = table_3[_e977][0u];
let _e1051 = table_3[_e977][1u];
param_86 = _e975;
param_87 = _e1045;
param_88 = 0.011f;
let _e1052 = (*px_4);
param_89 = _e1052;
let _e1054 = wlC[_e1048];
param_90 = _e1054;
let _e1056 = wlC[_e1051];
param_91 = _e1056;
wlLay_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
let _e1057 = param_86;
let _e1076 = wlC[6i];
let _e1079 = given.uKind[3i];
let _e1081 = given.uKeys;
let _e1087 = (*px_4);
param_92 = _e1087;
param_93 = max(min((_e1020 - (0.0055f * (1.2f - _e1011))), max((((abs((fract(((_e1010 - ((_e1020 / _e992) * 0.9f)) * 7f)) - 0.5f)) * 0.14285715f) * _e992) - 0.0035f), ((0.02f * _e992) - (_e992 * _e1011)))), (_e1045 + 0.012f));
let _e1088 = wlIn_f((&param_92), (&param_93));
local_11 = mix(_e1057, mix(_e1076, _e1079, vec3((0.5f * _e1081))), vec3((_e1088 * 0.9f)));
continue;
} else {
break;
}
continuing {
let _e1352 = local_11;
phi_6575_ = _e1352;
phi_6574_ = (_e977 + 1i);
}
}
let _e1093 = (*q_3);
let _e1095 = (*z_2);
let _e1098 = (*z_2);
let _e1103 = ((_e1093 - vec2<f32>(0.02f, -0.14f)) - (vec2<f32>(cos((_e1095 * 0.5f)), sin((_e1098 * 0.7f))) * 0.05f));
p_3 = _e1103;
let _e1105 = given.uLevel;
let _e1107 = (0.138f + (0.02f * _e1105));
let _e1108 = length(_e1103);
let _e1109 = (_e1107 * 0.3846154f);
let _e1110 = p_3[1u];
let _e1111 = p_3[0u];
let _e1115 = given.uLoop;
let _e1120 = (*z_2);
let _e1124 = fract((((atan2(_e1110, (_e1111 + 0.00001f)) + (0.7f * sin((6.2831855f * _e1115)))) + (_e1120 * 0.5f)) * 0.15915494f));
let _e1126 = ((_e1108 / _e1109) - _e1124);
let _e1127 = floor(_e1126);
let _e1128 = (_e1126 - _e1127);
param_94 = vec2<f32>(clamp((((_e1127 + _e1124) + 0.3f) * 0.34482756f), 0f, 1f), (0.08f + (0.84f * _e1128)));
let _e1136 = piece_f((&param_94));
m_2 = _e1136;
let _e1137 = wlC[3i];
let _e1138 = wlC[2i];
let _e1141 = m_2[3u];
let _e1145 = m_2[3u];
let _e1155 = (*px_4);
param_95 = _e1155;
param_96 = ((abs((_e1128 - 0.5f)) - 0.33f) * _e1109);
let _e1156 = wlIn_f((&param_95), (&param_96));
let _e1159 = (_e1108 - _e1107);
let _e1161 = local_5;
param_97 = _e1161;
param_98 = _e1159;
param_99 = 0.014f;
let _e1162 = (*px_4);
param_100 = _e1162;
let _e1163 = wlC[3i];
param_101 = _e1163;
let _e1164 = wlC[6i];
param_102 = _e1164;
wlLay_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
let _e1165 = param_97;
let _e1167 = (*px_4);
param_103 = _e1167;
param_104 = (_e1159 + 0.008f);
let _e1168 = wlIn_f((&param_103), (&param_104));
phi_6580_ = mix(_e1165, mix(_e1137, mix(_e1138, (_e1136.xyz / vec3(max(_e1141, 0.01f))), vec3((clamp((_e1145 * 2f), 0f, 1f) * 0.9f))), vec3(_e1156)), vec3(_e1168));
phi_6578_ = 0f;
phi_6577_ = 0i;
loop {
let _e1172 = phi_6580_;
let _e1174 = phi_6578_;
let _e1176 = phi_6577_;
local_6 = _e1174;
local_14 = _e1174;
local_7 = _e1172;
if (_e1176 < 4i) {
let _e1178 = f32(_e1176);
param_105 = (0.7f + (_e1178 * 1.3f));
let _e1181 = rot_f((&param_105));
let _e1182 = (*q_3);
let _e1184 = table_4[_e1176];
let _e1186 = (*z_2);
p_3 = (_e1181 * ((_e1182 - _e1184) - (vec2<f32>(sin(((_e1186 * 0.7f) + _e1178)), 0f) * 0.02f)));
let _e1194 = (_e1176 == 0i);
if _e1194 {
let _e1195 = (*hit_1);
let _e1197 = (*hit_1);
phi_6588_ = ((4f * _e1195) * (1f - _e1197));
} else {
phi_6588_ = 0f;
}
let _e1201 = phi_6588_;
let _e1205 = (select(0.047f, 0.078f, _e1194) * (1f + (0.3f * _e1201)));
let _e1210 = (_e1205 * ((0.45f + (0.5f * _e1201)) + (0.4f * _e659)));
let _e1211 = p_3[0u];
let _e1212 = p_3[1u];
let _e1218 = p_3[0u];
let _e1221 = ((length(vec2<f32>(_e1211, ((_e1212 * _e1210) / _e1205))) - _e1210) + (0.18f * abs(_e1218)));
let _e1222 = p_3[0u];
let _e1227 = p_3[1u];
let _e1228 = p_3[1u];
let _e1238 = (*px_4);
param_106 = _e1238;
param_107 = max((abs(_e1222) - ((_e1210 * (0.12f + (0.42f * _e1201))) * (1f - clamp(((_e1227 * _e1228) / (_e1205 * _e1205)), 0f, 1f)))), (_e1221 + 0.006f));
let _e1239 = wlIn_f((&param_106), (&param_107));
if _e1194 {
let _e1241 = wlC[5i];
phi_6592_ = _e1241;
} else {
let _e1242 = wlC[3i];
phi_6592_ = _e1242;
}
let _e1244 = phi_6592_;
param_108 = _e1172;
param_109 = _e1221;
param_110 = 0.011f;
let _e1245 = (*px_4);
param_111 = _e1245;
let _e1246 = wlC[6i];
param_112 = _e1246;
param_113 = _e1244;
wlLay_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
let _e1247 = param_108;
if _e1194 {
let _e1248 = wlC[6i];
phi_6594_ = _e1248;
} else {
let _e1249 = wlC[2i];
phi_6594_ = _e1249;
}
let _e1251 = phi_6594_;
local_12 = mix(_e1247, _e1251, vec3(_e1239));
phi_6608_ = _e1174;
if _e1194 {
let _e1254 = (*hit_1);
let _e1255 = (*px_4);
param_114 = _e1255;
param_115 = _e1221;
let _e1256 = wlIn_f((&param_114), (&param_115));
let _e1259 = max(_e1221, 0f);
phi_6608_ = (_e1254 * ((_e1239 + (0.5f * _e1256)) + (0.75f * exp((_e1259 * -9f)))));
}
let _e1267 = phi_6608_;
local_13 = _e1267;
continue;
} else {
break;
}
continuing {
let _e1357 = local_12;
phi_6580_ = _e1357;
let _e1360 = local_13;
phi_6578_ = _e1360;
phi_6577_ = (_e1176 + 1i);
}
}
let _e1369 = local_14;
phi_6581_ = _e1369;
if _e618 {
let _e1269 = (*hit_1);
let _e1278 = local_6;
phi_6581_ = (_e1278 + (((0.8f * _e1269) * exp((-6f * _e551))) * clamp((-2f * _e609), 0f, 1f)));
}
let _e1281 = phi_6581_;
let _e1282 = (*q_3);
let _e1284 = (*z_2);
param_116 = ((_e1282 * 30f) + vec2((_e1284 * 0.4f)));
let _e1288 = noise_f((&param_116));
let _e1292 = local_7;
let _e1293 = (_e1292 * (0.955f + (0.08f * _e1288)));
m4_ = vec4<f32>(_e1293.x, _e1293.y, _e1293.z, _e1281);
if (_e609 > 0f) {
let _e1300 = q0_[1u];
let _e1305 = q0_[0u];
let _e1308 = (*z_2);
let _e1313 = (((_e1300 + 0.75f) - (1.6f * _e609)) + (0.05f * sin((((_e1305 * 7f) + 1f) + (_e1308 * 0.4f)))));
let _e1315 = ((_e647 * 1.2f) + 0.0012f);
let _e1316 = m4_;
let _e1317 = wlC[6i];
let _e1319 = m4_[3u];
param_117 = _e1315;
param_118 = (_e1313 - 0.014f);
let _e1325 = wlIn_f((&param_117), (&param_118));
let _e1327 = mix(_e1316, vec4<f32>(_e1317.x, _e1317.y, _e1317.z, _e1319), vec4(_e1325));
m4_ = _e1327;
param_119 = _e646;
let _e1328 = (*z_2);
param_120 = _e1328;
param_121 = _e1315;
let _e1329 = (*hit_1);
param_122 = _e1329;
let _e1330 = wlLand_f((&param_119), (&param_120), (&param_121), (&param_122));
param_123 = _e1315;
param_124 = _e1313;
let _e1331 = wlIn_f((&param_123), (&param_124));
m4_ = mix(_e1327, _e1330, vec4(_e1331));
}
let _e1334 = m4_;
return _e1334;
}
fn wlSect_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var a_2: vec2<f32>;
let _e465 = (*q_4);
let _e467 = wlH;
let _e469 = wlR;
let _e471 = ((abs(_e465) - _e467) + vec2(_e469));
a_2 = _e471;
let _e475 = a_2[0u];
let _e477 = a_2[1u];
let _e481 = wlR;
let _e484 = (*q_4)[0u];
let _e487 = (*q_4)[1u];
let _e490 = (*q_4)[0u];
let _e492 = (*q_4)[0u];
return ((((length(max(_e471, vec2<f32>(0f, 0f))) + min(max(_e475, _e477), 0f)) - _e481) + ((0.03f * _e484) * _e487)) - ((0.02f * _e490) * _e492));
}
fn wlSlab_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, c_8: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>, e1_: ptr<function, vec3<f32>>, e2_: ptr<function, vec3<f32>>, th: ptr<function, f32>, edge: ptr<function, f32>) -> vec4<f32> {
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var phi_6621_: f32;
var phi_6622_: f32;
var phi_6624_: vec4<f32>;
let _e473 = (*rd);
let _e474 = (*n_2);
let _e475 = dot(_e473, _e474);
if (abs(_e475) < 0.001f) {
phi_6621_ = select(0.001f, -0.001f, (_e475 < 0f));
} else {
phi_6621_ = _e475;
}
let _e481 = phi_6621_;
let _e482 = (*c_8);
let _e483 = (*ro);
let _e485 = (*n_2);
if (_e481 < 0f) {
let _e488 = (*th);
phi_6622_ = (0.5f * _e488);
} else {
let _e490 = (*th);
phi_6622_ = (-0.5f * _e490);
}
let _e493 = phi_6622_;
let _e495 = ((dot((_e482 - _e483), _e485) + _e493) / _e481);
let _e496 = (*ro);
let _e497 = (*rd);
let _e500 = (*c_8);
let _e501 = ((_e496 + (_e497 * _e495)) - _e500);
let _e502 = (*rd);
let _e507 = (_e501 - (((_e502 * 2f) * _e493) / vec3(_e481)));
let _e508 = (*e1_);
let _e509 = dot(_e501, _e508);
let _e510 = (*e2_);
let _e511 = dot(_e501, _e510);
param_125 = vec2<f32>(_e509, _e511);
let _e513 = wlSect_f((&param_125));
let _e514 = (*e1_);
let _e516 = (*e2_);
param_126 = vec2<f32>(dot(_e507, _e514), dot(_e507, _e516));
let _e519 = wlSect_f((&param_126));
(*edge) = select(0f, 1f, ((_e513 > 0f) && (_e519 < _e513)));
if (_e495 < 0f) {
phi_6624_ = vec4<f32>(_e509, _e511, 9f, 10000f);
} else {
phi_6624_ = vec4<f32>(_e509, _e511, min(_e513, _e519), _e495);
}
let _e529 = phi_6624_;
return _e529;
}
fn wlNth_f(z_3: ptr<function, f32>) -> f32 {
let _e464 = (*z_3);
let _e471 = (1.3f - sqrt((1.69f - (1.2f * clamp(((_e464 + 0.16f) * 0.21739131f), 0f, 1f)))));
return (_e471 * 31.666666f);
}
fn wlRay_f(ro_1: ptr<function, vec3<f32>>, ta: ptr<function, vec3<f32>>, lens: ptr<function, f32>, p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e467 = (*ta);
let _e468 = (*ro_1);
let _e470 = normalize((_e467 - _e468));
let _e472 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e470));
let _e473 = (*lens);
let _e476 = (*p_4)[0u];
let _e481 = (*p_4)[1u];
return normalize((((_e470 * _e473) + (_e472 * _e476)) + (cross(_e470, _e472) * _e481)));
}
fn wlFan_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_127: f32;
var param_128: f32;
var ro_2: vec3<f32>;
var rd_1: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: vec2<f32>;
var g_1: vec3<f32>;
var param_133: f32;
var param_134: f32;
var c_9: vec2<f32>;
var d_2: vec2<f32>;
var e2_1: vec3<f32>;
var n_3: vec3<f32>;
var sl: vec4<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var ps: array<vec4<f32>, 2>;
var pn: array<vec3<f32>, 2>;
var pm: array<vec4<f32>, 2>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var sl_1: vec4<f32>;
var m_3: vec4<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec4<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: f32;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var R: vec3<f32>;
var wn: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var phi_7001_: f32;
var phi_7012_: f32;
var phi_7009_: f32;
var phi_7007_: f32;
var phi_7005_: i32;
var phi_7002_: i32;
var phi_7003_: f32;
var phi_7047_: f32;
var phi_7044_: i32;
var phi_7048_: f32;
var phi_7046_: f32;
var phi_7045_: f32;
var phi_7043_: i32;
var phi_7032_: f32;
var phi_7019_: i32;
var phi_7024_: vec3<f32>;
var phi_7017_: i32;
var phi_7033_: vec3<f32>;
var phi_7034_: f32;
var phi_7036_: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
let _e526 = given.uOwn[4i];
let _e532 = given.uRes[0u];
let _e535 = given.uRes[1u];
param_127 = 0.15f;
param_128 = ((_e532 / _e535) - 0.6f);
let _e538 = wlIn_f((&param_127), (&param_128));
let _e539 = vec3(clamp(-(_e526), 0f, 1f));
let _e541 = vec3(clamp(_e526, 0f, 1f));
let _e547 = given.uTime;
let _e553 = (mix(mix(vec3<f32>(0.1f, 1.9f, -2.1f), vec3<f32>(-0.75f, 1.15f, -1.15f), _e539), vec3<f32>(0.6f, 5f, -0.4f), _e541) + ((vec3<f32>(0f, 1.5f, -1.6f) * _e538) + vec3<f32>((0.03f * sin((_e547 * 0.06f))), 0f, 0f)));
ro_2 = _e553;
param_129 = _e553;
param_130 = mix(mix(vec3<f32>(0.12f, 0f, 0.86f), vec3<f32>(-0.5f, 0f, 0.05f), _e539), vec3<f32>(0.6f, 0f, 1.5f), _e541);
param_131 = 1.45f;
let _e554 = (*p_5);
param_132 = _e554;
let _e555 = wlRay_f((&param_129), (&param_130), (&param_131), (&param_132));
rd_1 = _e555;
let _e556 = (0.43f / _e535);
let _e558 = given.uSpace;
let _e560 = (0.06f + (0.12f * _e558));
let _e562 = given.uTravel;
let _e565 = rd_1[1u];
if (_e565 < -0.001f) {
let _e568 = ro_2[1u];
let _e570 = rd_1[1u];
phi_7001_ = min((-(_e568) / _e570), 60f);
} else {
phi_7001_ = 60f;
}
let _e574 = phi_7001_;
let _e576 = wlL[0u];
let _e579 = wlL[1u];
wlL = normalize(vec3<f32>((_e576 * 1.25f), (_e579 * 0.62f), 0.22f));
let _e584 = (_e553 + (_e555 * _e574));
g_1 = _e584;
let _e586 = g_1[2u];
let _e590 = given.uOwn[7i];
let _e591 = max(_e590, 0f);
param_133 = ((_e586 - 1.6f) - (_e591 * (0.8f + (0.55f * length((_e584 - _e553))))));
let _e598 = wlNth_f((&param_133));
let _e599 = g_1[2u];
param_134 = (_e599 + 1.1f);
let _e601 = wlNth_f((&param_134));
phi_7012_ = 0f;
phi_7009_ = 1f;
phi_7007_ = 0f;
phi_7005_ = 0i;
phi_7002_ = 0i;
loop {
let _e604 = phi_7012_;
let _e606 = phi_7009_;
let _e608 = phi_7007_;
let _e610 = phi_7005_;
let _e612 = phi_7002_;
local_15 = _e608;
local_16 = _e604;
local_17 = _e604;
phi_7032_ = _e606;
phi_7019_ = _e610;
if (_e612 < 18i) {
let _e616 = (ceil(_e598) + f32(_e612));
if (_e616 > (_e601 + 0.5f)) {
phi_7032_ = _e606;
phi_7019_ = _e610;
break;
}
let _e621 = ((_e616 * 0.05263158f) * (1.3f - (_e616 * 0.015789475f)));
let _e624 = (4.71f * _e621);
c_9 = vec2<f32>(((-0.62f + (3.7f * _e621)) - (0.5f * sin(_e624))), (-0.16f + (4.6f * _e621)));
d_2 = vec2<f32>((3.7f - (2.36f * cos(_e624))), 4.6f);
let _e645 = c_9[0u];
c_9[0u] = (_e645 + (max(-(_e590), 0f) * (((_e616 - (floor((_e616 / 2f)) * 2f)) * 1.3f) - 0.65f)));
let _e647 = c_9[0u];
let _e649 = g_1[0u];
if (abs((_e647 - _e649)) > (1.6f + _e591)) {
phi_7048_ = _e604;
phi_7046_ = _e606;
phi_7045_ = _e608;
phi_7043_ = _e610;
continue;
}
let _e654 = d_2;
let _e663 = d_2[1u];
let _e666 = d_2[0u];
d_2 = normalize((_e654 + (vec2<f32>(-(_e663), _e666) * (0.14f * sin(((_e616 * 2.4f) + (0.3f * sin((_e547 * 0.05f)))))))));
let _e672 = given.uCue;
let _e673 = (1f - _e672);
let _e676 = (((_e673 * 24f) - 2f) - _e616);
let _e683 = (((4f * _e672) * _e673) * exp(((-(_e676) * _e676) * 0.12f)));
let _e684 = d_2[0u];
let _e689 = d_2[1u];
let _e691 = normalize(vec3<f32>(_e684, ((0.085f + (0.3f * _e683)) + (1.5f * _e591)), _e689));
e2_1 = _e691;
let _e692 = d_2[1u];
let _e693 = d_2[0u];
let _e695 = vec3<f32>(_e692, 0f, -(_e693));
let _e696 = cross(_e695, _e691);
n_3 = _e696;
let _e698 = n_3[1u];
let _e701 = (_e696 * sign((_e698 + 0.000001f)));
n_3 = _e701;
let _e702 = c_9[0u];
let _e704 = e2_1[1u];
let _e706 = wlH[1u];
let _e710 = c_9[1u];
param_135 = _e553;
param_136 = _e555;
param_137 = vec3<f32>(_e702, (0.03f + (_e704 * _e706)), _e710);
param_138 = _e701;
param_139 = _e695;
param_140 = _e691;
param_141 = 0.026f;
let _e712 = wlSlab_f((&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141), (&param_142));
let _e713 = param_142;
sl = _e712;
let _e715 = sl[3u];
let _e717 = n_3;
param_143 = ((_e556 * _e715) / max(-(dot(_e555, _e717)), 0.25f));
let _e723 = sl[2u];
param_144 = _e723;
let _e724 = wlIn_f((&param_143), (&param_144));
phi_7047_ = _e606;
phi_7044_ = _e610;
if (_e724 > 0.004f) {
if (_e713 > 0.5f) {
phi_7003_ = 0.15f;
} else {
let _e727 = sl[2u];
phi_7003_ = (0.5f * smoothstep(-0.03f, 0f, _e727));
}
let _e731 = phi_7003_;
let _e733 = (_e724 * (1f - _e731));
ps[_e610] = _e712;
let _e735 = n_3;
pn[_e610] = _e735;
pm[_e610] = vec4<f32>(_e616, _e713, _e608, (_e606 * _e733));
let _e741 = (_e606 * (1f - _e733));
let _e742 = (_e610 + 1i);
if ((_e741 < 0.02f) || (_e742 > 1i)) {
phi_7032_ = _e741;
phi_7019_ = _e742;
break;
}
phi_7047_ = _e741;
phi_7044_ = _e742;
}
let _e747 = phi_7047_;
let _e749 = phi_7044_;
let _e750 = wlL;
let _e754 = wlL;
param_145 = (_e712.xy + (vec2<f32>(dot(_e750.xz, _e695.xz), dot(_e754.xz, _e691.xz)) * (0.07f + (0.2f * _e683))));
let _e764 = wlSect_f((&param_145));
param_146 = 0.04f;
param_147 = (_e764 - 0.01f);
let _e766 = wlIn_f((&param_146), (&param_147));
let _e768 = sl[2u];
let _e769 = max(_e768, 0f);
phi_7048_ = max(_e604, exp((_e769 * -13f)));
phi_7046_ = _e747;
phi_7045_ = max(_e608, _e766);
phi_7043_ = _e749;
continue;
} else {
break;
}
continuing {
let _e775 = phi_7048_;
let _e777 = phi_7046_;
let _e779 = phi_7045_;
let _e781 = phi_7043_;
phi_7012_ = _e775;
phi_7009_ = _e777;
phi_7007_ = _e779;
phi_7005_ = _e781;
phi_7002_ = (_e612 + 1i);
}
}
let _e784 = phi_7032_;
let _e786 = phi_7019_;
phi_7024_ = vec3<f32>(0f, 0f, 0f);
phi_7017_ = 0i;
loop {
let _e788 = phi_7024_;
let _e790 = phi_7017_;
local_18 = _e788;
if (_e790 < _e786) {
let _e793 = ps[_e790];
sl_1 = _e793;
let _e795 = pm[_e790];
m_3 = _e795;
let _e797 = pn[_e790];
let _e798 = wlSkin;
let _e801 = m_3[0u];
let _e803 = sl_1[3u];
let _e808 = ((_e556 * _e803) / max(-(dot(_e555, _e797)), 0.25f));
let _e810 = ((_e562 * 0.085f) + (_e801 * 0.4f));
let _e812 = given.uHits;
let _e815 = (((1f - _e812) * 22f) - _e801);
let _e817 = given.uCue;
let _e820 = (((1f - _e817) * 22f) - _e801);
let _e824 = exp(((-(_e815) * _e815) * 0.06f));
let _e826 = _e793.xy;
param_148 = _e826;
param_149 = _e810;
param_150 = _e808;
param_151 = (_e812 * _e824);
let _e827 = wlClay_f((&param_148), (&param_149), (&param_150), (&param_151));
let _e829 = m_3[1u];
phi_7033_ = (_e798 * 1.2f);
if (_e829 < 0.5f) {
param_152 = _e827;
param_153 = _e826;
param_154 = _e810;
param_155 = _e808;
let _e832 = sl_1[2u];
param_156 = _e832;
let _e833 = wlFace_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
phi_7033_ = _e833;
}
let _e835 = phi_7033_;
let _e836 = sl_1[3u];
param_157 = ((_e553 + (_e555 * _e836)) * 0.5f);
param_158 = _e560;
let _e840 = wlPane_f((&param_157), (&param_158));
let _e842 = m_3[2u];
let _e846 = wlSky;
let _e847 = m_3[2u];
let _e851 = wlSun;
let _e854 = m_3[1u];
if (_e854 > 0.5f) {
phi_7034_ = 0.55f;
} else {
param_159 = _e797;
let _e856 = wlL;
param_160 = _e856;
let _e857 = wlTo_f((&param_159), (&param_160));
phi_7034_ = _e857;
}
let _e859 = phi_7034_;
let _e863 = wlHoney;
let _e866 = sl_1[2u];
let _e870 = given.uMic;
let _e874 = wlSun;
let _e885 = reflect(_e555, _e797);
R = _e885;
let _e888 = R[1u];
wn = (abs((abs(((_e885.xz / vec2(max(_e888, 0.1f))) - vec2<f32>(-0.43f, 1.08f))) - vec2<f32>(0.08f, 0f))) - vec2<f32>(0.065f, 0.17f));
let _e897 = wlSun;
let _e904 = given.uTone;
let _e908 = m_3[1u];
let _e912 = wn[0u];
let _e914 = wn[1u];
param_161 = 0.03f;
param_162 = max(_e912, _e914);
let _e916 = wlIn_f((&param_161), (&param_162));
let _e918 = (((_e835 * ((_e846 * (1f - (0.3f * _e847))) + (((_e851 * 1.9f) * (_e840 * (1f - (0.75f * _e842)))) * _e859))) + ((((_e835 * _e863) * smoothstep(-0.12f, 0f, _e866)) * (0.2f + (0.4f * _e870))) + ((((_e835 * _e874) * _e817) * exp(((-(_e820) * _e820) * 0.1f))) * 0.5f))) + (((((_e897 * 1.4f) * exp((_e801 * -0.9f))) * (0.05f + (0.14f * _e904))) * (1f - _e908)) * _e916));
phi_7036_ = _e918;
if (_e590 > 0f) {
let _e925 = given.uKind[4i];
param_163 = (_e801 * 0.05263158f);
let _e931 = band_f((&param_163));
phi_7036_ = ((_e918 * (1f - (0.4f * _e590))) + ((((_e835 * mix(vec3<f32>(1.5f, 1f, 0.6f), (_e925 * 1.5f), vec3<f32>(0.25f, 0.25f, 0.25f))) * _e590) * (((0.35f + (0.6f * _e931)) + (0.5f * _e817)) + ((0.6f * _e812) * _e824))) * (0.5f + (0.9f * exp((-5f * dot(_e826, _e826)))))));
}
let _e948 = phi_7036_;
let _e950 = m_3[3u];
local_19 = (_e788 + (_e948 * _e950));
continue;
} else {
break;
}
continuing {
let _e1021 = local_19;
phi_7024_ = _e1021;
phi_7017_ = (_e790 + 1i);
}
}
let _e956 = given.uOwn[3i];
param_164 = _e956;
param_165 = vec3<f32>(0.3f, 0.31f, 0.36f);
param_166 = vec3<f32>(0.86f, 0.845f, 0.81f);
param_167 = vec3<f32>(0.8f, 0.84f, 0.88f);
let _e957 = wlThree_f((&param_164), (&param_165), (&param_166), (&param_167));
param_168 = (_e584 * 0.5f);
param_169 = _e560;
let _e959 = wlPane_f((&param_168), (&param_169));
let _e961 = local_15;
let _e965 = wlSky;
let _e967 = local_16;
let _e971 = wlHoney;
let _e974 = local_17;
let _e977 = wlSun;
let _e980 = wlL[1u];
let _e982 = _e584.xz;
param_170 = (_e982 * 90f);
let _e984 = noise_f((&param_170));
param_171 = (_e982 * 1.7f);
let _e988 = noise_f((&param_171));
let _e994 = wlSky;
let _e1002 = local_18;
return (_e1002 + (mix((_e957 * (((_e965 * (1f - (0.4f * _e967))) + ((_e971 * 0.1f) * _e974)) + ((((_e977 * 1.2f) * (_e959 * (1f - (0.8f * _e961)))) * _e980) * ((0.82f + (0.16f * _e984)) + (0.1f * _e988))))), (_e957 * _e994), vec3((smoothstep(6f, 14f, _e574) * 0.6f))) * _e784));
}
fn wlUp_f(b_2: ptr<function, vec2<f32>>) -> f32 {
let _e466 = given.uOwn[7i];
let _e471 = (*b_2)[1u];
let _e474 = wlH[1u];
let _e479 = (*b_2)[0u];
let _e482 = (*b_2)[0u];
let _e486 = wlDip;
return ((((((-2.5f * max(-(_e466), 0f)) + _e471) - (2f * _e474)) - 0.03f) - ((0.3f * (_e479 + 0.2f)) * (_e482 + 0.2f))) + (0.3f * _e486));
}
fn wlAir_f(rd_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_172: vec2<f32>;
var param_173: vec2<f32>;
let _e467 = (*rd_2)[1u];
let _e468 = max(_e467, 0f);
let _e470 = (*rd_2)[0u];
let _e473 = given.uTime;
param_172 = vec2<f32>(((_e470 * 3f) + (_e473 * 0.006f)), (_e468 * 16f));
let _e478 = noise_f((&param_172));
let _e480 = (*rd_2)[0u];
param_173 = vec2<f32>((_e480 * 9f), (_e468 * 40f));
let _e484 = noise_f((&param_173));
let _e487 = wlSky;
let _e489 = wlSun;
let _e495 = wlSky;
let _e498 = wlC[1i];
let _e504 = wlSun;
return (mix(((_e487 * 1.05f) + ((_e489 * 0.3f) * exp((-6f * _e468)))), ((_e495 * 0.75f) + (_e498 * 0.06f)), vec3(smoothstep(0f, 0.5f, _e468))) + (((_e504 * 0.22f) * smoothstep(0.5f, 0.8f, ((_e478 * 0.6f) + (0.4f * _e484)))) * exp((-2.5f * _e468))));
}
fn wlThumb_f(y: ptr<function, f32>, along: ptr<function, f32>, some: ptr<function, i32>) -> vec3<f32> {
var param_174: f32;
var param_175: f32;
var phi_6627_: vec3<f32>;
var phi_6626_: i32;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
let _e468 = (*along);
let _e469 = (_e468 * 2.173913f);
let _e470 = floor(_e469);
phi_6627_ = vec3<f32>(0f, 0f, 0f);
phi_6626_ = -1i;
loop {
let _e472 = phi_6627_;
let _e474 = phi_6626_;
local_20 = _e472;
let _e475 = (*some);
if (_e474 < _e475) {
let _e477 = f32(_e474);
let _e478 = (_e470 + _e477);
let _e482 = (_e478 - (floor((_e478 / 211f)) * 211f));
param_174 = (_e482 + 0.5f);
let _e484 = hash11_f((&param_174));
param_175 = (_e482 + 77.5f);
let _e486 = hash11_f((&param_175));
let _e487 = (*y);
let _e489 = wlH[1u];
let _e501 = (vec2<f32>((_e487 - (_e489 * (0.5f + (1.1f * _e486)))), (((((_e469 - _e470) - _e477) - 0.75f) + (0.5f * _e484)) * 0.46f)) * vec2<f32>(7.692308f, 10f));
let _e508 = ((_e501 * -3.2f) * vec2<f32>(7.692308f, 10f));
local_21 = (_e472 + (vec3<f32>(1f, _e508.x, _e508.y) * (exp((-1.6f * dot(_e501, _e501))) * smoothstep(0.3f, 0.55f, _e486))));
continue;
} else {
break;
}
continuing {
let _e519 = local_21;
phi_6627_ = _e519;
phi_6626_ = (_e474 + 1i);
}
}
let _e516 = local_20;
return _e516;
}
fn wlBoxShade_f(o: ptr<function, vec3<f32>>, h_1: ptr<function, vec3<f32>>) -> f32 {
var a_3: vec3<f32>;
var b_3: vec3<f32>;
var phi_6625_: f32;
let _e467 = (*o);
let _e469 = wlL;
let _e471 = (*h_1);
let _e472 = wlL;
a_3 = ((-(_e467) / _e469) - (_e471 / abs(_e472)));
let _e476 = (*o);
let _e478 = wlL;
let _e480 = (*h_1);
let _e481 = wlL;
b_3 = ((-(_e476) / _e478) + (_e480 / abs(_e481)));
let _e486 = a_3[0u];
let _e488 = a_3[1u];
let _e491 = a_3[2u];
let _e492 = max(max(_e486, _e488), _e491);
let _e494 = b_3[0u];
let _e496 = b_3[1u];
let _e499 = b_3[2u];
let _e500 = min(min(_e494, _e496), _e499);
if (_e500 < 0f) {
phi_6625_ = 1f;
} else {
phi_6625_ = smoothstep(0f, 0.14f, ((_e492 - _e500) / max(0.1f, _e492)));
}
let _e507 = phi_6625_;
return _e507;
}
fn wlBlade_f(b_4: ptr<function, vec2<f32>>, w: ptr<function, f32>) -> f32 {
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
let _e468 = (*w);
let _e470 = (*w);
let _e471 = (*b_4);
param_176 = _e471;
let _e472 = wlUp_f((&param_176));
let _e475 = (*b_4)[0u];
let _e478 = (*w);
param_177 = _e478;
param_178 = (abs(_e475) - 1.2f);
let _e479 = wlIn_f((&param_177), (&param_178));
return (smoothstep(-(_e468), _e470, _e472) * _e479);
}
fn wlCurl_f(q_5: ptr<function, vec3<f32>>) -> f32 {
let _e464 = (*q_5);
let _e468 = (*q_5)[2u];
let _e470 = (*q_5)[1u];
let _e474 = ((atan2(_e468, (_e470 + 0.00001f)) * 0.15915494f) + 0.5f);
let _e476 = (*q_5)[0u];
let _e478 = (0.066f - (0.03f * _e476));
let _e479 = (length(_e464.yz) - 0.03f);
let _e490 = (*q_5)[0u];
return max((abs((_e479 - (_e478 * (clamp(floor((((_e479 / _e478) - _e474) + 0.5f)), 0f, 1f) + _e474)))) - 0.008f), (abs(_e490) - 0.2f));
}
fn wlCutFace_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_179: f32;
var param_180: f32;
var ta_1: vec3<f32>;
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var n_4: vec3<f32>;
var k1_: vec3<f32>;
var k2_: vec3<f32>;
var q_6: vec3<f32>;
var param_185: vec2<f32>;
var rest: vec3<f32>;
var got: vec4<f32>;
var c_10: vec3<f32>;
var sl_2: vec4<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: f32;
var o_1: vec3<f32>;
var r_1: vec3<f32>;
var param_194: f32;
var param_195: vec3<f32>;
var b_5: vec3<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var pos_1: vec3<f32>;
var at: vec3<f32>;
var q_7: vec3<f32>;
var param_198: vec2<f32>;
var param_199: vec3<f32>;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var r2_: vec3<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var th_1: vec3<f32>;
var param_213: f32;
var param_214: f32;
var param_215: i32;
var param_216: vec2<f32>;
var param_217: vec3<f32>;
var param_218: vec4<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec2<f32>;
var param_225: vec4<f32>;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec3<f32>;
var param_233: vec3<f32>;
var ee: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec3<f32>;
var param_238: vec3<f32>;
var u: vec3<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec3<f32>;
var param_242: f32;
var phi_6628_: f32;
var phi_6632_: f32;
var phi_6630_: f32;
var phi_6629_: i32;
var phi_3523_: bool;
var phi_6655_: f32;
var phi_6639_: f32;
var phi_6636_: i32;
var phi_6661_: f32;
var phi_3590_: bool;
var phi_6659_: f32;
var phi_6641_: i32;
var phi_6642_: f32;
var phi_6647_: vec3<f32>;
var phi_6645_: vec3<f32>;
var phi_6966_: f32;
var phi_3753_: bool;
var phi_6887_: f32;
var phi_6718_: f32;
var phi_6692_: i32;
var phi_6680_: i32;
var phi_6674_: f32;
var phi_6672_: f32;
var phi_6671_: i32;
var phi_6885_: f32;
var phi_6678_: i32;
var phi_6675_: f32;
var phi_6916_: f32;
var phi_6704_: f32;
var phi_6703_: f32;
var phi_6706_: f32;
var phi_6777_: f32;
var phi_6749_: f32;
var phi_4169_: bool;
var phi_6759_: f32;
var phi_6734_: bool;
var phi_6754_: f32;
var phi_6733_: bool;
var phi_4195_: bool;
var phi_6766_: f32;
var phi_6761_: vec4<f32>;
var phi_6752_: f32;
var phi_6728_: i32;
var phi_6952_: vec2<f32>;
var phi_6944_: f32;
var phi_6982_: f32;
var phi_6955_: f32;
var phi_6951_: vec2<f32>;
var phi_6957_: f32;
var phi_6958_: f32;
var local_22: bool;
var local_23: vec4<f32>;
var local_24: f32;
var local_25: f32;
var phi_4403_: bool;
var phi_6788_: vec3<f32>;
var phi_6787_: vec3<f32>;
var phi_6806_: vec3<f32>;
var local_26: f32;
var local_27: vec4<f32>;
var local_28: f32;
var local_29: f32;
var phi_6767_: vec3<f32>;
var phi_6770_: f32;
var local_30: f32;
var local_31: bool;
var local_32: f32;
var local_33: f32;
var local_34: vec4<f32>;
var local_35: vec4<f32>;
var phi_6865_: vec3<f32>;
var phi_6809_: vec3<f32>;
var phi_6863_: vec3<f32>;
var phi_6808_: vec3<f32>;
var phi_6836_: vec3<f32>;
var phi_6807_: vec3<f32>;
var phi_6831_: vec3<f32>;
var phi_6805_: vec3<f32>;
var local_36: bool;
var phi_6801_: f32;
var phi_6802_: f32;
var phi_6803_: f32;
var local_37: bool;
var local_38: vec4<f32>;
var local_39: vec4<f32>;
var phi_6829_: vec3<f32>;
var phi_6868_: vec3<f32>;
var phi_6869_: vec3<f32>;
var phi_6873_: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: vec4<f32>;
var local_46: f32;
let _e551 = given.uOwn[4i];
let _e557 = given.uRes[0u];
let _e560 = given.uRes[1u];
param_179 = 0.15f;
param_180 = ((_e557 / _e560) - 0.6f);
let _e563 = wlIn_f((&param_179), (&param_180));
let _e564 = vec3(clamp(-(_e551), 0f, 1f));
let _e566 = vec3(clamp(_e551, 0f, 1f));
ta_1 = mix(mix(vec3<f32>(0.17f, 0.47f, 0f), vec3<f32>(-0.02f, 0.48f, 0f), _e564), vec3<f32>(0.35f, 0.2f, 0.2f), _e566);
let _e571 = given.uTime;
let _e578 = (mix(mix(vec3<f32>(-0.12f, 1.6f, -2.8f), vec3<f32>(-0.75f, 0.86f, -2f), _e564), vec3<f32>(-0.5f, 3.4f, -2.9f), _e566) + ((vec3<f32>(sin((_e571 * 0.07f)), 0f, 0f) * 0.04f) + (vec3<f32>(-0.25f, 0.25f, -1.6f) * _e563)));
ro_3 = _e578;
let _e581 = ta_1[0u];
ta_1[0u] = (_e581 - (0.12f * _e563));
param_181 = _e578;
let _e583 = ta_1;
param_182 = _e583;
param_183 = 1.85f;
let _e584 = (*p_6);
param_184 = _e584;
let _e585 = wlRay_f((&param_181), (&param_182), (&param_183), (&param_184));
let _e586 = ro_3;
ro_3 = (mat3x3<f32>(vec3<f32>(0.79f, 0f, 0.613f), vec3<f32>(0f, 1f, 0f), vec3<f32>(-0.613f, 0f, 0.79f)) * _e586);
let _e588 = (mat3x3<f32>(vec3<f32>(0.79f, 0f, 0.613f), vec3<f32>(0f, 1f, 0f), vec3<f32>(-0.613f, 0f, 0.79f)) * _e585);
let _e589 = wlL;
wlL = (mat3x3<f32>(vec3<f32>(0.79f, 0f, 0.613f), vec3<f32>(0f, 1f, 0f), vec3<f32>(-0.613f, 0f, 0.79f)) * _e589);
let _e595 = (_e588 + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (abs(_e588) < vec3<f32>(0.0001f, 0.0001f, 0.0001f))) * 0.0002f));
rd_3 = _e595;
let _e597 = given.uTravel;
let _e599 = (_e597 * 0.077f);
let _e600 = (0.33f / _e560);
let _e602 = given.uCue;
let _e606 = ((_e602 * _e602) * (3f - (2f * _e602)));
let _e607 = (1f - _e606);
wlDip = ((4f * _e602) * (1f - _e602));
n_4 = vec3<f32>(0f, 1f, 0f);
let _e612 = rd_3[1u];
if (_e612 < -0.001f) {
let _e615 = ro_3[1u];
let _e617 = rd_3[1u];
phi_6628_ = (-(_e615) / _e617);
} else {
phi_6628_ = 10000f;
}
let _e620 = phi_6628_;
let _e623 = given.uOwn[7i];
let _e625 = max(-(_e623), 0f);
let _e628 = ro_3;
let _e633 = (((5.6f + (80f * _e625)) - dot(_e628, vec3<f32>(-0.613f, 0f, 0.79f))) / max(dot(_e595, vec3<f32>(-0.613f, 0f, 0.79f)), 0.001f));
let _e634 = min(_e620, _e633);
let _e636 = select(1i, 0i, (_e620 < _e633));
let _e637 = wlH;
let _e638 = (_e637 + vec2<f32>(0.03f, 0.03f));
let _e643 = wlH[1u];
let _e647 = (-((_e628 - vec3<f32>(0f, _e643, 12f))) / _e595);
let _e650 = (abs((vec3<f32>(1f, 1f, 1f) / _e595)) * vec3<f32>(_e638.x, _e638.y, 12f));
k1_ = (_e647 - _e650);
k2_ = (_e647 + _e650);
let _e654 = k1_[0u];
let _e656 = k1_[1u];
let _e659 = k1_[2u];
let _e660 = max(max(_e654, _e656), _e659);
let _e662 = k2_[0u];
let _e664 = k2_[1u];
let _e667 = k2_[2u];
phi_6632_ = 9f;
phi_6630_ = _e660;
phi_6629_ = 0i;
loop {
let _e670 = phi_6632_;
let _e672 = phi_6630_;
let _e674 = phi_6629_;
phi_6655_ = _e634;
phi_6639_ = _e670;
phi_6636_ = _e636;
if (_e674 < 20i) {
if ((_e672 > min(min(min(_e662, _e664), _e667), _e634)) || (_e660 < 0f)) {
phi_6655_ = _e634;
phi_6639_ = _e670;
phi_6636_ = _e636;
break;
}
let _e680 = ro_3;
let _e682 = (_e680 + (_e595 * _e672));
q_6 = _e682;
let _e684 = wlH[1u];
param_185 = (_e682.xy - vec2<f32>(0f, _e684));
let _e687 = wlSect_f((&param_185));
let _e689 = q_6[2u];
let _e693 = q_6[1u];
let _e698 = (_e687 + (0.006f * sin(((5f * (_e689 + _e599)) + (4f * _e693)))));
let _e700 = min(_e670, (_e698 / _e672));
let _e703 = (_e698 < (0.0004f + (0.0006f * _e672)));
local_40 = _e700;
phi_3523_ = _e703;
if !(_e703) {
phi_3523_ = ((_e674 == 19i) && (_e698 < 0.03f));
}
let _e709 = phi_3523_;
if _e709 {
let _e710 = k1_[2u];
let _e711 = k1_[0u];
let _e712 = k1_[1u];
phi_6655_ = _e672;
phi_6639_ = _e700;
phi_6636_ = select(3i, 2i, ((_e710 > max(_e711, _e712)) && (_e674 == 0i)));
break;
}
local_41 = (_e672 + (0.9f * _e698));
continue;
} else {
break;
}
continuing {
let _e1777 = local_40;
phi_6632_ = _e1777;
let _e1780 = local_41;
phi_6630_ = _e1780;
phi_6629_ = (_e674 + 1i);
}
}
let _e722 = phi_6655_;
let _e724 = phi_6639_;
let _e726 = phi_6636_;
phi_6661_ = 0f;
if (_e726 < 2i) {
phi_6661_ = (1f - smoothstep(0f, (0.66f / _e560), (_e724 - 0.0006f)));
}
let _e733 = phi_6661_;
let _e734 = ro_3;
let _e736 = ro_3[1u];
let _e739 = rd_3[1u];
rest = (_e734 + ((_e595 * (0.1f - _e736)) / vec3(min(_e739, -0.001f))));
let _e744 = (_e602 > 0.004f);
phi_3590_ = _e744;
if !(_e744) {
let _e747 = rest[0u];
let _e750 = rest[2u];
let _e752 = wlH[1u];
phi_3590_ = (max(abs(_e747), abs(((_e750 + 0.42f) + _e752))) < 1.15f);
}
let _e758 = phi_3590_;
got = vec4<f32>(0f, 0f, 0f, 0f);
phi_6659_ = _e733;
phi_6641_ = select(0i, -1i, _e744);
loop {
let _e761 = phi_6659_;
let _e763 = phi_6641_;
phi_6887_ = _e761;
phi_6718_ = 0f;
phi_6692_ = 0i;
phi_6680_ = _e726;
phi_6674_ = _e722;
if (_e763 < select(0i, 4i, _e758)) {
let _e767 = f32(max(_e763, 0i));
let _e768 = (_e763 > 0i);
if _e768 {
phi_6642_ = (0.07f * sin((_e767 * 2.3f)));
} else {
phi_6642_ = 0f;
}
let _e773 = phi_6642_;
let _e779 = wlH[1u];
c_10 = vec3<f32>(0f, ((0.18f - (0.6f * _e625)) - (0.045f * (_e767 + 0.5f))), (-0.42f - _e779));
let _e782 = vec3<f32>(1f, 0f, _e773);
let _e784 = n_4;
if _e768 {
let _e790 = c_10;
let _e792 = (_e790.xz + (sin(vec2<f32>((_e767 * 4f), (_e767 * 7f))) * 0.06f));
c_10[0u] = _e792.x;
c_10[2u] = _e792.y;
}
phi_6647_ = vec3<f32>(_e773, 0f, -1f);
phi_6645_ = _e784;
if (_e763 < 0i) {
let _e798 = (1.5707964f * _e607);
let _e802 = vec3<f32>(0f, cos(_e798), -(sin(_e798)));
let _e803 = cross(_e782, _e802);
let _e814 = wlH[1u];
c_10 = (vec3<f32>(0f, (0.1575f * _e607), ((-0.42f * _e607) + (0.0225f * _e606))) + (_e802 * _e814));
phi_6647_ = _e802;
phi_6645_ = (_e803 * -(sign((dot(_e803, _e595) + 0.000001f))));
}
let _e818 = phi_6647_;
let _e820 = phi_6645_;
let _e821 = ro_3;
param_186 = _e821;
param_187 = _e595;
let _e822 = c_10;
param_188 = _e822;
param_189 = _e820;
param_190 = _e782;
param_191 = _e818;
param_192 = 0.045f;
let _e823 = wlSlab_f((&param_186), (&param_187), (&param_188), (&param_189), (&param_190), (&param_191), (&param_192), (&param_193));
let _e824 = param_193;
sl_2 = _e823;
let _e826 = sl_2[3u];
phi_6966_ = _e761;
if (_e826 < _e722) {
let _e829 = sl_2[3u];
let _e832 = sl_2[2u];
phi_6966_ = max(_e761, (1f - smoothstep(0f, ((0.82500005f / _e560) * _e829), _e832)));
}
let _e837 = phi_6966_;
let _e839 = sl_2[2u];
let _e840 = (_e839 < 0f);
local_42 = _e837;
phi_3753_ = _e840;
if _e840 {
let _e841 = sl_2[3u];
phi_3753_ = (_e841 < _e722);
}
let _e844 = phi_3753_;
if _e844 {
let _e845 = sl_2[3u];
got = _e823;
n_4 = _e820;
phi_6887_ = 0f;
phi_6718_ = _e824;
phi_6692_ = _e763;
phi_6680_ = 4i;
phi_6674_ = _e845;
break;
}
continue;
} else {
break;
}
continuing {
let _e1790 = local_42;
phi_6659_ = _e1790;
phi_6641_ = (_e763 + 1i);
}
}
let _e848 = phi_6887_;
let _e850 = phi_6718_;
let _e852 = phi_6692_;
let _e854 = phi_6680_;
let _e856 = phi_6674_;
let _e858 = wlH[0u];
let _e861 = vec3<f32>((_e858 + 0.34f), (0.15f - _e625), 0.22f);
let _e862 = ro_3;
let _e863 = (_e862 - _e861);
o_1 = _e863;
r_1 = _e595;
let _e864 = dot(_e863, _e595);
let _e865 = -(_e864);
let _e869 = (((_e865 * _e865) - dot(_e863, _e863)) + 0.075f);
let _e872 = (_e865 + sqrt(max(_e869, 0f)));
param_194 = -0.75f;
let _e873 = rot_f((&param_194));
let _e874 = o_1;
let _e876 = (_e873 * _e874.xz);
o_1[0u] = _e876.x;
o_1[2u] = _e876.y;
let _e881 = r_1;
let _e883 = (_e873 * _e881.xz);
r_1[0u] = _e883.x;
r_1[2u] = _e883.y;
phi_6672_ = ((_e864 * -2f) - _e872);
phi_6671_ = 0i;
loop {
let _e891 = phi_6672_;
let _e893 = phi_6671_;
phi_6885_ = _e848;
phi_6678_ = _e854;
phi_6675_ = _e856;
if (_e893 < 26i) {
if (((_e869 < 0f) || (_e891 > _e872)) || (_e891 > _e856)) {
phi_6885_ = _e848;
phi_6678_ = _e854;
phi_6675_ = _e856;
break;
}
let _e900 = o_1;
let _e901 = r_1;
param_195 = (_e900 + (_e901 * _e891));
let _e904 = wlCurl_f((&param_195));
if (_e904 < 0.002f) {
phi_6885_ = 0f;
phi_6678_ = 5i;
phi_6675_ = _e891;
break;
}
local_43 = (_e891 + max((0.7f * _e904), 0.002f));
continue;
} else {
break;
}
continuing {
let _e1804 = local_43;
phi_6672_ = _e1804;
phi_6671_ = (_e893 + 1i);
}
}
let _e911 = phi_6885_;
let _e913 = phi_6678_;
let _e915 = phi_6675_;
let _e917 = ro_3[2u];
let _e920 = rd_3[2u];
let _e921 = ((-0.02f - _e917) / _e920);
let _e922 = ro_3;
let _e924 = (_e922 + (_e595 * _e921));
b_5 = _e924;
phi_6916_ = 0f;
if ((_e921 > 0f) && (_e921 < _e915)) {
param_196 = _e924.xy;
param_197 = ((_e600 * _e921) * 1.5f);
let _e931 = wlBlade_f((&param_196), (&param_197));
phi_6916_ = _e931;
}
let _e933 = phi_6916_;
let _e934 = ro_3;
let _e936 = (_e934 + (_e595 * _e915));
pos_1 = _e936;
let _e937 = wlH[1u];
let _e939 = (_e936 - vec3<f32>(0f, _e937, 0f));
at = _e939;
q_7 = _e939;
let _e940 = wlL;
let _e942 = normalize((_e940 - _e595));
let _e943 = (_e600 * _e915);
let _e945 = given.uSpace;
let _e947 = (0.05f + (0.1f * _e945));
let _e948 = _e939.xy;
param_198 = _e948;
let _e949 = wlSect_f((&param_198));
param_199 = _e936;
param_200 = _e947;
let _e950 = wlPane_f((&param_199), (&param_200));
phi_6703_ = _e950;
if ((_e913 != 2i) && (_e852 >= 0i)) {
let _e955 = pos_1[2u];
let _e958 = wlL[2u];
let _e959 = ((-0.02f - _e955) / _e958);
phi_6704_ = _e950;
if (_e959 > 0f) {
let _e961 = wlL;
param_201 = (_e936 + (_e961 * _e959)).xy;
param_202 = (0.02f + (0.05f * _e959));
let _e967 = wlBlade_f((&param_201), (&param_202));
phi_6704_ = (_e950 * (1f - _e967));
}
let _e971 = phi_6704_;
phi_6703_ = _e971;
}
let _e973 = phi_6703_;
let _e975 = (_e913 > 3i);
phi_6706_ = _e973;
if ((_e913 < 2i) || _e975) {
let _e977 = wlH[1u];
let _e980 = wlH;
param_203 = (_e936 - vec3<f32>(0f, _e977, 12f));
param_204 = vec3<f32>(_e980.x, _e980.y, 12f);
let _e984 = wlBoxShade_f((&param_203), (&param_204));
phi_6706_ = (_e973 * mix(1f, _e984, select(1f, _e607, (_e852 < 0i))));
}
let _e990 = phi_6706_;
let _e992 = pos_1[0u];
let _e994 = wlH[0u];
let _e998 = pos_1[2u];
let _e1002 = length(vec2<f32>(max((abs(_e992) - _e994), 0f), max(-(_e998), 0f)));
let _e1003 = (_e913 == 0i);
phi_6777_ = 1f;
phi_6749_ = _e990;
if _e1003 {
let _e1004 = pos_1[0u];
let _e1005 = pos_1[2u];
let _e1007 = wlH[1u];
let _e1009 = vec2<f32>(_e1004, ((_e1005 + 0.42f) + _e1007));
let _e1010 = _e936.xz;
let _e1011 = _e861.xz;
let _e1013 = (_e873 * (_e1010 - _e1011));
let _e1014 = wlL;
let _e1017 = wlL[1u];
param_205 = _e1009;
let _e1031 = wlSect_f((&param_205));
let _e1032 = max(_e1031, 0f);
let _e1046 = wlL;
let _e1048 = wlL[1u];
param_206 = (_e1009 + ((_e1046.xz / vec2(_e1048)) * 0.1f));
let _e1053 = wlSect_f((&param_206));
phi_6777_ = (((1f - (0.6f * exp((_e1002 * -7f)))) * (1f - (0.5f * exp((_e1032 * -14f))))) * (1f - (0.6f * exp(-(dot((_e1013 * _e1013), vec2<f32>(9f, 46f)))))));
phi_6749_ = (_e990 * (smoothstep(-0.04f, 0.05f, _e1053) * smoothstep(-0.02f, 0.13f, length(max((abs((_e873 * ((_e1010 + ((_e1014.xz / vec2(_e1017)) * 0.15f)) - _e1011))) - vec2<f32>(0.14f, 0.06f)), vec2<f32>(0f, 0f))))));
}
let _e1061 = phi_6777_;
let _e1063 = phi_6749_;
let _e1064 = pos_1[0u];
let _e1066 = pos_1[2u];
let _e1073 = pos_1[2u];
let _e1075 = pos_1[0u];
let _e1084 = reflect(_e595, normalize(vec3<f32>((0.012f * sin((((_e1064 * 9f) + (_e1066 * 4f)) + (_e571 * 0.3f)))), 1f, (0.02f * sin((((_e1073 * 13f) - (_e1075 * 3f)) - (_e571 * 0.4f)))))));
r2_ = _e1084;
let _e1085 = (_e623 < 0f);
phi_6754_ = _e949;
phi_6733_ = false;
if (_e1085 && _e1003) {
let _e1087 = pos_1[2u];
let _e1090 = r2_[2u];
let _e1095 = wlH[1u];
let _e1097 = ((_e936 - ((_e1084 * _e1087) / vec3(max(_e1090, 0.001f)))) - vec3<f32>(0f, _e1095, 0f));
let _e1098 = pos_1[2u];
let _e1099 = (_e1098 < 0f);
phi_4169_ = _e1099;
if _e1099 {
param_207 = _e1097.xy;
let _e1101 = wlSect_f((&param_207));
phi_4169_ = (_e1101 < 0f);
}
let _e1104 = phi_4169_;
phi_6759_ = _e949;
phi_6734_ = false;
if _e1104 {
q_7[0u] = _e1097.x;
q_7[1u] = _e1097.y;
param_208 = _e1097.xy;
let _e1110 = wlSect_f((&param_208));
phi_6759_ = _e1110;
phi_6734_ = true;
}
let _e1112 = phi_6759_;
let _e1114 = phi_6734_;
phi_6754_ = _e1112;
phi_6733_ = _e1114;
}
let _e1116 = phi_6754_;
let _e1118 = phi_6733_;
let _e1119 = (_e913 == 2i);
phi_4195_ = _e1119;
if !(_e1119) {
phi_4195_ = ((_e913 == 4i) && (_e850 < 0.5f));
}
let _e1125 = phi_4195_;
phi_6766_ = (_e597 * 0.085f);
phi_6761_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_6752_ = _e1116;
phi_6728_ = 0i;
loop {
let _e1127 = phi_6766_;
let _e1129 = phi_6761_;
let _e1131 = phi_6752_;
let _e1133 = phi_6728_;
local_23 = _e1129;
local_24 = _e1127;
local_25 = _e1131;
local_26 = _e1131;
local_27 = _e1129;
local_28 = _e1127;
local_29 = _e1131;
local_30 = _e1131;
local_32 = _e1131;
local_33 = _e1131;
local_34 = _e1129;
local_35 = _e1129;
local_38 = _e1129;
local_39 = _e1129;
let _e1134 = (_e913 == 3i);
local_22 = _e1134;
local_31 = _e1134;
local_36 = _e1134;
local_37 = _e1134;
if (_e1133 < select(0i, 1i, ((_e1125 || _e1134) || _e1118))) {
let _e1139 = q_7;
let _e1140 = _e1139.xy;
phi_6952_ = _e1140;
phi_6944_ = _e1127;
if _e1134 {
let _e1142 = pos_1[2u];
phi_6952_ = (_e1140 * 0.86f);
phi_6944_ = (_e1127 + (_e1142 * 1.1f));
}
let _e1146 = phi_6952_;
let _e1148 = phi_6944_;
phi_6982_ = _e1131;
phi_6955_ = _e1148;
phi_6951_ = _e1146;
if (_e913 == 4i) {
let _e1150 = got;
let _e1153 = got[2u];
phi_6982_ = _e1153;
phi_6955_ = (_e1148 - ((0.4f * select(1f, _e607, (_e852 < 0i))) + (0.2f * f32(max(_e852, 0i)))));
phi_6951_ = _e1150.xy;
}
let _e1163 = phi_6982_;
let _e1165 = phi_6955_;
let _e1167 = phi_6951_;
local_44 = _e1165;
local_46 = _e1163;
if _e1134 {
phi_6957_ = (_e943 + 0.02f);
} else {
phi_6957_ = (_e943 * 1.3f);
}
let _e1171 = phi_6957_;
if (_e1119 || (_e852 < 0i)) {
let _e1175 = given.uHits;
phi_6958_ = _e1175;
} else {
phi_6958_ = 0f;
}
let _e1177 = phi_6958_;
param_209 = _e1167;
param_210 = _e1165;
param_211 = _e1171;
param_212 = _e1177;
let _e1178 = wlClay_f((&param_209), (&param_210), (&param_211), (&param_212));
q_7[0u] = _e1167.x;
q_7[1u] = _e1167.y;
local_45 = _e1178;
continue;
} else {
break;
}
continuing {
let _e1823 = local_44;
phi_6766_ = _e1823;
let _e1826 = local_45;
phi_6761_ = _e1826;
let _e1829 = local_46;
phi_6752_ = _e1829;
phi_6728_ = (_e1133 + 1i);
}
}
let _e1184 = pos_1[2u];
let _e1185 = (_e1184 + _e599);
let _e1187 = local_22;
let _e1190 = pos_1[1u];
param_213 = _e1190;
param_214 = _e1185;
param_215 = select(-1i, 2i, _e1187);
let _e1191 = wlThumb_f((&param_213), (&param_214), (&param_215));
th_1 = _e1191;
if _e1003 {
let _e1192 = pos_1[0u];
let _e1194 = pos_1[2u];
param_216 = vec2<f32>((_e1192 * 3f), (_e1194 * 40f));
let _e1197 = noise_f((&param_216));
let _e1200 = (vec3<f32>(0.5f, 0.465f, 0.43f) * (0.9f + (0.14f * _e1197)));
let _e1201 = wlSky;
let _e1203 = wlSun;
let _e1206 = wlL[1u];
let _e1212 = (_e1200 * ((_e1201 * _e1061) + (((_e1203 * _e1063) * _e1206) * (0.4f + (0.6f * _e1061)))));
phi_6806_ = _e1212;
if _e1085 {
let _e1213 = rd_3[1u];
let _e1216 = (1f - clamp(-(_e1213), 0f, 1f));
param_217 = _e1084;
let _e1217 = wlAir_f((&param_217));
if _e1118 {
let _e1220 = local_23;
param_218 = _e1220;
let _e1221 = q_7;
param_219 = _e1221.xy;
let _e1224 = local_24;
param_220 = _e1224;
param_221 = (_e943 * 2f);
let _e1226 = local_25;
param_222 = _e1226;
let _e1227 = wlFace_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222));
let _e1228 = wlSky;
let _e1230 = wlSun;
phi_6787_ = (_e1227 * ((_e1228 * 0.75f) + (_e1230 * 0.4f)));
} else {
let _e1234 = pos_1[0u];
let _e1236 = r2_[0u];
let _e1237 = pos_1[2u];
let _e1240 = r2_[2u];
let _e1247 = wlH[0u];
let _e1249 = (abs((_e1234 + (_e1236 * max(0f, (-(_e1237) / max(_e1240, 0.001f)))))) < (_e1247 + 0.02f));
phi_4403_ = _e1249;
if _e1249 {
let _e1250 = pos_1[2u];
phi_4403_ = (_e1250 > 0f);
}
let _e1253 = phi_4403_;
phi_6788_ = _e1217;
if _e1253 {
phi_6788_ = (_e1217 * 0.5f);
}
let _e1256 = phi_6788_;
phi_6787_ = _e1256;
}
let _e1258 = phi_6787_;
let _e1260 = wlC[4i];
let _e1261 = wlC[4i];
let _e1263 = wlSky;
let _e1265 = wlSun;
phi_6806_ = mix(_e1212, (mix(((_e1260 * _e1261) * ((_e1263 * 0.35f) + (_e1265 * 0.06f))), _e1258, vec3((0.25f + (((0.75f * _e1216) * _e1216) * _e1216)))) * (1f - (0.35f * exp((_e1002 * -9f))))), vec3(min((1.6f * _e625), 1f)));
}
let _e1286 = phi_6806_;
phi_6831_ = _e1200;
phi_6805_ = _e1286;
} else {
if (_e913 == 1i) {
let _e1288 = wlSky;
let _e1289 = pos_1[1u];
let _e1294 = wlSun;
let _e1296 = pos_1[0u];
let _e1298 = pos_1[2u];
param_223 = _e595;
let _e1310 = wlAir_f((&param_223));
phi_6836_ = vec3<f32>();
phi_6807_ = mix((vec3<f32>(0.7f, 0.665f, 0.62f) * ((_e1288 * (0.95f + (0.2f * clamp(_e1289, 0f, 1f)))) + (_e1294 * ((_e1063 * 0.4f) + (0.16f * exp((-0.5f * max((((0.79f * _e1296) + (0.613f * _e1298)) + 2f), 0f)))))))), _e1310, vec3(min((1.6f * _e625), 1f)));
} else {
if (_e1119 || (_e913 == 4i)) {
let _e1318 = q_7[0u];
let _e1321 = q_7[1u];
let _e1324 = q_7[1u];
param_224 = vec2<f32>(((_e1318 * 120f) + (_e1321 * 12f)), (_e1324 * 2f));
let _e1327 = noise_f((&param_224));
let _e1328 = (_e1327 - 0.5f);
if _e1119 {
n_4 = vec3<f32>(0f, 0f, -1f);
}
let _e1329 = n_4;
let _e1331 = q_7[0u];
let _e1333 = local_26;
n_4 = normalize((_e1329 + vec3<f32>(((0.14f * _e1328) + (_e1331 * smoothstep(-0.03f, 0f, _e1333))), 0f, 0f)));
if _e1125 {
let _e1341 = local_27;
param_225 = _e1341;
let _e1342 = q_7;
param_226 = _e1342.xy;
let _e1345 = local_28;
param_227 = _e1345;
param_228 = _e943;
let _e1347 = local_29;
param_229 = _e1347;
let _e1348 = wlFace_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
phi_6767_ = (_e1348 * (1f + (0.07f * _e1328)));
} else {
let _e1352 = wlSkin;
phi_6767_ = _e1352;
}
let _e1354 = phi_6767_;
let _e1355 = wlSky;
let _e1356 = pos_1[1u];
let _e1360 = n_4[1u];
let _e1364 = wlSun;
if _e1125 {
let _e1366 = n_4;
param_230 = _e1366;
let _e1367 = wlL;
param_231 = _e1367;
let _e1368 = wlTo_f((&param_230), (&param_231));
phi_6770_ = (_e1368 * 0.87f);
} else {
phi_6770_ = 0.5f;
}
let _e1371 = phi_6770_;
let _e1374 = wlHoney;
let _e1376 = local_30;
let _e1380 = given.uMic;
let _e1386 = wlSun;
let _e1388 = n_4;
param_232 = _e1388;
param_233 = _e942;
let _e1389 = wlTo_f((&param_232), (&param_233));
let _e1394 = given.uTone;
phi_6863_ = _e1354;
phi_6808_ = ((_e1354 * (((_e1355 * mix((0.75f + (0.35f * _e1356)), 1f, max(_e1360, 0f))) + ((_e1364 * _e1063) * _e1371)) + ((_e1374 * smoothstep(-0.14f, 0f, _e1376)) * (0.2f + (0.32f * _e1380))))) + ((((_e1386 * _e1063) * pow(_e1389, 14f)) * 0.25f) * _e1394));
} else {
let _e1398 = local_31;
if _e1398 {
ee = vec2<f32>(0.006f, 0f);
let _e1400 = at[0u];
let _e1401 = wlH[0u];
let _e1404 = at[1u];
let _e1406 = wlH[1u];
let _e1409 = th_1;
th_1 = (_e1409 * smoothstep(-0.1f, 0.02f, (((_e1400 - _e1401) - _e1404) + _e1406)));
param_234 = (_e948 + vec2<f32>(0.006f, 0f));
let _e1412 = wlSect_f((&param_234));
let _e1414 = local_32;
param_235 = (_e948 + vec2<f32>(0f, 0.006f));
let _e1417 = wlSect_f((&param_235));
let _e1419 = local_33;
let _e1423 = ee[0u];
let _e1426 = th_1;
let _e1430 = pos_1[1u];
let _e1436 = ((_e1426.yz * 0.012f) + vec2((0.03f * cos(((_e1185 * 5f) + (_e1430 * 4f))))));
n_4 = normalize((((vec3<f32>((_e1412 - _e1414), (_e1417 - _e1419), 0f) / vec3(_e1423)) + vec3<f32>(0f, _e1436.x, _e1436.y)) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e1443 = wlSkin;
let _e1445 = pos_1[1u];
param_236 = vec2<f32>((_e1185 * 3f), (_e1445 * 9f));
let _e1448 = noise_f((&param_236));
let _e1451 = (_e1443 * (0.9f + (0.2f * _e1448)));
let _e1453 = local_34;
let _e1456 = _e1453.xyz;
let _e1464 = th_1[0u];
let _e1467 = (mix(_e1451, (((_e1451 * _e1456) * 1.1f) + ((_e1456 * 0.2f) * _e1456)), vec3<f32>(0.45f, 0.45f, 0.45f)) * (1f - (0.1f * _e1464)));
let _e1468 = wlSky;
let _e1470 = n_4[1u];
let _e1473 = pos_1[1u];
let _e1480 = wlSun;
let _e1482 = n_4;
let _e1483 = wlL;
let _e1491 = wlSun;
let _e1494 = given.uMic;
let _e1500 = pos_1[2u];
let _e1505 = wlH[1u];
let _e1507 = pos_1[1u];
let _e1509 = max(((2f * _e1505) - _e1507), 0f);
let _e1517 = wlSun;
param_237 = _e1482;
param_238 = _e942;
let _e1519 = wlTo_f((&param_237), (&param_238));
let _e1524 = pos_1[1u];
phi_6865_ = _e1467;
phi_6809_ = ((((_e1467 * ((_e1468 * ((0.5f + (0.5f * _e1470)) + (0.25f * clamp((1f - (_e1473 * 2f)), 0f, 1f)))) + ((_e1480 * _e1063) * clamp(((dot(_e1482, _e1483) * 0.8f) + 0.2f), 0f, 1f)))) + (((_e1467 * _e1491) * ((0.45f + (0.5f * _e1494)) + (0.5f * _e602))) * ((0.45f * exp((_e1500 * -3.2f))) + (0.3f * exp((_e1509 * -7f)))))) + (((_e1517 * _e1063) * pow(_e1519, 14f)) * 0.12f)) * (1f - (0.45f * exp((-9f * max(_e1524, 0f))))));
} else {
let _e1531 = o_1;
let _e1532 = r_1;
let _e1534 = (_e1531 + (_e1532 * _e915));
u = _e1534;
let _e1535 = _e1534.yz;
let _e1536 = length(_e1535);
let _e1538 = u[0u];
let _e1542 = u[0u];
let _e1547 = (sin(((_e1538 * 44f) + 2f)) + (0.5f * sin(((_e1542 * 23f) + 1f))));
let _e1550 = (_e1535 / vec2(max(_e1536, 0.01f)));
let _e1553 = vec3<f32>(0f, _e1550.x, _e1550.y);
n_4 = _e1553;
let _e1555 = (_e1553.xz * _e873);
n_4[0u] = _e1555.x;
n_4[2u] = _e1555.y;
let _e1560 = n_4;
if (dot(_e1560, _e595) > 0f) {
let _e1563 = n_4;
n_4 = -(_e1563);
}
let _e1565 = wlHoney;
let _e1567 = wlC[1i];
let _e1572 = wlC[4i];
let _e1576 = mix(mix(_e1565, _e1567, vec3(smoothstep(0.5f, 0.6f, _e1547))), _e1572, vec3(smoothstep(1f, 1.1f, -(_e1547))));
let _e1578 = wlSky;
let _e1580 = n_4[1u];
let _e1584 = wlSun;
let _e1586 = n_4;
let _e1587 = wlL;
phi_6865_ = _e1576;
phi_6809_ = (((_e1576 * _e1576) * ((_e1578 * (0.6f + (0.4f * _e1580))) + ((_e1584 * _e1063) * (0.15f + clamp(((dot(_e1586, _e1587) * 0.65f) + 0.35f), 0f, 1f))))) * (0.35f + (0.65f * smoothstep(0.03f, 0.15f, _e1536))));
}
let _e1601 = phi_6865_;
let _e1603 = phi_6809_;
phi_6863_ = _e1601;
phi_6808_ = _e1603;
}
let _e1605 = phi_6863_;
let _e1607 = phi_6808_;
phi_6836_ = _e1605;
phi_6807_ = _e1607;
}
let _e1609 = phi_6836_;
let _e1611 = phi_6807_;
phi_6831_ = _e1609;
phi_6805_ = _e1611;
}
let _e1613 = phi_6831_;
let _e1615 = phi_6805_;
phi_6869_ = _e1615;
if (_e623 > 0f) {
let _e1619 = given.uKind[4i];
let _e1623 = given.uLevel;
if _e1119 {
let _e1629 = q_7;
let _e1630 = _e1629.xy;
phi_6803_ = (0.35f + exp((-5f * dot(_e1630, _e1630))));
} else {
let _e1636 = local_36;
if _e1636 {
let _e1637 = pos_1[2u];
let _e1643 = at[1u];
let _e1645 = at[1u];
phi_6802_ = ((0.8f * exp((-0.9f * max(_e1637, 0f)))) * (0.4f + (0.6f * exp(((-8f * _e1643) * _e1645)))));
} else {
if _e975 {
phi_6801_ = 0.12f;
} else {
let _e1651 = pos_1[0u];
let _e1653 = wlH[0u];
let _e1656 = pos_1[1u];
let _e1659 = pos_1[2u];
phi_6801_ = ((0.2f * exp((-1.6f * length(vec3<f32>(max((abs(_e1651) - _e1653), 0f), max((_e1656 - 1f), 0f), max(-(_e1659), 0f)))))) * select(0.4f, 1f, (_e913 < 1i)));
}
let _e1671 = phi_6801_;
phi_6802_ = _e1671;
}
let _e1673 = phi_6802_;
phi_6803_ = _e1673;
}
let _e1675 = phi_6803_;
if _e1119 {
phi_6868_ = _e1613;
} else {
let _e1680 = local_37;
if _e1680 {
let _e1681 = wlSkin;
let _e1683 = local_38;
phi_6829_ = (_e1681 + (_e1683.xyz * 0.1f));
} else {
let _e1689 = wlSkin;
phi_6829_ = _e1689;
}
let _e1691 = phi_6829_;
phi_6868_ = _e1691;
}
let _e1693 = phi_6868_;
phi_6869_ = ((_e1615 * (1f - (0.5f * _e623))) + (((_e1693 * (mix(vec3<f32>(1.5f, 0.95f, 0.5f), (_e1619 * 1.5f), vec3<f32>(0.25f, 0.25f, 0.25f)) * ((0.45f + (0.6f * _e1623)) + (0.4f * _e602)))) * _e1675) * _e623));
}
let _e1699 = phi_6869_;
let _e1700 = wlSkin;
let _e1701 = wlSky;
let _e1702 = wlSun;
if (_e913 < 1i) {
phi_6873_ = (1f - (0.8f * exp((-9f * _e1002))));
} else {
phi_6873_ = 1f;
}
let _e1712 = phi_6873_;
param_239 = _e924.xy;
let _e1718 = wlUp_f((&param_239));
let _e1720 = b_5[0u];
let _e1723 = b_5[1u];
param_240 = vec2<f32>((_e1720 * 3f), (_e1723 * 190f));
let _e1726 = noise_f((&param_240));
param_241 = _e924;
param_242 = _e947;
let _e1727 = wlPane_f((&param_241), (&param_242));
let _e1728 = wlSky;
let _e1729 = wlSun;
let _e1735 = b_5[0u];
let _e1743 = wlSun;
let _e1747 = wlSky;
let _e1749 = wlSun;
let _e1758 = wlSun;
return mix(mix(_e1699, ((_e1700 * (_e1701 + (_e1702 * 0.35f))) * _e1712), vec3((_e911 * 0.8f))), (mix(((_e1747 * 0.5f) + ((_e1749 * 0.33f) * (0.4f + (0.6f * _e1727)))), ((mix(_e1728, _e1729, vec3<f32>(0.35f, 0.35f, 0.35f)) * (((0.16f + (0.2f * clamp((_e1718 * 0.9f), 0f, 1f))) + (0.1f * sin((_e1735 * 3f)))) + (0.06f * _e1726))) + ((_e1743 * _e1727) * 0.06f)), vec3(smoothstep(0.08f, 0.084f, _e1718))) + (_e1758 * ((0.45f * (1f - smoothstep(0f, 0.008f, abs((_e1718 - 0.004f))))) + ((0.5f * _e602) * exp((-9f * max(_e1718, 0f))))))), vec3(_e933));
}
fn wlSetUp_f() {
var param_243: f32;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: f32;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: f32;
var param_260: vec3<f32>;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var param_263: f32;
var param_264: vec3<f32>;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: f32;
var param_268: vec3<f32>;
var param_269: vec3<f32>;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var dyed: array<vec3<f32>, 7>;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var param_279: f32;
var param_280: vec3<f32>;
var param_281: vec3<f32>;
var param_282: vec3<f32>;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec3<f32>;
var param_286: vec3<f32>;
var lv: array<f32, 4>;
var at_1: array<i32, 4>;
var param_287: f32;
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: f32;
var param_292: vec3<f32>;
var param_293: vec3<f32>;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: vec3<f32>;
var param_298: vec3<f32>;
var phi_560_: bool;
var phi_6546_: i32;
var phi_6547_: i32;
var phi_6548_: vec2<f32>;
var phi_6549_: f32;
let _e524 = given.uOwn[0i];
let _e527 = given.uOwn[5i];
let _e530 = given.uOwn[3i];
param_243 = _e524;
param_244 = vec3<f32>(0.17f, 0.15f, 0.19f);
param_245 = vec3<f32>(0.91f, 0.83f, 0.7f);
param_246 = vec3<f32>(0.78f, 0.87f, 0.85f);
let _e531 = wlThree_f((&param_243), (&param_244), (&param_245), (&param_246));
wlC[0i] = _e531;
param_247 = _e524;
param_248 = vec3<f32>(0.43f, 0.2f, 0.27f);
param_249 = vec3<f32>(0.86f, 0.6f, 0.55f);
param_250 = vec3<f32>(0.42f, 0.66f, 0.72f);
let _e533 = wlThree_f((&param_247), (&param_248), (&param_249), (&param_250));
wlC[1i] = _e533;
param_251 = _e524;
param_252 = vec3<f32>(0.86f, 0.6f, 0.24f);
param_253 = vec3<f32>(0.82f, 0.58f, 0.22f);
param_254 = vec3<f32>(0.93f, 0.8f, 0.42f);
let _e535 = wlThree_f((&param_251), (&param_252), (&param_253), (&param_254));
wlC[2i] = _e535;
param_255 = _e524;
param_256 = vec3<f32>(0.9f, 0.85f, 0.76f);
param_257 = vec3<f32>(0.15f, 0.16f, 0.24f);
param_258 = vec3<f32>(0.11f, 0.22f, 0.38f);
let _e537 = wlThree_f((&param_255), (&param_256), (&param_257), (&param_258));
wlC[3i] = _e537;
param_259 = _e524;
param_260 = vec3<f32>(0.3f, 0.5f, 0.46f);
param_261 = vec3<f32>(0.36f, 0.49f, 0.36f);
param_262 = vec3<f32>(0.2f, 0.5f, 0.5f);
let _e539 = wlThree_f((&param_259), (&param_260), (&param_261), (&param_262));
wlC[4i] = _e539;
param_263 = _e524;
param_264 = vec3<f32>(0.8f, 0.33f, 0.22f);
param_265 = vec3<f32>(0.73f, 0.32f, 0.22f);
param_266 = vec3<f32>(0.93f, 0.5f, 0.42f);
let _e541 = wlThree_f((&param_263), (&param_264), (&param_265), (&param_266));
wlC[5i] = _e541;
param_267 = _e524;
param_268 = vec3<f32>(0.74f, 0.66f, 0.62f);
param_269 = vec3<f32>(0.95f, 0.91f, 0.83f);
param_270 = vec3<f32>(0.97f, 0.96f, 0.92f);
let _e543 = wlThree_f((&param_267), (&param_268), (&param_269), (&param_270));
wlC[6i] = _e543;
param_271 = _e524;
param_272 = vec3<f32>(0.24f, 0.19f, 0.18f);
param_273 = vec3<f32>(0.8f, 0.66f, 0.44f);
param_274 = vec3<f32>(0.74f, 0.83f, 0.76f);
let _e545 = wlThree_f((&param_271), (&param_272), (&param_273), (&param_274));
wlHoney = _e545;
let _e548 = given.uOwn[6i];
let _e549 = (_e548 != 0f);
phi_560_ = _e549;
if !(_e549) {
let _e553 = given.uOwn[7i];
phi_560_ = (_e553 != 0f);
}
let _e556 = phi_560_;
if _e556 {
let _e559 = given.uKind[0i];
let _e563 = given.uKind[2i];
param_275 = _e524;
param_276 = (_e559 * 0.22f);
param_277 = mix(_e563, vec3<f32>(0.93f, 0.9f, 0.84f), vec3<f32>(0.55f, 0.55f, 0.55f));
param_278 = mix(_e563, vec3<f32>(0.93f, 0.9f, 0.84f), vec3<f32>(0.8f, 0.8f, 0.8f));
let _e566 = wlThree_f((&param_275), (&param_276), (&param_277), (&param_278));
let _e569 = given.uKind[1i];
let _e572 = given.uKind[3i];
let _e574 = (_e559 * 0.3f);
param_279 = _e524;
param_280 = mix(_e563, vec3<f32>(0.93f, 0.9f, 0.84f), vec3<f32>(0.75f, 0.75f, 0.75f));
param_281 = _e574;
param_282 = (_e559 * 0.4f);
let _e576 = wlThree_f((&param_279), (&param_280), (&param_281), (&param_282));
let _e580 = given.uKind[4i];
dyed = array<vec3<f32>, 7>(_e566, _e569, _e572, _e576, (_e559 * 0.85f), _e580, mix(_e563, vec3<f32>(0.93f, 0.9f, 0.84f), vec3<f32>(0.86f, 0.86f, 0.86f)));
phi_6546_ = 0i;
loop {
let _e584 = phi_6546_;
if (_e584 < 7i) {
let _e587 = wlC[_e584];
let _e589 = dyed[_e584];
let _e593 = given.uOwn[7i];
wlC[_e584] = mix(_e587, _e589, vec3(clamp((4f * max(abs(_e548), abs(_e593))), 0f, 1f)));
continue;
} else {
break;
}
continuing {
phi_6546_ = (_e584 + 1i);
}
}
let _e601 = wlHoney;
param_283 = _e524;
param_284 = (_e574 + vec3<f32>(0.04f, 0.04f, 0.04f));
param_285 = mix(_e563, vec3<f32>(0.85f, 0.68f, 0.45f), vec3<f32>(0.4f, 0.4f, 0.4f));
param_286 = mix(_e563, vec3<f32>(0.93f, 0.9f, 0.84f), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e605 = wlThree_f((&param_283), (&param_284), (&param_285), (&param_286));
let _e609 = given.uOwn[7i];
wlHoney = mix(_e601, _e605, vec3(clamp((4f * max(abs(_e548), abs(_e609))), 0f, 1f)));
}
let _e616 = wlHoney;
let _e617 = wlHoney;
wlSkin = (_e616 * _e617);
let _e620 = given.uDrone;
let _e622 = given.uPad;
let _e624 = given.uTexture;
let _e626 = given.uPhrase;
lv = array<f32, 4>(_e620, _e622, _e624, _e626);
at_1 = array<i32, 4>(4i, 1i, 2i, 3i);
phi_6547_ = 0i;
loop {
let _e629 = phi_6547_;
if (_e629 < 4i) {
let _e632 = at_1[_e629];
let _e633 = at_1[_e629];
let _e635 = wlC[_e633];
let _e638 = given.uKind[_e629];
let _e643 = given.uEnergy;
let _e647 = lv[_e629];
wlC[_e632] = mix(_e635, (_e638 * select(1f, 0.6f, (_e629 == 3i))), vec3(((0.27f + (0.45f * _e643)) * _e647)));
continue;
} else {
break;
}
continuing {
phi_6547_ = (_e629 + 1i);
}
}
let _e653 = (_e527 < 0f);
if _e653 {
phi_6548_ = vec2((0.5f - (0.02f * _e527)));
} else {
phi_6548_ = mix(vec2<f32>(0.5f, 0.5f), vec2<f32>(0.74f, 0.36f), vec2(_e527));
}
let _e660 = phi_6548_;
wlH = _e660;
if _e653 {
let _e662 = wlH[0u];
phi_6549_ = mix(0.07f, _e662, -(_e527));
} else {
phi_6549_ = 0.07f;
}
let _e666 = phi_6549_;
wlR = _e666;
param_287 = _e530;
param_288 = vec3<f32>(-0.86f, 0.36f, -0.42f);
param_289 = vec3<f32>(-0.72f, 0.58f, -0.42f);
param_290 = vec3<f32>(-0.5f, 0.75f, -0.5f);
let _e667 = wlThree_f((&param_287), (&param_288), (&param_289), (&param_290));
wlL = normalize(_e667);
param_291 = _e530;
param_292 = vec3<f32>(1.9f, 1.05f, 0.46f);
param_293 = vec3<f32>(1.42f, 1.28f, 1.06f);
param_294 = vec3<f32>(1f, 1.06f, 1.12f);
let _e669 = wlThree_f((&param_291), (&param_292), (&param_293), (&param_294));
let _e671 = given.uLevel;
wlSun = (_e669 * (0.92f + (0.16f * _e671)));
param_295 = _e530;
param_296 = vec3<f32>(0.05f, 0.065f, 0.12f);
param_297 = vec3<f32>(0.44f, 0.44f, 0.455f);
param_298 = vec3<f32>(0.62f, 0.68f, 0.76f);
let _e675 = wlThree_f((&param_295), (&param_296), (&param_297), (&param_298));
wlSky = _e675;
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_299: vec2<f32>;
var param_300: vec2<f32>;
var phi_7061_: vec3<f32>;
wlSetUp_f();
let _e467 = given.uVar;
if (_e467 < 0.5f) {
let _e469 = (*p_7);
param_299 = _e469;
let _e470 = wlCutFace_f((&param_299));
phi_7061_ = _e470;
} else {
let _e471 = (*p_7);
param_300 = _e471;
let _e472 = wlFan_f((&param_300));
phi_7061_ = _e472;
}
let _e474 = phi_7061_;
let _e476 = (*p_7);
let _e477 = (*p_7);
let _e481 = (max(_e474, vec3<f32>(0f, 0f, 0f)) * (1f - (0.15f * dot(_e476, _e477))));
return sqrt(((_e481 * 1.02f) / (vec3<f32>(1f, 1f, 1f) + (_e481 * 0.16f))));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_301: f32;
var phi_7062_: f32;
let _e467 = given.uStand[0u];
param_301 = _e467;
let _e468 = rot_f((&param_301));
let _e469 = (*p_8);
(*p_8) = (_e468 * _e469);
let _e473 = given.uBend[0u];
if (_e473 > 1.5f) {
let _e475 = (6.2831855f / _e473);
let _e476 = (*p_8);
let _e477 = length(_e476);
if (_e477 > 0.00001f) {
let _e480 = (*p_8)[1u];
let _e482 = (*p_8)[0u];
phi_7062_ = atan2(_e480, _e482);
} else {
phi_7062_ = 0f;
}
let _e485 = phi_7062_;
let _e492 = abs(((_e485 - (floor((_e485 / _e475)) * _e475)) - (3.1415927f / _e473)));
(*p_8) = (vec2<f32>(cos(_e492), sin(_e492)) * _e477);
}
let _e499 = given.uBend[1u];
let _e501 = (*p_8);
let _e502 = (*p_8);
let _e507 = (*p_8);
(*p_8) = (_e507 * max(0.2f, (1f + ((0.55f * _e499) * dot(_e501, _e502)))));
let _e511 = given.uBend[2u];
let _e514 = (*p_8)[1u];
let _e517 = given.uTime;
let _e521 = (*p_8)[1u];
let _e529 = (*p_8)[0u];
let _e534 = (*p_8)[0u];
let _e543 = (*p_8);
(*p_8) = (_e543 + (vec2<f32>((sin(((_e514 * 9f) + (_e517 * 0.53f))) + (0.6f * sin(((_e521 * 21f) - (_e517 * 0.71f))))), (sin(((_e529 * 8f) - (_e517 * 0.47f))) + (0.6f * sin(((_e534 * 19f) + (_e517 * 0.67f)))))) * (0.02f * _e511)));
let _e545 = (*p_8);
let _e548 = given.uStand[3u];
let _e552 = given.uStand;
return ((_e545 / vec2(_e548)) + _e552.yz);
}
fn main_1() {
var param_302: vec2<f32>;
var param_303: vec2<f32>;
var param_304: vec3<f32>;
var param_305: vec2<f32>;
var param_306: vec3<f32>;
var param_307: f32;
var param_308: vec3<f32>;
var param_309: vec2<f32>;
var phi_6543_: vec2<f32>;
var phi_6544_: vec3<f32>;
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
phi_6543_ = _e495;
if _e498 {
param_302 = _e495;
let _e499 = worldStand_f((&param_302));
phi_6543_ = _e499;
}
let _e501 = phi_6543_;
param_303 = _e501;
let _e502 = render_f((&param_303));
let _e503 = max(_e502, vec3<f32>(0f, 0f, 0f));
phi_6544_ = _e503;
if _e498 {
param_304 = _e503;
param_305 = _e490;
let _e504 = worldColour_f((&param_304), (&param_305));
phi_6544_ = _e504;
}
let _e506 = phi_6544_;
param_306 = _e506;
let _e508 = given.uHue;
param_307 = _e508;
let _e509 = hueShift_f((&param_306), (&param_307));
param_308 = _e509;
let _e510 = grade_f((&param_308));
let _e512 = given.uTime;
param_309 = (_e484 + vec2((fract(_e512) * 91.7f)));
let _e517 = hash21_f((&param_309));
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
