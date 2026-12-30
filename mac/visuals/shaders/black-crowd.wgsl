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
var<private> bcPix: f32;
var<private> bcInk: vec3<f32>;
var<private> bcPaper: vec3<f32>;
var<private> bcHash: vec2<f32>;
var<private> bcHer: f32;
var<private> bcTopHat: f32;
var<private> bcTurn: f32;
var<private> bcSide: f32;
var<private> bcPale: f32;
var<private> bcLoad: f32;
var<private> bcW: f32;
var<private> bcGap: vec3<f32>;
var<private> bcBest: vec2<f32>;
var<private> bcBestQ: vec2<f32>;
var<private> bcBestId: vec2<f32>;
var<private> bcDeep: f32;
var<private> bcTall: f32;
var<private> bcVx: f32;
var<private> bcFrom: f32;
var<private> bcWash: vec3<f32>;
var<private> bcDay: f32;
var<private> bcNight: f32;
var<private> bcDark: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e460 = (*p);
(*p) = fract((_e460 * vec2<f32>(105.354f, 406.228f)));
let _e463 = (*p);
let _e464 = (*p);
let _e467 = (*p);
(*p) = (_e467 + vec2(dot(_e463, (_e464 + vec2<f32>(47.04f, 47.04f)))));
let _e471 = (*p)[0u];
let _e473 = (*p)[1u];
return fract((_e471 * _e473));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e460 = (*c);
let _e468 = (*c)[2u];
let _e472 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e460.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e472)) * _e468);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e462 = (*c_1);
let _e467 = (*c_1);
let _e473 = (*c_1)[2u];
let _e475 = (*c_1)[1u];
let _e478 = mix(vec4<f32>(_e462.z, _e462.y, -1f, 0.6666667f), vec4<f32>(_e467.y, _e467.z, 0f, -0.33333334f), vec4(step(_e473, _e475)));
q = _e478;
let _e481 = (*c_1)[0u];
let _e486 = (*c_1)[0u];
let _e491 = q[0u];
let _e492 = (*c_1)[0u];
r = mix(vec4<f32>(_e478.x, _e478.y, _e478.w, _e481), vec4<f32>(_e486, _e478.y, _e478.z, _e478.x), vec4(step(_e491, _e492)));
let _e497 = r[0u];
let _e499 = r[3u];
let _e501 = r[1u];
let _e503 = (_e497 - min(_e499, _e501));
let _e505 = r[2u];
let _e506 = r[3u];
let _e507 = r[1u];
let _e514 = r[0u];
let _e517 = r[0u];
return vec3<f32>(abs((_e505 + ((_e506 - _e507) / ((6f * _e503) + 0.000001f)))), (_e503 / (_e514 + 0.000001f)), _e517);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6620_: bool;
let _e464 = given.uCalm;
let _e465 = (_e464 <= 0f);
phi_6620_ = _e465;
if _e465 {
let _e467 = given.uPull;
phi_6620_ = (_e467 <= 0f);
}
let _e470 = phi_6620_;
if _e470 {
let _e471 = (*c_2);
return _e471;
}
let _e472 = (*c_2);
param = _e472;
let _e473 = gradeToHsv_f((&param));
h = _e473;
let _e475 = given.uArcMid;
let _e477 = given.uArcWide;
let _e479 = h[0u];
let _e487 = h[1u];
let _e490 = h[2u];
param_1 = vec3<f32>(fract((_e475 + (_e477 * sin((6.2831855f * (_e479 - 0.32f)))))), (_e487 * 0.9f), _e490);
let _e492 = gradeToRgb_f((&param_1));
let _e493 = (*c_2);
let _e495 = given.uPull;
(*c_2) = mix(_e493, _e492, vec3(_e495));
let _e498 = (*c_2);
let _e500 = (*c_2);
(*c_2) = mix(_e500, vec3(dot(_e498, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e464));
let _e504 = min(_e464, 0.5f);
let _e505 = (*c_2);
return ((_e505 * (1f - (0.2f * _e504))) + vec3((0.024f * _e504)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e461 = (*turn);
let _e462 = (_e461 * 6.2831855f);
let _e463 = cos(_e462);
let _e464 = (*c_3);
let _e466 = (*c_3);
let _e471 = (*c_3);
return (((_e464 * _e463) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e466) * sin(_e462))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e471)) * (1f - _e463)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e460 = (*c_4);
return dot(_e460, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6998_: f32;
var phi_6999_: vec3<f32>;
var phi_7000_: f32;
let _e464 = (*c_5);
let _e468 = given.uTouch[0u];
(*c_5) = (min(_e464, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e468)));
let _e472 = (*c_5);
let _e475 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e472, vec3((1f + (select(1.1f, 0.7f, (_e475 < 0f)) * _e475)))), vec3<f32>(0f, 0f, 0f));
let _e483 = (*c_5);
param_2 = _e483;
let _e484 = worldLight_f((&param_2));
let _e487 = given.uTouch[3u];
phi_6998_ = _e484;
if (_e487 > 0f) {
let _e489 = (*c_5);
(*c_5) = max((_e489 + vec3((_e487 * (1f - (2f * min(_e484, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e497 = (*c_5);
param_3 = _e497;
let _e498 = worldLight_f((&param_3));
phi_6998_ = _e498;
}
let _e500 = phi_6998_;
let _e502 = given.uToned;
if (_e502 > 0f) {
let _e504 = clamp(_e500, 0f, 1f);
if (_e504 < 0.5f) {
let _e508 = given.uTones[0i];
let _e511 = given.uTones[1i];
phi_6999_ = mix(_e508, _e511, vec3(smoothstep(0f, 0.5f, _e504)));
} else {
let _e517 = given.uTones[1i];
let _e520 = given.uTones[2i];
phi_6999_ = mix(_e517, _e520, vec3(smoothstep(0.5f, 1f, _e504)));
}
let _e525 = phi_6999_;
let _e526 = (*c_5);
(*c_5) = mix(_e526, _e525, vec3(_e502));
}
let _e529 = (*c_5);
param_4 = _e529;
let _e530 = worldLight_f((&param_4));
let _e532 = (*c_5);
let _e535 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e530), _e532, vec3((1f + (select(1.2f, 1f, (_e535 < 0f)) * _e535)))), vec3<f32>(0f, 0f, 0f));
let _e545 = given.uMist[3u];
if (_e545 > 0f) {
let _e548 = (*p_1)[1u];
let _e550 = clamp((0.5f + _e548), 0f, 1f);
let _e552 = given.uMistFrom;
if (_e552 < 0f) {
phi_7000_ = mix(1f, (1f - _e550), -(_e552));
} else {
phi_7000_ = mix(1f, _e550, _e552);
}
let _e559 = phi_7000_;
let _e560 = (*c_5);
let _e562 = given.uMist;
(*c_5) = mix(_e560, _e562.xyz, vec3(clamp((_e545 * mix(1f, (1.4f * _e559), abs(_e552))), 0f, 1f)));
}
let _e571 = (*c_5);
let _e573 = given.uEdge;
let _e574 = (*p_1);
return (_e571 * (1f - (_e573 * smoothstep(0.3f, 1.05f, length((_e574 * vec2<f32>(0.8f, 1.1f)))))));
}
fn bcCut_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e461 = (*w);
let _e463 = (*w);
let _e464 = (*d);
return smoothstep(-(_e461), _e463, -(_e464));
}
fn bcDash_f(g: ptr<function, vec2<f32>>, on: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: f32;
var param_8: f32;
let _e467 = (*g);
let _e468 = floor(_e467);
let _e472 = (_e468 - (floor((_e468 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
let _e473 = (*g);
f = (fract(_e473) - vec2<f32>(0.5f, 0.5f));
param_5 = (_e472 + vec2<f32>(7f, 7f));
let _e477 = hash21_f((&param_5));
let _e478 = (*on);
if (_e477 >= _e478) {
return 0f;
}
let _e480 = (*on);
let _e483 = clamp(((_e480 - _e477) * 5f), 0f, 1f);
let _e485 = f[0u];
param_6 = (_e472 + vec2<f32>(19f, 19f));
let _e487 = hash21_f((&param_6));
let _e495 = ((_e485 + (0.3f * (_e487 - 0.5f))) / (0.2f + (0.25f * fract((_e477 * 37f)))));
let _e497 = f[1u];
param_7 = (abs(((_e497 + (0.5f * (fract((_e477 * 91f)) - 0.5f))) + (0.08f * _e495))) - ((0.16f * _e483) * (1f - (_e495 * _e495))));
let _e511 = (*aa);
param_8 = _e511;
let _e512 = bcCut_f((&param_7), (&param_8));
return ((_e512 * step(abs(_e495), 1f)) * step(0.001f, _e483));
}
fn bcEgg_f(p_2: ptr<function, vec2<f32>>, r_1: ptr<function, vec2<f32>>) -> f32 {
let _e461 = (*p_2);
let _e462 = (*r_1);
let _e467 = (*r_1)[0u];
let _e469 = (*r_1)[1u];
return ((length((_e461 / _e462)) - 1f) * min(_e467, _e469));
}
fn bcRich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e461 = (*c_6);
let _e464 = (*c_6);
let _e465 = (*k);
return max(mix(vec3(dot(_e461, vec3<f32>(0.3f, 0.59f, 0.11f))), _e464, vec3(_e465)), vec3<f32>(0f, 0f, 0f));
}
fn bcOn_f(d_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
let _e462 = (*d_1);
param_9 = _e462;
let _e463 = bcPix;
param_10 = _e463;
let _e464 = bcCut_f((&param_9), (&param_10));
return _e464;
}
fn bcBare_f(c_7: ptr<function, vec3<f32>>, d_2: ptr<function, f32>) {
var param_11: f32;
let _e462 = (*c_7);
let _e463 = bcPaper;
let _e464 = (*d_2);
param_11 = _e464;
let _e465 = bcOn_f((&param_11));
(*c_7) = mix(_e462, _e463, vec3(_e465));
return;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e460 = (*n);
return fract((sin((_e460 * 127.1f)) * 43758.547f));
}
fn bcSteam_f(p_3: ptr<function, vec2<f32>>, from_: ptr<function, vec2<f32>>, big: ptr<function, f32>) -> f32 {
var param_12: f32;
var phi_6896_: f32;
var phi_6895_: i32;
var local: f32;
var local_1: f32;
let _e464 = given.uTime;
let _e465 = (_e464 * 0.05f);
let _e466 = floor(_e465);
phi_6896_ = 1000f;
phi_6895_ = 0i;
loop {
let _e468 = phi_6896_;
let _e470 = phi_6895_;
local = _e468;
if (_e470 < 10i) {
let _e472 = f32(_e470);
let _e474 = ((_e472 + _e465) - _e466);
let _e475 = (_e474 * 0.1f);
let _e476 = (_e472 - _e466);
param_12 = ((_e476 - (floor((_e476 / 1000f)) * 1000f)) + 1400f);
let _e482 = hash11_f((&param_12));
let _e483 = (*from_);
let _e485 = bcW;
let _e497 = (*p_3);
let _e506 = (*big);
local_1 = min(_e468, (length(((_e497 - (_e483 + vec2<f32>(((_e474 * -0.125f) * _e485), (((0.15f * min(_e475, 0.3f)) - (_e474 * 0.007f)) + ((0.12f * (_e482 - 0.5f)) * _e475))))) * vec2<f32>(0.8f, 1f))) - (((0.03f + ((_e474 * 0.014f) * (0.55f + (0.9f * _e482)))) * _e506) * (1f - smoothstep(0.85f, 1f, _e475)))));
continue;
} else {
break;
}
continuing {
let _e518 = local_1;
phi_6896_ = _e518;
phi_6895_ = (_e470 + 1i);
}
}
let _e515 = local;
return _e515;
}
fn bcBlack_f(c_8: ptr<function, vec3<f32>>, d_3: ptr<function, f32>) {
var param_13: f32;
let _e462 = (*c_8);
let _e463 = bcInk;
let _e464 = (*d_3);
param_13 = _e464;
let _e465 = bcOn_f((&param_13));
(*c_8) = mix(_e462, _e463, vec3(_e465));
return;
}
fn bcRip_f(x: ptr<function, f32>) -> f32 {
let _e460 = (*x);
let _e462 = (*x);
return (0.5f + (0.25f * (sin(_e460) + sin(((_e462 * 2.3f) + 1f)))));
}
fn bcOf_f(c_9: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) -> vec3<f32> {
let _e461 = bcPaper;
let _e462 = (*c_9);
let _e463 = (*k_1);
return (_e461 * mix(vec3<f32>(1f, 1f, 1f), _e462, vec3(_e463)));
}
fn bcSky_f(c_10: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>, low: ptr<function, f32>, out: ptr<function, f32>) -> vec3<f32> {
var param_14: f32;
var param_15: f32;
var param_16: f32;
let _e467 = (*p_4)[1u];
let _e470 = (*p_4)[0u];
let _e472 = (*p_4)[1u];
param_14 = ((_e470 * 6f) + (_e472 * 21f));
let _e475 = bcRip_f((&param_14));
let _e479 = given.uTone;
let _e482 = (*low);
let _e483 = (*low);
let _e485 = (*p_4)[1u];
let _e488 = bcDay;
let _e492 = bcNight;
let _e495 = (*c_10);
let _e496 = (*c_10);
let _e497 = bcWash;
let _e498 = bcWash;
let _e500 = bcNight;
let _e508 = bcPix;
param_15 = (abs((fract(((_e467 * 62f) + (1.4f * _e475))) - 0.5f)) - ((mix(0.14f, (0.62f - (0.1f * _e479)), smoothstep(_e482, (_e483 + 0.27f), _e485)) * (1f - (0.95f * _e488))) + (0.4f * _e492)));
param_16 = (62f * _e508);
let _e510 = bcCut_f((&param_15), (&param_16));
let _e511 = (*out);
return mix(_e495, (_e496 * mix(_e497, (_e498 * 0.4f), vec3(_e500))), vec3((_e510 * (1f - _e511))));
}
fn bcGouge_f(c_11: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, D: ptr<function, f32>) -> vec3<f32> {
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
let _e468 = (*D);
let _e470 = log2(max(_e468, 0.0001f));
let _e471 = (*c_11);
let _e472 = (*c_11);
let _e473 = bcWash;
let _e476 = (*p_5)[0u];
let _e477 = (*D);
let _e483 = given.uPad;
param_17 = vec2<f32>(((_e476 / _e477) * 1.5f), (_e470 * 11f));
param_18 = (0.08f + (0.4f * _e483));
param_19 = 0.06f;
let _e486 = bcDash_f((&param_17), (&param_18), (&param_19));
(*c_11) = mix(_e471, (_e472 * _e473), vec3((0.8f * _e486)));
let _e490 = (*c_11);
let _e491 = bcInk;
let _e492 = (*p_5)[0u];
let _e493 = (*D);
let _e500 = given.uTexture;
param_20 = vec2<f32>(((_e492 / _e493) * 6f), ((_e470 * 22f) + 3f));
param_21 = (0.02f + (0.32f * _e500));
param_22 = 0.12f;
let _e503 = bcDash_f((&param_20), (&param_21), (&param_22));
return mix(_e490, _e491, vec3(_e503));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_393_: bool;
var phi_400_: bool;
var phi_407_: bool;
let _e461 = (*uv)[0u];
let _e462 = (_e461 < 0f);
phi_393_ = _e462;
if !(_e462) {
let _e464 = (*uv)[0u];
phi_393_ = (_e464 > 1f);
}
let _e467 = phi_393_;
phi_400_ = _e467;
if !(_e467) {
let _e470 = (*uv)[1u];
phi_400_ = (_e470 < 0f);
}
let _e473 = phi_400_;
phi_407_ = _e473;
if !(_e473) {
let _e476 = (*uv)[1u];
phi_407_ = (_e476 > 1f);
}
let _e479 = phi_407_;
if _e479 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e480 = (*uv);
let _e481 = textureSample(uMapT, uMapS, _e480);
return _e481;
}
fn bcTint_f(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var m: vec4<f32>;
var param_23: vec2<f32>;
var param_24: vec3<f32>;
var param_25: f32;
let _e464 = (*uv_1);
param_23 = clamp(_e464, vec2<f32>(0f, 0f), vec2<f32>(1f, 1f));
let _e466 = piece_f((&param_23));
m = _e466;
let _e469 = m[0u];
let _e471 = m[1u];
let _e473 = m[2u];
param_24 = (_e466.xyz / vec3(max(max(_e469, max(_e471, _e473)), 0.05f)));
param_25 = 0.8f;
let _e479 = bcRich_f((&param_24), (&param_25));
let _e481 = m[3u];
return vec4<f32>(_e479.x, _e479.y, _e479.z, clamp((_e481 * 1.4f), 0f, 1f));
}
fn bcUnder_f(acc: ptr<function, vec4<f32>>, c_12: ptr<function, vec3<f32>>, a: ptr<function, f32>) {
let _e463 = (*acc)[3u];
let _e465 = (*a);
let _e467 = (*c_12);
let _e473 = (*acc);
(*acc) = (_e473 + (vec4<f32>(_e467.x, _e467.y, _e467.z, 1f) * ((1f - _e463) * _e465)));
return;
}
fn bcFlash_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var phi_6806_: bool;
var phi_6807_: f32;
let _e462 = given.uOwn[7i];
phi_6806_ = (_e462 < 0f);
loop {
let _e465 = phi_6806_;
if _e465 {
let _e467 = (*p_6)[0u];
let _e469 = given.uVar;
if (_e469 < 0.5f) {
let _e471 = (*p_6)[0u];
phi_6807_ = -(abs(_e471));
} else {
let _e474 = (*p_6)[0u];
phi_6807_ = (abs(_e474) - 0.5f);
}
let _e478 = phi_6807_;
(*p_6)[0u] = mix(_e467, _e478, max(-(_e462), 0f));
continue;
} else {
break;
}
continuing {
phi_6806_ = false;
}
}
let _e482 = (*p_6);
let _e483 = bcGap;
let _e486 = max(_e462, 0f);
let _e494 = given.uOwn[1i];
let _e496 = max(abs(_e462), -(_e494));
let _e499 = (((_e482 - _e483.xy) + (vec2<f32>((-0.2f * _e486), (0.18f + (0.3f * _e486))) * _e496)) * vec2<f32>(1f, 0.55f));
let _e501 = bcGap[2u];
let _e502 = dot(_e499, _e499);
return (_e501 * exp(((_e502 * -60f) * exp2((((0.8f * max(-(_e462), 0f)) - (1.4f * _e486)) - (1.8f * _e496))))));
}
fn bcBox_f(p_7: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
let _e463 = (*p_7);
let _e465 = (*b);
let _e467 = (*r_2);
let _e469 = ((abs(_e463) - _e465) + vec2(_e467));
q_1 = _e469;
let _e473 = q_1[0u];
let _e475 = q_1[1u];
let _e479 = (*r_2);
return ((length(max(_e469, vec2<f32>(0f, 0f))) + min(max(_e473, _e475), 0f)) - _e479);
}
fn bcParcel_f(q_2: ptr<function, vec2<f32>>) -> f32 {
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
let _e463 = (*q_2);
let _e464 = bcSide;
param_26 = (_e463 - vec2<f32>((0.16f * _e464), 0.34f));
param_27 = vec2<f32>(0.075f, 0.062f);
param_28 = 0.008f;
let _e468 = bcBox_f((&param_26), (&param_27), (&param_28));
let _e469 = bcLoad;
return (_e468 + step(0.22f, _e469));
}
fn bcSeg_f(p_8: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
let _e463 = (*b_1);
let _e464 = (*a_1);
let _e465 = (_e463 - _e464);
let _e466 = (*p_8);
let _e467 = (*a_1);
let _e468 = (_e466 - _e467);
let _e477 = (*r_3);
return (length((_e468 - (_e465 * clamp((dot(_e468, _e465) / max(dot(_e465, _e465), 0.000001f)), 0f, 1f)))) - _e477);
}
fn bcMarks_f(q_3: ptr<function, vec2<f32>>, d_4: ptr<function, f32>, fine: ptr<function, f32>, deep: ptr<function, f32>) -> vec2<f32> {
var c_13: vec2<f32>;
var f_1: vec2<f32>;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var phi_6798_: f32;
var phi_6795_: bool;
var phi_6799_: f32;
var phi_6797_: f32;
var phi_6796_: bool;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e500 = (*fine);
let _e504 = given.uCue;
let _e507 = (max(0.006f, (0.7f * _e500)) * (1f + (2f * _e504)));
let _e509 = bcHash[1u];
let _e510 = (*deep);
let _e516 = clamp(((((_e509 - (0.75f * _e510)) * 8f) + 0.2f) + _e504), 0f, 1f);
let _e518 = (*q_3)[0u];
let _e519 = bcSide;
let _e520 = (_e518 * _e519);
let _e522 = (*q_3)[1u];
phi_6798_ = 0f;
phi_6795_ = (_e522 > 0.64f);
loop {
let _e525 = phi_6798_;
let _e527 = phi_6795_;
local_6 = _e525;
if _e527 {
let _e528 = (*q_3);
c_13 = (_e528 - vec2<f32>(0f, 0.845f));
let _e532 = c_13[1u];
let _e533 = vec2<f32>((_e520 - 0.013f), _e532);
f_1 = _e533;
let _e534 = bcHer;
let _e535 = step(_e534, 0.5f);
let _e536 = bcTurn;
let _e537 = step(0.36f, _e536);
let _e539 = bcHash[0u];
let _e542 = c_13[1u];
param_29 = (abs((_e542 - 0.062f)) - 0.008f);
let _e546 = (*fine);
param_30 = _e546;
let _e547 = bcCut_f((&param_29), (&param_30));
param_31 = (_e533 + vec2<f32>(0f, 0.014f));
param_32 = vec2<f32>(0.042f, 0.053f);
let _e549 = bcEgg_f((&param_31), (&param_32));
let _e550 = c_13[1u];
let _e553 = c_13[1u];
param_33 = max(_e549, max((_e550 - 0.022f), ((mix(-0.2f, -0.03f, (step(_e539, 0.4f) * _e535)) - _e553) - ((4f * _e520) * _e520))));
let _e560 = (*fine);
param_34 = _e560;
let _e561 = bcCut_f((&param_33), (&param_34));
let _e563 = f_1[0u];
let _e566 = c_13[1u];
param_35 = _e533;
param_36 = vec2<f32>(0.004f, 0f);
param_37 = vec2<f32>(0.011f, -0.022f);
param_38 = 0.003f;
let _e571 = bcSeg_f((&param_35), (&param_36), (&param_37), (&param_38));
param_39 = (_e533 - vec2<f32>(0f, -0.034f));
param_40 = ((vec2<f32>(0.022f, 0.0065f) * _e535) + vec2<f32>(0.0005f, 0.0005f));
let _e576 = bcEgg_f((&param_39), (&param_40));
param_41 = min(min((length(vec2<f32>((abs(_e563) - 0.015f), (_e566 * 1.4f))) - 0.006f), _e571), _e576);
let _e578 = (*fine);
param_42 = _e578;
let _e579 = bcCut_f((&param_41), (&param_42));
let _e580 = (*fine);
let _e586 = bcHash[1u];
let _e590 = (*q_3)[0u];
let _e592 = (*q_3)[1u];
let _e596 = (*q_3)[1u];
param_43 = max((abs(_e590) - (0.42f * (_e592 - 0.66f))), (abs((_e596 - 0.71f)) - 0.045f));
let _e601 = (*fine);
param_44 = _e601;
let _e602 = bcCut_f((&param_43), (&param_44));
let _e605 = bcHash[0u];
let _e608 = (*d_4);
let _e612 = (*d_4);
param_45 = (_e612 + 0.013f);
let _e614 = (*fine);
param_46 = _e614;
let _e615 = bcCut_f((&param_45), (&param_46));
let _e618 = bcPale;
let _e620 = (*q_3)[1u];
local_4 = max(max((_e561 * (_e537 * (1f - (_e579 * step(_e580, 0.02f))))), (((step(0.5f, _e586) * _e535) * _e537) * _e602)), (mix((((step(0.6f, _e605) * _e535) * step(_e608, -0.008f)) * _e547), (_e615 * (1f - _e547)), _e618) * step(0.885f, _e620)));
continue;
} else {
break;
}
continuing {
let _e740 = local_4;
phi_6798_ = _e740;
phi_6795_ = false;
}
}
let _e624 = (*q_3)[1u];
phi_6799_ = 0f;
let _e747 = local_6;
phi_6797_ = _e747;
phi_6796_ = (_e624 < 0.79f);
loop {
let _e627 = phi_6799_;
let _e629 = phi_6797_;
let _e631 = phi_6796_;
local_2 = _e629;
local_3 = _e627;
if _e631 {
let _e632 = (*q_3)[1u];
let _e635 = clamp(((_e632 - 0.4f) * 3.5714285f), 0f, 1f);
let _e636 = (*q_3)[1u];
let _e639 = bcHash[0u];
let _e646 = (_e516 * clamp((1f - (abs(((_e636 - 0.3f) - (0.4f * _e639))) * 5f)), 0f, 1f));
let _e660 = (*d_4);
let _e666 = (*q_3)[0u];
let _e671 = (*q_3)[1u];
param_47 = min(((abs(((_e520 + 0.075f) - ((0.05f * _e635) * _e635))) - ((((_e516 * _e507) * 4f) * _e635) * (1f - _e635))) + step(_e635, 0f)), ((((abs((_e660 + 0.02f)) - ((_e507 * 1.3f) * _e646)) + step(_e666, 0.02f)) + step(_e646, 0.1f)) + step(_e671, 0.22f)));
let _e675 = (*fine);
param_48 = _e675;
let _e676 = bcCut_f((&param_47), (&param_48));
let _e678 = (*q_3);
let _e679 = bcSide;
param_49 = (_e678 - vec2<f32>((0.02f * _e679), 0.5f));
param_50 = vec2<f32>(0.085f, 0.048f);
let _e683 = bcEgg_f((&param_49), (&param_50));
let _e684 = (*q_3)[0u];
param_51 = max(_e683, (0.004f - (abs((fract((_e684 * 26f)) - 0.5f)) * 0.04f)));
let _e692 = (*fine);
param_52 = _e692;
let _e693 = bcCut_f((&param_51), (&param_52));
let _e694 = bcHer;
let _e695 = bcHash[0u];
let _e699 = bcTurn;
let _e703 = (*q_3);
param_53 = _e703;
let _e704 = bcParcel_f((&param_53));
let _e708 = (*q_3)[1u];
param_54 = max((_e704 + 0.014f), (0.004f - min(abs((_e520 - 0.16f)), abs((_e708 - 0.34f)))));
let _e714 = (*fine);
param_55 = _e714;
let _e715 = bcCut_f((&param_54), (&param_55));
let _e718 = (*q_3)[0u];
let _e719 = (*q_3)[1u];
param_56 = vec2<f32>(_e718, ((_e719 - 0.752f) - (0.1f * _e520)));
param_57 = vec2<f32>(0.075f, 0.03f);
param_58 = 0.01f;
let _e724 = bcBox_f((&param_56), (&param_57), (&param_58));
let _e726 = (*q_3)[1u];
param_59 = vec2<f32>((_e520 - 0.055f), (_e726 - 0.62f));
param_60 = vec2<f32>(0.02f, 0.13f);
param_61 = 0.01f;
let _e729 = bcBox_f((&param_59), (&param_60), (&param_61));
param_62 = min(_e724, _e729);
let _e731 = (*fine);
param_63 = _e731;
let _e732 = bcCut_f((&param_62), (&param_63));
local_5 = _e732;
local_7 = mix(max(max(_e629, _e676), ((_e693 * step(0.5f, min(_e694, _e695))) * step(0.36f, _e699))), _e715, step(_e704, 0f));
continue;
} else {
break;
}
continuing {
let _e744 = local_5;
phi_6799_ = _e744;
let _e749 = local_7;
phi_6797_ = _e749;
phi_6796_ = false;
}
}
let _e734 = local_2;
let _e736 = local_3;
return vec2<f32>(_e734, _e736);
}
fn bcPrint_f(q_4: ptr<function, vec2<f32>>, d_5: ptr<function, f32>, fine_1: ptr<function, f32>, p_9: ptr<function, vec2<f32>>, red: ptr<function, f32>, deep_1: ptr<function, f32>) -> vec3<f32> {
var m_1: vec2<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var phi_6808_: bool;
var phi_6810_: vec3<f32>;
var phi_6809_: bool;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
m_1 = vec2<f32>(0f, 0f);
let _e481 = (*fine_1);
phi_6808_ = (_e481 < 0.06f);
loop {
let _e484 = phi_6808_;
if _e484 {
let _e485 = (*q_4);
param_64 = _e485;
let _e486 = (*d_5);
param_65 = _e486;
let _e487 = (*fine_1);
param_66 = _e487;
let _e488 = (*deep_1);
param_67 = _e488;
let _e489 = bcMarks_f((&param_64), (&param_65), (&param_66), (&param_67));
let _e490 = (*fine_1);
m_1 = (_e489 * (1f - smoothstep(0.03f, 0.06f, _e490)));
continue;
} else {
break;
}
continuing {
phi_6808_ = false;
}
}
let _e495 = (*q_4)[0u];
let _e497 = (*q_4)[1u];
let _e506 = m_1[0u];
let _e507 = (*d_5);
param_68 = (_e507 + 0.02f);
let _e509 = (*fine_1);
param_69 = _e509;
let _e510 = bcCut_f((&param_68), (&param_69));
let _e511 = (*p_9);
param_70 = _e511;
let _e512 = bcFlash_f((&param_70));
let _e518 = (*q_4)[1u];
m_1[0u] = max(_e506, ((_e510 * smoothstep(-0.12f, 0.12f, (((_e512 * 1.4f) - 0.1f) - (abs((fract(((_e495 + (0.35f * _e497)) * 9f)) - 0.5f)) * 2f)))) * step(_e518, 0.79f)));
let _e522 = bcPaper;
let _e523 = bcPaper;
let _e526 = given.uKind[3i];
param_71 = _e526;
param_72 = 0.8f;
let _e527 = bcRich_f((&param_71), (&param_72));
let _e530 = given.uPhrase;
let _e534 = bcPale;
let _e536 = (*q_4)[1u];
let _e541 = bcInk;
let _e544 = given.uOwn[7i];
phi_6810_ = _e541;
phi_6809_ = (_e544 > 0f);
loop {
let _e547 = phi_6810_;
let _e549 = phi_6809_;
local_8 = _e547;
if _e549 {
let _e550 = bcLoad;
let _e552 = floor((_e550 * 6f));
let _e557 = given.uKind[i32(min(_e552, 4f))];
param_73 = _e557;
param_74 = 0.75f;
let _e558 = bcRich_f((&param_73), (&param_74));
let _e559 = bcPaper;
let _e561 = (_e558 * mix(vec3<f32>(1f, 1f, 1f), _e559, vec3<f32>(0.6f, 0.6f, 0.6f)));
let _e563 = bcLoad;
let _e569 = bcInk;
let _e570 = max(_e544, 0f);
let _e573 = (*d_5);
param_75 = (_e573 + 0.016f);
let _e575 = (*fine_1);
param_76 = _e575;
let _e576 = bcCut_f((&param_75), (&param_76));
let _e578 = (*q_4)[1u];
let _e583 = bcPaper;
let _e586 = (*d_5);
param_77 = (_e586 + 0.016f);
let _e588 = (*fine_1);
param_78 = _e588;
let _e589 = bcCut_f((&param_77), (&param_78));
let _e591 = (*q_4)[1u];
local_9 = mix(mix(_e569, mix(_e561, (_e561 * 0.55f), vec3(step(0.5f, fract((_e563 * 6f))))), vec3((((_e570 * step(_e552, 4.5f)) * _e576) * step(_e578, 0.79f)))), _e583, vec3((((_e570 * step(4.5f, _e552)) * _e589) * step(_e591, 0.79f))));
continue;
} else {
break;
}
continuing {
let _e613 = local_9;
phi_6810_ = _e613;
phi_6809_ = false;
}
}
let _e596 = m_1[0u];
let _e599 = local_8;
let _e602 = m_1[1u];
let _e603 = bcLoad;
let _e606 = (*red);
return mix(mix(_e599, mix(_e522, (_e523 * _e527), vec3((((0.6f * clamp((_e530 * 1.3f), 0f, 1f)) * _e534) * step(0.86f, _e536)))), vec3(_e596)), vec3<f32>(0.74f, 0.16f, 0.12f), vec3(((_e602 * smoothstep(0.72f, 0.76f, _e603)) * _e606)));
}
fn hash22_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_79: vec2<f32>;
var param_80: vec2<f32>;
let _e462 = (*p_10);
param_79 = _e462;
let _e463 = hash21_f((&param_79));
let _e464 = (*p_10);
param_80 = ((_e464 + vec2(_e463)) + vec2<f32>(17.3f, 17.3f));
let _e468 = hash21_f((&param_80));
return vec2<f32>(_e463, _e468);
}
fn bcWho_f(id: ptr<function, vec2<f32>>) {
var a_2: vec2<f32>;
var param_81: vec2<f32>;
let _e462 = (*id);
param_81 = (_e462 + vec2<f32>(3.7f, 3.7f));
let _e464 = hash22_f((&param_81));
a_2 = _e464;
bcHash = fract((_e464.yx * vec2<f32>(57.3f, 91.7f)));
let _e469 = a_2[0u];
let _e472 = given.uOwn[2i];
bcHer = smoothstep(0.42f, 0.58f, (_e469 + (0.55f * _e472)));
let _e476 = a_2[0u];
bcTopHat = smoothstep(0.45f, 0.55f, ((fract((_e476 * 37f)) + 0.1f) - (0.4f * _e472)));
let _e484 = a_2[1u];
bcTurn = _e484;
let _e485 = a_2[0u];
bcSide = select(1f, -1f, (fract((_e485 * 17f)) < 0.5f));
let _e491 = given.uCue;
let _e492 = a_2[1u];
let _e499 = given.uPhrase;
bcPale = max(_e491, (1f - smoothstep(0.28f, 0.36f, ((fract((_e492 * 23f)) - (0.6f * max(_e472, 0f))) - (0.3f * _e499)))));
let _e505 = a_2[1u];
bcLoad = fract((_e505 * 41f));
return;
}
fn bcHatOnly_f(q_5: ptr<function, vec2<f32>>) -> f32 {
var c_14: vec2<f32>;
var k_2: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
let _e470 = (*q_5);
let _e471 = (_e470 - vec2<f32>(0f, 0.845f));
c_14 = _e471;
let _e474 = given.uOwn[2i];
let _e478 = bcTopHat;
let _e480 = bcHer;
let _e481 = mix(mix(0.034f, (0.066f - (0.04f * min(_e474, 0f))), _e478), 0.03f, _e480);
let _e482 = bcHer;
let _e485 = c_14[0u];
let _e486 = bcSide;
let _e489 = bcHash[0u];
let _e492 = c_14[1u];
let _e496 = c_14[1u];
let _e499 = vec2<f32>((_e485 - (((0.1f * _e486) * _e489) * (_e492 - 0.1f))), ((_e496 - 0.042f) - _e481));
k_2 = _e499;
let _e501 = k_2[1u];
let _e503 = bcTopHat;
let _e507 = bcTopHat;
param_82 = _e499;
param_83 = vec2<f32>((0.056f + ((0.1f * _e501) * _e503)), _e481);
param_84 = min(_e481, mix(0.034f, 0.008f, (_e507 * (1f - _e482))));
let _e511 = bcBox_f((&param_82), (&param_83), (&param_84));
let _e512 = c_14[1u];
let _e514 = bcHash[0u];
let _e517 = c_14[0u];
let _e519 = bcSide;
let _e522 = c_14[0u];
let _e524 = c_14[0u];
let _e526 = bcHer;
let _e531 = c_14[0u];
let _e533 = bcHer;
param_85 = vec2<f32>(_e531, (((_e512 - 0.045f) - ((((0.12f * _e514) - 0.04f) * _e517) * _e519)) - (((1.2f * _e522) * _e524) * (1f - (1.9f * _e526)))));
param_86 = vec2<f32>(mix(0.082f, 0.135f, _e533), 0.011f);
param_87 = 0.01f;
let _e536 = bcBox_f((&param_85), (&param_86), (&param_87));
let _e538 = bcSide;
let _e540 = bcSide;
let _e545 = bcSide;
let _e550 = bcHer;
let _e553 = bcHash[1u];
param_88 = (mat2x2<f32>(vec2<f32>(0.88f, (0.48f * _e538)), vec2<f32>((-0.48f * _e540), 0.88f)) * (_e471 - vec2<f32>((0.06f * _e545), 0.1f)));
param_89 = (((vec2<f32>(0.075f, 0.034f) * _e550) * (0.4f + _e553)) + vec2<f32>(0.002f, 0.002f));
let _e557 = bcEgg_f((&param_88), (&param_89));
return min(min(_e511, _e536), _e557);
}
fn bcCoat_f(y: ptr<function, f32>) -> f32 {
let _e460 = (*y);
let _e463 = clamp(((0.52f - _e460) * 1.923077f), 0f, 1f);
let _e464 = (*y);
let _e470 = (*y);
let _e478 = (*y);
let _e482 = (*y);
let _e485 = clamp(((_e482 - 0.64f) * 6.6666665f), 0f, 1f);
let _e486 = bcHer;
return (mix(((0.1f + (0.045f * clamp((1.25f - (2.5f * _e464)), 0f, 1f))) + (0.035f * smoothstep(0.45f, 0.64f, _e470))), ((0.06f + ((0.15f * _e463) * sqrt(_e463))) + (0.09f * smoothstep(0.5f, 0.65f, _e478))), _e486) * (1f - (_e485 * _e485)));
}
fn bcPerson_f(q_6: ptr<function, vec2<f32>>) -> f32 {
var param_90: f32;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var phi_6794_: f32;
var phi_6791_: bool;
var phi_6793_: f32;
var phi_6792_: bool;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
let _e470 = (*q_6)[1u];
param_90 = _e470;
let _e471 = bcCoat_f((&param_90));
let _e472 = (*q_6)[1u];
let _e474 = ((_e472 - 0.5f) * 6.6666665f);
let _e476 = bcHash[0u];
let _e477 = (0.05f * _e476);
let _e480 = bcHash[1u];
let _e483 = (*q_6)[0u];
let _e485 = bcSide;
let _e495 = bcHer;
let _e497 = (*q_6)[0u];
let _e499 = bcHash[0u];
let _e505 = (*q_6)[0u];
let _e509 = (*q_6)[1u];
let _e512 = (*q_6)[1u];
let _e515 = (*q_6);
param_91 = _e515;
let _e516 = bcParcel_f((&param_91));
let _e518 = (*q_6)[1u];
phi_6794_ = min(max(max(((abs(_e505) - (_e471 + (((0.05f * _e480) * clamp((0.5f + ((9f * _e483) * _e485)), 0f, 1f)) * clamp((1f - (_e474 * _e474)), 0f, 1f)))) * 0.85f), ((mix(0.15f, 0.015f, _e495) + (0.012f * sin(((_e497 * 34f) + (6f * _e499))))) - _e509)), (_e512 - 0.79f)), _e516);
phi_6791_ = (_e518 < 0.25f);
loop {
let _e521 = phi_6794_;
let _e523 = phi_6791_;
local_12 = _e521;
if _e523 {
let _e524 = (*q_6)[0u];
let _e526 = (*q_6)[1u];
param_92 = vec2<f32>(abs(_e524), _e526);
param_93 = vec2<f32>(0.05f, 0.2f);
param_94 = vec2<f32>((_e477 + 0.08f), 0.015f);
param_95 = 0.024f;
let _e530 = bcSeg_f((&param_92), (&param_93), (&param_94), (&param_95));
local_11 = min(_e521, _e530);
continue;
} else {
break;
}
continuing {
let _e549 = local_11;
phi_6794_ = _e549;
phi_6791_ = false;
}
}
let _e532 = (*q_6)[1u];
let _e553 = local_12;
phi_6793_ = _e553;
phi_6792_ = (_e532 > 0.7f);
loop {
let _e535 = phi_6793_;
let _e537 = phi_6792_;
local_10 = _e535;
if _e537 {
let _e538 = (*q_6);
param_96 = (_e538 - vec2<f32>(0f, 0.845f));
param_97 = vec2<f32>(0.06f, 0.076f);
let _e540 = bcEgg_f((&param_96), (&param_97));
let _e541 = (*q_6);
param_98 = _e541;
let _e542 = bcHatOnly_f((&param_98));
local_13 = min(_e535, min(_e540, _e542));
continue;
} else {
break;
}
continuing {
let _e555 = local_13;
phi_6793_ = _e555;
phi_6792_ = false;
}
}
let _e546 = local_10;
return _e546;
}
fn bcTry_f(p_11: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, size: ptr<function, f32>, id_1: ptr<function, vec2<f32>>, deep_2: ptr<function, f32>) {
var q_7: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var phi_1921_: bool;
var phi_1928_: bool;
var phi_6811_: bool;
let _e467 = (*p_11);
let _e468 = (*at);
let _e470 = (*size);
let _e472 = ((_e467 - _e468) / vec2(_e470));
q_7 = _e472;
let _e474 = q_7[0u];
let _e476 = (abs(_e474) < 0.25f);
phi_1921_ = _e476;
if _e476 {
let _e478 = q_7[1u];
phi_1921_ = (_e478 < 1.2f);
}
let _e481 = phi_1921_;
phi_1928_ = _e481;
if _e481 {
let _e483 = q_7[1u];
phi_1928_ = (_e483 > -0.04f);
}
let _e486 = phi_1928_;
phi_6811_ = _e486;
loop {
let _e488 = phi_6811_;
if _e488 {
let _e489 = (*id_1);
param_99 = _e489;
bcWho_f((&param_99));
param_100 = _e472;
let _e490 = bcPerson_f((&param_100));
let _e492 = bcBest[0u];
if (_e490 < _e492) {
let _e494 = bcPix;
let _e495 = (*size);
bcBest = vec2<f32>(_e490, (_e494 / _e495));
bcBestQ = _e472;
let _e498 = (*id_1);
bcBestId = _e498;
let _e499 = (*deep_2);
bcDeep = _e499;
}
continue;
} else {
break;
}
continuing {
phi_6811_ = false;
}
}
return;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e460 = (*x_1);
let _e462 = (clamp(_e460, 0f, 1f) * 15f);
let _e464 = i32(floor(_e462));
let _e467 = given.uBands[_e464];
let _e472 = given.uBands[min((_e464 + 1i), 15i)];
return mix(_e467, _e472, fract(_e462));
}
fn bcMass_f(e: ptr<function, vec2<f32>>, x_2: ptr<function, f32>, D_1: ptr<function, f32>) -> f32 {
var phi_6801_: f32;
var phi_6805_: f32;
var phi_6802_: bool;
var phi_6804_: f32;
var phi_6803_: bool;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
let _e463 = (*e)[0u];
let _e465 = given.uVar;
if (_e465 < 0.5f) {
let _e467 = (*x_2);
phi_6801_ = _e467;
} else {
let _e468 = (*x_2);
let _e470 = (*e)[1u];
phi_6801_ = abs((_e468 - _e470));
}
let _e474 = phi_6801_;
let _e476 = (*D_1);
let _e481 = given.uDrone;
let _e485 = given.uOwn[1i];
let _e489 = given.uCue;
let _e493 = (((0.16f * _e481) + (0.5f * _e485)) + ((0.72f * _e489) * (1f - _e489)));
let _e496 = given.uOwn[7i];
phi_6805_ = ((_e463 - _e474) / ((0.16f * _e476) + 0.05f));
phi_6802_ = (_e496 < 0f);
loop {
let _e499 = phi_6805_;
let _e501 = phi_6802_;
local_16 = _e499;
if _e501 {
let _e502 = (*x_2);
let _e503 = bcW;
let _e506 = bcW;
let _e508 = (*D_1);
let _e515 = (*D_1);
let _e521 = (*D_1);
local_15 = mix(_e499, ((abs(((_e502 - (0.1f * _e503)) - ((0.16f * _e506) * sin(((_e508 * 3.4f) + 2.5f))))) - (((0.34f * _e515) + 0.07f) - (0.3f * _e493))) / ((0.16f * _e521) + 0.05f)), max(-(_e496), 0f));
continue;
} else {
break;
}
continuing {
let _e562 = local_15;
phi_6805_ = _e562;
phi_6802_ = false;
}
}
let _e566 = local_16;
phi_6804_ = _e566;
phi_6803_ = (_e496 > 0f);
loop {
let _e530 = phi_6804_;
let _e532 = phi_6803_;
local_14 = _e530;
if _e532 {
let _e533 = (*x_2);
let _e534 = (*D_1);
let _e537 = (*D_1);
let _e542 = (*x_2);
let _e543 = (*D_1);
let _e546 = (*D_1);
local_17 = mix(_e530, ((((0.55f * sin((((_e533 / _e534) * 2.1f) + (5f * _e537)))) * sin(((((_e542 / _e543) * 1.3f) - (_e546 * 9f)) + 1f))) - 0.42f) + _e493), smoothstep(0f, 0.8f, max(_e496, 0f)));
continue;
} else {
break;
}
continuing {
let _e568 = local_17;
phi_6804_ = _e568;
phi_6803_ = false;
}
}
let _e558 = local_14;
return _e558;
}
fn bcRow_f(acc_1: ptr<function, vec4<f32>>, p_12: ptr<function, vec2<f32>>, red_1: ptr<function, f32>, row: ptr<function, f32>, D_2: ptr<function, f32>, edge: ptr<function, vec2<f32>>, plank: ptr<function, bool>) {
var param_101: f32;
var param_102: f32;
var h_1: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: vec4<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var phi_6812_: f32;
var phi_6813_: i32;
var phi_2044_: bool;
var phi_6816_: f32;
var phi_6817_: f32;
var phi_6818_: f32;
var phi_6819_: bool;
var phi_6814_: bool;
let _e491 = bcTall;
let _e492 = (*D_2);
let _e493 = (_e491 * _e492);
let _e494 = (_e493 * 0.3f);
let _e495 = (*plank);
if _e495 {
let _e497 = given.uTravel;
phi_6812_ = (_e497 * 0.12f);
} else {
let _e499 = (*row);
param_101 = (_e499 * 1.7f);
let _e501 = hash11_f((&param_101));
let _e503 = (*row);
param_102 = (_e503 + 5f);
let _e505 = hash11_f((&param_102));
let _e508 = given.uTravel;
phi_6812_ = ((_e501 * 9f) + (((_e505 - 0.5f) * _e508) * 0.025f));
}
let _e513 = phi_6812_;
let _e515 = (*p_12)[0u];
let _e516 = bcVx;
let _e519 = (((_e515 - _e516) / _e494) + _e513);
let _e520 = floor(_e519);
bcBest = vec2<f32>(1000f, 1f);
phi_6813_ = 0i;
loop {
let _e525 = phi_6813_;
let _e526 = (_e525 < 2i);
phi_2044_ = _e526;
if _e526 {
let _e528 = bcBest[0u];
phi_2044_ = (_e528 > -0.01f);
}
let _e531 = phi_2044_;
if _e531 {
let _e534 = (_e520 + (f32(_e525) * select(1f, -1f, ((_e519 - _e520) < 0.5f))));
let _e535 = (*row);
let _e536 = vec2<f32>(_e534, _e535);
let _e540 = (_e536 - (floor((_e536 / vec2<f32>(512f, 512f))) * vec2<f32>(512f, 512f)));
param_103 = (_e540 + vec2<f32>(11f, 11f));
let _e542 = hash22_f((&param_103));
h_1 = _e542;
let _e543 = bcVx;
let _e546 = h_1[0u];
let _e551 = (_e543 + ((((_e534 + 0.32f) + (0.35f * _e546)) - _e513) * _e494));
let _e552 = h_1[0u];
let _e554 = fract((_e552 * 31f));
let _e555 = bcW;
let _e558 = ((_e551 / (0.42f * _e555)) + 0.143f);
let _e559 = (*plank);
if _e559 {
let _e561 = given.uDrone;
let _e565 = given.uOwn[1i];
phi_6816_ = ((0.6f + _e561) + _e565);
} else {
let _e567 = (*edge);
param_104 = _e567;
param_105 = _e551;
let _e568 = (*D_2);
param_106 = _e568;
let _e569 = bcMass_f((&param_104), (&param_105), (&param_106));
phi_6816_ = _e569;
}
let _e571 = phi_6816_;
let _e573 = h_1[1u];
let _e580 = (*plank);
if _e580 {
let _e583 = given.uOwn[6i];
phi_6817_ = ((1f - smoothstep(0.94f, 1.02f, (_e558 + (2.2f * max(-(_e583), 0f))))) * smoothstep(-0.12f, 0f, _e558));
} else {
let _e592 = bcFrom;
let _e593 = bcFrom;
let _e595 = (*D_2);
phi_6817_ = smoothstep(_e592, (_e593 + 0.05f), _e595);
}
let _e598 = phi_6817_;
let _e599 = (clamp((((_e571 + (1.7f * (_e573 - 0.62f))) * 10f) - 0.5f), 0f, 1f) * _e598);
let _e608 = bcW;
let _e611 = h_1[1u];
param_107 = ((0.5f + ((0.55f * _e551) / _e608)) + (0.3f * (_e611 - 0.5f)));
let _e615 = band_f((&param_107));
let _e622 = (*plank);
if _e622 {
phi_6818_ = ((0.155f * _e558) - 0.035f);
} else {
let _e625 = (*D_2);
let _e627 = h_1[1u];
let _e630 = (*D_2);
phi_6818_ = ((0.38f - _e625) + (((_e627 - 0.5f) * 0.1f) * _e630));
}
let _e634 = phi_6818_;
let _e637 = given.uTravel;
phi_6819_ = (_e599 > 0.03f);
loop {
let _e646 = phi_6819_;
if _e646 {
let _e650 = (*p_12);
param_108 = _e650;
param_109 = vec2<f32>(_e551, (_e634 + ((0.012f * _e493) * sin(((_e637 * 1.1f) + (_e554 * 6.2831855f))))));
param_110 = (_e493 * ((((mix(0.9f, 1.09f, _e554) * select(1f, 0.72f, (_e554 < 0.1f))) * _e599) * (2f - _e599)) * (1f + ((0.15f * _e615) * (1f - smoothstep(0.5f, 3.2f, _e571))))));
param_111 = _e540;
param_112 = smoothstep(0.6f, 2.4f, _e571);
bcTry_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112));
continue;
} else {
break;
}
continuing {
phi_6819_ = false;
}
}
continue;
} else {
break;
}
continuing {
phi_6813_ = (_e525 + 1i);
}
}
let _e653 = bcBest[0u];
let _e655 = bcBest[1u];
phi_6814_ = (_e653 < (2f * _e655));
loop {
let _e659 = phi_6814_;
if _e659 {
let _e660 = bcBestId;
param_113 = _e660;
bcWho_f((&param_113));
let _e661 = bcBestQ;
param_114 = _e661;
let _e662 = bcBest[0u];
param_115 = _e662;
let _e663 = bcBest[1u];
param_116 = _e663;
let _e664 = (*p_12);
param_117 = _e664;
let _e665 = (*red_1);
param_118 = _e665;
let _e666 = bcDeep;
param_119 = _e666;
let _e667 = bcPrint_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
let _e668 = bcBest[0u];
param_120 = _e668;
let _e669 = bcBest[1u];
param_121 = _e669;
let _e670 = bcCut_f((&param_120), (&param_121));
let _e671 = (*acc_1);
param_122 = _e671;
param_123 = _e667;
param_124 = _e670;
bcUnder_f((&param_122), (&param_123), (&param_124));
let _e672 = param_122;
(*acc_1) = _e672;
continue;
} else {
break;
}
continuing {
phi_6814_ = false;
}
}
return;
}
fn bcGangway_f(acc_2: ptr<function, vec4<f32>>, p_13: ptr<function, vec2<f32>>, red_2: ptr<function, f32>) {
var param_125: f32;
var param_126: vec4<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: f32;
var param_130: vec4<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec4<f32>;
var param_134: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: bool;
var param_140: f32;
var param_141: vec4<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var phi_4528_: bool;
var phi_6897_: bool;
let _e481 = bcW;
let _e482 = (0.42f * _e481);
let _e484 = (*p_13)[0u];
let _e485 = bcW;
let _e487 = (_e484 + (0.06f * _e485));
let _e489 = (*p_13)[1u];
let _e493 = ((_e489 + 0.035f) - ((0.155f * _e487) / _e482));
let _e497 = given.uOwn[6i];
let _e504 = max(-(_e487), (_e487 - (_e482 * (1f - (2.2f * max(-(_e497), 0f))))));
let _e508 = max((abs((_e493 - 0.042f)) - 0.0022f), _e504);
let _e509 = (_e504 < 0.06f);
phi_4528_ = _e509;
if _e509 {
phi_4528_ = (abs((_e493 - 0.06f)) < 0.12f);
}
let _e514 = phi_4528_;
phi_6897_ = _e514;
loop {
let _e516 = phi_6897_;
if _e516 {
param_125 = _e508;
let _e517 = bcOn_f((&param_125));
let _e518 = (*acc_2);
param_126 = _e518;
let _e519 = bcInk;
param_127 = _e519;
param_128 = _e517;
bcUnder_f((&param_126), (&param_127), (&param_128));
let _e520 = param_126;
(*acc_2) = _e520;
param_129 = (_e508 - 0.0022f);
let _e522 = bcOn_f((&param_129));
let _e523 = (*acc_2);
param_130 = _e523;
let _e524 = bcPaper;
param_131 = _e524;
param_132 = _e522;
bcUnder_f((&param_130), (&param_131), (&param_132));
let _e525 = param_130;
(*acc_2) = _e525;
let _e526 = (*acc_2);
param_133 = _e526;
let _e527 = (*p_13);
param_134 = _e527;
let _e528 = (*red_2);
param_135 = _e528;
param_136 = 613f;
param_137 = 0.36f;
param_138 = vec2<f32>(0f, 0f);
param_139 = true;
bcRow_f((&param_133), (&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139));
let _e529 = param_133;
(*acc_2) = _e529;
param_140 = max((abs((_e493 + 0.01f)) - 0.011f), _e504);
let _e534 = bcOn_f((&param_140));
let _e535 = (*acc_2);
param_141 = _e535;
let _e536 = bcInk;
param_142 = _e536;
param_143 = _e534;
bcUnder_f((&param_141), (&param_142), (&param_143));
let _e537 = param_141;
(*acc_2) = _e537;
continue;
} else {
break;
}
continuing {
phi_6897_ = false;
}
}
return;
}
fn bcFerry_f(p_14: ptr<function, vec2<f32>>, crowd: ptr<function, vec4<f32>>, red_3: ptr<function, f32>) -> vec3<f32> {
var b_2: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var from_1: vec2<f32>;
var e_1: vec2<f32>;
var param_147: vec4<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var m_2: vec4<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: f32;
var param_154: vec3<f32>;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: vec3<f32>;
var param_158: vec2<f32>;
var param_159: f32;
var param_160: f32;
var param_161: vec3<f32>;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: vec2<f32>;
var param_174: vec2<f32>;
var param_175: f32;
var fn_: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: vec3<f32>;
var param_196: f32;
var param_197: f32;
var param_198: vec3<f32>;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: f32;
var param_203: vec3<f32>;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: vec3<f32>;
var param_214: f32;
var param_215: vec3<f32>;
var param_216: f32;
var param_217: vec3<f32>;
var param_218: f32;
var param_219: vec3<f32>;
var param_220: f32;
var param_221: vec3<f32>;
var param_222: f32;
var param_223: vec3<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: vec3<f32>;
var param_235: f32;
var param_236: vec3<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: f32;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: vec2<f32>;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: vec3<f32>;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var phi_6898_: bool;
var phi_6911_: f32;
var phi_6899_: bool;
var phi_6906_: vec3<f32>;
var phi_6901_: bool;
var phi_6905_: vec3<f32>;
var phi_6904_: f32;
var phi_6903_: bool;
var phi_6918_: vec3<f32>;
var phi_6916_: f32;
var phi_6913_: bool;
var phi_6915_: f32;
var phi_6914_: bool;
var local_18: f32;
var local_19: f32;
var local_20: vec3<f32>;
var local_21: f32;
var phi_6924_: f32;
var phi_6919_: bool;
var local_22: f32;
var phi_6921_: f32;
var phi_6920_: bool;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var phi_6928_: vec3<f32>;
var phi_6925_: bool;
var local_27: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var phi_6931_: f32;
var phi_6926_: bool;
var local_31: f32;
var local_32: vec3<f32>;
var local_33: f32;
var phi_6935_: vec3<f32>;
var phi_6933_: bool;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: vec3<f32>;
var local_39: f32;
var phi_6972_: f32;
var phi_6952_: vec3<f32>;
var phi_6941_: bool;
var local_40: f32;
var local_41: f32;
var local_42: f32;
var phi_6951_: vec3<f32>;
var phi_6946_: bool;
var local_43: f32;
var phi_6947_: bool;
var phi_6949_: vec3<f32>;
var phi_6948_: bool;
var local_44: vec3<f32>;
var local_45: f32;
var local_46: f32;
var local_47: f32;
var local_48: f32;
var local_49: f32;
var phi_6960_: f32;
var phi_6970_: vec3<f32>;
var phi_6961_: bool;
var local_50: f32;
var phi_6969_: vec3<f32>;
var phi_6962_: bool;
var local_51: f32;
var local_52: f32;
var local_53: f32;
var local_54: f32;
var local_55: vec3<f32>;
var local_56: f32;
var local_57: f32;
var local_58: vec3<f32>;
var local_59: vec3<f32>;
var local_60: vec3<f32>;
var local_61: f32;
var local_62: vec3<f32>;
var local_63: f32;
var local_64: f32;
var local_65: f32;
var local_66: f32;
var local_67: f32;
var local_68: vec3<f32>;
var local_69: f32;
var local_70: f32;
var local_71: vec3<f32>;
var local_72: f32;
var local_73: vec3<f32>;
var local_74: vec3<f32>;
var local_75: vec3<f32>;
var local_76: vec3<f32>;
var local_77: vec3<f32>;
var local_78: vec3<f32>;
var local_79: vec3<f32>;
var local_80: vec3<f32>;
let _e582 = bcW;
let _e584 = bcPaper;
let _e587 = vec2<f32>(((_e582 * -0.89f) + 0.07f), -0.5f);
let _e588 = (*p_14);
let _e589 = (_e588 - _e587);
b_2 = _e589;
let _e591 = b_2[1u];
let _e596 = (0.12f + (0.03f * clamp((1f - (_e591 * 4f)), 0f, 1f)));
let _e597 = b_2[1u];
let _e600 = b_2[0u];
let _e602 = b_2[0u];
let _e604 = ((_e597 - 0.11f) + ((0.9f * _e600) * _e602));
let _e607 = b_2[0u];
let _e611 = max((abs(_e604) - 0.062f), ((abs(_e607) - _e596) - 0.014f));
let _e612 = b_2[0u];
let _e615 = b_2[1u];
param_144 = (_e589 - vec2<f32>(0f, 0.3f));
param_145 = vec2<f32>(0.185f, 0.05f);
param_146 = 0.045f;
let _e619 = bcBox_f((&param_144), (&param_145), (&param_146));
let _e622 = (_e587 + vec2<f32>(0.12f, 0.12f));
from_1 = _e622;
let _e623 = bcW;
let _e626 = from_1[0u];
let _e630 = from_1[1u];
let _e632 = vec2<f32>(max(((-0.3f * _e623) - _e626), 0.05f), (0.056f - _e630));
e_1 = _e632;
let _e634 = (*p_14)[0u];
let _e635 = from_1[0u];
let _e638 = e_1[0u];
let _e639 = ((_e634 - _e635) / _e638);
let _e641 = (*p_14)[1u];
let _e642 = from_1[1u];
let _e645 = e_1[1u];
let _e652 = e_1[1u];
let _e653 = e_1[0u];
let _e669 = given.uOwn[6i];
phi_6898_ = (_e669 > -0.6f);
loop {
let _e672 = phi_6898_;
if _e672 {
let _e673 = (*crowd);
param_147 = _e673;
let _e674 = (*p_14);
param_148 = _e674;
let _e675 = (*red_3);
param_149 = _e675;
bcGangway_f((&param_147), (&param_148), (&param_149));
let _e676 = param_147;
(*crowd) = _e676;
continue;
} else {
break;
}
continuing {
phi_6898_ = false;
}
}
let _e677 = (*p_14)[1u];
let _e678 = (*p_14)[0u];
let _e680 = (_e677 + (0.035f * _e678));
let _e681 = (_e669 < 0f);
phi_6911_ = max(((abs(((((_e641 - _e642) - (_e645 * _e639)) + ((0.3f * _e639) * (1f - _e639))) / length(vec2<f32>(1f, (_e652 / _e653))))) - 0.0065f) + (0.004f * clamp(_e639, 0f, 1f))), (abs((_e639 - 0.5f)) - 0.5f));
phi_6899_ = _e681;
loop {
let _e683 = phi_6911_;
let _e685 = phi_6899_;
local_56 = _e683;
if _e685 {
local_57 = (_e683 + (0.02f * max(-(_e669), 0f)));
continue;
} else {
break;
}
continuing {
let _e1368 = local_57;
phi_6911_ = _e1368;
phi_6899_ = false;
}
}
let _e690 = (*p_14);
let _e691 = bcPix;
phi_6906_ = _e584;
phi_6901_ = (_e680 < 0f);
loop {
let _e694 = phi_6906_;
let _e696 = phi_6901_;
local_59 = _e694;
if _e696 {
let _e697 = (*p_14)[1u];
let _e699 = max((0.38f - _e697), 0.02f);
let _e700 = (*p_14)[0u];
let _e701 = bcVx;
let _e705 = ((((_e700 - _e701) / _e699) * 2.6f) + 0.5f);
let _e706 = floor(_e705);
param_150 = _e706;
let _e707 = hash11_f((&param_150));
let _e708 = (_e707 * 5f);
let _e711 = ((log2(_e699) * 3f) + _e708);
let _e716 = exp2((((floor(_e711) + 0.5f) - _e708) * 0.33333334f));
let _e729 = min((((0.5f - abs((fract(_e705) - 0.5f))) * 0.3846154f) * _e699), (((0.5f - abs((fract(_e711) - 0.5f))) * 0.23f) * _e699));
let _e730 = bcVx;
param_151 = vec2<f32>((0.5f + ((_e730 + ((_e706 * 0.3846154f) * _e716)) / (_e582 * 1.78f))), (0.1f + (1.1f * (_e716 - 0.35f))));
let _e741 = bcTint_f((&param_151));
m_2 = _e741;
let _e742 = bcDark;
let _e744 = mix(_e694, (_e694 * _e742), vec3<f32>(0.85f, 0.85f, 0.85f));
let _e748 = m_2[3u];
param_152 = ((0.008f * _e699) - _e729);
let _e752 = bcOn_f((&param_152));
let _e755 = mix(_e744, (_e744 * _e741.xyz), vec3(((0.4f * _e748) * _e752)));
let _e756 = bcWash;
param_153 = (_e729 - 0.0016f);
let _e759 = bcOn_f((&param_153));
param_154 = mix(_e755, (_e755 * _e756), vec3((0.8f * _e759)));
let _e763 = (*p_14);
param_155 = _e763;
param_156 = _e699;
let _e764 = bcGouge_f((&param_154), (&param_155), (&param_156));
local_58 = _e764;
continue;
} else {
break;
}
continuing {
let _e1372 = local_58;
phi_6906_ = _e1372;
phi_6901_ = false;
}
}
let _e1376 = local_59;
phi_6905_ = _e1376;
phi_6904_ = _e680;
phi_6903_ = (_e680 >= 0f);
loop {
let _e767 = phi_6905_;
let _e769 = phi_6904_;
let _e771 = phi_6903_;
local_54 = _e769;
local_55 = _e767;
if _e771 {
param_157 = _e767;
let _e772 = (*p_14);
param_158 = _e772;
param_159 = 0.19f;
param_160 = 0f;
let _e773 = bcSky_f((&param_157), (&param_158), (&param_159), (&param_160));
phi_6918_ = _e773;
phi_6916_ = _e769;
phi_6913_ = _e681;
loop {
let _e775 = phi_6918_;
let _e777 = phi_6916_;
let _e779 = phi_6913_;
local_64 = _e777;
local_20 = _e775;
if _e779 {
let _e781 = max(-(_e669), 0f);
let _e782 = (0.15f * _e781);
let _e783 = bcWash;
param_161 = _e783;
param_162 = 0.6f;
let _e784 = bcOf_f((&param_161), (&param_162));
let _e785 = bcDark;
param_163 = (_e784 * mix(vec3<f32>(1f, 1f, 1f), _e785, vec3<f32>(0.8f, 0.8f, 0.8f)));
let _e790 = (*p_14);
param_164 = _e790;
param_165 = ((0.3f + _e782) - _e777);
let _e791 = bcGouge_f((&param_163), (&param_164), (&param_165));
let _e793 = (*p_14)[0u];
let _e796 = given.uTime;
param_166 = (((_e793 * 12f) + (0.1f * _e796)) + (floor((_e777 * 9f)) * 2f));
let _e803 = bcRip_f((&param_166));
let _e809 = bcInk;
let _e811 = (*p_14)[0u];
param_167 = ((_e811 * 5f) - (0.2f * _e796));
let _e815 = bcRip_f((&param_167));
let _e818 = bcPix;
param_168 = ((abs((fract(((_e777 * 46f) + (1.6f * _e803))) - 0.5f)) - 0.11f) - (0.06f * _e815));
param_169 = (46f * _e818);
let _e820 = bcCut_f((&param_168), (&param_169));
let _e823 = (_e777 - _e782);
param_170 = _e823;
let _e824 = bcOn_f((&param_170));
param_171 = mix(_e775, mix(_e791, _e809, vec3(_e820)), vec3(_e824));
param_172 = (abs(_e823) - 0.002f);
bcBlack_f((&param_171), (&param_172));
let _e829 = param_171;
let _e831 = exp2((2.1f * _e781));
let _e832 = (*p_14);
let _e833 = bcW;
(*p_14) = ((_e832 - vec2<f32>(((0.16f * _e833) * _e781), (_e781 * 0.135f))) * _e831);
let _e840 = (*p_14)[1u];
let _e841 = (*p_14)[0u];
let _e846 = bcPix;
bcPix = (_e846 * _e831);
local_62 = _e829;
local_63 = (_e840 + ((0.035f * _e841) * (1f - _e781)));
continue;
} else {
break;
}
continuing {
let _e1385 = local_62;
phi_6918_ = _e1385;
let _e1388 = local_63;
phi_6916_ = _e1388;
phi_6913_ = false;
}
}
let _e848 = (_e669 > 0f);
let _e1392 = local_64;
phi_6915_ = _e1392;
phi_6914_ = _e848;
loop {
let _e850 = phi_6915_;
let _e852 = phi_6914_;
local_18 = _e850;
local_19 = _e850;
local_21 = _e850;
local_22 = _e850;
local_31 = _e850;
local_34 = _e850;
local_39 = _e850;
local_40 = _e850;
local_41 = _e850;
local_42 = _e850;
local_45 = _e850;
local_46 = _e850;
local_47 = _e850;
local_49 = _e850;
local_50 = _e850;
local_51 = _e850;
local_53 = _e850;
if _e852 {
let _e855 = exp2((-1.05f * max(_e669, 0f)));
let _e856 = (*p_14);
let _e857 = bcW;
let _e862 = bcW;
(*p_14) = (((_e856 - vec2<f32>((0.36f * _e857), 0f)) * _e855) + vec2<f32>((0.36f * _e862), 0f));
let _e866 = (*p_14)[1u];
let _e867 = (*p_14)[0u];
let _e870 = bcPix;
bcPix = (_e870 * _e855);
local_65 = (_e866 + (0.035f * _e867));
continue;
} else {
break;
}
continuing {
let _e1394 = local_65;
phi_6915_ = _e1394;
phi_6914_ = false;
}
}
let _e872 = bcW;
let _e876 = given.uPad;
let _e880 = given.uMic;
let _e883 = (*p_14);
param_173 = _e883;
param_174 = vec2<f32>((0.42f * _e872), 0.425f);
param_175 = ((0.85f + (0.45f * _e876)) + (0.2f * _e880));
let _e884 = bcSteam_f((&param_173), (&param_174), (&param_175));
let _e885 = (*p_14);
let _e886 = bcW;
fn_ = (_e885 - vec2<f32>((0.44f * _e886), 0.3f));
let _e891 = fn_[1u];
let _e894 = fn_[0u];
fn_[0u] = (_e894 + (0.14f * _e891));
let _e896 = fn_;
param_176 = _e896;
param_177 = vec2<f32>(0.07f, 0.115f);
param_178 = 0.006f;
let _e897 = bcBox_f((&param_176), (&param_177), (&param_178));
let _e898 = fn_;
param_179 = (_e898 - vec2<f32>(0f, 0.115f));
param_180 = vec2<f32>(0.078f, 0.007f);
param_181 = 0.004f;
let _e900 = bcBox_f((&param_179), (&param_180), (&param_181));
let _e903 = local_18;
let _e905 = (*p_14)[0u];
let _e907 = (*p_14)[0u];
let _e910 = (*p_14)[0u];
let _e911 = bcW;
let _e915 = local_19;
let _e918 = bcW;
param_182 = vec2<f32>((_e910 - (0.25f * _e911)), (_e915 - 0.18f));
param_183 = vec2<f32>((0.5f * _e918), 0.075f);
param_184 = 0.004f;
let _e921 = bcBox_f((&param_182), (&param_183), (&param_184));
let _e923 = local_20;
param_185 = _e923;
param_186 = _e921;
bcBare_f((&param_185), (&param_186));
let _e924 = param_185;
param_187 = _e924;
param_188 = (abs(_e921) - 0.0028f);
bcBlack_f((&param_187), (&param_188));
let _e927 = param_187;
let _e928 = bcInk;
let _e929 = bcPaper;
let _e931 = bcNight;
let _e932 = (*p_14)[0u];
param_189 = floor((_e932 * 14f));
let _e935 = hash11_f((&param_189));
let _e939 = mix(_e928, (_e929 * vec3<f32>(1f, 0.85f, 0.5f)), vec3((_e931 * step(0.35f, _e935))));
let _e941 = (*p_14)[0u];
let _e946 = local_21;
param_190 = vec2<f32>((fract((_e941 * 14f)) - 0.5f), ((_e946 - 0.216f) * 14f));
param_191 = vec2<f32>(0.26f, 0.26f);
param_192 = 0.05f;
let _e950 = bcBox_f((&param_190), (&param_191), (&param_192));
let _e951 = bcPix;
param_193 = _e950;
param_194 = (14f * _e951);
let _e953 = bcCut_f((&param_193), (&param_194));
param_195 = mix(_e927, _e939, vec3((step(_e921, -0.01f) * _e953)));
param_196 = _e884;
bcBare_f((&param_195), (&param_196));
let _e957 = param_195;
let _e960 = (*p_14)[0u];
let _e962 = (*p_14)[1u];
param_197 = ((_e960 * 24f) + (_e962 * 13f));
let _e965 = bcRip_f((&param_197));
param_198 = _e957;
param_199 = ((abs(_e884) - 0.0022f) - (0.003f * _e965));
bcBlack_f((&param_198), (&param_199));
let _e968 = param_198;
let _e969 = bcInk;
let _e970 = bcPaper;
let _e971 = fn_[0u];
param_200 = (abs((_e971 - 0.045f)) - 0.0035f);
let _e975 = bcOn_f((&param_200));
let _e980 = given.uKind[0i];
param_201 = _e980;
param_202 = 0.9f;
let _e981 = bcRich_f((&param_201), (&param_202));
param_203 = _e981;
param_204 = 0.75f;
let _e982 = bcOf_f((&param_203), (&param_204));
let _e983 = fn_[1u];
param_205 = (abs((_e983 - 0.045f)) - 0.024f);
let _e987 = bcOn_f((&param_205));
param_206 = max(min(_e897, _e900), -(_e921));
let _e992 = bcOn_f((&param_206));
phi_6924_ = -1f;
phi_6919_ = _e681;
loop {
let _e996 = phi_6924_;
let _e998 = phi_6919_;
local_23 = _e996;
local_26 = _e996;
local_48 = _e996;
local_52 = _e996;
if _e998 {
let _e999 = (*p_14)[0u];
let _e1000 = bcW;
let _e1005 = local_22;
let _e1008 = bcW;
local_66 = ((abs((_e999 - (0.1f * _e1000))) - ((0.85f + (0.5f * _e1005)) * _e1008)) - (3f * (1f - max(-(_e669), 0f))));
continue;
} else {
break;
}
continuing {
let _e1402 = local_66;
phi_6924_ = _e1402;
phi_6919_ = false;
}
}
phi_6921_ = ((_e903 - 0.15f) - ((0.05f * _e905) * _e907));
phi_6920_ = _e681;
loop {
let _e1017 = phi_6921_;
let _e1019 = phi_6920_;
local_24 = _e1017;
local_25 = _e1017;
local_27 = _e1017;
local_28 = _e1017;
local_29 = _e1017;
local_30 = _e1017;
local_69 = _e1017;
if _e1019 {
let _e1021 = local_23;
local_67 = max(_e1017, _e1021);
continue;
} else {
break;
}
continuing {
let _e1407 = local_67;
phi_6921_ = _e1407;
phi_6920_ = false;
}
}
let _e1024 = local_24;
let _e1027 = local_25;
let _e1031 = local_26;
let _e1032 = (_e1031 < 0f);
phi_6928_ = mix(_e968, mix(mix(_e969, _e970, vec3(_e975)), _e982, vec3(_e987)), vec3(_e992));
phi_6925_ = (((_e1024 > 0f) && (_e1027 < 0.08f)) && _e1032);
loop {
let _e1035 = phi_6928_;
let _e1037 = phi_6925_;
local_32 = _e1035;
if _e1037 {
let _e1038 = (*p_14)[0u];
param_207 = (floor((_e1038 * 30f)) + 3f);
let _e1042 = hash11_f((&param_207));
let _e1044 = fract((_e1042 * 23f));
let _e1045 = (*p_14)[0u];
let _e1054 = local_27;
let _e1060 = vec2<f32>((((fract((_e1045 * 30f)) - 0.5f) + (0.2f * (_e1044 - 0.5f))) * 0.033333335f), ((_e1054 - 0.016f) - (0.014f * fract((_e1042 * 9f)))));
param_208 = _e1060;
param_209 = vec2<f32>(0.012f, 0.027f);
let _e1061 = bcEgg_f((&param_208), (&param_209));
param_210 = (_e1060 - vec2<f32>(0f, 0.037f));
param_211 = vec2<f32>((0.012f - (0.004f * _e1044)), (0.002f + (0.006f * _e1044)));
param_212 = 0.002f;
let _e1072 = bcBox_f((&param_210), (&param_211), (&param_212));
param_213 = _e1035;
param_214 = (min(min(_e1061, (length((_e1060 - vec2<f32>(0f, 0.028f))) - 0.008f)), _e1072) + step(_e1042, 0.45f));
bcBlack_f((&param_213), (&param_214));
let _e1076 = param_213;
let _e1078 = local_28;
let _e1082 = local_29;
let _e1087 = (*p_14)[0u];
let _e1096 = local_30;
param_215 = _e1076;
param_216 = max(min((min(abs((_e1078 - 0.04f)), abs((_e1082 - 0.02f))) - 0.0014f), ((abs((fract((_e1087 * 22f)) - 0.5f)) * 0.045454547f) - 0.0016f)), (_e1096 - 0.0414f));
bcBlack_f((&param_215), (&param_216));
let _e1099 = param_215;
local_68 = _e1099;
continue;
} else {
break;
}
continuing {
let _e1415 = local_68;
phi_6928_ = _e1415;
phi_6925_ = false;
}
}
let _e1423 = local_69;
phi_6931_ = _e1423;
phi_6926_ = _e681;
loop {
let _e1101 = phi_6931_;
let _e1103 = phi_6926_;
local_33 = _e1101;
local_35 = _e1101;
local_36 = _e1101;
local_37 = _e1101;
if _e1103 {
let _e1105 = local_31;
local_70 = max(_e1101, -(_e1105));
continue;
} else {
break;
}
continuing {
let _e1425 = local_70;
phi_6931_ = _e1425;
phi_6926_ = false;
}
}
let _e1109 = local_32;
param_217 = _e1109;
let _e1111 = local_33;
param_218 = _e1111;
bcBare_f((&param_217), (&param_218));
let _e1112 = param_217;
phi_6935_ = _e1112;
phi_6933_ = _e848;
loop {
let _e1114 = phi_6935_;
let _e1116 = phi_6933_;
local_38 = _e1114;
if _e1116 {
let _e1120 = local_34;
let _e1123 = local_35;
param_219 = _e1114;
param_220 = max(_e1123, (_e1120 - (0.118f * max(_e669, 0f))));
bcBlack_f((&param_219), (&param_220));
let _e1125 = param_219;
local_71 = _e1125;
continue;
} else {
break;
}
continuing {
let _e1432 = local_71;
phi_6935_ = _e1432;
phi_6933_ = false;
}
}
let _e1127 = local_36;
let _e1131 = local_37;
let _e1137 = local_38;
param_221 = _e1137;
param_222 = min((abs(_e1127) - 0.004f), (abs((_e1131 + 0.028f)) - 0.0016f));
bcBlack_f((&param_221), (&param_222));
let _e1138 = param_221;
let _e1139 = (*p_14)[0u];
let _e1144 = local_39;
phi_6972_ = length(vec2<f32>((fract((_e1139 * 9f)) - 0.5f), ((_e1144 - 0.088f) * 9f)));
phi_6952_ = _e1138;
phi_6941_ = _e848;
loop {
let _e1150 = phi_6972_;
let _e1152 = phi_6952_;
let _e1154 = phi_6941_;
local_74 = _e1152;
local_43 = _e1150;
if _e1154 {
let _e1156 = local_40;
let _e1157 = (_e1156 * 27.777779f);
let _e1158 = floor(_e1157);
let _e1159 = (*p_14)[0u];
let _e1162 = ((_e1159 * 18f) + (0.5f * _e1158));
param_223 = vec3<f32>(1f, 0.85f, 0.5f);
let _e1163 = bcNight;
param_224 = _e1163;
let _e1164 = bcOf_f((&param_223), (&param_224));
let _e1172 = max(_e669, 0f);
let _e1175 = bcPix;
param_225 = (length(vec2<f32>((fract(_e1162) - 0.5f), ((fract(_e1157) - 0.5f) * 0.65f))) - (0.085f * _e1172));
param_226 = (18f * _e1175);
let _e1177 = bcCut_f((&param_225), (&param_226));
let _e1179 = local_41;
let _e1182 = local_42;
param_227 = max((_e1179 - 0.107f), (0.03f - _e1182));
let _e1185 = bcOn_f((&param_227));
param_228 = (floor(_e1162) + (9f * _e1158));
let _e1192 = hash11_f((&param_228));
local_72 = (_e1150 + _e1172);
local_73 = mix(_e1152, _e1164, vec3((((_e1177 * _e1185) * step(0.3f, _e1172)) * step(0.25f, _e1192))));
continue;
} else {
break;
}
continuing {
let _e1442 = local_72;
phi_6972_ = _e1442;
let _e1445 = local_73;
phi_6952_ = _e1445;
phi_6941_ = false;
}
}
let _e1452 = local_74;
phi_6951_ = _e1452;
phi_6946_ = _e1032;
loop {
let _e1199 = phi_6951_;
let _e1201 = phi_6946_;
local_76 = _e1199;
if _e1201 {
let _e1203 = local_43;
let _e1205 = bcPix;
param_229 = (_e1203 - 0.12f);
param_230 = (9f * _e1205);
let _e1207 = bcCut_f((&param_229), (&param_230));
local_75 = mix(_e1199, _e939, vec3(_e1207));
continue;
} else {
break;
}
continuing {
let _e1454 = local_75;
phi_6951_ = _e1454;
phi_6946_ = false;
}
}
phi_6947_ = _e848;
loop {
let _e1211 = phi_6947_;
if _e1211 {
(*p_14) = _e690;
continue;
} else {
break;
}
continuing {
phi_6947_ = false;
}
}
let _e1212 = (*p_14);
let _e1213 = bcW;
param_231 = (_e1212 - vec2<f32>(((0.36f * _e1213) + 0.012f), 0.17f));
param_232 = vec2<f32>(0.028f, 0.066f);
param_233 = 0.02f;
let _e1218 = bcBox_f((&param_231), (&param_232), (&param_233));
let _e1460 = local_76;
phi_6949_ = _e1460;
phi_6948_ = _e848;
loop {
let _e1220 = phi_6949_;
let _e1222 = phi_6948_;
local_44 = _e1220;
if _e1222 {
param_234 = _e1220;
param_235 = (_e1218 - 0.006f);
bcBare_f((&param_234), (&param_235));
let _e1224 = param_234;
local_77 = _e1224;
continue;
} else {
break;
}
continuing {
let _e1462 = local_77;
phi_6949_ = _e1462;
phi_6948_ = false;
}
}
let _e1226 = local_44;
param_236 = _e1226;
param_237 = _e1218;
bcBlack_f((&param_236), (&param_237));
let _e1227 = param_236;
let _e1229 = local_45;
let _e1231 = (*p_14)[0u];
param_238 = (_e1231 * 14f);
let _e1233 = bcRip_f((&param_238));
let _e1240 = local_46;
let _e1245 = bcWash;
let _e1246 = bcWash;
let _e1248 = bcNight;
let _e1252 = bcPix;
param_239 = (abs((fract(((_e1229 * 110f) + (0.7f * _e1233))) - 0.5f)) - (0.6f * (1f - smoothstep(0.02f, 0.075f, _e1240))));
param_240 = (110f * _e1252);
let _e1254 = bcCut_f((&param_239), (&param_240));
let _e1256 = local_47;
let _e1260 = local_48;
if _e681 {
let _e1266 = local_49;
phi_6960_ = step(0f, _e1266);
} else {
phi_6960_ = 1f;
}
let _e1269 = phi_6960_;
phi_6970_ = mix(_e1227, (_e1227 * mix(_e1245, (_e1246 * 0.5f), vec3(_e1248))), vec3(((((_e1254 * step(_e1256, 0.07f)) * step(_e1260, 0f)) * step(_e669, 0f)) * _e1269)));
phi_6961_ = (_e669 >= 0f);
loop {
let _e1275 = phi_6970_;
let _e1277 = phi_6961_;
local_79 = _e1275;
if _e1277 {
let _e1279 = local_50;
let _e1281 = (*p_14)[0u];
param_241 = (_e1281 * 33f);
let _e1283 = bcRip_f((&param_241));
param_242 = _e1275;
param_243 = ((_e1279 - 0.02f) - (0.006f * _e1283));
bcBlack_f((&param_242), (&param_243));
let _e1286 = param_242;
local_78 = _e1286;
continue;
} else {
break;
}
continuing {
let _e1473 = local_78;
phi_6970_ = _e1473;
phi_6961_ = false;
}
}
let _e1478 = local_79;
phi_6969_ = _e1478;
phi_6962_ = _e681;
loop {
let _e1288 = phi_6969_;
let _e1290 = phi_6962_;
local_60 = _e1288;
if _e1290 {
let _e1292 = local_51;
let _e1295 = local_52;
let _e1298 = local_53;
param_244 = _e1288;
param_245 = max(max((_e1292 - 0.05f), _e1295), -(_e1298));
bcBlack_f((&param_244), (&param_245));
let _e1301 = param_244;
local_80 = _e1301;
continue;
} else {
break;
}
continuing {
let _e1480 = local_80;
phi_6969_ = _e1480;
phi_6962_ = false;
}
}
(*p_14) = _e690;
let _e1302 = (*p_14)[1u];
let _e1303 = (*p_14)[0u];
bcPix = _e691;
local_61 = (_e1302 + (0.035f * _e1303));
continue;
} else {
break;
}
continuing {
let _e1378 = local_60;
phi_6905_ = _e1378;
let _e1381 = local_61;
phi_6904_ = _e1381;
phi_6903_ = false;
}
}
let _e1307 = local_54;
let _e1312 = local_55;
param_246 = _e1312;
param_247 = (abs((_e1307 - 0.009f)) - 0.012f);
bcBlack_f((&param_246), (&param_247));
let _e1313 = param_246;
let _e1314 = (*p_14);
param_248 = ((_e1314 - _e622) - _e632);
param_249 = vec2<f32>(0.016f, 0.011f);
let _e1317 = bcEgg_f((&param_248), (&param_249));
param_250 = _e1313;
param_251 = (_e1317 + (0.1f * max(-(_e669), 0f)));
bcBlack_f((&param_250), (&param_251));
let _e1322 = param_250;
param_252 = _e1322;
let _e1324 = local_56;
param_253 = _e1324;
bcBlack_f((&param_252), (&param_253));
let _e1325 = param_252;
let _e1327 = (*crowd)[3u];
let _e1330 = (*crowd);
let _e1338 = b_2[0u];
param_254 = (abs((length(((_e589 - vec2<f32>(0f, 0.29f)) * vec2<f32>(0.27f, 1f))) - 0.044f)) - (0.004f * smoothstep(0f, 0.16f, _e1338)));
let _e1342 = bcOn_f((&param_254));
let _e1343 = b_2[1u];
let _e1346 = b_2[0u];
param_255 = (0.1f - abs((fract(((_e1346 * 22f) + (_e604 * 34f))) - 0.5f)));
param_256 = 0.05f;
let _e1354 = bcCut_f((&param_255), (&param_256));
param_257 = (_e611 + 0.004f);
let _e1356 = bcOn_f((&param_257));
let _e1358 = bcInk;
let _e1359 = bcPaper;
param_258 = min(min(max((abs(_e612) - _e596), (_e615 - 0.28f)), _e619), _e611);
let _e1362 = bcOn_f((&param_258));
return mix(((_e1325 * (1f - _e1327)) + _e1330.xyz), mix(_e1358, _e1359, vec3(mix((_e1342 * step(0.3f, _e1343)), _e1354, _e1356))), vec3(_e1362));
}
fn bcSkater_f(q_8: ptr<function, vec2<f32>>, way: ptr<function, f32>) -> f32 {
var param_259: f32;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var param_270: f32;
var param_271: vec2<f32>;
var param_272: vec2<f32>;
var param_273: vec2<f32>;
var param_274: f32;
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: f32;
let _e485 = (*way);
let _e488 = (*q_8)[1u];
let _e490 = (*q_8)[1u];
let _e495 = (*q_8)[0u];
(*q_8)[0u] = (_e495 - (((0.22f * _e485) * _e488) * (1f - (0.3f * _e490))));
let _e497 = bcHer;
let _e499 = (*way);
let _e501 = (*q_8)[0u];
let _e504 = (*q_8)[0u];
let _e505 = (*way);
let _e507 = (*q_8)[1u];
let _e513 = (*q_8)[1u];
param_259 = _e513;
let _e514 = bcCoat_f((&param_259));
let _e517 = (*q_8)[1u];
let _e520 = (*q_8)[1u];
let _e523 = (*q_8);
param_260 = (_e523 - vec2<f32>(0f, 0.845f));
param_261 = vec2<f32>(0.06f, 0.076f);
let _e525 = bcEgg_f((&param_260), (&param_261));
let _e526 = (*q_8);
param_262 = _e526;
let _e527 = bcHatOnly_f((&param_262));
let _e530 = (*way);
let _e533 = (*q_8);
param_263 = _e533;
param_264 = vec2<f32>((0.04f * _e530), 0.3f);
param_265 = vec2<f32>(0f, 0.015f);
param_266 = 0.028f;
let _e534 = bcSeg_f((&param_263), (&param_264), (&param_265), (&param_266));
let _e535 = (*way);
let _e538 = (*way);
let _e541 = (*q_8);
param_267 = _e541;
param_268 = vec2<f32>((-0.03f * _e535), 0.3f);
param_269 = vec2<f32>((-0.22f * _e538), 0.22f);
param_270 = 0.03f;
let _e542 = bcSeg_f((&param_267), (&param_268), (&param_269), (&param_270));
let _e545 = (*way);
let _e548 = (*way);
let _e551 = (*q_8);
param_271 = _e551;
param_272 = vec2<f32>((-0.22f * _e545), 0.22f);
param_273 = vec2<f32>((-0.37f * _e548), 0.2f);
param_274 = 0.02f;
let _e552 = bcSeg_f((&param_271), (&param_272), (&param_273), (&param_274));
let _e553 = (*way);
let _e556 = (*way);
let _e559 = (*q_8);
param_275 = _e559;
param_276 = vec2<f32>((-0.4f * _e553), 0.24f);
param_277 = vec2<f32>((-0.36f * _e556), 0.15f);
param_278 = 0.012f;
let _e560 = bcSeg_f((&param_275), (&param_276), (&param_277), (&param_278));
let _e563 = (*way);
let _e566 = (*way);
let _e569 = (*q_8);
param_279 = _e569;
param_280 = vec2<f32>((-0.2f * _e563), 0.57f);
param_281 = vec2<f32>((0.2f * _e566), 0.6f);
param_282 = 0.03f;
let _e570 = bcSeg_f((&param_279), (&param_280), (&param_281), (&param_282));
return min(min(min(min(max(max(((abs((_e504 + ((0.12f * _e505) * clamp((0.55f - _e507), 0f, 1f)))) - _e514) * 0.85f), ((mix(0.26f, 0.13f, _e497) - ((0.1f * _e499) * _e501)) - _e517)), (_e520 - 0.79f)), min(_e525, _e527)), min(_e534, _e542)), min(_e552, _e560)), _e570);
}
fn bcSail_f(q_9: ptr<function, vec2<f32>>, way_1: ptr<function, f32>) -> f32 {
let _e461 = (*way_1);
let _e463 = (*q_9)[0u];
let _e466 = (*q_9)[1u];
let _e470 = (*way_1);
let _e472 = (*q_9)[0u];
let _e475 = (*q_9)[1u];
let _e477 = (*q_9)[1u];
let _e481 = (*way_1);
let _e483 = (*q_9)[0u];
let _e486 = (*q_9)[1u];
let _e490 = (*way_1);
let _e491 = (*q_9)[0u];
let _e495 = (*q_9)[1u];
let _e497 = (*q_9)[1u];
let _e502 = (*q_9)[1u];
let _e506 = (*q_9)[0u];
let _e509 = (*q_9)[1u];
return min(min(max(max(((_e461 * _e463) - (0.34f * (1f - _e466))), (-(_e470) * _e472)), max((0.16f - _e475), (_e477 - 1f))), max(max((((-(_e481) * _e483) - 0.05f) - (0.26f * (0.8f - _e486))), ((_e490 * _e491) + 0.05f)), max((0.2f - _e495), (_e497 - 0.8f)))), max((abs((_e502 - 0.06f)) - 0.07f), ((abs(_e506) - 0.3f) - (0.8f * _e509))));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e460 = (*a_3);
let _e461 = cos(_e460);
let _e462 = (*a_3);
let _e463 = sin(_e462);
return mat2x2<f32>(vec2<f32>(_e461, -(_e463)), vec2<f32>(_e463, _e461));
}
fn bcHouses_f(c_15: ptr<function, vec3<f32>>, q_10: ptr<function, vec2<f32>>) {
var param_283: f32;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: f32;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: vec3<f32>;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: f32;
var param_293: f32;
var ws: vec2<f32>;
var id_2: vec2<f32>;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: vec2<f32>;
var param_297: f32;
var param_298: f32;
var param_299: vec3<f32>;
var param_300: f32;
var param_301: vec3<f32>;
var param_302: f32;
var param_303: f32;
var phi_6834_: i32;
var phi_6835_: f32;
var phi_6836_: f32;
var phi_3118_: bool;
var phi_6839_: bool;
var phi_3184_: bool;
var phi_6840_: bool;
phi_6834_ = 0i;
loop {
let _e485 = phi_6834_;
if (_e485 < 2i) {
let _e487 = f32(_e485);
let _e489 = (0.15f + (0.03f * _e487));
let _e491 = (*q_10)[0u];
let _e495 = ((_e491 / _e489) + (0.37f * (_e487 + 1f)));
let _e496 = floor(_e495);
param_283 = ((_e496 + (31f * _e487)) + 3f);
let _e500 = hash11_f((&param_283));
let _e502 = fract((_e500 * 37f));
let _e505 = (((_e495 - _e496) - 0.5f) * _e489);
let _e512 = given.uOwn[6i];
let _e513 = max(_e512, 0f);
let _e514 = (((0.145f + (0.09f * _e500)) - (0.045f * _e487)) * _e513);
let _e517 = (_e489 * (0.41f + (0.06f * _e487)));
let _e520 = step(0.45f, fract((_e500 * 13f)));
if (_e502 < 0.35f) {
phi_6836_ = (floor((((_e517 - abs(_e505)) / _e517) * 5f)) * 0.017f);
} else {
if (_e502 < 0.7f) {
phi_6835_ = ((_e517 - abs(_e505)) * 1.25f);
} else {
phi_6835_ = (0.07f * sqrt(clamp((1f - ((_e505 * _e505) / ((_e517 * _e517) * 0.7f))), 0f, 1f)));
}
let _e541 = phi_6835_;
phi_6836_ = _e541;
}
let _e543 = phi_6836_;
let _e544 = abs(_e505);
let _e547 = (*q_10)[1u];
let _e551 = max((_e544 - _e517), ((_e547 - _e514) - (_e543 * _e513)));
let _e554 = (*q_10)[1u];
param_284 = vec2<f32>((_e505 - (_e517 * 0.55f)), ((_e554 - _e514) - (0.06f * _e513)));
param_285 = vec2<f32>(0.008f, (0.032f * _e513));
param_286 = 0.001f;
let _e561 = bcBox_f((&param_284), (&param_285), (&param_286));
let _e562 = (*c_15);
param_287 = _e562;
param_288 = _e561;
bcBlack_f((&param_287), (&param_288));
let _e563 = param_287;
(*c_15) = _e563;
let _e564 = (*c_15);
let _e565 = bcWash;
let _e569 = given.uKind[(1i + _e485)];
param_289 = _e569;
param_290 = 0.8f;
let _e570 = bcRich_f((&param_289), (&param_290));
param_291 = mix(_e565, _e570, vec3<f32>(0.4f, 0.4f, 0.4f));
param_292 = (0.5f * step(0.5f, fract((_e500 * 71f))));
let _e576 = bcOf_f((&param_291), (&param_292));
let _e577 = bcInk;
let _e578 = bcNight;
param_293 = _e551;
let _e582 = bcOn_f((&param_293));
(*c_15) = mix(_e564, mix(_e576, _e577, vec3(max(_e520, _e578))), vec3(_e582));
let _e587 = vec2<f32>((_e517 * 0.6666667f), 0.044f);
ws = _e587;
let _e588 = (*q_10)[1u];
let _e592 = ((vec2<f32>(_e505, (_e588 - 0.012f)) / _e587) + vec2<f32>(0.5f, 0f));
let _e593 = floor(_e592);
id_2 = _e593;
let _e595 = given.uEnergy;
param_294 = ((_e593 + vec2((_e496 * 7f))) + vec2((_e487 * 3f)));
let _e604 = hash21_f((&param_294));
let _e606 = bcInk;
let _e607 = bcPaper;
let _e610 = bcPaper;
let _e612 = bcNight;
let _e618 = id_2[1u];
let _e619 = (_e618 > -0.5f);
phi_3118_ = _e619;
if _e619 {
let _e620 = id_2[1u];
let _e623 = ws[1u];
phi_3118_ = (((_e620 + 1f) * _e623) < _e514);
}
let _e627 = phi_3118_;
phi_6839_ = _e627;
loop {
let _e629 = phi_6839_;
if _e629 {
let _e630 = (*c_15);
let _e631 = bcInk;
let _e633 = bcNight;
param_295 = ((fract(_e592) - vec2<f32>(0.5f, 0.5f)) * _e587);
param_296 = vec2<f32>(0.0095f, 0.0135f);
param_297 = 0.001f;
let _e640 = bcBox_f((&param_295), (&param_296), (&param_297));
param_298 = _e640;
let _e641 = bcOn_f((&param_298));
(*c_15) = mix(_e630, mix(mix(mix(_e606, _e607, vec3(_e520)), (_e610 * vec3<f32>(1f, 0.85f, 0.5f)), vec3(max(_e612, (0.3f * _e520)))), _e631, vec3(((1f - step((0.4f - (0.3f * _e595)), _e604)) * _e633))), vec3(((_e641 * step(_e544, (_e517 * 0.98f))) * smoothstep(0.3f, 0.6f, _e513))));
continue;
} else {
break;
}
continuing {
phi_6839_ = false;
}
}
let _e651 = (*c_15);
param_299 = _e651;
param_300 = (abs(_e551) - 0.0026f);
bcBlack_f((&param_299), (&param_300));
let _e652 = param_299;
(*c_15) = _e652;
let _e653 = (*q_10)[1u];
let _e654 = (_e653 > _e514);
phi_3184_ = _e654;
if _e654 {
phi_3184_ = (_e544 < (_e517 - 0.004f));
}
let _e658 = phi_3184_;
phi_6840_ = _e658;
loop {
let _e660 = phi_6840_;
if _e660 {
let _e661 = (*c_15);
let _e662 = bcDark;
param_301 = _e662;
param_302 = 0.3f;
let _e663 = bcOf_f((&param_301), (&param_302));
param_303 = (abs((_e551 + 0.008f)) - 0.004f);
let _e667 = bcOn_f((&param_303));
(*c_15) = mix(_e661, _e663, vec3((_e667 * _e513)));
continue;
} else {
break;
}
continuing {
phi_6840_ = false;
}
}
continue;
} else {
break;
}
continuing {
phi_6834_ = (_e485 + 1i);
}
}
return;
}
fn bcPond_f(p_15: ptr<function, vec2<f32>>, crowd_1: ptr<function, vec4<f32>>, red_4: ptr<function, f32>) -> vec3<f32> {
var foot: vec2<f32>;
var top: vec2<f32>;
var r_4: vec2<f32>;
var param_304: f32;
var param_305: f32;
var param_306: f32;
var m_3: vec4<f32>;
var param_307: vec2<f32>;
var param_308: f32;
var param_309: f32;
var param_310: vec3<f32>;
var param_311: vec2<f32>;
var param_312: f32;
var k_3: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: vec3<f32>;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: f32;
var param_319: vec3<f32>;
var param_320: f32;
var param_321: vec3<f32>;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: f32;
var param_329: vec3<f32>;
var param_330: vec2<f32>;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var q_11: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: vec2<f32>;
var param_343: f32;
var param_344: f32;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: vec3<f32>;
var param_351: vec2<f32>;
var param_352: f32;
var param_353: vec3<f32>;
var param_354: f32;
var param_355: f32;
var param_356: vec2<f32>;
var param_357: vec2<f32>;
var param_358: f32;
var param_359: vec2<f32>;
var param_360: vec2<f32>;
var param_361: vec2<f32>;
var param_362: f32;
var param_363: vec2<f32>;
var param_364: vec2<f32>;
var param_365: f32;
var param_366: vec2<f32>;
var param_367: vec2<f32>;
var param_368: f32;
var param_369: f32;
var param_370: vec3<f32>;
var param_371: f32;
var param_372: vec2<f32>;
var param_373: f32;
var q_12: vec2<f32>;
var param_374: f32;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: vec3<f32>;
var param_378: f32;
var q_13: vec2<f32>;
var param_379: vec2<f32>;
var param_380: vec2<f32>;
var param_381: f32;
var param_382: vec2<f32>;
var param_383: vec2<f32>;
var param_384: f32;
var param_385: f32;
var param_386: vec2<f32>;
var param_387: f32;
var param_388: f32;
var param_389: vec2<f32>;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var phi_6845_: bool;
var phi_6849_: vec3<f32>;
var phi_6846_: bool;
var phi_6848_: vec3<f32>;
var phi_6847_: bool;
var phi_3499_: bool;
var phi_6892_: f32;
var phi_6874_: bool;
var phi_6881_: vec3<f32>;
var phi_6875_: bool;
var local_81: f32;
var phi_6880_: vec3<f32>;
var phi_6876_: bool;
var local_82: f32;
var phi_3812_: bool;
var phi_6884_: f32;
var phi_6877_: bool;
var phi_6889_: f32;
var phi_6888_: f32;
var local_83: f32;
var local_84: vec3<f32>;
var phi_6887_: vec3<f32>;
var phi_6886_: bool;
var local_85: vec3<f32>;
var phi_6854_: vec3<f32>;
var phi_6851_: bool;
var phi_6865_: i32;
var phi_6873_: vec3<f32>;
var phi_4156_: bool;
var phi_4162_: bool;
var phi_6870_: vec3<f32>;
var phi_6866_: bool;
var phi_6853_: vec3<f32>;
var phi_6852_: i32;
var phi_4281_: bool;
var phi_4287_: bool;
var phi_6859_: vec3<f32>;
var phi_6855_: bool;
var phi_6863_: vec3<f32>;
var phi_6862_: bool;
var local_86: vec3<f32>;
var local_87: vec3<f32>;
var local_88: vec3<f32>;
var local_89: vec3<f32>;
var local_90: f32;
var local_91: vec3<f32>;
var local_92: vec3<f32>;
var local_93: vec3<f32>;
var local_94: f32;
var local_95: f32;
var local_96: vec3<f32>;
var local_97: vec3<f32>;
var local_98: vec3<f32>;
var local_99: vec3<f32>;
var local_100: vec3<f32>;
var local_101: vec3<f32>;
var local_102: vec3<f32>;
var local_103: vec3<f32>;
let _e560 = bcPaper;
let _e562 = (*p_15)[1u];
let _e564 = max((0.38f - _e562), 0.02f);
let _e566 = (*p_15)[0u];
let _e570 = (0.012f * sin(((_e566 * 5f) + 1f)));
let _e571 = (0.215f + _e570);
let _e572 = bcW;
foot = vec2<f32>((0.52f * _e572), 0.19f);
let _e575 = bcW;
top = vec2<f32>((0.45f * _e575), 0.395f);
let _e579 = foot[0u];
let _e580 = bcW;
let _e584 = given.uOwn[6i];
let _e586 = max(-(_e584), 0f);
let _e588 = (_e584 < 0f);
phi_6845_ = _e588;
loop {
let _e590 = phi_6845_;
if _e590 {
let _e591 = (1.4f * _e586);
let _e592 = foot[0u];
foot[0u] = (_e592 + _e591);
let _e595 = top[0u];
top[0u] = (_e595 + _e591);
continue;
} else {
break;
}
continuing {
phi_6845_ = false;
}
}
let _e597 = (*p_15);
let _e598 = top;
let _e599 = (_e597 - _e598);
r_4 = _e599;
let _e600 = (*p_15)[1u];
phi_6849_ = _e560;
phi_6846_ = (_e600 < _e571);
loop {
let _e603 = phi_6849_;
let _e605 = phi_6846_;
local_88 = _e603;
if _e605 {
let _e606 = (*p_15)[1u];
let _e607 = (_e571 - _e606);
let _e610 = (*p_15)[0u];
let _e612 = (*p_15)[1u];
param_304 = ((_e610 * 11f) + (_e612 * 17f));
let _e615 = bcRip_f((&param_304));
let _e617 = ((log2(_e564) * 9f) + (0.6f * _e615));
let _e621 = (abs((fract(_e617) - 0.5f)) * 2f);
let _e622 = (*p_15)[0u];
let _e628 = given.uPad;
param_305 = (abs(((_e622 - mix(_e579, (0.34f * _e580), _e586)) + (0.1f * _e607))) - (((0.07f + (0.1f * _e628)) + (0.35f * _e607)) * (0.4f + _e621)));
param_306 = 0.004f;
let _e636 = bcCut_f((&param_305), (&param_306));
let _e641 = (_e636 * (0.25f + (0.75f * (1f - smoothstep(0.2f, 0.75f, _e607)))));
let _e642 = (*p_15)[0u];
let _e644 = bcW;
param_307 = vec2<f32>((0.14f + ((0.9f * _e642) / _e644)), (1.23f - (1.4f * exp2((floor(_e617) * 0.11111111f)))));
let _e653 = bcTint_f((&param_307));
m_3 = _e653;
let _e654 = bcDark;
let _e660 = bcPaper;
let _e663 = m_3[3u];
let _e668 = bcDay;
let _e673 = bcPix;
param_308 = (0.28f - _e621);
param_309 = ((18f * _e673) / _e564);
let _e676 = bcCut_f((&param_308), (&param_309));
param_310 = mix(mix(_e603, (_e603 * _e654), vec3((0.9f - (0.72f * _e641)))), (_e660 * mix(vec3<f32>(1f, 0.85f, 0.5f), _e653.xyz, vec3((0.8f * _e663)))), vec3(((_e641 * (0.85f - (0.6f * _e668))) * _e676)));
let _e680 = (*p_15);
param_311 = _e680;
param_312 = _e564;
let _e681 = bcGouge_f((&param_310), (&param_311), (&param_312));
local_87 = _e681;
continue;
} else {
break;
}
continuing {
let _e1229 = local_87;
phi_6849_ = _e1229;
phi_6846_ = false;
}
}
let _e682 = (*p_15)[1u];
let _e1233 = local_88;
phi_6848_ = _e1233;
phi_6847_ = (_e682 >= _e571);
loop {
let _e685 = phi_6848_;
let _e687 = phi_6847_;
local_85 = _e685;
if _e687 {
let _e688 = dot(_e599, _e599);
let _e689 = (_e688 < 0.1f);
phi_3499_ = _e689;
if _e689 {
phi_3499_ = (_e688 > 0.000001f);
}
let _e692 = phi_3499_;
phi_6892_ = 0f;
phi_6874_ = _e692;
loop {
let _e694 = phi_6892_;
let _e696 = phi_6874_;
local_81 = _e694;
local_82 = _e694;
if _e696 {
let _e698 = r_4[1u];
let _e700 = r_4[0u];
let _e701 = atan2(_e698, _e700);
let _e711 = abs((fract(((_e701 * 4.774648f) + (0.1f * sin((length(_e599) * 50f))))) - 0.5f));
let _e714 = given.uPad;
let _e718 = given.uCue;
let _e722 = given.uMic;
let _e729 = bcDay;
local_90 = (((((0.085f + (0.015f * _e714)) + (0.05f * _e718)) + (0.03f * _e722)) * (0.5f + ((_e711 * 1.5f) * (_e711 * 2f)))) * (1f - (0.6f * _e729)));
continue;
} else {
break;
}
continuing {
let _e1240 = local_90;
phi_6892_ = _e1240;
phi_6874_ = false;
}
}
phi_6881_ = _e685;
phi_6875_ = _e588;
loop {
let _e734 = phi_6881_;
let _e736 = phi_6875_;
local_92 = _e734;
if _e736 {
let _e737 = (*p_15);
let _e738 = bcW;
let _e744 = (_e737 - vec2<f32>((0.34f * _e738), ((_e570 + -0.08500001f) + (0.33f * _e586))));
k_3 = _e744;
let _e745 = length(_e744);
let _e747 = given.uPad;
let _e751 = k_3[1u];
let _e753 = k_3[0u];
let _e754 = atan2(_e751, _e753);
let _e764 = (abs((fract(((_e754 * 7.002817f) + (0.06f * sin((_e745 * 40f))))) - 0.5f)) * 2f);
let _e765 = (_e745 - (0.21f + (0.015f * _e747)));
let _e769 = given.uCue;
let _e773 = given.uMic;
param_313 = (_e765 - ((((0.05f + (0.04f * _e747)) + (0.05f * _e769)) + (0.03f * _e773)) * (0.35f + (_e764 * _e764))));
let _e780 = bcOn_f((&param_313));
let _e783 = local_81;
param_314 = (length(_e599) - _e783);
let _e785 = bcOn_f((&param_314));
param_315 = _e734;
let _e787 = (*p_15);
param_316 = _e787;
param_317 = 0.24f;
param_318 = max(_e780, _e785);
let _e788 = bcSky_f((&param_315), (&param_316), (&param_317), (&param_318));
let _e791 = given.uKind[0i];
param_319 = _e791;
param_320 = 0.95f;
let _e792 = bcRich_f((&param_319), (&param_320));
param_321 = _e792;
param_322 = 0.8f;
let _e793 = bcOf_f((&param_321), (&param_322));
param_323 = _e765;
let _e794 = bcOn_f((&param_323));
let _e797 = bcPaper;
let _e798 = (*p_15)[1u];
let _e800 = (*p_15)[0u];
let _e802 = (*p_15)[1u];
param_324 = ((_e800 * 6f) + (_e802 * 21f));
let _e805 = bcRip_f((&param_324));
let _e811 = (*p_15)[1u];
let _e817 = bcPix;
param_325 = (abs((fract(((_e798 * 62f) + (1.4f * _e805))) - 0.5f)) - (0.34f * (1f - smoothstep(0f, 0.13f, (_e811 - _e571)))));
param_326 = (62f * _e817);
let _e819 = bcCut_f((&param_325), (&param_326));
param_327 = _e765;
let _e820 = bcOn_f((&param_327));
local_91 = mix(mix(_e788, _e793, vec3(_e794)), _e797, vec3((_e819 * _e820)));
continue;
} else {
break;
}
continuing {
let _e1244 = local_91;
phi_6881_ = _e1244;
phi_6875_ = false;
}
}
let _e1249 = local_92;
phi_6880_ = _e1249;
phi_6876_ = (_e584 >= 0f);
loop {
let _e826 = phi_6880_;
let _e828 = phi_6876_;
local_84 = _e826;
if _e828 {
let _e831 = local_82;
param_328 = (length(_e599) - _e831);
let _e833 = bcOn_f((&param_328));
param_329 = _e826;
let _e834 = (*p_15);
param_330 = _e834;
param_331 = 0.24f;
param_332 = _e833;
let _e835 = bcSky_f((&param_329), (&param_330), (&param_331), (&param_332));
local_93 = _e835;
continue;
} else {
break;
}
continuing {
let _e1251 = local_93;
phi_6880_ = _e1251;
phi_6876_ = false;
}
}
let _e836 = (*p_15)[0u];
param_333 = (_e836 * 8f);
let _e838 = bcRip_f((&param_333));
let _e841 = (*p_15)[0u];
param_334 = (_e841 * 47f);
let _e843 = bcRip_f((&param_334));
let _e849 = (_e571 + (((0.035f + (0.03f * _e838)) + (0.016f * _e843)) * (1f - (0.93f * _e586))));
let _e850 = (*p_15)[1u];
let _e852 = (*p_15)[0u];
let _e854 = ((_e852 * 7f) + 0.3f);
param_335 = (floor(_e854) + 2f);
let _e857 = hash11_f((&param_335));
let _e862 = max(((0.09f + (0.16f * _e857)) * (1f - _e586)), 0.001f);
let _e865 = (_e857 - 0.5f);
let _e869 = (*p_15)[1u];
q_11 = vec2<f32>((((fract(_e854) - 0.5f) - (0.3f * _e865)) * 0.14285715f), (_e869 - _e571));
let _e874 = q_11[1u];
let _e878 = q_11[0u];
q_11[0u] = (_e878 + (((0.06f * _e865) * _e874) / _e862));
let _e882 = ((_e584 > -0.99f) && (_e857 > 0.3f));
phi_3812_ = _e882;
if _e882 {
let _e883 = q_11[1u];
phi_3812_ = (_e883 < (_e862 + 0.06f));
}
let _e887 = phi_3812_;
phi_6884_ = (_e850 - _e849);
phi_6877_ = _e887;
loop {
let _e889 = phi_6884_;
let _e891 = phi_6877_;
local_83 = _e889;
if _e891 {
let _e893 = q_11[1u];
let _e898 = q_11;
param_336 = _e898;
param_337 = vec2<f32>(0f, 0f);
param_338 = vec2<f32>(0f, _e862);
param_339 = (0.007f - (0.0056f * clamp((_e893 / _e862), 0f, 1f)));
let _e899 = bcSeg_f((&param_336), (&param_337), (&param_338), (&param_339));
let _e901 = q_11[0u];
let _e903 = q_11[1u];
let _e906 = q_11[0u];
phi_6889_ = min(_e889, _e899);
phi_6888_ = 0f;
loop {
let _e912 = phi_6889_;
let _e914 = phi_6888_;
local_94 = _e912;
if (_e914 < 4f) {
let _e917 = ((0.14f * _e862) * _e914);
param_340 = vec2<f32>(abs(_e901), ((_e903 - (0.42f * _e862)) - (0.015f * step(_e906, 0f))));
param_341 = vec2<f32>(0f, _e917);
param_342 = vec2<f32>((0.045f - (0.008f * _e914)), (_e917 + 0.055f));
param_343 = 0.0022f;
let _e923 = bcSeg_f((&param_340), (&param_341), (&param_342), (&param_343));
local_95 = min(_e912, _e923);
continue;
} else {
break;
}
continuing {
let _e1261 = local_95;
phi_6889_ = _e1261;
phi_6888_ = (_e914 + 1f);
}
}
continue;
} else {
break;
}
continuing {
let _e1257 = local_94;
phi_6884_ = _e1257;
phi_6877_ = false;
}
}
let _e926 = (*p_15)[0u];
param_344 = floor((_e926 * 11f));
let _e929 = hash11_f((&param_344));
let _e931 = (*p_15)[1u];
let _e934 = (*p_15)[0u];
let _e939 = (*p_15)[1u];
param_345 = vec2<f32>(((fract((_e934 * 11f)) - 0.5f) * 0.09090909f), ((_e939 - _e571) - 0.016f));
param_346 = vec2<f32>(0.0065f, 0.008f);
param_347 = 0.001f;
let _e943 = bcBox_f((&param_345), (&param_346), (&param_347));
param_348 = _e943;
let _e944 = bcOn_f((&param_348));
let _e946 = bcInk;
let _e947 = bcPaper;
let _e952 = local_83;
param_349 = _e952;
let _e953 = bcOn_f((&param_349));
let _e956 = local_84;
phi_6887_ = mix(_e956, mix(_e946, (_e947 * vec3<f32>(1f, 0.85f, 0.5f)), vec3(((step(0.55f, _e929) * step(_e931, _e849)) * _e944))), vec3(_e953));
phi_6886_ = (_e584 > 0f);
loop {
let _e960 = phi_6887_;
let _e962 = phi_6886_;
local_89 = _e960;
if _e962 {
let _e963 = (*p_15)[0u];
let _e964 = (*p_15)[1u];
param_350 = _e960;
param_351 = vec2<f32>(_e963, (_e964 - _e571));
bcHouses_f((&param_350), (&param_351));
let _e967 = param_350;
local_96 = _e967;
continue;
} else {
break;
}
continuing {
let _e1267 = local_96;
phi_6887_ = _e1267;
phi_6886_ = false;
}
}
continue;
} else {
break;
}
continuing {
let _e1235 = local_89;
phi_6848_ = _e1235;
phi_6847_ = false;
}
}
let _e968 = (*p_15)[1u];
let _e972 = (*p_15)[0u];
param_352 = (_e972 * 33f);
let _e974 = bcRip_f((&param_352));
let _e978 = local_85;
param_353 = _e978;
param_354 = ((abs((_e968 - _e571)) - 0.0035f) - (0.004f * _e974));
bcBlack_f((&param_353), (&param_354));
let _e979 = param_353;
param_355 = -0.3f;
let _e980 = rot_f((&param_355));
let _e981 = (_e980 * _e599);
param_356 = _e981;
param_357 = vec2<f32>(0.016f, 0.022f);
param_358 = 0.006f;
let _e982 = bcBox_f((&param_356), (&param_357), (&param_358));
let _e983 = (*p_15);
param_359 = _e983;
let _e984 = foot;
param_360 = _e984;
let _e985 = top;
param_361 = _e985;
param_362 = 0.0045f;
let _e986 = bcSeg_f((&param_359), (&param_360), (&param_361), (&param_362));
let _e987 = (*p_15);
let _e988 = foot;
param_363 = (_e987 - _e988);
param_364 = vec2<f32>(0.022f, 0.006f);
param_365 = 0.006f;
let _e990 = bcBox_f((&param_363), (&param_364), (&param_365));
param_366 = (_e981 - vec2<f32>(0f, 0.028f));
param_367 = vec2<f32>(0.025f, 0.005f);
param_368 = 0.003f;
let _e993 = bcBox_f((&param_366), (&param_367), (&param_368));
let _e995 = min(min(_e986, _e990), min(_e982, _e993));
let _e996 = bcPaper;
param_369 = (_e995 - 0.004f);
let _e998 = bcOn_f((&param_369));
let _e999 = (*p_15)[1u];
param_370 = mix(_e979, _e996, vec3((_e998 * step(_e999, (0.295f + max(_e584, 0f))))));
param_371 = _e995;
bcBlack_f((&param_370), (&param_371));
let _e1006 = param_370;
let _e1007 = bcPaper;
let _e1009 = given.uLoop;
param_372 = vec2<f32>(_e1009, 0.5f);
let _e1011 = bcTint_f((&param_372));
let _e1014 = given.uEnergy;
param_373 = (_e982 + 0.005f);
let _e1020 = bcOn_f((&param_373));
phi_6854_ = mix(_e1006, (_e1007 * mix(vec3<f32>(1f, 0.85f, 0.5f), _e1011.xyz, vec3((0.3f * _e1014)))), vec3(_e1020));
phi_6851_ = _e588;
loop {
let _e1024 = phi_6854_;
let _e1026 = phi_6851_;
local_100 = _e1024;
if _e1026 {
phi_6865_ = 0i;
phi_6873_ = _e1024;
loop {
let _e1028 = phi_6865_;
let _e1030 = phi_6873_;
local_97 = _e1030;
if (_e1028 < 4i) {
let _e1032 = f32(_e1028);
let _e1036 = (((0.05f + (0.035f * _e1032)) * _e586) + 0.0001f);
let _e1043 = given.uTravel;
let _e1045 = (_e1032 * 2f);
let _e1054 = (*p_15);
let _e1055 = bcW;
q_12 = ((_e1054 - vec2<f32>(((((-0.62f + (0.36f * _e1032)) + ((0.09f * _e1032) * _e1032)) + (0.1f * sin((((_e1043 * 0.04f) + _e1045) + (0.4f * sin((6.2831855f * _e1009))))))) * _e1055), ((_e570 + 0.197f) - ((0.012f * _e1032) * _e1032)))) / vec2(_e1036));
let _e1066 = given.uTime;
param_374 = (0.06f * sin(((_e1066 * 0.4f) + _e1045)));
let _e1071 = rot_f((&param_374));
let _e1072 = q_12;
q_12 = (_e1071 * _e1072);
let _e1075 = q_12[0u];
let _e1077 = (abs(_e1075) < 0.5f);
phi_4156_ = _e1077;
if _e1077 {
let _e1079 = q_12[1u];
phi_4156_ = (_e1079 > -0.3f);
}
let _e1082 = phi_4156_;
phi_4162_ = _e1082;
if _e1082 {
let _e1084 = q_12[1u];
phi_4162_ = (_e1084 < 1.1f);
}
let _e1087 = phi_4162_;
phi_6870_ = _e1030;
phi_6866_ = _e1087;
loop {
let _e1089 = phi_6870_;
let _e1091 = phi_6866_;
local_98 = _e1089;
if _e1091 {
let _e1094 = q_12;
param_375 = _e1094;
param_376 = select(-1f, 1f, (_e1032 < 1.5f));
let _e1095 = bcSail_f((&param_375), (&param_376));
param_377 = _e1089;
param_378 = (_e1095 * _e1036);
bcBlack_f((&param_377), (&param_378));
let _e1097 = param_377;
local_99 = _e1097;
continue;
} else {
break;
}
continuing {
let _e1282 = local_99;
phi_6870_ = _e1282;
phi_6866_ = false;
}
}
continue;
} else {
break;
}
continuing {
phi_6865_ = (_e1028 + 1i);
let _e1277 = local_98;
phi_6873_ = _e1277;
}
}
continue;
} else {
break;
}
continuing {
let _e1272 = local_97;
phi_6854_ = _e1272;
phi_6851_ = false;
}
}
let _e1286 = local_100;
phi_6853_ = _e1286;
phi_6852_ = 0i;
loop {
let _e1100 = phi_6853_;
let _e1102 = phi_6852_;
local_86 = _e1100;
if (_e1102 < 3i) {
let _e1104 = f32(_e1102);
let _e1106 = given.uTravel;
let _e1117 = ((((_e1106 * (0.11f + (0.017f * _e1104))) + (_e1104 * 1.75f)) + 2.2f) + (0.35f * sin(((6.2831855f * _e1009) + _e1104))));
let _e1122 = sin(_e1117);
let _e1124 = ((0.28f + (0.16f * _e1104)) + ((0.04f + (0.025f * _e1104)) * _e1122));
let _e1125 = bcTall;
let _e1130 = (((_e1125 * _e1124) * 1.05f) * max((1f - _e586), 0.0001f));
let _e1131 = (*p_15);
let _e1137 = given.uSpace;
let _e1142 = given.uPhrase;
let _e1148 = bcW;
q_13 = ((_e1131 - vec2<f32>((((0.36f + (0.05f * _e1104)) + ((((0.24f + (0.02f * _e1104)) + (0.05f * _e1137)) + ((0.07f * _e1104) * _e1142)) * cos(_e1117))) * _e1148), (0.38f - _e1124))) / vec2(_e1130));
let _e1156 = q_13[0u];
let _e1158 = (abs(_e1156) < 0.75f);
phi_4281_ = _e1158;
if _e1158 {
let _e1160 = q_13[1u];
phi_4281_ = (_e1160 > -0.12f);
}
let _e1163 = phi_4281_;
phi_4287_ = _e1163;
if _e1163 {
let _e1165 = q_13[1u];
phi_4287_ = (_e1165 < 1.2f);
}
let _e1168 = phi_4287_;
phi_6859_ = _e1100;
phi_6855_ = _e1168;
loop {
let _e1170 = phi_6859_;
let _e1172 = phi_6855_;
local_101 = _e1170;
if _e1172 {
let _e1176 = ((-1.35f * _e1122) / (0.35f + abs(_e1122)));
let _e1177 = bcPix;
let _e1178 = (_e1177 / _e1130);
param_379 = vec2<f32>(((_e1104 * 3f) + 2f), 77f);
bcWho_f((&param_379));
bcPale = 0f;
bcLoad = 0.95f;
bcSide = -1f;
let _e1182 = q_13;
param_380 = _e1182;
param_381 = _e1176;
let _e1183 = bcSkater_f((&param_380), (&param_381));
let _e1184 = bcInk;
let _e1185 = q_13;
param_382 = (_e1185 - vec2<f32>(-0.16f, -0.02f));
param_383 = vec2<f32>(0.42f, 0.016f);
let _e1187 = bcEgg_f((&param_382), (&param_383));
param_384 = _e1187;
param_385 = _e1178;
let _e1188 = bcCut_f((&param_384), (&param_385));
let _e1194 = q_13[1u];
let _e1196 = q_13[1u];
let _e1200 = q_13[0u];
q_13[0u] = (_e1200 - (((0.22f * _e1176) * _e1194) * (1f - (0.3f * _e1196))));
phi_6863_ = mix(_e1170, _e1184, vec3((0.85f * _e1188)));
phi_6862_ = (_e1183 < (2f * _e1178));
loop {
let _e1205 = phi_6863_;
let _e1207 = phi_6862_;
local_102 = _e1205;
if _e1207 {
let _e1209 = (*red_4);
let _e1211 = q_13;
param_386 = _e1211;
param_387 = _e1183;
param_388 = _e1178;
param_389 = vec2<f32>(9f, 9f);
param_390 = select(_e1209, 1f, (_e1102 == 1i));
param_391 = 0f;
let _e1212 = bcPrint_f((&param_386), (&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
param_392 = _e1183;
param_393 = _e1178;
let _e1213 = bcCut_f((&param_392), (&param_393));
local_103 = mix(_e1205, _e1212, vec3(_e1213));
continue;
} else {
break;
}
continuing {
let _e1298 = local_103;
phi_6863_ = _e1298;
phi_6862_ = false;
}
}
continue;
} else {
break;
}
continuing {
let _e1294 = local_102;
phi_6859_ = _e1294;
phi_6855_ = false;
}
}
continue;
} else {
break;
}
continuing {
let _e1288 = local_101;
phi_6853_ = _e1288;
phi_6852_ = (_e1102 + 1i);
}
}
let _e1218 = (*crowd_1)[3u];
let _e1221 = local_86;
let _e1223 = (*crowd_1);
return ((_e1221 * (1f - _e1218)) + _e1223.xyz);
}
fn bcEdge_f(D_3: ptr<function, f32>) -> vec2<f32> {
let _e461 = given.uDrone;
let _e464 = given.uLow;
let _e469 = given.uOwn[1i];
let _e473 = given.uCue;
let _e479 = given.uTime;
let _e481 = (*D_3);
let _e486 = (((((0.16f * _e461) + (0.05f * _e464)) + (0.5f * _e469)) + ((0.72f * _e473) * (1f - _e473))) + (0.015f * sin(((_e479 * 0.11f) + (_e481 * 4f)))));
let _e488 = given.uVar;
if (_e488 > 0.5f) {
let _e490 = (*D_3);
let _e495 = bcW;
let _e499 = (*D_3);
let _e504 = bcW;
let _e506 = (*D_3);
return vec2<f32>(((mix(0.13f, 0.55f, clamp(((_e490 - 0.38f) * 1.6666666f), 0f, 1f)) * _e495) + (_e486 * 0.8f)), ((mix(-0.02f, 0.2f, clamp(((_e499 - 0.4f) * 1.8181818f), 0f, 1f)) * _e504) - (0.05f * sin((_e506 * 9f)))));
}
let _e512 = (*D_3);
let _e515 = (*D_3);
let _e521 = (*D_3);
let _e525 = (*D_3);
let _e530 = bcW;
return vec2<f32>((((((mix(-0.62f, 0.2f, smoothstep(0.14f, 0.75f, _e512)) + (0.12f * sin(((_e515 * 8.5f) + 0.6f)))) - (0.1f * smoothstep(0.8f, 1.2f, _e521))) - (0.5f * smoothstep(0.17f, 0.3f, (0.47f - _e525)))) * _e530) + _e486), 0f);
}
fn bcCrowd_f(p_16: ptr<function, vec2<f32>>, red_5: ptr<function, f32>) -> vec4<f32> {
var acc_3: vec4<f32>;
var param_394: f32;
var param_395: vec2<f32>;
var param_396: f32;
var param_397: f32;
var param_398: vec4<f32>;
var param_399: vec2<f32>;
var param_400: f32;
var param_401: f32;
var param_402: f32;
var param_403: vec2<f32>;
var param_404: bool;
var param_405: f32;
var param_406: f32;
var param_407: vec2<f32>;
var param_408: f32;
var param_409: f32;
var param_410: vec2<f32>;
var param_411: vec4<f32>;
var param_412: vec3<f32>;
var param_413: f32;
var phi_6827_: f32;
var phi_6826_: i32;
var phi_2359_: bool;
var phi_6830_: bool;
var phi_2414_: bool;
var phi_6828_: bool;
var local_104: f32;
let _e483 = given.uVar;
let _e485 = given.uTravel;
let _e487 = ((_e483 * _e485) * 0.045f);
let _e488 = floor(_e487);
let _e490 = (*p_16)[1u];
let _e492 = max((0.38f - _e490), 0.001f);
let _e493 = (_e487 - _e488);
let _e494 = bcTall;
let _e502 = max(0f, ceil((_e493 - (log((_e492 / (1.75f - (2.38f * _e494)))) * 4.1838045f))));
let _e506 = bcFrom;
acc_3 = vec4<f32>(0f, 0f, 0f, 0f);
phi_6827_ = (1.75f * pow(1.27f, (_e493 - _e502)));
phi_6826_ = 0i;
loop {
let _e510 = phi_6827_;
let _e512 = phi_6826_;
let _e515 = ((_e512 < 5i) && (_e510 > max(_e506, (_e492 * 0.9433963f))));
phi_2359_ = _e515;
if _e515 {
let _e517 = acc_3[3u];
phi_2359_ = (_e517 < 0.99f);
}
let _e520 = phi_2359_;
if _e520 {
param_394 = _e510;
let _e521 = bcEdge_f((&param_394));
param_395 = _e521;
let _e523 = (*p_16)[0u];
param_396 = _e523;
param_397 = _e510;
let _e524 = bcMass_f((&param_395), (&param_396), (&param_397));
phi_6830_ = (_e524 > -1.05f);
loop {
let _e527 = phi_6830_;
if _e527 {
let _e531 = acc_3;
param_398 = _e531;
let _e532 = (*p_16);
param_399 = _e532;
let _e533 = (*red_5);
param_400 = _e533;
param_401 = ((f32(_e512) + _e502) + _e488);
param_402 = _e510;
param_403 = _e521;
param_404 = false;
bcRow_f((&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404));
let _e534 = param_398;
acc_3 = _e534;
continue;
} else {
break;
}
continuing {
phi_6830_ = false;
}
}
local_104 = (_e510 * 0.78740156f);
continue;
} else {
break;
}
continuing {
let _e586 = local_104;
phi_6827_ = _e586;
phi_6826_ = (_e512 + 1i);
}
}
let _e537 = bcFrom;
let _e538 = (_e492 > _e537);
phi_2414_ = _e538;
if _e538 {
let _e540 = acc_3[3u];
phi_2414_ = (_e540 < 0.99f);
}
let _e543 = phi_2414_;
phi_6828_ = _e543;
loop {
let _e545 = phi_6828_;
if _e545 {
let _e549 = (*p_16)[0u];
let _e551 = (*p_16)[1u];
param_405 = ((_e549 * 19f) + (_e551 * 9f));
let _e554 = bcRip_f((&param_405));
let _e559 = abs((fract(((log2(_e492) * 14f) + (0.5f * _e554))) - 0.5f));
param_406 = _e492;
let _e560 = bcEdge_f((&param_406));
param_407 = _e560;
let _e561 = (*p_16)[0u];
param_408 = _e561;
param_409 = _e492;
let _e562 = bcMass_f((&param_407), (&param_408), (&param_409));
let _e564 = bcFrom;
let _e571 = bcInk;
let _e572 = bcPaper;
let _e573 = (*p_16);
param_410 = _e573;
let _e574 = bcFlash_f((&param_410));
let _e581 = acc_3;
param_411 = _e581;
param_412 = mix(_e571, _e572, vec3((clamp((_e574 * 1.5f), 0f, 1f) * step(0.3f, _e559))));
param_413 = smoothstep(0f, 0.1f, (min((_e562 - 1.5f), (((_e492 - _e564) - 0.05f) * 30f)) + _e559));
bcUnder_f((&param_411), (&param_412), (&param_413));
let _e582 = param_411;
acc_3 = _e582;
continue;
} else {
break;
}
continuing {
phi_6828_ = false;
}
}
let _e583 = acc_3;
return _e583;
}
fn render_f(p_17: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_414: vec3<f32>;
var param_415: f32;
var param_416: f32;
var param_417: f32;
var crowd_2: vec4<f32>;
var param_418: vec2<f32>;
var param_419: f32;
var param_420: vec2<f32>;
var param_421: vec4<f32>;
var param_422: f32;
var param_423: vec2<f32>;
var param_424: vec4<f32>;
var param_425: f32;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: vec2<f32>;
var param_430: f32;
var param_431: f32;
var phi_6987_: vec3<f32>;
var phi_6067_: bool;
var phi_6995_: vec3<f32>;
var phi_6988_: bool;
var phi_6994_: vec3<f32>;
var phi_6989_: bool;
var phi_6993_: vec3<f32>;
var phi_6990_: bool;
var phi_6992_: vec3<f32>;
var phi_6991_: bool;
var local_105: vec3<f32>;
var local_106: vec3<f32>;
var local_107: vec3<f32>;
var local_108: vec3<f32>;
var local_109: vec3<f32>;
var local_110: vec3<f32>;
var local_111: vec3<f32>;
var local_112: vec3<f32>;
let _e481 = given.uOwn[4i];
let _e483 = exp2((0.5f * _e481));
let _e486 = given.uRes[1u];
bcPix = (_e483 / _e486);
let _e490 = given.uRes[0u];
bcW = clamp(((_e490 / _e486) * 0.56179774f), 0.42f, 1.25f);
bcTall = (0.32f * exp2((-0.12f * _e481)));
let _e497 = bcW;
bcVx = (-0.05f * _e497);
let _e500 = given.uVar;
bcFrom = mix(0.19f, 0.38f, _e500);
let _e504 = given.uOwn[0i];
bcNight = clamp(_e504, 0f, 1f);
bcDay = clamp(-(_e504), 0f, 1f);
let _e508 = bcW;
let _e510 = vec2<f32>((-0.05f * _e508), 0.1f);
let _e511 = (*p_17);
let _e512 = (*p_17);
(*p_17) = (((_e512 - _e510) * _e483) + _e510);
let _e516 = (*p_17);
let _e519 = (*p_17);
let _e525 = (*p_17);
let _e528 = (*p_17);
let _e534 = (*p_17);
(*p_17) = (_e534 + ((sin(((_e516.yx * 71f) + (sin((_e519 * 43f)) * 2f))) + sin(((_e525.yx * 133f) + (_e528 * 29f)))) * 0.0008f));
let _e537 = given.uHits;
let _e538 = (1f - _e537);
let _e539 = (_e500 < 0.5f);
if _e539 {
let _e541 = bcW;
phi_6987_ = vec3<f32>((mix(-0.7f, -0.05f, _e538) * _e541), mix(0f, -0.25f, _e538), _e537);
} else {
let _e546 = bcW;
phi_6987_ = vec3<f32>((mix(0f, 0.4f, _e538) * _e546), mix(-0.1f, -0.4f, _e538), _e537);
}
let _e551 = phi_6987_;
bcGap = _e551;
let _e554 = given.uOwn[5i];
let _e556 = vec3((_e554 < 0f));
let _e559 = vec3(abs(_e554));
bcPaper = mix(vec3<f32>(0.935f, 0.885f, 0.78f), select(vec3<f32>(0.8f, 0.85f, 0.8f), vec3<f32>(0.93f, 0.79f, 0.7f), _e556), _e559);
bcWash = mix(vec3<f32>(0.47f, 0.58f, 0.6f), select(vec3<f32>(0.86f, 0.68f, 0.22f), vec3<f32>(0.8f, 0.36f, 0.24f), _e556), _e559);
let _e563 = bcWash;
let _e566 = given.uKind[1i];
param_414 = _e566;
param_415 = 0.6f;
let _e567 = bcRich_f((&param_414), (&param_415));
bcWash = mix(_e563, _e567, vec3<f32>(0.18f, 0.18f, 0.18f));
let _e569 = bcWash;
let _e571 = bcNight;
bcDark = mix(vec3<f32>(1f, 1f, 1f), mix(_e569, vec3<f32>(0.2f, 0.25f, 0.36f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e571));
let _e575 = (*p_17)[1u];
let _e578 = (*p_17)[0u];
param_416 = ((_e575 * 400f) + (5f * sin((_e578 * 4f))));
let _e583 = bcRip_f((&param_416));
let _e585 = (*p_17)[0u];
let _e587 = (*p_17)[1u];
param_417 = ((_e585 * 11f) + (_e587 * 57f));
let _e590 = bcRip_f((&param_417));
let _e591 = ((1.3f * _e583) * _e590);
bcInk = (vec3<f32>(0.075f, 0.065f, 0.065f) + vec3((0.05f * smoothstep(0.62f, 0.9f, _e591))));
let _e598 = bcPaper;
bcPaper = (_e598 * (0.985f + (0.02f * _e591)));
let _e602 = given.uOwn[3i];
let _e603 = clamp(_e602, 0f, 1f);
let _e605 = clamp(-(_e602), 0f, 1f);
let _e607 = given.uKeys;
let _e609 = clamp((_e607 * 1.5f), 0f, 1f);
let _e610 = (*p_17);
param_418 = _e610;
param_419 = _e609;
let _e611 = bcCrowd_f((&param_418), (&param_419));
crowd_2 = _e611;
phi_6067_ = _e539;
if _e539 {
let _e614 = crowd_2[3u];
phi_6067_ = (_e614 < 0.99f);
}
let _e617 = phi_6067_;
phi_6995_ = _e611.xyz;
phi_6988_ = _e617;
loop {
let _e619 = phi_6995_;
let _e621 = phi_6988_;
local_107 = _e619;
if _e621 {
let _e622 = (*p_17);
param_420 = _e622;
param_421 = _e611;
param_422 = _e609;
let _e623 = bcPond_f((&param_420), (&param_421), (&param_422));
local_106 = _e623;
continue;
} else {
break;
}
continuing {
let _e710 = local_106;
phi_6995_ = _e710;
phi_6988_ = false;
}
}
let _e714 = local_107;
phi_6994_ = _e714;
phi_6989_ = (_e500 > 0.5f);
loop {
let _e626 = phi_6994_;
let _e628 = phi_6989_;
local_109 = _e626;
if _e628 {
let _e629 = (*p_17);
param_423 = _e629;
param_424 = _e611;
param_425 = _e609;
let _e630 = bcFerry_f((&param_423), (&param_424), (&param_425));
local_108 = _e630;
continue;
} else {
break;
}
continuing {
let _e716 = local_108;
phi_6994_ = _e716;
phi_6989_ = false;
}
}
let _e720 = local_109;
phi_6993_ = _e720;
phi_6990_ = (_e605 > 0f);
loop {
let _e633 = phi_6993_;
let _e635 = phi_6990_;
local_111 = _e633;
if _e635 {
let _e636 = (*p_17)[1u];
let _e638 = (*p_17)[0u];
let _e640 = (*p_17)[1u];
param_426 = ((_e638 * 7f) + (_e640 * 9f));
let _e643 = bcRip_f((&param_426));
let _e646 = (*p_17)[1u];
let _e648 = (*p_17)[0u];
let _e651 = given.uTime;
let _e660 = (_e605 * mix(0.1f, 1f, (1f - smoothstep(0.25f, 0.75f, ((0.38f - _e646) + (0.06f * sin(((_e648 * 4f) + (0.1f * _e651)))))))));
let _e661 = bcPaper;
let _e667 = bcPix;
param_427 = (abs((fract(((_e636 * 80f) + (1.4f * _e643))) - 0.5f)) - (0.5f * _e660));
param_428 = (80f * _e667);
let _e669 = bcCut_f((&param_427), (&param_428));
local_110 = mix(_e633, _e661, vec3((_e669 * smoothstep(0.02f, 0.1f, _e660))));
continue;
} else {
break;
}
continuing {
let _e722 = local_110;
phi_6993_ = _e722;
phi_6990_ = false;
}
}
let _e726 = local_111;
phi_6992_ = _e726;
phi_6991_ = (_e603 > 0f);
loop {
let _e676 = phi_6992_;
let _e678 = phi_6991_;
local_105 = _e676;
if _e678 {
let _e679 = bcWash;
let _e685 = bcPaper;
let _e689 = given.uTime;
let _e690 = (_e689 * 0.8f);
param_429 = vec2<f32>(((dot(_e511, vec2<f32>(0.3f, 1f)) * 4f) + (_e690 - (floor((_e690 / 512f)) * 512f))), (dot(_e511, vec2<f32>(1f, -0.3f)) * 46f));
param_430 = (0.5f * _e603);
param_431 = (46f / _e486);
let _e701 = bcDash_f((&param_429), (&param_430), (&param_431));
local_112 = mix((_e676 * mix(vec3<f32>(1f, 1f, 1f), (_e679 + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3((0.8f * _e603)))), _e685, vec3(_e701));
continue;
} else {
break;
}
continuing {
let _e728 = local_112;
phi_6992_ = _e728;
phi_6991_ = false;
}
}
let _e705 = local_105;
return _e705;
}
fn worldStand_f(p_18: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_432: f32;
var phi_6997_: f32;
let _e463 = given.uStand[0u];
param_432 = _e463;
let _e464 = rot_f((&param_432));
let _e465 = (*p_18);
(*p_18) = (_e464 * _e465);
let _e469 = given.uBend[0u];
if (_e469 > 1.5f) {
let _e471 = (6.2831855f / _e469);
let _e472 = (*p_18);
let _e473 = length(_e472);
if (_e473 > 0.00001f) {
let _e476 = (*p_18)[1u];
let _e478 = (*p_18)[0u];
phi_6997_ = atan2(_e476, _e478);
} else {
phi_6997_ = 0f;
}
let _e481 = phi_6997_;
let _e488 = abs(((_e481 - (floor((_e481 / _e471)) * _e471)) - (3.1415927f / _e469)));
(*p_18) = (vec2<f32>(cos(_e488), sin(_e488)) * _e473);
}
let _e495 = given.uBend[1u];
let _e497 = (*p_18);
let _e498 = (*p_18);
let _e503 = (*p_18);
(*p_18) = (_e503 * max(0.2f, (1f + ((0.55f * _e495) * dot(_e497, _e498)))));
let _e507 = given.uBend[2u];
let _e510 = (*p_18)[1u];
let _e513 = given.uTime;
let _e517 = (*p_18)[1u];
let _e525 = (*p_18)[0u];
let _e530 = (*p_18)[0u];
let _e539 = (*p_18);
(*p_18) = (_e539 + (vec2<f32>((sin(((_e510 * 9f) + (_e513 * 0.53f))) + (0.6f * sin(((_e517 * 21f) - (_e513 * 0.71f))))), (sin(((_e525 * 8f) - (_e513 * 0.47f))) + (0.6f * sin(((_e530 * 19f) + (_e513 * 0.67f)))))) * (0.02f * _e507)));
let _e541 = (*p_18);
let _e544 = given.uStand[3u];
let _e548 = given.uStand;
return ((_e541 / vec2(_e544)) + _e548.yz);
}
fn main_1() {
var param_433: vec2<f32>;
var param_434: vec2<f32>;
var param_435: vec3<f32>;
var param_436: vec2<f32>;
var param_437: vec3<f32>;
var param_438: f32;
var param_439: vec3<f32>;
var param_440: vec2<f32>;
var phi_6789_: vec2<f32>;
var phi_6790_: vec3<f32>;
let _e468 = gl_FragCoord_1[0u];
let _e471 = given.uRes[1u];
let _e473 = gl_FragCoord_1[1u];
let _e475 = gl_FragCoord_1;
let _e480 = vec4<f32>(_e468, (_e471 - _e473), _e475.z, _e475.w).xy;
let _e482 = given.uRes;
let _e486 = ((_e480 - (_e482 * 0.5f)) / vec2(_e471));
let _e488 = given.uSize;
let _e491 = (_e486 / vec2((0.5f + _e488)));
let _e493 = given.uWorld;
let _e494 = (_e493 > 0.5f);
phi_6789_ = _e491;
if _e494 {
param_433 = _e491;
let _e495 = worldStand_f((&param_433));
phi_6789_ = _e495;
}
let _e497 = phi_6789_;
param_434 = _e497;
let _e498 = render_f((&param_434));
let _e499 = max(_e498, vec3<f32>(0f, 0f, 0f));
phi_6790_ = _e499;
if _e494 {
param_435 = _e499;
param_436 = _e486;
let _e500 = worldColour_f((&param_435), (&param_436));
phi_6790_ = _e500;
}
let _e502 = phi_6790_;
param_437 = _e502;
let _e504 = given.uHue;
param_438 = _e504;
let _e505 = hueShift_f((&param_437), (&param_438));
param_439 = _e505;
let _e506 = grade_f((&param_439));
let _e508 = given.uTime;
param_440 = (_e480 + vec2((fract(_e508) * 91.7f)));
let _e513 = hash21_f((&param_440));
let _e518 = clamp((_e506 + vec3(((_e513 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e518.x, _e518.y, _e518.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
