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
var<private> rrNight: f32;
var<private> rrGrain: f32;
var<private> rrPx: f32;
var<private> rrLoud: f32;
var<private> rrLv: vec4<f32>;
var<private> rrHit: f32;
var<private> rrMost: f32;
var<private> rrLife: f32;
var<private> rrSeed: f32;
var<private> rrR: f32;
var<private> rrDown: f32;
var<private> rrAt: vec2<f32>;
var<private> rrX: f32;
var<private> rrTip: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e457 = (*p);
(*p) = fract((_e457 * vec2<f32>(105.354f, 406.228f)));
let _e460 = (*p);
let _e461 = (*p);
let _e464 = (*p);
(*p) = (_e464 + vec2(dot(_e460, (_e461 + vec2<f32>(47.04f, 47.04f)))));
let _e468 = (*p)[0u];
let _e470 = (*p)[1u];
return fract((_e468 * _e470));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e457 = (*c);
let _e465 = (*c)[2u];
let _e469 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e457.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e469)) * _e465);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e459 = (*c_1);
let _e464 = (*c_1);
let _e470 = (*c_1)[2u];
let _e472 = (*c_1)[1u];
let _e475 = mix(vec4<f32>(_e459.z, _e459.y, -1f, 0.6666667f), vec4<f32>(_e464.y, _e464.z, 0f, -0.33333334f), vec4(step(_e470, _e472)));
q = _e475;
let _e478 = (*c_1)[0u];
let _e483 = (*c_1)[0u];
let _e488 = q[0u];
let _e489 = (*c_1)[0u];
r = mix(vec4<f32>(_e475.x, _e475.y, _e475.w, _e478), vec4<f32>(_e483, _e475.y, _e475.z, _e475.x), vec4(step(_e488, _e489)));
let _e494 = r[0u];
let _e496 = r[3u];
let _e498 = r[1u];
let _e500 = (_e494 - min(_e496, _e498));
let _e502 = r[2u];
let _e503 = r[3u];
let _e504 = r[1u];
let _e511 = r[0u];
let _e514 = r[0u];
return vec3<f32>(abs((_e502 + ((_e503 - _e504) / ((6f * _e500) + 0.000001f)))), (_e500 / (_e511 + 0.000001f)), _e514);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4612_: bool;
let _e461 = given.uCalm;
let _e462 = (_e461 <= 0f);
phi_4612_ = _e462;
if _e462 {
let _e464 = given.uPull;
phi_4612_ = (_e464 <= 0f);
}
let _e467 = phi_4612_;
if _e467 {
let _e468 = (*c_2);
return _e468;
}
let _e469 = (*c_2);
param = _e469;
let _e470 = gradeToHsv_f((&param));
h = _e470;
let _e472 = given.uArcMid;
let _e474 = given.uArcWide;
let _e476 = h[0u];
let _e484 = h[1u];
let _e487 = h[2u];
param_1 = vec3<f32>(fract((_e472 + (_e474 * sin((6.2831855f * (_e476 - 0.32f)))))), (_e484 * 0.9f), _e487);
let _e489 = gradeToRgb_f((&param_1));
let _e490 = (*c_2);
let _e492 = given.uPull;
(*c_2) = mix(_e490, _e489, vec3(_e492));
let _e495 = (*c_2);
let _e497 = (*c_2);
(*c_2) = mix(_e497, vec3(dot(_e495, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e461));
let _e501 = min(_e461, 0.5f);
let _e502 = (*c_2);
return ((_e502 * (1f - (0.2f * _e501))) + vec3((0.024f * _e501)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e458 = (*turn);
let _e459 = (_e458 * 6.2831855f);
let _e460 = cos(_e459);
let _e461 = (*c_3);
let _e463 = (*c_3);
let _e468 = (*c_3);
return (((_e461 * _e460) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e463) * sin(_e459))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e468)) * (1f - _e460)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e457 = (*c_4);
return dot(_e457, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4923_: f32;
var phi_4924_: vec3<f32>;
var phi_4925_: f32;
let _e461 = (*c_5);
let _e465 = given.uTouch[0u];
(*c_5) = (min(_e461, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e465)));
let _e469 = (*c_5);
let _e472 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e469, vec3((1f + (select(1.1f, 0.7f, (_e472 < 0f)) * _e472)))), vec3<f32>(0f, 0f, 0f));
let _e480 = (*c_5);
param_2 = _e480;
let _e481 = worldLight_f((&param_2));
let _e484 = given.uTouch[3u];
phi_4923_ = _e481;
if (_e484 > 0f) {
let _e486 = (*c_5);
(*c_5) = max((_e486 + vec3((_e484 * (1f - (2f * min(_e481, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e494 = (*c_5);
param_3 = _e494;
let _e495 = worldLight_f((&param_3));
phi_4923_ = _e495;
}
let _e497 = phi_4923_;
let _e499 = given.uToned;
if (_e499 > 0f) {
let _e501 = clamp(_e497, 0f, 1f);
if (_e501 < 0.5f) {
let _e505 = given.uTones[0i];
let _e508 = given.uTones[1i];
phi_4924_ = mix(_e505, _e508, vec3(smoothstep(0f, 0.5f, _e501)));
} else {
let _e514 = given.uTones[1i];
let _e517 = given.uTones[2i];
phi_4924_ = mix(_e514, _e517, vec3(smoothstep(0.5f, 1f, _e501)));
}
let _e522 = phi_4924_;
let _e523 = (*c_5);
(*c_5) = mix(_e523, _e522, vec3(_e499));
}
let _e526 = (*c_5);
param_4 = _e526;
let _e527 = worldLight_f((&param_4));
let _e529 = (*c_5);
let _e532 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e527), _e529, vec3((1f + (select(1.2f, 1f, (_e532 < 0f)) * _e532)))), vec3<f32>(0f, 0f, 0f));
let _e542 = given.uMist[3u];
if (_e542 > 0f) {
let _e545 = (*p_1)[1u];
let _e547 = clamp((0.5f + _e545), 0f, 1f);
let _e549 = given.uMistFrom;
if (_e549 < 0f) {
phi_4925_ = mix(1f, (1f - _e547), -(_e549));
} else {
phi_4925_ = mix(1f, _e547, _e549);
}
let _e556 = phi_4925_;
let _e557 = (*c_5);
let _e559 = given.uMist;
(*c_5) = mix(_e557, _e559.xyz, vec3(clamp((_e542 * mix(1f, (1.4f * _e556), abs(_e549))), 0f, 1f)));
}
let _e568 = (*c_5);
let _e570 = given.uEdge;
let _e571 = (*p_1);
return (_e568 * (1f - (_e570 * smoothstep(0.3f, 1.05f, length((_e571 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rrPut_f(col: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>, grain: ptr<function, vec3<f32>>, most: ptr<function, f32>) {
let _e460 = (*ink);
let _e462 = (*grain)[1u];
let _e467 = (*grain)[2u];
let _e471 = (*grain)[2u];
let _e476 = (*col);
let _e478 = (*grain)[0u];
let _e479 = (*most);
(*col) = mix(_e476, (((_e460 * (0.84f + (0.3f * _e462))) * (1f + (0.22f * _e467))) + vec3((0.04f * max(_e471, 0f)))), vec3((_e478 * _e479)));
return;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e459 = (*p_2);
param_5 = _e459;
let _e460 = hash21_f((&param_5));
let _e461 = (*p_2);
param_6 = ((_e461 + vec2(_e460)) + vec2<f32>(17.3f, 17.3f));
let _e465 = hash21_f((&param_6));
return vec2<f32>(_e460, _e465);
}
fn rrDots_f(g: ptr<function, vec2<f32>>, pg: ptr<function, f32>, size: ptr<function, f32>, dens: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var h2_: vec2<f32>;
var phi_4818_: f32;
let _e464 = (*g);
let _e467 = (*seed);
let _e475 = (*g);
(*g) = (_e475 + (abs((fract(((_e464.yx * vec2<f32>(0.23f, 0.29f)) + vec2((_e467 * 0.17f)))) - vec2<f32>(0.5f, 0.5f))) * 0.9f));
let _e477 = (*g);
let _e478 = floor(_e477);
let _e483 = (*seed);
param_7 = ((_e478 - (floor((_e478 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2(_e483));
let _e486 = hash22_f((&param_7));
h_1 = _e486;
let _e488 = h_1[0u];
let _e491 = h_1[1u];
let _e495 = h_1[1u];
let _e497 = h_1[0u];
h2_ = vec2<f32>(fract(((_e488 * 37.7f) + (_e491 * 11.3f))), fract(((_e495 * 53.1f) + (_e497 * 7.9f))));
let _e502 = (*size);
let _e504 = h2_[1u];
let _e508 = min((_e502 * (0.6f + (0.75f * _e504))), 0.4f);
let _e509 = (*g);
let _e516 = ((fract(_e509) - vec2<f32>(0.5f, 0.5f)) - ((_e486 - vec2<f32>(0.5f, 0.5f)) * (1f - (2f * _e508))));
let _e517 = length(_e516);
let _e518 = (*dens);
let _e521 = h2_[0u];
let _e525 = (*dens);
let _e528 = (*pg);
let _e531 = (*pg);
let _e536 = ((1f - smoothstep((_e508 - (_e528 * 0.7f)), (_e508 + (_e531 * 0.7f)), _e517)) * (clamp((((_e518 * 1.12f) - _e521) * 7f), 0f, 1f) * step(0.0005f, _e525)));
let _e537 = (*dens);
let _e540 = (*size);
let _e542 = (*size);
let _e546 = given.uOwn[7i];
phi_4818_ = _e536;
if (_e546 > 0f) {
let _e548 = (_e508 * 0.62f);
let _e549 = (*pg);
let _e551 = (*pg);
phi_4818_ = (_e536 * (1f - (_e546 * (1f - smoothstep((_e548 - _e549), (_e548 + (_e551 * 0.3f)), _e517)))));
}
let _e560 = phi_4818_;
let _e561 = (*pg);
let _e562 = smoothstep(0.35f, 0.9f, _e561);
let _e565 = h2_[1u];
return vec3<f32>(mix(_e560, min((((min(_e537, 1f) * 2.4f) * _e540) * _e542), 0.9f), _e562), mix(_e565, 0.5f, _e562), mix((dot(_e516, vec2<f32>(-0.7f, 0.7f)) / _e508), 0f, _e562));
}
fn rrFlock_f(col_1: ptr<function, vec3<f32>>, ink_1: ptr<function, vec3<f32>>, q_1: ptr<function, vec2<f32>>, wide: ptr<function, f32>, K: ptr<function, f32>, dens_1: ptr<function, f32>, seed_1: ptr<function, f32>) {
var param_8: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: f32;
let _e472 = (*q_1);
let _e473 = (*q_1);
let _e475 = (*wide);
let _e476 = (*wide);
let _e478 = (dot(_e472, _e473) / (_e475 * _e476));
let _e480 = (*dens_1);
if ((_e478 > 4f) || (_e480 < 0.004f)) {
return;
}
let _e483 = rrGrain;
let _e484 = (*K);
(*K) = (_e484 / _e483);
let _e486 = (*q_1);
let _e487 = (*wide);
let _e490 = (*K);
let _e492 = (*seed_1);
let _e496 = rrPx;
let _e497 = (*K);
let _e499 = (*wide);
let _e501 = rrGrain;
let _e503 = (*K);
let _e505 = (*wide);
let _e508 = (*dens_1);
param_8 = (((_e486 / vec2(_e487)) * _e490) + vec2((_e492 * 17f)));
param_9 = ((_e496 * _e497) / _e499);
param_10 = min((((0.0034f * _e501) * _e503) / _e505), 0.32f);
param_11 = (_e508 * exp((_e478 * -1.4f)));
let _e513 = (*seed_1);
param_12 = _e513;
let _e514 = rrDots_f((&param_8), (&param_9), (&param_10), (&param_11), (&param_12));
let _e515 = (*col_1);
param_13 = _e515;
let _e516 = (*ink_1);
param_14 = _e516;
param_15 = _e514;
param_16 = 0.95f;
rrPut_f((&param_13), (&param_14), (&param_15), (&param_16));
let _e517 = param_13;
(*col_1) = _e517;
return;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e457 = (*a);
let _e458 = cos(_e457);
let _e459 = (*a);
let _e460 = sin(_e459);
return mat2x2<f32>(vec2<f32>(_e458, -(_e460)), vec2<f32>(_e460, _e458));
}
fn rrInk_f(k: ptr<function, i32>) -> vec3<f32> {
var phi_4819_: vec3<f32>;
var phi_4820_: vec3<f32>;
var phi_4821_: vec3<f32>;
var phi_4822_: vec3<f32>;
var phi_4823_: vec3<f32>;
var phi_4824_: vec3<f32>;
var phi_4825_: vec3<f32>;
var phi_4830_: vec3<f32>;
let _e457 = (*k);
if (_e457 == 0i) {
phi_4821_ = vec3<f32>(0.16f, 0.24f, 0.31f);
} else {
let _e459 = (*k);
if (_e459 == 1i) {
phi_4820_ = vec3<f32>(0.5f, 0.24f, 0.3f);
} else {
let _e461 = (*k);
if (_e461 == 2i) {
phi_4819_ = vec3<f32>(0.6f, 0.4f, 0.13f);
} else {
let _e463 = (*k);
phi_4819_ = select(vec3<f32>(0.55f, 0.2f, 0.14f), vec3<f32>(0.24f, 0.33f, 0.25f), vec3((_e463 == 3i)));
}
let _e468 = phi_4819_;
phi_4820_ = _e468;
}
let _e470 = phi_4820_;
phi_4821_ = _e470;
}
let _e472 = phi_4821_;
let _e473 = (*k);
if (_e473 == 0i) {
let _e477 = given.uKind[0i];
phi_4825_ = _e477;
} else {
let _e478 = (*k);
if (_e478 == 1i) {
let _e482 = given.uKind[1i];
phi_4824_ = _e482;
} else {
let _e483 = (*k);
if (_e483 == 2i) {
let _e487 = given.uKind[2i];
phi_4823_ = _e487;
} else {
let _e488 = (*k);
if (_e488 == 3i) {
let _e492 = given.uKind[3i];
phi_4822_ = _e492;
} else {
let _e495 = given.uKind[4i];
phi_4822_ = _e495;
}
let _e497 = phi_4822_;
phi_4823_ = _e497;
}
let _e499 = phi_4823_;
phi_4824_ = _e499;
}
let _e501 = phi_4824_;
phi_4825_ = _e501;
}
let _e503 = phi_4825_;
let _e510 = rrNight;
let _e512 = mix(mix((_e472 * 0.85f), ((_e503 * _e503) * 0.7f), vec3<f32>(0.4f, 0.4f, 0.4f)), (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e503 * 0.55f)), vec3(_e510));
let _e515 = given.uOwn[7i];
phi_4830_ = _e512;
if (_e515 < 0f) {
let _e519 = given.uKind[4i];
let _e520 = (*k);
phi_4830_ = mix(_e512, (_e519 * (0.8f + (0.06f * f32(_e520)))), vec3((_e515 * -0.85f)));
}
let _e530 = phi_4830_;
return _e530;
}
fn rrEnds_f(m: ptr<function, vec2<f32>>, x: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var phi_4849_: f32;
let _e459 = (*s);
let _e461 = (*s);
let _e462 = (*x);
let _e470 = given.uOwn[6i];
phi_4849_ = (smoothstep(-1.5f, -1f, _e459) * (1f - smoothstep(0.65f, 1.1f, (_e461 + (0.5f * _e462)))));
if (_e470 > 0.5f) {
let _e472 = (*m);
let _e474 = length((_e472 - vec2<f32>(-0.06f, 0.07f)));
phi_4849_ = (smoothstep(0.07f, 0.13f, _e474) * (1f - smoothstep(0.75f, 1.15f, _e474)));
}
let _e480 = phi_4849_;
return _e480;
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
let _e462 = (*p_3);
let _e463 = floor(_e462);
let _e464 = (*p_3);
let _e465 = fract(_e464);
f = ((_e465 * _e465) * (vec2<f32>(3f, 3f) - (_e465 * 2f)));
param_17 = _e463;
let _e470 = hash21_f((&param_17));
param_18 = (_e463 + vec2<f32>(1f, 0f));
let _e472 = hash21_f((&param_18));
let _e474 = f[0u];
param_19 = (_e463 + vec2<f32>(0f, 1f));
let _e477 = hash21_f((&param_19));
param_20 = (_e463 + vec2<f32>(1f, 1f));
let _e479 = hash21_f((&param_20));
let _e480 = f[0u];
let _e483 = f[1u];
return mix(mix(_e470, _e472, _e474), mix(_e477, _e479, _e480), _e483);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_21: vec2<f32>;
var param_22: f32;
var phi_4793_: f32;
var phi_4792_: f32;
var phi_4791_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4793_ = 0.5f;
phi_4792_ = 0f;
phi_4791_ = 0i;
loop {
let _e460 = phi_4793_;
let _e462 = phi_4792_;
let _e464 = phi_4791_;
local = _e462;
if (_e464 < 5i) {
let _e466 = (*p_4);
param_21 = _e466;
let _e467 = noise_f((&param_21));
param_22 = 0.5f;
let _e470 = rot_f((&param_22));
let _e471 = (*p_4);
(*p_4) = (((_e470 * _e471) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e460 * 0.5f);
local_2 = (_e462 + (_e460 * _e467));
continue;
} else {
break;
}
continuing {
let _e481 = local_1;
phi_4793_ = _e481;
let _e484 = local_2;
phi_4792_ = _e484;
phi_4791_ = (_e464 + 1i);
}
}
let _e478 = local;
return _e478;
}
fn rrBand_f(m_1: ptr<function, vec2<f32>>, gale: ptr<function, f32>, drift: ptr<function, vec2<f32>>) -> vec3<f32> {
var out: vec2<f32>;
var q_2: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var phi_4851_: f32;
var phi_4850_: f32;
let _e472 = given.uOwn[3i];
let _e474 = exp2((-0.9f * _e472));
let _e475 = (1.15f * _e474);
out = vec2<f32>(-0.8f, -0.6f);
let _e477 = given.uTime;
let _e487 = (vec2<f32>(-0.1f, -0.04f) + (vec2<f32>(-0.8f, -0.6f) * ((0.1f * sin((_e477 * 0.021f))) + (0.05f * sin(((_e477 * 0.0133f) + 1f))))));
let _e488 = (vec2<f32>(-0.8f, -0.6f) * _e475);
let _e490 = (0.7478261f / _e474);
let _e494 = out[1u];
let _e497 = out[0u];
rrTip = ((_e487 - _e488) + (((vec2<f32>(-0.8f, -0.6f) * cos(_e490)) + (vec2<f32>(-(_e494), _e497) * sin(_e490))) * _e475));
let _e504 = (*m_1);
let _e506 = ((_e504 - _e487) + _e488);
q_2 = _e506;
let _e509 = out[1u];
let _e511 = out[0u];
let _e521 = given.uOwn[6i];
phi_4851_ = (_e475 - (length(_e506) + 0.0001f));
phi_4850_ = (atan2(dot(_e506, vec2<f32>(-(_e509), _e511)), (dot(_e506, vec2<f32>(-0.8f, -0.6f)) + 0.00001f)) * _e475);
if (_e521 > 0.5f) {
let _e523 = (*m_1);
let _e524 = (_e523 - vec2<f32>(-0.06f, 0.07f));
q_2 = _e524;
let _e526 = (length(_e524) + 0.02f);
let _e527 = log(_e526);
let _e530 = q_2[1u];
let _e532 = q_2[0u];
let _e534 = atan2(_e530, (_e532 + 0.00001f));
param_23 = (_e524 * 3f);
let _e541 = fbm_f((&param_23));
rrTip = vec2<f32>(-0.06f, 0.07f);
phi_4851_ = (((1f - fract(((((_e527 * 1.1f) + (_e534 * 0.31830987f)) + (_e477 * 0.006f)) + (0.06f * (_e541 - 0.5f))))) * (0.12f + (0.75f * _e526))) - 0.02f);
phi_4850_ = (_e527 * 0.5f);
}
let _e553 = phi_4851_;
let _e555 = phi_4850_;
param_24 = vec2<f32>(((_e555 * 4.2f) - (_e477 * 0.004f)), 3f);
let _e560 = noise_f((&param_24));
param_25 = vec2<f32>(((_e555 * 13f) - (_e477 * 0.011f)), 9f);
let _e565 = noise_f((&param_25));
let _e571 = (_e553 + ((0.11f * (_e560 - 0.5f)) + (0.035f * (_e565 - 0.5f))));
param_26 = vec2<f32>(((_e555 * 9f) - (_e477 * 0.008f)), ((_e571 * 8f) + (_e477 * 0.013f)));
let _e579 = noise_f((&param_26));
let _e582 = given.uOwn[5i];
let _e584 = max(-(_e582), 0f);
let _e585 = max(_e582, 0f);
let _e587 = max(_e571, 0f);
let _e607 = ((_e571 - 0.36f) - (0.1f * _e565));
let _e619 = max(_e607, 0f);
param_27 = vec2<f32>(((_e555 * 8f) + 4f), (_e571 * 9f));
let _e628 = noise_f((&param_27));
let _e637 = (*m_1);
let _e639 = (*drift);
param_28 = ((_e637 * 4f) - (_e639 * 2f));
let _e642 = noise_f((&param_28));
let _e649 = (*m_1);
param_29 = _e649;
param_30 = _e571;
param_31 = _e555;
let _e650 = rrEnds_f((&param_29), (&param_30), (&param_31));
let _e654 = given.uDrone;
let _e657 = ((max((((smoothstep(-0.004f, 0.022f, _e571) * exp((_e587 * -5f))) * ((0.2f * (1f - _e584)) + (0.72f * smoothstep((0.1f + (0.35f * _e584)), (0.65f + (0.15f * _e584)), ((_e579 * 0.75f) + (_e565 * 0.35f)))))) * (1f - (((0.6f * _e585) * smoothstep(0.1f, 0.22f, _e571)) * (1f - smoothstep(-0.05f, 0f, _e607))))), ((((1.1f * _e585) * smoothstep(-0.004f, 0.022f, _e607)) * exp((_e619 * -10f))) * (0.4f + (0.8f * _e628)))) * _e650) * (0.62f + (0.45f * _e654)));
let _e659 = given.uPad;
return vec3<f32>((_e657 + ((((((smoothstep(0.08f, 0.26f, _e571) * (1f - smoothstep(0.5f, 1.15f, _e571))) * (0.35f + (0.8f * _e642))) * (1f - (0.75f * _e584))) * _e650) * (0.42f + (0.35f * _e659))) * (1f - _e657))), _e571, _e555);
}
fn rrRain_f(col_2: ptr<function, vec3<f32>>, m_2: ptr<function, vec2<f32>>, h_2: ptr<function, vec3<f32>>, drift_1: ptr<function, vec2<f32>>, gale_1: ptr<function, f32>, sweep: ptr<function, f32>, spoke: ptr<function, f32>) -> vec3<f32> {
var b: vec3<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var wq: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: i32;
var param_41: f32;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: f32;
var d: vec3<f32>;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var way: vec2<f32>;
var param_93: i32;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var phi_4855_: vec3<f32>;
var phi_4854_: vec3<f32>;
var phi_4853_: vec3<f32>;
var phi_4856_: i32;
let _e536 = (*m_2);
param_32 = _e536;
let _e537 = (*gale_1);
param_33 = _e537;
let _e538 = (*drift_1);
param_34 = _e538;
let _e539 = rrBand_f((&param_32), (&param_33), (&param_34));
b = _e539;
let _e541 = b[1u];
let _e543 = b[2u];
let _e545 = b[0u];
let _e546 = (*m_2);
let _e548 = (*m_2);
wq = vec2<f32>(dot(_e546, vec2<f32>(0.93f, 0.37f)), dot(_e548, vec2<f32>(-0.37f, 0.93f)));
let _e552 = wq[0u];
let _e555 = wq[1u];
param_35 = vec2<f32>((_e552 * 5f), (_e555 * 60f));
let _e558 = noise_f((&param_35));
let _e560 = (*h_2)[0u];
let _e570 = (*spoke);
let _e573 = (*sweep);
let _e577 = (*m_2);
param_36 = _e577;
param_37 = _e541;
param_38 = _e543;
let _e578 = rrEnds_f((&param_36), (&param_37), (&param_38));
let _e586 = clamp(((_e545 * (1f - (((0.6f * smoothstep(0.02f, 0.2f, _e560)) * smoothstep(0.35f, 0.75f, _e558)) * (1f - smoothstep(0.5f, 0.9f, _e545))))) * ((1f + (0.25f * _e570)) + (0.2f * _e573))), 0f, 1f);
let _e589 = (*col_2);
(*col_2) = (_e589 * ((vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.17f, 0.12f, 0.07f) * ((smoothstep(-0.1f, 0.1f, _e541) * (1f - smoothstep(0.5f, 1.1f, _e541))) * _e578))) - (vec3<f32>(0.24f, 0.2f, 0.13f) * _e586)));
let _e591 = rrNight;
let _e593 = mix(vec3<f32>(0.58f, 0.61f, 0.64f), vec3<f32>(0.34f, 0.39f, 0.5f), vec3(_e591));
let _e596 = given.uKind[1i];
let _e599 = rrNight;
let _e601 = mix(mix(vec3<f32>(0.36f, 0.41f, 0.49f), (_e596 * _e596), vec3<f32>(0.15f, 0.15f, 0.15f)), vec3<f32>(0.55f, 0.64f, 0.8f), vec3(_e599));
let _e604 = given.uKind[0i];
let _e608 = rrNight;
let _e610 = mix(mix(vec3<f32>(0.14f, 0.13f, 0.29f), ((_e604 * _e604) * 0.5f), vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0.86f, 0.9f, 1f), vec3(_e608));
let _e613 = given.uOwn[7i];
phi_4855_ = _e610;
phi_4854_ = _e601;
phi_4853_ = _e593;
if (_e613 < 0f) {
let _e618 = given.uKind[4i];
let _e621 = vec3((-0.9f * _e613));
let _e624 = rrNight;
phi_4855_ = mix(_e610, (_e618 * select(0.62f, 1.2f, (_e624 > 0.5f))), _e621);
phi_4854_ = mix(_e601, _e618, _e621);
phi_4853_ = mix(_e593, ((_e618 * 0.8f) + vec3<f32>(0.12f, 0.12f, 0.12f)), _e621);
}
let _e630 = phi_4855_;
let _e632 = phi_4854_;
let _e634 = phi_4853_;
let _e640 = rrGrain;
let _e641 = (0.0105f * _e640);
let _e642 = (*m_2);
let _e644 = (*drift_1);
param_39 = ((_e642 * 3.1f) - (_e644 * 3f));
let _e647 = noise_f((&param_39));
let _e649 = rrLv[2u];
let _e660 = (*spoke);
let _e662 = (*spoke);
param_40 = 2i;
let _e665 = rrInk_f((&param_40));
let _e667 = rrNight;
param_41 = 0.5f;
let _e670 = rot_f((&param_41));
let _e671 = (*m_2);
let _e672 = (*drift_1);
let _e677 = rrPx;
param_42 = ((_e670 * (_e671 - _e672)) / vec2(_e641));
param_43 = (_e677 / _e641);
param_44 = 0.2f;
param_45 = (((((0.07f + (0.26f * _e649)) * smoothstep(0.25f, 0.75f, _e647)) * (1f - ((smoothstep(-0.22f, -0.02f, _e541) * (1f - smoothstep(0f, 0.03f, _e541))) * _e578))) * (1f - (smoothstep(0f, 0.2f, _e541) * 0.7f))) + ((0.08f * _e660) * _e662));
param_46 = 3f;
let _e679 = rrDots_f((&param_42), (&param_43), (&param_44), (&param_45), (&param_46));
let _e680 = (*col_2);
param_47 = _e680;
param_48 = mix(mix(vec3<f32>(0.36f, 0.36f, 0.36f), _e665, vec3<f32>(0.6f, 0.6f, 0.6f)), vec3<f32>(0.62f, 0.66f, 0.72f), vec3(_e667));
param_49 = _e679;
param_50 = 0.75f;
rrPut_f((&param_47), (&param_48), (&param_49), (&param_50));
let _e681 = param_47;
(*col_2) = _e681;
let _e682 = rrGrain;
let _e683 = (0.0055f * _e682);
param_51 = 0.2f;
let _e684 = rot_f((&param_51));
let _e685 = (*m_2);
let _e686 = (*drift_1);
let _e692 = rrPx;
let _e696 = (_e586 * 1.2f);
param_52 = ((_e684 * (_e685 - (_e686 * 1.6f))) / vec2(_e683));
param_53 = (_e692 / _e683);
param_54 = (0.22f + (0.1f * _e586));
param_55 = _e696;
param_56 = 21f;
let _e697 = rrDots_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
d = _e697;
let _e699 = d[1u];
let _e706 = (*col_2);
param_57 = _e706;
param_58 = mix(_e634, _e632, vec3(smoothstep(0.15f, 0.6f, (_e586 + (0.5f * (_e699 - 0.5f))))));
param_59 = _e697;
param_60 = 0.85f;
rrPut_f((&param_57), (&param_58), (&param_59), (&param_60));
let _e707 = param_57;
(*col_2) = _e707;
let _e708 = rrGrain;
let _e709 = (0.0078f * _e708);
param_61 = 0.8f;
let _e710 = rot_f((&param_61));
let _e711 = (*m_2);
let _e712 = (*drift_1);
let _e718 = rrPx;
param_62 = ((_e710 * (_e711 - (_e712 * 1.3f))) / vec2(_e709));
param_63 = (_e718 / _e709);
param_64 = (0.2f + (0.14f * _e586));
param_65 = ((_e586 * 1.15f) - 0.08f);
param_66 = 22f;
let _e724 = rrDots_f((&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
d = _e724;
let _e726 = d[1u];
let _e733 = (*col_2);
param_67 = _e733;
param_68 = mix(mix(_e634, _e632, vec3<f32>(0.7f, 0.7f, 0.7f)), _e630, vec3(smoothstep(0.3f, 0.8f, (_e586 + (0.6f * (_e726 - 0.5f))))));
param_69 = _e724;
param_70 = 0.92f;
rrPut_f((&param_67), (&param_68), (&param_69), (&param_70));
let _e734 = param_67;
(*col_2) = _e734;
let _e735 = rrGrain;
let _e736 = (0.0115f * _e735);
param_71 = 1.3f;
let _e737 = rot_f((&param_71));
let _e738 = (*m_2);
let _e739 = (*drift_1);
let _e744 = rrPx;
param_72 = ((_e737 * (_e738 - _e739)) / vec2(_e736));
param_73 = (_e744 / _e736);
param_74 = (0.17f + (0.16f * _e586));
param_75 = (_e696 - 0.45f);
param_76 = 23f;
let _e749 = rrDots_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76));
d = _e749;
let _e750 = d[1u];
let _e757 = (*col_2);
param_77 = _e757;
param_78 = mix(_e632, _e630, vec3(smoothstep(0.35f, 0.75f, (_e586 + (0.4f * (_e750 - 0.5f))))));
param_79 = _e749;
param_80 = 0.95f;
rrPut_f((&param_77), (&param_78), (&param_79), (&param_80));
let _e758 = param_77;
(*col_2) = _e758;
let _e759 = (_e541 + 0.11f);
param_81 = vec2<f32>((_e543 * 8f), 5f);
let _e762 = noise_f((&param_81));
let _e764 = (_e759 + (0.02f * _e762));
let _e766 = given.uCue;
let _e769 = (_e759 + (0.35f * (1f - _e766)));
let _e775 = given.uPad;
param_82 = vec2<f32>(((_e543 * 6f) + 2f), 1f);
let _e782 = noise_f((&param_82));
let _e792 = rrGrain;
let _e793 = (0.0058f * _e792);
param_83 = 0.4f;
let _e794 = rot_f((&param_83));
let _e795 = (*m_2);
let _e799 = rrPx;
param_84 = ((_e794 * _e795) / vec2(_e793));
param_85 = (_e799 / _e793);
param_86 = 0.3f;
param_87 = ((((exp(((-(_e764) * _e764) * 9000f)) * (0.35f + (0.4f * _e775))) * smoothstep(0.2f, 0.6f, _e782)) + (exp(((-(_e769) * _e769) * 2500f)) * _e766)) * _e578);
param_88 = 31f;
let _e801 = rrDots_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
let _e802 = (*col_2);
param_89 = _e802;
param_90 = _e632;
param_91 = _e801;
param_92 = 0.9f;
rrPut_f((&param_89), (&param_90), (&param_91), (&param_92));
let _e803 = param_89;
(*col_2) = _e803;
phi_4856_ = 0i;
loop {
let _e805 = phi_4856_;
if (_e805 < 4i) {
let _e807 = f32(_e805);
let _e809 = given.uTime;
let _e814 = (((-0.047f * _e809) + (_e807 * 1.5708f)) + (0.3f * _e807));
let _e823 = vec2<f32>(cos(_e814), sin(_e814));
way = _e823;
let _e824 = (*m_2);
let _e825 = rrTip;
let _e828 = ((_e824 - _e825) - (_e823 * (0.12f + (0.03f * sin(((_e809 * 0.03f) + (_e807 * 2f)))))));
let _e832 = way[1u];
let _e835 = way[0u];
param_93 = 3i;
let _e840 = rrInk_f((&param_93));
let _e846 = rrLv[3u];
let _e850 = (*col_2);
param_94 = _e850;
param_95 = _e840;
param_96 = vec2<f32>((dot(_e828, _e823) * 1.6f), (dot(_e828, vec2<f32>(-(_e832), _e835)) * 0.7f));
param_97 = (0.048f + (0.01f * sin((_e807 * 5f))));
param_98 = 6f;
param_99 = (0.2f + (0.8f * _e846));
param_100 = (_e807 + 50f);
rrFlock_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
let _e851 = param_94;
(*col_2) = _e851;
continue;
} else {
break;
}
continuing {
phi_4856_ = (_e805 + 1i);
}
}
let _e853 = (*col_2);
return _e853;
}
fn rrRoost_f(k_1: ptr<function, i32>) -> vec4<f32> {
var phi_4834_: vec4<f32>;
var phi_4835_: vec4<f32>;
var phi_4836_: vec4<f32>;
let _e457 = (*k_1);
if (_e457 == 0i) {
phi_4836_ = vec4<f32>(-0.6f, -0.1f, 0.62f, 67f);
} else {
let _e459 = (*k_1);
if (_e459 == 1i) {
phi_4835_ = vec4<f32>(-0.16f, 0.06f, 0.52f, 53f);
} else {
let _e461 = (*k_1);
if (_e461 == 2i) {
phi_4834_ = vec4<f32>(0.3f, 0.34f, 0.4f, 43f);
} else {
let _e463 = (*k_1);
phi_4834_ = select(vec4<f32>(-0.3f, 0.5f, 0.44f, 59f), vec4<f32>(0.5f, -0.1f, 0.36f, 47f), vec4((_e463 == 3i)));
}
let _e468 = phi_4834_;
phi_4835_ = _e468;
}
let _e470 = phi_4835_;
phi_4836_ = _e470;
}
let _e472 = phi_4836_;
return _e472;
}
fn rrRing_f(k_2: ptr<function, i32>, j: ptr<function, i32>, m_3: ptr<function, vec2<f32>>, gale_2: ptr<function, f32>) -> f32 {
var ro: vec4<f32>;
var param_101: i32;
var phi_4837_: f32;
var phi_4838_: f32;
var phi_4839_: f32;
var phi_4840_: f32;
var phi_4841_: f32;
var phi_2117_: bool;
var phi_4848_: f32;
let _e462 = (*k_2);
param_101 = _e462;
let _e463 = rrRoost_f((&param_101));
ro = _e463;
let _e464 = (*j);
let _e465 = f32(_e464);
let _e466 = (*k_2);
let _e467 = f32(_e466);
let _e470 = given.uOwn[5i];
let _e472 = max(-(_e470), 0f);
let _e473 = (*k_2);
if (_e473 == 1i) {
phi_4837_ = 1f;
} else {
phi_4837_ = (1f - _e472);
}
let _e477 = phi_4837_;
let _e478 = (*k_2);
if (_e478 == 0i) {
let _e481 = rrLv[0u];
phi_4841_ = _e481;
} else {
let _e482 = (*k_2);
if (_e482 == 1i) {
let _e485 = rrLv[1u];
phi_4840_ = _e485;
} else {
let _e486 = (*k_2);
if (_e486 == 2i) {
let _e489 = rrLv[2u];
phi_4839_ = _e489;
} else {
let _e490 = (*k_2);
if (_e490 == 3i) {
let _e493 = rrLv[3u];
phi_4838_ = _e493;
} else {
let _e494 = rrHit;
phi_4838_ = _e494;
}
let _e496 = phi_4838_;
phi_4839_ = _e496;
}
let _e498 = phi_4839_;
phi_4840_ = _e498;
}
let _e500 = phi_4840_;
phi_4841_ = _e500;
}
let _e502 = phi_4841_;
rrLoud = _e502;
let _e503 = (*k_2);
if (_e503 == 1i) {
let _e505 = rrLoud;
let _e506 = rrMost;
rrLoud = mix(_e505, _e506, _e472);
let _e511 = ro[2u];
ro[2u] = (_e511 * (1f + (0.3f * _e472)));
}
let _e513 = (*j);
let _e514 = (_e513 == 2i);
phi_2117_ = _e514;
if !(_e514) {
let _e516 = (*j);
let _e518 = (*k_2);
phi_2117_ = ((_e516 == 1i) && (_e518 == 4i));
}
let _e522 = phi_2117_;
phi_4848_ = _e477;
if _e522 {
phi_4848_ = (_e477 * max(_e470, 0f));
}
let _e526 = phi_4848_;
let _e528 = given.uTime;
let _e530 = ro[3u];
let _e536 = ((((_e528 / _e530) + (_e465 * 0.43f)) + (_e467 * 0.31f)) + 0.1f);
let _e537 = fract(_e536);
let _e545 = (*k_2);
let _e549 = rrLoud;
rrLife = (((_e526 * clamp((_e537 * 10f), 0f, 1f)) * clamp((2.6f - (2.6f * _e537)), 0f, 1f)) * ((0.15f + select(0f, 0.09f, (_e545 == 1i))) + (0.95f * _e549)));
let _e556 = floor(_e536);
rrSeed = (((_e467 * 7.3f) + (_e465 * 3.1f)) + ((_e556 - (floor((_e556 / 61f)) * 61f)) * 1.7f));
let _e564 = ro[2u];
rrR = (_e564 * (0.13f + (0.87f * _e537)));
let _e568 = (*m_3);
let _e569 = ro;
let _e572 = (*gale_2);
let _e576 = ((_e568 - _e569.xy) - (((vec2<f32>(0.93f, 0.37f) * _e572) * 0.17f) * _e537));
let _e578 = (length(_e576) + 0.0001f);
let _e580 = (_e576 / vec2(_e578));
rrDown = dot(_e580, vec2<f32>(0.93f, 0.37f));
let _e582 = rrR;
rrAt = (_e576 / vec2(_e582));
let _e585 = rrSeed;
let _e589 = ((fract((vec4<f32>(0.371f, 0.713f, 0.157f, 0.531f) * _e585)) * 2f) - vec4<f32>(1f, 1f, 1f, 1f));
let _e592 = dot(_e580, (_e589.yx * vec2<f32>(1f, -1f)));
let _e593 = rrR;
let _e606 = (*gale_2);
let _e608 = rrDown;
let _e613 = rrR;
let _e616 = rrDown;
let _e619 = (*gale_2);
rrX = ((_e578 - ((_e593 * ((1f + ((0.24f * dot(_e580, _e589.xy)) * dot(_e580, _e589.zw))) + (((0.12f * _e592) * _e592) * _e592))) * (1f + ((0.16f * _e606) * _e608)))) / ((0.01f + (0.11f * _e613)) * (1f + ((0.9f * max(_e616, 0f)) * max(_e619, 0f)))));
let _e625 = rrX;
let _e626 = rrX;
let _e628 = rrX;
let _e633 = max((1f - ((_e625 * _e626) * select(0.14f, 0.6f, (_e628 > 0f)))), 0f);
let _e634 = rrLife;
return ((_e634 * _e633) * _e633);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e457 = (*x_1);
let _e459 = (clamp(_e457, 0f, 1f) * 15f);
let _e461 = i32(floor(_e459));
let _e464 = given.uBands[_e461];
let _e469 = given.uBands[min((_e461 + 1i), 15i)];
return mix(_e464, _e469, fract(_e459));
}
fn rrGround_f(h_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_4832_: vec3<f32>;
var phi_4831_: vec3<f32>;
var phi_4833_: vec3<f32>;
let _e459 = given.uOwn[0i];
let _e460 = rrPx;
let _e461 = (*h_3);
let _e464 = (_e460 * length(_e461.yz));
let _e465 = (_e464 + 0.0001f);
let _e468 = (*h_3)[0u];
let _e469 = smoothstep((-0.0001f - _e464), _e465, _e468);
let _e470 = (*h_3)[0u];
let _e473 = (1f - _e469);
let _e476 = (*h_3);
let _e481 = given.uOwn[2i];
let _e486 = ((-(_e476.yz) * (0.2f + (0.12f * max(_e481, 0f)))) * ((_e469 * smoothstep(0f, 0.04f, _e470)) + (0.12f * _e473)));
let _e493 = ((dot(normalize(vec3<f32>(_e486.x, _e486.y, 1f)), vec3<f32>(-0.5418206f, 0.3932569f, 0.7428186f)) * 1.345895f) - 1f);
let _e497 = (_e493 / (1f + (1.2f * abs(_e493))));
let _e499 = vec3(max(_e459, 0f));
let _e502 = rrNight;
let _e504 = mix(mix(vec3<f32>(0.885f, 0.86f, 0.8f), vec3<f32>(0.9f, 0.8f, 0.66f), _e499), vec3<f32>(0.155f, 0.18f, 0.25f), vec3(_e502));
let _e505 = rrNight;
let _e507 = mix(mix(vec3<f32>(0.735f, 0.765f, 0.775f), vec3<f32>(0.8f, 0.66f, 0.55f), _e499), vec3<f32>(0.075f, 0.09f, 0.145f), vec3(_e505));
let _e510 = given.uOwn[7i];
phi_4832_ = _e504;
phi_4831_ = _e507;
if (_e510 < 0f) {
let _e512 = (*h_3)[0u];
let _e513 = max(_e512, 0f);
let _e517 = given.uKind[1i];
let _e520 = given.uKind[2i];
let _e526 = given.uKind[3i];
let _e532 = given.uKind[0i];
let _e533 = (*h_3)[0u];
let _e539 = (*h_3)[0u];
let _e545 = rrNight;
let _e548 = vec3(-(_e510));
let _e550 = rrNight;
phi_4832_ = mix(_e504, (mix(mix(_e517, _e520, vec3(smoothstep(0.02f, 0.13f, _e513))), _e526, vec3(smoothstep(0.14f, 0.3f, _e513))) * mix(1f, 0.4f, _e545)), _e548);
phi_4831_ = mix(_e507, (((_e532 * mix(1.3f, 0.72f, smoothstep(0f, 0.3f, -(_e533)))) + ((_e517 * 0.12f) * exp((min(_e539, 0f) * 30f)))) * mix(1f, 0.4f, _e550)), _e548);
}
let _e555 = phi_4832_;
let _e557 = phi_4831_;
let _e558 = vec3(_e469);
let _e560 = (*h_3)[0u];
let _e562 = max(-(_e560), 0f);
let _e564 = sqrt((_e562 * 110f));
let _e565 = (*h_3);
let _e571 = rrPx;
let _e572 = (((length(_e565.yz) * 55f) / max(_e564, 0.4f)) * _e571);
let _e579 = (1f - smoothstep(0.05f, (0.07f + (1.6f * _e572)), abs((fract(_e564) - 0.5f))));
let _e587 = (1f - smoothstep(0.15f, 0.4f, _e572));
let _e589 = smoothstep(0.6f, 1f, _e564);
let _e593 = rrNight;
let _e597 = ((mix(_e557, _e555, _e558) * (1f - (((((0.15f * _e579) * _e473) * exp((_e562 * -9f))) * _e587) * _e589))) * (1f + (_e497 * mix(0.62f, 0.9f, _e593))));
phi_4833_ = _e597;
if (_e510 > 0f) {
let _e599 = (*h_3)[0u];
let _e601 = (*h_3);
let _e605 = rrPx;
let _e606 = ((length(_e601.yz) * 26f) * _e605);
let _e607 = ((_e599 * 26f) + 0.5f);
let _e608 = floor(_e607);
let _e614 = (1f - step(0.5f, (_e608 - (floor((_e608 / 5f)) * 5f))));
let _e618 = rrNight;
let _e620 = mix(vec3<f32>(0.93f, 0.91f, 0.86f), vec3<f32>(0.05f, 0.1f, 0.2f), vec3(_e618));
let _e621 = rrNight;
let _e623 = mix(vec3<f32>(0.3f, 0.27f, 0.25f), vec3<f32>(0.6f, 0.7f, 0.84f), vec3(_e621));
let _e626 = given.uKind[0i];
let _e627 = rrNight;
let _e630 = (*h_3)[0u];
phi_4833_ = mix(_e597, mix((mix(mix(mix(_e620, _e626, vec3((0.14f + ((0.12f * (1f - _e627)) * (1f - smoothstep(-0.05f, 0.25f, _e630)))))), _e620, _e558), _e623, vec3(((((1f - smoothstep((_e606 * 0.35f), (_e606 * (1.2f + (0.7f * _e614))), abs((fract(_e607) - 0.5f)))) * (0.5f + (0.4f * _e614))) * (1f - smoothstep(0.35f, 0.8f, _e606))) * _e469))) * (1f + (0.1f * _e497))), _e623, vec3((((((0.35f * _e579) * _e473) * exp((_e562 * -5f))) * _e589) * _e587))), vec3(_e510));
}
let _e668 = phi_4833_;
let _e669 = (0.4f * _e465);
let _e671 = (*h_3)[0u];
let _e677 = rrNight;
let _e680 = rrNight;
let _e687 = (*h_3)[0u];
let _e688 = max(_e687, 0f);
let _e693 = rrNight;
return (mix(_e668, mix((_e668 * 0.56f), vec3<f32>(0.42f, 0.46f, 0.54f), vec3(_e677)), vec3(((1f - smoothstep(_e669, (1.6f * _e465), abs((_e671 + _e669)))) * (1f - (0.45f * _e680))))) + vec3((((0.045f * _e469) * exp((_e688 * -50f))) * (1f - (_e693 * 0.6f)))));
}
fn rrNoise_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
let _e462 = (*p_5);
let _e463 = floor(_e462);
let _e464 = (*p_5);
let _e465 = fract(_e464);
let _e469 = ((_e465 * _e465) * (vec2<f32>(3f, 3f) - (_e465 * 2f)));
u = _e469;
param_102 = _e463;
let _e473 = hash21_f((&param_102));
param_103 = (_e463 + vec2<f32>(1f, 0f));
let _e475 = hash21_f((&param_103));
param_104 = (_e463 + vec2<f32>(0f, 1f));
let _e477 = hash21_f((&param_104));
param_105 = (_e463 + vec2<f32>(1f, 1f));
let _e479 = hash21_f((&param_105));
let _e480 = (_e475 - _e473);
let _e482 = u[0u];
let _e485 = (_e477 - _e473);
let _e487 = u[1u];
let _e492 = (((_e473 - _e475) - _e477) + _e479);
let _e493 = u[0u];
let _e495 = u[1u];
let _e502 = (((_e465 * 6f) * (vec2<f32>(1f, 1f) - _e465)) * (vec2<f32>(_e480, _e485) + (_e469.yx * _e492)));
return vec3<f32>((((_e473 + (_e480 * _e482)) + (_e485 * _e487)) + ((_e492 * _e493) * _e495)), _e502.x, _e502.y);
}
fn rrJoin_f(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
var m_4: vec3<f32>;
let _e461 = (*a_1)[0u];
let _e463 = (*b_1)[0u];
let _e466 = (*k_3);
let _e469 = clamp((0.5f + ((0.5f * (_e461 - _e463)) / _e466)), 0f, 1f);
let _e470 = (*b_1);
let _e471 = (*a_1);
m_4 = mix(_e470, _e471, vec3(_e469));
let _e474 = (*k_3);
let _e479 = m_4[0u];
m_4[0u] = (_e479 + ((_e474 * _e469) * (1f - _e469)));
let _e481 = m_4;
return _e481;
}
fn rrIsland_f(m_5: ptr<function, vec2<f32>>, c_6: ptr<function, vec2<f32>>, s_1: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>, r_1: ptr<function, f32>) -> vec3<f32> {
var param_106: f32;
let _e462 = (*turn_1);
param_106 = _e462;
let _e463 = rot_f((&param_106));
let _e464 = (*m_5);
let _e465 = (*c_6);
let _e468 = (*s_1);
let _e469 = ((_e463 * (_e464 - _e465)) * _e468);
let _e471 = (length(_e469) + 0.0001f);
let _e472 = (*r_1);
let _e476 = (*s_1);
let _e479 = (-(((_e469 / vec2(_e471)) * _e476)) * _e463);
return vec3<f32>((_e472 - _e471), _e479.x, _e479.y);
}
fn rrLand_f(m_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var h_4: vec3<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: f32;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var w: vec3<f32>;
var param_147: vec2<f32>;
var n: vec3<f32>;
var param_148: vec2<f32>;
var n2_: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: f32;
var n_1: vec3<f32>;
var param_153: vec2<f32>;
var bank: vec3<f32>;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: vec2<f32>;
var phi_4795_: f32;
var phi_4799_: f32;
var phi_4809_: f32;
var phi_4810_: f32;
var phi_4808_: f32;
var phi_4802_: mat2x2<f32>;
var phi_4801_: i32;
var phi_4813_: f32;
var local_3: f32;
var local_4: f32;
var local_5: mat2x2<f32>;
let _e515 = (*m_6)[0u];
let _e517 = ((_e515 * 2.9f) + 0.6f);
let _e518 = (*m_6)[0u];
let _e520 = ((_e518 * 6.7f) + 2f);
let _e522 = (*m_6)[1u];
let _e524 = (*m_6)[0u];
h_4 = vec3<f32>((((((0.86f * _e522) - (0.5f * _e524)) + 0.05f) + (0.1f * sin(_e517))) + (0.03f * sin(_e520))), ((-0.5f + (0.29f * cos(_e517))) + (0.2f * cos(_e520))), 0.86f);
let _e543 = given.uOwn[2i];
let _e546 = h_4[0u];
h_4[0u] = (_e546 + (0.5f * _e543));
let _e548 = h_4;
let _e550 = (_e548.yz * 0.75f);
h_4[1u] = _e550.x;
h_4[2u] = _e550.y;
let _e555 = h_4[0u];
h_4[0u] = (_e555 * 0.75f);
let _e557 = (*m_6);
param_107 = _e557;
param_108 = vec2<f32>(0.5f, -0.1f);
param_109 = vec2<f32>(1f, 1.7f);
param_110 = 0.45f;
param_111 = 0.21f;
let _e558 = rrIsland_f((&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
let _e559 = h_4;
param_112 = _e559;
param_113 = _e558;
param_114 = 0.03f;
let _e560 = rrJoin_f((&param_112), (&param_113), (&param_114));
h_4 = _e560;
let _e561 = (*m_6);
param_115 = _e561;
param_116 = vec2<f32>(0.16f, -0.36f);
param_117 = vec2<f32>(1.4f, 1f);
param_118 = -0.5f;
param_119 = 0.115f;
let _e562 = rrIsland_f((&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
let _e563 = h_4;
param_120 = _e563;
param_121 = _e562;
param_122 = 0.03f;
let _e564 = rrJoin_f((&param_120), (&param_121), (&param_122));
h_4 = _e564;
let _e567 = (max(-(_e543), 0f) * 0.35f);
if ((_e567 - 0.21f) > -0.21f) {
let _e571 = (*m_6);
param_123 = _e571;
param_124 = vec2<f32>(-0.42f, 0.16f);
param_125 = vec2<f32>(1f, 1.5f);
param_126 = 0.9f;
param_127 = (_e567 + -0.16999999f);
let _e572 = rrIsland_f((&param_123), (&param_124), (&param_125), (&param_126), (&param_127));
let _e573 = h_4;
param_128 = _e573;
param_129 = _e572;
param_130 = 0.04f;
let _e574 = rrJoin_f((&param_128), (&param_129), (&param_130));
h_4 = _e574;
let _e575 = (_e567 + -0.14999999f);
let _e576 = (*m_6);
param_131 = _e576;
param_132 = vec2<f32>(0.02f, 0.5f);
param_133 = vec2<f32>(1.2f, 1f);
param_134 = 0.2f;
param_135 = _e575;
let _e577 = rrIsland_f((&param_131), (&param_132), (&param_133), (&param_134), (&param_135));
let _e578 = h_4;
param_136 = _e578;
param_137 = _e577;
param_138 = 0.04f;
let _e579 = rrJoin_f((&param_136), (&param_137), (&param_138));
h_4 = _e579;
let _e580 = (*m_6);
param_139 = _e580;
param_140 = vec2<f32>(0.72f, 0.62f);
param_141 = vec2<f32>(1f, 1.8f);
param_142 = -0.5f;
param_143 = _e575;
let _e581 = rrIsland_f((&param_139), (&param_140), (&param_141), (&param_142), (&param_143));
let _e582 = h_4;
param_144 = _e582;
param_145 = _e581;
param_146 = 0.04f;
let _e583 = rrJoin_f((&param_144), (&param_145), (&param_146));
h_4 = _e583;
}
let _e584 = max(_e543, 0f);
let _e586 = (0.17f + (0.17f * _e584));
let _e588 = (0.26f + (0.2f * _e584));
let _e589 = h_4[0u];
if (_e589 > 0f) {
let _e591 = h_4[0u];
let _e594 = exp((-(_e591) / _e588));
let _e597 = h_4;
let _e599 = (_e597.yz * _e594);
h_4 = vec3<f32>((_e588 * (1f - _e594)), _e599.x, _e599.y);
}
let _e605 = given.uOwn[6i];
phi_4795_ = _e586;
if (_e605 > 0f) {
let _e607 = (*m_6);
let _e608 = (_e607 - vec2<f32>(-0.06f, 0.07f));
let _e609 = length(_e608);
let _e611 = (_e609 + -0.4999f);
let _e614 = sqrt(((_e611 * _e611) + 0.003f));
let _e615 = h_4;
let _e622 = ((_e608 * ((-0.95f * _e611) / _e614)) / vec2((_e609 + 0.0001f)));
h_4 = mix(_e615, vec3<f32>((0.135f - (0.95f * _e614)), _e622.x, _e622.y), vec3(_e605));
phi_4795_ = (_e586 * (1f - (0.1f * _e605)));
}
let _e632 = phi_4795_;
phi_4799_ = _e632;
if (_e605 < 0f) {
let _e634 = (*m_6);
param_147 = ((_e634 * 1.3f) + vec2<f32>(7f, 2f));
let _e637 = rrNoise_f((&param_147));
w = _e637;
let _e638 = (*m_6);
let _e641 = w[0u];
let _e644 = ((_e638 * vec2<f32>(2.6f, 1.7f)) + vec2((1.4f * _e641)));
param_148 = _e644;
let _e645 = rrNoise_f((&param_148));
n = _e645;
let _e649 = n[1u];
let _e651 = n[2u];
let _e654 = _e637.yz;
let _e658 = n[0u];
let _e659 = (_e658 - 0.48f);
let _e662 = sqrt(((_e659 * _e659) + 0.0006f));
param_149 = ((_e644 * 2.1f) + vec2<f32>(5f, 5f));
let _e665 = rrNoise_f((&param_149));
n2_ = _e665;
let _e667 = n2_[0u];
let _e668 = (_e667 - 0.5f);
let _e671 = sqrt(((_e668 * _e668) + 0.0006f));
let _e676 = (((_e645.yz * vec2<f32>(2.6f, 1.7f)) + (_e654 * ((_e649 + _e651) * 1.82f))) * ((0.6f * _e659) / _e662));
let _e687 = n2_[1u];
let _e689 = n2_[2u];
let _e695 = ((((_e665.yz * vec2<f32>(2.6f, 1.7f)) + (_e654 * ((_e687 + _e689) * 1.82f))) * ((0.5f * _e668) / _e671)) * 2.1f);
let _e699 = h_4;
param_150 = -(vec3<f32>(((_e662 * 0.6f) - 0.032f), _e676.x, _e676.y));
param_151 = -(vec3<f32>(((_e671 * 0.5f) - 0.018f), _e695.x, _e695.y));
param_152 = 0.02f;
let _e702 = rrJoin_f((&param_150), (&param_151), (&param_152));
h_4 = mix(_e699, -(_e702), vec3(-(_e605)));
phi_4799_ = (_e632 * (1f + (0.86f * _e605)));
}
let _e711 = phi_4799_;
let _e712 = (*m_6);
param_153 = ((_e712 * 2.3f) + vec2<f32>(162.3f, 290.3f));
let _e715 = rrNoise_f((&param_153));
n_1 = _e715;
let _e717 = n_1[0u];
let _e720 = (_e715.yz * 2.3f);
let _e725 = h_4;
h_4 = (_e725 + (vec3<f32>((_e717 - 0.5f), _e720.x, _e720.y) * _e711));
let _e727 = (*m_6)[1u];
let _e731 = ((4.6f * _e727) + 0.4f);
let _e736 = ((13f * _e727) + 1f);
let _e745 = ((0.16f + (0.46f * cos(_e731))) + (0.364f * cos(_e736)));
let _e749 = (0.85f / sqrt((1f + (_e745 * _e745))));
let _e750 = (*m_6)[0u];
let _e751 = (_e750 - (((-0.13f + (0.16f * _e727)) + (0.1f * sin(_e731))) + (0.028f * sin(_e736))));
let _e753 = select(1f, -1f, (_e751 < 0f));
let _e754 = (_e727 + 0.17f);
let _e775 = max(_e727, 0f);
bank = (vec3<f32>((((abs(_e751) * _e749) - (((0.0035f + (0.07f * exp((-5.5f * (_e754 + sqrt(((_e754 * _e754) + 0.003f))))))) + (((0.012f * sin(((27f * _e727) + 1f))) + (0.006f * sin((61f * _e727)))) * (1f - smoothstep(-0.1f, 0.05f, _e727)))) + (0.01f * exp((_e775 * -3f))))) + (0.2f * max((_e727 - 0.9f), 0f))), (_e753 * _e749), ((-(_e753) * _e745) * _e749)) * 2.4f);
if (_e605 != 0f) {
let _e798 = bank[0u];
bank[0u] = (_e798 + (2f * abs(_e605)));
}
let _e801 = bank[0u];
let _e803 = h_4;
let _e805 = bank;
param_154 = -(_e803);
param_155 = -(_e805);
param_156 = 0.05f;
let _e807 = rrJoin_f((&param_154), (&param_155), (&param_156));
h_4 = -(_e807);
let _e811 = given.uOwn[7i];
phi_4809_ = _e711;
if (_e811 > 0f) {
phi_4809_ = (_e711 * (1f - (0.55f * _e811)));
}
let _e817 = phi_4809_;
phi_4810_ = 2.3f;
phi_4808_ = _e817;
phi_4802_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_4801_ = 1i;
loop {
let _e819 = phi_4810_;
let _e821 = phi_4808_;
let _e823 = phi_4802_;
let _e825 = phi_4801_;
if (_e825 < 4i) {
let _e827 = (mat2x2<f32>(vec2<f32>(0.8f, -0.6f), vec2<f32>(0.6f, 0.8f)) * _e823);
let _e828 = (_e821 * 0.5f);
let _e829 = (_e819 * 2.13f);
let _e830 = (*m_6);
param_157 = ((((_e827 * _e830) * _e829) + vec2<f32>(11.3f, 11.3f)) + vec2((f32(_e825) * 4.7f)));
let _e838 = rrNoise_f((&param_157));
n_1 = _e838;
let _e839 = n_1[0u];
let _e841 = ((2f * _e839) - 1f);
let _e844 = sqrt(((_e841 * _e841) + 0.03f));
let _e851 = (((_e838.yz * ((2f * _e841) / _e844)) * _e827) * _e829);
local_3 = _e829;
local_4 = _e828;
local_5 = _e827;
if (_e825 < 2i) {
phi_4813_ = 1f;
} else {
let _e858 = h_4[0u];
phi_4813_ = (0.3f + (0.7f * smoothstep(-0.07f, 0f, _e858)));
}
let _e863 = phi_4813_;
let _e865 = h_4;
h_4 = (_e865 + (((vec3<f32>((_e844 - 0.45f), _e851.x, _e851.y) * _e828) * smoothstep(0f, 0.28f, _e801)) * _e863));
continue;
} else {
break;
}
continuing {
let _e874 = local_3;
phi_4810_ = _e874;
let _e877 = local_4;
phi_4808_ = _e877;
let _e880 = local_5;
phi_4802_ = _e880;
phi_4801_ = (_e825 + 1i);
}
}
let _e868 = h_4;
return _e868;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd: vec3<f32>;
var m_7: vec2<f32>;
var param_158: f32;
var h_5: vec3<f32>;
var param_159: vec2<f32>;
var param_160: vec3<f32>;
var sq: vec2<f32>;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: i32;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: i32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: vec3<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var best: vec2<f32>;
var which: vec2<f32>;
var param_187: i32;
var param_188: i32;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: i32;
var param_192: i32;
var param_193: i32;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: i32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: i32;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: vec3<f32>;
var param_216: vec3<f32>;
var param_217: f32;
var param_218: vec3<f32>;
var param_219: vec2<f32>;
var param_220: vec3<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: i32;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: vec3<f32>;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: f32;
var phi_4867_: vec3<f32>;
var phi_4864_: f32;
var phi_4862_: i32;
var phi_4860_: vec2<f32>;
var phi_4857_: i32;
var phi_4878_: i32;
var phi_4879_: i32;
var phi_4907_: f32;
var phi_4902_: i32;
var phi_4893_: vec2<f32>;
var phi_4906_: f32;
var phi_4897_: i32;
var phi_4888_: vec2<f32>;
var phi_4865_: vec3<f32>;
var phi_4858_: i32;
var phi_4871_: f32;
var phi_4873_: f32;
var phi_4917_: vec3<f32>;
var local_6: vec2<f32>;
var local_7: i32;
var local_8: i32;
var local_9: vec2<f32>;
var local_10: f32;
var local_11: f32;
var local_12: vec3<f32>;
var phi_4869_: vec3<f32>;
var phi_4868_: vec3<f32>;
var phi_4870_: vec3<f32>;
var local_13: f32;
var local_14: i32;
var local_15: vec2<f32>;
var local_16: vec3<f32>;
let _e550 = given.uOwn[0i];
rrNight = smoothstep(0.1f, 0.7f, -(_e550));
let _e555 = given.uOwn[4i];
let _e562 = given.uRes[1u];
rrGrain = (exp2((select(0.55f, 0.9f, (_e555 > 0f)) * _e555)) * clamp(sqrt((540f / _e562)), 0.8f, 1.7f));
let _e569 = given.uOwn[1i];
let _e571 = max(-(_e569), 0f);
let _e572 = max(_e569, 0f);
let _e576 = ((0.8f + (0.62f * _e571)) - (0.4f * _e572));
let _e580 = ((1.32f - (0.22f * _e571)) - (0.1f * _e572));
let _e581 = cos(_e576);
let _e582 = sin(_e576);
let _e584 = (*p_6)[0u];
let _e586 = (*p_6)[1u];
let _e590 = (*p_6)[1u];
rd = vec3<f32>(_e584, ((_e586 * _e581) - (1.3f * _e582)), ((_e590 * _e582) + (1.3f * _e581)));
let _e596 = rd[1u];
let _e597 = rd[1u];
rd[1u] = min(_e597, -0.04f);
let _e600 = rd[1u];
let _e602 = ((_e580 * _e582) / -(_e600));
let _e604 = rd[0u];
let _e607 = rd[2u];
m_7 = vec2<f32>((_e604 * _e602), ((_e607 * _e602) - (_e580 * _e581)));
param_158 = 0.3f;
let _e612 = rot_f((&param_158));
let _e613 = m_7;
let _e615 = ((_e612 * _e613) + vec2<f32>(0.04f, 0.05f));
m_7 = _e615;
let _e616 = rd[1u];
let _e618 = rd;
rrPx = (((_e602 / _e562) / sqrt(max((-(_e616) / length(_e618)), 0.05f))) * 1.1f);
param_159 = _e615;
let _e626 = rrLand_f((&param_159));
h_5 = _e626;
param_160 = _e626;
let _e627 = rrGround_f((&param_160));
let _e629 = h_5[0u];
let _e632 = given.uEnergy;
let _e637 = given.uOwn[3i];
let _e639 = (1f + (0.9f * _e637));
let _e641 = given.uTravel;
let _e644 = given.uTime;
let _e647 = (vec2<f32>(0.93f, 0.37f) * ((_e641 * 0.01f) + (_e644 * 0.0015f)));
let _e649 = given.uLevel;
let _e652 = ((0.7f + (0.65f * _e632)) * (0.85f + (0.3f * _e649)));
let _e654 = given.uDrone;
let _e656 = given.uPad;
let _e658 = given.uTexture;
let _e660 = given.uPhrase;
let _e662 = given.uMic;
rrLv = clamp((vec4<f32>(_e654, _e656, _e658, (_e660 + (0.5f * _e662))) * _e652), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e669 = given.uHits;
rrHit = clamp(((0.5f * _e669) * _e652), 0f, 1f);
let _e674 = rrLv[0u];
let _e676 = rrLv[1u];
let _e679 = rrLv[2u];
let _e681 = rrLv[3u];
let _e684 = rrHit;
rrMost = max(max(max(_e674, _e676), max(_e679, _e681)), _e684);
let _e686 = m_7;
let _e687 = (_e686 - vec2<f32>(-0.12f, 0.02f));
sq = _e687;
let _e689 = sq[1u];
let _e691 = sq[0u];
let _e693 = atan2(_e689, (_e691 + 0.00001f));
let _e697 = given.uLoop;
let _e699 = fract(((_e693 * -0.15915494f) - _e697));
let _e704 = (exp((_e699 * -7f)) * smoothstep(0f, 0.012f, _e699));
param_161 = abs(((fract((_e693 * 0.15915494f)) * 2f) - 1f));
let _e709 = band_f((&param_161));
let _e718 = ((_e709 * smoothstep(0.05f, 0.25f, length(_e687))) * (0.3f + (0.9f * smoothstep(-0.2f, 1f, cos((_e693 * 16f))))));
let _e721 = (_e627 * (1f + (0.05f * _e704)));
let _e723 = given.uVar;
if (_e723 < 0.5f) {
let _e725 = m_7;
param_162 = ((_e725 * 3.1f) - (_e647 * 3f));
let _e729 = noise_f((&param_162));
let _e730 = m_7;
param_163 = (((_e730 * 9f) - (_e647 * 9f)) + vec2<f32>(4f, 4f));
let _e735 = noise_f((&param_163));
let _e736 = rrLv[0u];
let _e737 = h_5[0u];
let _e739 = abs((_e737 - 0.03f));
let _e746 = ((_e736 * exp((_e739 * -8f))) * (0.3f + (0.7f * _e729)));
let _e747 = rrLv[2u];
let _e758 = (0.3f * _e746);
let _e760 = rrNight;
let _e765 = rrGrain;
let _e766 = (0.0095f * _e765);
let _e767 = m_7;
param_164 = 0.5f;
let _e771 = rot_f((&param_164));
let _e773 = rrPx;
param_165 = (_e771 * ((_e767 - _e647) / vec2(_e766)));
param_166 = (_e773 / _e766);
param_167 = (0.2f + (0.05f * _e718));
param_168 = (((((0.07f + (0.22f * _e747)) * smoothstep(0.2f, 0.75f, ((_e729 * 0.6f) + (_e735 * 0.4f)))) + ((0.2f * _e718) * _e718)) + _e758) * (1f + _e704));
param_169 = 3f;
let _e779 = rrDots_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169));
param_170 = 0i;
let _e780 = rrInk_f((&param_170));
let _e783 = rrNight;
param_171 = mix(_e721, mix(vec3<f32>(0.93f, 0.92f, 0.9f), vec3<f32>(0.25f, 0.28f, 0.36f), vec3(_e760)), vec3(_e758));
param_172 = mix(mix(vec3<f32>(0.38f, 0.38f, 0.38f), _e780, vec3(_e746)), vec3<f32>(0.62f, 0.66f, 0.72f), vec3(_e783));
param_173 = _e779;
param_174 = 0.75f;
rrPut_f((&param_171), (&param_172), (&param_173), (&param_174));
let _e786 = param_171;
let _e787 = m_7;
param_175 = vec2<f32>(((dot(_e787, vec2<f32>(0.86f, 0.5f)) * 6f) - (_e641 * 0.06f)), 2f);
let _e793 = noise_f((&param_175));
let _e794 = h_5[0u];
let _e797 = h_5[0u];
let _e803 = m_7[1u];
let _e806 = m_7[0u];
let _e814 = rrLv[3u];
let _e818 = (((exp((((-0.055f - _e794) * (_e797 + 0.055f)) * 680f)) * (1f - smoothstep(0.14f, 0.24f, abs((((0.86f * _e803) - (0.5f * _e806)) + 0.05f))))) * (0.03f + _e814)) * smoothstep(0.25f, 0.8f, _e793));
let _e819 = rrGrain;
let _e820 = (0.0105f * _e819);
phi_4867_ = _e786;
if (_e818 > 0.0005f) {
param_176 = 3i;
let _e822 = rrInk_f((&param_176));
param_177 = 0.9f;
let _e823 = rot_f((&param_177));
let _e824 = m_7;
let _e833 = rrPx;
param_178 = ((_e823 * (_e824 - (vec2<f32>(0.86f, 0.5f) * ((_e641 * 0.02f) + (_e644 * 0.002f))))) / vec2(_e820));
param_179 = (_e833 / _e820);
param_180 = 0.25f;
param_181 = _e818;
param_182 = 15f;
let _e835 = rrDots_f((&param_178), (&param_179), (&param_180), (&param_181), (&param_182));
param_183 = _e786;
param_184 = _e822;
param_185 = _e835;
param_186 = 0.9f;
rrPut_f((&param_183), (&param_184), (&param_185), (&param_186));
let _e836 = param_183;
phi_4867_ = _e836;
}
let _e838 = phi_4867_;
best = vec2<f32>(0f, 0f);
which = vec2<f32>(0f, 0f);
let _e841 = given.uOwn[5i];
let _e843 = select(2i, 3i, (_e841 > 0f));
phi_4864_ = 9f;
phi_4862_ = 0i;
phi_4860_ = vec2<f32>(1f, 1f);
phi_4857_ = 0i;
loop {
let _e845 = phi_4864_;
let _e847 = phi_4862_;
let _e849 = phi_4860_;
let _e851 = phi_4857_;
local_6 = _e849;
local_7 = _e847;
local_8 = _e847;
local_9 = _e849;
local_10 = _e845;
local_11 = _e845;
if (_e851 < 5i) {
if (_e851 == 4i) {
phi_4878_ = (_e843 - 1i);
} else {
phi_4878_ = _e843;
}
let _e856 = phi_4878_;
phi_4879_ = 0i;
loop {
let _e858 = phi_4879_;
if (_e858 < _e856) {
param_187 = _e851;
param_188 = _e858;
let _e860 = m_7;
param_189 = _e860;
param_190 = _e639;
let _e861 = rrRing_f((&param_187), (&param_188), (&param_189), (&param_190));
let _e864 = f32(((_e851 * 3i) + _e858));
let _e866 = best[0u];
if (_e861 > _e866) {
let _e868 = best[0u];
best = vec2<f32>(_e861, _e868);
let _e871 = which[0u];
which = vec2<f32>(_e864, _e871);
} else {
let _e874 = best[1u];
if (_e861 > _e874) {
best[1u] = _e861;
which[1u] = _e864;
}
}
continue;
} else {
break;
}
continuing {
phi_4879_ = (_e858 + 1i);
}
}
let _e879 = given.uCue;
phi_4906_ = _e845;
phi_4897_ = _e847;
phi_4888_ = _e849;
if (_e879 > 0.004f) {
let _e881 = m_7;
param_191 = _e851;
let _e882 = rrRoost_f((&param_191));
let _e885 = (1f - _e879);
let _e887 = ((_e881 - _e882.xy) - (vec2<f32>(0.093f, 0.037f) * _e885));
let _e893 = abs(((length((_e887 * vec2<f32>(0.9f, 1.1f))) - 0.05f) - (0.36f * _e885)));
phi_4907_ = _e845;
phi_4902_ = _e847;
phi_4893_ = _e849;
if (_e893 < _e845) {
phi_4907_ = _e893;
phi_4902_ = _e851;
phi_4893_ = _e887;
}
let _e896 = phi_4907_;
let _e898 = phi_4902_;
let _e900 = phi_4893_;
phi_4906_ = _e896;
phi_4897_ = _e898;
phi_4888_ = _e900;
}
let _e902 = phi_4906_;
let _e904 = phi_4897_;
let _e906 = phi_4888_;
local_13 = _e902;
local_14 = _e904;
local_15 = _e906;
continue;
} else {
break;
}
continuing {
let _e1124 = local_13;
phi_4864_ = _e1124;
let _e1127 = local_14;
phi_4862_ = _e1127;
let _e1130 = local_15;
phi_4860_ = _e1130;
phi_4857_ = (_e851 + 1i);
}
}
phi_4865_ = _e838;
phi_4858_ = 1i;
loop {
let _e909 = phi_4865_;
let _e911 = phi_4858_;
local_12 = _e909;
local_16 = _e909;
if (_e911 >= 0i) {
let _e913 = (_e911 == 0i);
if _e913 {
let _e915 = best[0u];
phi_4871_ = _e915;
} else {
let _e917 = best[1u];
phi_4871_ = _e917;
}
let _e919 = phi_4871_;
if (_e919 <= 0.002f) {
phi_4917_ = _e909;
continue;
}
if _e913 {
let _e922 = which[0u];
phi_4873_ = _e922;
} else {
let _e924 = which[1u];
phi_4873_ = _e924;
}
let _e926 = phi_4873_;
let _e928 = i32((_e926 + 0.5f));
let _e929 = (_e928 / 3i);
param_192 = _e929;
param_193 = (_e928 - (_e929 * 3i));
let _e932 = m_7;
param_194 = _e932;
param_195 = _e639;
let _e933 = rrRing_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e934 = rrAt;
let _e936 = rrSeed;
param_196 = ((_e934 * 4.4f) + vec2(_e936));
let _e939 = noise_f((&param_196));
let _e940 = rrDown;
let _e944 = smoothstep(-1.1f, 0.1f, (_e940 + ((_e939 - 0.5f) * 1.7f)));
let _e945 = rrGrain;
let _e946 = (38f / _e945);
let _e947 = rrLoud;
let _e950 = rrGrain;
let _e953 = rrR;
let _e956 = rrLife;
let _e959 = rrX;
let _e962 = rrX;
param_197 = _e929;
let _e970 = rrInk_f((&param_197));
let _e971 = rrAt;
let _e973 = rrSeed;
let _e977 = rrPx;
let _e979 = rrR;
param_198 = ((_e971 * _e946) + vec2((_e973 * 13f)));
param_199 = ((_e977 * _e946) / _e979);
param_200 = min(((((0.0033f + (0.0025f * _e947)) * _e950) * _e946) / _e953), 0.29f);
param_201 = ((_e919 * _e944) * (0.4f + (1.3f * _e939)));
param_202 = f32(_e929);
let _e986 = rrDots_f((&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
param_203 = (_e909 * (1f - (((0.18f * _e956) * _e944) * exp((((-0.8f - _e959) * (_e962 + 0.8f)) * 0.7f)))));
param_204 = _e970;
param_205 = _e986;
param_206 = 0.92f;
rrPut_f((&param_203), (&param_204), (&param_205), (&param_206));
let _e987 = param_203;
phi_4917_ = _e987;
continue;
} else {
break;
}
continuing {
let _e989 = phi_4917_;
phi_4865_ = _e989;
phi_4858_ = (_e911 - 1i);
}
}
let _e992 = given.uCue;
let _e1154 = local_16;
phi_4869_ = _e1154;
if (_e992 > 0.004f) {
let _e994 = rrGrain;
let _e997 = ((0.0135f * _e994) * (1.2f - _e992));
let _e999 = local_6;
let _e1002 = local_7;
param_207 = ((_e999 * 9f) + vec2((f32(_e1002) * 5f)));
let _e1007 = noise_f((&param_207));
let _e1009 = local_8;
param_208 = _e1009;
let _e1010 = rrInk_f((&param_208));
let _e1013 = local_9;
let _e1015 = rrPx;
let _e1018 = local_10;
let _e1021 = local_11;
param_209 = (_e1013 / vec2(_e997));
param_210 = (_e1015 / _e997);
param_211 = 0.32f;
param_212 = ((_e992 * exp(((-(_e1018) * _e1021) * 1100f))) * smoothstep(0.3f, 0.62f, _e1007));
param_213 = 41f;
let _e1028 = rrDots_f((&param_209), (&param_210), (&param_211), (&param_212), (&param_213));
let _e1030 = local_12;
param_214 = _e1030;
param_215 = _e1010;
param_216 = _e1028;
param_217 = 0.95f;
rrPut_f((&param_214), (&param_215), (&param_216), (&param_217));
let _e1031 = param_214;
phi_4869_ = _e1031;
}
let _e1033 = phi_4869_;
phi_4868_ = _e1033;
} else {
param_218 = _e721;
let _e1034 = m_7;
param_219 = _e1034;
param_220 = _e626;
param_221 = _e647;
param_222 = _e639;
param_223 = _e704;
param_224 = _e718;
let _e1035 = rrRain_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
phi_4868_ = _e1035;
}
let _e1037 = phi_4868_;
let _e1045 = vec2<f32>((0.06f * sin((_e644 * 0.031f))), (-0.37f + (0.04f * sin((_e644 * 0.043f)))));
let _e1047 = m_7;
let _e1048 = (_e1047 - _e1045);
param_225 = 4i;
let _e1055 = rrInk_f((&param_225));
let _e1056 = m_7;
param_226 = (_e1037 * (1f - ((0.15f * _e669) * exp((-16f * dot(_e1048, _e1048))))));
param_227 = _e1055;
param_228 = (_e1056 - _e1045);
param_229 = (0.11f + (0.12f * (1f - _e669)));
param_230 = 12f;
param_231 = sqrt(_e669);
param_232 = 5f;
rrFlock_f((&param_226), (&param_227), (&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
let _e1062 = param_226;
let _e1064 = given.uKeys;
phi_4870_ = _e1062;
if (_e1064 > 0.004f) {
param_233 = 0.3f;
let _e1066 = rot_f((&param_233));
let _e1067 = m_7;
let _e1071 = rrPx;
param_234 = ((_e1066 * (_e1067 - _e647)) * vec2<f32>(20f, 20f));
param_235 = (_e1071 * 20f);
param_236 = 0.1f;
param_237 = (0.16f * _e1064);
param_238 = 77f;
let _e1074 = rrDots_f((&param_234), (&param_235), (&param_236), (&param_237), (&param_238));
let _e1075 = rrNight;
param_239 = _e1062;
param_240 = mix(vec3<f32>(0.78f, 0.22f, 0.12f), vec3<f32>(1f, 0.72f, 0.5f), vec3(_e1075));
param_241 = _e1074;
param_242 = 1f;
rrPut_f((&param_239), (&param_240), (&param_241), (&param_242));
let _e1078 = param_239;
phi_4870_ = _e1078;
}
let _e1080 = phi_4870_;
let _e1081 = (*p_6)[0u];
let _e1082 = (*p_6)[1u];
let _e1088 = rrNight;
let _e1095 = given.uTone;
let _e1101 = given.uSpace;
let _e1105 = rd;
let _e1112 = (*p_6)[0u];
let _e1116 = rrNight;
return mix((_e1080 * (mix(mix(vec3<f32>(0.965f, 0.99f, 1.02f), vec3<f32>(1.035f, 0.985f, 0.945f), vec3(smoothstep(-0.7f, 1.1f, (_e1081 + (0.8f * _e1082))))), vec3<f32>(1f, 1f, 1f), vec3(max(_e1088, (0.6f * (1f - smoothstep(-0.01f, 0.02f, _e629)))))) * (0.93f + (0.14f * _e1095)))), mix(mix(vec3<f32>(0.9f, 0.875f, 0.845f), vec3<f32>(0.95f, 0.83f, 0.76f), vec3(smoothstep(-0.2f, 0.9f, _e1112))), vec3<f32>(0.14f, 0.16f, 0.24f), vec3(_e1116)), vec3(max(smoothstep((1.2f + (0.3f * _e1101)), (2.6f + _e1101), ((_e602 * length(_e1105)) * 0.7692308f)), smoothstep(-0.2f, -0.05f, _e596))));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_243: f32;
var phi_4922_: f32;
let _e460 = given.uStand[0u];
param_243 = _e460;
let _e461 = rot_f((&param_243));
let _e462 = (*p_7);
(*p_7) = (_e461 * _e462);
let _e466 = given.uBend[0u];
if (_e466 > 1.5f) {
let _e468 = (6.2831855f / _e466);
let _e469 = (*p_7);
let _e470 = length(_e469);
if (_e470 > 0.00001f) {
let _e473 = (*p_7)[1u];
let _e475 = (*p_7)[0u];
phi_4922_ = atan2(_e473, _e475);
} else {
phi_4922_ = 0f;
}
let _e478 = phi_4922_;
let _e485 = abs(((_e478 - (floor((_e478 / _e468)) * _e468)) - (3.1415927f / _e466)));
(*p_7) = (vec2<f32>(cos(_e485), sin(_e485)) * _e470);
}
let _e492 = given.uBend[1u];
let _e494 = (*p_7);
let _e495 = (*p_7);
let _e500 = (*p_7);
(*p_7) = (_e500 * max(0.2f, (1f + ((0.55f * _e492) * dot(_e494, _e495)))));
let _e504 = given.uBend[2u];
let _e507 = (*p_7)[1u];
let _e510 = given.uTime;
let _e514 = (*p_7)[1u];
let _e522 = (*p_7)[0u];
let _e527 = (*p_7)[0u];
let _e536 = (*p_7);
(*p_7) = (_e536 + (vec2<f32>((sin(((_e507 * 9f) + (_e510 * 0.53f))) + (0.6f * sin(((_e514 * 21f) - (_e510 * 0.71f))))), (sin(((_e522 * 8f) - (_e510 * 0.47f))) + (0.6f * sin(((_e527 * 19f) + (_e510 * 0.67f)))))) * (0.02f * _e504)));
let _e538 = (*p_7);
let _e541 = given.uStand[3u];
let _e545 = given.uStand;
return ((_e538 / vec2(_e541)) + _e545.yz);
}
fn main_1() {
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec3<f32>;
var param_247: vec2<f32>;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec2<f32>;
var phi_4789_: vec2<f32>;
var phi_4790_: vec3<f32>;
let _e465 = gl_FragCoord_1[0u];
let _e468 = given.uRes[1u];
let _e470 = gl_FragCoord_1[1u];
let _e472 = gl_FragCoord_1;
let _e477 = vec4<f32>(_e465, (_e468 - _e470), _e472.z, _e472.w).xy;
let _e479 = given.uRes;
let _e483 = ((_e477 - (_e479 * 0.5f)) / vec2(_e468));
let _e485 = given.uSize;
let _e488 = (_e483 / vec2((0.5f + _e485)));
let _e490 = given.uWorld;
let _e491 = (_e490 > 0.5f);
phi_4789_ = _e488;
if _e491 {
param_244 = _e488;
let _e492 = worldStand_f((&param_244));
phi_4789_ = _e492;
}
let _e494 = phi_4789_;
param_245 = _e494;
let _e495 = render_f((&param_245));
let _e496 = max(_e495, vec3<f32>(0f, 0f, 0f));
phi_4790_ = _e496;
if _e491 {
param_246 = _e496;
param_247 = _e483;
let _e497 = worldColour_f((&param_246), (&param_247));
phi_4790_ = _e497;
}
let _e499 = phi_4790_;
param_248 = _e499;
let _e501 = given.uHue;
param_249 = _e501;
let _e502 = hueShift_f((&param_248), (&param_249));
param_250 = _e502;
let _e503 = grade_f((&param_250));
let _e505 = given.uTime;
param_251 = (_e477 + vec2((fract(_e505) * 91.7f)));
let _e510 = hash21_f((&param_251));
let _e515 = clamp((_e503 + vec3(((_e510 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e515.x, _e515.y, _e515.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
