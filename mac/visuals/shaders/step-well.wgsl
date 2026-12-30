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
var<private> swAmb: vec3<f32>;
var<private> swH: f32;
var<private> swS: f32;
var<private> swQ: i32;
var<private> swT: f32;
var<private> swAx: i32;
var<private> swSg: f32;
var<private> swC: f32;
var<private> swP: f32;
var<private> swG: f32;
var<private> swF: f32;
var<private> swK: f32;
var<private> swB: bool;
var<private> swL: vec3<f32>;
var<private> swHz: vec3<f32>;
var<private> swNgt: f32;
var<private> swOk: f32;
var<private> swPx: f32;
var<private> swRaw: vec3<f32>;
var<private> swSun: vec3<f32>;
var<private> swN: f32;
var<private> swY: f32;
var<private> swBnc: vec3<f32>;
var<private> swGlo: vec3<f32>;
var<private> swHf: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e422 = (*p);
(*p) = fract((_e422 * vec2<f32>(105.354f, 406.228f)));
let _e425 = (*p);
let _e426 = (*p);
let _e429 = (*p);
(*p) = (_e429 + vec2(dot(_e425, (_e426 + vec2<f32>(47.04f, 47.04f)))));
let _e433 = (*p)[0u];
let _e435 = (*p)[1u];
return fract((_e433 * _e435));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = (*c);
let _e430 = (*c)[2u];
let _e434 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e422.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e434)) * _e430);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e424 = (*c_1);
let _e429 = (*c_1);
let _e435 = (*c_1)[2u];
let _e437 = (*c_1)[1u];
let _e440 = mix(vec4<f32>(_e424.z, _e424.y, -1f, 0.6666667f), vec4<f32>(_e429.y, _e429.z, 0f, -0.33333334f), vec4(step(_e435, _e437)));
q = _e440;
let _e443 = (*c_1)[0u];
let _e448 = (*c_1)[0u];
let _e453 = q[0u];
let _e454 = (*c_1)[0u];
r = mix(vec4<f32>(_e440.x, _e440.y, _e440.w, _e443), vec4<f32>(_e448, _e440.y, _e440.z, _e440.x), vec4(step(_e453, _e454)));
let _e459 = r[0u];
let _e461 = r[3u];
let _e463 = r[1u];
let _e465 = (_e459 - min(_e461, _e463));
let _e467 = r[2u];
let _e468 = r[3u];
let _e469 = r[1u];
let _e476 = r[0u];
let _e479 = r[0u];
return vec3<f32>(abs((_e467 + ((_e468 - _e469) / ((6f * _e465) + 0.000001f)))), (_e465 / (_e476 + 0.000001f)), _e479);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5434_: bool;
let _e426 = given.uCalm;
let _e427 = (_e426 <= 0f);
phi_5434_ = _e427;
if _e427 {
let _e429 = given.uPull;
phi_5434_ = (_e429 <= 0f);
}
let _e432 = phi_5434_;
if _e432 {
let _e433 = (*c_2);
return _e433;
}
let _e434 = (*c_2);
param = _e434;
let _e435 = gradeToHsv_f((&param));
h = _e435;
let _e437 = given.uArcMid;
let _e439 = given.uArcWide;
let _e441 = h[0u];
let _e449 = h[1u];
let _e452 = h[2u];
param_1 = vec3<f32>(fract((_e437 + (_e439 * sin((6.2831855f * (_e441 - 0.32f)))))), (_e449 * 0.9f), _e452);
let _e454 = gradeToRgb_f((&param_1));
let _e455 = (*c_2);
let _e457 = given.uPull;
(*c_2) = mix(_e455, _e454, vec3(_e457));
let _e460 = (*c_2);
let _e462 = (*c_2);
(*c_2) = mix(_e462, vec3(dot(_e460, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e426));
let _e466 = min(_e426, 0.5f);
let _e467 = (*c_2);
return ((_e467 * (1f - (0.2f * _e466))) + vec3((0.024f * _e466)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e423 = (*turn);
let _e424 = (_e423 * 6.2831855f);
let _e425 = cos(_e424);
let _e426 = (*c_3);
let _e428 = (*c_3);
let _e433 = (*c_3);
return (((_e426 * _e425) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e428) * sin(_e424))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e433)) * (1f - _e425)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e422 = (*c_4);
return dot(_e422, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6301_: f32;
var phi_6302_: vec3<f32>;
var phi_6303_: f32;
let _e426 = (*c_5);
let _e430 = given.uTouch[0u];
(*c_5) = (min(_e426, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e430)));
let _e434 = (*c_5);
let _e437 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e434, vec3((1f + (select(1.1f, 0.7f, (_e437 < 0f)) * _e437)))), vec3<f32>(0f, 0f, 0f));
let _e445 = (*c_5);
param_2 = _e445;
let _e446 = worldLight_f((&param_2));
let _e449 = given.uTouch[3u];
phi_6301_ = _e446;
if (_e449 > 0f) {
let _e451 = (*c_5);
(*c_5) = max((_e451 + vec3((_e449 * (1f - (2f * min(_e446, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e459 = (*c_5);
param_3 = _e459;
let _e460 = worldLight_f((&param_3));
phi_6301_ = _e460;
}
let _e462 = phi_6301_;
let _e464 = given.uToned;
if (_e464 > 0f) {
let _e466 = clamp(_e462, 0f, 1f);
if (_e466 < 0.5f) {
let _e470 = given.uTones[0i];
let _e473 = given.uTones[1i];
phi_6302_ = mix(_e470, _e473, vec3(smoothstep(0f, 0.5f, _e466)));
} else {
let _e479 = given.uTones[1i];
let _e482 = given.uTones[2i];
phi_6302_ = mix(_e479, _e482, vec3(smoothstep(0.5f, 1f, _e466)));
}
let _e487 = phi_6302_;
let _e488 = (*c_5);
(*c_5) = mix(_e488, _e487, vec3(_e464));
}
let _e491 = (*c_5);
param_4 = _e491;
let _e492 = worldLight_f((&param_4));
let _e494 = (*c_5);
let _e497 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e492), _e494, vec3((1f + (select(1.2f, 1f, (_e497 < 0f)) * _e497)))), vec3<f32>(0f, 0f, 0f));
let _e507 = given.uMist[3u];
if (_e507 > 0f) {
let _e510 = (*p_1)[1u];
let _e512 = clamp((0.5f + _e510), 0f, 1f);
let _e514 = given.uMistFrom;
if (_e514 < 0f) {
phi_6303_ = mix(1f, (1f - _e512), -(_e514));
} else {
phi_6303_ = mix(1f, _e512, _e514);
}
let _e521 = phi_6303_;
let _e522 = (*c_5);
let _e524 = given.uMist;
(*c_5) = mix(_e522, _e524.xyz, vec3(clamp((_e507 * mix(1f, (1.4f * _e521), abs(_e514))), 0f, 1f)));
}
let _e533 = (*c_5);
let _e535 = given.uEdge;
let _e536 = (*p_1);
return (_e533 * (1f - (_e535 * smoothstep(0.3f, 1.05f, length((_e536 * vec2<f32>(0.8f, 1.1f)))))));
}
fn swKd_f(i: ptr<function, i32>) -> f32 {
var phi_5608_: f32;
var phi_5609_: f32;
var phi_5610_: f32;
var phi_5611_: f32;
let _e422 = (*i);
if (_e422 == 0i) {
let _e425 = given.uDrone;
phi_5611_ = _e425;
} else {
let _e426 = (*i);
if (_e426 == 1i) {
let _e429 = given.uPad;
phi_5610_ = _e429;
} else {
let _e430 = (*i);
if (_e430 == 2i) {
let _e433 = given.uTexture;
phi_5609_ = _e433;
} else {
let _e434 = (*i);
if (_e434 == 3i) {
let _e437 = given.uPhrase;
phi_5608_ = _e437;
} else {
let _e439 = given.uHits;
phi_5608_ = _e439;
}
let _e441 = phi_5608_;
phi_5609_ = _e441;
}
let _e443 = phi_5609_;
phi_5610_ = _e443;
}
let _e445 = phi_5610_;
phi_5611_ = _e445;
}
let _e447 = phi_5611_;
return _e447;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e427 = (*p_2);
let _e428 = floor(_e427);
let _e429 = (*p_2);
let _e430 = fract(_e429);
f = ((_e430 * _e430) * (vec2<f32>(3f, 3f) - (_e430 * 2f)));
param_5 = _e428;
let _e435 = hash21_f((&param_5));
param_6 = (_e428 + vec2<f32>(1f, 0f));
let _e437 = hash21_f((&param_6));
let _e439 = f[0u];
param_7 = (_e428 + vec2<f32>(0f, 1f));
let _e442 = hash21_f((&param_7));
param_8 = (_e428 + vec2<f32>(1f, 1f));
let _e444 = hash21_f((&param_8));
let _e445 = f[0u];
let _e448 = f[1u];
return mix(mix(_e435, _e437, _e439), mix(_e442, _e444, _e445), _e448);
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = (*light);
(*light) = max(_e422, vec3<f32>(0f, 0f, 0f));
let _e424 = (*light);
let _e425 = (*light);
let _e429 = (*light);
(*light) = ((_e424 * (vec3<f32>(1f, 1f, 1f) + (_e425 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e429));
let _e432 = (*light);
return pow(_e432, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn swCool_f(a: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = (*a);
let _e423 = (*a);
let _e427 = swAmb;
return (mix(_e422, vec3(dot(_e423, vec3<f32>(0.333f, 0.333f, 0.333f))), vec3<f32>(0.42f, 0.42f, 0.42f)) * _e427);
}
fn swIn_f(px: ptr<function, f32>, d: ptr<function, f32>) -> f32 {
let _e423 = (*d);
let _e425 = (*px);
return clamp((0.5f - ((0.5f * _e423) / _e425)), 0f, 1f);
}
fn swD_f(x: ptr<function, f32>) -> f32 {
let _e422 = (*x);
(*x) = (1f / (1f + (_e422 * 0.5f)));
let _e426 = (*x);
let _e427 = (*x);
let _e429 = (*x);
return ((_e426 * _e427) * _e429);
}
fn swV_f(x_1: ptr<function, f32>) -> f32 {
let _e422 = (*x_1);
(*x_1) = ((abs((fract(_e422) - 0.5f)) * 4f) - 1f);
let _e428 = (*x_1);
let _e429 = (*x_1);
let _e431 = (*x_1);
return (_e428 * (1.5f - ((0.5f * _e429) * _e431)));
}
fn swNet_f(w: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
let _e429 = (*w);
let _e432 = (*w)[1u];
let _e435 = given.uTime;
param_9 = ((_e432 * 0.33f) + (_e435 * 0.11f));
let _e438 = swV_f((&param_9));
let _e440 = (*w)[0u];
param_10 = ((_e440 * 0.38f) - (_e435 * 0.1f));
let _e444 = swV_f((&param_10));
q_1 = ((_e429 * 0.52f) + (vec2<f32>(_e438, _e444) * 0.11f));
let _e449 = q_1[0u];
let _e451 = q_1[1u];
param_11 = (_e451 * 1.3f);
let _e453 = swV_f((&param_11));
param_12 = (_e449 + (0.1f * _e453));
let _e456 = swV_f((&param_12));
let _e457 = q_1[1u];
let _e459 = q_1[0u];
param_13 = (_e459 * 1.7f);
let _e461 = swV_f((&param_13));
param_14 = ((_e457 * 1.1f) - (0.08f * _e461));
let _e464 = swV_f((&param_14));
let _e468 = (1f - (abs((_e456 + _e464)) * 0.5f));
return (((_e468 * _e468) * _e468) * _e468);
}
fn swRim_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var l: vec2<f32>;
var q_2: vec2<f32>;
var a_1: vec2<f32>;
var phi_5716_: f32;
var phi_5717_: f32;
let _e425 = swL;
let _e428 = swL[1u];
let _e430 = (_e425.xz / vec2(_e428));
l = _e430;
let _e431 = (*p_3);
let _e434 = (*p_3)[1u];
let _e436 = (_e431.xz - (_e430 * _e434));
q_2 = _e436;
a_1 = abs(_e436);
let _e439 = a_1[0u];
let _e441 = a_1[1u];
if (_e439 > _e441) {
let _e444 = q_2[1u];
phi_5716_ = _e444;
} else {
let _e446 = q_2[0u];
phi_5716_ = _e446;
}
let _e448 = phi_5716_;
let _e449 = a_1[0u];
let _e450 = a_1[1u];
if (_e449 > _e450) {
let _e453 = l[0u];
phi_5717_ = abs(_e453);
} else {
let _e456 = l[1u];
phi_5717_ = abs(_e456);
}
let _e459 = phi_5717_;
let _e460 = swP;
let _e461 = swP;
let _e468 = swF;
let _e473 = swH;
let _e476 = swS;
let _e479 = a_1[0u];
let _e480 = a_1[1u];
return smoothstep(-0.12f, 0.12f, (((_e476 + 0.4f) - ((max((1f - (abs((_e448 - (_e460 * floor(((_e448 / _e461) + 0.5f))))) / (_e468 + 0.1f))), 0f) * _e473) * _e459)) - max(_e479, _e480)));
}
fn swGal_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, yb: ptr<function, f32>) -> vec3<f32> {
var p_4: vec3<f32>;
var L: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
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
var param_30: vec3<f32>;
var c_6: vec2<f32>;
var param_31: i32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var s: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: vec3<f32>;
var nq: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec3<f32>;
var param_42: f32;
var phi_2762_: bool;
var phi_5861_: f32;
var phi_5859_: f32;
var phi_5868_: f32;
var phi_5865_: vec3<f32>;
var phi_5906_: vec3<f32>;
var phi_5890_: vec3<f32>;
var phi_5879_: vec3<f32>;
var phi_5869_: i32;
var phi_5913_: vec2<f32>;
var phi_5914_: vec2<f32>;
var phi_5915_: vec2<f32>;
var phi_5870_: f32;
var phi_5871_: f32;
var phi_5872_: f32;
var phi_5873_: f32;
var phi_5898_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var phi_5899_: vec3<f32>;
var local_2: vec3<f32>;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e458 = (*o);
let _e459 = (*d_1);
let _e460 = (*t);
let _e462 = (_e458 + (_e459 * _e460));
p_4 = _e462;
let _e463 = swPx;
let _e464 = (*t);
let _e465 = (_e463 * _e464);
let _e467 = p_4[0u];
let _e468 = (_e467 - 0.6f);
let _e470 = p_4[1u];
let _e471 = (*yb);
let _e472 = (_e470 - _e471);
let _e474 = floor((_e472 * 0.6666667f));
let _e476 = (_e472 - (_e474 * 1.5f));
let _e477 = swP;
let _e479 = (_e477 * 0.49f);
let _e480 = (_e468 / _e479);
let _e484 = (_e468 - (_e479 * floor((_e480 + 0.5f))));
let _e485 = swL;
L = _e485;
param_15 = _e462;
let _e486 = swRim_f((&param_15));
let _e488 = L[1u];
let _e491 = L[2u];
param_16 = vec2<f32>((_e468 * 3f), (_e472 * 1.4f));
let _e501 = noise_f((&param_16));
let _e502 = swRaw;
let _e505 = (_e502 * (0.7f + (0.4f * _e501)));
param_17 = vec2<f32>((_e468 * 1.3f), (_e472 * 1.3f));
let _e509 = swNet_f((&param_17));
let _e510 = p_4[1u];
let _e511 = swY;
param_18 = (max((_e510 - _e511), 0f) * 0.5f);
let _e515 = swD_f((&param_18));
let _e518 = given.uLevel;
let _e522 = given.uHits;
let _e526 = given.uCue;
let _e529 = ((_e509 * _e515) * (((0.03f + (0.05f * _e518)) + (0.6f * _e522)) + (0.3f * _e526)));
let _e532 = clamp(((_e476 - 0.82f) * 2.7777777f), 0f, 1f);
param_19 = 0.03f;
param_20 = (_e476 - 0.23f);
let _e539 = swIn_f((&param_19), (&param_20));
param_21 = 0.01f;
param_22 = (abs((abs((_e476 - 0.58f)) - 0.12f)) - 0.03f);
let _e547 = swIn_f((&param_21), (&param_22));
param_23 = _e465;
param_24 = (abs(_e484) - (((0.105f + (((0.34f * _e532) * _e532) * sqrt(_e532))) + (0.07f * _e539)) + (0.02f * _e547)));
let _e552 = swIn_f((&param_23), (&param_24));
param_25 = _e465;
param_26 = (_e476 - 0.3f);
let _e557 = swIn_f((&param_25), (&param_26));
let _e559 = (_e557 * step(0.5f, _e474));
let _e562 = ((_e474 < 0f) || (_e474 > 2.5f));
phi_2762_ = _e562;
if !(_e562) {
let _e565 = swHf;
phi_2762_ = (abs(_e468) > (_e565 - 0.25f));
}
let _e569 = phi_2762_;
phi_5861_ = smoothstep(-(_e465), _e465, (_e476 - 1.18f));
phi_5859_ = _e552;
if _e569 {
phi_5861_ = 1f;
phi_5859_ = 1f;
}
let _e571 = phi_5861_;
let _e573 = phi_5859_;
let _e575 = max(max(_e573, _e571), _e559);
phi_5906_ = vec3<f32>(0f, 0f, 0f);
if (_e575 > 0f) {
let _e581 = ((clamp((_e484 * 7.692308f), -1f, 1f) * (1f - _e571)) * _e573);
let _e587 = L[0u];
let _e589 = L[2u];
let _e592 = max(((_e587 * _e581) - (_e589 * sqrt(max((1f - (_e581 * _e581)), 0f)))), 0f);
let _e593 = step(1.28f, _e476);
param_27 = _e465;
param_28 = (((abs((fract(((_e468 * 5f) / _e479)) - 0.5f)) * 0.2f) + (abs((_e476 - 0.15f)) * 0.5f)) - 0.075f);
let _e625 = swIn_f((&param_27), (&param_28));
let _e630 = (_e593 * step(0f, _e474));
phi_5868_ = _e592;
if (_e630 > 0.5f) {
let _e632 = L[1u];
phi_5868_ = mix(_e632, _e592, smoothstep(1.33f, 1.4f, _e476));
}
let _e636 = phi_5868_;
let _e645 = (((1f - ((((0.35f * _e571) * step(_e476, 1.28f)) * smoothstep(0.1f, 0.3f, abs((fract((((_e468 * 7f) / _e479) * 0.5f)) - 0.5f)))) * clamp((0.06f / _e465), 0f, 1f))) * (1f - (((0.5f * _e559) * (1f - _e573)) * _e625))) * (1f - ((0.6f * clamp((1f - (abs((_e476 - 1.27f)) * 33f)), 0f, 1f)) * _e630)));
let _e646 = p_4[1u];
let _e647 = swY;
let _e655 = given.uOwn[5i];
let _e674 = mix(mix((_e505 * mix(vec3<f32>(0.4f, 0.47f, 0.4f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.05f, 0.7f, (_e646 - _e647))))), vec3<f32>(0.9f, 0.93f, 1f), vec3(((max(-(_e655), 0f) * (1f - smoothstep(0f, 0.05f, (abs((_e476 - 1.34f)) - 0.05f)))) * _e630))), vec3<f32>(0.13f, 0.25f, 0.06f), vec3((max(_e655, 0f) * smoothstep(0.45f, 0.6f, ((_e501 * 1.2f) + (0.3f * _e630))))));
let _e677 = given.uOwn[7i];
phi_5865_ = _e674;
if (_e677 > 0f) {
let _e683 = (((_e474 + 5f) + (2f * _e571)) + floor(_e480));
let _e691 = given.uKind[i32((_e683 - (floor((_e683 / 5f)) * 5f)))];
phi_5865_ = mix(_e674, (((_e691 * _e691) * (0.6f + (0.5f * _e501))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((_e677 * (0.4f + (0.6f * max(_e571, _e559))))));
}
let _e704 = phi_5865_;
let _e706 = swSun;
let _e710 = swBnc;
let _e712 = swGlo;
let _e713 = p_4[1u];
let _e714 = swY;
param_29 = (max((_e713 - _e714), 0f) * 0.5f);
let _e718 = swD_f((&param_29));
param_30 = _e704;
let _e722 = swCool_f((&param_30));
phi_5906_ = (((_e704 * _e645) * (((_e706 * ((_e636 * (_e486 * mix(smoothstep(-0.03f, 0.03f, ((1.28f - ((0.3f * _e488) / max(-(_e491), 0.1f))) - _e476)), 1f, _e593))) + _e529)) + _e710) + (_e712 * _e718))) + ((_e722 * _e645) * (0.6f + (0.2f * _e581))));
}
let _e729 = phi_5906_;
phi_5890_ = vec3<f32>(0f, 0f, 0f);
phi_5879_ = vec3<f32>(0f, 0f, 0f);
phi_5869_ = 0i;
loop {
let _e731 = phi_5890_;
let _e733 = phi_5879_;
let _e735 = phi_5869_;
local = _e733;
local_1 = _e731;
local_2 = _e733;
if (_e735 < 5i) {
if (_e735 == 0i) {
phi_5915_ = vec2<f32>(-2.5f, 0f);
} else {
if (_e735 == 1i) {
phi_5914_ = vec2<f32>(1.5f, 1f);
} else {
if (_e735 == 2i) {
phi_5913_ = vec2<f32>(-0.5f, 2f);
} else {
phi_5913_ = select(vec2<f32>(0.5f, 0f), vec2<f32>(-1.5f, 1f), vec2((_e735 == 3i)));
}
let _e744 = phi_5913_;
phi_5914_ = _e744;
}
let _e746 = phi_5914_;
phi_5915_ = _e746;
}
let _e748 = phi_5915_;
c_6 = _e748;
param_31 = _e735;
let _e749 = swKd_f((&param_31));
let _e751 = (*d_1);
let _e754 = (*d_1)[2u];
let _e760 = c_6[0u];
let _e763 = c_6[1u];
let _e767 = ((vec2<f32>(_e468, _e472) + ((_e751.xy / vec2(_e754)) * 0.6f)) - vec2<f32>((_e760 * _e479), ((_e763 * 1.5f) + 0.8f)));
let _e768 = dot(_e767, _e767);
let _e771 = given.uKind[_e735];
let _e775 = given.uEnergy;
let _e777 = ((mix(vec3<f32>(1f, 0.6f, 0.25f), _e771, vec3<f32>(0.65f, 0.65f, 0.65f)) * _e749) * (0.6f + _e775));
param_32 = (_e768 * 2.5f);
let _e780 = swD_f((&param_32));
param_33 = 0.02f;
param_34 = (sqrt(_e768) - 0.05f);
let _e786 = swIn_f((&param_33), (&param_34));
local_3 = (_e731 + ((_e777 * 6f) * _e786));
local_4 = (_e733 + ((_e777 * 1.5f) * _e780));
continue;
} else {
break;
}
continuing {
let _e955 = local_3;
phi_5890_ = _e955;
let _e958 = local_4;
phi_5879_ = _e958;
phi_5869_ = (_e735 + 1i);
}
}
phi_5899_ = vec3<f32>(0f, 0f, 0f);
if (_e575 < 1f) {
let _e791 = (*d_1);
let _e794 = (*d_1)[2u];
s = (_e791.xy / vec2(_e794));
let _e798 = s[1u];
if (_e798 > 0.001f) {
let _e801 = s[1u];
phi_5871_ = ((1.2f - _e476) / _e801);
} else {
let _e803 = s[1u];
if (_e803 < -0.001f) {
let _e806 = s[1u];
phi_5870_ = (-(_e476) / _e806);
} else {
phi_5870_ = 1000f;
}
let _e809 = phi_5870_;
phi_5871_ = _e809;
}
let _e811 = phi_5871_;
let _e813 = s[0u];
let _e815 = (_e468 + (_e813 * 0.8f));
let _e816 = s[1u];
let _e826 = clamp((((_e476 + (_e816 * 0.8f)) - 0.82f) * 2.7777777f), 0f, 1f);
param_35 = _e465;
param_36 = ((abs((_e815 - (_e479 * floor(((_e815 / _e479) + 0.5f))))) - 0.09f) - ((0.3f * _e826) * _e826));
let _e832 = swIn_f((&param_35), (&param_36));
let _e834 = (_e832 * step(0.8f, _e811));
let _e835 = min(_e811, 1.7f);
let _e836 = s[0u];
let _e838 = (_e468 + (_e836 * _e835));
let _e839 = s[1u];
param_37 = _e505;
let _e842 = swCool_f((&param_37));
let _e843 = (_e811 < 1.7f);
let _e846 = swSun;
let _e849 = swBnc;
let _e860 = vec2<f32>((_e838 - (_e479 * (floor((_e838 / _e479)) + 0.5f))), ((_e476 + (_e839 * _e835)) - 0.45f));
nq = _e860;
let _e862 = nq[0u];
if _e843 {
phi_5873_ = 9f;
} else {
let _e866 = nq[1u];
if (_e866 < 0.2f) {
let _e868 = nq[1u];
phi_5872_ = -(_e868);
} else {
let _e870 = nq[0u];
let _e871 = nq[1u];
phi_5872_ = (length(vec2<f32>(_e870, (_e871 - 0.2f))) - 0.13f);
}
let _e877 = phi_5872_;
phi_5873_ = _e877;
}
let _e879 = phi_5873_;
param_38 = _e465;
param_39 = max((abs(_e862) - 0.13f), _e879);
let _e881 = swIn_f((&param_38), (&param_39));
let _e886 = given.uKeys;
let _e888 = swNgt;
param_40 = (dot(_e860, _e860) * 60f);
let _e896 = swD_f((&param_40));
param_41 = _e505;
let _e899 = swCool_f((&param_41));
let _e901 = swBnc;
let _e903 = swSun;
let _e910 = mix(((((_e842 * select(0.25f, 0.4f, _e843)) + (_e505 * (((_e846 * _e529) * 0.4f) + (_e849 * 0.3f)))) * (1f - (0.7f * _e881))) + (((vec3<f32>(2.4f, 1.1f, 0.35f) * ((_e886 * 1.2f) + (_e888 * 0.5f))) * step(1.7f, _e811)) * _e896)), ((_e899 * 0.4f) + (_e505 * ((_e901 * 0.4f) + ((_e903 * _e529) * 0.3f)))), vec3(_e834));
let _e913 = given.uOwn[7i];
phi_5898_ = _e910;
if (_e913 < 0f) {
let _e915 = swGlo;
let _e918 = p_4[1u];
let _e919 = swY;
param_42 = (max((_e918 - _e919), 0f) * 0.7f);
let _e923 = swD_f((&param_42));
phi_5898_ = (_e910 + (((_e505 * _e915) * 0.6f) * _e923));
}
let _e927 = phi_5898_;
let _e930 = local;
let _e934 = local_1;
phi_5899_ = (_e927 + (((_e505 + vec3<f32>(0.1f, 0.1f, 0.1f)) * _e930) + (_e934 * (1f - _e834))));
}
let _e939 = phi_5899_;
let _e941 = local_2;
return mix(_e939, (_e729 + ((_e505 * _e941) * 0.25f)), vec3(_e575));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e422 = (*n);
return fract((sin((_e422 * 127.1f)) * 43758.547f));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e422 = (*x_2);
let _e424 = (clamp(_e422, 0f, 1f) * 15f);
let _e426 = i32(floor(_e424));
let _e429 = given.uBands[_e426];
let _e434 = given.uBands[min((_e426 + 1i), 15i)];
return mix(_e429, _e434, fract(_e424));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_295_: bool;
var phi_302_: bool;
var phi_309_: bool;
let _e423 = (*uv)[0u];
let _e424 = (_e423 < 0f);
phi_295_ = _e424;
if !(_e424) {
let _e426 = (*uv)[0u];
phi_295_ = (_e426 > 1f);
}
let _e429 = phi_295_;
phi_302_ = _e429;
if !(_e429) {
let _e432 = (*uv)[1u];
phi_302_ = (_e432 < 0f);
}
let _e435 = phi_302_;
phi_309_ = _e435;
if !(_e435) {
let _e438 = (*uv)[1u];
phi_309_ = (_e438 > 1f);
}
let _e441 = phi_309_;
if _e441 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e442 = (*uv);
let _e443 = textureSample(uMapT, uMapS, _e442);
return _e443;
}
fn swSky_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = swHz;
let _e423 = swNgt;
let _e427 = (*d_2)[1u];
return mix(_e422, mix(vec3<f32>(0.75f, 0.88f, 1.05f), vec3<f32>(0.02f, 0.035f, 0.09f), vec3(_e423)), vec3((smoothstep(0.1f, 0.9f, _e427) * 0.6f)));
}
fn swHue_f(o_1: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_43: vec3<f32>;
var p_5: vec3<f32>;
var L_1: vec3<f32>;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var pc: vec4<f32>;
var param_49: vec2<f32>;
var param_50: i32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var nq_1: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var phi_5718_: f32;
var phi_5719_: f32;
var phi_5720_: f32;
var phi_5721_: f32;
var phi_5722_: f32;
var phi_5723_: f32;
var phi_5724_: f32;
var phi_5725_: f32;
var phi_1606_: bool;
var phi_5729_: f32;
var phi_5727_: bool;
var phi_5733_: f32;
var phi_5800_: f32;
var phi_5738_: f32;
var phi_5734_: f32;
var phi_5735_: f32;
var phi_5752_: f32;
var phi_5756_: vec3<f32>;
var phi_5757_: f32;
var phi_2108_: bool;
var phi_5793_: vec3<f32>;
var phi_5792_: vec3<f32>;
var phi_5813_: f32;
var phi_5846_: vec3<f32>;
var phi_5834_: f32;
var phi_5827_: f32;
var phi_5824_: f32;
var phi_5825_: f32;
var phi_5841_: vec3<f32>;
var phi_2499_: bool;
var phi_5848_: f32;
var phi_5858_: vec3<f32>;
swOk = 0f;
let _e455 = swQ;
if (_e455 == 0i) {
let _e457 = (*d_3);
param_43 = _e457;
let _e458 = swSky_f((&param_43));
return _e458;
}
let _e459 = (*o_1);
let _e460 = (*d_3);
let _e461 = swT;
let _e463 = (_e459 + (_e460 * _e461));
p_5 = _e463;
let _e464 = swL;
L_1 = _e464;
let _e465 = swPx;
let _e466 = swT;
let _e467 = (_e465 * _e466);
let _e468 = swQ;
if (_e468 == 6i) {
let _e470 = swRaw;
let _e472 = swSun;
let _e474 = L_1[1u];
let _e476 = swAmb;
let _e479 = swHz;
let _e480 = swT;
param_44 = (max((_e480 - 34f), 0f) * 0.06f);
let _e484 = swD_f((&param_44));
return mix(((_e470 * 0.9f) * ((_e472 * _e474) + _e476)), _e479, vec3((1f - _e484)));
}
let _e488 = swAx;
if (_e488 == 0i) {
let _e491 = p_5[2u];
phi_5718_ = _e491;
} else {
let _e493 = p_5[0u];
phi_5718_ = _e493;
}
let _e495 = phi_5718_;
let _e496 = swAx;
if (_e496 == 0i) {
let _e499 = L_1[2u];
phi_5719_ = _e499;
} else {
let _e501 = L_1[0u];
phi_5719_ = _e501;
}
let _e503 = phi_5719_;
let _e504 = swSg;
let _e505 = swAx;
if (_e505 == 0i) {
let _e508 = L_1[0u];
phi_5720_ = _e508;
} else {
let _e510 = L_1[2u];
phi_5720_ = _e510;
}
let _e512 = phi_5720_;
let _e513 = (_e504 * _e512);
let _e514 = swAx;
if (_e514 == 0i) {
let _e517 = (*d_3)[2u];
phi_5721_ = _e517;
} else {
let _e519 = (*d_3)[0u];
phi_5721_ = _e519;
}
let _e521 = phi_5721_;
let _e523 = p_5[1u];
let _e524 = swK;
let _e526 = swH;
let _e529 = swH;
let _e530 = clamp((_e523 + ((_e524 + 1f) * _e526)), 0f, _e529);
let _e531 = swS;
let _e532 = swK;
let _e534 = swSg;
let _e535 = swAx;
if (_e535 == 0i) {
let _e538 = p_5[0u];
phi_5722_ = _e538;
} else {
let _e540 = p_5[2u];
phi_5722_ = _e540;
}
let _e542 = phi_5722_;
let _e544 = ((_e531 - _e532) - (_e534 * _e542));
let _e545 = swP;
let _e548 = floor(((_e495 / _e545) + 0.5f));
let _e549 = swP;
let _e551 = (_e495 - (_e548 * _e549));
let _e552 = swH;
let _e553 = (_e552 * 0.14285715f);
let _e554 = swQ;
let _e559 = swQ;
if (_e559 == 4i) {
phi_5724_ = 1f;
} else {
let _e561 = swQ;
if (_e561 == 5i) {
phi_5723_ = -1f;
} else {
phi_5723_ = sign((_e551 + 0.00001f));
}
let _e566 = phi_5723_;
phi_5724_ = _e566;
}
let _e568 = phi_5724_;
let _e569 = swF;
let _e571 = abs(_e551);
let _e573 = swF;
let _e575 = ((((_e569 + 0.1f) - _e571) / _e573) * 7f);
let _e576 = fract(_e575);
let _e577 = (_e553 * _e576);
let _e578 = swQ;
let _e579 = (_e578 > 3i);
let _e580 = swF;
let _e583 = swG;
let _e585 = ((((_e580 + 0.1f) - _e571) * _e583) - _e530);
let _e586 = swQ;
if (_e586 == 3i) {
phi_5725_ = (1f - smoothstep(0.02f, 0.45f, _e585));
} else {
phi_5725_ = 0f;
}
let _e591 = phi_5725_;
if _e579 {
let _e592 = swF;
swOk = (min(min(_e571, (_e592 - _e571)), min(_e544, (0.85f - _e544))) * 0.6f);
}
let _e599 = swQ;
phi_5729_ = _e577;
phi_5727_ = _e579;
if (_e599 == 3i) {
let _e603 = (_e467 < (_e552 * 0.071428575f));
let _e606 = swH;
swOk = min(((_e585 * 0.5f) - select(0f, _e553, _e603)), min(_e530, (_e606 - _e530)));
let _e612 = (_e530 - (_e553 * floor(_e575)));
let _e613 = (_e612 > 0f);
phi_1606_ = _e613;
if _e613 {
phi_1606_ = _e603;
}
let _e615 = phi_1606_;
phi_5729_ = _e612;
phi_5727_ = _e615;
}
let _e617 = phi_5729_;
let _e619 = phi_5727_;
phi_5800_ = max(-(_e513), 0f);
phi_5738_ = select(0f, 1f, (_e554 == 2i));
if _e619 {
let _e622 = swF;
let _e624 = (((-(_e568) * _e521) / _e622) * 7f);
let _e626 = (*d_3)[1u];
let _e628 = max(-(_e626), 0f);
let _e633 = (_e628 / ((_e628 + (_e553 * max(_e624, 0f))) + 0.0001f));
let _e637 = (*d_3)[1u];
let _e641 = ((_e467 / (_e552 * 0.11428572f)) / max(length(vec2<f32>((_e624 * _e553), _e637)), 0.2f));
let _e642 = swQ;
if (_e642 == 3i) {
phi_5733_ = step(_e617, _e577);
} else {
phi_5733_ = clamp((((_e576 - _e633) / max(_e641, 0.02f)) + 0.5f), 0f, 1f);
}
let _e651 = phi_5733_;
phi_5800_ = max((_e568 * _e503), 0f);
phi_5738_ = (1f - mix(_e651, (1f - _e633), smoothstep(0.4f, 1.1f, _e641)));
}
let _e659 = phi_5800_;
let _e661 = phi_5738_;
let _e663 = max(abs(_e503), 0.05f);
let _e664 = swP;
let _e669 = swP;
let _e672 = (_e664 * fract(((-(sign((_e503 + 0.00001f))) * _e495) / _e669)));
let _e676 = L_1[1u];
let _e680 = swH;
let _e690 = swK;
phi_5734_ = max(smoothstep((-0.03f - _e467), (0.03f + _e467), ((_e530 + ((max((_e672 - 0.1f), 0f) * _e676) / _e663)) - _e680)), smoothstep(0.8f, 0.95f, (_e544 - ((_e672 / _e663) * _e513))));
if (_e690 < 0f) {
phi_5734_ = 1f;
}
let _e693 = phi_5734_;
phi_5735_ = _e693;
if (_e513 > 0f) {
let _e695 = L_1[1u];
let _e698 = swH;
phi_5735_ = (_e693 * smoothstep(-0.1f, 0.1f, ((((_e544 * _e695) / _e513) - _e698) + _e530)));
}
let _e704 = phi_5735_;
param_45 = _e463;
let _e705 = swRim_f((&param_45));
let _e706 = (_e704 * _e705);
let _e707 = p_5[1u];
let _e709 = swN;
let _e710 = swH;
let _e713 = clamp((-(_e707) / (_e709 * _e710)), 0f, 1f);
let _e714 = swH;
let _e728 = (((0.55f + (0.45f * clamp(((_e530 / _e714) + (0.3f * _e661)), 0f, 1f))) * (0.7f + (0.3f * clamp((_e544 * 1.1764705f), 0f, 1f)))) * (1f - (0.45f * _e713)));
let _e729 = swRaw;
let _e730 = swSg;
let _e733 = swK;
let _e740 = swAx;
param_46 = (vec2<f32>((_e548 + (31f * _e730)), ((_e733 * 3f) + floor(((_e530 / _e553) * 0.5f)))) + vec2((f32(_e740) * 7f)));
let _e745 = hash21_f((&param_46));
let _e746 = p_5[1u];
param_47 = ((vec2<f32>(_e495, _e746) * 9f) + vec2((_e544 * 5f)));
let _e752 = noise_f((&param_47));
let _e755 = p_5[1u];
let _e757 = swSg;
param_48 = vec2<f32>(((_e495 * 1.7f) + 9f), ((_e755 * 0.45f) + _e757));
let _e760 = noise_f((&param_48));
let _e766 = (_e752 - 0.5f);
let _e775 = given.uTexture;
let _e789 = given.uOwn[5i];
let _e790 = max(_e789, 0f);
let _e792 = max(-(_e789), 0f);
let _e793 = max(_e661, _e591);
let _e818 = p_5[1u];
let _e819 = swY;
let _e821 = swH;
let _e826 = (mix(mix(mix((_e729 * (((0.82f + (0.16f * _e745)) + (0.3f * (_e760 - 0.4f))) + ((0.12f * _e766) * clamp(((0.12f / _e467) - 0.5f), 0f, 1f)))), vec3<f32>(0.36f, 0.38f, 0.2f), vec3((smoothstep((0.62f - (0.35f * _e775)), 0.9f, ((_e760 * 0.75f) + (0.25f * _e752))) * (0.2f + (0.7f * _e775))))), (vec3<f32>(0.13f, 0.25f, 0.06f) * (0.6f + (0.8f * _e752))), vec3(((_e790 * 0.9f) * smoothstep(0.35f, 0.8f, ((0.6f * (_e793 + _e760)) + (0.2f * _e713)))))), vec3<f32>(0.9f, 0.93f, 1f), vec3(((_e792 * 0.95f) * smoothstep(0.15f, 0.6f, (_e793 + (0.35f * (_e760 - 0.5f))))))) * mix(vec3<f32>(0.4f, 0.47f, 0.4f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.2f, (1.3f + (0.4f * _e760)), ((_e818 - _e819) / _e821)))));
let _e829 = given.uOwn[7i];
phi_5756_ = _e826;
if (_e829 > 0f) {
let _e831 = swB;
if _e831 {
let _e832 = swK;
phi_5752_ = (_e832 + 9f);
} else {
let _e834 = swK;
phi_5752_ = _e834;
}
let _e836 = phi_5752_;
let _e837 = (_e548 + _e836);
let _e849 = given.uKind[i32((_e836 - (floor((_e836 / 5f)) * 5f)))];
let _e850 = (_e836 + 2f);
let _e858 = given.uKind[i32((_e850 - (floor((_e850 / 5f)) * 5f)))];
let _e860 = swQ;
let _e865 = mix(_e849, _e858, vec3((((_e837 - (floor((_e837 / 2f)) * 2f)) * 0.8f) * step(2.5f, f32(_e860)))));
let _e871 = mix(_e865, clamp(((_e865 * 1.15f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3((_e661 * 0.5f)));
phi_5756_ = mix(_e826, (((_e871 * _e871) * ((0.65f + (0.5f * _e745)) + (0.3f * _e766))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(((_e829 * (1f - ((0.5f * _e792) * _e793))) * (1f - ((0.5f * _e790) * _e760)))));
}
let _e890 = phi_5756_;
let _e892 = swS;
param_49 = vec2<f32>((0.5f + ((0.46f * _e495) / _e892)), (0.06f + (0.88f * _e713)));
let _e898 = piece_f((&param_49));
pc = _e898;
let _e901 = pc[3u];
let _e909 = pc[3u];
let _e913 = mix(_e890, ((_e898.xyz / vec3(max(_e901, 0.05f))) * (0.35f + (0.45f * dot(_e890, vec3<f32>(0.33f, 0.33f, 0.33f))))), vec3((0.55f * clamp(_e909, 0f, 1f))));
let _e914 = swB;
if _e914 {
let _e915 = swK;
phi_5757_ = (_e915 - 1f);
} else {
let _e917 = swK;
phi_5757_ = ((_e917 - 2f) * 0.5f);
}
let _e921 = phi_5757_;
let _e923 = floor((_e921 + 0.01f));
let _e924 = swK;
let _e929 = (((_e924 > 0.5f) && (_e923 >= 0f)) && (_e923 < 4.5f));
phi_2108_ = _e929;
if _e929 {
phi_2108_ = (abs((_e921 - _e923)) < 0.1f);
}
let _e934 = phi_2108_;
phi_5793_ = vec3<f32>(0f, 0f, 0f);
phi_5792_ = _e913;
if _e934 {
let _e935 = i32(_e923);
param_50 = _e935;
let _e936 = swKd_f((&param_50));
let _e939 = given.uKind[_e935];
let _e945 = swQ;
let _e952 = mix(_e913, (_e939 * (0.3f + (0.7f * dot(_e913, vec3<f32>(0.5f, 0.5f, 0.5f))))), vec3(((0.42f * _e936) * (0.5f + (0.5f * select(0f, 1f, (_e945 == 3i)))))));
let _e956 = given.uEnergy;
let _e960 = swQ;
phi_5793_ = ((((_e939 * _e952) * _e936) * (0.1f + (0.4f * _e956))) * select(0.25f, 0.9f, (_e960 == 3i)));
phi_5792_ = _e952;
}
let _e965 = phi_5793_;
let _e967 = phi_5792_;
let _e968 = swP;
let _e970 = swS;
param_51 = ((((_e548 * _e968) / _e970) * 0.5f) + 0.5f);
let _e974 = band_f((&param_51));
param_52 = (_e548 + 5f);
let _e981 = hash11_f((&param_52));
let _e983 = given.uTime;
let _e986 = fract((_e981 - (_e983 * 0.045f)));
let _e987 = (1f - _e986);
let _e990 = ((_e987 - (_e713 * 1.02f)) * 16f);
param_53 = ((_e548 * 1.7f) + 2f);
let _e993 = hash11_f((&param_53));
param_54 = (_e990 * _e990);
let _e996 = swD_f((&param_54));
let _e1004 = given.uPhrase;
let _e1008 = given.uKind[3i];
let _e1013 = (_e965 + (((mix(vec3<f32>(1f, 0.8f, 0.5f), _e1008, vec3<f32>(0.5f, 0.5f, 0.5f)) * ((select(0.25f, 1f, _e619) * ((((step(0.55f, _e993) * _e996) * 4f) * _e986) * _e987)) * _e1004)) * _e967) * 2.2f));
let _e1014 = L_1[1u];
let _e1016 = (mix(_e659, _e1014, _e661) * _e706);
let _e1017 = swQ;
phi_5846_ = _e1013;
phi_5834_ = _e728;
phi_5827_ = _e1016;
if ((_e1017 == 3i) && (_e467 < 0.2f)) {
let _e1021 = swH;
nq_1 = vec2<f32>(_e571, ((_e530 / _e1021) - 0.12f));
let _e1026 = nq_1[0u];
let _e1029 = nq_1[1u];
if (_e1029 < 0.2f) {
let _e1031 = nq_1[1u];
phi_5813_ = (_e1031 * -1.2f);
} else {
let _e1034 = nq_1[0u];
let _e1035 = nq_1[1u];
phi_5813_ = (length(vec2<f32>(_e1034, ((_e1035 - 0.2f) * 1.2f))) - 0.13f);
}
let _e1042 = phi_5813_;
let _e1043 = max((_e1026 - 0.13f), _e1042);
param_55 = _e467;
param_56 = _e1043;
let _e1044 = swIn_f((&param_55), (&param_56));
let _e1048 = (_e1044 * clamp(((0.2f / _e467) - 1f), 0f, 1f));
let _e1055 = swK;
let _e1057 = swSg;
param_57 = (vec2<f32>(_e548, _e1055) + vec2(_e1057));
let _e1060 = hash21_f((&param_57));
let _e1063 = given.uKeys;
let _e1065 = swNgt;
let _e1070 = nq_1[1u];
let _e1071 = nq_1[1u];
param_58 = ((_e1070 * _e1071) * 30f);
let _e1074 = swD_f((&param_58));
param_59 = ((_e1043 * _e1043) * 18f);
let _e1078 = swD_f((&param_59));
phi_5846_ = (_e1013 + ((vec3<f32>(2.2f, 1f, 0.3f) * (step(0.6f, _e1060) * ((_e1063 * 1.2f) + (_e1065 * 0.8f)))) * ((_e1048 * _e1074) + (0.14f * _e1078))));
phi_5834_ = (_e728 * (1f - (0.6f * _e1048)));
phi_5827_ = (_e1016 * (1f - (0.9f * _e1048)));
}
let _e1084 = phi_5846_;
let _e1086 = phi_5834_;
let _e1088 = phi_5827_;
if _e619 {
let _e1089 = swAx;
phi_5825_ = (select(-0.8f, 0.3f, (_e1089 == 0i)) * _e568);
} else {
let _e1093 = swAx;
if (_e1093 == 0i) {
let _e1095 = swSg;
phi_5824_ = (0.8f * _e1095);
} else {
let _e1097 = swSg;
phi_5824_ = (-0.3f * _e1097);
}
let _e1100 = phi_5824_;
phi_5825_ = _e1100;
}
let _e1102 = phi_5825_;
let _e1103 = swSun;
let _e1105 = swBnc;
let _e1107 = (1f - _e661);
let _e1117 = swSun;
let _e1118 = p_5[1u];
param_60 = vec2<f32>(_e495, (_e1118 + _e544));
let _e1121 = swNet_f((&param_60));
let _e1123 = p_5[1u];
let _e1124 = swY;
param_61 = (max((_e1123 - _e1124), 0f) * 0.5f);
let _e1128 = swD_f((&param_61));
let _e1134 = given.uLevel;
let _e1138 = given.uHits;
let _e1142 = given.uCue;
let _e1146 = (((_e1103 * _e1088) + (((_e1105 * clamp((0.55f - ((0.45f * _e1102) * _e1107)), 0f, 1f)) * _e1086) * (1f - (0.5f * _e661)))) + ((((_e1117 * _e1121) * _e1128) * (0.35f + (0.65f * _e705))) * (((0.03f + (0.06f * _e1134)) + (0.5f * _e1138)) + (0.25f * _e1142))));
phi_5841_ = _e1146;
if (_e829 < 0f) {
let _e1148 = swGlo;
let _e1149 = p_5[1u];
let _e1150 = swY;
let _e1153 = swB;
param_62 = (max((_e1149 - _e1150), 0f) * select(0.24f, 0.45f, _e1153));
let _e1156 = swD_f((&param_62));
let _e1161 = p_5[1u];
param_63 = vec2<f32>(_e495, (_e1161 + _e544));
let _e1164 = swNet_f((&param_63));
phi_5841_ = (_e1146 + (((_e1148 * _e1156) * (0.35f + (0.65f * _e1107))) * (0.75f + (0.5f * _e1164))));
}
let _e1170 = phi_5841_;
param_64 = _e967;
let _e1172 = swCool_f((&param_64));
let _e1179 = ((((_e967 * _e1170) + ((_e1172 * (0.42f + (0.55f * _e661))) * _e1086)) * (1f + ((0.4f * _e974) * (1f - (_e661 * 0.5f))))) + _e1084);
let _e1180 = swB;
let _e1182 = swAx;
let _e1185 = swSg;
let _e1187 = ((!(_e1180) && (_e1182 == 1i)) && (_e1185 > 0f));
phi_2499_ = _e1187;
if _e1187 {
let _e1188 = swK;
phi_2499_ = (abs((_e1188 - 6f)) < 0.1f);
}
let _e1193 = phi_2499_;
phi_5858_ = _e1179;
if _e1193 {
param_65 = (_e530 * 0.8f);
let _e1196 = swV_f((&param_65));
let _e1198 = ((_e495 + 1f) - (0.06f * _e1196));
param_66 = _e467;
param_67 = (abs(_e1198) - 0.85f);
let _e1201 = swIn_f((&param_66), (&param_67));
let _e1202 = swQ;
if (_e1202 == 2i) {
phi_5848_ = 1f;
} else {
param_68 = _e467;
param_69 = (0.1f - _e530);
let _e1205 = swIn_f((&param_68), (&param_69));
phi_5848_ = _e1205;
}
let _e1207 = phi_5848_;
param_70 = ((_e1198 * 2f) + (_e530 * 0.3f));
let _e1212 = swV_f((&param_70));
let _e1216 = swSun;
let _e1222 = swAmb;
phi_5858_ = mix(_e1179, ((vec3<f32>(0.95f, 0.6f, 0.03f) * (0.75f + (0.25f * _e1212))) * (((_e1216 * (0.35f + (0.4f * _e706))) * max(_e706, 0.25f)) + _e1222)), vec3((_e1201 * _e1207)));
}
let _e1228 = phi_5858_;
let _e1229 = swHz;
let _e1230 = swT;
let _e1233 = given.uSpace;
return mix(_e1228, _e1229, vec3(clamp(((_e1230 * 0.0018f) * (0.3f + _e1233)), 0f, 1f)));
}
fn swTrace_f(o_2: ptr<function, vec3<f32>>, d_4: ptr<function, vec3<f32>>) {
var sg: vec2<f32>;
var te: vec2<f32>;
var od: vec2<f32>;
var dd: vec2<f32>;
var inv: vec2<f32>;
var e: vec2<f32>;
var phi_5616_: f32;
var phi_5614_: f32;
var phi_5615_: f32;
var phi_5613_: f32;
var phi_5612_: i32;
var phi_5619_: f32;
var phi_5617_: i32;
var phi_656_: bool;
var phi_5624_: f32;
var phi_5629_: f32;
var phi_5635_: f32;
var phi_5634_: i32;
var phi_5662_: i32;
var phi_5641_: f32;
var phi_5661_: i32;
var phi_5640_: f32;
var phi_5638_: f32;
var phi_5660_: i32;
var phi_5643_: f32;
var phi_5659_: i32;
var phi_5644_: f32;
var phi_5642_: f32;
var phi_5688_: f32;
var phi_5687_: f32;
var phi_5686_: f32;
var phi_5697_: f32;
var phi_5696_: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
let _e429 = swH;
let _e430 = (1f / _e429);
let _e431 = (*d_4);
let _e436 = (*d_4);
(*d_4) = (_e436 + (((step(vec3<f32>(0f, 0f, 0f), _e431) * 2f) - vec3<f32>(1f, 1f, 1f)) * 0.00011f));
let _e438 = swS;
let _e440 = (*o_2)[1u];
let _e444 = vec2(((_e438 + (_e440 * _e430)) - 0.85f));
let _e445 = (*d_4);
let _e448 = (*d_4)[1u];
let _e451 = (_e445.xz - vec2((_e448 * _e430)));
let _e452 = (*d_4);
let _e455 = (*d_4)[1u];
let _e458 = (-(_e452.xz) - vec2((_e455 * _e430)));
let _e459 = (*o_2);
let _e467 = (max(((_e444 - _e459.xz) / max(_e451, vec2<f32>(0.00001f, 0.00001f))), vec2<f32>(0f, 0f)) + (step(_e451, vec2<f32>(0.00001f, 0.00001f)) * 1000000000f));
let _e468 = (*o_2);
let _e476 = (max(((_e444 + _e468.xz) / max(_e458, vec2<f32>(0.00001f, 0.00001f))), vec2<f32>(0f, 0f)) + (step(_e458, vec2<f32>(0.00001f, 0.00001f)) * 1000000000f));
let _e478 = mix(vec2<f32>(-1f, -1f), vec2<f32>(1f, 1f), step(_e467, _e476));
sg = _e478;
te = min(_e467, _e476);
let _e480 = (*o_2);
let _e482 = (_e478 * _e480.xz);
od = _e482;
let _e483 = (*d_4);
let _e485 = (_e478 * _e483.xz);
dd = _e485;
inv = (vec2<f32>(1f, 1f) / _e485);
let _e488 = te[0u];
let _e490 = te[1u];
let _e491 = min(_e488, _e490);
let _e492 = (*o_2)[1u];
let _e493 = (*d_4)[1u];
let _e498 = floor((-((_e492 + (_e493 * _e491))) * _e430));
let _e499 = (*d_4)[1u];
let _e500 = (1f / _e499);
let _e501 = (*d_4)[1u];
let _e502 = step(_e501, 0f);
swQ = 0i;
swT = 1000000000f;
swAx = 1i;
swSg = 1f;
swC = 0f;
let _e503 = (_e502 > 0.5f);
phi_5616_ = _e498;
phi_5614_ = _e491;
if (_e503 && (_e498 < -1f)) {
let _e506 = swH;
let _e507 = (*o_2)[1u];
phi_5616_ = -1f;
phi_5614_ = max(_e491, ((_e506 - _e507) * _e500));
}
let _e512 = phi_5616_;
let _e514 = phi_5614_;
phi_5615_ = _e512;
phi_5613_ = _e514;
phi_5612_ = 0i;
loop {
let _e516 = phi_5615_;
let _e518 = phi_5613_;
let _e520 = phi_5612_;
local_7 = _e518;
if (_e520 < 7i) {
if (_e516 < -1f) {
return;
}
let _e525 = swH;
let _e526 = ((-1f - _e516) * _e525);
let _e527 = swS;
let _e528 = (_e527 - _e516);
let _e529 = swH;
let _e533 = (*o_2)[1u];
let _e535 = (((_e526 + (_e529 * (1f - _e502))) - _e533) * _e500);
local_9 = _e535;
phi_5619_ = 1000000000f;
phi_5617_ = 0i;
loop {
let _e537 = phi_5619_;
let _e539 = phi_5617_;
local_5 = _e537;
local_6 = _e537;
if (_e539 < 2i) {
let _e542 = te[_e539];
let _e543 = (_e542 > _e535);
phi_656_ = _e543;
if !(_e543) {
let _e545 = te[_e539];
phi_656_ = (_e545 > _e537);
}
let _e548 = phi_656_;
if _e548 {
phi_5696_ = _e537;
continue;
}
let _e550 = dd[_e539];
let _e551 = (_e550 > 0f);
if _e551 {
let _e553 = od[_e539];
let _e556 = inv[_e539];
phi_5624_ = ((_e528 - _e553) * _e556);
} else {
phi_5624_ = 1000000000f;
}
let _e559 = phi_5624_;
let _e560 = (_e528 - 0.85f);
let _e562 = od[_e539];
let _e565 = inv[_e539];
let _e566 = ((_e560 - _e562) * _e565);
let _e569 = min(min(_e559, _e535), select(_e566, 1000000000f, _e551));
if _e551 {
phi_5629_ = max(_e518, _e566);
} else {
phi_5629_ = _e518;
}
let _e572 = phi_5629_;
phi_5686_ = _e537;
if ((_e572 < _e569) && (_e572 < _e537)) {
let _e577 = (2i - (_e539 * 2i));
let _e579 = (*d_4)[_e577];
let _e581 = (*o_2)[_e577];
let _e584 = swP;
let _e589 = select(1f, -1f, (_e579 < 0f));
let _e590 = (*d_4)[1u];
let _e591 = swG;
let _e593 = (_e590 + (_e591 * _e579));
let _e594 = (*d_4)[1u];
let _e595 = swG;
let _e597 = (_e594 - (_e595 * _e579));
let _e606 = swF;
let _e609 = swF;
phi_5635_ = floor((((_e581 + (_e579 * _e572)) / _e584) + 0.5f));
phi_5634_ = 0i;
loop {
let _e613 = phi_5635_;
let _e615 = phi_5634_;
phi_5687_ = _e537;
if (_e615 < 3i) {
let _e617 = swP;
let _e620 = swF;
let _e623 = clamp((((((_e560 - _e606) - 0.1f) / _e609) + 0.35f) - (abs((_e613 * _e617)) / _e620)), 0f, 1f);
let _e624 = swG;
let _e625 = swP;
let _e628 = (_e624 * (_e581 - (_e613 * _e625)));
let _e629 = (*o_2)[1u];
let _e631 = swG;
let _e632 = swF;
let _e636 = ((_e629 - _e526) - (_e631 * ((_e632 * _e623) + 0.1f)));
let _e639 = (-((_e636 + _e628)) * (1f / select(_e593, 0.00001f, (abs(_e593) < 0.00001f))));
let _e642 = (-((_e636 - _e628)) * (1f / select(_e597, 0.00001f, (abs(_e597) < 0.00001f))));
let _e644 = select(2i, 3i, (_e572 > _e518));
if (_e593 < 0f) {
phi_5662_ = _e644;
phi_5641_ = _e572;
if (_e639 > _e572) {
phi_5662_ = 4i;
phi_5641_ = _e639;
}
let _e648 = phi_5662_;
let _e650 = phi_5641_;
phi_5661_ = _e648;
phi_5640_ = _e650;
phi_5638_ = _e569;
} else {
phi_5661_ = _e644;
phi_5640_ = _e572;
phi_5638_ = min(_e569, _e639);
}
let _e653 = phi_5661_;
let _e655 = phi_5640_;
let _e657 = phi_5638_;
if (_e597 < 0f) {
phi_5660_ = _e653;
phi_5643_ = _e655;
if (_e642 > _e655) {
phi_5660_ = 5i;
phi_5643_ = _e642;
}
let _e661 = phi_5660_;
let _e663 = phi_5643_;
phi_5659_ = _e661;
phi_5644_ = _e657;
phi_5642_ = _e663;
} else {
phi_5659_ = _e653;
phi_5644_ = min(_e657, _e642);
phi_5642_ = _e655;
}
let _e666 = phi_5659_;
let _e668 = phi_5644_;
let _e670 = phi_5642_;
if ((_e670 < _e668) && (_e623 > 0f)) {
phi_5688_ = _e537;
if (_e670 < _e537) {
swQ = _e666;
swAx = _e539;
let _e676 = sg[_e539];
swSg = _e676;
swC = _e613;
phi_5688_ = _e670;
}
let _e678 = phi_5688_;
phi_5687_ = _e678;
break;
}
let _e679 = (_e613 + _e589);
let _e682 = swP;
let _e686 = swF;
local_10 = _e679;
if ((_e589 * ((_e581 + (_e579 * _e569)) - (_e679 * _e682))) < (-0.1f - _e686)) {
phi_5687_ = _e537;
break;
}
continue;
} else {
break;
}
continuing {
let _e756 = local_10;
phi_5635_ = _e756;
phi_5634_ = (_e615 + 1i);
}
}
let _e692 = phi_5687_;
phi_5686_ = _e692;
}
let _e694 = phi_5686_;
phi_5697_ = _e694;
if ((((_e516 >= 0f) && (_e559 < _e535)) && (_e559 >= _e518)) && (_e559 < _e694)) {
swQ = 1i;
swAx = _e539;
let _e703 = sg[_e539];
swSg = _e703;
phi_5697_ = _e559;
}
let _e705 = phi_5697_;
phi_5696_ = _e705;
continue;
} else {
break;
}
continuing {
let _e707 = phi_5696_;
phi_5619_ = _e707;
phi_5617_ = (_e539 + 1i);
}
}
swK = _e516;
let _e710 = local_5;
swT = _e710;
let _e712 = local_6;
if (_e712 < 100000000f) {
return;
}
if _e503 {
e = (((_e482 + (_e485 * _e535)) - vec2(_e528)) + vec2<f32>(1f, 1f));
let _e720 = e[0u];
let _e722 = e[1u];
if (max(_e720, _e722) > 0f) {
swT = _e535;
swQ = select(2i, 6i, (_e516 < 0f));
let _e727 = e[0u];
let _e728 = e[1u];
swAx = select(1i, 0i, (_e727 > _e728));
let _e731 = swAx;
let _e733 = sg[_e731];
swSg = _e733;
return;
}
}
local_8 = (_e516 + ((_e502 * 2f) - 1f));
continue;
} else {
break;
}
continuing {
let _e744 = local_8;
phi_5615_ = _e744;
let _e747 = local_9;
phi_5613_ = _e747;
phi_5612_ = (_e520 + 1i);
}
}
let _e739 = local_7;
swT = _e739;
swQ = 1i;
return;
}
fn swRip_f(w_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var s_1: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var phi_5713_: i32;
var phi_5714_: f32;
let _e429 = (*w_1);
let _e432 = given.uTime;
param_71 = (dot(_e429, vec2<f32>(0.27f, 0.2f)) + (_e432 * 0.08f));
let _e435 = swV_f((&param_71));
let _e437 = (*w_1);
param_72 = (dot(_e437, vec2<f32>(-0.26f, 0.45f)) - (_e432 * 0.1f));
let _e441 = swV_f((&param_72));
s_1 = ((vec2<f32>(0.8f, 0.6f) * _e435) + (vec2<f32>(-0.5f, 0.86f) * _e441));
let _e444 = (*w_1);
let _e449 = s_1[0u];
param_73 = ((dot(_e444, vec2<f32>(0.2f, -0.95f)) + (_e432 * 0.14f)) + (0.27f * _e449));
let _e452 = swV_f((&param_73));
let _e454 = (*w_1);
let _e459 = s_1[1u];
param_74 = ((dot(_e454, vec2<f32>(1.3f, -0.26f)) - (_e432 * 0.17f)) + (0.2f * _e459));
let _e462 = swV_f((&param_74));
let _e465 = s_1;
let _e468 = given.uMid;
let _e472 = given.uMic;
s_1 = ((_e465 + ((vec2<f32>(0.1f, -0.6f) * _e452) + (vec2<f32>(0.5f, -0.1f) * _e462))) * (0.016f * ((0.5f + (0.6f * _e468)) + (1.2f * _e472))));
phi_5713_ = 0i;
loop {
let _e478 = phi_5713_;
if (_e478 < 2i) {
if (_e478 == 0i) {
let _e482 = given.uHits;
phi_5714_ = _e482;
} else {
let _e484 = given.uCue;
phi_5714_ = _e484;
}
let _e486 = phi_5714_;
let _e487 = (*w_1);
let _e488 = swB;
let _e494 = ((_e487 - select(vec2<f32>(-0.6f, 0.3f), vec2<f32>(1.5f, 0.4f), vec2(_e488))) + (vec2<f32>(2f, -0.6f) * f32(_e478)));
let _e496 = (length(_e494) + 0.001f);
let _e499 = (_e496 - ((1f - _e486) * 5f));
let _e500 = (_e499 * 3.2f);
param_75 = (_e499 * 0.96000004f);
let _e504 = swV_f((&param_75));
param_76 = (_e500 * _e500);
let _e507 = swD_f((&param_76));
let _e511 = s_1;
s_1 = (_e511 + (((((_e494 / vec2(_e496)) * _e504) * _e507) * _e486) * 0.2f));
continue;
} else {
break;
}
continuing {
phi_5713_ = (_e478 + 1i);
}
}
let _e514 = s_1;
return _e514;
}
fn swView_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var pitch: vec2<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var q_3: vec2<f32>;
var d_5: vec3<f32>;
var o_3: vec3<f32>;
var tint: vec3<f32>;
var add: vec3<f32>;
var w_2: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var sl: vec2<f32>;
var param_88: vec3<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var g: vec3<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: f32;
var param_104: f32;
var param_105: vec3<f32>;
var q_4: vec2<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: i32;
var param_128: f32;
var param_129: f32;
var param_130: vec3<f32>;
var q_5: vec2<f32>;
var param_131: f32;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: vec3<f32>;
var param_140: f32;
var param_141: f32;
var phi_5931_: vec3<f32>;
var phi_5932_: f32;
var phi_5933_: f32;
var phi_5934_: f32;
var phi_5936_: vec3<f32>;
var phi_5935_: vec3<f32>;
var phi_5937_: vec3<f32>;
var phi_5940_: f32;
var phi_6159_: vec3<f32>;
var phi_6126_: vec3<f32>;
var phi_6102_: vec3<f32>;
var phi_6070_: f32;
var phi_6055_: vec3<f32>;
var phi_6032_: vec3<f32>;
var phi_6010_: vec4<f32>;
var phi_5951_: vec2<f32>;
var phi_5938_: i32;
var phi_5944_: f32;
var phi_3735_: bool;
var phi_3745_: bool;
var phi_3746_: bool;
var phi_5945_: f32;
var phi_5946_: vec2<f32>;
var phi_5966_: f32;
var phi_5967_: f32;
var phi_5968_: vec3<f32>;
var phi_5969_: f32;
var phi_5970_: f32;
var phi_5991_: f32;
var phi_6272_: vec2<f32>;
var phi_6208_: vec3<f32>;
var phi_5990_: f32;
var phi_5981_: bool;
var phi_4051_: bool;
var phi_5978_: f32;
var phi_4086_: bool;
var phi_4104_: bool;
var phi_6297_: vec3<f32>;
var phi_6295_: vec3<f32>;
var phi_6292_: f32;
var phi_4145_: bool;
var phi_6286_: vec4<f32>;
var phi_6022_: vec3<f32>;
var phi_4202_: bool;
var phi_6296_: vec3<f32>;
var phi_6294_: vec3<f32>;
var phi_6293_: vec3<f32>;
var phi_6291_: f32;
var phi_6290_: vec3<f32>;
var phi_6287_: vec3<f32>;
var phi_6283_: vec4<f32>;
var phi_6190_: vec3<f32>;
var local_11: f32;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: vec3<f32>;
var phi_6191_: vec3<f32>;
var phi_4241_: bool;
var phi_6198_: vec3<f32>;
var phi_6193_: vec3<f32>;
var phi_6192_: i32;
var local_16: vec3<f32>;
var phi_6200_: vec3<f32>;
var phi_4600_: bool;
var phi_6202_: vec3<f32>;
var phi_6201_: vec3<f32>;
var local_17: vec2<f32>;
var local_18: vec3<f32>;
let _e500 = given.uTravel;
let _e501 = (_e500 * 0.0032f);
let _e504 = given.uRes[1u];
let _e505 = (1f / _e504);
let _e506 = swB;
let _e507 = select(0.95f, 0.8f, _e506);
let _e508 = swS;
let _e509 = swY;
let _e510 = swH;
let _e513 = ((_e508 + (_e509 / _e510)) - 0.85f);
let _e514 = swN;
let _e517 = swH;
let _e518 = ((0.2f - _e514) * _e517);
let _e519 = swB;
if _e519 {
param_77 = _e501;
let _e520 = swV_f((&param_77));
let _e523 = swY;
param_78 = (_e500 * 0.00256f);
let _e526 = swV_f((&param_78));
phi_5931_ = vec3<f32>((-1.9f + (0.25f * _e520)), (_e523 + 0.62f), (-5f + (0.3f * _e526)));
} else {
param_79 = (_e501 + 0.25f);
let _e531 = swV_f((&param_79));
param_80 = (_e500 * 0.0022399998f);
let _e535 = swV_f((&param_80));
phi_5931_ = vec3<f32>((-4f + (1.6f * _e531)), (4.9f + (0.2f * _e535)), -22.6f);
}
let _e540 = phi_5931_;
ro = _e540;
let _e541 = swB;
pitch = select(vec2<f32>(0.829f, 0.5592f), vec2<f32>(0.966f, -0.2588f), vec2(_e541));
let _e546 = given.uOwn[6i];
phi_5940_ = 0f;
if (_e546 != 0f) {
let _e548 = abs(_e546);
let _e549 = swB;
if _e549 {
phi_5932_ = mix(-0.2618f, select(-0.02f, -0.1f, (_e546 < 0f)), _e548);
} else {
phi_5932_ = mix(0.5934f, select(-0.16f, 1.5f, (_e546 < 0f)), _e548);
}
let _e557 = phi_5932_;
pitch = vec2<f32>(cos(_e557), sin(_e557));
let _e561 = swB;
if _e561 {
phi_5934_ = (select(0.1f, 2.7216f, (_e546 < 0f)) * _e548);
} else {
if (_e546 < 0f) {
phi_5933_ = 0f;
} else {
phi_5933_ = (0.8f * _e548);
}
let _e568 = phi_5933_;
phi_5934_ = _e568;
}
let _e570 = phi_5934_;
let _e571 = swB;
if _e571 {
if (_e546 < 0f) {
param_81 = _e501;
let _e573 = swV_f((&param_81));
let _e576 = swY;
phi_5936_ = vec3<f32>((0.9f + (0.3f * _e573)), (_e576 + 1.75f), 4.3f);
} else {
param_82 = _e501;
let _e579 = swV_f((&param_82));
let _e582 = swY;
phi_5936_ = vec3<f32>((0.6f + (0.5f * _e579)), (_e582 + 1.55f), -0.55f);
}
let _e586 = phi_5936_;
phi_5937_ = _e586;
} else {
if (_e546 < 0f) {
param_83 = (_e501 + 0.25f);
let _e589 = swV_f((&param_83));
param_84 = (_e500 * 0.0022399998f);
let _e592 = swV_f((&param_84));
phi_5935_ = vec3<f32>((0.5f * _e589), (13f + (0.4f * _e592)), -0.6f);
} else {
let _e596 = (_e513 * -0.62f);
param_85 = (_e501 + 0.25f);
let _e598 = swV_f((&param_85));
let _e601 = swY;
phi_5935_ = vec3<f32>((_e596 + (0.6f * _e598)), (_e601 + 3.4f), _e596);
}
let _e605 = phi_5935_;
phi_5937_ = _e605;
}
let _e607 = phi_5937_;
let _e608 = ro;
ro = mix(_e608, _e607, vec3(_e548));
phi_5940_ = _e570;
}
let _e612 = phi_5940_;
phi_6159_ = vec3<f32>();
phi_6126_ = vec3<f32>();
phi_6102_ = vec3<f32>(0f, 0f, 0f);
phi_6070_ = 0f;
phi_6055_ = vec3<f32>(0f, 0f, 0f);
phi_6032_ = vec3<f32>(0f, 0f, 0f);
phi_6010_ = vec4<f32>(-9f, -9f, -9f, -9f);
phi_5951_ = vec2<f32>(0f, 0f);
phi_5938_ = 0i;
loop {
let _e614 = phi_6159_;
let _e616 = phi_6126_;
let _e618 = phi_6102_;
let _e620 = phi_6070_;
let _e622 = phi_6055_;
let _e624 = phi_6032_;
let _e626 = phi_6010_;
let _e628 = phi_5951_;
let _e630 = phi_5938_;
local_11 = _e620;
local_12 = _e616;
local_13 = _e614;
local_14 = _e620;
local_15 = _e618;
phi_6190_ = _e622;
if (_e630 < 2i) {
let _e632 = (_e630 == 0i);
let _e633 = (*p_6);
q_3 = (_e633 + (select(vec2<f32>(0.25f, -0.12f), vec2<f32>(-0.25f, 0.12f), vec2(_e632)) * _e505));
let _e639 = q_3[0u];
let _e641 = q_3[1u];
let _e643 = pitch[0u];
let _e646 = pitch[1u];
let _e649 = q_3[1u];
let _e650 = pitch[1u];
let _e652 = pitch[0u];
let _e656 = normalize(vec3<f32>(_e639, ((_e641 * _e643) - (_e507 * _e646)), ((_e649 * _e650) + (_e507 * _e652))));
d_5 = _e656;
let _e657 = ro;
o_3 = _e657;
tint = vec3<f32>(0f, 0f, 0f);
add = vec3<f32>(0f, 0f, 0f);
let _e659 = (mat2x2<f32>(vec2<f32>(0.995f, 0.0998f), vec2<f32>(-0.0998f, 0.995f)) * _e656.xz);
d_5[0u] = _e659.x;
d_5[2u] = _e659.y;
if (_e612 != 0f) {
let _e665 = cos(_e612);
let _e666 = sin(_e612);
let _e671 = d_5;
let _e673 = (mat2x2<f32>(vec2<f32>(_e665, -(_e666)), vec2<f32>(_e666, _e665)) * _e671.xz);
d_5[0u] = _e673.x;
d_5[2u] = _e673.y;
}
let _e677 = d_5[1u];
if (_e677 < -0.0001f) {
let _e679 = swY;
let _e681 = ro[1u];
let _e683 = d_5[1u];
phi_5944_ = ((_e679 - _e681) / _e683);
} else {
phi_5944_ = 1000000000f;
}
let _e686 = phi_5944_;
swPx = (_e505 / _e507);
let _e688 = ro;
let _e689 = d_5;
let _e692 = (_e688 + (_e689 * min(_e686, 999f)));
w_2 = _e692;
let _e694 = w_2[0u];
let _e697 = w_2[2u];
let _e700 = (max(abs(_e694), abs(_e697)) - _e513);
let _e703 = ((_e686 < 999f) && (_e700 < 0.95f));
phi_3746_ = _e703;
if _e703 {
let _e704 = swB;
let _e705 = !(_e704);
phi_3735_ = _e705;
if !(_e705) {
let _e707 = w_2[2u];
phi_3735_ = (_e707 < 4.6f);
}
let _e710 = phi_3735_;
phi_3745_ = _e710;
if !(_e710) {
let _e712 = w_2[0u];
let _e715 = swHf;
phi_3745_ = (abs((_e712 - 0.6f)) > _e715);
}
let _e718 = phi_3745_;
phi_3746_ = _e718;
}
let _e720 = phi_3746_;
phi_6272_ = _e628;
phi_6208_ = vec3<f32>(0f, 0f, 0f);
phi_5990_ = _e686;
phi_5981_ = false;
if _e720 {
let _e721 = swB;
if _e721 {
phi_5945_ = 0.3f;
} else {
let _e722 = d_5[1u];
phi_5945_ = -(_e722);
}
let _e725 = phi_5945_;
param_86 = vec3<f32>(0f, _e725, 0f);
let _e727 = swSky_f((&param_86));
let _e728 = (_e700 < 0f);
phi_5946_ = _e628;
if _e632 {
param_87 = _e692.xz;
let _e730 = swRip_f((&param_87));
phi_5946_ = _e730;
}
let _e732 = phi_5946_;
let _e733 = swB;
if _e733 {
phi_5966_ = (1f / (1f + (0.25f * _e686)));
} else {
phi_5966_ = 0.45f;
}
let _e738 = phi_5966_;
sl = (_e732 * _e738);
let _e740 = d_5[1u];
let _e743 = (1f - clamp(-(_e740), 0f, 1f));
let _e744 = swB;
if _e744 {
phi_5967_ = (0.12f + (((0.8f * _e743) * _e743) * _e743));
} else {
phi_5967_ = 0.2f;
}
let _e750 = phi_5967_;
param_88 = _e692;
let _e751 = swRim_f((&param_88));
let _e752 = swNgt;
let _e754 = mix(vec3<f32>(0.03f, 0.15f, 0.065f), vec3<f32>(0.01f, 0.025f, 0.03f), vec3(_e752));
let _e757 = given.uCue;
tint = ((vec3<f32>(0.7f, 0.92f, 0.78f) * _e750) * (1f - (0.5f * _e757)));
let _e763 = given.uOwn[7i];
phi_5968_ = _e754;
if (_e763 < 0f) {
let _e765 = swGlo;
let _e766 = _e692.xz;
param_89 = (_e766 * 0.8f);
let _e768 = swNet_f((&param_89));
let _e773 = swB;
param_90 = (dot(_e766, _e766) * select(0.05f, 0.02f, _e773));
let _e776 = swD_f((&param_90));
phi_5968_ = mix(_e754, ((_e765 * (0.35f + (0.35f * _e768))) * (0.6f + (0.4f * _e776))), vec3((-0.9f * _e763)));
}
let _e784 = phi_5968_;
let _e787 = min(_e763, 0f);
let _e795 = swB;
if _e795 {
let _e796 = w_2[2u];
param_91 = (abs((_e796 - 1f)) * 0.5f);
let _e800 = swD_f((&param_91));
phi_5969_ = (0.2f * _e800);
} else {
phi_5969_ = 0.4f;
}
let _e803 = phi_5969_;
add = (((_e784 * (1f - _e750)) * ((0.4f + (_e751 * (1f + _e787))) - (0.6f * _e787))) + ((_e727 * _e757) * _e803));
let _e806 = _e692.xz;
let _e810 = given.uHits;
let _e814 = ((length((_e806 - vec2<f32>(-0.6f, 0.3f))) - ((1f - _e810) * 5f)) * 2.4f);
let _e815 = swB;
if !(_e815) {
let _e818 = swSun;
param_92 = (_e814 * _e814);
let _e823 = swD_f((&param_92));
let _e825 = add;
add = (_e825 + ((((_e727 * 0.4f) + (_e818 * 0.12f)) * _e810) * _e823));
}
let _e827 = swB;
let _e832 = given.uTime;
param_93 = (_e832 * 0.005f);
let _e834 = swV_f((&param_93));
param_94 = (_e832 * 0.0037f);
let _e837 = swV_f((&param_94));
let _e842 = swB;
param_95 = 0.04f;
param_96 = (length((((mat2x2<f32>(vec2<f32>(0.82f, 0.57f), vec2<f32>(-0.57f, 0.82f)) * ((_e806 - select(vec2<f32>(0.6f, -1f), vec2<f32>(-1.2f, -1.4f), vec2(_e827))) - vec2<f32>((0.4f * _e834), (0.3f * _e837)))) * select(1f, 3f, _e842)) * vec2<f32>(1f, 2.2f))) - 0.34f);
let _e848 = swIn_f((&param_95), (&param_96));
let _e849 = add;
let _e850 = swSun;
let _e854 = swAmb;
add = mix(_e849, (vec3<f32>(0.75f, 0.3f, 0.06f) * (((_e850 * 0.4f) * (0.3f + _e751)) + _e854)), vec3(_e848));
let _e860 = tint;
tint = (_e860 * (1f - _e848));
let _e862 = swRaw;
let _e863 = swAmb;
let _e865 = swSun;
let _e870 = swB;
let _e873 = swB;
if _e873 {
phi_5970_ = 1f;
} else {
let _e874 = w_2[2u];
phi_5970_ = smoothstep(-1f, 3f, _e874);
}
let _e877 = phi_5970_;
phi_5991_ = _e686;
if _e728 {
let _e880 = d_5;
let _e882 = sl[0u];
let _e885 = sl[1u];
d_5 = reflect(_e880, normalize(vec3<f32>(-(_e882), 1f, -(_e885))));
let _e890 = d_5[1u];
d_5[1u] = max(_e890, 0.01f);
let _e892 = w_2[0u];
let _e893 = swY;
let _e895 = w_2[2u];
o_3 = vec3<f32>(_e892, (_e893 + 0.01f), _e895);
let _e897 = swB;
let _e899 = swPx;
swPx = (_e899 * select(6f, 1.5f, _e897));
phi_5991_ = 1000000000f;
}
let _e902 = phi_5991_;
phi_6272_ = _e732;
phi_6208_ = mix(_e727, ((_e862 * ((_e863 * 0.5f) + ((_e865 * 0.35f) * _e751))) * select(1f, 0.45f, _e870)), vec3(_e877));
phi_5990_ = _e902;
phi_5981_ = _e728;
}
let _e904 = phi_6272_;
let _e906 = phi_6208_;
let _e908 = phi_5990_;
let _e910 = phi_5981_;
let _e911 = swB;
local_17 = _e904;
phi_4051_ = _e911;
if _e911 {
let _e912 = d_5[2u];
phi_4051_ = (_e912 > 0.001f);
}
let _e915 = phi_4051_;
if _e915 {
let _e917 = o_3[2u];
let _e919 = d_5[2u];
phi_5978_ = ((4.6f - _e917) / _e919);
} else {
phi_5978_ = -1f;
}
let _e922 = phi_5978_;
let _e923 = o_3;
let _e924 = d_5;
g = (_e923 + (_e924 * max(_e922, 0f)));
let _e928 = tint;
let _e929 = vec3(_e910);
let _e930 = select(vec3<f32>(1f, 1f, 1f), _e928, _e929);
let _e931 = (_e922 > 0f);
phi_4086_ = _e931;
if _e931 {
let _e933 = g[0u];
let _e936 = swHf;
phi_4086_ = (abs((_e933 - 0.6f)) < _e936);
}
let _e939 = phi_4086_;
phi_4104_ = _e939;
if _e939 {
let _e941 = g[1u];
let _e944 = g[0u];
phi_4104_ = (_e941 < ((_e518 + 4.5f) + max(0f, (0.3f - (abs((fract((_e944 * 2f)) - 0.5f)) * 0.55f)))));
}
let _e955 = phi_4104_;
if _e955 {
phi_6297_ = _e614;
phi_6295_ = _e616;
phi_6292_ = _e620;
if (_e620 == 0f) {
let _e957 = o_3;
let _e958 = d_5;
phi_6297_ = _e958;
phi_6295_ = _e957;
phi_6292_ = _e922;
}
let _e960 = phi_6297_;
let _e962 = phi_6295_;
let _e964 = phi_6292_;
let _e966 = add;
phi_6296_ = _e960;
phi_6294_ = _e962;
phi_6293_ = (_e618 + _e930);
phi_6291_ = _e964;
phi_6290_ = (_e622 + select(vec3<f32>(0f, 0f, 0f), _e966, _e929));
phi_6287_ = _e624;
phi_6283_ = _e626;
continue;
}
let _e969 = o_3;
param_97 = _e969;
let _e970 = d_5;
param_98 = _e970;
swTrace_f((&param_97), (&param_98));
let _e971 = swT;
let _e973 = swQ;
let _e975 = ((_e971 > _e908) && (_e973 != 6i));
phi_4145_ = _e975;
if _e975 {
let _e977 = tint[0u];
let _e979 = add[0u];
phi_4145_ = ((_e977 + _e979) > 0f);
}
let _e983 = phi_4145_;
if _e983 {
let _e984 = tint;
let _e986 = add;
phi_6296_ = _e614;
phi_6294_ = _e616;
phi_6293_ = _e618;
phi_6291_ = _e620;
phi_6290_ = (_e622 + ((_e906 * _e984) + _e986));
phi_6287_ = _e624;
phi_6283_ = _e626;
continue;
}
let _e989 = swQ;
let _e991 = swAx;
let _e996 = swK;
let _e997 = swC;
let _e998 = swSg;
let _e999 = vec4<f32>((f32(((_e989 * 2i) + _e991)) + select(0f, 20f, _e910)), _e996, _e997, _e998);
phi_6286_ = _e626;
phi_6022_ = _e624;
if any((_e999 != _e626)) {
let _e1002 = o_3;
param_99 = _e1002;
let _e1003 = d_5;
param_100 = _e1003;
let _e1004 = swHue_f((&param_99), (&param_100));
phi_6286_ = _e999;
phi_6022_ = _e1004;
}
let _e1006 = phi_6286_;
let _e1008 = phi_6022_;
let _e1010 = add;
let _e1012 = ((_e1008 * _e930) + select(vec3<f32>(0f, 0f, 0f), _e1010, _e929));
let _e1013 = (_e622 + _e1012);
phi_4202_ = _e632;
if _e632 {
let _e1014 = swOk;
let _e1015 = swPx;
let _e1016 = swT;
phi_4202_ = (_e1014 > (_e1015 * _e1016));
}
let _e1020 = phi_4202_;
if _e1020 {
phi_6190_ = (_e1013 + _e1012);
break;
}
phi_6296_ = _e614;
phi_6294_ = _e616;
phi_6293_ = _e618;
phi_6291_ = _e620;
phi_6290_ = _e1013;
phi_6287_ = _e1008;
phi_6283_ = _e1006;
continue;
} else {
break;
}
continuing {
let _e1023 = phi_6296_;
let _e1025 = phi_6294_;
let _e1027 = phi_6293_;
let _e1029 = phi_6291_;
let _e1031 = phi_6290_;
let _e1033 = phi_6287_;
let _e1035 = phi_6283_;
phi_6159_ = _e1023;
phi_6126_ = _e1025;
phi_6102_ = _e1027;
phi_6070_ = _e1029;
phi_6055_ = _e1031;
phi_6032_ = _e1033;
phi_6010_ = _e1035;
let _e1416 = local_17;
phi_5951_ = _e1416;
phi_5938_ = (_e630 + 1i);
}
}
let _e1038 = phi_6190_;
let _e1040 = local_11;
phi_6191_ = _e1038;
if (_e1040 > 0f) {
swPx = (_e505 / _e507);
let _e1044 = local_12;
param_101 = _e1044;
let _e1046 = local_13;
param_102 = _e1046;
let _e1048 = local_14;
param_103 = _e1048;
param_104 = _e518;
let _e1049 = swGal_f((&param_101), (&param_102), (&param_103), (&param_104));
let _e1051 = local_15;
phi_6191_ = (_e1038 + (_e1051 * _e1049));
}
let _e1055 = phi_6191_;
param_105 = (_e1055 * 0.5f);
let _e1057 = screenOf_f((&param_105));
let _e1058 = swB;
phi_4241_ = _e1058;
if _e1058 {
phi_4241_ = (_e546 < 0f);
}
let _e1061 = phi_4241_;
phi_6200_ = _e1057;
if _e1061 {
let _e1062 = (*p_6);
param_106 = _e501;
let _e1069 = swV_f((&param_106));
let _e1073 = ((_e1062 * mix(0.2f, 1f, -(_e546))) + vec2<f32>(((-0.16f - (0.39f * (1f + _e546))) - (0.03f * _e1069)), 0.5f));
q_4 = _e1073;
let _e1075 = q_4[0u];
let _e1076 = q_4[0u];
let _e1081 = (_e1075 - (0.78f * floor(((_e1076 * 1.2820513f) + 0.5f))));
let _e1083 = q_4[1u];
let _e1084 = (_e1083 * 1.26f);
let _e1087 = clamp(((_e1084 - 0.8f) * 2.7777777f), 0f, 1f);
param_107 = (_e1073 * vec2<f32>(9f, 5f));
let _e1089 = noise_f((&param_107));
param_108 = (_e1073 * vec2<f32>(150f, 110f));
let _e1091 = noise_f((&param_108));
param_109 = (_e1073 * 37f);
let _e1094 = noise_f((&param_109));
let _e1096 = (_e1091 + _e1094);
param_110 = 0.012f;
param_111 = (_e1084 - 0.2f);
let _e1104 = swIn_f((&param_110), (&param_111));
param_112 = 0.004f;
param_113 = (_e1084 - 0.12f);
let _e1108 = swIn_f((&param_112), (&param_113));
param_114 = 0.004f;
param_115 = (abs((abs((_e1084 - 0.55f)) - 0.09f)) - 0.02f);
let _e1116 = swIn_f((&param_114), (&param_115));
param_116 = _e505;
param_117 = (abs(_e1081) - ((((0.062f + (((0.31f * _e1087) * _e1087) * sqrt(_e1087))) + (0.028f * _e1104)) + (0.02f * _e1108)) + (0.01f * _e1116)));
let _e1121 = swIn_f((&param_116), (&param_117));
param_118 = _e505;
param_119 = (1.17f - _e1084);
let _e1123 = swIn_f((&param_118), (&param_119));
let _e1124 = q_4[0u];
param_120 = _e505;
param_121 = (_e1084 - 0.145f);
let _e1136 = swIn_f((&param_120), (&param_121));
param_122 = _e505;
param_123 = (((abs((fract((_e1124 * 10.256411f)) - 0.5f)) * 0.08f) + (abs((_e1084 - 0.085f)) * 0.35f)) - 0.032f);
let _e1138 = swIn_f((&param_122), (&param_123));
param_124 = _e505;
param_125 = (0.112f - _e1084);
let _e1140 = swIn_f((&param_124), (&param_125));
let _e1144 = clamp((_e1081 * 13.333333f), -1f, 1f);
let _e1146 = (_e1121 * (1f - _e1123));
let _e1148 = q_4[0u];
let _e1157 = swRaw;
let _e1165 = given.uOwn[5i];
let _e1170 = mix((_e1157 * ((0.6f + (0.5f * _e1089)) + (_e1096 * 0.15f))), vec3<f32>(0.13f, 0.25f, 0.06f), vec3((max(_e1165, 0f) * smoothstep(0.5f, 0.75f, _e1089))));
let _e1173 = given.uOwn[7i];
phi_6198_ = _e1170;
if (_e1173 > 0f) {
let _e1177 = (floor((_e1083 * 11.34f)) + 2f);
let _e1185 = given.uKind[i32((_e1177 - (floor((_e1177 / 5f)) * 5f)))];
phi_6198_ = mix(_e1170, (((_e1185 * _e1185) * 0.8f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((0.7f * _e1173)));
}
let _e1193 = phi_6198_;
let _e1194 = swAmb;
let _e1196 = swBnc;
param_126 = (_e1073 * 3f);
let _e1198 = swNet_f((&param_126));
let _e1203 = swSun;
let _e1210 = swAmb;
let _e1216 = swGlo;
phi_6193_ = (((((_e1194 * 0.1f) + (_e1196 * (0.5f + (0.5f * _e1198)))) + (((_e1203 * _e1146) * 0.3f) * smoothstep(0.55f, 1f, -(_e1144)))) + (((_e1210 * _e1146) * 0.25f) * smoothstep(0.6f, 1f, _e1144))) + ((_e1216 * 0.17f) * (1f - (_e1083 * 1.008f))));
phi_6192_ = 0i;
loop {
let _e1223 = phi_6193_;
let _e1225 = phi_6192_;
local_16 = _e1223;
if (_e1225 < 5i) {
let _e1229 = given.uKind[_e1225];
param_127 = _e1225;
let _e1230 = swKd_f((&param_127));
let _e1233 = q_4[0u];
let _e1236 = (0.4f * f32(_e1225));
let _e1238 = q_4[0u];
param_128 = ((((_e1233 - 0.8f) + _e1236) * ((_e1238 - 0.8f) + _e1236)) * 12f);
let _e1243 = swD_f((&param_128));
let _e1246 = given.uEnergy;
local_18 = (_e1223 + ((((_e1229 * _e1230) * 0.1f) * _e1243) * (0.5f + _e1246)));
continue;
} else {
break;
}
continuing {
let _e1463 = local_18;
phi_6193_ = _e1463;
phi_6192_ = (_e1225 + 1i);
}
}
let _e1252 = given.uKeys;
let _e1253 = swNgt;
let _e1258 = vec2<f32>(_e1081, (_e1084 - 0.95f));
param_129 = (dot(_e1258, _e1258) * 20f);
let _e1261 = swD_f((&param_129));
let _e1265 = local_16;
param_130 = (((_e1193 * (1f - ((0.4f * _e1123) * smoothstep(0.1f, 0.3f, abs((fract((_e1148 * 17.948719f)) - 0.5f)))))) * (_e1265 + (((vec3<f32>(1.6f, 0.8f, 0.25f) * (_e1252 + (0.35f * _e1253))) * _e1261) * 0.5f))) * 0.8f);
let _e1270 = screenOf_f((&param_130));
phi_6200_ = mix(_e1057, _e1270, vec3(max(max(_e1121, _e1123), (_e1136 * max(_e1138, _e1140)))));
}
let _e1276 = phi_6200_;
let _e1277 = swB;
let _e1278 = !(_e1277);
phi_4600_ = _e1278;
if _e1278 {
phi_4600_ = (abs(_e546) < 0.9f);
}
let _e1282 = phi_4600_;
phi_6201_ = _e1276;
if _e1282 {
let _e1283 = (*p_6);
param_131 = (_e501 + 0.25f);
let _e1285 = swV_f((&param_131));
let _e1293 = (mat2x2<f32>(vec2<f32>(0.921f, 0.389f), vec2<f32>(-0.389f, 0.921f)) * (_e1283 - vec2<f32>((-0.6f + (0.02f * _e1285)), (-0.45f - (1.2f * abs(_e546))))));
q_5 = _e1293;
param_132 = (_e1293 * vec2<f32>(34f, 60f));
let _e1295 = noise_f((&param_132));
param_133 = ((_e1293 * 11f) + vec2<f32>(3f, 3f));
let _e1298 = noise_f((&param_133));
let _e1300 = q_5[1u];
let _e1303 = q_5[0u];
param_134 = vec2<f32>((_e1303 * 26f), 4f);
let _e1306 = noise_f((&param_134));
let _e1309 = q_5[0u];
param_135 = 0.004f;
param_136 = (abs((_e1309 + 0.17f)) - 0.085f);
let _e1313 = swIn_f((&param_135), (&param_136));
let _e1316 = q_5[0u];
param_137 = 0.004f;
param_138 = (abs((_e1316 + 0.17f)) - 0.045f);
let _e1320 = swIn_f((&param_137), (&param_138));
let _e1322 = ((((_e1300 - 0.012f) - (0.006f * _e1306)) - (0.05f * _e1313)) - (0.035f * _e1320));
phi_6202_ = _e1276;
if (_e1322 < 0.01f) {
let _e1324 = q_5[1u];
let _e1325 = smoothstep(-0.052f, -0.048f, _e1324);
let _e1327 = q_5[0u];
let _e1329 = q_5[1u];
let _e1338 = swRaw;
let _e1344 = (0.5f * (1f - _e1325));
let _e1345 = q_5[1u];
let _e1359 = given.uOwn[5i];
let _e1367 = swAmb;
let _e1370 = swAmb;
let _e1373 = swBnc;
let _e1378 = swSun;
let _e1385 = q_5[1u];
param_139 = (mix(((_e1338 * ((0.5f + (0.4f * _e1295)) + (0.4f * _e1298))) * (1f - (_e1344 * (1f - smoothstep(0.001f, 0.005f, min((abs((fract(((_e1327 * 5f) + (0.5f * floor((_e1329 * 16f))))) - 0.5f)) * 0.2f), (abs((fract((_e1345 * 16f)) - 0.5f)) * 0.06f))))))), vec3<f32>(0.8f, 0.84f, 0.95f), vec3(((max(-(_e1359), 0f) * _e1325) * smoothstep(-0.04f, -0.015f, _e1322)))) * ((((vec3(dot(_e1367, vec3<f32>(0.1f, 0.1f, 0.1f))) + (_e1370 * 0.06f)) + (_e1373 * 0.4f)) * (1f - _e1344)) + ((((_e1378 * 0.22f) * smoothstep(-0.012f, 0f, _e1322)) * (0.3f + (0.7f * _e1295))) * step(0f, (_e1385 + 0.01f)))));
let _e1391 = screenOf_f((&param_139));
param_140 = _e505;
param_141 = _e1322;
let _e1392 = swIn_f((&param_140), (&param_141));
phi_6202_ = mix(_e1276, _e1391, vec3(_e1392));
}
let _e1396 = phi_6202_;
phi_6201_ = _e1396;
}
let _e1398 = phi_6201_;
return _e1398;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var phi_6298_: f32;
var phi_6299_: vec3<f32>;
let _e426 = given.uVar;
swB = (_e426 > 0.5f);
let _e430 = given.uOwn[0i];
let _e431 = max(_e430, 0f);
swNgt = max(-(_e430), 0f);
let _e436 = given.uOwn[4i];
swH = (1.2f * (1f + (0.3f * _e436)));
let _e442 = given.uOwn[3i];
swP = (1.9f - (_e442 * (0.8f - (0.17f * _e442))));
let _e447 = swP;
swF = ((0.5f * _e447) - 0.13f);
let _e450 = swH;
let _e451 = swF;
swG = (_e450 / _e451);
let _e453 = swB;
swS = select(22f, 15f, _e453);
let _e455 = swB;
swN = select(17f, 9f, _e455);
let _e458 = given.uCue;
let _e463 = given.uDrone;
let _e466 = given.uPad;
let _e473 = given.uOwn[2i];
let _e477 = ((smoothstep(0.05f, 0.95f, ((0.6f * _e463) + (0.4f * _e466))) * 1.8f) + (_e473 * select(5f, 3f, (_e473 < 0f))));
let _e478 = swB;
phi_6298_ = _e477;
if _e478 {
phi_6298_ = (_e477 * 0.28f);
}
let _e481 = phi_6298_;
let _e482 = swN;
let _e485 = given.uTime;
param_142 = (_e485 * 0.008f);
let _e487 = swV_f((&param_142));
let _e491 = swB;
let _e496 = swH;
swY = (-(((((_e482 - _e481) - (0.25f * _e487)) - 0.4f) - (select(0.5f, 0.2f, _e491) * ((4f * _e458) * (1f - _e458))))) * _e496);
param_143 = (_e485 * 0.002f);
let _e499 = swV_f((&param_143));
let _e505 = given.uLoop;
let _e509 = (((0.1f * _e499) + (0.16f * (_e466 - 0.4f))) + (0.05f * cos((6.2831855f * _e505))));
let _e510 = swB;
swL = normalize(vec3<f32>(((select(-0.75f, -0.95f, _e510) - (0.5f * _e509)) - (0.25f * _e431)), (0.58f - (0.12f * _e431)), (-0.3f + (0.3f * _e509))));
let _e522 = vec3(_e431);
let _e524 = swNgt;
let _e528 = given.uTone;
swSun = (mix(mix(vec3<f32>(3.3f, 2.65f, 1.85f), vec3<f32>(4.4f, 2f, 0.8f), _e522), vec3<f32>(0.4f, 0.55f, 0.85f), vec3(_e524)) * (0.85f + (0.3f * _e528)));
let _e533 = swNgt;
swAmb = mix(mix(vec3<f32>(0.06f, 0.22f, 0.74f), vec3<f32>(0.3f, 0.2f, 0.46f), _e522), vec3<f32>(0.03f, 0.05f, 0.13f), vec3(_e533));
let _e536 = swSun;
swBnc = (_e536 * vec3<f32>(0.05f, 0.032f, 0.018f));
let _e540 = given.uOwn[1i];
swRaw = mix(vec3<f32>(0.74f, 0.46f, 0.19f), select(vec3<f32>(0.42f, 0.12f, 0.08f), vec3<f32>(0.84f, 0.81f, 0.76f), vec3((_e540 < 0f))), vec3(abs(_e540)));
let _e548 = swNgt;
swHz = mix(mix(vec3<f32>(1.9f, 1.75f, 1.45f), vec3<f32>(1.8f, 0.85f, 0.5f), _e522), vec3<f32>(0.04f, 0.06f, 0.13f), vec3(_e548));
let _e551 = swP;
swHf = ((1.96f * _e551) + 0.13f);
let _e556 = given.uOwn[7i];
if (_e556 < 0f) {
let _e561 = given.uKind[1i];
let _e569 = given.uLevel;
let _e573 = swNgt;
phi_6299_ = ((((((_e561 * _e561) * 1.6f) + vec3<f32>(0.04f, 0.04f, 0.04f)) * -(_e556)) * ((0.55f + (0.7f * _e466)) + (0.3f * _e569))) * mix(1.8f, 1f, _e573));
} else {
phi_6299_ = vec3<f32>(0f, 0f, 0f);
}
let _e577 = phi_6299_;
swGlo = _e577;
let _e578 = (*p_7);
param_144 = _e578;
let _e579 = swView_f((&param_144));
return _e579;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e422 = (*a_2);
let _e423 = cos(_e422);
let _e424 = (*a_2);
let _e425 = sin(_e424);
return mat2x2<f32>(vec2<f32>(_e423, -(_e425)), vec2<f32>(_e425, _e423));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_145: f32;
var phi_6300_: f32;
let _e425 = given.uStand[0u];
param_145 = _e425;
let _e426 = rot_f((&param_145));
let _e427 = (*p_8);
(*p_8) = (_e426 * _e427);
let _e431 = given.uBend[0u];
if (_e431 > 1.5f) {
let _e433 = (6.2831855f / _e431);
let _e434 = (*p_8);
let _e435 = length(_e434);
if (_e435 > 0.00001f) {
let _e438 = (*p_8)[1u];
let _e440 = (*p_8)[0u];
phi_6300_ = atan2(_e438, _e440);
} else {
phi_6300_ = 0f;
}
let _e443 = phi_6300_;
let _e450 = abs(((_e443 - (floor((_e443 / _e433)) * _e433)) - (3.1415927f / _e431)));
(*p_8) = (vec2<f32>(cos(_e450), sin(_e450)) * _e435);
}
let _e457 = given.uBend[1u];
let _e459 = (*p_8);
let _e460 = (*p_8);
let _e465 = (*p_8);
(*p_8) = (_e465 * max(0.2f, (1f + ((0.55f * _e457) * dot(_e459, _e460)))));
let _e469 = given.uBend[2u];
let _e472 = (*p_8)[1u];
let _e475 = given.uTime;
let _e479 = (*p_8)[1u];
let _e487 = (*p_8)[0u];
let _e492 = (*p_8)[0u];
let _e501 = (*p_8);
(*p_8) = (_e501 + (vec2<f32>((sin(((_e472 * 9f) + (_e475 * 0.53f))) + (0.6f * sin(((_e479 * 21f) - (_e475 * 0.71f))))), (sin(((_e487 * 8f) - (_e475 * 0.47f))) + (0.6f * sin(((_e492 * 19f) + (_e475 * 0.67f)))))) * (0.02f * _e469)));
let _e503 = (*p_8);
let _e506 = given.uStand[3u];
let _e510 = given.uStand;
return ((_e503 / vec2(_e506)) + _e510.yz);
}
fn main_1() {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: vec2<f32>;
var phi_5606_: vec2<f32>;
var phi_5607_: vec3<f32>;
let _e430 = gl_FragCoord_1[0u];
let _e433 = given.uRes[1u];
let _e435 = gl_FragCoord_1[1u];
let _e437 = gl_FragCoord_1;
let _e442 = vec4<f32>(_e430, (_e433 - _e435), _e437.z, _e437.w).xy;
let _e444 = given.uRes;
let _e448 = ((_e442 - (_e444 * 0.5f)) / vec2(_e433));
let _e450 = given.uSize;
let _e453 = (_e448 / vec2((0.5f + _e450)));
let _e455 = given.uWorld;
let _e456 = (_e455 > 0.5f);
phi_5606_ = _e453;
if _e456 {
param_146 = _e453;
let _e457 = worldStand_f((&param_146));
phi_5606_ = _e457;
}
let _e459 = phi_5606_;
param_147 = _e459;
let _e460 = render_f((&param_147));
let _e461 = max(_e460, vec3<f32>(0f, 0f, 0f));
phi_5607_ = _e461;
if _e456 {
param_148 = _e461;
param_149 = _e448;
let _e462 = worldColour_f((&param_148), (&param_149));
phi_5607_ = _e462;
}
let _e464 = phi_5607_;
param_150 = _e464;
let _e466 = given.uHue;
param_151 = _e466;
let _e467 = hueShift_f((&param_150), (&param_151));
param_152 = _e467;
let _e468 = grade_f((&param_152));
let _e470 = given.uTime;
param_153 = (_e442 + vec2((fract(_e470) * 91.7f)));
let _e475 = hash21_f((&param_153));
let _e480 = clamp((_e468 + vec3(((_e475 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e480.x, _e480.y, _e480.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
