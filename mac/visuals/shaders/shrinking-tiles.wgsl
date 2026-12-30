struct SiLeaf {
tone: f32,
kind: f32,
edge: f32,
rib: f32,
ribs: f32,
side: f32,
small: f32,
mid: vec2<f32>,
out2_: vec2<f32>,
}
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
var<private> siJ: vec2<f32>;
var<private> siLz: vec2<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> siGoA: vec2<f32>;
var<private> siGoB: vec2<f32>;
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
var phi_5610_: bool;
let _e449 = given.uCalm;
let _e450 = (_e449 <= 0f);
phi_5610_ = _e450;
if _e450 {
let _e452 = given.uPull;
phi_5610_ = (_e452 <= 0f);
}
let _e455 = phi_5610_;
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
var phi_6157_: f32;
var phi_6158_: vec3<f32>;
var phi_6159_: f32;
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
phi_6157_ = _e469;
if (_e472 > 0f) {
let _e474 = (*c_5);
(*c_5) = max((_e474 + vec3((_e472 * (1f - (2f * min(_e469, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e482 = (*c_5);
param_3 = _e482;
let _e483 = worldLight_f((&param_3));
phi_6157_ = _e483;
}
let _e485 = phi_6157_;
let _e487 = given.uToned;
if (_e487 > 0f) {
let _e489 = clamp(_e485, 0f, 1f);
if (_e489 < 0.5f) {
let _e493 = given.uTones[0i];
let _e496 = given.uTones[1i];
phi_6158_ = mix(_e493, _e496, vec3(smoothstep(0f, 0.5f, _e489)));
} else {
let _e502 = given.uTones[1i];
let _e505 = given.uTones[2i];
phi_6158_ = mix(_e502, _e505, vec3(smoothstep(0.5f, 1f, _e489)));
}
let _e510 = phi_6158_;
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
phi_6159_ = mix(1f, (1f - _e535), -(_e537));
} else {
phi_6159_ = mix(1f, _e535, _e537);
}
let _e544 = phi_6159_;
let _e545 = (*c_5);
let _e547 = given.uMist;
(*c_5) = mix(_e545, _e547.xyz, vec3(clamp((_e530 * mix(1f, (1.4f * _e544), abs(_e537))), 0f, 1f)));
}
let _e556 = (*c_5);
let _e558 = given.uEdge;
let _e559 = (*p_1);
return (_e556 * (1f - (_e558 * smoothstep(0.3f, 1.05f, length((_e559 * vec2<f32>(0.8f, 1.1f)))))));
}
fn siCue_f(r_1: ptr<function, f32>) -> f32 {
let _e445 = (*r_1);
let _e450 = given.uCue;
let _e453 = ((2f * atanh(min(_e445, 0.995f))) - (5.5f * (1f - _e450)));
return (smoothstep(0f, 0.25f, _e450) * exp(((-(_e453) * _e453) * 2.2f)));
}
fn siEdges_f(w: ptr<function, vec2<f32>>, chir: ptr<function, f32>) -> vec2<f32> {
var phi_5788_: f32;
var phi_5787_: f32;
var phi_5790_: f32;
var phi_5789_: f32;
let _e447 = (*w)[0u];
let _e449 = clamp((_e447 * 1.8328013f), 0f, 1f);
let _e451 = (*w)[1u];
let _e452 = (*w)[0u];
let _e456 = clamp((atan2(_e451, (1.1892071f - _e452)) * 2.546479f), 0f, 1f);
let _e461 = ((0.085f * sin((3.1415927f * _e449))) * (0.35f + _e449));
let _e464 = (-0.05f * sin((3.1415927f * _e456)));
let _e467 = given.uOwn[1i];
phi_5788_ = _e464;
phi_5787_ = _e461;
if (_e467 > 0f) {
phi_5788_ = (_e464 + ((_e467 * 0.032f) * sin((9.424778f * _e456))));
phi_5787_ = (_e461 + (((_e467 * 0.04f) * sin((15.707963f * _e449))) * (0.4f + (0.6f * _e449))));
}
let _e483 = phi_5788_;
let _e485 = phi_5787_;
phi_5790_ = _e483;
phi_5789_ = _e485;
if (_e467 < 0f) {
let _e487 = (1f + _e467);
phi_5790_ = (_e483 * _e487);
phi_5789_ = (_e485 * _e487);
}
let _e491 = phi_5790_;
let _e493 = phi_5789_;
let _e494 = (*w)[1u];
let _e495 = (*chir);
let _e498 = (*w);
let _e502 = (*chir);
return vec2<f32>((_e494 - (_e495 * _e493)), ((length((_e498 - vec2<f32>(1.1892071f, 0f))) - 0.6435943f) - (_e502 * _e491)));
}
fn siDiv_f(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e447 = (*a)[0u];
let _e449 = (*b)[0u];
let _e452 = (*a)[1u];
let _e454 = (*b)[1u];
let _e457 = (*a)[1u];
let _e458 = (*b)[0u];
let _e460 = (*a)[0u];
let _e461 = (*b)[1u];
let _e465 = (*b);
let _e466 = (*b);
return (vec2<f32>(((_e447 * _e449) + (_e452 * _e454)), ((_e457 * _e458) - (_e460 * _e461))) / vec2(max(dot(_e465, _e466), 0.000000001f)));
}
fn siConj_f(a_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e446 = (*a_1)[0u];
let _e448 = (*a_1)[1u];
return vec2<f32>(_e446, -(_e448));
}
fn siMul_f(a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e447 = (*a_2)[0u];
let _e449 = (*b_1)[0u];
let _e452 = (*a_2)[1u];
let _e454 = (*b_1)[1u];
let _e457 = (*a_2)[0u];
let _e458 = (*b_1)[1u];
let _e460 = (*a_2)[1u];
let _e461 = (*b_1)[0u];
return vec2<f32>(((_e447 * _e449) - (_e452 * _e454)), ((_e457 * _e458) + (_e460 * _e461)));
}
fn siTone_f(z: ptr<function, vec2<f32>>) -> f32 {
var w_1: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var d: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var o: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var phi_5820_: f32;
var phi_5818_: f32;
var phi_5817_: i32;
var phi_5821_: f32;
var phi_5823_: f32;
var phi_5822_: f32;
var phi_5827_: f32;
var phi_5826_: f32;
var local: f32;
var local_1: f32;
let _e467 = siGoA;
param_5 = _e467;
let _e468 = (*z);
param_6 = _e468;
let _e469 = siMul_f((&param_5), (&param_6));
let _e470 = siGoB;
let _e472 = siGoB;
param_7 = _e472;
let _e473 = siConj_f((&param_7));
param_8 = _e473;
let _e474 = (*z);
param_9 = _e474;
let _e475 = siMul_f((&param_8), (&param_9));
let _e476 = siGoA;
param_10 = _e476;
let _e477 = siConj_f((&param_10));
param_11 = (_e469 + _e470);
param_12 = (_e475 + _e477);
let _e479 = siDiv_f((&param_11), (&param_12));
w_1 = _e479;
phi_5820_ = 1f;
phi_5818_ = 1f;
phi_5817_ = 0i;
loop {
let _e481 = phi_5820_;
let _e483 = phi_5818_;
let _e485 = phi_5817_;
phi_5827_ = _e483;
phi_5826_ = _e481;
if (_e485 < 12i) {
let _e488 = w_1[1u];
let _e490 = w_1[0u];
let _e495 = floor(((atan2(_e488, (_e490 + 0.0000001f)) * 1.2732395f) + 0.5f));
let _e498 = (_e495 * -0.7853982f);
let _e502 = w_1;
param_13 = _e502;
param_14 = vec2<f32>(cos(_e498), sin(_e498));
let _e503 = siMul_f((&param_13), (&param_14));
w_1 = _e503;
phi_5821_ = _e483;
if ((_e495 - (floor((_e495 / 2f)) * 2f)) > 0.5f) {
phi_5821_ = -(_e483);
}
let _e511 = phi_5821_;
let _e512 = w_1[1u];
phi_5823_ = _e511;
phi_5822_ = _e481;
if (_e512 < 0f) {
let _e514 = w_1[1u];
w_1[1u] = -(_e514);
phi_5823_ = -(_e511);
phi_5822_ = -(_e481);
}
let _e519 = phi_5823_;
let _e521 = phi_5822_;
let _e522 = w_1;
param_15 = _e522;
let _e523 = siConj_f((&param_15));
let _e524 = (_e523 - vec2<f32>(1.1892071f, 0f));
let _e525 = dot(_e524, _e524);
if (_e525 >= 0.41421363f) {
phi_5827_ = _e519;
phi_5826_ = _e521;
break;
}
param_16 = _e524;
let _e527 = siConj_f((&param_16));
w_1 = (vec2<f32>(1.1892071f, 0f) + ((_e527 * 0.41421363f) / vec2(max(_e525, 0.000001f))));
local = -(_e521);
local_1 = -(_e519);
continue;
} else {
break;
}
continuing {
let _e582 = local;
phi_5820_ = _e582;
let _e585 = local_1;
phi_5818_ = _e585;
phi_5817_ = (_e485 + 1i);
}
}
let _e537 = phi_5827_;
let _e539 = phi_5826_;
let _e540 = w_1;
param_17 = _e540;
param_18 = _e539;
let _e541 = siEdges_f((&param_17), (&param_18));
d = _e541;
let _e542 = w_1;
param_19 = _e542;
let _e543 = siConj_f((&param_19));
param_20 = _e543;
param_21 = vec2<f32>(0.70710677f, 0.70710677f);
let _e544 = siMul_f((&param_20), (&param_21));
param_22 = _e544;
param_23 = -(_e539);
let _e546 = siEdges_f((&param_22), (&param_23));
o = _e546;
let _e548 = d[0u];
let _e552 = d[1u];
let _e555 = d[0u];
let _e557 = d[1u];
let _e561 = o[0u];
let _e564 = o[1u];
let _e569 = (*z);
let _e570 = (*z);
let _e575 = w_1;
return (((((_e537 * sign(_e548)) * sign(_e552)) * min(min(abs(_e555), abs(_e557)), min(abs(_e561), abs(_e564)))) * max((1f - dot(_e569, _e570)), 0f)) / max((1f - dot(_e575, _e575)), 0.05f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_356_: bool;
var phi_363_: bool;
var phi_370_: bool;
let _e446 = (*uv)[0u];
let _e447 = (_e446 < 0f);
phi_356_ = _e447;
if !(_e447) {
let _e449 = (*uv)[0u];
phi_356_ = (_e449 > 1f);
}
let _e452 = phi_356_;
phi_363_ = _e452;
if !(_e452) {
let _e455 = (*uv)[1u];
phi_363_ = (_e455 < 0f);
}
let _e458 = phi_363_;
phi_370_ = _e458;
if !(_e458) {
let _e461 = (*uv)[1u];
phi_370_ = (_e461 > 1f);
}
let _e464 = phi_370_;
if _e464 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e465 = (*uv);
let _e466 = textureSample(uMapT, uMapS, _e465);
return _e466;
}
fn siDeep_f(c_6: ptr<function, vec3<f32>>, l: ptr<function, f32>) -> vec3<f32> {
let _e446 = (*c_6);
let _e447 = (*c_6);
(*c_6) = mix(_e446, vec3(dot(_e447, vec3<f32>(0.3f, 0.6f, 0.1f))), vec3<f32>(0.15f, 0.15f, 0.15f));
let _e451 = (*c_6);
let _e452 = (*l);
let _e454 = (*c_6);
return ((_e451 * _e452) / vec3(max(dot(_e454, vec3<f32>(0.3f, 0.6f, 0.1f)), 0.12f)));
}
fn siInk_f(f: ptr<function, SiLeaf>, at: ptr<function, vec2<f32>>, base: ptr<function, vec3<f32>>, l_1: ptr<function, f32>, ring: ptr<function, f32>) -> vec3<f32> {
var param_24: vec3<f32>;
var param_25: f32;
var m: vec4<f32>;
var param_26: vec2<f32>;
var param_27: vec3<f32>;
var param_28: f32;
var phi_5828_: vec3<f32>;
var phi_5829_: f32;
var phi_5830_: f32;
var phi_5831_: vec3<f32>;
var phi_5834_: vec3<f32>;
var phi_5835_: vec3<f32>;
let _e455 = (*base);
let _e457 = (*f).kind;
if (_e457 < 0.5f) {
let _e461 = given.uKind[0i];
phi_5828_ = _e461;
} else {
let _e464 = given.uKind[1i];
phi_5828_ = _e464;
}
let _e466 = phi_5828_;
param_24 = _e466;
let _e467 = (*l_1);
param_25 = _e467;
let _e468 = siDeep_f((&param_24), (&param_25));
let _e469 = (*f).kind;
if (_e469 < 0.5f) {
let _e472 = given.uDrone;
phi_5829_ = _e472;
} else {
let _e474 = given.uPad;
phi_5829_ = _e474;
}
let _e476 = phi_5829_;
let _e481 = (*at)[0u];
let _e485 = (*at)[1u];
param_26 = vec2<f32>((0.5f + (_e481 * 0.58823526f)), (0.5f - (_e485 * 0.9090909f)));
let _e489 = piece_f((&param_26));
m = _e489;
let _e490 = _e489.xyz;
let _e492 = m[3u];
let _e496 = (*l_1);
param_27 = (_e490 / vec3(max(_e492, 0.05f)));
param_28 = (_e496 * 1.15f);
let _e498 = siDeep_f((&param_27), (&param_28));
let _e499 = m[3u];
let _e501 = given.uEnergy;
let _e507 = mix(mix(_e455, _e468, vec3((0.75f * _e476))), _e498, vec3((clamp((_e499 * (0.7f + _e501)), 0f, 1f) * 0.85f)));
let _e510 = given.uOwn[4i];
phi_5834_ = _e507;
if (_e510 > 0f) {
let _e512 = (*f).kind;
if (_e512 < 0.5f) {
let _e515 = given.uDrone;
phi_5830_ = _e515;
} else {
let _e517 = given.uPad;
phi_5830_ = _e517;
}
let _e519 = phi_5830_;
let _e520 = (*f).kind;
if (_e520 < 0.5f) {
let _e524 = given.uKind[0i];
phi_5831_ = _e524;
} else {
let _e527 = given.uKind[1i];
phi_5831_ = _e527;
}
let _e529 = phi_5831_;
let _e533 = m[3u];
let _e537 = m[3u];
phi_5834_ = mix(_e507, mix((_e529 * (0.82f + (0.35f * _e519))), (_e490 / vec3(max(_e533, 0.05f))), vec3((0.55f * clamp((_e537 * (0.5f + _e501)), 0f, 1f)))), vec3(_e510));
}
let _e547 = phi_5834_;
phi_5835_ = _e547;
if (_e510 < 0f) {
let _e555 = m[3u];
phi_5835_ = mix(_e547, ((mix(vec3<f32>(1f, 1f, 1f), (_e547 / vec3(max(dot(_e547, vec3<f32>(0.3f, 0.6f, 0.1f)), 0.05f))), vec3<f32>(0.22f, 0.22f, 0.22f)) * 0.82f) * (1f - (0.1f * clamp(_e555, 0f, 1f)))), vec3(-(_e510)));
}
let _e564 = phi_5835_;
let _e567 = (*ring);
return (_e564 * (1f + (((0.3f + (0.6f * _e501)) * _e567) * (1f - (0.7f * abs(_e510))))));
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e445 = (*a_3);
let _e446 = cos(_e445);
let _e447 = (*a_3);
let _e448 = sin(_e447);
return mat2x2<f32>(vec2<f32>(_e446, -(_e448)), vec2<f32>(_e448, _e446));
}
fn siUp_f(x: ptr<function, f32>) -> f32 {
let _e445 = (*x);
return max(_e445, 0f);
}
fn siTwist_f(z_1: ptr<function, vec2<f32>>, way: ptr<function, f32>) -> vec2<f32> {
var param_29: f32;
var param_30: f32;
let _e450 = given.uOwn[7i];
if (_e450 <= 0f) {
let _e452 = (*z_1);
return _e452;
}
let _e453 = (*z_1);
let _e454 = (*z_1);
param_29 = (1f - dot(_e453, _e454));
let _e457 = siUp_f((&param_29));
let _e458 = (*way);
param_30 = ((((_e458 * _e450) * 1.9f) * _e457) * _e457);
let _e463 = rot_f((&param_30));
let _e464 = (*z_1);
return (_e463 * _e464);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e445 = (*x_1);
let _e447 = (clamp(_e445, 0f, 1f) * 15f);
let _e449 = i32(floor(_e447));
let _e452 = given.uBands[_e449];
let _e457 = given.uBands[min((_e449 + 1i), 15i)];
return mix(_e452, _e457, fract(_e447));
}
fn siRing_f(r_2: ptr<function, f32>) -> f32 {
var param_31: f32;
let _e446 = (*r_2);
param_31 = (0.36f * atanh(min(_e446, 0.96f)));
let _e450 = band_f((&param_31));
return _e450;
}
fn siVeins_f(w_2: ptr<function, vec2<f32>>, chir_1: ptr<function, f32>, near: ptr<function, f32>) -> vec4<f32> {
var q_1: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var d_1: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var param_36: vec2<f32>;
var param_37: vec2<f32>;
var param_38: f32;
let _e456 = (*w_2);
param_32 = _e456;
param_33 = vec2<f32>(0.9238795f, -0.38268343f);
let _e457 = siMul_f((&param_32), (&param_33));
q_1 = _e457;
let _e459 = q_1[0u];
let _e460 = (_e459 * 1.5537738f);
let _e461 = (1f - _e460);
let _e463 = q_1[1u];
let _e464 = (*chir_1);
let _e470 = ((_e463 * _e464) - (((0.45f * _e461) * _e460) * (0.8f - _e460)));
let _e471 = abs(_e470);
let _e478 = (((_e461 - (_e471 * 1.0876416f)) - ((_e471 * 0.7768869f) * (_e471 * 1.5537738f))) * 9f);
let _e479 = floor(_e478);
let _e480 = (*w_2);
param_34 = _e480;
let _e481 = siConj_f((&param_34));
param_35 = _e481;
param_36 = vec2<f32>(0.70710677f, 0.70710677f);
let _e482 = siMul_f((&param_35), (&param_36));
let _e483 = (*chir_1);
param_37 = _e482;
param_38 = -(_e483);
let _e485 = siEdges_f((&param_37), (&param_38));
d_1 = _e485;
let _e486 = (*near);
let _e488 = d_1[0u];
let _e491 = d_1[1u];
let _e495 = (min(_e486, min(abs(_e488), abs(_e491))) - 0.014f);
let _e511 = abs((fract(_e478) - 0.5f));
return vec4<f32>(_e461, (_e470 * 1.5537738f), (_e471 - mix(0.011f, 0.002f, clamp(_e461, 0f, 1f))), ((_e511 * 0.05470552f) - (min(0.0054f, (0.14f * _e495)) + select(0f, -1f, (((_e495 < 0f) || (_e479 < -0.5f)) || (_e479 > 7.5f))))));
}
fn siFind_f(z_2: ptr<function, vec2<f32>>) -> SiLeaf {
var a_4: vec2<f32>;
var b_2: vec2<f32>;
var w_3: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var d_2: vec2<f32>;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec2<f32>;
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var o_1: SiLeaf;
var ve: vec4<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var eo: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var e: vec2<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var phi_5799_: f32;
var phi_5794_: f32;
var phi_5792_: f32;
var phi_5791_: i32;
var phi_5795_: f32;
var phi_5807_: f32;
var phi_5796_: f32;
var phi_5806_: f32;
var phi_5802_: f32;
var local_2: f32;
var phi_5810_: f32;
var phi_5804_: f32;
var phi_5811_: f32;
var phi_5808_: f32;
var phi_5814_: vec2<f32>;
var phi_5816_: vec2<f32>;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
let _e522 = siGoA;
a_4 = _e522;
let _e523 = siGoB;
b_2 = _e523;
param_39 = _e522;
let _e524 = (*z_2);
param_40 = _e524;
let _e525 = siMul_f((&param_39), (&param_40));
let _e526 = b_2;
param_41 = _e526;
let _e528 = siConj_f((&param_41));
param_42 = _e528;
let _e529 = (*z_2);
param_43 = _e529;
let _e530 = siMul_f((&param_42), (&param_43));
let _e531 = a_4;
param_44 = _e531;
let _e532 = siConj_f((&param_44));
param_45 = (_e525 + _e526);
param_46 = (_e530 + _e532);
let _e534 = siDiv_f((&param_45), (&param_46));
w_3 = _e534;
phi_5799_ = 1f;
phi_5794_ = 1f;
phi_5792_ = 1f;
phi_5791_ = 0i;
loop {
let _e536 = phi_5799_;
let _e538 = phi_5794_;
let _e540 = phi_5792_;
let _e542 = phi_5791_;
local_2 = _e536;
local_6 = _e536;
phi_5806_ = _e540;
phi_5802_ = _e538;
if (_e542 < 14i) {
let _e545 = w_3[1u];
let _e547 = w_3[0u];
let _e552 = floor(((atan2(_e545, (_e547 + 0.0000001f)) * 1.2732395f) + 0.5f));
let _e555 = (_e552 * -0.3926991f);
let _e558 = vec2<f32>(cos(_e555), sin(_e555));
param_47 = _e558;
param_48 = _e558;
let _e559 = siMul_f((&param_47), (&param_48));
let _e560 = w_3;
param_49 = _e560;
param_50 = _e559;
let _e561 = siMul_f((&param_49), (&param_50));
w_3 = _e561;
let _e562 = a_4;
param_51 = _e562;
param_52 = _e558;
let _e563 = siMul_f((&param_51), (&param_52));
a_4 = _e563;
let _e564 = b_2;
param_53 = _e564;
param_54 = _e558;
let _e565 = siMul_f((&param_53), (&param_54));
b_2 = _e565;
phi_5795_ = _e540;
if ((_e552 - (floor((_e552 / 2f)) * 2f)) > 0.5f) {
phi_5795_ = -(_e540);
}
let _e573 = phi_5795_;
let _e574 = w_3[1u];
phi_5807_ = _e573;
phi_5796_ = _e538;
if (_e574 < 0f) {
let _e576 = w_3[1u];
w_3[1u] = -(_e576);
let _e579 = a_4[1u];
a_4[1u] = -(_e579);
let _e582 = b_2[1u];
b_2[1u] = -(_e582);
phi_5807_ = -(_e573);
phi_5796_ = -(_e538);
}
let _e587 = phi_5807_;
let _e589 = phi_5796_;
let _e590 = w_3;
param_55 = _e590;
let _e591 = siConj_f((&param_55));
let _e592 = (_e591 - vec2<f32>(1.1892071f, 0f));
let _e593 = dot(_e592, _e592);
local_5 = _e587;
if (_e593 >= 0.41421363f) {
phi_5806_ = _e587;
phi_5802_ = _e589;
break;
}
param_56 = _e592;
let _e595 = siConj_f((&param_56));
w_3 = (vec2<f32>(1.1892071f, 0f) + ((_e595 * 0.41421363f) / vec2(max(_e593, 0.000001f))));
let _e601 = a_4;
param_57 = _e601;
let _e602 = siConj_f((&param_57));
param_58 = vec2<f32>(0f, 1.1892071f);
param_59 = _e602;
let _e603 = siMul_f((&param_58), (&param_59));
param_60 = vec2<f32>(0f, 1f);
let _e604 = b_2;
param_61 = _e604;
let _e605 = siMul_f((&param_60), (&param_61));
let _e607 = b_2;
param_62 = _e607;
let _e608 = siConj_f((&param_62));
param_63 = vec2<f32>(0f, 1.1892071f);
param_64 = _e608;
let _e609 = siMul_f((&param_63), (&param_64));
param_65 = vec2<f32>(0f, 1f);
let _e610 = a_4;
param_66 = _e610;
let _e611 = siMul_f((&param_65), (&param_66));
a_4 = ((_e603 - _e605) * vec2<f32>(1.5537738f, 1.5537738f));
b_2 = ((_e609 - _e611) * vec2<f32>(1.5537738f, 1.5537738f));
local_3 = -(_e536);
local_4 = -(_e589);
continue;
} else {
break;
}
continuing {
let _e827 = local_3;
phi_5799_ = _e827;
let _e830 = local_4;
phi_5794_ = _e830;
let _e833 = local_5;
phi_5792_ = _e833;
phi_5791_ = (_e542 + 1i);
}
}
let _e619 = phi_5806_;
let _e621 = phi_5802_;
let _e622 = w_3;
param_67 = _e622;
param_68 = _e621;
let _e623 = siEdges_f((&param_67), (&param_68));
d_2 = _e623;
let _e625 = d_2[0u];
let _e628 = d_2[1u];
let _e630 = min(abs(_e625), abs(_e628));
let _e631 = d_2[1u];
let _e843 = local_6;
phi_5810_ = _e843;
phi_5804_ = _e621;
if (_e631 < 0f) {
let _e633 = w_3;
param_69 = _e633;
let _e634 = siConj_f((&param_69));
let _e635 = (_e634 - vec2<f32>(1.1892071f, 0f));
param_70 = _e635;
let _e636 = siConj_f((&param_70));
w_3 = (vec2<f32>(1.1892071f, 0f) + ((_e636 * 0.41421363f) / vec2(max(dot(_e635, _e635), 0.000001f))));
let _e643 = a_4;
param_71 = _e643;
let _e644 = siConj_f((&param_71));
param_72 = vec2<f32>(0f, 1.1892071f);
param_73 = _e644;
let _e645 = siMul_f((&param_72), (&param_73));
param_74 = vec2<f32>(0f, 1f);
let _e646 = b_2;
param_75 = _e646;
let _e647 = siMul_f((&param_74), (&param_75));
let _e649 = b_2;
param_76 = _e649;
let _e650 = siConj_f((&param_76));
param_77 = vec2<f32>(0f, 1.1892071f);
param_78 = _e650;
let _e651 = siMul_f((&param_77), (&param_78));
param_79 = vec2<f32>(0f, 1f);
let _e652 = a_4;
param_80 = _e652;
let _e653 = siMul_f((&param_79), (&param_80));
a_4 = ((_e645 - _e647) * vec2<f32>(1.5537738f, 1.5537738f));
b_2 = ((_e651 - _e653) * vec2<f32>(1.5537738f, 1.5537738f));
let _e659 = local_2;
phi_5810_ = -(_e659);
phi_5804_ = -(_e621);
}
let _e662 = phi_5810_;
let _e664 = phi_5804_;
let _e665 = d_2[0u];
phi_5811_ = _e664;
phi_5808_ = _e619;
if (_e665 < 0f) {
let _e668 = w_3[1u];
w_3[1u] = -(_e668);
let _e671 = a_4[1u];
a_4[1u] = -(_e671);
let _e674 = b_2[1u];
b_2[1u] = -(_e674);
phi_5811_ = -(_e664);
phi_5808_ = -(_e619);
}
let _e679 = phi_5811_;
let _e681 = phi_5808_;
let _e682 = (*z_2);
let _e683 = (*z_2);
o_1.small = max((1f - dot(_e682, _e683)), 0f);
let _e688 = o_1.small;
let _e689 = w_3;
let _e693 = (_e688 / max((1f - dot(_e689, _e689)), 0.05f));
o_1.tone = (_e681 * _e662);
o_1.kind = (0.5f + (0.5f * _e681));
o_1.edge = (_e630 * _e693);
param_81 = _e689;
param_82 = _e679;
param_83 = _e630;
let _e701 = siVeins_f((&param_81), (&param_82), (&param_83));
ve = _e701;
let _e703 = ve[1u];
o_1.side = _e703;
let _e706 = ve[2u];
o_1.rib = (_e706 * _e693);
let _e710 = ve[3u];
o_1.ribs = (_e710 * _e693);
let _e715 = given.uOwn[2i];
if (_e715 != 0f) {
let _e718 = (0.06f * abs(_e715));
let _e719 = o_1.rib;
o_1.rib = (_e719 + _e718);
let _e721 = o_1.ribs;
o_1.ribs = (_e721 + _e718);
let _e723 = w_3;
param_84 = _e723;
let _e724 = siConj_f((&param_84));
param_85 = _e724;
param_86 = vec2<f32>(0.70710677f, 0.70710677f);
let _e725 = siMul_f((&param_85), (&param_86));
param_87 = _e725;
param_88 = -(_e679);
let _e727 = siEdges_f((&param_87), (&param_88));
eo = _e727;
let _e729 = eo[0u];
let _e732 = eo[1u];
let _e735 = min(_e630, min(abs(_e729), abs(_e732)));
if (_e715 > 0f) {
let _e737 = o_1.ribs;
o_1.ribs = min(_e737, (max(((abs((fract(((_e735 * 29.411762f) - 0.5f)) - 0.5f)) * 0.034f) - (0.0065f * _e715)), (0.02f - _e735)) * _e693));
} else {
let _e751 = ve[0u];
let _e753 = ve[1u];
let _e755 = ve[0u];
let _e757 = floor((_e755 * 11f));
let _e767 = o_1.ribs;
let _e768 = length((fract(vec2<f32>((_e751 * 11f), ((_e753 * 11f) + (0.5f * (_e757 - (floor((_e757 / 2f)) * 2f)))))) - vec2<f32>(0.5f, 0.5f)));
o_1.ribs = min(_e767, (max(((_e768 * 0.058508575f) - (_e715 * -0.0175f)), ((0.012f + (_e768 * 0.02727273f)) - _e735)) * _e693));
}
}
e = vec2<f32>(0.9238795f, 0.38268343f);
let _e781 = a_4;
param_89 = _e781;
let _e782 = siConj_f((&param_89));
param_90 = _e782;
param_91 = vec2<f32>(0.35676217f, 0.14777572f);
let _e783 = siMul_f((&param_90), (&param_91));
let _e784 = b_2;
let _e786 = a_4;
param_92 = _e784;
let _e787 = siConj_f((&param_92));
param_93 = _e787;
param_94 = vec2<f32>(0.35676217f, 0.14777572f);
let _e788 = siMul_f((&param_93), (&param_94));
param_95 = (_e783 - _e784);
param_96 = (_e786 - _e788);
let _e790 = siDiv_f((&param_95), (&param_96));
o_1.mid = _e790;
if (_e679 > 0f) {
let _e793 = (*z_2);
phi_5814_ = _e793;
} else {
let _e794 = (*z_2);
param_97 = _e794;
let _e795 = siConj_f((&param_97));
phi_5814_ = _e795;
}
let _e797 = phi_5814_;
let _e798 = b_2;
param_98 = _e798;
let _e799 = siConj_f((&param_98));
param_99 = _e799;
param_100 = _e797;
let _e800 = siMul_f((&param_99), (&param_100));
let _e801 = a_4;
param_101 = _e801;
let _e802 = siConj_f((&param_101));
let _e803 = (_e800 + _e802);
let _e805 = e[1u];
let _e808 = e[0u];
param_102 = _e803;
param_103 = _e803;
let _e811 = siMul_f((&param_102), (&param_103));
param_104 = (vec2<f32>(-(_e805), _e808) * _e679);
param_105 = _e811;
let _e812 = siMul_f((&param_104), (&param_105));
phi_5816_ = _e812;
if (_e679 < 0f) {
param_106 = _e812;
let _e814 = siConj_f((&param_106));
let _e815 = o_1.mid;
param_107 = _e815;
let _e816 = siConj_f((&param_107));
o_1.mid = _e816;
phi_5816_ = _e814;
}
let _e818 = phi_5816_;
o_1.out2_ = (_e818 / vec2(max(length(_e818), 0.00001f)));
let _e824 = o_1;
return _e824;
}
fn siFlat_f(h_1: ptr<function, vec3<f32>>) -> vec2<f32> {
var param_108: vec2<f32>;
var param_109: f32;
var phi_6071_: vec2<f32>;
let _e447 = (*h_1);
let _e450 = (*h_1)[2u];
let _e456 = ((_e447.xy * mix((1f / (1f + max(_e450, 0f))), 1f, 0.55f)) * 0.999f);
let _e459 = given.uOwn[7i];
if (_e459 > 0f) {
param_108 = _e456;
param_109 = 1f;
let _e461 = siTwist_f((&param_108), (&param_109));
phi_6071_ = _e461;
} else {
phi_6071_ = _e456;
}
let _e463 = phi_6071_;
return _e463;
}
fn siTint_f(h_2: ptr<function, vec3<f32>>, soft: ptr<function, f32>, base_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_110: vec3<f32>;
var param_111: vec2<f32>;
let _e449 = (*h_2);
param_110 = _e449;
let _e450 = siFlat_f((&param_110));
param_111 = _e450;
let _e451 = siTone_f((&param_111));
let _e455 = (*base_1);
let _e456 = (*soft);
let _e458 = (*soft);
return mix(_e455, vec3<f32>(1f, 1f, 1f), vec3(mix(0.4f, smoothstep(-(_e456), _e458, _e451), smoothstep(0.02f, 0.2f, (1f - dot(_e450, _e450))))));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_112: vec2<f32>;
var param_113: vec2<f32>;
let _e447 = (*p_2);
param_112 = _e447;
let _e448 = hash21_f((&param_112));
let _e449 = (*p_2);
param_113 = ((_e449 + vec2(_e448)) + vec2<f32>(17.3f, 17.3f));
let _e453 = hash21_f((&param_113));
return vec2<f32>(_e448, _e453);
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
let _e450 = (*p_3);
let _e451 = floor(_e450);
let _e452 = (*p_3);
let _e453 = fract(_e452);
f_1 = ((_e453 * _e453) * (vec2<f32>(3f, 3f) - (_e453 * 2f)));
param_114 = _e451;
let _e458 = hash21_f((&param_114));
param_115 = (_e451 + vec2<f32>(1f, 0f));
let _e460 = hash21_f((&param_115));
let _e462 = f_1[0u];
param_116 = (_e451 + vec2<f32>(0f, 1f));
let _e465 = hash21_f((&param_116));
param_117 = (_e451 + vec2<f32>(1f, 1f));
let _e467 = hash21_f((&param_117));
let _e468 = f_1[0u];
let _e471 = f_1[1u];
return mix(mix(_e458, _e460, _e462), mix(_e465, _e467, _e468), _e471);
}
fn siSky_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_118: vec2<f32>;
var h_3: vec2<f32>;
var param_119: vec2<f32>;
var w_4: vec4<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var y: vec2<f32>;
var param_123: vec2<f32>;
let _e456 = given.uKind[1i];
let _e461 = given.uKind[0i];
let _e465 = (*p_4)[1u];
let _e466 = (*p_4);
param_118 = (_e466 * 1.5f);
let _e468 = noise_f((&param_118));
let _e476 = given.uKind[3i];
let _e478 = (*p_4);
let _e480 = (*p_4);
let _e482 = dot((_e478 - vec2<f32>(0.2f, -0.45f)), (_e480 - vec2<f32>(0.2f, -0.45f)));
let _e488 = given.uLevel;
let _e492 = (*p_4);
let _e493 = (_e492 * 34f);
param_119 = (floor(_e493) + vec2<f32>(5f, 5f));
let _e496 = hash22_f((&param_119));
h_3 = _e496;
let _e498 = h_3[0u];
let _e501 = h_3[1u];
let _e513 = (*p_4)[1u];
let _e517 = given.uTime;
let _e518 = h_3[1u];
let _e521 = h_3[0u];
let _e531 = (*p_4)[0u];
let _e534 = (*p_4)[1u];
let _e538 = (*p_4);
param_120 = (_e538 * 4f);
let _e540 = noise_f((&param_120));
let _e541 = (*p_4);
param_121 = ((_e541 * 5f) + vec2<f32>(9f, 9f));
let _e544 = noise_f((&param_121));
param_122 = (vec2<f32>((0.5f + (_e531 * 0.5263158f)), (0.5f - (_e534 * 0.9090909f))) + ((vec2<f32>(_e540, _e544) - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e549 = piece_f((&param_122));
w_4 = _e549;
let _e552 = w_4[3u];
let _e556 = w_4[3u];
let _e560 = mix(((mix(((_e456 * 0.75f) + vec3<f32>(0.2f, 0.2f, 0.2f)), ((_e461 * _e461) * 0.6f), vec3(smoothstep(-0.5f, 0.45f, (_e465 + (0.12f * _e468))))) + (((_e476 * 0.12f) * exp((_e482 * -4f))) * (1f + _e488))) + vec3((((step(0.7f, _e498) * (1f - smoothstep(0f, (0.02f + (0.1f * _e501)), length(((fract(_e493) - vec2<f32>(0.5f, 0.5f)) - ((_e496 - vec2<f32>(0.5f, 0.5f)) * 0.6f)))))) * smoothstep(-0.25f, 0.3f, _e513)) * (0.5f + (0.3f * sin(((_e517 * (0.3f + _e518)) + (40f * _e521)))))))), (_e549.xyz / vec3(max(_e552, 0.05f))), vec3((0.3f * clamp(_e556, 0f, 1f))));
let _e562 = given.uVar;
if (_e562 > 0.5f) {
let _e564 = (*p_4);
let _e566 = ((_e564 - vec2<f32>(0.52f, 0.07f)) * vec2<f32>(3.846154f, 3.846154f));
y = _e566;
let _e574 = given.uKind[4i];
let _e578 = y[1u];
param_123 = (_e566 * 3f);
let _e581 = noise_f((&param_123));
return mix(_e560, mix((_e560 * 0.8f), ((_e574 * 0.7f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((clamp((0.15f + dot(_e566, vec2<f32>(-0.75f, 0.35f))), 0f, 1f) * (0.85f + (0.15f * sin(((_e578 * 17f) + (2f * _e581)))))))), vec3((1f - smoothstep(0.985f, 1f, length(_e566)))));
}
let _e594 = (*p_4);
return mix(_e560, vec3<f32>(0.95f, 0.92f, 0.82f), vec3(((1f - smoothstep(0.072f, 0.075f, length((_e594 - vec2<f32>(0.5f, 0.24f))))) * smoothstep(0.066f, 0.069f, length((_e594 - vec2<f32>(0.47f, 0.26f)))))));
}
fn siGlass_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var C: vec2<f32>;
var q_2: vec2<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var h_4: vec3<f32>;
var param_144: vec3<f32>;
var f_2: SiLeaf;
var param_145: vec2<f32>;
var param_146: f32;
var rd: vec3<f32>;
var param_147: vec3<f32>;
var param_148: f32;
var param_149: vec3<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: SiLeaf;
var param_153: vec2<f32>;
var param_154: vec3<f32>;
var param_155: f32;
var param_156: f32;
var at_1: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: vec3<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var rf: vec3<f32>;
var wq: vec2<f32>;
var wa: vec2<f32>;
var param_174: f32;
var phi_6072_: f32;
var phi_6077_: f32;
var phi_6073_: f32;
var phi_6082_: vec3<f32>;
var phi_6081_: vec3<f32>;
var phi_6088_: vec3<f32>;
var phi_6083_: vec3<f32>;
var phi_6089_: vec3<f32>;
var phi_6090_: vec3<f32>;
var phi_6093_: vec3<f32>;
var phi_6101_: f32;
var phi_6107_: vec3<f32>;
var phi_6108_: f32;
var phi_6109_: f32;
var phi_6110_: vec3<f32>;
var phi_6113_: vec3<f32>;
var phi_6111_: vec3<f32>;
var phi_6117_: vec3<f32>;
var phi_6115_: vec3<f32>;
var phi_6118_: vec3<f32>;
var phi_6122_: vec3<f32>;
var phi_6120_: vec3<f32>;
var phi_6123_: vec3<f32>;
var phi_6126_: vec3<f32>;
var phi_6124_: vec3<f32>;
var phi_6128_: f32;
var phi_6127_: f32;
var phi_6130_: vec3<f32>;
var phi_6132_: vec3<f32>;
var phi_6133_: vec3<f32>;
var phi_6150_: vec3<f32>;
let _e507 = given.uOwn[5i];
let _e508 = (_e507 > 0f);
let _e512 = (0.64f * exp2((_e507 * select(-1.1f, -0.75f, _e508))));
C = vec2<f32>(-0.2f, -0.17f);
if (_e507 != 0f) {
let _e514 = C;
C = mix(_e514, select(vec2<f32>(-0.3f, -0.75f), vec2<f32>(0f, -0.05f), vec2(_e508)), vec2(abs(_e507)));
}
let _e522 = given.uOwn[0i];
phi_6077_ = 0.82f;
phi_6073_ = 0.572f;
if (_e522 != 0f) {
let _e524 = (_e522 > 0f);
let _e527 = mix(0.6087f, select(1.22f, 0f, _e524), abs(_e522));
if _e524 {
phi_6072_ = ((0.17f * _e522) * (1f + min(_e507, 0f)));
} else {
phi_6072_ = (0.12f * _e522);
}
let _e536 = phi_6072_;
let _e538 = C[1u];
C[1u] = (_e538 + _e536);
if _e524 {
let _e542 = C[0u];
C[0u] = (_e542 + (0.1f * _e522));
}
phi_6077_ = cos(_e527);
phi_6073_ = sin(_e527);
}
let _e545 = phi_6077_;
let _e547 = phi_6073_;
let _e548 = (*p_5);
let _e549 = C;
let _e552 = ((_e548 - _e549) / vec2(_e512));
q_2 = _e552;
let _e555 = given.uRes[1u];
let _e556 = (_e555 * _e512);
let _e558 = length(_e552);
let _e560 = vec3<f32>(0f, -(_e547), _e545);
let _e563 = given.uKind[1i];
param_124 = _e563;
param_125 = 0.18f;
let _e564 = siDeep_f((&param_124), (&param_125));
let _e566 = given.uPad;
let _e572 = given.uKind[0i];
param_126 = _e572;
param_127 = 0.18f;
let _e573 = siDeep_f((&param_126), (&param_127));
let _e575 = given.uDrone;
let _e578 = mix(mix(vec3<f32>(0.03f, 0.12f, 0.33f), _e564, vec3((0.4f * _e566))), _e573, vec3((0.45f * _e575)));
let _e579 = (*p_5);
param_128 = (_e579 * vec2<f32>(330f, 90f));
let _e581 = noise_f((&param_128));
let _e583 = (*p_5);
param_129 = (_e583 * vec2<f32>(80f, 380f));
let _e585 = noise_f((&param_129));
let _e589 = ((0.5f * (_e581 + _e585)) - 0.5f);
let _e591 = q_2[0u];
let _e593 = q_2[1u];
let _e594 = (_e593 / _e545);
let _e595 = vec2<f32>(_e591, _e594);
let _e597 = (1f + (0.05f * _e589));
let _e598 = (vec3<f32>(0.895f, 0.85f, 0.785f) * _e597);
let _e601 = given.uOwn[4i];
let _e602 = (_e601 > 0f);
phi_6082_ = _e578;
phi_6081_ = _e598;
if _e602 {
let _e605 = given.uKind[4i];
let _e607 = vec3(_e601);
phi_6082_ = mix(_e578, (_e572 * 0.4f), _e607);
phi_6081_ = mix(_e598, (_e605 * _e597), _e607);
}
let _e612 = phi_6082_;
let _e614 = phi_6081_;
let _e615 = (_e601 < 0f);
phi_6088_ = _e612;
phi_6083_ = _e614;
if _e615 {
let _e617 = vec3(-(_e601));
phi_6088_ = mix(_e612, vec3<f32>(0.5f, 0.5f, 0.5f), _e617);
phi_6083_ = mix(_e614, vec3<f32>(0.84f, 0.83f, 0.81f), _e617);
}
let _e621 = phi_6088_;
let _e623 = phi_6083_;
let _e626 = given.uOwn[7i];
let _e627 = (_e626 < 0f);
phi_6089_ = _e623;
if _e627 {
let _e628 = (*p_5);
param_130 = _e628;
let _e629 = siSky_f((&param_130));
phi_6089_ = mix(_e623, _e629, vec3(-(_e626)));
}
let _e634 = phi_6089_;
let _e637 = given.uOwn[3i];
let _e638 = (_e637 > 0f);
phi_6090_ = _e634;
if _e638 {
let _e639 = q_2[0u];
let _e640 = q_2[1u];
let _e643 = length(vec2<f32>(_e639, (_e640 / _e545)));
let _e644 = q_2[0u];
let _e645 = q_2[1u];
param_131 = normalize(vec3<f32>(_e644, (_e645 / _e545), ((0.35f * _e643) * _e643)));
param_132 = 0.1f;
param_133 = ((_e621 * 2f) + vec3<f32>(0.05f, 0.05f, 0.05f));
let _e653 = siTint_f((&param_131), (&param_132), (&param_133));
param_134 = (_e643 - 0.9f);
let _e657 = siUp_f((&param_134));
let _e663 = given.uLevel;
let _e669 = given.uKind[3i];
phi_6090_ = mix(_e634, (_e634 * (vec3<f32>(0.03f, 0.03f, 0.03f) + (((((_e653 * 2.2f) * _e653) * exp((_e657 * -2.6f))) * (0.5f + (0.5f * _e663))) * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e669 * 0.55f))))), vec3(_e637));
}
let _e678 = phi_6090_;
let _e681 = given.uOwn[6i];
let _e682 = (_e681 < 0f);
phi_6093_ = _e678;
if _e682 {
let _e688 = given.uKind[4i];
param_135 = _e601;
let _e689 = siUp_f((&param_135));
phi_6093_ = mix(_e678, mix((vec3<f32>(0.93f, 0.9f, 0.83f) * (1f + (0.04f * _e589))), _e688, vec3(_e689)), vec3(-(_e681)));
}
let _e696 = phi_6093_;
let _e697 = vec3<f32>(_e591, _e594, 0f);
let _e698 = dot(_e697, vec3<f32>(-0.5428542f, 0.4145432f, 0.73038566f));
let _e701 = (dot(_e595, _e595) - (_e698 * _e698));
let _e705 = sqrt(max((1f - (_e558 * _e558)), 0f));
let _e710 = -(_e698);
let _e720 = given.uTone;
let _e722 = (_e621 * 1.8f);
param_136 = (_e697 + (vec3<f32>(-0.5428542f, 0.4145432f, 0.73038566f) * (_e710 - sqrt(max((1f - _e701), 0f)))));
param_137 = mix(0.12f, 0.04f, _e720);
param_138 = (_e722 + vec3<f32>(0.12f, 0.12f, 0.12f));
let _e724 = siTint_f((&param_136), (&param_137), (&param_138));
let _e726 = given.uSpace;
param_139 = _e637;
let _e735 = siUp_f((&param_139));
let _e738 = -(_e681);
param_140 = _e738;
let _e739 = siUp_f((&param_140));
let _e742 = -(_e626);
param_141 = _e742;
let _e743 = siUp_f((&param_141));
param_142 = _e738;
let _e749 = siUp_f((&param_142));
param_143 = _e742;
let _e752 = siUp_f((&param_143));
let _e761 = ((_e696 * mix(vec3<f32>(1f, 1f, 1f), (_e724 * (0.5f + (mix(0.4f, 0.8f, _e726) * exp((_e701 * -2.5f))))), vec3(((((((1f - smoothstep(0.86f, 1.08f, sqrt(max(_e701, 0f)))) * smoothstep(0f, 0.25f, _e710)) * 0.9f) * (1f - _e735)) * (1f - _e739)) * (1f - _e743))))) * (1f - (((0.3f * (1f - _e749)) * (1f - _e752)) * (1f - smoothstep(0f, 0.09f, (length(_e595) - 1f))))));
if (_e558 < 1f) {
let _e763 = q_2[1u];
phi_6101_ = ((_e763 * _e547) + (_e705 * _e545));
} else {
phi_6101_ = -1f;
}
let _e768 = phi_6101_;
if (_e768 <= 0f) {
return _e761;
}
let _e770 = q_2[0u];
let _e771 = q_2[1u];
let _e773 = q_2[1u];
let _e777 = (vec3<f32>(_e770, (_e771 * _e545), (_e773 * _e547)) + (_e560 * _e705));
h_4 = _e777;
param_144 = _e777;
let _e778 = siFlat_f((&param_144));
param_145 = _e778;
let _e779 = siFind_f((&param_145));
f_2 = _e779;
let _e782 = ((0.85f / _e556) / max(_e705, 0.12f));
let _e784 = f_2.small;
let _e785 = (_e784 / _e782);
let _e786 = smoothstep(4f, 16f, _e785);
let _e788 = f_2.mid;
param_146 = length(_e788);
let _e790 = siRing_f((&param_146));
let _e792 = f_2.edge;
let _e794 = f_2.tone;
let _e795 = (_e792 * _e794);
let _e796 = -(_e560);
let _e797 = refract(_e796, _e777, 0.66f);
rd = _e797;
let _e799 = h_4[2u];
let _e801 = rd[2u];
let _e805 = (_e777 - (_e797 * (_e799 / min(_e801, -0.05f))));
let _e806 = dot(_e805, vec3<f32>(-0.5428542f, 0.4145432f, 0.73038566f));
let _e807 = _e805.xy;
let _e808 = dot(_e807, _e807);
let _e817 = (_e805 + (vec3<f32>(-0.5428542f, 0.4145432f, 0.73038566f) * (-(_e806) + sqrt(max(((1f - _e808) + (_e806 * _e806)), 0f)))));
param_147 = (_e817 / vec3(max(length(_e817), 0.1f)));
param_148 = mix(0.07f, 0.02f, _e720);
param_149 = (_e722 + vec3<f32>(0.36f, 0.38f, 0.4f));
let _e824 = siTint_f((&param_147), (&param_148), (&param_149));
let _e827 = length((_e807 + vec2<f32>(-0.37999794f, 0.29018024f)));
let _e829 = given.uLevel;
let _e844 = (((_e696 * _e824) * (0.98f + ((0.5f + (0.3f * _e829)) * exp(((-(_e827) * _e827) * mix(6f, 3f, _e726)))))) * (1f - (0.35f * smoothstep(0.75f, 1f, sqrt(_e808)))));
let _e845 = f_2.mid;
param_150 = _e845;
param_151 = -1f;
let _e846 = siTwist_f((&param_150), (&param_151));
let _e848 = C;
param_152 = _e779;
param_153 = ((_e846 * _e512) + _e848);
param_154 = vec3<f32>(0.03f, 0.12f, 0.33f);
param_155 = 0.19f;
param_156 = _e790;
let _e850 = siInk_f((&param_152), (&param_153), (&param_154), (&param_155), (&param_156));
let _e851 = -(_e782);
let _e853 = f_2.rib;
let _e857 = f_2.ribs;
let _e864 = f_2.edge;
let _e866 = (max((1f - smoothstep(_e851, _e782, _e853)), ((1f - smoothstep(_e851, _e782, _e857)) * smoothstep(18f, 50f, _e785))) * smoothstep(0f, (2f * _e782), _e864));
let _e867 = smoothstep(_e851, _e782, _e795);
let _e869 = f_2.kind;
if (_e869 < 0.5f) {
let _e873 = given.uKind[2i];
phi_6107_ = _e873;
} else {
let _e876 = given.uKind[3i];
phi_6107_ = _e876;
}
let _e878 = phi_6107_;
let _e879 = f_2.kind;
if (_e879 < 0.5f) {
let _e882 = given.uTexture;
phi_6108_ = _e882;
} else {
let _e884 = given.uPhrase;
phi_6108_ = _e884;
}
let _e886 = phi_6108_;
let _e890 = f_2.kind;
if (_e890 < 0.5f) {
let _e893 = given.uTexture;
phi_6109_ = _e893;
} else {
let _e895 = given.uPhrase;
phi_6109_ = _e895;
}
let _e897 = phi_6109_;
let _e900 = f_2.edge;
let _e901 = f_2.small;
let _e911 = mix((_e844 * vec3<f32>(0.96f, 0.98f, 0.97f)), (mix(vec3<f32>(0.93f, 0.95f, 0.95f), _e878, vec3((0.55f * _e886))) * 0.9f), vec3(((0.1f + (0.22f * _e897)) + (0.25f * (1f - smoothstep(0f, 0.08f, (_e900 / max(_e901, 0.01f))))))));
let _e915 = (((_e844 * _e850) * 1.1f) + (_e850 * 0.42f));
phi_6113_ = _e915;
phi_6111_ = _e911;
if _e602 {
let _e919 = vec3(_e601);
let _e921 = f_2.kind;
if (_e921 < 0.5f) {
let _e925 = given.uKind[2i];
phi_6110_ = _e925;
} else {
let _e928 = given.uKind[3i];
phi_6110_ = _e928;
}
let _e930 = phi_6110_;
phi_6113_ = mix(_e915, (_e850 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e844 * 0.65f))), _e919);
phi_6111_ = mix(_e911, (_e930 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e844 * 0.75f))), _e919);
}
let _e936 = phi_6113_;
let _e938 = phi_6111_;
phi_6117_ = _e938;
if _e615 {
phi_6117_ = mix(_e938, (vec3<f32>(0.6f, 0.59f, 0.57f) * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e844 * 0.25f))), vec3(-(_e601)));
}
let _e946 = phi_6117_;
phi_6115_ = _e936;
if _e627 {
phi_6115_ = mix(_e936, ((_e844 * 0.85f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e742));
}
let _e952 = phi_6115_;
phi_6122_ = _e946;
phi_6120_ = _e952;
if _e638 {
let _e953 = (_e552 - vec2<f32>(0f, -0.15f));
let _e954 = dot(_e953, _e953);
let _e964 = f_2.mid;
param_157 = _e964;
param_158 = -1f;
let _e965 = siTwist_f((&param_157), (&param_158));
let _e967 = C;
at_1 = ((_e965 * _e512) + _e967);
let _e970 = at_1[0u];
let _e974 = at_1[1u];
param_159 = vec2<f32>((0.5f + (_e970 * 0.58823526f)), (0.5f - (_e974 * 0.9090909f)));
let _e978 = piece_f((&param_159));
let _e983 = ((vec3<f32>(1f, 0.93f, 0.8f) * ((0.45f + (2.3f * exp((_e954 * -2f)))) * (0.75f + (0.5f * _e829)))) * (0.6f + (1.1f * clamp(_e978.w, 0f, 1f))));
param_160 = _e850;
param_161 = 0.26f;
let _e984 = siDeep_f((&param_160), (&param_161));
let _e987 = vec3(_e637);
let _e989 = f_2.kind;
if (_e989 < 0.5f) {
let _e993 = given.uKind[2i];
phi_6118_ = _e993;
} else {
let _e996 = given.uKind[3i];
phi_6118_ = _e996;
}
let _e998 = phi_6118_;
param_162 = _e601;
let _e999 = siUp_f((&param_162));
phi_6122_ = mix(_e946, (mix(vec3<f32>(0.95f, 0.85f, 0.65f), _e998, vec3((0.35f + (0.65f * _e999)))) * (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e983 * 0.75f))), _e987);
phi_6120_ = mix(_e952, (_e984 * (vec3<f32>(0.2f, 0.2f, 0.2f) + _e983)), _e987);
}
let _e1009 = phi_6122_;
let _e1011 = phi_6120_;
phi_6126_ = _e1009;
phi_6124_ = _e1011;
if (_e637 < 0f) {
let _e1015 = vec3(-(_e637));
let _e1017 = f_2.kind;
if (_e1017 < 0.5f) {
let _e1021 = given.uKind[2i];
phi_6123_ = _e1021;
} else {
let _e1024 = given.uKind[3i];
phi_6123_ = _e1024;
}
let _e1026 = phi_6123_;
param_163 = _e601;
let _e1027 = siUp_f((&param_163));
phi_6126_ = mix(_e1009, mix(vec3<f32>(0.9f, 0.87f, 0.8f), _e1026, vec3(_e1027)), _e1015);
phi_6124_ = mix(_e1011, (_e850 * 1.35f), _e1015);
}
let _e1032 = phi_6126_;
let _e1034 = phi_6124_;
let _e1035 = f_2.mid;
let _e1036 = (_e1035 - vec2<f32>(0.05f, -0.1f));
let _e1038 = given.uHits;
let _e1039 = dot(_e1036, _e1036);
let _e1043 = (_e1038 * exp((_e1039 * -8f)));
let _e1046 = given.uKind[4i];
let _e1054 = mix(_e1032, ((_e1046 * 0.85f) + vec3<f32>(0.22f, 0.22f, 0.22f)), vec3((0.75f * _e1043)));
let _e1056 = given.uKeys;
let _e1058 = vec3((_e1056 * 0.8f));
let _e1060 = (_e866 * 0.8f);
let _e1062 = mix((_e1034 + ((_e1046 * 0.55f) * _e1043)), mix(vec3<f32>(0.82f, 0.85f, 0.86f), vec3<f32>(0.935f, 0.638f, 0.22f), _e1058), vec3(_e1060));
let _e1068 = mix(_e1054, mix(((_e1054 * 0.62f) + vec3<f32>(0.006f, 0.024f, 0.06600001f)), vec3<f32>(0.68f, 0.464f, 0.16f), _e1058), vec3((_e866 * 0.7f)));
let _e1073 = mix(mix(_e1062, _e1068, vec3<f32>(0.4f, 0.4f, 0.4f)), mix(_e1062, _e1068, vec3(_e867)), vec3(_e786));
let _e1074 = f_2.small;
let _e1077 = ((0.012f * _e1074) + (1.5f * _e782));
let _e1078 = f_2.small;
let _e1080 = ((0.004f * _e1078) + _e782);
param_164 = _e681;
let _e1081 = siUp_f((&param_164));
let _e1082 = -(_e637);
param_165 = _e1082;
let _e1083 = siUp_f((&param_165));
let _e1085 = max(_e1081, (0.7f * _e1083));
phi_6128_ = _e1077;
phi_6127_ = _e1080;
if (_e1085 > 0f) {
phi_6128_ = (_e1077 * (1f + (2.6f * _e1085)));
phi_6127_ = (_e1080 * (1f + (1.5f * _e1085)));
}
let _e1094 = phi_6128_;
let _e1096 = phi_6127_;
param_166 = (_e778 + (vec2<f32>(-0.6f, 0.8f) * _e1096));
let _e1099 = siTone_f((&param_166));
let _e1104 = abs(_e795);
let _e1108 = ((clamp(((_e1099 - _e795) / _e1096), -1f, 1f) * (1f - smoothstep((0.2f * _e1094), _e1094, _e1104))) * _e786);
if (_e1108 > 0f) {
phi_6130_ = (vec3<f32>(0.2f, 0.2f, 0.2f) * _e1108);
} else {
phi_6130_ = ((_e1073 * 0.6f) * _e1108);
}
let _e1114 = phi_6130_;
param_167 = _e637;
let _e1115 = siUp_f((&param_167));
let _e1122 = (_e1073 + ((_e1114 * (1f - (0.8f * _e1115))) * (1f - (0.3f * _e1085))));
phi_6132_ = _e1122;
if _e638 {
let _e1124 = f_2.small;
phi_6132_ = mix(_e1122, vec3<f32>(0.02f, 0.02f, 0.025f), vec3(((_e637 * _e786) * (1f - smoothstep(_e851, _e782, ((_e1104 - (0.011f * _e1124)) - (0.6f * _e782)))))));
}
let _e1135 = phi_6132_;
let _e1136 = dot(_e777, vec3<f32>(-0.5428542f, 0.4145432f, 0.73038566f));
param_168 = _e1136;
let _e1139 = siUp_f((&param_168));
param_169 = _e1082;
let _e1142 = siUp_f((&param_169));
param_170 = _e681;
let _e1144 = siUp_f((&param_170));
let _e1149 = _e777.xy;
let _e1150 = length(_e1149);
let _e1157 = clamp((-(dot(_e1149, vec2<f32>(-0.5428542f, 0.4145432f))) / max((_e1150 * length(vec2<f32>(-0.5428542f, 0.4145432f))), 0.05f)), 0f, 1f);
param_171 = _e1082;
let _e1158 = siUp_f((&param_171));
param_172 = _e637;
let _e1159 = siUp_f((&param_172));
param_173 = min(length(_e778), 0.98f);
let _e1179 = siCue_f((&param_173));
let _e1183 = reflect(_e796, _e777);
rf = _e1183;
let _e1186 = rf[2u];
let _e1199 = vec2<f32>(dot(_e1183, vec3<f32>(0.19151036f, 0.9814906f, 0f)), dot(_e1183, cross(vec3<f32>(-0.7972068f, 0.15555255f, 0.5833221f), vec3<f32>(0.19151036f, 0.9814906f, 0f))));
wq = _e1199;
let _e1200 = abs(_e1199);
wa = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.2f, 0.28f), vec2<f32>(0.25f, 0.33f), _e1200)) * smoothstep(vec2<f32>(0.008f, 0.008f), vec2<f32>(0.022f, 0.022f), _e1200));
let _e1206 = wa[0u];
let _e1209 = wa[1u];
let _e1215 = given.uMic;
let _e1220 = wq[0u];
let _e1224 = (mix((((_e1135 * mix((0.82f + (0.26f * _e1136)), (0.35f + (0.7f * _e1139)), ((0.8f * _e1142) * (1f - _e1144)))) + (((((((vec3<f32>(0.4f, 0.38f, 0.33f) * (1f - max(_e1158, _e1159))) * _e1157) * _e1157) * smoothstep(0.62f, 0.9f, _e1150)) * (1f - smoothstep(0.93f, 1f, _e1150))) * (0.5f + (0.5f * _e867))) * (0.7f + (0.5f * _e829)))) * (1f - (0.5f * _e1179))), (vec3<f32>(0.8f, 0.83f, 0.85f) * (0.6f + (0.4f * clamp(_e1186, 0f, 1f)))), vec3((0.03f + (0.8f * pow((1f - _e705), 4f))))) + (((((vec3<f32>(0.95f, 0.97f, 1f) * _e1206) * _e1209) * step(0f, dot(_e1183, vec3<f32>(-0.7972068f, 0.15555255f, 0.5833221f)))) * (0.42f + (0.3f * _e1215))) * (0.75f + (0.6f * _e1220))));
phi_6150_ = _e1224;
if _e682 {
let _e1226 = f_2.small;
let _e1239 = (*p_5)[0u];
let _e1241 = (*p_5)[1u];
let _e1252 = f_2.tone;
if (_e1252 < 0f) {
phi_6133_ = mix(vec3<f32>(1f, 1f, 1f), (_e850 / vec3(max(dot(_e850, vec3<f32>(0.3f, 0.6f, 0.1f)), 0.05f))), vec3<f32>(0.28f, 0.28f, 0.28f));
} else {
phi_6133_ = vec3<f32>(1f, 1f, 1f);
}
let _e1260 = phi_6133_;
let _e1264 = given.uKind[3i];
param_174 = _e601;
let _e1265 = siUp_f((&param_174));
phi_6150_ = mix(_e1224, mix((_e696 * _e1260), mix(vec3<f32>(0.06f, 0.07f, 0.1f), _e1264, vec3(_e1265)), vec3(max(max(((max((1f - smoothstep(0f, (1.6f * _e782), (_e1104 - (0.004f * _e1226)))), _e1060) * _e786) + (0.35f * (1f - _e786))), smoothstep(0.985f, 0.995f, _e558)), ((smoothstep(0.35f, 0.65f, (abs((fract(((_e1239 + _e1241) * 70f)) - 0.5f)) * 2f)) * smoothstep(0.75f, 0.35f, _e1136)) * 0.45f)))), vec3(_e738));
}
let _e1274 = phi_6150_;
let _e1275 = (2f / _e556);
return mix(_e761, _e1274, vec3(((1f - smoothstep((1f - _e1275), 1f, _e558)) * smoothstep(0f, _e1275, _e768))));
}
fn siBack_f(z_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_175: vec2<f32>;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var q_3: vec2<f32>;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
let _e458 = (*z_3);
param_175 = _e458;
param_176 = -1f;
let _e459 = siTwist_f((&param_175), (&param_176));
(*z_3) = _e459;
let _e462 = given.uOwn[0i];
if (_e462 > 0f) {
param_177 = vec2<f32>(0f, 1f);
let _e466 = (*z_3);
param_178 = _e466;
let _e467 = siMul_f((&param_177), (&param_178));
param_179 = vec2<f32>(0f, mix(0.5f, 0.95f, _e462));
param_180 = (_e467 + vec2<f32>(1f, 0f));
let _e470 = siMul_f((&param_179), (&param_180));
param_181 = _e470;
param_182 = (_e467 - vec2<f32>(1f, 0f));
let _e472 = siDiv_f((&param_181), (&param_182));
param_183 = vec2<f32>(1f, 0f);
param_184 = (_e472 - vec2<f32>(0f, (0.5f * (1f - _e462))));
let _e476 = siDiv_f((&param_183), (&param_184));
return (_e476 - vec2<f32>(0f, 1f));
}
if (_e462 < 0f) {
let _e480 = (_e462 * -0.785398f);
let _e481 = (*z_3);
let _e483 = (_e481 * tan(_e480));
param_185 = (vec2<f32>(1f, 0f) + _e483);
param_186 = (vec2<f32>(1f, 0f) - _e483);
let _e486 = siDiv_f((&param_185), (&param_186));
q_3 = _e486;
let _e492 = q_3[1u];
let _e494 = q_3[0u];
return (vec2<f32>((0.5f * log(max(length(_e486), 0.0001f))), (0.5f * atan2(_e492, (_e494 + 0.0000001f)))) / vec2(_e480));
}
let _e501 = (*z_3);
return _e501;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e445 = (*n);
return fract((sin((_e445 * 127.1f)) * 43758.547f));
}
fn siPlane_f(w_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var param_197: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var u: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var phi_5784_: vec2<f32>;
var phi_5783_: vec2<f32>;
var phi_5785_: vec2<f32>;
var phi_5786_: vec2<f32>;
let _e470 = (*w_5);
let _e473 = given.uOwn[0i];
if (_e473 > 0f) {
let _e476 = mix(0.5f, 0.95f, _e473);
let _e477 = (*w_5);
let _e478 = (_e477 + vec2<f32>(0f, 1f));
param_187 = vec2<f32>(1f, 0f);
param_188 = _e478;
let _e479 = siDiv_f((&param_187), (&param_188));
let _e482 = (_e479 + vec2<f32>(0f, (0.5f * (1f - _e473))));
let _e483 = vec2<f32>(0f, _e476);
let _e484 = (_e482 - _e483);
param_189 = (_e482 + _e483);
param_190 = _e484;
let _e486 = siDiv_f((&param_189), (&param_190));
param_191 = vec2<f32>(0f, -1f);
param_192 = _e486;
let _e487 = siMul_f((&param_191), (&param_192));
param_193 = _e484;
param_194 = _e484;
let _e490 = siMul_f((&param_193), (&param_194));
param_195 = vec2<f32>(0f, (2f * _e476));
param_196 = _e490;
let _e491 = siDiv_f((&param_195), (&param_196));
param_197 = _e478;
param_198 = _e478;
let _e492 = siMul_f((&param_197), (&param_198));
param_199 = _e491;
param_200 = _e492;
let _e493 = siDiv_f((&param_199), (&param_200));
param_201 = vec2<f32>(0f, -1f);
param_202 = _e493;
let _e494 = siMul_f((&param_201), (&param_202));
siJ = _e494;
phi_5783_ = _e487;
} else {
phi_5784_ = _e470;
if (_e473 < 0f) {
let _e497 = (_e473 * -0.785398f);
let _e501 = (*w_5)[0u];
let _e504 = (*w_5)[1u];
u = (vec2<f32>(clamp(_e501, -6f, 6f), _e504) * (_e473 * -1.570796f));
let _e508 = u[0u];
let _e511 = u[1u];
let _e515 = u[0u];
let _e517 = u[1u];
let _e521 = (vec2<f32>(sinh(_e515), sin(_e517)) / vec2(max((cosh(_e508) + cos(_e511)), 0.001f)));
param_203 = _e521;
param_204 = _e521;
let _e522 = siMul_f((&param_203), (&param_204));
let _e525 = vec2(tan(_e497));
siJ = (((vec2<f32>(1f, 0f) - _e522) * _e497) / _e525);
phi_5784_ = (_e521 / _e525);
}
let _e529 = phi_5784_;
phi_5783_ = _e529;
}
let _e531 = phi_5783_;
let _e534 = given.uOwn[7i];
phi_5786_ = _e531;
if (_e534 > 0f) {
param_205 = _e531;
param_206 = 1f;
let _e536 = siTwist_f((&param_205), (&param_206));
if (length(_e531) > 0.0001f) {
phi_5785_ = _e531;
} else {
phi_5785_ = (_e536 + vec2<f32>(0.00001f, 0.00001f));
}
let _e541 = phi_5785_;
param_207 = _e536;
param_208 = _e541;
let _e542 = siDiv_f((&param_207), (&param_208));
let _e543 = siJ;
param_209 = _e543;
param_210 = _e542;
let _e544 = siMul_f((&param_209), (&param_210));
siJ = _e544;
phi_5786_ = _e536;
}
let _e546 = phi_5786_;
return _e546;
}
fn siPaper_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var C_1: vec2<f32>;
var z_4: vec2<f32>;
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var f_3: SiLeaf;
var param_225: vec2<f32>;
var param_226: f32;
var at_2: vec2<f32>;
var param_227: vec2<f32>;
var param_228: SiLeaf;
var param_229: vec2<f32>;
var param_230: vec3<f32>;
var param_231: f32;
var param_232: f32;
var param_233: vec2<f32>;
var param_234: vec3<f32>;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: vec3<f32>;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: vec2<f32>;
var mm: vec4<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var phi_5836_: f32;
var phi_2298_: bool;
var phi_5845_: f32;
var phi_2335_: bool;
var phi_5849_: vec3<f32>;
var phi_5850_: vec3<f32>;
var phi_5851_: vec3<f32>;
var phi_5852_: vec3<f32>;
var phi_5931_: vec3<f32>;
var phi_5877_: vec3<f32>;
var phi_5861_: f32;
var phi_2519_: bool;
var phi_5862_: f32;
var phi_5878_: f32;
var phi_5872_: f32;
var phi_2758_: bool;
var phi_5879_: vec2<f32>;
var phi_2799_: bool;
var phi_5909_: vec3<f32>;
var phi_5910_: f32;
var phi_5911_: f32;
var phi_5912_: vec3<f32>;
var phi_5913_: vec3<f32>;
var phi_5933_: vec3<f32>;
var phi_3051_: bool;
var phi_5940_: f32;
var phi_5948_: vec3<f32>;
var phi_5946_: vec3<f32>;
var phi_5968_: vec3<f32>;
var phi_5951_: f32;
var phi_5972_: f32;
var phi_5991_: vec3<f32>;
var phi_6016_: vec3<f32>;
var phi_6011_: vec3<f32>;
var phi_6018_: vec3<f32>;
var phi_6022_: vec3<f32>;
var phi_6034_: vec3<f32>;
var phi_6024_: vec3<f32>;
var phi_6031_: f32;
var phi_6064_: vec3<f32>;
var phi_6036_: vec3<f32>;
let _e499 = given.uOwn[5i];
let _e500 = (_e499 > 0f);
C_1 = vec2<f32>(-0.3f, -0.13f);
if (_e499 != 0f) {
let _e506 = C_1;
C_1 = mix(_e506, select(vec2<f32>(-0.5f, -0.42f), vec2<f32>(0f, 0.02f), vec2(_e500)), vec2(abs(_e499)));
}
let _e514 = given.uOwn[0i];
let _e515 = (_e514 > 0f);
if _e515 {
phi_5836_ = (-0.55f * _e514);
} else {
phi_5836_ = (0.8f * _e514);
}
let _e519 = phi_5836_;
let _e521 = ((0.78f * exp2((_e499 * select(-1.05f, -0.85f, _e500)))) * exp2(_e519));
if _e515 {
let _e522 = C_1;
C_1 = mix(_e522, vec2<f32>(0f, (_e521 - 0.44f)), vec2(_e514));
}
let _e527 = (_e514 < 0f);
if _e527 {
let _e528 = C_1;
C_1 = mix(_e528, vec2<f32>(-0.1f, 0f), vec2(-(_e514)));
}
let _e532 = (*p_6);
let _e533 = C_1;
param_211 = ((_e532 - _e533) / vec2(_e521));
let _e537 = siPlane_f((&param_211));
z_4 = _e537;
let _e538 = siJ;
let _e540 = max(length(_e538), 0.0001f);
let _e541 = siJ;
siLz = (_e541 / vec2(_e540));
let _e544 = siLz;
param_212 = _e544;
param_213 = vec2<f32>(-0.6f, 0.8f);
let _e545 = siMul_f((&param_212), (&param_213));
siLz = _e545;
phi_2298_ = _e515;
if _e515 {
let _e547 = (*p_6)[1u];
let _e549 = C_1[1u];
phi_2298_ = (_e547 < (_e549 - _e521));
}
let _e553 = phi_2298_;
phi_5845_ = _e540;
if _e553 {
let _e555 = (*p_6)[0u];
z_4 = vec2<f32>((_e555 * 0.2f), -1.5f);
siLz = vec2<f32>(-0.6f, 0.8f);
phi_5845_ = 1f;
}
let _e559 = phi_5845_;
phi_2335_ = _e527;
if _e527 {
let _e561 = (*p_6)[1u];
let _e563 = C_1[1u];
let _e566 = -(_e514);
phi_2335_ = (abs((_e561 - _e563)) > ((_e521 * mix(9f, 1f, smoothstep(0f, 0.3f, _e566))) * (1f + (0.25f * (1f - smoothstep(0.9f, 0.99f, _e566))))));
}
let _e577 = phi_2335_;
if _e577 {
z_4 = vec2<f32>(0f, 1.5f);
}
let _e580 = given.uRes[1u];
let _e581 = (_e580 * _e521);
let _e582 = (_e559 / _e581);
let _e583 = (1f / _e581);
let _e584 = z_4;
let _e585 = length(_e584);
let _e587 = given.uMic;
let _e590 = (*p_6);
param_214 = (_e590 * vec2<f32>(160f, 420f));
let _e592 = noise_f((&param_214));
param_215 = 0.7f;
let _e594 = rot_f((&param_215));
let _e595 = (*p_6);
param_216 = ((_e594 * _e595) * vec2<f32>(700f, 90f));
let _e598 = noise_f((&param_216));
let _e602 = ((0.5f * (_e592 + _e598)) - 0.5f);
let _e604 = (1f + (0.06f * _e602));
let _e605 = (vec3<f32>(0.86f, 0.66f, 0.56f) * _e604);
let _e608 = given.uOwn[4i];
let _e609 = (_e608 > 0f);
phi_5849_ = _e605;
if _e609 {
let _e612 = given.uKind[4i];
phi_5849_ = mix(_e605, (_e612 * _e604), vec3(_e608));
}
let _e617 = phi_5849_;
let _e618 = (_e608 < 0f);
phi_5850_ = _e617;
if _e618 {
phi_5850_ = mix(_e617, (vec3<f32>(0.8f, 0.79f, 0.77f) * (1f + (0.05f * _e602))), vec3(-(_e608)));
}
let _e626 = phi_5850_;
let _e629 = given.uOwn[6i];
let _e630 = (_e629 < 0f);
phi_5851_ = _e626;
if _e630 {
param_217 = _e608;
let _e633 = siUp_f((&param_217));
phi_5851_ = mix(_e626, (vec3<f32>(0.955f, 0.925f, 0.86f) * _e604), vec3((-(_e629) * (1f - _e633))));
}
let _e639 = phi_5851_;
let _e642 = given.uOwn[3i];
let _e643 = (_e642 > 0f);
phi_5852_ = _e639;
if _e643 {
let _e647 = given.uKind[1i];
phi_5852_ = mix(_e639, ((_e639 * 0.03f) + (_e647 * 0.03f)), vec3(_e642));
}
let _e653 = phi_5852_;
let _e656 = given.uOwn[7i];
let _e657 = (_e656 < 0f);
phi_5931_ = vec3<f32>(0f, 0f, 0f);
phi_5877_ = _e653;
if _e657 {
let _e658 = (*p_6);
param_218 = _e658;
let _e659 = siSky_f((&param_218));
phi_5931_ = _e659;
phi_5877_ = mix(_e653, _e659, vec3(-(_e656)));
}
let _e664 = phi_5931_;
let _e666 = phi_5877_;
let _e668 = given.uSpace;
let _e670 = (mix(0.01f, 0.022f, _e668) * (1f + (0.6f * _e587)));
phi_5861_ = _e670;
if (_e629 > 0f) {
phi_5861_ = (_e670 * (1f + (2.6f * _e629)));
}
let _e676 = phi_5861_;
let _e677 = (_e514 != 0f);
phi_2519_ = _e677;
if !(_e677) {
phi_2519_ = (_e656 > 0f);
}
let _e681 = phi_2519_;
phi_5862_ = _e676;
if _e681 {
phi_5862_ = (_e676 * _e559);
}
let _e684 = phi_5862_;
let _e686 = z_4[1u];
let _e688 = z_4[0u];
let _e690 = atan2(_e686, (_e688 + 0.000001f));
let _e692 = (_e690 * 19.098593f);
let _e693 = floor(_e692);
let _e694 = fract(_e692);
param_219 = (_e693 + 60f);
let _e696 = hash11_f((&param_219));
let _e697 = (_e693 + 61f);
let _e701 = (_e697 - (floor((_e697 / 120f)) * 120f));
param_220 = _e701;
let _e702 = hash11_f((&param_220));
let _e705 = (1.012f + (0.004f * mix(_e696, _e702, _e694)));
param_221 = (_e693 + 260f);
let _e707 = hash11_f((&param_221));
param_222 = (_e701 + 200f);
let _e709 = hash11_f((&param_222));
let _e713 = z_4;
let _e714 = siLz;
let _e718 = length((_e713 + ((_e714 * _e684) * 1.3f)));
phi_5878_ = _e585;
phi_5872_ = _e718;
if _e677 {
phi_5878_ = (1f + ((_e585 - 1f) / _e559));
phi_5872_ = (1f + ((_e718 - 1f) / _e559));
}
let _e726 = phi_5878_;
let _e728 = phi_5872_;
let _e729 = -(_e656);
param_223 = _e729;
let _e730 = siUp_f((&param_223));
let _e731 = -(_e629);
param_224 = _e731;
let _e732 = siUp_f((&param_224));
let _e734 = (1f - max(_e730, _e732));
let _e745 = (_e666 * ((1f - ((0.5f * _e734) * (1f - smoothstep(1.012f, 1.045f, _e728)))) - ((0.14f * _e734) * (1f - smoothstep(1f, 1.14f, _e728)))));
if (_e726 > 1.06f) {
return _e745;
}
let _e748 = given.uHits;
let _e749 = clamp(_e748, 0f, 1f);
let _e753 = z_4;
let _e754 = (_e753 - vec2<f32>(0.18f, -0.02f));
let _e757 = dot(_e754, _e754);
let _e762 = (_e753 - ((_e754 * (0.035f * ((4f * _e749) * (1f - _e749)))) * exp((_e757 * -8f))));
phi_6016_ = vec3<f32>(0.955f, 0.925f, 0.86f);
if (_e726 < 0.999f) {
param_225 = _e762;
let _e764 = siFind_f((&param_225));
f_3 = _e764;
let _e766 = f_3.small;
let _e767 = (_e766 / _e582);
let _e770 = f_3.mid;
param_226 = length(_e770);
let _e772 = siRing_f((&param_226));
let _e775 = given.uEnergy;
let _e778 = f_3.small;
let _e779 = (((0.011f * _e772) * (0.4f + _e775)) * _e778);
let _e780 = -(_e582);
let _e782 = f_3.edge;
let _e784 = f_3.tone;
let _e787 = smoothstep(_e780, _e582, ((_e782 * _e784) + _e779));
let _e789 = f_3.rib;
let _e793 = f_3.ribs;
let _e800 = f_3.edge;
let _e802 = (max((1f - smoothstep(_e780, _e582, _e789)), ((1f - smoothstep(_e780, _e582, _e793)) * smoothstep(18f, 50f, _e767))) * smoothstep(0f, (2f * _e582), _e800));
let _e803 = (_e514 == 0f);
phi_2758_ = _e803;
if _e803 {
phi_2758_ = (_e656 <= 0f);
}
let _e806 = phi_2758_;
if _e806 {
let _e807 = f_3.mid;
phi_5879_ = _e807;
} else {
let _e808 = f_3.mid;
param_227 = _e808;
let _e809 = siBack_f((&param_227));
phi_5879_ = _e809;
}
let _e811 = phi_5879_;
let _e813 = C_1;
let _e814 = ((_e811 * _e521) + _e813);
at_2 = _e814;
param_228 = _e764;
param_229 = _e814;
param_230 = vec3<f32>(0.075f, 0.215f, 0.205f);
param_231 = 0.2f;
param_232 = _e772;
let _e815 = siInk_f((&param_228), (&param_229), (&param_230), (&param_231), (&param_232));
let _e816 = f_3.small;
phi_2799_ = _e803;
if _e803 {
phi_2799_ = (_e656 <= 0f);
}
let _e820 = phi_2799_;
let _e824 = (_e684 * min(1f, ((_e816 * 1.6f) / select(_e559, 1f, _e820))));
let _e826 = given.uTone;
let _e829 = ((mix(0.95f, 0.3f, _e826) * _e824) + _e582);
let _e830 = siLz;
param_233 = (_e762 + (_e830 * _e824));
let _e833 = siTone_f((&param_233));
let _e836 = smoothstep(-(_e829), _e829, (_e833 + _e779));
let _e838 = f_3.out2_;
let _e839 = siLz;
let _e842 = f_3.side;
let _e845 = (dot(_e838, _e839) * select(-1f, 1f, (_e842 > 0f)));
let _e846 = f_3.side;
let _e847 = abs(_e846);
let _e850 = exp((_e847 * -5f));
let _e852 = f_3.kind;
if (_e852 < 0.5f) {
let _e856 = given.uKind[2i];
phi_5909_ = _e856;
} else {
let _e859 = given.uKind[3i];
phi_5909_ = _e859;
}
let _e861 = phi_5909_;
let _e865 = f_3.kind;
if (_e865 < 0.5f) {
let _e868 = given.uTexture;
phi_5910_ = _e868;
} else {
let _e870 = given.uPhrase;
phi_5910_ = _e870;
}
let _e872 = phi_5910_;
let _e875 = mix(vec3<f32>(0.955f, 0.925f, 0.86f), (vec3<f32>(0.955f, 0.925f, 0.86f) * (vec3<f32>(0.62f, 0.62f, 0.62f) + (_e861 * 0.5f))), vec3((0.5f * _e872)));
phi_5912_ = _e875;
if _e609 {
let _e876 = f_3.kind;
if (_e876 < 0.5f) {
let _e879 = given.uTexture;
phi_5911_ = _e879;
} else {
let _e881 = given.uPhrase;
phi_5911_ = _e881;
}
let _e883 = phi_5911_;
phi_5912_ = mix(_e875, (_e861 * (0.92f + (0.16f * _e883))), vec3(_e608));
}
let _e890 = phi_5912_;
phi_5913_ = _e890;
if _e618 {
phi_5913_ = mix(_e890, (vec3<f32>(0.9f, 0.89f, 0.87f) * mix(vec3<f32>(1f, 1f, 1f), (_e890 * vec3<f32>(1.0471205f, 1.081081f, 1.1627907f)), vec3<f32>(0.6f, 0.6f, 0.6f))), vec3(-(_e608)));
}
let _e898 = phi_5913_;
let _e902 = (0.6f * _e772);
let _e904 = ((_e845 * (0.045f + (0.09f * _e850))) * (0.8f + _e902));
let _e907 = (_e898 * (_e904 + 0.98f));
let _e908 = f_3.mid;
let _e909 = (_e908 - vec2<f32>(0.18f, -0.02f));
let _e911 = dot(_e909, _e909);
let _e918 = given.uKind[4i];
let _e922 = vec3(((0.9f * _e748) * exp((_e911 * -9f))));
param_234 = _e918;
param_235 = 0.36f;
let _e924 = siDeep_f((&param_234), (&param_235));
let _e925 = mix(_e815, _e924, _e922);
let _e932 = ((_e925 * (1f + ((0.35f * _e845) * _e850))) * (1f - (0.6f * _e836)));
phi_5933_ = _e932;
if _e657 {
phi_5933_ = mix(_e932, (_e664 * (1f - (0.25f * _e836))), vec3(_e729));
}
let _e939 = phi_5933_;
let _e941 = mix(_e787, (1f - _e787), _e802);
let _e944 = given.uKeys;
let _e947 = f_3.tone;
let _e953 = f_3.tone;
let _e957 = mix(mix(_e907, (_e907 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e918 * 0.75f))), _e922), vec3<f32>(0.85f, 0.58f, 0.2f), vec3((((_e802 * _e944) * 0.6f) * step(_e953, 0f))));
phi_3051_ = _e657;
if _e657 {
let _e958 = f_3.tone;
phi_3051_ = (_e958 < 0f);
}
let _e961 = phi_3051_;
phi_5940_ = _e941;
if _e961 {
phi_5940_ = (_e941 * (1f + (_e656 * _e802)));
}
let _e966 = phi_5940_;
let _e968 = mix((_e939 + ((((vec3<f32>(0.85f, 0.58f, 0.2f) * _e802) * _e944) * 0.55f) * step(0f, _e947))), _e957, vec3(_e966));
phi_5948_ = _e968;
if (_e642 < 0f) {
let _e970 = f_3.edge;
let _e971 = f_3.tone;
let _e977 = f_3.tone;
let _e978 = (clamp(((_e833 - (_e970 * _e971)) / max(_e824, 0.00001f)), -1f, 1f) * _e977);
let _e979 = f_3.edge;
let _e980 = f_3.small;
let _e982 = (_e979 / max(_e980, 0.02f));
let _e985 = exp((_e982 * -26f));
let _e995 = (mix((_e925 * 1.15f), _e957, vec3(_e787)) * ((0.94f - (0.5f * exp((_e982 * -110f)))) + (0.05f * _e602)));
let _e1009 = f_3.mid;
let _e1011 = z_4;
let _e1013 = f_3.small;
param_236 = ((_e1009 * 7f) + ((_e1011 * 2.6f) / vec2(max(_e1013, 0.1f))));
let _e1018 = noise_f((&param_236));
let _e1023 = (*p_6);
let _e1031 = given.uLevel;
phi_5948_ = mix(_e968, ((mix(_e995, (_e995 * 0.45f), vec3((_e802 * 0.8f))) * (1f - ((0.55f * _e985) * _e978))) + vec3(((0.5f * (((smoothstep(0.25f, 0.9f, -(_e978)) * _e985) * smoothstep(0.004f, 0.03f, _e982)) + ((0.5f * smoothstep(0.5f, 0.75f, (_e1018 * smoothstep(0.03f, 0.08f, _e982)))) * smoothstep(-0.3f, 0.8f, (dot(_e1023, vec2<f32>(-0.6f, 0.8f)) + 0.2f))))) * (0.7f + (0.5f * _e1031))))), vec3(-(_e642)));
}
let _e1041 = phi_5948_;
phi_5968_ = _e1041;
if _e643 {
let _e1042 = f_3.edge;
let _e1043 = f_3.small;
let _e1050 = (*p_6);
let _e1051 = (_e1050 - vec2<f32>(-0.15f, 0.1f));
param_237 = _e925;
param_238 = 0.3f;
let _e1052 = siDeep_f((&param_237), (&param_238));
param_239 = _e608;
let _e1054 = siUp_f((&param_239));
let _e1057 = f_3.tone;
let _e1061 = f_3.tone;
if (_e1061 > 0f) {
param_240 = _e608;
let _e1064 = siUp_f((&param_240));
phi_5946_ = ((_e957 * _e957) * mix(vec3<f32>(0.9f, 0.82f, 0.62f), vec3<f32>(1f, 1f, 1f), vec3(_e1064)));
} else {
phi_5946_ = vec3<f32>(0f, 0f, 0f);
}
let _e1069 = phi_5946_;
let _e1071 = dot(_e1051, _e1051);
let _e1077 = given.uLevel;
let _e1082 = z_4;
let _e1084 = f_3.small;
param_241 = (((_e1082 * 5f) / vec2(max(_e1084, 0.1f))) + vec2<f32>(3f, 3f));
let _e1089 = noise_f((&param_241));
let _e1097 = at_2[0u];
let _e1101 = at_2[1u];
param_242 = vec2<f32>((0.5f + (_e1097 * 0.58823526f)), (0.5f - (_e1101 * 0.9090909f)));
let _e1105 = piece_f((&param_242));
mm = _e1105;
let _e1109 = mm[3u];
param_243 = _e845;
let _e1116 = siUp_f((&param_243));
phi_5968_ = mix(_e1041, mix(((((mix(_e1052, (_e925 * 1.4f), vec3(_e1054)) * select(1f, 0f, (_e1057 > 0f))) + _e1069) * (((0.3f + ((1.25f * exp((_e1071 * -1.5f))) * (0.8f + (0.4f * _e1077)))) * (0.8f + (0.35f * _e1089))) * (1f + _e902))) * ((1f - (0.6f * _e802)) * (0.62f + (0.28f * clamp((_e1109 * 1.2f), 0f, 1f))))), (vec3<f32>(0.02f, 0.02f, 0.024f) * (1f + (2f * _e1116))), vec3((1f - smoothstep(_e780, _e582, (_e1042 - ((0.011f * _e1043) + (0.6f * _e582))))))), vec3(_e642));
}
let _e1125 = phi_5968_;
phi_5991_ = _e1125;
if _e630 {
let _e1127 = f_3.edge;
let _e1128 = f_3.small;
let _e1135 = f_3.kind;
let _e1136 = f_3.tone;
param_244 = (_e1135 + (_e1136 * 3f));
let _e1139 = hash11_f((&param_244));
let _e1145 = f_3.tone;
if (_e1145 < 0f) {
let _e1148 = at_2[0u];
let _e1152 = at_2[1u];
param_245 = vec2<f32>((0.5f + (_e1148 * 0.58823526f)), (0.5f - (_e1152 * 0.9090909f)));
let _e1156 = piece_f((&param_245));
phi_5951_ = (0.35f + (0.5f * clamp(_e1156.w, 0f, 1f)));
} else {
phi_5951_ = 0f;
}
let _e1162 = phi_5951_;
let _e1169 = f_3.tone;
if (_e1169 > 0f) {
param_246 = _e608;
let _e1171 = siUp_f((&param_246));
phi_5972_ = (0.9f * (1f - _e1171));
} else {
phi_5972_ = 0f;
}
let _e1175 = phi_5972_;
param_247 = _e608;
let _e1179 = siUp_f((&param_247));
phi_5991_ = mix(_e1125, mix(((mix(vec3<f32>(0.955f, 0.925f, 0.86f), _e745, vec3<f32>(0.75f, 0.75f, 0.75f)) * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(1f, 1f, 1f), mix((_e925 / vec3(max(dot(_e925, vec3<f32>(0.3f, 0.6f, 0.1f)), 0.05f))), vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(_e1162)), vec3<f32>(0.8f, 0.8f, 0.8f))) * mix(vec3<f32>(1f, 1f, 1f), (_e957 * vec3<f32>(1.0471205f, 1.081081f, 1.1627907f)), vec3(_e1175))), mix(vec3<f32>(0.0375f, 0.1075f, 0.1025f), _e957, vec3(_e1179)), vec3(max((1f - smoothstep(0f, (1.6f * _e582), (_e1127 - (0.004f * _e1128)))), (_e802 * 0.9f)))), vec3(_e731));
}
let _e1187 = phi_5991_;
let _e1190 = given.uKind[0i];
let _e1193 = given.uKind[3i];
param_248 = _e608;
let _e1196 = siUp_f((&param_248));
param_249 = -(_e608);
let _e1200 = siUp_f((&param_249));
param_250 = _e642;
let _e1203 = siUp_f((&param_250));
param_251 = _e731;
let _e1207 = siUp_f((&param_251));
param_252 = _e729;
let _e1208 = siUp_f((&param_252));
phi_6016_ = mix(mix((mix(mix(vec3<f32>(0.52625f, 0.60225f, 0.56325f), ((_e1190 + _e1193) * 0.5f), vec3(_e1196)), vec3<f32>(0.82f, 0.82f, 0.82f), vec3(_e1200)) * (1f - (0.9f * _e1203))), _e745, vec3(max(_e1207, (0.6f * _e1208)))), _e1187, vec3(smoothstep(4f, 16f, _e767)));
}
let _e1216 = phi_6016_;
let _e1217 = (-1f / _e581);
phi_6011_ = vec3<f32>(0.075f, 0.215f, 0.205f);
if _e609 {
let _e1223 = given.uKind[0i];
phi_6011_ = mix(vec3<f32>(0.075f, 0.215f, 0.205f), (_e1223 * 0.8f), vec3(_e608));
}
let _e1228 = phi_6011_;
phi_6018_ = _e1228;
if _e618 {
phi_6018_ = mix(_e1228, vec3<f32>(0.8f, 0.8f, 0.8f), vec3(-(_e608)));
}
let _e1233 = phi_6018_;
phi_6022_ = _e1216;
if (_e726 > 0.999f) {
let _e1237 = given.uKind[3i];
param_253 = _e608;
let _e1239 = siUp_f((&param_253));
param_254 = -(_e608);
let _e1243 = siUp_f((&param_254));
phi_6022_ = mix(mix(_e1216, (_e1237 * 0.9f), vec3(_e1239)), vec3<f32>(0.9f, 0.89f, 0.87f), vec3(_e1243));
}
let _e1247 = phi_6022_;
phi_6034_ = _e1233;
if _e643 {
phi_6034_ = (_e1233 * (1f - (0.9f * _e642)));
}
let _e1252 = phi_6034_;
phi_6024_ = _e1247;
if (_e643 && (_e726 > 0.995f)) {
phi_6024_ = mix(_e1247, vec3<f32>(0.02f, 0.02f, 0.02f), vec3(_e642));
}
let _e1258 = phi_6024_;
phi_6064_ = _e1258;
if (_e726 > 1f) {
if (_e734 < 1f) {
param_255 = _e731;
let _e1261 = siUp_f((&param_255));
phi_6031_ = _e1261;
} else {
phi_6031_ = 0f;
}
let _e1263 = phi_6031_;
phi_6064_ = mix(_e1258, _e745, vec3(_e1263));
}
let _e1267 = phi_6064_;
phi_6036_ = _e1252;
if _e630 {
let _e1270 = given.uKind[3i];
param_256 = _e608;
let _e1271 = siUp_f((&param_256));
phi_6036_ = mix(_e1252, mix(vec3<f32>(0.05f, 0.05f, 0.05f), _e1270, vec3(_e1271)), vec3(_e731));
}
let _e1277 = phi_6036_;
param_257 = _e726;
let _e1288 = siCue_f((&param_257));
return mix(_e745, (mix((_e1277 * (1f - (0.5f * (1f - smoothstep(-0.004f, 0.012f, (_e728 - _e705)))))), _e1267, vec3((1f - smoothstep(_e1217, _e583, (_e726 - _e705))))) * ((1f + (0.04f * _e602)) * (1f - (0.5f * _e1288)))), vec3((1f - smoothstep(_e1217, _e583, (_e726 - (1.034f + (0.006f * mix(_e707, _e709, _e694))))))));
}
fn siSet_f(t: ptr<function, f32>, off: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>) {
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
let _e452 = (*turn_1);
let _e455 = (*turn_1);
let _e458 = vec2<f32>(cos((_e452 * 0.5f)), sin((_e455 * 0.5f)));
let _e459 = (*off);
let _e460 = (*off);
let _e464 = inverseSqrt(max((1f - dot(_e459, _e460)), 0.01f));
let _e465 = (_e458 * _e464);
param_258 = _e458;
let _e466 = siConj_f((&param_258));
let _e467 = (*off);
param_259 = _e467;
param_260 = _e466;
let _e468 = siMul_f((&param_259), (&param_260));
let _e469 = (_e468 * _e464);
let _e470 = (*t);
let _e472 = cosh((0.5f * _e470));
let _e473 = (*t);
let _e475 = sinh((0.5f * _e473));
param_261 = _e469;
let _e477 = siConj_f((&param_261));
siGoA = ((_e465 * _e472) + (_e477 * _e475));
param_262 = _e465;
let _e481 = siConj_f((&param_262));
siGoB = ((_e469 * _e472) + (_e481 * _e475));
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_263: f32;
var param_264: vec2<f32>;
var param_265: f32;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var phi_5142_: bool;
var phi_6154_: f32;
var phi_6153_: vec2<f32>;
var phi_6155_: vec3<f32>;
let _e451 = given.uLoop;
let _e455 = (0.4f + (0.05f * sin((6.2831855f * _e451))));
let _e458 = given.uOwn[0i];
let _e459 = (_e458 < 0f);
phi_5142_ = _e459;
if _e459 {
let _e461 = given.uVar;
phi_5142_ = (_e461 < 0.5f);
}
let _e464 = phi_5142_;
phi_6154_ = _e455;
phi_6153_ = vec2<f32>(0.1f, 0.22f);
if _e464 {
let _e465 = (1f + _e458);
phi_6154_ = (_e455 * _e465);
phi_6153_ = (vec2<f32>(0.1f, 0.22f) * _e465);
}
let _e469 = phi_6154_;
let _e471 = phi_6153_;
let _e473 = given.uTravel;
param_263 = (4.896905f * (fract((_e473 * 0.0038f)) - 0.5f));
param_264 = _e471;
param_265 = _e469;
siSet_f((&param_263), (&param_264), (&param_265));
let _e479 = given.uVar;
if (_e479 < 0.5f) {
let _e481 = (*p_7);
param_266 = _e481;
let _e482 = siPaper_f((&param_266));
phi_6155_ = _e482;
} else {
let _e483 = (*p_7);
param_267 = _e483;
let _e484 = siGlass_f((&param_267));
phi_6155_ = _e484;
}
let _e486 = phi_6155_;
let _e487 = (*p_7);
return (_e486 * (1.05f - (0.11f * length((_e487 - vec2<f32>(-0.6f, 0.45f))))));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_268: f32;
var phi_6156_: f32;
let _e448 = given.uStand[0u];
param_268 = _e448;
let _e449 = rot_f((&param_268));
let _e450 = (*p_8);
(*p_8) = (_e449 * _e450);
let _e454 = given.uBend[0u];
if (_e454 > 1.5f) {
let _e456 = (6.2831855f / _e454);
let _e457 = (*p_8);
let _e458 = length(_e457);
if (_e458 > 0.00001f) {
let _e461 = (*p_8)[1u];
let _e463 = (*p_8)[0u];
phi_6156_ = atan2(_e461, _e463);
} else {
phi_6156_ = 0f;
}
let _e466 = phi_6156_;
let _e473 = abs(((_e466 - (floor((_e466 / _e456)) * _e456)) - (3.1415927f / _e454)));
(*p_8) = (vec2<f32>(cos(_e473), sin(_e473)) * _e458);
}
let _e480 = given.uBend[1u];
let _e482 = (*p_8);
let _e483 = (*p_8);
let _e488 = (*p_8);
(*p_8) = (_e488 * max(0.2f, (1f + ((0.55f * _e480) * dot(_e482, _e483)))));
let _e492 = given.uBend[2u];
let _e495 = (*p_8)[1u];
let _e498 = given.uTime;
let _e502 = (*p_8)[1u];
let _e510 = (*p_8)[0u];
let _e515 = (*p_8)[0u];
let _e524 = (*p_8);
(*p_8) = (_e524 + (vec2<f32>((sin(((_e495 * 9f) + (_e498 * 0.53f))) + (0.6f * sin(((_e502 * 21f) - (_e498 * 0.71f))))), (sin(((_e510 * 8f) - (_e498 * 0.47f))) + (0.6f * sin(((_e515 * 19f) + (_e498 * 0.67f)))))) * (0.02f * _e492)));
let _e526 = (*p_8);
let _e529 = given.uStand[3u];
let _e533 = given.uStand;
return ((_e526 / vec2(_e529)) + _e533.yz);
}
fn main_1() {
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec3<f32>;
var param_272: vec2<f32>;
var param_273: vec3<f32>;
var param_274: f32;
var param_275: vec3<f32>;
var param_276: vec2<f32>;
var phi_5781_: vec2<f32>;
var phi_5782_: vec3<f32>;
siJ = vec2<f32>(1f, 0f);
siLz = vec2<f32>(-0.6f, 0.8f);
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
phi_5781_ = _e476;
if _e479 {
param_269 = _e476;
let _e480 = worldStand_f((&param_269));
phi_5781_ = _e480;
}
let _e482 = phi_5781_;
param_270 = _e482;
let _e483 = render_f((&param_270));
let _e484 = max(_e483, vec3<f32>(0f, 0f, 0f));
phi_5782_ = _e484;
if _e479 {
param_271 = _e484;
param_272 = _e471;
let _e485 = worldColour_f((&param_271), (&param_272));
phi_5782_ = _e485;
}
let _e487 = phi_5782_;
param_273 = _e487;
let _e489 = given.uHue;
param_274 = _e489;
let _e490 = hueShift_f((&param_273), (&param_274));
param_275 = _e490;
let _e491 = grade_f((&param_275));
let _e493 = given.uTime;
param_276 = (_e465 + vec2((fract(_e493) * 91.7f)));
let _e498 = hash21_f((&param_276));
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
