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
var<private> bsClay: vec3<f32>;
var<private> bsL: vec3<f32>;
var<private> bsN: f32;
var<private> bsF: f32;
var<private> bsEve: f32;
var<private> bsNight: f32;
var<private> bsBig: f32;
var<private> bsTop: f32;
var<private> bsG: array<vec4<f32>, 6>;
var<private> bsOut: f32;
var<private> bsHat: f32;
var<private> bsT: f32;
var<private> bsM2_: i32;
var<private> bsM: i32;
var<private> bsT2_: f32;
var<private> bsC: f32;
var<private> bsI: i32;
var<private> bsPx: f32;
var<private> bsA: vec3<f32>;
var<private> bsU: vec3<f32>;
var<private> bsR: f32;
var<private> bsE: vec3<f32>;
var<private> bsSun: vec3<f32>;
var<private> bsAmb: vec3<f32>;
var<private> bsSwing: f32;
var<private> bsHaze: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e435 = (*p);
(*p) = fract((_e435 * vec2<f32>(105.354f, 406.228f)));
let _e438 = (*p);
let _e439 = (*p);
let _e442 = (*p);
(*p) = (_e442 + vec2(dot(_e438, (_e439 + vec2<f32>(47.04f, 47.04f)))));
let _e446 = (*p)[0u];
let _e448 = (*p)[1u];
return fract((_e446 * _e448));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e435 = (*c);
let _e443 = (*c)[2u];
let _e447 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e435.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e447)) * _e443);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e437 = (*c_1);
let _e442 = (*c_1);
let _e448 = (*c_1)[2u];
let _e450 = (*c_1)[1u];
let _e453 = mix(vec4<f32>(_e437.z, _e437.y, -1f, 0.6666667f), vec4<f32>(_e442.y, _e442.z, 0f, -0.33333334f), vec4(step(_e448, _e450)));
q = _e453;
let _e456 = (*c_1)[0u];
let _e461 = (*c_1)[0u];
let _e466 = q[0u];
let _e467 = (*c_1)[0u];
r = mix(vec4<f32>(_e453.x, _e453.y, _e453.w, _e456), vec4<f32>(_e461, _e453.y, _e453.z, _e453.x), vec4(step(_e466, _e467)));
let _e472 = r[0u];
let _e474 = r[3u];
let _e476 = r[1u];
let _e478 = (_e472 - min(_e474, _e476));
let _e480 = r[2u];
let _e481 = r[3u];
let _e482 = r[1u];
let _e489 = r[0u];
let _e492 = r[0u];
return vec3<f32>(abs((_e480 + ((_e481 - _e482) / ((6f * _e478) + 0.000001f)))), (_e478 / (_e489 + 0.000001f)), _e492);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5504_: bool;
let _e439 = given.uCalm;
let _e440 = (_e439 <= 0f);
phi_5504_ = _e440;
if _e440 {
let _e442 = given.uPull;
phi_5504_ = (_e442 <= 0f);
}
let _e445 = phi_5504_;
if _e445 {
let _e446 = (*c_2);
return _e446;
}
let _e447 = (*c_2);
param = _e447;
let _e448 = gradeToHsv_f((&param));
h = _e448;
let _e450 = given.uArcMid;
let _e452 = given.uArcWide;
let _e454 = h[0u];
let _e462 = h[1u];
let _e465 = h[2u];
param_1 = vec3<f32>(fract((_e450 + (_e452 * sin((6.2831855f * (_e454 - 0.32f)))))), (_e462 * 0.9f), _e465);
let _e467 = gradeToRgb_f((&param_1));
let _e468 = (*c_2);
let _e470 = given.uPull;
(*c_2) = mix(_e468, _e467, vec3(_e470));
let _e473 = (*c_2);
let _e475 = (*c_2);
(*c_2) = mix(_e475, vec3(dot(_e473, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e439));
let _e479 = min(_e439, 0.5f);
let _e480 = (*c_2);
return ((_e480 * (1f - (0.2f * _e479))) + vec3((0.024f * _e479)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e436 = (*turn);
let _e437 = (_e436 * 6.2831855f);
let _e438 = cos(_e437);
let _e439 = (*c_3);
let _e441 = (*c_3);
let _e446 = (*c_3);
return (((_e439 * _e438) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e441) * sin(_e437))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e446)) * (1f - _e438)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e435 = (*c_4);
return dot(_e435, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6101_: f32;
var phi_6102_: vec3<f32>;
var phi_6103_: f32;
let _e439 = (*c_5);
let _e443 = given.uTouch[0u];
(*c_5) = (min(_e439, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e443)));
let _e447 = (*c_5);
let _e450 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e447, vec3((1f + (select(1.1f, 0.7f, (_e450 < 0f)) * _e450)))), vec3<f32>(0f, 0f, 0f));
let _e458 = (*c_5);
param_2 = _e458;
let _e459 = worldLight_f((&param_2));
let _e462 = given.uTouch[3u];
phi_6101_ = _e459;
if (_e462 > 0f) {
let _e464 = (*c_5);
(*c_5) = max((_e464 + vec3((_e462 * (1f - (2f * min(_e459, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e472 = (*c_5);
param_3 = _e472;
let _e473 = worldLight_f((&param_3));
phi_6101_ = _e473;
}
let _e475 = phi_6101_;
let _e477 = given.uToned;
if (_e477 > 0f) {
let _e479 = clamp(_e475, 0f, 1f);
if (_e479 < 0.5f) {
let _e483 = given.uTones[0i];
let _e486 = given.uTones[1i];
phi_6102_ = mix(_e483, _e486, vec3(smoothstep(0f, 0.5f, _e479)));
} else {
let _e492 = given.uTones[1i];
let _e495 = given.uTones[2i];
phi_6102_ = mix(_e492, _e495, vec3(smoothstep(0.5f, 1f, _e479)));
}
let _e500 = phi_6102_;
let _e501 = (*c_5);
(*c_5) = mix(_e501, _e500, vec3(_e477));
}
let _e504 = (*c_5);
param_4 = _e504;
let _e505 = worldLight_f((&param_4));
let _e507 = (*c_5);
let _e510 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e505), _e507, vec3((1f + (select(1.2f, 1f, (_e510 < 0f)) * _e510)))), vec3<f32>(0f, 0f, 0f));
let _e520 = given.uMist[3u];
if (_e520 > 0f) {
let _e523 = (*p_1)[1u];
let _e525 = clamp((0.5f + _e523), 0f, 1f);
let _e527 = given.uMistFrom;
if (_e527 < 0f) {
phi_6103_ = mix(1f, (1f - _e525), -(_e527));
} else {
phi_6103_ = mix(1f, _e525, _e527);
}
let _e534 = phi_6103_;
let _e535 = (*c_5);
let _e537 = given.uMist;
(*c_5) = mix(_e535, _e537.xyz, vec3(clamp((_e520 * mix(1f, (1.4f * _e534), abs(_e527))), 0f, 1f)));
}
let _e546 = (*c_5);
let _e548 = given.uEdge;
let _e549 = (*p_1);
return (_e546 * (1f - (_e548 * smoothstep(0.3f, 1.05f, length((_e549 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e435 = (*light);
(*light) = max(_e435, vec3<f32>(0f, 0f, 0f));
let _e437 = (*light);
let _e438 = (*light);
let _e442 = (*light);
(*light) = ((_e437 * (vec3<f32>(1f, 1f, 1f) + (_e438 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e442));
let _e445 = (*light);
return pow(_e445, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bsSeg_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, a: ptr<function, vec3<f32>>, u: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e438 = (*ro);
let _e439 = (*a);
let _e440 = (_e438 - _e439);
let _e441 = (*rd);
let _e442 = (*u);
let _e443 = dot(_e441, _e442);
let _e444 = (*rd);
let _e445 = dot(_e444, _e440);
let _e446 = (*u);
let _e450 = (*u);
let _e451 = (*u);
let _e457 = clamp(((dot(_e446, _e440) - (_e443 * _e445)) / max((dot(_e450, _e451) - (_e443 * _e443)), 0.0001f)), 0f, 1f);
let _e459 = ((_e457 * _e443) - _e445);
let _e460 = (*rd);
let _e463 = (*u);
return vec3<f32>(length(((_e440 + (_e460 * _e459)) - (_e463 * _e457))), _e457, _e459);
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e437 = (*p_2);
param_5 = _e437;
let _e438 = hash21_f((&param_5));
let _e439 = (*p_2);
param_6 = ((_e439 + vec2(_e438)) + vec2<f32>(17.3f, 17.3f));
let _e443 = hash21_f((&param_6));
return vec2<f32>(_e438, _e443);
}
fn bsPeg_f(i: ptr<function, i32>, j: ptr<function, i32>, g: ptr<function, vec4<f32>>, a_1: ptr<function, vec3<f32>>, u_1: ptr<function, vec3<f32>>, r_1: ptr<function, f32>) {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var w: vec2<f32>;
var o: vec2<f32>;
let _e444 = (*i);
let _e446 = (*j);
param_7 = (vec2<f32>(f32(_e444), f32(_e446)) + vec2<f32>(0.3f, 0.3f));
let _e450 = hash22_f((&param_7));
h_1 = _e450;
let _e452 = (*g)[0u];
let _e455 = normalize(vec2<f32>(-(_e452), -1.6f));
w = _e455;
let _e456 = (*j);
let _e461 = h_1[0u];
let _e466 = w[1u];
let _e469 = w[0u];
o = normalize((_e455 + (vec2<f32>(-(_e466), _e469) * (((1.4f * f32(_e456)) - 0.7f) + (0.5f * (_e461 - 0.5f))))));
let _e475 = h_1[1u];
let _e478 = (*j);
let _e483 = given.uBands[(3i + (8i * _e478))];
let _e488 = given.uOwn[2i];
let _e492 = h_1[0u];
let _e496 = ((((0.5f + (0.3f * _e475)) + (0.25f * _e483)) * (1f + (0.3f * _e488))) * smoothstep(-1f, -0.6f, (_e488 - (0.5f * _e492))));
let _e498 = o[0u];
let _e499 = h_1[0u];
let _e503 = o[1u];
(*u_1) = (vec3<f32>(_e498, (0.25f * (_e499 - 0.4f)), _e503) * _e496);
(*r_1) = (0.045f * smoothstep(0f, 0.2f, _e496));
let _e508 = (*g)[0u];
let _e510 = (*g)[3u];
let _e511 = h_1[1u];
let _e516 = (*g)[1u];
let _e518 = o[0u];
let _e519 = o[1u];
let _e522 = (*g)[2u];
(*a_1) = (vec3<f32>(_e508, (_e510 * (0.66f + (0.08f * _e511))), _e516) + ((vec3<f32>(_e518, 0f, _e519) * _e522) * 0.93f));
return;
}
fn bsIn_f(w_1: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e436 = (*d);
let _e438 = (*w_1);
return clamp((0.5f - ((0.5f * _e436) / _e438)), 0f, 1f);
}
fn bsCast_f(q_1: ptr<function, vec3<f32>>, a_2: ptr<function, vec3<f32>>, u_2: ptr<function, vec3<f32>>, r_2: ptr<function, f32>) -> f32 {
var e: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
let _e445 = (*q_1);
param_8 = _e445;
let _e446 = bsL;
param_9 = _e446;
let _e447 = (*a_2);
param_10 = _e447;
let _e448 = (*u_2);
param_11 = _e448;
let _e449 = bsSeg_f((&param_8), (&param_9), (&param_10), (&param_11));
e = _e449;
let _e451 = given.uTone;
let _e456 = e[2u];
let _e462 = e[0u];
let _e463 = (*r_2);
param_12 = (((0.012f + (0.05f * (1f - _e451))) * (0.4f + max(_e456, 0f))) + 0.005f);
param_13 = (_e462 - _e463);
let _e465 = bsIn_f((&param_12), (&param_13));
let _e466 = e[2u];
let _e469 = (*r_2);
return ((_e465 * step(-0.05f, _e466)) * smoothstep(0f, 0.04f, _e469));
}
fn bsNotch_f(k: ptr<function, f32>) -> f32 {
let _e435 = (*k);
let _e437 = fract((_e435 * 11f));
let _e441 = (*k);
return ((0.085f + ((0.035f * _e437) * _e437)) - (0.02f * _e441));
}
fn bsBeam_f(id: ptr<function, vec2<f32>>, a_3: ptr<function, vec3<f32>>, u_3: ptr<function, vec3<f32>>, r_3: ptr<function, f32>) {
var h_2: vec2<f32>;
var param_14: vec2<f32>;
var g_1: vec2<f32>;
var R: vec2<f32>;
var x: vec2<f32>;
var r2_: vec2<f32>;
var phi_5685_: f32;
var phi_5683_: f32;
var phi_5686_: f32;
var phi_5684_: f32;
let _e444 = (*id);
param_14 = (_e444 + vec2<f32>(3.7f, 3.7f));
let _e446 = hash22_f((&param_14));
h_2 = _e446;
g_1 = fract(((_e446 * vec2<f32>(57.3f, 91.7f)) + (_e446.yx * 13.1f)));
let _e453 = (*id)[0u];
let _e456 = h_2[0u];
let _e459 = ((_e453 + 0.5f) + ((_e456 - 0.5f) * 0.6f));
let _e460 = (_e459 * 0.74f);
let _e462 = (*id)[1u];
let _e464 = h_2[1u];
let _e469 = (2.25f + ((_e462 + ((_e464 - 0.5f) * 0.3f)) * 0.72f));
let _e470 = (-0.05f * _e469);
let _e471 = bsBig;
let _e475 = ((vec2<f32>(2.5f, 3f) * _e471) * (1f - (0.04f * _e469)));
R = _e475;
let _e477 = (vec2(_e460) - vec2<f32>(13.2f, 26f));
x = _e477;
let _e481 = (max((vec2(_e469) - vec2<f32>(4.1f, 4.4f)), vec2<f32>(0f, 0f)) * 1.1f);
r2_ = (((_e475 * _e475) - (_e477 * _e477)) - (_e481 * _e481));
let _e488 = r2_[0u];
phi_5685_ = 0f;
phi_5683_ = _e470;
if (_e488 > 0f) {
let _e490 = r2_[0u];
let _e495 = x[0u];
let _e498 = R[0u];
phi_5685_ = ((0.6f * _e495) / _e498);
phi_5683_ = max(_e470, (sqrt(_e490) * 0.58823526f));
}
let _e501 = phi_5685_;
let _e503 = phi_5683_;
let _e505 = r2_[1u];
phi_5686_ = _e503;
phi_5684_ = _e501;
if (_e505 > 0f) {
let _e507 = r2_[1u];
let _e512 = x[1u];
let _e515 = R[1u];
phi_5686_ = max(_e503, (sqrt(_e507) * 0.58823526f));
phi_5684_ = ((0.6f * _e512) / _e515);
}
let _e518 = phi_5686_;
let _e520 = phi_5684_;
let _e523 = given.uOwn[2i];
let _e524 = h_2[0u];
let _e533 = (*id)[1u];
let _e536 = (*id)[1u];
let _e539 = bsTop;
let _e546 = g_1[0u];
let _e549 = (*id)[0u];
let _e555 = given.uBands[clamp((i32(_e549) - 2i), 0i, 15i)];
let _e558 = max(_e523, 0f);
let _e565 = (((((0.28f + (0.24f * _e546)) + (0.26f * _e555)) + (0.3f * _e558)) * (((smoothstep(0f, 0.18f, ((fract((_e524 * 91.7f)) - 0.12f) + (select(0.3f, 0.75f, (_e523 < 0f)) * _e523))) * step(-0.5f, _e533)) * step(_e536, 4.5f)) * clamp((((_e539 - 0.4f) - _e469) * 4f), 0f, 1f))) / (1f + ((_e459 * 0.0011839999f) * _e460)));
let _e567 = g_1[1u];
let _e571 = g_1[0u];
(*u_3) = (vec3<f32>((((_e567 - 0.5f) * 0.5f) + _e520), ((fract((_e571 * 37.1f)) - 0.45f) * 0.42f), 1f) * _e565);
let _e579 = (*u_3);
(*a_3) = (vec3<f32>(_e460, _e469, _e518) - (_e579 * 0.25f));
let _e584 = g_1[1u];
(*r_3) = (((0.036f + (0.016f * _e558)) + (0.026f * fract((_e584 * 17.3f)))) * smoothstep(0.02f, 0.25f, _e565));
return;
}
fn bsSunAt_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var id_1: vec2<f32>;
var u_4: vec3<f32>;
var param_15: vec2<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
var lw: vec2<f32>;
var b: vec2<f32>;
var c_6: vec2<f32>;
var param_23: f32;
var param_24: f32;
var phi_5691_: f32;
var phi_5687_: i32;
var phi_1496_: bool;
var phi_5689_: f32;
var phi_5688_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e451 = (*q_2)[0u];
let _e455 = (*q_2)[1u];
phi_5691_ = 1f;
phi_5687_ = 0i;
loop {
let _e462 = phi_5691_;
let _e464 = phi_5687_;
local_2 = _e462;
let _e465 = (_e464 < 6i);
phi_1496_ = _e465;
if _e465 {
let _e466 = (*q_2)[1u];
phi_1496_ = (_e466 > 0.6f);
}
let _e469 = phi_1496_;
if _e469 {
let _e476 = (floor(vec2<f32>(((_e451 * 1.3513514f) + 0.1f), (((_e455 - 2.25f) * 1.3888888f) + 0.75f))) + vec2<f32>(f32((_e464 & 1i)), f32((_e464 >> u32(1i)))));
id_1 = _e476;
param_15 = _e476;
bsBeam_f((&param_15), (&param_16), (&param_17), (&param_18));
let _e477 = param_16;
let _e478 = param_17;
u_4 = _e478;
let _e479 = param_18;
let _e481 = id_1[1u];
if (_e481 == 2f) {
let _e484 = given.uHits;
let _e489 = id_1[0u];
let _e494 = u_4[0u];
u_4[0u] = (_e494 + (((0.5f * _e484) * (1f - _e484)) * sin((_e489 * 2.4f))));
}
let _e496 = (*q_2);
param_19 = _e496;
param_20 = _e477;
let _e497 = u_4;
param_21 = _e497;
param_22 = _e479;
let _e498 = bsCast_f((&param_19), (&param_20), (&param_21), (&param_22));
local_1 = (_e462 * (1f - _e498));
continue;
} else {
break;
}
continuing {
let _e570 = local_1;
phi_5691_ = _e570;
phi_5687_ = (_e464 + 1i);
}
}
let _e502 = bsL;
let _e504 = (_e502.xz * vec2<f32>(1f, 1.7f));
let _e505 = normalize(_e504);
lw = _e505;
let _e575 = local_2;
phi_5689_ = _e575;
phi_5688_ = 0i;
loop {
let _e507 = phi_5689_;
let _e509 = phi_5688_;
local = _e507;
if (_e509 < 2i) {
b = select(vec2<f32>(26f, 3f), vec2<f32>(13.2f, 2.5f), vec2((_e509 == 0i)));
let _e515 = b[0u];
let _e517 = (*q_2);
let _e520 = ((vec2<f32>(_e515, 0f) - _e517.xz) * vec2<f32>(1f, 1.7f));
c_6 = _e520;
let _e521 = dot(_e520, _e505);
let _e522 = (*q_2)[1u];
let _e524 = bsL[1u];
let _e528 = (_e522 + ((_e521 * _e524) / length(_e504)));
let _e532 = b[1u];
let _e533 = bsBig;
let _e535 = (max((_e528 - 4.2f), 0f) / (_e532 * _e533));
let _e536 = b[1u];
let _e537 = bsBig;
let _e548 = c_6[0u];
let _e550 = lw[1u];
let _e553 = c_6[1u];
let _e555 = lw[0u];
param_23 = 0.1f;
param_24 = (abs(((_e548 * _e550) - (_e553 * _e555))) - (((_e536 * _e537) * (1f - (0.04f * _e528))) * sqrt(clamp((1f - (_e535 * _e535)), 0f, 1f))));
let _e560 = bsIn_f((&param_23), (&param_24));
local_3 = (_e507 * (1f - (_e560 * smoothstep(0.3f, 0.9f, _e521))));
continue;
} else {
break;
}
continuing {
let _e577 = local_3;
phi_5689_ = _e577;
phi_5688_ = (_e509 + 1i);
}
}
let _e567 = local;
return _e567;
}
fn bsTri_f(x_1: ptr<function, f32>) -> f32 {
let _e435 = (*x_1);
return abs((fract(_e435) - 0.5f));
}
fn bsLaneSun_f(q_3: ptr<function, vec3<f32>>, own: ptr<function, i32>) -> f32 {
var L: vec2<f32>;
var g_2: vec4<f32>;
var c_7: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var d_1: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var phi_5700_: f32;
var phi_5695_: i32;
var phi_5696_: i32;
var phi_1811_: bool;
var local_4: f32;
var local_5: f32;
let _e450 = bsL;
let _e452 = length(_e450.xz);
let _e454 = given.uTone;
let _e457 = (0.03f + (0.06f * (1f - _e454)));
let _e459 = bsL[1u];
let _e460 = (_e459 / _e452);
let _e461 = bsL;
let _e464 = (_e461.xz / vec2(_e452));
L = _e464;
phi_5700_ = 1f;
phi_5695_ = 0i;
loop {
let _e466 = phi_5700_;
let _e468 = phi_5695_;
local_4 = _e466;
if (_e468 < 3i) {
if (_e468 == 0i) {
phi_5696_ = 1i;
} else {
let _e472 = (*own);
phi_5696_ = select(_e472, 3i, (_e468 == 1i));
}
let _e475 = phi_5696_;
let _e476 = (_e468 == 2i);
phi_1811_ = _e476;
if _e476 {
let _e477 = (*own);
let _e479 = (*own);
phi_1811_ = ((_e477 == 1i) || (_e479 == 3i));
}
let _e483 = phi_1811_;
if _e483 {
break;
}
let _e485 = bsG[_e475];
g_2 = _e485;
let _e487 = (*q_3);
let _e489 = (_e485.xy - _e487.xz);
c_7 = _e489;
let _e490 = dot(_e489, _e464);
let _e492 = c_7[0u];
let _e494 = L[1u];
let _e497 = c_7[1u];
let _e499 = L[0u];
let _e502 = abs(((_e492 * _e494) - (_e497 * _e499)));
let _e504 = g_2[2u];
let _e505 = bsOut;
let _e506 = (_e504 + _e505);
let _e508 = (*q_3)[1u];
let _e510 = (_e508 + (_e490 * _e460));
let _e512 = g_2[3u];
let _e514 = (*q_3)[1u];
let _e516 = (((_e512 - 0.1f) - _e514) / _e460);
let _e517 = g_2[2u];
param_25 = _e457;
param_26 = (_e502 - _e517);
let _e519 = bsIn_f((&param_25), (&param_26));
let _e522 = g_2[3u];
param_27 = 0.1f;
param_28 = (_e510 - _e522);
let _e524 = bsIn_f((&param_27), (&param_28));
let _e526 = g_2[3u];
let _e528 = bsHat;
param_29 = _e457;
param_30 = (_e502 - (_e506 * clamp((1f - ((_e510 - _e526) / (_e506 * _e528))), 0f, 1f)));
let _e535 = bsIn_f((&param_29), (&param_30));
let _e536 = g_2[3u];
let _e543 = (_e489 - (_e464 * _e516));
d_1 = _e543;
let _e547 = d_1[0u];
param_31 = (_e547 * 3.1f);
let _e549 = bsTri_f((&param_31));
let _e552 = d_1[1u];
param_32 = (_e552 * 2.7f);
let _e554 = bsTri_f((&param_32));
param_33 = _e457;
param_34 = ((length(_e543) - _e506) - ((0.4f * _e549) * _e554));
let _e557 = bsIn_f((&param_33), (&param_34));
local_5 = (_e466 * (1f - max(max(((_e519 * step(0.2f, _e490)) * _e524), ((_e535 * step(_e536, _e510)) * step(0f, _e490))), (_e557 * step(-0.15f, _e516)))));
continue;
} else {
break;
}
continuing {
let _e568 = local_5;
phi_5700_ = _e568;
phi_5695_ = (_e468 + 1i);
}
}
let _e565 = local_4;
return _e565;
}
fn bsKite_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
let _e440 = (*q_4)[0u];
let _e441 = abs(_e440);
let _e443 = (*q_4)[1u];
param_35 = 0.06f;
param_36 = (abs(((_e443 - (0.16f * _e441)) + ((0.35f * _e441) * _e441))) - (0.14f * (1f - (_e441 * _e441))));
let _e454 = bsIn_f((&param_35), (&param_36));
let _e456 = (*q_4)[1u];
param_37 = 0.06f;
param_38 = max((_e441 - 0.08f), (abs((_e456 + 0.15f)) - 0.45f));
let _e461 = bsIn_f((&param_37), (&param_38));
return max(_e454, _e461);
}
fn bsPaint_f(alb: ptr<function, vec3<f32>>, u_5: ptr<function, f32>, v: ptr<function, f32>, w_2: ptr<function, f32>, tall: ptr<function, f32>, red: ptr<function, vec3<f32>>, amt: ptr<function, f32>) -> vec3<f32> {
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
let _e450 = bsN;
let _e453 = bsF;
let _e456 = (*v);
(*v) = (_e456 + ((0.05f * (_e450 - 0.5f)) + (0.006f * _e453)));
let _e458 = (*u_5);
param_39 = _e458;
let _e459 = bsTri_f((&param_39));
let _e462 = (*alb);
let _e463 = (*w_2);
param_40 = _e463;
let _e464 = (*v);
param_41 = _e464;
let _e465 = bsIn_f((&param_40), (&param_41));
let _e468 = (*v);
let _e472 = (*w_2);
param_42 = _e472;
param_43 = (abs((_e468 - 0.1f)) - 0.1f);
let _e473 = bsIn_f((&param_42), (&param_43));
let _e476 = (*w_2);
let _e478 = (*v);
let _e480 = (*tall);
param_44 = (_e476 * 8f);
param_45 = ((_e478 * 5f) - ((1f - (2f * _e459)) * _e480));
let _e483 = bsIn_f((&param_44), (&param_45));
let _e484 = (*v);
let _e489 = (*red);
let _e490 = (*v);
let _e494 = (*w_2);
param_46 = _e494;
param_47 = (abs((_e490 - 0.25f)) - 0.03f);
let _e495 = bsIn_f((&param_46), (&param_47));
let _e498 = (*alb);
let _e499 = (*amt);
return mix(_e498, mix(mix(mix(mix(_e462, vec3<f32>(0.06f, 0.05f, 0.05f), vec3(_e465)), vec3<f32>(0.74f, 0.68f, 0.57f), vec3(_e473)), vec3<f32>(0.06f, 0.05f, 0.05f), vec3((_e483 * step(0f, _e484)))), _e489, vec3(_e495)), vec3(_e499));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e435 = (*x_2);
let _e437 = (clamp(_e435, 0f, 1f) * 15f);
let _e439 = i32(floor(_e437));
let _e442 = given.uBands[_e439];
let _e447 = given.uBands[min((_e439 + 1i), 15i)];
return mix(_e442, _e447, fract(_e437));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_402_: bool;
var phi_409_: bool;
var phi_416_: bool;
let _e436 = (*uv)[0u];
let _e437 = (_e436 < 0f);
phi_402_ = _e437;
if !(_e437) {
let _e439 = (*uv)[0u];
phi_402_ = (_e439 > 1f);
}
let _e442 = phi_402_;
phi_409_ = _e442;
if !(_e442) {
let _e445 = (*uv)[1u];
phi_409_ = (_e445 < 0f);
}
let _e448 = phi_409_;
phi_416_ = _e448;
if !(_e448) {
let _e451 = (*uv)[1u];
phi_416_ = (_e451 > 1f);
}
let _e454 = phi_416_;
if _e454 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e455 = (*uv);
let _e456 = textureSample(uMapT, uMapS, _e455);
return _e456;
}
fn bsLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_5678_: f32;
var phi_5679_: f32;
var phi_5680_: f32;
var phi_5681_: f32;
let _e435 = (*k_1);
if (_e435 == 0i) {
let _e438 = given.uDrone;
phi_5681_ = _e438;
} else {
let _e439 = (*k_1);
if (_e439 == 1i) {
let _e442 = given.uPad;
phi_5680_ = _e442;
} else {
let _e443 = (*k_1);
if (_e443 == 2i) {
let _e446 = given.uTexture;
phi_5679_ = _e446;
} else {
let _e447 = (*k_1);
if (_e447 == 3i) {
let _e450 = given.uPhrase;
phi_5678_ = _e450;
} else {
let _e452 = given.uHits;
phi_5678_ = _e452;
}
let _e454 = phi_5678_;
phi_5679_ = _e454;
}
let _e456 = phi_5679_;
phi_5680_ = _e456;
}
let _e458 = phi_5680_;
phi_5681_ = _e458;
}
let _e460 = phi_5681_;
return _e460;
}
fn bsKind_f(k_2: ptr<function, i32>) -> vec3<f32> {
let _e435 = (*k_2);
let _e438 = given.uKind[_e435];
let _e439 = (*k_2);
let _e442 = given.uKind[_e439];
let _e444 = ((_e438 * _e442) + vec3<f32>(0.01f, 0.01f, 0.01f));
let _e445 = bsClay;
let _e447 = bsClay;
return mix(_e445, ((_e444 * vec3<f32>(1.1f, 0.94f, 0.7f)) * min((dot(_e447, vec3<f32>(0.3f, 0.6f, 0.1f)) / dot(_e444, vec3<f32>(0.3f, 0.6f, 0.1f))), 1.5f)), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
let _e440 = (*p_3);
let _e441 = floor(_e440);
let _e442 = (*p_3);
let _e443 = fract(_e442);
f = ((_e443 * _e443) * (vec2<f32>(3f, 3f) - (_e443 * 2f)));
param_48 = _e441;
let _e448 = hash21_f((&param_48));
param_49 = (_e441 + vec2<f32>(1f, 0f));
let _e450 = hash21_f((&param_49));
let _e452 = f[0u];
param_50 = (_e441 + vec2<f32>(0f, 1f));
let _e455 = hash21_f((&param_50));
param_51 = (_e441 + vec2<f32>(1f, 1f));
let _e457 = hash21_f((&param_51));
let _e458 = f[0u];
let _e461 = f[1u];
return mix(mix(_e448, _e450, _e452), mix(_e455, _e457, _e458), _e461);
}
fn bsPlaster_f(u_6: ptr<function, vec2<f32>>, n: ptr<function, f32>, fine: ptr<function, f32>) -> f32 {
var param_52: vec2<f32>;
let _e438 = (*u_6);
param_52 = ((_e438 * 2.9f) + vec2<f32>(9f, 9f));
let _e441 = noise_f((&param_52));
let _e443 = (*fine);
let _e445 = (*u_6)[1u];
let _e447 = (*n);
return ((0.35f * _e441) + (_e443 * ((0.05f * sin(((((_e445 * 0.8f) + (0.9f * _e447)) + (0.5f * _e441)) * 24f))) * smoothstep(0.35f, 0.75f, _e441))));
}
fn bsMud_f(u_7: ptr<function, vec2<f32>>, t: ptr<function, f32>, ld: ptr<function, vec2<f32>>, rel: ptr<function, f32>) -> vec3<f32> {
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var phi_5682_: f32;
let _e449 = (*u_7);
param_53 = ((_e449 * 0.8f) + vec2<f32>(5f, 5f));
let _e452 = noise_f((&param_53));
let _e454 = given.uTexture;
let _e457 = (*t);
let _e459 = (*t);
let _e462 = ((0.8f + (0.9f * _e454)) / (1f + ((0.012f * _e457) * _e459)));
let _e463 = (*u_7);
param_54 = _e463;
param_55 = _e452;
param_56 = _e462;
let _e464 = bsPlaster_f((&param_54), (&param_55), (&param_56));
let _e466 = (*u_7)[0u];
let _e469 = (*u_7)[1u];
let _e472 = (*u_7)[1u];
let _e474 = (*u_7)[0u];
param_57 = vec2<f32>(((_e466 * 8f) + (_e469 * 6f)), ((_e472 * 9f) - (_e474 * 7f)));
let _e478 = noise_f((&param_57));
let _e479 = (_e478 * _e462);
let _e480 = (*ld);
let _e481 = (*ld);
if (dot(_e480, _e481) < 0.01f) {
phi_5682_ = 0f;
} else {
let _e486 = given.uOwn[5i];
phi_5682_ = max(-(_e486), 0f);
}
let _e490 = phi_5682_;
let _e491 = (*u_7)[0u];
param_58 = ((_e491 * 0.83f) + (0.15f * _e452));
let _e495 = bsTri_f((&param_58));
let _e496 = (*u_7)[0u];
param_59 = ((_e496 * 2.3f) + (0.3f * _e452));
let _e500 = bsTri_f((&param_59));
let _e502 = smoothstep(0.45f, 0.8f, (_e495 + _e500));
let _e503 = (*u_7);
let _e504 = (*ld);
param_60 = (_e503 + (_e504 * 0.05f));
param_61 = _e452;
param_62 = _e462;
let _e507 = bsPlaster_f((&param_60), (&param_61), (&param_62));
(*rel) = ((((_e464 - _e507) * 3.2f) + ((0.2f + (0.15f * _e454)) * (_e479 - (0.5f * _e462)))) - ((_e490 * 0.4f) * _e502));
bsN = _e452;
bsF = _e479;
let _e519 = (*u_7)[0u];
let _e521 = (*u_7)[1u];
let _e524 = (*u_7)[1u];
let _e526 = (*u_7)[0u];
param_63 = vec2<f32>(((_e519 * 41f) + (_e521 * 13f)), ((_e524 * 29f) - (_e526 * 17f)));
let _e530 = noise_f((&param_63));
let _e532 = (*t);
let _e534 = (*t);
let _e537 = ((_e530 - 0.5f) / (1f + ((0.12f * _e532) * _e534)));
let _e539 = (*rel);
(*rel) = (_e539 - (0.35f * _e537));
let _e541 = bsClay;
return (((_e541 * ((((0.56f + (0.45f * _e452)) + (0.5f * _e464)) + ((0.14f + (0.06f * _e454)) * _e479)) + (0.26f * _e537))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1f, 0.87f, 0.78f), vec3(smoothstep(0.35f, 0.65f, _e452)))) * (1f - ((0.12f + (0.42f * _e490)) * _e502)));
}
fn bsAng_f(d_2: ptr<function, vec2<f32>>) -> f32 {
let _e436 = (*d_2)[1u];
let _e438 = (*d_2)[0u];
let _e439 = (*d_2)[0u];
return atan2(_e436, (_e438 + select(0.0001f, -0.0001f, (_e439 < 0f))));
}
fn bsTake_f(mat: ptr<function, i32>, t_1: ptr<function, f32>, c_8: ptr<function, f32>, i_1: ptr<function, i32>) -> bool {
let _e438 = (*c_8);
if (_e438 < 0.03f) {
return false;
}
let _e440 = (*t_1);
let _e441 = bsT;
if (_e440 < _e441) {
let _e443 = bsM;
bsM2_ = _e443;
let _e444 = bsT;
bsT2_ = _e444;
let _e445 = (*mat);
bsM = _e445;
let _e446 = (*t_1);
bsT = _e446;
let _e447 = (*c_8);
bsC = _e447;
let _e448 = (*i_1);
bsI = _e448;
return true;
}
let _e449 = (*t_1);
let _e450 = bsT2_;
let _e452 = (*c_8);
if ((_e449 < _e450) && (_e452 > 0.5f)) {
let _e455 = (*mat);
bsM2_ = _e455;
let _e456 = (*t_1);
bsT2_ = _e456;
}
return false;
}
fn bsRag_f(d_3: ptr<function, vec2<f32>>) -> f32 {
var param_64: f32;
var param_65: f32;
var param_66: f32;
let _e438 = (*d_3);
let _e441 = (*d_3);
(*d_3) = (_e441 / vec2(max(length(_e438), 0.01f)));
let _e445 = (*d_3)[0u];
let _e448 = (*d_3)[1u];
param_64 = ((_e445 * 4.3f) + (_e448 * 1.3f));
let _e451 = bsTri_f((&param_64));
let _e453 = (*d_3)[1u];
param_65 = ((_e453 * 5.1f) + 0.3f);
let _e456 = bsTri_f((&param_65));
let _e458 = (*d_3)[0u];
let _e460 = (*d_3)[1u];
param_66 = ((_e458 * 13f) - (_e460 * 17f));
let _e463 = bsTri_f((&param_66));
return ((((0.2f * _e451) * _e456) + (0.1f * _e463)) - 0.02f);
}
fn bsTakeLog_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, a_4: ptr<function, vec3<f32>>, u_8: ptr<function, vec3<f32>>, r_4: ptr<function, f32>, tEnd: ptr<function, f32>, i_2: ptr<function, i32>) {
var e_1: vec3<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: i32;
var param_75: f32;
var param_76: f32;
var param_77: i32;
let _e453 = (*ro_1);
param_67 = _e453;
let _e454 = (*rd_1);
param_68 = _e454;
let _e455 = (*a_4);
param_69 = _e455;
let _e456 = (*u_8);
param_70 = _e456;
let _e457 = bsSeg_f((&param_67), (&param_68), (&param_69), (&param_70));
e_1 = _e457;
let _e458 = (*i_2);
if (_e458 < 0i) {
let _e461 = e_1[1u];
param_71 = _e461;
let _e462 = bsNotch_f((&param_71));
(*r_4) = _e462;
}
let _e463 = bsPx;
let _e465 = e_1[2u];
let _e470 = e_1[0u];
let _e471 = (*r_4);
param_72 = ((_e463 * max(_e465, 0.1f)) * 0.8f);
param_73 = (_e470 - _e471);
let _e473 = bsIn_f((&param_72), (&param_73));
let _e474 = (*r_4);
let _e477 = e_1[2u];
let _e478 = (*tEnd);
let _e481 = e_1[2u];
param_74 = 5i;
let _e484 = e_1[2u];
param_75 = _e484;
param_76 = (((_e473 * step(0.002f, _e474)) * step(_e477, _e478)) * step(0.1f, _e481));
let _e485 = (*i_2);
param_77 = _e485;
let _e486 = bsTake_f((&param_74), (&param_75), (&param_76), (&param_77));
if _e486 {
let _e487 = (*a_4);
bsA = _e487;
let _e488 = (*u_8);
bsU = _e488;
let _e489 = (*r_4);
bsR = _e489;
bsE = _e457;
}
return;
}
fn bsMeet_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) {
var g_3: vec4<f32>;
var oc: vec2<f32>;
var param_78: i32;
var param_79: i32;
var param_80: vec4<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: i32;
var param_91: vec2<f32>;
var o_1: vec3<f32>;
var param_92: f32;
var param_93: f32;
var param_94: i32;
var param_95: f32;
var param_96: f32;
var param_97: i32;
var param_98: f32;
var param_99: f32;
var param_100: i32;
var param_101: f32;
var param_102: f32;
var param_103: i32;
var param_104: f32;
var param_105: f32;
var param_106: i32;
var param_107: f32;
var param_108: f32;
var param_109: i32;
var phi_5703_: i32;
var phi_2090_: bool;
var phi_5705_: i32;
var phi_2151_: bool;
var phi_2160_: bool;
var phi_5707_: f32;
var phi_5713_: f32;
var phi_5715_: f32;
var phi_5716_: f32;
let _e471 = (*rd_2);
let _e473 = (*rd_2);
let _e475 = dot(_e471.xz, _e473.xz);
let _e476 = bsHat;
let _e477 = bsHat;
let _e480 = vec3<f32>(1f, (-1f / (_e476 * _e477)), 1f);
phi_5703_ = 0i;
loop {
let _e482 = phi_5703_;
let _e483 = (_e482 < 6i);
phi_2090_ = _e483;
if _e483 {
let _e485 = given.uVar;
phi_2090_ = (_e485 > 0.5f);
}
let _e488 = phi_2090_;
if _e488 {
let _e490 = bsG[_e482];
g_3 = _e490;
let _e491 = (*ro_2);
let _e494 = (_e491.xz - _e490.xy);
oc = _e494;
let _e495 = (*rd_2);
let _e499 = (-(dot(_e494, _e495.xz)) / _e475);
let _e500 = (*rd_2);
let _e506 = g_3[2u];
let _e507 = bsOut;
let _e509 = bsHat;
let _e510 = ((_e506 + _e507) * _e509);
let _e512 = g_3[3u];
let _e513 = (_e512 - 0.1f);
phi_5705_ = 0i;
loop {
let _e515 = phi_5705_;
let _e516 = (_e515 < 2i);
phi_2151_ = _e516;
if _e516 {
let _e518 = (*ro_2)[1u];
let _e520 = (*rd_2)[1u];
let _e523 = g_3[3u];
phi_2151_ = (abs((((_e518 + (_e520 * _e499)) / _e523) - 0.78f)) < 0.3f);
}
let _e529 = phi_2151_;
phi_2160_ = _e529;
if _e529 {
let _e530 = g_3[2u];
phi_2160_ = (length((_e494 + (_e500.xz * _e499))) < (_e530 + 1.2f));
}
let _e534 = phi_2160_;
if _e534 {
param_78 = _e482;
param_79 = _e515;
param_80 = _e490;
bsPeg_f((&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
let _e535 = param_81;
let _e536 = param_82;
let _e537 = param_83;
let _e539 = (*ro_2);
param_84 = _e539;
let _e540 = (*rd_2);
param_85 = _e540;
param_86 = _e535;
param_87 = _e536;
param_88 = _e537;
param_89 = (_e499 + 1f);
param_90 = _e482;
bsTakeLog_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
continue;
} else {
break;
}
continuing {
phi_5705_ = (_e515 + 1i);
}
}
let _e543 = (*ro_2)[1u];
let _e546 = (*rd_2)[1u];
let _e548 = ((_e513 - _e543) / max(_e546, 0.001f));
let _e549 = (*rd_2);
param_91 = (_e494 + (_e549.xz * _e548));
let _e553 = bsRag_f((&param_91));
let _e555 = oc[0u];
let _e556 = (*ro_2)[1u];
let _e560 = oc[1u];
let _e561 = vec3<f32>(_e555, ((_e556 - _e513) - _e510), _e560);
o_1 = _e561;
let _e562 = (*rd_2);
let _e564 = (*rd_2);
let _e566 = max(dot((_e562 * _e480), _e564), 0.01f);
let _e567 = (_e561 * _e480);
let _e568 = (*rd_2);
let _e569 = dot(_e567, _e568);
let _e570 = dot(_e567, _e561);
let _e573 = ((_e569 * _e569) - (_e566 * _e570));
let _e578 = ((-(_e569) - sqrt(max(_e573, 0f))) / _e566);
let _e580 = o_1[1u];
let _e581 = (*rd_2)[1u];
let _e583 = (_e580 + (_e581 * _e578));
let _e584 = bsPx;
if (_e578 > 0f) {
let _e591 = (*rd_2);
let _e596 = bsPx;
param_92 = ((_e584 * _e578) * 1.5f);
param_93 = (((-(_e583) - _e510) - _e553) - 0.05f);
let _e608 = bsIn_f((&param_92), (&param_93));
phi_5707_ = ((clamp((0.5f + (_e573 / (((length((((_e561 * (2f * _e569)) * _e480) - ((_e591 * (2f * _e570)) * _e480))) * _e596) * 1.1f) + 0.00001f))), 0f, 1f) * _e608) * step(_e583, 0f));
} else {
phi_5707_ = 0f;
}
let _e613 = phi_5707_;
param_94 = 3i;
param_95 = _e578;
param_96 = _e613;
param_97 = _e482;
let _e614 = bsTake_f((&param_94), (&param_95), (&param_96), (&param_97));
let _e615 = g_3[2u];
let _e617 = g_3[3u];
let _e618 = ((1.07f * _e615) / _e617);
let _e620 = (*rd_2)[1u];
let _e622 = (*rd_2)[1u];
let _e624 = (_e475 + (((_e618 * _e618) * _e620) * _e622));
let _e625 = (*ro_2)[1u];
let _e626 = g_3[3u];
let _e629 = (_e618 * (_e625 - (0.45f * _e626)));
let _e630 = (*rd_2);
let _e634 = (*rd_2)[1u];
let _e638 = (-((dot(_e494, _e630.xz) + ((_e629 * _e618) * _e634))) / _e624);
let _e639 = (*rd_2);
let _e643 = (*rd_2);
let _e648 = (*rd_2)[1u];
let _e652 = (*rd_2)[1u];
let _e657 = (dot((_e494 + (_e639.xz * _e638)), (_e494 + (_e643.xz * _e638))) + ((_e629 + ((_e618 * _e648) * _e638)) * (_e629 + ((_e618 * _e652) * _e638))));
let _e658 = g_3[2u];
let _e659 = g_3[2u];
let _e665 = (_e638 - sqrt((max(((_e658 * _e659) - _e657), 0f) / _e624)));
let _e666 = bsPx;
let _e669 = (*ro_2)[1u];
let _e670 = (*rd_2)[1u];
let _e672 = (_e669 + (_e670 * _e665));
if (_e665 > 0f) {
let _e675 = g_3[2u];
param_98 = (_e666 * max(_e665, 0.1f));
param_99 = (sqrt(_e657) - _e675);
let _e677 = bsIn_f((&param_98), (&param_99));
phi_5713_ = ((_e677 * step(_e672, _e512)) * step(0f, _e672));
} else {
phi_5713_ = 0f;
}
let _e683 = phi_5713_;
param_100 = 2i;
param_101 = _e665;
param_102 = _e683;
param_103 = _e482;
let _e684 = bsTake_f((&param_100), (&param_101), (&param_102), (&param_103));
let _e685 = bsPx;
let _e687 = (*rd_2)[1u];
let _e689 = ((_e685 * _e548) / max(_e687, 0.05f));
let _e692 = given.uOwn[7i];
phi_5715_ = _e689;
if (_e692 != 0f) {
phi_5715_ = min(_e689, 0.09f);
}
let _e696 = phi_5715_;
let _e697 = (*rd_2)[1u];
if (_e697 > 0f) {
let _e699 = (*rd_2);
let _e704 = g_3[2u];
let _e706 = bsOut;
param_104 = _e696;
param_105 = (((length((_e494 + (_e699.xz * _e548))) - _e704) - _e706) - _e553);
let _e709 = bsIn_f((&param_104), (&param_105));
phi_5716_ = _e709;
} else {
phi_5716_ = 0f;
}
let _e711 = phi_5716_;
param_106 = 4i;
param_107 = _e548;
param_108 = _e711;
param_109 = _e482;
let _e712 = bsTake_f((&param_106), (&param_107), (&param_108), (&param_109));
let _e713 = bsT;
let _e714 = g_3[2u];
let _e718 = bsC;
if ((_e713 < ((_e499 - _e714) - 0.5f)) && (_e718 > 0.97f)) {
break;
}
continue;
} else {
break;
}
continuing {
phi_5703_ = (_e482 + 1i);
}
}
return;
}
fn smin_f(a_5: ptr<function, f32>, b_1: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
let _e437 = (*b_1);
let _e438 = (*a_5);
let _e441 = (*k_3);
let _e444 = clamp((0.5f + ((0.5f * (_e437 - _e438)) / _e441)), 0f, 1f);
let _e445 = (*b_1);
let _e446 = (*a_5);
let _e448 = (*k_3);
return (mix(_e445, _e446, _e444) - ((_e448 * _e444) * (1f - _e444)));
}
fn bsWall_f(q_5: ptr<function, vec3<f32>>) -> f32 {
var up: vec2<f32>;
var R_1: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
let _e444 = (*q_5)[2u];
let _e446 = (*q_5)[1u];
let _e450 = (*q_5)[0u];
let _e452 = (*q_5)[1u];
let _e458 = (*q_5)[1u];
let _e460 = (*q_5)[1u];
let _e465 = (*q_5)[1u];
up = (max((vec2(_e465) - vec2<f32>(4.1f, 4.4f)), vec2<f32>(0f, 0f)) * 1.1f);
let _e470 = bsBig;
let _e472 = (*q_5)[1u];
R_1 = ((vec2<f32>(2.5f, 3f) * _e470) * (1f - (0.04f * _e472)));
let _e476 = (*q_5)[0u];
let _e479 = up[0u];
let _e480 = (*q_5)[2u];
let _e485 = R_1[0u];
let _e487 = (*q_5)[0u];
let _e490 = up[1u];
let _e491 = (*q_5)[2u];
let _e496 = R_1[1u];
param_110 = (((_e444 + (0.05f * _e446)) + (0.06f * sin(((_e450 * 0.9f) + (0.7f * _e452))))) - (0.16f / (1f + ((6f * _e458) * _e460))));
param_111 = (min((length(vec3<f32>((_e476 - 13.2f), _e479, (_e480 * 1.7f))) - _e485), (length(vec3<f32>((_e487 - 26f), _e490, (_e491 * 1.7f))) - _e496)) * 0.7f);
param_112 = 0.7f;
let _e500 = smin_f((&param_110), (&param_111), (&param_112));
let _e501 = bsTop;
let _e502 = (*q_5)[0u];
let _e508 = (*q_5)[0u];
let _e514 = (*q_5)[1u];
param_113 = -(_e500);
param_114 = (((_e501 + (0.14f * sin(((_e502 * 0.55f) + 1f)))) + (0.07f * sin((_e508 * 1.7f)))) - _e514);
param_115 = 0.22f;
let _e516 = smin_f((&param_113), (&param_114), (&param_115));
let _e518 = (*q_5)[0u];
return max(-(_e516), (_e518 - 52f));
}
fn bsSky_f(y: ptr<function, f32>, side: ptr<function, f32>) -> vec3<f32> {
let _e436 = (*y);
(*y) = max(_e436, 0f);
let _e438 = (*y);
let _e443 = (*y);
let _e447 = (*side);
let _e451 = bsEve;
let _e454 = (*y);
let _e458 = bsNight;
return mix(mix(mix(vec3<f32>(1f, 0.86f, 0.62f), vec3<f32>(0.11f, 0.29f, 0.6f), vec3(smoothstep(0f, 0.5f, (_e438 + 0.03f)))), (mix(vec3<f32>(1.6f, 0.6f, 0.2f), vec3<f32>(0.2f, 0.16f, 0.34f), vec3(smoothstep(0f, 0.5f, _e443))) * (0.7f + (0.5f * _e447))), vec3(_e451)), mix(vec3<f32>(0.07f, 0.1f, 0.19f), vec3<f32>(0.012f, 0.022f, 0.065f), vec3(smoothstep(0f, 0.45f, _e454))), vec3(_e458));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var lA: vec3<f32>;
var lU: vec3<f32>;
var ro_3: vec3<f32>;
var rd_3: vec3<f32>;
var W: vec2<f32>;
var W_1: vec2<f32>;
var r0_: vec3<f32>;
var far6_: array<vec2<f32>, 6>;
var param_116: f32;
var param_117: f32;
var q_6: vec3<f32>;
var param_118: vec3<f32>;
var qw: vec3<f32>;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: i32;
var param_124: f32;
var param_125: f32;
var param_126: i32;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: i32;
var q2_: vec3<f32>;
var c0_: vec3<f32>;
var id_2: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: f32;
var param_143: f32;
var param_144: i32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var g_4: vec4<f32>;
var wq: vec2<f32>;
var dq2_: vec2<f32>;
var param_149: vec2<f32>;
var uv_1: vec2<f32>;
var ld_1: vec2<f32>;
var n_1: vec3<f32>;
var d_4: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: f32;
var at: vec3<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: i32;
var param_160: i32;
var pm: vec4<f32>;
var param_161: vec2<f32>;
var param_162: i32;
var param_163: i32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: vec3<f32>;
var param_171: f32;
var kq: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: vec3<f32>;
var param_176: i32;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: f32;
var param_183: i32;
var param_184: i32;
var param_185: vec4<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var dq: vec2<f32>;
var din: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var e_2: vec3<f32>;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: vec3<f32>;
var param_207: vec2<f32>;
var param_208: vec3<f32>;
var phi_5721_: f32;
var phi_5722_: f32;
var phi_5723_: f32;
var phi_5724_: vec3<f32>;
var phi_5725_: i32;
var phi_5730_: vec3<f32>;
var phi_5741_: f32;
var phi_5731_: i32;
var phi_5732_: i32;
var phi_6024_: bool;
var phi_5961_: f32;
var phi_5802_: vec3<f32>;
var phi_5733_: f32;
var phi_3131_: bool;
var phi_5744_: f32;
var phi_5747_: f32;
var phi_5749_: f32;
var phi_5746_: f32;
var phi_5745_: i32;
var phi_5771_: f32;
var phi_5776_: f32;
var phi_5765_: f32;
var phi_3217_: bool;
var phi_5770_: f32;
var phi_5764_: f32;
var phi_5757_: f32;
var phi_5767_: f32;
var phi_5777_: f32;
var phi_5778_: f32;
var phi_3400_: bool;
var phi_3406_: bool;
var phi_3414_: bool;
var phi_5779_: i32;
var phi_6079_: vec2<f32>;
var phi_5801_: vec3<f32>;
var phi_5794_: vec3<f32>;
var phi_5795_: i32;
var phi_5796_: vec2<f32>;
var phi_5797_: vec2<f32>;
var phi_5823_: f32;
var phi_5824_: f32;
var phi_5825_: vec2<f32>;
var phi_5826_: vec2<f32>;
var phi_5827_: vec2<f32>;
var phi_5835_: i32;
var phi_5836_: i32;
var phi_5837_: i32;
var phi_5873_: f32;
var phi_5845_: f32;
var phi_5846_: vec2<f32>;
var phi_5848_: vec3<f32>;
var phi_5857_: f32;
var phi_5860_: f32;
var phi_5862_: f32;
var phi_5863_: f32;
var phi_5864_: f32;
var phi_5874_: f32;
var phi_5876_: f32;
var phi_5833_: f32;
var phi_5834_: f32;
var phi_5828_: f32;
var phi_5883_: vec3<f32>;
var phi_5884_: vec3<f32>;
var phi_5930_: f32;
var phi_5918_: f32;
var phi_5894_: f32;
var phi_5882_: vec3<f32>;
var phi_5929_: f32;
var phi_5917_: f32;
var phi_5893_: f32;
var phi_5880_: vec3<f32>;
var phi_5928_: f32;
var phi_5915_: f32;
var phi_5890_: f32;
var phi_5877_: vec3<f32>;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var phi_5885_: f32;
var phi_5886_: f32;
var phi_5908_: vec3<f32>;
var phi_5887_: vec2<f32>;
var phi_5898_: vec2<f32>;
var phi_5899_: f32;
var phi_5902_: f32;
var phi_5901_: f32;
var phi_5900_: i32;
var local_10: f32;
var local_11: f32;
var phi_5991_: f32;
var phi_6060_: vec3<f32>;
var phi_6059_: vec3<f32>;
var phi_5992_: vec3<f32>;
var local_12: bool;
var phi_6055_: vec3<f32>;
var phi_4921_: bool;
var phi_6061_: vec3<f32>;
var local_13: bool;
var local_14: f32;
var phi_6075_: vec3<f32>;
var phi_5004_: bool;
var phi_6070_: vec3<f32>;
var phi_6072_: f32;
var phi_6073_: vec3<f32>;
var phi_6071_: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
let _e556 = given.uOwn[0i];
let _e559 = given.uOwn[1i];
let _e562 = given.uOwn[4i];
let _e563 = max(_e562, 0f);
let _e565 = max(-(_e562), 0f);
let _e567 = given.uVar;
let _e568 = step(0.5f, _e567);
let _e569 = (_e567 > 0.5f);
bsNight = max(-(_e556), 0f);
bsEve = max(_e556, 0f);
let _e575 = given.uRes[1u];
bsPx = (1f / _e575);
let _e577 = bsNight;
let _e580 = bsEve;
bsSun = mix(mix(vec3<f32>(4.7f, 3.75f, 2.4f), vec3<f32>(0.75f, 1f, 1.45f), vec3(_e577)), vec3<f32>(6.2f, 2.3f, 0.65f), vec3(_e580));
let _e584 = given.uLevel;
let _e587 = given.uEnergy;
let _e591 = bsSun;
bsSun = (_e591 * (0.94f + ((0.14f * _e584) * (0.5f + _e587))));
let _e593 = bsNight;
let _e596 = bsEve;
bsAmb = mix(mix(vec3<f32>(0.27f, 0.34f, 0.47f), vec3<f32>(0.06f, 0.09f, 0.19f), vec3(_e593)), vec3<f32>(0.36f, 0.3f, 0.46f), vec3(_e596));
bsClay = mix(vec3<f32>(0.56f, 0.3f, 0.115f), select(vec3<f32>(0.45f, 0.13f, 0.055f), vec3<f32>(0.74f, 0.68f, 0.58f), vec3((_e559 < 0f))), vec3(abs(_e559)));
let _e606 = given.uLoop;
let _e611 = given.uTime;
let _e617 = given.uCue;
bsSwing = (((0.16f * sin((6.2831855f * _e606))) + (0.06f * sin((_e611 * 0.05f)))) + ((3.6f * _e617) * (1f - _e617)));
let _e624 = given.uOwn[3i];
let _e626 = sin((_e611 * 0.17f));
if _e569 {
phi_5721_ = ((1.5f + (1.3f * _e563)) - (0.9f * _e565));
} else {
phi_5721_ = (1.5f + (1.2f * _e563));
}
let _e634 = phi_5721_;
let _e636 = (1.4f * abs(_e562));
let _e637 = (5f + _e636);
if _e569 {
phi_5722_ = -0.16f;
} else {
phi_5722_ = (-0.28f + (0.12f * _e563));
}
let _e641 = phi_5722_;
let _e644 = given.uOwn[2i];
bsOut = (0.42f + (select(0.4f, 0.28f, (_e644 < 0f)) * _e644));
bsTop = (5.9f + (select(0.9f, 1.3f, (_e624 < 0f)) * _e624));
bsHat = (1.15f * exp2((-0.5f * _e624)));
if _e569 {
let _e657 = given.uDrone;
phi_5723_ = (((1f + (0.03f * _e657)) + (0.006f * _e626)) * (1f + (0.12f * _e624)));
} else {
let _e666 = given.uDrone;
phi_5723_ = (((1f + (0.07f * _e666)) + (0.015f * _e626)) * ((1f + (0.5f * max(_e624, 0f))) - (0.96f * max(-(_e624), 0f))));
}
let _e680 = phi_5723_;
bsBig = _e680;
if _e569 {
let _e681 = bsSwing;
let _e685 = given.uPad;
let _e688 = bsEve;
let _e691 = bsSwing;
phi_5724_ = vec3<f32>((0.55f + (0.25f * _e681)), ((0.86f - (0.16f * _e685)) - (0.35f * _e688)), (-0.2f - (0.2f * _e691)));
} else {
let _e695 = bsSwing;
let _e699 = given.uPad;
let _e702 = bsNight;
let _e705 = bsEve;
phi_5724_ = vec3<f32>((0.42f + (0.4f * _e695)), (((0.84f - (0.26f * _e699)) + (0.1f * _e702)) - (0.5f * _e705)), 0.58f);
}
let _e710 = phi_5724_;
bsL = normalize(_e710);
bsG = array<vec4<f32>, 6>(vec4<f32>(-2.85f, 2.6f, 1.35f, 3.5f), vec4<f32>(2.65f, 3.7f, 1.5f, 3.2f), vec4<f32>(-2.55f, 6.6f, 1.5f, 3f), vec4<f32>(2.5f, 8.4f, 1.4f, 3.1f), vec4<f32>(-2.4f, 11.4f, 1.4f, 3.3f), vec4<f32>(0.5f, 15.5f, 1.9f, 3.5f));
phi_5725_ = 0i;
loop {
let _e713 = phi_5725_;
if (_e713 < 6i) {
let _e715 = bsBig;
let _e718 = bsG[_e713][2u];
bsG[_e713][2u] = (_e718 * _e715);
continue;
} else {
break;
}
continuing {
phi_5725_ = (_e713 + 1i);
}
}
let _e721 = vec3(_e569);
lA = select(vec3<f32>(4.75f, 0f, 1.35f), vec3<f32>(-0.45f, 0f, 5.5f), _e721);
let _e723 = select(vec3<f32>(-0.05f, 4.9f, -1.25f), vec3<f32>(-0.75f, 3.1f, 0.75f), _e721);
lU = _e723;
ro_3 = vec3<f32>(0f, _e634, 0f);
let _e726 = (*p_4)[0u];
let _e728 = (*p_4)[1u];
rd_3 = normalize(vec3<f32>(_e726, (_e728 - _e641), (1.1f - (0.15f * _e568))));
let _e734 = !(_e569);
if _e734 {
let _e738 = normalize(vec2<f32>((-0.5f - (0.75f * _e565)), 1.1f));
W = _e738;
ro_3[2u] = _e637;
let _e740 = rd_3;
let _e741 = _e740.xz;
let _e744 = rd_3[1u];
let _e746 = W[1u];
let _e749 = W[0u];
rd_3 = vec3<f32>(dot(_e741, _e738), _e744, dot(_e741, vec2<f32>(-(_e746), _e749)));
}
let _e755 = given.uOwn[7i];
let _e756 = (_e755 != 0f);
phi_5741_ = _e637;
if (_e756 && _e734) {
let _e764 = (_e755 < 0f);
let _e767 = abs(_e755);
let _e770 = normalize(mix(vec2<f32>((-0.5f - (0.75f * _e565)), 1.1f), select(vec2<f32>(-0.75f, 1f), vec2<f32>(-1.3f, 0.06f), vec2(_e764)), vec2(_e767)));
W_1 = _e770;
let _e771 = (*p_4)[0u];
let _e772 = (*p_4)[1u];
let _e779 = normalize(vec3<f32>(_e771, (((_e772 - _e641) - (0.05f * max(-(_e755), 0f))) + (0.02f * max(_e755, 0f))), 1.1f));
r0_ = _e779;
let _e780 = _e779.xz;
let _e783 = r0_[1u];
let _e785 = W_1[1u];
let _e788 = W_1[0u];
rd_3 = vec3<f32>(dot(_e780, _e770), _e783, dot(_e780, vec2<f32>(-(_e785), _e788)));
let _e792 = ro_3;
if _e764 {
let _e794 = ro_3[1u];
phi_5730_ = vec3<f32>(8.6f, (_e794 + 0.5f), (7.2f + _e636));
} else {
phi_5730_ = vec3<f32>(-9f, (2.2f + (3f * _e563)), 15f);
}
let _e802 = phi_5730_;
ro_3 = mix(_e792, _e802, vec3(_e767));
let _e806 = ro_3[2u];
phi_5741_ = _e806;
}
let _e808 = phi_5741_;
let _e809 = (_e755 > 0f);
if (_e809 && _e569) {
let _e815 = ro_3;
ro_3 = (_e815 + (vec3<f32>(1.4f, (0.5f + (1.2f * _e563)), -8.5f) * _e755));
let _e817 = (*p_4)[0u];
let _e818 = (*p_4)[1u];
rd_3 = normalize(vec3<f32>(_e817, ((_e818 - _e641) + (0.06f * _e755)), 1.05f));
}
let _e824 = (_e755 < 0f);
if (_e824 && _e569) {
far6_ = array<vec2<f32>, 6>(vec2<f32>(-5.2f, 7.5f), vec2<f32>(4.4f, 10.5f), vec2<f32>(-1.7f, 13.5f), vec2<f32>(9.5f, 15f), vec2<f32>(-9.5f, 18f), vec2<f32>(3f, 24f));
phi_5731_ = 0i;
loop {
let _e827 = phi_5731_;
if (_e827 < 6i) {
let _e830 = bsG[_e827];
let _e833 = far6_[_e827];
let _e836 = mix(_e830.xy, _e833, vec2(-(_e755)));
bsG[_e827][0u] = _e836.x;
bsG[_e827][1u] = _e836.y;
continue;
} else {
break;
}
continuing {
phi_5731_ = (_e827 + 1i);
}
}
let _e844 = lA;
let _e847 = bsG[2i];
let _e852 = mix(_e844.xz, (_e847.xy + vec2<f32>(2.1f, -1.1f)), vec2(-(_e755)));
lA[0u] = _e852.x;
lA[2u] = _e852.y;
}
let _e857 = (*p_4);
let _e861 = exp((-2f * length((_e857 - vec2<f32>(-0.75f, 0.1f)))));
param_116 = 0.02f;
param_117 = _e861;
let _e862 = bsSky_f((&param_116), (&param_117));
let _e863 = bsClay;
let _e864 = bsSun;
bsHaze = (mix(_e862, ((_e863 * _e864) * 0.3f), vec3<f32>(0.35f, 0.35f, 0.35f)) * 0.85f);
phi_5732_ = 0i;
phi_6024_ = false;
phi_5961_ = 0f;
phi_5802_ = vec3<f32>();
loop {
let _e870 = phi_5732_;
let _e872 = phi_6024_;
let _e874 = phi_5961_;
let _e876 = phi_5802_;
local_11 = _e874;
local_12 = _e872;
local_13 = _e872;
let _e879 = given.uOwn[6i];
phi_5801_ = _e876;
local_6 = _e879;
local_7 = _e879;
local_8 = _e879;
local_9 = _e879;
local_14 = _e879;
if (_e870 < select(1i, 2i, (_e879 > 0f))) {
let _e884 = rd_3[1u];
if (_e884 < -0.0001f) {
let _e887 = ro_3[1u];
let _e889 = rd_3[1u];
phi_5733_ = (-(_e887) / _e889);
} else {
phi_5733_ = 10000f;
}
let _e892 = phi_5733_;
phi_3131_ = _e734;
if _e734 {
let _e894 = rd_3[2u];
phi_3131_ = (_e894 < -0.001f);
}
let _e897 = phi_3131_;
phi_5747_ = 100000f;
if _e897 {
if (_e870 > 0i) {
let _e900 = ro_3[2u];
let _e901 = bsBig;
phi_5744_ = max((_e900 - (1.8f * max(_e901, 1f))), 0f);
} else {
let _e906 = bsBig;
phi_5744_ = (_e808 - (1.8f * max(_e906, 1f)));
}
let _e911 = phi_5744_;
let _e913 = rd_3[2u];
phi_5747_ = (_e911 / -(_e913));
}
let _e917 = phi_5747_;
phi_5749_ = 100000f;
phi_5746_ = _e917;
phi_5745_ = 0i;
phi_5771_ = 0f;
loop {
let _e919 = phi_5749_;
let _e921 = phi_5746_;
let _e923 = phi_5745_;
let _e925 = phi_5771_;
phi_5770_ = _e925;
phi_5764_ = _e919;
phi_5757_ = 100000f;
if ((_e923 < 44i) && _e897) {
let _e928 = ro_3;
let _e929 = rd_3;
let _e931 = (_e928 + (_e929 * _e921));
q_6 = _e931;
param_118 = _e931;
let _e932 = bsWall_f((&param_118));
let _e934 = (_e932 / max(_e921, 0.1f));
phi_5776_ = _e925;
phi_5765_ = _e919;
if (_e934 < _e919) {
phi_5776_ = _e921;
phi_5765_ = _e934;
}
let _e937 = phi_5776_;
let _e939 = phi_5765_;
local_17 = _e939;
local_19 = _e937;
if ((_e934 < 0.002f) || (_e923 == 43i)) {
phi_5770_ = _e937;
phi_5764_ = _e939;
phi_5757_ = _e921;
break;
}
let _e944 = (_e921 + max(_e932, 0.01f));
let _e946 = q_6[1u];
let _e947 = (_e946 > 7.4f);
local_18 = _e944;
phi_3217_ = _e947;
if !(_e947) {
let _e949 = q_6[1u];
phi_3217_ = (_e949 < -0.3f);
}
let _e952 = phi_3217_;
if (_e952 || (_e944 > 70f)) {
phi_5770_ = _e937;
phi_5764_ = _e939;
phi_5757_ = 100000f;
break;
}
continue;
} else {
break;
}
continuing {
let _e2235 = local_17;
phi_5749_ = _e2235;
let _e2238 = local_18;
phi_5746_ = _e2238;
phi_5745_ = (_e923 + 1i);
let _e2242 = local_19;
phi_5771_ = _e2242;
}
}
let _e957 = phi_5770_;
let _e959 = phi_5764_;
let _e961 = phi_5757_;
let _e962 = (_e961 < 10000f);
if _e962 {
phi_5767_ = 1f;
} else {
let _e963 = bsPx;
phi_5767_ = (clamp((1f - (_e959 / (1.5f * _e963))), 0f, 1f) * 0.9f);
}
let _e970 = phi_5767_;
let _e971 = select(_e957, _e961, _e962);
let _e974 = ((_e970 > 0f) && (_e971 < _e892));
let _e975 = ro_3;
let _e976 = rd_3;
let _e978 = (_e975 + (_e976 * _e971));
qw = _e978;
let _e981 = vec2<f32>((0.004f + (0.0015f * _e971)), 0f);
param_119 = (_e978 + _e981.xyy);
let _e984 = bsWall_f((&param_119));
param_120 = (_e978 + _e981.yxy);
let _e987 = bsWall_f((&param_120));
param_121 = (_e978 + _e981.yyx);
let _e990 = bsWall_f((&param_121));
param_122 = _e978;
let _e992 = bsWall_f((&param_122));
let _e996 = normalize(((vec3<f32>(_e984, _e987, _e990) - vec3(_e992)) + vec3<f32>(0f, 0f, 0.00001f)));
bsM = select(0i, 1i, (_e892 < 1000f));
bsT = min(_e892, 10000f);
let _e1000 = bsM;
bsM2_ = _e1000;
let _e1001 = bsT;
bsT2_ = _e1001;
bsC = 1f;
bsI = 0i;
local_16 = _e996;
if _e974 {
param_123 = 2i;
param_124 = _e971;
param_125 = _e970;
param_126 = 0i;
let _e1002 = bsTake_f((&param_123), (&param_124), (&param_125), (&param_126));
}
let _e1003 = ro_3;
param_127 = _e1003;
let _e1004 = rd_3;
param_128 = _e1004;
let _e1005 = lA;
param_129 = _e1005;
param_130 = _e723;
param_131 = 0.1f;
param_132 = 1000f;
param_133 = -1i;
bsTakeLog_f((&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133));
if _e974 {
phi_5777_ = (_e971 + 0.04f);
} else {
phi_5777_ = min(_e892, 60f);
}
let _e1009 = phi_5777_;
let _e1010 = rd_3;
let _e1011 = _e1010.xz;
let _e1015 = (_e1011 / vec2(max(dot(_e1011, _e1011), 0.0001f)));
let _e1016 = ro_3;
let _e1019 = dot((vec2<f32>(13.2f, 0f) - _e1016.xz), _e1015);
q2_ = (_e1016 + (_e1010 * _e1019));
let _e1023 = q2_[0u];
phi_5778_ = _e1019;
if ((abs((_e1023 - 13.2f)) > 4f) || (_e1019 > _e1009)) {
let _e1029 = ro_3;
let _e1032 = dot((vec2<f32>(26f, 0f) - _e1029.xz), _e1015);
let _e1033 = rd_3;
q2_ = (_e1029 + (_e1033 * _e1032));
phi_5778_ = _e1032;
}
let _e1037 = phi_5778_;
let _e1039 = rd_3[2u];
let _e1042 = ((_e1039 < 0f) && (_e1037 < _e1009));
phi_3400_ = _e1042;
if _e1042 {
let _e1044 = q2_[2u];
phi_3400_ = (abs((_e1044 - 1f)) < 1.8f);
}
let _e1049 = phi_3400_;
phi_3406_ = _e1049;
if _e1049 {
let _e1051 = q2_[1u];
phi_3406_ = (_e1051 < 6f);
}
let _e1054 = phi_3406_;
phi_3414_ = _e974;
if _e974 {
let _e1056 = qw[1u];
phi_3414_ = (_e1056 > 1.8f);
}
let _e1059 = phi_3414_;
phi_5779_ = select(6i, 0i, _e1059);
loop {
let _e1062 = phi_5779_;
if ((_e1062 < select(6i, 10i, _e1054)) && _e734) {
let _e1066 = (_e1062 < 6i);
let _e1067 = q2_;
c0_ = select(_e1067, _e978, vec3(_e1066));
let _e1071 = c0_[0u];
let _e1075 = c0_[1u];
if _e1066 {
phi_6079_ = vec2<f32>(f32((_e1062 - (i32(floor((f32(_e1062) / f32(3i)))) * 3i))), f32((_e1062 / 3i)));
} else {
phi_6079_ = vec2<f32>(f32((_e1062 & 1i)), f32(((_e1062 - 6i) / 2i)));
}
let _e1099 = phi_6079_;
let _e1100 = (floor(vec2<f32>(((_e1071 * 1.3513514f) + 0.35f), (((_e1075 - 2.25f) * 1.3888888f) + 0.25f))) - _e1099);
id_2 = _e1100;
param_134 = _e1100;
bsBeam_f((&param_134), (&param_135), (&param_136), (&param_137));
let _e1101 = param_135;
let _e1102 = param_136;
let _e1103 = param_137;
let _e1105 = id_2[0u];
let _e1108 = ro_3;
param_138 = _e1108;
let _e1109 = rd_3;
param_139 = _e1109;
param_140 = _e1101;
param_141 = _e1102;
param_142 = _e1103;
param_143 = _e1009;
param_144 = max(i32(_e1105), 0i);
bsTakeLog_f((&param_138), (&param_139), (&param_140), (&param_141), (&param_142), (&param_143), (&param_144));
continue;
} else {
break;
}
continuing {
phi_5779_ = (_e1062 + 1i);
}
}
let _e1111 = ro_3;
param_145 = _e1111;
let _e1112 = rd_3;
param_146 = _e1112;
bsMeet_f((&param_145), (&param_146));
let _e1116 = bsM;
if (((_e879 <= 0f) || (_e870 > 0i)) || (_e1116 != 1i)) {
phi_5801_ = _e996;
break;
}
let _e1119 = bsT;
let _e1120 = rd_3;
let _e1122 = ro_3;
ro_3 = (_e1122 + (_e1120 * _e1119));
ro_3[1u] = 0f;
let _e1125 = ro_3;
let _e1132 = ((_e1125.xz * vec2<f32>(2.2f, 3.4f)) + vec2<f32>((_e611 * 0.11f), (_e611 * -0.17f)));
let _e1134 = rd_3[0u];
let _e1135 = rd_3[1u];
let _e1137 = rd_3[2u];
param_147 = _e1132;
let _e1139 = noise_f((&param_147));
param_148 = ((_e1132 * 2.7f) + vec2<f32>(3f, 3f));
let _e1142 = noise_f((&param_148));
let _e1153 = given.uLow;
rd_3 = normalize((vec3<f32>(_e1134, -(_e1135), _e1137) + (((vec3<f32>(0f, 0.02f, 0.035f) * ((_e1139 + (0.5f * _e1142)) - 0.75f)) / vec3((1f + ((0.03f * _e1119) * _e1119)))) * (0.6f + (0.8f * _e1153)))));
let _e1159 = rd_3[1u];
rd_3[1u] = max(_e1159, 0.002f);
local_15 = _e1119;
continue;
} else {
break;
}
continuing {
phi_5732_ = (_e870 + 1i);
phi_6024_ = true;
let _e2225 = local_15;
phi_5961_ = _e2225;
let _e2228 = local_16;
phi_5802_ = _e2228;
}
}
let _e1163 = phi_5801_;
let _e1164 = bsM;
if (_e569 || (_e1164 != 2i)) {
let _e1167 = ro_3;
let _e1168 = rd_3;
let _e1169 = bsT;
phi_5794_ = (_e1167 + (_e1168 * _e1169));
} else {
let _e1172 = qw;
phi_5794_ = _e1172;
}
let _e1174 = phi_5794_;
q_6 = _e1174;
if _e569 {
let _e1175 = bsI;
phi_5795_ = max(_e1175, 0i);
} else {
phi_5795_ = 0i;
}
let _e1178 = phi_5795_;
let _e1180 = bsG[_e1178];
g_4 = _e1180;
let _e1181 = ro_3;
let _e1183 = _e1180.xy;
let _e1186 = normalize(((_e1181.xz - _e1183) + vec2<f32>(0.0001f, 0.0001f)));
wq = _e1186;
let _e1187 = q_6;
let _e1189 = (_e1187.xz - _e1183);
dq2_ = _e1189;
let _e1192 = wq[0u];
let _e1194 = dq2_[1u];
let _e1197 = wq[1u];
let _e1199 = dq2_[0u];
param_149 = vec2<f32>(dot(_e1186, _e1189), ((_e1192 * _e1194) - (_e1197 * _e1199)));
let _e1203 = bsAng_f((&param_149));
let _e1205 = q_6[1u];
let _e1207 = g_4[3u];
let _e1208 = (_e1205 / _e1207);
let _e1209 = bsPx;
let _e1210 = bsT;
let _e1211 = (_e1209 * _e1210);
let _e1212 = bsM;
if (_e1212 == 1i) {
let _e1214 = q_6;
phi_5797_ = _e1214.xz;
} else {
if _e569 {
let _e1217 = g_4[2u];
let _e1219 = bsI;
let _e1223 = q_6[1u];
phi_5796_ = vec2<f32>(((_e1203 * _e1217) + (f32(_e1219) * 7f)), _e1223);
} else {
let _e1226 = q_6[0u];
let _e1228 = q_6[2u];
let _e1231 = q_6[1u];
phi_5796_ = vec2<f32>((_e1226 + (0.6f * _e1228)), _e1231);
}
let _e1234 = phi_5796_;
phi_5797_ = _e1234;
}
let _e1236 = phi_5797_;
uv_1 = _e1236;
let _e1237 = bsL;
ld_1 = _e1237.xy;
n_1 = _e1163;
if _e569 {
let _e1239 = q_6;
d_4 = normalize(((_e1239.xz - _e1183) + vec2<f32>(0.0001f, 0.0001f)));
let _e1245 = d_4[0u];
let _e1246 = bsM;
if (_e1246 == 3i) {
let _e1248 = bsHat;
phi_5823_ = (1f / _e1248);
} else {
let _e1253 = g_4[2u];
let _e1255 = g_4[3u];
phi_5823_ = (((1.2f * (_e1208 - 0.45f)) * _e1253) / _e1255);
}
let _e1258 = phi_5823_;
let _e1260 = d_4[1u];
n_1 = normalize(vec3<f32>(_e1245, _e1258, _e1260));
let _e1263 = bsL;
let _e1266 = n_1[2u];
let _e1269 = n_1[0u];
ld_1[0u] = dot(_e1263.xz, vec2<f32>(-(_e1266), _e1269));
}
let _e1273 = q_6;
let _e1276 = length((_e1273.xz - _e1183));
let _e1277 = bsM;
phi_5824_ = 0f;
if (_e1277 == 5i) {
let _e1279 = bsU;
let _e1280 = rd_3;
let _e1283 = normalize((cross(_e1279, _e1280) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
n_1 = _e1283;
let _e1284 = q_6;
let _e1285 = bsA;
let _e1287 = bsU;
let _e1289 = bsE[1u];
let _e1293 = bsR;
phi_5824_ = clamp((dot(((_e1284 - _e1285) - (_e1287 * _e1289)), _e1283) / _e1293), -1f, 1f);
}
let _e1297 = phi_5824_;
let _e1298 = bsM;
if (_e1298 == 0i) {
let _e1300 = (*p_4)[0u];
let _e1304 = (*p_4)[1u];
let _e1306 = (*p_4)[0u];
phi_5826_ = vec2<f32>(((_e1300 * 1.6f) + (_e611 * 0.006f)), ((_e1304 * 7f) + (0.3f * sin((_e1306 * 5f)))));
} else {
let _e1312 = bsM;
if (_e1312 == 5i) {
let _e1315 = bsE[1u];
let _e1317 = bsU;
let _e1321 = bsA[0u];
let _e1326 = bsA[1u];
phi_5825_ = vec2<f32>((((_e1315 * 4f) * length(_e1317)) + (_e1321 * 9f)), ((_e1297 * 4f) + (_e1326 * 5f)));
} else {
phi_5825_ = vec2<f32>((_e1203 * 50f), (_e1276 * 2f));
}
let _e1334 = phi_5825_;
phi_5826_ = _e1334;
}
let _e1336 = phi_5826_;
param_150 = _e1336;
let _e1337 = noise_f((&param_150));
let _e1338 = bsM;
if (_e1338 == 1i) {
phi_5827_ = vec2<f32>(0f, 0f);
} else {
let _e1340 = ld_1;
phi_5827_ = normalize((_e1340 + vec2<f32>(0.0001f, 0.0001f)));
}
let _e1344 = phi_5827_;
param_151 = _e1236;
let _e1345 = bsT;
param_152 = _e1345;
param_153 = _e1344;
let _e1346 = bsMud_f((&param_151), (&param_152), (&param_153), (&param_154));
let _e1347 = param_154;
let _e1348 = q_6;
let _e1349 = n_1;
at = (_e1348 + (_e1349 * 0.04f));
let _e1352 = bsM;
if (_e1352 == 2i) {
let _e1354 = bsN;
let _e1356 = q_6[0u];
let _e1361 = (_e1354 - 0.5f);
let _e1364 = bsF;
let _e1366 = ((((log2(max(_e1356, 1f)) - 1.2f) * 1.3888888f) + (0.5f * _e1361)) + (0.12f * _e1364));
if _e569 {
let _e1367 = bsI;
if (_e1367 < 2i) {
let _e1369 = bsI;
phi_5836_ = _e1369;
} else {
let _e1370 = bsI;
if (_e1370 < 4i) {
let _e1372 = bsI;
phi_5835_ = (5i - _e1372);
} else {
phi_5835_ = 4i;
}
let _e1375 = phi_5835_;
phi_5836_ = _e1375;
}
let _e1377 = phi_5836_;
phi_5837_ = _e1377;
} else {
let _e1380 = (i32(clamp(_e1366, 0f, 4.99f)) + 3i);
phi_5837_ = (_e1380 - (i32(floor((f32(_e1380) / f32(5i)))) * 5i));
}
let _e1389 = phi_5837_;
let _e1390 = fract(_e1366);
param_155 = 0.07f;
param_156 = (_e1390 - 0.93f);
let _e1393 = bsIn_f((&param_155), (&param_156));
let _e1404 = q_6[1u];
let _e1409 = bsF;
phi_5873_ = _e1347;
phi_5845_ = ((((smoothstep(0f, 0.14f, _e1390) * _e1393) * step(0f, _e1366)) * step(_e1366, 5f)) * smoothstep(0f, 0.3f, ((((0.5f + (0.35f * fract((f32(_e1389) * 0.618f)))) - (_e1404 * 0.18518518f)) + (0.45f * _e1361)) + (0.1f * _e1409))));
if _e569 {
param_157 = 0.02f;
param_158 = (abs((_e1208 - 0.655f)) - 0.215f);
let _e1417 = bsIn_f((&param_157), (&param_158));
let _e1423 = q_6[1u];
let _e1433 = bsT;
let _e1435 = bsT;
phi_5873_ = (_e1347 + ((((0.75f * _e1417) * (0.35f + (0.65f * smoothstep(0.2f, 0.5f, _e1354)))) * sin((((_e1423 * 62f) + (2.5f * sin((_e1203 * 4f)))) + (5f * _e1354)))) / (1f + ((0.03f * _e1433) * _e1435))));
phi_5845_ = _e1417;
}
let _e1441 = phi_5873_;
let _e1443 = phi_5845_;
param_159 = _e1389;
let _e1444 = bsKind_f((&param_159));
let _e1446 = bsClay;
param_160 = _e1389;
let _e1450 = bsLv_f((&param_160));
if _e569 {
let _e1454 = (*p_4)[0u];
let _e1457 = (*p_4)[1u];
phi_5846_ = vec2<f32>((0.5f + (_e1454 * 0.55f)), (0.5f - _e1457));
} else {
let _e1462 = q_6[1u];
phi_5846_ = vec2<f32>((1f - (_e1366 * 0.2f)), clamp((1f - (_e1462 * 0.16666667f)), 0f, 1f));
}
let _e1468 = phi_5846_;
param_161 = _e1468;
let _e1469 = piece_f((&param_161));
pm = _e1469;
let _e1474 = pm[3u];
if _e569 {
param_162 = _e1389;
let _e1483 = bsKind_f((&param_162));
param_163 = _e1389;
let _e1484 = bsLv_f((&param_163));
phi_5848_ = mix(vec3<f32>(0.4f, 0.1f, 0.045f), _e1483, vec3((0.5f * _e1484)));
} else {
phi_5848_ = vec3<f32>(0.42f, 0.11f, 0.05f);
}
let _e1489 = phi_5848_;
if _e569 {
let _e1491 = g_4[2u];
phi_5857_ = ((_e1203 * _e1491) * 2.6f);
} else {
let _e1495 = uv_1[0u];
phi_5857_ = (_e1495 * 0.9f);
}
let _e1498 = phi_5857_;
if _e569 {
let _e1502 = given.uOwn[5i];
phi_5860_ = ((_e1208 - 0.14f) / (1f + (1.1f * max(_e1502, 0f))));
} else {
let _e1507 = q_6[1u];
phi_5860_ = ((_e1507 - 0.5f) * 0.16666667f);
}
let _e1511 = phi_5860_;
if _e569 {
param_164 = (0.5f + (0.3f * _e1203));
let _e1516 = band_f((&param_164));
phi_5862_ = (0.45f + (0.55f * _e1516));
} else {
phi_5862_ = 1f;
}
let _e1520 = phi_5862_;
if _e569 {
let _e1523 = given.uOwn[5i];
phi_5863_ = (0.85f * clamp((1f + _e1523), 0f, 1f));
} else {
let _e1529 = given.uOwn[5i];
phi_5863_ = max(_e1529, 0f);
}
let _e1532 = phi_5863_;
param_165 = (mix(_e1346, ((_e1444 * _e1346) / _e1446), vec3(((select(0.65f, 0.5f, _e569) * _e1443) * _e1450))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.6f, 0.55f, 0.54f) + (_e1469.xyz * 0.25f)), vec3((0.8f * smoothstep(0.1f, 0.7f, (_e1474 * (0.7f + (0.6f * _e1354))))))));
param_166 = _e1498;
param_167 = _e1511;
param_168 = (0.004f + (_e1211 * 0.25f));
param_169 = _e1520;
param_170 = _e1489;
param_171 = _e1532;
let _e1533 = bsPaint_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
if _e569 {
phi_5864_ = (1f - (0.45f * smoothstep(0.85f, 1f, _e1208)));
} else {
let _e1537 = q_6[1u];
phi_5864_ = (0.8f + (0.2f * smoothstep(0f, 0.7f, (_e1537 + (0.4f * _e1354)))));
}
let _e1544 = phi_5864_;
let _e1546 = n_1;
let _e1547 = bsL;
if _e569 {
phi_5874_ = (0.5f + (0.35f * _e1208));
} else {
let _e1554 = n_1[1u];
phi_5874_ = (0.6f + (0.4f * _e1554));
}
let _e1558 = phi_5874_;
let _e1560 = (1f + (0.5f * _e1441));
if _e569 {
let _e1563 = given.uMic;
let _e1567 = n_1[0u];
phi_5876_ = ((((0.1f + (0.1f * _e1563)) + (0.14f * clamp(-(_e1567), 0f, 1f))) * (1f - (0.5f * _e1208))) * _e1560);
} else {
let _e1576 = q_6[1u];
let _e1583 = n_1[1u];
phi_5876_ = ((0.16f * (0.35f + (0.65f / (1f + (0.5f * _e1576))))) * (0.75f - (0.35f * _e1583)));
}
let _e1588 = phi_5876_;
phi_5928_ = _e1588;
phi_5915_ = (_e1558 * _e1560);
phi_5890_ = (dot(_e1546, _e1547) + (0.35f * _e1441));
phi_5877_ = (_e1533 * _e1544);
} else {
let _e1589 = bsM;
let _e1591 = bsM;
if ((_e1589 == 3i) || (_e1591 == 4i)) {
let _e1603 = bsM;
if (_e1603 == 3i) {
phi_5833_ = (1f - (0.45f * fract(((_e1276 * 2.6f) + (0.04f * sin((_e1203 * 14f)))))));
} else {
phi_5833_ = 0.55f;
}
let _e1608 = phi_5833_;
let _e1610 = bsM;
if (_e1610 == 3i) {
let _e1612 = n_1;
let _e1613 = bsL;
phi_5834_ = (dot(_e1612, _e1613) + (0.35f * (_e1337 - 0.5f)));
} else {
phi_5834_ = 0f;
}
let _e1619 = phi_5834_;
let _e1620 = bsM;
let _e1623 = q_6;
let _e1624 = n_1;
at = (_e1623 + (_e1624 * 0.1f));
phi_5929_ = 0.06f;
phi_5917_ = select(0.35f, 0.9f, (_e1620 == 3i));
phi_5893_ = _e1619;
phi_5880_ = ((vec3<f32>(0.5f, 0.38f, 0.2f) * (0.4f + (0.7f * _e1337))) * _e1608);
} else {
let _e1627 = bsM;
if (_e1627 == 5i) {
let _e1629 = bsI;
if (_e1629 < 0i) {
phi_5828_ = 0f;
} else {
let _e1632 = bsE[1u];
phi_5828_ = smoothstep(0.9f, 1f, _e1632);
}
let _e1635 = phi_5828_;
let _e1636 = n_1;
let _e1638 = rd_3;
let _e1644 = bsU;
n_1 = normalize((((_e1636 * _e1297) - (_e1638 * sqrt((1f - (_e1297 * _e1297))))) + (normalize((_e1644 + vec3<f32>(0.00001f, 0.00001f, 0.00001f))) * _e1635)));
let _e1654 = (mix(vec3<f32>(0.4f, 0.3f, 0.21f), vec3<f32>(0.62f, 0.51f, 0.38f), vec3(_e1635)) * (0.7f + (0.5f * _e1337)));
let _e1655 = bsI;
phi_5883_ = _e1654;
if (_e1655 < 0i) {
let _e1658 = bsE[1u];
phi_5883_ = (_e1654 * (1.2f + smoothstep(0.75f, 1f, fract((_e1658 * 11f)))));
}
let _e1665 = phi_5883_;
let _e1666 = n_1;
let _e1667 = bsL;
let _e1670 = given.uKeys;
let _e1675 = n_1[1u];
let _e1678 = n_1[1u];
let _e1682 = q_6;
let _e1683 = bsL;
at = ((_e1682 + (_e1683 * 0.4f)) + (_e1666 * 0.1f));
phi_5930_ = (0.14f * (0.6f - (0.5f * _e1678)));
phi_5918_ = (0.6f + (0.4f * _e1675));
phi_5894_ = (dot(_e1666, _e1667) * (1f + (0.3f * _e1670)));
phi_5882_ = _e1665;
} else {
let _e1688 = mix(_e1346, vec3<f32>(0.62f, 0.48f, 0.32f), vec3<f32>(0.55f, 0.55f, 0.55f));
let _e1690 = bsL[1u];
at[1u] = 0f;
phi_5884_ = _e1688;
if _e734 {
let _e1694 = q_6[2u];
phi_5884_ = (_e1688 * (1f - (0.35f * clamp((1f - _e1694), 0f, 1f))));
}
let _e1701 = phi_5884_;
phi_5930_ = 0f;
phi_5918_ = 0.8f;
phi_5894_ = (_e1690 * 0.66f);
phi_5882_ = _e1701;
}
let _e1703 = phi_5930_;
let _e1705 = phi_5918_;
let _e1707 = phi_5894_;
let _e1709 = phi_5882_;
phi_5929_ = _e1703;
phi_5917_ = _e1705;
phi_5893_ = _e1707;
phi_5880_ = _e1709;
}
let _e1711 = phi_5929_;
let _e1713 = phi_5917_;
let _e1715 = phi_5893_;
let _e1717 = phi_5880_;
phi_5928_ = _e1711;
phi_5915_ = _e1713;
phi_5890_ = _e1715;
phi_5877_ = _e1717;
}
let _e1719 = phi_5928_;
let _e1721 = phi_5915_;
let _e1723 = phi_5890_;
let _e1725 = phi_5877_;
let _e1727 = local_6;
let _e1729 = bsM;
phi_5908_ = _e1725;
if ((_e1727 < 0f) && (_e1729 != 4i)) {
let _e1732 = bsF;
let _e1736 = bsM;
if (_e1736 == 1i) {
let _e1739 = local_7;
let _e1742 = local_8;
let _e1744 = bsN;
phi_5886_ = (-(_e1739) * smoothstep(0f, 0.3f, (((_e1742 * -1.5f) - _e1744) + 0.2f)));
} else {
let _e1750 = local_9;
let _e1753 = n_1[1u];
let _e1755 = bsN;
let _e1759 = bsF;
let _e1763 = bsM;
let _e1767 = bsM;
if (_e1767 == 2i) {
let _e1769 = q_6[1u];
phi_5885_ = ((0.12f * (1f - smoothstep(0f, 0.5f, _e1769))) + select(0.25f, -0.5f, _e569));
} else {
phi_5885_ = 0f;
}
let _e1776 = phi_5885_;
phi_5886_ = (-(_e1750) * smoothstep(0f, 0.3f, (((((_e1753 - 0.62f) + (0.45f * (_e1755 - 0.5f))) + (0.18f * (_e1759 - 0.5f))) + select(0f, 0.22f, (_e1763 == 3i))) + _e1776)));
}
let _e1781 = phi_5886_;
phi_5908_ = mix(_e1725, (vec3<f32>(0.82f, 0.86f, 0.93f) * (0.93f + (0.07f * _e1732))), vec3(_e1781));
}
let _e1785 = phi_5908_;
let _e1786 = (*p_4)[0u];
let _e1789 = ((_e1786 + 0.7f) - (1.4f * _e617));
let _e1796 = bsSun;
bsSun = (_e1796 * (1f + ((0.8f * _e617) / (1f + ((12f * _e1789) * _e1789)))));
let _e1799 = fract((_e611 * 0.03846154f));
if _e569 {
let _e1800 = at;
let _e1802 = bsL;
let _e1805 = at[1u];
let _e1809 = bsL[1u];
phi_5887_ = ((_e1800.xz + ((_e1802.xz * (4f - _e1805)) / vec2(_e1809))) - vec2<f32>(0.8f, (13f - (11f * _e1799))));
} else {
let _e1817 = at;
phi_5887_ = (_e1817.xy - vec2<f32>((15f - (13f * _e1799)), (3.4f + (1.2f * _e1799))));
}
let _e1826 = phi_5887_;
kq = _e1826;
let _e1833 = kq[0u];
kq[0u] = (_e1833 + (((2.5f - _e1799) * sin((_e1799 * 9f))) * 0.3f));
if _e569 {
let _e1836 = kq;
phi_5898_ = _e1836;
} else {
let _e1838 = kq[1u];
let _e1839 = kq[0u];
let _e1842 = kq[0u];
let _e1843 = kq[1u];
phi_5898_ = vec2<f32>((_e1838 - (0.4f * _e1839)), (_e1842 + (0.4f * _e1843)));
}
let _e1848 = phi_5898_;
param_172 = (_e1848 * vec2<f32>(1.2820513f, 1.2820513f));
let _e1850 = bsKite_f((&param_172));
param_173 = 0.1f;
param_174 = (abs((_e1799 - 0.5f)) - 0.4f);
let _e1855 = bsIn_f((&param_173), (&param_174));
let _e1858 = given.uPhrase;
if _e569 {
let _e1864 = bsI;
let _e1866 = bsM;
let _e1869 = bsI;
let _e1871 = at;
param_175 = _e1871;
param_176 = select(_e1869, 1i, ((_e1864 < 0i) || (_e1866 < 2i)));
let _e1872 = bsLaneSun_f((&param_175), (&param_176));
phi_5899_ = _e1872;
} else {
let _e1873 = at;
param_177 = _e1873;
let _e1874 = bsSunAt_f((&param_177));
phi_5899_ = _e1874;
}
let _e1876 = phi_5899_;
let _e1877 = ((clamp(_e1723, 0f, 1f) * (1f - (((0.75f * _e1850) * _e1855) * clamp((_e1858 * 1.6f), 0f, 1f)))) * _e1876);
let _e1878 = bsI;
phi_5902_ = _e1877;
if (_e1878 >= 0i) {
let _e1881 = at[1u];
let _e1883 = lU[1u];
param_178 = clamp((_e1881 / _e1883), 0f, 1f);
let _e1886 = bsNotch_f((&param_178));
let _e1887 = at;
param_179 = _e1887;
let _e1888 = lA;
param_180 = _e1888;
param_181 = _e723;
param_182 = _e1886;
let _e1889 = bsCast_f((&param_179), (&param_180), (&param_181), (&param_182));
phi_5902_ = (_e1877 * (1f - _e1889));
}
let _e1893 = phi_5902_;
phi_5901_ = _e1893;
phi_5900_ = 0i;
loop {
let _e1895 = phi_5901_;
let _e1897 = phi_5900_;
local_10 = _e1895;
let _e1900 = bsM;
if ((((_e1897 < 2i) && _e569) && (_e1900 == 2i)) && (_e1895 > 0f)) {
let _e1905 = bsI;
param_183 = _e1905;
param_184 = _e1897;
param_185 = _e1180;
bsPeg_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188));
let _e1906 = param_186;
let _e1907 = param_187;
let _e1908 = param_188;
let _e1909 = at;
param_189 = _e1909;
param_190 = _e1906;
param_191 = _e1907;
param_192 = _e1908;
let _e1910 = bsCast_f((&param_189), (&param_190), (&param_191), (&param_192));
local_20 = (_e1895 * (1f - _e1910));
continue;
} else {
break;
}
continuing {
let _e2311 = local_20;
phi_5901_ = _e2311;
phi_5900_ = (_e1897 + 1i);
}
}
let _e1914 = bsSun;
let _e1916 = local_10;
let _e1918 = bsAmb;
let _e1921 = bsClay;
let _e1922 = bsSun;
let _e1927 = bsHaze;
let _e1928 = bsM;
if (_e1928 == 1i) {
let _e1930 = bsT;
phi_5991_ = (_e1930 * 1.5f);
} else {
let _e1932 = bsT;
let _e1934 = local_11;
phi_5991_ = max(((_e1932 + _e1934) - 9f), 0f);
}
let _e1939 = phi_5991_;
let _e1942 = given.uSpace;
let _e1951 = mix(_e1927, (_e1785 * (((_e1914 * _e1916) + (_e1918 * _e1721)) + ((_e1921 * _e1922) * _e1719))), vec3(exp(((-(_e1939) * (0.016f + (0.018f * _e1942))) * (1f - (0.4f * _e568))))));
let _e1952 = bsM;
phi_6060_ = _e1951;
if (_e734 && (_e1952 == 2i)) {
let _e1955 = bsHaze;
let _e1957 = q_6[1u];
let _e1959 = q_6[1u];
let _e1964 = q_6[0u];
let _e1968 = bsN;
let _e1977 = q_6;
let _e1979 = q_6[1u];
let _e1985 = (_e1977.xy - vec2<f32>((8.35f - (0.04f * sin((_e1979 * 3f)))), 0f));
dq = _e1985;
let _e1986 = rd_3;
let _e1989 = rd_3[2u];
let _e1995 = (_e1985 + ((_e1986.xy / vec2(max(-(_e1989), 0.05f))) * 0.16f));
din = _e1995;
let _e1997 = dq[0u];
let _e2001 = dq[1u];
let _e2008 = din[0u];
let _e2012 = din[1u];
let _e2016 = length(max(vec2<f32>((abs(_e2008) - 0.22f), (_e2012 - 1.6f)), vec2<f32>(0f, 0f)));
let _e2018 = bsClay;
let _e2020 = bsAmb;
let _e2021 = bsSun;
param_193 = (_e1211 + 0.01f);
param_194 = (_e2016 + -0.31f);
let _e2027 = bsIn_f((&param_193), (&param_194));
let _e2036 = given.uMic;
let _e2038 = bsNight;
let _e2042 = given.uKeys;
param_195 = _e1211;
param_196 = (length(max(vec2<f32>((abs(_e1997) - 0.22f), (_e2001 - 1.6f)), vec2<f32>(0f, 0f))) - 0.32f);
let _e2047 = bsIn_f((&param_195), (&param_196));
phi_6060_ = mix(mix(_e1951, (_e1955 * 0.85f), vec3(((0.3f / (1f + ((12f * _e1957) * _e1959))) * (0.6f + (0.4f * sin((((_e1964 * 0.9f) + (_e611 * 0.08f)) + (5f * _e1968)))))))), (mix(((_e2018 * 0.3f) * (_e2020 + (_e2021 * 0.06f))), vec3<f32>(0.006f, 0.011f, 0.03f), vec3(_e2027)) + ((vec3<f32>(1.5f, 0.6f, 0.16f) * clamp((1.1f - length((_e1995 - vec2<f32>(0.1f, 0.5f)))), 0f, 1f)) * (((_e2036 * 0.9f) + (0.8f * _e2038)) + (0.1f * _e2042)))), vec3(_e2047));
}
let _e2051 = phi_6060_;
let _e2053 = rd_3[1u];
param_197 = _e2053;
param_198 = _e861;
let _e2054 = bsSky_f((&param_197), (&param_198));
let _e2055 = bsHaze;
let _e2058 = (*p_4)[1u];
let _e2064 = mix(_e2054, _e2055, vec3(((0.5f * smoothstep(0.45f, 0.9f, _e1337)) * clamp((1.2f - (2.2f * _e2058)), 0f, 1f))));
let _e2065 = bsM;
phi_6059_ = _e2051;
if (_e2065 == 0i) {
phi_6059_ = _e2064;
}
let _e2068 = phi_6059_;
let _e2069 = bsM;
if ((_e2069 == 5i) && _e734) {
let _e2072 = bsClay;
let _e2073 = bsSun;
let _e2075 = bsAmb;
phi_5992_ = (_e2072 * ((_e2073 * 0.3f) + _e2075));
} else {
let _e2078 = bsHaze;
let _e2079 = bsClay;
let _e2082 = bsSun;
let _e2084 = bsAmb;
let _e2088 = bsT;
phi_5992_ = mix(_e2078, ((mix(_e2079, vec3<f32>(0.62f, 0.48f, 0.32f), vec3<f32>(0.55f, 0.55f, 0.55f)) * 0.85f) * ((_e2082 * 0.5f) + (_e2084 * 0.8f))), vec3(exp((-0.03f * _e2088))));
}
let _e2094 = phi_5992_;
let _e2096 = local_12;
phi_6055_ = _e2094;
if _e2096 {
let _e2097 = bsHaze;
phi_6055_ = mix(_e2094, (_e2097 * 0.8f), vec3<f32>(0.7f, 0.7f, 0.7f));
}
let _e2101 = phi_6055_;
let _e2102 = bsM2_;
if (_e2102 == 0i) {
phi_6061_ = _e2064;
} else {
let _e2104 = bsM2_;
let _e2105 = (_e2104 == 1i);
phi_4921_ = _e2105;
if !(_e2105) {
let _e2107 = bsM;
phi_4921_ = ((_e2107 == 5i) && _e734);
}
let _e2111 = phi_4921_;
phi_6061_ = select(_e2068, _e2101, vec3(_e2111));
}
let _e2115 = phi_6061_;
let _e2116 = bsC;
let _e2118 = mix(_e2115, _e2068, vec3(_e2116));
let _e2120 = local_13;
phi_6075_ = _e2118;
if _e2120 {
let _e2122 = bsClay;
let _e2124 = bsSun;
let _e2126 = bsAmb;
let _e2130 = rd_3[1u];
let _e2136 = local_14;
phi_6075_ = mix((_e2118 * vec3<f32>(0.8f, 0.84f, 0.86f)), (mix(_e2122, vec3<f32>(0.12f, 0.18f, 0.2f), vec3<f32>(0.6f, 0.6f, 0.6f)) * ((_e2124 * 0.12f) + (_e2126 * 0.6f))), vec3((_e2136 * (0.12f + (0.4f * pow(max(_e2130, 0f), 0.7f))))));
}
let _e2141 = phi_6075_;
let _e2143 = given.uHits;
let _e2144 = (1f - _e2143);
let _e2146 = (0.4f + (0.6f * _e2144));
let _e2150 = (select(vec3<f32>(6.4f, 3.7f, 0.6f), vec3<f32>(-0.7f, 2.5f, 4.6f), _e721) - vec3<f32>(0f, (0.9f * _e2144), 0f));
let _e2153 = vec3<f32>(0f, (0.5f + (0.3f * _e2144)), 0f);
let _e2154 = ro_3;
param_199 = _e2154;
let _e2155 = rd_3;
param_200 = _e2155;
param_201 = _e2150;
param_202 = _e2153;
let _e2156 = bsSeg_f((&param_199), (&param_200), (&param_201), (&param_202));
e_2 = _e2156;
phi_6073_ = _e2150;
phi_6071_ = _e2146;
if _e756 {
phi_5004_ = _e734;
if _e734 {
phi_5004_ = _e824;
}
let _e2158 = phi_5004_;
phi_6070_ = _e2150;
if _e2158 {
phi_6070_ = mix(_e2150, vec3<f32>(8.1f, (5.4f - (0.5f * _e2144)), 0.7f), vec3(-(_e755)));
}
let _e2166 = phi_6070_;
phi_6072_ = _e2146;
if _e809 {
phi_6072_ = (_e2146 * (1f + (2.2f * _e755)));
}
let _e2171 = phi_6072_;
let _e2172 = ro_3;
param_203 = _e2172;
let _e2173 = rd_3;
param_204 = _e2173;
param_205 = _e2166;
param_206 = _e2153;
let _e2174 = bsSeg_f((&param_203), (&param_204), (&param_205), (&param_206));
e_2 = _e2174;
phi_6073_ = _e2166;
phi_6071_ = _e2171;
}
let _e2176 = phi_6073_;
let _e2178 = phi_6071_;
let _e2180 = e_2[0u];
let _e2182 = e_2[0u];
let _e2187 = ro_3;
let _e2188 = rd_3;
let _e2190 = e_2[2u];
param_207 = ((((_e2187 + (_e2188 * _e2190)) - _e2176).xy * 5f) + vec2((2f * _e2144)));
let _e2199 = noise_f((&param_207));
let _e2204 = bsClay;
let _e2206 = bsSun;
param_208 = mix(_e2141, (((_e2204 + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e2206) * 0.4f), vec3(clamp(((exp(((-(_e2180) * _e2182) / (_e2178 * _e2178))) * (0.35f + (1.1f * _e2199))) * _e2143), 0f, 1f)));
let _e2212 = screenOf_f((&param_208));
return _e2212;
}
fn rot_f(a_6: ptr<function, f32>) -> mat2x2<f32> {
let _e435 = (*a_6);
let _e436 = cos(_e435);
let _e437 = (*a_6);
let _e438 = sin(_e437);
return mat2x2<f32>(vec2<f32>(_e436, -(_e438)), vec2<f32>(_e438, _e436));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_209: f32;
var phi_6100_: f32;
let _e438 = given.uStand[0u];
param_209 = _e438;
let _e439 = rot_f((&param_209));
let _e440 = (*p_5);
(*p_5) = (_e439 * _e440);
let _e444 = given.uBend[0u];
if (_e444 > 1.5f) {
let _e446 = (6.2831855f / _e444);
let _e447 = (*p_5);
let _e448 = length(_e447);
if (_e448 > 0.00001f) {
let _e451 = (*p_5)[1u];
let _e453 = (*p_5)[0u];
phi_6100_ = atan2(_e451, _e453);
} else {
phi_6100_ = 0f;
}
let _e456 = phi_6100_;
let _e463 = abs(((_e456 - (floor((_e456 / _e446)) * _e446)) - (3.1415927f / _e444)));
(*p_5) = (vec2<f32>(cos(_e463), sin(_e463)) * _e448);
}
let _e470 = given.uBend[1u];
let _e472 = (*p_5);
let _e473 = (*p_5);
let _e478 = (*p_5);
(*p_5) = (_e478 * max(0.2f, (1f + ((0.55f * _e470) * dot(_e472, _e473)))));
let _e482 = given.uBend[2u];
let _e485 = (*p_5)[1u];
let _e488 = given.uTime;
let _e492 = (*p_5)[1u];
let _e500 = (*p_5)[0u];
let _e505 = (*p_5)[0u];
let _e514 = (*p_5);
(*p_5) = (_e514 + (vec2<f32>((sin(((_e485 * 9f) + (_e488 * 0.53f))) + (0.6f * sin(((_e492 * 21f) - (_e488 * 0.71f))))), (sin(((_e500 * 8f) - (_e488 * 0.47f))) + (0.6f * sin(((_e505 * 19f) + (_e488 * 0.67f)))))) * (0.02f * _e482)));
let _e516 = (*p_5);
let _e519 = given.uStand[3u];
let _e523 = given.uStand;
return ((_e516 / vec2(_e519)) + _e523.yz);
}
fn main_1() {
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec3<f32>;
var param_213: vec2<f32>;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: vec2<f32>;
var phi_5676_: vec2<f32>;
var phi_5677_: vec3<f32>;
let _e443 = gl_FragCoord_1[0u];
let _e446 = given.uRes[1u];
let _e448 = gl_FragCoord_1[1u];
let _e450 = gl_FragCoord_1;
let _e455 = vec4<f32>(_e443, (_e446 - _e448), _e450.z, _e450.w).xy;
let _e457 = given.uRes;
let _e461 = ((_e455 - (_e457 * 0.5f)) / vec2(_e446));
let _e463 = given.uSize;
let _e466 = (_e461 / vec2((0.5f + _e463)));
let _e468 = given.uWorld;
let _e469 = (_e468 > 0.5f);
phi_5676_ = _e466;
if _e469 {
param_210 = _e466;
let _e470 = worldStand_f((&param_210));
phi_5676_ = _e470;
}
let _e472 = phi_5676_;
param_211 = _e472;
let _e473 = render_f((&param_211));
let _e474 = max(_e473, vec3<f32>(0f, 0f, 0f));
phi_5677_ = _e474;
if _e469 {
param_212 = _e474;
param_213 = _e461;
let _e475 = worldColour_f((&param_212), (&param_213));
phi_5677_ = _e475;
}
let _e477 = phi_5677_;
param_214 = _e477;
let _e479 = given.uHue;
param_215 = _e479;
let _e480 = hueShift_f((&param_214), (&param_215));
param_216 = _e480;
let _e481 = grade_f((&param_216));
let _e483 = given.uTime;
param_217 = (_e455 + vec2((fract(_e483) * 91.7f)));
let _e488 = hash21_f((&param_217));
let _e493 = clamp((_e481 + vec3(((_e488 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e493.x, _e493.y, _e493.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
