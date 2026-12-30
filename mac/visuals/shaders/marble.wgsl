const table_0: array<vec4<f32>, 5> = array<vec4<f32>, 5>(vec4<f32>(-0.4f, 0.46f, -0.56f, 0.062f), vec4<f32>(-0.52f, 0.26f, -0.6f, 0.026f), vec4<f32>(0.14f, -0.28f, -0.8f, 0.034f), vec4<f32>(0.46f, 0.06f, -0.72f, 0.022f), vec4<f32>(-0.18f, 0.72f, -0.4f, 0.03f));
const table_1: array<vec3<f32>, 9> = array<vec3<f32>, 9>(vec3<f32>(0.052f, 0.052f, 0.035f), vec3<f32>(0.157f, 0.158f, 0.106f), vec3<f32>(0.263f, 0.267f, 0.181f), vec3<f32>(0.368f, 0.381f, 0.264f), vec3<f32>(0.473f, 0.503f, 0.358f), vec3<f32>(0.578f, 0.64f, 0.473f), vec3<f32>(0.684f, 0.807f, 0.626f), vec3<f32>(0.789f, 1.042f, 0.861f), vec3<f32>(0.894f, 1.511f, 1.361f));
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
var<private> mrTw: f32;
var<private> mrTurn: f32;
var<private> mrAmt: array<f32, 5>;
var<private> mrPx: f32;
var<private> mrCol: array<vec3<f32>, 5>;
var<private> mrGain: f32;
var<private> mrF: mat3x3<f32>;
var<private> MR_L: vec3<f32>;
var<private> mrB: bool;
var<private> mrSky: vec3<f32>;
var<private> mrC: vec3<f32>;
var<private> mrLow: f32;
var<private> mrSet: array<vec4<f32>, 7>;
var<private> mrAlb: vec3<f32>;
var<private> mrSun: vec3<f32>;
var<private> mrIn: f32;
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
var phi_6300_: bool;
let _e478 = given.uCalm;
let _e479 = (_e478 <= 0f);
phi_6300_ = _e479;
if _e479 {
let _e481 = given.uPull;
phi_6300_ = (_e481 <= 0f);
}
let _e484 = phi_6300_;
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
var phi_6781_: f32;
var phi_6782_: vec3<f32>;
var phi_6783_: f32;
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
phi_6781_ = _e498;
if (_e501 > 0f) {
let _e503 = (*c_5);
(*c_5) = max((_e503 + vec3((_e501 * (1f - (2f * min(_e498, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e511 = (*c_5);
param_3 = _e511;
let _e512 = worldLight_f((&param_3));
phi_6781_ = _e512;
}
let _e514 = phi_6781_;
let _e516 = given.uToned;
if (_e516 > 0f) {
let _e518 = clamp(_e514, 0f, 1f);
if (_e518 < 0.5f) {
let _e522 = given.uTones[0i];
let _e525 = given.uTones[1i];
phi_6782_ = mix(_e522, _e525, vec3(smoothstep(0f, 0.5f, _e518)));
} else {
let _e531 = given.uTones[1i];
let _e534 = given.uTones[2i];
phi_6782_ = mix(_e531, _e534, vec3(smoothstep(0.5f, 1f, _e518)));
}
let _e539 = phi_6782_;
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
phi_6783_ = mix(1f, (1f - _e564), -(_e566));
} else {
phi_6783_ = mix(1f, _e564, _e566);
}
let _e573 = phi_6783_;
let _e574 = (*c_5);
let _e576 = given.uMist;
(*c_5) = mix(_e574, _e576.xyz, vec3(clamp((_e559 * mix(1f, (1.4f * _e573), abs(_e566))), 0f, 1f)));
}
let _e585 = (*c_5);
let _e587 = given.uEdge;
let _e588 = (*p_1);
return (_e585 * (1f - (_e587 * smoothstep(0.3f, 1.05f, length((_e588 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e474 = (*a);
let _e475 = cos(_e474);
let _e476 = (*a);
let _e477 = sin(_e476);
return mat2x2<f32>(vec2<f32>(_e475, -(_e477)), vec2<f32>(_e477, _e475));
}
fn mrRoom_f(r_1: ptr<function, vec3<f32>>, slide: ptr<function, f32>, soft: ptr<function, f32>) -> vec3<f32> {
var W: vec3<f32>;
var param_5: f32;
var q_1: vec2<f32>;
var e: vec2<f32>;
var phi_6509_: vec3<f32>;
var phi_6510_: vec3<f32>;
let _e481 = (*r_1)[1u];
let _e486 = (*r_1)[0u];
let _e489 = (mix(vec3<f32>(0.1f, 0.105f, 0.12f), vec3<f32>(0.62f, 0.64f, 0.68f), vec3(smoothstep(0.1f, 0.95f, _e481))) * (0.8f + (0.4f * _e486)));
let _e492 = given.uOwn[2i];
phi_6509_ = _e489;
if (_e492 > 0f) {
phi_6509_ = (_e489 * (1f - (0.95f * _e492)));
}
let _e498 = phi_6509_;
let _e501 = given.uOwn[7i];
phi_6510_ = _e498;
if (_e501 > 0f) {
let _e505 = given.uKind[0i];
phi_6510_ = (_e498 * mix(vec3<f32>(1f, 1f, 1f), (_e505 * 1.1f), vec3(_e501)));
}
let _e511 = phi_6510_;
W = vec3<f32>(0.6235122f, 0.74821466f, -0.22673172f);
let _e512 = (*slide);
param_5 = _e512;
let _e513 = rot_f((&param_5));
let _e514 = W;
let _e516 = (_e513 * _e514.xz);
W[0u] = _e516.x;
W[2u] = _e516.y;
let _e521 = W;
let _e523 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e521));
let _e525 = (*r_1);
let _e526 = dot(_e525, _e521);
let _e527 = (*r_1)[0u];
let _e529 = (*r_1)[1u];
let _e536 = (*r_1)[1u];
let _e539 = (*r_1)[1u];
let _e544 = given.uLevel;
let _e548 = (_e511 + ((((vec3<f32>(2.6f, 2.7f, 2.8f) * (1f - smoothstep(0.04f, 0.1f, abs(((_e527 + 0.78f) - (0.1f * _e529)))))) * smoothstep(0.1f, 0.3f, _e536)) * (1f - smoothstep(0.45f, 0.62f, _e539))) * (0.6f + (0.5f * _e544))));
if (_e526 < 0.2f) {
return _e548;
}
let _e550 = (*r_1);
let _e552 = (*r_1);
let _e556 = (vec2<f32>(dot(_e550, _e523), dot(_e552, cross(_e521, _e523))) / vec2(_e526));
q_1 = _e556;
let _e558 = given.uSpace;
let _e561 = (vec2<f32>(0.3f, 0.46f) * (0.85f + (0.3f * _e558)));
let _e562 = (*soft);
let _e565 = (*soft);
e = (vec2<f32>(1f, 1f) - smoothstep((_e561 - vec2(_e562)), (_e561 + vec2(_e565)), abs(_e556)));
let _e571 = (*soft);
let _e574 = q_1[0u];
let _e577 = (*soft);
let _e580 = q_1[1u];
let _e586 = e[0u];
let _e588 = e[1u];
let _e592 = q_1[1u];
let _e597 = given.uCue;
return (_e548 + (((vec3<f32>(13f, 13.4f, 14f) * ((_e586 * _e588) * (smoothstep(0.02f, (0.035f + _e571), abs(_e574)) * smoothstep(0.016f, (0.03f + _e577), abs((_e580 - 0.12f)))))) * (0.85f + (0.5f * _e592))) * (1f + (0.5f * _e597))));
}
fn mrBell_f(x: ptr<function, f32>) -> f32 {
let _e474 = (*x);
let _e476 = (*x);
return exp((-(_e474) * _e476));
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
var phi_516_: bool;
var phi_523_: bool;
var phi_530_: bool;
let _e475 = (*uv)[0u];
let _e476 = (_e475 < 0f);
phi_516_ = _e476;
if !(_e476) {
let _e478 = (*uv)[0u];
phi_516_ = (_e478 > 1f);
}
let _e481 = phi_516_;
phi_523_ = _e481;
if !(_e481) {
let _e484 = (*uv)[1u];
phi_523_ = (_e484 < 0f);
}
let _e487 = phi_523_;
phi_530_ = _e487;
if !(_e487) {
let _e490 = (*uv)[1u];
phi_530_ = (_e490 > 1f);
}
let _e493 = phi_530_;
if _e493 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e494 = (*uv);
let _e495 = textureSample(uMapT, uMapS, _e494);
return _e495;
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e474 = (*k);
(*k) = clamp(_e474, 0f, 4f);
let _e476 = (*k);
let _e478 = i32(floor(_e476));
let _e481 = given.uKind[_e478];
let _e486 = given.uKind[min((_e478 + 1i), 4i)];
let _e487 = (*k);
return mix(_e481, _e486, vec3(fract(_e487)));
}
fn hash31_f(p_2: ptr<function, vec3<f32>>) -> f32 {
let _e474 = (*p_2);
(*p_2) = fract((_e474 * 0.1031f));
let _e477 = (*p_2);
let _e478 = (*p_2);
let _e482 = (*p_2);
(*p_2) = (_e482 + vec3(dot(_e477, (_e478.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e486 = (*p_2)[0u];
let _e488 = (*p_2)[1u];
let _e491 = (*p_2)[2u];
return fract(((_e486 + _e488) * _e491));
}
fn noise_f(p_3: ptr<function, vec3<f32>>) -> f32 {
var f: vec3<f32>;
var param_6: vec3<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
let _e483 = (*p_3);
let _e484 = floor(_e483);
let _e485 = (*p_3);
let _e486 = fract(_e485);
f = ((_e486 * _e486) * (vec3<f32>(3f, 3f, 3f) - (_e486 * 2f)));
param_6 = _e484;
let _e491 = hash31_f((&param_6));
param_7 = (_e484 + vec3<f32>(1f, 0f, 0f));
let _e493 = hash31_f((&param_7));
let _e495 = f[0u];
param_8 = (_e484 + vec3<f32>(0f, 1f, 0f));
let _e498 = hash31_f((&param_8));
param_9 = (_e484 + vec3<f32>(1f, 1f, 0f));
let _e500 = hash31_f((&param_9));
let _e501 = f[0u];
let _e504 = f[1u];
param_10 = (_e484 + vec3<f32>(0f, 0f, 1f));
let _e507 = hash31_f((&param_10));
param_11 = (_e484 + vec3<f32>(1f, 0f, 1f));
let _e509 = hash31_f((&param_11));
let _e510 = f[0u];
param_12 = (_e484 + vec3<f32>(0f, 1f, 1f));
let _e513 = hash31_f((&param_12));
param_13 = (_e484 + vec3<f32>(1f, 1f, 1f));
let _e515 = hash31_f((&param_13));
let _e516 = f[0u];
let _e518 = f[1u];
let _e521 = f[2u];
return mix(mix(mix(_e491, _e493, _e495), mix(_e498, _e500, _e501), _e504), mix(mix(_e507, _e509, _e510), mix(_e513, _e515, _e516), _e518), _e521);
}
fn fbm_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var param_14: vec3<f32>;
var phi_6476_: f32;
var phi_6475_: f32;
var phi_6474_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6476_ = 0.5f;
phi_6475_ = 0f;
phi_6474_ = 0i;
loop {
let _e476 = phi_6476_;
let _e478 = phi_6475_;
let _e480 = phi_6474_;
local = _e478;
if (_e480 < 4i) {
let _e482 = (*p_4);
param_14 = _e482;
let _e483 = noise_f((&param_14));
let _e486 = (*p_4);
(*p_4) = ((_e486 * 2.03f) + vec3<f32>(3.7f, 3.7f, 3.7f));
local_1 = (_e476 * 0.5f);
local_2 = (_e478 + (_e476 * _e483));
continue;
} else {
break;
}
continuing {
let _e495 = local_1;
phi_6476_ = _e495;
let _e498 = local_2;
phi_6475_ = _e498;
phi_6474_ = (_e480 + 1i);
}
}
let _e492 = local;
return _e492;
}
fn mrHollow_f(behind: ptr<function, vec3<f32>>, e_1: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, fr: ptr<function, f32>) -> vec3<f32> {
var param_15: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: f32;
var param_19: f32;
var flip: vec3<f32>;
var pm: vec4<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: vec3<f32>;
var param_24: f32;
var param_25: f32;
let _e491 = (*rd);
let _e492 = (*n);
let _e496 = (1f - clamp(-(dot(_e491, _e492)), 0f, 1f));
let _e497 = (*e_1);
let _e500 = given.uTime;
let _e502 = mrTurn;
param_15 = ((_e497 * 1.7f) + vec3<f32>(0f, (_e500 * 0.03f), _e502));
let _e505 = fbm_f((&param_15));
let _e508 = (*e_1)[1u];
let _e511 = (((_e505 * 4f) + (_e508 * 2f)) + 20f);
let _e515 = (_e511 - (floor((_e511 / 1f)) * 1f));
param_16 = ((_e515 * 3f) * (1f - smoothstep(0.75f, 1f, _e515)));
let _e520 = kindColour_f((&param_16));
let _e521 = (*rd);
let _e522 = (*n);
let _e525 = given.uDrone;
param_17 = reflect(_e521, _e522);
param_18 = ((0.5f * _e525) - 0.2f);
param_19 = 0.02f;
let _e528 = mrRoom_f((&param_17), (&param_18), (&param_19));
let _e529 = (*rd);
let _e530 = (*n);
let _e531 = reflect(_e529, _e530);
flip = _e531;
let _e533 = -(_e531.xy);
flip[0u] = _e533.x;
flip[1u] = _e533.y;
let _e539 = (*e_1)[0u];
let _e542 = (*e_1)[1u];
param_20 = vec2<f32>((0.5f + (0.49f * _e539)), (0.5f - (0.49f * _e542)));
let _e546 = piece_f((&param_20));
pm = _e546;
let _e547 = (*behind);
let _e553 = pm[3u];
let _e555 = mrGain;
let _e559 = _e546.xyz;
let _e562 = mrGain;
let _e570 = given.uLevel;
let _e572 = mrGain;
let _e574 = (*e_1)[0u];
param_21 = (0.5f + (0.5f * _e574));
let _e577 = band_f((&param_21));
let _e586 = given.uKind[4i];
let _e590 = given.uHits;
let _e592 = (*n);
param_22 = ((length((_e592 + vec3<f32>(0.2f, -0.4f, 0.8f))) - (2f * (1f - _e590))) * 4f);
let _e599 = mrBell_f((&param_22));
let _e602 = (*fr);
let _e607 = flip;
param_23 = _e607;
param_24 = 0f;
param_25 = 0.1f;
let _e608 = mrRoom_f((&param_23), (&param_24), (&param_25));
return (((((((_e547 * (1f - ((0.75f * _e496) * _e496))) * (1f - ((0.3f * _e553) * _e555))) + (((_e559 * _e559) * 0.8f) * _e562)) + ((_e520 * _e520) * ((0.06f + ((1.1f * _e496) * _e496)) + ((((3.6f * _e570) * _e572) + (1.2f * _e577)) * _e496)))) + ((((_e586 * 0.7f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e590) * _e599)) + (_e528 * (0.05f + (0.35f * _e602)))) + (_e608 * 0.025f));
}
fn mrStone_f(e_2: ptr<function, vec3<f32>>, loud: ptr<function, f32>) -> vec3<f32> {
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: f32;
let _e478 = (*e_2);
param_26 = ((_e478 * 2.3f) + vec3<f32>(0f, 0f, 4f));
let _e481 = fbm_f((&param_26));
let _e483 = (*e_2)[2u];
let _e487 = mrTw;
let _e488 = (*e_2)[2u];
let _e493 = ((((_e483 * 4.6f) + (1.7f * _e481)) + (0.35f * sin((_e487 * _e488)))) + 8f);
let _e494 = fract(_e493);
let _e495 = floor(_e493);
let _e500 = i32((_e495 - (floor((_e495 / 5f)) * 5f)));
let _e501 = (_e500 + 1i);
let _e508 = (_e501 - (i32(floor((f32(_e501) / f32(5i)))) * 5i));
let _e509 = smoothstep(0.55f, 1f, _e494);
let _e511 = mrAmt[_e500];
let _e513 = mrAmt[_e508];
(*loud) = mix(_e511, _e513, _e509);
let _e516 = mrCol[_e500];
let _e518 = mrCol[_e508];
let _e523 = (*e_2);
let _e525 = (_e523.xy * 3f);
param_27 = vec3<f32>(_e525.x, _e525.y, (_e493 * 9f));
let _e530 = noise_f((&param_27));
let _e533 = (*loud);
let _e536 = (mix(_e516, _e518, vec3(_e509)) * (((0.5f + (0.35f * _e481)) + (0.35f * _e530)) + (0.25f * _e533)));
param_28 = ((_e494 - 0.5f) * 25f);
let _e543 = mrBell_f((&param_28));
return (mix((_e536 * _e536), vec3(dot(_e536, vec3<f32>(0.4f, 0.4f, 0.4f))), vec3<f32>(0.25f, 0.25f, 0.25f)) + vec3(((0.35f * _e543) * _e481)));
}
fn mrIs_f(w: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
let _e475 = (*w);
let _e477 = (*w);
let _e478 = (*x_2);
return (1f - smoothstep(-(_e475), _e477, _e478));
}
fn mrBubble_f(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, s: ptr<function, vec4<f32>>, hit: ptr<function, f32>, c_6: ptr<function, vec3<f32>>) {
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
let _e482 = (*s);
let _e484 = (*o);
let _e485 = (_e482.xyz - _e484);
let _e486 = (*d);
let _e487 = dot(_e485, _e486);
let _e488 = (*d);
let _e493 = (*s)[3u];
let _e494 = (length((_e485 - (_e488 * _e487))) / _e493);
let _e495 = mrPx;
let _e496 = (*s)[3u];
if (_e487 < 0f) {
return;
}
let _e501 = given.uKind[4i];
let _e504 = (*hit);
let _e506 = mrGain;
let _e513 = (*c_6);
(*c_6) = (_e513 + ((((((_e501 * 0.7f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * _e504) * _e506) * 1.1f) * exp((_e494 * -0.55f))));
if (_e494 > 1.2f) {
return;
}
let _e516 = (*d);
let _e519 = (*s)[3u];
let _e521 = (((_e516 * _e487) - _e485) / vec3(_e519));
let _e525 = (smoothstep(0.45f, 0.82f, _e494) * (1f - smoothstep(0.9f, 1.06f, _e494)));
param_29 = (length((_e521 - vec3<f32>(0.34f, 0.42f, 0f))) * 4.166667f);
let _e529 = mrBell_f((&param_29));
param_30 = (length((_e521 + vec3<f32>(0.36f, 0.42f, 0f))) * 3.3333333f);
let _e533 = mrBell_f((&param_30));
let _e536 = (*c_6);
let _e547 = (*hit);
let _e548 = mrGain;
let _e558 = (*c_6);
param_31 = (_e495 / _e496);
param_32 = (_e494 - 1f);
let _e560 = mrIs_f((&param_31), (&param_32));
(*c_6) = mix(_e558, ((((_e536 * (1f - (0.72f * _e525))) + vec3(((_e529 + (0.5f * _e533)) * 0.9f))) + vec3((0.12f * (1f - _e525)))) + ((((_e501 * 0.5f) + vec3<f32>(0.6f, 0.6f, 0.6f)) * ((_e547 * _e548) * 2f)) * (1f - (0.6f * _e525)))), vec3(_e560));
return;
}
fn mrRoll_f(v: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_33: f32;
let _e476 = mrC[0u];
param_33 = -(_e476);
let _e478 = rot_f((&param_33));
let _e479 = (*v);
let _e481 = (_e478 * _e479.xy);
(*v)[0u] = _e481.x;
(*v)[1u] = _e481.y;
let _e486 = (*v);
return _e486;
}
fn mrPaper_f(q_2: ptr<function, vec3<f32>>, extra: ptr<function, vec3<f32>>) -> vec3<f32> {
var a_1: vec2<f32>;
var param_34: f32;
var e_3: vec2<f32>;
var param_35: f32;
var b: vec4<f32>;
var phi_2163_: bool;
var phi_6526_: f32;
var phi_6516_: vec3<f32>;
var phi_6515_: vec3<f32>;
var phi_6522_: f32;
var phi_6519_: f32;
var phi_6517_: i32;
var phi_6529_: vec3<f32>;
var phi_6521_: f32;
var phi_6518_: f32;
var phi_6528_: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
param_34 = -0.52f;
let _e480 = rot_f((&param_34));
let _e481 = (*q_2);
let _e483 = mrB;
let _e487 = (_e480 * (_e481.xz - vec2<f32>(0.2f, select(0.2f, -1.4f, _e483))));
a_1 = _e487;
let _e489 = given.uSpace;
let _e491 = vec2((_e489 - 0.5f));
e_3 = (vec2<f32>(1f, 1f) - smoothstep((_e491 + vec2<f32>(4.1f, 2.8f)), (_e491 + vec2<f32>(5.1f, 3.8f)), abs((_e487 + vec2<f32>(0.6f, 1f)))));
let _e500 = e_3[0u];
let _e502 = e_3[1u];
let _e505 = a_1[1u];
param_35 = ((_e505 + 3f) * 5f);
let _e508 = mrBell_f((&param_35));
let _e511 = ((_e500 * _e502) * (1f - (0.6f * _e508)));
let _e514 = given.uOwn[1i];
let _e515 = (_e514 != 0f);
phi_2163_ = _e515;
if !(_e515) {
let _e519 = given.uOwn[2i];
phi_2163_ = (_e519 != 0f);
}
let _e522 = phi_2163_;
phi_6526_ = _e511;
if _e522 {
let _e526 = given.uOwn[2i];
phi_6526_ = mix(_e511, 1f, (max(abs(_e514), max(-(_e526), 0f)) * 0.8f));
}
let _e533 = phi_6526_;
let _e534 = mrSky;
let _e536 = (*q_2)[0u];
let _e540 = (*q_2);
let _e541 = mrC;
let _e542 = (_e540 - _e541);
let _e543 = MR_L;
let _e544 = mrB;
phi_6516_ = _e543;
phi_6515_ = _e542;
if _e544 {
phi_6516_ = normalize((_e543 * vec3<f32>(1f, 1.3513514f, 1f)));
phi_6515_ = (_e542 * vec3<f32>(1f, 1.3513514f, 1f));
}
let _e549 = phi_6516_;
let _e551 = phi_6515_;
let _e553 = -(dot(_e551, _e549));
let _e561 = given.uTone;
let _e562 = mix(1.6f, 0.5f, _e561);
let _e563 = ((0.06f + (0.09f * max(_e553, 0f))) * _e562);
let _e568 = mix(1f, smoothstep((1f - _e563), (1f + _e563), length((_e551 + (_e549 * _e553)))), smoothstep(-0.6f, 0.2f, _e553));
let _e571 = (0.75f / pow(dot(_e551, _e551), 1.5f));
let _e574 = given.uOwn[0i];
let _e576 = mrLow;
phi_6521_ = _e571;
phi_6518_ = _e568;
if ((_e574 != 0f) && (_e576 < 0.5f)) {
phi_6522_ = _e571;
phi_6519_ = _e568;
phi_6517_ = 0i;
loop {
let _e580 = phi_6522_;
let _e582 = phi_6519_;
let _e584 = phi_6517_;
local_5 = _e580;
local_6 = _e582;
if (_e584 < 7i) {
let _e587 = mrSet[_e584];
b = _e587;
let _e588 = (*q_2);
let _e590 = b[0u];
let _e592 = b[1u];
let _e596 = b[2u];
let _e599 = mrB;
let _e602 = (((_e588 - vec3<f32>(_e590, 0f, _e592)) / vec3(_e596)) - vec3<f32>(0f, select(1f, 0.3f, _e599), 0f));
let _e603 = mrB;
phi_6529_ = _e602;
if _e603 {
phi_6529_ = (_e602 * vec3<f32>(1f, 1.3513514f, 1f));
}
let _e606 = phi_6529_;
let _e608 = -(dot(_e606, _e549));
let _e615 = ((0.06f + (0.09f * max(_e608, 0f))) * _e562);
local_3 = max(_e580, (0.75f / pow(max(dot(_e606, _e606), 0.8f), 1.5f)));
local_4 = (_e582 * mix(1f, smoothstep((1f - _e615), (1f + _e615), length((_e606 + (_e549 * _e608)))), smoothstep(-0.6f, 0.2f, _e608)));
continue;
} else {
break;
}
continuing {
let _e663 = local_3;
phi_6522_ = _e663;
let _e666 = local_4;
phi_6519_ = _e666;
phi_6517_ = (_e584 + 1i);
}
}
let _e671 = local_5;
phi_6521_ = _e671;
let _e674 = local_6;
phi_6518_ = _e674;
}
let _e629 = phi_6521_;
let _e631 = phi_6518_;
let _e634 = given.uOwn[6i];
phi_6528_ = _e631;
if (_e634 < 0f) {
phi_6528_ = mix(_e631, 1f, (-0.8f * _e634));
}
let _e639 = phi_6528_;
let _e640 = mrAlb;
let _e645 = mrSun;
let _e647 = (*extra);
return (_e640 * ((((_e534 * (0.85f + (0.05f * _e536))) * (1f - min(_e629, 1f))) * 0.72f) + ((_e645 * _e533) * ((vec3(_e639) + _e647) + vec3((0.1f * (1f - _e639)))))));
}
fn mrOut_f(q_3: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_36: vec3<f32>;
var param_37: vec3<f32>;
var param_38: vec3<f32>;
var param_39: f32;
var param_40: f32;
var phi_6588_: f32;
let _e480 = (*q_3);
let _e481 = (*d_1);
let _e483 = (*q_3)[1u];
let _e485 = (*d_1)[1u];
let _e489 = (_e480 - (_e481 * (_e483 / min(_e485, -0.001f))));
param_36 = _e489;
param_37 = vec3<f32>(0f, 0f, 0f);
let _e490 = mrPaper_f((&param_36), (&param_37));
let _e491 = (*d_1);
param_38 = _e491;
param_39 = 0f;
param_40 = 0.1f;
let _e492 = mrRoom_f((&param_38), (&param_39), (&param_40));
let _e493 = (*d_1)[1u];
if (_e493 > -0.001f) {
phi_6588_ = 1f;
} else {
phi_6588_ = smoothstep(7f, 14f, length(_e489.xz));
}
let _e499 = phi_6588_;
return mix(_e490, _e492, vec3(_e499));
}
fn mrRibbon_f(q_4: ptr<function, vec3<f32>>, d_2: ptr<function, vec3<f32>>, c_7: ptr<function, f32>, s_1: ptr<function, f32>, col: ptr<function, vec3<f32>>, thr: ptr<function, vec3<f32>>) {
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var pm_1: vec4<f32>;
var param_51: vec2<f32>;
var param_52: f32;
var phi_6492_: f32;
var phi_6478_: f32;
var phi_6477_: i32;
var phi_813_: bool;
var phi_6481_: f32;
var phi_6485_: f32;
var phi_6486_: f32;
var phi_6487_: f32;
var phi_6488_: f32;
var phi_6500_: f32;
let _e493 = (*q_4)[1u];
let _e495 = (*q_4)[0u];
let _e498 = mrTw;
let _e500 = (*q_4)[2u];
let _e503 = mrTurn;
let _e504 = ((atan2(_e493, (_e495 + 0.000001f)) - (_e498 * _e500)) + _e503);
let _e506 = (_e504 * 0.7957747f);
let _e508 = (floor(_e506) + 0.5f);
let _e513 = floor((_e508 - (floor((_e508 / 5f)) * 5f)));
let _e520 = given.uOwn[5i];
phi_6492_ = _e513;
phi_6478_ = (fract(_e506) - 0.5f);
phi_6477_ = min(i32(_e513), 4i);
if (_e520 < 0f) {
let _e522 = (*q_4);
let _e524 = mrTurn;
let _e526 = ((_e522 * 2.6f) + vec3<f32>(0f, 0f, _e524));
param_41 = _e526;
let _e527 = noise_f((&param_41));
param_42 = (_e526 * 2.7f);
let _e530 = noise_f((&param_42));
let _e535 = (_e506 - (_e520 * (((2.2f * _e527) + (0.8f * _e530)) - 1.5f)));
let _e537 = (floor(_e535) + 0.5f);
let _e542 = floor((_e537 - (floor((_e537 / 5f)) * 5f)));
phi_6492_ = _e542;
phi_6478_ = (fract(_e535) - 0.5f);
phi_6477_ = min(i32(_e542), 4i);
}
let _e548 = phi_6492_;
let _e550 = phi_6478_;
let _e552 = phi_6477_;
let _e553 = (*q_4)[2u];
let _e554 = (*q_4)[2u];
let _e558 = sqrt(max((1f - (_e553 * _e554)), 0.0001f));
let _e560 = mrAmt[_e552];
let _e563 = (*s_1);
let _e565 = (*s_1);
let _e571 = (((0.2f + (0.2f * _e560)) * (1f - ((0.45f * _e563) * _e565))) * (0.75f + (0.25f * _e558)));
let _e572 = (*q_4);
let _e574 = (*q_4)[2u];
let _e575 = (*c_7);
let _e577 = (*c_7);
let _e582 = normalize(vec3<f32>(_e572.x, _e572.y, ((_e574 * _e575) * _e577)));
let _e583 = (*d_2);
let _e585 = abs(dot(_e582, _e583));
let _e586 = mrPx;
let _e588 = (*c_7);
let _e596 = (((((5f * _e586) / (((6.2831855f * _e588) * _e558) + 0.001f)) * 1.2f) / (0.2f + _e585)) + 0.012f);
param_43 = _e596;
param_44 = (abs(_e550) - _e571);
let _e599 = mrIs_f((&param_43), (&param_44));
let _e601 = (_e599 * smoothstep(0.02f, 0.16f, _e585));
let _e602 = (_e601 > 0f);
phi_813_ = _e602;
if _e602 {
phi_813_ = (_e520 > 0f);
}
let _e605 = phi_813_;
phi_6481_ = _e601;
if _e605 {
let _e606 = (8f * _e596);
param_45 = (0.06f + _e606);
param_46 = (abs((fract((_e550 * 8f)) - 0.5f)) - 0.1f);
let _e613 = mrIs_f((&param_45), (&param_46));
phi_6481_ = (_e601 * mix(1f, (_e613 / (1f + _e606)), _e520));
}
let _e619 = phi_6481_;
if (_e619 <= 0f) {
return;
}
let _e621 = (_e550 / _e571);
if (_e552 == 0i) {
param_47 = (_e621 * 4.166667f);
let _e624 = mrBell_f((&param_47));
phi_6488_ = _e624;
} else {
if (_e552 == 1i) {
param_48 = ((abs(_e621) - 0.8f) * 6.25f);
let _e629 = mrBell_f((&param_48));
phi_6487_ = _e629;
} else {
if (_e552 == 2i) {
phi_6486_ = (0.5f + (0.5f * cos((_e621 * 9.4f))));
} else {
if (_e552 == 3i) {
param_49 = ((_e621 - 0.45f) * 4.5454545f);
let _e638 = mrBell_f((&param_49));
phi_6485_ = _e638;
} else {
param_50 = ((abs(_e621) - 0.4f) * 5f);
let _e642 = mrBell_f((&param_50));
phi_6485_ = _e642;
}
let _e644 = phi_6485_;
phi_6486_ = _e644;
}
let _e646 = phi_6486_;
phi_6487_ = _e646;
}
let _e648 = phi_6487_;
phi_6488_ = _e648;
}
let _e650 = phi_6488_;
let _e651 = (*q_4)[2u];
param_51 = vec2<f32>((0.5f + (0.48f * _e651)), ((_e548 + 0.5f) * 0.2f));
let _e657 = piece_f((&param_51));
pm_1 = _e657;
let _e659 = mrCol[_e552];
let _e662 = pm_1[0u];
let _e664 = pm_1[1u];
let _e667 = pm_1[2u];
let _e674 = pm_1[3u];
let _e679 = mix(_e659, clamp((_e657.xyz / vec3(max(max(max(_e662, _e664), _e667), 0.05f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3((0.25f * clamp((_e674 * 1.5f), 0f, 1f))));
let _e682 = pm_1[3u];
let _e684 = mrGain;
let _e694 = (*q_4)[2u];
let _e696 = given.uLoop;
param_52 = ((_e694 - ((3.2f * _e696) - 1.6f)) * 3.5714285f);
let _e701 = mrBell_f((&param_52));
let _e702 = (*q_4);
let _e703 = mrF;
let _e705 = MR_L;
let _e708 = (0.5f - (0.5f * dot((_e702 * _e703), _e705)));
let _e709 = mrF;
let _e711 = MR_L;
let _e728 = mrGain;
if (_e552 == 4i) {
let _e733 = given.uHits;
phi_6500_ = (0.7f * _e733);
} else {
phi_6500_ = 0f;
}
let _e736 = phi_6500_;
let _e743 = ((_e619 * mix(0.3f, 0.62f, _e650)) * (0.75f + (0.3f * _e560)));
let _e745 = given.uKeys;
let _e746 = (*q_4)[2u];
let _e751 = given.uTime;
let _e761 = (*thr);
let _e767 = (*col);
(*col) = (_e767 + ((_e761 * _e743) * (((mix(_e679, vec3<f32>(0.95f, 0.94f, 0.9f), vec3((_e650 * (0.65f - (0.25f * _e560))))) * ((0.34f + (0.5f * abs(dot((_e582 * _e709), _e711)))) + (((1.1f * _e708) * _e708) * _e708))) * ((1f + (((0.7f * _e701) * _e560) * _e728)) + _e736)) + vec3((((_e745 * pow((0.5f + (0.499f * sin((((_e746 * 9f) + (_e548 * 2.1f)) + (_e751 * 0.7f))))), 6f)) * (0.2f + _e650)) * 2f)))));
let _e773 = (*thr);
(*thr) = (_e773 * (mix(vec3<f32>(1f, 1f, 1f), exp((((_e679 - vec3<f32>(1f, 1f, 1f)) * 1.15f) * (((0.55f + (0.9f * _e560)) + ((0.5f * _e682) * _e684)) / max(_e585, 0.4f)))), vec3(_e619)) * (1f - _e743)));
return;
}
fn mrThread_f(q_5: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, c_8: ptr<function, f32>, net: ptr<function, bool>, col_1: ptr<function, vec3<f32>>, thr_1: ptr<function, vec3<f32>>) {
var e_4: vec2<f32>;
var param_53: f32;
var param_54: f32;
var phi_6508_: f32;
var phi_6507_: f32;
let _e483 = (*q_5)[1u];
let _e485 = (*q_5)[0u];
let _e488 = (atan2(_e483, (_e485 + 0.000001f)) * 0.15915494f);
let _e490 = (*q_5)[2u];
let _e491 = (*q_5)[2u];
let _e496 = (*q_5);
let _e498 = (*q_5)[2u];
let _e499 = (*c_8);
let _e501 = (*c_8);
let _e506 = normalize(vec3<f32>(_e496.x, _e496.y, ((_e498 * _e499) * _e501)));
let _e507 = (*d_3);
let _e510 = (*c_8);
let _e514 = mrPx;
let _e518 = (((_e514 * 1.2f) / (((6.2831855f * _e510) * sqrt(max((1f - (_e490 * _e491)), 0.0001f))) + 0.001f)) / (0.2f + abs(dot(_e506, _e507))));
let _e519 = (*q_5);
let _e520 = mrF;
let _e522 = MR_L;
let _e525 = (0.5f - (0.5f * dot((_e519 * _e520), _e522)));
let _e526 = mrF;
let _e528 = MR_L;
let _e535 = ((0.5f + (0.35f * abs(dot((_e506 * _e526), _e528)))) + ((0.9f * _e525) * _e525));
let _e536 = (*net);
if _e536 {
let _e537 = (*q_5)[2u];
let _e540 = (*q_5)[2u];
let _e545 = mrTurn;
let _e553 = (12f * _e518);
e_4 = (vec2<f32>(1f, 1f) - smoothstep(vec2((-0.04f - _e553)), vec2((_e553 + 0.04f)), (abs((fract(((vec2<f32>((_e488 - (0.42f * _e537)), (_e488 + (0.42f * _e540))) * 12f) + (((vec2<f32>(1f, -0.5f) * _e545) * 12f) * vec2<f32>(0.15915494f, 0.15915494f)))) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.1f, 0.1f))));
let _e562 = e_4[0u];
let _e564 = e_4[1u];
let _e569 = given.uMic;
let _e571 = mrGain;
phi_6508_ = (_e535 * (1f + ((0.8f * _e569) * _e571)));
phi_6507_ = ((max(_e562, _e564) * 0.85f) + 0.12f);
} else {
let _e575 = mrTurn;
let _e576 = mrTw;
let _e577 = (*q_5)[2u];
let _e582 = ((_e488 + ((_e575 - (_e576 * _e577)) * 0.15915494f)) * 16f);
let _e584 = (floor(_e582) + 0.5f);
let _e593 = given.uBands[min(i32((_e584 - (floor((_e584 / 16f)) * 16f))), 15i)];
param_53 = ((16f * _e518) + 0.02f);
param_54 = ((abs((fract(_e582) - 0.5f)) - 0.02f) - (0.035f * _e593));
let _e602 = mrIs_f((&param_53), (&param_54));
phi_6508_ = _e535;
phi_6507_ = (_e602 * (0.15f + (0.7f * clamp((_e593 * 1.3f), 0f, 1f))));
}
let _e609 = phi_6508_;
let _e611 = phi_6507_;
let _e612 = (*thr_1);
let _e616 = (*col_1);
(*col_1) = (_e616 + (((_e612 * _e611) * vec3<f32>(0.95f, 0.95f, 0.92f)) * _e609));
let _e619 = (*thr_1);
(*thr_1) = (_e619 * (1f - _e611));
return;
}
fn mrSpindle_f(o_1: ptr<function, vec3<f32>>, d_4: ptr<function, vec3<f32>>, c_9: ptr<function, f32>) -> vec2<f32> {
let _e476 = (*c_9);
let _e477 = vec3<f32>(1f, 1f, _e476);
let _e478 = (*o_1);
(*o_1) = (_e478 * _e477);
let _e480 = (*d_4);
(*d_4) = (_e480 * _e477);
let _e482 = (*d_4);
let _e483 = (*d_4);
let _e484 = dot(_e482, _e483);
let _e485 = (*o_1);
let _e486 = (*d_4);
let _e487 = dot(_e485, _e486);
let _e489 = (*o_1);
let _e490 = (*o_1);
let _e492 = (*c_9);
let _e493 = (*c_9);
let _e497 = ((_e487 * _e487) - (_e484 * (dot(_e489, _e490) - (_e492 * _e493))));
if (_e497 < 0f) {
return vec2<f32>(-1f, -1f);
}
let _e499 = sqrt(_e497);
let _e500 = -(_e487);
return (vec2<f32>((_e500 - _e499), (_e500 + _e499)) / vec2(_e484));
}
fn mrGlass_f(o_2: ptr<function, vec3<f32>>, d_5: ptr<function, vec3<f32>>, col_2: ptr<function, vec3<f32>>, thr_2: ptr<function, vec3<f32>>) {
var h0_: vec2<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: f32;
var h1_: vec2<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: f32;
var h2_: vec2<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var h3_: vec2<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: f32;
var h4_: vec2<f32>;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: bool;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec3<f32>;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec3<f32>;
var param_96: f32;
var param_97: bool;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: bool;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: vec3<f32>;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec3<f32>;
(*col_2) = vec3<f32>(0f, 0f, 0f);
(*thr_2) = vec3<f32>(1f, 1f, 1f);
let _e545 = (*o_2);
param_55 = _e545;
let _e546 = (*d_5);
param_56 = _e546;
param_57 = 0.66f;
let _e547 = mrSpindle_f((&param_55), (&param_56), (&param_57));
h0_ = _e547;
let _e548 = (*o_2);
param_58 = _e548;
let _e549 = (*d_5);
param_59 = _e549;
param_60 = 0.57f;
let _e550 = mrSpindle_f((&param_58), (&param_59), (&param_60));
h1_ = _e550;
let _e551 = (*o_2);
param_61 = _e551;
let _e552 = (*d_5);
param_62 = _e552;
param_63 = 0.51f;
let _e553 = mrSpindle_f((&param_61), (&param_62), (&param_63));
h2_ = _e553;
let _e554 = (*o_2);
param_64 = _e554;
let _e555 = (*d_5);
param_65 = _e555;
param_66 = 0.45f;
let _e556 = mrSpindle_f((&param_64), (&param_65), (&param_66));
h3_ = _e556;
let _e557 = (*o_2);
param_67 = _e557;
let _e558 = (*d_5);
param_68 = _e558;
param_69 = 0.23f;
let _e559 = mrSpindle_f((&param_67), (&param_68), (&param_69));
h4_ = _e559;
let _e561 = h0_[0u];
if (_e561 > 0f) {
let _e563 = (*o_2);
let _e564 = (*d_5);
let _e565 = h0_[0u];
param_70 = (_e563 + (_e564 * _e565));
let _e568 = (*d_5);
param_71 = _e568;
param_72 = 0.66f;
param_73 = false;
let _e569 = (*col_2);
param_74 = _e569;
let _e570 = (*thr_2);
param_75 = _e570;
mrThread_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e571 = param_74;
(*col_2) = _e571;
let _e572 = param_75;
(*thr_2) = _e572;
}
let _e574 = h1_[0u];
if (_e574 > 0f) {
let _e576 = (*o_2);
let _e577 = (*d_5);
let _e578 = h1_[0u];
param_76 = (_e576 + (_e577 * _e578));
let _e581 = (*d_5);
param_77 = _e581;
param_78 = 0.57f;
param_79 = 1f;
let _e582 = (*col_2);
param_80 = _e582;
let _e583 = (*thr_2);
param_81 = _e583;
mrRibbon_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
let _e584 = param_80;
(*col_2) = _e584;
let _e585 = param_81;
(*thr_2) = _e585;
}
let _e587 = h2_[0u];
if (_e587 > 0f) {
let _e589 = (*o_2);
let _e590 = (*d_5);
let _e591 = h2_[0u];
param_82 = (_e589 + (_e590 * _e591));
let _e594 = (*d_5);
param_83 = _e594;
param_84 = 0.51f;
param_85 = 0f;
let _e595 = (*col_2);
param_86 = _e595;
let _e596 = (*thr_2);
param_87 = _e596;
mrRibbon_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
let _e597 = param_86;
(*col_2) = _e597;
let _e598 = param_87;
(*thr_2) = _e598;
}
let _e600 = h3_[0u];
if (_e600 > 0f) {
let _e602 = (*o_2);
let _e603 = (*d_5);
let _e604 = h3_[0u];
param_88 = (_e602 + (_e603 * _e604));
let _e607 = (*d_5);
param_89 = _e607;
param_90 = 0.45f;
param_91 = 1f;
let _e608 = (*col_2);
param_92 = _e608;
let _e609 = (*thr_2);
param_93 = _e609;
mrRibbon_f((&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
let _e610 = param_92;
(*col_2) = _e610;
let _e611 = param_93;
(*thr_2) = _e611;
}
let _e613 = h4_[0u];
if (_e613 > 0f) {
let _e615 = (*o_2);
let _e616 = (*d_5);
let _e617 = h4_[0u];
param_94 = (_e615 + (_e616 * _e617));
let _e620 = (*d_5);
param_95 = _e620;
param_96 = 0.23f;
param_97 = true;
let _e621 = (*col_2);
param_98 = _e621;
let _e622 = (*thr_2);
param_99 = _e622;
mrThread_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
let _e623 = param_98;
(*col_2) = _e623;
let _e624 = param_99;
(*thr_2) = _e624;
let _e625 = (*o_2);
let _e626 = (*d_5);
let _e628 = h4_[1u];
param_100 = (_e625 + (_e626 * _e628));
let _e631 = (*d_5);
param_101 = _e631;
param_102 = 0.23f;
param_103 = true;
let _e632 = (*col_2);
param_104 = _e632;
let _e633 = (*thr_2);
param_105 = _e633;
mrThread_f((&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
let _e634 = param_104;
(*col_2) = _e634;
let _e635 = param_105;
(*thr_2) = _e635;
}
let _e637 = h3_[1u];
if (_e637 > 0f) {
let _e639 = (*o_2);
let _e640 = (*d_5);
let _e641 = h3_[1u];
param_106 = (_e639 + (_e640 * _e641));
let _e644 = (*d_5);
param_107 = _e644;
param_108 = 0.45f;
param_109 = 1f;
let _e645 = (*col_2);
param_110 = _e645;
let _e646 = (*thr_2);
param_111 = _e646;
mrRibbon_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
let _e647 = param_110;
(*col_2) = _e647;
let _e648 = param_111;
(*thr_2) = _e648;
}
let _e650 = h2_[1u];
if (_e650 > 0f) {
let _e652 = (*o_2);
let _e653 = (*d_5);
let _e654 = h2_[1u];
param_112 = (_e652 + (_e653 * _e654));
let _e657 = (*d_5);
param_113 = _e657;
param_114 = 0.51f;
param_115 = 0f;
let _e658 = (*col_2);
param_116 = _e658;
let _e659 = (*thr_2);
param_117 = _e659;
mrRibbon_f((&param_112), (&param_113), (&param_114), (&param_115), (&param_116), (&param_117));
let _e660 = param_116;
(*col_2) = _e660;
let _e661 = param_117;
(*thr_2) = _e661;
}
return;
}
fn mrBall_f(ro: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var n_1: vec3<f32>;
var param_118: vec3<f32>;
var param_119: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: vec4<f32>;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec3<f32>;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec3<f32>;
var param_138: vec3<f32>;
var param_139: vec3<f32>;
var param_140: f32;
var param_141: vec3<f32>;
var param_142: f32;
var param_143: f32;
var phi_6591_: vec3<f32>;
var phi_6590_: vec3<f32>;
var phi_6589_: i32;
var phi_6598_: f32;
var local_7: vec3<f32>;
var phi_6595_: f32;
var phi_6594_: vec3<f32>;
var phi_6596_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
let _e505 = (*ro);
let _e506 = (*rd_1);
let _e507 = (*t);
let _e509 = (_e505 + (_e506 * _e507));
let _e510 = mrC;
let _e512 = normalize((_e509 - _e510));
n_1 = _e512;
let _e513 = (*rd_1);
let _e514 = refract(_e513, _e512, 0.6666667f);
let _e515 = mrC;
let _e516 = (_e509 - _e515);
let _e517 = dot(_e516, _e514);
let _e518 = (-2f * _e517);
let _e520 = (_e516 + (_e514 * _e518));
let _e521 = mrF;
let _e523 = mrF;
param_118 = (_e521 * _e516);
param_119 = (_e523 * _e514);
mrGlass_f((&param_118), (&param_119), (&param_120), (&param_121));
let _e525 = param_120;
let _e526 = param_121;
let _e529 = (*rd_1);
let _e536 = (0.04f + (0.96f * pow((1f - clamp(-(dot(_e529, _e512)), 0f, 1f)), 5f)));
let _e540 = mrC;
param_122 = (_e520 + _e540);
param_123 = refract(_e514, -(_e520), 1.5f);
let _e542 = mrOut_f((&param_122), (&param_123));
let _e544 = (_e525 + ((_e526 * exp((vec3<f32>(-0.06f, -0.025f, -0.04f) * _e518))) * _e542));
let _e547 = given.uOwn[7i];
phi_6591_ = _e544;
if (_e547 < 0f) {
let _e551 = given.uKind[1i];
phi_6591_ = (_e544 * mix(vec3<f32>(1f, 1f, 1f), (exp(((_e551 - vec3<f32>(1.05f, 1.05f, 1.05f)) * (0.35f + (_e517 * -1.8f)))) * 1.5f), vec3(-(_e547))));
}
let _e564 = phi_6591_;
phi_6590_ = _e564;
phi_6589_ = 0i;
loop {
let _e566 = phi_6590_;
let _e568 = phi_6589_;
local_7 = _e566;
local_9 = _e566;
if (_e568 < 5i) {
let _e571 = table_0[_e568];
param_124 = _e571.xyz;
let _e573 = mrRoll_f((&param_124));
let _e576 = table_0[_e568][3u];
if (_e568 == 0i) {
let _e583 = given.uHits;
phi_6598_ = _e583;
} else {
phi_6598_ = 0f;
}
let _e585 = phi_6598_;
param_125 = _e516;
param_126 = _e514;
param_127 = vec4<f32>(_e573.x, _e573.y, _e573.z, _e576);
param_128 = _e585;
param_129 = _e566;
mrBubble_f((&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
let _e586 = param_129;
local_8 = _e586;
continue;
} else {
break;
}
continuing {
let _e691 = local_8;
phi_6590_ = _e691;
phi_6589_ = (_e568 + 1i);
}
}
let _e590 = given.uOwn[6i];
phi_6595_ = _e536;
let _e698 = local_9;
phi_6594_ = _e698;
if (_e590 > 0f) {
let _e592 = mrF;
param_130 = (_e592 * _e516);
let _e594 = mrStone_f((&param_130), (&param_131));
let _e595 = param_131;
let _e596 = MR_L;
let _e600 = clamp(((dot(_e512, _e596) * 0.8f) + 0.2f), 0f, 1f);
let _e601 = mrSun;
let _e605 = mrSky;
let _e607 = n_1[1u];
let _e616 = mrAlb;
let _e618 = n_1[1u];
let _e625 = length((_e512 - vec3<f32>(-0.30304575f, 0.80812204f, -0.5050763f)));
let _e628 = given.uKind[4i];
let _e631 = mrGain;
let _e634 = given.uHits;
param_132 = ((_e625 - (1.7f * (1f - _e634))) * 5f);
let _e639 = mrBell_f((&param_132));
let _e642 = given.uCue;
param_133 = ((_e625 - (2f * (1f - _e642))) * 2.5f);
let _e648 = mrBell_f((&param_133));
let _e655 = local_7;
phi_6595_ = (_e536 * (1f - (0.5f * _e590)));
phi_6594_ = mix(_e655, ((_e594 * ((((((_e601 * 2.1f) * _e600) * _e600) + (_e605 * (0.28f + (0.3f * _e607)))) + vec3(((0.25f * _e595) * _e595))) + ((_e616 * 0.3f) * clamp(-(_e618), 0f, 1f)))) + ((((_e628 * 0.6f) + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e631) * ((_e634 * _e639) + ((_e642 * 0.4f) * _e648)))), vec3(_e590));
}
let _e661 = phi_6595_;
let _e663 = phi_6594_;
phi_6596_ = _e663;
if (_e590 < 0f) {
param_134 = _e509;
let _e665 = (*rd_1);
param_135 = _e665;
let _e666 = mrOut_f((&param_134), (&param_135));
let _e667 = mrF;
param_136 = _e666;
param_137 = (_e667 * _e516);
param_138 = _e512;
let _e669 = (*rd_1);
param_139 = _e669;
param_140 = _e661;
let _e670 = mrHollow_f((&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
phi_6596_ = mix(_e663, _e670, vec3(-(_e590)));
}
let _e675 = phi_6596_;
let _e676 = (*rd_1);
let _e679 = given.uDrone;
let _e683 = given.uTone;
param_141 = reflect(_e676, _e512);
param_142 = ((0.5f * _e679) - 0.2f);
param_143 = mix(0.045f, 0.008f, _e683);
let _e685 = mrRoom_f((&param_141), (&param_142), (&param_143));
return mix(_e675, _e685, vec3(_e661));
}
fn mrCane_f(v_1: ptr<function, vec2<f32>>, k_1: ptr<function, i32>, odd: ptr<function, f32>, m: ptr<function, f32>, w_1: ptr<function, f32>) -> vec3<f32> {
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
var phi_6602_: f32;
var phi_6603_: f32;
var phi_6604_: f32;
var phi_6605_: f32;
var phi_6606_: f32;
var phi_6607_: f32;
var phi_6608_: f32;
var phi_6609_: vec3<f32>;
var phi_6610_: vec3<f32>;
let _e494 = (*k_1);
let _e496 = mrCol[_e494];
let _e499 = (*k_1);
let _e501 = mrCol[_e499];
let _e502 = (*m);
let _e506 = mix(vec3(dot(_e496, vec3<f32>(0.33f, 0.33f, 0.33f))), _e501, vec3((0.45f + (0.55f * _e502))));
let _e508 = (*m);
let _e511 = ((_e506 * _e506) * (0.75f - (0.35f * _e508)));
let _e512 = (*k_1);
let _e514 = (*odd);
let _e516 = ((_e512 + 2i) + i32(_e514));
let _e525 = mrCol[(_e516 - (i32(floor((f32(_e516) / f32(5i)))) * 5i))];
let _e526 = (*v_1);
let _e527 = length(_e526);
let _e529 = (*v_1)[1u];
let _e531 = (*v_1)[0u];
let _e534 = (*odd);
let _e536 = (atan2(_e529, (_e531 + 0.0001f)) + (_e534 * 0.3f));
let _e537 = (*m);
let _e540 = (*k_1);
if (_e540 == 0i) {
phi_6604_ = 12f;
} else {
let _e542 = (*k_1);
if (_e542 == 1i) {
phi_6603_ = 6f;
} else {
let _e544 = (*k_1);
if (_e544 == 2i) {
phi_6602_ = 10f;
} else {
let _e546 = (*k_1);
phi_6602_ = select(8f, 5f, (_e546 == 3i));
}
let _e550 = phi_6602_;
phi_6603_ = _e550;
}
let _e552 = phi_6603_;
phi_6604_ = _e552;
}
let _e554 = phi_6604_;
let _e556 = cos((_e554 * _e536));
let _e557 = (*k_1);
if (_e557 == 0i) {
phi_6608_ = (0.84f + (0.07f * _e556));
} else {
let _e561 = (*k_1);
if (_e561 == 1i) {
phi_6607_ = (0.76f + (0.16f * _e556));
} else {
let _e565 = (*k_1);
if (_e565 == 2i) {
phi_6606_ = (0.86f + (0.05f * _e556));
} else {
let _e569 = (*k_1);
if (_e569 == 3i) {
phi_6605_ = (0.78f + (0.13f * _e556));
} else {
phi_6605_ = 0.8f;
}
let _e574 = phi_6605_;
phi_6606_ = _e574;
}
let _e576 = phi_6606_;
phi_6607_ = _e576;
}
let _e578 = phi_6607_;
phi_6608_ = _e578;
}
let _e580 = phi_6608_;
let _e582 = (_e527 - (_e580 * (0.86f + (0.16f * _e537))));
let _e583 = (*w_1);
param_144 = _e583;
param_145 = _e582;
let _e584 = mrIs_f((&param_144), (&param_145));
let _e587 = (*odd);
if (_e587 > 0.5f) {
phi_6609_ = _e506;
} else {
phi_6609_ = mix(_e506, _e511, vec3<f32>(0.6f, 0.6f, 0.6f));
}
let _e591 = phi_6609_;
let _e593 = (*w_1);
param_146 = _e593;
param_147 = (_e582 + 0.15f);
let _e594 = mrIs_f((&param_146), (&param_147));
let _e596 = mix(mix(_e511, vec3<f32>(0.97f, 0.95f, 0.9f), vec3(_e584)), _e591, vec3(_e594));
let _e597 = (*k_1);
let _e599 = (*k_1);
if ((_e597 == 4i) || (_e599 == 1i)) {
let _e606 = ((_e536 - (floor((_e536 / 1.0471976f)) * 1.0471976f)) - 0.5235988f);
let _e612 = length(((vec2<f32>(cos(_e606), sin(_e606)) * _e527) - vec2<f32>(0.38f, 0f)));
let _e614 = (*w_1);
param_148 = _e614;
param_149 = (_e612 - 0.16f);
let _e615 = mrIs_f((&param_148), (&param_149));
let _e620 = (*w_1);
param_150 = _e620;
param_151 = (_e612 - 0.09f);
let _e621 = mrIs_f((&param_150), (&param_151));
phi_6610_ = mix(mix(_e596, vec3<f32>(0.97f, 0.95f, 0.9f), vec3(_e615)), (_e525 * 0.8f), vec3(_e621));
} else {
let _e627 = (*w_1);
param_152 = _e627;
param_153 = ((_e527 - 0.46f) - (0.05f * _e556));
let _e628 = mrIs_f((&param_152), (&param_153));
let _e633 = (*w_1);
param_154 = _e633;
param_155 = (_e527 - 0.34f);
let _e634 = mrIs_f((&param_154), (&param_155));
phi_6610_ = mix(mix(_e596, vec3<f32>(0.97f, 0.95f, 0.9f), vec3(_e628)), (_e525 * 0.85f), vec3(_e634));
}
let _e638 = phi_6610_;
let _e640 = (*w_1);
param_156 = _e640;
param_157 = (_e527 - 0.18f);
let _e641 = mrIs_f((&param_156), (&param_157));
let _e645 = (*w_1);
param_158 = _e645;
param_159 = (_e527 - 0.09f);
let _e646 = mrIs_f((&param_158), (&param_159));
return mix(mix(_e638, vec3<f32>(0.97f, 0.95f, 0.9f), vec3(_e641)), _e511, vec3(_e646));
}
fn mrSkirt_f(th: ptr<function, f32>, tau: ptr<function, f32>, w_2: ptr<function, f32>) -> vec3<f32> {
var param_160: f32;
var param_161: f32;
let _e478 = (*th);
let _e481 = (*tau);
let _e484 = ((_e478 * 15.278873f) + ((_e481 - 1.4f) * 9f));
let _e486 = (floor(_e484) + 0.5f);
let _e495 = given.uBands[min(i32((_e486 - (floor((_e486 / 16f)) * 16f))), 15i)];
let _e496 = (*w_2);
(*w_2) = ((_e496 * 25.46479f) + 0.03f);
let _e501 = mrCol[0i];
let _e510 = (*w_2);
param_160 = _e510;
param_161 = ((abs((fract(_e484) - 0.5f)) - 0.02f) - (0.13f * _e495));
let _e511 = mrIs_f((&param_160), (&param_161));
let _e512 = (*tau);
let _e515 = (*w_2);
return mix(((_e501 * vec3<f32>(0.05f, 0.07f, 0.15f)) + vec3<f32>(0.01f, 0.015f, 0.035f)), vec3<f32>(0.85f, 0.9f, 0.95f), vec3((((_e511 * smoothstep(1.485f, 1.52f, _e512)) * min(1f, (0.2f / _e515))) * (0.35f + (0.6f * _e495)))));
}
fn mrCushion_f(q_6: ptr<function, vec3<f32>>, d_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var u: vec3<f32>;
var param_162: vec3<f32>;
var param_163: vec3<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var v0_: vec2<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: i32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var pm_2: vec4<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var param_176: f32;
var phi_6617_: f32;
var phi_6615_: f32;
var phi_6619_: f32;
var phi_6613_: f32;
var phi_6628_: i32;
var phi_6622_: vec2<f32>;
var phi_6623_: vec2<f32>;
var phi_6636_: f32;
let _e493 = (*q_6);
let _e494 = (_e493 * vec3<f32>(1.6666666f, 3.3333333f, 1.6666666f));
u = _e494;
let _e496 = normalize((_e493 * vec3<f32>(2.7777777f, 11.111111f, 2.7777777f)));
let _e497 = _e494.xz;
let _e500 = u[1u];
let _e501 = atan2(length(_e497), _e500);
let _e503 = u[0u];
let _e505 = u[2u];
let _e508 = mrTurn;
let _e509 = (atan2(_e503, (_e505 + 0.00001f)) + _e508);
let _e512 = given.uOwn[4i];
let _e513 = (_e512 != 0f);
phi_6617_ = 5.5f;
phi_6615_ = 0.27f;
if _e513 {
let _e518 = (floor(((5f * exp2(_e512)) + 0.5f)) + 0.5f);
phi_6617_ = _e518;
phi_6615_ = (1.485f / _e518);
}
let _e521 = phi_6617_;
let _e523 = phi_6615_;
let _e526 = given.uOwn[5i];
phi_6619_ = _e509;
phi_6613_ = _e501;
if (_e526 < 0f) {
let _e529 = (1f - smoothstep(1.1f, 1.55f, _e501));
param_162 = ((_e494 * 4f) + vec3<f32>(3f, 3f, 3f));
let _e532 = noise_f((&param_162));
param_163 = ((_e494 * 3.4f) + vec3<f32>(40f, 40f, 40f));
let _e537 = noise_f((&param_163));
phi_6619_ = (_e509 - ((_e526 * 0.9f) * (_e529 * (_e537 - 0.5f))));
phi_6613_ = max((_e501 - (((_e526 * 0.34f) * (_e529 * (_e532 - 0.5f))) * smoothstep(0f, 0.3f, _e501))), 0f);
}
let _e550 = phi_6619_;
let _e552 = phi_6613_;
let _e553 = (_e552 / _e523);
let _e555 = floor((_e553 + 0.5f));
let _e556 = MR_L;
let _e560 = clamp((0.5f - (0.55f * dot(_e494, _e556))), 0f, 1f);
let _e561 = (*d_6);
let _e563 = abs(dot(_e496, _e561));
if (_e555 > _e521) {
let _e565 = mrPx;
param_164 = _e550;
param_165 = _e552;
param_166 = (_e565 / (0.2f + _e563));
let _e568 = mrSkirt_f((&param_164), (&param_165), (&param_166));
return ((_e568 * (0.4f + ((0.9f * _e560) * _e560))) * (1f - smoothstep(1.6f, 2.6f, _e552)));
}
phi_6628_ = (4i - max((i32(_e555) - 1i), 0i));
if _e513 {
phi_6628_ = (4i - i32(clamp((((_e555 - 1f) * 5.5f) / _e521), 0f, 4f)));
}
let _e587 = phi_6628_;
let _e589 = max((6f * _e555), 1f);
let _e590 = (_e550 * 0.15915494f);
let _e597 = ((_e590 * _e589) + (0.5f * (_e555 - (floor((_e555 / 2f)) * 2f))));
let _e599 = (floor(_e597) + 0.5f);
let _e604 = floor((_e599 - (floor((_e599 / _e589)) * _e589)));
if (_e555 < 0.5f) {
phi_6622_ = (_e497 / vec2((0.5f * _e523)));
} else {
phi_6622_ = vec2<f32>((((fract(_e597) - 0.5f) * 2f) * min(1f, (((sin(_e552) * 6.2831855f) / (_e589 * _e523)) * 1.12f))), ((_e553 - _e555) * 2f));
}
let _e627 = phi_6622_;
param_167 = vec2<f32>(_e604, (_e555 + 3f));
let _e630 = hash21_f((&param_167));
v0_ = _e627;
let _e636 = (_e627 + ((vec2<f32>(_e630, fract((_e630 * 13.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.14f));
phi_6623_ = _e636;
if (_e526 > 0f) {
let _e639 = (1f + (1.5f * _e526));
let _e641 = v0_;
v0_ = (_e641 * _e639);
phi_6623_ = (_e636 * _e639);
}
let _e644 = phi_6623_;
param_168 = (_e630 * 6f);
let _e646 = rot_f((&param_168));
let _e652 = ((_e646 * _e644) * (0.93f + (0.1f * fract((_e630 * 7.3f)))));
let _e653 = mrPx;
let _e661 = mrAmt[_e587];
param_169 = _e652;
param_170 = _e587;
param_171 = (_e604 - (floor((_e604 / 2f)) * 2f));
param_172 = (0.35f + (0.65f * _e661));
param_173 = ((((2f * _e653) / (0.6f * _e523)) / (0.25f + _e563)) + 0.02f);
let _e664 = mrCane_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173));
let _e672 = v0_[1u];
let _e675 = max(length(_e652), (1.04f * abs(_e672)));
let _e676 = v0_;
let _e677 = mrTurn;
let _e694 = (mix(((_e664 * (0.86f + (0.28f * fract((_e630 * 5.1f))))) * (1f + (0.22f * clamp(dot(_e676, vec2<f32>(sin(((_e550 - _e677) - 2.1f)), 0.8f)), -1f, 1f)))), vec3<f32>(0.035f, 0.05f, 0.1f), vec3((smoothstep(0.92f, 1.05f, _e675) * 0.9f))) * (1f - (0.3f * smoothstep(0.6f, 1f, _e675))));
let _e696 = fract((_e590 + 0.5f));
param_174 = vec2<f32>(_e696, ((_e521 - _e555) / _e521));
let _e700 = piece_f((&param_174));
let _e704 = (_e700 * smoothstep(0f, 0.06f, min(_e696, (1f - _e696))));
pm_2 = _e704;
let _e708 = pm_2[3u];
let _e714 = pm_2[3u];
let _e715 = mrGain;
let _e721 = pm_2[3u];
let _e724 = given.uLoop;
param_175 = (((_e552 - (2.6f * _e724)) + 0.5f) * 5f);
let _e729 = mrBell_f((&param_175));
if (_e587 == 4i) {
let _e735 = given.uHits;
phi_6636_ = _e735;
} else {
phi_6636_ = 0f;
}
let _e737 = phi_6636_;
let _e740 = given.uKeys;
let _e745 = given.uTime;
let _e755 = MR_L;
let _e764 = mrGain;
let _e768 = given.uMic;
param_176 = (_e552 * 1.6666666f);
let _e771 = mrBell_f((&param_176));
return (mix(_e694, (_e694 * (vec3<f32>(0.35f, 0.35f, 0.35f) + ((_e704.xyz * 1.2f) / vec3(max(_e708, 0.05f))))), vec3((0.4f * clamp((_e714 * _e715), 0f, 1f)))) * ((((0.3f + (0.6f * clamp(dot(_e496, _e755), 0f, 1f))) + ((0.75f * _e560) * _e560)) + ((0.6f * ((((_e721 * 0.3f) + ((_e729 * 0.5f) * _e661)) + _e737) + ((_e740 * pow((0.5f + (0.499f * sin((((_e604 * 2.4f) + (_e555 * 1.7f)) + (_e745 * 0.6f))))), 8f)) * 0.7f))) * _e764)) + ((0.3f * _e768) * _e771)));
}
fn mrRound_f(th_1: ptr<function, f32>) -> vec3<f32> {
let _e474 = (*th_1);
let _e477 = ((_e474 * 3.1830988f) + 20f);
let _e478 = floor(_e477);
let _e479 = (_e478 + 0.5f);
let _e487 = mrCol[min(i32((_e479 - (floor((_e479 / 5f)) * 5f))), 4i)];
let _e488 = (_e478 + 1.5f);
let _e496 = mrCol[min(i32((_e488 - (floor((_e488 / 5f)) * 5f))), 4i)];
let _e500 = mix(_e487, _e496, vec3(smoothstep(0.35f, 1f, fract(_e477))));
return (_e500 * _e500);
}
fn mrEgg_f(o_3: ptr<function, vec3<f32>>, d_7: ptr<function, vec3<f32>>, e_5: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e476 = (*e_5);
let _e477 = (*o_3);
(*o_3) = (_e477 / _e476);
let _e479 = (*e_5);
let _e480 = (*d_7);
(*d_7) = (_e480 / _e479);
let _e482 = (*d_7);
let _e483 = (*d_7);
let _e484 = dot(_e482, _e483);
let _e485 = (*o_3);
let _e486 = (*d_7);
let _e487 = dot(_e485, _e486);
let _e489 = (*o_3);
let _e490 = (*o_3);
let _e494 = ((_e487 * _e487) - (_e484 * (dot(_e489, _e490) - 1f)));
if (_e494 < 0f) {
return vec2<f32>(-1f, -1f);
}
mrIn = (1f - sqrt(max((1f - (_e494 / _e484)), 0f)));
let _e501 = sqrt(_e494);
let _e502 = -(_e487);
return (vec2<f32>((_e502 - _e501), (_e502 + _e501)) / vec2(_e484));
}
fn mrDome_f(ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, t_1: ptr<function, f32>) -> vec3<f32> {
var n_2: vec3<f32>;
var d_8: vec3<f32>;
var o_4: vec3<f32>;
var param_177: vec3<f32>;
var param_178: vec3<f32>;
var param_179: vec3<f32>;
var h_1: vec2<f32>;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var g: vec3<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: vec3<f32>;
var param_189: f32;
var param_190: f32;
var param_191: vec3<f32>;
var param_192: vec3<f32>;
var param_193: vec4<f32>;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: f32;
var param_199: vec3<f32>;
var param_200: vec3<f32>;
var param_201: vec3<f32>;
var param_202: vec3<f32>;
var param_203: vec3<f32>;
var param_204: vec3<f32>;
var param_205: f32;
var param_206: vec3<f32>;
var param_207: f32;
var param_208: f32;
var phi_6642_: vec3<f32>;
var phi_6639_: i32;
var phi_6651_: vec3<f32>;
var phi_6640_: f32;
var phi_6649_: vec3<f32>;
var phi_4481_: bool;
var phi_6652_: f32;
var phi_6655_: vec3<f32>;
var phi_6654_: vec3<f32>;
var phi_6653_: i32;
var phi_6669_: f32;
var local_10: vec3<f32>;
var phi_6656_: vec3<f32>;
var phi_6666_: vec3<f32>;
var phi_6665_: f32;
var phi_6667_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
let _e516 = (*ro_1);
let _e517 = (*rd_2);
let _e518 = (*t_1);
let _e521 = mrC;
let _e522 = ((_e516 + (_e517 * _e518)) - _e521);
let _e525 = normalize((_e522 * vec3<f32>(1f, 1.8261505f, 1f)));
n_2 = _e525;
let _e526 = (*rd_2);
let _e527 = refract(_e526, _e525, 0.6666667f);
d_8 = _e527;
o_4 = _e522;
let _e528 = (*rd_2);
let _e535 = (0.04f + (0.96f * pow((1f - clamp(-(dot(_e528, _e525)), 0f, 1f)), 5f)));
phi_6642_ = vec3<f32>(1f, 1f, 1f);
phi_6639_ = 0i;
phi_6651_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e537 = phi_6642_;
let _e539 = phi_6639_;
let _e541 = phi_6651_;
phi_6655_ = _e541;
if (_e539 < 2i) {
let _e543 = o_4;
let _e544 = (_e543 + vec3<f32>(0f, 0.13f, 0f));
let _e546 = d_8[1u];
if (_e546 < -0.001f) {
let _e549 = mrC[1u];
let _e552 = o_4[1u];
let _e554 = d_8[1u];
phi_6640_ = (((-0.97f * _e549) - _e552) / _e554);
} else {
phi_6640_ = 1000f;
}
let _e557 = phi_6640_;
let _e558 = o_4;
param_177 = _e558;
let _e559 = d_8;
param_178 = _e559;
param_179 = vec3<f32>(1f, 0.74f, 1f);
let _e560 = mrEgg_f((&param_177), (&param_178), (&param_179));
param_180 = _e544;
let _e562 = d_8;
param_181 = _e562;
param_182 = vec3<f32>(0.6f, 0.3f, 0.6f);
let _e563 = mrEgg_f((&param_180), (&param_181), (&param_182));
h_1 = _e563;
let _e564 = (_e557 < _e560.y);
phi_6649_ = _e541;
if _e564 {
let _e565 = o_4;
let _e566 = d_8;
let _e568 = (_e565 + (_e566 * _e557));
g = _e568;
let _e570 = length(_e568.xz);
let _e571 = MR_L;
let _e577 = clamp((0.5f - ((0.62f * dot(_e568, _e571)) / max(_e570, 0.1f))), 0f, 1f);
let _e594 = mrCol[0i];
param_183 = ((_e570 - 0.66f) * 9.090909f);
let _e599 = mrBell_f((&param_183));
let _e605 = g[0u];
let _e607 = g[2u];
param_184 = atan2(_e605, (_e607 + 0.00001f));
let _e610 = mrRound_f((&param_184));
param_185 = ((_e570 - 0.84f) * 11.111111f);
let _e615 = mrBell_f((&param_185));
phi_6649_ = (((((_e537 * (vec3<f32>(0.33f, 0.36f, 0.38f) + (vec3<f32>(0.75f, 0.7f, 0.6f) * ((((2.6f * _e577) * _e577) * _e577) + 0.12f)))) * (0.25f + (0.75f * smoothstep(0.4f, 0.85f, _e570)))) * (1f - (0.5f * smoothstep(0.86f, 0.97f, _e570)))) * mix(vec3<f32>(1f, 1f, 1f), ((_e594 * 0.5f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((_e599 * 0.6f)))) * mix(vec3<f32>(1f, 1f, 1f), ((_e610 * 0.6f) + vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((0.8f * _e615))));
}
let _e621 = phi_6649_;
let _e623 = h_1[0u];
let _e624 = (_e623 > 0f);
phi_4481_ = _e624;
if _e624 {
let _e625 = h_1[0u];
phi_4481_ = (_e625 < _e557);
}
let _e628 = phi_4481_;
if _e628 {
let _e629 = d_8;
let _e630 = h_1[0u];
param_186 = (_e544 + (_e629 * _e630));
param_187 = _e629;
let _e633 = mrCushion_f((&param_186), (&param_187));
if _e564 {
let _e635 = mrIn;
let _e637 = mrPx;
let _e641 = mrPx;
let _e644 = o_4[1u];
let _e645 = d_8[1u];
let _e646 = h_1[0u];
let _e650 = mrC[1u];
phi_6652_ = (smoothstep(0f, 1f, (((_e635 * 0.6f) / _e637) * 0.7f)) * smoothstep(0f, (2f * _e641), ((_e644 + (_e645 * _e646)) + (0.97f * _e650))));
} else {
phi_6652_ = 1f;
}
let _e656 = phi_6652_;
phi_6655_ = mix(_e621, (_e537 * _e633), vec3(_e656));
break;
}
if _e564 {
phi_6655_ = _e621;
break;
}
let _e659 = o_4;
let _e660 = d_8;
let _e662 = (_e659 + (_e660 * _e560.y));
let _e666 = -(normalize((_e662 * vec3<f32>(1f, 1.8261505f, 1f))));
let _e667 = refract(_e660, _e666, 1.5f);
local_12 = (_e537 * vec3<f32>(0.26f, 0.28f, 0.3f));
if (dot(_e667, _e667) > 0.5f) {
param_188 = _e667;
param_189 = 0f;
param_190 = 0.1f;
let _e671 = mrRoom_f((&param_188), (&param_189), (&param_190));
phi_6655_ = (_e537 * _e671);
break;
}
let _e673 = d_8;
d_8 = reflect(_e673, _e666);
o_4 = _e662;
local_11 = (_e537 * vec3<f32>(0.86f, 0.92f, 0.92f));
continue;
} else {
break;
}
continuing {
let _e814 = local_11;
phi_6642_ = _e814;
phi_6639_ = (_e539 + 1i);
let _e818 = local_12;
phi_6651_ = _e818;
}
}
let _e678 = phi_6655_;
phi_6654_ = _e678;
phi_6653_ = 0i;
loop {
let _e680 = phi_6654_;
let _e682 = phi_6653_;
local_10 = _e680;
local_14 = _e680;
if (_e682 < 5i) {
let _e686 = table_0[_e682][0u];
let _e690 = table_0[_e682][2u];
let _e695 = table_0[_e682][3u];
if (_e682 == 0i) {
let _e700 = given.uHits;
phi_6669_ = _e700;
} else {
phi_6669_ = 0f;
}
let _e702 = phi_6669_;
param_191 = _e522;
param_192 = _e527;
param_193 = vec4<f32>((_e686 * 0.7f), 0.36f, ((_e690 * 0.5f) + 0.2f), (_e695 * 0.8f));
param_194 = _e702;
param_195 = _e680;
mrBubble_f((&param_191), (&param_192), (&param_193), (&param_194), (&param_195));
let _e703 = param_195;
local_13 = _e703;
continue;
} else {
break;
}
continuing {
let _e826 = local_13;
phi_6654_ = _e826;
phi_6653_ = (_e682 + 1i);
}
}
let _e707 = given.uOwn[7i];
let _e832 = local_14;
phi_6656_ = _e832;
if (_e707 < 0f) {
let _e711 = given.uKind[1i];
let _e714 = mrIn;
let _e724 = local_10;
phi_6656_ = (_e724 * mix(vec3<f32>(1f, 1f, 1f), (exp(((_e711 - vec3<f32>(1.05f, 1.05f, 1.05f)) * (0.8f + (1.3f * _e714)))) * 1.6f), vec3(-(_e707))));
}
let _e727 = phi_6656_;
let _e730 = given.uOwn[6i];
phi_6666_ = _e727;
phi_6665_ = _e535;
if (_e730 > 0f) {
param_196 = (_e522 * vec3<f32>(0.6f, 0.40540543f, 0.6f));
let _e733 = (*rd_2);
param_197 = _e733;
let _e734 = mrCushion_f((&param_196), (&param_197));
let _e735 = mrSun;
let _e737 = MR_L;
let _e743 = mrSky;
let _e745 = n_2[1u];
let _e755 = given.uKind[4i];
let _e758 = mrGain;
let _e761 = given.uHits;
param_198 = ((length((_e522 - vec3<f32>(-0.3f, 0.6f, -0.4f))) - (1.4f * (1f - _e761))) * 5f);
let _e767 = mrBell_f((&param_198));
phi_6666_ = mix(_e727, (((_e734 * (((_e735 * 1.5f) * clamp(((dot(_e525, _e737) * 0.8f) + 0.25f), 0f, 1f)) + (_e743 * (0.35f + (0.3f * _e745))))) + (((((_e755 * 0.6f) + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e758) * _e761) * _e767)) * 1.2f), vec3(_e730));
phi_6665_ = (_e535 * (1f - (0.75f * _e730)));
}
let _e777 = phi_6666_;
let _e779 = phi_6665_;
phi_6667_ = _e777;
if (_e730 < 0f) {
let _e781 = mrC;
param_199 = (_e522 + _e781);
let _e783 = (*rd_2);
param_200 = _e783;
let _e784 = mrOut_f((&param_199), (&param_200));
param_201 = _e784;
param_202 = _e522;
param_203 = _e525;
let _e785 = (*rd_2);
param_204 = _e785;
param_205 = _e779;
let _e786 = mrHollow_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205));
phi_6667_ = mix(_e777, _e786, vec3(-(_e730)));
}
let _e791 = phi_6667_;
let _e792 = (*rd_2);
let _e800 = (*rd_2);
let _e803 = given.uDrone;
let _e807 = given.uTone;
param_206 = reflect(_e800, _e525);
param_207 = ((0.5f * _e803) - 0.2f);
param_208 = mix(0.045f, 0.008f, _e807);
let _e809 = mrRoom_f((&param_206), (&param_207), (&param_208));
return mix((_e791 * (1f - (0.5f * (1f - smoothstep(0f, 0.35f, -(dot(_e792, _e525))))))), _e809, vec3(_e779));
}
fn noise_ff(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
let _e479 = (*p_5);
let _e480 = floor(_e479);
let _e481 = (*p_5);
let _e482 = fract(_e481);
f_1 = ((_e482 * _e482) * (vec2<f32>(3f, 3f) - (_e482 * 2f)));
param_209 = _e480;
let _e487 = hash21_f((&param_209));
param_210 = (_e480 + vec2<f32>(1f, 0f));
let _e489 = hash21_f((&param_210));
let _e491 = f_1[0u];
param_211 = (_e480 + vec2<f32>(0f, 1f));
let _e494 = hash21_f((&param_211));
param_212 = (_e480 + vec2<f32>(1f, 1f));
let _e496 = hash21_f((&param_212));
let _e497 = f_1[0u];
let _e500 = f_1[1u];
return mix(mix(_e487, _e489, _e491), mix(_e494, _e496, _e497), _e500);
}
fn mrTint_f(q_7: ptr<function, vec3<f32>>, w_3: ptr<function, f32>) -> vec3<f32> {
var param_213: f32;
var param_214: f32;
let _e478 = (*q_7)[1u];
let _e480 = (*q_7)[0u];
let _e483 = mrTw;
let _e485 = (*q_7)[2u];
let _e488 = mrTurn;
let _e489 = ((atan2(_e478, (_e480 + 0.000001f)) - (_e483 * _e485)) + _e488);
let _e491 = (_e489 * 0.7957747f);
let _e493 = (fract(_e491) - 0.5f);
let _e495 = (floor(_e491) + 0.5f);
let _e501 = min(i32((_e495 - (floor((_e495 / 5f)) * 5f))), 4i);
let _e503 = mrCol[_e501];
let _e505 = mrAmt[_e501];
let _e510 = mrAmt[_e501];
let _e513 = (*w_3);
param_213 = _e513;
param_214 = ((abs(_e493) - 0.22f) - (0.18f * _e510));
let _e514 = mrIs_f((&param_213), (&param_214));
return (mix(vec3<f32>(1f, 1f, 1f), _e503, vec3(((0.6f + (0.3f * _e505)) * _e514))) * (1f + (0.22f * cos((_e493 * 31.415928f)))));
}
fn mrCaustic_f(t_2: ptr<function, vec3<f32>>, s_2: ptr<function, f32>) -> vec3<f32> {
var param_215: f32;
var h_2: vec2<f32>;
var param_216: vec3<f32>;
var param_217: vec3<f32>;
var param_218: f32;
var thr_3: vec3<f32>;
var param_219: vec3<f32>;
var param_220: f32;
var param_221: vec3<f32>;
var param_222: f32;
var param_223: f32;
var phi_6513_: f32;
var phi_6512_: f32;
var phi_6511_: i32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
let _e489 = (*t_2);
let _e490 = length(_e489);
let _e492 = (*s_2);
if ((_e490 > 1.1f) || (_e492 < 0.8f)) {
return vec3<f32>(0f, 0f, 0f);
}
let _e496 = given.uTone;
phi_6513_ = 0f;
phi_6512_ = 0f;
phi_6511_ = 0i;
loop {
let _e499 = phi_6513_;
let _e501 = phi_6512_;
let _e503 = phi_6511_;
local_15 = _e501;
local_16 = _e499;
local_17 = _e501;
local_18 = _e501;
if (_e503 < 9i) {
let _e507 = table_1[_e503][0u];
let _e510 = table_1[_e503][1u];
let _e511 = (*s_2);
let _e514 = table_1[_e503][2u];
let _e516 = (_e510 - (_e511 * _e514));
let _e517 = abs(_e516);
let _e519 = (mix(0.13f, 0.06f, _e496) + (0.035f * _e517));
param_215 = ((_e490 - _e517) / _e519);
let _e523 = mrBell_f((&param_215));
let _e529 = (((_e507 * 0.105f) * _e523) / ((1.77f * _e519) * max(_e490, (0.7f * _e519))));
local_19 = (_e499 + ((_e529 * _e507) * sign(_e516)));
local_20 = (_e501 + _e529);
continue;
} else {
break;
}
continuing {
let _e614 = local_19;
phi_6513_ = _e614;
let _e617 = local_20;
phi_6512_ = _e617;
phi_6511_ = (_e503 + 1i);
}
}
let _e537 = local_15;
if (_e537 < 0.004f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e539 = (*t_2);
let _e544 = local_16;
let _e546 = local_17;
let _e549 = ((_e539 / vec3(max(_e490, 0.001f))) * clamp((_e544 / _e546), -0.95f, 0.95f));
let _e550 = MR_L;
let _e556 = (_e549 + (_e550 * sqrt(max((1f - dot(_e549, _e549)), 0f))));
let _e557 = mrF;
let _e558 = MR_L;
let _e561 = (_e557 * refract(-(_e558), _e556, 0.6666667f));
let _e562 = mrF;
let _e563 = (_e562 * _e556);
param_216 = _e563;
param_217 = _e561;
param_218 = 0.51f;
let _e564 = mrSpindle_f((&param_216), (&param_217), (&param_218));
h_2 = _e564;
let _e567 = (0.03f + (0.007f / (_e490 + 0.06f)));
let _e569 = h_2[0u];
param_219 = (_e563 + (_e561 * _e569));
param_220 = _e567;
let _e572 = mrTint_f((&param_219), (&param_220));
let _e574 = h_2[1u];
param_221 = (_e563 + (_e561 * _e574));
param_222 = _e567;
let _e577 = mrTint_f((&param_221), (&param_222));
let _e579 = h_2[1u];
let _e580 = h_2[0u];
let _e584 = mix(vec3<f32>(1f, 1f, 1f), (_e572 * _e577), vec3(smoothstep(0f, 0.4f, (_e579 - _e580))));
thr_3 = _e584;
let _e590 = thr_3[0u];
let _e592 = thr_3[1u];
let _e595 = thr_3[2u];
param_223 = (_e490 * 20f);
let _e602 = mrBell_f((&param_223));
let _e604 = mix((((_e584 * (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e584 * 0.6f))) * 1.12f) / vec3(max(sqrt(max(max(_e590, _e592), _e595)), 0.4f))), vec3<f32>(1f, 0.95f, 0.86f), vec3(_e602));
thr_3 = _e604;
let _e606 = local_18;
let _e609 = (*s_2);
return (((_e604 * _e606) * 0.98f) * smoothstep(0.85f, 1.2f, _e609));
}
fn mrPool_f(o_5: ptr<function, vec3<f32>>, s_3: ptr<function, f32>, y: ptr<function, f32>) -> vec3<f32> {
var param_224: f32;
let _e478 = (*o_5)[0u];
let _e480 = (*o_5)[2u];
param_224 = atan2(_e478, (_e480 + 0.00001f));
let _e483 = mrRound_f((&param_224));
let _e484 = (*y);
let _e491 = (*y);
let _e495 = (*y);
let _e497 = max((0.71f - _e495), 0f);
let _e502 = (*s_3);
return ((((mix(_e483, vec3<f32>(1f, 0.95f, 0.86f), vec3((0.3f + (0.5f * smoothstep(0.6f, 0.72f, _e484))))) * 1.5f) * (1f - smoothstep(0.7f, 0.77f, _e491))) * exp((_e497 * -4.5f))) * smoothstep(0.35f, 0.9f, _e502));
}
fn mrTable_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_8: vec3<f32>;
var b_1: vec4<f32>;
var param_225: vec3<f32>;
var param_226: f32;
var param_227: f32;
var param_228: vec3<f32>;
var param_229: f32;
var param_230: vec3<f32>;
var param_231: vec3<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec2<f32>;
var phi_6537_: vec3<f32>;
var phi_6536_: vec3<f32>;
var phi_6538_: f32;
var phi_6567_: f32;
var phi_6555_: f32;
var phi_6547_: vec3<f32>;
var phi_6544_: f32;
var phi_6541_: vec3<f32>;
var phi_6539_: i32;
var phi_6562_: vec3<f32>;
var phi_2477_: bool;
var phi_6586_: f32;
var phi_6582_: f32;
var phi_6579_: vec3<f32>;
var phi_6576_: f32;
var phi_6573_: vec3<f32>;
var phi_6554_: f32;
var phi_6546_: vec3<f32>;
var phi_6543_: f32;
var phi_6540_: vec3<f32>;
var phi_6549_: vec3<f32>;
var phi_6550_: vec3<f32>;
var phi_6557_: vec3<f32>;
var phi_6560_: vec3<f32>;
var phi_6561_: vec3<f32>;
var local_21: f32;
var local_22: f32;
var local_23: vec3<f32>;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: f32;
var local_27: vec3<f32>;
var local_28: f32;
var local_29: vec3<f32>;
let _e490 = (*ro_2);
let _e491 = (*rd_3);
let _e493 = (*ro_2)[1u];
let _e495 = (*rd_3)[1u];
let _e499 = (_e490 - (_e491 * (_e493 / min(_e495, -0.01f))));
q_8 = _e499;
let _e500 = mrC;
let _e501 = (_e499 - _e500);
let _e502 = MR_L;
let _e503 = mrB;
phi_6537_ = _e502;
phi_6536_ = _e501;
if _e503 {
phi_6537_ = normalize((_e502 * vec3<f32>(1f, 1.3513514f, 1f)));
phi_6536_ = (_e501 * vec3<f32>(1f, 1.3513514f, 1f));
}
let _e508 = phi_6537_;
let _e510 = phi_6536_;
let _e512 = -(dot(_e510, _e508));
let _e514 = (_e510 + (_e508 * _e512));
let _e517 = given.uOwn[0i];
phi_6554_ = 1f;
phi_6546_ = _e510;
phi_6543_ = _e512;
phi_6540_ = _e514;
if (_e517 != 0f) {
if (_e512 > 0f) {
phi_6538_ = length(_e514);
} else {
phi_6538_ = 9f;
}
let _e522 = phi_6538_;
phi_6567_ = _e522;
phi_6555_ = 1f;
phi_6547_ = _e510;
phi_6544_ = _e512;
phi_6541_ = _e514;
phi_6539_ = 0i;
loop {
let _e524 = phi_6567_;
let _e526 = phi_6555_;
let _e528 = phi_6547_;
let _e530 = phi_6544_;
let _e532 = phi_6541_;
let _e534 = phi_6539_;
local_26 = _e526;
local_27 = _e528;
local_28 = _e530;
local_29 = _e532;
if (_e534 < 7i) {
let _e537 = mrSet[_e534];
b_1 = _e537;
let _e539 = b_1[0u];
let _e541 = b_1[1u];
let _e545 = b_1[2u];
let _e548 = mrB;
let _e551 = (((_e499 - vec3<f32>(_e539, 0f, _e541)) / vec3(_e545)) - vec3<f32>(0f, select(1f, 0.3f, _e548), 0f));
let _e552 = mrB;
phi_6562_ = _e551;
if _e552 {
phi_6562_ = (_e551 * vec3<f32>(1f, 1.3513514f, 1f));
}
let _e555 = phi_6562_;
let _e557 = -(dot(_e555, _e508));
let _e559 = (_e555 + (_e508 * _e557));
let _e560 = length(_e559);
let _e563 = ((_e557 > 0.5f) && (_e560 < _e524));
phi_2477_ = _e563;
if _e563 {
let _e564 = b_1[2u];
phi_2477_ = (_e564 > 0.02f);
}
let _e567 = phi_2477_;
phi_6586_ = _e524;
phi_6582_ = _e526;
phi_6579_ = _e528;
phi_6576_ = _e530;
phi_6573_ = _e532;
if _e567 {
let _e568 = b_1[2u];
phi_6586_ = _e560;
phi_6582_ = smoothstep(0.02f, 0.15f, _e568);
phi_6579_ = _e555;
phi_6576_ = _e557;
phi_6573_ = _e559;
}
let _e571 = phi_6586_;
let _e573 = phi_6582_;
let _e575 = phi_6579_;
let _e577 = phi_6576_;
let _e579 = phi_6573_;
local_21 = _e571;
local_22 = _e573;
local_23 = _e575;
local_24 = _e577;
local_25 = _e579;
continue;
} else {
break;
}
continuing {
let _e734 = local_21;
phi_6567_ = _e734;
let _e737 = local_22;
phi_6555_ = _e737;
let _e740 = local_23;
phi_6547_ = _e740;
let _e743 = local_24;
phi_6544_ = _e743;
let _e746 = local_25;
phi_6541_ = _e746;
phi_6539_ = (_e534 + 1i);
}
}
let _e757 = local_26;
phi_6554_ = _e757;
let _e760 = local_27;
phi_6546_ = _e760;
let _e763 = local_28;
phi_6543_ = _e763;
let _e766 = local_29;
phi_6540_ = _e766;
}
let _e582 = phi_6554_;
let _e584 = phi_6546_;
let _e586 = phi_6543_;
let _e588 = phi_6540_;
let _e589 = mrB;
if _e589 {
param_225 = _e584;
param_226 = _e586;
param_227 = length(_e588);
let _e591 = mrPool_f((&param_225), (&param_226), (&param_227));
phi_6549_ = _e591;
} else {
param_228 = _e588;
param_229 = _e586;
let _e592 = mrCaustic_f((&param_228), (&param_229));
phi_6549_ = _e592;
}
let _e594 = phi_6549_;
let _e597 = given.uOwn[6i];
phi_6550_ = _e594;
if (_e597 != 0f) {
phi_6550_ = (_e594 * (1f - abs(_e597)));
}
let _e603 = phi_6550_;
let _e606 = given.uOwn[3i];
phi_6557_ = _e603;
if (_e606 < 0f) {
phi_6557_ = (_e603 * (1f - (1.6f * _e606)));
}
let _e612 = phi_6557_;
let _e614 = given.uLevel;
let _e621 = given.uOwn[2i];
let _e628 = given.uHits;
let _e632 = given.uCue;
let _e635 = ((_e612 * (_e582 * (1f + ((2f + (9f * clamp((_e614 + 0.4f), 0f, 1f))) * max(_e621, 0f))))) * ((1f + (1.3f * _e628)) + (0.6f * _e632)));
param_230 = _e499;
param_231 = (_e635 / (vec3<f32>(1f, 1f, 1f) + (_e635 * 0.16f)));
let _e639 = mrPaper_f((&param_230), (&param_231));
let _e640 = _e499.xz;
param_232 = (_e640 * 41f);
let _e642 = noise_ff((&param_232));
param_233 = 0.7f;
let _e645 = rot_f((&param_233));
param_234 = ((_e645 * _e640) * vec2<f32>(9f, 60f));
let _e648 = noise_ff((&param_234));
let _e651 = (_e639 * ((0.985f + (0.02f * _e642)) + (0.02f * _e648)));
phi_6560_ = _e651;
if (_e621 < 0f) {
let _e655 = q_8[2u];
let _e658 = q_8[0u];
param_235 = (_e640 * 0.9f);
let _e662 = noise_ff((&param_235));
let _e664 = (((_e655 * 5f) + (1.6f * _e658)) + (2.4f * _e662));
let _e666 = (1f - smoothstep(2f, 9f, length(_e640)));
param_236 = ((_e640 * 1.7f) + vec2<f32>(9f, 9f));
let _e673 = noise_ff((&param_236));
let _e676 = ((cos((_e664 + (0.5f * sin(_e664)))) * (0.5f + _e673)) * 0.34f);
param_237 = floor((_e640 * 90f));
let _e680 = hash21_f((&param_237));
let _e682 = (0.22f * (_e680 - 0.5f));
phi_6560_ = (_e651 * (1f - (_e621 * (_e666 * (_e676 + _e682)))));
}
let _e690 = phi_6560_;
let _e693 = given.uOwn[1i];
let _e701 = given.uOwn[7i];
let _e703 = (((abs(_e693) + abs(_e621)) + abs(_e606)) + abs(_e701));
phi_6561_ = vec3<f32>(0.4f, 0.43f, 0.47f);
if (_e703 > 0f) {
let _e705 = mrAlb;
let _e708 = mrSky;
let _e710 = mrSun;
let _e714 = (*rd_3)[1u];
phi_6561_ = mix(vec3<f32>(0.4f, 0.43f, 0.47f), ((((_e705 * 0.9f) + vec3<f32>(0.01f, 0.01f, 0.01f)) * ((_e708 * 0.75f) + (_e710 * 0.12f))) * (0.75f + (0.5f * smoothstep(-0.2f, 0.25f, _e714)))), vec3(clamp((2f * _e703), 0f, 1f)));
}
let _e724 = phi_6561_;
return mix(_e690, _e724, vec3(smoothstep(7f, 14f, length(_e640))));
}
fn mrThings_f(ro_3: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>) -> vec4<f32> {
var b_2: vec4<f32>;
var o_6: vec3<f32>;
var param_238: f32;
var param_239: f32;
var param_240: vec3<f32>;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec3<f32>;
var param_248: f32;
var phi_6684_: f32;
var phi_6673_: i32;
var phi_6715_: f32;
var phi_6702_: f32;
var phi_6694_: i32;
var phi_6675_: vec3<f32>;
var phi_6674_: f32;
var phi_6677_: vec3<f32>;
var phi_6676_: vec3<f32>;
var phi_4881_: bool;
var phi_4911_: bool;
var phi_6734_: f32;
var phi_6721_: f32;
var phi_6708_: f32;
var phi_6700_: i32;
var phi_6733_: f32;
var phi_6716_: f32;
var phi_6703_: f32;
var phi_6695_: i32;
var local_30: f32;
var local_31: i32;
var local_32: i32;
var local_33: f32;
var local_34: f32;
var local_35: f32;
var phi_6709_: vec3<f32>;
var local_36: i32;
var local_37: f32;
var local_38: i32;
var local_39: f32;
var local_40: f32;
var local_41: f32;
var phi_6732_: f32;
var local_42: f32;
var local_43: f32;
var local_44: f32;
var local_45: f32;
var phi_6729_: vec3<f32>;
let _e488 = mrB;
let _e490 = vec3<f32>(0f, select(1f, 0.3f, _e488), 0f);
let _e491 = (*ro_3);
let _e492 = mrC;
let _e495 = mrC;
phi_6684_ = 1000f;
phi_6673_ = -1i;
phi_6715_ = 2f;
phi_6702_ = 1f;
phi_6694_ = -1i;
loop {
let _e497 = phi_6684_;
let _e499 = phi_6673_;
let _e501 = phi_6715_;
let _e503 = phi_6702_;
let _e505 = phi_6694_;
local_30 = _e497;
local_31 = _e505;
local_32 = _e505;
local_33 = _e503;
local_34 = _e503;
local_35 = _e503;
local_36 = _e505;
local_37 = _e503;
local_38 = _e505;
local_39 = _e501;
local_40 = _e497;
local_41 = _e503;
local_42 = _e497;
local_43 = _e503;
local_44 = _e497;
local_45 = _e503;
if (_e499 < 7i) {
phi_6675_ = ((_e491 - _e492) + _e490);
phi_6674_ = 1f;
if (_e499 >= 0i) {
let _e510 = given.uOwn[0i];
if (_e510 == 0f) {
break;
}
let _e513 = mrSet[_e499];
b_2 = _e513;
let _e515 = b_2[2u];
let _e516 = (*ro_3);
let _e518 = b_2[0u];
let _e520 = b_2[1u];
phi_6675_ = ((_e516 - vec3<f32>(_e518, 0f, _e520)) / vec3(_e515));
phi_6674_ = _e515;
}
let _e526 = phi_6675_;
let _e528 = phi_6674_;
if (_e528 < 0.03f) {
phi_6733_ = _e497;
phi_6716_ = _e501;
phi_6703_ = _e503;
phi_6695_ = _e505;
continue;
}
let _e530 = (_e526 - _e490);
let _e531 = (*rd_4);
let _e532 = mrB;
phi_6677_ = _e530;
phi_6676_ = _e531;
if _e532 {
let _e534 = (*rd_4);
phi_6677_ = (_e530 * vec3<f32>(1f, 1.3513514f, 1f));
phi_6676_ = (_e534 * vec3<f32>(1f, 1.3513514f, 1f));
}
let _e537 = phi_6677_;
let _e539 = phi_6676_;
let _e540 = dot(_e539, _e539);
let _e543 = (-(dot(_e537, _e539)) / _e540);
let _e546 = length((_e537 + (_e539 * _e543)));
let _e547 = (_e543 < 0f);
phi_4881_ = _e547;
if !(_e547) {
let _e549 = mrPx;
phi_4881_ = (_e546 > (1f + ((2f * _e549) / _e528)));
}
let _e555 = phi_4881_;
if _e555 {
phi_6733_ = _e497;
phi_6716_ = _e501;
phi_6703_ = _e503;
phi_6695_ = _e505;
continue;
}
let _e562 = ((_e543 - sqrt((max((1f - (_e546 * _e546)), 0f) / _e540))) * _e528);
let _e563 = mrB;
phi_4911_ = _e563;
if _e563 {
let _e565 = (*ro_3)[1u];
let _e567 = (*rd_4)[1u];
let _e570 = mrPx;
phi_4911_ = ((_e565 + (_e567 * _e562)) < -(_e570));
}
let _e574 = phi_4911_;
if _e574 {
phi_6733_ = _e497;
phi_6716_ = _e501;
phi_6703_ = _e503;
phi_6695_ = _e505;
continue;
}
phi_6734_ = _e497;
phi_6721_ = _e501;
phi_6708_ = _e503;
phi_6700_ = _e505;
if (_e562 < _e497) {
phi_6734_ = _e562;
phi_6721_ = _e546;
phi_6708_ = _e528;
phi_6700_ = _e499;
}
let _e577 = phi_6734_;
let _e579 = phi_6721_;
let _e581 = phi_6708_;
let _e583 = phi_6700_;
phi_6733_ = _e577;
phi_6716_ = _e579;
phi_6703_ = _e581;
phi_6695_ = _e583;
continue;
} else {
break;
}
continuing {
let _e585 = phi_6733_;
let _e587 = phi_6716_;
let _e589 = phi_6703_;
let _e591 = phi_6695_;
phi_6684_ = _e585;
phi_6673_ = (_e499 + 1i);
phi_6715_ = _e587;
phi_6702_ = _e589;
phi_6694_ = _e591;
}
}
let _e594 = local_30;
if (_e594 > 900f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e596 = mrPx;
let _e597 = mrTurn;
let _e599 = local_31;
if (_e599 < 0i) {
let _e601 = (*ro_3);
phi_6709_ = _e601;
} else {
let _e602 = (*ro_3);
let _e604 = local_32;
let _e607 = mrSet[max(_e604, 0i)];
let _e615 = local_33;
let _e617 = local_34;
let _e619 = local_35;
phi_6709_ = ((_e602 - vec3<f32>(_e607.x, _e607.y, 0f).xzy) / vec3<f32>(_e615, _e617, _e619));
}
let _e623 = phi_6709_;
o_6 = _e623;
let _e625 = local_36;
if (_e625 >= 0i) {
mrC = _e490;
let _e627 = mrPx;
let _e629 = local_37;
mrPx = (_e627 / _e629);
let _e632 = local_38;
let _e635 = mrSet[_e632][3u];
let _e636 = mrTurn;
mrTurn = (_e636 + _e635);
mrLow = 1f;
}
let _e639 = local_39;
let _e641 = mrPx;
param_238 = 0.8f;
param_239 = ((_e639 - 1f) / _e641);
let _e643 = mrIs_f((&param_238), (&param_239));
let _e644 = mrB;
phi_6732_ = _e643;
if _e644 {
let _e645 = mrPx;
let _e647 = mrPx;
let _e649 = o_6[1u];
let _e651 = (*rd_4)[1u];
let _e653 = local_40;
let _e656 = local_41;
phi_6732_ = (_e643 * smoothstep(-(_e645), _e647, (_e649 + ((_e651 * _e653) / _e656))));
}
let _e662 = phi_6732_;
let _e663 = mrB;
if _e663 {
let _e664 = mrC;
param_240 = (_e623 - _e664);
let _e666 = (*rd_4);
param_241 = _e666;
param_242 = vec3<f32>(1f, 0.74f, 1f);
let _e667 = mrEgg_f((&param_240), (&param_241), (&param_242));
}
let _e668 = mrB;
if _e668 {
let _e670 = local_42;
let _e672 = local_43;
param_243 = _e623;
let _e674 = (*rd_4);
param_244 = _e674;
param_245 = (_e670 / _e672);
let _e675 = mrDome_f((&param_243), (&param_244), (&param_245));
phi_6729_ = _e675;
} else {
let _e677 = local_44;
let _e679 = local_45;
param_246 = _e623;
let _e681 = (*rd_4);
param_247 = _e681;
param_248 = (_e677 / _e679);
let _e682 = mrBall_f((&param_246), (&param_247), (&param_248));
phi_6729_ = _e682;
}
let _e684 = phi_6729_;
mrC = _e495;
mrPx = _e596;
mrTurn = _e597;
mrLow = 0f;
return vec4<f32>(_e684.x, _e684.y, _e684.z, _e662);
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var amt: array<f32, 5>;
var c_10: vec3<f32>;
var b_3: vec4<f32>;
var param_249: vec3<f32>;
var ro_4: vec3<f32>;
var rd_5: vec3<f32>;
var th_2: vec4<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec3<f32>;
var param_253: vec3<f32>;
var m_1: vec4<f32>;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: vec3<f32>;
var param_262: vec3<f32>;
var param_263: vec3<f32>;
var param_264: vec3<f32>;
var param_265: vec3<f32>;
var param_266: vec3<f32>;
var param_267: vec3<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: vec3<f32>;
var param_272: vec3<f32>;
var param_273: vec3<f32>;
var param_274: vec3<f32>;
var param_275: f32;
var phi_6735_: i32;
var phi_6736_: i32;
var phi_6760_: vec4<f32>;
var phi_6761_: vec4<f32>;
var phi_6762_: vec4<f32>;
var phi_6763_: vec4<f32>;
var phi_6764_: vec4<f32>;
var phi_6765_: f32;
var phi_5374_: bool;
var phi_6766_: f32;
var phi_5401_: bool;
var phi_6737_: f32;
var phi_6740_: f32;
var phi_6738_: vec2<f32>;
var phi_6741_: vec3<f32>;
var phi_5629_: bool;
var phi_5656_: bool;
var phi_6754_: vec3<f32>;
var phi_6753_: vec3<f32>;
var phi_6746_: f32;
var phi_6749_: vec3<f32>;
var phi_6757_: vec3<f32>;
var phi_6743_: vec3<f32>;
var phi_6758_: vec3<f32>;
var phi_6756_: vec3<f32>;
var phi_6755_: vec3<f32>;
var phi_6759_: vec3<f32>;
let _e509 = given.uVar;
mrB = (_e509 > 0.5f);
let _e512 = given.uEnergy;
mrGain = (0.45f + _e512);
let _e516 = given.uRes[0u];
let _e519 = given.uRes[1u];
let _e520 = (_e516 / _e519);
let _e521 = mrB;
let _e524 = min(1f, (_e520 / select(0.95f, 1.12f, _e521)));
let _e526 = given.uDrone;
let _e528 = given.uPad;
let _e530 = given.uTexture;
let _e532 = given.uPhrase;
let _e534 = given.uLow;
amt = array<f32, 5>(_e526, _e528, _e530, _e532, _e534);
phi_6735_ = 0i;
loop {
let _e537 = phi_6735_;
if (_e537 < 5i) {
let _e540 = amt[_e537];
mrAmt[_e537] = clamp((_e540 * (0.6f + (0.8f * _e512))), 0f, 1f);
let _e548 = given.uKind[_e537];
c_10 = _e548;
let _e550 = c_10[0u];
let _e552 = c_10[1u];
let _e555 = c_10[2u];
let _e558 = c_10[0u];
let _e559 = c_10[1u];
let _e561 = c_10[2u];
let _e563 = (0.66f * min(min(_e558, _e559), _e561));
mrCol[_e537] = clamp(((_e548 - vec3(_e563)) / vec3(((max(max(_e550, _e552), max(_e555, 0.05f)) - _e563) + 0.02f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e574 = given.uOwn[7i];
if (_e574 > 0f) {
let _e576 = mrCol[_e537];
mrCol[_e537] = mix(_e576, _e548, vec3(_e574));
}
continue;
} else {
break;
}
continuing {
phi_6735_ = (_e537 + 1i);
}
}
MR_L = vec3<f32>(0.7027372f, 0.58728755f, 0.40156412f);
mrAlb = vec3<f32>(0.95f, 0.955f, 0.96f);
mrSun = vec3<f32>(0.74f, 0.69f, 0.61f);
mrSky = vec3<f32>(0.66f, 0.72f, 0.8f);
mrLow = 0f;
let _e582 = given.uOwn[7i];
if (_e582 > 0f) {
let _e584 = mrAlb;
let _e587 = given.uKind[0i];
mrAlb = mix(_e584, _e587, vec3(_e582));
}
let _e592 = given.uOwn[2i];
let _e593 = (_e592 > 0f);
if _e593 {
let _e594 = mrAlb;
mrAlb = mix(_e594, vec3<f32>(0.005f, 0.005f, 0.007f), vec3(_e592));
}
if (_e592 < 0f) {
let _e598 = mrAlb;
let _e601 = given.uKind[0i];
mrAlb = mix(_e598, _e601, vec3(-(_e592)));
}
let _e607 = given.uOwn[3i];
if (_e607 > 0f) {
let _e609 = MR_L;
let _e610 = vec3(_e607);
MR_L = normalize(mix(_e609, vec3<f32>(0.8f, 0.3f, 0.46f), _e610));
let _e613 = mrSun;
mrSun = mix(_e613, vec3<f32>(1f, 0.6f, 0.3f), _e610);
let _e615 = mrSky;
mrSky = mix(_e615, vec3<f32>(0.38f, 0.36f, 0.46f), _e610);
}
let _e617 = (_e607 < 0f);
if _e617 {
let _e618 = MR_L;
let _e620 = vec3(-(_e607));
MR_L = normalize(mix(_e618, vec3<f32>(0.3f, 0.9f, 0.25f), _e620));
let _e623 = mrSun;
mrSun = mix(_e623, vec3<f32>(0.2f, 0.25f, 0.33f), _e620);
let _e625 = mrSky;
mrSky = mix(_e625, vec3<f32>(0.06f, 0.085f, 0.15f), _e620);
}
let _e629 = given.uOwn[0i];
let _e630 = (_e629 != 0f);
if _e630 {
phi_6736_ = 0i;
loop {
let _e632 = phi_6736_;
if (_e632 < 7i) {
let _e634 = f32(_e632);
let _e635 = (0.1f * _e634);
if (_e634 < 1f) {
phi_6764_ = vec4<f32>(-2.1f, 0.7f, 0.55f, 1.1f);
} else {
if (_e634 < 2f) {
phi_6763_ = vec4<f32>(1.55f, 1.5f, 0.62f, 2.7f);
} else {
if (_e634 < 3f) {
phi_6762_ = vec4<f32>(-1.35f, -1.3f, 0.34f, 4f);
} else {
if (_e634 < 4f) {
phi_6761_ = vec4<f32>(-0.75f, 2.9f, 0.7f, 5.2f);
} else {
if (_e634 < 5f) {
phi_6760_ = vec4<f32>(1.25f, -0.95f, 0.3f, 0.4f);
} else {
phi_6760_ = select(vec4<f32>(-2.6f, -0.7f, 0.22f, 2f), vec4<f32>(-3f, 2.6f, 0.45f, 3.3f), vec4((_e634 < 6f)));
}
let _e648 = phi_6760_;
phi_6761_ = _e648;
}
let _e650 = phi_6761_;
phi_6762_ = _e650;
}
let _e652 = phi_6762_;
phi_6763_ = _e652;
}
let _e654 = phi_6763_;
phi_6764_ = _e654;
}
let _e656 = phi_6764_;
b_3 = _e656;
let _e657 = (_e629 < 0f);
if _e657 {
if (_e634 < 5f) {
phi_6765_ = (_e634 + 1f);
} else {
phi_6765_ = (4f - _e634);
}
let _e662 = phi_6765_;
let _e663 = (vec2<f32>(-1.66f, 1.2f) * _e662);
b_3 = vec4<f32>(_e663.x, _e663.y, 1f, (_e634 * 1.9f));
}
let _e668 = mrB;
phi_5374_ = _e668;
if _e668 {
phi_5374_ = _e657;
}
let _e670 = phi_5374_;
if _e670 {
if (_e634 < 5f) {
phi_6766_ = (_e634 + 1f);
} else {
phi_6766_ = (4f - _e634);
}
let _e675 = phi_6766_;
let _e676 = (vec2<f32>(-1.85f, 1f) * _e675);
b_3[0u] = _e676.x;
b_3[1u] = _e676.y;
}
let _e681 = mrB;
phi_5401_ = _e681;
if _e681 {
phi_5401_ = (_e629 > 0f);
}
let _e684 = phi_5401_;
if _e684 {
let _e685 = b_3;
let _e687 = (_e685.xy * 1.12f);
b_3[0u] = _e687.x;
b_3[1u] = _e687.y;
}
let _e692 = b_3;
let _e695 = b_3[2u];
let _e699 = b_3[3u];
mrSet[_e632] = vec4<f32>(_e692.x, _e692.y, max((_e695 * smoothstep(_e635, (_e635 + 0.35f), abs(_e629))), 0.01f), _e699);
continue;
} else {
break;
}
continuing {
phi_6736_ = (_e632 + 1i);
}
}
}
let _e705 = mrB;
let _e706 = select(0.42f, 0.66f, _e705);
let _e709 = given.uOwn[1i];
phi_6737_ = _e706;
if (_e709 > 0f) {
let _e711 = mrB;
phi_6737_ = mix(_e706, select(0.1f, 0.2f, _e711), _e709);
}
let _e715 = phi_6737_;
phi_6740_ = _e715;
if (_e709 < 0f) {
phi_6740_ = mix(_e715, 1.45f, -(_e709));
}
let _e720 = phi_6740_;
let _e721 = (*p_6);
let _e722 = mrB;
if _e722 {
phi_6738_ = vec2<f32>((0.2f * clamp(((_e520 - 0.5f) * 0.78125f), 0f, 1f)), -0.07f);
} else {
phi_6738_ = vec2<f32>((0.19f * min(1f, (_e520 * 0.56179774f))), 0.06f);
}
let _e733 = phi_6738_;
(*p_6) = ((_e721 - _e733) / vec2(_e524));
let _e737 = sin(_e720);
let _e739 = cos(_e720);
let _e740 = vec3<f32>(0f, -(_e737), _e739);
let _e742 = mrB;
let _e743 = select(0.41f, 0.24f, _e742);
mrPx = (((8f * _e743) / _e519) / _e524);
let _e748 = given.uCue;
let _e751 = ((4f * _e748) * (1f - _e748));
let _e752 = mrB;
if _e752 {
phi_6741_ = vec3<f32>(0f, 0.3f, 0f);
} else {
let _e754 = given.uLoop;
phi_6741_ = vec3<f32>(((0.14f * sin((6.2831855f * _e754))) - (0.45f * _e751)), 1f, 0f);
}
let _e762 = phi_6741_;
mrC = _e762;
param_249 = vec3<f32>(0.49771574f, 0.7366193f, -0.4578985f);
let _e763 = mrRoll_f((&param_249));
let _e765 = normalize(cross(_e763, vec3<f32>(0f, 0f, 1f)));
let _e766 = cross(_e763, _e765);
mrF = transpose(mat3x3<f32>(_e765, _e766, _e763));
let _e779 = given.uTime;
mrTw = (2.5f + (0.25f * sin((_e779 * 0.04f))));
let _e786 = given.uOwn[4i];
if (_e786 != 0f) {
let _e791 = mrTw;
mrTw = (_e791 + (_e786 * select(2.5f, 5f, (_e786 > 0f))));
}
let _e794 = given.uTravel;
let _e797 = ((_e794 * 0.06f) + (_e779 * 0.012f));
mrTurn = (_e797 - (floor((_e797 / 6.2831855f)) * 6.2831855f));
let _e802 = mrB;
if _e802 {
let _e803 = (_e794 * 0.03f);
mrTurn = ((_e803 - (floor((_e803 / 6.2831855f)) * 6.2831855f)) + (0.3f * _e751));
}
let _e811 = mrC[1u];
let _e814 = (vec3<f32>(0f, _e811, 0f) - (_e740 * 8f));
ro_4 = _e814;
let _e816 = (*p_6)[0u];
let _e819 = (*p_6)[1u];
let _e824 = normalize((_e740 + ((vec3<f32>(_e816, 0f, 0f) + (vec3<f32>(0f, _e739, _e737) * _e819)) * _e743)));
rd_5 = _e824;
phi_5629_ = _e630;
if !(_e630) {
phi_5629_ = _e593;
}
let _e827 = phi_5629_;
if _e827 {
param_250 = _e814;
param_251 = _e824;
let _e828 = mrThings_f((&param_250), (&param_251));
th_2 = _e828;
let _e830 = th_2[3u];
phi_6753_ = vec3<f32>(0f, 0f, 0f);
if (_e830 < 1f) {
param_252 = _e814;
param_253 = _e824;
let _e832 = mrTable_f((&param_252), (&param_253));
phi_5656_ = _e593;
if _e593 {
let _e834 = rd_5[1u];
phi_5656_ = (_e834 < -0.01f);
}
let _e837 = phi_5656_;
phi_6754_ = _e832;
if _e837 {
let _e839 = ro_4[1u];
let _e841 = rd_5[1u];
let _e845 = (_e824 * vec3<f32>(1f, -1f, 1f));
let _e846 = mrB;
let _e849 = rd_5[1u];
param_254 = (_e814 - (_e824 * (_e839 / _e841)));
param_255 = _e845;
let _e857 = mrThings_f((&param_254), (&param_255));
m_1 = _e857;
param_256 = _e845;
param_257 = 0.3f;
param_258 = 0.06f;
let _e858 = mrRoom_f((&param_256), (&param_257), (&param_258));
let _e862 = m_1[3u];
phi_6754_ = (_e832 + (mix((_e858 * 0.35f), _e857.xyz, vec3(_e862)) * ((_e592 * select(1f, 0.55f, _e846)) * (0.07f + (0.6f * pow((1f - clamp(-(_e849), 0f, 1f)), 4f))))));
}
let _e868 = phi_6754_;
phi_6753_ = _e868;
}
let _e870 = phi_6753_;
let _e872 = th_2[3u];
phi_6755_ = mix(_e870, _e828.xyz, vec3(_e872));
} else {
let _e875 = mrB;
if _e875 {
let _e876 = mrC;
let _e878 = ((_e814 - _e876) * vec3<f32>(1f, 1.3513514f, 1f));
let _e879 = (_e824 * vec3<f32>(1f, 1.3513514f, 1f));
let _e880 = normalize(_e879);
let _e886 = mrPx;
param_259 = 0.8f;
param_260 = ((length((_e878 - (_e880 * dot(_e878, _e880)))) - 1f) / _e886);
let _e888 = mrIs_f((&param_259), (&param_260));
let _e889 = mrC;
param_261 = (_e814 - _e889);
param_262 = _e824;
param_263 = vec3<f32>(1f, 0.74f, 1f);
let _e891 = mrEgg_f((&param_261), (&param_262), (&param_263));
phi_6746_ = _e891.x;
if (_e891.x < 0f) {
phi_6746_ = (-(dot(_e878, _e879)) / dot(_e879, _e879));
}
let _e899 = phi_6746_;
let _e900 = mrPx;
let _e902 = mrPx;
let _e904 = ro_4[1u];
let _e906 = rd_5[1u];
let _e910 = (_e888 * smoothstep(-(_e900), _e902, (_e904 + (_e906 * _e899))));
phi_6749_ = vec3<f32>(0f, 0f, 0f);
if (_e910 < 1f) {
param_264 = _e814;
param_265 = _e824;
let _e912 = mrTable_f((&param_264), (&param_265));
phi_6749_ = _e912;
}
let _e914 = phi_6749_;
phi_6757_ = _e914;
if (_e910 > 0f) {
param_266 = _e814;
param_267 = _e824;
param_268 = _e899;
let _e916 = mrDome_f((&param_266), (&param_267), (&param_268));
phi_6757_ = mix(_e914, _e916, vec3(_e910));
}
let _e920 = phi_6757_;
phi_6756_ = _e920;
} else {
let _e921 = mrC;
let _e922 = (_e814 - _e921);
let _e923 = dot(_e922, _e824);
let _e926 = length((_e922 - (_e824 * _e923)));
let _e928 = mrPx;
param_269 = 0.7f;
param_270 = ((_e926 - 1f) / _e928);
let _e930 = mrIs_f((&param_269), (&param_270));
phi_6743_ = vec3<f32>(0f, 0f, 0f);
if (_e930 < 1f) {
param_271 = _e814;
param_272 = _e824;
let _e932 = mrTable_f((&param_271), (&param_272));
phi_6743_ = _e932;
}
let _e934 = phi_6743_;
phi_6758_ = _e934;
if (_e930 > 0f) {
param_273 = _e814;
param_274 = _e824;
param_275 = (-(_e923) - sqrt(max((1f - (_e926 * _e926)), 0f)));
let _e942 = mrBall_f((&param_273), (&param_274), (&param_275));
phi_6758_ = mix(_e934, _e942, vec3(_e930));
}
let _e946 = phi_6758_;
phi_6756_ = _e946;
}
let _e948 = phi_6756_;
phi_6755_ = _e948;
}
let _e950 = phi_6755_;
phi_6759_ = _e950;
if _e617 {
phi_6759_ = (_e950 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.62f, 0.7f, 0.85f), vec3(-(_e607))));
}
let _e956 = phi_6759_;
return pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e956, vec3<f32>(0f, 0f, 0f)) * -1.55f))), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_276: f32;
var phi_6780_: f32;
let _e477 = given.uStand[0u];
param_276 = _e477;
let _e478 = rot_f((&param_276));
let _e479 = (*p_7);
(*p_7) = (_e478 * _e479);
let _e483 = given.uBend[0u];
if (_e483 > 1.5f) {
let _e485 = (6.2831855f / _e483);
let _e486 = (*p_7);
let _e487 = length(_e486);
if (_e487 > 0.00001f) {
let _e490 = (*p_7)[1u];
let _e492 = (*p_7)[0u];
phi_6780_ = atan2(_e490, _e492);
} else {
phi_6780_ = 0f;
}
let _e495 = phi_6780_;
let _e502 = abs(((_e495 - (floor((_e495 / _e485)) * _e485)) - (3.1415927f / _e483)));
(*p_7) = (vec2<f32>(cos(_e502), sin(_e502)) * _e487);
}
let _e509 = given.uBend[1u];
let _e511 = (*p_7);
let _e512 = (*p_7);
let _e517 = (*p_7);
(*p_7) = (_e517 * max(0.2f, (1f + ((0.55f * _e509) * dot(_e511, _e512)))));
let _e521 = given.uBend[2u];
let _e524 = (*p_7)[1u];
let _e527 = given.uTime;
let _e531 = (*p_7)[1u];
let _e539 = (*p_7)[0u];
let _e544 = (*p_7)[0u];
let _e553 = (*p_7);
(*p_7) = (_e553 + (vec2<f32>((sin(((_e524 * 9f) + (_e527 * 0.53f))) + (0.6f * sin(((_e531 * 21f) - (_e527 * 0.71f))))), (sin(((_e539 * 8f) - (_e527 * 0.47f))) + (0.6f * sin(((_e544 * 19f) + (_e527 * 0.67f)))))) * (0.02f * _e521)));
let _e555 = (*p_7);
let _e558 = given.uStand[3u];
let _e562 = given.uStand;
return ((_e555 / vec2(_e558)) + _e562.yz);
}
fn main_1() {
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: vec3<f32>;
var param_280: vec2<f32>;
var param_281: vec3<f32>;
var param_282: f32;
var param_283: vec3<f32>;
var param_284: vec2<f32>;
var phi_6472_: vec2<f32>;
var phi_6473_: vec3<f32>;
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
phi_6472_ = _e505;
if _e508 {
param_277 = _e505;
let _e509 = worldStand_f((&param_277));
phi_6472_ = _e509;
}
let _e511 = phi_6472_;
param_278 = _e511;
let _e512 = render_f((&param_278));
let _e513 = max(_e512, vec3<f32>(0f, 0f, 0f));
phi_6473_ = _e513;
if _e508 {
param_279 = _e513;
param_280 = _e500;
let _e514 = worldColour_f((&param_279), (&param_280));
phi_6473_ = _e514;
}
let _e516 = phi_6473_;
param_281 = _e516;
let _e518 = given.uHue;
param_282 = _e518;
let _e519 = hueShift_f((&param_281), (&param_282));
param_283 = _e519;
let _e520 = grade_f((&param_283));
let _e522 = given.uTime;
param_284 = (_e494 + vec2((fract(_e522) * 91.7f)));
let _e527 = hash21_f((&param_284));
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
