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
var<private> pdY: array<f32, 4>;
var<private> pdTh: array<f32, 4>;
var<private> pdAll: vec3<f32>;
var<private> pdInk: array<vec3<f32>, 5>;
var<private> pdLit: array<f32, 4>;
var<private> pdTip: vec2<f32>;
var<private> pdTurn: vec2<f32>;
var<private> pdM: f32;
var<private> pdSink: f32;
var<private> pdPig: array<vec3<f32>, 4>;
var<private> pdDeep: array<f32, 4>;
var<private> pdSoft: f32;
var<private> pdPiv: vec3<f32>;
var<private> pdLo: vec3<f32>;
var<private> pdHi: vec3<f32>;
var<private> pdC: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e399 = (*p);
(*p) = fract((_e399 * vec2<f32>(105.354f, 406.228f)));
let _e402 = (*p);
let _e403 = (*p);
let _e406 = (*p);
(*p) = (_e406 + vec2(dot(_e402, (_e403 + vec2<f32>(47.04f, 47.04f)))));
let _e410 = (*p)[0u];
let _e412 = (*p)[1u];
return fract((_e410 * _e412));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = (*c);
let _e407 = (*c)[2u];
let _e411 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e399.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e411)) * _e407);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e401 = (*c_1);
let _e406 = (*c_1);
let _e412 = (*c_1)[2u];
let _e414 = (*c_1)[1u];
let _e417 = mix(vec4<f32>(_e401.z, _e401.y, -1f, 0.6666667f), vec4<f32>(_e406.y, _e406.z, 0f, -0.33333334f), vec4(step(_e412, _e414)));
q = _e417;
let _e420 = (*c_1)[0u];
let _e425 = (*c_1)[0u];
let _e430 = q[0u];
let _e431 = (*c_1)[0u];
r = mix(vec4<f32>(_e417.x, _e417.y, _e417.w, _e420), vec4<f32>(_e425, _e417.y, _e417.z, _e417.x), vec4(step(_e430, _e431)));
let _e436 = r[0u];
let _e438 = r[3u];
let _e440 = r[1u];
let _e442 = (_e436 - min(_e438, _e440));
let _e444 = r[2u];
let _e445 = r[3u];
let _e446 = r[1u];
let _e453 = r[0u];
let _e456 = r[0u];
return vec3<f32>(abs((_e444 + ((_e445 - _e446) / ((6f * _e442) + 0.000001f)))), (_e442 / (_e453 + 0.000001f)), _e456);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4967_: bool;
let _e403 = given.uCalm;
let _e404 = (_e403 <= 0f);
phi_4967_ = _e404;
if _e404 {
let _e406 = given.uPull;
phi_4967_ = (_e406 <= 0f);
}
let _e409 = phi_4967_;
if _e409 {
let _e410 = (*c_2);
return _e410;
}
let _e411 = (*c_2);
param = _e411;
let _e412 = gradeToHsv_f((&param));
h = _e412;
let _e414 = given.uArcMid;
let _e416 = given.uArcWide;
let _e418 = h[0u];
let _e426 = h[1u];
let _e429 = h[2u];
param_1 = vec3<f32>(fract((_e414 + (_e416 * sin((6.2831855f * (_e418 - 0.32f)))))), (_e426 * 0.9f), _e429);
let _e431 = gradeToRgb_f((&param_1));
let _e432 = (*c_2);
let _e434 = given.uPull;
(*c_2) = mix(_e432, _e431, vec3(_e434));
let _e437 = (*c_2);
let _e439 = (*c_2);
(*c_2) = mix(_e439, vec3(dot(_e437, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e403));
let _e443 = min(_e403, 0.5f);
let _e444 = (*c_2);
return ((_e444 * (1f - (0.2f * _e443))) + vec3((0.024f * _e443)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e400 = (*turn);
let _e401 = (_e400 * 6.2831855f);
let _e402 = cos(_e401);
let _e403 = (*c_3);
let _e405 = (*c_3);
let _e410 = (*c_3);
return (((_e403 * _e402) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e405) * sin(_e401))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e410)) * (1f - _e402)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e399 = (*c_4);
return dot(_e399, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5363_: f32;
var phi_5364_: vec3<f32>;
var phi_5365_: f32;
let _e403 = (*c_5);
let _e407 = given.uTouch[0u];
(*c_5) = (min(_e403, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e407)));
let _e411 = (*c_5);
let _e414 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e411, vec3((1f + (select(1.1f, 0.7f, (_e414 < 0f)) * _e414)))), vec3<f32>(0f, 0f, 0f));
let _e422 = (*c_5);
param_2 = _e422;
let _e423 = worldLight_f((&param_2));
let _e426 = given.uTouch[3u];
phi_5363_ = _e423;
if (_e426 > 0f) {
let _e428 = (*c_5);
(*c_5) = max((_e428 + vec3((_e426 * (1f - (2f * min(_e423, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e436 = (*c_5);
param_3 = _e436;
let _e437 = worldLight_f((&param_3));
phi_5363_ = _e437;
}
let _e439 = phi_5363_;
let _e441 = given.uToned;
if (_e441 > 0f) {
let _e443 = clamp(_e439, 0f, 1f);
if (_e443 < 0.5f) {
let _e447 = given.uTones[0i];
let _e450 = given.uTones[1i];
phi_5364_ = mix(_e447, _e450, vec3(smoothstep(0f, 0.5f, _e443)));
} else {
let _e456 = given.uTones[1i];
let _e459 = given.uTones[2i];
phi_5364_ = mix(_e456, _e459, vec3(smoothstep(0.5f, 1f, _e443)));
}
let _e464 = phi_5364_;
let _e465 = (*c_5);
(*c_5) = mix(_e465, _e464, vec3(_e441));
}
let _e468 = (*c_5);
param_4 = _e468;
let _e469 = worldLight_f((&param_4));
let _e471 = (*c_5);
let _e474 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e469), _e471, vec3((1f + (select(1.2f, 1f, (_e474 < 0f)) * _e474)))), vec3<f32>(0f, 0f, 0f));
let _e484 = given.uMist[3u];
if (_e484 > 0f) {
let _e487 = (*p_1)[1u];
let _e489 = clamp((0.5f + _e487), 0f, 1f);
let _e491 = given.uMistFrom;
if (_e491 < 0f) {
phi_5365_ = mix(1f, (1f - _e489), -(_e491));
} else {
phi_5365_ = mix(1f, _e489, _e491);
}
let _e498 = phi_5365_;
let _e499 = (*c_5);
let _e501 = given.uMist;
(*c_5) = mix(_e499, _e501.xyz, vec3(clamp((_e484 * mix(1f, (1.4f * _e498), abs(_e491))), 0f, 1f)));
}
let _e510 = (*c_5);
let _e512 = given.uEdge;
let _e513 = (*p_1);
return (_e510 * (1f - (_e512 * smoothstep(0.3f, 1.05f, length((_e513 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = (*light);
(*light) = max(_e399, vec3<f32>(0f, 0f, 0f));
let _e401 = (*light);
let _e402 = (*light);
let _e406 = (*light);
(*light) = ((_e401 * (vec3<f32>(1f, 1f, 1f) + (_e402 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e406));
let _e409 = (*light);
return pow(_e409, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn pdCell_f(a: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
let _e400 = (*a);
let _e401 = (*n);
let _e407 = (*n);
return ((((fract(((_e400 * _e401) * 0.15915494f)) - 0.5f) * 6.2831855f) / _e407) * 0.3f);
}
fn pdN_f(n_1: ptr<function, f32>) -> f32 {
var phi_5155_: f32;
let _e401 = given.uOwn[0i];
if (_e401 == 0f) {
let _e403 = (*n_1);
phi_5155_ = _e403;
} else {
let _e404 = (*n_1);
let _e405 = pdM;
phi_5155_ = max(floor(((_e404 * _e405) + 0.5f)), 2f);
}
let _e411 = phi_5155_;
return _e411;
}
fn pdEdge_f(d: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
let _e400 = (*d);
let _e402 = (*b);
let _e405 = clamp((0.5f - ((0.5f * _e400) / _e402)), 0f, 1f);
return ((_e405 * _e405) * (3f - (2f * _e405)));
}
fn pdHoop_f(th: ptr<function, f32>, h_1: ptr<function, f32>, b_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
let _e409 = (*h_1);
let _e411 = given.uVar;
let _e412 = (_e411 < 0.5f);
let _e415 = given.uHits;
let _e418 = (_e409 - mix(select(-0.26f, -0.42f, _e412), 0.34f, (1f - _e415)));
if _e412 {
let _e422 = clamp(floor(((_e418 * 29.411762f) + 0.5f)), -1f, 1f);
let _e423 = (*th);
let _e425 = pdTurn[0u];
param_5 = ((_e423 + _e425) + (_e422 * 0.07139984f));
param_6 = 44f;
let _e430 = pdCell_f((&param_5), (&param_6));
param_7 = (length(vec2<f32>(_e430, (_e418 - (_e422 * 0.034f)))) - select(0.009f, 0.0165f, (_e422 == 0f)));
let _e438 = (*b_1);
param_8 = _e438;
let _e439 = pdEdge_f((&param_7), (&param_8));
return _e439;
}
let _e440 = (*th);
let _e442 = pdTurn[0u];
let _e444 = (*h_1);
param_9 = ((_e440 + _e442) + (1.5f * _e444));
param_10 = 40f;
let _e447 = pdCell_f((&param_9), (&param_10));
param_11 = (length(vec2<f32>(_e447, max((abs(_e418) - 0.055f), 0f))) - 0.0085f);
let _e454 = (*b_1);
param_12 = _e454;
let _e455 = pdEdge_f((&param_11), (&param_12));
return _e455;
}
fn pdCut_f(d_1: ptr<function, f32>, r_1: ptr<function, f32>, b_2: ptr<function, f32>) -> f32 {
var param_13: f32;
var param_14: f32;
var phi_5156_: f32;
let _e405 = given.uOwn[7i];
if (_e405 > 0f) {
let _e408 = given.uVar;
if (_e408 < 0.5f) {
let _e410 = (*r_1);
phi_5156_ = min((0.2f * _e410), 0.0035f);
} else {
let _e413 = (*r_1);
phi_5156_ = (0.16f * _e413);
}
let _e416 = phi_5156_;
if (_e408 > 0.5f) {
let _e418 = (*r_1);
let _e421 = (*d_1);
(*d_1) = (_e421 - ((0.35f * _e418) * _e405));
}
let _e423 = (*d_1);
let _e424 = (*d_1);
(*d_1) = mix(_e423, (abs((_e424 + _e416)) - _e416), _e405);
}
if (_e405 < 0f) {
let _e432 = given.uVar;
let _e433 = (_e432 < 0.5f);
let _e435 = (-(_e405) * select(2.6f, 1f, _e433));
let _e436 = (*r_1);
let _e439 = (*b_2);
(*b_2) = (_e439 + ((_e435 * _e436) * 0.75f));
let _e441 = (*r_1);
let _e445 = (*d_1);
(*d_1) = (_e445 + ((_e435 * _e441) * select(0.3f, 0.6f, _e433)));
}
let _e447 = (*d_1);
param_13 = _e447;
let _e448 = (*b_2);
param_14 = _e448;
let _e449 = pdEdge_f((&param_13), (&param_14));
return _e449;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e399 = (*x);
let _e401 = (clamp(_e399, 0f, 1f) * 15f);
let _e403 = i32(floor(_e401));
let _e406 = given.uBands[_e403];
let _e411 = given.uBands[min((_e403 + 1i), 15i)];
return mix(_e406, _e411, fract(_e401));
}
fn pdSlots_f(k: ptr<function, i32>, th_1: ptr<function, f32>, h_2: ptr<function, f32>, b_3: ptr<function, f32>) -> f32 {
var param_15: f32;
var q_1: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var phi_5159_: f32;
var phi_5160_: f32;
var phi_5161_: f32;
var phi_5169_: f32;
var phi_5162_: f32;
var phi_5163_: f32;
var phi_5164_: f32;
var phi_5165_: f32;
var phi_5172_: f32;
var phi_5173_: f32;
var phi_5174_: f32;
var phi_5175_: f32;
var phi_5176_: f32;
var phi_5177_: f32;
var phi_5178_: f32;
var phi_5179_: f32;
var phi_5185_: f32;
var phi_5184_: f32;
var phi_5186_: f32;
var phi_5187_: f32;
var phi_5188_: f32;
let _e412 = (*h_2);
let _e413 = (_e412 > 0.33f);
if _e413 {
phi_5160_ = -1.3f;
} else {
let _e414 = (*k);
if (_e414 == 1i) {
phi_5159_ = 1.5f;
} else {
let _e416 = (*k);
phi_5159_ = select(0.9f, -0.7f, (_e416 == 3i));
}
let _e420 = phi_5159_;
phi_5160_ = _e420;
}
let _e422 = phi_5160_;
let _e423 = (*th_1);
if _e413 {
let _e425 = pdTurn[1u];
phi_5161_ = _e425;
} else {
let _e427 = pdTurn[0u];
phi_5161_ = _e427;
}
let _e429 = phi_5161_;
let _e431 = (*h_2);
let _e433 = ((_e423 + _e429) + (_e422 * _e431));
let _e436 = given.uOwn[1i];
let _e437 = (_e436 > 0f);
phi_5169_ = _e433;
if _e437 {
let _e438 = (*h_2);
let _e440 = (*th_1);
let _e443 = (*k);
let _e448 = given.uTime;
let _e454 = (*h_2);
let _e457 = (*h_2);
let _e459 = (*h_2);
phi_5169_ = (_e433 + (_e436 * (((0.16f * sin(((((_e438 * 11f) + (_e440 * 2f)) + (f32(_e443) * 1.7f)) + (_e448 * 0.05f)))) - ((0.9f * _e422) * _e454)) + ((1.5f * _e457) * _e459))));
}
let _e465 = phi_5169_;
if _e413 {
phi_5164_ = 11f;
} else {
let _e466 = (*k);
if (_e466 == 0i) {
phi_5163_ = 6f;
} else {
let _e468 = (*k);
if (_e468 == 1i) {
phi_5162_ = 8f;
} else {
let _e470 = (*k);
phi_5162_ = select(5f, 13f, (_e470 == 2i));
}
let _e474 = phi_5162_;
phi_5163_ = _e474;
}
let _e476 = phi_5163_;
phi_5164_ = _e476;
}
let _e478 = phi_5164_;
let _e479 = (*k);
if (_e479 == 0i) {
phi_5165_ = 10f;
} else {
let _e481 = (*k);
phi_5165_ = select(8f, 9f, (_e481 == 2i));
}
let _e485 = phi_5165_;
param_15 = _e478;
let _e486 = pdN_f((&param_15));
let _e490 = (fract(((_e465 * _e486) * 0.15915494f)) * _e485);
let _e494 = clamp(floor(_e490), 1f, floor((_e485 * 0.62f)));
let _e496 = (1.8849556f / (_e486 * _e485));
if _e413 {
phi_5175_ = 0.37f;
} else {
let _e497 = (*k);
if (_e497 == 0i) {
phi_5174_ = (-0.5f + (0.03f * _e494));
} else {
let _e501 = (*k);
if (_e501 == 1i) {
phi_5173_ = (-0.22f - (0.03f * _e494));
} else {
let _e505 = (*k);
if (_e505 == 2i) {
phi_5172_ = -0.42f;
} else {
phi_5172_ = (0.05f - (0.07f * _e494));
}
let _e510 = phi_5172_;
phi_5173_ = _e510;
}
let _e512 = phi_5173_;
phi_5174_ = _e512;
}
let _e514 = phi_5174_;
phi_5175_ = _e514;
}
let _e516 = phi_5175_;
if _e413 {
phi_5179_ = (0.42f + (0.02f * _e494));
} else {
let _e519 = (*k);
if (_e519 == 0i) {
phi_5178_ = (0.31f - (0.012f * _e494));
} else {
let _e523 = (*k);
if (_e523 == 1i) {
phi_5177_ = 0.28f;
} else {
let _e525 = (*k);
if (_e525 == 2i) {
phi_5176_ = (-0.1f + (0.03f * _e494));
} else {
phi_5176_ = 0.3f;
}
let _e530 = phi_5176_;
phi_5177_ = _e530;
}
let _e532 = phi_5177_;
phi_5178_ = _e532;
}
let _e534 = phi_5178_;
phi_5179_ = _e534;
}
let _e536 = phi_5179_;
let _e540 = (*h_2);
let _e549 = vec2<f32>((((_e490 - _e494) - 0.5f) * _e496), max((abs((_e540 - (0.5f * (_e516 + _e536)))) - (0.5f * (_e536 - _e516))), 0f));
q_1 = _e549;
let _e552 = given.uOwn[5i];
phi_5185_ = _e536;
phi_5184_ = _e516;
if (_e552 < 0f) {
let _e554 = -(_e552);
phi_5185_ = mix(_e536, select(0.36f, _e536, _e413), _e554);
phi_5184_ = mix(_e516, -0.6f, _e554);
}
let _e559 = phi_5185_;
let _e561 = phi_5184_;
let _e562 = (*h_2);
param_16 = (0.5f + (0.85f * _e562));
let _e565 = band_f((&param_16));
let _e568 = (_e496 * (0.19f + (0.08f * _e565)));
let _e570 = (length(_e549) - _e568);
phi_5186_ = _e570;
if _e437 {
let _e573 = (*h_2);
phi_5186_ = (_e570 + (((_e436 * _e568) * 0.6f) * clamp(((_e573 - _e561) / (_e559 - _e561)), 0f, 1f)));
}
let _e581 = phi_5186_;
phi_5187_ = _e581;
if (_e436 < 0f) {
let _e583 = pdM;
let _e584 = sqrt(_e583);
let _e585 = (0.075f / _e584);
let _e586 = (*h_2);
let _e594 = q_1[0u];
phi_5187_ = mix(_e581, max(_e581, (length(vec2<f32>((_e594 * 0.85f), (((fract(((_e586 / _e585) + (_e494 * 0.37f))) - 0.5f) * _e585) * 0.5f))) - ((_e568 * 0.9f) * min(1f, ((0.018000001f / _e584) / _e568))))), -(_e436));
}
let _e609 = phi_5187_;
param_17 = _e609;
param_18 = _e568;
let _e610 = (*b_3);
param_19 = _e610;
let _e611 = pdCut_f((&param_17), (&param_18), (&param_19));
let _e612 = (*th_1);
if _e413 {
let _e614 = pdTurn[0u];
phi_5188_ = _e614;
} else {
let _e616 = pdTurn[1u];
phi_5188_ = _e616;
}
let _e618 = phi_5188_;
let _e620 = (*h_2);
let _e623 = (*k);
param_20 = (((_e612 + _e618) - (0.8f * _e620)) + f32(_e623));
param_21 = 4f;
let _e626 = pdCell_f((&param_20), (&param_21));
param_22 = (abs(_e626) - 0.17f);
let _e629 = (*b_3);
param_23 = _e629;
let _e630 = pdEdge_f((&param_22), (&param_23));
return (_e611 * _e630);
}
fn pdFall_f(a_1: ptr<function, f32>, b_4: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e401 = (*a_1);
let _e402 = (*b_4);
let _e403 = (*x_1);
return (1f - smoothstep(_e401, _e402, _e403));
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e399 = (*a_2);
let _e400 = cos(_e399);
let _e401 = (*a_2);
let _e402 = sin(_e401);
return mat2x2<f32>(vec2<f32>(_e400, -(_e402)), vec2<f32>(_e402, _e400));
}
fn pdHole_f(q_2: ptr<function, vec2<f32>>, r_2: ptr<function, f32>, lean: ptr<function, f32>, b_5: ptr<function, f32>) -> f32 {
var w: vec2<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var phi_5157_: f32;
var phi_5158_: f32;
let _e407 = (*q_2);
let _e409 = (*r_2);
let _e410 = (length(_e407) - _e409);
let _e413 = given.uOwn[1i];
phi_5157_ = _e410;
if (_e413 > 0f) {
let _e415 = (*q_2);
let _e417 = (*r_2);
let _e419 = (*q_2)[1u];
let _e421 = (*q_2)[0u];
let _e425 = (*lean);
phi_5157_ = mix(_e410, (length(_e415) - (_e417 * (0.75f + (0.42f * cos(((5f * atan2(_e419, (_e421 + 0.000001f))) + _e425)))))), _e413);
}
let _e434 = phi_5157_;
phi_5158_ = _e434;
if (_e413 < 0f) {
let _e436 = (*lean);
param_24 = _e436;
let _e437 = rot_f((&param_24));
let _e438 = (*q_2);
w = (_e437 * _e438);
let _e441 = w[0u];
let _e443 = (*r_2);
let _e447 = w[1u];
let _e450 = (*r_2);
phi_5158_ = mix(_e434, (length(vec2<f32>((abs(_e441) + (1.02f * _e443)), _e447)) - (1.56f * _e450)), -(_e413));
}
let _e456 = phi_5158_;
param_25 = _e456;
let _e457 = (*r_2);
param_26 = _e457;
let _e458 = (*b_5);
param_27 = _e458;
let _e459 = pdCut_f((&param_25), (&param_26), (&param_27));
return _e459;
}
fn pdHoles_f(k_1: ptr<function, i32>, th_2: ptr<function, f32>, h_3: ptr<function, f32>, b_6: ptr<function, f32>) -> f32 {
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
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: vec2<f32>;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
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
var phi_1165_: bool;
var phi_1193_: bool;
var phi_1200_: bool;
let _e445 = (*h_3);
param_28 = (0.5f + (0.85f * _e445));
let _e448 = band_f((&param_28));
let _e450 = (0.8f + (0.34f * _e448));
let _e451 = pdSink;
let _e452 = (*h_3);
(*h_3) = (_e452 + _e451);
let _e454 = (*k_1);
if (_e454 == 0i) {
let _e456 = pdM;
let _e457 = (0.057f / _e456);
param_29 = 29f;
let _e458 = pdN_f((&param_29));
let _e459 = (*h_3);
let _e462 = floor(((_e459 / _e457) + 0.5f));
let _e463 = (*th_2);
let _e465 = pdTurn[0u];
param_30 = ((_e463 + _e465) + ((_e462 * 6.2831855f) / (2f * _e458)));
param_31 = _e458;
let _e471 = pdCell_f((&param_30), (&param_31));
let _e472 = (*h_3);
let _e473 = (_e462 * _e457);
let _e475 = (*th_2);
let _e479 = pdTurn[1u];
let _e483 = floor(((_e473 * 2.9411764f) + 0.5f));
param_32 = (((_e475 - (_e471 * 3.3333333f)) + _e479) + (_e483 * 0.9f));
param_33 = 4f;
let _e486 = pdCell_f((&param_32), (&param_33));
let _e490 = vec2<f32>(_e486, ((_e473 - (_e483 * 0.34f)) * 1.1f));
let _e491 = pdM;
let _e498 = (((0.0232f / _e491) * _e450) * clamp((1.12f - (dot(_e490, _e490) * 32f)), 0f, 1f));
param_34 = vec2<f32>(_e471, (_e472 - _e473));
param_35 = _e498;
param_36 = (0.6f + (1.1f * _e462));
let _e502 = (*b_6);
param_37 = _e502;
let _e503 = pdHole_f((&param_34), (&param_35), (&param_36), (&param_37));
return (_e503 * smoothstep(0.002f, 0.009f, _e498));
}
let _e506 = (*k_1);
if (_e506 == 1i) {
let _e508 = pdM;
let _e509 = (0.2f / _e508);
let _e510 = (*h_3);
let _e513 = floor(((_e510 / _e509) + 0.5f));
let _e514 = (*th_2);
let _e516 = pdTurn[1u];
param_38 = 8f;
let _e520 = pdN_f((&param_38));
param_39 = ((_e514 + _e516) + (_e513 * 0.31f));
param_40 = _e520;
let _e521 = pdCell_f((&param_39), (&param_40));
let _e522 = (*h_3);
let _e524 = (_e522 - (_e513 * _e509));
let _e526 = length(vec2<f32>(_e521, _e524));
let _e527 = pdM;
let _e531 = ((_e526 > (0.095f / _e527)) || (_e526 < 0.001f));
phi_1165_ = _e531;
if !(_e531) {
phi_1165_ = (fract((_e513 * 0.5f)) < 0.25f);
}
let _e537 = phi_1165_;
if _e537 {
return 0f;
}
let _e538 = atan2(_e521, _e524);
let _e542 = (fract((_e538 * 2.8647888f)) - 0.5f);
let _e544 = (_e542 * 0.34906587f);
let _e545 = pdM;
let _e546 = (0.072f / _e545);
let _e549 = given.uOwn[0i];
let _e550 = (_e549 != 0f);
phi_1193_ = _e550;
if !(_e550) {
let _e554 = given.uOwn[1i];
phi_1193_ = (_e554 != 0f);
}
let _e557 = phi_1193_;
phi_1200_ = _e557;
if !(_e557) {
let _e561 = given.uOwn[7i];
phi_1200_ = (_e561 != 0f);
}
let _e564 = phi_1200_;
if _e564 {
let _e570 = pdM;
param_41 = (vec2<f32>(_e544, ((_e526 / _e546) - 1f)) * _e546);
param_42 = ((0.0078f * _e450) / _e570);
param_43 = 1.5707964f;
let _e572 = (*b_6);
param_44 = _e572;
let _e573 = pdHole_f((&param_41), (&param_42), (&param_43), (&param_44));
return _e573;
}
param_45 = ((length(vec2<f32>(_e544, ((_e526 * 13.888889f) - 1f))) * 0.072f) - (0.0078f * _e450));
let _e581 = (*b_6);
param_46 = _e581;
let _e582 = pdEdge_f((&param_45), (&param_46));
return _e582;
}
let _e583 = (*k_1);
if (_e583 == 2i) {
let _e585 = pdM;
let _e586 = (0.03f / _e585);
param_47 = 60f;
let _e587 = pdN_f((&param_47));
let _e588 = (*h_3);
let _e591 = floor(((_e588 / _e586) + 0.5f));
let _e592 = (*th_2);
let _e594 = pdTurn[0u];
param_48 = ((_e592 + _e594) + ((_e591 * 6.2831855f) / (2f * _e587)));
param_49 = _e587;
let _e600 = pdCell_f((&param_48), (&param_49));
let _e601 = (*h_3);
let _e606 = pdM;
param_50 = vec2<f32>(_e600, (_e601 - (_e591 * _e586)));
param_51 = ((0.0068f * _e450) / _e606);
param_52 = 0.7f;
let _e608 = (*b_6);
param_53 = _e608;
let _e609 = pdHole_f((&param_50), (&param_51), (&param_52), (&param_53));
let _e610 = (*th_2);
let _e612 = pdTurn[1u];
let _e614 = (*h_3);
param_54 = ((_e610 + _e612) + (1.4f * _e614));
param_55 = 4f;
let _e617 = pdCell_f((&param_54), (&param_55));
param_56 = 0.06f;
param_57 = 0.1f;
param_58 = abs(_e617);
let _e619 = pdFall_f((&param_56), (&param_57), (&param_58));
return (_e609 * _e619);
}
let _e621 = pdM;
let _e622 = (0.21f / _e621);
let _e623 = (*h_3);
let _e626 = floor(((_e623 / _e622) + 0.5f));
let _e627 = (*h_3);
let _e629 = (_e627 - (_e626 * _e622));
let _e630 = (*th_2);
let _e632 = pdTurn[1u];
param_59 = 7f;
let _e636 = pdN_f((&param_59));
param_60 = ((_e630 + _e632) + (_e626 * 0.6f));
param_61 = _e636;
let _e637 = pdCell_f((&param_60), (&param_61));
let _e640 = pdM;
param_62 = vec2<f32>(_e637, _e629);
param_63 = ((0.027f * _e450) / _e640);
param_64 = 1.1f;
let _e642 = (*b_6);
param_65 = _e642;
let _e643 = pdHole_f((&param_62), (&param_63), (&param_64), (&param_65));
let _e644 = pdM;
let _e646 = (*th_2);
let _e648 = pdTurn[0u];
param_66 = 9f;
let _e650 = pdN_f((&param_66));
param_67 = (_e646 + _e648);
param_68 = _e650;
let _e651 = pdCell_f((&param_67), (&param_68));
let _e652 = pdM;
param_69 = ((0.026f / _e644) - length(vec2<f32>(_e651, (_e629 + (0.012f / _e652)))));
let _e658 = (*b_6);
param_70 = _e658;
let _e659 = pdEdge_f((&param_69), (&param_70));
return (_e643 * _e659);
}
fn pdSkin_f(k_2: ptr<function, i32>, th_3: ptr<function, f32>, h_4: ptr<function, f32>, b_7: ptr<function, f32>) -> f32 {
var param_71: f32;
var param_72: f32;
var param_73: i32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: i32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var phi_5189_: f32;
let _e412 = (*h_4);
let _e413 = abs(_e412);
let _e415 = (_e413 + -0.53000003f);
let _e416 = (*b_7);
let _e419 = given.uOwn[7i];
let _e423 = (_e416 + (0.06f * max(-(_e419), 0f)));
if (_e415 > _e423) {
return 0f;
}
param_71 = _e415;
param_72 = _e423;
let _e425 = pdEdge_f((&param_71), (&param_72));
let _e427 = given.uVar;
if (_e427 < 0.5f) {
let _e429 = (*k_2);
param_73 = _e429;
let _e430 = (*th_3);
param_74 = _e430;
let _e431 = (*h_4);
param_75 = _e431;
let _e432 = (*b_7);
param_76 = _e432;
let _e433 = pdHoles_f((&param_73), (&param_74), (&param_75), (&param_76));
phi_5189_ = _e433;
} else {
let _e434 = (*k_2);
param_77 = _e434;
let _e435 = (*th_3);
param_78 = _e435;
let _e436 = (*h_4);
param_79 = _e436;
let _e437 = (*b_7);
param_80 = _e437;
let _e438 = pdSlots_f((&param_77), (&param_78), (&param_79), (&param_80));
phi_5189_ = _e438;
}
let _e440 = phi_5189_;
return (_e425 * _e440);
}
fn pdLean_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e399 = pdPiv;
let _e400 = (*d_2);
(*d_2) = (_e400 - _e399);
let _e403 = (*d_2)[0u];
let _e405 = pdTip[0u];
let _e408 = (*d_2)[1u];
let _e410 = pdTip[1u];
let _e413 = (*d_2)[0u];
let _e414 = pdTip[1u];
let _e416 = (*d_2)[1u];
let _e417 = pdTip[0u];
let _e421 = (*d_2)[2u];
let _e423 = pdPiv;
return (vec3<f32>(((_e403 * _e405) - (_e408 * _e410)), ((_e413 * _e414) + (_e416 * _e417)), _e421) + _e423);
}
fn pdDrum_f(col: ptr<function, vec3<f32>>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, t: ptr<function, f32>, pf: ptr<function, f32>) -> vec3<f32> {
var o: vec3<f32>;
var v: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var Q: vec3<f32>;
var w_1: vec2<f32>;
var n_2: vec3<f32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: i32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var phi_5266_: f32;
var phi_5267_: f32;
var phi_5269_: f32;
var phi_5268_: i32;
var phi_5274_: f32;
var phi_3360_: bool;
var phi_5273_: f32;
var phi_5299_: f32;
var phi_5291_: f32;
var phi_5277_: f32;
var phi_5292_: f32;
var phi_5278_: f32;
var phi_5298_: f32;
var phi_5290_: f32;
var phi_5276_: f32;
var phi_3455_: bool;
var phi_5279_: f32;
var phi_5280_: f32;
var phi_5281_: f32;
var phi_5301_: vec3<f32>;
var phi_5283_: vec3<f32>;
var phi_5282_: i32;
var phi_5312_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var phi_5303_: vec3<f32>;
var local_2: f32;
var local_3: f32;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e426 = given.uVar;
let _e427 = (_e426 > 0.5f);
let _e430 = given.uOwn[5i];
let _e433 = (1f - max(-(_e430), 0f));
let _e434 = max(_e430, 0f);
let _e437 = given.uOwn[3i];
let _e438 = max(_e437, 0f);
let _e439 = (*ro);
let _e440 = pdC;
let _e441 = (_e439 - _e440);
o = _e441;
let _e442 = (*rd);
v = _e442;
param_81 = _e441;
let _e443 = pdLean_f((&param_81));
o = _e443;
let _e444 = v;
let _e445 = pdPiv;
param_82 = (_e444 + _e445);
let _e447 = pdLean_f((&param_82));
let _e448 = pdPiv;
let _e449 = (_e447 - _e448);
v = _e449;
let _e450 = _e449.xz;
let _e452 = (dot(_e450, _e450) + 0.000000001f);
let _e454 = o[0u];
let _e456 = v[2u];
let _e459 = o[2u];
let _e461 = v[0u];
let _e466 = (abs(((_e454 * _e456) - (_e459 * _e461))) / sqrt(_e452));
let _e467 = o;
let _e471 = (-(dot(_e467.xz, _e450)) / _e452);
let _e473 = o[1u];
let _e475 = v[1u];
let _e477 = (_e473 + (_e475 * _e471));
let _e479 = (*pf);
let _e480 = (max(_e471, 0.01f) * _e479);
let _e481 = -(_e480);
param_83 = _e481;
param_84 = _e480;
param_85 = (_e466 - select(0.016f, 0.006f, _e427));
let _e484 = pdFall_f((&param_83), (&param_84), (&param_85));
if _e427 {
phi_5266_ = _e477;
} else {
phi_5266_ = -(_e477);
}
let _e487 = phi_5266_;
let _e490 = (*t);
let _e495 = (((_e484 * step(0f, _e487)) * step(_e471, (_e490 + 0.02f))) * step(0f, _e471));
let _e498 = given.uOwn[2i];
phi_5267_ = _e495;
if ((_e498 < 0f) && _e427) {
phi_5267_ = (_e495 * (1f + _e498));
}
let _e504 = phi_5267_;
let _e505 = (*col);
(*col) = mix(_e505, vec3((0.004f + (0.2f * _e438))), vec3((_e504 * _e433)));
let _e513 = (0.09f - (_e466 * _e466));
Q = vec3<f32>(0f, 0f, 0f);
let _e514 = (_e434 > 0f);
if _e514 {
let _e515 = o;
let _e516 = v;
let _e517 = dot(_e515, _e516);
let _e518 = -(_e517);
phi_5299_ = 0f;
phi_5291_ = 0f;
phi_5277_ = 0f;
if (((dot(_e515, _e515) - (_e518 * _e518)) < 0.6f) && (_e518 > 0f)) {
phi_5269_ = (-0.78f - _e517);
phi_5268_ = 0i;
phi_5274_ = 1f;
loop {
let _e527 = phi_5269_;
let _e529 = phi_5268_;
let _e531 = phi_5274_;
phi_5273_ = _e531;
if (_e529 < 26i) {
let _e533 = o;
let _e534 = v;
let _e536 = (_e533 + (_e534 * _e527));
Q = _e536;
let _e541 = Q[1u];
let _e544 = vec2<f32>((length(_e536.xz) - 0.3f), (abs(_e541) - 0.56f));
w_1 = _e544;
let _e546 = w_1[0u];
let _e548 = w_1[1u];
let _e556 = mix((min(max(_e546, _e548), 0f) + length(max(_e544, vec2<f32>(0f, 0f)))), (length(_e536) - 0.56f), _e434);
let _e557 = (_e556 < 0.0015f);
local_3 = _e556;
phi_3360_ = _e557;
if !(_e557) {
phi_3360_ = (_e527 > (0.6f - _e517));
}
let _e562 = phi_3360_;
if _e562 {
phi_5273_ = _e556;
break;
}
local_2 = (_e527 + (_e556 * 0.95f));
continue;
} else {
break;
}
continuing {
let _e844 = local_2;
phi_5269_ = _e844;
phi_5268_ = (_e529 + 1i);
let _e848 = local_3;
phi_5274_ = _e848;
}
}
let _e567 = phi_5273_;
let _e572 = Q[0u];
let _e574 = Q[2u];
let _e576 = Q;
let _e588 = normalize(mix((vec3<f32>(_e572, 0f, _e574) / vec3(max(length(_e576.xz), 0.001f))), (_e576 / vec3(max(length(_e576), 0.001f))), vec3(_e434)));
n_2 = _e588;
let _e589 = v;
let _e594 = n_2[1u];
phi_5299_ = _e594;
phi_5291_ = clamp(-(dot(_e588, _e589)), 0f, 1f);
phi_5277_ = (1f - smoothstep(0.003f, (0.006f + _e480), _e567));
}
let _e596 = phi_5299_;
let _e598 = phi_5291_;
let _e600 = phi_5277_;
phi_5298_ = _e596;
phi_5290_ = _e598;
phi_5276_ = _e600;
} else {
phi_5292_ = 0f;
phi_5278_ = 0f;
if ((_e513 > 0f) && (_e471 > 0f)) {
let _e607 = o;
let _e608 = v;
Q = (_e607 + (_e608 * (_e471 - sqrt((_e513 / _e452)))));
let _e612 = Q[1u];
param_86 = ((_e466 - 0.3f) + _e480);
param_87 = _e480;
let _e618 = pdEdge_f((&param_86), (&param_87));
phi_5292_ = (sqrt(_e513) * 3.3333333f);
phi_5278_ = (smoothstep(_e481, _e480, (0.57f - abs(_e612))) * _e618);
}
let _e623 = phi_5292_;
let _e625 = phi_5278_;
phi_5298_ = 0f;
phi_5290_ = _e623;
phi_5276_ = _e625;
}
let _e627 = phi_5298_;
let _e629 = phi_5290_;
let _e631 = phi_5276_;
let _e634 = given.uOwn[4i];
let _e635 = (_e634 > 0f);
phi_3455_ = _e635;
if _e635 {
let _e636 = v[1u];
phi_3455_ = (_e636 < -0.01f);
}
let _e639 = phi_3455_;
phi_5279_ = _e631;
if (_e639 && (_e434 < 1f)) {
let _e642 = o[1u];
let _e644 = v[1u];
let _e645 = ((0.56f - _e642) / _e644);
let _e646 = o;
let _e647 = v;
let _e651 = length((_e646 + (_e647 * _e645)).xz);
param_88 = _e481;
param_89 = _e480;
param_90 = (_e651 - 0.3f);
let _e653 = pdFall_f((&param_88), (&param_89), (&param_90));
let _e657 = (((_e653 * _e634) * _e433) * (1f - _e434));
let _e658 = pdAll;
let _e668 = (*col);
(*col) = mix(_e668, mix(mix((((_e658 * (0.35f + (2.2f * exp(((-(_e651) * _e651) * 60f))))) * 1.4f) + vec3<f32>(0.005f, 0.008f, 0.017f)), vec3<f32>(0.35f, 0.35f, 0.35f), vec3((_e438 * 0.8f))), vec3((0.02f + (0.5f * _e438))), vec3((1f - smoothstep(0.012f, 0.02f, abs((_e651 + -0.286f)))))), vec3((_e657 * step(0f, _e645))));
phi_5279_ = (_e631 * (1f - _e657));
}
let _e688 = phi_5279_;
if (_e688 > 0f) {
if _e514 {
let _e691 = Q[1u];
let _e692 = Q[1u];
let _e693 = Q;
phi_5280_ = mix(_e691, (0.34f * asin(clamp((_e692 / max(length(_e693), 0.001f)), -1f, 1f))), _e434);
} else {
let _e702 = Q[1u];
phi_5280_ = _e702;
}
let _e704 = phi_5280_;
let _e706 = Q[0u];
let _e708 = Q[2u];
let _e709 = atan2(_e706, _e708);
if _e514 {
phi_5281_ = mix(_e466, 0.13f, _e434);
} else {
phi_5281_ = _e466;
}
let _e712 = phi_5281_;
phi_5301_ = vec3<f32>(1f, 1f, 1f);
phi_5283_ = vec3<f32>(0f, 0f, 0f);
phi_5282_ = 0i;
loop {
let _e714 = phi_5301_;
let _e716 = phi_5283_;
let _e718 = phi_5282_;
local = _e716;
local_1 = _e714;
if (_e718 < 4i) {
let _e721 = pdY[_e718];
let _e723 = ((_e477 - _e721) * 4f);
let _e725 = pdTh[_e718];
param_91 = _e718;
param_92 = (_e709 + _e725);
param_93 = _e704;
param_94 = (0.7f * _e480);
let _e728 = pdSkin_f((&param_91), (&param_92), (&param_93), (&param_94));
let _e730 = pdInk[_e718];
local_5 = (_e716 + (((_e730 / vec3((1f + (_e723 * _e723)))) * (0.25f + (2.5f * exp(((-(_e712) * _e712) * 60f))))) * _e728));
phi_5312_ = _e714;
if (_e438 > 0f) {
phi_5312_ = (_e714 * (1f - (0.75f * _e728)));
}
let _e749 = phi_5312_;
local_4 = _e749;
continue;
} else {
break;
}
continuing {
let _e865 = local_4;
phi_5301_ = _e865;
let _e868 = local_5;
phi_5283_ = _e868;
phi_5282_ = (_e718 + 1i);
}
}
let _e752 = pdInk[4i];
param_95 = _e709;
param_96 = _e704;
param_97 = (0.7f * _e480);
let _e754 = pdHoop_f((&param_95), (&param_96), (&param_97));
let _e757 = local;
let _e758 = (_e757 + (_e752 * _e754));
let _e761 = pdAll;
let _e765 = (_e629 - 0.75f);
let _e774 = Q[1u];
let _e775 = abs(_e774);
let _e792 = (((vec3<f32>(0.001f, 0.001f, 0.001f) + (((_e761 * 0.12f) + vec3<f32>(0.003f, 0.0048f, 0.010200001f)) * ((pow((1f - _e629), 3f) * 0.6f) + (0.12f * exp(((-36f * _e765) * _e765)))))) * mix((0.75f + (0.5f * smoothstep(0f, 0.004f, abs((_e775 + -0.525f))))), 1f, _e434)) + ((_e758 * (0.3f + (0.7f * _e629))) * (1f + (1.6f * max(-(_e498), 0f)))));
phi_5303_ = _e792;
if (_e438 > 0f) {
let _e796 = given.uKind[0i];
let _e804 = Q[0u];
let _e805 = Q[2u];
let _e815 = local_1;
phi_5303_ = mix(_e792, ((((((_e796 * _e796) * 0.55f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * (((0.12f + (0.5f * _e629)) + (0.35f * _e627)) + (0.3f * clamp(dot(normalize((vec3<f32>(_e804, 0f, _e805) + vec3<f32>(0.00001f, 0.00001f, 0.00001f))), vec3<f32>(-0.8f, 0f, -0.6f)), 0f, 1f)))) * _e815) + (_e758 * 0.5f)), vec3(_e438));
}
let _e822 = phi_5303_;
let _e823 = (*col);
(*col) = mix(_e823, _e822, vec3((_e688 * _e433)));
}
let _e827 = pdAll;
let _e837 = (*col);
(*col) = (_e837 + ((_e827 * 0.012f) / vec3(((1f + ((5f * _e466) * _e466)) + ((2f * _e477) * _e477)))));
let _e839 = (*col);
return _e839;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
let _e404 = (*p_2);
let _e405 = floor(_e404);
let _e406 = (*p_2);
let _e407 = fract(_e406);
f = ((_e407 * _e407) * (vec2<f32>(3f, 3f) - (_e407 * 2f)));
param_98 = _e405;
let _e412 = hash21_f((&param_98));
param_99 = (_e405 + vec2<f32>(1f, 0f));
let _e414 = hash21_f((&param_99));
let _e416 = f[0u];
param_100 = (_e405 + vec2<f32>(0f, 1f));
let _e419 = hash21_f((&param_100));
param_101 = (_e405 + vec2<f32>(1f, 1f));
let _e421 = hash21_f((&param_101));
let _e422 = f[0u];
let _e425 = f[1u];
return mix(mix(_e412, _e414, _e416), mix(_e419, _e421, _e422), _e425);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_102: vec2<f32>;
var param_103: vec2<f32>;
let _e401 = (*p_3);
param_102 = _e401;
let _e402 = hash21_f((&param_102));
let _e403 = (*p_3);
param_103 = ((_e403 + vec2(_e402)) + vec2<f32>(17.3f, 17.3f));
let _e407 = hash21_f((&param_103));
return vec2<f32>(_e402, _e407);
}
fn pdSky_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var phi_5191_: vec3<f32>;
let _e405 = (*rd_1)[1u];
let _e406 = max(_e405, 0f);
let _e409 = given.uOwn[3i];
let _e410 = max(_e409, 0f);
let _e412 = (*rd_1)[0u];
let _e414 = (*rd_1)[2u];
let _e415 = atan2(_e412, _e414);
let _e416 = pdAll;
let _e425 = (*rd_1)[1u];
let _e427 = vec2<f32>((_e415 * 60f), (_e425 * 70f));
let _e428 = floor(_e427);
param_104 = _e428;
let _e429 = hash21_f((&param_104));
let _e433 = (900f * (1f - _e429));
let _e437 = (fract(_e427) - vec2<f32>(0.5f, 0.5f));
let _e438 = (_e428 + vec2<f32>(3.1f, 3.1f));
param_105 = _e438;
let _e439 = hash22_f((&param_105));
param_106 = _e438;
let _e443 = hash22_f((&param_106));
let _e456 = ((vec3<f32>(0.004f, 0.007f, 0.016f) + ((vec3<f32>(0.01f, 0.02f, 0.05f) + (_e416 * 0.03f)) * exp((_e406 * -5f)))) + (((((vec3<f32>(0.8f, 0.85f, 1f) * step(0.962f, _e429)) * exp(((-30f - _e433) * dot((_e437 - ((_e439 - vec2<f32>(0.5f, 0.5f)) * 0.3f)), (_e437 - ((_e443 - vec2<f32>(0.5f, 0.5f)) * 0.3f)))))) * (_e429 - 0.955f)) * 22f) * smoothstep(0.03f, 0.2f, _e406)));
phi_5191_ = _e456;
if (_e410 > 0f) {
let _e460 = given.uKind[1i];
phi_5191_ = mix(_e456, mix(vec3<f32>(0.95f, 0.9f, 0.82f), ((_e460 * 0.45f) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(smoothstep(0f, 0.7f, _e406))), vec3(_e410));
}
let _e469 = phi_5191_;
param_107 = vec2<f32>(((_e415 * 3f) + 20f), 1f);
let _e473 = noise_f((&param_107));
param_108 = vec2<f32>((_e415 * 11f), 5f);
let _e478 = noise_f((&param_108));
let _e483 = (*rd_1)[1u];
return mix(_e469, mix(vec3<f32>(0.004f, 0.006f, 0.011f), vec3<f32>(0.5f, 0.48f, 0.47f), vec3(_e410)), vec3(((1f - smoothstep(-0.004f, 0.004f, (_e483 - ((0.02f + (0.07f * _e473)) + (0.02f * _e478))))) * 0.8f)));
}
fn pdAt_f(d_3: ptr<function, vec3<f32>>, y: ptr<function, f32>, rr: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var phi_5190_: f32;
let _e402 = (*y);
let _e404 = (*d_3)[1u];
let _e405 = (*y);
let _e407 = (*s);
let _e409 = (_e402 + ((_e404 - _e405) * _e407));
let _e412 = given.uOwn[5i];
if (_e412 > 0f) {
let _e414 = (*d_3)[1u];
let _e415 = (*y);
let _e418 = (*rr);
phi_5190_ = mix(_e409, (0.34f * atan2((_e414 - (0.3f * _e415)), _e418)), _e412);
} else {
phi_5190_ = _e409;
}
let _e423 = phi_5190_;
return _e423;
}
fn pdFold_f(q_3: ptr<function, vec2<f32>>) -> f32 {
let _e400 = (*q_3)[0u];
let _e402 = (*q_3)[0u];
let _e405 = (*q_3)[1u];
let _e411 = (*q_3)[1u];
let _e415 = given.uTime;
let _e421 = (*q_3)[0u];
return (sin(((((_e400 * 9f) + (1.6f * sin(((_e402 * 2.3f) + (0.4f * _e405))))) + (0.5f * _e411)) + (0.25f * sin((_e415 * 0.13f))))) + (0.35f * sin(((_e421 * 21f) + 2f))));
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_109: vec2<f32>;
var param_110: f32;
var phi_5145_: f32;
var phi_5144_: f32;
var phi_5143_: i32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
phi_5145_ = 0.5f;
phi_5144_ = 0f;
phi_5143_ = 0i;
loop {
let _e402 = phi_5145_;
let _e404 = phi_5144_;
let _e406 = phi_5143_;
local_6 = _e404;
if (_e406 < 5i) {
let _e408 = (*p_4);
param_109 = _e408;
let _e409 = noise_f((&param_109));
param_110 = 0.5f;
let _e412 = rot_f((&param_110));
let _e413 = (*p_4);
(*p_4) = (((_e412 * _e413) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_7 = (_e402 * 0.5f);
local_8 = (_e404 + (_e402 * _e409));
continue;
} else {
break;
}
continuing {
let _e423 = local_7;
phi_5145_ = _e423;
let _e426 = local_8;
phi_5144_ = _e426;
phi_5143_ = (_e406 + 1i);
}
}
let _e420 = local_6;
return _e420;
}
fn hash11_f(n_3: ptr<function, f32>) -> f32 {
let _e399 = (*n_3);
return fract((sin((_e399 * 127.1f)) * 43758.547f));
}
fn pdRoom_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, pf_1: ptr<function, f32>, past: ptr<function, f32>, t_1: ptr<function, f32>, P: ptr<function, vec3<f32>>, N: ptr<function, vec3<f32>>) -> vec3<f32> {
var tw: vec3<f32>;
var eo: vec3<f32>;
var near: vec3<f32>;
var wall: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var d_4: vec3<f32>;
var param_123: vec3<f32>;
var stain: vec3<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: i32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var phi_5192_: vec3<f32>;
var phi_5193_: vec3<f32>;
var phi_2291_: bool;
var phi_5196_: vec3<f32>;
var phi_5194_: f32;
var phi_5198_: vec3<f32>;
var phi_5214_: f32;
var phi_5199_: vec3<f32>;
var phi_5200_: f32;
var phi_5201_: vec2<f32>;
var phi_5202_: vec2<f32>;
var phi_5206_: f32;
var phi_5241_: f32;
var phi_5233_: f32;
var phi_5218_: vec3<f32>;
var phi_5223_: f32;
var phi_5227_: f32;
var phi_5224_: vec3<f32>;
var phi_5220_: i32;
var phi_5258_: vec3<f32>;
var local_9: vec3<f32>;
var phi_5236_: vec3<f32>;
var phi_5248_: f32;
var phi_5235_: vec3<f32>;
var phi_2984_: bool;
var phi_5250_: vec3<f32>;
var phi_5251_: vec3<f32>;
var phi_5252_: f32;
var phi_5253_: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
let _e444 = given.uVar;
let _e448 = given.uOwn[2i];
let _e449 = max(_e448, 0f);
let _e451 = max(-(_e448), 0f);
let _e454 = given.uOwn[3i];
let _e455 = max(_e454, 0f);
let _e456 = pdLo;
let _e457 = pdHi;
let _e458 = (*rd_2);
let _e461 = (*ro_1);
let _e463 = (*rd_2);
let _e464 = (*rd_2);
tw = ((mix(_e456, _e457, step(vec3<f32>(0f, 0f, 0f), _e458)) - _e461) / (_e463 + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (_e464 == vec3<f32>(0f, 0f, 0f))) * 0.00001f)));
let _e471 = tw[0u];
let _e473 = tw[1u];
let _e475 = tw[2u];
(*t_1) = min(_e471, min(_e473, _e475));
let _e478 = (*t_1);
let _e479 = tw[0u];
if (_e478 == _e479) {
let _e482 = (*rd_2)[0u];
phi_5193_ = vec3<f32>(-(sign(_e482)), 0f, 0f);
} else {
let _e486 = (*t_1);
let _e487 = tw[1u];
if (_e486 == _e487) {
let _e490 = (*rd_2)[1u];
phi_5192_ = vec3<f32>(0f, -(sign(_e490)), 0f);
} else {
let _e495 = (*rd_2)[2u];
phi_5192_ = vec3<f32>(0f, 0f, -(sign(_e495)));
}
let _e500 = phi_5192_;
phi_5193_ = _e500;
}
let _e502 = phi_5193_;
(*N) = _e502;
let _e503 = (_e449 > 0f);
if _e503 {
let _e505 = pdC[0u];
let _e507 = pdC[2u];
let _e509 = (*ro_1);
let _e510 = (_e509 - vec3<f32>(_e505, 0.4f, _e507));
let _e511 = (*rd_2);
let _e512 = dot(_e510, _e511);
let _e520 = (-(_e512) + sqrt(max((((_e512 * _e512) - dot(_e510, _e510)) + 13.7f), 0.01f)));
let _e521 = (*rd_2);
let _e527 = (*rd_2)[1u];
let _e528 = (_e527 < 0f);
phi_2291_ = _e528;
if _e528 {
let _e530 = (*ro_1)[1u];
let _e532 = (*rd_2)[1u];
phi_2291_ = ((-(_e530) / _e532) < _e520);
}
let _e536 = phi_2291_;
phi_5196_ = normalize(-((_e510 + (_e521 * _e520))));
phi_5194_ = _e520;
if _e536 {
let _e538 = (*ro_1)[1u];
let _e540 = (*rd_2)[1u];
phi_5196_ = vec3<f32>(0f, 1f, 0f);
phi_5194_ = (-(_e538) / _e540);
}
let _e543 = phi_5196_;
let _e545 = phi_5194_;
let _e546 = (*t_1);
(*t_1) = mix(_e546, _e545, _e449);
let _e548 = (*N);
(*N) = normalize((mix(_e548, _e543, vec3(_e449)) + vec3<f32>(0f, 0.0001f, 0f)));
}
let _e553 = (*ro_1);
let _e554 = (*rd_2);
let _e555 = (*t_1);
(*P) = (_e553 + (_e554 * _e555));
let _e558 = (*t_1);
let _e559 = (*past);
let _e561 = (*pf_1);
let _e563 = min(((_e558 + _e559) * _e561), 0.5f);
let _e565 = (*N)[1u];
let _e566 = (_e565 > 0.5f);
let _e567 = (*P);
let _e568 = pdLo;
let _e570 = pdHi;
let _e571 = (*P);
let _e573 = min((_e567 - _e568), (_e570 - _e571));
phi_5198_ = _e573;
if _e503 {
phi_5198_ = max(_e573, vec3<f32>(0f, 0f, 0f));
}
let _e576 = phi_5198_;
let _e577 = -(_e576);
let _e582 = (*N);
eo = mix((vec3<f32>(1f, 1f, 1f) - (exp((_e577 * 2.2f)) * 0.5f)), vec3<f32>(1f, 1f, 1f), abs(_e582));
let _e586 = eo[0u];
let _e588 = eo[1u];
let _e591 = eo[2u];
let _e592 = ((_e586 * _e588) * _e591);
let _e600 = (*N);
near = mix((vec3<f32>(1f, 1f, 1f) - (exp((_e577 / vec3((0.006f + (1.3f * _e563))))) * 0.6f)), vec3<f32>(1f, 1f, 1f), abs(_e600));
phi_5214_ = _e592;
if _e503 {
let _e603 = near;
near = mix(_e603, vec3<f32>(1f, 1f, 1f), vec3(_e449));
let _e607 = (*P)[1u];
let _e612 = (*N)[1u];
phi_5214_ = mix(_e592, (1f - ((0.4f * exp((_e607 * -2.2f))) * step(_e612, 0.5f))), _e449);
}
let _e618 = phi_5214_;
let _e620 = near[0u];
let _e622 = near[1u];
let _e625 = near[2u];
let _e627 = (*N)[1u];
if (_e627 > 0.5f) {
phi_5199_ = vec3<f32>(0.36f, 0.31f, 0.28f);
} else {
let _e629 = (*N)[1u];
phi_5199_ = select(vec3<f32>(0.66f, 0.65f, 0.64f), vec3<f32>(0.6f, 0.6f, 0.6f), vec3((_e629 < -0.5f)));
}
let _e634 = phi_5199_;
wall = (_e634 * ((_e620 * _e622) * _e625));
if _e566 {
let _e637 = (*P)[2u];
param_111 = 0.01f;
param_112 = 0.1f;
param_113 = _e563;
let _e648 = pdFall_f((&param_111), (&param_112), (&param_113));
let _e651 = wall;
wall = (_e651 * (1f - ((0.45f * (1f - smoothstep(0.003f, (0.003f + (_e563 * 2.5f)), (abs((fract((_e637 * 4.5f)) - 0.5f)) * 0.22222222f)))) * _e648)));
let _e653 = (*P)[2u];
param_114 = floor((_e653 * 4.5f));
let _e656 = hash11_f((&param_114));
let _e659 = wall;
wall = (_e659 * (0.9f + (0.2f * _e656)));
if (_e451 > 0f) {
let _e662 = wall;
let _e663 = (*P);
param_115 = (_e663.xz * 2.3f);
let _e666 = fbm_f((&param_115));
let _e670 = (*P)[0u];
let _e672 = (*P);
param_116 = (_e672.xz * 1.4f);
let _e675 = noise_f((&param_116));
let _e678 = (*P)[2u];
wall = mix(_e662, (vec3<f32>(0.62f, 0.6f, 0.57f) * ((0.75f + (0.4f * _e666)) + (0.12f * sin((((_e670 * 7f) + (3f * _e675)) + (2f * _e678)))))), vec3(_e451));
}
if _e503 {
let _e687 = wall;
let _e688 = (*P);
param_117 = (_e688.xz * 3f);
let _e691 = noise_f((&param_117));
wall = mix(_e687, (vec3<f32>(0.4f, 0.39f, 0.38f) * (0.9f + (0.2f * _e691))), vec3(_e449));
}
if (_e455 > 0f) {
let _e698 = wall;
wall = mix(_e698, mix((_e698 * 2f), vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e455));
}
} else {
let _e703 = (*N)[1u];
if ((_e703 == 0f) && (_e449 == 0f)) {
let _e709 = (*P)[1u];
param_118 = -(_e563);
param_119 = _e563;
param_120 = (abs((_e709 - 0.11f)) - 0.006f);
let _e713 = pdFall_f((&param_118), (&param_119), (&param_120));
let _e716 = wall;
wall = (_e716 * (1f - (0.35f * _e713)));
}
}
let _e718 = (*P);
let _e721 = given.uOwn[6i];
phi_5241_ = _e618;
phi_5233_ = 1f;
phi_5218_ = _e718;
if (_e721 > 0f) {
if _e566 {
let _e723 = (*P);
phi_5202_ = (_e723.xz * vec2<f32>(0.6f, 0.5f));
} else {
if (_e449 > 0.5f) {
let _e728 = (*P)[0u];
let _e730 = pdC[0u];
let _e733 = (*P)[2u];
let _e735 = pdC[2u];
let _e740 = (*P)[1u];
phi_5201_ = vec2<f32>((atan2((_e728 - _e730), (_e733 - _e735)) * 2.6f), _e740);
} else {
let _e743 = (*N)[0u];
if (abs(_e743) > 0.5f) {
let _e747 = (*P)[2u];
phi_5200_ = _e747;
} else {
let _e749 = (*P)[0u];
phi_5200_ = _e749;
}
let _e751 = phi_5200_;
let _e753 = (*P)[1u];
let _e754 = (*N)[1u];
phi_5201_ = vec2<f32>(_e751, (_e753 * select(1f, 0f, (_e754 < -0.5f))));
}
let _e760 = phi_5201_;
phi_5202_ = _e760;
}
let _e762 = phi_5202_;
param_121 = _e762;
let _e763 = pdFold_f((&param_121));
param_122 = (_e762 + vec2<f32>(0.03f, 0f));
let _e765 = pdFold_f((&param_122));
let _e767 = (*N)[0u];
let _e771 = select(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, 0f, 1f), vec3((abs(_e767) > 0.5f)));
let _e772 = (*N);
let _e777 = (_e765 - _e763);
if ((_e449 > 0.5f) && !(_e566)) {
phi_5206_ = 0.6f;
} else {
let _e784 = pdC;
let _e785 = (*P);
let _e788 = pdC;
let _e789 = (*P);
phi_5206_ = (dot((_e784 - _e785), _e771) / (abs(dot((_e788 - _e789), _e771)) + 0.45f));
}
let _e796 = phi_5206_;
let _e800 = clamp((1f - ((((_e777 * 2.8333335f) * _e721) * 0.8f) * _e796)), 0.15f, 1.9f);
phi_5241_ = ((_e618 * (1f - ((0.3f * _e721) * (0.5f - (0.37f * _e763))))) * mix(1f, _e800, 0.55f));
phi_5233_ = _e800;
phi_5218_ = (_e718 + (((_e772 * _e763) * 0.1f) * _e721));
}
let _e810 = phi_5241_;
let _e812 = phi_5233_;
let _e814 = phi_5218_;
let _e815 = pdC;
let _e816 = (_e814 - _e815);
d_4 = _e816;
let _e817 = dot(_e816, _e816);
let _e818 = (*N);
let _e821 = sqrt(_e817);
let _e822 = (abs(dot(_e818, _e816)) / _e821);
param_123 = _e816;
let _e823 = pdLean_f((&param_123));
d_4 = _e823;
let _e825 = length(_e823.xz);
let _e827 = d_4[0u];
let _e829 = d_4[2u];
let _e831 = atan2(_e827, (_e829 + 0.000001f));
let _e833 = (0.3f / max(_e825, 0.05f));
let _e834 = pdSoft;
let _e842 = ((_e834 * (0.4f + (0.3f * _e821))) + (((0.6f * _e563) * _e833) / max(_e822, 0.25f)));
let _e843 = (_e451 > 0f);
phi_5223_ = _e842;
if _e843 {
phi_5223_ = min(_e842, mix(_e842, 0.03f, _e451));
}
let _e847 = phi_5223_;
let _e848 = (6f * _e822);
let _e851 = (_e848 / (1.3f + (0.5f * _e817)));
phi_5227_ = _e851;
if _e843 {
phi_5227_ = mix(_e851, ((_e848 / (1.3f + (0.16f * _e817))) * 1.5f), _e451);
}
let _e858 = phi_5227_;
stain = vec3<f32>(1f, 1f, 1f);
phi_5224_ = vec3<f32>(0f, 0f, 0f);
phi_5220_ = 0i;
loop {
let _e860 = phi_5224_;
let _e862 = phi_5220_;
local_9 = _e860;
local_11 = _e860;
if (_e862 < 4i) {
let _e865 = pdLit[_e862];
phi_5258_ = _e860;
if (_e865 > 0.004f) {
let _e868 = pdTh[_e862];
let _e870 = d_4;
param_124 = _e870;
let _e872 = pdY[_e862];
param_125 = _e872;
param_126 = _e825;
param_127 = _e833;
let _e873 = pdAt_f((&param_124), (&param_125), (&param_126), (&param_127));
param_128 = _e862;
param_129 = (_e831 + _e868);
param_130 = _e873;
param_131 = _e847;
let _e874 = pdSkin_f((&param_128), (&param_129), (&param_130), (&param_131));
let _e876 = pdInk[_e862];
if (_e455 > 0f) {
let _e881 = pdPig[_e862];
let _e883 = pdDeep[_e862];
let _e890 = stain;
stain = (_e890 * mix(vec3<f32>(1f, 1f, 1f), _e881, vec3(((_e874 * _e883) * clamp((_e858 * 1.3f), 0f, 1f)))));
}
phi_5258_ = (_e860 + (_e876 * _e874));
}
let _e893 = phi_5258_;
local_10 = _e893;
continue;
} else {
break;
}
continuing {
let _e1101 = local_10;
phi_5224_ = _e1101;
phi_5220_ = (_e862 + 1i);
}
}
let _e896 = given.uHits;
phi_5248_ = 0f;
let _e1109 = local_11;
phi_5235_ = _e1109;
if (_e896 > 0.01f) {
let _e898 = d_4;
param_132 = _e898;
param_133 = 0f;
param_134 = _e825;
param_135 = _e833;
let _e899 = pdAt_f((&param_132), (&param_133), (&param_134), (&param_135));
let _e902 = given.uOwn[7i];
param_136 = _e831;
param_137 = _e899;
param_138 = (_e847 + (0.012f * max(-(_e902), 0f)));
let _e907 = pdHoop_f((&param_136), (&param_137), (&param_138));
let _e909 = pdInk[4i];
let _e912 = local_9;
let _e913 = (_e912 + (_e909 * _e907));
let _e915 = d_4[1u];
let _e919 = (_e825 / max((_e915 * -0.53f), 0.1f));
let _e920 = (*N)[1u];
phi_5236_ = _e913;
if (_e920 > 0.5f) {
let _e922 = pdInk[4i];
param_139 = 0.9f;
param_140 = 1.06f;
param_141 = _e919;
let _e927 = pdFall_f((&param_139), (&param_140), (&param_141));
phi_5236_ = (_e913 + (((((_e922 * _e896) * 0.32f) * _e919) * _e919) * _e927));
}
let _e931 = phi_5236_;
phi_5248_ = _e907;
phi_5235_ = _e931;
}
let _e933 = phi_5248_;
let _e935 = phi_5235_;
let _e938 = pdAll;
let _e941 = given.uLow;
let _e945 = given.uMic;
let _e949 = given.uSpace;
let _e960 = wall;
let _e965 = (_e960 * (((_e935 * (_e858 * _e812)) * 1.15f) + ((((((_e938 * vec3<f32>(1.16f, 0.93f, 0.74f)) * (((0.042f + (0.05f * _e941)) + (0.06f * _e945)) + (0.04f * _e949))) * 13f) / vec3((3f + (_e817 * (1f + (0.09f * _e817)))))) + vec3<f32>(0.005f, 0.008f, 0.017f)) * _e810)));
let _e966 = !((_e444 > 0.5f));
phi_2984_ = _e966;
if _e966 {
let _e967 = (*N)[1u];
phi_2984_ = (_e967 > 0.5f);
}
let _e970 = phi_2984_;
phi_5250_ = _e965;
if _e970 {
let _e972 = (*P);
let _e974 = pdC;
let _e984 = given.uOwn[5i];
phi_5250_ = (_e965 * mix(((smoothstep(-(_e563), _e563, (length((_e972.xz - _e974.xz)) - 0.15f)) * 0.97f) + 0.03f), 1f, max(-(_e984), 0f)));
}
let _e990 = phi_5250_;
phi_5251_ = _e990;
if (_e455 > 0f) {
let _e992 = (*N);
let _e1000 = wall;
let _e1004 = (*P);
let _e1005 = pdC;
let _e1014 = stain;
let _e1017 = given.uKind[4i];
let _e1023 = stain[0u];
let _e1025 = stain[0u];
let _e1035 = (*P);
let _e1037 = pdC;
let _e1040 = (*P);
let _e1042 = pdC;
let _e1045 = dot((_e1035.xz - _e1037.xz), (_e1040.xz - _e1042.xz));
let _e1050 = (*N)[1u];
let _e1055 = given.uOwn[5i];
let _e1063 = given.uLevel;
phi_5251_ = mix(_e990, (((((((vec3<f32>(1.3f, 1.27f, 1.2f) * (0.72f + (0.28f * dot(_e992, vec3<f32>(0.3478328f, 0.7950464f, -0.496904f))))) * (0.45f + (0.55f * _e810))) * mix(vec3<f32>(1f, 1f, 1f), (_e1000 * 1.4f), vec3<f32>(0.75f, 0.75f, 0.75f))) * (1f - (((0.1f * length((_e1004 - _e1005))) * (1f - _e451)) * 0.5f))) * (_e1014 * mix(vec3<f32>(1f, 1f, 1f), ((_e1017 * _e1017) * 0.8f), vec3((clamp((_e896 * 1.3f), 0f, 1f) * max(_e933, (((0.5f * _e1023) * step(_e1025, 0.97f)) * 0.4f))))))) * (1f - (((0.45f * exp((_e1045 * -4f))) * step(0.5f, _e1050)) * (1f - max(-(_e1055), 0f))))) * (0.92f + (0.12f * _e1063))), vec3(_e455));
}
let _e1070 = phi_5251_;
phi_5253_ = _e1070;
if _e843 {
let _e1071 = (*rd_2);
param_142 = _e1071;
let _e1072 = pdSky_f((&param_142));
if _e566 {
let _e1073 = (*t_1);
phi_5252_ = smoothstep(5f, 24f, _e1073);
} else {
phi_5252_ = 1f;
}
let _e1076 = phi_5252_;
phi_5253_ = mix(_e1070, _e1072, vec3((_e451 * _e1076)));
}
let _e1081 = phi_5253_;
return _e1081;
}
fn pdRich_f(c_6: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
let _e400 = (*c_6);
let _e403 = (*c_6);
let _e404 = (*k_3);
return max(mix(vec3(dot(_e400, vec3<f32>(0.3f, 0.59f, 0.11f))), _e403, vec3(_e404)), vec3<f32>(0f, 0f, 0f));
}
fn pdPlace_f() {
var lv: array<f32, 5>;
var wt: array<f32, 5>;
var c_7: vec3<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var phi_5146_: i32;
var phi_5147_: i32;
var phi_5148_: i32;
var phi_5149_: f32;
var phi_5150_: i32;
var phi_5151_: f32;
var phi_5152_: f32;
let _e404 = given.uDrone;
let _e406 = given.uPad;
let _e408 = given.uTexture;
let _e410 = given.uPhrase;
let _e412 = given.uHits;
lv = array<f32, 5>(_e404, _e406, _e408, _e410, _e412);
pdY = array<f32, 4>(-0.06f, 0.2f, -0.25f, 0.08f);
pdTh = array<f32, 4>(0f, 1.1f, 2.3f, 4f);
wt = array<f32, 5>(1.15f, 0.55f, 0.36f, 0.65f, 1f);
pdAll = vec3<f32>(0f, 0f, 0f);
phi_5146_ = 0i;
loop {
let _e415 = phi_5146_;
if (_e415 < 5i) {
let _e419 = given.uKind[_e415];
param_143 = _e419;
param_144 = 0.9f;
let _e420 = pdRich_f((&param_143), (&param_144));
let _e422 = (_e420 * (_e420 * vec3<f32>(1.12f, 0.96f, 0.82f)));
c_7 = _e422;
let _e424 = c_7[0u];
let _e426 = c_7[1u];
let _e428 = c_7[2u];
let _e433 = (_e422 / vec3((0.25f + max(_e424, max(_e426, _e428)))));
c_7 = _e433;
let _e436 = lv[_e415];
let _e438 = lv[_e415];
let _e443 = given.uEnergy;
let _e449 = wt[_e415];
pdInk[_e415] = ((((((_e433 + vec3<f32>(0.1f, 0.07f, 0.04f)) * _e436) * (0.35f + (0.65f * _e438))) * (0.8f + (0.8f * _e443))) * 1.35f) * _e449);
continue;
} else {
break;
}
continuing {
phi_5146_ = (_e415 + 1i);
}
}
let _e454 = given.uCue;
let _e462 = pdInk[0i];
pdInk[0i] = (_e462 + ((vec3<f32>(1f, 0.66f, 0.33f) * (0.5f + (0.5f * _e454))) * (1f - (0.45f * _e404))));
let _e465 = given.uKeys;
let _e468 = given.uHigh;
let _e473 = pdInk[2i];
pdInk[2i] = (_e473 + (vec3<f32>(0.95f, 0.75f, 0.5f) * ((0.6f * _e465) + (0.2f * _e468))));
let _e476 = pdInk[4i];
pdInk[4i] = (_e476 * 1.7f);
phi_5147_ = 0i;
loop {
let _e479 = phi_5147_;
if (_e479 < 4i) {
let _e483 = pdInk[_e479][0u];
let _e486 = pdInk[_e479][1u];
let _e489 = pdInk[_e479][2u];
pdLit[_e479] = max(_e483, max(_e486, _e489));
continue;
} else {
break;
}
continuing {
phi_5147_ = (_e479 + 1i);
}
}
phi_5148_ = 0i;
loop {
let _e495 = phi_5148_;
if (_e495 < 5i) {
let _e498 = pdInk[_e495];
let _e502 = pdAll;
pdAll = (_e502 + (_e498 * select(0.3f, 0.12f, (_e495 == 4i))));
continue;
} else {
break;
}
continuing {
phi_5148_ = (_e495 + 1i);
}
}
let _e506 = pdAll[0u];
let _e508 = pdAll[1u];
let _e510 = pdAll[2u];
let _e515 = pdAll;
pdAll = (_e515 / vec3((1f + (0.5f * max(_e506, max(_e508, _e510))))));
let _e522 = given.uTime;
let _e527 = ((0.012f * sin((_e522 * 0.11f))) + (0.1f * ((4f * _e454) * (1f - _e454))));
pdTip = vec2<f32>(cos(_e527), sin(_e527));
let _e532 = given.uTravel;
pdTurn = (fract((vec2<f32>(0.0062f, -0.0047f) * _e532)) * 6.2831855f);
let _e538 = given.uOwn[0i];
if (_e538 == 0f) {
phi_5149_ = 1f;
} else {
phi_5149_ = exp2((_e538 * select(1.3f, 0.9f, (_e538 > 0f))));
}
let _e545 = phi_5149_;
pdM = _e545;
let _e548 = given.uOwn[5i];
pdSink = ((max(-(_e548), 0f) * _e522) * 0.012f);
let _e555 = given.uOwn[3i];
if (_e555 > 0f) {
phi_5150_ = 0i;
loop {
let _e558 = phi_5150_;
if (_e558 < 4i) {
let _e562 = given.uKind[_e558];
pdPig[_e558] = (_e562 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e562 * 0.75f)));
let _e568 = lv[_e558];
let _e572 = given.uEnergy;
if (_e558 == 0i) {
phi_5152_ = 0.3f;
} else {
if (_e558 == 2i) {
phi_5151_ = (0.3f * _e468);
} else {
phi_5151_ = 0f;
}
let _e583 = phi_5151_;
phi_5152_ = _e583;
}
let _e585 = phi_5152_;
pdDeep[_e558] = clamp((((0.14f + ((0.95f * sqrt(_e568)) * (0.7f + (0.4f * _e572)))) + (0.3f * _e412)) + _e585), 0f, 1f);
continue;
} else {
break;
}
continuing {
phi_5150_ = (_e558 + 1i);
}
}
}
let _e591 = given.uTone;
let _e594 = given.uSpace;
pdSoft = (mix(0.005f, 0.0015f, _e591) * (0.8f + (0.4f * _e594)));
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var N_1: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var slope: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var r_3: vec3<f32>;
var param_157: vec3<f32>;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var X: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: f32;
var param_179: vec3<f32>;
var phi_5331_: vec3<f32>;
var phi_5325_: f32;
var phi_5320_: f32;
var phi_5314_: f32;
var phi_5315_: f32;
var phi_5334_: vec3<f32>;
var phi_5332_: vec3<f32>;
var phi_5337_: vec3<f32>;
var phi_5336_: vec3<f32>;
var phi_4050_: bool;
var phi_5345_: vec3<f32>;
var phi_5346_: vec3<f32>;
var phi_5343_: i32;
var phi_5356_: f32;
var local_12: vec3<f32>;
var phi_5347_: vec3<f32>;
var phi_4512_: bool;
var phi_5355_: vec3<f32>;
var local_13: vec3<f32>;
pdPlace_f();
let _e439 = given.uVar;
let _e440 = (_e439 > 0.5f);
if _e440 {
pdLo = vec3<f32>(-2.6f, 0f, -4.5f);
pdHi = vec3<f32>(4.6f, 3.9f, 2.6f);
pdC = vec3<f32>(-0.2f, 1.9f, -0.95f);
phi_5331_ = vec3<f32>(2.2f, 1.2f, -2.6f);
phi_5325_ = 0.13f;
phi_5320_ = -0.8f;
} else {
pdLo = vec3<f32>(-2.6f, 0f, -4.5f);
pdHi = vec3<f32>(2.6f, 3.1f, 2.6f);
pdC = vec3<f32>(0.3f, 1.25f, -1.1f);
phi_5331_ = vec3<f32>(-2.3f, 1.5f, -2.5f);
phi_5325_ = -0.03f;
phi_5320_ = 0.95f;
}
let _e442 = phi_5331_;
let _e444 = phi_5325_;
let _e446 = phi_5320_;
if _e440 {
let _e449 = given.uOwn[2i];
let _e454 = pdC[1u];
pdC[1u] = (_e454 - (0.85f * max(-(_e449), 0f)));
}
let _e458 = given.uOwn[2i];
let _e459 = (_e458 < 0f);
if _e459 {
let _e462 = (1f + ((14f * _e458) * _e458));
let _e464 = pdHi[1u];
pdHi[1u] = (_e464 * _e462);
let _e466 = pdC;
let _e468 = pdLo;
let _e470 = pdC;
let _e474 = (_e466.xz + ((_e468.xz - _e470.xz) * _e462));
pdLo[0u] = _e474.x;
pdLo[2u] = _e474.y;
let _e479 = pdC;
let _e481 = pdHi;
let _e483 = pdC;
let _e487 = (_e479.xz + ((_e481.xz - _e483.xz) * _e462));
pdHi[0u] = _e487.x;
pdHi[2u] = _e487.y;
}
if _e440 {
if _e459 {
phi_5314_ = 2f;
} else {
let _e493 = pdHi[1u];
let _e495 = pdC[1u];
phi_5314_ = (_e493 - _e495);
}
let _e498 = phi_5314_;
phi_5315_ = _e498;
} else {
let _e500 = pdC[1u];
phi_5315_ = -(_e500);
}
let _e503 = phi_5315_;
pdPiv = vec3<f32>(0f, _e503, 0f);
let _e505 = sin(_e446);
let _e506 = cos(_e446);
let _e507 = vec3<f32>(_e505, 0f, _e506);
let _e512 = (*p_5)[0u];
let _e516 = (*p_5)[1u];
let _e523 = given.uOwn[4i];
phi_5337_ = normalize((((_e507 * 0.8f) + (vec3<f32>(_e506, 0f, -(_e505)) * _e512)) + vec3<f32>(0f, (_e516 + _e444), 0f)));
phi_5336_ = _e442;
if (_e523 != 0f) {
if (_e523 > 0f) {
let _e526 = pdC;
let _e530 = pdC;
phi_5334_ = ((_e530 * vec3<f32>(1f, 0.1f, 1f)) + vec3<f32>(0.1f, 0f, 0.1f));
phi_5332_ = (_e526 + select(vec3<f32>(-0.75f, 3.3f, -0.9f), vec3<f32>(0.9f, 2.75f, -0.9f), vec3(_e440)));
} else {
let _e533 = pdC;
let _e534 = vec3(_e440);
let _e537 = pdC;
phi_5334_ = (_e537 + select(vec3<f32>(-0.16f, 0.02f, 0.26f), vec3<f32>(0.24f, 0f, 0.18f), _e534));
phi_5332_ = (_e533 + select(vec3<f32>(-1.22f, 0.16f, -0.62f), vec3<f32>(1f, -0.28f, -1.02f), _e534));
}
let _e541 = phi_5334_;
let _e543 = phi_5332_;
let _e544 = abs(_e523);
let _e545 = vec3(_e544);
let _e550 = normalize(mix(_e507, normalize((_e541 - _e543)), _e545));
let _e552 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e550));
let _e554 = (*p_5)[0u];
let _e558 = (*p_5)[1u];
phi_5337_ = normalize((((_e550 * 0.8f) + (_e552 * _e554)) + (cross(_e550, _e552) * (_e558 + (_e444 * (1f - _e544))))));
phi_5336_ = mix(_e442, _e543, _e545);
}
let _e566 = phi_5337_;
let _e568 = phi_5336_;
let _e571 = given.uRes[1u];
let _e573 = (1.25f / _e571);
param_145 = _e568;
param_146 = _e566;
param_147 = _e573;
param_148 = 0f;
let _e574 = pdRoom_f((&param_145), (&param_146), (&param_147), (&param_148), (&param_149), (&param_150), (&param_151));
let _e575 = param_149;
let _e576 = param_150;
let _e577 = param_151;
N_1 = _e577;
let _e580 = given.uOwn[6i];
let _e581 = (_e580 < 0f);
phi_4050_ = _e581;
if _e581 {
let _e583 = N_1[1u];
phi_4050_ = (_e583 > 0.5f);
}
let _e586 = phi_4050_;
phi_5345_ = _e574;
if _e586 {
let _e589 = exp((_e575 * -0.22f));
let _e594 = given.uTime;
let _e599 = ((_e576.xz * 2.6f) + vec2<f32>((_e594 * 0.07f), (_e594 * -0.05f)));
param_152 = _e599;
let _e600 = noise_f((&param_152));
let _e604 = ((_e599 * 2.7f) - vec2((_e594 * 0.11f)));
param_153 = _e604;
let _e605 = noise_f((&param_153));
param_154 = (_e599 + vec2<f32>(0.12f, 0f));
let _e607 = noise_f((&param_154));
param_155 = (_e599 + vec2<f32>(0f, 0.12f));
let _e610 = noise_f((&param_155));
param_156 = (_e604 + vec2<f32>(0.2f, 0f));
let _e615 = noise_f((&param_156));
slope = ((vec2<f32>((_e600 - _e607), (_e600 - _e610)) * 0.5f) + (vec2<f32>((_e605 - _e615), 0f) * 0.12f));
let _e621 = slope[0u];
let _e624 = slope[1u];
let _e627 = normalize(vec3<f32>((_e621 * _e589), 1f, (_e624 * _e589)));
r_3 = reflect(_e566, _e627);
let _e630 = r_3[1u];
r_3[1u] = max(_e630, 0.004f);
param_157 = (_e576 + vec3<f32>(0f, 0.01f, 0f));
let _e633 = r_3;
param_158 = _e633;
param_159 = _e573;
param_160 = _e575;
let _e634 = pdRoom_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
let _e635 = param_161;
param_164 = _e634;
param_165 = _e576;
let _e636 = r_3;
param_166 = _e636;
param_167 = _e635;
param_168 = _e573;
let _e637 = pdDrum_f((&param_164), (&param_165), (&param_166), (&param_167), (&param_168));
phi_5345_ = mix(_e574, ((_e574 * mix(0.22f, 0.16f, max(-(_e458), 0f))) + ((_e637 * (0.5f + (0.5f * pow((1f - clamp(dot(_e627, -(_e566)), 0f, 1f)), 4f)))) * vec3<f32>(0.9f, 0.97f, 1f))), vec3(-(_e580)));
}
let _e655 = phi_5345_;
let _e658 = given.uOwn[3i];
phi_5347_ = _e655;
if (_e658 < 0f) {
let _e660 = pdC;
let _e661 = (_e568 - _e660);
let _e662 = dot(_e661, _e566);
let _e663 = -(_e662);
let _e667 = max(length((_e661 + (_e566 * _e663))), 0.14f);
let _e669 = atan((_e662 / _e667));
let _e673 = atan(((min(_e575, 20f) - _e663) / _e667));
let _e675 = gl_FragCoord_1[0u];
let _e677 = gl_FragCoord_1[1u];
let _e679 = gl_FragCoord_1;
param_169 = select(29f, 24f, _e440);
let _e690 = pdN_f((&param_169));
let _e691 = pdM;
phi_5346_ = vec3<f32>(0f, 0f, 0f);
phi_5343_ = 0i;
loop {
let _e694 = phi_5346_;
let _e696 = phi_5343_;
local_12 = _e694;
if (_e696 < 22i) {
let _e709 = (_e661 + (_e566 * (_e663 + (_e667 * tan(mix(_e669, _e673, (((f32(_e696) + 0.5f) + (0.5f * (fract((52.982918f * fract(dot(vec4<f32>(_e675, (_e571 - _e677), _e679.z, _e679.w).xy, vec2<f32>(0.06711056f, 0.00583715f))))) - 0.5f))) * 0.045454547f)))))));
X = _e709;
let _e711 = length(_e709.xz);
let _e713 = X[1u];
let _e716 = ((_e713 * 0.3f) / max(_e711, 0.05f));
let _e718 = X[0u];
let _e720 = X[2u];
let _e724 = pdTurn[0u];
let _e725 = (atan2(_e718, (_e720 + 0.000001f)) + _e724);
let _e726 = pdTurn[0u];
let _e729 = pdTurn[1u];
param_170 = ((_e725 - _e726) + _e729);
param_171 = 4f;
let _e731 = pdCell_f((&param_170), (&param_171));
let _e732 = abs(_e716);
let _e733 = step(0.17f, _e732);
let _e737 = vec2<f32>(_e731, (_e732 - (_e733 * 0.32f)));
if _e440 {
phi_5356_ = cos(((_e725 * _e690) + (_e716 * 24f)));
} else {
phi_5356_ = (cos((_e725 * _e690)) * cos(((3.1415927f * _e716) / (0.057f / _e691))));
}
let _e749 = phi_5356_;
let _e751 = pdInk[0i];
let _e761 = pdInk[1i];
let _e763 = pdInk[3i];
let _e774 = X[1u];
local_13 = (_e694 + ((((((_e751 * smoothstep(0f, 0.9f, _e749)) * smoothstep(0f, 0.5f, (1.1f - (dot(_e737, _e737) * 30f)))) * 1.8f) + (((_e761 + _e763) * smoothstep(0.55f, 1f, cos((((_e725 * 7f) - (_e716 * 9f)) + 2f)))) * 0.8f)) * smoothstep(0.285f, 0.39f, length(vec2<f32>(_e711, (0.5f * _e774))))) * (1f - smoothstep(0.46f, 0.56f, _e732))));
continue;
} else {
break;
}
continuing {
let _e874 = local_13;
phi_5346_ = _e874;
phi_5343_ = (_e696 + 1i);
}
}
let _e785 = (*p_5)[0u];
let _e788 = given.uTime;
let _e791 = (*p_5)[1u];
param_172 = vec2<f32>(((_e785 * 2.4f) - (_e788 * 0.03f)), ((_e791 * 2.4f) - (_e788 * 0.05f)));
let _e796 = noise_f((&param_172));
let _e799 = (*p_5)[0u];
let _e803 = (*p_5)[1u];
param_173 = vec2<f32>(((_e799 * 6f) + (_e788 * 0.04f)), ((_e803 * 5f) - (_e788 * 0.07f)));
let _e808 = noise_f((&param_173));
let _e816 = local_12;
let _e822 = pdAll;
phi_5347_ = ((_e655 * (1f + (0.45f * _e658))) + ((((((_e816 * (_e673 - _e669)) / vec3((_e667 * 22f))) * 0.4f) + ((_e822 * 0.035f) / vec3((0.4f + _e667)))) * ((0.4f + (_e796 * 0.7f)) + (0.35f * _e808))) * -(_e658)));
}
let _e833 = phi_5347_;
param_174 = _e833;
param_175 = _e568;
param_176 = _e566;
param_177 = _e575;
param_178 = _e573;
let _e834 = pdDrum_f((&param_174), (&param_175), (&param_176), (&param_177), (&param_178));
let _e837 = given.uOwn[5i];
let _e838 = (_e837 < 0f);
phi_4512_ = _e838;
if _e838 {
phi_4512_ = (_e658 <= 0f);
}
let _e841 = phi_4512_;
phi_5355_ = _e834;
if _e841 {
let _e842 = pdC;
let _e843 = (_e568 - _e842);
let _e847 = (_e843 + (_e566 * -(dot(_e843, _e566))));
let _e849 = pdAll;
phi_5355_ = (_e834 + (((_e849 * 0.006f) * -(_e837)) / vec3((0.004f + dot(_e847, _e847)))));
}
let _e858 = phi_5355_;
param_179 = (_e858 * 1.3f);
let _e860 = screenOf_f((&param_179));
return _e860;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_180: f32;
var phi_5362_: f32;
let _e402 = given.uStand[0u];
param_180 = _e402;
let _e403 = rot_f((&param_180));
let _e404 = (*p_6);
(*p_6) = (_e403 * _e404);
let _e408 = given.uBend[0u];
if (_e408 > 1.5f) {
let _e410 = (6.2831855f / _e408);
let _e411 = (*p_6);
let _e412 = length(_e411);
if (_e412 > 0.00001f) {
let _e415 = (*p_6)[1u];
let _e417 = (*p_6)[0u];
phi_5362_ = atan2(_e415, _e417);
} else {
phi_5362_ = 0f;
}
let _e420 = phi_5362_;
let _e427 = abs(((_e420 - (floor((_e420 / _e410)) * _e410)) - (3.1415927f / _e408)));
(*p_6) = (vec2<f32>(cos(_e427), sin(_e427)) * _e412);
}
let _e434 = given.uBend[1u];
let _e436 = (*p_6);
let _e437 = (*p_6);
let _e442 = (*p_6);
(*p_6) = (_e442 * max(0.2f, (1f + ((0.55f * _e434) * dot(_e436, _e437)))));
let _e446 = given.uBend[2u];
let _e449 = (*p_6)[1u];
let _e452 = given.uTime;
let _e456 = (*p_6)[1u];
let _e464 = (*p_6)[0u];
let _e469 = (*p_6)[0u];
let _e478 = (*p_6);
(*p_6) = (_e478 + (vec2<f32>((sin(((_e449 * 9f) + (_e452 * 0.53f))) + (0.6f * sin(((_e456 * 21f) - (_e452 * 0.71f))))), (sin(((_e464 * 8f) - (_e452 * 0.47f))) + (0.6f * sin(((_e469 * 19f) + (_e452 * 0.67f)))))) * (0.02f * _e446)));
let _e480 = (*p_6);
let _e483 = given.uStand[3u];
let _e487 = given.uStand;
return ((_e480 / vec2(_e483)) + _e487.yz);
}
fn main_1() {
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: vec2<f32>;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: vec2<f32>;
var phi_5141_: vec2<f32>;
var phi_5142_: vec3<f32>;
let _e407 = gl_FragCoord_1[0u];
let _e410 = given.uRes[1u];
let _e412 = gl_FragCoord_1[1u];
let _e414 = gl_FragCoord_1;
let _e419 = vec4<f32>(_e407, (_e410 - _e412), _e414.z, _e414.w).xy;
let _e421 = given.uRes;
let _e425 = ((_e419 - (_e421 * 0.5f)) / vec2(_e410));
let _e427 = given.uSize;
let _e430 = (_e425 / vec2((0.5f + _e427)));
let _e432 = given.uWorld;
let _e433 = (_e432 > 0.5f);
phi_5141_ = _e430;
if _e433 {
param_181 = _e430;
let _e434 = worldStand_f((&param_181));
phi_5141_ = _e434;
}
let _e436 = phi_5141_;
param_182 = _e436;
let _e437 = render_f((&param_182));
let _e438 = max(_e437, vec3<f32>(0f, 0f, 0f));
phi_5142_ = _e438;
if _e433 {
param_183 = _e438;
param_184 = _e425;
let _e439 = worldColour_f((&param_183), (&param_184));
phi_5142_ = _e439;
}
let _e441 = phi_5142_;
param_185 = _e441;
let _e443 = given.uHue;
param_186 = _e443;
let _e444 = hueShift_f((&param_185), (&param_186));
param_187 = _e444;
let _e445 = grade_f((&param_187));
let _e447 = given.uTime;
param_188 = (_e419 + vec2((fract(_e447) * 91.7f)));
let _e452 = hash21_f((&param_188));
let _e457 = clamp((_e445 + vec3(((_e452 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e457.x, _e457.y, _e457.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
