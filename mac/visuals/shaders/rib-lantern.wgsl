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
var<private> rlB: bool;
var<private> rlH: f32;
var<private> rlA: f32;
var<private> rlYc: f32;
var<private> rlN: f32;
var<private> rlUn: f32;
var<private> rlHw: f32;
var<private> rlU: f32;
var<private> rlSagD: f32;
var<private> rlGain: f32;
var<private> rlLamp: vec3<f32>;
var<private> rlHue: vec3<f32>;
var<private> rlI: f32;
var<private> rlDye: f32;
var<private> rlRib: f32;
var<private> rlSun: vec3<f32>;
var<private> rlOut: f32;
var<private> rlTop: f32;
var<private> rlDayB: f32;
var<private> rlG: f32;
var<private> rlDay1_: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e413 = (*p);
(*p) = fract((_e413 * vec2<f32>(105.354f, 406.228f)));
let _e416 = (*p);
let _e417 = (*p);
let _e420 = (*p);
(*p) = (_e420 + vec2(dot(_e416, (_e417 + vec2<f32>(47.04f, 47.04f)))));
let _e424 = (*p)[0u];
let _e426 = (*p)[1u];
return fract((_e424 * _e426));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e413 = (*c);
let _e421 = (*c)[2u];
let _e425 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e413.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e425)) * _e421);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e415 = (*c_1);
let _e420 = (*c_1);
let _e426 = (*c_1)[2u];
let _e428 = (*c_1)[1u];
let _e431 = mix(vec4<f32>(_e415.z, _e415.y, -1f, 0.6666667f), vec4<f32>(_e420.y, _e420.z, 0f, -0.33333334f), vec4(step(_e426, _e428)));
q = _e431;
let _e434 = (*c_1)[0u];
let _e439 = (*c_1)[0u];
let _e444 = q[0u];
let _e445 = (*c_1)[0u];
r = mix(vec4<f32>(_e431.x, _e431.y, _e431.w, _e434), vec4<f32>(_e439, _e431.y, _e431.z, _e431.x), vec4(step(_e444, _e445)));
let _e450 = r[0u];
let _e452 = r[3u];
let _e454 = r[1u];
let _e456 = (_e450 - min(_e452, _e454));
let _e458 = r[2u];
let _e459 = r[3u];
let _e460 = r[1u];
let _e467 = r[0u];
let _e470 = r[0u];
return vec3<f32>(abs((_e458 + ((_e459 - _e460) / ((6f * _e456) + 0.000001f)))), (_e456 / (_e467 + 0.000001f)), _e470);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6418_: bool;
let _e417 = given.uCalm;
let _e418 = (_e417 <= 0f);
phi_6418_ = _e418;
if _e418 {
let _e420 = given.uPull;
phi_6418_ = (_e420 <= 0f);
}
let _e423 = phi_6418_;
if _e423 {
let _e424 = (*c_2);
return _e424;
}
let _e425 = (*c_2);
param = _e425;
let _e426 = gradeToHsv_f((&param));
h = _e426;
let _e428 = given.uArcMid;
let _e430 = given.uArcWide;
let _e432 = h[0u];
let _e440 = h[1u];
let _e443 = h[2u];
param_1 = vec3<f32>(fract((_e428 + (_e430 * sin((6.2831855f * (_e432 - 0.32f)))))), (_e440 * 0.9f), _e443);
let _e445 = gradeToRgb_f((&param_1));
let _e446 = (*c_2);
let _e448 = given.uPull;
(*c_2) = mix(_e446, _e445, vec3(_e448));
let _e451 = (*c_2);
let _e453 = (*c_2);
(*c_2) = mix(_e453, vec3(dot(_e451, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e417));
let _e457 = min(_e417, 0.5f);
let _e458 = (*c_2);
return ((_e458 * (1f - (0.2f * _e457))) + vec3((0.024f * _e457)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e414 = (*turn);
let _e415 = (_e414 * 6.2831855f);
let _e416 = cos(_e415);
let _e417 = (*c_3);
let _e419 = (*c_3);
let _e424 = (*c_3);
return (((_e417 * _e416) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e419) * sin(_e415))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e424)) * (1f - _e416)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e413 = (*c_4);
return dot(_e413, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6973_: f32;
var phi_6974_: vec3<f32>;
var phi_6975_: f32;
let _e417 = (*c_5);
let _e421 = given.uTouch[0u];
(*c_5) = (min(_e417, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e421)));
let _e425 = (*c_5);
let _e428 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e425, vec3((1f + (select(1.1f, 0.7f, (_e428 < 0f)) * _e428)))), vec3<f32>(0f, 0f, 0f));
let _e436 = (*c_5);
param_2 = _e436;
let _e437 = worldLight_f((&param_2));
let _e440 = given.uTouch[3u];
phi_6973_ = _e437;
if (_e440 > 0f) {
let _e442 = (*c_5);
(*c_5) = max((_e442 + vec3((_e440 * (1f - (2f * min(_e437, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e450 = (*c_5);
param_3 = _e450;
let _e451 = worldLight_f((&param_3));
phi_6973_ = _e451;
}
let _e453 = phi_6973_;
let _e455 = given.uToned;
if (_e455 > 0f) {
let _e457 = clamp(_e453, 0f, 1f);
if (_e457 < 0.5f) {
let _e461 = given.uTones[0i];
let _e464 = given.uTones[1i];
phi_6974_ = mix(_e461, _e464, vec3(smoothstep(0f, 0.5f, _e457)));
} else {
let _e470 = given.uTones[1i];
let _e473 = given.uTones[2i];
phi_6974_ = mix(_e470, _e473, vec3(smoothstep(0.5f, 1f, _e457)));
}
let _e478 = phi_6974_;
let _e479 = (*c_5);
(*c_5) = mix(_e479, _e478, vec3(_e455));
}
let _e482 = (*c_5);
param_4 = _e482;
let _e483 = worldLight_f((&param_4));
let _e485 = (*c_5);
let _e488 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e483), _e485, vec3((1f + (select(1.2f, 1f, (_e488 < 0f)) * _e488)))), vec3<f32>(0f, 0f, 0f));
let _e498 = given.uMist[3u];
if (_e498 > 0f) {
let _e501 = (*p_1)[1u];
let _e503 = clamp((0.5f + _e501), 0f, 1f);
let _e505 = given.uMistFrom;
if (_e505 < 0f) {
phi_6975_ = mix(1f, (1f - _e503), -(_e505));
} else {
phi_6975_ = mix(1f, _e503, _e505);
}
let _e512 = phi_6975_;
let _e513 = (*c_5);
let _e515 = given.uMist;
(*c_5) = mix(_e513, _e515.xyz, vec3(clamp((_e498 * mix(1f, (1.4f * _e512), abs(_e505))), 0f, 1f)));
}
let _e524 = (*c_5);
let _e526 = given.uEdge;
let _e527 = (*p_1);
return (_e524 * (1f - (_e526 * smoothstep(0.3f, 1.05f, length((_e527 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rlBell_f(x: ptr<function, f32>) -> f32 {
let _e413 = (*x);
let _e415 = (*x);
return exp((-(_e413) * _e415));
}
fn rlUpRib_f(k: ptr<function, f32>, r_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_5: f32;
let _e416 = rlU;
let _e417 = (*k);
let _e418 = (*k);
let _e422 = rlUn;
let _e424 = (*r_1);
let _e426 = (*w);
param_5 = ((((min(_e417, (1f - _e418)) * 6.2831855f) / _e422) * _e424) / _e426);
let _e428 = rlBell_f((&param_5));
return (_e416 * _e428);
}
fn rlDyed_f(k_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e413 = (*k_1);
let _e414 = (*k_1);
let _e417 = (*k_1);
return (((_e413 * _e414) * 0.8f) + (_e417 * 0.2f));
}
fn rlHoles_f(d: ptr<function, vec2<f32>>, f: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e415 = rlN;
let _e419 = (*f);
let _e421 = rlN;
let _e422 = ((_e419 * 1.25f) * _e421);
let _e423 = floor(_e422);
let _e425 = (*d)[0u];
let _e427 = (*d)[1u];
let _e440 = (_e423 + 1f);
let _e447 = (0.17f + (0.19f * step(1.5f, (_e440 - (floor((_e440 / 3f)) * 3f)))));
let _e448 = (*w_1);
let _e450 = (*w_1);
return (1f - smoothstep((_e447 - _e448), (_e447 + _e450), length((vec2<f32>(fract((((atan2(_e425, (-0.00001f - _e427)) * floor(((22f * _e415) + 0.5f))) * 0.15915494f) + (0.5f * (_e423 - (floor((_e423 / 2f)) * 2f))))), (_e422 - _e423)) - vec2<f32>(0.5f, 0.5f)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e413 = (*n);
return fract((sin((_e413 * 127.1f)) * 43758.547f));
}
fn rlSq_f(x_1: ptr<function, f32>) -> f32 {
let _e413 = (*x_1);
let _e414 = (*x_1);
return (_e413 * _e414);
}
fn rlDaylight_f(n_1: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
var param_6: f32;
let _e415 = (*n_1);
let _e416 = rlSun;
let _e417 = dot(_e415, _e416);
param_6 = clamp(((_e417 * 0.6f) + 0.4f), 0f, 1f);
let _e422 = rlSq_f((&param_6));
let _e423 = (*n_1);
let _e434 = (*n_1)[1u];
let _e441 = (*lit);
return ((((vec3<f32>(1.06f, 0.98f, 0.88f) * ((0.48f * max(_e417, 0f)) + (0.28f * _e422))) + (vec3<f32>(0.18f, 0.2f, 0.23f) * (0.75f + (0.25f * _e434)))) + ((vec3<f32>(0.3f, 0.28f, 0.25f) * clamp((0.5f + (0.5f * dot(_e423, vec3<f32>(0.8f, 0f, 0.5f)))), 0f, 1f)) * 0.5f)) + vec3((0.09f * _e441)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_334_: bool;
var phi_341_: bool;
var phi_348_: bool;
let _e414 = (*uv)[0u];
let _e415 = (_e414 < 0f);
phi_334_ = _e415;
if !(_e415) {
let _e417 = (*uv)[0u];
phi_334_ = (_e417 > 1f);
}
let _e420 = phi_334_;
phi_341_ = _e420;
if !(_e420) {
let _e423 = (*uv)[1u];
phi_341_ = (_e423 < 0f);
}
let _e426 = phi_341_;
phi_348_ = _e426;
if !(_e426) {
let _e429 = (*uv)[1u];
phi_348_ = (_e429 > 1f);
}
let _e432 = phi_348_;
if _e432 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e433 = (*uv);
let _e434 = textureSample(uMapT, uMapS, _e433);
return _e434;
}
fn rlSag2_f(s: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e414 = (*k_2);
let _e416 = (*k_2);
let _e418 = ((4f * _e414) * (1f - _e416));
let _e419 = (*s);
let _e420 = rlHw;
let _e423 = rlHw;
let _e425 = rlU;
return (mix(1f, _e419, _e420) * mix(1f, mix((1f - _e418), _e418, _e423), _e425));
}
fn rlUp_f(d_1: ptr<function, vec2<f32>>) -> f32 {
let _e414 = (*d_1)[0u];
let _e416 = (*d_1)[1u];
let _e420 = rlUn;
return fract((((atan2(_e414, (-0.00001f - _e416)) * _e420) * 0.15915494f) + 0.5f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e413 = (*a);
let _e414 = cos(_e413);
let _e415 = (*a);
let _e416 = sin(_e415);
return mat2x2<f32>(vec2<f32>(_e414, -(_e416)), vec2<f32>(_e416, _e414));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e415 = (*p_2);
param_7 = _e415;
let _e416 = hash21_f((&param_7));
let _e417 = (*p_2);
param_8 = ((_e417 + vec2(_e416)) + vec2<f32>(17.3f, 17.3f));
let _e421 = hash21_f((&param_8));
return vec2<f32>(_e416, _e421);
}
fn rlStrands_f(s_1: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_9: vec2<f32>;
var q_1: vec2<f32>;
var param_10: f32;
let _e418 = (*s_1);
let _e419 = floor(_e418);
param_9 = _e419;
let _e420 = hash22_f((&param_9));
h_1 = _e420;
let _e422 = h_1[0u];
param_10 = (_e422 * 6f);
let _e424 = rot_f((&param_10));
let _e425 = (*s_1);
q_1 = (_e424 * ((_e425 - _e419) - vec2<f32>(0.5f, 0.5f)));
let _e430 = h_1[1u];
let _e434 = q_1[0u];
let _e436 = q_1[0u];
let _e438 = q_1[0u];
let _e440 = h_1[0u];
let _e448 = q_1[1u];
q_1[1u] = (_e448 + (((((_e430 - 0.5f) * 1.6f) * _e434) * _e436) + (0.02f * sin((9f * (_e438 + _e440))))));
let _e450 = h_1[1u];
let _e453 = (*px);
let _e454 = ((0.006f + (0.008f * _e450)) + _e453);
let _e456 = q_1[1u];
let _e460 = (*s_1);
let _e467 = h_1[0u];
let _e472 = h_1[1u];
let _e476 = (*px);
return (((((1f - smoothstep((0.3f * _e454), _e454, abs(_e456))) * (1f - smoothstep(0.2f, 0.46f, length(((_e460 - _e419) - vec2<f32>(0.5f, 0.5f)))))) * step(0.2f, fract((_e467 * 7.3f)))) * (0.5f + (0.5f * _e472))) * min(1f, (0.015f / _e476)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e418 = (*p_3);
let _e419 = floor(_e418);
let _e420 = (*p_3);
let _e421 = fract(_e420);
f_1 = ((_e421 * _e421) * (vec2<f32>(3f, 3f) - (_e421 * 2f)));
param_11 = _e419;
let _e426 = hash21_f((&param_11));
param_12 = (_e419 + vec2<f32>(1f, 0f));
let _e428 = hash21_f((&param_12));
let _e430 = f_1[0u];
param_13 = (_e419 + vec2<f32>(0f, 1f));
let _e433 = hash21_f((&param_13));
param_14 = (_e419 + vec2<f32>(1f, 1f));
let _e435 = hash21_f((&param_14));
let _e436 = f_1[0u];
let _e439 = f_1[1u];
return mix(mix(_e426, _e428, _e430), mix(_e433, _e435, _e436), _e439);
}
fn rlPaper_f(q_2: ptr<function, vec3<f32>>, th: ptr<function, f32>, f_2: ptr<function, f32>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_15: f32;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var phi_6609_: vec2<f32>;
var phi_6610_: f32;
let _e436 = rlN;
let _e437 = (*f_2);
(*f_2) = (_e437 * _e436);
let _e439 = (*f_2);
let _e441 = fract((2f * _e439));
let _e442 = (1f - _e441);
let _e445 = rlB;
let _e447 = (6.2831855f / select(13f, 9f, _e445));
let _e448 = (*th);
let _e451 = floor(((_e448 + 10f) / _e447));
let _e452 = (*th);
let _e455 = (((_e452 + 10f) / _e447) - _e451);
let _e456 = (*px_1);
let _e460 = (*px_1);
let _e465 = (smoothstep(0f, (0.012f + (_e456 * 2f)), _e455) * (1f - smoothstep((0.088f - (_e460 * 2f)), 0.1f, _e455)));
let _e466 = (*th);
let _e470 = (*q_2)[1u];
let _e473 = vec2<f32>((_e466 + (_e451 * 3.7f)), (_e470 + (_e451 * 5.1f)));
param_15 = (_e451 + 3f);
let _e475 = hash11_f((&param_15));
param_16 = (_e473 * 5f);
let _e477 = noise_f((&param_16));
param_17 = (_e473 * 14f);
let _e480 = noise_f((&param_17));
let _e482 = ((_e477 * 0.6f) + (_e480 * 0.4f));
let _e483 = rlB;
phi_6609_ = _e473;
if _e483 {
let _e485 = (*px_1);
(*px_1) = (_e485 * 0.62f);
phi_6609_ = (_e473 * 0.62f);
}
let _e488 = phi_6609_;
let _e490 = (*px_1);
param_18 = (_e488 * 3.1f);
param_19 = (_e490 * 3.1f);
let _e492 = rlStrands_f((&param_18), (&param_19));
param_20 = 1.1f;
let _e493 = rot_f((&param_20));
let _e497 = (*px_1);
param_21 = (((_e493 * _e488) * 5.3f) + vec2<f32>(7f, 7f));
param_22 = (_e497 * 5.3f);
let _e499 = rlStrands_f((&param_21), (&param_22));
param_23 = 2.3f;
let _e502 = rot_f((&param_23));
let _e506 = (*px_1);
param_24 = (((_e502 * _e488) * 7f) + vec2<f32>(3f, 3f));
param_25 = (_e506 * 7f);
let _e508 = rlStrands_f((&param_24), (&param_25));
param_26 = 0.6f;
let _e511 = rot_f((&param_26));
let _e515 = (*px_1);
param_27 = (((_e511 * _e488) * 9f) + vec2<f32>(5f, 5f));
param_28 = (_e515 * 9f);
let _e517 = rlStrands_f((&param_27), (&param_28));
let _e520 = (*th);
let _e522 = (*f_2);
param_29 = vec2<f32>((_e520 * 34f), ((floor((2f * _e522)) * 7f) + (_e441 * 1.6f)));
let _e529 = noise_f((&param_29));
let _e536 = ((_e529 - 0.5f) * (0.35f + (0.65f * (1f - ((4f * _e441) * _e442)))));
let _e538 = given.uTexture;
let _e539 = rlGain;
let _e543 = (0.4f + (2.6f * clamp((_e538 * _e539), 0f, 1f)));
let _e552 = rlB;
let _e557 = min((((_e492 + (0.8f * _e499)) + (0.8f * _e508)) + (0.6f * _e517)), 1f);
let _e565 = rlHw;
let _e566 = rlN;
param_30 = ((0.5f * min(_e441, _e442)) / (0.05f * min(1f, (_e566 * 1.6f))));
let _e571 = rlBell_f((&param_30));
let _e572 = (_e565 * _e571);
let _e573 = rlU;
phi_6610_ = _e572;
if (_e573 > 0f) {
let _e575 = (*q_2);
param_31 = _e575.xz;
let _e577 = rlUp_f((&param_31));
let _e578 = (*q_2);
let _e581 = (*px_1);
param_32 = _e577;
param_33 = length(_e578.xz);
param_34 = (0.011f + _e581);
let _e583 = rlUpRib_f((&param_32), (&param_33), (&param_34));
phi_6610_ = max(_e572, _e583);
}
let _e586 = phi_6610_;
rlRib = _e586;
return vec3<f32>(((((((0.95f + (0.07f * _e475)) * (1f + ((0.14f + (0.28f * _e543)) * (_e482 - 0.5f)))) * (1f - (select(0.26f, 0.16f, _e552) * _e465))) * (1f - ((0.25f * _e557) * _e543))) * (1f + (0.16f * _e536))) * (1f - (0.62f * _e586))), (((((0.97f + (0.04f * _e475)) * (0.97f + (0.06f * _e482))) * (1f - (0.05f * _e465))) * (1f - ((0.1f * _e557) * _e543))) * (1f - (0.16f * _e586))), _e536);
}
fn rlSag_f(f_3: ptr<function, f32>) -> f32 {
let _e413 = (*f_3);
let _e415 = rlN;
let _e417 = fract(((2f * _e413) * _e415));
return ((4f * _e417) * (1f - _e417));
}
fn rlPapered_f(h_2: ptr<function, f32>) -> vec3<f32> {
var param_35: vec3<f32>;
let _e416 = given.uKind[1i];
let _e419 = given.uKind[3i];
let _e420 = (*h_2);
param_35 = mix(_e416, _e419, vec3(_e420));
let _e423 = rlDyed_f((&param_35));
let _e425 = rlDye;
return mix(vec3<f32>(1f, 1f, 1f), (_e423 * 1.5f), vec3(_e425));
}
fn rlF_f(y: ptr<function, f32>, d_2: ptr<function, vec2<f32>>) -> f32 {
var phi_6597_: f32;
var phi_6598_: f32;
var phi_623_: bool;
var phi_6600_: f32;
var phi_6601_: f32;
let _e414 = rlB;
if _e414 {
let _e415 = (*y);
let _e416 = rlYc;
phi_6598_ = (_e415 / _e416);
} else {
let _e418 = (*y);
let _e419 = (*y);
if (_e419 > 0f) {
let _e421 = rlH;
phi_6597_ = _e421;
} else {
let _e422 = rlH;
phi_6597_ = (_e422 * 1.08f);
}
let _e425 = phi_6597_;
phi_6598_ = (asin(clamp((_e418 / _e425), -0.999f, 0.999f)) * 0.75757575f);
}
let _e431 = phi_6598_;
let _e433 = (8f + (8f * _e431));
let _e434 = rlB;
let _e435 = !(_e434);
phi_623_ = _e435;
if _e435 {
let _e438 = given.uOwn[0i];
phi_623_ = (_e438 != 0f);
}
let _e441 = phi_623_;
phi_6600_ = _e433;
if _e441 {
let _e442 = (*y);
let _e443 = rlYc;
let _e450 = given.uOwn[0i];
phi_6600_ = mix(_e433, (8f + (8f * clamp((_e442 / _e443), -1f, 1f))), abs(_e450));
}
let _e454 = phi_6600_;
let _e457 = given.uOwn[2i];
phi_6601_ = _e454;
if (_e457 > 0f) {
let _e460 = (*d_2)[0u];
let _e462 = (*d_2)[0u];
let _e464 = (*d_2)[0u];
let _e466 = (*d_2)[0u];
phi_6601_ = (_e454 + (_e457 * ((2.1f * _e460) + ((0.75f * _e462) * (3f - ((4f * _e464) * _e466))))));
}
let _e474 = phi_6601_;
let _e488 = (*d_2);
return (((_e474 + (0.12f * sin(((_e474 * 3.7f) + 1f)))) + (0.2f * sin(((_e474 * 0.83f) + 2f)))) + ((0.22f * sin((_e474 * 1.1f))) * dot(_e488, vec2<f32>(0.8f, 0.6f))));
}
fn kindColour_f(k_3: ptr<function, f32>) -> vec3<f32> {
let _e413 = (*k_3);
(*k_3) = clamp(_e413, 0f, 4f);
let _e415 = (*k_3);
let _e417 = i32(floor(_e415));
let _e420 = given.uKind[_e417];
let _e425 = given.uKind[min((_e417 + 1i), 4i)];
let _e426 = (*k_3);
return mix(_e420, _e425, vec3(fract(_e426)));
}
fn rlR_f(y_1: ptr<function, f32>) -> f32 {
var param_36: f32;
var phi_6594_: f32;
var phi_6595_: f32;
var phi_6596_: f32;
var phi_6592_: f32;
var phi_6593_: f32;
let _e414 = rlB;
if !(_e414) {
let _e416 = (*y_1);
let _e417 = (*y_1);
if (_e417 > 0f) {
let _e419 = rlH;
phi_6594_ = _e419;
} else {
let _e420 = rlH;
phi_6594_ = (_e420 * 1.08f);
}
let _e423 = phi_6594_;
let _e424 = (_e416 / _e423);
let _e425 = rlA;
let _e426 = (_e424 * _e424);
let _e430 = (_e425 * sqrt(max((1f - _e426), 0f)));
let _e433 = given.uOwn[0i];
phi_6595_ = _e430;
if (_e433 > 0f) {
let _e435 = (_e426 * _e426);
let _e436 = rlA;
phi_6595_ = mix(_e430, (_e436 * sqrt(max((1f - (_e435 * _e435)), 0f))), _e433);
}
let _e444 = phi_6595_;
phi_6596_ = _e444;
if (_e433 < 0f) {
let _e446 = rlA;
phi_6596_ = mix(_e444, (_e446 * max((1f - abs(_e424)), 0f)), -(_e433));
}
let _e454 = phi_6596_;
return _e454;
}
let _e455 = (*y_1);
let _e456 = rlH;
let _e457 = (_e455 / _e456);
let _e458 = (_e457 * _e457);
let _e459 = rlA;
let _e461 = ((_e458 * _e458) * _e458);
let _e466 = (*y_1);
param_36 = ((_e466 - 0.12f) * 2f);
let _e469 = rlBell_f((&param_36));
let _e475 = (((_e459 * sqrt(max((1f - _e461), 0f))) * (1f - (0.47f * _e469))) * (1f - (0.06f * _e457)));
let _e478 = given.uOwn[0i];
phi_6592_ = _e475;
if (_e478 > 0f) {
let _e481 = cos((4.712389f * _e457));
let _e482 = rlA;
phi_6592_ = mix(_e475, ((_e482 * (0.12f + (0.82f * sqrt(((_e481 * _e481) + 0.03f))))) * (1f - (0.12f * _e457))), _e478);
}
let _e494 = phi_6592_;
phi_6593_ = _e494;
if (_e478 < 0f) {
let _e496 = rlA;
phi_6593_ = mix(_e494, ((0.5f * _e496) * sqrt(max((1f - (_e461 * _e458)), 0f))), -(_e478));
}
let _e506 = phi_6593_;
return _e506;
}
fn rlMore_f(c_6: ptr<function, vec3<f32>>, l: ptr<function, vec2<f32>>, i: ptr<function, f32>, tilt: ptr<function, f32>, px_2: ptr<function, f32>, day: ptr<function, vec3<f32>>, air: ptr<function, vec3<f32>>, far: ptr<function, f32>, dim: ptr<function, f32>) -> vec3<f32> {
var param_37: f32;
var d_3: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: vec3<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var phi_6637_: f32;
var phi_6641_: vec3<f32>;
var phi_6639_: f32;
let _e436 = (*l)[1u];
let _e437 = rlYc;
let _e439 = rlYc;
param_37 = clamp(_e436, -(_e437), _e439);
let _e441 = rlR_f((&param_37));
let _e442 = max(_e441, 0.02f);
let _e444 = (*l)[0u];
let _e447 = clamp((abs(_e444) / _e442), 0f, 1f);
let _e450 = sqrt((1f - (_e447 * _e447)));
let _e451 = (*px_2);
let _e453 = (*px_2);
let _e454 = (*l)[0u];
let _e459 = (*px_2);
let _e461 = (*px_2);
let _e462 = (*l)[1u];
let _e464 = rlYc;
let _e466 = (*px_2);
let _e471 = (*l)[0u];
let _e475 = vec2<f32>(clamp((_e471 / _e442), -1f, 1f), -(_e450));
d_3 = _e475;
let _e476 = (*l)[1u];
let _e477 = (*tilt);
param_38 = (_e476 + ((_e477 * _e450) * _e442));
param_39 = _e475;
let _e481 = rlF_f((&param_38), (&param_39));
let _e482 = rlN;
let _e483 = (_e481 * _e482);
let _e485 = fract((2f * _e483));
let _e486 = rlHw;
let _e489 = (*px_2);
param_40 = (min(_e485, (1f - _e485)) / (0.14f + (_e489 * 16f)));
let _e493 = rlBell_f((&param_40));
let _e495 = (*px_2);
let _e498 = ((_e486 * _e493) / (1f + (_e495 * 20f)));
let _e499 = rlU;
phi_6637_ = _e498;
if (_e499 > 0f) {
param_41 = _e475;
let _e501 = rlUp_f((&param_41));
let _e504 = (*px_2);
param_42 = _e501;
param_43 = (_e442 * max(_e450, 0.1f));
param_44 = (0.015f + _e504);
let _e506 = rlUpRib_f((&param_42), (&param_43), (&param_44));
phi_6637_ = max(_e498, _e506);
}
let _e509 = phi_6637_;
let _e510 = (*i);
let _e512 = ((_e510 * 5f) + 2f);
let _e520 = given.uBands[i32((_e512 - (floor((_e512 / 16f)) * 16f)))];
let _e521 = rlI;
let _e526 = given.uOwn[3i];
let _e528 = max(-(_e526), 0f);
let _e532 = given.uHits;
let _e535 = rlGain;
let _e537 = ((0.3f * _e521) + ((((0.7f * _e520) + (0.3f * _e528)) + (0.8f * _e532)) * _e535));
let _e538 = (*i);
let _e539 = (_e538 * 1.7f);
param_45 = (_e539 - (floor((_e539 / 4f)) * 4f));
let _e544 = kindColour_f((&param_45));
param_46 = _e544;
let _e545 = rlDyed_f((&param_46));
let _e547 = rlDye;
let _e549 = mix(vec3<f32>(1f, 1f, 1f), (_e545 * 1.3f), vec3(_e547));
let _e553 = rlHue;
let _e556 = (*l);
let _e557 = (*l);
let _e560 = rlB;
let _e576 = (*day);
let _e578 = d_3[0u];
let _e579 = (*l)[1u];
let _e580 = rlH;
let _e584 = d_3[1u];
let _e586 = rlSun;
let _e591 = (*l)[1u];
let _e593 = rlH;
let _e601 = rlDay1_;
let _e603 = (((((((_e553 * (_e537 / (1f + (0.36f * _e537)))) * _e549) * (0.14f + (0.86f * exp((-(dot(_e556, _e557)) * select(2.5f, 1.2f, _e560)))))) * (0.3f + (0.8f * _e450))) * (1.3f + (1.6f * _e528))) * (1f - (0.65f * _e509))) + ((((_e576 * ((0.2f + (0.45f * clamp(dot(vec3<f32>(_e578, ((_e579 / _e580) * 0.6f), _e584), _e586), 0f, 1f))) + ((0.1f * _e591) / _e593))) * _e549) * (1f - (0.3f * _e509))) * _e601));
let _e606 = given.uOwn[4i];
phi_6641_ = _e603;
if (_e606 > 0f) {
let _e608 = rlN;
let _e610 = (*px_2);
param_47 = _e475;
param_48 = (_e483 / _e608);
param_49 = (0.08f + (_e610 * 6f));
let _e613 = rlHoles_f((&param_47), (&param_48), (&param_49));
phi_6641_ = mix(_e603, (_e603 * mix(0.16f, 1.9f, _e613)), vec3(_e606));
}
let _e619 = phi_6641_;
if (_e606 < 0f) {
phi_6639_ = mix(1f, clamp((_e509 + 0.05f), 0f, 1f), -(_e606));
} else {
phi_6639_ = 1f;
}
let _e626 = phi_6639_;
let _e628 = rlYc;
let _e629 = (*l)[1u];
let _e636 = (*c_6);
let _e637 = (*air);
let _e638 = (*far);
let _e641 = (*dim);
return mix(_e636, (mix(mix(_e619, (_e619 * 0.35f), vec3((1f - smoothstep(0.02f, 0.05f, (_e628 - abs(_e629)))))), _e637, vec3(_e638)) * _e641), vec3((((1f - smoothstep(-(_e451), _e453, (abs(_e454) - _e442))) * (1f - smoothstep(-(_e459), _e461, ((abs(_e462) - _e464) + _e466)))) * _e626)));
}
fn rlOther_f(i_1: ptr<function, f32>) -> vec4<f32> {
var phi_6636_: f32;
var phi_6635_: f32;
let _e413 = (*i_1);
let _e416 = fract(((_e413 * 5.755f) + 0.13f));
let _e417 = (*i_1);
let _e420 = fract(((_e417 * 7.57f) + 0.41f));
let _e425 = given.uOwn[6i];
let _e427 = smoothstep(0f, (0.3f + (0.7f * _e420)), abs(_e425));
if (_e425 > 0f) {
let _e429 = (*i_1);
let _e434 = mix(1.8f, 15f, (((11.5f - _e429) + (0.8f * _e416)) * 0.083333336f));
let _e436 = (0.65f + (0.4f * _e420));
let _e439 = rlOut;
let _e441 = mix(_e434, (1f + (0.45f * _e434)), (1f - _e439));
let _e442 = (*i_1);
let _e450 = rlB;
if _e450 {
phi_6636_ = (((_e436 * _e427) - 1f) * 1.5f);
} else {
phi_6636_ = ((_e420 - 0.35f) * (0.8f + (0.1f * _e441)));
}
let _e459 = phi_6636_;
return vec4<f32>((((fract(((_e442 * 0.618f) + 0.36f)) * 2.2f) - 1.1f) * (_e441 + 4.5f)), _e459, _e441, (_e436 * _e427));
}
let _e462 = rlB;
if _e462 {
let _e463 = (*i_1);
if (_e463 < 6f) {
let _e465 = (*i_1);
phi_6635_ = (_e465 - 6f);
} else {
let _e467 = (*i_1);
phi_6635_ = (_e467 - 5f);
}
let _e470 = phi_6635_;
let _e471 = rlA;
return vec4<f32>((_e470 * ((2f * _e471) + 0.24f)), (((_e427 * 0.88f) - 1f) * 1.5f), 0.55f, (0.88f * _e427));
}
let _e480 = (*i_1);
let _e485 = ((_e480 - (floor((_e480 / 4f)) * 4f)) - 2f);
let _e486 = (*i_1);
let _e489 = (floor((_e486 * 0.25f)) - 1f);
let _e493 = rlA;
let _e499 = rlH;
return vec4<f32>((((_e485 + select(0f, 1f, (_e485 > -0.5f))) * ((2.05f * _e493) + 0.12f)) + (_e489 * 0.2f)), (_e489 * ((2.2f * _e499) + 0.16f)), 0.5f, ((0.86f + (0.14f * _e416)) * _e427));
}
fn rlSky_f(rd: ptr<function, vec3<f32>>, day_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_50: vec3<f32>;
var param_51: vec3<f32>;
let _e417 = (*rd)[1u];
let _e418 = max(_e417, 0f);
let _e421 = given.uOwn[3i];
let _e428 = given.uKind[0i];
param_50 = _e428;
let _e429 = rlDyed_f((&param_50));
let _e432 = given.uKind[1i];
param_51 = _e432;
let _e433 = rlDyed_f((&param_51));
let _e438 = (*day_1);
let _e441 = (*day_1);
return mix((mix(((_e429 * 0.34f) + (_e433 * 0.1f)), (_e429 * 0.05f), vec3(smoothstep(0f, 0.3f, _e418))) + ((_e433 * 0.05f) * exp((_e418 * -22f)))), (((mix((_e433 + vec3<f32>(0.12f, 0.12f, 0.12f)), _e429, vec3(smoothstep(0f, 0.42f, _e418))) * _e438) * 1.25f) + ((_e441 * 0.15f) * exp((_e418 * -14f)))), vec3((max(_e421, 0f) / max(abs(_e421), 0.001f))));
}
fn rlGap_f(f_4: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
var param_52: f32;
var param_53: f32;
let _e416 = (*f_4);
let _e417 = rlN;
let _e419 = fract((_e416 * _e417));
let _e422 = (*f_4);
let _e428 = given.uBands[i32(clamp(floor(_e422), 0f, 15f))];
let _e430 = rlGain;
param_52 = sin((3.1415927f * _e419));
let _e434 = rlSq_f((&param_52));
let _e437 = rlHw;
let _e439 = (*w_2);
param_53 = (min(_e419, (1f - _e419)) / _e439);
let _e441 = rlBell_f((&param_53));
return ((1f + (((1.1f * _e428) * _e430) * _e434)) * (1f - ((0.75f * _e437) * _e441)));
}
fn rlThrow_f(q_3: ptr<function, vec3<f32>>, n_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var v: vec3<f32>;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var phi_6605_: f32;
var phi_6606_: f32;
var phi_6607_: f32;
var phi_6608_: f32;
let _e425 = (*q_3);
let _e426 = rlLamp;
let _e427 = (_e425 - _e426);
v = _e427;
let _e428 = dot(_e427, _e427);
let _e429 = sqrt(_e428);
let _e430 = _e427.xz;
let _e432 = max(length(_e430), 0.001f);
let _e433 = rlB;
if _e433 {
let _e435 = rlLamp[1u];
let _e437 = v[1u];
phi_6605_ = (_e435 + ((0.36f * _e437) / _e432));
} else {
let _e441 = rlH;
let _e443 = v[1u];
phi_6605_ = (_e441 * sin(atan2(_e443, _e432)));
}
let _e448 = phi_6605_;
let _e451 = (0.05f + (0.06f * _e429));
let _e452 = rlYc;
let _e454 = rlYc;
let _e457 = rlYc;
let _e459 = rlYc;
param_54 = clamp(_e448, -(_e457), _e459);
param_55 = (_e430 / vec2(_e432));
let _e463 = rlF_f((&param_54), (&param_55));
let _e464 = clamp(_e463, 0f, 15.999f);
let _e466 = given.uTone;
param_56 = _e464;
param_57 = mix(0.34f, 0.2f, _e466);
let _e468 = rlGap_f((&param_56), (&param_57));
let _e469 = rlU;
phi_6606_ = _e468;
if (_e469 > 0f) {
param_58 = _e430;
let _e471 = rlUp_f((&param_58));
let _e472 = rlU;
param_59 = (min(_e471, (1f - _e471)) * 6.25f);
let _e477 = rlBell_f((&param_59));
phi_6606_ = (_e468 * (1f - ((0.8f * _e472) * _e477)));
}
let _e482 = phi_6606_;
let _e485 = given.uOwn[4i];
phi_6607_ = _e482;
if (_e485 > 0f) {
param_60 = _e430;
param_61 = _e464;
param_62 = (0.06f + (0.03f * _e429));
let _e489 = rlHoles_f((&param_60), (&param_61), (&param_62));
phi_6607_ = mix(_e482, (2.3f * _e489), _e485);
}
let _e493 = phi_6607_;
let _e494 = rlB;
if _e494 {
phi_6608_ = 0.92f;
} else {
let _e497 = given.uOwn[3i];
let _e502 = given.uOwn[7i];
phi_6608_ = (0.06f + (0.8f * max(max(_e485, -(_e497)), max(-(_e502), 0f))));
}
let _e509 = phi_6608_;
let _e511 = (*n_2);
let _e517 = rlB;
let _e522 = given.uHits;
param_63 = (((_e464 - 1f) - (17f * (1f - _e522))) * 0.7692308f);
let _e528 = rlBell_f((&param_63));
let _e530 = rlHue;
let _e532 = rlI;
let _e534 = given.uKeys;
let _e536 = rlGain;
let _e541 = rlB;
let _e543 = rlGain;
return ((_e530 * (clamp(((-(dot(_e511, _e427)) / _e429) + 0.06f), 0f, 1f) / (_e428 + select(0.6f, 0.3f, _e517)))) * ((_e532 * mix(mix(1f, _e493, _e509), (1.7f + ((2f * _e534) * _e536)), smoothstep((_e452 - _e451), (_e454 + _e451), abs(_e448)))) + ((select(0.25f, 1.1f, _e541) * _e543) * (_e522 * _e528))));
}
fn rlShadow_f(q_4: ptr<function, vec3<f32>>) -> f32 {
var param_64: f32;
let _e414 = rlA;
let _e415 = rlH;
let _e417 = rlA;
let _e419 = (vec3<f32>(_e414, (_e415 * 1.04f), _e417) * 0.99f);
let _e420 = (*q_4);
let _e421 = (_e420 / _e419);
let _e422 = rlSun;
let _e423 = (_e422 / _e419);
let _e433 = given.uTone;
let _e434 = mix(0.26f, 0.14f, _e433);
let _e439 = (*q_4)[0u];
let _e441 = rlSun[2u];
let _e444 = (*q_4)[2u];
let _e446 = rlSun[0u];
let _e449 = rlSun;
let _e454 = (*q_4)[1u];
let _e456 = rlSun[1u];
let _e457 = (*q_4);
let _e459 = rlSun;
let _e463 = rlSun;
let _e465 = rlSun;
param_64 = ((((_e439 * _e441) - (_e444 * _e446)) / length(_e449.xz)) * 22.222221f);
let _e471 = rlBell_f((&param_64));
let _e475 = rlOut;
return (smoothstep((1f - _e434), (1f + _e434), length((_e421 + (_e423 * max((-(dot(_e421, _e423)) / dot(_e423, _e423)), 0f))))) * (1f - (((0.2f * _e471) * smoothstep(0.6f, 0.8f, (_e454 - ((_e456 * dot(_e457.xz, _e459.xz)) / dot(_e463.xz, _e465.xz))))) * (1f - _e475))));
}
fn rlOutside_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, day_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec3<f32>;
var param_73: vec2<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var m: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var h_3: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
let _e445 = (*rd_1);
param_65 = _e445;
let _e446 = (*day_2);
param_66 = _e446;
let _e447 = rlSky_f((&param_65), (&param_66));
let _e449 = (*rd_1)[1u];
if (_e449 > -0.001f) {
return _e447;
}
let _e451 = rlG;
let _e453 = (*ro)[1u];
let _e455 = (*rd_1)[1u];
let _e456 = ((_e451 - _e453) / _e455);
let _e458 = max((_e456 - 4f), 0f);
let _e462 = (1f - exp((_e458 * -0.07f)));
let _e463 = (*ro);
let _e464 = (*rd_1);
let _e466 = (_e463 + (_e464 * _e456));
let _e469 = given.uOwn[3i];
if (_e469 > 0f) {
let _e471 = _e466.xz;
param_67 = ((_e471 * vec2<f32>(0.5f, 0.9f)) + vec2<f32>(3f, 3f));
let _e474 = noise_f((&param_67));
param_68 = 0.4f;
let _e475 = rot_f((&param_68));
let _e477 = ((_e475 * _e471) * vec2<f32>(1.3f, 2.6f));
param_69 = _e477;
let _e478 = noise_f((&param_69));
param_70 = (_e477 + vec2<f32>(0.06f, 0f));
let _e480 = noise_f((&param_70));
param_71 = (_e477 + vec2<f32>(0f, 0.06f));
let _e483 = noise_f((&param_71));
let _e491 = normalize(vec3<f32>(-((_e480 - _e478)), (0.29999998f / (1f + (0.1f * _e456))), -((_e483 - _e478))));
let _e494 = given.uKind[2i];
param_72 = _e494;
let _e495 = rlDyed_f((&param_72));
param_73 = (_e471 * 40f);
let _e501 = noise_f((&param_73));
let _e510 = (*day_2);
let _e511 = rlSun;
param_74 = _e466;
let _e515 = rlShadow_f((&param_74));
let _e519 = given.uKind[0i];
param_75 = _e519;
let _e520 = rlDyed_f((&param_75));
param_76 = _e466;
param_77 = _e491;
let _e531 = rlThrow_f((&param_76), (&param_77));
param_78 = vec3<f32>(0f, 0f, 0f);
let _e535 = (*day_2);
param_79 = _e535;
let _e536 = rlSky_f((&param_78), (&param_79));
return mix(((mix(vec3<f32>(0.84f, 0.84f, 0.84f), (_e495 + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3<f32>(0.85f, 0.85f, 0.85f)) * ((0.9f + (0.16f * _e474)) + ((0.06f * (_e501 - 0.5f)) * exp((_e456 * -0.1f))))) * (((_e510 * ((((vec3<f32>(1.59f, 1.45f, 1.28f) * clamp(dot(_e491, _e511), 0f, 1f)) * _e515) + (_e520 * 0.45f)) + vec3<f32>(0.1f, 0.1f, 0.1f))) * (1f - (0.4f * exp((-1.6f * length(_e471)))))) + (_e531 * 0.9f))), _e536, vec3(clamp((_e462 * 1.3f), 0f, 1f)));
}
let _e541 = _e466.xz;
let _e544 = given.uTime;
param_80 = ((_e541 * vec2<f32>(1.6f, 5f)) + vec2<f32>(0f, (_e544 * 0.11f)));
let _e548 = noise_f((&param_80));
let _e549 = (_e548 - 0.5f);
param_81 = ((_e541 * vec2<f32>(5f, 15f)) - vec2<f32>((_e544 * 0.16f), 0f));
let _e554 = noise_f((&param_81));
let _e556 = (*rd_1);
m = reflect(_e556, normalize(vec3<f32>((0.05f * (_e549 + (_e554 - 0.5f))), 1f, (0.07f * _e549))));
let _e564 = m[1u];
m[1u] = abs(_e564);
let _e566 = m;
param_82 = _e566;
let _e567 = (*day_2);
param_83 = _e567;
let _e568 = rlSky_f((&param_82), (&param_83));
let _e570 = m;
let _e571 = _e570.xz;
let _e579 = (_e466 + (_e570 * max((-(dot(_e541, _e571)) / max(dot(_e571, _e571), 0.001f)), 0f)));
h_3 = _e579;
let _e581 = h_3[1u];
let _e582 = rlYc;
let _e584 = rlYc;
let _e585 = clamp(_e581, -(_e582), _e584);
param_84 = _e585;
let _e586 = rlR_f((&param_84));
let _e588 = length(_e579.xz);
let _e589 = h_3[1u];
let _e590 = rlG;
let _e594 = (0.03f + (0.03f * max((_e589 - _e590), 0f)));
let _e595 = rlN;
param_85 = _e585;
param_86 = vec2<f32>(0f, -1f);
let _e597 = rlF_f((&param_85), (&param_86));
let _e599 = fract(((2f * _e595) * _e597));
let _e604 = rlYc;
let _e606 = rlYc;
let _e608 = h_3[1u];
let _e613 = rlI;
let _e614 = rlI;
let _e618 = rlHue;
let _e630 = rlHw;
param_87 = (min(_e599, (1f - _e599)) * 6.25f);
let _e635 = rlBell_f((&param_87));
let _e640 = rlYc;
param_88 = (0.5f + ((0.5f * _e585) / _e640));
let _e643 = rlPapered_f((&param_88));
let _e647 = given.uOwn[4i];
param_89 = _e466;
param_90 = vec3<f32>(0f, 1f, 0f);
let _e655 = rlThrow_f((&param_89), (&param_90));
param_91 = vec3<f32>(0f, 0f, 0f);
let _e661 = (*day_2);
param_92 = _e661;
let _e662 = rlSky_f((&param_91), (&param_92));
return mix((mix((_e568 * 0.8f), ((((((_e618 * (_e613 / (1f + (0.36f * _e614)))) * 1.3f) * (0.35f + (0.65f * clamp((1f - ((_e588 * _e588) / max((_e586 * _e586), 0.001f))), 0f, 1f)))) * (1f - ((0.35f * _e630) * _e635))) * _e643) * (1f - (0.75f * max(_e647, 0f)))), vec3((0.75f * ((1f - smoothstep((_e586 - _e594), (_e586 + _e594), _e588)) * (1f - smoothstep((_e604 - _e594), (_e606 + _e594), abs(_e608))))))) + ((_e655 * 0.16f) * (0.4f + (1.2f * _e548)))), _e662, vec3(_e462));
}
fn rlRoomA_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, day_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var n_3: vec3<f32>;
var q_5: vec3<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var phi_6614_: f32;
var phi_6613_: f32;
var phi_1815_: bool;
var phi_6616_: f32;
var phi_6615_: f32;
var phi_6617_: vec2<f32>;
var phi_6623_: vec3<f32>;
var phi_6620_: f32;
var phi_6618_: f32;
let _e427 = given.uOwn[6i];
let _e430 = (1f + (1.6f * max(_e427, 0f)));
let _e432 = (vec3<f32>(0.98f, 0f, 1.2f) * vec3<f32>(_e430, 1f, _e430));
let _e433 = rlTop;
let _e434 = (*ro_1);
let _e437 = (*rd_2);
let _e440 = (*ro_1);
let _e443 = (*rd_2);
let _e446 = (*rd_2);
let _e449 = select(10000f, (dot((_e432 - _e434), vec3<f32>(0.2079f, 0f, -0.9781f)) / dot(_e437, vec3<f32>(0.2079f, 0f, -0.9781f))), (dot(_e446, vec3<f32>(0.2079f, 0f, -0.9781f)) < -0.001f));
let _e450 = (*rd_2);
let _e453 = select(10000f, (dot((_e432 - _e440), vec3<f32>(-0.8746f, 0f, -0.4848f)) / dot(_e443, vec3<f32>(-0.8746f, 0f, -0.4848f))), (dot(_e450, vec3<f32>(-0.8746f, 0f, -0.4848f)) < -0.001f));
let _e454 = min(_e449, _e453);
n_3 = select(vec3<f32>(-0.8746f, 0f, -0.4848f), vec3<f32>(0.2079f, 0f, -0.9781f), vec3((_e449 < _e453)));
let _e459 = (*rd_2)[1u];
phi_6613_ = _e454;
if (_e459 > 0.001f) {
let _e462 = (*ro_1)[1u];
let _e464 = (*rd_2)[1u];
let _e465 = ((_e433 - _e462) / _e464);
phi_6614_ = _e454;
if (_e465 < _e454) {
n_3 = vec3<f32>(0f, -1f, 0f);
phi_6614_ = _e465;
}
let _e468 = phi_6614_;
phi_6613_ = _e468;
}
let _e470 = phi_6613_;
let _e473 = given.uOwn[5i];
let _e474 = (_e473 > 0f);
phi_1815_ = _e474;
if _e474 {
let _e475 = (*rd_2)[1u];
phi_1815_ = (_e475 < -0.001f);
}
let _e478 = phi_1815_;
phi_6615_ = _e470;
if _e478 {
let _e480 = (*ro_1)[1u];
let _e482 = (*rd_2)[1u];
let _e483 = ((-1.9f - _e480) / _e482);
phi_6616_ = _e470;
if (_e483 < _e470) {
n_3 = vec3<f32>(0f, 1f, 0f);
phi_6616_ = _e483;
}
let _e486 = phi_6616_;
phi_6615_ = _e486;
}
let _e488 = phi_6615_;
let _e489 = (*ro_1);
let _e490 = (*rd_2);
let _e492 = (_e489 + (_e490 * _e488));
q_5 = _e492;
let _e494 = n_3[1u];
if (abs(_e494) > 0.5f) {
phi_6617_ = _e492.xz;
} else {
let _e500 = n_3[2u];
let _e503 = n_3[0u];
let _e507 = q_5[1u];
phi_6617_ = vec2<f32>(dot(_e492.xz, vec2<f32>(-(_e500), _e503)), _e507);
}
let _e510 = phi_6617_;
param_93 = ((_e510 * 1.1f) + vec2<f32>(3f, 3f));
let _e513 = noise_f((&param_93));
param_94 = ((_e510 * vec2<f32>(4f, 3f)) + vec2((4f * _e513)));
let _e518 = noise_f((&param_94));
param_95 = 0.6f;
let _e519 = rot_f((&param_95));
param_96 = ((_e519 * _e510) * vec2<f32>(9f, 30f));
let _e522 = noise_f((&param_96));
let _e529 = (vec3<f32>(0.87f, 0.835f, 0.775f) * (((0.95f + (0.06f * _e513)) + (0.04f * _e518)) + (0.02f * _e522)));
let _e530 = rlDye;
phi_6623_ = _e529;
if (_e530 > 0f) {
let _e532 = n_3[1u];
let _e537 = given.uKind[select(0i, 2i, (_e532 > 0.5f))];
param_97 = _e537;
let _e538 = rlDyed_f((&param_97));
let _e544 = rlDye;
phi_6623_ = mix(_e529, (_e538 * ((0.86f + (0.2f * _e513)) + (0.1f * _e518))), vec3(_e544));
}
let _e548 = phi_6623_;
param_98 = _e492;
let _e549 = rlShadow_f((&param_98));
let _e552 = given.uOwn[4i];
phi_6620_ = _e549;
if (_e552 < 0f) {
phi_6620_ = mix(_e549, 1f, (-0.75f * _e552));
}
let _e557 = phi_6620_;
let _e558 = n_3;
let _e559 = rlSun;
let _e562 = dot(_e492, _e492);
let _e572 = (_e492 - _e432);
let _e574 = abs(dot(_e572, vec3<f32>(0.2079f, 0f, -0.9781f)));
let _e576 = abs(dot(_e572, vec3<f32>(-0.8746f, 0f, -0.4848f)));
let _e578 = q_5[1u];
let _e579 = (_e433 - _e578);
let _e582 = select(_e574, _e576, all((_e558 == vec3<f32>(0.2079f, 0f, -0.9781f))));
let _e588 = n_3[1u];
if (abs(_e588) > 0.5f) {
phi_6618_ = ((1f - (0.2f * exp((_e574 * -3f)))) * (1f - (0.2f * exp((_e576 * -3f)))));
} else {
phi_6618_ = (1f - (0.22f * exp((_e579 * -3f))));
}
let _e608 = phi_6618_;
let _e610 = q_5[1u];
let _e615 = (*day_3);
let _e621 = (*day_3);
let _e623 = n_3[1u];
param_99 = _e492;
let _e630 = n_3;
param_100 = _e630;
let _e631 = rlThrow_f((&param_99), (&param_100));
return (_e548 * ((((((((_e615 * vec3<f32>(1.06f, 0.97f, 0.85f)) * 0.5f) * clamp(dot(_e558, _e559), 0f, 1f)) * _e557) * (1f - (0.3f * (1f - smoothstep(-1.8f, 0.2f, _e610))))) + (((_e621 * vec3<f32>(0.2f, 0.235f, 0.29f)) * select(0.9f, 0.75f, (_e623 < -0.5f))) * (1f - ((0.55f * clamp((-(dot(_e558, _e492)) / sqrt(_e562)), 0f, 1f)) / max(_e562, 1f))))) * ((1f - (0.22f * exp((_e582 * -3f)))) * _e608)) + (_e631 * 0.5f)));
}
fn rlRoomB_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, day_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_6: vec3<f32>;
var n_4: vec3<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var a_1: vec3<f32>;
var param_108: f32;
var param_109: vec3<f32>;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var k_4: vec3<f32>;
var param_112: vec3<f32>;
var phi_6624_: f32;
var phi_6625_: f32;
var phi_6627_: vec3<f32>;
var phi_6626_: vec3<f32>;
var phi_6630_: vec3<f32>;
var phi_6628_: vec3<f32>;
var phi_6631_: f32;
var phi_6633_: vec3<f32>;
let _e433 = given.uOwn[6i];
let _e434 = max(_e433, 0f);
let _e435 = (2.5f * _e434);
let _e437 = (*rd_3)[0u];
if (_e437 > 0f) {
let _e441 = (*ro_2)[0u];
phi_6624_ = ((2.1f + _e435) - _e441);
} else {
let _e445 = (*ro_2)[0u];
phi_6624_ = ((3.6f + _e435) + _e445);
}
let _e448 = phi_6624_;
let _e449 = (*rd_3)[0u];
let _e452 = (_e448 / max(abs(_e449), 0.0001f));
let _e454 = (*rd_3)[1u];
if (_e454 > 0f) {
let _e456 = rlTop;
let _e458 = (*ro_2)[1u];
phi_6625_ = (_e456 - _e458);
} else {
let _e461 = (*ro_2)[1u];
phi_6625_ = (_e461 - -1.55f);
}
let _e464 = phi_6625_;
let _e465 = (*rd_3)[1u];
let _e468 = (_e464 / max(abs(_e465), 0.0001f));
let _e470 = (2.1f + (_e434 * 5f));
let _e472 = (*ro_2)[2u];
let _e475 = (*rd_3)[2u];
let _e478 = min(_e452, min(_e468, ((_e470 - _e472) / _e475)));
let _e479 = (*ro_2);
let _e480 = (*rd_3);
let _e482 = (_e479 + (_e480 * _e478));
q_6 = _e482;
if (_e478 == _e468) {
let _e484 = (*rd_3)[1u];
n_4 = vec3<f32>(0f, select(1f, -1f, (_e484 > 0f)), 0f);
} else {
if (_e478 == _e452) {
let _e489 = (*rd_3)[0u];
n_4 = vec3<f32>(-(sign(_e489)), 0f, 0f);
} else {
n_4 = vec3<f32>(0f, 0f, -1f);
}
}
let _e496 = q_6[2u];
param_101 = (((_e482.xy * 1.2f) + vec2(_e496)) + vec2<f32>(5f, 5f));
let _e500 = noise_f((&param_101));
let _e502 = n_4[1u];
if (_e502 > 0.5f) {
let _e505 = q_6[0u];
let _e506 = (_e505 * 2.7777777f);
let _e507 = floor(_e506);
let _e508 = (_e506 - _e507);
let _e511 = given.uRes[1u];
let _e517 = smoothstep(0f, (0.012f + ((_e478 / _e511) * 2f)), min(_e508, (1f - _e508)));
let _e518 = q_6[0u];
let _e520 = q_6[2u];
param_102 = vec2<f32>((_e518 * 26f), ((_e520 * 1.6f) + (_e507 * 9f)));
let _e525 = noise_f((&param_102));
let _e526 = (_e507 + 2f);
param_103 = _e526;
let _e527 = hash11_f((&param_103));
let _e531 = (0.3f * (_e525 - 0.5f));
let _e535 = (0.4f + (0.6f * _e517));
let _e536 = ((vec3<f32>(0.36f, 0.25f, 0.17f) * ((0.75f + (0.3f * _e527)) + _e531)) * _e535);
let _e537 = rlDye;
phi_6627_ = _e536;
if (_e537 > 0f) {
let _e541 = given.uKind[2i];
param_104 = _e541;
let _e542 = rlDyed_f((&param_104));
param_105 = _e526;
let _e543 = hash11_f((&param_105));
let _e549 = rlDye;
phi_6627_ = mix(_e536, ((_e542 * ((0.75f + (0.3f * _e543)) + _e531)) * _e535), vec3(_e549));
}
let _e553 = phi_6627_;
param_106 = _e482;
let _e554 = n_4;
param_107 = _e554;
let _e555 = rlThrow_f((&param_106), (&param_107));
let _e558 = (*rd_3);
let _e559 = n_4;
let _e560 = reflect(_e558, _e559);
let _e562 = _e560.xz;
let _e570 = (_e482 + (_e560 * max((-(dot(_e482.xz, _e562)) / max(dot(_e562, _e562), 0.001f)), 0f)));
a_1 = _e570;
let _e574 = a_1[1u];
let _e575 = rlYc;
let _e577 = rlYc;
param_108 = clamp(_e574, -(_e575), _e577);
let _e579 = rlR_f((&param_108));
let _e580 = a_1[1u];
let _e584 = (0.1f + (0.08f * max((_e580 - -1.55f), 0f)));
let _e585 = rlI;
let _e586 = rlHue;
let _e595 = rlYc;
let _e597 = rlYc;
let _e599 = a_1[1u];
let _e608 = a_1[1u];
phi_6630_ = _e553;
phi_6628_ = (((_e553 * _e555) * 1.4f) + ((((((((_e586 * _e585) * vec3<f32>(1f, 0.72f, 0.45f)) * 0.16f) * (1f - smoothstep((_e579 - _e584), (_e579 + _e584), length(_e570.xz)))) * (1f - smoothstep((_e595 - _e584), (_e597 + _e584), abs(_e599)))) * (0.8f + (0.4f * _e525))) * _e517) * exp((-0.8f * (_e608 - -1.55f)))));
} else {
let _e615 = (0.92f + (0.14f * _e500));
let _e616 = (vec3<f32>(0.64f, 0.5f, 0.37f) * _e615);
let _e617 = rlDye;
phi_6626_ = _e616;
if (_e617 > 0f) {
let _e621 = given.uKind[0i];
param_109 = _e621;
let _e622 = rlDyed_f((&param_109));
let _e624 = rlDye;
phi_6626_ = mix(_e616, (_e622 * _e615), vec3(_e624));
}
let _e628 = phi_6626_;
param_110 = _e482;
let _e629 = n_4;
param_111 = _e629;
let _e630 = rlThrow_f((&param_110), (&param_111));
phi_6630_ = _e628;
phi_6628_ = ((_e628 * _e630) * 0.75f);
}
let _e634 = phi_6630_;
let _e636 = phi_6628_;
let _e639 = q_6[0u];
let _e642 = q_6[1u];
let _e644 = q_6[2u];
let _e647 = q_6[0u];
let _e650 = rlTop;
let _e651 = q_6[1u];
let _e655 = n_4;
k_4 = (min(vec3<f32>(((2.1f + _e435) - _e639), (_e642 - -1.55f), (_e470 - _e644)), vec3<f32>(((_e647 + 3.6f) + _e435), (_e650 - _e651), 9f)) + (abs(_e655) * 9f));
let _e660 = k_4[0u];
let _e667 = k_4[1u];
let _e675 = k_4[2u];
let _e682 = (_e636 * (((1f - (0.35f * exp((_e660 * -4f)))) * (1f - (0.35f * exp((_e667 * -4f))))) * (1f - (0.35f * exp((_e675 * -4f))))));
let _e683 = rlDayB;
phi_6633_ = _e682;
if (_e683 > 0f) {
param_112 = _e482;
let _e685 = rlShadow_f((&param_112));
let _e688 = given.uOwn[4i];
phi_6631_ = _e685;
if (_e688 < 0f) {
phi_6631_ = mix(_e685, 1f, (-0.75f * _e688));
}
let _e693 = phi_6631_;
let _e694 = rlDayB;
let _e696 = (*day_4);
let _e698 = n_4;
let _e699 = rlSun;
let _e704 = n_4[1u];
let _e710 = k_4[0u];
let _e711 = k_4[1u];
let _e712 = k_4[2u];
phi_6633_ = (_e682 + ((((_e634 * _e694) * _e696) * (((vec3<f32>(0.795f, 0.735f, 0.66f) * clamp(dot(_e698, _e699), 0f, 1f)) * _e693) + (vec3<f32>(0.36f, 0.38f, 0.42f) * (0.75f + (0.25f * _e704))))) * (1f - (0.3f * exp((-3f * min(_e710, min(_e711, _e712))))))));
}
let _e722 = phi_6633_;
return (_e722 + (_e634 * vec3<f32>(0.007f, 0.012f, 0.026f)));
}
fn rlSkin_f(q_7: ptr<function, vec3<f32>>) -> f32 {
var param_113: f32;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var phi_6602_: f32;
var phi_6604_: f32;
var phi_6603_: f32;
let _e424 = (*q_7);
let _e427 = max(length(_e424.xz), 0.001f);
let _e428 = (*q_7);
let _e433 = (*q_7)[1u];
param_113 = _e433;
param_114 = (_e428.xz / vec2(_e427));
let _e434 = rlF_f((&param_113), (&param_114));
let _e435 = rlB;
if _e435 {
let _e436 = (*q_7)[1u];
param_115 = _e436;
let _e437 = rlR_f((&param_115));
phi_6604_ = ((_e427 - _e437) * 0.75f);
} else {
let _e440 = rlA;
let _e441 = (*q_7)[1u];
if (_e441 > 0f) {
let _e443 = rlH;
phi_6602_ = _e443;
} else {
let _e444 = rlH;
phi_6602_ = (_e444 * 1.08f);
}
let _e447 = phi_6602_;
let _e448 = vec2<f32>(_e440, _e447);
let _e449 = (*q_7)[1u];
let _e450 = vec2<f32>(_e427, _e449);
let _e452 = length((_e450 / _e448));
phi_6604_ = ((_e452 * (_e452 - 1f)) / max(length((_e450 / (_e448 * _e448))), 0.001f));
}
let _e461 = phi_6604_;
let _e464 = given.uOwn[0i];
phi_6603_ = _e461;
if (_e464 != 0f) {
let _e466 = (*q_7)[1u];
param_116 = _e466;
let _e467 = rlR_f((&param_116));
let _e468 = (*q_7)[1u];
param_117 = (_e468 + 0.02f);
let _e470 = rlR_f((&param_117));
let _e471 = (*q_7)[1u];
param_118 = (_e471 - 0.02f);
let _e473 = rlR_f((&param_118));
let _e475 = ((_e470 - _e473) * 25f);
phi_6603_ = ((_e427 - _e467) / sqrt((1f + (_e475 * _e475))));
}
let _e482 = phi_6603_;
let _e483 = rlU;
if (_e483 > 0f) {
let _e485 = rlSagD;
param_119 = _e434;
let _e486 = rlSag_f((&param_119));
let _e487 = (*q_7);
param_120 = _e487.xz;
let _e489 = rlUp_f((&param_120));
param_121 = _e486;
param_122 = _e489;
let _e490 = rlSag2_f((&param_121), (&param_122));
let _e493 = (*q_7)[1u];
let _e495 = rlYc;
return max((_e482 + (_e485 * _e490)), (abs(_e493) - _e495));
}
let _e498 = rlSagD;
param_123 = _e434;
let _e499 = rlSag_f((&param_123));
let _e502 = (*q_7)[1u];
let _e504 = rlYc;
return max((_e482 + (_e498 * _e499)), (abs(_e502) - _e504));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_3: vec3<f32>;
var at: vec2<f32>;
var rd_4: vec3<f32>;
var lo: vec3<f32>;
var ld: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec3<f32>;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var bo: vec4<f32>;
var bl: vec3<f32>;
var o: vec4<f32>;
var param_139: f32;
var l_1: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: f32;
var a_2: vec3<f32>;
var param_151: f32;
var q_8: vec3<f32>;
var dr: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var q2_: vec3<f32>;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: vec2<f32>;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: vec2<f32>;
var param_169: f32;
var P: vec3<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var m_1: vec4<f32>;
var param_180: vec2<f32>;
var param_181: f32;
var sp: vec3<f32>;
var param_182: f32;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: vec3<f32>;
var param_194: vec3<f32>;
var q2_1: vec3<f32>;
var param_195: f32;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: vec3<f32>;
var param_203: f32;
var param_204: f32;
var phi_6642_: f32;
var phi_6643_: f32;
var phi_6644_: f32;
var phi_6645_: f32;
var phi_6647_: vec3<f32>;
var phi_3832_: bool;
var phi_3833_: bool;
var phi_6679_: vec3<f32>;
var phi_6649_: f32;
var phi_6655_: f32;
var phi_6656_: f32;
var phi_6660_: f32;
var phi_6659_: f32;
var phi_6658_: i32;
var phi_6666_: f32;
var phi_6668_: f32;
var phi_6664_: f32;
var phi_6665_: f32;
var phi_6663_: f32;
var phi_6740_: f32;
var phi_6739_: f32;
var phi_6669_: f32;
var phi_4263_: bool;
var phi_6686_: vec3<f32>;
var phi_6687_: vec3<f32>;
var phi_6691_: vec3<f32>;
var phi_6693_: vec3<f32>;
var phi_6718_: f32;
var phi_6712_: f32;
var phi_6710_: f32;
var phi_6707_: vec3<f32>;
var phi_6705_: i32;
var phi_4427_: bool;
var phi_6933_: f32;
var phi_6909_: f32;
var phi_6897_: f32;
var phi_6929_: f32;
var phi_6905_: f32;
var phi_6893_: f32;
var phi_4465_: bool;
var phi_6885_: vec3<f32>;
var phi_4492_: bool;
var phi_4558_: bool;
var phi_6936_: f32;
var phi_6912_: f32;
var phi_6900_: f32;
var phi_6934_: f32;
var phi_6910_: f32;
var phi_6898_: f32;
var phi_6925_: f32;
var phi_6901_: f32;
var phi_6889_: f32;
var phi_6716_: f32;
var local: vec3<f32>;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var phi_6722_: vec3<f32>;
var phi_6721_: vec3<f32>;
var phi_6720_: vec3<f32>;
var phi_6719_: i32;
var phi_6811_: vec3<f32>;
var phi_6810_: vec3<f32>;
var phi_4839_: bool;
var phi_4849_: bool;
var phi_4860_: bool;
var phi_4886_: bool;
var phi_6779_: f32;
var phi_6751_: bool;
var phi_6782_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6755_: vec3<f32>;
var phi_6758_: vec3<f32>;
var phi_6771_: vec3<f32>;
var phi_6777_: vec3<f32>;
var phi_6778_: vec3<f32>;
var phi_6835_: vec3<f32>;
var phi_6799_: f32;
var phi_6798_: i32;
var local_4: f32;
var phi_6824_: f32;
var phi_5884_: bool;
var phi_6825_: f32;
var phi_6826_: f32;
var phi_6841_: vec3<f32>;
var phi_6862_: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: f32;
let _e512 = given.uVar;
rlB = (_e512 > 0.5f);
let _e515 = given.uEnergy;
rlGain = (0.35f + (1.4f * _e515));
let _e518 = rlB;
rlA = select(1f, 0.6f, _e518);
let _e520 = rlB;
rlH = select(0.72f, 1.36f, _e520);
let _e522 = rlB;
if _e522 {
phi_6642_ = 1.25f;
} else {
let _e523 = rlH;
phi_6642_ = (_e523 * 0.968f);
}
let _e526 = phi_6642_;
rlYc = _e526;
let _e529 = given.uOwn[1i];
if (_e529 == 0f) {
phi_6643_ = 1f;
} else {
phi_6643_ = exp2((_e529 * select(2f, 1.05f, (_e529 > 0f))));
}
let _e536 = phi_6643_;
rlN = _e536;
let _e539 = given.uOwn[2i];
rlU = clamp((-2f * _e539), 0f, 1f);
rlHw = (1f - smoothstep(0.5f, 1f, -(_e539)));
let _e545 = rlB;
let _e547 = rlN;
rlUn = floor(((select(18f, 16f, _e545) * _e547) + 0.5f));
let _e553 = given.uOwn[0i];
let _e555 = rlB;
if ((_e553 > 0f) && !(_e555)) {
let _e558 = rlA;
rlA = mix(_e558, 0.74f, _e553);
let _e560 = rlH;
rlH = mix(_e560, 0.78f, _e553);
let _e562 = rlH;
rlYc = (_e562 * 0.968f);
}
let _e565 = rlB;
if ((_e553 < 0f) && !(_e565)) {
let _e568 = rlA;
let _e569 = -(_e553);
rlA = mix(_e568, 1.42f, _e569);
let _e571 = rlH;
rlH = mix(_e571, 0.46f, _e569);
let _e573 = rlH;
rlYc = (_e573 * mix(0.968f, 0.84f, _e569));
}
let _e578 = given.uOwn[7i];
rlDye = abs(_e578);
let _e582 = given.uOwn[3i];
rlOut = abs(_e582);
let _e584 = rlB;
if _e584 {
phi_6644_ = -1.55f;
} else {
let _e585 = rlH;
phi_6644_ = ((_e585 * -1.08f) - 0.22f);
}
let _e590 = phi_6644_;
rlG = _e590;
let _e591 = rlB;
let _e593 = rlB;
let _e597 = given.uOwn[5i];
rlTop = (select(1.36f, 1.75f, _e591) + (select(2f, 1.3f, _e593) * max(_e597, 0f)));
let _e601 = rlB;
if _e601 {
phi_6645_ = max((max(-(_e578), 0f) * step(0f, _e582)), max(_e582, 0f));
} else {
phi_6645_ = 0f;
}
let _e609 = phi_6645_;
rlDayB = _e609;
let _e610 = rlB;
let _e611 = rlDayB;
rlDay1_ = select(1f, _e611, _e610);
let _e613 = rlB;
let _e616 = given.uTime;
let _e622 = given.uLow;
let _e623 = rlGain;
rlSagD = (select(0.018f, 0.014f, _e613) * ((0.95f + (0.12f * sin((_e616 * 0.35f)))) - (0.62f * clamp((_e622 * _e623), 0f, 1f))));
let _e629 = rlN;
if (_e629 != 1f) {
let _e631 = rlN;
let _e632 = rlN;
let _e636 = rlSagD;
rlSagD = (_e636 / (_e631 * sqrt(sqrt(_e632))));
}
let _e638 = rlU;
if (_e638 > 0f) {
let _e640 = rlU;
let _e641 = rlHw;
let _e645 = rlSagD;
rlSagD = (_e645 * (1f + (_e640 * mix(3.4f, 0.6f, _e641))));
}
let _e648 = given.uLoop;
let _e649 = (6.2831855f * _e648);
let _e652 = cos(_e649);
rlLamp = vec3<f32>((0.26f * sin(_e649)), (0.05f * _e652), (-0.26f * _e652));
let _e656 = rlB;
if _e656 {
let _e657 = rlLamp;
rlLamp = ((_e657 * vec3<f32>(0.46153846f, 0f, 0.46153846f)) + vec3<f32>(0f, -0.45f, 0f));
}
let _e661 = rlB;
let _e663 = rlB;
let _e666 = given.uLevel;
let _e668 = rlGain;
let _e672 = given.uCue;
rlI = ((select(0.16f, 0.42f, _e661) + ((select(1.1f, 1.3f, _e663) * _e666) * _e668)) + (1.3f * _e672));
let _e677 = given.uKind[1i];
let _e680 = given.uPad;
let _e682 = rlGain;
rlHue = mix(vec3<f32>(1f, 0.8f, 0.56f), mix(vec3<f32>(1f, 0.6f, 0.3f), _e677, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(clamp((0.1f + ((0.9f * _e680) * _e682)), 0f, 1f)));
let _e688 = rlI;
let _e692 = rlHue;
rlHue = (_e692 * mix(vec3<f32>(1f, 0.72f, 0.45f), vec3<f32>(1f, 1f, 1f), vec3(smoothstep(0.1f, 1.1f, _e688))));
let _e694 = rlDye;
if (_e694 > 0f) {
let _e696 = rlHue;
let _e697 = rlHue;
let _e701 = given.uKind[3i];
let _e706 = given.uKind[3i][0u];
let _e710 = given.uKind[3i][1u];
let _e714 = given.uKind[3i][2u];
let _e721 = rlDye;
rlHue = mix(_e696, ((_e697 * 0.25f) + ((_e701 * 0.8f) / vec3(max(max(_e706, max(_e710, _e714)), 0.1f)))), vec3((0.6f * _e721)));
}
let _e725 = rlOut;
let _e727 = rlB;
if ((_e725 > 0f) && !(_e727)) {
let _e733 = rlI;
rlI = (_e733 + (0.35f * max(-(_e582), 0f)));
}
rlSun = vec3<f32>(-0.74535596f, 0.2981424f, -0.5962848f);
let _e735 = rlGain;
let _e744 = given.uMic;
let _e752 = (((vec3<f32>(1.15f, 1.15f, 1.15f) * (1f - (0.72f * clamp(((_e666 * _e735) + (0.5f * _e672)), 0f, 1f)))) * (1f + (0.15f * _e744))) * (1f + (0.05f * sin((_e616 * 0.13f)))));
phi_6647_ = _e752;
if (_e582 > 0f) {
phi_6647_ = mix(_e752, vec3<f32>(1.25f, 1.25f, 1.25f), vec3((0.6f * _e582)));
}
let _e758 = phi_6647_;
let _e759 = rlB;
let _e760 = !(_e759);
phi_3833_ = _e760;
if _e760 {
let _e761 = (_e578 < 0f);
phi_3832_ = _e761;
if !(_e761) {
phi_3832_ = (_e582 < 0f);
}
let _e765 = phi_3832_;
phi_3833_ = _e765;
}
let _e767 = phi_3833_;
phi_6679_ = _e758;
if _e767 {
let _e770 = max(-(_e578), -(_e582));
let _e776 = rlI;
rlI = (_e776 * (1f + (0.5f * _e770)));
phi_6679_ = (_e758 * (1f - (0.95f * _e770)));
}
let _e779 = phi_6679_;
let _e780 = rlDayB;
if (_e780 > 0f) {
let _e782 = rlDayB;
let _e785 = rlI;
rlI = (_e785 * (1f - (0.45f * _e782)));
}
let _e789 = given.uRes[0u];
let _e792 = given.uRes[1u];
let _e793 = (_e789 / _e792);
let _e794 = rlB;
let _e795 = select(4.4f, 4.7f, _e794);
let _e799 = given.uSpace;
let _e802 = rlB;
let _e804 = (select(2.3f, 1.24f, _e802) * (min(1f, (_e793 * 0.95f)) * mix(1.06f, 0.94f, _e799)));
let _e808 = rlB;
ro_3 = vec3<f32>((0.16f * sin((_e616 * 0.041f))), select(-1.35f, 0.2f, _e808), -(_e795));
let _e812 = rlOut;
let _e814 = rlB;
if ((_e812 > 0f) && !(_e814)) {
let _e818 = ro_3[1u];
let _e819 = rlOut;
ro_3[1u] = mix(_e818, -0.35f, _e819);
}
if (_e597 > 0f) {
let _e823 = ro_3[1u];
ro_3[1u] = mix(_e823, 2.3f, _e597);
}
if (_e597 < 0f) {
let _e827 = ro_3[1u];
let _e828 = rlB;
if _e828 {
phi_6649_ = -1.3f;
} else {
let _e829 = rlG;
let _e831 = rlOut;
phi_6649_ = mix(-2.9f, (_e829 + 0.25f), _e831);
}
let _e834 = phi_6649_;
ro_3[1u] = mix(_e827, _e834, -(_e597));
}
let _e837 = rlOut;
phi_6655_ = _e804;
if (_e837 > 0f) {
let _e839 = rlB;
let _e841 = rlOut;
phi_6655_ = (_e804 * (1f - (select(0.36f, 0f, _e839) * _e841)));
}
let _e846 = phi_6655_;
let _e847 = rlB;
at = select(vec2<f32>(-0.2f, -0.015f), vec2<f32>(0.26f, 0.015f), vec2(_e847));
let _e850 = smoothstep(0.6f, 1.6f, _e793);
let _e852 = at[0u];
at[0u] = (_e852 * _e850);
let _e854 = rlOut;
let _e856 = rlB;
if ((_e854 > 0f) && !(_e856)) {
let _e859 = at;
let _e862 = rlOut;
at = mix(_e859, vec2<f32>((-0.16f * _e850), 0.09f), vec2(_e862));
}
let _e865 = (*p_4);
let _e866 = at;
let _e868 = ro_3;
let _e871 = vec2(_e795);
let _e873 = ((_e865 - _e866) - ((_e868.xy * _e846) / _e871));
let _e877 = normalize(vec3<f32>(_e873.x, _e873.y, _e846));
rd_4 = _e877;
let _e878 = (_e846 * _e792);
let _e879 = (_e795 / _e878);
let _e883 = rlB;
let _e887 = given.uHits;
let _e889 = (1f - _e887);
let _e892 = rlB;
let _e894 = vec3<f32>(0f, select(1.9f, -1.55f, _e892), 0f);
lo = (_e868 - _e894);
ld = _e877;
param_124 = ((0.006f * sin((_e616 * 0.5f))) + (((select(0.03f, 0.012f, _e883) * 4f) * _e887) * _e889));
let _e896 = rot_f((&param_124));
param_125 = (0.4f * sin((_e616 * 0.008f)));
let _e900 = rot_f((&param_125));
let _e901 = lo;
let _e903 = (_e901.xy * _e896);
lo[0u] = _e903.x;
lo[1u] = _e903.y;
let _e908 = ld;
let _e910 = (_e908.xy * _e896);
ld[0u] = _e910.x;
ld[1u] = _e910.y;
let _e915 = lo;
let _e916 = (_e915 + _e894);
lo = _e916;
let _e918 = (_e916.xz * _e900);
lo[0u] = _e918.x;
lo[2u] = _e918.y;
let _e922 = ld;
let _e924 = (_e922.xz * _e900);
ld[0u] = _e924.x;
ld[2u] = _e924.y;
let _e928 = rlA;
let _e929 = (_e928 + 0.03f);
let _e930 = rlYc;
let _e932 = ld;
let _e933 = _e932.xz;
let _e934 = dot(_e933, _e933);
let _e935 = lo;
let _e936 = _e935.xz;
let _e937 = dot(_e936, _e933);
let _e943 = ((_e937 * _e937) - (_e934 * (dot(_e936, _e936) - (_e929 * _e929))));
phi_6739_ = 0f;
phi_6669_ = 0f;
if (_e943 > 0f) {
let _e945 = sqrt(_e943);
let _e946 = ld[1u];
if (abs(_e946) < 0.0001f) {
phi_6656_ = 0.0001f;
} else {
let _e949 = ld[1u];
phi_6656_ = _e949;
}
let _e951 = phi_6656_;
let _e952 = (1f / _e951);
let _e954 = lo[1u];
let _e956 = (((-0.01f - _e930) - _e954) * _e952);
let _e957 = lo[1u];
let _e959 = (((_e930 + 0.01f) - _e957) * _e952);
let _e960 = -(_e937);
phi_6660_ = 1f;
phi_6659_ = max(((_e960 - _e945) / _e934), min(_e956, _e959));
phi_6658_ = 0i;
phi_6666_ = 0f;
loop {
let _e970 = phi_6660_;
let _e972 = phi_6659_;
let _e974 = phi_6658_;
let _e976 = phi_6666_;
phi_6665_ = _e976;
phi_6663_ = _e970;
if (_e974 < 34i) {
if (_e972 > min(((_e960 + _e945) / _e934), max(_e956, _e959))) {
phi_6665_ = _e976;
phi_6663_ = _e970;
break;
}
let _e979 = lo;
let _e980 = ld;
param_126 = (_e979 + (_e980 * _e972));
let _e983 = rlSkin_f((&param_126));
phi_6668_ = _e976;
phi_6664_ = _e970;
if (_e983 < _e970) {
phi_6668_ = _e972;
phi_6664_ = _e983;
}
let _e986 = phi_6668_;
let _e988 = phi_6664_;
local_5 = _e988;
local_7 = _e986;
if (_e983 < 0.0006f) {
phi_6665_ = _e986;
phi_6663_ = _e988;
break;
}
local_6 = (_e972 + max((_e983 * 0.9f), 0.002f));
continue;
} else {
break;
}
continuing {
let _e2172 = local_5;
phi_6660_ = _e2172;
let _e2175 = local_6;
phi_6659_ = _e2175;
phi_6658_ = (_e974 + 1i);
let _e2179 = local_7;
phi_6666_ = _e2179;
}
}
let _e995 = phi_6665_;
let _e997 = phi_6663_;
phi_6740_ = _e995;
if (_e997 < 0.01f) {
let _e1002 = lo;
let _e1003 = ld;
param_127 = (_e1002 + (_e1003 * _e995));
let _e1006 = rlSkin_f((&param_127));
phi_6740_ = (_e995 + _e1006);
}
let _e1009 = phi_6740_;
phi_6739_ = _e1009;
phi_6669_ = (1f - smoothstep(0.1f, 1.2f, (_e997 / _e879)));
}
let _e1011 = phi_6739_;
let _e1013 = phi_6669_;
let _e1014 = (_e1013 < 1f);
phi_4263_ = _e1014;
if !(_e1014) {
let _e1018 = given.uOwn[4i];
phi_4263_ = (_e1018 < 0f);
}
let _e1021 = phi_4263_;
phi_6810_ = vec3<f32>(0f, 0f, 0f);
if _e1021 {
let _e1022 = rlOut;
phi_6687_ = vec3<f32>(0f, 0f, 0f);
if (_e1022 < 1f) {
let _e1024 = rlB;
if _e1024 {
let _e1025 = ro_3;
param_128 = _e1025;
param_129 = _e877;
param_130 = _e779;
let _e1026 = rlRoomB_f((&param_128), (&param_129), (&param_130));
phi_6686_ = _e1026;
} else {
let _e1027 = ro_3;
param_131 = _e1027;
param_132 = _e877;
param_133 = _e779;
let _e1028 = rlRoomA_f((&param_131), (&param_132), (&param_133));
phi_6686_ = _e1028;
}
let _e1030 = phi_6686_;
phi_6687_ = _e1030;
}
let _e1032 = phi_6687_;
let _e1033 = rlOut;
phi_6691_ = _e1032;
if (_e1033 > 0f) {
let _e1035 = ro_3;
param_134 = _e1035;
param_135 = _e877;
param_136 = _e779;
let _e1036 = rlOutside_f((&param_134), (&param_135), (&param_136));
let _e1037 = rlOut;
phi_6691_ = mix(_e1032, _e1036, vec3(_e1037));
}
let _e1041 = phi_6691_;
let _e1044 = given.uOwn[6i];
phi_6721_ = _e1041;
if (_e1044 != 0f) {
let _e1046 = rlOut;
if (_e1046 > 0f) {
param_137 = vec3<f32>(0f, 0f, 0f);
param_138 = _e779;
let _e1048 = rlSky_f((&param_137), (&param_138));
phi_6693_ = _e1048;
} else {
phi_6693_ = _e1041;
}
let _e1050 = phi_6693_;
let _e1051 = at;
let _e1052 = ro_3;
let _e1056 = (_e1051 + ((_e1052.xy * _e846) / _e871));
bo = vec4<f32>(0f, 0f, 0f, 0f);
bl = vec3<f32>(0f, 0f, -1f);
phi_6718_ = 1f;
phi_6712_ = 0f;
phi_6710_ = 0f;
phi_6707_ = _e1041;
phi_6705_ = 0i;
loop {
let _e1058 = phi_6718_;
let _e1060 = phi_6712_;
let _e1062 = phi_6710_;
let _e1064 = phi_6707_;
let _e1066 = phi_6705_;
local = _e1064;
local_1 = _e1062;
local_2 = _e1060;
local_3 = _e1058;
local_12 = _e1064;
if (_e1066 < 12i) {
let _e1068 = f32(_e1066);
param_139 = _e1068;
let _e1069 = rlOther_f((&param_139));
o = _e1069;
if (_e1044 > 0f) {
let _e1072 = o[0u];
o[0u] = (_e1072 / _e846);
}
let _e1075 = o[2u];
let _e1076 = (_e1075 + _e795);
let _e1077 = (_e846 / _e1076);
let _e1079 = o[3u];
let _e1081 = (_e1076 / (_e878 * _e1079));
let _e1082 = rlB;
if !(_e1082) {
let _e1089 = o[1u];
o[1u] = (_e1089 + (0.02f * sin(((_e616 * 0.23f) + _e1068))));
}
let _e1091 = (*p_4);
let _e1093 = o;
let _e1095 = ro_3;
let _e1100 = o[3u];
l_1 = (((_e1091 - _e1056) - ((_e1093.xy - _e1095.xy) * _e1077)) / vec2((_e1077 * _e1100)));
let _e1105 = l_1[0u];
let _e1107 = rlA;
let _e1108 = (abs(_e1105) < _e1107);
phi_4427_ = _e1108;
if _e1108 {
let _e1110 = l_1[1u];
let _e1112 = rlYc;
phi_4427_ = (abs(_e1110) < _e1112);
}
let _e1115 = phi_4427_;
phi_6929_ = _e1058;
phi_6905_ = _e1060;
phi_6893_ = _e1062;
if _e1115 {
let _e1116 = l_1[0u];
let _e1119 = l_1[1u];
param_140 = _e1119;
let _e1120 = rlR_f((&param_140));
phi_6933_ = _e1058;
phi_6909_ = _e1060;
phi_6897_ = _e1062;
if (abs(_e1116) < (_e1120 + _e1081)) {
let _e1123 = o;
bo = _e1123;
let _e1124 = l_1;
bl = vec3<f32>(_e1124.x, _e1124.y, _e1068);
let _e1129 = ro_3[1u];
let _e1131 = o[1u];
phi_6933_ = 1f;
phi_6909_ = _e1081;
phi_6897_ = ((_e1129 - _e1131) / _e1076);
}
let _e1135 = phi_6933_;
let _e1137 = phi_6909_;
let _e1139 = phi_6897_;
phi_6929_ = _e1135;
phi_6905_ = _e1137;
phi_6893_ = _e1139;
}
let _e1141 = phi_6929_;
let _e1143 = phi_6905_;
let _e1145 = phi_6893_;
let _e1146 = rlB;
let _e1147 = !(_e1146);
phi_4465_ = _e1147;
if _e1147 {
let _e1149 = l_1[1u];
let _e1150 = rlYc;
phi_4465_ = (_e1149 > _e1150);
}
let _e1153 = phi_4465_;
phi_6885_ = _e1064;
if _e1153 {
let _e1155 = rlOut;
let _e1159 = l_1[0u];
phi_6885_ = mix(_e1064, (_e1064 * 0.35f), vec3(((1f - _e1155) * (1f - smoothstep(0.008f, (0.008f + (2f * _e1081)), abs(_e1159))))));
}
let _e1167 = phi_6885_;
let _e1168 = (_e582 < 0f);
local_11 = _e1167;
phi_4492_ = _e1168;
if _e1168 {
let _e1170 = rd_4[1u];
phi_4492_ = (_e1170 < 0f);
}
let _e1173 = phi_4492_;
phi_6925_ = _e1141;
phi_6901_ = _e1143;
phi_6889_ = _e1145;
if _e1173 {
let _e1174 = (*p_4);
let _e1177 = o[0u];
let _e1178 = rlG;
let _e1181 = o[1u];
let _e1184 = ro_3;
let _e1189 = o[3u];
l_1 = (((_e1174 - _e1056) - ((vec2<f32>(_e1177, ((2f * _e1178) - _e1181)) - _e1184.xy) * _e1077)) / vec2((_e1077 * _e1189)));
let _e1194 = l_1[1u];
let _e1201 = l_1[1u];
let _e1207 = l_1[0u];
l_1[0u] = (_e1207 + ((0.05f * sin((((_e1194 * 23f) + (_e616 * 0.9f)) + _e1068))) * (1f + (0.5f * sin((_e1201 * 7f))))));
let _e1209 = l_1[1u];
l_1[1u] = -(_e1209);
let _e1211 = l_1[0u];
let _e1213 = rlA;
let _e1214 = (abs(_e1211) < _e1213);
phi_4558_ = _e1214;
if _e1214 {
let _e1215 = l_1[1u];
let _e1217 = rlYc;
phi_4558_ = (abs(_e1215) < _e1217);
}
let _e1220 = phi_4558_;
phi_6934_ = _e1141;
phi_6910_ = _e1143;
phi_6898_ = _e1145;
if _e1220 {
let _e1221 = l_1[0u];
let _e1223 = l_1[1u];
param_141 = _e1223;
let _e1224 = rlR_f((&param_141));
phi_6936_ = _e1141;
phi_6912_ = _e1143;
phi_6900_ = _e1145;
if (abs(_e1221) < _e1224) {
let _e1226 = o;
bo = _e1226;
let _e1227 = l_1;
bl = vec3<f32>(_e1227.x, _e1227.y, _e1068);
let _e1232 = o[1u];
let _e1234 = ro_3[1u];
phi_6936_ = 0.6f;
phi_6912_ = (_e1081 * 3f);
phi_6900_ = ((_e1232 - _e1234) / _e1076);
}
let _e1238 = phi_6936_;
let _e1240 = phi_6912_;
let _e1242 = phi_6900_;
phi_6934_ = _e1238;
phi_6910_ = _e1240;
phi_6898_ = _e1242;
}
let _e1244 = phi_6934_;
let _e1246 = phi_6910_;
let _e1248 = phi_6898_;
phi_6925_ = _e1244;
phi_6901_ = _e1246;
phi_6889_ = _e1248;
}
let _e1250 = phi_6925_;
let _e1252 = phi_6901_;
let _e1254 = phi_6889_;
local_8 = _e1250;
local_9 = _e1252;
local_10 = _e1254;
continue;
} else {
break;
}
continuing {
let _e2194 = local_8;
phi_6718_ = _e2194;
let _e2197 = local_9;
phi_6712_ = _e2197;
let _e2200 = local_10;
phi_6710_ = _e2200;
let _e2203 = local_11;
phi_6707_ = _e2203;
phi_6705_ = (_e1066 + 1i);
}
}
let _e1257 = bl[2u];
let _e2232 = local_12;
phi_6722_ = _e2232;
if (_e1257 >= 0f) {
if (_e1044 > 0f) {
let _e1260 = rlOut;
let _e1262 = bo[2u];
phi_6716_ = (_e1260 * (1f - exp((_e1262 * -0.07f))));
} else {
phi_6716_ = 0f;
}
let _e1269 = phi_6716_;
let _e1271 = local;
param_142 = _e1271;
let _e1272 = bl;
param_143 = _e1272.xy;
let _e1274 = bl[2u];
param_144 = _e1274;
let _e1276 = local_1;
param_145 = _e1276;
let _e1278 = local_2;
param_146 = _e1278;
param_147 = _e779;
param_148 = _e1050;
param_149 = _e1269;
let _e1280 = local_3;
param_150 = _e1280;
let _e1281 = rlMore_f((&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148), (&param_149), (&param_150));
phi_6722_ = _e1281;
}
let _e1283 = phi_6722_;
phi_6721_ = _e1283;
}
let _e1285 = phi_6721_;
let _e1286 = rlB;
if !(_e1286) {
let _e1288 = lo[2u];
let _e1290 = ld[2u];
let _e1292 = lo;
let _e1293 = ld;
a_2 = (_e1292 + (_e1293 * (-(_e1288) / _e1290)));
let _e1299 = a_2[0u];
let _e1303 = rlYc;
let _e1307 = a_2[1u];
let _e1310 = rlOut;
let _e1313 = a_2[0u];
phi_6811_ = mix(_e1285, ((vec3<f32>(0.2f, 0.185f, 0.17f) - vec3((8f * _e1313))) * _e779), vec3((((1f - smoothstep((0.011f - _e879), (0.011f + _e879), abs(_e1299))) * step(min(0.5f, (_e1303 - 0.05f)), _e1307)) * (1f - _e1310))));
} else {
phi_6720_ = _e1285;
phi_6719_ = 0i;
loop {
let _e1321 = phi_6720_;
let _e1323 = phi_6719_;
local_14 = _e1321;
if (_e1323 < 3i) {
let _e1325 = f32(_e1323);
let _e1328 = (0.6f + (_e1325 * 2.0943952f));
let _e1331 = vec2<f32>(sin(_e1328), cos(_e1328));
let _e1332 = (_e1331 * 0.22f);
let _e1333 = rlYc;
let _e1338 = vec3<f32>(_e1332.x, _e1332.y, -(_e1333)).xzy;
let _e1339 = (_e1331 * 0.42f);
let _e1344 = (vec3<f32>(_e1339.x, _e1339.y, -1.55f).xzy - _e1338);
let _e1345 = ro_3;
let _e1346 = (_e1338 - _e1345);
let _e1347 = dot(_e1344, _e877);
let _e1357 = clamp((((_e1347 * dot(_e877, _e1346)) - dot(_e1344, _e1346)) / max((dot(_e1344, _e1344) - (_e1347 * _e1347)), 0.0001f)), 0f, 1f);
let _e1359 = (_e1346 + (_e1344 * _e1357));
param_151 = dot(_e1359, _e877);
let _e1364 = rlSq_f((&param_151));
let _e1370 = rlI;
let _e1371 = rlHue;
local_13 = mix(_e1321, (vec3<f32>(0.02f, 0.016f, 0.012f) + (((_e1371 * _e1370) * 0.03f) * (1f - _e1357))), vec3((1f - smoothstep((0.011f - _e879), (0.011f + _e879), sqrt(max((dot(_e1359, _e1359) - _e1364), 0f))))));
continue;
} else {
break;
}
continuing {
let _e2236 = local_13;
phi_6720_ = _e2236;
phi_6719_ = (_e1323 + 1i);
}
}
let _e2240 = local_14;
phi_6811_ = _e2240;
}
let _e1381 = phi_6811_;
phi_6810_ = _e1381;
}
let _e1383 = phi_6810_;
phi_6862_ = _e1383;
if (_e1013 > 0f) {
let _e1385 = lo;
let _e1386 = ld;
let _e1388 = (_e1385 + (_e1386 * _e1011));
q_8 = _e1388;
let _e1389 = _e1388.xz;
let _e1391 = max(length(_e1389), 0.001f);
let _e1393 = (_e1389 / vec2(_e1391));
dr = _e1393;
let _e1394 = rlLamp;
let _e1395 = (_e1394 - _e1385);
param_152 = dot(_e1395, _e1386);
let _e1398 = rlSq_f((&param_152));
let _e1400 = max((dot(_e1395, _e1395) - _e1398), 0f);
let _e1401 = rlB;
let _e1402 = !(_e1401);
phi_4839_ = _e1402;
if _e1402 {
let _e1404 = q_8[1u];
let _e1405 = rlYc;
phi_4839_ = (_e1404 < (0.004f - _e1405));
}
let _e1410 = phi_4839_;
phi_4849_ = _e1410;
if _e1410 {
let _e1411 = rlYc;
param_153 = -(_e1411);
let _e1413 = rlR_f((&param_153));
phi_4849_ = (_e1391 < (_e1413 - 0.004f));
}
let _e1417 = phi_4849_;
let _e1418 = (_e597 != 0f);
phi_4860_ = _e1418;
if !(_e1418) {
phi_4860_ = (_e553 != 0f);
}
let _e1422 = phi_4860_;
let _e1423 = rlOut;
phi_6779_ = -1f;
phi_6751_ = _e1417;
if (_e1422 || (_e1423 > 0f)) {
let _e1427 = q_8[1u];
let _e1429 = select(-1f, 1f, (_e1427 > 0f));
let _e1430 = q_8[1u];
let _e1432 = rlYc;
let _e1434 = (abs(_e1430) > (_e1432 - 0.004f));
phi_4886_ = _e1434;
if _e1434 {
let _e1435 = rlYc;
param_154 = (_e1429 * _e1435);
let _e1437 = rlR_f((&param_154));
phi_4886_ = (_e1391 < (_e1437 - 0.004f));
}
let _e1441 = phi_4886_;
phi_6779_ = _e1429;
phi_6751_ = _e1441;
}
let _e1443 = phi_6779_;
let _e1445 = phi_6751_;
if _e1445 {
let _e1446 = rlA;
let _e1447 = rlH;
let _e1448 = rlB;
let _e1451 = rlA;
let _e1452 = vec3<f32>(_e1446, (_e1447 * select(1f, 1.3f, _e1448)), _e1451);
let _e1453 = (_e1388 / _e1452);
let _e1454 = ld;
let _e1455 = (_e1454 / _e1452);
let _e1456 = dot(_e1455, _e1455);
let _e1457 = dot(_e1453, _e1455);
let _e1469 = (_e1388 + (_e1454 * ((-(_e1457) + sqrt(max(((_e1457 * _e1457) - (_e1456 * (dot(_e1453, _e1453) - 1f))), 0f))) / _e1456)));
q2_ = _e1469;
let _e1470 = rlLamp;
let _e1471 = (_e1469 - _e1470);
let _e1472 = rlN;
let _e1473 = _e1469.xz;
let _e1479 = q2_[1u];
param_155 = _e1479;
param_156 = (_e1473 / vec2(max(length(_e1473), 0.001f)));
let _e1480 = rlF_f((&param_155), (&param_156));
let _e1482 = rlI;
let _e1483 = rlI;
let _e1487 = rlHue;
param_157 = ((abs((fract((2f * (_e1472 * _e1480))) - 0.5f)) - 0.5f) * 8.333334f);
let _e1502 = rlBell_f((&param_157));
let _e1507 = q2_[1u];
let _e1512 = (((((_e1487 * (_e1482 / (1f + (0.3f * _e1483)))) * (1f + (0.5f / (dot(_e1471, _e1471) + 0.15f)))) + (_e779 * 0.2f)) * (1f - (0.25f * _e1502))) * (0.75f + (0.35f * smoothstep(-0.6f, 0.3f, (-(_e1443) * _e1507)))));
let _e1513 = rlDye;
phi_6782_ = _e1512;
if (_e1513 > 0f) {
param_158 = (0.5f + (0.5f * _e1443));
let _e1517 = rlPapered_f((&param_158));
phi_6782_ = (_e1512 * _e1517);
}
let _e1520 = phi_6782_;
let _e1521 = rlI;
let _e1522 = rlHue;
let _e1525 = given.uKeys;
let _e1527 = rlGain;
let _e1536 = rlYc;
param_159 = (_e1443 * _e1536);
let _e1538 = rlR_f((&param_159));
let _e1544 = rlI;
let _e1545 = rlHue;
phi_6835_ = mix((vec3<f32>(0.1f, 0.085f, 0.07f) * (_e779 + (_e1545 * _e1544))), (_e1520 + (((_e1522 * _e1521) * (1f + ((3f * _e1525) * _e1527))) * exp((_e1400 * -33.333336f)))), vec3(smoothstep(-1f, 1f, (((_e1538 - 0.03f) - _e1391) / (_e879 * 2f)))));
} else {
let _e1552 = q_8[1u];
param_160 = _e1552;
param_161 = _e1393;
let _e1553 = rlF_f((&param_160), (&param_161));
let _e1554 = q_8[1u];
param_162 = (_e1554 + 0.004f);
let _e1556 = rlR_f((&param_162));
let _e1557 = q_8[1u];
param_163 = (_e1557 - 0.004f);
let _e1559 = rlR_f((&param_163));
let _e1562 = rlSagD;
let _e1563 = q_8[1u];
param_164 = (_e1563 + 0.004f);
param_165 = _e1393;
let _e1565 = rlF_f((&param_164), (&param_165));
param_166 = _e1565;
let _e1566 = rlSag_f((&param_166));
let _e1567 = q_8[1u];
param_167 = (_e1567 - 0.004f);
param_168 = _e1393;
let _e1569 = rlF_f((&param_167), (&param_168));
param_169 = _e1569;
let _e1570 = rlSag_f((&param_169));
let _e1576 = -(clamp((((_e1556 - _e1559) * 124.99999f) - ((_e1562 * (_e1566 - _e1570)) * 124.99999f)), -8f, 8f));
let _e1578 = q_8[0u];
let _e1580 = q_8[2u];
let _e1583 = atan2(_e1578, (-0.00001f - _e1580));
param_170 = _e1388;
param_171 = _e1583;
param_172 = _e1553;
param_173 = _e879;
let _e1584 = rlPaper_f((&param_170), (&param_171), (&param_172), (&param_173));
P = _e1584;
let _e1586 = dr[0u];
let _e1588 = dr[1u];
let _e1590 = dr[1u];
let _e1591 = dr[0u];
let _e1595 = P[2u];
let _e1600 = rlU;
phi_6753_ = normalize((vec3<f32>(_e1586, _e1576, _e1588) + ((vec3<f32>(_e1590, 0f, -(_e1591)) * _e1595) * 0.35f)));
if (_e1600 > 0f) {
param_174 = _e1389;
let _e1602 = rlUp_f((&param_174));
let _e1604 = min((_e1602 + 0.03f), 1f);
let _e1606 = max((_e1602 - 0.03f), 0f);
param_175 = _e1553;
let _e1607 = rlSag_f((&param_175));
let _e1608 = rlSagD;
param_176 = _e1607;
param_177 = _e1604;
let _e1610 = rlSag2_f((&param_176), (&param_177));
param_178 = _e1607;
param_179 = _e1606;
let _e1611 = rlSag2_f((&param_178), (&param_179));
let _e1616 = rlUn;
let _e1620 = dr[0u];
let _e1621 = dr[1u];
let _e1624 = dr[1u];
let _e1626 = dr[0u];
phi_6753_ = normalize((vec3<f32>(_e1620, _e1576, _e1621) - (vec3<f32>(-(_e1624), 0f, _e1626) * (((-(_e1608) * (_e1610 - _e1611)) / max((((_e1604 - _e1606) * 6.2831855f) / _e1616), 0.001f)) / _e1391))));
}
let _e1632 = phi_6753_;
let _e1633 = ld;
let _e1636 = clamp(-(dot(_e1632, _e1633)), 0f, 1f);
let _e1637 = clamp(_e1553, 0f, 15.999f);
let _e1638 = rlLamp;
let _e1639 = (_e1388 - _e1638);
let _e1640 = dot(_e1639, _e1639);
let _e1642 = given.uDrone;
let _e1643 = rlGain;
let _e1653 = rlB;
let _e1659 = rlB;
let _e1661 = (mix(0.05f, 0.22f, clamp((_e1642 * _e1643), 0f, 1f)) * select(1.3f, 0.5f, _e1659));
let _e1662 = -(_e1400);
let _e1669 = (exp((_e1662 / _e1661)) + (0.4f * exp((_e1662 / (_e1661 * 4f)))));
let _e1672 = q_8[1u];
let _e1674 = rlYc;
param_180 = vec2<f32>((0.5f + (_e1583 * 0.31f)), (0.5f - ((0.46f * _e1672) / _e1674)));
let _e1678 = piece_f((&param_180));
m_1 = _e1678;
let _e1681 = m_1[0u];
let _e1683 = m_1[1u];
let _e1685 = m_1[2u];
let _e1693 = m_1[3u];
let _e1695 = rlGain;
let _e1700 = m_1[3u];
let _e1702 = rlGain;
let _e1705 = (mix(vec3<f32>(1f, 1f, 1f), ((_e1678.xyz / vec3(max(max(_e1681, max(_e1683, _e1685)), 0.03f))) * 1.2f), vec3(clamp(((_e1693 * 0.6f) * _e1695), 0f, 1f))) * (1f + ((0.35f * _e1700) * _e1702)));
let _e1715 = given.uBands[i32(floor(_e1637))];
let _e1716 = rlI;
let _e1717 = rlI;
let _e1721 = rlHue;
let _e1725 = rlB;
let _e1728 = rlB;
let _e1736 = rlGain;
param_181 = sin((3.1415927f * fract(_e1637)));
let _e1740 = rlSq_f((&param_181));
let _e1745 = given.uTravel;
let _e1748 = (0.8f * sin((_e1745 * 0.17f)));
sp = (vec3<f32>(sin(_e1748), 0f, -(cos(_e1748))) * 0.8f);
let _e1754 = rlH;
sp[1u] = ((0.4f * _e1754) * sin(((_e1745 * 0.11f) + 1f)));
let _e1761 = sp[1u];
param_182 = _e1761;
let _e1762 = rlR_f((&param_182));
let _e1763 = sp;
let _e1765 = (_e1763.xz * _e1762);
sp[0u] = _e1765.x;
sp[2u] = _e1765.y;
let _e1770 = sp;
let _e1771 = (_e1388 - _e1770);
let _e1774 = given.uKind[3i];
let _e1777 = given.uPhrase;
let _e1779 = rlGain;
let _e1787 = rlB;
phi_6755_ = vec3<f32>(-0.42f, 0.22f, -0.85f);
if _e1787 {
phi_6755_ = vec3<f32>(-0.35f, 0.65f, -0.4f);
}
let _e1789 = phi_6755_;
let _e1794 = given.uKind[4i];
let _e1795 = mix(_e1794, vec3<f32>(1f, 0.85f, 0.65f), vec3<f32>(0.5f, 0.5f, 0.5f));
let _e1797 = rlGain;
param_183 = ((length((_e1388 - _e1789)) - (1.7f * _e889)) * 3.846154f);
let _e1803 = rlBell_f((&param_183));
let _e1807 = P[0u];
let _e1808 = (((((((((_e1721 * (_e1716 / (1f + (0.36f * _e1717)))) * _e1705) * exp((vec3<f32>(0.6f, 1.35f, 2.5f) * (_e1636 - 1f)))) * select(1.15f, 1.7f, _e1725)) * ((select(0.24f, 0.14f, _e1728) + (0.42f * (clamp((0.3f + ((0.7f * dot(_e1632, _e1639)) / sqrt(_e1640))), 0f, 1f) / (((_e1640 * 1.3f) / select(1f, 0.3f, _e1653)) + 0.3f)))) + ((1.05f * _e1669) * _e1636))) * (1f + ((_e1715 * _e1736) * _e1740))) + ((((mix(_e1774, vec3<f32>(1f, 0.9f, 0.75f), vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1777) * _e1779) * 0.05f) / vec3((dot(_e1771, _e1771) + 0.035f)))) + ((((_e1795 * _e887) * _e1797) * 1.3f) * _e1803)) * _e1807);
let _e1809 = rlB;
let _e1811 = rlDayB;
if (!(_e1809) || (_e1811 > 0f)) {
param_184 = _e1632;
let _e1814 = P[0u];
param_185 = _e1814;
let _e1815 = rlDaylight_f((&param_184), (&param_185));
phi_6758_ = _e1815;
} else {
phi_6758_ = vec3<f32>(0f, 0f, 0f);
}
let _e1817 = phi_6758_;
let _e1818 = rlB;
if !(_e1818) {
let _e1822 = P[1u];
phi_6771_ = (_e1808 + (((_e779 * _e1817) * _e1822) * vec3<f32>(0.95f, 0.93f, 0.885f)));
} else {
let _e1827 = P[1u];
let _e1829 = rlDayB;
let _e1832 = P[1u];
phi_6771_ = (_e1808 + ((vec3<f32>(0.01f, 0.012f, 0.018f) * _e1827) + ((((_e779 * _e1829) * _e1817) * _e1832) * 0.92f)));
}
let _e1838 = phi_6771_;
let _e1839 = rlDye;
phi_6777_ = _e1838;
if (_e1839 > 0f) {
let _e1842 = rlB;
let _e1847 = q_8[1u];
let _e1848 = rlYc;
param_186 = (floor((((_e1583 + 10f) * select(13f, 9f, _e1842)) * 0.15915494f)) + 3f);
let _e1851 = hash11_f((&param_186));
param_187 = smoothstep(-0.7f, 0.8f, ((_e1847 / _e1848) + (0.5f * (_e1851 - 0.5f))));
let _e1856 = rlPapered_f((&param_187));
phi_6777_ = (_e1838 * _e1856);
}
let _e1859 = phi_6777_;
let _e1862 = given.uOwn[4i];
phi_6778_ = _e1859;
if (_e1862 > 0f) {
let _e1864 = q_8[1u];
param_188 = _e1864;
param_189 = _e1393;
let _e1865 = rlF_f((&param_188), (&param_189));
param_190 = _e1393;
param_191 = clamp(_e1865, 0f, 15.999f);
param_192 = (0.05f + (_e879 * 5f));
let _e1869 = rlHoles_f((&param_190), (&param_191), (&param_192));
param_193 = _e677;
let _e1870 = rlDyed_f((&param_193));
let _e1871 = rlDye;
let _e1873 = mix(vec3<f32>(0.5f, 0.36f, 0.2f), _e1870, vec3(_e1871));
let _e1874 = rlSun;
let _e1875 = ld;
let _e1878 = rlDay1_;
let _e1880 = rlSun;
let _e1893 = rlDay1_;
let _e1899 = rlI;
let _e1901 = rlHue;
let _e1909 = rlGain;
let _e1911 = ((((_e1873 * (vec3<f32>(0.05f, 0.05f, 0.05f) + ((_e779 * _e1878) * (0.22f + (0.7f * clamp(dot(_e1632, _e1880), 0f, 1f)))))) + (((_e1873 + vec3<f32>(0.15f, 0.15f, 0.15f)) * pow(clamp(dot(_e1632, normalize((_e1874 - _e1875))), 0f, 1f), 24f)) * (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e779 * (0.6f * _e1893))))) + ((((_e1873 * _e1899) * _e1901) * 0.1f) * (1f - _e1636))) + ((((_e1873 * 0.22f) * _e1795) * _e887) * _e1909));
let _e1912 = rlI;
let _e1913 = rlI;
let _e1917 = rlHue;
phi_6778_ = mix(_e1859, mix(_e1911, ((((_e1917 * (_e1912 / (1f + (0.25f * _e1913)))) * _e1705) * ((0.7f + ((2.6f * _e1669) * _e1636)) + ((0.9f * _e1636) * _e1636))) + (_e1911 * 0.3f)), vec3(_e1869)), vec3(_e1862));
}
let _e1934 = phi_6778_;
let _e1935 = rlYc;
let _e1936 = q_8[1u];
phi_6835_ = mix(_e1934, (_e1934 * 0.3f), vec3((1f - smoothstep(0.02f, 0.035f, (_e1935 - abs(_e1936))))));
}
let _e1945 = phi_6835_;
let _e1948 = given.uOwn[4i];
phi_6841_ = _e1945;
if (_e1948 < 0f) {
phi_6799_ = (_e1011 + 0.03f);
phi_6798_ = 0i;
loop {
let _e1952 = phi_6799_;
let _e1954 = phi_6798_;
local_4 = _e1952;
if (_e1954 < 14i) {
let _e1956 = lo;
let _e1957 = ld;
param_194 = (_e1956 + (_e1957 * _e1952));
let _e1960 = rlSkin_f((&param_194));
let _e1961 = -(_e1960);
if (_e1961 < 0.004f) {
break;
}
local_15 = (_e1952 + max(_e1961, 0.02f));
continue;
} else {
break;
}
continuing {
let _e2258 = local_15;
phi_6799_ = _e2258;
phi_6798_ = (_e1954 + 1i);
}
}
let _e1966 = lo;
let _e1967 = ld;
let _e1969 = local_4;
let _e1971 = (_e1966 + (_e1967 * _e1969));
q2_1 = _e1971;
let _e1972 = rlLamp;
let _e1973 = (_e1971 - _e1972);
let _e1974 = _e1971.xz;
let _e1975 = length(_e1974);
let _e1978 = (_e1974 / vec2(max(_e1975, 0.001f)));
let _e1979 = rlN;
let _e1982 = q2_1[1u];
let _e1983 = rlYc;
let _e1985 = rlYc;
param_195 = clamp(_e1982, -(_e1983), _e1985);
param_196 = _e1978;
let _e1987 = rlF_f((&param_195), (&param_196));
let _e1989 = fract(((2f * _e1979) * _e1987));
let _e1990 = rlYc;
let _e1992 = rlYc;
let _e1993 = q2_1[1u];
let _e1996 = (1f - smoothstep((_e1990 - 0.02f), _e1992, abs(_e1993)));
let _e1997 = rlHw;
let _e1999 = min(_e1989, (1f - _e1989));
param_197 = (_e1999 * 7.142857f);
let _e2002 = rlBell_f((&param_197));
let _e2004 = ((_e1997 * _e2002) * _e1996);
let _e2005 = rlU;
phi_6824_ = _e2004;
if (_e2005 > 0f) {
param_198 = _e1978;
let _e2007 = rlUp_f((&param_198));
param_199 = _e2007;
param_200 = _e1975;
param_201 = (0.012f + _e879);
let _e2009 = rlUpRib_f((&param_199), (&param_200), (&param_201));
phi_6824_ = max(_e2004, (_e2009 * _e1996));
}
let _e2013 = phi_6824_;
let _e2016 = given.uKind[2i];
param_202 = _e2016;
let _e2017 = rlDyed_f((&param_202));
let _e2018 = rlDye;
let _e2020 = mix(vec3<f32>(0.34f, 0.25f, 0.16f), _e2017, vec3(_e2018));
let _e2021 = rlI;
let _e2022 = rlHue;
let _e2025 = rlDay1_;
let _e2039 = rlI;
let _e2040 = rlHue;
let _e2043 = given.uKeys;
let _e2045 = rlGain;
let _e2061 = q_8[1u];
let _e2063 = rlYc;
let _e2065 = (abs(_e2061) > (_e2063 - 0.04f));
phi_5884_ = _e2065;
if _e2065 {
let _e2066 = q_8[1u];
let _e2068 = rlYc;
param_203 = (sign(_e2066) * _e2068);
let _e2070 = rlR_f((&param_203));
phi_5884_ = (_e1391 > (_e2070 - 0.05f));
}
let _e2074 = phi_5884_;
if _e2074 {
phi_6826_ = 1f;
} else {
let _e2075 = q_8[1u];
let _e2077 = rlYc;
if (abs(_e2075) > (_e2077 - 0.004f)) {
phi_6825_ = 0f;
} else {
let _e2080 = rlRib;
phi_6825_ = clamp((1.6f * _e2080), 0f, 1f);
}
let _e2084 = phi_6825_;
phi_6826_ = _e2084;
}
let _e2086 = phi_6826_;
let _e2087 = rlDay1_;
let _e2090 = dr[0u];
let _e2092 = dr[1u];
let _e2094 = rlSun;
let _e2101 = rlI;
let _e2103 = rlHue;
let _e2107 = rlGain;
let _e2111 = given.uKind[4i];
phi_6841_ = mix(_e1945, mix((mix(_e1383, (_e2020 * ((((_e779 * _e2025) * 0.6f) + (((_e2022 * _e2021) * 0.6f) / vec3((dot(_e1973, _e1973) + 0.3f)))) + vec3<f32>(0.02f, 0.02f, 0.02f))), vec3((clamp(_e2013, 0f, 1f) * 0.9f))) + (((_e2040 * _e2039) * (1f + ((2f * _e2043) * _e2045))) * ((0.5f * exp((_e1400 * -20f))) + (2f * exp(((-(_e1400) * _e1400) * 16666.668f)))))), (_e2020 * (((vec3<f32>(0.03f, 0.03f, 0.03f) + ((_e779 * _e2087) * (0.5f + (0.4f * clamp(dot(vec3<f32>(_e2090, 0f, _e2092), _e2094), 0f, 1f))))) + (_e2103 * (0.25f * _e2101))) + (_e2111 * ((0.5f * _e887) * _e2107)))), vec3(_e2086)), vec3(-(_e1948)));
}
let _e2121 = phi_6841_;
phi_6862_ = mix(_e1383, _e2121, vec3(_e1013));
}
let _e2125 = phi_6862_;
let _e2126 = ro_3;
let _e2127 = -(_e2126);
param_204 = dot(_e2127, _e877);
let _e2130 = rlSq_f((&param_204));
let _e2133 = sqrt(max((dot(_e2127, _e2127) - _e2130), 0f));
let _e2134 = rlI;
let _e2135 = rlHue;
let _e2137 = rlB;
let _e2141 = given.uDrone;
let _e2142 = rlGain;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max((_e2125 + ((((_e2135 * _e2134) * select(0.03f, 0.06f, _e2137)) * ((0.4f + clamp((_e2141 * _e2142), 0f, 1f)) + (0.6f * _e744))) * exp((_e2133 * -2f)))), vec3<f32>(0f, 0f, 0f)) * -1.35f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_205: f32;
var phi_6972_: f32;
let _e416 = given.uStand[0u];
param_205 = _e416;
let _e417 = rot_f((&param_205));
let _e418 = (*p_5);
(*p_5) = (_e417 * _e418);
let _e422 = given.uBend[0u];
if (_e422 > 1.5f) {
let _e424 = (6.2831855f / _e422);
let _e425 = (*p_5);
let _e426 = length(_e425);
if (_e426 > 0.00001f) {
let _e429 = (*p_5)[1u];
let _e431 = (*p_5)[0u];
phi_6972_ = atan2(_e429, _e431);
} else {
phi_6972_ = 0f;
}
let _e434 = phi_6972_;
let _e441 = abs(((_e434 - (floor((_e434 / _e424)) * _e424)) - (3.1415927f / _e422)));
(*p_5) = (vec2<f32>(cos(_e441), sin(_e441)) * _e426);
}
let _e448 = given.uBend[1u];
let _e450 = (*p_5);
let _e451 = (*p_5);
let _e456 = (*p_5);
(*p_5) = (_e456 * max(0.2f, (1f + ((0.55f * _e448) * dot(_e450, _e451)))));
let _e460 = given.uBend[2u];
let _e463 = (*p_5)[1u];
let _e466 = given.uTime;
let _e470 = (*p_5)[1u];
let _e478 = (*p_5)[0u];
let _e483 = (*p_5)[0u];
let _e492 = (*p_5);
(*p_5) = (_e492 + (vec2<f32>((sin(((_e463 * 9f) + (_e466 * 0.53f))) + (0.6f * sin(((_e470 * 21f) - (_e466 * 0.71f))))), (sin(((_e478 * 8f) - (_e466 * 0.47f))) + (0.6f * sin(((_e483 * 19f) + (_e466 * 0.67f)))))) * (0.02f * _e460)));
let _e494 = (*p_5);
let _e497 = given.uStand[3u];
let _e501 = given.uStand;
return ((_e494 / vec2(_e497)) + _e501.yz);
}
fn main_1() {
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec3<f32>;
var param_209: vec2<f32>;
var param_210: vec3<f32>;
var param_211: f32;
var param_212: vec3<f32>;
var param_213: vec2<f32>;
var phi_6590_: vec2<f32>;
var phi_6591_: vec3<f32>;
let _e421 = gl_FragCoord_1[0u];
let _e424 = given.uRes[1u];
let _e426 = gl_FragCoord_1[1u];
let _e428 = gl_FragCoord_1;
let _e433 = vec4<f32>(_e421, (_e424 - _e426), _e428.z, _e428.w).xy;
let _e435 = given.uRes;
let _e439 = ((_e433 - (_e435 * 0.5f)) / vec2(_e424));
let _e441 = given.uSize;
let _e444 = (_e439 / vec2((0.5f + _e441)));
let _e446 = given.uWorld;
let _e447 = (_e446 > 0.5f);
phi_6590_ = _e444;
if _e447 {
param_206 = _e444;
let _e448 = worldStand_f((&param_206));
phi_6590_ = _e448;
}
let _e450 = phi_6590_;
param_207 = _e450;
let _e451 = render_f((&param_207));
let _e452 = max(_e451, vec3<f32>(0f, 0f, 0f));
phi_6591_ = _e452;
if _e447 {
param_208 = _e452;
param_209 = _e439;
let _e453 = worldColour_f((&param_208), (&param_209));
phi_6591_ = _e453;
}
let _e455 = phi_6591_;
param_210 = _e455;
let _e457 = given.uHue;
param_211 = _e457;
let _e458 = hueShift_f((&param_210), (&param_211));
param_212 = _e458;
let _e459 = grade_f((&param_212));
let _e461 = given.uTime;
param_213 = (_e433 + vec2((fract(_e461) * 91.7f)));
let _e466 = hash21_f((&param_213));
let _e471 = clamp((_e459 + vec3(((_e466 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e471.x, _e471.y, _e471.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
