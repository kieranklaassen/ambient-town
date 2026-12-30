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
var<private> ldHw: f32;
var<private> ldHi: f32;
var<private> lwR: f32;
var<private> lwSlot: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> ldWave: vec3<f32>;
var<private> ldInk: array<vec3<f32>, 5>;
var<private> ldDusk: array<vec3<f32>, 2>;
var<private> ldRow: f32;
var<private> ldArch: f32;
var<private> ldWater: f32;
var<private> ldSand: f32;
var<private> ldAir: f32;
var<private> ldStone: f32;
var<private> ldDay: f32;
var<private> ldHaze: f32;
var<private> ldBar: f32;
var<private> ldForm: bool;
var<private> ldPer: f32;
var<private> ldHome: vec3<f32>;
var<private> ldMean: vec3<f32>;
var<private> ldRay: array<vec3<f32>, 5>;
var<private> ldLong: f32;
var<private> ldH: vec2<f32>;
var<private> ldU: vec2<f32>;
var<private> ldN: vec2<f32>;
var<private> ldE: vec2<f32>;
var<private> ldSoft: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> lwQ: array<vec3<f32>, 4>;
var<private> lwAll: vec3<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e450 = (*p);
(*p) = fract((_e450 * vec2<f32>(105.354f, 406.228f)));
let _e453 = (*p);
let _e454 = (*p);
let _e457 = (*p);
(*p) = (_e457 + vec2(dot(_e453, (_e454 + vec2<f32>(47.04f, 47.04f)))));
let _e461 = (*p)[0u];
let _e463 = (*p)[1u];
return fract((_e461 * _e463));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e450 = (*c);
let _e458 = (*c)[2u];
let _e462 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e450.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e462)) * _e458);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e452 = (*c_1);
let _e457 = (*c_1);
let _e463 = (*c_1)[2u];
let _e465 = (*c_1)[1u];
let _e468 = mix(vec4<f32>(_e452.z, _e452.y, -1f, 0.6666667f), vec4<f32>(_e457.y, _e457.z, 0f, -0.33333334f), vec4(step(_e463, _e465)));
q = _e468;
let _e471 = (*c_1)[0u];
let _e476 = (*c_1)[0u];
let _e481 = q[0u];
let _e482 = (*c_1)[0u];
r = mix(vec4<f32>(_e468.x, _e468.y, _e468.w, _e471), vec4<f32>(_e476, _e468.y, _e468.z, _e468.x), vec4(step(_e481, _e482)));
let _e487 = r[0u];
let _e489 = r[3u];
let _e491 = r[1u];
let _e493 = (_e487 - min(_e489, _e491));
let _e495 = r[2u];
let _e496 = r[3u];
let _e497 = r[1u];
let _e504 = r[0u];
let _e507 = r[0u];
return vec3<f32>(abs((_e495 + ((_e496 - _e497) / ((6f * _e493) + 0.000001f)))), (_e493 / (_e504 + 0.000001f)), _e507);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6679_: bool;
let _e454 = given.uCalm;
let _e455 = (_e454 <= 0f);
phi_6679_ = _e455;
if _e455 {
let _e457 = given.uPull;
phi_6679_ = (_e457 <= 0f);
}
let _e460 = phi_6679_;
if _e460 {
let _e461 = (*c_2);
return _e461;
}
let _e462 = (*c_2);
param = _e462;
let _e463 = gradeToHsv_f((&param));
h = _e463;
let _e465 = given.uArcMid;
let _e467 = given.uArcWide;
let _e469 = h[0u];
let _e477 = h[1u];
let _e480 = h[2u];
param_1 = vec3<f32>(fract((_e465 + (_e467 * sin((6.2831855f * (_e469 - 0.32f)))))), (_e477 * 0.9f), _e480);
let _e482 = gradeToRgb_f((&param_1));
let _e483 = (*c_2);
let _e485 = given.uPull;
(*c_2) = mix(_e483, _e482, vec3(_e485));
let _e488 = (*c_2);
let _e490 = (*c_2);
(*c_2) = mix(_e490, vec3(dot(_e488, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e454));
let _e494 = min(_e454, 0.5f);
let _e495 = (*c_2);
return ((_e495 * (1f - (0.2f * _e494))) + vec3((0.024f * _e494)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e451 = (*turn);
let _e452 = (_e451 * 6.2831855f);
let _e453 = cos(_e452);
let _e454 = (*c_3);
let _e456 = (*c_3);
let _e461 = (*c_3);
return (((_e454 * _e453) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e456) * sin(_e452))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e461)) * (1f - _e453)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e450 = (*c_4);
return dot(_e450, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7167_: f32;
var phi_7168_: vec3<f32>;
var phi_7169_: f32;
let _e454 = (*c_5);
let _e458 = given.uTouch[0u];
(*c_5) = (min(_e454, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e458)));
let _e462 = (*c_5);
let _e465 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e462, vec3((1f + (select(1.1f, 0.7f, (_e465 < 0f)) * _e465)))), vec3<f32>(0f, 0f, 0f));
let _e473 = (*c_5);
param_2 = _e473;
let _e474 = worldLight_f((&param_2));
let _e477 = given.uTouch[3u];
phi_7167_ = _e474;
if (_e477 > 0f) {
let _e479 = (*c_5);
(*c_5) = max((_e479 + vec3((_e477 * (1f - (2f * min(_e474, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e487 = (*c_5);
param_3 = _e487;
let _e488 = worldLight_f((&param_3));
phi_7167_ = _e488;
}
let _e490 = phi_7167_;
let _e492 = given.uToned;
if (_e492 > 0f) {
let _e494 = clamp(_e490, 0f, 1f);
if (_e494 < 0.5f) {
let _e498 = given.uTones[0i];
let _e501 = given.uTones[1i];
phi_7168_ = mix(_e498, _e501, vec3(smoothstep(0f, 0.5f, _e494)));
} else {
let _e507 = given.uTones[1i];
let _e510 = given.uTones[2i];
phi_7168_ = mix(_e507, _e510, vec3(smoothstep(0.5f, 1f, _e494)));
}
let _e515 = phi_7168_;
let _e516 = (*c_5);
(*c_5) = mix(_e516, _e515, vec3(_e492));
}
let _e519 = (*c_5);
param_4 = _e519;
let _e520 = worldLight_f((&param_4));
let _e522 = (*c_5);
let _e525 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e520), _e522, vec3((1f + (select(1.2f, 1f, (_e525 < 0f)) * _e525)))), vec3<f32>(0f, 0f, 0f));
let _e535 = given.uMist[3u];
if (_e535 > 0f) {
let _e538 = (*p_1)[1u];
let _e540 = clamp((0.5f + _e538), 0f, 1f);
let _e542 = given.uMistFrom;
if (_e542 < 0f) {
phi_7169_ = mix(1f, (1f - _e540), -(_e542));
} else {
phi_7169_ = mix(1f, _e540, _e542);
}
let _e549 = phi_7169_;
let _e550 = (*c_5);
let _e552 = given.uMist;
(*c_5) = mix(_e550, _e552.xyz, vec3(clamp((_e535 * mix(1f, (1.4f * _e549), abs(_e542))), 0f, 1f)));
}
let _e561 = (*c_5);
let _e563 = given.uEdge;
let _e564 = (*p_1);
return (_e561 * (1f - (_e563 * smoothstep(0.3f, 1.05f, length((_e564 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e450 = (*light);
(*light) = max(_e450, vec3<f32>(0f, 0f, 0f));
let _e452 = (*light);
let _e453 = (*light);
let _e457 = (*light);
(*light) = ((_e452 * (vec3<f32>(1f, 1f, 1f) + (_e453 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e457));
let _e460 = (*light);
return pow(_e460, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e450 = (*p_2);
(*p_2) = fract((_e450 * 0.1031f));
let _e453 = (*p_2);
let _e454 = (*p_2);
let _e458 = (*p_2);
(*p_2) = (_e458 + vec3(dot(_e453, (_e454.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e462 = (*p_2)[0u];
let _e464 = (*p_2)[1u];
let _e467 = (*p_2)[2u];
return fract(((_e462 + _e464) * _e467));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_5: vec3<f32>;
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
let _e459 = (*p_3);
let _e460 = floor(_e459);
let _e461 = (*p_3);
let _e462 = fract(_e461);
f = ((_e462 * _e462) * (vec3<f32>(3f, 3f, 3f) - (_e462 * 2f)));
param_5 = _e460;
let _e467 = hash31_f((&param_5));
param_6 = (_e460 + vec3<f32>(1f, 0f, 0f));
let _e469 = hash31_f((&param_6));
let _e471 = f[0u];
param_7 = (_e460 + vec3<f32>(0f, 1f, 0f));
let _e474 = hash31_f((&param_7));
param_8 = (_e460 + vec3<f32>(1f, 1f, 0f));
let _e476 = hash31_f((&param_8));
let _e477 = f[0u];
let _e480 = f[1u];
param_9 = (_e460 + vec3<f32>(0f, 0f, 1f));
let _e483 = hash31_f((&param_9));
param_10 = (_e460 + vec3<f32>(1f, 0f, 1f));
let _e485 = hash31_f((&param_10));
let _e486 = f[0u];
param_11 = (_e460 + vec3<f32>(0f, 1f, 1f));
let _e489 = hash31_f((&param_11));
param_12 = (_e460 + vec3<f32>(1f, 1f, 1f));
let _e491 = hash31_f((&param_12));
let _e492 = f[0u];
let _e494 = f[1u];
let _e497 = f[2u];
return mix(mix(mix(_e467, _e469, _e471), mix(_e474, _e476, _e477), _e480), mix(mix(_e483, _e485, _e486), mix(_e489, _e491, _e492), _e494), _e497);
}
fn ldRise_f(w: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e451 = (*w);
let _e453 = (*w);
let _e454 = (*x);
return smoothstep(-(_e451), _e453, _e454);
}
fn ldCross_f(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e452 = (*a)[0u];
let _e454 = (*b)[1u];
let _e457 = (*a)[1u];
let _e459 = (*b)[0u];
return ((_e452 * _e454) - (_e457 * _e459));
}
fn ldPast_f(P: ptr<function, vec3<f32>>, L: ptr<function, vec3<f32>>, r_1: ptr<function, f32>) -> f32 {
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var X: vec2<f32>;
var param_17: f32;
var param_18: f32;
var phi_6864_: f32;
var phi_1612_: bool;
var phi_6865_: f32;
let _e459 = (*P);
let _e461 = ldH;
let _e463 = ldU;
param_13 = _e463;
param_14 = (_e459.xz - _e461);
let _e464 = ldCross_f((&param_13), (&param_14));
let _e465 = (*L);
let _e467 = ldH;
let _e469 = ldU;
param_15 = _e469;
param_16 = (_e465.xz - _e467);
let _e470 = ldCross_f((&param_15), (&param_16));
let _e471 = (_e464 - _e470);
if (abs(_e471) < 0.00001f) {
phi_6864_ = 0.00001f;
} else {
phi_6864_ = _e471;
}
let _e475 = phi_6864_;
let _e476 = (_e464 / _e475);
let _e477 = (*P);
let _e479 = (*L);
let _e483 = ldE;
let _e484 = (mix(_e477.xz, _e479.xz, vec2(_e476)) - _e483);
X = _e484;
let _e486 = ((_e464 * _e470) >= 0f);
phi_1612_ = _e486;
if !(_e486) {
let _e489 = X[1u];
let _e491 = ldE[1u];
phi_1612_ = ((_e489 + _e491) > 0f);
}
let _e495 = phi_1612_;
if _e495 {
phi_6865_ = 1f;
} else {
let _e496 = (*r_1);
let _e499 = ldU;
param_17 = ((_e496 * _e476) + 0.002f);
param_18 = dot(_e484, _e499);
let _e501 = ldRise_f((&param_17), (&param_18));
phi_6865_ = _e501;
}
let _e503 = phi_6865_;
return _e503;
}
fn ldWrap_f(x_1: ptr<function, f32>) -> f32 {
var phi_6856_: f32;
let _e450 = ldRow;
if (_e450 > 0f) {
let _e452 = (*x_1);
let _e453 = ldPer;
let _e454 = (*x_1);
let _e455 = ldPer;
phi_6856_ = (_e452 - (_e453 * floor(((_e454 / _e455) + 0.5f))));
} else {
let _e461 = (*x_1);
phi_6856_ = _e461;
}
let _e463 = phi_6856_;
return _e463;
}
fn ldGapD_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_19: f32;
var v: vec2<f32>;
var phi_6857_: f32;
let _e453 = (*q_1)[0u];
param_19 = _e453;
let _e454 = ldWrap_f((&param_19));
(*q_1)[0u] = abs(_e454);
let _e456 = ldArch;
let _e457 = ldHw;
let _e458 = (_e456 * _e457);
let _e459 = (*q_1);
let _e460 = ldHw;
let _e462 = ldHi;
let _e465 = (_e459 - vec2<f32>((_e460 - _e458), (_e462 - _e458)));
v = _e465;
let _e466 = ldArch;
if (_e466 > 0f) {
let _e472 = v[0u];
let _e474 = v[1u];
phi_6857_ = ((length(max(_e465, vec2<f32>(0f, 0f))) - _e458) + min(max(_e472, _e474), 0f));
} else {
let _e478 = (*q_1)[0u];
let _e479 = ldHw;
let _e482 = (*q_1)[1u];
let _e483 = ldHi;
phi_6857_ = max((_e478 - _e479), (_e482 - _e483));
}
let _e487 = phi_6857_;
return _e487;
}
fn ldBars_f(q_2: ptr<function, vec2<f32>>, hw: ptr<function, f32>, hi: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var k: vec2<f32>;
var phi_6858_: vec2<f32>;
let _e456 = given.uOwn[7i];
if (_e456 == 0f) {
return 1f;
}
let _e458 = ldBar;
if (_e458 > 0f) {
let _e460 = (*hw);
let _e462 = (*hw);
let _e468 = (*hi);
phi_6858_ = vec2<f32>(((2f * _e460) / max(floor(((_e462 * 4.5454545f) + 0.5f)), 2f)), (_e468 * 0.25f));
} else {
phi_6858_ = vec2<f32>(1000f, 0.115f);
}
let _e472 = phi_6858_;
let _e473 = ldBar;
let _e476 = select(vec2<f32>(0f, 0.034f), vec2<f32>(0.016f, 0.016f), vec2((_e473 > 0f)));
let _e477 = (*q_2);
let _e478 = (*hw);
let _e487 = (*s);
let _e490 = (*s);
let _e496 = (*s);
k = (((vec2<f32>(1f, 1f) - smoothstep((_e476 - vec2(_e487)), (_e476 + vec2(_e490)), (abs((fract((((_e477 + vec2<f32>(_e478, 0f)) / _e472) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * _e472))) * _e476) / ((_e476 + (max((vec2(_e496) - _e476), vec2<f32>(0f, 0f)) * 0.5f)) + vec2<f32>(0.00001f, 0.00001f)));
let _e504 = ldBar;
let _e507 = k[0u];
let _e509 = k[1u];
return (1f - (abs(_e504) * max(_e507, _e509)));
}
fn noise_ff(p_4: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
let _e455 = (*p_4);
let _e456 = floor(_e455);
let _e457 = (*p_4);
let _e458 = fract(_e457);
f_1 = ((_e458 * _e458) * (vec2<f32>(3f, 3f) - (_e458 * 2f)));
param_20 = _e456;
let _e463 = hash21_f((&param_20));
param_21 = (_e456 + vec2<f32>(1f, 0f));
let _e465 = hash21_f((&param_21));
let _e467 = f_1[0u];
param_22 = (_e456 + vec2<f32>(0f, 1f));
let _e470 = hash21_f((&param_22));
param_23 = (_e456 + vec2<f32>(1f, 1f));
let _e472 = hash21_f((&param_23));
let _e473 = f_1[0u];
let _e476 = f_1[1u];
return mix(mix(_e463, _e465, _e467), mix(_e470, _e472, _e473), _e476);
}
fn ldRipple_f(q_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e452 = (*q_3);
let _e455 = given.uTime;
param_24 = ((_e452 * 3f) + vec2<f32>(0f, (0.13f * _e455)));
let _e459 = noise_ff((&param_24));
let _e460 = (*q_3);
param_25 = ((_e460 * 3f) + vec2<f32>(17f, (-0.11f * _e455)));
let _e465 = noise_ff((&param_25));
return (vec2<f32>(_e459, _e465) - vec2<f32>(0.5f, 0.5f));
}
fn ldDunes_f(q_4: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> f32 {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e456 = (*q_4)[1u];
let _e458 = (*q_4);
param_26 = (_e458 * 0.9f);
let _e460 = noise_ff((&param_26));
let _e463 = (*q_4);
param_27 = ((_e463 * vec2<f32>(1.3f, 3.1f)) + vec2<f32>(7f, 7f));
let _e466 = noise_ff((&param_27));
let _e471 = (*px);
let _e475 = (*q_4);
param_28 = ((_e475 * 0.7f) + vec2<f32>(3f, 3f));
let _e478 = noise_ff((&param_28));
let _e483 = (*q_4);
param_29 = (_e483 * 60f);
let _e485 = noise_ff((&param_29));
let _e487 = (*px);
return ((0.86f + (((0.3f * sin((((_e456 * 26f) + (5f * _e460)) + (2.4f * _e466)))) * (1f - smoothstep(0.02f, 0.12f, _e471))) * (0.4f + (0.8f * _e478)))) + ((0.16f * _e485) * (1f - smoothstep(0.005f, 0.03f, _e487))));
}
fn ldSky_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_30: vec2<f32>;
let _e452 = (*rd)[1u];
let _e454 = clamp((_e452 * 1.6f), 0f, 1f);
let _e457 = given.uKind[1i];
let _e461 = given.uKind[0i];
let _e467 = ldDay;
let _e470 = (*rd);
let _e473 = (*rd)[2u];
let _e478 = ((_e470.xy / vec2((abs(_e473) + 0.6f))) * 46f);
param_30 = floor(_e478);
let _e480 = hash21_f((&param_30));
let _e481 = ldDay;
let _e494 = given.uTime;
return ((mix((_e457 * _e457), ((_e461 * _e461) * 0.5f), vec3(sqrt(_e454))) * mix(0.14f, 0.9f, _e467)) + vec3(((((((1f - _e481) * 0.35f) * step(0.955f, _e480)) * _e454) * (1f - smoothstep(0f, 0.1f, length((fract(_e478) - vec2<f32>(0.5f, 0.5f)))))) * (0.7f + (0.3f * sin(((_e494 * 0.5f) + (_e480 * 900f))))))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e450 = (*n);
return fract((sin((_e450 * 127.1f)) * 43758.547f));
}
fn ldBlocks_f(q_5: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> f32 {
var param_31: f32;
var g: vec2<f32>;
var f_2: vec2<f32>;
var e: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
let _e460 = (*q_5)[1u];
let _e462 = floor((_e460 * 2.7777777f));
param_31 = (_e462 + 2f);
let _e464 = hash11_f((&param_31));
let _e466 = (*q_5)[0u];
let _e470 = (*q_5)[1u];
let _e472 = vec2<f32>(((_e466 * 1.3513514f) + (_e464 * 7f)), (_e470 * 2.7777777f));
g = _e472;
let _e474 = g[0u];
let _e478 = (fract(_e472) - vec2<f32>(0.5f, 0.5f));
f_2 = _e478;
e = ((vec2<f32>(0.5f, 0.5f) - abs(_e478)) * vec2<f32>(0.74f, 0.36f));
let _e483 = e[0u];
let _e485 = e[1u];
let _e487 = (*q_5);
param_32 = (_e487 * 14f);
let _e489 = noise_ff((&param_32));
param_33 = (vec2<f32>(floor(_e474), _e462) + vec2<f32>(9f, 9f));
let _e494 = hash21_f((&param_33));
let _e497 = (*q_5);
param_34 = (_e497 * 9f);
let _e499 = noise_ff((&param_34));
let _e502 = (*q_5);
param_35 = (_e502 * 31f);
let _e504 = noise_ff((&param_35));
let _e509 = f_2[1u];
let _e514 = f_2[1u];
let _e523 = (*px_1);
return ((((0.62f + (0.5f * _e494)) * ((0.72f + (0.35f * _e499)) + (0.25f * _e504))) * (1f + (0.28f * ((1f - smoothstep(0f, 0.05f, ((0.5f - _e509) * 0.36f))) - (1f - smoothstep(0f, 0.06f, ((0.5f + _e514) * 0.36f))))))) * mix(0.4f, 1f, smoothstep(0f, (0.014f + _e523), ((min(_e483, _e485) + (0.016f * (_e489 - 0.5f))) - 0.008f))));
}
fn ldRich_f(c_6: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e451 = (*c_6);
let _e454 = (*c_6);
let _e455 = (*k_1);
return max(mix(vec3(dot(_e451, vec3<f32>(0.3f, 0.59f, 0.11f))), _e454, vec3(_e455)), vec3<f32>(0f, 0f, 0f));
}
fn ldLamp_f(P_1: ptr<function, vec3<f32>>, N: ptr<function, vec3<f32>>, onFloor: ptr<function, f32>, a_1: ptr<function, f32>, col: ptr<function, vec3<f32>>, L_1: ptr<function, vec3<f32>>, foot: ptr<function, vec2<f32>>, back: ptr<function, f32>) -> vec3<f32> {
var d: vec3<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var X_1: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var g_1: vec3<f32>;
var phi_6866_: f32;
var phi_1897_: bool;
var phi_6867_: f32;
var phi_6871_: f32;
var phi_6875_: f32;
var phi_6874_: f32;
var phi_6873_: f32;
let _e467 = (*L_1);
let _e468 = (*P_1);
let _e469 = (_e467 - _e468);
d = _e469;
let _e471 = (*P_1)[2u];
let _e474 = d[2u];
let _e476 = (-(_e471) / max(_e474, 0.5f));
let _e477 = ldSoft;
let _e480 = (0.5f / ((_e477 * _e476) + 0.0015f));
let _e482 = (*P_1)[0u];
let _e484 = d[0u];
let _e486 = (_e482 + (_e484 * _e476));
let _e488 = inverseSqrt(dot(_e469, _e469));
let _e489 = (*L_1);
let _e491 = ldH;
let _e493 = ldU;
param_36 = _e493;
param_37 = (_e489.xz - _e491);
let _e494 = ldCross_f((&param_36), (&param_37));
let _e495 = (*a_1);
let _e496 = (*a_1);
if (abs((_e496 - _e494)) < 0.00001f) {
phi_6866_ = 0.00001f;
} else {
let _e500 = (*a_1);
phi_6866_ = (_e500 - _e494);
}
let _e503 = phi_6866_;
let _e504 = (_e495 / _e503);
let _e505 = (*P_1);
let _e509 = (_e505.xz + (_e469.xz * _e504));
X_1 = _e509;
let _e510 = (*a_1);
let _e512 = ((_e510 * _e494) >= 0f);
phi_1897_ = _e512;
if !(_e512) {
let _e515 = X_1[1u];
phi_1897_ = (_e515 > 0f);
}
let _e518 = phi_1897_;
if _e518 {
phi_6867_ = 1f;
} else {
let _e519 = ldE;
let _e521 = ldU;
let _e524 = ldSoft;
phi_6867_ = clamp((0.5f + ((dot((_e509 - _e519), _e521) * 0.5f) / ((_e524 * _e504) + 0.002f))), 0f, 1f);
}
let _e531 = phi_6867_;
let _e532 = ldHw;
let _e533 = ldForm;
phi_6875_ = 1f;
phi_6874_ = _e486;
phi_6873_ = _e532;
if _e533 {
let _e535 = (*P_1)[1u];
let _e537 = d[1u];
let _e539 = (_e535 + (_e537 * _e476));
let _e540 = ldArch;
let _e541 = ldHw;
let _e542 = (_e540 * _e541);
let _e543 = ldHi;
let _e546 = max(((_e539 - _e543) + _e542), 0f);
param_38 = _e486;
let _e547 = ldWrap_f((&param_38));
if (_e546 > 0f) {
let _e549 = ldHw;
phi_6871_ = ((_e549 - _e542) + sqrt(max(((_e542 * _e542) - (_e546 * _e546)), 0f)));
} else {
let _e557 = ldHw;
phi_6871_ = _e557;
}
let _e559 = phi_6871_;
let _e561 = ldSoft;
param_39 = vec2<f32>(_e547, _e539);
let _e565 = ldHw;
param_40 = _e565;
let _e566 = ldHi;
param_41 = _e566;
param_42 = (((_e561 * _e476) * 0.5f) + 0.004f);
let _e567 = ldBars_f((&param_39), (&param_40), (&param_41), (&param_42));
phi_6875_ = _e567;
phi_6874_ = _e547;
phi_6873_ = _e559;
}
let _e569 = phi_6875_;
let _e571 = phi_6874_;
let _e573 = phi_6873_;
let _e583 = (((clamp((0.5f + ((_e573 - _e571) * _e480)), 0f, 1f) * clamp(((_e571 + _e573) * _e480), 0f, 1f)) * _e531) * _e569);
let _e584 = (*onFloor);
let _e590 = (*L_1)[1u];
let _e598 = (*foot)[0u];
let _e600 = (*foot)[1u];
let _e602 = (*P_1);
let _e603 = (vec3<f32>(_e598, 0f, _e600) - _e602);
g_1 = _e603;
let _e604 = dot(_e603, _e603);
let _e606 = inverseSqrt((_e604 + 0.00001f));
let _e607 = (*col);
let _e608 = (*N);
let _e614 = g_1[1u];
let _e621 = (*back);
return (_e607 * ((_e583 * (((((((_e584 * _e583) * (3f - (2f * _e583))) * _e590) * _e488) * _e488) * _e488) * 25f)) + (((clamp(((dot(_e608, _e603) * _e606) + 0.1f), 0f, 1f) * clamp((0.15f - (_e614 * _e606)), 0f, 1f)) / (_e604 + 0.40001002f)) * _e621)));
}
fn ldAt_f(P_2: ptr<function, vec3<f32>>, N_1: ptr<function, vec3<f32>>, onFloor_1: ptr<function, f32>) -> vec3<f32> {
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var w_1: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: f32;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec2<f32>;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var g_2: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
let _e507 = (*P_2);
let _e509 = ldH;
let _e511 = ldU;
param_43 = _e511;
param_44 = (_e507.xz - _e509);
let _e512 = ldCross_f((&param_43), (&param_44));
let _e514 = given.uSpace;
let _e516 = (0.7f + (0.6f * _e514));
let _e517 = (0.42f * _e516);
let _e518 = ldWave;
w_1 = _e518;
let _e520 = w_1[0u];
let _e524 = w_1[1u];
let _e528 = (*P_2);
param_45 = _e528;
let _e529 = (*N_1);
param_46 = _e529;
let _e530 = (*onFloor_1);
param_47 = _e530;
param_48 = _e512;
let _e532 = ldRay[0i];
param_49 = _e532;
param_50 = vec3<f32>((-2.3f + (0.2f * _e520)), 1.75f, (2.1f + (0.12f * _e524)));
param_51 = vec2<f32>(1.17f, -0.981f);
param_52 = _e517;
let _e533 = ldLamp_f((&param_45), (&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52));
let _e534 = w_1[1u];
let _e538 = w_1[2u];
let _e542 = (*P_2);
param_53 = _e542;
let _e543 = (*N_1);
param_54 = _e543;
let _e544 = (*onFloor_1);
param_55 = _e544;
param_56 = _e512;
let _e546 = ldRay[1i];
param_57 = _e546;
param_58 = vec3<f32>((-4.3f + (0.2f * _e534)), 1.3f, (1.7f + (0.12f * _e538)));
param_59 = vec2<f32>(2.727f, -1.365f);
param_60 = _e517;
let _e547 = ldLamp_f((&param_53), (&param_54), (&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60));
let _e549 = w_1[2u];
let _e552 = w_1[0u];
let _e556 = (*P_2);
param_61 = _e556;
let _e557 = (*N_1);
param_62 = _e557;
let _e558 = (*onFloor_1);
param_63 = _e558;
param_64 = _e512;
let _e560 = ldRay[2i];
param_65 = _e560;
param_66 = vec3<f32>((-0.75f + (0.2f * _e549)), 1.9f, (2.5f + (0.12f * _e552)));
param_67 = vec2<f32>(0.618f, -0.901f);
param_68 = _e517;
let _e561 = ldLamp_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68));
let _e563 = w_1[0u];
let _e566 = w_1[1u];
let _e570 = (*P_2);
param_69 = _e570;
let _e571 = (*N_1);
param_70 = _e571;
let _e572 = (*onFloor_1);
param_71 = _e572;
param_72 = _e512;
let _e574 = ldRay[3i];
param_73 = _e574;
param_74 = vec3<f32>((-3.2f + (0.2f * _e563)), 1.6f, (2f + (0.12f * _e566)));
param_75 = vec2<f32>(1.806f, -1.185f);
param_76 = _e517;
let _e575 = ldLamp_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
let _e578 = ldRay[4i];
let _e580 = w_1[1u];
let _e583 = w_1[2u];
let _e588 = (*P_2);
param_77 = _e588;
let _e589 = (*N_1);
param_78 = _e589;
let _e590 = (*onFloor_1);
param_79 = _e590;
param_80 = _e512;
param_81 = (_e578 * 1.5f);
param_82 = vec3<f32>((-1.5f + (0.2f * _e580)), 0.9f, (2f + (0.12f * _e583)));
param_83 = vec2<f32>(0.989f, -1.028f);
param_84 = (_e516 * 0.23939998f);
let _e591 = ldLamp_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e593 = w_1[2u];
let _e596 = w_1[0u];
let _e600 = (*P_2);
param_85 = _e600;
let _e601 = (*N_1);
param_86 = _e601;
let _e602 = (*onFloor_1);
param_87 = _e602;
param_88 = _e512;
let _e603 = ldHome;
param_89 = _e603;
param_90 = vec3<f32>((-1.9f + (0.2f * _e593)), 1.45f, (2.2f + (0.12f * _e596)));
param_91 = vec2<f32>(0.961f, -0.915f);
param_92 = _e517;
let _e604 = ldLamp_f((&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e606 = (*P_2);
let _e607 = (vec3<f32>(0.3f, 1f, 0.02f) - _e606);
g_2 = _e607;
let _e608 = dot(_e607, _e607);
let _e610 = inverseSqrt((_e608 + 0.00001f));
let _e611 = ldMean;
let _e612 = (*N_1);
let _e617 = g_2[2u];
let _e624 = (*P_2);
param_93 = _e624;
param_94 = vec3<f32>(0.3f, 1f, 0.02f);
param_95 = 0.6f;
let _e625 = ldPast_f((&param_93), (&param_94), (&param_95));
return ((((((_e533 + _e547) + _e561) + _e575) + _e591) + _e604) + (_e611 * ((((clamp((dot(_e612, _e607) * _e610), 0f, 1f) * clamp(((_e617 * _e610) + 0.05f), 0f, 1f)) / (_e608 + 0.35001f)) * (0.15f + (0.85f * _e625))) * 0.9f)));
}
fn ldFade_f(q_6: ptr<function, f32>) -> f32 {
let _e450 = (*q_6);
let _e451 = (*q_6);
let _e452 = (*q_6);
return (1f / (1f + (_e450 * (1f + (_e451 * (0.5f + (0.2f * _e452)))))));
}
fn ldRoom_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, px_2: ptr<function, f32>, t: ptr<function, f32>, id: ptr<function, i32>, gl: ptr<function, vec3<f32>>) -> vec3<f32> {
var P_3: vec3<f32>;
var kn: vec2<f32>;
var q_7: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var st: vec4<f32>;
var sk: vec4<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: f32;
var rp: vec2<f32>;
var param_135: vec2<f32>;
var rr: vec3<f32>;
var far: vec3<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var phi_6887_: vec3<f32>;
var phi_6888_: f32;
var phi_6889_: f32;
var phi_6899_: vec3<f32>;
var phi_6896_: vec3<f32>;
var phi_6989_: vec3<f32>;
var phi_6991_: f32;
var phi_6992_: f32;
var phi_7005_: f32;
var phi_7003_: vec3<f32>;
var phi_7004_: f32;
var phi_7002_: vec3<f32>;
var phi_6998_: vec3<f32>;
var phi_7006_: f32;
var phi_7008_: vec3<f32>;
var phi_6893_: vec3<f32>;
var phi_6894_: vec3<f32>;
var phi_6903_: vec2<f32>;
var phi_6904_: vec2<f32>;
var phi_6907_: vec3<f32>;
var phi_6908_: vec3<f32>;
var phi_6909_: vec3<f32>;
var phi_6967_: vec2<f32>;
var phi_6968_: f32;
var phi_6975_: vec3<f32>;
var phi_6971_: f32;
var phi_6972_: f32;
var phi_6986_: vec3<f32>;
var phi_6920_: vec3<f32>;
var phi_6928_: f32;
var phi_6927_: vec3<f32>;
var phi_6961_: f32;
var phi_6956_: f32;
var phi_6945_: vec3<f32>;
var phi_6931_: f32;
var phi_6946_: f32;
var phi_6947_: vec3<f32>;
var phi_6957_: vec3<f32>;
let _e523 = (*ro);
let _e524 = (*rd_1);
let _e525 = (*t);
let _e527 = (_e523 + (_e524 * _e525));
P_3 = _e527;
let _e528 = ldMean;
let _e530 = (vec3<f32>(0.0075f, 0.008f, 0.0145f) + (_e528 * 0.01f));
let _e531 = ldDay;
phi_6899_ = vec3<f32>(1f, 1f, 1f);
phi_6896_ = _e530;
if (_e531 > 0f) {
let _e533 = (*id);
if (_e533 == 3i) {
let _e537 = given.uKind[0i];
let _e540 = given.uKind[2i];
let _e541 = ldSand;
phi_6887_ = mix(_e537, _e540, vec3(_e541));
} else {
let _e546 = given.uKind[1i];
phi_6887_ = _e546;
}
let _e548 = phi_6887_;
let _e552 = ldDay;
let _e555 = ldDay;
let _e557 = (*id);
if (_e557 == 3i) {
phi_6889_ = 0.62f;
} else {
let _e559 = (*id);
if (_e559 == 4i) {
phi_6888_ = 0.5f;
} else {
let _e562 = P_3[1u];
phi_6888_ = (0.36f + (0.07f * _e562));
}
let _e566 = phi_6888_;
phi_6889_ = _e566;
}
let _e568 = phi_6889_;
let _e570 = (*id);
phi_6899_ = mix(vec3<f32>(1f, 1f, 1f), (_e548 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e548 * 0.95f))), vec3(_e552));
phi_6896_ = (_e530 + (((vec3<f32>(1f, 0.98f, 0.95f) * _e555) * _e568) * select(1f, 0.9f, (_e570 > 4i))));
}
let _e576 = phi_6899_;
let _e578 = phi_6896_;
let _e579 = (*rd_1);
let _e581 = ldN;
let _e583 = sign(dot(_e579.xz, _e581));
let _e584 = (*id);
if (_e584 > 4i) {
let _e587 = ldH;
let _e589 = ldU;
let _e590 = dot((_e527.xz - _e587), _e589);
let _e591 = (*id);
if (_e591 == 6i) {
let _e594 = ldU[0u];
let _e596 = ldU[1u];
phi_6989_ = vec3<f32>(_e594, 0f, _e596);
} else {
let _e599 = ldN[0u];
let _e603 = ldN[1u];
phi_6989_ = vec3<f32>((-(_e599) * _e583), 0f, (-(_e603) * _e583));
}
let _e608 = phi_6989_;
let _e609 = (_e578 * 1.3f);
let _e610 = ldE;
let _e611 = ldU;
let _e614 = ldN;
kn = ((_e610 - (_e611 * 0.075f)) - ((_e614 * 0.06f) * _e583));
let _e618 = (*id);
if (_e618 == 7i) {
let _e621 = kn[0u];
let _e623 = kn[1u];
let _e626 = ((_e527 - vec3<f32>(_e621, 1f, _e623)) * 30f);
let _e628 = ldU;
let _e630 = clamp(dot(_e626.xz, _e628), 0f, 1f);
let _e631 = (_e630 * _e630);
let _e633 = (*gl);
let _e638 = given.uKind[3i];
let _e640 = given.uKeys;
let _e643 = (*rd_1);
phi_7004_ = 0.45f;
phi_7002_ = (_e609 + (((_e633 * (_e631 * _e631)) * 0.7f) + (((_e638 * _e640) * 0.15f) * clamp(dot(_e626, -(_e643)), 0f, 1f))));
phi_6998_ = _e626;
} else {
let _e650 = (*id);
if (_e650 == 5i) {
let _e653 = P_3[1u];
let _e654 = (_e653 < 0.98f);
let _e655 = (_e590 - 0.45f);
if _e654 {
let _e658 = P_3[1u];
phi_6991_ = (abs((_e658 - 0.52f)) - 0.33f);
} else {
let _e662 = P_3[1u];
phi_6991_ = (abs((_e662 - 1.58f)) - 0.5f);
}
let _e667 = phi_6991_;
q_7 = vec2<f32>((abs(_e655) - 0.3f), _e667);
let _e670 = q_7[0u];
let _e672 = q_7[1u];
let _e673 = max(_e670, _e672);
let _e674 = (*px_2);
let _e675 = (*t);
let _e677 = (*rd_1);
let _e679 = ldN;
let _e683 = ((_e674 * _e675) / max(abs(dot(_e677.xz, _e679)), 0.1f));
let _e684 = (_e683 + 0.005f);
param_96 = _e684;
param_97 = (_e673 + 0.02f);
let _e686 = ldRise_f((&param_96), (&param_97));
param_98 = _e684;
param_99 = (_e673 - 0.004f);
let _e688 = ldRise_f((&param_98), (&param_99));
let _e690 = q_7[0u];
let _e691 = q_7[1u];
if (_e690 > _e691) {
phi_6992_ = sign(_e655);
} else {
let _e694 = P_3[1u];
phi_6992_ = (0.8f * sign((_e694 - select(1.58f, 0.52f, _e654))));
}
let _e700 = phi_6992_;
param_100 = _e683;
param_101 = (-0.016f - _e673);
let _e703 = ldRise_f((&param_100), (&param_101));
let _e712 = P_3[1u];
let _e714 = vec2<f32>((_e590 - 0.815f), (_e712 - 0.985f));
param_102 = (dot(_e714, _e714) * 900f);
let _e717 = ldFade_f((&param_102));
let _e721 = (*gl);
param_103 = ((0.9f - _e590) * 110f);
let _e725 = ldFade_f((&param_103));
phi_7005_ = ((0.62f * ((1f - (0.14f * _e703)) * (1f + ((0.5f * _e700) * (_e686 - _e688))))) * (1f - (0.4f * _e717)));
phi_7003_ = (_e609 + ((_e721 * 0.3f) * _e725));
} else {
let _e728 = (*gl);
let _e731 = given.uKeys;
phi_7005_ = 0.62f;
phi_7003_ = (_e609 + ((_e728 * 0.15f) * (1f + _e731)));
}
let _e736 = phi_7005_;
let _e738 = phi_7003_;
phi_7004_ = _e736;
phi_7002_ = _e738;
phi_6998_ = _e608;
}
let _e740 = phi_7004_;
let _e742 = phi_7002_;
let _e744 = phi_6998_;
let _e745 = (vec3<f32>(1.2f, 0f, -1.3f) - _e527);
let _e746 = dot(_e745, _e745);
let _e747 = ldMean;
let _e760 = ldDay;
let _e762 = (*id);
phi_7006_ = _e740;
if ((_e760 > 0f) && (_e762 < 9i)) {
let _e765 = (*id);
let _e768 = ldDay;
phi_7006_ = (_e740 * mix(1f, select(1.15f, 0.6f, (_e765 == 7i)), _e768));
}
let _e772 = phi_7006_;
let _e773 = (*id);
if (_e773 < 9i) {
let _e778 = given.uKind[2i];
let _e781 = ldDay;
phi_7008_ = (((_e742 + (((_e747 * clamp((0.3f + ((0.7f * dot(_e744, _e745)) * inverseSqrt(_e746))), 0f, 1f)) / vec3((_e746 + 0.8f))) * 0.3f)) * _e772) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e778 * 0.8f)), vec3((_e781 * 0.8f))));
} else {
let _e786 = (*gl);
let _e787 = ldHi;
let _e789 = P_3[1u];
let _e792 = (*rd_1)[1u];
let _e796 = (*rd_1)[2u];
phi_7008_ = (_e786 * (0.2f + (0.4f * smoothstep(0f, 0.2f, (((_e787 - _e789) / max(_e792, 0.001f)) * _e796)))));
}
let _e803 = phi_7008_;
return _e803;
}
let _e804 = (*id);
if (_e804 == 1i) {
phi_6894_ = vec3<f32>(0f, 0f, -1f);
} else {
let _e806 = (*id);
if (_e806 == 2i) {
phi_6893_ = vec3<f32>(1f, 0f, 0f);
} else {
let _e808 = (*id);
phi_6893_ = select(vec3<f32>(0f, -1f, 0f), vec3<f32>(0f, 1f, 0f), vec3((_e808 == 3i)));
}
let _e813 = phi_6893_;
phi_6894_ = _e813;
}
let _e815 = phi_6894_;
let _e816 = (*id);
param_104 = _e527;
param_105 = _e815;
param_106 = select(0f, 1f, (_e816 == 3i));
let _e819 = ldAt_f((&param_104), (&param_105), (&param_106));
let _e820 = (_e578 + _e819);
let _e823 = P_3[2u];
let _e824 = (_e823 * 6.060606f);
let _e825 = floor(_e824);
param_107 = vec2<f32>(_e825, 7f);
let _e827 = hash21_f((&param_107));
let _e829 = P_3[0u];
let _e832 = ((_e829 * 0.43478262f) + (_e827 * 7f));
param_108 = vec2<f32>(floor(_e832), (_e825 + 60f));
let _e836 = hash21_f((&param_108));
let _e837 = (*id);
if (_e837 == 3i) {
let _e839 = P_3[0u];
let _e843 = P_3[2u];
phi_6904_ = vec2<f32>(((_e839 * 4f) + (_e836 * 50f)), ((_e843 * 90f) + (_e827 * 31f)));
} else {
let _e848 = (*id);
if (_e848 == 2i) {
phi_6903_ = _e527.zy;
} else {
phi_6903_ = _e527.xy;
}
let _e853 = phi_6903_;
phi_6904_ = ((_e853 * vec2<f32>(1.3f, 0.8f)) + vec2<f32>(3f, 3f));
}
let _e857 = phi_6904_;
param_109 = _e857;
let _e858 = noise_ff((&param_109));
let _e859 = (*id);
phi_6907_ = _e820;
if (_e859 != 2i) {
let _e861 = P_3[0u];
let _e863 = ldRow;
let _e864 = ldAir;
param_110 = (max(((_e861 + 2.7f) + (12f * max(_e863, _e864))), 0f) * 2.2f);
let _e870 = ldFade_f((&param_110));
phi_6907_ = (_e820 * (1f - (0.45f * _e870)));
}
let _e875 = phi_6907_;
let _e876 = (*id);
phi_6908_ = _e875;
if (_e876 != 1i) {
let _e878 = P_3[2u];
param_111 = (_e878 * -2.2f);
let _e881 = ldFade_f((&param_111));
let _e883 = P_3[0u];
param_112 = _e883;
let _e884 = ldWrap_f((&param_112));
let _e886 = ldHw;
phi_6908_ = (_e875 * (1f - ((0.4f * _e881) * smoothstep(0.3f, 1.2f, ((abs(_e884) - _e886) + 0.46f)))));
}
let _e894 = phi_6908_;
let _e895 = (*id);
phi_6909_ = _e894;
if (_e895 != 4i) {
let _e898 = P_3[1u];
param_113 = ((2.95f - _e898) * 2.5f);
let _e901 = ldFade_f((&param_113));
phi_6909_ = (_e894 * (1f - (0.3f * _e901)));
}
let _e906 = phi_6909_;
let _e907 = (*id);
if (_e907 != 3i) {
param_114 = _e906;
param_115 = 1.5f;
let _e909 = ldRich_f((&param_114), (&param_115));
let _e912 = ((vec3<f32>(0.62f, 0.6f, 0.59f) * _e576) * (0.96f + (0.08f * _e858)));
let _e913 = ldStone;
let _e915 = (*id);
phi_6975_ = _e912;
if ((_e913 > 0f) && (_e915 != 4i)) {
let _e918 = (*id);
if (_e918 == 2i) {
phi_6967_ = _e527.zy;
} else {
phi_6967_ = _e527.xy;
}
let _e923 = phi_6967_;
let _e925 = (*px_2);
let _e926 = (*t);
param_116 = (_e923 + vec2<f32>(0.07f, 0.07f));
param_117 = (_e925 * _e926);
let _e928 = ldBlocks_f((&param_116), (&param_117));
let _e929 = ldStone;
let _e930 = (*id);
if (_e930 == 1i) {
param_118 = _e527.xy;
let _e933 = ldGapD_f((&param_118));
phi_6968_ = _e933;
} else {
phi_6968_ = 1f;
}
let _e935 = phi_6968_;
phi_6975_ = (_e912 * mix(1f, _e928, (_e929 * smoothstep(0.09f, 0.13f, _e935))));
}
let _e941 = phi_6975_;
let _e942 = (*id);
if (_e942 == 1i) {
param_119 = _e527.xy;
let _e945 = ldGapD_f((&param_119));
phi_6971_ = _e945;
} else {
phi_6971_ = 9f;
}
let _e947 = phi_6971_;
let _e948 = (*px_2);
let _e949 = (*t);
let _e951 = (*rd_1);
let _e956 = P_3[0u];
param_120 = _e956;
let _e957 = ldWrap_f((&param_120));
let _e959 = ldHw;
let _e962 = P_3[1u];
let _e963 = ldHi;
if ((abs(_e957) - _e959) > (_e962 - _e963)) {
phi_6972_ = sign(_e957);
} else {
phi_6972_ = 1f;
}
let _e968 = phi_6972_;
let _e970 = (0.5f / (((_e948 * _e949) / max(abs(dot(_e951, _e815)), 0.1f)) + 0.003f));
st = clamp((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) + ((vec4(_e947) - vec4<f32>(0.018f, 0.03f, 0.09f, 0.102f)) * _e970)), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e976 = P_3[1u];
sk = clamp((vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f) + ((vec4(_e976) - vec4<f32>(0.15f, 0.168f, 0.178f, 0.19f)) * _e970)), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e985 = clamp((0.5f + ((0.12f - _e947) * _e970)), 0f, 1f);
param_121 = (max((_e947 - 0.12f), 0f) * 26f);
let _e989 = ldFade_f((&param_121));
let _e994 = st[0u];
let _e996 = st[1u];
let _e1000 = st[2u];
let _e1002 = st[3u];
let _e1012 = ldInk[4i];
param_122 = (max(_e947, 0f) * 120f);
let _e1018 = ldFade_f((&param_122));
let _e1020 = (_e909 + (((_e578 + (_e1012 * 0.4f)) * _e985) * _e1018));
let _e1021 = ldAir;
let _e1022 = ldStone;
let _e1028 = sk[3u];
let _e1032 = sk[0u];
let _e1034 = sk[1u];
let _e1039 = sk[2u];
let _e1040 = sk[3u];
let _e1046 = P_3[1u];
param_123 = (_e1046 * 30f);
let _e1048 = ldFade_f((&param_123));
let _e1052 = ((_e941 * (mix((1f - (0.4f * _e989)), 1.14f, _e985) * (1f - (_e985 * ((0.4f * (_e994 - _e996)) + ((0.3f * (_e1000 - _e1002)) * _e968)))))) * ((1f + ((((1f - max(_e1021, _e1022)) * (1f - _e985)) * (1f - _e1028)) * ((0.12f - (0.5f * (_e1032 - _e1034))) + (0.35f * (_e1039 - _e1040))))) * (1f - (0.4f * _e1048))));
let _e1053 = ldAir;
if (_e1053 > 0f) {
let _e1055 = (*rd_1);
param_124 = _e1055;
let _e1056 = ldSky_f((&param_124));
let _e1058 = (*rd_1)[1u];
phi_6986_ = _e1056;
if (_e1058 < 0f) {
let _e1061 = (*ro)[1u];
let _e1063 = (*rd_1)[1u];
let _e1064 = (-(_e1061) / _e1063);
let _e1065 = (*ro);
let _e1067 = (*rd_1);
let _e1073 = given.uKind[0i];
let _e1076 = given.uKind[2i];
let _e1077 = ldSand;
let _e1079 = mix(_e1073, _e1076, vec3(_e1077));
let _e1083 = ldDay;
let _e1087 = ldMean;
let _e1090 = ldDay;
let _e1095 = (*px_2);
let _e1097 = (*rd_1)[1u];
param_125 = (_e1065.xz + (_e1067.xz * _e1064));
param_126 = ((_e1095 * _e1064) / max(-(_e1097), 0.02f));
let _e1101 = ldDunes_f((&param_125), (&param_126));
let _e1102 = ldSand;
let _e1106 = (*rd_1)[0u];
let _e1107 = (*rd_1)[1u];
let _e1110 = (*rd_1)[2u];
param_127 = vec3<f32>(_e1106, -(_e1107), _e1110);
let _e1112 = ldSky_f((&param_127));
let _e1114 = ldWater;
let _e1117 = (*rd_1)[0u];
let _e1118 = (*rd_1)[2u];
param_128 = vec3<f32>(_e1117, 0f, _e1118);
let _e1120 = ldSky_f((&param_128));
phi_6986_ = mix(_e1120, mix((((vec3<f32>(0.6f, 0.55f, 0.48f) * mix(vec3<f32>(1f, 1f, 1f), (_e1079 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1079 * 0.95f))), vec3(_e1083))) * ((vec3<f32>(0.01f, 0.01f, 0.01f) + (_e1087 * 0.05f)) + vec3((_e1090 * 0.62f)))) * mix(1f, _e1101, _e1102)), (_e1112 * 0.7f), vec3(_e1114)), vec3(exp((-0.03f * _e1064))));
}
let _e1126 = phi_6986_;
let _e1128 = ldAir;
let _e1130 = ldAir;
return mix(_e1126, (_e1052 * _e1020), vec3(((1f - _e1128) + (_e1130 * _e985))));
}
return (_e1052 * _e1020);
}
let _e1136 = ldAir;
phi_6920_ = _e906;
if (_e1136 > 0f) {
let _e1138 = ldAir;
phi_6920_ = mix(_e906, _e820, vec3(_e1138));
}
let _e1142 = phi_6920_;
let _e1148 = (*px_2);
let _e1149 = (*t);
let _e1152 = (*rd_1)[1u];
let _e1155 = ((_e1148 * _e1149) / max(-(_e1152), 0.05f));
let _e1158 = (abs((fract(_e824) - 0.5f)) * 0.165f);
param_129 = (_e1155 * 0.7f);
param_130 = (_e1158 + -0.0785f);
let _e1161 = ldRise_f((&param_129), (&param_130));
let _e1162 = (*px_2);
let _e1163 = (*t);
param_131 = (_e1162 * _e1163);
param_132 = (abs(((fract(_e832) - 0.5f) * 2.3f)) - 1.148f);
let _e1167 = ldRise_f((&param_131), (&param_132));
let _e1175 = ((clamp((_e1161 + (0.5f * _e1167)), 0f, 1f) * 0.8f) * min(1f, (0.012f / max(_e1155, 0.001f))));
let _e1178 = mix(0.5f, _e858, (1f - smoothstep(0.02f, 0.1f, _e1155)));
let _e1185 = (((mix(vec3<f32>(0.46f, 0.375f, 0.31f), vec3<f32>(0.58f, 0.49f, 0.42f), vec3(_e836)) * (0.8f + (0.4f * _e1178))) * _e1142) * _e576);
let _e1186 = ldSand;
phi_6928_ = _e1175;
phi_6927_ = _e1185;
if (_e1186 > 0f) {
param_133 = _e527.xz;
param_134 = _e1155;
let _e1191 = ldDunes_f((&param_133), (&param_134));
let _e1193 = ldSand;
let _e1196 = ldSand;
phi_6928_ = (_e1175 * (1f - _e1196));
phi_6927_ = mix(_e1185, (((vec3<f32>(0.6f, 0.55f, 0.48f) * _e576) * _e1142) * _e1191), vec3(_e1193));
}
let _e1200 = phi_6928_;
let _e1202 = phi_6927_;
rp = vec2<f32>(0f, 0f);
let _e1203 = ldWater;
phi_6961_ = _e1200;
phi_6956_ = _e1178;
phi_6945_ = _e1202;
phi_6931_ = _e836;
if (_e1203 > 0f) {
param_135 = (_e527.xz * vec2<f32>(1f, 2.4f));
let _e1207 = ldRipple_f((&param_135));
let _e1209 = given.uLow;
let _e1213 = ldWater;
rp = ((_e1207 * (0.05f + (0.1f * _e1209))) * _e1213);
let _e1216 = ldWater;
let _e1219 = ldWater;
let _e1222 = ldWater;
let _e1224 = ldWater;
phi_6961_ = (_e1200 * (1f - _e1219));
phi_6956_ = mix(_e1178, 0.5f, _e1224);
phi_6945_ = mix(_e1202, (_e1202 * 0.22f), vec3(_e1216));
phi_6931_ = mix(_e836, 0.5f, _e1222);
}
let _e1227 = phi_6961_;
let _e1229 = phi_6956_;
let _e1231 = phi_6945_;
let _e1233 = phi_6931_;
let _e1235 = (*rd_1)[0u];
let _e1237 = rp[0u];
let _e1239 = (*rd_1)[1u];
let _e1241 = rp[1u];
let _e1246 = (*rd_1)[2u];
let _e1248 = vec3<f32>((_e1235 + _e1237), abs((_e1239 + (_e1241 * 0.6f))), max(_e1246, 0.01f));
rr = _e1248;
let _e1249 = P_3[2u];
let _e1251 = rr[2u];
far = (_e527 - (_e1248 * (_e1249 / _e1251)));
let _e1256 = far[1u];
let _e1258 = P_3[1u];
let _e1261 = rr[1u];
let _e1269 = ldWater;
let _e1272 = ((0.012f + ((0.1f * ((_e1256 - _e1258) / max(_e1261, 0.01f))) * (0.7f + (0.6f * _e1233)))) * (1f - (0.8f * _e1269)));
let _e1274 = far[0u];
param_136 = _e1274;
let _e1275 = ldWrap_f((&param_136));
far[0u] = _e1275;
let _e1276 = ldHw;
let _e1277 = far[0u];
param_137 = _e1272;
param_138 = (_e1276 - _e1277);
let _e1279 = ldRise_f((&param_137), (&param_138));
let _e1281 = far[0u];
let _e1282 = ldHw;
let _e1287 = ldHi;
let _e1288 = far[1u];
param_139 = (_e1272 * 2.2f);
param_140 = (_e1287 - _e1288);
let _e1290 = ldRise_f((&param_139), (&param_140));
let _e1292 = far;
param_141 = _e527;
param_142 = (_e1292 + (_e1248 * 0.02f));
param_143 = _e1272;
let _e1295 = ldPast_f((&param_141), (&param_142), (&param_143));
let _e1296 = (((_e1279 * smoothstep(0f, (2f * _e1272), (_e1281 + _e1282))) * _e1290) * _e1295);
let _e1297 = rr[1u];
let _e1298 = (1f - _e1297);
let _e1299 = (_e1298 * _e1298);
let _e1300 = ldForm;
phi_6946_ = _e1296;
if _e1300 {
let _e1302 = far;
param_144 = _e1302.xy;
let _e1304 = ldGapD_f((&param_144));
let _e1307 = far;
param_145 = _e1307.xy;
let _e1309 = ldHw;
param_146 = _e1309;
let _e1310 = ldHi;
param_147 = _e1310;
param_148 = _e1272;
let _e1311 = ldBars_f((&param_145), (&param_146), (&param_147), (&param_148));
phi_6946_ = (_e1296 * ((1f - smoothstep(-(_e1272), _e1272, _e1304)) * _e1311));
}
let _e1315 = phi_6946_;
let _e1316 = ldWater;
phi_6947_ = _e1231;
if (_e1316 > 0f) {
let _e1319 = far;
param_149 = vec3<f32>(_e1319.x, _e1319.y, -0.02f);
param_150 = vec3<f32>(0f, 0f, -1f);
param_151 = 0f;
let _e1324 = ldAt_f((&param_149), (&param_150), (&param_151));
param_152 = _e1324;
param_153 = 1.5f;
let _e1325 = ldRich_f((&param_152), (&param_153));
param_154 = _e1248;
let _e1328 = ldSky_f((&param_154));
let _e1329 = ldAir;
let _e1332 = (*gl);
let _e1335 = ldWater;
phi_6947_ = mix(_e1231, mix(mix(((_e576 * 0.55f) * (_e578 + _e1325)), _e1328, vec3(_e1329)), _e1332, vec3(_e1315)), vec3((_e1335 * (0.12f + ((0.75f * _e1299) * _e1298)))));
}
let _e1343 = phi_6947_;
let _e1344 = ldAir;
phi_6957_ = _e1343;
if (_e1344 > 0f) {
let _e1346 = (*rd_1)[0u];
let _e1347 = (*rd_1)[2u];
param_155 = vec3<f32>(_e1346, 0f, _e1347);
let _e1349 = ldSky_f((&param_155));
let _e1350 = ldAir;
let _e1351 = (*t);
phi_6957_ = mix(_e1343, _e1349, vec3((_e1350 * (1f - exp((-0.03f * _e1351))))));
}
let _e1359 = phi_6957_;
let _e1360 = (*gl);
let _e1362 = ldSand;
return ((_e1359 + (((((_e1360 * _e1315) * (1f - _e1362)) * (0.03f + (((0.6f * _e1299) * _e1299) * _e1298))) * (0.6f + (0.4f * _e1233))) * (0.7f + (0.6f * _e1229)))) * (1f - _e1227));
}
fn ldMax_f(c_7: ptr<function, vec3<f32>>) -> f32 {
let _e451 = (*c_7)[0u];
let _e453 = (*c_7)[1u];
let _e455 = (*c_7)[2u];
return max(_e451, max(_e453, _e455));
}
fn ldVeil_f(c_8: ptr<function, vec4<f32>>, ink: ptr<function, vec3<f32>>, d_1: ptr<function, vec2<f32>>) {
var param_156: f32;
var param_157: vec3<f32>;
let _e454 = (*d_1);
(*d_1) = (_e454 * vec2<f32>(0.55f, 2.1f));
let _e456 = (*d_1);
let _e457 = (*d_1);
param_156 = dot(_e456, _e457);
let _e459 = ldFade_f((&param_156));
let _e462 = (*ink);
let _e463 = (_e462 * 2.2f);
let _e464 = (*ink);
param_157 = _e464;
let _e465 = ldMax_f((&param_157));
let _e472 = (*c_8);
(*c_8) = (_e472 + (vec4<f32>(_e463.x, _e463.y, _e463.z, (_e465 * 1.9f)) * (0.5f + (1.8f * _e459))));
return;
}
fn ldGlow_f(q_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var c4_: vec4<f32>;
var param_158: vec4<f32>;
var param_159: vec3<f32>;
var param_160: vec2<f32>;
var param_161: vec4<f32>;
var param_162: vec3<f32>;
var param_163: vec2<f32>;
var param_164: vec4<f32>;
var param_165: vec3<f32>;
var param_166: vec2<f32>;
var param_167: vec4<f32>;
var param_168: vec3<f32>;
var param_169: vec2<f32>;
var param_170: vec4<f32>;
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: vec3<f32>;
var param_175: f32;
var param_176: f32;
let _e471 = ldDusk[0i];
let _e473 = ldDusk[1i];
let _e475 = (*q_8)[1u];
let _e478 = mix(_e471, _e473, vec3(smoothstep(-0.1f, 0.95f, _e475)));
let _e483 = (vec4<f32>(_e478.x, _e478.y, _e478.z, 1f) * 0.6f);
c4_ = _e483;
let _e484 = (*q_8);
let _e487 = ldWave[0u];
param_158 = _e483;
let _e491 = ldInk[0i];
param_159 = _e491;
param_160 = ((_e484 - vec2<f32>(0.6f, 0.74f)) - (vec2<f32>(0.2f, 0.06f) * _e487));
ldVeil_f((&param_158), (&param_159), (&param_160));
let _e492 = param_158;
c4_ = _e492;
let _e493 = (*q_8);
let _e496 = ldWave[1u];
param_161 = _e492;
let _e500 = ldInk[1i];
param_162 = _e500;
param_163 = ((_e493 - vec2<f32>(0.1f, 1f)) - (vec2<f32>(0.2f, 0.06f) * _e496));
ldVeil_f((&param_161), (&param_162), (&param_163));
let _e501 = param_161;
c4_ = _e501;
let _e502 = (*q_8);
let _e505 = ldWave[2u];
param_164 = _e501;
let _e509 = ldInk[2i];
param_165 = _e509;
param_166 = ((_e502 - vec2<f32>(0.8f, 0.06f)) - (vec2<f32>(0.2f, 0.06f) * _e505));
ldVeil_f((&param_164), (&param_165), (&param_166));
let _e510 = param_164;
c4_ = _e510;
let _e511 = (*q_8);
let _e513 = ldWave[0u];
param_167 = _e510;
let _e517 = ldInk[3i];
param_168 = _e517;
param_169 = ((_e511 - vec2<f32>(0.2f, 0.42f)) - (vec2<f32>(0.2f, 0.06f) * _e513));
ldVeil_f((&param_167), (&param_168), (&param_169));
let _e518 = param_167;
c4_ = _e518;
let _e519 = (*q_8);
let _e521 = ldWave[1u];
param_170 = _e518;
let _e525 = ldInk[4i];
param_171 = _e525;
param_172 = ((_e519 - vec2<f32>(0.9f, 0.22f)) - (vec2<f32>(0.2f, 0.06f) * _e521));
ldVeil_f((&param_170), (&param_171), (&param_172));
let _e526 = param_170;
c4_ = _e526;
let _e529 = c4_[3u];
let _e530 = (*q_8)[1u];
let _e532 = given.uCue;
let _e536 = ((_e530 - (1.2f * (1f - _e532))) * 2.2f);
param_173 = (_e536 * _e536);
let _e538 = ldFade_f((&param_173));
let _e540 = ((_e532 * _e538) * 2f);
let _e543 = (_e529 + _e540);
param_174 = ((_e526.xyz + (vec3<f32>(1.2f, 0.6f, 0.27f) * _e540)) / vec3(_e543));
param_175 = 1.15f;
let _e546 = ldRich_f((&param_174), (&param_175));
param_176 = ((_e543 - 0.6f) * 0.6f);
let _e549 = ldFade_f((&param_176));
let _e554 = given.uMic;
let _e558 = given.uLow;
return (_e546 * (((0.72f + (0.6f * (1f - _e549))) + (0.2f * _e554)) + (0.1f * _e558)));
}
fn ldMeet_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>) -> vec2<f32> {
var r_2: vec2<f32>;
var q_9: vec2<f32>;
var param_177: vec2<f32>;
var o: vec2<f32>;
var ta: vec2<f32>;
var tb: vec2<f32>;
var kn_1: vec2<f32>;
var phi_6876_: vec2<f32>;
var phi_6877_: f32;
var phi_6878_: f32;
var phi_6879_: f32;
var phi_2450_: bool;
var phi_6880_: bool;
var phi_2452_: bool;
var phi_6881_: f32;
var phi_2567_: bool;
var phi_2576_: bool;
var phi_2584_: bool;
var phi_2653_: bool;
var phi_6886_: vec2<f32>;
let _e459 = (*rd_2)[2u];
if (_e459 > 0.0001f) {
let _e462 = (*ro_1)[2u];
let _e464 = (*rd_2)[2u];
phi_6876_ = vec2<f32>((-(_e462) / _e464), 1f);
} else {
phi_6876_ = vec2<f32>(10000f, 0f);
}
let _e468 = phi_6876_;
r_2 = _e468;
let _e470 = (*rd_2)[0u];
if (_e470 < -0.0001f) {
let _e472 = ldRow;
let _e473 = ldAir;
let _e479 = given.uOwn[0i];
let _e484 = (*ro_1)[0u];
let _e486 = (*rd_2)[0u];
phi_6877_ = ((((-2.7f - (12f * max(_e472, _e473))) - (0.6f * max(_e479, 0f))) - _e484) / _e486);
} else {
phi_6877_ = 10000f;
}
let _e489 = phi_6877_;
let _e491 = r_2[0u];
if (_e489 < _e491) {
r_2 = vec2<f32>(_e489, 2f);
}
let _e495 = (*rd_2)[1u];
if (_e495 < -0.0001f) {
let _e498 = (*ro_1)[1u];
let _e500 = (*rd_2)[1u];
phi_6878_ = (-(_e498) / _e500);
} else {
phi_6878_ = 10000f;
}
let _e503 = phi_6878_;
let _e504 = r_2[0u];
if (_e503 < _e504) {
r_2 = vec2<f32>(_e503, 3f);
}
let _e507 = (*rd_2)[1u];
if (_e507 > 0.0001f) {
let _e510 = (*ro_1)[1u];
let _e512 = (*rd_2)[1u];
phi_6879_ = ((2.95f - _e510) / _e512);
} else {
phi_6879_ = 10000f;
}
let _e515 = phi_6879_;
let _e516 = r_2[0u];
if (_e515 < _e516) {
r_2 = vec2<f32>(_e515, 4f);
}
let _e519 = (*ro_1);
let _e521 = (*rd_2);
let _e523 = r_2[0u];
let _e525 = (_e519.xy + (_e521.xy * _e523));
q_9 = _e525;
let _e527 = r_2[1u];
let _e528 = (_e527 == 1f);
phi_2452_ = _e528;
if _e528 {
let _e529 = ldForm;
if _e529 {
param_177 = _e525;
let _e530 = ldGapD_f((&param_177));
phi_6880_ = (_e530 < 0f);
} else {
let _e533 = q_9[0u];
let _e535 = ldHw;
let _e536 = (abs(_e533) < _e535);
phi_2450_ = _e536;
if _e536 {
let _e538 = q_9[1u];
let _e539 = ldHi;
phi_2450_ = (_e538 < _e539);
}
let _e542 = phi_2450_;
phi_6880_ = _e542;
}
let _e544 = phi_6880_;
phi_2452_ = _e544;
}
let _e546 = phi_2452_;
if _e546 {
let _e547 = ldArch;
if (_e547 > 0f) {
phi_6881_ = 8f;
} else {
let _e549 = ldHi;
let _e551 = q_9[1u];
let _e553 = (*rd_2)[2u];
let _e555 = (*rd_2)[1u];
phi_6881_ = select(8f, 9f, (((_e549 - _e551) * _e553) < (0.2f * _e555)));
}
let _e560 = phi_6881_;
r_2[1u] = _e560;
}
let _e561 = (*ro_1);
let _e563 = ldH;
let _e565 = ldU;
let _e567 = ldLong;
let _e570 = (*ro_1);
let _e572 = ldH;
let _e574 = ldN;
let _e576 = vec2<f32>((dot((_e561.xz - _e563), _e565) - (0.5f * _e567)), dot((_e570.xz - _e572), _e574));
o = _e576;
let _e577 = (*rd_2);
let _e579 = ldU;
let _e581 = (*rd_2);
let _e583 = ldN;
let _e585 = vec2<f32>(dot(_e577.xz, _e579), dot(_e581.xz, _e583));
let _e591 = (((step(vec2<f32>(0f, 0f), _e585) * 2f) - vec2<f32>(1f, 1f)) / max(abs(_e585), vec2<f32>(0.00001f, 0.00001f)));
let _e592 = ldLong;
let _e596 = (vec2<f32>((0.5f * _e592), 0.021f) * abs(_e591));
let _e598 = (-(_e576) * _e591);
ta = (_e598 - _e596);
tb = (_e598 + _e596);
let _e602 = ta[0u];
let _e604 = ta[1u];
let _e605 = max(_e602, _e604);
let _e607 = (*ro_1)[1u];
let _e608 = (*rd_2)[1u];
let _e610 = (_e607 + (_e608 * _e605));
let _e612 = tb[0u];
let _e614 = tb[1u];
let _e618 = ((_e605 < min(_e612, _e614)) && (_e605 > 0f));
phi_2567_ = _e618;
if _e618 {
let _e619 = r_2[0u];
phi_2567_ = (_e605 < _e619);
}
let _e622 = phi_2567_;
phi_2576_ = _e622;
if _e622 {
let _e625 = given.uOwn[2i];
phi_2576_ = (_e610 > (0.008f * step(0f, _e625)));
}
let _e630 = phi_2576_;
phi_2584_ = _e630;
if _e630 {
let _e631 = ldHi;
phi_2584_ = (_e610 < (_e631 + 0.006f));
}
let _e635 = phi_2584_;
let _e636 = ldLong;
if (_e635 && (_e636 > 0.01f)) {
let _e639 = ta[0u];
let _e640 = ta[1u];
r_2 = vec2<f32>(_e605, select(5f, 6f, (_e639 > _e640)));
}
let _e644 = ldE;
let _e645 = ldU;
let _e648 = ldN;
let _e651 = o[1u];
kn_1 = ((_e644 - (_e645 * 0.075f)) + ((_e648 * 0.06f) * sign(_e651)));
let _e656 = kn_1[0u];
let _e658 = kn_1[1u];
let _e660 = (*ro_1);
let _e661 = (vec3<f32>(_e656, 1f, _e658) - _e660);
let _e662 = (*rd_2);
let _e663 = dot(_e661, _e662);
let _e667 = ldLong;
let _e672 = (((_e663 * _e663) - dot(_e661, _e661)) + (0.0011f * clamp(((_e667 * 4f) - 0.6f), 0f, 1f)));
let _e675 = (_e663 - sqrt(max(_e672, 0f)));
let _e676 = (_e672 > 0f);
phi_2653_ = _e676;
if _e676 {
let _e677 = r_2[0u];
phi_2653_ = (_e675 < _e677);
}
let _e680 = phi_2653_;
if _e680 {
phi_6886_ = vec2<f32>(_e675, 7f);
} else {
let _e682 = r_2;
phi_6886_ = _e682;
}
let _e684 = phi_6886_;
return _e684;
}
fn ldPlace_f() {
var param_178: vec3<f32>;
var param_179: vec3<f32>;
var phi_6859_: i32;
var phi_6862_: f32;
var phi_6863_: f32;
let _e452 = ldDusk[0i];
let _e454 = ldDusk[1i];
let _e457 = given.uLow;
let _e461 = given.uMic;
let _e466 = given.uCue;
ldHome = ((mix(_e452, _e454, vec3<f32>(0.45f, 0.45f, 0.45f)) * ((0.34f + (0.15f * _e457)) + (0.2f * _e461))) + ((vec3<f32>(0.5f, 0.21f, 0.09f) * _e466) * 0.7f));
let _e470 = ldDay;
if (_e470 > 0f) {
let _e472 = ldDay;
let _e475 = ldHome;
ldHome = (_e475 * (1f + (3f * _e472)));
}
let _e478 = ldInk[0i];
let _e480 = ldInk[1i];
let _e483 = ldInk[2i];
let _e486 = ldInk[3i];
let _e490 = ldInk[4i];
let _e493 = ldHome;
ldMean = ((((((_e478 + _e480) + _e483) + _e486) * 0.3f) + (_e490 * 0.15f)) + (_e493 * 0.5f));
let _e496 = ldMean;
param_178 = _e496;
let _e497 = ldMax_f((&param_178));
phi_6859_ = 0i;
loop {
let _e500 = phi_6859_;
if (_e500 < 5i) {
let _e503 = ldInk[_e500];
let _e504 = ldMean;
let _e505 = ldInk[_e500];
param_179 = _e505;
let _e506 = ldMax_f((&param_179));
ldRay[_e500] = mix(_e503, (_e504 * (_e506 / (_e497 + 0.0001f))), vec3<f32>(0.22f, 0.22f, 0.22f));
continue;
} else {
break;
}
continuing {
phi_6859_ = (_e500 + 1i);
}
}
let _e513 = ldWave[2u];
let _e515 = (0.66f + (0.05f * _e513));
ldLong = 0.9f;
let _e518 = given.uOwn[0i];
if (_e518 > 0f) {
let _e522 = ldHw;
ldHw = (_e522 * (1f + (1.7f * _e518)));
let _e527 = ldArch;
let _e530 = ldHi;
ldHi = (_e530 * ((1f + (0.04f * _e518)) - ((0.38f * _e518) * _e527)));
}
if (_e518 < 0f) {
let _e534 = (1f + (0.72f * _e518));
let _e535 = ldHw;
ldHw = (_e535 * _e534);
let _e539 = ldHi;
ldHi = (_e539 * (1f - (0.18f * _e518)));
let _e541 = ldLong;
ldLong = (_e541 * _e534);
}
let _e543 = ldHw;
let _e546 = ldRow;
ldPer = (((2f * _e543) + 0.55f) / max(_e546, 0.001f));
let _e551 = given.uOwn[2i];
phi_6862_ = _e515;
if (_e551 > 0f) {
let _e556 = ldLong;
ldLong = (_e556 * (1f - smoothstep(0.5f, 1f, _e551)));
phi_6862_ = mix(_e515, 2.7f, _e551);
}
let _e559 = phi_6862_;
phi_6863_ = _e559;
if (_e551 < 0f) {
let _e561 = ldWave[2u];
phi_6863_ = mix(_e559, (0.07f + (0.012f * _e561)), -(_e551));
}
let _e567 = phi_6863_;
let _e568 = ldRow;
let _e570 = ldLong;
ldLong = (_e570 * (1f - _e568));
let _e572 = ldHw;
ldH = vec2<f32>(-(_e572), 0f);
ldU = vec2<f32>(cos(_e567), -(sin(_e567)));
let _e580 = ldU[1u];
let _e582 = ldU[0u];
ldN = vec2<f32>(_e580, -(_e582));
let _e585 = ldH;
let _e586 = ldLong;
let _e587 = ldU;
ldE = (_e585 + (_e587 * _e586));
let _e591 = given.uTone;
let _e594 = given.uSpace;
ldSoft = (mix(0.3f, 0.05f, _e591) * (0.7f + (0.6f * _e594)));
let _e600 = given.uOwn[7i];
if (_e600 != 0f) {
let _e605 = ldSoft;
ldSoft = (_e605 * (1f - (0.8f * abs(_e600))));
}
return;
}
fn ldDoor_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var fw: vec3<f32>;
var q_10: vec2<f32>;
var h1_: vec2<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var h2_: vec2<f32>;
var param_182: vec3<f32>;
var param_183: vec3<f32>;
var rg: vec3<f32>;
var rd_3: vec3<f32>;
var hit: vec2<f32>;
var at: vec3<f32>;
var param_184: f32;
var param_185: vec2<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: f32;
var param_190: i32;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var ray: vec3<f32>;
var param_197: vec2<f32>;
var P_4: vec3<f32>;
var d_2: vec3<f32>;
var X_2: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: vec3<f32>;
var phi_7010_: vec3<f32>;
var phi_7009_: vec3<f32>;
var phi_7011_: vec3<f32>;
var phi_4162_: bool;
var phi_7012_: f32;
var phi_7013_: vec3<f32>;
var phi_7016_: vec3<f32>;
var phi_4241_: bool;
var phi_7020_: vec3<f32>;
var phi_7021_: f32;
var phi_7025_: vec3<f32>;
var phi_7022_: i32;
var phi_7028_: vec3<f32>;
var phi_7029_: vec3<f32>;
var phi_7032_: vec3<f32>;
var phi_7033_: vec3<f32>;
var local: vec3<f32>;
var phi_7027_: vec3<f32>;
var local_1: vec3<f32>;
ldPlace_f();
let _e493 = given.uRes[0u];
let _e496 = given.uRes[1u];
let _e500 = ldWave[0u];
ro_2 = vec3<f32>((2.15f + (0.04f * _e500)), 1.45f, -4.6f);
fw = vec3<f32>(-0.42342445f, 0f, 0.9059314f);
let _e505 = fw[2u];
let _e507 = fw[0u];
let _e510 = (*p_5);
q_10 = (_e510 + vec2<f32>(((0.23f * smoothstep(0.4f, 1.5f, (_e493 / _e496))) - 0.02f), -0.21f));
let _e518 = given.uOwn[5i];
phi_7010_ = vec3<f32>(0f, 1f, 0f);
phi_7009_ = vec3<f32>(_e505, 0f, -(_e507));
if (_e518 != 0f) {
let _e520 = max(_e518, 0f);
let _e522 = max(-(_e518), 0f);
let _e523 = ro_2;
let _e524 = ldWave[0u];
let _e527 = vec3(_e520);
let _e529 = ldWave[0u];
let _e533 = vec3(_e522);
ro_2 = mix(mix(_e523, vec3<f32>((0.04f * _e524), 1.2f, -5.4f), _e527), vec3<f32>((1.9f + (0.04f * _e529)), 2.85f, -3.7f), _e533);
let _e535 = fw;
let _e538 = normalize(mix(mix(_e535, vec3<f32>(0f, 0f, 1f), _e527), vec3<f32>(-0.30649677f, -0.42568997f, 0.85137993f), _e533));
fw = _e538;
let _e539 = fw[2u];
let _e540 = fw[0u];
let _e543 = normalize(vec3<f32>(_e539, 0f, -(_e540)));
let _e545 = q_10;
let _e546 = (*p_5);
let _e550 = (*p_5);
q_10 = mix(mix(_e545, (_e546 + vec2<f32>(0f, -0.1f)), vec2(_e520)), _e550, vec2(_e522));
phi_7010_ = cross(_e538, _e543);
phi_7009_ = _e543;
}
let _e554 = phi_7010_;
let _e556 = phi_7009_;
let _e557 = fw;
let _e558 = (_e557 * 1.26f);
let _e560 = q_10[0u];
let _e561 = (0.25f / _e496);
let _e566 = q_10[1u];
let _e570 = normalize(((_e558 + (_e556 * (_e560 + _e561))) + (_e554 * (_e566 - _e561))));
let _e571 = q_10[0u];
let _e575 = q_10[1u];
let _e579 = normalize(((_e558 + (_e556 * (_e571 - _e561))) + (_e554 * (_e575 + _e561))));
let _e580 = ro_2;
param_180 = _e580;
param_181 = _e570;
let _e581 = ldMeet_f((&param_180), (&param_181));
h1_ = _e581;
let _e582 = ro_2;
param_182 = _e582;
param_183 = _e579;
let _e583 = ldMeet_f((&param_182), (&param_183));
h2_ = _e583;
let _e585 = h1_[1u];
let _e586 = (_e585 == 8f);
let _e588 = h2_[1u];
let _e592 = (select(0f, 0.5f, _e586) + select(0f, 0.5f, (_e588 == 8f)));
let _e593 = vec3(_e586);
let _e594 = select(_e579, _e570, _e593);
rg = _e594;
let _e595 = select(_e570, _e579, _e593);
rd_3 = _e595;
hit = select(_e581, _e583, vec2(_e586));
let _e598 = (_e592 > 0f);
if _e598 {
let _e599 = ro_2;
let _e601 = ro_2[2u];
let _e603 = rg[2u];
phi_7011_ = (_e599 - (_e594 * (_e601 / _e603)));
} else {
let _e607 = ro_2;
let _e609 = hit[0u];
phi_7011_ = (_e607 + (_e595 * _e609));
}
let _e613 = phi_7011_;
at = _e613;
let _e614 = (_e592 == 0f);
phi_4162_ = _e614;
if _e614 {
let _e616 = hit[1u];
phi_4162_ = (_e616 == 3f);
}
let _e619 = phi_4162_;
if _e619 {
let _e621 = at[2u];
let _e624 = rd_3[1u];
let _e628 = rd_3[2u];
at[1u] = ((-(_e621) * abs(_e624)) / max(_e628, 0.01f));
}
if _e598 {
let _e633 = at[0u];
param_184 = _e633;
let _e634 = ldWrap_f((&param_184));
let _e635 = ldHw;
phi_7012_ = (_e634 / _e635);
} else {
phi_7012_ = 0f;
}
let _e638 = phi_7012_;
let _e640 = at[1u];
let _e641 = ldHi;
param_185 = vec2<f32>(_e638, min((_e640 / _e641), 1f));
let _e645 = ldGlow_f((&param_185));
if (_e592 == 1f) {
phi_7013_ = _e645;
} else {
let _e649 = hit[1u];
let _e651 = ro_2;
param_186 = _e651;
param_187 = _e595;
param_188 = (0.7936508f / _e496);
let _e653 = hit[0u];
param_189 = _e653;
param_190 = i32(_e649);
param_191 = _e645;
let _e654 = ldRoom_f((&param_186), (&param_187), (&param_188), (&param_189), (&param_190), (&param_191));
phi_7013_ = _e654;
}
let _e656 = phi_7013_;
let _e657 = ldDay;
phi_7016_ = _e645;
if (_e657 > 0f) {
let _e659 = ldDay;
phi_7016_ = (_e645 * (1f + (0.5f * _e659)));
}
let _e664 = phi_7016_;
phi_4241_ = _e598;
if _e598 {
let _e667 = given.uOwn[7i];
phi_4241_ = (_e667 != 0f);
}
let _e670 = phi_4241_;
phi_7020_ = _e664;
if _e670 {
let _e671 = ldMean;
let _e674 = ldDay;
let _e678 = given.uKind[2i];
let _e682 = at[0u];
param_192 = _e682;
let _e683 = ldWrap_f((&param_192));
let _e684 = at[1u];
param_193 = vec2<f32>(_e683, _e684);
let _e687 = ldHw;
param_194 = _e687;
let _e688 = ldHi;
param_195 = _e688;
param_196 = (3f / _e496);
let _e689 = ldBars_f((&param_193), (&param_194), (&param_195), (&param_196));
phi_7020_ = mix(((vec3<f32>(0.02f, 0.02f, 0.02f) + (_e671 * 0.03f)) + (_e678 * (0.2f * _e674))), _e664, vec3(_e689));
}
let _e693 = phi_7020_;
let _e696 = mix(_e656, _e693, vec3((_e592 * _e592)));
let _e697 = ldHaze;
phi_7027_ = _e696;
if (_e697 > 0f) {
let _e699 = (_e592 > 0.5f);
let _e701 = select(_e595, _e594, vec3(_e699));
ray = _e701;
if _e699 {
let _e703 = ro_2[2u];
let _e706 = ray[2u];
phi_7021_ = (-(_e703) / max(_e706, 0.05f));
} else {
let _e710 = hit[0u];
phi_7021_ = _e710;
}
let _e712 = phi_7021_;
let _e713 = min(_e712, 9f);
let _e715 = gl_FragCoord_1[0u];
let _e717 = gl_FragCoord_1[1u];
let _e719 = gl_FragCoord_1;
param_197 = vec4<f32>(_e715, (_e496 - _e717), _e719.z, _e719.w).xy;
let _e725 = hash21_f((&param_197));
phi_7025_ = vec3<f32>(0f, 0f, 0f);
phi_7022_ = 0i;
loop {
let _e727 = phi_7025_;
let _e729 = phi_7022_;
local = _e727;
if (_e729 < 18i) {
let _e731 = ro_2;
let _e737 = (_e731 + (((_e701 * _e713) * (f32(_e729) + _e725)) * vec3<f32>(0.055555556f, 0.055555556f, 0.055555556f)));
P_4 = _e737;
let _e744 = (_e729 - (i32(floor((f32(_e729) / f32(3i)))) * 3i));
let _e745 = (_e744 == 0i);
if _e745 {
let _e746 = ldWave[0u];
phi_7029_ = vec3<f32>((-2.3f + (0.2f * _e746)), 2.1f, 2.1f);
} else {
if (_e744 == 1i) {
let _e751 = ldWave[0u];
phi_7028_ = vec3<f32>(-0.75f, 2.2f, (2.5f + (0.12f * _e751)));
} else {
phi_7028_ = vec3<f32>(-3.2f, 1.9f, 2f);
}
let _e756 = phi_7028_;
phi_7029_ = _e756;
}
let _e758 = phi_7029_;
let _e759 = (_e758 - _e737);
d_2 = _e759;
if _e745 {
let _e761 = ldRay[0i];
let _e763 = ldRay[1i];
phi_7033_ = (_e761 + _e763);
} else {
if (_e744 == 1i) {
let _e767 = ldRay[2i];
phi_7032_ = _e767;
} else {
let _e769 = ldRay[3i];
phi_7032_ = _e769;
}
let _e771 = phi_7032_;
phi_7033_ = _e771;
}
let _e773 = phi_7033_;
let _e775 = P_4[2u];
let _e778 = d_2[2u];
let _e784 = (_e737.xy + (_e759.xy * (-(_e775) / max(_e778, 0.5f))));
X_2 = _e784;
param_198 = _e784;
let _e785 = ldGapD_f((&param_198));
param_199 = _e737;
param_200 = _e758;
param_201 = 0.1f;
let _e788 = ldPast_f((&param_199), (&param_200), (&param_201));
let _e791 = X_2[0u];
param_202 = _e791;
let _e792 = ldWrap_f((&param_202));
let _e794 = X_2[1u];
param_203 = vec2<f32>(_e792, _e794);
let _e796 = ldHw;
param_204 = _e796;
let _e797 = ldHi;
param_205 = _e797;
param_206 = 0.03f;
let _e798 = ldBars_f((&param_203), (&param_204), (&param_205), (&param_206));
let _e800 = P_4[2u];
let _e804 = ldHome;
let _e806 = ldMean;
let _e810 = ldInk[4i];
local_1 = (_e727 + (((((_e773 + _e804) + (_e806 * 0.5f)) + (_e810 * 0.3f)) * ((((1f - smoothstep(-0.1f, 0.1f, _e785)) * _e788) * _e798) * (1f - smoothstep(-0.1f, 0f, _e800)))) / vec3((1f + (0.35f * dot(_e737, _e737))))));
continue;
} else {
break;
}
continuing {
let _e861 = local_1;
phi_7025_ = _e861;
phi_7022_ = (_e729 + 1i);
}
}
let _e821 = ldHaze;
let _e827 = ldHaze;
let _e829 = local;
let _e833 = q_10;
let _e834 = (_e833 * 3f);
let _e836 = given.uTime;
param_207 = vec3<f32>(_e834.x, _e834.y, (_e836 * 0.06f));
let _e841 = noise_f((&param_207));
phi_7027_ = ((_e696 * (1f - ((0.45f * _e821) * (1f - _e592)))) + ((((_e829 * _e827) * _e713) * 0.04f) * (0.75f + (0.5f * _e841))));
}
let _e847 = phi_7027_;
return (_e847 * 1.5f);
}
fn lwSun_f(P_5: ptr<function, vec3<f32>>, s_1: ptr<function, f32>) -> f32 {
var X_3: vec2<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
let _e456 = (*P_5);
let _e459 = (*P_5)[1u];
let _e463 = lwR;
let _e466 = ldWave;
let _e469 = (((_e456.xz - (vec2<f32>(0.6f, 0.5f) * (6.6f - _e459))) + (vec2<f32>(0.35f, 0.5f) * _e463)) + (_e466.xy * 0.12f));
X_3 = _e469;
let _e470 = (*s_1);
let _e474 = X_3[0u];
let _e478 = X_3[1u];
let _e485 = (*s_1);
param_208 = (_e469 + vec2<f32>(0f, 1.1f));
param_209 = 0.75f;
param_210 = 2.2f;
param_211 = (_e485 + 0.01f);
let _e487 = ldBars_f((&param_208), (&param_209), (&param_210), (&param_211));
return ((1f - smoothstep((-0.05f - _e470), (0.05f + _e470), max((abs(_e474) - 0.75f), (abs(_e478) - 1.1f)))) * _e487);
}
fn lwAtan_f(u: ptr<function, vec4<f32>>) -> vec4<f32> {
let _e450 = (*u);
let _e452 = (abs(_e450) * 0.63662f);
let _e453 = (*u);
return ((((sign(_e453) * 1.5708f) * _e452) * (vec4<f32>(0.596f, 0.596f, 0.596f, 0.596f) + _e452)) / (vec4<f32>(1f, 1f, 1f, 1f) + (_e452 * (vec4<f32>(1.192f, 1.192f, 1.192f, 1.192f) + _e452))));
}
fn lwAt_f(u_1: ptr<function, f32>, y: ptr<function, f32>, own: ptr<function, vec3<f32>>, opp: ptr<function, vec3<f32>>, lo: ptr<function, vec3<f32>>, hi_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var iv: vec4<f32>;
var a_2: vec4<f32>;
var param_212: vec4<f32>;
var param_213: vec4<f32>;
var b_1: vec4<f32>;
var param_214: vec4<f32>;
var param_215: vec4<f32>;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: f32;
let _e467 = (*y);
let _e469 = max((6.6f - _e467), 0.05f);
let _e470 = lwR;
let _e471 = (2f * _e470);
let _e472 = lwSlot;
let _e473 = lwSlot;
let _e475 = vec4<f32>(0.04f, _e472, (_e471 - _e473), _e471);
let _e480 = inverseSqrt(((_e475 * _e475) + vec4((_e469 * _e469))));
iv = _e480;
let _e482 = lwR;
let _e483 = (*u_1);
param_212 = (_e480 * (_e482 - _e483));
let _e486 = lwAtan_f((&param_212));
let _e487 = lwR;
let _e488 = (*u_1);
param_213 = (_e480 * (_e487 + _e488));
let _e491 = lwAtan_f((&param_213));
a_2 = ((_e480 * _e469) * (_e486 + _e491));
let _e494 = lwR;
let _e496 = lwSlot;
let _e497 = lwR;
let _e499 = lwR;
let _e500 = lwSlot;
let _e502 = lwR;
let _e504 = (*u_1);
let _e506 = (vec4<f32>(-(_e494), (_e496 - _e497), (_e499 - _e500), _e502) - vec4(_e504));
let _e508 = iv[1u];
let _e509 = iv[1u];
param_214 = (_e506 * _e509);
let _e511 = lwAtan_f((&param_214));
let _e514 = iv[2u];
let _e515 = iv[2u];
param_215 = (_e506 * _e515);
let _e517 = lwAtan_f((&param_215));
b_1 = (((_e511 * _e508) - (_e517 * _e514)) * _e469);
let _e521 = (*own);
let _e522 = (*own);
param_216 = _e522;
let _e523 = ldMax_f((&param_216));
let _e527 = a_2[0u];
let _e529 = a_2[1u];
let _e533 = (*opp);
let _e535 = a_2[2u];
let _e537 = a_2[3u];
let _e542 = (*lo);
let _e544 = b_1[1u];
let _e546 = b_1[0u];
let _e549 = (*hi_1);
let _e551 = b_1[3u];
let _e553 = b_1[2u];
let _e559 = lwAll;
let _e560 = lwAll;
let _e562 = lwAll;
param_217 = _e562;
let _e563 = ldMax_f((&param_217));
let _e568 = lwAll;
let _e571 = given.uSpace;
param_218 = (_e469 * 0.5f);
let _e575 = ldFade_f((&param_218));
param_219 = ((((((mix(_e521, vec3(_e523), vec3<f32>(0.4f, 0.4f, 0.4f)) * (_e527 - _e529)) * 0.5f) + ((_e533 * (_e535 - _e537)) * 2.9f)) + (((_e542 * (_e544 - _e546)) + (_e549 * (_e551 - _e553))) * 0.75f)) * 0.36f) + (mix(_e568, ((_e559 * _e560) / vec3((_e563 + 0.001f))), vec3<f32>(0.6f, 0.6f, 0.6f)) * (((0.07f + (0.08f * _e571)) * _e575) + 0.005f)));
param_220 = 1.5f;
let _e580 = ldRich_f((&param_219), (&param_220));
let _e582 = given.uTone;
return (_e580 * mix((0.62f - (0.2f * _e582)), 1.5f, (1f - smoothstep(0.8f, 6f, _e469))));
}
fn lwWall_f(P_6: ptr<function, vec3<f32>>, N_2: ptr<function, vec3<f32>>, px_3: ptr<function, f32>) -> vec3<f32> {
var w_2: vec2<f32>;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: vec3<f32>;
var param_228: vec3<f32>;
var param_229: vec3<f32>;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: vec3<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var v_1: vec2<f32>;
var param_239: f32;
var phi_7044_: f32;
var phi_7045_: f32;
var phi_7080_: f32;
var phi_7047_: vec3<f32>;
var phi_7046_: vec3<f32>;
var phi_7048_: vec3<f32>;
var phi_7050_: vec3<f32>;
var phi_7049_: vec3<f32>;
var phi_7051_: vec3<f32>;
var phi_7053_: vec3<f32>;
var phi_7054_: vec3<f32>;
var phi_7055_: vec3<f32>;
var phi_7056_: vec3<f32>;
var phi_7059_: f32;
var phi_7062_: vec3<f32>;
var phi_7060_: vec3<f32>;
var phi_7063_: bool;
var phi_5134_: bool;
var phi_7066_: vec3<f32>;
var phi_7067_: f32;
var phi_7092_: f32;
var phi_7068_: f32;
var phi_7093_: vec3<f32>;
let _e474 = (*N_2)[0u];
let _e476 = (abs(_e474) > 0.5f);
if _e476 {
let _e478 = (*P_6)[2u];
phi_7044_ = _e478;
} else {
let _e480 = (*P_6)[0u];
phi_7044_ = _e480;
}
let _e482 = phi_7044_;
if _e476 {
let _e483 = (*N_2)[0u];
phi_7045_ = (9f * _e483);
} else {
phi_7045_ = 0f;
}
let _e486 = phi_7045_;
let _e489 = (*P_6)[1u];
let _e490 = vec2<f32>((_e482 + _e486), _e489);
w_2 = _e490;
param_221 = (_e490 * vec2<f32>(0.9f, 0.5f));
let _e492 = noise_ff((&param_221));
param_222 = ((_e490 * vec2<f32>(4.5f, 1.6f)) + vec2<f32>(5f, 5f));
let _e497 = noise_ff((&param_222));
let _e502 = w_2[1u];
let _e511 = ldStone;
let _e514 = (*px_3);
let _e519 = (*px_3);
let _e524 = ((0.72f * ((0.93f + (0.09f * _e492)) + (0.04f * _e497))) * (1f - (((0.14f * (1f - _e511)) * (1f - smoothstep(0f, (0.005f + _e514), abs(((abs((fract(((_e502 * 0.9090909f) + 0.5f)) - 0.5f)) * 1.1f) - 0.544f))))) * min(1f, (0.012f / _e519)))));
let _e525 = ldStone;
phi_7080_ = _e524;
if (_e525 > 0f) {
param_223 = _e490;
let _e527 = (*px_3);
param_224 = _e527;
let _e528 = ldBlocks_f((&param_223), (&param_224));
let _e529 = ldStone;
phi_7080_ = (_e524 * mix(1f, _e528, _e529));
}
let _e533 = phi_7080_;
let _e534 = (*N_2)[0u];
let _e535 = (_e534 > 0f);
let _e537 = (*N_2)[2u];
let _e538 = (_e537 < 0f);
if _e476 {
if _e535 {
let _e540 = lwQ[1i];
phi_7047_ = _e540;
} else {
let _e542 = lwQ[2i];
phi_7047_ = _e542;
}
let _e544 = phi_7047_;
phi_7048_ = _e544;
} else {
if _e538 {
let _e546 = lwQ[3i];
phi_7046_ = _e546;
} else {
let _e548 = lwQ[0i];
phi_7046_ = _e548;
}
let _e550 = phi_7046_;
phi_7048_ = _e550;
}
let _e552 = phi_7048_;
if _e476 {
if _e535 {
let _e554 = lwQ[2i];
phi_7050_ = _e554;
} else {
let _e556 = lwQ[1i];
phi_7050_ = _e556;
}
let _e558 = phi_7050_;
phi_7051_ = _e558;
} else {
if _e538 {
let _e560 = lwQ[0i];
phi_7049_ = _e560;
} else {
let _e562 = lwQ[3i];
phi_7049_ = _e562;
}
let _e564 = phi_7049_;
phi_7051_ = _e564;
}
let _e566 = phi_7051_;
if _e476 {
let _e568 = lwQ[0i];
phi_7053_ = _e568;
} else {
let _e570 = lwQ[1i];
phi_7053_ = _e570;
}
let _e572 = phi_7053_;
if _e476 {
let _e574 = lwQ[3i];
phi_7054_ = _e574;
} else {
let _e576 = lwQ[2i];
phi_7054_ = _e576;
}
let _e578 = phi_7054_;
param_225 = _e482;
let _e579 = (*P_6)[1u];
param_226 = _e579;
param_227 = _e552;
param_228 = _e566;
param_229 = _e572;
param_230 = _e578;
let _e580 = lwAt_f((&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
let _e581 = lwR;
let _e582 = abs(_e482);
param_231 = ((_e581 - _e582) * 2f);
let _e585 = ldFade_f((&param_231));
let _e588 = (*P_6)[1u];
param_232 = (_e588 * 2.5f);
let _e590 = ldFade_f((&param_232));
let _e594 = (_e580 * ((1f - (0.35f * _e585)) * (1f - (0.35f * _e590))));
let _e595 = ldDay;
phi_7062_ = _e594;
phi_7060_ = vec3<f32>(1f, 1f, 1f);
if (_e595 > 0f) {
if _e535 {
let _e599 = given.uKind[1i];
phi_7056_ = _e599;
} else {
if _e538 {
let _e602 = given.uKind[1i];
let _e605 = given.uKind[2i];
phi_7055_ = mix(_e602, _e605, vec3<f32>(0.3f, 0.3f, 0.3f));
} else {
let _e609 = given.uKind[2i];
phi_7055_ = _e609;
}
let _e611 = phi_7055_;
phi_7056_ = _e611;
}
let _e613 = phi_7056_;
let _e616 = ldDay;
let _e620 = ldDay;
let _e624 = ldDay;
if _e535 {
phi_7059_ = 0.4f;
} else {
phi_7059_ = select(0.1f, 0.22f, _e538);
}
let _e627 = phi_7059_;
let _e629 = (*P_6)[1u];
let _e633 = (*P_6)[1u];
param_233 = (_e633 * 2f);
let _e635 = ldFade_f((&param_233));
let _e639 = lwR;
param_234 = ((_e639 - _e582) * 3f);
let _e642 = ldFade_f((&param_234));
phi_7062_ = ((_e594 * (1f - (0.4f * _e620))) + vec3(((((_e624 * _e627) * (0.2f + (0.2f * _e629))) * (1f - (0.3f * _e635))) * (1f - (0.25f * _e642)))));
phi_7060_ = mix(vec3<f32>(1f, 1f, 1f), ((vec3<f32>(0.15f, 0.15f, 0.15f) + _e613) * 1.1f), vec3((_e616 * 0.85f)));
}
let _e649 = phi_7062_;
let _e651 = phi_7060_;
let _e652 = (_e649 * _e651);
let _e655 = given.uOwn[7i];
let _e656 = (_e655 != 0f);
phi_5134_ = _e656;
if _e656 {
if _e476 {
let _e658 = (*P_6)[0u];
let _e659 = (*N_2)[0u];
phi_7063_ = (((_e658 * _e659) < 0f) && !(_e535));
} else {
phi_7063_ = _e538;
}
let _e665 = phi_7063_;
phi_5134_ = _e665;
}
let _e667 = phi_5134_;
phi_7066_ = _e652;
if _e667 {
let _e669 = lwQ[1i];
let _e671 = lwQ[3i];
let _e674 = ldDay;
let _e681 = (*P_6);
param_235 = _e681;
let _e682 = (*px_3);
param_236 = _e682;
let _e683 = lwSun_f((&param_235), (&param_236));
phi_7066_ = (_e652 + ((((((_e669 + _e671) + vec3<f32>(0.25f, 0.25f, 0.25f)) + vec3((0.4f * _e674))) * 0.11f) * abs(_e655)) * _e683));
}
let _e687 = phi_7066_;
let _e689 = (*P_6)[0u];
let _e691 = (*P_6)[2u];
let _e694 = (*P_6)[1u];
let _e698 = given.uTime;
let _e705 = (*P_6)[1u];
let _e707 = given.uHits;
let _e710 = ((_e705 - mix(0.8f, 3.9f, _e707)) * 0.9090909f);
let _e712 = ldInk[4i];
let _e714 = lwR;
let _e716 = (*P_6)[0u];
let _e718 = (*P_6)[2u];
let _e721 = lwR;
param_237 = (((((2f * _e714) + _e716) - _e718) * 3f) / _e721);
let _e723 = ldFade_f((&param_237));
param_238 = (_e710 * _e710);
let _e726 = ldFade_f((&param_238));
let _e728 = ((_e687 * (1f + (0.13f * sin((((0.9f * (_e689 + _e691)) + (0.5f * _e694)) + (0.16f * _e698)))))) + (((_e712 * 0.4f) * _e723) * _e726));
if !(_e538) {
return (_e728 * _e533);
}
let _e731 = (*P_6)[0u];
let _e733 = (*P_6)[1u];
let _e735 = ((_e731 - 0.4f) - (0.3f * _e733));
let _e737 = given.uCue;
let _e744 = (*P_6)[1u];
let _e749 = (*P_6)[0u];
let _e753 = (*P_6)[1u];
let _e756 = (*P_6)[0u];
let _e759 = given.uOwn[1i];
phi_7092_ = max((abs((_e749 + 0.62f)) - 0.2f), (_e753 - 0.98f));
phi_7068_ = _e756;
if (_e759 != 0f) {
let _e761 = ldArch;
let _e764 = ldRow;
let _e766 = ((1f + (0.8f * _e761)) + (0.5f * _e764));
let _e767 = ldRow;
let _e769 = (0.92f / max(_e767, 0.001f));
let _e770 = (*P_6)[0u];
let _e771 = (_e770 + 0.62f);
let _e772 = ldRow;
phi_7067_ = _e771;
if (_e772 > 0f) {
phi_7067_ = (_e771 - (_e769 * clamp(floor(((_e771 / _e769) + 0.5f)), -1f, 2f)));
}
let _e781 = phi_7067_;
let _e782 = (0.2f * _e766);
let _e784 = ldArch;
let _e785 = (_e782 * _e784);
let _e789 = (*P_6)[1u];
let _e792 = vec2<f32>(((abs(_e781) - _e782) + _e785), ((_e789 - (0.98f * _e766)) + _e785));
v_1 = _e792;
let _e797 = v_1[0u];
let _e799 = v_1[1u];
phi_7092_ = ((length(max(_e792, vec2<f32>(0f, 0f))) - _e785) + min(max(_e797, _e799), 0f));
phi_7068_ = ((_e781 + -0.42000002f) - _e782);
}
let _e807 = phi_7092_;
let _e809 = phi_7068_;
let _e810 = lwAll;
let _e813 = lwQ[2i];
let _e814 = lwAll;
let _e818 = smoothstep(-0.07f, -0.066f, (_e809 + 0.42f));
let _e822 = given.uMic;
let _e824 = given.uKeys;
let _e829 = (((_e810 * 0.004f) + (((_e813 + _e814) * 0.016f) * _e818)) + ((vec3<f32>(0.5f, 0.25f, 0.1f) * (_e822 + (0.4f * _e824))) * 0.15f));
let _e830 = ldDay;
phi_7093_ = _e829;
if (_e830 > 0f) {
let _e834 = given.uKind[0i];
let _e839 = ldDay;
phi_7093_ = mix(_e829, ((_e834 * _e834) * (0.1f + (0.3f * _e818))), vec3((_e839 * 0.6f)));
}
let _e844 = phi_7093_;
param_239 = (max(_e807, 0f) * 30f);
let _e848 = ldFade_f((&param_239));
let _e852 = (*px_3);
let _e854 = (*px_3);
return mix((((_e728 + (((((vec3<f32>(0.6f, 0.29f, 0.13f) * _e737) * smoothstep(-2f, -0.4f, _e735)) * (1f - smoothstep(0.2f, 1.5f, _e735))) * smoothstep(-0.5f, 5f, _e744)) * 0.55f)) * _e533) * (1f - (0.15f * _e848))), _e844, vec3((1f - smoothstep(-(_e852), _e854, _e807))));
}
fn lwSlotOf_f(k_2: ptr<function, i32>, ink_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e452 = ldDusk[1i];
let _e454 = ldDusk[0i];
let _e456 = given.uTime;
let _e458 = (*k_2);
let _e469 = given.uLow;
let _e473 = given.uMic;
let _e477 = (*ink_1);
return ((mix(_e452, _e454, vec3((0.36f + (0.36f * sin((((_e456 * 0.019f) - (f32(_e458) * 1.9f)) + 2.8f)))))) * ((1f + (0.3f * _e469)) + (0.3f * _e473))) + (_e477 * 3.3f));
}
fn lwLights_f() {
var param_240: i32;
var param_241: vec3<f32>;
var param_242: i32;
var param_243: vec3<f32>;
var param_244: i32;
var param_245: vec3<f32>;
var param_246: i32;
var param_247: vec3<f32>;
param_240 = 0i;
let _e458 = ldInk[0i];
param_241 = _e458;
let _e459 = lwSlotOf_f((&param_240), (&param_241));
lwQ[0i] = _e459;
param_242 = 1i;
let _e462 = ldInk[1i];
param_243 = _e462;
let _e463 = lwSlotOf_f((&param_242), (&param_243));
lwQ[1i] = _e463;
param_244 = 2i;
let _e466 = ldInk[2i];
param_245 = _e466;
let _e467 = lwSlotOf_f((&param_244), (&param_245));
lwQ[2i] = _e467;
param_246 = 3i;
let _e470 = ldInk[3i];
param_247 = _e470;
let _e471 = lwSlotOf_f((&param_246), (&param_247));
lwQ[3i] = _e471;
let _e473 = lwQ[0i];
let _e474 = lwQ[1i];
let _e476 = lwQ[2i];
let _e478 = lwQ[3i];
lwAll = ((((_e473 + _e474) + _e476) + _e478) * 0.25f);
return;
}
fn ldWell_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var rd_4: vec3<f32>;
var sg: vec3<f32>;
var m: vec3<f32>;
var tw: vec2<f32>;
var P_7: vec3<f32>;
var f2_: vec2<f32>;
var param_248: f32;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: vec2<f32>;
var param_253: f32;
var rp_1: vec2<f32>;
var param_254: vec2<f32>;
var N_3: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: vec3<f32>;
var X_4: vec2<f32>;
var ax: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var Q: vec3<f32>;
var param_263: vec3<f32>;
var param_264: f32;
var param_265: f32;
var param_266: vec3<f32>;
var phi_7094_: f32;
var phi_7095_: i32;
var phi_7111_: f32;
var phi_7110_: f32;
var phi_7112_: f32;
var phi_7114_: vec3<f32>;
var phi_7116_: vec3<f32>;
var phi_7120_: vec3<f32>;
var phi_7119_: f32;
var phi_7154_: f32;
var phi_7143_: vec3<f32>;
var phi_7153_: f32;
var phi_7142_: vec3<f32>;
var phi_7125_: f32;
var phi_7123_: vec3<f32>;
var phi_7135_: vec3<f32>;
var phi_5976_: bool;
var phi_7127_: vec3<f32>;
var phi_7126_: vec3<f32>;
var phi_7128_: vec3<f32>;
var phi_7129_: vec3<f32>;
var phi_7137_: vec3<f32>;
var phi_7160_: vec3<f32>;
var phi_7163_: vec3<f32>;
var phi_7161_: i32;
var local_2: vec3<f32>;
var phi_7164_: vec3<f32>;
var local_3: vec3<f32>;
lwLights_f();
let _e482 = ldWave[0u];
let _e484 = (-0.3f + (0.015f * _e482));
let _e486 = ldWave[1u];
ro_3 = vec3<f32>((1.1f + (0.04f * _e486)), 0.8f, -1.75f);
let _e492 = given.uOwn[0i];
if (_e492 > 0f) {
let _e495 = lwR;
lwR = (_e495 + (2.6f * _e492));
}
if (_e492 < 0f) {
let _e499 = lwR;
lwR = (_e499 + (0.95f * _e492));
}
let _e503 = given.uOwn[2i];
if (_e503 > 0f) {
let _e505 = lwSlot;
let _e508 = lwR;
lwSlot = min((_e505 + (0.8f * _e503)), (0.8f * _e508));
}
if (_e503 < 0f) {
let _e514 = lwSlot;
lwSlot = (_e514 * (1f + (0.8f * _e503)));
}
if (_e503 == 0f) {
phi_7094_ = 1f;
} else {
let _e517 = lwSlot;
phi_7094_ = pow((0.55f / _e517), 0.55f);
}
let _e521 = phi_7094_;
let _e524 = given.uOwn[5i];
let _e525 = max(_e524, 0f);
let _e527 = max(-(_e524), 0f);
phi_7095_ = 0i;
loop {
let _e529 = phi_7095_;
if (_e529 < 4i) {
let _e532 = lwQ[_e529];
lwQ[_e529] = (_e532 * _e521);
continue;
} else {
break;
}
continuing {
phi_7095_ = (_e529 + 1i);
}
}
if (_e492 != 0f) {
let _e536 = lwR;
let _e538 = ro_3;
let _e540 = (_e538.xz * (_e536 * 0.5f));
ro_3[0u] = _e540.x;
ro_3[2u] = _e540.y;
}
phi_7111_ = 0.27f;
phi_7110_ = _e484;
if (_e524 != 0f) {
let _e546 = ro_3;
let _e547 = ldWave[1u];
let _e549 = lwR;
let _e554 = ldAir;
let _e557 = lwR;
ro_3 = mix(mix(_e546, vec3<f32>((0.05f * _e547), 0.3f, (-0.25f * _e549)), vec3(_e525)), vec3<f32>(0f, (1f + (0.2f * _e554)), (-0.92f * _e557)), vec3(_e527));
let _e564 = ldWave[0u];
phi_7111_ = mix(mix(0.27f, 1.42f, _e525), 0.12f, _e527);
phi_7110_ = mix(_e484, (0.02f * _e564), max(_e525, _e527));
}
let _e569 = phi_7111_;
let _e571 = phi_7110_;
let _e572 = sin(_e571);
let _e573 = cos(_e569);
let _e576 = cos(_e571);
let _e578 = vec3<f32>((_e572 * _e573), sin(_e569), (_e576 * _e573));
let _e580 = vec3<f32>(_e576, 0f, -(_e572));
let _e584 = (*p_6)[0u];
let _e588 = (*p_6)[1u];
let _e591 = normalize((((_e578 * 0.66f) + (_e580 * _e584)) + (cross(_e578, _e580) * _e588)));
rd_4 = _e591;
let _e594 = ((step(vec3<f32>(0f, 0f, 0f), _e591) * 2f) - vec3<f32>(1f, 1f, 1f));
sg = _e594;
let _e597 = (_e594 / max(abs(_e591), vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
m = _e597;
let _e598 = _e594.xz;
let _e599 = lwR;
let _e601 = ro_3;
tw = (((_e598 * _e599) - _e601.xz) * _e597.xz);
let _e607 = rd_4[1u];
if (_e607 < 0f) {
let _e610 = ro_3[1u];
let _e613 = m[1u];
phi_7112_ = (-(_e610) * _e613);
} else {
phi_7112_ = 10000f;
}
let _e616 = phi_7112_;
let _e618 = tw[0u];
let _e620 = tw[1u];
let _e622 = min(_e616, min(_e618, _e620));
let _e623 = ro_3;
let _e624 = rd_4;
P_7 = (_e623 + (_e624 * _e622));
phi_7153_ = 1f;
phi_7142_ = vec3<f32>(0f, 0f, 0f);
phi_7125_ = _e622;
if (_e622 == _e616) {
let _e628 = lwR;
let _e630 = lwR;
let _e631 = P_7;
f2_ = smoothstep(vec2(-(_e628)), vec2(_e630), _e631.xz);
let _e637 = lwQ[2i];
let _e639 = lwQ[1i];
let _e641 = f2_[0u];
let _e645 = lwQ[3i];
let _e647 = lwQ[0i];
let _e649 = f2_[1u];
let _e654 = lwR;
let _e656 = P_7[0u];
let _e659 = P_7[2u];
param_248 = (2.5f * (_e654 - max(abs(_e656), abs(_e659))));
let _e664 = ldFade_f((&param_248));
let _e667 = (((mix(_e637, _e639, vec3(_e641)) + mix(_e645, _e647, vec3(_e649))) * 0.0045f) * (1f - (0.6f * _e664)));
let _e668 = rd_4[1u];
let _e669 = (1f + _e668);
let _e670 = (_e669 * _e669);
let _e673 = (0.16f + ((0.75f * _e670) * _e670));
let _e674 = rd_4[1u];
rd_4[1u] = -(_e674);
let _e676 = ldDay;
phi_7114_ = _e667;
if (_e676 > 0f) {
let _e680 = given.uKind[0i];
let _e686 = lwR;
let _e687 = P_7[0u];
let _e689 = P_7[2u];
param_249 = (2.5f * (_e686 - max(abs(_e687), abs(_e689))));
let _e694 = ldFade_f((&param_249));
let _e698 = ldDay;
phi_7114_ = mix(_e667, ((((vec3<f32>(0.2f, 0.2f, 0.2f) + _e680) * 0.3f) * (0.6f + (0.4f * _e673))) * (1f - (0.4f * _e694))), vec3(_e698));
}
let _e702 = phi_7114_;
let _e705 = given.uOwn[7i];
phi_7116_ = _e702;
if (_e705 != 0f) {
let _e707 = lwQ[1i];
let _e708 = lwQ[3i];
let _e711 = ldDay;
let _e721 = given.uRes[1u];
let _e723 = P_7;
param_250 = _e723;
param_251 = ((2f * _e622) / _e721);
let _e724 = lwSun_f((&param_250), (&param_251));
phi_7116_ = (_e702 + ((((((_e707 + _e708) + vec3<f32>(0.25f, 0.25f, 0.25f)) + vec3((0.4f * _e711))) * 0.05f) * abs(_e705)) * _e724));
}
let _e728 = phi_7116_;
let _e729 = ldSand;
phi_7120_ = _e728;
phi_7119_ = _e673;
if (_e729 > 0f) {
let _e731 = P_7;
let _e737 = given.uRes[1u];
let _e739 = rd_4[1u];
param_252 = (_e731.xz * 1.3f);
param_253 = (((1.5f * _e622) / _e737) / max(_e739, 0.05f));
let _e742 = ldDunes_f((&param_252), (&param_253));
let _e744 = lwAll;
let _e747 = ldDay;
let _e752 = ldSand;
let _e755 = ldSand;
phi_7120_ = mix(_e728, (((((_e728 * 3f) + (_e744 * 0.035f)) + (_e728 * _e747)) * _e742) * _e742), vec3(_e752));
phi_7119_ = (_e673 * (1f - _e755));
}
let _e759 = phi_7120_;
let _e761 = phi_7119_;
let _e762 = ldWater;
phi_7154_ = _e761;
phi_7143_ = _e759;
if (_e762 > 0f) {
let _e764 = P_7;
param_254 = (_e764.xz * 1.6f);
let _e767 = ldRipple_f((&param_254));
let _e769 = given.uLow;
let _e773 = ldWater;
rp_1 = ((_e767 * (0.05f + (0.1f * _e769))) * _e773);
let _e775 = rd_4;
let _e777 = rp_1[0u];
let _e779 = rp_1[1u];
let _e782 = normalize((_e775 + vec3<f32>(_e777, 0f, _e779)));
rd_4 = _e782;
m = (_e594 / max(abs(_e782), vec3<f32>(0.0001f, 0.0001f, 0.0001f)));
let _e788 = ldWater;
let _e790 = ldWater;
phi_7154_ = mix(_e761, (0.35f + (0.65f * _e670)), _e788);
phi_7143_ = (_e759 * (1f - (0.7f * _e790)));
}
let _e795 = phi_7154_;
let _e797 = phi_7143_;
let _e798 = lwR;
let _e800 = P_7;
let _e803 = m;
tw = (((_e598 * _e798) - _e800.xz) * _e803.xz);
let _e806 = tw[0u];
let _e807 = tw[1u];
let _e810 = rd_4;
let _e811 = tw[0u];
let _e812 = tw[1u];
P_7 = (_e800 + (_e810 * min(_e811, _e812)));
phi_7153_ = _e795;
phi_7142_ = _e797;
phi_7125_ = (_e622 + min(_e806, _e807));
}
let _e817 = phi_7153_;
let _e819 = phi_7142_;
let _e821 = phi_7125_;
let _e822 = tw[0u];
let _e823 = tw[1u];
if (_e822 < _e823) {
let _e826 = sg[0u];
phi_7123_ = vec3<f32>(-(_e826), 0f, 0f);
} else {
let _e830 = sg[2u];
phi_7123_ = vec3<f32>(0f, 0f, -(_e830));
}
let _e834 = phi_7123_;
N_3 = _e834;
let _e838 = given.uRes[1u];
let _e840 = P_7;
param_255 = _e840;
param_256 = _e834;
param_257 = ((1.5f * _e821) / _e838);
let _e841 = lwWall_f((&param_255), (&param_256), (&param_257));
let _e842 = ldAir;
phi_7135_ = _e841;
if (_e842 > 0f) {
let _e844 = rd_4;
param_258 = _e844;
let _e845 = ldSky_f((&param_258));
let _e848 = P_7[1u];
let _e849 = ldAir;
let _e854 = N_3[2u];
phi_7135_ = mix(_e841, (_e845 * 0.5f), vec3(smoothstep(-0.01f, 0.01f, ((_e848 - mix(9f, 2.5f, sqrt(_e849))) - select(0.9f, 0f, (_e854 < 0f))))));
}
let _e862 = phi_7135_;
let _e866 = clamp((5f * max(_e525, abs(_e492))), 0f, 1f);
let _e867 = ldAir;
let _e870 = ((_e867 == 0f) && (_e866 > 0f));
phi_5976_ = _e870;
if _e870 {
let _e871 = rd_4[1u];
phi_5976_ = (_e871 > 0.001f);
}
let _e874 = phi_5976_;
phi_7160_ = _e862;
if _e874 {
let _e875 = P_7;
let _e877 = rd_4;
let _e880 = P_7[1u];
let _e883 = rd_4[1u];
let _e886 = (_e875.xz + ((_e877.xz * (6.6f - _e880)) / vec2(_e883)));
X_4 = _e886;
ax = abs(_e886);
let _e888 = lwR;
let _e890 = ax[0u];
let _e892 = ax[1u];
let _e894 = (_e888 - max(_e890, _e892));
let _e895 = fwidth(_e894);
let _e896 = (_e895 + 0.01f);
let _e897 = ax[0u];
let _e898 = ax[1u];
if (_e897 > _e898) {
let _e901 = X_4[0u];
if (_e901 < 0f) {
let _e904 = lwQ[1i];
phi_7127_ = _e904;
} else {
let _e906 = lwQ[2i];
phi_7127_ = _e906;
}
let _e908 = phi_7127_;
phi_7128_ = _e908;
} else {
let _e910 = X_4[1u];
if (_e910 > 0f) {
let _e913 = lwQ[3i];
phi_7126_ = _e913;
} else {
let _e915 = lwQ[0i];
phi_7126_ = _e915;
}
let _e917 = phi_7126_;
phi_7128_ = _e917;
}
let _e919 = phi_7128_;
let _e920 = lwAll;
let _e924 = (-0.01f - _e895);
let _e925 = lwSlot;
let _e932 = lwSlot;
let _e934 = max((_e894 - _e932), 0f);
let _e939 = (mix((_e920 * 0.05f), ((_e919 * 0.5f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((1f - smoothstep(_e924, _e896, (_e894 - _e925))))) + ((_e919 * 0.12f) * exp((_e934 * -3f))));
let _e942 = given.uOwn[7i];
phi_7129_ = _e939;
if (_e942 != 0f) {
let _e944 = lwR;
param_259 = _e886;
let _e946 = lwR;
param_260 = _e946;
param_261 = (2f * _e944);
param_262 = _e896;
let _e947 = ldBars_f((&param_259), (&param_260), (&param_261), (&param_262));
phi_7129_ = (_e939 * mix(1f, _e947, 0.9f));
}
let _e951 = phi_7129_;
let _e952 = ldDay;
phi_7137_ = _e951;
if (_e952 > 0f) {
let _e954 = lwSlot;
let _e961 = given.uKind[2i];
let _e963 = lwSlot;
let _e969 = ldDay;
phi_7137_ = mix(_e951, ((_e961 * ((1f - smoothstep(_e924, _e896, (_e954 - _e894))) * 0.12f)) + (vec3<f32>(0.5f, 0.5f, 0.5f) * (1f - smoothstep(_e924, _e896, (_e894 - _e963))))), vec3((0.6f * _e969)));
}
let _e974 = phi_7137_;
let _e975 = P_7[1u];
phi_7160_ = mix(_e862, _e974, vec3((_e866 * smoothstep(-0.02f, 0.02f, (_e975 - 6.6f)))));
}
let _e982 = phi_7160_;
let _e984 = (_e819 + (_e982 * _e817));
let _e985 = ldHaze;
phi_7164_ = _e984;
if (_e985 > 0f) {
let _e988 = gl_FragCoord_1[0u];
let _e990 = gl_FragCoord_1[1u];
let _e992 = gl_FragCoord_1;
phi_7163_ = vec3<f32>(0f, 0f, 0f);
phi_7161_ = 0i;
loop {
let _e1003 = phi_7163_;
let _e1005 = phi_7161_;
local_2 = _e1003;
if (_e1005 < 16i) {
let _e1007 = ro_3;
let _e1014 = (_e1007 + (((_e624 * min(_e622, 9f)) * (f32(_e1005) + fract((52.983f * fract(dot(vec4<f32>(_e988, (_e838 - _e990), _e992.z, _e992.w).xy, vec2<f32>(0.0671f, 0.0058f))))))) * vec3<f32>(0.0625f, 0.0625f, 0.0625f)));
Q = _e1014;
let _e1016 = lwQ[1i];
let _e1018 = lwQ[3i];
let _e1020 = lwAll;
param_263 = _e1014;
param_264 = 0.09f;
let _e1022 = lwSun_f((&param_263), (&param_264));
let _e1025 = Q[1u];
param_265 = (max((6.6f - _e1025), 0f) * 0.16f);
let _e1029 = ldFade_f((&param_265));
local_3 = (_e1003 + ((((_e1016 + _e1018) + _e1020) * _e1022) * _e1029));
continue;
} else {
break;
}
continuing {
let _e1085 = local_3;
phi_7163_ = _e1085;
phi_7161_ = (_e1005 + 1i);
}
}
let _e1033 = ldHaze;
let _e1037 = ldHaze;
let _e1039 = local_2;
let _e1044 = (*p_6);
let _e1045 = (_e1044 * 3f);
let _e1047 = given.uTime;
param_266 = vec3<f32>(_e1045.x, _e1045.y, (_e1047 * 0.06f));
let _e1052 = noise_f((&param_266));
phi_7164_ = ((_e984 * (1f - (0.45f * _e1033))) + ((((_e1039 * _e1037) * min(_e622, 9f)) * 0.0036f) * (0.75f + (0.5f * _e1052))));
}
let _e1058 = phi_7164_;
return (_e1058 * 2.4f);
}
fn ldInkOf_f(c_9: ptr<function, vec3<f32>>, lv: ptr<function, f32>, ca: ptr<function, f32>, sa: ptr<function, f32>) -> vec3<f32> {
var param_267: vec3<f32>;
var param_268: f32;
let _e455 = (*c_9);
param_267 = _e455;
param_268 = 1.6f;
let _e456 = ldRich_f((&param_267), (&param_268));
(*c_9) = _e456;
let _e457 = (*c_9);
let _e458 = (*c_9);
(*c_9) = (_e458 * _e457);
let _e460 = (*c_9);
let _e461 = (*ca);
let _e464 = (*c_9)[2u];
let _e466 = (*c_9)[1u];
let _e469 = (*c_9)[0u];
let _e470 = (*c_9)[2u];
let _e472 = (*c_9)[1u];
let _e473 = (*c_9)[0u];
let _e476 = (*sa);
let _e479 = (*c_9);
let _e481 = (*ca);
(*c_9) = (((_e460 * _e461) + (vec3<f32>((_e464 - _e466), (_e469 - _e470), (_e472 - _e473)) * _e476)) + vec3((dot(_e479, vec3<f32>(0.3333f, 0.3333f, 0.3333f)) * (1f - _e481))));
let _e486 = (*c_9);
let _e488 = (*lv);
let _e490 = (*lv);
let _e495 = given.uEnergy;
return (((max(_e486, vec3<f32>(0f, 0f, 0f)) * _e488) * (0.4f + (0.6f * _e490))) * (0.65f + (0.8f * _e495)));
}
fn ldLights_f() {
var param_269: vec3<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec3<f32>;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: vec3<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: f32;
var phi_796_: bool;
var phi_803_: bool;
let _e474 = given.uTime;
ldWave = sin(((vec3<f32>(0.031f, 0.048f, 0.065f) * _e474) + vec3<f32>(0f, 2f, 4f)));
let _e479 = given.uLoop;
let _e487 = (6.2831855f * ((0.03f * sin((6.2831855f * _e479))) + (0.025f * sin((_e474 * 0.017f)))));
let _e488 = cos(_e487);
let _e490 = (sin(_e487) * 0.57735f);
let _e493 = given.uKind[0i];
param_269 = _e493;
let _e495 = given.uDrone;
param_270 = _e495;
param_271 = _e488;
param_272 = _e490;
let _e496 = ldInkOf_f((&param_269), (&param_270), (&param_271), (&param_272));
ldInk[0i] = _e496;
let _e500 = given.uKind[1i];
param_273 = _e500;
let _e502 = given.uPad;
param_274 = _e502;
param_275 = _e488;
param_276 = _e490;
let _e503 = ldInkOf_f((&param_273), (&param_274), (&param_275), (&param_276));
ldInk[1i] = _e503;
let _e507 = given.uKind[2i];
param_277 = _e507;
let _e509 = given.uTexture;
param_278 = _e509;
param_279 = _e488;
param_280 = _e490;
let _e510 = ldInkOf_f((&param_277), (&param_278), (&param_279), (&param_280));
ldInk[2i] = _e510;
let _e514 = given.uKind[3i];
param_281 = _e514;
let _e516 = given.uPhrase;
param_282 = _e516;
param_283 = _e488;
param_284 = _e490;
let _e517 = ldInkOf_f((&param_281), (&param_282), (&param_283), (&param_284));
ldInk[3i] = _e517;
let _e521 = given.uKind[4i];
param_285 = _e521;
let _e523 = given.uHits;
param_286 = _e523;
param_287 = _e488;
param_288 = _e490;
let _e524 = ldInkOf_f((&param_285), (&param_286), (&param_287), (&param_288));
ldInk[4i] = _e524;
let _e531 = vec3((0.5f + (0.5f * sin(((_e474 * 0.019f) + 0.6f)))));
ldDusk[0i] = mix(vec3<f32>(0.66f, 0.15f, 0.1f), vec3<f32>(0.58f, 0.12f, 0.22f), _e531);
ldDusk[1i] = mix(vec3<f32>(0.17f, 0.08f, 0.42f), vec3<f32>(0.08f, 0.12f, 0.42f), _e531);
let _e538 = given.uOwn[1i];
ldRow = max(_e538, 0f);
ldArch = max(-(_e538), 0f);
let _e544 = given.uOwn[3i];
ldWater = max(_e544, 0f);
ldSand = max(-(_e544), 0f);
let _e550 = given.uOwn[4i];
ldAir = max(_e550, 0f);
ldStone = max(-(_e550), 0f);
let _e556 = given.uOwn[6i];
ldDay = max(_e556, 0f);
ldHaze = max(-(_e556), 0f);
let _e562 = given.uOwn[7i];
ldBar = _e562;
let _e565 = given.uOwn[0i];
let _e566 = (_e565 != 0f);
phi_796_ = _e566;
if !(_e566) {
phi_796_ = (_e538 != 0f);
}
let _e570 = phi_796_;
phi_803_ = _e570;
if !(_e570) {
phi_803_ = (_e562 != 0f);
}
let _e574 = phi_803_;
ldForm = _e574;
let _e580 = given.uOwn[2i];
let _e589 = given.uOwn[5i];
let _e597 = clamp((3f * (((((((abs(_e565) + abs(_e538)) + abs(_e580)) + abs(_e544)) + abs(_e550)) + abs(_e589)) + abs(_e556)) + abs(_e562))), 0f, 1f);
if (_e597 > 0f) {
param_289 = _e500;
param_290 = 1.25f;
let _e599 = ldRich_f((&param_289), (&param_290));
param_291 = _e493;
param_292 = 1.25f;
let _e600 = ldRich_f((&param_291), (&param_292));
let _e601 = ldDusk[0i];
let _e604 = vec3(_e597);
ldDusk[0i] = mix(_e601, ((_e599 * _e599) * 0.75f), _e604);
let _e606 = ldDusk[1i];
ldDusk[1i] = mix(_e606, ((_e600 * _e600) * 0.7f), _e604);
}
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: vec3<f32>;
var phi_7165_: vec3<f32>;
ldLights_f();
let _e454 = given.uVar;
if (_e454 > 0.5f) {
let _e456 = (*p_7);
param_293 = _e456;
let _e457 = ldWell_f((&param_293));
phi_7165_ = _e457;
} else {
let _e458 = (*p_7);
param_294 = _e458;
let _e459 = ldDoor_f((&param_294));
phi_7165_ = _e459;
}
let _e461 = phi_7165_;
param_295 = _e461;
let _e462 = screenOf_f((&param_295));
return _e462;
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e450 = (*a_3);
let _e451 = cos(_e450);
let _e452 = (*a_3);
let _e453 = sin(_e452);
return mat2x2<f32>(vec2<f32>(_e451, -(_e453)), vec2<f32>(_e453, _e451));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_296: f32;
var phi_7166_: f32;
let _e453 = given.uStand[0u];
param_296 = _e453;
let _e454 = rot_f((&param_296));
let _e455 = (*p_8);
(*p_8) = (_e454 * _e455);
let _e459 = given.uBend[0u];
if (_e459 > 1.5f) {
let _e461 = (6.2831855f / _e459);
let _e462 = (*p_8);
let _e463 = length(_e462);
if (_e463 > 0.00001f) {
let _e466 = (*p_8)[1u];
let _e468 = (*p_8)[0u];
phi_7166_ = atan2(_e466, _e468);
} else {
phi_7166_ = 0f;
}
let _e471 = phi_7166_;
let _e478 = abs(((_e471 - (floor((_e471 / _e461)) * _e461)) - (3.1415927f / _e459)));
(*p_8) = (vec2<f32>(cos(_e478), sin(_e478)) * _e463);
}
let _e485 = given.uBend[1u];
let _e487 = (*p_8);
let _e488 = (*p_8);
let _e493 = (*p_8);
(*p_8) = (_e493 * max(0.2f, (1f + ((0.55f * _e485) * dot(_e487, _e488)))));
let _e497 = given.uBend[2u];
let _e500 = (*p_8)[1u];
let _e503 = given.uTime;
let _e507 = (*p_8)[1u];
let _e515 = (*p_8)[0u];
let _e520 = (*p_8)[0u];
let _e529 = (*p_8);
(*p_8) = (_e529 + (vec2<f32>((sin(((_e500 * 9f) + (_e503 * 0.53f))) + (0.6f * sin(((_e507 * 21f) - (_e503 * 0.71f))))), (sin(((_e515 * 8f) - (_e503 * 0.47f))) + (0.6f * sin(((_e520 * 19f) + (_e503 * 0.67f)))))) * (0.02f * _e497)));
let _e531 = (*p_8);
let _e534 = given.uStand[3u];
let _e538 = given.uStand;
return ((_e531 / vec2(_e534)) + _e538.yz);
}
fn main_1() {
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: vec3<f32>;
var param_300: vec2<f32>;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: vec3<f32>;
var param_304: vec2<f32>;
var phi_6854_: vec2<f32>;
var phi_6855_: vec3<f32>;
ldHw = 0.46f;
ldHi = 2.24f;
lwR = 2f;
lwSlot = 0.55f;
let _e458 = gl_FragCoord_1[0u];
let _e461 = given.uRes[1u];
let _e463 = gl_FragCoord_1[1u];
let _e465 = gl_FragCoord_1;
let _e470 = vec4<f32>(_e458, (_e461 - _e463), _e465.z, _e465.w).xy;
let _e472 = given.uRes;
let _e476 = ((_e470 - (_e472 * 0.5f)) / vec2(_e461));
let _e478 = given.uSize;
let _e481 = (_e476 / vec2((0.5f + _e478)));
let _e483 = given.uWorld;
let _e484 = (_e483 > 0.5f);
phi_6854_ = _e481;
if _e484 {
param_297 = _e481;
let _e485 = worldStand_f((&param_297));
phi_6854_ = _e485;
}
let _e487 = phi_6854_;
param_298 = _e487;
let _e488 = render_f((&param_298));
let _e489 = max(_e488, vec3<f32>(0f, 0f, 0f));
phi_6855_ = _e489;
if _e484 {
param_299 = _e489;
param_300 = _e476;
let _e490 = worldColour_f((&param_299), (&param_300));
phi_6855_ = _e490;
}
let _e492 = phi_6855_;
param_301 = _e492;
let _e494 = given.uHue;
param_302 = _e494;
let _e495 = hueShift_f((&param_301), (&param_302));
param_303 = _e495;
let _e496 = grade_f((&param_303));
let _e498 = given.uTime;
param_304 = (_e470 + vec2((fract(_e498) * 91.7f)));
let _e503 = hash21_f((&param_304));
let _e508 = clamp((_e496 + vec3(((_e503 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e508.x, _e508.y, _e508.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
