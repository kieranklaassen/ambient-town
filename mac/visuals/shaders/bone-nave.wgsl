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
@group(0) @binding(0)
var<storage> given: U;
var<private> bnH: bool;
var<private> bnBend: f32;
var<private> bnSway: f32;
var<private> bnForm: f32;
var<private> bnPeak: f32;
var<private> bnLift: f32;
var<private> bnThin: f32;
var<private> bnMend: f32;
var<private> bnZ0_: f32;
var<private> bnStep: f32;
var<private> bnA: vec4<f32>;
var<private> bnB: vec4<f32>;
var<private> bnC: vec4<f32>;
var<private> bnLost: f32;
var<private> bnNext: f32;
var<private> bnGain: f32;
var<private> bnDrone: f32;
var<private> bnLamp: vec3<f32>;
var<private> bnMilk: vec3<f32>;
var<private> bnBeam: f32;
var<private> bnAim: vec3<f32>;
var<private> bnRo: vec3<f32>;
var<private> bnHaze: vec3<f32>;
var<private> bnPad: f32;
var<private> bnDeep: vec3<f32>;
var<private> bnTex: f32;
var<private> bnPhr: f32;
var<private> bnPx: f32;
var<private> bnLamp2_: vec3<f32>;
var<private> bnFog: f32;
var<private> bnWet: bool;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e445 = (*p);
(*p) = fract((_e445 * vec2<f32>(105.354f, 406.228f)));
let _e448 = (*p);
let _e449 = (*p);
let _e452 = (*p);
(*p) = (_e452 + vec2(dot(_e448, (_e449 + vec2<f32>(47.04f, 47.04f)))));
let _e456 = (*p)[0u];
let _e458 = (*p)[1u];
return fract((_e456 * _e458));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e445 = (*c);
let _e453 = (*c)[2u];
let _e457 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e445.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e457)) * _e453);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e447 = (*c_1);
let _e452 = (*c_1);
let _e458 = (*c_1)[2u];
let _e460 = (*c_1)[1u];
let _e463 = mix(vec4<f32>(_e447.z, _e447.y, -1f, 0.6666667f), vec4<f32>(_e452.y, _e452.z, 0f, -0.33333334f), vec4(step(_e458, _e460)));
q = _e463;
let _e466 = (*c_1)[0u];
let _e471 = (*c_1)[0u];
let _e476 = q[0u];
let _e477 = (*c_1)[0u];
r = mix(vec4<f32>(_e463.x, _e463.y, _e463.w, _e466), vec4<f32>(_e471, _e463.y, _e463.z, _e463.x), vec4(step(_e476, _e477)));
let _e482 = r[0u];
let _e484 = r[3u];
let _e486 = r[1u];
let _e488 = (_e482 - min(_e484, _e486));
let _e490 = r[2u];
let _e491 = r[3u];
let _e492 = r[1u];
let _e499 = r[0u];
let _e502 = r[0u];
return vec3<f32>(abs((_e490 + ((_e491 - _e492) / ((6f * _e488) + 0.000001f)))), (_e488 / (_e499 + 0.000001f)), _e502);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6469_: bool;
let _e449 = given.uCalm;
let _e450 = (_e449 <= 0f);
phi_6469_ = _e450;
if _e450 {
let _e452 = given.uPull;
phi_6469_ = (_e452 <= 0f);
}
let _e455 = phi_6469_;
if _e455 {
let _e456 = (*c_2);
return _e456;
}
let _e457 = (*c_2);
param = _e457;
let _e458 = gradeToHsv_f((&param));
h = _e458;
let _e460 = given.uArcMid;
let _e462 = given.uArcWide;
let _e464 = h[0u];
let _e472 = h[1u];
let _e475 = h[2u];
param_1 = vec3<f32>(fract((_e460 + (_e462 * sin((6.2831855f * (_e464 - 0.32f)))))), (_e472 * 0.9f), _e475);
let _e477 = gradeToRgb_f((&param_1));
let _e478 = (*c_2);
let _e480 = given.uPull;
(*c_2) = mix(_e478, _e477, vec3(_e480));
let _e483 = (*c_2);
let _e485 = (*c_2);
(*c_2) = mix(_e485, vec3(dot(_e483, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e449));
let _e489 = min(_e449, 0.5f);
let _e490 = (*c_2);
return ((_e490 * (1f - (0.2f * _e489))) + vec3((0.024f * _e489)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e446 = (*turn);
let _e447 = (_e446 * 6.2831855f);
let _e448 = cos(_e447);
let _e449 = (*c_3);
let _e451 = (*c_3);
let _e456 = (*c_3);
return (((_e449 * _e448) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e451) * sin(_e447))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e456)) * (1f - _e448)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e445 = (*c_4);
return dot(_e445, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7816_: f32;
var phi_7817_: vec3<f32>;
var phi_7818_: f32;
let _e449 = (*c_5);
let _e453 = given.uTouch[0u];
(*c_5) = (min(_e449, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e453)));
let _e457 = (*c_5);
let _e460 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e457, vec3((1f + (select(1.1f, 0.7f, (_e460 < 0f)) * _e460)))), vec3<f32>(0f, 0f, 0f));
let _e468 = (*c_5);
param_2 = _e468;
let _e469 = worldLight_f((&param_2));
let _e472 = given.uTouch[3u];
phi_7816_ = _e469;
if (_e472 > 0f) {
let _e474 = (*c_5);
(*c_5) = max((_e474 + vec3((_e472 * (1f - (2f * min(_e469, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e482 = (*c_5);
param_3 = _e482;
let _e483 = worldLight_f((&param_3));
phi_7816_ = _e483;
}
let _e485 = phi_7816_;
let _e487 = given.uToned;
if (_e487 > 0f) {
let _e489 = clamp(_e485, 0f, 1f);
if (_e489 < 0.5f) {
let _e493 = given.uTones[0i];
let _e496 = given.uTones[1i];
phi_7817_ = mix(_e493, _e496, vec3(smoothstep(0f, 0.5f, _e489)));
} else {
let _e502 = given.uTones[1i];
let _e505 = given.uTones[2i];
phi_7817_ = mix(_e502, _e505, vec3(smoothstep(0.5f, 1f, _e489)));
}
let _e510 = phi_7817_;
let _e511 = (*c_5);
(*c_5) = mix(_e511, _e510, vec3(_e487));
}
let _e514 = (*c_5);
param_4 = _e514;
let _e515 = worldLight_f((&param_4));
let _e517 = (*c_5);
let _e520 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e515), _e517, vec3((1f + (select(1.2f, 1f, (_e520 < 0f)) * _e520)))), vec3<f32>(0f, 0f, 0f));
let _e530 = given.uMist[3u];
if (_e530 > 0f) {
let _e533 = (*p_1)[1u];
let _e535 = clamp((0.5f + _e533), 0f, 1f);
let _e537 = given.uMistFrom;
if (_e537 < 0f) {
phi_7818_ = mix(1f, (1f - _e535), -(_e537));
} else {
phi_7818_ = mix(1f, _e535, _e537);
}
let _e544 = phi_7818_;
let _e545 = (*c_5);
let _e547 = given.uMist;
(*c_5) = mix(_e545, _e547.xyz, vec3(clamp((_e530 * mix(1f, (1.4f * _e544), abs(_e537))), 0f, 1f)));
}
let _e556 = (*c_5);
let _e558 = given.uEdge;
let _e559 = (*p_1);
return (_e556 * (1f - (_e558 * smoothstep(0.3f, 1.05f, length((_e559 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e445 = (*light);
(*light) = max(_e445, vec3<f32>(0f, 0f, 0f));
let _e447 = (*light);
let _e448 = (*light);
let _e452 = (*light);
(*light) = ((_e447 * (vec3<f32>(1f, 1f, 1f) + (_e448 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e452));
let _e455 = (*light);
return pow(_e455, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e447 = (*p_2);
param_5 = _e447;
let _e448 = hash21_f((&param_5));
let _e449 = (*p_2);
param_6 = ((_e449 + vec2(_e448)) + vec2<f32>(17.3f, 17.3f));
let _e453 = hash21_f((&param_6));
return vec2<f32>(_e448, _e453);
}
fn bnMan_f(v: ptr<function, vec2<f32>>) -> f32 {
var d: vec2<f32>;
var b: vec2<f32>;
let _e447 = (*v);
d = (_e447 - vec2<f32>(2.7f, 0f));
let _e450 = (*v)[0u];
let _e454 = (*v)[1u];
b = vec2<f32>(abs((_e450 - 3.7f)), (_e454 - 0.3f));
let _e461 = d[0u];
let _e465 = d[1u];
let _e469 = d[1u];
let _e471 = d[1u];
let _e476 = d[0u];
let _e481 = d[1u];
let _e488 = b[0u];
let _e491 = b[1u];
let _e495 = b[0u];
let _e499 = b[1u];
return min(min(min((length((_e447 - vec2<f32>(2.7f, 0.93f))) - 0.075f), max(((abs(_e461) - 0.11f) - (0.06f * (0.8f - _e465))), max((_e469 - 0.83f), (0.36f - _e471)))), max((abs((abs(_e476) - 0.06f)) - 0.035f), (abs((_e481 - 0.2f)) - 0.2f))), min(max((_e488 - 0.55f), (abs(_e491) - 0.04f)), max((abs((_e495 - 0.4f)) - 0.04f), (abs((_e499 + 0.15f)) - 0.15f))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e445 = (*a);
let _e446 = cos(_e445);
let _e447 = (*a);
let _e448 = sin(_e447);
return mat2x2<f32>(vec2<f32>(_e446, -(_e448)), vec2<f32>(_e448, _e446));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e450 = (*p_3);
let _e451 = floor(_e450);
let _e452 = (*p_3);
let _e453 = fract(_e452);
f = ((_e453 * _e453) * (vec2<f32>(3f, 3f) - (_e453 * 2f)));
param_7 = _e451;
let _e458 = hash21_f((&param_7));
param_8 = (_e451 + vec2<f32>(1f, 0f));
let _e460 = hash21_f((&param_8));
let _e462 = f[0u];
param_9 = (_e451 + vec2<f32>(0f, 1f));
let _e465 = hash21_f((&param_9));
param_10 = (_e451 + vec2<f32>(1f, 1f));
let _e467 = hash21_f((&param_10));
let _e468 = f[0u];
let _e471 = f[1u];
return mix(mix(_e458, _e460, _e462), mix(_e465, _e467, _e468), _e471);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_11: vec2<f32>;
var param_12: f32;
var phi_6644_: f32;
var phi_6643_: f32;
var phi_6642_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6644_ = 0.5f;
phi_6643_ = 0f;
phi_6642_ = 0i;
loop {
let _e448 = phi_6644_;
let _e450 = phi_6643_;
let _e452 = phi_6642_;
local = _e450;
if (_e452 < 5i) {
let _e454 = (*p_4);
param_11 = _e454;
let _e455 = noise_f((&param_11));
param_12 = 0.5f;
let _e458 = rot_f((&param_12));
let _e459 = (*p_4);
(*p_4) = (((_e458 * _e459) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e448 * 0.5f);
local_2 = (_e450 + (_e448 * _e455));
continue;
} else {
break;
}
continuing {
let _e469 = local_1;
phi_6644_ = _e469;
let _e472 = local_2;
phi_6643_ = _e472;
phi_6642_ = (_e452 + 1i);
}
}
let _e466 = local;
return _e466;
}
fn bnIn_f(d_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e446 = (*w);
(*w) = max(_e446, 0.000001f);
let _e448 = (*w);
let _e450 = (*w);
let _e451 = (*d_1);
return (1f - smoothstep(-(_e448), _e450, _e451));
}
fn bnBar_f(x: ptr<function, f32>, period: ptr<function, f32>, w_1: ptr<function, f32>, fw: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
let _e450 = (*x);
let _e451 = (*period);
let _e456 = (*period);
let _e458 = (*w_1);
param_13 = ((abs((fract((_e450 / _e451)) - 0.5f)) * _e456) - _e458);
let _e460 = (*fw);
param_14 = _e460;
let _e461 = bnIn_f((&param_13), (&param_14));
let _e462 = (*w_1);
let _e463 = (*fw);
return (_e461 * min(1f, (_e462 / _e463)));
}
fn smin_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e447 = (*b_1);
let _e448 = (*a_1);
let _e451 = (*k);
let _e454 = clamp((0.5f + ((0.5f * (_e447 - _e448)) / _e451)), 0f, 1f);
let _e455 = (*b_1);
let _e456 = (*a_1);
let _e458 = (*k);
return (mix(_e455, _e456, _e454) - ((_e458 * _e454) * (1f - _e454)));
}
fn bnSq_f(x_1: ptr<function, f32>) -> f32 {
let _e445 = (*x_1);
let _e446 = (*x_1);
return (_e445 * _e446);
}
fn bnSunD_f() -> vec3<f32> {
let _e446 = given.uOwn[0i];
let _e450 = given.uTime;
return normalize(vec3<f32>(-0.64f, (0.42f + (0.12f * _e446)), (-0.44f + (0.08f * sin((_e450 * 0.02f))))));
}
fn bnSunC_f() -> vec3<f32> {
let _e446 = given.uOwn[0i];
let _e455 = given.uLevel;
let _e457 = bnGain;
let _e461 = given.uMic;
return (mix(mix(vec3<f32>(1.5f, 1.1f, 0.74f), vec3<f32>(1.7f, 1.6f, 1.4f), vec3(max(_e446, 0f))), vec3<f32>(0.13f, 0.17f, 0.27f), vec3(max(-(_e446), 0f))) * ((0.85f + ((0.3f * _e455) * _e457)) + (0.4f * _e461)));
}
fn bnLit_f(q_1: ptr<function, vec3<f32>>, N: ptr<function, vec3<f32>>, wrap: ptr<function, f32>) -> vec3<f32> {
var phi_6666_: vec3<f32>;
let _e447 = bnLamp;
let _e448 = (*q_1);
let _e449 = (_e447 - _e448);
let _e450 = dot(_e449, _e449);
let _e452 = max(sqrt(_e450), 0.001f);
let _e453 = bnMilk;
let _e454 = bnBeam;
let _e457 = given.uTone;
let _e459 = bnAim;
let _e465 = (*N);
let _e468 = (*wrap);
let _e470 = (*wrap);
let _e481 = (((((_e453 * _e454) * smoothstep(mix(0.45f, 0.68f, _e457), 0.99f, (-(dot(_e449, _e459)) / _e452))) * clamp((((dot(_e465, _e449) / _e452) + _e468) / (1f + _e470)), 0f, 1f)) * exp((-0.16f * _e452))) / vec3((0.5f + (0.2f * _e450))));
let _e484 = given.uOwn[6i];
phi_6666_ = _e481;
if (_e484 > 0f) {
let _e486 = bnSunC_f();
let _e487 = (*N);
let _e488 = bnSunD_f();
let _e490 = (*wrap);
let _e492 = (*wrap);
phi_6666_ = mix(_e481, (_e486 * clamp(((dot(_e487, _e488) + _e490) / (1f + _e492)), 0f, 1f)), vec3(max(_e484, 0f)));
}
let _e501 = phi_6666_;
return _e501;
}
fn bnThick_f(u: ptr<function, f32>) -> f32 {
let _e445 = (*u);
let _e446 = clamp(_e445, 0f, 1f);
let _e448 = bnB[0u];
let _e456 = (*u);
return ((_e448 * ((0.8f + ((1.3f * _e446) * (1f - _e446))) - (0.3f * _e446))) * sqrt(clamp(((1f - _e456) * 14f), 0f, 1f)));
}
fn bnCurve_f(q_2: ptr<function, vec2<f32>>, n: ptr<function, vec2<f32>>, u_1: ptr<function, f32>) -> f32 {
var A: vec4<f32>;
var C: vec4<f32>;
var phi_6652_: f32;
var phi_6653_: f32;
let _e449 = bnA;
A = _e449;
let _e450 = bnC;
C = _e450;
let _e452 = (*q_2)[1u];
let _e454 = A[2u];
let _e457 = C[0u];
let _e458 = ((_e452 - _e454) + _e457);
let _e460 = A[3u];
let _e461 = bnPeak;
if (_e458 > 0f) {
let _e465 = C[1u];
phi_6652_ = _e465;
} else {
let _e467 = C[2u];
phi_6652_ = _e467;
}
let _e469 = phi_6652_;
let _e471 = (vec2<f32>(1f, 1f) / vec2<f32>((_e460 + _e461), _e469));
let _e473 = (*q_2)[0u];
let _e475 = A[1u];
let _e478 = bnPeak;
let _e481 = (vec2<f32>((abs((_e473 - _e475)) + _e478), _e458) * _e471);
let _e482 = (_e481 * _e471);
let _e483 = length(_e481);
let _e485 = max(length(_e482), 0.001f);
(*n) = (_e482 / vec2(_e485));
let _e488 = (*q_2)[0u];
let _e489 = A[1u];
let _e493 = (*n)[0u];
(*n)[0u] = (_e493 * select(1f, -1f, (_e488 < _e489)));
let _e495 = A[2u];
let _e496 = (*q_2)[1u];
let _e498 = A[2u];
let _e500 = C[3u];
let _e503 = (*q_2)[0u];
let _e504 = A[1u];
if (_e503 < _e504) {
let _e506 = bnLost;
phi_6653_ = -(_e506);
} else {
let _e508 = bnLost;
phi_6653_ = _e508;
}
let _e510 = phi_6653_;
(*u_1) = (((_e495 - _e496) / (_e498 - _e500)) * (1f + max(_e510, 0f)));
return ((_e483 * (_e483 - 1f)) / _e485);
}
fn bnPlane_f(o: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, inv: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var A_1: vec4<f32>;
var B: vec4<f32>;
var phi_6654_: f32;
let _e450 = bnA;
A_1 = _e450;
let _e451 = bnB;
B = _e451;
let _e453 = B[3u];
let _e455 = (*o)[0u];
let _e457 = (*d_2)[0u];
let _e459 = A_1[0u];
let _e461 = (*o)[2u];
let _e464 = (*inv);
let _e468 = A_1[1u];
if ((_e455 + ((_e457 * (_e459 - _e461)) * _e464)) < _e468) {
let _e471 = B[2u];
phi_6654_ = -(_e471);
} else {
let _e474 = B[2u];
phi_6654_ = _e474;
}
let _e476 = phi_6654_;
(*s) = (_e453 + _e476);
let _e479 = (*d_2)[2u];
let _e481 = B[1u];
let _e483 = (*d_2)[1u];
let _e486 = (*s);
let _e487 = (*d_2)[0u];
let _e489 = ((_e479 + (_e481 * _e483)) - (_e486 * _e487));
let _e490 = A_1[0u];
let _e491 = B[1u];
let _e493 = A_1[2u];
let _e495 = (*o)[1u];
let _e499 = (*s);
let _e500 = (*o)[0u];
let _e501 = A_1[1u];
let _e505 = (*o)[2u];
return ((((_e490 + (_e491 * (_e493 - _e495))) + (_e499 * (_e500 - _e501))) - _e505) / select(_e489, 0.001f, (abs(_e489) < 0.001f)));
}
fn bnAxis_f(z: ptr<function, f32>) -> vec3<f32> {
var param_15: f32;
var param_16: f32;
let _e447 = (*z);
let _e448 = bnH;
let _e450 = (_e447 - select(3.5f, 7f, _e448));
let _e451 = (_e450 * _e450);
let _e452 = bnH;
if _e452 {
let _e453 = bnBend;
param_15 = max((_e450 + 3f), 0f);
let _e457 = bnSq_f((&param_15));
let _e459 = bnSway;
let _e468 = given.uOwn[2i];
return vec3<f32>((((_e453 * 0.022f) * _e457) + (_e459 * (1f + (0.1f * _e450)))), (4.5f - (0.012f * _e451)), ((1.9f * (1f + (0.3f * _e468))) * max((1f - (0.0155f * _e451)), 0.16f)));
}
let _e477 = bnBend;
let _e479 = (*z);
param_16 = max((_e479 - 2.5f), 0f);
let _e482 = bnSq_f((&param_16));
let _e489 = given.uOwn[2i];
return vec3<f32>((((_e477 * 0.05f) * _e482) - 0.1f), ((2.5f - (0.0105f * _e451)) * (1f - (0.22f * _e489))), ((1.3f - (0.0075f * _e451)) * (1f + (0.33f * _e489))));
}
fn bnTake_f(f_1: ptr<function, f32>) {
var h_1: vec4<f32>;
var x_2: vec3<f32>;
var param_17: f32;
var phi_6645_: f32;
var phi_6646_: f32;
var phi_6647_: f32;
var phi_6648_: f32;
var phi_6649_: f32;
var phi_6650_: f32;
var phi_6651_: f32;
let _e448 = (*f_1);
h_1 = (fract(((vec4<f32>(0.618f, 0.755f, 0.57f, 0.381f) * _e448) + vec4<f32>(0.1f, 0.43f, 0.77f, 0.23f))) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
let _e453 = bnZ0_;
let _e454 = bnStep;
let _e455 = (*f_1);
let _e457 = h_1[0u];
let _e461 = (_e453 + (_e454 * (_e455 + (0.3f * _e457))));
param_17 = _e461;
let _e462 = bnAxis_f((&param_17));
x_2 = _e462;
let _e464 = x_2[2u];
let _e465 = bnForm;
let _e466 = (_e464 * _e465);
let _e467 = bnBend;
let _e469 = bnH;
if _e469 {
phi_6645_ = (0.044f * max((_e461 - 4f), 0f));
} else {
phi_6645_ = (0.1f * max((_e461 - 2.5f), 0f));
}
let _e477 = phi_6645_;
let _e480 = x_2[0u];
let _e482 = h_1[2u];
let _e486 = x_2[1u];
let _e487 = x_2[2u];
let _e489 = h_1[3u];
bnA = vec4<f32>(_e461, (_e480 + (0.06f * _e482)), _e486, (_e487 * (1f + (0.12f * _e489))));
let _e494 = bnThin;
let _e496 = h_1[1u];
let _e503 = bnH;
if _e503 {
let _e504 = h_1[1u];
phi_6646_ = (-0.38f + (0.12f * _e504));
} else {
let _e507 = h_1[2u];
phi_6646_ = (0.05f + (0.36f * _e507));
}
let _e511 = phi_6646_;
let _e512 = bnH;
let _e514 = h_1[3u];
let _e517 = h_1[1u];
bnB = vec4<f32>(((_e494 * (1f + (0.2f * _e496))) * (0.4f + (0.6f * _e466))), _e511, (select(0.04f, -0.1f, _e512) + (0.2f * _e514)), ((-(_e467) * _e477) + (0.1f * _e517)));
let _e523 = given.uOwn[1i];
let _e527 = (*f_1);
let _e536 = bnB[0u];
bnB[0u] = (_e536 * clamp((((0.9f + (0.55f * min(_e523, 0f))) - (0.8f * fract(((_e527 * 0.618f) + 0.36f)))) * 10f), 0f, 1f));
let _e538 = bnH;
if _e538 {
phi_6647_ = (1.33f * _e466);
} else {
let _e540 = x_2[1u];
phi_6647_ = (0.46f * _e540);
}
let _e543 = phi_6647_;
let _e544 = bnH;
if _e544 {
phi_6648_ = (2.47f * _e466);
} else {
let _e546 = x_2[1u];
phi_6648_ = (0.76f * _e546);
}
let _e549 = phi_6648_;
let _e550 = bnLift;
let _e552 = bnH;
if _e552 {
let _e553 = x_2[1u];
let _e555 = h_1[1u];
let _e559 = (*f_1);
phi_6649_ = ((_e553 - _e543) - ((_e549 * (0.74f + (0.2f * _e555))) * min(1f, (0.5f + (0.13f * _e559)))));
} else {
phi_6649_ = -0.2f;
}
let _e566 = phi_6649_;
bnC = vec4<f32>(_e543, (_e543 * _e550), _e549, _e566);
let _e570 = given.uOwn[7i];
let _e571 = (_e570 > 0f);
if _e571 {
let _e572 = max(_e570, 0f);
let _e574 = h_1[2u];
let _e577 = bnA[1u];
bnA[1u] = (_e577 + ((_e572 * 0.7f) * _e574));
let _e579 = h_1[0u];
let _e581 = bnH;
let _e583 = h_1[3u];
let _e585 = bnH;
let _e587 = h_1[1u];
let _e591 = bnB;
let _e593 = (_e591.yzw + (vec3<f32>((1.1f * _e579), (select(0.9f, 0.4f, _e581) * _e583), (select(1.3f, 0.6f, _e585) * _e587)) * _e572));
bnB[1u] = _e593.x;
bnB[2u] = _e593.y;
bnB[3u] = _e593.z;
}
let _e600 = bnMend;
let _e601 = (*f_1);
let _e602 = bnH;
if (_e601 == select(2f, 4f, _e602)) {
phi_6650_ = -2.2f;
} else {
let _e605 = (*f_1);
phi_6650_ = select(0f, 9f, (_e605 == 5f));
}
let _e609 = phi_6650_;
bnLost = (_e600 * _e609);
if _e571 {
let _e612 = h_1[1u];
if (_e612 > 0.24f) {
phi_6651_ = 2.2f;
} else {
let _e614 = h_1[3u];
phi_6651_ = select(0f, -1.8f, (_e614 > 0.16f));
}
let _e618 = phi_6651_;
let _e620 = bnLost;
bnLost = (_e620 + (max(_e570, 0f) * _e618));
}
return;
}
fn bnShadow_f(o_1: ptr<function, vec3<f32>>, v_1: ptr<function, vec3<f32>>, soft: ptr<function, f32>, first: ptr<function, i32>, last: ptr<function, i32>) -> f32 {
var param_18: f32;
var param_19: vec3<f32>;
var param_20: vec3<f32>;
var param_21: f32;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_6655_: f32;
var phi_6657_: f32;
var phi_6656_: i32;
var phi_6659_: f32;
var local_3: f32;
var local_4: f32;
let _e461 = (*v_1)[2u];
if (abs(_e461) < 0.001f) {
phi_6655_ = 0.001f;
} else {
let _e464 = (*v_1)[2u];
phi_6655_ = _e464;
}
let _e466 = phi_6655_;
let _e468 = (*v_1);
let _e469 = length(_e468);
let _e470 = bnH;
let _e472 = (*first);
phi_6657_ = 1f;
phi_6656_ = max(_e472, 0i);
loop {
let _e475 = phi_6657_;
let _e477 = phi_6656_;
local_3 = _e475;
let _e478 = (*last);
if (_e477 < min(_e478, 16i)) {
param_18 = f32(_e477);
bnTake_f((&param_18));
let _e482 = (*o_1);
param_19 = _e482;
let _e483 = (*v_1);
param_20 = _e483;
param_21 = (1f / _e466);
let _e484 = bnPlane_f((&param_19), (&param_20), (&param_21), (&param_22));
let _e485 = param_22;
let _e486 = (*o_1);
let _e488 = (*v_1);
param_23 = (_e486.xy + (_e488.xy * _e484));
let _e492 = bnCurve_f((&param_23), (&param_24), (&param_25));
let _e493 = param_25;
param_26 = _e493;
let _e495 = bnThick_f((&param_26));
let _e496 = (*soft);
let _e499 = (0.012f + ((_e496 * _e484) * _e469));
param_27 = (abs(_e492) - _e495);
param_28 = _e499;
let _e505 = bnIn_f((&param_27), (&param_28));
let _e507 = (*v_1)[2u];
let _e509 = bnB[1u];
let _e511 = (*v_1)[1u];
let _e515 = (*v_1)[0u];
if ((_e484 < 0.02f) || (_e484 > select(0.97f, 30f, _e470))) {
phi_6659_ = 1f;
} else {
phi_6659_ = (1f - (((0.94f * min(1f, ((1.5f * _e495) / _e499))) * _e505) * smoothstep(0.05f, 0.3f, (abs(((_e507 + (_e509 * _e511)) - (_e485 * _e515))) / _e469))));
}
let _e527 = phi_6659_;
local_4 = (_e475 * _e527);
continue;
} else {
break;
}
continuing {
let _e535 = local_4;
phi_6657_ = _e535;
phi_6656_ = (_e477 + 1i);
}
}
let _e531 = local_3;
return _e531;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_368_: bool;
var phi_375_: bool;
var phi_382_: bool;
let _e446 = (*uv)[0u];
let _e447 = (_e446 < 0f);
phi_368_ = _e447;
if !(_e447) {
let _e449 = (*uv)[0u];
phi_368_ = (_e449 > 1f);
}
let _e452 = phi_368_;
phi_375_ = _e452;
if !(_e452) {
let _e455 = (*uv)[1u];
phi_375_ = (_e455 < 0f);
}
let _e458 = phi_375_;
phi_382_ = _e458;
if !(_e458) {
let _e461 = (*uv)[1u];
phi_382_ = (_e461 > 1f);
}
let _e464 = phi_382_;
if _e464 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e465 = (*uv);
let _e466 = textureSample(uMapT, uMapS, _e465);
return _e466;
}
fn bnPiece_f(at: ptr<function, vec2<f32>>) -> vec4<f32> {
var param_29: vec2<f32>;
let _e446 = (*at);
param_29 = _e446;
let _e447 = piece_f((&param_29));
let _e449 = (*at)[0u];
let _e450 = (*at)[0u];
let _e454 = (*at)[1u];
let _e455 = (*at)[1u];
return (_e447 * smoothstep(0f, 0.15f, min(min(_e449, (1f - _e450)), min(_e454, (1f - _e455)))));
}
fn bnSky_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
let _e455 = given.uOwn[0i];
let _e457 = max(-(_e455), 0f);
let _e460 = (*rd)[1u];
let _e461 = (*rd);
let _e465 = (_e460 / max(length(_e461.xz), 0.1f));
let _e467 = (*rd)[0u];
let _e469 = (*rd)[2u];
let _e471 = (_e467 / max(_e469, 0.1f));
let _e474 = given.uKind[1i];
let _e478 = given.uKind[0i];
let _e490 = bnDrone;
let _e508 = (vec2<f32>(_e471, _e465) * 90f);
param_30 = floor(_e508);
let _e510 = hash21_f((&param_30));
let _e514 = (fract(_e508) - vec2<f32>(0.5f, 0.5f));
let _e521 = ((((mix(mix(vec3<f32>(0.92f, 0.8f, 0.64f), _e474, vec3<f32>(0.55f, 0.55f, 0.55f)), mix(vec3<f32>(0.2f, 0.34f, 0.5f), _e478, vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(smoothstep(-0.02f, 0.75f, _e465))) * (1f + (0.35f * max(_e455, 0f)))) * (1f - (0.93f * _e457))) + (((mix(vec3<f32>(1f, 0.8f, 0.5f), _e474, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.14f + (0.75f * _e490))) * (1f - (0.75f * _e457))) * exp((((-(_e471) * _e471) * 2.5f) - ((_e465 * _e465) * 18f))))) + ((((vec3<f32>(0.5f, 0.5f, 0.5f) * _e457) * smoothstep(0.97f, 1f, _e510)) * exp((-30f * dot(_e514, _e514)))) * smoothstep(0.1f, 0.4f, _e465)));
param_31 = vec2<f32>(((_e471 * 1.6f) + 7f), 2f);
let _e525 = noise_f((&param_31));
param_32 = vec2<f32>((_e471 * 6f), 5f);
let _e529 = noise_f((&param_32));
param_33 = vec2<f32>(((_e471 * 2.2f) + 3f), 9f);
let _e536 = noise_f((&param_33));
let _e541 = given.uKind[2i];
let _e543 = bnSunC_f();
let _e549 = (mix(vec3<f32>(0.75f, 0.62f, 0.46f), _e541, vec3<f32>(0.55f, 0.55f, 0.55f)) * ((_e543 * 0.45f) + vec3((0.1f * (1f - _e457)))));
param_34 = (_e465 - (((0.1f * _e525) + (0.03f * _e529)) - 0.01f));
param_35 = 0.004f;
let _e552 = bnIn_f((&param_34), (&param_35));
let _e554 = mix(_e521, mix(_e521, _e549, vec3<f32>(0.45f, 0.45f, 0.45f)), vec3(_e552));
param_36 = (_e465 - ((0.06f * _e536) - 0.015f));
param_37 = 0.003f;
let _e557 = bnIn_f((&param_36), (&param_37));
return mix(_e554, mix(_e554, _e549, vec3<f32>(0.8f, 0.8f, 0.8f)), vec3(_e557));
}
fn bnWater_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var ax: vec3<f32>;
var param_38: f32;
var d_3: vec3<f32>;
var param_39: vec3<f32>;
var phi_6667_: vec3<f32>;
param_38 = 10.5f;
let _e449 = bnAxis_f((&param_38));
ax = _e449;
let _e451 = ax[0u];
let _e453 = bnRo;
let _e454 = (vec3<f32>(_e451, 1f, 10.5f) - _e453);
d_3 = _e454;
let _e455 = (*rd_1);
let _e458 = (*rd_1)[2u];
let _e464 = d_3[2u];
let _e467 = ((_e455.xy / vec2(max(_e458, 0.1f))) - (_e454.xy / vec2(_e464)));
let _e468 = (*rd_1);
let _e471 = ((_e468.xy - vec2<f32>(-0.52f, 0.16f)) * vec2<f32>(1f, 1.3f));
let _e472 = bnMilk;
let _e473 = bnBeam;
let _e475 = bnPad;
let _e479 = dot(_e471, _e471);
let _e486 = given.uOwn[6i];
let _e487 = max(_e486, 0f);
bnHaze = ((((_e472 * _e473) * (0.005f + (0.013f * _e475))) * exp((_e479 * -4.5f))) * (1f - _e487));
let _e490 = bnHaze;
let _e491 = bnDeep;
let _e493 = (*rd_1)[1u];
let _e501 = given.uKind[0i];
let _e504 = dot(_e467, _e467);
let _e509 = bnDrone;
let _e513 = ((_e490 + (_e491 * (0.5f + (0.5f * smoothstep(-0.5f, 0.6f, _e493))))) + ((mix(vec3<f32>(0.02f, 0.15f, 0.16f), (_e501 * 0.25f), vec3<f32>(0.3f, 0.3f, 0.3f)) * exp((_e504 * -8f))) * (0.22f + (1.2f * _e509))));
phi_6667_ = _e513;
if (_e486 > 0f) {
let _e515 = (*rd_1);
param_39 = _e515;
let _e516 = bnSky_f((&param_39));
phi_6667_ = mix(_e513, _e516, vec3(_e487));
}
let _e520 = phi_6667_;
return _e520;
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e445 = (*k_1);
(*k_1) = clamp(_e445, 0f, 4f);
let _e447 = (*k_1);
let _e449 = i32(floor(_e447));
let _e452 = given.uKind[_e449];
let _e457 = given.uKind[min((_e449 + 1i), 4i)];
let _e458 = (*k_1);
return mix(_e452, _e457, vec3(fract(_e458)));
}
fn bnSkull_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var param_40: f32;
var param_41: f32;
var param_42: f32;
let _e449 = (*q_3)[0u];
let _e450 = clamp(_e449, 0.02f, 1f);
let _e451 = (*q_3);
let _e458 = (*q_3)[1u];
let _e460 = (0.2f * _e450);
let _e463 = (1f - _e450);
let _e471 = (*q_3)[1u];
param_40 = ((length(((_e451 - vec2<f32>(0.13f, 0.03f)) * vec2<f32>(5.882353f, 7.692308f))) - 1f) * 0.13f);
param_41 = (abs((((_e458 - 0.07f) + (_e460 * _e450)) - (_e460 * _e463))) - (0.065f * (1f - (_e450 * 0.85f))));
param_42 = 0.05f;
let _e483 = smin_f((&param_40), (&param_41), (&param_42));
let _e485 = (*q_3)[0u];
return (min(_e483, (abs((((_e471 + 0.08f) + (0.05f * _e450)) + ((0.4f * _e450) * _e463))) - (0.03f * (1.15f - (_e450 * 0.75f))))) + abs((_e485 - _e450)));
}
fn bnBone_f(s_1: ptr<function, vec2<f32>>, id: ptr<function, f32>, h_2: ptr<function, f32>) -> vec3<f32> {
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var phi_6663_: vec3<f32>;
var phi_6664_: vec3<f32>;
let _e449 = (*s_1);
let _e451 = (*id);
param_43 = ((_e449 * vec2<f32>(2f, 3f)) + vec2((_e451 * 7.3f)));
let _e455 = noise_f((&param_43));
let _e456 = (*s_1);
let _e458 = (*id);
param_44 = ((_e456 * vec2<f32>(28f, 8f)) + vec2((_e458 * 3.1f)));
let _e462 = noise_f((&param_44));
let _e472 = (mix(vec3<f32>(0.88f, 0.82f, 0.68f), vec3<f32>(0.5f, 0.42f, 0.3f), vec3((smoothstep(0.35f, 0.9f, _e455) * 0.7f))) * ((0.8f + (0.32f * _e462)) - (0.4f * smoothstep(0.74f, 0.9f, _e462))));
let _e473 = bnH;
if _e473 {
phi_6663_ = mix(_e472, (vec3<f32>(0.8f, 0.78f, 0.73f) * (0.85f + (0.2f * _e462))), vec3<f32>(0.5f, 0.5f, 0.5f));
} else {
phi_6663_ = _e472;
}
let _e479 = phi_6663_;
let _e485 = given.uOwn[4i];
let _e491 = bnH;
if _e491 {
phi_6664_ = mix(vec3<f32>(0.1f, 0.19f, 0.06f), vec3<f32>(0.34f, 0.4f, 0.14f), vec3(_e462));
} else {
phi_6664_ = mix(vec3<f32>(0.8f, 0.2f, 0.17f), vec3<f32>(0.95f, 0.62f, 0.3f), vec3(_e462));
}
let _e497 = phi_6664_;
let _e499 = (*h_2);
return mix(mix(_e479, (vec3<f32>(0.07f, 0.072f, 0.08f) * (0.6f + (0.9f * _e462))), vec3((max(-(_e485), 0f) * 0.92f))), _e497, vec3((max(_e485, 0f) * (1f - smoothstep(0.4f, 1f, (_e455 + (0.25f * _e499)))))));
}
fn bnSpine_f(q_4: ptr<function, vec3<f32>>) -> f32 {
var ax_1: vec3<f32>;
var param_45: f32;
var v_2: vec3<f32>;
var a_2: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var phi_6662_: f32;
let _e457 = (*q_4)[2u];
let _e458 = bnZ0_;
let _e460 = bnStep;
let _e464 = (*q_4)[2u];
param_45 = _e464;
let _e465 = bnAxis_f((&param_45));
ax_1 = _e465;
let _e466 = bnH;
if _e466 {
let _e468 = ax_1[2u];
phi_6662_ = (0.35f + (0.35f * _e468));
} else {
let _e472 = ax_1[2u];
phi_6662_ = (0.5f + (0.4f * _e472));
}
let _e476 = phi_6662_;
let _e479 = given.uOwn[7i];
let _e484 = (_e476 * (1f - (0.45f * max(-(_e479), 0f))));
let _e485 = bnStep;
let _e486 = (_e485 * 0.5f);
let _e488 = (*q_4)[0u];
let _e490 = ax_1[0u];
let _e493 = (*q_4)[1u];
let _e495 = ax_1[1u];
let _e497 = (*q_4)[2u];
let _e498 = bnZ0_;
let _e500 = bnStep;
let _e503 = vec3<f32>((_e488 - _e490), (_e493 - _e495), ((_e497 - _e498) - (floor((((_e457 - _e458) / _e460) + 0.5f)) * _e500)));
v_2 = _e503;
a_2 = abs(_e503);
let _e506 = v_2[2u];
let _e507 = (_e506 / _e486);
let _e508 = v_2[2u];
bnNext = (_e486 - _e508);
let _e518 = a_2[2u];
let _e525 = a_2[0u];
let _e529 = v_2[2u];
let _e530 = bnStep;
let _e532 = a_2[0u];
let _e539 = vec2<f32>(max((_e525 - (0.4f * _e484)), 0f), max((abs((_e529 + ((0.45f * _e530) * _e532))) - (0.08f * _e484)), 0f));
let _e542 = v_2[1u];
let _e543 = a_2[0u];
param_46 = (_e542 + (0.12f * _e543));
let _e546 = bnSq_f((&param_46));
let _e551 = v_2[1u];
let _e558 = v_2[2u];
let _e559 = v_2[1u];
let _e566 = vec2<f32>(max((abs((_e551 - (0.36f * _e484))) - (0.24f * _e484)), 0f), max((abs((_e558 - (0.4f * _e559))) - (0.07f * _e484)), 0f));
let _e569 = v_2[0u];
let _e570 = v_2[0u];
param_47 = (max((length(_e503.xy) - (_e484 * (0.1f + ((0.06f * _e507) * _e507)))), ((_e518 - (_e485 * 0.4f)) * 0.8f)) - 0.02f);
param_48 = (sqrt((dot(_e539, _e539) + _e546)) - (0.035f * _e484));
param_49 = 0.06f;
let _e576 = smin_f((&param_47), (&param_48), (&param_49));
param_50 = _e576;
param_51 = (sqrt((dot(_e566, _e566) + (_e569 * _e570))) - (0.04f * _e484));
param_52 = 0.05f;
let _e577 = smin_f((&param_50), (&param_51), (&param_52));
return (_e577 * 0.85f);
}
fn bnSet_f() {
let _e444 = bnH;
let _e446 = bnH;
let _e450 = given.uOwn[2i];
bnForm = (1f / (select(1.3f, 1.9f, _e444) * (1f + (select(0.33f, 0.3f, _e446) * _e450))));
let _e455 = bnPeak;
let _e456 = bnForm;
let _e458 = bnPeak;
let _e460 = (_e455 / ((1f / _e456) + _e458));
bnLift = (1f / sqrt((1f - (_e460 * _e460))));
let _e465 = bnH;
let _e469 = given.uOwn[1i];
let _e476 = given.uOwn[7i];
bnThin = ((select(0.066f, 0.07f, _e465) * (1f + (0.25f * max(_e469, 0f)))) * (1f - (0.62f * max(-(_e476), 0f))));
bnMend = (1f - clamp((_e469 * 1.5f), 0f, 1f));
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_2: vec3<f32>;
var ro0_: vec3<f32>;
var rd0_: vec3<f32>;
var hIt: vec4<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: f32;
var param_59: f32;
var q_5: vec2<f32>;
var n_1: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var iv: vec2<f32>;
var param_66: vec3<f32>;
var q_6: vec3<f32>;
var N_1: vec3<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var a_3: vec2<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var ks: vec3<f32>;
var param_77: f32;
var sk: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var g: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var m: vec4<f32>;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: i32;
var param_92: i32;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: i32;
var param_97: i32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var w_2: vec3<f32>;
var o_2: vec2<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var ax_2: vec3<f32>;
var param_109: f32;
var k_2: vec3<f32>;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var sun: vec3<f32>;
var qw: vec3<f32>;
var z0_: vec3<f32>;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: i32;
var param_118: i32;
var ax_3: vec3<f32>;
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
var param_129: vec2<f32>;
var param_130: vec2<f32>;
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
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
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
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var m_1: vec4<f32>;
var param_166: vec2<f32>;
var d_4: vec2<f32>;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var v_3: vec3<f32>;
var param_170: vec2<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var w_3: vec2<f32>;
var ax_4: vec3<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var m_2: vec2<f32>;
var param_178: vec2<f32>;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var h_3: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var phi_6668_: f32;
var phi_6669_: f32;
var phi_6683_: i32;
var phi_6672_: f32;
var phi_6671_: f32;
var phi_6670_: i32;
var phi_7511_: vec3<f32>;
var phi_7481_: vec3<f32>;
var phi_7010_: f32;
var phi_6782_: f32;
var phi_6739_: f32;
var phi_2529_: bool;
var phi_6673_: f32;
var phi_2572_: bool;
var phi_6700_: f32;
var phi_6681_: i32;
var phi_6674_: i32;
var phi_7515_: vec3<f32>;
var phi_7485_: vec3<f32>;
var phi_6737_: f32;
var phi_2693_: bool;
var phi_2708_: bool;
var phi_2709_: bool;
var phi_2739_: bool;
var phi_2740_: bool;
var phi_6675_: f32;
var phi_7571_: i32;
var phi_7520_: vec3<f32>;
var phi_7490_: vec3<f32>;
var phi_6743_: f32;
var phi_6695_: f32;
var phi_7570_: i32;
var phi_7546_: f32;
var phi_7514_: vec3<f32>;
var phi_7484_: vec3<f32>;
var phi_7013_: f32;
var phi_6736_: f32;
var phi_6708_: i32;
var phi_7556_: f32;
var phi_6784_: f32;
var phi_2898_: bool;
var phi_2899_: bool;
var phi_6725_: f32;
var phi_6726_: f32;
var phi_6727_: f32;
var phi_6753_: f32;
var phi_6752_: f32;
var phi_6751_: i32;
var phi_6799_: f32;
var phi_6804_: f32;
var phi_6763_: f32;
var phi_6757_: f32;
var phi_6798_: f32;
var phi_6762_: f32;
var local_5: f32;
var phi_7008_: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var phi_6808_: f32;
var phi_6810_: f32;
var phi_7334_: f32;
var phi_7161_: vec3<f32>;
var phi_6838_: f32;
var phi_6828_: f32;
var phi_6811_: i32;
var phi_3151_: bool;
var local_10: i32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var phi_3256_: bool;
var phi_7535_: f32;
var phi_7536_: f32;
var phi_7159_: vec3<f32>;
var phi_6826_: f32;
var phi_6812_: i32;
var phi_6813_: vec2<f32>;
var phi_6814_: vec2<f32>;
var phi_6817_: f32;
var phi_6815_: i32;
var phi_3472_: bool;
var phi_3479_: bool;
var phi_3480_: bool;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var phi_7374_: f32;
var phi_7154_: vec3<f32>;
var phi_6845_: vec3<f32>;
var phi_6842_: i32;
var phi_7362_: vec3<f32>;
var phi_7350_: vec3<f32>;
var phi_7299_: i32;
var phi_3566_: bool;
var phi_7465_: vec3<f32>;
var local_18: bool;
var phi_7466_: vec3<f32>;
var phi_7302_: i32;
var phi_7308_: f32;
var phi_7303_: i32;
var phi_3782_: bool;
var phi_3783_: bool;
var phi_7456_: i32;
var phi_7458_: i32;
var phi_7459_: i32;
var phi_7313_: f32;
var phi_7304_: i32;
var phi_3854_: bool;
var phi_3855_: bool;
var local_19: f32;
var local_20: f32;
var phi_7341_: vec3<f32>;
var local_21: f32;
var phi_7353_: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
var phi_7387_: f32;
var phi_7388_: vec3<f32>;
var local_24: f32;
var phi_7415_: vec3<f32>;
var phi_7429_: vec3<f32>;
var phi_7422_: f32;
var phi_7416_: i32;
var local_25: i32;
var phi_7421_: f32;
var phi_7432_: vec2<f32>;
var phi_7426_: f32;
var phi_7419_: f32;
var phi_7418_: f32;
var phi_7417_: i32;
var phi_7801_: f32;
var phi_7799_: f32;
var phi_7798_: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var local_31: f32;
var local_32: vec3<f32>;
var phi_6844_: vec3<f32>;
var phi_6843_: i32;
var phi_6863_: f32;
var phi_6890_: vec3<f32>;
var phi_6865_: f32;
var phi_6866_: f32;
var phi_4712_: bool;
var phi_4722_: bool;
var phi_6867_: vec3<f32>;
var phi_6868_: vec3<f32>;
var phi_6869_: f32;
var phi_6876_: f32;
var phi_6870_: i32;
var phi_4795_: bool;
var phi_4796_: bool;
var local_33: i32;
var phi_7292_: i32;
var phi_7293_: i32;
var phi_7601_: f32;
var phi_6871_: f32;
var phi_6872_: f32;
var phi_6873_: f32;
var local_34: f32;
var phi_6899_: vec3<f32>;
var phi_6896_: f32;
var phi_6897_: f32;
var phi_6904_: vec3<f32>;
var phi_6906_: f32;
var phi_6907_: f32;
var phi_6912_: f32;
var phi_6913_: vec3<f32>;
var phi_6916_: vec3<f32>;
var phi_6914_: f32;
var phi_6917_: vec3<f32>;
var phi_6935_: vec3<f32>;
var phi_6934_: vec3<f32>;
var phi_6932_: i32;
var phi_5569_: bool;
var phi_5570_: bool;
var local_35: f32;
var local_36: vec3<f32>;
var phi_6975_: vec3<f32>;
var phi_6974_: i32;
var phi_7232_: f32;
var local_37: vec3<f32>;
var local_38: f32;
var local_39: f32;
var local_40: f32;
var local_41: vec3<f32>;
var local_42: bool;
var phi_5807_: bool;
var phi_5813_: bool;
var phi_5821_: bool;
var phi_7179_: vec3<f32>;
var phi_7178_: vec3<f32>;
var local_43: bool;
var local_44: vec3<f32>;
var local_45: vec3<f32>;
var phi_6861_: vec3<f32>;
var phi_6860_: vec3<f32>;
var phi_6855_: vec3<f32>;
var phi_6856_: vec3<f32>;
var phi_6858_: vec3<f32>;
var phi_6857_: i32;
var local_46: vec3<f32>;
var local_47: i32;
var local_48: f32;
var local_49: f32;
var local_50: vec3<f32>;
var local_51: vec3<f32>;
var local_52: f32;
var local_53: f32;
var local_54: f32;
var local_55: f32;
var local_56: i32;
var local_57: vec3<f32>;
var local_58: vec3<f32>;
var local_59: f32;
var local_60: f32;
var local_61: f32;
var local_62: f32;
var local_63: f32;
var local_64: f32;
var local_65: f32;
var local_66: f32;
var local_67: f32;
var local_68: vec3<f32>;
var local_69: f32;
var local_70: f32;
var local_71: vec3<f32>;
var local_72: vec3<f32>;
var local_73: f32;
var local_74: f32;
var local_75: f32;
var local_76: f32;
var local_77: vec3<f32>;
var local_78: vec3<f32>;
var local_79: vec3<f32>;
var local_80: vec3<f32>;
var local_81: vec3<f32>;
var local_82: i32;
var local_83: f32;
var local_84: f32;
var local_85: vec3<f32>;
var local_86: f32;
var local_87: vec2<f32>;
var local_88: f32;
var local_89: f32;
var local_90: f32;
var local_91: vec3<f32>;
var local_92: vec3<f32>;
var local_93: f32;
var local_94: i32;
var local_95: vec3<f32>;
var local_96: vec3<f32>;
var local_97: vec3<f32>;
var local_98: vec3<f32>;
var local_99: vec3<f32>;
let _e606 = given.uVar;
bnH = (_e606 > 0.5f);
let _e609 = given.uEnergy;
bnGain = (0.35f + (1.4f * _e609));
let _e613 = given.uDrone;
let _e614 = bnGain;
bnDrone = clamp((_e613 * _e614), 0f, 1f);
let _e618 = given.uPad;
let _e619 = bnGain;
bnPad = clamp((_e618 * _e619), 0f, 1f);
let _e623 = given.uTexture;
let _e624 = bnGain;
bnTex = clamp((_e623 * _e624), 0f, 1f);
let _e628 = given.uPhrase;
let _e629 = bnGain;
bnPhr = clamp((_e628 * _e629), 0f, 1f);
let _e634 = given.uRes[0u];
let _e637 = given.uRes[1u];
let _e639 = smoothstep(0.6f, 1.5f, (_e634 / _e637));
let _e641 = given.uCue;
let _e642 = (1f - _e641);
let _e645 = given.uOwn[0i];
let _e646 = max(_e645, 0f);
let _e648 = max(-(_e645), 0f);
let _e651 = given.uOwn[3i];
let _e652 = max(_e651, 0f);
let _e655 = given.uOwn[5i];
if (_e655 < 0f) {
let _e657 = bnH;
phi_6668_ = select(1f, 2.6f, _e657);
} else {
let _e659 = bnH;
phi_6668_ = select(0.8f, 1.6f, _e659);
}
let _e662 = phi_6668_;
bnBend = (1f + (_e655 * _e662));
let _e667 = given.uOwn[2i];
bnPeak = (0.16f - (select(0.14f, 0.75f, (_e667 < 0f)) * _e667));
let _e672 = bnH;
bnZ0_ = select(0.95f, 3.8f, _e672);
let _e674 = bnH;
let _e678 = given.uOwn[1i];
bnStep = (select(0.66f, 0.5f, _e674) * (1f - (0.2f * _e678)));
let _e682 = bnH;
if _e682 {
let _e683 = bnPhr;
let _e687 = given.uTime;
phi_6669_ = ((0.015f + (0.09f * _e683)) * sin((_e687 * 0.5f)));
} else {
phi_6669_ = 0f;
}
let _e692 = phi_6669_;
bnSway = _e692;
let _e693 = bnH;
let _e696 = (select(0.72f, 0.8f, _e693) * mix(0.62f, 1f, _e639));
bnPx = (1f / (_e696 * _e637));
bnSet_f();
let _e700 = given.uTravel;
let _e703 = (0.25f * sin((_e700 * 0.017f)));
let _e704 = bnH;
if _e704 {
let _e708 = given.uTime;
bnRo = vec3<f32>(((-0.9f - (1.2f * _e655)) + (0.1f * sin((_e708 * 0.037f)))), (0.95f + (select(1.6f, 0.7f, (_e651 < 0f)) * _e651)), (-0.6f + _e703));
let _e720 = (*p_5)[0u];
let _e724 = (*p_5)[1u];
rd_2 = vec3<f32>((_e720 + (0.2f * _e639)), ((_e724 + 0.3f) - (0.2f * _e652)), _e696);
} else {
let _e730 = given.uTime;
bnRo = vec3<f32>((-0.45f + (0.05f * sin((_e730 * 0.043f)))), (0.46f + (select(1.2f, 0.25f, (_e651 < 0f)) * _e651)), (-0.1f + _e703));
let _e742 = (*p_5)[0u];
let _e746 = (*p_5)[1u];
rd_2 = vec3<f32>((_e742 + (0.08f * _e639)), ((_e746 + 0.15f) - (0.2f * _e652)), _e696);
}
let _e751 = rd_2;
let _e752 = normalize(_e751);
rd_2 = _e752;
let _e754 = given.uTime;
bnLamp = vec3<f32>((-2.25f + (0.12f * sin((_e754 * 0.11f)))), 1.55f, 0.5f);
let _e760 = bnLamp;
bnAim = normalize((vec3<f32>(0.5f, 0.35f, 3.3f) - _e760));
bnLamp2_ = vec3<f32>((2.5f - (0.3f * _e642)), 1.7f, (1f + ((6f * _e642) * (1.6f - (0.6f * _e642)))));
let _e771 = vec3(_e648);
bnMilk = mix(vec3<f32>(0.56f, 1f, 0.7f), vec3<f32>(1f, 0.66f, 0.34f), _e771);
let _e774 = vec3(_e646);
let _e778 = given.uOwn[6i];
let _e779 = max(_e778, 0f);
let _e780 = (1f - _e779);
bnDeep = (mix(mix(vec3<f32>(0.002f, 0.013f, 0.02f), vec3<f32>(0.001f, 0.002f, 0.005f), _e771), vec3<f32>(0.07f, 0.3f, 0.3f), _e774) * _e780);
let _e783 = given.uLevel;
let _e785 = bnGain;
let _e789 = given.uMic;
let _e793 = given.uLow;
let _e795 = bnGain;
bnBeam = ((((4.2f + ((0.8f * _e783) * _e785)) + (1.4f * _e789)) + ((0.7f * _e793) * _e795)) * (1f - (0.45f * _e646)));
let _e802 = given.uSpace;
let _e808 = bnPad;
bnFog = ((mix(0.15f, 0.09f, _e802) * (1f - (0.3f * _e646))) * (1f - ((0.75f * _e779) * (1f - (0.5f * _e808)))));
let _e814 = bnRo;
ro0_ = _e814;
rd0_ = _e752;
hIt = vec4<f32>(0f, 0f, 0f, 0f);
let _e816 = rd_2[2u];
let _e818 = (1f / max(_e816, 0.001f));
let _e819 = bnH;
phi_6683_ = -1i;
phi_6672_ = 0f;
phi_6671_ = 0f;
phi_6670_ = 0i;
phi_7511_ = vec3<f32>(0f, 1f, 0f);
phi_7481_ = vec3<f32>(0f, 1f, 0f);
phi_7010_ = 0f;
phi_6782_ = 1000f;
phi_6739_ = 1000f;
loop {
let _e822 = phi_6683_;
let _e824 = phi_6672_;
let _e826 = phi_6671_;
let _e828 = phi_6670_;
let _e830 = phi_7511_;
let _e832 = phi_7481_;
let _e834 = phi_7010_;
let _e836 = phi_6782_;
let _e838 = phi_6739_;
local_5 = _e824;
local_65 = _e834;
local_66 = _e826;
local_6 = _e824;
local_7 = _e826;
local_8 = _e836;
local_9 = _e838;
local_10 = _e822;
local_11 = _e832;
local_12 = _e830;
local_13 = _e830;
local_82 = _e822;
local_33 = _e822;
local_94 = _e822;
let _e839 = (_e778 < 0f);
let _e840 = select(1i, 2i, _e839);
local_18 = _e839;
local_25 = _e840;
local_42 = _e839;
local_43 = _e839;
if (_e828 < _e840) {
if (_e828 > 0i) {
let _e845 = ((_e826 > 0.01f) || (_e824 > 0.02f));
phi_2529_ = _e845;
if !(_e845) {
let _e848 = rd_2[1u];
phi_2529_ = (_e848 > -0.001f);
}
let _e851 = phi_2529_;
if _e851 {
break;
}
let _e852 = bnH;
phi_2572_ = _e852;
if _e852 {
let _e854 = rd_2[0u];
if (_e854 > 0f) {
let _e857 = bnRo[0u];
phi_6673_ = (5.2f - _e857);
} else {
let _e860 = bnRo[0u];
phi_6673_ = (6.5f + _e860);
}
let _e863 = phi_6673_;
let _e864 = rd_2[0u];
let _e869 = bnRo[2u];
let _e874 = bnRo[1u];
let _e877 = rd_2[1u];
phi_2572_ = (min((_e863 / max(abs(_e864), 0.0001f)), ((24f - _e869) * _e818)) < (-(_e874) / _e877));
}
let _e881 = phi_2572_;
if _e881 {
break;
}
let _e882 = bnRo;
ro0_ = _e882;
let _e883 = rd_2;
rd0_ = _e883;
let _e884 = bnRo;
let _e888 = bnRo[1u];
let _e891 = rd_2[1u];
let _e894 = (_e884.xz - ((_e883.xz * _e888) / vec2(_e891)));
bnWet = true;
let _e895 = bnRo[1u];
bnRo[1u] = -(_e895);
let _e897 = rd_2[1u];
let _e899 = bnPhr;
let _e903 = bnGain;
let _e906 = bnH;
param_53 = ((_e894 * vec2<f32>(2.5f, 6f)) + (vec2<f32>(0.1f, 0.16f) * _e754));
let _e915 = noise_f((&param_53));
param_54 = ((_e894 * vec2<f32>(7f, 13f)) - (vec2<f32>(0.1f, 0.2f) * _e754));
let _e919 = noise_f((&param_54));
let _e923 = rd_2[1u];
rd_2[1u] = max((-(_e897) + ((((((0.035f + (0.03f * _e899)) + ((0.03f * _e793) * _e903)) * select(1f, 0.5f, _e906)) * max(-(_e778), 0f)) * ((_e915 + _e919) - 1f)) * smoothstep(0f, 0.25f, -(_e923)))), 0.002f);
}
phi_6700_ = _e826;
phi_6681_ = _e822;
phi_6674_ = 0i;
phi_7515_ = _e830;
phi_7485_ = _e832;
phi_6737_ = _e838;
loop {
let _e930 = phi_6700_;
let _e932 = phi_6681_;
let _e934 = phi_6674_;
let _e936 = phi_7515_;
let _e938 = phi_7485_;
let _e940 = phi_6737_;
phi_7570_ = _e932;
phi_7546_ = _e930;
phi_7514_ = _e936;
phi_7484_ = _e938;
phi_7013_ = _e834;
phi_6736_ = _e940;
if (_e934 < 16i) {
param_55 = f32(_e934);
bnTake_f((&param_55));
let _e943 = bnRo;
param_56 = _e943;
let _e944 = rd_2;
param_57 = _e944;
param_58 = _e818;
let _e945 = bnPlane_f((&param_56), (&param_57), (&param_58), (&param_59));
let _e946 = param_59;
let _e948 = bnB[1u];
let _e949 = -(_e948);
let _e950 = bnRo;
let _e952 = rd_2;
let _e955 = (_e950.xy + (_e952.xy * _e945));
q_5 = _e955;
let _e957 = rd_2[1u];
let _e958 = (_e957 < 0f);
phi_2693_ = _e958;
if _e958 {
let _e960 = q_5[1u];
phi_2693_ = (_e960 < select(-0.1f, 0.9f, _e819));
}
let _e963 = phi_2693_;
phi_2709_ = _e963;
if !(_e963) {
let _e965 = rd_2[1u];
let _e966 = (_e965 > 0f);
phi_2708_ = _e966;
if _e966 {
let _e968 = q_5[1u];
let _e970 = bnA[2u];
phi_2708_ = (_e968 > (_e970 + 0.5f));
}
let _e974 = phi_2708_;
phi_2709_ = _e974;
}
let _e976 = phi_2709_;
phi_2740_ = _e976;
if !(_e976) {
let _e979 = rd_2[0u];
let _e981 = rd_2[2u];
let _e982 = bnBend;
let _e987 = (abs(_e979) > (_e981 * ((0.9f * abs(_e982)) + 0.1f)));
phi_2739_ = _e987;
if _e987 {
let _e989 = q_5[0u];
let _e991 = bnA[1u];
let _e993 = rd_2[0u];
let _e997 = bnA[3u];
phi_2739_ = (((_e989 - _e991) * sign(_e993)) > (_e997 + 0.5f));
}
let _e1001 = phi_2739_;
phi_2740_ = _e1001;
}
let _e1003 = phi_2740_;
if _e1003 {
phi_7570_ = _e932;
phi_7546_ = _e930;
phi_7514_ = _e936;
phi_7484_ = _e938;
phi_7013_ = _e834;
phi_6736_ = _e940;
break;
}
param_60 = _e955;
let _e1004 = bnCurve_f((&param_60), (&param_61), (&param_62));
let _e1005 = param_61;
n_1 = _e1005;
let _e1006 = param_62;
param_63 = _e1006;
let _e1007 = bnThick_f((&param_63));
let _e1008 = bnPx;
let _e1011 = n_1[1u];
let _e1014 = n_1[0u];
let _e1015 = n_1[0u];
let _e1017 = n_1[1u];
let _e1020 = vec3<f32>(-(_e1011), _e1014, ((_e949 * _e1015) - (_e946 * _e1017)));
let _e1021 = rd_2;
let _e1022 = cross(_e1020, _e1021);
let _e1023 = (_e1005 * _e1004);
let _e1024 = n_1[1u];
let _e1026 = n_1[0u];
let _e1036 = (dot(vec3<f32>(_e1023.x, _e1023.y, (((_e949 * _e1024) + (_e946 * _e1026)) * _e1004)), _e1022) / max(length(_e1022), 0.001f));
let _e1038 = q_5[0u];
let _e1040 = bnA[1u];
param_64 = (abs(_e1036) - _e1007);
param_65 = (_e945 * _e1008);
let _e1045 = bnIn_f((&param_64), (&param_65));
let _e1055 = bnH;
if _e1055 {
phi_6675_ = 1f;
} else {
let _e1057 = q_5[1u];
phi_6675_ = smoothstep(-0.02f, 0.04f, _e1057);
}
let _e1060 = phi_6675_;
let _e1061 = ((((_e1045 * smoothstep(0f, 0.006f, _e1007)) * step(abs(_e1004), ((_e1007 * 6f) + 0.02f))) * step(0.12f, _e945)) * _e1060);
let _e1062 = (_e1061 > 0.01f);
if (_e1062 && (_e932 >= 0i)) {
phi_7570_ = _e932;
phi_7546_ = _e930;
phi_7514_ = _e936;
phi_7484_ = _e938;
phi_7013_ = _e1061;
phi_6736_ = _e940;
break;
}
phi_7571_ = _e932;
phi_7520_ = _e936;
phi_7490_ = _e938;
phi_6743_ = _e940;
phi_6695_ = _e930;
if _e1062 {
hIt = vec4<f32>(_e1036, _e1007, _e1006, select(0f, 16f, (_e1038 < _e1040)));
phi_7571_ = _e934;
phi_7520_ = _e1022;
phi_7490_ = _e1020;
phi_6743_ = _e945;
phi_6695_ = _e1061;
}
let _e1067 = phi_7571_;
let _e1069 = phi_7520_;
let _e1071 = phi_7490_;
let _e1073 = phi_6743_;
let _e1075 = phi_6695_;
local_55 = _e1075;
local_56 = _e1067;
local_57 = _e1069;
local_58 = _e1071;
local_59 = _e1073;
if (_e1075 > 0.98f) {
phi_7570_ = _e1067;
phi_7546_ = _e1075;
phi_7514_ = _e1069;
phi_7484_ = _e1071;
phi_7013_ = _e834;
phi_6736_ = _e1073;
break;
}
continue;
} else {
break;
}
continuing {
let _e3141 = local_55;
phi_6700_ = _e3141;
let _e3144 = local_56;
phi_6681_ = _e3144;
phi_6674_ = (_e934 + 1i);
let _e3148 = local_57;
phi_7515_ = _e3148;
let _e3151 = local_58;
phi_7485_ = _e3151;
let _e3154 = local_59;
phi_6737_ = _e3154;
}
}
let _e1079 = phi_7570_;
let _e1081 = phi_7546_;
let _e1083 = phi_7514_;
let _e1085 = phi_7484_;
let _e1087 = phi_7013_;
let _e1089 = phi_6736_;
local_47 = _e1079;
local_49 = _e1081;
local_50 = _e1083;
local_51 = _e1085;
local_52 = _e1087;
local_54 = _e1089;
phi_6708_ = 0i;
phi_7556_ = _e824;
phi_6784_ = _e836;
loop {
let _e1091 = phi_6708_;
let _e1093 = phi_7556_;
let _e1095 = phi_6784_;
local_48 = _e1093;
local_53 = _e1095;
let _e1096 = (_e1091 < 1i);
phi_2899_ = _e1096;
if _e1096 {
let _e1098 = rd_2[1u];
let _e1099 = (_e1098 > 0f);
phi_2898_ = _e1099;
if !(_e1099) {
let _e1102 = bnRo[1u];
phi_2898_ = (_e1102 > 1.2f);
}
let _e1105 = phi_2898_;
phi_2899_ = _e1105;
}
let _e1107 = phi_2899_;
if _e1107 {
let _e1108 = bnH;
let _e1110 = bnH;
let _e1111 = select(0.6f, 0.75f, _e1110);
let _e1113 = rd_2[0u];
if (abs(_e1113) < 0.001f) {
phi_6725_ = 1000f;
} else {
let _e1116 = rd_2[0u];
phi_6725_ = (1f / _e1116);
}
let _e1119 = phi_6725_;
let _e1121 = rd_2[1u];
if (abs(_e1121) < 0.001f) {
phi_6726_ = 1000f;
} else {
let _e1124 = rd_2[1u];
phi_6726_ = (1f / _e1124);
}
let _e1127 = phi_6726_;
iv = vec2<f32>(_e1119, _e1127);
let _e1130 = bnRo[1u];
let _e1133 = iv[1u];
let _e1134 = ((select(1.5f, 3.4f, _e1108) - _e1130) * _e1133);
let _e1135 = bnH;
let _e1137 = bnRo[1u];
let _e1139 = iv[1u];
let _e1140 = ((select(3.4f, 5.2f, _e1135) - _e1137) * _e1139);
let _e1142 = bnH;
if _e1142 {
let _e1143 = bnBend;
phi_6727_ = max(0.2f, -(_e1143));
} else {
phi_6727_ = 0.1f;
}
let _e1147 = phi_6727_;
let _e1150 = bnRo[0u];
let _e1153 = iv[0u];
let _e1154 = (((-(_e1111) - _e1147) - _e1150) * _e1153);
let _e1155 = bnBend;
let _e1159 = bnRo[0u];
let _e1161 = iv[0u];
let _e1162 = (((_e1111 + (3.4f * max(_e1155, 0f))) - _e1159) * _e1161);
let _e1167 = bnZ0_;
let _e1168 = bnStep;
let _e1172 = bnRo[2u];
phi_6753_ = 1000f;
phi_6752_ = max(0.15f, max(min(_e1154, _e1162), min(_e1134, _e1140)));
phi_6751_ = 0i;
phi_6799_ = _e1095;
loop {
let _e1181 = phi_6753_;
let _e1183 = phi_6752_;
let _e1185 = phi_6751_;
let _e1187 = phi_6799_;
phi_6798_ = _e1187;
phi_6762_ = _e1181;
if (_e1185 < 30i) {
if (_e1183 > min(min((((_e1167 + (_e1168 * 15.6f)) - _e1172) * _e818), _e1089), min(max(_e1154, _e1162), max(_e1134, _e1140)))) {
phi_6798_ = _e1187;
phi_6762_ = _e1181;
break;
}
let _e1190 = bnRo;
let _e1191 = rd_2;
param_66 = (_e1190 + (_e1191 * _e1183));
let _e1194 = bnSpine_f((&param_66));
let _e1195 = bnPx;
let _e1197 = (_e1194 / (_e1183 * _e1195));
phi_6804_ = _e1187;
phi_6763_ = _e1181;
if (_e1197 < _e1181) {
phi_6804_ = _e1183;
phi_6763_ = _e1197;
}
let _e1200 = phi_6804_;
let _e1202 = phi_6763_;
local_62 = _e1202;
local_64 = _e1200;
if (_e1197 < 0.5f) {
phi_6798_ = _e1200;
phi_6762_ = _e1202;
break;
}
if (_e1194 > 0.45f) {
phi_6757_ = (_e1194 - 0.2f);
} else {
let _e1206 = bnNext;
phi_6757_ = min(_e1194, (_e1206 + 0.03f));
}
let _e1210 = phi_6757_;
local_63 = (_e1183 + max(_e1210, 0.01f));
continue;
} else {
break;
}
continuing {
let _e3186 = local_62;
phi_6753_ = _e3186;
let _e3189 = local_63;
phi_6752_ = _e3189;
phi_6751_ = (_e1185 + 1i);
let _e3193 = local_64;
phi_6799_ = _e3193;
}
}
let _e1215 = phi_6798_;
let _e1217 = phi_6762_;
local_60 = (1f - smoothstep(0.5f, 1.6f, _e1217));
local_61 = _e1215;
continue;
} else {
break;
}
continuing {
phi_6708_ = (_e1091 + 1i);
let _e3175 = local_60;
phi_7556_ = _e3175;
let _e3178 = local_61;
phi_6784_ = _e3178;
}
}
continue;
} else {
break;
}
continuing {
let _e3113 = local_47;
phi_6683_ = _e3113;
let _e3116 = local_48;
phi_6672_ = _e3116;
let _e3119 = local_49;
phi_6671_ = _e3119;
phi_6670_ = (_e828 + 1i);
let _e3123 = local_50;
phi_7511_ = _e3123;
let _e3126 = local_51;
phi_7481_ = _e3126;
let _e3129 = local_52;
phi_7010_ = _e3129;
let _e3132 = local_53;
phi_6782_ = _e3132;
let _e3135 = local_54;
phi_6739_ = _e3135;
}
}
let _e1223 = local_5;
let _e1224 = (_e1223 > 0.02f);
let _e3202 = local_65;
phi_7008_ = _e3202;
if _e1224 {
let _e3204 = local_66;
phi_7008_ = _e3204;
}
let _e1226 = phi_7008_;
let _e1228 = local_6;
let _e1230 = local_7;
let _e1231 = select(_e1230, _e1228, _e1224);
let _e1233 = local_8;
let _e1235 = local_9;
let _e1236 = select(_e1235, _e1233, _e1224);
let _e1238 = rd_2[1u];
if (_e1238 < -0.001f) {
let _e1241 = bnRo[1u];
let _e1243 = rd_2[1u];
phi_6808_ = (-(_e1241) / _e1243);
} else {
phi_6808_ = 1000f;
}
let _e1246 = phi_6808_;
let _e1247 = (_e1231 > 0f);
let _e1248 = bnRo;
let _e1249 = rd_2;
if _e1247 {
phi_6810_ = _e1236;
} else {
phi_6810_ = min(_e1246, 60f);
}
let _e1252 = phi_6810_;
q_6 = (_e1248 + (_e1249 * _e1252));
N_1 = vec3<f32>(0f, 1f, 0f);
phi_7334_ = 0f;
phi_7161_ = vec3<f32>(0.5f, 0.5f, 0.5f);
phi_6838_ = 0f;
phi_6828_ = 0f;
phi_6811_ = 0i;
loop {
let _e1256 = phi_7334_;
let _e1258 = phi_7161_;
let _e1260 = phi_6838_;
let _e1262 = phi_6828_;
let _e1264 = phi_6811_;
local_71 = _e1258;
local_73 = _e1262;
local_17 = _e1260;
local_21 = _e1256;
local_40 = _e1260;
let _e1265 = (_e1264 < 1i);
phi_3151_ = _e1265;
if _e1265 {
phi_3151_ = (_e1247 && !(_e1224));
}
let _e1269 = phi_3151_;
if _e1269 {
let _e1271 = local_10;
let _e1272 = f32(_e1271);
let _e1274 = hIt[2u];
let _e1276 = local_11;
let _e1279 = local_12;
let _e1284 = local_13;
let _e1285 = (_e1284 / vec3(max(length(_e1279), 0.001f)));
let _e1286 = cross(_e1285, normalize(_e1276));
let _e1288 = hIt[0u];
let _e1290 = hIt[1u];
let _e1293 = clamp((_e1288 / max(_e1290, 0.0001f)), -1f, 1f);
let _e1295 = rd_2;
N_1 = normalize((((_e1285 * _e1293) + ((_e1286 * select(1f, -1f, (dot(_e1286, _e1295) > 0f))) * sqrt((1f - (_e1293 * _e1293))))) + vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
let _e1311 = hIt[3u];
param_67 = vec2<f32>((_e1274 * 3f), (_e1293 * 0.7f));
param_68 = (_e1272 + _e1311);
param_69 = (1f - _e1274);
let _e1314 = bnBone_f((&param_67), (&param_68), (&param_69));
let _e1316 = hIt[3u];
let _e1319 = ((_e1274 * 5f) + ((_e1272 + _e1316) * 0.37f));
let _e1322 = (floor(_e1319) + (_e1272 * 3.1f));
let _e1330 = hIt[1u];
let _e1332 = vec2<f32>(((fract(_e1319) - 0.5f) * 0.5f), ((_e1293 - (0.6f * sin((_e1322 * 5f)))) * _e1330));
a_3 = _e1332;
let _e1334 = bnH;
local_69 = _e1274;
local_70 = _e1272;
phi_3256_ = _e1334;
if !(_e1334) {
phi_3256_ = (sin((_e1322 * 9f)) < 0f);
}
let _e1340 = phi_3256_;
if _e1340 {
phi_7535_ = 0.0001f;
} else {
phi_7535_ = (0.045f + (0.02f * sin((_e1322 * 7f))));
}
let _e1346 = phi_7535_;
let _e1347 = (length(_e1332) / _e1346);
if (_e1347 > 0.001f) {
let _e1350 = a_3[0u];
let _e1352 = a_3[1u];
phi_7536_ = atan2(_e1350, _e1352);
} else {
phi_7536_ = 0f;
}
let _e1355 = phi_7536_;
let _e1374 = (((1f - (0.8f * _e779)) * (1f - smoothstep(0.6f, 1f, _e1347))) * mix(1f, (0.5f + (0.5f * cos(((_e1355 * 17f) + ((2f * sin(((_e1355 * 2f) + (_e754 * 0.4f)))) * _e1347))))), smoothstep(0.3f, 0.9f, _e1347)));
local_67 = _e1374;
local_68 = mix((_e1314 * mix(0.5f, 1f, smoothstep(0.6f, 1.6f, _e1347))), mix(vec3<f32>(0.8f, 0.52f, 0.42f), vec3<f32>(1.2f, 1.15f, 1.05f), vec3(smoothstep(0f, 0.4f, _e1347))), vec3(_e1374));
continue;
} else {
break;
}
continuing {
let _e3213 = local_67;
phi_7334_ = _e3213;
let _e3216 = local_68;
phi_7161_ = _e3216;
let _e3219 = local_69;
phi_6838_ = _e3219;
let _e3222 = local_70;
phi_6828_ = _e3222;
phi_6811_ = (_e1264 + 1i);
}
}
let _e3234 = local_71;
phi_7159_ = _e3234;
let _e3239 = local_73;
phi_6826_ = _e3239;
phi_6812_ = 0i;
loop {
let _e1385 = phi_7159_;
let _e1387 = phi_6826_;
let _e1389 = phi_6812_;
local_15 = _e1387;
local_16 = _e1387;
local_77 = _e1385;
local_39 = _e1387;
if ((_e1389 < 1i) && _e1224) {
let _e1392 = q_6;
let _e1393 = rd_2;
let _e1395 = (_e1392 - (_e1393 * 0.025f));
param_70 = (_e1395 + vec3<f32>(0.008f, 0f, 0f));
let _e1397 = bnSpine_f((&param_70));
param_71 = (_e1395 + vec3<f32>(0f, 0.008f, 0f));
let _e1399 = bnSpine_f((&param_71));
param_72 = (_e1395 + vec3<f32>(0f, 0f, 0.008f));
let _e1401 = bnSpine_f((&param_72));
param_73 = _e1395;
let _e1403 = bnSpine_f((&param_73));
N_1 = normalize(((vec3<f32>(_e1397, _e1399, _e1401) - vec3(_e1403)) + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
let _e1409 = q_6[2u];
let _e1412 = q_6[0u];
let _e1415 = q_6[1u];
param_74 = vec2<f32>((_e1409 * 1.3f), ((_e1412 * 3f) + (_e1415 * 2f)));
param_75 = 3f;
param_76 = 0.5f;
let _e1419 = bnBone_f((&param_74), (&param_75), (&param_76));
let _e1420 = q_6[2u];
let _e1421 = bnZ0_;
let _e1423 = bnStep;
local_72 = _e1419;
local_74 = clamp(((_e1420 - _e1421) / _e1423), 0f, 15f);
continue;
} else {
break;
}
continuing {
let _e3236 = local_72;
phi_7159_ = _e3236;
let _e3241 = local_74;
phi_6826_ = _e3241;
phi_6812_ = (_e1389 + 1i);
}
}
let _e1427 = bnH;
let _e1428 = select(11.8f, 12.3f, _e1427);
param_77 = _e1428;
let _e1429 = bnAxis_f((&param_77));
ks = _e1429;
let _e1430 = bnRo;
let _e1431 = rd_2;
let _e1433 = bnRo[2u];
let _e1441 = bnH;
if _e1441 {
phi_6813_ = vec2<f32>(0.35f, 0.3f);
} else {
let _e1443 = ks[1u];
phi_6813_ = vec2<f32>(-0.6f, (_e1443 - 1.2f));
}
let _e1447 = phi_6813_;
let _e1449 = bnH;
if _e1449 {
phi_6814_ = vec2<f32>(3.4f, 3.4f);
} else {
let _e1450 = bnBend;
phi_6814_ = vec2<f32>((2.4f + (3f * clamp(_e1450, 0f, 1f))), 5.4f);
}
let _e1456 = phi_6814_;
let _e1457 = ((((_e1430 + (_e1431 * ((_e1428 - _e1433) * _e818))).xy - _e1429.xy) + _e1447) / _e1456);
sk = _e1457;
phi_6817_ = 1f;
phi_6815_ = 0i;
loop {
let _e1459 = phi_6817_;
let _e1461 = phi_6815_;
local_14 = _e1459;
local_24 = _e1459;
local_35 = _e1459;
let _e1462 = (_e1461 < 1i);
phi_3480_ = _e1462;
if _e1462 {
let _e1463 = (_e1231 < 1f);
phi_3472_ = _e1463;
if _e1463 {
let _e1465 = sk[0u];
phi_3472_ = (abs((_e1465 - 0.5f)) < 0.6f);
}
let _e1470 = phi_3472_;
phi_3479_ = _e1470;
if _e1470 {
let _e1472 = sk[1u];
phi_3479_ = (abs(_e1472) < 0.35f);
}
let _e1476 = phi_3479_;
phi_3480_ = _e1476;
}
let _e1478 = phi_3480_;
if _e1478 {
param_78 = _e1457;
let _e1479 = bnSkull_f((&param_78));
local_75 = _e1479;
continue;
} else {
break;
}
continuing {
let _e3247 = local_75;
phi_6817_ = _e3247;
phi_6815_ = (_e1461 + 1i);
}
}
let _e1482 = local_14;
let _e1484 = (1f - smoothstep(-0.05f, 0.01f, _e1482));
let _e1486 = local_15;
let _e1491 = given.uBands[i32((_e1486 + 0.5f))];
let _e1492 = bnGain;
let _e1493 = (_e1491 * _e1492);
let _e1494 = N_1;
let _e1495 = rd_2;
let _e1498 = clamp((1f + dot(_e1494, _e1495)), 0f, 1f);
let _e1500 = local_16;
param_79 = (_e1500 * 0.2667f);
let _e1502 = kindColour_f((&param_79));
let _e1506 = local_17;
let _e1511 = ((mix(_e1502, vec3<f32>(0.8f, 0.95f, 0.85f), vec3<f32>(0.2f, 0.2f, 0.2f)) * _e1493) * (1.15f - smoothstep(0.1f, 1.1f, ((_e1506 + 0.7f) - _e1493))));
phi_7374_ = _e1236;
let _e3261 = local_77;
phi_7154_ = _e3261;
phi_6845_ = vec3<f32>(0f, 0f, 0f);
phi_6842_ = 0i;
loop {
let _e1513 = phi_7374_;
let _e1515 = phi_7154_;
let _e1517 = phi_6845_;
let _e1519 = phi_6842_;
local_91 = _e1517;
local_41 = _e1515;
let _e1521 = bnH;
if ((_e1519 < 1i) && !(_e1521)) {
let _e1524 = rd_2;
param_80 = _e1524;
let _e1525 = bnWater_f((&param_80));
let _e1527 = ((vec3<f32>(0.25f, 0.6f, 0.6f) * _e646) * _e780);
let _e1528 = bnHaze;
phi_7362_ = _e1528;
phi_7350_ = _e1515;
phi_7299_ = 0i;
loop {
let _e1530 = phi_7362_;
let _e1532 = phi_7350_;
let _e1534 = phi_7299_;
local_78 = _e1532;
local_22 = _e1532;
local_23 = _e1530;
let _e1535 = (_e1534 < 1i);
phi_3566_ = _e1535;
if _e1535 {
phi_3566_ = (!(_e1247) && (_e1246 < 40f));
}
let _e1540 = phi_3566_;
if _e1540 {
let _e1541 = bnPx;
let _e1543 = rd_2[1u];
let _e1546 = ((_e1246 * _e1541) / max(-(_e1543), 0.03f));
let _e1550 = (1f / (1f + ((_e1546 * _e1546) * 500f)));
let _e1551 = q_6;
let _e1552 = _e1551.xz;
g = _e1552;
param_81 = (_e1552 * 0.9f);
let _e1554 = noise_f((&param_81));
param_82 = (_e1552 * 3.1f);
let _e1556 = noise_f((&param_82));
let _e1558 = g[1u];
let _e1561 = g[0u];
param_83 = (_e1552 * 1.4f);
let _e1565 = noise_f((&param_83));
let _e1569 = (sin((((_e1558 * 15f) + (_e1561 * 5f)) + (5f * _e1565))) * _e1554);
N_1 = normalize(vec3<f32>((0.5f - _e1556), 1.6f, (((0.35f * _e1569) * _e1550) + (0.5f * (_e1554 - 0.5f)))));
param_84 = 0.6f;
let _e1584 = rot_f((&param_84));
param_85 = ((_e1584 * _e1552) * 41f);
let _e1587 = noise_f((&param_85));
let _e1594 = mix((mix(vec3<f32>(0.36f, 0.35f, 0.29f), vec3<f32>(0.68f, 0.66f, 0.57f), vec3((0.5f * (_e1554 + _e1556)))) * (0.75f + ((0.5f * _e1587) * _e1550))), vec3<f32>(0.85f, 0.8f, 0.66f), vec3((_e646 * 0.6f)));
phi_7465_ = _e1594;
if (_e778 > 0f) {
let _e1598 = given.uKind[2i];
phi_7465_ = mix(_e1594, (mix(vec3<f32>(0.75f, 0.62f, 0.46f), _e1598, vec3<f32>(0.55f, 0.55f, 0.55f)) * ((0.85f + (0.3f * _e1556)) + ((0.25f * _e1569) * _e1550))), vec3(_e779));
}
let _e1609 = phi_7465_;
let _e1611 = local_18;
phi_7466_ = _e1609;
if _e1611 {
phi_7466_ = (_e1609 * (1f - (0.8f * max(-(_e778), 0f))));
}
let _e1618 = phi_7466_;
let _e1620 = q_6[2u];
let _e1624 = q_6[0u];
let _e1625 = q_6[2u];
param_86 = _e1625;
let _e1626 = bnAxis_f((&param_86));
param_87 = vec2<f32>(((_e1620 - 1.2f) * 0.1f), (0.5f - (0.3f * (_e1624 - _e1626.x))));
let _e1632 = bnPiece_f((&param_87));
m = _e1632;
let _e1633 = _e1632.xyz;
let _e1635 = m[3u];
let _e1640 = m[3u];
let _e1641 = bnGain;
let _e1648 = bnGain;
local_80 = (_e1530 + (((_e1633 * _e1648) * 0.4f) * (0.2f + smoothstep(0.35f, 0.8f, _e1556))));
local_81 = (_e1618 * mix(vec3<f32>(1.2f, 1.2f, 1.2f), ((_e1633 / vec3(max(_e1635, 0.02f))) * 1.5f), vec3((clamp((_e1640 * _e1641), 0f, 1f) * 0.7f))));
continue;
} else {
break;
}
continuing {
let _e3270 = local_80;
phi_7362_ = _e3270;
let _e3273 = local_81;
phi_7350_ = _e3273;
phi_7299_ = (_e1534 + 1i);
}
}
if _e1247 {
let _e3281 = local_82;
phi_7302_ = _e3281;
} else {
let _e1657 = q_6[2u];
let _e1658 = bnZ0_;
let _e1660 = bnStep;
phi_7302_ = i32((((_e1657 - _e1658) / _e1660) + 1.5f));
}
let _e1665 = phi_7302_;
phi_7308_ = 1f;
phi_7303_ = 0i;
loop {
let _e1667 = phi_7308_;
let _e1669 = phi_7303_;
local_19 = _e1667;
let _e1670 = (_e1669 < 1i);
phi_3783_ = _e1670;
if _e1670 {
let _e1672 = (_e1247 && !(_e1224));
phi_3782_ = _e1672;
if !(_e1672) {
phi_3782_ = (!(_e1247) && (_e1246 < 40f));
}
let _e1678 = phi_3782_;
phi_3783_ = _e1678;
}
let _e1680 = phi_3783_;
if _e1680 {
let _e1681 = bnLamp;
let _e1682 = q_6;
let _e1684 = bnSunD_f();
if _e1247 {
phi_7458_ = (_e1665 - 3i);
} else {
if (_e778 > 0.5f) {
phi_7456_ = (_e1665 - 5i);
} else {
phi_7456_ = 0i;
}
let _e1692 = phi_7456_;
phi_7458_ = _e1692;
}
let _e1694 = phi_7458_;
if (_e778 > 0.5f) {
phi_7459_ = (_e1665 + 1i);
} else {
phi_7459_ = min(_e1665, 8i);
}
let _e1699 = phi_7459_;
let _e1700 = q_6;
param_88 = _e1700;
param_89 = mix((_e1681 - _e1682), (_e1684 * 8f), vec3(_e779));
param_90 = 0.03f;
param_91 = _e1694;
param_92 = _e1699;
let _e1701 = bnShadow_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
local_83 = _e1701;
continue;
} else {
break;
}
continuing {
let _e3284 = local_83;
phi_7308_ = _e3284;
phi_7303_ = (_e1669 + 1i);
}
}
phi_7313_ = 1f;
phi_7304_ = 0i;
loop {
let _e1704 = phi_7313_;
let _e1706 = phi_7304_;
local_20 = _e1704;
let _e1707 = (_e1706 < 1i);
phi_3855_ = _e1707;
if _e1707 {
let _e1710 = (!(_e1247) && (_e1246 < 20f));
phi_3854_ = _e1710;
if _e1710 {
phi_3854_ = (_e641 > 0.01f);
}
let _e1713 = phi_3854_;
phi_3855_ = _e1713;
}
let _e1715 = phi_3855_;
if _e1715 {
let _e1716 = bnLamp2_;
let _e1717 = q_6;
param_93 = _e1717;
param_94 = (_e1716 - _e1717);
param_95 = 0.03f;
param_96 = 0i;
param_97 = 8i;
let _e1719 = bnShadow_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
local_84 = _e1719;
continue;
} else {
break;
}
continuing {
let _e3293 = local_84;
phi_7313_ = _e3293;
phi_7304_ = (_e1706 + 1i);
}
}
let _e1721 = bnLamp2_;
let _e1722 = q_6;
let _e1723 = (_e1721 - _e1722);
let _e1724 = dot(_e1723, _e1723);
param_98 = _e1722;
let _e1726 = N_1;
param_99 = _e1726;
param_100 = 0.08f;
let _e1727 = bnLit_f((&param_98), (&param_99), (&param_100));
let _e1729 = local_19;
let _e1733 = local_20;
let _e1735 = N_1;
let _e1747 = bnDeep;
let _e1749 = N_1[1u];
let _e1754 = N_1[1u];
let _e1759 = ((((_e1727 * _e1729) + ((((vec3<f32>(3.6f, 3f, 2.1f) * _e641) * _e1733) * clamp((((dot(_e1735, _e1723) / sqrt((_e1724 + 0.0001f))) * 0.8f) + 0.2f), 0f, 1f)) / vec3((_e1724 + 0.5001f)))) + (_e1747 * (0.8f + (0.6f * _e1749)))) + (_e1527 * (0.3f + (0.7f * clamp(_e1754, 0f, 1f)))));
phi_7341_ = _e1759;
if (_e778 > 0f) {
let _e1763 = given.uKind[0i];
let _e1766 = N_1[1u];
phi_7341_ = (_e1759 + ((((mix(vec3<f32>(0.3f, 0.32f, 0.36f), _e1763, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e779) * (0.55f + (0.45f * _e1766))) * (1f - (0.88f * _e648))) * (1f + (0.5f * _e646))));
}
let _e1778 = phi_7341_;
let _e1781 = given.uKind[4i];
let _e1784 = given.uKeys;
let _e1786 = bnGain;
let _e1790 = local_21;
let _e1792 = (_e1778 + ((((mix(vec3<f32>(1f, 0.8f, 0.6f), _e1781, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1784) * _e1786) * 1.5f) * _e1790));
phi_7353_ = _e1792;
if _e1247 {
phi_7353_ = (_e1792 + ((_e1511 * (0.1f + ((1.2f * _e1498) * _e1498))) * select(1f, 0.5f, _e1224)));
}
let _e1801 = phi_7353_;
let _e1803 = given.uHits;
let _e1809 = bnRo;
let _e1810 = (vec3<f32>(0.2f, (0.4f - (0.25f * _e1803)), (2.1f + (2.2f * _e652))) - _e1809);
w_2 = _e1810;
let _e1811 = rd_2;
let _e1816 = w_2[2u];
let _e1820 = w_2[2u];
let _e1821 = (((_e1811.xy * _e818) - (_e1810.xy / vec2(_e1816))) * _e1820);
o_2 = _e1821;
let _e1827 = (length((_e1821 * vec2<f32>(0.75f, 1.2f))) / (0.42f + (0.5f * (1f - _e1803))));
let _e1829 = bnFog;
let _e1832 = rd_2[1u];
let _e1835 = (exp((-(_e1246) * _e1829)) * smoothstep(0f, 0.004f, -(_e1832)));
let _e1837 = local_22;
let _e1841 = local_23;
if _e1247 {
let _e1845 = bnFog;
phi_7387_ = exp((-(_e1513) * _e1845));
} else {
phi_7387_ = _e1835;
}
let _e1849 = phi_7387_;
let _e1851 = mix(_e1525, ((_e1837 * _e1801) + select(_e1841, vec3<f32>(0f, 0f, 0f), vec3(_e1247))), vec3(_e1849));
if _e1247 {
let _e1852 = bnRo;
let _e1853 = rd_2;
param_101 = (_e1852 + (_e1853 * min(_e1246, 60f)));
param_102 = vec3<f32>(0f, 1f, 0f);
param_103 = 0.08f;
let _e1857 = bnLit_f((&param_101), (&param_102), (&param_103));
let _e1858 = bnDeep;
phi_7388_ = mix(_e1525, (((_e1857 + _e1858) + _e1527) * 0.6f), vec3(_e1835));
} else {
phi_7388_ = _e1851;
}
let _e1865 = phi_7388_;
let _e1869 = given.uKind[2i];
let _e1875 = vec3(_e779);
let _e1877 = bnMilk;
let _e1878 = bnDrone;
let _e1884 = sk[1u];
let _e1890 = local_24;
param_104 = (_e1890 - 0.004f);
param_105 = 0.008f;
let _e1892 = bnIn_f((&param_104), (&param_105));
let _e1898 = given.uOwn[4i];
let _e1904 = rd_2;
let _e1906 = q_6;
param_106 = _e1906;
param_107 = -(_e1904);
param_108 = 1f;
let _e1907 = bnLit_f((&param_106), (&param_107), (&param_108));
let _e1913 = mix(mix(_e1865, (mix((_e1525 * 0.25f), ((mix(vec3<f32>(0.75f, 0.62f, 0.46f), _e1869, vec3<f32>(0.55f, 0.55f, 0.55f)) * 0.25f) * (1f - (0.9f * _e648))), _e1875) + (((_e1877 * (0.035f + (0.06f * _e1878))) * _e1484) * (0.6f + (_e1884 * 2.5f)))), vec3((0.9f * _e1892))), ((((vec3<f32>(0.5f, 0.46f, 0.36f) * (1f - (0.85f * max(-(_e1898), 0f)))) * _e1907) * 1.4f) + (_e1525 * 0.4f)), vec3(_e1226));
if _e1247 {
phi_7415_ = mix(_e1913, _e1851, vec3(_e1231));
} else {
phi_7415_ = _e1913;
}
let _e1917 = phi_7415_;
phi_7429_ = _e1917;
phi_7422_ = _e1513;
phi_7416_ = 0i;
loop {
let _e1919 = phi_7429_;
let _e1921 = phi_7422_;
let _e1923 = phi_7416_;
local_76 = _e1921;
local_32 = _e1919;
let _e1925 = local_25;
let _e1927 = bnPhr;
if ((_e1923 < _e1925) && (_e1927 > 0.01f)) {
phi_7421_ = _e1921;
if (_e1923 > 0i) {
let _e1931 = bnWet;
if !(_e1931) {
break;
}
let _e1933 = ro0_;
bnRo = _e1933;
let _e1934 = rd0_;
rd_2 = _e1934;
phi_7421_ = 1000f;
}
let _e1936 = phi_7421_;
let _e1940 = (6.4f - (2.8f * cos((_e700 * 0.06f))));
let _e1941 = rd_2;
let _e1944 = (*p_5);
local_86 = _e1936;
phi_7432_ = vec2<f32>(0f, 0f);
phi_7426_ = 1000f;
phi_7419_ = 1000f;
phi_7418_ = 1f;
phi_7417_ = 0i;
loop {
let _e1954 = phi_7432_;
let _e1956 = phi_7426_;
let _e1958 = phi_7419_;
let _e1960 = phi_7418_;
let _e1962 = phi_7417_;
local_26 = _e1960;
local_27 = _e1958;
local_28 = _e1958;
local_29 = _e1956;
local_30 = _e1956;
local_31 = _e1956;
if (_e1962 < 9i) {
let _e1967 = ((_e1940 + (0.5f * f32(_e1962))) - 2f);
param_109 = _e1967;
let _e1968 = bnAxis_f((&param_109));
ax_2 = _e1968;
let _e1970 = ax_2[0u];
let _e1972 = ax_2[2u];
let _e1986 = bnRo;
let _e1987 = (vec3<f32>((_e1970 + ((1.15f * _e1972) * sin(((_e1967 * 1.4f) + 1f)))), (0.8f + (0.35f * sin(((_e1967 * 1.1f) + (_e754 * 0.23f))))), _e1967) - _e1986);
k_2 = _e1987;
let _e1990 = k_2[2u];
let _e1993 = (_e1987.xy / vec2(max(_e1990, 0.05f)));
let _e1994 = (_e1993 - _e1954);
let _e1995 = (((_e1941.xy * _e818) + (sin(((_e1944.yx * 24f) + vec2<f32>(0f, (_e754 * 0.9f)))) * 0.004f)) - _e1954);
let _e2000 = clamp((dot(_e1995, _e1994) / max(dot(_e1994, _e1994), 0.00001f)), 0f, 1f);
let _e2004 = k_2[2u];
let _e2005 = (length((_e1995 - (_e1994 * _e2000))) * _e2004);
local_87 = _e1993;
phi_7801_ = _e1956;
phi_7799_ = _e1958;
phi_7798_ = _e1960;
if ((_e1962 > 0i) && (_e2005 < _e1956)) {
let _e2012 = k_2[2u];
phi_7801_ = _e2005;
phi_7799_ = _e2012;
phi_7798_ = (_e1967 - (0.5f * (1f - _e2000)));
}
let _e2014 = phi_7801_;
let _e2016 = phi_7799_;
let _e2018 = phi_7798_;
local_88 = _e2014;
local_89 = _e2016;
local_90 = _e2018;
continue;
} else {
break;
}
continuing {
let _e3319 = local_87;
phi_7432_ = _e3319;
let _e3322 = local_88;
phi_7426_ = _e3322;
let _e3325 = local_89;
phi_7419_ = _e3325;
let _e3328 = local_90;
phi_7418_ = _e3328;
phi_7417_ = (_e1962 + 1i);
}
}
let _e2021 = local_26;
param_110 = ((_e2021 - _e1940) * 0.5f);
let _e2024 = bnSq_f((&param_110));
let _e2026 = max((1f - _e2024), 0f);
let _e2028 = (0.015f + (0.03f * _e2026));
let _e2029 = bnPhr;
let _e2030 = rd_2[2u];
let _e2033 = local_27;
let _e2044 = given.uKind[3i];
let _e2049 = local_28;
let _e2051 = bnFog;
let _e2057 = local_29;
let _e2060 = local_30;
let _e2067 = local_31;
local_85 = (_e1919 + ((((mix(_e2044, vec3<f32>(0.8f, 1f, 0.9f), vec3<f32>(0.35f, 0.35f, 0.35f)) * (1f - ((0.7f * _e779) * (1f - _e648)))) * (_e2026 * (_e2029 * select(0f, 1f, (_e2033 < (_e1936 * _e2030)))))) * exp(((-(_e2049) * _e2051) * 0.6f))) * ((0.8f * exp(((-(_e2057) * _e2060) / (_e2028 * _e2028)))) + (0.1f * exp((_e2067 * -5f))))));
continue;
} else {
break;
}
continuing {
let _e3310 = local_85;
phi_7429_ = _e3310;
let _e3313 = local_86;
phi_7422_ = _e3313;
phi_7416_ = (_e1923 + 1i);
}
}
param_111 = 0.6f;
let _e2079 = rot_f((&param_111));
param_112 = (((_e2079 * _e1821) * 4f) + vec2<f32>(3f, 3f));
let _e2083 = noise_f((&param_112));
param_113 = (_e1821 * 9f);
let _e2086 = noise_f((&param_113));
let _e2089 = (exp(((-(_e1827) * _e1827) * 1.6f)) * ((0.2f + _e2083) + (0.5f * _e2086)));
let _e2095 = bnMilk;
let _e2108 = o_2[1u];
let _e2113 = local_32;
local_79 = mix(_e2113, ((mix(vec3<f32>(0.8f, 0.8f, 0.8f), _e1781, vec3((0.35f + (0.5f * max(_e779, _e646))))) * mix(_e2095, vec3((1f - (0.75f * _e648))), _e1875)) * (0.7f + (0.5f * _e2089))), vec3((clamp(((_e2089 * _e1803) * 0.9f), 0f, 1f) * smoothstep(-0.4f, -0.1f, _e2108))));
continue;
} else {
break;
}
continuing {
let _e3258 = local_76;
phi_7374_ = _e3258;
let _e3263 = local_78;
phi_7154_ = _e3263;
let _e3266 = local_79;
phi_6845_ = _e3266;
phi_6842_ = (_e1519 + 1i);
}
}
let _e3342 = local_91;
phi_6844_ = _e3342;
phi_6843_ = 0i;
loop {
let _e2117 = phi_6844_;
let _e2119 = phi_6843_;
local_44 = _e2117;
local_45 = _e2117;
local_97 = _e2117;
local_98 = _e2117;
let _e2121 = bnH;
if ((_e2119 < 1i) && _e2121) {
let _e2124 = ((4f * _e641) * _e642);
let _e2126 = bnPad;
let _e2129 = clamp(((0.15f * _e802) + (0.3f * _e2126)), 0f, 1f);
let _e2141 = normalize(vec3<f32>(-0.85f, ((0.3f + (0.05f * _e2124)) - (0.08f * _e646)), ((-0.32f - (0.25f * _e2124)) + (0.06f * sin((_e754 * 0.02f))))));
sun = _e2141;
let _e2150 = (mix(mix(vec3<f32>(1f, 0.92f, 0.77f), vec3<f32>(1f, 0.55f, 0.24f), _e774), vec3<f32>(0.16f, 0.22f, 0.36f), _e771) * (((1.9f + (0.3f * _e789)) + (0.5f * _e641)) + (0.3f * _e783)));
let _e2152 = mix(mix(vec3<f32>(0.17f, 0.215f, 0.275f), vec3<f32>(0.2f, 0.18f, 0.26f), _e774), vec3<f32>(0.018f, 0.027f, 0.05f), _e771);
let _e2153 = rd_2[1u];
let _e2162 = mix(mix(mix(vec3<f32>(0.75f, 1.1f, 1.5f), vec3<f32>(1.6f, 1.7f, 1.75f), vec3(clamp((1.1f - (1.3f * _e2153)), 0f, 1f))), vec3<f32>(1.5f, 0.95f, 0.6f), vec3((0.75f * _e646))), vec3<f32>(0.03f, 0.05f, 0.1f), _e771);
let _e2164 = rd_2[0u];
if (_e2164 > 0f) {
let _e2167 = bnRo[0u];
let _e2169 = rd_2[0u];
phi_6863_ = ((5.2f - _e2167) / max(_e2169, 0.0001f));
} else {
let _e2173 = bnRo[0u];
let _e2175 = rd_2[0u];
phi_6863_ = ((-6.5f - _e2173) / min(_e2175, -0.0001f));
}
let _e2179 = phi_6863_;
let _e2180 = bnRo[2u];
let _e2182 = ((24f - _e2180) * _e818);
let _e2185 = given.uKind[1i];
let _e2188 = given.uKind[2i];
let _e2189 = rd_2[0u];
let _e2194 = (_e778 > 0f);
phi_6890_ = _e2162;
if _e2194 {
let _e2198 = given.uKind[0i];
let _e2200 = rd_2[1u];
phi_6890_ = mix(_e2162, ((mix(mix(vec3<f32>(0.92f, 0.8f, 0.64f), _e2185, vec3<f32>(0.5f, 0.5f, 0.5f)), mix(vec3<f32>(0.2f, 0.34f, 0.5f), _e2198, vec3<f32>(0.55f, 0.55f, 0.55f)), vec3(smoothstep(0f, 0.6f, _e2200))) * 1.15f) * (1f - (0.9f * _e648))), vec3(_e779));
}
let _e2211 = phi_6890_;
let _e2212 = rd_2[1u];
let _e2213 = rd_2[0u];
let _e2215 = (_e2212 + (0.45f * _e2213));
let _e2216 = rd_2[1u];
let _e2217 = rd_2[0u];
let _e2219 = (_e2216 - (0.45f * _e2217));
if (_e2215 > 0.001f) {
let _e2222 = bnRo[1u];
let _e2225 = bnRo[0u];
phi_6865_ = (((8.4f - _e2222) - (0.45f * _e2225)) / _e2215);
} else {
phi_6865_ = 1000f;
}
let _e2230 = phi_6865_;
if (_e2219 > 0.001f) {
let _e2233 = bnRo[1u];
let _e2236 = bnRo[0u];
phi_6866_ = (((8.4f - _e2233) + (0.45f * _e2236)) / _e2219);
} else {
phi_6866_ = 1000f;
}
let _e2241 = phi_6866_;
let _e2242 = min(_e2230, _e2241);
let _e2245 = min(min(_e2179, _e2182), min(_e1246, _e2242));
let _e2246 = bnPx;
let _e2247 = (_e2245 * _e2246);
let _e2248 = bnRo;
let _e2249 = rd_2;
let _e2251 = (_e2248 + (_e2249 * _e2245));
qw = _e2251;
let _e2252 = (_e2245 == _e2242);
let _e2253 = (_e2245 == _e1246);
let _e2254 = (_e2245 == _e2179);
phi_4712_ = _e2254;
if _e2254 {
let _e2255 = rd_2[0u];
phi_4712_ = (_e2255 > 0f);
}
let _e2258 = phi_4712_;
phi_4722_ = _e2254;
if _e2254 {
let _e2259 = rd_2[0u];
phi_4722_ = (_e2259 <= 0f);
}
let _e2262 = phi_4722_;
let _e2263 = !(_e1247);
if _e2263 {
q_6 = _e2251;
if _e2253 {
phi_6868_ = vec3<f32>(0f, 1f, 0f);
} else {
if (_e2245 == _e2182) {
phi_6867_ = vec3<f32>(0f, 0f, -1f);
} else {
let _e2265 = rd_2[0u];
phi_6867_ = vec3<f32>(-(sign(_e2265)), 0f, 0f);
}
let _e2270 = phi_6867_;
phi_6868_ = _e2270;
}
let _e2272 = phi_6868_;
N_1 = _e2272;
}
let _e2274 = given.uTone;
if _e1247 {
phi_6869_ = 0f;
} else {
let _e2279 = rd_2[0u];
phi_6869_ = ((0.07f * _e2247) / max(abs(_e2279), 0.2f));
}
let _e2284 = phi_6869_;
let _e2285 = ((mix(0.02f, 0.008f, _e2274) + (0.02f * _e2129)) + _e2284);
phi_6876_ = 1f;
phi_6870_ = 0i;
loop {
let _e2287 = phi_6876_;
let _e2289 = phi_6870_;
local_34 = _e2287;
local_38 = _e2287;
let _e2290 = (_e2289 < 1i);
phi_4796_ = _e2290;
if _e2290 {
let _e2292 = (_e1247 && !(_e1224));
phi_4795_ = _e2292;
if !(_e2292) {
phi_4795_ = ((_e2263 && !(_e2252)) && !(_e2262));
}
let _e2299 = phi_4795_;
phi_4796_ = _e2299;
}
let _e2301 = phi_4796_;
if _e2301 {
let _e2303 = q_6[0u];
let _e2306 = sun[0u];
let _e2308 = ((_e2303 - 0.1f) / -(_e2306));
let _e2309 = q_6;
z0_ = (_e2309 + (_e2141 * _e2308));
let _e2313 = z0_[2u];
let _e2314 = bnZ0_;
let _e2316 = bnStep;
let _e2319 = i32((((_e2313 - _e2314) / _e2316) + 0.5f));
if _e1247 {
let _e2321 = local_33;
phi_7292_ = (_e2321 - 2i);
} else {
phi_7292_ = (_e2319 - 3i);
}
let _e2325 = phi_7292_;
if _e1247 {
let _e3365 = local_94;
phi_7293_ = _e3365;
} else {
phi_7293_ = (_e2319 + 4i);
}
let _e2328 = phi_7293_;
let _e2329 = q_6;
param_114 = _e2329;
param_115 = _e2141;
param_116 = _e2285;
param_117 = _e2325;
param_118 = _e2328;
let _e2330 = bnShadow_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118));
phi_7601_ = _e2330;
if (_e2263 && (_e2308 > 0f)) {
let _e2333 = z0_[2u];
param_119 = _e2333;
let _e2334 = bnAxis_f((&param_119));
ax_3 = _e2334;
let _e2336 = z0_[1u];
let _e2338 = ax_3[1u];
let _e2339 = (_e2336 - _e2338);
let _e2341 = ax_3[2u];
let _e2343 = (0.3f + (0.35f * _e2341));
let _e2347 = z0_[2u];
let _e2348 = bnZ0_;
let _e2352 = bnStep;
let _e2357 = abs((fract(((((_e2347 - _e2348) - (0.35f * _e2339)) / _e2352) + 0.5f)) - 0.5f));
let _e2364 = bnStep;
param_120 = (abs(_e2339) - (_e2343 * (0.13f + ((0.5f * _e2357) * _e2357))));
param_121 = max((((_e2364 * _e2357) - 0.11f) + (0.06f * _e2339)), max(-(_e2339), (_e2339 - (0.6f * _e2343))));
param_122 = 0.06f;
let _e2374 = smin_f((&param_120), (&param_121), (&param_122));
param_123 = _e2374;
param_124 = (0.02f + ((_e2285 * _e2308) * 0.6f));
let _e2375 = bnIn_f((&param_123), (&param_124));
let _e2377 = z0_[2u];
let _e2384 = q_6[2u];
let _e2386 = sun[2u];
let _e2388 = q_6[1u];
param_125 = ((_e2384 + ((_e2386 * (10.7f - _e2388)) * 1.4705882f)) + 0.5f);
param_126 = 4.4f;
param_127 = 0.13f;
param_128 = 0.16f;
let _e2395 = bnBar_f((&param_125), (&param_126), (&param_127), (&param_128));
phi_7601_ = ((_e2330 * (1f - ((0.92f * _e2375) * (1f - smoothstep(12f, 12.3f, _e2377))))) * (1f - ((0.45f * _e780) * _e2395)));
}
let _e2400 = phi_7601_;
local_93 = _e2400;
continue;
} else {
break;
}
continuing {
let _e3357 = local_93;
phi_6876_ = _e3357;
phi_6870_ = (_e2289 + 1i);
}
}
let _e2403 = qw[2u];
let _e2406 = qw[1u];
param_129 = vec2<f32>((_e2403 * 0.5f), (_e2406 * 0.35f));
let _e2409 = noise_f((&param_129));
let _e2412 = qw[2u];
let _e2414 = qw[1u];
param_130 = vec2<f32>((_e2412 * 1.5f), _e2414);
let _e2416 = noise_f((&param_130));
let _e2423 = mix(mix(vec3<f32>(0.82f, 0.79f, 0.73f), vec3<f32>(0.68f, 0.67f, 0.64f), vec3(_e2409)), (mix(_e2185, _e2188, vec3((0.35f + (0.3f * _e2189)))) * (0.8f + (0.3f * _e2416))), vec3((0.75f * abs(_e778))));
if _e2253 {
let _e2427 = sun[1u];
phi_6873_ = _e2427;
} else {
if _e2258 {
let _e2429 = sun[0u];
phi_6872_ = -(_e2429);
} else {
if (_e2245 == _e2182) {
let _e2433 = sun[2u];
phi_6871_ = (-0.5f * _e2433);
} else {
phi_6871_ = 0f;
}
let _e2436 = phi_6871_;
phi_6872_ = _e2436;
}
let _e2438 = phi_6872_;
phi_6873_ = _e2438;
}
let _e2440 = phi_6873_;
let _e2443 = local_34;
phi_6899_ = (_e2423 * ((_e2152 * select(0.95f, 0.6f, _e2262)) + ((_e2150 * _e2440) * select(_e2443, 1f, _e1247))));
if _e2252 {
let _e2453 = ((_e2247 * 1.4f) / max(abs(select(_e2219, _e2215, (_e2230 < _e2241))), 0.1f));
let _e2454 = qw[2u];
param_131 = _e2454;
param_132 = 1.1f;
param_133 = 0.035f;
param_134 = _e2453;
let _e2455 = bnBar_f((&param_131), (&param_132), (&param_133), (&param_134));
let _e2457 = qw[0u];
param_135 = _e2457;
param_136 = 1.2f;
param_137 = 0.03f;
param_138 = _e2453;
let _e2458 = bnBar_f((&param_135), (&param_136), (&param_137), (&param_138));
let _e2460 = qw[2u];
param_139 = (_e2460 + 0.5f);
param_140 = 4.4f;
param_141 = 0.13f;
param_142 = _e2453;
let _e2462 = bnBar_f((&param_139), (&param_140), (&param_141), (&param_142));
param_143 = ((_e2251.xz * 0.35f) + vec2<f32>((_e754 * 0.01f), 3f));
let _e2469 = noise_f((&param_143));
phi_6899_ = mix((_e2211 * (0.62f + (0.5f * smoothstep(0.2f, 0.75f, _e2469)))), ((_e2152 * 0.6f) + (_e2211 * 0.08f)), vec3(((max(max(_e2455, _e2458), _e2462) * 0.95f) * _e780)));
}
let _e2482 = phi_6899_;
if _e2252 {
let _e2484 = qw[0u];
let _e2486 = qw[0u];
let _e2489 = qw[2u];
phi_6897_ = min(min((5.2f - _e2484), (_e2486 + 6.5f)), (24f - _e2489));
} else {
if _e2253 {
phi_6896_ = 1f;
} else {
let _e2493 = qw[0u];
let _e2497 = qw[1u];
phi_6896_ = ((8.4f - (0.45f * abs(_e2493))) - _e2497);
}
let _e2500 = phi_6896_;
phi_6897_ = _e2500;
}
let _e2502 = phi_6897_;
phi_6904_ = _e2482;
if _e2262 {
let _e2503 = qw[2u];
let _e2507 = abs((fract((_e2503 * 0.41666666f)) - 0.5f));
let _e2508 = (_e2507 * 2.4f);
param_144 = (_e2508 - 0.8f);
param_145 = (_e2247 * 2f);
let _e2511 = bnIn_f((&param_144), (&param_145));
let _e2512 = qw[1u];
param_146 = (0.8f - _e2512);
param_147 = _e2247;
let _e2514 = bnIn_f((&param_146), (&param_147));
let _e2516 = qw[1u];
param_148 = ((_e2516 + ((_e2507 * 1.9200001f) * _e2508)) - 4.7f);
param_149 = _e2247;
let _e2521 = bnIn_f((&param_148), (&param_149));
let _e2524 = qw[2u];
param_150 = _e2524;
param_151 = 0.6f;
param_152 = 0.03f;
param_153 = (_e2247 * 2.5f);
let _e2525 = bnBar_f((&param_150), (&param_151), (&param_152), (&param_153));
let _e2527 = qw[1u];
param_154 = _e2527;
param_155 = 0.95f;
param_156 = 0.03f;
param_157 = (_e2247 * 1.2f);
let _e2528 = bnBar_f((&param_154), (&param_155), (&param_156), (&param_157));
phi_6904_ = mix(_e2482, _e2211, vec3((((_e2511 * _e2514) * _e2521) * (1f - (0.8f * max(_e2525, _e2528))))));
}
let _e2536 = phi_6904_;
param_158 = (_e2502 - 0.1f);
param_159 = _e2247;
let _e2541 = bnIn_f((&param_158), (&param_159));
let _e2543 = mix(_e2536, ((_e2152 * 0.6f) + (_e2211 * 0.08f)), vec3(_e2541));
phi_6913_ = _e2543;
if (_e2194 && !(_e2253)) {
let _e2546 = (_e2245 == _e2182);
if _e2546 {
let _e2548 = qw[0u];
phi_6906_ = _e2548;
} else {
let _e2549 = qw[2u];
phi_6906_ = _e2549;
}
let _e2551 = phi_6906_;
if _e2258 {
phi_6907_ = 4.6f;
} else {
phi_6907_ = select(2.6f, 3f, _e2546);
}
let _e2554 = phi_6907_;
param_160 = vec2<f32>((_e2551 * 0.35f), 4f);
let _e2557 = noise_f((&param_160));
param_161 = vec2<f32>((_e2551 * 1.7f), 8f);
let _e2562 = noise_f((&param_161));
param_162 = vec2<f32>(floor((_e2551 * 2.2f)), 3f);
let _e2568 = noise_f((&param_162));
let _e2573 = rd_2;
let _e2575 = rd_2[1u];
param_163 = (((_e2573.xy / vec2((0.3f + abs(_e2575)))) * 1.1f) + vec2<f32>((_e754 * 0.006f), 0f));
let _e2584 = fbm_f((&param_163));
if _e2252 {
phi_6912_ = _e780;
} else {
let _e2590 = qw[1u];
param_164 = (_e2590 - ((((_e2554 + (1.6f * _e2557)) + (0.5f * _e2562)) + (0.25f * _e2568)) + (6f * _e780)));
param_165 = (_e2247 + 0.03f);
let _e2593 = bnIn_f((&param_164), (&param_165));
phi_6912_ = _e2593;
}
let _e2595 = phi_6912_;
phi_6913_ = mix((_e2211 * (0.8f + ((0.4f * smoothstep(0.3f, 0.8f, _e2584)) * _e779))), _e2543, vec3(_e2595));
}
let _e2599 = phi_6913_;
phi_6916_ = _e2599;
if _e2258 {
let _e2600 = qw[2u];
let _e2603 = qw[1u];
param_166 = vec2<f32>(((_e2600 - 4f) * 0.06666667f), (1f - ((_e2603 - 0.3f) * 0.20833333f)));
let _e2608 = bnPiece_f((&param_166));
m_1 = _e2608;
let _e2609 = _e2608.xyz;
let _e2611 = m_1[3u];
let _e2616 = m_1[3u];
let _e2617 = bnGain;
let _e2625 = bnGain;
let _e2629 = qw[1u];
let _e2635 = qw[2u];
let _e2639 = qw[1u];
let _e2640 = (_e2639 - 0.3f);
let _e2643 = given.uKind[4i];
let _e2646 = given.uKeys;
let _e2647 = bnGain;
let _e2658 = max(_e2640, 0f);
phi_6916_ = ((((_e2599 * mix(vec3<f32>(1f, 1f, 1f), ((_e2609 / vec3(max(_e2611, 0.02f))) * 1.2f), vec3((clamp((_e2616 * _e2617), 0f, 1f) * 0.6f)))) + ((_e2609 * 0.06f) * _e2625)) * (1f - (0.25f * (1f - smoothstep(0.28f, (0.28f + _e2247), _e2629))))) + ((((mix(vec3<f32>(1f, 0.75f, 0.4f), _e2643, vec3<f32>(0.25f, 0.25f, 0.25f)) * ((_e2646 * _e2647) + ((0.8f * _e648) * (1f + (2.5f * max(-(_e778), 0f)))))) * 0.8f) * exp(((_e2658 * -1.6f) - (abs((fract((_e2635 * 0.6666667f)) - 0.5f)) * (5f - (2f * clamp(_e2640, 0f, 1f))))))) * step(0f, _e2640)));
}
let _e2673 = phi_6916_;
phi_6917_ = _e2673;
if (_e2245 == _e2182) {
let _e2676 = qw[0u];
let _e2679 = qw[1u];
let _e2680 = vec2<f32>(abs((_e2676 + 0.2f)), _e2679);
d_4 = _e2680;
let _e2682 = d_4[1u];
if (_e2682 > 3f) {
phi_6914_ = length((_e2680 - vec2<f32>(0f, 3f)));
} else {
let _e2687 = d_4[0u];
phi_6914_ = _e2687;
}
let _e2689 = phi_6914_;
let _e2694 = given.uKind[0i];
let _e2696 = bnDrone;
param_167 = (_e2689 - 2f);
param_168 = _e2247;
let _e2705 = bnIn_f((&param_167), (&param_168));
phi_6917_ = mix(_e2673, ((_e2152 * 0.5f) + ((mix(vec3<f32>(1f, 0.8f, 0.5f), _e2694, vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.12f + (1.6f * _e2696))) * exp((-0.12f * dot(_e2680, _e2680))))), vec3(_e2705));
}
let _e2709 = phi_6917_;
phi_6935_ = _e2709;
if _e2253 {
param_169 = (_e2251.xz * 0.8f);
let _e2712 = noise_f((&param_169));
let _e2721 = qw[0u];
let _e2725 = rd_2[1u];
let _e2730 = bnGain;
phi_6935_ = ((_e2709 * (vec3<f32>(0.62f, 0.6f, 0.58f) * (0.9f + (0.2f * _e2712)))) + (((((_e2423 * _e2152) * 0.6f) + ((_e2150 * 0.2f) * smoothstep(-1f, 5f, _e2721))) * exp((_e2725 * 5f))) * (0.6f + ((0.8f * _e793) * _e2730))));
}
let _e2736 = phi_6935_;
let _e2737 = bnRo;
let _e2738 = rd_2;
let _e2739 = bnRo[2u];
let _e2743 = (_e2737 + (_e2738 * ((8.6f - _e2739) * _e818)));
v_3 = _e2743;
phi_6934_ = _e2736;
phi_6932_ = 0i;
loop {
let _e2745 = phi_6934_;
let _e2747 = phi_6932_;
local_36 = _e2745;
let _e2748 = (_e2747 < 1i);
phi_5570_ = _e2748;
if _e2748 {
let _e2751 = ((_e1231 < 1f) && !(_e2252));
phi_5569_ = _e2751;
if _e2751 {
let _e2753 = v_3[0u];
phi_5569_ = (abs((_e2753 - 3.4f)) < 1.2f);
}
let _e2758 = phi_5569_;
phi_5570_ = _e2758;
}
let _e2760 = phi_5570_;
if _e2760 {
param_170 = _e2743.xy;
let _e2764 = bnMan_f((&param_170));
let _e2765 = bnPx;
param_171 = _e2764;
param_172 = (8.6f * _e2765);
let _e2767 = bnIn_f((&param_171), (&param_172));
local_95 = mix(_e2745, (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e2152 * 0.12f)), vec3(_e2767));
continue;
} else {
break;
}
continuing {
let _e3385 = local_95;
phi_6934_ = _e3385;
phi_6932_ = (_e2747 + 1i);
}
}
let _e2772 = sk[1u];
let _e2778 = sk[1u];
let _e2785 = bnPx;
let _e2788 = local_35;
param_173 = _e2788;
param_174 = (3.7f * _e2785);
let _e2789 = bnIn_f((&param_173), (&param_174));
let _e2792 = local_36;
phi_6975_ = mix(_e2792, (_e2423 * ((_e2152 * (1.1f + (_e2772 * 2f))) + (((_e2150 * 0.3f) * _e1484) * clamp((0.5f + (3f * _e2778)), 0f, 1f)))), vec3(_e2789));
phi_6974_ = 0i;
loop {
let _e2795 = phi_6975_;
let _e2797 = phi_6974_;
local_37 = _e2795;
if (_e2797 < 4i) {
let _e2799 = f32(_e2797);
let _e2801 = (1.6f + (3.1f * _e2799));
let _e2802 = bnRo[2u];
let _e2804 = ((_e2801 - _e2802) * _e818);
let _e2805 = bnRo;
let _e2807 = rd_2;
w_3 = (_e2805.xy + (_e2807.xy * _e2804));
param_175 = _e2801;
let _e2811 = bnAxis_f((&param_175));
ax_4 = _e2811;
let _e2813 = bnPx;
let _e2816 = w_3[0u];
let _e2818 = ax_4[0u];
if (_e778 > 0.5f) {
let _e2827 = w_3[1u];
let _e2829 = ax_4[1u];
phi_7232_ = (step(_e2827, _e2829) * step(0.5f, _e2799));
} else {
let _e2834 = ax_4[1u];
let _e2836 = w_3[1u];
phi_7232_ = step(_e2834, _e2836);
}
let _e2839 = phi_7232_;
local_96 = (_e2795 * (1f - (((0.75f * (1f - smoothstep(0f, ((1.5f * _e2804) * _e2813), (abs((_e2816 - _e2818)) - 0.006f)))) * _e2839) * step(_e2804, _e2245))));
continue;
} else {
break;
}
continuing {
let _e3393 = local_96;
phi_6975_ = _e3393;
phi_6974_ = (_e2797 + 1i);
}
}
let _e2852 = local_37;
let _e2855 = N_1[1u];
let _e2861 = N_1[1u];
let _e2867 = N_1;
let _e2872 = local_38;
let _e2879 = given.uKind[4i];
let _e2882 = given.uHits;
let _e2887 = given.uOwn[4i];
let _e2894 = local_39;
param_176 = (_e2894 - 3f);
let _e2896 = bnSq_f((&param_176));
let _e2903 = local_40;
param_177 = (_e2903 - ((1f - _e2882) * 1.1f));
let _e2905 = bnSq_f((&param_177));
let _e2913 = local_41;
let _e2916 = mix(mix(_e2852, (vec3<f32>(0.7f, 0.67f, 0.61f) * ((_e2152 * 1.1f) + (_e2150 * 0.15f))), vec3(_e1226)), (_e2913 * (((((_e2152 * (1f + (0.5f * _e2855))) + (((_e2423 * _e2150) * 0.1f) * (1f - (0.6f * _e2861)))) + (((_e2150 * 0.8f) * clamp(dot(_e2867, _e2141), 0f, 1f)) * _e2872)) + (_e1511 * 0.5f)) + (((((mix(vec3<f32>(1f, 0.9f, 0.7f), _e2879, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e2882) * 2.2f) * (1f + (3f * max(-(_e2887), 0f)))) * exp(-(_e2896))) * (0.4f + (0.6f * exp((-9f * _e2905))))))), vec3(_e1231));
let _e2918 = local_42;
phi_7178_ = _e2916;
if _e2918 {
let _e2919 = ro0_;
let _e2920 = rd0_;
let _e2922 = ro0_[2u];
let _e2925 = rd0_[2u];
let _e2930 = (_e2919 + (_e2920 * ((8.6f - _e2922) / max(_e2925, 0.001f)))).xy;
m_2 = _e2930;
let _e2931 = bnWet;
phi_5807_ = _e2931;
if _e2931 {
let _e2933 = m_2[1u];
phi_5807_ = (_e2933 > 0f);
}
let _e2936 = phi_5807_;
phi_5813_ = _e2936;
if _e2936 {
let _e2938 = m_2[1u];
phi_5813_ = (_e2938 < 1.2f);
}
let _e2941 = phi_5813_;
phi_5821_ = _e2941;
if _e2941 {
let _e2943 = m_2[0u];
phi_5821_ = (abs((_e2943 - 3.4f)) < 1.2f);
}
let _e2948 = phi_5821_;
phi_7179_ = _e2916;
if _e2948 {
param_178 = _e2930;
let _e2951 = bnMan_f((&param_178));
let _e2952 = bnPx;
param_179 = _e2951;
param_180 = (8.6f * _e2952);
let _e2954 = bnIn_f((&param_179), (&param_180));
phi_7179_ = mix(_e2916, (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e2152 * 0.12f)), vec3(_e2954));
}
let _e2958 = phi_7179_;
phi_7178_ = _e2958;
}
let _e2960 = phi_7178_;
let _e2962 = (*p_5)[0u];
let _e2965 = (*p_5)[1u];
param_181 = vec2<f32>(((_e2962 * 2.5f) + (_e2965 * 5f)), (_e754 * 0.03f));
let _e2970 = noise_f((&param_181));
let _e2979 = (*p_5)[0u];
let _e2981 = (*p_5)[1u];
local_92 = mix(_e2960, ((_e2211 * 0.45f) + (_e2150 * 0.2f)), vec3((((0.05f + (_e2129 * 0.32f)) * (0.4f + (0.6f * _e2970))) * (1f - smoothstep(-0.5f, 0.6f, ((_e2979 * 0.5f) - _e2981))))));
continue;
} else {
break;
}
continuing {
let _e3344 = local_92;
phi_6844_ = _e3344;
phi_6843_ = (_e2119 + 1i);
}
}
let _e2990 = local_43;
let _e3415 = local_98;
phi_6860_ = _e3415;
if _e2990 {
let _e2991 = bnWet;
let _e3412 = local_97;
phi_6861_ = _e3412;
if _e2991 {
let _e2994 = given.uKind[0i];
let _e2998 = local_44;
let _e3000 = bnDeep;
let _e3009 = local_45;
phi_6861_ = mix(_e3009, ((_e2998 * mix(vec3<f32>(0.62f, 0.74f, 0.72f), (_e2994 * 1.3f), vec3<f32>(0.3f, 0.3f, 0.3f))) + (_e3000 * 0.3f)), vec3((0.5f + (0.5f * max(-(_e778), 0f)))));
}
let _e3012 = phi_6861_;
phi_6860_ = _e3012;
}
let _e3014 = phi_6860_;
let _e3015 = bnH;
if _e3015 {
phi_6856_ = (vec3<f32>(0.22f, 0.2f, 0.16f) * (1f - (0.8f * _e648)));
} else {
if (_e778 > 0f) {
let _e3020 = bnMilk;
let _e3022 = bnBeam;
phi_6855_ = mix(((_e3020 * 0.03f) * (1f + _e3022)), vec3((0.16f - (0.1f * _e648))), vec3(_e779));
} else {
let _e3030 = bnMilk;
let _e3032 = bnBeam;
phi_6855_ = ((_e3030 * 0.03f) * (1f + _e3032));
}
let _e3036 = phi_6855_;
phi_6856_ = _e3036;
}
let _e3038 = phi_6856_;
phi_6858_ = _e3014;
phi_6857_ = 0i;
loop {
let _e3040 = phi_6858_;
let _e3042 = phi_6857_;
local_46 = _e3040;
if (_e3042 < 2i) {
let _e3044 = f32(_e3042);
let _e3047 = (*p_5);
let _e3054 = bnH;
let _e3060 = ((_e3047 * (9f + (13f * _e3044))) + vec2<f32>((0.5f * sin(((_e754 * 0.07f) + (_e3044 * 2f)))), ((_e754 * select(0.24f, 0.06f, _e3054)) + (_e3044 * 13f))));
let _e3061 = floor(_e3060);
param_182 = ((_e3061 - (floor((_e3061 / vec2<f32>(97f, 97f))) * vec2<f32>(97f, 97f))) + vec2((_e3044 * 31f)));
let _e3069 = hash22_f((&param_182));
h_3 = _e3069;
let _e3073 = (_e3060 - ((_e3061 + vec2<f32>(0.2f, 0.2f)) + (_e3069 * 0.6f)));
let _e3075 = h_3[0u];
let _e3078 = h_3[1u];
let _e3080 = (0.03f + ((0.05f * _e3075) * _e3078));
let _e3081 = bnTex;
let _e3084 = h_3[0u];
let _e3086 = h_3[1u];
let _e3099 = h_3[1u];
let _e3100 = h_3[1u];
local_99 = (_e3040 + (((_e3038 * exp((-(dot(_e3073, _e3073)) / (_e3080 * _e3080)))) * smoothstep(0f, 0.25f, ((0.16f + (0.75f * _e3081)) - fract(((_e3084 * 7.7f) + (_e3086 * 3.1f)))))) * (0.3f + (_e3099 * _e3100))));
continue;
} else {
break;
}
continuing {
let _e3420 = local_99;
phi_6858_ = _e3420;
phi_6857_ = (_e3042 + 1i);
}
}
let _e3107 = local_46;
param_183 = _e3107;
let _e3108 = screenOf_f((&param_183));
return _e3108;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_184: f32;
var phi_7815_: f32;
let _e448 = given.uStand[0u];
param_184 = _e448;
let _e449 = rot_f((&param_184));
let _e450 = (*p_6);
(*p_6) = (_e449 * _e450);
let _e454 = given.uBend[0u];
if (_e454 > 1.5f) {
let _e456 = (6.2831855f / _e454);
let _e457 = (*p_6);
let _e458 = length(_e457);
if (_e458 > 0.00001f) {
let _e461 = (*p_6)[1u];
let _e463 = (*p_6)[0u];
phi_7815_ = atan2(_e461, _e463);
} else {
phi_7815_ = 0f;
}
let _e466 = phi_7815_;
let _e473 = abs(((_e466 - (floor((_e466 / _e456)) * _e456)) - (3.1415927f / _e454)));
(*p_6) = (vec2<f32>(cos(_e473), sin(_e473)) * _e458);
}
let _e480 = given.uBend[1u];
let _e482 = (*p_6);
let _e483 = (*p_6);
let _e488 = (*p_6);
(*p_6) = (_e488 * max(0.2f, (1f + ((0.55f * _e480) * dot(_e482, _e483)))));
let _e492 = given.uBend[2u];
let _e495 = (*p_6)[1u];
let _e498 = given.uTime;
let _e502 = (*p_6)[1u];
let _e510 = (*p_6)[0u];
let _e515 = (*p_6)[0u];
let _e524 = (*p_6);
(*p_6) = (_e524 + (vec2<f32>((sin(((_e495 * 9f) + (_e498 * 0.53f))) + (0.6f * sin(((_e502 * 21f) - (_e498 * 0.71f))))), (sin(((_e510 * 8f) - (_e498 * 0.47f))) + (0.6f * sin(((_e515 * 19f) + (_e498 * 0.67f)))))) * (0.02f * _e492)));
let _e526 = (*p_6);
let _e529 = given.uStand[3u];
let _e533 = given.uStand;
return ((_e526 / vec2(_e529)) + _e533.yz);
}
fn main_1() {
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: vec3<f32>;
var param_188: vec2<f32>;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: vec2<f32>;
var phi_6640_: vec2<f32>;
var phi_6641_: vec3<f32>;
let _e453 = gl_FragCoord_1[0u];
let _e456 = given.uRes[1u];
let _e458 = gl_FragCoord_1[1u];
let _e460 = gl_FragCoord_1;
let _e465 = vec4<f32>(_e453, (_e456 - _e458), _e460.z, _e460.w).xy;
let _e467 = given.uRes;
let _e471 = ((_e465 - (_e467 * 0.5f)) / vec2(_e456));
let _e473 = given.uSize;
let _e476 = (_e471 / vec2((0.5f + _e473)));
let _e478 = given.uWorld;
let _e479 = (_e478 > 0.5f);
phi_6640_ = _e476;
if _e479 {
param_185 = _e476;
let _e480 = worldStand_f((&param_185));
phi_6640_ = _e480;
}
let _e482 = phi_6640_;
param_186 = _e482;
let _e483 = render_f((&param_186));
let _e484 = max(_e483, vec3<f32>(0f, 0f, 0f));
phi_6641_ = _e484;
if _e479 {
param_187 = _e484;
param_188 = _e471;
let _e485 = worldColour_f((&param_187), (&param_188));
phi_6641_ = _e485;
}
let _e487 = phi_6641_;
param_189 = _e487;
let _e489 = given.uHue;
param_190 = _e489;
let _e490 = hueShift_f((&param_189), (&param_190));
param_191 = _e490;
let _e491 = grade_f((&param_191));
let _e493 = given.uTime;
param_192 = (_e465 + vec2((fract(_e493) * 91.7f)));
let _e498 = hash21_f((&param_192));
let _e503 = clamp((_e491 + vec3(((_e498 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e503.x, _e503.y, _e503.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
