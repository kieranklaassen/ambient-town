const table_0: array<vec2<f32>, 5> = array<vec2<f32>, 5>(vec2<f32>(0.98f, 0.199f), vec2<f32>(0.675f, 0.738f), vec2<f32>(0.111f, 0.994f), vec2<f32>(-0.496f, 0.868f), vec2<f32>(-0.912f, 0.41f));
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
var<private> csMoon: vec2<f32>;
var<private> csWater: vec3<f32>;
var<private> csMoonC: vec3<f32>;
var<private> csSurge: f32;
var<private> csPx: f32;
var<private> csLit: f32;
var<private> csLampC: vec3<f32>;
var<private> csWide: f32;
var<private> csAir: f32;
var<private> csNow: vec4<f32>;
var<private> csMany: f32;
var<private> csAt: vec2<f32>;
var<private> csR: f32;
var<private> csWho: i32;
var<private> csLook: vec2<f32>;
var<private> csDeep: f32;
var<private> csGlow: f32;
var<private> csTurn: mat2x2<f32>;
var<private> csToLamp: vec2<f32>;
var<private> csLamp: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e470 = (*p);
(*p) = fract((_e470 * vec2<f32>(105.354f, 406.228f)));
let _e473 = (*p);
let _e474 = (*p);
let _e477 = (*p);
(*p) = (_e477 + vec2(dot(_e473, (_e474 + vec2<f32>(47.04f, 47.04f)))));
let _e481 = (*p)[0u];
let _e483 = (*p)[1u];
return fract((_e481 * _e483));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e470 = (*c);
let _e478 = (*c)[2u];
let _e482 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e470.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e482)) * _e478);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e472 = (*c_1);
let _e477 = (*c_1);
let _e483 = (*c_1)[2u];
let _e485 = (*c_1)[1u];
let _e488 = mix(vec4<f32>(_e472.z, _e472.y, -1f, 0.6666667f), vec4<f32>(_e477.y, _e477.z, 0f, -0.33333334f), vec4(step(_e483, _e485)));
q = _e488;
let _e491 = (*c_1)[0u];
let _e496 = (*c_1)[0u];
let _e501 = q[0u];
let _e502 = (*c_1)[0u];
r = mix(vec4<f32>(_e488.x, _e488.y, _e488.w, _e491), vec4<f32>(_e496, _e488.y, _e488.z, _e488.x), vec4(step(_e501, _e502)));
let _e507 = r[0u];
let _e509 = r[3u];
let _e511 = r[1u];
let _e513 = (_e507 - min(_e509, _e511));
let _e515 = r[2u];
let _e516 = r[3u];
let _e517 = r[1u];
let _e524 = r[0u];
let _e527 = r[0u];
return vec3<f32>(abs((_e515 + ((_e516 - _e517) / ((6f * _e513) + 0.000001f)))), (_e513 / (_e524 + 0.000001f)), _e527);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6041_: bool;
let _e474 = given.uCalm;
let _e475 = (_e474 <= 0f);
phi_6041_ = _e475;
if _e475 {
let _e477 = given.uPull;
phi_6041_ = (_e477 <= 0f);
}
let _e480 = phi_6041_;
if _e480 {
let _e481 = (*c_2);
return _e481;
}
let _e482 = (*c_2);
param = _e482;
let _e483 = gradeToHsv_f((&param));
h = _e483;
let _e485 = given.uArcMid;
let _e487 = given.uArcWide;
let _e489 = h[0u];
let _e497 = h[1u];
let _e500 = h[2u];
param_1 = vec3<f32>(fract((_e485 + (_e487 * sin((6.2831855f * (_e489 - 0.32f)))))), (_e497 * 0.9f), _e500);
let _e502 = gradeToRgb_f((&param_1));
let _e503 = (*c_2);
let _e505 = given.uPull;
(*c_2) = mix(_e503, _e502, vec3(_e505));
let _e508 = (*c_2);
let _e510 = (*c_2);
(*c_2) = mix(_e510, vec3(dot(_e508, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e474));
let _e514 = min(_e474, 0.5f);
let _e515 = (*c_2);
return ((_e515 * (1f - (0.2f * _e514))) + vec3((0.024f * _e514)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e471 = (*turn);
let _e472 = (_e471 * 6.2831855f);
let _e473 = cos(_e472);
let _e474 = (*c_3);
let _e476 = (*c_3);
let _e481 = (*c_3);
return (((_e474 * _e473) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e476) * sin(_e472))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e481)) * (1f - _e473)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e470 = (*c_4);
return dot(_e470, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6320_: f32;
var phi_6321_: vec3<f32>;
var phi_6322_: f32;
let _e474 = (*c_5);
let _e478 = given.uTouch[0u];
(*c_5) = (min(_e474, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e478)));
let _e482 = (*c_5);
let _e485 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e482, vec3((1f + (select(1.1f, 0.7f, (_e485 < 0f)) * _e485)))), vec3<f32>(0f, 0f, 0f));
let _e493 = (*c_5);
param_2 = _e493;
let _e494 = worldLight_f((&param_2));
let _e497 = given.uTouch[3u];
phi_6320_ = _e494;
if (_e497 > 0f) {
let _e499 = (*c_5);
(*c_5) = max((_e499 + vec3((_e497 * (1f - (2f * min(_e494, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e507 = (*c_5);
param_3 = _e507;
let _e508 = worldLight_f((&param_3));
phi_6320_ = _e508;
}
let _e510 = phi_6320_;
let _e512 = given.uToned;
if (_e512 > 0f) {
let _e514 = clamp(_e510, 0f, 1f);
if (_e514 < 0.5f) {
let _e518 = given.uTones[0i];
let _e521 = given.uTones[1i];
phi_6321_ = mix(_e518, _e521, vec3(smoothstep(0f, 0.5f, _e514)));
} else {
let _e527 = given.uTones[1i];
let _e530 = given.uTones[2i];
phi_6321_ = mix(_e527, _e530, vec3(smoothstep(0.5f, 1f, _e514)));
}
let _e535 = phi_6321_;
let _e536 = (*c_5);
(*c_5) = mix(_e536, _e535, vec3(_e512));
}
let _e539 = (*c_5);
param_4 = _e539;
let _e540 = worldLight_f((&param_4));
let _e542 = (*c_5);
let _e545 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e540), _e542, vec3((1f + (select(1.2f, 1f, (_e545 < 0f)) * _e545)))), vec3<f32>(0f, 0f, 0f));
let _e555 = given.uMist[3u];
if (_e555 > 0f) {
let _e558 = (*p_1)[1u];
let _e560 = clamp((0.5f + _e558), 0f, 1f);
let _e562 = given.uMistFrom;
if (_e562 < 0f) {
phi_6322_ = mix(1f, (1f - _e560), -(_e562));
} else {
phi_6322_ = mix(1f, _e560, _e562);
}
let _e569 = phi_6322_;
let _e570 = (*c_5);
let _e572 = given.uMist;
(*c_5) = mix(_e570, _e572.xyz, vec3(clamp((_e555 * mix(1f, (1.4f * _e569), abs(_e562))), 0f, 1f)));
}
let _e581 = (*c_5);
let _e583 = given.uEdge;
let _e584 = (*p_1);
return (_e581 * (1f - (_e583 * smoothstep(0.3f, 1.05f, length((_e584 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e470 = (*light);
(*light) = max(_e470, vec3<f32>(0f, 0f, 0f));
let _e472 = (*light);
let _e473 = (*light);
let _e477 = (*light);
(*light) = ((_e472 * (vec3<f32>(1f, 1f, 1f) + (_e473 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e477));
let _e480 = (*light);
return pow(_e480, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e470 = (*a);
let _e471 = cos(_e470);
let _e472 = (*a);
let _e473 = sin(_e472);
return mat2x2<f32>(vec2<f32>(_e471, -(_e473)), vec2<f32>(_e473, _e471));
}
fn csKind_f(k: ptr<function, i32>) -> f32 {
var phi_6214_: f32;
var phi_6215_: f32;
var phi_6216_: f32;
var phi_6217_: f32;
let _e470 = (*k);
if (_e470 == 0i) {
let _e473 = given.uDrone;
phi_6217_ = _e473;
} else {
let _e474 = (*k);
if (_e474 == 1i) {
let _e477 = given.uPad;
phi_6216_ = _e477;
} else {
let _e478 = (*k);
if (_e478 == 2i) {
let _e481 = given.uTexture;
phi_6215_ = _e481;
} else {
let _e482 = (*k);
if (_e482 == 3i) {
let _e485 = given.uPhrase;
phi_6214_ = _e485;
} else {
let _e487 = given.uHits;
phi_6214_ = _e487;
}
let _e489 = phi_6214_;
phi_6215_ = _e489;
}
let _e491 = phi_6215_;
phi_6216_ = _e491;
}
let _e493 = phi_6216_;
phi_6217_ = _e493;
}
let _e495 = phi_6217_;
return _e495;
}
fn csS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e472 = (*x);
let _e473 = (*a_1);
let _e475 = (*b);
let _e476 = (*a_1);
(*x) = clamp(((_e472 - _e473) / (_e475 - _e476)), 0f, 1f);
let _e480 = (*x);
let _e481 = (*x);
let _e483 = (*x);
return ((_e480 * _e481) * (3f - (2f * _e483)));
}
fn csSky_f(y: ptr<function, f32>, x_1: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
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
var param_21: f32;
var param_22: f32;
var phi_6267_: vec3<f32>;
let _e491 = given.uOwn[0i];
let _e492 = max(_e491, 0f);
let _e494 = max(-(_e491), 0f);
let _e495 = (*y);
(*y) = max(_e495, 0f);
param_5 = 0f;
param_6 = 0.16f;
let _e497 = (*y);
param_7 = _e497;
let _e498 = csS_f((&param_5), (&param_6), (&param_7));
param_8 = 0.1f;
param_9 = 0.4f;
let _e501 = (*y);
param_10 = _e501;
let _e502 = csS_f((&param_8), (&param_9), (&param_10));
param_11 = 0.3f;
param_12 = 0.85f;
let _e505 = (*y);
param_13 = _e505;
let _e506 = csS_f((&param_11), (&param_12), (&param_13));
let _e509 = (*y);
let _e512 = (*x_1);
let _e514 = (*x_1);
let _e522 = given.uPad;
let _e526 = given.uMic;
param_14 = 0f;
param_15 = 0.6f;
let _e531 = (*y);
param_16 = _e531;
let _e532 = csS_f((&param_14), (&param_15), (&param_16));
param_17 = 0f;
param_18 = 0.5f;
let _e535 = (*y);
param_19 = _e535;
let _e536 = csS_f((&param_17), (&param_18), (&param_19));
let _e542 = mix(mix((mix(mix(mix(vec3<f32>(1.15f, 0.56f, 0.3f), vec3<f32>(0.85f, 0.5f, 0.47f), vec3(_e498)), vec3<f32>(0.42f, 0.34f, 0.5f), vec3(_e502)), vec3<f32>(0.17f, 0.19f, 0.36f), vec3(_e506)) + ((vec3<f32>(0.8f, 0.35f, 0.1f) * exp(((_e509 * -9f) - (((_e512 + 0.2f) * (_e514 + 0.2f)) * 4f)))) * ((0.45f + (0.6f * _e522)) + (0.5f * _e526)))), mix(vec3<f32>(0.85f, 0.9f, 0.8f), vec3<f32>(0.1f, 0.36f, 0.6f), vec3(_e532)), vec3(_e492)), mix(vec3<f32>(0.15f, 0.19f, 0.28f), vec3<f32>(0.015f, 0.028f, 0.075f), vec3(_e536)), vec3(_e494));
let _e547 = given.uOwn[5i];
let _e552 = mix(_e542, (vec3<f32>(0.85f, 1.08f, 1f) * dot(_e542, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3((0.8f * max(-(_e547), 0f))));
let _e555 = given.uOwn[6i];
let _e556 = abs(_e555);
let _e559 = given.uOwn[7i];
let _e560 = abs(_e559);
phi_6267_ = _e552;
if ((_e556 + _e560) > 0f) {
let _e565 = given.uKind[1i];
let _e570 = given.uKind[4i];
param_20 = 0f;
param_21 = 0.5f;
let _e573 = (*y);
param_22 = _e573;
let _e574 = csS_f((&param_20), (&param_21), (&param_22));
phi_6267_ = mix(_e552, ((mix(((_e565 * _e565) * 1.2f), ((_e570 * _e570) * 0.8f), vec3(_e574)) * (1f + (0.25f * _e492))) * (1f - (0.7f * _e494))), vec3((0.75f * max(max(_e556, _e560), 0f))));
}
let _e589 = phi_6267_;
let _e595 = given.uTone;
return ((_e589 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.12f, 0.66f, 0.62f), vec3(max(_e547, 0f)))) * mix(vec3<f32>(1f, 0.94f, 0.9f), vec3<f32>(1f, 1.06f, 1.1f), vec3(_e595)));
}
fn csPearl_f(k_1: ptr<function, vec3<f32>>, h_1: ptr<function, f32>) -> vec3<f32> {
let _e471 = (*h_1);
let _e472 = (*h_1);
let _e476 = (*h_1);
let _e482 = given.uOwn[5i];
let _e488 = (*h_1);
let _e494 = mix(mix(mix(vec3<f32>(1f, 0.33f, 0.36f), vec3<f32>(1f, 0.76f, 0.58f), vec3((_e471 * _e472))), (vec3<f32>(0.8f, 0.9f, 1f) * (0.75f + (0.25f * _e476))), vec3((0.85f * max(-(_e482), 0f)))), mix(vec3<f32>(0.95f, 0.12f, 0.04f), vec3<f32>(1f, 0.5f, 0.08f), vec3(_e488)), vec3((0.9f * max(_e482, 0f))));
let _e496 = (*k_1);
let _e497 = (*k_1);
let _e502 = (*k_1);
let _e503 = (*k_1);
let _e504 = (*k_1);
let _e507 = (*h_1);
let _e513 = given.uOwn[6i];
let _e517 = given.uOwn[7i];
return mix(mix(_e494, ((_e494 * 0.35f) + ((_e496 * _e497) * 0.8f)), vec3<f32>(0.4f, 0.4f, 0.4f)), (mix(_e502, (_e503 * _e504), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.95f + (0.4f * _e507))), vec3((0.85f * max(max(abs(_e513), abs(_e517)), 0f))));
}
fn csHump_f(x_2: ptr<function, f32>) -> f32 {
let _e470 = (*x_2);
(*x_2) = clamp((1f - abs(_e470)), 0f, 1f);
let _e474 = (*x_2);
let _e475 = (*x_2);
return (_e474 * _e475);
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e470 = (*x_3);
let _e472 = (clamp(_e470, 0f, 1f) * 15f);
let _e474 = i32(floor(_e472));
let _e477 = given.uBands[_e474];
let _e482 = given.uBands[min((_e474 + 1i), 15i)];
return mix(_e477, _e482, fract(_e472));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_404_: bool;
var phi_411_: bool;
var phi_418_: bool;
let _e471 = (*uv)[0u];
let _e472 = (_e471 < 0f);
phi_404_ = _e472;
if !(_e472) {
let _e474 = (*uv)[0u];
phi_404_ = (_e474 > 1f);
}
let _e477 = phi_404_;
phi_411_ = _e477;
if !(_e477) {
let _e480 = (*uv)[1u];
phi_411_ = (_e480 < 0f);
}
let _e483 = phi_411_;
phi_418_ = _e483;
if !(_e483) {
let _e486 = (*uv)[1u];
phi_418_ = (_e486 > 1f);
}
let _e489 = phi_418_;
if _e489 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e490 = (*uv);
let _e491 = textureSample(uMapT, uMapS, _e490);
return _e491;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e475 = (*p_2);
let _e476 = floor(_e475);
let _e477 = (*p_2);
let _e478 = fract(_e477);
f = ((_e478 * _e478) * (vec2<f32>(3f, 3f) - (_e478 * 2f)));
param_23 = _e476;
let _e483 = hash21_f((&param_23));
param_24 = (_e476 + vec2<f32>(1f, 0f));
let _e485 = hash21_f((&param_24));
let _e487 = f[0u];
param_25 = (_e476 + vec2<f32>(0f, 1f));
let _e490 = hash21_f((&param_25));
param_26 = (_e476 + vec2<f32>(1f, 1f));
let _e492 = hash21_f((&param_26));
let _e493 = f[0u];
let _e496 = f[1u];
return mix(mix(_e483, _e485, _e487), mix(_e490, _e492, _e493), _e496);
}
fn csSlick_f(w: ptr<function, vec2<f32>>) -> vec4<f32> {
var wp: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: i32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var phi_6293_: f32;
var phi_6292_: vec3<f32>;
var phi_6291_: f32;
var phi_6289_: i32;
var phi_6294_: f32;
var phi_6295_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
var local_7: f32;
let _e487 = given.uOwn[1i];
let _e489 = (*w)[1u];
let _e491 = log2(max(_e489, 0.3f));
let _e495 = (*w)[0u];
let _e496 = csWide;
let _e514 = ((_e495 + ((0.3f * _e496) * _e489)) + ((((0.36f * sin(((_e491 * 2.9f) + 0.2f))) + (0.12f * sin(((_e491 * 6.3f) + 1f)))) * exp2((0.75f * _e491))) * (1f - (0.85f * max(_e487, 0f)))));
let _e516 = (_e489 * 1.3f);
let _e517 = vec2<f32>((_e514 * 2.4f), _e516);
param_27 = (_e517 + vec2<f32>(3f, 3f));
let _e519 = noise_f((&param_27));
param_28 = (_e517 + vec2<f32>(11f, 11f));
let _e521 = noise_f((&param_28));
let _e523 = (vec2<f32>(_e519, _e521) - vec2<f32>(0.5f, 0.5f));
wp = _e523;
let _e525 = wp[0u];
let _e527 = (_e514 + (0.45f * _e525));
param_29 = (vec2<f32>((_e527 * 5.5f), (_e489 * 3.2f)) + (_e523 * 2f));
let _e533 = noise_f((&param_29));
let _e536 = given.uOwn[3i];
let _e539 = given.uKind[0i];
phi_6293_ = 0.001f;
phi_6292_ = (_e539 * 0.001f);
phi_6291_ = 0f;
phi_6289_ = 0i;
loop {
let _e542 = phi_6293_;
let _e544 = phi_6292_;
let _e546 = phi_6291_;
let _e548 = phi_6289_;
local = _e546;
local_1 = _e542;
local_2 = _e542;
local_3 = _e542;
local_4 = _e544;
if (_e548 < 4i) {
let _e550 = f32(_e548);
let _e551 = (_e548 == 0i);
if _e551 {
phi_6295_ = 0.55f;
} else {
if (_e548 == 1i) {
phi_6294_ = -0.75f;
} else {
phi_6294_ = select(1.75f, -2.2f, (_e548 == 2i));
}
let _e556 = phi_6294_;
phi_6295_ = _e556;
}
let _e558 = phi_6295_;
let _e577 = (((select(0.12f, 0.2f, _e551) * (1f + (0.5f * sin(((_e491 * 4f) + (_e550 * 3f)))))) * exp2((1.3f * _e536))) * (1f + (0.12f * _e489)));
param_30 = (_e577 * 1.7f);
param_31 = (_e577 * 0.1f);
param_32 = abs((_e527 - (_e558 + (0.2f * sin((_e516 + (_e550 * 2f)))))));
let _e582 = csS_f((&param_30), (&param_31), (&param_32));
let _e584 = given.uEnergy;
param_33 = _e548;
let _e586 = csKind_f((&param_33));
let _e597 = (_e582 * ((0.4f + ((0.9f * _e584) * _e586)) + (select(0.2f, 0.08f, _e551) * sin((((_e491 * 3.4f) + (_e550 * 4f)) + 1f)))));
let _e603 = given.uKind[_e548];
local_5 = (_e542 + (_e597 * _e597));
local_6 = (_e544 + ((_e603 * _e597) * _e597));
local_7 = max(_e546, _e597);
continue;
} else {
break;
}
continuing {
let _e659 = local_5;
phi_6293_ = _e659;
let _e662 = local_6;
phi_6292_ = _e662;
let _e665 = local_7;
phi_6291_ = _e665;
phi_6289_ = (_e548 + 1i);
}
}
param_34 = (vec2<f32>((_e527 * 1.3f), (_e489 * 0.4f)) + vec2<f32>(20f, 20f));
let _e612 = noise_f((&param_34));
param_35 = (0.56f - (0.2f * _e536));
param_36 = 0.8f;
param_37 = _e612;
let _e615 = csS_f((&param_35), (&param_36), (&param_37));
let _e617 = given.uTexture;
param_38 = (0.42f - (0.15f * _e536));
param_39 = 0.72f;
param_40 = ((0.7f * _e612) + (0.3f * _e533));
let _e629 = csS_f((&param_38), (&param_39), (&param_40));
let _e634 = local;
let _e640 = local_1;
let _e642 = local_2;
let _e644 = local_3;
let _e647 = local_4;
let _e648 = (_e647 / vec3<f32>(_e640, _e642, _e644));
return vec4<f32>(_e648.x, _e648.y, _e648.z, ((max(mix(_e634, (_e629 * 0.9f), max(-(_e487), 0f)), (_e615 * ((0.16f + (0.3f * _e617)) + (0.3f * max(_e536, 0f))))) * (0.4f + _e533)) * (1f + (0.4f * min(_e536, 0f)))));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_41: vec2<f32>;
var param_42: vec2<f32>;
let _e472 = (*p_3);
param_41 = _e472;
let _e473 = hash21_f((&param_41));
let _e474 = (*p_3);
param_42 = ((_e474 + vec2(_e473)) + vec2<f32>(17.3f, 17.3f));
let _e478 = hash21_f((&param_42));
return vec2<f32>(_e473, _e478);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e470 = (*n);
return fract((sin((_e470 * 127.1f)) * 43758.547f));
}
fn csDots_f(col: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, w_1: ptr<function, vec2<f32>>, lev: ptr<function, f32>, grow: ptr<function, f32>, sl: ptr<function, vec4<f32>>, gap: ptr<function, f32>) -> vec3<f32> {
var param_43: f32;
var g: vec2<f32>;
var param_44: f32;
var h_2: vec2<f32>;
var param_45: vec2<f32>;
var wb: vec2<f32>;
var param_46: vec2<f32>;
var m: vec4<f32>;
var param_47: vec2<f32>;
var param_48: f32;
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
var param_59: f32;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var n_1: vec2<f32>;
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
var param_75: i32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var phi_6306_: f32;
var phi_6308_: f32;
var phi_6309_: f32;
var phi_6311_: vec3<f32>;
var phi_6313_: vec3<f32>;
let _e520 = (*lev);
let _e523 = exp2(((_e520 * 1.3888888f) + 0.5f));
let _e524 = (*lev);
let _e526 = (0.013f * exp2(_e524));
let _e529 = given.uOwn[7i];
phi_6308_ = _e526;
if (_e529 != 0f) {
if (_e529 > 0f) {
phi_6306_ = (1.9f * _e529);
} else {
phi_6306_ = (0.9f * _e529);
}
let _e535 = phi_6306_;
phi_6308_ = (_e526 * exp2(_e535));
}
let _e539 = phi_6308_;
let _e542 = vec2<f32>(_e539, ((_e539 * _e523) * 1.6666666f));
let _e543 = (*lev);
param_43 = (0.5f + (_e543 * 0.9f));
let _e546 = rot_f((&param_43));
let _e547 = (*w_1);
let _e550 = (*lev);
g = ((_e546 * (_e547 / _e542)) + vec2((_e550 * 17f)));
let _e555 = g[1u];
let _e556 = floor(_e555);
param_44 = (_e556 - (floor((_e556 / 619f)) * 619f));
let _e561 = hash11_f((&param_44));
let _e563 = g[0u];
g[0u] = (_e563 + _e561);
let _e565 = g;
let _e566 = floor(_e565);
param_45 = ((_e566 - (floor((_e566 / vec2<f32>(619f, 619f))) * vec2<f32>(619f, 619f))) + vec2<f32>(0.5f, 0.5f));
let _e572 = hash22_f((&param_45));
h_2 = _e572;
let _e574 = h_2[0u];
let _e577 = h_2[1u];
let _e580 = fract(((_e574 * 7.1f) + (_e577 * 11.3f)));
let _e581 = (_e580 * _e580);
let _e582 = (*w_1);
let _e583 = g;
wb = (_e582 - (((((_e583 - _e566) - vec2<f32>(0.5f, 0.5f)) - ((_e572.yx - vec2<f32>(0.5f, 0.5f)) * (0.85f - (0.6f * _e581)))) * _e546) * _e542));
let _e596 = wb[1u];
wb[1u] = max(_e596, 0.05f);
let _e598 = (*p_4);
let _e600 = wb[0u];
let _e601 = wb[1u];
let _e604 = (*p_4)[1u];
let _e606 = (*w_1)[1u];
let _e609 = wb[1u];
let _e613 = (_e598 - vec2<f32>((_e600 / _e601), ((_e604 + (0.6f / _e606)) - (0.6f / _e609))));
let _e614 = (*w_1)[1u];
let _e619 = (*grow);
let _e620 = (((_e539 / _e614) * (0.12f + (0.26f * _e581))) * _e619);
let _e621 = length(_e613);
let _e622 = (_e529 > 0f);
phi_6309_ = _e620;
if _e622 {
let _e623 = (*w_1)[1u];
let _e625 = wb[1u];
let _e627 = wb[1u];
phi_6309_ = (_e620 * mix(1f, (((0.88f * _e623) / _e625) * min(1f, (_e523 / _e627))), max(_e529, 0f)));
}
let _e635 = phi_6309_;
let _e637 = csPx;
if (_e621 > ((2f * _e635) + _e637)) {
let _e640 = (*col);
return _e640;
}
if _e622 {
let _e641 = wb;
param_46 = _e641;
let _e642 = csSlick_f((&param_46));
(*sl) = _e642;
}
let _e644 = (*p_4)[0u];
let _e647 = (*p_4)[1u];
param_47 = vec2<f32>(((_e644 * 0.56179774f) + 0.5f), (0.5f - _e647));
let _e650 = piece_f((&param_47));
m = _e650;
let _e652 = (*sl)[3u];
let _e653 = (*w_1)[1u];
param_48 = (1f - clamp(((log2(_e653) * 0.3f) + 0.15f), 0f, 1f));
let _e659 = band_f((&param_48));
let _e664 = m[3u];
param_49 = 0.02f;
param_50 = 0.2f;
let _e666 = (*sl)[3u];
param_51 = _e666;
let _e667 = csS_f((&param_49), (&param_50), (&param_51));
let _e670 = (*p_4);
let _e671 = csWide;
let _e675 = given.uOwn[2i];
let _e685 = given.uHits;
param_52 = ((length(((_e670 - vec2<f32>((-0.1f * _e671), (-0.21f + (0.3f * max(-(_e675), 0f))))) * vec2<f32>(1f, 2f))) - (0.5f * (1f - _e685))) * 2.2f);
let _e690 = csHump_f((&param_52));
let _e691 = (_e690 * _e685);
let _e692 = (*p_4)[1u];
let _e695 = given.uCue;
param_53 = (((_e692 + 0.36f) - (0.6f * (1f - _e695))) * 4f);
let _e700 = csHump_f((&param_53));
let _e701 = (_e700 * _e695);
param_54 = 0f;
param_55 = 0.1f;
let _e705 = (*sl)[3u];
param_56 = _e705;
let _e706 = csS_f((&param_54), (&param_55), (&param_56));
let _e709 = (*gap);
let _e710 = ((((_e652 * (0.5f + (1.1f * _e659))) + ((0.9f * _e664) * _e667)) + (((1.2f * _e691) + (0.9f * _e701)) * _e706)) * _e709);
let _e711 = h_2[0u];
let _e713 = h_2[1u];
let _e718 = (0.85f * fract((((_e711 * 5.3f) + (_e713 * 2.7f)) + 0.1f)));
param_57 = (_e718 - 0.08f);
param_58 = (_e718 + 0.12f);
param_59 = _e710;
let _e721 = csS_f((&param_57), (&param_58), (&param_59));
let _e722 = (_e635 * _e721);
let _e723 = (*sl);
param_60 = _e723.xyz;
let _e725 = h_2[1u];
param_61 = _e725;
let _e726 = csPearl_f((&param_60), (&param_61));
param_62 = 0.02f;
let _e727 = (*p_4)[0u];
param_63 = _e727;
let _e728 = csSky_f((&param_62), (&param_63));
let _e730 = m[3u];
let _e736 = m[3u];
let _e741 = mix(_e726, (((_e650.xyz / vec3(max(_e730, 0.02f))) * 0.7f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3((0.35f * clamp((_e736 * 1.5f), 0f, 1f))));
let _e744 = (_e613 / vec2(max(_e722, 0.0001f)));
n_1 = _e744;
param_64 = 1.5f;
param_65 = 0.5f;
param_66 = length(((_e744 * vec2<f32>(0.8f, 1f)) + vec2<f32>(0f, 0.8f)));
let _e748 = csS_f((&param_64), (&param_65), (&param_66));
let _e752 = (*col);
(*col) = (_e752 * (1f - ((0.45f * _e748) * _e721)));
param_67 = 0.25f;
param_68 = 0f;
let _e754 = csSky_f((&param_67), (&param_68));
let _e757 = n_1[1u];
let _e772 = given.uKeys;
param_69 = 0.9f;
param_70 = 0.95f;
let _e774 = h_2[0u];
param_71 = _e774;
let _e775 = csS_f((&param_69), (&param_70), (&param_71));
param_72 = 0.5f;
param_73 = 0.1f;
param_74 = length((_e744 - vec2<f32>(-0.1f, 0.45f)));
let _e783 = csS_f((&param_72), (&param_73), (&param_74));
let _e785 = ((_e741 * (((((_e754 * 0.7f) + (_e728 * (0.2f + (0.9f * clamp((0.3f + (0.8f * _e757)), 0f, 1f))))) + vec3((3f * _e691))) + vec3((1.4f * _e701))) + vec3(((1.3f * _e772) * _e775)))) + ((_e728 * 0.6f) * _e783));
phi_6311_ = _e785;
if (_e529 < 0f) {
let _e789 = given.uOwn[0i];
let _e797 = h_2[0u];
param_75 = select(3i, 0i, (_e797 < 0.5f));
let _e800 = csKind_f((&param_75));
phi_6311_ = (_e785 + ((_e741 * (max(-(_e789), 0f) * max(-(_e529), 0f))) * (0.9f + ((1.4f * _e710) * _e800))));
}
let _e806 = phi_6311_;
phi_6313_ = _e806;
if _e622 {
param_76 = 0.5f;
param_77 = 0.3f;
param_78 = length((_e744 - vec2<f32>(0f, -0.15f)));
let _e814 = csS_f((&param_76), (&param_77), (&param_78));
phi_6313_ = mix(_e806, (((_e741 * _e741) * 0.4f) * _e728), vec3(((0.75f * max(_e529, 0f)) * _e814)));
}
let _e819 = phi_6313_;
let _e820 = (*col);
let _e821 = csPx;
let _e823 = csPx;
param_79 = (_e722 + _e821);
param_80 = (_e722 - _e823);
param_81 = _e621;
let _e825 = csS_f((&param_79), (&param_80), (&param_81));
let _e826 = csPx;
return mix(_e820, _e819, vec3((_e825 * min(1f, (_e722 / _e826)))));
}
fn csShore_f(q_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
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
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var phi_6270_: f32;
var phi_6268_: i32;
var phi_6273_: f32;
var phi_6274_: f32;
var phi_6277_: f32;
var phi_6278_: f32;
var phi_6269_: f32;
var local_8: f32;
var local_9: f32;
let _e504 = (*q_1)[1u];
param_82 = _e504;
let _e506 = (*q_1)[0u];
param_83 = _e506;
let _e507 = csSky_f((&param_82), (&param_83));
let _e508 = (*q_1)[0u];
let _e511 = given.uTime;
let _e514 = (*q_1)[1u];
param_84 = vec2<f32>(((_e508 * 2.2f) + (_e511 * 0.002f)), (_e514 * 26f));
let _e517 = noise_f((&param_84));
let _e519 = (*q_1)[0u];
let _e521 = (*q_1)[1u];
param_85 = vec2<f32>((_e519 * 6f), ((_e521 * 60f) + 4f));
let _e525 = noise_f((&param_85));
param_86 = 0.5f;
param_87 = 0.75f;
param_88 = ((_e517 * 0.6f) + (0.4f * _e525));
let _e529 = csS_f((&param_86), (&param_87), (&param_88));
param_89 = 0.02f;
param_90 = 0.06f;
let _e531 = (*q_1)[1u];
param_91 = _e531;
let _e532 = csS_f((&param_89), (&param_90), (&param_91));
param_92 = 0.34f;
param_93 = 0.12f;
let _e534 = (*q_1)[1u];
param_94 = _e534;
let _e535 = csS_f((&param_92), (&param_93), (&param_94));
let _e538 = mix(_e507, (_e507 * vec3<f32>(0.72f, 0.62f, 0.8f)), vec3((((0.75f * _e529) * _e532) * _e535)));
let _e539 = (*q_1)[1u];
let _e542 = given.uOwn[6i];
let _e543 = max(_e542, 0f);
if (_e539 > (0.085f + (0.36f * _e543))) {
return _e538;
}
let _e547 = (*q_1)[0u];
let _e548 = csWide;
let _e549 = (_e547 / _e548);
param_95 = 0.46f;
param_96 = 0.3f;
param_97 = abs((_e549 + 0.28f));
let _e553 = csS_f((&param_95), (&param_96), (&param_97));
let _e573 = (*q_1)[0u];
param_98 = vec2<f32>((_e573 * 26f), 1f);
let _e576 = noise_f((&param_98));
let _e578 = (*q_1)[0u];
param_99 = vec2<f32>((_e578 * 80f), 3f);
let _e581 = noise_f((&param_99));
let _e589 = ((((0.042f * exp((((-0.4f - _e549) * (_e549 + 0.4f)) * 60f))) + (0.02f * exp((((-0.24000001f - _e549) * (_e549 + 0.24000001f)) * 70f)))) + (0.017f * exp((((-0.03999999f - _e549) * (_e549 + 0.03999999f)) * 160f)))) + (((((0.012f * _e576) + (0.009f * _e581)) * _e553) - 0.005f) - (0.02f * (1f - _e553))));
phi_6269_ = _e589;
if (_e542 > 0f) {
let _e591 = (*q_1)[0u];
let _e592 = csWide;
let _e594 = (*q_1)[0u];
let _e596 = (*q_1)[1u];
param_100 = vec2<f32>((_e594 * 14f), (_e596 * 9f));
let _e599 = noise_f((&param_100));
let _e601 = (*q_1)[0u];
let _e603 = (*q_1)[1u];
param_101 = vec2<f32>((_e601 * 60f), (_e603 * 30f));
let _e606 = noise_f((&param_101));
let _e608 = ((0.05f * _e599) + (0.02f * _e606));
phi_6270_ = _e589;
phi_6268_ = 0i;
loop {
let _e610 = phi_6270_;
let _e612 = phi_6268_;
local_9 = _e610;
if (_e612 < 4i) {
let _e614 = f32(_e612);
let _e615 = (_e612 == 0i);
if _e615 {
phi_6274_ = 0.46f;
} else {
if (_e612 == 1i) {
phi_6273_ = 0.26f;
} else {
phi_6273_ = select(-0.36f, 0.68f, (_e612 == 2i));
}
let _e620 = phi_6273_;
phi_6274_ = _e620;
}
let _e622 = phi_6274_;
if _e615 {
phi_6278_ = 0.36f;
} else {
if (_e612 == 1i) {
phi_6277_ = 0.17f;
} else {
phi_6277_ = select(0.26f, 0.22f, (_e612 == 2i));
}
let _e627 = phi_6277_;
phi_6278_ = _e627;
}
let _e629 = phi_6278_;
let _e637 = (*q_1)[1u];
param_102 = (0.07f + (0.02f * sin((_e614 * 5f))));
param_103 = 0.025f;
param_104 = (abs((((_e591 / _e592) - _e622) + ((0.06f * _e637) * sin((_e614 * 3f))))) + (_e608 * 0.4f));
let _e646 = csS_f((&param_102), (&param_103), (&param_104));
local_8 = max(_e610, (((_e629 * _e543) - _e608) * _e646));
continue;
} else {
break;
}
continuing {
let _e675 = local_8;
phi_6270_ = _e675;
phi_6268_ = (_e612 + 1i);
}
}
let _e683 = local_9;
phi_6269_ = _e683;
}
let _e651 = phi_6269_;
param_105 = 0.02f;
let _e656 = (*q_1)[0u];
param_106 = _e656;
let _e657 = csSky_f((&param_105), (&param_106));
param_107 = 0.4f;
param_108 = 0f;
let _e659 = csSky_f((&param_107), (&param_108));
param_109 = -0.004f;
param_110 = 0.03f;
let _e661 = (*q_1)[1u];
param_111 = _e661;
let _e662 = csS_f((&param_109), (&param_110), (&param_111));
let _e665 = csPx;
let _e667 = (*q_1)[1u];
let _e669 = csPx;
param_112 = _e669;
param_113 = -(_e665);
param_114 = (_e667 - (_e651 - (0.12f * max(-(_e542), 0f))));
let _e670 = csS_f((&param_112), (&param_113), (&param_114));
return mix(_e538, mix((_e657 * vec3<f32>(0.45f, 0.36f, 0.5f)), (_e659 * 0.2f), vec3(_e662)), vec3(_e670));
}
fn csMorning_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var w_2: vec2<f32>;
var sl_1: vec4<f32>;
var param_120: vec2<f32>;
var q_2: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: vec4<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec3<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: vec4<f32>;
var param_168: f32;
var t: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var o: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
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
var phi_6314_: f32;
var phi_6316_: vec3<f32>;
var phi_5345_: bool;
var phi_6317_: vec3<f32>;
let _e565 = given.uOwn[2i];
let _e566 = (0.3f * _e565);
let _e567 = (0.22f - _e566);
let _e570 = given.uOwn[4i];
let _e571 = max(_e570, 0f);
let _e573 = max(-(_e570), 0f);
let _e575 = (*p_5)[1u];
let _e577 = abs((_e575 - _e567));
let _e581 = (exp((_e577 * -4f)) * _e571);
param_115 = 0.1f;
let _e583 = (*p_5)[0u];
param_116 = _e583;
let _e584 = csSky_f((&param_115), (&param_116));
param_117 = 0.2f;
let _e585 = (*p_5)[0u];
param_118 = _e585;
let _e586 = csSky_f((&param_117), (&param_118));
let _e589 = mix(_e584, vec3(dot(_e586, vec3<f32>(0.33f, 0.33f, 0.33f))), vec3<f32>(0.4f, 0.4f, 0.4f));
let _e590 = (*p_5)[1u];
if (_e590 > _e567) {
let _e592 = (*p_5)[0u];
let _e593 = (*p_5)[1u];
param_119 = vec2<f32>(_e592, (_e593 - _e567));
let _e596 = csShore_f((&param_119));
return mix(_e596, _e589, vec3(clamp((_e581 * 1.1f), 0f, 1f)));
}
let _e601 = (*p_5)[1u];
let _e602 = (_e567 - _e601);
let _e604 = (0.6f / (_e602 + 0.004f));
let _e605 = (*p_5)[0u];
let _e607 = vec2<f32>((_e605 * _e604), _e604);
w_2 = _e607;
param_120 = _e607;
let _e608 = csSlick_f((&param_120));
sl_1 = _e608;
let _e609 = csWide;
let _e613 = given.uOwn[6i];
let _e615 = max(-(_e613), 0f);
let _e620 = given.uTime;
let _e625 = vec2<f32>(((0.14f * _e609) + (2f * _e615)), ((0.049999997f - _e566) + (0.003f * sin((_e620 * 0.5f)))));
let _e626 = (*p_5);
q_2 = ((_e626 - _e625) * vec2<f32>(1f, 2.6f));
let _e630 = q_2[0u];
let _e632 = max((_e630 + 0.01f), 0f);
let _e634 = q_2[1u];
let _e637 = abs((_e634 + (0.35f * _e632)));
let _e639 = (_e637 - (0.26f * _e632));
param_121 = 0.5f;
param_122 = 0.05f;
param_123 = _e632;
let _e640 = csS_f((&param_121), (&param_122), (&param_123));
param_124 = 0f;
param_125 = 0.02f;
param_126 = _e632;
let _e641 = csS_f((&param_124), (&param_125), (&param_126));
let _e642 = (_e640 * _e641);
param_127 = (0.02f + (0.02f * _e632));
param_128 = -0.02f;
param_129 = _e639;
let _e645 = csS_f((&param_127), (&param_128), (&param_129));
let _e647 = (1f - (_e642 * _e645));
let _e667 = ((exp(((-(_e639) * _e639) / (0.00002f + ((0.0012f * _e632) * _e632)))) * _e642) + (((0.5f * _e642) * exp(((-(_e637) * _e637) * 900f))) * sin(((_e632 * 120f) - (_e637 * 60f)))));
let _e669 = w_2[0u];
let _e672 = w_2[1u];
param_130 = vec2<f32>((_e669 * 3f), ((_e672 * 5f) - (_e620 * 0.25f)));
let _e677 = noise_f((&param_130));
let _e679 = w_2[0u];
let _e683 = w_2[1u];
param_131 = vec2<f32>(((_e679 * 8f) + (_e620 * 0.1f)), ((_e683 * 13f) + (_e620 * 0.3f)));
let _e688 = noise_f((&param_131));
if (_e573 > 0f) {
let _e691 = w_2[0u];
let _e695 = w_2[1u];
param_132 = vec2<f32>(((_e691 * 0.5f) + (0.02f * _e620)), (_e695 * 0.8f));
let _e698 = noise_f((&param_132));
param_133 = 0.35f;
param_134 = 0.65f;
param_135 = _e698;
let _e699 = csS_f((&param_133), (&param_134), (&param_135));
phi_6314_ = (_e573 * _e699);
} else {
phi_6314_ = 0f;
}
let _e702 = phi_6314_;
let _e704 = given.uHigh;
let _e711 = given.uLow;
let _e721 = sl_1[3u];
let _e730 = (*p_5)[0u];
param_136 = vec2<f32>(_e730, max((((_e602 * 0.95f) + ((((((_e677 - 0.5f) + (((0.5f + (0.6f * _e704)) + _e702) * (_e688 - 0.5f))) * (0.11f + (0.07f * _e711))) * ((1f - (0.6f * _e571)) + (1.5f * _e702))) * clamp((1.1f - (0.9f * _e721)), 0f, 1f)) * sqrt(clamp((_e602 * 2f), 0f, 1f)))) + (0.06f * _e667)), 0f));
let _e737 = csShore_f((&param_136));
param_137 = 0f;
param_138 = 0.7f;
param_139 = _e602;
let _e738 = csS_f((&param_137), (&param_138), (&param_139));
param_140 = 0.02f;
let _e746 = (*p_5)[0u];
param_141 = _e746;
let _e747 = csSky_f((&param_140), (&param_141));
let _e751 = sl_1[3u];
let _e752 = (_e751 * _e647);
param_142 = _e608.xyz;
param_143 = 0.3f;
let _e754 = csPearl_f((&param_142), (&param_143));
param_144 = 0.15f;
let _e756 = (*p_5)[0u];
param_145 = _e756;
let _e757 = csSky_f((&param_144), (&param_145));
param_146 = 0.06f;
param_147 = 0.6f;
param_148 = _e752;
let _e760 = csS_f((&param_146), (&param_147), (&param_148));
let _e763 = mix(((_e737 * (mix(vec3<f32>(0.92f, 0.92f, 0.92f), vec3<f32>(0.5f, 0.5f, 0.62f), vec3(_e738)) * (1f - ((0.4f * _e702) * _e688)))) + ((_e747 * 0.3f) * _e667)), (((_e754 * _e754) * _e757) * 0.75f), vec3((0.6f * _e760)));
let _e766 = given.uOwn[7i];
phi_6316_ = _e763;
if (_e766 < 0f) {
let _e770 = given.uOwn[0i];
phi_6316_ = (_e763 + ((((_e754 * (max(-(_e770), 0f) * max(-(_e766), 0f))) * 0.4f) * _e752) * _e752));
}
let _e782 = phi_6316_;
let _e783 = sl_1[3u];
let _e784 = (_e783 > 0.01f);
phi_5345_ = _e784;
if !(_e784) {
phi_5345_ = (_e766 > 0f);
}
let _e788 = phi_5345_;
phi_6317_ = _e782;
if _e788 {
let _e790 = (log2(_e604) * 0.72f);
let _e791 = floor(_e790);
let _e792 = (_e790 - _e791);
param_149 = 1f;
param_150 = 0.5f;
param_151 = _e792;
let _e793 = csS_f((&param_149), (&param_150), (&param_151));
param_152 = _e782;
let _e794 = (*p_5);
param_153 = _e794;
param_154 = _e607;
param_155 = _e791;
param_156 = _e793;
param_157 = _e608;
param_158 = _e647;
let _e795 = csDots_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156), (&param_157), (&param_158));
param_159 = 0f;
param_160 = 0.5f;
param_161 = _e792;
let _e797 = csS_f((&param_159), (&param_160), (&param_161));
param_162 = _e795;
let _e798 = (*p_5);
param_163 = _e798;
param_164 = _e607;
param_165 = (_e791 + 1f);
param_166 = _e797;
param_167 = _e608;
param_168 = _e647;
let _e799 = csDots_f((&param_162), (&param_163), (&param_164), (&param_165), (&param_166), (&param_167), (&param_168));
phi_6317_ = _e799;
}
let _e801 = phi_6317_;
let _e802 = (*p_5);
let _e803 = (_e802 - _e625);
t = _e803;
param_169 = 0.5f;
param_170 = 0f;
let _e813 = csSky_f((&param_169), (&param_170));
let _e815 = csPx;
let _e818 = t[1u];
let _e821 = csPx;
param_171 = _e821;
param_172 = -(_e815);
param_173 = max(min((length(((_e803 * vec2<f32>(1f, 1.3f)) - vec2<f32>(0f, 0.003f))) - 0.0075f), (length(((_e803 - vec2<f32>(0.036f, -0.003f)) * vec2<f32>(0.5f, 1.2f))) - 0.012f)), (-0.003f - _e818));
let _e822 = csS_f((&param_171), (&param_172), (&param_173));
let _e828 = mix(mix(_e801, (_e813 * 0.14f), vec3(_e822)), _e589, vec3(clamp((_e581 * 1.1f), 0f, 1f)));
param_174 = 0.62f;
let _e829 = rot_f((&param_174));
let _e830 = (*p_5);
let _e831 = csWide;
o = (_e829 * (_e830 - vec2<f32>(((0.62f * _e831) + (0.7f * _e615)), -0.36f)));
let _e839 = o[1u];
param_175 = -0.16f;
param_176 = -0.1f;
let _e842 = o[0u];
param_177 = _e842;
let _e843 = csS_f((&param_175), (&param_176), (&param_177));
param_178 = 0.2f;
param_179 = 0.08f;
let _e845 = o[0u];
param_180 = _e845;
let _e846 = csS_f((&param_178), (&param_179), (&param_180));
let _e850 = o[0u];
let _e852 = max(((abs(_e839) - ((0.034f * _e843) * _e846)) - 0.011f), (-0.15f - _e850));
if (_e852 > 0.05f) {
return _e828;
}
let _e854 = o[0u];
let _e856 = o[1u];
param_181 = vec2<f32>((_e854 * 9f), (_e856 * 130f));
let _e859 = noise_f((&param_181));
param_182 = 0.3f;
param_183 = 0f;
let _e862 = csSky_f((&param_182), (&param_183));
param_184 = 0.03f;
let _e863 = (*p_5)[0u];
param_185 = _e863;
let _e864 = csSky_f((&param_184), (&param_185));
param_186 = -0.04f;
param_187 = 0.04f;
let _e866 = o[1u];
param_188 = _e866;
let _e867 = csS_f((&param_186), (&param_187), (&param_188));
let _e870 = (mix(vec3<f32>(0.16f, 0.07f, 0.035f), vec3<f32>(0.42f, 0.22f, 0.12f), vec3(_e859)) * (_e862 + ((_e864 * 0.6f) * _e867)));
let _e871 = (*p_5)[1u];
let _e873 = (*p_5)[0u];
let _e879 = ((_e871 + 0.385f) + (0.003f * sin(((_e873 * 60f) + (_e620 * 0.7f)))));
let _e880 = csPx;
param_189 = -(_e880);
let _e882 = csPx;
param_190 = _e882;
param_191 = _e879;
let _e883 = csS_f((&param_189), (&param_190), (&param_191));
param_192 = 0.03f;
let _e884 = (*p_5)[0u];
param_193 = _e884;
let _e885 = csSky_f((&param_192), (&param_193));
param_194 = 0.03f;
param_195 = 0f;
param_196 = _e852;
let _e892 = csS_f((&param_194), (&param_195), (&param_196));
let _e894 = (_e828 + (((_e885 * 0.18f) * exp(((-(_e879) * _e879) * 9000f))) * _e892));
param_197 = -0.1f;
param_198 = 0f;
param_199 = _e879;
let _e896 = csS_f((&param_197), (&param_198), (&param_199));
let _e902 = csPx;
let _e904 = csPx;
param_200 = _e904;
param_201 = -(_e902);
param_202 = _e852;
let _e905 = csS_f((&param_200), (&param_201), (&param_202));
return mix(_e894, mix(mix(_e894, (_e870 * 0.35f), vec3((0.6f * _e896))), _e870, vec3(_e883)), vec3(_e905));
}
fn csBead_f(col_1: ptr<function, vec3<f32>>, d: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, c_6: ptr<function, vec3<f32>>, deep: ptr<function, f32>, lit: ptr<function, f32>) -> vec3<f32> {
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
var phi_6220_: vec3<f32>;
let _e487 = (*d);
let _e488 = length(_e487);
let _e489 = csPx;
let _e490 = (_e489 * 0.8f);
let _e491 = (*r_1);
if (_e488 > (_e491 + _e490)) {
let _e494 = (*col_1);
return _e494;
}
let _e495 = (*d);
let _e496 = (*r_1);
let _e499 = (_e495 / vec2(max(_e496, 0.0001f)));
let _e504 = csLit;
let _e509 = (_e504 * clamp((0.6f + (0.6f * dot(_e499, vec2<f32>(0.78f, 0.5f)))), 0f, 1f));
let _e510 = (*c_6);
let _e511 = csMoonC;
let _e513 = csMoonC[1u];
let _e520 = csLampC;
let _e525 = (*lit);
let _e529 = csMoonC;
param_203 = 0.4f;
param_204 = 0.05f;
param_205 = length((_e499 - vec2<f32>(-0.35f, 0.4f)));
let _e534 = csS_f((&param_203), (&param_204), (&param_205));
let _e536 = ((_e510 * (((((mix(_e511, vec3(_e513), vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.3f + (0.9f * clamp((0.45f + (0.55f * dot(_e499, vec2<f32>(-0.5f, 0.8f)))), 0f, 1f)))) * 0.7f) + ((_e520 * _e509) * 1.1f)) + vec3<f32>(0.13f, 0.1f, 0.1f)) + vec3(_e525))) + (((_e529 * 0.5f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e534));
let _e539 = given.uOwn[7i];
phi_6220_ = _e536;
if (_e539 > 0f) {
param_206 = 0.3f;
param_207 = 1f;
param_208 = length(_e499);
let _e542 = csS_f((&param_206), (&param_207), (&param_208));
let _e545 = max(_e539, 0f);
let _e548 = (*c_6);
let _e549 = (*c_6);
let _e552 = csMoonC;
let _e553 = csLampC;
let _e559 = (*r_1);
param_209 = 0.5f;
param_210 = 0.32f;
param_211 = length((_e499 - vec2<f32>((0.1f * sin((_e559 * 900f))), -0.16f)));
let _e566 = csS_f((&param_209), (&param_210), (&param_211));
phi_6220_ = mix((_e536 * mix(1f, (0.5f + (0.6f * _e542)), _e545)), (((_e548 * _e549) * 0.35f) * ((_e552 + (_e553 * _e509)) + vec3<f32>(0.2f, 0.2f, 0.2f))), vec3(((0.8f * _e545) * _e566)));
}
let _e571 = phi_6220_;
let _e572 = (*col_1);
let _e573 = csWater;
let _e575 = (*deep);
let _e578 = (*r_1);
let _e580 = (*r_1);
param_212 = (_e578 + _e490);
param_213 = (_e580 - _e490);
param_214 = _e488;
let _e582 = csS_f((&param_212), (&param_213), (&param_214));
let _e583 = (*r_1);
let _e584 = csPx;
return mix(_e572, mix(_e571, (_e573 * 1.2f), vec3(_e575)), vec3((_e582 * min(1f, ((_e583 / _e584) * 0.9f)))));
}
fn csBend_f(h_3: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e471 = (*h_3);
let _e472 = (*h_3);
let _e476 = given.uOwn[4i];
let _e480 = (*h_3);
let _e483 = csSurge;
let _e485 = (*h_3);
let _e487 = (*k_2);
let _e491 = given.uTime;
return (((_e471 * _e472) * (0.16f + (0.1f * _e476))) + ((clamp((_e480 * 4f), 0f, 1f) * _e483) * sin((((_e485 * 5.5f) + (_e487 * 1.9f)) - (_e491 * 0.31f)))));
}
fn csRise_f(p_6: ptr<function, vec2<f32>>, k_3: ptr<function, i32>, b_1: ptr<function, vec4<f32>>, size: ptr<function, vec3<f32>>, loud: ptr<function, f32>, hit: ptr<function, f32>) {
var param_215: f32;
var param_216: f32;
var rnd: vec2<f32>;
var param_217: vec2<f32>;
var cell: vec2<f32>;
var f_1: vec2<f32>;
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
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var phi_6221_: f32;
var phi_6222_: f32;
var phi_1506_: bool;
let _e499 = given.uOwn[7i];
if (_e499 != 0f) {
let _e501 = (_e499 > 0f);
if _e501 {
phi_6221_ = (1.9f * _e499);
} else {
phi_6221_ = (0.9f * _e499);
}
let _e505 = phi_6221_;
let _e507 = (*size);
let _e509 = (_e507.xy * exp2(_e505));
(*size)[0u] = _e509.x;
(*size)[1u] = _e509.y;
let _e515 = (*b_1)[3u];
if _e501 {
phi_6222_ = (1.9f * _e499);
} else {
phi_6222_ = (0.9f * _e499);
}
let _e519 = phi_6222_;
(*b_1)[3u] = max(floor(((_e515 / exp2(_e519)) + 0.5f)), 3f);
}
let _e526 = (*p_6)[1u];
let _e528 = (*b_1)[1u];
let _e529 = (_e526 - _e528);
let _e530 = (*k_3);
let _e531 = f32(_e530);
let _e533 = (*p_6)[0u];
let _e535 = (*b_1)[0u];
let _e536 = csWide;
let _e538 = (_e533 - (_e535 * _e536));
let _e540 = (*b_1)[2u];
let _e544 = (_e540 * (1f + ((5f * _e529) * _e529)));
param_215 = _e529;
param_216 = _e531;
let _e545 = csBend_f((&param_215), (&param_216));
let _e547 = ((_e538 - _e545) / _e544);
let _e549 = (*b_1)[3u];
let _e551 = floor((_e547 * _e549));
let _e555 = fract(((_e551 * 0.618f) + (_e531 * 0.37f)));
let _e557 = given.uTime;
let _e560 = given.uTravel;
let _e568 = (*size)[0u];
let _e571 = (((_e529 - (((0.022f * _e557) + (0.02f * _e560)) * (0.75f + (0.5f * _e555)))) / _e568) + (_e555 * 17f));
let _e572 = floor(_e571);
param_217 = vec2<f32>((_e551 + (_e531 * 25f)), (_e572 - (floor((_e572 / 731f)) * 731f)));
let _e580 = hash22_f((&param_217));
rnd = _e580;
let _e581 = (*b_1)[3u];
let _e583 = (*size)[0u];
let _e584 = vec2<f32>((_e544 / _e581), _e583);
cell = _e584;
let _e586 = (*size)[1u];
let _e589 = given.uOwn[3i];
let _e594 = rnd[1u];
let _e596 = rnd[1u];
let _e601 = cell[0u];
let _e603 = cell[1u];
let _e606 = min(((_e586 * (1f + (0.35f * _e589))) * (0.3f + ((0.8f * _e594) * _e596))), (0.36f * min(_e601, _e603)));
let _e607 = (*b_1)[3u];
f_1 = (((vec2<f32>(((_e547 * _e607) - _e551), (_e571 - _e572)) - vec2<f32>(0.5f, 0.5f)) - ((_e580 - vec2<f32>(0.5f, 0.5f)) * (vec2<f32>(1f, 1f) - (vec2((2.6f * _e606)) / _e584)))) * _e584);
let _e622 = f_1[1u];
let _e623 = (_e529 - _e622);
let _e625 = f_1[0u];
let _e627 = (_e547 - (_e625 / _e544));
param_218 = _e623;
param_219 = _e531;
let _e628 = csBend_f((&param_218), (&param_219));
let _e630 = (*b_1)[2u];
f_1[0u] = ((_e538 - _e628) - ((_e627 * _e630) * (1f + ((5f * _e623) * _e623))));
let _e639 = given.uCue;
param_220 = (((_e623 - 0.1f) - (0.9f * (1f - _e639))) * 2.8f);
let _e644 = csHump_f((&param_220));
let _e645 = (_e644 * _e639);
let _e646 = (*hit);
param_221 = ((_e623 - (0.6f * (1f - _e646))) * 2.5f);
let _e651 = csHump_f((&param_221));
let _e652 = (*hit);
let _e653 = (_e651 * _e652);
let _e665 = given.uLevel;
let _e669 = given.uEnergy;
let _e672 = (*loud);
let _e674 = csAir;
let _e678 = csNow[3u];
let _e683 = csMany;
param_222 = 0.1f;
param_223 = 0f;
param_224 = _e623;
let _e692 = csS_f((&param_222), (&param_223), (&param_224));
let _e696 = rnd[0u];
let _e698 = rnd[1u];
let _e702 = fract((((_e696 * 7.3f) + (_e698 * 3.1f)) + 0.07f));
param_225 = (_e702 - 0.13f);
param_226 = (_e702 + 0.07f);
param_227 = (((((((((0.13f + (0.1f * _e665)) + (((1.5f + (0.7f * _e669)) * _e672) * _e674)) + (0.3f * _e678)) + (0.9f * _e645)) * _e683) * (0.6f + (0.5f * sin(((((_e623 * 13f) - (0.29f * _e557)) + (5f * _e627)) + (_e531 * 2f)))))) * (1f - ((0.75f * _e627) * _e627))) + (1.2f * _e653)) + (0.12f * _e692));
let _e705 = csS_f((&param_225), (&param_226), (&param_227));
param_228 = -0.025f;
param_229 = 0.02f;
param_230 = _e623;
let _e706 = csS_f((&param_228), (&param_229), (&param_230));
let _e711 = (_e606 * ((_e705 * _e706) * step(abs(_e627), 1f)));
let _e712 = (_e711 > 0f);
phi_1506_ = _e712;
if _e712 {
let _e713 = f_1;
let _e715 = csPx;
let _e717 = csPx;
phi_1506_ = (dot(_e713, _e713) < ((_e711 + _e715) * (_e711 + _e717)));
}
let _e722 = phi_1506_;
if _e722 {
let _e723 = f_1;
csAt = _e723;
csR = _e711;
let _e724 = (*k_3);
csWho = _e724;
csLook = _e580;
let _e726 = (*size)[2u];
csDeep = clamp((_e726 + (0.25f * _e623)), 0f, 1f);
let _e730 = (*loud);
let _e734 = given.uKeys;
param_231 = 0.9f;
param_232 = 0.95f;
let _e735 = rnd[0u];
param_233 = _e735;
let _e736 = csS_f((&param_231), (&param_232), (&param_233));
csGlow = (((((0.3f * _e730) * _e669) + ((_e734 * _e736) * 2f)) + (1.6f * _e653)) + (0.6f * _e645));
}
return;
}
fn csShade_f(base: ptr<function, vec3<f32>>, n_2: ptr<function, vec2<f32>>, deep_1: ptr<function, f32>) -> vec3<f32> {
let _e472 = csLit;
let _e473 = (*n_2);
let _e474 = csToLamp;
let _e480 = (*n_2);
let _e484 = (*base);
let _e485 = csMoonC;
let _e488 = csLampC;
let _e492 = csWater;
let _e496 = csWater;
let _e498 = (*deep_1);
return mix((_e484 * ((((_e485 * clamp((0.06f + dot(_e480, vec2<f32>(-0.45f, 0.85f))), 0f, 1f)) * 0.8f) + ((_e488 * (_e472 * clamp((0.35f + (0.75f * dot(_e473, _e474))), 0f, 1f))) * 1.3f)) + (_e492 * 0.35f))), (_e496 * 0.8f), vec3(_e498));
}
fn csMaze_f(q_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var phi_6255_: vec3<f32>;
var phi_6254_: i32;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
let _e473 = (*q_3)[1u];
let _e478 = (*q_3)[0u];
let _e483 = (*q_3);
(*q_3) = (_e483 + (vec2<f32>(sin(((_e473 * 1.7f) + 1f)), sin((_e478 * 1.9f))) * 0.35f));
phi_6255_ = vec3<f32>(0f, 0f, 0f);
phi_6254_ = 0i;
loop {
let _e486 = phi_6255_;
let _e488 = phi_6254_;
local_10 = _e486;
if (_e488 < 5i) {
let _e490 = (*q_3);
let _e492 = table_0[_e488];
let _e498 = ((dot(_e490, _e492) * 5f) + (f32((_e488 * _e488)) * 2.1f));
let _e503 = table_0[_e488];
let _e504 = (_e503 * -(sin(_e498)));
local_11 = (_e486 + vec3<f32>(cos(_e498), _e504.x, _e504.y));
continue;
} else {
break;
}
continuing {
let _e514 = local_11;
phi_6255_ = _e514;
phi_6254_ = (_e488 + 1i);
}
}
let _e511 = local_10;
return _e511;
}
fn csBrain_f(col_2: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, c_7: ptr<function, vec2<f32>>, R: ptr<function, f32>, grain: ptr<function, f32>, deep_2: ptr<function, f32>, k_4: ptr<function, i32>) -> vec3<f32> {
var param_234: i32;
var q_4: vec2<f32>;
var m_1: vec3<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec3<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var ib: vec2<f32>;
var h_4: vec2<f32>;
var param_243: vec2<f32>;
var wide: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: vec3<f32>;
var param_256: f32;
var param_257: f32;
var phi_6256_: f32;
let _e507 = given.uOwn[1i];
let _e509 = max(-(_e507), 0f);
let _e510 = max(_e507, 0f);
let _e511 = (*k_4);
param_234 = _e511;
let _e512 = csKind_f((&param_234));
let _e513 = (*R);
let _e517 = ((1f - (0.3f * _e509)) + (0.35f * _e510));
let _e521 = ((0.86f + (0.7f * _e509)) - (0.2f * _e510));
let _e524 = (*p_7);
let _e525 = (*c_7);
let _e527 = (*R);
let _e532 = (((_e524 - _e525) + vec2<f32>(0f, ((0.25f * _e527) * _e509))) / (vec2<f32>(_e517, _e521) * _e513));
q_4 = _e532;
let _e535 = q_4[0u];
let _e537 = (*R);
let _e543 = q_4[0u];
let _e546 = q_4[1u];
let _e551 = ((length(_e532) + (0.03f * sin(((_e535 * 7f) + (_e537 * 40f))))) + (0.02f * sin(((_e543 * 17f) + (_e546 * 5f)))));
if (_e551 > 1.05f) {
let _e553 = (*col_2);
return _e553;
}
let _e554 = (*grain);
let _e560 = (*R);
let _e563 = (((_e532 * _e554) * (1f + ((0.5f * _e551) * _e551))) + vec2((_e560 * 30f)));
param_235 = _e563;
let _e564 = csMaze_f((&param_235));
m_1 = _e564;
let _e565 = csPx;
let _e566 = (*deep_2);
let _e570 = (*R);
let _e571 = ((_e565 * (1f + (2f * _e566))) / _e570);
let _e573 = m_1[0u];
let _e575 = m_1[0u];
let _e578 = exp(((-(_e573) * _e575) * 2.3f));
let _e581 = ((_e551 - 1f) + (0.025f * _e578));
if (_e581 > _e571) {
let _e583 = (*col_2);
return _e583;
}
let _e585 = mix(vec3<f32>(0.42f, 0.18f, 0.13f), vec3<f32>(0.02f, 0.015f, 0.02f), vec3(_e578));
let _e586 = (*k_4);
let _e589 = given.uKind[_e586];
param_236 = (_e563 * 9f);
let _e598 = noise_f((&param_236));
let _e602 = (*col_2);
let _e607 = m_1[0u];
param_237 = (mix(_e585, (_e585 + ((_e589 * (1f - _e578)) * 0.2f)), vec3((0.7f * _e512))) * (0.8f + (0.4f * _e598)));
param_238 = ((_e532 * (0.8f + (0.35f * _e551))) - (((_e564.yz * _e607) * _e578) * 0.5f));
let _e612 = (*deep_2);
param_239 = _e612;
let _e613 = csShade_f((&param_237), (&param_238), (&param_239));
param_240 = _e571;
param_241 = -(_e571);
param_242 = _e581;
let _e615 = csS_f((&param_240), (&param_241), (&param_242));
(*col_2) = mix(_e602, _e613, vec3(_e615));
let _e618 = (_e563 * 1.6f);
let _e619 = floor(_e618);
ib = _e619;
param_243 = (_e619 + vec2<f32>(3f, 3f));
let _e621 = hash22_f((&param_243));
h_4 = _e621;
let _e628 = vec2<f32>(_e517, (_e521 * 1.1627907f));
wide = _e628;
let _e629 = (*R);
let _e630 = (*grain);
let _e632 = (_e629 / (_e630 * 1.6f));
let _e634 = wide[0u];
let _e636 = wide[1u];
let _e641 = ib[0u];
let _e643 = (*R);
let _e648 = ib[1u];
let _e653 = h_4[0u];
param_244 = -0.4f;
param_245 = 0.5f;
param_246 = (((sin(((_e641 * 0.7f) + (_e643 * 9f))) * sin((_e648 * 0.9f))) + (0.7f * _e653)) - 0.3f);
let _e657 = csS_f((&param_244), (&param_245), (&param_246));
param_247 = 1f;
param_248 = 0.8f;
param_249 = _e551;
let _e662 = csS_f((&param_247), (&param_248), (&param_249));
let _e667 = (*k_4);
let _e670 = given.uKind[_e667];
param_250 = _e670;
let _e672 = h_4[1u];
param_251 = _e672;
let _e673 = csPearl_f((&param_250), (&param_251));
let _e675 = (*k_4);
if (_e675 == 4i) {
let _e678 = given.uHits;
phi_6256_ = (_e678 * 1.6f);
} else {
phi_6256_ = 0f;
}
let _e681 = phi_6256_;
let _e683 = (*col_2);
param_252 = _e683;
param_253 = (((((_e618 - _e619) - vec2<f32>(0.5f, 0.5f)) - ((_e621 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e632) * _e628);
param_254 = (((((0.27f * min(_e634, min(_e636, 1f))) * _e657) * (1f - (0.35f * _e512))) * _e662) * _e632);
param_255 = _e673;
let _e684 = (*deep_2);
param_256 = _e684;
param_257 = ((0.15f * _e512) + _e681);
let _e685 = csBead_f((&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257));
return _e685;
}
fn csTree_f(q_5: ptr<function, vec2<f32>>, h_5: ptr<function, vec2<f32>>, n_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var phi_6241_: mat2x2<f32>;
var phi_6238_: f32;
var phi_6233_: f32;
var phi_6230_: f32;
var phi_6227_: f32;
var phi_6224_: i32;
var phi_1577_: bool;
var phi_1587_: bool;
var phi_6252_: f32;
var phi_6250_: f32;
var phi_6253_: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: mat2x2<f32>;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
let _e473 = (*h_5)[1u];
let _e475 = (0.25f + (0.06f * _e473));
(*n_3) = vec2<f32>(0f, 0f);
phi_6241_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_6238_ = 1f;
phi_6233_ = 9f;
phi_6230_ = 0f;
phi_6227_ = 9f;
phi_6224_ = 0i;
loop {
let _e477 = phi_6241_;
let _e479 = phi_6238_;
let _e481 = phi_6233_;
let _e483 = phi_6230_;
let _e485 = phi_6227_;
let _e487 = phi_6224_;
local_12 = _e483;
local_13 = _e485;
local_14 = _e481;
let _e488 = (_e487 < 6i);
phi_1577_ = _e488;
if _e488 {
let _e490 = given.uVar;
phi_1577_ = (_e490 < 0.5f);
}
let _e493 = phi_1577_;
phi_1587_ = _e493;
if _e493 {
let _e494 = (*q_5);
let _e496 = (*q_5);
phi_1587_ = (dot((_e494 - vec2<f32>(0f, 0.4f)), (_e496 - vec2<f32>(0f, 0.4f))) < 0.6f);
}
let _e501 = phi_1587_;
if _e501 {
let _e503 = (*q_5)[1u];
let _e505 = clamp((_e503 / _e475), 0f, 1f);
let _e507 = (*h_5)[0u];
let _e509 = f32(_e487);
let _e513 = (fract(((_e507 * 7.7f) + (_e509 * 0.43f))) - 0.5f);
let _e515 = (*q_5)[0u];
let _e516 = (*q_5)[1u];
let _e519 = vec2<f32>(_e515, (_e516 - (_e505 * _e475)));
let _e524 = (((length(_e519) - 0.042f) + (0.013f * _e505)) / _e479);
phi_6252_ = _e483;
phi_6250_ = _e485;
if (_e524 < _e485) {
(*n_3) = ((_e519 * _e477) * 24f);
phi_6252_ = (_e509 + _e505);
phi_6250_ = _e524;
}
let _e530 = phi_6252_;
let _e532 = phi_6250_;
local_18 = _e530;
local_19 = _e532;
phi_6253_ = _e481;
if (_e487 > 2i) {
let _e534 = (*q_5)[0u];
let _e537 = (*q_5)[1u];
phi_6253_ = min(_e481, (length(vec2<f32>((abs(_e534) - 0.04f), (abs((_e537 - (0.6f * _e475))) - 0.03f))) / _e479));
}
let _e547 = phi_6253_;
let _e548 = (*q_5)[0u];
let _e550 = (_e548 + (0.08f * _e513));
let _e551 = csTurn;
let _e558 = csTurn;
let _e562 = (*q_5)[1u];
(*q_5) = ((_e558 * 1.22f) * vec2<f32>((abs(_e550) - 0.015f), (_e562 - (_e475 * (0.8f + (0.3f * _e513))))));
local_15 = ((_e551 * mat2x2<f32>(vec2<f32>(select(1f, -1f, (_e550 < 0f)), 0f), vec2<f32>(0f, 1f))) * _e477);
local_16 = (_e479 * 1.22f);
local_17 = _e547;
continue;
} else {
break;
}
continuing {
let _e581 = local_15;
phi_6241_ = _e581;
let _e584 = local_16;
phi_6238_ = _e584;
let _e587 = local_17;
phi_6233_ = _e587;
let _e590 = local_18;
phi_6230_ = _e590;
let _e593 = local_19;
phi_6227_ = _e593;
phi_6224_ = (_e487 + 1i);
}
}
let _e572 = local_12;
let _e575 = local_13;
let _e577 = local_14;
return vec3<f32>(_e575, (_e572 * 0.16666667f), _e577);
}
fn csStag_f(col_3: ptr<function, vec3<f32>>, p_8: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, H: ptr<function, f32>, h_6: ptr<function, vec2<f32>>, lean: ptr<function, f32>, deep_3: ptr<function, f32>, k_5: ptr<function, i32>) -> vec3<f32> {
var q_6: vec2<f32>;
var param_258: f32;
var param_259: i32;
var t_1: vec3<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: vec3<f32>;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
let _e501 = (*p_8);
let _e502 = (*foot);
let _e504 = (*H);
q_6 = ((_e501 - _e502) / vec2(_e504));
let _e507 = (*lean);
param_258 = _e507;
let _e508 = rot_f((&param_258));
let _e509 = q_6;
let _e510 = csSurge;
let _e513 = q_6[1u];
let _e515 = q_6[1u];
q_6 = (_e508 * (_e509 + vec2<f32>((((_e510 * 0.15f) * _e513) * _e515), 0f)));
let _e520 = csPx;
let _e521 = (*deep_3);
let _e525 = (*H);
let _e526 = ((_e520 * (1f + (1.5f * _e521))) / _e525);
let _e527 = (*k_5);
param_259 = _e527;
let _e528 = csKind_f((&param_259));
let _e529 = q_6;
param_260 = _e529;
let _e530 = (*h_6);
param_261 = _e530;
let _e531 = csTree_f((&param_260), (&param_261), (&param_262));
let _e532 = param_262;
t_1 = _e531;
let _e534 = t_1[0u];
if (_e534 < _e526) {
param_263 = 0.6f;
param_264 = 1f;
let _e537 = t_1[1u];
param_265 = _e537;
let _e538 = csS_f((&param_263), (&param_264), (&param_265));
let _e542 = q_6[0u];
let _e543 = q_6[1u];
let _e549 = (mix(vec3<f32>(0.16f, 0.1f, 0.08f), vec3<f32>(0.95f, 0.75f, 0.62f), vec3(_e538)) * (1f + (0.25f * sin(((_e542 + _e543) * 150f)))));
let _e551 = (*k_5);
let _e554 = given.uKind[_e551];
let _e558 = t_1[1u];
let _e562 = (*col_3);
param_266 = mix(_e549, ((_e549 * 0.4f) + (_e554 * 0.4f)), vec3(((0.5f * _e528) * _e558)));
param_267 = (_e532 * _e508);
let _e564 = (*deep_3);
param_268 = _e564;
let _e565 = csShade_f((&param_266), (&param_267), (&param_268));
param_269 = _e526;
param_270 = -(_e526);
let _e567 = t_1[0u];
param_271 = _e567;
let _e568 = csS_f((&param_269), (&param_270), (&param_271));
(*col_3) = mix(_e562, _e565, vec3(_e568));
}
let _e572 = q_6[0u];
let _e574 = q_6[1u];
let _e578 = (*h_6)[0u];
param_272 = -0.2f;
param_273 = 0.6f;
param_274 = sin((((_e572 * 9f) - (_e574 * 11f)) + (_e578 * 20f)));
let _e582 = csS_f((&param_272), (&param_273), (&param_274));
let _e586 = ((0.012f * _e582) * (1f - (0.4f * _e528)));
let _e588 = t_1[2u];
if (_e588 > (_e586 + _e526)) {
let _e591 = (*col_3);
return _e591;
}
let _e592 = max(_e586, 0.0001f);
let _e593 = (*col_3);
let _e594 = (*k_5);
let _e597 = given.uKind[_e594];
param_275 = _e597;
param_276 = 0.5f;
let _e598 = csPearl_f((&param_275), (&param_276));
let _e599 = csMoonC;
let _e601 = csLampC;
let _e602 = csLit;
let _e607 = t_1[2u];
let _e612 = csWater;
let _e613 = (*deep_3);
param_277 = (_e592 + _e526);
param_278 = (_e592 - _e526);
let _e618 = t_1[2u];
param_279 = _e618;
let _e619 = csS_f((&param_277), (&param_278), (&param_279));
return mix(_e593, mix(((_e598 * (((_e599 * 0.4f) + (_e601 * _e602)) + vec3<f32>(0.1f, 0.1f, 0.1f))) * (1.4f - ((0.9f * _e607) / _e592))), _e612, vec3(_e613)), vec3((_e619 * clamp(((_e592 * 250f) - 0.1f), 0f, 1f))));
}
fn csPlates_f(col_4: ptr<function, vec3<f32>>, p_9: ptr<function, vec2<f32>>, foot_1: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, deep_4: ptr<function, f32>, k_6: ptr<function, i32>) -> vec3<f32> {
var param_280: i32;
var c_8: vec2<f32>;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: vec3<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: f32;
var param_301: f32;
var phi_2351_: bool;
var phi_6257_: i32;
var phi_2445_: bool;
let _e499 = (*p_9)[0u];
let _e501 = (*foot_1)[0u];
let _e504 = (*R_1);
let _e506 = (abs((_e499 - _e501)) > (_e504 * 1.6f));
phi_2351_ = _e506;
if !(_e506) {
let _e509 = (*p_9)[1u];
let _e511 = (*foot_1)[1u];
let _e512 = (*R_1);
phi_2351_ = (_e509 > (_e511 + (_e512 * 1.3f)));
}
let _e517 = phi_2351_;
if _e517 {
let _e518 = (*col_4);
return _e518;
}
let _e519 = csPx;
let _e520 = (*deep_4);
let _e523 = (_e519 * (1f + (3f * _e520)));
let _e524 = (*k_6);
param_280 = _e524;
let _e525 = csKind_f((&param_280));
phi_6257_ = 0i;
loop {
let _e527 = phi_6257_;
if (_e527 < 3i) {
let _e529 = f32(_e527);
let _e530 = (*R_1);
let _e536 = given.uOwn[1i];
let _e539 = ((_e530 * (1.1f - (0.23f * _e529))) * (1f + (0.2f * _e536)));
let _e540 = (*p_9);
let _e541 = (*foot_1);
let _e543 = (*R_1);
c_8 = ((_e540 - _e541) - (vec2<f32>((0.3f * sin(((_e529 * 2.3f) + 0.4f))), ((0.3f + (0.36f * _e529)) - ((0.1f * _e529) * max(_e536, 0f)))) * _e543));
let _e558 = c_8[0u];
let _e559 = (_e558 / _e539);
let _e562 = max((1f - (_e559 * _e559)), 0f);
let _e563 = (*R_1);
let _e569 = (((_e563 * 0.07f) * _e559) * sin(((_e529 * 5f) + 0.6f)));
let _e570 = abs(_e559);
let _e571 = (_e570 > 1.1f);
phi_2445_ = _e571;
if !(_e571) {
let _e574 = c_8[1u];
let _e576 = (*R_1);
phi_2445_ = (abs(_e574) > (0.36f * _e576));
}
let _e580 = phi_2445_;
if _e580 {
continue;
}
let _e581 = (*p_9)[0u];
let _e583 = (*p_9)[0u];
let _e592 = (*p_9)[0u];
let _e598 = (*p_9)[0u];
let _e603 = ((0.5f + ((0.3f * sin(((_e581 * 340f) + (5f * sin(((_e583 * 61f) + (_e529 * 2f))))))) * sin(((_e592 * 97f) + _e529)))) + (0.2f * sin(((_e598 * 150f) + _e529))));
let _e605 = c_8[1u];
let _e607 = (*R_1);
let _e615 = ((_e605 - _e569) - (_e607 * (((0.05f * _e559) * _e559) + ((0.075f * _e603) * sqrt(_e562)))));
let _e616 = (*R_1);
let _e623 = c_8[1u];
let _e628 = max(max(_e615, ((_e569 - (_e616 * (0.03f + (((0.24f * _e562) * _e562) * _e562)))) - _e623)), ((_e570 - 1f) * _e539));
if (_e628 < _e523) {
let _e630 = (*R_1);
param_281 = (-0.07f * _e630);
param_282 = 0f;
param_283 = _e615;
let _e632 = csS_f((&param_281), (&param_282), (&param_283));
let _e637 = mix(vec3<f32>(0.04f, 0.035f, 0.045f), vec3<f32>(0.34f, 0.27f, 0.24f), vec3((_e632 * (0.4f + (0.6f * _e603)))));
let _e639 = (*k_6);
let _e642 = given.uKind[_e639];
let _e649 = (*col_4);
param_284 = mix(_e637, ((_e637 * 0.5f) + ((_e642 * 0.35f) * _e632)), vec3((0.6f * _e525)));
param_285 = vec2<f32>(0f, ((1.5f * _e632) - 0.5f));
let _e653 = (*deep_4);
param_286 = _e653;
let _e654 = csShade_f((&param_284), (&param_285), (&param_286));
param_287 = _e523;
param_288 = -(_e523);
param_289 = _e628;
let _e656 = csS_f((&param_287), (&param_288), (&param_289));
(*col_4) = mix(_e649, _e654, vec3(_e656));
}
let _e659 = (_e559 * 26f);
let _e660 = floor(_e659);
param_290 = (_e660 + (_e529 * 31f));
let _e663 = hash11_f((&param_290));
param_291 = 0.1f;
param_292 = 0.5f;
param_293 = _e663;
let _e672 = csS_f((&param_291), (&param_292), (&param_293));
let _e678 = (*k_6);
let _e681 = given.uKind[_e678];
param_294 = _e681;
param_295 = _e663;
let _e682 = csPearl_f((&param_294), (&param_295));
let _e684 = (*col_4);
param_296 = _e684;
param_297 = vec2<f32>((((((_e659 - _e660) - 0.25f) - (0.5f * _e663)) * _e539) * 0.03846154f), (_e615 - 0.004f));
param_298 = ((0.005f * _e672) * step(abs((_e660 + 0.5f)), 24f));
param_299 = _e682;
let _e685 = (*deep_4);
param_300 = _e685;
param_301 = (0.2f * _e525);
let _e686 = csBead_f((&param_296), (&param_297), (&param_298), (&param_299), (&param_300), (&param_301));
(*col_4) = _e686;
continue;
} else {
break;
}
continuing {
phi_6257_ = (_e527 + 1i);
}
}
let _e688 = (*col_4);
return _e688;
}
fn csSeg_f(p_10: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, r1_: ptr<function, f32>) -> f32 {
let _e474 = (*b_2);
let _e475 = (*a_2);
let _e476 = (_e474 - _e475);
let _e477 = (*p_10);
let _e478 = (*a_2);
let _e483 = clamp((dot((_e477 - _e478), _e476) / dot(_e476, _e476)), 0f, 1f);
let _e484 = (*p_10);
let _e485 = (*a_2);
let _e490 = (*r0_);
let _e491 = (*r1_);
return (length(((_e484 - _e485) - (_e476 * _e483))) - mix(_e490, _e491, _e483));
}
fn csDiver_f(col_5: ptr<function, vec3<f32>>, p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_302: vec2<f32>;
var param_303: vec2<f32>;
var param_304: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: vec2<f32>;
var param_313: vec2<f32>;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
let _e492 = (*p_11);
let _e493 = csLamp;
let _e494 = (_e492 - _e493);
let _e495 = dot(_e494, _e494);
let _e497 = given.uTime;
let _e499 = sin((_e497 * 0.8f));
if (_e495 > 0.04f) {
let _e502 = (*col_5);
return _e502;
}
param_302 = _e494;
param_303 = vec2<f32>(0.018f, 0.012f);
param_304 = vec2<f32>(0.06f, 0.028f);
param_305 = 0.009f;
param_306 = 0.008f;
let _e503 = csSeg_f((&param_302), (&param_303), (&param_304), (&param_305), (&param_306));
let _e508 = (_e499 * 0.012f);
param_307 = _e494;
param_308 = vec2<f32>(0.06f, 0.028f);
param_309 = vec2<f32>(0.128f, (0.037f + _e508));
param_310 = 0.006f;
param_311 = 0.003f;
let _e511 = csSeg_f((&param_307), (&param_308), (&param_309), (&param_310), (&param_311));
param_312 = _e494;
param_313 = vec2<f32>(0.06f, 0.026f);
param_314 = vec2<f32>(0.128f, (0.016f - _e508));
param_315 = 0.006f;
param_316 = 0.003f;
let _e515 = csSeg_f((&param_312), (&param_313), (&param_314), (&param_315), (&param_316));
let _e517 = csLampC;
let _e523 = (*col_5);
(*col_5) = (_e523 + ((_e517 * 0.05f) * exp((_e495 * -160f))));
let _e525 = (*col_5);
let _e526 = csWater;
let _e528 = csPx;
let _e530 = csPx;
param_317 = _e530;
param_318 = -(_e528);
param_319 = min(min(min(_e503, (length((_e494 - vec2<f32>(0.011f, 0.018f))) - 0.0075f)), _e511), _e515);
let _e531 = csS_f((&param_317), (&param_318), (&param_319));
(*col_5) = mix(_e525, (_e526 * 0.15f), vec3(_e531));
let _e534 = (*col_5);
let _e535 = csLampC;
param_320 = 0.006f;
param_321 = 0.002f;
param_322 = sqrt(_e495);
let _e537 = csS_f((&param_320), (&param_321), (&param_322));
return (_e534 + (_e535 * (_e537 + (0.00003f / (_e495 + 0.0002f)))));
}
fn csRidge_f(col_6: ptr<function, vec3<f32>>, p_12: ptr<function, vec2<f32>>, y0_: ptr<function, f32>, slope: ptr<function, f32>, seed: ptr<function, f32>, deep_5: ptr<function, f32>) -> vec3<f32> {
var param_323: f32;
var param_324: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: f32;
var param_330: f32;
var phi_6261_: f32;
let _e483 = (*y0_);
let _e484 = (*slope);
let _e486 = (*p_12)[0u];
let _e488 = (_e483 + (_e484 * _e486));
let _e490 = (*p_12)[1u];
if (_e490 > (_e488 + 0.36f)) {
let _e493 = (*col_6);
return _e493;
}
let _e494 = (*p_12)[1u];
phi_6261_ = -1f;
if (_e494 > (_e488 - 0.06f)) {
let _e497 = (*p_12)[0u];
let _e498 = (*seed);
let _e501 = (*seed);
let _e503 = ((_e497 * (3f + _e498)) + (_e501 * 7f));
let _e504 = floor(_e503);
let _e505 = (*seed);
param_323 = (_e504 + _e505);
let _e507 = hash11_f((&param_323));
let _e512 = (((_e503 - _e504) - 0.5f) - (0.2f * (_e507 - 0.5f)));
let _e520 = (*deep_5);
let _e524 = given.uOwn[1i];
let _e530 = (*p_12)[1u];
let _e532 = (*deep_5);
let _e534 = (*p_12)[0u];
let _e536 = (*seed);
let _e543 = (*p_12)[0u];
let _e545 = (*seed);
param_324 = vec2<f32>((_e543 * 19f), _e545);
let _e547 = noise_f((&param_324));
let _e550 = (*p_12)[0u];
let _e552 = (*p_12)[0u];
phi_6261_ = (((((_e530 - _e488) - ((0.035f * _e532) * (1f + sin(((_e534 * 7f) + (_e536 * 3f)))))) - (0.06f * _e547)) - (0.006f * sin(((_e550 * 83f) + (2f * sin((_e552 * 31f))))))) - ((((sqrt(max((0.16f - (_e512 * _e512)), 0f)) * (0.25f + _e507)) * 0.3f) * _e520) * (1f + (0.8f * max(-(_e524), 0f)))));
}
let _e562 = phi_6261_;
let _e563 = csMoonC;
param_325 = -0.03f;
param_326 = 0f;
param_327 = _e562;
let _e564 = csS_f((&param_325), (&param_326), (&param_327));
let _e568 = csWater;
let _e570 = (*deep_5);
let _e573 = (*col_6);
let _e574 = csPx;
let _e575 = (*deep_5);
param_328 = 1f;
param_329 = -1f;
param_330 = (_e562 / (_e574 + (0.012f * _e575)));
let _e579 = csS_f((&param_328), (&param_329), (&param_330));
return mix(_e573, mix((_e563 * (0.012f + (0.04f * _e564))), (_e568 * 0.75f), vec3(_e570)), vec3(_e579));
}
fn csSea_f(p_13: ptr<function, vec2<f32>>, top: ptr<function, f32>) -> vec3<f32> {
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: vec2<f32>;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var phi_6218_: vec3<f32>;
var phi_6219_: vec3<f32>;
let _e490 = (*p_13);
let _e491 = csMoon;
let _e492 = (_e490 - _e491);
let _e493 = (_e492 * vec2<f32>(0.75f, 1f));
let _e494 = dot(_e493, _e493);
let _e496 = (*p_13)[1u];
let _e497 = (*top);
let _e498 = (_e496 - _e497);
let _e499 = csWater;
param_331 = -0.5f;
param_332 = 0.5f;
let _e500 = (*p_13)[1u];
param_333 = _e500;
let _e501 = csS_f((&param_331), (&param_332), (&param_333));
let _e505 = csMoonC;
let _e515 = ((_e499 * (0.25f + (0.75f * _e501))) + (_e505 * ((0.1f * exp((_e494 * -2.6f))) + (0.22f * exp((_e494 * -10f))))));
phi_6218_ = _e515;
if (_e494 < 1.4f) {
let _e518 = (*p_13)[0u];
let _e520 = csMoon[0u];
let _e524 = csMoon[1u];
let _e526 = (*p_13)[1u];
let _e529 = (((_e518 - _e520) + 0.06f) / max(((_e524 + 0.62f) - _e526), 0.05f));
let _e532 = given.uTime;
param_334 = vec2<f32>((_e529 * 11f), (_e532 * 0.05f));
let _e535 = noise_f((&param_334));
let _e548 = csMoonC;
param_335 = 0.4f;
param_336 = 0.95f;
param_337 = (((0.72f * _e535) + 0.14f) + (0.14f * sin(((_e529 * 47f) + (3f * sin(((_e529 * 9f) + (_e532 * 0.06f))))))));
let _e549 = csS_f((&param_335), (&param_336), (&param_337));
let _e556 = given.uPad;
param_338 = -0.5f;
param_339 = 0.3f;
let _e560 = (*p_13)[1u];
param_340 = _e560;
let _e561 = csS_f((&param_338), (&param_339), (&param_340));
phi_6218_ = (_e515 + ((((_e548 * _e549) * (exp((_e494 * -2.4f)) - 0.034f)) * (0.1f + (0.16f * _e556))) * _e561));
}
let _e565 = phi_6218_;
phi_6219_ = _e565;
if (_e498 > 0f) {
let _e567 = (_e498 + 0.012f);
let _e570 = (*p_13)[0u];
let _e574 = vec2<f32>(((_e570 * (0.16f / _e567)) * 4f), (0.704f / _e567));
let _e577 = given.uOwn[4i];
let _e583 = given.uTime;
param_341 = ((_e574 * 0.7f) + vec2<f32>((_e583 * 0.1f), 0f));
let _e587 = noise_f((&param_341));
let _e591 = (_e574 + vec2(((0.7f + (0.5f * max(_e577, 0f))) * (_e587 - 0.5f))));
param_342 = ((_e591 * vec2<f32>(1.3f, 1.9f)) + vec2<f32>((_e583 * 0.12f), (_e583 * 0.09f)));
let _e597 = noise_f((&param_342));
param_343 = ((_e591 * vec2<f32>(3.1f, 4.3f)) - vec2<f32>((_e583 * 0.13f), (_e583 * 0.06f)));
let _e603 = noise_f((&param_343));
let _e605 = (0.7f * _e603);
let _e611 = clamp((1f - (abs((((_e597 * 1.3f) + _e605) - 1f)) * 1.7f)), 0f, 1f);
let _e612 = (_e492 * vec2<f32>(0.9f, 1.5f));
let _e613 = dot(_e612, _e612);
let _e616 = exp((_e613 * -9f));
let _e619 = csMoonC;
param_344 = 0.5f;
param_345 = 0.75f;
param_346 = ((_e597 * 0.6f) + (_e603 * 0.4f));
let _e633 = csS_f((&param_344), (&param_345), (&param_346));
param_347 = 0.75f;
param_348 = 1.2f;
param_349 = (((_e616 + _e605) + (0.4f * _e597)) - 0.35f);
let _e640 = csS_f((&param_347), (&param_348), (&param_349));
phi_6219_ = (_e565 + ((_e619 * exp((-0.08f / _e567))) * (((((_e611 * (_e611 * _e611)) * (0.16f + (2f * _e616))) + (0.1f * _e597)) + ((0.8f * _e616) * _e633)) + (2.2f * _e640))));
}
let _e646 = phi_6219_;
return _e646;
}
fn csReef_f(p_14: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: f32;
var pl: vec2<f32>;
var th: vec2<f32>;
var bo: vec2<f32>;
var br: vec2<f32>;
var st: vec2<f32>;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: vec3<f32>;
var param_363: vec2<f32>;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: vec3<f32>;
var param_369: vec2<f32>;
var param_370: vec3<f32>;
var param_371: vec2<f32>;
var param_372: vec2<f32>;
var param_373: f32;
var param_374: f32;
var param_375: i32;
var param_376: vec3<f32>;
var param_377: vec2<f32>;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: vec2<f32>;
var param_381: f32;
var param_382: f32;
var param_383: i32;
var param_384: vec3<f32>;
var param_385: vec2<f32>;
var param_386: vec2<f32>;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: i32;
var param_391: vec3<f32>;
var param_392: vec2<f32>;
var param_393: vec2<f32>;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: i32;
var param_398: vec3<f32>;
var param_399: vec2<f32>;
var param_400: vec2<f32>;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: i32;
var param_405: vec3<f32>;
var param_406: vec2<f32>;
var param_407: vec2<f32>;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: i32;
var param_412: vec3<f32>;
var param_413: vec2<f32>;
var param_414: vec2<f32>;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: i32;
var param_419: vec3<f32>;
var param_420: vec2<f32>;
var param_421: vec2<f32>;
var param_422: f32;
var param_423: vec2<f32>;
var param_424: f32;
var param_425: f32;
var param_426: i32;
var param_427: vec3<f32>;
var param_428: vec2<f32>;
var param_429: vec2<f32>;
var param_430: f32;
var param_431: vec2<f32>;
var param_432: f32;
var param_433: f32;
var param_434: i32;
var param_435: vec3<f32>;
var param_436: vec2<f32>;
var param_437: vec2<f32>;
var param_438: f32;
var param_439: vec2<f32>;
var param_440: f32;
var param_441: f32;
var param_442: i32;
var param_443: vec3<f32>;
var param_444: vec2<f32>;
var param_445: f32;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: vec2<f32>;
var param_450: f32;
var param_451: vec2<f32>;
var param_452: i32;
var param_453: vec4<f32>;
var param_454: vec3<f32>;
var param_455: f32;
var param_456: f32;
var param_457: vec2<f32>;
var param_458: i32;
var param_459: vec4<f32>;
var param_460: vec3<f32>;
var param_461: f32;
var param_462: f32;
var param_463: vec2<f32>;
var param_464: i32;
var param_465: vec4<f32>;
var param_466: vec3<f32>;
var param_467: f32;
var param_468: f32;
var param_469: vec2<f32>;
var param_470: i32;
var param_471: vec4<f32>;
var param_472: vec3<f32>;
var param_473: f32;
var param_474: f32;
var param_475: vec2<f32>;
var param_476: i32;
var param_477: vec4<f32>;
var param_478: vec3<f32>;
var param_479: f32;
var param_480: f32;
var param_481: vec3<f32>;
var param_482: f32;
var param_483: vec3<f32>;
var param_484: vec2<f32>;
var param_485: f32;
var param_486: vec3<f32>;
var param_487: f32;
var param_488: f32;
var phi_6263_: vec3<f32>;
var phi_6262_: f32;
var local_20: vec3<f32>;
var phi_6264_: vec3<f32>;
var phi_6265_: vec3<f32>;
var phi_6266_: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
let _e616 = given.uOwn[2i];
let _e619 = given.uOwn[4i];
let _e622 = given.uOwn[0i];
let _e623 = max(_e622, 0f);
let _e625 = max(-(_e622), 0f);
let _e626 = csWide;
let _e627 = (-0.16f * _e616);
let _e629 = given.uLow;
csSurge = ((0.012f + (0.03f * _e629)) * (1f + (0.8f * _e619)));
let _e635 = (-0.52f * _e626);
csMoon = vec2<f32>(_e635, 0.45f);
csLamp = vec2<f32>((0.42f * _e626), (-0.02f - (0.12f * _e616)));
let _e642 = given.uTone;
let _e647 = given.uPad;
let _e649 = (0.55f + (0.5f * _e647));
let _e652 = (1f - (0.85f * _e625));
csMoonC = ((mix(vec3<f32>(0.36f, 0.62f, 0.8f), vec3<f32>(0.62f, 0.7f, 0.85f), vec3((0.3f * _e642))) * _e649) * _e652);
let _e654 = csMoonC;
let _e655 = vec3(_e623);
csMoonC = mix(_e654, vec3<f32>(0.85f, 1.25f, 1.1f), _e655);
csWater = (mix(vec3<f32>(0.006f, 0.026f, 0.06f), vec3<f32>(0.05f, 0.42f, 0.46f), _e655) * (1f - (0.75f * _e625)));
let _e661 = csWater;
let _e663 = (1f - (0.6f * _e625));
csWater = mix(_e661, (vec3<f32>(0.045f, 0.1f, 0.07f) * (_e663 + (2f * _e623))), vec3((0.75f * max(_e619, 0f))));
let _e671 = csWater;
let _e676 = given.uOwn[5i];
csWater = mix(_e671, (mix(vec3<f32>(0.04f, 0.045f, 0.055f), vec3<f32>(0.4f, 0.4f, 0.43f), _e655) * _e663), vec3((0.85f * max(-(_e676), 0f))));
let _e682 = csWater;
let _e684 = csWater[2u];
csWater = mix(_e682, (vec3<f32>(0.5f, 0.2f, 0.5f) * _e684), vec3((0.8f * max(_e676, 0f))));
let _e692 = given.uOwn[6i];
let _e693 = abs(_e692);
let _e696 = given.uOwn[7i];
let _e697 = abs(_e696);
if ((_e693 + _e697) > 0f) {
let _e700 = csWater;
let _e703 = given.uKind[0i];
let _e711 = max(max(_e693, _e697), 0f);
csWater = mix(_e700, (((_e703 * _e703) * mix(0.12f, 0.62f, _e623)) * (1f - (0.7f * _e625))), vec3((0.8f * _e711)));
let _e715 = csMoonC;
let _e718 = given.uKind[1i];
csMoonC = mix(_e715, (((((_e718 * 0.9f) + vec3<f32>(0.12f, 0.12f, 0.12f)) * mix(0.75f, 1.25f, _e623)) * _e649) * _e652), vec3((0.7f * _e711)));
}
let _e732 = given.uMic;
csLampC = ((mix(vec3<f32>(1.5f, 0.8f, 0.36f), vec3<f32>(1.3f, 1.15f, 0.9f), vec3((_e642 * _e642))) * ((0.8f + (0.8f * _e732)) + (0.8f * _e625))) * (1f - (0.5f * _e623)));
let _e741 = csLamp;
let _e742 = (*p_14);
let _e743 = (_e741 - _e742);
let _e745 = (length(_e743) + 0.001f);
csToLamp = (_e743 / vec2(_e745));
let _e748 = csToLamp;
param_350 = 0.25f;
param_351 = 1f;
param_352 = dot(_e748, vec2<f32>(0.78f, 0.626f));
let _e750 = csS_f((&param_350), (&param_351), (&param_352));
let _e751 = (_e745 * _e745);
csLit = ((_e750 / (0.35f + (_e751 * 14f))) + (0.012f / (0.02f + (_e751 * 10f))));
let _e761 = given.uOwn[1i];
param_353 = (-0.42f - (0.14f * _e761));
let _e764 = rot_f((&param_353));
csTurn = _e764;
let _e766 = given.uSpace;
let _e770 = ((0.12f * (_e766 - 0.5f)) + (0.15f * _e619));
let _e773 = (*p_14);
param_354 = _e773;
param_355 = (0.2f - (0.22f * _e616));
let _e774 = csSea_f((&param_354), (&param_355));
let _e775 = csLampC;
let _e776 = csLit;
let _e780 = max(_e692, 0f);
let _e782 = max(-(_e692), 0f);
let _e784 = (*p_14)[0u];
let _e786 = (*p_14)[1u];
let _e788 = vec2<f32>(_e784, (_e786 - _e627));
let _e789 = (-0.36f + _e627);
pl = vec2<f32>(_e635, _e789);
th = vec2<f32>((-0.14f * _e626), (-0.4f + _e627));
bo = vec2<f32>((0.2f * _e626), _e789);
br = vec2<f32>((-0.32f * _e626), (-0.6f + _e627));
st = vec2<f32>((0.62f * _e626), (-0.58f + _e627));
let _e805 = pl[1u];
pl[1u] = (_e805 - (0.6f * (_e780 + _e782)));
let _e809 = th[1u];
th[1u] = (_e809 - (0.4f * _e782));
let _e815 = bo[1u];
bo[1u] = (_e815 - ((0.5f * _e780) - (0.02f * _e782)));
let _e819 = br[1u];
br[1u] = (_e819 - (0.6f * _e780));
let _e823 = st[1u];
st[1u] = (_e823 - (0.25f * _e782));
param_356 = (_e774 + ((_e775 * _e776) * 0.03f));
param_357 = _e788;
param_358 = -0.12f;
param_359 = 0.16f;
param_360 = 1f;
param_361 = (0.82f - _e770);
let _e826 = csRidge_f((&param_356), (&param_357), (&param_358), (&param_359), (&param_360), (&param_361));
param_362 = _e826;
param_363 = _e788;
param_364 = -0.2f;
param_365 = 0.2f;
param_366 = 2f;
param_367 = (0.6f - _e770);
let _e828 = csRidge_f((&param_362), (&param_363), (&param_364), (&param_365), (&param_366), (&param_367));
param_368 = _e828;
let _e829 = (*p_14);
param_369 = _e829;
let _e830 = csDiver_f((&param_368), (&param_369));
let _e831 = (0.3f - _e770);
param_370 = _e830;
let _e832 = (*p_14);
param_371 = _e832;
let _e833 = pl;
param_372 = _e833;
param_373 = 0.24f;
param_374 = _e831;
param_375 = 1i;
let _e834 = csPlates_f((&param_370), (&param_371), (&param_372), (&param_373), (&param_374), (&param_375));
phi_6263_ = _e834;
phi_6262_ = 0f;
loop {
let _e836 = phi_6263_;
let _e838 = phi_6262_;
local_20 = _e836;
local_22 = _e836;
if (_e838 < 3f) {
let _e840 = th;
let _e841 = (_e838 - 1f);
param_376 = _e836;
let _e862 = (*p_14);
param_377 = _e862;
param_378 = (_e840 + vec2<f32>(((0.13f * _e841) * (1f + (1.3f * _e780))), (-0.02f * _e838)));
param_379 = ((0.22f + (0.03f * sin((_e838 * 2f)))) + (0.16f * _e780));
param_380 = vec2<f32>((0.3f + (0.21f * _e838)), (0.8f - (0.3f * _e838)));
param_381 = (0.2f * _e841);
param_382 = (0.25f - _e770);
param_383 = 2i;
let _e863 = csStag_f((&param_376), (&param_377), (&param_378), (&param_379), (&param_380), (&param_381), (&param_382), (&param_383));
local_21 = _e863;
continue;
} else {
break;
}
continuing {
let _e1012 = local_21;
phi_6263_ = _e1012;
phi_6262_ = (_e838 + 1f);
}
}
let _e865 = (_e692 < 0f);
let _e1017 = local_22;
phi_6264_ = _e1017;
if _e865 {
let _e868 = (1f - _e782);
let _e874 = local_20;
param_384 = _e874;
let _e875 = (*p_14);
param_385 = _e875;
param_386 = vec2<f32>((-0.02f * _e626), ((-0.2f + _e627) - (0.3f * _e868)));
param_387 = 0.1f;
param_388 = 1.9f;
param_389 = (0.5f - _e770);
param_390 = 1i;
let _e876 = csBrain_f((&param_384), (&param_385), (&param_386), (&param_387), (&param_388), (&param_389), (&param_390));
param_391 = _e876;
let _e882 = (*p_14);
param_392 = _e882;
param_393 = vec2<f32>((-0.6f * _e626), ((-0.34f + _e627) - (0.5f * _e868)));
param_394 = 0.24f;
param_395 = 3.1f;
param_396 = _e831;
param_397 = 2i;
let _e883 = csBrain_f((&param_391), (&param_392), (&param_393), (&param_394), (&param_395), (&param_396), (&param_397));
phi_6264_ = _e883;
}
let _e885 = phi_6264_;
param_398 = _e885;
let _e889 = (*p_14);
param_399 = _e889;
let _e890 = bo;
param_400 = _e890;
param_401 = (0.2f + (0.06f * _e782));
param_402 = 2.6f;
param_403 = (0.16f - _e770);
param_404 = 4i;
let _e891 = csBrain_f((&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404));
param_405 = _e891;
let _e892 = (*p_14);
param_406 = _e892;
let _e893 = br;
param_407 = _e893;
param_408 = 0.44f;
param_409 = 6.2f;
param_410 = 0f;
param_411 = 0i;
let _e894 = csBrain_f((&param_405), (&param_406), (&param_407), (&param_408), (&param_409), (&param_410), (&param_411));
phi_6265_ = _e894;
if _e865 {
param_412 = _e894;
let _e901 = (*p_14);
param_413 = _e901;
param_414 = vec2<f32>((0.66f * _e626), ((-0.62f + _e627) - (0.5f * (1f - _e782))));
param_415 = 0.42f;
param_416 = 5.2f;
param_417 = 0f;
param_418 = 3i;
let _e902 = csBrain_f((&param_412), (&param_413), (&param_414), (&param_415), (&param_416), (&param_417), (&param_418));
phi_6265_ = _e902;
}
let _e904 = phi_6265_;
phi_6266_ = _e904;
if (_e782 < 0.8f) {
let _e906 = st;
param_419 = _e904;
let _e914 = (*p_14);
param_420 = _e914;
param_421 = (_e906 + vec2<f32>((-0.18f - (0.86f * _e780)), (-0.04f * _e780)));
param_422 = (0.5f + (0.36f * _e780));
param_423 = vec2<f32>(0.2f, 0.3f);
param_424 = 0.3f;
param_425 = 0f;
param_426 = 3i;
let _e915 = csStag_f((&param_419), (&param_420), (&param_421), (&param_422), (&param_423), (&param_424), (&param_425), (&param_426));
let _e916 = st;
param_427 = _e915;
let _e920 = (*p_14);
param_428 = _e920;
param_429 = (_e916 + vec2<f32>(0.2f, 0f));
param_430 = (0.68f + (0.16f * _e780));
param_431 = vec2<f32>(0.75f, 0.6f);
param_432 = -0.1f;
param_433 = 0f;
param_434 = 3i;
let _e921 = csStag_f((&param_427), (&param_428), (&param_429), (&param_430), (&param_431), (&param_432), (&param_433), (&param_434));
let _e922 = st;
param_435 = _e921;
let _e929 = (*p_14);
param_436 = _e929;
param_437 = (_e922 + vec2<f32>((0.02f - (0.42f * _e780)), -0.03f));
param_438 = (0.62f - (0.14f * _e780));
param_439 = vec2<f32>(0.45f, 0.9f);
param_440 = 0.1f;
param_441 = 0f;
param_442 = 3i;
let _e930 = csStag_f((&param_435), (&param_436), (&param_437), (&param_438), (&param_439), (&param_440), (&param_441), (&param_442));
phi_6266_ = _e930;
}
let _e932 = phi_6266_;
let _e933 = (*p_14)[0u];
let _e934 = (*p_14)[1u];
param_443 = _e932;
param_444 = vec2<f32>(_e933, (_e934 - (_e616 * -0.08f)));
param_445 = -0.53f;
param_446 = 0.04f;
param_447 = 3f;
param_448 = 0f;
let _e938 = csRidge_f((&param_443), (&param_444), (&param_445), (&param_446), (&param_447), (&param_448));
let _e939 = (*p_14)[0u];
let _e942 = (*p_14)[1u];
param_449 = vec2<f32>(((_e939 * 0.56179774f) + 0.5f), (0.5f - _e942));
let _e945 = piece_f((&param_449));
csNow = _e945;
let _e946 = (*p_14)[1u];
param_450 = (_e946 + 0.4f);
let _e948 = band_f((&param_450));
csAir = (0.5f + (0.7f * _e948));
let _e953 = given.uOwn[3i];
csMany = exp2((3f * _e953));
csAt = vec2<f32>(9f, 9f);
csGlow = 0f;
csDeep = 0f;
csR = 0f;
csLook = vec2<f32>(0f, 0f);
csWho = 0i;
let _e956 = (*p_14)[1u];
let _e959 = given.uTime;
let _e966 = (*p_14);
(*p_14) = (_e966 + vec2<f32>((0.013f * sin(((_e956 * 11f) - (_e959 * 0.23f)))), (_e616 * 0.16f)));
let _e968 = (*p_14);
param_451 = _e968;
param_452 = 1i;
param_453 = vec4<f32>(-0.5f, -0.12f, 0.15f, 17f);
param_454 = vec3<f32>(0.02f, 0.0048f, 0.35f);
param_455 = _e647;
param_456 = 0f;
csRise_f((&param_451), (&param_452), (&param_453), (&param_454), (&param_455), (&param_456));
let _e969 = (*p_14);
param_457 = _e969;
param_458 = 2i;
param_459 = vec4<f32>(-0.14f, -0.28f, 0.13f, 19f);
param_460 = vec3<f32>(0.016f, 0.004f, 0.3f);
let _e971 = given.uTexture;
param_461 = _e971;
param_462 = 0f;
csRise_f((&param_457), (&param_458), (&param_459), (&param_460), (&param_461), (&param_462));
let _e973 = given.uHits;
let _e975 = (*p_14);
param_463 = _e975;
param_464 = 4i;
param_465 = vec4<f32>(0.2f, -0.26f, 0.12f, 12f);
param_466 = vec3<f32>(0.026f, 0.0075f, 0.15f);
param_467 = (0.3f * _e973);
param_468 = _e973;
csRise_f((&param_463), (&param_464), (&param_465), (&param_466), (&param_467), (&param_468));
let _e977 = given.uDrone;
let _e979 = (*p_14);
param_469 = _e979;
param_470 = 0i;
param_471 = vec4<f32>(-0.32f, -0.3f, 0.22f, 16f);
param_472 = vec3<f32>(0.038f, 0.0095f, 0.05f);
param_473 = (1.6f * _e977);
param_474 = 0f;
csRise_f((&param_469), (&param_470), (&param_471), (&param_472), (&param_473), (&param_474));
let _e980 = (*p_14);
param_475 = _e980;
param_476 = 3i;
param_477 = vec4<f32>(0.64f, -0.18f, 0.22f, 13f);
param_478 = vec3<f32>(0.042f, 0.0105f, 0f);
let _e982 = given.uPhrase;
param_479 = _e982;
param_480 = 0f;
csRise_f((&param_475), (&param_476), (&param_477), (&param_478), (&param_479), (&param_480));
let _e983 = csWho;
let _e986 = given.uKind[_e983];
param_481 = _e986;
let _e988 = csLook[1u];
param_482 = _e988;
let _e989 = csPearl_f((&param_481), (&param_482));
let _e990 = csNow;
let _e993 = csNow[3u];
let _e999 = csNow[3u];
param_483 = _e938;
let _e1005 = csAt;
param_484 = _e1005;
let _e1006 = csR;
param_485 = _e1006;
param_486 = mix(_e989, (((_e990.xyz / vec3(max(_e993, 0.02f))) * 0.7f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.35f * clamp((_e999 * 1.5f), 0f, 1f))));
let _e1007 = csDeep;
param_487 = _e1007;
let _e1008 = csGlow;
param_488 = _e1008;
let _e1009 = csBead_f((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488));
return _e1009;
}
fn render_f(p_15: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_489: vec2<f32>;
var param_490: vec2<f32>;
var param_491: vec3<f32>;
var phi_6318_: vec3<f32>;
let _e475 = given.uRes[1u];
csPx = (1f / _e475);
let _e479 = given.uRes[0u];
csWide = clamp(((_e479 / _e475) * 0.56179774f), 0.5f, 1.1f);
let _e484 = given.uVar;
if (_e484 < 0.5f) {
let _e486 = (*p_15);
param_489 = _e486;
let _e487 = csReef_f((&param_489));
phi_6318_ = _e487;
} else {
let _e488 = (*p_15);
param_490 = _e488;
let _e489 = csMorning_f((&param_490));
phi_6318_ = _e489;
}
let _e491 = phi_6318_;
param_491 = _e491;
let _e492 = screenOf_f((&param_491));
return _e492;
}
fn worldStand_f(p_16: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_492: f32;
var phi_6319_: f32;
let _e473 = given.uStand[0u];
param_492 = _e473;
let _e474 = rot_f((&param_492));
let _e475 = (*p_16);
(*p_16) = (_e474 * _e475);
let _e479 = given.uBend[0u];
if (_e479 > 1.5f) {
let _e481 = (6.2831855f / _e479);
let _e482 = (*p_16);
let _e483 = length(_e482);
if (_e483 > 0.00001f) {
let _e486 = (*p_16)[1u];
let _e488 = (*p_16)[0u];
phi_6319_ = atan2(_e486, _e488);
} else {
phi_6319_ = 0f;
}
let _e491 = phi_6319_;
let _e498 = abs(((_e491 - (floor((_e491 / _e481)) * _e481)) - (3.1415927f / _e479)));
(*p_16) = (vec2<f32>(cos(_e498), sin(_e498)) * _e483);
}
let _e505 = given.uBend[1u];
let _e507 = (*p_16);
let _e508 = (*p_16);
let _e513 = (*p_16);
(*p_16) = (_e513 * max(0.2f, (1f + ((0.55f * _e505) * dot(_e507, _e508)))));
let _e517 = given.uBend[2u];
let _e520 = (*p_16)[1u];
let _e523 = given.uTime;
let _e527 = (*p_16)[1u];
let _e535 = (*p_16)[0u];
let _e540 = (*p_16)[0u];
let _e549 = (*p_16);
(*p_16) = (_e549 + (vec2<f32>((sin(((_e520 * 9f) + (_e523 * 0.53f))) + (0.6f * sin(((_e527 * 21f) - (_e523 * 0.71f))))), (sin(((_e535 * 8f) - (_e523 * 0.47f))) + (0.6f * sin(((_e540 * 19f) + (_e523 * 0.67f)))))) * (0.02f * _e517)));
let _e551 = (*p_16);
let _e554 = given.uStand[3u];
let _e558 = given.uStand;
return ((_e551 / vec2(_e554)) + _e558.yz);
}
fn main_1() {
var param_493: vec2<f32>;
var param_494: vec2<f32>;
var param_495: vec3<f32>;
var param_496: vec2<f32>;
var param_497: vec3<f32>;
var param_498: f32;
var param_499: vec3<f32>;
var param_500: vec2<f32>;
var phi_6212_: vec2<f32>;
var phi_6213_: vec3<f32>;
let _e478 = gl_FragCoord_1[0u];
let _e481 = given.uRes[1u];
let _e483 = gl_FragCoord_1[1u];
let _e485 = gl_FragCoord_1;
let _e490 = vec4<f32>(_e478, (_e481 - _e483), _e485.z, _e485.w).xy;
let _e492 = given.uRes;
let _e496 = ((_e490 - (_e492 * 0.5f)) / vec2(_e481));
let _e498 = given.uSize;
let _e501 = (_e496 / vec2((0.5f + _e498)));
let _e503 = given.uWorld;
let _e504 = (_e503 > 0.5f);
phi_6212_ = _e501;
if _e504 {
param_493 = _e501;
let _e505 = worldStand_f((&param_493));
phi_6212_ = _e505;
}
let _e507 = phi_6212_;
param_494 = _e507;
let _e508 = render_f((&param_494));
let _e509 = max(_e508, vec3<f32>(0f, 0f, 0f));
phi_6213_ = _e509;
if _e504 {
param_495 = _e509;
param_496 = _e496;
let _e510 = worldColour_f((&param_495), (&param_496));
phi_6213_ = _e510;
}
let _e512 = phi_6213_;
param_497 = _e512;
let _e514 = given.uHue;
param_498 = _e514;
let _e515 = hueShift_f((&param_497), (&param_498));
param_499 = _e515;
let _e516 = grade_f((&param_499));
let _e518 = given.uTime;
param_500 = (_e490 + vec2((fract(_e518) * 91.7f)));
let _e523 = hash21_f((&param_500));
let _e528 = clamp((_e516 + vec3(((_e523 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e528.x, _e528.y, _e528.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
