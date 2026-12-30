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
var<private> shN: f32;
var<private> shS: f32;
var<private> shHair: f32;
var<private> shRays: f32;
var<private> shPart: f32;
var<private> shFR: f32;
var<private> shFk: i32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> shSun: vec3<f32>;
var<private> shCool: vec3<f32>;
var<private> shWarm: vec3<f32>;
var<private> shMore: f32;
var<private> shTint: vec3<f32>;
var<private> shGlow: vec3<f32>;
var<private> shSwept: f32;
var<private> shAsp: f32;
var<private> shFq: vec2<f32>;
var<private> shFh: f32;
var<private> shFl: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e451 = (*p);
(*p) = fract((_e451 * vec2<f32>(105.354f, 406.228f)));
let _e454 = (*p);
let _e455 = (*p);
let _e458 = (*p);
(*p) = (_e458 + vec2(dot(_e454, (_e455 + vec2<f32>(47.04f, 47.04f)))));
let _e462 = (*p)[0u];
let _e464 = (*p)[1u];
return fract((_e462 * _e464));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*c);
let _e459 = (*c)[2u];
let _e463 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e451.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e463)) * _e459);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e453 = (*c_1);
let _e458 = (*c_1);
let _e464 = (*c_1)[2u];
let _e466 = (*c_1)[1u];
let _e469 = mix(vec4<f32>(_e453.z, _e453.y, -1f, 0.6666667f), vec4<f32>(_e458.y, _e458.z, 0f, -0.33333334f), vec4(step(_e464, _e466)));
q = _e469;
let _e472 = (*c_1)[0u];
let _e477 = (*c_1)[0u];
let _e482 = q[0u];
let _e483 = (*c_1)[0u];
r = mix(vec4<f32>(_e469.x, _e469.y, _e469.w, _e472), vec4<f32>(_e477, _e469.y, _e469.z, _e469.x), vec4(step(_e482, _e483)));
let _e488 = r[0u];
let _e490 = r[3u];
let _e492 = r[1u];
let _e494 = (_e488 - min(_e490, _e492));
let _e496 = r[2u];
let _e497 = r[3u];
let _e498 = r[1u];
let _e505 = r[0u];
let _e508 = r[0u];
return vec3<f32>(abs((_e496 + ((_e497 - _e498) / ((6f * _e494) + 0.000001f)))), (_e494 / (_e505 + 0.000001f)), _e508);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6572_: bool;
let _e455 = given.uCalm;
let _e456 = (_e455 <= 0f);
phi_6572_ = _e456;
if _e456 {
let _e458 = given.uPull;
phi_6572_ = (_e458 <= 0f);
}
let _e461 = phi_6572_;
if _e461 {
let _e462 = (*c_2);
return _e462;
}
let _e463 = (*c_2);
param = _e463;
let _e464 = gradeToHsv_f((&param));
h = _e464;
let _e466 = given.uArcMid;
let _e468 = given.uArcWide;
let _e470 = h[0u];
let _e478 = h[1u];
let _e481 = h[2u];
param_1 = vec3<f32>(fract((_e466 + (_e468 * sin((6.2831855f * (_e470 - 0.32f)))))), (_e478 * 0.9f), _e481);
let _e483 = gradeToRgb_f((&param_1));
let _e484 = (*c_2);
let _e486 = given.uPull;
(*c_2) = mix(_e484, _e483, vec3(_e486));
let _e489 = (*c_2);
let _e491 = (*c_2);
(*c_2) = mix(_e491, vec3(dot(_e489, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e455));
let _e495 = min(_e455, 0.5f);
let _e496 = (*c_2);
return ((_e496 * (1f - (0.2f * _e495))) + vec3((0.024f * _e495)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e452 = (*turn);
let _e453 = (_e452 * 6.2831855f);
let _e454 = cos(_e453);
let _e455 = (*c_3);
let _e457 = (*c_3);
let _e462 = (*c_3);
return (((_e455 * _e454) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e457) * sin(_e453))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e462)) * (1f - _e454)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e451 = (*c_4);
return dot(_e451, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6927_: f32;
var phi_6928_: vec3<f32>;
var phi_6929_: f32;
let _e455 = (*c_5);
let _e459 = given.uTouch[0u];
(*c_5) = (min(_e455, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e459)));
let _e463 = (*c_5);
let _e466 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e463, vec3((1f + (select(1.1f, 0.7f, (_e466 < 0f)) * _e466)))), vec3<f32>(0f, 0f, 0f));
let _e474 = (*c_5);
param_2 = _e474;
let _e475 = worldLight_f((&param_2));
let _e478 = given.uTouch[3u];
phi_6927_ = _e475;
if (_e478 > 0f) {
let _e480 = (*c_5);
(*c_5) = max((_e480 + vec3((_e478 * (1f - (2f * min(_e475, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e488 = (*c_5);
param_3 = _e488;
let _e489 = worldLight_f((&param_3));
phi_6927_ = _e489;
}
let _e491 = phi_6927_;
let _e493 = given.uToned;
if (_e493 > 0f) {
let _e495 = clamp(_e491, 0f, 1f);
if (_e495 < 0.5f) {
let _e499 = given.uTones[0i];
let _e502 = given.uTones[1i];
phi_6928_ = mix(_e499, _e502, vec3(smoothstep(0f, 0.5f, _e495)));
} else {
let _e508 = given.uTones[1i];
let _e511 = given.uTones[2i];
phi_6928_ = mix(_e508, _e511, vec3(smoothstep(0.5f, 1f, _e495)));
}
let _e516 = phi_6928_;
let _e517 = (*c_5);
(*c_5) = mix(_e517, _e516, vec3(_e493));
}
let _e520 = (*c_5);
param_4 = _e520;
let _e521 = worldLight_f((&param_4));
let _e523 = (*c_5);
let _e526 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e521), _e523, vec3((1f + (select(1.2f, 1f, (_e526 < 0f)) * _e526)))), vec3<f32>(0f, 0f, 0f));
let _e536 = given.uMist[3u];
if (_e536 > 0f) {
let _e539 = (*p_1)[1u];
let _e541 = clamp((0.5f + _e539), 0f, 1f);
let _e543 = given.uMistFrom;
if (_e543 < 0f) {
phi_6929_ = mix(1f, (1f - _e541), -(_e543));
} else {
phi_6929_ = mix(1f, _e541, _e543);
}
let _e550 = phi_6929_;
let _e551 = (*c_5);
let _e553 = given.uMist;
(*c_5) = mix(_e551, _e553.xyz, vec3(clamp((_e536 * mix(1f, (1.4f * _e550), abs(_e543))), 0f, 1f)));
}
let _e562 = (*c_5);
let _e564 = given.uEdge;
let _e565 = (*p_1);
return (_e562 * (1f - (_e564 * smoothstep(0.3f, 1.05f, length((_e565 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*light);
(*light) = max(_e451, vec3<f32>(0f, 0f, 0f));
let _e453 = (*light);
let _e454 = (*light);
let _e458 = (*light);
(*light) = ((_e453 * (vec3<f32>(1f, 1f, 1f) + (_e454 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e458));
let _e461 = (*light);
return pow(_e461, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn shSq_f(x: ptr<function, f32>) -> f32 {
let _e451 = (*x);
let _e452 = (*x);
return (_e451 * _e452);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_422_: bool;
var phi_429_: bool;
var phi_436_: bool;
let _e452 = (*uv)[0u];
let _e453 = (_e452 < 0f);
phi_422_ = _e453;
if !(_e453) {
let _e455 = (*uv)[0u];
phi_422_ = (_e455 > 1f);
}
let _e458 = phi_422_;
phi_429_ = _e458;
if !(_e458) {
let _e461 = (*uv)[1u];
phi_429_ = (_e461 < 0f);
}
let _e464 = phi_429_;
phi_436_ = _e464;
if !(_e464) {
let _e467 = (*uv)[1u];
phi_436_ = (_e467 > 1f);
}
let _e470 = phi_436_;
if _e470 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e471 = (*uv);
let _e472 = textureSample(uMapT, uMapS, _e471);
return _e472;
}
fn shWall_f(q_1: ptr<function, vec2<f32>>, rho: ptr<function, f32>, k: ptr<function, f32>, c_6: ptr<function, f32>, L: ptr<function, f32>, b: ptr<function, f32>, n: ptr<function, f32>, seed: ptr<function, f32>) -> vec2<f32> {
var u: vec2<f32>;
var d: vec2<f32>;
var phi_6745_: f32;
let _e461 = (*q_1)[0u];
let _e463 = (*q_1)[1u];
let _e464 = (*c_6);
let _e465 = (*rho);
let _e468 = (*k);
let _e470 = vec2<f32>(_e461, ((_e463 - (_e464 * _e465)) / _e468));
let _e474 = (_e470 * inverseSqrt((dot(_e470, _e470) + 0.000000001f)));
u = _e474;
let _e475 = (*n);
let _e476 = (6.2831855f / _e475);
let _e478 = u[1u];
let _e480 = u[0u];
let _e482 = atan2(_e478, (_e480 + 0.000001f));
let _e485 = floor(((_e482 / _e476) + 0.5f));
let _e487 = (*seed);
let _e490 = fract(((_e485 * 0.618f) + (_e487 * 41f)));
let _e495 = (((_e485 + (0.5f * (_e490 - 0.5f))) * _e476) - _e482);
let _e496 = u[1u];
let _e498 = u[0u];
u = (_e474 + ((vec2<f32>(-(_e496), _e498) * _e495) - (_e474 * ((0.5f * _e495) * _e495))));
let _e506 = u[0u];
let _e507 = (*k);
let _e508 = u[1u];
let _e510 = (*c_6);
let _e512 = vec2<f32>(_e506, ((_e507 * _e508) + _e510));
d = _e512;
let _e514 = (length(_e512) + 0.0001f);
let _e515 = (*q_1)[0u];
let _e517 = d[1u];
let _e519 = (*q_1)[1u];
let _e521 = d[0u];
let _e525 = (abs(((_e515 * _e517) - (_e519 * _e521))) / _e514);
let _e526 = (*q_1);
let _e529 = (dot(_e526, _e512) / (_e514 * _e514));
let _e530 = (*L);
let _e535 = (_e530 * (0.8f + (0.2f * fract((_e490 * 7f)))));
let _e536 = shHair;
let _e537 = (*L);
let _e538 = (_e536 * _e537);
let _e539 = (*rho);
let _e540 = (*L);
let _e544 = (*k);
let _e546 = ((_e476 * max(_e539, (0.02f * _e540))) * mix(_e544, 1f, 0.5f));
let _e549 = given.uOwn[1i];
phi_6745_ = _e538;
if (_e549 > 0f) {
let _e552 = clamp((_e529 / _e535), 0f, 1f);
phi_6745_ = (_e538 * mix(1f, (0.15f + ((3.4f * _e552) * (1f - (0.8f * _e552)))), _e549));
}
let _e561 = phi_6745_;
let _e562 = (*b);
let _e565 = (*b);
let _e569 = (*b);
let _e574 = (*L);
let _e584 = (*b);
let _e588 = (*b);
let _e590 = (*L);
let _e593 = (*b);
let _e597 = (*b);
let _e599 = (*b);
return vec2<f32>((mix(((clamp((((_e561 + _e562) - _e525) / (2f * _e565)), 0f, 1f) * min(1f, ((_e561 / _e569) + 0.12f))) + (0.035f * clamp((1f - (_e525 / (0.09f * _e574))), 0f, 1f))), min(0.9f, ((2f * _e561) / _e546)), smoothstep(0.35f, 1f, (_e584 / _e546))) * ((1f - smoothstep(((_e535 - _e588) - (0.12f * _e590)), (_e535 + _e593), _e529)) * smoothstep(-(_e597), _e599, _e529))), clamp((_e529 / _e535), 0f, 1f));
}
fn shPar_f(q_2: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, c_7: ptr<function, f32>, L_1: ptr<function, f32>, b_1: ptr<function, f32>, n_1: ptr<function, f32>, seed_1: ptr<function, f32>, two: ptr<function, bool>) -> vec2<f32> {
var r_1: vec2<f32>;
var param_5: vec2<f32>;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var r2_: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var phi_807_: bool;
let _e476 = (*k_1);
(*k_1) = max(_e476, 0.07f);
let _e478 = (*k_1);
let _e479 = (*k_1);
let _e481 = (*c_7);
let _e482 = (*c_7);
let _e486 = (*q_2)[1u];
let _e487 = (*c_7);
let _e488 = (_e486 * _e487);
let _e489 = (*k_1);
let _e490 = (*k_1);
let _e493 = (*q_2)[0u];
let _e495 = (*q_2)[0u];
let _e497 = (*q_2)[1u];
let _e498 = (*q_2)[1u];
let _e500 = ((((_e489 * _e490) * _e493) * _e495) + (_e497 * _e498));
let _e505 = sqrt(max(((_e488 * _e488) + (((_e478 * _e479) - (_e481 * _e482)) * _e500)), 0f));
r_1 = vec2<f32>(0f, 0f);
let _e506 = (_e488 + _e505);
if (_e506 > 0.000001f) {
let _e508 = (_e500 / _e506);
let _e509 = (*L_1);
let _e511 = (*b_1);
if (_e508 < ((_e509 * 1.12f) + _e511)) {
let _e514 = (*q_2);
param_5 = _e514;
param_6 = _e508;
let _e515 = (*k_1);
param_7 = _e515;
let _e516 = (*c_7);
param_8 = _e516;
let _e517 = (*L_1);
param_9 = _e517;
let _e518 = (*b_1);
param_10 = _e518;
let _e519 = (*n_1);
param_11 = _e519;
let _e520 = (*seed_1);
param_12 = _e520;
let _e521 = shWall_f((&param_5), (&param_6), (&param_7), (&param_8), (&param_9), (&param_10), (&param_11), (&param_12));
r_1 = _e521;
}
}
let _e522 = (*two);
phi_807_ = _e522;
if _e522 {
phi_807_ = ((_e488 - _e505) > 0.000001f);
}
let _e526 = phi_807_;
if _e526 {
let _e528 = (_e500 / (_e488 - _e505));
let _e529 = (*L_1);
let _e531 = (*b_1);
if (_e528 < ((_e529 * 1.12f) + _e531)) {
let _e534 = (*seed_1);
let _e536 = (*q_2);
param_13 = _e536;
param_14 = _e528;
let _e537 = (*k_1);
param_15 = _e537;
let _e538 = (*c_7);
param_16 = _e538;
let _e539 = (*L_1);
param_17 = _e539;
let _e540 = (*b_1);
param_18 = _e540;
let _e541 = (*n_1);
param_19 = _e541;
param_20 = (_e534 + 0.37f);
let _e542 = shWall_f((&param_13), (&param_14), (&param_15), (&param_16), (&param_17), (&param_18), (&param_19), (&param_20));
r2_ = _e542;
let _e544 = r_1[0u];
let _e546 = r2_[0u];
let _e549 = r_1[1u];
let _e551 = r2_[1u];
r_1 = vec2<f32>(max(_e544, _e546), max(_e549, _e551));
}
}
let _e554 = r_1;
return _e554;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e451 = (*a);
let _e452 = cos(_e451);
let _e453 = (*a);
let _e454 = sin(_e453);
return mat2x2<f32>(vec2<f32>(_e452, -(_e454)), vec2<f32>(_e454, _e452));
}
fn shSeed_f(d_1: ptr<function, vec2<f32>>, ang: ptr<function, f32>, L_2: ptr<function, f32>, k_2: ptr<function, f32>, b_2: ptr<function, f32>, seed_2: ptr<function, f32>) -> vec4<f32> {
var param_21: f32;
var t: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: bool;
var acc: vec4<f32>;
var phi_2619_: bool;
var phi_2629_: bool;
var phi_6815_: vec2<f32>;
let _e467 = (*ang);
param_21 = _e467;
let _e468 = rot_f((&param_21));
let _e469 = (*d_1);
(*d_1) = (_e468 * _e469);
let _e472 = (*d_1)[0u];
let _e475 = (*d_1)[1u];
let _e477 = (*L_2);
let _e478 = (-(_e475) / _e477);
let _e479 = (*L_2);
let _e481 = (*b_2);
let _e483 = (abs(_e472) > ((1.15f * _e479) + _e481));
phi_2619_ = _e483;
if !(_e483) {
let _e485 = (*b_2);
let _e486 = (*L_2);
phi_2619_ = (_e478 < (-1.2f - (_e485 / _e486)));
}
let _e491 = phi_2619_;
phi_2629_ = _e491;
if !(_e491) {
let _e493 = (*b_2);
let _e494 = (*L_2);
phi_2629_ = (_e478 > (2.4f + (_e493 / _e494)));
}
let _e499 = phi_2629_;
if _e499 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e500 = (*k_2);
let _e501 = (*k_2);
if (_e478 < 0.7f) {
let _e508 = (*d_1);
param_22 = _e508;
let _e509 = (*k_2);
param_23 = _e509;
param_24 = (0.55f * sqrt(max((1f - (_e500 * _e501)), 0f)));
let _e510 = (*L_2);
param_25 = _e510;
let _e511 = (*b_2);
param_26 = _e511;
param_27 = 30f;
let _e512 = (*seed_2);
param_28 = _e512;
param_29 = true;
let _e513 = shPar_f((&param_22), (&param_23), (&param_24), (&param_25), (&param_26), (&param_27), (&param_28), (&param_29));
phi_6815_ = _e513;
} else {
phi_6815_ = vec2<f32>(0f, 0f);
}
let _e515 = phi_6815_;
t = _e515;
let _e517 = t[1u];
let _e522 = t[0u];
let _e523 = ((vec3<f32>(1f, 0.94f, 0.8f) * (0.6f + (0.5f * _e517))) * _e522);
let _e524 = t[0u];
let _e528 = vec4<f32>(_e523.x, _e523.y, _e523.z, _e524);
acc = _e528;
let _e529 = (*d_1)[0u];
let _e530 = (*L_2);
let _e533 = (*seed_2);
let _e538 = (_e529 - ((0.05f * _e530) * sin(((_e478 * 1.4f) + (_e533 * 9f)))));
let _e539 = (*L_2);
let _e540 = (0.014f * _e539);
let _e541 = (*b_2);
let _e543 = abs(_e538);
let _e545 = (*b_2);
let _e549 = (*b_2);
let _e556 = (*b_2);
let _e557 = (*L_2);
let _e560 = (*b_2);
let _e561 = (*L_2);
let _e568 = acc[3u];
let _e572 = (_e528 + (vec4<f32>(0.75f, 0.66f, 0.42f, 1f) * ((1f - _e568) * (((clamp((((_e540 + _e541) - _e543) / (2f * _e545)), 0f, 1f) * min(1f, ((_e540 / _e549) + 0.1f))) * smoothstep(0f, 0.04f, _e478)) * (1f - smoothstep((1.7f - (_e556 / _e557)), (1.7f + (_e560 / _e561)), _e478))))));
acc = _e572;
let _e573 = (_e478 - 1.95f);
let _e574 = (_e573 * 3.030303f);
let _e575 = (*L_2);
let _e584 = (((0.07f * _e575) * sqrt(max((1f - (_e574 * _e574)), 0.001f))) * (1f + (_e573 * 0.90909094f)));
let _e585 = (*b_2);
let _e588 = (*b_2);
let _e592 = (*b_2);
let _e593 = (*L_2);
let _e596 = (*b_2);
let _e598 = (*L_2);
let _e605 = (*L_2);
let _e607 = (*b_2);
let _e611 = acc[3u];
let _e618 = mix(vec3<f32>(0.07f, 0.04f, 0.02f), vec3<f32>(0.6f, 0.4f, 0.18f), vec3((1f - smoothstep(-(_e584), 0f, _e538))));
let _e624 = (_e572 + (vec4<f32>(_e618.x, _e618.y, _e618.z, 1f) * ((1f - _e611) * ((clamp((((_e584 + _e585) - _e543) / (2f * _e588)), 0f, 1f) * (1f - smoothstep((1f - (_e592 / _e593)), (1f + ((2f * _e596) / _e598)), abs(_e574)))) * min(1f, ((0.08f * _e605) / _e607))))));
acc = _e624;
return _e624;
}
fn shWave_f(x_1: ptr<function, f32>) -> f32 {
let _e451 = (*x_1);
(*x_1) = abs(((fract(_e451) * 2f) - 1f));
let _e456 = (*x_1);
let _e458 = (*x_1);
let _e460 = (*x_1);
return ((((2f * _e456) * _e458) * (3f - (2f * _e460))) - 1f);
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_30: vec2<f32>;
var param_31: vec2<f32>;
let _e453 = (*p_2);
param_30 = _e453;
let _e454 = hash21_f((&param_30));
let _e455 = (*p_2);
param_31 = ((_e455 + vec2(_e454)) + vec2<f32>(17.3f, 17.3f));
let _e459 = hash21_f((&param_31));
return vec2<f32>(_e454, _e459);
}
fn shUp_f(x_2: ptr<function, f32>) -> f32 {
let _e451 = (*x_2);
return max(_e451, 0f);
}
fn shAir_f(col: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>, W: ptr<function, f32>, drift: ptr<function, f32>, gust: ptr<function, f32>, px: ptr<function, f32>) -> vec3<f32> {
var param_32: f32;
var param_33: f32;
var h_1: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var sd: vec4<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var at: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var phi_6819_: f32;
var phi_6820_: f32;
var phi_6821_: i32;
var phi_4300_: bool;
var phi_4311_: bool;
var phi_4322_: bool;
var phi_6822_: f32;
var phi_6823_: f32;
var phi_6824_: f32;
let _e474 = given.uVar;
if (_e474 < 0.5f) {
let _e478 = given.uOwn[4i];
param_32 = _e478;
let _e479 = shUp_f((&param_32));
phi_6820_ = (0.85f * _e479);
} else {
let _e483 = given.uOwn[4i];
if (_e483 < 0f) {
phi_6819_ = (0.78f * (1f + _e483));
} else {
phi_6819_ = (0.78f + (0.22f * _e483));
}
let _e490 = phi_6819_;
phi_6820_ = _e490;
}
let _e492 = phi_6820_;
phi_6821_ = 0i;
loop {
let _e494 = phi_6821_;
if (_e494 < 4i) {
let _e496 = f32(_e494);
let _e497 = (_e496 * 0.33333334f);
let _e505 = given.uOwn[4i];
param_33 = _e505;
let _e506 = shUp_f((&param_33));
let _e509 = (((0.27f + (_e496 * 0.06666667f)) + ((_e496 * 0.13333334f) * _e497)) * (1f - (0.25f * _e506)));
let _e511 = (*p_3)[0u];
let _e512 = (*gust);
let _e515 = (*drift);
let _e518 = (_e515 * (0.8f + (_e496 * 0.73333335f)));
let _e519 = (64f * _e509);
let _e526 = (((_e511 - (0.05f * _e512)) - (_e518 - (floor((_e518 / _e519)) * _e519))) + (0.19f * _e496));
let _e528 = floor((_e526 / _e509));
param_34 = vec2<f32>((_e528 - (floor((_e528 / 64f)) * 64f)), (3f + (_e496 * 5f)));
let _e536 = hash22_f((&param_34));
h_1 = _e536;
let _e542 = ((0.042f + (_e496 * 0.018333334f)) + (((_e496 * 0.011666667f) * _e497) * _e497));
let _e543 = (*px);
let _e547 = (_e494 == 3i);
let _e549 = ((_e543 + select(0f, 0.0035f, (_e494 == 0i))) + select(0f, 0.008f, _e547));
let _e551 = (1.45f * _e542);
let _e555 = (*p_3)[1u];
let _e558 = h_1[1u];
let _e562 = given.uTime;
let _e565 = h_1[0u];
let _e568 = (*p_3)[0u];
param_35 = (((_e562 * 0.02f) + (_e565 * 7f)) + (_e568 * 0.4f));
let _e571 = shWave_f((&param_35));
let _e573 = (((_e555 + 0.1f) - (0.5f * _e558)) - (0.045f * _e571));
let _e577 = h_1[0u];
let _e581 = ((_e526 - ((_e528 + 0.5f) * _e509)) - (((2f * _e577) - 1f) * max(((0.5f * _e509) - _e551), 0f)));
let _e582 = h_1[0u];
let _e583 = (_e582 > _e492);
phi_4300_ = _e583;
if !(_e583) {
phi_4300_ = (abs(_e581) > (_e551 + _e549));
}
let _e589 = phi_4300_;
phi_4311_ = _e589;
if !(_e589) {
phi_4311_ = (_e573 > ((1.25f * _e542) + _e549));
}
let _e595 = phi_4311_;
phi_4322_ = _e595;
if !(_e595) {
phi_4322_ = (_e573 < ((-2.5f * _e542) - _e549));
}
let _e601 = phi_4322_;
if _e601 {
continue;
}
let _e603 = h_1[1u];
param_36 = ((_e562 * 0.035f) + (_e603 * 9f));
let _e606 = shWave_f((&param_36));
let _e607 = h_1[0u];
let _e609 = fract((_e607 * 37f));
let _e615 = h_1[1u];
param_37 = vec2<f32>(_e581, _e573);
param_38 = ((-0.2f - (0.35f * _e609)) + (0.12f * _e606));
param_39 = _e542;
param_40 = ((0.2f + (0.4f * fract((_e615 * 23f)))) + (0.1f * _e606));
param_41 = _e549;
param_42 = _e609;
let _e622 = shSeed_f((&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
sd = _e622;
let _e624 = sd[3u];
if (_e624 < 0.003f) {
continue;
}
let _e626 = (*p_3)[0u];
let _e628 = (*p_3)[1u];
let _e630 = vec2<f32>((_e626 - _e581), (_e628 - _e573));
at = _e630;
let _e631 = h_1[1u];
let _e635 = i32((fract((_e631 * 11f)) * 3.999f));
if (_e635 == 0i) {
let _e638 = given.uDrone;
phi_6824_ = _e638;
} else {
if (_e635 == 1i) {
let _e641 = given.uPad;
phi_6823_ = _e641;
} else {
if (_e635 == 2i) {
let _e644 = given.uTexture;
phi_6822_ = _e644;
} else {
let _e646 = given.uPhrase;
phi_6822_ = _e646;
}
let _e648 = phi_6822_;
phi_6823_ = _e648;
}
let _e650 = phi_6823_;
phi_6824_ = _e650;
}
let _e652 = phi_6824_;
let _e653 = (*sun);
let _e655 = (*sun);
let _e657 = dot((_e630 - _e653), (_e630 - _e655));
let _e660 = exp((_e657 * -3.5f));
let _e662 = at[0u];
let _e663 = (*W);
let _e669 = at[1u];
param_43 = vec2<f32>((0.5f + (_e662 / ((2f * _e663) - 0.6f))), (0.5f - _e669));
let _e672 = piece_f((&param_43));
let _e674 = given.uCue;
let _e675 = at[0u];
let _e676 = (*W);
let _e678 = (*W);
param_44 = (((_e675 + _e676) - ((2f * _e678) * (1f - _e674))) * 3f);
let _e684 = shSq_f((&param_44));
let _e689 = sd[3u];
let _e693 = shCool;
let _e694 = shWarm;
let _e704 = given.uKind[_e635];
let _e711 = given.uEnergy;
let _e715 = (*col);
let _e716 = sd[3u];
(*col) = mix(_e715, ((_e622.xyz / vec3(max(_e689, 0.001f))) * (((mix(_e693, _e694, vec3(_e660)) * ((0.75f + (0.75f * _e660)) + (1.5f * (_e674 * exp(-(_e684)))))) + (((_e704 * _e704) * _e652) * 0.9f)) + (_e672.xyz * _e711))), vec3((_e716 * select(0.95f, 0.65f, _e547))));
continue;
} else {
break;
}
continuing {
phi_6821_ = (_e494 + 1i);
}
}
let _e722 = (*col);
return _e722;
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e451 = (*n_2);
return fract((sin((_e451 * 127.1f)) * 43758.547f));
}
fn shLoose_f(col_1: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, R: ptr<function, f32>, L_3: ptr<function, f32>) -> vec3<f32> {
var param_45: f32;
var sd_1: vec4<f32>;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var phi_6818_: i32;
let _e465 = given.uRes[1u];
let _e468 = given.uHits;
let _e469 = (1f - _e468);
if (_e468 < 0.01f) {
let _e471 = (*col_1);
return _e471;
}
phi_6818_ = 0i;
loop {
let _e473 = phi_6818_;
if (_e473 < 5i) {
let _e475 = f32(_e473);
param_45 = (_e475 + 5f);
let _e477 = hash11_f((&param_45));
let _e478 = (0.29f * _e475);
let _e479 = (0.2f + _e478);
let _e480 = (*c_8);
let _e481 = (*R);
let _e497 = (*p_4);
let _e505 = (*L_3);
let _e506 = (0.4f * _e477);
param_46 = (_e497 - ((_e480 + (vec2<f32>(cos(_e479), sin(_e479)) * (_e481 * 0.95f))) + (vec2<f32>((0.2f + (0.16f * _e477)), (0.02f + (0.1f * fract((_e477 * 9f))))) * _e469)));
param_47 = mix((_e478 + -1.37f), (-0.35f - (0.3f * _e477)), (_e469 * (_e468 + 1f)));
param_48 = (_e505 * (0.8f + _e506));
param_49 = (0.3f + _e506);
param_50 = (0.7f / _e465);
param_51 = _e477;
let _e510 = shSeed_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51));
sd_1 = _e510;
let _e511 = (*col_1);
let _e514 = sd_1[3u];
let _e518 = shWarm;
let _e522 = given.uKind[4i];
let _e526 = sd_1[3u];
(*col_1) = mix(_e511, (((_e510.xyz / vec3(max(_e514, 0.001f))) * _e518) * (vec3<f32>(0.85f, 0.85f, 0.85f) + (_e522 * 0.7f))), vec3((_e526 * clamp((_e468 * 1.4f), 0f, 1f))));
continue;
} else {
break;
}
continuing {
phi_6818_ = (_e473 + 1i);
}
}
let _e533 = (*col_1);
return _e533;
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
let _e456 = (*p_5);
let _e457 = floor(_e456);
let _e458 = (*p_5);
let _e459 = fract(_e458);
f = ((_e459 * _e459) * (vec2<f32>(3f, 3f) - (_e459 * 2f)));
param_52 = _e457;
let _e464 = hash21_f((&param_52));
param_53 = (_e457 + vec2<f32>(1f, 0f));
let _e466 = hash21_f((&param_53));
let _e468 = f[0u];
param_54 = (_e457 + vec2<f32>(0f, 1f));
let _e471 = hash21_f((&param_54));
param_55 = (_e457 + vec2<f32>(1f, 1f));
let _e473 = hash21_f((&param_55));
let _e474 = f[0u];
let _e477 = f[1u];
return mix(mix(_e464, _e466, _e468), mix(_e471, _e473, _e474), _e477);
}
fn shHalf_f(q_3: ptr<function, vec2<f32>>, side: ptr<function, f32>, m: ptr<function, mat3x3<f32>>, b_3: ptr<function, f32>, gone: ptr<function, f32>) -> vec4<f32> {
var rd: vec3<f32>;
var hit: vec3<f32>;
var o: vec3<f32>;
var ka: vec2<f32>;
var kb: vec2<f32>;
var acc_1: vec4<f32>;
var off: vec2<f32>;
var s: vec3<f32>;
var param_56: vec2<f32>;
var d_2: vec2<f32>;
var e: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var t_1: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: bool;
var param_68: f32;
var g: vec2<f32>;
var param_69: f32;
var phi_6756_: f32;
var phi_6748_: f32;
var phi_6746_: i32;
var phi_1116_: bool;
var phi_6750_: f32;
var phi_6751_: f32;
var phi_1155_: bool;
var phi_1239_: bool;
var phi_1267_: bool;
var phi_1268_: bool;
var phi_6758_: vec2<f32>;
var phi_6768_: f32;
var phi_6764_: f32;
var phi_6769_: f32;
var phi_6765_: f32;
var phi_6760_: f32;
var phi_6759_: i32;
var local: f32;
var phi_6767_: f32;
var phi_6763_: f32;
var phi_1753_: bool;
var phi_6770_: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
let _e481 = (*q_3);
let _e485 = normalize(vec3<f32>(_e481.x, _e481.y, -4.5f));
rd = _e485;
let _e487 = rd[2u];
let _e488 = (-4.5f * _e487);
let _e489 = (_e488 * _e488);
let _e493 = sqrt(max((_e489 + -19.3851f), 0f));
let _e494 = (*side);
let _e501 = (vec3<f32>(0f, 0f, 4.5f) + (_e485 * (_e488 - (((_e494 * _e493) * _e493) / (_e493 + 0.15f)))));
hit = _e501;
let _e503 = (*m);
let _e504 = (normalize(_e501) * _e503);
o = _e504;
let _e505 = shN;
let _e509 = o[2u];
let _e510 = o[2u];
let _e519 = pow(1.618034f, max(2f, floor((log2(max(((_e505 * 7.024815f) * (1f - (_e509 * _e510))), 0.01f)) * 0.72020996f))));
let _e526 = vec2<f32>(floor(((_e519 * 0.4472136f) + 0.5f)), floor(((_e519 * 0.7236068f) + 0.5f)));
let _e528 = shN;
let _e530 = ((_e526 * 2f) / vec2(_e528));
ka = _e530;
let _e535 = ((fract(((_e526 + vec2<f32>(1f, 1f)) * 1.618034f)) - vec2<f32>(0.618034f, 0.618034f)) * 6.2831855f);
kb = _e535;
let _e537 = ka[1u];
let _e539 = ka[0u];
let _e542 = kb[1u];
let _e544 = kb[0u];
let _e549 = ka[1u];
let _e550 = kb[0u];
let _e552 = ka[0u];
let _e553 = kb[1u];
let _e559 = o[1u];
let _e561 = o[0u];
let _e564 = o[2u];
let _e566 = shN;
let _e570 = ((mat2x2<f32>(vec2<f32>(_e537, -(_e539)), vec2<f32>(_e542, -(_e544))) * (1f / ((_e549 * _e550) - (_e552 * _e553)))) * vec2<f32>(atan2(_e559, (_e561 + 0.000001f)), ((_e564 - 1f) + (1f / _e566))));
let _e573 = o[2u];
let _e574 = o[2u];
let _e577 = max((1f - (_e573 * _e574)), 0.02f);
let _e578 = o[2u];
let _e580 = shS;
let _e582 = shS;
let _e587 = hit[2u];
let _e590 = (1f - smoothstep(0.15f, 0.6f, abs(_e587)));
let _e595 = (mix(0.088f, 0.18f, _e590) + (0.4f * (1f - smoothstep(0.1f, 0.35f, _e577))));
let _e596 = mix(0.956f, 0.91f, _e590);
let _e599 = given.uOwn[0i];
phi_6756_ = _e596;
phi_6748_ = _e595;
if (_e599 != 0f) {
let _e601 = shS;
let _e602 = shS;
let _e606 = shS;
let _e608 = shS;
phi_6756_ = (1f - (((1f - _e596) * _e606) * _e608));
phi_6748_ = (_e595 * (_e601 * _e602));
}
let _e612 = phi_6756_;
let _e614 = phi_6748_;
acc_1 = vec4<f32>(0f, 0f, 0f, 0f);
phi_6746_ = 0i;
loop {
let _e616 = phi_6746_;
if (_e616 < 9i) {
let _e631 = (floor((_e570 + vec2<f32>(0.5f, 0.5f))) + vec2<f32>((f32((_e616 - (i32(floor((f32(_e616) / f32(3i)))) * 3i))) - 1f), (f32((_e616 / 3i)) - 1f)));
let _e632 = (_e631 - _e570);
off = vec2<f32>(dot(_e535, _e632), dot(_e530, _e632));
let _e636 = !((abs(_e578) > (1f - ((0.025f * _e580) * _e582))));
phi_1116_ = _e636;
if _e636 {
let _e638 = off[0u];
let _e640 = off[0u];
let _e643 = off[1u];
let _e644 = off[1u];
phi_1116_ = ((((_e577 * _e638) * _e640) + ((_e643 * _e644) / _e577)) > _e614);
}
let _e650 = phi_1116_;
if _e650 {
continue;
}
if _e636 {
phi_6751_ = dot(_e526, _e631);
} else {
let _e652 = o[2u];
if (_e652 > 0f) {
phi_6750_ = f32(_e616);
} else {
let _e655 = shN;
phi_6750_ = ((_e655 - 1f) - f32(_e616));
}
let _e660 = phi_6750_;
phi_6751_ = _e660;
}
let _e662 = phi_6751_;
let _e663 = (_e662 < 0f);
phi_1155_ = _e663;
if !(_e663) {
let _e665 = shN;
phi_1155_ = (_e662 > (_e665 - 0.5f));
}
let _e669 = phi_1155_;
if _e669 {
continue;
}
let _e672 = (6.2831855f * fract((_e662 * 1.618034f)));
let _e675 = shN;
let _e677 = (1f - (((2f * _e662) + 1f) / _e675));
let _e681 = sqrt(max((1f - (_e677 * _e677)), 0f));
let _e686 = vec3<f32>((_e681 * cos(_e672)), (_e681 * sin(_e672)), _e677);
s = _e686;
if (dot(_e686, _e504) < _e612) {
continue;
}
let _e689 = (*m);
let _e690 = s;
s = (_e689 * _e690);
let _e693 = s[2u];
let _e694 = (*side);
let _e696 = (*side);
let _e699 = smoothstep(-0.1f, 0.1f, ((_e693 * _e694) + (0.1f * _e696)));
if (_e699 <= 0f) {
continue;
}
param_56 = vec2<f32>(_e662, 3f);
let _e702 = hash21_f((&param_56));
let _e705 = given.uOwn[4i];
let _e706 = (_e705 < 0f);
phi_1239_ = _e706;
if _e706 {
let _e708 = s[1u];
phi_1239_ = ((_e708 - (0.25f * _e702)) < (-1.3f - (1.5f * _e705)));
}
let _e715 = phi_1239_;
if _e715 {
continue;
}
let _e716 = (_e702 < 0.035f);
phi_1268_ = _e716;
if !(_e716) {
let _e718 = (*gone);
let _e720 = shPart;
let _e722 = ((_e718 > 0f) || (_e720 > 0.5f));
phi_1267_ = _e722;
if _e722 {
let _e723 = s;
let _e727 = (*gone);
phi_1267_ = ((dot(_e723, vec3<f32>(0.62f, 0.62f, 0.3f)) + (0.5f * _e702)) > (0.75f - _e727));
}
let _e731 = phi_1267_;
phi_1268_ = _e731;
}
let _e733 = phi_1268_;
if _e733 {
continue;
}
let _e736 = (0.83f * (0.97f + (0.05f * _e702)));
let _e737 = s[2u];
let _e740 = (4.5f / (4.5f - (_e737 * _e736)));
let _e746 = shS;
let _e747 = (((0.205f + (0.03f * fract((_e702 * 7.7f)))) * _e740) * _e746);
let _e748 = (*q_3);
let _e749 = s;
let _e750 = _e749.xy;
d_2 = (_e748 - ((_e750 * _e736) * _e740));
let _e754 = length(_e750);
if (_e754 > 0.001f) {
let _e756 = s;
phi_6758_ = (_e756.xy / vec2(_e754));
} else {
phi_6758_ = vec2<f32>(0f, 1f);
}
let _e761 = phi_6758_;
e = _e761;
let _e762 = s;
let _e767 = abs(dot(_e762, normalize((vec3<f32>(0f, 0f, 4.5f) - (_e762 * _e736)))));
let _e777 = sqrt(max((1f - (_e767 * _e767)), 0f));
let _e778 = ((0.5f + (0.2f * ((2f * fract((_e702 * 13f))) - 1f))) * _e777);
let _e780 = d_2[0u];
let _e782 = e[1u];
let _e785 = d_2[1u];
let _e787 = e[0u];
let _e790 = d_2;
d_2 = vec2<f32>(((_e780 * _e782) - (_e785 * _e787)), dot(_e790, _e761));
let _e793 = d_2[0u];
param_57 = _e793;
let _e794 = shSq_f((&param_57));
let _e795 = d_2[1u];
param_58 = (_e795 - (_e778 * _e747));
let _e798 = shSq_f((&param_58));
let _e800 = (*b_3);
param_59 = (_e747 + _e800);
let _e802 = shSq_f((&param_59));
if ((_e794 + _e798) > _e802) {
continue;
}
t_1 = vec2<f32>(0f, 0f);
let _e806 = given.uOwn[1i];
if (_e806 > -1f) {
let _e808 = (*side);
let _e810 = d_2;
param_60 = _e810;
param_61 = _e767;
param_62 = _e778;
param_63 = _e747;
let _e811 = (*b_3);
param_64 = _e811;
let _e812 = shRays;
param_65 = _e812;
param_66 = _e702;
param_67 = (_e808 > 0f);
let _e813 = shPar_f((&param_60), (&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
t_1 = _e813;
}
param_68 = -(_e806);
let _e815 = shUp_f((&param_68));
let _e816 = (_e815 > 0f);
phi_6768_ = 0f;
phi_6764_ = 1f;
if _e816 {
let _e817 = d_2;
let _e822 = (0.43f * _e747);
let _e824 = ((_e817 - vec2<f32>(0f, ((0.35f * _e778) * _e747))) / vec2(_e822));
let _e825 = dot(_e824, _e824);
let _e828 = sqrt(max((1f - _e825), 0f));
let _e829 = (*b_3);
let _e832 = shSun[0u];
let _e833 = e[1u];
let _e836 = shSun[1u];
let _e837 = e[0u];
let _e840 = shSun;
let _e843 = vec2<f32>(((_e832 * _e833) - (_e836 * _e837)), dot(_e840.xy, _e761));
let _e846 = length((_e824 - (_e843 * 0.45f)));
let _e847 = dot(_e824, _e843);
let _e848 = t_1;
let _e849 = (2f * (_e829 / _e822));
t_1 = mix(_e848, vec2<f32>((1f - smoothstep((1f - _e849), (1f + _e849), sqrt(_e825))), 0.55f), vec2(_e815));
phi_6768_ = (_e815 * exp(((-(_e846) * _e846) * 22f)));
phi_6764_ = mix(1f, ((0.35f + ((0.9f * (1f - _e828)) * (0.6f - (0.6f * _e847)))) + ((0.5f * smoothstep(0.8f, -0.8f, _e847)) * _e828)), _e815);
}
let _e875 = phi_6768_;
let _e877 = phi_6764_;
let _e880 = given.uOwn[7i];
let _e881 = (_e880 > 0f);
phi_6767_ = _e875;
phi_6763_ = _e877;
if _e881 {
phi_6769_ = _e875;
phi_6765_ = _e877;
phi_6760_ = 0f;
phi_6759_ = 0i;
loop {
let _e883 = phi_6769_;
let _e885 = phi_6765_;
let _e887 = phi_6760_;
let _e889 = phi_6759_;
local = _e887;
local_4 = _e883;
local_5 = _e885;
if (_e889 < 2i) {
let _e891 = f32(_e889);
let _e894 = ((_e702 * 60f) + (2.4f * _e891));
let _e901 = ((0.13f + (0.1f * fract(((_e702 * 31f) + (0.4f * _e891))))) * _e747);
let _e902 = d_2;
let _e914 = (_e902 - (((vec2<f32>((cos(_e894) * 0.55f), (((sin(_e894) * 0.55f) * _e767) + (_e778 * 0.6f))) * _e747) * _e891) * 0.9f));
g = _e914;
let _e916 = (length(_e914) / _e901);
let _e917 = (*b_3);
let _e920 = (*b_3);
let _e928 = ((_e914 / vec2(_e901)) - vec2<f32>(-0.3f, 0.35f));
let _e929 = dot(_e928, _e928);
let _e935 = g[1u];
let _e943 = step(_e916, 1f);
local_1 = (_e883 + ((_e880 * ((3.5f * exp((_e929 * -14f))) + (0.9f * smoothstep(0.35f, 0.9f, (_e916 - ((0.5f * _e935) / _e901)))))) * _e943));
local_2 = (_e885 * (1f - ((0.6f * _e880) * _e943)));
local_3 = max(_e887, -(smoothstep((0.9f - (_e917 / _e901)), (1f + (_e920 / _e901)), _e916)));
continue;
} else {
break;
}
continuing {
let _e1075 = local_1;
phi_6769_ = _e1075;
let _e1078 = local_2;
phi_6765_ = _e1078;
let _e1081 = local_3;
phi_6760_ = _e1081;
phi_6759_ = (_e889 + 1i);
}
}
let _e952 = t_1[0u];
let _e954 = local;
let _e958 = t_1[1u];
t_1 = vec2<f32>(max(_e952, (_e954 * _e880)), _e958);
let _e1086 = local_4;
phi_6767_ = _e1086;
let _e1089 = local_5;
phi_6763_ = _e1089;
}
let _e961 = phi_6767_;
let _e963 = phi_6763_;
let _e965 = t_1[0u];
if (_e965 <= 0.003f) {
continue;
}
let _e967 = s;
let _e968 = shSun;
let _e970 = (0.5f * dot(_e967, _e968));
let _e971 = (0.5f + _e970);
let _e972 = shCool;
let _e973 = shWarm;
let _e983 = shMore;
let _e985 = shTint;
let _e989 = shGlow;
let _e992 = (*side);
let _e998 = given.uKeys;
let _e1003 = shSwept;
let _e1007 = t_1[1u];
let _e1009 = t_1[1u];
let _e1013 = s[2u];
let _e1016 = (((((((mix(_e972, _e973, vec3(_e971)) * ((0.3f + ((1.1f * _e971) * _e971)) + (0.4f * (1f - _e767)))) * _e983) + (_e985 * (_e970 + 0.75f))) + ((_e989 * (_e970 + 0.9f)) * select(0.6f, 1f, (_e992 > 0f)))) * ((1f + ((0.5f * _e998) * step(0.6f, _e702))) * _e1003)) * (0.75f + ((0.6f * _e1007) * _e1009))) * mix(0.6f, 1.75f, smoothstep(-0.45f, 0f, _e1013)));
phi_1753_ = _e816;
if !(_e816) {
phi_1753_ = _e881;
}
let _e1019 = phi_1753_;
phi_6770_ = _e1016;
if _e1019 {
let _e1021 = shWarm;
let _e1030 = given.uOwn[2i];
param_69 = _e1030;
let _e1031 = shUp_f((&param_69));
let _e1035 = shSwept;
phi_6770_ = ((_e1016 * _e963) + ((((((_e1021 * 0.5f) + vec3<f32>(0.55f, 0.6f, 0.6f)) * _e961) * (0.35f + (0.65f * _e971))) * (1f - (0.4f * _e1031))) * _e1035));
}
let _e1039 = phi_6770_;
let _e1040 = t_1[0u];
let _e1046 = acc_1[3u];
let _e1054 = acc_1;
acc_1 = (_e1054 + (vec4<f32>(_e1039.x, _e1039.y, _e1039.z, 1f) * ((1f - _e1046) * ((_e1040 * _e699) * (0.65f + (0.35f * _e777))))));
let _e1056 = acc_1[3u];
if (_e1056 > 0.97f) {
break;
}
continue;
} else {
break;
}
continuing {
phi_6746_ = (_e616 + 1i);
}
}
let _e1059 = acc_1;
return _e1059;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e451 = (*x_3);
let _e453 = (clamp(_e451, 0f, 1f) * 15f);
let _e455 = i32(floor(_e453));
let _e458 = given.uBands[_e455];
let _e463 = given.uBands[min((_e455 + 1i), 15i)];
return mix(_e458, _e463, fract(_e453));
}
fn shForm_f(q_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var phi_6811_: vec2<f32>;
let _e453 = given.uOwn[6i];
if (_e453 == 0f) {
let _e455 = (*q_4);
phi_6811_ = _e455;
} else {
let _e456 = (*q_4);
phi_6811_ = (_e456 * exp2(((vec2<f32>(0.75f, -0.3f) * _e453) - (vec2<f32>(0.3f, 0.3f) * min(_e453, 0f)))));
}
let _e464 = phi_6811_;
return _e464;
}
fn shHead_f(col_2: ptr<function, vec3<f32>>, q_5: ptr<function, vec2<f32>>, m_1: ptr<function, mat3x3<f32>>, b_4: ptr<function, f32>, gone_1: ptr<function, f32>, kindC: ptr<function, vec3<f32>>, kindL: ptr<function, f32>, wave: ptr<function, f32>) -> vec3<f32> {
var param_70: vec2<f32>;
var param_71: f32;
var w0_: vec2<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var f_1: vec4<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: mat3x3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var f2_: vec4<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: mat3x3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var u_1: vec2<f32>;
var g_1: vec2<f32>;
var phi_6812_: f32;
var phi_6813_: f32;
var phi_6814_: f32;
let _e487 = (*q_5);
param_70 = _e487;
let _e488 = shForm_f((&param_70));
(*q_5) = _e488;
let _e489 = (*q_5);
let _e490 = length(_e489);
let _e491 = shS;
if (_e490 > (1.11f + (0.3f * max((_e491 - 1f), 0f)))) {
let _e497 = (*col_2);
return _e497;
}
let _e498 = (*col_2);
let _e499 = (*col_2);
let _e503 = given.uOwn[2i];
param_71 = _e503;
let _e504 = shUp_f((&param_71));
let _e511 = (*gone_1);
let _e513 = shPart;
if ((_e511 > 0f) || (_e513 > 0.5f)) {
let _e516 = (*q_5);
phi_6812_ = (0.6f * (1f - smoothstep(-0.35f, 0.25f, dot(_e516, vec2<f32>(0.7f, 0.7f)))));
} else {
phi_6812_ = 1f;
}
let _e522 = phi_6812_;
(*col_2) = mix(_e498, (_e499 * vec3<f32>(0.34f, 0.36f, 0.3f)), vec3((((0.85f * (1f - (0.8f * _e504))) * (1f - smoothstep(0.5f, 1.02f, _e490))) * _e522)));
let _e526 = (*q_5);
let _e527 = (_e526 * vec2<f32>(1.0752689f, 1.0752689f));
w0_ = _e527;
let _e529 = w0_[0u];
let _e533 = w0_[1u];
param_72 = vec2<f32>((0.5f + (0.46f * _e529)), (0.5f - (0.46f * _e533)));
let _e537 = piece_f((&param_72));
let _e538 = _e537.xyz;
let _e542 = given.uKind[3i];
let _e545 = given.uPhrase;
let _e548 = w0_[1u];
shGlow = ((_e538 * _e538) + ((((_e542 * _e542) * _e545) * 0.7f) * smoothstep(0.2f, 0.9f, _e548)));
let _e553 = given.uEnergy;
let _e555 = shGlow;
shGlow = (_e555 * (0.5f + _e553));
let _e557 = (*kindC);
let _e558 = (*kindC);
let _e560 = (*kindL);
shTint = (((_e557 * _e558) * _e560) * 0.75f);
param_73 = _e503;
let _e563 = shUp_f((&param_73));
let _e566 = given.uOwn[5i];
let _e567 = -(_e566);
param_74 = _e567;
let _e568 = shUp_f((&param_74));
let _e570 = max(_e563, (0.85f * _e568));
if (_e570 > 0f) {
let _e573 = (1f - (0.85f * _e570));
let _e574 = shGlow;
shGlow = (_e574 * _e573);
let _e576 = shTint;
shTint = (_e576 * _e573);
}
let _e580 = w0_[1u];
param_75 = (0.5f + (0.5f * _e580));
let _e583 = band_f((&param_75));
shMore = (1.05f + ((0.35f + (0.6f * _e553)) * _e583));
let _e586 = (*wave);
let _e591 = given.uCue;
param_76 = (((dot(_e527, vec2<f32>(0.85f, 0.5f)) + 1.3f) - (2.6f * (1f - _e591))) * 2.2f);
let _e596 = shSq_f((&param_76));
shSwept = (1f + ((1.6f * _e586) * exp(-(_e596))));
let _e601 = (*gone_1);
param_77 = _e601;
let _e602 = shUp_f((&param_77));
let _e606 = given.uHits;
let _e608 = (*gone_1);
param_78 = _e608;
let _e609 = shUp_f((&param_78));
param_79 = ((distance(_e527, vec2((0.64f - (2f * _e609)))) - (1.5f * (1f - _e606))) * 3.2f);
let _e618 = shSq_f((&param_79));
let _e622 = shSwept;
shSwept = (_e622 + (((1.3f + (3f * _e602)) * _e606) * exp(-(_e618))));
let _e624 = (*q_5);
param_80 = _e624;
param_81 = 1f;
let _e625 = (*m_1);
param_82 = _e625;
let _e626 = (*b_4);
param_83 = _e626;
let _e627 = (*gone_1);
param_84 = _e627;
let _e628 = shHalf_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
f_1 = _e628;
let _e631 = f_1[3u];
let _e634 = (_e628.xyz / vec3(max(_e631, 0.001f)));
let _e635 = f_1[3u];
if (_e635 > 0.96f) {
return _e634;
}
let _e639 = given.uOwn[3i];
param_85 = -(_e639);
let _e641 = shUp_f((&param_85));
let _e643 = (1f - (2f * _e641));
if (_e643 > 0f) {
let _e645 = (*b_4);
let _e647 = (*q_5);
param_86 = _e647;
param_87 = -1f;
let _e648 = (*m_1);
param_88 = _e648;
param_89 = (_e645 * 1.3f);
let _e649 = (*gone_1);
param_90 = _e649;
let _e650 = shHalf_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
f2_ = _e650;
let _e651 = (*col_2);
let _e654 = f2_[3u];
let _e658 = f2_[3u];
(*col_2) = mix(_e651, (_e650.xyz / vec3(max(_e654, 0.001f))), vec3(((_e658 * 0.8f) * _e643)));
}
let _e664 = (*q_5)[1u];
let _e666 = (*q_5)[0u];
let _e668 = atan2(_e664, (_e666 + 0.000001f));
let _e670 = (_e668 * 10.663381f);
let _e671 = floor(_e670);
param_91 = ((_e671 - (floor((_e671 / 67f)) * 67f)) + 5f);
let _e677 = hash11_f((&param_91));
let _e681 = (0.84f * sqrt((1f - (_e677 * _e677))));
let _e682 = (*gone_1);
let _e684 = shPart;
phi_6813_ = _e681;
if ((_e682 > 0f) || (_e684 > 0.5f)) {
let _e687 = (*q_5);
let _e692 = (*gone_1);
phi_6813_ = (_e681 * step(dot((_e687 / vec2(max(_e490, 0.001f))), vec2<f32>(0.7f, 0.7f)), (0.75f - _e692)));
}
let _e697 = phi_6813_;
let _e700 = given.uOwn[4i];
let _e701 = (_e700 < 0f);
phi_6814_ = _e697;
if _e701 {
let _e702 = (*q_5)[1u];
phi_6814_ = (_e697 * smoothstep(0f, 0.1f, (((_e702 / max(_e490, 0.001f)) + 1.15f) + (1.2f * _e700))));
}
let _e711 = phi_6814_;
let _e718 = abs(((fract(_e670) - 0.5f) - (0.25f * sin((_e677 * 50f)))));
let _e727 = (((_e490 - 0.1f) - (0.1f * fract((_e677 * 13f)))) * 13.333333f);
let _e731 = sqrt(max((1f - (_e727 * _e727)), 0f));
let _e733 = (0.0032f + (0.0065f * _e731));
let _e734 = (*b_4);
let _e737 = (*b_4);
let _e741 = (*b_4);
let _e750 = shWarm;
let _e758 = (*q_5);
let _e765 = (*col_2);
let _e766 = (*kindC);
let _e767 = (*kindL);
let _e772 = given.uMic;
(*col_2) = mix(_e765, ((mix((mix(vec3<f32>(0.62f, 0.53f, 0.27f), (_e750 * 0.45f), vec3((max(max(_e566, _e567), abs(_e503)) * 0.8f))) * (0.45f + (0.35f * dot(_e758, vec2<f32>(-0.6f, 0.7f))))), vec3<f32>(0.1f, 0.05f, 0.016f), vec3(_e731)) + ((_e766 * _e767) * 0.08f)) + (vec3<f32>(0.2f, 0.15f, 0.06f) * _e772)), vec3((((clamp((((_e733 + _e734) - ((_e718 * 0.093778886f) * _e490)) / (2f * _e737)), 0f, 1f) * min(1f, ((_e733 / _e741) + 0.1f))) * (1f - smoothstep((_e711 - 0.1f), _e711, _e490))) * (0.75f + (0.2f * _e731)))));
let _e780 = (_e490 * 11.764706f);
let _e781 = (*q_5);
let _e788 = (*col_2);
let _e789 = (*kindC);
let _e790 = (*kindL);
let _e794 = (*b_4);
let _e797 = (*b_4);
(*col_2) = mix(_e788, (mix(vec3<f32>(0.42f, 0.36f, 0.2f), vec3<f32>(0.1f, 0.065f, 0.025f), vec3(smoothstep(0.1f, 1f, (_e780 + (4f * dot(_e781, vec2<f32>(0.6f, -0.8f))))))) + ((_e789 * _e790) * 0.14f)), vec3((1f - smoothstep((0.85f - (_e794 * 10f)), (1f + (_e797 * 10f)), _e780))));
if _e701 {
let _e804 = (*q_5)[0u];
let _e805 = (*q_5)[1u];
let _e807 = atan2(_e804, (_e805 + 0.35f));
param_92 = vec2<f32>((_e807 * 26f), (_e490 * 1.5f));
let _e811 = noise_f((&param_92));
param_93 = vec2<f32>((_e807 * 70f), (_e490 * 3f));
let _e816 = noise_f((&param_93));
let _e818 = ((_e811 * 0.6f) + (0.4f * _e816));
let _e819 = (*col_2);
let _e820 = shCool;
let _e821 = shWarm;
let _e822 = (*q_5)[0u];
let _e824 = shSun[0u];
let _e835 = shMore;
let _e846 = (*q_5)[1u];
(*col_2) = mix(_e819, ((mix(_e820, _e821, vec3(clamp((0.5f - (_e822 * sign(-(_e824)))), 0f, 1f))) * (0.15f + (_e818 * _e818))) * _e835), vec3((((((1f - smoothstep(0.75f, 0.97f, (_e490 + (0.1f * _e818)))) * smoothstep(1.15f, 0.75f, (abs(_e807) + (0.2f * _e818)))) * step(-0.2f, _e846)) * clamp((-2f * _e700), 0f, 1f)) * (0.35f + (0.6f * _e818)))));
let _e857 = (*q_5);
u_1 = ((_e857 - vec2<f32>(0f, -0.14f)) / (vec2<f32>(0.33f, 0.36f) * (0.3f - (0.7f * _e700))));
let _e864 = u_1[1u];
let _e868 = u_1[0u];
u_1[0u] = (_e868 * (1f + (0.22f * _e864)));
let _e870 = u_1;
let _e871 = dot(_e870, _e870);
let _e872 = u_1[0u];
let _e873 = u_1[1u];
let _e874 = u_1[1u];
let _e883 = u_1[1u];
let _e885 = u_1[0u];
let _e887 = u_1[0u];
let _e889 = ((_e883 * 3.6f) - ((0.5f * _e885) * _e887));
let _e890 = floor(_e889);
g_1 = vec2<f32>(((asin(clamp((_e872 / sqrt(max((1f - (_e873 * _e874)), 0.05f))), -1f, 1f)) * 2.2f) + (0.5f * (_e890 - (floor((_e890 / 2f)) * 2f)))), _e889);
let _e899 = g_1[1u];
let _e902 = g_1[0u];
let _e909 = shCool;
let _e911 = shWarm;
let _e913 = u_1[0u];
let _e915 = shSun[0u];
let _e929 = (*col_2);
let _e930 = (*b_4);
let _e933 = (*b_4);
(*col_2) = mix(_e929, ((((_e909 * 0.1f) + ((_e911 * vec3<f32>(0.16f, 0.2f, 0.1f)) * clamp((0.6f - (((0.6f * _e913) * sign(_e915)) * -1f)), 0f, 1f))) * (0.35f + smoothstep(0.05f, 0.75f, ((fract(_e899) - (1.3f * abs((fract(_e902) - 0.5f)))) + 0.3f)))) * (1.2f - (0.8f * _e871))), vec3(((1f - smoothstep((1f - (5f * _e930)), (1f + (5f * _e933)), _e871)) * clamp((-3f * _e700), 0f, 1f))));
}
let _e943 = (*col_2);
let _e944 = f_1[3u];
return mix(_e943, _e634, vec3((_e944 * 0.95f)));
}
fn shTurn_f(a_1: ptr<function, f32>, tip: ptr<function, f32>) -> mat3x3<f32> {
let _e452 = (*a_1);
let _e453 = cos(_e452);
let _e454 = (*a_1);
let _e455 = sin(_e454);
let _e456 = (*tip);
let _e457 = cos(_e456);
let _e458 = (*tip);
let _e459 = sin(_e458);
return mat3x3<f32>(vec3<f32>(_e453, (_e459 * _e455), (-(_e457) * _e455)), vec3<f32>(0f, _e457, _e459), vec3<f32>(_e455, (-(_e459) * _e453), (_e457 * _e453)));
}
fn shStem_f(col_3: ptr<function, vec3<f32>>, q_6: ptr<function, vec2<f32>>, R_1: ptr<function, f32>, sway: ptr<function, f32>, px_1: ptr<function, f32>, side_1: ptr<function, f32>) -> vec3<f32> {
let _e457 = (*q_6)[0u];
let _e458 = (*sway);
let _e461 = (*q_6)[1u];
let _e464 = (*q_6)[1u];
let _e466 = (*q_6)[1u];
let _e468 = ((_e457 + ((_e458 * 1.2f) * _e461)) - ((0.12f * _e464) * _e466));
let _e469 = (*R_1);
let _e471 = (*R_1);
let _e473 = (*R_1);
let _e475 = (*q_6)[1u];
let _e478 = ((0.034f * _e469) - ((0.012f * _e471) * smoothstep((-1.3f * _e473), 0f, _e475)));
let _e479 = shWarm;
let _e483 = (*side_1);
let _e489 = (*side_1);
let _e495 = (*col_3);
let _e496 = (*px_1);
let _e498 = (*px_1);
let _e503 = (*q_6)[1u];
let _e504 = (*R_1);
return mix(_e495, (mix(vec3<f32>(0.045f, 0.06f, 0.014f), (_e479 * vec3<f32>(0.4f, 0.42f, 0.15f)), vec3(smoothstep(0.1f, 1f, ((-(_e468) / _e478) * _e483)))) * (0.8f + (0.4f * smoothstep(0.6f, 1f, ((_e468 / _e478) * _e489))))), vec3(((1f - smoothstep((_e478 - _e496), (_e478 + _e498), abs(_e468))) * step(_e503, (-0.08f * _e504)))));
}
fn shFar_f(col_4: ptr<function, vec3<f32>>, q_7: ptr<function, vec2<f32>>, R_2: ptr<function, f32>, b_5: ptr<function, f32>, lean: ptr<function, f32>, kindC_1: ptr<function, vec3<f32>>, kindL_1: ptr<function, f32>) -> vec3<f32> {
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
let _e461 = (*q_7)[0u];
let _e462 = (*lean);
let _e464 = (*q_7)[1u];
let _e467 = (*q_7)[1u];
let _e469 = (*q_7)[1u];
let _e472 = (*col_4);
let _e473 = (*R_2);
let _e475 = (*b_5);
let _e478 = (*R_2);
let _e480 = (*b_5);
let _e487 = (*R_2);
let _e489 = (*q_7)[1u];
(*col_4) = mix(_e472, vec3<f32>(0.04f, 0.055f, 0.012f), vec3(((0.7f * (1f - smoothstep(((0.025f * _e473) - (_e475 * 0.8f)), ((0.025f * _e478) + (_e480 * 0.8f)), abs(((_e461 - (_e462 * _e464)) - ((0.1f * _e467) * _e469)))))) * (1f - smoothstep(-(_e487), 0f, _e489)))));
let _e495 = (*q_7);
param_94 = _e495;
let _e496 = shForm_f((&param_94));
let _e497 = (*R_2);
(*q_7) = (_e496 / vec2(_e497));
let _e500 = (*R_2);
let _e501 = (*b_5);
(*b_5) = (_e501 / _e500);
let _e503 = (*q_7);
let _e504 = (*q_7);
let _e505 = dot(_e503, _e504);
if (_e505 > 2.5f) {
let _e507 = (*col_4);
return _e507;
}
let _e508 = (*q_7)[0u];
let _e510 = (*q_7)[1u];
let _e513 = (*q_7)[1u];
let _e515 = (*q_7)[0u];
let _e522 = (*R_2);
param_95 = ((vec2<f32>(((_e508 * 0.8f) + (_e510 * 0.6f)), ((_e513 * 0.8f) - (_e515 * 0.6f))) * (8f + (4f * _e505))) + vec2((_e522 * 70f)));
let _e526 = noise_f((&param_95));
let _e527 = (*b_5);
let _e529 = (*b_5);
let _e549 = (*q_7);
let _e553 = clamp((0.5f + (0.5f * dot(_e549, vec2<f32>(-0.65f, 0.65f)))), 0f, 1f);
let _e554 = shCool;
let _e555 = shWarm;
let _e562 = (*kindC_1);
let _e563 = (*kindC_1);
let _e565 = (*kindL_1);
let _e571 = (*q_7)[1u];
param_96 = (0.5f + (0.5f * _e571));
let _e574 = band_f((&param_96));
let _e578 = (*col_4);
return mix(_e578, (((mix(_e554, _e555, vec3(_e553)) * (0.2f + ((0.8f * _e553) * _e553))) + (((_e562 * _e563) * _e565) * (0.25f + (0.9f * _e553)))) + vec3((_e574 * 0.12f))), vec3(clamp((((1f - smoothstep((0.94f - _e527), (1.06f + _e529), (sqrt(_e505) + (0.03f * (_e526 - 0.5f))))) * ((0.1f + ((0.6f * _e505) * _e505)) + (0.08f * _e526))) * (1f - (0.5f * exp((_e505 * -25f))))), 0f, 1f)));
}
fn shField_f(col_5: ptr<function, vec3<f32>>, p_6: ptr<function, vec2<f32>>, sway_1: ptr<function, f32>) -> vec3<f32> {
var param_97: f32;
var param_98: f32;
var q_8: vec2<f32>;
var param_99: vec3<f32>;
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var phi_6832_: i32;
var phi_6833_: f32;
var phi_4653_: bool;
var phi_6836_: f32;
var phi_6837_: f32;
var phi_6838_: f32;
let _e473 = given.uOwn[3i];
if (_e473 <= 0f) {
let _e475 = (*col_5);
return _e475;
}
phi_6832_ = 0i;
loop {
let _e477 = phi_6832_;
if (_e477 < 13i) {
let _e479 = f32(_e477);
let _e480 = (_e479 * 0.083333336f);
param_97 = ((_e479 * 1.31f) + 2.7f);
let _e483 = hash11_f((&param_97));
let _e486 = clamp(((_e473 * 14f) - _e479), 0f, 1f);
let _e489 = (0.4f * _e483);
let _e491 = (mix(0.026f, 0.11f, (_e480 * _e480)) * (0.8f + _e489));
if (_e486 <= 0f) {
continue;
}
let _e493 = (_e477 < 5i);
if _e493 {
phi_6833_ = fract(((_e479 * 0.618034f) + 0.31f));
} else {
let _e497 = (_e479 * 3f);
let _e501 = (_e497 - (floor((_e497 / 8f)) * 8f));
let _e503 = ((_e501 + 0.3f) + _e489);
phi_6833_ = (((_e503 * 0.1025f) + (0.23f * step(2.5f, _e501))) - 0.05f);
}
let _e511 = phi_6833_;
let _e513 = shAsp;
param_98 = (_e479 + 9.7f);
let _e518 = hash11_f((&param_98));
let _e521 = (0.3f + _e480);
let _e524 = (*p_6);
let _e525 = (*sway_1);
let _e532 = (_e524 - vec2<f32>((((_e511 - 0.5f) * (_e513 + 0.1f)) + (_e525 * _e521)), ((mix(0f, -0.17f, _e480) + ((0.2f * (_e518 - 0.35f)) * _e521)) - (0.6f * (1f - _e486)))));
q_8 = _e532;
let _e534 = q_8[0u];
let _e538 = (abs(_e534) > ((2.2f * _e491) + 0.05f));
phi_4653_ = _e538;
if !(_e538) {
let _e541 = q_8[1u];
phi_4653_ = (_e541 > (2f * _e491));
}
let _e545 = phi_4653_;
if _e545 {
continue;
}
let _e552 = (_e477 - (i32(floor((f32(_e477) / f32(4i)))) * 4i));
if (_e552 == 0i) {
let _e555 = given.uDrone;
phi_6838_ = _e555;
} else {
if (_e552 == 1i) {
let _e558 = given.uPad;
phi_6837_ = _e558;
} else {
if (_e552 == 2i) {
let _e561 = given.uTexture;
phi_6836_ = _e561;
} else {
let _e563 = given.uPhrase;
phi_6836_ = _e563;
}
let _e565 = phi_6836_;
phi_6837_ = _e565;
}
let _e567 = phi_6837_;
phi_6838_ = _e567;
}
let _e569 = phi_6838_;
if _e493 {
let _e574 = (*col_5);
param_99 = _e574;
param_100 = _e532;
param_101 = _e491;
param_102 = (0.004f + (_e491 * 0.08f));
param_103 = (0.16f * (_e483 - 0.5f));
let _e577 = given.uKind[_e552];
param_104 = _e577;
param_105 = _e569;
let _e578 = shFar_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
(*col_5) = _e578;
continue;
}
let _e583 = given.uRes[1u];
let _e585 = (*col_5);
param_106 = _e585;
param_107 = _e532;
param_108 = _e491;
param_109 = (0.1f * (_e483 - 0.5f));
param_110 = (0.7f / _e583);
param_111 = 1f;
let _e586 = shStem_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
(*col_5) = _e586;
let _e588 = (_e532 / vec2(_e491));
param_112 = _e588;
let _e589 = shForm_f((&param_112));
let _e591 = shS;
param_113 = (_e591 - 1f);
let _e593 = shUp_f((&param_113));
if (dot(_e589, _e589) < (1.08f + _e593)) {
shFq = _e588;
shFR = _e491;
shFk = _e552;
shFh = _e483;
shFl = _e569;
}
continue;
} else {
break;
}
continuing {
phi_6832_ = (_e477 + 1i);
}
}
let _e597 = (*col_5);
return _e597;
}
fn shGround_f(col_6: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>, s_1: ptr<function, vec2<f32>>, head: ptr<function, vec2<f32>>, land: ptr<function, f32>) -> vec3<f32> {
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var w: vec4<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var h_2: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: vec2<f32>;
var phi_3447_: bool;
var phi_6817_: vec3<f32>;
let _e466 = (*s_1);
let _e467 = length(_e466);
let _e469 = (*p_7)[0u];
let _e473 = (*p_7)[1u];
param_114 = vec2<f32>(((_e469 * 2.1f) + 3f), (_e473 * 1.7f));
let _e476 = noise_f((&param_114));
let _e478 = (*p_7);
param_115 = ((_e478 * 5.3f) + vec2<f32>(9f, 9f));
let _e481 = noise_f((&param_115));
let _e483 = ((_e476 * 0.6f) + (0.4f * _e481));
let _e484 = (*p_7)[0u];
let _e485 = shAsp;
let _e488 = (*p_7)[1u];
let _e491 = (*p_7);
param_116 = (_e491 * 6f);
let _e493 = noise_f((&param_116));
let _e494 = (*p_7);
param_117 = ((_e494 * 5f) + vec2<f32>(20f, 20f));
let _e497 = noise_f((&param_117));
param_118 = (vec2<f32>((0.5f + (_e484 / _e485)), (0.5f - _e488)) + ((vec2<f32>(_e493, _e497) - vec2<f32>(0.5f, 0.5f)) * 0.16f));
let _e502 = piece_f((&param_118));
w = _e502;
let _e503 = (*p_7);
let _e504 = (*head);
let _e509 = given.uHits;
let _e512 = ((length((_e503 - _e504)) - 0.2f) - (0.6f * (1f - _e509)));
let _e517 = (_e509 * exp(((-(_e512) * _e512) * 60f)));
let _e520 = given.uOwn[2i];
if (_e520 < 0f) {
let _e522 = (*p_7)[1u];
let _e532 = given.uKind[1i];
let _e535 = given.uPad;
let _e539 = (*p_7)[1u];
let _e541 = abs((_e539 + 0.25f));
let _e547 = (*p_7);
let _e548 = (_e547 * 46f);
param_119 = (floor(_e548) + vec2<f32>(11f, 11f));
let _e551 = hash22_f((&param_119));
h_2 = _e551;
let _e559 = h_2[0u];
let _e562 = h_2[1u];
let _e564 = h_2[1u];
let _e570 = given.uTime;
let _e571 = h_2[1u];
let _e574 = h_2[0u];
let _e577 = sin(((_e570 * (0.3f + _e571)) + (_e574 * 40f)));
let _e582 = given.uHigh;
let _e587 = (*p_7)[1u];
let _e599 = given.uLevel;
let _e607 = (*s_1);
param_120 = (_e607 * 34f);
let _e609 = noise_f((&param_120));
let _e616 = (*col_6);
let _e617 = (*land);
(*col_6) = mix(_e616, mix(((((mix(vec3<f32>(0.012f, 0.02f, 0.045f), vec3<f32>(0.002f, 0.004f, 0.014f), vec3(clamp((_e522 + 0.5f), 0f, 1f))) * (0.7f + (0.6f * _e483))) + (((_e532 * _e532) * (0.02f + (0.12f * _e535))) * exp((_e541 * -5f)))) + ((vec3<f32>(0.8f, 0.9f, 1.1f) * ((step(0.72f, _e559) * smoothstep((0.02f + ((0.12f * _e562) * _e564)), 0f, length(((fract(_e548) - vec2<f32>(0.5f, 0.5f)) - ((_e551 - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * ((0.4f + (_e577 * 0.3f)) + (0.3f * _e582)))) * smoothstep(-0.3f, 0f, _e587))) + (vec3<f32>(0.75f, 0.85f, 1f) * (((0.05f * exp((_e467 * -4f))) + ((0.1f * exp((_e467 * -14f))) * (0.6f + (0.6f * _e599)))) + ((1.1f * (1f - smoothstep(0.066f, 0.07f, _e467))) * (0.7f + (0.4f * _e609)))))), vec3<f32>(0.002f, 0.004f, 0.006f), vec3(_e617)), vec3(-(_e520)));
}
let _e625 = given.uOwn[5i];
if (_e625 < 0f) {
let _e627 = (*p_7);
let _e628 = (*head);
let _e630 = length((_e627 - _e628));
let _e632 = given.uVar;
let _e634 = select(0.31f, 0.46f, (_e632 < 0.5f));
let _e636 = smoothstep(_e634, (_e634 + 0.006f), _e630);
let _e640 = given.uKind[0i];
let _e641 = (_e640 * _e640);
let _e644 = (*p_7)[1u];
let _e655 = given.uKind[4i];
let _e656 = (_e655 * _e655);
let _e660 = max((_e630 - _e634), 0f);
let _e666 = given.uLevel;
let _e686 = _e502.xyz;
let _e694 = (*col_6);
let _e696 = (*land);
(*col_6) = mix(_e694, mix(((mix((((((_e641 * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (0.5f + (0.6f * clamp((0.5f - _e644), 0f, 1f)))) * (0.75f + (0.5f * _e483))) + ((((_e656 + vec3<f32>(0.06f, 0.06f, 0.06f)) * 0.55f) * exp((_e660 * -5f))) * (0.75f + (0.4f * _e666)))), (((_e656 + vec3<f32>(0.05f, 0.05f, 0.05f)) * (1.5f + (0.5f * clamp((1f - (_e630 * 2f)), 0f, 1f)))) * (0.92f + (0.16f * _e483))), vec3((1f - _e636))) * (1f + (0.6f * _e517))) + ((((_e686 * _e686) * 0.4f) * (0.2f + _e483)) * (1.5f - _e636))), (_e641 * 0.06f), vec3(_e696)), vec3(-(_e625)));
}
if (_e625 > 0f) {
let _e705 = given.uKind[0i];
let _e706 = (_e705 * _e705);
let _e709 = given.uKind[1i];
let _e713 = (*p_7)[1u];
let _e725 = given.uKind[4i];
let _e734 = given.uLevel;
let _e741 = given.uPad;
let _e745 = ((mix(((_e709 * _e709) * 0.8f), (_e706 * 0.35f), vec3(smoothstep(-0.45f, 0.5f, ((_e713 + (0.3f * _e483)) - 0.15f)))) * (0.7f + (0.6f * _e483))) + (((((_e725 * _e725) * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.5f * exp((_e467 * -3.2f))) * (0.7f + (0.4f * _e734)))) + (((_e709 * 0.1f) * _e741) * _e483)));
let _e746 = (*land);
let _e747 = (_e746 >= 0f);
phi_3447_ = _e747;
if _e747 {
let _e749 = given.uVar;
phi_3447_ = (_e749 > 0.5f);
}
let _e752 = phi_3447_;
phi_6817_ = _e745;
if _e752 {
phi_6817_ = (_e745 + ((_e725 * 0.9f) * (1f - smoothstep(0.076f, 0.108f, _e467))));
}
let _e759 = phi_6817_;
let _e760 = (*col_6);
let _e762 = (*land);
(*col_6) = mix(_e760, mix(_e759, (_e706 * 0.1f), vec3((_e762 * 0.3f))), vec3((_e625 * (1f + min(_e520, 0f)))));
}
if (_e520 > 0f) {
let _e774 = given.uKind[1i];
param_121 = _e625;
let _e777 = shUp_f((&param_121));
let _e781 = (*p_7);
param_122 = (_e781 * 170f);
let _e783 = noise_f((&param_122));
let _e788 = (*p_7);
let _e789 = (*p_7);
let _e802 = given.uKind[0i];
let _e805 = (*land);
let _e807 = (*p_7)[1u];
let _e817 = w[3u];
let _e822 = w[3u];
let _e833 = given.uKind[4i];
let _e842 = given.uDrone;
let _e844 = (*p_7)[1u];
let _e849 = (*col_6);
(*col_6) = mix(_e849, ((((mix(vec3<f32>(1.45f, 1.38f, 1.22f), ((_e774 * _e774) * 1.6f), vec3((0.75f * _e777))) * (((0.93f + ((0.1f * _e783) * (0.5f + _e483))) * (1f - (0.3f * dot(_e788, _e789)))) + (0.12f * exp((_e467 * -3f))))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e802 * 0.6f)), vec3(((0.5f * _e805) + (0.35f * smoothstep(0.1f, -0.5f, _e807)))))) * (mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + ((_e502.xyz * 0.65f) / vec3(max(_e817, 0.02f)))), vec3((clamp((_e822 * 1.2f), 0f, 1f) * (0.45f + (0.4f * _e483))))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e833) * (0.4f * _e517))))) * (vec3<f32>(1f, 1f, 1f) - ((((vec3<f32>(1f, 1f, 1f) - _e802) * 0.22f) * _e842) * smoothstep(0.1f, -0.5f, _e844)))), vec3(_e520));
}
let _e852 = (*col_6);
return _e852;
}
fn shDusk_f(p_8: ptr<function, vec2<f32>>, sun_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_2: vec2<f32>;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
let _e457 = (*p_8);
let _e458 = (*sun_1);
let _e459 = (_e457 - _e458);
s_2 = _e459;
let _e460 = length(_e459);
let _e462 = (*p_8)[1u];
let _e463 = (_e462 + 0.2f);
let _e471 = (*p_8)[0u];
let _e473 = (*p_8)[1u];
let _e477 = given.uTime;
let _e480 = (*p_8)[1u];
let _e482 = (*p_8)[0u];
param_123 = vec2<f32>((((_e471 * 1.7f) + (_e473 * 3f)) - (_e477 * 0.004f)), ((_e480 * 10f) + _e482));
let _e485 = noise_f((&param_123));
let _e486 = (*p_8)[1u];
let _e488 = (_e485 * smoothstep(-0.2f, 0.3f, _e486));
let _e491 = given.uKind[1i];
let _e494 = given.uPad;
let _e503 = given.uKind[0i];
let _e506 = given.uDrone;
let _e509 = abs(_e463);
let _e517 = given.uKind[3i];
let _e520 = given.uPhrase;
let _e529 = given.uSpace;
let _e535 = given.uLevel;
let _e541 = s_2[1u];
let _e549 = (*p_8)[0u];
let _e555 = (*p_8)[0u];
let _e564 = (*p_8)[1u];
let _e570 = (*p_8)[0u];
let _e572 = (*p_8)[1u];
let _e575 = (*p_8)[1u];
param_124 = vec2<f32>(((_e570 * 9f) + (_e572 * 2f)), ((_e575 * 0.7f) + 3f));
let _e579 = noise_f((&param_124));
let _e580 = (*p_8)[0u];
let _e582 = (*p_8)[1u];
param_125 = vec2<f32>(((_e580 * 23f) - (_e582 * 5f)), 7f);
let _e586 = noise_f((&param_125));
let _e588 = (_e579 + (0.5f * _e586));
let _e590 = given.uCue;
let _e591 = (*p_8)[0u];
param_126 = (((_e591 + 1.1f) - (2.2f * (1f - _e590))) * 3f);
let _e597 = shSq_f((&param_126));
let _e609 = (*p_8)[1u];
return mix(mix((((((mix(mix(vec3<f32>(0.5f, 0.24f, 0.13f), vec3<f32>(0.055f, 0.075f, 0.14f), vec3(smoothstep(-0.05f, 0.5f, _e463))), vec3<f32>(0.018f, 0.03f, 0.07f), vec3(smoothstep(0.25f, 0.75f, _e463))) + (((vec3<f32>(0.05f, 0.035f, 0.05f) + (((_e491 * _e491) * _e494) * 0.35f)) * _e488) * _e488)) + ((((_e503 * _e503) * _e506) * 0.22f) * exp((_e509 * -9f)))) + ((((_e517 * _e517) * _e520) * 0.35f) * exp((_e460 * -6f)))) + ((vec3<f32>(0.75f, 0.32f, 0.1f) * exp((-(_e460) * mix(5.5f, 3.7f, _e529)))) * (0.6f + (0.3f * _e535)))) + (mix(vec3<f32>(0.9f, 0.4f, 0.14f), vec3<f32>(1.15f, 0.82f, 0.46f), vec3(smoothstep(-0.09f, 0.07f, _e541))) * (1f - smoothstep(0.076f, 0.108f, _e460)))), (vec3<f32>(0.085f, 0.045f, 0.04f) + (vec3<f32>(0.34f, 0.13f, 0.03f) * exp((_e460 * -5f)))), vec3((1f - smoothstep(-0.04f, 0.03f, (_e564 - ((-0.2f + (0.02f * sin(((_e549 * 3f) + 1f)))) + (0.005f * sin((_e555 * 13f))))))))), (((vec3<f32>(0.01f, 0.012f, 0.012f) + (vec3<f32>(0.3f, 0.15f, 0.06f) * (_e590 * exp(-(_e597))))) + (vec3<f32>(0.16f, 0.06f, 0.015f) * exp((_e460 * -4.5f)))) * (0.4f + _e588)), vec3((1f - smoothstep(-0.12f, 0.06f, ((_e609 + 0.36f) - (0.12f * _e588))))));
}
fn shHour_f() {
var param_127: f32;
let _e453 = given.uOwn[0i];
shN = floor(((170f * exp2((_e453 * select(1.6f, 1.3f, (_e453 > 0f))))) + 0.5f));
let _e461 = shN;
shS = sqrt((170f / _e461));
let _e466 = given.uOwn[1i];
if (_e466 > 0f) {
shHair = mix(0.009f, 0.1f, _e466);
shRays = floor((mix(23f, 6f, sqrt(max(_e466, 0.0001f))) + 0.5f));
}
let _e476 = given.uOwn[2i];
if (_e476 < 0f) {
let _e478 = shCool;
let _e480 = vec3(-(_e476));
shCool = mix(_e478, vec3<f32>(0.2f, 0.28f, 0.45f), _e480);
let _e482 = shWarm;
shWarm = mix(_e482, vec3<f32>(0.8f, 0.95f, 1.15f), _e480);
}
let _e486 = given.uOwn[5i];
if (_e486 > 0f) {
let _e488 = shCool;
let _e491 = given.uKind[2i];
let _e494 = vec3(_e486);
shCool = mix(_e488, ((_e491 * _e491) * 1.1f), _e494);
let _e496 = shWarm;
let _e499 = given.uKind[3i];
shWarm = mix(_e496, (_e499 * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e499)), _e494);
}
if (_e486 < 0f) {
let _e504 = shCool;
let _e507 = given.uKind[0i];
let _e511 = vec3(-(_e486));
shCool = mix(_e504, (vec3<f32>(0.02f, 0.02f, 0.02f) + (_e507 * 0.03f)), _e511);
let _e513 = shWarm;
let _e516 = given.uKind[4i];
shWarm = mix(_e513, ((_e516 * 0.12f) + vec3<f32>(0.02f, 0.02f, 0.02f)), _e511);
}
if (_e476 > 0f) {
let _e523 = given.uKind[2i];
param_127 = _e486;
let _e526 = shUp_f((&param_127));
let _e530 = mix(vec3<f32>(0.045f, 0.037f, 0.03f), ((_e523 * _e523) * 0.25f), vec3((0.4f + (0.6f * _e526))));
let _e531 = shCool;
let _e532 = vec3(_e476);
shCool = mix(_e531, _e530, _e532);
let _e534 = shWarm;
let _e538 = given.uKind[3i];
shWarm = mix(_e534, ((_e530 * 0.55f) + ((_e538 * _e538) * 0.15f)), _e532);
}
return;
}
fn shWind_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var id: vec2<f32>;
var h_3: vec2<f32>;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var d_3: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec2<f32>;
var param_160: mat3x3<f32>;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var phi_6870_: f32;
var phi_6891_: f32;
var phi_6873_: vec2<f32>;
var phi_5543_: bool;
var phi_6879_: vec3<f32>;
var phi_6877_: f32;
var phi_6906_: f32;
var phi_6886_: vec3<f32>;
var phi_6881_: i32;
var phi_6918_: vec3<f32>;
var local_6: vec3<f32>;
var phi_5912_: bool;
var phi_5940_: bool;
var phi_6895_: vec2<f32>;
var phi_6907_: f32;
var phi_6908_: vec3<f32>;
let _e506 = given.uRes[1u];
let _e507 = (0.7f / _e506);
let _e508 = shAsp;
let _e510 = ((0.5f * _e508) + 0.3f);
let _e511 = shAsp;
let _e515 = vec2<f32>(min(0.36f, ((0.5f * _e511) - 0.1f)), -0.1f);
shCool = vec3<f32>(0.45f, 0.5f, 0.64f);
let _e517 = given.uTone;
shWarm = (vec3<f32>(1.35f, 0.95f, 0.64f) * (0.85f + (0.3f * _e517)));
shSun = vec3<f32>(0.72f, 0.1f, -0.6f);
let _e522 = given.uCue;
let _e525 = ((4f * _e522) * (1f - _e522));
let _e527 = given.uLow;
let _e531 = given.uTime;
let _e536 = (((0.008f + (0.02f * _e527)) * sin((_e531 * 0.45f))) + (0.02f * _e525));
shHour_f();
let _e537 = (*p_9);
param_128 = _e537;
param_129 = _e515;
let _e538 = shDusk_f((&param_128), (&param_129));
let _e539 = shAsp;
let _e541 = min(0.25f, (0.36f * _e539));
let _e542 = shAsp;
let _e549 = (vec2<f32>(-(min(0.55f, ((0.5f * _e542) - 0.2f))), -0.1f) + vec2<f32>(_e536, 0f));
let _e552 = given.uOwn[3i];
phi_6870_ = _e541;
if (_e552 > 0f) {
phi_6870_ = (_e541 * (1f - (0.3f * _e552)));
}
let _e558 = phi_6870_;
phi_6891_ = _e558;
phi_6873_ = _e549;
if (_e552 < 0f) {
phi_6891_ = (_e558 * (1f - (1.1f * _e552)));
phi_6873_ = (_e549 + (vec2<f32>(0.1f, 0.02f) * -(_e552)));
}
let _e567 = phi_6891_;
let _e569 = phi_6873_;
let _e572 = given.uOwn[2i];
let _e573 = (_e572 != 0f);
phi_5543_ = _e573;
if !(_e573) {
let _e577 = given.uOwn[5i];
phi_5543_ = (_e577 != 0f);
}
let _e580 = phi_5543_;
phi_6879_ = _e538;
if _e580 {
let _e582 = (*p_9)[0u];
let _e585 = (*p_9)[1u];
let _e588 = (*p_9)[1u];
param_130 = vec2<f32>(((_e582 * 9f) + (_e585 * 2f)), ((_e588 * 0.7f) + 3f));
let _e592 = noise_f((&param_130));
let _e594 = (*p_9);
let _e602 = (*p_9)[1u];
let _e604 = (*p_9)[0u];
let _e613 = (*p_9)[1u];
param_131 = _e538;
let _e619 = (*p_9);
param_132 = _e619;
param_133 = (_e594 - _e515);
param_134 = mix((_e515 + vec2<f32>(-0.05f, 0.12f)), (_e569 + vec2<f32>(0.06f, 0.04f)), vec2(clamp((-2.5f * _e552), 0f, 1f)));
param_135 = max((0.6f * (1f - smoothstep(-0.03f, 0.02f, ((_e602 + 0.2f) - (0.02f * sin(((_e604 * 3f) + 1f))))))), (1f - smoothstep(-0.12f, 0.06f, ((_e613 + 0.36f) - (0.12f * _e592)))));
let _e620 = shGround_f((&param_131), (&param_132), (&param_133), (&param_134), (&param_135));
phi_6879_ = _e620;
}
let _e622 = phi_6879_;
let _e625 = given.uOwn[4i];
phi_6906_ = 0.35f;
if (_e625 != 0f) {
shPart = 1f;
if (_e625 > 0f) {
phi_6877_ = mix(0.35f, 1.1f, _e625);
} else {
phi_6877_ = mix(0.35f, -0.7f, -(_e625));
}
let _e632 = phi_6877_;
phi_6906_ = _e632;
}
let _e634 = phi_6906_;
param_136 = _e622;
let _e635 = (*p_9);
param_137 = _e635;
param_138 = _e536;
let _e636 = shField_f((&param_136), (&param_137), (&param_138));
let _e639 = given.uTravel;
let _e642 = (0.008f * (_e531 + _e639));
let _e644 = (*p_9)[0u];
let _e650 = (*p_9)[1u];
param_139 = vec2<f32>(((_e644 / ((2f * _e510) - 0.6f)) + 0.5f), (0.5f - _e650));
let _e653 = piece_f((&param_139));
let _e654 = (*p_9);
let _e656 = (*p_9);
let _e658 = dot((_e654 - _e515), (_e656 - _e515));
let _e661 = exp((_e658 * -6f));
let _e663 = given.uHits;
let _e664 = (*p_9);
param_140 = (((length((_e664 + vec2<f32>(0.5f, 0.1f))) - 0.15f) - (0.9f * (1f - _e663))) * 5f);
let _e672 = shSq_f((&param_140));
let _e676 = shCool;
let _e677 = shWarm;
let _e682 = (*p_9)[1u];
param_141 = (_e682 + 0.5f);
let _e684 = band_f((&param_141));
let _e687 = given.uEnergy;
let _e695 = _e653.xyz;
let _e700 = given.uKind[2i];
let _e703 = given.uTexture;
let _e708 = (*p_9)[1u];
phi_6886_ = _e636;
phi_6881_ = 0i;
loop {
let _e712 = phi_6886_;
let _e714 = phi_6881_;
local_6 = _e712;
if (_e714 < 2i) {
let _e716 = f32(_e714);
let _e718 = (0.15f - (0.05f * _e716));
let _e719 = (*p_9);
let _e722 = (_e642 * (1f - (0.4f * _e716)));
let _e723 = (64f * _e718);
let _e729 = (*p_9)[0u];
param_142 = ((_e531 * 0.032f) + (_e729 * 0.5f));
let _e732 = shWave_f((&param_142));
let _e737 = ((_e719 - vec2<f32>((_e722 - (floor((_e722 / _e723)) * _e723)), (0.02f * _e732))) / vec2(_e718));
id = floor(_e737);
let _e740 = id[0u];
let _e746 = id[1u];
param_143 = (vec2<f32>((_e740 - (floor((_e740 / 64f)) * 64f)), _e746) + vec2((7f * _e716)));
let _e751 = hash22_f((&param_143));
h_3 = _e751;
let _e753 = h_3[1u];
param_144 = _e625;
let _e754 = shUp_f((&param_144));
param_145 = -(_e625);
let _e758 = shUp_f((&param_145));
if (_e753 < ((0.58f - (0.25f * _e754)) + (0.42f * _e758))) {
phi_6918_ = _e712;
continue;
}
let _e768 = h_3[0u];
param_146 = (0.3f - (_e768 * 1.2f));
let _e771 = rot_f((&param_146));
let _e773 = h_3[0u];
let _e778 = ((((fract(_e737) - vec2<f32>(0.5f, 0.5f)) - ((_e751 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e771) * (1.7f - (0.8f * fract((_e773 * 13f)))));
d_3 = _e778;
let _e788 = d_3[0u];
let _e794 = d_3[1u];
let _e797 = d_3[1u];
let _e801 = h_3[1u];
param_147 = _e572;
let _e805 = shUp_f((&param_147));
phi_6918_ = (_e712 + (((((mix(_e676, _e677, vec3(_e661)) * (((0.05f + (0.3f * _e661)) + ((0.5f * _e684) * (0.3f + (0.7f * _e687)))) + (1.2f * (_e663 * exp(-(_e672)))))) + (((_e695 * _e695) * 0.8f) + (((_e700 * _e700) * _e703) * 0.7f))) * smoothstep(-0.28f, -0.1f, _e708)) * (smoothstep(0.58f, 0.95f, _e801) * ((1f - smoothstep(0.06f, 0.2f, length((_e778 * vec2<f32>(1f, (1.3f + (0.5f * _e716))))))) + ((((_e716 * 0.6f) * (1f - smoothstep(0f, 0.03f, abs(_e788)))) * smoothstep(-0.3f, -0.2f, _e794)) * step(_e797, 0f))))) * (1f - (1.6f * _e805))));
continue;
} else {
break;
}
continuing {
let _e811 = phi_6918_;
phi_6886_ = _e811;
phi_6881_ = (_e714 + 1i);
}
}
let _e813 = (*p_9);
let _e814 = (_e813 - _e569);
let _e816 = local_6;
param_148 = _e816;
param_149 = _e814;
param_150 = _e567;
param_151 = _e536;
param_152 = _e507;
param_153 = -1f;
let _e817 = shStem_f((&param_148), (&param_149), (&param_150), (&param_151), (&param_152), (&param_153));
let _e822 = given.uOwn[0i];
let _e823 = (_e822 == 0f);
phi_5912_ = _e823;
if _e823 {
let _e826 = given.uOwn[6i];
phi_5912_ = (_e826 == 0f);
}
let _e829 = phi_5912_;
let _e833 = shFR;
phi_6908_ = _e817;
if ((dot(_e814, _e814) < ((_e567 * _e567) * select(6f, 1.24f, _e829))) || (_e833 > 0f)) {
let _e836 = shFR;
let _e837 = (_e836 == 0f);
phi_5940_ = _e837;
if !(_e837) {
param_154 = _e814;
let _e839 = shForm_f((&param_154));
param_155 = _e814;
let _e840 = shForm_f((&param_155));
phi_5940_ = (dot(_e839, _e840) < ((1.2f * _e567) * _e567));
}
let _e846 = phi_5940_;
if _e846 {
phi_6895_ = (_e814 / vec2(_e567));
} else {
let _e849 = shFq;
phi_6895_ = _e849;
}
let _e851 = phi_6895_;
let _e853 = (*p_9)[1u];
let _e858 = (*p_9)[0u];
let _e865 = shFh;
param_156 = ((0.8f + ((6f * _e865) * select(0f, 1f, !(_e846)))) + (0.1f * sin((_e531 * 0.03f))));
param_157 = (0.3f + _e536);
let _e876 = shTurn_f((&param_156), (&param_157));
let _e877 = shFR;
let _e880 = shFk;
if _e846 {
let _e882 = given.uDrone;
phi_6907_ = _e882;
} else {
let _e883 = shFl;
phi_6907_ = _e883;
}
let _e885 = phi_6907_;
param_158 = _e817;
param_159 = (_e851 + (vec2<f32>(sin(((_e531 * 1.1f) + (_e853 * 17f))), sin(((_e531 * 0.9f) + (_e858 * 15f)))) * 0.004f));
param_160 = _e876;
param_161 = (_e507 / select(_e877, _e567, _e846));
param_162 = _e634;
let _e888 = given.uKind[_e880];
param_163 = _e888;
param_164 = _e885;
param_165 = _e522;
let _e889 = shHead_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165));
phi_6908_ = _e889;
}
let _e891 = phi_6908_;
param_166 = _e891;
let _e892 = (*p_9);
param_167 = _e892;
param_168 = _e569;
param_169 = _e567;
param_170 = 0.07f;
let _e893 = shLoose_f((&param_166), (&param_167), (&param_168), (&param_169), (&param_170));
param_171 = _e893;
let _e894 = (*p_9);
param_172 = _e894;
param_173 = _e515;
param_174 = _e510;
param_175 = _e642;
param_176 = _e525;
param_177 = _e507;
let _e895 = shAir_f((&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177));
return _e895;
}
fn shSpots_f(p_10: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed_3: ptr<function, f32>, rim: ptr<function, f32>) -> vec3<f32> {
var h_4: vec2<f32>;
var param_178: vec2<f32>;
let _e456 = (*p_10);
let _e457 = (*cell);
let _e459 = (_e456 / vec2(_e457));
let _e461 = (*seed_3);
param_178 = (floor(_e459) + vec2(_e461));
let _e464 = hash22_f((&param_178));
h_4 = _e464;
let _e466 = h_4[0u];
let _e467 = (0.2f * _e466);
let _e468 = (0.2f + _e467);
let _e474 = length(((fract(_e459) - vec2<f32>(0.5f, 0.5f)) - ((_e464 - vec2<f32>(0.5f, 0.5f)) * 0.18f)));
let _e476 = h_4[1u];
let _e479 = given.uTime;
let _e481 = h_4[0u];
let _e492 = (*rim);
let _e494 = (*rim);
return vec3<f32>((((smoothstep(0.55f, 0.9f, _e476) * (0.7f + (0.3f * sin(((_e479 * 0.23f) + (_e481 * 40f)))))) * (1f - smoothstep((_e467 + 0.13f), _e468, _e474))) * ((1f - _e492) + ((_e494 * _e474) / _e468))), _e464.x, _e464.y);
}
fn shMeadow_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var sp: vec3<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: f32;
var param_184: f32;
let _e458 = (*p_11);
let _e459 = (_e458 - vec2<f32>(-0.44f, 0.27f));
let _e461 = -(dot(_e459, _e459));
let _e463 = given.uSpace;
let _e469 = exp((_e461 * mix(4.5f, 2.5f, _e463)));
let _e471 = (*p_11)[0u];
let _e474 = (*p_11)[1u];
let _e477 = (*p_11)[1u];
param_179 = vec2<f32>(((_e471 * 4f) + (_e474 * 1.3f)), ((_e477 * 0.9f) + 2f));
let _e481 = noise_f((&param_179));
let _e483 = (*p_11)[0u];
let _e485 = (*p_11)[1u];
let _e488 = (*p_11)[1u];
param_180 = vec2<f32>(((_e483 * 11f) - (_e485 * 2.5f)), (_e488 * 1.4f));
let _e491 = noise_f((&param_180));
let _e493 = ((_e481 * 0.6f) + (0.4f * _e491));
let _e494 = (*p_11)[1u];
let _e504 = given.uLevel;
let _e513 = (*p_11);
let _e515 = given.uTime;
param_181 = (_e513 + vec2<f32>(0f, (0.01f * sin((_e515 * 0.2f)))));
param_182 = 0.17f;
param_183 = 3f;
param_184 = 0.25f;
let _e521 = shSpots_f((&param_181), (&param_182), (&param_183), (&param_184));
sp = _e521;
let _e523 = sp[0u];
let _e525 = sp[1u];
return (((mix(vec3<f32>(0.002f, 0.007f, 0.005f), vec3<f32>(0.014f, 0.034f, 0.012f), vec3(smoothstep(-0.5f, 0.45f, _e494))) * (0.3f + (1.4f * _e493))) + (((vec3<f32>(0.065f, 0.085f, 0.008f) * _e469) + ((vec3<f32>(0.85f, 0.5f, 0.11f) * exp((_e461 * mix(22f, 12f, _e463)))) * (0.75f + (0.3f * _e504)))) * (0.4f + (1.2f * _e493)))) + ((mix(vec3<f32>(0.6f, 0.45f, 0.08f), vec3<f32>(0.18f, 0.3f, 0.05f), vec3(_e525)) * _e523) * (0.006f + ((0.22f * _e469) * _e469))));
}
fn shClock_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_185: vec2<f32>;
var c_9: vec2<f32>;
var param_186: vec3<f32>;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec2<f32>;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: f32;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec2<f32>;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: f32;
var param_218: vec3<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: vec2<f32>;
var param_230: mat3x3<f32>;
var param_231: f32;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: f32;
var param_235: f32;
var param_236: vec3<f32>;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: vec3<f32>;
var param_242: vec2<f32>;
var param_243: vec2<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var phi_6844_: f32;
var phi_6845_: f32;
var phi_6855_: f32;
var phi_4897_: bool;
var phi_6851_: vec3<f32>;
var phi_6866_: f32;
var phi_5078_: bool;
var phi_6857_: f32;
var phi_6867_: f32;
var phi_6869_: vec3<f32>;
let _e517 = given.uRes[1u];
let _e518 = (0.7f / _e517);
shCool = vec3<f32>(0.5f, 0.6f, 0.5f);
let _e520 = given.uTone;
shWarm = (vec3<f32>(1.4f, 1.08f, 0.6f) * (0.85f + (0.3f * _e520)));
shSun = vec3<f32>(-0.52f, 0.6f, -0.6f);
shHour_f();
let _e524 = (*p_12);
param_185 = _e524;
let _e525 = shMeadow_f((&param_185));
let _e527 = given.uLow;
let _e531 = given.uTime;
let _e539 = (((0.006f + (0.016f * _e527)) * sin((_e531 * 0.5f))) + (0.004f * sin(((_e531 * 0.83f) + 1f))));
let _e540 = shAsp;
let _e543 = clamp(((_e540 - 0.56f) * 0.8333333f), 0f, 1f);
let _e545 = given.uCue;
let _e548 = ((4f * _e545) * (1f - _e545));
let _e549 = shAsp;
let _e551 = min(0.395f, (0.475f * _e549));
c_9 = vec2<f32>(((-0.15f * _e543) + _e539), (0.04f + (0.003f * sin((_e531 * 0.31f)))));
let _e561 = given.uOwn[3i];
phi_6844_ = _e551;
if (_e561 > 0f) {
phi_6844_ = (_e551 * (1f - (0.5f * _e561)));
}
let _e567 = phi_6844_;
let _e570 = given.uOwn[7i];
phi_6845_ = _e567;
if (_e570 < 0f) {
let _e577 = c_9[1u];
c_9[1u] = (_e577 - (0.08f * _e570));
phi_6845_ = (_e567 * (1f + (0.15f * _e570)));
}
let _e580 = phi_6845_;
phi_6855_ = _e580;
if (_e561 < 0f) {
let _e585 = c_9;
c_9 = mix(_e585, vec2<f32>(((0.12f * _e543) + _e539), -0.44f), vec2(-(_e561)));
phi_6855_ = (_e580 * (1f - (0.95f * _e561)));
}
let _e593 = phi_6855_;
let _e596 = given.uOwn[2i];
let _e597 = (_e596 != 0f);
phi_4897_ = _e597;
if !(_e597) {
let _e601 = given.uOwn[5i];
phi_4897_ = (_e601 != 0f);
}
let _e604 = phi_4897_;
phi_6851_ = _e525;
if _e604 {
let _e605 = (*p_12);
param_186 = _e525;
let _e607 = (*p_12);
param_187 = _e607;
param_188 = (_e605 - vec2<f32>(-0.44f, 0.27f));
let _e608 = c_9;
param_189 = _e608;
param_190 = 0f;
let _e609 = shGround_f((&param_186), (&param_187), (&param_188), (&param_189), (&param_190));
phi_6851_ = _e609;
}
let _e611 = phi_6851_;
let _e614 = given.uOwn[4i];
let _e615 = (_e614 > 0f);
phi_6866_ = 0f;
if _e615 {
shPart = 1f;
phi_6866_ = mix(-0.7f, 1.1f, _e614);
}
let _e618 = phi_6866_;
param_191 = _e611;
let _e619 = (*p_12);
param_192 = _e619;
param_193 = _e539;
let _e620 = shField_f((&param_191), (&param_192), (&param_193));
let _e621 = (*p_12);
let _e622 = (0.5f * _e539);
param_194 = _e561;
let _e624 = shUp_f((&param_194));
param_195 = _e620;
param_196 = (_e621 - vec2<f32>((0.37f + _e622), (0.215f - (0.6f * _e624))));
param_197 = 0.062f;
param_198 = 0.016f;
param_199 = 0.07f;
let _e631 = given.uKind[3i];
param_200 = _e631;
let _e633 = given.uPhrase;
param_201 = _e633;
let _e634 = shFar_f((&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200), (&param_201));
let _e635 = (*p_12);
param_202 = _e561;
let _e637 = shUp_f((&param_202));
param_203 = _e634;
param_204 = (_e635 - vec2<f32>((-0.75f + _e622), (-0.25f - (0.6f * _e637))));
param_205 = 0.13f;
param_206 = 0.034f;
param_207 = -0.08f;
let _e644 = given.uKind[2i];
param_208 = _e644;
let _e646 = given.uTexture;
param_209 = _e646;
let _e647 = shFar_f((&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209));
let _e648 = (*p_12);
param_210 = _e561;
let _e651 = shUp_f((&param_210));
param_211 = _e647;
param_212 = (_e648 - vec2<f32>((0.64f + (0.8f * _e539)), (-0.22f - (0.6f * _e651))));
param_213 = 0.25f;
param_214 = 0.05f;
param_215 = 0.06f;
let _e658 = given.uKind[1i];
param_216 = _e658;
let _e660 = given.uPad;
param_217 = _e660;
let _e661 = shFar_f((&param_211), (&param_212), (&param_213), (&param_214), (&param_215), (&param_216), (&param_217));
let _e662 = (*p_12);
let _e663 = c_9;
let _e664 = (_e662 - _e663);
param_218 = _e661;
param_219 = _e664;
param_220 = _e593;
param_221 = _e539;
param_222 = _e518;
param_223 = 1f;
let _e665 = shStem_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223));
let _e668 = (*p_12)[1u];
let _e674 = (*p_12)[0u];
let _e685 = ((_e664 + ((vec2<f32>(sin(((_e531 * 1.1f) + (_e668 * 17f))), sin(((_e531 * 0.9f) + (_e674 * 15f)))) * 0.0016f) + (vec2<f32>(0.8f, 0.3f) * (0.012f * _e548)))) / vec2(_e593));
let _e686 = (_e531 * 0.006f);
let _e692 = shFR;
let _e693 = (_e692 == 0f);
phi_5078_ = _e693;
if !(_e693) {
param_224 = _e685;
let _e695 = shForm_f((&param_224));
param_225 = _e685;
let _e696 = shForm_f((&param_225));
let _e698 = shS;
phi_5078_ = (dot(_e695, _e696) < (_e698 + 0.100000024f));
}
let _e703 = phi_5078_;
let _e704 = shFq;
if _e703 {
phi_6857_ = (0.3f + (_e686 - (floor((_e686 / 6.2831855f)) * 6.2831855f)));
} else {
let _e707 = shFh;
phi_6857_ = (6f * _e707);
}
let _e710 = phi_6857_;
param_226 = _e710;
param_227 = (0.35f + _e539);
let _e712 = shTurn_f((&param_226), (&param_227));
let _e713 = shFR;
let _e716 = shFk;
if _e703 {
let _e718 = given.uDrone;
phi_6867_ = _e718;
} else {
let _e719 = shFl;
phi_6867_ = _e719;
}
let _e721 = phi_6867_;
param_228 = _e665;
param_229 = select(_e704, _e685, vec2(_e703));
param_230 = _e712;
param_231 = (_e518 / select(_e713, _e593, _e703));
param_232 = _e618;
let _e724 = given.uKind[_e716];
param_233 = _e724;
param_234 = _e721;
param_235 = _e545;
let _e725 = shHead_f((&param_228), (&param_229), (&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235));
param_236 = _e725;
let _e726 = (*p_12);
param_237 = _e726;
let _e727 = c_9;
param_238 = _e727;
param_239 = _e593;
param_240 = 0.065f;
let _e728 = shLoose_f((&param_236), (&param_237), (&param_238), (&param_239), (&param_240));
let _e729 = (*p_12);
let _e730 = (_e729 - vec2<f32>(-0.44f, 0.27f));
phi_6869_ = _e728;
if _e615 {
let _e731 = (*p_12);
let _e733 = shAsp;
let _e738 = given.uTravel;
param_241 = _e728;
let _e742 = (*p_12);
param_242 = _e742;
param_243 = (_e730 - _e731);
param_244 = ((0.5f * _e733) + 0.3f);
param_245 = (0.008f * (_e531 + _e738));
param_246 = _e548;
param_247 = _e518;
let _e743 = shAir_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245), (&param_246), (&param_247));
phi_6869_ = _e743;
}
let _e745 = phi_6869_;
let _e746 = dot(_e730, _e730);
let _e752 = given.uLevel;
let _e759 = given.uOwn[5i];
return (_e745 + (((vec3<f32>(0.3f, 0.19f, 0.05f) * exp((_e746 * -9f))) * (0.25f + (0.2f * _e752))) * (1f - max(abs(_e596), abs(_e759)))));
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec3<f32>;
var phi_6923_: f32;
var phi_6921_: vec3<f32>;
var phi_6925_: vec3<f32>;
let _e456 = given.uRes[0u];
let _e459 = given.uRes[1u];
shAsp = (_e456 / _e459);
let _e463 = given.uOwn[7i];
phi_6923_ = 0f;
if (_e463 < 0f) {
let _e467 = (-0.6f + (_e463 * -0.4f));
let _e469 = (*p_13)[1u];
let _e472 = (1f - smoothstep(-0.001f, 0.001f, (_e469 - _e467)));
if (_e472 > 0f) {
let _e474 = (*p_13)[1u];
let _e475 = (_e467 - _e474);
let _e477 = (*p_13)[0u];
let _e481 = given.uLow;
let _e488 = given.uTime;
let _e491 = (*p_13)[0u];
(*p_13) = vec2<f32>((_e477 + (((0.004f + (0.02f * _e475)) * (0.6f + _e481)) * sin(((((130f * _e475) / (0.25f + _e475)) + (_e488 * 0.8f)) + (2f * sin(((_e491 * 5f) + (_e488 * 0.3f)))))))), (_e467 + (_e475 * 1.15f)));
}
phi_6923_ = _e472;
}
let _e505 = phi_6923_;
let _e507 = given.uVar;
if (_e507 < 0.5f) {
let _e509 = (*p_13);
param_248 = _e509;
let _e510 = shClock_f((&param_248));
phi_6921_ = _e510;
} else {
let _e511 = (*p_13);
param_249 = _e511;
let _e512 = shWind_f((&param_249));
phi_6921_ = _e512;
}
let _e514 = phi_6921_;
phi_6925_ = _e514;
if (_e505 > 0f) {
let _e518 = given.uHits;
let _e524 = given.uKind[0i];
phi_6925_ = mix(_e514, (((_e514 * vec3<f32>(0.5f, 0.56f, 0.6f)) * (1f + (0.25f * _e518))) + (_e524 * 0.01f)), vec3(_e505));
}
let _e530 = phi_6925_;
param_250 = (_e530 * 1.15f);
let _e532 = screenOf_f((&param_250));
return _e532;
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_251: f32;
var phi_6926_: f32;
let _e454 = given.uStand[0u];
param_251 = _e454;
let _e455 = rot_f((&param_251));
let _e456 = (*p_14);
(*p_14) = (_e455 * _e456);
let _e460 = given.uBend[0u];
if (_e460 > 1.5f) {
let _e462 = (6.2831855f / _e460);
let _e463 = (*p_14);
let _e464 = length(_e463);
if (_e464 > 0.00001f) {
let _e467 = (*p_14)[1u];
let _e469 = (*p_14)[0u];
phi_6926_ = atan2(_e467, _e469);
} else {
phi_6926_ = 0f;
}
let _e472 = phi_6926_;
let _e479 = abs(((_e472 - (floor((_e472 / _e462)) * _e462)) - (3.1415927f / _e460)));
(*p_14) = (vec2<f32>(cos(_e479), sin(_e479)) * _e464);
}
let _e486 = given.uBend[1u];
let _e488 = (*p_14);
let _e489 = (*p_14);
let _e494 = (*p_14);
(*p_14) = (_e494 * max(0.2f, (1f + ((0.55f * _e486) * dot(_e488, _e489)))));
let _e498 = given.uBend[2u];
let _e501 = (*p_14)[1u];
let _e504 = given.uTime;
let _e508 = (*p_14)[1u];
let _e516 = (*p_14)[0u];
let _e521 = (*p_14)[0u];
let _e530 = (*p_14);
(*p_14) = (_e530 + (vec2<f32>((sin(((_e501 * 9f) + (_e504 * 0.53f))) + (0.6f * sin(((_e508 * 21f) - (_e504 * 0.71f))))), (sin(((_e516 * 8f) - (_e504 * 0.47f))) + (0.6f * sin(((_e521 * 19f) + (_e504 * 0.67f)))))) * (0.02f * _e498)));
let _e532 = (*p_14);
let _e535 = given.uStand[3u];
let _e539 = given.uStand;
return ((_e532 / vec2(_e535)) + _e539.yz);
}
fn main_1() {
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec3<f32>;
var param_255: vec2<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: vec3<f32>;
var param_259: vec2<f32>;
var phi_6743_: vec2<f32>;
var phi_6744_: vec3<f32>;
shN = 170f;
shS = 1f;
shHair = 0.009f;
shRays = 23f;
shPart = 0f;
shFR = 0f;
shFk = 0i;
let _e459 = gl_FragCoord_1[0u];
let _e462 = given.uRes[1u];
let _e464 = gl_FragCoord_1[1u];
let _e466 = gl_FragCoord_1;
let _e471 = vec4<f32>(_e459, (_e462 - _e464), _e466.z, _e466.w).xy;
let _e473 = given.uRes;
let _e477 = ((_e471 - (_e473 * 0.5f)) / vec2(_e462));
let _e479 = given.uSize;
let _e482 = (_e477 / vec2((0.5f + _e479)));
let _e484 = given.uWorld;
let _e485 = (_e484 > 0.5f);
phi_6743_ = _e482;
if _e485 {
param_252 = _e482;
let _e486 = worldStand_f((&param_252));
phi_6743_ = _e486;
}
let _e488 = phi_6743_;
param_253 = _e488;
let _e489 = render_f((&param_253));
let _e490 = max(_e489, vec3<f32>(0f, 0f, 0f));
phi_6744_ = _e490;
if _e485 {
param_254 = _e490;
param_255 = _e477;
let _e491 = worldColour_f((&param_254), (&param_255));
phi_6744_ = _e491;
}
let _e493 = phi_6744_;
param_256 = _e493;
let _e495 = given.uHue;
param_257 = _e495;
let _e496 = hueShift_f((&param_256), (&param_257));
param_258 = _e496;
let _e497 = grade_f((&param_258));
let _e499 = given.uTime;
param_259 = (_e471 + vec2((fract(_e499) * 91.7f)));
let _e504 = hash21_f((&param_259));
let _e509 = clamp((_e497 + vec3(((_e504 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e509.x, _e509.y, _e509.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
