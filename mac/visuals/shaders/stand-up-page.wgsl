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
var<private> spZF: f32;
var<private> spZB: f32;
var<private> spXB: f32;
var<private> spFin: f32;
var<private> spG: f32;
var<private> spFD: f32;
var<private> spPa: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> spL: vec3<f32>;
var<private> spSun: vec2<f32>;
var<private> spE: vec2<f32>;
var<private> spBow: f32;
var<private> spO: vec2<f32>;
var<private> spPen: f32;
var<private> spK: vec3<f32>;
var<private> spA: vec3<f32>;
var<private> spPx: f32;
var<private> spWi: f32;
var<private> spW: vec2<f32>;
var<private> spTw: array<vec4<f32>, 5>;
var<private> spTz: array<vec4<f32>, 5>;
var<private> spTs: array<vec2<f32>, 5>;
var<private> spGr: f32;
var<private> spWa: f32;
var<private> spS: array<f32, 7>;
var<private> spC: array<f32, 7>;
var<private> spZ: array<f32, 7>;
var<private> spWd: array<f32, 7>;
var<private> spI: array<vec4<f32>, 9>;
var<private> spHz: vec3<f32>;
var<private> spPhi: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e437 = (*p);
(*p) = fract((_e437 * vec2<f32>(105.354f, 406.228f)));
let _e440 = (*p);
let _e441 = (*p);
let _e444 = (*p);
(*p) = (_e444 + vec2(dot(_e440, (_e441 + vec2<f32>(47.04f, 47.04f)))));
let _e448 = (*p)[0u];
let _e450 = (*p)[1u];
return fract((_e448 * _e450));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e437 = (*c);
let _e445 = (*c)[2u];
let _e449 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e437.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e449)) * _e445);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e439 = (*c_1);
let _e444 = (*c_1);
let _e450 = (*c_1)[2u];
let _e452 = (*c_1)[1u];
let _e455 = mix(vec4<f32>(_e439.z, _e439.y, -1f, 0.6666667f), vec4<f32>(_e444.y, _e444.z, 0f, -0.33333334f), vec4(step(_e450, _e452)));
q = _e455;
let _e458 = (*c_1)[0u];
let _e463 = (*c_1)[0u];
let _e468 = q[0u];
let _e469 = (*c_1)[0u];
r = mix(vec4<f32>(_e455.x, _e455.y, _e455.w, _e458), vec4<f32>(_e463, _e455.y, _e455.z, _e455.x), vec4(step(_e468, _e469)));
let _e474 = r[0u];
let _e476 = r[3u];
let _e478 = r[1u];
let _e480 = (_e474 - min(_e476, _e478));
let _e482 = r[2u];
let _e483 = r[3u];
let _e484 = r[1u];
let _e491 = r[0u];
let _e494 = r[0u];
return vec3<f32>(abs((_e482 + ((_e483 - _e484) / ((6f * _e480) + 0.000001f)))), (_e480 / (_e491 + 0.000001f)), _e494);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_9937_: bool;
let _e441 = given.uCalm;
let _e442 = (_e441 <= 0f);
phi_9937_ = _e442;
if _e442 {
let _e444 = given.uPull;
phi_9937_ = (_e444 <= 0f);
}
let _e447 = phi_9937_;
if _e447 {
let _e448 = (*c_2);
return _e448;
}
let _e449 = (*c_2);
param = _e449;
let _e450 = gradeToHsv_f((&param));
h = _e450;
let _e452 = given.uArcMid;
let _e454 = given.uArcWide;
let _e456 = h[0u];
let _e464 = h[1u];
let _e467 = h[2u];
param_1 = vec3<f32>(fract((_e452 + (_e454 * sin((6.2831855f * (_e456 - 0.32f)))))), (_e464 * 0.9f), _e467);
let _e469 = gradeToRgb_f((&param_1));
let _e470 = (*c_2);
let _e472 = given.uPull;
(*c_2) = mix(_e470, _e469, vec3(_e472));
let _e475 = (*c_2);
let _e477 = (*c_2);
(*c_2) = mix(_e477, vec3(dot(_e475, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e441));
let _e481 = min(_e441, 0.5f);
let _e482 = (*c_2);
return ((_e482 * (1f - (0.2f * _e481))) + vec3((0.024f * _e481)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e438 = (*turn);
let _e439 = (_e438 * 6.2831855f);
let _e440 = cos(_e439);
let _e441 = (*c_3);
let _e443 = (*c_3);
let _e448 = (*c_3);
return (((_e441 * _e440) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e443) * sin(_e439))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e448)) * (1f - _e440)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e437 = (*c_4);
return dot(_e437, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_11706_: f32;
var phi_11707_: vec3<f32>;
var phi_11708_: f32;
let _e441 = (*c_5);
let _e445 = given.uTouch[0u];
(*c_5) = (min(_e441, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e445)));
let _e449 = (*c_5);
let _e452 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e449, vec3((1f + (select(1.1f, 0.7f, (_e452 < 0f)) * _e452)))), vec3<f32>(0f, 0f, 0f));
let _e460 = (*c_5);
param_2 = _e460;
let _e461 = worldLight_f((&param_2));
let _e464 = given.uTouch[3u];
phi_11706_ = _e461;
if (_e464 > 0f) {
let _e466 = (*c_5);
(*c_5) = max((_e466 + vec3((_e464 * (1f - (2f * min(_e461, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e474 = (*c_5);
param_3 = _e474;
let _e475 = worldLight_f((&param_3));
phi_11706_ = _e475;
}
let _e477 = phi_11706_;
let _e479 = given.uToned;
if (_e479 > 0f) {
let _e481 = clamp(_e477, 0f, 1f);
if (_e481 < 0.5f) {
let _e485 = given.uTones[0i];
let _e488 = given.uTones[1i];
phi_11707_ = mix(_e485, _e488, vec3(smoothstep(0f, 0.5f, _e481)));
} else {
let _e494 = given.uTones[1i];
let _e497 = given.uTones[2i];
phi_11707_ = mix(_e494, _e497, vec3(smoothstep(0.5f, 1f, _e481)));
}
let _e502 = phi_11707_;
let _e503 = (*c_5);
(*c_5) = mix(_e503, _e502, vec3(_e479));
}
let _e506 = (*c_5);
param_4 = _e506;
let _e507 = worldLight_f((&param_4));
let _e509 = (*c_5);
let _e512 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e507), _e509, vec3((1f + (select(1.2f, 1f, (_e512 < 0f)) * _e512)))), vec3<f32>(0f, 0f, 0f));
let _e522 = given.uMist[3u];
if (_e522 > 0f) {
let _e525 = (*p_1)[1u];
let _e527 = clamp((0.5f + _e525), 0f, 1f);
let _e529 = given.uMistFrom;
if (_e529 < 0f) {
phi_11708_ = mix(1f, (1f - _e527), -(_e529));
} else {
phi_11708_ = mix(1f, _e527, _e529);
}
let _e536 = phi_11708_;
let _e537 = (*c_5);
let _e539 = given.uMist;
(*c_5) = mix(_e537, _e539.xyz, vec3(clamp((_e522 * mix(1f, (1.4f * _e536), abs(_e529))), 0f, 1f)));
}
let _e548 = (*c_5);
let _e550 = given.uEdge;
let _e551 = (*p_1);
return (_e548 * (1f - (_e550 * smoothstep(0.3f, 1.05f, length((_e551 * vec2<f32>(0.8f, 1.1f)))))));
}
fn spToD_f(d: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e438 = (*d)[1u];
let _e439 = spWi;
let _e440 = (_e438 * _e439);
let _e442 = (*d)[0u];
let _e444 = spW[1u];
let _e447 = (*d)[2u];
return vec3<f32>(_e442, ((_e440 * _e444) - _e447), _e440);
}
fn spIn_f(g: ptr<function, vec2<f32>>, n: ptr<function, f32>, z: ptr<function, vec2<f32>>) -> f32 {
let _e439 = (*n);
let _e441 = (*g)[0u];
let _e444 = (*g)[1u];
let _e448 = (*n);
let _e450 = clamp(floor((0.5f * ((_e439 - _e441) + _e444))), 0f, (_e448 - 1f));
let _e451 = (*n);
let _e453 = (*g)[0u];
let _e456 = (*z)[0u];
let _e459 = (*g)[1u];
let _e462 = (*z)[1u];
return min((((_e451 - _e450) - _e453) * _e456), (((_e450 + 1f) - _e459) * _e462));
}
fn spTo_f(q_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e438 = (*q_1);
param_5 = _e438;
let _e439 = spToD_f((&param_5));
let _e440 = spG;
return (_e439 + vec3<f32>(0f, _e440, 0f));
}
fn spNear_f(q_2: ptr<function, vec3<f32>>) -> f32 {
let _e437 = spL;
let _e438 = (*q_2);
return (2.3f / length((_e437 - _e438)));
}
fn spLit_f(pos: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, alb: ptr<function, vec3<f32>>, ao: ptr<function, f32>, nl: ptr<function, f32>, sh: ptr<function, f32>, thin: ptr<function, f32>) -> vec3<f32> {
var param_6: vec3<f32>;
var phi_10140_: f32;
let _e444 = (*alb);
let _e445 = spGr;
let _e447 = spK;
let _e448 = (*nl);
if (_e448 > 0f) {
let _e450 = (*nl);
let _e451 = (*sh);
phi_10140_ = (_e450 * _e451);
} else {
let _e453 = (*nl);
let _e455 = (*thin);
phi_10140_ = (-(_e453) * _e455);
}
let _e458 = phi_10140_;
let _e460 = (*pos);
param_6 = _e460;
let _e461 = spNear_f((&param_6));
let _e463 = spA;
let _e464 = (*ao);
let _e467 = (*n_1)[1u];
return ((_e444 * _e445) * (((_e447 * _e458) * _e461) + ((_e463 * _e464) * (0.72f + (0.28f * _e467)))));
}
fn spShut_f(o: ptr<function, vec2<f32>>, L: ptr<function, vec2<f32>>, R: ptr<function, f32>, z_1: ptr<function, f32>) -> f32 {
var phi_10114_: f32;
var phi_10115_: f32;
let _e441 = spE[1u];
let _e444 = spE[0u];
let _e445 = vec2<f32>(-(_e441), _e444);
let _e446 = spO;
let _e447 = (*o);
(*o) = (_e447 - _e446);
let _e449 = (*L);
let _e450 = dot(_e449, _e445);
if (abs(_e450) > 0.001f) {
let _e453 = (*o);
phi_10114_ = (-(dot(_e453, _e445)) / _e450);
} else {
phi_10114_ = -1f;
}
let _e458 = phi_10114_;
let _e459 = (*o);
let _e460 = (*L);
let _e463 = spE;
let _e464 = dot((_e459 + (_e460 * _e458)), _e463);
let _e465 = spPen;
let _e467 = (_e465 * max(_e458, 0f));
if (_e458 < 0.005f) {
phi_10115_ = 1f;
} else {
let _e470 = spBow;
let _e475 = (*R);
let _e478 = (*z_1);
phi_10115_ = (1f - (clamp((2f * _e470), 0f, 1f) * smoothstep((-0.02f - _e467), (0.02f + _e467), min(min((_e464 + 0.02f), (_e475 - _e464)), _e478))));
}
let _e484 = phi_10115_;
return _e484;
}
fn spSt_f(T: ptr<function, vec4<f32>>, G: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, id: ptr<function, f32>, o_1: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, hit: ptr<function, vec2<f32>>) {
var g_1: vec2<f32>;
var e: vec2<f32>;
var m: vec2<f32>;
var phi_2299_: bool;
var phi_2306_: bool;
var phi_2315_: bool;
var phi_2326_: bool;
var phi_10120_: f32;
var phi_2370_: bool;
var phi_2376_: bool;
var phi_2382_: bool;
var phi_2394_: bool;
let _e446 = (*o_1);
let _e448 = (*G);
let _e449 = (_e446.yz * _e448);
g_1 = _e449;
let _e450 = (*d_1);
let _e452 = (*G);
let _e453 = (_e450.yz * _e452);
e = _e453;
let _e454 = (*n_2);
let _e457 = g_1[0u];
let _e460 = g_1[1u];
let _e463 = e[0u];
let _e465 = e[1u];
let _e467 = ((((_e454 + 1f) - _e457) - _e460) / (_e463 + _e465));
let _e468 = g_1[1u];
let _e469 = e[1u];
let _e473 = (*n_2);
let _e474 = clamp(floor((_e468 + (_e469 * _e467))), 0f, _e473);
let _e475 = (*n_2);
let _e477 = g_1[0u];
let _e479 = e[0u];
let _e480 = (((_e475 - _e474) - _e477) / _e479);
let _e481 = g_1[1u];
let _e483 = e[1u];
let _e484 = ((_e474 - _e481) / _e483);
let _e486 = max(_e467, min(_e480, _e484));
let _e488 = (*o_1)[0u];
let _e490 = (*d_1)[0u];
let _e492 = (_e488 + (_e490 * _e486));
let _e494 = (*hit)[0u];
let _e495 = (_e486 < _e494);
phi_2299_ = _e495;
if _e495 {
let _e497 = (*T)[0u];
phi_2299_ = (_e492 > _e497);
}
let _e500 = phi_2299_;
phi_2306_ = _e500;
if _e500 {
let _e502 = (*T)[1u];
phi_2306_ = (_e492 < _e502);
}
let _e505 = phi_2306_;
phi_2315_ = _e505;
if _e505 {
phi_2315_ = ((_e474 > 0.5f) || (_e480 < _e484));
}
let _e510 = phi_2315_;
phi_2326_ = _e510;
if _e510 {
let _e511 = (*n_2);
phi_2326_ = ((_e474 < (_e511 - 0.5f)) || (_e484 < _e480));
}
let _e517 = phi_2326_;
if _e517 {
let _e518 = (*id);
(*hit) = vec2<f32>(_e486, (_e518 + select(2f, 1f, (_e480 < _e484))));
}
let _e523 = (*d_1)[0u];
if (_e523 > 0f) {
let _e526 = (*T)[0u];
phi_10120_ = _e526;
} else {
let _e528 = (*T)[1u];
phi_10120_ = _e528;
}
let _e530 = phi_10120_;
let _e531 = (*o_1)[0u];
let _e533 = (*d_1)[0u];
let _e534 = ((_e530 - _e531) / _e533);
m = (_e449 + (_e453 * _e534));
let _e537 = (_e534 > 0f);
phi_2370_ = _e537;
if _e537 {
let _e538 = (*hit)[0u];
phi_2370_ = (_e534 < _e538);
}
let _e541 = phi_2370_;
phi_2376_ = _e541;
if _e541 {
let _e543 = m[0u];
phi_2376_ = (_e543 > 0f);
}
let _e546 = phi_2376_;
phi_2382_ = _e546;
if _e546 {
let _e548 = m[1u];
phi_2382_ = (_e548 > 0f);
}
let _e551 = phi_2382_;
phi_2394_ = _e551;
if _e551 {
let _e553 = m[0u];
let _e556 = m[1u];
let _e559 = (*n_2);
phi_2394_ = ((floor(_e553) + floor(_e556)) < _e559);
}
let _e562 = phi_2394_;
if _e562 {
let _e563 = (*id);
(*hit) = vec2<f32>(_e534, _e563);
}
return;
}
fn spTri_f(x: ptr<function, f32>) -> f32 {
let _e437 = (*x);
return (abs((fract(_e437) - 0.5f)) * 2f);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e437 = (*x_1);
let _e439 = (clamp(_e437, 0f, 1f) * 15f);
let _e441 = i32(floor(_e439));
let _e444 = given.uBands[_e441];
let _e449 = given.uBands[min((_e441 + 1i), 15i)];
return mix(_e444, _e449, fract(_e439));
}
fn spH_f(n_3: ptr<function, f32>) -> f32 {
let _e437 = (*n_3);
let _e439 = (*n_3);
let _e440 = (*n_3);
return fract(((_e437 * 0.618034f) + ((_e439 * _e440) * 0.0837f)));
}
fn spTop_f(x_2: ptr<function, f32>) -> f32 {
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var phi_10119_: f32;
let _e441 = (*x_2);
let _e444 = floor(((_e441 * 6.5f) + 0.5f));
param_7 = (_e444 + 60f);
let _e446 = spH_f((&param_7));
param_8 = ((_e444 + 7f) * 0.071428575f);
let _e451 = band_f((&param_8));
let _e456 = given.uOwn[0i];
if (_e456 > 0f) {
let _e458 = (*x_2);
param_9 = ((_e458 * 1.1f) + 0.35f);
let _e461 = spTri_f((&param_9));
let _e463 = (*x_2);
param_10 = (_e463 * 3.1f);
let _e465 = spTri_f((&param_10));
phi_10119_ = (_e456 * (((0.75f * _e461) + (0.35f * _e465)) - 0.35f));
} else {
phi_10119_ = 0f;
}
let _e471 = phi_10119_;
let _e475 = given.uOwn[6i];
return ((((0.96f + (0.12f * _e446)) + (0.18f * _e451)) + _e471) + (max(_e475, 0f) * 1.6f));
}
fn spSee_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec2<f32> {
var o_2: vec3<f32>;
var param_11: vec3<f32>;
var d_2: vec3<f32>;
var param_12: vec3<f32>;
var q_3: vec3<f32>;
var param_13: f32;
var param_14: vec4<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: vec2<f32>;
var param_21: vec4<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec3<f32>;
var param_26: vec3<f32>;
var param_27: vec2<f32>;
var param_28: vec4<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var param_34: vec2<f32>;
var param_35: vec4<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec2<f32>;
var param_42: vec4<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec2<f32>;
var phi_10121_: f32;
var phi_2461_: bool;
var phi_2467_: bool;
var phi_10137_: vec2<f32>;
var phi_2502_: bool;
var phi_2508_: bool;
var phi_2531_: bool;
var phi_2537_: bool;
var phi_10132_: vec2<f32>;
var phi_2563_: bool;
var phi_2570_: bool;
var phi_10129_: vec2<f32>;
var phi_10128_: vec2<f32>;
let _e479 = (*ro);
param_11 = _e479;
let _e480 = spTo_f((&param_11));
o_2 = _e480;
let _e481 = (*rd);
param_12 = _e481;
let _e482 = spToD_f((&param_12));
d_2 = _e482;
let _e484 = d_2[0u];
if (abs(_e484) < 0.0001f) {
phi_10121_ = 0.0001f;
} else {
let _e487 = d_2[0u];
phi_10121_ = _e487;
}
let _e489 = phi_10121_;
let _e490 = d_2;
let _e492 = min(_e490.yz, vec2<f32>(-0.001f, -0.001f));
d_2 = vec3<f32>(_e489, _e492.x, _e492.y);
let _e497 = (*ro)[1u];
let _e500 = (*rd)[1u];
let _e503 = spG;
let _e504 = spFD;
let _e507 = (*ro)[2u];
let _e510 = (*rd)[2u];
let _e511 = (((_e503 - _e504) - _e507) / _e510);
let _e512 = (*ro);
let _e513 = (*rd);
q_3 = (_e512 + (_e513 * _e511));
let _e517 = q_3[0u];
let _e519 = spXB;
let _e520 = (abs(_e517) < _e519);
phi_2461_ = _e520;
if _e520 {
let _e522 = q_3[1u];
phi_2461_ = (_e522 < 0f);
}
let _e525 = phi_2461_;
phi_2467_ = _e525;
if _e525 {
let _e527 = q_3[1u];
phi_2467_ = (_e527 > -0.15f);
}
let _e530 = phi_2467_;
phi_10137_ = vec2<f32>(((-0.15f - _e497) / _e500), 0f);
if _e530 {
phi_10137_ = vec2<f32>(_e511, 1f);
}
let _e533 = phi_10137_;
let _e535 = o_2[1u];
let _e538 = d_2[1u];
let _e539 = (-(_e535) / _e538);
let _e540 = d_2;
q_3 = (_e480 + (_e540 * _e539));
let _e543 = q_3[0u];
param_13 = _e543;
let _e544 = spTop_f((&param_13));
let _e545 = q_3[0u];
let _e547 = spXB;
let _e548 = (abs(_e545) < _e547);
phi_2502_ = _e548;
if _e548 {
let _e550 = q_3[2u];
phi_2502_ = (_e550 < _e544);
}
let _e553 = phi_2502_;
phi_2508_ = _e553;
if _e553 {
let _e555 = q_3[2u];
phi_2508_ = (_e555 > 0f);
}
let _e558 = phi_2508_;
let _e559 = o_2[1u];
let _e561 = d_2[1u];
let _e562 = ((-0.03f - _e559) / _e561);
let _e563 = d_2;
q_3 = (_e480 + (_e563 * _e562));
let _e566 = q_3[0u];
let _e568 = spXB;
let _e569 = (abs(_e566) < _e568);
phi_2531_ = _e569;
if _e569 {
let _e571 = q_3[2u];
phi_2531_ = (_e571 < _e544);
}
let _e574 = phi_2531_;
phi_2537_ = _e574;
if _e574 {
let _e576 = q_3[2u];
phi_2537_ = (_e576 > 0f);
}
let _e579 = phi_2537_;
phi_10132_ = _e533;
if _e579 {
phi_10132_ = vec2<f32>(_e562, 5f);
}
let _e582 = phi_10132_;
let _e584 = o_2[2u];
let _e587 = d_2[2u];
let _e588 = (-(_e584) / _e587);
let _e589 = d_2;
q_3 = (_e480 + (_e589 * _e588));
let _e592 = q_3[0u];
let _e594 = spXB;
let _e595 = (abs(_e592) < _e594);
phi_2563_ = _e595;
if _e595 {
let _e597 = q_3[1u];
phi_2563_ = (_e597 > 0f);
}
let _e600 = phi_2563_;
phi_2570_ = _e600;
if _e600 {
let _e602 = q_3[1u];
let _e603 = spFD;
phi_2570_ = (_e602 < _e603);
}
let _e606 = phi_2570_;
phi_10129_ = _e582;
if _e606 {
phi_10129_ = vec2<f32>(_e588, 2f);
}
let _e609 = phi_10129_;
phi_10128_ = _e609;
if _e558 {
phi_10128_ = vec2<f32>(_e539, 3f);
}
let _e612 = phi_10128_;
let _e614 = spTw[0i];
param_14 = _e614;
let _e616 = spTz[0i];
param_15 = _e616.zw;
let _e620 = spTs[0i][0u];
param_16 = _e620;
param_17 = 10f;
param_18 = _e480;
let _e621 = d_2;
param_19 = _e621;
param_20 = _e612;
spSt_f((&param_14), (&param_15), (&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
let _e622 = param_20;
let _e624 = spTw[1i];
param_21 = _e624;
let _e626 = spTz[1i];
param_22 = _e626.zw;
let _e630 = spTs[1i][0u];
param_23 = _e630;
param_24 = 13f;
param_25 = _e480;
let _e631 = d_2;
param_26 = _e631;
param_27 = _e622;
spSt_f((&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27));
let _e632 = param_27;
let _e634 = spTw[2i];
param_28 = _e634;
let _e636 = spTz[2i];
param_29 = _e636.zw;
let _e640 = spTs[2i][0u];
param_30 = _e640;
param_31 = 16f;
param_32 = _e480;
let _e641 = d_2;
param_33 = _e641;
param_34 = _e632;
spSt_f((&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34));
let _e642 = param_34;
let _e644 = spTw[3i];
param_35 = _e644;
let _e646 = spTz[3i];
param_36 = _e646.zw;
let _e650 = spTs[3i][0u];
param_37 = _e650;
param_38 = 19f;
param_39 = _e480;
let _e651 = d_2;
param_40 = _e651;
param_41 = _e642;
spSt_f((&param_35), (&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41));
let _e652 = param_41;
let _e654 = spTw[4i];
param_42 = _e654;
let _e656 = spTz[4i];
param_43 = _e656.zw;
let _e660 = spTs[4i][0u];
param_44 = _e660;
param_45 = 22f;
param_46 = _e480;
let _e661 = d_2;
param_47 = _e661;
param_48 = _e652;
spSt_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
let _e662 = param_48;
return _e662;
}
fn spFr_f(q_4: ptr<function, vec3<f32>>, top: ptr<function, f32>) -> vec3<f32> {
var phi_10118_: vec3<f32>;
let _e438 = spPa;
let _e440 = (*q_4)[1u];
let _e441 = (*top);
let _e446 = spPx;
let _e455 = given.uOwn[2i];
if (_e455 < 0f) {
let _e457 = spPa;
phi_10118_ = mix(vec3<f32>(0.4f, 0.42f, 0.44f), (_e457 * 1.6f), vec3(-(_e455)));
} else {
phi_10118_ = vec3<f32>(0.4f, 0.42f, 0.44f);
}
let _e463 = phi_10118_;
let _e464 = (*q_4)[1u];
let _e469 = spK;
let _e471 = spA;
let _e473 = (*q_4)[1u];
return (mix((_e438 * (0.9f + ((0.1f * sin(((_e440 - _e441) * 190f))) * clamp((1.5f - (300f * _e446)), 0f, 1f)))), _e463, vec3(smoothstep(-0.034f, -0.03f, (-0.15f - _e464)))) * ((_e469 * 0.42f) + ((_e471 * 0.75f) * clamp((0.5f + ((_e473 - -0.15f) * 5f)), 0f, 1f))));
}
fn spLc_f(q_5: ptr<function, vec2<f32>>, l: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e439 = (*l);
let _e440 = (*l);
let _e442 = (*w);
let _e443 = (*w);
let _e446 = (*w);
let _e448 = (((_e439 * _e440) + (_e442 * _e443)) / (2f * _e446));
let _e450 = (*q_5)[0u];
let _e452 = (*q_5)[1u];
let _e455 = (*w);
return (_e448 - length(vec2<f32>(_e450, ((abs(_e452) + _e448) - _e455))));
}
fn spCut6_f(q_6: ptr<function, vec2<f32>>) -> f32 {
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
let _e444 = (*q_6)[0u];
let _e445 = (_e444 * 4.5f);
let _e446 = floor(_e445);
param_49 = (_e446 + 9f);
let _e451 = spH_f((&param_49));
param_50 = ((_e446 + 5.5f) * 0.1f);
let _e456 = band_f((&param_50));
let _e460 = (*q_6)[1u];
let _e461 = (0.5f * ((0.48f + (0.14f * _e451)) + (0.36f * _e456)));
param_51 = vec2<f32>((_e460 - _e461), (((_e445 - _e446) - 0.5f) * 0.22222222f));
param_52 = _e461;
param_53 = (0.045f + (0.025f * _e451));
let _e466 = spLc_f((&param_51), (&param_52), (&param_53));
let _e467 = (_e445 + 0.5f);
let _e468 = floor(_e467);
let _e471 = (((_e467 - _e468) - 0.5f) * 0.22222222f);
param_54 = (_e468 + 40f);
let _e473 = spH_f((&param_54));
let _e477 = given.uMid;
let _e479 = ((0.36f + (0.12f * _e473)) + (0.24f * _e477));
let _e482 = (*q_6)[1u];
let _e491 = (*q_6)[1u];
let _e495 = (*q_6)[1u];
return max(max(max(_e466, ((0.055f + (0.025f * _e473)) - length(vec2<f32>(_e471, ((_e482 - _e479) * 0.8f))))), min((0.012f - abs(_e471)), (_e479 - _e491))), (0.17f - _e495));
}
fn spCut5_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var m_1: vec2<f32>;
var phi_10109_: f32;
let _e438 = (*q_7);
let _e439 = spSun;
let _e441 = (_e438 - (_e439 * 0.66f));
m_1 = _e441;
let _e442 = length(_e441);
if (_e442 > 0.001f) {
let _e445 = m_1[0u];
let _e447 = m_1[1u];
let _e448 = atan2(_e445, _e447);
phi_10109_ = (_e448 * 2.8647888f);
} else {
phi_10109_ = 0f;
}
let _e452 = phi_10109_;
let _e455 = abs((fract(_e452) - 0.5f));
let _e472 = m_1[0u];
let _e477 = (*q_7);
let _e479 = spSun[1u];
let _e481 = spSun[0u];
let _e487 = (*q_7);
return max(min(max((0.135f - _e442), min(min(((0.25f - _e442) - ((0.64f * _e455) * _e455)), (((0.36f - _e455) * _e442) * 0.33f)), (_e442 - 0.12f))), max((abs((_e442 - 0.105f)) - 0.004f), (0.02f - abs(_e472)))), min((0.012f - abs(dot(_e477, vec2<f32>(_e479, -(_e481))))), (0.52f - length(_e487))));
}
fn spArch_f(q_8: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, cy: ptr<function, f32>, th: ptr<function, f32>, hole: ptr<function, f32>) -> f32 {
let _e442 = (*q_8)[0u];
let _e444 = (*q_8)[1u];
let _e445 = (*cy);
let _e449 = length(vec2<f32>(_e442, max((_e444 - _e445), 0f)));
let _e450 = (*hole);
let _e451 = (*r_1);
(*hole) = min(_e450, (_e449 - _e451));
let _e454 = (*r_1);
let _e455 = (*th);
return ((_e454 + _e455) - _e449);
}
fn spCut4_f(q_9: ptr<function, vec2<f32>>) -> f32 {
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
let _e452 = (*q_9);
param_55 = (_e452 - vec2<f32>(-0.53f, 0f));
param_56 = 0.2f;
param_57 = 0.28f;
param_58 = 0.08f;
param_59 = 1f;
let _e454 = spArch_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59));
let _e455 = param_59;
let _e456 = (*q_9);
param_60 = (_e456 - vec2<f32>(0.05f, 0f));
param_61 = 0.27f;
param_62 = 0.37f;
param_63 = 0.085f;
param_64 = _e455;
let _e458 = spArch_f((&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
let _e459 = param_64;
let _e461 = (*q_9);
param_65 = (_e461 - vec2<f32>(0.61f, 0f));
param_66 = 0.19f;
param_67 = 0.22f;
param_68 = 0.075f;
param_69 = _e459;
let _e463 = spArch_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e464 = param_69;
let _e468 = (*q_9)[1u];
return min(max(min(max(max(_e454, _e458), _e463), _e464), (0.05f - _e468)), (abs((_e464 - 0.036f)) - 0.005f));
}
fn spJoin_f(a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e438 = (*a);
let _e439 = (*b);
let _e443 = max((0.02f - abs((_e438 - _e439))), 0f);
let _e444 = (*a);
let _e445 = (*b);
return (max(_e444, _e445) + ((_e443 * _e443) * 12.5f));
}
fn spCut3_f(q_10: ptr<function, vec2<f32>>) -> f32 {
var param_70: f32;
var m_2: vec2<f32>;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
let _e448 = (*q_10)[0u];
let _e450 = floor((_e448 * 2.3809524f));
param_70 = (_e450 + 2.3f);
let _e452 = spH_f((&param_70));
let _e453 = (0.22f * _e452);
let _e454 = (0.32f + _e453);
let _e455 = (*q_10)[0u];
let _e460 = (*q_10)[1u];
let _e469 = (((_e455 - ((_e450 + 0.5f) * 0.42f)) - (0.04f * sin(((_e460 * 5f) + (_e452 * 6f))))) - (0.06f * (_e452 - 0.5f)));
let _e470 = (*q_10)[1u];
let _e474 = abs(_e469);
let _e476 = (*q_10)[1u];
let _e479 = (*q_10)[1u];
let _e487 = clamp(floor(((_e479 - 0.04f) * 10f)), 0f, (floor(((_e453 + 0.28f) * 10f)) - 1f));
let _e490 = (1.15f - ((0.06f * _e487) / _e454));
let _e491 = (*q_10)[1u];
m_2 = (mat2x2<f32>(vec2<f32>(0.732f, -0.682f), vec2<f32>(0.682f, 0.732f)) * vec2<f32>(_e474, ((_e491 - 0.06f) - (_e487 * 0.1f))));
let _e499 = m_2[0u];
m_2[0u] = (_e499 - (0.085f * _e490));
let _e503 = m_2;
param_71 = _e503;
param_72 = (0.088f * _e490);
param_73 = (0.032f * _e490);
let _e504 = spLc_f((&param_71), (&param_72), (&param_73));
let _e506 = (*q_10)[1u];
param_74 = vec2<f32>(((_e506 - _e454) - 0.03f), _e469);
param_75 = 0.075f;
param_76 = 0.03f;
let _e510 = spLc_f((&param_74), (&param_75), (&param_76));
let _e512 = (*q_10)[1u];
param_77 = max(max(min(((0.013f * (1.3f - (_e470 / _e454))) - _e474), (_e454 - _e476)), _e504), _e510);
param_78 = (0.05f - _e512);
let _e514 = spJoin_f((&param_77), (&param_78));
return _e514;
}
fn spWave_f(q_11: ptr<function, vec2<f32>>, id_1: ptr<function, f32>) -> f32 {
var c_6: vec2<f32>;
let _e439 = (*id_1);
let _e442 = (*id_1);
let _e445 = given.uTime;
let _e451 = vec2<f32>(((_e439 + 0.5f) * 0.27f), (0.13f + (0.035f * sin(((_e442 * 1.9f) + (_e445 * 0.25f))))));
c_6 = _e451;
let _e452 = (*q_11);
let _e454 = length((_e452 - _e451));
let _e463 = c_6[1u];
let _e466 = (*q_11)[1u];
return min((0.165f - _e454), max((min(abs((_e454 - 0.125f)), abs((_e454 - 0.078f))) - 0.0075f), ((_e463 - 0.015f) - _e466)));
}
fn spCut2_f(q_12: ptr<function, vec2<f32>>) -> f32 {
var param_79: vec2<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
let _e442 = (*q_12)[0u];
let _e443 = (_e442 * 3.7037036f);
let _e444 = floor(_e443);
let _e445 = (*q_12);
param_79 = _e445;
param_80 = _e444;
let _e446 = spWave_f((&param_79), (&param_80));
let _e451 = (*q_12);
param_81 = _e451;
param_82 = (_e444 + select(1f, -1f, ((_e443 - _e444) < 0.5f)));
let _e452 = spWave_f((&param_81), (&param_82));
let _e455 = (*q_12)[1u];
return max(max(_e446, _e452), (0.06f - _e455));
}
fn spBl_f(q_13: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>, lo: ptr<function, f32>, hi: ptr<function, f32>, w_1: ptr<function, f32>, lean: ptr<function, f32>) -> f32 {
var param_83: f32;
let _e445 = (*q_13)[0u];
let _e446 = (*cell);
let _e448 = floor((_e445 / _e446));
let _e449 = (*seed);
param_83 = (_e448 + _e449);
let _e451 = spH_f((&param_83));
let _e453 = (*q_13)[1u];
let _e455 = (*lo);
let _e456 = (*hi);
let _e458 = (max(_e453, 0f) / mix(_e455, _e456, _e451));
let _e459 = (_e458 * _e458);
let _e460 = (*w_1);
let _e463 = (*q_13)[0u];
let _e465 = (*cell);
let _e471 = (*lean);
return ((_e460 * (1f - _e459)) - abs(((_e463 - ((_e448 + 0.5f) * _e465)) - (((fract((_e451 * 7.7f)) - 0.5f) * _e471) * _e459))));
}
fn spCut1_f(q_14: ptr<function, vec2<f32>>) -> f32 {
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
let _e448 = (*q_14)[0u];
let _e455 = (*q_14)[1u];
(*q_14)[1u] = (_e455 / (0.5f + (0.5f * smoothstep(0.1f, 0.85f, abs((_e448 + 0.12f))))));
let _e457 = (*q_14);
param_84 = _e457;
param_85 = 0.095f;
param_86 = 5f;
param_87 = 0.24f;
param_88 = 0.58f;
param_89 = 0.015f;
param_90 = 0.1f;
let _e458 = spBl_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
let _e459 = (*q_14)[0u];
let _e461 = floor((_e459 * 5.263158f));
param_91 = (_e461 + 40f);
let _e463 = spH_f((&param_91));
let _e464 = (*q_14)[0u];
let _e470 = ((_e464 - ((_e461 + 0.5f) * 0.19f)) - (0.04f * (_e463 - 0.5f)));
let _e472 = (0.34f + (0.17f * _e463));
let _e475 = (*q_14)[1u];
let _e479 = (*q_14)[1u];
let _e489 = (*q_14)[1u];
param_92 = max(max(_e458, min((0.005f - abs(_e470)), (_e472 - _e475))), (0.016f - length(vec2<f32>(_e470, max((abs(((_e479 - _e472) + 0.02f)) - 0.045f), 0f)))));
param_93 = (0.045f - _e489);
let _e491 = spJoin_f((&param_92), (&param_93));
return _e491;
}
fn spElse_f(i: ptr<function, f32>, q_15: ptr<function, vec2<f32>>, was: ptr<function, f32>) -> f32 {
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var w_2: vec2<f32>;
var phi_1442_: bool;
var phi_1450_: bool;
var phi_10112_: f32;
let _e447 = given.uOwn[0i];
let _e449 = (*i);
if ((_e447 > 0f) && (_e449 != 5f)) {
let _e453 = (*q_15)[0u];
let _e454 = spFin;
let _e457 = (*i);
let _e459 = (((_e453 * _e454) * 0.9f) + (_e457 * 2.37f));
param_94 = _e459;
let _e460 = spTri_f((&param_94));
param_95 = ((_e459 * 1.63f) + 0.3f);
let _e464 = spTri_f((&param_95));
param_96 = (_e459 * 3.7f);
let _e468 = spTri_f((&param_96));
param_97 = ((_e459 * 9.1f) + 0.2f);
let _e473 = spTri_f((&param_97));
let _e476 = (*was);
let _e477 = (*i);
let _e480 = (*i);
let _e484 = given.uMid;
let _e486 = (*i);
let _e493 = (*q_15)[1u];
(*was) = mix(_e476, ((((0.05f + (0.066f * _e477)) + (((0.3f + (0.03f * _e480)) + ((0.1f * _e484) * step(5.5f, _e486))) * ((((0.46f * _e460) + (0.3f * _e464)) + (0.15f * _e468)) + (0.06f * _e473)))) - _e493) * 0.55f), _e447);
}
let _e498 = (*i);
if ((_e447 < 0f) && (_e498 != 5f)) {
let _e501 = spFin;
let _e502 = (0.17f / _e501);
let _e504 = (*q_15)[0u];
let _e506 = (*i);
let _e508 = ((_e504 / _e502) + (_e506 * 0.37f));
let _e509 = floor(_e508);
let _e510 = (*i);
param_98 = (_e509 + (_e510 * 7.3f));
let _e513 = spH_f((&param_98));
let _e516 = (((_e508 - _e509) - 0.5f) * _e502);
let _e517 = (*i);
let _e520 = (*i);
let _e524 = ((0.09f + (0.052f * _e517)) + ((0.16f + (0.02f * _e520)) * _e513));
let _e526 = fract((_e513 * 13.7f));
let _e527 = (_e526 > 0.75f);
let _e529 = (_e502 * select(0.5f, 0.34f, _e527));
let _e533 = abs(_e516);
let _e534 = (_e529 - _e533);
let _e538 = (*q_15)[1u];
let _e544 = (*q_15)[1u];
let _e546 = max(min(((((_e524 + select(0f, 0.16f, _e527)) + ((0.5f + _e526) * _e534)) - _e538) * 0.7f), (_e534 + select(0.004f, 0f, _e527))), (0.07f - _e544));
let _e555 = (*q_15)[1u];
w_2 = vec2<f32>(((abs((fract(((_e516 / (0.057800002f / _e501)) + 0.5f)) - 0.5f)) * _e502) * 0.34f), (abs((fract((_e555 * 13.333333f)) - 0.5f)) * 0.075f));
let _e563 = w_2[0u];
let _e568 = w_2[1u];
let _e571 = (*q_15)[1u];
let _e572 = (_e571 > 0.075f);
phi_1442_ = _e572;
if _e572 {
let _e573 = (*q_15)[1u];
phi_1442_ = (_e573 < (floor((_e524 * 13.333333f)) * 0.075f));
}
let _e579 = phi_1442_;
phi_1450_ = _e579;
if _e579 {
phi_1450_ = (_e533 < (_e529 * 0.8f));
}
let _e583 = phi_1450_;
phi_10112_ = _e546;
if _e583 {
phi_10112_ = min(_e546, max((_e563 - (0.0115600005f / _e501)), (_e568 - 0.02f)));
}
let _e586 = phi_10112_;
let _e587 = (*was);
(*was) = mix(_e587, _e586, -(_e447));
}
let _e590 = (*was);
return _e590;
}
fn spCut0_f(q_16: ptr<function, vec2<f32>>) -> f32 {
var param_99: vec2<f32>;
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
let _e453 = (*q_16);
param_99 = _e453;
param_100 = 0.085f;
param_101 = 3f;
param_102 = 0.1f;
param_103 = 0.26f;
param_104 = 0.022f;
param_105 = 0.06f;
let _e454 = spBl_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
let _e455 = (*q_16);
param_106 = (_e455 + vec2<f32>(0.031f, 0f));
param_107 = 0.097f;
param_108 = 11f;
param_109 = 0.07f;
param_110 = 0.2f;
param_111 = 0.024f;
param_112 = 0.08f;
let _e457 = spBl_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
let _e460 = (*q_16)[1u];
param_113 = max(_e454, _e457);
param_114 = (0.03f - _e460);
let _e462 = spJoin_f((&param_113), (&param_114));
return _e462;
}
fn spOn_f(s: ptr<function, f32>, c_7: ptr<function, f32>, z_2: ptr<function, f32>, q_17: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e441 = (*q_17)[0u];
let _e443 = (*q_17)[1u];
let _e444 = (*s);
let _e447 = (*q_17)[2u];
let _e448 = (*z_2);
let _e450 = (*q_17)[0u];
let _e454 = (*c_7);
return vec2<f32>(_e441, ((_e443 * _e444) + (((_e447 - _e448) - (abs(_e450) * 0.3f)) * _e454)));
}
fn spHit_f(s_1: ptr<function, f32>, c_8: ptr<function, f32>, z_3: ptr<function, f32>, ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> f32 {
let _e441 = (*s_1);
let _e442 = (0.3f * _e441);
let _e444 = (*ro_1)[2u];
let _e445 = (*z_3);
let _e447 = (*s_1);
let _e450 = (*ro_1)[1u];
let _e451 = (*c_8);
let _e453 = (((_e444 - _e445) * _e447) - (_e450 * _e451));
let _e455 = (*rd_1)[2u];
let _e456 = (*s_1);
let _e459 = (*rd_1)[1u];
let _e460 = (*c_8);
let _e462 = ((_e455 * _e456) - (_e459 * _e460));
let _e464 = (*ro_1)[0u];
let _e468 = (*rd_1)[0u];
let _e474 = (*ro_1)[0u];
let _e477 = (*rd_1)[0u];
return max((((_e442 * _e464) - _e453) / max((_e462 - (_e442 * _e468)), 0.0001f)), ((((_e441 * -0.3f) * _e474) - _e453) / max((_e462 + (_e442 * _e477)), 0.0001f)));
}
fn spT_f(c_9: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e438 = spPa;
let _e439 = (*c_9);
let _e442 = (*c_9)[0u];
let _e444 = (*c_9)[1u];
let _e447 = (*c_9)[2u];
let _e452 = (*k);
return mix(_e438, ((_e439 * 0.93f) / vec3(max(max(_e442, _e444), max(_e447, 0.05f)))), vec3(_e452));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_422_: bool;
var phi_429_: bool;
var phi_436_: bool;
let _e438 = (*uv)[0u];
let _e439 = (_e438 < 0f);
phi_422_ = _e439;
if !(_e439) {
let _e441 = (*uv)[0u];
phi_422_ = (_e441 > 1f);
}
let _e444 = phi_422_;
phi_429_ = _e444;
if !(_e444) {
let _e447 = (*uv)[1u];
phi_429_ = (_e447 < 0f);
}
let _e450 = phi_429_;
phi_436_ = _e450;
if !(_e450) {
let _e453 = (*uv)[1u];
phi_436_ = (_e453 > 1f);
}
let _e456 = phi_436_;
if _e456 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e457 = (*uv);
let _e458 = textureSample(uMapT, uMapS, _e457);
return _e458;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
let _e442 = (*p_2);
let _e443 = floor(_e442);
let _e444 = (*p_2);
let _e445 = fract(_e444);
f = ((_e445 * _e445) * (vec2<f32>(3f, 3f) - (_e445 * 2f)));
param_115 = _e443;
let _e450 = hash21_f((&param_115));
param_116 = (_e443 + vec2<f32>(1f, 0f));
let _e452 = hash21_f((&param_116));
let _e454 = f[0u];
param_117 = (_e443 + vec2<f32>(0f, 1f));
let _e457 = hash21_f((&param_117));
param_118 = (_e443 + vec2<f32>(1f, 1f));
let _e459 = hash21_f((&param_118));
let _e460 = f[0u];
let _e463 = f[1u];
return mix(mix(_e450, _e452, _e454), mix(_e457, _e459, _e460), _e463);
}
fn spPg_f(x_3: ptr<function, f32>) -> f32 {
let _e439 = given.uOwn[6i];
if (_e439 > 0f) {
let _e443 = (*x_3);
(*x_3) = (_e443 * (1f - (0.8f * _e439)));
}
let _e445 = (*x_3);
let _e448 = (1f + (9f * abs(_e445)));
let _e451 = (*x_3);
let _e453 = (*x_3);
return ((-0.075f / (_e448 * _e448)) - ((0.035f * _e451) * _e453));
}
fn spPic_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, fr: ptr<function, vec3<f32>>, fu: ptr<function, vec3<f32>>, leaf: ptr<function, vec4<f32>>, ln: ptr<function, vec3<f32>>, under: ptr<function, vec3<f32>>, card: ptr<function, bool>) -> vec3<f32> {
var param_119: f32;
var param_120: f32;
var P: vec3<f32>;
var param_121: vec2<f32>;
var l1_: vec4<f32>;
var l2_: vec4<f32>;
var m_3: vec4<f32>;
var param_122: vec2<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var q_18: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: f32;
var me: vec4<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var q_19: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: f32;
var me_1: vec4<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var q_20: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: vec2<f32>;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: f32;
var me_2: vec4<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var q_21: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: vec2<f32>;
var param_184: f32;
var me_3: vec4<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var q_22: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: vec3<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var me_4: vec4<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var q_23: vec2<f32>;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: vec2<f32>;
var param_214: f32;
var me_5: vec4<f32>;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var q_24: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: vec2<f32>;
var param_229: f32;
var me_6: vec4<f32>;
var F: vec3<f32>;
var param_230: f32;
var param_231: vec3<f32>;
var param_232: f32;
var ids: vec2<f32>;
var ts: vec2<f32>;
var h_1: vec2<f32>;
var param_233: vec3<f32>;
var param_234: vec3<f32>;
var pos_1: vec3<f32>;
var ink: vec4<f32>;
var q_25: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec3<f32>;
var param_239: f32;
var param_240: f32;
var L_1: vec3<f32>;
var q_26: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: vec3<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var q_27: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec3<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: vec3<f32>;
var param_268: vec3<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: f32;
var param_277: vec2<f32>;
var param_278: f32;
var q_28: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: vec3<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec3<f32>;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: f32;
var q_29: vec2<f32>;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: vec3<f32>;
var param_306: vec3<f32>;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: vec3<f32>;
var param_311: vec2<f32>;
var param_312: vec2<f32>;
var param_313: vec2<f32>;
var param_314: f32;
var param_315: vec2<f32>;
var param_316: f32;
var q_30: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: vec3<f32>;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: vec3<f32>;
var param_325: vec3<f32>;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: vec3<f32>;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: f32;
var q_31: vec2<f32>;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: vec3<f32>;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: vec3<f32>;
var param_344: vec3<f32>;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: vec3<f32>;
var param_349: vec2<f32>;
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: vec2<f32>;
var param_354: f32;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: f32;
var param_359: vec3<f32>;
var param_360: vec3<f32>;
var param_361: vec3<f32>;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var pos_2: vec3<f32>;
var q_32: vec3<f32>;
var param_366: vec3<f32>;
var T_1: vec4<f32>;
var I: vec4<f32>;
var S: vec2<f32>;
var size: vec2<f32>;
var k_1: vec2<f32>;
var param_367: vec2<f32>;
var param_368: f32;
var param_369: vec2<f32>;
var w_3: vec2<f32>;
var u: vec2<f32>;
var L_2: vec3<f32>;
var o_3: vec3<f32>;
var param_370: vec3<f32>;
var d_3: vec3<f32>;
var param_371: vec3<f32>;
var U_1: vec4<f32>;
var c_10: vec3<f32>;
var param_372: vec2<f32>;
var param_373: f32;
var param_374: vec2<f32>;
var U_2: vec4<f32>;
var c_11: vec3<f32>;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: vec2<f32>;
var U_3: vec4<f32>;
var c_12: vec3<f32>;
var param_378: vec2<f32>;
var param_379: f32;
var param_380: vec2<f32>;
var U_4: vec4<f32>;
var c_13: vec3<f32>;
var param_381: vec2<f32>;
var param_382: f32;
var param_383: vec2<f32>;
var U_5: vec4<f32>;
var c_14: vec3<f32>;
var param_384: vec2<f32>;
var param_385: f32;
var param_386: vec2<f32>;
var param_387: vec2<f32>;
var param_388: vec2<f32>;
var param_389: f32;
var param_390: f32;
var param_391: vec3<f32>;
var param_392: vec3<f32>;
var param_393: vec3<f32>;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: vec2<f32>;
var phi_10142_: f32;
var phi_2827_: bool;
var phi_10145_: f32;
var phi_10143_: f32;
var phi_10150_: f32;
var phi_2963_: bool;
var phi_10146_: f32;
var phi_10147_: f32;
var phi_3048_: bool;
var phi_3055_: bool;
var phi_10203_: vec3<f32>;
var phi_3174_: bool;
var phi_10178_: f32;
var phi_10179_: f32;
var phi_3257_: bool;
var phi_3263_: bool;
var phi_10232_: vec3<f32>;
var phi_3378_: bool;
var phi_10207_: f32;
var phi_10208_: f32;
var phi_3461_: bool;
var phi_3467_: bool;
var phi_10261_: vec3<f32>;
var phi_3582_: bool;
var phi_10236_: f32;
var phi_10237_: f32;
var phi_3665_: bool;
var phi_3671_: bool;
var phi_10290_: vec3<f32>;
var phi_3786_: bool;
var phi_10265_: f32;
var phi_10266_: f32;
var phi_3869_: bool;
var phi_3875_: bool;
var phi_10319_: vec3<f32>;
var phi_3990_: bool;
var phi_10294_: f32;
var phi_10295_: f32;
var phi_4074_: bool;
var phi_4080_: bool;
var phi_10348_: vec3<f32>;
var phi_4195_: bool;
var phi_10323_: f32;
var phi_10324_: f32;
var phi_4278_: bool;
var phi_4284_: bool;
var phi_10380_: vec3<f32>;
var phi_10738_: f32;
var phi_10379_: vec3<f32>;
var phi_10352_: f32;
var phi_10353_: f32;
var phi_10354_: i32;
var phi_4439_: bool;
var phi_4472_: bool;
var phi_10359_: vec3<f32>;
var phi_10356_: f32;
var phi_10355_: i32;
var phi_4536_: bool;
var phi_4631_: bool;
var phi_10743_: f32;
var phi_10744_: f32;
var phi_10751_: f32;
var phi_10749_: f32;
var phi_10995_: vec3<f32>;
var phi_10752_: f32;
var phi_10753_: f32;
var phi_10742_: vec3<f32>;
var phi_11219_: f32;
var phi_11053_: f32;
var phi_10996_: vec3<f32>;
var phi_10943_: vec3<f32>;
var phi_10755_: vec3<f32>;
var phi_11210_: f32;
var phi_11044_: f32;
var phi_10992_: vec3<f32>;
var phi_10934_: vec3<f32>;
var phi_10754_: vec3<f32>;
var phi_11103_: vec3<f32>;
var phi_4970_: bool;
var phi_10768_: f32;
var phi_10763_: bool;
var phi_10757_: f32;
var phi_5016_: bool;
var phi_10759_: f32;
var phi_10760_: f32;
var phi_5069_: bool;
var phi_10808_: f32;
var phi_5183_: bool;
var phi_10800_: f32;
var phi_10795_: bool;
var phi_10789_: f32;
var phi_5229_: bool;
var phi_10791_: f32;
var phi_10792_: f32;
var phi_5280_: bool;
var phi_10829_: f32;
var phi_5394_: bool;
var phi_10821_: f32;
var phi_10816_: bool;
var phi_10810_: f32;
var phi_5440_: bool;
var phi_10812_: f32;
var phi_10813_: f32;
var phi_5491_: bool;
var phi_10850_: f32;
var phi_5605_: bool;
var phi_10842_: f32;
var phi_10837_: bool;
var phi_10831_: f32;
var phi_5651_: bool;
var phi_10833_: f32;
var phi_10834_: f32;
var phi_5702_: bool;
var phi_10871_: f32;
var phi_5816_: bool;
var phi_10863_: f32;
var phi_10858_: bool;
var phi_10852_: f32;
var phi_5862_: bool;
var phi_10854_: f32;
var phi_10855_: f32;
var phi_5913_: bool;
var phi_10892_: f32;
var phi_6027_: bool;
var phi_10884_: f32;
var phi_10879_: bool;
var phi_10873_: f32;
var phi_6073_: bool;
var phi_10875_: f32;
var phi_10876_: f32;
var phi_6124_: bool;
var phi_10894_: f32;
var phi_10895_: f32;
var phi_10950_: f32;
var phi_11064_: f32;
var phi_11228_: vec3<f32>;
var phi_11360_: vec3<f32>;
var phi_10357_: vec3<f32>;
var phi_10368_: f32;
var phi_10366_: f32;
var phi_10364_: vec3<f32>;
var phi_10361_: f32;
var phi_10360_: i32;
var phi_6284_: bool;
var phi_10369_: f32;
var phi_10401_: vec3<f32>;
var phi_10573_: f32;
var phi_10571_: f32;
var phi_10479_: vec3<f32>;
var phi_10400_: vec3<f32>;
var phi_10390_: f32;
var phi_10570_: f32;
var phi_10478_: vec3<f32>;
var phi_10408_: vec3<f32>;
var phi_10399_: vec3<f32>;
var phi_10389_: f32;
var phi_10568_: f32;
var phi_10477_: vec3<f32>;
var phi_10407_: vec3<f32>;
var phi_10398_: vec3<f32>;
var phi_10388_: f32;
var phi_10567_: f32;
var phi_10476_: vec3<f32>;
var phi_10405_: vec3<f32>;
var phi_10397_: vec3<f32>;
var phi_10387_: f32;
var phi_10566_: f32;
var phi_10474_: vec3<f32>;
var phi_10404_: vec3<f32>;
var phi_10395_: vec3<f32>;
var phi_10385_: f32;
var phi_10393_: f32;
var phi_10602_: vec3<f32>;
var phi_10424_: vec3<f32>;
var phi_10428_: vec3<f32>;
var phi_10430_: f32;
var phi_10455_: vec3<f32>;
var phi_10435_: f32;
var phi_10436_: vec2<f32>;
var phi_10437_: vec2<f32>;
var phi_10438_: f32;
var phi_10439_: f32;
var phi_10440_: f32;
var phi_10441_: vec3<f32>;
var phi_10518_: vec3<f32>;
var phi_10467_: vec3<f32>;
var phi_10468_: vec3<f32>;
var phi_10520_: f32;
var phi_10522_: f32;
var phi_10524_: f32;
var phi_10526_: f32;
var phi_10528_: f32;
var phi_10530_: f32;
var phi_10585_: f32;
var phi_10588_: f32;
var phi_10623_: vec3<f32>;
var phi_10624_: vec3<f32>;
var phi_10362_: vec3<f32>;
var local: vec3<f32>;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: vec3<f32>;
let _e779 = (*rd_2)[1u];
let _e780 = min(_e779, -0.02f);
let _e782 = (*ro_2)[1u];
let _e786 = (*ro_2)[0u];
let _e788 = (*rd_2)[0u];
param_119 = (_e786 + (_e788 * (-(_e782) / _e780)));
let _e791 = spPg_f((&param_119));
let _e792 = (*ro_2)[1u];
let _e795 = (*ro_2)[0u];
let _e796 = (*rd_2)[0u];
param_120 = (_e795 + (_e796 * ((_e791 - _e792) / _e780)));
let _e799 = spPg_f((&param_120));
let _e800 = (*ro_2)[1u];
let _e802 = ((_e799 - _e800) / _e780);
let _e803 = (*ro_2);
let _e804 = (*rd_2);
let _e806 = (_e803 + (_e804 * _e802));
P = _e806;
let _e807 = spXB;
let _e809 = P[0u];
let _e812 = spZB;
let _e814 = P[2u];
let _e817 = P[2u];
let _e818 = spZF;
let _e821 = spPx;
let _e826 = P[0u];
let _e827 = abs(_e826);
let _e832 = (1f - (0.5f * exp((_e827 * -16f))));
param_121 = (_e806.xz * 130f);
let _e835 = noise_f((&param_121));
spGr = (0.97f + (0.06f * _e835));
let _e838 = (*rd_2)[1u];
phi_10142_ = clamp((0.5f + (min(min((_e807 - abs(_e809)), (_e812 - _e814)), (_e817 - _e818)) / (_e802 * _e821))), 0f, 1f);
if (_e838 > -0.021f) {
phi_10142_ = 0f;
}
let _e841 = phi_10142_;
let _e844 = given.uOwn[1i];
let _e845 = (_e844 > 0f);
phi_2827_ = _e845;
if _e845 {
let _e848 = given.uOwn[6i];
phi_2827_ = (_e848 > 0f);
}
let _e851 = phi_2827_;
phi_10145_ = _e841;
if _e851 {
let _e852 = (*rd_2)[1u];
let _e857 = given.uOwn[6i];
phi_10145_ = (_e841 * (1f - (smoothstep(-0.26f, -0.08f, _e852) * min(1f, ((2f * _e844) * _e857)))));
}
let _e864 = phi_10145_;
let _e865 = (*leaf);
l1_ = _e865;
l2_ = vec4<f32>(10000f, 0f, 0f, 8f);
let _e866 = P[0u];
let _e869 = (*card);
if _e869 {
let _e870 = P[2u];
phi_10143_ = -(_e870);
} else {
let _e872 = P[2u];
phi_10143_ = (-0.14f - _e872);
}
let _e875 = phi_10143_;
param_122 = vec2<f32>((0.5f + (0.52f * _e866)), (_e875 * 1.7857143f));
let _e878 = piece_f((&param_122));
m_3 = _e878;
let _e879 = spPa;
param_123 = (_e878.xyz + vec3<f32>(0.02f, 0.02f, 0.02f));
param_124 = 0.8f;
let _e882 = spT_f((&param_123), (&param_124));
let _e884 = m_3[3u];
let _e888 = spWa;
let _e892 = (_e879 * mix(vec3<f32>(1f, 1f, 1f), _e882, vec3(((0.7f * clamp((1.6f * _e884), 0f, 1f)) * _e888))));
let _e893 = (*card);
let _e894 = select(1f, 0f, _e893);
phi_10150_ = _e802;
if (_e864 < 0.5f) {
phi_10150_ = 1000f;
}
let _e897 = phi_10150_;
let _e898 = (*card);
phi_10738_ = _e832;
phi_10379_ = _e892;
if !(_e898) {
let _e901 = spS[0i];
let _e903 = spC[0i];
let _e905 = spZ[0i];
param_125 = _e901;
param_126 = _e903;
param_127 = _e905;
let _e906 = (*ro_2);
param_128 = _e906;
let _e907 = (*rd_2);
param_129 = _e907;
let _e908 = spHit_f((&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
let _e909 = spPx;
let _e910 = (_e908 * _e909);
let _e911 = (*ro_2);
let _e912 = (*rd_2);
param_130 = _e901;
param_131 = _e903;
param_132 = _e905;
param_133 = (_e911 + (_e912 * _e908));
let _e915 = spOn_f((&param_130), (&param_131), (&param_132), (&param_133));
q_18 = _e915;
let _e918 = given.uOwn[0i];
let _e919 = (_e918 == 0f);
phi_2963_ = _e919;
if _e919 {
let _e922 = given.uOwn[5i];
phi_2963_ = (_e922 == 0f);
}
let _e925 = phi_2963_;
if _e925 {
param_134 = _e915;
let _e926 = spCut0_f((&param_134));
phi_10147_ = _e926;
} else {
if false {
param_135 = _e915;
let _e927 = spCut0_f((&param_135));
phi_10146_ = _e927;
} else {
let _e929 = q_18[0u];
let _e930 = spFin;
let _e933 = q_18[1u];
param_136 = vec2<f32>((_e929 * _e930), _e933);
let _e935 = spCut0_f((&param_136));
let _e936 = spFin;
phi_10146_ = (_e935 / max(_e936, 1f));
}
let _e940 = phi_10146_;
param_137 = 0f;
param_138 = _e915;
param_139 = _e940;
let _e941 = spElse_f((&param_137), (&param_138), (&param_139));
phi_10147_ = _e941;
}
let _e943 = phi_10147_;
let _e945 = spWd[0i];
let _e947 = q_18[0u];
let _e950 = min(_e943, (_e945 - abs(_e947)));
let _e951 = dpdy(_e950);
let _e954 = clamp((_e951 / _e910), 0f, 1f);
let _e970 = vec4<f32>(_e908, (clamp((0.5f + (_e950 / _e910)), 0f, 1f) * clamp((0.5f + ((_e897 - _e908) / (2f * _e910))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e954) - _e950) / _e910)), 0f, 1f) * _e954), 0f);
me = _e970;
let _e971 = (_e908 > 0f);
phi_3048_ = _e971;
if _e971 {
let _e973 = me[1u];
phi_3048_ = (_e973 > 0.02f);
}
let _e976 = phi_3048_;
phi_3055_ = _e976;
if _e976 {
let _e978 = q_18[1u];
phi_3055_ = (_e978 > -0.09f);
}
let _e981 = phi_3055_;
if _e981 {
let _e983 = l1_[0u];
if (_e908 < _e983) {
let _e985 = l1_;
l2_ = _e985;
l1_ = _e970;
} else {
let _e987 = l2_[0u];
if (_e908 < _e987) {
l2_ = _e970;
}
}
}
let _e989 = P[0u];
let _e993 = P[2u];
let _e994 = ((_e905 + (abs(_e989) * 0.3f)) - _e993);
let _e1000 = ((max((1f - (abs(_e994) * 6f)), 0f) * _e901) * _e894);
let _e1001 = spWd[0i];
let _e1002 = P[0u];
let _e1007 = (_e1000 * (_e1000 * smoothstep(-0.02f, 0.1f, (_e1001 - abs(_e1002)))));
phi_10203_ = _e892;
if (_e994 > 0f) {
let _e1013 = spI[0i];
phi_10203_ = mix(_e892, _e1013.xyz, vec3((0.75f * _e1007)));
}
let _e1019 = phi_10203_;
let _e1021 = spS[1i];
let _e1023 = spC[1i];
let _e1025 = spZ[1i];
param_140 = _e1021;
param_141 = _e1023;
param_142 = _e1025;
let _e1026 = (*ro_2);
param_143 = _e1026;
let _e1027 = (*rd_2);
param_144 = _e1027;
let _e1028 = spHit_f((&param_140), (&param_141), (&param_142), (&param_143), (&param_144));
let _e1029 = spPx;
let _e1030 = (_e1028 * _e1029);
let _e1031 = (*ro_2);
let _e1032 = (*rd_2);
param_145 = _e1021;
param_146 = _e1023;
param_147 = _e1025;
param_148 = (_e1031 + (_e1032 * _e1028));
let _e1035 = spOn_f((&param_145), (&param_146), (&param_147), (&param_148));
q_19 = _e1035;
phi_3174_ = _e919;
if _e919 {
let _e1038 = given.uOwn[5i];
phi_3174_ = (_e1038 == 0f);
}
let _e1041 = phi_3174_;
if _e1041 {
param_149 = _e1035;
let _e1042 = spCut1_f((&param_149));
phi_10179_ = _e1042;
} else {
if false {
param_150 = _e1035;
let _e1043 = spCut1_f((&param_150));
phi_10178_ = _e1043;
} else {
let _e1045 = q_19[0u];
let _e1046 = spFin;
let _e1049 = q_19[1u];
param_151 = vec2<f32>((_e1045 * _e1046), _e1049);
let _e1051 = spCut1_f((&param_151));
let _e1052 = spFin;
phi_10178_ = (_e1051 / max(_e1052, 1f));
}
let _e1056 = phi_10178_;
param_152 = 1f;
param_153 = _e1035;
param_154 = _e1056;
let _e1057 = spElse_f((&param_152), (&param_153), (&param_154));
phi_10179_ = _e1057;
}
let _e1059 = phi_10179_;
let _e1061 = spWd[1i];
let _e1063 = q_19[0u];
let _e1066 = min(_e1059, (_e1061 - abs(_e1063)));
let _e1067 = dpdy(_e1066);
let _e1070 = clamp((_e1067 / _e1030), 0f, 1f);
let _e1086 = vec4<f32>(_e1028, (clamp((0.5f + (_e1066 / _e1030)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1028) / (2f * _e1030))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1070) - _e1066) / _e1030)), 0f, 1f) * _e1070), 1f);
me_1 = _e1086;
let _e1087 = (_e1028 > 0f);
phi_3257_ = _e1087;
if _e1087 {
let _e1089 = me_1[1u];
phi_3257_ = (_e1089 > 0.02f);
}
let _e1092 = phi_3257_;
phi_3263_ = _e1092;
if _e1092 {
let _e1094 = q_19[1u];
phi_3263_ = (_e1094 > -0.09f);
}
let _e1097 = phi_3263_;
if _e1097 {
let _e1099 = l1_[0u];
if (_e1028 < _e1099) {
let _e1101 = l1_;
l2_ = _e1101;
l1_ = _e1086;
} else {
let _e1103 = l2_[0u];
if (_e1028 < _e1103) {
l2_ = _e1086;
}
}
}
let _e1105 = P[0u];
let _e1109 = P[2u];
let _e1110 = ((_e1025 + (abs(_e1105) * 0.3f)) - _e1109);
let _e1116 = ((max((1f - (abs(_e1110) * 6f)), 0f) * _e1021) * _e894);
let _e1117 = spWd[1i];
let _e1118 = P[0u];
let _e1123 = (_e1116 * (_e1116 * smoothstep(-0.02f, 0.1f, (_e1117 - abs(_e1118)))));
phi_10232_ = _e1019;
if (_e1110 > 0f) {
let _e1129 = spI[1i];
phi_10232_ = mix(_e1019, _e1129.xyz, vec3((0.75f * _e1123)));
}
let _e1135 = phi_10232_;
let _e1137 = spS[2i];
let _e1139 = spC[2i];
let _e1141 = spZ[2i];
param_155 = _e1137;
param_156 = _e1139;
param_157 = _e1141;
let _e1142 = (*ro_2);
param_158 = _e1142;
let _e1143 = (*rd_2);
param_159 = _e1143;
let _e1144 = spHit_f((&param_155), (&param_156), (&param_157), (&param_158), (&param_159));
let _e1145 = spPx;
let _e1146 = (_e1144 * _e1145);
let _e1147 = (*ro_2);
let _e1148 = (*rd_2);
param_160 = _e1137;
param_161 = _e1139;
param_162 = _e1141;
param_163 = (_e1147 + (_e1148 * _e1144));
let _e1151 = spOn_f((&param_160), (&param_161), (&param_162), (&param_163));
q_20 = _e1151;
phi_3378_ = _e919;
if _e919 {
let _e1154 = given.uOwn[5i];
phi_3378_ = (_e1154 == 0f);
}
let _e1157 = phi_3378_;
if _e1157 {
param_164 = _e1151;
let _e1158 = spCut2_f((&param_164));
phi_10208_ = _e1158;
} else {
if false {
param_165 = _e1151;
let _e1159 = spCut2_f((&param_165));
phi_10207_ = _e1159;
} else {
let _e1161 = q_20[0u];
let _e1162 = spFin;
let _e1165 = q_20[1u];
param_166 = vec2<f32>((_e1161 * _e1162), _e1165);
let _e1167 = spCut2_f((&param_166));
let _e1168 = spFin;
phi_10207_ = (_e1167 / max(_e1168, 1f));
}
let _e1172 = phi_10207_;
param_167 = 2f;
param_168 = _e1151;
param_169 = _e1172;
let _e1173 = spElse_f((&param_167), (&param_168), (&param_169));
phi_10208_ = _e1173;
}
let _e1175 = phi_10208_;
let _e1177 = spWd[2i];
let _e1179 = q_20[0u];
let _e1182 = min(_e1175, (_e1177 - abs(_e1179)));
let _e1183 = dpdy(_e1182);
let _e1186 = clamp((_e1183 / _e1146), 0f, 1f);
let _e1202 = vec4<f32>(_e1144, (clamp((0.5f + (_e1182 / _e1146)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1144) / (2f * _e1146))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1186) - _e1182) / _e1146)), 0f, 1f) * _e1186), 2f);
me_2 = _e1202;
let _e1203 = (_e1144 > 0f);
phi_3461_ = _e1203;
if _e1203 {
let _e1205 = me_2[1u];
phi_3461_ = (_e1205 > 0.02f);
}
let _e1208 = phi_3461_;
phi_3467_ = _e1208;
if _e1208 {
let _e1210 = q_20[1u];
phi_3467_ = (_e1210 > -0.09f);
}
let _e1213 = phi_3467_;
if _e1213 {
let _e1215 = l1_[0u];
if (_e1144 < _e1215) {
let _e1217 = l1_;
l2_ = _e1217;
l1_ = _e1202;
} else {
let _e1219 = l2_[0u];
if (_e1144 < _e1219) {
l2_ = _e1202;
}
}
}
let _e1221 = P[0u];
let _e1225 = P[2u];
let _e1226 = ((_e1141 + (abs(_e1221) * 0.3f)) - _e1225);
let _e1232 = ((max((1f - (abs(_e1226) * 6f)), 0f) * _e1137) * _e894);
let _e1233 = spWd[2i];
let _e1234 = P[0u];
let _e1239 = (_e1232 * (_e1232 * smoothstep(-0.02f, 0.1f, (_e1233 - abs(_e1234)))));
phi_10261_ = _e1135;
if (_e1226 > 0f) {
let _e1245 = spI[2i];
phi_10261_ = mix(_e1135, _e1245.xyz, vec3((0.75f * _e1239)));
}
let _e1251 = phi_10261_;
let _e1253 = spS[3i];
let _e1255 = spC[3i];
let _e1257 = spZ[3i];
param_170 = _e1253;
param_171 = _e1255;
param_172 = _e1257;
let _e1258 = (*ro_2);
param_173 = _e1258;
let _e1259 = (*rd_2);
param_174 = _e1259;
let _e1260 = spHit_f((&param_170), (&param_171), (&param_172), (&param_173), (&param_174));
let _e1261 = spPx;
let _e1262 = (_e1260 * _e1261);
let _e1263 = (*ro_2);
let _e1264 = (*rd_2);
param_175 = _e1253;
param_176 = _e1255;
param_177 = _e1257;
param_178 = (_e1263 + (_e1264 * _e1260));
let _e1267 = spOn_f((&param_175), (&param_176), (&param_177), (&param_178));
q_21 = _e1267;
phi_3582_ = _e919;
if _e919 {
let _e1270 = given.uOwn[5i];
phi_3582_ = (_e1270 == 0f);
}
let _e1273 = phi_3582_;
if _e1273 {
param_179 = _e1267;
let _e1274 = spCut3_f((&param_179));
phi_10237_ = _e1274;
} else {
if false {
param_180 = _e1267;
let _e1275 = spCut3_f((&param_180));
phi_10236_ = _e1275;
} else {
let _e1277 = q_21[0u];
let _e1278 = spFin;
let _e1281 = q_21[1u];
param_181 = vec2<f32>((_e1277 * _e1278), _e1281);
let _e1283 = spCut3_f((&param_181));
let _e1284 = spFin;
phi_10236_ = (_e1283 / max(_e1284, 1f));
}
let _e1288 = phi_10236_;
param_182 = 3f;
param_183 = _e1267;
param_184 = _e1288;
let _e1289 = spElse_f((&param_182), (&param_183), (&param_184));
phi_10237_ = _e1289;
}
let _e1291 = phi_10237_;
let _e1293 = spWd[3i];
let _e1295 = q_21[0u];
let _e1298 = min(_e1291, (_e1293 - abs(_e1295)));
let _e1299 = dpdy(_e1298);
let _e1302 = clamp((_e1299 / _e1262), 0f, 1f);
let _e1318 = vec4<f32>(_e1260, (clamp((0.5f + (_e1298 / _e1262)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1260) / (2f * _e1262))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1302) - _e1298) / _e1262)), 0f, 1f) * _e1302), 3f);
me_3 = _e1318;
let _e1319 = (_e1260 > 0f);
phi_3665_ = _e1319;
if _e1319 {
let _e1321 = me_3[1u];
phi_3665_ = (_e1321 > 0.02f);
}
let _e1324 = phi_3665_;
phi_3671_ = _e1324;
if _e1324 {
let _e1326 = q_21[1u];
phi_3671_ = (_e1326 > -0.09f);
}
let _e1329 = phi_3671_;
if _e1329 {
let _e1331 = l1_[0u];
if (_e1260 < _e1331) {
let _e1333 = l1_;
l2_ = _e1333;
l1_ = _e1318;
} else {
let _e1335 = l2_[0u];
if (_e1260 < _e1335) {
l2_ = _e1318;
}
}
}
let _e1337 = P[0u];
let _e1341 = P[2u];
let _e1342 = ((_e1257 + (abs(_e1337) * 0.3f)) - _e1341);
let _e1348 = ((max((1f - (abs(_e1342) * 6f)), 0f) * _e1253) * _e894);
let _e1349 = spWd[3i];
let _e1350 = P[0u];
let _e1355 = (_e1348 * (_e1348 * smoothstep(-0.02f, 0.1f, (_e1349 - abs(_e1350)))));
phi_10290_ = _e1251;
if (_e1342 > 0f) {
let _e1361 = spI[3i];
phi_10290_ = mix(_e1251, _e1361.xyz, vec3((0.75f * _e1355)));
}
let _e1367 = phi_10290_;
let _e1369 = spS[4i];
let _e1371 = spC[4i];
let _e1373 = spZ[4i];
param_185 = _e1369;
param_186 = _e1371;
param_187 = _e1373;
let _e1374 = (*ro_2);
param_188 = _e1374;
let _e1375 = (*rd_2);
param_189 = _e1375;
let _e1376 = spHit_f((&param_185), (&param_186), (&param_187), (&param_188), (&param_189));
let _e1377 = spPx;
let _e1378 = (_e1376 * _e1377);
let _e1379 = (*ro_2);
let _e1380 = (*rd_2);
param_190 = _e1369;
param_191 = _e1371;
param_192 = _e1373;
param_193 = (_e1379 + (_e1380 * _e1376));
let _e1383 = spOn_f((&param_190), (&param_191), (&param_192), (&param_193));
q_22 = _e1383;
phi_3786_ = _e919;
if _e919 {
let _e1386 = given.uOwn[5i];
phi_3786_ = (_e1386 == 0f);
}
let _e1389 = phi_3786_;
if _e1389 {
param_194 = _e1383;
let _e1390 = spCut4_f((&param_194));
phi_10266_ = _e1390;
} else {
if false {
param_195 = _e1383;
let _e1391 = spCut4_f((&param_195));
phi_10265_ = _e1391;
} else {
let _e1393 = q_22[0u];
let _e1394 = spFin;
let _e1397 = q_22[1u];
param_196 = vec2<f32>((_e1393 * _e1394), _e1397);
let _e1399 = spCut4_f((&param_196));
let _e1400 = spFin;
phi_10265_ = (_e1399 / max(_e1400, 1f));
}
let _e1404 = phi_10265_;
param_197 = 4f;
param_198 = _e1383;
param_199 = _e1404;
let _e1405 = spElse_f((&param_197), (&param_198), (&param_199));
phi_10266_ = _e1405;
}
let _e1407 = phi_10266_;
let _e1409 = spWd[4i];
let _e1411 = q_22[0u];
let _e1414 = min(_e1407, (_e1409 - abs(_e1411)));
let _e1415 = dpdy(_e1414);
let _e1418 = clamp((_e1415 / _e1378), 0f, 1f);
let _e1434 = vec4<f32>(_e1376, (clamp((0.5f + (_e1414 / _e1378)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1376) / (2f * _e1378))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1418) - _e1414) / _e1378)), 0f, 1f) * _e1418), 4f);
me_4 = _e1434;
let _e1435 = (_e1376 > 0f);
phi_3869_ = _e1435;
if _e1435 {
let _e1437 = me_4[1u];
phi_3869_ = (_e1437 > 0.02f);
}
let _e1440 = phi_3869_;
phi_3875_ = _e1440;
if _e1440 {
let _e1442 = q_22[1u];
phi_3875_ = (_e1442 > -0.09f);
}
let _e1445 = phi_3875_;
if _e1445 {
let _e1447 = l1_[0u];
if (_e1376 < _e1447) {
let _e1449 = l1_;
l2_ = _e1449;
l1_ = _e1434;
} else {
let _e1451 = l2_[0u];
if (_e1376 < _e1451) {
l2_ = _e1434;
}
}
}
let _e1453 = P[0u];
let _e1457 = P[2u];
let _e1458 = ((_e1373 + (abs(_e1453) * 0.3f)) - _e1457);
let _e1464 = ((max((1f - (abs(_e1458) * 6f)), 0f) * _e1369) * _e894);
let _e1465 = spWd[4i];
let _e1466 = P[0u];
let _e1471 = (_e1464 * (_e1464 * smoothstep(-0.02f, 0.1f, (_e1465 - abs(_e1466)))));
phi_10319_ = _e1367;
if (_e1458 > 0f) {
let _e1477 = spI[4i];
phi_10319_ = mix(_e1367, _e1477.xyz, vec3((0.75f * _e1471)));
}
let _e1483 = phi_10319_;
let _e1485 = spS[5i];
let _e1487 = spC[5i];
let _e1489 = spZ[5i];
param_200 = _e1485;
param_201 = _e1487;
param_202 = _e1489;
let _e1490 = (*ro_2);
param_203 = _e1490;
let _e1491 = (*rd_2);
param_204 = _e1491;
let _e1492 = spHit_f((&param_200), (&param_201), (&param_202), (&param_203), (&param_204));
let _e1493 = spPx;
let _e1494 = (_e1492 * _e1493);
let _e1495 = (*ro_2);
let _e1496 = (*rd_2);
param_205 = _e1485;
param_206 = _e1487;
param_207 = _e1489;
param_208 = (_e1495 + (_e1496 * _e1492));
let _e1499 = spOn_f((&param_205), (&param_206), (&param_207), (&param_208));
q_23 = _e1499;
phi_3990_ = _e919;
if _e919 {
let _e1502 = given.uOwn[5i];
phi_3990_ = (_e1502 == 0f);
}
let _e1505 = phi_3990_;
if _e1505 {
param_209 = _e1499;
let _e1506 = spCut5_f((&param_209));
phi_10295_ = _e1506;
} else {
if true {
param_210 = _e1499;
let _e1507 = spCut5_f((&param_210));
phi_10294_ = _e1507;
} else {
let _e1509 = q_23[0u];
let _e1510 = spFin;
let _e1513 = q_23[1u];
param_211 = vec2<f32>((_e1509 * _e1510), _e1513);
let _e1515 = spCut5_f((&param_211));
let _e1516 = spFin;
phi_10294_ = (_e1515 / max(_e1516, 1f));
}
let _e1520 = phi_10294_;
param_212 = 5f;
param_213 = _e1499;
param_214 = _e1520;
let _e1521 = spElse_f((&param_212), (&param_213), (&param_214));
phi_10295_ = _e1521;
}
let _e1523 = phi_10295_;
let _e1525 = spWd[5i];
let _e1527 = q_23[0u];
let _e1530 = min(_e1523, (_e1525 - abs(_e1527)));
let _e1531 = dpdy(_e1530);
let _e1534 = clamp((_e1531 / _e1494), 0f, 1f);
let _e1550 = vec4<f32>(_e1492, (clamp((0.5f + (_e1530 / _e1494)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1492) / (2f * _e1494))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1534) - _e1530) / _e1494)), 0f, 1f) * _e1534), 5f);
me_5 = _e1550;
let _e1551 = (_e1492 > 0f);
phi_4074_ = _e1551;
if _e1551 {
let _e1553 = me_5[1u];
phi_4074_ = (_e1553 > 0.02f);
}
let _e1556 = phi_4074_;
phi_4080_ = _e1556;
if _e1556 {
let _e1558 = q_23[1u];
phi_4080_ = (_e1558 > -0.09f);
}
let _e1561 = phi_4080_;
if _e1561 {
let _e1563 = l1_[0u];
if (_e1492 < _e1563) {
let _e1565 = l1_;
l2_ = _e1565;
l1_ = _e1550;
} else {
let _e1567 = l2_[0u];
if (_e1492 < _e1567) {
l2_ = _e1550;
}
}
}
let _e1569 = P[0u];
let _e1573 = P[2u];
let _e1574 = ((_e1489 + (abs(_e1569) * 0.3f)) - _e1573);
let _e1580 = ((max((1f - (abs(_e1574) * 6f)), 0f) * _e1485) * _e894);
let _e1581 = spWd[5i];
let _e1582 = P[0u];
let _e1587 = (_e1580 * (_e1580 * smoothstep(-0.02f, 0.1f, (_e1581 - abs(_e1582)))));
phi_10348_ = _e1483;
if (_e1574 > 0f) {
let _e1593 = spI[5i];
phi_10348_ = mix(_e1483, _e1593.xyz, vec3((0.75f * _e1587)));
}
let _e1599 = phi_10348_;
let _e1601 = spS[6i];
let _e1603 = spC[6i];
let _e1605 = spZ[6i];
param_215 = _e1601;
param_216 = _e1603;
param_217 = _e1605;
let _e1606 = (*ro_2);
param_218 = _e1606;
let _e1607 = (*rd_2);
param_219 = _e1607;
let _e1608 = spHit_f((&param_215), (&param_216), (&param_217), (&param_218), (&param_219));
let _e1609 = spPx;
let _e1610 = (_e1608 * _e1609);
let _e1611 = (*ro_2);
let _e1612 = (*rd_2);
param_220 = _e1601;
param_221 = _e1603;
param_222 = _e1605;
param_223 = (_e1611 + (_e1612 * _e1608));
let _e1615 = spOn_f((&param_220), (&param_221), (&param_222), (&param_223));
q_24 = _e1615;
phi_4195_ = _e919;
if _e919 {
let _e1618 = given.uOwn[5i];
phi_4195_ = (_e1618 == 0f);
}
let _e1621 = phi_4195_;
if _e1621 {
param_224 = _e1615;
let _e1622 = spCut6_f((&param_224));
phi_10324_ = _e1622;
} else {
if false {
param_225 = _e1615;
let _e1623 = spCut6_f((&param_225));
phi_10323_ = _e1623;
} else {
let _e1625 = q_24[0u];
let _e1626 = spFin;
let _e1629 = q_24[1u];
param_226 = vec2<f32>((_e1625 * _e1626), _e1629);
let _e1631 = spCut6_f((&param_226));
let _e1632 = spFin;
phi_10323_ = (_e1631 / max(_e1632, 1f));
}
let _e1636 = phi_10323_;
param_227 = 6f;
param_228 = _e1615;
param_229 = _e1636;
let _e1637 = spElse_f((&param_227), (&param_228), (&param_229));
phi_10324_ = _e1637;
}
let _e1639 = phi_10324_;
let _e1641 = spWd[6i];
let _e1643 = q_24[0u];
let _e1646 = min(_e1639, (_e1641 - abs(_e1643)));
let _e1647 = dpdy(_e1646);
let _e1650 = clamp((_e1647 / _e1610), 0f, 1f);
let _e1666 = vec4<f32>(_e1608, (clamp((0.5f + (_e1646 / _e1610)), 0f, 1f) * clamp((0.5f + ((_e897 - _e1608) / (2f * _e1610))), 0f, 1f)), (clamp((0.5f + (((0.013f * _e1650) - _e1646) / _e1610)), 0f, 1f) * _e1650), 6f);
me_6 = _e1666;
let _e1667 = (_e1608 > 0f);
phi_4278_ = _e1667;
if _e1667 {
let _e1669 = me_6[1u];
phi_4278_ = (_e1669 > 0.02f);
}
let _e1672 = phi_4278_;
phi_4284_ = _e1672;
if _e1672 {
let _e1674 = q_24[1u];
phi_4284_ = (_e1674 > -0.09f);
}
let _e1677 = phi_4284_;
if _e1677 {
let _e1679 = l1_[0u];
if (_e1608 < _e1679) {
let _e1681 = l1_;
l2_ = _e1681;
l1_ = _e1666;
} else {
let _e1683 = l2_[0u];
if (_e1608 < _e1683) {
l2_ = _e1666;
}
}
}
let _e1685 = P[0u];
let _e1689 = P[2u];
let _e1690 = ((_e1605 + (abs(_e1685) * 0.3f)) - _e1689);
let _e1696 = ((max((1f - (abs(_e1690) * 6f)), 0f) * _e1601) * _e894);
let _e1697 = spWd[6i];
let _e1698 = P[0u];
let _e1703 = (_e1696 * (_e1696 * smoothstep(-0.02f, 0.1f, (_e1697 - abs(_e1698)))));
phi_10380_ = _e1599;
if (_e1690 > 0f) {
let _e1709 = spI[6i];
phi_10380_ = mix(_e1599, _e1709.xyz, vec3((0.75f * _e1703)));
}
let _e1715 = phi_10380_;
phi_10738_ = (((((((_e832 * (1f - (0.4f * _e1007))) * (1f - (0.4f * _e1123))) * (1f - (0.4f * _e1239))) * (1f - (0.4f * _e1355))) * (1f - (0.4f * _e1471))) * (1f - (0.4f * _e1587))) * (1f - (0.4f * _e1703)));
phi_10379_ = _e1715;
}
let _e1717 = phi_10738_;
let _e1719 = phi_10379_;
let _e1720 = (*card);
if _e1720 {
let _e1721 = spG;
let _e1722 = spFD;
phi_10352_ = (_e1721 - _e1722);
} else {
let _e1724 = spZF;
phi_10352_ = _e1724;
}
let _e1726 = phi_10352_;
let _e1728 = (*ro_2)[2u];
let _e1731 = (*rd_2)[2u];
let _e1732 = ((_e1726 - _e1728) / _e1731);
let _e1733 = (*ro_2);
let _e1734 = (*rd_2);
let _e1736 = (_e1733 + (_e1734 * _e1732));
F = _e1736;
let _e1737 = (*card);
if _e1737 {
phi_10353_ = 0f;
} else {
let _e1739 = F[0u];
param_230 = _e1739;
let _e1740 = spPg_f((&param_230));
phi_10353_ = _e1740;
}
let _e1742 = phi_10353_;
param_231 = _e1736;
param_232 = _e1742;
let _e1743 = spFr_f((&param_231), (&param_232));
let _e1744 = (*card);
if !(_e1744) {
let _e1746 = (*under);
let _e1748 = F[1u];
let _e1750 = F[1u];
let _e1753 = spXB;
let _e1755 = F[0u];
let _e1759 = spPx;
(*under) = mix(_e1746, _e1743, vec3(clamp((0.5f + (min(min((_e1742 - _e1748), (_e1750 - -0.15f)), (_e1753 - abs(_e1755))) / (_e1732 * _e1759))), 0f, 1f)));
}
ids = vec2<f32>(0f, 0f);
ts = vec2<f32>(1f, 1f);
let _e1766 = (*card);
if _e1766 {
phi_10354_ = 0i;
loop {
let _e1768 = phi_10354_;
let _e1769 = (_e1768 < 2i);
phi_4439_ = _e1769;
if _e1769 {
let _e1771 = (*card);
phi_4439_ = ((_e1768 == 0i) || _e1771);
}
let _e1774 = phi_4439_;
if _e1774 {
let _e1775 = (*rd_2);
let _e1776 = (*fr);
let _e1777 = (_e1768 == 0i);
let _e1780 = (*fu);
let _e1784 = spPx;
let _e1787 = (*ro_2);
param_233 = _e1787;
param_234 = (_e1775 + (((_e1776 * select(-0.3f, 0.3f, _e1777)) + (_e1780 * select(-0.18f, 0.18f, _e1777))) * _e1784));
let _e1788 = spSee_f((&param_233), (&param_234));
h_1 = _e1788;
let _e1790 = (*leaf)[1u];
let _e1791 = (_e1790 > 0.5f);
phi_4472_ = _e1791;
if _e1791 {
let _e1793 = (*leaf)[0u];
let _e1795 = h_1[0u];
phi_4472_ = (_e1793 < _e1795);
}
let _e1798 = phi_4472_;
if _e1798 {
let _e1800 = (*leaf)[0u];
h_1 = vec2<f32>(_e1800, 6f);
}
if _e1777 {
let _e1802 = h_1;
ids = _e1802.yy;
ts = _e1802.xx;
} else {
let _e1806 = h_1[1u];
ids[1u] = _e1806;
let _e1809 = h_1[0u];
ts[1u] = _e1809;
}
continue;
} else {
break;
}
continuing {
phi_10354_ = (_e1768 + 1i);
}
}
}
let _e1813 = spZ[0i];
let _e1815 = P[0u];
let _e1819 = P[2u];
let _e1824 = max((1f - (3f * abs((((_e1813 - 0.1f) + (abs(_e1815) * 0.3f)) - _e1819)))), 0f);
let _e1825 = (*card);
phi_10357_ = vec3<f32>(0f, 0f, 0f);
if !(_e1825) {
phi_10359_ = vec3<f32>(0f, 0f, 0f);
phi_10356_ = 1f;
phi_10355_ = 0i;
loop {
let _e1828 = phi_10359_;
let _e1830 = phi_10356_;
let _e1832 = phi_10355_;
local_2 = _e1828;
let _e1835 = ((_e1832 < 3i) && (_e1830 > 0.02f));
phi_4536_ = _e1835;
if _e1835 {
let _e1837 = (*card);
phi_4536_ = ((_e1832 == 0i) || !(_e1837));
}
let _e1841 = phi_4536_;
if _e1841 {
let _e1843 = l1_[3u];
let _e1844 = i32(_e1843);
let _e1846 = l1_[1u];
let _e1848 = l1_[2u];
let _e1849 = (*ro_2);
let _e1850 = (*rd_2);
let _e1852 = l1_[0u];
pos_1 = (_e1849 + (_e1850 * _e1852));
let _e1855 = spPa;
if (_e1844 < 7i) {
let _e1858 = spI[_e1844];
ink = _e1858;
let _e1860 = pos_1[0u];
let _e1864 = ink[3u];
let _e1866 = ink[3u];
let _e1867 = ink[3u];
let _e1872 = ink[3u];
let _e1880 = pos_1[1u];
let _e1886 = _e1858.xyz;
let _e1887 = pos_1[0u];
let _e1897 = mix((_e1886 * (1f - (0.08f * max((1f - (abs(_e1887) * 90f)), 0f)))), vec3<f32>(0.97f, 0.97f, 0.97f), vec3((0.6f * _e1848)));
let _e1900 = given.uOwn[7i];
let _e1901 = (_e1900 > 0f);
phi_4631_ = _e1901;
if _e1901 {
let _e1902 = l1_[0u];
phi_4631_ = (_e1902 < 50f);
}
let _e1905 = phi_4631_;
phi_10995_ = _e1897;
if _e1905 {
let _e1907 = spS[_e1844];
param_235 = _e1907;
let _e1909 = spC[_e1844];
param_236 = _e1909;
let _e1911 = spZ[_e1844];
param_237 = _e1911;
let _e1912 = pos_1;
param_238 = _e1912;
let _e1913 = spOn_f((&param_235), (&param_236), (&param_237), (&param_238));
q_25 = _e1913;
let _e1914 = f32(_e1844);
let _e1918 = (_e1914 - (floor((_e1914 / 3f)) * 3f));
let _e1919 = spPx;
let _e1920 = l1_[0u];
let _e1922 = ((_e1919 * _e1920) * 40f);
if (_e1918 < 0.5f) {
let _e1925 = q_25[1u];
phi_10744_ = sin((_e1925 * 95f));
} else {
if (_e1918 < 1.5f) {
phi_10743_ = (0.36f - length((fract((_e1913 * vec2<f32>(17f, 17f))) - vec2<f32>(0.5f, 0.5f))));
} else {
let _e1935 = q_25[0u];
let _e1936 = q_25[0u];
let _e1940 = q_25[1u];
phi_10743_ = sin((((_e1935 * sign(_e1936)) + _e1940) * 75f));
}
let _e1945 = phi_10743_;
phi_10744_ = _e1945;
}
let _e1947 = phi_10744_;
phi_10751_ = _e1947;
if ((_e1918 > 0.5f) && (_e1918 < 1.5f)) {
phi_10751_ = (_e1947 * 5f);
}
let _e1953 = phi_10751_;
let _e1956 = spPa;
let _e1959 = given.uOwn[2i];
if (_e1959 > 0f) {
phi_10749_ = (0.8f * _e1959);
} else {
phi_10749_ = 0f;
}
let _e1963 = phi_10749_;
phi_10995_ = mix(_e1897, mix(((_e1897 * _e1897) * 0.45f), _e1956, vec3(_e1963)), vec3((((_e1900 * smoothstep((-0.3f - _e1922), (0.3f + _e1922), _e1953)) * (1f - (0.7f * _e1848))) * clamp((1.4f - _e1922), 0f, 1f))));
}
let _e1979 = phi_10995_;
if (_e1844 == 0i) {
let _e1982 = given.uHits;
let _e1986 = given.uEnergy;
phi_10752_ = ((_e1982 * (0.4f + _e1848)) * (0.6f + _e1986));
} else {
phi_10752_ = 0f;
}
let _e1990 = phi_10752_;
let _e1993 = given.uKind[4i];
if (_e1844 == 1i) {
let _e1997 = given.uKeys;
phi_10753_ = (0.4f * _e1997);
} else {
phi_10753_ = 0f;
}
let _e2000 = phi_10753_;
let _e2006 = given.uCue;
phi_11210_ = _e1846;
phi_11044_ = mix((0.65f + (0.35f * clamp((_e1880 * 4f), 0f, 1f))), 1f, _e1848);
phi_10992_ = _e1979;
phi_10934_ = normalize(mix(vec3<f32>((select(-0.3f, 0.3f, (_e1860 > 0f)) * _e1864), sqrt(max((1f - (_e1866 * _e1867)), 0f)), -(_e1872)), vec3<f32>(-0.4f, 0.85f, -0.1f), vec3((0.75f * _e1848))));
phi_10754_ = (_e1886 * (((_e1993 * _e1990) + vec3((_e1848 * _e2000))) + vec3(((_e1848 * 0.3f) * _e2006))));
} else {
if (_e1844 == 7i) {
let _e2012 = (*ln);
let _e2013 = (*rd_2);
if (dot(_e2012, _e2013) > 0f) {
let _e2016 = (*ln);
phi_10742_ = -(_e2016);
} else {
let _e2018 = (*ln);
phi_10742_ = _e2018;
}
let _e2020 = phi_10742_;
phi_11219_ = _e1846;
phi_11053_ = 1f;
phi_10996_ = _e1855;
phi_10943_ = _e2020;
phi_10755_ = vec3<f32>(0f, 0f, 0f);
} else {
pos_1 = _e806;
let _e2023 = given.uKind[4i];
let _e2025 = given.uHits;
let _e2030 = given.uEnergy;
let _e2033 = P[0u];
param_239 = (_e2033 - 0.01f);
let _e2035 = spPg_f((&param_239));
let _e2036 = P[0u];
param_240 = (_e2036 + 0.01f);
let _e2038 = spPg_f((&param_240));
phi_11219_ = 1f;
phi_11053_ = _e1717;
phi_10996_ = _e1719;
phi_10943_ = normalize(vec3<f32>(((_e2035 - _e2038) * 50f), 1f, 0f));
phi_10755_ = ((((_e2023 * _e2025) * _e1824) * _e1824) * (0.5f + _e2030));
}
let _e2044 = phi_11219_;
let _e2046 = phi_11053_;
let _e2048 = phi_10996_;
let _e2050 = phi_10943_;
let _e2052 = phi_10755_;
phi_11210_ = _e2044;
phi_11044_ = _e2046;
phi_10992_ = _e2048;
phi_10934_ = _e2050;
phi_10754_ = _e2052;
}
let _e2054 = phi_11210_;
let _e2056 = phi_11044_;
let _e2058 = phi_10992_;
let _e2060 = phi_10934_;
let _e2062 = phi_10754_;
let _e2065 = given.uOwn[2i];
phi_11103_ = _e2062;
if (_e2065 < 0f) {
phi_11103_ = (_e2062 * (1f + (0.7f * _e2065)));
}
let _e2071 = phi_11103_;
let _e2072 = spL;
let _e2073 = pos_1;
let _e2075 = normalize((_e2072 - _e2073));
L_1 = _e2075;
let _e2077 = spS[0i];
let _e2079 = spC[0i];
let _e2080 = spZ[0i];
let _e2082 = pos_1[2u];
let _e2086 = pos_1[1u];
let _e2088 = (((_e2082 - _e2080) * _e2077) - (_e2086 * _e2079));
let _e2089 = (0.3f * _e2077);
let _e2091 = L_1[2u];
let _e2094 = L_1[1u];
let _e2096 = ((_e2091 * _e2077) - (_e2094 * _e2079));
let _e2098 = pos_1[0u];
let _e2100 = (_e2088 - (_e2089 * _e2098));
let _e2101 = pos_1[0u];
let _e2103 = (_e2088 + (_e2089 * _e2101));
let _e2105 = L_1[0u];
let _e2107 = (_e2096 - (_e2089 * _e2105));
let _e2108 = L_1[0u];
let _e2110 = (_e2096 + (_e2089 * _e2108));
let _e2117 = min((_e2100 / max(-(_e2107), 0.001f)), (_e2103 / max(-(_e2110), 0.001f)));
let _e2118 = spPen;
param_241 = _e2077;
param_242 = _e2079;
param_243 = _e2080;
param_244 = (_e2073 + (_e2075 * _e2117));
let _e2123 = spOn_f((&param_241), (&param_242), (&param_243), (&param_244));
q_26 = _e2123;
let _e2128 = given.uOwn[4i];
let _e2129 = (_e2128 > 0f);
phi_4970_ = _e2129;
if _e2129 {
phi_4970_ = (min(_e2107, _e2110) > 0f);
}
let _e2133 = phi_4970_;
phi_10768_ = _e2117;
phi_10763_ = (min(_e2100, _e2103) > 0.004f);
phi_10757_ = (0.006f + (_e2118 * _e2117));
if _e2133 {
param_245 = _e2077;
param_246 = _e2079;
param_247 = _e2080;
let _e2134 = pos_1;
param_248 = _e2134;
param_249 = _e2075;
let _e2135 = spHit_f((&param_245), (&param_246), (&param_247), (&param_248), (&param_249));
let _e2136 = spPen;
let _e2140 = pos_1;
param_250 = _e2077;
param_251 = _e2079;
param_252 = _e2080;
param_253 = (_e2140 + (_e2075 * _e2135));
let _e2143 = spOn_f((&param_250), (&param_251), (&param_252), (&param_253));
q_26 = _e2143;
phi_10768_ = _e2135;
phi_10763_ = (_e2135 > 0.012f);
phi_10757_ = (0.006f + (_e2136 * max(_e2135, 0f)));
}
let _e2146 = phi_10768_;
let _e2148 = phi_10763_;
let _e2150 = phi_10757_;
let _e2154 = given.uOwn[0i];
let _e2155 = (_e2154 == 0f);
phi_5016_ = _e2155;
if _e2155 {
let _e2158 = given.uOwn[5i];
phi_5016_ = (_e2158 == 0f);
}
let _e2161 = phi_5016_;
if _e2161 {
let _e2162 = q_26;
param_254 = _e2162;
let _e2163 = spCut0_f((&param_254));
phi_10760_ = _e2163;
} else {
if false {
let _e2164 = q_26;
param_255 = _e2164;
let _e2165 = spCut0_f((&param_255));
phi_10759_ = _e2165;
} else {
let _e2167 = q_26[0u];
let _e2168 = spFin;
let _e2171 = q_26[1u];
param_256 = vec2<f32>((_e2167 * _e2168), _e2171);
let _e2173 = spCut0_f((&param_256));
let _e2174 = spFin;
phi_10759_ = (_e2173 / max(_e2174, 1f));
}
let _e2178 = phi_10759_;
param_257 = 0f;
let _e2179 = q_26;
param_258 = _e2179;
param_259 = _e2178;
let _e2180 = spElse_f((&param_257), (&param_258), (&param_259));
phi_10760_ = _e2180;
}
let _e2182 = phi_10760_;
let _e2184 = spWd[0i];
let _e2186 = q_26[0u];
let _e2192 = (_e2148 && (_e2146 < 2.5f));
phi_5069_ = _e2192;
if _e2192 {
let _e2194 = q_26[1u];
phi_5069_ = (_e2194 > -0.05f);
}
let _e2197 = phi_5069_;
phi_10808_ = 1f;
if _e2197 {
phi_10808_ = (1f - smoothstep(-(_e2150), _e2150, min(_e2182, (_e2184 - abs(_e2186)))));
}
let _e2200 = phi_10808_;
let _e2202 = spS[1i];
let _e2204 = spC[1i];
let _e2206 = spZ[1i];
let _e2207 = pos_1[2u];
let _e2210 = pos_1[1u];
let _e2212 = (((_e2207 - _e2206) * _e2202) - (_e2210 * _e2204));
let _e2213 = (0.3f * _e2202);
let _e2214 = L_1[2u];
let _e2216 = L_1[1u];
let _e2218 = ((_e2214 * _e2202) - (_e2216 * _e2204));
let _e2219 = pos_1[0u];
let _e2221 = (_e2212 - (_e2213 * _e2219));
let _e2222 = pos_1[0u];
let _e2224 = (_e2212 + (_e2213 * _e2222));
let _e2225 = L_1[0u];
let _e2227 = (_e2218 - (_e2213 * _e2225));
let _e2228 = L_1[0u];
let _e2230 = (_e2218 + (_e2213 * _e2228));
let _e2237 = min((_e2221 / max(-(_e2227), 0.001f)), (_e2224 / max(-(_e2230), 0.001f)));
let _e2238 = spPen;
let _e2241 = pos_1;
param_260 = _e2202;
param_261 = _e2204;
param_262 = _e2206;
param_263 = (_e2241 + (_e2075 * _e2237));
let _e2244 = spOn_f((&param_260), (&param_261), (&param_262), (&param_263));
q_27 = _e2244;
phi_5183_ = _e2129;
if _e2129 {
phi_5183_ = (min(_e2227, _e2230) > 0f);
}
let _e2250 = phi_5183_;
phi_10800_ = _e2237;
phi_10795_ = (min(_e2221, _e2224) > 0.004f);
phi_10789_ = (0.006f + (_e2238 * _e2237));
if _e2250 {
param_264 = _e2202;
param_265 = _e2204;
param_266 = _e2206;
let _e2251 = pos_1;
param_267 = _e2251;
param_268 = _e2075;
let _e2252 = spHit_f((&param_264), (&param_265), (&param_266), (&param_267), (&param_268));
let _e2253 = spPen;
let _e2257 = pos_1;
param_269 = _e2202;
param_270 = _e2204;
param_271 = _e2206;
param_272 = (_e2257 + (_e2075 * _e2252));
let _e2260 = spOn_f((&param_269), (&param_270), (&param_271), (&param_272));
q_27 = _e2260;
phi_10800_ = _e2252;
phi_10795_ = (_e2252 > 0.012f);
phi_10789_ = (0.006f + (_e2253 * max(_e2252, 0f)));
}
let _e2263 = phi_10800_;
let _e2265 = phi_10795_;
let _e2267 = phi_10789_;
phi_5229_ = _e2155;
if _e2155 {
let _e2271 = given.uOwn[5i];
phi_5229_ = (_e2271 == 0f);
}
let _e2274 = phi_5229_;
if _e2274 {
let _e2275 = q_27;
param_273 = _e2275;
let _e2276 = spCut1_f((&param_273));
phi_10792_ = _e2276;
} else {
if false {
let _e2277 = q_27;
param_274 = _e2277;
let _e2278 = spCut1_f((&param_274));
phi_10791_ = _e2278;
} else {
let _e2280 = q_27[0u];
let _e2281 = spFin;
let _e2284 = q_27[1u];
param_275 = vec2<f32>((_e2280 * _e2281), _e2284);
let _e2286 = spCut1_f((&param_275));
let _e2287 = spFin;
phi_10791_ = (_e2286 / max(_e2287, 1f));
}
let _e2291 = phi_10791_;
param_276 = 1f;
let _e2292 = q_27;
param_277 = _e2292;
param_278 = _e2291;
let _e2293 = spElse_f((&param_276), (&param_277), (&param_278));
phi_10792_ = _e2293;
}
let _e2295 = phi_10792_;
let _e2297 = spWd[1i];
let _e2299 = q_27[0u];
let _e2305 = (_e2265 && (_e2263 < 2.5f));
phi_5280_ = _e2305;
if _e2305 {
let _e2307 = q_27[1u];
phi_5280_ = (_e2307 > -0.05f);
}
let _e2310 = phi_5280_;
phi_10829_ = _e2200;
if _e2310 {
phi_10829_ = (_e2200 * (1f - smoothstep(-(_e2267), _e2267, min(_e2295, (_e2297 - abs(_e2299))))));
}
let _e2314 = phi_10829_;
let _e2316 = spS[2i];
let _e2318 = spC[2i];
let _e2320 = spZ[2i];
let _e2321 = pos_1[2u];
let _e2324 = pos_1[1u];
let _e2326 = (((_e2321 - _e2320) * _e2316) - (_e2324 * _e2318));
let _e2327 = (0.3f * _e2316);
let _e2328 = L_1[2u];
let _e2330 = L_1[1u];
let _e2332 = ((_e2328 * _e2316) - (_e2330 * _e2318));
let _e2333 = pos_1[0u];
let _e2335 = (_e2326 - (_e2327 * _e2333));
let _e2336 = pos_1[0u];
let _e2338 = (_e2326 + (_e2327 * _e2336));
let _e2339 = L_1[0u];
let _e2341 = (_e2332 - (_e2327 * _e2339));
let _e2342 = L_1[0u];
let _e2344 = (_e2332 + (_e2327 * _e2342));
let _e2351 = min((_e2335 / max(-(_e2341), 0.001f)), (_e2338 / max(-(_e2344), 0.001f)));
let _e2352 = spPen;
let _e2355 = pos_1;
param_279 = _e2316;
param_280 = _e2318;
param_281 = _e2320;
param_282 = (_e2355 + (_e2075 * _e2351));
let _e2358 = spOn_f((&param_279), (&param_280), (&param_281), (&param_282));
q_28 = _e2358;
phi_5394_ = _e2129;
if _e2129 {
phi_5394_ = (min(_e2341, _e2344) > 0f);
}
let _e2364 = phi_5394_;
phi_10821_ = _e2351;
phi_10816_ = (min(_e2335, _e2338) > 0.004f);
phi_10810_ = (0.006f + (_e2352 * _e2351));
if _e2364 {
param_283 = _e2316;
param_284 = _e2318;
param_285 = _e2320;
let _e2365 = pos_1;
param_286 = _e2365;
param_287 = _e2075;
let _e2366 = spHit_f((&param_283), (&param_284), (&param_285), (&param_286), (&param_287));
let _e2367 = spPen;
let _e2371 = pos_1;
param_288 = _e2316;
param_289 = _e2318;
param_290 = _e2320;
param_291 = (_e2371 + (_e2075 * _e2366));
let _e2374 = spOn_f((&param_288), (&param_289), (&param_290), (&param_291));
q_28 = _e2374;
phi_10821_ = _e2366;
phi_10816_ = (_e2366 > 0.012f);
phi_10810_ = (0.006f + (_e2367 * max(_e2366, 0f)));
}
let _e2377 = phi_10821_;
let _e2379 = phi_10816_;
let _e2381 = phi_10810_;
phi_5440_ = _e2155;
if _e2155 {
let _e2385 = given.uOwn[5i];
phi_5440_ = (_e2385 == 0f);
}
let _e2388 = phi_5440_;
if _e2388 {
let _e2389 = q_28;
param_292 = _e2389;
let _e2390 = spCut2_f((&param_292));
phi_10813_ = _e2390;
} else {
if false {
let _e2391 = q_28;
param_293 = _e2391;
let _e2392 = spCut2_f((&param_293));
phi_10812_ = _e2392;
} else {
let _e2394 = q_28[0u];
let _e2395 = spFin;
let _e2398 = q_28[1u];
param_294 = vec2<f32>((_e2394 * _e2395), _e2398);
let _e2400 = spCut2_f((&param_294));
let _e2401 = spFin;
phi_10812_ = (_e2400 / max(_e2401, 1f));
}
let _e2405 = phi_10812_;
param_295 = 2f;
let _e2406 = q_28;
param_296 = _e2406;
param_297 = _e2405;
let _e2407 = spElse_f((&param_295), (&param_296), (&param_297));
phi_10813_ = _e2407;
}
let _e2409 = phi_10813_;
let _e2411 = spWd[2i];
let _e2413 = q_28[0u];
let _e2419 = (_e2379 && (_e2377 < 2.5f));
phi_5491_ = _e2419;
if _e2419 {
let _e2421 = q_28[1u];
phi_5491_ = (_e2421 > -0.05f);
}
let _e2424 = phi_5491_;
phi_10850_ = _e2314;
if _e2424 {
phi_10850_ = (_e2314 * (1f - smoothstep(-(_e2381), _e2381, min(_e2409, (_e2411 - abs(_e2413))))));
}
let _e2428 = phi_10850_;
let _e2430 = spS[3i];
let _e2432 = spC[3i];
let _e2434 = spZ[3i];
let _e2435 = pos_1[2u];
let _e2438 = pos_1[1u];
let _e2440 = (((_e2435 - _e2434) * _e2430) - (_e2438 * _e2432));
let _e2441 = (0.3f * _e2430);
let _e2442 = L_1[2u];
let _e2444 = L_1[1u];
let _e2446 = ((_e2442 * _e2430) - (_e2444 * _e2432));
let _e2447 = pos_1[0u];
let _e2449 = (_e2440 - (_e2441 * _e2447));
let _e2450 = pos_1[0u];
let _e2452 = (_e2440 + (_e2441 * _e2450));
let _e2453 = L_1[0u];
let _e2455 = (_e2446 - (_e2441 * _e2453));
let _e2456 = L_1[0u];
let _e2458 = (_e2446 + (_e2441 * _e2456));
let _e2465 = min((_e2449 / max(-(_e2455), 0.001f)), (_e2452 / max(-(_e2458), 0.001f)));
let _e2466 = spPen;
let _e2469 = pos_1;
param_298 = _e2430;
param_299 = _e2432;
param_300 = _e2434;
param_301 = (_e2469 + (_e2075 * _e2465));
let _e2472 = spOn_f((&param_298), (&param_299), (&param_300), (&param_301));
q_29 = _e2472;
phi_5605_ = _e2129;
if _e2129 {
phi_5605_ = (min(_e2455, _e2458) > 0f);
}
let _e2478 = phi_5605_;
phi_10842_ = _e2465;
phi_10837_ = (min(_e2449, _e2452) > 0.004f);
phi_10831_ = (0.006f + (_e2466 * _e2465));
if _e2478 {
param_302 = _e2430;
param_303 = _e2432;
param_304 = _e2434;
let _e2479 = pos_1;
param_305 = _e2479;
param_306 = _e2075;
let _e2480 = spHit_f((&param_302), (&param_303), (&param_304), (&param_305), (&param_306));
let _e2481 = spPen;
let _e2485 = pos_1;
param_307 = _e2430;
param_308 = _e2432;
param_309 = _e2434;
param_310 = (_e2485 + (_e2075 * _e2480));
let _e2488 = spOn_f((&param_307), (&param_308), (&param_309), (&param_310));
q_29 = _e2488;
phi_10842_ = _e2480;
phi_10837_ = (_e2480 > 0.012f);
phi_10831_ = (0.006f + (_e2481 * max(_e2480, 0f)));
}
let _e2491 = phi_10842_;
let _e2493 = phi_10837_;
let _e2495 = phi_10831_;
phi_5651_ = _e2155;
if _e2155 {
let _e2499 = given.uOwn[5i];
phi_5651_ = (_e2499 == 0f);
}
let _e2502 = phi_5651_;
if _e2502 {
let _e2503 = q_29;
param_311 = _e2503;
let _e2504 = spCut3_f((&param_311));
phi_10834_ = _e2504;
} else {
if false {
let _e2505 = q_29;
param_312 = _e2505;
let _e2506 = spCut3_f((&param_312));
phi_10833_ = _e2506;
} else {
let _e2508 = q_29[0u];
let _e2509 = spFin;
let _e2512 = q_29[1u];
param_313 = vec2<f32>((_e2508 * _e2509), _e2512);
let _e2514 = spCut3_f((&param_313));
let _e2515 = spFin;
phi_10833_ = (_e2514 / max(_e2515, 1f));
}
let _e2519 = phi_10833_;
param_314 = 3f;
let _e2520 = q_29;
param_315 = _e2520;
param_316 = _e2519;
let _e2521 = spElse_f((&param_314), (&param_315), (&param_316));
phi_10834_ = _e2521;
}
let _e2523 = phi_10834_;
let _e2525 = spWd[3i];
let _e2527 = q_29[0u];
let _e2533 = (_e2493 && (_e2491 < 2.5f));
phi_5702_ = _e2533;
if _e2533 {
let _e2535 = q_29[1u];
phi_5702_ = (_e2535 > -0.05f);
}
let _e2538 = phi_5702_;
phi_10871_ = _e2428;
if _e2538 {
phi_10871_ = (_e2428 * (1f - smoothstep(-(_e2495), _e2495, min(_e2523, (_e2525 - abs(_e2527))))));
}
let _e2542 = phi_10871_;
let _e2544 = spS[4i];
let _e2546 = spC[4i];
let _e2548 = spZ[4i];
let _e2549 = pos_1[2u];
let _e2552 = pos_1[1u];
let _e2554 = (((_e2549 - _e2548) * _e2544) - (_e2552 * _e2546));
let _e2555 = (0.3f * _e2544);
let _e2556 = L_1[2u];
let _e2558 = L_1[1u];
let _e2560 = ((_e2556 * _e2544) - (_e2558 * _e2546));
let _e2561 = pos_1[0u];
let _e2563 = (_e2554 - (_e2555 * _e2561));
let _e2564 = pos_1[0u];
let _e2566 = (_e2554 + (_e2555 * _e2564));
let _e2567 = L_1[0u];
let _e2569 = (_e2560 - (_e2555 * _e2567));
let _e2570 = L_1[0u];
let _e2572 = (_e2560 + (_e2555 * _e2570));
let _e2579 = min((_e2563 / max(-(_e2569), 0.001f)), (_e2566 / max(-(_e2572), 0.001f)));
let _e2580 = spPen;
let _e2583 = pos_1;
param_317 = _e2544;
param_318 = _e2546;
param_319 = _e2548;
param_320 = (_e2583 + (_e2075 * _e2579));
let _e2586 = spOn_f((&param_317), (&param_318), (&param_319), (&param_320));
q_30 = _e2586;
phi_5816_ = _e2129;
if _e2129 {
phi_5816_ = (min(_e2569, _e2572) > 0f);
}
let _e2592 = phi_5816_;
phi_10863_ = _e2579;
phi_10858_ = (min(_e2563, _e2566) > 0.004f);
phi_10852_ = (0.006f + (_e2580 * _e2579));
if _e2592 {
param_321 = _e2544;
param_322 = _e2546;
param_323 = _e2548;
let _e2593 = pos_1;
param_324 = _e2593;
param_325 = _e2075;
let _e2594 = spHit_f((&param_321), (&param_322), (&param_323), (&param_324), (&param_325));
let _e2595 = spPen;
let _e2599 = pos_1;
param_326 = _e2544;
param_327 = _e2546;
param_328 = _e2548;
param_329 = (_e2599 + (_e2075 * _e2594));
let _e2602 = spOn_f((&param_326), (&param_327), (&param_328), (&param_329));
q_30 = _e2602;
phi_10863_ = _e2594;
phi_10858_ = (_e2594 > 0.012f);
phi_10852_ = (0.006f + (_e2595 * max(_e2594, 0f)));
}
let _e2605 = phi_10863_;
let _e2607 = phi_10858_;
let _e2609 = phi_10852_;
phi_5862_ = _e2155;
if _e2155 {
let _e2613 = given.uOwn[5i];
phi_5862_ = (_e2613 == 0f);
}
let _e2616 = phi_5862_;
if _e2616 {
let _e2617 = q_30;
param_330 = _e2617;
let _e2618 = spCut4_f((&param_330));
phi_10855_ = _e2618;
} else {
if false {
let _e2619 = q_30;
param_331 = _e2619;
let _e2620 = spCut4_f((&param_331));
phi_10854_ = _e2620;
} else {
let _e2622 = q_30[0u];
let _e2623 = spFin;
let _e2626 = q_30[1u];
param_332 = vec2<f32>((_e2622 * _e2623), _e2626);
let _e2628 = spCut4_f((&param_332));
let _e2629 = spFin;
phi_10854_ = (_e2628 / max(_e2629, 1f));
}
let _e2633 = phi_10854_;
param_333 = 4f;
let _e2634 = q_30;
param_334 = _e2634;
param_335 = _e2633;
let _e2635 = spElse_f((&param_333), (&param_334), (&param_335));
phi_10855_ = _e2635;
}
let _e2637 = phi_10855_;
let _e2639 = spWd[4i];
let _e2641 = q_30[0u];
let _e2647 = (_e2607 && (_e2605 < 2.5f));
phi_5913_ = _e2647;
if _e2647 {
let _e2649 = q_30[1u];
phi_5913_ = (_e2649 > -0.05f);
}
let _e2652 = phi_5913_;
phi_10892_ = _e2542;
if _e2652 {
phi_10892_ = (_e2542 * (1f - smoothstep(-(_e2609), _e2609, min(_e2637, (_e2639 - abs(_e2641))))));
}
let _e2656 = phi_10892_;
let _e2658 = spS[5i];
let _e2660 = spC[5i];
let _e2662 = spZ[5i];
let _e2663 = pos_1[2u];
let _e2666 = pos_1[1u];
let _e2668 = (((_e2663 - _e2662) * _e2658) - (_e2666 * _e2660));
let _e2669 = (0.3f * _e2658);
let _e2670 = L_1[2u];
let _e2672 = L_1[1u];
let _e2674 = ((_e2670 * _e2658) - (_e2672 * _e2660));
let _e2675 = pos_1[0u];
let _e2677 = (_e2668 - (_e2669 * _e2675));
let _e2678 = pos_1[0u];
let _e2680 = (_e2668 + (_e2669 * _e2678));
let _e2681 = L_1[0u];
let _e2683 = (_e2674 - (_e2669 * _e2681));
let _e2684 = L_1[0u];
let _e2686 = (_e2674 + (_e2669 * _e2684));
let _e2693 = min((_e2677 / max(-(_e2683), 0.001f)), (_e2680 / max(-(_e2686), 0.001f)));
let _e2694 = spPen;
let _e2697 = pos_1;
param_336 = _e2658;
param_337 = _e2660;
param_338 = _e2662;
param_339 = (_e2697 + (_e2075 * _e2693));
let _e2700 = spOn_f((&param_336), (&param_337), (&param_338), (&param_339));
q_31 = _e2700;
phi_6027_ = _e2129;
if _e2129 {
phi_6027_ = (min(_e2683, _e2686) > 0f);
}
let _e2706 = phi_6027_;
phi_10884_ = _e2693;
phi_10879_ = (min(_e2677, _e2680) > 0.004f);
phi_10873_ = (0.006f + (_e2694 * _e2693));
if _e2706 {
param_340 = _e2658;
param_341 = _e2660;
param_342 = _e2662;
let _e2707 = pos_1;
param_343 = _e2707;
param_344 = _e2075;
let _e2708 = spHit_f((&param_340), (&param_341), (&param_342), (&param_343), (&param_344));
let _e2709 = spPen;
let _e2713 = pos_1;
param_345 = _e2658;
param_346 = _e2660;
param_347 = _e2662;
param_348 = (_e2713 + (_e2075 * _e2708));
let _e2716 = spOn_f((&param_345), (&param_346), (&param_347), (&param_348));
q_31 = _e2716;
phi_10884_ = _e2708;
phi_10879_ = (_e2708 > 0.012f);
phi_10873_ = (0.006f + (_e2709 * max(_e2708, 0f)));
}
let _e2719 = phi_10884_;
let _e2721 = phi_10879_;
let _e2723 = phi_10873_;
phi_6073_ = _e2155;
if _e2155 {
let _e2727 = given.uOwn[5i];
phi_6073_ = (_e2727 == 0f);
}
let _e2730 = phi_6073_;
if _e2730 {
let _e2731 = q_31;
param_349 = _e2731;
let _e2732 = spCut5_f((&param_349));
phi_10876_ = _e2732;
} else {
if true {
let _e2733 = q_31;
param_350 = _e2733;
let _e2734 = spCut5_f((&param_350));
phi_10875_ = _e2734;
} else {
let _e2736 = q_31[0u];
let _e2737 = spFin;
let _e2740 = q_31[1u];
param_351 = vec2<f32>((_e2736 * _e2737), _e2740);
let _e2742 = spCut5_f((&param_351));
let _e2743 = spFin;
phi_10875_ = (_e2742 / max(_e2743, 1f));
}
let _e2747 = phi_10875_;
param_352 = 5f;
let _e2748 = q_31;
param_353 = _e2748;
param_354 = _e2747;
let _e2749 = spElse_f((&param_352), (&param_353), (&param_354));
phi_10876_ = _e2749;
}
let _e2751 = phi_10876_;
let _e2753 = spWd[5i];
let _e2755 = q_31[0u];
let _e2761 = (_e2721 && (_e2719 < 2.5f));
phi_6124_ = _e2761;
if _e2761 {
let _e2763 = q_31[1u];
phi_6124_ = (_e2763 > -0.05f);
}
let _e2766 = phi_6124_;
phi_10894_ = _e2656;
if _e2766 {
phi_10894_ = (_e2656 * (1f - smoothstep(-(_e2723), _e2723, min(_e2751, (_e2753 - abs(_e2755))))));
}
let _e2770 = phi_10894_;
let _e2771 = (_e1844 == 7i);
if _e2771 {
phi_10895_ = 1f;
} else {
let _e2772 = spXB;
let _e2774 = pos_1[2u];
let _e2778 = pos_1;
param_355 = _e2778.xy;
param_356 = _e2075.xy;
param_357 = min(_e2772, 1.06f);
param_358 = (1.18f - abs((_e2774 - 0.44f)));
let _e2781 = spShut_f((&param_355), (&param_356), (&param_357), (&param_358));
phi_10895_ = (_e2770 * _e2781);
}
let _e2784 = phi_10895_;
if _e2771 {
phi_11064_ = 0.5f;
} else {
if _e2129 {
phi_10950_ = mix(0.12f, (0.62f * (0.35f + (0.65f * _e2784))), _e2128);
} else {
phi_10950_ = 0.12f;
}
let _e2791 = phi_10950_;
phi_11064_ = _e2791;
}
let _e2793 = phi_11064_;
let _e2794 = pos_1;
param_359 = _e2794;
param_360 = _e2060;
param_361 = _e2058;
param_362 = _e2056;
param_363 = dot(_e2060, _e2075);
param_364 = _e2784;
param_365 = _e2793;
let _e2795 = spLit_f((&param_359), (&param_360), (&param_361), (&param_362), (&param_363), (&param_364), (&param_365));
let _e2796 = (_e2795 + _e2071);
let _e2799 = given.uOwn[7i];
phi_11228_ = _e2796;
if (_e2799 < 0f) {
let _e2801 = spHz;
let _e2803 = pos_1[2u];
let _e2810 = pos_1[1u];
phi_11228_ = mix(_e2796, _e2801, vec3(((-(_e2799) * (1f - exp((-1.5f * max((_e2803 + 0.62f), 0f))))) * (1f - (0.35f * clamp((_e2810 * 1.2f), 0f, 1f))))));
}
let _e2819 = phi_11228_;
if (_e1844 == 8i) {
let _e2822 = (*under);
phi_11360_ = mix(_e2822, _e2819, vec3(_e864));
} else {
phi_11360_ = _e2819;
}
let _e2826 = phi_11360_;
let _e2831 = l2_;
l1_ = _e2831;
l2_ = vec4<f32>(10000f, 0f, 0f, 8f);
local = (_e1828 + (_e2826 * (_e1830 * _e2054)));
local_1 = (_e1830 * (1f - _e2054));
continue;
} else {
break;
}
continuing {
let _e3823 = local;
phi_10359_ = _e3823;
let _e3826 = local_1;
phi_10356_ = _e3826;
phi_10355_ = (_e1832 + 1i);
}
}
let _e3910 = local_2;
phi_10357_ = _e3910;
}
let _e2834 = phi_10357_;
let _e2836 = ids[0u];
let _e2838 = ts[0u];
let _e2839 = (*card);
phi_10362_ = vec3<f32>(0f, 0f, 0f);
if _e2839 {
phi_10368_ = _e2838;
phi_10366_ = _e2836;
phi_10364_ = vec3<f32>(0f, 0f, 0f);
phi_10361_ = 0f;
phi_10360_ = 0i;
loop {
let _e2841 = phi_10368_;
let _e2843 = phi_10366_;
let _e2845 = phi_10364_;
let _e2847 = phi_10361_;
let _e2849 = phi_10360_;
local_7 = _e2845;
let _e2852 = ((_e2849 < 2i) && (_e2847 < 0.9f));
phi_6284_ = _e2852;
if _e2852 {
let _e2854 = (*card);
phi_6284_ = ((_e2849 == 0i) || _e2854);
}
let _e2857 = phi_6284_;
if _e2857 {
let _e2858 = (_e2843 - 10f);
let _e2861 = i32(clamp((_e2858 * 0.33333334f), 0f, 4f));
let _e2862 = (_e2843 > 1.5f);
let _e2863 = (_e2843 < 4.5f);
let _e2865 = select(0f, 1f, (_e2862 && _e2863));
let _e2866 = spPa;
let _e2867 = (*ro_2);
let _e2868 = (*rd_2);
let _e2870 = (_e2867 + (_e2868 * _e2841));
pos_2 = _e2870;
param_366 = _e2870;
let _e2871 = spTo_f((&param_366));
q_32 = _e2871;
let _e2872 = spPx;
let _e2873 = (_e2841 * _e2872);
if (_e2843 > 9.5f) {
phi_10369_ = (_e2858 - (floor((_e2858 / 3f)) * 3f));
} else {
phi_10369_ = -1f;
}
let _e2880 = phi_10369_;
let _e2882 = spTw[_e2861];
T_1 = _e2882;
let _e2884 = spI[_e2861];
I = _e2884;
let _e2886 = I[3u];
let _e2888 = I[3u];
S = vec2<f32>(floor(_e2886), fract(_e2888));
let _e2893 = S[0u];
let _e2895 = (_e2882.zw / vec2(_e2893));
size = _e2895;
let _e2896 = _e2871.yz;
let _e2897 = (_e2896 / _e2895);
k_1 = _e2897;
let _e2898 = _e2884.xyz;
let _e2899 = (_e2898 * _e2898);
let _e2901 = spW[1u];
let _e2903 = spW[0u];
let _e2905 = vec3<f32>(0f, _e2901, -(_e2903));
let _e2906 = (_e2843 < 2.5f);
if _e2906 {
let _e2908 = q_32[1u];
phi_10566_ = (1f - (0.5f / (1f + (12f * abs(_e2908)))));
phi_10474_ = vec3<f32>(0f, 1f, 0f);
phi_10404_ = _e1719;
phi_10395_ = vec3<f32>(0f, 0f, 0f);
phi_10385_ = 1f;
} else {
if _e2863 {
let _e2915 = q_32[2u];
phi_10567_ = (1f - (0.45f / (1f + (9f * abs(_e2915)))));
phi_10476_ = _e2905;
phi_10405_ = _e2866;
phi_10397_ = vec3<f32>(0f, 0f, 0f);
phi_10387_ = 1f;
} else {
if (_e2843 < 5.5f) {
phi_10568_ = 1f;
phi_10477_ = vec3<f32>(-0.42f, 0.9f, -0.1f);
phi_10407_ = vec3<f32>(0.97f, 0.97f, 0.97f);
phi_10398_ = vec3<f32>(0f, 0f, 0f);
phi_10388_ = 1f;
} else {
if ((_e2880 > -0.5f) && (_e2880 < 0.5f)) {
let _e2926 = q_32[0u];
let _e2928 = T_1[0u];
let _e2930 = T_1[1u];
param_367 = _e2897;
let _e2936 = S[0u];
param_368 = _e2936;
param_369 = _e2895;
let _e2937 = spIn_f((&param_367), (&param_368), (&param_369));
let _e2940 = smoothstep(-(_e2873), _e2873, (0.018f - _e2937));
let _e2950 = S[1u];
let _e2954 = given.uCue;
let _e2961 = q_32[2u];
let _e2964 = T_1[3u];
phi_10570_ = mix((0.45f + (0.5f / (1f + (16f * abs(_e2937))))), 2f, _e2940);
phi_10478_ = vec3<f32>(select(-1f, 1f, (_e2926 > (0.5f * (_e2928 + _e2930)))), 0f, 0f);
phi_10408_ = mix(vec3<f32>(0.85f, 0.85f, 0.85f), vec3<f32>(0.97f, 0.97f, 0.97f), vec3(_e2940));
phi_10399_ = (((_e2899 * ((0.08f + (0.4f * _e2950)) + (0.3f * _e2954))) * (1f - _e2940)) * (0.3f + ((0.7f * _e2961) / _e2964)));
phi_10389_ = _e2940;
} else {
if ((_e2880 > 0.5f) && (_e2880 < 1.5f)) {
let _e2972 = T_1[1u];
let _e2974 = T_1[0u];
let _e2979 = T_1[1u];
let _e2980 = T_1[0u];
let _e2982 = ((_e2979 - _e2980) / max(floor(((_e2972 - _e2974) * 10f)), 1f));
let _e2984 = k_1[1u];
let _e2987 = size[1u];
let _e2988 = (fract(_e2984) * _e2987);
let _e2989 = size[1u];
let _e2990 = (0.24f * _e2989);
let _e2992 = q_32[0u];
let _e2993 = T_1[0u];
let _e2999 = size[1u];
w_3 = vec2<f32>(((fract(((_e2992 - _e2993) / _e2982)) - 0.5f) * _e2982), (_e2988 - (0.45f * _e2999)));
let _e3004 = w_3[1u];
if (_e3004 > 0f) {
let _e3007 = w_3[0u];
let _e3008 = w_3[0u];
let _e3014 = w_3[1u];
w_3[1u] = (_e3014 + (0.02f - sqrt(max((0.0004f - (_e3007 * _e3008)), 0f))));
}
let _e3017 = w_3[0u];
let _e3020 = w_3[1u];
let _e3024 = w_3[0u];
let _e3028 = w_3[1u];
let _e3037 = S[0u];
let _e3039 = (clamp((0.5f + (min(min((0.02f - abs(_e3017)), (_e2990 - abs(_e3020))), min((0.02f - abs((_e3024 - 0.008f))), (_e2990 - abs((_e3028 + 0.01f))))) / _e2873)), 0f, 1f) * step(_e3037, 4.5f));
let _e3045 = S[1u];
let _e3049 = given.uKeys;
let _e3051 = given.uCue;
let _e3056 = ((_e2899 * ((0.12f + (0.6f * _e3045)) + (0.3f * max(_e3049, _e3051)))) * _e3039);
let _e3059 = given.uOwn[4i];
phi_10401_ = _e3056;
if (_e3059 > 0f) {
let _e3063 = S[1u];
phi_10401_ = (_e3056 + (((mix(_e2899, vec3<f32>(1f, 0.72f, 0.4f), vec3<f32>(0.45f, 0.45f, 0.45f)) * _e3059) * (0.7f + (1.6f * _e3063))) * _e3039));
}
let _e3070 = phi_10401_;
phi_10571_ = mix(mix(0.6f, 1f, smoothstep(0f, 0.2f, _e2988)), 0.25f, _e3039);
phi_10479_ = _e2905;
phi_10400_ = _e3070;
phi_10390_ = (1f - _e3039);
} else {
phi_10573_ = 1f;
if (_e2880 > 1.5f) {
let _e3073 = k_1[0u];
phi_10573_ = mix(0.65f, 1f, fract((_e3073 + 0.001f)));
}
let _e3078 = phi_10573_;
phi_10571_ = _e3078;
phi_10479_ = vec3<f32>(0f, 1f, 0f);
phi_10400_ = vec3<f32>(0f, 0f, 0f);
phi_10390_ = 1f;
}
let _e3080 = phi_10571_;
let _e3082 = phi_10479_;
let _e3084 = phi_10400_;
let _e3086 = phi_10390_;
phi_10570_ = _e3080;
phi_10478_ = _e3082;
phi_10408_ = _e2866;
phi_10399_ = _e3084;
phi_10389_ = _e3086;
}
let _e3088 = phi_10570_;
let _e3090 = phi_10478_;
let _e3092 = phi_10408_;
let _e3094 = phi_10399_;
let _e3096 = phi_10389_;
phi_10568_ = _e3088;
phi_10477_ = _e3090;
phi_10407_ = _e3092;
phi_10398_ = _e3094;
phi_10388_ = _e3096;
}
let _e3098 = phi_10568_;
let _e3100 = phi_10477_;
let _e3102 = phi_10407_;
let _e3104 = phi_10398_;
let _e3106 = phi_10388_;
phi_10567_ = _e3098;
phi_10476_ = _e3100;
phi_10405_ = _e3102;
phi_10397_ = _e3104;
phi_10387_ = _e3106;
}
let _e3108 = phi_10567_;
let _e3110 = phi_10476_;
let _e3112 = phi_10405_;
let _e3114 = phi_10397_;
let _e3116 = phi_10387_;
phi_10566_ = _e3108;
phi_10474_ = _e3110;
phi_10404_ = _e3112;
phi_10395_ = _e3114;
phi_10385_ = _e3116;
}
let _e3118 = phi_10566_;
let _e3120 = phi_10474_;
let _e3122 = phi_10404_;
let _e3124 = phi_10395_;
let _e3126 = phi_10385_;
let _e3128 = (_e2880 > -0.5f);
phi_10602_ = _e3124;
if ((_e2861 == 0i) && _e3128) {
let _e3131 = given.uHits;
let _e3134 = given.uEnergy;
if (_e2880 > 1.5f) {
phi_10393_ = 0.25f;
} else {
phi_10393_ = (0.7f - (0.6f * _e3126));
}
let _e3141 = phi_10393_;
phi_10602_ = (_e3124 + (((_e2899 * _e3131) * (0.3f + _e3134)) * _e3141));
}
let _e3145 = phi_10602_;
let _e3147 = spI[0i];
let _e3150 = given.uHits;
let _e3160 = (_e3122 * mix(vec3<f32>(1f, 1f, 1f), _e3147.xyz, vec3(((_e3150 * _e2865) * clamp((1.7f - (2.1f * length((_e2871 - vec3<f32>(-0.09f, 0.5f, 0f))))), 0f, 1f)))));
let _e3163 = given.uOwn[2i];
let _e3164 = (_e3163 < 0f);
phi_10424_ = _e3160;
if ((_e3164 && (_e2843 > 4.5f)) && (_e2843 < 5.5f)) {
let _e3169 = spPa;
phi_10424_ = mix(_e3160, ((_e3169 * 2f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(-(_e3163)));
}
let _e3176 = phi_10424_;
phi_10428_ = _e3176;
if (_e3164 && _e3128) {
phi_10428_ = mix(_e3176, ((_e2899 * 0.9f) * _e3126), vec3((-0.7f * _e3163)));
}
let _e3184 = phi_10428_;
phi_10455_ = _e3184;
if ((_e3163 > 0f) && _e3128) {
if ((_e2880 > 0.5f) && (_e2880 < 1.5f)) {
phi_10430_ = (1f - (0.9f * (1f - _e3126)));
} else {
phi_10430_ = 0.95f;
}
let _e3194 = phi_10430_;
phi_10455_ = mix(_e3184, (_e2899 * _e3194), vec3(_e3163));
}
let _e3199 = phi_10455_;
let _e3202 = given.uOwn[7i];
phi_10518_ = _e3199;
if (((_e3202 > 0f) && _e2862) && (_e2843 != 6f)) {
if _e2906 {
phi_10437_ = _e2871.xy;
} else {
if ((_e2880 > 1.5f) || _e2863) {
let _e3211 = q_32[0u];
if _e2863 {
let _e3213 = q_32[2u];
phi_10435_ = _e3213;
} else {
let _e3215 = q_32[1u];
phi_10435_ = _e3215;
}
let _e3217 = phi_10435_;
phi_10436_ = vec2<f32>(_e3211, _e3217);
} else {
let _e3220 = q_32[0u];
let _e3222 = q_32[1u];
let _e3225 = q_32[2u];
phi_10436_ = vec2<f32>((_e3220 + _e3222), _e3225);
}
let _e3228 = phi_10436_;
phi_10437_ = _e3228;
}
let _e3230 = phi_10437_;
u = _e3230;
let _e3231 = (_e2873 * 40f);
if _e3128 {
let _e3232 = f32(_e2861);
phi_10438_ = (_e3232 - (floor((_e3232 / 2f)) * 2f));
} else {
phi_10438_ = 2f;
}
let _e3238 = phi_10438_;
if (_e3238 < 0.5f) {
let _e3241 = u[0u];
phi_10440_ = sin((_e3241 * 110f));
} else {
if (_e3238 < 1.5f) {
let _e3246 = u[0u];
let _e3248 = u[1u];
phi_10439_ = sin(((_e3246 + _e3248) * 90f));
} else {
phi_10439_ = (6f * (0.3f - length((fract((_e3230 * 13f)) - vec2<f32>(0.5f, 0.5f)))));
}
let _e3259 = phi_10439_;
phi_10440_ = _e3259;
}
let _e3261 = phi_10440_;
if _e3128 {
phi_10441_ = (_e2898 * 0.5f);
} else {
let _e3264 = spI[4i];
phi_10441_ = mix(vec3<f32>(0.8f, 0.8f, 0.8f), _e3264.xyz, vec3<f32>(0.7f, 0.7f, 0.7f));
}
let _e3268 = phi_10441_;
phi_10518_ = (_e3199 * mix(vec3<f32>(1f, 1f, 1f), _e3268, vec3((((_e3202 * smoothstep((-0.3f - _e3231), (0.3f + _e3231), _e3261)) * _e3126) * clamp((1.4f - _e3231), 0f, 1f)))));
}
let _e3281 = phi_10518_;
let _e3282 = (_e2843 == 6f);
phi_10468_ = _e3120;
if _e3282 {
let _e3283 = (*ln);
let _e3284 = (*rd_2);
if (dot(_e3283, _e3284) > 0f) {
let _e3287 = (*ln);
phi_10467_ = -(_e3287);
} else {
let _e3289 = (*ln);
phi_10467_ = _e3289;
}
let _e3291 = phi_10467_;
phi_10468_ = _e3291;
}
let _e3293 = phi_10468_;
let _e3294 = spL;
let _e3296 = normalize((_e3294 - _e2870));
L_2 = _e3296;
param_370 = (_e2870 + (_e3293 * 0.006f));
let _e3299 = spTo_f((&param_370));
o_3 = _e3299;
param_371 = _e3296;
let _e3300 = spToD_f((&param_371));
d_3 = _e3300;
let _e3302 = d_3[0u];
let _e3304 = (1f / min(_e3302, -0.001f));
let _e3306 = spTw[0i];
U_1 = _e3306;
let _e3308 = spTz[0i];
let _e3310 = U_1[1u];
let _e3312 = o_3[0u];
let _e3315 = max(((_e3310 - _e3312) * _e3304), 0f);
let _e3316 = spPen;
let _e3318 = ((1.3f * _e3316) * _e3315);
let _e3319 = (0.008f + _e3318);
let _e3321 = (_e3299 + (_e3300 * _e3315));
c_10 = _e3321;
param_372 = (_e3321.yz * _e3308.zw);
let _e3327 = spTs[0i][0u];
param_373 = _e3327;
param_374 = _e3308.xy;
let _e3329 = spIn_f((&param_372), (&param_373), (&param_374));
let _e3331 = c_10[1u];
let _e3337 = o_3[0u];
let _e3339 = U_1[0u];
let _e3346 = U_1[0u];
let _e3348 = q_32[0u];
let _e3350 = q_32[0u];
let _e3351 = U_1[1u];
let _e3355 = (_e2896 - _e3306.zw);
let _e3359 = max(vec3<f32>(max((_e3346 - _e3348), (_e3350 - _e3351)), _e3355.x, _e3355.y), vec3<f32>(0f, 0f, 0f));
let _e3363 = max((1f - (12f * dot(_e3359, _e3359))), 0f);
let _e3367 = spI[0i];
if _e3164 {
phi_10520_ = (0.4f + (0.32f * _e3163));
} else {
phi_10520_ = 0.4f;
}
let _e3372 = phi_10520_;
let _e3375 = spTs[0i][1u];
let _e3381 = spTw[1i];
U_2 = _e3381;
let _e3383 = spTz[1i];
let _e3385 = U_2[1u];
let _e3386 = o_3[0u];
let _e3389 = max(((_e3385 - _e3386) * _e3304), 0f);
let _e3390 = spPen;
let _e3392 = ((1.3f * _e3390) * _e3389);
let _e3393 = (0.008f + _e3392);
let _e3395 = (_e3299 + (_e3300 * _e3389));
c_11 = _e3395;
param_375 = (_e3395.yz * _e3383.zw);
let _e3401 = spTs[1i][0u];
param_376 = _e3401;
param_377 = _e3383.xy;
let _e3403 = spIn_f((&param_375), (&param_376), (&param_377));
let _e3405 = c_11[1u];
let _e3411 = o_3[0u];
let _e3413 = U_2[0u];
let _e3421 = U_2[0u];
let _e3422 = q_32[0u];
let _e3424 = q_32[0u];
let _e3425 = U_2[1u];
let _e3429 = (_e2896 - _e3381.zw);
let _e3433 = max(vec3<f32>(max((_e3421 - _e3422), (_e3424 - _e3425)), _e3429.x, _e3429.y), vec3<f32>(0f, 0f, 0f));
let _e3437 = max((1f - (12f * dot(_e3433, _e3433))), 0f);
let _e3442 = spI[1i];
if _e3164 {
phi_10522_ = (0.4f + (0.32f * _e3163));
} else {
phi_10522_ = 0.4f;
}
let _e3447 = phi_10522_;
let _e3450 = spTs[1i][1u];
let _e3456 = spTw[2i];
U_3 = _e3456;
let _e3458 = spTz[2i];
let _e3460 = U_3[1u];
let _e3461 = o_3[0u];
let _e3464 = max(((_e3460 - _e3461) * _e3304), 0f);
let _e3465 = spPen;
let _e3467 = ((1.3f * _e3465) * _e3464);
let _e3468 = (0.008f + _e3467);
let _e3470 = (_e3299 + (_e3300 * _e3464));
c_12 = _e3470;
param_378 = (_e3470.yz * _e3458.zw);
let _e3476 = spTs[2i][0u];
param_379 = _e3476;
param_380 = _e3458.xy;
let _e3478 = spIn_f((&param_378), (&param_379), (&param_380));
let _e3480 = c_12[1u];
let _e3486 = o_3[0u];
let _e3488 = U_3[0u];
let _e3496 = U_3[0u];
let _e3497 = q_32[0u];
let _e3499 = q_32[0u];
let _e3500 = U_3[1u];
let _e3504 = (_e2896 - _e3456.zw);
let _e3508 = max(vec3<f32>(max((_e3496 - _e3497), (_e3499 - _e3500)), _e3504.x, _e3504.y), vec3<f32>(0f, 0f, 0f));
let _e3512 = max((1f - (12f * dot(_e3508, _e3508))), 0f);
let _e3517 = spI[2i];
if _e3164 {
phi_10524_ = (0.4f + (0.32f * _e3163));
} else {
phi_10524_ = 0.4f;
}
let _e3522 = phi_10524_;
let _e3525 = spTs[2i][1u];
let _e3531 = spTw[3i];
U_4 = _e3531;
let _e3533 = spTz[3i];
let _e3535 = U_4[1u];
let _e3536 = o_3[0u];
let _e3539 = max(((_e3535 - _e3536) * _e3304), 0f);
let _e3540 = spPen;
let _e3542 = ((1.3f * _e3540) * _e3539);
let _e3543 = (0.008f + _e3542);
let _e3545 = (_e3299 + (_e3300 * _e3539));
c_13 = _e3545;
param_381 = (_e3545.yz * _e3533.zw);
let _e3551 = spTs[3i][0u];
param_382 = _e3551;
param_383 = _e3533.xy;
let _e3553 = spIn_f((&param_381), (&param_382), (&param_383));
let _e3555 = c_13[1u];
let _e3561 = o_3[0u];
let _e3563 = U_4[0u];
let _e3571 = U_4[0u];
let _e3572 = q_32[0u];
let _e3574 = q_32[0u];
let _e3575 = U_4[1u];
let _e3579 = (_e2896 - _e3531.zw);
let _e3583 = max(vec3<f32>(max((_e3571 - _e3572), (_e3574 - _e3575)), _e3579.x, _e3579.y), vec3<f32>(0f, 0f, 0f));
let _e3587 = max((1f - (12f * dot(_e3583, _e3583))), 0f);
let _e3592 = spI[3i];
if _e3164 {
phi_10526_ = (0.4f + (0.32f * _e3163));
} else {
phi_10526_ = 0.4f;
}
let _e3597 = phi_10526_;
let _e3600 = spTs[3i][1u];
let _e3606 = spTw[4i];
U_5 = _e3606;
let _e3608 = spTz[4i];
let _e3610 = U_5[1u];
let _e3611 = o_3[0u];
let _e3614 = max(((_e3610 - _e3611) * _e3304), 0f);
let _e3615 = spPen;
let _e3617 = ((1.3f * _e3615) * _e3614);
let _e3618 = (0.008f + _e3617);
let _e3620 = (_e3299 + (_e3300 * _e3614));
c_14 = _e3620;
param_384 = (_e3620.yz * _e3608.zw);
let _e3626 = spTs[4i][0u];
param_385 = _e3626;
param_386 = _e3608.xy;
let _e3628 = spIn_f((&param_384), (&param_385), (&param_386));
let _e3630 = c_14[1u];
let _e3636 = o_3[0u];
let _e3638 = U_5[0u];
let _e3646 = U_5[0u];
let _e3647 = q_32[0u];
let _e3649 = q_32[0u];
let _e3650 = U_5[1u];
let _e3654 = (_e2896 - _e3606.zw);
let _e3658 = max(vec3<f32>(max((_e3646 - _e3647), (_e3649 - _e3650)), _e3654.x, _e3654.y), vec3<f32>(0f, 0f, 0f));
let _e3662 = max((1f - (12f * dot(_e3658, _e3658))), 0f);
let _e3667 = spI[4i];
if _e3164 {
phi_10528_ = (0.4f + (0.32f * _e3163));
} else {
phi_10528_ = 0.4f;
}
let _e3672 = phi_10528_;
let _e3675 = spTs[4i][1u];
if _e3282 {
phi_10530_ = 1f;
} else {
let _e3680 = spG;
let _e3682 = pos_2[2u];
let _e3685 = pos_2[1u];
let _e3688 = L_2[2u];
let _e3691 = L_2[1u];
let _e3693 = spXB;
let _e3696 = pos_2[0u];
param_387 = vec2<f32>((_e3680 - _e3682), _e3685);
param_388 = vec2<f32>(-(_e3688), _e3691);
param_389 = 0.95f;
param_390 = (min(_e3693, 1.06f) - abs(_e3696));
let _e3699 = spShut_f((&param_387), (&param_388), (&param_389), (&param_390));
phi_10530_ = ((((((1f - (clamp(((0.5f * min(_e3329, (_e3331 + _e3319))) / _e3319), 0f, 1f) * clamp(((_e3337 - _e3339) / (_e3318 + 0.028f)), 0f, 1f))) * (1f - (clamp(((0.5f * min(_e3403, (_e3405 + _e3393))) / _e3393), 0f, 1f) * clamp(((_e3411 - _e3413) / (_e3392 + 0.028f)), 0f, 1f)))) * (1f - (clamp(((0.5f * min(_e3478, (_e3480 + _e3468))) / _e3468), 0f, 1f) * clamp(((_e3486 - _e3488) / (_e3467 + 0.028f)), 0f, 1f)))) * (1f - (clamp(((0.5f * min(_e3553, (_e3555 + _e3543))) / _e3543), 0f, 1f) * clamp(((_e3561 - _e3563) / (_e3542 + 0.028f)), 0f, 1f)))) * (1f - (clamp(((0.5f * min(_e3628, (_e3630 + _e3618))) / _e3618), 0f, 1f) * clamp(((_e3636 - _e3638) / (_e3617 + 0.028f)), 0f, 1f)))) * _e3699);
}
let _e3702 = phi_10530_;
let _e3703 = dot(_e3293, _e3296);
if (_e3703 > 0f) {
phi_10585_ = (_e3703 * _e3126);
} else {
phi_10585_ = _e3703;
}
let _e3707 = phi_10585_;
if _e3282 {
phi_10588_ = 0.5f;
} else {
phi_10588_ = (0.1f * _e3126);
}
let _e3710 = phi_10588_;
param_391 = _e2870;
param_392 = _e3293;
param_393 = mix(mix(mix(mix(mix(_e3281, _e3367.xyz, vec3(((_e3372 * _e3375) * (_e3363 * ((_e3363 * _e3363) * _e2865))))), _e3442.xyz, vec3(((_e3447 * _e3450) * (_e3437 * ((_e3437 * _e3437) * _e2865))))), _e3517.xyz, vec3(((_e3522 * _e3525) * (_e3512 * ((_e3512 * _e3512) * _e2865))))), _e3592.xyz, vec3(((_e3597 * _e3600) * (_e3587 * ((_e3587 * _e3587) * _e2865))))), _e3667.xyz, vec3(((_e3672 * _e3675) * (_e3662 * ((_e3662 * _e3662) * _e2865)))));
param_394 = _e3118;
param_395 = _e3707;
param_396 = _e3702;
param_397 = _e3710;
let _e3711 = spLit_f((&param_391), (&param_392), (&param_393), (&param_394), (&param_395), (&param_396), (&param_397));
let _e3712 = (_e3711 + _e3145);
phi_10623_ = _e3712;
if (_e3202 < 0f) {
let _e3714 = spHz;
let _e3717 = q_32[2u];
let _e3725 = given.uTime;
let _e3726 = (_e3725 * 0.05f);
param_398 = ((_e2871.xy * 3f) + vec2<f32>((_e3726 - (floor((_e3726 / 64f)) * 64f)), 0f));
let _e3733 = noise_f((&param_398));
phi_10623_ = mix(_e3712, _e3714, vec3(((-(_e3202) * exp((-3.2f * max(_e3717, 0f)))) * (0.75f + (0.25f * _e3733)))));
}
let _e3740 = phi_10623_;
let _e3741 = ids[0u];
let _e3743 = ids[1u];
let _e3747 = select(0.5f, 1f, (abs((_e3741 - _e3743)) < 0.5f));
if (_e2843 < 0.5f) {
let _e3749 = (*under);
phi_10624_ = _e3749;
} else {
phi_10624_ = select(_e3740, _e1743, vec3((_e2843 < 1.5f)));
}
let _e3754 = phi_10624_;
let _e3758 = ids[1u];
let _e3760 = ts[1u];
local_3 = _e3760;
local_4 = _e3758;
local_5 = (_e2845 + (_e3754 * _e3747));
local_6 = (_e2847 + _e3747);
continue;
} else {
break;
}
continuing {
let _e3913 = local_3;
phi_10368_ = _e3913;
let _e3916 = local_4;
phi_10366_ = _e3916;
let _e3919 = local_5;
phi_10364_ = _e3919;
let _e3922 = local_6;
phi_10361_ = _e3922;
phi_10360_ = (_e2849 + 1i);
}
}
let _e3980 = local_7;
phi_10362_ = _e3980;
}
let _e3763 = phi_10362_;
let _e3764 = (*card);
return select(_e2834, _e3763, vec3(_e3764));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e437 = (*a_1);
let _e438 = cos(_e437);
let _e439 = (*a_1);
let _e440 = sin(_e439);
return mat2x2<f32>(vec2<f32>(_e438, -(_e440)), vec2<f32>(_e440, _e438));
}
fn spTb_f(q_33: ptr<function, vec3<f32>>, za: ptr<function, f32>, zb: ptr<function, f32>) -> vec3<f32> {
var L_3: vec3<f32>;
var s_2: vec2<f32>;
var u_1: vec2<f32>;
var param_399: f32;
var fu_1: vec2<f32>;
var param_400: vec2<f32>;
var param_401: vec3<f32>;
var phi_10116_: vec3<f32>;
var phi_10117_: vec3<f32>;
let _e446 = spL;
let _e447 = (*q_33);
let _e449 = normalize((_e446 - _e447));
L_3 = _e449;
let _e450 = (*q_33);
let _e454 = L_3[1u];
s_2 = (_e450.xz + (_e449.xz * (0.11f / _e454)));
let _e458 = spXB;
let _e460 = s_2[0u];
let _e464 = s_2[1u];
let _e465 = (*za);
let _e467 = (*zb);
let _e468 = s_2[1u];
let _e472 = spXB;
let _e474 = (*q_33)[0u];
let _e478 = (*q_33)[2u];
let _e479 = (*za);
let _e481 = (*zb);
let _e482 = (*q_33)[2u];
let _e488 = given.uOwn[3i];
phi_10116_ = vec3<f32>(0.75f, 0.71f, 0.655f);
if (_e488 > 0f) {
phi_10116_ = mix(vec3<f32>(0.75f, 0.71f, 0.655f), vec3<f32>(0.035f, 0.033f, 0.036f), vec3(min(1f, (1.15f * _e488))));
}
let _e495 = phi_10116_;
phi_10117_ = _e495;
if (_e488 < 0f) {
param_399 = 0.5f;
let _e497 = rot_f((&param_399));
let _e498 = (*q_33);
let _e500 = (_e497 * _e498.xz);
u_1 = _e500;
let _e501 = fwidth(_e500);
fu_1 = _e501;
let _e503 = fu_1[0u];
let _e505 = fu_1[1u];
let _e510 = given.uKind[0i];
param_400 = (_e500 * 3f);
let _e513 = noise_f((&param_400));
let _e520 = u_1[0u];
let _e525 = u_1[1u];
let _e531 = u_1[0u];
phi_10117_ = mix(_e495, (((_e510 * _e510) * ((0.82f + (0.2f * _e513)) + (((0.16f * (1f - smoothstep(0.12f, 0.35f, (max(_e503, _e505) * 14f)))) * sin((_e520 * 90f))) * sin((_e525 * 90f))))) * mix(1f, 1.35f, smoothstep(0.44f, 0.46f, abs((fract((_e531 * 1.6f)) - 0.5f))))), vec3(min(1f, (-1.2f * _e488))));
}
let _e544 = phi_10117_;
let _e545 = spK;
let _e546 = L_3[1u];
let _e551 = (*q_33);
param_401 = _e551;
let _e552 = spNear_f((&param_401));
let _e554 = spA;
return (_e544 * ((((_e545 * _e546) * (1f - smoothstep(-0.07f, 0.06f, min((_e458 - abs(_e460)), min((_e464 - _e465), (_e467 - _e468)))))) * _e552) + (_e554 * (1f - (0.5f / (1f - (20f * min(min((_e472 - abs(_e474)), min((_e478 - _e479), (_e481 - _e482))), 0f))))))));
}
fn spTurn_f(o_4: ptr<function, vec2<f32>>, d_4: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, r_2: ptr<function, f32>, n_4: ptr<function, vec2<f32>>) -> f32 {
var O: vec2<f32>;
var D: vec2<f32>;
var m_4: vec2<f32>;
var phi_10113_: f32;
var phi_1718_: bool;
let _e445 = spE[0u];
let _e447 = spE[1u];
let _e448 = spBow;
let _e449 = (-0.35f * _e448);
let _e450 = spO;
let _e451 = (*o_4);
(*o_4) = (_e451 - _e450);
let _e454 = (*o_4)[0u];
let _e457 = (*o_4)[1u];
let _e460 = (*o_4)[1u];
let _e462 = (*o_4)[0u];
O = vec2<f32>(((_e454 * _e445) + (_e457 * _e447)), ((_e460 * _e445) - (_e462 * _e447)));
let _e467 = (*d_4)[0u];
let _e470 = (*d_4)[1u];
let _e473 = (*d_4)[1u];
let _e475 = (*d_4)[0u];
D = vec2<f32>(((_e467 * _e445) + (_e470 * _e447)), ((_e473 * _e445) - (_e475 * _e447)));
let _e480 = D[0u];
let _e482 = D[0u];
let _e483 = ((_e449 * _e480) * _e482);
let _e485 = D[1u];
let _e486 = D[0u];
let _e488 = (*R_1);
let _e490 = O[0u];
let _e494 = (_e485 - ((_e449 * _e486) * (_e488 - (2f * _e490))));
let _e496 = O[1u];
let _e497 = O[0u];
let _e499 = (*R_1);
let _e500 = O[0u];
let _e503 = (_e496 - ((_e449 * _e497) * (_e499 - _e500)));
let _e506 = (_e494 * _e494);
let _e508 = ((4f * _e483) * _e503);
let _e514 = (-0.5f * (_e494 + (select(1f, -1f, (_e494 < 0f)) * sqrt(max((_e506 - _e508), 0f)))));
let _e518 = (_e503 / select(_e514, 0.00001f, (abs(_e514) < 0.00001f)));
if (abs(_e483) > 0.00001f) {
phi_10113_ = (_e514 / _e483);
} else {
phi_10113_ = _e518;
}
let _e523 = phi_10113_;
let _e524 = O[0u];
let _e525 = D[0u];
let _e527 = (_e524 + (_e523 * _e525));
let _e528 = O[0u];
let _e529 = D[0u];
let _e531 = (_e528 + (_e518 * _e529));
let _e535 = (*R_1);
let _e537 = (((_e523 > 0f) && (_e527 > 0f)) && (_e527 < _e535));
phi_1718_ = _e537;
if _e537 {
let _e541 = (*R_1);
phi_1718_ = ((((_e523 < _e518) || (_e518 < 0f)) || (_e531 > _e541)) || (_e531 < 0f));
}
let _e547 = phi_1718_;
let _e548 = select(_e518, _e523, _e547);
let _e549 = O[0u];
let _e550 = D[0u];
(*r_2) = (_e549 + (_e548 * _e550));
let _e554 = (*R_1);
let _e555 = (*r_2);
m_4 = normalize(vec2<f32>(((_e448 * 0.35f) * (_e554 - (2f * _e555))), 1f));
let _e562 = m_4[0u];
let _e565 = m_4[1u];
let _e568 = m_4[0u];
let _e570 = m_4[1u];
(*n_4) = vec2<f32>(((_e562 * _e445) - (_e565 * _e447)), ((_e568 * _e447) + (_e570 * _e445)));
return select(_e548, -1f, (_e506 < _e508));
}
fn spR_f(l_1: ptr<function, f32>, up: ptr<function, f32>) -> f32 {
let _e438 = (*l_1);
let _e440 = (*l_1);
let _e442 = ((1.15f * _e438) / (_e440 + 0.5f));
let _e443 = (*up);
return (_e442 + ((0.55f * _e443) * (1f - _e442)));
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var b_1: vec3<f32>;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var T_2: vec4<f32>;
var param_414: vec3<f32>;
var param_415: f32;
var param_416: vec3<f32>;
var param_417: f32;
var param_418: vec3<f32>;
var param_419: f32;
var param_420: vec3<f32>;
var param_421: f32;
var param_422: vec3<f32>;
var param_423: f32;
var param_424: vec3<f32>;
var param_425: f32;
var param_426: vec3<f32>;
var param_427: f32;
var param_428: f32;
var tgt: vec3<f32>;
var ro_3: vec3<f32>;
var f_1: vec3<f32>;
var rd_3: vec3<f32>;
var l2_1: vec2<f32>;
var param_429: vec2<f32>;
var param_430: vec2<f32>;
var param_431: f32;
var param_432: f32;
var param_433: vec2<f32>;
var lp: vec3<f32>;
var param_434: vec3<f32>;
var param_435: f32;
var param_436: f32;
var param_437: vec3<f32>;
var param_438: vec3<f32>;
var param_439: vec3<f32>;
var param_440: vec3<f32>;
var param_441: vec4<f32>;
var param_442: vec3<f32>;
var param_443: vec3<f32>;
var param_444: bool;
var phi_11648_: f32;
var phi_11649_: f32;
var phi_11650_: i32;
var phi_11703_: f32;
var phi_8554_: bool;
var phi_8555_: bool;
var phi_11651_: i32;
var phi_11695_: f32;
var phi_11697_: f32;
var phi_11699_: f32;
var phi_11700_: f32;
var phi_11652_: f32;
var phi_11653_: f32;
var phi_11654_: f32;
var phi_11655_: f32;
var phi_11656_: f32;
var phi_11657_: f32;
var phi_11658_: f32;
var phi_11659_: i32;
var phi_11683_: vec3<f32>;
var phi_11684_: vec3<f32>;
var phi_11685_: vec3<f32>;
var phi_11686_: vec3<f32>;
var phi_11687_: vec3<f32>;
var phi_11688_: vec3<f32>;
var phi_11660_: i32;
var phi_11661_: f32;
var phi_11663_: f32;
var phi_11664_: f32;
var phi_11666_: vec2<f32>;
var phi_11667_: vec2<f32>;
var phi_11668_: f32;
var phi_11676_: vec4<f32>;
var phi_11669_: f32;
var phi_11671_: vec3<f32>;
var phi_11681_: vec3<f32>;
var phi_11680_: vec3<f32>;
var phi_11678_: vec3<f32>;
let _e489 = given.uVar;
let _e490 = (_e489 > 0.5f);
let _e493 = given.uRes[1u];
let _e497 = given.uRes[0u];
let _e499 = clamp(((1.4f * _e493) / _e497), 1f, 1.9f);
let _e501 = given.uCue;
let _e504 = ((4f * _e501) * (1f - _e501));
let _e506 = given.uLoop;
let _e507 = fract(_e506);
let _e511 = (smoothstep(0.85f, 0.895f, _e507) * (1f - smoothstep(0.958f, 1f, _e507)));
if (_e507 < 0.965f) {
phi_11648_ = smoothstep(0.877f, 0.965f, _e507);
} else {
phi_11648_ = 0f;
}
let _e515 = phi_11648_;
spWa = (1f - (smoothstep(0.85f, 0.876f, _e507) * (1f - smoothstep(0.97f, 1f, _e507))));
let _e522 = given.uLevel;
let _e523 = (0.16f * _e522);
let _e524 = (0.32f - _e523);
spBow = sin((3.1415927f * _e515));
if _e490 {
phi_11649_ = (1.8907964f - _e523);
} else {
phi_11649_ = 3.1415927f;
}
let _e529 = phi_11649_;
spPhi = (_e515 * _e529);
let _e531 = spPhi;
let _e533 = spPhi;
spE = vec2<f32>(cos(_e531), sin(_e533));
spO = select(vec2<f32>(0f, -0.07f), vec2<f32>(-0.02f, -0.02f), vec2(_e490));
spW = vec2<f32>(cos(_e524), sin(_e524));
let _e542 = spW[0u];
spWi = (1f / _e542);
let _e545 = given.uTone;
spPen = mix(0.11f, 0.04f, _e545);
let _e549 = given.uOwn[5i];
spFin = exp2((_e549 * select(1f, 0.9f, (_e549 > 0f))));
let _e556 = given.uOwn[2i];
let _e557 = (_e556 < 0f);
if _e557 {
let _e558 = spPa;
let _e561 = given.uKind[0i];
spPa = mix(_e558, (vec3<f32>(0.032f, 0.034f, 0.042f) + ((_e561 * 0.05f) * _e561)), vec3(min(1f, (-1.1f * _e556))));
}
let _e571 = given.uOwn[6i];
let _e572 = (_e571 > 0f);
if _e572 {
let _e573 = (2.2f * _e571);
let _e574 = spXB;
spXB = (_e574 + _e573);
let _e576 = spZF;
spZF = (_e576 - _e573);
let _e579 = spZB;
spZB = (_e579 + (9f * _e571));
if (_e556 > 0f) {
let _e582 = spPa;
let _e585 = given.uKind[0i];
spPa = mix(_e582, ((_e585 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e585 * 0.6f))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(((0.9f * _e571) * _e556)));
}
}
if (_e572 && _e490) {
let _e596 = spFD;
spFD = (_e596 + (2.5f * _e571));
}
let _e599 = !(_e490);
if ((_e571 < 0f) && _e599) {
let _e602 = spXB;
spXB = (_e602 + (0.42f * _e571));
}
let _e604 = vec3(_e490);
spL = select(vec3<f32>(-2.3f, 2.5f, -1.5f), vec3<f32>(-2.7f, 2.1f, -1.1f), _e604);
spK = (vec3<f32>(1f, 0.91f, 0.75f) * (2.25f + (0.5f * _e501)));
spA = vec3<f32>(0.25f, 0.28f, 0.35f);
let _e611 = given.uOwn[4i];
if (_e611 > 0f) {
if _e599 {
let _e613 = spL;
spL = mix(_e613, vec3<f32>(0.5f, 1.55f, 3.1f), vec3(_e611));
let _e616 = (0.35f * _e611);
let _e618 = spK;
spK = (_e618 * (1f + _e616));
let _e621 = spA;
spA = (_e621 * (1f - _e616));
} else {
let _e623 = vec3(_e611);
let _e625 = spK;
spK = (_e625 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.1f, 0.15f, 0.26f), _e623));
let _e628 = spA;
spA = (_e628 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.36f, 0.45f, 0.66f), _e623));
}
}
if (_e611 < 0f) {
let _e631 = spL;
let _e634 = vec3(-(_e611));
spL = mix(_e631, select(vec3<f32>(-3.3f, 0.92f, -0.75f), vec3<f32>(-3.4f, 0.95f, -0.9f), _e604), _e634);
let _e637 = spK;
spK = (_e637 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.32f, 1.1f, 0.82f), _e634));
let _e640 = spA;
spA = (_e640 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.8f, 1f), _e634));
}
let _e643 = given.uSpace;
let _e647 = spL[1u];
spL[1u] = (_e647 - (0.6f * (_e643 - 0.5f)));
let _e649 = select(1.54f, 1.42f, _e490);
spPx = (_e499 / (_e649 * _e493));
let _e653 = given.uTime;
b_1 = (sin((vec3((_e653 * 0.31f)) + vec3<f32>(0f, 2.1f, 4.2f))) * 0.011f);
let _e660 = given.uDrone;
param_402 = _e660;
param_403 = _e504;
let _e661 = spR_f((&param_402), (&param_403));
let _e663 = given.uPad;
param_404 = _e663;
param_405 = _e504;
let _e664 = spR_f((&param_404), (&param_405));
let _e666 = given.uTexture;
param_406 = _e666;
param_407 = _e504;
let _e667 = spR_f((&param_406), (&param_407));
let _e669 = given.uPhrase;
param_408 = _e669;
param_409 = _e504;
let _e670 = spR_f((&param_408), (&param_409));
param_410 = _e522;
param_411 = _e504;
let _e671 = spR_f((&param_410), (&param_411));
param_412 = ((0.3f * _e522) + 0.1f);
param_413 = _e504;
let _e674 = spR_f((&param_412), (&param_413));
let _e677 = b_1[0u];
let _e679 = mix((mix(0.16f, 0.9f, _e674) + _e677), 0.075f, _e511);
let _e680 = (_e679 * _e679);
let _e682 = (1f / (1f + _e680));
spZ[0i] = -0.46f;
spWd[0i] = 0.86f;
spS[0i] = ((2f * _e679) * _e682);
spC[0i] = ((1f - _e680) * _e682);
let _e691 = (1f - _e511);
let _e695 = b_1[1u];
let _e697 = (_e691 * ((0.3f + (0.4f * _e522)) + _e695));
let _e699 = (0.12f - (0.08f * _e511));
spTw[0i] = vec4<f32>(-0.2f, 0.02f, (0.8f * mix(_e699, 1f, _e697)), (0.2f * mix(0.72f, 1f, _e697)));
let _e707 = given.uHits;
spTs[0i] = vec2<f32>(2f, _e707);
let _e710 = spTw[0i];
let _e712 = (_e710.zw * vec2<f32>(0.5f, 0.5f));
spTz[0i][0u] = _e712.x;
spTz[0i][1u] = _e712.y;
let _e720 = spTz[0i];
let _e722 = (vec2<f32>(1f, 1f) / _e720.xy);
spTz[0i][2u] = _e722.x;
spTz[0i][3u] = _e722.y;
let _e730 = b_1[1u];
let _e732 = mix((mix(0.15f, 0.9f, _e667) + _e730), 0.068f, _e511);
let _e733 = (_e732 * _e732);
let _e735 = (1f / (1f + _e733));
spZ[1i] = -0.24f;
spWd[1i] = 0.92f;
spS[1i] = ((2f * _e732) * _e735);
spC[1i] = ((1f - _e733) * _e735);
let _e745 = b_1[2u];
let _e747 = (_e691 * (_e667 + _e745));
spTw[1i] = vec4<f32>(0.24f, 0.54f, (0.74f * mix(_e699, 1f, _e747)), (0.5f * mix(0.72f, 1f, _e747)));
spTs[1i] = vec2<f32>(9f, _e666);
let _e756 = spTw[1i];
let _e758 = (_e756.zw * vec2<f32>(0.11111111f, 0.11111111f));
spTz[1i][0u] = _e758.x;
spTz[1i][1u] = _e758.y;
let _e766 = spTz[1i];
let _e768 = (vec2<f32>(1f, 1f) / _e766.xy);
spTz[1i][2u] = _e768.x;
spTz[1i][3u] = _e768.y;
let _e776 = b_1[2u];
let _e779 = given.uMic;
let _e782 = mix(((mix(0.14f, 0.9f, _e661) + _e776) + (0.06f * _e779)), 0.061f, _e511);
let _e783 = (_e782 * _e782);
let _e785 = (1f / (1f + _e783));
spZ[2i] = -0.02f;
spWd[2i] = 0.95f;
spS[2i] = ((2f * _e782) * _e785);
spC[2i] = ((1f - _e783) * _e785);
let _e794 = b_1[0u];
let _e796 = (_e691 * (_e661 + _e794));
spTw[2i] = vec4<f32>(-0.92f, -0.42f, (0.8f * mix(_e699, 1f, _e796)), (0.6f * mix(0.72f, 1f, _e796)));
spTs[2i] = vec2<f32>(6f, _e660);
let _e805 = spTw[2i];
let _e807 = (_e805.zw * vec2<f32>(0.16666667f, 0.16666667f));
spTz[2i][0u] = _e807.x;
spTz[2i][1u] = _e807.y;
let _e815 = spTz[2i];
let _e817 = (vec2<f32>(1f, 1f) / _e815.xy);
spTz[2i][2u] = _e817.x;
spTz[2i][3u] = _e817.y;
let _e825 = b_1[0u];
let _e827 = mix((mix(0.13f, 0.9f, _e670) + _e825), 0.054f, _e511);
let _e828 = (_e827 * _e827);
let _e830 = (1f / (1f + _e828));
spZ[3i] = 0.22f;
spWd[3i] = 0.84f;
spS[3i] = ((2f * _e827) * _e830);
spC[3i] = ((1f - _e828) * _e830);
let _e839 = b_1[0u];
let _e841 = (_e691 * (_e670 + _e839));
spTw[3i] = vec4<f32>(0.64f, 0.92f, (0.36f * mix(_e699, 1f, _e841)), mix(0.72f, 1f, _e841));
spTs[3i] = vec2<f32>(4f, _e669);
let _e849 = spTw[3i];
let _e851 = (_e849.zw * vec2<f32>(0.25f, 0.25f));
spTz[3i][0u] = _e851.x;
spTz[3i][1u] = _e851.y;
let _e859 = spTz[3i];
let _e861 = (vec2<f32>(1f, 1f) / _e859.xy);
spTz[3i][2u] = _e861.x;
spTz[3i][3u] = _e861.y;
let _e869 = b_1[1u];
let _e871 = mix((mix(0.12f, 0.9f, _e664) + _e869), 0.047f, _e511);
let _e872 = (_e871 * _e871);
let _e874 = (1f / (1f + _e872));
spZ[4i] = 0.46f;
spWd[4i] = 0.94f;
spS[4i] = ((2f * _e871) * _e874);
spC[4i] = ((1f - _e872) * _e874);
let _e883 = b_1[1u];
let _e885 = (_e691 * (_e664 + _e883));
spTw[4i] = vec4<f32>(-0.3f, 0.1f, (0.48f * mix(_e699, 1f, _e885)), (0.88f * mix(0.72f, 1f, _e885)));
spTs[4i] = vec2<f32>(4f, _e663);
let _e894 = spTw[4i];
let _e896 = (_e894.zw * vec2<f32>(0.25f, 0.25f));
spTz[4i][0u] = _e896.x;
spTz[4i][1u] = _e896.y;
let _e904 = spTz[4i];
let _e906 = (vec2<f32>(1f, 1f) / _e904.xy);
spTz[4i][2u] = _e906.x;
spTz[4i][3u] = _e906.y;
let _e916 = b_1[2u];
let _e918 = mix((mix(0.11f, 0.9f, max(_e670, (0.8f * _e671))) + _e916), 0.04f, _e511);
let _e919 = (_e918 * _e918);
let _e921 = (1f / (1f + _e919));
spZ[5i] = 0.66f;
spWd[5i] = 0.93f;
spS[5i] = ((2f * _e918) * _e921);
spC[5i] = ((1f - _e919) * _e921);
let _e931 = b_1[0u];
let _e933 = mix((mix(0.1f, 0.9f, _e671) + _e931), 0.033f, _e511);
let _e934 = (_e933 * _e933);
let _e936 = (1f / (1f + _e934));
spZ[6i] = 0.84f;
spWd[6i] = 0.96f;
spS[6i] = ((2f * _e933) * _e936);
spC[6i] = ((1f - _e934) * _e936);
if ((_e571 != 0f) && _e599) {
phi_11650_ = 0i;
loop {
let _e948 = phi_11650_;
if (_e948 < 7i) {
if _e572 {
phi_11703_ = (1f + (1.5f * _e571));
} else {
phi_11703_ = (1f + (0.45f * _e571));
}
let _e955 = phi_11703_;
let _e957 = spWd[_e948];
spWd[_e948] = (_e957 * _e955);
continue;
} else {
break;
}
continuing {
phi_11650_ = (_e948 + 1i);
}
}
}
phi_8555_ = _e490;
if _e490 {
let _e962 = given.uOwn[0i];
let _e963 = (_e962 != 0f);
phi_8554_ = _e963;
if !(_e963) {
phi_8554_ = (_e549 != 0f);
}
let _e967 = phi_8554_;
phi_8555_ = _e967;
}
let _e969 = phi_8555_;
if _e969 {
phi_11651_ = 0i;
loop {
let _e971 = phi_11651_;
if (_e971 < 5i) {
let _e974 = spTw[_e971];
T_2 = _e974;
let _e976 = T_2[0u];
let _e978 = T_2[1u];
let _e980 = (0.5f * (_e976 + _e978));
let _e981 = T_2[1u];
let _e982 = T_2[0u];
let _e987 = given.uOwn[0i];
let _e988 = (_e987 > 0f);
if _e988 {
phi_11695_ = (1f - (0.45f * _e987));
} else {
phi_11695_ = (1f - (0.3f * _e987));
}
let _e994 = phi_11695_;
let _e995 = ((0.5f * (_e981 - _e982)) * _e994);
let _e998 = spTs[_e971][0u];
let _e1003 = max(floor(((_e998 * exp2(_e549)) + 0.5f)), 1f);
let _e1007 = T_2[2u];
if _e988 {
phi_11697_ = (1f - (0.35f * _e987));
} else {
phi_11697_ = (1f - (0.12f * _e987));
}
let _e1013 = phi_11697_;
let _e1016 = T_2[3u];
if _e988 {
if (_e971 == 0i) {
phi_11699_ = 1.2f;
} else {
phi_11699_ = select(0.32f, 0.12f, (_e971 == 3i));
}
let _e1021 = phi_11699_;
phi_11700_ = (1f + (_e1021 * _e987));
} else {
phi_11700_ = (1f + (0.4f * _e987));
}
let _e1027 = phi_11700_;
let _e1029 = vec4<f32>((_e980 - _e995), (_e980 + _e995), (_e1007 * _e1013), (_e1016 * _e1027));
T_2 = _e1029;
spTw[_e971] = _e1029;
spTs[_e971][0u] = _e1003;
let _e1032 = (_e1029.zw / vec2(_e1003));
spTz[_e971][0u] = _e1032.x;
spTz[_e971][1u] = _e1032.y;
let _e1040 = spTz[_e971];
let _e1042 = (vec2<f32>(1f, 1f) / _e1040.xy);
spTz[_e971][2u] = _e1042.x;
spTz[_e971][3u] = _e1042.y;
continue;
} else {
break;
}
continuing {
phi_11651_ = (_e971 + 1i);
}
}
}
let _e1050 = select(0f, 0.3f, _e490);
let _e1055 = given.uKind[4i];
param_414 = _e1055;
param_415 = (0.35f + (1.5f * _e1050));
let _e1056 = spT_f((&param_414), (&param_415));
if _e490 {
let _e1059 = spTs[0i][0u];
let _e1062 = spTs[0i][1u];
phi_11652_ = (_e1059 + (0.95f * _e1062));
} else {
let _e1065 = spS[0i];
phi_11652_ = _e1065;
}
let _e1067 = phi_11652_;
spI[0i] = vec4<f32>(_e1056.x, _e1056.y, _e1056.z, _e1067);
let _e1073 = (0.5f + _e1050);
let _e1078 = given.uKind[2i];
param_416 = _e1078;
param_417 = (_e1073 + (0.2f * _e666));
let _e1079 = spT_f((&param_416), (&param_417));
if _e490 {
let _e1082 = spTs[1i][0u];
let _e1085 = spTs[1i][1u];
phi_11653_ = (_e1082 + (0.95f * _e1085));
} else {
let _e1088 = spS[1i];
phi_11653_ = _e1088;
}
let _e1090 = phi_11653_;
spI[1i] = vec4<f32>(_e1079.x, _e1079.y, _e1079.z, _e1090);
let _e1100 = given.uKind[0i];
param_418 = _e1100;
param_419 = (_e1073 + (0.2f * _e660));
let _e1101 = spT_f((&param_418), (&param_419));
if _e490 {
let _e1104 = spTs[2i][0u];
let _e1107 = spTs[2i][1u];
phi_11654_ = (_e1104 + (0.95f * _e1107));
} else {
let _e1110 = spS[2i];
phi_11654_ = _e1110;
}
let _e1112 = phi_11654_;
spI[2i] = vec4<f32>(_e1101.x, _e1101.y, _e1101.z, _e1112);
let _e1123 = given.uKind[3i];
param_420 = _e1123;
param_421 = ((0.45f + _e1050) + (0.2f * _e669));
let _e1124 = spT_f((&param_420), (&param_421));
if _e490 {
let _e1127 = spTs[3i][0u];
let _e1130 = spTs[3i][1u];
phi_11655_ = (_e1127 + (0.95f * _e1130));
} else {
let _e1133 = spS[3i];
phi_11655_ = _e1133;
}
let _e1135 = phi_11655_;
spI[3i] = vec4<f32>(_e1124.x, _e1124.y, _e1124.z, _e1135);
let _e1146 = given.uKind[1i];
param_422 = _e1146;
param_423 = ((0.4f + _e1050) + (0.2f * _e663));
let _e1147 = spT_f((&param_422), (&param_423));
if _e490 {
let _e1150 = spTs[4i][0u];
let _e1153 = spTs[4i][1u];
phi_11656_ = (_e1150 + (0.95f * _e1153));
} else {
let _e1156 = spS[4i];
phi_11656_ = _e1156;
}
let _e1158 = phi_11656_;
spI[4i] = vec4<f32>(_e1147.x, _e1147.y, _e1147.z, _e1158);
param_424 = mix(_e1123, vec3<f32>(1f, 0.75f, 0.25f), vec3<f32>(0.75f, 0.75f, 0.75f));
param_425 = 0.6f;
let _e1165 = spT_f((&param_424), (&param_425));
if _e490 {
let _e1168 = spTs[4i][0u];
let _e1171 = spTs[4i][1u];
phi_11657_ = (_e1168 + (0.95f * _e1171));
} else {
let _e1174 = spS[5i];
phi_11657_ = _e1174;
}
let _e1176 = phi_11657_;
spI[5i] = vec4<f32>(_e1165.x, _e1165.y, _e1165.z, _e1176);
let _e1182 = mix(_e1100, _e1123, vec3<f32>(0.6f, 0.6f, 0.6f));
param_426 = _e1182;
param_427 = 0.28f;
let _e1183 = spT_f((&param_426), (&param_427));
if _e490 {
let _e1186 = spTs[4i][0u];
let _e1189 = spTs[4i][1u];
phi_11658_ = (_e1186 + (0.95f * _e1189));
} else {
let _e1192 = spS[6i];
phi_11658_ = _e1192;
}
let _e1194 = phi_11658_;
spI[6i] = vec4<f32>(_e1183.x, _e1183.y, _e1183.z, _e1194);
if ((_e556 > 0f) && _e599) {
phi_11659_ = 0i;
loop {
let _e1203 = phi_11659_;
if (_e1203 < 7i) {
if (_e1203 == 0i) {
phi_11688_ = _e1055;
} else {
if (_e1203 == 1i) {
phi_11687_ = _e1078;
} else {
if (_e1203 == 2i) {
phi_11686_ = _e1100;
} else {
if (_e1203 == 3i) {
phi_11685_ = _e1123;
} else {
if (_e1203 == 4i) {
phi_11684_ = _e1146;
} else {
if (_e1203 == 5i) {
phi_11683_ = mix(_e1123, vec3<f32>(1f, 0.7f, 0.28f), vec3<f32>(0.75f, 0.75f, 0.75f));
} else {
phi_11683_ = _e1182;
}
let _e1213 = phi_11683_;
phi_11684_ = _e1213;
}
let _e1215 = phi_11684_;
phi_11685_ = _e1215;
}
let _e1217 = phi_11685_;
phi_11686_ = _e1217;
}
let _e1219 = phi_11686_;
phi_11687_ = _e1219;
}
let _e1221 = phi_11687_;
phi_11688_ = _e1221;
}
let _e1223 = phi_11688_;
let _e1225 = spI[_e1203];
let _e1231 = mix(_e1225.xyz, (((_e1223 * _e1223) * 1.05f) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3(_e556));
spI[_e1203][0u] = _e1231.x;
spI[_e1203][1u] = _e1231.y;
spI[_e1203][2u] = _e1231.z;
continue;
} else {
break;
}
continuing {
phi_11659_ = (_e1203 + 1i);
}
}
}
if (_e557 && _e599) {
phi_11660_ = 0i;
loop {
let _e1244 = phi_11660_;
if (_e1244 < 7i) {
if (_e1244 != 5i) {
let _e1248 = spI[_e1244];
let _e1250 = spPa;
let _e1257 = mix(_e1248.xyz, _e1250, vec3((-(_e556) * (0.96f - (0.12f * f32(_e1244))))));
spI[_e1244][0u] = _e1257.x;
spI[_e1244][1u] = _e1257.y;
spI[_e1244][2u] = _e1257.z;
}
continue;
} else {
break;
}
continuing {
phi_11660_ = (_e1244 + 1i);
}
}
}
let _e1268 = spPa;
let _e1272 = vec4<f32>(_e1268.x, _e1268.y, _e1268.z, 1f);
spI[8i] = _e1272;
spI[7i] = _e1272;
let _e1275 = spPa;
let _e1278 = spPa;
let _e1285 = max(_e611, 0f);
spHz = ((mix(vec3(dot(_e1275, vec3<f32>(0.33f, 0.33f, 0.33f))), (_e1278 * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1146)), vec3<f32>(0.7f, 0.7f, 0.7f)) * select(0.92f, 0.75f, _e557)) * mix(vec3<f32>(1f, 1f, 1f), select(vec3<f32>(0.6f, 0.6f, 0.6f), vec3<f32>(0.36f, 0.45f, 0.66f), _e604), vec3(_e1285)));
let _e1293 = (select(0.16f, 0.5f, _e490) + (0.03f * sin((_e653 * 0.04f))));
param_428 = ((0.6f - _e669) + (0.12f * sin((_e653 * 0.05f))));
let _e1299 = rot_f((&param_428));
spSun = (vec2<f32>(0f, 1f) * _e1299);
let _e1301 = select(vec3<f32>(0f, 0.18f, 0.14f), vec3<f32>(0.05f, 0.33f, 0.12f), _e604);
tgt = _e1301;
let _e1304 = cos(_e1293);
ro_3 = (_e1301 + (vec3<f32>((sin(_e1293) * 0.82f), 0.57f, (_e1304 * -0.82f)) * 3.5f));
let _e1312 = given.uOwn[1i];
if (_e1312 != 0f) {
if (_e1312 > 0f) {
phi_11661_ = mix(0.57f, select(0.16f, 0.4f, _e490), _e1312);
} else {
phi_11661_ = mix(0.57f, select(0.93f, 0.86f, _e490), -(_e1312));
}
let _e1321 = phi_11661_;
let _e1325 = (sqrt((1f - (_e1321 * _e1321))) * 1.2195122f);
phi_11663_ = _e1293;
if _e490 {
phi_11663_ = (_e1293 - (0.4f * abs(_e1312)));
}
let _e1330 = phi_11663_;
let _e1335 = tgt[1u];
tgt[1u] = (_e1335 + (select(0.2f, 0.08f, _e490) * max(_e1312, 0f)));
let _e1337 = tgt;
let _e1341 = cos(_e1330);
ro_3 = (_e1337 + (vec3<f32>(((sin(_e1330) * 0.82f) * _e1325), _e1321, ((_e1341 * -0.82f) * _e1325)) * 3.5f));
}
let _e1348 = tgt;
let _e1349 = ro_3;
let _e1351 = normalize((_e1348 - _e1349));
f_1 = _e1351;
let _e1353 = f_1[2u];
let _e1355 = f_1[0u];
let _e1358 = normalize(vec3<f32>(_e1353, 0f, -(_e1355)));
let _e1359 = cross(_e1351, _e1358);
let _e1362 = (*p_3)[0u];
let _e1365 = (*p_3)[1u];
rd_3 = ((_e1351 * _e649) + (((_e1358 * _e1362) + (_e1359 * _e1365)) * _e499));
let _e1371 = rd_3[1u];
let _e1373 = ((_e1312 > 0f) && _e599);
rd_3[1u] = min(_e1371, select(-0.05f, 1f, _e1373));
let _e1377 = rd_3[2u];
rd_3[2u] = max(_e1377, 0.05f);
let _e1379 = rd_3;
rd_3 = normalize(_e1379);
let _e1381 = spXB;
let _e1382 = min(_e1381, 1.06f);
if _e490 {
phi_11664_ = 0.95f;
} else {
phi_11664_ = (_e1382 - 0.02f);
}
let _e1385 = phi_11664_;
if _e490 {
let _e1386 = spG;
let _e1388 = ro_3[2u];
let _e1391 = ro_3[1u];
phi_11666_ = vec2<f32>((_e1386 - _e1388), _e1391);
} else {
let _e1393 = ro_3;
phi_11666_ = _e1393.xy;
}
let _e1396 = phi_11666_;
if _e490 {
let _e1397 = rd_3[2u];
let _e1399 = rd_3[1u];
phi_11667_ = vec2<f32>(-(_e1397), _e1399);
} else {
let _e1401 = rd_3;
phi_11667_ = _e1401.xy;
}
let _e1404 = phi_11667_;
param_429 = _e1396;
param_430 = _e1404;
param_431 = _e1385;
let _e1405 = spTurn_f((&param_429), (&param_430), (&param_431), (&param_432), (&param_433));
let _e1406 = param_432;
let _e1407 = param_433;
l2_1 = _e1407;
let _e1408 = ro_3;
let _e1409 = rd_3;
lp = (_e1408 + (_e1409 * _e1405));
let _e1412 = spPhi;
phi_11676_ = vec4<f32>(10000f, 0f, 0f, 8f);
if ((((_e1412 > 0f) && (_e1405 > 0f)) && (_e1406 > 0f)) && (_e1406 < _e1385)) {
if _e490 {
let _e1424 = lp[0u];
phi_11668_ = (_e1382 - abs(_e1424));
} else {
let _e1428 = lp[2u];
phi_11668_ = (1.18f - abs((_e1428 - 0.44f)));
}
let _e1433 = phi_11668_;
let _e1435 = spPx;
phi_11676_ = vec4<f32>(_e1405, clamp((0.5f + (min(min((_e1406 + 0.01f), (_e1385 - _e1406)), _e1433) / (_e1405 * _e1435))), 0f, 1f), 0f, 7f);
}
let _e1442 = phi_11676_;
let _e1443 = ro_3;
let _e1444 = rd_3;
let _e1446 = ro_3[1u];
let _e1448 = rd_3[1u];
if _e490 {
let _e1453 = spG;
let _e1454 = spFD;
phi_11669_ = (_e1453 - _e1454);
} else {
let _e1456 = spZF;
phi_11669_ = _e1456;
}
let _e1458 = phi_11669_;
let _e1459 = spG;
let _e1460 = spZB;
param_434 = (_e1443 + (_e1444 * ((-0.15f - _e1446) / min(_e1448, -0.02f))));
param_435 = _e1458;
param_436 = select(_e1460, _e1459, _e490);
let _e1462 = spTb_f((&param_434), (&param_435), (&param_436));
if _e1373 {
let _e1463 = (_e1146 * _e1146);
let _e1471 = given.uOwn[3i];
let _e1475 = rd_3[1u];
let _e1482 = ((mix(((mix(vec3(dot(_e1463, vec3<f32>(0.33f, 0.33f, 0.33f))), _e1463, vec3<f32>(0.8f, 0.8f, 0.8f)) * 1.1f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.02f, 0.02f, 0.03f), vec3(max(_e1471, 0f))) * (1f - (0.6f * smoothstep(-0.1f, 0.55f, _e1475)))) * (1f - (0.3f * _e1285)));
let _e1485 = given.uOwn[7i];
phi_11671_ = _e1482;
if (_e1485 < 0f) {
let _e1487 = spHz;
let _e1489 = rd_3[1u];
phi_11671_ = mix(_e1482, _e1487, vec3(((-0.8f * _e1485) * (1f - smoothstep(0f, 0.4f, _e1489)))));
}
let _e1496 = phi_11671_;
let _e1497 = rd_3[1u];
phi_11680_ = mix(_e1462, _e1496, vec3((smoothstep(-0.3f, -0.03f, _e1497) * clamp((3f * _e1312), 0f, 1f))));
} else {
let _e1506 = given.uOwn[7i];
phi_11681_ = _e1462;
if (_e1506 < 0f) {
let _e1508 = spHz;
phi_11681_ = mix(_e1462, _e1508, vec3((-0.3f * _e1506)));
}
let _e1513 = phi_11681_;
phi_11680_ = _e1513;
}
let _e1515 = phi_11680_;
if _e490 {
let _e1517 = l2_1[1u];
let _e1519 = l2_1[0u];
phi_11678_ = vec3<f32>(0f, _e1517, -(_e1519));
} else {
phi_11678_ = vec3<f32>(_e1407.x, _e1407.y, 0f);
}
let _e1526 = phi_11678_;
let _e1527 = ro_3;
param_437 = _e1527;
let _e1528 = rd_3;
param_438 = _e1528;
param_439 = _e1358;
param_440 = _e1359;
param_441 = _e1442;
param_442 = _e1526;
param_443 = _e1515;
param_444 = _e490;
let _e1529 = spPic_f((&param_437), (&param_438), (&param_439), (&param_440), (&param_441), (&param_442), (&param_443), (&param_444));
let _e1530 = (_e1529 * 1.12f);
let _e1538 = sqrt(((_e1530 * (vec3<f32>(1.4f, 1.4f, 1.4f) + _e1530)) / ((vec3<f32>(1f, 1f, 1f) + (_e1530 * 1.4f)) + (_e1530 * _e1530))));
return mix(_e1538, ((_e1538 * _e1538) * (vec3<f32>(3f, 3f, 3f) - (_e1538 * 2f))), vec3<f32>(0.6f, 0.6f, 0.6f));
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_445: f32;
var phi_11705_: f32;
let _e440 = given.uStand[0u];
param_445 = _e440;
let _e441 = rot_f((&param_445));
let _e442 = (*p_4);
(*p_4) = (_e441 * _e442);
let _e446 = given.uBend[0u];
if (_e446 > 1.5f) {
let _e448 = (6.2831855f / _e446);
let _e449 = (*p_4);
let _e450 = length(_e449);
if (_e450 > 0.00001f) {
let _e453 = (*p_4)[1u];
let _e455 = (*p_4)[0u];
phi_11705_ = atan2(_e453, _e455);
} else {
phi_11705_ = 0f;
}
let _e458 = phi_11705_;
let _e465 = abs(((_e458 - (floor((_e458 / _e448)) * _e448)) - (3.1415927f / _e446)));
(*p_4) = (vec2<f32>(cos(_e465), sin(_e465)) * _e450);
}
let _e472 = given.uBend[1u];
let _e474 = (*p_4);
let _e475 = (*p_4);
let _e480 = (*p_4);
(*p_4) = (_e480 * max(0.2f, (1f + ((0.55f * _e472) * dot(_e474, _e475)))));
let _e484 = given.uBend[2u];
let _e487 = (*p_4)[1u];
let _e490 = given.uTime;
let _e494 = (*p_4)[1u];
let _e502 = (*p_4)[0u];
let _e507 = (*p_4)[0u];
let _e516 = (*p_4);
(*p_4) = (_e516 + (vec2<f32>((sin(((_e487 * 9f) + (_e490 * 0.53f))) + (0.6f * sin(((_e494 * 21f) - (_e490 * 0.71f))))), (sin(((_e502 * 8f) - (_e490 * 0.47f))) + (0.6f * sin(((_e507 * 19f) + (_e490 * 0.67f)))))) * (0.02f * _e484)));
let _e518 = (*p_4);
let _e521 = given.uStand[3u];
let _e525 = given.uStand;
return ((_e518 / vec2(_e521)) + _e525.yz);
}
fn main_1() {
var param_446: vec2<f32>;
var param_447: vec2<f32>;
var param_448: vec3<f32>;
var param_449: vec2<f32>;
var param_450: vec3<f32>;
var param_451: f32;
var param_452: vec3<f32>;
var param_453: vec2<f32>;
var phi_10107_: vec2<f32>;
var phi_10108_: vec3<f32>;
spZF = -0.74f;
spZB = 1.62f;
spXB = 1.06f;
spFin = 1f;
spG = 0.55f;
spFD = 1.02f;
spPa = vec3<f32>(0.95f, 0.935f, 0.905f);
let _e445 = gl_FragCoord_1[0u];
let _e448 = given.uRes[1u];
let _e450 = gl_FragCoord_1[1u];
let _e452 = gl_FragCoord_1;
let _e457 = vec4<f32>(_e445, (_e448 - _e450), _e452.z, _e452.w).xy;
let _e459 = given.uRes;
let _e463 = ((_e457 - (_e459 * 0.5f)) / vec2(_e448));
let _e465 = given.uSize;
let _e468 = (_e463 / vec2((0.5f + _e465)));
let _e470 = given.uWorld;
let _e471 = (_e470 > 0.5f);
phi_10107_ = _e468;
if _e471 {
param_446 = _e468;
let _e472 = worldStand_f((&param_446));
phi_10107_ = _e472;
}
let _e474 = phi_10107_;
param_447 = _e474;
let _e475 = render_f((&param_447));
let _e476 = max(_e475, vec3<f32>(0f, 0f, 0f));
phi_10108_ = _e476;
if _e471 {
param_448 = _e476;
param_449 = _e463;
let _e477 = worldColour_f((&param_448), (&param_449));
phi_10108_ = _e477;
}
let _e479 = phi_10108_;
param_450 = _e479;
let _e481 = given.uHue;
param_451 = _e481;
let _e482 = hueShift_f((&param_450), (&param_451));
param_452 = _e482;
let _e483 = grade_f((&param_452));
let _e485 = given.uTime;
param_453 = (_e457 + vec2((fract(_e485) * 91.7f)));
let _e490 = hash21_f((&param_453));
let _e495 = clamp((_e483 + vec3(((_e490 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e495.x, _e495.y, _e495.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
