const table_0: array<vec3<f32>, 16> = array<vec3<f32>, 16>(vec3<f32>(-5.565f, -0.923f, 0.147f), vec3<f32>(-1.747f, 0.295f, 0.245f), vec3<f32>(2.06f, -0.133f, 0.235f), vec3<f32>(5.083f, 0.498f, 0.262f), vec3<f32>(-5.262f, 2.695f, 0.23f), vec3<f32>(-1.931f, 3.113f, 0.186f), vec3<f32>(2.045f, 2.87f, 0.155f), vec3<f32>(7.929f, 1.855f, 0.176f), vec3<f32>(-11.523f, 4.156f, 0.181f), vec3<f32>(-1.976f, 4.789f, 0.264f), vec3<f32>(0.268f, 4.846f, 0.197f), vec3<f32>(9.136f, 4.383f, 0.22f), vec3<f32>(-8.891f, 7.513f, 0.243f), vec3<f32>(-3.383f, 8.352f, 0.235f), vec3<f32>(5.978f, 6.817f, 0.219f), vec3<f32>(9.946f, 6.989f, 0.214f));
const table_1: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-7f, 1.9f, 5f), vec3<f32>(-7.5f, 5f, 6f), vec3<f32>(-6.5f, 0.35f, 2.5f), vec3<f32>(-7f, 7.4f, 4f), vec3<f32>(-7f, 3.6f, 7f));
const table_2: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.06f, 1f, 0.03f), vec3<f32>(0.16f, 1f, -0.02f), vec3<f32>(-0.22f, 1f, -0.07f), vec3<f32>(0.62f, 1f, 0.22f), vec3<f32>(0.12f, 1f, -0.1f));
const table_3: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.94f, -0.34f, 0.5f), vec3<f32>(0.955f, -0.296f, 0.36f), vec3<f32>(0.989f, 0.149f, 0.36f), vec3<f32>(1f, 0f, 0.22f), vec3<f32>(0.955f, -0.296f, 0.24f));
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
var<private> hbS: array<vec3<f32>, 5>;
var<private> hbA: array<vec3<f32>, 5>;
var<private> hbC: array<vec3<f32>, 5>;
var<private> hbF: array<vec3<f32>, 5>;
var<private> hbR: array<f32, 5>;
var<private> hbLen: array<f32, 5>;
var<private> hbHaze: f32;
var<private> hbWood: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e427 = (*p);
(*p) = fract((_e427 * vec2<f32>(105.354f, 406.228f)));
let _e430 = (*p);
let _e431 = (*p);
let _e434 = (*p);
(*p) = (_e434 + vec2(dot(_e430, (_e431 + vec2<f32>(47.04f, 47.04f)))));
let _e438 = (*p)[0u];
let _e440 = (*p)[1u];
return fract((_e438 * _e440));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e427 = (*c);
let _e435 = (*c)[2u];
let _e439 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e427.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e439)) * _e435);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e429 = (*c_1);
let _e434 = (*c_1);
let _e440 = (*c_1)[2u];
let _e442 = (*c_1)[1u];
let _e445 = mix(vec4<f32>(_e429.z, _e429.y, -1f, 0.6666667f), vec4<f32>(_e434.y, _e434.z, 0f, -0.33333334f), vec4(step(_e440, _e442)));
q = _e445;
let _e448 = (*c_1)[0u];
let _e453 = (*c_1)[0u];
let _e458 = q[0u];
let _e459 = (*c_1)[0u];
r = mix(vec4<f32>(_e445.x, _e445.y, _e445.w, _e448), vec4<f32>(_e453, _e445.y, _e445.z, _e445.x), vec4(step(_e458, _e459)));
let _e464 = r[0u];
let _e466 = r[3u];
let _e468 = r[1u];
let _e470 = (_e464 - min(_e466, _e468));
let _e472 = r[2u];
let _e473 = r[3u];
let _e474 = r[1u];
let _e481 = r[0u];
let _e484 = r[0u];
return vec3<f32>(abs((_e472 + ((_e473 - _e474) / ((6f * _e470) + 0.000001f)))), (_e470 / (_e481 + 0.000001f)), _e484);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5836_: bool;
let _e431 = given.uCalm;
let _e432 = (_e431 <= 0f);
phi_5836_ = _e432;
if _e432 {
let _e434 = given.uPull;
phi_5836_ = (_e434 <= 0f);
}
let _e437 = phi_5836_;
if _e437 {
let _e438 = (*c_2);
return _e438;
}
let _e439 = (*c_2);
param = _e439;
let _e440 = gradeToHsv_f((&param));
h = _e440;
let _e442 = given.uArcMid;
let _e444 = given.uArcWide;
let _e446 = h[0u];
let _e454 = h[1u];
let _e457 = h[2u];
param_1 = vec3<f32>(fract((_e442 + (_e444 * sin((6.2831855f * (_e446 - 0.32f)))))), (_e454 * 0.9f), _e457);
let _e459 = gradeToRgb_f((&param_1));
let _e460 = (*c_2);
let _e462 = given.uPull;
(*c_2) = mix(_e460, _e459, vec3(_e462));
let _e465 = (*c_2);
let _e467 = (*c_2);
(*c_2) = mix(_e467, vec3(dot(_e465, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e431));
let _e471 = min(_e431, 0.5f);
let _e472 = (*c_2);
return ((_e472 * (1f - (0.2f * _e471))) + vec3((0.024f * _e471)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e428 = (*turn);
let _e429 = (_e428 * 6.2831855f);
let _e430 = cos(_e429);
let _e431 = (*c_3);
let _e433 = (*c_3);
let _e438 = (*c_3);
return (((_e431 * _e430) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e433) * sin(_e429))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e438)) * (1f - _e430)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e427 = (*c_4);
return dot(_e427, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6164_: f32;
var phi_6165_: vec3<f32>;
var phi_6166_: f32;
let _e431 = (*c_5);
let _e435 = given.uTouch[0u];
(*c_5) = (min(_e431, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e435)));
let _e439 = (*c_5);
let _e442 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e439, vec3((1f + (select(1.1f, 0.7f, (_e442 < 0f)) * _e442)))), vec3<f32>(0f, 0f, 0f));
let _e450 = (*c_5);
param_2 = _e450;
let _e451 = worldLight_f((&param_2));
let _e454 = given.uTouch[3u];
phi_6164_ = _e451;
if (_e454 > 0f) {
let _e456 = (*c_5);
(*c_5) = max((_e456 + vec3((_e454 * (1f - (2f * min(_e451, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e464 = (*c_5);
param_3 = _e464;
let _e465 = worldLight_f((&param_3));
phi_6164_ = _e465;
}
let _e467 = phi_6164_;
let _e469 = given.uToned;
if (_e469 > 0f) {
let _e471 = clamp(_e467, 0f, 1f);
if (_e471 < 0.5f) {
let _e475 = given.uTones[0i];
let _e478 = given.uTones[1i];
phi_6165_ = mix(_e475, _e478, vec3(smoothstep(0f, 0.5f, _e471)));
} else {
let _e484 = given.uTones[1i];
let _e487 = given.uTones[2i];
phi_6165_ = mix(_e484, _e487, vec3(smoothstep(0.5f, 1f, _e471)));
}
let _e492 = phi_6165_;
let _e493 = (*c_5);
(*c_5) = mix(_e493, _e492, vec3(_e469));
}
let _e496 = (*c_5);
param_4 = _e496;
let _e497 = worldLight_f((&param_4));
let _e499 = (*c_5);
let _e502 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e497), _e499, vec3((1f + (select(1.2f, 1f, (_e502 < 0f)) * _e502)))), vec3<f32>(0f, 0f, 0f));
let _e512 = given.uMist[3u];
if (_e512 > 0f) {
let _e515 = (*p_1)[1u];
let _e517 = clamp((0.5f + _e515), 0f, 1f);
let _e519 = given.uMistFrom;
if (_e519 < 0f) {
phi_6166_ = mix(1f, (1f - _e517), -(_e519));
} else {
phi_6166_ = mix(1f, _e517, _e519);
}
let _e526 = phi_6166_;
let _e527 = (*c_5);
let _e529 = given.uMist;
(*c_5) = mix(_e527, _e529.xyz, vec3(clamp((_e512 * mix(1f, (1.4f * _e526), abs(_e519))), 0f, 1f)));
}
let _e538 = (*c_5);
let _e540 = given.uEdge;
let _e541 = (*p_1);
return (_e538 * (1f - (_e540 * smoothstep(0.3f, 1.05f, length((_e541 * vec2<f32>(0.8f, 1.1f)))))));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e429 = (*p_2);
param_5 = _e429;
let _e430 = hash21_f((&param_5));
let _e431 = (*p_2);
param_6 = ((_e431 + vec2(_e430)) + vec2<f32>(17.3f, 17.3f));
let _e435 = hash21_f((&param_6));
return vec2<f32>(_e430, _e435);
}
fn hbDust_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var h_1: vec2<f32>;
var param_7: vec2<f32>;
var phi_6113_: f32;
var phi_6112_: i32;
var local: f32;
var local_1: f32;
phi_6113_ = 0f;
phi_6112_ = 0i;
loop {
let _e430 = phi_6113_;
let _e432 = phi_6112_;
local = _e430;
if (_e432 < 2i) {
let _e434 = f32(_e432);
let _e436 = (26f + (14f * _e434));
let _e439 = given.uRes[1u];
let _e440 = (_e436 / _e439);
let _e441 = (*p_3);
let _e447 = given.uTime;
let _e451 = given.uTravel;
let _e455 = (((_e441 * _e436) + (vec2<f32>(0.05f, (0.03f - (0.06f * _e434))) * _e447)) + vec2<f32>((0.1f * _e451), (7.3f * _e434)));
param_7 = (floor(_e455) + vec2((31f * _e434)));
let _e460 = hash22_f((&param_7));
h_1 = _e460;
let _e462 = h_1[0u];
let _e465 = h_1[1u];
let _e469 = ((_e440 * (0.25f + ((0.5f * _e462) * _e465))) + 0.008f);
let _e479 = h_1[1u];
let _e481 = h_1[0u];
local_1 = (_e430 + (((1f - smoothstep((_e469 - _e440), (_e469 + _e440), length(((fract(_e455) - vec2<f32>(0.15f, 0.15f)) - (_e460 * 0.7f))))) * _e479) * smoothstep(0.35f, 0.9f, _e481)));
continue;
} else {
break;
}
continuing {
let _e499 = local_1;
phi_6113_ = _e499;
phi_6112_ = (_e432 + 1i);
}
}
let _e487 = given.uHigh;
let _e491 = given.uKeys;
let _e495 = local;
return (_e495 * ((0.12f + (1.2f * _e487)) + (2.5f * _e491)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e427 = (*x);
let _e429 = (clamp(_e427, 0f, 1f) * 15f);
let _e431 = i32(floor(_e429));
let _e434 = given.uBands[_e431];
let _e439 = given.uBands[min((_e431 + 1i), 15i)];
return mix(_e434, _e439, fract(_e429));
}
fn hbPast_f(P: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> f32 {
var d: vec2<f32>;
var c_6: vec2<f32>;
var phi_6027_: f32;
var phi_6019_: f32;
var phi_6024_: f32;
var phi_6023_: f32;
var phi_6020_: i32;
var phi_6021_: f32;
var phi_6026_: f32;
var local_2: f32;
let _e434 = (*S)[0u];
let _e437 = (*P)[0u];
let _e438 = (*S)[0u];
let _e441 = ((-2.93f - _e434) / max((_e437 - _e438), 0.01f));
let _e443 = (*S)[2u];
let _e445 = (*P)[2u];
let _e447 = (mix(_e443, _e445, _e441) + 2.5f);
let _e453 = abs(((_e447 - (floor((_e447 / 3f)) * 3f)) - 1.5f));
let _e456 = (0.4f * max((1f - _e441), 0f));
let _e457 = (0.03f + _e456);
let _e460 = given.uOwn[0i];
let _e461 = abs(_e460);
let _e464 = given.uOwn[1i];
let _e469 = given.uOwn[2i];
let _e473 = given.uOwn[3i];
let _e479 = given.uOwn[4i];
let _e483 = given.uOwn[5i];
let _e488 = given.uOwn[6i];
let _e492 = given.uOwn[7i];
if (clamp((4f * max(max(max(_e461, abs(_e464)), max(abs(_e469), abs(_e473))), max(max(abs(_e479), abs(_e483)), max(abs(_e488), abs(_e492))))), 0f, 1f) == 0f) {
if (_e441 > 1f) {
phi_6027_ = 1f;
} else {
phi_6027_ = smoothstep((0.27f - _e456), (_e456 + 0.33f), _e453);
}
let _e505 = phi_6027_;
return _e505;
}
let _e507 = (0.3f * (1f - _e461));
phi_6024_ = 1f;
if (_e507 > 0f) {
if (_e441 > 1f) {
phi_6019_ = 1f;
} else {
let _e514 = (*S)[0u];
phi_6019_ = mix(1f, smoothstep((_e507 - _e457), (_e507 + _e457), _e453), (smoothstep(0f, 0.1f, _e507) * (1f - smoothstep(-1f, 0f, (_e514 - -2.93f)))));
}
let _e521 = phi_6019_;
phi_6024_ = _e521;
}
let _e523 = phi_6024_;
phi_6026_ = _e523;
if (_e460 > 0f) {
let _e525 = (*P);
let _e527 = (*S);
let _e529 = (_e525.xz - _e527.xz);
d = _e529;
let _e532 = inverseSqrt(max(dot(_e529, _e529), 0.001f));
phi_6023_ = _e523;
phi_6020_ = 0i;
loop {
let _e535 = phi_6023_;
let _e537 = phi_6020_;
let _e540 = table_0[_e537][0u];
let _e543 = table_0[_e537][1u];
let _e545 = (*S);
let _e547 = (vec2<f32>(_e540, _e543) - _e545.xz);
c_6 = _e547;
let _e549 = (dot(_e547, _e529) * (_e532 * _e532));
let _e550 = (0.3f * _e549);
if ((_e549 > 0f) && (_e549 < 0.98f)) {
let _e557 = c_6[0u];
let _e559 = d[1u];
let _e562 = c_6[1u];
let _e564 = d[0u];
let _e571 = table_0[_e537][2u];
phi_6021_ = (1f - (_e460 * (1f - smoothstep((_e550 - 0.34f), (0.34f - _e550), ((abs(((_e557 * _e559) - (_e562 * _e564))) * _e532) - (_e571 * _e460))))));
} else {
phi_6021_ = 1f;
}
let _e579 = phi_6021_;
let _e580 = (_e535 * _e579);
local_2 = _e580;
continue;
continuing {
let _e581 = (_e537 + 1i);
phi_6023_ = _e580;
phi_6020_ = _e581;
break if !((_e581 < 10i));
}
}
let _e594 = local_2;
phi_6026_ = _e594;
}
let _e585 = phi_6026_;
return _e585;
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e432 = (*p_4);
let _e433 = floor(_e432);
let _e434 = (*p_4);
let _e435 = fract(_e434);
f = ((_e435 * _e435) * (vec2<f32>(3f, 3f) - (_e435 * 2f)));
param_8 = _e433;
let _e440 = hash21_f((&param_8));
param_9 = (_e433 + vec2<f32>(1f, 0f));
let _e442 = hash21_f((&param_9));
let _e444 = f[0u];
param_10 = (_e433 + vec2<f32>(0f, 1f));
let _e447 = hash21_f((&param_10));
param_11 = (_e433 + vec2<f32>(1f, 1f));
let _e449 = hash21_f((&param_11));
let _e450 = f[0u];
let _e453 = f[1u];
return mix(mix(_e440, _e442, _e444), mix(_e447, _e449, _e450), _e453);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e427 = (*a);
let _e428 = cos(_e427);
let _e429 = (*a);
let _e430 = sin(_e429);
return mat2x2<f32>(vec2<f32>(_e428, -(_e430)), vec2<f32>(_e430, _e428));
}
fn hbSmoke_f(P_1: ptr<function, vec3<f32>>) -> f32 {
var q_1: vec2<f32>;
var param_12: f32;
var param_13: vec2<f32>;
let _e431 = (*P_1)[0u];
let _e433 = (*P_1)[2u];
let _e437 = (*P_1)[1u];
let _e438 = (*P_1)[2u];
let _e443 = given.uTime;
let _e447 = given.uTravel;
q_1 = ((vec2<f32>((_e431 - (0.55f * _e433)), (_e437 + (0.3f * _e438))) + (vec2<f32>(-0.1f, -0.03f) * _e443)) - (vec2<f32>(0.06f, 0f) * _e447));
param_12 = 0.5f;
let _e450 = rot_f((&param_12));
let _e451 = q_1;
let _e452 = (_e450 * _e451);
q_1 = _e452;
let _e454 = q_1[0u];
let _e457 = q_1[1u];
let _e459 = q_1[0u];
let _e467 = (0.5f + (0.5f * sin(((0.7f * _e454) + (1.3f * sin(((0.8f * _e457) + (0.5f * _e459))))))));
param_13 = (((_e452 * vec2<f32>(1.1f, 2.6f)) + (vec2<f32>(1.7f, 2.6f) * _e467)) + vec2<f32>(9f, 9f));
let _e472 = noise_f((&param_13));
return ((0.6f + (0.3f * _e467)) + (((0.5f + (0.9f * _e467)) * _e472) * _e472));
}
fn hbFine_f(x_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e430 = (*x_1);
let _e432 = (*seed);
let _e436 = given.uTime;
let _e438 = (*seed);
param_14 = vec2<f32>(((_e430 * 5f) + (_e432 * 7f)), ((_e436 * 0.05f) + _e438));
let _e441 = noise_f((&param_14));
let _e443 = (*x_1);
let _e445 = (*seed);
let _e448 = (*seed);
param_15 = vec2<f32>(((_e443 * 13f) - (_e445 * 3f)), ((_e448 * 5f) - (_e436 * 0.04f)));
let _e453 = noise_f((&param_15));
return (2.3f * smoothstep(0.42f, 0.75f, ((_e441 * 0.6f) + (0.4f * _e453))));
}
fn hbRound_f(y: ptr<function, f32>) -> f32 {
let _e427 = (*y);
let _e428 = (*y);
let _e429 = (*y);
let _e432 = given.uTone;
let _e437 = given.uOwn[3i];
return (_e427 * mix(_e428, (2f - _e429), ((0.15f + (0.85f * _e432)) * (1f - (0.9f * max(-(_e437), 0f))))));
}
fn hbFade_f(q_2: ptr<function, f32>) -> f32 {
let _e427 = (*q_2);
let _e428 = (*q_2);
let _e429 = (*q_2);
return (1f / (1f + (_e427 * (1f + (_e428 * (0.5f + (0.2f * _e429)))))));
}
fn hbRay_f(S_1: ptr<function, vec3<f32>>, A: ptr<function, vec3<f32>>, R: ptr<function, f32>, len: ptr<function, f32>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, t1_: ptr<function, f32>, smoke: ptr<function, bool>) -> f32 {
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var phi_6031_: f32;
var phi_6032_: f32;
var phi_6035_: f32;
var phi_6036_: f32;
let _e444 = (*ro);
let _e445 = (*S_1);
let _e446 = (_e444 - _e445);
let _e447 = (*rd);
let _e448 = (*A);
let _e449 = dot(_e447, _e448);
let _e450 = (*A);
let _e454 = max((1f - (_e449 * _e449)), 0.04f);
let _e456 = (*rd);
let _e459 = (((_e449 * dot(_e446, _e450)) - dot(_e456, _e446)) / _e454);
let _e460 = (*rd);
let _e462 = (_e446 + (_e460 * _e459));
let _e463 = (*A);
let _e465 = max(dot(_e462, _e463), 0.5f);
let _e466 = (*R);
let _e467 = (_e465 * _e466);
let _e473 = (max((dot(_e462, _e462) - (_e465 * _e465)), 0f) / (_e467 * _e467));
let _e474 = (1f - _e473);
let _e476 = given.uCue;
param_16 = (0.35f * _e473);
let _e480 = hbFade_f((&param_16));
let _e482 = (*t1_);
param_17 = max((_e459 - _e482), 0f);
let _e485 = hbFade_f((&param_17));
let _e487 = ((((0.04f + (0.2f * _e476)) * _e480) * _e485) * _e467);
phi_6035_ = _e487;
if (_e474 > 0f) {
let _e491 = (_e467 * sqrt((_e474 / _e454)));
let _e492 = (*t1_);
let _e494 = (_e491 + 0.0001f);
let _e496 = clamp(((_e492 - _e459) / _e494), -1f, 1f);
let _e499 = clamp((-(_e459) / _e494), -1f, 1f);
param_18 = _e474;
let _e510 = hbRound_f((&param_18));
let _e513 = ((((0.5f * ((_e496 * (1.5f - ((0.5f * _e496) * _e496))) - (_e499 * (1.5f - ((0.5f * _e499) * _e499))))) * _e510) * _e491) * 1.6f);
let _e516 = given.uOwn[3i];
phi_6031_ = _e513;
if (_e516 > 0f) {
let _e518 = (*A);
let _e519 = (*rd);
let _e520 = cross(_e518, _e519);
param_19 = (dot(_e462, _e520) / (max(length(_e520), 0.05f) * _e467));
let _e527 = (*S_1)[2u];
param_20 = _e527;
let _e528 = hbFine_f((&param_19), (&param_20));
phi_6031_ = (_e513 * mix(1f, _e528, _e516));
}
let _e532 = phi_6031_;
let _e533 = (*smoke);
phi_6032_ = _e532;
if (_e533 && (_e532 > 0f)) {
let _e536 = (*ro);
let _e537 = (*rd);
let _e538 = (0.5f * _e491);
let _e542 = (_e536 + (_e537 * max((_e459 - _e538), 0f)));
let _e543 = (*ro);
let _e544 = (*rd);
let _e546 = (*t1_);
let _e549 = (_e543 + (_e544 * min((_e459 + _e538), _e546)));
param_21 = ((_e542 + _e549) * 0.5f);
let _e552 = hbSmoke_f((&param_21));
param_22 = _e542;
let _e553 = (*S_1);
param_23 = _e553;
let _e554 = hbPast_f((&param_22), (&param_23));
param_24 = _e549;
let _e555 = (*S_1);
param_25 = _e555;
let _e556 = hbPast_f((&param_24), (&param_25));
phi_6032_ = (_e532 * ((_e552 * (_e554 + _e556)) * 0.5f));
}
let _e562 = phi_6032_;
phi_6035_ = (_e487 + _e562);
}
let _e565 = phi_6035_;
let _e568 = given.uOwn[4i];
phi_6036_ = _e565;
if (_e568 != 0f) {
let _e570 = (*A);
phi_6036_ = (_e565 * smoothstep(-0.3f, 1.2f, dot(_e462, _e570)));
}
let _e575 = phi_6036_;
let _e577 = (*len);
let _e579 = (*len);
return (((_e575 * 2f) * _e577) / ((_e465 + _e579) + 1f));
}
fn hbAir_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t1_1: ptr<function, f32>) -> vec3<f32> {
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: bool;
var param_34: f32;
var phi_6038_: vec3<f32>;
var phi_6037_: i32;
var phi_6040_: vec3<f32>;
var local_3: vec3<f32>;
phi_6038_ = vec3<f32>(0f, 0f, 0f);
phi_6037_ = 0i;
loop {
let _e439 = phi_6038_;
let _e441 = phi_6037_;
let _e444 = hbC[_e441][1u];
phi_6040_ = _e439;
if (_e444 > 0.004f) {
let _e447 = hbC[_e441];
let _e450 = hbS[_e441];
param_26 = _e450;
let _e452 = hbA[_e441];
param_27 = _e452;
let _e454 = hbR[_e441];
param_28 = _e454;
let _e456 = hbLen[_e441];
param_29 = _e456;
let _e457 = (*ro_1);
param_30 = _e457;
let _e458 = (*rd_1);
param_31 = _e458;
let _e459 = (*t1_1);
param_32 = _e459;
param_33 = (_e441 < 4i);
let _e460 = hbRay_f((&param_26), (&param_27), (&param_28), (&param_29), (&param_30), (&param_31), (&param_32), (&param_33));
phi_6040_ = (_e439 + (_e447 * _e460));
}
let _e464 = phi_6040_;
local_3 = _e464;
continue;
continuing {
let _e465 = (_e441 + 1i);
phi_6038_ = _e464;
phi_6037_ = _e465;
break if !((_e465 < 5i));
}
}
let _e468 = hbHaze;
let _e470 = local_3;
let _e473 = given.uEnergy;
let _e476 = (*ro_1)[1u];
let _e478 = (*rd_1)[1u];
let _e479 = (*t1_1);
param_34 = ((_e476 + (_e478 * min(_e479, 9f))) * 0.11f);
let _e484 = band_f((&param_34));
return ((_e470 * _e468) * (0.8f + ((0.9f * _e473) * _e484)));
}
fn hbAt_f(S_2: ptr<function, vec3<f32>>, A_1: ptr<function, vec3<f32>>, R_1: ptr<function, f32>, len_1: ptr<function, f32>, P_2: ptr<function, vec3<f32>>) -> f32 {
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var phi_1392_: bool;
var phi_6028_: f32;
var phi_6030_: f32;
let _e436 = (*P_2);
let _e437 = (*S_2);
let _e438 = (_e436 - _e437);
let _e439 = (*A_1);
let _e441 = max(dot(_e438, _e439), 0.5f);
let _e443 = (_e441 * _e441);
let _e446 = (*R_1);
let _e448 = (*R_1);
let _e451 = (1f - (max((dot(_e438, _e438) - _e443), 0f) / ((_e443 * _e446) * _e448)));
let _e452 = (_e451 > 0f);
phi_1392_ = _e452;
if _e452 {
let _e455 = given.uOwn[3i];
phi_1392_ = (_e455 > 0f);
}
let _e458 = phi_1392_;
phi_6028_ = 1f;
if _e458 {
let _e461 = (*A_1);
let _e464 = (*R_1);
let _e468 = (*S_2);
let _e470 = (((((_e438 / vec3(_e441)) - _e461).xz / vec2(_e464)) * 3.2f) + _e468.xy);
let _e473 = given.uTime;
param_35 = ((_e470 * 1.2f) + vec2((_e473 * 0.04f)));
let _e477 = noise_f((&param_35));
param_36 = ((_e470 * 2.9f) - vec2((_e473 * 0.05f)));
let _e483 = noise_f((&param_36));
let _e490 = given.uOwn[3i];
phi_6028_ = mix(1f, (2.4f * smoothstep(0.42f, 0.72f, ((_e477 * 0.55f) + (0.45f * _e483)))), _e490);
}
let _e493 = phi_6028_;
if (_e451 <= 0f) {
phi_6030_ = 0f;
} else {
param_37 = _e451;
let _e495 = hbRound_f((&param_37));
let _e497 = (*len_1);
let _e500 = (*P_2);
param_38 = _e500;
let _e501 = (*S_2);
param_39 = _e501;
let _e502 = hbPast_f((&param_38), (&param_39));
phi_6030_ = ((((_e493 * _e495) * _e497) / _e441) * _e502);
}
let _e505 = phi_6030_;
return _e505;
}
fn hbPaint_f(P_3: ptr<function, vec3<f32>>, N: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_2810_: bool;
var phi_6106_: vec3<f32>;
var phi_6107_: vec3<f32>;
var phi_6108_: vec3<f32>;
var phi_2831_: bool;
var phi_6109_: vec3<f32>;
var phi_6111_: f32;
let _e428 = hbWood;
if (_e428 > 0.5f) {
let _e432 = given.uKind[0i];
phi_6108_ = _e432;
} else {
let _e434 = (*N)[1u];
if (_e434 > 0.5f) {
let _e438 = given.uKind[2i];
phi_6107_ = _e438;
} else {
let _e440 = (*N)[0u];
let _e442 = (abs(_e440) > 0.5f);
phi_2810_ = _e442;
if _e442 {
let _e444 = (*P_3)[0u];
let _e447 = given.uOwn[1i];
let _e449 = (70f * max(_e447, 0f));
phi_2810_ = (_e444 < (_e449 + 4.9f));
}
let _e454 = phi_2810_;
if _e454 {
let _e457 = given.uKind[0i];
phi_6106_ = _e457;
} else {
let _e460 = given.uKind[1i];
phi_6106_ = _e460;
}
let _e462 = phi_6106_;
phi_6107_ = _e462;
}
let _e464 = phi_6107_;
phi_6108_ = _e464;
}
let _e466 = phi_6108_;
let _e469 = given.uOwn[1i];
let _e470 = (_e469 < 0f);
phi_2831_ = _e470;
if _e470 {
let _e472 = (*N)[1u];
phi_2831_ = (_e472 < -0.02f);
}
let _e475 = phi_2831_;
phi_6109_ = _e466;
if _e475 {
let _e478 = given.uKind[1i];
phi_6109_ = _e478;
}
let _e480 = phi_6109_;
let _e486 = given.uOwn[6i];
if (_e486 > 0f) {
phi_6111_ = _e486;
} else {
let _e490 = given.uOwn[0i];
let _e496 = given.uOwn[2i];
let _e500 = given.uOwn[3i];
let _e506 = given.uOwn[4i];
let _e510 = given.uOwn[5i];
let _e516 = given.uOwn[7i];
phi_6111_ = (0.3f * clamp((4f * max(max(max(abs(_e490), abs(_e469)), max(abs(_e496), abs(_e500))), max(max(abs(_e506), abs(_e510)), max(abs(_e486), abs(_e516))))), 0f, 1f));
}
let _e525 = phi_6111_;
return mix(vec3<f32>(1f, 1f, 1f), (((_e480 * _e480) * 1.7f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e525));
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_40: vec2<f32>;
var param_41: f32;
var phi_6018_: f32;
var phi_6017_: f32;
var phi_6016_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_6018_ = 0.5f;
phi_6017_ = 0f;
phi_6016_ = 0i;
loop {
let _e430 = phi_6018_;
let _e432 = phi_6017_;
let _e434 = phi_6016_;
local_4 = _e432;
if (_e434 < 5i) {
let _e436 = (*p_5);
param_40 = _e436;
let _e437 = noise_f((&param_40));
param_41 = 0.5f;
let _e440 = rot_f((&param_41));
let _e441 = (*p_5);
(*p_5) = (((_e440 * _e441) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e430 * 0.5f);
local_6 = (_e432 + (_e430 * _e437));
continue;
} else {
break;
}
continuing {
let _e451 = local_5;
phi_6018_ = _e451;
let _e454 = local_6;
phi_6017_ = _e454;
phi_6016_ = (_e434 + 1i);
}
}
let _e448 = local_4;
return _e448;
}
fn hbStuff_f(P_4: ptr<function, vec3<f32>>, N_1: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> f32 {
var param_42: vec2<f32>;
var j: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var q_3: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var phi_6068_: vec2<f32>;
var phi_6069_: vec2<f32>;
var phi_6072_: f32;
var phi_6073_: f32;
var phi_6079_: f32;
var phi_6077_: i32;
var phi_6076_: f32;
var local_7: f32;
var phi_6081_: f32;
var phi_6088_: f32;
var phi_6080_: f32;
var phi_6082_: f32;
var phi_6102_: f32;
var phi_2613_: bool;
var phi_6083_: f32;
var phi_6096_: f32;
var phi_6093_: vec2<f32>;
var phi_6094_: vec2<f32>;
var phi_6098_: f32;
let _e443 = (*N_1)[1u];
if (_e443 > 0.5f) {
let _e445 = (*P_4);
phi_6069_ = (_e445.xz * vec2<f32>(1f, 0.7f));
} else {
let _e449 = (*N_1)[0u];
if (abs(_e449) > 0.5f) {
let _e452 = (*P_4);
phi_6068_ = _e452.zy;
} else {
let _e454 = (*P_4);
phi_6068_ = _e454.xy;
}
let _e457 = phi_6068_;
phi_6069_ = (_e457 * vec2<f32>(1.7f, 0.6f));
}
let _e460 = phi_6069_;
param_42 = _e460;
let _e461 = noise_f((&param_42));
let _e462 = (*N_1)[1u];
if (_e462 > 0.5f) {
let _e464 = (*P_4);
let _e467 = ((_e464.xz - vec2<f32>(-3.2f, 0.5f)) * vec2<f32>(0.33333334f, 0.33333334f));
let _e473 = (*px);
let _e474 = (*px);
let _e476 = vec2<f32>(_e473, (3f * _e474));
j = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.006f, 0.006f), (vec2<f32>(0.012f, 0.012f) + _e476), ((vec2<f32>(0.5f, 0.5f) - abs((fract(_e467) - vec2<f32>(0.5f, 0.5f)))) * 3f))) * min(vec2<f32>(1f, 1f), (vec2<f32>(0.016f, 0.016f) / (vec2<f32>(0.008f, 0.008f) + _e476))));
let _e486 = given.uOwn[0i];
let _e487 = abs(_e486);
let _e490 = given.uOwn[1i];
let _e495 = given.uOwn[2i];
let _e499 = given.uOwn[3i];
let _e505 = given.uOwn[4i];
let _e509 = given.uOwn[5i];
let _e514 = given.uOwn[6i];
let _e518 = given.uOwn[7i];
let _e525 = (clamp((4f * max(max(max(_e487, abs(_e490)), max(abs(_e495), abs(_e499))), max(max(abs(_e505), abs(_e509)), max(abs(_e514), abs(_e518))))), 0f, 1f) > 0f);
phi_6072_ = 1f;
if _e525 {
phi_6072_ = (((1f - max(_e490, 0f)) * (1f - max(_e486, 0f))) * (1f - max(-(_e514), 0f)));
}
let _e536 = phi_6072_;
param_43 = floor(_e467);
let _e538 = hash21_f((&param_43));
let _e545 = j[0u];
let _e547 = j[1u];
let _e554 = (*P_4)[0u];
let _e557 = (*P_4)[2u];
let _e558 = (_e557 + 2.5f);
let _e569 = (0.3f * (1f - _e487));
phi_6079_ = 1f;
if (_e569 > 0f) {
param_44 = (4f * length(max((abs(vec2<f32>((_e554 - -3.2f), ((_e558 - (floor((_e558 / 3f)) * 3f)) - 1.5f))) - vec2<f32>(0.3f, 0.3f)), vec2<f32>(0f, 0f))));
let _e573 = hbFade_f((&param_44));
if _e525 {
phi_6073_ = smoothstep(0f, 0.1f, _e569);
} else {
phi_6073_ = 1f;
}
let _e577 = phi_6073_;
phi_6079_ = (1f - ((0.5f * _e573) * _e577));
}
let _e581 = phi_6079_;
phi_6081_ = _e581;
if (_e486 > 0f) {
phi_6077_ = 0i;
phi_6076_ = 1000f;
loop {
let _e584 = phi_6077_;
let _e586 = phi_6076_;
let _e587 = (*P_4);
let _e590 = table_0[_e584];
let _e596 = table_0[_e584][2u];
let _e599 = min(_e586, (length((_e587.xz - _e590.xy)) - (_e596 * _e486)));
local_7 = _e599;
continue;
continuing {
let _e600 = (_e584 + 1i);
phi_6077_ = _e600;
phi_6076_ = _e599;
break if !((_e600 < 16i));
}
}
let _e604 = local_7;
param_45 = (3f * max(_e604, 0f));
let _e607 = hbFade_f((&param_45));
phi_6081_ = (_e581 * (1f - ((0.55f * _e607) * smoothstep(0f, 0.1f, (0.2f * _e486)))));
}
let _e615 = phi_6081_;
phi_6088_ = (((0.63f + ((0.05f * _e538) * _e536)) + (0.13f * _e461)) * (1f - ((0.4f * max(_e545, _e547)) * _e536)));
phi_6080_ = _e615;
} else {
let _e619 = (*P_4)[1u];
param_46 = (1.8f * max(_e619, 0f));
let _e622 = hbFade_f((&param_46));
phi_6088_ = (0.66f + (0.08f * _e461));
phi_6080_ = (1f - (0.4f * _e622));
}
let _e626 = phi_6088_;
let _e628 = phi_6080_;
let _e630 = (*N_1)[0u];
phi_6082_ = _e628;
if (abs(_e630) < 0.5f) {
let _e635 = given.uOwn[1i];
let _e640 = (*P_4)[0u];
param_47 = (1.4f * max(((5f + (70f * max(_e635, 0f))) - _e640), 0f));
let _e644 = hbFade_f((&param_47));
phi_6082_ = (_e628 - (0.35f * _e644));
}
let _e648 = phi_6082_;
let _e650 = (*N_1)[2u];
phi_6102_ = _e648;
if (abs(_e650) < 0.5f) {
let _e655 = given.uOwn[1i];
let _e660 = (*P_4)[2u];
param_48 = (1.4f * max(((8f + (80f * max(_e655, 0f))) - _e660), 0f));
let _e664 = hbFade_f((&param_48));
phi_6102_ = (_e648 - (0.3f * _e664));
}
let _e668 = phi_6102_;
let _e669 = (*N_1)[2u];
let _e670 = (_e669 < -0.5f);
phi_2613_ = _e670;
if _e670 {
let _e672 = (*P_4)[2u];
let _e675 = given.uOwn[1i];
let _e677 = (80f * max(_e675, 0f));
phi_2613_ = (_e672 > (_e677 + 7.99f));
}
let _e682 = phi_2613_;
phi_6096_ = _e626;
if _e682 {
let _e683 = (*P_4);
q_3 = (abs((_e683.xy - vec2<f32>(2.6f, 0.9f))) - vec2<f32>(0.5f, 1.3f));
let _e688 = (*px);
let _e690 = (*px);
let _e692 = q_3[0u];
let _e694 = q_3[1u];
let _e701 = given.uOwn[0i];
let _e705 = given.uOwn[1i];
let _e710 = given.uOwn[2i];
let _e714 = given.uOwn[3i];
let _e720 = given.uOwn[4i];
let _e724 = given.uOwn[5i];
let _e729 = given.uOwn[6i];
let _e733 = given.uOwn[7i];
if (clamp((4f * max(max(max(abs(_e701), abs(_e705)), max(abs(_e710), abs(_e714))), max(max(abs(_e720), abs(_e724)), max(abs(_e729), abs(_e733))))), 0f, 1f) > 0f) {
phi_6083_ = (1f - max(_e705, 0f));
} else {
phi_6083_ = 1f;
}
let _e744 = phi_6083_;
phi_6096_ = (_e626 * (1f - ((0.9f * (1f - smoothstep(-(_e688), _e690, max(_e692, _e694)))) * _e744)));
}
let _e749 = phi_6096_;
let _e752 = given.uOwn[6i];
phi_6098_ = _e749;
if (_e752 < 0f) {
let _e754 = (*N_1)[1u];
if (_e754 > 0.5f) {
let _e756 = (*P_4);
phi_6094_ = _e756.xz;
} else {
let _e758 = hbWood;
if (_e758 > 0.5f) {
let _e761 = (*P_4)[0u];
let _e763 = (*P_4)[2u];
let _e767 = (*P_4)[1u];
phi_6093_ = vec2<f32>(((_e761 + _e763) * 6f), (_e767 * 0.8f));
} else {
let _e771 = (*P_4)[2u];
let _e773 = (*P_4)[0u];
let _e776 = (*P_4)[1u];
phi_6093_ = (vec2<f32>((_e771 + _e773), _e776) * 1.2f);
}
let _e780 = phi_6093_;
phi_6094_ = _e780;
}
let _e782 = phi_6094_;
let _e783 = (*px);
param_49 = ((_e782 * 1.1f) + vec2<f32>(4f, 4f));
let _e788 = fbm_f((&param_49));
param_50 = ((_e782 * 4.1f) + vec2((2f * _e788)));
let _e793 = noise_f((&param_50));
let _e794 = (*px);
let _e797 = mix(0.52f, _e788, (1f - smoothstep(0.05f, 0.3f, _e794)));
phi_6098_ = (_e749 * mix(1f, ((0.12f + ((1.15f * _e797) * _e797)) * mix(1f, (0.35f + (1.2f * _e793)), (1f - smoothstep(0.02f, 0.12f, _e783)))), -(_e752)));
}
let _e809 = phi_6098_;
return (_e809 * _e668);
}
fn hbRoom_f(ro_2: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, N_2: ptr<function, vec3<f32>>) -> f32 {
var n: vec2<f32>;
var e: vec2<f32>;
var on: vec3<f32>;
var o: vec2<f32>;
var n2_: vec2<f32>;
var phi_6041_: f32;
var phi_6042_: f32;
var phi_6043_: f32;
var phi_6044_: vec3<f32>;
var phi_6045_: vec3<f32>;
var phi_6052_: f32;
var phi_6046_: i32;
var phi_6063_: vec3<f32>;
var phi_6066_: f32;
var phi_6049_: f32;
var phi_6047_: f32;
var phi_6056_: f32;
var phi_6055_: f32;
var phi_6054_: f32;
var phi_6053_: i32;
var phi_6060_: f32;
var phi_6059_: f32;
var local_8: f32;
var phi_6061_: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e440 = (*rd_2)[0u];
if (abs(_e440) < 0.0001f) {
phi_6041_ = 0.0001f;
} else {
let _e443 = (*rd_2)[0u];
phi_6041_ = _e443;
}
let _e445 = phi_6041_;
let _e446 = (1f / _e445);
let _e447 = (*rd_2)[0u];
if (_e447 > 0f) {
let _e451 = given.uOwn[1i];
phi_6042_ = (5f + (70f * max(_e451, 0f)));
} else {
let _e457 = given.uOwn[1i];
phi_6042_ = (-8f - (70f * max(_e457, 0f)));
}
let _e462 = phi_6042_;
let _e464 = (*ro_2)[0u];
let _e466 = ((_e462 - _e464) * _e446);
let _e469 = given.uOwn[1i];
let _e474 = (*ro_2)[2u];
let _e477 = (*rd_2)[2u];
let _e480 = (*rd_2)[1u];
if (_e480 < -0.0001f) {
let _e483 = (*ro_2)[1u];
let _e485 = (*rd_2)[1u];
phi_6043_ = (-(_e483) / _e485);
} else {
phi_6043_ = 10000f;
}
let _e488 = phi_6043_;
let _e490 = min(min(_e466, (((8f + (80f * max(_e469, 0f))) - _e474) / _e477)), _e488);
if (_e490 == _e488) {
phi_6045_ = vec3<f32>(0f, 1f, 0f);
} else {
if (_e490 == _e466) {
let _e493 = (*rd_2)[0u];
phi_6044_ = vec3<f32>(-(sign(_e493)), 0f, 0f);
} else {
phi_6044_ = vec3<f32>(0f, 0f, -1f);
}
let _e498 = phi_6044_;
phi_6045_ = _e498;
}
let _e500 = phi_6045_;
(*N_2) = _e500;
let _e503 = given.uOwn[0i];
let _e506 = (0.3f * (1f - abs(_e503)));
phi_6049_ = _e490;
if (_e506 > 0f) {
phi_6052_ = _e490;
phi_6046_ = 0i;
loop {
let _e509 = phi_6052_;
let _e511 = phi_6046_;
local_10 = _e509;
if (_e511 < 4i) {
let _e517 = (*ro_2);
let _e520 = (*rd_2)[2u];
let _e522 = vec2<f32>(_e446, (1f / _e520));
n = ((vec2<f32>(-3.2f, (-1f + (3f * f32(_e511)))) - _e517.xz) * _e522);
e = (abs(_e522) * _e506);
let _e527 = n[0u];
let _e529 = e[0u];
let _e532 = n[1u];
let _e534 = e[1u];
let _e536 = max((_e527 - _e529), (_e532 - _e534));
let _e537 = n[0u];
let _e538 = e[0u];
let _e540 = n[1u];
let _e541 = e[1u];
phi_6066_ = _e509;
if (((_e536 < min((_e537 + _e538), (_e540 + _e541))) && (_e536 > 0f)) && (_e536 < _e509)) {
let _e549 = n[0u];
let _e550 = e[0u];
let _e552 = n[1u];
let _e553 = e[1u];
if ((_e549 - _e550) > (_e552 - _e553)) {
let _e556 = (*rd_2)[0u];
phi_6063_ = vec3<f32>(-(sign(_e556)), 0f, 0f);
} else {
phi_6063_ = vec3<f32>(0f, 0f, -1f);
}
let _e561 = phi_6063_;
(*N_2) = _e561;
phi_6066_ = _e536;
}
let _e563 = phi_6066_;
local_9 = _e563;
continue;
} else {
break;
}
continuing {
let _e706 = local_9;
phi_6052_ = _e706;
phi_6046_ = (_e511 + 1i);
}
}
let _e712 = local_10;
phi_6049_ = _e712;
}
let _e566 = phi_6049_;
phi_6055_ = _e566;
if (_e469 < 0f) {
let _e570 = (4.7f + (40f * (1f + _e469)));
let _e571 = (*ro_2)[0u];
let _e574 = (*ro_2)[1u];
let _e576 = vec2<f32>((_e571 + 0.5f), (_e574 - 0.6f));
let _e577 = (*rd_2);
let _e578 = _e577.xy;
let _e580 = max(dot(_e578, _e578), 0.00001f);
let _e581 = dot(_e576, _e578);
let _e587 = ((_e581 * _e581) - (_e580 * (dot(_e576, _e576) - (_e570 * _e570))));
if (_e587 > 0f) {
phi_6047_ = ((sqrt(_e587) - _e581) / _e580);
} else {
phi_6047_ = -1f;
}
let _e593 = phi_6047_;
phi_6056_ = _e566;
if ((_e593 > 0f) && (_e593 < _e566)) {
let _e601 = (-((_e576 + (_e578 * _e593))) / vec2(_e570));
(*N_2) = vec3<f32>(_e601.x, _e601.y, 0f);
phi_6056_ = _e593;
}
let _e606 = phi_6056_;
phi_6055_ = _e606;
}
let _e608 = phi_6055_;
phi_6061_ = _e608;
if (_e503 > 0f) {
let _e610 = (*rd_2);
let _e612 = (*rd_2);
let _e615 = max(dot(_e610.xz, _e612.xz), 0.00001f);
on = vec3<f32>(0f, 0f, 0f);
phi_6054_ = _e608;
phi_6053_ = 0i;
loop {
let _e618 = phi_6054_;
let _e620 = phi_6053_;
let _e621 = (*ro_2);
let _e625 = table_0[_e620][0u];
let _e628 = table_0[_e620][1u];
let _e630 = (_e621.xz - vec2<f32>(_e625, _e628));
o = _e630;
let _e632 = o[0u];
let _e633 = (*rd_2)[2u];
let _e636 = o[1u];
let _e637 = (*rd_2)[0u];
let _e639 = ((_e632 * _e633) - (_e636 * _e637));
let _e642 = table_0[_e620][2u];
let _e646 = table_0[_e620][2u];
let _e651 = (((((_e615 * _e642) * _e646) * _e503) * _e503) - (_e639 * _e639));
phi_6059_ = _e618;
if (_e651 > 0f) {
let _e653 = (*rd_2);
let _e659 = ((-(dot(_e630, _e653.xz)) - sqrt(_e651)) * (1f / _e615));
phi_6060_ = _e618;
if ((_e659 > 0f) && (_e659 < _e618)) {
let _e665 = table_0[_e620][2u];
on = vec3<f32>(_e630.x, _e630.y, (_e665 * _e503));
phi_6060_ = _e659;
}
let _e671 = phi_6060_;
phi_6059_ = _e671;
}
let _e673 = phi_6059_;
local_8 = _e673;
local_11 = _e673;
continue;
continuing {
let _e674 = (_e620 + 1i);
phi_6054_ = _e673;
phi_6053_ = _e674;
break if !((_e674 < 16i));
}
}
let _e678 = on[2u];
if (_e678 > 0f) {
let _e680 = on;
let _e682 = (*rd_2);
let _e685 = local_8;
let _e688 = on[2u];
n2_ = ((_e680.xy + (_e682.xz * _e685)) / vec2(max(_e688, 0.001f)));
let _e693 = n2_[0u];
let _e695 = n2_[1u];
(*N_2) = vec3<f32>(_e693, 0f, _e695);
hbWood = 1f;
}
let _e723 = local_11;
phi_6061_ = _e723;
}
let _e698 = phi_6061_;
return _e698;
}
fn hbRip_f(P_5: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var param_51: f32;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
let _e431 = (*t);
param_51 = (0.12f * _e431);
let _e433 = hbFade_f((&param_51));
let _e436 = given.uLow;
let _e438 = ((0.016f * _e433) * (1f + _e436));
let _e439 = (*P_5);
let _e441 = (_e439.xz * vec2<f32>(1.4f, 2.6f));
let _e443 = given.uTime;
param_52 = (_e441 + vec2<f32>(0f, (0.3f * _e443)));
let _e447 = noise_f((&param_52));
param_53 = ((_e441 * 1.3f) + vec2<f32>((0.2f * _e443), 9f));
let _e455 = noise_f((&param_53));
return normalize(vec3<f32>((_e438 * (_e447 - 0.5f)), 1f, ((2f * _e438) * (_e455 - 0.5f))));
}
fn hbFloor_f(col: ptr<function, vec3<f32>>, p_6: ptr<function, vec2<f32>>, ro_3: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, P_6: ptr<function, vec3<f32>>, N_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var rf: vec3<f32>;
var param_54: vec3<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var P2_: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec3<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var phi_3100_: bool;
var phi_3106_: bool;
var phi_6114_: f32;
var phi_6116_: vec3<f32>;
var phi_6115_: i32;
var phi_6118_: vec3<f32>;
var local_12: vec3<f32>;
let _e459 = given.uOwn[5i];
let _e460 = (_e459 > 0f);
phi_3100_ = _e460;
if _e460 {
let _e462 = (*N_3)[1u];
phi_3100_ = (_e462 > 0.9f);
}
let _e465 = phi_3100_;
phi_3106_ = _e465;
if _e465 {
let _e467 = (*P_6)[1u];
phi_3106_ = (_e467 < 0.02f);
}
let _e470 = phi_3106_;
if _e470 {
let _e471 = (*rd_3);
let _e472 = (*P_6);
param_54 = _e472;
let _e473 = (*t_1);
param_55 = _e473;
let _e474 = hbRip_f((&param_54), (&param_55));
rf = reflect(_e471, _e474);
let _e477 = rf[1u];
rf[1u] = max(_e477, 0.01f);
let _e480 = rf[2u];
rf[2u] = max(_e480, 0.02f);
let _e483 = rf[0u];
if (abs(_e483) < 0.0003f) {
rf[0u] = 0.0003f;
}
let _e486 = hbWood;
hbWood = 0f;
let _e487 = (*P_6);
param_56 = (_e487 + vec3<f32>(0f, 0.01f, 0f));
let _e489 = rf;
param_57 = _e489;
let _e490 = hbRoom_f((&param_56), (&param_57), (&param_58));
let _e491 = param_58;
let _e492 = (*P_6);
let _e493 = rf;
let _e495 = (_e492 + (_e493 * _e490));
P2_ = _e495;
param_59 = _e495;
param_60 = _e491;
param_61 = 0.06f;
let _e496 = hbStuff_f((&param_59), (&param_60), (&param_61));
param_62 = _e495;
param_63 = _e491;
let _e497 = hbPaint_f((&param_62), (&param_63));
let _e500 = P2_[0u];
let _e506 = P2_[1u];
param_64 = (0.1f * _e506);
let _e508 = hbFade_f((&param_64));
hbWood = _e486;
let _e512 = given.uKind[1i];
let _e515 = (*t_1);
param_65 = ((_e515 + _e490) * 0.035f);
let _e518 = hbFade_f((&param_65));
let _e524 = given.uOwn[2i];
let _e533 = (*P_6);
param_66 = _e533;
let _e534 = rf;
param_67 = _e534;
param_68 = _e490;
let _e535 = hbAir_f((&param_66), (&param_67), (&param_68));
let _e539 = (*rd_3)[1u];
let _e545 = (*col);
let _e546 = (*col);
(*col) = mix(_e545, ((_e546 * 0.16f) + ((((mix(((((_e497 * _e496) * mix(0.12f, 1f, smoothstep(-6.5f, 5.5f, _e500))) * 0.42f) * _e508), (mix(vec3<f32>(0.95f, 0.97f, 1f), _e512, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.3f), vec3((1f - _e518))) * ((1f - (0.95f * max(_e524, 0f))) + (2f * max(-(_e524), 0f)))) + (_e535 * 0.9f)) * (0.3f + (0.7f * pow(clamp((1f + _e539), 0f, 1f), 3f)))) * 1.15f)), vec3(_e459));
}
if (_e459 < 0f) {
let _e555 = (*rd_3)[1u];
if (_e555 < -0.001f) {
let _e558 = (*ro_3)[1u];
let _e560 = (*rd_3)[1u];
phi_6114_ = max(((1f - _e558) / _e560), 0f);
} else {
let _e564 = (*ro_3)[1u];
phi_6114_ = select(1000f, 0f, (_e564 < 1f));
}
let _e568 = phi_6114_;
let _e569 = (*t_1);
if (_e568 < _e569) {
let _e571 = (*ro_3);
let _e572 = (*rd_3);
let _e573 = (*t_1);
let _e576 = (_e571 + (_e572 * mix(_e568, _e573, 0.3f)));
let _e577 = _e576.xz;
let _e580 = given.uTime;
param_69 = ((_e577 * 0.5f) + (vec2<f32>(0.08f, -0.03f) * _e580));
let _e583 = noise_f((&param_69));
param_70 = (((_e577 * 1.3f) - (vec2<f32>(0.05f, 0.04f) * _e580)) + vec2<f32>(5f, 5f));
let _e589 = noise_f((&param_70));
let _e591 = ((_e583 * 0.6f) + (0.4f * _e589));
let _e592 = (*t_1);
let _e603 = given.uKind[1i];
let _e608 = given.uOwn[2i];
phi_6116_ = (((mix(vec3<f32>(0.95f, 0.97f, 1f), _e603, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.3f) * ((1f - (0.93f * max(_e608, 0f))) + (1.8f * max(-(_e608), 0f)))) * (0.6f + (0.7f * _e591)));
phi_6115_ = 0i;
loop {
let _e621 = phi_6116_;
let _e623 = phi_6115_;
let _e626 = hbC[_e623][1u];
phi_6118_ = _e621;
if (_e626 > 0.004f) {
let _e629 = hbC[_e623];
let _e631 = hbR[_e623];
let _e634 = hbS[_e623];
param_71 = _e634;
let _e636 = hbA[_e623];
param_72 = _e636;
param_73 = (_e631 * 1.2f);
let _e638 = hbLen[_e623];
param_74 = _e638;
param_75 = _e576;
let _e639 = hbAt_f((&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
phi_6118_ = (_e621 + (((_e629 * _e639) * 0.9f) * (0.4f + _e591)));
}
let _e646 = phi_6118_;
local_12 = _e646;
continue;
continuing {
let _e647 = (_e623 + 1i);
phi_6116_ = _e646;
phi_6115_ = _e647;
break if !((_e647 < 5i));
}
}
let _e650 = (*col);
let _e655 = local_12;
(*col) = mix(_e650, _e655, vec3(((1f - exp((-((_e592 - _e568)) * (0.25f + ((1.6f * _e591) * _e591))))) * -(_e459))));
}
}
let _e657 = (*col);
return _e657;
}
fn hbLit_f(S_3: ptr<function, vec3<f32>>, A_2: ptr<function, vec3<f32>>, C: ptr<function, vec3<f32>>, F: ptr<function, vec3<f32>>, R_2: ptr<function, f32>, len_2: ptr<function, f32>, P_7: ptr<function, vec3<f32>>, N_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
let _e439 = (*S_3);
let _e440 = (*P_7);
let _e442 = (*F);
let _e444 = (*P_7);
let _e445 = ((_e442 + vec3<f32>(0f, 0.3f, 0f)) - _e444);
let _e448 = (1f + (0.35f * dot(_e445, _e445)));
let _e450 = (*C);
let _e451 = (*S_3);
param_76 = _e451;
let _e452 = (*A_2);
param_77 = _e452;
let _e453 = (*R_2);
param_78 = _e453;
let _e454 = (*len_2);
param_79 = _e454;
let _e455 = (*P_7);
param_80 = _e455;
let _e456 = hbAt_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80));
let _e457 = (*N_4);
let _e459 = (*len_2);
let _e466 = (*N_4);
return (_e450 * (((_e456 * clamp((dot(_e457, (_e439 - _e440)) / _e459), 0f, 1f)) * 4.6f) + ((0.3f / _e448) * (0.35f + ((0.9f / _e448) * max(dot(_e466, _e445), 0f))))));
}
fn hbGel_f(c_7: ptr<function, vec3<f32>>, rich: ptr<function, f32>) -> vec3<f32> {
let _e428 = (*c_7);
let _e429 = (*c_7);
(*c_7) = (_e429 * _e428);
let _e431 = (*c_7);
let _e434 = (*c_7);
(*c_7) = (_e434 / vec3(max(dot(_e431, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.03f)));
let _e437 = (*c_7);
let _e439 = (*rich);
return mix(vec3<f32>(1f, 0.95f, 0.87f), min(_e437, vec3<f32>(2.4f, 2.4f, 2.4f)), vec3(_e439));
}
fn hbBeam_f(S_4: ptr<function, vec3<f32>>, A_3: ptr<function, vec3<f32>>, C_1: ptr<function, vec3<f32>>, F_1: ptr<function, vec3<f32>>, R_3: ptr<function, f32>, len_3: ptr<function, f32>, from_: ptr<function, vec3<f32>>, to: ptr<function, vec3<f32>>, wide: ptr<function, f32>, l: ptr<function, f32>, rest: ptr<function, f32>, give: ptr<function, f32>, kind: ptr<function, vec3<f32>>, sway: ptr<function, vec2<f32>>) {
var param_81: vec3<f32>;
var param_82: f32;
var phi_580_: bool;
let _e442 = (*to);
(*F_1) = _e442;
let _e443 = (*from_);
(*S_4) = _e443;
let _e444 = (*sway);
let _e445 = (*F_1);
let _e447 = (_e445.xz + _e444);
(*F_1)[0u] = _e447.x;
(*F_1)[2u] = _e447.y;
let _e454 = given.uOwn[4i];
let _e455 = (_e454 > 0f);
phi_580_ = _e455;
if _e455 {
let _e457 = (*F_1)[1u];
phi_580_ = (_e457 > 1f);
}
let _e460 = phi_580_;
if _e460 {
let _e461 = (*F_1);
let _e463 = (*sway)[0u];
(*F_1) = mix(_e461, vec3<f32>((-2.4f + _e463), 0f, 2.4f), vec3(_e454));
}
if _e455 {
let _e468 = (*S_4);
let _e469 = (*F_1)[0u];
let _e472 = (*F_1)[2u];
(*S_4) = mix(_e468, vec3<f32>(((_e469 * 0.9f) - 0.8f), 12.5f, (_e472 + 0.9f)), vec3(_e454));
}
if (_e454 < 0f) {
let _e478 = (*S_4);
let _e479 = (*F_1)[0u];
let _e482 = (*F_1)[2u];
let _e487 = vec3(-(_e454));
(*S_4) = mix(_e478, vec3<f32>(((_e479 * 1.5f) - 1.6f), -0.4f, ((_e482 * 0.45f) + 2.2f)), _e487);
let _e489 = (*F_1);
let _e490 = (*F_1)[0u];
let _e494 = (*sway)[1u];
let _e498 = (*sway)[0u];
(*F_1) = mix(_e489, vec3<f32>((((_e490 * 2.6f) - 2.5f) + (1.2f * _e494)), 11f, (5.5f + (2f * _e498))), _e487);
let _e505 = (*wide);
(*wide) = (_e505 * (1f - (0.7f * _e454)));
}
let _e509 = given.uOwn[3i];
if (_e509 != 0f) {
let _e517 = (*wide);
(*wide) = (_e517 * ((1f + (0.5f * _e509)) + (1.3f * max(-(_e509), 0f))));
}
let _e519 = (*F_1);
let _e520 = (*S_4);
(*A_3) = (_e519 - _e520);
let _e522 = (*A_3);
(*len_3) = length(_e522);
let _e524 = (*len_3);
let _e525 = (*A_3);
(*A_3) = (_e525 / vec3(_e524));
let _e528 = (*wide);
let _e529 = (*l);
let _e533 = given.uCue;
let _e540 = given.uSpace;
(*R_3) = ((_e528 * ((0.84f + (0.26f * _e529)) + ((0.9f * _e533) * (1f - _e533)))) * (0.85f + (0.3f * _e540)));
let _e546 = given.uOwn[0i];
let _e550 = given.uOwn[1i];
let _e555 = given.uOwn[2i];
let _e563 = given.uOwn[5i];
let _e568 = given.uOwn[6i];
let _e572 = given.uOwn[7i];
let _e578 = clamp((4f * max(max(max(abs(_e546), abs(_e550)), max(abs(_e555), abs(_e509))), max(max(abs(_e454), abs(_e563)), max(abs(_e568), abs(_e572))))), 0f, 1f);
let _e581 = (*l);
let _e587 = (*kind);
param_81 = _e587;
param_82 = ((0.42f + (0.46f * _e578)) * smoothstep(0f, 0.5f, ((_e581 + 0.1f) + (0.4f * _e578))));
let _e588 = hbGel_f((&param_81), (&param_82));
let _e589 = (*rest);
let _e590 = (*l);
let _e594 = (*l);
let _e595 = (*give);
let _e598 = given.uEnergy;
(*C_1) = (_e588 * ((_e589 * (1f - (0.6f * _e590))) + ((_e594 * _e595) * (0.55f + (0.85f * _e598)))));
return;
}
fn hbBeams_f() {
var w: vec4<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec3<f32>;
var param_110: vec2<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: f32;
var param_117: vec3<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: f32;
var param_130: f32;
var param_131: vec3<f32>;
var param_132: vec3<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: vec3<f32>;
var param_152: vec2<f32>;
let _e498 = given.uTime;
let _e502 = (sin(((vec4<f32>(0.047f, 0.031f, 0.061f, 0.039f) * _e498) + vec4<f32>(0f, 2.1f, 4f, 1.3f))) * 0.85f);
w = _e502;
param_89 = vec3<f32>(-13f, 7.4f, 6.5f);
param_90 = vec3<f32>(2.8f, 0f, 3.1f);
param_91 = 0.068f;
let _e504 = given.uDrone;
param_92 = _e504;
param_93 = 1f;
param_94 = 1.05f;
let _e507 = given.uKind[0i];
param_95 = _e507;
param_96 = _e502.xy;
hbBeam_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96));
let _e509 = param_83;
hbS[0i] = _e509;
let _e511 = param_84;
hbA[0i] = _e511;
let _e513 = param_85;
hbC[0i] = _e513;
let _e515 = param_86;
hbF[0i] = _e515;
let _e517 = param_87;
hbR[0i] = _e517;
let _e519 = param_88;
hbLen[0i] = _e519;
param_103 = vec3<f32>(-4.8f, 13f, 4.5f);
param_104 = vec3<f32>(-0.9f, 0f, 3.6f);
param_105 = 0.085f;
let _e522 = given.uPad;
param_106 = _e522;
param_107 = 0.85f;
param_108 = 0.85f;
let _e525 = given.uKind[1i];
param_109 = _e525;
param_110 = _e502.zw;
hbBeam_f((&param_97), (&param_98), (&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
let _e527 = param_97;
hbS[1i] = _e527;
let _e529 = param_98;
hbA[1i] = _e529;
let _e531 = param_99;
hbC[1i] = _e531;
let _e533 = param_100;
hbF[1i] = _e533;
let _e535 = param_101;
hbR[1i] = _e535;
let _e537 = param_102;
hbLen[1i] = _e537;
param_117 = vec3<f32>(-9f, 10f, -1f);
param_118 = vec3<f32>(0.6f, 0f, 6.2f);
param_119 = 0.066f;
let _e540 = given.uTexture;
param_120 = _e540;
param_121 = 0f;
param_122 = 1f;
let _e543 = given.uKind[2i];
param_123 = _e543;
param_124 = _e502.wz;
hbBeam_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119), (&param_120), (&param_121), (&param_122), (&param_123), (&param_124));
let _e545 = param_111;
hbS[2i] = _e545;
let _e547 = param_112;
hbA[2i] = _e547;
let _e549 = param_113;
hbC[2i] = _e549;
let _e551 = param_114;
hbF[2i] = _e551;
let _e553 = param_115;
hbR[2i] = _e553;
let _e555 = param_116;
hbLen[2i] = _e555;
param_131 = vec3<f32>(-9f, 13f, 7.5f);
param_132 = vec3<f32>(1.7f, 0f, 0.5f);
param_133 = 0.043f;
let _e558 = given.uPhrase;
param_134 = _e558;
param_135 = 0f;
param_136 = 0.85f;
let _e561 = given.uKind[3i];
param_137 = _e561;
param_138 = _e502.yx;
hbBeam_f((&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131), (&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138));
let _e563 = param_125;
hbS[3i] = _e563;
let _e565 = param_126;
hbA[3i] = _e565;
let _e567 = param_127;
hbC[3i] = _e567;
let _e569 = param_128;
hbF[3i] = _e569;
let _e571 = param_129;
hbR[3i] = _e571;
let _e573 = param_130;
hbLen[3i] = _e573;
let _e576 = w[2u];
param_145 = vec3<f32>(-12f, 10.5f, 1f);
param_146 = vec3<f32>(0.6f, 3.6f, 8f);
param_147 = 0.048f;
let _e580 = given.uHits;
param_148 = _e580;
param_149 = 0f;
param_150 = 1.3f;
let _e583 = given.uKind[4i];
param_151 = _e583;
param_152 = vec2<f32>((0.4f * _e576), 0f);
hbBeam_f((&param_139), (&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149), (&param_150), (&param_151), (&param_152));
let _e584 = param_139;
hbS[4i] = _e584;
let _e586 = param_140;
hbA[4i] = _e586;
let _e588 = param_141;
hbC[4i] = _e588;
let _e590 = param_142;
hbF[4i] = _e590;
let _e592 = param_143;
hbR[4i] = _e592;
let _e594 = param_144;
hbLen[4i] = _e594;
let _e597 = given.uLow;
let _e601 = given.uSpace;
hbHaze = (0.18f * ((0.8f + (0.6f * _e597)) + (0.3f * _e601)));
return;
}
fn hbHall_f(p_7: ptr<function, vec2<f32>>, ro_4: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>, t_2: ptr<function, f32>, P_8: ptr<function, vec3<f32>>, N_5: ptr<function, vec3<f32>>, stuff: ptr<function, f32>) -> vec3<f32> {
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec3<f32>;
var param_158: f32;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: vec3<f32>;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec2<f32>;
var param_171: vec3<f32>;
var param_172: vec3<f32>;
var param_173: f32;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: f32;
var param_183: bool;
var air: vec3<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec2<f32>;
var phi_6119_: vec3<f32>;
var phi_6123_: vec3<f32>;
var phi_6122_: vec3<f32>;
var phi_6121_: vec3<f32>;
var phi_6120_: i32;
var phi_6125_: vec3<f32>;
var local_13: vec3<f32>;
var phi_6126_: vec3<f32>;
var phi_6130_: vec3<f32>;
var local_14: vec3<f32>;
var phi_6134_: vec3<f32>;
var phi_6133_: vec3<f32>;
var phi_3900_: bool;
var phi_3906_: bool;
var phi_6135_: vec3<f32>;
hbBeams_f();
let _e470 = (*N_5)[0u];
let _e476 = (*P_8)[0u];
let _e481 = (*N_5)[1u];
let _e484 = (*N_5)[0u];
let _e489 = (*P_8)[1u];
param_153 = (0.16f * max(_e489, 0f));
let _e492 = hbFade_f((&param_153));
let _e495 = (((mix(vec3<f32>(0.95f, 0.96f, 1f), vec3<f32>(1f, 0.96f, 0.9f), vec3((0.5f + (0.5f * _e470)))) * mix(0.1f, 1f, smoothstep(-6.5f, 5.5f, _e476))) * ((0.56f + (0.28f * _e481)) - (0.4f * _e484))) * (0.2f + (0.8f * _e492)));
let _e498 = given.uOwn[0i];
let _e502 = given.uOwn[1i];
let _e507 = given.uOwn[2i];
let _e511 = given.uOwn[3i];
let _e517 = given.uOwn[4i];
let _e521 = given.uOwn[5i];
let _e526 = given.uOwn[6i];
let _e530 = given.uOwn[7i];
let _e536 = clamp((4f * max(max(max(abs(_e498), abs(_e502)), max(abs(_e507), abs(_e511))), max(max(abs(_e517), abs(_e521)), max(abs(_e526), abs(_e530))))), 0f, 1f);
let _e537 = (_e536 > 0f);
phi_6122_ = _e495;
if _e537 {
let _e540 = given.uKind[1i];
let _e545 = max(-(_e507), 0f);
let _e557 = (_e495 * (mix(vec3<f32>(1f, 1f, 1f), mix(mix(vec3<f32>(0.95f, 0.96f, 1f), _e540, vec3((0.45f * _e536))), vec3<f32>(1f, 0.97f, 0.92f), vec3((_e545 * 0.4f))), vec3(_e536)) * ((1f - (0.96f * max(_e507, 0f))) + (1.5f * _e545))));
phi_6119_ = _e557;
if (_e502 != 0f) {
phi_6119_ = (_e557 * ((1f + (max(_e502, 0f) * 0.5f)) + ((0.45f * _e502) * step(_e502, 0f))));
}
let _e568 = phi_6119_;
phi_6123_ = _e568;
if (_e526 < 0f) {
phi_6123_ = (_e568 * (1f + (_e526 * 0.25f)));
}
let _e574 = phi_6123_;
phi_6122_ = _e574;
}
let _e576 = phi_6122_;
phi_6121_ = _e576;
phi_6120_ = 0i;
loop {
let _e578 = phi_6121_;
let _e580 = phi_6120_;
let _e583 = hbC[_e580][1u];
phi_6125_ = _e578;
if (_e583 > 0.004f) {
let _e586 = hbS[_e580];
param_154 = _e586;
let _e588 = hbA[_e580];
param_155 = _e588;
let _e590 = hbC[_e580];
param_156 = _e590;
let _e592 = hbF[_e580];
param_157 = _e592;
let _e594 = hbR[_e580];
param_158 = _e594;
let _e596 = hbLen[_e580];
param_159 = _e596;
let _e597 = (*P_8);
param_160 = _e597;
let _e598 = (*N_5);
param_161 = _e598;
let _e599 = hbLit_f((&param_154), (&param_155), (&param_156), (&param_157), (&param_158), (&param_159), (&param_160), (&param_161));
phi_6125_ = (_e578 + _e599);
}
let _e602 = phi_6125_;
local_13 = _e602;
local_14 = _e602;
continue;
continuing {
let _e603 = (_e580 + 1i);
phi_6121_ = _e602;
phi_6120_ = _e603;
break if !((_e603 < 5i));
}
}
let _e606 = (*stuff);
let _e608 = local_13;
let _e609 = (_e608 * _e606);
phi_6126_ = _e609;
if _e537 {
let _e610 = (*P_8);
param_162 = _e610;
let _e611 = (*N_5);
param_163 = _e611;
let _e612 = hbPaint_f((&param_162), (&param_163));
phi_6126_ = (_e609 * _e612);
}
let _e615 = phi_6126_;
let _e616 = (*t_2);
let _e619 = given.uLow;
let _e623 = given.uSpace;
let _e627 = given.uMic;
param_164 = ((_e616 * 0.03f) * (((0.6f + (0.5f * _e619)) + (0.4f * _e623)) + (0.4f * _e627)));
let _e631 = hbFade_f((&param_164));
let _e632 = (1f - _e631);
let _e633 = (*P_8)[1u];
param_165 = (0.2f * max(_e633, 0f));
let _e636 = hbFade_f((&param_165));
let _e640 = (*P_8)[0u];
let _e645 = mix(_e615, ((vec3<f32>(0.24f, 0.243f, 0.245f) * (0.45f + (0.55f * _e636))) * mix(0.4f, 1.15f, smoothstep(-5f, 4f, _e640))), vec3(_e632));
phi_6133_ = _e645;
if _e537 {
let _e648 = given.uKind[1i];
let _e658 = ((mix(vec3<f32>(0.95f, 0.97f, 1f), _e648, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.3f) * ((1f - (0.95f * max(_e507, 0f))) + (2.6f * max(-(_e507), 0f))));
phi_6130_ = _e658;
if (_e502 > 0f) {
let _e662 = (*rd_4)[1u];
param_166 = (abs(_e662) * 5f);
let _e665 = hbFade_f((&param_166));
phi_6130_ = (_e658 * (1f + ((0.6f * _e502) * _e665)));
}
let _e670 = phi_6130_;
let _e671 = (*stuff);
let _e673 = local_14;
let _e675 = (*P_8);
param_167 = _e675;
let _e676 = (*N_5);
param_168 = _e676;
let _e677 = hbPaint_f((&param_167), (&param_168));
let _e679 = (*P_8)[0u];
let _e684 = (*t_2);
let _e691 = mix(_e645, mix(((_e673 * _e671) * _e677), (_e670 * mix(0.75f, 1.1f, smoothstep(-8f, 5f, _e679))), vec3(mix(_e632, 1f, (max(_e502, 0f) * smoothstep(12f, 45f, _e684))))), vec3(_e536));
phi_6134_ = _e691;
if (_e521 != 0f) {
param_169 = _e691;
let _e693 = (*p_7);
param_170 = _e693;
let _e694 = (*ro_4);
param_171 = _e694;
let _e695 = (*rd_4);
param_172 = _e695;
let _e696 = (*t_2);
param_173 = _e696;
let _e697 = (*P_8);
param_174 = _e697;
let _e698 = (*N_5);
param_175 = _e698;
let _e699 = hbFloor_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174), (&param_175));
phi_6134_ = _e699;
}
let _e701 = phi_6134_;
phi_6133_ = _e701;
}
let _e703 = phi_6133_;
let _e704 = (*N_5)[1u];
let _e705 = (_e704 > 0.5f);
phi_3900_ = _e705;
if _e705 {
phi_3900_ = (_e521 <= 0f);
}
let _e708 = phi_3900_;
phi_3906_ = _e708;
if _e708 {
phi_3906_ = (_e526 >= 0f);
}
let _e711 = phi_3906_;
phi_6135_ = _e703;
if _e711 {
let _e713 = (*rd_4)[1u];
let _e714 = (1f + _e713);
let _e719 = (*P_8)[2u];
let _e722 = (*rd_4)[2u];
let _e726 = hbC[1i];
let _e728 = (*rd_4)[0u];
let _e729 = (*rd_4)[1u];
let _e731 = (*rd_4)[2u];
let _e734 = hbS[1i];
param_176 = _e734;
let _e736 = hbA[1i];
param_177 = _e736;
let _e738 = hbR[1i];
param_178 = _e738;
let _e740 = hbLen[1i];
param_179 = _e740;
let _e741 = (*P_8);
param_180 = _e741;
param_181 = vec3<f32>(_e728, -(_e729), _e731);
param_182 = min((((8f + (80f * max(_e502, 0f))) - _e719) / _e722), 9f);
param_183 = false;
let _e742 = hbRay_f((&param_176), (&param_177), (&param_178), (&param_179), (&param_180), (&param_181), (&param_182), (&param_183));
let _e744 = (_e714 * _e714);
let _e745 = hbHaze;
phi_6135_ = (_e703 + (((_e726 * _e742) * _e745) * (0.08f + ((0.5f * _e744) * _e744))));
}
let _e753 = phi_6135_;
let _e754 = (*ro_4);
param_184 = _e754;
let _e755 = (*rd_4);
param_185 = _e755;
let _e756 = (*t_2);
param_186 = _e756;
let _e757 = hbAir_f((&param_184), (&param_185), (&param_186));
air = _e757;
let _e759 = air[1u];
let _e763 = (*p_7);
param_187 = _e763;
let _e764 = hbDust_f((&param_187));
return (_e753 + (_e757 * ((1f / (1f + (0.3f * _e759))) + _e764)));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e427 = (*light);
(*light) = max(_e427, vec3<f32>(0f, 0f, 0f));
let _e429 = (*light);
let _e430 = (*light);
let _e434 = (*light);
(*light) = ((_e429 * (vec3<f32>(1f, 1f, 1f) + (_e430 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e434));
let _e437 = (*light);
return pow(_e437, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hbPage_f(ro_5: ptr<function, vec3<f32>>, rd_5: ptr<function, vec3<f32>>, t1_2: ptr<function, f32>, P1_: ptr<function, vec3<f32>>, N1_: ptr<function, vec3<f32>>, px_1: ptr<function, f32>, S_5: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, c_8: ptr<function, vec2<f32>>, wide_1: ptr<function, f32>, l_1: ptr<function, f32>, rest_1: ptr<function, f32>, kind_1: ptr<function, vec3<f32>>, f_1: ptr<function, f32>, tip: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec3<f32>;
var param_196: f32;
var phi_6141_: vec3<f32>;
var phi_6136_: f32;
var phi_6137_: f32;
var phi_6142_: f32;
var phi_6144_: f32;
var phi_6145_: f32;
var phi_6148_: f32;
var phi_6146_: f32;
let _e450 = (*rest_1);
let _e451 = (*l_1);
let _e455 = (*l_1);
let _e457 = given.uEnergy;
let _e461 = ((_e450 * (1f - (0.5f * _e451))) + (_e455 * (0.55f + (0.85f * _e457))));
if (_e461 < 0.004f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e464 = (*c_8)[0u];
let _e466 = (*c_8)[1u];
let _e467 = vec3<f32>(_e464, 0f, _e466);
let _e470 = given.uOwn[4i];
let _e471 = (_e470 != 0f);
phi_6141_ = _e467;
if _e471 {
let _e472 = abs(_e470);
let _e475 = (*f_1);
let _e476 = (_e475 - 2f);
let _e477 = (*S_5);
let _e480 = (*f_1);
let _e486 = (*f_1);
let _e490 = (*f_1);
let _e494 = vec3(select(0f, 1f, (_e470 > 0f)));
let _e496 = vec3(_e472);
(*S_5) = mix(_e477, mix(vec3<f32>((1f + (1.5f * _e476)), -0.6f, (1f + (1.1f * _e480))), vec3<f32>(((1f + (2.3f * _e476)) + select(0f, 0.7f, (_e486 == 1f))), 10.5f, (10.5f - (0.8f * _e490))), _e494), _e496);
let _e498 = (0.1f * _e476);
let _e504 = normalize(mix(_e467, mix(vec3<f32>(_e498, 0.95f, 0.3f), vec3<f32>((-0.06f * _e476), -0.95f, -0.25f), _e494), _e496));
let _e505 = (*n_1);
(*n_1) = mix(_e505, vec3<f32>(0.8f, _e498, (0.5f + (0.14f * _e476))), _e496);
let _e510 = (*n_1);
let _e514 = (*n_1);
(*n_1) = (_e514 - ((_e504 * dot(_e510, _e504)) * _e472));
let _e516 = (*n_1);
let _e517 = (*n_1);
let _e520 = (*n_1);
(*n_1) = select(vec3<f32>(1f, 0f, 0f), _e520, vec3((dot(_e516, _e517) > 0.0001f)));
let _e525 = (*wide_1);
(*wide_1) = (_e525 * (1f + (0.5f * _e472)));
phi_6141_ = _e504;
}
let _e528 = phi_6141_;
let _e531 = given.uOwn[3i];
if (_e531 < 0f) {
let _e535 = (*wide_1);
(*wide_1) = (_e535 * (1f - (0.9f * _e531)));
}
let _e537 = (*n_1);
let _e539 = (*tip)[0u];
let _e541 = (*tip)[1u];
(*n_1) = normalize((_e537 + vec3<f32>(_e539, 0f, _e541)));
let _e545 = (*rd_5);
let _e546 = (*n_1);
let _e547 = dot(_e545, _e546);
let _e548 = (*S_5);
let _e549 = (*ro_5);
let _e551 = (*n_1);
let _e553 = abs(_e547);
let _e556 = (dot((_e548 - _e549), _e551) / select(_e547, 0.001f, (_e553 < 0.001f)));
let _e558 = given.uTone;
let _e560 = (*l_1);
let _e564 = given.uCue;
let _e568 = (*wide_1);
(*wide_1) = (_e568 * ((0.85f + (0.2f * _e560)) + (_e564 * (1f - _e564))));
let _e570 = (*P1_);
let _e571 = (*S_5);
let _e573 = (*n_1);
let _e574 = dot((_e570 - _e571), _e573);
let _e575 = (*n_1);
let _e576 = (*N1_);
let _e577 = dot(_e575, _e576);
let _e581 = sqrt(max((1f - (_e577 * _e577)), 0.02f));
if (_e556 > 0f) {
let _e583 = (*S_5);
let _e584 = (*ro_5);
let _e586 = (*n_1);
let _e591 = (*px_1);
phi_6136_ = smoothstep(-0.9f, 0.9f, ((_e574 * select(-1f, 1f, (dot((_e583 - _e584), _e586) > 0f))) / (_e591 * _e581)));
} else {
phi_6136_ = 0f;
}
let _e596 = phi_6136_;
let _e597 = (*ro_5);
let _e598 = (*rd_5);
let _e599 = (_e596 > 0f);
if _e599 {
let _e600 = (*t1_2);
phi_6137_ = min(_e556, _e600);
} else {
let _e602 = (*t1_2);
phi_6137_ = _e602;
}
let _e604 = phi_6137_;
let _e606 = (_e597 + (_e598 * _e604));
let _e607 = (*S_5);
let _e608 = (_e606 - _e607);
if _e471 {
phi_6142_ = dot(_e608, _e528);
} else {
let _e611 = (*c_8);
phi_6142_ = dot(_e608.xz, _e611);
}
let _e614 = phi_6142_;
if _e471 {
let _e615 = (*n_1);
phi_6144_ = dot(_e608, cross(_e615, _e528));
} else {
let _e619 = (*c_8)[1u];
let _e621 = (*c_8)[0u];
phi_6144_ = dot(_e608.xz, vec2<f32>(-(_e619), _e621));
}
let _e625 = phi_6144_;
let _e627 = (*wide_1);
let _e629 = max(((_e614 * 1.07f) * _e627), 0.1f);
if _e599 {
let _e630 = (*px_1);
phi_6145_ = min((_e630 / (max(_e553, 0.02f) * _e629)), 0.6f);
} else {
phi_6145_ = 0f;
}
let _e636 = phi_6145_;
let _e646 = (smoothstep(-0.1f, 0.4f, _e614) * (1f - smoothstep(((1f - mix(0.16f, 0.02f, _e558)) - _e636), (1.02f + (0.3f * _e636)), (abs(_e625) / _e629))));
param_188 = _e606;
let _e647 = (*S_5);
param_189 = _e647;
let _e648 = hbPast_f((&param_188), (&param_189));
phi_6148_ = _e646;
if (_e531 > 0f) {
let _e652 = (*tip)[0u];
let _e655 = (*f_1);
param_190 = (((1.1f * _e625) / _e629) + (3f * _e652));
param_191 = (_e655 + 1f);
let _e657 = hbFine_f((&param_190), (&param_191));
phi_6148_ = (_e646 * mix(1f, (_e657 * 1.3f), (_e531 * (1f - smoothstep(0.08f, 0.5f, _e636)))));
}
let _e665 = phi_6148_;
let _e666 = abs(_e574);
let _e667 = (*px_1);
let _e673 = max((1f - (0.25f * _e666)), 0f);
let _e681 = given.uMic;
let _e687 = ((((1f - smoothstep(0f, ((0.032f + (1.28f * _e667)) * _e581), _e666)) * 0.52f) * _e648) + (((((0.036f + (0.048f * _e564)) + (0.032f * _e681)) * _e673) * _e673) * _e673));
phi_6146_ = _e687;
if _e599 {
let _e691 = given.uTime;
let _e695 = given.uTravel;
let _e698 = (*f_1);
let _e701 = ((((_e606.xz * 0.6f) + (vec2<f32>(-0.035f, 0.012f) * _e691)) - (vec2<f32>(0.03f, 0f) * _e695)) + vec2((7f * _e698)));
param_192 = _e701;
let _e702 = noise_f((&param_192));
param_193 = (((_e701 * 2.1f) + vec2((2.2f * _e702))) + (vec2<f32>(0.02f, 0.05f) * _e691));
let _e709 = noise_f((&param_193));
param_194 = (((_e701 * 5f) + (vec2<f32>(3.2f, -2.2f) * _e709)) - vec2(_e702));
let _e715 = noise_f((&param_194));
let _e721 = smoothstep(0.3f, 0.72f, (((0.5f * _e702) + (0.33f * _e709)) + (0.2f * _e715)));
let _e727 = given.uHigh;
let _e730 = given.uKeys;
phi_6146_ = (_e687 + (((((smoothstep(0f, 1.5f, _e614) * ((0.06f + ((1.2f * _e721) * _e721)) + (((((0.5f * _e727) + (1.2f * _e730)) * _e715) * _e715) * _e715))) * min((1f / max(_e553, 0.02f)), 9f)) * 0.19f) * _e648) * _e596));
}
let _e747 = phi_6146_;
let _e750 = given.uOwn[0i];
let _e754 = given.uOwn[1i];
let _e759 = given.uOwn[2i];
let _e767 = given.uOwn[5i];
let _e772 = given.uOwn[6i];
let _e776 = given.uOwn[7i];
let _e782 = clamp((4f * max(max(max(abs(_e750), abs(_e754)), max(abs(_e759), abs(_e531))), max(max(abs(_e470), abs(_e767)), max(abs(_e772), abs(_e776))))), 0f, 1f);
let _e785 = (*l_1);
let _e791 = (*kind_1);
param_195 = _e791;
param_196 = ((0.6f + (0.3f * _e782)) * smoothstep(0f, 0.5f, ((_e785 + 0.1f) + (0.4f * _e782))));
let _e792 = hbGel_f((&param_195), (&param_196));
return (((((_e792 * _e461) * _e747) * _e665) * 8f) / vec3((4f + length(_e608))));
}
fn hbSheet_f(ro_6: ptr<function, vec3<f32>>, rd_6: ptr<function, vec3<f32>>, t_3: ptr<function, f32>, P_9: ptr<function, vec3<f32>>, N_6: ptr<function, vec3<f32>>, px_2: ptr<function, f32>, stuff_1: ptr<function, f32>) -> vec3<f32> {
var L: vec3<f32>;
var lv: array<f32, 5>;
var tip_1: array<vec2<f32>, 5>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec3<f32>;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: vec3<f32>;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: f32;
var rf_1: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: vec3<f32>;
var param_221: vec3<f32>;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: f32;
var param_227: vec3<f32>;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec3<f32>;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var phi_6149_: i32;
var phi_4898_: bool;
var phi_4904_: bool;
var phi_6151_: i32;
var phi_6158_: vec3<f32>;
var phi_6156_: f32;
var phi_6160_: vec3<f32>;
var phi_6159_: vec3<f32>;
var phi_6162_: vec3<f32>;
var phi_6161_: vec3<f32>;
let _e490 = (*stuff_1);
let _e494 = (*N_6)[1u];
let _e498 = (*N_6)[2u];
let _e501 = (((vec3<f32>(0.8f, 0.9f, 1f) * _e490) * 0.02f) * ((0.8f + (0.4f * _e494)) - (0.3f * _e498)));
L = vec3<f32>(0f, 0f, 0f);
let _e503 = given.uTime;
let _e507 = (sin(((vec4<f32>(0.053f, 0.037f, 0.071f, 0.044f) * _e503) + vec4<f32>(0f, 2.1f, 4f, 1.3f))) * vec4<f32>(0.03f, 0.02f, 0.03f, 0.02f));
let _e509 = given.uDrone;
let _e511 = given.uPad;
let _e513 = given.uTexture;
let _e515 = given.uPhrase;
let _e517 = given.uHits;
lv = array<f32, 5>(_e509, _e511, _e513, _e515, (1.3f * _e517));
let _e521 = _e507.zw;
tip_1 = array<vec2<f32>, 5>(_e507.xy, _e521, _e507.zy, _e507.xw, _e521);
phi_6149_ = 0i;
loop {
let _e526 = phi_6149_;
let _e530 = (*ro_6);
param_197 = _e530;
let _e531 = (*rd_6);
param_198 = _e531;
let _e532 = (*t_3);
param_199 = _e532;
let _e533 = (*P_9);
param_200 = _e533;
let _e534 = (*N_6);
param_201 = _e534;
let _e535 = (*px_2);
param_202 = _e535;
let _e537 = table_1[_e526];
param_203 = _e537;
let _e539 = table_2[_e526];
param_204 = _e539;
let _e541 = table_3[_e526];
param_205 = _e541.xy;
let _e545 = table_3[_e526][2u];
param_206 = _e545;
let _e547 = lv[_e526];
param_207 = _e547;
param_208 = select(0f, 0.8f, (_e526 < 1i));
let _e550 = given.uKind[_e526];
param_209 = _e550;
param_210 = f32(_e526);
let _e552 = tip_1[_e526];
param_211 = _e552;
let _e553 = hbPage_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210), (&param_211));
let _e554 = L;
L = (_e554 + _e553);
continue;
continuing {
let _e556 = (_e526 + 1i);
phi_6149_ = _e556;
break if !((_e556 < 5i));
}
}
let _e561 = given.uOwn[0i];
let _e565 = given.uOwn[1i];
let _e570 = given.uOwn[2i];
let _e574 = given.uOwn[3i];
let _e580 = given.uOwn[4i];
let _e584 = given.uOwn[5i];
let _e589 = given.uOwn[6i];
let _e590 = abs(_e589);
let _e593 = given.uOwn[7i];
let _e599 = clamp((4f * max(max(max(abs(_e561), abs(_e565)), max(abs(_e570), abs(_e574))), max(max(abs(_e580), abs(_e584)), max(_e590, abs(_e593))))), 0f, 1f);
phi_6161_ = _e501;
if (_e599 > 0f) {
let _e603 = given.uKind[1i];
let _e604 = mix(vec3<f32>(0.95f, 0.96f, 1f), _e603, vec3<f32>(0.5f, 0.5f, 0.5f));
let _e605 = mix(vec3<f32>(1f, 1f, 1f), _e603, vec3<f32>(0.6f, 0.6f, 0.6f));
let _e607 = max(-(_e570), 0f);
let _e608 = max(_e565, 0f);
let _e609 = (*t_3);
param_212 = (_e609 * 0.05f);
let _e611 = hbFade_f((&param_212));
let _e613 = (*t_3);
let _e617 = (*stuff_1);
let _e618 = (*P_9);
param_213 = _e618;
let _e619 = (*N_6);
param_214 = _e619;
let _e620 = hbPaint_f((&param_213), (&param_214));
let _e628 = (*N_6)[1u];
let _e632 = (*N_6)[0u];
let _e637 = (*P_9)[1u];
param_215 = (0.12f * max(_e637, 0f));
let _e640 = hbFade_f((&param_215));
let _e649 = (*rd_6)[1u];
param_216 = (abs(_e649) * 5f);
let _e652 = hbFade_f((&param_216));
let _e663 = mix(_e501, (mix((((((_e620 * _e617) * _e604) * ((0.03f + (0.95f * _e607)) + (0.12f * _e590))) * ((0.6f + (0.3f * _e628)) - (0.3f * _e632))) * (0.25f + (0.75f * _e640))), ((_e605 * (0.02f + (0.85f * _e607))) * (1f + ((1.4f * _e608) * _e652))), vec3(mix((1f - _e611), 1f, (_e608 * smoothstep(12f, 45f, _e613))))) * (1f - (0.6f * max(_e570, 0f)))), vec3(_e599));
let _e664 = (_e584 > 0f);
phi_4898_ = _e664;
if _e664 {
let _e665 = (*N_6)[1u];
phi_4898_ = (_e665 > 0.9f);
}
let _e668 = phi_4898_;
phi_4904_ = _e668;
if _e668 {
let _e669 = (*P_9)[1u];
phi_4904_ = (_e669 < 0.02f);
}
let _e672 = phi_4904_;
phi_6158_ = _e663;
if _e672 {
let _e673 = (*rd_6);
let _e674 = (*P_9);
param_217 = _e674;
let _e675 = (*t_3);
param_218 = _e675;
let _e676 = hbRip_f((&param_217), (&param_218));
rf_1 = reflect(_e673, _e676);
let _e678 = (*P_9);
let _e679 = (_e678 + vec3<f32>(0f, 0.01f, 0f));
let _e681 = rf_1[1u];
rf_1[1u] = max(_e681, 0.01f);
let _e684 = rf_1[2u];
rf_1[2u] = max(_e684, 0.02f);
let _e687 = rf_1[0u];
if (abs(_e687) < 0.0003f) {
rf_1[0u] = 0.0003f;
}
let _e690 = hbWood;
hbWood = 0f;
param_219 = _e679;
let _e691 = rf_1;
param_220 = _e691;
let _e692 = hbRoom_f((&param_219), (&param_220), (&param_221));
let _e693 = param_221;
let _e694 = rf_1;
let _e696 = (_e679 + (_e694 * _e692));
let _e697 = L;
param_222 = _e696;
param_223 = _e693;
let _e698 = hbPaint_f((&param_222), (&param_223));
hbWood = _e690;
L = vec3<f32>(0f, 0f, 0f);
phi_6151_ = 0i;
loop {
let _e705 = phi_6151_;
param_224 = _e679;
let _e709 = rf_1;
param_225 = _e709;
param_226 = _e692;
param_227 = _e696;
param_228 = _e693;
param_229 = 0.03f;
let _e711 = table_1[_e705];
param_230 = _e711;
let _e713 = table_2[_e705];
param_231 = _e713;
let _e715 = table_3[_e705];
param_232 = _e715.xy;
let _e719 = table_3[_e705][2u];
param_233 = _e719;
let _e721 = lv[_e705];
param_234 = _e721;
param_235 = select(0f, 0.8f, (_e705 < 1i));
let _e724 = given.uKind[_e705];
param_236 = _e724;
param_237 = f32(_e705);
let _e726 = tip_1[_e705];
param_238 = _e726;
let _e727 = hbPage_f((&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235), (&param_236), (&param_237), (&param_238));
let _e728 = L;
L = (_e728 + _e727);
continue;
continuing {
let _e730 = (_e705 + 1i);
phi_6151_ = _e730;
break if !((_e730 < 5i));
}
}
let _e736 = (*t_3);
param_239 = ((_e736 + _e692) * 0.05f);
let _e739 = hbFade_f((&param_239));
let _e743 = L;
let _e745 = given.uLow;
L = _e697;
let _e751 = (*rd_6)[1u];
phi_6158_ = mix(_e663, ((_e663 * 0.15f) + ((mix((((_e698 * 0.5f) * _e604) * (0.03f + (0.8f * _e607))), (_e605 * (0.02f + (0.5f * _e607))), vec3((1f - _e739))) + (_e743 * (0.75f + (0.5f * _e745)))) * (0.3f + (0.7f * pow(clamp((1f + _e751), 0f, 1f), 3f))))), vec3(_e584));
}
let _e762 = phi_6158_;
phi_6159_ = _e762;
if (_e584 < 0f) {
let _e764 = (*rd_6)[1u];
if (_e764 < -0.001f) {
let _e767 = (*ro_6)[1u];
let _e769 = (*rd_6)[1u];
phi_6156_ = max(((0.9f - _e767) / _e769), 0f);
} else {
phi_6156_ = 1000f;
}
let _e773 = phi_6156_;
let _e774 = (*t_3);
phi_6160_ = _e762;
if (_e773 < _e774) {
let _e776 = (*ro_6);
let _e777 = (*rd_6);
let _e778 = (*t_3);
let _e782 = (_e776 + (_e777 * mix(_e773, _e778, 0.3f))).xz;
param_240 = ((_e782 * 0.5f) + (vec2<f32>(0.08f, -0.03f) * _e503));
let _e786 = noise_f((&param_240));
param_241 = (((_e782 * 1.3f) - (vec2<f32>(0.05f, 0.04f) * _e503)) + vec2<f32>(5f, 5f));
let _e792 = noise_f((&param_241));
let _e794 = ((_e786 * 0.6f) + (0.4f * _e792));
let _e796 = (*t_3);
let _e805 = (-(_e584) * (1f - exp((-((_e796 - _e773)) * (0.2f + ((1.5f * _e794) * _e794))))));
let _e813 = given.uKind[0i];
let _e826 = L;
L = (_e826 * (1f + ((0.6f * _e805) * _e794)));
phi_6160_ = mix(_e762, ((((_e605 * (0.05f + (0.5f * _e607))) + (_e603 * 0.12f)) + (((_e813 * 0.5f) * _e813) * _e509)) * (0.5f + (0.8f * _e794))), vec3(_e805));
}
let _e829 = phi_6160_;
phi_6159_ = _e829;
}
let _e831 = phi_6159_;
phi_6162_ = _e831;
if (_e607 > 0f) {
let _e834 = L[0u];
let _e836 = L[1u];
let _e838 = L[2u];
let _e840 = max(_e834, max(_e836, _e838));
let _e841 = L;
L = (_e841 * (1f - (0.8f * _e607)));
phi_6162_ = (_e831 * mix(vec3<f32>(1f, 1f, 1f), exp(((-((vec3(_e840) - _e841)) * 2.4f) - vec3((0.3f * _e840)))), vec3(_e607)));
}
let _e857 = phi_6162_;
phi_6161_ = _e857;
}
let _e859 = phi_6161_;
let _e860 = L;
let _e862 = given.uLow;
let _e866 = given.uSpace;
return (_e859 + (_e860 * ((0.75f + (0.5f * _e862)) + (0.2f * _e866))));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_7: vec3<f32>;
var eye: vec3<f32>;
var param_242: f32;
var param_243: f32;
var param_244: vec3<f32>;
var param_245: vec3<f32>;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: f32;
var param_253: vec3<f32>;
var param_254: vec3<f32>;
var param_255: f32;
var param_256: f32;
var param_257: vec3<f32>;
var param_258: vec2<f32>;
var param_259: vec3<f32>;
var param_260: vec3<f32>;
var param_261: f32;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: f32;
var param_265: vec3<f32>;
let _e454 = (*p_8)[0u];
let _e456 = (*p_8)[1u];
rd_7 = normalize(vec3<f32>(_e454, (_e456 - 0.1f), 1.25f));
eye = vec3<f32>(0.6f, 2.7f, -6.6f);
hbWood = 0f;
let _e462 = given.uOwn[0i];
let _e466 = given.uOwn[1i];
let _e471 = given.uOwn[2i];
let _e475 = given.uOwn[3i];
let _e481 = given.uOwn[4i];
let _e485 = given.uOwn[5i];
let _e490 = given.uOwn[6i];
let _e494 = given.uOwn[7i];
if (clamp((4f * max(max(max(abs(_e462), abs(_e466)), max(abs(_e471), abs(_e475))), max(max(abs(_e481), abs(_e485)), max(abs(_e490), abs(_e494))))), 0f, 1f) > 0f) {
if (_e494 > 0f) {
let _e505 = eye[1u];
eye[1u] = (_e505 - (1.9f * _e494));
param_242 = (0.42f * _e494);
let _e508 = rot_f((&param_242));
let _e509 = rd_7;
let _e511 = (_e508 * _e509.yz);
rd_7[1u] = _e511.x;
rd_7[2u] = _e511.y;
}
if (_e494 < 0f) {
let _e519 = eye[1u];
eye[1u] = (_e519 - (6f * _e494));
let _e523 = eye[2u];
eye[2u] = (_e523 - (0.6f * _e494));
param_243 = (0.66f * _e494);
let _e526 = rot_f((&param_243));
let _e527 = rd_7;
let _e529 = (_e526 * _e527.yz);
rd_7[1u] = _e529.x;
rd_7[2u] = _e529.y;
}
if (_e466 < 0f) {
let _e536 = eye[1u];
eye[1u] = min(_e536, (4.3f + (40f * (1f + _e466))));
}
let _e542 = rd_7[2u];
rd_7[2u] = max(_e542, 0.02f);
}
let _e544 = eye;
param_244 = _e544;
let _e545 = rd_7;
param_245 = _e545;
let _e546 = hbRoom_f((&param_244), (&param_245), (&param_246));
let _e547 = param_246;
let _e550 = given.uRes[1u];
let _e552 = (_e546 / (_e550 * 1.25f));
let _e553 = eye;
let _e554 = rd_7;
let _e556 = (_e553 + (_e554 * _e546));
param_247 = _e556;
param_248 = _e547;
param_249 = _e552;
let _e557 = hbStuff_f((&param_247), (&param_248), (&param_249));
let _e559 = given.uVar;
if (_e559 > 0.5f) {
let _e561 = eye;
param_250 = _e561;
let _e562 = rd_7;
param_251 = _e562;
param_252 = _e546;
param_253 = _e556;
param_254 = _e547;
param_255 = _e552;
param_256 = _e557;
let _e563 = hbSheet_f((&param_250), (&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256));
param_257 = _e563;
let _e564 = screenOf_f((&param_257));
return _e564;
}
let _e565 = (*p_8);
param_258 = _e565;
let _e566 = eye;
param_259 = _e566;
let _e567 = rd_7;
param_260 = _e567;
param_261 = _e546;
param_262 = _e556;
param_263 = _e547;
param_264 = _e557;
let _e568 = hbHall_f((&param_258), (&param_259), (&param_260), (&param_261), (&param_262), (&param_263), (&param_264));
param_265 = _e568;
let _e569 = screenOf_f((&param_265));
return _e569;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_266: f32;
var phi_6163_: f32;
let _e430 = given.uStand[0u];
param_266 = _e430;
let _e431 = rot_f((&param_266));
let _e432 = (*p_9);
(*p_9) = (_e431 * _e432);
let _e436 = given.uBend[0u];
if (_e436 > 1.5f) {
let _e438 = (6.2831855f / _e436);
let _e439 = (*p_9);
let _e440 = length(_e439);
if (_e440 > 0.00001f) {
let _e443 = (*p_9)[1u];
let _e445 = (*p_9)[0u];
phi_6163_ = atan2(_e443, _e445);
} else {
phi_6163_ = 0f;
}
let _e448 = phi_6163_;
let _e455 = abs(((_e448 - (floor((_e448 / _e438)) * _e438)) - (3.1415927f / _e436)));
(*p_9) = (vec2<f32>(cos(_e455), sin(_e455)) * _e440);
}
let _e462 = given.uBend[1u];
let _e464 = (*p_9);
let _e465 = (*p_9);
let _e470 = (*p_9);
(*p_9) = (_e470 * max(0.2f, (1f + ((0.55f * _e462) * dot(_e464, _e465)))));
let _e474 = given.uBend[2u];
let _e477 = (*p_9)[1u];
let _e480 = given.uTime;
let _e484 = (*p_9)[1u];
let _e492 = (*p_9)[0u];
let _e497 = (*p_9)[0u];
let _e506 = (*p_9);
(*p_9) = (_e506 + (vec2<f32>((sin(((_e477 * 9f) + (_e480 * 0.53f))) + (0.6f * sin(((_e484 * 21f) - (_e480 * 0.71f))))), (sin(((_e492 * 8f) - (_e480 * 0.47f))) + (0.6f * sin(((_e497 * 19f) + (_e480 * 0.67f)))))) * (0.02f * _e474)));
let _e508 = (*p_9);
let _e511 = given.uStand[3u];
let _e515 = given.uStand;
return ((_e508 / vec2(_e511)) + _e515.yz);
}
fn main_1() {
var param_267: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec3<f32>;
var param_270: vec2<f32>;
var param_271: vec3<f32>;
var param_272: f32;
var param_273: vec3<f32>;
var param_274: vec2<f32>;
var phi_6014_: vec2<f32>;
var phi_6015_: vec3<f32>;
let _e435 = gl_FragCoord_1[0u];
let _e438 = given.uRes[1u];
let _e440 = gl_FragCoord_1[1u];
let _e442 = gl_FragCoord_1;
let _e447 = vec4<f32>(_e435, (_e438 - _e440), _e442.z, _e442.w).xy;
let _e449 = given.uRes;
let _e453 = ((_e447 - (_e449 * 0.5f)) / vec2(_e438));
let _e455 = given.uSize;
let _e458 = (_e453 / vec2((0.5f + _e455)));
let _e460 = given.uWorld;
let _e461 = (_e460 > 0.5f);
phi_6014_ = _e458;
if _e461 {
param_267 = _e458;
let _e462 = worldStand_f((&param_267));
phi_6014_ = _e462;
}
let _e464 = phi_6014_;
param_268 = _e464;
let _e465 = render_f((&param_268));
let _e466 = max(_e465, vec3<f32>(0f, 0f, 0f));
phi_6015_ = _e466;
if _e461 {
param_269 = _e466;
param_270 = _e453;
let _e467 = worldColour_f((&param_269), (&param_270));
phi_6015_ = _e467;
}
let _e469 = phi_6015_;
param_271 = _e469;
let _e471 = given.uHue;
param_272 = _e471;
let _e472 = hueShift_f((&param_271), (&param_272));
param_273 = _e472;
let _e473 = grade_f((&param_273));
let _e475 = given.uTime;
param_274 = (_e447 + vec2((fract(_e475) * 91.7f)));
let _e480 = hash21_f((&param_274));
let _e485 = clamp((_e473 + vec3(((_e480 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e485.x, _e485.y, _e485.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
