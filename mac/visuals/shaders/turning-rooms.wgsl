const table_0: array<vec3<f32>, 7> = array<vec3<f32>, 7>(vec3<f32>(0f, 0f, 0f), vec3<f32>(-0.165f, 0f, 0.17f), vec3<f32>(0.165f, 0f, 0.17f), vec3<f32>(-0.165f, -0.15f, -0.17f), vec3<f32>(0.165f, -0.15f, -0.17f), vec3<f32>(0f, 0.27f, 0.17f), vec3<f32>(0f, 0.14f, 0.17f));
const table_1: array<vec3<f32>, 7> = array<vec3<f32>, 7>(vec3<f32>(0.185f, 0.018f, 0.19f), vec3<f32>(0.018f, 0.31f, 0.018f), vec3<f32>(0.018f, 0.31f, 0.018f), vec3<f32>(0.018f, 0.16f, 0.018f), vec3<f32>(0.018f, 0.16f, 0.018f), vec3<f32>(0.15f, 0.035f, 0.012f), vec3<f32>(0.15f, 0.022f, 0.012f));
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
var<private> trPx: f32;
var<private> trS: vec3<f32>;
var<private> trHull: vec3<f32>;
var<private> trHullBy: vec3<f32>;
var<private> trChairMid: vec3<f32>;
var<private> trBar: vec2<f32>;
var<private> trDay: vec3<f32>;
var<private> trMore: vec3<f32>;
var<private> trW: f32;
var<private> trWin: vec4<f32>;
var<private> trSoft: f32;
var<private> trWide: f32;
var<private> trD: f32;
var<private> trBeam: f32;
var<private> trAmb: vec3<f32>;
var<private> trSun: vec3<f32>;
var<private> trFar: f32;
var<private> trChair: bool;
var<private> trGlow: vec3<f32>;
var<private> trPaint: vec3<f32>;
var<private> trAir: vec3<f32>;
var<private> trL: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e459 = (*p);
(*p) = fract((_e459 * vec2<f32>(105.354f, 406.228f)));
let _e462 = (*p);
let _e463 = (*p);
let _e466 = (*p);
(*p) = (_e466 + vec2(dot(_e462, (_e463 + vec2<f32>(47.04f, 47.04f)))));
let _e470 = (*p)[0u];
let _e472 = (*p)[1u];
return fract((_e470 * _e472));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e459 = (*c);
let _e467 = (*c)[2u];
let _e471 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e459.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e471)) * _e467);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e461 = (*c_1);
let _e466 = (*c_1);
let _e472 = (*c_1)[2u];
let _e474 = (*c_1)[1u];
let _e477 = mix(vec4<f32>(_e461.z, _e461.y, -1f, 0.6666667f), vec4<f32>(_e466.y, _e466.z, 0f, -0.33333334f), vec4(step(_e472, _e474)));
q = _e477;
let _e480 = (*c_1)[0u];
let _e485 = (*c_1)[0u];
let _e490 = q[0u];
let _e491 = (*c_1)[0u];
r = mix(vec4<f32>(_e477.x, _e477.y, _e477.w, _e480), vec4<f32>(_e485, _e477.y, _e477.z, _e477.x), vec4(step(_e490, _e491)));
let _e496 = r[0u];
let _e498 = r[3u];
let _e500 = r[1u];
let _e502 = (_e496 - min(_e498, _e500));
let _e504 = r[2u];
let _e505 = r[3u];
let _e506 = r[1u];
let _e513 = r[0u];
let _e516 = r[0u];
return vec3<f32>(abs((_e504 + ((_e505 - _e506) / ((6f * _e502) + 0.000001f)))), (_e502 / (_e513 + 0.000001f)), _e516);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5643_: bool;
let _e463 = given.uCalm;
let _e464 = (_e463 <= 0f);
phi_5643_ = _e464;
if _e464 {
let _e466 = given.uPull;
phi_5643_ = (_e466 <= 0f);
}
let _e469 = phi_5643_;
if _e469 {
let _e470 = (*c_2);
return _e470;
}
let _e471 = (*c_2);
param = _e471;
let _e472 = gradeToHsv_f((&param));
h = _e472;
let _e474 = given.uArcMid;
let _e476 = given.uArcWide;
let _e478 = h[0u];
let _e486 = h[1u];
let _e489 = h[2u];
param_1 = vec3<f32>(fract((_e474 + (_e476 * sin((6.2831855f * (_e478 - 0.32f)))))), (_e486 * 0.9f), _e489);
let _e491 = gradeToRgb_f((&param_1));
let _e492 = (*c_2);
let _e494 = given.uPull;
(*c_2) = mix(_e492, _e491, vec3(_e494));
let _e497 = (*c_2);
let _e499 = (*c_2);
(*c_2) = mix(_e499, vec3(dot(_e497, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e463));
let _e503 = min(_e463, 0.5f);
let _e504 = (*c_2);
return ((_e504 * (1f - (0.2f * _e503))) + vec3((0.024f * _e503)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e460 = (*turn);
let _e461 = (_e460 * 6.2831855f);
let _e462 = cos(_e461);
let _e463 = (*c_3);
let _e465 = (*c_3);
let _e470 = (*c_3);
return (((_e463 * _e462) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e465) * sin(_e461))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e470)) * (1f - _e462)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e459 = (*c_4);
return dot(_e459, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6483_: f32;
var phi_6484_: vec3<f32>;
var phi_6485_: f32;
let _e463 = (*c_5);
let _e467 = given.uTouch[0u];
(*c_5) = (min(_e463, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e467)));
let _e471 = (*c_5);
let _e474 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e471, vec3((1f + (select(1.1f, 0.7f, (_e474 < 0f)) * _e474)))), vec3<f32>(0f, 0f, 0f));
let _e482 = (*c_5);
param_2 = _e482;
let _e483 = worldLight_f((&param_2));
let _e486 = given.uTouch[3u];
phi_6483_ = _e483;
if (_e486 > 0f) {
let _e488 = (*c_5);
(*c_5) = max((_e488 + vec3((_e486 * (1f - (2f * min(_e483, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e496 = (*c_5);
param_3 = _e496;
let _e497 = worldLight_f((&param_3));
phi_6483_ = _e497;
}
let _e499 = phi_6483_;
let _e501 = given.uToned;
if (_e501 > 0f) {
let _e503 = clamp(_e499, 0f, 1f);
if (_e503 < 0.5f) {
let _e507 = given.uTones[0i];
let _e510 = given.uTones[1i];
phi_6484_ = mix(_e507, _e510, vec3(smoothstep(0f, 0.5f, _e503)));
} else {
let _e516 = given.uTones[1i];
let _e519 = given.uTones[2i];
phi_6484_ = mix(_e516, _e519, vec3(smoothstep(0.5f, 1f, _e503)));
}
let _e524 = phi_6484_;
let _e525 = (*c_5);
(*c_5) = mix(_e525, _e524, vec3(_e501));
}
let _e528 = (*c_5);
param_4 = _e528;
let _e529 = worldLight_f((&param_4));
let _e531 = (*c_5);
let _e534 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e529), _e531, vec3((1f + (select(1.2f, 1f, (_e534 < 0f)) * _e534)))), vec3<f32>(0f, 0f, 0f));
let _e544 = given.uMist[3u];
if (_e544 > 0f) {
let _e547 = (*p_1)[1u];
let _e549 = clamp((0.5f + _e547), 0f, 1f);
let _e551 = given.uMistFrom;
if (_e551 < 0f) {
phi_6485_ = mix(1f, (1f - _e549), -(_e551));
} else {
phi_6485_ = mix(1f, _e549, _e551);
}
let _e558 = phi_6485_;
let _e559 = (*c_5);
let _e561 = given.uMist;
(*c_5) = mix(_e559, _e561.xyz, vec3(clamp((_e544 * mix(1f, (1.4f * _e558), abs(_e551))), 0f, 1f)));
}
let _e570 = (*c_5);
let _e572 = given.uEdge;
let _e573 = (*p_1);
return (_e570 * (1f - (_e572 * smoothstep(0.3f, 1.05f, length((_e573 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e459 = (*light);
(*light) = max(_e459, vec3<f32>(0f, 0f, 0f));
let _e461 = (*light);
let _e462 = (*light);
let _e466 = (*light);
(*light) = ((_e461 * (vec3<f32>(1f, 1f, 1f) + (_e462 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e466));
let _e469 = (*light);
return pow(_e469, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn trTone_f(c_6: ptr<function, vec3<f32>>, sky: ptr<function, bool>) -> vec3<f32> {
var param_5: vec3<f32>;
let _e461 = (*c_6);
param_5 = _e461;
let _e462 = screenOf_f((&param_5));
(*c_6) = _e462;
let _e463 = (*c_6);
let _e464 = (*c_6);
let _e465 = (*c_6);
let _e467 = (*c_6);
let _e471 = (*sky);
return mix(_e463, ((_e464 * _e465) * (vec3<f32>(3f, 3f, 3f) - (_e467 * 2f))), vec3(select(0.45f, 0.35f, _e471)));
}
fn trHole_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var o: vec2<f32>;
var phi_5817_: f32;
var phi_5818_: f32;
var phi_5819_: f32;
let _e460 = (*q_1);
o = _e460;
let _e462 = (*q_1)[0u];
(*q_1)[0u] = (_e462 - 0.1f);
let _e465 = given.uVar;
let _e466 = (_e465 < 0.5f);
if _e466 {
let _e467 = (*q_1)[0u];
let _e471 = (*q_1)[1u];
phi_5818_ = max((abs(_e467) - 0.48f), (_e471 - 0.66f));
} else {
let _e475 = (*q_1)[1u];
if (_e475 < 0.28f) {
let _e477 = (*q_1)[0u];
phi_5817_ = (abs(_e477) - 0.48f);
} else {
let _e480 = (*q_1)[0u];
let _e481 = (*q_1)[1u];
phi_5817_ = (length(vec2<f32>(_e480, (_e481 - 0.28f))) - 0.48f);
}
let _e487 = phi_5817_;
phi_5818_ = _e487;
}
let _e489 = phi_5818_;
let _e492 = given.uOwn[0i];
if (_e492 > 0f) {
return mix(_e489, (length((_e460 - vec2<f32>((0.1f - (0.05f * _e492)), -0.02f))) - 0.76f), _e492);
}
if (_e492 < 0f) {
if _e466 {
let _e503 = o[0u];
let _e507 = o[1u];
phi_5819_ = max((abs(_e503) - 0.9f), (_e507 - 0.84f));
} else {
let _e511 = o[0u];
let _e514 = o[0u];
let _e517 = o[1u];
phi_5819_ = max((abs(_e511) - 0.92f), (length(vec2<f32>((_e514 * 0.55f), max((_e517 + 0.1f), 0f))) - 0.96f));
}
let _e525 = phi_5819_;
return mix(_e489, _e525, -(_e492));
}
return _e489;
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_6: vec2<f32>;
var param_7: vec2<f32>;
let _e461 = (*p_2);
param_6 = _e461;
let _e462 = hash21_f((&param_6));
let _e463 = (*p_2);
param_7 = ((_e463 + vec2(_e462)) + vec2<f32>(17.3f, 17.3f));
let _e467 = hash21_f((&param_7));
return vec2<f32>(_e462, _e467);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e464 = (*p_3);
let _e465 = floor(_e464);
let _e466 = (*p_3);
let _e467 = fract(_e466);
f = ((_e467 * _e467) * (vec2<f32>(3f, 3f) - (_e467 * 2f)));
param_8 = _e465;
let _e472 = hash21_f((&param_8));
param_9 = (_e465 + vec2<f32>(1f, 0f));
let _e474 = hash21_f((&param_9));
let _e476 = f[0u];
param_10 = (_e465 + vec2<f32>(0f, 1f));
let _e479 = hash21_f((&param_10));
param_11 = (_e465 + vec2<f32>(1f, 1f));
let _e481 = hash21_f((&param_11));
let _e482 = f[0u];
let _e485 = f[1u];
return mix(mix(_e472, _e474, _e476), mix(_e479, _e481, _e482), _e485);
}
fn trSky_f(rd: ptr<function, vec3<f32>>, fr: ptr<function, f32>) -> vec3<f32> {
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var h_1: vec2<f32>;
var param_14: vec2<f32>;
var phi_5835_: vec3<f32>;
var phi_5834_: vec3<f32>;
var phi_5837_: vec3<f32>;
var phi_5836_: vec3<f32>;
let _e464 = (*rd);
let _e467 = (*rd)[1u];
let _e470 = (_e464.xz / vec2(max(_e467, 0.02f)));
let _e473 = given.uTime;
let _e475 = (*fr);
param_12 = ((_e470 * 0.8f) + vec2<f32>((_e473 * 0.006f), (_e475 * 7f)));
let _e479 = noise_f((&param_12));
let _e483 = (*fr);
param_13 = ((_e470 * 2.1f) + vec2<f32>((_e473 * 0.011f), _e483));
let _e486 = noise_f((&param_13));
let _e489 = (*rd)[1u];
let _e496 = given.uMic;
let _e499 = (mix(vec3<f32>(0.24f, 0.45f, 0.74f), vec3<f32>(0.62f, 0.75f, 0.85f), vec3(clamp((1.1f - (1.2f * _e489)), 0f, 1f))) * (1f + (0.3f * _e496)));
let _e500 = trSun;
let _e501 = mix(vec3<f32>(1.2f, 1.16f, 1.12f), _e500, vec3<f32>(0.25f, 0.25f, 0.25f));
let _e504 = given.uOwn[6i];
phi_5835_ = _e501;
phi_5834_ = _e499;
if (_e504 > 0f) {
let _e506 = (*rd)[1u];
let _e512 = vec3(_e504);
phi_5835_ = mix(_e501, vec3<f32>(1.3f, 0.72f, 0.5f), _e512);
phi_5834_ = mix(_e499, mix(vec3<f32>(0.42f, 0.4f, 0.56f), vec3<f32>(1.15f, 0.66f, 0.42f), vec3(clamp((1.2f - (1.3f * _e506)), 0f, 1f))), _e512);
}
let _e516 = phi_5835_;
let _e518 = phi_5834_;
phi_5837_ = _e516;
phi_5836_ = _e518;
if (_e504 < 0f) {
let _e520 = (_e470 * 9f);
param_14 = floor(_e520);
let _e522 = hash22_f((&param_14));
h_1 = _e522;
let _e526 = ((fract(_e520) - vec2<f32>(0.3f, 0.3f)) - (_e522 * 0.4f));
let _e527 = (*rd)[1u];
let _e534 = h_1[0u];
let _e537 = dot(_e526, _e526);
let _e544 = h_1[1u];
let _e553 = vec3(-(_e504));
phi_5837_ = mix(_e516, vec3<f32>(0.1f, 0.12f, 0.18f), _e553);
phi_5836_ = mix(_e518, (mix(vec3<f32>(0.012f, 0.022f, 0.06f), vec3<f32>(0.06f, 0.09f, 0.17f), vec3(clamp((1.1f - (1.2f * _e527)), 0f, 1f))) + (((vec3<f32>(0.8f, 0.85f, 1f) * step(0.55f, _e534)) * exp((_e537 * -700f))) * (0.7f + (0.3f * sin(((_e473 * 0.4f) + (_e544 * 40f))))))), _e553);
}
let _e557 = phi_5837_;
let _e559 = phi_5836_;
let _e561 = given.uPad;
return mix(_e559, _e557, vec3((smoothstep((0.5f - (0.2f * _e561)), 0.8f, ((_e479 * 0.6f) + (_e486 * 0.3f))) * 0.75f)));
}
fn trPart_f(k: ptr<function, i32>, at: ptr<function, vec3<f32>>, by: ptr<function, vec3<f32>>) {
let _e463 = (*k);
let _e465 = table_0[_e463];
(*at) = _e465;
let _e466 = (*k);
let _e468 = table_1[_e466];
(*by) = _e468;
let _e471 = given.uOwn[3i];
if (_e471 < 0f) {
let _e473 = (1f + _e471);
let _e474 = (*at);
(*at) = ((_e474 * _e473) - vec3<f32>(0f, (_e471 * -0.31f), 0f));
let _e480 = (*by);
(*by) = (_e480 * _e473);
}
if (_e471 > 0f) {
let _e483 = (*k);
let _e484 = f32(_e483);
let _e485 = (*at);
let _e487 = (0.085f * (_e484 + 1f));
let _e492 = vec3(_e471);
(*at) = mix(_e485, vec3<f32>(0.02f, (-0.31f + _e487), (-0.66f + (0.145f * _e484))), _e492);
let _e494 = (*by);
(*by) = mix(_e494, vec3<f32>(0.27f, _e487, 0.074f), _e492);
}
return;
}
fn trBox_f(ro: ptr<function, vec3<f32>>, inv: ptr<function, vec3<f32>>, c_7: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>) -> vec2<f32> {
var t1_: vec3<f32>;
var t2_: vec3<f32>;
let _e464 = (*c_7);
let _e465 = (*ro);
let _e467 = (*inv);
let _e468 = ((_e464 - _e465) * _e467);
let _e469 = (*inv);
let _e471 = (*b);
let _e472 = (abs(_e469) * _e471);
t1_ = (_e468 - _e472);
t2_ = (_e468 + _e472);
let _e476 = t1_[0u];
let _e478 = t1_[1u];
let _e481 = t1_[2u];
let _e484 = t2_[0u];
let _e486 = t2_[1u];
let _e489 = t2_[2u];
return vec2<f32>(max(max(_e476, _e478), _e481), min(min(_e484, _e486), _e489));
}
fn trShade_f(q_2: ptr<function, vec3<f32>>) -> f32 {
var g: vec2<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: i32;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
var param_23: vec3<f32>;
var param_24: vec3<f32>;
var param_25: vec3<f32>;
var phi_5822_: f32;
var phi_5820_: i32;
var phi_5821_: f32;
var local: f32;
var local_1: f32;
let _e471 = trS;
let _e473 = (*q_2);
(*q_2) = (_e473 + (_e471 * 0.004f));
let _e475 = trS;
let _e476 = (vec3<f32>(1f, 1f, 1f) / _e475);
let _e477 = (*q_2);
param_15 = _e477;
param_16 = _e476;
let _e478 = trHull;
param_17 = _e478;
let _e479 = trHullBy;
param_18 = _e479;
let _e480 = trBox_f((&param_15), (&param_16), (&param_17), (&param_18));
g = _e480;
let _e482 = g[1u];
let _e484 = g[0u];
phi_5821_ = 1f;
if (_e482 > max(_e484, 0f)) {
phi_5822_ = 1f;
phi_5820_ = 0i;
loop {
let _e488 = phi_5822_;
let _e490 = phi_5820_;
local_1 = _e488;
if (_e490 < 7i) {
param_19 = _e490;
trPart_f((&param_19), (&param_20), (&param_21));
let _e492 = param_20;
let _e493 = param_21;
let _e494 = trChairMid;
let _e496 = (*q_2);
param_22 = _e496;
param_23 = _e476;
param_24 = (_e494 + _e492);
param_25 = _e493;
let _e497 = trBox_f((&param_22), (&param_23), (&param_24), (&param_25));
g = _e497;
let _e498 = g[1u];
let _e499 = g[0u];
local = min(_e488, (1f - smoothstep(0f, 0.03f, (_e498 - _e499))));
continue;
} else {
break;
}
continuing {
let _e509 = local;
phi_5822_ = _e509;
phi_5820_ = (_e490 + 1i);
}
}
let _e513 = local_1;
phi_5821_ = _e513;
}
let _e506 = phi_5821_;
return _e506;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_354_: bool;
var phi_361_: bool;
var phi_368_: bool;
let _e460 = (*uv)[0u];
let _e461 = (_e460 < 0f);
phi_354_ = _e461;
if !(_e461) {
let _e463 = (*uv)[0u];
phi_354_ = (_e463 > 1f);
}
let _e466 = phi_354_;
phi_361_ = _e466;
if !(_e466) {
let _e469 = (*uv)[1u];
phi_361_ = (_e469 < 0f);
}
let _e472 = phi_361_;
phi_368_ = _e472;
if !(_e472) {
let _e475 = (*uv)[1u];
phi_368_ = (_e475 > 1f);
}
let _e478 = phi_368_;
if _e478 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e479 = (*uv);
let _e480 = textureSample(uMapT, uMapS, _e479);
return _e480;
}
fn trLight_f(y: ptr<function, f32>) -> vec3<f32> {
var m: vec4<f32>;
var param_26: vec2<f32>;
let _e462 = trBar[0u];
let _e463 = (*y);
param_26 = vec2<f32>(_e462, _e463);
let _e465 = piece_f((&param_26));
m = _e465;
let _e468 = m[0u];
let _e470 = m[1u];
let _e472 = m[2u];
let _e477 = (_e465.xyz / vec3(max(max(_e468, max(_e470, _e472)), 0.02f)));
let _e479 = m[3u];
let _e482 = trBar[1u];
let _e483 = (smoothstep(0f, 0.6f, _e479) * _e482);
let _e485 = given.uVar;
let _e486 = (_e485 > 0.5f);
let _e487 = trDay;
let _e499 = given.uEnergy;
let _e504 = trMore;
return (((mix(_e487, (vec3<f32>(0.1f, 0.1f, 0.1f) + ((_e477 * 0.9f) * _e477)), vec3((select(0.62f, 0.5f, _e486) * smoothstep(0f, 0.5f, _e483)))) * (select(1.5f, 2.1f, _e486) + ((select(1.1f, 0.7f, _e486) * _e499) * _e483))) + _e504) * select(1.5f, 1.25f, _e486));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e459 = (*x);
let _e461 = (clamp(_e459, 0f, 1f) * 15f);
let _e463 = i32(floor(_e461));
let _e466 = given.uBands[_e463];
let _e471 = given.uBands[min((_e463 + 1i), 15i)];
return mix(_e466, _e471, fract(_e461));
}
fn trRect_f(q_3: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e460 = (*q_3);
let _e462 = (*b_1);
(*q_3) = (abs(_e460) - _e462);
let _e465 = (*q_3)[0u];
let _e467 = (*q_3)[1u];
return max(_e465, _e467);
}
fn trPatch_f(q_4: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>) -> vec3<f32> {
var w: vec2<f32>;
var b_2: vec2<f32>;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var bar: vec2<f32>;
var id: vec2<f32>;
var param_29: f32;
var param_30: f32;
var w_1: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var phi_5823_: f32;
let _e473 = (*n);
let _e474 = trS;
let _e475 = dot(_e473, _e474);
if (_e475 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e478 = given.uVar;
if (_e478 < 0.5f) {
let _e481 = (*q_4)[0u];
let _e482 = trW;
let _e485 = trS[0u];
let _e487 = ((_e481 + _e482) / -(_e485));
let _e488 = (*q_4);
let _e489 = trS;
let _e493 = trWin;
let _e495 = ((_e488 + (_e489 * _e487)).yz - _e493.xy);
w = _e495;
let _e496 = trSoft;
let _e497 = (_e496 * _e487);
let _e498 = (0.012f + _e497);
let _e499 = trWin;
let _e501 = trWide;
let _e502 = (_e499.zw * _e501);
b_2 = _e502;
param_27 = _e495;
param_28 = _e502;
let _e504 = trRect_f((&param_27), (&param_28));
let _e506 = (1f - smoothstep((-0.012f - _e497), _e498, _e504));
if (_e506 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e509 = w[0u];
let _e511 = b_2[0u];
let _e516 = w[1u];
let _e518 = b_2[1u];
let _e521 = vec2<f32>((((_e509 / _e511) * 2f) + 2f), ((_e516 / _e518) + 1f));
let _e526 = b_2[0u];
let _e528 = b_2[1u];
bar = smoothstep(vec2((0.018f - (_e498 * 0.7f))), vec2((0.018f + (_e498 * 0.9f))), (abs((fract((_e521 - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>((_e526 * 0.5f), _e528)));
id = clamp(floor(_e521), vec2<f32>(0f, 0f), vec2<f32>(3f, 1f));
let _e541 = id[0u];
let _e544 = id[1u];
param_29 = (((_e541 * 2f) + _e544) * 0.14285715f);
let _e547 = band_f((&param_29));
let _e548 = id[0u];
param_30 = (0.18f + (0.22f * _e548));
let _e551 = trLight_f((&param_30));
let _e555 = bar[0u];
let _e558 = bar[1u];
return ((((_e551 * _e475) * _e506) * (0.2f + ((0.8f * _e555) * _e558))) * (0.85f + (0.9f * _e547)));
}
let _e566 = (*q_4)[1u];
let _e569 = trS[1u];
let _e570 = ((1f - _e566) / _e569);
let _e571 = (*q_4);
let _e572 = trS;
let _e575 = (_e571 + (_e572 * _e570)).xz;
w_1 = _e575;
let _e576 = trSoft;
let _e577 = (_e576 * _e570);
let _e578 = (0.01f + _e577);
let _e579 = (-0.01f - _e577);
let _e580 = trW;
let _e582 = w_1[0u];
let _e586 = trD;
let _e589 = w_1[1u];
let _e590 = trD;
let _e596 = (smoothstep(_e579, _e578, (_e580 - abs(_e582))) * smoothstep(_e579, _e578, ((_e586 * 0.5f) - abs((_e589 - (_e590 * 0.5f))))));
if (_e596 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e598 = w_1[1u];
let _e599 = trD;
let _e601 = ((_e598 / _e599) * 4f);
let _e606 = trD;
let _e609 = trBeam;
let _e611 = trBeam;
let _e617 = given.uTexture;
phi_5823_ = _e596;
if (_e617 > 0.01f) {
let _e621 = given.uTime;
let _e628 = ((_e575 * 5f) + (vec2<f32>(sin((_e621 * 0.4f)), cos((_e621 * 0.31f))) * 0.15f));
param_31 = _e628;
let _e630 = noise_f((&param_31));
param_32 = ((_e628 * 2.3f) + vec2<f32>(5f, 5f));
let _e634 = noise_f((&param_32));
phi_5823_ = (_e596 * (1f - ((0.75f * _e617) * smoothstep(0.5f, 0.72f, ((0.62f * _e630) + (0.38f * _e634))))));
}
let _e642 = phi_5823_;
let _e643 = f32(i32(clamp(_e601, 0f, 3.9f)));
param_33 = (0.18f + (0.22f * _e643));
let _e646 = trLight_f((&param_33));
param_34 = (_e643 * 0.33333334f);
let _e653 = band_f((&param_34));
return ((((_e646 * _e475) * _e642) * (0.08f + (0.92f * smoothstep((_e609 - _e578), (_e611 + _e578), (((0.5f - abs((fract(_e601) - 0.5f))) * _e606) * 0.25f))))) * (0.85f + (0.9f * _e653)));
}
fn trNear_f(d: ptr<function, f32>) -> f32 {
let _e459 = (*d);
(*d) = (1f + (2.2f * max(_e459, 0f)));
let _e463 = (*d);
let _e464 = (*d);
let _e466 = (*d);
return (1f / ((_e463 * _e464) * _e466));
}
fn trLit_f(q_5: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, alb: ptr<function, vec3<f32>>, ao: ptr<function, f32>) -> vec3<f32> {
var e: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var sun: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var phi_5824_: f32;
var phi_5825_: vec3<f32>;
var phi_5828_: vec3<f32>;
var phi_1462_: bool;
let _e471 = trW;
let _e473 = (*q_5)[0u];
let _e477 = (*q_5)[1u];
let _e481 = (*q_5)[2u];
let _e483 = (*n_1);
e = (vec3<f32>((_e471 - abs(_e473)), min((_e477 + 1f), 1f), _e481) + (abs(_e483) * 9f));
let _e488 = e[0u];
param_35 = _e488;
let _e489 = trNear_f((&param_35));
let _e493 = e[1u];
param_36 = _e493;
let _e494 = trNear_f((&param_36));
let _e498 = (*ao);
(*ao) = (_e498 * ((1f - (0.34f * _e489)) * (1f - (0.38f * _e494))));
let _e500 = trD;
let _e501 = (*q_5)[2u];
let _e504 = (*q_5)[2u];
let _e508 = (*n_1)[2u];
param_37 = (min(abs((_e500 - _e501)), abs(_e504)) + (abs(_e508) * 9f));
let _e512 = trNear_f((&param_37));
let _e515 = (*ao);
(*ao) = (_e515 * (1f - (0.36f * _e512)));
let _e518 = given.uVar;
if (_e518 < 0.5f) {
let _e520 = (*q_5)[1u];
let _e523 = (*n_1)[1u];
param_38 = ((1f - _e520) + (abs(_e523) * 9f));
let _e527 = trNear_f((&param_38));
let _e530 = (*ao);
(*ao) = (_e530 * (1f - (0.3f * _e527)));
let _e532 = trW;
let _e536 = trWin[0u];
let _e538 = trWin[1u];
let _e540 = (*q_5);
let _e541 = (vec3<f32>((-0.1f - _e532), _e536, _e538) - _e540);
let _e542 = dot(_e541, _e541);
let _e543 = sqrt(_e542);
let _e544 = (*n_1);
let _e550 = (*q_5)[0u];
let _e551 = trW;
let _e557 = trAmb;
let _e563 = trAmb;
let _e566 = (*n_1)[1u];
let _e569 = (*q_5)[1u];
let _e576 = (*q_5);
let _e577 = (vec3<f32>(0.75f, -0.75f, 1.7f) - _e576);
let _e578 = dot(_e577, _e577);
let _e579 = trSun;
let _e582 = trSun;
let _e585 = (*n_1);
phi_5825_ = (((_e557 * (0.055f + ((2f * (max(0f, (((dot(_e544, _e541) / _e543) + 0.2f) * 0.8333333f)) * clamp((((_e550 + _e551) / _e543) + 0.06f), 0f, 1f))) / (_e542 + 0.25f)))) + (((_e563 * vec3<f32>(1f, 0.86f, 0.7f)) * 0.09f) * clamp(((0.5f - (0.5f * _e566)) + (_e569 * -0.2f)), 0f, 1f))) + (((mix(vec3(dot(_e579, vec3<f32>(0.33f, 0.33f, 0.33f))), _e582, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.05f) * max(0f, ((dot(_e585, _e577) / sqrt((_e578 + 0.01f))) + 0.4f))) / vec3((_e578 + 0.5f))));
} else {
let _e597 = (*q_5)[1u];
let _e598 = (1f - _e597);
let _e599 = trAmb;
let _e601 = (*n_1)[1u];
if (_e601 > 0.5f) {
phi_5824_ = 0.55f;
} else {
phi_5824_ = (0.62f * (1f - (_e598 / sqrt(((_e598 * _e598) + 1.7f)))));
}
let _e610 = phi_5824_;
let _e613 = trSun;
let _e617 = (*n_1)[0u];
phi_5825_ = ((_e599 * (0.16f + _e610)) + (((_e613 * vec3<f32>(1f, 0.88f, 0.74f)) * 0.12f) * clamp((0.6f - (0.5f * _e617)), 0f, 1f)));
}
let _e624 = phi_5825_;
let _e626 = (*n_1)[1u];
phi_5828_ = _e624;
if (_e626 > 0.5f) {
let _e628 = (*q_5);
let _e630 = (_e628.xz - vec2<f32>(-0.35f, 1.7f));
let _e633 = given.uKind[3i];
let _e636 = given.uKeys;
let _e638 = dot(_e630, _e630);
let _e641 = trFar;
phi_5828_ = (_e624 + (((mix(vec3<f32>(1f, 1f, 1f), _e633, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e636) * exp(((_e638 * -6f) - (_e641 * 0.4f)))) * 2.5f));
}
let _e649 = phi_5828_;
let _e650 = (*q_5);
param_39 = _e650;
let _e651 = (*n_1);
param_40 = _e651;
let _e652 = trPatch_f((&param_39), (&param_40));
sun = _e652;
let _e653 = trChair;
phi_1462_ = _e653;
if _e653 {
let _e655 = sun[0u];
phi_1462_ = (_e655 > 0.01f);
}
let _e658 = phi_1462_;
if _e658 {
let _e659 = (*q_5);
param_41 = _e659;
let _e660 = trShade_f((&param_41));
let _e661 = sun;
sun = (_e661 * _e660);
}
let _e663 = (*alb);
let _e664 = (*ao);
let _e666 = sun;
let _e669 = trGlow;
return ((_e663 * ((_e649 * _e664) + _e666)) + _e669);
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e459 = (*n_2);
return fract((sin((_e459 * 127.1f)) * 43758.547f));
}
fn trLine_f(d_1: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
let _e460 = (*w_2);
let _e461 = trPx;
let _e463 = (*w_2);
let _e464 = trPx;
let _e466 = (*d_1);
let _e470 = (*w_2);
let _e471 = trPx;
return ((1f - smoothstep((_e460 - _e461), (_e463 + _e464), abs(_e466))) * min(1f, (_e470 / _e471)));
}
fn trWallWas_f(q_6: ptr<function, vec3<f32>>, u: ptr<function, f32>, ao_1: ptr<function, f32>) -> vec3<f32> {
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
let _e480 = trPaint;
let _e482 = given.uVar;
if (_e482 > 0.5f) {
let _e484 = (*u);
let _e486 = (*q_6)[1u];
let _e490 = trPaint[0u];
param_42 = ((vec2<f32>(_e484, _e486) * vec2<f32>(2.2f, 3f)) + vec2((_e490 * 50f)));
let _e494 = noise_f((&param_42));
let _e498 = (*q_6)[1u];
return ((_e480 * (0.94f + (0.12f * _e494))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.76f, 0.72f), vec3((0.5f * (1f - smoothstep(-1f, -0.8f, (_e498 + (0.1f * _e494))))))));
}
let _e508 = (*q_6)[1u];
let _e509 = (_e508 + 1f);
let _e510 = trPaint;
let _e512 = trPx;
let _e514 = trPx;
if (_e509 < 0.63f) {
param_43 = (_e508 + 0.425f);
param_44 = 0.006f;
let _e522 = trLine_f((&param_43), (&param_44));
param_45 = (_e508 + 0.408f);
param_46 = 0.007f;
let _e526 = trLine_f((&param_45), (&param_46));
let _e529 = (*ao_1);
(*ao_1) = (_e529 * ((1f - (0.3f * _e522)) + (0.2f * _e526)));
param_47 = (_e508 + 0.825f);
param_48 = 0.005f;
let _e532 = trLine_f((&param_47), (&param_48));
param_49 = (_e508 + 0.814f);
param_50 = 0.005f;
let _e536 = trLine_f((&param_49), (&param_50));
let _e539 = (*ao_1);
(*ao_1) = (_e539 * ((1f - (0.28f * _e532)) + (0.15f * _e536)));
let _e541 = (*u);
param_51 = vec2<f32>(((fract(((_e541 * 1.1111112f) + 0.5f)) - 0.5f) * 0.9f), (_e508 + 0.62f));
param_52 = vec2<f32>(0.37f, 0.125f);
let _e549 = trRect_f((&param_51), (&param_52));
param_53 = _e549;
param_54 = 0.006f;
let _e550 = trLine_f((&param_53), (&param_54));
param_55 = (_e549 + 0.014f);
param_56 = 0.006f;
let _e554 = trLine_f((&param_55), (&param_56));
let _e557 = (*ao_1);
(*ao_1) = (_e557 * ((1f - (0.26f * _e550)) + (0.12f * _e554)));
}
if ((1f - _e508) < 0.2f) {
param_57 = (0.89f - _e508);
param_58 = 0.006f;
let _e562 = trLine_f((&param_57), (&param_58));
param_59 = (0.95f - _e508);
param_60 = 0.02f;
let _e566 = trLine_f((&param_59), (&param_60));
let _e569 = (*ao_1);
(*ao_1) = (_e569 * ((1f - (0.22f * _e562)) - (0.12f * _e566)));
}
return mix(_e480, mix(_e510, vec3<f32>(0.66f, 0.645f, 0.61f), vec3<f32>(0.62f, 0.62f, 0.62f)), vec3((1f - smoothstep((0.585f - _e512), (0.585f + _e514), _e509))));
}
fn trWall_f(q_7: ptr<function, vec3<f32>>, u_1: ptr<function, f32>, ao_2: ptr<function, f32>) -> vec3<f32> {
var param_61: vec3<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var f_1: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var param_67: vec2<f32>;
var f_2: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var phi_5831_: vec3<f32>;
var phi_5832_: vec3<f32>;
var phi_5833_: vec3<f32>;
let _e474 = (*ao_2);
let _e475 = (*q_7);
param_61 = _e475;
let _e476 = (*u_1);
param_62 = _e476;
let _e477 = (*ao_2);
param_63 = _e477;
let _e478 = trWallWas_f((&param_61), (&param_62), (&param_63));
let _e479 = param_63;
(*ao_2) = _e479;
let _e482 = given.uOwn[7i];
phi_5831_ = _e478;
if (_e482 > 0f) {
let _e484 = trPaint;
phi_5831_ = mix(_e478, _e484, vec3((0.8f * _e482)));
}
let _e489 = phi_5831_;
let _e492 = given.uOwn[5i];
phi_5832_ = _e489;
if (_e492 > 0f) {
let _e495 = (*q_7)[1u];
let _e497 = ((_e495 + 1f) * 4f);
let _e498 = floor(_e497);
let _e499 = (*u_1);
param_64 = _e498;
let _e507 = hash11_f((&param_64));
let _e509 = (((_e499 * 1.7857143f) + (0.5f * (_e498 - (floor((_e498 / 2f)) * 2f)))) + (0.2f * _e507));
f_1 = abs((vec2<f32>(fract(_e509), fract(_e497)) - vec2<f32>(0.5f, 0.5f)));
let _e517 = f_1[0u];
let _e521 = f_1[1u];
let _e524 = min(((0.5f - _e517) * 0.56f), ((0.5f - _e521) * 0.25f));
param_65 = (vec2<f32>(floor(_e509), _e498) + vec2<f32>(7f, 7f));
let _e527 = hash21_f((&param_65));
let _e528 = (*u_1);
let _e529 = (*q_7)[1u];
param_66 = (vec2<f32>(_e528, _e529) * 9f);
let _e532 = noise_f((&param_66));
let _e534 = (*u_1);
let _e535 = (*q_7)[1u];
param_67 = (vec2<f32>(_e534, _e535) * 31f);
let _e538 = noise_f((&param_67));
let _e541 = trPaint;
let _e548 = trPx;
let _e562 = (*ao_2);
(*ao_2) = mix(_e562, _e474, _e492);
phi_5832_ = mix(_e489, ((((_e541 * (0.72f + (0.4f * _e527))) * (0.75f + (0.5f * ((_e532 * 0.6f) + (_e538 * 0.4f))))) * (1f - (0.6f * (1f - smoothstep(0f, (0.016f + _e548), _e524))))) * (1f + (0.12f * (1f - smoothstep(0.02f, 0.04f, _e524))))), vec3(_e492));
}
let _e565 = phi_5832_;
phi_5833_ = _e565;
if (_e492 < 0f) {
let _e567 = -(_e492);
let _e568 = (*u_1);
let _e572 = (*q_7)[1u];
let _e575 = vec2<f32>(((_e568 * 2.9411764f) + 0.5f), ((_e572 + 1f) * 2.5f));
f_2 = ((vec2<f32>(0.5f, 0.5f) - abs((fract(_e575) - vec2<f32>(0.5f, 0.5f)))) * vec2<f32>(0.34f, 0.4f));
let _e581 = trPx;
let _e583 = (*u_1);
let _e593 = trPx;
let _e596 = f_2[0u];
let _e598 = f_2[1u];
let _e602 = max((1f - smoothstep(0.009f, (0.009f + _e593), min(_e596, _e598))), (1f - smoothstep(0.035f, (0.035f + _e581), ((0.5f - abs((fract(((_e583 * 0.7352941f) + 0.125f)) - 0.5f))) * 1.36f))));
param_68 = floor(_e575);
let _e604 = hash21_f((&param_68));
let _e605 = (*u_1);
let _e606 = (*q_7)[1u];
param_69 = (vec2<f32>(_e605, _e606) * vec2<f32>(60f, 18f));
let _e609 = noise_f((&param_69));
let _e611 = (*u_1);
let _e612 = (*q_7)[1u];
param_70 = (vec2<f32>(_e611, _e612) * 7f);
let _e615 = noise_f((&param_70));
let _e617 = (_e609 + _e615);
let _e619 = trPaint;
let _e621 = trPaint[0u];
let _e623 = trPaint[1u];
let _e626 = trPaint[2u];
let _e635 = mix((_e619 / vec3(max(max(_e621, _e623), max(_e626, 0.05f)))), vec3<f32>(1f, 0.93f, 0.8f), vec3((0.45f - (0.35f * max(_e482, 0f)))));
let _e645 = given.uLevel;
param_71 = _e604;
let _e648 = band_f((&param_71));
let _e651 = given.uEnergy;
let _e659 = trDay;
let _e660 = trMore;
let _e664 = trMore;
let _e670 = given.uOwn[6i];
trGlow = ((((_e635 * (_e567 * (1f - _e602))) * ((0.2f + (0.2f * _e645)) + ((0.2f * _e648) * (0.4f + _e651)))) * (0.8f + (_e617 * 0.2f))) * mix(dot((_e659 + (_e660 * 0.25f)), vec3<f32>(0.33f, 0.33f, 0.33f)), (0.8f + (0.12f * dot(_e664, vec3<f32>(1f, 1f, 1f)))), max(-(_e670), 0f)));
let _e675 = (*ao_2);
(*ao_2) = mix(_e675, _e474, _e567);
phi_5833_ = mix(_e565, mix((vec3<f32>(0.7f, 0.7f, 0.7f) * _e635), vec3<f32>(0.06f, 0.045f, 0.035f), vec3(_e602)), vec3(_e567));
}
let _e678 = phi_5833_;
return _e678;
}
fn trWater_f(q_8: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, floorCol: ptr<function, vec3<f32>>, far: ptr<function, f32>, fr_1: ptr<function, f32>) -> vec3<f32> {
var rip: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var r_1: vec3<f32>;
var e_1: vec3<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec3<f32>;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: f32;
var phi_5838_: f32;
var phi_5839_: f32;
var phi_5840_: vec3<f32>;
var phi_5842_: vec3<f32>;
var phi_5841_: vec3<f32>;
let _e489 = (*q_8);
let _e491 = (_e489.xz * 2.2f);
let _e494 = given.uTime;
param_72 = ((_e491 * 2f) + vec2<f32>((0.25f * _e494), 3f));
let _e498 = noise_f((&param_72));
param_73 = ((_e491 * 1.3f) + vec2<f32>(7f, (-0.2f * _e494)));
let _e504 = noise_f((&param_73));
let _e508 = given.uLow;
let _e512 = (*far);
rip = ((vec2<f32>((_e498 - 0.5f), (_e504 - 0.5f)) * (0.05f + (0.05f * _e508))) / vec2((1f + (0.4f * _e512))));
let _e518 = (*rd_1)[0u];
let _e520 = rip[0u];
let _e524 = (*rd_1)[1u];
let _e528 = (*rd_1)[2u];
let _e530 = rip[1u];
let _e533 = normalize(vec3<f32>((_e518 + (0.25f * _e520)), (abs(_e524) + 0.004f), (_e528 + _e530)));
let _e537 = (_e533 + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (_e533 == vec3<f32>(0f, 0f, 0f))) * 0.00001f));
r_1 = _e537;
let _e539 = r_1[0u];
if (_e539 > 0f) {
let _e541 = trW;
phi_5838_ = _e541;
} else {
let _e542 = trW;
phi_5838_ = -(_e542);
}
let _e545 = phi_5838_;
let _e547 = (*q_8)[0u];
let _e549 = r_1[0u];
let _e550 = ((_e545 - _e547) / _e549);
let _e552 = (*q_8)[1u];
let _e555 = r_1[1u];
let _e558 = r_1[2u];
if (_e558 > 0f) {
let _e560 = trD;
let _e562 = (*q_8)[2u];
let _e564 = r_1[2u];
phi_5839_ = ((_e560 - _e562) / _e564);
} else {
phi_5839_ = 1000f;
}
let _e567 = phi_5839_;
let _e569 = min(_e550, min(((1f - _e552) / _e555), _e567));
let _e570 = (*q_8);
let _e572 = (_e570 + (_e537 * _e569));
e_1 = _e572;
let _e573 = trPx;
let _e574 = trPx;
trPx = (_e574 * 1.6f);
if (_e569 == _e550) {
param_74 = _e572;
let _e578 = e_1[2u];
param_75 = _e578;
param_76 = 1f;
let _e579 = trWall_f((&param_74), (&param_75), (&param_76));
let _e580 = param_76;
let _e581 = r_1[0u];
param_77 = _e572;
param_78 = vec3<f32>(-(sign(_e581)), 0f, 0f);
param_79 = _e579;
param_80 = _e580;
let _e585 = trLit_f((&param_77), (&param_78), (&param_79), (&param_80));
phi_5841_ = _e585;
} else {
if (_e569 == _e567) {
param_81 = _e572.xy;
let _e588 = trHole_f((&param_81));
param_82 = _e572;
let _e590 = e_1[0u];
param_83 = _e590;
param_84 = 1f;
let _e591 = trWall_f((&param_82), (&param_83), (&param_84));
let _e592 = param_84;
let _e593 = trAir;
param_85 = _e572;
param_86 = vec3<f32>(0f, 0f, -1f);
param_87 = _e591;
param_88 = _e592;
let _e595 = trLit_f((&param_85), (&param_86), (&param_87), (&param_88));
phi_5842_ = mix((_e593 * 0.7f), _e595, vec3(smoothstep(-0.02f, 0.02f, _e588)));
} else {
let _e600 = given.uVar;
if (_e600 > 0.5f) {
param_89 = _e537;
let _e602 = (*fr_1);
param_90 = _e602;
let _e603 = trSky_f((&param_89), (&param_90));
phi_5840_ = _e603;
} else {
param_91 = _e572;
param_92 = vec3<f32>(0f, -1f, 0f);
param_93 = vec3<f32>(0.6f, 0.6f, 0.585f);
param_94 = 1f;
let _e604 = trLit_f((&param_91), (&param_92), (&param_93), (&param_94));
phi_5840_ = _e604;
}
let _e606 = phi_5840_;
phi_5842_ = _e606;
}
let _e608 = phi_5842_;
phi_5841_ = _e608;
}
let _e610 = phi_5841_;
trGlow = vec3<f32>(0f, 0f, 0f);
trPx = _e573;
let _e611 = (*rd_1)[1u];
let _e614 = (1f - clamp(abs(_e611), 0f, 1f));
let _e619 = (*floorCol);
let _e622 = given.uKind[0i];
let _e625 = given.uOwn[7i];
let _e636 = given.uKeys;
let _e638 = (*q_8);
let _e645 = abs((length((_e638.xz - vec2<f32>(-0.35f, 1.7f))) - (0.9f * (1f - _e636))));
return (mix(((_e619 * mix(vec3<f32>(0.42f, 0.52f, 0.5f), _e622, vec3((0.35f + (0.4f * max(_e625, 0f)))))) * 0.8f), _e610, vec3((0.16f + (((0.84f * _e614) * _e614) * _e614)))) + ((vec3<f32>(0.25f, 0.25f, 0.25f) * _e636) * exp((_e645 * -18f))));
}
fn trFloorWas_f(q_9: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var f_3: vec2<f32>;
var param_99: vec2<f32>;
let _e466 = given.uVar;
if (_e466 < 0.5f) {
let _e469 = (*q_9)[0u];
let _e471 = ((_e469 * 4.2f) + 0.3f);
param_95 = (floor(_e471) + 3f);
let _e477 = hash11_f((&param_95));
let _e478 = (*q_9)[0u];
let _e481 = (*q_9)[2u];
param_96 = vec2<f32>((_e478 * 46f), ((_e481 * 2.4f) + (_e477 * 31f)));
let _e486 = noise_f((&param_96));
let _e493 = (*q_9)[2u];
param_97 = abs(((_e493 - 0.55f) - (1.4f * _e477)));
param_98 = 0.004f;
let _e498 = trLine_f((&param_97), (&param_98));
let _e499 = trPx;
return ((vec3<f32>(0.155f, 0.127f, 0.104f) * ((0.8f + (0.4f * _e477)) + (0.22f * (_e486 - 0.5f)))) * (1f - (0.55f * max(smoothstep((0.484f - (_e499 * 4f)), 0.5f, abs((fract(_e471) - 0.5f))), _e498))));
}
let _e508 = (*q_9)[0u];
let _e510 = (*q_9)[2u];
let _e513 = ((vec2<f32>(_e508, _e510) * 1.55f) + vec2<f32>(0.5f, 0.5f));
f_3 = abs((fract(_e513) - vec2<f32>(0.5f, 0.5f)));
param_99 = floor(_e513);
let _e518 = hash21_f((&param_99));
let _e522 = trPx;
let _e526 = f_3[0u];
let _e528 = f_3[1u];
return ((vec3<f32>(0.36f, 0.33f, 0.29f) * (0.9f + (0.2f * _e518))) * (1f - (0.35f * smoothstep((0.488f - (_e522 * 2f)), 0.5f, max(_e526, _e528)))));
}
fn trFloor_f(q_10: ptr<function, vec3<f32>>) -> vec3<f32> {
var c_8: vec3<f32>;
var param_100: vec3<f32>;
let _e461 = (*q_10);
param_100 = _e461;
let _e462 = trFloorWas_f((&param_100));
c_8 = _e462;
let _e465 = given.uOwn[7i];
if (_e465 > 0f) {
let _e467 = c_8;
let _e468 = trPaint;
let _e471 = given.uVar;
c_8 = mix(_e467, (_e468 * (dot(_e467, vec3<f32>(0.33f, 0.33f, 0.33f)) / select(0.5f, 0.2f, (_e471 < 0.5f)))), vec3((0.8f * _e465)));
}
if (_e465 < 0f) {
let _e480 = c_8;
let _e482 = given.uVar;
let _e486 = c_8[0u];
c_8 = mix(_e480, (vec3<f32>(0.66f, 0.645f, 0.61f) * (0.7f + (0.3f * smoothstep(0.02f, select(0.32f, 0.12f, (_e482 < 0.5f)), _e486)))), vec3(-(_e465)));
}
let _e494 = c_8;
return _e494;
}
fn trLeaf_f(q_11: ptr<function, vec2<f32>>, w_3: ptr<function, f32>, ao_3: ptr<function, f32>) -> vec3<f32> {
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
let _e472 = (*q_11)[0u];
let _e473 = (*w_3);
let _e477 = (*w_3);
let _e481 = (*q_11)[1u];
let _e482 = vec2<f32>((abs((_e472 - (_e473 * 0.5f))) - (_e477 * 0.235f)), _e481);
let _e484 = (*w_3);
param_101 = (_e482 - vec2<f32>(0f, 0.3f));
param_102 = vec2<f32>((_e484 * 0.155f), 0.19f);
let _e487 = trRect_f((&param_101), (&param_102));
let _e489 = (*w_3);
param_103 = (_e482 - vec2<f32>(0f, 0.93f));
param_104 = vec2<f32>((_e489 * 0.155f), 0.36f);
let _e492 = trRect_f((&param_103), (&param_104));
let _e494 = (*w_3);
param_105 = (_e482 - vec2<f32>(0f, 1.48f));
param_106 = vec2<f32>((_e494 * 0.155f), 0.1f);
let _e497 = trRect_f((&param_105), (&param_106));
let _e499 = min(_e487, min(_e492, _e497));
param_107 = _e499;
param_108 = 0.008f;
let _e500 = trLine_f((&param_107), (&param_108));
param_109 = (_e499 + 0.02f);
param_110 = 0.008f;
let _e504 = trLine_f((&param_109), (&param_110));
let _e510 = (*ao_3);
(*ao_3) = (_e510 * (((1f - (0.36f * _e500)) + (0.16f * _e504)) - (0.06f * step(_e499, 0f))));
let _e512 = (*q_11);
let _e513 = (*w_3);
let _e518 = trPx;
let _e520 = trPx;
return mix(vec3<f32>(0.58f, 0.57f, 0.545f), vec3<f32>(0.12f, 0.09f, 0.05f), vec3((1f - smoothstep((0.022f - _e518), (0.022f + _e520), length((_e512 - vec2<f32>((_e513 - 0.06f), 0.66f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e459 = (*a);
let _e460 = cos(_e459);
let _e461 = (*a);
let _e462 = sin(_e461);
return mat2x2<f32>(vec2<f32>(_e460, -(_e462)), vec2<f32>(_e462, _e460));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_2: vec3<f32>;
var ro_1: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var swing: vec2<f32>;
var param_114: f32;
var param_115: f32;
var inv_1: vec3<f32>;
var f_4: vec2<f32>;
var param_116: vec2<f32>;
var t1_1: vec2<f32>;
var t2_1: vec2<f32>;
var h_2: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var g_1: vec2<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: i32;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: vec3<f32>;
var param_128: vec3<f32>;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: i32;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var ae: vec3<f32>;
var n_3: vec3<f32>;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var nl: vec2<f32>;
var q_12: vec3<f32>;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec3<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var q_13: vec3<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: vec3<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: vec3<f32>;
var param_161: f32;
var wq: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var e_2: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: vec3<f32>;
var param_174: vec3<f32>;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: vec3<f32>;
var param_194: vec3<f32>;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: vec3<f32>;
var param_198: f32;
var q_14: vec3<f32>;
var param_199: vec2<f32>;
var param_200: vec3<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: vec3<f32>;
var param_212: vec3<f32>;
var param_213: vec3<f32>;
var param_214: f32;
var q_15: vec3<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: vec2<f32>;
var n_4: vec3<f32>;
var param_218: vec3<f32>;
var param_219: vec3<f32>;
var param_220: bool;
var phi_5843_: f32;
var phi_5844_: f32;
var phi_5845_: i32;
var phi_6184_: mat2x2<f32>;
var phi_5858_: i32;
var phi_5847_: vec3<f32>;
var phi_5848_: vec3<f32>;
var phi_5849_: f32;
var phi_5850_: vec3<f32>;
var phi_5851_: i32;
var phi_5968_: vec3<f32>;
var phi_5930_: f32;
var phi_5852_: i32;
var phi_5860_: vec3<f32>;
var phi_5861_: vec3<f32>;
var phi_5862_: vec3<f32>;
var phi_5863_: f32;
var phi_5867_: vec3<f32>;
var phi_5868_: vec3<f32>;
var phi_5869_: vec3<f32>;
var phi_5870_: f32;
var phi_5871_: vec3<f32>;
var phi_5872_: vec3<f32>;
var phi_5873_: vec3<f32>;
var phi_5874_: f32;
var phi_5875_: f32;
var phi_5876_: vec3<f32>;
var phi_3505_: bool;
var phi_5898_: f32;
var phi_3579_: bool;
var phi_3586_: bool;
var phi_5902_: f32;
var phi_5905_: f32;
var phi_5904_: f32;
var phi_6278_: f32;
var phi_6255_: f32;
var phi_5909_: f32;
var phi_3720_: bool;
var phi_5946_: f32;
var phi_5999_: vec3<f32>;
var phi_3848_: bool;
var phi_6020_: vec3<f32>;
var phi_6019_: vec3<f32>;
var phi_6018_: vec3<f32>;
var phi_3995_: bool;
var phi_4002_: bool;
var phi_6012_: f32;
var phi_6002_: f32;
var phi_6001_: i32;
var phi_6000_: i32;
var phi_4048_: bool;
var phi_4055_: bool;
var phi_6445_: f32;
var phi_6443_: i32;
var phi_6450_: f32;
var phi_6444_: f32;
var phi_6440_: i32;
var local_2: i32;
var local_3: i32;
var local_4: f32;
var phi_6003_: vec3<f32>;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var phi_6082_: vec3<f32>;
var phi_6028_: f32;
var phi_6081_: vec3<f32>;
var phi_6027_: f32;
var phi_6080_: vec3<f32>;
var phi_6026_: f32;
var phi_4182_: bool;
var phi_4278_: bool;
var phi_6021_: vec3<f32>;
var phi_6131_: vec3<f32>;
var phi_6085_: f32;
var phi_6130_: vec3<f32>;
var phi_6084_: f32;
var phi_6129_: vec3<f32>;
var phi_6083_: f32;
var phi_6128_: vec3<f32>;
var phi_6114_: f32;
var phi_6276_: vec3<f32>;
var phi_6304_: vec3<f32>;
var phi_6313_: vec3<f32>;
var phi_4535_: bool;
var phi_6307_: vec3<f32>;
var phi_6310_: vec3<f32>;
var phi_6330_: vec3<f32>;
var phi_6306_: f32;
var phi_6332_: vec3<f32>;
var phi_6333_: vec3<f32>;
var phi_6331_: vec3<f32>;
var phi_6329_: vec3<f32>;
var phi_6328_: vec3<f32>;
var phi_6107_: vec3<f32>;
var phi_6112_: f32;
var phi_6110_: vec3<f32>;
var phi_6111_: f32;
var phi_6109_: vec3<f32>;
var phi_6153_: vec3<f32>;
var phi_6135_: f32;
var phi_6152_: vec3<f32>;
var phi_6134_: f32;
var phi_6136_: vec3<f32>;
var phi_6137_: vec3<f32>;
var phi_6138_: vec3<f32>;
var phi_6139_: vec3<f32>;
var phi_6372_: vec3<f32>;
var phi_6156_: f32;
var phi_6371_: vec3<f32>;
var phi_6368_: f32;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: i32;
let _e590 = given.uRes[0u];
let _e593 = given.uRes[1u];
let _e596 = min(1f, ((_e590 / _e593) * 0.6666667f));
trW = 1.35f;
trD = 2.38f;
trGlow = vec3<f32>(0f, 0f, 0f);
let _e599 = given.uOwn[2i];
let _e600 = (_e599 != 0f);
if _e600 {
let _e601 = trW;
let _e602 = (_e599 > 0f);
let _e604 = abs(_e599);
trW = mix(_e601, select(1.9f, 1.12f, _e602), _e604);
let _e606 = trD;
trD = mix(_e606, select(5.4f, 0.8f, _e602), _e604);
}
let _e609 = trD;
trL = (_e609 + 0.17f);
let _e611 = trW;
let _e614 = trD;
trChairMid = vec3<f32>(min(0.86f, (_e611 - 0.26f)), -0.69f, (_e614 - 0.26f));
let _e617 = trChairMid;
let _e620 = given.uOwn[3i];
let _e621 = max(_e620, 0f);
trHull = (_e617 + (vec3<f32>(0.02f, 0.285f, -0.225f) * _e621));
let _e624 = vec3(_e621);
trHullBy = mix(vec3<f32>(0.2f, 0.32f, 0.21f), vec3<f32>(0.28f, 0.605f, 0.52f), _e624);
let _e628 = given.uOwn[1i];
let _e629 = (_e628 == 0f);
let _e630 = select(4096f, 4f, _e629);
if (_e628 > 0f) {
phi_5843_ = (0.6667f * _e628);
} else {
phi_5843_ = -(_e628);
}
let _e635 = phi_5843_;
let _e637 = (1.5707964f * (1f - _e635));
let _e639 = given.uTravel;
let _e641 = ((_e639 * 0.045f) + 3.72f);
let _e645 = (_e641 - (floor((_e641 / _e630)) * _e630));
let _e651 = (_e645 - (0.105f * (sin((6.2831855f * (_e645 - 0.1f))) + 0.588f)));
let _e655 = (_e651 - (floor((_e651 / _e630)) * _e630));
let _e656 = floor(_e655);
let _e657 = (_e655 - _e656);
let _e660 = given.uTime;
let _e666 = given.uVar;
let _e667 = (_e666 < 0.5f);
let _e675 = mix(0.6f, select(0.76f, 0.84f, _e667), _e596);
let _e676 = (*p_4);
let _e677 = (_e676 - vec2<f32>(((0.13f * _e596) + (0.02f * sin((_e660 * 0.051f)))), (select(-0.1f, 0.02f, _e667) + (0.012f * sin((_e660 * 0.037f))))));
let _e680 = vec3<f32>(_e677.x, _e677.y, _e675);
let _e681 = length(_e680);
let _e683 = (_e681 / (_e593 * _e675));
rd_2 = (_e680 / vec3(_e681));
let _e686 = select(1f, -1f, _e667);
if _e629 {
phi_5844_ = (1.5707964f * _e655);
} else {
let _e688 = (_e637 * _e655);
phi_5844_ = (_e688 - (floor((_e688 / 6.2831855f)) * 6.2831855f));
}
let _e694 = phi_5844_;
param_111 = (_e686 * _e694);
let _e696 = rot_f((&param_111));
let _e697 = (vec2<f32>(-0.14f, -0.12f) * _e696);
let _e698 = trL;
ro_1 = vec3<f32>(_e697.x, _e697.y, (_e657 * _e698));
let _e703 = i32(_e656);
let _e704 = (_e628 != 0f);
if _e704 {
let _e705 = -(_e686);
let _e706 = (_e637 * _e656);
param_112 = (_e705 * (_e706 - (floor((_e706 / 6.2831855f)) * 6.2831855f)));
let _e712 = rot_f((&param_112));
let _e713 = ro_1;
let _e715 = (_e712 * _e713.xy);
ro_1[0u] = _e715.x;
ro_1[1u] = _e715.y;
let _e720 = rd_2;
let _e722 = (_e712 * _e720.xy);
rd_2[0u] = _e722.x;
rd_2[1u] = _e722.y;
param_113 = (_e705 * _e637);
let _e728 = rot_f((&param_113));
phi_6184_ = _e728;
phi_5858_ = i32((_e656 - (floor((_e656 / 4f)) * 4f)));
} else {
phi_5845_ = 0i;
loop {
let _e735 = phi_5845_;
if (_e735 < _e703) {
let _e738 = ro_1[1u];
let _e741 = ro_1[0u];
let _e743 = (vec2<f32>(-(_e738), _e741) * _e686);
ro_1[0u] = _e743.x;
ro_1[1u] = _e743.y;
let _e747 = rd_2[1u];
let _e750 = rd_2[0u];
let _e752 = (vec2<f32>(-(_e747), _e750) * _e686);
rd_2[0u] = _e752.x;
rd_2[1u] = _e752.y;
continue;
} else {
break;
}
continuing {
phi_5845_ = (_e735 + 1i);
}
}
phi_6184_ = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
phi_5858_ = _e703;
}
let _e757 = phi_6184_;
let _e759 = phi_5858_;
let _e760 = rd_2;
rd_2 = (_e760 + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (_e760 == vec3<f32>(0f, 0f, 0f))) * 0.00001f));
let _e765 = (_e666 > 0.5f);
let _e767 = given.uPhrase;
let _e769 = (2.5f + (0.35f * _e767));
let _e773 = vec2<f32>(cos(_e769), -(sin(_e769)));
swing = _e773;
let _e774 = vec3(_e765);
let _e775 = select(vec3<f32>(0.52f, 0.53f, 0.54f), vec3<f32>(0.62f, 0.7f, 0.78f), _e774);
let _e778 = given.uOwn[6i];
let _e779 = (_e778 > 0f);
phi_5847_ = _e775;
if _e779 {
phi_5847_ = mix(_e775, vec3<f32>(0.74f, 0.5f, 0.42f), vec3(_e778));
}
let _e783 = phi_5847_;
let _e784 = (_e778 < 0f);
phi_5848_ = _e783;
if _e784 {
phi_5848_ = mix(_e783, vec3<f32>(0.05f, 0.075f, 0.14f), vec3(-(_e778)));
}
let _e789 = phi_5848_;
let _e792 = given.uOwn[7i];
let _e793 = (_e792 > 0f);
phi_5850_ = _e789;
if _e793 {
let _e796 = given.uKind[1i];
if _e784 {
phi_5849_ = (1f + (0.75f * _e778));
} else {
phi_5849_ = 1f;
}
let _e801 = phi_5849_;
phi_5850_ = mix(_e789, (mix(_e796, vec3<f32>(0.8f, 0.8f, 0.8f), vec3<f32>(0.3f, 0.3f, 0.3f)) * _e801), vec3((0.6f * _e792)));
}
let _e807 = phi_5850_;
trAir = _e807;
let _e808 = (_e599 > 0f);
if _e808 {
phi_5851_ = (7i - i32(((1.5f * _e599) + 0.2f)));
} else {
phi_5851_ = 7i;
}
let _e814 = phi_5851_;
phi_5968_ = vec3<f32>(0f, 0f, 0f);
phi_5930_ = 1f;
phi_5852_ = 0i;
loop {
let _e816 = phi_5968_;
let _e818 = phi_5930_;
let _e820 = phi_5852_;
phi_6371_ = _e816;
phi_6368_ = _e818;
if (_e820 < 7i) {
if (_e820 >= _e814) {
phi_6371_ = _e816;
phi_6368_ = _e818;
break;
}
let _e824 = ((_e759 + _e820) & 3i);
let _e825 = f32(_e824);
trFar = max(((f32(_e820) + 0.5f) - _e657), 0f);
let _e831 = given.uLoop;
let _e832 = trFar;
let _e835 = fract((_e831 + (0.07f * _e832)));
let _e840 = trFar;
let _e842 = given.uCue;
let _e845 = (_e840 - ((1f - _e842) * 6f));
let _e846 = trFar;
let _e848 = ((_e846 - 1.7f) * 1.5f);
let _e855 = given.uHits;
let _e861 = (_e855 / (1f + ((((_e848 * _e848) * _e848) * _e848) * 2f)));
let _e862 = select(vec3<f32>(1f, 0.95f, 0.87f), vec3<f32>(1f, 0.9f, 0.76f), _e774);
phi_5860_ = _e862;
if _e779 {
phi_5860_ = mix(_e862, vec3<f32>(1.35f, 0.66f, 0.34f), vec3(_e778));
}
let _e866 = phi_5860_;
phi_5861_ = _e866;
if _e784 {
phi_5861_ = mix(_e866, vec3<f32>(0.16f, 0.23f, 0.38f), vec3(-(_e778)));
}
let _e871 = phi_5861_;
trDay = _e871;
let _e874 = given.uKind[4i];
if _e784 {
phi_5862_ = max(_e871, vec3<f32>(0.5f, 0.36f, 0.2f));
} else {
phi_5862_ = _e871;
}
let _e880 = phi_5862_;
trMore = (((mix(_e871, _e874, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e861) * 3.4f) + ((_e880 * (_e842 / (1f + (((_e845 * _e845) * _e845) * _e845)))) * 1.6f));
trBar = vec2<f32>(_e835, (smoothstep(0f, 0.1f, _e835) * (1f - smoothstep(0.9f, 1f, _e835))));
param_114 = 0.8f;
let _e885 = trLight_f((&param_114));
trSun = _e885;
if _e765 {
phi_5863_ = 0f;
} else {
let _e886 = trFar;
phi_5863_ = (0.5f * clamp((3f - _e886), 0f, 1f));
}
let _e891 = phi_5863_;
if (_e891 > 0f) {
let _e893 = trSun;
param_115 = 0.4f;
let _e894 = trLight_f((&param_115));
trSun = mix(_e893, _e894, vec3(_e891));
}
trAmb = ((select(vec3<f32>(0.82f, 0.88f, 0.93f), vec3<f32>(0.62f, 0.74f, 0.9f), _e774) * (0.95f + (0.22f * sin(((_e825 * 1.9f) + 0.8f))))) + ((mix(_e871, _e874, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e861) * 0.8f));
let _e910 = given.uKind[0i];
let _e915 = given.uDrone;
let _e917 = trFar;
let _e924 = trAmb;
trAmb = (_e924 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(1.2f, 1f, 0.76f) * (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e910 * 0.4f))), vec3(((0.8f * _e915) * exp((_e917 * -0.7f))))));
if _e765 {
phi_5869_ = vec3<f32>(0.6f, 0.57f, 0.53f);
} else {
if (_e824 == 0i) {
phi_5868_ = vec3<f32>(0.31f, 0.318f, 0.315f);
} else {
if (_e824 == 1i) {
phi_5867_ = vec3<f32>(0.4f, 0.39f, 0.36f);
} else {
phi_5867_ = select(vec3<f32>(0.42f, 0.42f, 0.4f), vec3<f32>(0.27f, 0.295f, 0.31f), vec3((_e824 == 2i)));
}
let _e932 = phi_5867_;
phi_5868_ = _e932;
}
let _e934 = phi_5868_;
phi_5869_ = _e934;
}
let _e936 = phi_5869_;
trPaint = _e936;
if _e779 {
let _e939 = trAmb;
trAmb = (_e939 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.6f, 0.68f), vec3(_e778)));
}
if _e784 {
let _e941 = trAmb;
let _e942 = trAmb;
if (_e824 == 1i) {
phi_5870_ = (0.5f + (0.5f * _e915));
} else {
phi_5870_ = select(0f, 0.16f, (_e824 == 3i));
}
let _e950 = phi_5870_;
trAmb = mix(_e941, (((_e942 * vec3<f32>(0.09f, 0.13f, 0.22f)) + (vec3<f32>(0.95f, 0.56f, 0.24f) * _e950)) + ((mix(vec3<f32>(0.5f, 0.4f, 0.3f), _e874, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e861) * 0.5f)), vec3(-(_e778)));
}
if _e793 {
if (_e824 == 0i) {
let _e963 = given.uKind[1i];
phi_5873_ = _e963;
} else {
if (_e824 == 1i) {
phi_5872_ = _e910;
} else {
if (_e824 == 2i) {
let _e968 = given.uKind[3i];
phi_5871_ = _e968;
} else {
let _e971 = given.uKind[2i];
phi_5871_ = _e971;
}
let _e973 = phi_5871_;
phi_5872_ = _e973;
}
let _e975 = phi_5872_;
phi_5873_ = _e975;
}
let _e977 = phi_5873_;
let _e978 = trPaint;
trPaint = mix(_e978, (((_e977 * _e977) * select(0.8f, 0.95f, _e765)) + (_e977 * 0.05f)), vec3(_e792));
}
let _e986 = (_e792 < 0f);
if _e986 {
let _e987 = trPaint;
trPaint = mix(_e987, vec3<f32>(0.8f, 0.79f, 0.765f), vec3(-(_e792)));
}
let _e994 = sin(((_e660 * 0.031f) + (_e825 * 1.7f)));
if _e765 {
phi_5876_ = normalize(vec3<f32>((-0.62f + (0.12f * _e994)), 0.8f, (-0.35f - (0.1f * _e994))));
} else {
let _e1001 = (_e824 == 0i);
let _e1003 = (0.05f * _e994);
if _e1001 {
phi_5875_ = -0.6f;
} else {
if (_e824 == 1i) {
phi_5874_ = -0.36f;
} else {
phi_5874_ = select(-0.26f, -0.5f, (_e824 == 2i));
}
let _e1009 = phi_5874_;
phi_5875_ = _e1009;
}
let _e1011 = phi_5875_;
phi_5876_ = normalize(vec3<f32>(-1f, (select(0.42f, 0.17f, _e1001) + _e1003), (_e1011 + _e1003)));
}
let _e1016 = phi_5876_;
trS = _e1016;
trWin = vec4<f32>(0.2f, 1.15f, 0.5f, 0.36f);
if _e600 {
let _e1017 = trD;
trWin[1u] = (0.48f * _e1017);
let _e1020 = trD;
trWin[3u] = min((_e1020 * 0.1512605f), 0.8f);
}
if _e779 {
let _e1025 = trS;
let _e1029 = trS[2u];
trS = normalize(mix(_e1025, vec3<f32>(-1f, (0.1f + (0.03f * _e994)), (_e1029 * 0.7f)), vec3((_e778 * select(0.75f, 0.45f, _e765)))));
}
let _e1038 = given.uPad;
trWide = (1f + (0.22f * _e1038));
let _e1043 = ((_e824 < 3i) && (_e820 < 4i));
phi_3505_ = _e1043;
if _e1043 {
phi_3505_ = (_e620 > -0.97f);
}
let _e1046 = phi_3505_;
trChair = _e1046;
trBeam = (0.055f - (0.02f * _e767));
let _e1050 = given.uTone;
trSoft = mix(0.07f, 0.006f, _e1050);
let _e1052 = rd_2;
let _e1053 = (vec3<f32>(1f, 1f, 1f) / _e1052);
inv_1 = _e1053;
let _e1055 = rd_2[0u];
if (_e1055 > 0f) {
let _e1057 = trW;
phi_5898_ = _e1057;
} else {
let _e1058 = trW;
phi_5898_ = -(_e1058);
}
let _e1061 = phi_5898_;
let _e1063 = ro_1[0u];
let _e1066 = inv_1[0u];
let _e1067 = ((_e1061 - _e1063) * _e1066);
let _e1069 = rd_2[1u];
let _e1073 = ro_1[1u];
let _e1076 = inv_1[1u];
let _e1077 = ((select(-1f, 1f, (_e1069 > 0f)) - _e1073) * _e1076);
let _e1078 = trD;
let _e1080 = ro_1[2u];
let _e1083 = inv_1[2u];
let _e1084 = ((_e1078 - _e1080) * _e1083);
let _e1085 = min(_e1067, _e1077);
let _e1086 = ro_1[2u];
let _e1088 = inv_1[2u];
let _e1090 = max(0f, (-(_e1086) * _e1088));
let _e1093 = given.uOwn[0i];
let _e1094 = (_e1093 != 0f);
phi_3579_ = _e1094;
if !(_e1094) {
phi_3579_ = _e704;
}
let _e1097 = phi_3579_;
phi_3586_ = _e1097;
if !(_e1097) {
phi_3586_ = _e600;
}
let _e1100 = phi_3586_;
phi_5902_ = _e1085;
if _e1100 {
phi_5902_ = max(_e1085, _e1090);
}
let _e1103 = phi_5902_;
let _e1106 = given.uOwn[4i];
phi_6278_ = 0f;
phi_6255_ = 10000f;
phi_5909_ = _e1103;
if (_e1106 < 0f) {
let _e1108 = trW;
let _e1110 = -(_e1106);
let _e1111 = ((0.36f / _e1108) * _e1110);
let _e1112 = ro_1[1u];
let _e1114 = trW;
let _e1115 = ro_1[0u];
let _e1118 = ((_e1112 + 1f) - (_e1111 * (_e1114 + _e1115)));
let _e1119 = rd_2[1u];
let _e1120 = rd_2[0u];
let _e1122 = (_e1119 - (_e1111 * _e1120));
if ((_e1118 + (_e1122 * _e1090)) < 0f) {
phi_5904_ = _e1090;
} else {
phi_5905_ = 10000f;
if (_e1122 < -0.0001f) {
let _e1127 = ro_1;
let _e1128 = rd_2;
let _e1134 = (_e1127 + (_e1128 * min((-(_e1118) / _e1122), 20f))).xz;
f_4 = _e1134;
param_116 = ((_e1134 * vec2<f32>(1.3f, 1.1f)) + vec2((_e825 * 5f)));
let _e1139 = noise_f((&param_116));
let _e1141 = trW;
let _e1144 = f_4[0u];
let _e1152 = trFar;
let _e1154 = trFar;
phi_5905_ = max((((((((0.24f * _e1139) * smoothstep(-(_e1141), 0.2f, _e1144)) * _e1110) * clamp((_e1122 * -3f), 0f, 1f)) / (1f + ((2f * _e1152) * _e1154))) - _e1118) / _e1122), _e1090);
}
let _e1162 = phi_5905_;
phi_5904_ = _e1162;
}
let _e1164 = phi_5904_;
phi_6278_ = _e1111;
phi_6255_ = _e1164;
phi_5909_ = min(_e1103, _e1164);
}
let _e1167 = phi_6278_;
let _e1169 = phi_6255_;
let _e1171 = phi_5909_;
let _e1172 = min(_e1171, _e1084);
let _e1177 = given.uSpace;
let _e1182 = (1f - exp((-(max((_e1172 - 1f), 0f)) * (0.01f + (0.035f * _e1177)))));
let _e1183 = (_e1084 > 0f);
phi_6128_ = _e816;
phi_6114_ = _e818;
if _e1183 {
let _e1184 = !(_e765);
phi_3720_ = _e1184;
if _e1184 {
phi_3720_ = (_e599 < 0.65f);
}
let _e1187 = phi_3720_;
phi_5999_ = _e816;
if _e1187 {
let _e1188 = ro_1;
let _e1190 = trS;
let _e1192 = ro_1[0u];
let _e1193 = trW;
let _e1196 = trS[0u];
let _e1201 = trWin;
let _e1204 = rd_2;
let _e1206 = trS;
let _e1208 = rd_2[0u];
let _e1209 = trS[0u];
let _e1213 = (_e1204.yz + (_e1206.yz * (_e1208 / -(_e1209))));
let _e1218 = (vec2<f32>(1f, 1f) / (_e1213 + (select(vec2<f32>(0f, 0f), vec2<f32>(1f, 1f), (_e1213 == vec2<f32>(0f, 0f))) * 0.0001f)));
let _e1220 = trWin;
let _e1223 = trWide;
let _e1224 = ((abs(_e1218) * _e1220.zw) * _e1223);
let _e1226 = (-(((_e1188.yz + (_e1190.yz * ((_e1192 + _e1193) / -(_e1196)))) - _e1201.xy)) * _e1218);
t1_1 = (_e1226 - _e1224);
t2_1 = (_e1226 + _e1224);
let _e1230 = t1_1[0u];
let _e1232 = t1_1[1u];
let _e1234 = ro_1[2u];
let _e1236 = inv_1[2u];
let _e1241 = t2_1[0u];
let _e1243 = t2_1[1u];
let _e1246 = trSun;
let _e1252 = given.uTexture;
if _e808 {
phi_5946_ = (1f - smoothstep(0.2f, 0.65f, _e599));
} else {
phi_5946_ = 1f;
}
let _e1259 = phi_5946_;
phi_5999_ = (_e816 + ((((_e1246 * _e818) * max((min(min(_e1241, _e1243), _e1172) - max(max(_e1230, _e1232), max(0f, (-(_e1234) * _e1236)))), 0f)) * (0.006f + (0.01f * _e1252))) * _e1259));
}
let _e1263 = phi_5999_;
let _e1265 = (_e1184 && (_e820 == 0i));
phi_3848_ = _e1265;
if _e1265 {
let _e1267 = given.uTexture;
phi_3848_ = (_e1267 > 0.01f);
}
let _e1270 = phi_3848_;
phi_6018_ = _e1263;
if _e1270 {
let _e1271 = ro_1[2u];
let _e1273 = inv_1[2u];
let _e1274 = ((1.9f - _e1271) * _e1273);
phi_6019_ = _e1263;
if ((_e1274 > 0.3f) && (_e1274 < _e1172)) {
let _e1278 = ro_1;
let _e1279 = rd_2;
let _e1281 = (_e1278 + (_e1279 * _e1274));
let _e1292 = ((_e1281.xy * 17f) + vec2<f32>((0.5f * sin((_e660 * 0.05f))), (0.6f * cos(((_e660 * 0.04f) + _e825)))));
param_117 = floor(_e1292);
let _e1294 = hash22_f((&param_117));
h_2 = _e1294;
let _e1307 = ((_e683 * _e1274) * 17f);
let _e1309 = h_2[0u];
let _e1311 = h_2[0u];
let _e1313 = (0.01f + ((0.022f * _e1309) * _e1311));
let _e1320 = h_2[1u];
let _e1325 = (((1f - smoothstep((_e1313 - _e1307), (_e1313 + _e1307), length((((fract(_e1292) - vec2<f32>(0.25f, 0.25f)) - (_e1294 * 0.5f)) - (sin((vec2((_e660 * 0.3f)) + (_e1294 * 40f))) * 0.12f))))) * step(0.3f, _e1320)) * min(1f, (_e1313 / _e1307)));
phi_6020_ = _e1263;
if (_e1325 > 0f) {
param_118 = _e1281;
let _e1328 = trS;
param_119 = _e1328;
let _e1329 = trPatch_f((&param_118), (&param_119));
let _e1333 = given.uTexture;
phi_6020_ = (_e1263 + (((((_e1329 * (_e818 * _e1325)) * 0.3f) * _e1333) * smoothstep(0.3f, 0.8f, _e1274)) * smoothstep(0f, 0.1f, _e657)));
}
let _e1341 = phi_6020_;
phi_6019_ = _e1341;
}
let _e1343 = phi_6019_;
phi_6018_ = _e1343;
}
let _e1345 = phi_6018_;
let _e1346 = trChair;
phi_6080_ = _e1345;
phi_6026_ = _e818;
if _e1346 {
let _e1347 = ro_1;
param_120 = _e1347;
param_121 = _e1053;
let _e1348 = trHull;
param_122 = _e1348;
let _e1349 = trHullBy;
param_123 = _e1349;
let _e1350 = trBox_f((&param_120), (&param_121), (&param_122), (&param_123));
g_1 = _e1350;
let _e1352 = g_1[1u];
let _e1354 = g_1[0u];
let _e1355 = (_e1352 > _e1354);
phi_3995_ = _e1355;
if _e1355 {
let _e1356 = g_1[0u];
phi_3995_ = (_e1356 > 0f);
}
let _e1359 = phi_3995_;
phi_4002_ = _e1359;
if _e1359 {
let _e1360 = g_1[0u];
phi_4002_ = (_e1360 < _e1172);
}
let _e1363 = phi_4002_;
phi_6081_ = _e1345;
phi_6027_ = _e818;
if _e1363 {
phi_6012_ = 0f;
phi_6002_ = _e1172;
phi_6001_ = -1i;
phi_6000_ = 0i;
loop {
let _e1365 = phi_6012_;
let _e1367 = phi_6002_;
let _e1369 = phi_6001_;
let _e1371 = phi_6000_;
local_2 = _e1369;
local_3 = _e1369;
local_4 = _e1367;
local_5 = _e1365;
local_6 = _e1367;
local_7 = _e1365;
if (_e1371 < 7i) {
param_124 = _e1371;
trPart_f((&param_124), (&param_125), (&param_126));
let _e1373 = param_125;
let _e1374 = param_126;
let _e1375 = trChairMid;
let _e1377 = ro_1;
param_127 = _e1377;
param_128 = _e1053;
param_129 = (_e1375 + _e1373);
param_130 = _e1374;
let _e1378 = trBox_f((&param_127), (&param_128), (&param_129), (&param_130));
g_1 = _e1378;
let _e1379 = g_1[1u];
let _e1380 = g_1[0u];
let _e1381 = (_e1379 > _e1380);
phi_4048_ = _e1381;
if _e1381 {
let _e1382 = g_1[0u];
phi_4048_ = (_e1382 > 0f);
}
let _e1385 = phi_4048_;
phi_4055_ = _e1385;
if _e1385 {
let _e1386 = g_1[0u];
phi_4055_ = (_e1386 < _e1172);
}
let _e1389 = phi_4055_;
phi_6450_ = _e1365;
phi_6444_ = _e1367;
phi_6440_ = _e1369;
if _e1389 {
let _e1390 = g_1[0u];
let _e1393 = g_1[1u];
let _e1394 = g_1[0u];
let _e1398 = g_1[0u];
phi_6445_ = _e1367;
phi_6443_ = _e1369;
if (_e1398 < _e1367) {
let _e1400 = g_1[0u];
phi_6445_ = _e1400;
phi_6443_ = _e1371;
}
let _e1402 = phi_6445_;
let _e1404 = phi_6443_;
phi_6450_ = max(_e1365, smoothstep(0f, ((_e683 * _e1390) * 2f), (_e1393 - _e1394)));
phi_6444_ = _e1402;
phi_6440_ = _e1404;
}
let _e1406 = phi_6450_;
let _e1408 = phi_6444_;
let _e1410 = phi_6440_;
local_10 = _e1406;
local_11 = _e1408;
local_12 = _e1410;
continue;
} else {
break;
}
continuing {
let _e2129 = local_10;
phi_6012_ = _e2129;
let _e2132 = local_11;
phi_6002_ = _e2132;
let _e2135 = local_12;
phi_6001_ = _e2135;
phi_6000_ = (_e1371 + 1i);
}
}
let _e1413 = local_2;
phi_6082_ = _e1345;
phi_6028_ = _e818;
if (_e1413 >= 0i) {
let _e1416 = local_3;
param_131 = _e1416;
trPart_f((&param_131), (&param_132), (&param_133));
let _e1417 = param_132;
let _e1418 = param_133;
let _e1419 = ro_1;
let _e1420 = rd_2;
let _e1422 = local_4;
let _e1425 = trChairMid;
let _e1428 = ((((_e1419 + (_e1420 * _e1422)) - _e1425) - _e1417) / _e1418);
ae = abs(_e1428);
let _e1432 = ae[0u];
let _e1434 = ae[1u];
let _e1436 = ae[2u];
if (_e1432 > max(_e1434, _e1436)) {
phi_6003_ = vec3<f32>(1f, 0f, 0f);
} else {
let _e1439 = ae[1u];
let _e1440 = ae[2u];
phi_6003_ = select(vec3<f32>(0f, 0f, 1f), vec3<f32>(0f, 1f, 0f), vec3((_e1439 > _e1440)));
}
let _e1445 = phi_6003_;
let _e1446 = (sign(_e1428) * _e1445);
n_3 = _e1446;
let _e1448 = local_5;
let _e1450 = ro_1;
let _e1451 = rd_2;
let _e1453 = local_6;
let _e1457 = trPaint;
let _e1459 = n_3[1u];
param_134 = (_e1450 + (_e1451 * _e1453));
param_135 = _e1446;
param_136 = mix(select(vec3<f32>(0.075f, 0.058f, 0.046f), vec3<f32>(0.13f, 0.1f, 0.08f), _e774), (_e1457 * (0.9f + (0.1f * _e1459))), _e624);
param_137 = 1f;
let _e1464 = trLit_f((&param_134), (&param_135), (&param_136), (&param_137));
let _e1468 = local_7;
phi_6082_ = (_e1345 + (_e1464 * (_e818 * _e1448)));
phi_6028_ = (_e818 * (1f - _e1468));
}
let _e1472 = phi_6082_;
let _e1474 = phi_6028_;
phi_6081_ = _e1472;
phi_6027_ = _e1474;
}
let _e1476 = phi_6081_;
let _e1478 = phi_6027_;
phi_6080_ = _e1476;
phi_6026_ = _e1478;
}
let _e1480 = phi_6080_;
let _e1482 = phi_6026_;
phi_4182_ = _e1184;
if _e1184 {
phi_4182_ = (abs(_e1093) < 0.95f);
}
let _e1486 = phi_4182_;
phi_6129_ = _e1480;
phi_6083_ = _e1482;
if _e1486 {
let _e1487 = trD;
let _e1488 = vec2<f32>(-0.38f, _e1487);
let _e1490 = swing[1u];
let _e1492 = swing[0u];
let _e1494 = vec2<f32>(_e1490, -(_e1492));
nl = _e1494;
let _e1495 = rd_2;
let _e1497 = dot(_e1495.xz, _e1494);
let _e1498 = ro_1;
let _e1505 = (dot((_e1488 - _e1498.xz), _e1494) / select(_e1497, 0.0001f, (abs(_e1497) < 0.0001f)));
phi_6130_ = _e1480;
phi_6084_ = _e1482;
if ((_e1505 > 0f) && (_e1505 < _e1172)) {
let _e1509 = ro_1;
let _e1510 = rd_2;
let _e1512 = (_e1509 + (_e1510 * _e1505));
q_12 = _e1512;
trPx = (_e683 * _e1505);
let _e1518 = q_12[1u];
let _e1520 = vec2<f32>(dot((_e1512.xz - _e1488), _e773), (_e1518 + 1f));
let _e1521 = abs(_e1093);
let _e1522 = (1f - _e1521);
let _e1524 = (_e1522 * 0.4704f);
param_138 = (_e1520 - vec2<f32>(_e1524, 0.825f));
param_139 = vec2<f32>(_e1524, 0.81f);
let _e1528 = trRect_f((&param_138), (&param_139));
let _e1529 = trPx;
let _e1531 = trPx;
let _e1532 = smoothstep(-(_e1529), _e1531, _e1528);
let _e1533 = (1f - _e1532);
let _e1534 = (_e1533 > 0f);
phi_4278_ = _e1534;
if _e1534 {
phi_4278_ = (_e1521 < 0.95f);
}
let _e1537 = phi_4278_;
phi_6131_ = _e1480;
phi_6085_ = _e1482;
if _e1537 {
param_140 = _e1520;
param_141 = (0.9408f * _e1522);
param_142 = 1f;
let _e1538 = trLeaf_f((&param_140), (&param_141), (&param_142));
let _e1539 = param_142;
phi_6021_ = _e1538;
if (_e792 != 0f) {
let _e1541 = trPaint;
phi_6021_ = mix(_e1538, (_e1541 * select(1f, 0.8f, _e793)), vec3(abs(_e792)));
}
let _e1548 = phi_6021_;
let _e1550 = nl[0u];
let _e1552 = nl[1u];
param_143 = _e1512;
param_144 = (vec3<f32>(_e1550, 0f, _e1552) * -(sign(_e1497)));
param_145 = _e1548;
param_146 = _e1539;
let _e1557 = trLit_f((&param_143), (&param_144), (&param_145), (&param_146));
phi_6131_ = (_e1480 + (mix(_e1557, _e807, vec3(_e1182)) * (_e1482 * _e1533)));
phi_6085_ = (_e1482 * _e1532);
}
let _e1565 = phi_6131_;
let _e1567 = phi_6085_;
phi_6130_ = _e1565;
phi_6084_ = _e1567;
}
let _e1569 = phi_6130_;
let _e1571 = phi_6084_;
phi_6129_ = _e1569;
phi_6083_ = _e1571;
}
let _e1573 = phi_6129_;
let _e1575 = phi_6083_;
if (_e1575 < 0.01f) {
phi_6371_ = _e1573;
phi_6368_ = _e1575;
break;
}
phi_6128_ = _e1573;
phi_6114_ = _e1575;
}
let _e1578 = phi_6128_;
let _e1580 = phi_6114_;
if (_e1183 && (_e1171 < _e1084)) {
let _e1583 = (_e1067 < _e1077);
let _e1584 = (_e1169 <= _e1171);
let _e1585 = ro_1;
let _e1586 = rd_2;
let _e1588 = (_e1585 + (_e1586 * _e1172));
q_13 = _e1588;
if _e1584 {
phi_6304_ = normalize(vec3<f32>(-(_e1167), 1f, 0f));
} else {
if _e1583 {
let _e1592 = rd_2[0u];
phi_6276_ = vec3<f32>(-(sign(_e1592)), 0f, 0f);
} else {
let _e1596 = rd_2[1u];
phi_6276_ = vec3<f32>(0f, -(sign(_e1596)), 0f);
}
let _e1601 = phi_6276_;
phi_6304_ = _e1601;
}
let _e1603 = phi_6304_;
let _e1605 = rd_2;
trPx = ((_e683 * _e1172) / max(abs(dot(_e1605, _e1603)), 0.15f));
if _e1584 {
let _e1611 = q_13[0u];
let _e1613 = _e1588.xz;
param_147 = (_e1613 * 1.7f);
let _e1615 = noise_f((&param_147));
let _e1619 = q_13[2u];
param_148 = (_e1613 * 4f);
let _e1623 = noise_f((&param_148));
let _e1627 = trPx;
let _e1630 = exp((_e1627 * -60f));
let _e1631 = trW;
let _e1632 = q_13[0u];
if _e986 {
phi_6313_ = mix(vec3<f32>(0.6f, 0.47f, 0.34f), vec3<f32>(0.86f, 0.87f, 0.89f), vec3(-(_e792)));
} else {
phi_6313_ = vec3<f32>(0.6f, 0.47f, 0.34f);
}
let _e1639 = phi_6313_;
let _e1642 = given.uKind[2i];
param_149 = (_e1613 * 50f);
let _e1649 = noise_f((&param_149));
param_150 = _e1588;
let _e1658 = trFloor_f((&param_150));
param_151 = _e1588;
param_152 = normalize((_e1603 + ((vec3<f32>(0.1f, 0f, 0.17f) * sin(((((_e1611 * 20f) + (5f * _e1615)) + (_e1619 * 34f)) + (2.5f * _e1623)))) * _e1630)));
param_153 = mix(_e1658, (mix(_e1639, _e1642, vec3((0.3f + (0.4f * max(_e792, 0f))))) * (0.92f + ((0.16f * _e1649) * _e1630))), vec3(smoothstep(0f, 0.1f, (_e1167 * (_e1631 + _e1632)))));
param_154 = 1f;
let _e1662 = trLit_f((&param_151), (&param_152), (&param_153), (&param_154));
phi_6328_ = _e1662;
} else {
if _e1583 {
param_155 = _e1588;
let _e1664 = q_13[2u];
param_156 = _e1664;
param_157 = 1f;
let _e1665 = trWall_f((&param_155), (&param_156), (&param_157));
let _e1666 = param_157;
param_158 = _e1588;
param_159 = _e1603;
param_160 = _e1665;
param_161 = _e1666;
let _e1667 = trLit_f((&param_158), (&param_159), (&param_160), (&param_161));
trGlow = vec3<f32>(0f, 0f, 0f);
let _e1668 = !(_e765);
phi_4535_ = _e1668;
if _e1668 {
let _e1669 = rd_2[0u];
phi_4535_ = (_e1669 < 0f);
}
let _e1672 = phi_4535_;
phi_6330_ = _e1667;
if _e1672 {
let _e1674 = trWin;
let _e1676 = (_e1588.yz - _e1674.xy);
wq = _e1676;
param_162 = _e1676;
let _e1677 = trWin;
param_163 = _e1677.zw;
let _e1679 = trRect_f((&param_162), (&param_163));
let _e1680 = trPx;
phi_6310_ = _e1667;
if (_e1679 < _e1680) {
let _e1683 = wq[0u];
let _e1685 = trWin[2u];
let _e1690 = wq[1u];
let _e1692 = trWin[3u];
let _e1700 = trWin[2u];
let _e1702 = trWin[3u];
e_2 = (abs((fract((vec2<f32>((((_e1683 / _e1685) * 2f) + 2f), ((_e1690 / _e1692) + 1f)) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>((_e1700 * 0.5f), _e1702));
let _e1705 = trPx;
let _e1707 = trPx;
let _e1710 = e_2[0u];
let _e1712 = e_2[1u];
let _e1716 = trPx;
let _e1718 = trPx;
if (_e778 != 0f) {
phi_6307_ = mix(vec3<f32>(0.8f, 0.86f, 0.9f), select(vec3<f32>(0.13f, 0.19f, 0.32f), vec3<f32>(1.25f, 0.72f, 0.42f), vec3(_e779)), vec3(abs(_e778)));
} else {
phi_6307_ = vec3<f32>(0.8f, 0.86f, 0.9f);
}
let _e1729 = phi_6307_;
let _e1730 = trSun;
let _e1733 = wq[0u];
let _e1737 = q_13[1u];
param_164 = ((_e1588.zx * 5f) + vec2(_e1737));
let _e1740 = noise_f((&param_164));
let _e1747 = given.uMic;
let _e1754 = trPx;
let _e1756 = trPx;
phi_6310_ = mix(_e1667, mix(((_e1729 + (_e1730 * 0.12f)) * ((0.72f + (0.4f * smoothstep(-0.2f, 0.4f, (_e1733 + (0.1f * _e1740))))) + (0.4f * _e1747))), vec3<f32>(0.32f, 0.32f, 0.31f), vec3((max((1f - smoothstep((0.015f - _e1705), (0.015f + _e1707), min(_e1710, _e1712))), smoothstep((-0.03f - _e1716), (-0.03f + _e1718), _e1679)) * 0.8f))), vec3((1f - smoothstep(-(_e1754), _e1756, _e1679))));
}
let _e1762 = phi_6310_;
param_165 = (_e1679 - 0.07f);
param_166 = 0.008f;
let _e1764 = trLine_f((&param_165), (&param_166));
phi_6330_ = (_e1762 * (1f - (0.3f * _e1764)));
}
let _e1769 = phi_6330_;
phi_6329_ = _e1769;
} else {
let _e1770 = rd_2[1u];
if (_e1770 < 0f) {
let _e1772 = trChair;
phi_6306_ = 1f;
if _e1772 {
let _e1774 = trD;
let _e1781 = length(max((abs((_e1588.xz - vec2<f32>(0.86f, (_e1774 - 0.26f)))) - vec2<f32>(0.1f, 0.1f)), vec2<f32>(0f, 0f)));
phi_6306_ = (1f - (0.55f * exp((_e1781 * -9f))));
}
let _e1788 = phi_6306_;
param_167 = _e1588;
let _e1789 = trFloor_f((&param_167));
param_168 = _e1588;
param_169 = _e1603;
param_170 = _e1789;
param_171 = _e1788;
let _e1790 = trLit_f((&param_168), (&param_169), (&param_170), (&param_171));
phi_6332_ = _e1790;
if (_e1106 > 0f) {
param_172 = _e1588;
let _e1792 = rd_2;
param_173 = _e1792;
param_174 = _e1790;
let _e1793 = trFar;
param_175 = _e1793;
param_176 = _e825;
let _e1794 = trWater_f((&param_172), (&param_173), (&param_174), (&param_175), (&param_176));
phi_6332_ = mix(_e1790, _e1794, vec3(_e1106));
}
let _e1798 = phi_6332_;
phi_6331_ = _e1798;
} else {
if !(_e765) {
let _e1801 = trD;
let _e1804 = (_e1588.xz - vec2<f32>(0f, (_e1801 * 0.5f)));
let _e1805 = trW;
let _e1807 = trD;
param_177 = _e1804;
param_178 = vec2<f32>((_e1805 - 0.32f), ((_e1807 * 0.5f) - 0.32f));
let _e1811 = trRect_f((&param_177), (&param_178));
let _e1812 = length(_e1804);
param_179 = _e1811;
param_180 = 0.014f;
let _e1813 = trLine_f((&param_179), (&param_180));
param_181 = (_e1811 + 0.03f);
param_182 = 0.012f;
let _e1816 = trLine_f((&param_181), (&param_182));
param_183 = (_e1811 + 0.07f);
param_184 = 0.008f;
let _e1820 = trLine_f((&param_183), (&param_184));
param_185 = (_e1812 - 0.29f);
param_186 = 0.011f;
let _e1824 = trLine_f((&param_185), (&param_186));
param_187 = (_e1812 - 0.267f);
param_188 = 0.009f;
let _e1828 = trLine_f((&param_187), (&param_188));
param_189 = (_e1812 - 0.19f);
param_190 = 0.009f;
let _e1832 = trLine_f((&param_189), (&param_190));
param_191 = (_e1812 - 0.06f);
param_192 = 0.012f;
let _e1836 = trLine_f((&param_191), (&param_192));
param_193 = _e1588;
param_194 = _e1603;
param_195 = vec3<f32>(0.6f, 0.6f, 0.585f);
param_196 = (1f - (((((((0.34f * _e1813) - (0.16f * _e1816)) + (0.22f * _e1820)) + (0.22f * _e1824)) - (0.14f * _e1828)) + (0.17f * _e1832)) + (0.22f * _e1836)));
let _e1840 = trLit_f((&param_193), (&param_194), (&param_195), (&param_196));
phi_6333_ = _e1840;
} else {
let _e1841 = rd_2;
param_197 = _e1841;
param_198 = _e825;
let _e1842 = trSky_f((&param_197), (&param_198));
let _e1844 = q_13[2u];
let _e1845 = trD;
let _e1852 = trD;
let _e1855 = trPaint;
let _e1857 = trBeam;
let _e1858 = trPx;
let _e1860 = trBeam;
let _e1861 = trPx;
phi_6333_ = mix(_e1842, (_e1855 * 0.3f), vec3((1f - smoothstep((_e1857 - _e1858), (_e1860 + _e1861), (((0.5f - abs((fract(((_e1844 / _e1845) * 4f)) - 0.5f))) * _e1852) * 0.25f)))));
}
let _e1868 = phi_6333_;
phi_6331_ = _e1868;
}
let _e1870 = phi_6331_;
phi_6329_ = _e1870;
}
let _e1872 = phi_6329_;
phi_6328_ = _e1872;
}
let _e1874 = phi_6328_;
phi_6371_ = (_e1578 + (mix(_e1874, _e807, vec3(_e1182)) * _e1580));
phi_6368_ = 0f;
break;
}
phi_6152_ = _e1578;
phi_6134_ = _e1580;
if _e1183 {
let _e1879 = ro_1;
let _e1880 = rd_2;
let _e1882 = (_e1879 + (_e1880 * _e1084));
q_14 = _e1882;
trPx = (_e683 * _e1084);
param_199 = _e1882.xy;
let _e1885 = trHole_f((&param_199));
let _e1886 = trPx;
let _e1888 = trPx;
let _e1889 = smoothstep(-(_e1886), _e1888, _e1885);
let _e1890 = (1f - _e1889);
phi_6153_ = _e1578;
phi_6135_ = _e1580;
if (_e1890 < 1f) {
param_200 = _e1882;
let _e1893 = q_14[0u];
param_201 = _e1893;
param_202 = 1f;
let _e1894 = trWall_f((&param_200), (&param_201), (&param_202));
let _e1895 = param_202;
phi_6111_ = _e1895;
phi_6109_ = _e1894;
if !(_e765) {
let _e1897 = trPx;
let _e1899 = trPx;
let _e1902 = (1f - smoothstep((0.115f - _e1897), (0.115f + _e1899), _e1885));
phi_6112_ = _e1895;
phi_6110_ = _e1894;
if (_e1902 > 0f) {
if _e793 {
let _e1904 = trPaint;
phi_6107_ = mix(vec3<f32>(0.6f, 0.59f, 0.565f), ((_e1904 * 1.25f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e792));
} else {
phi_6107_ = vec3<f32>(0.6f, 0.59f, 0.565f);
}
let _e1910 = phi_6107_;
param_203 = (_e1885 - 0.11f);
param_204 = 0.007f;
let _e1915 = trLine_f((&param_203), (&param_204));
param_205 = (_e1885 - 0.075f);
param_206 = 0.006f;
let _e1919 = trLine_f((&param_205), (&param_206));
param_207 = (_e1885 - 0.085f);
param_208 = 0.006f;
let _e1923 = trLine_f((&param_207), (&param_208));
param_209 = (_e1885 - 0.02f);
param_210 = 0.006f;
let _e1927 = trLine_f((&param_209), (&param_210));
phi_6112_ = (mix(_e1895, 1f, _e1902) * ((((1f - (0.3f * _e1915)) - (0.2f * _e1919)) + (0.12f * _e1923)) - (0.15f * _e1927)));
phi_6110_ = mix(_e1894, _e1910, vec3(_e1902));
}
let _e1932 = phi_6112_;
let _e1934 = phi_6110_;
phi_6111_ = _e1932;
phi_6109_ = _e1934;
}
let _e1936 = phi_6111_;
let _e1938 = phi_6109_;
param_211 = _e1882;
param_212 = vec3<f32>(0f, 0f, -1f);
param_213 = _e1938;
param_214 = _e1936;
let _e1939 = trLit_f((&param_211), (&param_212), (&param_213), (&param_214));
trGlow = vec3<f32>(0f, 0f, 0f);
phi_6153_ = (_e1578 + (mix(_e1939, _e807, vec3(_e1182)) * (_e1580 * _e1889)));
phi_6135_ = (_e1580 * _e1890);
}
let _e1947 = phi_6153_;
let _e1949 = phi_6135_;
phi_6152_ = _e1947;
phi_6134_ = _e1949;
}
let _e1951 = phi_6152_;
let _e1953 = phi_6134_;
if (_e1953 < 0.01f) {
phi_6371_ = _e1951;
phi_6368_ = _e1953;
break;
}
let _e1955 = trL;
let _e1956 = ro_1[2u];
let _e1958 = inv_1[2u];
let _e1959 = ((_e1955 - _e1956) * _e1958);
let _e1960 = ro_1;
let _e1961 = rd_2;
let _e1963 = (_e1960 + (_e1961 * _e1959));
q_15 = _e1963;
trPx = (_e683 * _e1959);
let _e1965 = _e1963.xy;
param_215 = _e1965;
let _e1966 = trHole_f((&param_215));
let _e1967 = trPx;
let _e1969 = trPx;
let _e1971 = q_15[1u];
let _e1974 = smoothstep(-(_e1967), _e1969, max(_e1966, (-1f - _e1971)));
phi_6372_ = _e1951;
phi_6156_ = _e1953;
if (_e1974 > 0f) {
param_216 = (_e1965 + vec2<f32>(0.01f, 0f));
let _e1977 = trHole_f((&param_216));
param_217 = (_e1965 + vec2<f32>(0f, 0.01f));
let _e1980 = trHole_f((&param_217));
let _e1983 = (vec2<f32>((_e1977 - _e1966), (_e1980 - _e1966)) * -100f);
let _e1984 = q_15[1u];
let _e1986 = ((-1f - _e1984) > _e1966);
if _e1986 {
phi_6136_ = vec3<f32>(0f, 1f, 0f);
} else {
phi_6136_ = vec3<f32>(_e1983.x, _e1983.y, 0f);
}
let _e1991 = phi_6136_;
n_4 = _e1991;
if _e1986 {
param_218 = _e1963;
let _e1992 = trFloor_f((&param_218));
phi_6139_ = _e1992;
} else {
if _e765 {
let _e1993 = trPaint;
phi_6138_ = _e1993;
} else {
if _e793 {
let _e1994 = trPaint;
phi_6137_ = mix(vec3<f32>(0.58f, 0.57f, 0.55f), (_e1994 * 1.1f), vec3(_e792));
} else {
phi_6137_ = vec3<f32>(0.58f, 0.57f, 0.55f);
}
let _e1999 = phi_6137_;
phi_6138_ = _e1999;
}
let _e2001 = phi_6138_;
phi_6139_ = _e2001;
}
let _e2003 = phi_6139_;
let _e2004 = trAmb;
let _e2007 = given.uMic;
let _e2011 = n_4[0u];
let _e2018 = n_4[1u];
phi_6372_ = (_e1951 + (mix((((_e2003 * _e2004) * (1f + _e2007)) * ((0.42f + ((0.22f * _e2011) * select(-1f, -0.2f, _e765))) + (select(0.1f, 0.3f, _e765) * _e2018))), _e807, vec3(_e1182)) * (_e1953 * _e1974)));
phi_6156_ = (_e1953 * (1f - _e1974));
}
let _e2030 = phi_6372_;
let _e2032 = phi_6156_;
local_8 = _e2030;
local_9 = _e2032;
if (_e2032 < 0.01f) {
phi_6371_ = _e2030;
phi_6368_ = _e2032;
break;
}
let _e2034 = trL;
let _e2035 = ro_1[2u];
ro_1[2u] = (_e2035 - _e2034);
if _e704 {
let _e2037 = ro_1;
let _e2039 = (_e757 * _e2037.xy);
ro_1[0u] = _e2039.x;
ro_1[1u] = _e2039.y;
let _e2042 = rd_2;
let _e2044 = (_e757 * _e2042.xy);
rd_2[0u] = _e2044.x;
rd_2[1u] = _e2044.y;
let _e2047 = rd_2;
rd_2 = (_e2047 + (select(vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f), (_e2047 == vec3<f32>(0f, 0f, 0f))) * 0.00001f));
} else {
let _e2052 = ro_1[1u];
let _e2054 = ro_1[0u];
let _e2056 = (vec2<f32>(-(_e2052), _e2054) * _e686);
ro_1[0u] = _e2056.x;
ro_1[1u] = _e2056.y;
let _e2059 = rd_2[1u];
let _e2061 = rd_2[0u];
let _e2063 = (vec2<f32>(-(_e2059), _e2061) * _e686);
rd_2[0u] = _e2063.x;
rd_2[1u] = _e2063.y;
}
continue;
} else {
break;
}
continuing {
let _e2089 = local_8;
phi_5968_ = _e2089;
let _e2092 = local_9;
phi_5930_ = _e2092;
phi_5852_ = (_e820 + 1i);
}
}
let _e2068 = phi_6371_;
let _e2070 = phi_6368_;
param_219 = ((_e2068 + ((_e807 * _e2070) * 0.8f)) * select(1.35f, 1.05f, _e765));
param_220 = _e765;
let _e2076 = trTone_f((&param_219), (&param_220));
return _e2076;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_221: f32;
var phi_6482_: f32;
let _e462 = given.uStand[0u];
param_221 = _e462;
let _e463 = rot_f((&param_221));
let _e464 = (*p_5);
(*p_5) = (_e463 * _e464);
let _e468 = given.uBend[0u];
if (_e468 > 1.5f) {
let _e470 = (6.2831855f / _e468);
let _e471 = (*p_5);
let _e472 = length(_e471);
if (_e472 > 0.00001f) {
let _e475 = (*p_5)[1u];
let _e477 = (*p_5)[0u];
phi_6482_ = atan2(_e475, _e477);
} else {
phi_6482_ = 0f;
}
let _e480 = phi_6482_;
let _e487 = abs(((_e480 - (floor((_e480 / _e470)) * _e470)) - (3.1415927f / _e468)));
(*p_5) = (vec2<f32>(cos(_e487), sin(_e487)) * _e472);
}
let _e494 = given.uBend[1u];
let _e496 = (*p_5);
let _e497 = (*p_5);
let _e502 = (*p_5);
(*p_5) = (_e502 * max(0.2f, (1f + ((0.55f * _e494) * dot(_e496, _e497)))));
let _e506 = given.uBend[2u];
let _e509 = (*p_5)[1u];
let _e512 = given.uTime;
let _e516 = (*p_5)[1u];
let _e524 = (*p_5)[0u];
let _e529 = (*p_5)[0u];
let _e538 = (*p_5);
(*p_5) = (_e538 + (vec2<f32>((sin(((_e509 * 9f) + (_e512 * 0.53f))) + (0.6f * sin(((_e516 * 21f) - (_e512 * 0.71f))))), (sin(((_e524 * 8f) - (_e512 * 0.47f))) + (0.6f * sin(((_e529 * 19f) + (_e512 * 0.67f)))))) * (0.02f * _e506)));
let _e540 = (*p_5);
let _e543 = given.uStand[3u];
let _e547 = given.uStand;
return ((_e540 / vec2(_e543)) + _e547.yz);
}
fn main_1() {
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: vec3<f32>;
var param_225: vec2<f32>;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: vec2<f32>;
var phi_5815_: vec2<f32>;
var phi_5816_: vec3<f32>;
let _e467 = gl_FragCoord_1[0u];
let _e470 = given.uRes[1u];
let _e472 = gl_FragCoord_1[1u];
let _e474 = gl_FragCoord_1;
let _e479 = vec4<f32>(_e467, (_e470 - _e472), _e474.z, _e474.w).xy;
let _e481 = given.uRes;
let _e485 = ((_e479 - (_e481 * 0.5f)) / vec2(_e470));
let _e487 = given.uSize;
let _e490 = (_e485 / vec2((0.5f + _e487)));
let _e492 = given.uWorld;
let _e493 = (_e492 > 0.5f);
phi_5815_ = _e490;
if _e493 {
param_222 = _e490;
let _e494 = worldStand_f((&param_222));
phi_5815_ = _e494;
}
let _e496 = phi_5815_;
param_223 = _e496;
let _e497 = render_f((&param_223));
let _e498 = max(_e497, vec3<f32>(0f, 0f, 0f));
phi_5816_ = _e498;
if _e493 {
param_224 = _e498;
param_225 = _e485;
let _e499 = worldColour_f((&param_224), (&param_225));
phi_5816_ = _e499;
}
let _e501 = phi_5816_;
param_226 = _e501;
let _e503 = given.uHue;
param_227 = _e503;
let _e504 = hueShift_f((&param_226), (&param_227));
param_228 = _e504;
let _e505 = grade_f((&param_228));
let _e507 = given.uTime;
param_229 = (_e479 + vec2((fract(_e507) * 91.7f)));
let _e512 = hash21_f((&param_229));
let _e517 = clamp((_e505 + vec3(((_e512 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e517.x, _e517.y, _e517.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
