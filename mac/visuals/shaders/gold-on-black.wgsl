struct GbLine {
u: vec2<f32>,
T: vec2<f32>,
len: f32,
w: f32,
seed: f32,
k: i32,
open: bool,
}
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
var<private> gbPx: f32;
var<private> gbLamp: vec2<f32>;
var<private> gbPh: f32;
var<private> gbPale: f32;
var<private> gbNow: f32;
var<private> gbFine: f32;
var<private> gbDeep: f32;
var<private> gbSway: vec4<f32>;
var<private> gbHol: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e468 = (*p);
(*p) = fract((_e468 * vec2<f32>(105.354f, 406.228f)));
let _e471 = (*p);
let _e472 = (*p);
let _e475 = (*p);
(*p) = (_e475 + vec2(dot(_e471, (_e472 + vec2<f32>(47.04f, 47.04f)))));
let _e479 = (*p)[0u];
let _e481 = (*p)[1u];
return fract((_e479 * _e481));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e468 = (*c);
let _e476 = (*c)[2u];
let _e480 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e468.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e480)) * _e476);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e470 = (*c_1);
let _e475 = (*c_1);
let _e481 = (*c_1)[2u];
let _e483 = (*c_1)[1u];
let _e486 = mix(vec4<f32>(_e470.z, _e470.y, -1f, 0.6666667f), vec4<f32>(_e475.y, _e475.z, 0f, -0.33333334f), vec4(step(_e481, _e483)));
q = _e486;
let _e489 = (*c_1)[0u];
let _e494 = (*c_1)[0u];
let _e499 = q[0u];
let _e500 = (*c_1)[0u];
r = mix(vec4<f32>(_e486.x, _e486.y, _e486.w, _e489), vec4<f32>(_e494, _e486.y, _e486.z, _e486.x), vec4(step(_e499, _e500)));
let _e505 = r[0u];
let _e507 = r[3u];
let _e509 = r[1u];
let _e511 = (_e505 - min(_e507, _e509));
let _e513 = r[2u];
let _e514 = r[3u];
let _e515 = r[1u];
let _e522 = r[0u];
let _e525 = r[0u];
return vec3<f32>(abs((_e513 + ((_e514 - _e515) / ((6f * _e511) + 0.000001f)))), (_e511 / (_e522 + 0.000001f)), _e525);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5597_: bool;
let _e472 = given.uCalm;
let _e473 = (_e472 <= 0f);
phi_5597_ = _e473;
if _e473 {
let _e475 = given.uPull;
phi_5597_ = (_e475 <= 0f);
}
let _e478 = phi_5597_;
if _e478 {
let _e479 = (*c_2);
return _e479;
}
let _e480 = (*c_2);
param = _e480;
let _e481 = gradeToHsv_f((&param));
h = _e481;
let _e483 = given.uArcMid;
let _e485 = given.uArcWide;
let _e487 = h[0u];
let _e495 = h[1u];
let _e498 = h[2u];
param_1 = vec3<f32>(fract((_e483 + (_e485 * sin((6.2831855f * (_e487 - 0.32f)))))), (_e495 * 0.9f), _e498);
let _e500 = gradeToRgb_f((&param_1));
let _e501 = (*c_2);
let _e503 = given.uPull;
(*c_2) = mix(_e501, _e500, vec3(_e503));
let _e506 = (*c_2);
let _e508 = (*c_2);
(*c_2) = mix(_e508, vec3(dot(_e506, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e472));
let _e512 = min(_e472, 0.5f);
let _e513 = (*c_2);
return ((_e513 * (1f - (0.2f * _e512))) + vec3((0.024f * _e512)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e469 = (*turn);
let _e470 = (_e469 * 6.2831855f);
let _e471 = cos(_e470);
let _e472 = (*c_3);
let _e474 = (*c_3);
let _e479 = (*c_3);
return (((_e472 * _e471) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e474) * sin(_e470))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e479)) * (1f - _e471)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e468 = (*c_4);
return dot(_e468, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6070_: f32;
var phi_6071_: vec3<f32>;
var phi_6072_: f32;
let _e472 = (*c_5);
let _e476 = given.uTouch[0u];
(*c_5) = (min(_e472, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e476)));
let _e480 = (*c_5);
let _e483 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e480, vec3((1f + (select(1.1f, 0.7f, (_e483 < 0f)) * _e483)))), vec3<f32>(0f, 0f, 0f));
let _e491 = (*c_5);
param_2 = _e491;
let _e492 = worldLight_f((&param_2));
let _e495 = given.uTouch[3u];
phi_6070_ = _e492;
if (_e495 > 0f) {
let _e497 = (*c_5);
(*c_5) = max((_e497 + vec3((_e495 * (1f - (2f * min(_e492, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e505 = (*c_5);
param_3 = _e505;
let _e506 = worldLight_f((&param_3));
phi_6070_ = _e506;
}
let _e508 = phi_6070_;
let _e510 = given.uToned;
if (_e510 > 0f) {
let _e512 = clamp(_e508, 0f, 1f);
if (_e512 < 0.5f) {
let _e516 = given.uTones[0i];
let _e519 = given.uTones[1i];
phi_6071_ = mix(_e516, _e519, vec3(smoothstep(0f, 0.5f, _e512)));
} else {
let _e525 = given.uTones[1i];
let _e528 = given.uTones[2i];
phi_6071_ = mix(_e525, _e528, vec3(smoothstep(0.5f, 1f, _e512)));
}
let _e533 = phi_6071_;
let _e534 = (*c_5);
(*c_5) = mix(_e534, _e533, vec3(_e510));
}
let _e537 = (*c_5);
param_4 = _e537;
let _e538 = worldLight_f((&param_4));
let _e540 = (*c_5);
let _e543 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e538), _e540, vec3((1f + (select(1.2f, 1f, (_e543 < 0f)) * _e543)))), vec3<f32>(0f, 0f, 0f));
let _e553 = given.uMist[3u];
if (_e553 > 0f) {
let _e556 = (*p_1)[1u];
let _e558 = clamp((0.5f + _e556), 0f, 1f);
let _e560 = given.uMistFrom;
if (_e560 < 0f) {
phi_6072_ = mix(1f, (1f - _e558), -(_e560));
} else {
phi_6072_ = mix(1f, _e558, _e560);
}
let _e567 = phi_6072_;
let _e568 = (*c_5);
let _e570 = given.uMist;
(*c_5) = mix(_e568, _e570.xyz, vec3(clamp((_e553 * mix(1f, (1.4f * _e567), abs(_e560))), 0f, 1f)));
}
let _e579 = (*c_5);
let _e581 = given.uEdge;
let _e582 = (*p_1);
return (_e579 * (1f - (_e581 * smoothstep(0.3f, 1.05f, length((_e582 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e468 = (*light);
(*light) = max(_e468, vec3<f32>(0f, 0f, 0f));
let _e470 = (*light);
let _e471 = (*light);
let _e475 = (*light);
(*light) = ((_e470 * (vec3<f32>(1f, 1f, 1f) + (_e471 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e475));
let _e478 = (*light);
return pow(_e478, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn gbLight_f(p_2: ptr<function, vec2<f32>>) -> f32 {
let _e468 = (*p_2);
let _e469 = gbLamp;
let _e471 = ((_e468 - _e469) * vec2<f32>(0.8f, 1f));
let _e472 = (*p_2);
let _e476 = given.uCue;
let _e479 = ((dot(_e472, vec2<f32>(0.92f, 0.39f)) + 0.75f) - (1.7f * (1f - _e476)));
let _e480 = dot(_e471, _e471);
let _e494 = given.uLevel;
return (((0.15f + (1.4f * exp((_e480 * -5f)))) + ((1.6f * _e476) * exp(((-(_e479) * _e479) * 22f)))) + (0.2f * _e494));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e470 = (*p_3);
param_5 = _e470;
let _e471 = hash21_f((&param_5));
let _e472 = (*p_3);
param_6 = ((_e472 + vec2(_e471)) + vec2<f32>(17.3f, 17.3f));
let _e476 = hash21_f((&param_6));
return vec2<f32>(_e471, _e476);
}
fn gbShell_f(ph: ptr<function, f32>, bright: ptr<function, f32>) -> vec3<f32> {
let _e469 = (*ph);
let _e475 = (vec3<f32>(0.69f, 0.75f, 0.73f) + (vec3<f32>(0.15f, 0.1f, 0.11f) * cos(((vec3(_e469) + vec3<f32>(0f, 0.45f, 0.66f)) * 6.2831855f))));
let _e478 = (*bright);
return ((((_e475 * _e475) * _e475) * _e478) * 1.5f);
}
fn gbGold_f(l: ptr<function, f32>, tint: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_7: f32;
var param_8: f32;
var phi_5770_: vec3<f32>;
var phi_5771_: vec3<f32>;
let _e471 = (*l);
(*l) = max(_e471, 0f);
let _e473 = (*l);
let _e475 = (*l);
let _e477 = (*l);
let _e480 = (*tint);
let _e481 = (((vec3<f32>(0.92f, 0.49f, 0.125f) * _e473) + ((vec3<f32>(0.72f, 0.54f, 0.26f) * _e475) * _e477)) * _e480);
let _e484 = given.uOwn[5i];
phi_5770_ = _e481;
if (_e484 > 0f) {
let _e486 = gbPh;
let _e487 = (*l);
let _e490 = (*l);
param_7 = (_e486 + (0.35f * _e487));
param_8 = (1.4f * _e490);
let _e492 = gbShell_f((&param_7), (&param_8));
let _e493 = (*tint);
phi_5770_ = mix(_e481, (_e492 * mix(vec3<f32>(1f, 1f, 1f), _e493, vec3<f32>(0.5f, 0.5f, 0.5f))), vec3(_e484));
}
let _e499 = phi_5770_;
let _e500 = gbPale;
if (_e500 > 0f) {
let _e502 = (*tint);
let _e504 = (*tint);
let _e509 = gbPale;
phi_5771_ = mix(_e499, ((((_e502 * 0.1f) * _e504) * _e499) / (vec3<f32>(0.12f, 0.12f, 0.12f) + _e499)), vec3(_e509));
} else {
phi_5771_ = _e499;
}
let _e513 = phi_5771_;
return _e513;
}
fn gbDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e470 = (*b);
let _e471 = (*a);
let _e472 = (*x);
return (1f - smoothstep(_e470, _e471, _e472));
}
fn gbIn_f(d: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
let _e471 = gbPx;
let _e473 = gbPx;
param_9 = _e473;
param_10 = -(_e471);
let _e474 = (*d);
param_11 = _e474;
let _e475 = gbDn_f((&param_9), (&param_10), (&param_11));
return _e475;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e468 = (*n);
return fract((sin((_e468 * 127.1f)) * 43758.547f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e468 = (*a_1);
let _e469 = cos(_e468);
let _e470 = (*a_1);
let _e471 = sin(_e470);
return mat2x2<f32>(vec2<f32>(_e469, -(_e471)), vec2<f32>(_e471, _e469));
}
fn gbDust_f(c_6: ptr<function, vec3<f32>>, pw: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5772_: vec3<f32>;
let _e469 = gbPale;
if (_e469 > 0f) {
let _e471 = (*c_6);
let _e472 = (*pw);
let _e474 = (*c_6);
let _e475 = (*pw);
let _e480 = (*pw);
let _e483 = gbPale;
phi_5772_ = mix((_e471 + _e472), ((_e474 * exp(((vec3<f32>(-0.5f, -0.9f, -1.5f) * _e475) * 16f))) + (_e480 * 0.3f)), vec3(_e483));
} else {
let _e486 = (*c_6);
let _e487 = (*pw);
phi_5772_ = (_e486 + _e487);
}
let _e490 = phi_5772_;
return _e490;
}
fn gbSieve_f(p_4: ptr<function, vec2<f32>>, q_1: ptr<function, vec2<f32>>, dens: ptr<function, f32>, cells: ptr<function, f32>, seed: ptr<function, f32>, l_1: ptr<function, f32>) -> f32 {
var param_12: vec2<f32>;
var h_1: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e479 = (*q_1);
let _e480 = (*cells);
let _e481 = (_e479 * _e480);
let _e482 = floor(_e481);
let _e484 = (*seed);
param_12 = (((_e482 * 1.7f) + vec2(_e484)) + vec2<f32>(31f, 31f));
let _e488 = hash21_f((&param_12));
let _e489 = (*dens);
let _e493 = clamp((((_e489 * 1.05f) - _e488) * 7f), 0f, 1f);
if (_e493 <= 0f) {
return 0f;
}
let _e495 = (*seed);
param_13 = (_e482 + vec2(_e495));
let _e498 = hash22_f((&param_13));
h_1 = _e498;
let _e510 = h_1[1u];
let _e512 = h_1[1u];
let _e516 = h_1[0u];
let _e518 = ((0.12f + ((0.14f * _e510) * _e512)) + (0.05f * _e516));
let _e519 = (*cells);
let _e520 = gbPx;
let _e521 = (_e519 * _e520);
let _e523 = max(_e518, (0.55f * _e521));
let _e524 = (0.5f * _e521);
param_14 = (_e523 + _e524);
param_15 = (_e523 - _e524);
param_16 = length(((((_e481 - _e482) - vec2<f32>(0.2f, 0.2f)) - (_e498 * 0.6f)) * vec2<f32>(1f, (1f + (0.8f * fract((_e488 * 57f)))))));
let _e528 = gbDn_f((&param_14), (&param_15), (&param_16));
let _e535 = gbLamp;
let _e536 = (*p_4);
let _e540 = gbNow;
let _e542 = h_1[0u];
let _e546 = gbNow;
let _e548 = h_1[1u];
let _e554 = ((((_e498 - vec2<f32>(0.5f, 0.5f)) * 2f) - ((_e535 - _e536) * 1.3f)) + (vec2<f32>(sin(((_e540 * 0.11f) + (_e542 * 6.2831855f))), cos(((_e546 * 0.13f) + (_e548 * 6.2831855f)))) * 0.35f));
let _e558 = given.uTone;
let _e566 = given.uEnergy;
let _e572 = (*l_1);
return (((((_e528 * (_e518 * _e518)) / (_e523 * _e523)) * _e493) * (0.28f + ((2.6f * exp((-(dot(_e554, _e554)) * (3f + (3f * _e558))))) * (0.6f + (0.4f * _e566))))) * _e572);
}
fn gbPowder_f(p_5: ptr<function, vec2<f32>>, dens_1: ptr<function, f32>, coarse: ptr<function, f32>, l_2: ptr<function, f32>, tint_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_17: f32;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: vec3<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec3<f32>;
let _e497 = (*dens_1);
let _e498 = (*coarse);
if (max(_e497, _e498) < 0.01f) {
return vec3<f32>(0f, 0f, 0f);
}
param_17 = 0.4f;
let _e501 = rot_f((&param_17));
let _e502 = (*p_5);
let _e504 = (*p_5);
param_18 = _e504;
param_19 = (_e501 * _e502);
let _e505 = (*dens_1);
param_20 = _e505;
let _e506 = gbFine;
param_21 = _e506;
param_22 = 3f;
let _e507 = (*l_2);
param_23 = _e507;
let _e508 = gbSieve_f((&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23));
param_24 = 0.9f;
let _e509 = rot_f((&param_24));
let _e510 = (*p_5);
let _e512 = (*dens_1);
let _e514 = gbFine;
let _e516 = (*p_5);
param_25 = _e516;
param_26 = (_e509 * _e510);
param_27 = (_e512 * 0.75f);
param_28 = (_e514 * 0.67f);
param_29 = 11f;
let _e517 = (*l_2);
param_30 = _e517;
let _e518 = gbSieve_f((&param_25), (&param_26), (&param_27), (&param_28), (&param_29), (&param_30));
param_31 = (_e508 + _e518);
let _e520 = (*tint_1);
param_32 = _e520;
let _e521 = gbGold_f((&param_31), (&param_32));
param_33 = 2.1f;
let _e522 = rot_f((&param_33));
let _e523 = (*p_5);
let _e525 = (*coarse);
let _e527 = gbFine;
let _e529 = (*p_5);
param_34 = _e529;
param_35 = (_e522 * _e523);
param_36 = (_e525 * 0.6f);
param_37 = (_e527 * 0.43f);
param_38 = 23f;
let _e530 = (*l_2);
param_39 = _e530;
let _e531 = gbSieve_f((&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
let _e533 = (*tint_1);
param_40 = (_e531 * 1.1f);
param_41 = (_e533 * vec3<f32>(1f, 0.86f, 0.66f));
let _e535 = gbGold_f((&param_40), (&param_41));
return (_e521 + _e535);
}
fn noise_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
let _e473 = (*p_6);
let _e474 = floor(_e473);
let _e475 = (*p_6);
let _e476 = fract(_e475);
f = ((_e476 * _e476) * (vec2<f32>(3f, 3f) - (_e476 * 2f)));
param_42 = _e474;
let _e481 = hash21_f((&param_42));
param_43 = (_e474 + vec2<f32>(1f, 0f));
let _e483 = hash21_f((&param_43));
let _e485 = f[0u];
param_44 = (_e474 + vec2<f32>(0f, 1f));
let _e488 = hash21_f((&param_44));
param_45 = (_e474 + vec2<f32>(1f, 1f));
let _e490 = hash21_f((&param_45));
let _e491 = f[0u];
let _e494 = f[1u];
return mix(mix(_e481, _e483, _e485), mix(_e488, _e490, _e491), _e494);
}
fn gbLacquer_f(p_7: ptr<function, vec2<f32>>, w: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_2: vec2<f32>;
var c_7: vec3<f32>;
var param_46: f32;
var e: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var m: vec2<f32>;
var param_53: vec2<f32>;
var f_1: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec2<f32>;
let _e488 = (*p_7);
let _e489 = gbLamp;
let _e490 = (_e488 - _e489);
let _e491 = dot(_e490, _e490);
c_7 = (vec3<f32>(0.0016f, 0.0013f, 0.0013f) + (vec3<f32>(0.0055f, 0.0034f, 0.002f) * exp((_e491 * -3f))));
let _e497 = (*p_7);
let _e498 = (*w);
let _e499 = (_e497 - _e498);
q_2 = (_e499 * (1f + (0.25f * dot(_e499, _e499))));
param_46 = -0.16f;
let _e504 = rot_f((&param_46));
let _e505 = q_2;
q_2 = (_e504 * _e505);
let _e508 = q_2[1u];
let _e511 = q_2[0u];
q_2[0u] = (_e511 + (0.34f * _e508));
let _e513 = q_2;
e = (abs(_e513) - vec2<f32>(0.21f, 0.36f));
let _e517 = given.uSpace;
let _e518 = (0.03f * _e517);
let _e519 = (0.03f + _e518);
let _e520 = (-0.03f - _e518);
param_47 = _e519;
param_48 = _e520;
let _e522 = e[0u];
param_49 = _e522;
let _e523 = gbDn_f((&param_47), (&param_48), (&param_49));
param_50 = _e519;
param_51 = _e520;
let _e525 = e[1u];
param_52 = _e525;
let _e526 = gbDn_f((&param_50), (&param_51), (&param_52));
let _e528 = q_2;
m = abs((fract((_e528 * vec2<f32>(7.142857f, 5.5555553f))) - vec2<f32>(0.5f, 0.5f)));
let _e535 = m[0u];
let _e539 = m[1u];
let _e547 = q_2[1u];
let _e550 = q_2[0u];
let _e556 = given.uPad;
let _e560 = c_7;
c_7 = (_e560 + ((((vec3<f32>(0.0078f, 0.0086f, 0.0092f) * (_e523 * _e526)) * (0.35f + (0.65f * (smoothstep(0f, 0.11f, (0.5f - _e535)) * smoothstep(0f, 0.1f, (0.5f - _e539)))))) * clamp(((0.62f + (1.6f * _e547)) - (0.5f * _e550)), 0f, 1f)) * (0.9f + (0.5f * _e556))));
let _e564 = given.uOwn[0i];
if (_e564 == 0f) {
let _e566 = c_7;
return _e566;
}
let _e569 = given.uKind[0i];
let _e570 = (_e569 * _e569);
let _e571 = (*p_7);
let _e572 = gbLamp;
let _e573 = (_e571 - _e572);
q_2 = _e573;
let _e574 = dot(_e573, _e573);
let _e577 = exp((_e574 * -1.3f));
let _e578 = gbDeep;
let _e582 = (*p_7);
param_53 = (_e582 * 3f);
let _e584 = noise_f((&param_53));
let _e589 = c_7[2u];
let _e593 = c_7;
c_7 = (_e593 + (((_e570 * _e578) * ((0.1f + (0.3f * _e577)) + (0.05f * _e584))) * (1f + (9f * _e589))));
let _e595 = gbPale;
if (_e595 > 0f) {
let _e597 = (*p_7);
let _e599 = ((_e597 + vec2<f32>(5f, 5f)) * 5.2f);
f_1 = fract(_e599);
let _e603 = f_1[0u];
let _e604 = f_1[0u];
let _e608 = f_1[1u];
let _e609 = f_1[1u];
param_54 = floor(_e599);
let _e613 = hash21_f((&param_54));
let _e614 = c_7;
param_55 = ((_e599 * 1.3f) + vec2((_e613 * 9f)));
let _e623 = noise_f((&param_55));
param_56 = 0.035f;
param_57 = 0f;
param_58 = min(min(_e603, (1f - _e604)), min(_e608, (1f - _e609)));
let _e631 = gbDn_f((&param_56), (&param_57), (&param_58));
param_59 = floor((_e599 * 70f));
let _e637 = hash21_f((&param_59));
let _e641 = gbPale;
c_7 = mix(_e614, ((((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e570 * 0.9f)) * ((((0.66f + (0.14f * _e613)) + (0.2f * _e623)) + (0.28f * _e577)) + (0.12f * _e556))) * (1f + (0.1f * _e631))) * (0.93f + (0.14f * _e637))), vec3(_e641));
}
let _e644 = c_7;
return _e644;
}
fn gbAlloy_f(k: ptr<function, i32>, on: ptr<function, f32>) -> vec3<f32> {
var c_8: vec3<f32>;
let _e470 = (*k);
let _e473 = given.uKind[_e470];
c_8 = _e473;
let _e475 = c_8[0u];
let _e477 = c_8[1u];
let _e479 = c_8[2u];
let _e486 = (*on);
let _e490 = gbPale;
return mix(vec3<f32>(1f, 1f, 1f), ((_e473 / vec3(max(max(_e475, max(_e477, _e479)), 0.05f))) * 1.15f), vec3(((0.16f + (0.36f * clamp(_e486, 0f, 1f))) + (0.4f * _e490))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e468 = (*x_1);
let _e470 = (clamp(_e468, 0f, 1f) * 15f);
let _e472 = i32(floor(_e470));
let _e475 = given.uBands[_e472];
let _e480 = given.uBands[min((_e472 + 1i), 15i)];
return mix(_e475, _e480, fract(_e470));
}
fn gbOf_f(k_1: ptr<function, i32>) -> f32 {
var phi_5795_: f32;
var phi_5796_: f32;
var phi_5797_: f32;
let _e468 = (*k_1);
if (_e468 == 0i) {
let _e471 = given.uDrone;
phi_5797_ = _e471;
} else {
let _e472 = (*k_1);
if (_e472 == 1i) {
let _e475 = given.uPad;
phi_5796_ = _e475;
} else {
let _e476 = (*k_1);
if (_e476 == 2i) {
let _e479 = given.uTexture;
phi_5795_ = _e479;
} else {
let _e481 = given.uPhrase;
phi_5795_ = _e481;
}
let _e483 = phi_5795_;
phi_5796_ = _e483;
}
let _e485 = phi_5796_;
phi_5797_ = _e485;
}
let _e487 = phi_5797_;
return _e487;
}
fn gbLay_f(acc: ptr<function, vec4<f32>>, d_1: ptr<function, f32>, gap: ptr<function, f32>, col: ptr<function, vec3<f32>>) {
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
let _e475 = (*acc);
let _e476 = (*gap);
let _e477 = gbPx;
let _e479 = (*gap);
let _e480 = gbPx;
param_60 = (_e476 + _e477);
param_61 = (_e479 - _e480);
let _e482 = (*d_1);
param_62 = _e482;
let _e483 = gbDn_f((&param_60), (&param_61), (&param_62));
(*acc) = mix(_e475, vec4<f32>(0f, 0f, 0f, 0f), vec4(_e483));
let _e486 = (*acc);
let _e487 = (*col);
let _e492 = (*d_1);
param_63 = _e492;
let _e493 = gbIn_f((&param_63));
(*acc) = mix(_e486, vec4<f32>(_e487.x, _e487.y, _e487.z, 1f), vec4(_e493));
return;
}
fn gbX_f(a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e470 = (*a_2)[0u];
let _e472 = (*b_1)[1u];
let _e475 = (*a_2)[1u];
let _e477 = (*b_1)[0u];
return ((_e470 * _e472) - (_e475 * _e477));
}
fn gbMoonAt_f(acc_1: ptr<function, vec4<f32>>, p_8: ptr<function, vec2<f32>>, q_3: ptr<function, vec2<f32>>, md: ptr<function, f32>, l_3: ptr<function, f32>) {
var param_64: f32;
var param_65: vec2<f32>;
var h_2: vec2<f32>;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: vec4<f32>;
var param_77: f32;
var param_78: f32;
var param_79: vec3<f32>;
var phi_5777_: f32;
var phi_5776_: f32;
var phi_5775_: vec2<f32>;
var phi_5774_: i32;
var phi_5781_: f32;
var phi_5780_: f32;
var phi_5778_: i32;
var phi_5783_: vec2<f32>;
var phi_5787_: f32;
var phi_5786_: f32;
var phi_5784_: vec2<f32>;
var local: vec2<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: vec2<f32>;
var local_6: f32;
var local_7: f32;
var local_8: vec2<f32>;
let _e489 = (*md);
if (_e489 < 0.01f) {
param_64 = 0.45f;
let _e491 = rot_f((&param_64));
let _e492 = (*q_3);
let _e495 = (((_e491 * _e492) * vec2<f32>(5f, 14f)) + vec2<f32>(0.5f, 0.5f));
phi_5777_ = 9f;
phi_5776_ = 9f;
phi_5775_ = vec2<f32>(0f, 0f);
phi_5774_ = -1i;
loop {
let _e499 = phi_5777_;
let _e501 = phi_5776_;
let _e503 = phi_5775_;
let _e505 = phi_5774_;
local = _e503;
local_1 = _e501;
local_2 = _e499;
if (_e505 <= 1i) {
phi_5781_ = _e501;
phi_5780_ = _e499;
phi_5778_ = -1i;
phi_5783_ = _e503;
loop {
let _e508 = phi_5781_;
let _e510 = phi_5780_;
let _e512 = phi_5778_;
let _e514 = phi_5783_;
local_3 = _e510;
local_4 = _e508;
local_5 = _e514;
if (_e512 <= 1i) {
let _e518 = vec2<f32>(f32(_e512), f32(_e505));
let _e520 = (floor(_e495) + _e518);
param_65 = (_e520 + vec2<f32>(7f, 7f));
let _e522 = hash22_f((&param_65));
let _e525 = (((_e518 + vec2<f32>(0.15f, 0.15f)) + (_e522 * 0.7f)) - fract(_e495));
let _e526 = dot(_e525, _e525);
if (_e526 < _e510) {
phi_5787_ = _e510;
phi_5786_ = _e526;
phi_5784_ = _e520;
} else {
phi_5787_ = min(_e508, _e526);
phi_5786_ = _e510;
phi_5784_ = _e514;
}
let _e530 = phi_5787_;
let _e532 = phi_5786_;
let _e534 = phi_5784_;
local_6 = _e530;
local_7 = _e532;
local_8 = _e534;
continue;
} else {
break;
}
continuing {
let _e667 = local_6;
phi_5781_ = _e667;
let _e670 = local_7;
phi_5780_ = _e670;
phi_5778_ = (_e512 + 1i);
let _e674 = local_8;
phi_5783_ = _e674;
}
}
continue;
} else {
break;
}
continuing {
let _e657 = local_3;
phi_5777_ = _e657;
let _e660 = local_4;
phi_5776_ = _e660;
let _e663 = local_5;
phi_5775_ = _e663;
phi_5774_ = (_e505 + 1i);
}
}
let _e538 = local;
param_66 = (_e538 + vec2<f32>(3f, 3f));
let _e540 = hash22_f((&param_66));
h_2 = _e540;
let _e542 = local_1;
let _e545 = local_2;
let _e550 = h_2[0u];
param_67 = (0.5f + (1.3f * (_e550 - 0.5f)));
let _e554 = rot_f((&param_67));
let _e555 = (_e554 * vec2<f32>(1f, 0f));
let _e556 = (*q_3);
let _e559 = (*q_3);
param_68 = _e559;
param_69 = _e555;
let _e560 = gbX_f((&param_68), (&param_69));
let _e562 = (*q_3);
param_70 = (_e562 * 14f);
let _e564 = noise_f((&param_70));
param_71 = (vec2<f32>((dot(_e556, _e555) * 7f), ((_e560 * 70f) + (3f * _e564))) + (_e540 * 40f));
let _e570 = noise_f((&param_71));
let _e572 = h_2[1u];
let _e574 = (*q_3);
param_72 = ((_e574 * 4f) + vec2<f32>(3f, 3f));
let _e577 = noise_f((&param_72));
let _e582 = gbLamp;
let _e583 = (*p_8);
let _e588 = gbNow;
let _e590 = h_2[0u];
let _e597 = given.uHigh;
let _e598 = (0.3f * _e597);
let _e601 = given.uMic;
let _e604 = gbLamp;
let _e605 = (*p_8);
let _e609 = h_2[1u];
let _e613 = (*q_3);
param_73 = ((_e613 * 4f) + (_e540 * 0.3f));
let _e617 = noise_f((&param_73));
let _e622 = (0.5f + (0.5f * cos((((2.4f * dot((_e604 - _e605), _e555)) + (1.8f * (_e609 - 0.5f))) + (5f * _e617)))));
let _e623 = (_e622 * _e622);
let _e626 = (*l_3);
let _e630 = (*q_3);
param_74 = (((((((0.16f * _e572) + (0.75f * _e577)) + (0.22f * _e570)) + (0.5f * dot((_e582 - _e583), _e555))) + (0.06f * sin(((_e588 * 0.16f) + (_e590 * 6.2831855f))))) + _e598) + (0.12f * _e601));
param_75 = (((((0.6f + (1.9f * _e623)) * (0.95f + (0.25f * _e626))) * (1f + (1.1f * dot(_e630, vec2<f32>(-0.6f, 1.3f))))) + (0.5f * _e601)) + _e598);
let _e638 = gbShell_f((&param_74), (&param_75));
let _e645 = gbPx;
let _e652 = (*acc_1);
param_76 = _e652;
let _e653 = (*md);
param_77 = _e653;
param_78 = 0.004f;
param_79 = ((_e638 + (vec3<f32>(1f, 0.96f, 0.9f) * ((0.35f * _e623) * _e623))) * ((0.6f + (0.7f * _e570)) * (0.5f + (0.5f * smoothstep(0f, (0.0008f + _e645), ((sqrt(_e542) - sqrt(_e545)) * 0.11111111f))))));
gbLay_f((&param_76), (&param_77), (&param_78), (&param_79));
let _e654 = param_76;
(*acc_1) = _e654;
}
return;
}
fn gbDisc_f(q_4: ptr<function, vec2<f32>>, big: ptr<function, f32>) -> f32 {
var phi_5773_: f32;
let _e469 = (*q_4);
let _e471 = (*big);
let _e472 = (length(_e469) - _e471);
let _e475 = given.uOwn[6i];
let _e477 = max(-(_e475), 0f);
if (_e477 > 0f) {
let _e479 = (*big);
let _e482 = (*q_4);
let _e483 = (*big);
phi_5773_ = max(_e472, ((_e479 * mix(1f, 0.94f, _e477)) - length((_e482 - ((vec2<f32>(0.83f, 0.5f) * _e483) * mix(2.2f, 0.42f, _e477))))));
} else {
phi_5773_ = _e472;
}
let _e492 = phi_5773_;
return _e492;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_406_: bool;
var phi_413_: bool;
var phi_420_: bool;
let _e469 = (*uv)[0u];
let _e470 = (_e469 < 0f);
phi_406_ = _e470;
if !(_e470) {
let _e472 = (*uv)[0u];
phi_406_ = (_e472 > 1f);
}
let _e475 = phi_406_;
phi_413_ = _e475;
if !(_e475) {
let _e478 = (*uv)[1u];
phi_413_ = (_e478 < 0f);
}
let _e481 = phi_413_;
phi_420_ = _e481;
if !(_e481) {
let _e484 = (*uv)[1u];
phi_420_ = (_e484 > 1f);
}
let _e487 = phi_420_;
if _e487 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e488 = (*uv);
let _e489 = textureSample(uMapT, uMapS, _e488);
return _e489;
}
fn gbSound_f(p_9: ptr<function, vec2<f32>>, x_2: ptr<function, f32>, c_9: ptr<function, vec2<f32>>, dens_2: ptr<function, f32>, coarse_1: ptr<function, f32>, l_4: ptr<function, f32>) -> vec3<f32> {
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var m_1: vec4<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
let _e478 = (*p_9);
param_80 = (_e478 * 5f);
let _e480 = noise_f((&param_80));
let _e481 = (*p_9);
param_81 = ((_e481 * 3f) + vec2<f32>(4f, 4f));
let _e484 = noise_f((&param_81));
let _e487 = (*x_2);
let _e491 = (*p_9)[1u];
param_82 = clamp((vec2<f32>((0.5f + (_e487 * 0.5714286f)), (0.5f - (_e491 * 1.02f))) + ((vec2<f32>(_e480, _e484) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.09f, 0.12f))), vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e498 = piece_f((&param_82));
m_1 = _e498;
let _e500 = given.uEnergy;
let _e504 = m_1[3u];
let _e506 = (*p_9);
param_83 = (_e506 * 9f);
let _e508 = noise_f((&param_83));
let _e512 = (*dens_2);
(*dens_2) = (_e512 + (((0.35f + (0.35f * _e500)) * _e504) * (0.4f + (0.8f * _e508))));
let _e514 = (*p_9);
let _e515 = (*c_9);
(*c_9) = (_e515 - _e514);
let _e518 = given.uHits;
let _e521 = (0.11f + (0.14f * (1f - _e518)));
let _e522 = (*c_9);
let _e523 = (*c_9);
let _e529 = (_e518 * exp((-(dot(_e522, _e523)) / (_e521 * _e521))));
let _e531 = (*l_4);
(*l_4) = (_e531 + (1.3f * _e529));
let _e534 = (*dens_2);
(*dens_2) = (_e534 + (1.1f * _e529));
let _e536 = m_1[3u];
let _e540 = (*coarse_1);
(*coarse_1) = (_e540 + ((0.3f * _e536) + (0.9f * _e529)));
let _e543 = m_1[3u];
let _e548 = m_1[3u];
let _e556 = given.uKind[4i];
return mix(mix(vec3<f32>(1f, 1f, 1f), ((_e498.xyz / vec3(max(_e543, 0.05f))) * 1.2f), vec3((0.5f * clamp((_e548 * 2f), 0f, 1f)))), ((_e556 * 1.4f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.4f * clamp(_e529, 0f, 1f))));
}
fn gbCloud_f(p_10: ptr<function, vec2<f32>>, dens_3: ptr<function, f32>, coarse_2: ptr<function, f32>) {
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var phi_5788_: i32;
var phi_5789_: f32;
var phi_5791_: f32;
let _e477 = given.uOwn[4i];
if (_e477 < 0f) {
let _e479 = (1f + _e477);
let _e480 = (*dens_3);
(*dens_3) = (_e480 * _e479);
let _e482 = (*coarse_2);
(*coarse_2) = (_e482 * _e479);
return;
}
phi_5788_ = 0i;
loop {
let _e485 = phi_5788_;
if (_e485 < 3i) {
let _e487 = f32(_e485);
let _e489 = (*p_10)[0u];
let _e492 = gbNow;
let _e499 = (0.17f + (0.05f * _e487));
let _e500 = (((_e489 + (0.31f * _e487)) + (0.012f * sin(((_e492 * 0.05f) + _e487)))) / _e499);
let _e503 = ((fract(_e500) - 0.5f) * _e499);
param_84 = (floor(_e500) + (_e487 * 7f));
let _e507 = hash11_f((&param_84));
let _e508 = (_e485 == 1i);
let _e511 = (*p_10)[1u];
if (_e485 == 0i) {
phi_5789_ = 0.27f;
} else {
phi_5789_ = select(0.04f, -0.3f, _e508);
}
let _e515 = phi_5789_;
let _e528 = (((select(1f, -1f, _e508) * (_e511 - _e515)) + (0.1f * (_e507 - 0.5f))) + (0.6f * sqrt(max((((0.25f * _e499) * _e499) - (_e503 * _e503)), 0f))));
let _e529 = (_e485 == 2i);
if _e529 {
let _e530 = (*p_10)[0u];
param_85 = 0f;
param_86 = -0.5f;
param_87 = (_e530 + (0.16f * _e507));
let _e533 = gbDn_f((&param_85), (&param_86), (&param_87));
phi_5791_ = _e533;
} else {
phi_5791_ = 1f;
}
let _e535 = phi_5791_;
param_88 = -(_e528);
let _e537 = gbIn_f((&param_88));
let _e543 = exp((-(max(_e528, 0f)) * select(8f, 16f, _e529)));
let _e544 = (*dens_3);
let _e545 = (*dens_3);
let _e550 = (_e477 * (_e537 * _e535));
(*dens_3) = mix(_e544, max((_e545 * 0.6f), ((1.5f * _e543) + 0.2f)), _e550);
let _e552 = (*coarse_2);
(*coarse_2) = mix(_e552, (0.5f * _e543), _e550);
continue;
} else {
break;
}
continuing {
phi_5788_ = (_e485 + 1i);
}
}
return;
}
fn gbGrain_f(p_11: ptr<function, vec2<f32>>) -> f32 {
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: vec2<f32>;
param_89 = 0.3f;
let _e472 = rot_f((&param_89));
let _e473 = (*p_11);
let _e475 = gbFine;
param_90 = floor((((_e472 * _e473) * _e475) * 1.5f));
let _e479 = hash21_f((&param_90));
param_91 = 0.9f;
let _e481 = rot_f((&param_91));
let _e482 = (*p_11);
let _e484 = gbFine;
param_92 = (floor((((_e481 * _e482) * _e484) * 0.9f)) + vec2<f32>(9f, 9f));
let _e489 = hash21_f((&param_92));
return ((0.6f * _e479) + (0.4f * _e489));
}
fn gbMoon_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var mc: vec2<f32>;
var acc_2: vec4<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: f32;
var param_110: vec4<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: i32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: i32;
var param_126: f32;
var param_127: f32;
var param_128: vec3<f32>;
var cg: vec2<f32>;
var param_129: vec2<f32>;
var f_2: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec3<f32>;
var param_140: vec3<f32>;
var param_141: vec3<f32>;
var phi_5908_: f32;
var phi_5879_: f32;
var phi_5875_: f32;
var phi_5871_: f32;
var phi_5867_: f32;
var phi_5863_: f32;
var phi_5858_: f32;
var phi_5856_: f32;
var phi_5855_: f32;
var phi_5854_: i32;
var phi_5953_: f32;
var phi_5963_: f32;
var phi_5955_: f32;
var phi_5959_: f32;
var phi_5966_: f32;
var phi_5960_: f32;
var phi_5972_: f32;
var phi_6048_: f32;
var phi_6034_: f32;
var phi_6027_: f32;
var phi_6020_: f32;
var phi_6013_: f32;
var phi_6006_: f32;
var phi_5999_: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var phi_5859_: i32;
var phi_5860_: i32;
var phi_5861_: i32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var phi_5882_: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var phi_5899_: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var phi_5920_: f32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var phi_4708_: bool;
var phi_5931_: f32;
var phi_5926_: f32;
var phi_5942_: vec3<f32>;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var local_46: f32;
let _e523 = given.uRes[0u];
let _e527 = given.uRes[1u];
let _e528 = ((0.5f * _e523) / _e527);
let _e529 = (*p_12);
param_93 = _e529;
let _e530 = gbLight_f((&param_93));
let _e531 = (*p_12);
param_94 = _e531;
let _e532 = gbGrain_f((&param_94));
let _e535 = vec2<f32>((-0.33f * smoothstep(0.25f, 0.85f, _e528)), 0.1f);
mc = _e535;
let _e538 = given.uOwn[6i];
acc_2 = vec4<f32>(0f, 0f, 0f, 0f);
let _e547 = (*p_12);
param_95 = ((_e547 * vec2<f32>(2.1f, 5f)) + vec2<f32>(11f, 11f));
let _e550 = noise_f((&param_95));
let _e552 = (*p_12)[1u];
let _e555 = (*p_12)[0u];
let _e560 = ((_e552 - 0.005f) - (0.045f * sin(((_e555 * 2.3f) + 0.8f))));
let _e561 = (*p_12)[1u];
let _e563 = (*p_12)[0u];
let _e568 = ((_e561 - 0.23f) - (0.03f * sin(((_e563 * 3.1f) + 1f))));
let _e575 = (*p_12)[0u];
let _e584 = (*p_12)[0u];
param_96 = 1f;
param_97 = 0.6f;
let _e587 = (*p_12)[0u];
param_98 = _e587;
let _e588 = gbDn_f((&param_96), (&param_97), (&param_98));
let _e594 = (((0.85f * (exp(((-(_e560) * _e560) * select(90f, 900f, (_e560 < 0f)))) * smoothstep(-0.75f, 0.35f, _e575))) + (0.4f * ((exp(((-(_e568) * _e568) * select(200f, 1400f, (_e568 < 0f)))) * smoothstep(0f, 0.5f, _e584)) * _e588))) * (0.35f + _e550));
let _e596 = (*p_12);
param_99 = _e596;
param_100 = _e594;
param_101 = (0.4f * _e594);
gbCloud_f((&param_99), (&param_100), (&param_101));
let _e597 = param_100;
let _e598 = param_101;
let _e599 = gbNow;
let _e604 = gbNow;
let _e610 = (*p_12);
param_102 = _e610;
let _e611 = (*p_12)[0u];
param_103 = _e611;
param_104 = vec2<f32>((0.22f + (0.2f * sin((_e599 * 0.043f)))), (0.12f + (0.08f * cos((_e604 * 0.057f)))));
param_105 = _e597;
param_106 = _e598;
param_107 = _e530;
let _e612 = gbSound_f((&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
let _e613 = param_105;
let _e614 = param_106;
let _e615 = param_107;
let _e616 = (*p_12);
let _e617 = (_e616 - _e535);
param_108 = _e617;
param_109 = (0.245f * ((1f + (0.6f * max(_e538, 0f))) - (0.15f * max(-(_e538), 0f))));
let _e618 = gbDisc_f((&param_108), (&param_109));
let _e619 = acc_2;
param_110 = _e619;
let _e620 = (*p_12);
param_111 = _e620;
param_112 = _e617;
param_113 = _e618;
param_114 = _e615;
gbMoonAt_f((&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e621 = param_110;
acc_2 = _e621;
let _e627 = (_e621.xyz * (1f - (0.6f * clamp((_e613 * 1.3f), 0f, 1f))));
acc_2[0u] = _e627.x;
acc_2[1u] = _e627.y;
acc_2[2u] = _e627.z;
phi_5908_ = 0f;
phi_5879_ = 0f;
phi_5875_ = 0f;
phi_5871_ = 1f;
phi_5867_ = -1f;
phi_5863_ = 0f;
phi_5858_ = -1f;
phi_5856_ = 0f;
phi_5855_ = 0f;
phi_5854_ = 0i;
loop {
let _e635 = phi_5908_;
let _e637 = phi_5879_;
let _e639 = phi_5875_;
let _e641 = phi_5871_;
let _e643 = phi_5867_;
let _e645 = phi_5863_;
let _e647 = phi_5858_;
let _e649 = phi_5856_;
let _e651 = phi_5855_;
let _e653 = phi_5854_;
local_9 = _e651;
local_10 = _e649;
local_11 = _e647;
local_12 = _e647;
local_13 = _e647;
local_14 = _e647;
local_15 = _e647;
local_16 = _e645;
local_17 = _e643;
local_18 = _e641;
local_19 = _e639;
local_20 = _e637;
local_21 = _e643;
local_22 = _e643;
local_23 = _e637;
local_24 = _e645;
local_25 = _e647;
local_26 = _e637;
local_27 = _e641;
local_28 = _e645;
local_29 = _e641;
local_30 = _e635;
local_31 = _e641;
local_32 = _e641;
local_33 = _e637;
local_34 = _e645;
local_35 = _e647;
local_36 = _e643;
local_37 = _e651;
if (_e653 < 6i) {
let _e655 = f32(_e653);
let _e656 = (_e655 * 0.2f);
let _e657 = mix(7f, 2.4f, _e656);
let _e660 = given.uLow;
let _e663 = (mix(0.05f, 0.2f, _e656) * (0.85f + (0.4f * _e660)));
let _e664 = mix(-0.13f, -0.56f, _e656);
let _e667 = given.uOwn[3i];
phi_5963_ = _e664;
if (_e667 != 0f) {
if (_e667 > 0f) {
phi_5953_ = (0.36f * (1f - (_e655 * 0.089999996f)));
} else {
phi_5953_ = (0.3f * (1f - (_e655 * 0.15f)));
}
let _e677 = phi_5953_;
phi_5963_ = (_e664 + (_e677 * _e667));
}
let _e681 = phi_5963_;
let _e684 = given.uOwn[1i];
phi_5959_ = _e663;
if (_e684 != 0f) {
if (_e684 > 0f) {
phi_5955_ = (1f + (0.5f * _e684));
} else {
phi_5955_ = (1f + (0.9f * _e684));
}
let _e692 = phi_5955_;
phi_5959_ = (_e663 * _e692);
}
let _e695 = phi_5959_;
let _e696 = (*p_12)[0u];
let _e700 = gbNow;
let _e707 = given.uTravel;
let _e710 = ((((_e696 * _e657) + (_e655 * 2.1f)) + (0.25f * sin(((_e700 * 0.12f) + _e655)))) + (_e707 * mix(0.05f, 0.03f, _e656)));
let _e719 = (_e710 + ((0.5f * cos((_e710 + 0.6f))) + (0.4f * sin(((0.37f * _e710) + _e655)))));
let _e720 = (1f + _e656);
let _e721 = sin(_e719);
let _e724 = exp((_e720 * (_e721 - 1f)));
let _e725 = (_e695 * _e657);
let _e727 = cos(_e719);
let _e729 = (((_e725 * _e720) * _e727) * _e724);
phi_5966_ = _e724;
phi_5960_ = _e729;
if (_e684 > 0f) {
let _e734 = ((asin((0.999f * _e721)) * 0.31830987f) + 0.5f);
param_115 = vec2<f32>((_e719 * 1.9f), _e655);
let _e737 = noise_f((&param_115));
param_116 = vec2<f32>((_e719 * 7f), (_e655 + 4f));
let _e747 = noise_f((&param_116));
phi_5966_ = mix(_e724, (((_e734 * _e734) * (1.25f - (0.4f * _e734))) + (_e734 * ((0.5f * (_e737 - 0.5f)) + (0.16f * (_e747 - 0.5f))))), _e684);
phi_5960_ = mix(_e729, (((_e725 * 0.6f) * _e734) * sign(_e727)), _e684);
}
let _e760 = phi_5966_;
let _e762 = phi_5960_;
let _e766 = (1f / sqrt((1f + (_e762 * _e762))));
let _e769 = (*p_12)[1u];
let _e770 = ((_e681 + (_e695 * _e760)) - _e769);
let _e771 = gbPx;
let _e773 = gbPx;
let _e775 = (_e770 * _e766);
let _e778 = (_e770 < 0f);
local_46 = max(_e651, smoothstep((-0.004f - _e771), (-0.004f + _e773), _e775));
if _e778 {
phi_5972_ = ((_e760 * _e760) * exp((_e770 * 45f)));
} else {
phi_5972_ = 0f;
}
let _e784 = phi_5972_;
local_45 = max(_e784, (_e649 * select(0f, 1f, _e778)));
phi_6048_ = _e635;
phi_6034_ = _e637;
phi_6027_ = _e639;
phi_6020_ = _e641;
phi_6013_ = _e643;
phi_6006_ = _e645;
phi_5999_ = _e647;
if (_e775 > -0.004f) {
phi_6048_ = _e762;
phi_6034_ = _e760;
phi_6027_ = _e695;
phi_6020_ = _e766;
phi_6013_ = _e770;
phi_6006_ = _e656;
phi_5999_ = _e655;
}
let _e790 = phi_6048_;
let _e792 = phi_6034_;
let _e794 = phi_6027_;
let _e796 = phi_6020_;
let _e798 = phi_6013_;
let _e800 = phi_6006_;
let _e802 = phi_5999_;
local_38 = _e790;
local_39 = _e792;
local_40 = _e794;
local_41 = _e796;
local_42 = _e798;
local_43 = _e800;
local_44 = _e802;
continue;
} else {
break;
}
continuing {
let _e1178 = local_38;
phi_5908_ = _e1178;
let _e1181 = local_39;
phi_5879_ = _e1181;
let _e1184 = local_40;
phi_5875_ = _e1184;
let _e1187 = local_41;
phi_5871_ = _e1187;
let _e1190 = local_42;
phi_5867_ = _e1190;
let _e1193 = local_43;
phi_5863_ = _e1193;
let _e1196 = local_44;
phi_5858_ = _e1196;
let _e1199 = local_45;
phi_5856_ = _e1199;
let _e1202 = local_46;
phi_5855_ = _e1202;
phi_5854_ = (_e653 + 1i);
}
}
let _e805 = local_9;
let _e807 = acc_2;
acc_2 = (_e807 * (1f - _e805));
let _e810 = local_10;
let _e812 = (*p_12);
param_117 = (_e812 * 14f);
let _e814 = noise_f((&param_117));
let _e816 = (_e613 + ((0.55f * _e810) * _e814));
let _e818 = local_11;
phi_5931_ = _e614;
phi_5926_ = _e816;
if (_e818 >= 0f) {
let _e821 = local_12;
if (_e821 < 0.5f) {
phi_5861_ = 2i;
} else {
let _e824 = local_13;
if (_e824 < 1.5f) {
phi_5860_ = 1i;
} else {
let _e827 = local_14;
if (_e827 < 2.5f) {
phi_5859_ = 3i;
} else {
let _e830 = local_15;
phi_5859_ = select(0i, 1i, (_e830 < 3.5f));
}
let _e834 = phi_5859_;
phi_5860_ = _e834;
}
let _e836 = phi_5860_;
phi_5861_ = _e836;
}
let _e838 = phi_5861_;
param_118 = _e838;
let _e839 = gbOf_f((&param_118));
let _e841 = local_16;
let _e845 = given.uOwn[2i];
let _e850 = (mix(0.0075f, 0.0155f, _e841) * exp2((_e845 * select(0.7f, 1.8f, (_e845 > 0f)))));
let _e852 = local_17;
let _e855 = local_18;
param_119 = (-(_e852) * _e855);
let _e857 = gbIn_f((&param_119));
let _e859 = local_19;
let _e862 = local_20;
let _e865 = local_21;
let _e866 = max(_e865, 0f);
let _e873 = local_22;
let _e875 = ((_e873 - (((0.65f * _e859) * _e862) * (1f - exp((_e866 * -2.5f))))) / _e850);
let _e877 = max(floor(_e875), 0f);
let _e878 = (_e875 - _e877);
if (_e878 < 0.5f) {
phi_5882_ = _e877;
} else {
phi_5882_ = (_e877 + 1f);
}
let _e882 = phi_5882_;
let _e888 = local_23;
let _e892 = (*p_12);
param_120 = (_e892 * 6f);
let _e894 = noise_f((&param_120));
let _e897 = mix(_e816, (((1.1f * exp((-(_e866) / (_e850 * 2.2f)))) * (0.08f + (0.92f * _e888))) * (0.4f + _e894)), _e857);
let _e900 = (*p_12)[0u];
let _e902 = local_24;
let _e909 = local_25;
param_121 = vec2<f32>(((_e900 * mix(6f, 3.5f, _e902)) + (_e882 * 3.7f)), ((_e882 * 1.3f) + (_e909 * 9f)));
let _e913 = noise_f((&param_121));
if (_e882 < 0.5f) {
phi_5899_ = 1.3f;
} else {
let _e920 = local_26;
phi_5899_ = clamp(((((_e913 * 2f) - 0.4f) - (0.065f * _e882)) + (0.4f * _e920)), 0f, 1f);
}
let _e925 = phi_5899_;
let _e928 = min(abs(_e878), (1f - _e878));
let _e931 = local_27;
let _e934 = local_28;
param_122 = (((_e928 * _e850) * _e931) - ((mix(0.0009f, 0.0018f, _e934) * _e925) * (1f + (3.5f * max(_e845, 0f)))));
let _e942 = gbIn_f((&param_122));
let _e944 = (_e942 * smoothstep(0.02f, 0.2f, _e925));
let _e945 = gbHol;
phi_5920_ = _e944;
if (_e945 > 0f) {
let _e947 = (*p_12)[0u];
let _e958 = local_29;
param_123 = (((length(vec2<f32>((fract(((_e947 / _e850) + (0.5f * (_e882 - (floor((_e882 / 2f)) * 2f))))) - 0.5f), (_e928 * _e958))) - 0.1f) - (0.2f * _e925)) * _e850);
let _e966 = gbIn_f((&param_123));
let _e967 = gbHol;
phi_5920_ = mix(_e944, _e966, _e967);
}
let _e970 = phi_5920_;
let _e972 = local_30;
let _e974 = local_31;
let _e977 = local_32;
let _e979 = gbLamp;
let _e980 = (*p_12);
let _e981 = (_e979 - _e980);
let _e986 = dot(vec2<f32>(_e977, (_e972 * _e974)), (_e981 / vec2((length(_e981) + 0.001f))));
let _e988 = (1f - (_e986 * _e986));
let _e989 = (*p_12)[0u];
let _e991 = mc[0u];
let _e992 = (_e989 - _e991);
let _e1004 = given.uEnergy;
let _e1008 = (*p_12)[0u];
param_124 = clamp((0.5f + (_e1008 * 0.5555556f)), 0f, 1f);
let _e1012 = band_f((&param_124));
let _e1017 = local_33;
let _e1022 = acc_2;
param_125 = _e838;
param_126 = _e839;
let _e1032 = gbAlloy_f((&param_125), (&param_126));
param_127 = (((((_e615 + (0.4f * exp(((_e992 * -3.2f) * (_e992 * 3.2f))))) * (0.35f + ((0.85f * _e988) * _e988))) + (((_e839 * (0.4f + (0.7f * _e1004))) * (0.25f + (0.75f * _e1012))) * (0.2f + (0.8f * _e1017)))) * (0.6f + (0.7f * _e532))) * (0.3f + (0.8f * exp((_e882 * -0.085f)))));
param_128 = _e1032;
let _e1033 = gbGold_f((&param_127), (&param_128));
acc_2 = mix(_e1022, vec4<f32>(_e1033.x, _e1033.y, _e1033.z, 1f), vec4(_e970));
let _e1040 = (*p_12)[0u];
let _e1041 = mc[0u];
let _e1044 = local_34;
let _e1047 = ((_e1040 - _e1041) / (0.1f + (0.2f * _e1044)));
let _e1048 = (_e850 * 5f);
let _e1049 = (*p_12)[0u];
let _e1053 = vec2<f32>(((_e1049 / _e1048) + (0.37f * _e877)), _e877);
cg = _e1053;
let _e1056 = local_35;
param_129 = (floor(_e1053) + vec2((_e1056 * 17f)));
let _e1060 = hash21_f((&param_129));
let _e1062 = local_36;
let _e1063 = (_e1062 > _e850);
phi_4708_ = _e1063;
if _e1063 {
phi_4708_ = (_e1060 > (0.5f + ((0.5f * _e1047) * _e1047)));
}
let _e1069 = phi_4708_;
if _e1069 {
let _e1071 = cg[0u];
f_2 = vec2<f32>(((fract(_e1071) - 0.5f) * _e1048), ((_e878 - 0.5f) * _e850));
let _e1079 = f_2[0u];
let _e1086 = (abs(_e1079) - (_e1048 * (0.16f + (0.3f * fract((_e1060 * 9.1f))))));
let _e1088 = f_2[1u];
let _e1098 = acc_2;
let _e1101 = gbLamp[0u];
let _e1104 = f_2[0u];
let _e1108 = given.uHigh;
let _e1115 = given.uKeys;
param_130 = ((((0.5f * _e1060) + (0.8f * _e1101)) + (5f * _e1104)) + (0.35f * _e1108));
param_131 = ((0.25f + fract((_e1060 * 5.3f))) + (0.5f * _e1115));
let _e1118 = gbShell_f((&param_130), (&param_131));
param_132 = max(_e1086, (abs(_e1088) - ((_e850 * 0.22f) * sqrt(clamp((-(_e1086) / _e850), 0f, 1f)))));
let _e1123 = gbIn_f((&param_132));
acc_2 = mix(_e1098, vec4<f32>(_e1118.x, _e1118.y, _e1118.z, 1f), vec4(_e1123));
}
phi_5931_ = mix(_e614, (0.3f * _e897), _e857);
phi_5926_ = _e897;
}
let _e1127 = phi_5931_;
let _e1129 = phi_5926_;
let _e1132 = gbNow;
let _e1138 = (*p_12);
param_133 = _e1138;
param_134 = vec2<f32>(((0.5f * smoothstep(0.3f, 0.8f, _e528)) + (0.02f * sin((_e1132 * 0.05f)))), 0.24f);
let _e1139 = gbLacquer_f((&param_133), (&param_134));
let _e1140 = (*p_12);
param_135 = _e1140;
param_136 = _e1129;
param_137 = _e1127;
param_138 = _e615;
param_139 = _e612;
let _e1141 = gbPowder_f((&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
let _e1142 = gbPale;
phi_5942_ = _e1141;
if (_e1142 > 0f) {
let _e1147 = gbPale;
phi_5942_ = (_e1141 + (((vec3<f32>(0.07f, 0.035f, 0.01f) * clamp(_e1129, 0f, 1f)) * _e1129) * _e1147));
}
let _e1151 = phi_5942_;
let _e1156 = gbPale;
let _e1161 = acc_2[3u];
let _e1164 = acc_2;
let _e1167 = acc_2[3u];
let _e1169 = local_37;
param_140 = (((_e1139 + ((((vec3<f32>(0.075f, 0.037f, 0.01f) * clamp(_e1129, 0f, 1f)) * _e1129) * _e615) * (1f - _e1156))) * (1f - _e1161)) + _e1164.xyz);
param_141 = (_e1151 * (1f - (_e1167 * (0.32f + (0.48f * _e1169)))));
let _e1175 = gbDust_f((&param_140), (&param_141));
return _e1175;
}
fn gbShine_f(S: ptr<function, GbLine>, p_13: ptr<function, vec2<f32>>, l_5: ptr<function, f32>, alloy: ptr<function, vec3<f32>>, run: ptr<function, f32>) -> f32 {
var param_142: i32;
var param_143: i32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
let _e479 = (*S).k;
param_142 = _e479;
let _e480 = gbOf_f((&param_142));
let _e481 = (*S).k;
param_143 = _e481;
param_144 = _e480;
let _e482 = gbAlloy_f((&param_143), (&param_144));
(*alloy) = _e482;
let _e483 = gbLamp;
let _e484 = (*p_13);
let _e485 = (_e483 - _e484);
let _e489 = (_e485 / vec2((length(_e485) + 0.001f)));
let _e491 = (*S).T;
let _e493 = (*S).T;
let _e496 = (1f - (dot(_e491, _e489) * dot(_e493, _e489)));
let _e498 = given.uEnergy;
let _e502 = (1.2f * _e480);
param_145 = (_e502 + 0.1f);
param_146 = (_e502 - 0.5f);
let _e507 = (*S).u[1u];
param_147 = _e507;
let _e508 = gbDn_f((&param_145), (&param_146), (&param_147));
(*run) = ((_e480 * (0.4f + (0.6f * _e498))) * _e508);
let _e510 = (*l_5);
let _e515 = (*run);
return ((_e510 * (0.4f + ((0.8f * _e496) * _e496))) + (0.85f * _e515));
}
fn gbBend_f(p_14: ptr<function, vec2<f32>>, A: ptr<function, vec2<f32>>, B: ptr<function, vec2<f32>>, C: ptr<function, vec2<f32>>, far: ptr<function, f32>, T: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var g: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var phi_5793_: f32;
let _e486 = (*p_14);
let _e487 = (*A);
(*A) = (_e487 - _e486);
let _e489 = (*p_14);
let _e490 = (*B);
(*B) = (_e490 - _e489);
let _e492 = (*p_14);
let _e493 = (*C);
(*C) = (_e493 - _e492);
let _e495 = (*A);
param_148 = _e495;
let _e496 = (*C);
param_149 = _e496;
let _e497 = gbX_f((&param_148), (&param_149));
let _e498 = (*B);
param_150 = _e498;
let _e499 = (*A);
param_151 = _e499;
let _e500 = gbX_f((&param_150), (&param_151));
let _e501 = (2f * _e500);
let _e502 = (*C);
param_152 = _e502;
let _e503 = (*B);
param_153 = _e503;
let _e504 = gbX_f((&param_152), (&param_153));
let _e505 = (2f * _e504);
let _e508 = ((_e501 * _e505) - (_e497 * _e497));
let _e509 = (*C);
let _e510 = (*B);
let _e511 = (_e509 - _e510);
let _e512 = (*B);
let _e513 = (*A);
let _e514 = (_e512 - _e513);
let _e515 = (*C);
let _e516 = (*A);
let _e517 = (_e515 - _e516);
let _e523 = ((((_e511 * _e501) + (_e514 * _e505)) + (_e517 * _e497)) * 2f);
g = _e523;
let _e525 = (dot(_e523, _e523) + 0.000000000001f);
(*T) = vec2<f32>(0f, 1f);
let _e527 = (*far);
let _e528 = (*far);
if ((_e508 * _e508) > (((_e527 * _e528) * 3f) * _e525)) {
return vec2<f32>(9f, 0f);
}
let _e533 = (*A);
let _e535 = g[1u];
let _e537 = g[0u];
let _e543 = (_e533 + ((vec2<f32>(_e535, -(_e537)) * _e508) / vec2(_e525)));
let _e546 = (((2f * _e497) + _e501) + _e505);
param_154 = _e543;
param_155 = _e517;
let _e547 = gbX_f((&param_154), (&param_155));
param_156 = _e514;
param_157 = _e543;
let _e548 = gbX_f((&param_156), (&param_157));
if (_e546 < 0f) {
phi_5793_ = min(_e546, -0.000001f);
} else {
phi_5793_ = max(_e546, 0.000001f);
}
let _e555 = phi_5793_;
let _e557 = clamp(((_e547 + (2f * _e548)) / _e555), 0f, 1f);
let _e558 = (*A);
let _e559 = (*B);
let _e560 = vec2(_e557);
let _e562 = (*B);
let _e563 = (*C);
let _e565 = mix(mix(_e558, _e559, _e560), mix(_e562, _e563, _e560), _e560);
(*T) = normalize((mix(_e514, _e511, _e560) + vec2<f32>(0.000001f, 0.000001f)));
let _e570 = (*T);
param_158 = _e570;
param_159 = _e565;
let _e571 = gbX_f((&param_158), (&param_159));
return vec2<f32>((length(_e565) * select(-1f, 1f, (_e571 > 0f))), _e557);
}
fn gbTry_f(S_1: ptr<function, GbLine>, p_15: ptr<function, vec2<f32>>, seed_1: ptr<function, f32>, A_1: ptr<function, vec2<f32>>, B_1: ptr<function, vec2<f32>>, C_1: ptr<function, vec2<f32>>, w_1: ptr<function, f32>, k_2: ptr<function, i32>, open: ptr<function, bool>, reach: ptr<function, f32>) {
var u: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: vec2<f32>;
var phi_2008_: bool;
var phi_2082_: bool;
var phi_2088_: bool;
var phi_5794_: f32;
let _e486 = (*reach);
let _e487 = (_e486 > 0.03f);
let _e490 = given.uOwn[3i];
if (_e490 < 0f) {
let _e493 = (*seed_1);
let _e499 = (1f - smoothstep(0f, 0.25f, (((-1.6f * _e490) * fract((_e493 * 0.618f))) - 0.3f)));
let _e500 = (*A_1);
let _e501 = (*C_1);
let _e502 = vec2(_e499);
(*C_1) = mix(_e500, _e501, _e502);
let _e504 = (*A_1);
let _e505 = (*B_1);
(*B_1) = mix(_e504, _e505, _e502);
if (_e499 < 0.02f) {
return;
}
}
let _e510 = given.uOwn[1i];
if (_e510 != 0f) {
let _e514 = max(_e510, 0f);
let _e515 = (*A_1);
let _e516 = (*C_1);
let _e518 = (*seed_1);
let _e524 = (*A_1);
let _e526 = (*C_1)[0u];
let _e528 = (*A_1)[0u];
let _e533 = (_e524 + vec2<f32>(((0.22f * (_e526 - _e528)) - 0.06f), (distance(_e515, _e516) * (0.75f + (0.35f * fract((_e518 * 0.382f)))))));
let _e534 = (*B_1);
let _e535 = (*A_1);
let _e539 = vec2(max(-(_e510), 0f));
(*B_1) = mix(_e534, (((_e535 + _e533) * 0.5f) + vec2<f32>(0.03f, 0f)), _e539);
let _e541 = (*C_1);
(*C_1) = mix(_e541, _e533, _e539);
let _e544 = (*B_1);
(*B_1) = (_e544 + (vec2<f32>(-0.16f, 0.1f) * _e514));
let _e546 = (*seed_1);
let _e553 = (*C_1);
(*C_1) = (_e553 + (vec2<f32>((-0.3f - (0.2f * fract((_e546 * 0.755f)))), -0.2f) * _e514));
}
let _e555 = !(_e487);
phi_2008_ = _e555;
if _e555 {
let _e558 = given.uOwn[2i];
phi_2008_ = (_e558 != 0f);
}
let _e561 = phi_2008_;
if _e561 {
let _e564 = given.uOwn[2i];
let _e568 = exp2((_e564 * select(1.5f, 1.9f, (_e564 > 0f))));
let _e569 = (*w_1);
(*w_1) = (_e569 * _e568);
let _e572 = (*reach);
(*reach) = (_e572 * max(_e568, 1f));
}
let _e574 = gbSway;
let _e575 = (*seed_1);
let _e580 = given.uLow;
let _e582 = (*seed_1);
let _e589 = (vec2<f32>(-1f, -0.5f) * (dot(_e574, fract((vec4<f32>(0.618f, 0.382f, 0.755f, 0.57f) * _e575))) + ((0.06f * _e580) * (0.6f + (0.4f * fract((_e582 * 0.618f)))))));
let _e590 = (*C_1);
(*C_1) = (_e590 + _e589);
let _e593 = (*B_1);
(*B_1) = (_e593 + (_e589 * 0.35f));
let _e595 = (*p_15);
param_160 = _e595;
let _e596 = (*A_1);
param_161 = _e596;
let _e597 = (*B_1);
param_162 = _e597;
let _e598 = (*C_1);
param_163 = _e598;
let _e599 = (*reach);
param_164 = _e599;
let _e600 = gbBend_f((&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165));
let _e601 = param_165;
u = _e600;
let _e602 = (*A_1);
let _e603 = (*C_1);
let _e605 = (1.1f * distance(_e602, _e603));
phi_2082_ = _e487;
if _e487 {
let _e607 = u[1u];
phi_2082_ = (_e607 >= 1f);
}
let _e610 = phi_2082_;
phi_2088_ = _e610;
if _e610 {
let _e612 = u[0u];
phi_2088_ = (_e612 < 5f);
}
let _e615 = phi_2088_;
if _e615 {
let _e616 = (*p_15);
let _e617 = (*C_1);
param_166 = _e601;
param_167 = (_e616 - _e617);
let _e619 = gbX_f((&param_166), (&param_167));
let _e620 = (*p_15);
let _e621 = (*C_1);
u = vec2<f32>(_e619, (1f + (dot((_e620 - _e621), _e601) / _e605)));
}
let _e628 = u[1u];
if (_e628 > 1.1f) {
return;
}
if _e487 {
let _e632 = (*S_1).u[0u];
let _e634 = (*reach);
phi_5794_ = min(abs(_e632), _e634);
} else {
let _e636 = (*w_1);
let _e637 = u[1u];
let _e642 = u[1u];
let _e643 = u[1u];
let _e649 = u[1u];
phi_5794_ = ((((_e636 * (0.45f + (0.65f * smoothstep(0f, 0.45f, _e637)))) * sqrt(max((1f - (_e642 * _e643)), 0f))) * (1f - (0.35f * _e649))) + 0.0008f);
}
let _e655 = phi_5794_;
let _e657 = u[0u];
if (abs(_e657) < (_e655 + select(0.0035f, 0f, _e487))) {
let _e662 = u;
let _e663 = (*seed_1);
let _e664 = (*k_2);
let _e665 = (*open);
(*S_1) = GbLine(_e662, _e601, _e605, _e655, _e663, _e664, _e665);
}
return;
}
fn gbGrass_f(p_16: ptr<function, vec2<f32>>) -> vec3<f32> {
var o: vec2<f32>;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var acc_3: vec4<f32>;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var G: GbLine;
var F: GbLine;
var R: GbLine;
var param_181: GbLine;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: i32;
var param_189: bool;
var param_190: f32;
var param_191: GbLine;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: i32;
var param_199: bool;
var param_200: f32;
var param_201: GbLine;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: i32;
var param_209: bool;
var param_210: f32;
var param_211: GbLine;
var param_212: vec2<f32>;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: i32;
var param_219: bool;
var param_220: f32;
var param_221: GbLine;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: i32;
var param_229: bool;
var param_230: f32;
var param_231: GbLine;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: i32;
var param_239: bool;
var param_240: f32;
var param_241: GbLine;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var param_247: f32;
var param_248: i32;
var param_249: bool;
var param_250: f32;
var param_251: GbLine;
var param_252: vec2<f32>;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: i32;
var param_259: bool;
var param_260: f32;
var param_261: GbLine;
var param_262: vec2<f32>;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: i32;
var param_269: bool;
var param_270: f32;
var param_271: GbLine;
var param_272: vec2<f32>;
var param_273: f32;
var param_274: vec2<f32>;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: i32;
var param_279: bool;
var param_280: f32;
var param_281: GbLine;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: i32;
var param_289: bool;
var param_290: f32;
var param_291: GbLine;
var param_292: vec2<f32>;
var param_293: f32;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: f32;
var param_298: i32;
var param_299: bool;
var param_300: f32;
var param_301: GbLine;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: vec2<f32>;
var param_305: vec2<f32>;
var param_306: vec2<f32>;
var param_307: f32;
var param_308: i32;
var param_309: bool;
var param_310: f32;
var param_311: GbLine;
var param_312: vec2<f32>;
var param_313: f32;
var param_314: vec2<f32>;
var param_315: vec2<f32>;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: i32;
var param_319: bool;
var param_320: f32;
var param_321: GbLine;
var param_322: vec2<f32>;
var param_323: f32;
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: f32;
var param_328: i32;
var param_329: bool;
var param_330: f32;
var param_331: GbLine;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: f32;
var param_338: i32;
var param_339: bool;
var param_340: f32;
var param_341: GbLine;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: i32;
var param_349: bool;
var param_350: f32;
var param_351: GbLine;
var param_352: vec2<f32>;
var param_353: f32;
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec2<f32>;
var param_357: f32;
var param_358: i32;
var param_359: bool;
var param_360: f32;
var param_361: GbLine;
var param_362: vec2<f32>;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: vec2<f32>;
var param_367: f32;
var param_368: i32;
var param_369: bool;
var param_370: f32;
var param_371: vec2<f32>;
var param_372: f32;
var param_373: vec4<f32>;
var param_374: vec2<f32>;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: f32;
var param_378: GbLine;
var param_379: vec2<f32>;
var param_380: f32;
var param_381: vec3<f32>;
var param_382: f32;
var param_383: f32;
var param_384: vec3<f32>;
var param_385: vec4<f32>;
var param_386: f32;
var param_387: f32;
var param_388: vec3<f32>;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: f32;
var param_398: f32;
var param_399: f32;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: f32;
var param_404: f32;
var param_405: f32;
var param_406: vec3<f32>;
var param_407: GbLine;
var param_408: vec2<f32>;
var param_409: f32;
var param_410: vec3<f32>;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: vec3<f32>;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var param_418: f32;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var dq: vec2<f32>;
var param_425: f32;
var param_426: f32;
var param_427: vec4<f32>;
var param_428: f32;
var param_429: f32;
var param_430: vec3<f32>;
var param_431: GbLine;
var param_432: vec2<f32>;
var param_433: f32;
var param_434: vec3<f32>;
var param_435: f32;
var param_436: f32;
var param_437: vec3<f32>;
var param_438: vec4<f32>;
var param_439: f32;
var param_440: f32;
var param_441: vec3<f32>;
var param_442: f32;
var param_443: f32;
var param_444: f32;
var param_445: f32;
var f_3: vec2<f32>;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: f32;
var param_453: f32;
var param_454: f32;
var param_455: vec3<f32>;
var param_456: f32;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: vec4<f32>;
var param_461: f32;
var param_462: f32;
var param_463: vec3<f32>;
var param_464: vec2<f32>;
var param_465: vec2<f32>;
var param_466: vec2<f32>;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: vec3<f32>;
var param_471: vec3<f32>;
var param_472: vec3<f32>;
var phi_5798_: f32;
var phi_3030_: bool;
var phi_3480_: bool;
var phi_5838_: f32;
var phi_5832_: f32;
var phi_5837_: f32;
var phi_5831_: f32;
var phi_5829_: vec3<f32>;
var phi_5848_: f32;
var phi_5844_: f32;
var phi_5847_: f32;
var phi_5843_: f32;
var phi_5846_: f32;
var phi_5842_: f32;
let _e782 = given.uRes[0u];
let _e786 = given.uRes[1u];
let _e787 = ((0.5f * _e782) / _e786);
let _e790 = (*p_16);
o = _e790;
let _e792 = (*p_16)[0u];
(*p_16)[0u] = (_e792 - (clamp(_e787, 0.34f, 0.95f) - 0.89f));
let _e794 = (*p_16);
param_168 = _e794;
let _e795 = gbLight_f((&param_168));
let _e796 = (*p_16);
param_169 = _e796;
let _e797 = gbGrain_f((&param_169));
acc_3 = vec4<f32>(0f, 0f, 0f, 0f);
let _e798 = (*p_16)[0u];
let _e804 = (*p_16)[0u];
let _e810 = (*p_16)[1u];
let _e811 = (((-0.335f + (0.1f * sin(((_e798 * 2.1f) + 0.4f)))) + (0.02f * sin((_e804 * 5.3f)))) - _e810);
if (_e811 > 0f) {
phi_5798_ = (0.95f * exp((_e811 * -7.5f)));
} else {
phi_5798_ = 0f;
}
let _e818 = phi_5798_;
param_170 = -(_e811);
let _e820 = gbIn_f((&param_170));
let _e821 = (_e818 * _e820);
let _e823 = (*p_16);
let _e826 = (*p_16);
let _e828 = dot((_e826 - vec2<f32>(-0.1f, -0.05f)), vec2<f32>(-0.36f, 0.93f));
let _e829 = (*p_16);
param_171 = ((_e829 * vec2<f32>(2.3f, 3.1f)) + vec2<f32>(4f, 4f));
let _e832 = noise_f((&param_171));
let _e842 = ((exp(((-(_e828) * _e828) * 30f)) * smoothstep(-0.95f, 0.7f, dot((_e823 - vec2<f32>(-0.1f, -0.05f)), vec2<f32>(0.93f, 0.36f)))) * (0.25f + ((0.9f * _e832) * _e832)));
let _e848 = given.uTexture;
let _e852 = (*p_16);
param_172 = _e852;
param_173 = (_e821 + (0.4f * _e842));
param_174 = (((0.5f * _e821) + (0.2f * _e842)) + ((0.12f * _e848) * _e842));
gbCloud_f((&param_172), (&param_173), (&param_174));
let _e853 = param_173;
let _e854 = param_174;
let _e855 = gbNow;
let _e860 = gbNow;
let _e866 = (*p_16);
param_175 = _e866;
let _e868 = o[0u];
param_176 = _e868;
param_177 = vec2<f32>((-0.16f + (0.2f * sin((_e855 * 0.043f)))), (0.08f + (0.1f * cos((_e860 * 0.057f)))));
param_178 = _e853;
param_179 = _e854;
param_180 = _e795;
let _e869 = gbSound_f((&param_175), (&param_176), (&param_177), (&param_178), (&param_179), (&param_180));
let _e870 = param_178;
let _e871 = param_179;
let _e872 = param_180;
let _e873 = gbNow;
gbSway = (sin(((vec4<f32>(0.31f, 0.23f, 0.17f, 0.27f) * _e873) + vec4<f32>(0f, 1.9f, 3.1f, 4.7f))) * 0.012f);
G = GbLine(vec2<f32>(9f, 0f), vec2<f32>(0f, 1f), 1f, 1f, 0f, 0i, false);
F = GbLine(vec2<f32>(9f, 0f), vec2<f32>(0f, 1f), 1f, 1f, 0f, 0i, false);
R = GbLine(vec2<f32>(9f, 0f), vec2<f32>(0f, 1f), 1f, 1f, 0f, 0i, false);
param_181 = GbLine(vec2<f32>(9f, 0f), vec2<f32>(0f, 1f), 1f, 1f, 0f, 0i, false);
let _e878 = (*p_16);
param_182 = _e878;
param_183 = 3f;
param_184 = vec2<f32>(0.8f, -0.62f);
param_185 = vec2<f32>(0.88f, 0.2f);
param_186 = vec2<f32>(1.02f, 0.28f);
param_187 = 0.011f;
param_188 = 0i;
param_189 = false;
param_190 = 0.016f;
gbTry_f((&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188), (&param_189), (&param_190));
let _e879 = param_181;
G = _e879;
param_191 = _e879;
let _e880 = (*p_16);
param_192 = _e880;
param_193 = 4f;
param_194 = vec2<f32>(0.66f, -0.62f);
param_195 = vec2<f32>(0.71f, 0.6f);
param_196 = vec2<f32>(0.3f, 0.445f);
param_197 = 0.011f;
param_198 = 2i;
param_199 = true;
param_200 = 0.016f;
gbTry_f((&param_191), (&param_192), (&param_193), (&param_194), (&param_195), (&param_196), (&param_197), (&param_198), (&param_199), (&param_200));
let _e881 = param_191;
G = _e881;
param_201 = _e881;
let _e882 = (*p_16);
param_202 = _e882;
param_203 = 5f;
param_204 = vec2<f32>(0.62f, -0.62f);
param_205 = vec2<f32>(0.48f, 0.28f);
param_206 = vec2<f32>(-0.26f, 0.2f);
param_207 = 0.0125f;
param_208 = 0i;
param_209 = false;
param_210 = 0.018f;
gbTry_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
let _e883 = param_201;
G = _e883;
param_211 = _e883;
let _e884 = (*p_16);
param_212 = _e884;
param_213 = 6f;
param_214 = vec2<f32>(0.58f, -0.62f);
param_215 = vec2<f32>(0.66f, 0.08f);
param_216 = vec2<f32>(0.9f, -0.03f);
param_217 = 0.011f;
param_218 = 2i;
param_219 = false;
param_220 = 0.016f;
gbTry_f((&param_211), (&param_212), (&param_213), (&param_214), (&param_215), (&param_216), (&param_217), (&param_218), (&param_219), (&param_220));
let _e885 = param_211;
G = _e885;
param_221 = _e885;
let _e886 = (*p_16);
param_222 = _e886;
param_223 = 7f;
param_224 = vec2<f32>(0.54f, -0.62f);
param_225 = vec2<f32>(0.28f, 0.02f);
param_226 = vec2<f32>(-0.44f, -0.12f);
param_227 = 0.013f;
param_228 = 0i;
param_229 = true;
param_230 = 0.018f;
gbTry_f((&param_221), (&param_222), (&param_223), (&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229), (&param_230));
let _e887 = param_221;
G = _e887;
param_231 = _e887;
let _e888 = (*p_16);
param_232 = _e888;
param_233 = 8f;
param_234 = vec2<f32>(0.78f, -0.62f);
param_235 = vec2<f32>(0.84f, 0f);
param_236 = vec2<f32>(0.5f, 0.11f);
param_237 = 0.01f;
param_238 = 1i;
param_239 = true;
param_240 = 0.016f;
gbTry_f((&param_231), (&param_232), (&param_233), (&param_234), (&param_235), (&param_236), (&param_237), (&param_238), (&param_239), (&param_240));
let _e889 = param_231;
G = _e889;
param_241 = _e889;
let _e890 = (*p_16);
param_242 = _e890;
param_243 = 9f;
param_244 = vec2<f32>(0.66f, -0.62f);
param_245 = vec2<f32>(0.58f, 0.14f);
param_246 = vec2<f32>(0.12f, -0.05f);
param_247 = 0.0145f;
param_248 = 0i;
param_249 = false;
param_250 = 0.019f;
gbTry_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245), (&param_246), (&param_247), (&param_248), (&param_249), (&param_250));
let _e891 = param_241;
G = _e891;
param_251 = _e891;
let _e892 = (*p_16);
param_252 = _e892;
param_253 = 10f;
param_254 = vec2<f32>(0.5f, -0.62f);
param_255 = vec2<f32>(0.4f, -0.2f);
param_256 = vec2<f32>(0f, -0.3f);
param_257 = 0.011f;
param_258 = 2i;
param_259 = false;
param_260 = 0.016f;
gbTry_f((&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258), (&param_259), (&param_260));
let _e893 = param_251;
G = _e893;
param_261 = _e893;
let _e894 = (*p_16);
param_262 = _e894;
param_263 = 11f;
param_264 = vec2<f32>(0.42f, -0.62f);
param_265 = vec2<f32>(0.2f, -0.32f);
param_266 = vec2<f32>(-0.22f, -0.43f);
param_267 = 0.01f;
param_268 = 1i;
param_269 = true;
param_270 = 0.016f;
gbTry_f((&param_261), (&param_262), (&param_263), (&param_264), (&param_265), (&param_266), (&param_267), (&param_268), (&param_269), (&param_270));
let _e895 = param_261;
G = _e895;
let _e896 = F;
param_271 = _e896;
let _e897 = (*p_16);
param_272 = _e897;
param_273 = 12f;
param_274 = vec2<f32>(0.7f, -0.62f);
param_275 = vec2<f32>(0.74f, 0.6f);
param_276 = vec2<f32>(0.45f, 0.32f);
param_277 = 0f;
param_278 = 3i;
param_279 = false;
param_280 = 0.1f;
gbTry_f((&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276), (&param_277), (&param_278), (&param_279), (&param_280));
let _e898 = param_271;
F = _e898;
param_281 = _e898;
let _e899 = (*p_16);
param_282 = _e899;
param_283 = 13f;
param_284 = vec2<f32>(0.6f, -0.62f);
param_285 = vec2<f32>(0.46f, 0.44f);
param_286 = vec2<f32>(-0.06f, 0.32f);
param_287 = 0f;
param_288 = 3i;
param_289 = false;
param_290 = 0.1f;
gbTry_f((&param_281), (&param_282), (&param_283), (&param_284), (&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290));
let _e900 = param_281;
F = _e900;
param_291 = _e900;
let _e901 = (*p_16);
param_292 = _e901;
param_293 = 14f;
param_294 = vec2<f32>(0.52f, -0.62f);
param_295 = vec2<f32>(0.32f, 0.12f);
param_296 = vec2<f32>(-0.17f, 0.06f);
param_297 = 0f;
param_298 = 3i;
param_299 = false;
param_300 = 0.1f;
gbTry_f((&param_291), (&param_292), (&param_293), (&param_294), (&param_295), (&param_296), (&param_297), (&param_298), (&param_299), (&param_300));
let _e902 = param_291;
F = _e902;
let _e903 = R;
param_301 = _e903;
let _e904 = (*p_16);
param_302 = _e904;
param_303 = 15f;
param_304 = vec2<f32>(0.46f, -0.62f);
param_305 = vec2<f32>(0.1f, -0.2f);
param_306 = vec2<f32>(-0.54f, -0.25f);
param_307 = 0f;
param_308 = 1i;
param_309 = false;
param_310 = 0.06f;
gbTry_f((&param_301), (&param_302), (&param_303), (&param_304), (&param_305), (&param_306), (&param_307), (&param_308), (&param_309), (&param_310));
let _e905 = param_301;
R = _e905;
param_311 = _e905;
let _e906 = (*p_16);
param_312 = _e906;
param_313 = 16f;
param_314 = vec2<f32>(0.88f, -0.62f);
param_315 = vec2<f32>(0.98f, 0.1f);
param_316 = vec2<f32>(0.68f, 0.12f);
param_317 = 0f;
param_318 = 1i;
param_319 = false;
param_320 = 0.06f;
gbTry_f((&param_311), (&param_312), (&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318), (&param_319), (&param_320));
let _e907 = param_311;
R = _e907;
let _e910 = given.uOwn[3i];
if (_e910 > 0f) {
let _e912 = (*p_16)[0u];
let _e914 = (*p_16)[1u];
let _e918 = vec2<f32>((-0.16f - _e912), (_e914 + (0.5f * (1f - _e910))));
let _e919 = G;
param_321 = _e919;
param_322 = _e918;
param_323 = 17f;
param_324 = vec2<f32>(0.72f, -0.62f);
param_325 = vec2<f32>(0.66f, 0.34f);
param_326 = vec2<f32>(0.16f, 0.3f);
param_327 = 0.012f;
param_328 = 1i;
param_329 = false;
param_330 = 0.018f;
gbTry_f((&param_321), (&param_322), (&param_323), (&param_324), (&param_325), (&param_326), (&param_327), (&param_328), (&param_329), (&param_330));
let _e920 = param_321;
G = _e920;
param_331 = _e920;
param_332 = _e918;
param_333 = 18f;
param_334 = vec2<f32>(0.6f, -0.62f);
param_335 = vec2<f32>(0.6f, -0.02f);
param_336 = vec2<f32>(0.2f, -0.12f);
param_337 = 0.012f;
param_338 = 3i;
param_339 = false;
param_340 = 0.018f;
gbTry_f((&param_331), (&param_332), (&param_333), (&param_334), (&param_335), (&param_336), (&param_337), (&param_338), (&param_339), (&param_340));
let _e921 = param_331;
G = _e921;
param_341 = _e921;
param_342 = _e918;
param_343 = 19f;
param_344 = vec2<f32>(0.8f, -0.62f);
param_345 = vec2<f32>(0.86f, 0.3f);
param_346 = vec2<f32>(0.62f, 0.42f);
param_347 = 0.011f;
param_348 = 2i;
param_349 = true;
param_350 = 0.017f;
gbTry_f((&param_341), (&param_342), (&param_343), (&param_344), (&param_345), (&param_346), (&param_347), (&param_348), (&param_349), (&param_350));
let _e922 = param_341;
G = _e922;
param_351 = _e922;
param_352 = _e918;
param_353 = 20f;
param_354 = vec2<f32>(0.5f, -0.62f);
param_355 = vec2<f32>(0.4f, -0.2f);
param_356 = vec2<f32>(0.05f, -0.32f);
param_357 = 0.011f;
param_358 = 0i;
param_359 = false;
param_360 = 0.017f;
gbTry_f((&param_351), (&param_352), (&param_353), (&param_354), (&param_355), (&param_356), (&param_357), (&param_358), (&param_359), (&param_360));
let _e923 = param_351;
G = _e923;
let _e924 = F;
param_361 = _e924;
param_362 = _e918;
param_363 = 21f;
param_364 = vec2<f32>(0.66f, -0.62f);
param_365 = vec2<f32>(0.66f, 0.3f);
param_366 = vec2<f32>(0.3f, 0.16f);
param_367 = 0f;
param_368 = 3i;
param_369 = false;
param_370 = 0.1f;
gbTry_f((&param_361), (&param_362), (&param_363), (&param_364), (&param_365), (&param_366), (&param_367), (&param_368), (&param_369), (&param_370));
let _e925 = param_361;
F = _e925;
}
let _e928 = given.uOwn[6i];
if (_e928 != 0f) {
let _e930 = (*p_16);
let _e932 = max(-(_e928), 0f);
let _e938 = (_e930 + vec2<f32>((0.02f + (0.2f * _e932)), (-0.09f - (0.12f * _e932))));
param_371 = _e938;
param_372 = ((0.02f + (0.29f * max(_e928, 0f))) + (0.14f * _e932));
let _e944 = gbDisc_f((&param_371), (&param_372));
let _e945 = acc_3;
param_373 = _e945;
let _e946 = (*p_16);
param_374 = _e946;
param_375 = _e938;
param_376 = _e944;
param_377 = _e872;
gbMoonAt_f((&param_373), (&param_374), (&param_375), (&param_376), (&param_377));
let _e947 = param_373;
acc_3 = _e947;
}
let _e950 = F.u[0u];
let _e951 = (_e950 < 5f);
phi_3030_ = _e951;
if _e951 {
let _e952 = F.u[0u];
phi_3030_ = (abs(_e952) < 0.1f);
}
let _e956 = phi_3030_;
if _e956 {
let _e957 = F;
param_378 = _e957;
let _e958 = (*p_16);
param_379 = _e958;
param_380 = _e872;
let _e959 = gbShine_f((&param_378), (&param_379), (&param_380), (&param_381), (&param_382));
let _e960 = param_381;
let _e961 = param_382;
let _e962 = F.u[0u];
let _e963 = abs(_e962);
let _e964 = F.u[0u];
let _e966 = select(-1f, 1f, (_e964 > 0f));
let _e968 = F.len;
let _e969 = (_e968 * 0.62f);
let _e972 = F.u[1u];
let _e986 = F.u[1u];
let _e991 = (((((_e972 * _e968) - ((2.35f - (0.35f * _e966)) * _e963)) + (((9f - (2.5f * _e966)) * _e963) * _e963)) + (0.005f * _e966)) + (0.0012f * sin(((_e963 * 120f) + (_e986 * 50f)))));
let _e994 = ((_e991 - _e969) / (_e968 - _e969));
let _e995 = F.u[1u];
if (_e995 < 1f) {
param_383 = (_e959 * (0.6f + (0.8f * _e797)));
param_384 = _e960;
let _e1001 = gbGold_f((&param_383), (&param_384));
let _e1002 = acc_3;
param_385 = _e1002;
param_386 = (_e963 - 0.0015f);
param_387 = 0.003f;
param_388 = _e1001;
gbLay_f((&param_385), (&param_386), (&param_387), (&param_388));
let _e1003 = param_385;
acc_3 = _e1003;
}
if (_e994 > 0f) {
let _e1005 = (_e991 * 80f);
let _e1008 = F.seed;
param_389 = ((floor(_e1005) + (_e1008 * 13f)) + (_e966 * 3f));
let _e1013 = hash11_f((&param_389));
param_390 = 1.1f;
param_391 = 0.8f;
param_392 = _e994;
let _e1027 = gbDn_f((&param_390), (&param_391), (&param_392));
let _e1033 = abs(((fract(_e1005) - 0.35f) - (0.3f * _e1013)));
let _e1037 = (_e963 / max(((((0.02f + (0.06f * sin((3.1415927f * clamp(((_e994 * 0.75f) + 0.12f), 0f, 1f))))) * (0.5f + (0.65f * _e1013))) * (1f + (0.22f * _e966))) * _e1027), 0.001f));
param_393 = 0.42f;
param_394 = 0.12f;
param_395 = abs((fract(((_e963 * 150f) + (_e1013 * 7f))) - 0.5f));
let _e1046 = gbDn_f((&param_393), (&param_394), (&param_395));
let _e1050 = gbPx;
let _e1052 = gbPx;
param_396 = (_e1050 * 1.2f);
param_397 = (_e1052 * -0.6f);
param_398 = ((_e1033 * 0.005375f) - ((0.0015f * (1.1f - _e1037)) * (0.45f + (0.75f * _e1046))));
let _e1056 = gbDn_f((&param_396), (&param_397), (&param_398));
param_399 = 1f;
param_400 = 0.8f;
param_401 = _e1037;
let _e1057 = gbDn_f((&param_399), (&param_400), (&param_401));
param_402 = 1.04f;
param_403 = 0.99f;
let _e1059 = F.u[1u];
param_404 = _e1059;
let _e1060 = gbDn_f((&param_402), (&param_403), (&param_404));
let _e1062 = acc_3;
param_405 = (((_e959 + (0.6f * _e961)) * (0.5f + (0.8f * _e797))) * (1.2f - (0.5f * _e1037)));
param_406 = _e960;
let _e1071 = gbGold_f((&param_405), (&param_406));
acc_3 = mix(_e1062, vec4<f32>(_e1071.x, _e1071.y, _e1071.z, 1f), vec4(((_e1056 * _e1057) * _e1060)));
}
}
let _e1080 = G.u[0u];
let _e1083 = G.w;
phi_5837_ = _e871;
phi_5831_ = _e870;
if (abs(_e1080) < (_e1083 + 0.005f)) {
let _e1086 = G;
param_407 = _e1086;
let _e1087 = (*p_16);
param_408 = _e1087;
param_409 = _e872;
let _e1088 = gbShine_f((&param_407), (&param_408), (&param_409), (&param_410), (&param_411));
let _e1089 = param_410;
let _e1090 = param_411;
let _e1091 = G.u[0u];
let _e1092 = abs(_e1091);
let _e1093 = G.u[0u];
let _e1094 = G.w;
let _e1095 = (_e1093 / _e1094);
let _e1096 = G.w;
let _e1100 = ((_e1092 - _e1096) + (0.001f * (_e797 - 0.5f)));
param_412 = _e1100;
let _e1101 = gbIn_f((&param_412));
param_413 = ((_e1088 * (0.75f + (0.42f * _e1095))) * (0.72f + (0.56f * _e797)));
param_414 = _e1089;
let _e1108 = gbGold_f((&param_413), (&param_414));
let _e1109 = acc_3;
param_415 = (_e1100 - 0.0032f);
let _e1111 = gbIn_f((&param_415));
acc_3 = mix(_e1109, vec4<f32>(0f, 0f, 0f, 0f), vec4(_e1111));
let _e1115 = G.open;
if _e1115 {
let _e1122 = G.u[1u];
let _e1131 = acc_3;
let _e1132 = (_e1108 * 1.15f);
param_416 = min((abs((_e1100 + 0.0012f)) - 0.001f), (_e1092 - 0.0006f));
let _e1142 = gbIn_f((&param_416));
acc_3 = mix(_e1131, vec4<f32>(_e1132.x, _e1132.y, _e1132.z, 1f), vec4(_e1142));
phi_5838_ = mix(_e871, 0.45f, _e1101);
phi_5832_ = mix(_e870, ((0.1f + ((0.8f * clamp((0.5f + (0.5f * _e1095)), 0f, 1f)) * (0.4f + (0.6f * _e1122)))) + (0.4f * _e1090)), _e1101);
} else {
let _e1145 = gbPx;
let _e1147 = gbPx;
param_417 = (0.0011f + _e1145);
param_418 = (0.0011f - _e1147);
param_419 = _e1092;
let _e1149 = gbDn_f((&param_417), (&param_418), (&param_419));
param_420 = 0.95f;
param_421 = 0.6f;
let _e1152 = G.u[1u];
param_422 = _e1152;
let _e1153 = gbDn_f((&param_420), (&param_421), (&param_422));
let _e1155 = acc_3;
let _e1163 = gbHol;
acc_3 = mix(_e1155, vec4<f32>(_e1108.x, _e1108.y, _e1108.z, 1f), vec4(((_e1101 * (1f - (0.85f * (_e1149 * _e1153)))) * (1f - _e1163))));
let _e1168 = gbHol;
if (_e1168 > 0f) {
let _e1170 = acc_3;
let _e1171 = (_e1108 * 1.15f);
let _e1176 = gbHol;
param_423 = min((abs((_e1100 + 0.0012f)) - 0.001f), (_e1092 - 0.0006f));
let _e1182 = gbIn_f((&param_423));
acc_3 = mix(_e1170, vec4<f32>(_e1171.x, _e1171.y, _e1171.z, 1f), vec4((_e1176 * _e1182)));
}
let _e1186 = G.u[1u];
let _e1189 = G.seed;
let _e1191 = ((_e1186 * 7f) + (_e1189 * 0.37f));
let _e1193 = G.seed;
param_424 = (floor(_e1191) + (_e1193 * 5f));
let _e1196 = hash11_f((&param_424));
let _e1201 = G.len;
let _e1203 = G.u[0u];
let _e1206 = G.w;
let _e1210 = vec2<f32>((((fract(_e1191) - 0.5f) * 0.14285715f) * _e1201), abs((_e1203 + (select(-0.6f, 0.6f, (_e1196 < 0.15f)) * _e1206))));
dq = _e1210;
let _e1211 = (_e1196 < 0.3f);
phi_3480_ = _e1211;
if _e1211 {
let _e1212 = G.u[1u];
phi_3480_ = (_e1212 > 0.25f);
}
let _e1215 = phi_3480_;
if _e1215 {
let _e1223 = dq[0u];
let _e1228 = gbLamp[0u];
let _e1232 = given.uHigh;
let _e1238 = given.uKeys;
param_425 = ((((0.4f + (40f * _e1223)) + _e1196) + (0.8f * _e1228)) + (0.3f * _e1232));
param_426 = ((0.8f + (0.8f * _e872)) + (0.8f * _e1238));
let _e1241 = gbShell_f((&param_425), (&param_426));
let _e1242 = acc_3;
param_427 = _e1242;
param_428 = ((length(_e1210) - 0.0028f) - (0.003f * fract((_e1196 * 9f))));
param_429 = 0.0018f;
param_430 = _e1241;
gbLay_f((&param_427), (&param_428), (&param_429), (&param_430));
let _e1243 = param_427;
acc_3 = _e1243;
}
phi_5838_ = _e871;
phi_5832_ = _e870;
}
let _e1245 = phi_5838_;
let _e1247 = phi_5832_;
phi_5837_ = _e1245;
phi_5831_ = _e1247;
}
let _e1249 = phi_5837_;
let _e1251 = phi_5831_;
let _e1254 = R.u[0u];
phi_5846_ = _e1249;
phi_5842_ = _e1251;
if (abs(_e1254) < 0.06f) {
let _e1257 = R;
param_431 = _e1257;
let _e1258 = (*p_16);
param_432 = _e1258;
param_433 = _e872;
let _e1259 = gbShine_f((&param_431), (&param_432), (&param_433), (&param_434), (&param_435));
let _e1260 = param_434;
let _e1261 = R.u[0u];
let _e1262 = abs(_e1261);
let _e1263 = R.u[0u];
let _e1265 = select(-1f, 1f, (_e1263 > 0f));
let _e1268 = R.u[1u];
if (_e1268 < 1f) {
param_436 = (_e1259 * (0.6f + (0.8f * _e797)));
param_437 = _e1260;
let _e1274 = gbGold_f((&param_436), (&param_437));
let _e1275 = acc_3;
param_438 = _e1275;
param_439 = (_e1262 - 0.0013f);
param_440 = 0.003f;
param_441 = _e1274;
gbLay_f((&param_438), (&param_439), (&param_440), (&param_441));
let _e1276 = param_438;
acc_3 = _e1276;
}
let _e1277 = R.u[1u];
let _e1279 = R.len;
let _e1284 = (((_e1277 * _e1279) - (_e1262 * 0.6f)) + (0.02f * _e1265));
let _e1286 = floor((_e1284 * 20f));
let _e1291 = R.seed;
param_442 = (((_e1286 * 1.3f) + (_e1265 * 5f)) + _e1291);
let _e1293 = hash11_f((&param_442));
let _e1297 = R.len;
let _e1303 = R.len;
param_443 = 0.98f;
param_444 = 0.7f;
param_445 = ((((_e1286 + 1f) * 0.05f) / _e1303) + 0.08f);
let _e1306 = gbDn_f((&param_443), (&param_444), (&param_445));
let _e1307 = (((0.6f + (0.5f * _e1293)) * smoothstep(0.1f, 0.3f, ((_e1286 * 0.05f) / _e1297))) * _e1306);
phi_5847_ = _e1249;
phi_5843_ = _e1251;
if (_e1307 > 0.1f) {
param_446 = (0.5f * (_e1293 - 0.5f));
let _e1311 = rot_f((&param_446));
let _e1316 = (0.0185f * _e1307);
let _e1319 = (_e1311 * vec2<f32>((_e1284 - ((_e1286 + 0.5f) * 0.05f)), ((_e1262 - 0.005f) - _e1316)));
f_3 = _e1319;
let _e1321 = f_3[1u];
let _e1328 = ((length((_e1319 * vec2<f32>((1.4f + (12f * _e1321)), 1f))) - _e1316) * 0.8f);
let _e1330 = fract((_e1293 * 7.31f));
param_447 = _e1328;
let _e1331 = gbIn_f((&param_447));
let _e1332 = gbPx;
let _e1334 = gbPx;
let _e1337 = f_3[0u];
param_448 = (0.0008f + _e1332);
param_449 = (0.0008f - _e1334);
param_450 = abs(_e1337);
let _e1339 = gbDn_f((&param_448), (&param_449), (&param_450));
let _e1340 = f_3[1u];
param_451 = 0.013f;
param_452 = 0.005f;
param_453 = abs(_e1340);
let _e1342 = gbDn_f((&param_451), (&param_452), (&param_453));
let _e1344 = ((_e1339 * _e1342) * _e1331);
let _e1348 = f_3[0u];
param_454 = ((_e1259 * (0.5f + (0.8f * _e797))) * (0.8f + (22f * _e1348)));
param_455 = _e1260;
let _e1352 = gbGold_f((&param_454), (&param_455));
if ((_e1330 > 0.5f) && (_e1330 < 0.8f)) {
let _e1356 = acc_3;
param_456 = (_e1328 - 0.0025f);
let _e1358 = gbIn_f((&param_456));
let _e1360 = mix(_e1356, vec4<f32>(0f, 0f, 0f, 0f), vec4(_e1358));
acc_3 = _e1360;
let _e1361 = f_3[0u];
param_457 = (abs((_e1328 + 0.001f)) - 0.0009f);
let _e1373 = gbIn_f((&param_457));
acc_3 = mix(_e1360, vec4<f32>(_e1352.x, _e1352.y, _e1352.z, 1f), vec4(max(_e1373, _e1344)));
phi_5848_ = mix(_e1249, 0.4f, _e1331);
phi_5844_ = mix(_e1251, (0.35f + (18f * _e1361)), _e1331);
} else {
phi_5829_ = _e1352;
if (_e1330 < 0.12f) {
let _e1379 = f_3[0u];
let _e1382 = f_3[1u];
let _e1386 = gbLamp[0u];
let _e1390 = given.uHigh;
let _e1396 = given.uKeys;
param_458 = (((((0.3f * _e1293) + (_e1379 * 12f)) + (_e1382 * 9f)) + (0.6f * _e1386)) + (0.25f * _e1390));
param_459 = ((0.25f + (0.5f * _e872)) + (0.5f * _e1396));
let _e1399 = gbShell_f((&param_458), (&param_459));
phi_5829_ = _e1399;
}
let _e1401 = phi_5829_;
let _e1405 = acc_3;
param_460 = _e1405;
param_461 = (_e1328 + (0.001f * (_e797 - 0.5f)));
param_462 = 0.0025f;
param_463 = _e1401;
gbLay_f((&param_460), (&param_461), (&param_462), (&param_463));
let _e1406 = param_460;
acc_3 = _e1406;
let _e1410 = (_e1406.xyz * (1f - (0.85f * _e1344)));
acc_3[0u] = _e1410.x;
acc_3[1u] = _e1410.y;
acc_3[2u] = _e1410.z;
phi_5848_ = _e1249;
phi_5844_ = _e1251;
}
let _e1418 = phi_5848_;
let _e1420 = phi_5844_;
phi_5847_ = _e1418;
phi_5843_ = _e1420;
}
let _e1422 = phi_5847_;
let _e1424 = phi_5843_;
phi_5846_ = _e1422;
phi_5842_ = _e1424;
}
let _e1426 = phi_5846_;
let _e1428 = phi_5842_;
let _e1432 = gbNow;
param_464 = _e790;
param_465 = vec2<f32>((((-0.43f * smoothstep(0.3f, 0.8f, _e787)) - 0.06f) + (0.02f * sin((_e1432 * 0.05f)))), 0.17f);
let _e1438 = gbLacquer_f((&param_464), (&param_465));
let _e1439 = (*p_16);
param_466 = _e1439;
param_467 = _e1428;
param_468 = _e1426;
param_469 = _e872;
param_470 = _e869;
let _e1440 = gbPowder_f((&param_466), (&param_467), (&param_468), (&param_469), (&param_470));
let _e1442 = acc_3[3u];
let _e1449 = acc_3[3u];
param_471 = _e1438;
param_472 = ((_e1440 * (1f - _e1442)) + ((((vec3<f32>(0.075f, 0.037f, 0.01f) * clamp(_e1428, 0f, 1f)) * _e1428) * _e872) * (1f - _e1449)));
let _e1453 = gbDust_f((&param_471), (&param_472));
let _e1454 = acc_3[3u];
let _e1457 = acc_3;
return ((_e1453 * (1f - _e1454)) + _e1457.xyz);
}
fn render_f(p_17: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_473: vec2<f32>;
var param_474: vec2<f32>;
var param_475: vec2<f32>;
var param_476: vec2<f32>;
var g_1: vec2<f32>;
var param_477: f32;
var param_478: f32;
var param_479: vec2<f32>;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: f32;
var param_484: f32;
var param_485: vec3<f32>;
var h_3: vec2<f32>;
var param_486: vec2<f32>;
var param_487: f32;
var param_488: vec2<f32>;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: vec3<f32>;
var phi_6062_: vec3<f32>;
var phi_6067_: vec3<f32>;
var phi_6063_: i32;
var phi_6066_: vec3<f32>;
var phi_6068_: vec3<f32>;
var phi_6064_: i32;
var phi_6065_: vec3<f32>;
var local_47: vec3<f32>;
var local_48: vec3<f32>;
var local_49: vec3<f32>;
var local_50: vec3<f32>;
let _e492 = given.uOwn[0i];
gbPale = max(_e492, 0f);
gbDeep = max(-(_e492), 0f);
let _e498 = given.uOwn[5i];
gbHol = max(-(_e498), 0f);
let _e501 = (*p_17);
param_473 = (_e501 * 5f);
let _e503 = noise_f((&param_473));
let _e504 = (*p_17);
param_474 = (_e504 * vec2<f32>(40f, 9f));
let _e506 = noise_f((&param_474));
gbPh = (_e503 + (0.5f * _e506));
let _e511 = given.uRes[1u];
gbPx = (0.75f / _e511);
gbFine = min(430f, (_e511 * 0.42f));
let _e516 = given.uTime;
gbNow = _e516;
gbLamp = vec2<f32>((0.12f + (0.42f * sin((_e516 * 0.06f)))), (0.12f + (0.16f * sin(((_e516 * 0.047f) + 1f)))));
let _e528 = given.uVar;
if (_e528 < 0.5f) {
let _e530 = (*p_17);
param_475 = _e530;
let _e531 = gbGrass_f((&param_475));
phi_6062_ = _e531;
} else {
let _e532 = (*p_17);
param_476 = _e532;
let _e533 = gbMoon_f((&param_476));
phi_6062_ = _e533;
}
let _e535 = phi_6062_;
let _e538 = given.uOwn[7i];
phi_6066_ = _e535;
if (_e538 > 0f) {
phi_6067_ = _e535;
phi_6063_ = 0i;
loop {
let _e541 = phi_6067_;
let _e543 = phi_6063_;
local_48 = _e541;
if (_e543 < 2i) {
let _e545 = f32(_e543);
let _e547 = (26f + (22f * _e545));
param_477 = -0.14f;
let _e548 = rot_f((&param_477));
let _e549 = (*p_17);
g_1 = ((_e548 * _e549) * vec2<f32>(_e547, 2.2f));
let _e554 = g_1[0u];
param_478 = (floor(_e554) + (31f * _e545));
let _e558 = hash11_f((&param_478));
let _e565 = g_1[1u];
g_1[1u] = (_e565 + ((_e516 * (0.5f + (0.4f * _e558))) + (_e558 * 9f)));
let _e567 = g_1[0u];
let _e569 = g_1[1u];
let _e570 = floor(_e569);
param_479 = vec2<f32>(floor(_e567), (_e570 - (floor((_e570 / 509f)) * 509f)));
let _e576 = hash21_f((&param_479));
let _e577 = g_1[1u];
let _e579 = g_1[0u];
param_480 = ((abs((fract(_e579) - 0.5f)) / _e547) - 0.0009f);
let _e585 = gbIn_f((&param_480));
param_481 = 0.5f;
param_482 = 0f;
param_483 = (abs((fract(_e577) - 0.5f)) / (0.4f + (0.6f * _e576)));
let _e591 = gbDn_f((&param_481), (&param_482), (&param_483));
let _e596 = given.uHigh;
param_484 = (0.5f + (0.4f * _e596));
param_485 = vec3<f32>(1f, 1f, 1f);
let _e599 = gbGold_f((&param_484), (&param_485));
let _e600 = gbPale;
local_47 = mix(_e541, mix(_e599, vec3<f32>(0.45f, 0.5f, 0.52f), vec3((0.5f - (0.3f * _e600)))), vec3(((((_e585 * _e591) * step(0.35f, _e576)) * _e538) * 0.5f)));
continue;
} else {
break;
}
continuing {
let _e703 = local_47;
phi_6067_ = _e703;
phi_6063_ = (_e543 + 1i);
}
}
let _e707 = local_48;
phi_6066_ = _e707;
}
let _e611 = phi_6066_;
phi_6065_ = _e611;
if (_e538 < 0f) {
phi_6068_ = _e611;
phi_6064_ = 0i;
loop {
let _e614 = phi_6068_;
let _e616 = phi_6064_;
local_50 = _e614;
if (_e616 < 4i) {
let _e618 = f32(_e616);
let _e621 = (5f * exp2((0.6f * _e618)));
let _e622 = (*p_17);
let _e624 = (_e516 * 0.15f);
let _e627 = (*p_17)[1u];
let _e639 = (((_e622 * _e621) + vec2<f32>(((0.4f * sin(((_e624 + _e618) + (_e627 * 2f)))) + (_e516 * 0.07f)), (_e516 * 0.22f))) + vec2((_e618 * 7.3f)));
let _e640 = floor(_e639);
param_486 = (_e640 - (floor((_e640 / vec2<f32>(503f, 503f))) * vec2<f32>(503f, 503f)));
let _e645 = hash22_f((&param_486));
h_3 = _e645;
let _e651 = h_3[1u];
param_487 = ((_e651 * 40f) + _e624);
let _e654 = rot_f((&param_487));
let _e656 = h_3[1u];
let _e663 = h_3[0u];
let _e668 = given.uKind[4i];
let _e671 = h_3[0u];
let _e676 = (*p_17);
param_488 = _e676;
let _e677 = gbLight_f((&param_488));
let _e682 = gbPx;
param_489 = (0.012f + (_e682 * _e621));
param_490 = -0.012f;
param_491 = ((length(((_e654 * ((fract(_e639) - vec2<f32>(0.3f, 0.3f)) - (_e645 * 0.4f))) * vec2<f32>(1f, (1.5f + _e656)))) - 0.05f) - (0.13f * _e663));
let _e685 = gbDn_f((&param_489), (&param_490), (&param_491));
let _e687 = h_3[1u];
local_49 = mix(_e614, (mix((_e668 * _e668), vec3<f32>(0.75f, 0.75f, 0.75f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.45f + (0.35f * fract((_e671 * 7f)))) + (0.4f * _e677))), vec3((((-(_e538) * _e685) * step(0.62f, fract((_e687 * 9f)))) * 0.9f)));
continue;
} else {
break;
}
continuing {
let _e710 = local_49;
phi_6068_ = _e710;
phi_6064_ = (_e616 + 1i);
}
}
let _e714 = local_50;
phi_6065_ = _e714;
}
let _e697 = phi_6065_;
param_492 = (_e697 * 1.5f);
let _e699 = screenOf_f((&param_492));
return _e699;
}
fn worldStand_f(p_18: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_493: f32;
var phi_6069_: f32;
let _e471 = given.uStand[0u];
param_493 = _e471;
let _e472 = rot_f((&param_493));
let _e473 = (*p_18);
(*p_18) = (_e472 * _e473);
let _e477 = given.uBend[0u];
if (_e477 > 1.5f) {
let _e479 = (6.2831855f / _e477);
let _e480 = (*p_18);
let _e481 = length(_e480);
if (_e481 > 0.00001f) {
let _e484 = (*p_18)[1u];
let _e486 = (*p_18)[0u];
phi_6069_ = atan2(_e484, _e486);
} else {
phi_6069_ = 0f;
}
let _e489 = phi_6069_;
let _e496 = abs(((_e489 - (floor((_e489 / _e479)) * _e479)) - (3.1415927f / _e477)));
(*p_18) = (vec2<f32>(cos(_e496), sin(_e496)) * _e481);
}
let _e503 = given.uBend[1u];
let _e505 = (*p_18);
let _e506 = (*p_18);
let _e511 = (*p_18);
(*p_18) = (_e511 * max(0.2f, (1f + ((0.55f * _e503) * dot(_e505, _e506)))));
let _e515 = given.uBend[2u];
let _e518 = (*p_18)[1u];
let _e521 = given.uTime;
let _e525 = (*p_18)[1u];
let _e533 = (*p_18)[0u];
let _e538 = (*p_18)[0u];
let _e547 = (*p_18);
(*p_18) = (_e547 + (vec2<f32>((sin(((_e518 * 9f) + (_e521 * 0.53f))) + (0.6f * sin(((_e525 * 21f) - (_e521 * 0.71f))))), (sin(((_e533 * 8f) - (_e521 * 0.47f))) + (0.6f * sin(((_e538 * 19f) + (_e521 * 0.67f)))))) * (0.02f * _e515)));
let _e549 = (*p_18);
let _e552 = given.uStand[3u];
let _e556 = given.uStand;
return ((_e549 / vec2(_e552)) + _e556.yz);
}
fn main_1() {
var param_494: vec2<f32>;
var param_495: vec2<f32>;
var param_496: vec3<f32>;
var param_497: vec2<f32>;
var param_498: vec3<f32>;
var param_499: f32;
var param_500: vec3<f32>;
var param_501: vec2<f32>;
var phi_5768_: vec2<f32>;
var phi_5769_: vec3<f32>;
let _e476 = gl_FragCoord_1[0u];
let _e479 = given.uRes[1u];
let _e481 = gl_FragCoord_1[1u];
let _e483 = gl_FragCoord_1;
let _e488 = vec4<f32>(_e476, (_e479 - _e481), _e483.z, _e483.w).xy;
let _e490 = given.uRes;
let _e494 = ((_e488 - (_e490 * 0.5f)) / vec2(_e479));
let _e496 = given.uSize;
let _e499 = (_e494 / vec2((0.5f + _e496)));
let _e501 = given.uWorld;
let _e502 = (_e501 > 0.5f);
phi_5768_ = _e499;
if _e502 {
param_494 = _e499;
let _e503 = worldStand_f((&param_494));
phi_5768_ = _e503;
}
let _e505 = phi_5768_;
param_495 = _e505;
let _e506 = render_f((&param_495));
let _e507 = max(_e506, vec3<f32>(0f, 0f, 0f));
phi_5769_ = _e507;
if _e502 {
param_496 = _e507;
param_497 = _e494;
let _e508 = worldColour_f((&param_496), (&param_497));
phi_5769_ = _e508;
}
let _e510 = phi_5769_;
param_498 = _e510;
let _e512 = given.uHue;
param_499 = _e512;
let _e513 = hueShift_f((&param_498), (&param_499));
param_500 = _e513;
let _e514 = grade_f((&param_500));
let _e516 = given.uTime;
param_501 = (_e488 + vec2((fract(_e516) * 91.7f)));
let _e521 = hash21_f((&param_501));
let _e526 = clamp((_e514 + vec3(((_e521 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e526.x, _e526.y, _e526.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
