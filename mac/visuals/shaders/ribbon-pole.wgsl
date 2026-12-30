const table_0: array<vec3<f32>, 8> = array<vec3<f32>, 8>(vec3<f32>(0.8f, 0.13f, 0.12f), vec3<f32>(0.95f, 0.92f, 0.84f), vec3<f32>(0.1f, 0.3f, 0.6f), vec3<f32>(0.95f, 0.67f, 0.12f), vec3<f32>(0.1f, 0.46f, 0.36f), vec3<f32>(0.9f, 0.42f, 0.46f), vec3<f32>(0.95f, 0.92f, 0.84f), vec3<f32>(0.4f, 0.2f, 0.46f));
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
var<private> rpPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> rpPlait: f32;
var<private> rpGold: f32;
var<private> rpTurn: f32;
var<private> rpDusk: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e462 = (*p);
(*p) = fract((_e462 * vec2<f32>(105.354f, 406.228f)));
let _e465 = (*p);
let _e466 = (*p);
let _e469 = (*p);
(*p) = (_e469 + vec2(dot(_e465, (_e466 + vec2<f32>(47.04f, 47.04f)))));
let _e473 = (*p)[0u];
let _e475 = (*p)[1u];
return fract((_e473 * _e475));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e462 = (*c);
let _e470 = (*c)[2u];
let _e474 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e462.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e474)) * _e470);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e464 = (*c_1);
let _e469 = (*c_1);
let _e475 = (*c_1)[2u];
let _e477 = (*c_1)[1u];
let _e480 = mix(vec4<f32>(_e464.z, _e464.y, -1f, 0.6666667f), vec4<f32>(_e469.y, _e469.z, 0f, -0.33333334f), vec4(step(_e475, _e477)));
q = _e480;
let _e483 = (*c_1)[0u];
let _e488 = (*c_1)[0u];
let _e493 = q[0u];
let _e494 = (*c_1)[0u];
r = mix(vec4<f32>(_e480.x, _e480.y, _e480.w, _e483), vec4<f32>(_e488, _e480.y, _e480.z, _e480.x), vec4(step(_e493, _e494)));
let _e499 = r[0u];
let _e501 = r[3u];
let _e503 = r[1u];
let _e505 = (_e499 - min(_e501, _e503));
let _e507 = r[2u];
let _e508 = r[3u];
let _e509 = r[1u];
let _e516 = r[0u];
let _e519 = r[0u];
return vec3<f32>(abs((_e507 + ((_e508 - _e509) / ((6f * _e505) + 0.000001f)))), (_e505 / (_e516 + 0.000001f)), _e519);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5063_: bool;
let _e466 = given.uCalm;
let _e467 = (_e466 <= 0f);
phi_5063_ = _e467;
if _e467 {
let _e469 = given.uPull;
phi_5063_ = (_e469 <= 0f);
}
let _e472 = phi_5063_;
if _e472 {
let _e473 = (*c_2);
return _e473;
}
let _e474 = (*c_2);
param = _e474;
let _e475 = gradeToHsv_f((&param));
h = _e475;
let _e477 = given.uArcMid;
let _e479 = given.uArcWide;
let _e481 = h[0u];
let _e489 = h[1u];
let _e492 = h[2u];
param_1 = vec3<f32>(fract((_e477 + (_e479 * sin((6.2831855f * (_e481 - 0.32f)))))), (_e489 * 0.9f), _e492);
let _e494 = gradeToRgb_f((&param_1));
let _e495 = (*c_2);
let _e497 = given.uPull;
(*c_2) = mix(_e495, _e494, vec3(_e497));
let _e500 = (*c_2);
let _e502 = (*c_2);
(*c_2) = mix(_e502, vec3(dot(_e500, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e466));
let _e506 = min(_e466, 0.5f);
let _e507 = (*c_2);
return ((_e507 * (1f - (0.2f * _e506))) + vec3((0.024f * _e506)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e463 = (*turn);
let _e464 = (_e463 * 6.2831855f);
let _e465 = cos(_e464);
let _e466 = (*c_3);
let _e468 = (*c_3);
let _e473 = (*c_3);
return (((_e466 * _e465) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e468) * sin(_e464))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e473)) * (1f - _e465)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e462 = (*c_4);
return dot(_e462, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5672_: f32;
var phi_5673_: vec3<f32>;
var phi_5674_: f32;
let _e466 = (*c_5);
let _e470 = given.uTouch[0u];
(*c_5) = (min(_e466, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e470)));
let _e474 = (*c_5);
let _e477 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e474, vec3((1f + (select(1.1f, 0.7f, (_e477 < 0f)) * _e477)))), vec3<f32>(0f, 0f, 0f));
let _e485 = (*c_5);
param_2 = _e485;
let _e486 = worldLight_f((&param_2));
let _e489 = given.uTouch[3u];
phi_5672_ = _e486;
if (_e489 > 0f) {
let _e491 = (*c_5);
(*c_5) = max((_e491 + vec3((_e489 * (1f - (2f * min(_e486, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e499 = (*c_5);
param_3 = _e499;
let _e500 = worldLight_f((&param_3));
phi_5672_ = _e500;
}
let _e502 = phi_5672_;
let _e504 = given.uToned;
if (_e504 > 0f) {
let _e506 = clamp(_e502, 0f, 1f);
if (_e506 < 0.5f) {
let _e510 = given.uTones[0i];
let _e513 = given.uTones[1i];
phi_5673_ = mix(_e510, _e513, vec3(smoothstep(0f, 0.5f, _e506)));
} else {
let _e519 = given.uTones[1i];
let _e522 = given.uTones[2i];
phi_5673_ = mix(_e519, _e522, vec3(smoothstep(0.5f, 1f, _e506)));
}
let _e527 = phi_5673_;
let _e528 = (*c_5);
(*c_5) = mix(_e528, _e527, vec3(_e504));
}
let _e531 = (*c_5);
param_4 = _e531;
let _e532 = worldLight_f((&param_4));
let _e534 = (*c_5);
let _e537 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e532), _e534, vec3((1f + (select(1.2f, 1f, (_e537 < 0f)) * _e537)))), vec3<f32>(0f, 0f, 0f));
let _e547 = given.uMist[3u];
if (_e547 > 0f) {
let _e550 = (*p_1)[1u];
let _e552 = clamp((0.5f + _e550), 0f, 1f);
let _e554 = given.uMistFrom;
if (_e554 < 0f) {
phi_5674_ = mix(1f, (1f - _e552), -(_e554));
} else {
phi_5674_ = mix(1f, _e552, _e554);
}
let _e561 = phi_5674_;
let _e562 = (*c_5);
let _e564 = given.uMist;
(*c_5) = mix(_e562, _e564.xyz, vec3(clamp((_e547 * mix(1f, (1.4f * _e561), abs(_e554))), 0f, 1f)));
}
let _e573 = (*c_5);
let _e575 = given.uEdge;
let _e576 = (*p_1);
return (_e573 * (1f - (_e575 * smoothstep(0.3f, 1.05f, length((_e576 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rpFall_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e464 = (*lo);
let _e465 = (*hi);
let _e466 = (*x);
return (1f - smoothstep(_e464, _e465, _e466));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e462 = (*n);
return fract((sin((_e462 * 127.1f)) * 43758.547f));
}
fn rpDye_f(i: ptr<function, i32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var phi_376_: bool;
var phi_5236_: vec3<f32>;
let _e465 = (*i);
let _e468 = table_0[(_e465 & 7i)];
let _e469 = (*i);
let _e471 = ((_e469 & 7i) == 1i);
phi_376_ = _e471;
if !(_e471) {
let _e473 = (*i);
phi_376_ = ((_e473 & 7i) == 6i);
}
let _e477 = phi_376_;
let _e479 = (*i);
let _e480 = (_e479 * 3i);
let _e490 = given.uKind[(_e480 - (i32(floor((f32(_e480) / f32(5i)))) * 5i))];
let _e496 = mix(_e468, (_e490 * vec3<f32>(1.15f, 1.1f, 1.05f)), vec3((0.34f * (1f - (0.75f * select(0f, 1f, _e477))))));
let _e499 = given.uOwn[6i];
let _e500 = clamp(_e499, 0f, 1f);
phi_5236_ = _e496;
if (_e500 > 0f) {
let _e502 = (*i);
let _e503 = (_e502 * 3i);
let _e513 = given.uKind[(_e503 - (i32(floor((f32(_e503) / f32(5i)))) * 5i))];
let _e516 = (*i);
param_5 = (f32(_e516) + 1f);
let _e519 = hash11_f((&param_5));
phi_5236_ = mix(_e496, ((vec3<f32>(0.15f, 0.15f, 0.15f) + (_e513 * 0.85f)) * (0.85f + (0.3f * _e519))), vec3((0.9f * _e500)));
}
let _e527 = phi_5236_;
let _e528 = (*i);
param_6 = (f32(_e528) + 3f);
let _e531 = hash11_f((&param_6));
let _e535 = (*i);
let _e542 = given.uOwn[3i];
return mix(mix(_e527, (vec3<f32>(0.9f, 0.85f, 0.74f) * (0.88f + (0.12f * _e531))), vec3(clamp(-(_e542), 0f, 1f))), select(vec3<f32>(0.78f, 0.1f, 0.12f), vec3<f32>(0.95f, 0.92f, 0.86f), vec3(((_e535 & 1i) == 1i))), vec3(clamp(_e542, 0f, 1f)));
}
fn rpPlaitCloth_f(a: ptr<function, f32>, h_1: ptr<function, f32>, aa: ptr<function, f32>) -> vec3<f32> {
var c_6: vec2<f32>;
var f: vec2<f32>;
var e: vec2<f32>;
var param_7: i32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var phi_5237_: i32;
var phi_5238_: f32;
var phi_5239_: f32;
let _e471 = (*a);
let _e474 = (*h_1);
let _e476 = (*a);
let _e479 = (*h_1);
let _e481 = vec2<f32>(((_e471 * 1.2732395f) + _e474), ((_e476 * 1.2732395f) - _e479));
let _e482 = floor(_e481);
c_6 = _e482;
let _e483 = (_e481 - _e482);
f = _e483;
e = min(_e483, (vec2<f32>(1f, 1f) - _e483));
let _e487 = c_6[0u];
let _e489 = c_6[1u];
let _e490 = (_e487 + _e489);
let _e495 = ((_e490 - (floor((_e490 / 2f)) * 2f)) < 0.5f);
if _e495 {
let _e496 = c_6[0u];
phi_5237_ = i32((_e496 - (floor((_e496 / 8f)) * 8f)));
} else {
let _e502 = c_6[1u];
phi_5237_ = (8i + i32((_e502 - (floor((_e502 / 8f)) * 8f))));
}
let _e510 = phi_5237_;
if _e495 {
let _e512 = f[0u];
phi_5238_ = _e512;
} else {
let _e514 = f[1u];
phi_5238_ = _e514;
}
let _e516 = phi_5238_;
if _e495 {
let _e518 = f[1u];
phi_5239_ = _e518;
} else {
let _e520 = f[0u];
phi_5239_ = _e520;
}
let _e522 = phi_5239_;
param_7 = _e510;
let _e523 = rpDye_f((&param_7));
let _e526 = given.uBands[_e510];
let _e529 = given.uEnergy;
param_8 = 0.02f;
param_9 = 0.1f;
let _e541 = (*aa);
param_10 = _e541;
let _e542 = rpFall_f((&param_8), (&param_9), (&param_10));
let _e546 = (*aa);
let _e549 = e[0u];
let _e551 = e[1u];
return ((((_e523 * (1f + ((0.5f * _e526) * _e529))) * (0.62f + ((1.8f * _e522) * (1f - _e522)))) * (0.97f + ((0.05f * sin((_e516 * 40f))) * _e542))) * mix(0.35f, 1f, smoothstep(0f, (0.1f + _e546), min(_e549, _e551))));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e462 = (*a_1);
let _e463 = cos(_e462);
let _e464 = (*a_1);
let _e465 = sin(_e464);
return mat2x2<f32>(vec2<f32>(_e463, -(_e465)), vec2<f32>(_e465, _e463));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e467 = (*p_2);
let _e468 = floor(_e467);
let _e469 = (*p_2);
let _e470 = fract(_e469);
f_1 = ((_e470 * _e470) * (vec2<f32>(3f, 3f) - (_e470 * 2f)));
param_11 = _e468;
let _e475 = hash21_f((&param_11));
param_12 = (_e468 + vec2<f32>(1f, 0f));
let _e477 = hash21_f((&param_12));
let _e479 = f_1[0u];
param_13 = (_e468 + vec2<f32>(0f, 1f));
let _e482 = hash21_f((&param_13));
param_14 = (_e468 + vec2<f32>(1f, 1f));
let _e484 = hash21_f((&param_14));
let _e485 = f_1[0u];
let _e488 = f_1[1u];
return mix(mix(_e475, _e477, _e479), mix(_e482, _e484, _e485), _e488);
}
fn rpSky_f(p_3: ptr<function, vec2<f32>>, sunAt: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var phi_5560_: vec3<f32>;
let _e472 = given.uOwn[5i];
let _e474 = clamp(-(_e472), 0f, 1f);
let _e479 = ((0.5f - (0.4f * _e474)) + (0.28f * clamp(_e472, 0f, 1f)));
let _e480 = (*p_3);
let _e483 = given.uTime;
let _e484 = (_e483 * 0.007f);
let _e490 = ((_e480 * vec2<f32>(1.5f, 1.9f)) + vec2<f32>((_e484 - (floor((_e484 / 64f)) * 64f)), 3f));
param_15 = ((_e490 * 2.1f) + vec2<f32>(9f, 9f));
let _e493 = noise_f((&param_15));
param_16 = (_e490 + vec2((0.3f * _e493)));
let _e497 = noise_f((&param_16));
param_17 = 0.6f;
let _e501 = rot_f((&param_17));
param_18 = ((_e501 * _e490) * 4.6f);
let _e504 = noise_f((&param_18));
let _e506 = (((0.52f * _e497) + (0.28f * _e493)) + (0.2f * _e504));
let _e510 = (*p_3);
let _e511 = (*sunAt);
let _e513 = length((_e510 - _e511));
let _e515 = (*p_3)[1u];
let _e518 = clamp((0.5f + (0.8f * _e515)), 0f, 1f);
let _e519 = vec3(_e518);
let _e522 = rpGold;
let _e526 = rpDusk;
let _e529 = rpGold;
let _e532 = rpDusk;
let _e535 = rpGold;
let _e538 = rpDusk;
let _e550 = mix(mix(mix(mix(vec3<f32>(0.66f, 0.81f, 0.9f), vec3<f32>(0.28f, 0.52f, 0.76f), _e519), mix(vec3<f32>(0.98f, 0.72f, 0.42f), vec3<f32>(0.55f, 0.6f, 0.68f), _e519), vec3(_e522)), mix(vec3<f32>(0.22f, 0.25f, 0.42f), vec3<f32>(0.06f, 0.09f, 0.2f), _e519), vec3(_e526)), mix(mix(mix(vec3<f32>(0.97f, 0.96f, 0.93f), vec3<f32>(1f, 0.86f, 0.68f), vec3(_e529)), vec3<f32>(0.34f, 0.36f, 0.5f), vec3(_e532)), mix(mix(vec3<f32>(0.7f, 0.74f, 0.8f), vec3<f32>(0.7f, 0.5f, 0.48f), vec3(_e535)), vec3<f32>(0.14f, 0.15f, 0.26f), vec3(_e538)), vec3(clamp(((((_e506 - _e479) * 2.1f) + (0.35f * _e493)) - 0.15f), 0f, 1f))), vec3(smoothstep((_e479 - 0.06f), (_e479 + 0.17f), _e506)));
phi_5560_ = _e550;
if (_e474 > 0f) {
let _e557 = rpDusk;
phi_5560_ = mix(_e550, (mix(vec3<f32>(0.95f, 0.955f, 0.95f), vec3<f32>(0.76f, 0.8f, 0.85f), vec3(((0.7f * _e493) + (0.3f * _e518)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.44f, 0.6f), vec3(_e557))), vec3((0.85f * _e474)));
}
let _e565 = phi_5560_;
let _e566 = rpGold;
let _e569 = rpDusk;
param_19 = 0.03f;
param_20 = 0.06f;
param_21 = _e513;
let _e579 = rpFall_f((&param_19), (&param_20), (&param_21));
let _e583 = rpDusk;
return (_e565 + (((mix(mix(vec3<f32>(1f, 0.95f, 0.82f), vec3<f32>(1f, 0.75f, 0.4f), vec3(_e566)), vec3<f32>(0.75f, 0.82f, 1f), vec3(_e569)) * (1f - (0.8f * _e474))) * ((0.32f * exp((_e513 * -5f))) + (0.5f * _e579))) * (1f - (0.4f * _e583))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_280_: bool;
var phi_287_: bool;
var phi_294_: bool;
let _e463 = (*uv)[0u];
let _e464 = (_e463 < 0f);
phi_280_ = _e464;
if !(_e464) {
let _e466 = (*uv)[0u];
phi_280_ = (_e466 > 1f);
}
let _e469 = phi_280_;
phi_287_ = _e469;
if !(_e469) {
let _e472 = (*uv)[1u];
phi_287_ = (_e472 < 0f);
}
let _e475 = phi_287_;
phi_294_ = _e475;
if !(_e475) {
let _e478 = (*uv)[1u];
phi_294_ = (_e478 > 1f);
}
let _e481 = phi_294_;
if _e481 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e482 = (*uv);
let _e483 = textureSample(uMapT, uMapS, _e482);
return _e483;
}
fn rpStain_f(dye: ptr<function, vec3<f32>>, t: ptr<function, f32>, i_1: ptr<function, i32>) -> vec3<f32> {
var m: vec4<f32>;
var param_22: vec2<f32>;
var phi_5242_: vec3<f32>;
let _e466 = (*i_1);
let _e470 = (*t);
param_22 = vec2<f32>(_e470, ((f32(_e466) + 0.5f) * 0.0625f));
let _e472 = piece_f((&param_22));
m = _e472;
let _e474 = m[3u];
if (_e474 > 0.004f) {
let _e476 = (*dye);
let _e478 = m[3u];
let _e482 = m[3u];
let _e484 = given.uEnergy;
phi_5242_ = mix(_e476, ((_e472.xyz / vec3(_e478)) * 1.2f), vec3((0.55f * clamp((_e482 * (0.6f + _e484)), 0f, 1f))));
} else {
let _e491 = (*dye);
phi_5242_ = _e491;
}
let _e493 = phi_5242_;
return _e493;
}
fn rpCloth_f(m_1: ptr<function, vec4<f32>>, glow: ptr<function, f32>, own: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_23: i32;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: i32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_5561_: vec3<f32>;
var phi_5562_: vec3<f32>;
let _e475 = (*m_1)[3u];
let _e476 = i32(_e475);
let _e477 = f32(_e476);
let _e478 = (*m_1)[3u];
let _e479 = fract(_e478);
let _e482 = (*m_1)[1u];
let _e483 = abs(_e482);
param_23 = _e476;
let _e484 = rpDye_f((&param_23));
let _e486 = (*m_1)[0u];
param_24 = _e484;
param_25 = clamp((_e486 * 1.0526316f), 0f, 1f);
param_26 = _e476;
let _e489 = rpStain_f((&param_24), (&param_25), (&param_26));
(*own) = (_e489 * mix(_e489, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.75f, 0.75f, 0.75f)));
let _e492 = (*m_1)[1u];
let _e498 = (*m_1)[0u];
let _e502 = given.uTime;
let _e512 = (0.5f + (0.5f * sin((((_e492 * (3.1f + (1.4f * fract((_e477 * 0.37f))))) + (0.8f * sin((((_e498 * 4f) + _e477) - (_e502 * 0.25f))))) + (_e477 * 1.7f)))));
let _e513 = rpGold;
let _e516 = rpDusk;
let _e519 = (*own);
let _e523 = rpDusk;
let _e527 = (*own);
let _e529 = (*glow);
let _e536 = given.uPad;
let _e541 = given.uBands[_e476];
let _e544 = given.uEnergy;
param_27 = 0.97f;
param_28 = 1f;
param_29 = _e483;
let _e553 = rpFall_f((&param_27), (&param_28), (&param_29));
let _e558 = ((((_e519 * (0.5f + (0.2f * _e512))) * mix(vec3<f32>(0.95f, 0.98f, 1.05f), vec3<f32>(0.4f, 0.46f, 0.66f), vec3(_e523))) + ((((_e527 * mix(mix(vec3<f32>(1f, 0.95f, 0.84f), vec3<f32>(1.05f, 0.8f, 0.5f), vec3(_e513)), vec3<f32>(0.42f, 0.5f, 0.78f), vec3(_e516))) * (0.34f + _e529)) * (0.55f + (0.45f * _e512))) * (((0.75f + (0.45f * _e536)) + ((0.4f * _e541) * _e544)) + (_e479 * 1.3333335f)))) * (1f - ((0.28f * smoothstep(0.91f, 0.94f, _e483)) * (0.5f + (0.5f * _e553)))));
phi_5561_ = _e558;
if ((_e476 & 3i) == 0i) {
param_30 = 0.76f;
param_31 = 0.8f;
param_32 = _e483;
let _e563 = rpFall_f((&param_30), (&param_31), (&param_32));
phi_5561_ = (_e558 + vec3(((0.3f * smoothstep(0.64f, 0.68f, _e483)) * _e563)));
}
let _e568 = phi_5561_;
let _e571 = given.uOwn[6i];
let _e572 = clamp(_e571, 0f, 1f);
phi_5562_ = _e568;
if (_e572 > 0f) {
let _e574 = (*m_1)[0u];
let _e580 = ((fract((log2((_e574 + 0.04f)) * 2.3f)) * 2f) - 1f);
let _e584 = (*m_1)[1u];
let _e585 = (*m_1)[1u];
let _e588 = (clamp((1f - (_e580 * _e580)), 0f, 1f) * (1f - (_e584 * _e585)));
let _e603 = rpDusk;
let _e609 = rpDusk;
phi_5562_ = mix(_e568, (((((_e489 * (0.93f + (0.07f * sin((_e580 * 34f))))) * (0.5f + (0.65f * _e588))) * (((1f + (0.4f * _e536)) + (0.5f * _e541)) + (_e479 * 1.1111112f))) * (0.8f + (0.3f * _e603))) + (((vec3<f32>(0.5f, 0.36f, 0.2f) * _e588) * _e588) * (0.15f + (0.2f * _e609)))), vec3(_e572));
}
let _e617 = phi_5562_;
return (_e617 - (max((_e617 - vec3<f32>(0.9f, 0.9f, 0.9f)), vec3<f32>(0f, 0f, 0f)) * 0.5f));
}
fn rpPass_f(t_1: ptr<function, f32>, u: ptr<function, vec2<f32>>) -> f32 {
let _e464 = given.uHits;
let _e466 = given.uCue;
if ((_e464 + _e466) < 0.004f) {
return 0f;
}
let _e469 = (*t_1);
let _e472 = ((_e469 - 1.2f) + (0.9f * _e464));
let _e474 = (*t_1);
let _e477 = ((_e474 - 1.3f) + (1.1f * _e466));
let _e482 = (*u)[0u];
let _e484 = given.uLoop;
let _e485 = (6.2831855f * _e484);
let _e489 = (*u)[1u];
return ((_e464 * exp((((_e472 * -5f) * (_e472 * 5f)) + (2f * (((_e482 * cos(_e485)) + (_e489 * sin(_e485))) - 1f))))) + ((0.9f * _e466) * exp(((_e477 * -5f) * (_e477 * 5f)))));
}
fn rpHere_f(k: ptr<function, i32>) -> f32 {
var phi_5240_: f32;
var phi_5241_: f32;
let _e462 = (*k);
if ((_e462 & 1i) == 1i) {
let _e467 = given.uOwn[6i];
phi_5241_ = (1f - clamp((2f * clamp(-(_e467), 0f, 1f)), 0f, 1f));
} else {
let _e473 = (*k);
if ((_e473 & 3i) == 2i) {
let _e478 = given.uOwn[6i];
phi_5240_ = (1f - clamp(((2f * clamp(-(_e478), 0f, 1f)) - 1f), 0f, 1f));
} else {
phi_5240_ = 1f;
}
let _e486 = phi_5240_;
phi_5241_ = _e486;
}
let _e488 = phi_5241_;
return _e488;
}
fn rpIn_f(d: ptr<function, f32>) -> f32 {
let _e462 = rpPx;
let _e464 = rpPx;
let _e465 = (*d);
return (1f - smoothstep(-(_e462), _e464, _e465));
}
fn rpBelow_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var axis: vec2<f32>;
var q_1: vec2<f32>;
var pa: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var th: vec2<f32>;
var o: vec2<f32>;
var param_37: f32;
var first: vec4<f32>;
var second: vec4<f32>;
var u_1: vec2<f32>;
var param_38: i32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var m_2: vec4<f32>;
var param_42: vec4<f32>;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var phi_5580_: f32;
var phi_5578_: vec3<f32>;
var phi_5574_: f32;
var phi_5571_: f32;
var phi_5568_: f32;
var phi_5565_: vec3<f32>;
var phi_5564_: vec3<f32>;
var phi_5563_: i32;
var phi_5592_: vec3<f32>;
var phi_5588_: vec3<f32>;
var phi_5582_: vec2<f32>;
var phi_5583_: i32;
var phi_5597_: f32;
var phi_5599_: f32;
var phi_5589_: vec3<f32>;
var phi_5585_: vec3<f32>;
var phi_5584_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
var phi_4550_: bool;
var phi_5576_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e494 = given.uOwn[4i];
let _e496 = exp2((-0.6f * _e494));
let _e497 = (*p_4);
(*p_4) = (_e497 * _e496);
let _e502 = given.uRes[1u];
rpPx = ((_e496 * 1.1f) / _e502);
let _e505 = given.uDrone;
let _e509 = given.uTime;
let _e515 = normalize(vec2<f32>((-0.12f + ((0.01f + (0.03f * _e505)) * sin((_e509 * 0.15f)))), 1f));
axis = _e515;
let _e516 = rpPlait;
let _e521 = given.uOwn[7i];
let _e522 = clamp(_e521, 0f, 1f);
let _e526 = clamp(-(_e521), 0f, 1f);
let _e528 = (((0.22f - (0.16f * _e516)) + (0.2f * _e522)) - (0.42f * _e526));
let _e531 = (*p_4);
let _e532 = (_e531 - (vec2<f32>(-0.1f, 0f) + (_e515 * _e528)));
q_1 = _e532;
let _e533 = (*p_4);
let _e535 = (*p_4);
let _e537 = dot((_e533 - vec2<f32>(0.33f, 0.2f)), (_e535 - vec2<f32>(0.33f, 0.2f)));
let _e541 = (*p_4);
let _e542 = (_e541 - vec2<f32>(-0.1f, 0f));
pa = _e542;
let _e543 = dot(_e542, _e515);
let _e545 = pa[0u];
let _e547 = axis[1u];
let _e550 = pa[1u];
let _e552 = axis[0u];
let _e554 = ((_e545 * _e547) - (_e550 * _e552));
let _e563 = ((max((0.072f - (0.052f * _e543)), 0.01f) * (1f + (1.9f * _e526))) * (1f - (0.35f * _e522)));
let _e565 = clamp((_e554 / _e563), -1f, 1f);
let _e566 = rpDusk;
let _e568 = mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.56f, 0.8f), vec3(_e566));
let _e569 = abs(_e554);
let _e571 = (_e569 < (_e563 * 1.12f));
phi_5580_ = 0f;
phi_5578_ = vec3<f32>(0f, 0f, 0f);
phi_5574_ = 1f;
phi_5571_ = 0f;
phi_5568_ = 0f;
if _e571 {
let _e572 = asin(_e565);
let _e573 = (_e565 - 0.45f);
let _e582 = ((0.5f + (0.55f * exp(((-1.56f * _e573) * _e573)))) + (0.16f * smoothstep(0.7f, 1f, -(_e565))));
let _e590 = ((5.2f * log2((1f / max((1f - (0.62f * _e543)), 0.1f)))) + (4f * _e543));
param_33 = (_e569 - _e563);
let _e592 = rpIn_f((&param_33));
param_34 = 0f;
param_35 = 0.16f;
param_36 = (_e528 - _e543);
let _e603 = rpFall_f((&param_34), (&param_35), (&param_36));
phi_5580_ = _e592;
phi_5578_ = (mix(vec3<f32>(0.95f, 0.93f, 0.88f), vec3<f32>(0.74f, 0.17f, 0.15f), vec3(smoothstep(0.33f, 0.345f, abs((fract(((_e590 * 0.42f) - (_e572 * 0.15915494f))) - 0.5f))))) * (_e568 * (_e582 * (1f - (0.4f * _e603)))));
phi_5574_ = _e582;
phi_5571_ = _e590;
phi_5568_ = _e572;
}
let _e610 = phi_5580_;
let _e612 = phi_5578_;
let _e614 = phi_5574_;
let _e616 = phi_5571_;
let _e618 = phi_5568_;
let _e621 = given.uOwn[1i];
let _e624 = given.uLow;
let _e628 = given.uSpace;
let _e631 = (exp2(_e621) * ((0.82f + (0.3f * _e624)) + (0.12f * _e628)));
let _e634 = given.uOwn[2i];
let _e645 = rpTurn;
let _e648 = rpTurn;
let _e651 = vec2<f32>(cos((_e645 * 0.4f)), sin((_e648 * 0.4f)));
th = _e651;
phi_5565_ = vec3<f32>(0f, 0f, 0f);
phi_5564_ = vec3<f32>(1f, 1f, 1f);
phi_5563_ = 0i;
loop {
let _e653 = phi_5565_;
let _e655 = phi_5564_;
let _e657 = phi_5563_;
local = _e655;
local_1 = _e653;
if (_e657 < 2i) {
phi_5592_ = _e653;
phi_5588_ = _e655;
if ((_e657 == 1i) && (_e543 < _e528)) {
phi_5592_ = (_e653 + ((_e655 * _e612) * _e610));
phi_5588_ = (_e655 * (1f - _e610));
}
let _e668 = phi_5592_;
let _e670 = phi_5588_;
let _e671 = (_e657 == 0i);
if _e671 {
phi_5582_ = _e651;
} else {
param_37 = 0.3927f;
let _e673 = rot_f((&param_37));
let _e675 = th[0u];
let _e677 = th[1u];
phi_5582_ = (_e673 * vec2<f32>(_e675, -(_e677)));
}
let _e682 = phi_5582_;
o = _e682;
first = vec4<f32>(-1f, -1f, -1f, -1f);
second = vec4<f32>(-1f, -1f, -1f, -1f);
phi_5583_ = 0i;
loop {
let _e684 = phi_5583_;
if (_e684 < 8i) {
let _e687 = ((_e657 * 8i) + _e684);
let _e688 = f32(_e687);
let _e689 = o;
u_1 = _e689;
let _e691 = o[0u];
let _e693 = o[1u];
let _e695 = o[0u];
let _e696 = o[1u];
o = (vec2<f32>((_e691 - _e693), (_e695 + _e696)) * 0.70710677f);
let _e701 = u_1[1u];
let _e704 = u_1[0u];
if (_e687 == 5i) {
let _e712 = given.uPhrase;
phi_5597_ = (0.2f * _e712);
} else {
phi_5597_ = 0f;
}
let _e715 = phi_5597_;
let _e721 = u_1;
let _e722 = (_e721 + ((vec2<f32>(-(_e701), _e704) * ((0.22f * (fract((_e688 * 0.618f)) - 0.5f)) + _e715)) - (_e515 * (0.25f + _e522))));
u_1 = (_e722 * inverseSqrt(max(dot(_e722, _e722), 0.0001f)));
param_38 = _e684;
let _e727 = rpHere_f((&param_38));
if (_e727 < 0.02f) {
continue;
}
let _e729 = u_1;
let _e730 = dot(_e532, _e729);
let _e731 = u_1[0u];
let _e733 = q_1[1u];
let _e735 = u_1[1u];
let _e737 = q_1[0u];
if (_e730 < 0f) {
continue;
}
let _e741 = min(_e730, 1.2f);
let _e742 = (select(-1f, 1f, _e671) * ((0.15f * (1f - clamp(-(_e634), 0f, 1f))) + (0.3f * clamp(_e634, 0f, 1f))));
let _e749 = given.uBands[_e687];
let _e751 = given.uLevel;
let _e765 = (_e742 * (1.6f - (2.3f * _e741)));
let _e770 = ((((_e731 * _e733) - (_e735 * _e737)) - (((_e742 * _e741) * (1.6f - (1.15f * _e741))) + (((0.018f + (0.03f * _e751)) * sin((((_e730 * 3.2f) - (_e509 * 0.35f)) + (_e688 * 1.9f)))) * _e741))) / (1f + ((0.45f * _e765) * _e765)));
let _e775 = cos((((_e730 * 2.1f) + (_e688 * 2.3f)) + (0.6f * sin((_e509 * 0.19f)))));
param_39 = (_e730 * 1.1111112f);
let _e777 = u_1;
param_40 = _e777;
let _e778 = rpPass_f((&param_39), (&param_40));
let _e787 = given.uEnergy;
let _e796 = given.uTexture;
let _e807 = ((((_e631 * (0.014f + (0.105f * _e730))) * (0.62f + ((0.38f * _e775) * _e775))) * ((0.8f + ((0.35f + (0.5f * _e787)) * _e749)) + (0.25f * _e778))) + (((0.0035f * _e796) * (0.2f + _e730)) * sin((((_e730 * 34f) - (_e509 * 2f)) + (_e688 * 2f)))));
let _e810 = given.uOwn[6i];
let _e811 = clamp(_e810, 0f, 1f);
phi_5599_ = _e807;
if (_e811 > 0f) {
let _e813 = (_e730 + 0.04f);
let _e818 = ((fract((log2(_e813) * 2.3f)) * 2f) - 1f);
phi_5599_ = mix(_e807, max((0.0025f + (0.004f * _e730)), ((((0.1f + (0.05f * _e749)) * _e813) * (0.6f + (0.4f * _e631))) * sqrt(max((1f - (_e818 * _e818)), 0f)))), _e811);
}
let _e835 = phi_5599_;
let _e837 = (max(_e835, 0.002f) * _e727);
param_41 = (abs(_e770) - _e837);
let _e842 = rpIn_f((&param_41));
if (_e842 <= 0f) {
continue;
}
let _e847 = vec4<f32>(_e730, clamp((_e770 / _e837), -1f, 1f), _e842, (_e688 + (0.9f * clamp(_e778, 0f, 1f))));
let _e849 = first[3u];
if (_e849 < 0f) {
first = _e847;
} else {
let _e852 = second[3u];
if (_e852 < 0f) {
second = _e847;
}
}
continue;
} else {
break;
}
continuing {
phi_5583_ = (_e684 + 1i);
}
}
phi_5589_ = _e668;
phi_5585_ = _e670;
phi_5584_ = 0i;
loop {
let _e856 = phi_5589_;
let _e858 = phi_5585_;
let _e860 = phi_5584_;
local_2 = _e856;
local_3 = _e858;
if (_e860 < 2i) {
let _e863 = first;
let _e864 = second;
let _e866 = select(_e864, _e863, vec4((_e860 == 0i)));
m_2 = _e866;
let _e868 = m_2[3u];
if (_e868 < 0f) {
break;
}
param_42 = _e866;
param_43 = exp((_e537 * -3f));
let _e870 = rpCloth_f((&param_42), (&param_43), (&param_44));
let _e871 = param_44;
let _e875 = m_2[2u];
let _e878 = m_2[2u];
let _e880 = m_2[2u];
local_4 = (_e856 + (((_e858 * _e870) * 0.78f) * _e875));
local_5 = (_e858 * (vec3((1f - _e878)) + (mix(vec3<f32>(0.25f, 0.25f, 0.25f), _e871, vec3<f32>(0.8f, 0.8f, 0.8f)) * (_e880 * 0.22f))));
continue;
} else {
break;
}
continuing {
let _e966 = local_4;
phi_5589_ = _e966;
let _e969 = local_5;
phi_5585_ = _e969;
phi_5584_ = (_e860 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e953 = local_2;
phi_5565_ = _e953;
let _e956 = local_3;
phi_5564_ = _e956;
phi_5563_ = (_e657 + 1i);
}
}
let _e889 = (*p_4);
param_45 = _e889;
param_46 = vec2<f32>(0.33f, 0.2f);
let _e890 = rpSky_f((&param_45), (&param_46));
let _e892 = local;
let _e895 = local_1;
param_47 = 0f;
param_48 = 0.035f;
param_49 = (_e569 - _e563);
let _e898 = rpFall_f((&param_47), (&param_48), (&param_49));
let _e904 = ((_e895 + (_e892 * _e890)) * (1f - ((0.35f * _e898) * smoothstep(-0.02f, 0.05f, (_e543 - _e528)))));
phi_4550_ = _e571;
if _e571 {
phi_4550_ = (_e543 > (_e528 - 0.05f));
}
let _e908 = phi_4550_;
phi_5576_ = _e904;
if _e908 {
let _e919 = (_e563 * 1.09f);
param_50 = (_e569 - _e919);
let _e921 = rpIn_f((&param_50));
let _e928 = rpPx;
param_51 = asin(clamp((_e554 / _e919), -1f, 1f));
param_52 = _e616;
param_53 = ((_e928 * 14f) / (1.1f - abs(_e565)));
let _e933 = rpPlaitCloth_f((&param_51), (&param_52), (&param_53));
phi_5576_ = mix(_e904, (((_e933 * _e614) * 1.15f) * _e568), vec3((_e921 * smoothstep(-0.0025f, 0.0025f, (_e543 - (_e528 + (0.03f * ((abs((fract(((_e618 * 1.2732395f) + 0.5f)) - 0.5f)) * 2f) - 0.5f))))))));
}
let _e940 = phi_5576_;
let _e942 = given.uTone;
return (_e940 * (0.96f + (0.06f * _e942)));
}
fn hash22_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_54: vec2<f32>;
var param_55: vec2<f32>;
let _e464 = (*p_5);
param_54 = _e464;
let _e465 = hash21_f((&param_54));
let _e466 = (*p_5);
param_55 = ((_e466 + vec2(_e465)) + vec2<f32>(17.3f, 17.3f));
let _e470 = hash21_f((&param_55));
return vec2<f32>(_e465, _e470);
}
fn rpGreen_f(p_6: ptr<function, vec2<f32>>, foot: ptr<function, vec2<f32>>, ring: ptr<function, f32>) -> vec3<f32> {
var m_3: vec2<f32>;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var phi_5243_: vec3<f32>;
param_56 = 0.42f;
let _e473 = rot_f((&param_56));
let _e474 = (*p_6);
let _e475 = (_e473 * _e474);
m_3 = _e475;
let _e477 = m_3[0u];
let _e481 = (*p_6);
param_57 = (_e481 * 9f);
let _e483 = noise_f((&param_57));
param_58 = (_e475 * vec2<f32>(150f, 55f));
let _e485 = noise_f((&param_58));
let _e493 = (*p_6);
let _e494 = (*foot);
let _e496 = length((_e493 - _e494));
let _e497 = (*ring);
let _e498 = (_e496 - _e497);
let _e508 = (exp(((_e498 * -16.666668f) * (_e498 * 16.666668f))) + (0.8f * exp(((-(_e496) * _e496) * 180f))));
let _e540 = given.uOwn[5i];
let _e547 = mix(mix(mix((mix(vec3<f32>(0.58f, 0.69f, 0.4f), vec3<f32>(0.72f, 0.79f, 0.5f), vec3(smoothstep(-0.25f, 0.25f, sin((_e477 * 26f))))) * ((0.84f + (0.14f * _e483)) + (0.17f * _e485))), (vec3<f32>(0.83f, 0.79f, 0.57f) * (0.88f + (0.22f * _e485))), vec3((0.55f * clamp((_e508 * (0.55f + (0.7f * _e483))), 0f, 1f)))), ((vec3<f32>(0.89f, 0.92f, 0.96f) * ((0.95f + (0.05f * _e483)) + (0.04f * _e485))) * (1f - ((0.14f * clamp(_e508, 0f, 1f)) * (0.4f + _e485)))), vec3(clamp(-(_e540), 0f, 1f))), ((vec3<f32>(0.85f, 0.74f, 0.56f) * ((0.9f + (0.12f * _e483)) + (0.07f * _e485))) * (1f - (0.06f * _e508))), vec3(clamp(_e540, 0f, 1f)));
let _e548 = (*p_6);
let _e549 = (_e548 * 30f);
let _e550 = floor(_e549);
param_59 = (_e550 + vec2<f32>(7f, 7f));
let _e552 = hash21_f((&param_59));
phi_5243_ = _e547;
if (_e552 > 0.72f) {
param_60 = _e550;
let _e556 = hash22_f((&param_60));
let _e562 = rpPx;
let _e564 = rpPx;
param_61 = (0.0034f - _e562);
param_62 = (0.0034f + _e564);
param_63 = (length(((fract(_e549) - vec2<f32>(0.5f, 0.5f)) - ((_e556 - vec2<f32>(0.5f, 0.5f)) * 0.7f))) * 0.033333335f);
let _e566 = rpFall_f((&param_61), (&param_62), (&param_63));
phi_5243_ = mix(_e547, vec3<f32>(0.98f, 0.97f, 0.92f), vec3((((0.85f * _e566) * smoothstep(0.35f, 0.6f, _e483)) * (1f - abs(_e540)))));
}
let _e576 = phi_5243_;
let _e579 = given.uHits;
let _e582 = ((_e496 - 0.14f) - (0.4f * (1f - _e579)));
return (_e576 * (1f + ((0.2f * _e579) * exp(((_e582 * -20f) * (_e582 * 20f))))));
}
fn rpAbove_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var foot_1: vec2<f32>;
var nadir: vec2<f32>;
var end: vec2<f32>;
var axis_1: vec2<f32>;
var bd: vec2<f32>;
var bu: vec2<f32>;
var farA: vec3<f32>;
var nearA: vec3<f32>;
var q_2: vec2<f32>;
var qs: vec2<f32>;
var swap: vec3<f32>;
var th_1: vec2<f32>;
var sn: vec2<f32>;
var ps: vec2<f32>;
var here: vec3<f32>;
var strip: vec4<f32>;
var evenU: vec2<f32>;
var oddU: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: i32;
var dp: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var v: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: i32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: i32;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: i32;
var param_81: i32;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: i32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var rp: vec2<f32>;
var param_96: f32;
var ch: vec2<f32>;
var param_97: i32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: i32;
var param_104: f32;
var param_105: f32;
var aw: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: i32;
var param_111: f32;
var param_112: f32;
var param_113: i32;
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
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var g: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var fl: vec2<f32>;
var param_143: i32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var phi_1316_: bool;
var phi_1317_: bool;
var phi_5246_: bool;
var phi_5328_: vec3<f32>;
var phi_5313_: vec3<f32>;
var phi_5296_: vec2<f32>;
var phi_5284_: i32;
var phi_5271_: f32;
var phi_5260_: vec3<f32>;
var phi_5247_: f32;
var phi_5244_: i32;
var phi_5355_: vec2<f32>;
var phi_5381_: vec3<f32>;
var phi_5374_: f32;
var phi_5368_: f32;
var phi_5356_: i32;
var phi_5468_: vec2<f32>;
var phi_5449_: i32;
var phi_5364_: f32;
var phi_5365_: f32;
var phi_5406_: f32;
var phi_5542_: f32;
var phi_5474_: vec2<f32>;
var phi_5455_: i32;
var phi_5558_: vec3<f32>;
var phi_5385_: f32;
var phi_5386_: f32;
var phi_1887_: bool;
var phi_5553_: vec3<f32>;
var phi_5552_: vec3<f32>;
var phi_5414_: f32;
var phi_5538_: f32;
var phi_5550_: vec3<f32>;
var phi_5539_: f32;
var phi_5537_: f32;
var phi_5470_: vec2<f32>;
var phi_5451_: i32;
var phi_5359_: vec3<f32>;
var phi_5504_: vec3<f32>;
var phi_5485_: vec3<f32>;
var local_6: f32;
var local_7: f32;
var phi_5251_: f32;
var phi_5254_: f32;
var phi_5252_: vec2<f32>;
var phi_5263_: vec3<f32>;
var phi_5255_: i32;
var phi_5262_: vec3<f32>;
var local_8: vec3<f32>;
var phi_5264_: vec3<f32>;
var phi_5302_: vec3<f32>;
var local_9: f32;
var phi_5276_: f32;
var local_10: i32;
var local_11: i32;
var local_12: vec2<f32>;
var local_13: vec2<f32>;
var phi_5303_: vec3<f32>;
var phi_5336_: vec3<f32>;
var phi_2939_: bool;
var phi_5338_: vec3<f32>;
var phi_5337_: vec3<f32>;
var phi_5342_: vec3<f32>;
var phi_5339_: f32;
var phi_5344_: vec3<f32>;
var phi_5343_: i32;
var phi_5349_: f32;
var phi_5351_: vec3<f32>;
var local_14: vec3<f32>;
var phi_5347_: vec3<f32>;
var phi_5345_: f32;
var phi_5348_: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec2<f32>;
var local_18: i32;
var local_19: f32;
var local_20: vec3<f32>;
var local_21: f32;
var local_22: f32;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: vec3<f32>;
var local_29: vec3<f32>;
let _e581 = given.uOwn[4i];
let _e583 = exp2((-0.55f * _e581));
foot_1 = vec2<f32>(-0.13f, -0.035f);
let _e586 = given.uOwn[7i];
let _e587 = clamp(_e586, 0f, 1f);
let _e590 = vec2<f32>(1f, (1f - (0.55f * _e587)));
let _e591 = (_e586 != 0f);
if _e591 {
let _e597 = foot_1;
foot_1 = (_e597 + ((vec2<f32>(0.1f, -0.19f) * _e587) + (vec2<f32>(0.1f, 0.035f) * clamp(-(_e586), 0f, 1f))));
}
let _e599 = foot_1;
let _e603 = (*p_7);
(*p_7) = (((_e599 * (1f - _e583)) * 0.6f) + (_e603 * _e583));
let _e609 = given.uRes[1u];
rpPx = ((_e583 * 1.1f) / _e609);
nadir = vec2<f32>(-0.34f, -0.17f);
if _e591 {
let _e611 = nadir;
let _e612 = foot_1;
let _e618 = foot_1[0u];
nadir = mix(mix(_e611, _e612, vec2(clamp(-(_e586), 0f, 1f))), vec2<f32>(_e618, -1.5f), vec2(_e587));
}
let _e622 = foot_1;
let _e624 = clamp(-(_e586), 0f, 1f);
let _e633 = given.uDrone;
let _e638 = given.uTime;
let _e645 = ((_e622 + mix(mix(vec2<f32>(0.175f, 0.11f), vec2<f32>(0.03f, 0.06f), vec2(_e624)), vec2<f32>(0.06f, 0.56f), vec2(_e587))) + (vec2<f32>(sin((_e638 * 0.17f)), cos((_e638 * 0.13f))) * ((1f - (0.7f * _e624)) * (0.012f + (0.035f * _e633)))));
let _e649 = given.uSpace;
let _e653 = rpPlait;
let _e659 = (((0.365f * ((1f + (0.06f * _e633)) + (0.05f * _e649))) * (1f - (0.16f * _e653))) * (1f + (0.5f * _e587)));
let _e660 = rpPlait;
let _e661 = mix(0.94f, 0.56f, _e660);
let _e663 = mix(_e622, _e645, vec2(_e661));
end = _e663;
let _e665 = normalize((_e645 - _e622));
axis_1 = _e665;
let _e666 = rpGold;
let _e669 = ((vec2<f32>(0.89838433f, -0.43921015f) * mix(0.075f, 0.14f, _e666)) * _e590);
let _e670 = length(_e669);
let _e671 = (_e669 * 6f);
let _e673 = (_e622 + (_e671 * _e661));
let _e675 = given.uMid;
let _e681 = given.uOwn[2i];
let _e683 = clamp(-(_e681), 0f, 1f);
let _e686 = ((0.12f * (1f + (0.3f * _e675))) * (1f - (0.8f * _e683)));
let _e687 = rpPlait;
let _e697 = given.uOwn[1i];
let _e699 = exp2((1.5f * _e697));
bd = vec2<f32>(0f, 0f);
bu = vec2<f32>(1f, 0f);
farA = vec3<f32>(0f, 9f, 0f);
nearA = vec3<f32>(0f, 9f, 0f);
let _e703 = (*p_7);
let _e704 = (_e703 - _e663);
q_2 = _e704;
let _e705 = (*p_7);
let _e706 = (_e705 - _e673);
qs = _e706;
let _e707 = rpTurn;
swap = cos((vec3((8f * _e707)) + vec3<f32>(0f, -0.45f, -0.9f)));
let _e712 = rpTurn;
let _e714 = rpTurn;
th_1 = vec2<f32>(cos(_e712), sin(_e714));
let _e718 = (_e669 / vec2(_e670));
sn = _e718;
let _e719 = (*p_7);
let _e720 = (_e719 - _e622);
ps = _e720;
let _e721 = (_e670 * 6f);
let _e722 = dot(_e720, _e718);
let _e725 = clamp((_e722 / (_e721 * _e661)), 0f, 1f);
let _e730 = given.uPhrase;
let _e732 = (((_e659 * (1.03f + _e686)) + 0.04f) + (0.075f * _e730));
let _e738 = (length((_e720 - (_e718 * clamp(_e722, 0f, (_e670 * 1.3f))))) < _e732);
phi_1317_ = _e738;
if !(_e738) {
let _e740 = (_e725 > 0f);
phi_1316_ = _e740;
if _e740 {
phi_1316_ = (length((_e720 - (((_e718 * _e721) * _e661) * _e725))) < (mix(_e732, 0.06f, _e725) + 0.12f));
}
let _e750 = phi_1316_;
phi_1317_ = _e750;
}
let _e752 = phi_1317_;
let _e753 = (_e587 > 0f);
phi_5246_ = _e752;
if _e753 {
phi_5246_ = true;
}
let _e755 = phi_5246_;
phi_5328_ = vec3<f32>(0f, 0f, 0f);
phi_5313_ = vec3<f32>(0f, 0f, 0f);
phi_5296_ = vec2<f32>(0f, 0f);
phi_5284_ = 0i;
phi_5271_ = 0.0032f;
phi_5260_ = vec3<f32>(0f, 0f, 0f);
phi_5247_ = 0f;
phi_5244_ = 0i;
loop {
let _e757 = phi_5328_;
let _e759 = phi_5313_;
let _e761 = phi_5296_;
let _e763 = phi_5284_;
let _e765 = phi_5271_;
let _e767 = phi_5260_;
let _e769 = phi_5247_;
let _e771 = phi_5244_;
local_6 = _e769;
local_7 = _e769;
local_22 = _e769;
local_8 = _e767;
local_9 = _e765;
local_10 = _e763;
local_11 = _e763;
local_12 = _e761;
local_13 = _e761;
local_25 = _e759;
local_26 = _e757;
local_27 = _e757;
local_28 = _e759;
if ((_e771 < 2i) && _e755) {
let _e774 = (_e771 == 0i);
let _e775 = select(-1f, 1f, _e774);
here = vec3<f32>(0f, 9f, 0f);
strip = vec4<f32>(0f, 0f, 0f, 0f);
let _e777 = th_1[0u];
let _e779 = th_1[1u];
evenU = vec2<f32>(_e777, (_e775 * _e779));
if _e774 {
param_64 = 1.0104f;
let _e782 = rot_f((&param_64));
let _e783 = evenU;
phi_5355_ = (_e782 * _e783);
} else {
param_65 = 0.7853982f;
let _e785 = rot_f((&param_65));
let _e786 = evenU;
phi_5355_ = (_e785 * _e786);
}
let _e789 = phi_5355_;
oddU = _e789;
phi_5381_ = _e767;
phi_5374_ = _e765;
phi_5368_ = _e769;
phi_5356_ = 0i;
phi_5468_ = _e761;
phi_5449_ = _e763;
loop {
let _e791 = phi_5381_;
let _e793 = phi_5374_;
let _e795 = phi_5368_;
let _e797 = phi_5356_;
let _e799 = phi_5468_;
let _e801 = phi_5449_;
local_17 = _e799;
local_18 = _e801;
local_19 = _e793;
local_20 = _e791;
local_21 = _e795;
if (_e797 < 8i) {
let _e804 = ((_e771 * 8i) + _e797);
let _e805 = f32(_e804);
let _e807 = ((_e797 & 1i) == 1i);
let _e808 = oddU;
let _e809 = evenU;
let _e811 = select(_e809, _e808, vec2(_e807));
if _e807 {
let _e813 = oddU[1u];
let _e816 = oddU[0u];
oddU = vec2<f32>(-(_e813), _e816);
} else {
let _e819 = evenU[1u];
let _e822 = evenU[0u];
evenU = vec2<f32>(-(_e819), _e822);
}
param_66 = _e797;
let _e824 = rpHere_f((&param_66));
if (_e824 < 0.02f) {
phi_5550_ = _e791;
phi_5539_ = _e793;
phi_5537_ = _e795;
phi_5470_ = _e799;
phi_5451_ = _e801;
continue;
}
if (_e771 == 1i) {
let _e829 = swap[1u];
phi_5365_ = _e829;
} else {
if _e807 {
let _e831 = swap[2u];
phi_5364_ = _e831;
} else {
let _e833 = swap[0u];
phi_5364_ = _e833;
}
let _e835 = phi_5364_;
phi_5365_ = _e835;
}
let _e837 = phi_5365_;
let _e850 = foot_1;
let _e853 = (_e850 + ((_e811 * ((_e659 * ((1f + ((_e775 * _e686) * _e837)) + (0.03f * (fract((_e805 * 0.618f)) - 0.5f)))) + (select(0f, 0.075f, (_e804 == 5i)) * _e730))) * _e590));
let _e854 = (*p_7);
let _e855 = (_e854 - _e853);
dp = _e855;
let _e856 = dot(_e855, _e855);
let _e857 = (_e670 * 1.2f);
let _e858 = (_e857 + 0.03f);
phi_5406_ = _e795;
if (_e856 < (_e858 * _e858)) {
let _e861 = dot(_e855, _e718);
let _e863 = dp[0u];
let _e865 = sn[1u];
let _e868 = dp[1u];
let _e870 = sn[0u];
let _e875 = clamp((_e861 / _e857), 0f, 1f);
param_67 = (-0.003f - (0.004f * _e875));
param_68 = (0.004f + (0.008f * _e875));
param_69 = ((abs(((_e863 * _e865) - (_e868 * _e870))) - (mix(0.026f, 0.007f, smoothstep(0f, 0.75f, _e875)) + (0.008f * smoothstep(0.78f, 0.86f, _e875)))) + (max(0f, max(-(_e861), (_e861 - _e857))) * 1.2f));
let _e892 = rpFall_f((&param_67), (&param_68), (&param_69));
phi_5406_ = max(_e795, (0.85f * _e892));
}
let _e896 = phi_5406_;
phi_5542_ = _e793;
phi_5474_ = _e799;
phi_5455_ = _e801;
if ((_e856 < _e793) && (_e824 > 0.4f)) {
bd = (_e855 * vec2<f32>(0.7692308f, 0.7692308f));
bu = _e811;
let _e901 = nadir;
phi_5542_ = _e856;
phi_5474_ = ((_e853 - _e901) * 0.035f);
phi_5455_ = _e804;
}
let _e905 = phi_5542_;
let _e907 = phi_5474_;
let _e909 = phi_5455_;
let _e911 = (_e853 - (_e811 * 0.018f));
let _e912 = (_e911 - _e663);
v = _e912;
let _e914 = max(dot(_e912, _e912), 0.00001f);
let _e916 = (dot(_e704, _e912) / _e914);
let _e918 = ((_e775 * (((0.15f + (0.03f * _e687)) * (1f - _e683)) + (0.1f * clamp(_e681, 0f, 1f)))) * 4f);
phi_5552_ = _e791;
if ((_e916 > 0f) && (_e916 < 1f)) {
let _e922 = sqrt(_e914);
let _e924 = (_e916 * (1f - _e916));
let _e926 = v[0u];
let _e928 = nadir[1u];
let _e930 = end[1u];
let _e934 = v[1u];
let _e936 = nadir[0u];
let _e938 = end[0u];
let _e944 = v[0u];
let _e946 = q_2[1u];
let _e948 = v[1u];
let _e950 = q_2[0u];
let _e957 = ((((_e944 * _e946) - (_e948 * _e950)) / _e922) - (((_e918 * _e922) + ((0.045f * ((_e926 * (_e928 - _e930)) - (_e934 * (_e936 - _e938)))) / _e922)) * _e924));
phi_5553_ = _e791;
if (abs(_e957) < (0.035f + (0.03f * _e699))) {
let _e971 = given.uLow;
let _e977 = (_e918 * (1f - (2f * _e916)));
let _e986 = cos((((_e916 * 4f) + (_e805 * 1.7f)) + (0.5f * sin((_e638 * 0.23f)))));
param_70 = _e916;
param_71 = _e811;
let _e987 = rpPass_f((&param_70), (&param_71));
let _e990 = given.uBands[_e804];
let _e998 = given.uEnergy;
let _e1005 = (((_e699 * mix(0.0145f, 0.0115f, _e916)) * (0.38f + (0.62f * abs(_e986)))) * ((0.85f + ((0.4f + (0.5f * _e998)) * _e990)) + (0.8f * _e987)));
let _e1007 = given.uTexture;
let _e1009 = given.uKeys;
let _e1020 = (((_e957 - (((0.018f * _e924) * sin((((_e916 * 5f) - (_e638 * 0.6f)) + (_e805 * 1.9f)))) * (1f + _e971))) / (1f + ((0.4f * _e977) * _e977))) + (((0.0032f * (_e1007 + (0.6f * _e1009))) * _e916) * sin((((_e916 * 30f) - (_e638 * 2.2f)) + _e805))));
let _e1023 = given.uOwn[6i];
let _e1024 = clamp(_e1023, 0f, 1f);
phi_5558_ = _e791;
phi_5385_ = _e1005;
if (_e1024 > 0f) {
let _e1030 = (((fract((_e916 * 7f)) - 0.5f) * _e922) * 0.14285715f);
let _e1039 = (min((0.0165f * _e699), (_e922 * 0.06285714f)) * ((0.85f + (0.6f * _e990)) + (0.5f * _e987)));
let _e1041 = (_e1030 * _e1030);
param_72 = _e804;
let _e1047 = rpDye_f((&param_72));
let _e1050 = ((_e1020 * _e1020) + (_e1041 * 0.4f));
phi_5558_ = (_e791 + ((_e1047 * exp((_e1050 * -900f))) * ((0.35f + (1.2f * _e990)) + _e987)));
phi_5385_ = mix(_e1005, max(0.0011f, sqrt(max(((_e1039 * _e1039) - _e1041), 0f))), _e1024);
}
let _e1061 = phi_5558_;
let _e1063 = phi_5385_;
phi_5386_ = _e1063;
if (_e697 > 0f) {
let _e1067 = smoothstep(0.66f, 1f, _e916);
phi_5386_ = (_e1063 * (1f - ((min((4f * _e697), 0.85f) * _e1067) * _e1067)));
}
let _e1073 = phi_5386_;
let _e1076 = max((_e1073 * _e824), (0.0012f * _e824));
let _e1077 = abs(_e1020);
param_73 = (_e1077 - _e1076);
let _e1079 = rpIn_f((&param_73));
let _e1080 = (_e1079 > 0.5f);
phi_1887_ = _e1080;
if !(_e1080) {
let _e1084 = here[1u];
phi_1887_ = ((_e1077 / _e1076) < _e1084);
}
let _e1087 = phi_1887_;
if _e1087 {
here[2u] = f32(_e797);
}
let _e1091 = here[1u];
here[1u] = min(_e1091, (_e1077 / _e1076));
let _e1095 = here[0u];
if ((_e1079 > _e1095) || _e1080) {
strip = vec4<f32>(_e916, clamp((_e1020 / _e1076), -1f, 1f), _e986, _e987);
}
let _e1101 = here[0u];
here[0u] = max(_e1101, _e1079);
phi_5553_ = _e1061;
}
let _e1104 = phi_5553_;
phi_5552_ = _e1104;
}
let _e1106 = phi_5552_;
let _e1107 = (_e911 - _e673);
v = _e1107;
let _e1109 = max(dot(_e1107, _e1107), 0.00001f);
let _e1111 = (dot(_e706, _e1107) / _e1109);
phi_5538_ = _e896;
if ((_e1111 > 0f) && (_e1111 < 1f)) {
let _e1115 = inverseSqrt(_e1109);
let _e1117 = v[0u];
let _e1119 = qs[1u];
let _e1122 = v[1u];
let _e1124 = qs[0u];
let _e1135 = mix(0.01f, 0.0022f, _e1111);
let _e1136 = ((_e699 * mix(0.0068f, 0.006f, _e1111)) * _e824);
let _e1139 = given.uOwn[6i];
let _e1140 = clamp(_e1139, 0f, 1f);
phi_5414_ = _e1136;
if (_e1140 > 0f) {
phi_5414_ = (_e1136 * (1f - ((0.75f * _e1140) * abs(sin((_e1111 * 22f))))));
}
let _e1150 = phi_5414_;
param_74 = -(_e1135);
param_75 = _e1135;
param_76 = (abs(((((_e1117 * _e1119) - (_e1122 * _e1124)) * _e1115) - (((_e918 / _e1115) * _e1111) * (1f - _e1111)))) - _e1150);
let _e1158 = rpFall_f((&param_74), (&param_75), (&param_76));
phi_5538_ = (_e896 + ((((1f - _e896) * 0.42f) * mix(0.4f, 1f, _e1111)) * _e1158));
}
let _e1162 = phi_5538_;
phi_5550_ = _e1106;
phi_5539_ = _e905;
phi_5537_ = _e1162;
phi_5470_ = _e907;
phi_5451_ = _e909;
continue;
} else {
break;
}
continuing {
let _e1164 = phi_5550_;
let _e1166 = phi_5539_;
let _e1168 = phi_5537_;
let _e1170 = phi_5470_;
let _e1172 = phi_5451_;
phi_5381_ = _e1164;
phi_5374_ = _e1166;
phi_5368_ = _e1168;
phi_5356_ = (_e797 + 1i);
phi_5468_ = _e1170;
phi_5449_ = _e1172;
}
}
let _e1176 = here[2u];
let _e1178 = ((_e771 * 8i) + i32(_e1176));
let _e1180 = strip[1u];
let _e1182 = strip[2u];
let _e1185 = given.uBands[_e1178];
param_77 = _e1178;
let _e1186 = rpDye_f((&param_77));
param_78 = _e1186;
let _e1188 = strip[0u];
param_79 = _e1188;
param_80 = _e1178;
let _e1189 = rpStain_f((&param_78), (&param_79), (&param_80));
let _e1200 = (1f - (_e1180 * _e1180));
let _e1205 = given.uPad;
let _e1210 = given.uEnergy;
let _e1214 = strip[3u];
let _e1218 = strip[3u];
let _e1220 = (((_e1189 * ((0.78f + (0.28f * smoothstep(-0.12f, 0.12f, (_e1182 + (0.3f * _e1180))))) + (((((0.22f * _e1182) * _e1182) * _e1182) * _e1182) * _e1200))) * (((1f + (0.22f * _e1205)) + ((0.25f * _e1185) * _e1210)) + (0.5f * _e1214))) + (vec3<f32>(0.3f, 0.27f, 0.2f) * _e1218));
let _e1223 = given.uOwn[6i];
let _e1224 = clamp(_e1223, 0f, 1f);
phi_5359_ = _e1220;
if (_e1224 > 0f) {
param_81 = _e1178;
let _e1226 = rpDye_f((&param_81));
param_82 = _e1226;
let _e1227 = strip[0u];
param_83 = _e1227;
param_84 = _e1178;
let _e1228 = rpStain_f((&param_82), (&param_83), (&param_84));
let _e1234 = strip[3u];
let _e1237 = rpDusk;
let _e1241 = rpDusk;
phi_5359_ = mix(_e1220, ((((_e1228 * (0.62f + (0.55f * _e1200))) * ((1f + (0.4f * _e1185)) + _e1234)) * (0.95f + (0.8f * _e1237))) + ((vec3<f32>(0.5f, 0.36f, 0.2f) * (0.06f + (0.2f * _e1241))) * _e1200)), vec3(_e1224));
}
let _e1250 = phi_5359_;
let _e1252 = here[0u];
let _e1253 = strip[0u];
let _e1262 = (_e1250 * ((_e1252 * mix(0.5f, 1f, smoothstep(0f, 0.16f, _e1253))) * (1f - (0.12f * smoothstep(0.7f, 0.8f, abs(_e1180))))));
if _e774 {
let _e1263 = here;
nearA = _e1263;
phi_5504_ = _e757;
phi_5485_ = _e1262;
} else {
let _e1264 = here;
farA = _e1264;
phi_5504_ = _e1262;
phi_5485_ = _e759;
}
let _e1266 = phi_5504_;
let _e1268 = phi_5485_;
local_15 = _e1266;
local_16 = _e1268;
continue;
} else {
break;
}
continuing {
let _e2004 = local_15;
phi_5328_ = _e2004;
let _e2007 = local_16;
phi_5313_ = _e2007;
let _e2010 = local_17;
phi_5296_ = _e2010;
let _e2013 = local_18;
phi_5284_ = _e2013;
let _e2016 = local_19;
phi_5271_ = _e2016;
let _e2019 = local_20;
phi_5260_ = _e2019;
let _e2022 = local_21;
phi_5247_ = _e2022;
phi_5244_ = (_e771 + 1i);
}
}
let _e1270 = (_e722 / _e721);
let _e1272 = ps[0u];
let _e1274 = sn[1u];
let _e1277 = ps[1u];
let _e1279 = sn[0u];
let _e1284 = (0.008f * clamp(_e1270, 0f, 1f));
let _e2057 = local_22;
phi_5251_ = _e2057;
if ((_e1270 > -0.02f) && (_e1270 < 1f)) {
let _e1290 = local_6;
param_85 = (-0.002f - _e1284);
param_86 = (0.002f + _e1284);
param_87 = (abs(((_e1272 * _e1274) - (_e1277 * _e1279))) - 0.0065f);
let _e1295 = rpFall_f((&param_85), (&param_86), (&param_87));
let _e1298 = local_7;
phi_5251_ = (_e1298 + (((1f - _e1290) * 0.85f) * _e1295));
}
let _e1301 = phi_5251_;
param_88 = -0.008f;
param_89 = 0.01f;
param_90 = (abs((length((_e720 - _e671)) - 0.052f)) - 0.013f);
let _e1309 = rpFall_f((&param_88), (&param_89), (&param_90));
let _e1311 = (_e1301 + (((1f - _e1301) * 0.8f) * _e1309));
let _e1312 = (*p_7);
let _e1315 = length(((_e1312 - vec2<f32>(-0.98f, 0.52f)) * vec2<f32>(0.85f, 1f)));
phi_5254_ = _e1311;
if (_e1315 < 1f) {
let _e1317 = (*p_7);
param_91 = ((_e1317 * 5.5f) + vec2<f32>((0.1f * sin((_e638 * 0.11f))), 4f));
let _e1324 = noise_f((&param_91));
let _e1325 = (*p_7);
param_92 = (_e1325 * 15f);
let _e1327 = noise_f((&param_92));
phi_5254_ = (_e1311 + (((1f - _e1311) * 0.7f) * (1f - smoothstep(0.42f, 0.72f, (_e1315 + (0.36f * ((_e1324 + (0.5f * _e1327)) - 0.75f)))))));
}
let _e1340 = phi_5254_;
let _e1341 = rpGold;
let _e1344 = rpDusk;
let _e1346 = mix(mix(vec3<f32>(0.4f, 0.53f, 0.6f), vec3<f32>(0.4f, 0.36f, 0.5f), vec3(_e1341)), vec3<f32>(0.5f, 0.56f, 0.74f), vec3(_e1344));
let _e1347 = rpGold;
let _e1350 = rpDusk;
let _e1353 = (*p_7);
phi_5252_ = _e1353;
if _e753 {
let _e1354 = foot_1;
let _e1355 = (*p_7);
phi_5252_ = (_e1354 + ((_e1355 - _e1354) / _e590));
}
let _e1360 = phi_5252_;
param_93 = _e1360;
let _e1361 = foot_1;
param_94 = _e1361;
param_95 = _e659;
let _e1362 = rpGreen_f((&param_93), (&param_94), (&param_95));
let _e1365 = given.uTone;
let _e1371 = (_e1362 * mix(vec3<f32>(1f, 1f, 1f), _e1346, vec3((clamp(_e1340, 0f, 1f) * (0.88f + (0.12f * _e1365))))));
param_96 = 0.35f;
let _e1372 = rot_f((&param_96));
let _e1374 = (_e1372 * (_e1360 - vec2<f32>(0.52f, -0.38f)));
rp = _e1374;
let _e1376 = rp[0u];
let _e1380 = rp[1u];
let _e1383 = max((abs(_e1376) - 0.115f), (abs(_e1380) - 0.06f));
phi_5262_ = _e1371;
if (_e1383 < 0.1f) {
ch = abs((fract((_e1374 * 25f)) - vec2<f32>(0.5f, 0.5f)));
param_97 = 0i;
let _e1389 = rpDye_f((&param_97));
let _e1392 = given.uOwn[3i];
let _e1397 = ch[0u];
let _e1398 = smoothstep(0.2f, 0.3f, _e1397);
let _e1401 = ch[1u];
let _e1402 = smoothstep(0.2f, 0.3f, _e1401);
param_98 = _e1383;
let _e1408 = rpIn_f((&param_98));
phi_5263_ = mix(_e1371, mix(vec3<f32>(0.9f, 0.87f, 0.79f), mix(vec3<f32>(0.2f, 0.36f, 0.6f), _e1389, vec3(abs(_e1392))), vec3((0.5f * (_e1398 + _e1402)))), vec3(_e1408));
phi_5255_ = 0i;
loop {
let _e1412 = phi_5263_;
let _e1414 = phi_5255_;
local_24 = _e1412;
if (_e1414 < 6i) {
let _e1416 = f32(_e1414);
let _e1423 = (_e1374 - vec2<f32>((-0.085f + (0.034f * _e1416)), (0.026f * sin((_e1416 * 2.7f)))));
param_99 = 0.35f;
let _e1424 = rot_f((&param_99));
let _e1425 = (_e1424 * _e718);
let _e1426 = dot(_e1423, _e1425);
param_100 = -0.004f;
param_101 = 0.004f;
param_102 = (length((_e1423 - (_e1425 * clamp(_e1426, 0f, 0.035f)))) - 0.0095f);
let _e1432 = rpFall_f((&param_100), (&param_101), (&param_102));
param_103 = ((_e1414 * 3i) + 2i);
let _e1438 = rpDye_f((&param_103));
param_104 = (length((_e1423 * vec2<f32>(1f, 1.25f))) - 0.0125f);
let _e1445 = rpIn_f((&param_104));
param_105 = (length((_e1423 + (_e1425 * 0.003f))) - 0.0092f);
let _e1459 = rpIn_f((&param_105));
local_23 = mix(mix((_e1412 * (1f - (0.6f * _e1432))), (_e1438 * (0.85f - (18f * _e1426))), vec3(_e1445)), (mix(vec3<f32>(0.92f, 0.8f, 0.52f), vec3<f32>(0.3f, 0.2f, 0.14f), vec3(f32((_e1414 & 1i)))) * (0.95f - (30f * _e1426))), vec3(_e1459));
continue;
} else {
break;
}
continuing {
let _e2062 = local_23;
phi_5263_ = _e2062;
phi_5255_ = (_e1414 + 1i);
}
}
let _e2066 = local_24;
phi_5262_ = _e2066;
}
let _e1464 = phi_5262_;
let _e1467 = given.uOwn[6i];
let _e1468 = clamp(_e1467, 0f, 1f);
phi_5264_ = _e1464;
if (_e1468 > 0f) {
let _e1470 = rpDusk;
let _e1475 = local_8;
phi_5264_ = (_e1464 + (((min(_e1475, vec3<f32>(1.6f, 1.6f, 1.6f)) * (_e1468 * (0.04f + (0.75f * _e1470)))) * (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e1464 * 0.6f))) * vec3<f32>(1.1f, 0.85f, 0.6f)));
}
let _e1484 = phi_5264_;
param_106 = -0.3f;
let _e1485 = rot_f((&param_106));
let _e1486 = (*p_7);
aw = (_e1485 * (_e1486 - vec2<f32>(0.86f, 0.47f)));
let _e1490 = aw[0u];
let _e1494 = aw[1u];
let _e1497 = max((-0.2f - _e1490), (-0.15f - _e1494));
phi_5302_ = _e1484;
if (_e1497 < 0.15f) {
let _e1499 = aw[0u];
let _e1502 = aw[1u];
param_107 = -0.008f;
param_108 = 0.008f;
param_109 = max((-0.18f - _e1499), (-0.21f - _e1502));
let _e1506 = rpFall_f((&param_107), (&param_108), (&param_109));
let _e1511 = aw[0u];
param_110 = 0i;
let _e1515 = rpDye_f((&param_110));
let _e1518 = given.uOwn[3i];
let _e1525 = aw[0u];
param_111 = (_e1497 + (0.006f * abs(sin((_e1525 * 35f)))));
let _e1531 = rpIn_f((&param_111));
phi_5302_ = mix((_e1484 * mix(vec3<f32>(1f, 1f, 1f), _e1346, vec3((0.8f * _e1506)))), mix(vec3<f32>(0.95f, 0.92f, 0.84f), mix(_e1515, vec3<f32>(0.62f, 0.55f, 0.44f), vec3(clamp(-(_e1518), 0f, 1f))), vec3(smoothstep(-0.12f, 0.12f, sin((_e1511 * 70f))))), vec3(_e1531));
}
let _e1535 = phi_5302_;
let _e1537 = local_9;
phi_5303_ = _e1535;
if (_e1537 < 0.0032f) {
let _e1539 = bd;
let _e1540 = length(_e1539);
if (_e1540 > 0.00001f) {
let _e1543 = bd[1u];
let _e1545 = bd[0u];
phi_5276_ = atan2(_e1543, _e1545);
} else {
phi_5276_ = 0f;
}
let _e1548 = phi_5276_;
let _e1552 = local_10;
let _e1554 = ((_e1548 * 9f) + f32(_e1552));
param_112 = ((_e1540 - 0.0225f) - (0.0012f * sin((_e1554 + (_e638 * 0.8f)))));
let _e1560 = rpIn_f((&param_112));
let _e1562 = local_11;
param_113 = _e1562;
let _e1563 = rpDye_f((&param_113));
let _e1566 = given.uOwn[3i];
let _e1576 = bd;
param_114 = (abs((_e1540 - 0.0185f)) - 0.0022f);
let _e1585 = rpIn_f((&param_114));
let _e1588 = bd;
let _e1590 = local_12;
let _e1592 = (_e1588 - (_e1590 * 0.55f));
let _e1593 = bu;
let _e1596 = bu[1u];
let _e1599 = bu[0u];
let _e1605 = (length((vec2<f32>(dot(_e1592, _e1593), dot(_e1592, vec2<f32>(-(_e1596), _e1599))) * vec2<f32>(1.35f, 1f))) - 0.0115f);
param_115 = _e1605;
let _e1606 = rpIn_f((&param_115));
param_116 = 0f;
param_117 = 0.008f;
param_118 = _e1605;
let _e1607 = rpFall_f((&param_116), (&param_117), (&param_118));
let _e1619 = bd;
let _e1621 = local_13;
let _e1622 = (_e1619 - _e1621);
let _e1623 = length(_e1622);
param_119 = (_e1623 - 0.0096f);
let _e1625 = rpIn_f((&param_119));
param_120 = (abs((_e1623 - 0.0056f)) - 0.0012f);
let _e1635 = rpIn_f((&param_120));
param_121 = 0f;
param_122 = 0.005f;
param_123 = (length((_e1622 - (_e718 * 0.004f))) - 0.0096f);
let _e1642 = rpFall_f((&param_121), (&param_122), (&param_123));
let _e1647 = given.uKeys;
phi_5303_ = mix(_e1535, mix((mix((mix((mix(vec3<f32>(1f, 0.98f, 0.94f), _e1563, vec3((0.12f + (0.6f * abs(_e1566))))) * ((0.97f + (0.07f * sin((_e1554 + 1.3f)))) - (0.26f * dot((_e1576 * vec2<f32>(41.666668f, 41.666668f)), _e718)))), _e1563, vec3(_e1585)) * (1f - (0.35f * _e1607))), (mix(vec3<f32>(0.92f, 0.88f, 0.8f), _e1563, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.9f - (0.3f * dot((_e1592 * vec2<f32>(83.333336f, 83.333336f)), _e718)))), vec3(_e1606)) * (1f - (0.45f * _e1642))), (mix((vec3<f32>(0.9f, 0.77f, 0.47f) * (0.95f - (0.35f * dot((_e1622 * vec2<f32>(104.166664f, 104.166664f)), _e718)))), (_e1563 * 0.8f), vec3(_e1635)) * (1f + (0.4f * _e1647))), vec3(_e1625)), vec3(max(max(_e1560, _e1606), _e1625)));
}
let _e1658 = phi_5303_;
let _e1659 = dot(_e720, _e665);
let _e1660 = foot_1;
let _e1663 = (_e1659 / length((_e645 - _e1660)));
let _e1664 = ps[0u];
let _e1666 = axis_1[1u];
let _e1668 = ps[1u];
let _e1670 = axis_1[0u];
let _e1672 = ((_e1664 * _e1666) - (_e1668 * _e1670));
let _e1675 = clamp(_e1663, 0f, 1f);
let _e1676 = mix(0.0075f, (0.026f - (0.014f * _e587)), _e1675);
let _e1678 = clamp((_e1672 / _e1676), -1f, 1f);
let _e1679 = (_e1678 + 0.35f);
let _e1689 = ((0.62f + (0.46f * sqrt(max((1f - ((_e1679 * _e1679) * 0.55f)), 0f)))) - (0.25f * smoothstep(0.1f, 1f, _e1678)));
let _e1691 = (1f - (0.72f * _e1675));
param_124 = 0.006f;
param_125 = 0.022f;
param_126 = length(_e720);
let _e1697 = rpFall_f((&param_124), (&param_125), (&param_126));
let _e1699 = mix(_e1658, (vec3<f32>(0.3f, 0.25f, 0.17f) * (1f - (12f * _e722))), vec3(_e1697));
phi_5336_ = _e1699;
if (_e1663 < _e661) {
param_127 = (length(vec2<f32>(_e1672, min(_e1659, 0f))) - _e1676);
let _e1706 = rpIn_f((&param_127));
phi_5336_ = mix(_e1699, (vec3<f32>(0.93f, 0.9f, 0.84f) * _e1689), vec3(_e1706));
}
let _e1710 = phi_5336_;
let _e1712 = nearA[2u];
let _e1714 = farA[2u];
let _e1715 = (_e1712 + _e1714);
let _e1720 = ((_e1715 - (floor((_e1715 / 2f)) * 2f)) > 0.5f);
phi_2939_ = _e1720;
if _e1720 {
phi_2939_ = (_e697 < 0.3f);
}
let _e1723 = phi_2939_;
let _e2081 = local_25;
phi_5338_ = _e2081;
let _e2086 = local_27;
phi_5337_ = _e2086;
if _e1723 {
let _e1724 = nearA;
let _e1725 = farA;
nearA = _e1725;
farA = _e1724;
let _e2083 = local_26;
phi_5338_ = _e2083;
let _e2088 = local_28;
phi_5337_ = _e2088;
}
let _e1727 = phi_5338_;
let _e1729 = phi_5337_;
let _e1731 = nearA[1u];
let _e1733 = farA[1u];
param_128 = 1f;
param_129 = 1.7f;
param_130 = min(_e1731, _e1733);
let _e1735 = rpFall_f((&param_128), (&param_129), (&param_130));
let _e1740 = farA[0u];
param_131 = 1f;
param_132 = 1.7f;
let _e1743 = nearA[1u];
param_133 = _e1743;
let _e1744 = rpFall_f((&param_131), (&param_132), (&param_133));
let _e1750 = nearA[0u];
let _e1753 = (((((_e1710 * (1f - (0.18f * _e1735))) * (1f - _e1740)) + (_e1729 * (1f - (0.4f * _e1744)))) * (1f - _e1750)) + _e1727);
phi_5342_ = _e1753;
if ((_e1663 > (_e661 - 0.06f)) && (_e1663 < 1.02f)) {
param_134 = (abs(_e1672) - (_e1676 * 1.06f));
let _e1761 = rpIn_f((&param_134));
param_135 = asin(_e1678);
param_136 = (2.3f / _e1691);
param_137 = 0.1f;
let _e1768 = rpPlaitCloth_f((&param_135), (&param_136), (&param_137));
phi_5342_ = mix(_e1753, ((_e1768 * _e1689) * 1.1f), vec3((_e1761 * smoothstep((_e661 - 0.01f), (_e661 + 0.02f), _e1663))));
}
let _e1774 = phi_5342_;
let _e1775 = (*p_7);
g = ((_e1775 - _e645) * vec2<f32>(0.8333333f, 0.8333333f));
if _e753 {
let _e1781 = g;
g = (_e1781 / (_e590 * (1f - (0.3f * _e587))));
}
let _e1783 = g;
let _e1784 = length(_e1783);
phi_5347_ = _e1774;
if (_e1784 < 0.13f) {
if (_e1784 > 0.00001f) {
let _e1788 = g[1u];
let _e1790 = g[0u];
phi_5339_ = atan2(_e1788, _e1790);
} else {
phi_5339_ = 0f;
}
let _e1793 = phi_5339_;
let _e1800 = abs(sin(((_e1793 * 23f) + (5f * sin((_e1784 * 190f))))));
let _e1801 = g;
param_138 = -0.004f;
param_139 = 0.012f;
param_140 = (abs((length((_e1801 - (_e718 * 0.012f))) - 0.066f)) - 0.018f);
let _e1808 = rpFall_f((&param_138), (&param_139), (&param_140));
let _e1812 = g;
let _e1818 = (_e1784 - 0.066f);
param_141 = ((abs(_e1818) - 0.0165f) - (0.0045f * _e1800));
let _e1831 = rpIn_f((&param_141));
phi_5344_ = mix((_e1774 * (1f - (0.45f * _e1808))), mix(vec3<f32>(0.07f, 0.17f, 0.08f), vec3<f32>(0.33f, 0.47f, 0.17f), vec3(((0.8f * _e1800) * clamp((0.5f - ((0.5f * dot((_e1812 / vec2(max(_e1784, 0.0001f))), _e718)) * sign(_e1818))), 0f, 1f)))), vec3(_e1831));
phi_5343_ = 0i;
loop {
let _e1835 = phi_5344_;
let _e1837 = phi_5343_;
local_14 = _e1835;
if (_e1837 < 2i) {
let _e1839 = (_e1837 == 0i);
let _e1840 = select(8f, 11f, _e1839);
let _e1843 = f32(_e1837);
let _e1845 = (((_e1793 * 0.15915494f) * _e1840) + (0.37f * _e1843));
let _e1846 = floor(_e1845);
let _e1850 = (_e1846 - (floor((_e1846 / _e1840)) * _e1840));
param_142 = ((_e1850 + 3f) + (20f * _e1843));
let _e1854 = hash11_f((&param_142));
let _e1866 = vec2<f32>(((((fract(_e1845) - 0.5f) * 6.2831855f) / _e1840) * _e1784), (_e1784 - ((0.066f + select(-0.006f, 0.006f, _e1839)) + (0.005f * (_e1854 - 0.5f)))));
fl = _e1866;
let _e1867 = length(_e1866);
if (_e1867 > 0.00001f) {
let _e1870 = fl[1u];
let _e1872 = fl[0u];
phi_5349_ = atan2(_e1870, _e1872);
} else {
phi_5349_ = 0f;
}
let _e1875 = phi_5349_;
let _e1883 = ((0.0095f + (0.004f * _e1854)) * (0.85f + (0.15f * cos(((_e1875 * 5f) + _e1850)))));
if _e1839 {
param_143 = ((i32(_e1850) * 5i) + 3i);
let _e1887 = rpDye_f((&param_143));
phi_5351_ = mix(_e1887, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.15f, 0.15f, 0.15f));
} else {
phi_5351_ = vec3<f32>(0.96f, 0.93f, 0.88f);
}
let _e1890 = phi_5351_;
param_144 = 0.0018f;
param_145 = 0.0032f;
param_146 = _e1867;
let _e1899 = rpFall_f((&param_144), (&param_145), (&param_146));
let _e1902 = (_e1867 - _e1883);
param_147 = 0f;
param_148 = 0.004f;
param_149 = _e1902;
let _e1903 = rpFall_f((&param_147), (&param_148), (&param_149));
param_150 = _e1902;
let _e1907 = rpIn_f((&param_150));
local_29 = mix((_e1835 * (1f - (0.3f * _e1903))), mix((_e1890 * ((0.72f + (0.4f * smoothstep(0f, _e1883, _e1867))) - (0.25f * dot((_e1866 * vec2<f32>(71.428566f, 71.428566f)), _e718)))), vec3<f32>(0.93f, 0.73f, 0.22f), vec3(_e1899)), vec3(_e1907));
continue;
} else {
break;
}
continuing {
let _e2093 = local_29;
phi_5344_ = _e2093;
phi_5343_ = (_e1837 + 1i);
}
}
let _e1911 = g;
let _e1920 = (_e1911 + (_e718 * 0.01f));
let _e1921 = dot(_e1920, _e1920);
let _e1928 = given.uMic;
param_151 = (_e1784 - 0.029f);
let _e1933 = rpIn_f((&param_151));
let _e1936 = local_14;
phi_5347_ = mix(_e1936, ((mix(vec3<f32>(0.97f, 0.8f, 0.36f), vec3<f32>(0.45f, 0.25f, 0.08f), vec3(clamp((0.45f + (0.75f * dot((_e1911 * vec2<f32>(34.48276f, 34.48276f)), _e718))), 0f, 1f))) + (vec3<f32>(0.5f, 0.42f, 0.25f) * exp((_e1921 * -11000f)))) * (0.95f + (0.15f * _e1928))), vec3(_e1933));
}
let _e1939 = phi_5347_;
let _e1941 = given.uCue;
phi_5348_ = _e1939;
if (_e1941 > 0.004f) {
if (_e1784 > 0.00001f) {
let _e1948 = g[1u];
let _e1950 = g[0u];
phi_5345_ = atan2(_e1948, _e1950);
} else {
phi_5345_ = 0f;
}
let _e1953 = phi_5345_;
let _e1955 = (_e1953 * 4.138028f);
let _e1956 = floor(_e1955);
param_152 = ((_e1956 - (floor((_e1956 / 26f)) * 26f)) + 9f);
let _e1962 = hash11_f((&param_152));
let _e1964 = (fract(_e1955) - 0.5f);
let _e1978 = rpPx;
let _e1980 = rpPx;
param_153 = -(_e1978);
param_154 = (_e1980 * 1.5f);
param_155 = (length(vec2<f32>(((_e1964 * 0.24166098f) * _e1784), ((_e1784 - ((0.06f + (0.34f * (1f - _e1941))) * (0.45f + (0.75f * _e1962)))) * 1.6f))) - 0.011f);
let _e1984 = rpFall_f((&param_153), (&param_154), (&param_155));
phi_5348_ = mix(_e1939, mix(vec3<f32>(0.98f, 0.93f, 0.9f), vec3<f32>(0.9f, 0.42f, 0.46f), vec3(_e1962)), vec3((clamp((_e1941 * 2f), 0f, 1f) * _e1984)));
}
let _e1989 = phi_5348_;
let _e1991 = given.uLevel;
let _e1994 = given.uEnergy;
return (_e1989 * (mix(mix(vec3<f32>(1.03f, 1f, 0.92f), vec3<f32>(1.1f, 0.9f, 0.6f), vec3(_e1347)), vec3<f32>(0.42f, 0.52f, 0.76f), vec3(_e1350)) * (0.93f + ((0.14f * _e1991) * _e1994))));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_156: vec2<f32>;
var param_157: vec2<f32>;
let _e466 = given.uOwn[0i];
rpDusk = clamp(-(_e466), 0f, 1f);
rpGold = clamp(_e466, 0f, 1f);
let _e471 = given.uLoop;
rpPlait = (0.5f - (0.5f * cos((6.2831855f * _e471))));
let _e477 = given.uTravel;
let _e478 = (_e477 * 0.045f);
rpTurn = (_e478 - (floor((_e478 / 31.415926f)) * 31.415926f));
let _e484 = given.uVar;
if (_e484 < 0.5f) {
let _e486 = (*p_8);
param_156 = _e486;
let _e487 = rpAbove_f((&param_156));
return _e487;
}
let _e488 = (*p_8);
param_157 = _e488;
let _e489 = rpBelow_f((&param_157));
return _e489;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_158: f32;
var phi_5671_: f32;
let _e465 = given.uStand[0u];
param_158 = _e465;
let _e466 = rot_f((&param_158));
let _e467 = (*p_9);
(*p_9) = (_e466 * _e467);
let _e471 = given.uBend[0u];
if (_e471 > 1.5f) {
let _e473 = (6.2831855f / _e471);
let _e474 = (*p_9);
let _e475 = length(_e474);
if (_e475 > 0.00001f) {
let _e478 = (*p_9)[1u];
let _e480 = (*p_9)[0u];
phi_5671_ = atan2(_e478, _e480);
} else {
phi_5671_ = 0f;
}
let _e483 = phi_5671_;
let _e490 = abs(((_e483 - (floor((_e483 / _e473)) * _e473)) - (3.1415927f / _e471)));
(*p_9) = (vec2<f32>(cos(_e490), sin(_e490)) * _e475);
}
let _e497 = given.uBend[1u];
let _e499 = (*p_9);
let _e500 = (*p_9);
let _e505 = (*p_9);
(*p_9) = (_e505 * max(0.2f, (1f + ((0.55f * _e497) * dot(_e499, _e500)))));
let _e509 = given.uBend[2u];
let _e512 = (*p_9)[1u];
let _e515 = given.uTime;
let _e519 = (*p_9)[1u];
let _e527 = (*p_9)[0u];
let _e532 = (*p_9)[0u];
let _e541 = (*p_9);
(*p_9) = (_e541 + (vec2<f32>((sin(((_e512 * 9f) + (_e515 * 0.53f))) + (0.6f * sin(((_e519 * 21f) - (_e515 * 0.71f))))), (sin(((_e527 * 8f) - (_e515 * 0.47f))) + (0.6f * sin(((_e532 * 19f) + (_e515 * 0.67f)))))) * (0.02f * _e509)));
let _e543 = (*p_9);
let _e546 = given.uStand[3u];
let _e550 = given.uStand;
return ((_e543 / vec2(_e546)) + _e550.yz);
}
fn main_1() {
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec3<f32>;
var param_162: vec2<f32>;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: vec2<f32>;
var phi_5233_: vec2<f32>;
var phi_5234_: vec3<f32>;
let _e470 = gl_FragCoord_1[0u];
let _e473 = given.uRes[1u];
let _e475 = gl_FragCoord_1[1u];
let _e477 = gl_FragCoord_1;
let _e482 = vec4<f32>(_e470, (_e473 - _e475), _e477.z, _e477.w).xy;
let _e484 = given.uRes;
let _e488 = ((_e482 - (_e484 * 0.5f)) / vec2(_e473));
let _e490 = given.uSize;
let _e493 = (_e488 / vec2((0.5f + _e490)));
let _e495 = given.uWorld;
let _e496 = (_e495 > 0.5f);
phi_5233_ = _e493;
if _e496 {
param_159 = _e493;
let _e497 = worldStand_f((&param_159));
phi_5233_ = _e497;
}
let _e499 = phi_5233_;
param_160 = _e499;
let _e500 = render_f((&param_160));
let _e501 = max(_e500, vec3<f32>(0f, 0f, 0f));
phi_5234_ = _e501;
if _e496 {
param_161 = _e501;
param_162 = _e488;
let _e502 = worldColour_f((&param_161), (&param_162));
phi_5234_ = _e502;
}
let _e504 = phi_5234_;
param_163 = _e504;
let _e506 = given.uHue;
param_164 = _e506;
let _e507 = hueShift_f((&param_163), (&param_164));
param_165 = _e507;
let _e508 = grade_f((&param_165));
let _e510 = given.uTime;
param_166 = (_e482 + vec2((fract(_e510) * 91.7f)));
let _e515 = hash21_f((&param_166));
let _e520 = clamp((_e508 + vec3(((_e515 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e520.x, _e520.y, _e520.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
