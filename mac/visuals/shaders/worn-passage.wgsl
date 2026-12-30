const table_0: array<vec3<f32>, 4> = array<vec3<f32>, 4>(vec3<f32>(1f, -1f, -1f), vec3<f32>(-1f, -1f, 1f), vec3<f32>(-1f, 1f, -1f), vec3<f32>(1f, 1f, 1f));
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
var<private> wpIce: bool;
var<private> wpBends: f32;
var<private> wpDx: f32;
var<private> wpGap: f32;
var<private> wpSlow: f32;
var<private> wpZ: f32;
var<private> wpRock: vec3<f32>;
var<private> wpRock2_: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e420 = (*p);
(*p) = fract((_e420 * vec2<f32>(105.354f, 406.228f)));
let _e423 = (*p);
let _e424 = (*p);
let _e427 = (*p);
(*p) = (_e427 + vec2(dot(_e423, (_e424 + vec2<f32>(47.04f, 47.04f)))));
let _e431 = (*p)[0u];
let _e433 = (*p)[1u];
return fract((_e431 * _e433));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e420 = (*c);
let _e428 = (*c)[2u];
let _e432 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e420.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e432)) * _e428);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e422 = (*c_1);
let _e427 = (*c_1);
let _e433 = (*c_1)[2u];
let _e435 = (*c_1)[1u];
let _e438 = mix(vec4<f32>(_e422.z, _e422.y, -1f, 0.6666667f), vec4<f32>(_e427.y, _e427.z, 0f, -0.33333334f), vec4(step(_e433, _e435)));
q = _e438;
let _e441 = (*c_1)[0u];
let _e446 = (*c_1)[0u];
let _e451 = q[0u];
let _e452 = (*c_1)[0u];
r = mix(vec4<f32>(_e438.x, _e438.y, _e438.w, _e441), vec4<f32>(_e446, _e438.y, _e438.z, _e438.x), vec4(step(_e451, _e452)));
let _e457 = r[0u];
let _e459 = r[3u];
let _e461 = r[1u];
let _e463 = (_e457 - min(_e459, _e461));
let _e465 = r[2u];
let _e466 = r[3u];
let _e467 = r[1u];
let _e474 = r[0u];
let _e477 = r[0u];
return vec3<f32>(abs((_e465 + ((_e466 - _e467) / ((6f * _e463) + 0.000001f)))), (_e463 / (_e474 + 0.000001f)), _e477);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5599_: bool;
let _e424 = given.uCalm;
let _e425 = (_e424 <= 0f);
phi_5599_ = _e425;
if _e425 {
let _e427 = given.uPull;
phi_5599_ = (_e427 <= 0f);
}
let _e430 = phi_5599_;
if _e430 {
let _e431 = (*c_2);
return _e431;
}
let _e432 = (*c_2);
param = _e432;
let _e433 = gradeToHsv_f((&param));
h = _e433;
let _e435 = given.uArcMid;
let _e437 = given.uArcWide;
let _e439 = h[0u];
let _e447 = h[1u];
let _e450 = h[2u];
param_1 = vec3<f32>(fract((_e435 + (_e437 * sin((6.2831855f * (_e439 - 0.32f)))))), (_e447 * 0.9f), _e450);
let _e452 = gradeToRgb_f((&param_1));
let _e453 = (*c_2);
let _e455 = given.uPull;
(*c_2) = mix(_e453, _e452, vec3(_e455));
let _e458 = (*c_2);
let _e460 = (*c_2);
(*c_2) = mix(_e460, vec3(dot(_e458, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e424));
let _e464 = min(_e424, 0.5f);
let _e465 = (*c_2);
return ((_e465 * (1f - (0.2f * _e464))) + vec3((0.024f * _e464)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e421 = (*turn);
let _e422 = (_e421 * 6.2831855f);
let _e423 = cos(_e422);
let _e424 = (*c_3);
let _e426 = (*c_3);
let _e431 = (*c_3);
return (((_e424 * _e423) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e426) * sin(_e422))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e431)) * (1f - _e423)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e420 = (*c_4);
return dot(_e420, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5944_: f32;
var phi_5945_: vec3<f32>;
var phi_5946_: f32;
let _e424 = (*c_5);
let _e428 = given.uTouch[0u];
(*c_5) = (min(_e424, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e428)));
let _e432 = (*c_5);
let _e435 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e432, vec3((1f + (select(1.1f, 0.7f, (_e435 < 0f)) * _e435)))), vec3<f32>(0f, 0f, 0f));
let _e443 = (*c_5);
param_2 = _e443;
let _e444 = worldLight_f((&param_2));
let _e447 = given.uTouch[3u];
phi_5944_ = _e444;
if (_e447 > 0f) {
let _e449 = (*c_5);
(*c_5) = max((_e449 + vec3((_e447 * (1f - (2f * min(_e444, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e457 = (*c_5);
param_3 = _e457;
let _e458 = worldLight_f((&param_3));
phi_5944_ = _e458;
}
let _e460 = phi_5944_;
let _e462 = given.uToned;
if (_e462 > 0f) {
let _e464 = clamp(_e460, 0f, 1f);
if (_e464 < 0.5f) {
let _e468 = given.uTones[0i];
let _e471 = given.uTones[1i];
phi_5945_ = mix(_e468, _e471, vec3(smoothstep(0f, 0.5f, _e464)));
} else {
let _e477 = given.uTones[1i];
let _e480 = given.uTones[2i];
phi_5945_ = mix(_e477, _e480, vec3(smoothstep(0.5f, 1f, _e464)));
}
let _e485 = phi_5945_;
let _e486 = (*c_5);
(*c_5) = mix(_e486, _e485, vec3(_e462));
}
let _e489 = (*c_5);
param_4 = _e489;
let _e490 = worldLight_f((&param_4));
let _e492 = (*c_5);
let _e495 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e490), _e492, vec3((1f + (select(1.2f, 1f, (_e495 < 0f)) * _e495)))), vec3<f32>(0f, 0f, 0f));
let _e505 = given.uMist[3u];
if (_e505 > 0f) {
let _e508 = (*p_1)[1u];
let _e510 = clamp((0.5f + _e508), 0f, 1f);
let _e512 = given.uMistFrom;
if (_e512 < 0f) {
phi_5946_ = mix(1f, (1f - _e510), -(_e512));
} else {
phi_5946_ = mix(1f, _e510, _e512);
}
let _e519 = phi_5946_;
let _e520 = (*c_5);
let _e522 = given.uMist;
(*c_5) = mix(_e520, _e522.xyz, vec3(clamp((_e505 * mix(1f, (1.4f * _e519), abs(_e512))), 0f, 1f)));
}
let _e531 = (*c_5);
let _e533 = given.uEdge;
let _e534 = (*p_1);
return (_e531 * (1f - (_e533 * smoothstep(0.3f, 1.05f, length((_e534 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e420 = (*light);
(*light) = max(_e420, vec3<f32>(0f, 0f, 0f));
let _e422 = (*light);
let _e423 = (*light);
let _e427 = (*light);
(*light) = ((_e422 * (vec3<f32>(1f, 1f, 1f) + (_e423 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e427));
let _e430 = (*light);
return pow(_e430, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn wpS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e422 = (*x);
let _e423 = (*a);
let _e425 = (*b);
let _e426 = (*a);
(*x) = clamp(((_e422 - _e423) / (_e425 - _e426)), 0f, 1f);
let _e430 = (*x);
let _e431 = (*x);
let _e433 = (*x);
return ((_e430 * _e431) * (3f - (2f * _e433)));
}
fn wpMid_f(y: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
var s: vec3<f32>;
var phi_5772_: vec3<f32>;
var phi_5773_: f32;
var phi_5774_: f32;
let _e422 = wpIce;
if _e422 {
let _e423 = (*z);
let _e426 = (*z);
let _e428 = (*y);
phi_5772_ = vec3<f32>(((0.58905f * _e423) + 0.5f), ((0.98175f * _e426) + (0.7f * _e428)), 0f);
} else {
let _e432 = (*z);
let _e434 = (*y);
let _e437 = (*z);
let _e439 = (*y);
let _e443 = (*z);
phi_5772_ = vec3<f32>(((0.98175f * _e432) + (0.4f * _e434)), (((1.9635f * _e437) - (0.9f * _e439)) + 1f), ((0.58905f * _e443) + 2f));
}
let _e448 = phi_5772_;
s = sin(_e448);
let _e450 = wpIce;
if _e450 {
let _e452 = s[0u];
let _e455 = s[1u];
phi_5773_ = ((1.15f * _e452) + (0.1f * _e455));
} else {
let _e459 = s[0u];
let _e462 = s[1u];
let _e465 = (*y);
let _e468 = s[2u];
phi_5773_ = (((0.62f * _e459) + (0.17f * _e462)) + ((0.12f * _e465) * _e468));
}
let _e472 = phi_5773_;
let _e473 = wpBends;
let _e477 = given.uOwn[6i];
if (_e477 > 0f) {
let _e479 = (*y);
let _e481 = wpIce;
let _e483 = (*z);
phi_5774_ = ((_e477 * _e479) * (select(0.6f, 0.8f, _e481) + (0.35f * sin(((0.7854f * _e483) + 1f)))));
} else {
phi_5774_ = 0f;
}
let _e491 = phi_5774_;
return ((_e472 * _e473) + _e491);
}
fn wpEdge_f(p_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
let _e426 = (*p_2)[2u];
let _e427 = wpZ;
let _e430 = (*p_2)[0u];
let _e432 = (*p_2)[1u];
param_5 = _e432;
let _e433 = (*p_2)[2u];
param_6 = _e433;
let _e434 = wpMid_f((&param_5), (&param_6));
let _e437 = (*p_2)[1u];
let _e441 = (*p_2)[2u];
let _e443 = (*p_2)[1u];
let _e448 = given.uLoop;
let _e455 = (0.5f + (0.5f * sin(((((0.98175f * _e441) + (0.5f * _e443)) + 1.4f) + (0.5f * sin((6.2831855f * _e448)))))));
param_7 = 1.7f;
param_8 = 0f;
param_9 = (_e426 - _e427);
let _e466 = wpS_f((&param_7), (&param_8), (&param_9));
let _e469 = max(((((-0.1f + ((3.2f * clamp(((2.9f - _e437) * 0.27027026f), 0f, 1f)) * (1f - (0.4f * _e455)))) + (2.6f * (1f - select(0.7f, 0.3f, (_e430 > _e434))))) - (1.2f * _e455)) + (0.9f * _e466)), 0f);
let _e470 = wpRock;
let _e479 = given.uOwn[4i];
let _e485 = given.uTone;
let _e489 = given.uLevel;
return ((((pow(_e470, vec3(_e469)) * exp((-0.22f * _e469))) * 1.8f) + select(vec3<f32>(0.06f, 0.06f, 0.06f), vec3<f32>(0.07f, 0.04f, 0.1f), vec3((_e479 == 0f)))) * ((0.8f + (0.3f * _e485)) + (0.2f * _e489)));
}
fn wpShaft_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, foot: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, w: ptr<function, f32>, tc: ptr<function, f32>, up: ptr<function, f32>) -> f32 {
let _e426 = (*ro);
let _e427 = (*foot);
let _e428 = (_e426 - _e427);
let _e429 = (*rd);
let _e430 = (*d);
let _e431 = dot(_e429, _e430);
let _e434 = max((1f - (_e431 * _e431)), 0.001f);
let _e435 = (*rd);
let _e436 = dot(_e435, _e428);
let _e437 = (*d);
let _e438 = dot(_e437, _e428);
(*tc) = (((_e431 * _e438) - _e436) / _e434);
(*up) = ((_e438 - (_e431 * _e436)) / _e434);
let _e445 = (*rd);
let _e446 = (*tc);
let _e449 = (*d);
let _e450 = (*up);
let _e452 = ((_e428 + (_e445 * _e446)) - (_e449 * _e450));
let _e455 = (*w);
let _e456 = (*w);
return exp((-(dot(_e452, _e452)) / (_e455 * _e456)));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e420 = (*x_1);
let _e422 = (clamp(_e420, 0f, 1f) * 15f);
let _e424 = i32(floor(_e422));
let _e427 = given.uBands[_e424];
let _e432 = given.uBands[min((_e424 + 1i), 15i)];
return mix(_e427, _e432, fract(_e422));
}
fn wpInk_f(k: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e420 = (*k);
let _e421 = (*k);
let _e424 = (*k)[0u];
let _e426 = (*k)[1u];
let _e428 = (*k)[2u];
return ((_e420 * _e421) / vec3(max(max(_e424, max(_e426, _e428)), 0.05f)));
}
fn wpNoise_f(q_1: ptr<function, vec2<f32>>, n: ptr<function, f32>) -> f32 {
var f: vec2<f32>;
var c_6: vec4<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e427 = (*q_1);
let _e428 = floor(_e427);
let _e429 = (*q_1);
let _e430 = (_e429 - _e428);
f = ((_e430 * _e430) * (vec2<f32>(3f, 3f) - (_e430 * 2f)));
let _e435 = (_e428 + vec2<f32>(1f, 1f));
let _e440 = vec4<f32>(_e428.x, _e428.y, _e435.x, _e435.y);
c_6 = _e440;
let _e441 = _e440.yw;
let _e442 = (*n);
let _e443 = vec2(_e442);
let _e447 = (_e441 - (floor((_e441 / _e443)) * _e443));
c_6[1u] = _e447.x;
c_6[3u] = _e447.y;
let _e452 = c_6;
param_10 = _e452.xy;
let _e454 = hash21_f((&param_10));
let _e455 = c_6;
param_11 = _e455.zy;
let _e457 = hash21_f((&param_11));
let _e459 = f[0u];
let _e461 = c_6;
param_12 = _e461.xw;
let _e463 = hash21_f((&param_12));
let _e464 = c_6;
param_13 = _e464.zw;
let _e466 = hash21_f((&param_13));
let _e467 = f[0u];
let _e470 = f[1u];
return mix(mix(_e454, _e457, _e459), mix(_e463, _e466, _e467), _e470);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e420 = (*n_1);
return fract((sin((_e420 * 127.1f)) * 43758.547f));
}
fn wpGlow_f(h_1: ptr<function, f32>, z_1: ptr<function, f32>, w_1: ptr<function, f32>, a_1: ptr<function, f32>) -> vec3<f32> {
var param_14: f32;
var param_15: vec2<f32>;
var param_16: f32;
var phi_5802_: vec3<f32>;
var phi_5803_: vec3<f32>;
var phi_5804_: vec3<f32>;
let _e426 = (*h_1);
let _e428 = (*z_1);
let _e433 = (*z_1);
let _e435 = (*h_1);
let _e439 = (((_e426 * 3.6f) + (0.12f * sin((1.27627f * _e428)))) + (0.1f * sin(((2.94524f * _e433) + _e435))));
let _e440 = floor(_e439);
let _e442 = ((_e439 - _e440) - 0.5f);
param_14 = (_e440 + 40f);
let _e445 = hash11_f((&param_14));
if (_e445 < 0.35f) {
let _e449 = given.uKind[0i];
phi_5804_ = _e449;
} else {
if (_e445 < 0.6f) {
let _e453 = given.uKind[1i];
phi_5803_ = _e453;
} else {
if (_e445 < 0.8f) {
let _e457 = given.uKind[2i];
phi_5802_ = _e457;
} else {
let _e460 = given.uKind[3i];
phi_5802_ = _e460;
}
let _e462 = phi_5802_;
phi_5803_ = _e462;
}
let _e464 = phi_5803_;
phi_5804_ = _e464;
}
let _e466 = phi_5804_;
let _e469 = (*w_1);
let _e471 = ((0.004f + (0.008f * _e445)) + (1.2f * _e469));
let _e473 = (*z_1);
param_15 = vec2<f32>((_e440 * 3.3f), _e473);
param_16 = 64f;
let _e475 = wpNoise_f((&param_15), (&param_16));
let _e478 = (*w_1);
let _e482 = (*a_1);
let _e486 = given.uLevel;
let _e490 = given.uHits;
let _e503 = ((_e442 * -0.2777778f) * (_e442 * 0.2777778f));
return (((((_e466 * _e466) * (((0.25f + (0.75f * _e475)) / (1f + (90f * _e478))) * (((0.3f + (1.5f * _e482)) + (0.5f * _e486)) + ((2f * _e490) * step(0.55f, _e445))))) * step(0.2f, fract((_e445 * 7.7f)))) * (((1.4f * exp((_e503 / (_e471 * _e471)))) + (0.1f * exp((_e503 * 300f)))) + (0.03f * exp((_e503 * 40f))))) + (_e466 * 0.004f));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e422 = (*p_3);
param_17 = _e422;
let _e423 = hash21_f((&param_17));
let _e424 = (*p_3);
param_18 = ((_e424 + vec2(_e423)) + vec2<f32>(17.3f, 17.3f));
let _e428 = hash21_f((&param_18));
return vec2<f32>(_e423, _e428);
}
fn wpCups_f(x_2: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, k_1: ptr<function, f32>) -> vec3<f32> {
var c_7: vec2<f32>;
var param_19: vec2<f32>;
var phi_5801_: vec2<f32>;
var phi_5800_: f32;
var phi_5799_: i32;
var local: f32;
var local_1: f32;
var local_2: vec2<f32>;
var local_3: f32;
let _e424 = (*x_2);
let _e425 = floor(_e424);
let _e426 = (*x_2);
phi_5801_ = vec2<f32>(0f, 0f);
phi_5800_ = 0f;
phi_5799_ = 0i;
loop {
let _e429 = phi_5801_;
let _e431 = phi_5800_;
let _e433 = phi_5799_;
let _e446 = vec2<f32>(f32(((_e433 - (i32(floor((f32(_e433) / f32(3i)))) * 3i)) - 1i)), f32(((_e433 / 3i) - 1i)));
c_7 = (_e425 + _e446);
let _e449 = c_7[1u];
let _e450 = (*n_2);
c_7[1u] = (_e449 - (floor((_e449 / _e450)) * _e450));
let _e456 = c_7;
param_19 = _e456;
let _e457 = hash22_f((&param_19));
let _e461 = (((_e446 + vec2<f32>(0.5f, 0.5f)) + ((_e457 - vec2<f32>(0.5f, 0.5f)) * 0.8f)) - (_e426 - _e425));
let _e462 = (*k_1);
let _e467 = (exp((-(_e462) * dot(_e461, _e461))) + 0.000001f);
let _e468 = (_e431 + _e467);
let _e470 = (_e429 + (_e461 * _e467));
local = _e468;
local_1 = _e468;
local_2 = _e470;
local_3 = _e468;
continue;
continuing {
let _e471 = (_e433 + 1i);
phi_5801_ = _e470;
phi_5800_ = _e468;
phi_5799_ = _e471;
break if !((_e471 < 9i));
}
}
let _e475 = local;
let _e477 = local_1;
let _e480 = local_2;
let _e481 = (_e480 / vec2<f32>(_e475, _e477));
let _e483 = local_3;
let _e486 = (*k_1);
return vec3<f32>(_e481.x, _e481.y, (-(log(_e483)) / _e486));
}
fn wpWrap_f(n_3: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>) -> f32 {
let _e421 = (*n_3);
let _e422 = (*l);
let _e425 = (0.5f + (0.5f * dot(_e421, _e422)));
return (_e425 * _e425);
}
fn smin_f(a_2: ptr<function, f32>, b_1: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e422 = (*b_1);
let _e423 = (*a_2);
let _e426 = (*k_2);
let _e429 = clamp((0.5f + ((0.5f * (_e422 - _e423)) / _e426)), 0f, 1f);
let _e430 = (*b_1);
let _e431 = (*a_2);
let _e433 = (*k_2);
return (mix(_e430, _e431, _e429) - ((_e433 * _e429) * (1f - _e429)));
}
fn wpHold_f(p_4: ptr<function, vec3<f32>>, d_1: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var phi_5795_: f32;
let _e429 = wpIce;
let _e430 = select(4f, 2f, _e429);
let _e432 = (*p_4)[2u];
let _e434 = floor((_e432 / _e430));
let _e435 = (*p_4)[2u];
let _e437 = (_e430 * (_e434 + 0.5f));
let _e438 = (_e435 - _e437);
let _e439 = (64f / _e430);
let _e447 = fract((sin(((_e434 - (floor((_e434 / _e439)) * _e439)) * 12.9f)) * 43.7f));
let _e448 = wpDx;
let _e451 = given.uOwn[2i];
let _e452 = wpIce;
if _e452 {
let _e454 = (*p_4)[1u];
let _e455 = (_e454 - 0.15f);
let _e457 = (*p_4)[0u];
param_20 = 0f;
param_21 = _e437;
let _e458 = wpMid_f((&param_20), (&param_21));
if ((_e434 - (floor((_e434 / 2f)) * 2f)) < 0.5f) {
phi_5795_ = (0.75f + (0.3f * _e447));
} else {
phi_5795_ = (-0.75f - (0.3f * _e447));
}
let _e470 = phi_5795_;
let _e479 = (*p_4)[1u];
let _e490 = (*d_1);
param_22 = _e490;
param_23 = ((length(vec2<f32>(((_e457 - _e458) - _e470), _e438)) - (_e451 * (((0.1f + (0.08f * _e447)) + ((0.2f * _e455) * _e455)) + (0.02f * sin(((_e479 * 13f) + (_e447 * 9f))))))) * 0.6f);
param_24 = (0.28f * _e451);
let _e491 = smin_f((&param_22), (&param_23), (&param_24));
return _e491;
}
let _e493 = (*p_4)[1u];
let _e497 = (0.3f * _e448);
let _e518 = (*d_1);
param_25 = _e518;
param_26 = ((length(vec2<f32>((_e438 * 0.8f), ((((_e493 - 1.15f) - (0.6f * _e447)) + (_e497 * _e448)) + (_e497 * (_e447 - 0.5f))))) - (_e451 * ((0.2f + (0.2f * _e447)) + (0.06f * sin(((_e448 * 6f) + (_e447 * 9f))))))) * 0.7f);
param_27 = (0.22f * _e451);
let _e519 = smin_f((&param_25), (&param_26), (&param_27));
return _e519;
}
fn wpWall_f(p_5: ptr<function, vec3<f32>>) -> f32 {
var param_28: f32;
var param_29: f32;
var s_1: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var phi_5775_: f32;
var phi_5793_: f32;
var phi_5778_: f32;
var phi_5792_: f32;
var phi_5777_: f32;
var phi_5776_: f32;
var phi_5781_: f32;
var phi_5786_: f32;
var phi_800_: bool;
var phi_807_: bool;
var phi_5794_: f32;
var phi_5779_: vec2<f32>;
var phi_5782_: f32;
var phi_5783_: f32;
let _e430 = (*p_5)[0u];
let _e432 = (*p_5)[1u];
param_28 = _e432;
let _e434 = (*p_5)[2u];
param_29 = _e434;
let _e435 = wpMid_f((&param_28), (&param_29));
let _e436 = (_e430 - _e435);
wpDx = _e436;
let _e437 = wpIce;
if _e437 {
phi_5775_ = clamp((_e436 * 1.6f), -1.2f, 1.2f);
} else {
phi_5775_ = select(-1f, 1f, (_e436 > 0f));
}
let _e443 = phi_5775_;
let _e444 = (*p_5)[2u];
let _e446 = (*p_5)[1u];
let _e451 = wpIce;
let _e453 = (*p_5)[2u];
let _e455 = (*p_5)[1u];
let _e462 = (*p_5)[2u];
let _e464 = (*p_5)[1u];
s_1 = sin(vec2<f32>(((((select(1.66897f, 0.98175f, _e451) * _e453) + (1.3f * _e455)) + (_e443 * 1.2f)) + (1.1f * sin((((0.7854f * _e444) - (1.1f * _e446)) + _e443)))), (((2.65072f * _e462) - (2.1f * _e464)) + _e443)));
let _e471 = s_1[0u];
let _e472 = s_1[0u];
let _e475 = sqrt(((_e471 * _e472) + 0.008f));
let _e478 = given.uOwn[0i];
phi_5792_ = 0f;
phi_5777_ = 0f;
if (_e478 > 0f) {
let _e480 = (*p_5)[1u];
let _e483 = s_1[0u];
let _e485 = (((_e480 + 0.8f) * 2.5f) + (0.2f * _e483));
let _e487 = wpIce;
if _e487 {
let _e489 = (_e485 - floor(_e485));
param_30 = 0.7f;
param_31 = 1f;
param_32 = _e489;
let _e490 = wpS_f((&param_30), (&param_31), (&param_32));
phi_5793_ = 0f;
phi_5778_ = ((_e478 * 0.42f) * ((_e489 - _e490) - 0.1f));
} else {
let _e495 = wpGap;
let _e500 = ((((abs(_e436) - _e495) - 0.2f) - (0.14f * _e475)) * 1.6f);
let _e501 = (*p_5)[1u];
let _e502 = (_e501 + 0.8f);
phi_5793_ = (((_e502 - _e500) * 0.5f) + ((abs((fract(((_e500 + _e502) * 1.6f)) - 0.5f)) - 0.25f) * 0.6f));
phi_5778_ = 0f;
}
let _e514 = phi_5793_;
let _e516 = phi_5778_;
phi_5792_ = _e514;
phi_5777_ = _e516;
}
let _e518 = phi_5792_;
let _e520 = phi_5777_;
phi_5776_ = _e520;
if (_e478 < 0f) {
let _e522 = wpIce;
let _e524 = (*p_5)[2u];
let _e527 = ((select(5.49779f, 3.92699f, _e522) * _e524) + (0.7f * _e443));
let _e530 = wpIce;
let _e538 = wpIce;
let _e542 = wpIce;
phi_5776_ = (_e478 * ((((select(0.3f, 0.2f, _e530) * abs(cos(_e527))) + (0.05f * abs(cos((2f * _e527))))) + (select(0.38f, 0.16f, _e538) * _e475)) - select(0.3f, 0.2f, _e542)));
}
let _e547 = phi_5776_;
let _e550 = given.uOwn[1i];
let _e551 = (_e550 < 0f);
let _e552 = wpIce;
phi_5781_ = _e547;
if (_e551 && !(_e552)) {
phi_5781_ = (_e547 + ((_e550 * 0.4f) * (_e475 - 0.3f)));
}
let _e560 = phi_5781_;
let _e561 = wpIce;
if !(_e561) {
let _e563 = wpGap;
let _e567 = s_1[1u];
let _e570 = (*p_5)[1u];
param_33 = 2.1f;
param_34 = 3.4f;
let _e573 = (*p_5)[1u];
param_35 = _e573;
let _e574 = wpS_f((&param_33), (&param_34), (&param_35));
let _e579 = ((((((_e563 + (0.5f * _e475)) + (0.05f * _e567)) - (0.07f * _e570)) + (1.8f * _e574)) - abs(_e436)) * 0.5f);
let _e582 = given.uOwn[2i];
let _e583 = (_e582 < 0f);
phi_5786_ = _e560;
if _e583 {
let _e585 = (*p_5)[1u];
phi_5786_ = (_e560 - ((_e582 * 0.42f) * max((_e585 + 0.6f), 0f)));
}
let _e591 = phi_5786_;
let _e592 = (_e478 != 0f);
phi_800_ = _e592;
if !(_e592) {
phi_800_ = _e583;
}
let _e595 = phi_800_;
phi_807_ = _e595;
if !(_e595) {
phi_807_ = _e551;
}
let _e598 = phi_807_;
if _e598 {
let _e603 = wpSlow;
phi_5794_ = (mix((_e579 + (0.5f * _e591)), _e518, max(_e478, 0f)) * _e603);
} else {
phi_5794_ = _e579;
}
let _e606 = phi_5794_;
return _e606;
}
let _e607 = (*p_5)[1u];
let _e612 = wpGap;
let _e615 = (vec2<f32>(_e436, ((_e607 + 0.5f) - (0.25f * _e436))) / vec2<f32>((1.35f + _e612), 1.3f));
phi_5779_ = _e615;
if (_e550 != 0f) {
phi_5779_ = (_e615 / vec2<f32>((1f + (0.4f * max(_e550, 0f))), (1f + ((0.6f * _e550) * select(0.75f, 1f, (_e550 > 0f))))));
}
let _e628 = phi_5779_;
let _e632 = s_1[1u];
let _e637 = ((((1f + (0.26f * _e475)) + (0.06f * _e632)) - length(_e628)) * 0.7f);
phi_5782_ = _e637;
if (_e478 != 0f) {
let _e641 = wpSlow;
phi_5782_ = ((_e637 + (0.7f * _e560)) * _e641);
}
let _e644 = phi_5782_;
let _e647 = given.uOwn[2i];
phi_5783_ = _e644;
if (_e647 < 0f) {
let _e650 = s_1[1u];
let _e657 = (*p_5)[1u];
let _e666 = (*p_5)[1u];
phi_5783_ = max(_e644, min((((((((-0.42f * _e647) * (1f + (0.35f * _e650))) + (0.1f * _e475)) - 0.1f) + (0.12f * max((_e657 - 1f), 0f))) - abs((_e436 + 0.15f))) * 0.7f), (_e666 + 0.4f)));
}
let _e671 = phi_5783_;
return _e671;
}
fn wpMap_f(p_6: ptr<function, vec3<f32>>) -> f32 {
var param_36: vec3<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: f32;
var phi_5796_: f32;
let _e426 = (*p_6);
param_36 = _e426;
let _e427 = wpWall_f((&param_36));
let _e429 = (*p_6)[1u];
let _e431 = wpIce;
param_37 = _e427;
param_38 = (_e429 - -0.8f);
param_39 = select(0.1f, 0.04f, _e431);
let _e433 = smin_f((&param_37), (&param_38), (&param_39));
let _e436 = given.uOwn[2i];
if (_e436 > 0f) {
let _e438 = (*p_6);
param_40 = _e438;
param_41 = _e433;
let _e439 = wpHold_f((&param_40), (&param_41));
phi_5796_ = _e439;
} else {
phi_5796_ = _e433;
}
let _e441 = phi_5796_;
return _e441;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_347_: bool;
var phi_354_: bool;
var phi_361_: bool;
let _e421 = (*uv)[0u];
let _e422 = (_e421 < 0f);
phi_347_ = _e422;
if !(_e422) {
let _e424 = (*uv)[0u];
phi_347_ = (_e424 > 1f);
}
let _e427 = phi_347_;
phi_354_ = _e427;
if !(_e427) {
let _e430 = (*uv)[1u];
phi_354_ = (_e430 < 0f);
}
let _e433 = phi_354_;
phi_361_ = _e433;
if !(_e433) {
let _e436 = (*uv)[1u];
phi_361_ = (_e436 > 1f);
}
let _e439 = phi_361_;
if _e439 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e440 = (*uv);
let _e441 = textureSample(uMapT, uMapS, _e440);
return _e441;
}
fn wpPiece_f(h_2: ptr<function, f32>, far: ptr<function, f32>) -> vec4<f32> {
var param_42: vec2<f32>;
let _e422 = (*h_2);
let _e426 = (*far);
param_42 = vec2<f32>(clamp(((_e422 + 0.8f) * 0.34482756f), 0.02f, 0.98f), clamp((1.05f - (0.2f * _e426)), 0.03f, 0.97f));
let _e431 = piece_f((&param_42));
return _e431;
}
fn wpBed_f(p_7: ptr<function, vec3<f32>>) -> f32 {
let _e421 = (*p_7)[1u];
let _e423 = (*p_7)[0u];
let _e427 = (*p_7)[2u];
let _e429 = (*p_7)[0u];
let _e435 = (*p_7)[2u];
let _e437 = (*p_7)[0u];
let _e440 = (*p_7)[1u];
return (((_e421 + (0.45f * _e423)) + (0.18f * sin(((0.98175f * _e427) + (1.7f * _e429))))) + (0.1f * sin((((1.9635f * _e435) + (_e437 * 2f)) + (_e440 * 1.4f)))));
}
fn wpNormal_f(p_8: ptr<function, vec3<f32>>, e: ptr<function, f32>) -> vec3<f32> {
var param_43: vec3<f32>;
var phi_5798_: vec3<f32>;
var phi_5797_: i32;
var local_4: vec3<f32>;
phi_5798_ = vec3<f32>(0f, 0f, 0f);
phi_5797_ = 0i;
loop {
let _e424 = phi_5798_;
let _e426 = phi_5797_;
let _e428 = table_0[_e426];
let _e429 = (*e);
let _e430 = (_e428 * _e429);
let _e431 = (*p_8);
param_43 = (_e431 + _e430);
let _e433 = wpMap_f((&param_43));
let _e435 = (_e424 + (_e430 * _e433));
local_4 = _e435;
continue;
continuing {
let _e436 = (_e426 + 1i);
phi_5798_ = _e435;
phi_5797_ = _e436;
break if !((_e436 < 4i));
}
}
let _e440 = local_4;
return normalize((_e440 + vec3<f32>(0.000000001f, 0.000000001f, 0.000000001f)));
}
fn wpNight_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_44: vec2<f32>;
let _e421 = (*rd_1);
let _e424 = (*rd_1)[1u];
let _e429 = ((_e421.xz / vec2(max((_e424 + 0.6f), 0.1f))) * 62f);
let _e430 = floor(_e429);
param_44 = (_e430 + vec2<f32>(90f, 90f));
let _e432 = hash21_f((&param_44));
let _e440 = (((_e429 - _e430) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e432, fract((_e432 * 31f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f));
let _e441 = (*rd_1)[1u];
return ((vec3<f32>(0.02f, 0.035f, 0.085f) + (vec3<f32>(0.02f, 0.03f, 0.05f) * (1f - clamp(_e441, 0f, 1f)))) + (vec3<f32>(0.8f, 0.85f, 1f) * (((step(0.55f, _e432) * pow(_e432, 5f)) * 1.3f) * exp((-(dot(_e440, _e440)) * (110f - (60f * _e432)))))));
}
fn wpSlot_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, t: ptr<function, f32>, sky: ptr<function, bool>, sp: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: vec3<f32>;
var p_9: vec3<f32>;
var n_4: vec3<f32>;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var m: vec4<f32>;
var param_59: f32;
var param_60: f32;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: f32;
var cu: vec3<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var sc2_: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: f32;
var r_1: vec3<f32>;
var param_111: vec3<f32>;
var q_2: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var pm: vec4<f32>;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: vec2<f32>;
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
var phi_5834_: vec3<f32>;
var phi_5847_: vec3<f32>;
var phi_5805_: vec3<f32>;
var phi_5810_: vec3<f32>;
var phi_5809_: vec3<f32>;
var phi_5808_: vec3<f32>;
var phi_5813_: vec3<f32>;
var phi_5823_: vec3<f32>;
var phi_5819_: i32;
var phi_5818_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var phi_5820_: vec3<f32>;
var phi_5831_: f32;
var phi_5830_: f32;
var phi_5829_: vec3<f32>;
var phi_5832_: vec3<f32>;
var phi_5846_: vec3<f32>;
var phi_5835_: f32;
var phi_5844_: vec3<f32>;
let _e573 = wpZ;
let _e576 = given.uLoop;
let _e577 = (6.2831855f * _e576);
let _e578 = sin(_e577);
let _e580 = ((_e573 + 2.3f) + (0.15f * _e578));
param_45 = -0.8f;
param_46 = _e580;
let _e581 = wpMid_f((&param_45), (&param_46));
let _e582 = vec3<f32>(_e581, -0.8f, _e580);
let _e583 = (_e580 + 1f);
param_47 = 2.6f;
param_48 = _e583;
let _e584 = wpMid_f((&param_47), (&param_48));
let _e587 = normalize((vec3<f32>(_e584, 2.6f, _e583) - _e582));
let _e590 = given.uOwn[5i];
let _e591 = max(_e590, 0f);
let _e594 = given.uOwn[4i];
let _e595 = max(_e594, 0f);
let _e596 = (*sky);
if _e596 {
let _e598 = (*rd_2)[1u];
let _e603 = (mix(vec3<f32>(1f, 0.95f, 0.9f), vec3<f32>(0.45f, 0.68f, 1f), vec3(clamp((_e598 * 1.3f), 0f, 1f))) * 1.9f);
phi_5834_ = _e603;
if (_e595 > 0f) {
let _e607 = given.uKind[1i];
let _e609 = (*rd_2)[1u];
phi_5834_ = mix(_e603, (mix(vec3<f32>(1f, 0.97f, 0.92f), (_e607 * 1.15f), vec3(clamp((0.2f + _e609), 0f, 1f))) * 1.7f), vec3((0.75f * _e595)));
}
let _e619 = phi_5834_;
phi_5847_ = _e619;
if (_e591 > 0f) {
let _e621 = (*rd_2);
param_49 = _e621;
let _e622 = wpNight_f((&param_49));
phi_5847_ = mix(_e619, (_e622 * 1.6f), vec3(_e591));
}
let _e627 = phi_5847_;
phi_5846_ = _e627;
phi_5835_ = 0f;
} else {
let _e628 = (*ro_1);
let _e629 = (*rd_2);
let _e630 = (*t);
let _e632 = (_e628 + (_e629 * _e630));
p_9 = _e632;
let _e633 = (*t);
param_50 = _e632;
param_51 = (0.003f + (0.002f * _e633));
let _e636 = wpNormal_f((&param_50), (&param_51));
n_4 = _e636;
param_52 = _e632;
let _e637 = wpBed_f((&param_52));
let _e638 = (*px);
let _e639 = (*t);
let _e641 = (*rd_2);
let _e645 = ((_e638 * _e639) / max(abs(dot(_e636, _e641)), 0.15f));
let _e647 = p_9[2u];
let _e648 = wpZ;
let _e649 = (_e647 - _e648);
param_53 = 0.35f;
param_54 = 0.8f;
let _e651 = n_4[1u];
param_55 = _e651;
let _e652 = wpS_f((&param_53), (&param_54), (&param_55));
param_56 = -0.68f;
param_57 = -0.75f;
let _e654 = p_9[1u];
param_58 = _e654;
let _e655 = wpS_f((&param_56), (&param_57), (&param_58));
let _e656 = (_e652 * _e655);
param_59 = _e637;
param_60 = _e649;
let _e657 = wpPiece_f((&param_59), (&param_60));
m = _e657;
let _e659 = p_9[2u];
param_61 = vec2<f32>((_e637 * 4.5f), (_e659 * 0.5f));
param_62 = 32f;
let _e662 = wpNoise_f((&param_61), (&param_62));
let _e665 = p_9[2u];
let _e668 = p_9[0u];
param_63 = vec2<f32>(((_e637 * 17f) + 9f), ((_e665 * 0.5f) + _e668));
param_64 = 32f;
let _e671 = wpNoise_f((&param_63), (&param_64));
let _e672 = (_e637 * 58f);
let _e673 = p_9[2u];
let _e674 = p_9[0u];
param_65 = vec2<f32>(_e672, (_e673 + _e674));
param_66 = 64f;
let _e677 = wpNoise_f((&param_65), (&param_66));
let _e679 = p_9[2u];
param_67 = vec2<f32>((_e637 * 190f), (_e679 * 4f));
param_68 = 256f;
let _e682 = wpNoise_f((&param_67), (&param_68));
let _e683 = (_e645 * _e645);
let _e692 = (1f / (1f + (_e683 * 30000f)));
let _e707 = given.uTone;
let _e711 = m[3u];
let _e715 = (((_e662 - 0.5f) * 1.3f) + ((((((_e671 - 0.5f) * 0.7f) * (1f / (1f + (_e683 * 2000f)))) + (((_e677 - 0.5f) * 0.6f) * _e692)) + (((_e682 - 0.5f) * 0.8f) * (1f / (1f + (_e683 * 300000f))))) * ((1.1f + (0.4f * _e707)) + (0.8f * _e711))));
let _e717 = p_9[2u];
param_69 = vec2<f32>((_e637 * 210f), ((_e717 - (floor((_e717 / 8f)) * 8f)) * 210f));
param_70 = 1680f;
let _e724 = wpNoise_f((&param_69), (&param_70));
let _e728 = p_9[2u];
param_71 = vec2<f32>(((_e637 * 90f) + 7f), ((_e728 - (floor((_e728 / 8f)) * 8f)) * 60f));
param_72 = 480f;
let _e735 = wpNoise_f((&param_71), (&param_72));
let _e742 = p_9[2u];
let _e743 = p_9[0u];
param_73 = vec2<f32>((_e672 + 0.6f), (_e742 + _e743));
param_74 = 64f;
let _e746 = wpNoise_f((&param_73), (&param_74));
param_75 = (_e632 + (_e636 * 0.25f));
let _e751 = wpMap_f((&param_75));
let _e753 = clamp((_e751 * 7.142857f), 0f, 1f);
param_76 = ((_e632 + (_e636 * 0.3f)) + vec3<f32>(0f, 0.5f, 0f));
let _e757 = wpMap_f((&param_76));
param_77 = _e636;
param_78 = normalize(vec3<f32>(0.85f, (0.75f + (0.2f * cos(_e577))), -0.15f));
let _e765 = wpWrap_f((&param_77), (&param_78));
let _e766 = p_9[1u];
let _e769 = clamp(((2.9f - _e766) * 0.27027026f), 0f, 1f);
let _e770 = p_9[2u];
let _e772 = p_9[1u];
let _e780 = (0.5f + (0.5f * sin(((((0.98175f * _e770) + (0.5f * _e772)) + 1.4f) + (0.5f * _e578)))));
let _e799 = given.uPad;
param_79 = 1.7f;
param_80 = 0f;
param_81 = _e649;
let _e803 = wpS_f((&param_79), (&param_80), (&param_81));
let _e806 = max(((((((((-0.2f + ((3.2f * _e769) * (1f - (0.4f * _e780)))) + (1.5f * (1f - _e753))) + (1f - clamp((_e757 * 5f), 0f, 1f))) + (2.6f * (1f - _e765))) - (1.2f * _e780)) - (_e715 * 1.5f)) - ((0.5f * _e799) * _e765)) + (0.9f * _e803)), 0f);
let _e807 = wpRock;
let _e810 = mix(vec3<f32>(0.09f, 0.06f, 0.26f), vec3<f32>(0.22f, 0.07f, 0.16f), vec3((0.6f * _e799)));
phi_5810_ = vec3<f32>(0.34f, 0.1f, 0.03f);
phi_5809_ = _e810;
phi_5808_ = _e807;
if (_e594 != 0f) {
let _e812 = wpRock;
let _e813 = wpRock2_;
param_82 = 0.4f;
param_83 = 0.62f;
param_84 = _e662;
let _e814 = wpS_f((&param_82), (&param_83), (&param_84));
let _e816 = mix(_e812, _e813, vec3(_e814));
if (_e595 > 0f) {
let _e820 = given.uKind[2i];
phi_5805_ = ((_e820 * _e820) * 0.5f);
} else {
phi_5805_ = vec3<f32>(0.1f, 0.115f, 0.14f);
}
let _e824 = phi_5805_;
let _e826 = vec3(abs(_e594));
phi_5810_ = mix(vec3<f32>(0.34f, 0.1f, 0.03f), (((_e816 * _e816) * _e816) * 0.3f), _e826);
phi_5809_ = mix(_e810, _e824, _e826);
phi_5808_ = _e816;
}
let _e833 = phi_5810_;
let _e835 = phi_5809_;
let _e837 = phi_5808_;
let _e847 = n_4[1u];
let _e858 = p_9[2u];
param_85 = _e636;
param_86 = normalize(vec3<f32>(-0.8f, 0.1f, (-0.5f * cos((0.98175f * _e858)))));
let _e864 = wpWrap_f((&param_85), (&param_86));
if (_e594 == 0f) {
phi_5813_ = vec3<f32>(0.97f, 0.76f, 0.58f);
} else {
let _e879 = wpRock2_;
phi_5813_ = mix(vec3<f32>(0.97f, 0.76f, 0.58f), mix(_e879, vec3<f32>(0.97f, 0.94f, 0.9f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(abs(_e594)));
}
let _e885 = phi_5813_;
let _e892 = ((pow(_e885, vec3((_e806 * 0.7f))) * exp((-0.14f * _e806))) * 1.3f);
let _e893 = p_9[0u];
let _e895 = p_9[2u];
let _e897 = _e632.xz;
param_87 = (_e897 * vec2<f32>(3f, 2f));
param_88 = 128f;
let _e899 = wpNoise_f((&param_87), (&param_88));
param_89 = vec2<f32>((_e893 * 5f), ((_e895 * 16f) + (3f * _e899)));
param_90 = 1024f;
let _e903 = wpNoise_f((&param_89), (&param_90));
let _e905 = (0.8f + (0.4f * _e903));
let _e908 = mix((((((pow(_e837, vec3(_e806)) * exp((-0.22f * _e806))) * 1.8f) + ((((_e835 * (0.25f + (0.75f * _e753))) * (0.5f + (0.35f * _e847))) * (1f + (1.6f * _e715))) * (1f - (0.5f * _e765)))) + (((((_e833 * _e864) * (0.2f + (0.8f * _e753))) * _e780) * _e769) * (1f + _e715))) * ((1f + (((((_e724 * 0.6f) + (_e735 * 0.4f)) - 0.5f) * _e692) * 0.6f)) + (0.55f * ((_e677 - _e746) * _e692)))), (_e892 * _e905), vec3(_e656));
let _e911 = given.uOwn[3i];
phi_5823_ = _e908;
if ((_e911 < 0f) && (_e656 > 0f)) {
param_91 = (_e897 * vec2<f32>(7f, 7f));
param_92 = 448f;
param_93 = (26f / (1f + (_e645 * 300f)));
let _e919 = wpCups_f((&param_91), (&param_92), (&param_93));
cu = _e919;
sc2_ = (((_e897 * 7f) + _e919.xy) * 1.5f);
let _e925 = sc2_[0u];
let _e928 = sc2_[1u];
param_94 = vec2<f32>((_e925 + 5f), _e928);
param_95 = 672f;
let _e930 = wpNoise_f((&param_94), (&param_95));
let _e933 = clamp(((1.6f * _e930) - 0.3f), 0f, 1f);
let _e934 = wpRock;
let _e943 = cu[0u];
let _e947 = cu[1u];
param_96 = 0.34f;
param_97 = 0.1f;
let _e953 = cu[2u];
param_98 = _e953;
let _e954 = wpS_f((&param_96), (&param_97), (&param_98));
phi_5823_ = mix(_e908, (((((_e892 * mix(vec3<f32>(1f, 1f, 1f), _e934, vec3((_e933 * 0.8f)))) * (0.5f + (0.9f * _e933))) * clamp(((0.62f - (1.3f * _e943)) + (0.9f * _e947)), 0f, 1f)) * _e954) * 1.35f), vec3((-(_e911) * _e656)));
}
let _e962 = phi_5823_;
phi_5831_ = 0f;
phi_5830_ = _e656;
phi_5829_ = _e962;
if (_e911 > 0f) {
param_99 = ((_e897 * vec2<f32>(1.6f, 1f)) + vec2<f32>(9f, 9f));
param_100 = 64f;
let _e967 = wpNoise_f((&param_99), (&param_100));
param_101 = 0f;
param_102 = 0.05f;
param_103 = ((_e911 * 1.2f) - (0.95f * _e967));
let _e970 = wpS_f((&param_101), (&param_102), (&param_103));
param_104 = -0.71f;
param_105 = -0.75f;
let _e971 = p_9[1u];
param_106 = _e971;
let _e972 = wpS_f((&param_104), (&param_105), (&param_106));
let _e973 = (_e970 * _e972);
let _e976 = given.uTime;
let _e977 = (0.11f * _e976);
let _e983 = ((_e897 * vec2<f32>(5f, 2.5f)) + vec2<f32>((_e977 - (floor((_e977 / 4096f)) * 4096f)), 0f));
param_107 = _e983;
param_108 = 160f;
let _e984 = wpNoise_f((&param_107), (&param_108));
param_109 = (_e983 + vec2<f32>(31f, 31f));
param_110 = 160f;
let _e988 = wpNoise_f((&param_109), (&param_110));
let _e992 = normalize(vec3<f32>((0.012f * (_e984 - 0.5f)), 1f, (0.035f * (_e988 - 0.5f))));
let _e993 = (*rd_2);
r_1 = reflect(_e993, _e992);
let _e996 = r_1[1u];
r_1[1u] = abs(_e996);
phi_5819_ = 0i;
phi_5818_ = 0.06f;
loop {
let _e999 = phi_5819_;
let _e1001 = phi_5818_;
let _e1004 = given.uOwn[0i];
let _e1007 = r_1;
param_111 = (_e632 + (_e1007 * _e1001));
let _e1010 = wpMap_f((&param_111));
let _e1012 = (_e1001 + (select(1.25f, 1.4f, (_e1004 > 0f)) * _e1010));
local_5 = _e1012;
local_6 = _e1012;
local_7 = _e1012;
local_8 = _e1012;
continue;
continuing {
let _e1013 = (_e999 + 1i);
phi_5819_ = _e1013;
phi_5818_ = _e1012;
break if !((_e1013 < 16i));
}
}
let _e1016 = r_1;
let _e1018 = local_5;
let _e1020 = (_e632 + (_e1016 * _e1018));
q_2 = _e1020;
param_112 = _e1020;
let _e1021 = wpBed_f((&param_112));
param_113 = _e1020;
let _e1022 = wpMap_f((&param_113));
let _e1024 = local_6;
param_114 = 0.03f;
param_115 = 0.09f;
param_116 = (_e1022 / _e1024);
let _e1026 = wpS_f((&param_114), (&param_115), (&param_116));
param_117 = 0.5f;
param_118 = 1.3f;
let _e1028 = local_7;
param_119 = _e1028;
let _e1029 = wpS_f((&param_117), (&param_118), (&param_119));
param_120 = 8f;
param_121 = 10f;
let _e1032 = local_8;
param_122 = _e1032;
let _e1033 = wpS_f((&param_120), (&param_121), (&param_122));
let _e1034 = max((_e1026 * _e1029), _e1033);
param_123 = _e1020;
let _e1035 = wpEdge_f((&param_123));
let _e1039 = q_2[2u];
param_124 = vec2<f32>(((_e1021 * 11f) + 9f), (_e1039 * 0.5f));
param_125 = 32f;
let _e1042 = wpNoise_f((&param_124), (&param_125));
let _e1050 = given.uKind[1i];
let _e1054 = r_1;
param_126 = _e1054;
let _e1055 = wpNight_f((&param_126));
let _e1061 = mix(((_e1035 * (0.75f + (0.5f * _e1042))) * mix(1f, 0.12f, _e591)), (mix(mix(vec3<f32>(0.75f, 0.9f, 1.1f), (_e1050 * 1.2f), vec3(_e595)), (_e1055 * 1.3f), vec3(_e591)) * 1.3f), vec3(_e1034));
phi_5820_ = _e1061;
if (_e591 > 0f) {
param_127 = _e1021;
let _e1065 = q_2[2u];
param_128 = _e1065;
param_129 = 0.01f;
param_130 = 0.4f;
let _e1066 = wpGlow_f((&param_127), (&param_128), (&param_129), (&param_130));
phi_5820_ = (_e1061 + (_e1066 * ((1f - _e1034) * _e591)));
}
let _e1070 = phi_5820_;
param_131 = ((1.2f * _e649) - 0.8f);
param_132 = _e649;
let _e1073 = wpPiece_f((&param_131), (&param_132));
pm = _e1073;
let _e1076 = pm[0u];
let _e1078 = pm[1u];
let _e1080 = pm[2u];
param_133 = (_e1073.xyz / vec3(max(max(_e1076, max(_e1078, _e1080)), 0.02f)));
let _e1086 = wpInk_f((&param_133));
let _e1091 = pm[3u];
let _e1096 = (*rd_2);
phi_5831_ = _e973;
phi_5830_ = max(_e656, _e973);
phi_5829_ = mix(_e962, ((mix(_e1070, (_e1070 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1086 * 1.2f))), vec3((0.5f * clamp(_e1091, 0f, 1f)))) * (0.35f + (0.65f * pow((1f - clamp(dot(_e992, -(_e1096)), 0f, 1f)), 2f)))) + ((_e892 * 0.06f) * (1f - _e591))), vec3(_e973));
}
let _e1113 = phi_5831_;
let _e1115 = phi_5830_;
let _e1117 = phi_5829_;
phi_5832_ = _e1117;
if (_e591 > 0f) {
param_134 = _e637;
let _e1120 = p_9[2u];
param_135 = _e1120;
param_136 = _e645;
let _e1121 = m[3u];
param_137 = _e1121;
let _e1122 = wpGlow_f((&param_134), (&param_135), (&param_136), (&param_137));
phi_5832_ = mix(_e1117, ((_e1117 * vec3<f32>(0.06f, 0.075f, 0.12f)) + ((_e1122 * (1f - _e1115)) * (0.5f + (0.5f * _e753)))), vec3((_e591 * (1f - _e1113))));
}
let _e1134 = phi_5832_;
let _e1137 = m[0u];
let _e1139 = m[1u];
let _e1141 = m[2u];
param_138 = (_e657.xyz / vec3(max(max(_e1137, max(_e1139, _e1141)), 0.02f)));
let _e1147 = wpInk_f((&param_138));
let _e1151 = m[3u];
let _e1163 = (_e637 + 0.8f);
param_139 = (_e1163 * 0.2777778f);
let _e1165 = band_f((&param_139));
let _e1167 = given.uEnergy;
param_140 = 0.4f;
param_141 = 0.8f;
param_142 = _e671;
let _e1170 = wpS_f((&param_140), (&param_141), (&param_142));
let _e1176 = ((_e1163 * 0.34482756f) - _e576);
let _e1188 = p_9[2u];
let _e1192 = ((_e637 - 0.35f) - (0.05f * sin((1.27627f * _e1188))));
let _e1194 = (0.007f + (_e645 * 1.2f));
let _e1197 = given.uKind[3i];
param_143 = _e1197;
let _e1198 = wpInk_f((&param_143));
let _e1202 = given.uPhrase;
let _e1212 = (0.4f + _e765);
let _e1214 = (1f - _e1115);
let _e1218 = p_9[2u];
param_144 = vec2<f32>((_e637 * 70f), (_e1218 * 64f));
param_145 = 4096f;
let _e1221 = wpNoise_f((&param_144), (&param_145));
let _e1223 = given.uKeys;
param_146 = 0.82f;
param_147 = 0.95f;
param_148 = _e1221;
let _e1225 = wpS_f((&param_146), (&param_147), (&param_148));
let _e1233 = given.uCue;
let _e1235 = (_e649 - mix(0.2f, 5f, _e1233));
let _e1245 = (_e632 - _e582);
let _e1248 = (_e1245 - (_e587 * dot(_e1245, _e587)));
let _e1249 = dot(_e1248, _e1248);
let _e1255 = given.uHits;
let _e1259 = given.uMic;
let _e1263 = n_4[1u];
phi_5846_ = ((((((mix(_e1134, (_e1134 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1147 * 1.6f))), vec3((((0.6f * clamp((_e1151 * 1.4f), 0f, 1f)) * (0.5f + (0.5f * _e671))) * (1f - (0.8f * _e1115))))) * (1f + ((((_e1167 * _e1165) * _e1165) * _e1170) * 1.2f))) * (1f + ((0.4f * exp(((-(_e1176) * _e1176) * 260f))) * sin((3.1415927f * _e576))))) + (((((((_e1198 * 0.7f) + vec3<f32>(0.5f, 0.28f, 0.1f)) * _e1202) * exp(((-(_e1192) * _e1192) / (_e1194 * _e1194)))) * (0.4f + _e1167)) * _e1212) * _e1214)) + (((((vec3<f32>(1f, 0.9f, 0.75f) * _e1223) * _e1225) * _e692) * (0.3f + _e765)) * _e1214)) * (1f + (((2.2f * _e1233) * exp(((-(_e1235) * _e1235) * 0.8f))) * _e1212))) + ((((vec3<f32>(1f, 0.78f, 0.5f) * exp((_e1249 * -10f))) * ((0.4f + (0.9f * _e1255)) + (0.3f * _e1259))) * (0.15f + (0.85f * clamp(_e1263, 0f, 1f)))) * _e905));
phi_5835_ = _e780;
}
let _e1271 = phi_5846_;
let _e1273 = phi_5835_;
let _e1274 = vec3(_e1273);
let _e1275 = mix(vec3<f32>(0.16f, 0.07f, 0.14f), vec3<f32>(1f, 0.5f, 0.22f), _e1274);
phi_5844_ = _e1275;
if (_e594 != 0f) {
let _e1279 = given.uKind[2i];
let _e1282 = wpRock;
phi_5844_ = mix(_e1275, mix(((_e1279 * _e1279) * 0.3f), (vec3<f32>(1.1f, 1.1f, 1.1f) * _e1282), _e1274), vec3(abs(_e594)));
}
let _e1289 = phi_5844_;
let _e1295 = given.uSpace;
let _e1296 = (0.06f * _e1295);
let _e1299 = (*t);
let _e1303 = (*sky);
let _e1308 = (*ro_1);
param_149 = _e1308;
let _e1309 = (*rd_2);
param_150 = _e1309;
param_151 = _e582;
param_152 = _e587;
param_153 = 0.12f;
let _e1310 = wpShaft_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
let _e1311 = param_154;
param_156 = (_e1311 - 0.7f);
param_157 = (_e1311 + 0.1f);
let _e1314 = (*t);
param_158 = _e1314;
let _e1315 = wpS_f((&param_156), (&param_157), (&param_158));
let _e1317 = (*sp);
let _e1320 = given.uTime;
param_159 = ((_e1317 * 14f) + vec2<f32>(0f, (0.2f * _e1320)));
param_160 = 4096f;
let _e1324 = wpNoise_f((&param_159), (&param_160));
let _e1326 = (*sp);
param_161 = ((_e1326 * 33f) + vec2<f32>(3f, (0.11f * _e1320)));
param_162 = 4096f;
let _e1331 = wpNoise_f((&param_161), (&param_162));
let _e1336 = given.uHits;
let _e1339 = given.uCue;
let _e1345 = wpZ;
param_163 = 0f;
param_164 = (_e1345 + 1.9f);
let _e1347 = wpMid_f((&param_163), (&param_164));
let _e1349 = wpZ;
let _e1352 = (*ro_1);
param_165 = _e1352;
let _e1353 = (*rd_2);
param_166 = _e1353;
param_167 = vec3<f32>((_e1347 + 0.22f), -0.8f, (_e1349 + 1.9f));
param_168 = vec3<f32>(0f, 1f, 0f);
param_169 = 0.05f;
let _e1354 = wpShaft_f((&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
let _e1355 = param_170;
let _e1356 = param_171;
let _e1358 = (*sp)[0u];
let _e1361 = (0.9f * _e1320);
param_172 = vec2<f32>((_e1358 * 90f), ((_e1356 * 2f) + (_e1361 - (floor((_e1361 / 4096f)) * 4096f))));
param_173 = 4096f;
let _e1368 = wpNoise_f((&param_172), (&param_173));
let _e1370 = (*sp)[0u];
let _e1373 = (6f * _e1320);
param_174 = vec2<f32>((_e1370 * 260f), ((_e1356 * 14f) + (_e1373 - (floor((_e1373 / 4096f)) * 4096f))));
param_175 = 4096f;
let _e1380 = wpNoise_f((&param_174), (&param_175));
let _e1385 = given.uTexture;
param_176 = (_e1355 - 0.1f);
param_177 = (_e1355 + 0.05f);
let _e1390 = (*t);
param_178 = _e1390;
let _e1391 = wpS_f((&param_176), (&param_177), (&param_178));
param_179 = 1.5f;
param_180 = 0.9f;
param_181 = _e1356;
let _e1393 = wpS_f((&param_179), (&param_180), (&param_181));
param_182 = -0.05f;
param_183 = 0.1f;
param_184 = _e1356;
let _e1395 = wpS_f((&param_182), (&param_183), (&param_184));
let _e1399 = given.uTone;
let _e1403 = given.uLevel;
return (((mix(_e1271, ((_e1289 * (1f - (0.93f * _e591))) * 0.6f), vec3(((1f - exp(((-0.03f - _e1296) * _e1299))) * select(1f, 0.3f, _e1303)))) + (((vec3<f32>(1f, 0.76f, 0.46f) * (_e1310 * _e1315)) * ((0.04f + _e1336) + (0.2f * _e1339))) * (0.55f + ((0.9f * _e1324) * _e1331)))) + (((((((vec3<f32>(1f, 0.72f, 0.42f) * _e1354) * ((0.35f * _e1368) + _e1380)) * _e1385) * 0.55f) * _e1391) * _e1393) * _e1395)) * ((0.8f + (0.3f * _e1399)) + (0.2f * _e1403)));
}
fn wpDrip_f(i: ptr<function, i32>) -> vec3<f32> {
let _e420 = (*i);
let _e421 = f32(_e420);
let _e427 = given.uTime;
return vec3<f32>((0.3f - (0.45f * _e421)), (2.1f + (0.9f * _e421)), fract(((_e427 * (0.23f + (0.06f * _e421))) + (0.4f * _e421))));
}
fn wpThrough_f(p_10: ptr<function, vec3<f32>>, lay: ptr<function, f32>) -> vec3<f32> {
var param_185: f32;
var param_186: f32;
var param_187: f32;
var phi_5848_: vec3<f32>;
var phi_5849_: vec3<f32>;
let _e425 = (*p_10)[2u];
let _e426 = wpZ;
let _e427 = (_e425 - _e426);
let _e429 = (*p_10)[1u];
let _e434 = (*p_10)[2u];
let _e437 = (*p_10)[0u];
let _e443 = (*p_10)[2u];
let _e445 = (*p_10)[1u];
let _e447 = (*p_10)[0u];
let _e453 = (*lay);
param_185 = 2.2f;
param_186 = 0f;
param_187 = _e427;
let _e457 = wpS_f((&param_185), (&param_186), (&param_187));
let _e459 = (((((1.1f + (1.1f * clamp((0.6f - _e429), 0f, 1f))) + ((1.1f * sin((((0.7854f * _e434) + (1.3f * _e437)) + 1f))) * sin((((1.27627f * _e443) - _e445) + (0.8f * _e447))))) + _e453) - (0.1f * _e427)) + (0.9f * _e457));
let _e463 = (_e459 + sqrt(((_e459 * _e459) + 0.25f)));
let _e467 = given.uOwn[4i];
phi_5849_ = vec3<f32>(2.8f, 0.8f, 0.36f);
if (_e467 != 0f) {
if (_e467 > 0f) {
let _e470 = wpRock;
let _e471 = wpRock2_;
let _e472 = (*p_10)[2u];
let _e474 = (*p_10)[1u];
let _e477 = (*p_10)[0u];
phi_5848_ = ((log(clamp(mix(_e470, _e471, vec3(clamp((0.5f + (0.5f * sin((((0.7854f * _e472) + (2f * _e474)) + (2f * _e477))))), 0f, 1f))), vec3<f32>(0.06f, 0.06f, 0.06f), vec3<f32>(0.95f, 0.95f, 0.95f))) * -1.15f) * 1.6f);
} else {
phi_5848_ = vec3<f32>(0.62f, 0.52f, 0.46f);
}
let _e491 = phi_5848_;
phi_5849_ = mix(vec3<f32>(2.8f, 0.8f, 0.36f), _e491, vec3(abs(_e467)));
}
let _e496 = phi_5849_;
let _e506 = given.uPad;
return ((exp((_e496 * (_e463 * -0.5f))) * (1f + (0.9f * exp((_e463 * -1f))))) * mix(vec3<f32>(1.05f, 1.15f, 1.2f), vec3<f32>(1.9f, 1.35f, 1.1f), vec3(_e506)));
}
fn wpHall_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, t_1: ptr<function, f32>, sky_1: ptr<function, bool>, sp_1: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_188: vec3<f32>;
var param_189: f32;
var param_190: f32;
var p_11: vec3<f32>;
var n_5: vec3<f32>;
var param_191: vec3<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var cup: vec3<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec3<f32>;
var m_1: vec4<f32>;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec3<f32>;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: vec2<f32>;
var param_234: f32;
var param_235: vec2<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var wv: vec2<f32>;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: vec2<f32>;
var param_247: f32;
var d_2: vec3<f32>;
var param_248: i32;
var param_249: f32;
var param_250: f32;
var sn: vec3<f32>;
var r_2: vec3<f32>;
var param_251: vec3<f32>;
var q_3: vec3<f32>;
var param_252: vec3<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: vec3<f32>;
var param_258: vec3<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: f32;
var param_268: vec3<f32>;
var param_269: f32;
var param_270: vec3<f32>;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec2<f32>;
var param_284: f32;
var d_3: vec3<f32>;
var param_285: i32;
var param_286: f32;
var param_287: f32;
var param_288: vec3<f32>;
var param_289: vec3<f32>;
var param_290: vec3<f32>;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var phi_5850_: vec3<f32>;
var phi_5851_: vec3<f32>;
var phi_5874_: vec3<f32>;
var phi_3389_: bool;
var phi_3390_: bool;
var phi_5852_: vec2<f32>;
var phi_5868_: vec3<f32>;
var phi_5853_: i32;
var phi_5855_: i32;
var phi_5854_: f32;
var local_9: f32;
var phi_5863_: vec3<f32>;
var phi_5864_: vec3<f32>;
var phi_5867_: vec3<f32>;
var phi_5871_: vec3<f32>;
var phi_5872_: vec3<f32>;
var phi_5873_: vec3<f32>;
var phi_5880_: vec3<f32>;
var phi_5875_: i32;
var local_10: vec3<f32>;
let _e547 = given.uOwn[5i];
let _e548 = max(_e547, 0f);
let _e551 = given.uOwn[4i];
let _e552 = (_e551 > 0f);
phi_5850_ = vec3<f32>(1.394f, 1.598f, 1.7f);
if _e552 {
let _e555 = given.uKind[1i];
phi_5850_ = mix(vec3<f32>(1.394f, 1.598f, 1.7f), (mix(vec3<f32>(1f, 0.97f, 0.92f), _e555, vec3<f32>(0.45f, 0.45f, 0.45f)) * 1.7f), vec3(_e551));
}
let _e561 = phi_5850_;
let _e562 = (_e548 > 0f);
phi_5851_ = _e561;
if _e562 {
phi_5851_ = (_e561 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.05f, 0.07f, 0.13f), vec3(_e548)));
}
let _e567 = phi_5851_;
let _e568 = (*sky_1);
phi_5874_ = _e567;
if (_e568 && _e562) {
let _e570 = (*rd_3);
param_188 = _e570;
let _e571 = wpNight_f((&param_188));
phi_5874_ = mix(_e567, _e571, vec3(_e548));
}
let _e575 = phi_5874_;
let _e576 = wpZ;
let _e579 = given.uLoop;
let _e583 = ((_e576 + 2.4f) + (0.15f * sin((6.2831855f * _e579))));
param_189 = -0.8f;
param_190 = _e583;
let _e584 = wpMid_f((&param_189), (&param_190));
let _e586 = vec3<f32>((_e584 + 0.45f), -0.8f, _e583);
let _e587 = (*sky_1);
phi_5873_ = _e575;
if !(_e587) {
let _e589 = (*ro_2);
let _e590 = (*rd_3);
let _e591 = (*t_1);
let _e593 = (_e589 + (_e590 * _e591));
p_11 = _e593;
let _e594 = (*t_1);
param_191 = _e593;
param_192 = (0.004f + (0.002f * _e594));
let _e597 = wpNormal_f((&param_191), (&param_192));
n_5 = _e597;
let _e599 = p_11[2u];
let _e600 = wpZ;
let _e601 = (_e599 - _e600);
let _e603 = p_11[0u];
let _e605 = p_11[1u];
param_193 = _e605;
let _e606 = p_11[2u];
param_194 = _e606;
let _e607 = wpMid_f((&param_193), (&param_194));
let _e608 = (_e603 - _e607);
param_195 = _e593;
let _e609 = wpWall_f((&param_195));
let _e610 = (*px_1);
let _e611 = (*t_1);
let _e613 = (*rd_3);
let _e617 = ((_e610 * _e611) / max(abs(dot(_e597, _e613)), 0.15f));
let _e618 = p_11[1u];
let _e620 = (_e609 > (_e618 - -0.8f));
phi_3390_ = _e620;
if _e620 {
let _e623 = given.uOwn[2i];
let _e624 = (_e623 <= 0f);
phi_3389_ = _e624;
if !(_e624) {
let _e626 = p_11[1u];
let _e629 = n_5[1u];
phi_3389_ = ((_e626 - -0.8f) < (0.06f + (0.06f * _e629)));
}
let _e634 = phi_3389_;
phi_3390_ = _e634;
}
let _e636 = phi_3390_;
let _e638 = max((6f - _e601), 0f);
let _e641 = exp((_e638 * -0.32f));
let _e642 = p_11[1u];
let _e644 = atan2((_e642 + 0.95f), _e608);
let _e645 = (_e644 * 1.6f);
let _e648 = (1f / (1f + (_e617 * 40f)));
let _e650 = p_11[2u];
let _e653 = p_11[2u];
if _e636 {
phi_5852_ = ((_e593.xz * vec2<f32>(13f, 12f)) + (sin((_e593.zx * vec2<f32>(3.92699f, 9f))) * 0.6f));
} else {
phi_5852_ = (vec2<f32>((_e644 * 8f), (_e650 * 3.5f)) + (vec2<f32>(0.35f, 0.3f) * sin(vec2<f32>(((1.9635f * _e653) + _e645), (_e644 * 4.8f)))));
}
let _e669 = phi_5852_;
param_196 = _e669;
param_197 = select(224f, 768f, _e636);
param_198 = (42f / (1f + (_e617 * select(250f, 900f, _e636))));
let _e675 = wpCups_f((&param_196), (&param_197), (&param_198));
cup = _e675;
let _e677 = given.uCue;
let _e679 = (_e601 - mix(0.3f, 6f, _e677));
let _e684 = (_e677 * exp(((-(_e679) * _e679) * 0.5f)));
param_199 = _e593;
let _e685 = wpBed_f((&param_199));
param_200 = ((1.5f * _e685) + 0.4f);
param_201 = _e601;
let _e688 = wpPiece_f((&param_200), (&param_201));
m_1 = _e688;
let _e691 = m_1[0u];
let _e693 = m_1[1u];
let _e695 = m_1[2u];
param_202 = (_e688.xyz / vec3(max(max(_e691, max(_e693, _e695)), 0.02f)));
let _e701 = wpInk_f((&param_202));
let _e702 = (_e593 - _e586);
let _e705 = (_e702 - (vec3<f32>(-0.2844273f, 0.9480909f, 0.14221364f) * dot(_e702, vec3<f32>(-0.2844273f, 0.9480909f, 0.14221364f))));
let _e706 = dot(_e705, _e705);
let _e711 = given.uHits;
let _e715 = given.uMic;
let _e718 = (exp((_e706 * -12f)) * ((0.06f + (0.9f * _e711)) + (0.3f * _e715)));
if !(_e636) {
let _e722 = normalize((cross(vec3<f32>(0f, 0f, 1f), _e597) + vec3<f32>(0.000001f, 0.000001f, 0.000001f)));
let _e725 = cup[0u];
let _e729 = cup[1u];
let _e735 = normalize((_e597 + ((((_e722 * -(_e725)) + (cross(_e597, _e722) * _e729)) * 1.6f) * _e648)));
let _e737 = p_11[2u];
param_203 = vec2<f32>((_e685 * 7f), (_e737 * 0.5f));
param_204 = 32f;
let _e740 = wpNoise_f((&param_203), (&param_204));
let _e742 = p_11[2u];
param_205 = vec2<f32>((_e685 * 31f), _e742);
param_206 = 64f;
let _e744 = wpNoise_f((&param_205), (&param_206));
let _e746 = m_1[3u];
param_207 = 0f;
param_208 = 0.3f;
let _e755 = cup[2u];
param_209 = _e755;
let _e756 = wpS_f((&param_207), (&param_208), (&param_209));
let _e759 = (*rd_3);
param_210 = 0f;
param_211 = 0.25f;
param_212 = dot(_e597, -(_e759));
let _e762 = wpS_f((&param_210), (&param_211), (&param_212));
let _e763 = (clamp(dot(_e735, vec3<f32>(0.1576765f, 0.42047065f, 0.89350015f)), 0f, 1f) * _e762);
param_213 = clamp((_e601 * 0.15384616f), 0f, 1f);
let _e766 = band_f((&param_213));
let _e769 = ((0.5f + (0.35f * _e685)) - _e579);
param_214 = _e593;
param_215 = ((((0.7f + (0.6f * _e746)) * (_e740 - 0.5f)) + (0.35f * (_e744 - 0.5f))) + (((0.9f * _e756) - 0.4f) * _e648));
let _e774 = wpThrough_f((&param_214), (&param_215));
let _e780 = m_1[3u];
param_216 = _e735;
param_217 = vec3<f32>(0.1576765f, 0.42047065f, 0.89350015f);
let _e787 = wpWrap_f((&param_216), (&param_217));
let _e790 = p_11[1u];
let _e798 = given.uEnergy;
let _e799 = (0.9f * _e798);
let _e822 = p_11[1u];
let _e828 = (*rd_3);
let _e839 = given.uKeys;
let _e844 = (*rd_3);
param_218 = 0f;
param_219 = 0.3f;
param_220 = dot(_e597, -(_e844));
let _e847 = wpS_f((&param_218), (&param_219), (&param_220));
let _e852 = p_11[2u];
param_221 = vec2<f32>((_e644 * 72f), (_e852 * 32f));
param_222 = 2048f;
let _e855 = wpNoise_f((&param_221), (&param_222));
param_223 = 0.82f;
param_224 = 0.95f;
param_225 = _e855;
let _e856 = wpS_f((&param_223), (&param_224), (&param_225));
let _e863 = p_11[2u];
let _e869 = cup[2u];
let _e871 = (((_e685 - 0.3f) - (0.12f * sin(((1.27627f * _e863) + _e645)))) - (0.1f * _e869));
let _e873 = (0.03f + (_e617 * 1.2f));
let _e876 = given.uKind[3i];
param_226 = _e876;
let _e877 = wpInk_f((&param_226));
let _e881 = given.uPhrase;
let _e896 = ((((((mix(_e774, ((_e774 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e701 * 1.8f))) + (_e701 * 0.03f)), vec3(((0.6f * clamp((_e780 * 1.4f), 0f, 1f)) * _e740))) * (((0.5f + (1.4f * _e787)) * (0.35f + (0.65f * clamp(((_e790 - -0.8f) * 5f), 0f, 1f)))) * (((1f + ((_e799 * _e766) * _e766)) + (2f * _e684)) + ((0.4f * exp(((-(_e769) * _e769) * 200f))) * sin((3.1415927f * _e579)))))) + ((((((_e567 * _e763) * _e763) * _e641) * 1.1f) * (1f + _e684)) * clamp(((_e822 - -0.8f) * 8.333334f), 0f, 1f))) + ((((_e567 * pow(clamp(dot(_e735, normalize((vec3<f32>(0.1577765f, 0.42057064f, 0.89360017f) - _e828))), 0f, 1f), 160f)) * ((0.03f + (0.5f * _e641)) + (0.7f * _e839))) * 0.7f) * _e847)) + (((((_e567 * _e839) * _e856) * _e648) * _e648) * 0.6f)) + ((((((_e877 * 0.5f) + vec3<f32>(0.1f, 0.25f, 0.35f)) * _e881) * exp(((-(_e871) * _e871) / (_e873 * _e873)))) * (0.5f + _e799)) * (0.3f + _e744))) + ((_e567 * _e718) * 0.5f));
phi_5868_ = _e896;
if _e562 {
param_227 = _e685;
let _e898 = p_11[2u];
param_228 = _e898;
param_229 = _e617;
let _e899 = m_1[3u];
param_230 = _e899;
let _e900 = wpGlow_f((&param_227), (&param_228), (&param_229), (&param_230));
let _e908 = given.uKind[4i];
phi_5868_ = mix(_e896, (((_e896 * vec3<f32>(0.05f, 0.065f, 0.1f)) + (_e900 * (0.7f + (0.6f * _e756)))) + (_e908 * (_e718 * 0.3f))), vec3(_e548));
}
let _e914 = phi_5868_;
phi_5867_ = _e914;
} else {
let _e915 = _e593.xz;
param_231 = (_e915 * vec2<f32>(60f, 48f));
param_232 = 3072f;
let _e917 = wpNoise_f((&param_231), (&param_232));
param_233 = (_e915 * vec2<f32>(5f, 4f));
param_234 = 256f;
let _e919 = wpNoise_f((&param_233), (&param_234));
param_235 = (_e915 * vec2<f32>(21f, 16f));
param_236 = 1024f;
let _e921 = wpNoise_f((&param_235), (&param_236));
let _e922 = p_11[2u];
let _e930 = p_11[2u];
let _e939 = (_e921 - 0.5f);
let _e944 = given.uOwn[3i];
let _e948 = -(_e944);
let _e951 = ((((((abs(((_e608 - (0.25f * sin((0.98175f * _e922)))) - 0.1f)) - 0.62f) - (0.14f * sin(((1.27627f * _e930) + 1f)))) - (0.16f * (_e919 - 0.5f))) - (0.05f * _e939)) - (2.2f * max(_e944, 0f))) + (2.6f * max(_e948, 0f)));
param_237 = 0.02f;
param_238 = -0.02f;
param_239 = _e951;
let _e952 = wpS_f((&param_237), (&param_238), (&param_239));
let _e953 = p_11[2u];
let _e957 = given.uTime;
let _e958 = (0.5f * _e957);
let _e964 = ((vec2<f32>(_e608, _e953) * vec2<f32>(16f, 5f)) + vec2<f32>(0f, (_e958 - (floor((_e958 / 320f)) * 320f))));
param_240 = _e964;
param_241 = 320f;
let _e965 = wpNoise_f((&param_240), (&param_241));
let _e966 = (_e964 * 2f);
param_242 = (_e966 + vec2<f32>(5f, 5f));
param_243 = 640f;
let _e968 = wpNoise_f((&param_242), (&param_243));
param_244 = (_e964 + vec2<f32>(31f, 31f));
param_245 = 320f;
let _e972 = wpNoise_f((&param_244), (&param_245));
param_246 = (_e966 + vec2<f32>(47f, 47f));
param_247 = 640f;
let _e974 = wpNoise_f((&param_246), (&param_247));
wv = (vec2<f32>((_e965 + (0.5f * _e968)), (_e972 + (0.5f * _e974))) - vec2<f32>(0.75f, 0.75f));
phi_5853_ = 0i;
loop {
let _e980 = phi_5853_;
param_248 = _e980;
let _e981 = wpDrip_f((&param_248));
d_2 = _e981;
let _e982 = wpZ;
let _e984 = d_2[1u];
param_249 = -0.8f;
param_250 = (_e982 + _e984);
let _e986 = wpMid_f((&param_249), (&param_250));
let _e988 = d_2[0u];
let _e990 = wpZ;
let _e991 = d_2[1u];
let _e994 = (_e915 - vec2<f32>((_e986 + _e988), (_e990 + _e991)));
let _e995 = length(_e994);
let _e997 = d_2[2u];
let _e1000 = clamp(((_e997 - 0.45f) * 1.8181818f), 0f, 1f);
let _e1002 = (_e995 - (0.7f * _e1000));
let _e1016 = given.uTexture;
let _e1019 = wv;
wv = (_e1019 + ((((((_e994 / vec2((_e995 + 0.001f))) * exp(((-(_e1002) * _e1002) * 900f))) * step(0.001f, _e1000)) * (1f - _e1000)) * _e1016) * 9f));
continue;
continuing {
let _e1021 = (_e980 + 1i);
phi_5853_ = _e1021;
break if !((_e1021 < 2i));
}
}
let _e1025 = cup[0u];
let _e1028 = cup[1u];
let _e1034 = (vec3<f32>(-(_e1025), 0.6f, -(_e1028)) + (vec3<f32>(_e939, 0f, (_e917 - 0.5f)) * 0.5f));
sn = _e1034;
let _e1037 = wv[0u];
let _e1040 = wv[1u];
let _e1043 = vec3(_e952);
let _e1045 = normalize(mix(normalize(_e1034), vec3<f32>((0.035f * _e1037), 1f, (0.05f * _e1040)), _e1043));
let _e1046 = (*rd_3);
r_2 = reflect(_e1046, _e1045);
let _e1049 = r_2[1u];
r_2[1u] = abs(_e1049);
phi_5855_ = 0i;
phi_5854_ = 0.06f;
loop {
let _e1052 = phi_5855_;
let _e1054 = phi_5854_;
let _e1055 = r_2;
param_251 = (_e593 + (_e1055 * _e1054));
let _e1058 = wpMap_f((&param_251));
let _e1059 = (_e1054 + _e1058);
local_9 = _e1059;
continue;
continuing {
let _e1060 = (_e1052 + 1i);
phi_5855_ = _e1060;
phi_5854_ = _e1059;
break if !((_e1060 < 7i));
}
}
let _e1063 = r_2;
let _e1065 = local_9;
let _e1067 = (_e593 + (_e1063 * _e1065));
q_3 = _e1067;
let _e1069 = q_3[2u];
let _e1070 = wpZ;
let _e1071 = (_e1069 - _e1070);
let _e1072 = (*rd_3);
let _e1079 = (0.1f + (0.9f * pow((1f - clamp(dot(_e1045, -(_e1072)), 0f, 1f)), 4f)));
param_252 = _e1067;
param_253 = 0f;
let _e1080 = wpThrough_f((&param_252), (&param_253));
let _e1082 = max((6f - _e1071), 0f);
param_254 = 5f;
param_255 = 10f;
param_256 = _e1071;
let _e1089 = wpS_f((&param_254), (&param_255), (&param_256));
let _e1091 = mix((_e1080 + ((_e567 * exp((_e1082 * -0.4f))) * 0.25f)), _e567, vec3(_e1089));
phi_5863_ = _e1091;
if _e562 {
let _e1092 = r_2;
param_257 = _e1092;
let _e1093 = wpNight_f((&param_257));
param_258 = _e1067;
let _e1102 = wpBed_f((&param_258));
param_259 = _e1102;
let _e1103 = q_3[2u];
param_260 = _e1103;
param_261 = 0.012f;
param_262 = 0.4f;
let _e1104 = wpGlow_f((&param_259), (&param_260), (&param_261), (&param_262));
phi_5863_ = ((mix(_e1091, (_e1093 * 0.6f), vec3((_e548 * step(8f, _e1071)))) * (1f - (0.9f * _e548))) + ((_e1104 * _e548) * step(_e1071, 8f)));
}
let _e1110 = phi_5863_;
let _e1113 = (_e567 * _e641);
param_263 = 0.12f;
param_264 = 0f;
param_265 = _e951;
let _e1124 = wpS_f((&param_263), (&param_264), (&param_265));
let _e1128 = (((vec3<f32>(0.012f, 0.015f, 0.018f) * (0.4f + _e917)) + (((vec3<f32>(0.01f, 0.03f, 0.05f) + (_e1113 * 0.07f)) * clamp(dot(_e1045, vec3<f32>(0.1576765f, 0.42047065f, 0.89350015f)), 0f, 1f)) * (0.4f + (0.6f * _e921)))) + ((_e1110 * _e1079) * (0.12f + (0.6f * _e1124))));
phi_5864_ = _e1128;
if (_e944 < 0f) {
param_266 = ((_e915 * vec2<f32>(2.5f, 1.5f)) + vec2<f32>(3f, 3f));
param_267 = 96f;
let _e1132 = wpNoise_f((&param_266), (&param_267));
param_268 = (_e593 + vec3<f32>(0f, 0.7f, 0f));
param_269 = 0f;
let _e1135 = wpThrough_f((&param_268), (&param_269));
let _e1148 = sn[0u];
let _e1151 = sn[2u];
phi_5864_ = mix(_e1128, (((((_e1113 * 0.5f) + (_e1135 * 0.45f)) + (_e567 * 0.26f)) * (((0.72f + (0.35f * _e1132)) + (0.12f * _e921)) + (0.1f * _e917))) * mix(0.75f, 1f, clamp(dot(normalize(vec3<f32>((_e1148 * 0.12f), 1f, (_e1151 * 0.12f))), vec3<f32>(0.1576765f, 0.42047065f, 0.89350015f)), 0f, 1f))), vec3(_e948));
}
let _e1162 = phi_5864_;
phi_5867_ = (((mix(_e1162, ((_e1110 * (0.3f + (0.7f * _e1079))) + vec3<f32>(0f, 0.015f, 0.025f)), _e1043) * (0.3f + (0.7f * clamp((_e609 * 5.5555553f), 0f, 1f)))) * (1f + (1.5f * _e684))) + ((_e567 * _e718) * (0.15f + (0.3f * _e952))));
}
let _e1182 = phi_5867_;
if (_e551 == 0f) {
phi_5872_ = (_e567 * vec3<f32>(0.36f, 0.6f, 0.78f));
} else {
if _e552 {
let _e1186 = wpRock;
let _e1187 = wpRock;
phi_5871_ = (_e1186 * _e1187);
} else {
phi_5871_ = vec3<f32>(0.75f, 0.78f, 0.8f);
}
let _e1190 = phi_5871_;
phi_5872_ = mix((_e567 * vec3<f32>(0.36f, 0.6f, 0.78f)), (_e567 * _e1190), vec3(abs(_e551)));
}
let _e1196 = phi_5872_;
let _e1197 = max(_e601, 0f);
let _e1201 = given.uSpace;
phi_5873_ = mix(_e1182, _e1196, vec3((1f - exp(((-(_e1197) * _e1197) * (0.003f + (0.005f * _e1201)))))));
}
let _e1210 = phi_5873_;
let _e1211 = (*ro_2);
param_270 = _e1211;
let _e1212 = (*rd_3);
param_271 = _e1212;
param_272 = _e586;
param_273 = vec3<f32>(-0.2844273f, 0.9480909f, 0.14221364f);
param_274 = 0.13f;
let _e1213 = wpShaft_f((&param_270), (&param_271), (&param_272), (&param_273), (&param_274), (&param_275), (&param_276));
let _e1214 = param_275;
let _e1215 = param_276;
param_277 = (_e1214 - 0.5f);
param_278 = (_e1214 + 0.1f);
let _e1218 = (*t_1);
param_279 = _e1218;
let _e1219 = wpS_f((&param_277), (&param_278), (&param_279));
param_280 = 1.8f;
param_281 = 0.7f;
param_282 = _e1215;
let _e1220 = wpS_f((&param_280), (&param_281), (&param_282));
let _e1225 = given.uHits;
let _e1229 = given.uCue;
let _e1233 = (*sp_1);
let _e1236 = given.uTime;
let _e1237 = (0.2f * _e1236);
param_283 = ((_e1233 * 14f) + vec2<f32>(0f, (_e1237 - (floor((_e1237 / 4096f)) * 4096f))));
param_284 = 4096f;
let _e1244 = wpNoise_f((&param_283), (&param_284));
phi_5880_ = (_e1210 + (((vec3<f32>(0.7f, 0.92f, 1f) * (_e1213 * (_e1219 * _e1220))) * ((0.02f + (0.6f * _e1225)) + (0.2f * _e1229))) * (0.7f + (0.6f * _e1244))));
phi_5875_ = 0i;
loop {
let _e1250 = phi_5880_;
let _e1252 = phi_5875_;
param_285 = _e1252;
let _e1253 = wpDrip_f((&param_285));
d_3 = _e1253;
let _e1255 = d_3[2u];
let _e1257 = min((_e1255 * 2.2222223f), 1f);
let _e1261 = wpZ;
let _e1263 = d_3[1u];
param_286 = -0.8f;
param_287 = (_e1261 + _e1263);
let _e1265 = wpMid_f((&param_286), (&param_287));
let _e1267 = d_3[0u];
let _e1269 = wpZ;
let _e1270 = d_3[1u];
let _e1273 = (*ro_2);
param_288 = _e1273;
let _e1274 = (*rd_3);
param_289 = _e1274;
param_290 = vec3<f32>((_e1265 + _e1267), -0.8f, (_e1269 + _e1270));
param_291 = vec3<f32>(0f, 1f, 0f);
param_292 = 0.01f;
let _e1275 = wpShaft_f((&param_288), (&param_289), (&param_290), (&param_291), (&param_292), (&param_293), (&param_294));
let _e1276 = param_293;
let _e1277 = param_294;
let _e1278 = (_e1277 - (1.3f - ((1.3f * _e1257) * _e1257)));
param_295 = 0f;
param_296 = 0.08f;
param_297 = _e1257;
let _e1287 = wpS_f((&param_295), (&param_296), (&param_297));
let _e1289 = (*t_1);
let _e1293 = given.uTexture;
let _e1295 = (_e1250 + ((((((_e567 * _e1275) * exp(((_e1278 * -12f) * (_e1278 * 12f)))) * step(_e1257, 0.999f)) * _e1287) * step(_e1276, _e1289)) * _e1293));
local_10 = _e1295;
continue;
continuing {
let _e1296 = (_e1252 + 1i);
phi_5880_ = _e1295;
phi_5875_ = _e1296;
break if !((_e1296 < 2i));
}
}
let _e1300 = given.uTone;
let _e1304 = given.uLevel;
let _e1308 = local_10;
return (_e1308 * ((0.8f + (0.3f * _e1300)) + (0.2f * _e1304)));
}
fn render_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var a_3: vec3<f32>;
var b_2: vec3<f32>;
var ro_3: vec3<f32>;
var param_298: f32;
var param_299: f32;
var at: vec3<f32>;
var param_300: f32;
var param_301: f32;
var rd_4: vec3<f32>;
var q_4: vec3<f32>;
var param_302: vec3<f32>;
var param_303: vec3<f32>;
var param_304: vec3<f32>;
var param_305: f32;
var param_306: bool;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: vec3<f32>;
var param_310: vec3<f32>;
var param_311: f32;
var param_312: bool;
var param_313: vec2<f32>;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: vec3<f32>;
var param_317: vec3<f32>;
var phi_5881_: f32;
var phi_5882_: f32;
var phi_5883_: f32;
var phi_4876_: bool;
var phi_4935_: bool;
var phi_5898_: i32;
var phi_5890_: f32;
var phi_5888_: f32;
var phi_5886_: f32;
var phi_5884_: f32;
var phi_5921_: f32;
var phi_5925_: f32;
var phi_5914_: f32;
var phi_5941_: f32;
var phi_5938_: f32;
var phi_5924_: f32;
var phi_5913_: f32;
var phi_4998_: bool;
var phi_4999_: bool;
var phi_5920_: f32;
var phi_5911_: f32;
var phi_5903_: bool;
var phi_5902_: f32;
var phi_5917_: vec3<f32>;
var phi_5057_: bool;
var phi_5929_: vec3<f32>;
var phi_5928_: vec3<f32>;
var phi_5930_: vec3<f32>;
var phi_5936_: vec3<f32>;
let _e447 = given.uVar;
wpIce = (_e447 > 0.5f);
let _e451 = given.uOwn[6i];
if (_e451 > 0f) {
phi_5881_ = (1f - (0.3f * _e451));
} else {
phi_5881_ = (1f + (0.94f * _e451));
}
let _e458 = phi_5881_;
wpBends = _e458;
let _e461 = given.uOwn[0i];
if (_e461 > 0f) {
let _e463 = wpIce;
phi_5882_ = select(1.5f, 0.5f, _e463);
} else {
phi_5882_ = 0.6f;
}
let _e466 = phi_5882_;
wpSlow = (1f / (1f + (_e466 * abs(_e461))));
wpRock2_ = vec3<f32>(0.95f, 0.64f, 0.41f);
wpRock = vec3<f32>(0.95f, 0.64f, 0.41f);
let _e473 = given.uOwn[4i];
let _e474 = (_e473 > 0f);
if _e474 {
let _e477 = given.uKind[0i];
a_3 = _e477;
let _e480 = given.uKind[3i];
b_2 = _e480;
let _e481 = wpRock;
let _e483 = a_3[0u];
let _e485 = a_3[1u];
let _e487 = a_3[2u];
let _e495 = vec3(_e473);
wpRock = mix(_e481, (clamp((_e477 / vec3(max(max(_e483, max(_e485, _e487)), 0.1f))), vec3<f32>(0.22f, 0.22f, 0.22f), vec3<f32>(1f, 1f, 1f)) * 0.96f), _e495);
let _e497 = wpRock2_;
let _e499 = b_2[0u];
let _e501 = b_2[1u];
let _e503 = b_2[2u];
wpRock2_ = mix(_e497, (clamp((_e480 / vec3(max(max(_e499, max(_e501, _e503)), 0.1f))), vec3<f32>(0.22f, 0.22f, 0.22f), vec3<f32>(1f, 1f, 1f)) * 0.96f), _e495);
}
if (_e473 < 0f) {
let _e513 = wpRock;
let _e515 = vec3(-(_e473));
wpRock = mix(_e513, vec3<f32>(0.92f, 0.9f, 0.87f), _e515);
let _e517 = wpRock2_;
wpRock2_ = mix(_e517, vec3<f32>(0.8f, 0.8f, 0.81f), _e515);
}
let _e520 = given.uTime;
let _e526 = given.uDrone;
let _e530 = given.uSpace;
wpGap = (((0.34f + (0.02f * sin((_e520 * 0.11f)))) + (0.06f * _e526)) + (0.04f * _e530));
let _e535 = given.uOwn[1i];
if (_e535 != 0f) {
if (_e535 > 0f) {
let _e538 = wpIce;
phi_5883_ = (_e535 * select(1.2f, 1f, _e538));
} else {
let _e541 = wpIce;
phi_5883_ = (_e535 * select(0.27f, 0.75f, _e541));
}
let _e545 = phi_5883_;
let _e546 = wpGap;
wpGap = (_e546 + _e545);
}
let _e549 = given.uTravel;
let _e550 = (_e549 * 0.05f);
wpZ = (_e550 - (floor((_e550 / 64f)) * 64f));
let _e555 = wpZ;
let _e556 = (_e555 + 2.2f);
param_298 = 0f;
let _e557 = wpZ;
param_299 = _e557;
let _e558 = wpMid_f((&param_298), (&param_299));
let _e559 = wpIce;
let _e561 = wpZ;
ro_3 = vec3<f32>(_e558, select(0f, -0.2f, _e559), _e561);
param_300 = 0.4f;
param_301 = _e556;
let _e563 = wpMid_f((&param_300), (&param_301));
let _e564 = wpIce;
let _e567 = wpIce;
at = vec3<f32>((_e563 + select(0f, 0.35f, _e564)), select(0.66f, 0.1f, _e567), _e556);
let _e572 = given.uOwn[7i];
if (_e572 > 0f) {
let _e574 = wpIce;
let _e578 = at[1u];
at[1u] = (_e578 + (_e572 * select(2.6f, 1.1f, _e574)));
}
let _e582 = given.uOwn[3i];
let _e585 = wpIce;
let _e589 = at[1u];
at[1u] = (_e589 - ((0.6f * abs(_e582)) * select(1f, 0.3f, _e585)));
if (_e572 < 0f) {
let _e593 = ro_3[1u];
let _e594 = -(_e572);
ro_3[1u] = mix(_e593, -0.64f, _e594);
let _e596 = at[1u];
let _e597 = wpIce;
at[1u] = mix(_e596, select(-0.35f, -0.45f, _e597), _e594);
}
let _e600 = wpIce;
phi_4876_ = _e600;
if _e600 {
phi_4876_ = (_e535 < 0f);
}
let _e603 = phi_4876_;
if _e603 {
let _e606 = ro_3[1u];
ro_3[1u] = (_e606 + (0.2f * _e535));
}
let _e608 = at;
let _e609 = ro_3;
let _e611 = normalize((_e608 - _e609));
let _e613 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e611));
let _e615 = wpIce;
let _e619 = (*p_12)[0u];
let _e623 = (*p_12)[1u];
let _e626 = normalize((((_e611 * select(0.7f, 0.8f, _e615)) + (_e613 * _e619)) + (cross(_e611, _e613) * _e623)));
rd_4 = _e626;
let _e629 = given.uRes[1u];
let _e630 = (1f / _e629);
let _e631 = wpIce;
phi_4935_ = _e631;
if !(_e631) {
phi_4935_ = (_e461 <= 0f);
}
let _e635 = phi_4935_;
phi_5898_ = 0i;
phi_5890_ = 0f;
phi_5888_ = 9f;
phi_5886_ = 9f;
phi_5884_ = 0.05f;
phi_5921_ = 0f;
loop {
let _e638 = phi_5898_;
let _e640 = phi_5890_;
let _e642 = phi_5888_;
let _e644 = phi_5886_;
let _e646 = phi_5884_;
let _e648 = phi_5921_;
let _e649 = ro_3;
let _e651 = (_e649 + (_e626 * _e646));
q_4 = _e651;
param_302 = _e651;
let _e652 = wpMap_f((&param_302));
if (_e652 < (0.0012f * _e646)) {
phi_5920_ = _e648;
phi_5911_ = _e642;
phi_5903_ = false;
phi_5902_ = _e646;
break;
}
let _e655 = (_e652 / _e646);
let _e656 = wpIce;
phi_5941_ = _e640;
phi_5938_ = _e644;
phi_5924_ = _e648;
phi_5913_ = _e642;
if !(_e656) {
phi_5925_ = _e648;
phi_5914_ = _e642;
if ((_e655 > _e644) && (_e644 < _e642)) {
phi_5925_ = _e640;
phi_5914_ = _e644;
}
let _e662 = phi_5925_;
let _e664 = phi_5914_;
phi_5941_ = _e646;
phi_5938_ = _e655;
phi_5924_ = _e662;
phi_5913_ = _e664;
}
let _e666 = phi_5941_;
let _e668 = phi_5938_;
let _e670 = phi_5924_;
let _e672 = phi_5913_;
let _e673 = (_e646 + _e652);
let _e675 = q_4[1u];
let _e676 = (_e675 > 3.4f);
phi_4999_ = _e676;
if _e676 {
let _e677 = wpIce;
let _e678 = !(_e677);
phi_4998_ = _e678;
if !(_e678) {
let _e682 = given.uOwn[2i];
phi_4998_ = (_e682 < 0f);
}
let _e685 = phi_4998_;
phi_4999_ = _e685;
}
let _e687 = phi_4999_;
if (_e687 || (_e673 > 13f)) {
phi_5920_ = _e670;
phi_5911_ = _e672;
phi_5903_ = true;
phi_5902_ = _e673;
break;
}
continue;
continuing {
let _e690 = (_e638 + 1i);
phi_5898_ = _e690;
phi_5890_ = _e666;
phi_5888_ = _e672;
phi_5886_ = _e668;
phi_5884_ = _e673;
phi_5921_ = _e670;
phi_5920_ = _e670;
phi_5911_ = _e672;
phi_5903_ = false;
phi_5902_ = _e673;
break if !((_e690 < select(100i, 52i, _e635)));
}
}
let _e694 = phi_5920_;
let _e696 = phi_5911_;
let _e698 = phi_5903_;
let _e700 = phi_5902_;
let _e701 = wpIce;
if _e701 {
let _e702 = ro_3;
param_303 = _e702;
param_304 = _e626;
param_305 = _e700;
param_306 = _e698;
let _e703 = (*p_12);
param_307 = _e703;
param_308 = _e630;
let _e704 = wpHall_f((&param_303), (&param_304), (&param_305), (&param_306), (&param_307), (&param_308));
phi_5917_ = _e704;
} else {
let _e705 = ro_3;
param_309 = _e705;
param_310 = _e626;
param_311 = _e700;
param_312 = _e698;
let _e706 = (*p_12);
param_313 = _e706;
param_314 = _e630;
let _e707 = wpSlot_f((&param_309), (&param_310), (&param_311), (&param_312), (&param_313), (&param_314));
phi_5917_ = _e707;
}
let _e709 = phi_5917_;
let _e714 = (1f - clamp(((_e696 - 0.0012f) / (0.9f / _e629)), 0f, 1f));
let _e715 = (_e714 > 0f);
phi_5057_ = _e715;
if _e715 {
let _e718 = given.uOwn[5i];
phi_5057_ = (_e718 > 0f);
}
let _e721 = phi_5057_;
if _e721 {
let _e722 = ro_3;
param_315 = (_e722 + (_e626 * _e694));
let _e725 = wpEdge_f((&param_315));
let _e728 = given.uOwn[5i];
phi_5928_ = mix(_e709, mix(_e725, vec3<f32>(0.012f, 0.012f, 0.02f), vec3(_e728)), vec3((_e714 * 0.75f)));
} else {
phi_5929_ = _e709;
if _e715 {
let _e734 = ro_3;
param_316 = (_e734 + (_e626 * _e694));
let _e737 = wpEdge_f((&param_316));
phi_5929_ = mix(_e709, _e737, vec3((_e714 * 0.75f)));
}
let _e742 = phi_5929_;
phi_5928_ = _e742;
}
let _e744 = phi_5928_;
let _e747 = given.uOwn[5i];
phi_5936_ = _e744;
if (_e747 < 0f) {
let _e749 = wpIce;
let _e751 = select(vec3<f32>(0.95f, 0.9f, 0.84f), vec3<f32>(0.8f, 0.92f, 1f), vec3(_e749));
phi_5930_ = _e751;
if _e474 {
let _e754 = given.uKind[1i];
phi_5930_ = mix(_e751, (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e754 * 0.7f)), vec3(_e473));
}
let _e760 = phi_5930_;
let _e762 = rd_4[1u];
let _e769 = given.uLevel;
let _e773 = given.uHits;
let _e775 = (*p_12)[0u];
let _e776 = (*p_12)[1u];
let _e780 = (*p_12)[0u];
let _e781 = (*p_12)[1u];
let _e789 = given.uCue;
let _e794 = min(_e700, 13f);
phi_5936_ = mix(_e744, ((_e760 * (0.75f + (0.35f * clamp((0.5f + _e762), 0f, 1f)))) * (((0.9f + (0.2f * _e769)) + ((0.55f * _e773) * exp(((-12f * (_e775 + (0.1f * _e776))) * (_e780 + (0.1f * _e781)))))) + (0.3f * _e789))), vec3((1f - exp((((_e747 * 0.085f) * _e794) * _e794)))));
}
let _e802 = phi_5936_;
let _e804 = wpIce;
param_317 = (pow(max(_e802, vec3<f32>(0f, 0f, 0f)), vec3(select(1.25f, 1.4f, _e804))) * 1.2f);
let _e809 = screenOf_f((&param_317));
return _e809;
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e420 = (*a_4);
let _e421 = cos(_e420);
let _e422 = (*a_4);
let _e423 = sin(_e422);
return mat2x2<f32>(vec2<f32>(_e421, -(_e423)), vec2<f32>(_e423, _e421));
}
fn worldStand_f(p_13: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_318: f32;
var phi_5943_: f32;
let _e423 = given.uStand[0u];
param_318 = _e423;
let _e424 = rot_f((&param_318));
let _e425 = (*p_13);
(*p_13) = (_e424 * _e425);
let _e429 = given.uBend[0u];
if (_e429 > 1.5f) {
let _e431 = (6.2831855f / _e429);
let _e432 = (*p_13);
let _e433 = length(_e432);
if (_e433 > 0.00001f) {
let _e436 = (*p_13)[1u];
let _e438 = (*p_13)[0u];
phi_5943_ = atan2(_e436, _e438);
} else {
phi_5943_ = 0f;
}
let _e441 = phi_5943_;
let _e448 = abs(((_e441 - (floor((_e441 / _e431)) * _e431)) - (3.1415927f / _e429)));
(*p_13) = (vec2<f32>(cos(_e448), sin(_e448)) * _e433);
}
let _e455 = given.uBend[1u];
let _e457 = (*p_13);
let _e458 = (*p_13);
let _e463 = (*p_13);
(*p_13) = (_e463 * max(0.2f, (1f + ((0.55f * _e455) * dot(_e457, _e458)))));
let _e467 = given.uBend[2u];
let _e470 = (*p_13)[1u];
let _e473 = given.uTime;
let _e477 = (*p_13)[1u];
let _e485 = (*p_13)[0u];
let _e490 = (*p_13)[0u];
let _e499 = (*p_13);
(*p_13) = (_e499 + (vec2<f32>((sin(((_e470 * 9f) + (_e473 * 0.53f))) + (0.6f * sin(((_e477 * 21f) - (_e473 * 0.71f))))), (sin(((_e485 * 8f) - (_e473 * 0.47f))) + (0.6f * sin(((_e490 * 19f) + (_e473 * 0.67f)))))) * (0.02f * _e467)));
let _e501 = (*p_13);
let _e504 = given.uStand[3u];
let _e508 = given.uStand;
return ((_e501 / vec2(_e504)) + _e508.yz);
}
fn main_1() {
var param_319: vec2<f32>;
var param_320: vec2<f32>;
var param_321: vec3<f32>;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
var param_324: f32;
var param_325: vec3<f32>;
var param_326: vec2<f32>;
var phi_5770_: vec2<f32>;
var phi_5771_: vec3<f32>;
let _e428 = gl_FragCoord_1[0u];
let _e431 = given.uRes[1u];
let _e433 = gl_FragCoord_1[1u];
let _e435 = gl_FragCoord_1;
let _e440 = vec4<f32>(_e428, (_e431 - _e433), _e435.z, _e435.w).xy;
let _e442 = given.uRes;
let _e446 = ((_e440 - (_e442 * 0.5f)) / vec2(_e431));
let _e448 = given.uSize;
let _e451 = (_e446 / vec2((0.5f + _e448)));
let _e453 = given.uWorld;
let _e454 = (_e453 > 0.5f);
phi_5770_ = _e451;
if _e454 {
param_319 = _e451;
let _e455 = worldStand_f((&param_319));
phi_5770_ = _e455;
}
let _e457 = phi_5770_;
param_320 = _e457;
let _e458 = render_f((&param_320));
let _e459 = max(_e458, vec3<f32>(0f, 0f, 0f));
phi_5771_ = _e459;
if _e454 {
param_321 = _e459;
param_322 = _e446;
let _e460 = worldColour_f((&param_321), (&param_322));
phi_5771_ = _e460;
}
let _e462 = phi_5771_;
param_323 = _e462;
let _e464 = given.uHue;
param_324 = _e464;
let _e465 = hueShift_f((&param_323), (&param_324));
param_325 = _e465;
let _e466 = grade_f((&param_325));
let _e468 = given.uTime;
param_326 = (_e440 + vec2((fract(_e468) * 91.7f)));
let _e473 = hash21_f((&param_326));
let _e478 = clamp((_e466 + vec3(((_e473 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e478.x, _e478.y, _e478.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
