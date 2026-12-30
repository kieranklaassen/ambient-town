const table_0: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(0.1219f, 0.9925f, 4.7f), vec3<f32>(-0.848f, 0.5299f, 4f), vec3<f32>(-0.766f, -0.6428f, 3.5f), vec3<f32>(0.4695f, -0.8829f, 3.7f), vec3<f32>(0.9816f, 0.1908f, 4f));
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
var<private> esPull: f32;
var<private> esTone: vec3<f32>;
var<private> esNx: f32;
var<private> esUp: f32;
var<private> esOcc: f32;
var<private> esSelf: vec3<f32>;
var<private> esWood: vec3<f32>;
var<private> esPx: f32;
var<private> esLamp: vec3<f32>;
var<private> esWet: bool;
var<private> esAmb: vec3<f32>;
var<private> esGlow: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e412 = (*p);
(*p) = fract((_e412 * vec2<f32>(105.354f, 406.228f)));
let _e415 = (*p);
let _e416 = (*p);
let _e419 = (*p);
(*p) = (_e419 + vec2(dot(_e415, (_e416 + vec2<f32>(47.04f, 47.04f)))));
let _e423 = (*p)[0u];
let _e425 = (*p)[1u];
return fract((_e423 * _e425));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e412 = (*c);
let _e420 = (*c)[2u];
let _e424 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e412.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e424)) * _e420);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e414 = (*c_1);
let _e419 = (*c_1);
let _e425 = (*c_1)[2u];
let _e427 = (*c_1)[1u];
let _e430 = mix(vec4<f32>(_e414.z, _e414.y, -1f, 0.6666667f), vec4<f32>(_e419.y, _e419.z, 0f, -0.33333334f), vec4(step(_e425, _e427)));
q = _e430;
let _e433 = (*c_1)[0u];
let _e438 = (*c_1)[0u];
let _e443 = q[0u];
let _e444 = (*c_1)[0u];
r = mix(vec4<f32>(_e430.x, _e430.y, _e430.w, _e433), vec4<f32>(_e438, _e430.y, _e430.z, _e430.x), vec4(step(_e443, _e444)));
let _e449 = r[0u];
let _e451 = r[3u];
let _e453 = r[1u];
let _e455 = (_e449 - min(_e451, _e453));
let _e457 = r[2u];
let _e458 = r[3u];
let _e459 = r[1u];
let _e466 = r[0u];
let _e469 = r[0u];
return vec3<f32>(abs((_e457 + ((_e458 - _e459) / ((6f * _e455) + 0.000001f)))), (_e455 / (_e466 + 0.000001f)), _e469);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6460_: bool;
let _e416 = given.uCalm;
let _e417 = (_e416 <= 0f);
phi_6460_ = _e417;
if _e417 {
let _e419 = given.uPull;
phi_6460_ = (_e419 <= 0f);
}
let _e422 = phi_6460_;
if _e422 {
let _e423 = (*c_2);
return _e423;
}
let _e424 = (*c_2);
param = _e424;
let _e425 = gradeToHsv_f((&param));
h = _e425;
let _e427 = given.uArcMid;
let _e429 = given.uArcWide;
let _e431 = h[0u];
let _e439 = h[1u];
let _e442 = h[2u];
param_1 = vec3<f32>(fract((_e427 + (_e429 * sin((6.2831855f * (_e431 - 0.32f)))))), (_e439 * 0.9f), _e442);
let _e444 = gradeToRgb_f((&param_1));
let _e445 = (*c_2);
let _e447 = given.uPull;
(*c_2) = mix(_e445, _e444, vec3(_e447));
let _e450 = (*c_2);
let _e452 = (*c_2);
(*c_2) = mix(_e452, vec3(dot(_e450, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e416));
let _e456 = min(_e416, 0.5f);
let _e457 = (*c_2);
return ((_e457 * (1f - (0.2f * _e456))) + vec3((0.024f * _e456)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e413 = (*turn);
let _e414 = (_e413 * 6.2831855f);
let _e415 = cos(_e414);
let _e416 = (*c_3);
let _e418 = (*c_3);
let _e423 = (*c_3);
return (((_e416 * _e415) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e418) * sin(_e414))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e423)) * (1f - _e415)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e412 = (*c_4);
return dot(_e412, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6824_: f32;
var phi_6825_: vec3<f32>;
var phi_6826_: f32;
let _e416 = (*c_5);
let _e420 = given.uTouch[0u];
(*c_5) = (min(_e416, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e420)));
let _e424 = (*c_5);
let _e427 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e424, vec3((1f + (select(1.1f, 0.7f, (_e427 < 0f)) * _e427)))), vec3<f32>(0f, 0f, 0f));
let _e435 = (*c_5);
param_2 = _e435;
let _e436 = worldLight_f((&param_2));
let _e439 = given.uTouch[3u];
phi_6824_ = _e436;
if (_e439 > 0f) {
let _e441 = (*c_5);
(*c_5) = max((_e441 + vec3((_e439 * (1f - (2f * min(_e436, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e449 = (*c_5);
param_3 = _e449;
let _e450 = worldLight_f((&param_3));
phi_6824_ = _e450;
}
let _e452 = phi_6824_;
let _e454 = given.uToned;
if (_e454 > 0f) {
let _e456 = clamp(_e452, 0f, 1f);
if (_e456 < 0.5f) {
let _e460 = given.uTones[0i];
let _e463 = given.uTones[1i];
phi_6825_ = mix(_e460, _e463, vec3(smoothstep(0f, 0.5f, _e456)));
} else {
let _e469 = given.uTones[1i];
let _e472 = given.uTones[2i];
phi_6825_ = mix(_e469, _e472, vec3(smoothstep(0.5f, 1f, _e456)));
}
let _e477 = phi_6825_;
let _e478 = (*c_5);
(*c_5) = mix(_e478, _e477, vec3(_e454));
}
let _e481 = (*c_5);
param_4 = _e481;
let _e482 = worldLight_f((&param_4));
let _e484 = (*c_5);
let _e487 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e482), _e484, vec3((1f + (select(1.2f, 1f, (_e487 < 0f)) * _e487)))), vec3<f32>(0f, 0f, 0f));
let _e497 = given.uMist[3u];
if (_e497 > 0f) {
let _e500 = (*p_1)[1u];
let _e502 = clamp((0.5f + _e500), 0f, 1f);
let _e504 = given.uMistFrom;
if (_e504 < 0f) {
phi_6826_ = mix(1f, (1f - _e502), -(_e504));
} else {
phi_6826_ = mix(1f, _e502, _e504);
}
let _e511 = phi_6826_;
let _e512 = (*c_5);
let _e514 = given.uMist;
(*c_5) = mix(_e512, _e514.xyz, vec3(clamp((_e497 * mix(1f, (1.4f * _e511), abs(_e504))), 0f, 1f)));
}
let _e523 = (*c_5);
let _e525 = given.uEdge;
let _e526 = (*p_1);
return (_e523 * (1f - (_e525 * smoothstep(0.3f, 1.05f, length((_e526 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e412 = (*light);
(*light) = max(_e412, vec3<f32>(0f, 0f, 0f));
let _e414 = (*light);
let _e415 = (*light);
let _e419 = (*light);
(*light) = ((_e414 * (vec3<f32>(1f, 1f, 1f) + (_e415 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e419));
let _e422 = (*light);
return pow(_e422, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn esOff_f(lo: ptr<function, f32>, hi: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e414 = (*lo);
let _e415 = (*hi);
let _e416 = (*x);
return (1f - smoothstep(_e414, _e415, _e416));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e414 = (*p_2);
param_5 = _e414;
let _e415 = hash21_f((&param_5));
let _e416 = (*p_2);
param_6 = ((_e416 + vec2(_e415)) + vec2<f32>(17.3f, 17.3f));
let _e420 = hash21_f((&param_6));
return vec2<f32>(_e415, _e420);
}
fn esWave_f(x_1: ptr<function, f32>) -> f32 {
let _e412 = (*x_1);
(*x_1) = ((abs((fract(_e412) - 0.5f)) * 4f) - 1f);
let _e418 = (*x_1);
let _e419 = (*x_1);
let _e421 = (*x_1);
return (_e418 * (1.5f - ((0.5f * _e419) * _e421)));
}
fn esDust_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_7: f32;
var param_8: f32;
var h_1: vec2<f32>;
var param_9: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
let _e420 = (*p_3);
let _e423 = given.uTime;
param_7 = (_e423 * 0.017f);
let _e425 = esWave_f((&param_7));
param_8 = (_e423 * 0.011f);
let _e428 = esWave_f((&param_8));
(*p_3) = ((_e420 * 13f) + vec2<f32>((0.4f * _e425), (60f + _e428)));
let _e432 = (*p_3);
param_9 = floor(_e432);
let _e434 = hash22_f((&param_9));
h_1 = _e434;
let _e435 = (*p_3);
param_10 = 0f;
param_11 = 0.055f;
param_12 = length(((fract(_e435) - vec2<f32>(0.2f, 0.2f)) - (_e434 * 0.6f)));
let _e441 = esOff_f((&param_10), (&param_11), (&param_12));
let _e443 = h_1[0u];
param_13 = ((_e443 * 7f) + (_e423 * 0.06f));
let _e447 = esWave_f((&param_13));
let _e452 = h_1[1u];
return ((_e441 * (0.5f + (0.5f * _e447))) * step(0.45f, _e452));
}
fn esIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e413 = (*d);
let _e414 = (*w);
return clamp((0.5f - (_e413 / max(_e414, 0.00001f))), 0f, 1f);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e412 = (*a);
let _e413 = cos(_e412);
let _e414 = (*a);
let _e415 = sin(_e414);
return mat2x2<f32>(vec2<f32>(_e413, -(_e415)), vec2<f32>(_e415, _e413));
}
fn esSheet_f(col: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, size: ptr<function, f32>, turn_1: ptr<function, f32>, flip: ptr<function, f32>, there: ptr<function, f32>, light_1: ptr<function, f32>) {
var q_1: vec2<f32>;
var param_14: f32;
var e: vec2<f32>;
var param_15: f32;
var param_16: f32;
let _e424 = (*turn_1);
param_14 = _e424;
let _e425 = rot_f((&param_14));
let _e426 = (*p_4);
let _e427 = (*at);
let _e430 = (*size);
q_1 = ((_e425 * (_e426 - _e427)) / vec2(_e430));
let _e433 = (*flip);
let _e438 = q_1[0u];
let _e440 = q_1[0u];
let _e442 = (*flip);
let _e446 = q_1[1u];
q_1[1u] = (_e446 + (((0.18f * _e438) * _e440) * sin(_e442)));
let _e448 = q_1;
e = (abs(_e448) - vec2<f32>(0.36f, (0.5f * max(abs(cos(_e433)), 0.12f))));
let _e455 = given.uOwn[0i];
let _e465 = given.uKind[4i];
let _e468 = given.uHits;
let _e471 = (*col);
let _e472 = (*light_1);
let _e474 = (*flip);
let _e480 = q_1[0u];
let _e485 = e[0u];
let _e487 = e[1u];
let _e489 = esPx;
let _e491 = (*size);
param_15 = max(_e485, _e487);
param_16 = ((1.5f * _e489) / _e491);
let _e493 = esIn_f((&param_15), (&param_16));
let _e494 = (*there);
(*col) = mix(_e471, ((((mix(vec3<f32>(0.4f, 0.345f, 0.26f), vec3<f32>(0.3f, 0.34f, 0.42f), vec3(max(-(_e455), 0f))) * (1f + max(_e455, 0f))) + ((_e465 * 0.12f) * _e468)) * _e472) * ((0.45f + (0.55f * abs(sin((_e474 + 0.6f))))) + (0.25f * _e480))), vec3((_e493 * _e494)));
return;
}
fn esGlobe_f(col_1: ptr<function, vec3<f32>>, c_6: ptr<function, vec2<f32>>, m: ptr<function, f32>, size_1: ptr<function, f32>, light_2: ptr<function, vec3<f32>>, keep: ptr<function, f32>) {
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
let _e422 = (*m);
if (_e422 < 0.5f) {
return;
}
let _e424 = (*c_6);
let _e426 = (*m);
let _e427 = (length(_e424) * _e426);
let _e428 = (*col_1);
let _e429 = esLamp;
let _e431 = (*light_2);
let _e434 = (_e427 * _e427);
let _e435 = (*size_1);
let _e436 = (*size_1);
let _e443 = (*size_1);
let _e445 = esPx;
let _e446 = (*m);
param_17 = (_e427 - _e443);
param_18 = ((_e445 * _e446) * 1.4f);
let _e449 = esIn_f((&param_17), (&param_18));
let _e450 = (*keep);
(*col_1) = mix(_e428, (((_e429 * 0.12f) + (_e431 * 2.3f)) * (1.35f - (0.75f * clamp((_e434 / (_e435 * _e436)), 0f, 1f)))), vec3((_e449 * _e450)));
let _e454 = (*light_2);
let _e455 = (*keep);
let _e457 = (*size_1);
let _e459 = (*size_1);
param_19 = 0.2f;
param_20 = 1.5f;
param_21 = _e427;
let _e465 = esOff_f((&param_19), (&param_20), (&param_21));
let _e467 = (*col_1);
(*col_1) = (_e467 + ((((((_e454 * _e455) * _e457) * _e459) * 2.4f) / vec3((0.03f + _e434))) * _e465));
return;
}
fn esFine_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var h_2: vec2<f32>;
var param_22: vec2<f32>;
var e_1: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
let _e423 = (*q_2)[1u];
let _e424 = floor(_e423);
let _e431 = (*q_2)[0u];
(*q_2)[0u] = (_e431 + (0.5f * (_e424 - (floor((_e424 / 2f)) * 2f))));
let _e433 = (*q_2);
let _e434 = floor(_e433);
param_22 = _e434;
let _e435 = hash22_f((&param_22));
h_2 = _e435;
let _e437 = h_2[0u];
param_23 = (_e437 * 6.3f);
let _e439 = rot_f((&param_23));
let _e440 = (*q_2);
let _e447 = ((_e439 * (((_e440 - _e434) - vec2<f32>(0.3f, 0.3f)) - (_e435.yx * 0.4f))) * vec2<f32>(1f, 1.7f));
e_1 = _e447;
let _e449 = h_2[1u];
let _e454 = e_1[1u];
param_24 = 0.3f;
param_25 = 0.5f;
param_26 = (length(_e447) + (0.1f * _e454));
let _e457 = esOff_f((&param_24), (&param_25), (&param_26));
let _e459 = e_1[1u];
param_27 = 0f;
param_28 = 0.12f;
param_29 = abs(_e459);
let _e461 = esOff_f((&param_27), (&param_28), (&param_29));
return (mix(0.12f, (0.5f + (0.5f * _e449)), _e457) * (1f - (0.35f * _e461)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e412 = (*n);
return fract((sin((_e412 * 127.1f)) * 43758.547f));
}
fn esDye_f(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e413 = (*c_7)[0u];
let _e415 = (*c_7)[1u];
let _e417 = (*c_7)[2u];
let _e421 = (*c_7);
(*c_7) = (_e421 / vec3(max(max(_e413, max(_e415, _e417)), 0.05f)));
let _e424 = (*c_7);
let _e425 = (*c_7);
let _e427 = (*c_7);
return ((_e424 * _e425) * _e427);
}
fn esKind_f(k: ptr<function, i32>) -> f32 {
var phi_6632_: f32;
var phi_6633_: f32;
var phi_6634_: f32;
var phi_6635_: f32;
let _e412 = (*k);
if (_e412 == 0i) {
let _e415 = given.uDrone;
phi_6635_ = _e415;
} else {
let _e416 = (*k);
if (_e416 == 1i) {
let _e419 = given.uPad;
phi_6634_ = _e419;
} else {
let _e420 = (*k);
if (_e420 == 2i) {
let _e423 = given.uTexture;
phi_6633_ = _e423;
} else {
let _e424 = (*k);
if (_e424 == 3i) {
let _e427 = given.uPhrase;
phi_6632_ = _e427;
} else {
let _e429 = given.uHits;
phi_6632_ = _e429;
}
let _e431 = phi_6632_;
phi_6633_ = _e431;
}
let _e433 = phi_6633_;
phi_6634_ = _e433;
}
let _e435 = phi_6634_;
phi_6635_ = _e435;
}
let _e437 = phi_6635_;
return _e437;
}
fn esBinding_f(k_1: ptr<function, i32>, age: ptr<function, f32>) -> vec3<f32> {
var param_30: vec3<f32>;
var param_31: i32;
var param_32: i32;
var phi_6636_: vec3<f32>;
var phi_6637_: vec3<f32>;
var phi_6638_: vec3<f32>;
let _e416 = (*k_1);
if (_e416 == 0i) {
phi_6638_ = vec3<f32>(0.2f, 0.095f, 0.04f);
} else {
let _e418 = (*k_1);
if (_e418 == 1i) {
phi_6637_ = vec3<f32>(0.46f, 0.36f, 0.22f);
} else {
let _e420 = (*k_1);
if (_e420 == 2i) {
phi_6636_ = vec3<f32>(0.115f, 0.15f, 0.075f);
} else {
let _e422 = (*k_1);
phi_6636_ = select(vec3<f32>(0.09f, 0.11f, 0.14f), vec3<f32>(0.24f, 0.05f, 0.035f), vec3((_e422 == 3i)));
}
let _e427 = phi_6636_;
phi_6637_ = _e427;
}
let _e429 = phi_6637_;
phi_6638_ = _e429;
}
let _e431 = phi_6638_;
let _e432 = (*k_1);
let _e435 = given.uKind[_e432];
param_30 = _e435;
let _e436 = esDye_f((&param_30));
let _e441 = (*k_1);
param_31 = _e441;
let _e442 = esKind_f((&param_31));
let _e447 = (*k_1);
let _e450 = given.uKind[_e447];
let _e451 = (*k_1);
let _e454 = given.uKind[_e451];
let _e456 = (*k_1);
param_32 = _e456;
let _e457 = esKind_f((&param_32));
let _e463 = given.uOwn[6i];
let _e467 = given.uOwn[7i];
let _e473 = (*age);
return (mix(mix(_e431, (_e436 * (0.03f + (0.8f * dot(_e431, vec3<f32>(0.333f, 0.333f, 0.333f))))), vec3((0.2f + (0.3f * _e442)))), ((_e450 * _e454) * (0.45f + (0.4f * _e457))), vec3((0.7f * max(abs(_e463), abs(_e467))))) * (0.55f + (0.9f * _e473)));
}
fn esEdge_f(i: ptr<function, f32>, row: ptr<function, f32>) -> f32 {
var param_33: vec2<f32>;
let _e414 = (*i);
let _e415 = (*i);
let _e416 = (*row);
param_33 = vec2<f32>(_e415, _e416);
let _e418 = hash21_f((&param_33));
return (_e414 + (0.6f * (_e418 - 0.5f)));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
let _e417 = (*p_5);
let _e418 = floor(_e417);
let _e419 = (*p_5);
let _e420 = fract(_e419);
f = ((_e420 * _e420) * (vec2<f32>(3f, 3f) - (_e420 * 2f)));
param_34 = _e418;
let _e425 = hash21_f((&param_34));
param_35 = (_e418 + vec2<f32>(1f, 0f));
let _e427 = hash21_f((&param_35));
let _e429 = f[0u];
param_36 = (_e418 + vec2<f32>(0f, 1f));
let _e432 = hash21_f((&param_36));
param_37 = (_e418 + vec2<f32>(1f, 1f));
let _e434 = hash21_f((&param_37));
let _e435 = f[0u];
let _e438 = f[1u];
return mix(mix(_e425, _e427, _e429), mix(_e432, _e434, _e435), _e438);
}
fn esShelf_f(q_3: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>, fw: ptr<function, vec2<f32>>, rh: ptr<function, f32>, bl: ptr<function, f32>, w_1: ptr<function, f32>, bare: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: vec2<f32>;
var b: vec2<f32>;
var param_45: vec2<f32>;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var r_1: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: i32;
var param_65: f32;
var param_66: i32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: i32;
var param_82: vec3<f32>;
var param_83: i32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var phi_6639_: f32;
var phi_6640_: f32;
var phi_6641_: f32;
var phi_6642_: f32;
var phi_6649_: f32;
var phi_6647_: f32;
var phi_6645_: f32;
var phi_6648_: f32;
var phi_6646_: f32;
var phi_6644_: f32;
var phi_6669_: f32;
var phi_6665_: f32;
var phi_6663_: f32;
var phi_6650_: f32;
var phi_6651_: f32;
var phi_6652_: f32;
var phi_6668_: f32;
var phi_6664_: f32;
var phi_6662_: f32;
var phi_6659_: f32;
var phi_6672_: vec3<f32>;
var phi_6674_: vec3<f32>;
var phi_6673_: vec3<f32>;
var phi_6643_: f32;
var phi_6678_: vec3<f32>;
var phi_6675_: vec3<f32>;
var phi_6680_: vec3<f32>;
var phi_6681_: vec3<f32>;
let _e474 = given.uOwn[6i];
let _e475 = abs(_e474);
let _e478 = (*w_1);
(*w_1) = (_e478 * (1f + (0.8f * _e475)));
let _e481 = (*q_3)[1u];
let _e482 = (*rh);
let _e484 = floor((_e481 / _e482));
let _e486 = (*q_3)[0u];
let _e487 = (*bl);
let _e489 = floor((_e486 / _e487));
let _e490 = (*q_3)[1u];
let _e491 = (*rh);
let _e493 = (_e490 - (_e484 * _e491));
let _e494 = (*q_3)[0u];
let _e495 = (*bl);
let _e497 = (_e494 - (_e489 * _e495));
let _e498 = (*rh);
let _e500 = (0.035f + (0.03f * _e498));
let _e502 = (*seed);
let _e503 = ((_e484 * 17f) + _e502);
esNx = 0f;
esUp = 0f;
esOcc = 1f;
esSelf = vec3<f32>(0f, 0f, 0f);
let _e504 = (_e493 - _e500);
param_38 = _e504;
let _e506 = (*fw)[1u];
param_39 = _e506;
let _e507 = esIn_f((&param_38), (&param_39));
let _e508 = (_e497 - 0.035f);
param_40 = _e508;
let _e510 = (*fw)[0u];
param_41 = _e510;
let _e511 = esIn_f((&param_40), (&param_41));
let _e512 = (*bl);
param_42 = ((_e512 - 0.035f) - _e497);
let _e515 = (*fw)[0u];
param_43 = _e515;
let _e516 = esIn_f((&param_42), (&param_43));
let _e518 = max(_e507, max(_e511, _e516));
let _e519 = esPull;
let _e522 = (*bare);
let _e524 = mix((0.09f - (0.03f * _e519)), 0.2f, smoothstep(0.1f, 0.6f, _e522));
let _e526 = (*s)[1u];
if (_e526 > 0f) {
let _e528 = (*rh);
let _e530 = (*s)[1u];
phi_6640_ = ((_e528 - _e493) / _e530);
} else {
let _e532 = (*s)[1u];
if (_e532 < 0f) {
let _e534 = (*s)[1u];
phi_6639_ = (_e504 / -(_e534));
} else {
phi_6639_ = 1000f;
}
let _e538 = phi_6639_;
phi_6640_ = _e538;
}
let _e540 = phi_6640_;
let _e542 = (*s)[0u];
if (_e542 > 0f) {
let _e544 = (*bl);
let _e547 = (*s)[0u];
phi_6642_ = (((_e544 - 0.035f) - _e497) / _e547);
} else {
let _e549 = (*s)[0u];
if (_e549 < 0f) {
let _e551 = (*s)[0u];
phi_6641_ = (_e508 / -(_e551));
} else {
phi_6641_ = 1000f;
}
let _e555 = phi_6641_;
phi_6642_ = _e555;
}
let _e557 = phi_6642_;
let _e558 = esWood;
let _e559 = (*q_3);
let _e561 = (*seed);
param_44 = ((_e559 * vec2<f32>(3f, 23f)) + vec2(_e561));
let _e564 = noise_f((&param_44));
let _e567 = (_e558 * (0.8f + (0.35f * _e564)));
if (_e524 <= min(_e540, _e557)) {
let _e571 = (*s);
b = (vec2<f32>(_e497, _e493) + (_e571 * _e524));
let _e575 = b[0u];
let _e576 = (*bl);
let _e578 = (_e575 + (_e489 * _e576));
let _e579 = (*rh);
let _e580 = (_e579 - _e500);
let _e582 = b[1u];
let _e583 = (_e582 - _e500);
let _e584 = (*bare);
param_45 = vec2<f32>(_e489, _e503);
let _e588 = hash21_f((&param_45));
let _e593 = (*w_1);
let _e594 = ((_e578 - (((0.45f * smoothstep(0.2f, 0.5f, _e584)) * (_e588 - 0.25f)) * _e583)) / _e593);
let _e595 = floor(_e594);
param_46 = _e595;
param_47 = _e503;
let _e596 = esEdge_f((&param_46), (&param_47));
let _e597 = (_e595 + 1f);
param_48 = _e597;
param_49 = _e503;
let _e598 = esEdge_f((&param_48), (&param_49));
if (_e594 < _e596) {
let _e600 = (_e595 - 1f);
param_50 = _e600;
param_51 = _e503;
let _e601 = esEdge_f((&param_50), (&param_51));
phi_6648_ = _e596;
phi_6646_ = _e601;
phi_6644_ = _e600;
} else {
phi_6649_ = _e598;
phi_6647_ = _e596;
phi_6645_ = _e595;
if (_e594 > _e598) {
param_52 = (_e595 + 2f);
param_53 = _e503;
let _e604 = esEdge_f((&param_52), (&param_53));
phi_6649_ = _e604;
phi_6647_ = _e598;
phi_6645_ = _e597;
}
let _e606 = phi_6649_;
let _e608 = phi_6647_;
let _e610 = phi_6645_;
phi_6648_ = _e606;
phi_6646_ = _e608;
phi_6644_ = _e610;
}
let _e612 = phi_6648_;
let _e614 = phi_6646_;
let _e616 = phi_6644_;
param_54 = vec2<f32>((_e616 * 1.7f), (_e503 + 3f));
let _e620 = hash22_f((&param_54));
r_1 = _e620;
let _e622 = r_1[0u];
let _e625 = r_1[1u];
let _e628 = fract(((_e622 * 57.3f) + (_e625 * 13.1f)));
param_55 = vec2<f32>(floor((_e616 * 0.14285715f)), (_e503 + 9f));
let _e633 = hash21_f((&param_55));
let _e637 = (*bare);
let _e640 = smoothstep(0f, 0.12f, ((((_e633 * 0.9f) + (0.2f * _e628)) - _e637) - 0.02f));
let _e643 = r_1[0u];
let _e647 = ((_e580 * ((0.6f + (0.12f * _e633)) + (0.24f * _e643))) * _e640);
let _e648 = (*fw)[0u];
let _e649 = (*w_1);
let _e651 = smoothstep(0.3f, 0.8f, (_e648 / _e649));
let _e654 = (_e612 - _e614);
let _e655 = max(_e654, 0.05f);
let _e658 = clamp((((2f * (_e594 - _e614)) / _e655) - 1f), -1f, 1f);
let _e659 = abs(_e658);
let _e661 = (*fw)[0u];
let _e663 = (*w_1);
param_56 = (_e659 - 0.93f);
param_57 = (((2f * _e661) / _e663) / _e655);
let _e666 = esIn_f((&param_56), (&param_57));
let _e667 = (1f - _e651);
let _e670 = (_e474 < 0f);
phi_6669_ = 0f;
phi_6665_ = 0f;
phi_6663_ = 1f;
phi_6650_ = _e647;
if _e670 {
let _e671 = (*w_1);
let _e673 = max((_e654 * _e671), 0.02f);
let _e680 = max(-(_e474), 0f);
let _e684 = ((2f * fract((_e583 / _e673))) - 1f);
let _e686 = length(vec2<f32>(_e658, _e684));
let _e688 = (*fw)[0u];
param_58 = (_e686 - 0.97f);
param_59 = ((3f * _e688) / _e673);
let _e691 = esIn_f((&param_58), (&param_59));
phi_6669_ = _e686;
phi_6665_ = _e684;
phi_6663_ = mix(1f, _e691, (_e680 * _e667));
phi_6650_ = mix(_e647, (floor(((_e647 / _e673) + 0.45f)) * _e673), _e680);
}
let _e695 = phi_6669_;
let _e697 = phi_6665_;
let _e699 = phi_6663_;
let _e701 = phi_6650_;
let _e702 = (_e474 > 0f);
phi_6668_ = _e695;
phi_6664_ = _e697;
phi_6662_ = _e699;
phi_6659_ = _e701;
if _e702 {
let _e703 = r_1[0u];
let _e708 = max(_e474, 0f);
let _e709 = mix(_e701, ((_e580 * (0.52f + (0.3f * _e703))) * _e640), _e708);
let _e711 = (_e583 / max(_e709, 0.02f));
if (_e711 > 0.9f) {
phi_6652_ = 0.66f;
} else {
if (_e711 > 0.8f) {
phi_6651_ = 0.5f;
} else {
phi_6651_ = (0.5f + (0.4f * sqrt(clamp((1f - pow((max((_e711 - 0.55f), 0f) * 4f), 2f)), 0f, 1f))));
}
let _e724 = phi_6651_;
phi_6652_ = _e724;
}
let _e726 = phi_6652_;
let _e729 = (*fw)[0u];
let _e731 = (*w_1);
param_60 = (_e659 - _e726);
param_61 = (((2f * _e729) / _e731) / _e655);
let _e734 = esIn_f((&param_60), (&param_61));
phi_6668_ = (_e659 / _e726);
phi_6664_ = _e711;
phi_6662_ = mix(1f, _e734, (_e708 * _e667));
phi_6659_ = _e709;
}
let _e738 = phi_6668_;
let _e740 = phi_6664_;
let _e742 = phi_6662_;
let _e744 = phi_6659_;
param_62 = (_e583 - _e744);
let _e746 = (*fw)[1u];
param_63 = _e746;
let _e747 = esIn_f((&param_62), (&param_63));
let _e748 = (_e747 * _e742);
let _e749 = r_1[1u];
let _e751 = r_1[0u];
let _e756 = i32((fract(((_e749 * 91.7f) + (_e751 * 5.3f))) * 4.99f));
param_64 = _e756;
let _e757 = r_1[1u];
param_65 = _e757;
let _e758 = esBinding_f((&param_64), (&param_65));
let _e759 = (_e484 + _e489);
param_66 = i32((_e759 - (floor((_e759 / 3f)) * 3f)));
param_67 = 0.5f;
let _e765 = esBinding_f((&param_66), (&param_67));
let _e776 = (((fract((((_e583 / max(_e744, 0.05f)) * 4f) + 0.2f)) - 0.5f) * _e744) * 0.25f);
let _e778 = (step(0.35f, _e628) * _e667);
param_68 = (abs(_e776) - 0.007f);
let _e781 = (*fw)[1u];
param_69 = _e781;
let _e782 = esIn_f((&param_68), (&param_69));
let _e783 = (_e782 * _e778);
let _e784 = r_1[0u];
let _e790 = given.uOwn[1i];
param_70 = (abs((_e776 + 0.014f)) - 0.007f);
let _e800 = (*fw)[1u];
param_71 = _e800;
let _e801 = esIn_f((&param_70), (&param_71));
let _e807 = given.uTexture;
let _e813 = (*w_1);
let _e816 = (*seed);
param_72 = ((vec2<f32>((_e578 * 9f), (_e583 * 0.6f)) / vec2(_e813)) + vec2(_e816));
let _e819 = noise_f((&param_72));
let _e836 = ((((mix(mix(_e758, _e765, vec3((_e651 * 0.6f))), (vec3<f32>(0.5f, 0.43f, 0.32f) * (0.7f + (0.4f * _e784))), vec3((0.92f * max(_e790, 0f)))) * ((1f + (0.25f * _e783)) - ((0.3f * _e801) * _e778))) * (1f - (((0.24f + (0.25f * _e807)) * smoothstep(0.4f, 0.95f, _e819)) * _e667))) * (0.8f + (0.4f * smoothstep(0f, 0.03f, (_e744 - _e583))))) * mix((sqrt((1f - ((0.88f * _e658) * _e658))) * 1.15f), 0.85f, _e651));
let _e838 = esTone;
let _e841 = esPull;
let _e844 = mix(_e836, ((_e838 * dot(_e836, vec3<f32>(0.55f, 0.55f, 0.55f))) * vec3<f32>(0.8f, 0.6f, 0.4f)), vec3((0.5f * _e841)));
phi_6672_ = _e844;
if _e670 {
let _e851 = given.uKind[_e756];
let _e854 = r_1[0u];
param_73 = (_e738 - 0.14f);
param_74 = 0.1f;
let _e866 = esIn_f((&param_73), (&param_74));
let _e879 = esPull;
phi_6672_ = mix(_e844, mix(((((mix(vec3<f32>(0.62f, 0.52f, 0.36f), (_e851 * _e851), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.7f + (0.4f * _e854))) * (0.62f + (0.38f * cos((((_e738 * 3.5f) - fract((atan2(_e740, (_e658 + 0.0001f)) * 0.15915494f))) * 6.2831855f))))) * (1f - (0.7f * _e866))) * (1.15f - ((0.5f * _e738) * _e738))), (vec3<f32>(0.42f, 0.35f, 0.25f) * _e851), vec3(_e651)), vec3((max(-(_e474), 0f) * (1f - (0.4f * _e879)))));
}
let _e886 = phi_6672_;
phi_6674_ = vec3<f32>(0f, 0f, 0f);
phi_6673_ = _e886;
if _e702 {
let _e887 = step(0.9f, _e740);
param_75 = ((_e740 - 0.35f) - (0.4f * _e628));
param_76 = 0.03f;
let _e891 = esIn_f((&param_75), (&param_76));
let _e892 = min(_e738, 1f);
let _e895 = given.uKind[_e756];
let _e896 = (_e895 * _e895);
let _e904 = (1f - _e887);
let _e906 = esWood;
param_77 = (abs(((_e892 * sign(_e658)) + 0.55f)) - 0.07f);
param_78 = 0.1f;
let _e915 = esIn_f((&param_77), (&param_78));
param_79 = (_e740 - 0.6f);
param_80 = 0.1f;
let _e920 = esIn_f((&param_79), (&param_80));
let _e924 = max(_e474, 0f);
let _e934 = r_1[0u];
let _e939 = given.uEnergy;
param_81 = _e756;
let _e942 = esKind_f((&param_81));
let _e945 = esPull;
phi_6674_ = ((((((_e896 * _e924) * _e891) * _e904) * (1.1f - ((0.75f * _e892) * _e892))) * (((0.16f + (0.45f * step(0.72f, _e934))) + ((1.2f * (0.3f + _e939)) * _e942)) + (0.8f * _e945))) * mix(1f, 0.45f, _e651));
phi_6673_ = mix(_e886, (((mix(vec3<f32>(0.16f, 0.17f, 0.17f), (_e896 * (0.5f + (0.35f * (1f - (_e892 * _e892))))), vec3(_e891)) * _e904) + ((_e906 * _e887) * 0.8f)) + ((((vec3<f32>(0.5f, 0.5f, 0.5f) * _e915) * step(0.12f, _e740)) * _e920) * _e667)), vec3(_e924));
}
let _e952 = phi_6674_;
let _e954 = phi_6673_;
let _e957 = mix((_e567 * 0.55f), _e954, vec3(_e748));
let _e958 = (_e583 / _e580);
esOcc = mix((0.75f - (0.5f * clamp(_e958, 0f, 1f))), ((0.45f + (0.55f * smoothstep(0f, 0.35f, _e958))) * (0.25f + (0.75f * ((_e666 * _e667) + _e651)))), _e748);
let _e971 = esPull;
let _e975 = esOcc;
esOcc = (_e975 * (1f - ((0.55f * smoothstep(0.45f, 1f, _e958)) * (1f - _e971))));
esNx = ((_e658 * _e748) * _e667);
let _e979 = esOcc;
let _e981 = esPull;
let _e983 = given.uEnergy;
let _e990 = given.uKind[_e756];
param_82 = _e990;
let _e991 = esDye_f((&param_82));
param_83 = _e756;
let _e993 = esKind_f((&param_83));
let _e1001 = given.uKeys;
esSelf = ((((_e957 * _e979) * ((vec3<f32>(1f, 0.82f, 0.6f) * (_e981 * (0.4f + (0.9f * _e983)))) + ((_e991 * 0.06f) * _e993))) + ((vec3<f32>(0.45f, 0.34f, 0.14f) * (_e783 + (0.12f * _e651))) * _e1001)) * _e748);
if _e702 {
let _e1006 = esSelf;
esSelf = (_e1006 + (_e952 * _e748));
}
if (_e474 != 0f) {
let _e1011 = esNx;
esNx = (_e1011 * (1f - (0.7f * _e475)));
}
phi_6675_ = _e957;
} else {
if (_e540 < _e557) {
let _e1015 = (*s)[1u];
esUp = select(1f, -1f, (_e1015 > 0f));
let _e1018 = (*s)[1u];
if (_e1018 > 0f) {
phi_6643_ = 0.22f;
} else {
phi_6643_ = (0.75f - (1.5f * max(_e540, 0f)));
}
let _e1024 = phi_6643_;
esOcc = _e1024;
phi_6678_ = (_e567 * 0.8f);
} else {
esOcc = 0.9f;
let _e1026 = (*s)[0u];
esNx = -(sign(_e1026));
phi_6678_ = (_e567 * 0.9f);
}
let _e1030 = phi_6678_;
phi_6675_ = _e1030;
}
let _e1032 = phi_6675_;
phi_6680_ = _e1032;
if (_e518 > 0f) {
let _e1037 = esOcc;
esOcc = mix(_e1037, 0.9f, _e518);
let _e1039 = (1f - _e518);
let _e1040 = esNx;
esNx = (_e1040 * _e1039);
let _e1042 = esUp;
esUp = (_e1042 * _e1039);
let _e1044 = esSelf;
esSelf = (_e1044 * _e1039);
phi_6680_ = mix(_e1032, (_e567 * 1.25f), vec3(_e518));
}
let _e1047 = phi_6680_;
let _e1050 = given.uOwn[7i];
phi_6681_ = _e1047;
if (_e1050 > 0f) {
let _e1052 = (*q_3);
let _e1054 = (*seed);
param_84 = ((_e1052 * vec2<f32>(0.9f, 0.6f)) + vec2(_e1054));
let _e1057 = noise_f((&param_84));
let _e1058 = (*rh);
let _e1060 = clamp((_e493 / _e1058), 0f, 1f);
let _e1062 = (*q_3);
let _e1064 = (*seed);
param_85 = ((_e1062 * vec2<f32>(7f, 4.5f)) + vec2(_e1064));
let _e1067 = noise_f((&param_85));
let _e1068 = (*q_3);
param_86 = (_e1068 * 17f);
let _e1070 = esFine_f((&param_86));
param_87 = 0.6f;
let _e1071 = rot_f((&param_87));
let _e1072 = (*q_3);
param_88 = ((_e1071 * _e1072) * 23f);
let _e1075 = esFine_f((&param_88));
let _e1078 = (*fw)[0u];
let _e1082 = mix(max(_e1070, (0.85f * _e1075)), 0.55f, (0.8f * smoothstep(0.3f, 0.9f, (_e1078 * 19f))));
let _e1083 = (0.5f * _e1067);
let _e1097 = max(_e1050, 0f);
let _e1101 = (smoothstep(0.52f, 0.66f, (((((((_e1083 + (0.55f * _e1057)) + (0.55f * (_e1057 - 0.55f))) + (0.28f * _e1060)) + (0.22f * _e518)) + (0.16f * (_e1082 - 0.5f))) - 0.2f) + (0.18f * _e1097))) * _e1097);
let _e1104 = given.uKind[2i];
let _e1114 = esOcc;
esOcc = mix(_e1114, (0.45f + (0.6f * _e1082)), _e1101);
let _e1118 = (1f - _e1101);
let _e1119 = esSelf;
esSelf = (_e1119 * _e1118);
let _e1121 = esNx;
esNx = (_e1121 * _e1118);
phi_6681_ = mix(_e1047, ((mix(vec3<f32>(0.05f, 0.09f, 0.03f), (_e1104 * _e1104), vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.35f + (1.1f * _e1082))) * (0.7f + _e1083)), vec3(_e1101));
}
let _e1124 = phi_6681_;
return _e1124;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_331_: bool;
var phi_338_: bool;
var phi_345_: bool;
let _e413 = (*uv)[0u];
let _e414 = (_e413 < 0f);
phi_331_ = _e414;
if !(_e414) {
let _e416 = (*uv)[0u];
phi_331_ = (_e416 > 1f);
}
let _e419 = phi_331_;
phi_338_ = _e419;
if !(_e419) {
let _e422 = (*uv)[1u];
phi_338_ = (_e422 < 0f);
}
let _e425 = phi_338_;
phi_345_ = _e425;
if !(_e425) {
let _e428 = (*uv)[1u];
phi_345_ = (_e428 > 1f);
}
let _e431 = phi_345_;
if _e431 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e432 = (*uv);
let _e433 = textureSample(uMapT, uMapS, _e432);
return _e433;
}
fn esHear_f(at_1: ptr<function, vec2<f32>>) {
var c_8: vec4<f32>;
var param_89: vec2<f32>;
var param_90: vec3<f32>;
let _e415 = (*at_1);
param_89 = _e415;
let _e416 = piece_f((&param_89));
c_8 = _e416;
let _e418 = c_8[3u];
esPull = clamp((_e418 * 1.3f), 0f, 1f);
param_90 = _e416.xyz;
let _e422 = esDye_f((&param_90));
esTone = _e422;
return;
}
fn esOwn_f(v: ptr<function, f32>, low: ptr<function, f32>, high: ptr<function, f32>) -> f32 {
let _e414 = (*v);
let _e416 = (*low);
let _e417 = (*high);
let _e419 = (*v);
return (1f + (select(_e417, _e416, (_e414 < 0f)) * _e419));
}
fn esAisle_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var o: vec3<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var s_1: vec2<f32>;
var d_1: vec3<f32>;
var q_4: vec3<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var P: vec3<f32>;
var n_1: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var lampP: array<vec3<f32>, 7>;
var lampI: array<f32, 7>;
var param_129: vec2<f32>;
var dq: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var A: vec3<f32>;
var q_5: vec3<f32>;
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
var q_6: vec2<f32>;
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
var w_2: vec3<f32>;
var c_9: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var phi_4402_: bool;
var phi_4429_: bool;
var phi_6764_: f32;
var phi_6765_: f32;
var phi_6766_: f32;
var phi_6781_: vec3<f32>;
var phi_6775_: vec3<f32>;
var phi_6768_: f32;
var phi_6778_: vec3<f32>;
var phi_6789_: f32;
var phi_6777_: vec3<f32>;
var phi_6769_: f32;
var phi_6786_: f32;
var phi_6780_: vec3<f32>;
var phi_6774_: vec3<f32>;
var phi_6767_: f32;
var phi_6772_: vec3<f32>;
var phi_6770_: i32;
var phi_6798_: f32;
var phi_6800_: f32;
var phi_6801_: f32;
var local: vec3<f32>;
var phi_6790_: f32;
var phi_6792_: vec3<f32>;
var phi_6795_: vec3<f32>;
var phi_6794_: vec3<f32>;
var phi_6793_: i32;
var phi_6821_: vec3<f32>;
var local_1: vec3<f32>;
var phi_6796_: vec3<f32>;
var local_2: vec3<f32>;
let _e525 = given.uOwn[3i];
param_91 = _e525;
param_92 = 0.38f;
param_93 = 1.1f;
let _e526 = esOwn_f((&param_91), (&param_92), (&param_93));
let _e529 = given.uOwn[2i];
param_94 = _e529;
param_95 = 0.4f;
param_96 = 0.9f;
let _e530 = esOwn_f((&param_94), (&param_95), (&param_96));
let _e533 = (1.3f * _e526);
let _e535 = given.uSpace;
let _e538 = (0.86f + (0.1f * (0.5f - _e535)));
let _e542 = given.uOwn[5i];
param_97 = _e542;
param_98 = 0.22f;
param_99 = 2.2f;
let _e543 = esOwn_f((&param_97), (&param_98), (&param_99));
let _e546 = given.uTravel;
param_100 = (_e546 * 0.011f);
let _e548 = esWave_f((&param_100));
o = vec3<f32>((0.16f * _e526), (_e543 - 0.64f), (0.5f * _e548));
param_101 = _e542;
param_102 = 0.14f;
param_103 = 0.34f;
let _e551 = esOwn_f((&param_101), (&param_102), (&param_103));
let _e553 = vec2<f32>(0.1f, (_e551 - 1.22f));
let _e554 = (*p_6);
let _e555 = (_e554 - _e553);
s_1 = _e555;
let _e557 = (_e555 / vec2(_e538));
d_1 = vec3<f32>(_e557.x, _e557.y, 1f);
let _e563 = given.uOwn[7i];
let _e564 = (_e563 < 0f);
phi_4402_ = _e564;
if _e564 {
let _e566 = d_1[1u];
phi_4402_ = (_e566 < 0f);
}
let _e569 = phi_4402_;
if _e569 {
let _e571 = o[1u];
let _e574 = d_1[1u];
let _e575 = (-(_e571) / _e574);
let _e576 = o;
let _e577 = d_1;
let _e579 = (_e576 + (_e577 * _e575));
q_4 = _e579;
let _e581 = q_4[0u];
let _e583 = (_e581 > (_e526 * -1.15f));
phi_4429_ = _e583;
if _e583 {
let _e584 = q_4[0u];
phi_4429_ = (_e584 < _e533);
}
let _e587 = phi_4429_;
if _e587 {
esWet = true;
let _e588 = q_4[0u];
let _e591 = q_4[2u];
let _e594 = given.uTime;
param_104 = vec2<f32>((_e588 * 2.2f), ((_e591 * 1.3f) + (_e594 * 0.15f)));
let _e598 = noise_f((&param_104));
let _e599 = q_4[0u];
let _e603 = q_4[2u];
param_105 = vec2<f32>(((_e599 * 5f) - (_e594 * 0.12f)), (_e603 * 3.1f));
let _e606 = noise_f((&param_105));
let _e609 = ((_e598 + (0.6f * _e606)) - 0.8f);
let _e611 = max(-(_e563), 0f);
let _e614 = d_1[1u];
let _e619 = d_1[0u];
d_1[0u] = (_e619 + (((0.03f * _e611) * _e609) * smoothstep(0f, 0.2f, -(_e614))));
let _e621 = d_1[1u];
let _e624 = given.uLow;
let _e629 = d_1[1u];
d_1[1u] = max((-(_e621) + ((((0.05f + (0.04f * _e624)) * _e611) * _e609) * smoothstep(0f, 0.2f, -(_e629)))), 0.002f);
let _e635 = d_1;
o = (_e579 - (_e635 * _e575));
s_1 = (_e635.xy * _e538);
}
}
let _e640 = esPx;
let _e641 = (_e640 / _e538);
let _e643 = d_1[0u];
let _e645 = select(1f, -1f, (_e643 < 0f));
let _e647 = select(_e533, (1.15f * _e526), (_e645 < 0f));
let _e648 = d_1[0u];
if (abs(_e648) > 0.00001f) {
let _e652 = o[0u];
let _e655 = d_1[0u];
phi_6764_ = ((_e647 - (_e645 * _e652)) / abs(_e655));
} else {
phi_6764_ = 10000f;
}
let _e659 = phi_6764_;
let _e661 = d_1[1u];
if (_e661 < -0.00001f) {
let _e664 = o[1u];
let _e666 = d_1[1u];
phi_6765_ = (-(_e664) / _e666);
} else {
phi_6765_ = 10000f;
}
let _e669 = phi_6765_;
let _e671 = min(min(_e659, _e669), 46f);
let _e672 = o;
let _e673 = d_1;
let _e675 = (_e672 + (_e673 * _e671));
P = _e675;
let _e676 = esWood;
n_1 = vec3<f32>(0f, 1f, 0f);
let _e678 = (_e671 < 46f);
if ((_e659 <= _e669) && _e678) {
let _e682 = given.uOwn[1i];
if (_e645 > 0f) {
let _e689 = given.uOwn[6i];
let _e695 = P[2u];
param_106 = 0f;
param_107 = 0.05f;
param_108 = (abs((_e695 - 5.2f)) - 3.85f);
let _e699 = esOff_f((&param_106), (&param_107), (&param_108));
phi_6766_ = ((0.76f * (1f - (0.95f * abs(_e689)))) * _e699);
} else {
phi_6766_ = 0f;
}
let _e702 = phi_6766_;
let _e704 = d_1[0u];
let _e706 = max(abs(_e704), 0.012f);
let _e708 = P[1u];
if (_e708 > 0.16f) {
let _e711 = P[2u];
let _e714 = P[1u];
param_109 = vec2<f32>(clamp((_e711 * 0.06666667f), 0f, 1f), clamp((1f - (_e714 * 0.3125f)), 0f, 1f));
esHear_f((&param_109));
let _e719 = P[2u];
let _e721 = P[1u];
let _e724 = d_1[1u];
param_110 = vec2<f32>((_e719 + 20f), (_e721 - 0.16f));
param_111 = (vec2<f32>(1f, _e724) / vec2(_e706));
param_112 = ((vec2<f32>((1f / _e706), 1f) * _e641) * _e671);
param_113 = (0.46f * _e530);
param_114 = 1.9f;
param_115 = (_e530 * 0.085f);
param_116 = (0.05f + max((0.8f * max(-(_e682), 0f)), _e702));
param_117 = ((_e645 * 40f) + 80f);
let _e737 = esShelf_f((&param_110), (&param_111), (&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
let _e739 = esUp;
let _e744 = esUp;
let _e745 = esNx;
n_1 = normalize(vec3<f32>((-(_e645) * (1f - (abs(_e739) * 0.8f))), _e744, (0.9f * _e745)));
let _e749 = esOcc;
let _e750 = esSelf;
phi_6781_ = _e750;
phi_6775_ = _e737;
phi_6768_ = _e749;
} else {
n_1 = vec3<f32>(-(_e645), 0f, 0f);
let _e753 = P[1u];
phi_6781_ = vec3<f32>(0f, 0f, 0f);
phi_6775_ = _e676;
phi_6768_ = (0.6f + (2f * _e753));
}
let _e757 = phi_6781_;
let _e759 = phi_6775_;
let _e761 = phi_6768_;
phi_6786_ = 0f;
phi_6780_ = _e757;
phi_6774_ = _e759;
phi_6767_ = _e761;
} else {
phi_6789_ = 0f;
phi_6777_ = _e676;
phi_6769_ = 1f;
if _e678 {
let _e763 = P[0u];
let _e765 = ((_e763 * 5.263158f) + 40f);
let _e766 = floor(_e765);
let _e767 = (_e641 * _e671);
let _e769 = smoothstep(0.3f, 0.9f, (_e767 * 5.263158f));
let _e770 = esWood;
let _e772 = P[2u];
param_118 = _e766;
let _e774 = hash11_f((&param_118));
param_119 = vec2<f32>(_e766, floor(((_e772 * 0.43478262f) + (_e774 * 5f))));
let _e779 = hash21_f((&param_119));
let _e784 = P[0u];
let _e786 = P[2u];
param_120 = vec2<f32>((_e784 * 45f), (_e786 * 1.6f));
let _e789 = noise_f((&param_120));
param_121 = (((0.5f - abs((fract(_e765) - 0.5f))) * 0.19f) - 0.006f);
param_122 = _e767;
let _e799 = esIn_f((&param_121), (&param_122));
let _e805 = P[0u];
let _e807 = P[0u];
let _e815 = ((((_e770 * mix((0.75f + (0.5f * _e779)), 1f, _e769)) * (0.85f + (0.3f * _e789))) * (1f - ((0.6f * _e799) * (1f - _e769)))) * (1f + (1.1f * exp((((-(_e805) * _e807) * 5f) / (_e526 * _e526))))));
phi_6778_ = _e815;
if (_e563 > 0f) {
let _e817 = _e675.xz;
param_123 = (_e817 * 1.7f);
let _e819 = noise_f((&param_123));
param_124 = (_e817 * 15f);
let _e821 = esFine_f((&param_124));
param_125 = 0.6f;
let _e822 = rot_f((&param_125));
param_126 = ((_e822 * _e817) * 19f);
let _e825 = esFine_f((&param_126));
let _e827 = max(_e821, (0.85f * _e825));
let _e830 = given.uKind[2i];
let _e839 = P[0u];
phi_6778_ = mix(_e815, ((mix(vec3<f32>(0.06f, 0.09f, 0.03f), (_e830 * _e830), vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.4f + _e827)) * (0.7f + (0.5f * _e819))), vec3((max(_e563, 0f) * smoothstep(0.35f, 0.6f, ((_e819 + ((0.25f * abs(_e839)) / _e526)) + (0.2f * (_e827 - 0.5f)))))));
}
let _e852 = phi_6778_;
let _e853 = P[0u];
phi_6789_ = (1f - max(_e563, 0f));
phi_6777_ = _e852;
phi_6769_ = smoothstep(-0.1f, 0.5f, (_e647 - (_e645 * _e853)));
}
let _e860 = phi_6789_;
let _e862 = phi_6777_;
let _e864 = phi_6769_;
phi_6786_ = _e860;
phi_6780_ = vec3<f32>(0f, 0f, 0f);
phi_6774_ = _e862;
phi_6767_ = _e864;
}
let _e866 = phi_6786_;
let _e868 = phi_6780_;
let _e870 = phi_6774_;
let _e872 = phi_6767_;
let _e873 = esAmb;
phi_6772_ = (_e873 * (0.35f + (0.65f * _e872)));
phi_6770_ = 0i;
loop {
let _e878 = phi_6772_;
let _e880 = phi_6770_;
local = _e878;
if (_e880 < 7i) {
let _e882 = f32(_e880);
if (select(1f, -1f, ((_e882 - (floor((_e882 / 2f)) * 2f)) < 0.5f)) < 0f) {
phi_6798_ = ((_e526 * -1.15f) + 0.2f);
} else {
phi_6798_ = (_e533 - 0.2f);
}
let _e894 = phi_6798_;
let _e897 = vec3<f32>(_e894, 0.52f, (2.75f + (_e882 * 1.9f)));
param_127 = (_e882 + 2f);
let _e899 = hash11_f((&param_127));
param_128 = (_e882 + 7f);
let _e903 = hash11_f((&param_128));
let _e908 = given.uPad;
let _e911 = given.uEnergy;
if (_e880 == 0i) {
phi_6801_ = 0.9f;
} else {
if (_e880 == 1i) {
let _e918 = given.uHits;
phi_6800_ = (1.5f * _e918);
} else {
phi_6800_ = select(0f, 1.2f, (_e880 == 3i));
}
let _e923 = phi_6800_;
phi_6801_ = _e923;
}
let _e925 = phi_6801_;
let _e930 = given.uBands[((_e880 * 2i) + 1i)];
let _e935 = given.uCue;
let _e938 = (((1f - _e935) * 10f) - _e882);
let _e951 = given.uOwn[0i];
let _e955 = (((((0.07f + (0.12f * _e899)) + ((((0.5f + (0.5f * _e903)) * 1.2f) * _e908) * (0.5f + _e911))) + (_e925 + (0.35f * _e930))) + (_e935 * ((2.4f * exp(((-(_e938) * _e938) * 0.4f))) + (0.5f * smoothstep(-0.5f, 0.5f, _e938))))) * (1f - (0.65f * max(_e951, 0f))));
let _e956 = (_e897 - _e675);
let _e957 = dot(_e956, _e956);
let _e958 = n_1;
let _e963 = esLamp;
lampP[_e880] = _e897;
lampI[_e880] = _e955;
local_2 = (_e878 + (((((_e963 * _e955) * 1.35f) / vec3((0.16f + _e957))) * clamp((0.25f + (0.75f * (dot(_e958, _e956) / sqrt((_e957 + 0.0001f))))), 0f, 1f)) * _e872));
continue;
} else {
break;
}
continuing {
let _e1432 = local_2;
phi_6772_ = _e1432;
phi_6770_ = (_e880 + 1i);
}
}
let _e978 = esGlow;
let _e980 = given.uDrone;
let _e983 = given.uEnergy;
let _e988 = given.uMic;
let _e994 = given.uOwn[4i];
let _e996 = max(-(_e994), 0f);
let _e999 = ((_e978 * ((0.8f + ((0.8f * _e980) * (0.4f + _e983))) + (0.15f * _e988))) * (1f - (0.94f * _e996)));
let _e1003 = P[2u];
let _e1007 = n_1[0u];
let _e1013 = local;
let _e1022 = ((20f * (1f - (0.3f * _e996))) * (0.75f + (0.5f * _e535)));
let _e1023 = (_e671 / _e1022);
let _e1027 = s_1[0u];
let _e1029 = abs((_e1027 - 0.01f));
let _e1033 = s_1[1u];
let _e1042 = s_1[1u];
let _e1047 = P[0u];
let _e1049 = P[2u];
param_129 = vec2<f32>((_e1047 * 30f), _e1049);
let _e1051 = noise_f((&param_129));
let _e1059 = max(_e994, 0f);
let _e1063 = P[1u];
let _e1076 = given.uOwn[0i];
let _e1080 = s_1[1u];
let _e1084 = ((_e999 * mix(0.055f, 0.4f, _e1059)) * (1f - ((0.6f * (1f - max(_e1076, 0f))) * smoothstep(0f, 0.5f, _e1080))));
let _e1087 = s_1;
let _e1090 = (abs((_e1087 - vec2<f32>(0.004f, 0.012f))) - vec2<f32>(0.0085f, 0.028f));
dq = _e1090;
let _e1092 = length(max(_e1090, vec2<f32>(0f, 0f)));
let _e1094 = dq[0u];
let _e1096 = dq[1u];
let _e1098 = esPx;
param_130 = max(_e1094, _e1096);
param_131 = (_e1098 * 1.5f);
let _e1100 = esIn_f((&param_130), (&param_131));
let _e1112 = (mix((((_e870 * (_e1013 + ((((_e999 * 0.16f) * _e872) * smoothstep(0f, 34f, _e1003)) * (0.6f + (0.4f * abs(_e1007)))))) + _e868) + (((((_e999 * _e866) * 0.34f) * exp(((_e1029 * -34f) / (0.35f + (1.6f * clamp((_e1033 * -2f), 0f, 1f)))))) * exp((_e1042 * 5f))) * (0.6f + (0.5f * _e1051)))), _e1084, vec3((1f - exp((((-(_e1023) * _e1023) * 0.9f) - (((_e1059 * 0.22f) * _e671) * (1.2f - (0.5f * clamp((_e1063 * 0.3f), 0f, 1f))))))))) + (_e999 * (((1.5f * _e1100) + (0.25f * exp((_e1092 * -70f)))) + (0.09f * exp((_e1092 * -9f))))));
let _e1114 = given.uTime;
param_132 = ((_e1114 * 0.007f) + 0.2f);
let _e1117 = esWave_f((&param_132));
let _e1121 = given.uPhrase;
let _e1124 = ((6.6f + (1.6f * _e1117)) + (1.2f * (_e1121 - 0.2f)));
let _e1126 = vec3<f32>((_e526 * 0.54599994f), 0f, _e1124);
let _e1131 = (vec3<f32>(((_e526 * -1.15f) + 0.1f), 3.7f, (_e1124 + 0.5f)) - _e1126);
A = _e1131;
let _e1132 = cross(_e1131, vec3<f32>(0.8f, 0f, 0.6f));
let _e1133 = d_1;
let _e1134 = dot(_e1133, _e1132);
if (abs(_e1134) > 0.0001f) {
let _e1137 = o;
phi_6790_ = (dot((_e1126 - _e1137), _e1132) / _e1134);
} else {
phi_6790_ = -1f;
}
let _e1142 = phi_6790_;
phi_6792_ = _e1112;
if ((_e1142 > 0f) && (_e1142 < _e671)) {
let _e1146 = o;
let _e1147 = d_1;
let _e1150 = ((_e1146 + (_e1147 * _e1142)) - _e1126);
q_5 = _e1150;
let _e1152 = q_5[1u];
let _e1154 = A[1u];
let _e1155 = (_e1152 / _e1154);
let _e1161 = ((_e641 * _e1142) * 1.2f);
let _e1162 = (abs(dot((_e1150 - (_e1131 * _e1155)), vec3<f32>(0.8f, 0f, 0.6f))) - 0.27f);
param_133 = (abs(_e1162) - 0.034f);
param_134 = _e1161;
let _e1165 = esIn_f((&param_133), (&param_134));
param_135 = _e1162;
param_136 = _e1161;
let _e1166 = esIn_f((&param_135), (&param_136));
param_137 = ((abs((fract((_e1155 * 11f)) - 0.5f)) * 0.38f) - 0.026f);
param_138 = _e1161;
let _e1173 = esIn_f((&param_137), (&param_138));
let _e1174 = (_e1166 * _e1173);
param_139 = (_e1155 - 1f);
param_140 = 0.01f;
let _e1177 = esIn_f((&param_139), (&param_140));
param_141 = (0.02f - _e1155);
param_142 = 0.005f;
let _e1180 = esIn_f((&param_141), (&param_142));
let _e1182 = q_5[1u];
param_143 = (length(vec2<f32>(_e1162, (_e1182 - 0.06f))) - 0.065f);
param_144 = _e1161;
let _e1187 = esIn_f((&param_143), (&param_144));
let _e1190 = lampP[2i];
let _e1191 = o;
let _e1193 = d_1;
let _e1195 = ((_e1190 - _e1191) - (_e1193 * _e1142));
let _e1196 = esWood;
let _e1197 = esAmb;
let _e1199 = esLamp;
let _e1201 = lampI[2i];
phi_6792_ = mix(_e1112, (_e1196 * (((_e1197 * 0.5f) + (((_e1199 * _e1201) * 0.5f) / vec3((0.3f + dot(_e1195, _e1195))))) + ((_e999 * 0.06f) * (0.4f + (0.6f * _e1174))))), vec3((max(((max(_e1165, _e1174) * _e1177) * _e1180), _e1187) * exp(((_e1059 * -0.16f) * _e1142)))));
}
let _e1223 = phi_6792_;
let _e1225 = o[2u];
let _e1226 = (8.6f - _e1225);
phi_6795_ = _e1223;
if (_e1226 < _e671) {
let _e1228 = o;
let _e1230 = d_1;
q_6 = ((_e1228.xy + (_e1230.xy * _e1226)) - vec2<f32>(0f, 3f));
let _e1235 = (_e641 * _e1226);
let _e1237 = q_6[1u];
param_145 = (abs(_e1237) - 0.07f);
param_146 = _e1235;
let _e1240 = esIn_f((&param_145), (&param_146));
let _e1241 = q_6[1u];
param_147 = (abs((_e1241 - 0.85f)) - 0.03f);
param_148 = _e1235;
let _e1245 = esIn_f((&param_147), (&param_148));
let _e1248 = q_6[0u];
param_149 = ((abs((fract((_e1248 * 4.5454545f)) - 0.5f)) * 0.22f) - 0.014f);
param_150 = _e1235;
let _e1255 = esIn_f((&param_149), (&param_150));
let _e1256 = q_6[1u];
param_151 = (abs((_e1256 - 0.42f)) - 0.42f);
param_152 = _e1235;
let _e1260 = esIn_f((&param_151), (&param_152));
let _e1263 = esWood;
let _e1264 = esAmb;
let _e1267 = q_6[1u];
param_153 = _e1267;
param_154 = 0.1f;
let _e1268 = esIn_f((&param_153), (&param_154));
phi_6795_ = mix(_e1223, (_e1263 * ((_e1264 * 0.8f) + ((_e999 * 0.05f) * _e1268))), vec3((max(max(_e1240, _e1245), (_e1255 * _e1260)) * exp(((_e1059 * -0.16f) * _e1226)))));
}
let _e1280 = phi_6795_;
phi_6794_ = _e1280;
phi_6793_ = 6i;
loop {
let _e1282 = phi_6794_;
let _e1284 = phi_6793_;
local_1 = _e1282;
if (_e1284 >= 0i) {
let _e1287 = lampP[_e1284];
let _e1288 = o;
let _e1289 = (_e1287 - _e1288);
w_2 = _e1289;
let _e1291 = w_2[2u];
if (_e1291 < 0.4f) {
phi_6821_ = _e1282;
continue;
}
let _e1293 = w_2[2u];
let _e1294 = (_e1293 / _e538);
let _e1295 = s_1;
let _e1298 = ((_e1295 * _e1294) - _e1289.xy);
c_9 = _e1298;
let _e1299 = esPx;
let _e1301 = ((_e1299 * _e1294) * 1.4f);
let _e1302 = w_2[2u];
let _e1304 = w_2[2u];
let _e1309 = w_2[2u];
let _e1313 = w_2[2u];
param_155 = 0.3f;
param_156 = 0.9f;
param_157 = (_e1313 - _e671);
let _e1315 = esOff_f((&param_155), (&param_156), (&param_157));
let _e1316 = (exp((((-(_e1302) * _e1304) / (_e1022 * _e1022)) - ((_e1059 * 0.12f) * _e1309))) * _e1315);
let _e1318 = c_9[0u];
param_158 = (abs(_e1318) - 0.008f);
param_159 = _e1301;
let _e1321 = esIn_f((&param_158), (&param_159));
let _e1323 = c_9[1u];
let _e1326 = c_9[1u];
param_160 = _e1326;
param_161 = _e1301;
let _e1327 = esIn_f((&param_160), (&param_161));
let _e1329 = c_9[0u];
let _e1332 = c_9[1u];
param_162 = max((abs(_e1329) - 0.07f), (abs((_e1332 + 0.5f)) - 0.014f));
param_163 = _e1301;
let _e1337 = esIn_f((&param_162), (&param_163));
let _e1339 = esWood;
let _e1341 = esLamp;
let _e1343 = lampI[_e1284];
let _e1353 = esLamp;
let _e1354 = lampI[_e1284];
param_164 = mix(_e1282, mix(_e1084, ((_e1339 * 0.35f) + ((_e1341 * _e1343) * 0.05f)), vec3(_e1316)), vec3(max(((_e1321 * step(-0.52f, _e1323)) * _e1327), _e1337)));
param_165 = (_e1298 / vec2(_e1294));
param_166 = _e1294;
param_167 = 0.07f;
param_168 = ((_e1353 * _e1354) * 0.9f);
param_169 = _e1316;
esGlobe_f((&param_164), (&param_165), (&param_166), (&param_167), (&param_168), (&param_169));
let _e1357 = param_164;
phi_6821_ = _e1357;
continue;
} else {
break;
}
continuing {
let _e1359 = phi_6821_;
phi_6794_ = _e1359;
phi_6793_ = (_e1284 - 1i);
}
}
let _e1363 = fract(((_e1114 * 0.02631579f) + 0.45f));
param_170 = (_e1114 * 0.07f);
let _e1369 = esWave_f((&param_170));
param_171 = (_e1114 * 0.05f);
let _e1377 = esWave_f((&param_171));
let _e1381 = local_1;
param_172 = _e1381;
let _e1382 = (*p_6);
param_173 = _e1382;
param_174 = (_e553 + vec2<f32>((-0.1f + (0.05f * _e1369)), (0.62f - (0.72f * _e1363))));
param_175 = 0.034f;
param_176 = (0.4f * _e1377);
param_177 = (_e1114 * 0.55f);
param_178 = (smoothstep(0f, 0.06f, _e1363) * (1f - smoothstep(0.9f, 1f, _e1363)));
param_179 = 0.65f;
esSheet_f((&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177), (&param_178), (&param_179));
let _e1383 = param_172;
let _e1384 = esWet;
phi_6796_ = _e1383;
if (_e564 && _e1384) {
let _e1388 = given.uKind[0i];
let _e1392 = esGlow;
phi_6796_ = ((_e1383 * mix(vec3<f32>(0.7f, 0.7f, 0.7f), (_e1388 * 0.9f), vec3<f32>(0.3f, 0.3f, 0.3f))) + (_e1392 * 0.008f));
}
let _e1396 = phi_6796_;
let _e1398 = given.uHits;
let _e1399 = (1f - _e1398);
let _e1400 = (_e1399 * 4f);
param_180 = _e1396;
let _e1412 = (*p_6);
param_181 = _e1412;
param_182 = (_e553 + vec2<f32>((-0.1f + (0.1f * sin(_e1400))), (0.48f - (0.56f * _e1399))));
param_183 = 0.18f;
param_184 = (0.5f + (_e1399 * 1.6f));
param_185 = (0.5f + _e1400);
param_186 = smoothstep(0.02f, 0.4f, _e1398);
param_187 = 1.6f;
esSheet_f((&param_180), (&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187));
let _e1413 = param_180;
return _e1413;
}
fn esNear_f(col_2: ptr<function, vec3<f32>>, p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_188: f32;
var param_189: vec3<f32>;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var hs: vec2<f32>;
var b_1: vec2<f32>;
var param_210: f32;
var param_211: f32;
var e_2: vec2<f32>;
var param_212: i32;
var param_213: vec2<f32>;
var param_214: f32;
var param_215: f32;
var param_216: i32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: vec2<f32>;
var param_223: f32;
var param_224: f32;
var phi_6760_: i32;
var phi_6763_: f32;
var phi_6761_: i32;
var local_3: f32;
var local_4: f32;
let _e454 = given.uTime;
let _e457 = fract(((_e454 * 0.02173913f) + 0.16f));
let _e459 = (1.6f + (15f * _e457));
param_188 = (_e454 * 0.06f);
let _e465 = esWave_f((&param_188));
let _e476 = (*col_2);
param_189 = _e476;
let _e477 = (*p_7);
param_190 = _e477;
param_191 = (vec2<f32>(0.09f, -0.2f) + (vec2<f32>((0.68f + (0.1f * _e465)), 0.6f) / vec2(_e459)));
param_192 = ((0.17f / _e459) + 0.004f);
param_193 = (_e454 * 0.21f);
param_194 = (_e454 * 0.5f);
param_195 = (smoothstep(0f, 0.04f, _e457) * (1f - smoothstep(0.75f, 1f, _e457)));
param_196 = 0.8f;
esSheet_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193), (&param_194), (&param_195), (&param_196));
let _e478 = param_189;
(*col_2) = _e478;
let _e480 = given.uHits;
let _e481 = (1f - _e480);
let _e483 = (1.5f + (6f * _e481));
let _e496 = (*col_2);
param_197 = _e496;
let _e497 = (*p_7);
param_198 = _e497;
param_199 = (vec2<f32>(0.09f, -0.2f) + (vec2<f32>((-0.15f + (0.2f * _e481)), 0.46f) / vec2(_e483)));
param_200 = (0.24f / _e483);
param_201 = (0.4f + (_e481 * 2.2f));
param_202 = (0.5f + (_e481 * 4f));
param_203 = smoothstep(0.02f, 0.4f, _e480);
param_204 = 1.6f;
esSheet_f((&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204));
let _e498 = param_197;
(*col_2) = _e498;
let _e499 = (*p_7);
let _e500 = (_e499 - vec2<f32>(-0.95f, 0.03f));
let _e501 = dot(_e500, vec2<f32>(0.8805f, -0.474f));
param_205 = ((_e501 * 0.55f) + 0.1f);
let _e505 = esWave_f((&param_205));
let _e507 = (dot(_e500, vec2<f32>(0.474f, 0.8805f)) - (0.012f * _e505));
if (_e507 < 0f) {
let _e509 = (*col_2);
let _e510 = esWood;
param_206 = floor(((_e507 + (_e501 * 0.02f)) * 14f));
let _e515 = hash11_f((&param_206));
let _e519 = esAmb;
let _e521 = esLamp;
param_207 = (_e507 + 0.02f);
let _e526 = esPx;
param_208 = _e526;
let _e527 = esIn_f((&param_207), (&param_208));
(*col_2) = mix(_e509, ((_e510 * (0.25f + (0.25f * _e515))) * ((_e519 * 1.3f) + (_e521 * 0.2f))), vec3(_e527));
phi_6760_ = 0i;
loop {
let _e531 = phi_6760_;
if (_e531 < 5i) {
let _e533 = f32(_e531);
let _e535 = (vec2<f32>(-0.7f, -0.36f) + (vec2<f32>(0.03f, 0.034f) * _e533));
param_209 = (_e533 + 4f);
let _e537 = hash11_f((&param_209));
let _e544 = ((-0.45f + ((0.68f * (_e537 - 0.5f)) * min(_e533, 1f))) - (0.05f * _e533));
let _e547 = (vec2<f32>(0.15f, 0.105f) * (1f - (0.07f * _e533)));
hs = _e547;
param_210 = _e544;
let _e548 = rot_f((&param_210));
let _e549 = (*p_7);
let _e551 = (_e548 * (_e549 - _e535));
b_1 = _e551;
param_211 = _e544;
let _e552 = rot_f((&param_211));
phi_6763_ = 1f;
phi_6761_ = 1i;
loop {
let _e555 = phi_6763_;
let _e557 = phi_6761_;
local_3 = _e555;
if (_e557 < 6i) {
e_2 = (abs((_e551 - (((_e552 * vec2<f32>(-0.02f, -0.035f)) * f32(_e557)) * 0.2f))) - _e547);
let _e566 = e_2[0u];
let _e568 = e_2[1u];
local_4 = min(_e555, max(_e566, _e568));
continue;
} else {
break;
}
continuing {
let _e715 = local_4;
phi_6763_ = _e715;
phi_6761_ = (_e557 + 1i);
}
}
let _e572 = esAmb;
let _e574 = esLamp;
let _e576 = given.uPad;
param_212 = _e531;
let _e579 = esKind_f((&param_212));
let _e583 = ((_e572 * 2f) + (_e574 * ((0.3f + (0.25f * _e576)) + (0.4f * _e579))));
let _e584 = (*col_2);
let _e587 = b_1[1u];
let _e590 = b_1[0u];
param_213 = vec2<f32>((_e587 * 420f), (_e590 * 8f));
let _e593 = noise_f((&param_213));
let _e597 = esPx;
let _e600 = local_3;
param_214 = _e600;
param_215 = (_e597 * 1.5f);
let _e601 = esIn_f((&param_214), (&param_215));
(*col_2) = mix(_e584, ((_e583 * vec3<f32>(0.19f, 0.15f, 0.09f)) * (0.62f + (0.3f * _e593))), vec3(_e601));
let _e604 = b_1[0u];
let _e607 = hs[0u];
let _e609 = b_1[1u];
let _e612 = hs[1u];
let _e614 = max((abs(_e604) - _e607), (abs(_e609) - _e612));
param_216 = _e531;
param_217 = 0.6f;
let _e615 = esBinding_f((&param_216), (&param_217));
let _e617 = (*p_7);
let _e623 = esLamp;
let _e626 = given.uKeys;
param_218 = (abs((_e614 + 0.016f)) - 0.0016f);
let _e634 = esPx;
param_219 = _e634;
let _e635 = esIn_f((&param_218), (&param_219));
let _e638 = (*col_2);
let _e639 = esPx;
param_220 = _e614;
param_221 = (_e639 * 1.5f);
let _e641 = esIn_f((&param_220), (&param_221));
(*col_2) = mix(_e638, (((_e615 * _e583) * (1f + (2f * dot((_e617 - _e535), vec2<f32>(0.6f, 0.8f))))) + (((_e623 * 0.07f) + ((vec3<f32>(0.5f, 0.375f, 0.15f) * _e626) * step(3.5f, _e533))) * _e635)), vec3(_e641));
continue;
} else {
break;
}
continuing {
phi_6760_ = (_e531 + 1i);
}
}
}
let _e646 = clamp((_e507 * 21.73913f), -1f, 1f);
let _e647 = (_e501 - 0.55f);
let _e650 = exp(((-11f * _e647) * _e647));
param_222 = vec2<f32>((_e501 * 5f), (_e507 * 160f));
let _e654 = noise_f((&param_222));
let _e655 = esAmb;
let _e657 = esGlow;
let _e662 = given.uDrone;
let _e666 = esLamp;
let _e674 = esWood;
let _e686 = esGlow;
let _e688 = esLamp;
let _e691 = (_e646 - 0.45f);
let _e703 = (*col_2);
let _e706 = esPx;
param_223 = (abs(_e507) - 0.046f);
param_224 = (_e706 * 1.5f);
let _e708 = esIn_f((&param_223), (&param_224));
(*col_2) = mix(_e703, (((((_e674 * (0.8f + (0.45f * _e654))) * (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(0.5f, 0.28f, 0.1f) * _e650))) * (((_e655 * 1.2f) + (((_e657 * 0.2f) * smoothstep(-0.2f, 1f, _e646)) * (0.6f + _e662))) + ((_e666 * 0.16f) * clamp((1f - abs((_e646 - 0.1f))), 0f, 1f)))) * (1.2f - ((0.7f * _e646) * _e646))) + (((((_e686 * 0.1f) + (_e688 * 0.05f)) * exp(((-51f * _e691) * _e691))) * (0.35f + (0.65f * _e650))) * (0.6f + (0.4f * _e654)))), vec3(_e708));
let _e711 = (*col_2);
return _e711;
}
fn esLay_f(col_3: ptr<function, vec3<f32>>, c_10: ptr<function, vec3<f32>>, a_1: ptr<function, f32>, mist: ptr<function, f32>, glow: ptr<function, vec3<f32>>, fog: ptr<function, f32>) {
let _e417 = (*col_3);
let _e418 = (*c_10);
let _e419 = (*glow);
let _e420 = (*mist);
let _e423 = (*a_1);
(*col_3) = mix(_e417, mix(_e418, _e419, vec3(_e420)), vec3(_e423));
let _e426 = (*a_1);
let _e428 = (*fog);
(*fog) = (_e428 * (1f - _e426));
return;
}
fn esAt_f(i_1: ptr<function, i32>, k_2: ptr<function, f32>, H: ptr<function, f32>, open: ptr<function, f32>) -> vec3<f32> {
var n_2: vec2<f32>;
var q_7: vec2<f32>;
var param_225: f32;
let _e420 = (*i_1);
let _e422 = table_0[_e420];
let _e423 = _e422.xy;
n_2 = _e423;
let _e424 = (*i_1);
let _e427 = table_0[_e424][2u];
let _e428 = (*open);
let _e433 = n_2[1u];
let _e436 = n_2[0u];
let _e439 = (*i_1);
let _e442 = (*k_2);
param_225 = (((f32(_e439) * 7f) - (_e442 * 3f)) + 2f);
let _e446 = hash11_f((&param_225));
q_7 = ((_e423 * ((_e427 * _e428) - 0.12f)) + ((vec2<f32>(-(_e433), _e436) * 0.35f) * (_e446 - 0.5f)));
let _e451 = q_7[0u];
let _e452 = (*k_2);
let _e453 = (*H);
let _e457 = q_7[1u];
return vec3<f32>(_e451, ((_e452 * _e453) + 1.3f), _e457);
}
fn esOn_f(bay: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
var param_226: f32;
var phi_6682_: f32;
var phi_6683_: f32;
let _e414 = (*bay);
let _e416 = (*k_3);
param_226 = (((_e414 * 7f) - (_e416 * 3f)) + 1f);
let _e420 = hash11_f((&param_226));
let _e421 = (*bay);
let _e422 = (*k_3);
let _e425 = ((_e421 + (_e422 * 2f)) + 60f);
let _e438 = given.uPad;
let _e441 = given.uEnergy;
let _e444 = (*bay);
let _e445 = (*k_3);
let _e448 = ((_e444 - (5f * _e445)) + 160f);
let _e456 = given.uBands[i32((_e448 - (floor((_e448 / 16f)) * 16f)))];
let _e461 = ((0.1f + (0.42f * (1f - min((_e425 - (floor((_e425 / 5f)) * 5f)), 1f)))) + (((((0.25f + (0.75f * _e420)) * 1.3f) * _e438) * (0.6f + _e441)) + ((0.4f * _e456) * (0.5f + _e441))));
let _e462 = (*bay);
let _e464 = (*k_3);
phi_6682_ = _e461;
if ((_e462 < 0.5f) && (_e464 == -2f)) {
phi_6682_ = (_e461 + 1.1f);
}
let _e469 = phi_6682_;
let _e470 = (*bay);
let _e472 = (*k_3);
phi_6683_ = _e469;
if ((_e470 == 1f) && (_e472 == -1f)) {
phi_6683_ = (_e469 + 1.3f);
}
let _e477 = phi_6683_;
let _e479 = given.uCue;
let _e482 = (*k_3);
let _e483 = (((1f - _e479) * 13f) + _e482);
let _e484 = (_e483 + 1f);
let _e497 = given.uOwn[0i];
return ((_e477 + (_e479 * ((3f * exp((((-1f - _e483) * _e484) * 0.35f))) + (0.4f * smoothstep(-0.5f, 0.5f, _e484))))) * (1f - (0.7f * max(_e497, 0f))));
}
fn esShaft_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var o_1: vec3<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var s0_: vec2<f32>;
var param_237: f32;
var param_238: f32;
var fwd: vec3<f32>;
var upv: vec3<f32>;
var d_2: vec3<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var P_1: vec3<f32>;
var nrm: vec3<f32>;
var fw_1: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: i32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec2<f32>;
var hit: vec3<f32>;
var param_250: f32;
var nb: vec3<f32>;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var nl: vec3<f32>;
var param_279: f32;
var fl: vec3<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: vec3<f32>;
var param_287: f32;
var param_288: f32;
var param_289: vec3<f32>;
var param_290: f32;
var q_8: vec3<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
var param_294: f32;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: vec3<f32>;
var param_301: f32;
var param_302: f32;
var param_303: vec3<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: vec3<f32>;
var param_315: f32;
var param_316: f32;
var param_317: vec3<f32>;
var param_318: f32;
var L: vec3<f32>;
var param_319: i32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: vec3<f32>;
var param_326: vec2<f32>;
var param_327: f32;
var param_328: f32;
var param_329: vec3<f32>;
var param_330: f32;
var param_331: vec3<f32>;
var param_332: vec2<f32>;
var param_333: f32;
var param_334: f32;
var param_335: vec3<f32>;
var param_336: f32;
var phi_2333_: bool;
var phi_6685_: f32;
var phi_6684_: i32;
var local_5: f32;
var phi_6697_: i32;
var phi_6694_: f32;
var phi_6688_: i32;
var phi_6687_: f32;
var phi_6686_: i32;
var phi_6750_: i32;
var phi_6747_: f32;
var phi_6756_: i32;
var phi_6753_: f32;
var phi_6755_: i32;
var phi_6752_: f32;
var phi_6748_: i32;
var phi_6745_: f32;
var local_6: f32;
var local_7: i32;
var local_8: f32;
var phi_6706_: f32;
var phi_6689_: i32;
var local_9: i32;
var phi_6759_: f32;
var local_10: i32;
var local_11: i32;
var phi_6691_: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: i32;
var local_16: f32;
var local_17: i32;
var phi_6702_: vec3<f32>;
var phi_6701_: vec3<f32>;
var phi_6700_: f32;
var phi_6699_: f32;
var phi_6698_: f32;
var local_18: f32;
var phi_6707_: vec3<f32>;
var phi_6713_: vec3<f32>;
var phi_6708_: f32;
var phi_6714_: f32;
var phi_6719_: f32;
var phi_6718_: vec3<f32>;
var phi_6721_: f32;
var phi_6720_: vec3<f32>;
var phi_6724_: vec3<f32>;
var phi_6722_: f32;
var phi_6725_: f32;
var phi_6727_: vec3<f32>;
var phi_6726_: i32;
var local_19: i32;
var local_20: vec3<f32>;
var phi_6728_: vec3<f32>;
var local_21: f32;
var local_22: i32;
var local_23: f32;
var local_24: i32;
var local_25: f32;
var local_26: f32;
var local_27: vec3<f32>;
let _e547 = given.uOwn[2i];
param_227 = _e547;
param_228 = 0.36f;
param_229 = 0.7f;
let _e548 = esOwn_f((&param_227), (&param_228), (&param_229));
let _e549 = (3f * _e548);
let _e552 = given.uOwn[3i];
param_230 = _e552;
param_231 = 0.34f;
param_232 = 0.8f;
let _e553 = esOwn_f((&param_230), (&param_231), (&param_232));
let _e556 = given.uTravel;
param_233 = (_e556 * 0.012f);
let _e558 = esWave_f((&param_233));
o_1 = vec3<f32>((-0.75f * _e553), (1.75f - (0.5f * _e558)), (-1.9f * _e553));
let _e565 = given.uOwn[5i];
param_234 = _e565;
param_235 = 0.3f;
param_236 = 0.55f;
let _e566 = esOwn_f((&param_234), (&param_235), (&param_236));
let _e567 = (2.19f - _e566);
let _e569 = given.uSpace;
let _e572 = (0.56f + (0.05f * (0.5f - _e569)));
let _e574 = given.uTime;
param_237 = (_e574 * 0.009f);
let _e576 = esWave_f((&param_237));
param_238 = (0.05f + (0.03f * _e576));
let _e579 = rot_f((&param_238));
let _e580 = (*p_8);
let _e582 = (_e579 * (_e580 - vec2<f32>(0.09f, 0f)));
s0_ = _e582;
let _e583 = sin(_e567);
let _e585 = cos(_e567);
let _e586 = vec3<f32>(0f, -(_e583), _e585);
fwd = _e586;
let _e587 = vec3<f32>(0f, _e585, _e583);
upv = _e587;
let _e590 = s0_[0u];
let _e594 = s0_[1u];
d_2 = normalize((((_e586 * _e572) + vec3<f32>(_e590, 0f, 0f)) + (_e587 * _e594)));
let _e599 = d_2[1u];
if (abs(_e599) < 0.001f) {
d_2[1u] = -0.001f;
}
let _e603 = ((_e548 * -8.25f) + 0.4f);
let _e606 = given.uOwn[7i];
let _e607 = (_e606 < 0f);
phi_2333_ = _e607;
if _e607 {
let _e608 = d_2[1u];
phi_2333_ = (_e608 < 0f);
}
let _e611 = phi_2333_;
if _e611 {
let _e613 = o_1[1u];
let _e615 = d_2[1u];
let _e616 = ((_e603 - _e613) / _e615);
let _e617 = o_1;
let _e618 = d_2;
let _e620 = (_e617 + (_e618 * _e616));
phi_6685_ = 1000f;
phi_6684_ = 0i;
loop {
let _e622 = phi_6685_;
let _e624 = phi_6684_;
local_5 = _e622;
if (_e624 < 5i) {
let _e628 = table_0[_e624][2u];
let _e631 = table_0[_e624];
local_21 = min(_e622, ((_e628 * _e553) - dot(_e631.xy, _e620.xz)));
continue;
} else {
break;
}
continuing {
let _e1519 = local_21;
phi_6685_ = _e1519;
phi_6684_ = (_e624 + 1i);
}
}
let _e639 = local_5;
if (_e639 > 0f) {
esWet = true;
let _e641 = _e620.xz;
let _e642 = (_e641 * 1.6f);
param_239 = (_e642 + vec2((_e574 * 0.13f)));
let _e646 = noise_f((&param_239));
param_240 = ((_e642 + vec2<f32>(9f, 9f)) - vec2((_e574 * 0.11f)));
let _e651 = noise_f((&param_240));
param_241 = ((_e641 * 4.3f) - vec2((_e574 * 0.2f)));
let _e657 = noise_f((&param_241));
param_242 = ((_e620.zx * 4.3f) + vec2((_e574 * 0.17f)));
let _e663 = noise_f((&param_242));
let _e672 = d_2;
let _e674 = (_e672.xz + ((((vec2<f32>(_e646, _e651) + (vec2<f32>(_e657, _e663) * 0.5f)) - vec2<f32>(0.75f, 0.75f)) * 0.035f) * max(-(_e606), 0f)));
d_2[0u] = _e674.x;
d_2[2u] = _e674.y;
let _e679 = d_2[1u];
d_2[1u] = -(_e679);
let _e681 = d_2;
o_1 = (_e620 - (_e681 * _e616));
let _e685 = fwd[1u];
fwd[1u] = -(_e685);
let _e688 = upv[1u];
upv[1u] = -(_e688);
}
}
phi_6697_ = 0i;
phi_6694_ = 10000f;
phi_6688_ = 0i;
phi_6687_ = 10000f;
phi_6686_ = 0i;
loop {
let _e691 = phi_6697_;
let _e693 = phi_6694_;
let _e695 = phi_6688_;
let _e697 = phi_6687_;
let _e699 = phi_6686_;
local_6 = _e697;
local_7 = _e695;
local_8 = _e697;
local_9 = _e695;
local_10 = _e695;
local_11 = _e695;
local_12 = _e693;
local_13 = _e693;
local_14 = _e693;
local_15 = _e691;
local_16 = _e693;
local_17 = _e691;
local_19 = _e695;
if (_e699 < 5i) {
let _e702 = table_0[_e699];
let _e704 = d_2;
let _e706 = dot(_e702.xy, _e704.xz);
phi_6755_ = _e691;
phi_6752_ = _e693;
phi_6748_ = _e695;
phi_6745_ = _e697;
if (_e706 > 0.00001f) {
let _e710 = table_0[_e699][2u];
let _e713 = table_0[_e699];
let _e715 = o_1;
let _e719 = (((_e710 * _e553) - dot(_e713.xy, _e715.xz)) / _e706);
let _e721 = (_e719 + (1.5f / _e706));
phi_6750_ = _e695;
phi_6747_ = _e697;
if (_e719 < _e697) {
phi_6750_ = _e699;
phi_6747_ = _e719;
}
let _e724 = phi_6750_;
let _e726 = phi_6747_;
phi_6756_ = _e691;
phi_6753_ = _e693;
if (_e721 < _e693) {
phi_6756_ = _e699;
phi_6753_ = _e721;
}
let _e729 = phi_6756_;
let _e731 = phi_6753_;
phi_6755_ = _e729;
phi_6752_ = _e731;
phi_6748_ = _e724;
phi_6745_ = _e726;
}
let _e733 = phi_6755_;
let _e735 = phi_6752_;
let _e737 = phi_6748_;
let _e739 = phi_6745_;
local_22 = _e733;
local_23 = _e735;
local_24 = _e737;
local_25 = _e739;
continue;
} else {
break;
}
continuing {
let _e1524 = local_22;
phi_6697_ = _e1524;
let _e1527 = local_23;
phi_6694_ = _e1527;
let _e1530 = local_24;
phi_6688_ = _e1530;
let _e1533 = local_25;
phi_6687_ = _e1533;
phi_6686_ = (_e699 + 1i);
}
}
let _e741 = o_1;
let _e742 = d_2;
let _e744 = local_6;
let _e746 = (_e741 + (_e742 * _e744));
P_1 = _e746;
let _e747 = esPx;
let _e748 = (_e747 / _e572);
let _e750 = P_1[1u];
let _e752 = floor((_e750 / _e549));
let _e753 = P_1[1u];
let _e754 = (_e752 * _e549);
let _e755 = (_e753 - _e754);
let _e757 = local_7;
let _e759 = table_0[_e757];
nrm = _e759;
let _e761 = nrm[1u];
let _e764 = nrm[0u];
let _e765 = vec2<f32>(-(_e761), _e764);
let _e766 = _e746.xz;
let _e767 = dot(_e766, _e765);
let _e771 = max(dot(_e759.xy, _e742.xz), 0.02f);
let _e776 = local_8;
fw_1 = ((vec2<f32>(1f, (1f / _e771)) * _e748) * _e776);
phi_6706_ = 1000f;
phi_6689_ = 0i;
loop {
let _e779 = phi_6706_;
let _e781 = phi_6689_;
local_18 = _e779;
if (_e781 < 5i) {
let _e784 = local_9;
phi_6759_ = _e779;
if (_e781 != _e784) {
let _e788 = table_0[_e781][2u];
let _e791 = table_0[_e781];
phi_6759_ = min(_e779, ((_e788 * _e553) - dot(_e791.xy, _e766)));
}
let _e797 = phi_6759_;
local_26 = _e797;
continue;
} else {
break;
}
continuing {
let _e1548 = local_26;
phi_6706_ = _e1548;
phi_6689_ = (_e781 + 1i);
}
}
let _e800 = local_10;
let _e801 = f32(_e800);
let _e804 = ((_e801 * 7f) - (_e752 * 3f));
param_243 = _e801;
param_244 = _e752;
let _e805 = esOn_f((&param_243), (&param_244));
let _e807 = local_11;
param_245 = _e807;
param_246 = _e752;
param_247 = _e549;
param_248 = _e553;
let _e808 = esAt_f((&param_245), (&param_246), (&param_247), (&param_248));
let _e809 = d_2[1u];
if (_e809 < 0f) {
let _e812 = o_1[1u];
let _e814 = d_2[1u];
phi_6691_ = ((_e754 - _e812) / _e814);
} else {
let _e820 = o_1[1u];
let _e822 = d_2[1u];
phi_6691_ = (((((_e752 + 1f) * _e549) - 0.34f) - _e820) / _e822);
}
let _e825 = phi_6691_;
let _e829 = P_1[0u];
let _e831 = P_1[2u];
let _e836 = P_1[1u];
param_249 = vec2<f32>(((atan2(_e829, -(_e831)) * 0.15915494f) + 0.5f), clamp(((3.5f - _e836) / (_e548 * 15f)), 0f, 1f));
esHear_f((&param_249));
let _e843 = local_12;
if (_e825 < _e843) {
let _e845 = o_1;
let _e846 = d_2;
let _e848 = (_e845 + (_e846 * _e825));
hit = _e848;
let _e849 = esWood;
param_250 = (floor((dot(_e848.xz, _e765) * 5f)) + _e804);
let _e855 = hash11_f((&param_250));
let _e860 = local_13;
let _e866 = d_2[1u];
phi_6702_ = vec3<f32>(0f, 0f, 0f);
phi_6701_ = (_e849 * (0.75f + (0.3f * _e855)));
phi_6700_ = 0f;
phi_6699_ = select(0.4f, 1f, (_e866 < 0f));
phi_6698_ = (0.35f + (0.65f * smoothstep(0f, 0.6f, ((_e860 - _e825) * _e771))));
} else {
let _e869 = o_1;
let _e870 = d_2;
let _e872 = local_14;
let _e874 = (_e869 + (_e870 * _e872));
hit = _e874;
let _e876 = local_15;
let _e878 = table_0[_e876];
nb = _e878;
let _e880 = nb[1u];
let _e883 = nb[0u];
let _e884 = vec2<f32>(-(_e880), _e883);
let _e886 = _e870.xz;
let _e888 = max(dot(_e878.xy, _e886), 0.05f);
let _e889 = (_e549 - 0.34f);
let _e895 = hit[1u];
let _e899 = d_2[1u];
let _e904 = local_16;
let _e913 = given.uOwn[1i];
let _e920 = local_17;
param_251 = vec2<f32>((dot(_e874.xz, _e884) + 50f), (_e895 - _e754));
param_252 = (vec2<f32>(dot(_e886, _e884), _e899) / vec2(_e888));
param_253 = (vec2((_e748 * _e904)) / vec2<f32>(1f, max(_e888, 0.3f)));
param_254 = (_e889 * 0.2f);
param_255 = 1.6f;
param_256 = (_e889 * 0.040000003f);
param_257 = (0.05f + (0.8f * max(-(_e913), 0f)));
param_258 = ((_e804 * 3f) + f32(_e920));
let _e923 = esShelf_f((&param_251), (&param_252), (&param_253), (&param_254), (&param_255), (&param_256), (&param_257), (&param_258));
let _e924 = esOcc;
let _e925 = esNx;
let _e926 = esSelf;
phi_6702_ = _e926;
phi_6701_ = _e923;
phi_6700_ = _e925;
phi_6699_ = 1f;
phi_6698_ = _e924;
}
let _e928 = phi_6702_;
let _e930 = phi_6701_;
let _e932 = phi_6700_;
let _e934 = phi_6699_;
let _e936 = phi_6698_;
let _e937 = hit;
let _e938 = (_e808 - _e937);
let _e939 = dot(_e938, _e938);
let _e940 = esAmb;
let _e944 = esLamp;
param_259 = ((_e755 * 1.2f) + 0.2f);
let _e973 = esWave_f((&param_259));
param_260 = (((abs((fract((_e767 * 5.882353f)) - 0.5f)) * 0.17f) - 0.018f) - (0.016f * _e973));
let _e977 = fw_1[0u];
param_261 = _e977;
let _e978 = esIn_f((&param_260), (&param_261));
let _e979 = fw_1[0u];
let _e982 = (_e755 - 1.02f);
param_262 = _e982;
let _e984 = fw_1[1u];
param_263 = _e984;
let _e985 = esIn_f((&param_262), (&param_263));
param_264 = (abs(_e982) - 0.055f);
let _e989 = fw_1[1u];
param_265 = _e989;
let _e990 = esIn_f((&param_264), (&param_265));
param_266 = (_e755 - 0.1f);
let _e993 = fw_1[1u];
param_267 = _e993;
let _e994 = esIn_f((&param_266), (&param_267));
let _e996 = local_18;
param_268 = (_e996 - 0.13f);
let _e998 = fw_1[0u];
param_269 = _e998;
let _e999 = esIn_f((&param_268), (&param_269));
let _e1002 = (_e767 - dot(_e808.xz, _e765));
let _e1003 = (_e1002 * _e1002);
let _e1004 = esWood;
let _e1006 = esAmb;
let _e1010 = esLamp;
let _e1017 = (_e755 - 1.3f);
let _e1018 = (_e1017 * _e1017);
let _e1026 = (_e549 - 0.34f);
phi_6707_ = mix(((_e930 * ((_e940 * (0.5f + (0.5f * _e936))) + ((((((_e944 * _e805) * 3.6f) / vec3((0.45f + _e939))) * _e936) * _e934) * clamp((0.7f + (((0.7f * _e932) * dot(_e938.xz, _e765)) / sqrt((_e939 + 0.01f)))), 0f, 1f)))) + _e928), ((_e1004 * 1.1f) * ((_e1006 * (0.8f + (1.2f * _e990))) + ((((_e1010 * _e805) * 0.3f) * (0.35f + (0.65f * _e990))) / vec3(((0.12f + _e1003) + _e1018))))), vec3(max(max((mix(_e978, 0.26f, smoothstep(0.06f, 0.14f, _e979)) * _e985), _e990), max(_e994, _e999))));
if (_e755 > _e1026) {
let _e1028 = esWood;
param_270 = 0.1f;
param_271 = 0.34f;
param_272 = (_e549 - _e755);
let _e1030 = esOff_f((&param_270), (&param_271), (&param_272));
let _e1034 = esAmb;
let _e1036 = esLamp;
phi_6707_ = ((_e1028 * (0.6f + (0.6f * _e1030))) * ((_e1034 * 1.2f) + (((_e1036 * _e805) * 0.16f) / vec3((0.3f + _e1003)))));
}
let _e1045 = phi_6707_;
phi_6713_ = _e1045;
if (_e606 > 0f) {
param_273 = vec2<f32>(((_e767 * 2.3f) + _e804), (_e755 * 0.7f));
let _e1051 = noise_f((&param_273));
let _e1052 = vec2<f32>(_e767, _e755);
param_274 = (_e1052 * 13f);
let _e1054 = esFine_f((&param_274));
param_275 = 0.6f;
let _e1055 = rot_f((&param_275));
param_276 = ((_e1055 * _e1052) * 17f);
let _e1058 = esFine_f((&param_276));
let _e1060 = max(_e1054, (0.85f * _e1058));
let _e1061 = max(_e606, 0f);
param_277 = vec2<f32>(((_e767 * 0.7f) + (_e804 * 3f)), _e752);
let _e1067 = noise_f((&param_277));
let _e1090 = given.uKind[2i];
let _e1099 = esAmb;
let _e1101 = esLamp;
phi_6713_ = mix(_e1045, (((mix(vec3<f32>(0.05f, 0.09f, 0.03f), (_e1090 * _e1090), vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.35f + (1.1f * _e1060))) * (0.7f + (0.5f * _e1051))) * ((_e1099 * 1.2f) + (((_e1101 * _e805) * 0.4f) / vec3(((0.25f + _e1003) + _e1018))))), vec3(max(((_e1061 * smoothstep(0.5f, 0.62f, ((((0.62f * _e1051) + (0.3f * _e1067)) + (0.25f * _e1060)) - 0.1f))) * step(_e755, (1.15f + (0.3f * _e1051)))), (_e1061 * smoothstep(0.35f, 0.5f, ((_e1051 - (1.1f * max((_e1026 - _e755), 0f))) + (0.2f * _e1060)))))));
}
let _e1113 = phi_6713_;
let _e1114 = esWet;
if _e1114 {
let _e1115 = P_1[1u];
phi_6708_ = (((_e1115 - _e603) * 0.6f) + (_e548 * 6.6000004f));
} else {
let _e1121 = o_1[1u];
let _e1122 = P_1[1u];
phi_6708_ = (_e1121 - _e1122);
}
let _e1125 = phi_6708_;
let _e1129 = given.uDrone;
let _e1135 = given.uOwn[4i];
let _e1137 = max(-(_e1135), 0f);
let _e1140 = max(_e1135, 0f);
let _e1146 = (((6.4f * (1f - (0.3f * _e1129))) * ((1f + (0.9f * _e1137)) - (0.62f * _e1140))) * (0.8f + (0.4f * _e569)));
let _e1148 = d_2[1u];
let _e1151 = d_2;
let _e1158 = d_2[1u];
let _e1161 = mix((max(_e1125, 0f) / _e549), min(((((4.3f * _e553) * -(_e1148)) / (length(_e1151.xz) + 0.001f)) / _e549), 60f), select(0f, 0.45f, (_e1158 < 0f)));
let _e1164 = (max((_e1161 - 1.2f), 0f) / _e1146);
let _e1166 = (_e1140 * -0.5f);
let _e1169 = (_e1164 * _e1164);
param_278 = ((_e1161 * 0.11f) - (_e574 * 0.013f));
let _e1173 = esWave_f((&param_278));
let _e1179 = (1f - (exp((_e1166 * _e1164)) / (1f + (_e1169 * (1f + (0.2f * _e1173))))));
let _e1180 = esGlow;
let _e1183 = given.uEnergy;
let _e1188 = given.uMic;
let _e1194 = ((_e1180 * ((0.8f + ((0.5f * _e1129) * (0.4f + _e1183))) + (0.15f * _e1188))) * (1f - (0.93f * _e1137)));
let _e1199 = given.uOwn[0i];
let _e1208 = (_e1194 * mix((vec3<f32>(0.13f, 0.095f, 0.07f) * ((1f + (4f * _e1140)) + (5f * max(_e1199, 0f)))), vec3<f32>(1f, 1f, 1f), vec3((_e1169 / (1.6f + _e1169)))));
let _e1209 = esWood;
let _e1215 = (_e1113 + ((((_e1209 * _e1194) * 0.6f) * smoothstep(0.1f, 1.4f, _e1164)) * _e936));
nl = vec3<f32>(0.9816f, 0.1908f, 4f);
let _e1217 = nl[1u];
let _e1220 = nl[0u];
let _e1221 = vec2<f32>(-(_e1217), _e1220);
let _e1222 = (_e548 * -6f);
let _e1224 = nl[2u];
let _e1226 = o_1;
let _e1229 = ((_e1224 * _e553) - dot(vec2<f32>(0.9816f, 0.1908f), _e1226.xz));
let _e1230 = d_2;
let _e1233 = -(dot(vec2<f32>(0.9816f, 0.1908f), _e1230.xz));
param_279 = ((_e574 * 0.011f) + 0.1f);
let _e1236 = esWave_f((&param_279));
let _e1239 = given.uPhrase;
let _e1243 = clamp(((0.75f * _e1236) + (0.9f * (_e1239 - 0.3f))), -1.05f, 1.05f);
let _e1244 = nl[2u];
let _e1249 = ((vec2<f32>(0.9816f, 0.1908f) * ((_e1244 * _e553) - 1.05f)) + (_e1221 * _e1243));
fl = vec3<f32>(_e1249.x, _e1249.y, (_e1222 + 0.7f)).xzy;
let _e1255 = esLamp;
let _e1258 = given.uKind[3i];
let _e1267 = (mix(_e1255, (_e1258 * 1.2f), vec3((0.35f * _e1239))) * ((1.3f + (1.6f * _e1239)) + (0.8f * _e1188)));
let _e1269 = o_1[1u];
let _e1271 = d_2[1u];
let _e1272 = ((_e1222 - _e1269) / _e1271);
let _e1273 = abs(_e1233);
if (_e1273 > 0.0001f) {
phi_6714_ = ((1.9f - _e1229) / _e1233);
} else {
phi_6714_ = -1f;
}
let _e1278 = phi_6714_;
let _e1279 = o_1[1u];
let _e1284 = (max((((_e1279 - _e1222) / _e549) - 1.2f), 0f) / _e1146);
let _e1289 = (exp((_e1166 * _e1284)) / (1f + (_e1284 * _e1284)));
let _e1290 = (1f - _e1289);
let _e1291 = esWood;
let _e1292 = esAmb;
let _e1295 = (_e1291 * (_e1292 + (_e1267 * 0.3f)));
let _e1296 = d_2[1u];
phi_6719_ = _e1179;
phi_6718_ = _e1215;
if (_e1296 < 0f) {
let _e1298 = o_1;
let _e1299 = d_2;
let _e1301 = (_e1298 + (_e1299 * _e1272));
let _e1302 = fl;
let _e1303 = (_e1302 - _e1301);
let _e1305 = (_e1229 + (_e1233 * _e1272));
let _e1307 = dot(_e1301.xz, _e1221);
let _e1308 = (_e748 * _e1272);
let _e1310 = (_e1307 - _e1243);
let _e1312 = ((_e1305 - 1.05f) + (0.35f * _e1310));
let _e1314 = esWood;
param_280 = floor((_e1305 * 6f));
let _e1317 = hash11_f((&param_280));
let _e1321 = esAmb;
param_281 = (_e1305 - 1.9f);
param_282 = _e1308;
let _e1339 = esIn_f((&param_281), (&param_282));
param_283 = (abs(_e1307) - 1.35f);
param_284 = _e1308;
let _e1342 = esIn_f((&param_283), (&param_284));
param_285 = _e1215;
param_286 = ((_e1314 * (0.8f + (0.3f * _e1317))) * (_e1321 + (((_e1267 * 0.9f) / vec3((0.35f + dot(_e1303, _e1303)))) * (1f - ((0.85f * exp(((_e1312 * -6.25f) * (_e1312 * 6.25f)))) * smoothstep(0.05f, 0.25f, -(_e1310)))))));
param_287 = ((_e1339 * _e1342) * step(-0.2f, _e1305));
param_288 = _e1290;
param_289 = _e1208;
param_290 = _e1179;
esLay_f((&param_285), (&param_286), (&param_287), (&param_288), (&param_289), (&param_290));
let _e1346 = param_285;
let _e1347 = param_290;
phi_6719_ = _e1347;
phi_6718_ = _e1346;
}
let _e1349 = phi_6719_;
let _e1351 = phi_6718_;
phi_6721_ = _e1349;
phi_6720_ = _e1351;
if (_e1278 > 0f) {
let _e1353 = o_1;
let _e1354 = d_2;
let _e1356 = (_e1353 + (_e1354 * _e1278));
q_8 = _e1356;
let _e1358 = dot(_e1356.xz, _e1221);
let _e1360 = q_8[1u];
let _e1361 = (_e1360 - _e1222);
let _e1362 = (_e748 * _e1278);
let _e1364 = (_e1362 / max(_e1273, 0.1f));
param_291 = ((abs((fract((_e1358 * 5f)) - 0.5f)) * 0.2f) - 0.02f);
param_292 = _e1362;
let _e1371 = esIn_f((&param_291), (&param_292));
param_293 = (_e1361 - 1f);
param_294 = _e1364;
let _e1375 = esIn_f((&param_293), (&param_294));
param_295 = (abs(_e1358) - 1.35f);
param_296 = _e1362;
let _e1379 = esIn_f((&param_295), (&param_296));
param_297 = (abs((_e1361 + 0.12f)) - 0.15f);
param_298 = _e1364;
let _e1383 = esIn_f((&param_297), (&param_298));
param_299 = _e1351;
param_300 = _e1295;
param_301 = (_e1379 * max(((_e1371 * step(0f, _e1361)) * _e1375), _e1383));
param_302 = _e1290;
param_303 = _e1208;
param_304 = _e1349;
esLay_f((&param_299), (&param_300), (&param_301), (&param_302), (&param_303), (&param_304));
let _e1386 = param_299;
let _e1387 = param_304;
phi_6721_ = _e1387;
phi_6720_ = _e1386;
}
let _e1389 = phi_6721_;
let _e1391 = phi_6720_;
let _e1393 = o_1[1u];
let _e1395 = d_2[1u];
let _e1396 = (((_e1222 + 1f) - _e1393) / _e1395);
let _e1397 = d_2[1u];
phi_6724_ = _e1391;
phi_6722_ = _e1389;
if (_e1397 < 0f) {
let _e1399 = o_1;
let _e1400 = d_2;
let _e1404 = (_e1229 + (_e1233 * _e1396));
let _e1408 = (abs(dot((_e1399 + (_e1400 * _e1396)).xz, _e1221)) - 1.35f);
let _e1409 = (_e748 * _e1396);
let _e1411 = (_e1404 - 1.9f);
param_305 = (abs(_e1411) - 0.05f);
param_306 = _e1409;
let _e1414 = esIn_f((&param_305), (&param_306));
param_307 = _e1408;
param_308 = _e1409;
let _e1415 = esIn_f((&param_307), (&param_308));
param_309 = (abs(_e1408) - 0.05f);
param_310 = _e1409;
let _e1419 = esIn_f((&param_309), (&param_310));
param_311 = _e1411;
param_312 = _e1409;
let _e1420 = esIn_f((&param_311), (&param_312));
param_313 = _e1391;
param_314 = (_e1295 * 1.5f);
param_315 = max((_e1414 * _e1415), ((_e1419 * _e1420) * step(0f, _e1404)));
param_316 = _e1290;
param_317 = _e1208;
param_318 = _e1389;
esLay_f((&param_313), (&param_314), (&param_315), (&param_316), (&param_317), (&param_318));
let _e1425 = param_313;
let _e1426 = param_318;
phi_6724_ = _e1425;
phi_6722_ = _e1426;
}
let _e1428 = phi_6724_;
let _e1430 = phi_6722_;
let _e1431 = esWet;
phi_6725_ = _e1430;
if (_e607 && _e1431) {
phi_6725_ = (_e1430 * (1f - (0.55f * max(-(_e606), 0f))));
}
let _e1439 = phi_6725_;
phi_6727_ = mix(_e1428, _e1208, vec3(_e1439));
phi_6726_ = -1i;
loop {
let _e1443 = phi_6727_;
let _e1445 = phi_6726_;
local_20 = _e1443;
if (_e1445 < 2i) {
let _e1448 = (_e752 + f32(_e1445));
let _e1450 = local_19;
param_319 = _e1450;
param_320 = _e1448;
param_321 = _e549;
param_322 = _e553;
let _e1451 = esAt_f((&param_319), (&param_320), (&param_321), (&param_322));
L = _e1451;
let _e1452 = o_1[1u];
let _e1454 = L[1u];
let _e1459 = (max((((_e1452 - _e1454) / _e549) - 1.2f), 0f) / _e1146);
let _e1463 = esWet;
let _e1466 = o_1;
let _e1467 = (_e1451 - _e1466);
L = _e1467;
let _e1468 = fwd;
let _e1470 = (dot(_e1467, _e1468) / _e572);
let _e1472 = L[0u];
let _e1473 = upv;
let _e1480 = esLamp;
param_323 = _e801;
param_324 = _e1448;
let _e1481 = esOn_f((&param_323), (&param_324));
param_325 = _e1443;
param_326 = (_e582 - (vec2<f32>(_e1472, dot(_e1467, _e1473)) / vec2(max(_e1470, 0.01f))));
param_327 = _e1470;
param_328 = 0.12f;
param_329 = (_e1480 * _e1481);
param_330 = (exp((-(_e1459) * _e1459)) * select(1f, 0.75f, _e1463));
esGlobe_f((&param_325), (&param_326), (&param_327), (&param_328), (&param_329), (&param_330));
let _e1483 = param_325;
local_27 = _e1483;
continue;
} else {
break;
}
continuing {
let _e1580 = local_27;
phi_6727_ = _e1580;
phi_6726_ = (_e1445 + 1i);
}
}
let _e1485 = o_1;
let _e1486 = fl;
let _e1487 = (_e1486 - _e1485);
fl = _e1487;
let _e1488 = fwd;
let _e1490 = (dot(_e1487, _e1488) / _e572);
let _e1492 = fl[0u];
let _e1493 = upv;
let _e1501 = local_20;
param_331 = _e1501;
param_332 = (_e582 - (vec2<f32>(_e1492, dot(_e1487, _e1493)) / vec2(max(_e1490, 0.01f))));
param_333 = _e1490;
param_334 = 0.1f;
param_335 = _e1267;
param_336 = _e1289;
esGlobe_f((&param_331), (&param_332), (&param_333), (&param_334), (&param_335), (&param_336));
let _e1502 = param_331;
let _e1503 = esWet;
phi_6728_ = _e1502;
if (_e607 && _e1503) {
let _e1507 = given.uKind[0i];
let _e1511 = esGlow;
phi_6728_ = ((_e1502 * mix(vec3<f32>(0.66f, 0.66f, 0.66f), (_e1507 * 0.9f), vec3<f32>(0.35f, 0.35f, 0.35f))) + (_e1511 * 0.012f));
}
let _e1515 = phi_6728_;
return _e1515;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_337: vec2<f32>;
var param_338: vec3<f32>;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: vec3<f32>;
var phi_6822_: vec3<f32>;
let _e423 = given.uRes[1u];
esPx = (1f / _e423);
let _e427 = given.uOwn[0i];
let _e429 = max(-(_e427), 0f);
let _e430 = vec3(_e429);
let _e432 = max(_e427, 0f);
let _e433 = vec3(_e432);
esWood = mix(mix(vec3<f32>(0.155f, 0.078f, 0.036f), vec3<f32>(0.1f, 0.085f, 0.08f), _e430), vec3<f32>(0.7f, 0.64f, 0.54f), _e433);
let _e439 = given.uTone;
esLamp = ((vec3<f32>(1f, 0.6f, 0.25f) * (1f - (0.45f * _e429))) * mix(0.85f, 1.15f, _e439));
esAmb = (mix(mix(vec3<f32>(0.062f, 0.047f, 0.036f), vec3<f32>(0.05f, 0.1f, 0.22f), _e430), vec3<f32>(0.75f, 0.74f, 0.7f), _e433) * mix(0.8f, 1.25f, _e439));
esGlow = mix(mix(vec3<f32>(1f, 0.82f, 0.58f), vec3<f32>(0.34f, 0.52f, 0.95f), _e430), vec3<f32>(1.7f, 1.7f, 1.666f), _e433);
let _e450 = given.uOwn[6i];
let _e454 = given.uOwn[7i];
let _e456 = max(abs(_e450), abs(_e454));
if (_e456 > 0f) {
let _e458 = esWood;
let _e461 = given.uKind[1i];
let _e466 = vec3((0.75f * _e456));
esWood = mix(_e458, ((_e461 * _e461) * mix(0.16f, 0.8f, _e432)), _e466);
let _e468 = esGlow;
let _e471 = given.uKind[0i];
esGlow = mix(_e468, (_e471 * mix(1f, 1.5f, _e432)), _e466);
let _e475 = esLamp;
let _e478 = given.uKind[3i];
let _e484 = vec3((0.6f * _e456));
esLamp = mix(_e475, ((_e478 * _e478) * (1f - (0.4f * _e429))), _e484);
let _e486 = esAmb;
let _e489 = esAmb;
esAmb = mix(_e486, (((_e471 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * dot(_e489, vec3<f32>(0.333f, 0.333f, 0.333f))), _e484);
}
let _e494 = given.uVar;
let _e495 = (_e494 < 0.5f);
if _e495 {
let _e496 = (*p_9);
param_337 = _e496;
let _e497 = esShaft_f((&param_337));
param_338 = _e497;
let _e498 = (*p_9);
param_339 = _e498;
let _e499 = esNear_f((&param_338), (&param_339));
phi_6822_ = _e499;
} else {
let _e500 = (*p_9);
param_340 = _e500;
let _e501 = esAisle_f((&param_340));
phi_6822_ = _e501;
}
let _e503 = phi_6822_;
let _e504 = esLamp;
let _e505 = (*p_9);
param_341 = _e505;
let _e506 = esDust_f((&param_341));
let _e510 = given.uTexture;
let _e513 = given.uEnergy;
let _e518 = (*p_9);
param_342 = 0.2f;
param_343 = 1.1f;
param_344 = length((_e518 - vec2<f32>(0.09f, -0.2f)));
let _e521 = esOff_f((&param_342), (&param_343), (&param_344));
param_345 = ((_e503 + (((_e504 * _e506) * (0.03f + ((select(1.2f, 2.2f, _e495) * _e510) * (0.3f + _e513)))) * _e521)) * 1.35f);
let _e525 = screenOf_f((&param_345));
return _e525;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_346: f32;
var phi_6823_: f32;
let _e415 = given.uStand[0u];
param_346 = _e415;
let _e416 = rot_f((&param_346));
let _e417 = (*p_10);
(*p_10) = (_e416 * _e417);
let _e421 = given.uBend[0u];
if (_e421 > 1.5f) {
let _e423 = (6.2831855f / _e421);
let _e424 = (*p_10);
let _e425 = length(_e424);
if (_e425 > 0.00001f) {
let _e428 = (*p_10)[1u];
let _e430 = (*p_10)[0u];
phi_6823_ = atan2(_e428, _e430);
} else {
phi_6823_ = 0f;
}
let _e433 = phi_6823_;
let _e440 = abs(((_e433 - (floor((_e433 / _e423)) * _e423)) - (3.1415927f / _e421)));
(*p_10) = (vec2<f32>(cos(_e440), sin(_e440)) * _e425);
}
let _e447 = given.uBend[1u];
let _e449 = (*p_10);
let _e450 = (*p_10);
let _e455 = (*p_10);
(*p_10) = (_e455 * max(0.2f, (1f + ((0.55f * _e447) * dot(_e449, _e450)))));
let _e459 = given.uBend[2u];
let _e462 = (*p_10)[1u];
let _e465 = given.uTime;
let _e469 = (*p_10)[1u];
let _e477 = (*p_10)[0u];
let _e482 = (*p_10)[0u];
let _e491 = (*p_10);
(*p_10) = (_e491 + (vec2<f32>((sin(((_e462 * 9f) + (_e465 * 0.53f))) + (0.6f * sin(((_e469 * 21f) - (_e465 * 0.71f))))), (sin(((_e477 * 8f) - (_e465 * 0.47f))) + (0.6f * sin(((_e482 * 19f) + (_e465 * 0.67f)))))) * (0.02f * _e459)));
let _e493 = (*p_10);
let _e496 = given.uStand[3u];
let _e500 = given.uStand;
return ((_e493 / vec2(_e496)) + _e500.yz);
}
fn main_1() {
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var param_349: vec3<f32>;
var param_350: vec2<f32>;
var param_351: vec3<f32>;
var param_352: f32;
var param_353: vec3<f32>;
var param_354: vec2<f32>;
var phi_6630_: vec2<f32>;
var phi_6631_: vec3<f32>;
let _e420 = gl_FragCoord_1[0u];
let _e423 = given.uRes[1u];
let _e425 = gl_FragCoord_1[1u];
let _e427 = gl_FragCoord_1;
let _e432 = vec4<f32>(_e420, (_e423 - _e425), _e427.z, _e427.w).xy;
let _e434 = given.uRes;
let _e438 = ((_e432 - (_e434 * 0.5f)) / vec2(_e423));
let _e440 = given.uSize;
let _e443 = (_e438 / vec2((0.5f + _e440)));
let _e445 = given.uWorld;
let _e446 = (_e445 > 0.5f);
phi_6630_ = _e443;
if _e446 {
param_347 = _e443;
let _e447 = worldStand_f((&param_347));
phi_6630_ = _e447;
}
let _e449 = phi_6630_;
param_348 = _e449;
let _e450 = render_f((&param_348));
let _e451 = max(_e450, vec3<f32>(0f, 0f, 0f));
phi_6631_ = _e451;
if _e446 {
param_349 = _e451;
param_350 = _e438;
let _e452 = worldColour_f((&param_349), (&param_350));
phi_6631_ = _e452;
}
let _e454 = phi_6631_;
param_351 = _e454;
let _e456 = given.uHue;
param_352 = _e456;
let _e457 = hueShift_f((&param_351), (&param_352));
param_353 = _e457;
let _e458 = grade_f((&param_353));
let _e460 = given.uTime;
param_354 = (_e432 + vec2((fract(_e460) * 91.7f)));
let _e465 = hash21_f((&param_354));
let _e470 = clamp((_e458 + vec3(((_e465 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e470.x, _e470.y, _e470.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
