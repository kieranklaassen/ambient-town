const table_0: array<mat2x2<f32>, 4> = array<mat2x2<f32>, 4>(mat2x2<f32>(vec2<f32>(0.8776f, -0.4794f), vec2<f32>(0.4794f, 0.8776f)), mat2x2<f32>(vec2<f32>(-0.0292f, -0.9996f), vec2<f32>(0.9996f, -0.0292f)), mat2x2<f32>(vec2<f32>(-0.9041f, -0.4274f), vec2<f32>(0.4274f, -0.9041f)), mat2x2<f32>(vec2<f32>(-0.791f, 0.6119f), vec2<f32>(-0.6119f, -0.791f)));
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
var<private> scPx: f32;
var<private> scAmber: vec3<f32>;
var<private> scR: f32;
var<private> scNear: f32;
var<private> scOpen: f32;
var<private> scG: vec2<f32>;
var<private> scVp: vec2<f32>;
var<private> scM: vec2<f32>;
var<private> scC: vec2<f32>;
var<private> scV2_: vec2<f32>;
var<private> scQ: vec2<f32>;
var<private> scGap: f32;
var<private> scUp: bool;
var<private> scX: f32;
var<private> scY: f32;
var<private> scDown: bool;
var<private> scAir: vec3<f32>;
var<private> scWet: vec3<f32>;
var<private> scSea: f32;
var<private> scCol: array<vec3<f32>, 5>;
var<private> scPale: vec3<f32>;
var<private> scLit: f32;
var<private> scRed: vec3<f32>;
var<private> scLv: vec4<f32>;
var<private> scGlare: f32;
var<private> scDr: f32;
var<private> scV: vec2<f32>;
var<private> scTail: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e474 = (*p);
(*p) = fract((_e474 * vec2<f32>(105.354f, 406.228f)));
let _e477 = (*p);
let _e478 = (*p);
let _e481 = (*p);
(*p) = (_e481 + vec2(dot(_e477, (_e478 + vec2<f32>(47.04f, 47.04f)))));
let _e485 = (*p)[0u];
let _e487 = (*p)[1u];
return fract((_e485 * _e487));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e474 = (*c);
let _e482 = (*c)[2u];
let _e486 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e474.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e486)) * _e482);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e476 = (*c_1);
let _e481 = (*c_1);
let _e487 = (*c_1)[2u];
let _e489 = (*c_1)[1u];
let _e492 = mix(vec4<f32>(_e476.z, _e476.y, -1f, 0.6666667f), vec4<f32>(_e481.y, _e481.z, 0f, -0.33333334f), vec4(step(_e487, _e489)));
q = _e492;
let _e495 = (*c_1)[0u];
let _e500 = (*c_1)[0u];
let _e505 = q[0u];
let _e506 = (*c_1)[0u];
r = mix(vec4<f32>(_e492.x, _e492.y, _e492.w, _e495), vec4<f32>(_e500, _e492.y, _e492.z, _e492.x), vec4(step(_e505, _e506)));
let _e511 = r[0u];
let _e513 = r[3u];
let _e515 = r[1u];
let _e517 = (_e511 - min(_e513, _e515));
let _e519 = r[2u];
let _e520 = r[3u];
let _e521 = r[1u];
let _e528 = r[0u];
let _e531 = r[0u];
return vec3<f32>(abs((_e519 + ((_e520 - _e521) / ((6f * _e517) + 0.000001f)))), (_e517 / (_e528 + 0.000001f)), _e531);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6649_: bool;
let _e478 = given.uCalm;
let _e479 = (_e478 <= 0f);
phi_6649_ = _e479;
if _e479 {
let _e481 = given.uPull;
phi_6649_ = (_e481 <= 0f);
}
let _e484 = phi_6649_;
if _e484 {
let _e485 = (*c_2);
return _e485;
}
let _e486 = (*c_2);
param = _e486;
let _e487 = gradeToHsv_f((&param));
h = _e487;
let _e489 = given.uArcMid;
let _e491 = given.uArcWide;
let _e493 = h[0u];
let _e501 = h[1u];
let _e504 = h[2u];
param_1 = vec3<f32>(fract((_e489 + (_e491 * sin((6.2831855f * (_e493 - 0.32f)))))), (_e501 * 0.9f), _e504);
let _e506 = gradeToRgb_f((&param_1));
let _e507 = (*c_2);
let _e509 = given.uPull;
(*c_2) = mix(_e507, _e506, vec3(_e509));
let _e512 = (*c_2);
let _e514 = (*c_2);
(*c_2) = mix(_e514, vec3(dot(_e512, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e478));
let _e518 = min(_e478, 0.5f);
let _e519 = (*c_2);
return ((_e519 * (1f - (0.2f * _e518))) + vec3((0.024f * _e518)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e475 = (*turn);
let _e476 = (_e475 * 6.2831855f);
let _e477 = cos(_e476);
let _e478 = (*c_3);
let _e480 = (*c_3);
let _e485 = (*c_3);
return (((_e478 * _e477) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e480) * sin(_e476))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e485)) * (1f - _e477)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e474 = (*c_4);
return dot(_e474, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7423_: f32;
var phi_7424_: vec3<f32>;
var phi_7425_: f32;
let _e478 = (*c_5);
let _e482 = given.uTouch[0u];
(*c_5) = (min(_e478, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e482)));
let _e486 = (*c_5);
let _e489 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e486, vec3((1f + (select(1.1f, 0.7f, (_e489 < 0f)) * _e489)))), vec3<f32>(0f, 0f, 0f));
let _e497 = (*c_5);
param_2 = _e497;
let _e498 = worldLight_f((&param_2));
let _e501 = given.uTouch[3u];
phi_7423_ = _e498;
if (_e501 > 0f) {
let _e503 = (*c_5);
(*c_5) = max((_e503 + vec3((_e501 * (1f - (2f * min(_e498, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e511 = (*c_5);
param_3 = _e511;
let _e512 = worldLight_f((&param_3));
phi_7423_ = _e512;
}
let _e514 = phi_7423_;
let _e516 = given.uToned;
if (_e516 > 0f) {
let _e518 = clamp(_e514, 0f, 1f);
if (_e518 < 0.5f) {
let _e522 = given.uTones[0i];
let _e525 = given.uTones[1i];
phi_7424_ = mix(_e522, _e525, vec3(smoothstep(0f, 0.5f, _e518)));
} else {
let _e531 = given.uTones[1i];
let _e534 = given.uTones[2i];
phi_7424_ = mix(_e531, _e534, vec3(smoothstep(0.5f, 1f, _e518)));
}
let _e539 = phi_7424_;
let _e540 = (*c_5);
(*c_5) = mix(_e540, _e539, vec3(_e516));
}
let _e543 = (*c_5);
param_4 = _e543;
let _e544 = worldLight_f((&param_4));
let _e546 = (*c_5);
let _e549 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e544), _e546, vec3((1f + (select(1.2f, 1f, (_e549 < 0f)) * _e549)))), vec3<f32>(0f, 0f, 0f));
let _e559 = given.uMist[3u];
if (_e559 > 0f) {
let _e562 = (*p_1)[1u];
let _e564 = clamp((0.5f + _e562), 0f, 1f);
let _e566 = given.uMistFrom;
if (_e566 < 0f) {
phi_7425_ = mix(1f, (1f - _e564), -(_e566));
} else {
phi_7425_ = mix(1f, _e564, _e566);
}
let _e573 = phi_7425_;
let _e574 = (*c_5);
let _e576 = given.uMist;
(*c_5) = mix(_e574, _e576.xyz, vec3(clamp((_e559 * mix(1f, (1.4f * _e573), abs(_e566))), 0f, 1f)));
}
let _e585 = (*c_5);
let _e587 = given.uEdge;
let _e588 = (*p_1);
return (_e585 * (1f - (_e587 * smoothstep(0.3f, 1.05f, length((_e588 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e474 = (*light);
(*light) = max(_e474, vec3<f32>(0f, 0f, 0f));
let _e476 = (*light);
let _e477 = (*light);
let _e481 = (*light);
(*light) = ((_e476 * (vec3<f32>(1f, 1f, 1f) + (_e477 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e481));
let _e484 = (*light);
return pow(_e484, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn scBlades_f(v: ptr<function, vec2<f32>>) -> f32 {
var a: vec2<f32>;
let _e475 = (*v);
a = abs((mat2x2<f32>(vec2<f32>(0.966f, 0.259f), vec2<f32>(-0.259f, 0.966f)) * _e475));
let _e478 = (*v);
let _e481 = a[0u];
let _e484 = a[1u];
let _e487 = a[1u];
return mix(length(_e478), (max(((_e481 * 0.866f) + (_e484 * 0.5f)), _e487) * 1.06f), 0.6f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e474 = (*n);
return fract((sin((_e474 * 127.1f)) * 43758.547f));
}
fn scFall_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e476 = (*b);
let _e477 = (*a_1);
let _e478 = (*x);
return (1f - smoothstep(_e476, _e477, _e478));
}
fn scWalker_f(q_1: ptr<function, vec2<f32>>, b_1: ptr<function, f32>) -> f32 {
var u: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e483 = given.uTime;
let _e488 = (*q_1)[0u];
(*q_1)[0u] = (_e488 - (0.1f * sin((_e483 * 0.31f))));
let _e490 = (*q_1);
let _e491 = (_e490 - vec2<f32>(0.08f, 1.75f));
u = _e491;
let _e496 = u[1u];
let _e500 = u[0u];
let _e504 = (*q_1);
let _e506 = (*q_1)[1u];
let _e511 = (*q_1)[1u];
param_5 = 1.75f;
param_6 = 1.35f;
let _e514 = (*q_1)[1u];
param_7 = _e514;
let _e515 = scFall_f((&param_5), (&param_6), (&param_7));
let _e518 = (*b_1);
let _e521 = (*b_1);
param_8 = _e521;
param_9 = -(_e518);
param_10 = min(max((length((_e491 * vec2<f32>(0.82f, 1.15f))) - 0.52f), ((-0.02f - _e496) + (0.1f * _e500))), (length((_e504 - vec2<f32>(0f, clamp(_e506, 0.15f, 1.55f)))) - (mix(0.15f, 0.27f, smoothstep(0.1f, 1.2f, _e511)) * _e515)));
let _e522 = scFall_f((&param_8), (&param_9), (&param_10));
return _e522;
}
fn scOn_f(col: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e478 = given.uOwn[3i];
let _e479 = max(_e478, 0f);
if (_e479 <= 0f) {
let _e481 = (*col);
let _e482 = (*l);
let _e483 = (*k);
return (_e481 + (_e482 * _e483));
}
let _e487 = (*l)[0u];
let _e489 = (*l)[1u];
let _e491 = (*l)[2u];
let _e493 = max(_e487, max(_e489, _e491));
let _e497 = (*l);
let _e501 = (*col);
let _e502 = (*l);
let _e503 = (*k);
let _e506 = (*col);
let _e507 = (*k);
return mix((_e501 + (_e502 * _e503)), (_e506 * exp(((((vec3<f32>(1f, 1f, 1f) - (_e497 / vec3(max(_e493, 0.001f)))) * 1.9f) + vec3<f32>(0.22f, 0.22f, 0.22f)) * (-(_e507) * (_e493 / (1f + (0.7f * _e493))))))), vec3(_e479));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
let _e479 = (*p_2);
let _e480 = floor(_e479);
let _e481 = (*p_2);
let _e482 = fract(_e481);
f = ((_e482 * _e482) * (vec2<f32>(3f, 3f) - (_e482 * 2f)));
param_11 = _e480;
let _e487 = hash21_f((&param_11));
param_12 = (_e480 + vec2<f32>(1f, 0f));
let _e489 = hash21_f((&param_12));
let _e491 = f[0u];
param_13 = (_e480 + vec2<f32>(0f, 1f));
let _e494 = hash21_f((&param_13));
param_14 = (_e480 + vec2<f32>(1f, 1f));
let _e496 = hash21_f((&param_14));
let _e497 = f[0u];
let _e500 = f[1u];
return mix(mix(_e487, _e489, _e491), mix(_e494, _e496, _e497), _e500);
}
fn scSky_f(q_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var m: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: vec2<f32>;
var phi_6828_: vec3<f32>;
var phi_6829_: vec3<f32>;
let _e480 = (*q_2)[1u];
let _e484 = (*q_2)[1u];
let _e489 = (*q_2)[0u];
let _e491 = (*q_2)[0u];
let _e497 = (mix(mix(vec3<f32>(0.22f, 0.095f, 0.07f), vec3<f32>(0.05f, 0.06f, 0.125f), vec3(smoothstep(0f, 0.19f, _e480))), vec3<f32>(0.01f, 0.02f, 0.06f), vec3(smoothstep(0.12f, 0.55f, _e484))) * (0.5f + (0.6f * exp(((-(_e489) * _e491) * 3f)))));
let _e500 = given.uOwn[3i];
let _e501 = max(_e500, 0f);
phi_6828_ = _e497;
if (_e501 > 0f) {
let _e505 = given.uKind[0i];
let _e507 = (*q_2)[1u];
phi_6828_ = mix(_e497, mix(vec3<f32>(1.5f, 1.42f, 1.3f), mix(vec3<f32>(0.95f, 1.08f, 1.2f), _e505, vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(smoothstep(-0.05f, 0.5f, _e507))), vec3(_e501));
}
let _e514 = phi_6828_;
let _e516 = max(-(_e500), 0f);
phi_6829_ = _e514;
if (_e516 > 0f) {
let _e520 = given.uKind[0i];
let _e521 = (_e520 * _e520);
let _e522 = (*q_2);
let _e525 = given.uOwn[5i];
let _e529 = scSea;
m = (_e522 - vec2<f32>(0.21f, ((0.3f - (0.16f * max(_e525, 0f))) - (0.06f * _e529))));
let _e535 = given.uVar;
if (_e535 > 0.5f) {
let _e538 = m[0u];
m[0u] = (_e538 * 1.43f);
}
let _e540 = (*q_2)[1u];
let _e541 = max(_e540, 0f);
let _e550 = m;
let _e551 = dot(_e550, _e550);
param_15 = 0.076f;
param_16 = 0.066f;
param_17 = length(_e550);
let _e557 = scFall_f((&param_15), (&param_16), (&param_17));
let _e559 = (*q_2);
param_18 = (_e559 * 26f);
let _e561 = noise_f((&param_18));
phi_6829_ = mix(_e514, ((_e521 * (0.05f + (0.16f * exp((_e541 * -7f))))) + (((_e521 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.06f * exp((_e551 * -22f))) + ((0.75f * _e557) * (0.75f + (0.4f * _e561)))))), vec3(_e516));
}
let _e571 = phi_6829_;
return _e571;
}
fn scBack_f(q_3: ptr<function, vec2<f32>>, blur: ptr<function, f32>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var f_1: vec2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var phi_6830_: f32;
var phi_6831_: vec3<f32>;
var phi_6832_: vec3<f32>;
var phi_6833_: vec3<f32>;
let _e495 = (*q_3)[0u];
let _e496 = step(0f, _e495);
let _e497 = (*q_3)[0u];
let _e499 = (abs(_e497) + 0.004f);
let _e500 = mix(11.5f, 13f, _e496);
let _e502 = ((0.9f * _e500) / _e499);
let _e504 = given.uTravel;
let _e506 = (_e502 + (_e504 * 1.9f));
let _e508 = (*q_3)[1u];
let _e513 = given.uOwn[5i];
let _e521 = (((_e508 * _e502) * 1.1111112f) + (2.1f + ((15f * max(_e513, 0f)) - (1.35f * max(-(_e513), 0f)))));
let _e522 = smoothstep(0.03f, 0.12f, _e499);
param_19 = vec2<f32>((_e506 * 0.07692308f), ((_e496 * 7.3f) + 2f));
let _e527 = noise_f((&param_19));
let _e530 = (10f + (9f * mix(0.5f, _e527, _e522)));
let _e533 = given.uOwn[4i];
phi_6830_ = _e530;
if (_e533 != 0f) {
let _e540 = max(-(_e533), 0f);
phi_6830_ = (((_e530 * (1f + (2.2f * max(_e533, 0f)))) * (1f - _e540)) - (4f * _e540));
}
let _e546 = phi_6830_;
param_20 = 150f;
param_21 = 30f;
param_22 = _e502;
let _e547 = scFall_f((&param_20), (&param_21), (&param_22));
let _e548 = (*blur);
let _e550 = (_e548 + (0.05f * _e499));
let _e552 = (*q_3)[1u];
param_23 = _e550;
param_24 = -(_e550);
param_25 = (_e552 - (((_e546 * _e499) / _e500) + 0.012f));
let _e557 = scFall_f((&param_23), (&param_24), (&param_25));
let _e559 = max((_e521 - 2f), 0f);
param_26 = vec2<f32>((_e506 * 0.2f), (4f + (_e496 * 9f)));
let _e567 = noise_f((&param_26));
let _e571 = (exp((_e559 * -0.42f)) * (0.15f + (0.85f * smoothstep(0.25f, 0.75f, _e567))));
param_27 = vec2<f32>((_e506 * 0.3846154f), ((_e521 * 0.5f) + (_e496 * 31f)));
let _e577 = noise_f((&param_27));
let _e590 = given.uLevel;
let _e594 = (mix(vec3<f32>(0.06f, 0.04f, 0.05f), vec3<f32>(0.008f, 0.01f, 0.02f), vec3(_e547)) + ((((vec3<f32>(0.135f, 0.052f, 0.018f) * ((_e571 * 0.8f) + (0.22f * smoothstep(0.35f, 0.95f, _e577)))) * _e522) * (0.35f + (0.65f * _e547))) * (0.65f + (0.6f * _e590))));
let _e595 = max(_e533, 0f);
phi_6831_ = _e594;
if (_e595 > 0f) {
let _e599 = vec2<f32>((_e506 * 0.5263158f), (_e521 * 0.4761905f));
f_1 = abs((fract(_e599) - vec2<f32>(0.5f, 0.5f)));
let _e603 = floor(_e599);
param_28 = ((_e603 - (floor((_e603 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2((_e496 * 41f)));
let _e611 = hash21_f((&param_28));
let _e613 = scAmber;
let _e616 = given.uKind[1i];
let _e619 = given.uKind[2i];
param_29 = 0.45f;
param_30 = (0.2f - _e550);
let _e634 = f_1[0u];
param_31 = _e634;
let _e635 = scFall_f((&param_29), (&param_30), (&param_31));
param_32 = 0.42f;
param_33 = 0.2f;
let _e638 = f_1[1u];
param_34 = _e638;
let _e639 = scFall_f((&param_32), (&param_33), (&param_34));
phi_6831_ = (_e594 + (((((((mix(_e613, mix(_e616, _e619, vec3(fract((_e611 * 9f)))), vec3<f32>(0.6f, 0.6f, 0.6f)) * (_e595 * _e522)) * step(0.55f, _e611)) * _e611) * (0.05f + (0.3f * _e590))) * _e635) * _e639) * _e547));
}
let _e644 = phi_6831_;
let _e647 = given.uOwn[3i];
let _e648 = max(_e647, 0f);
phi_6832_ = _e644;
if (_e648 > 0f) {
let _e650 = (*q_3)[0u];
param_35 = vec2<f32>(_e650, 0.1f);
let _e652 = scSky_f((&param_35));
let _e656 = given.uKind[0i];
phi_6832_ = mix(_e644, mix((_e652 * 0.86f), (((vec3<f32>(0.42f, 0.42f, 0.42f) + (_e656 * 0.3f)) * (0.7f + (0.5f * _e571))) - vec3((0.12f * smoothstep(0.3f, 0.8f, _e577)))), vec3((_e547 * (0.35f + (0.65f * clamp((_e499 * 2f), 0f, 1f)))))), vec3(_e648));
}
let _e676 = phi_6832_;
let _e678 = max(-(_e647), 0f);
phi_6833_ = _e676;
if (_e678 > 0f) {
let _e683 = given.uKind[0i];
phi_6833_ = mix(_e676, ((_e676 * 0.6f) + ((_e683 * _e683) * 0.012f)), vec3(_e678));
}
let _e690 = phi_6833_;
let _e691 = (*q_3);
param_36 = _e691;
let _e692 = scSky_f((&param_36));
return mix(_e692, _e690, vec3(_e557));
}
fn scDisc_f(v_1: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, rnd: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_37: vec2<f32>;
var a_2: vec2<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var phi_6821_: f32;
let _e486 = (*v_1);
let _e487 = (*r_1);
let _e489 = (_e486 / vec2(_e487));
param_37 = _e489;
let _e490 = scBlades_f((&param_37));
let _e491 = (*at);
let _e496 = max(_e490, (length((_e489 + (_e491 * 0.5f))) * 0.862069f));
let _e499 = given.uOwn[1i];
phi_6821_ = _e496;
if (_e499 < 0f) {
a_2 = (abs(_e489) * vec2<f32>(1.42f, 1.16f));
let _e504 = a_2[0u];
let _e505 = a_2[0u];
let _e507 = a_2[0u];
let _e509 = a_2[0u];
let _e511 = a_2[0u];
let _e513 = a_2[0u];
let _e516 = a_2[1u];
let _e517 = a_2[1u];
let _e519 = a_2[1u];
let _e521 = a_2[1u];
let _e523 = a_2[1u];
let _e525 = a_2[1u];
phi_6821_ = mix(_e496, pow(((((((_e504 * _e505) * _e507) * _e509) * _e511) * _e513) + (((((_e516 * _e517) * _e519) * _e521) * _e523) * _e525)), 0.16667f), -(_e499));
}
let _e532 = phi_6821_;
let _e533 = scPx;
let _e534 = (*r_1);
let _e536 = (*soft);
let _e537 = ((_e533 / _e534) + _e536);
let _e539 = (*rnd);
let _e542 = given.uTone;
let _e546 = given.uCue;
let _e549 = (smoothstep(0.78f, 0.93f, _e532) * ((smoothstep(0.25f, 0.9f, _e539) * mix(0.5f, 1.3f, _e542)) + (1.4f * _e546)));
if (_e499 > 0f) {
param_38 = (1f + _e537);
param_39 = (1f - _e537);
param_40 = _e532;
let _e553 = scFall_f((&param_38), (&param_39), (&param_40));
let _e560 = (*rnd);
let _e568 = (*rnd);
return (_e553 * mix((((0.6f + ((0.22f * _e532) * _e532)) + (_e549 * 0.75f)) + (0.14f * abs((fract(((_e532 * 4.1f) + _e560)) - 0.5f)))), ((smoothstep(0.62f, 0.86f, _e532) * ((1.1f + (0.5f * _e568)) + (_e549 * 0.4f))) + 0.05f), _e499));
}
param_41 = (1f + _e537);
param_42 = (1f - _e537);
param_43 = _e532;
let _e579 = scFall_f((&param_41), (&param_42), (&param_43));
let _e586 = (*rnd);
return (_e579 * (((0.6f + ((0.22f * _e532) * _e532)) + (_e549 * 0.75f)) + (0.14f * abs((fract(((_e532 * 4.1f) + _e586)) - 0.5f)))));
}
fn scRich_f(c_6: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e475 = (*c_6);
let _e478 = (*c_6);
let _e479 = (*k_1);
return max(mix(vec3(dot(_e475, vec3<f32>(0.3f, 0.59f, 0.11f))), _e478, vec3(_e479)), vec3<f32>(0f, 0f, 0f));
}
fn scTint_f(m_1: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_44: vec3<f32>;
var param_45: f32;
let _e476 = (*m_1);
let _e478 = (*m_1);
let _e481 = (*m_1);
param_44 = ((_e476.xyz * _e478.xyz) * _e481.xyz);
param_45 = 1.5f;
let _e484 = scRich_f((&param_44), (&param_45));
let _e485 = scAmber;
let _e488 = (*m_1)[3u];
let _e490 = (*m_1)[3u];
return mix(_e484, (((_e485 * 0.6f) * _e488) * _e490), vec3<f32>(0.4f, 0.4f, 0.4f));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e474 = (*x_1);
let _e476 = (clamp(_e474, 0f, 1f) * 15f);
let _e478 = i32(floor(_e476));
let _e481 = given.uBands[_e478];
let _e486 = given.uBands[min((_e478 + 1i), 15i)];
return mix(_e481, _e486, fract(_e476));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_369_: bool;
var phi_376_: bool;
var phi_383_: bool;
let _e475 = (*uv)[0u];
let _e476 = (_e475 < 0f);
phi_369_ = _e476;
if !(_e476) {
let _e478 = (*uv)[0u];
phi_369_ = (_e478 > 1f);
}
let _e481 = phi_369_;
phi_376_ = _e481;
if !(_e481) {
let _e484 = (*uv)[1u];
phi_376_ = (_e484 < 0f);
}
let _e487 = phi_376_;
phi_383_ = _e487;
if !(_e487) {
let _e490 = (*uv)[1u];
phi_383_ = (_e490 > 1f);
}
let _e493 = phi_383_;
if _e493 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e494 = (*uv);
let _e495 = textureSample(uMapT, uMapS, _e494);
return _e495;
}
fn scAdd_f(col_1: ptr<function, vec3<f32>>, rnd_1: ptr<function, f32>, gloss: ptr<function, f32>) {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var phi_6824_: f32;
var phi_6825_: f32;
let _e487 = scR;
let _e491 = (*col_1);
(*col_1) = (_e491 * min(sqrt((0.025f / _e487)), 1f));
let _e493 = scUp;
if _e493 {
let _e494 = (*col_1);
let _e495 = scV2_;
param_46 = _e495;
let _e496 = scC;
param_47 = _e496;
let _e497 = scR;
param_48 = _e497;
let _e498 = (*rnd_1);
param_49 = _e498;
param_50 = 0.035f;
let _e499 = scDisc_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
let _e501 = scAir;
scAir = (_e501 + (_e494 * _e499));
}
let _e503 = scDown;
if _e503 {
let _e505 = scG[1u];
let _e507 = scM[1u];
let _e508 = (_e505 - _e507);
let _e510 = scC[1u];
let _e511 = scG[1u];
let _e514 = scR;
let _e516 = ((_e508 - (_e510 - _e511)) / (_e514 * 1.6f));
let _e517 = scX;
let _e518 = scX;
let _e519 = (_e517 * _e518);
let _e522 = ((_e519 * 0.56f) + (_e516 * _e516));
let _e524 = scY;
let _e525 = scY;
let _e529 = scY;
let _e531 = scY;
let _e535 = scR;
let _e538 = ((exp((-(_e519) - (_e524 * _e525))) * (1f - ((0.25f * _e529) * _e531))) * smoothstep(0f, (0.04f + _e535), _e508));
let _e541 = given.uOwn[2i];
let _e542 = max(_e541, 0f);
phi_6824_ = _e538;
if (_e542 > 0f) {
let _e547 = (*gloss);
(*gloss) = (_e547 + _e542);
phi_6824_ = (_e538 * (1f - (0.6f * _e542)));
}
let _e550 = phi_6824_;
phi_6825_ = _e550;
if (_e522 < 1.44f) {
let _e552 = (*gloss);
param_51 = 1.44f;
param_52 = 0.6f;
param_53 = _e522;
let _e554 = scFall_f((&param_51), (&param_52), (&param_53));
let _e556 = scR;
phi_6825_ = (_e550 + (((0.7f * _e552) * _e554) * smoothstep(0f, _e556, _e508)));
}
let _e561 = phi_6825_;
let _e562 = (*col_1);
param_54 = 4.4f;
param_55 = 3.2f;
param_56 = _e519;
let _e565 = scFall_f((&param_54), (&param_55), (&param_56));
let _e567 = scWet;
scWet = (_e567 + (((_e562 * _e561) * 0.42f) * _e565));
}
return;
}
fn scWind_f(z: ptr<function, f32>) -> f32 {
let _e476 = given.uOwn[6i];
let _e479 = (*z);
let _e484 = (*z);
let _e486 = (*z);
return ((((0.5f * max(_e476, 0f)) * sin(((_e479 * 0.045f) - 0.2f))) * _e484) / (_e486 + 30f));
}
fn scBend_f(z_1: ptr<function, f32>) -> f32 {
let _e474 = (*z_1);
let _e476 = (*z_1);
return ((0.14f * _e474) / (_e476 + 70f));
}
fn scSee_f(w: ptr<function, vec3<f32>>, size: ptr<function, f32>, gap: ptr<function, f32>) -> bool {
var param_57: f32;
var param_58: f32;
var phi_6822_: f32;
var phi_6823_: f32;
var phi_1000_: bool;
var phi_1006_: bool;
let _e479 = (*w)[2u];
let _e480 = (1f / _e479);
let _e483 = scNear;
let _e486 = scOpen;
let _e488 = (*size);
scR = (((((0.6f / _e479) + 0.0155f) + (0.02f * _e483)) * _e486) * _e488);
let _e490 = scVp;
let _e492 = (*w)[0u];
let _e495 = (*w)[2u];
param_57 = _e495;
let _e496 = scBend_f((&param_57));
let _e500 = given.uOwn[5i];
let _e506 = ((15f * max(_e500, 0f)) - (1.35f * max(-(_e500), 0f)));
scG = (_e490 + vec2<f32>((((_e492 * 0.9f) * _e480) + _e496), (((-2.1f - _e506) * 0.9f) * _e480)));
let _e515 = given.uOwn[6i];
if (_e515 > 0f) {
let _e517 = (*w)[2u];
param_58 = _e517;
let _e518 = scWind_f((&param_58));
let _e520 = scG[0u];
scG[0u] = (_e520 + _e518);
}
let _e523 = (*w)[1u];
let _e525 = ((_e523 * 0.9f) * _e480);
let _e527 = scG[1u];
let _e529 = scM[1u];
let _e530 = (_e527 - _e529);
let _e531 = scG;
scC = (_e531 + vec2<f32>(0f, _e525));
let _e534 = scQ;
let _e535 = scC;
scV2_ = (_e534 - _e535);
let _e537 = (*gap);
scGap = ((_e537 * 0.9f) * _e480);
let _e540 = scGap;
if (_e540 > 0f) {
let _e543 = scV2_[0u];
let _e545 = scGap;
phi_6822_ = (abs(_e543) - _e545);
} else {
let _e548 = scV2_[0u];
phi_6822_ = _e548;
}
let _e550 = phi_6822_;
scV2_[0u] = _e550;
let _e552 = scV2_;
let _e553 = scV2_;
let _e555 = scR;
let _e556 = scR;
scUp = (dot(_e552, _e553) < ((_e555 * _e556) * 1.35f));
let _e561 = scM[0u];
let _e563 = scG[0u];
scX = (_e561 - _e563);
let _e565 = scGap;
if (_e565 > 0f) {
let _e567 = scX;
let _e569 = scGap;
phi_6823_ = (abs(_e567) - _e569);
} else {
let _e571 = scX;
phi_6823_ = _e571;
}
let _e573 = phi_6823_;
let _e574 = scR;
scX = (_e573 / (_e574 * 0.75f));
let _e580 = scR;
scY = ((_e530 - _e525) / ((0.08f + (0.6f * _e525)) + (_e580 * 1.5f)));
let _e584 = (_e530 > 0f);
phi_1000_ = _e584;
if _e584 {
let _e585 = scX;
phi_1000_ = (abs(_e585) < 2.1f);
}
let _e589 = phi_1000_;
phi_1006_ = _e589;
if _e589 {
let _e590 = scY;
phi_1006_ = (abs(_e590) < 2f);
}
let _e594 = phi_1006_;
scDown = _e594;
let _e595 = scUp;
let _e596 = scDown;
return (_e595 || _e596);
}
fn scLoose_f(w_1: ptr<function, vec3<f32>>, h_1: ptr<function, vec2<f32>>) -> f32 {
var param_59: f32;
var param_60: f32;
var param_61: f32;
let _e479 = (*h_1)[0u];
let _e481 = given.uTime;
let _e484 = fract((_e479 + (_e481 * 0.012f)));
let _e485 = (*w_1);
let _e487 = (*w_1)[0u];
let _e489 = (*h_1)[1u];
let _e494 = (*h_1)[0u];
let _e503 = (*w_1)[2u];
let _e507 = given.uOwn[6i];
let _e508 = -(_e507);
(*w_1) = mix(_e485, vec3<f32>(((_e487 * (0.2f + (1.7f * _e489))) + (1.2f * sin(((_e481 * 0.13f) + (_e494 * 40f))))), (0.5f + (26f * _e484)), _e503), vec3(_e508));
param_59 = 1f;
param_60 = 0.85f;
param_61 = _e484;
let _e513 = scFall_f((&param_59), (&param_60), (&param_61));
return mix(1f, ((1.7f * smoothstep(0f, 0.1f, _e484)) * _e513), _e508);
}
fn scRange_f(x_2: ptr<function, f32>, size_1: ptr<function, f32>, from_: ptr<function, f32>, gap_1: ptr<function, f32>, f_2: ptr<function, f32>, n_1: ptr<function, i32>) -> vec2<i32> {
var param_62: f32;
var param_63: f32;
var phi_6826_: f32;
let _e483 = given.uOwn[6i];
if (_e483 != 0f) {
let _e485 = (*n_1);
return vec2<i32>(0i, _e485);
}
let _e487 = (*x_2);
let _e488 = sign(_e487);
let _e489 = (*x_2);
let _e491 = (abs(_e489) * 0.9f);
let _e493 = scQ[0u];
let _e495 = scVp[0u];
let _e497 = ((_e493 - _e495) * _e488);
let _e498 = scOpen;
let _e500 = (*size_1);
let _e501 = ((0.97f * _e498) * _e500);
param_62 = (_e491 / max(_e497, 0.02f));
let _e504 = scBend_f((&param_62));
param_63 = (_e491 / max((_e497 - (_e488 * _e504)), 0.02f));
let _e509 = scBend_f((&param_63));
let _e511 = (_e497 - (_e488 * _e509));
let _e512 = scNear;
let _e516 = scOpen;
let _e518 = (*size_1);
let _e519 = (((1.6f * (0.0155f + (0.02f * _e512))) * _e516) * _e518);
let _e520 = (0.035f + _e519);
if (_e511 < (-0.055f - _e519)) {
return vec2<i32>(0i, 0i);
}
if (_e511 > (_e519 + 0.036f)) {
phi_6826_ = ((_e491 + _e501) / (_e511 - _e520));
} else {
phi_6826_ = 999f;
}
let _e534 = phi_6826_;
let _e535 = (*from_);
let _e537 = (*gap_1);
let _e539 = (*f_2);
let _e545 = (*from_);
let _e547 = (*gap_1);
let _e549 = (*f_2);
let _e553 = (*n_1);
return vec2<i32>(max((i32(floor((((((_e491 - _e501) / max((_e511 + _e520), 0.001f)) - _e535) / _e537) + _e539))) - 1i), 0i), min(i32(ceil((((_e534 - _e545) / _e547) + _e549))), _e553));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_64: vec2<f32>;
var param_65: vec2<f32>;
let _e476 = (*p_3);
param_64 = _e476;
let _e477 = hash21_f((&param_64));
let _e478 = (*p_3);
param_65 = ((_e478 + vec2(_e477)) + vec2<f32>(17.3f, 17.3f));
let _e482 = hash21_f((&param_65));
return vec2<f32>(_e477, _e482);
}
fn scAvenue_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_4: vec2<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var gh: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var rg: vec2<i32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: i32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: i32;
var r2_: vec2<i32>;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: i32;
var w_2: vec3<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec3<f32>;
var param_95: vec2<f32>;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: f32;
var param_108: f32;
var rg_1: vec2<i32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: i32;
var h_2: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var param_118: vec3<f32>;
var param_119: f32;
var param_120: f32;
var m_2: vec4<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: vec4<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: f32;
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
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var wq: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var u_1: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: vec3<f32>;
var param_181: f32;
var g: vec2<f32>;
var i: vec2<f32>;
var param_182: f32;
var h_3: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var phi_6834_: f32;
var phi_6835_: f32;
var phi_6836_: f32;
var phi_6837_: i32;
var phi_6838_: f32;
var phi_6839_: f32;
var phi_6842_: i32;
var phi_6847_: f32;
var phi_6862_: f32;
var phi_6849_: f32;
var phi_6850_: vec3<f32>;
var phi_6858_: vec3<f32>;
var phi_6863_: f32;
var phi_6884_: i32;
var local: bool;
var phi_6885_: i32;
var local_1: bool;
var phi_6894_: f32;
var phi_6886_: vec3<f32>;
var phi_6887_: vec3<f32>;
var phi_6888_: vec3<f32>;
var phi_6889_: vec3<f32>;
var phi_6890_: f32;
var phi_6891_: f32;
var local_2: bool;
var phi_6898_: f32;
var phi_6928_: i32;
var phi_6929_: i32;
var phi_2828_: bool;
var phi_6933_: i32;
var phi_6930_: i32;
var phi_6935_: i32;
var phi_6936_: f32;
var phi_6937_: f32;
var phi_6940_: vec3<f32>;
var phi_6943_: vec3<f32>;
var phi_6944_: vec3<f32>;
var phi_6947_: vec3<f32>;
var phi_3103_: bool;
var phi_6980_: f32;
var phi_6978_: vec2<f32>;
var phi_7031_: vec3<f32>;
var phi_7032_: vec3<f32>;
var phi_7038_: vec3<f32>;
var phi_7035_: f32;
var phi_7033_: i32;
var phi_3509_: bool;
var phi_7048_: f32;
var phi_7049_: f32;
var phi_7070_: vec3<f32>;
var phi_7069_: vec3<f32>;
var phi_7066_: f32;
var phi_7068_: vec3<f32>;
var phi_7065_: f32;
var phi_7036_: vec3<f32>;
var phi_7034_: f32;
var phi_7041_: vec3<f32>;
var phi_7039_: vec3<f32>;
var phi_7044_: f32;
var phi_7047_: vec3<f32>;
var phi_7045_: i32;
var phi_7046_: vec3<f32>;
var local_3: vec3<f32>;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
let _e611 = given.uOwn[5i];
let _e612 = max(_e611, 0f);
let _e616 = max(-(_e611), 0f);
scVp = vec2<f32>(-0.13f, ((-0.015f + (0.27f * _e612)) - (0.2f * _e616)));
let _e620 = (*p_4);
let _e621 = scVp;
let _e622 = (_e620 - _e621);
let _e623 = (_e622 - vec2<f32>(0.085f, 0f));
q_4 = _e623;
let _e625 = q_4[0u];
let _e627 = select(11.5f, 13f, (_e625 > 0f));
let _e630 = given.uOwn[4i];
let _e632 = max(-(_e630), 0f);
phi_6834_ = _e627;
if (_e632 > 0f) {
phi_6834_ = (_e627 * (1f + ((30f * _e632) * _e632)));
}
let _e639 = phi_6834_;
let _e643 = (2.1f + ((15f * _e612) - (1.35f * _e616)));
let _e644 = q_4[0u];
let _e647 = ((_e643 * abs(_e644)) / _e639);
let _e649 = q_4[1u];
let _e651 = max(-(_e649), 0f);
let _e652 = q_4[0u];
let _e656 = q_4[1u];
let _e659 = smoothstep(-0.012f, (0.014f + (0.02f * abs(_e652))), (-(_e656) - _e647));
let _e662 = ((0.9f * _e643) / max(_e651, 0.006f));
let _e664 = given.uTravel;
let _e666 = (_e662 + (_e664 * 1.9f));
let _e667 = q_4[0u];
let _e669 = ((_e667 * _e662) * 1.1111112f);
let _e672 = given.uOwn[6i];
let _e673 = (_e672 > 0f);
phi_6835_ = _e669;
if _e673 {
param_66 = _e662;
let _e674 = scWind_f((&param_66));
phi_6835_ = (_e669 - ((_e674 * _e662) * 1.1111112f));
}
let _e679 = phi_6835_;
let _e680 = smoothstep(0.02f, 0.2f, _e651);
param_67 = vec2<f32>(((_e679 * 0.22f) + 3f), (_e666 * 0.15f));
let _e685 = noise_f((&param_67));
let _e687 = given.uSpace;
let _e691 = smoothstep(0.34f, 0.68f, (_e685 + (0.12f * (_e687 - 0.5f))));
let _e694 = given.uOwn[2i];
phi_6836_ = _e691;
if (_e694 != 0f) {
phi_6836_ = mix(_e691, max(_e694, 0f), abs(_e694));
}
let _e700 = phi_6836_;
let _e701 = (_e651 + 0.07f);
let _e702 = log(_e701);
let _e703 = q_4[0u];
let _e708 = given.uTime;
param_68 = vec2<f32>(((_e703 * 9f) + 3f), ((_e702 * 13f) + (_e708 * 0.2f)));
let _e712 = noise_f((&param_68));
let _e713 = (_e712 - 0.5f);
let _e714 = q_4[0u];
let _e717 = (_e708 * 0.17f);
param_69 = vec2<f32>((_e714 * 30f), ((_e702 * 36f) - _e717));
let _e720 = noise_f((&param_69));
let _e721 = (_e720 - 0.5f);
let _e722 = q_4[0u];
let _e726 = ((mat2x2<f32>(vec2<f32>(0.8776f, -0.4794f), vec2<f32>(0.4794f, 0.8776f)) * vec2<f32>((_e722 / _e701), _e702)) * 25f);
let _e727 = floor(_e726);
param_70 = ((_e727 - (floor((_e727 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2<f32>(3f, 3f));
let _e733 = hash22_f((&param_70));
gh = _e733;
let _e735 = gh[0u];
let _e737 = gh[0u];
let _e739 = (0.14f + ((0.24f * _e735) * _e737));
let _e740 = scPx;
let _e743 = (0.1f + ((_e740 * 25f) / _e701));
param_71 = (_e739 + _e743);
param_72 = (_e739 - _e743);
param_73 = length(((fract(_e726) - vec2<f32>(0.5f, 0.5f)) - ((fract((_e733 * 31.7f)) - vec2<f32>(0.5f, 0.5f)) * (0.8f - (2f * _e739)))));
let _e756 = scFall_f((&param_71), (&param_72), (&param_73));
let _e758 = gh[1u];
let _e761 = gh[1u];
let _e763 = given.uHigh;
let _e765 = gh[1u];
let _e768 = gh[0u];
let _e775 = (*p_4);
scQ = _e775;
let _e776 = (*p_4);
scM = (_e776 + ((vec2<f32>(((_e713 * 0.026f) + (_e721 * 0.012f)), ((_e713 * 0.03f) + (_e721 * 0.02f))) * mix(1f, 0.5f, _e700)) * _e680));
if (_e659 <= 0f) {
scM[1u] = 9f;
}
scWet = vec3<f32>(0f, 0f, 0f);
scAir = vec3<f32>(0f, 0f, 0f);
phi_6837_ = 0i;
loop {
let _e791 = phi_6837_;
let _e792 = f32(_e791);
if (_e791 == 0i) {
phi_6839_ = -7.2f;
} else {
if (_e791 == 1i) {
phi_6838_ = 8.4f;
} else {
phi_6838_ = (((f32((_e791 & 1i)) * 2f) - 1f) * (5f + (12f * f32((_e791 / 2i)))));
}
let _e805 = phi_6838_;
phi_6839_ = _e805;
}
let _e807 = phi_6839_;
let _e810 = ((_e664 * 0.14615385f) + (0.5f * _e792));
let _e811 = fract(_e810);
let _e812 = (_e672 < 0f);
param_74 = _e807;
param_75 = 1.12f;
param_76 = 7f;
param_77 = 13f;
param_78 = _e811;
param_79 = select(9i, 6i, _e812);
let _e814 = scRange_f((&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
rg = _e814;
let _e815 = (_e791 > 1i);
local = _e812;
local_1 = _e812;
local_2 = _e812;
if _e815 {
param_80 = (_e807 - 2.5f);
param_81 = 1.12f;
param_82 = 7f;
param_83 = 13f;
param_84 = _e811;
param_85 = 9i;
let _e817 = scRange_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85));
rg = _e817;
param_86 = (_e807 + 2.5f);
param_87 = 1.12f;
param_88 = 7f;
param_89 = 13f;
param_90 = _e811;
param_91 = 9i;
let _e819 = scRange_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91));
r2_ = _e819;
let _e821 = rg[0u];
let _e823 = r2_[0u];
let _e826 = rg[1u];
let _e828 = r2_[1u];
rg = vec2<i32>(min(_e821, _e823), max(_e826, _e828));
let _e831 = rg[1u];
let _e832 = rg[0u];
if (_e831 <= _e832) {
rg = vec2<i32>(0i, 0i);
}
}
let _e835 = rg[0u];
let _e837 = rg[1u];
if (_e835 < _e837) {
phi_6842_ = _e835;
loop {
let _e840 = phi_6842_;
let _e841 = f32(_e840);
let _e845 = (7f + (((_e841 + 1f) - _e811) * 13f));
w_2 = vec3<f32>(_e807, 7.2f, _e845);
phi_6847_ = 1f;
if _e815 {
w_2[1u] = 3f;
let _e849 = (floor(_e810) + _e841);
param_92 = vec2<f32>((_e849 - (floor((_e849 / 512f)) * 512f)), (9f + _e792));
let _e856 = hash21_f((&param_92));
let _e860 = w_2[0u];
w_2[0u] = (_e860 + ((_e856 - 0.5f) * 5f));
phi_6847_ = _e612;
}
let _e863 = phi_6847_;
phi_6862_ = _e863;
if _e812 {
let _e865 = (floor(_e810) + _e841);
param_93 = vec2<f32>((_e865 - (floor((_e865 / 512f)) * 512f)), (23f + _e792));
let _e872 = hash22_f((&param_93));
let _e873 = w_2;
param_94 = _e873;
param_95 = _e872;
let _e874 = scLoose_f((&param_94), (&param_95));
let _e875 = param_94;
w_2 = _e875;
phi_6862_ = (_e863 * _e874);
}
let _e878 = phi_6862_;
let _e879 = w_2;
param_96 = _e879;
param_97 = 1.12f;
param_98 = 0f;
let _e880 = scSee_f((&param_96), (&param_97), (&param_98));
if _e880 {
let _e882 = (floor(_e810) + _e841);
param_99 = vec2<f32>((_e882 - (floor((_e882 / 512f)) * 512f)), (3f + _e792));
let _e889 = hash21_f((&param_99));
let _e890 = scAmber;
let _e895 = given.uLevel;
let _e899 = (_e889 > 0.35f);
if _e899 {
let _e901 = given.uDrone;
phi_6849_ = (1f - (0.8f * _e901));
} else {
phi_6849_ = 1f;
}
let _e905 = phi_6849_;
if _e899 {
let _e908 = scCol[0i];
let _e909 = scPale;
let _e912 = given.uDrone;
let _e914 = scLit;
phi_6850_ = (((mix(_e908, _e909, vec3<f32>(0.1f, 0.1f, 0.1f)) * _e912) * _e914) * (0.6f + (0.5f * _e889)));
} else {
phi_6850_ = vec3<f32>(0f, 0f, 0f);
}
let _e920 = phi_6850_;
let _e921 = (((_e890 * (((0.3f * smoothstep(20f, 60f, _e845)) + 0.1f) + (0.4f * _e895))) * _e905) + _e920);
phi_6858_ = _e921;
if _e815 {
let _e925 = scCol[((_e791 + _e840) & 3i)];
let _e926 = scLit;
phi_6858_ = mix(_e921, (_e925 * (0.12f + ((0.6f * _e926) * _e895))), vec3<f32>(0.6f, 0.6f, 0.6f));
}
let _e933 = phi_6858_;
if _e812 {
param_100 = 84f;
param_101 = 55f;
param_102 = _e845;
let _e941 = scFall_f((&param_100), (&param_101), (&param_102));
phi_6863_ = _e941;
} else {
param_103 = 124f;
param_104 = 90f;
param_105 = _e845;
let _e942 = scFall_f((&param_103), (&param_104), (&param_105));
phi_6863_ = _e942;
}
let _e944 = phi_6863_;
param_106 = ((((_e933 / vec3((1f + (_e845 * 0.011111111f)))) * _e878) * smoothstep(7f, 13f, _e845)) * _e944);
param_107 = _e889;
param_108 = _e700;
scAdd_f((&param_106), (&param_107), (&param_108));
}
continue;
continuing {
let _e946 = (_e840 + 1i);
let _e947 = rg[1u];
phi_6842_ = _e946;
break if !((_e946 < _e947));
}
}
}
continue;
continuing {
let _e950 = (_e791 + 1i);
phi_6837_ = _e950;
break if !((_e950 < select(2i, 8i, (_e612 > 0f))));
}
}
phi_6884_ = 0i;
loop {
let _e956 = phi_6884_;
let _e959 = select(11f, -10f, (_e956 == 0i));
let _e960 = (_e664 * 0.5f);
let _e961 = fract(_e960);
let _e963 = local;
param_109 = _e959;
param_110 = 1.3f;
param_111 = 7.5f;
param_112 = 3.8f;
param_113 = _e961;
param_114 = select(17i, 6i, _e963);
let _e965 = scRange_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
rg_1 = _e965;
let _e967 = rg_1[0u];
let _e969 = rg_1[1u];
if (_e967 < _e969) {
phi_6885_ = _e967;
loop {
let _e972 = phi_6885_;
let _e973 = f32(_e972);
let _e976 = (((_e973 + 1f) - _e961) * 3.8f);
let _e977 = (7.5f + _e976);
let _e979 = (floor(_e960) + _e973);
param_115 = vec2<f32>((_e979 - (floor((_e979 / 512f)) * 512f)), (11f + (f32(_e956) * 5f)));
let _e987 = hash22_f((&param_115));
h_2 = _e987;
let _e989 = h_2[0u];
let _e991 = h_2[0u];
let _e994 = vec3<f32>(_e959, (0.9f + ((9.5f * _e989) * _e991)), _e977);
let _e996 = local_1;
phi_6894_ = 1f;
phi_6886_ = _e994;
if _e996 {
param_116 = _e994;
param_117 = fract((_e987 * 3.7f));
let _e999 = scLoose_f((&param_116), (&param_117));
let _e1000 = param_116;
phi_6894_ = _e999;
phi_6886_ = _e1000;
}
let _e1002 = phi_6894_;
let _e1004 = phi_6886_;
let _e1006 = h_2[1u];
param_118 = _e1004;
param_119 = (0.7f + (0.6f * _e1006));
param_120 = 0f;
let _e1009 = scSee_f((&param_118), (&param_119), (&param_120));
if _e1009 {
let _e1011 = given.uLoop;
let _e1015 = fract((_e1011 + ((_e976 + -0.5f) * 0.006666667f)));
let _e1016 = h_2[0u];
param_121 = vec2<f32>(_e1015, (1f - _e1016));
let _e1019 = piece_f((&param_121));
let _e1024 = (_e1019 * clamp((20f * min(_e1015, (1f - _e1015))), 0f, 1f));
m_2 = _e1024;
let _e1025 = h_2[1u];
if (_e1025 < 0.4f) {
let _e1027 = scAmber;
phi_6889_ = _e1027;
} else {
let _e1028 = h_2[1u];
if (_e1028 < 0.55f) {
let _e1030 = scPale;
phi_6888_ = _e1030;
} else {
let _e1031 = h_2[1u];
if (_e1031 < 0.8f) {
let _e1034 = scCol[1i];
phi_6887_ = _e1034;
} else {
let _e1036 = scCol[2i];
phi_6887_ = _e1036;
}
let _e1038 = phi_6887_;
phi_6888_ = _e1038;
}
let _e1040 = phi_6888_;
phi_6889_ = _e1040;
}
let _e1042 = phi_6889_;
let _e1043 = h_2[1u];
if (_e1043 < 0.55f) {
let _e1045 = h_2[0u];
param_122 = _e1045;
let _e1046 = band_f((&param_122));
phi_6891_ = (0.6f * _e1046);
} else {
let _e1048 = h_2[1u];
if (_e1048 < 0.8f) {
let _e1051 = given.uPad;
phi_6890_ = _e1051;
} else {
let _e1053 = given.uTexture;
phi_6890_ = _e1053;
}
let _e1055 = phi_6890_;
phi_6891_ = _e1055;
}
let _e1057 = phi_6891_;
let _e1058 = h_2[0u];
let _e1062 = h_2[1u];
let _e1066 = (fract(((_e708 * (0.2f + (0.16f * _e1058))) + (_e1062 * 9f))) - 0.5f);
let _e1075 = h_2[0u];
let _e1080 = scLit;
let _e1082 = h_2[0u];
param_123 = _e1024;
let _e1089 = scTint_f((&param_123));
let _e1092 = m_2[3u];
let _e1096 = scLit;
let _e1103 = local_2;
if _e1103 {
param_124 = 29f;
param_125 = 19f;
param_126 = _e977;
let _e1104 = scFall_f((&param_124), (&param_125), (&param_126));
phi_6898_ = _e1104;
} else {
param_127 = 71f;
param_128 = 52f;
param_129 = _e977;
let _e1105 = scFall_f((&param_127), (&param_128), (&param_129));
phi_6898_ = _e1105;
}
let _e1107 = phi_6898_;
param_130 = ((((((_e1042 * ((0.05f + ((0.2f * smoothstep(20f, 55f, _e977)) * step(0.35f, _e1075))) + (((0.55f * _e1057) * _e1080) * (0.3f + (0.7f * _e1082))))) * (1f + ((0.8f * _e763) * (1f - ((8f * _e1066) * _e1066))))) + (((_e1089 * 1.5f) + ((_e1042 * _e1092) * 0.25f)) * _e1096)) * _e1002) * smoothstep(7.5f, 13f, _e977)) * _e1107);
let _e1110 = h_2[0u];
param_131 = _e1110;
param_132 = (_e700 * 0.8f);
scAdd_f((&param_130), (&param_131), (&param_132));
}
continue;
continuing {
let _e1111 = (_e972 + 1i);
let _e1112 = rg_1[1u];
phi_6885_ = _e1111;
break if !((_e1111 < _e1112));
}
}
}
continue;
continuing {
let _e1115 = (_e956 + 1i);
phi_6884_ = _e1115;
break if !((_e1115 < 2i));
}
}
let _e1119 = scM[0u];
let _e1121 = scVp[0u];
let _e1122 = (_e1119 - _e1121);
let _e1124 = (*p_4)[1u];
let _e1126 = scVp[1u];
if (_e1124 > (_e1126 + 0.05f)) {
phi_6928_ = 6i;
} else {
phi_6928_ = select(0i, 3i, (_e1122 > 0.16f));
}
let _e1132 = phi_6928_;
if (_e1122 < -0.06f) {
phi_6929_ = 3i;
} else {
phi_6929_ = select(8i, _e1132, (_e1122 > 0.6f));
}
let _e1137 = phi_6929_;
let _e1140 = given.uOwn[0i];
let _e1141 = (_e1140 > 0f);
phi_2828_ = _e1141;
if !(_e1141) {
phi_2828_ = _e673;
}
let _e1144 = phi_2828_;
phi_6933_ = _e1137;
phi_6930_ = _e1132;
if _e1144 {
phi_6933_ = 8i;
phi_6930_ = 0i;
}
let _e1146 = phi_6933_;
let _e1148 = phi_6930_;
if (_e1148 < _e1146) {
phi_6935_ = _e1148;
loop {
let _e1151 = phi_6935_;
let _e1152 = f32(_e1151);
let _e1153 = (_e1151 < 3i);
if _e1153 {
phi_6937_ = (103f - (96f * fract((((_e664 * 0.031666666f) + (_e1152 * 0.33333334f)) + 0.1f))));
} else {
if (_e1151 < 6i) {
phi_6936_ = ((14f + (19f * (_e1152 - 3f))) + (4f * sin(((_e708 * 0.05f) + (_e1152 * 2.3f)))));
} else {
phi_6936_ = (12f + (45f * ((_e1152 - 5f) - fract((_e664 * 0.042222224f)))));
}
let _e1178 = phi_6936_;
phi_6937_ = _e1178;
}
let _e1180 = phi_6937_;
if _e1153 {
phi_6943_ = vec3<f32>(-3.2f, 0.7f, _e1180);
} else {
if (_e1151 < 6i) {
phi_6940_ = vec3<f32>((2.9f + (0.35f * sin((_e1152 * 4f)))), 0.75f, _e1180);
} else {
phi_6940_ = vec3<f32>(4.6f, 5.4f, _e1180);
}
let _e1190 = phi_6940_;
phi_6943_ = _e1190;
}
let _e1192 = phi_6943_;
let _e1193 = (_e1151 < 6i);
param_133 = _e1192;
param_134 = 0.9f;
param_135 = select(0f, 0.68f, _e1193);
let _e1195 = scSee_f((&param_133), (&param_134), (&param_135));
if _e1195 {
if _e1153 {
let _e1196 = scPale;
let _e1198 = given.uLevel;
param_136 = 103f;
param_137 = 80f;
param_138 = _e1180;
let _e1204 = scFall_f((&param_136), (&param_137), (&param_138));
phi_6944_ = (((_e1196 * (0.25f + (0.5f * _e1198))) * smoothstep(7f, 14f, _e1180)) * _e1204);
} else {
let _e1206 = scRed;
let _e1208 = given.uLevel;
phi_6944_ = (_e1206 * (0.5f + (0.5f * _e1208)));
}
let _e1213 = phi_6944_;
phi_6947_ = _e1213;
if (_e1151 > 5i) {
let _e1216 = scCol[3i];
let _e1217 = scLit;
let _e1220 = scLv[3u];
param_139 = 102f;
param_140 = 80f;
param_141 = _e1180;
let _e1226 = scFall_f((&param_139), (&param_140), (&param_141));
phi_6947_ = (((_e1216 * (0.08f + ((_e1217 * 0.9f) * _e1220))) * smoothstep(12f, 20f, _e1180)) * _e1226);
}
let _e1229 = phi_6947_;
param_142 = _e1229;
param_143 = select(0.85f, 0.4f, _e1153);
param_144 = _e700;
scAdd_f((&param_142), (&param_143), (&param_144));
let _e1232 = scV2_[0u];
let _e1233 = scGap;
let _e1237 = scV2_[1u];
if _e1193 {
let _e1239 = scR;
param_145 = vec2<f32>((_e1232 + (2f * _e1233)), _e1237);
let _e1244 = scC;
param_146 = _e1244;
let _e1245 = scR;
param_147 = _e1245;
param_148 = 0.6f;
param_149 = 0.035f;
let _e1246 = scDisc_f((&param_145), (&param_146), (&param_147), (&param_148), (&param_149));
let _e1248 = scAir;
scAir = (_e1248 + ((_e1229 * min(sqrt((0.025f / _e1239)), 1f)) * _e1246));
}
}
continue;
continuing {
let _e1250 = (_e1151 + 1i);
phi_6935_ = _e1250;
break if !((_e1250 < _e1146));
}
}
}
let _e1254 = given.uHits;
if (_e1254 > 0.002f) {
let _e1256 = (1f - _e1254);
param_150 = vec3<f32>(2.9f, 0.8f, ((7.5f + ((34f * _e1256) * _e1256)) + (24f * _e612)));
param_151 = (1.1f + (2.5f * _e612));
param_152 = 0f;
let _e1265 = scSee_f((&param_150), (&param_151), (&param_152));
if _e1265 {
let _e1266 = scRed;
let _e1268 = scCol[4i];
param_153 = ((mix(_e1266, _e1268, vec3<f32>(0.3f, 0.3f, 0.3f)) * 3.2f) * _e1254);
param_154 = 0.5f;
param_155 = 1f;
scAdd_f((&param_153), (&param_154), (&param_155));
}
}
let _e1279 = mix(1f, ((0.22f + (0.6f * exp((_e651 * -7f)))) * mix(0.4f, 1f, _e700)), _e659);
let _e1280 = (_e694 > 0f);
phi_3103_ = _e1280;
if !(_e1280) {
let _e1284 = given.uOwn[3i];
phi_3103_ = (max(_e1284, 0f) > 0f);
}
let _e1288 = phi_3103_;
phi_6980_ = _e1279;
if _e1288 {
let _e1291 = given.uOwn[3i];
phi_6980_ = mix(_e1279, 0.88f, max(_e694, (max(_e1291, 0f) * 0.9f)));
}
let _e1297 = phi_6980_;
let _e1298 = q_4[1u];
if (_e1298 > -(_e647)) {
phi_6978_ = _e623;
} else {
let _e1301 = q_4[0u];
let _e1308 = q_4[1u];
phi_6978_ = vec2<f32>((_e1301 + (((_e713 + (_e721 * 0.4f)) * 0.1f) * _e680)), (((-2f * _e647) - _e1308) + ((_e713 * 0.04f) * _e680)));
}
let _e1315 = phi_6978_;
param_156 = _e1315;
param_157 = (0.02f + (0.04f * _e659));
let _e1318 = scBack_f((&param_156), (&param_157));
let _e1325 = ((abs((_e679 - 0.6f)) - 8f) / (0.5f + (0.01f * _e662)));
let _e1326 = abs(_e679);
let _e1330 = ((_e1326 - 0.75f) / (0.035f + (0.003f * _e662)));
let _e1331 = max(_e694, 0f);
let _e1333 = max(-(_e694), 0f);
let _e1335 = (1f - max(_e1331, _e1333));
param_158 = 70f;
param_159 = 20f;
param_160 = _e662;
let _e1340 = scFall_f((&param_158), (&param_159), (&param_160));
let _e1345 = ((_e1318 * _e1297) * (1f - ((((0.45f * exp((-(_e1325) * _e1325))) * _e1340) * _e659) * _e1335)));
phi_7031_ = _e1345;
if (_e1333 > 0f) {
param_161 = vec2<f32>((_e679 * 0.5f), (_e666 * 0.35f));
let _e1350 = noise_f((&param_161));
param_162 = 60f;
param_163 = 8f;
param_164 = _e662;
let _e1357 = scFall_f((&param_162), (&param_163), (&param_164));
let _e1361 = given.uOwn[3i];
phi_7031_ = mix(_e1345, ((mix(vec3<f32>(0.1f, 0.115f, 0.16f), vec3<f32>(1.25f, 1.25f, 1.22f), vec3(max(_e1361, 0f))) * ((0.75f + (0.4f * _e1350)) - (0.3f * (exp(-(pow((abs((_e1326 - 0.9f)) * 2.2f), 2f))) * _e1357)))) * (1f - ((0.35f * _e680) * smoothstep(0f, 0.5f, _e651)))), vec3((_e1333 * _e659)));
}
let _e1379 = phi_7031_;
let _e1382 = given.uOwn[3i];
let _e1383 = max(_e1382, 0f);
if (_e1383 > 0f) {
param_165 = (_e1379 + (vec3<f32>(0.006f, 0.007f, 0.011f) * _e659));
let _e1389 = scWet;
param_166 = _e1389;
param_167 = (_e659 * mix(0.9f, 0.35f, _e1333));
let _e1390 = scOn_f((&param_165), (&param_166), (&param_167));
phi_7032_ = _e1390;
} else {
let _e1391 = scWet;
phi_7032_ = (_e1379 + ((vec3<f32>(0.006f, 0.007f, 0.011f) + (_e1391 * mix(mix((0.6f + (((0.6f * ((_e756 * step(0.4f, _e758)) * (_e761 + ((0.7f * _e763) * sin(((_e708 * (0.8f + _e765)) + (_e768 * 60f))))))) * _e680) * _e1335)), 1.05f, _e700), 0.55f, _e1333))) * _e659));
}
let _e1403 = phi_7032_;
let _e1409 = scWet;
param_168 = 60f;
param_169 = 12f;
param_170 = _e662;
let _e1416 = scFall_f((&param_168), (&param_169), (&param_170));
let _e1421 = mix(_e1403, ((vec3<f32>(0.05f, 0.055f, 0.08f) * (0.6f + (0.4f * sin((_e666 * 0.4f))))) + (_e1409 * 0.9f)), vec3(((((0.6f * exp((-(_e1330) * _e1330))) * _e1416) * _e659) * _e1335)));
let _e1422 = (-0.9f * _e643);
wq = ((_e623 - (vec2<f32>(-4.41f, _e1422) * vec2<f32>(0.11111111f, 0.11111111f))) * 10f);
let _e1428 = wq[1u];
let _e1429 = (_e1428 < 0f);
if _e1429 {
let _e1431 = wq[0u];
let _e1432 = scM[0u];
let _e1434 = (*p_4)[0u];
let _e1438 = wq[1u];
let _e1441 = scM[1u];
let _e1442 = (*p_4)[1u];
wq = vec2<f32>((_e1431 + (10f * (_e1432 - _e1434))), (-(_e1438) - (10f * (_e1441 - _e1442))));
}
let _e1448 = wq;
param_171 = _e1448;
param_172 = select(0.09f, 0.2f, _e1429);
let _e1449 = scWalker_f((&param_171), (&param_172));
let _e1452 = given.uOwn[7i];
phi_7036_ = _e1421;
phi_7034_ = _e1449;
if (_e1452 > 0f) {
phi_7038_ = _e1421;
phi_7035_ = _e1449;
phi_7033_ = 0i;
loop {
let _e1455 = phi_7038_;
let _e1457 = phi_7035_;
let _e1459 = phi_7033_;
local_5 = _e1455;
local_6 = _e1457;
if (_e1459 < 9i) {
let _e1461 = f32(_e1459);
param_173 = (_e1461 + 2f);
let _e1463 = hash11_f((&param_173));
let _e1464 = (1.5f * _e1461);
let _e1465 = (7f + _e1464);
u_1 = (((_e623 - (vec2<f32>(((0.9f * ((12f * fract(((_e1463 * 7.3f) + (_e1461 * 0.382f)))) - 6.3f)) + (0.5f * sin(((_e708 * 0.05f) + (_e1463 * 9f))))), _e1422) / vec2(_e1465))) * _e1465) * vec2<f32>(1.1111112f, 1.1111112f));
let _e1486 = u_1[1u];
let _e1487 = (_e1486 < 0f);
if _e1487 {
let _e1489 = u_1[0u];
let _e1490 = scM[0u];
let _e1492 = (*p_4)[0u];
let _e1496 = u_1[1u];
let _e1499 = scM[1u];
let _e1500 = (*p_4)[1u];
u_1 = vec2<f32>((_e1489 + (_e1465 * (_e1490 - _e1492))), (-(_e1496) - (_e1465 * (_e1499 - _e1500))));
}
let _e1506 = u_1[0u];
let _e1508 = (abs(_e1506) < 1.2f);
phi_3509_ = _e1508;
if _e1508 {
let _e1509 = u_1[1u];
phi_3509_ = (_e1509 < 2.5f);
}
let _e1512 = phi_3509_;
phi_7068_ = _e1455;
phi_7065_ = _e1457;
if _e1512 {
if (_e1463 > 0.5f) {
let _e1514 = u_1[0u];
phi_7048_ = _e1514;
} else {
let _e1515 = u_1[0u];
phi_7048_ = -(_e1515);
}
let _e1518 = phi_7048_;
let _e1519 = u_1[1u];
if _e1487 {
phi_7049_ = 0.2f;
} else {
phi_7049_ = (0.07f + (0.012f * abs((_e1464 + -4f))));
}
let _e1529 = phi_7049_;
param_174 = vec2<f32>(_e1518, (_e1519 * (1f + (0.15f * _e1463))));
param_175 = _e1529;
let _e1530 = scWalker_f((&param_174), (&param_175));
let _e1531 = (_e1530 * _e1452);
if (_e1487 == _e1429) {
param_176 = 26f;
param_177 = 12f;
param_178 = _e1465;
let _e1533 = scFall_f((&param_176), (&param_177), (&param_178));
phi_7069_ = _e1455;
phi_7066_ = max(_e1457, (_e1531 * _e1533));
} else {
phi_7070_ = _e1455;
if _e1487 {
phi_7070_ = (_e1455 * (1f - ((0.6f * _e1531) * _e659)));
}
let _e1541 = phi_7070_;
phi_7069_ = _e1541;
phi_7066_ = _e1457;
}
let _e1543 = phi_7069_;
let _e1545 = phi_7066_;
phi_7068_ = _e1543;
phi_7065_ = _e1545;
}
let _e1547 = phi_7068_;
let _e1549 = phi_7065_;
local_3 = _e1547;
local_4 = _e1549;
continue;
} else {
break;
}
continuing {
let _e1753 = local_3;
phi_7038_ = _e1753;
let _e1756 = local_4;
phi_7035_ = _e1756;
phi_7033_ = (_e1459 + 1i);
}
}
let _e1768 = local_5;
phi_7036_ = _e1768;
let _e1771 = local_6;
phi_7034_ = _e1771;
}
let _e1552 = phi_7036_;
let _e1554 = phi_7034_;
let _e1557 = (_e1554 * (1f - max(_e1331, _e612)));
phi_7041_ = _e1552;
if _e1429 {
phi_7041_ = (_e1552 * (1f - (((0.8f * _e1557) * _e659) * (1f - (0.7f * _e1333)))));
}
let _e1566 = phi_7041_;
let _e1568 = ((_e622 - vec2<f32>(0.085f, 0.01f)) * vec2<f32>(1f, 1.5f));
let _e1569 = dot(_e1568, _e1568);
let _e1575 = given.uLevel;
let _e1579 = given.uMic;
let _e1583 = given.uCue;
let _e1590 = max(-(_e1382), 0f);
if ((_e1590 + _e1383) > 0f) {
let _e1593 = scAmber;
phi_7039_ = mix(vec3<f32>(1f, 1f, 1f), (_e1593 * 0.6f), vec3(max(_e1590, _e1383)));
} else {
phi_7039_ = vec3<f32>(1f, 1f, 1f);
}
let _e1599 = phi_7039_;
param_179 = (_e1566 + ((((vec3<f32>(0.3f, 0.13f, 0.055f) * exp((_e1569 * -26f))) * (((0.25f + (0.5f * _e1575)) + (0.5f * _e1579)) + (0.5f * _e1583))) * mix(0.6f, 1.4f, _e687)) * _e1599));
let _e1602 = scAir;
param_180 = _e1602;
param_181 = 1f;
let _e1603 = scOn_f((&param_179), (&param_180), (&param_181));
let _e1604 = scAir;
if _e1429 {
phi_7044_ = 0f;
} else {
phi_7044_ = (_e1557 * mix(0.95f, 0.8f, _e1383));
}
let _e1610 = phi_7044_;
let _e1612 = mix(_e1603, (vec3<f32>(0.006f, 0.007f, 0.012f) + (_e1604 * 0.06f)), vec3(_e1610));
phi_7046_ = _e1612;
if (_e1452 < 0f) {
phi_7047_ = _e1612;
phi_7045_ = 0i;
loop {
let _e1615 = phi_7047_;
let _e1617 = phi_7045_;
local_8 = _e1615;
if (_e1617 < 3i) {
let _e1619 = f32(_e1617);
let _e1621 = (4.5f + (3.5f * _e1619));
let _e1625 = (*p_4)[0u];
let _e1627 = (*p_4)[1u];
let _e1634 = (*p_4)[1u];
g = vec2<f32>(((_e1625 * _e1621) + (0.3f * sin((((_e1627 * 2f) + _e717) + _e1619)))), (_e1634 * _e1621));
let _e1638 = g[0u];
i[0u] = floor(_e1638);
let _e1641 = (_e708 * (0.16f - (0.03f * _e1619)));
let _e1646 = i[0u];
param_182 = (_e1646 + (3f * _e1619));
let _e1649 = hash11_f((&param_182));
let _e1653 = g[1u];
g[1u] = (_e1653 + ((_e1641 - (floor((_e1641 / 64f)) * 64f)) + (9f * _e1649)));
let _e1655 = g[1u];
i[1u] = floor(_e1655);
let _e1658 = i[0u];
let _e1661 = i[1u];
param_183 = vec2<f32>((_e1658 + (17f * _e1619)), (_e1661 - (floor((_e1661 / 64f)) * 64f)));
let _e1667 = hash22_f((&param_183));
h_3 = _e1667;
let _e1669 = h_3[0u];
let _e1671 = (0.1f + (0.16f * _e1669));
let _e1672 = g;
let _e1673 = i;
let _e1678 = (((_e1672 - _e1673) - vec2<f32>(0.5f, 0.5f)) - ((_e1667 - vec2<f32>(0.5f, 0.5f)) * 0.45f));
let _e1679 = scAir;
let _e1690 = h_3[1u];
param_184 = _e1678;
let _e1694 = scBlades_f((&param_184));
param_185 = _e1671;
param_186 = (_e1671 * 0.7f);
param_187 = _e1694;
let _e1695 = scFall_f((&param_185), (&param_186), (&param_187));
local_7 = mix(_e1615, mix(((vec3<f32>(0.32f, 0.35f, 0.42f) + (_e1679 * 0.4f)) + vec3((0.1f * _e1575))), vec3<f32>(1.6f, 1.6f, 1.6f), vec3(_e1383)), vec3(((((_e1452 * -0.55f) * step(0.45f, _e1690)) * _e1695) * (0.75f + (0.25f * smoothstep((_e1671 * 0.5f), _e1671, length(_e1678)))))));
continue;
} else {
break;
}
continuing {
let _e1777 = local_7;
phi_7047_ = _e1777;
phi_7045_ = (_e1617 + 1i);
}
}
let _e1781 = local_8;
phi_7046_ = _e1781;
}
let _e1707 = phi_7046_;
return _e1707;
}
fn scSharp_f(q_5: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var cell: vec2<f32>;
var f_3: vec2<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: vec2<f32>;
var phi_7240_: vec3<f32>;
var phi_7237_: i32;
var phi_7238_: f32;
var phi_7242_: vec3<f32>;
var phi_7243_: vec3<f32>;
var local_9: vec3<f32>;
let _e495 = (*q_5)[0u];
let _e498 = (*q_5)[1u];
param_188 = vec2<f32>((_e495 * 0.4f), (_e498 + 0.02f));
let _e501 = scSky_f((&param_188));
let _e502 = (_e501 * 1.9f);
let _e503 = (*q_5)[1u];
phi_7242_ = _e502;
if (_e503 < 0.27f) {
phi_7240_ = _e502;
phi_7237_ = 0i;
loop {
let _e506 = phi_7240_;
let _e508 = phi_7237_;
let _e509 = f32(_e508);
let _e511 = (0.075f + (0.075f * _e509));
let _e512 = (*q_5)[0u];
let _e514 = given.uTravel;
let _e518 = (_e512 + (_e514 * (0.007f + (0.02f * _e509))));
let _e520 = floor((_e518 / _e511));
param_189 = vec2<f32>((_e520 - (floor((_e520 / 512f)) * 512f)), (3f + _e509));
let _e527 = hash21_f((&param_189));
let _e535 = (((0.08f + (0.15f * _e527)) * (1f + (0.4f * _e509))) * step((0.3f * _e509), _e527));
let _e536 = (-0.08f + _e535);
let _e539 = given.uOwn[4i];
phi_7238_ = _e536;
if (_e539 != 0f) {
phi_7238_ = (_e536 + ((_e535 * max(_e539, 0f)) - (0.3f * max(-(_e539), 0f))));
}
let _e549 = phi_7238_;
let _e550 = (*px);
let _e552 = (*q_5)[1u];
let _e554 = (*px);
param_190 = _e554;
param_191 = -(_e550);
param_192 = (_e552 - _e549);
let _e555 = scFall_f((&param_190), (&param_191), (&param_192));
let _e559 = vec2<f32>((_e511 * 0.2f), (0.024f + (0.008f * _e509)));
cell = _e559;
let _e560 = (*q_5)[1u];
let _e562 = (vec2<f32>(_e518, _e560) / _e559);
f_3 = abs((fract(_e562) - vec2<f32>(0.5f, 0.5f)));
let _e566 = floor(_e562);
param_193 = ((_e566 - (floor((_e566 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f))) + vec2((_e509 * 37f)));
let _e574 = hash21_f((&param_193));
param_194 = 0.36f;
param_195 = 0.28f;
let _e577 = f_3[0u];
param_196 = _e577;
let _e578 = scFall_f((&param_194), (&param_195), (&param_196));
param_197 = 0.34f;
param_198 = 0.24f;
let _e581 = f_3[1u];
param_199 = _e581;
let _e582 = scFall_f((&param_197), (&param_198), (&param_199));
let _e584 = (*px);
let _e586 = cell[0u];
let _e592 = scAmber;
let _e593 = scPale;
let _e598 = given.uLevel;
let _e600 = scLit;
let _e609 = mix(_e506, (mix(vec3<f32>(0.035f, 0.028f, 0.045f), vec3<f32>(0.008f, 0.009f, 0.016f), vec3(_e509)) + (((mix(_e592, _e593, vec3(_e527)) * mix(((step(0.72f, _e574) * _e578) * _e582), 0.15f, smoothstep(0.25f, 0.6f, (_e584 / _e586)))) * (0.35f + ((0.8f * _e598) * _e600))) * (0.5f + (0.5f * _e509)))), vec3(_e555));
local_9 = _e609;
continue;
continuing {
let _e610 = (_e508 + 1i);
phi_7240_ = _e609;
phi_7237_ = _e610;
break if !((_e610 < 2i));
}
}
let _e656 = local_9;
phi_7242_ = _e656;
}
let _e614 = phi_7242_;
let _e617 = given.uOwn[3i];
let _e618 = max(_e617, 0f);
phi_7243_ = _e614;
if (_e618 > 0f) {
let _e620 = (*q_5);
param_200 = _e620;
let _e621 = scSky_f((&param_200));
let _e622 = (*q_5)[1u];
phi_7243_ = mix(_e614, (_e621 * (0.55f + (0.5f * smoothstep(-0.2f, 0.2f, _e622)))), vec3((0.7f * _e618)));
}
let _e631 = phi_7243_;
let _e632 = (*px);
let _e634 = (*q_5)[1u];
let _e636 = (*px);
param_201 = _e636;
param_202 = -(_e632);
param_203 = (_e634 + 0.19f);
let _e637 = scFall_f((&param_201), (&param_202), (&param_203));
let _e640 = (*q_5)[0u];
let _e642 = (*q_5)[1u];
param_204 = vec2<f32>((_e640 * 0.4f), (-0.1f - _e642));
let _e646 = scSky_f((&param_204));
return mix(_e631, (vec3<f32>(0.016f, 0.014f, 0.022f) + (_e646 * 0.25f)), vec3((_e637 * (1f - _e618))));
}
fn scSide_f(q_6: ptr<function, vec2<f32>>, size_2: ptr<function, f32>, frame: ptr<function, vec2<f32>>) -> vec3<f32> {
var h_4: vec2<f32>;
var param_205: vec2<f32>;
var c_7: vec2<f32>;
var v_2: vec2<f32>;
var m_3: vec4<f32>;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: vec4<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: vec2<f32>;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var phi_7159_: vec3<f32>;
var phi_7071_: i32;
var phi_7072_: f32;
var phi_3939_: bool;
var phi_3940_: bool;
var phi_3941_: bool;
var phi_7074_: i32;
var phi_7155_: vec3<f32>;
var phi_7081_: i32;
var phi_7075_: i32;
var phi_7077_: i32;
var phi_7078_: i32;
var phi_7079_: f32;
var phi_7092_: f32;
var phi_7093_: f32;
var phi_7094_: f32;
var phi_4160_: bool;
var phi_4173_: bool;
var phi_4182_: bool;
var phi_7107_: f32;
var phi_7108_: f32;
var phi_7111_: vec3<f32>;
var phi_7112_: vec3<f32>;
var phi_7113_: vec3<f32>;
var phi_7114_: vec3<f32>;
var phi_7115_: vec3<f32>;
var phi_7121_: f32;
var phi_7122_: f32;
var phi_7123_: f32;
var phi_7124_: f32;
var phi_7129_: f32;
var phi_7140_: f32;
var phi_7142_: f32;
var phi_7176_: vec3<f32>;
var phi_7231_: vec3<f32>;
var phi_7230_: vec3<f32>;
var phi_7234_: i32;
var phi_7233_: i32;
var phi_7229_: vec3<f32>;
var local_10: vec3<f32>;
var phi_7232_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
phi_7159_ = vec3<f32>(0f, 0f, 0f);
phi_7071_ = 0i;
loop {
let _e501 = phi_7159_;
let _e503 = phi_7071_;
let _e504 = f32(_e503);
if (_e503 == 0i) {
phi_7072_ = 0.12f;
} else {
let _e507 = (0.02f * _e504);
phi_7072_ = ((_e504 * (0.19f + _e507)) - 0.03f);
}
let _e513 = phi_7072_;
let _e515 = given.uTravel;
let _e521 = (_e515 * ((0.007f + ((0.011f * _e504) * _e504)) + (0.006f * _e504)));
let _e523 = (*q_6)[0u];
let _e525 = ((_e523 + _e521) / _e513);
let _e530 = ((0.027f + (0.026f * _e504)) + ((0.01f * _e504) * _e504));
let _e532 = (*size_2);
let _e534 = scOpen;
let _e535 = (((1.55f * _e530) * _e532) * _e534);
let _e538 = given.uOwn[5i];
let _e539 = (_e538 != 0f);
phi_3941_ = _e539;
if !(_e539) {
let _e542 = (*q_6)[1u];
let _e546 = (_e542 < ((0.37f - (0.02f * _e504)) + _e535));
phi_3940_ = _e546;
if _e546 {
let _e547 = (*q_6)[1u];
let _e549 = (_e547 > (-0.2f - _e535));
phi_3939_ = _e549;
if !(_e549) {
let _e552 = (*size_2);
phi_3939_ = ((_e503 > 0i) && (_e552 > 0.5f));
}
let _e556 = phi_3939_;
phi_3940_ = _e556;
}
let _e558 = phi_3940_;
phi_3941_ = _e558;
}
let _e560 = phi_3941_;
phi_7229_ = _e501;
if _e560 {
let _e563 = given.uOwn[0i];
let _e564 = (_e563 > 0f);
if _e564 {
phi_7074_ = select(3i, 5i, (_e563 > 0.25f));
} else {
let _e567 = fract(_e525);
phi_7074_ = select(1i, 2i, ((0.1f + min(_e567, (1f - _e567))) < ((1.2f * _e535) / _e513)));
}
let _e576 = phi_7074_;
phi_7155_ = _e501;
phi_7081_ = 0i;
phi_7075_ = 0i;
loop {
let _e578 = phi_7155_;
let _e580 = phi_7081_;
let _e582 = phi_7075_;
let _e583 = floor(_e525);
phi_7079_ = (_e583 + (f32(_e582) * select(1f, -1f, (fract(_e525) < 0.5f))));
if _e564 {
if (_e582 == 4i) {
phi_7078_ = -2i;
} else {
if (_e582 == 3i) {
phi_7077_ = 2i;
} else {
phi_7077_ = (_e582 - 1i);
}
let _e594 = phi_7077_;
phi_7078_ = _e594;
}
let _e596 = phi_7078_;
phi_7079_ = (_e583 + f32(_e596));
}
let _e600 = phi_7079_;
let _e608 = f32(_e580);
param_205 = vec2<f32>(((_e600 - (floor((_e600 / 512f)) * 512f)) + 3f), ((7f + (_e504 * 13f)) + (_e608 * 5f)));
let _e612 = hash22_f((&param_205));
h_4 = _e612;
let _e615 = h_4[0u];
c_7 = vec2<f32>(((((_e600 + 0.1f) + (0.8f * _e615)) * _e513) - _e521), 0f);
let _e621 = (_e503 == 2i);
if _e621 {
let _e623 = h_4[1u];
let _e624 = h_4[1u];
phi_7093_ = mix(-0.2f, 0.32f, (_e623 * _e624));
} else {
if (_e503 == 1i) {
let _e629 = h_4[1u];
phi_7092_ = (-0.1f + (0.38f * _e629));
} else {
let _e635 = h_4[1u];
phi_7092_ = (((_e608 * 0.1f) - 0.09f) + (0.36f * _e635));
}
let _e639 = phi_7092_;
phi_7093_ = _e639;
}
let _e641 = phi_7093_;
c_7[1u] = _e641;
if _e539 {
if (_e538 > 0f) {
let _e644 = c_7[1u];
let _e646 = h_4[1u];
phi_7094_ = mix(_e644, ((fract(((_e646 * 5.3f) + (0.3f * _e504))) - 0.5f) * 1.1f), max(_e538, 0f));
} else {
let _e655 = c_7[1u];
let _e657 = h_4[1u];
let _e659 = h_4[1u];
phi_7094_ = mix(_e655, ((-0.2f + ((0.1f * _e657) * _e659)) + (0.02f * _e504)), max(-(_e538), 0f));
}
let _e668 = phi_7094_;
c_7[1u] = _e668;
}
let _e669 = h_4[0u];
let _e673 = (*size_2);
let _e675 = scOpen;
let _e677 = scNear;
let _e680 = ((((_e530 * (0.7f + (0.6f * _e669))) * _e673) * _e675) * (1f - (0.55f * _e677)));
let _e681 = (*q_6);
let _e682 = c_7;
let _e683 = (_e681 - _e682);
v_2 = _e683;
let _e685 = (_e680 * _e680);
let _e687 = (dot(_e683, _e683) < (_e685 * 1.35f));
let _e690 = given.uOwn[2i];
let _e691 = (_e690 == 0f);
phi_4160_ = _e691;
if _e691 {
phi_4160_ = (_e538 <= 0f);
}
let _e694 = phi_4160_;
let _e695 = (_e503 > 0i);
let _e698 = ((_e694 && _e695) && (_e580 == 0i));
phi_4173_ = _e698;
if _e698 {
let _e700 = (*q_6)[1u];
phi_4173_ = (_e700 < -0.17f);
}
let _e703 = phi_4173_;
phi_4182_ = _e703;
if _e703 {
let _e705 = v_2[0u];
phi_4182_ = (abs(_e705) < (_e680 * 1.4f));
}
let _e710 = phi_4182_;
phi_7230_ = _e578;
if (_e687 || _e710) {
let _e713 = c_7[0u];
let _e716 = h_4[0u];
let _e719 = h_4[1u];
let _e723 = (fract(((_e716 * 5f) + (_e719 * 3f))) * 8f);
let _e724 = h_4[1u];
let _e726 = fract((_e724 * 7.31f));
phi_7108_ = _e723;
if _e621 {
if (_e723 < 2.6f) {
phi_7107_ = 0.5f;
} else {
phi_7107_ = select(_e723, 1.5f, (_e723 < 5.4f));
}
let _e731 = phi_7107_;
phi_7108_ = _e731;
}
let _e733 = phi_7108_;
let _e734 = c_7[1u];
param_206 = vec2<f32>(((_e713 * 0.56179774f) + 0.5f), clamp((0.5f - (_e734 * 1.6f)), 0f, 1f));
let _e739 = piece_f((&param_206));
m_3 = _e739;
let _e740 = (_e733 < 1f);
if _e740 {
let _e742 = scCol[0i];
phi_7115_ = _e742;
} else {
if (_e733 < 2f) {
let _e745 = scCol[1i];
phi_7114_ = _e745;
} else {
if (_e733 < 3f) {
let _e748 = scCol[2i];
phi_7113_ = _e748;
} else {
if (_e733 < 4f) {
let _e751 = scCol[3i];
phi_7112_ = _e751;
} else {
if (_e733 < 6.4f) {
let _e753 = scAmber;
phi_7111_ = _e753;
} else {
let _e754 = scRed;
let _e755 = scPale;
phi_7111_ = select(_e755, _e754, vec3(_e621));
}
let _e759 = phi_7111_;
phi_7112_ = _e759;
}
let _e761 = phi_7112_;
phi_7113_ = _e761;
}
let _e763 = phi_7113_;
phi_7114_ = _e763;
}
let _e765 = phi_7114_;
phi_7115_ = _e765;
}
let _e767 = phi_7115_;
if _e740 {
let _e769 = scLv[0u];
phi_7124_ = (1.2f * _e769);
} else {
if (_e733 < 2f) {
let _e773 = scLv[1u];
phi_7123_ = (1.4f * _e773);
} else {
if (_e733 < 3f) {
let _e777 = scLv[2u];
phi_7122_ = _e777;
} else {
if (_e733 < 4f) {
let _e780 = scLv[3u];
phi_7121_ = _e780;
} else {
param_207 = _e726;
let _e781 = band_f((&param_207));
phi_7121_ = (0.8f * _e781);
}
let _e784 = phi_7121_;
phi_7122_ = _e784;
}
let _e786 = phi_7122_;
phi_7123_ = _e786;
}
let _e788 = phi_7123_;
phi_7124_ = _e788;
}
let _e790 = phi_7124_;
if (_e733 < 4f) {
phi_7129_ = 0.03f;
} else {
phi_7129_ = (0.2f - (0.05f * _e504));
}
let _e795 = phi_7129_;
let _e797 = given.uTime;
let _e798 = h_4[0u];
let _e802 = h_4[1u];
let _e806 = (fract(((_e797 * (0.2f + (0.16f * _e798))) + (_e802 * 9f))) - 0.5f);
let _e808 = given.uHigh;
let _e816 = scLit;
param_208 = _e739;
let _e821 = scTint_f((&param_208));
let _e825 = m_3[3u];
let _e829 = scLit;
if _e621 {
let _e832 = h_4[0u];
phi_7140_ = (0.28f + (0.26f * _e832));
} else {
phi_7140_ = (1f - (0.2f * _e504));
}
let _e838 = phi_7140_;
let _e839 = ((((_e767 * (_e795 + ((0.5f * _e790) * _e816))) * (1f + ((0.8f * _e808) * (1f - ((8f * _e806) * _e806))))) + (((_e821 * select(1.1f, 0.5f, _e621)) + ((_e767 * _e825) * 0.3f)) * _e829)) * _e838);
phi_7176_ = _e578;
if _e687 {
let _e842 = (*size_2);
if (_e842 > 0.5f) {
phi_7142_ = (0.04f + (0.03f * _e504));
} else {
phi_7142_ = 0.3f;
}
let _e847 = phi_7142_;
param_209 = _e683;
let _e848 = (*frame);
param_210 = _e848;
param_211 = _e680;
param_212 = max(_e726, (0.35f * _e504));
param_213 = _e847;
let _e849 = scDisc_f((&param_209), (&param_210), (&param_211), (&param_212), (&param_213));
let _e851 = scGlare;
let _e852 = (*size_2);
phi_7176_ = (_e578 + ((_e839 * _e849) * mix(1f, _e851, step(_e852, 0.5f))));
}
let _e858 = phi_7176_;
phi_7231_ = _e858;
if _e710 {
let _e861 = v_2[0u];
let _e863 = v_2[0u];
let _e868 = (*q_6)[1u];
let _e874 = v_2[0u];
param_214 = 1.4f;
param_215 = 1.1f;
param_216 = (abs(_e874) / _e680);
let _e877 = scFall_f((&param_214), (&param_215), (&param_216));
param_217 = -0.17f;
param_218 = -0.27f;
let _e879 = (*q_6)[1u];
param_219 = _e879;
let _e880 = scFall_f((&param_217), (&param_218), (&param_219));
phi_7231_ = (_e858 + ((((_e839 * 0.3f) * exp(((((-(_e861) * _e863) / _e685) * 2f) + ((_e868 + 0.17f) * 9f)))) * _e877) * _e880));
}
let _e884 = phi_7231_;
phi_7230_ = _e884;
}
let _e886 = phi_7230_;
let _e887 = (_e580 + 1i);
phi_7234_ = _e887;
phi_7233_ = _e582;
local_11 = _e886;
if (_e887 >= select(2i, 1i, _e695)) {
let _e890 = (_e582 + 1i);
if (_e890 >= _e576) {
break;
}
phi_7234_ = 0i;
phi_7233_ = _e890;
}
let _e893 = phi_7234_;
let _e895 = phi_7233_;
continue;
continuing {
phi_7155_ = _e886;
phi_7081_ = _e893;
phi_7075_ = _e895;
}
}
let _e973 = local_11;
phi_7229_ = _e973;
}
let _e897 = phi_7229_;
local_10 = _e897;
local_12 = _e897;
continue;
continuing {
let _e898 = (_e503 + 1i);
phi_7159_ = _e897;
phi_7071_ = _e898;
break if !((_e898 < 3i));
}
}
let _e901 = (*size_2);
let _e903 = scOpen;
let _e905 = (*q_6);
let _e907 = given.uHits;
let _e911 = (_e905 - vec2<f32>(((1.25f * _e907) - 0.63f), -0.15f));
let _e977 = local_12;
phi_7232_ = _e977;
if (_e907 > 0.002f) {
let _e913 = scRed;
let _e915 = scCol[4i];
param_220 = _e911;
let _e919 = (*frame);
param_221 = _e919;
param_222 = ((0.085f * _e901) * _e903);
param_223 = 0.95f;
param_224 = 0.05f;
let _e920 = scDisc_f((&param_220), (&param_221), (&param_222), (&param_223), (&param_224));
let _e921 = dot(_e911, _e911);
let _e929 = local_10;
phi_7232_ = (_e929 + (((mix(_e913, _e915, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e907) * 2f) * (_e920 + (0.1f * exp((_e921 * -60f))))));
}
let _e932 = phi_7232_;
return _e932;
}
fn scDrop_f(p_5: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, seed: ptr<function, f32>, some: ptr<function, f32>, size_3: ptr<function, f32>, turn_1: ptr<function, mat2x2<f32>>) -> f32 {
var st: vec2<f32>;
var param_225: f32;
var h_5: vec2<f32>;
var param_226: vec2<f32>;
var c_8: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var phi_7244_: f32;
var phi_4955_: bool;
var phi_4973_: bool;
var phi_5034_: bool;
var phi_7247_: f32;
let _e489 = given.uOwn[6i];
let _e490 = max(_e489, 0f);
let _e491 = (*cell_1);
st = vec2(_e491);
let _e493 = (_e490 > 0f);
if _e493 {
(*turn_1) = mat2x2<f32>(vec2<f32>(1f, 0f), vec2<f32>(0f, 1f));
let _e497 = st[1u];
st[1u] = (_e497 * (1f + (4f * _e490)));
let _e499 = (*cell_1);
let _e500 = (*seed);
let _e503 = (*p_5)[0u];
(*p_5)[0u] = (_e503 + (_e499 * _e500));
let _e506 = given.uTime;
let _e508 = (*p_5)[0u];
let _e509 = (*cell_1);
let _e512 = (*seed);
param_225 = (floor((_e508 / _e509)) + _e512);
let _e514 = hash11_f((&param_225));
let _e519 = (*p_5)[1u];
(*p_5)[1u] = (_e519 + (((_e506 * 0.01f) + (7.3f * _e514)) * _e490));
}
let _e521 = (*turn_1);
let _e522 = (*p_5);
let _e524 = st;
let _e526 = floor(((_e521 * _e522) / _e524));
let _e527 = (*seed);
param_226 = (_e526 + vec2(_e527));
let _e530 = hash22_f((&param_226));
h_5 = _e530;
let _e535 = st;
let _e537 = (*turn_1);
let _e538 = ((((_e526 + vec2<f32>(0.5f, 0.5f)) + ((_e530 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) * _e535) * _e537);
c_8 = _e538;
let _e540 = h_5[1u];
let _e542 = fract((_e540 * 11.7f));
let _e543 = (*p_5);
let _e545 = (*p_5);
phi_7244_ = dot((_e543 - _e538), (_e545 - _e538));
if _e493 {
let _e548 = (*cell_1);
let _e550 = h_5[1u];
let _e555 = c_8[1u];
c_8[1u] = (_e555 - ((_e490 * _e548) * (0.3f + (0.5f * _e550))));
let _e558 = (*cell_1);
let _e561 = (*p_5)[1u];
let _e563 = (*cell_1);
let _e566 = h_5[0u];
let _e571 = c_8[1u];
let _e572 = (*p_5)[1u];
let _e576 = (*p_5)[0u];
(*p_5)[0u] = (_e576 + ((((_e490 * 0.04f) * _e558) * sin((((_e561 * 3f) / _e563) + (_e566 * 9f)))) * step(_e571, _e572)));
phi_7244_ = 0f;
}
let _e579 = phi_7244_;
let _e580 = (*some);
let _e582 = (_e542 > (_e580 * 1.25f));
phi_4955_ = _e582;
if !(_e582) {
let _e584 = (*cell_1);
let _e586 = (*cell_1);
let _e588 = (*size_3);
let _e590 = (*size_3);
phi_4955_ = (_e579 > ((((3f * _e584) * _e586) * _e588) * _e590));
}
let _e594 = phi_4955_;
phi_4973_ = _e594;
if !(_e594) {
let _e596 = (*some);
let _e598 = c_8[0u];
let _e601 = c_8[1u];
phi_4973_ = (_e542 > (_e596 * (0.85f + (0.4f * sin(((_e598 * 8f) + (5f * _e601)))))));
}
let _e610 = phi_4973_;
if _e610 {
return 9f;
}
let _e612 = given.uTime;
let _e614 = h_5[0u];
let _e618 = h_5[1u];
let _e621 = fract(((_e612 / (70f + (60f * _e614))) + (_e618 * 7f)));
param_227 = 1f;
param_228 = 0.96f;
param_229 = _e621;
let _e623 = scFall_f((&param_227), (&param_228), (&param_229));
let _e625 = h_5[0u];
let _e627 = h_5[1u];
let _e630 = fract(((_e625 * 17.3f) + (_e627 * 5.1f)));
let _e631 = (*cell_1);
let _e632 = (*size_3);
scDr = (((_e631 * _e632) * (0.35f + ((0.65f * _e630) * _e630))) * (smoothstep(0f, 0.25f, _e621) * _e623));
let _e639 = scDr;
let _e640 = scPx;
let _e641 = (_e639 < _e640);
phi_5034_ = _e641;
if !(_e641) {
let _e643 = scDr;
let _e645 = scDr;
phi_5034_ = (_e579 > ((3f * _e643) * _e645));
}
let _e649 = phi_5034_;
if _e649 {
return 9f;
}
let _e650 = (*p_5);
let _e651 = c_8;
let _e653 = scDr;
scV = ((_e650 - _e651) / vec2(_e653));
if _e493 {
let _e657 = scV[0u];
if (abs(_e657) > 1.3f) {
return 9f;
}
let _e660 = (*cell_1);
let _e663 = h_5[0u];
let _e667 = scDr;
let _e668 = ((((1.6f * _e660) * _e490) * (0.4f + (0.6f * _e663))) / _e667);
let _e670 = scV[1u];
if (_e670 > 0f) {
phi_7247_ = (max((_e670 - _e668), 0f) + (0.35f * clamp((_e670 / _e668), 0f, 1f)));
} else {
phi_7247_ = _e670;
}
let _e679 = phi_7247_;
scV[1u] = _e679;
let _e685 = scV[0u];
scV[0u] = (_e685 * (1f + ((0.9f * _e490) * clamp((_e670 / _e668), 0f, 1f))));
scTail = (_e490 * clamp((_e670 * 1.4f), 0f, 1f));
}
let _e691 = scV[1u];
let _e693 = h_5[0u];
let _e698 = scV[0u];
let _e700 = h_5[1u];
let _e706 = (*cell_1);
let _e707 = (*size_3);
let _e711 = scV;
scV = (_e711 + ((vec2<f32>(sin(((_e691 * 2.6f) + (_e693 * 20f))), sin(((_e698 * 2.3f) + (_e700 * 31f)))) * 0.13f) * smoothstep(0.02f, 0.06f, (_e706 * _e707))));
let _e713 = scV[1u];
let _e716 = scV[0u];
scV[0u] = (_e716 * (1f + (0.16f * _e713)));
let _e718 = scV[1u];
scV[1u] = (_e718 * 0.92f);
let _e720 = scV;
return length(_e720);
}
fn scPane_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var V: vec2<f32>;
var param_230: vec2<f32>;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: mat2x2<f32>;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var q_7: vec2<f32>;
var param_239: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: vec2<f32>;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var f_4: vec2<f32>;
var param_262: vec2<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec2<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: vec3<f32>;
var param_287: f32;
var phi_7297_: f32;
var phi_7248_: i32;
var phi_7249_: f32;
var phi_7250_: f32;
var phi_7253_: f32;
var phi_7255_: f32;
var phi_7267_: f32;
var phi_7265_: f32;
var phi_7275_: f32;
var phi_7271_: f32;
var phi_7274_: f32;
var phi_7270_: f32;
var phi_7268_: f32;
var phi_7279_: f32;
var phi_7278_: f32;
var phi_7277_: f32;
var phi_7383_: f32;
var phi_7382_: f32;
var phi_7317_: f32;
var phi_7303_: f32;
var phi_7301_: f32;
var phi_7315_: vec2<f32>;
var phi_5425_: bool;
var phi_7339_: f32;
var phi_7329_: f32;
var phi_7334_: f32;
var phi_7335_: f32;
var phi_7411_: vec3<f32>;
var phi_7413_: vec3<f32>;
var phi_7341_: f32;
var phi_7349_: vec3<f32>;
var phi_7352_: vec3<f32>;
var phi_7351_: vec3<f32>;
var phi_7354_: vec3<f32>;
var phi_7359_: vec3<f32>;
var phi_7414_: vec3<f32>;
V = vec2<f32>(0f, 0f);
phi_7297_ = 0f;
phi_7248_ = 0i;
loop {
let _e537 = phi_7297_;
let _e539 = phi_7248_;
let _e541 = (_e539 == 0i);
if _e541 {
phi_7250_ = 0.36f;
} else {
if (_e539 == 1i) {
phi_7249_ = 0.135f;
} else {
phi_7249_ = select(0.026f, 0.058f, (_e539 == 2i));
}
let _e546 = phi_7249_;
phi_7250_ = _e546;
}
let _e548 = phi_7250_;
if _e541 {
phi_7253_ = 0.8f;
} else {
phi_7253_ = select(0.46f, 0.55f, (_e539 == 1i));
}
let _e552 = phi_7253_;
if (_e539 > 1i) {
let _e555 = given.uTexture;
phi_7255_ = (0.75f + (0.4f * _e555));
} else {
phi_7255_ = 1f;
}
let _e559 = phi_7255_;
let _e560 = (0.3f * _e559);
let _e563 = given.uOwn[6i];
phi_7267_ = _e552;
if (_e563 < 0f) {
phi_7267_ = (_e552 * (1f + (1.01f * _e563)));
}
let _e569 = phi_7267_;
phi_7265_ = _e560;
if (_e563 > 0f) {
phi_7265_ = (_e560 * (1f - (0.3f * _e563)));
}
let _e575 = phi_7265_;
let _e578 = given.uOwn[7i];
phi_7274_ = _e575;
phi_7270_ = _e569;
phi_7268_ = _e548;
if (_e578 > 0f) {
if (_e539 > 0i) {
phi_7275_ = _e575;
phi_7271_ = (_e569 * (1f - (0.93f * _e578)));
} else {
phi_7275_ = (_e575 * (1f + (0.2f * _e578)));
phi_7271_ = _e569;
}
let _e591 = phi_7275_;
let _e593 = phi_7271_;
phi_7274_ = _e591;
phi_7270_ = _e593;
phi_7268_ = (_e548 * (1f + (0.5f * _e578)));
}
let _e595 = phi_7274_;
let _e597 = phi_7270_;
let _e599 = phi_7268_;
phi_7279_ = _e595;
phi_7278_ = _e597;
phi_7277_ = _e599;
if (_e578 < 0f) {
phi_7279_ = (_e595 * (1f - (0.28f * _e578)));
phi_7278_ = mix(_e597, select(0.8f, 0.12f, (_e539 < 1i)), -(_e578));
phi_7277_ = (_e599 * (1f + (0.6f * _e578)));
}
let _e612 = phi_7279_;
let _e614 = phi_7278_;
let _e616 = phi_7277_;
let _e619 = (*p_6);
param_230 = _e619;
param_231 = _e616;
param_232 = (5f + (9f * f32(_e539)));
param_233 = _e614;
param_234 = _e612;
let _e621 = table_0[_e539];
param_235 = _e621;
let _e622 = scDrop_f((&param_230), (&param_231), (&param_232), (&param_233), (&param_234), (&param_235));
phi_7383_ = _e537;
if ((_e622 < 9f) && (_e622 < 1.5f)) {
param_236 = 1.5f;
param_237 = 1f;
param_238 = _e622;
let _e626 = scFall_f((&param_236), (&param_237), (&param_238));
let _e627 = max(_e537, _e626);
if (_e622 < 1.1f) {
let _e629 = scV;
V = _e629;
let _e630 = scDr;
let _e631 = scTail;
phi_7382_ = _e627;
phi_7317_ = _e631;
phi_7303_ = _e630;
phi_7301_ = _e622;
break;
}
phi_7383_ = _e627;
}
let _e633 = phi_7383_;
continue;
continuing {
let _e634 = (_e539 + 1i);
phi_7297_ = _e633;
phi_7248_ = _e634;
phi_7382_ = _e633;
phi_7317_ = 0f;
phi_7303_ = 0.1f;
phi_7301_ = 9f;
break if !((_e634 < 4i));
}
}
let _e638 = phi_7382_;
let _e640 = phi_7317_;
let _e642 = phi_7303_;
let _e644 = phi_7301_;
let _e645 = (_e644 < 1f);
let _e646 = scPx;
let _e648 = scNear;
let _e653 = smoothstep(0.004f, 0.03f, _e642);
if _e645 {
let _e655 = (*p_6)[0u];
let _e658 = (*p_6)[1u];
let _e662 = V;
phi_7315_ = (vec2<f32>((_e655 * 0.8f), (0.07f + (0.1f * _e658))) - ((_e662 * vec2<f32>(0.42f, 0.36f)) * (0.62f + (0.5f * min((_e644 * _e644), 1f)))));
} else {
let _e668 = (*p_6);
phi_7315_ = _e668;
}
let _e670 = phi_7315_;
q_7 = _e670;
let _e671 = (_e640 > 0f);
if _e671 {
let _e672 = q_7;
let _e673 = (*p_6);
let _e675 = V[0u];
q_7 = mix(_e672, (_e673 - vec2<f32>((_e675 * 0.07f), 0f)), vec2(_e640));
}
let _e683 = given.uOwn[2i];
let _e684 = max(_e683, 0f);
let _e685 = mix(-0.64f, -0.27f, _e684);
let _e686 = (_e684 > 0f);
phi_5425_ = _e686;
if _e686 {
let _e688 = q_7[1u];
phi_5425_ = (_e688 < _e685);
}
let _e691 = phi_5425_;
phi_7339_ = 0f;
if _e691 {
let _e693 = q_7[1u];
let _e694 = (_e685 - _e693);
let _e696 = q_7[0u];
let _e699 = log((_e694 + 0.06f));
let _e702 = given.uTime;
param_239 = vec2<f32>((_e696 * 3f), ((-5f * _e699) - (_e702 * 0.2f)));
let _e706 = noise_f((&param_239));
let _e707 = q_7[0u];
param_240 = vec2<f32>((_e707 * 7f), ((-9f * _e699) + (_e702 * 0.3f)));
let _e713 = noise_f((&param_240));
let _e716 = ((_e706 + (0.4f * _e713)) - 0.75f);
let _e717 = q_7[0u];
q_7 = vec2<f32>((_e717 + (0.018f * _e716)), (_e685 + (_e694 * (1f + (0.3f * _e716)))));
phi_7339_ = _e694;
}
let _e726 = phi_7339_;
if _e645 {
phi_7329_ = mix(0.9f, 2.6f, _e653);
} else {
phi_7329_ = 1f;
}
let _e729 = phi_7329_;
scGlare = _e729;
if _e645 {
if _e671 {
phi_7334_ = mix(0.42f, 1f, _e640);
} else {
phi_7334_ = 0.42f;
}
let _e732 = phi_7334_;
phi_7335_ = _e732;
} else {
phi_7335_ = 1f;
}
let _e734 = phi_7335_;
let _e735 = (*p_6);
let _e738 = q_7;
param_241 = _e738;
param_242 = _e734;
param_243 = select(_e735, vec2<f32>(0f, 0f), vec2(_e645));
let _e739 = scSide_f((&param_241), (&param_242), (&param_243));
let _e740 = (_e726 > 0f);
phi_7411_ = _e739;
if _e740 {
phi_7411_ = (_e739 * (1f - (0.3f * _e684)));
}
let _e745 = phi_7411_;
if _e645 {
let _e748 = given.uOwn[3i];
if (max(_e748, 0f) > 0f) {
let _e751 = scPx;
let _e754 = q_7;
param_244 = _e754;
param_245 = ((_e751 / _e642) * 0.4f);
let _e755 = scSharp_f((&param_244), (&param_245));
param_246 = _e755;
param_247 = _e745;
param_248 = 1f;
let _e756 = scOn_f((&param_246), (&param_247), (&param_248));
phi_7413_ = _e756;
} else {
let _e757 = scPx;
let _e762 = q_7;
param_249 = _e762;
param_250 = (((_e757 / _e642) * 0.4f) + (0.03f * _e640));
let _e763 = scSharp_f((&param_249), (&param_250));
phi_7413_ = (_e745 + (_e763 * (1f - (0.6f * _e640))));
}
let _e769 = phi_7413_;
param_251 = 1f;
param_252 = 0.62f;
param_253 = _e644;
let _e770 = scFall_f((&param_251), (&param_252), (&param_253));
let _e777 = scNear;
param_254 = 1f;
param_255 = (0.93f - (0.3f * _e777));
param_256 = _e644;
let _e780 = scFall_f((&param_254), (&param_255), (&param_256));
param_257 = 0.1f;
param_258 = -0.9f;
let _e783 = V[1u];
param_259 = _e783;
let _e784 = scFall_f((&param_257), (&param_258), (&param_259));
let _e787 = given.uCue;
let _e792 = V;
let _e793 = (_e792 - vec2<f32>(-0.32f, 0.5f));
let _e794 = dot(_e793, _e793);
phi_7414_ = (((_e769 * (1.13f * mix(1f, _e770, mix(0.55f, 1f, _e653)))) + ((((vec3<f32>(0.16f, 0.2f, 0.3f) * smoothstep(0.6f, 0.9f, _e644)) * _e780) * _e784) * (0.7f + (2.5f * _e787)))) + ((vec3<f32>(0.9f, 0.75f, 0.55f) * exp((_e794 * -90f))) * 0.45f));
} else {
let _e802 = (*p_6)[0u];
let _e804 = given.uTravel;
let _e806 = (_e802 + (_e804 * 0.02f));
let _e819 = ((0.08f + (0.05f * sin(((_e806 * 3.1f) + 1f)))) + (0.06f * sin(((_e806 * 7.3f) + (2f * sin((_e806 * 1.7f)))))));
let _e822 = given.uOwn[4i];
phi_7341_ = _e819;
if (_e822 != 0f) {
let _e825 = floor((_e806 * 9.090909f));
param_260 = (_e825 - (floor((_e825 / 512f)) * 512f));
let _e830 = hash11_f((&param_260));
phi_7341_ = mix(mix(_e819, (-0.05f + ((0.42f * _e830) * _e830)), max(_e822, 0f)), -0.6f, max(-(_e822), 0f));
}
let _e840 = phi_7341_;
let _e841 = (*p_6);
let _e843 = floor((_e806 * 9.090909f));
param_261 = (_e843 - (floor((_e843 / 512f)) * 512f));
let _e848 = hash11_f((&param_261));
let _e849 = max(_e822, 0f);
let _e850 = (_e849 > 0f);
phi_7349_ = vec3<f32>(0f, 0f, 0f);
if _e850 {
let _e853 = (*p_6)[1u];
let _e855 = vec2<f32>((_e806 * 27.247957f), (_e853 * 23.809525f));
f_4 = abs((fract(_e855) - vec2<f32>(0.5f, 0.5f)));
let _e859 = floor(_e855);
param_262 = (_e859 - (floor((_e859 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
let _e864 = hash21_f((&param_262));
let _e865 = scAmber;
let _e868 = given.uKind[1i];
let _e871 = given.uKind[2i];
param_263 = 0.5f;
param_264 = 0.15f;
let _e882 = f_4[0u];
param_265 = _e882;
let _e883 = scFall_f((&param_263), (&param_264), (&param_265));
param_266 = 0.5f;
param_267 = 0.15f;
let _e886 = f_4[1u];
param_268 = _e886;
let _e887 = scFall_f((&param_266), (&param_267), (&param_268));
let _e889 = (*p_6)[1u];
param_269 = 0f;
param_270 = -0.05f;
param_271 = (_e889 - _e840);
let _e891 = scFall_f((&param_269), (&param_270), (&param_271));
let _e894 = given.uLevel;
phi_7349_ = (((((((mix(_e865, mix(_e868, _e871, vec3(fract((_e864 * 7f)))), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e849) * step(0.5f, _e864)) * _e864) * _e883) * _e887) * _e891) * (0.08f + (0.3f * _e894)));
}
let _e899 = phi_7349_;
if _e740 {
let _e901 = q_7[1u];
(*p_6)[1u] = _e901;
}
let _e904 = (*p_6)[1u];
let _e905 = (_e904 + 0.1f);
let _e907 = (*p_6)[0u];
let _e909 = (*p_6)[1u];
param_272 = vec2<f32>((_e907 * 0.7f), (_e909 + 0.12f));
let _e912 = scSky_f((&param_272));
let _e914 = given.uSpace;
let _e922 = (0.09f * _e849);
let _e925 = (*p_6)[1u];
param_273 = (0.12f - _e922);
param_274 = (-0.12f + _e922);
param_275 = (_e925 - _e840);
let _e927 = scFall_f((&param_273), (&param_274), (&param_275));
let _e929 = mix(_e912, (vec3<f32>(0.01f, 0.01f, 0.02f) + ((vec3<f32>(0.1f, 0.045f, 0.018f) * mix(0.5f, 1.5f, _e914)) * exp(((_e905 * -6f) * (_e905 * 6f))))), vec3(_e927));
let _e932 = given.uOwn[3i];
let _e933 = max(_e932, 0f);
if (_e933 > 0f) {
let _e935 = (*p_6);
param_276 = _e935;
let _e936 = scSky_f((&param_276));
let _e939 = given.uKind[0i];
let _e942 = (*p_6);
param_277 = (_e942 * 3f);
let _e944 = noise_f((&param_277));
let _e948 = (0.11f * _e849);
let _e951 = (*p_6)[1u];
param_278 = (0.14f - _e948);
param_279 = (-0.14f + _e948);
param_280 = (_e951 - _e840);
let _e953 = scFall_f((&param_278), (&param_279), (&param_280));
phi_7351_ = mix(_e929, mix(_e936, ((vec3<f32>(0.4f, 0.4f, 0.4f) + (_e939 * 0.4f)) * (0.75f + (0.6f * _e944))), vec3((_e953 * (0.8f - ((0.35f * _e849) * fract((_e848 * 7.7f))))))), vec3(_e933));
} else {
phi_7352_ = _e929;
if _e850 {
let _e968 = (*p_6)[1u];
phi_7352_ = (_e929 * (1f - (((0.6f * _e849) * fract((_e848 * 7.7f))) * step(_e968, _e840))));
}
let _e974 = phi_7352_;
phi_7351_ = _e974;
}
let _e976 = phi_7351_;
let _e981 = max(-(_e683), 0f);
phi_7354_ = vec3<f32>(0.012f, 0.011f, 0.018f);
if (_e981 > 0f) {
let _e985 = (*p_6);
param_281 = (_e985 * vec2<f32>(3f, 9f));
let _e987 = noise_f((&param_281));
phi_7354_ = mix(vec3<f32>(0.012f, 0.011f, 0.018f), (mix(vec3<f32>(0.16f, 0.18f, 0.24f), vec3<f32>(1.3f, 1.3f, 1.3f), vec3(_e933)) * (0.8f + (0.3f * _e987))), vec3(_e981));
}
let _e994 = phi_7354_;
param_282 = -0.15f;
param_283 = -0.28f;
let _e995 = (*p_6)[1u];
param_284 = _e995;
let _e996 = scFall_f((&param_282), (&param_283), (&param_284));
let _e1005 = mix((_e976 + (_e899 * (1f - _e933))), _e994, vec3((((_e996 * 0.8f) * (1f - _e684)) * (1f - (_e933 * (1f - _e981))))));
phi_7359_ = _e1005;
if _e740 {
phi_7359_ = (_e1005 * (1f - ((0.35f * _e684) * (1f - (0.6f * _e933)))));
}
let _e1013 = phi_7359_;
param_285 = _e1013;
param_286 = _e745;
param_287 = 1f;
let _e1014 = scOn_f((&param_285), (&param_286), (&param_287));
(*p_6) = _e841;
phi_7414_ = (_e1014 * ((1f - (0.35f * _e638)) * mix(mix(0.6f, 0.3f, _e653), 1f, smoothstep(1f, (1.02f + (1.2f * ((_e646 / _e642) + (0.3f * _e648)))), _e644))));
}
let _e1025 = phi_7414_;
return _e1025;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var c_9: vec3<f32>;
var param_288: vec3<f32>;
var param_289: f32;
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var phi_7415_: f32;
var phi_7416_: f32;
var phi_7417_: i32;
var phi_7421_: vec3<f32>;
var phi_7420_: vec3<f32>;
var phi_7418_: f32;
let _e482 = given.uRes[1u];
scPx = (1f / _e482);
let _e485 = given.uCue;
scNear = ((4f * _e485) * (1f - _e485));
let _e490 = given.uLow;
scOpen = (1f + (0.3f * _e490));
scAmber = vec3<f32>(1f, 0.37f, 0.075f);
scRed = vec3<f32>(1f, 0.035f, 0.02f);
scPale = vec3<f32>(1f, 0.74f, 0.46f);
let _e494 = given.uVar;
let _e495 = (_e494 > 0.5f);
if _e495 {
let _e498 = given.uOwn[5i];
phi_7415_ = max(-(_e498), 0f);
} else {
phi_7415_ = 0f;
}
let _e502 = phi_7415_;
scSea = _e502;
let _e505 = given.uOwn[0i];
if (_e505 != 0f) {
if (_e505 > 0f) {
phi_7416_ = (1f + (0.9f * _e505));
} else {
phi_7416_ = (1f + (0.74f * _e505));
}
let _e513 = phi_7416_;
let _e514 = scOpen;
scOpen = (_e514 * _e513);
}
let _e517 = given.uEnergy;
scLit = (0.35f + (1.3f * _e517));
phi_7417_ = 0i;
loop {
let _e521 = phi_7417_;
if (_e521 < 5i) {
let _e525 = given.uKind[_e521];
param_288 = ((_e525 * _e525) * sqrt(max(_e525, vec3<f32>(0f, 0f, 0f))));
param_289 = 1.4f;
let _e530 = scRich_f((&param_288), (&param_289));
c_9 = _e530;
let _e532 = c_9[0u];
let _e534 = c_9[1u];
let _e536 = c_9[2u];
scCol[_e521] = (_e530 / vec3(max(max(_e532, max(_e534, _e536)), 0.05f)));
continue;
} else {
break;
}
continuing {
phi_7417_ = (_e521 + 1i);
}
}
let _e545 = scCol[3i];
let _e549 = scCol[3i][1u];
scCol[3i] = ((_e545 * vec3<f32>(0.5f, 0.82f, 0.85f)) + (vec3<f32>(0f, 0f, 0.22f) * _e549));
let _e554 = given.uOwn[3i];
if (_e554 != 0f) {
let _e557 = scAmber;
let _e559 = scCol[1i];
let _e560 = vec3(abs(_e554));
scAmber = mix(_e557, _e559, _e560);
let _e562 = scPale;
let _e563 = scCol[3i];
let _e564 = scCol[1i];
scPale = mix(_e562, mix(_e563, _e564, vec3<f32>(0.3f, 0.3f, 0.3f)), _e560);
let _e567 = scRed;
let _e569 = scCol[2i];
scRed = mix(_e567, _e569, _e560);
}
let _e572 = given.uDrone;
let _e574 = given.uPad;
let _e576 = given.uTexture;
let _e578 = given.uPhrase;
let _e580 = given.uKeys;
let _e582 = given.uMic;
scLv = vec4<f32>(_e572, _e574, _e576, max(_e578, max(_e580, _e582)));
phi_7421_ = vec3<f32>(0f, 0f, 0f);
if _e495 {
let _e586 = (*p_7);
param_290 = _e586;
let _e587 = scPane_f((&param_290));
phi_7421_ = _e587;
}
let _e589 = phi_7421_;
phi_7420_ = _e589;
if (_e494 <= 0.5f) {
let _e591 = (*p_7);
param_291 = _e591;
let _e592 = scAvenue_f((&param_291));
phi_7420_ = _e592;
}
let _e594 = phi_7420_;
let _e595 = max(_e554, 0f);
if (_e595 > 0f) {
phi_7418_ = mix(0.35f, 0.12f, _e595);
} else {
phi_7418_ = 0.35f;
}
let _e599 = phi_7418_;
let _e600 = (*p_7);
let _e601 = (*p_7);
param_292 = (_e594 * (1f - (_e599 * dot(_e600, _e601))));
let _e606 = screenOf_f((&param_292));
let _e610 = max(mix(vec3(dot(_e606, vec3<f32>(0.3f, 0.5f, 0.2f))), _e606, vec3<f32>(1.25f, 1.25f, 1.25f)), vec3<f32>(0f, 0f, 0f));
return mix(_e610, ((_e610 * _e610) * (vec3<f32>(3f, 3f, 3f) - (_e610 * 2f))), vec3<f32>(0.55f, 0.55f, 0.55f));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e474 = (*a_3);
let _e475 = cos(_e474);
let _e476 = (*a_3);
let _e477 = sin(_e476);
return mat2x2<f32>(vec2<f32>(_e475, -(_e477)), vec2<f32>(_e477, _e475));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_293: f32;
var phi_7422_: f32;
let _e477 = given.uStand[0u];
param_293 = _e477;
let _e478 = rot_f((&param_293));
let _e479 = (*p_8);
(*p_8) = (_e478 * _e479);
let _e483 = given.uBend[0u];
if (_e483 > 1.5f) {
let _e485 = (6.2831855f / _e483);
let _e486 = (*p_8);
let _e487 = length(_e486);
if (_e487 > 0.00001f) {
let _e490 = (*p_8)[1u];
let _e492 = (*p_8)[0u];
phi_7422_ = atan2(_e490, _e492);
} else {
phi_7422_ = 0f;
}
let _e495 = phi_7422_;
let _e502 = abs(((_e495 - (floor((_e495 / _e485)) * _e485)) - (3.1415927f / _e483)));
(*p_8) = (vec2<f32>(cos(_e502), sin(_e502)) * _e487);
}
let _e509 = given.uBend[1u];
let _e511 = (*p_8);
let _e512 = (*p_8);
let _e517 = (*p_8);
(*p_8) = (_e517 * max(0.2f, (1f + ((0.55f * _e509) * dot(_e511, _e512)))));
let _e521 = given.uBend[2u];
let _e524 = (*p_8)[1u];
let _e527 = given.uTime;
let _e531 = (*p_8)[1u];
let _e539 = (*p_8)[0u];
let _e544 = (*p_8)[0u];
let _e553 = (*p_8);
(*p_8) = (_e553 + (vec2<f32>((sin(((_e524 * 9f) + (_e527 * 0.53f))) + (0.6f * sin(((_e531 * 21f) - (_e527 * 0.71f))))), (sin(((_e539 * 8f) - (_e527 * 0.47f))) + (0.6f * sin(((_e544 * 19f) + (_e527 * 0.67f)))))) * (0.02f * _e521)));
let _e555 = (*p_8);
let _e558 = given.uStand[3u];
let _e562 = given.uStand;
return ((_e555 / vec2(_e558)) + _e562.yz);
}
fn main_1() {
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var param_298: vec3<f32>;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: vec2<f32>;
var phi_6819_: vec2<f32>;
var phi_6820_: vec3<f32>;
let _e482 = gl_FragCoord_1[0u];
let _e485 = given.uRes[1u];
let _e487 = gl_FragCoord_1[1u];
let _e489 = gl_FragCoord_1;
let _e494 = vec4<f32>(_e482, (_e485 - _e487), _e489.z, _e489.w).xy;
let _e496 = given.uRes;
let _e500 = ((_e494 - (_e496 * 0.5f)) / vec2(_e485));
let _e502 = given.uSize;
let _e505 = (_e500 / vec2((0.5f + _e502)));
let _e507 = given.uWorld;
let _e508 = (_e507 > 0.5f);
phi_6819_ = _e505;
if _e508 {
param_294 = _e505;
let _e509 = worldStand_f((&param_294));
phi_6819_ = _e509;
}
let _e511 = phi_6819_;
param_295 = _e511;
let _e512 = render_f((&param_295));
let _e513 = max(_e512, vec3<f32>(0f, 0f, 0f));
phi_6820_ = _e513;
if _e508 {
param_296 = _e513;
param_297 = _e500;
let _e514 = worldColour_f((&param_296), (&param_297));
phi_6820_ = _e514;
}
let _e516 = phi_6820_;
param_298 = _e516;
let _e518 = given.uHue;
param_299 = _e518;
let _e519 = hueShift_f((&param_298), (&param_299));
param_300 = _e519;
let _e520 = grade_f((&param_300));
let _e522 = given.uTime;
param_301 = (_e494 + vec2((fract(_e522) * 91.7f)));
let _e527 = hash21_f((&param_301));
let _e532 = clamp((_e520 + vec3(((_e527 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e532.x, _e532.y, _e532.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
