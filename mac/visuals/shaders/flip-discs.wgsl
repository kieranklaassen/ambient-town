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
var<private> fdN: vec3<f32>;
var<private> fdO: vec3<f32>;
var<private> fdU: vec3<f32>;
var<private> fdV: vec3<f32>;
var<private> fdLean: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e433 = (*p);
(*p) = fract((_e433 * vec2<f32>(105.354f, 406.228f)));
let _e436 = (*p);
let _e437 = (*p);
let _e440 = (*p);
(*p) = (_e440 + vec2(dot(_e436, (_e437 + vec2<f32>(47.04f, 47.04f)))));
let _e444 = (*p)[0u];
let _e446 = (*p)[1u];
return fract((_e444 * _e446));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e433 = (*c);
let _e441 = (*c)[2u];
let _e445 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e433.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e445)) * _e441);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e435 = (*c_1);
let _e440 = (*c_1);
let _e446 = (*c_1)[2u];
let _e448 = (*c_1)[1u];
let _e451 = mix(vec4<f32>(_e435.z, _e435.y, -1f, 0.6666667f), vec4<f32>(_e440.y, _e440.z, 0f, -0.33333334f), vec4(step(_e446, _e448)));
q = _e451;
let _e454 = (*c_1)[0u];
let _e459 = (*c_1)[0u];
let _e464 = q[0u];
let _e465 = (*c_1)[0u];
r = mix(vec4<f32>(_e451.x, _e451.y, _e451.w, _e454), vec4<f32>(_e459, _e451.y, _e451.z, _e451.x), vec4(step(_e464, _e465)));
let _e470 = r[0u];
let _e472 = r[3u];
let _e474 = r[1u];
let _e476 = (_e470 - min(_e472, _e474));
let _e478 = r[2u];
let _e479 = r[3u];
let _e480 = r[1u];
let _e487 = r[0u];
let _e490 = r[0u];
return vec3<f32>(abs((_e478 + ((_e479 - _e480) / ((6f * _e476) + 0.000001f)))), (_e476 / (_e487 + 0.000001f)), _e490);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5828_: bool;
let _e437 = given.uCalm;
let _e438 = (_e437 <= 0f);
phi_5828_ = _e438;
if _e438 {
let _e440 = given.uPull;
phi_5828_ = (_e440 <= 0f);
}
let _e443 = phi_5828_;
if _e443 {
let _e444 = (*c_2);
return _e444;
}
let _e445 = (*c_2);
param = _e445;
let _e446 = gradeToHsv_f((&param));
h = _e446;
let _e448 = given.uArcMid;
let _e450 = given.uArcWide;
let _e452 = h[0u];
let _e460 = h[1u];
let _e463 = h[2u];
param_1 = vec3<f32>(fract((_e448 + (_e450 * sin((6.2831855f * (_e452 - 0.32f)))))), (_e460 * 0.9f), _e463);
let _e465 = gradeToRgb_f((&param_1));
let _e466 = (*c_2);
let _e468 = given.uPull;
(*c_2) = mix(_e466, _e465, vec3(_e468));
let _e471 = (*c_2);
let _e473 = (*c_2);
(*c_2) = mix(_e473, vec3(dot(_e471, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e437));
let _e477 = min(_e437, 0.5f);
let _e478 = (*c_2);
return ((_e478 * (1f - (0.2f * _e477))) + vec3((0.024f * _e477)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e434 = (*turn);
let _e435 = (_e434 * 6.2831855f);
let _e436 = cos(_e435);
let _e437 = (*c_3);
let _e439 = (*c_3);
let _e444 = (*c_3);
return (((_e437 * _e436) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e439) * sin(_e435))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e444)) * (1f - _e436)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e433 = (*c_4);
return dot(_e433, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6096_: f32;
var phi_6097_: vec3<f32>;
var phi_6098_: f32;
let _e437 = (*c_5);
let _e441 = given.uTouch[0u];
(*c_5) = (min(_e437, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e441)));
let _e445 = (*c_5);
let _e448 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e445, vec3((1f + (select(1.1f, 0.7f, (_e448 < 0f)) * _e448)))), vec3<f32>(0f, 0f, 0f));
let _e456 = (*c_5);
param_2 = _e456;
let _e457 = worldLight_f((&param_2));
let _e460 = given.uTouch[3u];
phi_6096_ = _e457;
if (_e460 > 0f) {
let _e462 = (*c_5);
(*c_5) = max((_e462 + vec3((_e460 * (1f - (2f * min(_e457, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e470 = (*c_5);
param_3 = _e470;
let _e471 = worldLight_f((&param_3));
phi_6096_ = _e471;
}
let _e473 = phi_6096_;
let _e475 = given.uToned;
if (_e475 > 0f) {
let _e477 = clamp(_e473, 0f, 1f);
if (_e477 < 0.5f) {
let _e481 = given.uTones[0i];
let _e484 = given.uTones[1i];
phi_6097_ = mix(_e481, _e484, vec3(smoothstep(0f, 0.5f, _e477)));
} else {
let _e490 = given.uTones[1i];
let _e493 = given.uTones[2i];
phi_6097_ = mix(_e490, _e493, vec3(smoothstep(0.5f, 1f, _e477)));
}
let _e498 = phi_6097_;
let _e499 = (*c_5);
(*c_5) = mix(_e499, _e498, vec3(_e475));
}
let _e502 = (*c_5);
param_4 = _e502;
let _e503 = worldLight_f((&param_4));
let _e505 = (*c_5);
let _e508 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e503), _e505, vec3((1f + (select(1.2f, 1f, (_e508 < 0f)) * _e508)))), vec3<f32>(0f, 0f, 0f));
let _e518 = given.uMist[3u];
if (_e518 > 0f) {
let _e521 = (*p_1)[1u];
let _e523 = clamp((0.5f + _e521), 0f, 1f);
let _e525 = given.uMistFrom;
if (_e525 < 0f) {
phi_6098_ = mix(1f, (1f - _e523), -(_e525));
} else {
phi_6098_ = mix(1f, _e523, _e525);
}
let _e532 = phi_6098_;
let _e533 = (*c_5);
let _e535 = given.uMist;
(*c_5) = mix(_e533, _e535.xyz, vec3(clamp((_e518 * mix(1f, (1.4f * _e532), abs(_e525))), 0f, 1f)));
}
let _e544 = (*c_5);
let _e546 = given.uEdge;
let _e547 = (*p_1);
return (_e544 * (1f - (_e546 * smoothstep(0.3f, 1.05f, length((_e547 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fdRing_f(u: ptr<function, vec2<f32>>) -> f32 {
var phi_6005_: vec2<f32>;
let _e434 = given.uVar;
if (_e434 < 0.5f) {
let _e436 = (*u);
phi_6005_ = ((_e436 - vec2<f32>(0.62f, 0.45f)) * vec2<f32>(3.2f, 1f));
} else {
let _e439 = (*u);
phi_6005_ = ((_e439 - vec2<f32>(0.15f, 0.5f)) * vec2<f32>(2.1f, 1.55f));
}
let _e443 = phi_6005_;
let _e447 = given.uHits;
let _e450 = ((length(_e443) - 0.12f) - (1.1f * (1f - _e447)));
return exp(((-(_e450) * _e450) * 60f));
}
fn fdPaint_f(m: ptr<function, vec4<f32>>) -> vec3<f32> {
var hue: vec3<f32>;
var phi_6011_: vec3<f32>;
let _e435 = (*m)[3u];
if (_e435 > 0.004f) {
let _e437 = (*m);
let _e439 = (*m)[3u];
phi_6011_ = (_e437.xyz / vec3(_e439));
} else {
phi_6011_ = vec3<f32>(0.5f, 0.5f, 0.5f);
}
let _e443 = phi_6011_;
hue = _e443;
let _e445 = hue[0u];
let _e447 = hue[1u];
let _e449 = hue[2u];
let _e454 = (_e443 / vec3(max(max(_e445, max(_e447, _e449)), 0.1f)));
hue = _e454;
let _e457 = given.uOwn[1i];
let _e464 = mix(mix(vec3<f32>(1f, 0.86f, 0.4f), vec3<f32>(0.04f, 0.36f, 0.29f), vec3(max(-(_e457), 0f))), vec3<f32>(0.97f, 0.93f, 0.85f), vec3(max(_e457, 0f)));
let _e475 = (*m)[3u];
return mix(_e464, ((_e464 * 0.25f) + ((mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e454, vec3<f32>(0.9f, 0.9f, 0.9f)) * 0.75f) * max(max(_e464.x, _e464.y), _e464.z))), vec3((0.62f * clamp((_e475 * 1.4f), 0f, 1f))));
}
fn fdForm_f(q_1: ptr<function, vec2<f32>>) -> f32 {
let _e435 = given.uOwn[3i];
let _e439 = (*q_1);
let _e442 = (*q_1)[0u];
let _e445 = (*q_1)[1u];
let _e449 = (*q_1);
return mix(mix(length(_e439), max(abs(_e442), abs(_e445)), max(-(_e435), 0f)), length((_e449 * vec2<f32>(0.92f, 1.6f))), max(_e435, 0f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e433 = (*x);
let _e435 = (clamp(_e433, 0f, 1f) * 15f);
let _e437 = i32(floor(_e435));
let _e440 = given.uBands[_e437];
let _e445 = given.uBands[min((_e437 + 1i), 15i)];
return mix(_e440, _e445, fract(_e435));
}
fn fdWeather_f(u_1: ptr<function, vec2<f32>>) -> f32 {
var phi_6004_: f32;
let _e434 = (*u_1)[1u];
let _e435 = (1f - _e434);
let _e437 = given.uTime;
let _e440 = given.uOwn[4i];
let _e445 = given.uVar;
if (_e445 < 0.5f) {
let _e448 = (*u_1)[0u];
let _e456 = (*u_1)[0u];
let _e464 = (*u_1)[0u];
let _e478 = (*u_1)[0u];
phi_6004_ = max(((((0.34f + (0.16f * sin((((_e448 * 5.2f) - (_e437 * 0.037f)) + 0.6f)))) + (0.06f * sin((((_e456 * 12.7f) + (_e437 * 0.053f)) + 1f)))) - _e435) * 7.692308f), ((0.75f - (12f * abs((_e435 - (0.52f + (0.17f * sin((((_e464 * 3.7f) + (_e437 * 0.029f)) + 3.5f)))))))) + (0.7f * sin((((_e478 * 9f) - (_e437 * 0.045f)) + 2f)))));
} else {
let _e488 = (*u_1)[0u];
let _e492 = (*u_1)[1u];
let _e498 = (*u_1)[1u];
phi_6004_ = ((1.9f * sin(((((_e488 * 15f) - (_e437 * 0.065f)) + (0.9f * sin(((_e492 * 3.1f) + 0.7f)))) + (0.35f * sin(((_e498 * 7.7f) + (_e437 * 0.03f))))))) - 0.2f);
}
let _e509 = phi_6004_;
let _e511 = (*u_1)[0u];
let _e520 = (*u_1)[0u];
let _e533 = (*u_1)[0u];
return mix(mix(_e509, ((1.7f * sin((((_e511 * 19f) + (_e435 * 13f)) - (_e437 * 0.12f)))) - 0.3f), max(-(_e440), 0f)), (((2.6f * sin((((_e520 * 13f) + (0.8f * sin(((_e435 * 4f) + (_e437 * 0.05f))))) + (_e437 * 0.041f)))) * sin((((_e435 * 8.5f) + (0.9f * sin((_e533 * 9f)))) - (_e437 * 0.06f)))) - 0.6f), max(_e440, 0f));
}
fn fdS_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e435 = (*x_1);
let _e436 = (*a);
let _e438 = (*b);
let _e439 = (*a);
(*x_1) = clamp(((_e435 - _e436) / (_e438 - _e439)), 0f, 1f);
let _e443 = (*x_1);
let _e444 = (*x_1);
let _e446 = (*x_1);
return ((_e443 * _e444) * (3f - (2f * _e446)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_353_: bool;
var phi_360_: bool;
var phi_367_: bool;
let _e434 = (*uv)[0u];
let _e435 = (_e434 < 0f);
phi_353_ = _e435;
if !(_e435) {
let _e437 = (*uv)[0u];
phi_353_ = (_e437 > 1f);
}
let _e440 = phi_353_;
phi_360_ = _e440;
if !(_e440) {
let _e443 = (*uv)[1u];
phi_360_ = (_e443 < 0f);
}
let _e446 = phi_360_;
phi_367_ = _e446;
if !(_e446) {
let _e449 = (*uv)[1u];
phi_367_ = (_e449 > 1f);
}
let _e452 = phi_367_;
if _e452 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e453 = (*uv);
let _e454 = textureSample(uMapT, uMapS, _e453);
return _e454;
}
fn fdTurn_f(u_2: ptr<function, vec2<f32>>, id: ptr<function, vec2<f32>>, m_1: ptr<function, vec4<f32>>) -> f32 {
var param_5: vec2<f32>;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_6006_: f32;
var phi_6007_: f32;
var phi_6010_: f32;
let _e468 = (*u_2);
param_5 = _e468;
let _e469 = piece_f((&param_5));
param_6 = 0f;
param_7 = 0.03f;
let _e471 = (*u_2)[0u];
param_8 = _e471;
let _e472 = fdS_f((&param_6), (&param_7), (&param_8));
param_9 = 1f;
param_10 = 0.95f;
let _e474 = (*u_2)[0u];
param_11 = _e474;
let _e475 = fdS_f((&param_9), (&param_10), (&param_11));
(*m_1) = ((_e469 * _e472) * _e475);
let _e477 = (*id);
param_12 = _e477;
let _e478 = hash21_f((&param_12));
let _e479 = (*id);
param_13 = (_e479 + vec2<f32>(71.3f, 71.3f));
let _e481 = hash21_f((&param_13));
let _e483 = (*u_2)[1u];
let _e484 = (1f - _e483);
let _e485 = (*u_2);
param_14 = _e485;
let _e486 = fdWeather_f((&param_14));
let _e488 = (*m_1)[3u];
let _e490 = given.uEnergy;
let _e495 = max(_e486, mix(_e486, 1.3f, clamp((_e488 * (1f + _e490)), 0f, 1f)));
let _e497 = given.uVar;
let _e498 = (_e497 < 0.5f);
if _e498 {
let _e499 = (*u_2)[0u];
phi_6006_ = _e499;
} else {
let _e500 = (*u_2)[1u];
phi_6006_ = _e500;
}
let _e502 = phi_6006_;
if ((_e502 > 0f) && (_e502 < 1f)) {
param_15 = _e502;
let _e506 = band_f((&param_15));
phi_6007_ = (_e506 * (0.6f + (0.7f * _e490)));
} else {
phi_6007_ = 0f;
}
let _e511 = phi_6007_;
if _e498 {
param_16 = -0.03f;
param_17 = 0.05f;
param_18 = (((0.3f * _e511) - 0.04f) - _e484);
let _e515 = fdS_f((&param_16), (&param_17), (&param_18));
phi_6010_ = (_e495 - (2.6f * _e515));
} else {
let _e519 = (*u_2)[1u];
let _e526 = (*u_2)[0u];
param_19 = -0.03f;
param_20 = 0.07f;
param_21 = ((((0.34f * _e511) * (0.55f + (0.45f * sin((_e519 * 50f))))) - 0.06f) - _e526);
let _e528 = fdS_f((&param_19), (&param_20), (&param_21));
phi_6010_ = max(_e495, mix(_e495, 1.4f, _e528));
}
let _e532 = phi_6010_;
param_22 = -1f;
param_23 = 1f;
param_24 = (_e532 + (0.6f * (_e478 - 0.5f)));
let _e536 = fdS_f((&param_22), (&param_23), (&param_24));
let _e539 = given.uLevel;
let _e542 = (*u_2)[0u];
let _e546 = (*u_2)[0u];
let _e552 = given.uTime;
let _e561 = (*u_2)[0u];
let _e563 = given.uLoop;
let _e566 = ((_e561 - _e563) * select(26f, 64f, _e498));
param_25 = 0f;
param_26 = 0.04f;
param_27 = _e563;
let _e571 = fdS_f((&param_25), (&param_26), (&param_27));
param_28 = 1f;
param_29 = 0.96f;
param_30 = _e563;
let _e573 = fdS_f((&param_28), (&param_29), (&param_30));
let _e577 = given.uKeys;
param_31 = 0.9f;
param_32 = 0.93f;
param_33 = _e481;
let _e579 = fdS_f((&param_31), (&param_32), (&param_33));
let _e583 = given.uHits;
let _e587 = (*u_2);
param_34 = _e587;
let _e588 = fdRing_f((&param_34));
let _e591 = (*u_2)[0u];
let _e595 = clamp(((_e591 + (0.4f * _e484)) * 0.71428573f), 0f, 1f);
let _e598 = given.uCue;
param_35 = _e595;
param_36 = (_e595 + 0.3f);
param_37 = (1.3f * (1f - _e598));
let _e601 = fdS_f((&param_35), (&param_36), (&param_37));
return (((mix(((3.1415927f * _e536) + (((0.16f + (0.12f * _e539)) * sin(((((_e542 * 29f) + (_e484 * 19f)) + (2f * sin((_e546 * 7f)))) - (_e552 * 0.19f)))) + (0.16f * (_e481 - 0.5f)))), 1.5707964f, (((0.92f * exp((-(_e566) * _e566))) * _e571) * _e573)) + ((1.1f * _e577) * _e579)) + (((6f * _e583) * (1f - _e583)) * _e588)) + (6.2831855f * _e601));
}
fn fdGlass_f(k: ptr<function, f32>, pale: ptr<function, vec3<f32>>) -> vec3<f32> {
var c_6: vec3<f32>;
var phi_5998_: f32;
var phi_5999_: f32;
var phi_6000_: f32;
var phi_6001_: f32;
let _e435 = (*k);
let _e437 = i32(clamp(_e435, 0f, 4f));
if (_e437 == 0i) {
let _e440 = given.uDrone;
phi_6001_ = _e440;
} else {
if (_e437 == 1i) {
let _e443 = given.uPad;
phi_6000_ = _e443;
} else {
if (_e437 == 2i) {
let _e446 = given.uTexture;
phi_5999_ = _e446;
} else {
if (_e437 == 3i) {
let _e449 = given.uPhrase;
phi_5998_ = _e449;
} else {
let _e451 = given.uHits;
phi_5998_ = _e451;
}
let _e453 = phi_5998_;
phi_5999_ = _e453;
}
let _e455 = phi_5999_;
phi_6000_ = _e455;
}
let _e457 = phi_6000_;
phi_6001_ = _e457;
}
let _e459 = phi_6001_;
let _e462 = given.uKind[_e437];
c_6 = _e462;
let _e464 = c_6[0u];
let _e466 = c_6[1u];
let _e468 = c_6[2u];
let _e473 = (_e462 / vec3(max(max(_e464, max(_e466, _e468)), 0.05f)));
let _e476 = mix(vec3(dot(_e473, vec3<f32>(0.333f, 0.333f, 0.333f))), _e473, vec3<f32>(0.75f, 0.75f, 0.75f));
c_6 = _e476;
let _e477 = (*pale);
let _e489 = given.uCue;
return ((_e477 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e476 * 0.62f)), vec3((0.7f * clamp((_e459 * 1.2f), 0f, 1f))))) * ((1f + (0.08f * _e459)) + (0.1f * _e489)));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_38: vec2<f32>;
var param_39: vec2<f32>;
let _e435 = (*p_2);
param_38 = _e435;
let _e436 = hash21_f((&param_38));
let _e437 = (*p_2);
param_39 = ((_e437 + vec2(_e436)) + vec2<f32>(17.3f, 17.3f));
let _e441 = hash21_f((&param_39));
return vec2<f32>(_e436, _e441);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
let _e438 = (*p_3);
let _e439 = floor(_e438);
let _e440 = (*p_3);
let _e441 = fract(_e440);
f = ((_e441 * _e441) * (vec2<f32>(3f, 3f) - (_e441 * 2f)));
param_40 = _e439;
let _e446 = hash21_f((&param_40));
param_41 = (_e439 + vec2<f32>(1f, 0f));
let _e448 = hash21_f((&param_41));
let _e450 = f[0u];
param_42 = (_e439 + vec2<f32>(0f, 1f));
let _e453 = hash21_f((&param_42));
param_43 = (_e439 + vec2<f32>(1f, 1f));
let _e455 = hash21_f((&param_43));
let _e456 = f[0u];
let _e459 = f[1u];
return mix(mix(_e446, _e448, _e450), mix(_e453, _e455, _e456), _e459);
}
fn fdSky_f(k_1: ptr<function, f32>, pale_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: vec3<f32>;
let _e438 = (*k_1);
let _e440 = floor(clamp(_e438, 0f, 3.999f));
param_44 = _e440;
let _e441 = (*pale_1);
param_45 = _e441;
let _e442 = fdGlass_f((&param_44), (&param_45));
param_46 = (_e440 + 1f);
let _e444 = (*pale_1);
param_47 = _e444;
let _e445 = fdGlass_f((&param_46), (&param_47));
let _e446 = (*k_1);
return mix(_e442, _e445, vec3(smoothstep(0f, 1f, (clamp(_e446, 0f, 4f) - _e440))));
}
fn fdOut_f(q_2: ptr<function, vec2<f32>>, pale_2: ptr<function, vec3<f32>>, stone: ptr<function, vec3<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var param_48: f32;
var param_49: vec3<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var phi_6003_: vec3<f32>;
var phi_6002_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
let _e454 = (*q_2)[0u];
param_48 = (2f + (2.4f * _e454));
let _e457 = (*pale_2);
param_49 = _e457;
let _e458 = fdSky_f((&param_48), (&param_49));
let _e461 = given.uOwn[0i];
let _e463 = max(-(_e461), 0f);
param_50 = 0f;
param_51 = 0.75f;
let _e466 = (*q_2)[1u];
param_52 = _e466;
let _e467 = fdS_f((&param_50), (&param_51), (&param_52));
let _e470 = (*q_2)[0u];
let _e473 = given.uTime;
let _e476 = (*q_2)[1u];
param_53 = vec2<f32>(((_e470 * 1.6f) + (_e473 * 0.006f)), (_e476 * 6f));
let _e479 = noise_f((&param_53));
let _e481 = (*q_2)[0u];
let _e485 = (*q_2)[1u];
param_54 = vec2<f32>(((_e481 * 3.7f) - (_e473 * 0.008f)), (_e485 * 14f));
let _e488 = noise_f((&param_54));
let _e492 = given.uMic;
param_55 = 0f;
param_56 = 0.1f;
let _e497 = (*q_2)[1u];
param_57 = _e497;
let _e498 = fdS_f((&param_55), (&param_56), (&param_57));
let _e502 = (*q_2);
let _e508 = length((_e502 - vec2<f32>(-0.43f, (0.36f - (0.15f * max(_e461, 0f))))));
let _e509 = (*pale_2);
let _e511 = (*soft);
let _e513 = (*soft);
param_58 = (0.05f + _e511);
param_59 = (0.05f - (0.5f * _e513));
param_60 = _e508;
let _e516 = fdS_f((&param_58), (&param_59), (&param_60));
phi_6003_ = (((_e458 * mix(0.95f, mix(0.62f, 0.5f, _e463), _e467)) * (1f + (((0.22f + (0.1f * _e492)) * (((_e479 * 0.6f) + (_e488 * 0.4f)) - 0.5f)) * _e498))) + ((mix(_e509, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.8f * _e516) + (0.4f * exp((_e508 * -6f))))) * mix(1f, 0.55f, _e463)));
phi_6002_ = 0i;
loop {
let _e528 = phi_6003_;
let _e530 = phi_6002_;
local = _e528;
if (_e530 < 3i) {
let _e532 = f32(_e530);
let _e537 = (*q_2)[0u];
let _e547 = (*q_2)[0u];
param_61 = vec2<f32>((_e547 * 9f), (_e532 * 5f));
let _e551 = noise_f((&param_61));
let _e554 = (*stone);
let _e562 = (*soft);
let _e564 = (*soft);
let _e567 = (*q_2)[1u];
param_62 = (_e562 + 0.002f);
param_63 = (-0.002f - _e564);
param_64 = (_e567 - (((0.085f - (0.03f * _e532)) + ((0.05f - (0.012f * _e532)) * sin((((_e537 * (2.3f + (1.1f * _e532))) + (_e532 * 2.1f)) + 0.5f)))) + (0.02f * _e551)));
let _e569 = fdS_f((&param_62), (&param_63), (&param_64));
local_1 = mix(_e528, mix((_e554 * (0.55f - (0.1f * _e532))), _e528, vec3((0.62f - (0.24f * _e532)))), vec3(_e569));
continue;
} else {
break;
}
continuing {
let _e577 = local_1;
phi_6003_ = _e577;
phi_6002_ = (_e530 + 1i);
}
}
let _e574 = local;
return _e574;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e433 = (*a_1);
let _e434 = cos(_e433);
let _e435 = (*a_1);
let _e436 = sin(_e435);
return mat2x2<f32>(vec2<f32>(_e434, -(_e436)), vec2<f32>(_e436, _e434));
}
fn fdBehind_f(p_4: ptr<function, vec2<f32>>, pale_3: ptr<function, vec3<f32>>, stone_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var o: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: f32;
var h_1: vec2<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var phi_6062_: f32;
var phi_6059_: vec3<f32>;
var phi_6064_: vec3<f32>;
var phi_6060_: i32;
var phi_6065_: f32;
var phi_6063_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
let _e465 = (*p_4)[0u];
let _e466 = (_e465 * 2.6f);
let _e470 = clamp(floor((_e466 + 2.85f)), 0f, 4f);
let _e476 = given.uOwn[3i];
let _e483 = ((0.31f + (0.1f * max(-(_e476), 0f))) - (0.15f * max(_e476, 0f)));
param_65 = (_e483 + 0.17f);
param_66 = (_e483 - 0.17f);
param_67 = abs(((_e466 + 2.35f) - _e470));
let _e486 = fdS_f((&param_65), (&param_66), (&param_67));
param_68 = 0f;
param_69 = 0.16f;
let _e488 = (*p_4)[1u];
param_70 = _e488;
let _e489 = fdS_f((&param_68), (&param_69), (&param_70));
let _e490 = (_e486 * _e489);
let _e491 = (*stone_1);
param_71 = 0f;
param_72 = 0.5f;
let _e492 = (*p_4)[1u];
param_73 = _e492;
let _e493 = fdS_f((&param_71), (&param_72), (&param_73));
let _e497 = (*pale_3);
let _e499 = (*p_4)[0u];
let _e501 = (*p_4)[0u];
let _e504 = (*p_4)[1u];
let _e505 = (*p_4)[1u];
let _e511 = ((_e491 * (0.62f + (0.55f * _e493))) + ((_e497 * 0.1f) * exp((((-(_e499) * _e501) * 3f) - ((_e504 * _e505) * 12f)))));
let _e514 = given.uOwn[7i];
let _e515 = max(_e514, 0f);
phi_6062_ = _e490;
phi_6059_ = _e511;
if (_e515 > 0f) {
let _e519 = given.uOwn[6i];
let _e521 = max(-(_e519), 0f);
param_74 = (_e521 * -2.95f);
let _e524 = rot_f((&param_74));
let _e525 = (*p_4);
o = (_e524 * _e525);
let _e528 = o[0u];
let _e530 = o[1u];
param_75 = vec2<f32>(_e528, (_e530 + 0.05f));
let _e533 = (*pale_3);
param_76 = _e533;
let _e534 = (*stone_1);
param_77 = _e534;
param_78 = 0.035f;
let _e535 = fdOut_f((&param_75), (&param_76), (&param_77), (&param_78));
phi_6062_ = (_e490 * (1f - _e515));
phi_6059_ = mix(_e511, _e535, vec3(_e515));
}
let _e541 = phi_6062_;
let _e543 = phi_6059_;
let _e545 = max(-(_e514), 0f);
phi_6065_ = _e541;
phi_6063_ = _e543;
if (_e545 > 0f) {
phi_6064_ = (_e543 * (1f - (0.45f * _e545)));
phi_6060_ = 0i;
loop {
let _e551 = phi_6064_;
let _e553 = phi_6060_;
local_3 = _e551;
if (_e553 < 2i) {
let _e555 = f32(_e553);
let _e556 = (*p_4);
let _e562 = given.uTime;
let _e567 = ((_e556 * (4.2f + (2.6f * _e555))) + vec2<f32>(((3.7f * _e555) + (_e562 * 0.012f)), (0.35f * _e555)));
let _e568 = floor(_e567);
param_79 = (_e568 + vec2((13f * _e555)));
let _e572 = hash22_f((&param_79));
h_1 = _e572;
let _e578 = length(((fract(_e567) - vec2<f32>(0.5f, 0.5f)) - ((_e572 - vec2<f32>(0.5f, 0.5f)) * 0.22f)));
let _e580 = h_1[0u];
let _e581 = (0.16f * _e580);
let _e584 = h_1[1u];
let _e587 = (*pale_3);
let _e592 = given.uKind[i32(floor((_e584 * 4.99f)))];
let _e597 = h_1[0u];
let _e599 = h_1[0u];
param_80 = (_e581 + 0.25f);
param_81 = (_e581 + 0.15f);
param_82 = _e578;
let _e605 = fdS_f((&param_80), (&param_81), (&param_82));
param_83 = -0.1f;
param_84 = 0.1f;
let _e611 = (*p_4)[1u];
param_85 = _e611;
let _e612 = fdS_f((&param_83), (&param_84), (&param_85));
param_86 = (_e568 + vec2<f32>(5f, 5f));
let _e615 = hash21_f((&param_86));
local_2 = (_e551 + ((((((((_e587 * 0.25f) + (mix(vec3<f32>(1f, 0.68f, 0.34f), _e592, vec3<f32>(0.55f, 0.55f, 0.55f)) * 0.55f)) * _e545) * (0.2f + ((0.75f * _e597) * _e599))) * _e605) * (0.75f + ((0.5f * _e578) / (0.2f + _e581)))) * _e612) * step(0.3f, _e615)));
continue;
} else {
break;
}
continuing {
let _e644 = local_2;
phi_6064_ = _e644;
phi_6060_ = (_e553 + 1i);
}
}
phi_6065_ = (_e541 * (1f - _e545));
let _e649 = local_3;
phi_6063_ = _e649;
}
let _e623 = phi_6065_;
let _e625 = phi_6063_;
param_87 = _e470;
let _e626 = (*pale_3);
param_88 = _e626;
let _e627 = fdGlass_f((&param_87), (&param_88));
let _e629 = given.uMic;
param_89 = 0.15f;
param_90 = 0.6f;
let _e633 = (*p_4)[1u];
param_91 = _e633;
let _e634 = fdS_f((&param_89), (&param_90), (&param_91));
return mix(_e625, (_e627 * (0.96f + (0.1f * _e629))), vec3((_e623 * (0.92f - (0.3f * _e634)))));
}
fn fdClose_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_92: f32;
var rd: vec3<f32>;
var param_93: vec2<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var dir: vec2<f32>;
var ray: vec3<f32>;
var id_1: vec2<f32>;
var stp: vec2<f32>;
var inv: vec2<f32>;
var tn: vec2<f32>;
var L: vec3<f32>;
var c_7: vec2<f32>;
var back: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec4<f32>;
var q_3: vec3<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: vec4<f32>;
var mir: vec3<f32>;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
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
var param_129: vec4<f32>;
var param_130: vec2<f32>;
var f_1: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var phi_6081_: vec3<f32>;
var phi_6075_: f32;
var phi_6066_: i32;
var phi_6067_: f32;
var phi_6069_: vec3<f32>;
var phi_6070_: vec2<f32>;
var phi_6090_: vec3<f32>;
var phi_6082_: f32;
var phi_6089_: vec3<f32>;
var phi_6088_: f32;
var phi_6091_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: f32;
let _e502 = given.uOwn[5i];
let _e504 = max(-(_e502), 0f);
let _e505 = max(_e502, 0f);
let _e512 = given.uOwn[6i];
param_92 = (((0.17f + (0.16f * _e504)) - (0.1f * _e505)) + (2.95f * max(-(_e512), 0f)));
let _e517 = rot_f((&param_92));
let _e518 = (*p_5);
(*p_5) = (_e517 * _e518);
let _e522 = given.uOwn[2i];
let _e526 = exp2((select(0.6f, 0.95f, (_e522 < 0f)) * _e522));
let _e528 = (1f / _e526);
let _e533 = max(_e512, 0f);
let _e536 = ((((3.3f - (1.1f * _e504)) + (3.4f * _e505)) + (24f * _e533)) / _e528);
let _e545 = given.uRes[1u];
let _e549 = given.uOwn[0i];
let _e552 = vec3(max(-(_e549), 0f));
let _e555 = vec3(max(_e549, 0f));
let _e556 = mix(mix(vec3<f32>(0.95f, 0.965f, 0.96f), vec3<f32>(0.17f, 0.26f, 0.42f), _e552), vec3<f32>(1f, 0.8f, 0.54f), _e555);
let _e558 = mix(mix(vec3<f32>(0.5f, 0.52f, 0.53f), vec3<f32>(0.09f, 0.1f, 0.135f), _e552), vec3<f32>(0.54f, 0.41f, 0.3f), _e555);
let _e562 = given.uCue;
let _e566 = given.uLevel;
let _e569 = (mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.72f, 0.96f), _e552), vec3<f32>(1f, 0.86f, 0.66f), _e555) * ((1f + (0.2f * _e562)) + (0.08f * _e566)));
let _e571 = (*p_5)[0u];
let _e573 = (*p_5)[1u];
let _e575 = vec3<f32>(_e571, (_e573 - (((0.27f - (0.04f * _e504)) + (0.2f * _e505)) + (1.7f * _e533))), 1.15f);
rd = _e575;
param_93 = _e575.xy;
param_94 = _e556;
param_95 = _e558;
let _e577 = fdBehind_f((&param_93), (&param_94), (&param_95));
let _e578 = (50f * _e526);
let _e580 = rd[1u];
let _e581 = min(_e580, -0.001f);
let _e582 = -(_e581);
let _e583 = (_e536 / _e582);
let _e584 = (_e583 * 1.15f);
param_96 = (_e578 + 1f);
param_97 = (_e578 - 1f);
param_98 = _e584;
let _e587 = fdS_f((&param_96), (&param_97), (&param_98));
if (_e587 <= 0f) {
return _e577;
}
param_99 = 0.32f;
let _e589 = rot_f((&param_99));
let _e591 = (_e589 * _e575.xz);
dir = _e591;
let _e593 = dir[0u];
let _e595 = dir[1u];
let _e596 = vec3<f32>(_e593, _e581, _e595);
let _e597 = normalize(_e596);
ray = _e597;
let _e600 = length(_e591);
let _e603 = max(((_e536 - 0.46f) / _e582), (_e583 - (7f / _e600)));
let _e604 = (_e591 * _e603);
let _e605 = floor(_e604);
id_1 = _e605;
let _e606 = dir[0u];
let _e609 = dir[1u];
let _e612 = vec2<f32>(select(1f, -1f, (_e606 < 0f)), select(1f, -1f, (_e609 < 0f)));
stp = _e612;
let _e615 = (vec2<f32>(1f, 1f) / max(abs(_e591), vec2<f32>(0.0001f, 0.0001f)));
inv = _e615;
tn = (vec2(_e603) + (((_e612 * ((_e605 - _e604) + vec2<f32>(0.5f, 0.5f))) + vec2<f32>(0.5f, 0.5f)) * _e615));
let _e623 = (_e583 * (1f / _e545));
let _e632 = given.uSpace;
let _e636 = min((((abs((_e584 - ((11f + (5f * _e533)) / _e528))) / _e584) * 0.1f) * (0.6f + (0.8f * _e632))), 0.14f);
L = vec3<f32>(-0.6287049f, 0.7087219f, -0.32006794f);
let _e637 = (_e589 * vec2<f32>(-0.6287049f, -0.32006794f));
L[0u] = _e637.x;
L[2u] = _e637.y;
phi_6081_ = vec3<f32>(0f, 0f, 0f);
phi_6075_ = 1f;
phi_6066_ = 0i;
loop {
let _e643 = phi_6081_;
let _e645 = phi_6075_;
let _e647 = phi_6066_;
phi_6089_ = _e643;
phi_6088_ = _e645;
if (_e647 < 9i) {
let _e649 = id_1;
let _e650 = (_e649 + vec2<f32>(0.5f, 0.5f));
c_7 = _e650;
back = (_e650 * _e589);
let _e653 = tn[0u];
let _e655 = tn[1u];
let _e657 = (min(_e653, _e655) >= _e583);
let _e659 = back[1u];
let _e668 = back[0u];
let _e672 = vec2<f32>(((((_e659 * _e528) - 4f) - (6f * _e533)) / (46f - (33f * _e533))), (0.5f + ((_e668 * _e528) * 0.029411765f)));
param_100 = _e672;
param_101 = _e649;
let _e673 = fdTurn_f((&param_100), (&param_101), (&param_102));
let _e674 = param_102;
let _e675 = cos(_e673);
let _e676 = sin(_e673);
let _e677 = vec3<f32>(0f, _e675, _e676);
let _e680 = dot(_e597, _e677);
let _e682 = select(1f, -1f, (_e680 > 0f));
let _e683 = abs(_e680);
let _e686 = (_e677 * _e682);
let _e688 = (_e686 - (_e597 * max((0.1f - _e683), 0f)));
let _e690 = c_7[0u];
let _e691 = -(_e536);
let _e693 = c_7[1u];
let _e698 = (dot(vec3<f32>(_e690, _e691, _e693), _e688) / min(dot(_e596, _e688), -0.001f));
let _e700 = c_7[0u];
let _e701 = c_7[1u];
let _e703 = ((_e596 * _e698) - vec3<f32>(_e700, _e691, _e701));
q_3 = _e703;
let _e705 = q_3[0u];
param_103 = vec2<f32>(_e705, dot(_e703, vec3<f32>(0f, -(_e676), _e675)));
let _e708 = fdForm_f((&param_103));
let _e714 = (max(_e623, 0.004f) / max(abs(dot(_e597, _e688)), 0.12f));
param_104 = min((_e714 + _e636), 0.07f);
param_105 = (-(_e714) - _e636);
param_106 = (_e708 - 0.44f);
let _e719 = fdS_f((&param_104), (&param_105), (&param_106));
param_107 = -(_e623);
param_108 = _e623;
let _e722 = q_3[1u];
param_109 = _e722;
let _e723 = fdS_f((&param_107), (&param_108), (&param_109));
if _e657 {
param_110 = (_e623 + 0.02f);
param_111 = (-0.02f - _e623);
param_112 = (length(((_e596.xz * _e583) - _e650)) - 0.465f);
let _e731 = fdS_f((&param_110), (&param_111), (&param_112));
phi_6067_ = max(_e723, _e731);
} else {
phi_6067_ = _e723;
}
let _e734 = phi_6067_;
let _e735 = (_e719 * _e734);
phi_6090_ = _e643;
phi_6082_ = _e645;
if ((_e735 > 0f) && (_e698 > 0f)) {
let _e739 = L;
let _e742 = (0.5f + (0.5f * dot(_e686, _e739)));
if (_e682 > 0f) {
let _e746 = given.uOwn[1i];
phi_6069_ = mix(mix(vec3<f32>(0.125f, 0.13f, 0.14f), vec3<f32>(0.87f, 0.85f, 0.79f), vec3(max(-(_e746), 0f))), vec3<f32>(0.58f, 0.15f, 0.1f), vec3(max(_e746, 0f)));
} else {
param_113 = _e674;
let _e754 = fdPaint_f((&param_113));
phi_6069_ = _e754;
}
let _e756 = phi_6069_;
let _e762 = reflect(_e597, _e686);
mir = _e762;
let _e764 = (_e762.xz * _e589);
mir[0u] = _e764.x;
mir[2u] = _e764.y;
let _e776 = mir[2u];
if (_e776 > 0.15f) {
let _e778 = mir;
let _e780 = mir[2u];
phi_6070_ = ((_e778.xy / vec2(_e780)) * 1.15f);
} else {
phi_6070_ = vec2<f32>(0f, 2f);
}
let _e785 = phi_6070_;
param_114 = _e785;
param_115 = _e556;
param_116 = _e558;
let _e786 = fdBehind_f((&param_114), (&param_115), (&param_116));
param_117 = 0.1f;
param_118 = 0.4f;
let _e790 = mir[2u];
param_119 = _e790;
let _e791 = fdS_f((&param_117), (&param_118), (&param_119));
let _e797 = L;
let _e803 = given.uTone;
param_120 = 0.1f;
param_121 = -0.4f;
let _e808 = q_3[1u];
param_122 = _e808;
let _e809 = fdS_f((&param_120), (&param_121), (&param_122));
param_123 = ((0.03f + _e714) + _e636);
param_124 = 0f;
param_125 = abs((_e708 + -0.42f));
let _e818 = fdS_f((&param_123), (&param_124), (&param_125));
param_126 = 0.1f;
param_127 = 0.3f;
param_128 = _e683;
let _e821 = fdS_f((&param_126), (&param_127), (&param_128));
param_129 = _e674;
let _e824 = fdPaint_f((&param_129));
let _e827 = given.uHits;
param_130 = _e672;
let _e829 = fdRing_f((&param_130));
phi_6090_ = (_e643 + ((((((((_e756 * (0.28f + ((0.86f * _e742) * _e742))) * _e569) + (((_e786 - (_e558 * 0.45f)) * (0.13f + (0.5f * pow((1f - clamp(-(dot(_e597, _e686)), 0f, 1f)), 4f)))) * (0.5f + (0.5f * _e791)))) + ((_e569 * 0.25f) * pow(clamp(dot(_e686, normalize((_e797 - _e597))), 0f, 1f), mix(12f, 40f, _e803)))) * (1f - (0.45f * _e809))) + ((((_e569 * 0.13f) * _e818) * _e742) * _e821)) + (((_e824 * 0.22f) * _e827) * _e829)) * (_e645 * _e735)));
phi_6082_ = (_e645 * (1f - _e735));
}
let _e838 = phi_6090_;
let _e840 = phi_6082_;
local_4 = _e838;
local_5 = _e840;
if (_e657 || (_e840 < 0.02f)) {
phi_6089_ = _e838;
phi_6088_ = _e840;
break;
}
let _e843 = tn[0u];
let _e844 = tn[1u];
if (_e843 < _e844) {
let _e847 = stp[0u];
let _e849 = id_1[0u];
id_1[0u] = (_e849 + _e847);
let _e852 = inv[0u];
let _e853 = tn[0u];
tn[0u] = (_e853 + _e852);
} else {
let _e856 = stp[1u];
let _e858 = id_1[1u];
id_1[1u] = (_e858 + _e856);
let _e861 = inv[1u];
let _e862 = tn[1u];
tn[1u] = (_e862 + _e861);
}
continue;
} else {
break;
}
continuing {
let _e965 = local_4;
phi_6081_ = _e965;
let _e968 = local_5;
phi_6075_ = _e968;
phi_6066_ = (_e647 + 1i);
}
}
let _e866 = phi_6089_;
let _e868 = phi_6088_;
phi_6091_ = _e866;
if (_e868 > 0.02f) {
let _e872 = (fract((_e591 * _e583)) - vec2<f32>(0.5f, 0.5f));
f_1 = _e872;
let _e873 = length(_e872);
let _e876 = ray[1u];
let _e881 = (((_e623 / max(-(_e876), 0.1f)) + 0.008f) + _e636);
let _e884 = given.uOwn[1i];
let _e891 = mix(mix(vec3<f32>(0.075f, 0.078f, 0.085f), vec3<f32>(0.62f, 0.6f, 0.55f), vec3(max(-(_e884), 0f))), vec3<f32>(0.34f, 0.075f, 0.055f), vec3(max(_e884, 0f)));
let _e898 = ray[1u];
param_131 = (0.03f + _e881);
param_132 = 0f;
param_133 = abs((_e873 - 0.477f));
let _e909 = fdS_f((&param_131), (&param_132), (&param_133));
let _e911 = dot(_e872, (_e591 / vec2(_e600)));
let _e919 = (((((_e891 * 1.25f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e569) + ((_e556 * 0.1f) * pow((1f - clamp(-(_e898), 0f, 1f)), 3f))) + (((_e569 * 0.14f) * _e909) * clamp((0.4f + (_e911 * (1f - clamp((_e636 * 10f), 0f, 1f)))), 0f, 1f)));
param_134 = -0.1f;
param_135 = 0.45f;
param_136 = _e911;
let _e920 = fdS_f((&param_134), (&param_135), (&param_136));
let _e931 = -(_e881);
param_137 = min(_e881, 0.035f);
param_138 = _e931;
param_139 = (_e873 - 0.465f);
let _e932 = fdS_f((&param_137), (&param_138), (&param_139));
let _e936 = (_e866 + (mix(_e919, (mix((_e891 * (0.3f + (0.8f * _e920))), _e919, vec3((0.35f * clamp((_e636 * 8f), 0f, 1f)))) * _e569), vec3(_e932)) * _e868));
let _e938 = f_1[1u];
let _e942 = f_1[0u];
param_140 = _e881;
param_141 = _e931;
param_142 = max((abs(_e938) - 0.03f), (0.36f - abs(_e942)));
let _e950 = fdS_f((&param_140), (&param_141), (&param_142));
phi_6091_ = (_e936 + (((((vec3<f32>(0.45f, 0.45f, 0.45f) * _e569) - _e936) * _e868) * 0.5f) * _e950));
}
let _e954 = phi_6091_;
param_143 = (_e526 * 17.5f);
param_144 = _e578;
param_145 = _e584;
let _e957 = fdS_f((&param_143), (&param_144), (&param_145));
return mix(_e577, mix(_e954, mix(_e558, _e556, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.45f * _e957))), vec3(_e587));
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e435 = (*b_1);
let _e436 = (*a_2);
let _e439 = (*k_2);
let _e442 = clamp((0.5f + ((0.5f * (_e435 - _e436)) / _e439)), 0f, 1f);
let _e443 = (*b_1);
let _e444 = (*a_2);
let _e446 = (*k_2);
return (mix(_e443, _e444, _e442) - ((_e446 * _e442) * (1f - _e442)));
}
fn fdSeg_f(q_4: ptr<function, vec2<f32>>, a_3: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
let _e436 = (*q_4);
let _e437 = (*a_3);
let _e438 = (_e436 - _e437);
let _e439 = (*b_2);
let _e440 = (*a_3);
let _e441 = (_e439 - _e440);
let _e449 = (*r_1);
return (length((_e438 - (_e441 * clamp((dot(_e438, _e441) / dot(_e441, _e441)), 0f, 1f)))) - _e449);
}
fn fdFigure_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: f32;
var c_8: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: f32;
var phi_1538_: bool;
let _e489 = (*q_5)[0u];
let _e491 = (abs(_e489) > 1.5f);
phi_1538_ = _e491;
if !(_e491) {
let _e494 = (*q_5)[1u];
phi_1538_ = (_e494 > 2.4f);
}
let _e497 = phi_1538_;
if _e497 {
return 1f;
}
let _e498 = (*q_5);
param_146 = _e498;
param_147 = vec2<f32>(-0.1f, 0.04f);
param_148 = vec2<f32>(-0.07f, 0.6f);
param_149 = 0.06f;
let _e499 = fdSeg_f((&param_146), (&param_147), (&param_148), (&param_149));
let _e500 = (*q_5);
param_150 = _e500;
param_151 = vec2<f32>(0.13f, 0.04f);
param_152 = vec2<f32>(0.07f, 0.6f);
param_153 = 0.06f;
let _e501 = fdSeg_f((&param_150), (&param_151), (&param_152), (&param_153));
param_154 = 0.36f;
param_155 = 1.05f;
let _e504 = (*q_5)[1u];
param_156 = _e504;
let _e505 = fdS_f((&param_154), (&param_155), (&param_156));
param_157 = 1f;
param_158 = 1.35f;
let _e507 = (*q_5)[1u];
param_159 = _e507;
let _e508 = fdS_f((&param_157), (&param_158), (&param_159));
let _e511 = (*q_5)[0u];
let _e515 = (*q_5)[1u];
let _e522 = (*q_5);
param_160 = _e522;
param_161 = vec2<f32>(-0.1f, 1.4f);
param_162 = vec2<f32>(0.1f, 1.4f);
param_163 = 0.075f;
let _e523 = fdSeg_f((&param_160), (&param_161), (&param_162), (&param_163));
param_164 = min(min(_e499, _e501), (max(((abs(_e511) - (mix(0.25f, 0.185f, _e505) + (0.03f * _e508))) + 0.05f), (abs((_e515 - 0.88f)) - 0.49f)) - 0.05f));
param_165 = _e523;
param_166 = 0.06f;
let _e524 = smin_f((&param_164), (&param_165), (&param_166));
let _e525 = (*q_5);
param_167 = _e525;
param_168 = vec2<f32>(-0.18f, 1.34f);
param_169 = vec2<f32>(-0.215f, 0.82f);
param_170 = 0.06f;
let _e526 = fdSeg_f((&param_167), (&param_168), (&param_169), (&param_170));
param_171 = _e524;
param_172 = _e526;
param_173 = 0.06f;
let _e527 = smin_f((&param_171), (&param_172), (&param_173));
let _e528 = (*q_5);
param_174 = _e528;
param_175 = vec2<f32>(0.18f, 1.34f);
param_176 = vec2<f32>(0.24f, 0.95f);
param_177 = 0.06f;
let _e529 = fdSeg_f((&param_174), (&param_175), (&param_176), (&param_177));
param_178 = _e527;
param_179 = _e529;
param_180 = 0.06f;
let _e530 = smin_f((&param_178), (&param_179), (&param_180));
let _e531 = (*q_5);
param_181 = _e531;
param_182 = vec2<f32>(0f, 1.4f);
param_183 = vec2<f32>(0.01f, 1.55f);
param_184 = 0.05f;
let _e532 = fdSeg_f((&param_181), (&param_182), (&param_183), (&param_184));
param_185 = _e530;
param_186 = _e532;
param_187 = 0.05f;
let _e533 = smin_f((&param_185), (&param_186), (&param_187));
let _e534 = (*q_5);
let _e540 = (*q_5);
param_188 = _e540;
param_189 = vec2<f32>(-0.115f, 1.655f);
param_190 = vec2<f32>(0.15f, 1.67f);
param_191 = 0.014f;
let _e541 = fdSeg_f((&param_188), (&param_189), (&param_190), (&param_191));
let _e543 = (*q_5);
param_192 = _e543;
param_193 = vec2<f32>(-0.03f, 1.7f);
param_194 = vec2<f32>(0.06f, 1.705f);
param_195 = 0.058f;
let _e544 = fdSeg_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e546 = (*q_5);
c_8 = (abs((_e546 - vec2<f32>(0.62f, 0.27f))) - vec2<f32>(0.24f, 0.19f));
let _e551 = c_8[0u];
let _e553 = c_8[1u];
let _e557 = (*q_5);
param_196 = _e557;
param_197 = vec2<f32>(0.56f, 0.5f);
param_198 = vec2<f32>(0.68f, 0.5f);
param_199 = 0.05f;
let _e558 = fdSeg_f((&param_196), (&param_197), (&param_198), (&param_199));
return min(min(min(min(min(_e533, (length(((_e534 - vec2<f32>(0.015f, 1.605f)) * vec2<f32>(1.12f, 0.92f))) - 0.098f)), _e541), _e544), (max(_e551, _e553) - 0.03f)), (abs(_e558) - 0.014f));
}
fn fdWindow_f(w: ptr<function, vec2<f32>>, k_3: ptr<function, f32>, in: ptr<function, vec2<f32>>) -> f32 {
var q_6: vec2<f32>;
var phi_6012_: f32;
let _e438 = given.uOwn[3i];
let _e440 = max(-(_e438), 0f);
let _e441 = max(_e438, 0f);
let _e445 = ((1.6f + (0.75f * _e440)) - (0.85f * _e441));
let _e447 = (*w)[0u];
(*k_3) = clamp(floor(((_e447 + 12.35f) * 0.18181819f)), 0f, 4f);
let _e452 = (*w)[0u];
let _e454 = (*k_3);
let _e458 = (*w)[1u];
let _e460 = (1.5f * _e441);
let _e462 = (2f * _e440);
let _e464 = vec2<f32>(((_e452 + 9.6f) - (5.5f * _e454)), (((_e458 - 11.4f) - _e460) + _e462));
q_6 = _e464;
(*in) = _e464;
let _e467 = q_6[0u];
let _e470 = q_6[1u];
let _e473 = q_6[1u];
if (_e473 < 0f) {
let _e475 = q_6[0u];
let _e480 = q_6[1u];
phi_6012_ = max((abs(_e475) - _e445), (((-9.6f - _e460) + _e462) - _e480));
} else {
phi_6012_ = (mix(length(_e464), max(abs(_e467), _e470), _e440) - _e445);
}
let _e485 = phi_6012_;
return _e485;
}
fn fdBoard_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e434 = (*rd_1);
let _e435 = fdN;
let _e436 = dot(_e434, _e435);
let _e440 = fdO;
let _e441 = (*ro);
let _e443 = fdN;
let _e445 = (dot((_e440 - _e441), _e443) / select(_e436, 0.0001f, (abs(_e436) < 0.0001f)));
let _e446 = (*ro);
let _e447 = (*rd_1);
let _e450 = fdO;
let _e451 = ((_e446 + (_e447 * _e445)) - _e450);
let _e452 = fdU;
let _e454 = fdV;
return vec3<f32>(dot(_e451, _e452), dot(_e451, _e454), _e445);
}
fn fdHall_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var vp: vec2<f32>;
var ro_1: vec3<f32>;
var rd_2: vec3<f32>;
var pale_4: vec3<f32>;
var b_3: vec3<f32>;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var q_7: vec3<f32>;
var w_1: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec2<f32>;
var c_9: vec2<f32>;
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
var param_234: f32;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var ti: vec2<f32>;
var tq: vec2<f32>;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec3<f32>;
var rr: vec3<f32>;
var w2_: vec2<f32>;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: vec3<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var rb: vec3<f32>;
var param_267: vec3<f32>;
var param_268: vec3<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec2<f32>;
var rip: vec2<f32>;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var wr: vec3<f32>;
var at: vec2<f32>;
var param_275: vec2<f32>;
var param_276: f32;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var c2_: vec2<f32>;
var param_281: f32;
var param_282: vec3<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var wb: vec3<f32>;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var wi: vec2<f32>;
var param_294: vec2<f32>;
var pm: vec4<f32>;
var param_295: vec2<f32>;
var param_296: vec4<f32>;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: vec2<f32>;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: vec2<f32>;
var param_326: vec3<f32>;
var param_327: vec3<f32>;
var param_328: f32;
var g: vec3<f32>;
var param_329: vec2<f32>;
var param_330: vec2<f32>;
var param_331: vec2<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var sb: vec3<f32>;
var param_336: vec3<f32>;
var param_337: vec3<f32>;
var param_338: f32;
var param_339: f32;
var param_340: f32;
var param_341: f32;
var param_342: vec3<f32>;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: vec2<f32>;
var a_4: vec3<f32>;
var param_350: vec2<f32>;
var param_351: f32;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: vec3<f32>;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var fq: vec2<f32>;
var param_358: vec2<f32>;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var at_1: vec3<f32>;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: f32;
var param_376: f32;
var id_2: vec2<f32>;
var f_2: vec2<f32>;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var param_383: vec2<f32>;
var param_384: vec2<f32>;
var param_385: vec4<f32>;
var q_8: vec2<f32>;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: vec2<f32>;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: vec4<f32>;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: vec4<f32>;
var param_404: vec2<f32>;
var param_405: f32;
var param_406: f32;
var param_407: f32;
var param_408: f32;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var phi_6013_: vec3<f32>;
var phi_6014_: f32;
var phi_6015_: f32;
var phi_6016_: f32;
var phi_6017_: f32;
var phi_6018_: f32;
var phi_6019_: f32;
var phi_6025_: vec3<f32>;
var phi_6022_: vec3<f32>;
var phi_6026_: vec3<f32>;
var phi_6027_: vec3<f32>;
var phi_6035_: vec3<f32>;
var phi_6034_: vec3<f32>;
var phi_6033_: vec3<f32>;
var phi_6028_: f32;
var phi_6029_: f32;
var phi_6038_: vec3<f32>;
var phi_6043_: vec3<f32>;
var phi_6041_: vec3<f32>;
var phi_6039_: i32;
var phi_6040_: vec3<f32>;
var phi_6049_: vec3<f32>;
var phi_6045_: i32;
var phi_6053_: vec3<f32>;
var phi_3811_: bool;
var phi_3822_: bool;
var phi_6058_: vec3<f32>;
var phi_6048_: vec3<f32>;
var phi_6046_: vec3<f32>;
var phi_6050_: vec3<f32>;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e677 = given.uOwn[5i];
let _e679 = max(-(_e677), 0f);
let _e680 = max(_e677, 0f);
let _e682 = (1f + (0.2f * _e679));
let _e691 = vec2<f32>(((-0.2f + (0.1f * _e680)) - (0.14f * _e679)), ((-0.2f - (0.07f * _e679)) + (0.04f * _e680)));
vp = _e691;
let _e693 = given.uTime;
let _e702 = vec3<f32>((0.04f * sin((_e693 * 0.05f))), (1.25f + (0.6f * _e680)), ((-7f * _e680) + (1.6f * _e679)));
ro_1 = _e702;
let _e703 = (*p_6);
let _e704 = (_e703 - _e691);
let _e707 = vec3<f32>(_e704.x, _e704.y, _e682);
rd_2 = _e707;
let _e710 = given.uRes[1u];
let _e711 = (1f / _e710);
let _e714 = given.uOwn[6i];
let _e715 = max(_e714, 0f);
let _e716 = vec3(_e715);
let _e719 = max(-(_e714), 0f);
let _e720 = vec3(_e719);
fdO = mix(mix(vec3<f32>(-3.3f, 3.2f, 15f), vec3<f32>(-6.7f, 3f, 15f), _e716), vec3<f32>(0.6f, 0.9f, 13f), _e720);
if (_e714 == 0f) {
phi_6013_ = vec3<f32>(0.866f, 0f, -0.5f);
} else {
phi_6013_ = normalize(mix(mix(vec3<f32>(0.866f, 0f, -0.5f), vec3<f32>(1f, 0f, 0f), _e716), vec3<f32>(0.94f, 0f, -0.34f), _e720));
}
let _e727 = phi_6013_;
fdU = _e727;
fdV = vec3<f32>(-0.04975187f, 0.99503744f, -0.08617024f);
let _e728 = fdV;
let _e729 = fdU;
fdN = normalize(cross(_e728, _e729));
let _e734 = given.uOwn[0i];
let _e735 = max(_e734, 0f);
fdLean = (0.5f - (0.12f * _e735));
let _e739 = max(-(_e734), 0f);
let _e740 = vec3(_e739);
let _e742 = vec3(_e735);
let _e743 = mix(mix(vec3<f32>(0.95f, 0.965f, 0.96f), vec3<f32>(0.16f, 0.25f, 0.4f), _e740), vec3<f32>(1f, 0.8f, 0.54f), _e742);
pale_4 = _e743;
let _e745 = mix(mix(vec3<f32>(0.565f, 0.585f, 0.59f), vec3<f32>(0.13f, 0.145f, 0.18f), _e740), vec3<f32>(0.58f, 0.45f, 0.34f), _e742);
let _e751 = given.uTone;
let _e756 = given.uLevel;
let _e760 = given.uCue;
let _e763 = (((mix(1f, 0.35f, _e739) * (1f + (0.25f * _e735))) * (0.85f + (0.3f * _e751))) * ((1f + (0.1f * _e756)) + (0.1f * _e760)));
param_200 = _e702;
param_201 = _e707;
let _e764 = fdBoard_f((&param_200), (&param_201));
b_3 = _e764;
let _e768 = ((24f - (19.6f * _e719)) - (2.8f * _e715));
let _e772 = ((1f + (1.4f * _e719)) + (0.35f * _e715));
let _e773 = (4.2f * _e772);
let _e776 = given.uOwn[2i];
let _e780 = exp2((select(0.6f, 0.95f, (_e776 < 0f)) * _e776));
let _e782 = (0.19090909f / _e780);
let _e783 = ((22f * _e780) * _e772);
let _e787 = ((13.4f - (9f * _e719)) + (7.8f * _e715));
param_202 = _e702;
param_203 = (_e707 + vec3<f32>(_e711, 0f, 0f));
let _e790 = fdBoard_f((&param_202), (&param_203));
param_204 = _e702;
param_205 = (_e707 + vec3<f32>(0f, _e711, 0f));
let _e793 = fdBoard_f((&param_204), (&param_205));
let _e795 = _e764.xy;
let _e801 = (length((_e790.xy - _e795)) + length((_e793.xy - _e795)));
let _e802 = (0.5f * _e801);
let _e804 = b_3[0u];
let _e806 = b_3[0u];
let _e810 = b_3[1u];
let _e812 = b_3[1u];
let _e815 = max(max(-(_e804), (_e806 - _e768)), max(-(_e810), (_e812 - _e773)));
let _e816 = (_e815 - 0.22f);
let _e818 = b_3[2u];
if (_e818 > 0f) {
param_206 = _e802;
param_207 = (_e801 * -0.5f);
param_208 = _e816;
let _e821 = fdS_f((&param_206), (&param_207), (&param_208));
phi_6014_ = _e821;
} else {
phi_6014_ = 0f;
}
let _e823 = phi_6014_;
phi_6048_ = vec3<f32>(0f, 0f, 0f);
if (_e823 < 1f) {
let _e826 = ro_1[2u];
let _e829 = rd_2[2u];
let _e830 = ((24f - _e826) / _e829);
let _e832 = rd_2[1u];
if (_e832 < -0.0001f) {
let _e835 = ro_1[1u];
let _e837 = rd_2[1u];
phi_6015_ = (-(_e835) / _e837);
} else {
phi_6015_ = 100000f;
}
let _e840 = phi_6015_;
let _e841 = rd_2[1u];
if (_e841 > 0.0001f) {
let _e844 = ro_1[1u];
let _e846 = rd_2[1u];
phi_6016_ = ((17f - _e844) / _e846);
} else {
phi_6016_ = 100000f;
}
let _e849 = phi_6016_;
let _e851 = rd_2[0u];
if (_e851 < -0.0001f) {
let _e854 = ro_1[0u];
let _e856 = rd_2[0u];
phi_6018_ = ((-14.5f - _e854) / _e856);
} else {
let _e858 = rd_2[0u];
if (_e858 > 0.0001f) {
let _e861 = ro_1[0u];
let _e863 = rd_2[0u];
phi_6017_ = ((19f - _e861) / _e863);
} else {
phi_6017_ = 100000f;
}
let _e866 = phi_6017_;
phi_6018_ = _e866;
}
let _e868 = phi_6018_;
let _e871 = min(min(_e830, _e840), min(_e849, _e868));
let _e873 = (_e702 + (_e707 * _e871));
q_7 = _e873;
let _e875 = ((_e871 * _e711) / _e682);
if (_e871 == _e830) {
param_209 = _e873.xy;
let _e878 = fdWindow_f((&param_209), (&param_210), (&param_211));
let _e879 = param_210;
let _e880 = param_211;
w_1 = _e880;
param_212 = _e875;
param_213 = -(_e875);
param_214 = _e878;
let _e882 = fdS_f((&param_212), (&param_213), (&param_214));
param_215 = _e879;
param_216 = _e743;
let _e883 = fdGlass_f((&param_215), (&param_216));
param_217 = 2f;
param_218 = 13f;
let _e885 = q_7[1u];
param_219 = _e885;
let _e886 = fdS_f((&param_217), (&param_218), (&param_219));
let _e891 = q_7[0u];
let _e895 = q_7[1u];
param_220 = vec2<f32>(((_e891 * 0.8f) + (_e879 * 7f)), (_e895 * 0.35f));
let _e898 = noise_f((&param_220));
let _e903 = w_1[0u];
let _e911 = w_1[1u];
c_9 = vec2<f32>((abs((fract(((_e903 * 1.25f) + 0.5f)) - 0.5f)) * 0.8f), (abs((fract((_e911 * 0.625f)) - 0.5f)) * 1.6f));
param_221 = (0.05f + _e875);
param_222 = (0.05f - _e875);
let _e921 = c_9[0u];
param_223 = _e921;
let _e922 = fdS_f((&param_221), (&param_222), (&param_223));
let _e927 = c_9[1u];
param_224 = (0.06f + _e875);
param_225 = (0.06f - _e875);
param_226 = (0.8f - _e927);
let _e929 = fdS_f((&param_224), (&param_225), (&param_226));
param_227 = 0f;
param_228 = 14f;
let _e932 = q_7[1u];
param_229 = _e932;
let _e933 = fdS_f((&param_227), (&param_228), (&param_229));
param_230 = (0.5f + _e875);
param_231 = (0.5f - _e875);
param_232 = (abs((_e878 - 0.2f)) + 0.28f);
let _e942 = fdS_f((&param_230), (&param_231), (&param_232));
let _e947 = max(_e878, 0f);
param_233 = (1.25f + _e875);
param_234 = (1.25f - _e875);
let _e955 = q_7[1u];
param_235 = _e955;
let _e956 = fdS_f((&param_233), (&param_234), (&param_235));
phi_6033_ = mix(((((_e745 * (0.62f + (0.1f * _e933))) * (1f - (0.16f * _e942))) + ((_e743 * 0.09f) * exp((_e947 * -0.9f)))) * (1f - (0.25f * _e956))), (((_e883 * (0.92f + (0.08f * _e886))) * (1f - (0.1f * _e898))) * (1f - max((_e922 * 0.65f), (_e929 * 0.65f)))), vec3(_e882));
} else {
if (_e871 == _e840) {
let _e966 = q_7[2u];
let _e967 = (24f - _e966);
let _e969 = q_7[0u];
let _e972 = fdLean;
let _e977 = (mix(0.55f, 0.12f, _e751) + (_e967 * 0.012f));
param_236 = vec2<f32>((_e969 - (0.34f * _e967)), (_e972 * _e967));
let _e978 = fdWindow_f((&param_236), (&param_237), (&param_238));
let _e979 = param_237;
let _e980 = param_238;
w_1 = _e980;
param_239 = _e977;
param_240 = -(_e977);
param_241 = _e978;
let _e982 = fdS_f((&param_239), (&param_240), (&param_241));
let _e984 = w_1[0u];
param_242 = 0.3f;
param_243 = 0.05f;
param_244 = abs((abs((fract(((_e984 * 1.25f) + 0.5f)) - 0.5f)) * 0.8f));
let _e992 = fdS_f((&param_242), (&param_243), (&param_244));
let _e995 = w_1[1u];
param_245 = 0.35f;
param_246 = 0f;
param_247 = (0.8f - (abs((fract((_e995 * 0.625f)) - 0.5f)) * 1.6f));
let _e1002 = fdS_f((&param_245), (&param_246), (&param_247));
let _e1008 = _e873.xz;
let _e1010 = ((_e1008 * vec2<f32>(0.9090909f, 0.9090909f)) + vec2<f32>(0.5f, 0.5f));
let _e1011 = floor(_e1010);
ti = _e1011;
tq = abs((fract(_e1010) - vec2<f32>(0.5f, 0.5f)));
let _e1016 = (_e871 * _e682);
let _e1020 = ((_e875 * 0.9090909f) * max(1f, (_e1016 * 0.28f)));
let _e1024 = tq[0u];
let _e1026 = tq[1u];
param_248 = (0.485f - _e1020);
param_249 = (0.485f + _e1020);
param_250 = max(_e1024, _e1026);
let _e1028 = fdS_f((&param_248), (&param_249), (&param_250));
param_251 = _e1011;
let _e1033 = hash21_f((&param_251));
let _e1038 = ti[0u];
let _e1040 = ti[1u];
let _e1041 = (_e1038 + _e1040);
param_252 = (_e1008 * 3f);
let _e1050 = noise_f((&param_252));
let _e1053 = (((0.94f + (0.08f * (_e1033 - 0.5f))) + (0.1f * ((_e1041 - (floor((_e1041 / 2f)) * 2f)) - 0.5f))) + (0.06f * (_e1050 - 0.5f)));
let _e1056 = (1f - ((_e1028 * 0.28f) / (1f + (18f * _e1020))));
let _e1058 = q_7[2u];
let _e1059 = (10.4f - _e1058);
if (_e1059 > 0f) {
let _e1065 = q_7[0u];
let _e1069 = fdLean;
param_253 = vec2<f32>(((_e1065 - (0.34f * _e1059)) + 0.15f), (_e1069 * _e1059));
let _e1072 = fdFigure_f((&param_253));
param_254 = (0.04f + (0.05f * _e1059));
param_255 = (-0.02f - (0.02f * _e1059));
param_256 = _e1072;
let _e1073 = fdS_f((&param_254), (&param_255), (&param_256));
phi_6019_ = _e1073;
} else {
phi_6019_ = 0f;
}
let _e1075 = phi_6019_;
let _e1078 = ((_e982 * (1f - (0.22f * (_e992 + _e1002)))) * (1f - (0.95f * _e1075)));
param_257 = _e979;
param_258 = _e743;
let _e1079 = fdGlass_f((&param_257), (&param_258));
let _e1091 = rd_2[0u];
let _e1092 = rd_2[1u];
let _e1094 = rd_2[2u];
let _e1095 = vec3<f32>(_e1091, -(_e1092), _e1094);
rr = _e1095;
let _e1096 = rd_2[1u];
let _e1098 = length(_e707);
let _e1104 = (0.1f + (0.5f * pow((1f - clamp((-(_e1096) / _e1098), 0f, 1f)), 6f)));
let _e1105 = q_7[0u];
let _e1106 = rd_2[0u];
let _e1111 = rr[1u];
param_259 = vec2<f32>((_e1105 + ((_e1106 / _e682) * _e967)), ((_e1111 / _e682) * _e967));
let _e1115 = fdWindow_f((&param_259), (&param_260), (&param_261));
let _e1116 = param_260;
let _e1117 = param_261;
w2_ = _e1117;
param_262 = _e1116;
param_263 = _e743;
let _e1118 = fdGlass_f((&param_262), (&param_263));
param_264 = 0.7f;
param_265 = -0.7f;
param_266 = _e1115;
let _e1121 = fdS_f((&param_264), (&param_265), (&param_266));
let _e1129 = (((((_e745 * 0.62f) * _e1053) * _e1056) + (((((((_e1079 * _e745) * _e1053) * _e1056) * mix(vec3<f32>(1f, 0.94f, 0.84f), vec3<f32>(1f, 1f, 1f), vec3(max(_e739, _e735)))) * _e1078) * 0.71f) * _e763)) + (((((_e1118 * _e1104) * 0.4f) * _e1121) * (1f - (0.6f * _e1078))) * (0.8f + (0.4f * _e1053))));
param_267 = _e873;
param_268 = _e1095;
let _e1130 = fdBoard_f((&param_267), (&param_268));
rb = _e1130;
let _e1132 = rb[2u];
phi_6025_ = _e1129;
if (_e1132 > 0f) {
let _e1135 = rb[0u];
let _e1137 = rb[0u];
let _e1141 = rb[1u];
let _e1143 = rb[1u];
param_269 = 0.6f;
param_270 = -0.3f;
param_271 = max(max(-(_e1135), (_e1137 - _e768)), max(-(_e1141), (_e1143 - _e773)));
let _e1147 = fdS_f((&param_269), (&param_270), (&param_271));
let _e1148 = rb[0u];
let _e1150 = rb[1u];
param_272 = vec2<f32>((_e1148 / _e787), (1f - (_e1150 / _e773)));
let _e1154 = fdWeather_f((&param_272));
let _e1160 = given.uOwn[1i];
let _e1163 = vec3(max(-(_e1160), 0f));
let _e1166 = vec3(max(_e1160, 0f));
phi_6025_ = mix(_e1129, (mix(mix(mix(vec3<f32>(0.125f, 0.13f, 0.14f), vec3<f32>(0.87f, 0.85f, 0.79f), _e1163), vec3<f32>(0.58f, 0.15f, 0.1f), _e1166), mix(mix(vec3<f32>(1f, 0.86f, 0.4f), vec3<f32>(0.04f, 0.36f, 0.29f), _e1163), vec3<f32>(0.97f, 0.93f, 0.85f), _e1166), vec3(clamp((0.5f + (0.5f * _e1154)), 0f, 1f))) * (vec3<f32>(0.7f, 0.7f, 0.7f) + (_e745 * 0.3f))), vec3(((_e1147 * _e1104) * 0.6f)));
}
let _e1180 = phi_6025_;
let _e1183 = given.uOwn[7i];
let _e1185 = max(-(_e1183), 0f);
phi_6027_ = _e1180;
if (_e1185 > 0f) {
let _e1187 = q_7[0u];
let _e1189 = q_7[2u];
param_273 = vec2<f32>((_e1187 * 0.5f), ((_e1189 * 1.3f) - (_e693 * 0.21f)));
let _e1194 = noise_f((&param_273));
let _e1195 = q_7[0u];
let _e1198 = q_7[2u];
param_274 = vec2<f32>(((_e1195 * 0.6f) + 9f), ((_e1198 * 1.7f) + (_e693 * 0.17f)));
let _e1203 = noise_f((&param_274));
let _e1207 = given.uLow;
let _e1211 = given.uHits;
let _e1215 = q_7[2u];
rip = (((vec2<f32>(_e1194, _e1203) - vec2<f32>(0.5f, 0.5f)) * ((0.007f + (0.012f * _e1207)) + (0.016f * _e1211))) * mix(1f, 0.45f, clamp((_e1215 * 0.05f), 0f, 1f)));
let _e1221 = rr[0u];
let _e1223 = rip[0u];
let _e1225 = rr[1u];
let _e1227 = rip[1u];
let _e1230 = rr[2u];
let _e1231 = vec3<f32>((_e1221 + _e1223), (_e1225 + _e1227), _e1230);
wr = _e1231;
let _e1235 = wr[2u];
let _e1239 = (_e873.xy + ((_e1231.xy / vec2(_e1235)) * _e967));
at = _e1239;
param_275 = _e1239;
let _e1240 = fdWindow_f((&param_275), (&param_276), (&param_277));
let _e1241 = param_276;
let _e1242 = param_277;
w2_ = _e1242;
let _e1243 = (0.02f * _e967);
param_278 = 3f;
param_279 = 14f;
let _e1246 = at[1u];
param_280 = _e1246;
let _e1247 = fdS_f((&param_278), (&param_279), (&param_280));
let _e1252 = max(_e1240, 0f);
let _e1259 = w2_[0u];
let _e1267 = w2_[1u];
c2_ = vec2<f32>((abs((fract(((_e1259 * 1.25f) + 0.5f)) - 0.5f)) * 0.8f), (0.8f - (abs((fract((_e1267 * 0.625f)) - 0.5f)) * 1.6f)));
param_281 = _e1241;
param_282 = _e743;
let _e1275 = fdGlass_f((&param_281), (&param_282));
let _e1278 = c2_[0u];
let _e1280 = c2_[1u];
param_283 = 0.12f;
param_284 = 0.02f;
param_285 = min(_e1278, _e1280);
let _e1282 = fdS_f((&param_283), (&param_284), (&param_285));
param_286 = (0.06f + _e1243);
param_287 = (-0.06f - _e1243);
param_288 = _e1240;
let _e1287 = fdS_f((&param_286), (&param_287), (&param_288));
let _e1289 = mix(((_e745 * (0.6f - (0.2f * _e1247))) + ((_e743 * 0.09f) * exp((_e1252 * -0.9f)))), ((_e1275 * 0.95f) * (1f - (0.45f * _e1282))), vec3(_e1287));
param_289 = _e873;
param_290 = _e1231;
let _e1290 = fdBoard_f((&param_289), (&param_290));
wb = _e1290;
let _e1292 = wb[2u];
phi_6022_ = _e1289;
if (_e1292 > 0f) {
let _e1295 = wb[0u];
let _e1297 = wb[0u];
let _e1301 = wb[1u];
let _e1303 = wb[1u];
param_291 = 0.1f;
param_292 = -0.1f;
param_293 = (max(max(-(_e1295), (_e1297 - _e768)), max(-(_e1301), (_e1303 - _e773))) - 0.15f);
let _e1308 = fdS_f((&param_291), (&param_292), (&param_293));
let _e1311 = (_e1290.xy / vec2(_e782));
let _e1312 = floor(_e1311);
wi = _e1312;
let _e1316 = wi[0u];
let _e1321 = wi[1u];
param_294 = vec2<f32>((((_e1316 + 0.5f) * _e782) / _e787), (1f - ((_e1321 + 0.5f) / _e783)));
let _e1326 = fdWeather_f((&param_294));
let _e1330 = wi[0u];
let _e1334 = wi[1u];
param_295 = vec2<f32>((((_e1330 + 0.5f) * _e782) / _e787), (1f - ((_e1334 + 0.5f) / _e783)));
let _e1339 = piece_f((&param_295));
pm = _e1339;
let _e1341 = pm[3u];
let _e1347 = given.uOwn[1i];
let _e1350 = vec3(max(-(_e1347), 0f));
let _e1353 = vec3(max(_e1347, 0f));
param_296 = _e1339;
let _e1357 = fdPaint_f((&param_296));
param_297 = 0.5f;
param_298 = 0.36f;
param_299 = length(((_e1311 - _e1312) - vec2<f32>(0.5f, 0.5f)));
let _e1364 = fdS_f((&param_297), (&param_298), (&param_299));
phi_6022_ = mix(_e1289, (mix(mix(mix(vec3<f32>(0.075f, 0.078f, 0.085f), vec3<f32>(0.62f, 0.6f, 0.55f), _e1350), vec3<f32>(0.34f, 0.075f, 0.055f), _e1353), (mix(mix(mix(vec3<f32>(0.125f, 0.13f, 0.14f), vec3<f32>(0.87f, 0.85f, 0.79f), _e1350), vec3<f32>(0.58f, 0.15f, 0.1f), _e1353), _e1357, vec3(max(clamp((0.5f + (0.5f * _e1326)), 0f, 1f), clamp((_e1341 * 1.5f), 0f, 1f)))) * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e745 * 0.3f))), vec3(_e1364)) * mix(1.1f, 1.5f, _e739)), vec3(_e1308));
}
let _e1372 = phi_6022_;
let _e1373 = q_7[2u];
let _e1375 = wr[2u];
let _e1376 = ((10.4f - _e1373) / _e1375);
phi_6026_ = _e1372;
if (_e1376 > 0f) {
param_300 = ((_e873 + (_e1231 * _e1376)).xy + vec2<f32>(0.15f, 0f));
let _e1383 = fdFigure_f((&param_300));
param_301 = 0.04f;
param_302 = -0.04f;
param_303 = _e1383;
let _e1384 = fdS_f((&param_301), (&param_302), (&param_303));
phi_6026_ = mix(_e1372, (_e745 * 0.16f), vec3(_e1384));
}
let _e1388 = phi_6026_;
let _e1389 = rd_2[1u];
let _e1395 = (0.55f * pow((1f - clamp((-(_e1389) / _e1098), 0f, 1f)), 3f));
phi_6027_ = mix(_e1180, (((_e1180 * 0.4f) * (0.58000004f - _e1395)) + ((_e1388 * (0.42f + _e1395)) * 1.02f)), vec3(_e1185));
}
let _e1406 = phi_6027_;
let _e1409 = rd_2[0u];
let _e1415 = q_7[0u];
let _e1417 = q_7[0u];
param_304 = 0f;
param_305 = (((1.5f * _e871) * (1f + (abs(_e1409) * _e871))) * _e711);
param_306 = min((_e1415 + 14.5f), (19f - _e1417));
let _e1420 = fdS_f((&param_304), (&param_305), (&param_306));
let _e1427 = q_7[2u];
let _e1429 = q_7[0u];
let _e1433 = q_7[2u];
let _e1435 = q_7[0u];
param_307 = -5f;
param_308 = 3f;
let _e1441 = q_7[0u];
param_309 = _e1441;
let _e1442 = fdS_f((&param_307), (&param_308), (&param_309));
let _e1447 = length(((_e1008 - vec2<f32>(0f, 10.4f)) * vec2<f32>(0.8f, 1.6f)));
phi_6034_ = ((mix((_e745 * 0.36f), _e1406, vec3(_e1420)) + ((((((vec3<f32>(0.62f, 0.46f, 0.22f) * _e739) * _e1053) * _e1056) * 0.6f) * exp(((-0.048f * ((_e1427 - 12f) + (0.5f * _e1429))) * ((_e1433 - 12f) + (0.5f * _e1435))))) * _e1442)) * (1f - (0.45f * exp(((-(_e1447) * _e1447) * 5f)))));
} else {
if (_e871 == _e868) {
let _e1456 = rd_2[0u];
let _e1460 = q_7[2u];
let _e1465 = (abs((fract((_e1460 * 0.25f)) - 0.5f)) * 4f);
param_310 = 0f;
param_311 = 10f;
let _e1469 = q_7[1u];
param_312 = _e1469;
let _e1470 = fdS_f((&param_310), (&param_311), (&param_312));
param_313 = (0.35f - _e875);
param_314 = (0.35f + _e875);
param_315 = _e1465;
let _e1476 = fdS_f((&param_313), (&param_314), (&param_315));
param_316 = 0.35f;
param_317 = 2f;
param_318 = _e1465;
let _e1478 = fdS_f((&param_316), (&param_317), (&param_318));
param_319 = (1.25f + _e875);
param_320 = (1.25f - _e875);
let _e1486 = q_7[1u];
param_321 = _e1486;
let _e1487 = fdS_f((&param_319), (&param_320), (&param_321));
phi_6035_ = ((((_e745 * mix(0.95f, 0.5f, select(0f, 1f, (_e1456 < 0f)))) * (0.8f + (0.2f * _e1470))) * (1f - ((0.22f * _e1476) * (1f - (0.5f * _e1478))))) * (1f - (0.25f * _e1487)));
} else {
let _e1492 = q_7[2u];
param_322 = (0.3f + _e875);
param_323 = (0.3f - _e875);
param_324 = (abs((fract((_e1492 * 0.33333334f)) - 0.5f)) * 3f);
let _e1500 = fdS_f((&param_322), (&param_323), (&param_324));
phi_6035_ = (_e745 * (0.5f + (0.2f * _e1500)));
}
let _e1505 = phi_6035_;
phi_6034_ = _e1505;
}
let _e1507 = phi_6034_;
phi_6033_ = _e1507;
}
let _e1509 = phi_6033_;
let _e1512 = given.uOwn[7i];
let _e1513 = max(_e1512, 0f);
let _e1514 = (_e1513 > 0f);
phi_6043_ = _e1509;
if _e1514 {
let _e1516 = rd_2[2u];
param_325 = ((_e707.xy / vec2(_e1516)) + vec2<f32>(0f, 0.012f));
param_326 = _e743;
param_327 = _e745;
param_328 = 0.004f;
let _e1520 = fdOut_f((&param_325), (&param_326), (&param_327), (&param_328));
let _e1521 = rd_2[1u];
phi_6038_ = _e1520;
if (_e1521 < 0f) {
let _e1524 = (_e702 + (_e707 * _e840));
g = _e1524;
let _e1528 = _e1524.xz;
param_329 = (_e1528 * 2.3f);
let _e1530 = noise_f((&param_329));
param_330 = (_e1528 * vec2<f32>(0.5f, 1.1f));
let _e1533 = noise_f((&param_330));
let _e1535 = (_e1530 + _e1533);
let _e1538 = g[0u];
let _e1541 = g[2u];
param_331 = (_e1528 * 0.35f);
let _e1545 = noise_f((&param_331));
let _e1552 = g[2u];
let _e1553 = (10.4f - _e1552);
phi_6028_ = 1f;
if (_e1553 > 0f) {
let _e1559 = g[0u];
let _e1563 = fdLean;
param_332 = vec2<f32>(((_e1559 - (0.34f * _e1553)) + 0.15f), (_e1563 * _e1553));
let _e1566 = fdFigure_f((&param_332));
param_333 = (0.04f + (0.05f * _e1553));
param_334 = (-0.02f - (0.02f * _e1553));
param_335 = _e1566;
let _e1567 = fdS_f((&param_333), (&param_334), (&param_335));
phi_6028_ = (1f - (0.85f * _e1567));
}
let _e1571 = phi_6028_;
let _e1572 = fdLean;
param_336 = _e1524;
param_337 = vec3<f32>(-0.34f, _e1572, 1f);
let _e1574 = fdBoard_f((&param_336), (&param_337));
sb = _e1574;
let _e1576 = sb[2u];
phi_6029_ = _e1571;
if (_e1576 > 0f) {
let _e1579 = sb[0u];
let _e1581 = sb[0u];
let _e1585 = sb[1u];
let _e1587 = sb[1u];
param_338 = 0.5f;
param_339 = -0.4f;
param_340 = max(max(-(_e1579), (_e1581 - _e768)), max(-(_e1585), (_e1587 - _e773)));
let _e1591 = fdS_f((&param_338), (&param_339), (&param_340));
phi_6029_ = (_e1571 * (1f - (0.8f * _e1591)));
}
let _e1596 = phi_6029_;
let _e1613 = g[0u];
param_341 = (2f + (0.16f * _e1613));
param_342 = _e743;
let _e1616 = fdSky_f((&param_341), (&param_342));
let _e1621 = g[2u];
let _e1624 = g[2u];
param_343 = -7f;
param_344 = 1f;
let _e1629 = g[0u];
param_345 = _e1629;
let _e1630 = fdS_f((&param_343), (&param_344), (&param_345));
param_346 = 0f;
param_347 = -0.01f;
let _e1633 = rd_2[1u];
param_348 = _e1633;
let _e1634 = fdS_f((&param_346), (&param_347), (&param_348));
phi_6038_ = mix(_e1520, ((((mix((_e745 * 1.05f), (_e743 * 0.9f), vec3((0.35f - (0.2f * _e735)))) * ((0.82f + (_e1535 * 0.1f)) + (0.07f * (sin((((_e1538 * 1.1f) + (_e1541 * 2.1f)) + (5f * _e1545))) * exp((_e840 * -0.06f)))))) * (0.5f + ((0.62f * _e1596) * _e763))) + (_e1616 * (0.12f * _e1596))) + ((((vec3<f32>(0.62f, 0.46f, 0.22f) * _e739) * 0.4f) * exp(((-0.03f * (_e1621 - 11f)) * (_e1624 - 11f)))) * _e1630)), vec3((exp((_e840 * -0.012f)) * _e1634)));
}
let _e1639 = phi_6038_;
phi_6043_ = mix(_e1509, _e1639, vec3(_e1513));
}
let _e1643 = phi_6043_;
let _e1645 = gl_FragCoord_1[0u];
let _e1647 = gl_FragCoord_1[1u];
let _e1649 = gl_FragCoord_1;
let _e1654 = vec4<f32>(_e1645, (_e710 - _e1647), _e1649.z, _e1649.w).xy;
param_349 = ((_e1654 - (floor((_e1654 / vec2<f32>(977f, 977f))) * vec2<f32>(977f, 977f))) + vec2<f32>(3.7f, 3.7f));
let _e1660 = hash21_f((&param_349));
phi_6040_ = vec3<f32>(0f, 0f, 0f);
if (_e1513 < 1f) {
phi_6041_ = vec3<f32>(0f, 0f, 0f);
phi_6039_ = 0i;
loop {
let _e1665 = phi_6041_;
let _e1667 = phi_6039_;
local_7 = _e1665;
if (_e1667 < 8i) {
a_4 = (_e702 + ((_e707 * mix(0.25f, 1f, ((f32(_e1667) + ((_e1660 * 0.8f) + 0.1f)) * 0.125f))) * _e871));
let _e1677 = a_4[2u];
let _e1678 = (24f - _e1677);
let _e1680 = a_4[0u];
let _e1684 = a_4[1u];
let _e1685 = fdLean;
param_350 = vec2<f32>((_e1680 - (0.34f * _e1678)), (_e1684 + (_e1685 * _e1678)));
let _e1689 = fdWindow_f((&param_350), (&param_351), (&param_352));
let _e1690 = param_351;
param_353 = _e1690;
param_354 = _e743;
let _e1691 = fdGlass_f((&param_353), (&param_354));
param_355 = 1f;
param_356 = -1.1f;
param_357 = _e1689;
let _e1692 = fdS_f((&param_355), (&param_356), (&param_357));
local_6 = (_e1665 + (_e1691 * _e1692));
continue;
} else {
break;
}
continuing {
let _e2026 = local_6;
phi_6041_ = _e2026;
phi_6039_ = (_e1667 + 1i);
}
}
let _e2030 = local_7;
phi_6040_ = _e2030;
}
let _e1697 = phi_6040_;
let _e1698 = (1f - _e1513);
let _e1702 = given.uSpace;
let _e1706 = given.uMic;
let _e1728 = ro_1[2u];
let _e1730 = rd_2[2u];
let _e1734 = (_e702 + (_e707 * ((10.4f - _e1728) / _e1730))).xy;
fq = _e1734;
let _e1735 = ro_1[2u];
let _e1738 = (((10.4f - _e1735) * _e711) / _e682);
let _e1743 = fq[1u];
param_358 = ((_e1734 - vec2<f32>(((0.004f * sin((_e693 * 0.4f))) * _e1743), 0f)) + vec2<f32>(0.15f, 0f));
let _e1748 = fdFigure_f((&param_358));
param_359 = -0.06f;
param_360 = 0f;
param_361 = _e1748;
let _e1751 = fdS_f((&param_359), (&param_360), (&param_361));
let _e1754 = fq[0u];
param_362 = 0.1f;
param_363 = -0.35f;
param_364 = (_e1754 + 0.15f);
let _e1756 = fdS_f((&param_362), (&param_363), (&param_364));
param_365 = 0.2f;
param_366 = 1.2f;
let _e1758 = fq[1u];
param_367 = _e1758;
let _e1759 = fdS_f((&param_365), (&param_366), (&param_367));
param_368 = _e1738;
param_369 = -(_e1738);
param_370 = _e1748;
let _e1763 = fdS_f((&param_368), (&param_369), (&param_370));
phi_6049_ = mix(mix((_e1643 + ((((_e1697 * _e1698) * vec3<f32>(0.125f, 0.125f, 0.125f)) * (((0.16f + (0.15f * _e1702)) + (0.08f * _e1706)) + (0.05f * _e760))) * _e763)), (_e743 * mix(0.62f, 0.5f, _e739)), vec3((((1f - exp((-(_e871) * (0.006f + (0.014f * _e1702))))) * 0.5f) * (1f - (0.6f * _e1513))))), ((_e745 * 0.16f) + ((((_e743 * 0.35f) * _e1751) * _e1756) * _e1759)), vec3(_e1763));
phi_6045_ = 0i;
loop {
let _e1767 = phi_6049_;
let _e1769 = phi_6045_;
local_9 = _e1767;
if (_e1769 < 2i) {
let _e1771 = fdO;
let _e1772 = fdU;
let _e1773 = f32(_e1769);
at_1 = (_e1771 + (_e1772 * mix(mix((1.2f + (7f * _e1773)), (1.5f + (18f * _e1773)), _e715), (0.6f + (3.2f * _e1773)), _e719)));
let _e1785 = at_1[2u];
let _e1786 = ro_1[2u];
let _e1787 = (_e1785 - _e1786);
let _e1789 = (*p_6)[0u];
let _e1791 = vp[0u];
let _e1794 = at_1[0u];
let _e1796 = ro_1[0u];
let _e1803 = (abs(((_e1789 - _e1791) - (((_e1794 - _e1796) / _e1787) * _e682))) - (0.035f / _e1787));
let _e1804 = b_3[1u];
phi_6053_ = _e1767;
if (_e1804 > _e773) {
param_371 = _e711;
param_372 = (-1f / _e710);
param_373 = _e1803;
let _e1808 = fdS_f((&param_371), (&param_372), (&param_373));
phi_6053_ = mix(_e1767, (_e745 * 0.22f), vec3((_e1808 * _e1698)));
}
let _e1813 = phi_6053_;
phi_3811_ = _e1514;
if _e1514 {
let _e1814 = b_3[1u];
phi_3811_ = (_e1814 < 0f);
}
let _e1817 = phi_3811_;
phi_3822_ = _e1817;
if _e1817 {
let _e1819 = ro_1[1u];
let _e1820 = rd_2[1u];
phi_3822_ = ((_e1819 + (_e1820 * _e1787)) > 0f);
}
let _e1825 = phi_3822_;
phi_6058_ = _e1813;
if _e1825 {
param_374 = _e711;
param_375 = (-1f / _e710);
param_376 = (_e1803 - (0.07f / _e1787));
let _e1830 = fdS_f((&param_374), (&param_375), (&param_376));
phi_6058_ = mix(_e1813, (_e745 * 0.2f), vec3((_e1513 * _e1830)));
}
let _e1835 = phi_6058_;
local_8 = _e1835;
continue;
} else {
break;
}
continuing {
let _e2033 = local_8;
phi_6049_ = _e2033;
phi_6045_ = (_e1769 + 1i);
}
}
let _e2041 = local_9;
phi_6048_ = _e2041;
}
let _e1838 = phi_6048_;
phi_6050_ = _e1838;
if (_e823 > 0f) {
let _e1841 = (_e795 / vec2(_e782));
let _e1842 = floor(_e1841);
id_2 = _e1842;
let _e1844 = ((_e1841 - _e1842) - vec2<f32>(0.5f, 0.5f));
f_2 = _e1844;
let _e1845 = (_e802 / _e782);
let _e1847 = id_2[0u];
let _e1852 = id_2[1u];
let _e1856 = vec2<f32>((((_e1847 + 0.5f) * _e782) / _e787), (1f - ((_e1852 + 0.5f) / _e783)));
let _e1857 = id_2[1u];
param_377 = 0f;
param_378 = 1f;
param_379 = (_e783 - _e1857);
let _e1859 = fdS_f((&param_377), (&param_378), (&param_379));
let _e1860 = id_2[1u];
let _e1863 = id_2[0u];
let _e1865 = ((_e1859 * step(0f, _e1860)) * step(0f, _e1863));
let _e1868 = given.uOwn[1i];
let _e1871 = vec3(max(-(_e1868), 0f));
let _e1874 = vec3(max(_e1868, 0f));
let _e1875 = mix(mix(vec3<f32>(0.075f, 0.078f, 0.085f), vec3<f32>(0.62f, 0.6f, 0.55f), _e1871), vec3<f32>(0.34f, 0.075f, 0.055f), _e1874);
let _e1876 = b_3[1u];
param_380 = 0f;
param_381 = 1f;
param_382 = (1f - (_e1876 / _e773));
let _e1879 = fdS_f((&param_380), (&param_381), (&param_382));
let _e1881 = b_3[0u];
let _e1882 = max(_e1881, 0f);
let _e1890 = pale_4[0u];
let _e1892 = pale_4[2u];
phi_6046_ = _e1875;
if (_e1865 > 0f) {
param_383 = _e1856;
param_384 = _e1842;
let _e1898 = fdTurn_f((&param_383), (&param_384), (&param_385));
let _e1899 = param_385;
let _e1900 = cos(_e1898);
let _e1901 = sin(_e1898);
let _e1902 = abs(_e1900);
let _e1903 = max(_e1902, 0.1f);
let _e1904 = (0.47f * _e1865);
let _e1906 = f_2[0u];
let _e1908 = f_2[1u];
let _e1911 = f_2[1u];
let _e1912 = f_2[0u];
q_8 = vec2<f32>((0.7071f * (_e1906 + _e1908)), (0.7071f * (_e1911 - _e1912)));
let _e1917 = -(_e1845);
param_386 = _e1845;
param_387 = _e1917;
param_388 = ((length(_e1844) - _e1904) - 0.01f);
let _e1921 = fdS_f((&param_386), (&param_387), (&param_388));
let _e1925 = q_8[0u];
let _e1927 = q_8[1u];
param_389 = vec2<f32>(_e1925, (_e1927 / _e1903));
let _e1930 = fdForm_f((&param_389));
param_390 = _e1845;
param_391 = _e1917;
param_392 = ((_e1930 - _e1904) * mix(_e1903, 1f, 0.3f));
let _e1934 = fdS_f((&param_390), (&param_391), (&param_392));
let _e1940 = (vec3<f32>((-0.7071f * _e1901), (0.7071f * _e1901), _e1900) * select(1f, -1f, (_e1900 < 0f)));
param_393 = _e1899;
let _e1950 = fdPaint_f((&param_393));
param_394 = 0.12f;
param_395 = -0.12f;
param_396 = _e1900;
let _e1951 = fdS_f((&param_394), (&param_395), (&param_396));
param_397 = 0.35f;
param_398 = 0f;
param_399 = _e1902;
let _e1960 = fdS_f((&param_397), (&param_398), (&param_399));
let _e1963 = q_8[1u];
param_400 = (_e1845 + 0.05f);
param_401 = 0f;
param_402 = abs(_e1963);
let _e1965 = fdS_f((&param_400), (&param_401), (&param_402));
param_403 = _e1899;
let _e1970 = fdPaint_f((&param_403));
let _e1973 = given.uHits;
param_404 = _e1856;
let _e1975 = fdRing_f((&param_404));
phi_6046_ = ((mix(mix(_e1875, (_e1875 * 0.45f), vec3(_e1921)), ((mix(mix(mix(vec3<f32>(0.125f, 0.13f, 0.14f), vec3<f32>(0.87f, 0.85f, 0.79f), _e1871), vec3<f32>(0.58f, 0.15f, 0.1f), _e1874), _e1950, vec3(_e1951)) * (0.5f + (0.62f * clamp(dot(_e1940, vec3<f32>(-0.3801945f, 0.71286464f, 0.5893014f)), 0f, 1f)))) + vec3((pow(clamp(dot(_e1940, vec3<f32>(-0.5529384f, 0.5529384f, 0.62331235f)), 0f, 1f), 14f) * 0.16f))), vec3(_e1934)) + vec3((((0.45f * _e1960) * _e1965) * _e1934))) + ((((_e1970 * 0.35f) * _e1973) * _e1975) * _e1934));
}
let _e1980 = phi_6046_;
param_405 = (-0.22f - _e802);
param_406 = (-0.22f + _e802);
param_407 = _e816;
let _e1988 = fdS_f((&param_405), (&param_406), (&param_407));
param_408 = 0.06f;
param_409 = 0f;
param_410 = abs((_e815 + -0.019999996f));
let _e1991 = fdS_f((&param_408), (&param_409), (&param_410));
param_411 = _e773;
param_412 = (_e773 + 0.2f);
let _e1995 = b_3[1u];
param_413 = _e1995;
let _e1996 = fdS_f((&param_411), (&param_412), (&param_413));
phi_6050_ = mix(_e1838, mix((_e1980 * (mix(vec3<f32>(1f, 1f, 1f), (_e743 / vec3(max(_e1890, _e1892))), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((mix(1f, 0.72f, _e1879) * (mix(0.86f, 1.02f, exp((_e1882 * -0.16f))) * mix(1f, 0.8f, _e739))) * mix(1.22f, 1.6f, _e739)))), (_e745 * ((0.26f + (0.35f * _e1991)) + (0.3f * _e1996))), vec3(_e1988)), vec3(_e823));
}
let _e2005 = phi_6050_;
return _e2005;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_414: vec2<f32>;
var param_415: vec2<f32>;
var phi_6094_: vec3<f32>;
let _e436 = given.uVar;
if (_e436 < 0.5f) {
let _e438 = (*p_7);
param_414 = _e438;
let _e439 = fdHall_f((&param_414));
phi_6094_ = _e439;
} else {
let _e440 = (*p_7);
param_415 = _e440;
let _e441 = fdClose_f((&param_415));
phi_6094_ = _e441;
}
let _e443 = phi_6094_;
return _e443;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_416: f32;
var phi_6095_: f32;
let _e436 = given.uStand[0u];
param_416 = _e436;
let _e437 = rot_f((&param_416));
let _e438 = (*p_8);
(*p_8) = (_e437 * _e438);
let _e442 = given.uBend[0u];
if (_e442 > 1.5f) {
let _e444 = (6.2831855f / _e442);
let _e445 = (*p_8);
let _e446 = length(_e445);
if (_e446 > 0.00001f) {
let _e449 = (*p_8)[1u];
let _e451 = (*p_8)[0u];
phi_6095_ = atan2(_e449, _e451);
} else {
phi_6095_ = 0f;
}
let _e454 = phi_6095_;
let _e461 = abs(((_e454 - (floor((_e454 / _e444)) * _e444)) - (3.1415927f / _e442)));
(*p_8) = (vec2<f32>(cos(_e461), sin(_e461)) * _e446);
}
let _e468 = given.uBend[1u];
let _e470 = (*p_8);
let _e471 = (*p_8);
let _e476 = (*p_8);
(*p_8) = (_e476 * max(0.2f, (1f + ((0.55f * _e468) * dot(_e470, _e471)))));
let _e480 = given.uBend[2u];
let _e483 = (*p_8)[1u];
let _e486 = given.uTime;
let _e490 = (*p_8)[1u];
let _e498 = (*p_8)[0u];
let _e503 = (*p_8)[0u];
let _e512 = (*p_8);
(*p_8) = (_e512 + (vec2<f32>((sin(((_e483 * 9f) + (_e486 * 0.53f))) + (0.6f * sin(((_e490 * 21f) - (_e486 * 0.71f))))), (sin(((_e498 * 8f) - (_e486 * 0.47f))) + (0.6f * sin(((_e503 * 19f) + (_e486 * 0.67f)))))) * (0.02f * _e480)));
let _e514 = (*p_8);
let _e517 = given.uStand[3u];
let _e521 = given.uStand;
return ((_e514 / vec2(_e517)) + _e521.yz);
}
fn main_1() {
var param_417: vec2<f32>;
var param_418: vec2<f32>;
var param_419: vec3<f32>;
var param_420: vec2<f32>;
var param_421: vec3<f32>;
var param_422: f32;
var param_423: vec3<f32>;
var param_424: vec2<f32>;
var phi_5996_: vec2<f32>;
var phi_5997_: vec3<f32>;
let _e441 = gl_FragCoord_1[0u];
let _e444 = given.uRes[1u];
let _e446 = gl_FragCoord_1[1u];
let _e448 = gl_FragCoord_1;
let _e453 = vec4<f32>(_e441, (_e444 - _e446), _e448.z, _e448.w).xy;
let _e455 = given.uRes;
let _e459 = ((_e453 - (_e455 * 0.5f)) / vec2(_e444));
let _e461 = given.uSize;
let _e464 = (_e459 / vec2((0.5f + _e461)));
let _e466 = given.uWorld;
let _e467 = (_e466 > 0.5f);
phi_5996_ = _e464;
if _e467 {
param_417 = _e464;
let _e468 = worldStand_f((&param_417));
phi_5996_ = _e468;
}
let _e470 = phi_5996_;
param_418 = _e470;
let _e471 = render_f((&param_418));
let _e472 = max(_e471, vec3<f32>(0f, 0f, 0f));
phi_5997_ = _e472;
if _e467 {
param_419 = _e472;
param_420 = _e459;
let _e473 = worldColour_f((&param_419), (&param_420));
phi_5997_ = _e473;
}
let _e475 = phi_5997_;
param_421 = _e475;
let _e477 = given.uHue;
param_422 = _e477;
let _e478 = hueShift_f((&param_421), (&param_422));
param_423 = _e478;
let _e479 = grade_f((&param_423));
let _e481 = given.uTime;
param_424 = (_e453 + vec2((fract(_e481) * 91.7f)));
let _e486 = hash21_f((&param_424));
let _e491 = clamp((_e479 + vec3(((_e486 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e491.x, _e491.y, _e491.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
