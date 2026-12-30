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
var<private> crFew: f32;
var<private> crN: f32;
var<private> crD: f32;
var<private> crS: f32;
var<private> crLo: vec3<f32>;
var<private> crHi: vec3<f32>;
var<private> crM: vec3<f32>;
var<private> crW: f32;
var<private> crPx: f32;
var<private> crE: vec3<f32>;
var<private> crY: f32;
var<private> crRo: vec3<f32>;
var<private> crRd: vec3<f32>;
var<private> crSun: vec3<f32>;
var<private> crH: vec3<f32>;
var<private> crA: f32;
var<private> crP: vec3<f32>;
var<private> crRed: vec3<f32>;
var<private> crG: vec3<f32>;
var<private> crC: f32;
var<private> crRad: f32;
var<private> crInk: vec3<f32>;
var<private> crEr: vec2<f32>;
var<private> crFr: f32;
var<private> crK: vec2<f32>;
var<private> crId: f32;
var<private> crQ: f32;
var<private> crZ: i32;
var<private> crSi: f32;
var<private> crSn: f32;
var<private> crCs: f32;
var<private> crCo: f32;
var<private> crLen: f32;
var<private> crJ: mat2x2<f32>;
var<private> crL: vec3<f32>;
var<private> crTip: f32;
var<private> crMid: vec3<f32>;
var<private> crF: f32;
var<private> crV: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e461 = (*p);
(*p) = fract((_e461 * vec2<f32>(105.354f, 406.228f)));
let _e464 = (*p);
let _e465 = (*p);
let _e468 = (*p);
(*p) = (_e468 + vec2(dot(_e464, (_e465 + vec2<f32>(47.04f, 47.04f)))));
let _e472 = (*p)[0u];
let _e474 = (*p)[1u];
return fract((_e472 * _e474));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = (*c);
let _e469 = (*c)[2u];
let _e473 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e461.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e473)) * _e469);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e463 = (*c_1);
let _e468 = (*c_1);
let _e474 = (*c_1)[2u];
let _e476 = (*c_1)[1u];
let _e479 = mix(vec4<f32>(_e463.z, _e463.y, -1f, 0.6666667f), vec4<f32>(_e468.y, _e468.z, 0f, -0.33333334f), vec4(step(_e474, _e476)));
q = _e479;
let _e482 = (*c_1)[0u];
let _e487 = (*c_1)[0u];
let _e492 = q[0u];
let _e493 = (*c_1)[0u];
r = mix(vec4<f32>(_e479.x, _e479.y, _e479.w, _e482), vec4<f32>(_e487, _e479.y, _e479.z, _e479.x), vec4(step(_e492, _e493)));
let _e498 = r[0u];
let _e500 = r[3u];
let _e502 = r[1u];
let _e504 = (_e498 - min(_e500, _e502));
let _e506 = r[2u];
let _e507 = r[3u];
let _e508 = r[1u];
let _e515 = r[0u];
let _e518 = r[0u];
return vec3<f32>(abs((_e506 + ((_e507 - _e508) / ((6f * _e504) + 0.000001f)))), (_e504 / (_e515 + 0.000001f)), _e518);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6620_: bool;
let _e465 = given.uCalm;
let _e466 = (_e465 <= 0f);
phi_6620_ = _e466;
if _e466 {
let _e468 = given.uPull;
phi_6620_ = (_e468 <= 0f);
}
let _e471 = phi_6620_;
if _e471 {
let _e472 = (*c_2);
return _e472;
}
let _e473 = (*c_2);
param = _e473;
let _e474 = gradeToHsv_f((&param));
h = _e474;
let _e476 = given.uArcMid;
let _e478 = given.uArcWide;
let _e480 = h[0u];
let _e488 = h[1u];
let _e491 = h[2u];
param_1 = vec3<f32>(fract((_e476 + (_e478 * sin((6.2831855f * (_e480 - 0.32f)))))), (_e488 * 0.9f), _e491);
let _e493 = gradeToRgb_f((&param_1));
let _e494 = (*c_2);
let _e496 = given.uPull;
(*c_2) = mix(_e494, _e493, vec3(_e496));
let _e499 = (*c_2);
let _e501 = (*c_2);
(*c_2) = mix(_e501, vec3(dot(_e499, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e465));
let _e505 = min(_e465, 0.5f);
let _e506 = (*c_2);
return ((_e506 * (1f - (0.2f * _e505))) + vec3((0.024f * _e505)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e462 = (*turn);
let _e463 = (_e462 * 6.2831855f);
let _e464 = cos(_e463);
let _e465 = (*c_3);
let _e467 = (*c_3);
let _e472 = (*c_3);
return (((_e465 * _e464) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e467) * sin(_e463))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e472)) * (1f - _e464)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e461 = (*c_4);
return dot(_e461, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6951_: f32;
var phi_6952_: vec3<f32>;
var phi_6953_: f32;
let _e465 = (*c_5);
let _e469 = given.uTouch[0u];
(*c_5) = (min(_e465, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e469)));
let _e473 = (*c_5);
let _e476 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e473, vec3((1f + (select(1.1f, 0.7f, (_e476 < 0f)) * _e476)))), vec3<f32>(0f, 0f, 0f));
let _e484 = (*c_5);
param_2 = _e484;
let _e485 = worldLight_f((&param_2));
let _e488 = given.uTouch[3u];
phi_6951_ = _e485;
if (_e488 > 0f) {
let _e490 = (*c_5);
(*c_5) = max((_e490 + vec3((_e488 * (1f - (2f * min(_e485, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e498 = (*c_5);
param_3 = _e498;
let _e499 = worldLight_f((&param_3));
phi_6951_ = _e499;
}
let _e501 = phi_6951_;
let _e503 = given.uToned;
if (_e503 > 0f) {
let _e505 = clamp(_e501, 0f, 1f);
if (_e505 < 0.5f) {
let _e509 = given.uTones[0i];
let _e512 = given.uTones[1i];
phi_6952_ = mix(_e509, _e512, vec3(smoothstep(0f, 0.5f, _e505)));
} else {
let _e518 = given.uTones[1i];
let _e521 = given.uTones[2i];
phi_6952_ = mix(_e518, _e521, vec3(smoothstep(0.5f, 1f, _e505)));
}
let _e526 = phi_6952_;
let _e527 = (*c_5);
(*c_5) = mix(_e527, _e526, vec3(_e503));
}
let _e530 = (*c_5);
param_4 = _e530;
let _e531 = worldLight_f((&param_4));
let _e533 = (*c_5);
let _e536 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e531), _e533, vec3((1f + (select(1.2f, 1f, (_e536 < 0f)) * _e536)))), vec3<f32>(0f, 0f, 0f));
let _e546 = given.uMist[3u];
if (_e546 > 0f) {
let _e549 = (*p_1)[1u];
let _e551 = clamp((0.5f + _e549), 0f, 1f);
let _e553 = given.uMistFrom;
if (_e553 < 0f) {
phi_6953_ = mix(1f, (1f - _e551), -(_e553));
} else {
phi_6953_ = mix(1f, _e551, _e553);
}
let _e560 = phi_6953_;
let _e561 = (*c_5);
let _e563 = given.uMist;
(*c_5) = mix(_e561, _e563.xyz, vec3(clamp((_e546 * mix(1f, (1.4f * _e560), abs(_e553))), 0f, 1f)));
}
let _e572 = (*c_5);
let _e574 = given.uEdge;
let _e575 = (*p_1);
return (_e572 * (1f - (_e574 * smoothstep(0.3f, 1.05f, length((_e575 * vec2<f32>(0.8f, 1.1f)))))));
}
fn crU_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e463 = (*b);
let _e464 = (*a);
let _e465 = (*x);
return (1f - smoothstep(_e463, _e464, _e465));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e463 = (*p_2);
param_5 = _e463;
let _e464 = hash21_f((&param_5));
let _e465 = (*p_2);
param_6 = ((_e465 + vec2(_e464)) + vec2<f32>(17.3f, 17.3f));
let _e469 = hash21_f((&param_6));
return vec2<f32>(_e464, _e469);
}
fn crAir_f(col: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, tint: ptr<function, vec3<f32>>, seeds: ptr<function, f32>) -> vec3<f32> {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var phi_6881_: f32;
phi_6881_ = 0f;
loop {
let _e470 = phi_6881_;
if (_e470 < 2f) {
let _e472 = (*p_3);
let _e477 = (*p_3)[1u];
let _e479 = crC;
let _e485 = given.uTime;
let _e486 = (_e485 * 0.16f);
let _e494 = (_e485 * (0.2f + (0.1f * _e470)));
let _e500 = ((_e472 * (9f + (5f * _e470))) + vec2<f32>(((0.5f * sin(((_e477 * 3f) + (_e479 * 0.2f)))) - (_e486 - (floor((_e486 / 256f)) * 256f))), (_e494 - (floor((_e494 / 256f)) * 256f))));
let _e501 = floor(_e500);
param_7 = ((_e501 - (floor((_e501 / vec2<f32>(256f, 256f))) * vec2<f32>(256f, 256f))) + vec2((11f * _e470)));
let _e509 = hash22_f((&param_7));
h_1 = _e509;
let _e510 = (*col);
let _e511 = (*tint);
let _e512 = (*seeds);
let _e514 = h_1[1u];
let _e517 = crW;
let _e520 = crW;
param_8 = (0.12f + (0.06f * _e520));
param_9 = 0.03f;
param_10 = length((((_e500 - _e501) - vec2<f32>(0.2f, 0.2f)) - (_e509 * 0.6f)));
let _e528 = crU_f((&param_8), (&param_9), (&param_10));
(*col) = mix(_e510, _e511, vec3(((max((_e512 * step(0.6f, _e514)), _e517) * 0.85f) * _e528)));
continue;
} else {
break;
}
continuing {
phi_6881_ = (_e470 + 1f);
}
}
let _e533 = (*col);
return _e533;
}
fn crIn_f(e: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e462 = (*e);
let _e464 = (*e);
let _e465 = (*d);
return (1f - smoothstep(-(_e462), _e464, _e465));
}
fn crGrass_f(col_1: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, tall: ptr<function, f32>, lo: ptr<function, vec3<f32>>, hi: ptr<function, vec3<f32>>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var phi_6880_: i32;
phi_6880_ = 0i;
loop {
let _e475 = phi_6880_;
if (_e475 < 4i) {
let _e478 = f32((_e475 / 2i));
let _e480 = (0.042f - (0.014f * _e478));
let _e482 = (*p_4)[0u];
let _e485 = ((_e482 / _e480) + (_e478 * 3.7f));
let _e496 = (floor((_e485 - 0.5f)) + f32((_e475 - (i32(floor((f32(_e475) / f32(2i)))) * 2i))));
param_11 = vec2<f32>((_e496 + 99f), (7f + _e478));
let _e500 = hash22_f((&param_11));
h_2 = _e500;
let _e501 = (*tall);
let _e503 = h_2[0u];
let _e505 = h_2[0u];
param_12 = 0.1f;
param_13 = -0.9f;
let _e509 = (*p_4)[0u];
param_14 = _e509;
let _e510 = crU_f((&param_12), (&param_13), (&param_14));
let _e515 = (*p_4)[1u];
let _e517 = ((_e515 + 0.52f) / ((_e501 * (0.3f + ((0.9f * _e503) * _e505))) * (0.5f + (0.7f * _e510))));
let _e521 = h_2[1u];
let _e525 = h_2[1u];
let _e528 = crC;
let _e538 = (*col_1);
let _e539 = (*lo);
let _e540 = (*hi);
let _e542 = h_2[0u];
param_15 = (0.006f - (0.003f * _e478));
param_16 = (abs((((((_e485 - _e496) - 0.5f) - (0.3f * (_e521 - 0.5f))) - ((((0.6f * (_e525 - 0.4f)) + (0.06f * sin(((_e528 * 0.5f) + _e496)))) * _e517) * _e517)) * _e480)) - (0.006f * sqrt(clamp((1f - _e517), 0f, 1f))));
let _e556 = crIn_f((&param_15), (&param_16));
param_17 = 0.1f;
param_18 = (_e517 - 0.96f);
let _e558 = crIn_f((&param_17), (&param_18));
(*col_1) = mix(_e538, mix(_e539, _e540, vec3((clamp(_e517, 0f, 1f) * (0.45f + (0.55f * _e542))))), vec3((_e556 * _e558)));
continue;
} else {
break;
}
continuing {
phi_6880_ = (_e475 + 1i);
}
}
let _e563 = (*col_1);
return _e563;
}
fn crB_f(x_1: ptr<function, f32>) -> f32 {
let _e461 = (*x_1);
let _e463 = (*x_1);
return exp((-(_e461) * _e463));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e461 = (*n);
return fract((sin((_e461 * 127.1f)) * 43758.547f));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e466 = (*p_5);
let _e467 = floor(_e466);
let _e468 = (*p_5);
let _e469 = fract(_e468);
f = ((_e469 * _e469) * (vec2<f32>(3f, 3f) - (_e469 * 2f)));
param_19 = _e467;
let _e474 = hash21_f((&param_19));
param_20 = (_e467 + vec2<f32>(1f, 0f));
let _e476 = hash21_f((&param_20));
let _e478 = f[0u];
param_21 = (_e467 + vec2<f32>(0f, 1f));
let _e481 = hash21_f((&param_21));
param_22 = (_e467 + vec2<f32>(1f, 1f));
let _e483 = hash21_f((&param_22));
let _e484 = f[0u];
let _e487 = f[1u];
return mix(mix(_e474, _e476, _e478), mix(_e481, _e483, _e484), _e487);
}
fn crBack_f(c_6: ptr<function, vec3<f32>>, p_6: ptr<function, vec2<f32>>, y: ptr<function, f32>, s: ptr<function, f32>) -> vec3<f32> {
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var q_1: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_6796_: i32;
var phi_6797_: i32;
var phi_6798_: f32;
var phi_6799_: f32;
let _e481 = crLo;
let _e482 = crHi;
let _e483 = mix(_e481, _e482, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e486 = given.uOwn[7i];
if (_e486 > 0f) {
phi_6796_ = 0i;
loop {
let _e489 = phi_6796_;
if (_e489 < 3i) {
let _e491 = f32(_e489);
let _e493 = (*p_6)[0u];
let _e497 = (*s);
let _e501 = ((((_e493 * (1.5f + (0.9f * _e491))) / _e497) + (3.7f * _e491)) + 1.3f);
param_23 = vec2<f32>(_e501, 3f);
let _e503 = noise_f((&param_23));
let _e507 = (1f - abs(((2f * _e503) - 1f)));
param_24 = vec2<f32>((_e501 * 2.3f), 7f);
let _e510 = noise_f((&param_24));
param_25 = vec2<f32>((_e501 * 9f), 4f);
let _e517 = noise_f((&param_25));
let _e518 = (*s);
let _e533 = ((((_e518 * max(_e486, 0f)) * (((0.1f + ((0.34f * _e507) * _e507)) + ((0.1f * (1f - abs(((2f * _e510) - 1f)))) * _e507)) + (0.03f * _e517))) * (1f - (0.36f * _e491))) + 0.001f);
let _e534 = (*y);
let _e535 = (_e534 / _e533);
param_26 = vec2<f32>((((_e501 * 2.2f) + 0.5f) + (1.2f * _e535)), (3f + (2f * _e535)));
let _e543 = noise_f((&param_26));
param_27 = vec2<f32>(((_e501 * 8f) + (3f * _e535)), (_e535 * 7f));
let _e550 = noise_f((&param_27));
let _e554 = smoothstep(-0.15f, 0.15f, ((_e543 - 0.5f) + (0.6f * (_e550 - 0.5f))));
let _e555 = crHi;
let _e558 = crLo;
let _e562 = vec3(_e554);
let _e564 = crM;
let _e566 = crM;
let _e577 = crW;
let _e583 = (*c_6);
let _e588 = crPx;
let _e590 = (*y);
param_28 = (_e588 * 2f);
param_29 = (_e590 - _e533);
let _e592 = crIn_f((&param_28), (&param_29));
(*c_6) = mix(_e583, mix(mix(mix((_e564 * 0.8f), ((_e566 * 1.3f) + vec3<f32>(0.03f, 0.03f, 0.03f)), _e562), mix(mix(_e555, _e483, vec3<f32>(0.4f, 0.4f, 0.4f)), (((_e483 * 0.5f) + (_e558 * 0.5f)) + vec3<f32>(0.06f, 0.06f, 0.06f)), _e562), vec3(smoothstep(0.75f, 0.9f, ((((_e535 + (0.5f * (_e517 - 0.5f))) + (0.3f * _e554)) - (0.25f * _e491)) + (0.6f * _e577))))), _e483, vec3((0.45f - (0.2f * _e491)))), vec3(_e592));
continue;
} else {
break;
}
continuing {
phi_6796_ = (_e489 + 1i);
}
}
}
if (_e486 < 0f) {
phi_6797_ = 0i;
loop {
let _e598 = phi_6797_;
if (_e598 < 3i) {
let _e600 = f32(_e598);
let _e602 = (*p_6)[0u];
let _e606 = (*s);
let _e609 = (((_e602 * (6f + (3f * _e600))) / _e606) + (5f * _e600));
let _e610 = floor(_e609);
let _e612 = ((_e609 - _e610) - 0.5f);
param_30 = (_e610 + (31f * _e600));
let _e615 = hash11_f((&param_30));
param_31 = (_e610 + 7.3f);
let _e617 = hash11_f((&param_31));
let _e618 = (*s);
let _e627 = (((_e618 * max(-(_e486), 0f)) * (0.3f - (0.08f * _e600))) * (0.35f + (0.75f * _e615)));
if (_e617 > 0.5f) {
let _e629 = (*s);
phi_6798_ = (_e627 - (((0.05f * _e629) * abs(_e612)) * 2f));
} else {
phi_6798_ = _e627;
}
let _e636 = phi_6798_;
if (abs((_e612 - (0.3f * (_e617 - 0.5f)))) < 0.06f) {
let _e642 = (*s);
phi_6799_ = (_e627 + (0.03f * _e642));
} else {
phi_6799_ = 0f;
}
let _e646 = phi_6799_;
let _e647 = max(_e636, _e646);
let _e649 = (*y);
let _e650 = (*s);
let _e653 = vec2<f32>((_e609 * 5f), ((_e649 / _e650) * 26f));
let _e654 = floor(_e653);
q_1 = abs(((_e653 - _e654) - vec2<f32>(0.5f, 0.5f)));
param_32 = (_e654 + vec2((17f * _e600)));
let _e661 = hash21_f((&param_32));
let _e664 = q_1[0u];
let _e667 = q_1[1u];
param_33 = 0.1f;
param_34 = max((_e664 - 0.24f), (_e667 - 0.3f));
let _e670 = crIn_f((&param_33), (&param_34));
let _e671 = (*y);
let _e672 = (*s);
let _e680 = crM;
let _e684 = crE;
let _e690 = mix(((_e680 * (0.45f + (0.3f * _e617))) + (_e684 * 0.05f)), _e483, vec3((0.5f - (0.2f * _e600))));
let _e692 = crN;
let _e693 = crY;
let _e694 = crY;
let _e706 = crLo;
let _e708 = crW;
let _e709 = crPx;
let _e711 = (*y);
let _e713 = (*s);
param_35 = (_e709 * 3f);
param_36 = ((_e647 - _e711) - (0.012f * _e713));
let _e716 = crIn_f((&param_35), (&param_36));
let _e720 = (*c_6);
let _e721 = crPx;
let _e723 = (*y);
param_37 = (_e721 * 1.5f);
param_38 = (_e723 - _e647);
let _e725 = crIn_f((&param_37), (&param_38));
(*c_6) = mix(_e720, mix(mix(_e690, mix((_e690 * 0.6f), vec3<f32>(0.9f, 0.72f, 0.45f), vec3((step(0.62f, _e661) * (0.65f + (0.35f * max(_e692, (1f - (_e693 * _e694)))))))), vec3((((_e670 * step(_e671, (_e627 - (0.05f * _e672)))) * step(abs(_e612), 0.42f)) * 0.9f))), (vec3<f32>(0.85f, 0.9f, 0.95f) * _e706), vec3((_e708 * _e716))), vec3(_e725));
continue;
} else {
break;
}
continuing {
phi_6797_ = (_e598 + 1i);
}
}
}
let _e729 = (*c_6);
return _e729;
}
fn crOn_f(id: ptr<function, f32>) -> f32 {
let _e461 = crFew;
let _e462 = (*id);
return (1f - (_e461 * min((_e462 - (floor((_e462 / 4f)) * 4f)), 1f)));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e461 = (*k);
(*k) = clamp(_e461, 0f, 4f);
let _e463 = (*k);
let _e465 = i32(floor(_e463));
let _e468 = given.uKind[_e465];
let _e473 = given.uKind[min((_e465 + 1i), 4i)];
let _e474 = (*k);
return mix(_e468, _e473, vec3(fract(_e474)));
}
fn crDye_f(id_1: ptr<function, f32>) -> vec3<f32> {
var c_7: vec3<f32>;
var param_39: f32;
let _e463 = (*id_1);
param_39 = (_e463 - (floor((_e463 / 5f)) * 5f));
let _e468 = kindColour_f((&param_39));
c_7 = _e468;
let _e470 = c_7[0u];
let _e472 = c_7[1u];
let _e474 = c_7[2u];
return (_e468 / vec3(max(max(_e470, max(_e472, _e474)), 0.2f)));
}
fn crKind_f(id_2: ptr<function, f32>) -> f32 {
var phi_6792_: f32;
var phi_6793_: f32;
var phi_6794_: f32;
var phi_6795_: f32;
let _e461 = (*id_2);
let _e466 = i32((_e461 - (floor((_e461 / 5f)) * 5f)));
if (_e466 == 0i) {
let _e469 = given.uDrone;
phi_6795_ = _e469;
} else {
if (_e466 == 1i) {
let _e472 = given.uPad;
phi_6794_ = _e472;
} else {
if (_e466 == 2i) {
let _e475 = given.uTexture;
phi_6793_ = _e475;
} else {
if (_e466 == 3i) {
let _e478 = given.uPhrase;
phi_6792_ = _e478;
} else {
phi_6792_ = 0f;
}
let _e480 = phi_6792_;
phi_6793_ = _e480;
}
let _e482 = phi_6793_;
phi_6794_ = _e482;
}
let _e484 = phi_6794_;
phi_6795_ = _e484;
}
let _e486 = phi_6795_;
return _e486;
}
fn crO_f(q_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e464 = (*q_2)[0u];
let _e466 = (*q_2)[1u];
let _e467 = (*k_1);
let _e470 = length(vec2<f32>(_e464, (_e466 / _e467)));
let _e471 = (*r_1);
let _e475 = (*q_2)[0u];
let _e476 = (*q_2)[1u];
let _e477 = (*k_1);
let _e478 = (*k_1);
return ((abs((_e470 - _e471)) * _e470) / max(length(vec2<f32>(_e475, (_e476 / (_e477 * _e478)))), 0.001f));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e461 = (*x_2);
let _e463 = (clamp(_e461, 0f, 1f) * 15f);
let _e465 = i32(floor(_e463));
let _e468 = given.uBands[_e465];
let _e473 = given.uBands[min((_e465 + 1i), 15i)];
return mix(_e468, _e473, fract(_e463));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_420_: bool;
var phi_427_: bool;
var phi_434_: bool;
let _e462 = (*uv)[0u];
let _e463 = (_e462 < 0f);
phi_420_ = _e463;
if !(_e463) {
let _e465 = (*uv)[0u];
phi_420_ = (_e465 > 1f);
}
let _e468 = phi_420_;
phi_427_ = _e468;
if !(_e468) {
let _e471 = (*uv)[1u];
phi_427_ = (_e471 < 0f);
}
let _e474 = phi_427_;
phi_434_ = _e474;
if !(_e474) {
let _e477 = (*uv)[1u];
phi_434_ = (_e477 > 1f);
}
let _e480 = phi_434_;
if _e480 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e481 = (*uv);
let _e482 = textureSample(uMapT, uMapS, _e481);
return _e482;
}
fn crMap_f(c_8: ptr<function, vec3<f32>>, a_1: ptr<function, f32>, r_2: ptr<function, f32>) -> vec3<f32> {
var h_3: vec4<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
let _e469 = (*a_1);
let _e470 = (*r_2);
param_40 = vec2<f32>(_e469, clamp((1f - _e470), 0f, 1f));
let _e474 = piece_f((&param_40));
h_3 = _e474;
let _e475 = (*c_8);
let _e478 = given.uCue;
let _e481 = given.uHits;
let _e483 = (*r_2);
param_41 = (((_e483 - 1f) + _e481) * 5f);
let _e487 = crB_f((&param_41));
let _e490 = (*c_8);
(*c_8) = (_e490 + (((_e475 * 0.5f) * _e478) + ((vec3<f32>(0.6f, 0.5f, 0.35f) * _e481) * _e487)));
let _e492 = (*c_8);
let _e493 = (*c_8);
let _e499 = h_3[3u];
let _e502 = (*a_1);
param_42 = 1f;
param_43 = 0.95f;
let _e505 = (*a_1);
param_44 = _e505;
let _e506 = crU_f((&param_42), (&param_43), (&param_44));
let _e509 = given.uEnergy;
return mix(_e492, ((_e493 * 0.45f) + (_e474.xyz * 0.7f)), vec3((((clamp((_e499 * 1.2f), 0f, 1f) * smoothstep(0f, 0.05f, _e502)) * _e506) * (0.4f + (0.5f * _e509)))));
}
fn crLit_f(at: ptr<function, vec2<f32>>, tall_1: ptr<function, f32>, roof: ptr<function, f32>, e_1: ptr<function, f32>, light: ptr<function, vec3<f32>>) -> vec4<f32> {
var q_3: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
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
var param_75: f32;
var param_76: f32;
var param_77: f32;
var q2_: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var phi_6843_: i32;
let _e517 = crJ;
let _e518 = (*at);
let _e519 = (_e517 * _e518);
q_3 = _e519;
let _e520 = crL;
let _e521 = crTip;
let _e523 = (0.2f + (0.07f * _e521));
let _e525 = q_3[0u];
let _e526 = q_3[0u];
let _e531 = (_e523 * sqrt(max((1.08f - (_e525 * _e526)), 0f)));
let _e532 = (_e531 + 0.36f);
let _e533 = q_3[0u];
let _e535 = q_3[1u];
let _e538 = length(vec2<f32>(_e533, (_e535 / _e523)));
let _e539 = q_3[1u];
let _e541 = q_3[0u];
let _e544 = crA;
let _e547 = fract(((atan2((_e539 / _e523), (_e541 + 0.0001f)) + _e544) * 0.15915494f));
let _e548 = crP;
let _e549 = crRed;
let _e551 = (*at)[0u];
let _e554 = (*at)[1u];
let _e562 = (*tall_1);
let _e564 = (*at)[1u];
let _e569 = (*at)[0u];
let _e571 = (*at)[0u];
let _e575 = (((mix(_e548, _e549, vec3(smoothstep(-0.4f, 0.4f, sin(((_e551 * 18f) + (_e554 * 5f)))))) * _e520) * (0.3f + (0.75f * smoothstep(-(_e562), 0f, _e564)))) * max((1f - ((22f * _e569) * _e571)), 0f));
let _e576 = (*at)[0u];
let _e579 = (*tall_1);
param_45 = 0f;
param_46 = -(_e579);
let _e581 = (*at)[1u];
param_47 = _e581;
let _e582 = crU_f((&param_45), (&param_46), (&param_47));
let _e585 = (*e_1);
param_48 = _e585;
param_49 = ((abs(_e576) - 0.085f) - (0.06f * _e582));
let _e586 = crIn_f((&param_48), (&param_49));
let _e587 = (*e_1);
param_50 = _e587;
let _e588 = (*at)[1u];
param_51 = _e588;
let _e589 = crIn_f((&param_50), (&param_51));
let _e591 = (*tall_1);
let _e593 = (*at)[1u];
let _e595 = (*e_1);
param_52 = _e595;
param_53 = (-(_e591) - _e593);
let _e596 = crIn_f((&param_52), (&param_53));
let _e602 = crP;
let _e603 = crRed;
param_54 = ((mix(_e602, _e603, vec3((0.25f + (0.25f * smoothstep(0.15f, 0.35f, abs((fract((_e547 * 24f)) - 0.5f))))))) * _e520) * (0.75f - (0.25f * _e538)));
param_55 = _e547;
param_56 = _e538;
let _e617 = crMap_f((&param_54), (&param_55), (&param_56));
param_57 = ((_e538 - 0.35f) * 20f);
let _e621 = crB_f((&param_57));
param_58 = ((_e538 - 0.7f) * 22.222221f);
let _e624 = crB_f((&param_58));
let _e628 = given.uKeys;
let _e632 = (_e617 + (((_e520 + vec3<f32>(0.15f, 0.15f, 0.15f)) * (_e621 + _e624)) * (0.5f + (0.5f * _e628))));
let _e639 = (*e_1);
param_59 = _e639;
param_60 = ((_e538 - 1.04f) * _e523);
let _e640 = crIn_f((&param_59), (&param_60));
let _e643 = q_3[0u];
let _e647 = (asin(clamp((_e643 * 0.9615385f), -1f, 1f)) * 0.31830987f);
let _e648 = (_e647 + 0.5f);
let _e649 = q_3[1u];
let _e652 = (((_e649 - _e531) * 2.7777777f) - 0.5f);
param_61 = _e648;
let _e653 = band_f((&param_61));
let _e655 = crA;
let _e661 = abs((fract(((_e648 * 8f) + (_e655 * 2.546479f))) - 0.5f));
let _e662 = crRed;
let _e663 = crE;
let _e667 = crP;
param_62 = (_e652 * 4.5454545f);
let _e669 = crB_f((&param_62));
param_63 = (_e652 * 6.6666665f);
let _e680 = crB_f((&param_63));
let _e683 = given.uEnergy;
let _e687 = given.uHits;
let _e688 = (1.2f * _e687);
param_64 = ((_e647 + 0.13999999f) * 14.285714f);
let _e691 = crB_f((&param_64));
param_65 = 0.45f;
param_66 = 0.1f;
param_67 = _e661;
let _e695 = crU_f((&param_65), (&param_66), (&param_67));
let _e699 = ((((mix(mix(_e662, _e663, vec3(smoothstep(0.1f, 0.4f, _e661))), _e667, vec3((_e669 * 0.8f))) * (0.55f + (0.5f * _e653))) * (0.6f + (2f * _e531))) + vec3(((_e680 * ((0.25f + ((0.8f * _e653) * _e683)) + (_e688 * _e691))) * _e695))) * _e520);
let _e704 = q_3[0u];
let _e707 = (*e_1);
param_68 = _e707;
param_69 = (abs(_e704) - 1.04f);
let _e708 = crIn_f((&param_68), (&param_69));
let _e710 = q_3[1u];
let _e712 = (*e_1);
param_70 = _e712;
param_71 = ((_e531 - 0.06f) - _e710);
let _e713 = crIn_f((&param_70), (&param_71));
let _e715 = q_3[1u];
let _e717 = (*e_1);
param_72 = _e717;
param_73 = (_e715 - _e532);
let _e718 = crIn_f((&param_72), (&param_73));
let _e722 = q_3[1u];
let _e724 = (*roof);
let _e726 = clamp(((_e722 - 0.36f) / _e724), 0f, 1f);
let _e727 = (1f - _e726);
let _e732 = ((1.05f * _e727) * (1f - ((0.9f * _e726) * _e727)));
let _e733 = q_3[0u];
let _e737 = crA;
let _e743 = abs((fract((((_e733 / max(_e732, 0.02f)) * 2f) + (_e737 * 1.1140846f))) - 0.5f));
let _e744 = crRed;
let _e745 = crP;
let _e750 = crMid;
let _e760 = ((mix(_e744, (_e745 * 0.8f), vec3(smoothstep(0.2f, 0.3f, _e743))) * mix(_e750, _e520, vec3((0.35f * _e727)))) + (((_e520 * 0.5f) * smoothstep(0.38f, 0.5f, _e743)) * (0.4f + _e628)));
let _e765 = q_3[0u];
let _e768 = (*e_1);
param_74 = _e768;
param_75 = (abs(_e765) - _e732);
let _e769 = crIn_f((&param_74), (&param_75));
let _e770 = q_3[1u];
let _e772 = (*e_1);
param_76 = _e772;
param_77 = (_e532 - _e770);
let _e773 = crIn_f((&param_76), (&param_77));
let _e775 = q_3[1u];
let _e776 = (*roof);
let _e782 = (_e519 - vec2<f32>(0f, 0.36f));
q2_ = _e782;
param_78 = _e519;
param_79 = 1.05f;
param_80 = _e523;
let _e783 = crO_f((&param_78), (&param_79), (&param_80));
param_81 = _e782;
param_82 = 1.1f;
param_83 = _e523;
let _e784 = crO_f((&param_81), (&param_82), (&param_83));
let _e786 = q2_[1u];
let _e788 = (*e_1);
let _e790 = (0.022f + (0.5f * _e788));
let _e793 = q_3[0u];
let _e795 = crA;
param_84 = (_e783 / _e790);
let _e803 = crB_f((&param_84));
param_85 = (_e784 / _e790);
let _e805 = crB_f((&param_85));
(*light) = (((((_e520 * 0.9f) + vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.75f + (0.25f * sin(((_e793 * 40f) + (_e795 * 20f)))))) * (_e803 + (_e805 * step(-0.02f, _e786)))) * (0.7f + (0.6f * _e653)));
let _e812 = min(_e783, _e784);
let _e821 = (*light);
(*light) = (_e821 + ((_e520 * exp((_e812 * -7f))) * (0.13f + ((0.2f * _e653) * _e683))));
let _e823 = crLen;
let _e825 = (_e523 * 1.15f);
let _e826 = crSn;
let _e827 = ((0.3f * _e823) * _e826);
let _e829 = crCs;
let _e831 = (((_e823 * -0.3f) * _e829) / _e825);
let _e832 = q_3[1u];
let _e833 = (_e832 / _e825);
let _e836 = ((_e831 * _e831) - (_e827 * _e827));
let _e839 = ((_e833 * _e831) + (0.95f * _e827));
let _e841 = q_3[0u];
let _e842 = q_3[0u];
let _e848 = ((_e839 * _e839) - (_e836 * (((_e841 * _e842) + (_e833 * _e833)) - 0.9f)));
phi_6843_ = 0i;
loop {
let _e853 = phi_6843_;
if ((_e853 < 2i) && (_e848 > 0f)) {
let _e863 = ((_e839 + (((f32(_e853) * 2f) - 1f) * sqrt(_e848))) / select(_e836, 0.001f, (abs(_e836) < 0.001f)));
let _e865 = (_e833 - (_e863 * _e831));
let _e866 = q_3[0u];
let _e869 = crA;
let _e873 = (fract(((atan2(_e865, (_e866 + 0.0001f)) + _e869) * 0.15915494f)) * 20f);
let _e874 = floor(_e873);
let _e875 = (_e873 - _e874);
param_86 = _e874;
let _e876 = crKind_f((&param_86));
let _e878 = given.uPhrase;
let _e881 = q_3[0u];
let _e883 = crC;
let _e887 = ((0.03f + (0.13f * _e878)) * sin(((_e881 * 2f) + (_e883 * 0.8f))));
let _e889 = crF;
param_87 = 1f;
param_88 = (0.6f - (0.55f * _e889));
param_89 = _e875;
let _e892 = crU_f((&param_87), (&param_88), (&param_89));
let _e894 = crF;
param_90 = ((_e875 - 0.14f) * 12.5f);
let _e899 = crB_f((&param_90));
param_91 = _e874;
let _e901 = crDye_f((&param_91));
let _e902 = crF;
let _e908 = (0.5f * _e876);
let _e912 = q_3[0u];
param_92 = ((_e912 + 1.1f) * 2f);
let _e915 = crB_f((&param_92));
param_93 = _e874;
let _e924 = crOn_f((&param_93));
param_94 = (((_e863 - 1f) - _e887) * 13.333333f);
let _e929 = crB_f((&param_94));
let _e941 = (*light);
(*light) = (_e941 + ((mix(mix(_e520, vec3<f32>(1f, 0.9f, 0.75f), vec3<f32>(0.4f, 0.4f, 0.4f)), _e901, vec3((0.35f + (0.5f * max(_e876, _e902))))) * _e924) * ((_e929 * ((((smoothstep(0f, 0.1f, _e875) * _e892) * (1f + _e894)) * ((0.4f + (_e908 * (0.5f + _e683))) + ((_e688 * _e915) * step(0f, _e865)))) + (_e899 * (0.45f + _e908)))) + (((0.22f * step(0f, _e863)) * step(_e863, (1f + _e887))) * (0.1f + (0.5f * _e899))))));
continue;
} else {
break;
}
continuing {
phi_6843_ = (_e853 + 1i);
}
}
let _e945 = given.uSpace;
let _e949 = crF;
let _e952 = crFew;
let _e956 = given.uCue;
let _e964 = (*light);
(*light) = (_e964 + (((_e520 * (0.1f + (0.1f * _e945))) * (((1f + (3f * _e949)) - (0.6f * _e952)) + (2f * _e956))) * exp((-0.25f * dot(_e519, _e519)))));
return mix(mix(mix(vec4<f32>(_e575.x, _e575.y, _e575.z, ((_e586 * _e589) * _e596)), vec4<f32>(_e632.x, _e632.y, _e632.z, 1f), vec4(_e640)), vec4<f32>(_e699.x, _e699.y, _e699.z, 1f), vec4(((_e708 * _e713) * _e718))), vec4<f32>(_e760.x, _e760.y, _e760.z, 1f), vec4(((_e769 * _e773) * step(_e775, (0.36f + _e776)))));
}
fn crFar_f(p_7: ptr<function, vec2<f32>>, n1_: ptr<function, f32>, n2_: ptr<function, f32>, hor: ptr<function, f32>, at_1: ptr<function, vec2<f32>>, S: ptr<function, f32>) -> vec3<f32> {
var m: vec2<f32>;
var ride: vec4<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec3<f32>;
var a2_: vec2<f32>;
var r2_: vec4<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec3<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var q_4: vec2<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var phi_6845_: f32;
var phi_6846_: vec2<f32>;
var phi_6864_: vec3<f32>;
var phi_6847_: i32;
var phi_6871_: f32;
var phi_6877_: vec3<f32>;
var phi_6863_: vec3<f32>;
var phi_6854_: vec3<f32>;
var phi_6853_: vec3<f32>;
var phi_6850_: i32;
var phi_6852_: vec3<f32>;
var phi_6851_: i32;
var phi_6865_: f32;
var phi_6866_: f32;
var local: vec3<f32>;
var phi_6857_: vec3<f32>;
var phi_6855_: f32;
var local_1: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e502 = (*p_7)[1u];
let _e503 = (*hor);
let _e504 = (_e502 - _e503);
let _e505 = crPx;
let _e506 = (*S);
let _e507 = (_e505 / _e506);
let _e510 = clamp((_e504 * -2.3809524f), 0f, 1f);
let _e511 = max(-(_e504), 0.004f);
let _e515 = given.uOwn[5i];
let _e517 = (3f + (0.8f * _e515));
let _e518 = (_e504 < 0f);
let _e520 = (*p_7)[0u];
let _e522 = (*at_1)[0u];
let _e534 = (abs((((_e520 - _e522) + (0.42f * smoothstep(0.05f, 1f, _e510))) - (0.12f * sin((_e510 * 3.6f))))) / (0.012f + (0.24f * _e510)));
let _e538 = (*p_7)[0u];
let _e539 = (*at_1)[0u];
let _e552 = (*n2_);
let _e557 = given.uDrone;
let _e559 = ((max((0.22f - abs((_e534 - 0.5f))), (0.5f - (0.55f * length(vec2<f32>((((_e538 - _e539) + 0.03f) / (0.04f + (0.34f * _e510))), ((_e510 - 0.68f) * 2.5f)))))) + (1.2f * (_e552 - 0.5f))) + (0.1f * _e557));
if _e518 {
phi_6845_ = (smoothstep(0.02f, 0.08f, _e559) * smoothstep(0.1f, 0.4f, _e510));
} else {
phi_6845_ = 0f;
}
let _e564 = phi_6845_;
let _e566 = crC;
let _e569 = sin(((6f / _e511) + (_e566 * 0.9f)));
let _e571 = (*p_7)[0u];
let _e576 = crC;
let _e579 = sin(((((_e571 * (0.1f / _e511)) * 37f) + (9f / _e511)) - (_e576 * 0.7f)));
let _e581 = (_e569 + _e579);
if _e518 {
let _e583 = (*p_7)[0u];
let _e589 = (*at_1)[1u];
let _e591 = (*p_7)[1u];
phi_6846_ = vec2<f32>((_e583 + ((_e581 * 0.003f) * (0.3f + _e510))), (((2f * _e589) - _e591) + (_e581 * 0.006f)));
} else {
let _e596 = (*p_7);
phi_6846_ = _e596;
}
let _e598 = phi_6846_;
m = _e598;
let _e600 = m[1u];
let _e601 = (*hor);
let _e602 = (_e600 - _e601);
let _e603 = crLo;
let _e604 = crMid;
let _e608 = crHi;
let _e611 = mix(mix(_e603, _e604, vec3(smoothstep(0f, 0.16f, _e602))), _e608, vec3(smoothstep(0.08f, 0.55f, _e602)));
let _e612 = (*at_1);
let _e614 = (*S);
let _e617 = vec2<f32>(0f, _e517);
let _e620 = (0.8f + (0.45f * _e515));
param_95 = (((_e598 - _e612) / vec2(_e614)) - _e617);
param_96 = _e517;
param_97 = _e620;
param_98 = _e507;
let _e621 = crLit_f((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
let _e622 = param_99;
ride = _e621;
let _e625 = given.uOwn[6i];
phi_6863_ = _e622;
if (_e625 > 0f) {
phi_6864_ = _e622;
phi_6847_ = 0i;
loop {
let _e628 = phi_6864_;
let _e630 = phi_6847_;
local_1 = _e628;
if (_e630 < 2i) {
let _e632 = (*S);
let _e633 = f32(_e630);
let _e636 = (_e632 * (0.62f - (0.24f * _e633)));
let _e637 = (*at_1)[0u];
let _e638 = (*S);
let _e641 = (*S);
let _e645 = (*hor);
let _e649 = vec2<f32>(((_e637 - (5f * _e638)) - ((2.6f * _e641) * _e633)), (_e645 - (0.008f * (1f - _e633))));
a2_ = _e649;
let _e650 = (*p_7)[0u];
let _e652 = a2_[0u];
if (abs((_e650 - _e652)) > (4f * _e636)) {
phi_6877_ = _e628;
continue;
}
let _e657 = crA;
crA = (_e657 + 2.1f);
let _e660 = m[0u];
if _e518 {
let _e662 = a2_[1u];
let _e664 = (*p_7)[1u];
phi_6871_ = ((2f * _e662) - _e664);
} else {
let _e666 = (*p_7)[1u];
phi_6871_ = _e666;
}
let _e668 = phi_6871_;
let _e674 = crPx;
param_100 = (((vec2<f32>(_e660, _e668) - _e649) / vec2(_e636)) - _e617);
param_101 = _e517;
param_102 = _e620;
param_103 = (_e674 / _e636);
let _e676 = crLit_f((&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
let _e677 = param_104;
r2_ = _e676;
let _e679 = r2_[3u];
let _e681 = ride[3u];
let _e684 = max(_e625, 0f);
let _e685 = ((_e679 * (1f - _e681)) * _e684);
let _e687 = ride[3u];
let _e690 = (*p_7)[0u];
let _e691 = a2_[0u];
param_105 = 4f;
param_106 = 3f;
param_107 = (abs((_e690 - _e691)) / _e636);
let _e695 = crU_f((&param_105), (&param_106), (&param_107));
let _e698 = ride;
let _e700 = ride[3u];
let _e705 = ride[3u];
let _e709 = (((_e698.xyz * _e700) + (_e676.xyz * _e685)) / vec3(max((_e705 + _e685), 0.001f)));
let _e710 = ride[3u];
ride = vec4<f32>(_e709.x, _e709.y, _e709.z, (_e710 + _e685));
phi_6877_ = (_e628 + (((_e677 * _e684) * (1f - _e687)) * _e695));
continue;
} else {
break;
}
continuing {
let _e717 = phi_6877_;
phi_6864_ = _e717;
phi_6847_ = (_e630 + 1i);
}
}
let _e1076 = local_1;
phi_6863_ = _e1076;
}
let _e720 = phi_6863_;
if !(_e518) {
let _e722 = crHi;
let _e724 = crLo;
param_108 = 0.4f;
param_109 = 0f;
param_110 = _e504;
let _e725 = crU_f((&param_108), (&param_109), (&param_110));
let _e729 = (*n1_);
let _e730 = crS;
let _e734 = crS;
let _e740 = crM;
let _e741 = crLo;
let _e743 = crPx;
let _e746 = (*p_7)[0u];
let _e750 = (*p_7)[0u];
param_111 = (_e743 * 1.5f);
param_112 = ((_e504 - 0.02f) - ((0.02f * sin((_e746 * 11f))) * sin((_e750 * 4f))));
let _e755 = crIn_f((&param_111), (&param_112));
let _e757 = mix(mix(_e611, mix((_e722 * 0.75f), _e724, vec3((0.35f * _e725))), vec3((smoothstep(0.42f, 0.75f, (_e729 + (0.12f * _e730))) * (0.5f + (0.45f * _e734))))), mix(_e740, _e741, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e755));
let _e760 = given.uOwn[7i];
phi_6854_ = _e757;
if (_e760 != 0f) {
param_113 = _e757;
let _e762 = (*p_7);
param_114 = _e762;
param_115 = _e504;
param_116 = 0.8f;
let _e763 = crBack_f((&param_113), (&param_114), (&param_115), (&param_116));
phi_6854_ = _e763;
}
let _e765 = phi_6854_;
phi_6853_ = _e765;
phi_6850_ = 0i;
loop {
let _e767 = phi_6853_;
let _e769 = phi_6850_;
local_3 = _e767;
if (_e769 < 7i) {
let _e772 = f32((6i - _e769));
let _e774 = exp2((-0.42f * _e772));
let _e776 = (_e504 / (0.43f * _e774));
let _e777 = (*p_7)[0u];
let _e793 = (*n2_);
let _e797 = crW;
let _e801 = crM;
let _e802 = (*n2_);
let _e806 = crLo;
let _e811 = crPx;
param_117 = ((_e811 * 2f) + (_e774 * 0.0017200001f));
param_118 = (abs(((_e777 + 0.21f) + (0.72f * exp2((-0.36f * _e772))))) - max(((((_e774 * 0.0559f) * sqrt((clamp((_e776 * 5f), 0f, 1f) * clamp(((1.06f - _e776) * 1.4f), 0f, 1f)))) * (0.35f + (1.1f * _e793))) * (1f - (0.6f * _e797))), ((_e774 * 0.0086f) * clamp((1f - _e776), 0f, 1f))));
let _e821 = crIn_f((&param_117), (&param_118));
local_2 = mix(_e767, mix((_e801 * (0.6f + (0.9f * _e802))), _e806, vec3((0.1f + (0.06f * _e772)))), vec3(((_e821 * step(_e776, 1.06f)) * (1f - max(-(_e760), 0f)))));
continue;
} else {
break;
}
continuing {
let _e1080 = local_2;
phi_6853_ = _e1080;
phi_6850_ = (_e769 + 1i);
}
}
let _e1084 = local_3;
phi_6852_ = _e1084;
phi_6851_ = 0i;
loop {
let _e832 = phi_6852_;
let _e834 = phi_6851_;
local = _e832;
if (_e834 < 4i) {
let _e836 = f32(_e834);
let _e837 = (*p_7);
let _e838 = (*at_1);
let _e840 = (*S);
q_4 = ((_e837 - _e838) / vec2(_e840));
if (_e834 < 2i) {
phi_6865_ = (2.9f - (1.15f * _e836));
} else {
phi_6865_ = (0.4f - (1.25f * _e836));
}
let _e849 = phi_6865_;
let _e851 = q_4[0u];
q_4[0u] = (_e851 + _e849);
let _e857 = q_4;
q_4 = (_e857 / vec2((0.75f + (0.2f * sin((_e836 * 2f))))));
let _e861 = q_4[1u];
let _e864 = clamp(((_e861 * 1.5f) - 0.75f), 0f, 1f);
if (_e864 > 0f) {
phi_6866_ = (0.75f - (_e864 * (1.05f - (0.3f * _e864))));
} else {
phi_6866_ = 0.6f;
}
let _e871 = phi_6866_;
let _e872 = crP;
let _e881 = crRed;
let _e882 = crE;
let _e885 = q_4[0u];
let _e893 = crL;
let _e894 = q_4[1u];
let _e898 = given.uMic;
let _e902 = crMid;
let _e904 = q_4[1u];
let _e909 = q_4[0u];
param_119 = _e507;
param_120 = (abs(_e909) - _e871);
let _e912 = crIn_f((&param_119), (&param_120));
let _e913 = q_4[1u];
local_4 = mix(_e832, (mix(_e872, select(_e882, _e881, vec3(((_e834 - (i32(floor((f32(_e834) / f32(2i)))) * 2i)) < 1i))), vec3(smoothstep(-0.5f, 0.5f, sin(((9f * _e885) / max(_e871, 0.04f)))))) * mix((_e893 * ((0.7f - (0.4f * _e894)) + (0.35f * _e898))), (_e902 + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(step(0.5f, _e904)))), vec3((_e912 * step(_e913, 1.16f))));
continue;
} else {
break;
}
continuing {
let _e1086 = local_4;
phi_6852_ = _e1086;
phi_6851_ = (_e834 + 1i);
}
}
let _e919 = (*p_7)[1u];
let _e921 = (*at_1)[1u];
let _e923 = max((_e919 - _e921), 0f);
let _e924 = (_e923 * 2f);
let _e925 = (*p_7)[0u];
let _e926 = (*at_1)[0u];
let _e928 = (*S);
let _e931 = crS;
let _e937 = (((_e925 - _e926) + (1.9f * _e928)) + (((0.1f + (0.2f * _e931)) * _e924) * (1f + _e924)));
let _e944 = exp(((-(_e937) * _e937) / (0.0008f + ((_e923 * 0.036f) * _e924))));
let _e945 = crLo;
let _e946 = crL;
let _e948 = (*n2_);
let _e952 = (*n2_);
let _e965 = given.uTexture;
let _e972 = local;
phi_6857_ = mix(_e972, (mix(_e945, _e946, vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.75f + (0.5f * _e948))), vec3(clamp(((((smoothstep(0.2f, 0.65f, ((_e952 + (0.35f * _e944)) - 0.12f)) * _e944) * smoothstep(0f, 0.03f, _e924)) * exp((_e923 * -4.4f))) * (0.4f + (0.6f * _e965))), 0f, 1f)));
} else {
let _e974 = (*p_7)[0u];
let _e975 = (*at_1)[0u];
let _e977 = (*p_7)[1u];
let _e979 = (*at_1)[1u];
let _e983 = (*S);
let _e986 = (vec2<f32>((_e974 - _e975), (2.3f * (_e977 - _e979))) / vec2((3.4f * _e983)));
let _e989 = exp(-(dot(_e986, _e986)));
let _e990 = crM;
let _e991 = crV;
let _e992 = (*n1_);
let _e1001 = crLo;
let _e1006 = (*n1_);
let _e1012 = crL;
let _e1013 = (*n1_);
let _e1017 = given.uCue;
let _e1022 = given.uHits;
param_121 = (((length(_e986) - 1.4f) + _e1022) * 3.3333333f);
let _e1028 = crB_f((&param_121));
let _e1033 = crM;
let _e1035 = crL;
let _e1039 = (*n1_);
param_122 = 1.2f;
param_123 = 0.8f;
param_124 = ((_e534 + _e1039) - 0.5f);
let _e1042 = crU_f((&param_122), (&param_123), (&param_124));
phi_6857_ = mix(mix((mix((mix(_e990, _e991, vec3(mix(0.4f, smoothstep(0.25f, 0.75f, _e992), min((4f * _e510), 1f)))) * mix(1.15f, 0.6f, _e510)), _e1001, vec3(((0.45f * exp((_e510 * -9f))) + (0.1f * smoothstep(0.55f, 0.8f, _e1006))))) + (_e1012 * ((_e989 * ((0.16f + (0.25f * _e1013)) + (0.25f * _e1017))) + ((0.4f * _e1022) * _e1028)))), ((_e1033 * 0.6f) + ((_e1035 * _e989) * 0.1f)), vec3((0.75f * max(_e1042, smoothstep(-0.25f, 0.05f, _e559))))), (_e611 * 0.82f), vec3(_e564));
}
let _e1052 = phi_6857_;
if _e518 {
phi_6855_ = (_e564 * 0.9f);
} else {
phi_6855_ = 1f;
}
let _e1055 = phi_6855_;
let _e1056 = ride;
let _e1059 = ride[3u];
return (mix(_e1052, _e1056.xyz, vec3((_e1059 * _e1055))) + ((_e720 * _e1055) * (vec3<f32>(1f, 1f, 1f) - (_e1052 * 0.7f))));
}
fn crSeg_f(p_8: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e463 = (*a_2);
let _e464 = (*p_8);
(*p_8) = (_e464 - _e463);
let _e466 = (*a_2);
let _e467 = (*b_1);
(*b_1) = (_e467 - _e466);
let _e469 = (*p_8);
let _e470 = (*b_1);
let _e471 = (*p_8);
let _e472 = (*b_1);
let _e474 = (*b_1);
let _e475 = (*b_1);
return length((_e469 - (_e470 * clamp((dot(_e471, _e472) / dot(_e474, _e475)), 0f, 1f))));
}
fn crBox_f(q_5: ptr<function, vec2<f32>>, h_4: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
let _e463 = (*q_5);
let _e465 = (*h_4);
let _e467 = (*r_3);
(*q_5) = ((abs(_e463) - _e465) + vec2(_e467));
let _e470 = (*q_5);
let _e474 = (*q_5)[0u];
let _e476 = (*q_5)[1u];
let _e480 = (*r_3);
return ((length(max(_e470, vec2<f32>(0f, 0f))) + min(max(_e474, _e476), 0f)) - _e480);
}
fn crChair_f(lo_1: ptr<function, vec3<f32>>, ld: ptr<function, vec3<f32>>, far: ptr<function, f32>, paint: ptr<function, vec3<f32>>, glow: ptr<function, f32>) -> vec4<f32> {
var h_5: vec2<f32>;
var g: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var a_3: vec4<f32>;
var b_2: vec4<f32>;
var o: vec4<f32>;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var phi_6809_: i32;
let _e510 = crInk;
let _e511 = (*paint);
let _e513 = mix(_e510, (_e511 * 0.5f), vec3<f32>(0.45f, 0.45f, 0.45f));
let _e514 = (*paint);
let _e515 = crY;
let _e517 = mix(_e514, (vec3<f32>(1f, 0.97f, 0.9f) * _e515), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e518 = (*paint);
let _e519 = (*glow);
let _e521 = ((_e518 * _e519) * 0.5f);
let _e522 = crPx;
let _e524 = (*far);
let _e525 = ((0.9f * _e522) * _e524);
let _e527 = (*lo_1)[2u];
let _e530 = (*ld)[2u];
let _e531 = ((-0.32f - _e527) / _e530);
let _e533 = (*lo_1)[1u];
let _e536 = (*ld)[1u];
let _e537 = (-(_e533) / _e536);
let _e538 = (*ld)[2u];
let _e541 = (_e525 / max(abs(_e538), 0.12f));
let _e542 = (*ld)[1u];
let _e545 = (_e525 / max(abs(_e542), 0.12f));
let _e546 = (*lo_1);
let _e547 = (*ld);
let _e551 = ((_e546 + (_e547 * _e531)).xy - vec2<f32>(0f, 0.42f));
h_5 = _e551;
let _e552 = (*lo_1);
let _e553 = (*ld);
let _e556 = (_e552 + (_e553 * _e537)).xz;
g = _e556;
param_125 = _e551;
param_126 = vec2<f32>(0.4f, 0.42f);
param_127 = 0.16f;
let _e557 = crBox_f((&param_125), (&param_126), (&param_127));
let _e559 = h_5[1u];
param_128 = _e551;
param_129 = vec2<f32>(0.33f, 0.35f);
param_130 = 0.1f;
let _e567 = crBox_f((&param_128), (&param_129), (&param_130));
let _e569 = (*paint);
param_131 = _e541;
param_132 = (abs((_e557 + 0.03f)) - 0.02f);
let _e575 = crIn_f((&param_131), (&param_132));
let _e579 = (mix(mix((_e569 * 0.75f), _e513, vec3<f32>(0.45f, 0.45f, 0.45f)), _e517, vec3((0.7f * _e575))) + _e521);
param_133 = _e541;
param_134 = _e557;
let _e580 = crIn_f((&param_133), (&param_134));
param_135 = _e541;
param_136 = max(((abs((fract(((_e559 * 4.6f) + 0.9f)) - 0.5f)) * 0.21739131f) - 0.05f), _e567);
let _e581 = crIn_f((&param_135), (&param_136));
let _e589 = vec4<f32>(_e579.x, _e579.y, _e579.z, ((_e580 * (1f - _e581)) * step(0f, _e531)));
param_137 = _e556;
param_138 = vec2<f32>(0.42f, 0.36f);
param_139 = 0.08f;
let _e590 = crBox_f((&param_137), (&param_138), (&param_139));
let _e592 = g[1u];
param_140 = _e556;
param_141 = vec2<f32>(0.37f, 0.31f);
param_142 = 0.02f;
let _e599 = crBox_f((&param_140), (&param_141), (&param_142));
let _e601 = (*paint);
let _e602 = (*ld)[1u];
param_143 = _e545;
param_144 = (abs((_e590 + 0.02f)) - 0.02f);
let _e610 = crIn_f((&param_143), (&param_144));
let _e614 = (mix(mix(_e513, _e601, vec3(select(0.6f, 0.1f, (_e602 > 0f)))), _e517, vec3((0.6f * _e610))) + _e521);
param_145 = _e545;
param_146 = _e590;
let _e615 = crIn_f((&param_145), (&param_146));
param_147 = _e545;
param_148 = max(((abs((fract((_e592 * 7f)) - 0.5f)) * 0.14285715f) - 0.026f), _e599);
let _e616 = crIn_f((&param_147), (&param_148));
let _e624 = vec4<f32>(_e614.x, _e614.y, _e614.z, ((_e615 * (1f - _e616)) * step(0f, _e537)));
let _e626 = vec4((_e531 > _e537));
let _e627 = select(_e624, _e589, _e626);
a_3 = _e627;
let _e628 = select(_e589, _e624, _e626);
b_2 = _e628;
let _e635 = a_3[3u];
o = (vec4<f32>(_e627.x, _e627.y, _e627.z, 1f) * _e635);
phi_6809_ = 0i;
loop {
let _e638 = phi_6809_;
if (_e638 < 2i) {
let _e644 = (*lo_1)[0u];
let _e647 = (*ld)[0u];
let _e648 = ((((f32(_e638) * 0.8f) - 0.4f) - _e644) / _e647);
let _e649 = (*ld)[0u];
let _e652 = (_e525 / max(abs(_e649), 0.2f));
let _e653 = (*lo_1);
let _e654 = (*ld);
let _e657 = (_e653 + (_e654 * _e648)).zy;
param_149 = _e657;
param_150 = vec2<f32>(-0.32f, 0.42f);
param_151 = vec2<f32>(0.34f, 0.36f);
let _e658 = crSeg_f((&param_149), (&param_150), (&param_151));
param_152 = _e657;
param_153 = vec2<f32>(0.34f, 0.36f);
param_154 = vec2<f32>(0.32f, 0f);
let _e659 = crSeg_f((&param_152), (&param_153), (&param_154));
param_155 = _e657;
param_156 = vec2<f32>(-0.32f, 0.45f);
param_157 = vec2<f32>(0f, 1.25f);
let _e662 = crSeg_f((&param_155), (&param_156), (&param_157));
param_158 = _e657;
param_159 = vec2<f32>(0.34f, 0.36f);
param_160 = vec2<f32>(0f, 1.25f);
let _e663 = crSeg_f((&param_158), (&param_159), (&param_160));
let _e666 = o;
let _e667 = mix(_e513, _e517, vec3<f32>(0.15f, 0.15f, 0.15f));
param_161 = _e652;
param_162 = (min(_e658, _e659) - 0.034f);
let _e672 = crIn_f((&param_161), (&param_162));
param_163 = _e652;
param_164 = (min(_e662, _e663) - 0.012f);
let _e673 = crIn_f((&param_163), (&param_164));
o = mix(_e666, vec4<f32>(_e667.x, _e667.y, _e667.z, 1f), vec4((max(_e672, (_e673 * min(1f, (0.03f / _e652)))) * step(0f, _e648))));
continue;
} else {
break;
}
continuing {
phi_6809_ = (_e638 + 1i);
}
}
let _e683 = o;
let _e690 = b_2[3u];
let _e692 = mix(_e683, vec4<f32>(_e628.x, _e628.y, _e628.z, 1f), vec4(_e690));
o = _e692;
let _e694 = crH;
let _e696 = o[3u];
let _e698 = (*far);
let _e702 = mix(_e692.xyz, (_e694 * _e696), vec3((smoothstep(4f, 22f, _e698) * 0.6f)));
let _e703 = o[3u];
return vec4<f32>(_e702.x, _e702.y, _e702.z, _e703);
}
fn crMine_f(er: ptr<function, vec2<f32>>) -> f32 {
let _e461 = (*er);
return clamp(((5f * dot(_e461, vec2<f32>(-0.87f, -0.49f))) - 4f), 0f, 1f);
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e461 = (*a_4);
let _e462 = cos(_e461);
let _e463 = (*a_4);
let _e464 = sin(_e463);
return mat2x2<f32>(vec2<f32>(_e462, -(_e464)), vec2<f32>(_e464, _e462));
}
fn crOne_f(j: ptr<function, i32>) {
var param_165: f32;
var param_166: vec2<f32>;
var phi_6810_: i32;
let _e463 = (*j);
if ((_e463 - (i32(floor((f32(_e463) / f32(2i)))) * 2i)) == 0i) {
let _e472 = (*j);
phi_6810_ = ((_e472 / 2i) + 1i);
} else {
let _e475 = (*j);
phi_6810_ = (_e475 / -2i);
}
let _e479 = phi_6810_;
let _e480 = f32(_e479);
let _e481 = crFr;
let _e482 = (_e480 - _e481);
param_165 = (_e482 * 0.2617994f);
let _e485 = rot_f((&param_165));
let _e486 = crK;
crEr = (_e485 * _e486);
let _e488 = crQ;
let _e490 = ((_e488 + _e480) + 24f);
crId = (_e490 - (floor((_e490 / 24f)) * 24f));
let _e495 = (*j);
crZ = (_e495 / 12i);
let _e498 = given.uPhrase;
let _e501 = crId;
let _e504 = crC;
let _e509 = crEr;
param_166 = _e509;
let _e510 = crMine_f((&param_166));
let _e513 = given.uHits;
let _e519 = (((0.015f + (0.09f * _e498)) * sin(((_e501 * 0.7853982f) - (_e504 * 0.8f)))) + (((_e510 * 0.35f) * _e513) * sin((7.8539815f * (1f - _e513)))));
let _e520 = crSn;
let _e521 = crCs;
crSi = (_e520 + (_e521 * _e519));
let _e524 = crCs;
let _e525 = crSn;
crCo = (_e524 - (_e525 * _e519));
return;
}
fn crNext_f(bits: ptr<function, i32>) -> i32 {
let _e461 = (*bits);
let _e462 = (*bits);
let _e464 = (_e461 & -(_e462));
let _e465 = (*bits);
(*bits) = (_e465 - _e464);
return i32((log2(f32(max(_e464, 1i))) + 0.5f));
}
fn crRing_f(col_2: ptr<function, vec3<f32>>, mast: ptr<function, vec4<f32>>, board: ptr<function, vec4<f32>>) -> vec3<f32> {
var A: vec3<f32>;
var param_167: f32;
var param_168: f32;
var lay: array<vec4<f32>, 2>;
var param_169: i32;
var param_170: i32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: i32;
var param_175: i32;
var param_176: f32;
var param_177: f32;
var c_9: vec4<f32>;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: f32;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: f32;
var phi_6829_: vec2<f32>;
var phi_6814_: i32;
var phi_6811_: i32;
var phi_6830_: i32;
var phi_6836_: i32;
var phi_6816_: i32;
var phi_6813_: i32;
var phi_6812_: i32;
var phi_2971_: bool;
var phi_6828_: i32;
var phi_6827_: i32;
var phi_6826_: i32;
var phi_6825_: i32;
var phi_6824_: i32;
var local_5: vec2<f32>;
var local_6: i32;
var local_7: i32;
var local_8: i32;
var local_9: i32;
var local_10: i32;
let _e484 = crRad;
let _e485 = (_e484 - 0.25f);
let _e486 = crA;
crFr = (_e486 * 3.8197184f);
let _e489 = crFr;
crQ = floor(_e489);
let _e491 = crQ;
let _e492 = crFr;
crFr = (_e492 - _e491);
let _e494 = crRo;
crK = -(normalize(_e494.xz));
let _e498 = crRo;
let _e499 = (vec3<f32>(0f, -0.1f, 0f) - _e498);
A = _e499;
let _e500 = crRd;
let _e502 = cross(_e499, _e500).xz;
let _e503 = crSn;
let _e505 = crCs;
let _e508 = crRd[2u];
let _e511 = crRd[0u];
let _e515 = crFr;
let _e516 = (-11f - _e515);
param_167 = (_e516 * 0.2617994f);
let _e519 = rot_f((&param_167));
let _e520 = crK;
let _e522 = crRd[0u];
let _e524 = A[2u];
let _e526 = crRd[2u];
let _e528 = A[0u];
let _e530 = ((_e522 * _e524) - (_e526 * _e528));
let _e531 = crRd;
let _e533 = crLen;
let _e535 = given.uPhrase;
let _e539 = given.uHits;
let _e543 = (0.7f + (_e533 * ((0.02f + (0.1f * _e535)) + (0.2f * _e539))));
param_168 = 0.2617994f;
let _e544 = rot_f((&param_168));
phi_6829_ = (_e519 * _e520);
phi_6814_ = 0i;
phi_6811_ = -11i;
loop {
let _e546 = phi_6829_;
let _e548 = phi_6814_;
let _e550 = phi_6811_;
local_8 = _e548;
if (_e550 < 13i) {
let _e553 = crCs;
let _e555 = (dot(_e546, ((_e502 * _e503) - (vec2<f32>(-(_e508), _e511) * (_e505 * _e485)))) - (_e553 * _e530));
let _e556 = crSn;
let _e557 = crRd;
let _e561 = crCs;
let _e563 = crRd[1u];
let _e565 = ((_e556 * dot(_e546, _e557.xz)) - (_e561 * _e563));
phi_6836_ = _e548;
if ((_e555 * _e555) < ((_e543 * _e543) * (1f - (_e565 * _e565)))) {
if (_e550 > 0i) {
phi_6830_ = ((2i * _e550) - 2i);
} else {
phi_6830_ = (1i - (2i * _e550));
}
let _e578 = phi_6830_;
phi_6836_ = (_e548 | (1i << u32(_e578)));
}
let _e583 = phi_6836_;
local_5 = (_e544 * _e546);
local_6 = _e583;
continue;
} else {
break;
}
continuing {
let _e872 = local_5;
phi_6829_ = _e872;
let _e875 = local_6;
phi_6814_ = _e875;
phi_6811_ = (_e550 + 1i);
}
}
let _e586 = (*col_2);
lay = array<vec4<f32>, 2>(vec4<f32>(_e586.x, _e586.y, _e586.z, 1f), vec4<f32>(0f, 0f, 0f, 0f));
phi_6816_ = 0i;
let _e884 = local_8;
phi_6813_ = _e884;
phi_6812_ = 0i;
loop {
let _e593 = phi_6816_;
let _e595 = phi_6813_;
let _e597 = phi_6812_;
phi_6826_ = _e593;
if (_e597 < 24i) {
param_169 = _e595;
let _e600 = crNext_f((&param_169));
let _e601 = param_169;
param_170 = _e600;
crOne_f((&param_170));
let _e602 = crRd[0u];
let _e604 = crEr[1u];
let _e606 = crRd[2u];
let _e608 = crEr[0u];
let _e610 = ((_e602 * _e604) - (_e606 * _e608));
let _e611 = crEr;
let _e612 = crRd;
let _e614 = dot(_e611, _e612.xz);
let _e615 = crSi;
let _e617 = crCo;
let _e619 = crRd[1u];
let _e621 = ((_e615 * _e614) - (_e617 * _e619));
let _e624 = max((1f - (_e621 * _e621)), 0.001f);
let _e625 = crEr;
let _e627 = dot(_e625, _e499.xz);
let _e629 = ((_e485 * _e614) + dot(_e499, _e531));
let _e630 = crSi;
let _e633 = crCo;
let _e635 = A[1u];
let _e637 = ((_e630 * (_e485 + _e627)) - (_e633 * _e635));
let _e640 = (((_e621 * _e629) - _e637) / _e624);
let _e642 = (_e629 + (_e621 * _e640));
let _e643 = crSi;
let _e644 = crEr;
let _e647 = crCo;
let _e653 = sqrt(_e624);
let _e654 = (abs(((_e643 * dot(_e644, _e502)) - (_e647 * ((_e485 * _e610) + _e530)))) / _e653);
let _e655 = crPx;
let _e657 = (_e655 * max(_e642, 0.1f));
let _e658 = crLen;
let _e659 = (_e658 - 0.4f);
let _e661 = (_e629 + (_e621 * _e659));
local_9 = _e601;
phi_6827_ = _e593;
if ((_e595 != 0i) && (_e642 > 0f)) {
let _e664 = (_e654 < 0.7f);
phi_2971_ = _e664;
if _e664 {
phi_2971_ = (((((_e485 * (_e485 + (2f * _e627))) + dot(_e499, _e499)) + (_e659 * ((2f * _e637) + _e659))) - (_e661 * _e661)) < 1.2f);
}
let _e678 = phi_2971_;
phi_6828_ = _e593;
if _e678 {
phi_6828_ = (_e593 | (1i << u32(_e600)));
}
let _e683 = phi_6828_;
param_171 = _e657;
param_172 = (abs((_e654 - ((abs(_e610) / _e653) * 0.4f))) - 0.022f);
let _e690 = crIn_f((&param_171), (&param_172));
let _e695 = crId;
param_173 = _e695;
let _e696 = crOn_f((&param_173));
let _e700 = crLen;
let _e704 = crZ;
let _e705 = crZ;
let _e707 = lay[_e705];
let _e708 = crInk;
let _e709 = crP;
let _e710 = crY;
let _e713 = crH;
let _e717 = mix(mix(_e708, (_e709 * _e710), vec3<f32>(0.15f, 0.15f, 0.15f)), _e713, vec3((smoothstep(4f, 18f, _e642) * 0.6f)));
lay[_e704] = mix(_e707, vec4<f32>(_e717.x, _e717.y, _e717.z, 1f), vec4((((((0.9f * _e690) * min(1f, (0.044f / _e657))) * _e696) * step(0f, _e640)) * step(_e640, (_e700 - 1.25f)))));
phi_6827_ = _e683;
}
let _e726 = phi_6827_;
local_7 = _e726;
if (_e601 == 0i) {
phi_6826_ = _e726;
break;
}
continue;
} else {
break;
}
continuing {
let _e881 = local_7;
phi_6816_ = _e881;
let _e886 = local_9;
phi_6813_ = _e886;
phi_6812_ = (_e597 + 1i);
}
}
let _e730 = phi_6826_;
phi_6825_ = _e730;
phi_6824_ = 0i;
loop {
let _e732 = phi_6825_;
let _e734 = phi_6824_;
if (_e734 < 10i) {
param_174 = _e732;
let _e738 = crNext_f((&param_174));
let _e739 = param_174;
param_175 = _e738;
crOne_f((&param_175));
let _e740 = crId;
param_176 = _e740;
let _e741 = crKind_f((&param_176));
let _e743 = crEr[0u];
let _e744 = crSi;
let _e746 = crCo;
let _e749 = crEr[1u];
let _e750 = crSi;
let _e753 = normalize(vec3<f32>((_e743 * _e744), -(_e746), (_e749 * _e750)));
let _e754 = crEr[0u];
let _e755 = crEr[1u];
let _e759 = crLen;
let _e761 = (((vec3<f32>(_e754, 0f, _e755) * _e485) + _e499) + (_e753 * _e759));
let _e762 = crEr[1u];
let _e763 = crEr[0u];
let _e765 = vec3<f32>(_e762, 0f, -(_e763));
let _e768 = crId;
let _e770 = crC;
let _e776 = normalize((cross(_e753, _e765) + ((_e765 * 0.1f) * cos(((_e768 * 2.7f) + (_e770 * 0.37f))))));
let _e777 = cross(_e776, _e753);
let _e778 = crRd;
let _e780 = crRd;
let _e783 = crRd;
let _e785 = vec3<f32>(dot(_e778, _e776), -(dot(_e780, _e753)), dot(_e783, _e777));
let _e789 = crRed;
let _e790 = crE;
let _e791 = crId;
let _e798 = crId;
param_177 = _e798;
let _e799 = crDye_f((&param_177));
let _e807 = crY;
let _e815 = crRd;
let _e819 = given.uEnergy;
let _e823 = crEr;
param_178 = _e823;
let _e824 = crMine_f((&param_178));
param_179 = -(vec3<f32>(dot(_e761, _e776), -(dot(_e761, _e753)), dot(_e761, _e777)));
param_180 = select(_e785, vec3<f32>(0.001f, 0.001f, 0.001f), (abs(_e785) < vec3<f32>(0.001f, 0.001f, 0.001f)));
param_181 = max(dot(_e761, _e815), 0.1f);
param_182 = (mix(mix(_e789, _e790, vec3((_e791 - (floor((_e791 / 2f)) * 2f)))), (_e799 * (0.45f + (0.25f * _e741))), vec3((0.25f + (0.6f * _e741)))) * _e807);
param_183 = ((_e741 * (0.3f + (0.6f * _e819))) + ((_e824 * _e539) * 0.8f));
let _e828 = crChair_f((&param_179), (&param_180), (&param_181), (&param_182), (&param_183));
let _e830 = crId;
param_184 = _e830;
let _e831 = crOn_f((&param_184));
let _e832 = ((_e828 * select(1f, 0f, (_e732 == 0i))) * _e831);
c_9 = _e832;
let _e833 = crZ;
let _e834 = crZ;
let _e836 = lay[_e834];
let _e838 = c_9[3u];
lay[_e833] = ((_e836 * (1f - _e838)) + _e832);
local_10 = _e739;
if (_e739 == 0i) {
break;
}
continue;
} else {
break;
}
continuing {
let _e894 = local_10;
phi_6825_ = _e894;
phi_6824_ = (_e734 + 1i);
}
}
let _e846 = lay[0i];
let _e848 = (*mast);
let _e851 = (*mast)[3u];
let _e854 = (*board);
let _e857 = (*board)[3u];
(*col_2) = mix(mix(_e846.xyz, _e848.xyz, vec3(_e851)), _e854.xyz, vec3(_e857));
let _e860 = (*col_2);
let _e863 = lay[1i][3u];
let _e867 = lay[1i];
return ((_e860 * (1f - _e863)) + _e867.xyz);
}
fn crCone_f(r_4: ptr<function, f32>, k_2: ptr<function, f32>) -> vec2<f32> {
var phi_1246_: bool;
var phi_6802_: vec2<f32>;
let _e462 = (*r_4);
let _e463 = (*k_2);
let _e465 = crRo[1u];
let _e467 = (_e462 + (_e463 * _e465));
let _e468 = (*k_2);
let _e470 = crRd[1u];
let _e471 = (_e468 * _e470);
let _e472 = crRd;
let _e474 = crRd;
let _e478 = (dot(_e472.xz, _e474.xz) - (_e471 * _e471));
let _e479 = crRo;
let _e481 = crRd;
let _e485 = (dot(_e479.xz, _e481.xz) - (_e467 * _e471));
let _e487 = crRo;
let _e489 = crRo;
let _e495 = ((_e485 * _e485) - (_e478 * (dot(_e487.xz, _e489.xz) - (_e467 * _e467))));
let _e496 = (_e495 < 0f);
phi_1246_ = _e496;
if !(_e496) {
phi_1246_ = (abs(_e478) < 0.0001f);
}
let _e501 = phi_1246_;
if _e501 {
phi_6802_ = vec2<f32>(-1f, -1f);
} else {
phi_6802_ = ((vec2(-(_e485)) + ((vec2<f32>(-1f, 1f) * sqrt(_e495)) * sign(_e478))) / vec2(_e478));
}
let _e512 = phi_6802_;
return _e512;
}
fn crMast_f() -> vec4<f32> {
var o_1: vec4<f32>;
var t: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var h_6: vec3<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var phi_6805_: i32;
var phi_6808_: vec3<f32>;
var phi_6807_: f32;
o_1 = vec4<f32>(0f, 0f, 0f, 0f);
param_185 = 0.5f;
param_186 = 0f;
let _e482 = crCone_f((&param_185), (&param_186));
param_187 = 1.15f;
param_188 = 0.12f;
let _e484 = crCone_f((&param_187), (&param_188));
t = vec2<f32>(_e482.x, _e484.x);
phi_6805_ = 0i;
loop {
let _e488 = phi_6805_;
if (_e488 < 2i) {
let _e490 = crRo;
let _e491 = crRd;
let _e493 = t[_e488];
h_6 = (_e490 + (_e491 * _e493));
let _e497 = h_6[0u];
let _e499 = h_6[2u];
let _e502 = crPx;
let _e503 = t[_e488];
let _e505 = (_e502 * abs(_e503));
let _e506 = h_6[0u];
let _e507 = h_6[2u];
let _e508 = atan2(_e506, _e507);
let _e509 = crSun;
let _e510 = dot(normalize(vec3<f32>(_e497, 0.0001f, _e499)), _e509);
let _e511 = crA;
let _e512 = (_e508 + _e511);
if (_e488 == 0i) {
let _e516 = crP;
let _e517 = crRed;
let _e522 = h_6[1u];
let _e533 = h_6[1u];
let _e536 = crA;
param_189 = _e505;
let _e546 = h_6[1u];
param_190 = _e546;
let _e547 = crIn_f((&param_189), (&param_190));
let _e548 = crRo;
let _e550 = crRd;
let _e561 = crRd;
param_191 = _e505;
param_192 = (((abs(determinant(mat2x2<f32>(vec2<f32>(_e548.x, _e548.z), vec2<f32>(_e550.x, _e550.z)))) / length(_e561.xz)) - 0.5f) + _e505);
let _e567 = crIn_f((&param_191), (&param_192));
phi_6808_ = (mix(_e516, _e517, vec3(smoothstep(-(_e505), _e505, (abs((fract(((_e508 * 0.4774648f) + (_e522 * 0.16f))) - 0.5f)) - 0.25f)))) * (1f - ((0.4f * smoothstep(0.1f, 0.55f, sin((((_e508 * 2f) + (_e533 * 0.9f)) - (_e536 * 12f))))) * smoothstep(-0.1f, 0.4f, _e510))));
phi_6807_ = (_e547 * _e567);
} else {
let _e572 = crE;
let _e573 = crRed;
let _e576 = crG;
let _e577 = fract((_e512 * 1.5915494f));
param_193 = _e505;
param_194 = (0.31f - (0.7f * abs((_e577 - 0.5f))));
let _e582 = crIn_f((&param_193), (&param_194));
let _e585 = crH;
let _e590 = h_6[1u];
param_195 = vec2<f32>(((_e577 * 0.7f) - 0.35f), (_e590 + 0.75f));
param_196 = vec2<f32>(0.2f, 0.5f);
param_197 = 0.18f;
let _e593 = crBox_f((&param_195), (&param_196), (&param_197));
param_198 = _e505;
param_199 = _e593;
let _e594 = crIn_f((&param_198), (&param_199));
let _e597 = crG;
let _e598 = h_6[1u];
param_200 = _e505;
param_201 = (abs((abs((_e598 + 0.8f)) - 0.75f)) - 0.07f);
let _e604 = crIn_f((&param_200), (&param_201));
let _e607 = h_6[1u];
param_202 = _e505;
param_203 = (-1.6f - _e607);
let _e609 = crIn_f((&param_202), (&param_203));
let _e610 = h_6[1u];
phi_6808_ = mix(mix(mix(select(_e573, _e572, vec3((fract((_e512 * 0.7957747f)) < 0.5f))), _e576, vec3(_e582)), (_e585 * 0.8f), vec3(_e594)), _e597, vec3(_e604));
phi_6807_ = (_e609 * step(_e610, 0.05f));
}
let _e614 = phi_6808_;
let _e616 = phi_6807_;
let _e617 = t[_e488];
let _e619 = (_e616 * step(0f, _e617));
let _e620 = o_1;
let _e625 = crY;
let _e628 = mix(_e620.xyz, ((_e614 * mix(0.42f, 1.05f, smoothstep(-0.35f, 0.7f, _e510))) * _e625), vec3(_e619));
let _e630 = o_1[3u];
o_1 = vec4<f32>(_e628.x, _e628.y, _e628.z, max(_e630, _e619));
continue;
} else {
break;
}
continuing {
phi_6805_ = (_e488 + 1i);
}
}
let _e637 = o_1;
return _e637;
}
fn crEdge_f(t_1: ptr<function, f32>, front: ptr<function, bool>) -> vec4<f32> {
var h_7: vec3<f32>;
var q_6: vec2<f32>;
var hem: vec4<f32>;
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
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: f32;
var param_217: f32;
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
var phi_6803_: f32;
var phi_6804_: f32;
let _e491 = crRo;
let _e492 = crRd;
let _e493 = (*t_1);
let _e495 = (_e491 + (_e492 * _e493));
h_7 = _e495;
let _e497 = h_7[0u];
let _e502 = h_7[2u];
let _e504 = normalize(vec3<f32>(_e497, (-0.45f * length(_e495.xz)), _e502));
let _e505 = h_7[0u];
let _e506 = h_7[2u];
let _e508 = crA;
let _e509 = (atan2(_e505, _e506) + _e508);
let _e511 = (_e509 * 2.546479f);
let _e512 = floor(_e511);
let _e514 = ((_e511 - _e512) - 0.5f);
let _e516 = h_7[1u];
let _e517 = crPx;
let _e519 = (*t_1);
let _e520 = ((0.8f * _e517) * _e519);
let _e524 = (_e512 - (floor((_e512 / 16f)) * 16f));
let _e528 = given.uBands[i32(_e524)];
let _e529 = crSun;
let _e530 = dot(_e504, _e529);
let _e532 = mix(0.55f, 1.08f, smoothstep(-0.8f, 0.5f, _e530));
let _e535 = (fract((_e509 * 5.092958f)) - 0.5f);
let _e542 = (-0.2f - (0.26f * sqrt(max((1f - ((4f * _e535) * _e535)), 0f))));
let _e545 = vec2<f32>((_e514 * 1.35f), (_e516 - 0.5f));
q_6 = _e545;
let _e548 = crP;
let _e549 = crRed;
let _e552 = crG;
param_204 = _e520;
param_205 = (abs(((_e516 - _e542) - 0.04f)) - 0.022f);
let _e557 = crIn_f((&param_204), (&param_205));
let _e560 = (*front);
if _e560 {
phi_6803_ = _e532;
} else {
phi_6803_ = (0.77f + (0.15f * _e530));
}
let _e564 = phi_6803_;
let _e565 = (mix(select(_e549, _e548, vec3((fract(_e511) < 0.5f))), _e552, vec3(_e557)) * _e564);
param_206 = _e520;
param_207 = (_e542 - _e516);
let _e567 = crIn_f((&param_206), (&param_207));
param_208 = _e520;
param_209 = (_e516 - 0.02f);
let _e569 = crIn_f((&param_208), (&param_209));
let _e574 = vec4<f32>(_e565.x, _e565.y, _e565.z, (_e567 * _e569));
hem = _e574;
let _e575 = (*front);
if _e575 {
param_210 = _e520;
param_211 = ((_e516 - 1.02f) - (0.42f * sqrt(max((1f - ((4f * _e514) * _e514)), 0f))));
let _e584 = crIn_f((&param_210), (&param_211));
param_212 = _e520;
param_213 = -(_e516);
let _e586 = crIn_f((&param_212), (&param_213));
phi_6804_ = (_e584 * _e586);
} else {
phi_6804_ = 0f;
}
let _e589 = phi_6804_;
let _e593 = crRed;
let _e594 = crE;
let _e597 = crP;
param_214 = _e545;
param_215 = vec2<f32>(0.55f, 0.4f);
param_216 = 0.08f;
let _e598 = crBox_f((&param_214), (&param_215), (&param_216));
param_217 = _e520;
param_218 = _e598;
let _e599 = crIn_f((&param_217), (&param_218));
let _e603 = length((_e545 * vec2<f32>(3.3333333f, 2.7777777f)));
let _e605 = crC;
let _e611 = (0.5f + (0.5f * sin(((_e605 * 0.35f) + (_e524 * 2.4f)))));
let _e612 = crRd;
let _e620 = crW;
let _e623 = crY;
let _e625 = crH;
let _e627 = q_6[0u];
let _e631 = q_6[1u];
let _e640 = given.uHits;
let _e642 = q_6[0u];
let _e644 = q_6[1u];
param_219 = 0.35f;
param_220 = 0f;
param_221 = abs(((((_e642 * 0.8f) + (_e644 * 0.5f)) - 0.2f) + (0.4f * _e611)));
let _e651 = crU_f((&param_219), (&param_220), (&param_221));
let _e655 = (_e516 - 1f);
let _e662 = q_6[0u];
let _e678 = (length(vec2<f32>(((fract((_e509 * 12.732395f)) - 0.5f) * 0.27f), _e655)) - 0.035f);
let _e679 = crG;
let _e680 = (_e520 * 3f);
param_222 = _e680;
param_223 = (_e603 - 1.16f);
let _e682 = crIn_f((&param_222), (&param_223));
param_224 = _e520;
param_225 = min(min((abs(_e655) - 0.05f), (abs((_e516 - 0.03f)) - 0.04f)), min((0.64f - abs(_e662)), (abs((length((_e545 - vec2<f32>(0f, 0.5f))) - 0.3f)) - 0.04f)));
let _e683 = crIn_f((&param_224), (&param_225));
param_226 = _e680;
param_227 = (_e603 - 1f);
let _e688 = crIn_f((&param_226), (&param_227));
param_228 = _e520;
param_229 = _e678;
let _e691 = crIn_f((&param_228), (&param_229));
let _e692 = (0.6f * _e528);
let _e694 = crN;
let _e698 = given.uCue;
let _e701 = given.uKeys;
let _e710 = given.uEnergy;
let _e715 = crN;
let _e722 = max(_e678, 0f);
let _e731 = crY;
let _e734 = (mix(_e574.xyz, ((mix(mix((mix(mix(select(_e594, _e593, vec3((fract((_e512 * 0.5f)) < 0.25f))), _e597, vec3(_e599)), _e679, vec3(max(_e682, _e683))) * _e532), (mix((mix(vec3<f32>(0.42f, 0.5f, 0.36f), vec3<f32>(0.9f, 0.9f, 0.9f), vec3(_e620)) * _e623), _e625, vec3(smoothstep(-0.25f, 0.1f, ((reflect(_e612, normalize((_e504 + (sin((vec3<f32>(2.3f, 4.1f, 3.7f) * _e524)) * 0.14f)))).y + (0.25f * _e627)) - (0.2f * _e631))))) + vec3(((((0.35f * _e611) * _e611) + _e640) * _e651))), vec3(_e688)), vec3<f32>(1f, 0.95f, 0.78f), vec3((_e691 * clamp(((((0.4f + _e692) + (0.6f * _e694)) + _e698) + (0.6f * _e701)), 0f, 1f)))) * (1f + ((0.15f * _e528) * _e710))) + ((vec3<f32>(0.6f, 0.45f, 0.24f) * ((((_e692 * _e710) + (0.3f * _e715)) + _e698) + (0.5f * _e640))) * exp((_e722 * -9f)))), vec3(_e589)) * (0.5f + (0.5f * _e731)));
let _e736 = hem[3u];
return vec4<f32>(_e734.x, _e734.y, _e734.z, max(_e589, _e736));
}
fn crRoof_f(col_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var w: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
let _e475 = crRo[1u];
let _e478 = crRd[1u];
let _e480 = (-(_e475) / max(_e478, 0.02f));
let _e481 = crRo;
let _e483 = crRd;
let _e486 = (_e481.xz + (_e483.xz * _e480));
w = _e486;
let _e488 = crRad;
let _e489 = (length(_e486) / _e488);
let _e490 = crPx;
let _e492 = crRd[1u];
let _e494 = ((_e490 * _e480) / max(_e492, 0.2f));
let _e496 = w[0u];
let _e498 = w[1u];
let _e500 = crA;
let _e503 = fract(((atan2(_e496, _e498) + _e500) * 0.15915494f));
let _e506 = crRad;
let _e507 = ((_e489 * 6.2831855f) * _e506);
let _e508 = (_e507 * 0.041666668f);
let _e513 = ((0.5f - abs((fract((_e503 * 24f)) - 0.5f))) * _e508);
let _e514 = crP;
let _e515 = crRed;
let _e526 = w[0u];
let _e528 = crRad;
param_230 = (_e507 * 0.020833334f);
param_231 = 0f;
param_232 = _e513;
let _e533 = crU_f((&param_230), (&param_231), (&param_232));
param_233 = ((mix(_e514, _e515, vec3(smoothstep(-(_e494), _e494, ((abs((fract((_e503 * 12f)) - 0.5f)) - 0.25f) * _e508)))) * (0.74f - ((0.18f * _e526) / _e528))) * (1f - (0.16f * _e533)));
param_234 = _e503;
param_235 = _e489;
let _e537 = crMap_f((&param_233), (&param_234), (&param_235));
let _e538 = crInk;
let _e544 = crRad;
param_236 = _e494;
param_237 = min((_e513 - 0.03f), ((abs((_e489 - 0.6f)) - 0.006f) * _e544));
let _e547 = crIn_f((&param_236), (&param_237));
let _e551 = crG;
let _e556 = crRad;
param_238 = _e494;
param_239 = ((abs((_e489 - 0.96f)) - 0.03f) * _e556);
let _e558 = crIn_f((&param_238), (&param_239));
let _e561 = (*col_3);
let _e562 = crY;
let _e567 = crRad;
param_240 = _e494;
param_241 = ((_e489 - 1f) * _e567);
let _e569 = crIn_f((&param_240), (&param_241));
let _e570 = crRd[1u];
return mix(_e561, (mix(mix(_e537, (_e538 * 1.5f), vec3((0.9f * _e547))), (_e551 * 0.8f), vec3(_e558)) * (0.5f + (0.5f * _e562))), vec3((_e569 * step(0.02f, _e570))));
}
fn crFlags_f(col_4: ptr<function, vec3<f32>>, p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
let _e468 = (*p_9)[0u];
let _e469 = (_e468 + 1.3f);
let _e470 = (_e469 * 0.5208334f);
let _e476 = (_e469 * 12.500001f);
let _e477 = floor(_e476);
let _e479 = (*p_9)[1u];
let _e481 = ((((-0.02f - (_e469 * 0.2604167f)) + ((_e469 * 0.15625001f) * _e470)) - _e479) * 12.5f);
let _e484 = given.uRes[1u];
let _e485 = (15f / _e484);
let _e489 = given.uTexture;
let _e493 = crC;
let _e499 = (((_e476 - _e477) - 0.5f) + (((0.12f * (0.4f + _e489)) * _e481) * sin(((_e493 * 1.1f) + (_e477 * 1.7f)))));
let _e503 = crG;
let _e504 = crRed;
param_242 = _e477;
let _e507 = crDye_f((&param_242));
let _e514 = crC;
let _e520 = crY;
let _e522 = (*col_4);
param_243 = _e485;
param_244 = (abs(_e499) - (0.42f * (1f - _e481)));
let _e527 = crIn_f((&param_243), (&param_244));
param_245 = _e485;
param_246 = (-0.02f - _e481);
let _e529 = crIn_f((&param_245), (&param_246));
return mix(_e522, ((mix(select(_e504, _e503, vec3((fract((_e477 * 0.5f)) < 0.25f))), (_e507 * 0.9f), vec3((0.15f + (0.6f * _e489)))) * (0.82f + (0.18f * sin(((_e499 * 7f) + _e514))))) * _e520), vec3(((_e527 * _e529) * step(_e470, 1f))));
}
fn crSky_f(rd: ptr<function, vec3<f32>>, n_1: ptr<function, f32>, m_1: ptr<function, f32>) -> vec3<f32> {
let _e463 = (*rd);
let _e464 = crSun;
let _e466 = max(dot(_e463, _e464), 0f);
let _e467 = (*n_1);
let _e470 = (*rd)[1u];
let _e473 = crHi;
let _e474 = crHi;
let _e477 = crW;
let _e479 = mix(_e473, ((_e474 * 0.35f) + vec3<f32>(0.42f, 0.42f, 0.42f)), vec3(_e477));
let _e480 = crLo;
let _e481 = crLo;
let _e484 = crW;
let _e486 = mix(_e480, ((_e481 * 0.3f) + vec3<f32>(0.57f, 0.57f, 0.57f)), vec3(_e484));
let _e488 = ((_e486 * 0.45f) + vec3<f32>(0.58f, 0.56f, 0.5f));
crH = mix(_e486, _e479, vec3<f32>(0.2f, 0.2f, 0.2f));
let _e490 = (*rd)[1u];
let _e495 = crS;
let _e499 = (*m_1);
let _e501 = crS;
let _e507 = crS;
let _e513 = pow(_e466, 6f);
let _e515 = pow(_e466, 60f);
let _e519 = crS;
let _e523 = crW;
let _e524 = crN;
return mix(mix(mix(_e486, _e479, vec3(smoothstep(0.15f, 0.95f, _e490))), mix(mix(_e488, _e486, vec3<f32>(0.35f, 0.35f, 0.35f)), (_e479 * (1f - (0.2f * _e495))), vec3((smoothstep(0.3f, 0.75f, _e499) * (0.35f + (0.65f * _e501))))), vec3(((smoothstep(0.4f, 0.72f, _e467) * smoothstep(0f, 0.3f, _e470)) * (0.6f + (0.35f * _e507))))), _e488, vec3((((0.4f * (_e513 + _e515)) * (1f - (0.8f * _e519))) * (1f - (0.6f * max(_e523, _e524))))));
}
fn crUnder_f(p_10: ptr<function, vec2<f32>>, rd_1: ptr<function, vec3<f32>>, n1_1: ptr<function, f32>, n2_1: ptr<function, f32>) -> vec3<f32> {
var param_247: vec3<f32>;
var param_248: f32;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: vec2<f32>;
var param_256: vec3<f32>;
var t_2: vec2<f32>;
var param_257: f32;
var param_258: f32;
var board_1: vec4<f32>;
var param_259: f32;
var param_260: bool;
var param_261: vec3<f32>;
var param_262: vec4<f32>;
var param_263: vec4<f32>;
var phi_6839_: vec3<f32>;
var phi_6840_: f32;
var phi_6842_: vec3<f32>;
let _e483 = (*rd_1);
param_247 = _e483;
let _e484 = (*n1_1);
param_248 = _e484;
let _e485 = (*n2_1);
param_249 = _e485;
let _e486 = crSky_f((&param_247), (&param_248), (&param_249));
let _e489 = given.uOwn[7i];
phi_6839_ = _e486;
if (_e489 != 0f) {
let _e492 = (*p_10)[1u];
let _e496 = given.uOwn[6i];
param_250 = _e486;
let _e500 = (*p_10);
param_251 = _e500;
param_252 = ((_e492 + 0.53f) + (0.8f * max(_e496, 0f)));
param_253 = 1.5f;
let _e501 = crBack_f((&param_250), (&param_251), (&param_252), (&param_253));
phi_6839_ = _e501;
}
let _e503 = phi_6839_;
let _e504 = (*p_10);
let _e507 = given.uOwn[6i];
param_254 = _e503;
param_255 = (_e504 - vec2<f32>(0f, (3f * max(_e507, 0f))));
let _e512 = crFlags_f((&param_254), (&param_255));
param_256 = _e512;
let _e513 = crRoof_f((&param_256));
let _e514 = crRad;
param_257 = _e514;
param_258 = 0.28f;
let _e515 = crCone_f((&param_257), (&param_258));
t_2 = _e515;
let _e517 = crRo[1u];
let _e519 = crRd[1u];
let _e521 = t_2[0u];
let _e523 = (_e517 + (_e519 * _e521));
let _e524 = t_2[0u];
let _e529 = (((_e524 > 0f) && (_e523 > -0.5f)) && (_e523 < 1.6f));
if _e529 {
let _e530 = t_2[0u];
phi_6840_ = _e530;
} else {
let _e532 = t_2[1u];
phi_6840_ = max(_e532, 0.1f);
}
let _e535 = phi_6840_;
param_259 = _e535;
param_260 = _e529;
let _e536 = crEdge_f((&param_259), (&param_260));
board_1 = _e536;
phi_6842_ = _e513;
if !(_e529) {
let _e538 = board_1;
let _e541 = board_1[3u];
let _e543 = t_2[1u];
board_1[3u] = 0f;
phi_6842_ = mix(_e513, _e538.xyz, vec3((_e541 * step(0f, _e543))));
}
let _e549 = phi_6842_;
let _e550 = crMast_f();
param_261 = _e549;
param_262 = _e550;
let _e551 = board_1;
param_263 = _e551;
let _e552 = crRing_f((&param_261), (&param_262), (&param_263));
return _e552;
}
fn crSoft_f(q_7: ptr<function, vec2<f32>>) -> f32 {
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
let _e464 = (*q_7);
param_264 = _e464;
let _e465 = noise_f((&param_264));
let _e467 = (*q_7);
param_265 = ((_e467 * 2.1f) + vec2<f32>(3.7f, 3.7f));
let _e470 = noise_f((&param_265));
let _e473 = (*q_7);
param_266 = ((_e473 * 4.5f) + vec2<f32>(9.1f, 9.1f));
let _e476 = noise_f((&param_266));
return (((0.5f * _e465) + (0.3f * _e470)) + (0.2f * _e476));
}
fn crHour_f(day: ptr<function, vec3<f32>>, dark: ptr<function, vec3<f32>>, dusk: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e463 = (*day);
let _e464 = (*dark);
let _e465 = crN;
let _e468 = (*dusk);
let _e469 = crD;
let _e471 = mix(mix(_e463, _e464, vec3(_e465)), _e468, vec3(_e469));
let _e475 = crS;
return mix(_e471, (vec3<f32>(0.24f, 0.25f, 0.26f) * (dot(_e471, _e471) + 0.2f)), vec3(_e475));
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var o_2: vec4<f32>;
var n_2: vec4<f32>;
var param_267: vec3<f32>;
var param_268: vec3<f32>;
var param_269: vec3<f32>;
var param_270: vec3<f32>;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: vec3<f32>;
var param_276: vec3<f32>;
var param_277: vec3<f32>;
var param_278: vec3<f32>;
var p0_: vec2<f32>;
var rd_2: vec3<f32>;
var at_2: vec2<f32>;
var q_8: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: f32;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: f32;
var param_292: vec2<f32>;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: vec2<f32>;
var param_297: f32;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: vec3<f32>;
var param_305: vec2<f32>;
var param_306: vec3<f32>;
var param_307: f32;
var phi_6882_: vec3<f32>;
var phi_6883_: vec3<f32>;
var phi_6887_: f32;
var phi_6884_: f32;
var phi_6902_: f32;
var phi_6901_: f32;
var phi_6885_: vec2<f32>;
var phi_6886_: vec2<f32>;
var phi_6936_: vec3<f32>;
var phi_6924_: vec3<f32>;
var phi_6896_: f32;
var phi_6890_: vec2<f32>;
var phi_6888_: vec2<f32>;
var phi_6033_: bool;
var phi_6949_: f32;
var phi_6905_: vec3<f32>;
var phi_6891_: i32;
var phi_6904_: vec3<f32>;
var phi_6892_: i32;
var local_11: vec3<f32>;
var phi_6918_: vec3<f32>;
var phi_6916_: f32;
var phi_6943_: f32;
var phi_6946_: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
let _e509 = given.uVar;
let _e510 = (_e509 < 0.5f);
let _e513 = given.uOwn[0i];
let _e516 = given.uOwn[1i];
let _e519 = given.uOwn[2i];
let _e522 = given.uOwn[3i];
let _e523 = vec4<f32>(_e513, _e516, _e519, _e522);
o_2 = max(_e523, vec4<f32>(0f, 0f, 0f, 0f));
n_2 = max(-(_e523), vec4<f32>(0f, 0f, 0f, 0f));
let _e528 = o_2[3u];
let _e530 = n_2[3u];
let _e533 = given.uRes[0u];
let _e536 = given.uRes[1u];
let _e538 = min((_e533 / _e536), 1.6f);
let _e542 = given.uOwn[4i];
let _e544 = max(-(_e542), 0f);
let _e547 = n_2[0u];
crN = _e547;
let _e549 = o_2[0u];
crD = _e549;
let _e551 = n_2[1u];
crW = _e551;
let _e553 = o_2[1u];
crS = _e553;
let _e555 = n_2[2u];
crFew = _e555;
let _e557 = o_2[2u];
crF = _e557;
let _e559 = given.uTime;
crC = (_e559 - (floor((_e559 / 6283.185f)) * 6283.185f));
let _e565 = given.uTravel;
let _e566 = (_e565 * 0.2f);
crA = (_e566 - (floor((_e566 / 6.2831855f)) * 6.2831855f));
crPx = (1f / _e536);
let _e574 = given.uOwn[5i];
crRad = (3.4f - (0.9f * _e574));
crLen = (4.4f + (1.2f * _e574));
let _e580 = given.uPad;
let _e584 = given.uDrone;
let _e587 = crF;
let _e589 = mix(((0.35f + (0.4f * _e580)) + (0.2f * _e584)), 1.4f, (0.7f * _e587));
let _e591 = given.uCue;
crTip = ((4f * _e591) * (1f - _e591));
crSn = sin(_e589);
crCs = cos(_e589);
let _e597 = vec3(max(_e542, 0f));
crP = mix(vec3<f32>(0.97f, 0.91f, 0.78f), vec3<f32>(0.85f, 0.66f, 0.34f), _e597);
crRed = mix(vec3<f32>(0.76f, 0.24f, 0.16f), vec3<f32>(0.14f, 0.1f, 0.11f), _e597);
crE = mix(vec3<f32>(0.2f, 0.46f, 0.5f), vec3<f32>(0.5f, 0.08f, 0.09f), _e597);
let _e601 = crRed;
let _e602 = vec3(_e544);
crRed = mix(_e601, vec3<f32>(0.72f, 0.8f, 0.84f), _e602);
let _e604 = crE;
crE = mix(_e604, vec3<f32>(0.84f, 0.84f, 0.84f), _e602);
crG = vec3<f32>(0.86f, 0.64f, 0.28f);
crInk = (vec3<f32>(0.13f, 0.12f, 0.17f) + vec3((0.15f * _e544)));
crL = mix(mix(vec3<f32>(1f, 0.68f, 0.34f), vec3<f32>(0.8f, 0.95f, 1f), _e602), vec3<f32>(1f, 0.36f, 0.22f), _e597);
let _e611 = crN;
let _e615 = crS;
crY = ((1f - (0.55f * _e611)) - (select(0f, 0.25f, _e510) * _e615));
if _e510 {
param_267 = vec3<f32>(0.44f, 0.63f, 0.8f);
param_268 = vec3<f32>(0.11f, 0.18f, 0.34f);
param_269 = vec3<f32>(0.47f, 0.47f, 0.64f);
let _e618 = crHour_f((&param_267), (&param_268), (&param_269));
phi_6882_ = _e618;
} else {
param_270 = vec3<f32>(0.085f, 0.15f, 0.3f);
param_271 = vec3<f32>(0.02f, 0.035f, 0.09f);
param_272 = vec3<f32>(0.32f, 0.36f, 0.55f);
let _e619 = crHour_f((&param_270), (&param_271), (&param_272));
phi_6882_ = _e619;
}
let _e621 = phi_6882_;
crHi = _e621;
if _e510 {
param_273 = vec3<f32>(0.86f, 0.91f, 0.91f);
param_274 = vec3<f32>(0.45f, 0.5f, 0.62f);
param_275 = vec3<f32>(0.97f, 0.75f, 0.5f);
let _e622 = crHour_f((&param_273), (&param_274), (&param_275));
phi_6883_ = _e622;
} else {
param_276 = vec3<f32>(0.55f, 0.5f, 0.5f);
param_277 = vec3<f32>(0.12f, 0.15f, 0.25f);
param_278 = vec3<f32>(0.99f, 0.72f, 0.5f);
let _e623 = crHour_f((&param_276), (&param_277), (&param_278));
let _e624 = crS;
phi_6883_ = (_e623 + (vec3<f32>(0.35f, 0.32f, 0.17f) * _e624));
}
let _e628 = phi_6883_;
crLo = _e628;
let _e629 = crLo;
let _e630 = crHi;
crMid = mix(_e629, _e630, vec3<f32>(0.65f, 0.65f, 0.65f));
let _e632 = crHi;
let _e634 = crMid;
let _e635 = crW;
crM = mix((_e632 * vec3<f32>(0.5f, 0.5f, 0.36f)), _e634, vec3((0.7f * _e635)));
let _e639 = crLo;
let _e641 = crLo;
let _e644 = crW;
crV = mix((_e639 * vec3<f32>(0.3f, 0.46f, 0.38f)), ((_e641 * 1.1f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3((0.9f * _e644)));
let _e648 = (*p_11);
p0_ = _e648;
rd_2 = vec3<f32>(0f, 0f, 1f);
let _e649 = crM;
let _e651 = crM;
let _e652 = crV;
let _e657 = ((-0.1f - (0.1f * _e528)) - (0.04f * _e530));
let _e661 = exp2(((0.9f * _e530) - (0.6f * _e528)));
let _e663 = crC;
let _e664 = (_e663 * 0.09f);
let _e671 = vec2<f32>(((0.36f - (0.1f * _e530)) * (_e538 * 0.625f)), ((_e657 - 0.016f) - (0.03f * _e530)));
at_2 = _e671;
if _e510 {
let _e675 = ((0.68f + (0.25f * _e530)) - (0.2f * _e528));
param_279 = -0.36f;
let _e676 = rot_f((&param_279));
let _e677 = (*p_11);
q_8 = (_e676 * (_e677 - vec2<f32>(((_e538 * 0.28125f) - 0.32f), 0.08f)));
let _e685 = given.uOwn[6i];
let _e686 = (_e685 != 0f);
phi_6887_ = _e675;
if _e686 {
let _e687 = max(_e685, 0f);
let _e690 = max(-(_e685), 0f);
let _e692 = q_8;
let _e693 = (*p_11);
let _e696 = mix(_e692, (_e693 - vec2<f32>(0.1f, -0.02f)), vec2(_e687));
q_8 = _e696;
param_280 = -0.12f;
let _e697 = rot_f((&param_280));
let _e698 = (*p_11);
q_8 = mix(_e696, (_e697 * (_e698 - vec2<f32>(0.12f, 0.05f))), vec2(_e690));
phi_6887_ = mix(mix(_e675, 1.36f, _e687), 0.1f, _e690);
}
let _e704 = phi_6887_;
let _e705 = cos(_e704);
let _e709 = vec3<f32>((-0.659f * _e705), sin(_e704), (0.752f * _e705));
let _e711 = q_8[0u];
let _e714 = q_8[1u];
let _e720 = normalize((((vec3<f32>(0.752f, 0f, 0.659f) * _e711) + (cross(_e709, vec3<f32>(0.752f, 0f, 0.659f)) * _e714)) + (_e709 * 0.7f)));
rd_2 = _e720;
crRd = _e720;
let _e725 = (5f * _e528);
let _e727 = crSn;
crRo = vec3<f32>(0f, (-6.5f - (0.5f * _e580)), (((-4.7f + (2f * _e530)) - _e725) - (5f * _e727)));
let _e731 = crPx;
crPx = (_e731 * 1.4285715f);
if _e686 {
let _e733 = crRo;
let _e740 = crSn;
crRo = mix(mix(_e733, vec3<f32>(1.5f, -7.4f, -1.6f), vec3(max(_e685, 0f))), vec3<f32>(1.2f, -3.4f, (((-7.6f + (2.5f * _e530)) - _e725) - (3f * _e740))), vec3(max(-(_e685), 0f)));
}
let _e749 = given.uLoop;
let _e750 = (6.2831855f * _e749);
crSun = normalize(vec3<f32>((-0.95f + (0.25f * sin(_e750))), 0.95f, (0.15f + (0.1f * cos(_e750)))));
let _e761 = crTip;
param_281 = ((0.05f * sin(_e664)) + (0.14f * _e761));
let _e764 = rot_f((&param_281));
let _e767 = crTip;
param_282 = ((0.05f * cos(_e664)) - (0.08f * _e767));
let _e770 = rot_f((&param_282));
let _e771 = crRo;
let _e773 = (_e764 * _e771.xy);
crRo[0u] = _e773.x;
crRo[1u] = _e773.y;
let _e778 = crRd;
let _e780 = (_e764 * _e778.xy);
crRd[0u] = _e780.x;
crRd[1u] = _e780.y;
let _e785 = crRo;
let _e787 = (_e770 * _e785.zy);
crRo[2u] = _e787.x;
crRo[1u] = _e787.y;
let _e791 = crRd;
let _e793 = (_e770 * _e791.zy);
crRd[2u] = _e793.x;
crRd[1u] = _e793.y;
let _e797 = rd_2;
let _e800 = rd_2[1u];
let _e808 = (((_e797.xz / vec2((clamp(_e800, 0f, 1f) + 0.4f))) * 2f) + vec2<f32>((_e565 * 0.004f), 0f));
let _e813 = (_e808 + (sin((_e808.yx * 2.3f)) * 0.25f));
let _e816 = crSun;
let _e820 = crW;
let _e823 = crY;
let _e825 = crD;
let _e828 = crW;
let _e831 = crY;
phi_6936_ = (mix(mix(vec3<f32>(0.5f, 0.6f, 0.22f), vec3<f32>(0.8f, 0.55f, 0.25f), vec3(_e825)), vec3<f32>(0.86f, 0.86f, 0.86f), vec3(_e828)) * _e831);
phi_6924_ = (mix(vec3<f32>(0.07f, 0.13f, 0.06f), vec3<f32>(0.4f, 0.4f, 0.4f), vec3(_e820)) * _e823);
phi_6896_ = 0f;
phi_6890_ = (((_e813 * 1.4f) + vec2<f32>(5f, 2f)) - (_e816.xz * 0.15f));
phi_6888_ = _e813;
} else {
let _e835 = given.uOwn[6i];
phi_6901_ = 0f;
if (_e835 < 0f) {
let _e838 = (*p_11)[1u];
let _e839 = (_e657 - _e838);
let _e840 = max(_e839, 0.004f);
let _e841 = (0.1f / _e840);
let _e847 = (*p_11)[0u];
param_283 = vec2<f32>((_e847 * 3f), 1f);
let _e850 = noise_f((&param_283));
let _e855 = ((0.47f * (1f - max(-(_e835), 0f))) + (((0.03f * (_e850 - 0.2f)) * _e841) * 0.2f));
if (_e839 > 0f) {
phi_6884_ = smoothstep(_e855, (_e855 + 0.004f), _e839);
} else {
phi_6884_ = 0f;
}
let _e860 = phi_6884_;
if (_e860 > 0.5f) {
let _e863 = crC;
let _e866 = (*p_11)[0u];
let _e874 = crC;
let _e877 = (*p_11)[0u];
let _e888 = (*p_11);
(*p_11) = (_e888 + (((vec2<f32>(0.003f, 0.02f) * (sin((((4.6f / _e840) + (_e863 * 0.8f)) + (2f * sin(((_e866 * _e841) * 20f))))) + (0.6f * sin((((8.3f / _e840) - (_e874 * 0.6f)) + ((_e877 * _e841) * 40f)))))) * _e839) * (0.4f + _e839)));
let _e891 = (*p_11)[1u];
(*p_11)[1u] = max(((2f * _e657) - _e891), (_e657 + 0.0005f));
phi_6902_ = _e860;
} else {
phi_6902_ = 0f;
}
let _e896 = phi_6902_;
phi_6901_ = _e896;
}
let _e898 = phi_6901_;
let _e900 = (*p_11)[1u];
let _e903 = (0.1f / max((_e657 - _e900), 0.004f));
let _e904 = (*p_11)[1u];
let _e905 = (_e904 < _e657);
if _e905 {
let _e907 = (*p_11)[0u];
phi_6885_ = vec2<f32>(((_e907 * _e903) * 60f), (log(_e903) * 14f));
} else {
let _e914 = (*p_11)[0u];
let _e918 = (*p_11)[1u];
let _e921 = (*p_11)[0u];
phi_6885_ = vec2<f32>(((_e914 * 2.2f) + (_e565 * 0.004f)), (((_e918 - _e657) * 9f) + _e921));
}
let _e925 = phi_6885_;
if _e905 {
let _e927 = (*p_11)[0u];
phi_6886_ = vec2<f32>(((_e927 * _e903) * 8f), (log(_e903) * 6f));
} else {
let _e933 = (*p_11);
let _e935 = (_e559 * 0.12f);
phi_6886_ = ((_e933 * vec2<f32>(16f, 12f)) - vec2<f32>(0f, (_e935 - (floor((_e935 / 512f)) * 512f))));
}
let _e943 = phi_6886_;
let _e947 = crTip;
param_284 = ((0.11f + (0.04f * sin(_e664))) + (0.16f * _e947));
let _e950 = rot_f((&param_284));
crJ = _e950;
phi_6936_ = mix(_e651, _e652, vec3<f32>(0.7f, 0.7f, 0.7f));
phi_6924_ = (_e649 * 0.5f);
phi_6896_ = _e898;
phi_6890_ = _e943;
phi_6888_ = _e925;
}
let _e952 = phi_6936_;
let _e954 = phi_6924_;
let _e956 = phi_6896_;
let _e958 = phi_6890_;
let _e960 = phi_6888_;
param_285 = _e960;
let _e961 = crSoft_f((&param_285));
param_286 = _e958;
let _e962 = crSoft_f((&param_286));
let _e963 = (_e559 * 0.12f);
let _e968 = ((_e963 - (floor((_e963 / 512f)) * 512f)) - 508f);
phi_6949_ = _e962;
if (_e968 > 0f) {
phi_6033_ = _e510;
if !(_e510) {
let _e972 = (*p_11)[1u];
phi_6033_ = (_e972 < _e657);
}
let _e975 = phi_6033_;
param_287 = (_e958 + vec2<f32>(0f, f32(select(512i, 0i, _e975))));
let _e980 = crSoft_f((&param_287));
phi_6949_ = mix(_e962, _e980, (_e968 * 0.25f));
}
let _e984 = phi_6949_;
phi_6905_ = vec3<f32>(0f, 0f, 1f);
phi_6891_ = 0i;
loop {
let _e986 = phi_6905_;
let _e988 = phi_6891_;
local_13 = _e986;
if ((_e988 < 1i) && _e510) {
let _e991 = (*p_11);
param_288 = _e991;
let _e992 = rd_2;
param_289 = _e992;
param_290 = _e961;
param_291 = _e984;
let _e993 = crUnder_f((&param_288), (&param_289), (&param_290), (&param_291));
local_12 = _e993;
continue;
} else {
break;
}
continuing {
let _e1099 = local_12;
phi_6905_ = _e1099;
phi_6891_ = (_e988 + 1i);
}
}
let _e1103 = local_13;
phi_6904_ = _e1103;
phi_6892_ = 0i;
loop {
let _e996 = phi_6904_;
let _e998 = phi_6892_;
local_11 = _e996;
local_15 = _e996;
if ((_e998 < 1i) && !(_e510)) {
let _e1002 = (*p_11);
param_292 = _e1002;
param_293 = _e961;
param_294 = _e984;
param_295 = _e657;
param_296 = _e671;
param_297 = (0.105f * _e661);
let _e1003 = crFar_f((&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297));
local_14 = _e1003;
continue;
} else {
break;
}
continuing {
let _e1105 = local_14;
phi_6904_ = _e1105;
phi_6892_ = (_e998 + 1i);
}
}
let _e1110 = local_15;
phi_6918_ = _e1110;
if (_e956 > 0f) {
let _e1007 = local_11;
let _e1009 = crL;
let _e1012 = given.uHits;
let _e1015 = p0_[0u];
let _e1017 = at_2[0u];
let _e1020 = p0_[1u];
let _e1022 = at_2[1u];
param_298 = ((((length(vec2<f32>((_e1015 - _e1017), (2.3f * (_e1020 - _e1022)))) / (_e661 * 0.357f)) - 1.4f) + _e1012) * 3.3333333f);
let _e1032 = crB_f((&param_298));
phi_6918_ = ((_e1007 * 0.75f) + (((_e1009 * 0.5f) * _e1012) * _e1032));
}
let _e1036 = phi_6918_;
if _e510 {
let _e1039 = given.uOwn[6i];
phi_6916_ = (max(_e1039, 0f) + max(-(_e1039), 0f));
} else {
phi_6916_ = 0f;
}
let _e1045 = phi_6916_;
param_299 = _e1036;
param_300 = (_e648 + vec2<f32>(0f, _e1045));
param_301 = select(0.11f, 0.22f, _e510);
param_302 = _e954;
param_303 = _e952;
let _e1049 = crGrass_f((&param_299), (&param_300), (&param_301), (&param_302), (&param_303));
if _e510 {
let _e1050 = crY;
phi_6943_ = (0.4f + (0.6f * _e1050));
} else {
let _e1053 = crD;
phi_6943_ = (0.65f + (0.3f * _e1053));
}
let _e1057 = phi_6943_;
if _e510 {
let _e1060 = given.uTexture;
let _e1063 = given.uOwn[7i];
let _e1071 = given.uOwn[6i];
phi_6946_ = ((_e1060 * (1f - (0.8f * max(-(_e1063), 0f)))) * (1f - (0.6f * max(-(_e1071), 0f))));
} else {
phi_6946_ = 0f;
}
let _e1078 = phi_6946_;
param_304 = _e1049;
let _e1079 = (*p_11);
param_305 = _e1079;
param_306 = (vec3<f32>(1f, 0.98f, 0.92f) * _e1057);
param_307 = _e1078;
let _e1080 = crAir_f((&param_304), (&param_305), (&param_306), (&param_307));
return clamp(_e1080, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_308: f32;
var phi_6950_: f32;
let _e464 = given.uStand[0u];
param_308 = _e464;
let _e465 = rot_f((&param_308));
let _e466 = (*p_12);
(*p_12) = (_e465 * _e466);
let _e470 = given.uBend[0u];
if (_e470 > 1.5f) {
let _e472 = (6.2831855f / _e470);
let _e473 = (*p_12);
let _e474 = length(_e473);
if (_e474 > 0.00001f) {
let _e477 = (*p_12)[1u];
let _e479 = (*p_12)[0u];
phi_6950_ = atan2(_e477, _e479);
} else {
phi_6950_ = 0f;
}
let _e482 = phi_6950_;
let _e489 = abs(((_e482 - (floor((_e482 / _e472)) * _e472)) - (3.1415927f / _e470)));
(*p_12) = (vec2<f32>(cos(_e489), sin(_e489)) * _e474);
}
let _e496 = given.uBend[1u];
let _e498 = (*p_12);
let _e499 = (*p_12);
let _e504 = (*p_12);
(*p_12) = (_e504 * max(0.2f, (1f + ((0.55f * _e496) * dot(_e498, _e499)))));
let _e508 = given.uBend[2u];
let _e511 = (*p_12)[1u];
let _e514 = given.uTime;
let _e518 = (*p_12)[1u];
let _e526 = (*p_12)[0u];
let _e531 = (*p_12)[0u];
let _e540 = (*p_12);
(*p_12) = (_e540 + (vec2<f32>((sin(((_e511 * 9f) + (_e514 * 0.53f))) + (0.6f * sin(((_e518 * 21f) - (_e514 * 0.71f))))), (sin(((_e526 * 8f) - (_e514 * 0.47f))) + (0.6f * sin(((_e531 * 19f) + (_e514 * 0.67f)))))) * (0.02f * _e508)));
let _e542 = (*p_12);
let _e545 = given.uStand[3u];
let _e549 = given.uStand;
return ((_e542 / vec2(_e545)) + _e549.yz);
}
fn main_1() {
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: vec3<f32>;
var param_312: vec2<f32>;
var param_313: vec3<f32>;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: vec2<f32>;
var phi_6790_: vec2<f32>;
var phi_6791_: vec3<f32>;
let _e469 = gl_FragCoord_1[0u];
let _e472 = given.uRes[1u];
let _e474 = gl_FragCoord_1[1u];
let _e476 = gl_FragCoord_1;
let _e481 = vec4<f32>(_e469, (_e472 - _e474), _e476.z, _e476.w).xy;
let _e483 = given.uRes;
let _e487 = ((_e481 - (_e483 * 0.5f)) / vec2(_e472));
let _e489 = given.uSize;
let _e492 = (_e487 / vec2((0.5f + _e489)));
let _e494 = given.uWorld;
let _e495 = (_e494 > 0.5f);
phi_6790_ = _e492;
if _e495 {
param_309 = _e492;
let _e496 = worldStand_f((&param_309));
phi_6790_ = _e496;
}
let _e498 = phi_6790_;
param_310 = _e498;
let _e499 = render_f((&param_310));
let _e500 = max(_e499, vec3<f32>(0f, 0f, 0f));
phi_6791_ = _e500;
if _e495 {
param_311 = _e500;
param_312 = _e487;
let _e501 = worldColour_f((&param_311), (&param_312));
phi_6791_ = _e501;
}
let _e503 = phi_6791_;
param_313 = _e503;
let _e505 = given.uHue;
param_314 = _e505;
let _e506 = hueShift_f((&param_313), (&param_314));
param_315 = _e506;
let _e507 = grade_f((&param_315));
let _e509 = given.uTime;
param_316 = (_e481 + vec2((fract(_e509) * 91.7f)));
let _e514 = hash21_f((&param_316));
let _e519 = clamp((_e507 + vec3(((_e514 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e519.x, _e519.y, _e519.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
