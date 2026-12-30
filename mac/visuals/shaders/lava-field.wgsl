const table_0: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-0.43f, -0.0409f, 0.589f), vec3<f32>(-0.2f, -0.0657f, 0.738f), vec3<f32>(0.04f, -0.1058f, 0.894f), vec3<f32>(0.3f, -0.1284f, 1.062f), vec3<f32>(0.64f, -0.1805f, 1.282f));
const table_1: array<i32, 5> = array<i32, 5>(1i, 2i, 4i, 0i, 3i);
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
var<private> lfDye: f32;
var<private> lfOut: f32;
var<private> lfTone: vec3<f32>;
@group(0) @binding(0)
var<storage> given: U;
var<private> lfN: vec2<f32>;
var<private> lfD: f32;
var<private> lfC: vec2<f32>;
var<private> lfId: f32;
var<private> lfGlass: f32;
var<private> lfDay: f32;
var<private> lfAsh: f32;
var<private> lfNight: f32;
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
var phi_6901_: bool;
let _e455 = given.uCalm;
let _e456 = (_e455 <= 0f);
phi_6901_ = _e456;
if _e456 {
let _e458 = given.uPull;
phi_6901_ = (_e458 <= 0f);
}
let _e461 = phi_6901_;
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
var phi_7578_: f32;
var phi_7579_: vec3<f32>;
var phi_7580_: f32;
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
phi_7578_ = _e475;
if (_e478 > 0f) {
let _e480 = (*c_5);
(*c_5) = max((_e480 + vec3((_e478 * (1f - (2f * min(_e475, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e488 = (*c_5);
param_3 = _e488;
let _e489 = worldLight_f((&param_3));
phi_7578_ = _e489;
}
let _e491 = phi_7578_;
let _e493 = given.uToned;
if (_e493 > 0f) {
let _e495 = clamp(_e491, 0f, 1f);
if (_e495 < 0.5f) {
let _e499 = given.uTones[0i];
let _e502 = given.uTones[1i];
phi_7579_ = mix(_e499, _e502, vec3(smoothstep(0f, 0.5f, _e495)));
} else {
let _e508 = given.uTones[1i];
let _e511 = given.uTones[2i];
phi_7579_ = mix(_e508, _e511, vec3(smoothstep(0.5f, 1f, _e495)));
}
let _e516 = phi_7579_;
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
phi_7580_ = mix(1f, (1f - _e541), -(_e543));
} else {
phi_7580_ = mix(1f, _e541, _e543);
}
let _e550 = phi_7580_;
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
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e451 = (*a);
let _e452 = cos(_e451);
let _e453 = (*a);
let _e454 = sin(_e453);
return mat2x2<f32>(vec2<f32>(_e452, -(_e454)), vec2<f32>(_e454, _e452));
}
fn lfHash_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec3<f32>;
let _e452 = (*p_2);
let _e455 = fract((_e452.xyx * 0.1031f));
q_1 = (_e455 + vec3(dot(_e455, (_e455.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e462 = q_1[0u];
let _e464 = q_1[1u];
let _e467 = q_1[2u];
return fract(((_e462 + _e464) * _e467));
}
fn lfVal_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e456 = (*p_3);
let _e457 = floor(_e456);
let _e458 = (*p_3);
let _e459 = (_e458 - _e457);
f = ((_e459 * _e459) * (vec2<f32>(3f, 3f) - (_e459 * 2f)));
param_5 = _e457;
let _e464 = lfHash_f((&param_5));
param_6 = (_e457 + vec2<f32>(1f, 0f));
let _e466 = lfHash_f((&param_6));
let _e468 = f[0u];
param_7 = (_e457 + vec2<f32>(0f, 1f));
let _e471 = lfHash_f((&param_7));
param_8 = (_e457 + vec2<f32>(1f, 1f));
let _e473 = lfHash_f((&param_8));
let _e474 = f[0u];
let _e477 = f[1u];
return mix(mix(_e464, _e466, _e468), mix(_e471, _e473, _e474), _e477);
}
fn lfBig_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var param_11: vec2<f32>;
let _e454 = (*q_2);
param_9 = _e454;
let _e455 = lfVal_f((&param_9));
param_10 = 0.7f;
let _e460 = rot_f((&param_10));
let _e461 = (*q_2);
param_11 = (((_e460 * _e461) * 2.07f) + vec2<f32>(3.3f, 3.3f));
let _e465 = lfVal_f((&param_11));
return ((0.55f * abs(((2f * _e455) - 1f))) + (0.275f * abs(((2f * _e465) - 1f))));
}
fn lfPuff_f(q_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_12: vec2<f32>;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
let _e457 = (*q_3);
param_12 = _e457;
let _e458 = lfVal_f((&param_12));
param_13 = 0.7f;
let _e463 = rot_f((&param_13));
let _e464 = (*q_3);
(*q_3) = (((_e463 * _e464) * 2.07f) + vec2<f32>(3.3f, 3.3f));
let _e468 = (*q_3);
param_14 = _e468;
let _e469 = lfVal_f((&param_14));
let _e474 = ((0.55f * abs(((2f * _e458) - 1f))) + (0.275f * abs(((2f * _e469) - 1f))));
param_15 = 0.7f;
let _e475 = rot_f((&param_15));
let _e476 = (*q_3);
(*q_3) = (((_e475 * _e476) * 2.07f) + vec2<f32>(3.3f, 3.3f));
let _e480 = (*q_3);
param_16 = _e480;
let _e481 = lfVal_f((&param_16));
let _e487 = (*q_3);
param_17 = (_e487 * 2.07f);
let _e489 = lfVal_f((&param_17));
return vec2<f32>(((_e474 + (0.14f * abs(((2f * _e481) - 1f)))) + (0.07f * _e489)), _e474);
}
fn lfNoise_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var u: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
let _e456 = (*p_4);
let _e457 = floor(_e456);
let _e458 = (*p_4);
let _e459 = (_e458 - _e457);
let _e463 = ((_e459 * _e459) * (vec2<f32>(3f, 3f) - (_e459 * 2f)));
u = _e463;
param_18 = _e457;
let _e467 = lfHash_f((&param_18));
param_19 = (_e457 + vec2<f32>(1f, 0f));
let _e469 = lfHash_f((&param_19));
param_20 = (_e457 + vec2<f32>(0f, 1f));
let _e471 = lfHash_f((&param_20));
param_21 = (_e457 + vec2<f32>(1f, 1f));
let _e473 = lfHash_f((&param_21));
let _e476 = (((_e467 - _e469) - _e471) + _e473);
let _e477 = (_e469 - _e467);
let _e479 = u[0u];
let _e482 = (_e471 - _e467);
let _e484 = u[1u];
let _e487 = u[0u];
let _e489 = u[1u];
let _e496 = (((_e459 * 6f) * (vec2<f32>(1f, 1f) - _e459)) * (vec2<f32>(_e477, _e482) + (_e463.yx * _e476)));
return vec3<f32>((((_e467 + (_e477 * _e479)) + (_e482 * _e484)) + ((_e476 * _e487) * _e489)), _e496.x, _e496.y);
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e456 = (*p_5);
let _e457 = floor(_e456);
let _e458 = (*p_5);
let _e459 = fract(_e458);
f_1 = ((_e459 * _e459) * (vec2<f32>(3f, 3f) - (_e459 * 2f)));
param_22 = _e457;
let _e464 = hash21_f((&param_22));
param_23 = (_e457 + vec2<f32>(1f, 0f));
let _e466 = hash21_f((&param_23));
let _e468 = f_1[0u];
param_24 = (_e457 + vec2<f32>(0f, 1f));
let _e471 = hash21_f((&param_24));
param_25 = (_e457 + vec2<f32>(1f, 1f));
let _e473 = hash21_f((&param_25));
let _e474 = f_1[0u];
let _e477 = f_1[1u];
return mix(mix(_e464, _e466, _e468), mix(_e471, _e473, _e474), _e477);
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_26: vec2<f32>;
var param_27: f32;
var phi_7075_: f32;
var phi_7074_: f32;
var phi_7073_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_7075_ = 0.5f;
phi_7074_ = 0f;
phi_7073_ = 0i;
loop {
let _e454 = phi_7075_;
let _e456 = phi_7074_;
let _e458 = phi_7073_;
local = _e456;
if (_e458 < 5i) {
let _e460 = (*p_6);
param_26 = _e460;
let _e461 = noise_f((&param_26));
param_27 = 0.5f;
let _e464 = rot_f((&param_27));
let _e465 = (*p_6);
(*p_6) = (((_e464 * _e465) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e454 * 0.5f);
local_2 = (_e456 + (_e454 * _e461));
continue;
} else {
break;
}
continuing {
let _e475 = local_1;
phi_7075_ = _e475;
let _e478 = local_2;
phi_7074_ = _e478;
phi_7073_ = (_e458 + 1i);
}
}
let _e472 = local;
return _e472;
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
let _e453 = (*p_7);
param_28 = _e453;
let _e454 = hash21_f((&param_28));
let _e455 = (*p_7);
param_29 = ((_e455 + vec2(_e454)) + vec2<f32>(17.3f, 17.3f));
let _e459 = hash21_f((&param_29));
return vec2<f32>(_e454, _e459);
}
fn lfS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e453 = (*x);
let _e454 = (*a_1);
let _e456 = (*b);
let _e457 = (*a_1);
(*x) = clamp(((_e453 - _e454) / (_e456 - _e457)), 0f, 1f);
let _e461 = (*x);
let _e462 = (*x);
let _e464 = (*x);
return ((_e461 * _e462) * (3f - (2f * _e464)));
}
fn lfHot_f(t: ptr<function, f32>) -> vec3<f32> {
let _e451 = (*t);
(*t) = max(_e451, 0f);
let _e453 = (*t);
let _e454 = (*t);
let _e455 = (_e453 * _e454);
let _e456 = (_e455 * _e455);
let _e457 = lfDye;
let _e458 = lfOut;
if ((_e457 + _e458) > 0f) {
let _e462 = (*t);
let _e471 = lfTone;
let _e473 = (*t);
let _e483 = lfDye;
let _e486 = lfTone;
let _e490 = (*t);
let _e492 = lfOut;
return mix(mix(vec3<f32>(((2.6f * _e455) * min(1f, (0.25f + (_e462 * 1.2f)))), (0.55f * _e456), ((0.05f * _e456) * _e456)), ((_e471 * ((1.7f * _e455) * min(1f, (0.25f + (_e473 * 1.2f))))) + vec3(((0.2f * _e456) * _e456))), vec3(_e483)), (((vec3<f32>(0.25f, 0.25f, 0.25f) + (_e486 * 0.9f)) * 0.28f) * _e490), vec3(_e492));
}
let _e496 = (*t);
return vec3<f32>(((2.6f * _e455) * min(1f, (0.25f + (_e496 * 1.2f)))), (0.55f * _e456), ((0.05f * _e456) * _e456));
}
fn lfInk_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e451 = (*k);
let _e452 = (*k);
let _e455 = (*k)[0u];
let _e457 = (*k)[1u];
let _e459 = (*k)[2u];
return ((_e451 * _e452) / vec3(max(max(_e455, max(_e457, _e459)), 0.05f)));
}
fn lfSlope_f(x_1: ptr<function, f32>) -> f32 {
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e456 = given.uOwn[5i];
if (_e456 < 0f) {
let _e458 = (*x_1);
let _e462 = (*x_1);
param_30 = 0.62f;
param_31 = 0.12f;
param_32 = abs((_e462 - 0.22f));
let _e465 = lfS_f((&param_30), (&param_31), (&param_32));
return mix(clamp(((_e458 + 0.8f) * 0.58823526f), 0f, 1f), (0.95f * _e465), -(_e456));
}
let _e469 = (*x_1);
return clamp(((_e469 + 0.8f) * 0.58823526f), 0f, 1f);
}
fn lfEdge_f(x_2: ptr<function, f32>) -> f32 {
var param_33: f32;
var phi_7443_: f32;
let _e452 = (*x_2);
param_33 = _e452;
let _e453 = lfSlope_f((&param_33));
let _e456 = given.uOwn[5i];
if (_e456 < 0f) {
phi_7443_ = (_e453 * (1f + (0.7f * _e456)));
} else {
phi_7443_ = (_e453 * (1f + (0.75f * _e456)));
}
let _e465 = phi_7443_;
let _e470 = (*x_2);
let _e475 = (*x_2);
let _e477 = (*x_2);
let _e485 = (*x_2);
let _e487 = (*x_2);
return (((-0.22f * _e465) * (0.82f + (0.18f * _e465))) - (_e465 * (((0.016f * sin(((_e470 * 11f) + 2f))) + (0.008f * sin(((_e475 * 27f) + (2f * sin((_e477 * 9f))))))) + (0.004f * sin(((_e485 * 66f) + (2.5f * sin((_e487 * 29f)))))))));
}
fn lfTop_f(x_3: ptr<function, f32>) -> f32 {
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
let _e462 = (*x_3);
param_34 = _e462;
let _e463 = lfSlope_f((&param_34));
let _e466 = given.uOwn[1i];
if (_e466 != 0f) {
let _e469 = (*x_3);
let _e471 = abs((_e469 - 0.22f));
let _e473 = max((_e471 - 0.045f), 0f);
let _e479 = (*x_3);
param_35 = vec2<f32>((_e479 * 14f), 4f);
let _e482 = noise_f((&param_35));
param_36 = 0.02f;
param_37 = 0.1f;
param_38 = _e471;
let _e484 = lfS_f((&param_36), (&param_37), (&param_38));
param_39 = 0.05f;
param_40 = 0.03f;
param_41 = _e471;
let _e487 = lfS_f((&param_39), (&param_40), (&param_41));
let _e494 = (*x_3);
let _e499 = (*x_3);
let _e501 = (*x_3);
let _e509 = (*x_3);
let _e511 = (*x_3);
param_42 = 0f;
param_43 = 0.25f;
param_44 = _e463;
let _e526 = lfS_f((&param_42), (&param_43), (&param_44));
return mix(((((0.34f * _e463) * (0.7f + (0.3f * _e463))) + (_e463 * (((0.018f * sin(((_e494 * 8f) + 1f))) + (0.008f * sin(((_e499 * 23f) + (2f * sin((_e501 * 7f))))))) + (0.003f * sin(((_e509 * 71f) + (3f * sin((_e511 * 31f))))))))) * (1f - (0.72f * max(-(_e466), 0f)))), (((((0.43f * exp((_e473 * -3.3f))) - 0.02f) + ((0.016f * _e482) * _e484)) - (0.012f * _e487)) * _e526), max(_e466, 0f));
}
let _e533 = (*x_3);
let _e538 = (*x_3);
let _e540 = (*x_3);
let _e548 = (*x_3);
let _e550 = (*x_3);
return (((0.34f * _e463) * (0.7f + (0.3f * _e463))) + (_e463 * (((0.018f * sin(((_e533 * 8f) + 1f))) + (0.008f * sin(((_e538 * 23f) + (2f * sin((_e540 * 7f))))))) + (0.003f * sin(((_e548 * 71f) + (3f * sin((_e550 * 31f)))))))));
}
fn lfCoast_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_45: f32;
var param_46: f32;
var param_47: f32;
var lv: array<f32, 5>;
var tin: array<vec3<f32>, 5>;
var param_48: vec3<f32>;
var fire: array<vec3<f32>, 5>;
var param_49: f32;
var foot: array<vec3<f32>, 5>;
var here: array<f32, 5>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var sh: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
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
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: vec2<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: vec2<f32>;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var pu: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var h_1: vec2<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
var phi_7444_: i32;
var phi_7549_: f32;
var phi_7550_: f32;
var phi_7551_: f32;
var phi_7552_: f32;
var phi_7559_: f32;
var phi_7445_: vec3<f32>;
var phi_7446_: vec3<f32>;
var phi_7448_: vec3<f32>;
var phi_4500_: bool;
var phi_7466_: vec3<f32>;
var phi_4614_: bool;
var phi_7449_: vec3<f32>;
var phi_7456_: vec3<f32>;
var phi_7451_: f32;
var phi_4846_: bool;
var phi_7452_: f32;
var phi_7468_: vec3<f32>;
var phi_7467_: vec3<f32>;
var phi_7457_: i32;
var phi_7525_: f32;
var phi_7528_: f32;
var phi_7540_: vec3<f32>;
var phi_7543_: vec3<f32>;
var phi_7569_: vec3<f32>;
var local_3: vec3<f32>;
var phi_7492_: vec3<f32>;
var phi_7469_: vec2<f32>;
var phi_7470_: f32;
var phi_7471_: f32;
var phi_7472_: vec3<f32>;
var phi_7475_: vec3<f32>;
var phi_7476_: vec3<f32>;
var phi_7482_: vec3<f32>;
var phi_7481_: vec3<f32>;
var phi_7477_: i32;
var phi_7522_: f32;
var phi_7479_: vec3<f32>;
var phi_7478_: i32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var phi_7494_: vec3<f32>;
var phi_7500_: vec3<f32>;
var phi_7497_: vec3<f32>;
var phi_7496_: f32;
var phi_7495_: i32;
var phi_7510_: f32;
var phi_7512_: f32;
var phi_7572_: vec3<f32>;
var phi_7571_: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var phi_7502_: f32;
var phi_7501_: vec3<f32>;
var local_12: vec3<f32>;
var phi_7508_: vec3<f32>;
var phi_6360_: bool;
var phi_7505_: f32;
var phi_7504_: i32;
var local_13: f32;
var phi_7509_: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: f32;
let _e632 = given.uKind[1i];
let _e633 = (_e632 * _e632);
lfTone = ((_e633 * 1.4f) + vec3<f32>(0.03f, 0.03f, 0.03f));
let _e637 = (*p_8)[0u];
param_45 = _e637;
let _e638 = lfTop_f((&param_45));
let _e639 = (*p_8)[0u];
param_46 = _e639;
let _e640 = lfEdge_f((&param_46));
let _e641 = (*p_8)[0u];
param_47 = _e641;
let _e642 = lfSlope_f((&param_47));
let _e645 = given.uRes[1u];
let _e646 = (1.2f / _e645);
let _e648 = given.uEnergy;
let _e650 = (0.86f + (0.22f * _e648));
let _e652 = given.uTone;
let _e654 = (0.08f * (_e652 - 0.5f));
phi_7444_ = 0i;
loop {
let _e656 = phi_7444_;
if (_e656 < 5i) {
let _e660 = table_0[_e656][0u];
let _e662 = given.uLoop;
let _e665 = (_e660 - (1.7f * (_e662 - 0.5f)));
if (_e656 == 0i) {
let _e668 = given.uPad;
phi_7552_ = _e668;
} else {
if (_e656 == 1i) {
let _e671 = given.uTexture;
phi_7551_ = _e671;
} else {
if (_e656 == 2i) {
let _e674 = given.uHits;
phi_7550_ = _e674;
} else {
if (_e656 == 3i) {
let _e677 = given.uDrone;
phi_7549_ = _e677;
} else {
let _e679 = given.uPhrase;
phi_7549_ = _e679;
}
let _e681 = phi_7549_;
phi_7550_ = _e681;
}
let _e683 = phi_7550_;
phi_7551_ = _e683;
}
let _e685 = phi_7551_;
phi_7552_ = _e685;
}
let _e687 = phi_7552_;
let _e689 = given.uLevel;
lv[_e656] = clamp((_e687 + (((0.2f * _e689) * sin((3.1415927f * _e662))) / (1f + ((30f * _e665) * _e665)))), 0f, 1f);
let _e702 = table_1[_e656];
let _e705 = given.uKind[_e702];
param_48 = _e705;
let _e706 = lfInk_f((&param_48));
tin[_e656] = mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + _e706), vec3<f32>(0.3f, 0.3f, 0.3f));
let _e710 = lfDye;
let _e711 = lfOut;
if ((_e710 + _e711) > 0f) {
let _e715 = table_1[_e656];
let _e718 = given.uKind[_e715];
let _e720 = table_1[_e656];
let _e723 = given.uKind[_e720];
lfTone = (((_e718 * _e723) * 1.5f) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
let _e727 = lv[_e656];
param_49 = (((0.36f + (0.5f * _e727)) + _e654) * _e650);
let _e732 = lfHot_f((&param_49));
let _e733 = tin[_e656];
fire[_e656] = (_e732 * _e733);
let _e737 = table_0[_e656];
foot[_e656] = _e737;
here[_e656] = 1f;
let _e742 = given.uOwn[0i];
let _e743 = (_e742 < 0f);
let _e744 = (_e656 == 3i);
if (_e743 && _e744) {
let _e746 = lv[_e656];
let _e748 = given.uPhrase;
let _e751 = given.uHits;
lv[_e656] = clamp((_e746 - (_e742 * ((0.5f * _e748) + (0.3f * _e751)))), 0f, 1f);
}
if _e743 {
if _e744 {
phi_7559_ = 1f;
} else {
phi_7559_ = clamp((1f + (_e742 * 1.02f)), 0f, 1f);
}
let _e761 = phi_7559_;
here[_e656] = _e761;
}
let _e764 = given.uOwn[5i];
if (_e764 != 0f) {
let _e768 = foot[_e656][0u];
foot[_e656][0u] = mix(_e768, (0.22f + ((f32(_e656) - 2f) * 0.13f)), max(-(_e764), 0f));
let _e776 = foot[_e656][0u];
param_50 = _e776;
let _e777 = lfEdge_f((&param_50));
foot[_e656][1u] = (_e777 + 0.012f);
}
let _e781 = here[_e656];
let _e782 = fire[_e656];
fire[_e656] = (_e782 * _e781);
continue;
} else {
break;
}
continuing {
phi_7444_ = (_e656 + 1i);
}
}
param_51 = -0.02f;
param_52 = 0.42f;
let _e786 = (*p_8)[1u];
param_53 = _e786;
let _e787 = lfS_f((&param_51), (&param_52), (&param_53));
let _e790 = (*p_8)[1u];
let _e791 = abs(_e790);
param_54 = 0.6f;
param_55 = -0.9f;
let _e796 = (*p_8)[0u];
param_56 = _e796;
let _e797 = lfS_f((&param_54), (&param_55), (&param_56));
let _e799 = (mix(vec3<f32>(0.016f, 0.026f, 0.05f), vec3<f32>(0.003f, 0.005f, 0.013f), vec3(_e787)) + ((vec3<f32>(0.02f, 0.03f, 0.045f) * exp((_e791 * -14f))) * _e797));
let _e800 = (*p_8)[1u];
phi_7445_ = _e799;
if (_e800 > 0f) {
let _e802 = (*p_8);
let _e804 = floor((_e802 * 46f));
param_57 = (_e804 + vec2<f32>(4f, 4f));
let _e806 = hash22_f((&param_57));
sh = _e806;
let _e807 = (*p_8);
let _e813 = length(((((_e807 * 46f) - _e804) - vec2<f32>(0.15f, 0.15f)) - (_e806 * 0.7f)));
param_58 = (_e804 + vec2<f32>(9f, 9f));
let _e815 = hash21_f((&param_58));
let _e824 = sh[0u];
param_59 = 0.02f;
param_60 = 0.2f;
let _e827 = (*p_8)[1u];
param_61 = _e827;
let _e828 = lfS_f((&param_59), (&param_60), (&param_61));
let _e831 = given.uTime;
let _e834 = sh[1u];
let _e841 = given.uKeys;
phi_7445_ = (_e799 + (((((vec3<f32>(0.5f, 0.6f, 0.8f) * step(0.8f, _e815)) * exp(((-(_e813) * _e813) * 260f))) * (0.4f + _e824)) * _e828) * ((0.8f + (0.2f * sin(((_e831 * 0.4f) + (6.2831855f * _e834))))) + (1.6f * _e841))));
}
let _e847 = phi_7445_;
let _e848 = lfDay;
phi_7446_ = _e847;
if (_e848 > 0f) {
let _e850 = (*p_8)[0u];
let _e853 = given.uTime;
let _e856 = (*p_8)[1u];
param_62 = vec2<f32>(((_e850 * 1.4f) + (_e853 * 0.006f)), ((_e856 * 5f) + 2f));
let _e860 = fbm_f((&param_62));
let _e865 = given.uKind[0i];
let _e869 = (*p_8)[1u];
param_63 = 0f;
param_64 = 0.45f;
param_65 = (_e869 + (0.16f * (_e860 - 0.5f)));
let _e873 = lfS_f((&param_63), (&param_64), (&param_65));
let _e877 = given.uLevel;
param_66 = 0.5f;
param_67 = 0.75f;
param_68 = _e860;
let _e881 = lfS_f((&param_66), (&param_67), (&param_68));
let _e885 = lfDay;
phi_7446_ = mix(_e847, ((mix(((_e633 * 0.9f) + vec3<f32>(0.3f, 0.3f, 0.3f)), (((_e865 * _e865) * 0.6f) + vec3<f32>(0.22f, 0.22f, 0.22f)), vec3(_e873)) * (0.85f + (0.2f * _e877))) + vec3((0.22f * _e881))), vec3(_e885));
}
let _e889 = phi_7446_;
let _e890 = lfNight;
phi_7448_ = _e889;
if (_e890 > 0f) {
let _e892 = lfNight;
param_69 = 0.2f;
param_70 = -0.1f;
let _e894 = (*p_8)[1u];
param_71 = _e894;
let _e895 = lfS_f((&param_69), (&param_70), (&param_71));
phi_7448_ = (_e889 * (1f - ((0.75f * _e892) * _e895)));
}
let _e900 = phi_7448_;
let _e903 = given.uOwn[7i];
let _e904 = (_e903 < 0f);
phi_4500_ = _e904;
if !(_e904) {
let _e908 = given.uOwn[5i];
phi_4500_ = (_e908 < 0f);
}
let _e911 = phi_4500_;
phi_7466_ = _e900;
if _e911 {
let _e914 = lfDay;
let _e916 = (max(-(_e903), 0f) * (1f - _e914));
let _e917 = (*p_8);
let _e919 = length((_e917 - vec2<f32>(-0.42f, 0.3f)));
let _e922 = (0.047f + _e646);
let _e923 = (0.047f - _e646);
param_72 = _e922;
param_73 = _e923;
param_74 = _e919;
let _e924 = lfS_f((&param_72), (&param_73), (&param_74));
let _e930 = given.uKind[3i];
param_75 = _e922;
param_76 = _e923;
param_77 = _e919;
let _e934 = lfS_f((&param_75), (&param_76), (&param_77));
let _e937 = given.uPad;
let _e947 = given.uLevel;
phi_7466_ = ((_e900 * (1f - (min((_e916 * 1.5f), 1f) * _e924))) + (((((_e930 * _e930) + vec3<f32>(0.06f, 0.06f, 0.06f)) * _e916) * ((_e934 * 0.8f) + ((0.07f + (0.25f * _e937)) * exp((_e919 * -6f))))) * (0.6f + (0.4f * _e947))));
}
let _e953 = phi_7466_;
let _e954 = (*p_8)[1u];
let _e957 = (_e638 - _e640);
let _e959 = (max((_e954 - _e640), 0f) / max(_e957, 0.01f));
let _e960 = (-1.2f / _e645);
let _e961 = (*p_8)[1u];
param_78 = _e960;
param_79 = _e646;
param_80 = (_e638 - _e961);
let _e963 = lfS_f((&param_78), (&param_79), (&param_80));
param_81 = 0f;
param_82 = 0.01f;
param_83 = _e957;
let _e964 = lfS_f((&param_81), (&param_82), (&param_83));
let _e965 = (_e963 * _e964);
let _e966 = (*p_8)[1u];
let _e968 = (_e966 < (_e638 + 0.01f));
phi_4614_ = _e968;
if _e968 {
let _e969 = (*p_8)[1u];
phi_4614_ = (_e969 > (_e640 - 0.02f));
}
let _e973 = phi_4614_;
phi_7492_ = _e953;
if (_e973 && (_e965 > 0f)) {
let _e976 = (*p_8)[0u];
let _e979 = (*p_8);
param_84 = (_e979 * 12f);
let _e981 = noise_f((&param_84));
let _e983 = ((_e976 - (0.35f * _e959)) + (0.05f * _e981));
param_85 = vec2<f32>((_e983 * 12f), 3f);
let _e986 = noise_f((&param_85));
param_86 = 0.34f;
param_87 = 0.2f;
param_88 = (_e959 + (0.14f * _e986));
let _e989 = lfS_f((&param_86), (&param_87), (&param_88));
let _e990 = (_e983 * 26f);
let _e991 = (_e959 * _e957);
let _e994 = vec2<f32>(_e990, (_e991 * mix(42f, 20f, _e989)));
param_89 = _e994;
let _e995 = noise_f((&param_89));
param_90 = (_e994 + vec2<f32>(0.3f, -0.35f));
let _e997 = noise_f((&param_90));
param_91 = vec2<f32>((_e983 * 90f), ((_e991 * 110f) + (4f * _e995)));
let _e1004 = lfNoise_f((&param_91));
let _e1008 = ((_e995 - _e997) - (0.35f * dot(_e1004.yz, vec2<f32>(0.4f, -0.5f))));
let _e1009 = (*p_8);
param_92 = (_e1009 * 210f);
let _e1011 = noise_f((&param_92));
let _e1016 = (0.5f + _e1011);
let _e1022 = (*p_8)[1u];
let _e1023 = (_e638 - _e1022);
let _e1028 = ((((vec3<f32>(0.016f, 0.023f, 0.036f) * clamp((0.22f + (_e1008 * 1.3f)), 0f, 1f)) * _e1016) * mix((0.5f + (0.9f * _e959)), 0.2f, _e989)) + (vec3<f32>(0.02f, 0.028f, 0.042f) * exp((_e1023 * -90f))));
let _e1029 = lfDay;
let _e1030 = lfAsh;
let _e1032 = lfDye;
phi_7449_ = _e1028;
if (((_e1029 + _e1030) + _e1032) > 0f) {
let _e1037 = given.uKind[0i];
let _e1041 = lfDye;
let _e1044 = lfAsh;
param_93 = 0.12f;
param_94 = 0.4f;
param_95 = (_e959 + (0.25f * _e1008));
let _e1047 = lfS_f((&param_93), (&param_94), (&param_95));
let _e1060 = lfDye;
let _e1063 = lfDay;
let _e1066 = lfAsh;
let _e1071 = lfDay;
let _e1072 = lfAsh;
let _e1073 = lfDye;
phi_7449_ = mix(_e1028, ((((mix(mix(vec3<f32>(0.12f, 0.11f, 0.12f), (((_e1037 * _e1037) * 0.5f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e1041)), vec3<f32>(0.8f, 0.84f, 0.9f), vec3((_e1044 * _e1047))) * (0.12f + (1.5f * clamp((0.28f + (_e1008 * 1.1f)), 0f, 1f)))) * (0.7f + (0.4f * _e1011))) * mix((0.25f + (0.2f * _e1060)), 1.2f, _e1063)) * mix(1f, 0.6f, (_e989 * (1f - _e1066)))), vec3(max(_e1071, max(_e1072, (0.8f * _e1073)))));
}
let _e1080 = phi_7449_;
let _e1081 = lfNight;
phi_7456_ = _e1080;
if (_e1081 > 0f) {
let _e1083 = lfNight;
phi_7456_ = (_e1080 * (1f - (0.7f * _e1083)));
}
let _e1088 = phi_7456_;
let _e1093 = vec2<f32>(((_e983 * 9f) + 3f), ((_e959 * 4f) + 9f));
param_96 = _e1093;
let _e1094 = noise_f((&param_96));
param_97 = 0.5f;
param_98 = 0.75f;
param_99 = _e1094;
let _e1095 = lfS_f((&param_97), (&param_98), (&param_99));
param_100 = 0.95f;
param_101 = 0.6f;
param_102 = _e959;
let _e1096 = lfS_f((&param_100), (&param_101), (&param_102));
let _e1097 = (_e1095 * _e1096);
let _e1100 = given.uOwn[0i];
phi_7451_ = _e1097;
if (_e1100 < 0f) {
phi_7451_ = (_e1097 * (1f + _e1100));
}
let _e1105 = phi_7451_;
let _e1108 = given.uOwn[3i];
let _e1109 = (_e1108 < 0f);
phi_4846_ = _e1109;
if !(_e1109) {
phi_4846_ = (_e1100 > 0f);
}
let _e1113 = phi_4846_;
phi_7452_ = _e1105;
if _e1113 {
param_103 = _e1093;
let _e1114 = noise_f((&param_103));
param_104 = 0.3f;
param_105 = 0.6f;
param_106 = _e1114;
let _e1115 = lfS_f((&param_104), (&param_105), (&param_106));
param_107 = 1f;
param_108 = 0.8f;
param_109 = _e959;
let _e1116 = lfS_f((&param_107), (&param_108), (&param_109));
phi_7452_ = mix(_e1105, ((_e1115 * _e1116) * 1.6f), max(max(-(_e1108), _e1100), 0f));
}
let _e1124 = phi_7452_;
phi_7468_ = _e1088;
if (_e1124 > 0f) {
param_110 = vec2<f32>((_e983 * 14f), (_e959 * 6f));
let _e1129 = noise_f((&param_110));
param_111 = vec2<f32>((_e990 + (0.8f * _e1129)), ((_e959 * 2f) + 20f));
let _e1135 = noise_f((&param_111));
let _e1139 = given.uLow;
let _e1143 = given.uLevel;
param_112 = (((0.3f + (0.45f * _e1139)) + (0.15f * _e1143)) * _e650);
let _e1147 = lfHot_f((&param_112));
param_113 = 0.045f;
param_114 = 0f;
param_115 = abs((_e1135 - 0.5f));
let _e1148 = lfS_f((&param_113), (&param_114), (&param_115));
phi_7468_ = (_e1088 + (((_e1147 * _e1148) * _e1124) * (0.2f + _e1011)));
}
let _e1155 = phi_7468_;
phi_7467_ = _e1155;
phi_7457_ = 0i;
loop {
let _e1157 = phi_7467_;
let _e1159 = phi_7457_;
local_3 = _e1157;
if (_e1159 < 5i) {
let _e1161 = f32(_e1159);
let _e1164 = foot[_e1159][2u];
let _e1170 = lv[_e1159];
let _e1174 = given.uLow;
let _e1179 = here[_e1159];
if (_e1179 < 0.01f) {
phi_7569_ = _e1157;
continue;
}
let _e1181 = here[_e1159];
let _e1190 = ((((0.013f * _e1164) * (1.15f - (0.5f * _e959))) * ((1f + (0.5f * _e1170)) + (0.4f * _e1174))) * (_e1181 * ((1f + (1.3f * max(_e1100, 0f))) + (0.6f * max(-(_e1108), 0f)))));
let _e1193 = foot[_e1159][0u];
let _e1199 = (_e1161 * 7f);
param_116 = vec2<f32>((_e959 * 3.2f), _e1199);
let _e1201 = noise_f((&param_116));
param_117 = 0f;
param_118 = 0.2f;
param_119 = _e959;
let _e1204 = lfS_f((&param_117), (&param_118), (&param_119));
let _e1206 = ((_e1193 + (_e959 * (0.16f + (0.05f * _e1161)))) + ((0.11f * (_e1201 - 0.5f)) * _e1204));
let _e1209 = given.uOwn[1i];
phi_7525_ = _e1206;
if (_e1209 > 0f) {
let _e1211 = foot[_e1159][0u];
param_120 = 0f;
param_121 = 1f;
param_122 = _e959;
let _e1215 = lfS_f((&param_120), (&param_121), (&param_122));
param_123 = vec2<f32>((_e959 * 5f), _e1199);
let _e1219 = noise_f((&param_123));
param_124 = 0f;
param_125 = 0.2f;
param_126 = _e959;
let _e1222 = lfS_f((&param_124), (&param_125), (&param_126));
param_127 = 1f;
param_128 = 0.7f;
param_129 = _e959;
let _e1224 = lfS_f((&param_127), (&param_128), (&param_129));
phi_7525_ = mix(_e1206, (mix(_e1211, (0.22f + ((_e1161 - 2f) * 0.012f)), _e1215) + (((0.04f * (_e1219 - 0.5f)) * _e1222) * _e1224)), _e1209);
}
let _e1229 = phi_7525_;
let _e1230 = (*p_8)[0u];
let _e1231 = (_e1230 - _e1229);
if (abs(_e1231) > 0.22f) {
phi_7569_ = _e1157;
continue;
}
let _e1234 = foot[_e1159][2u];
param_130 = 0.75f;
param_131 = 0.1f;
param_132 = _e959;
let _e1236 = lfS_f((&param_130), (&param_131), (&param_132));
let _e1242 = (((0.04f * _e1234) * _e1236) * select(0.5f, 1f, ((_e1159 == 1i) || (_e1159 == 4i))));
let _e1250 = (*p_8)[0u];
param_133 = vec2<f32>((_e1250 * 50f), ((_e959 * 14f) + _e1161));
let _e1255 = noise_f((&param_133));
let _e1258 = (0.5f * _e1190);
let _e1261 = lfOut;
let _e1265 = (min(abs((_e1231 - _e1242)), abs((_e1231 + (_e1242 * 0.7f)))) + (((0.9f * _e1190) * (_e1255 - 0.5f)) + ((_e1258 * (_e1011 - 0.5f)) * (1f - _e1261))));
let _e1267 = lfOut;
let _e1272 = lfOut;
param_134 = ((_e1190 + _e646) + (_e1258 * _e1267));
param_135 = ((_e1190 - _e646) - ((0.4f * _e1190) * _e1272));
param_136 = _e1265;
let _e1275 = lfS_f((&param_134), (&param_135), (&param_136));
let _e1278 = clamp((1f - (_e1265 / _e1190)), 0f, 1f);
let _e1279 = (_e1231 / _e1190);
let _e1287 = given.uTravel;
param_137 = vec2<f32>(((_e1279 * 0.7f) + (_e1161 * 9f)), (((_e959 * 16f) * (0.5f + _e642)) + (_e1287 * 0.12f)));
let _e1291 = noise_f((&param_137));
param_138 = 0.42f;
param_139 = 0.66f;
param_140 = _e1291;
let _e1292 = lfS_f((&param_138), (&param_139), (&param_140));
let _e1294 = given.uCue;
let _e1296 = (_e959 - (_e1294 * 0.55f));
param_141 = 0f;
param_142 = 0.5f;
param_143 = _e1294;
let _e1297 = lfS_f((&param_141), (&param_142), (&param_143));
if (_e1296 > 0f) {
phi_7528_ = exp((_e1296 * -1.2f));
} else {
phi_7528_ = exp(((-(_e1296) * _e1296) * 60f));
}
let _e1307 = phi_7528_;
let _e1308 = (_e1297 * _e1307);
let _e1309 = lfDye;
let _e1310 = lfOut;
if ((_e1309 + _e1310) > 0f) {
let _e1314 = table_1[_e1159];
let _e1317 = given.uKind[_e1314];
let _e1319 = table_1[_e1159];
let _e1322 = given.uKind[_e1319];
lfTone = (((_e1317 * _e1322) * 1.5f) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
let _e1330 = lv[_e1159];
let _e1342 = lv[_e1159];
let _e1347 = (*p_8)[0u];
param_144 = vec2<f32>((_e1347 * 30f), _e1161);
let _e1350 = noise_f((&param_144));
param_145 = 0.98f;
param_146 = 0.7f;
param_147 = (_e959 + (0.15f * _e1350));
let _e1353 = lfS_f((&param_145), (&param_146), (&param_147));
let _e1356 = fire[_e1159];
param_148 = (((((((0.3f + (0.3f * _e1278)) + ((0.2f + (0.35f * _e1278)) * _e1330)) + (0.1f * exp((_e959 * -9f)))) + _e654) + (0.7f * _e1308)) * _e650) - (_e1292 * (0.28f - (0.1f * _e1342))));
let _e1372 = lfHot_f((&param_148));
let _e1374 = tin[_e1159];
let _e1375 = (_e1372 * _e1374);
let _e1376 = lfOut;
phi_7540_ = _e1375;
if (_e1376 > 0f) {
let _e1378 = lfDay;
let _e1386 = given.uTime;
param_149 = vec2<f32>(((_e1279 * 2.2f) + (_e1161 * 5f)), ((_e991 * 40f) + (_e1386 * 1.1f)));
let _e1390 = noise_f((&param_149));
param_150 = 0.25f;
param_151 = 0.8f;
param_152 = ((_e1390 * 0.6f) + (0.4f * _e1278));
let _e1394 = lfS_f((&param_150), (&param_151), (&param_152));
let _e1398 = lv[_e1159];
let _e1402 = lfTone;
let _e1403 = lv[_e1159];
let _e1408 = lfOut;
phi_7540_ = mix(_e1375, (((mix(vec3<f32>(0.5f, 0.56f, 0.62f), vec3<f32>(1f, 1f, 1f), vec3(_e1378)) * (0.12f + (0.75f * _e1394))) * (0.4f + (0.8f * _e1398))) + (_e1402 * (0.08f + (0.6f * _e1403)))), vec3(_e1408));
}
let _e1412 = phi_7540_;
phi_7543_ = _e1412;
if _e1109 {
phi_7543_ = (_e1412 * (1f - (0.35f * _e1108)));
}
let _e1417 = phi_7543_;
phi_7569_ = mix((_e1157 + ((((_e1356 * (0.3f + _e1308)) * exp(((-(_e1265) / _e1190) * 0.55f))) * (0.06f + (0.8f * clamp((0.2f + (_e1008 * 1.6f)), 0f, 1f)))) * _e1016)), _e1417, vec3((_e1275 * _e1353)));
continue;
} else {
break;
}
continuing {
let _e1421 = phi_7569_;
phi_7467_ = _e1421;
phi_7457_ = (_e1159 + 1i);
}
}
let _e1423 = lfDay;
param_153 = 0f;
param_154 = 0.4f;
param_155 = (_e642 + 0.1f);
let _e1427 = lfS_f((&param_153), (&param_154), (&param_155));
let _e1430 = local_3;
phi_7492_ = mix(_e953, mix(mix(vec3<f32>(0.012f, 0.018f, 0.033f), _e953, vec3(_e1423)), _e1430, vec3(_e1427)), vec3(_e965));
}
let _e1435 = phi_7492_;
let _e1436 = (*p_8)[1u];
let _e1437 = min(_e640, 0f);
param_156 = _e646;
param_157 = _e960;
param_158 = (_e1436 - _e1437);
let _e1439 = lfS_f((&param_156), (&param_157), (&param_158));
phi_7500_ = _e1435;
if (_e1439 > 0f) {
let _e1441 = (*p_8)[1u];
let _e1443 = max(-(_e1441), 0.002f);
let _e1446 = (*p_8)[0u];
let _e1452 = given.uTime;
let _e1453 = (_e1452 * 0.3f);
let _e1455 = vec2<f32>(((_e1446 / (_e1443 + 0.07f)) * 2f), ((log((_e1443 + 0.004f)) * 13f) + _e1453));
let _e1456 = lfGlass;
let _e1459 = given.uOwn[4i];
let _e1461 = max(-(_e1459), 0f);
param_159 = 0f;
param_160 = 0.05f;
param_161 = _e1443;
let _e1462 = lfS_f((&param_159), (&param_160), (&param_161));
let _e1463 = (_e1461 > 0f);
phi_7469_ = _e1455;
if _e1463 {
phi_7469_ = (_e1455 * (1f - (0.45f * _e1461)));
}
let _e1468 = phi_7469_;
param_162 = (_e1468 + vec2<f32>((_e1452 * 0.12f), 0f));
let _e1472 = lfVal_f((&param_162));
param_163 = ((_e1468 * vec2<f32>(2.7f, 2.3f)) - vec2<f32>((_e1452 * 0.2f), 4f));
let _e1477 = lfVal_f((&param_163));
param_164 = ((_e1468 * vec2<f32>(6.5f, 5.5f)) + vec2<f32>(_e1453, 9f));
let _e1481 = lfVal_f((&param_164));
let _e1487 = mix(0.5f, (((0.5f * _e1472) + (0.36f * _e1477)) + (0.14f * _e1481)), _e1462);
let _e1488 = (_e1456 > 0f);
phi_7470_ = _e1487;
if _e1488 {
phi_7470_ = mix(_e1487, (0.57f + (0.1f * (_e1487 - 0.5f))), _e1456);
}
let _e1494 = phi_7470_;
phi_7471_ = _e1494;
if _e1463 {
phi_7471_ = mix(_e1494, clamp(((0.5f + (1.1f * (_e1472 - 0.5f))) + (0.5f * (_e1477 - 0.5f))), 0f, 1f), _e1461);
}
let _e1504 = phi_7471_;
param_165 = 0.46f;
param_166 = 0.68f;
param_167 = _e1504;
let _e1505 = lfS_f((&param_165), (&param_166), (&param_167));
param_168 = 0.5f;
param_169 = -0.8f;
let _e1512 = (*p_8)[0u];
param_170 = _e1512;
let _e1513 = lfS_f((&param_168), (&param_169), (&param_170));
let _e1515 = ((vec3<f32>(0.003f, 0.006f, 0.011f) + (vec3<f32>(0.016f, 0.026f, 0.045f) * exp((_e1443 * -9f)))) + ((vec3<f32>(0.012f, 0.018f, 0.026f) * _e1505) * _e1513));
let _e1516 = lfDay;
phi_7472_ = _e1515;
if (_e1516 > 0f) {
let _e1520 = given.uKind[0i];
let _e1539 = given.uLevel;
let _e1543 = lfDay;
phi_7472_ = mix(_e1515, (mix((((_e1520 * _e1520) * 0.35f) + vec3<f32>(0.04f, 0.04f, 0.04f)), ((_e633 * 0.8f) + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(clamp(((0.2f + ((0.8f * _e1505) * exp((_e1443 * -1.5f)))) + (0.5f * exp((_e1443 * -7f)))), 0f, 1f))) * (0.8f + (0.2f * _e1539))), vec3((_e1543 * 0.95f)));
}
let _e1548 = phi_7472_;
phi_7475_ = _e1548;
if _e1463 {
let _e1554 = lfDay;
param_171 = 0.72f;
param_172 = 0.86f;
param_173 = (_e1504 + (0.15f * (_e1481 - 0.5f)));
let _e1561 = lfS_f((&param_171), (&param_172), (&param_173));
param_174 = 0.02f;
param_175 = 0.2f;
param_176 = _e1443;
let _e1563 = lfS_f((&param_174), (&param_175), (&param_176));
phi_7475_ = ((_e1548 * (1f + (_e1461 * (3.4f * (_e1472 - 0.45f))))) + ((((mix(vec3<f32>(0.05f, 0.06f, 0.075f), vec3<f32>(0.75f, 0.75f, 0.75f), vec3(_e1554)) * _e1461) * _e1561) * _e1563) * 0.8f));
}
let _e1568 = phi_7475_;
phi_7476_ = _e1568;
if _e904 {
let _e1569 = (*p_8)[0u];
let _e1581 = (((_e1569 + 0.42f) + ((_e1504 - 0.5f) * (0.05f + (0.4f * _e1443)))) / (0.02f + ((0.12f * _e1443) * (1f - (0.6f * _e1456)))));
let _e1585 = given.uKind[3i];
let _e1598 = given.uLevel;
let _e1602 = lfDay;
phi_7476_ = (_e1568 + ((((((((_e1585 * _e1585) * 0.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * -(_e903)) * exp((-(_e1581) * _e1581))) * (0.1f + (1.2f * _e1505))) * (0.6f + (0.4f * _e1598))) * (1f - _e1602)));
}
let _e1607 = phi_7476_;
phi_7482_ = _e1607;
if _e1488 {
let _e1608 = (*p_8)[0u];
param_177 = (_e1608 + (0.01f * (_e1477 - 0.5f)));
let _e1612 = lfTop_f((&param_177));
let _e1614 = (*p_8)[1u];
param_178 = _e646;
param_179 = (-4.8f / _e645);
param_180 = ((((2f * _e1437) - _e1614) * 0.9f) - _e1612);
let _e1620 = lfS_f((&param_178), (&param_179), (&param_180));
param_181 = 0f;
param_182 = 0.02f;
param_183 = (_e1612 - _e640);
let _e1623 = lfS_f((&param_181), (&param_182), (&param_183));
phi_7482_ = (_e1607 * (1f - (((0.6f * _e1456) * _e1620) * _e1623)));
}
let _e1628 = phi_7482_;
phi_7481_ = _e1628;
phi_7477_ = 0i;
loop {
let _e1630 = phi_7481_;
let _e1632 = phi_7477_;
local_5 = _e1630;
local_16 = _e1630;
if (_e1632 < 5i) {
let _e1636 = foot[_e1632][1u];
let _e1637 = (*p_8)[1u];
let _e1639 = max((_e1636 - _e1637), 0f);
let _e1640 = (*p_8)[0u];
let _e1643 = foot[_e1632][0u];
let _e1649 = ((_e1640 - _e1643) + ((_e1504 - 0.5f) * (0.06f + (0.5f * _e1639))));
let _e1652 = foot[_e1632][2u];
let _e1655 = ((0.022f * _e1652) + (0.16f * _e1639));
phi_7522_ = _e1655;
if _e1488 {
phi_7522_ = (_e1655 * (1f - ((0.6f * _e1456) * clamp((_e1639 * 4f), 0f, 1f))));
}
let _e1663 = phi_7522_;
let _e1667 = (_e1649 * _e1649);
let _e1672 = clamp((1f - (_e1667 / ((3f * _e1663) * _e1663))), 0f, 1f);
let _e1674 = foot[_e1632][2u];
let _e1677 = (1f / (1f + ((_e1667 * 9f) / _e1674)));
let _e1679 = fire[_e1632];
let _e1684 = given.uHigh;
let _e1692 = foot[_e1632][1u];
let _e1693 = (*p_8)[1u];
param_184 = -0.03f;
param_185 = 0.01f;
param_186 = (_e1692 - _e1693);
let _e1695 = lfS_f((&param_184), (&param_185), (&param_186));
local_14 = (_e1630 + ((_e1679 * exp((_e1639 * -4.8f))) * ((((_e1672 * _e1672) * (0.08f + ((1.5f * _e1505) * (1f + (((2.5f * _e1684) * _e1481) * _e1481))))) * _e1695) + ((_e1677 * _e1677) * (0.015f + (0.09f * _e1505))))));
continue;
} else {
break;
}
continuing {
let _e2121 = local_14;
phi_7481_ = _e2121;
phi_7477_ = (_e1632 + 1i);
}
}
let _e1705 = (*p_8)[1u];
let _e1706 = (_e640 - _e1705);
let _e2132 = local_16;
phi_7494_ = _e2132;
if ((_e1706 < 0.06f) && (_e642 > 0f)) {
let _e1711 = (*p_8)[0u];
let _e1714 = (*p_8)[0u];
param_187 = vec2<f32>((_e1714 * 6f), 0f);
let _e1717 = noise_f((&param_187));
let _e1721 = (0.5f * sin((((_e1452 * 0.5f) + (_e1711 * 5f)) + (3f * _e1717))));
param_188 = 0.016f;
param_189 = 0f;
param_190 = abs((_e1706 - ((0.014f * _e642) * (_e1721 + 0.9f))));
let _e1728 = lfS_f((&param_188), (&param_189), (&param_190));
let _e1730 = (*p_8)[0u];
let _e1732 = (*p_8)[1u];
let _e1735 = (*p_8)[1u];
let _e1737 = (*p_8)[0u];
param_191 = vec2<f32>(((_e1730 * 38f) + (_e1732 * 60f)), ((_e1735 * 130f) + (3f * sin((_e1737 * 41f)))));
let _e1743 = noise_f((&param_191));
param_192 = 0.3f;
param_193 = 0.75f;
param_194 = _e1743;
let _e1744 = lfS_f((&param_192), (&param_193), (&param_194));
let _e1746 = lfDay;
phi_7479_ = (vec3<f32>(0.02f, 0.03f, 0.045f) + vec3((_e1746 * 0.6f)));
phi_7478_ = 0i;
loop {
let _e1754 = phi_7479_;
let _e1756 = phi_7478_;
local_4 = _e1754;
if (_e1756 < 5i) {
let _e1758 = (*p_8)[0u];
let _e1761 = foot[_e1756][0u];
let _e1762 = (_e1758 - _e1761);
let _e1764 = fire[_e1756];
local_15 = (_e1754 + (_e1764 * exp(((-(_e1762) * _e1762) * 160f))));
continue;
} else {
break;
}
continuing {
let _e2126 = local_15;
phi_7479_ = _e2126;
phi_7478_ = (_e1756 + 1i);
}
}
let _e1773 = local_4;
let _e1776 = given.uKeys;
let _e1781 = local_5;
phi_7494_ = (_e1781 + ((_e1773 * (((_e1728 * _e642) * _e1744) * (1f + (1.5f * _e1461)))) * (1.2f + (3f * _e1776))));
}
let _e1784 = phi_7494_;
phi_7500_ = mix(_e1435, _e1784, vec3(_e1439));
}
let _e1788 = phi_7500_;
phi_7497_ = vec3<f32>(0f, 0f, 0f);
phi_7496_ = 0f;
phi_7495_ = 0i;
loop {
let _e1790 = phi_7497_;
let _e1792 = phi_7496_;
let _e1794 = phi_7495_;
local_6 = _e1792;
local_7 = _e1792;
local_8 = _e1792;
local_9 = _e1792;
local_10 = _e1792;
local_11 = _e1790;
local_12 = _e1790;
if (_e1794 < 5i) {
let _e1796 = (*p_8)[1u];
let _e1799 = foot[_e1794][1u];
let _e1803 = foot[_e1794][2u];
let _e1804 = ((_e1796 - _e1799) / _e1803);
if (_e1804 < -0.06f) {
phi_7572_ = _e1790;
phi_7571_ = _e1792;
continue;
}
let _e1806 = max(_e1804, 0f);
let _e1809 = foot[_e1794][0u];
let _e1810 = foot[_e1794][2u];
let _e1812 = (0.5f * _e1806);
let _e1818 = foot[_e1794][2u];
let _e1820 = given.uSpace;
let _e1825 = (_e1818 * (0.045f + ((0.3f + (0.1f * _e1820)) * _e1806)));
phi_7510_ = _e1825;
if (_e903 > 0f) {
phi_7510_ = (_e1825 * (1f + (0.7f * _e903)));
}
let _e1831 = phi_7510_;
let _e1832 = (*p_8)[0u];
let _e1834 = ((_e1832 - (_e1809 - (_e1810 * (_e1806 * (0.32f + _e1812))))) / _e1831);
let _e1838 = clamp((1f - ((0.28f * _e1834) * _e1834)), 0f, 1f);
let _e1841 = exp((_e1806 * -1.4f));
let _e1842 = (_e1841 * _e1841);
if (_e1838 <= 0f) {
phi_7572_ = _e1790;
phi_7571_ = _e1792;
continue;
}
param_195 = -0.06f;
param_196 = 0.02f;
param_197 = _e1804;
let _e1846 = lfS_f((&param_195), (&param_196), (&param_197));
if (_e1794 == 2i) {
phi_7512_ = 0.65f;
} else {
let _e1851 = lv[_e1794];
phi_7512_ = (0.5f + (0.5f * _e1851));
}
let _e1855 = phi_7512_;
let _e1858 = here[_e1794];
let _e1866 = lfOut;
let _e1872 = given.uOwn[1i];
let _e1881 = ((((((_e1838 * _e1838) * _e1838) * _e1846) * _e1841) * _e1855) * (((((_e1858 * (1f + (0.8f * max(_e903, 0f)))) * (1f + min(_e903, 0f))) * (1f - (0.55f * _e1866))) * (1f - (0.75f * max(_e1872, 0f)))) * (1f + (0.5f * min(_e1872, 0f)))));
let _e1884 = fire[_e1794];
let _e1891 = given.uMic;
phi_7572_ = (_e1790 + (((_e1884 * _e1881) * (((_e1842 * _e1842) * 1.9f) + 0.035f)) * (1f + (0.6f * _e1891))));
phi_7571_ = (_e1792 + _e1881);
continue;
} else {
break;
}
continuing {
let _e1897 = phi_7572_;
let _e1899 = phi_7571_;
phi_7497_ = _e1897;
phi_7496_ = _e1899;
phi_7495_ = (_e1794 + 1i);
}
}
let _e1902 = local_6;
phi_7508_ = _e1788;
if (_e1902 > 0.01f) {
let _e1904 = (*p_8)[0u];
let _e1906 = (*p_8)[1u];
let _e1909 = (*p_8)[1u];
let _e1913 = given.uTime;
let _e1918 = (vec2<f32>(((_e1904 * 6.5f) + (_e1906 * 2f)), (_e1909 * 6.5f)) + vec2<f32>((_e1913 * 0.05f), (_e1913 * -0.11f)));
let _e1927 = (_e1918 + (sin(((_e1918.yx * 1.7f) + (sin((_e1918 * 0.9f)) * 2f))) * 0.16f));
param_198 = _e1927;
let _e1928 = lfPuff_f((&param_198));
pu = _e1928;
let _e1930 = pu[0u];
let _e1932 = pu[1u];
param_199 = (_e1927 + vec2<f32>(0.16f, -0.2f));
let _e1934 = lfBig_f((&param_199));
let _e1936 = pu[0u];
let _e1937 = pu[1u];
let _e1941 = ((_e1932 - _e1934) + (1.2f * ((_e1936 - _e1937) - 0.1f)));
let _e1943 = local_7;
param_200 = 0.38f;
param_201 = 0.74f;
param_202 = ((_e1943 * 1.35f) + ((_e1930 - 0.4f) * 0.9f));
let _e1948 = lfS_f((&param_200), (&param_201), (&param_202));
let _e1951 = clamp((0.4f + (_e1941 * 1.9f)), 0f, 1f);
let _e1953 = local_8;
let _e1955 = local_9;
let _e1957 = local_10;
let _e1960 = local_11;
let _e1961 = (_e1960 / vec3<f32>(_e1953, _e1955, _e1957));
let _e1977 = ((mix(_e1961, (vec3<f32>(1f, 0.7f, 0.58f) * dot(_e1961, vec3<f32>(0.6f, 0.3f, 0.1f))), vec3<f32>(0.32f, 0.32f, 0.32f)) * (0.06f + ((1.9f * _e1951) * _e1951))) + ((vec3<f32>(0.03f, 0.04f, 0.06f) * (0.35f + (1.3f * clamp((0.5f - (_e1941 * 1.8f)), 0f, 1f)))) * (0.5f + _e1930)));
let _e1978 = lfDay;
let _e1979 = lfNight;
phi_7502_ = _e1948;
phi_7501_ = _e1977;
if ((_e1978 + _e1979) > 0f) {
let _e1984 = given.uKind[2i];
let _e1996 = lfDay;
let _e1999 = lfNight;
let _e2003 = lfNight;
phi_7502_ = (_e1948 * (1f - (0.4f * _e2003)));
phi_7501_ = (mix(_e1977, ((mix(vec3<f32>(0.95f, 0.93f, 0.9f), ((_e1984 * _e1984) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.45f + (0.95f * clamp((0.45f + (_e1941 * 1.6f)), 0f, 1f)))) + (_e1961 * 0.5f)), vec3(_e1996)) * (1f - (0.7f * _e1999)));
}
let _e2008 = phi_7502_;
let _e2010 = phi_7501_;
let _e2015 = local_12;
phi_7508_ = (mix(_e1788, _e2010, vec3((_e2008 * 0.93f))) + (_e2015 * 0.08f));
}
let _e2019 = phi_7508_;
let _e2021 = given.uHits;
let _e2022 = (_e2021 > 0.01f);
phi_6360_ = _e2022;
if _e2022 {
let _e2023 = (*p_8);
let _e2025 = foot[2i];
phi_6360_ = (length((_e2023 - _e2025.xy)) < 0.4f);
}
let _e2031 = phi_6360_;
phi_7509_ = _e2019;
if _e2031 {
let _e2032 = (1.12f - _e2021);
phi_7505_ = 0f;
phi_7504_ = 0i;
loop {
let _e2034 = phi_7505_;
let _e2036 = phi_7504_;
local_13 = _e2034;
if (_e2036 < 14i) {
param_203 = vec2<f32>(f32(_e2036), 3f);
let _e2040 = hash22_f((&param_203));
h_1 = _e2040;
let _e2042 = foot[2i];
let _e2045 = h_1[0u];
let _e2049 = h_1[1u];
let _e2059 = (*p_8);
let _e2061 = length((_e2059 - ((_e2042.xy + (vec2<f32>(((_e2045 - 0.5f) * 0.34f), (0.14f + (0.3f * _e2049))) * _e2032)) - vec2<f32>(0f, ((0.26f * _e2032) * _e2032)))));
let _e2062 = h_1[1u];
local_17 = (_e2034 + ((0.0000035f * (0.5f + _e2062)) / ((_e2061 * _e2061) + 0.000006f)));
continue;
} else {
break;
}
continuing {
let _e2154 = local_17;
phi_7505_ = _e2154;
phi_7504_ = (_e2036 + 1i);
}
}
param_204 = 1f;
let _e2070 = lfHot_f((&param_204));
let _e2072 = tin[2i];
let _e2075 = local_13;
param_205 = 0f;
param_206 = 0.1f;
param_207 = _e2021;
let _e2079 = lfS_f((&param_205), (&param_206), (&param_207));
phi_7509_ = (_e2019 + (((((_e2070 * _e2072) * _e2075) * _e2021) * 2f) * _e2079));
}
let _e2083 = phi_7509_;
param_208 = _e2083;
let _e2084 = screenOf_f((&param_208));
return _e2084;
}
fn lfSparks_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var q_4: vec2<f32>;
var h_2: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
let _e455 = (*p_9);
q_4 = (_e455 * 19f);
let _e458 = q_4[1u];
let _e461 = given.uTime;
let _e467 = q_4[0u];
q_4[0u] = (_e467 + (0.3f * sin(((_e458 * 0.9f) + (_e461 * 0.3f)))));
let _e470 = q_4[1u];
q_4[1u] = (_e470 - (_e461 * 0.45f));
let _e472 = q_4;
let _e473 = floor(_e472);
param_209 = _e473;
let _e474 = lfHash_f((&param_209));
param_210 = (_e473 + vec2<f32>(41.7f, 41.7f));
let _e476 = lfHash_f((&param_210));
let _e477 = vec2<f32>(_e474, _e476);
h_2 = _e477;
let _e478 = q_4;
let _e483 = length((((_e478 - _e473) - vec2<f32>(0.2f, 0.2f)) - (_e477 * 0.6f)));
let _e485 = h_2[0u];
let _e489 = h_2[1u];
let _e495 = h_2[0u];
let _e497 = h_2[1u];
return ((step(0.6f, fract(((_e495 * 17f) + (_e497 * 5f)))) * (0.5f + (0.5f * sin(((_e461 * (0.8f + _e485)) + (6.2831855f * _e489)))))) * exp(((-(_e483) * _e483) * 260f)));
}
fn lfSkin_f(x_4: ptr<function, vec2<f32>>, e: ptr<function, f32>, n: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_211: f32;
var q_5: vec2<f32>;
var wob: vec3<f32>;
var param_212: vec2<f32>;
var w2_: vec3<f32>;
var param_213: vec2<f32>;
var g1_: vec3<f32>;
var param_214: f32;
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
var param_226: vec2<f32>;
var phi_7140_: vec2<f32>;
var phi_7141_: vec2<f32>;
let _e474 = lfId;
param_211 = ((_e474 - 0.5f) * 2.6f);
let _e477 = rot_f((&param_211));
let _e478 = (*x_4);
let _e479 = lfC;
q_5 = (_e477 * (_e478 - _e479));
let _e482 = (*x_4);
let _e484 = lfId;
param_212 = ((_e482 * 2.3f) + vec2((_e484 * 40f)));
let _e488 = lfNoise_f((&param_212));
wob = _e488;
let _e489 = (*x_4);
param_213 = (_e489 * 6.5f);
let _e491 = lfNoise_f((&param_213));
w2_ = _e491;
param_214 = 0.6f;
let _e492 = rot_f((&param_214));
let _e493 = (*x_4);
param_215 = ((_e492 * _e493) * 40f);
let _e496 = lfNoise_f((&param_215));
g1_ = _e496;
let _e497 = wob;
let _e499 = (_e497.yz * 2.3f);
wob[1u] = _e499.x;
wob[2u] = _e499.y;
let _e504 = w2_;
let _e506 = (_e504.yz * 6.5f);
w2_[1u] = _e506.x;
w2_[2u] = _e506.y;
let _e511 = lfId;
let _e515 = (1.2f + (1.5f * fract((_e511 * 13f))));
let _e516 = lfId;
let _e519 = mix(33f, 52f, fract((_e516 * 29f)));
let _e521 = q_5[1u];
let _e523 = q_5[0u];
let _e525 = q_5[0u];
let _e529 = wob[0u];
let _e533 = w2_[0u];
let _e536 = (_e519 * (((_e521 + ((_e515 * _e523) * _e525)) + (0.34f * _e529)) + (0.07f * _e533)));
let _e537 = sin(_e536);
let _e538 = lfGlass;
let _e541 = given.uOwn[1i];
param_216 = 0.14f;
param_217 = 0.42f;
let _e547 = wob[0u];
param_218 = _e547;
let _e548 = lfS_f((&param_216), (&param_217), (&param_218));
param_219 = 0.03f;
param_220 = 0.2f;
let _e550 = (*e);
param_221 = _e550;
let _e551 = lfS_f((&param_219), (&param_220), (&param_221));
let _e555 = (*px);
let _e556 = (*px);
let _e562 = ((((1f - (0.97f * max(_e538, clamp(_e541, 0f, 1f)))) * 0.72f) * (0.3f + ((0.7f * _e548) * _e551))) / (1f + ((((_e555 * _e556) * _e519) * _e519) * 0.6f)));
let _e571 = q_5[0u];
let _e575 = wob;
let _e576 = _e575.yz;
let _e579 = w2_;
let _e580 = _e579.yz;
let _e584 = (*e);
let _e586 = wob[0u];
let _e589 = w2_[0u];
let _e591 = (((30f * _e584) + (4f * _e586)) + (1.5f * _e589));
let _e592 = sin(_e591);
let _e593 = (*e);
let _e594 = (*e);
let _e597 = (1f + ((_e593 * _e594) * 160f));
let _e600 = (*px);
let _e601 = (*px);
let _e616 = (*n);
let _e620 = (((((vec2<f32>(((2f * _e515) * _e571), 1f) * _e477) + (_e576 * 0.34f)) + (_e580 * 0.07f)) * (((_e562 * cos(_e536)) * _e537) / sqrt(((_e537 * _e537) + 0.006f)))) + ((((_e576 * 4f) + (_e580 * 1.5f)) - (_e616 * 30f)) * (((((0.024f / _e597) / (1f + ((_e600 * _e601) * 500f))) * cos(_e591)) * _e592) / sqrt(((_e592 * _e592) + 0.015f)))));
let _e621 = lfGlass;
let _e624 = lfDay;
let _e628 = g1_;
let _e630 = (_e628.yz * ((1f - (0.93f * _e621)) * (1f - (0.6f * _e624))));
g1_[1u] = _e630.x;
g1_[2u] = _e630.y;
let _e635 = lfGlass;
let _e638 = (_e580 * (1f - (0.5f * _e635)));
w2_[1u] = _e638.x;
w2_[2u] = _e638.y;
let _e641 = lfGlass;
phi_7140_ = _e620;
if (_e641 > 0f) {
let _e643 = lfGlass;
let _e645 = wob;
phi_7140_ = (_e620 + (_e645.yz * (_e643 * 0.16f)));
}
let _e650 = phi_7140_;
let _e651 = w2_;
let _e654 = g1_;
let _e657 = (*e);
let _e658 = max(_e657, 0f);
let _e665 = (*px);
let _e666 = (*px);
let _e673 = (_e650 + ((_e651.yz * 0.03f) + (((_e654.yz * 0.2f) * (1f + (2.4f * exp((_e658 * -9f))))) / vec2((1f + ((_e665 * _e666) * 1500f))))));
param_222 = 0.013f;
param_223 = 0.004f;
let _e674 = (*px);
param_224 = _e674;
let _e675 = lfS_f((&param_222), (&param_223), (&param_224));
phi_7141_ = _e673;
if (_e675 > 0f) {
let _e677 = lfGlass;
param_225 = 0.3f;
let _e681 = rot_f((&param_225));
let _e682 = (*x_4);
param_226 = ((_e681 * _e682) * 116f);
let _e685 = lfNoise_f((&param_226));
phi_7141_ = (_e673 + (_e685.yz * ((_e675 * (1f - _e677)) * 0.24f)));
}
let _e690 = phi_7141_;
let _e691 = (*e);
let _e694 = clamp(((_e691 + 0.02f) * 6.6666665f), 0f, 1f);
let _e695 = (*n);
let _e700 = (_e690 - (((_e695 * 2.6f) * _e694) * (1f - _e694)));
return vec3<f32>(_e700.x, _e700.y, ((_e562 / _e519) * abs(_e537)));
}
fn lfCrack_f(q_6: ptr<function, vec2<f32>>, open: ptr<function, f32>) -> f32 {
var param_227: f32;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
let _e458 = lfId;
param_227 = (_e458 * 5f);
let _e460 = rot_f((&param_227));
let _e461 = (*q_6);
(*q_6) = (_e460 * _e461);
let _e463 = (*open);
if (_e463 < 0.02f) {
return -1f;
}
let _e466 = (*q_6)[1u];
let _e468 = (*q_6)[0u];
let _e471 = lfId;
param_228 = vec2<f32>(((_e468 * 8f) + 9f), (_e471 * 90f));
let _e474 = noise_f((&param_228));
let _e478 = (*q_6)[0u];
let _e481 = lfId;
param_229 = vec2<f32>(((_e478 * 30f) + 50f), (_e481 * 70f));
let _e484 = noise_f((&param_229));
let _e489 = given.uHits;
let _e491 = (0.14f * (1f - _e489));
let _e493 = (*open);
let _e496 = (*q_6)[0u];
param_230 = (0.2f + _e491);
param_231 = (_e491 + 0.030000001f);
param_232 = abs(_e496);
let _e498 = lfS_f((&param_230), (&param_231), (&param_232));
return ((((0.016f * _e493) * _e498) - 0.003f) - abs(((_e466 + (0.09f * (_e474 - 0.5f))) + (0.03f * (_e484 - 0.5f)))));
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
let _e453 = (*b_1);
let _e454 = (*a_2);
let _e457 = (*k_1);
let _e460 = clamp((0.5f + ((0.5f * (_e453 - _e454)) / _e457)), 0f, 1f);
let _e461 = (*b_1);
let _e462 = (*a_2);
let _e464 = (*k_1);
return (mix(_e461, _e462, _e460) - ((_e464 * _e460) * (1f - _e460)));
}
fn lfPoint_f(c_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_7: vec3<f32>;
let _e452 = (*c_6);
let _e456 = fract(((_e452.xyx + vec3<f32>(17f, 17f, 17f)) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
let _e461 = (_e456 + vec3(dot(_e456, (_e456.yzx + vec3<f32>(33.33f, 33.33f, 33.33f)))));
let _e467 = fract(((_e461.xxy + _e461.yzz) * _e461.zyx));
q_7 = _e467;
let _e469 = given.uTime;
let _e474 = _e467.xy;
let _e480 = ((abs((fract((((vec2<f32>(0.003f, 0.003f) + (_e467.yx * 0.008f)) * _e469) + _e474)) - vec2<f32>(0.5f, 0.5f))) * 4f) - vec2<f32>(1f, 1f));
let _e483 = given.uOwn[1i];
if (_e483 > 0f) {
let _e485 = clamp(_e483, 0f, 1f);
let _e487 = ((_e474 * 2f) - vec2<f32>(1f, 1f));
let _e493 = (*c_6)[1u];
let _e504 = mix(((vec2<f32>(0.5f, 0.5f) + (_e487 * 0.28f)) + (_e480 * 0.08f)), (vec2<f32>((0.25f + (0.5f * (_e493 - (floor((_e493 / 2f)) * 2f)))), 0.5f) + (_e487 * 0.035f)), vec2(_e485));
let _e506 = q_7[2u];
return vec3<f32>(_e504.x, _e504.y, ((0.2f * _e506) * (1f - _e485)));
}
let _e518 = ((vec2<f32>(0.5f, 0.5f) + (((_e474 * 2f) - vec2<f32>(1f, 1f)) * 0.28f)) + (_e480 * 0.08f));
let _e520 = q_7[2u];
return vec3<f32>(_e518.x, _e518.y, (0.2f * _e520));
}
fn lfPlates_f(x_5: ptr<function, vec2<f32>>) {
var q_8: vec3<f32>;
var param_233: vec2<f32>;
var q_9: vec3<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var phi_7089_: f32;
var phi_7082_: vec2<f32>;
var phi_7080_: vec2<f32>;
var phi_7076_: i32;
var phi_7098_: f32;
var phi_7096_: i32;
var phi_7102_: vec2<f32>;
var phi_7100_: vec2<f32>;
var phi_7116_: f32;
var phi_7103_: vec2<f32>;
var phi_7101_: vec2<f32>;
var phi_7078_: f32;
var phi_7077_: i32;
var phi_7091_: f32;
var phi_7093_: f32;
var phi_7090_: f32;
var phi_7083_: i32;
var local_18: vec2<f32>;
var local_19: vec2<f32>;
var local_20: f32;
var phi_7113_: f32;
var phi_7114_: f32;
var phi_7112_: f32;
var local_21: f32;
var local_22: vec2<f32>;
var local_23: vec2<f32>;
var local_24: f32;
var local_25: vec2<f32>;
var local_26: vec2<f32>;
var local_27: f32;
var local_28: vec2<f32>;
var local_29: vec2<f32>;
var local_30: f32;
var local_31: f32;
let _e459 = (*x_5);
let _e460 = floor(_e459);
let _e461 = (*x_5);
let _e462 = (_e461 - _e460);
phi_7089_ = 9f;
phi_7082_ = vec2<f32>(0f, 0f);
phi_7080_ = vec2<f32>(0f, 0f);
phi_7076_ = -1i;
loop {
let _e464 = phi_7089_;
let _e466 = phi_7082_;
let _e468 = phi_7080_;
let _e470 = phi_7076_;
local_18 = _e466;
local_19 = _e468;
local_20 = _e464;
local_22 = _e468;
local_23 = _e466;
if (_e470 <= 1i) {
phi_7098_ = _e464;
phi_7096_ = -1i;
phi_7102_ = _e466;
phi_7100_ = _e468;
loop {
let _e473 = phi_7098_;
let _e475 = phi_7096_;
let _e477 = phi_7102_;
let _e479 = phi_7100_;
local_24 = _e473;
local_25 = _e477;
local_26 = _e479;
if (_e475 <= 1i) {
let _e483 = vec2<f32>(f32(_e475), f32(_e470));
param_233 = (_e460 + _e483);
let _e485 = lfPoint_f((&param_233));
q_8 = _e485;
let _e488 = ((_e483 + _e485.xy) - _e462);
let _e491 = q_8[2u];
let _e492 = (dot(_e488, _e488) - _e491);
phi_7116_ = _e473;
phi_7103_ = _e477;
phi_7101_ = _e479;
if (_e492 < _e473) {
phi_7116_ = _e492;
phi_7103_ = _e483;
phi_7101_ = _e488;
}
let _e495 = phi_7116_;
let _e497 = phi_7103_;
let _e499 = phi_7101_;
local_27 = _e495;
local_28 = _e497;
local_29 = _e499;
continue;
} else {
break;
}
continuing {
let _e579 = local_27;
phi_7098_ = _e579;
phi_7096_ = (_e475 + 1i);
let _e583 = local_28;
phi_7102_ = _e583;
let _e586 = local_29;
phi_7100_ = _e586;
}
}
continue;
} else {
break;
}
continuing {
let _e569 = local_24;
phi_7089_ = _e569;
let _e572 = local_25;
phi_7082_ = _e572;
let _e575 = local_26;
phi_7080_ = _e575;
phi_7076_ = (_e470 + 1i);
}
}
phi_7078_ = 9f;
phi_7077_ = -1i;
phi_7091_ = 9f;
loop {
let _e503 = phi_7078_;
let _e505 = phi_7077_;
let _e507 = phi_7091_;
local_21 = _e503;
if (_e505 <= 1i) {
phi_7093_ = _e503;
phi_7090_ = _e507;
phi_7083_ = -1i;
loop {
let _e510 = phi_7093_;
let _e512 = phi_7090_;
let _e514 = phi_7083_;
local_30 = _e510;
local_31 = _e512;
if (_e514 <= 1i) {
if ((_e514 == 0i) && (_e505 == 0i)) {
phi_7114_ = _e510;
phi_7112_ = _e512;
continue;
}
let _e523 = local_18;
let _e524 = (_e523 + vec2<f32>(f32(_e514), f32(_e505)));
param_234 = (_e460 + _e524);
let _e526 = lfPoint_f((&param_234));
q_9 = _e526;
let _e529 = ((_e524 + _e526.xy) - _e462);
let _e531 = local_19;
let _e532 = (_e529 - _e531);
let _e534 = (length(_e532) + 0.0001f);
let _e537 = q_9[2u];
let _e540 = local_20;
let _e543 = (((dot(_e529, _e529) - _e537) - _e540) / (2f * _e534));
phi_7113_ = _e512;
if (_e543 < _e512) {
lfN = (_e532 / vec2(_e534));
phi_7113_ = _e543;
}
let _e548 = phi_7113_;
param_235 = _e510;
param_236 = _e543;
param_237 = 0.07f;
let _e549 = smin_f((&param_235), (&param_236), (&param_237));
phi_7114_ = _e549;
phi_7112_ = _e548;
continue;
} else {
break;
}
continuing {
let _e551 = phi_7114_;
let _e553 = phi_7112_;
phi_7093_ = _e551;
phi_7090_ = _e553;
phi_7083_ = (_e514 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e592 = local_30;
phi_7078_ = _e592;
phi_7077_ = (_e505 + 1i);
let _e596 = local_31;
phi_7091_ = _e596;
}
}
let _e557 = local_21;
lfD = _e557;
let _e558 = (*x_5);
let _e560 = local_22;
lfC = (_e558 + _e560);
let _e563 = local_23;
param_238 = ((_e460 + _e563) + vec2<f32>(7f, 7f));
let _e566 = hash21_f((&param_238));
lfId = _e566;
return;
}
fn lfShards_f(x_6: ptr<function, vec2<f32>>) -> f32 {
var param_239: vec2<f32>;
var phi_7121_: f32;
var phi_7120_: f32;
var phi_7119_: vec2<f32>;
var phi_7118_: vec2<f32>;
var phi_7117_: i32;
var phi_7126_: vec2<f32>;
var phi_7125_: f32;
var phi_7124_: f32;
var phi_7122_: i32;
var phi_7129_: vec2<f32>;
var phi_7137_: f32;
var phi_7131_: vec2<f32>;
var phi_7138_: vec2<f32>;
var phi_7136_: f32;
var phi_7134_: f32;
var phi_7130_: vec2<f32>;
var local_32: vec2<f32>;
var local_33: vec2<f32>;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: vec2<f32>;
var local_39: vec2<f32>;
var local_40: vec2<f32>;
var local_41: f32;
var local_42: f32;
var local_43: vec2<f32>;
let _e452 = (*x_6);
let _e453 = floor(_e452);
let _e454 = (*x_6);
phi_7121_ = 9f;
phi_7120_ = 9f;
phi_7119_ = vec2<f32>(1f, 1f);
phi_7118_ = vec2<f32>(2f, 2f);
phi_7117_ = -1i;
loop {
let _e457 = phi_7121_;
let _e459 = phi_7120_;
let _e461 = phi_7119_;
let _e463 = phi_7118_;
let _e465 = phi_7117_;
local_32 = _e463;
local_33 = _e461;
local_34 = _e459;
local_35 = _e457;
if (_e465 <= 1i) {
phi_7126_ = _e461;
phi_7125_ = _e459;
phi_7124_ = _e457;
phi_7122_ = -1i;
phi_7129_ = _e463;
loop {
let _e468 = phi_7126_;
let _e470 = phi_7125_;
let _e472 = phi_7124_;
let _e474 = phi_7122_;
let _e476 = phi_7129_;
local_36 = _e472;
local_37 = _e470;
local_38 = _e468;
local_39 = _e476;
if (_e474 <= 1i) {
let _e480 = vec2<f32>(f32(_e474), f32(_e465));
param_239 = (_e453 + _e480);
let _e482 = lfPoint_f((&param_239));
let _e485 = ((_e480 + _e482.xy) - (_e454 - _e453));
let _e486 = dot(_e485, _e485);
if (_e486 < _e472) {
phi_7138_ = _e485;
phi_7136_ = _e472;
phi_7134_ = _e486;
phi_7130_ = _e468;
} else {
phi_7137_ = _e470;
phi_7131_ = _e476;
if (_e486 < _e470) {
phi_7137_ = _e486;
phi_7131_ = _e485;
}
let _e490 = phi_7137_;
let _e492 = phi_7131_;
phi_7138_ = _e468;
phi_7136_ = _e490;
phi_7134_ = _e472;
phi_7130_ = _e492;
}
let _e494 = phi_7138_;
let _e496 = phi_7136_;
let _e498 = phi_7134_;
let _e500 = phi_7130_;
local_40 = _e494;
local_41 = _e496;
local_42 = _e498;
local_43 = _e500;
continue;
} else {
break;
}
continuing {
let _e534 = local_40;
phi_7126_ = _e534;
let _e537 = local_41;
phi_7125_ = _e537;
let _e540 = local_42;
phi_7124_ = _e540;
phi_7122_ = (_e474 + 1i);
let _e544 = local_43;
phi_7129_ = _e544;
}
}
continue;
} else {
break;
}
continuing {
let _e521 = local_36;
phi_7121_ = _e521;
let _e524 = local_37;
phi_7120_ = _e524;
let _e527 = local_38;
phi_7119_ = _e527;
let _e530 = local_39;
phi_7118_ = _e530;
phi_7117_ = (_e465 + 1i);
}
}
let _e504 = local_32;
let _e506 = local_33;
let _e507 = (_e504 - _e506);
let _e509 = (length(_e507) + 0.0001f);
lfN = (_e507 / vec2(_e509));
let _e513 = local_34;
let _e515 = local_35;
return ((_e513 - _e515) / (2f * _e509));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_348_: bool;
var phi_355_: bool;
var phi_362_: bool;
let _e452 = (*uv)[0u];
let _e453 = (_e452 < 0f);
phi_348_ = _e453;
if !(_e453) {
let _e455 = (*uv)[0u];
phi_348_ = (_e455 > 1f);
}
let _e458 = phi_348_;
phi_355_ = _e458;
if !(_e458) {
let _e461 = (*uv)[1u];
phi_355_ = (_e461 < 0f);
}
let _e464 = phi_355_;
phi_362_ = _e464;
if !(_e464) {
let _e467 = (*uv)[1u];
phi_362_ = (_e467 > 1f);
}
let _e470 = phi_362_;
if _e470 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e471 = (*uv);
let _e472 = textureSample(uMapT, uMapS, _e471);
return _e472;
}
fn lfCrust_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_240: f32;
var param_241: f32;
var param_242: f32;
var g: vec2<f32>;
var m: vec4<f32>;
var param_243: vec2<f32>;
var param_244: vec3<f32>;
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var x_7: vec2<f32>;
var param_247: vec2<f32>;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec2<f32>;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var n_1: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec2<f32>;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var rp: vec3<f32>;
var param_309: vec2<f32>;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var sk: vec3<f32>;
var param_320: vec2<f32>;
var param_321: f32;
var param_322: vec2<f32>;
var param_323: f32;
var N: vec3<f32>;
var param_324: vec2<f32>;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: vec2<f32>;
var R: vec3<f32>;
var param_329: vec2<f32>;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var to: vec2<f32>;
var param_336: f32;
var param_337: f32;
var param_338: vec3<f32>;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: vec2<f32>;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: f32;
var param_356: f32;
var param_357: vec2<f32>;
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: vec3<f32>;
var phi_7416_: f32;
var phi_7142_: f32;
var phi_7250_: f32;
var phi_7143_: f32;
var phi_7144_: f32;
var phi_7147_: vec2<f32>;
var phi_7148_: f32;
var phi_7166_: vec2<f32>;
var phi_7159_: f32;
var phi_7149_: f32;
var phi_7150_: f32;
var phi_7154_: f32;
var phi_7152_: f32;
var phi_7155_: f32;
var phi_7170_: f32;
var phi_7196_: f32;
var phi_7211_: f32;
var phi_7209_: vec2<f32>;
var phi_7233_: f32;
var phi_7232_: f32;
var phi_7258_: f32;
var phi_7296_: f32;
var phi_7257_: f32;
var phi_7259_: f32;
var phi_7265_: f32;
var phi_7290_: vec2<f32>;
var phi_7298_: f32;
var phi_7304_: vec3<f32>;
var phi_7303_: vec3<f32>;
var phi_7305_: vec3<f32>;
var phi_7308_: vec3<f32>;
var phi_7309_: vec3<f32>;
var phi_7315_: vec3<f32>;
var phi_7353_: f32;
var phi_7375_: vec3<f32>;
var phi_7377_: vec3<f32>;
var phi_7433_: vec3<f32>;
var phi_7431_: vec3<f32>;
var phi_7432_: vec3<f32>;
var phi_7430_: vec3<f32>;
var phi_3690_: bool;
var phi_7442_: vec3<f32>;
let _e587 = (*p_10)[1u];
let _e592 = given.uOwn[5i];
let _e593 = max(_e592, 0f);
let _e597 = (*p_10)[1u];
let _e600 = given.uTime;
let _e604 = (*p_10)[0u];
let _e611 = (*p_10)[0u];
(*p_10)[0u] = (_e611 + ((0.0016f * (clamp((_e587 + 0.5f), 0f, 1f) * (1f - _e593))) * sin((((_e597 * 70f) - (_e600 * 1.1f)) + (2f * sin((_e604 * 13f)))))));
let _e613 = (*p_10)[1u];
let _e618 = max(-(_e592), 0f);
let _e619 = (_e593 > 0f);
phi_7416_ = 0f;
phi_7142_ = (1f / max((1f - _e613), 0.2f));
if _e619 {
let _e620 = (*p_10)[1u];
let _e622 = (*p_10)[1u];
let _e625 = mix((1f - _e620), ((0.25f - _e622) * 1.75f), _e593);
param_240 = 0.075f;
param_241 = 0.06f;
param_242 = _e625;
let _e626 = lfS_f((&param_240), (&param_241), (&param_242));
phi_7416_ = _e626;
phi_7142_ = (1f / max(_e625, 0.06f));
}
let _e630 = phi_7416_;
let _e632 = phi_7142_;
let _e633 = (*p_10)[0u];
g = vec2<f32>((_e633 * _e632), _e632);
phi_7250_ = _e632;
if (_e618 > 0f) {
let _e637 = g;
let _e638 = (*p_10)[0u];
let _e639 = (*p_10)[1u];
g = mix(_e637, (vec2<f32>(_e638, (_e639 + 1f)) * 1.1f), vec2(_e618));
phi_7250_ = mix(_e632, 1.1f, _e618);
}
let _e647 = phi_7250_;
let _e648 = (*p_10)[0u];
let _e651 = (*p_10)[1u];
param_243 = clamp(vec2<f32>(((_e648 + 0.88f) * 0.5681818f), (0.5f - _e651)), vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e655 = piece_f((&param_243));
m = _e655;
let _e657 = m[3u];
let _e659 = (*p_10)[0u];
let _e661 = given.uLoop;
let _e664 = (_e659 - (1.7f * (_e661 - 0.5f)));
let _e666 = given.uLevel;
let _e667 = (0.2f * _e666);
let _e677 = clamp((clamp(_e657, 0f, 1f) + ((_e667 * exp(((-(_e664) * _e664) * 30f))) * sin((3.1415927f * _e661)))), 0f, 1f);
let _e678 = _e655.xyz;
let _e680 = m[0u];
let _e682 = m[1u];
let _e684 = m[2u];
param_244 = ((_e678 / vec3(max(max(_e680, max(_e682, _e684)), 0.02f))) + vec3<f32>(0.02f, 0.02f, 0.02f));
let _e691 = lfInk_f((&param_244));
let _e693 = m[3u];
let _e698 = mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + _e691), vec3((0.36f * clamp((_e693 * 1.5f), 0f, 1f))));
let _e700 = given.uEnergy;
let _e702 = (0.86f + (0.22f * _e700));
let _e704 = g[1u];
let _e705 = (_e704 - 0.68f);
let _e708 = (_e705 * 4.4f);
let _e713 = (0.88f * cos(_e708));
let _e714 = (0.74f + _e713);
let _e718 = (1f / sqrt((1f + (_e714 * _e714))));
let _e720 = g[0u];
let _e723 = g[1u];
let _e730 = given.uLow;
let _e733 = g;
param_245 = (_e733 * 8f);
let _e735 = noise_f((&param_245));
let _e738 = g;
param_246 = (_e738 * 26f);
let _e740 = noise_f((&param_246));
let _e744 = (((_e720 - ((-0.22f + (0.74f * _e705)) + (0.2f * sin(_e708)))) * _e718) + ((0.04f * (_e735 - 0.5f)) + (0.016f * (_e740 - 0.5f))));
let _e745 = abs(_e744);
let _e746 = (((0.115f + (0.03f * sin(((_e723 * 9f) + 1f)))) + (0.012f * _e730)) - _e745);
let _e749 = given.uOwn[7i];
phi_7143_ = _e746;
if (_e749 < 0f) {
phi_7143_ = (_e746 + (0.4f * _e749));
}
let _e754 = phi_7143_;
let _e755 = (_e754 > 0f);
let _e756 = select(2.3f, 5.6f, _e755);
let _e759 = given.uOwn[0i];
phi_7144_ = _e756;
if (_e759 != 0f) {
phi_7144_ = (_e756 * exp2((_e759 * select(0.95f, 1.15f, (_e759 > 0f)))));
}
let _e767 = phi_7144_;
let _e768 = g[1u];
let _e771 = given.uTravel;
let _e773 = ((_e768 * 1.35f) + (_e771 * 0.06f));
if _e755 {
phi_7147_ = (vec2<f32>(_e744, (_e773 * 0.62f)) * _e767);
} else {
let _e777 = g;
phi_7147_ = ((_e777 + (vec2<f32>(0.004f, 0.006f) * _e771)) * _e767);
}
let _e782 = phi_7147_;
x_7 = _e782;
let _e785 = given.uOwn[1i];
let _e787 = !(_e755);
if ((_e785 < 0f) && _e787) {
let _e792 = x_7;
x_7 = (_e792 * exp2((vec2<f32>(1.35f, -1.1f) * -(_e785))));
}
let _e794 = clamp(_e785, 0f, 1f);
let _e796 = (1f - (0.85f * _e794));
if (_e796 < 1f) {
let _e801 = x_7[1u];
x_7[1u] = (_e801 * (1f + (_e794 * 0.12750001f)));
}
let _e804 = x_7;
param_247 = ((_e804 * 1.1f) + vec2<f32>(5f, 5f));
let _e807 = noise_f((&param_247));
let _e808 = x_7;
param_248 = ((_e808 * 1.1f) + vec2<f32>(19f, 19f));
let _e811 = noise_f((&param_248));
let _e815 = x_7;
x_7 = (_e815 + ((vec2<f32>(_e807, _e811) * (0.34f * _e796)) + (sin(((_e815.yx * 5.1f) + (sin((_e815 * 3.3f)) * 2f))) * (0.05f * _e796))));
let _e826 = g;
param_249 = ((_e826 * 2.6f) + vec2<f32>((_e600 * 0.008f), 7f));
let _e831 = noise_f((&param_249));
let _e832 = x_7;
param_250 = ((_e832 * 0.75f) + vec2<f32>(13f, 13f));
let _e835 = noise_f((&param_250));
param_251 = 0.52f;
param_252 = 0.76f;
param_253 = _e835;
let _e836 = lfS_f((&param_251), (&param_252), (&param_253));
let _e839 = given.uOwn[4i];
phi_7148_ = _e836;
if (_e839 < 0f) {
phi_7148_ = mix(_e836, 1f, -(_e839));
}
let _e844 = phi_7148_;
let _e845 = lfGlass;
let _e849 = (_e844 * ((1f - _e845) * (1f - _e794)));
phi_7166_ = vec2<f32>(0f, 0f);
phi_7159_ = 9f;
if ((_e849 > 0f) && _e787) {
let _e852 = x_7;
param_254 = ((_e852 * 2.9f) + vec2<f32>(4f, 4f));
let _e855 = lfShards_f((&param_254));
let _e866 = (((_e855 - (((0.008f + ((0.04f * _e730) * _e831)) + (0.02f * _e677)) * _e849)) + (0.5f * (1f - _e849))) * 0.34482756f);
let _e867 = lfN;
param_255 = 0.09f;
param_256 = 0.02f;
param_257 = _e866;
let _e868 = lfS_f((&param_255), (&param_256), (&param_257));
phi_7166_ = (_e867 * _e868);
phi_7159_ = _e866;
}
let _e871 = phi_7166_;
let _e873 = phi_7159_;
let _e874 = x_7;
param_258 = _e874;
lfPlates_f((&param_258));
if _e755 {
phi_7149_ = ((0.04f + (0.09f * _e831)) + (0.03f * _e730));
} else {
param_259 = 0.45f;
param_260 = 0.8f;
param_261 = _e831;
let _e879 = lfS_f((&param_259), (&param_260), (&param_261));
phi_7149_ = (((0.003f + (0.03f * _e879)) + (((0.055f * _e730) * _e831) * _e831)) + (0.01f * _e677));
}
let _e889 = phi_7149_;
let _e892 = given.uOwn[3i];
phi_7154_ = _e889;
if (_e892 < 0f) {
if _e755 {
phi_7150_ = 0.1f;
} else {
phi_7150_ = (0.05f + ((0.24f * _e831) * (0.7f + (0.6f * _e730))));
}
let _e901 = phi_7150_;
phi_7154_ = (_e889 + (-(_e892) * _e901));
}
let _e905 = phi_7154_;
let _e906 = lfOut;
phi_7155_ = _e905;
if (_e906 > 0f) {
let _e908 = lfOut;
if _e755 {
phi_7152_ = 0.12f;
} else {
phi_7152_ = (0.03f + (0.05f * _e831));
}
let _e912 = phi_7152_;
phi_7155_ = (_e905 + ((_e908 * _e912) * (1f - (0.45f * _e794))));
}
let _e919 = phi_7155_;
let _e920 = lfD;
let _e921 = (_e920 - _e919);
let _e922 = lfN;
n_1 = _e922;
phi_7170_ = _e921;
if (_e873 < _e921) {
n_1 = _e871;
phi_7170_ = _e873;
}
let _e925 = phi_7170_;
phi_7196_ = _e925;
if (_e925 < 0.12f) {
param_262 = 0.12f;
param_263 = 0.05f;
param_264 = _e925;
let _e929 = lfS_f((&param_262), (&param_263), (&param_264));
let _e931 = x_7;
param_265 = (_e931 * 8f);
let _e933 = lfVal_f((&param_265));
let _e936 = x_7;
param_266 = (_e936 * 24f);
let _e938 = lfVal_f((&param_266));
phi_7196_ = (_e925 - (((1f - (0.8f * _e794)) * _e929) * ((0.055f * (_e933 - 0.5f)) + (0.035f * (_e938 - 0.5f)))));
}
let _e945 = phi_7196_;
let _e947 = ((_e754 - 0.035f) * _e767);
let _e950 = ((0.018f - abs(_e754)) * _e767);
phi_7211_ = _e945;
if (_e755 && (_e947 < _e945)) {
n_1 = vec2<f32>(sign(_e744), 0f);
phi_7211_ = _e947;
}
let _e956 = phi_7211_;
if _e755 {
phi_7209_ = vec2<f32>(1f, 0f);
} else {
phi_7209_ = (vec2<f32>(1f, (-0.74f - _e713)) * _e718);
}
let _e961 = phi_7209_;
phi_7232_ = _e956;
if (_e950 > _e956) {
n_1 = (_e961 * -(sign(_e744)));
phi_7233_ = _e950;
if _e787 {
phi_7233_ = max(_e950, ((0.03f + _e754) * _e767));
}
let _e970 = phi_7233_;
phi_7232_ = _e970;
}
let _e972 = phi_7232_;
let _e973 = (_e600 * 0.05f);
let _e975 = given.uHits;
phi_7296_ = -1f;
phi_7257_ = _e972;
if ((_e975 > 0.01f) && _e787) {
let _e978 = lfC;
let _e980 = vec2(_e767);
let _e983 = (((_e978 - vec2<f32>(0.17f, 0.17f)) / _e980) - (vec2<f32>(0.004f, 0.006f) * _e771));
param_267 = 0.26f;
param_268 = 0.16f;
param_269 = length((_e983 - vec2<f32>(0.42f, 0.9f)));
let _e986 = lfS_f((&param_267), (&param_268), (&param_269));
let _e987 = sin(_e973);
param_270 = -0.2f;
param_271 = 0.4f;
param_272 = _e987;
let _e988 = lfS_f((&param_270), (&param_271), (&param_272));
param_273 = 0.26f;
param_274 = 0.16f;
param_275 = length((_e983 - vec2<f32>(-0.4f, 0.95f)));
let _e992 = lfS_f((&param_273), (&param_274), (&param_275));
param_276 = -0.2f;
param_277 = 0.4f;
param_278 = -(_e987);
let _e994 = lfS_f((&param_276), (&param_277), (&param_278));
let _e996 = x_7;
let _e997 = lfC;
param_279 = ((_e996 - _e997) / _e980);
param_280 = ((_e975 * max((_e986 * _e988), (_e992 * _e994))) * (1f - _e849));
let _e1004 = lfCrack_f((&param_279), (&param_280));
let _e1006 = (-(_e1004) * _e767);
phi_7258_ = _e972;
if (_e1006 < _e972) {
n_1 = vec2<f32>(0.5f, 0.86f);
phi_7258_ = _e1006;
}
let _e1009 = phi_7258_;
phi_7296_ = _e1004;
phi_7257_ = _e1009;
}
let _e1011 = phi_7296_;
let _e1013 = phi_7257_;
let _e1017 = given.uRes[1u];
let _e1018 = ((_e647 * _e767) / _e1017);
param_281 = -(_e1018);
param_282 = _e1018;
param_283 = _e1013;
let _e1020 = lfS_f((&param_281), (&param_282), (&param_283));
let _e1027 = given.uTone;
let _e1032 = given.uCue;
let _e1034 = (_e705 - (0.82f * _e1032));
param_284 = 0f;
param_285 = 0.4f;
param_286 = _e1032;
let _e1035 = lfS_f((&param_284), (&param_285), (&param_286));
if (_e1034 > 0f) {
phi_7259_ = exp((_e1034 * -1.6f));
} else {
phi_7259_ = exp(((-(_e1034) * _e1034) * 40f));
}
let _e1045 = phi_7259_;
let _e1046 = (_e1035 * _e1045);
if _e755 {
phi_7265_ = 1f;
} else {
phi_7265_ = exp((_e754 * 14f));
}
let _e1050 = phi_7265_;
let _e1052 = lfDye;
let _e1053 = lfAsh;
let _e1055 = lfDay;
param_287 = 0.35f;
param_288 = 0.75f;
param_289 = _e831;
let _e1059 = lfS_f((&param_287), (&param_288), (&param_289));
let _e1061 = (((((0.2f * _e730) + (0.5f * _e677)) + (0.12f * _e666)) + (0.08f * (_e1027 - 0.5f))) + (((0.3f * _e975) * max(max(_e1052, _e1053), max(_e1055, _e593))) * _e1059));
let _e1062 = lfDye;
let _e1063 = lfOut;
if ((_e1062 + _e1063) > 0f) {
let _e1068 = given.uKind[1i];
let _e1072 = given.uKind[3i];
let _e1074 = g;
param_290 = ((_e1074 * 1.4f) + vec2<f32>(3f, 3f));
let _e1077 = noise_f((&param_290));
param_291 = 0.35f;
param_292 = 0.65f;
param_293 = _e1077;
let _e1078 = lfS_f((&param_291), (&param_292), (&param_293));
let _e1082 = m[3u];
let _e1083 = m[3u];
lfTone = ((mix(mix((_e1068 * _e1068), (_e1072 * _e1072), vec3(_e1078)), ((_e678 * _e678) / vec3(max((_e1082 * _e1083), 0.05f))), vec3((0.6f * _e677))) * 1.5f) + vec3<f32>(0.02f, 0.02f, 0.02f));
}
param_294 = (((0.36f + (0.75f * _e1061)) + ((0.3f * _e1046) * _e1050)) * _e702);
let _e1099 = lfHot_f((&param_294));
let _e1100 = (_e1099 * _e698);
phi_7303_ = vec3<f32>(0f, 0f, 0f);
if (_e1020 < 1f) {
let _e1105 = clamp((-(_e1013) / (_e919 + 0.03f)), 0f, 1f);
if _e755 {
phi_7290_ = vec2<f32>((_e744 * 34f), (_e773 * 5f));
} else {
let _e1109 = x_7;
phi_7290_ = (_e1109 * 6f);
}
let _e1112 = phi_7290_;
param_295 = (_e1112 * 0.5f);
let _e1114 = lfVal_f((&param_295));
param_296 = (_e1112 + vec2((3f * _e1114)));
let _e1118 = lfVal_f((&param_296));
param_297 = (_e1112 * 2.7f);
let _e1121 = lfVal_f((&param_297));
let _e1123 = ((0.6f * _e1118) + (0.4f * _e1121));
param_298 = ((_e1112 * vec2<f32>(1.6f, 0.8f)) + vec2((5f * _e1123)));
let _e1128 = lfVal_f((&param_298));
let _e1132 = (1f - abs(((2f * _e1128) - 1f)));
param_299 = 0.47f;
param_300 = 0.62f;
param_301 = _e1123;
let _e1149 = lfS_f((&param_299), (&param_300), (&param_301));
param_302 = 0.15f;
param_303 = 0.6f;
param_304 = _e1105;
let _e1151 = lfS_f((&param_302), (&param_303), (&param_304));
param_305 = -0.01f;
param_306 = 0.002f;
param_307 = _e1011;
let _e1161 = lfS_f((&param_305), (&param_306), (&param_307));
let _e1164 = (((((((select(0.2f, 0.3f, _e755) + ((0.36f * _e1105) * (0.35f + _e1123))) + ((0.95f * _e1061) * (0.35f + (0.65f * _e1105)))) + ((((0.12f * _e1132) * _e1132) * _e1132) * _e1105)) - (((select(0.26f, 0.36f, _e755) * _e1149) * _e1151) * (1f - (0.5f * _e1061)))) + ((0.75f * _e1046) * _e1050)) + ((0.7f * _e975) * _e1161)) * _e702);
if (_e1164 < 0.6f) {
phi_7298_ = _e1164;
} else {
phi_7298_ = (0.6f + (0.6f * (1f - exp(((0.6f - _e1164) * 1.7f)))));
}
let _e1174 = phi_7298_;
param_308 = _e1174;
let _e1175 = lfHot_f((&param_308));
let _e1176 = (_e1175 * _e698);
let _e1177 = lfOut;
phi_7304_ = _e1176;
if (_e1177 > 0f) {
let _e1180 = x_7[0u];
let _e1183 = x_7[1u];
param_309 = (vec2<f32>((_e1180 * 3f), (_e1183 * 4.5f)) + vec2<f32>((_e600 * 0.13f), (_e600 * -0.2f)));
let _e1191 = lfNoise_f((&param_309));
let _e1192 = x_7[0u];
let _e1194 = x_7[1u];
param_310 = (vec2<f32>((_e1192 * 7f), (_e1194 * 11f)) - vec2<f32>((_e600 * 0.2f), (_e600 * 0.17f)));
let _e1201 = lfNoise_f((&param_310));
rp = (_e1191 + (_e1201 * 0.5f));
let _e1205 = rp[2u];
let _e1208 = (*p_10)[1u];
let _e1213 = clamp(((0.3f + (0.1f * _e1205)) + (0.3f * clamp((_e1208 + 0.5f), 0f, 1f))), 0f, 1f);
let _e1216 = given.uKind[0i];
let _e1223 = given.uKind[1i];
let _e1227 = lfDay;
let _e1235 = lfTone;
let _e1239 = rp[0u];
param_311 = 0.55f;
param_312 = 0.95f;
param_313 = (_e1239 * 0.7f);
let _e1241 = lfS_f((&param_311), (&param_312), (&param_313));
param_314 = 0f;
param_315 = 0.5f;
param_316 = _e1105;
let _e1248 = lfS_f((&param_314), (&param_315), (&param_316));
let _e1252 = lfOut;
phi_7304_ = mix(_e1176, ((mix((((_e1216 * _e1216) * mix(0.5f, 0.13f, _e1105)) + vec3<f32>(0.004f, 0.004f, 0.004f)), (mix(vec3<f32>(0.06f, 0.09f, 0.14f), ((_e1223 * _e1223) * 0.6f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (1f + (2.2f * _e1227))), vec3(((_e1213 * _e1213) * 1.4f))) + (_e1235 * ((0.04f + (0.35f * _e677)) + ((0.3f * _e1241) * (0.2f + _e666))))) * (0.55f + (0.45f * _e1248))), vec3(_e1252));
}
let _e1256 = phi_7304_;
phi_7303_ = _e1256;
}
let _e1258 = phi_7303_;
let _e1260 = n_1[1u];
let _e1267 = clamp((-(_e1013) / ((0.04f * max(-(_e1260), 0f)) + 0.0001f)), 0f, 1f);
param_317 = 0.8f;
param_318 = 1f;
param_319 = _e1267;
let _e1271 = lfS_f((&param_317), (&param_318), (&param_319));
let _e1273 = mix((vec3<f32>(0.006f, 0.006f, 0.006f) + ((_e1100 * 0.5f) * _e1267)), _e1258, vec3(_e1271));
phi_7375_ = _e1273;
if (_e1020 > 0f) {
let _e1275 = x_7;
param_320 = _e1275;
param_321 = _e1013;
let _e1276 = n_1;
param_322 = _e1276;
param_323 = _e1018;
let _e1277 = lfSkin_f((&param_320), (&param_321), (&param_322), (&param_323));
sk = _e1277;
let _e1278 = lfAsh;
if (_e1278 > 0f) {
let _e1280 = lfAsh;
let _e1283 = sk;
let _e1285 = (_e1283.xy * (1f - (0.45f * _e1280)));
sk[0u] = _e1285.x;
sk[1u] = _e1285.y;
}
let _e1290 = sk;
let _e1292 = -(_e1290.xy);
let _e1297 = normalize(vec3<f32>(_e1292.x, _e1292.y, 0.8f).xzy);
N = _e1297;
let _e1298 = (*p_10)[0u];
let _e1300 = (*p_10)[1u];
let _e1304 = normalize(vec3<f32>(-(_e1298), 1f, (-0.9f - (_e1300 * 0.3f))));
let _e1310 = clamp(dot(_e1297, normalize((vec3<f32>(-0.6187637f, 0.35928217f, 0.69860417f) + _e1304))), 0f, 1f);
let _e1311 = (_e1310 * _e1310);
let _e1313 = (_e1311 * (_e1311 * _e1311));
let _e1315 = (*p_10)[0u];
let _e1318 = (*p_10)[1u];
let _e1324 = lfDye;
let _e1325 = lfAsh;
let _e1327 = lfDay;
phi_7305_ = vec3<f32>(0.045f, 0.042f, 0.046f);
if (((_e1324 + _e1325) + _e1327) > 0f) {
let _e1330 = lfDay;
let _e1336 = given.uKind[0i];
let _e1342 = given.uKind[2i];
let _e1345 = x_7;
param_324 = ((_e1345 * 1.3f) + vec2<f32>(31f, 31f));
let _e1348 = noise_f((&param_324));
param_325 = 0.4f;
param_326 = 0.7f;
param_327 = _e1348;
let _e1349 = lfS_f((&param_325), (&param_326), (&param_327));
let _e1352 = lfDye;
let _e1355 = x_7;
param_328 = (_e1355 * 3f);
let _e1357 = noise_f((&param_328));
let _e1364 = lfAsh;
phi_7305_ = mix(mix((vec3<f32>(0.045f, 0.042f, 0.046f) + vec3((_e1330 * 0.06f))), ((((_e1336 * _e1336) * 0.3f) + vec3<f32>(0.02f, 0.02f, 0.02f)) + (((_e1342 * _e1342) * 0.16f) * _e1349)), vec3(_e1352)), ((vec3<f32>(0.5f, 0.48f, 0.46f) * (0.8f + (0.3f * _e1357))) + ((_e678 * 0.12f) * _e677)), vec3(_e1364));
}
let _e1368 = phi_7305_;
let _e1370 = lfDay;
phi_7308_ = _e1368;
if ((_e785 > 0f) || (_e1370 > 0f)) {
let _e1373 = lfId;
let _e1378 = lfDay;
phi_7308_ = (_e1368 * mix(1f, (0.45f + (1.1f * fract((_e1373 * 3.7f)))), max((0.45f * _e1378), _e794)));
}
let _e1384 = phi_7308_;
let _e1385 = lfNight;
let _e1388 = ((vec3<f32>(0.3f, 0.42f, 0.62f) * mix(0.75f, 1.15f, clamp(((0.5f - (_e1315 * 0.5f)) + (_e1318 * 0.4f)), 0f, 1f))) * (1f - (0.8f * _e1385)));
let _e1389 = lfId;
let _e1398 = N[1u];
let _e1405 = given.uKeys;
let _e1409 = lfId;
let _e1417 = (1f - clamp(dot(_e1297, _e1304), 0f, 1f));
let _e1421 = (((_e1384 * (0.7f + (0.6f * fract((_e1389 * 3.7f))))) * (((_e1388 * clamp(dot(_e1297, vec3<f32>(-0.6187637f, 0.35928217f, 0.69860417f)), 0f, 1f)) * 2f) + ((vec3<f32>(0.1f, 0.12f, 0.2f) * _e1398) * 0.5f))) + ((((_e1388 * (_e1313 * _e1313)) * (0.26f + (0.2f * _e1405))) * (0.3f + fract((_e1409 * 5.7f)))) + ((_e1388 * 0.1f) * pow(_e1417, 4f))));
let _e1422 = lfDay;
phi_7309_ = _e1421;
if (_e1422 > 0f) {
let _e1430 = N[1u];
let _e1436 = lfDay;
phi_7309_ = mix(_e1421, (_e1384 * (((vec3<f32>(3.45f, 2.875f, 2.185f) * clamp(dot(_e1297, vec3<f32>(0.8273676f, 0.48263112f, 0.2872804f)), 0f, 1f)) * (0.8f + (0.3f * _e666))) + (vec3<f32>(0.34f, 0.42f, 0.52f) * (0.35f + (0.65f * _e1430))))), vec3(_e1436));
}
let _e1440 = phi_7309_;
let _e1441 = lfGlass;
phi_7315_ = _e1440;
if (_e1441 > 0f) {
let _e1444 = reflect(-(_e1304), _e1297);
R = _e1444;
let _e1446 = R[1u];
let _e1448 = R[1u];
let _e1453 = lfGlass;
let _e1461 = given.uKind[1i];
let _e1468 = given.uPad;
let _e1471 = lfDay;
let _e1477 = x_7;
param_329 = ((_e1444.xz * 2f) + (_e1477 * 0.25f));
let _e1480 = noise_f((&param_329));
param_330 = 0.2f;
param_331 = 0.75f;
param_332 = _e1480;
let _e1481 = lfS_f((&param_330), (&param_331), (&param_332));
phi_7315_ = (_e1440 + (((mix(vec3<f32>(0.1f, 0.14f, 0.22f), (((_e1461 * _e1461) * 0.7f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3<f32>(0.7f, 0.7f, 0.7f)) * (_e1453 * ((0.04f + (0.6f * pow(_e1417, 3f))) + (0.3f * exp(((-(_e1446) * _e1448) * 9f)))))) * ((0.5f + (0.7f * _e1468)) + (1.2f * _e1471))) * (0.35f + (1.1f * _e1481))));
}
let _e1487 = phi_7315_;
param_333 = 0f;
param_334 = 0.1f;
param_335 = _e1013;
let _e1488 = lfS_f((&param_333), (&param_334), (&param_335));
let _e1493 = n_1[0u];
let _e1494 = n_1[1u];
let _e1498 = clamp(dot(_e1297, normalize(vec3<f32>(_e1493, 0.15f, _e1494))), 0f, 1f);
let _e1503 = max(_e1013, 0f);
to = (_e961 * -(sign(_e744)));
param_336 = (((0.6f * _e702) + (0.3f * _e1061)) + (0.35f * _e1046));
let _e1520 = lfHot_f((&param_336));
if _e755 {
phi_7353_ = 0.1f;
} else {
phi_7353_ = (0.2f * exp((_e754 * 14f)));
}
let _e1525 = phi_7353_;
let _e1528 = to[0u];
let _e1530 = to[1u];
param_337 = 0.72f;
let _e1544 = lfHot_f((&param_337));
let _e1552 = given.uKind[4i];
param_338 = _e1552;
let _e1553 = lfInk_f((&param_338));
phi_7375_ = mix(_e1273, (((((_e1487 * (0.25f + (0.75f * _e1488))) + (((_e1100 * (((_e1498 * _e1498) * 0.7f) + 0.008f)) * exp((_e1503 * -22f))) * clamp((_e919 * 24f), 0f, 1f))) + (((_e1520 * _e1525) * clamp(dot(_e1297, normalize(vec3<f32>(_e1528, 0.12f, _e1530))), 0f, 1f)) * select(1f, 0.4f, _e755))) + ((_e1100 * 0.7f) * exp((_e1503 * -70f)))) + ((((_e1544 * exp((_e1011 * 60f))) * 0.6f) * _e975) * mix(vec3<f32>(1f, 1f, 1f), _e1553, vec3<f32>(0.3f, 0.3f, 0.3f)))), vec3(_e1020));
}
let _e1560 = phi_7375_;
phi_7377_ = _e1560;
if (_e749 > 0f) {
let _e1562 = (*p_10)[0u];
let _e1564 = (*p_10)[1u];
let _e1567 = (*p_10)[1u];
let _e1572 = (*p_10)[1u];
let _e1578 = (vec2<f32>(((_e1562 * 2.6f) - (0.4f * _e1564)), ((_e1567 * 2.9f) - (_e600 * 0.035f))) + (vec2<f32>(sin(((_e1572 * 4f) + _e973)), 0f) * 0.2f));
param_339 = ((_e1578 * 1.7f) - vec2((_e600 * 0.02f)));
let _e1583 = noise_f((&param_339));
param_340 = (_e1578 + vec2((0.5f * _e1583)));
let _e1587 = fbm_f((&param_340));
param_341 = (_e1578 + vec2<f32>(0.12f, -0.14f));
let _e1589 = fbm_f((&param_341));
let _e1596 = given.uTexture;
let _e1599 = (*p_10)[1u];
param_342 = 0.4f;
param_343 = 0.72f;
param_344 = (((_e1587 + (0.18f * exp((_e745 * -4f)))) + (0.06f * _e1596)) + (0.05f * clamp(_e1599, 0f, 1f)));
let _e1603 = lfS_f((&param_342), (&param_343), (&param_344));
let _e1608 = given.uKind[2i];
let _e1613 = lfDay;
let _e1617 = (3f * (_e1587 - _e1589));
param_345 = (0.5f + (0.3f * _e1061));
let _e1625 = lfHot_f((&param_345));
let _e1634 = lfDay;
phi_7377_ = mix(_e1560, ((mix(mix(vec3<f32>(0.07f, 0.08f, 0.1f), (((_e1608 * _e1608) * 0.4f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(1f, 0.98f, 0.95f), vec3(_e1613)) * (0.6f + (1.6f * clamp((0.5f + _e1617), 0f, 1f)))) + (((_e1625 * (0.12f + (0.7f * exp((_e745 * -4.5f))))) * clamp((0.6f - _e1617), 0f, 1f)) * (1f - (0.6f * _e1634)))), vec3(((_e749 * _e1603) * 0.88f)));
}
let _e1642 = phi_7377_;
let _e1646 = given.uMic;
param_346 = ((0.33f + (0.15f * _e666)) + (0.15f * _e1646));
let _e1649 = lfHot_f((&param_346));
let _e1655 = (vec3<f32>(0.02f, 0.026f, 0.044f) + ((_e1649 * 0.22f) * exp((_e745 * -2.5f))));
let _e1656 = lfDay;
let _e1658 = lfNight;
phi_7432_ = _e1655;
phi_7430_ = _e1642;
if (((_e593 + _e1656) + _e1658) > 0f) {
let _e1661 = lfNight;
let _e1667 = given.uKind[1i];
let _e1668 = (_e1667 * _e1667);
let _e1673 = lfDay;
let _e1675 = mix((_e1655 * (1f - (0.8f * _e1661))), (mix(vec3<f32>(0.75f, 0.76f, 0.76f), (_e1668 + vec3<f32>(0.25f, 0.25f, 0.25f)), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.8f + _e667)), vec3(_e1673));
phi_7433_ = _e1675;
phi_7431_ = _e1642;
if _e619 {
let _e1680 = ((0.93f - (0.5625f * _e593)) / (1f + (0.75f * _e593)));
let _e1681 = (*p_10)[1u];
let _e1686 = given.uKind[0i];
let _e1692 = lfDay;
let _e1697 = lfDay;
let _e1702 = mix(_e1675, mix(((_e1668 * 0.3f) + vec3<f32>(0.015f, 0.015f, 0.015f)), _e1675, vec3(_e1697)), vec3((0.7f * _e593)));
param_347 = 0f;
param_348 = 0.4f;
param_349 = _e593;
let _e1706 = lfS_f((&param_347), (&param_348), (&param_349));
let _e1710 = (*p_10)[0u];
let _e1714 = (*p_10)[1u];
param_350 = vec2<f32>(((_e1710 * 1.5f) + (_e600 * 0.004f)), (_e1714 * 6f));
let _e1717 = fbm_f((&param_350));
param_351 = 0f;
param_352 = 0.3f;
param_353 = (max((_e1681 - _e1680), 0f) + (0.1f * (_e1717 - 0.5f)));
let _e1721 = lfS_f((&param_351), (&param_352), (&param_353));
let _e1724 = (*p_10);
let _e1727 = (_e1724 - vec2<f32>(-0.38f, (_e1680 + 0.18f)));
let _e1728 = length(_e1727);
let _e1731 = given.uKind[3i];
let _e1735 = (1.5f / _e1017);
param_354 = (0.085f + _e1735);
param_355 = (0.085f - _e1735);
param_356 = _e1728;
let _e1738 = lfS_f((&param_354), (&param_355), (&param_356));
param_357 = (_e1727 * 14f);
let _e1740 = noise_f((&param_357));
let _e1753 = lfDay;
let _e1758 = (*p_10)[0u];
param_358 = vec2<f32>((_e1758 * 3.5f), 2f);
let _e1761 = noise_f((&param_358));
let _e1764 = (*p_10)[0u];
param_359 = vec2<f32>((_e1764 * 13f), 6f);
let _e1767 = noise_f((&param_359));
let _e1770 = lfDay;
let _e1773 = (*p_10)[1u];
param_360 = 0.002f;
param_361 = -0.002f;
param_362 = (((_e1773 - _e1680) + 0.01f) - ((0.02f + (0.05f * _e1761)) + (0.02f * _e1767)));
let _e1777 = lfS_f((&param_360), (&param_361), (&param_362));
phi_7433_ = _e1702;
phi_7431_ = mix(mix(_e1642, _e1702, vec3((clamp(((_e647 - 2.2f) * 0.17f), 0f, 1f) * _e1706))), mix((mix(_e1702, mix((((_e1686 * _e1686) * 0.12f) + vec3<f32>(0.004f, 0.004f, 0.004f)), (vec3<f32>(0.45f, 0.55f, 0.65f) + (_e1686 * 0.2f)), vec3(_e1692)), vec3(_e1721)) + ((((((_e1731 * _e1731) * 0.9f) + vec3<f32>(0.05f, 0.05f, 0.05f)) * ((_e1738 * (0.45f + (0.4f * _e1740))) + (0.1f * exp((_e1728 * -5f))))) * (0.6f + (0.4f * _e666))) * (1f - (0.4f * _e1753)))), (_e1702 * mix(0.3f, 0.75f, _e1770)), vec3(_e1777)), vec3(_e630));
}
let _e1783 = phi_7433_;
let _e1785 = phi_7431_;
phi_7432_ = _e1783;
phi_7430_ = _e1785;
}
let _e1787 = phi_7432_;
let _e1789 = phi_7430_;
let _e1793 = given.uSpace;
let _e1802 = lfDay;
let _e1807 = mix(_e1789, _e1787, vec3(((((1f - _e630) * clamp(((_e647 - 0.9f) * (0.26f + (0.2f * _e1793))), 0f, 1f)) * (1f - (0.85f * _e593))) * (1f - (0.6f * _e1802)))));
let _e1809 = given.uHigh;
let _e1810 = (_e1809 > 0.01f);
phi_3690_ = _e1810;
if _e1810 {
phi_3690_ = (_e745 < 0.4f);
}
let _e1813 = phi_3690_;
phi_7442_ = _e1807;
if _e1813 {
param_363 = 0.9f;
let _e1814 = lfHot_f((&param_363));
let _e1817 = (*p_10);
param_364 = _e1817;
let _e1818 = lfSparks_f((&param_364));
let _e1821 = max((_e745 - 0.05f), 0f);
phi_7442_ = (_e1807 + ((((_e1814 * 3f) * _e1809) * _e1818) * exp((_e1821 * -12f))));
}
let _e1828 = phi_7442_;
param_365 = _e1828;
let _e1829 = screenOf_f((&param_365));
return _e1829;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_366: vec2<f32>;
var param_367: vec2<f32>;
let _e455 = given.uOwn[6i];
lfDay = max(_e455, 0f);
lfNight = max(-(_e455), 0f);
let _e461 = given.uOwn[2i];
lfDye = max(_e461, 0f);
lfAsh = max(-(_e461), 0f);
let _e467 = given.uOwn[3i];
lfOut = max(_e467, 0f);
let _e471 = given.uOwn[4i];
lfGlass = max(_e471, 0f);
lfTone = vec3<f32>(1f, 1f, 1f);
let _e474 = given.uVar;
if (_e474 < 0.5f) {
let _e476 = (*p_11);
param_366 = _e476;
let _e477 = lfCrust_f((&param_366));
return _e477;
}
let _e478 = (*p_11);
param_367 = _e478;
let _e479 = lfCoast_f((&param_367));
return _e479;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_368: f32;
var phi_7577_: f32;
let _e454 = given.uStand[0u];
param_368 = _e454;
let _e455 = rot_f((&param_368));
let _e456 = (*p_12);
(*p_12) = (_e455 * _e456);
let _e460 = given.uBend[0u];
if (_e460 > 1.5f) {
let _e462 = (6.2831855f / _e460);
let _e463 = (*p_12);
let _e464 = length(_e463);
if (_e464 > 0.00001f) {
let _e467 = (*p_12)[1u];
let _e469 = (*p_12)[0u];
phi_7577_ = atan2(_e467, _e469);
} else {
phi_7577_ = 0f;
}
let _e472 = phi_7577_;
let _e479 = abs(((_e472 - (floor((_e472 / _e462)) * _e462)) - (3.1415927f / _e460)));
(*p_12) = (vec2<f32>(cos(_e479), sin(_e479)) * _e464);
}
let _e486 = given.uBend[1u];
let _e488 = (*p_12);
let _e489 = (*p_12);
let _e494 = (*p_12);
(*p_12) = (_e494 * max(0.2f, (1f + ((0.55f * _e486) * dot(_e488, _e489)))));
let _e498 = given.uBend[2u];
let _e501 = (*p_12)[1u];
let _e504 = given.uTime;
let _e508 = (*p_12)[1u];
let _e516 = (*p_12)[0u];
let _e521 = (*p_12)[0u];
let _e530 = (*p_12);
(*p_12) = (_e530 + (vec2<f32>((sin(((_e501 * 9f) + (_e504 * 0.53f))) + (0.6f * sin(((_e508 * 21f) - (_e504 * 0.71f))))), (sin(((_e516 * 8f) - (_e504 * 0.47f))) + (0.6f * sin(((_e521 * 19f) + (_e504 * 0.67f)))))) * (0.02f * _e498)));
let _e532 = (*p_12);
let _e535 = given.uStand[3u];
let _e539 = given.uStand;
return ((_e532 / vec2(_e535)) + _e539.yz);
}
fn main_1() {
var param_369: vec2<f32>;
var param_370: vec2<f32>;
var param_371: vec3<f32>;
var param_372: vec2<f32>;
var param_373: vec3<f32>;
var param_374: f32;
var param_375: vec3<f32>;
var param_376: vec2<f32>;
var phi_7071_: vec2<f32>;
var phi_7072_: vec3<f32>;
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
phi_7071_ = _e482;
if _e485 {
param_369 = _e482;
let _e486 = worldStand_f((&param_369));
phi_7071_ = _e486;
}
let _e488 = phi_7071_;
param_370 = _e488;
let _e489 = render_f((&param_370));
let _e490 = max(_e489, vec3<f32>(0f, 0f, 0f));
phi_7072_ = _e490;
if _e485 {
param_371 = _e490;
param_372 = _e477;
let _e491 = worldColour_f((&param_371), (&param_372));
phi_7072_ = _e491;
}
let _e493 = phi_7072_;
param_373 = _e493;
let _e495 = given.uHue;
param_374 = _e495;
let _e496 = hueShift_f((&param_373), (&param_374));
param_375 = _e496;
let _e497 = grade_f((&param_375));
let _e499 = given.uTime;
param_376 = (_e471 + vec2((fract(_e499) * 91.7f)));
let _e504 = hash21_f((&param_376));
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
