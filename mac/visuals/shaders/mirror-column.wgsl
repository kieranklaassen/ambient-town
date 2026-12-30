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
var<private> mcG: f32;
var<private> mcC: vec3<f32>;
var<private> mcWin: f32;
var<private> mcAut: f32;
var<private> mcS: vec2<f32>;
var<private> mcDark: f32;
var<private> mcB: bool;
var<private> mcT: f32;
var<private> mcE: f32;
var<private> mcD: f32;
var<private> mcH: f32;
var<private> mcSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e472 = (*p);
(*p) = fract((_e472 * vec2<f32>(105.354f, 406.228f)));
let _e475 = (*p);
let _e476 = (*p);
let _e479 = (*p);
(*p) = (_e479 + vec2(dot(_e475, (_e476 + vec2<f32>(47.04f, 47.04f)))));
let _e483 = (*p)[0u];
let _e485 = (*p)[1u];
return fract((_e483 * _e485));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e472 = (*c);
let _e480 = (*c)[2u];
let _e484 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e472.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e484)) * _e480);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e474 = (*c_1);
let _e479 = (*c_1);
let _e485 = (*c_1)[2u];
let _e487 = (*c_1)[1u];
let _e490 = mix(vec4<f32>(_e474.z, _e474.y, -1f, 0.6666667f), vec4<f32>(_e479.y, _e479.z, 0f, -0.33333334f), vec4(step(_e485, _e487)));
q = _e490;
let _e493 = (*c_1)[0u];
let _e498 = (*c_1)[0u];
let _e503 = q[0u];
let _e504 = (*c_1)[0u];
r = mix(vec4<f32>(_e490.x, _e490.y, _e490.w, _e493), vec4<f32>(_e498, _e490.y, _e490.z, _e490.x), vec4(step(_e503, _e504)));
let _e509 = r[0u];
let _e511 = r[3u];
let _e513 = r[1u];
let _e515 = (_e509 - min(_e511, _e513));
let _e517 = r[2u];
let _e518 = r[3u];
let _e519 = r[1u];
let _e526 = r[0u];
let _e529 = r[0u];
return vec3<f32>(abs((_e517 + ((_e518 - _e519) / ((6f * _e515) + 0.000001f)))), (_e515 / (_e526 + 0.000001f)), _e529);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6169_: bool;
let _e476 = given.uCalm;
let _e477 = (_e476 <= 0f);
phi_6169_ = _e477;
if _e477 {
let _e479 = given.uPull;
phi_6169_ = (_e479 <= 0f);
}
let _e482 = phi_6169_;
if _e482 {
let _e483 = (*c_2);
return _e483;
}
let _e484 = (*c_2);
param = _e484;
let _e485 = gradeToHsv_f((&param));
h = _e485;
let _e487 = given.uArcMid;
let _e489 = given.uArcWide;
let _e491 = h[0u];
let _e499 = h[1u];
let _e502 = h[2u];
param_1 = vec3<f32>(fract((_e487 + (_e489 * sin((6.2831855f * (_e491 - 0.32f)))))), (_e499 * 0.9f), _e502);
let _e504 = gradeToRgb_f((&param_1));
let _e505 = (*c_2);
let _e507 = given.uPull;
(*c_2) = mix(_e505, _e504, vec3(_e507));
let _e510 = (*c_2);
let _e512 = (*c_2);
(*c_2) = mix(_e512, vec3(dot(_e510, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e476));
let _e516 = min(_e476, 0.5f);
let _e517 = (*c_2);
return ((_e517 * (1f - (0.2f * _e516))) + vec3((0.024f * _e516)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e473 = (*turn);
let _e474 = (_e473 * 6.2831855f);
let _e475 = cos(_e474);
let _e476 = (*c_3);
let _e478 = (*c_3);
let _e483 = (*c_3);
return (((_e476 * _e475) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e478) * sin(_e474))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e483)) * (1f - _e475)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e472 = (*c_4);
return dot(_e472, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6469_: f32;
var phi_6470_: vec3<f32>;
var phi_6471_: f32;
let _e476 = (*c_5);
let _e480 = given.uTouch[0u];
(*c_5) = (min(_e476, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e480)));
let _e484 = (*c_5);
let _e487 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e484, vec3((1f + (select(1.1f, 0.7f, (_e487 < 0f)) * _e487)))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_2 = _e495;
let _e496 = worldLight_f((&param_2));
let _e499 = given.uTouch[3u];
phi_6469_ = _e496;
if (_e499 > 0f) {
let _e501 = (*c_5);
(*c_5) = max((_e501 + vec3((_e499 * (1f - (2f * min(_e496, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e509 = (*c_5);
param_3 = _e509;
let _e510 = worldLight_f((&param_3));
phi_6469_ = _e510;
}
let _e512 = phi_6469_;
let _e514 = given.uToned;
if (_e514 > 0f) {
let _e516 = clamp(_e512, 0f, 1f);
if (_e516 < 0.5f) {
let _e520 = given.uTones[0i];
let _e523 = given.uTones[1i];
phi_6470_ = mix(_e520, _e523, vec3(smoothstep(0f, 0.5f, _e516)));
} else {
let _e529 = given.uTones[1i];
let _e532 = given.uTones[2i];
phi_6470_ = mix(_e529, _e532, vec3(smoothstep(0.5f, 1f, _e516)));
}
let _e537 = phi_6470_;
let _e538 = (*c_5);
(*c_5) = mix(_e538, _e537, vec3(_e514));
}
let _e541 = (*c_5);
param_4 = _e541;
let _e542 = worldLight_f((&param_4));
let _e544 = (*c_5);
let _e547 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e542), _e544, vec3((1f + (select(1.2f, 1f, (_e547 < 0f)) * _e547)))), vec3<f32>(0f, 0f, 0f));
let _e557 = given.uMist[3u];
if (_e557 > 0f) {
let _e560 = (*p_1)[1u];
let _e562 = clamp((0.5f + _e560), 0f, 1f);
let _e564 = given.uMistFrom;
if (_e564 < 0f) {
phi_6471_ = mix(1f, (1f - _e562), -(_e564));
} else {
phi_6471_ = mix(1f, _e562, _e564);
}
let _e571 = phi_6471_;
let _e572 = (*c_5);
let _e574 = given.uMist;
(*c_5) = mix(_e572, _e574.xyz, vec3(clamp((_e557 * mix(1f, (1.4f * _e571), abs(_e564))), 0f, 1f)));
}
let _e583 = (*c_5);
let _e585 = given.uEdge;
let _e586 = (*p_1);
return (_e583 * (1f - (_e585 * smoothstep(0.3f, 1.05f, length((_e586 * vec2<f32>(0.8f, 1.1f)))))));
}
fn mcBell_f(x: ptr<function, f32>) -> f32 {
let _e472 = (*x);
let _e474 = (*x);
return exp((-(_e472) * _e474));
}
fn mcFan_f(P: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var param_5: f32;
var phi_6375_: f32;
var phi_6374_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
let _e474 = (*P);
let _e476 = mcS[1u];
let _e478 = mcS[0u];
let _e482 = (*P);
let _e483 = mcS;
let _e485 = vec2<f32>(dot(_e474, vec2<f32>(_e476, -(_e478))), dot(_e482, _e483));
q_1 = _e485;
let _e487 = max(length(_e485), 1f);
let _e489 = q_1[0u];
let _e491 = q_1[1u];
let _e493 = atan2(_e489, (_e491 + 0.00001f));
phi_6375_ = (_e493 * (0.5f + (0.5f / _e487)));
phi_6374_ = 0i;
loop {
let _e498 = phi_6375_;
let _e500 = phi_6374_;
local = _e498;
local_1 = _e498;
local_2 = _e498;
local_3 = _e498;
local_4 = _e498;
local_5 = _e498;
if (_e500 < 3i) {
let _e504 = ((2f * _e498) - _e493);
local_6 = clamp((_e498 - clamp((((_e487 * sin(_e504)) - sin(_e498)) / max((((2f * _e487) * cos(_e504)) - cos(_e498)), 0.3f)), -0.4f, 0.4f)), -1.6f, 1.6f);
continue;
} else {
break;
}
continuing {
let _e587 = local_6;
phi_6375_ = _e587;
phi_6374_ = (_e500 + 1i);
}
}
let _e520 = local;
let _e526 = local_1;
let _e527 = cos(_e526);
let _e529 = max(((_e487 * cos(((2f * _e520) - _e493))) - _e527), 0f);
let _e531 = mcSun[1u];
let _e533 = mcSun;
let _e537 = ((_e529 * _e531) / max(length(_e533.xz), 0.05f));
let _e539 = local_2;
let _e542 = local_3;
let _e551 = local_4;
let _e556 = mcH;
let _e558 = local_5;
let _e563 = (_e556 * (1f - (0.02f * sin((_e558 * 9f)))));
param_5 = (((_e537 - _e563) + 0.1f) * 10f);
let _e581 = mcBell_f((&param_5));
return ((((max(_e527, 0f) / (max(_e527, 0.02f) + (1.1f * _e529))) * mix(1f, ((0.7f + (0.35f * sin(((_e539 * 31f) + (1.5f * sin((_e542 * 13f))))))) + (0.25f * sin((_e551 * 73f)))), clamp((_e529 * 0.7f), 0f, 1f))) * (1f - smoothstep((_e563 - 0.16f), (_e563 + 0.05f), _e537))) * (1f + (0.8f * _e581)));
}
fn mcShade_f(P_1: ptr<function, vec2<f32>>) -> f32 {
let _e472 = (*P_1);
let _e473 = mcS;
let _e474 = dot(_e472, _e473);
let _e475 = (*P_1);
let _e477 = mcS[1u];
let _e480 = mcS[0u];
let _e483 = abs(dot(_e475, vec2<f32>(-(_e477), _e480)));
let _e485 = mcSun[1u];
let _e486 = mcSun;
let _e490 = (_e485 / max(length(_e486.xz), 0.05f));
let _e492 = given.uTone;
let _e494 = mix(0.5f, 1.6f, (1f - _e492));
let _e495 = mcB;
if _e495 {
let _e496 = mcT;
let _e497 = (_e496 / _e490);
let _e499 = (1f / max(_e497, 1.05f));
let _e504 = (_e494 * (0.02f + (0.06f * max(-(_e474), 0f))));
return smoothstep(-(_e504), _e504, max(((_e483 * sqrt((1f - (_e499 * _e499)))) - ((_e497 + _e474) * _e499)), (_e474 + _e499)));
}
let _e521 = (-(_e474) - sqrt(max((1f - (_e483 * _e483)), 0f)));
let _e525 = (_e494 * (0.02f + (0.035f * max(_e521, 0f))));
let _e530 = mcH;
let _e531 = (2f * _e525);
let _e533 = mcH;
return (1f - (((1f - smoothstep((1f - _e525), (1f + _e525), _e483)) * (1f - smoothstep((_e530 - _e531), (_e533 + _e531), (_e521 * _e490)))) * smoothstep(-0.3f, 0.1f, _e521)));
}
fn mcLine_f(p_2: ptr<function, vec2<f32>>, a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e474 = (*b);
let _e475 = (*a);
let _e476 = (_e474 - _e475);
let _e477 = (*p_2);
let _e478 = (*a);
let _e479 = (_e477 - _e478);
return length((_e479 - (_e476 * clamp((dot(_e479, _e476) / max(dot(_e476, _e476), 0.00001f)), 0f, 1f))));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e472 = (*a_1);
let _e473 = cos(_e472);
let _e474 = (*a_1);
let _e475 = sin(_e474);
return mat2x2<f32>(vec2<f32>(_e473, -(_e475)), vec2<f32>(_e475, _e473));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e472 = (*n);
return fract((sin((_e472 * 127.1f)) * 43758.547f));
}
fn mcLay_f(d: ptr<function, f32>, col: ptr<function, vec3<f32>>, soft: ptr<function, f32>, op: ptr<function, f32>) {
let _e475 = (*d);
let _e476 = fwidth(_e475);
let _e479 = (*soft);
let _e480 = ((min(_e476, 0.05f) * 0.75f) + _e479);
let _e483 = (*d);
let _e486 = (*op);
let _e488 = (*d);
let _e493 = (*soft);
let _e498 = (*col);
(*col) = (_e498 * (1f - ((0.16f * exp((min(_e488, 0f) * 40f))) * (1f - smoothstep(0f, 0.03f, _e493)))));
let _e500 = mcC;
let _e501 = (*col);
mcC = mix(_e500, _e501, vec3(((1f - smoothstep((-0.0001f - _e480), (_e480 + 0.0001f), _e483)) * _e486)));
return;
}
fn mcLay_ff(d_1: ptr<function, f32>, col_1: ptr<function, vec3<f32>>) {
var param_6: f32;
var param_7: vec3<f32>;
var param_8: f32;
var param_9: f32;
let _e477 = (*d_1);
param_6 = _e477;
let _e478 = (*col_1);
param_7 = _e478;
param_8 = 0f;
param_9 = 1f;
mcLay_f((&param_6), (&param_7), (&param_8), (&param_9));
return;
}
fn mcWash_f(c_6: ptr<function, vec3<f32>>, m: ptr<function, vec4<f32>>) -> vec3<f32> {
let _e473 = (*c_6);
let _e474 = (*c_6);
let _e477 = (*m);
let _e481 = (*m)[0u];
let _e483 = (*m)[1u];
let _e485 = (*m)[2u];
let _e494 = (*m)[3u];
let _e496 = mcG;
return mix(_e473, ((vec3<f32>(0.2f, 0.2f, 0.2f) + (_e474 * 0.8f)) * (vec3<f32>(0.3f, 0.3f, 0.3f) + ((_e477.xyz * 0.7f) / vec3(max(max(_e481, max(_e483, _e485)), 0.05f))))), vec3(clamp(((_e494 * 0.6f) * _e496), 0f, 1f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_381_: bool;
var phi_388_: bool;
var phi_395_: bool;
let _e473 = (*uv)[0u];
let _e474 = (_e473 < 0f);
phi_381_ = _e474;
if !(_e474) {
let _e476 = (*uv)[0u];
phi_381_ = (_e476 > 1f);
}
let _e479 = phi_381_;
phi_388_ = _e479;
if !(_e479) {
let _e482 = (*uv)[1u];
phi_388_ = (_e482 < 0f);
}
let _e485 = phi_388_;
phi_395_ = _e485;
if !(_e485) {
let _e488 = (*uv)[1u];
phi_395_ = (_e488 > 1f);
}
let _e491 = phi_395_;
if _e491 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e492 = (*uv);
let _e493 = textureSample(uMapT, uMapS, _e492);
return _e493;
}
fn mcBlot_f(k: ptr<function, i32>) -> vec3<f32> {
let _e472 = (*k);
let _e475 = given.uKind[_e472];
let _e478 = mcWin;
let _e484 = mcAut;
return mix(mix(_e475, ((_e475 * 0.6f) + vec3<f32>(0.22f, 0.27f, 0.34f)), vec3((0.7f * _e478))), ((_e475 * vec3<f32>(1f, 0.74f, 0.42f)) + vec3<f32>(0.12f, 0.03f, 0f)), vec3((0.7f * _e484)));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e477 = (*p_3);
let _e478 = floor(_e477);
let _e479 = (*p_3);
let _e480 = fract(_e479);
f = ((_e480 * _e480) * (vec2<f32>(3f, 3f) - (_e480 * 2f)));
param_10 = _e478;
let _e485 = hash21_f((&param_10));
param_11 = (_e478 + vec2<f32>(1f, 0f));
let _e487 = hash21_f((&param_11));
let _e489 = f[0u];
param_12 = (_e478 + vec2<f32>(0f, 1f));
let _e492 = hash21_f((&param_12));
param_13 = (_e478 + vec2<f32>(1f, 1f));
let _e494 = hash21_f((&param_13));
let _e495 = f[0u];
let _e498 = f[1u];
return mix(mix(_e485, _e487, _e489), mix(_e492, _e494, _e495), _e498);
}
fn mcBloom_f(q_2: ptr<function, vec2<f32>>, paper: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: i32;
var param_17: vec2<f32>;
var param_18: vec3<f32>;
var param_19: vec4<f32>;
var param_20: f32;
var param_21: vec3<f32>;
var l: vec2<f32>;
var param_22: f32;
var param_23: vec3<f32>;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: vec3<f32>;
var param_28: f32;
var param_29: f32;
var c_7: vec2<f32>;
var param_30: f32;
var param_31: i32;
var param_32: i32;
var param_33: f32;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: f32;
var param_39: i32;
var param_40: f32;
var param_41: vec3<f32>;
var s: vec2<f32>;
var param_42: f32;
var param_43: i32;
var param_44: f32;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: i32;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var phi_6347_: i32;
var phi_6348_: i32;
var phi_6349_: i32;
var phi_6350_: i32;
let _e515 = (*paper);
mcC = _e515;
let _e517 = (*q_2)[0u];
let _e521 = (*q_2)[1u];
param_14 = vec2<f32>(((_e517 * 3f) + 4f), (_e521 * 34f));
let _e524 = noise_f((&param_14));
let _e525 = (*q_2);
param_15 = ((_e525 * vec2<f32>(3f, 5f)) + vec2<f32>(11f, 11f));
let _e528 = noise_f((&param_15));
param_16 = 2i;
let _e529 = mcBlot_f((&param_16));
let _e534 = (mix(vec3<f32>(0.2f, 0.34f, 0.2f), (_e529 * 0.8f), vec3<f32>(0.55f, 0.55f, 0.55f)) * (0.85f + (0.3f * _e524)));
let _e535 = (*q_2)[0u];
let _e538 = (*q_2)[1u];
param_17 = vec2<f32>((0.5f + (0.52f * _e535)), (1f - clamp(((_e538 - 0.5f) * 0.5263158f), 0f, 1f)));
let _e544 = piece_f((&param_17));
let _e546 = mcC;
param_18 = _e546;
param_19 = (_e544 * vec4<f32>(1f, 1f, 1f, 0.8f));
let _e547 = mcWash_f((&param_18), (&param_19));
mcC = _e547;
let _e549 = given.uTime;
let _e550 = (_e549 * 0.23f);
let _e551 = (*q_2)[1u];
let _e555 = (*q_2)[1u];
let _e558 = (*q_2)[0u];
let _e559 = (*q_2)[1u];
let _e564 = ((_e558 - (0.1f * sin((_e559 * 1.7f)))) - (((0.05f * sin((_e550 + _e551))) * _e555) * 0.5f));
let _e567 = (*q_2)[1u];
param_20 = max((abs(_e564) - 0.03f), (_e567 - 1.6f));
param_21 = (_e534 * 0.8f);
mcLay_ff((&param_20), (&param_21));
phi_6347_ = 0i;
loop {
let _e572 = phi_6347_;
if (_e572 < 3i) {
let _e574 = f32(_e572);
let _e578 = (*q_2)[1u];
l = vec2<f32>((_e564 * select(-1f, 1f, (_e572 == 1i))), ((_e578 - 0.2f) - (0.3f * _e574)));
let _e584 = l[0u];
let _e586 = l[0u];
let _e588 = l[0u];
let _e592 = l[1u];
l[1u] = (_e592 - ((0.55f * _e584) - ((0.5f * _e586) * _e588)));
let _e594 = l[0u];
let _e595 = (0.1f * _e574);
let _e602 = l[1u];
let _e605 = l[0u];
let _e608 = l[1u];
let _e613 = mcWin;
param_22 = max((abs(_e602) - (0.16f * sin((3.1415927f * clamp((_e594 / (0.72f - _e595)), 0f, 1f))))), -(_e605));
param_23 = (_e534 * (0.8f + (0.35f * step(0f, _e608))));
param_24 = 0f;
param_25 = (1f - (0.6f * _e613));
mcLay_f((&param_22), (&param_23), (&param_24), (&param_25));
let _e616 = l[1u];
let _e620 = l[0u];
let _e623 = l[0u];
param_26 = (abs(_e616) - 0.006f);
param_27 = (_e534 * 1.6f);
param_28 = 0.002f;
param_29 = ((0.6f * step(0f, _e620)) * step(_e623, (0.66f - _e595)));
mcLay_f((&param_26), (&param_27), (&param_28), (&param_29));
continue;
} else {
break;
}
continuing {
phi_6347_ = (_e572 + 1i);
}
}
let _e628 = (*q_2);
c_7 = (_e628 - vec2<f32>((0.023924934f + (0.06f * sin((_e550 + 1.6f)))), 1.74f));
let _e636 = c_7[1u];
c_7[1u] = (_e636 * 1.12f);
let _e638 = c_7;
let _e639 = length(_e638);
let _e640 = c_7[1u];
let _e642 = c_7[0u];
phi_6348_ = 0i;
loop {
let _e646 = phi_6348_;
if (_e646 < 4i) {
let _e648 = f32(_e646);
let _e649 = (9f - _e648);
let _e658 = ((((atan2(_e640, (_e642 + 0.00001f)) * 0.15915494f) * _e649) + (0.5f * _e648)) + (0.04f * sin(((_e549 * 0.19f) + _e648))));
let _e659 = floor(_e658);
let _e662 = abs((fract(_e658) - 0.5f));
let _e663 = (_e662 * 2f);
let _e667 = (_e659 - (floor((_e659 / _e649)) * _e649));
param_30 = (_e667 + (7f * _e648));
let _e670 = hash11_f((&param_30));
let _e675 = mcG;
let _e679 = (i32(_e667) + (4i * _e646));
let _e689 = given.uBands[(_e679 - (i32(floor((f32(_e679) / f32(16i)))) * 16i))];
let _e693 = ((0.82f - (0.17f * _e648)) * ((0.86f + (0.16f * _e670)) + ((0.22f * _e675) * (_e689 - 0.2f))));
if (_e646 == 0i) {
phi_6350_ = 1i;
} else {
if (_e646 == 1i) {
phi_6349_ = 3i;
} else {
phi_6349_ = select(1i, 4i, (_e646 == 2i));
}
let _e705 = phi_6349_;
phi_6350_ = _e705;
}
let _e707 = phi_6350_;
param_31 = _e707;
let _e708 = mcBlot_f((&param_31));
param_32 = 3i;
let _e709 = mcBlot_f((&param_32));
let _e720 = (mix(_e708, _e709, vec3((0.2f * _e670))) * ((0.72f + (0.36f * smoothstep(0.1f, 0.8f, (_e639 / max(_e693, 0.1f))))) + (0.12f * _e524)));
param_33 = (_e639 - (_e693 * (1f - (((_e662 * 0.84f) * _e663) * _e663))));
param_34 = (_e720 * (1f - (0.3f * smoothstep(0.75f, 1f, _e663))));
mcLay_ff((&param_33), (&param_34));
param_35 = max((((abs(_e663) * 0.1f) * _e639) - 0.005f), (_e639 - (_e693 * 0.8f)));
param_36 = ((_e720 * 1.35f) + vec3<f32>(0.05f, 0.05f, 0.05f));
param_37 = 0.003f;
param_38 = 0.5f;
mcLay_f((&param_35), (&param_36), (&param_37), (&param_38));
continue;
} else {
break;
}
continuing {
phi_6348_ = (_e646 + 1i);
}
}
let _e737 = given.uDrone;
let _e739 = mcG;
param_39 = 0i;
let _e742 = mcBlot_f((&param_39));
param_40 = ((_e639 - 0.17f) - ((0.03f * _e737) * _e739));
param_41 = (_e742 * 0.35f);
mcLay_ff((&param_40), (&param_41));
let _e744 = (_e639 * 30f);
param_42 = (floor(_e744) * 2.4f);
let _e747 = rot_f((&param_42));
let _e748 = c_7;
s = (_e747 * _e748);
let _e751 = s[1u];
let _e753 = s[0u];
let _e755 = atan2(_e751, (_e753 + 0.00001f));
let _e769 = given.uKeys;
param_43 = 3i;
let _e772 = mcBlot_f((&param_43));
param_44 = ((length(vec2<f32>((((fract((_e755 * 1.9098592f)) - 0.5f) * _e639) * 0.5f), ((fract(_e744) * 0.033333335f) - 0.016f))) - 0.008f) - (0.008f * _e769));
param_45 = mix(vec3<f32>(0.95f, 0.8f, 0.4f), _e772, vec3<f32>(0.5f, 0.5f, 0.5f));
param_46 = 0.001f;
param_47 = (step(0.06f, _e639) * step(_e639, 0.3f));
mcLay_f((&param_44), (&param_45), (&param_46), (&param_47));
let _e779 = given.uHits;
param_48 = 4i;
let _e785 = mcBlot_f((&param_48));
param_49 = (abs(((_e639 - 0.3f) - (0.8f * (1f - _e779)))) - 0.02f);
param_50 = _e785;
param_51 = 0.006f;
param_52 = _e779;
mcLay_f((&param_49), (&param_50), (&param_51), (&param_52));
let _e786 = (*paper);
let _e787 = mcC;
let _e788 = (*q_2)[0u];
return mix(_e786, _e787, vec3((1f - smoothstep(0.96f, 1.02f, (abs(_e788) + (0.04f * _e528))))));
}
fn mcDahlia_f(q_3: ptr<function, vec2<f32>>, paper_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec3<f32>;
var param_56: vec4<f32>;
var param_57: f32;
var param_58: i32;
var param_59: i32;
var param_60: f32;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: f32;
var param_66: f32;
var param_67: i32;
var param_68: f32;
var param_69: vec3<f32>;
var param_70: i32;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var phi_6357_: i32;
let _e495 = (*paper_1);
mcC = _e495;
let _e496 = (*q_3);
let _e497 = length(_e496);
let _e499 = (*q_3)[1u];
let _e501 = (*q_3)[0u];
let _e505 = (*q_3);
param_53 = (_e505 * 18f);
let _e507 = noise_f((&param_53));
let _e508 = (*q_3);
param_54 = (vec2<f32>(0.5f, 0.5f) + (_e508 * 0.48f));
let _e511 = piece_f((&param_54));
let _e513 = mcC;
param_55 = _e513;
param_56 = (_e511 * vec4<f32>(1f, 1f, 1f, 0.6f));
let _e514 = mcWash_f((&param_55), (&param_56));
mcC = _e514;
phi_6357_ = 0i;
loop {
let _e516 = phi_6357_;
if (_e516 < 5i) {
let _e518 = f32(_e516);
let _e520 = (18f - (2f * _e518));
let _e525 = given.uTime;
let _e533 = given.uTravel;
let _e535 = (((((atan2(_e499, (_e501 + 0.00001f)) * 0.15915494f) * _e520) + (0.5f * _e518)) + (0.06f * sin(((_e525 * 0.13f) + (_e518 * 1.7f))))) + (_e533 * 0.004f));
let _e536 = floor(_e535);
let _e539 = abs((fract(_e535) - 0.5f));
let _e540 = (_e539 * 2f);
let _e544 = (_e536 - (floor((_e536 / _e520)) * _e520));
param_57 = (_e544 + (5f * _e518));
let _e547 = hash11_f((&param_57));
let _e552 = mcG;
let _e556 = (i32(_e544) + (3i * _e516));
let _e566 = given.uBands[(_e556 - (i32(floor((f32(_e556) / f32(16i)))) * 16i))];
let _e570 = ((0.99f - (0.19f * _e518)) * ((0.9f + (0.06f * _e547)) + ((0.16f * _e552) * (_e566 - 0.25f))));
let _e574 = (_e539 * 0.24f);
let _e583 = clamp((_e497 / max(_e570, 0.05f)), 0f, 1f);
param_58 = select(3i, 4i, ((_e516 - (i32(floor((f32(_e516) / f32(2i)))) * 2i)) == 0i));
let _e593 = mcBlot_f((&param_58));
param_59 = 1i;
let _e594 = mcBlot_f((&param_59));
let _e597 = given.uPad;
let _e611 = (mix(_e593, _e594, vec3((smoothstep(0.55f, 1f, _e583) * (0.4f + (0.4f * _e597))))) * (((0.5f + (0.62f * smoothstep(0.4f, 1f, _e583))) - ((_e539 * 0.5f) * _e540)) + (0.14f * _e507)));
let _e613 = given.uHits;
param_60 = (((_e497 - 1f) + _e613) * 6.6666665f);
let _e618 = mcBell_f((&param_60));
param_61 = (_e497 - (_e570 * ((1f - ((_e539 * 0.6f) * _e540)) - (((_e574 * _e540) * _e540) * _e540))));
param_62 = (_e611 * (1f + ((0.8f * _e613) * _e618)));
mcLay_ff((&param_61), (&param_62));
param_63 = max(((_e574 * _e497) - 0.004f), (_e497 - (_e570 * 0.85f)));
param_64 = ((_e611 * 1.5f) + vec3<f32>(0.04f, 0.04f, 0.04f));
param_65 = 0.003f;
param_66 = 0.55f;
mcLay_f((&param_63), (&param_64), (&param_65), (&param_66));
continue;
} else {
break;
}
continuing {
phi_6357_ = (_e516 + 1i);
}
}
let _e632 = given.uDrone;
let _e634 = mcG;
param_67 = 0i;
let _e637 = mcBlot_f((&param_67));
param_68 = ((_e497 - 0.12f) - ((0.04f * _e632) * _e634));
param_69 = ((_e637 * 0.5f) + vec3<f32>(0.03f, 0.03f, 0.03f));
mcLay_ff((&param_68), (&param_69));
let _e640 = (*q_3);
let _e648 = given.uKeys;
param_70 = 1i;
let _e651 = mcBlot_f((&param_70));
param_71 = (((length((fract((_e640 * 22f)) - vec2<f32>(0.5f, 0.5f))) * 0.045f) - 0.012f) - (0.006f * _e648));
param_72 = _e651;
param_73 = 0.002f;
param_74 = step(_e497, 0.15f);
mcLay_f((&param_71), (&param_72), (&param_73), (&param_74));
let _e653 = (*paper_1);
let _e654 = mcC;
return mix(_e653, _e654, vec3((1f - smoothstep(0.97f, 1f, _e497))));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_75: vec2<f32>;
var param_76: vec2<f32>;
let _e474 = (*p_4);
param_75 = _e474;
let _e475 = hash21_f((&param_75));
let _e476 = (*p_4);
param_76 = ((_e476 + vec2(_e475)) + vec2<f32>(17.3f, 17.3f));
let _e480 = hash21_f((&param_76));
return vec2<f32>(_e475, _e480);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e472 = (*x_1);
let _e474 = (clamp(_e472, 0f, 1f) * 15f);
let _e476 = i32(floor(_e474));
let _e479 = given.uBands[_e476];
let _e484 = given.uBands[min((_e476 + 1i), 15i)];
return mix(_e479, _e484, fract(_e474));
}
fn mcPen_f(paper_2: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e472 = mcDark;
let _e477 = given.uKind[0i];
return mix(mix(vec3<f32>(0.07f, 0.08f, 0.11f), vec3<f32>(0.86f, 0.87f, 0.84f), vec3(_e472)), (_e477 * 0.75f), vec3<f32>(0.3f, 0.3f, 0.3f));
}
fn mcPeaks_f(q_4: ptr<function, vec2<f32>>, paper_3: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_77: vec3<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec3<f32>;
var param_82: vec4<f32>;
var param_83: i32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: f32;
var param_88: i32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: f32;
var param_92: f32;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: i32;
var param_98: f32;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: i32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: f32;
var param_114: f32;
var b_1: vec2<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var gh: vec2<f32>;
var param_117: vec2<f32>;
var param_118: i32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: f32;
var phi_6344_: i32;
var phi_6345_: i32;
let _e521 = (*paper_3);
mcC = _e521;
let _e522 = (*paper_3);
param_77 = _e522;
let _e523 = mcPen_f((&param_77));
let _e525 = (*q_4)[0u];
let _e529 = (*q_4)[1u];
param_78 = vec2<f32>(((_e525 * 3f) + 4f), (_e529 * 34f));
let _e532 = noise_f((&param_78));
let _e533 = (*q_4);
param_79 = ((_e533 * vec2<f32>(3f, 5f)) + vec2<f32>(11f, 11f));
let _e536 = noise_f((&param_79));
let _e537 = (*q_4)[0u];
let _e540 = (*q_4)[1u];
param_80 = vec2<f32>((0.5f + (0.52f * _e537)), (1f - clamp(((_e540 - 0.5f) * 0.5263158f), 0f, 1f)));
let _e546 = piece_f((&param_80));
let _e548 = mcC;
param_81 = _e548;
param_82 = (_e546 * vec4<f32>(1f, 1f, 1f, 0.7f));
let _e549 = mcWash_f((&param_81), (&param_82));
mcC = _e549;
let _e550 = (*q_4);
let _e552 = given.uTime;
let _e558 = (_e550 - vec2<f32>(0.26f, (1.86f + (0.04f * sin((_e552 * 0.05f))))));
let _e563 = given.uPad;
let _e565 = mcG;
param_83 = 3i;
let _e568 = mcBlot_f((&param_83));
let _e572 = mcWin;
param_84 = ((length((_e558 * vec2<f32>(1f, 0.95f))) - 0.3f) - ((0.03f * _e563) * _e565));
param_85 = (_e568 * (0.9f + (0.2f * _e532)));
param_86 = 0.004f;
param_87 = (1f - (0.5f * _e572));
mcLay_f((&param_84), (&param_85), (&param_86), (&param_87));
let _e578 = given.uHits;
param_88 = 4i;
let _e584 = mcBlot_f((&param_88));
param_89 = (abs(((length(_e558) - 0.34f) - (0.7f * (1f - _e578)))) - 0.02f);
param_90 = _e584;
param_91 = 0.006f;
param_92 = _e578;
mcLay_f((&param_89), (&param_90), (&param_91), (&param_92));
phi_6344_ = 0i;
loop {
let _e586 = phi_6344_;
if (_e586 < 4i) {
let _e588 = f32(_e586);
let _e589 = (*q_4)[0u];
let _e590 = (0.25f * _e588);
let _e594 = ((_e589 * (1.1f + _e590)) + (_e588 * 3.7f));
param_93 = vec2<f32>((_e594 * 1.6f), _e588);
let _e597 = noise_f((&param_93));
param_94 = vec2<f32>((_e594 * 4.3f), (_e588 + 9f));
let _e602 = noise_f((&param_94));
param_95 = vec2<f32>((_e594 * 11f), _e588);
let _e607 = noise_f((&param_95));
let _e617 = mcG;
let _e620 = (*q_4)[0u];
param_96 = clamp(((0.12f + _e590) + (0.1f * _e620)), 0f, 1f);
let _e624 = band_f((&param_96));
let _e631 = (*q_4)[1u];
let _e632 = (_e631 - (((1.36f - (0.37f * _e588)) + ((0.75f - (0.12f * _e588)) * ((((_e597 * 0.62f) + (_e602 * 0.24f)) + (_e607 * 0.08f)) - 0.45f))) + (((0.14f * _e617) * (_e624 - 0.3f)) * (1f - (0.15f * _e588)))));
param_97 = select(2i, 1i, (_e586 == 2i));
let _e647 = mcBlot_f((&param_97));
let _e648 = mcAut;
param_98 = _e632;
param_99 = mix(_e523, _e647, vec3(((0.25f + (0.15f * _e648)) - (0.08f * _e588))));
param_100 = 0.003f;
param_101 = clamp((((0.16f + (0.84f * exp((min(_e632, 0f) * (4.6f - _e588))))) * (0.5f + (0.16f * _e588))) * (0.75f + (0.35f * _e536))), 0f, 1f);
mcLay_f((&param_98), (&param_99), (&param_100), (&param_101));
param_102 = (abs(((_e632 + 0.06f) + (0.05f * _e532))) - 0.012f);
param_103 = _e523;
param_104 = 0.004f;
param_105 = (0.35f * step(0.45f, _e532));
mcLay_f((&param_102), (&param_103), (&param_104), (&param_105));
let _e663 = mcWin;
if (_e663 > 0f) {
let _e670 = mcWin;
param_106 = max(_e632, ((-0.16f - _e632) + (0.2f * _e536)));
let _e672 = (*paper_3);
param_107 = _e672;
param_108 = 0.004f;
param_109 = (_e670 * 0.9f);
mcLay_f((&param_106), (&param_107), (&param_108), (&param_109));
}
continue;
} else {
break;
}
continuing {
phi_6344_ = (_e586 + 1i);
}
}
let _e674 = (*q_4)[1u];
let _e676 = (*q_4)[0u];
let _e687 = (*q_4)[1u];
let _e691 = (*paper_3);
param_110 = 1i;
let _e692 = mcBlot_f((&param_110));
param_111 = ((_e687 - 0.16f) + (0.02f * _e536));
param_112 = mix(_e691, _e692, vec3((0.3f + (8f * (0.02f + (0.02f * smoothstep(0.55f, 0.9f, sin(((_e674 * 50f) + (2f * sin(((_e676 * 5f) + (_e552 * 0.3f)))))))))))));
param_113 = 0.01f;
param_114 = 0.7f;
mcLay_f((&param_111), (&param_112), (&param_113), (&param_114));
phi_6345_ = 0i;
loop {
let _e698 = phi_6345_;
if (_e698 < 3i) {
let _e700 = f32(_e698);
let _e701 = (*q_4);
b_1 = (_e701 - vec2<f32>(((-0.56f + (0.22f * _e700)) + (0.05f * sin(((_e552 * 0.11f) + _e700)))), ((1.72f + (((0.2f * _e700) * (2f - _e700)) * 0.6f)) + (0.03f * sin(((_e552 * 0.17f) + (2f * _e700)))))));
let _e723 = b_1[0u];
let _e724 = abs(_e723);
let _e726 = b_1[1u];
param_115 = max((abs(((_e726 - (0.5f * _e724)) + ((2.6f * _e724) * _e724))) - (0.018f * (1f - (_e724 * 7.692308f)))), (_e724 - 0.125f));
param_116 = _e523;
mcLay_ff((&param_115), (&param_116));
continue;
} else {
break;
}
continuing {
phi_6345_ = (_e698 + 1i);
}
}
let _e740 = (*q_4);
let _e741 = (_e740 * vec2<f32>(7f, 6f));
let _e742 = floor(_e741);
param_117 = (_e742 + vec2<f32>(3f, 3f));
let _e744 = hash22_f((&param_117));
gh = _e744;
param_118 = 3i;
let _e753 = mcBlot_f((&param_118));
let _e755 = given.uKeys;
let _e759 = gh[0u];
let _e762 = (*q_4)[1u];
param_119 = ((length((((_e741 - _e742) - vec2<f32>(0.5f, 0.5f)) - ((_e744 - vec2<f32>(0.5f, 0.5f)) * 0.5f))) - 0.13f) * 0.14f);
param_120 = _e753;
param_121 = 0f;
param_122 = ((clamp((_e755 * 1.5f), 0f, 1f) * step(0.7f, _e759)) * step(1.5f, _e762));
mcLay_f((&param_119), (&param_120), (&param_121), (&param_122));
let _e765 = (*paper_3);
let _e766 = mcC;
let _e767 = (*q_4)[0u];
return mix(_e765, _e766, vec3((1f - smoothstep(0.96f, 1.02f, (abs(_e767) + (0.04f * _e536))))));
}
fn mcDots_f(q_5: ptr<function, vec2<f32>>, paper_4: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: vec3<f32>;
var param_127: vec4<f32>;
var param_128: f32;
var param_129: f32;
var param_130: i32;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: vec3<f32>;
var param_141: f32;
var param_142: f32;
var param_143: i32;
var param_144: f32;
var param_145: vec3<f32>;
var phi_6353_: f32;
var phi_6354_: f32;
var phi_6355_: vec2<f32>;
var phi_6356_: vec3<f32>;
let _e496 = (*paper_4);
mcC = _e496;
let _e497 = (*q_5);
let _e498 = length(_e497);
let _e500 = (*q_5)[1u];
let _e502 = (*q_5)[0u];
let _e506 = (*q_5);
param_123 = (_e506 * 22f);
let _e508 = noise_f((&param_123));
let _e509 = (*paper_4);
param_124 = _e509;
let _e510 = mcPen_f((&param_124));
let _e511 = (*q_5);
param_125 = (vec2<f32>(0.5f, 0.5f) + (_e511 * 0.48f));
let _e514 = piece_f((&param_125));
let _e516 = mcC;
param_126 = _e516;
param_127 = (_e514 * vec4<f32>(1f, 1f, 1f, 0.6f));
let _e517 = mcWash_f((&param_126), (&param_127));
mcC = _e517;
let _e520 = clamp(floor((_e498 * 8f)), 0f, 7f);
let _e521 = (_e520 < 0.5f);
if _e521 {
phi_6353_ = 1f;
} else {
phi_6353_ = ((5f * _e520) + 1f);
}
let _e525 = phi_6353_;
let _e533 = given.uTravel;
let _e536 = given.uTime;
let _e543 = ((((atan2(_e500, (_e502 + 0.00001f)) * 0.15915494f) + (select(-1f, 1f, ((_e520 - (floor((_e520 / 2f)) * 2f)) < 0.5f)) * ((_e533 * 0.0045f) + (_e536 * 0.0025f)))) + (_e520 * 0.077f)) * _e525);
phi_6354_ = floor(_e543);
if _e521 {
phi_6354_ = 0f;
}
let _e546 = phi_6354_;
param_128 = ((_e546 - (floor((_e546 / _e525)) * _e525)) + (13f * _e520));
let _e553 = hash11_f((&param_128));
let _e556 = ((_e546 * 3f) + (_e520 * 5f));
let _e564 = given.uBands[i32((_e556 - (floor((_e556 / 16f)) * 16f)))];
let _e565 = mcG;
if _e521 {
let _e567 = (*q_5);
phi_6355_ = _e567;
} else {
let _e571 = (_e520 + 0.5f);
phi_6355_ = vec2<f32>((((((fract(_e543) - 0.5f) * 6.2831855f) * _e571) * 0.125f) / _e525), (_e498 - (_e571 * 0.125f)));
}
let _e579 = phi_6355_;
let _e592 = given.uHits;
param_129 = (((_e498 - 1f) + (_e592 * 1.1f)) * 8.333334f);
let _e598 = mcBell_f((&param_129));
let _e600 = ((((0.022f + (0.02f * step(0.5f, fract(((_e520 * 0.5f) + 0.25f))))) + (0.012f * _e553)) + (0.025f * clamp((_e564 * _e565), 0f, 1f))) + ((0.03f * _e592) * _e598));
let _e604 = (_e520 + (floor((_e553 * 1.6f)) * 2f));
if (_e553 > 0.72f) {
phi_6356_ = _e510;
} else {
param_130 = i32((_e604 - (floor((_e604 / 5f)) * 5f)));
let _e611 = mcBlot_f((&param_130));
phi_6356_ = (_e611 * (0.85f + (0.25f * _e508)));
}
let _e616 = phi_6356_;
let _e617 = length(_e579);
let _e618 = (_e617 - _e600);
param_131 = _e618;
param_132 = _e616;
param_133 = 0.002f;
param_134 = 1f;
mcLay_f((&param_131), (&param_132), (&param_133), (&param_134));
param_135 = (abs((_e618 - 0.009f)) - 0.0025f);
param_136 = _e510;
param_137 = 0.001f;
param_138 = (0.7f * step(0.55f, _e553));
mcLay_f((&param_135), (&param_136), (&param_137), (&param_138));
let _e628 = given.uKeys;
param_139 = (_e617 - (_e600 * 0.35f));
let _e634 = (*paper_4);
param_140 = _e634;
param_141 = 0.001f;
param_142 = (step(_e553, 0.3f) + ((clamp(_e628, 0f, 1f) * step(_e553, 0.5f)) * 0.6f));
mcLay_f((&param_139), (&param_140), (&param_141), (&param_142));
let _e635 = (*q_5);
let _e639 = given.uDrone;
let _e641 = mcG;
param_143 = 0i;
let _e644 = mcBlot_f((&param_143));
param_144 = ((length(_e635) - 0.06f) - ((0.05f * _e639) * _e641));
param_145 = _e644;
mcLay_ff((&param_144), (&param_145));
let _e645 = (*paper_4);
let _e646 = mcC;
return mix(_e645, _e646, vec3((1f - smoothstep(0.97f, 1f, _e498))));
}
fn mcInk_f(c_8: ptr<function, vec3<f32>>, k_1: ptr<function, i32>, m_1: ptr<function, f32>) -> vec3<f32> {
let _e474 = (*k_1);
let _e477 = given.uKind[_e474];
let _e478 = (_e477 + vec3<f32>(0.1f, 0.1f, 0.1f));
let _e479 = (*c_8);
let _e480 = (*c_8);
let _e488 = (*m_1);
return mix(_e479, ((_e478 * (dot(_e480, vec3<f32>(0.3f, 0.59f, 0.11f)) + 0.1f)) / vec3((dot(_e478, vec3<f32>(0.3f, 0.59f, 0.11f)) + 0.05f))), vec3(clamp(_e488, 0f, 1f)));
}
fn mcSq_f(x_2: ptr<function, f32>) -> f32 {
let _e472 = (*x_2);
let _e473 = (*x_2);
return (_e472 * _e473);
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e474 = (*b_2);
let _e475 = (*a_2);
let _e478 = (*k_2);
let _e481 = clamp((0.5f + ((0.5f * (_e474 - _e475)) / _e478)), 0f, 1f);
let _e482 = (*b_2);
let _e483 = (*a_2);
let _e485 = (*k_2);
return (mix(_e482, _e483, _e481) - ((_e485 * _e481) * (1f - _e481)));
}
fn mcTree_f(q_6: ptr<function, vec2<f32>>, paper_5: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec3<f32>;
var param_152: vec4<f32>;
var param_153: f32;
var param_154: vec3<f32>;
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
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: vec3<f32>;
var param_173: i32;
var param_174: f32;
var param_175: f32;
var param_176: vec3<f32>;
var param_177: f32;
var param_178: vec3<f32>;
var t: vec2<f32>;
var g: vec2<f32>;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: i32;
var param_187: f32;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: vec3<f32>;
var param_194: f32;
var param_195: f32;
var gh_1: vec2<f32>;
var param_196: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec3<f32>;
var param_202: f32;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: i32;
var param_206: f32;
var param_207: f32;
var param_208: vec3<f32>;
var param_209: f32;
var param_210: f32;
var b_3: vec2<f32>;
var param_211: f32;
var s_1: vec2<f32>;
var param_212: vec3<f32>;
var param_213: i32;
var param_214: f32;
var param_215: f32;
var param_216: vec3<f32>;
var param_217: f32;
var param_218: vec3<f32>;
var w: vec2<f32>;
var param_219: f32;
var param_220: vec3<f32>;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: vec3<f32>;
var param_228: i32;
var param_229: f32;
var param_230: f32;
var param_231: vec3<f32>;
var param_232: f32;
var param_233: f32;
var phi_6342_: i32;
let _e567 = (*paper_5);
mcC = _e567;
let _e569 = (*q_6)[0u];
let _e573 = (*q_6)[1u];
param_146 = vec2<f32>(((_e569 * 2.3f) + 4f), (_e573 * 30f));
let _e576 = noise_f((&param_146));
let _e577 = (*q_6);
param_147 = ((_e577 * vec2<f32>(3f, 5f)) + vec2<f32>(11f, 11f));
let _e580 = noise_f((&param_147));
let _e581 = (*q_6)[0u];
let _e585 = (*q_6)[1u];
param_148 = vec2<f32>((_e585 * 2.2f), 3f);
let _e588 = noise_f((&param_148));
let _e591 = (*q_6)[1u];
let _e593 = (*q_6)[0u];
param_149 = vec2<f32>((_e593 * 5f), 2f);
let _e596 = noise_f((&param_149));
let _e602 = (*q_6)[1u];
let _e603 = (_e580 - 0.5f);
let _e609 = mcWin;
let _e613 = mcAut;
let _e617 = (*q_6)[0u];
let _e620 = (*q_6)[1u];
param_150 = vec2<f32>((0.5f + (0.52f * _e617)), (1f - clamp(((_e620 - 0.5f) * 0.5263158f), 0f, 1f)));
let _e626 = piece_f((&param_150));
param_151 = mix(mix(mix(vec3<f32>(0.94f, 0.66f, 0.43f), vec3<f32>(0.22f, 0.47f, 0.64f), vec3(smoothstep(0.7f, 2.4f, (_e602 + (0.3f * _e603))))), vec3<f32>(0.63f, 0.66f, 0.7f), vec3((0.55f * _e609))), vec3<f32>(0.93f, 0.74f, 0.5f), vec3((0.45f * _e613)));
param_152 = _e626;
let _e627 = mcWash_f((&param_151), (&param_152));
param_153 = -0.3f;
param_154 = (_e627 * (0.93f + (0.12f * _e576)));
param_155 = 0f;
param_156 = 0.94f;
mcLay_f((&param_153), (&param_154), (&param_155), (&param_156));
let _e632 = given.uTravel;
let _e635 = given.uTime;
let _e639 = fract((((_e632 * 0.011f) + (_e635 * 0.004f)) + 0.3f));
let _e644 = (*q_6);
let _e648 = (_e644 - vec2<f32>((1.3f - (2.6f * _e639)), 2.03f));
param_157 = (length((_e648 * vec2<f32>(1f, 1.5f))) - 0.19f);
param_158 = (length(((_e648 - vec2<f32>(0.24f, -0.06f)) * vec2<f32>(1f, 1.7f))) - 0.15f);
param_159 = 0.08f;
let _e656 = smin_f((&param_157), (&param_158), (&param_159));
param_160 = _e656;
param_161 = (length(((_e648 + vec2<f32>(0.26f, 0.07f)) * vec2<f32>(1f, 1.9f))) - 0.15f);
param_162 = 0.08f;
let _e661 = smin_f((&param_160), (&param_161), (&param_162));
param_163 = (_e661 + (0.04f * _e603));
param_164 = vec3<f32>(0.97f, 0.94f, 0.89f);
param_165 = 0.004f;
param_166 = ((smoothstep(0f, 0.15f, _e639) * (1f - smoothstep(0.85f, 1f, _e639))) * 0.95f);
mcLay_f((&param_163), (&param_164), (&param_165), (&param_166));
let _e665 = (*q_6)[1u];
let _e667 = (*q_6)[0u];
param_167 = ((_e665 - 0.72f) - (0.1f * sin(((_e667 * 2.6f) + 2.2f))));
param_168 = vec3<f32>(0.5f, 0.58f, 0.62f);
param_169 = 0.004f;
param_170 = 0.9f;
mcLay_f((&param_167), (&param_168), (&param_169), (&param_170));
let _e674 = given.uDrone;
let _e676 = mcG;
let _e677 = ((0.26f * _e674) * _e676);
let _e680 = (*q_6)[0u];
param_171 = (_e680 - 0.14f);
let _e682 = mcSq_f((&param_171));
let _e687 = (0.34f + ((_e677 + 0.35999998f) * exp((_e682 * -2.1f))));
let _e688 = (*q_6)[1u];
let _e695 = mcWin;
let _e699 = mcAut;
let _e703 = (*q_6)[1u];
let _e706 = mcG;
param_172 = mix(mix(mix(vec3<f32>(0.72f, 0.6f, 0.25f), vec3<f32>(0.43f, 0.5f, 0.2f), vec3(smoothstep(-0.25f, 0f, ((_e688 - _e687) + (0.15f * _e580))))), vec3<f32>(0.9f, 0.91f, 0.92f), vec3((0.85f * _e695))), vec3<f32>(0.72f, 0.46f, 0.18f), vec3((0.6f * _e699)));
param_173 = 0i;
param_174 = ((0.3f * _e674) * _e706);
let _e708 = mcInk_f((&param_172), (&param_173), (&param_174));
let _e709 = (0.2f * _e576);
param_175 = (_e703 - _e687);
param_176 = (_e708 * (0.88f + _e709));
mcLay_ff((&param_175), (&param_176));
let _e712 = (*q_6)[1u];
let _e716 = (*q_6)[1u];
let _e718 = (*q_6)[0u];
let _e729 = given.uMic;
let _e735 = (*q_6)[1u];
let _e737 = (*q_6)[0u];
param_177 = ((_e735 - 0.335f) - (0.012f * sin(((_e737 * 7f) + 1f))));
param_178 = ((mix(vec3<f32>(0.1f, 0.28f, 0.44f), vec3<f32>(0.2f, 0.5f, 0.6f), vec3(smoothstep(0f, 0.35f, _e712))) + vec3(((0.2f * smoothstep(0.55f, 0.9f, sin(((_e716 * 60f) + (2f * sin(((_e718 * 5f) + (_e635 * 0.3f)))))))) * (0.15f + (0.6f * _e729))))) * (0.9f + _e709));
mcLay_ff((&param_177), (&param_178));
let _e745 = (*q_6);
let _e748 = (_e745 - vec2<f32>(0.14f, (_e677 + 0.67f)));
t = _e748;
let _e750 = given.uPad;
let _e752 = mcG;
let _e756 = t[0u];
let _e758 = t[1u];
let _e765 = t[1u];
let _e766 = max(_e765, 0f);
let _e772 = t[1u];
let _e774 = t[1u];
let _e780 = ((_e748 - vec2<f32>(0f, 0.66f)) / vec2((0.86f + ((0.2f * _e750) * _e752))));
g = _e780;
param_179 = (length((_e780 * vec2<f32>(1f, 1.1f))) - 0.44f);
param_180 = (length((_e780 - vec2<f32>(0.03f, 0.48f))) - 0.23f);
param_181 = 0.22f;
let _e787 = smin_f((&param_179), (&param_180), (&param_181));
let _e789 = given.uTexture;
let _e790 = mcG;
let _e792 = clamp((_e789 * _e790), 0f, 1f);
let _e793 = (*q_6);
let _e796 = (*q_6)[1u];
let _e802 = (*q_6)[0u];
param_182 = ((_e793 * 13f) + (vec2<f32>((0.4f * sin(((_e635 * 0.5f) + (_e796 * 5f)))), (0.3f * sin(((_e635 * 0.37f) + (_e802 * 6f))))) * (0.4f + (1.6f * _e792))));
let _e812 = noise_f((&param_182));
let _e813 = (_e812 - 0.5f);
let _e817 = (_e787 + (_e813 * (0.07f + (0.1f * _e792))));
let _e819 = g[0u];
let _e821 = mcS[0u];
let _e824 = g[1u];
let _e835 = mcAut;
param_183 = max(((abs((_e756 - (0.03f * sin((_e758 * 5f))))) - 0.045f) - (0.04f * exp((_e766 * -12f)))), max(-(_e772), (_e774 - 0.95f)));
param_184 = vec3<f32>(0.21f, 0.12f, 0.09f);
mcLay_ff((&param_183), (&param_184));
let _e840 = mcG;
param_185 = mix(mix(vec3<f32>(0.16f, 0.33f, 0.15f), vec3<f32>(0.5f, 0.58f, 0.16f), vec3(smoothstep(-0.25f, 0.4f, (((_e819 * _e821) + (0.7f * _e824)) + (0.5f * _e813))))), (vec3<f32>(0.72f, 0.24f, 0.1f) * (0.8f + (0.5f * _e812))), vec3((0.85f * _e835)));
param_186 = 1i;
param_187 = ((0.22f * _e750) * _e840);
let _e842 = mcInk_f((&param_185), (&param_186), (&param_187));
let _e843 = mcWin;
param_188 = _e817;
param_189 = _e842;
param_190 = 0f;
param_191 = (1f - (0.96f * _e843));
mcLay_f((&param_188), (&param_189), (&param_190), (&param_191));
let _e846 = t[1u];
let _e848 = t[0u];
let _e854 = ((((_e846 - 0.36f) - (0.75f * abs(_e848))) - (0.12f * _e813)) * 9.523809f);
let _e856 = clamp(floor(_e854), 0f, 7f);
let _e861 = t[0u];
let _e867 = given.uBands[((i32(_e856) * 2i) + select(0i, 1i, (_e861 > 0f)))];
let _e868 = mcG;
let _e869 = (_e867 * _e868);
let _e874 = mcWin;
let _e879 = (((0.12f + (0.3f * clamp((_e869 * 1.3f), 0f, 1f))) + (0.12f * _e874)) * (1f - (0.07f * _e856)));
let _e882 = t[0u];
let _e889 = t[0u];
let _e895 = given.uKind[2i];
let _e901 = mcWin;
param_192 = max(((abs(((_e854 - _e856) - 0.5f)) * 0.084f) - (0.017f * (1f - (abs(_e882) / max(_e879, 0.02f))))), (abs(_e889) - _e879));
param_193 = mix(vec3<f32>(0.21f, 0.12f, 0.09f), (_e895 * 0.5f), vec3((0.35f * clamp(_e869, 0f, 1f))));
param_194 = 0f;
param_195 = ((0.55f + (0.3f * _e901)) * step(abs((_e854 - 4f)), 4f));
mcLay_f((&param_192), (&param_193), (&param_194), (&param_195));
let _e908 = (_e748 * vec2<f32>(5f, 4.6f));
let _e909 = floor(_e908);
param_196 = (_e909 + vec2<f32>(5.3f, 5.3f));
let _e913 = hash22_f((&param_196));
gh_1 = _e913;
let _e916 = (((_e908 - _e909) - vec2<f32>(0.5f, 0.5f)) - ((_e913 - vec2<f32>(0.5f, 0.5f)) * 0.4f));
param_197 = (length(_e916) - 0.15f);
param_198 = (length((_e916 - vec2<f32>(0f, 0.19f))) - 0.07f);
param_199 = 0.1f;
let _e922 = smin_f((&param_197), (&param_198), (&param_199));
let _e925 = gh_1[0u];
let _e927 = -(_e817);
let _e930 = mcAut;
let _e934 = mcWin;
param_200 = (_e922 * 0.2f);
param_201 = mix(vec3<f32>(0.95f, 0.73f, 0.2f), vec3<f32>(0.85f, 0.3f, 0.12f), vec3((0.6f * _e930)));
param_202 = 0f;
param_203 = ((step(0.3f, _e925) * smoothstep(0.03f, 0.12f, _e927)) * (1f - _e934));
mcLay_f((&param_200), (&param_201), (&param_202), (&param_203));
param_204 = vec3<f32>(0.8f, 0.16f, 0.12f);
param_205 = 3i;
param_206 = 0.3f;
let _e941 = mcInk_f((&param_204), (&param_205), (&param_206));
let _e943 = given.uKeys;
param_207 = ((length((_e916 + vec2<f32>(0.3f, 0.26f))) * 0.2f) - 0.03f);
param_208 = _e941;
param_209 = 0f;
param_210 = (clamp((_e943 * 1.5f), 0f, 1f) * smoothstep(0f, 0.06f, _e927));
mcLay_f((&param_207), (&param_208), (&param_209), (&param_210));
let _e948 = (*q_6);
let _e954 = given.uPhrase;
let _e956 = mcG;
let _e960 = (_e948 - vec2<f32>(((-0.44f + (0.1f * sin((_e635 * 0.043f)))) + ((0.22f * _e954) * _e956)), 0.2f));
b_3 = _e960;
let _e962 = b_3[0u];
let _e966 = b_3[1u];
param_211 = min((_e966 - 0.02f), 0f);
let _e969 = mcSq_f((&param_211));
let _e972 = b_3[1u];
let _e975 = b_3[0u];
let _e977 = b_3[0u];
s_1 = (_e960 - vec2<f32>(0f, 0.07f));
let _e983 = s_1[1u];
let _e985 = s_1[1u];
let _e988 = s_1[0u];
let _e991 = s_1[0u];
let _e997 = mcG;
param_212 = vec3<f32>(0.95f, 0.9f, 0.78f);
param_213 = 3i;
param_214 = ((0.6f * _e954) * _e997);
let _e999 = mcInk_f((&param_212), (&param_213), (&param_214));
param_215 = (max(-(_e983), ((_e985 - 0.36f) + (select(-1.5f, 2.2f, (_e988 > 0f)) * _e991))) * 0.5f);
param_216 = _e999;
mcLay_ff((&param_215), (&param_216));
param_217 = max(((abs(_e962) - 0.2f) + (12f * _e969)), ((abs(_e972) - 0.042f) - ((0.5f * _e975) * _e977)));
param_218 = vec3<f32>(0.62f, 0.17f, 0.1f);
mcLay_ff((&param_217), (&param_218));
phi_6342_ = 0i;
loop {
let _e1001 = phi_6342_;
if (_e1001 < 2i) {
let _e1003 = f32(_e1001);
let _e1004 = (*q_6);
w = (_e1004 - vec2<f32>(((-0.5f + (0.2f * _e1003)) + (0.05f * sin(((_e635 * 0.11f) + _e1003)))), ((1.5f + (0.22f * _e1003)) + (0.03f * sin(((_e635 * 0.17f) + (2f * _e1003)))))));
let _e1023 = w[0u];
let _e1024 = abs(_e1023);
let _e1026 = w[1u];
param_219 = max((abs(((_e1026 - (0.5f * _e1024)) + ((2.6f * _e1024) * _e1024))) - (0.018f * (1f - (_e1024 * 7.692308f)))), (_e1024 - 0.125f));
param_220 = vec3<f32>(0.14f, 0.13f, 0.17f);
mcLay_ff((&param_219), (&param_220));
continue;
} else {
break;
}
continuing {
phi_6342_ = (_e1001 + 1i);
}
}
let _e1043 = given.uHits;
let _e1047 = mix(0.16f, (_e677 + 1.3000001f), (_e1043 * (0.6f + (0.4f * _e1043))));
let _e1048 = (*q_6);
let _e1049 = (_e1048 - vec2<f32>(-0.2f, 0f));
let _e1050 = vec2<f32>(0f, _e1047);
param_221 = _e1049;
param_222 = _e1050;
param_223 = vec2<f32>(0f, (_e677 + 1.45f));
let _e1052 = mcLine_f((&param_221), (&param_222), (&param_223));
param_224 = (length((_e1049 - _e1050)) - 0.11f);
param_225 = (length((_e1049 - vec2<f32>(0f, (_e1047 + 0.13f)))) - 0.055f);
param_226 = 0.06f;
let _e1062 = smin_f((&param_224), (&param_225), (&param_226));
param_227 = vec3<f32>(0.98f, 0.78f, 0.16f);
param_228 = 4i;
param_229 = 0.45f;
let _e1064 = mcInk_f((&param_227), (&param_228), (&param_229));
param_230 = min((_e1052 - 0.04f), _e1062);
param_231 = _e1064;
param_232 = 0f;
param_233 = _e1043;
mcLay_f((&param_230), (&param_231), (&param_232), (&param_233));
let _e1065 = (*paper_5);
let _e1066 = mcC;
return mix(_e1065, _e1066, vec3((1f - smoothstep(-0.012f, 0.012f, max(((abs((_e581 + 0.02f)) - 0.88f) - (0.05f * _e588)), ((_e591 - 2.95f) + (0.16f * _e596)))))));
}
fn kindColour_f(k_3: ptr<function, f32>) -> vec3<f32> {
let _e472 = (*k_3);
(*k_3) = clamp(_e472, 0f, 4f);
let _e474 = (*k_3);
let _e476 = i32(floor(_e474));
let _e479 = given.uKind[_e476];
let _e484 = given.uKind[min((_e476 + 1i), 4i)];
let _e485 = (*k_3);
return mix(_e479, _e484, vec3(fract(_e485)));
}
fn mcPond_f(q_7: ptr<function, vec2<f32>>, paper_6: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: vec3<f32>;
var param_238: vec4<f32>;
var param_239: vec3<f32>;
var param_240: i32;
var param_241: f32;
var param_242: f32;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: i32;
var param_248: f32;
var param_249: f32;
var param_250: vec3<f32>;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var param_256: vec3<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: vec3<f32>;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec3<f32>;
var param_265: i32;
var param_266: f32;
var param_267: f32;
var param_268: vec3<f32>;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec3<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: vec3<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec3<f32>;
var param_284: f32;
var param_285: f32;
var sc: vec2<f32>;
var param_286: f32;
var param_287: vec3<f32>;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: vec3<f32>;
var param_292: vec3<f32>;
var param_293: i32;
var param_294: f32;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: vec3<f32>;
var param_298: f32;
var param_299: f32;
var param_300: vec3<f32>;
var param_301: i32;
var param_302: f32;
var param_303: f32;
var param_304: vec3<f32>;
var param_305: f32;
var param_306: f32;
var phi_6343_: vec3<f32>;
let _e547 = (*paper_6);
mcC = _e547;
let _e548 = (*q_7);
let _e549 = length(_e548);
let _e551 = (*q_7)[1u];
let _e553 = (*q_7)[0u];
let _e555 = atan2(_e551, (_e553 + 0.00001f));
let _e556 = (*q_7);
param_234 = (vec2<f32>((_e549 * 26f), 3f) + ((_e556 / vec2(max(_e549, 0.001f))) * 2.2f));
let _e564 = noise_f((&param_234));
let _e565 = (*q_7);
param_235 = ((_e565 * 4f) + vec2<f32>(11f, 11f));
let _e568 = noise_f((&param_235));
let _e575 = mcWin;
let _e579 = mcAut;
let _e583 = (*q_7);
param_236 = (vec2<f32>(0.5f, 0.5f) + (_e583 * 0.48f));
let _e586 = piece_f((&param_236));
param_237 = mix(mix(mix(vec3<f32>(0.62f, 0.74f, 0.66f), vec3<f32>(0.9f, 0.88f, 0.76f), vec3(smoothstep(0.25f, 0.95f, (_e549 + (0.25f * (_e568 - 0.5f)))))), vec3<f32>(0.55f, 0.66f, 0.78f), vec3((0.6f * _e575))), vec3<f32>(0.85f, 0.68f, 0.4f), vec3((0.55f * _e579)));
param_238 = _e586;
let _e587 = mcWash_f((&param_237), (&param_238));
let _e589 = given.uPad;
let _e591 = mcG;
param_239 = _e587;
param_240 = 1i;
param_241 = ((0.3f * _e589) * _e591);
let _e593 = mcInk_f((&param_239), (&param_240), (&param_241));
param_242 = ((_e549 - 0.97f) + (0.05f * _e568));
param_243 = (_e593 * (0.92f + (0.13f * _e564)));
param_244 = 0f;
param_245 = 0.95f;
mcLay_f((&param_242), (&param_243), (&param_244), (&param_245));
let _e600 = (*q_7);
let _e605 = given.uDrone;
let _e607 = mcG;
param_246 = vec3<f32>(0.1f, 0.3f, 0.32f);
param_247 = 0i;
param_248 = 0.35f;
let _e612 = mcInk_f((&param_246), (&param_247), (&param_248));
param_249 = (((length((_e600 - vec2<f32>(-0.12f, 0.1f))) - 0.36f) - ((0.2f * _e605) * _e607)) + (0.06f * _e568));
param_250 = _e612;
param_251 = 0.02f;
param_252 = 0.72f;
mcLay_f((&param_249), (&param_250), (&param_251), (&param_252));
let _e615 = (((_e555 * 0.15915494f) + 0.5f) * 16f);
let _e617 = min(floor(_e615), 15f);
param_253 = (_e617 + 3f);
let _e621 = hash11_f((&param_253));
let _e625 = given.uBands[i32(_e617)];
let _e626 = mcG;
let _e631 = (0.25f * clamp((_e625 * _e626), 0f, 1f));
let _e632 = ((0.17f + (0.3f * _e621)) + _e631);
let _e634 = ((0.99f - _e549) / _e632);
if ((_e617 - (floor((_e617 / 3f)) * 3f)) < 0.5f) {
let _e653 = mcAut;
let _e654 = mcWin;
phi_6343_ = mix(vec3<f32>(0.1f, 0.09f, 0.11f), vec3<f32>(0.13f, 0.18f, 0.33f), vec3((_e653 + _e654)));
} else {
let _e658 = mcAut;
let _e661 = mcWin;
phi_6343_ = mix(mix(vec3<f32>(0.72f, 0.13f, 0.09f), vec3<f32>(0.8f, 0.52f, 0.12f), vec3(_e658)), vec3<f32>(0.35f, 0.5f, 0.7f), vec3(_e661));
}
let _e665 = phi_6343_;
let _e666 = abs((((_e615 - _e617) - 0.5f) - (((_e621 - 0.5f) * 0.5f) * _e634)));
param_254 = (_e617 * 0.25f);
let _e674 = kindColour_f((&param_254));
let _e681 = step(0.16f, _e621);
param_255 = max((((_e666 - ((0.4f * sin((3.1415927f * clamp((0.2f + (0.8f * _e634)), 0f, 1f)))) * (1f - (0.35f * _e634)))) * 0.3f) * _e549), ((_e634 - 1f) * _e632));
param_256 = (mix(_e665, (_e674 * 0.8f), vec3(_e631)) * (0.85f + (0.25f * _e564)));
param_257 = 0f;
param_258 = _e681;
mcLay_f((&param_255), (&param_256), (&param_257), (&param_258));
param_259 = (((_e666 * 0.3f) * _e549) - 0.004f);
param_260 = ((_e665 * 1.5f) + vec3<f32>(0.12f, 0.12f, 0.12f));
param_261 = 0.002f;
param_262 = ((0.7f * _e681) * step(_e634, 0.8f));
mcLay_f((&param_259), (&param_260), (&param_261), (&param_262));
let _e691 = given.uTravel;
let _e694 = given.uTime;
let _e698 = ((_e555 - ((_e691 * 0.035f) + (_e694 * 0.02f))) + 3.1415927f);
let _e703 = ((_e698 - (floor((_e698 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
let _e704 = (_e703 * 0.625f);
let _e706 = given.uPhrase;
let _e715 = (_e549 - (0.5f + ((0.085f + (0.03f * _e706)) * sin(((_e703 * 2.25f) - (_e694 * 0.5f))))));
let _e727 = clamp(((-0.62f - _e704) * 2.2222223f), 0f, 1f);
let _e728 = abs(_e715);
let _e736 = (_e703 * -0.625f);
let _e743 = (_e728 - (((0.175f * sqrt(clamp((1f - _e704), 0f, 1f))) * smoothstep(-1.15f, 0.5f, _e704)) + (0.018f * step(_e704, 0.6f))));
let _e749 = min(max(_e743, (max((_e704 - 0.95f), (_e736 - 0.8f)) * 0.5f)), max(((_e728 - 0.02f) - ((0.15f * _e727) * (1f - (0.3f * _e727)))), (max((_e704 + 0.66f), ((_e736 - 0.9f) - (1.3f * _e728))) * 0.6f)));
param_263 = ((_e704 - 0.3f) * 8.333334f);
let _e752 = mcBell_f((&param_263));
let _e760 = given.uTexture;
let _e761 = mcG;
let _e765 = mcG;
param_264 = vec3<f32>(0.86f, 0.22f, 0.08f);
param_265 = 3i;
param_266 = ((0.18f * _e706) * _e765);
let _e767 = mcInk_f((&param_264), (&param_265), (&param_266));
param_267 = (_e749 - 0.02f);
param_268 = vec3<f32>(0.1f, 0.25f, 0.27f);
param_269 = 0.03f;
param_270 = 0.4f;
mcLay_f((&param_267), (&param_268), (&param_269), (&param_270));
param_271 = max((_e743 - (0.11f * _e752)), (abs((_e704 - 0.2f)) - 0.35f));
param_272 = ((_e767 * 1.05f) + vec3<f32>(0.06f, 0.1f, 0.08f));
param_273 = 0f;
param_274 = 0.9f;
mcLay_f((&param_271), (&param_272), (&param_273), (&param_274));
param_275 = _e749;
param_276 = vec3<f32>(0.96f, 0.93f, 0.86f);
mcLay_ff((&param_275), (&param_276));
param_277 = vec2<f32>(((_e703 * 2.125f) + 2f), ((_e715 * 6f) + 3f));
let _e776 = noise_f((&param_277));
param_278 = max(_e749, (0.12f * (0.42f - _e776)));
param_279 = _e767;
param_280 = 0.002f;
param_281 = 1f;
mcLay_f((&param_278), (&param_279), (&param_280), (&param_281));
param_282 = max(_e749, (0.14f * (_e776 - 0.31f)));
param_283 = vec3<f32>(0.1f, 0.09f, 0.1f);
param_284 = 0.002f;
param_285 = 1f;
mcLay_f((&param_282), (&param_283), (&param_284), (&param_285));
sc = vec2<f32>((_e703 * 8.125f), (_e715 * 24f));
let _e787 = sc[1u];
let _e788 = floor(_e787);
let _e795 = sc[0u];
sc[0u] = (_e795 + (0.5f * (_e788 - (floor((_e788 / 2f)) * 2f))));
let _e797 = sc;
let _e799 = (fract(_e797) - vec2<f32>(0.2f, 0.5f));
sc = _e799;
param_286 = max(((abs((length(_e799) - 0.5f)) * 0.03f) - 0.0022f), (_e749 + 0.012f));
param_287 = vec3<f32>(0.3f, 0.08f, 0.05f);
param_288 = 0.001f;
param_289 = (0.12f + (0.4f * clamp((_e760 * _e761), 0f, 1f)));
mcLay_f((&param_286), (&param_287), (&param_288), (&param_289));
param_290 = (length(vec2<f32>(((_e704 - 0.82f) * 0.6f), (_e728 - 0.045f))) - 0.016f);
param_291 = vec3<f32>(0.06f, 0.06f, 0.06f);
mcLay_ff((&param_290), (&param_291));
let _e815 = (*q_7);
param_292 = vec3<f32>(0.95f, 0.75f, 0.25f);
param_293 = 3i;
param_294 = 0.3f;
let _e822 = mcInk_f((&param_292), (&param_293), (&param_294));
let _e824 = given.uKeys;
let _e827 = (*q_7);
param_295 = floor((_e827 * 5f));
let _e830 = hash21_f((&param_295));
param_296 = ((length((fract((_e815 * 5f)) - vec2<f32>(0.5f, 0.5f))) * 0.2f) - 0.028f);
param_297 = _e822;
param_298 = 0f;
param_299 = ((clamp((_e824 * 1.5f), 0f, 1f) * step(0.6f, _e830)) * step(_e549, 0.85f));
mcLay_f((&param_296), (&param_297), (&param_298), (&param_299));
let _e835 = (*q_7);
let _e840 = given.uHits;
param_300 = vec3<f32>(0.98f, 0.85f, 0.4f);
param_301 = 4i;
param_302 = 0.5f;
let _e846 = mcInk_f((&param_300), (&param_301), (&param_302));
param_303 = (abs(((length((_e835 - vec2<f32>(0.25f, -0.3f))) - 0.07f) - (0.5f * (1f - _e840)))) - 0.025f);
param_304 = _e846;
param_305 = 0.004f;
param_306 = _e840;
mcLay_f((&param_303), (&param_304), (&param_305), (&param_306));
let _e847 = (*paper_6);
let _e848 = mcC;
return mix(_e847, _e848, vec3((1f - smoothstep(0.93f, 1f, _e549))));
}
fn mcPaint_f(q_8: ptr<function, vec2<f32>>, sheet: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_307: vec2<f32>;
var param_308: vec3<f32>;
var param_309: vec2<f32>;
var param_310: vec3<f32>;
var param_311: vec2<f32>;
var param_312: vec2<f32>;
var param_313: vec3<f32>;
var param_314: vec2<f32>;
var param_315: vec3<f32>;
var param_316: vec2<f32>;
var param_317: vec3<f32>;
var param_318: vec2<f32>;
var param_319: vec3<f32>;
var param_320: vec2<f32>;
var param_321: vec3<f32>;
var param_322: vec2<f32>;
var param_323: vec3<f32>;
var phi_6367_: vec3<f32>;
var phi_6358_: vec3<f32>;
var phi_6364_: vec3<f32>;
var phi_6360_: vec3<f32>;
var phi_6359_: vec3<f32>;
var phi_6361_: vec3<f32>;
var phi_6366_: vec3<f32>;
let _e492 = given.uOwn[6i];
if (_e492 == 0f) {
let _e494 = mcB;
if _e494 {
let _e495 = (*q_8);
param_307 = _e495;
let _e496 = (*sheet);
param_308 = _e496;
let _e497 = mcPond_f((&param_307), (&param_308));
phi_6367_ = _e497;
} else {
let _e498 = (*q_8);
param_309 = _e498;
let _e499 = (*sheet);
param_310 = _e499;
let _e500 = mcTree_f((&param_309), (&param_310));
phi_6367_ = _e500;
}
let _e502 = phi_6367_;
return _e502;
}
let _e503 = abs(_e492);
let _e507 = (*q_8)[0u];
let _e509 = (*q_8);
param_311 = (_e509 * 5f);
let _e511 = noise_f((&param_311));
let _e516 = (*sheet);
let _e517 = (_e503 < 0.98f);
phi_6364_ = _e516;
if _e517 {
let _e518 = mcB;
if _e518 {
let _e519 = (*q_8);
param_312 = _e519;
let _e520 = (*sheet);
param_313 = _e520;
let _e521 = mcPond_f((&param_312), (&param_313));
phi_6358_ = _e521;
} else {
let _e522 = (*q_8);
param_314 = _e522;
let _e523 = (*sheet);
param_315 = _e523;
let _e524 = mcTree_f((&param_314), (&param_315));
phi_6358_ = _e524;
}
let _e526 = phi_6358_;
phi_6364_ = _e526;
}
let _e528 = phi_6364_;
if (_e492 < 0f) {
let _e530 = mcB;
if _e530 {
let _e531 = (*q_8);
param_316 = _e531;
let _e532 = (*sheet);
param_317 = _e532;
let _e533 = mcDots_f((&param_316), (&param_317));
phi_6360_ = _e533;
} else {
let _e534 = (*q_8);
param_318 = _e534;
let _e535 = (*sheet);
param_319 = _e535;
let _e536 = mcPeaks_f((&param_318), (&param_319));
phi_6360_ = _e536;
}
let _e538 = phi_6360_;
phi_6361_ = _e538;
} else {
let _e539 = mcB;
if _e539 {
let _e540 = (*q_8);
param_320 = _e540;
let _e541 = (*sheet);
param_321 = _e541;
let _e542 = mcDahlia_f((&param_320), (&param_321));
phi_6359_ = _e542;
} else {
let _e543 = (*q_8);
param_322 = _e543;
let _e544 = (*sheet);
param_323 = _e544;
let _e545 = mcBloom_f((&param_322), (&param_323));
phi_6359_ = _e545;
}
let _e547 = phi_6359_;
phi_6361_ = _e547;
}
let _e549 = phi_6361_;
if _e517 {
phi_6366_ = mix(_e528, _e549, vec3(smoothstep(-0.015f, 0.015f, ((((_e503 * 2.5f) - 1.25f) - _e507) - (0.1f * (_e511 - 0.5f))))));
} else {
phi_6366_ = _e549;
}
let _e553 = phi_6366_;
return _e553;
}
fn mcUnroll_f(P_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var e: vec2<f32>;
var phi_6373_: f32;
var phi_6371_: f32;
var phi_6370_: f32;
var phi_6368_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var phi_6372_: f32;
var local_15: f32;
var local_16: f32;
let _e473 = (*P_2);
let _e474 = length(_e473);
let _e475 = mcB;
if _e475 {
let _e476 = mcT;
let _e477 = mcT;
let _e480 = sqrt((1f + (_e476 * _e477)));
let _e481 = mcT;
let _e485 = mcE;
let _e486 = mcT;
let _e488 = ((_e485 - _e486) / _e480);
let _e489 = mcT;
let _e493 = mcE;
e = (vec2<f32>(0f, _e493) - ((vec2<f32>(_e481, 1f) / vec2(_e480)) * (2f * _e488)));
let _e500 = (_e488 / max((_e488 + ((_e489 * (_e474 - 1f)) / _e480)), 0.001f));
let _e502 = e[0u];
let _e503 = e[0u];
let _e508 = e[1u];
let _e511 = mcE;
let _e513 = mcE;
let _e517 = (*P_2);
if (_e474 < 1f) {
phi_6373_ = 1.2f;
} else {
phi_6373_ = max((((_e502 + (_e500 * (_e474 - _e503))) * _e511) / max((_e513 - (_e508 * (1f - _e500))), 0.1f)), 0f);
}
let _e524 = phi_6373_;
return ((_e517 / vec2(max(_e474, 0.001f))) * _e524);
}
let _e526 = max(_e474, 1f);
let _e528 = (*P_2)[0u];
let _e530 = (*P_2)[1u];
let _e533 = atan2(_e528, (0.00001f - _e530));
phi_6371_ = 0f;
phi_6370_ = (_e533 * (0.5f + (0.5f / _e526)));
phi_6368_ = 0i;
loop {
let _e538 = phi_6371_;
let _e540 = phi_6370_;
let _e542 = phi_6368_;
local_7 = _e540;
local_8 = _e538;
local_9 = _e540;
local_10 = _e538;
local_11 = _e540;
local_12 = _e540;
local_13 = _e540;
local_14 = _e540;
if (_e542 < 5i) {
let _e544 = cos(_e540);
let _e546 = mcD;
let _e548 = atan2(sin(_e540), (_e546 - _e544));
let _e549 = mcD;
let _e552 = mcD;
let _e553 = mcD;
let _e556 = mcD;
let _e560 = (((_e549 * _e544) - 1f) / (((_e552 * _e553) + 1f) - ((2f * _e556) * _e544)));
let _e563 = (((2f * _e540) + _e548) - _e533);
let _e568 = (_e540 + _e548);
local_15 = _e548;
local_16 = clamp((_e540 - clamp((((_e526 * sin(_e563)) - sin(_e568)) / max((((_e526 * cos(_e563)) * (2f + _e560)) - (cos(_e568) * (1f + _e560))), 0.3f)), -0.4f, 0.4f)), -1.7f, 1.7f);
continue;
} else {
break;
}
continuing {
let _e637 = local_15;
phi_6371_ = _e637;
let _e640 = local_16;
phi_6370_ = _e640;
phi_6368_ = (_e542 + 1i);
}
}
let _e584 = local_7;
let _e587 = local_8;
let _e593 = local_9;
let _e595 = local_10;
let _e599 = max(((_e526 * cos((((2f * _e584) + _e587) - _e533))) - cos((_e593 + _e595))), 0f);
let _e600 = mcD;
let _e601 = mcD;
let _e604 = mcD;
let _e607 = local_11;
let _e613 = local_12;
if (abs(_e613) > 1.45f) {
let _e617 = local_13;
phi_6372_ = (sign(_e617) * 1.3f);
} else {
let _e621 = local_14;
phi_6372_ = sin(_e621);
}
let _e624 = phi_6372_;
let _e625 = mcE;
let _e631 = mcH;
return vec2<f32>(_e624, (((((0.95f * _e625) * _e599) / (sqrt((((_e600 * _e601) + 1f) - ((2f * _e604) * cos(_e607)))) + _e599)) * 2.75f) / _e631));
}
fn mcTable_f(P_3: ptr<function, vec2<f32>>, metal: ptr<function, f32>) -> vec3<f32> {
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var param_328: vec2<f32>;
var param_329: vec2<f32>;
var param_330: vec2<f32>;
var param_331: vec3<f32>;
var param_332: vec2<f32>;
var param_333: vec2<f32>;
var param_334: vec2<f32>;
var param_335: vec2<f32>;
var param_336: vec2<f32>;
var param_337: vec2<f32>;
var param_338: vec2<f32>;
var dir: vec2<f32>;
var param_339: vec2<f32>;
var param_340: vec2<f32>;
var param_341: vec2<f32>;
var param_342: f32;
var param_343: vec2<f32>;
var param_344: vec2<f32>;
var param_345: f32;
var phi_6377_: f32;
var phi_4296_: bool;
var phi_6378_: f32;
var phi_6379_: vec3<f32>;
var phi_6381_: f32;
var phi_6383_: f32;
var phi_6384_: vec3<f32>;
var phi_6387_: vec3<f32>;
let _e496 = (*P_3);
let _e497 = length(_e496);
let _e498 = (*P_3);
param_324 = (_e498 * 7f);
let _e500 = noise_f((&param_324));
let _e501 = (*P_3);
param_325 = (_e501 * 41f);
let _e503 = noise_f((&param_325));
let _e505 = (*P_3);
param_326 = ((_e505.yx * 67f) + vec2<f32>(5f, 5f));
let _e509 = noise_f((&param_326));
let _e511 = (_e503 + _e509);
let _e514 = (*P_3)[1u];
let _e515 = mcB;
let _e519 = (*P_3)[0u];
let _e521 = mcB;
let _e525 = (*P_3);
param_327 = (_e525 * 3f);
let _e527 = noise_f((&param_327));
let _e529 = (((_e514 - select(2.5f, 2.45f, _e515)) - ((0.16f * _e519) * select(1f, -1f, _e521))) - (0.02f * _e527));
let _e530 = mcB;
phi_6377_ = _e529;
if _e530 {
let _e531 = (*P_3)[0u];
let _e534 = (*P_3)[1u];
phi_6377_ = max(_e529, ((-2.75f - _e531) - (0.1f * _e534)));
}
let _e539 = phi_6377_;
let _e540 = mcB;
phi_4296_ = _e540;
if _e540 {
let _e543 = given.uOwn[7i];
phi_4296_ = (_e543 == 0f);
}
let _e546 = phi_4296_;
phi_6378_ = _e539;
if _e546 {
let _e547 = (*metal);
phi_6378_ = (_e539 - (60f * _e547));
}
let _e551 = phi_6378_;
let _e552 = fwidth(_e551);
let _e553 = min(_e552, 0.2f);
let _e558 = mcDark;
let _e563 = given.uOwn[1i];
let _e564 = max(_e563, 0f);
let _e569 = (mix(mix(vec3<f32>(0.94f, 0.915f, 0.86f), vec3<f32>(0.13f, 0.15f, 0.2f), vec3(_e558)), vec3<f32>(0.72f, 0.52f, 0.34f), vec3(_e564)) * (0.97f + (_e511 * 0.035f)));
let _e570 = (*P_3);
let _e571 = (*P_3);
param_328 = ((_e571.yx * 7f) + vec2<f32>(3f, 3f));
let _e575 = noise_f((&param_328));
param_329 = (_e570 + ((vec2<f32>(_e500, _e575) - vec2<f32>(0.5f, 0.5f)) * 0.014f));
let _e580 = mcUnroll_f((&param_329));
param_330 = _e580;
param_331 = _e569;
let _e581 = mcPaint_f((&param_330), (&param_331));
let _e582 = mcT;
let _e584 = mcT;
let _e586 = mcT;
let _e587 = mcT;
let _e596 = given.uOwn[4i];
let _e598 = max(-(_e596), 0f);
let _e601 = (*P_3);
param_332 = (_e601 * 1.7f);
let _e603 = noise_f((&param_332));
let _e606 = (*P_3);
param_333 = (_e606 * 9f);
let _e608 = noise_f((&param_333));
let _e611 = mcB;
phi_6379_ = _e581;
if _e611 {
let _e614 = (*metal);
phi_6379_ = mix(_e581, _e569, vec3((smoothstep(-0.02f, 0.02f, (_e497 - (((((((0.5f * _e582) * _e584) / max((0.25f * ((_e586 * _e587) - 1f)), 0.1f)) + 0.34f) + (0.3f * _e598)) + (0.12f * _e603)) + (0.05f * _e608)))) * (1f - _e614))));
}
let _e620 = phi_6379_;
let _e624 = mcDark;
let _e633 = (*metal);
let _e639 = (*P_3);
let _e641 = (*P_3);
param_334 = (_e641 * 0.5f);
let _e643 = noise_f((&param_334));
let _e646 = ((_e639 * vec2<f32>(0.55f, 5f)) + vec2((3f * _e643)));
param_335 = _e646;
let _e647 = noise_f((&param_335));
param_336 = (_e646 * vec2<f32>(2f, 5f));
let _e650 = noise_f((&param_336));
param_337 = _e646;
let _e655 = noise_f((&param_337));
let _e659 = mcDark;
param_338 = _e646;
let _e663 = noise_f((&param_338));
let _e670 = max(_e551, 0f);
let _e679 = mcB;
let _e681 = select(vec2<f32>(-4.6f, 1.2f), vec2<f32>(2.2f, -1.7f), vec2(_e679));
let _e682 = mcB;
let _e684 = select(vec2<f32>(-2.5f, 2.9f), vec2<f32>(3.6f, 0.5f), vec2(_e682));
let _e685 = (_e684 - _e681);
let _e686 = normalize(_e685);
dir = _e686;
let _e687 = (*P_3);
let _e690 = dir[1u];
let _e693 = dir[0u];
let _e695 = dot((_e687 - _e681), vec2<f32>(-(_e690), _e693));
let _e696 = (*P_3);
let _e700 = (dot((_e696 - _e681), _e686) / length(_e685));
let _e707 = (mix(0.035f, 0.075f, clamp((_e700 * 1.3f), 0f, 1f)) * (1f - (0.95f * smoothstep(0.85f, 1f, _e700))));
let _e708 = (*P_3);
let _e709 = mcS;
param_339 = (_e708 + (_e709 * 0.14f));
param_340 = _e681;
param_341 = _e684;
let _e712 = mcLine_f((&param_339), (&param_340), (&param_341));
let _e717 = mcB;
if _e717 {
let _e718 = (*metal);
phi_6381_ = (1f - _e718);
} else {
phi_6381_ = 1f;
}
let _e721 = phi_6381_;
let _e734 = mcB;
if _e734 {
let _e735 = (*metal);
phi_6383_ = (1f - _e735);
} else {
phi_6383_ = 1f;
}
let _e738 = phi_6383_;
if (_e700 < 0.62f) {
phi_6384_ = vec3<f32>(0.3f, 0.1f, 0.07f);
} else {
phi_6384_ = select(vec3<f32>(0.16f, 0.13f, 0.12f), vec3<f32>(0.76f, 0.72f, 0.6f), vec3((_e700 < 0.8f)));
}
let _e745 = phi_6384_;
param_342 = ((_e695 - (_e707 * 0.3f)) * 40f);
let _e749 = mcBell_f((&param_342));
let _e755 = (*P_3);
param_343 = _e755;
let _e756 = mcShade_f((&param_343));
let _e759 = given.uOwn[0i];
let _e763 = vec3(max(_e759, 0f));
let _e765 = vec3(max(-(_e759), 0f));
let _e768 = given.uLevel;
let _e772 = given.uMic;
let _e775 = (mix(mix(vec3<f32>(1f, 0.92f, 0.78f), vec3<f32>(1.05f, 0.66f, 0.36f), _e763), vec3<f32>(0.42f, 0.54f, 0.78f), _e765) * ((0.86f + (0.14f * _e768)) + (0.12f * _e772)));
let _e778 = (*P_3);
let _e779 = mcS;
let _e782 = (*P_3);
let _e783 = mcS;
let _e786 = dot((_e778 - (_e779 * 0.8f)), (_e782 - (_e783 * 0.8f)));
let _e799 = max((_e497 - 1f), 0f);
let _e806 = ((((_e775 * 0.95f) * _e756) * (0.62f + (0.38f * exp((_e786 * -0.045f))))) + ((mix(mix(vec3<f32>(0.3f, 0.34f, 0.42f), vec3<f32>(0.25f, 0.24f, 0.36f), _e763), vec3<f32>(0.09f, 0.12f, 0.22f), _e765) * (0.68f + (0.25f * _e756))) * (1f - (0.45f * exp((_e799 * -5f))))));
let _e807 = mcB;
phi_6387_ = _e806;
if !(_e807) {
let _e809 = (*P_3);
param_344 = _e809;
let _e810 = mcFan_f((&param_344));
let _e813 = given.uCue;
let _e819 = given.uHits;
let _e823 = given.uOwn[7i];
let _e828 = (*P_3);
let _e829 = mcS;
phi_6387_ = (_e806 + (((_e775 * _e810) * (((0.5f + (0.7f * _e813)) + (0.2f * _e772)) + ((0.7f * _e819) * abs(_e823)))) * smoothstep(-0.2f, 0.5f, (dot(_e828, _e829) + 0.6f))));
}
let _e836 = phi_6387_;
let _e838 = given.uHits;
param_345 = (((_e497 - 1.05f) - (3.2f * (1f - _e838))) * 5f);
let _e844 = mcBell_f((&param_345));
let _e848 = given.uKind[4i];
let _e852 = mcG;
let _e856 = given.uOwn[7i];
return (mix((mix((mix(mix(mix(vec3<f32>(0.47f, 0.35f, 0.25f), vec3<f32>(0.66f, 0.52f, 0.38f), vec3(((_e647 * 0.7f) + (0.3f * _e650)))), (vec3<f32>(0.17f, 0.19f, 0.24f) * (0.8f + (0.4f * _e655))), vec3((_e659 * 0.8f))), (vec3<f32>(0.36f, 0.13f, 0.09f) * (0.8f + (0.4f * _e663))), vec3((0.8f * _e564))) * (1f - (0.45f * exp((_e670 * -7f))))), mix(mix(_e620, (_e620 * ((_e569 * 0.8f) + vec3<f32>(0.15f, 0.15f, 0.15f))), vec3((0.7f * max(_e564, (0.5f * _e624))))), _e569, vec3(((0.02f + ((_e511 * 0.1f) * (0.5f * _e511))) * (1f - (0.6f * _e633))))), vec3((1f - smoothstep((-0.008f - _e553), (_e553 + 0.008f), _e551)))) * (1f - ((0.45f * (1f - smoothstep(0.02f, 0.14f, (_e712 - 0.02f)))) * _e721))), (_e745 * (0.7f + (0.6f * _e749))), vec3(((((1f - smoothstep((_e707 - 0.015f), (_e707 + 0.015f), abs(_e695))) * step(0f, _e700)) * step(_e700, 1f)) * _e738))) * (_e836 + ((((_e775 * mix(vec3<f32>(1f, 1f, 1f), _e848, vec3<f32>(0.5f, 0.5f, 0.5f))) * (_e838 * _e844)) * _e852) * ((0.7f + abs(_e856)) + (1.6f * _e598)))));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var at: vec2<f32>;
var param_346: f32;
var rd: vec3<f32>;
var h_1: vec3<f32>;
var r_1: vec3<f32>;
var param_347: vec2<f32>;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var phi_6389_: vec3<f32>;
var phi_6393_: vec3<f32>;
var phi_6392_: vec3<f32>;
var phi_6391_: f32;
var phi_6390_: vec3<f32>;
var phi_5224_: bool;
var phi_6405_: f32;
var phi_6397_: f32;
var phi_5332_: bool;
var phi_6408_: f32;
var phi_6407_: f32;
var phi_6404_: f32;
var phi_5431_: bool;
var phi_6449_: f32;
var phi_6413_: f32;
var phi_6401_: vec3<f32>;
var phi_6448_: f32;
var phi_6412_: f32;
var phi_6400_: vec3<f32>;
var phi_6455_: f32;
var phi_6439_: f32;
var phi_6403_: f32;
var phi_6398_: vec3<f32>;
var phi_6415_: vec2<f32>;
var phi_5509_: bool;
var phi_6435_: vec3<f32>;
var phi_6466_: vec3<f32>;
var phi_6465_: vec3<f32>;
var phi_6467_: vec3<f32>;
let _e485 = given.uVar;
mcB = (_e485 > 0.5f);
let _e488 = given.uEnergy;
mcG = (0.35f + (1.4f * _e488));
let _e493 = given.uOwn[2i];
mcWin = max(-(_e493), 0f);
mcAut = max(_e493, 0f);
let _e499 = given.uOwn[1i];
mcDark = max(-(_e499), 0f);
let _e504 = given.uOwn[4i];
let _e507 = max(_e504, 0f);
mcH = (2.75f * (((1f + (0.2f * _e504)) + (0.2f * _e507)) - (0.18f * max(-(_e504), 0f))));
mcT = (2.2f + (0.5f * _e504));
let _e517 = mcB;
let _e521 = given.uOwn[0i];
let _e526 = given.uLoop;
let _e527 = (6.2831855f * _e526);
let _e530 = ((select(0.6f, 0.86f, _e517) - (0.22f * max(_e521, 0f))) + (0.05f * cos(_e527)));
let _e531 = mcB;
let _e537 = given.uTime;
let _e541 = ((select(1.95f, 2.45f, _e531) + (0.16f * sin(_e527))) + (0.08f * sin((_e537 * 0.021f))));
mcS = vec2<f32>(sin(_e541), cos(_e541));
let _e546 = mcS[0u];
let _e547 = cos(_e530);
let _e551 = mcS[1u];
mcSun = vec3<f32>((_e546 * _e547), sin(_e530), (_e551 * _e547));
let _e556 = given.uRes[0u];
let _e559 = given.uRes[1u];
let _e560 = (_e556 / _e559);
let _e562 = given.uSpace;
let _e566 = given.uOwn[3i];
let _e573 = max(-(_e566), 0f);
let _e580 = mcB;
let _e584 = (((mix(1.06f, 0.95f, _e562) * (((1f - (0.2f * _e566)) - (0.12f * max(_e566, 0f))) + (0.2f * _e573))) / (1f + (0.12f * _e507))) * mix(select(0.82f, 0.78f, _e580), 1f, smoothstep(0.5f, 1.4f, _e560)));
let _e586 = given.uCue;
let _e589 = ((4f * _e586) * (1f - _e586));
let _e590 = smoothstep(0.6f, 1.6f, _e560);
let _e591 = mcB;
if _e591 {
mcE = 9f;
let _e593 = mcE;
ro = vec3<f32>((-0.9f * _e589), _e593, -0.1f);
let _e597 = given.uOwn[7i];
if (_e597 != 0f) {
let _e600 = (0.5f * abs(_e597));
if (_e597 > 0f) {
let _e603 = ro[0u];
let _e604 = mcE;
let _e607 = mcE;
phi_6389_ = vec3<f32>(_e603, (_e604 * cos(_e600)), (-(_e607) * sin(_e600)));
} else {
let _e612 = mcE;
let _e616 = mcE;
phi_6389_ = vec3<f32>((-(_e612) * sin(_e600)), (_e616 * cos(_e600)), (-0.1f - (0.9f * _e589)));
}
let _e623 = phi_6389_;
ro = _e623;
}
let _e624 = ro;
let _e626 = normalize(-(_e624));
let _e627 = mcE;
at = vec2<f32>((0.17f * _e590), (0.035f - (0.1f * max(_e597, 0f))));
let _e636 = normalize(cross(_e626, vec3<f32>(1f, 0f, 0f)));
phi_6393_ = _e636;
phi_6392_ = cross(_e636, _e626);
phi_6391_ = ((_e627 * 0.3030303f) * _e584);
phi_6390_ = _e626;
} else {
mcD = 12f;
mcE = 8.2f;
let _e640 = given.uOwn[7i];
if (_e640 > 0f) {
mcE = mix(8.2f, 4.6f, _e640);
mcD = mix(12f, 13.5f, _e640);
}
if (_e640 < 0f) {
let _e645 = -(_e640);
mcE = mix(8.2f, 13f, _e645);
mcD = mix(12f, 7f, _e645);
}
let _e648 = mcH;
let _e651 = mcE;
let _e652 = mcD;
ro = vec3<f32>(0f, _e651, -(_e652));
param_346 = (0.16f * _e589);
let _e656 = rot_f((&param_346));
let _e657 = ro;
let _e659 = (_e657.xz * _e656);
ro[0u] = _e659.x;
ro[2u] = _e659.y;
let _e664 = ro;
let _e665 = (vec3<f32>(0f, (_e648 * 0.5f), 0f) - _e664);
let _e666 = normalize(_e665);
let _e668 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e666));
at = vec2<f32>((0.24f * _e590), (((0.17f + (0.05f * max(_e640, 0f))) + (0.06f * max(-(_e640), 0f))) - (0.1f * _e573)));
phi_6393_ = cross(_e666, _e668);
phi_6392_ = _e668;
phi_6391_ = ((length(_e665) * 0.18181819f) * _e584);
phi_6390_ = _e666;
}
let _e685 = phi_6393_;
let _e687 = phi_6392_;
let _e689 = phi_6391_;
let _e691 = phi_6390_;
let _e694 = (*p_5)[0u];
let _e696 = at[0u];
let _e701 = (*p_5)[1u];
let _e703 = at[1u];
let _e707 = normalize((((_e691 * _e689) + (_e687 * (_e694 - _e696))) + (_e685 * (_e701 - _e703))));
rd = _e707;
let _e708 = ro;
let _e710 = _e707.xz;
let _e712 = ro[1u];
let _e714 = rd[1u];
let _e718 = (_e708.xz - (_e710 * (_e712 / min(_e714, -0.001f))));
let _e721 = (length(_e708) / (_e689 * _e559));
h_1 = vec3<f32>(0f, 0f, 0f);
let _e722 = mcB;
if _e722 {
let _e723 = mcT;
let _e724 = mcT;
let _e726 = (1f / (_e723 * _e724));
let _e727 = ro[1u];
let _e728 = mcT;
let _e729 = (_e727 - _e728);
let _e731 = rd[1u];
let _e733 = rd[1u];
let _e735 = (dot(_e710, _e710) - ((_e726 * _e731) * _e733));
let _e736 = ro;
let _e737 = _e736.xz;
let _e739 = (_e726 * _e729);
let _e740 = rd[1u];
let _e742 = (dot(_e737, _e710) - (_e739 * _e740));
let _e745 = (dot(_e737, _e737) - (_e739 * _e729));
let _e748 = ((_e742 * _e742) - (_e735 * _e745));
let _e751 = given.uOwn[7i];
if (_e751 == 0f) {
let _e753 = (_e748 > 0f);
phi_5224_ = _e753;
if _e753 {
phi_5224_ = (length(_e718) < 1f);
}
let _e757 = phi_5224_;
phi_6405_ = 0f;
if _e757 {
let _e758 = ro;
h_1 = (_e758 + (_e707 * ((-(_e742) - sqrt(_e748)) / min(_e735, -0.0001f))));
phi_6405_ = 1f;
}
let _e767 = phi_6405_;
phi_6404_ = _e767;
} else {
phi_6407_ = 0f;
if (_e748 > 0f) {
let _e769 = sqrt(_e748);
if (_e742 < 0f) {
phi_6397_ = (_e769 - _e742);
} else {
phi_6397_ = (-(_e742) - _e769);
}
let _e775 = phi_6397_;
let _e779 = (_e775 / select(_e735, 0.000001f, (abs(_e735) < 0.000001f)));
let _e783 = (_e745 / select(_e775, 0.000001f, (abs(_e775) < 0.000001f)));
let _e784 = ro[1u];
let _e785 = rd[1u];
let _e787 = (_e784 + (_e785 * _e779));
let _e788 = ro[1u];
let _e789 = rd[1u];
let _e791 = (_e788 + (_e789 * _e783));
let _e795 = mcT;
let _e797 = (((_e779 > 0f) && (_e787 > 0f)) && (_e787 < _e795));
let _e801 = mcT;
let _e803 = (((_e783 > 0f) && (_e791 > 0f)) && (_e791 < _e801));
phi_6408_ = 0f;
if (_e797 || _e803) {
let _e805 = ro;
phi_5332_ = _e797;
if _e797 {
phi_5332_ = (!(_e803) || (_e779 < _e783));
}
let _e810 = phi_5332_;
h_1 = (_e805 + (_e707 * select(_e783, _e779, _e810)));
phi_6408_ = 1f;
}
let _e815 = phi_6408_;
phi_6407_ = _e815;
}
let _e817 = phi_6407_;
phi_6404_ = _e817;
}
let _e819 = phi_6404_;
let _e820 = h_1;
let _e823 = max(length(_e820.xz), 0.0001f);
let _e825 = h_1[0u];
let _e827 = mcT;
let _e830 = h_1[2u];
let _e832 = mcT;
phi_6455_ = 0f;
phi_6439_ = 1f;
phi_6403_ = _e819;
phi_6398_ = normalize(vec3<f32>(((_e825 / _e823) * _e827), 1f, ((_e830 / _e823) * _e832)));
} else {
let _e836 = dot(_e710, _e710);
let _e837 = ro;
let _e838 = _e837.xz;
let _e839 = dot(_e838, _e710);
let _e840 = dot(_e838, _e838);
let _e842 = (_e839 * _e839);
let _e844 = (_e842 - (_e836 * (_e840 - 1f)));
let _e845 = ro[1u];
let _e846 = mcH;
let _e848 = rd[1u];
let _e852 = (_e837 - (_e707 * ((_e845 - _e846) / min(_e848, -0.001f))));
let _e858 = (1f - smoothstep((1f - _e721), (1f + _e721), length(_e852.xz)));
phi_6448_ = 1f;
phi_6412_ = 0f;
phi_6400_ = vec3<f32>(0f, 1f, 0f);
if (_e844 > 0f) {
let _e860 = ro;
h_1 = (_e860 + (_e707 * ((-(_e839) - sqrt(_e844)) / _e836)));
let _e868 = h_1[1u];
let _e869 = (_e868 > 0f);
phi_5431_ = _e869;
if _e869 {
let _e870 = h_1[1u];
let _e871 = mcH;
phi_5431_ = (_e870 < _e871);
}
let _e874 = phi_5431_;
phi_6449_ = 1f;
phi_6413_ = 0f;
phi_6401_ = vec3<f32>(0f, 1f, 0f);
if _e874 {
let _e884 = h_1[0u];
let _e886 = h_1[2u];
phi_6449_ = clamp(((1f - sqrt(max((_e840 - (_e842 / _e836)), 0f))) / (1.5f * _e721)), 0f, 1f);
phi_6413_ = 1f;
phi_6401_ = vec3<f32>(_e884, 0f, _e886);
}
let _e889 = phi_6449_;
let _e891 = phi_6413_;
let _e893 = phi_6401_;
phi_6448_ = _e889;
phi_6412_ = _e891;
phi_6400_ = _e893;
}
let _e895 = phi_6448_;
let _e897 = phi_6412_;
let _e899 = phi_6400_;
if (_e858 > 0.5f) {
h_1 = _e852;
}
phi_6455_ = _e858;
phi_6439_ = _e895;
phi_6403_ = _e897;
phi_6398_ = _e899;
}
let _e902 = phi_6455_;
let _e904 = phi_6439_;
let _e906 = phi_6403_;
let _e908 = phi_6398_;
let _e911 = given.uOwn[5i];
let _e918 = mix(mix(vec3<f32>(0.84f, 0.87f, 0.89f), vec3<f32>(0.95f, 0.5f, 0.26f), vec3(max(_e911, 0f))), vec3<f32>(0.36f, 0.39f, 0.45f), vec3(max(-(_e911), 0f)));
let _e919 = reflect(_e707, _e908);
r_1 = _e919;
let _e920 = (_e906 > 0.5f);
phi_6415_ = _e718;
if _e920 {
let _e921 = h_1;
let _e925 = h_1[1u];
let _e927 = r_1[1u];
phi_6415_ = (_e921.xz - (_e919.xz * (_e925 / min(_e927, -0.02f))));
}
let _e933 = phi_6415_;
param_347 = _e933;
param_348 = _e906;
let _e934 = mcTable_f((&param_347), (&param_348));
let _e935 = mcB;
phi_5509_ = _e935;
if _e935 {
let _e938 = given.uOwn[7i];
phi_5509_ = (_e938 != 0f);
}
let _e941 = phi_5509_;
phi_6435_ = _e934;
if (_e941 && _e920) {
let _e944 = mcS;
let _e955 = r_1[1u];
phi_6435_ = mix(_e934, (mix(vec3<f32>(0.3f, 0.33f, 0.38f), vec3<f32>(0.95f, 0.9f, 0.8f), vec3(smoothstep(0.3f, 1f, dot(_e919.xz, _e944)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.38f, 0.6f), vec3(max(-(_e521), 0f)))), vec3(smoothstep(-0.2f, 0.05f, _e955)));
}
let _e960 = phi_6435_;
phi_6465_ = _e960;
if _e920 {
let _e965 = _e908.xz;
let _e967 = normalize((_e965 + vec2<f32>(0.0001f, 0.0001f)));
let _e968 = mcS;
let _e970 = max(dot(_e967, _e968), 0f);
let _e975 = ((_e960 * _e918) * (1f - (0.6f * pow((1f - clamp(-(dot(_e908, _e707)), 0f, 1f)), 5f))));
let _e976 = mcB;
if _e976 {
let _e977 = h_1;
let _e979 = length(_e977.xz);
let _e980 = mcS[1u];
let _e982 = mcS[0u];
let _e984 = dot(_e967, vec2<f32>(-(_e980), _e982));
param_349 = ((_e984 - 0.75f) * 10f);
let _e995 = mcBell_f((&param_349));
param_350 = ((_e979 - 0.975f) * 83.333336f);
let _e1010 = mcBell_f((&param_350));
phi_6466_ = mix(((_e975 * (0.84f + ((0.24f * _e984) * _e984))) + (((_e918 * (((0.3f + (0.4f * _e586)) * pow(_e970, 24f)) + (0.1f * _e995))) * smoothstep(0f, 0.25f, _e979)) * (0.85f + (0.15f * sin((_e979 * 160f)))))), (_e918 * 0.95f), vec3((_e1010 * (0.35f + (0.5f * _e970)))));
} else {
let _e1017 = mcS;
param_351 = ((dot(_e965, _e1017) - 0.93f) * 25f);
let _e1021 = mcBell_f((&param_351));
let _e1025 = h_1[1u];
let _e1032 = h_1[1u];
let _e1033 = mcH;
param_352 = (((_e1032 - _e1033) + 0.04f) * 50f);
let _e1037 = mcBell_f((&param_352));
phi_6466_ = mix(_e934, mix(((_e975 + ((_e918 * 0.1f) * _e1021)) * (1f - (0.5f * exp((_e1025 * -30f))))), _e918, vec3((0.6f * _e1037))), vec3(_e904));
}
let _e1044 = phi_6466_;
phi_6465_ = _e1044;
}
let _e1046 = phi_6465_;
phi_6467_ = _e1046;
if (_e902 > 0f) {
let _e1048 = h_1;
let _e1049 = _e1048.xz;
let _e1050 = length(_e1049);
let _e1055 = h_1[2u];
phi_6467_ = mix(_e1046, (((_e918 * ((0.4f + (0.1f * _e1055)) + ((0.3f * pow(abs(dot(normalize((_e1049 + vec2<f32>(0.0001f, 0.0001f))), vec2<f32>(0.7507135f, 0.6606279f))), 7f)) * smoothstep(0f, 0.3f, _e1050)))) * (1f + (0.03f * sin((_e1050 * 38f))))) * ((1f - (0.35f * smoothstep(0.93f, 0.95f, _e1050))) + (0.7f * smoothstep(0.965f, 0.98f, _e1050)))), vec3(_e902));
}
let _e1080 = phi_6467_;
let _e1085 = pow((vec3<f32>(1f, 1f, 1f) - exp((max(_e1080, vec3<f32>(0f, 0f, 0f)) * -1.75f))), vec3<f32>(0.75f, 0.75f, 0.75f));
return mix(_e1085, ((_e1085 * _e1085) * (vec3<f32>(3f, 3f, 3f) - (_e1085 * 2f))), vec3<f32>(0.45f, 0.45f, 0.45f));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_353: f32;
var phi_6468_: f32;
let _e475 = given.uStand[0u];
param_353 = _e475;
let _e476 = rot_f((&param_353));
let _e477 = (*p_6);
(*p_6) = (_e476 * _e477);
let _e481 = given.uBend[0u];
if (_e481 > 1.5f) {
let _e483 = (6.2831855f / _e481);
let _e484 = (*p_6);
let _e485 = length(_e484);
if (_e485 > 0.00001f) {
let _e488 = (*p_6)[1u];
let _e490 = (*p_6)[0u];
phi_6468_ = atan2(_e488, _e490);
} else {
phi_6468_ = 0f;
}
let _e493 = phi_6468_;
let _e500 = abs(((_e493 - (floor((_e493 / _e483)) * _e483)) - (3.1415927f / _e481)));
(*p_6) = (vec2<f32>(cos(_e500), sin(_e500)) * _e485);
}
let _e507 = given.uBend[1u];
let _e509 = (*p_6);
let _e510 = (*p_6);
let _e515 = (*p_6);
(*p_6) = (_e515 * max(0.2f, (1f + ((0.55f * _e507) * dot(_e509, _e510)))));
let _e519 = given.uBend[2u];
let _e522 = (*p_6)[1u];
let _e525 = given.uTime;
let _e529 = (*p_6)[1u];
let _e537 = (*p_6)[0u];
let _e542 = (*p_6)[0u];
let _e551 = (*p_6);
(*p_6) = (_e551 + (vec2<f32>((sin(((_e522 * 9f) + (_e525 * 0.53f))) + (0.6f * sin(((_e529 * 21f) - (_e525 * 0.71f))))), (sin(((_e537 * 8f) - (_e525 * 0.47f))) + (0.6f * sin(((_e542 * 19f) + (_e525 * 0.67f)))))) * (0.02f * _e519)));
let _e553 = (*p_6);
let _e556 = given.uStand[3u];
let _e560 = given.uStand;
return ((_e553 / vec2(_e556)) + _e560.yz);
}
fn main_1() {
var param_354: vec2<f32>;
var param_355: vec2<f32>;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var param_358: vec3<f32>;
var param_359: f32;
var param_360: vec3<f32>;
var param_361: vec2<f32>;
var phi_6340_: vec2<f32>;
var phi_6341_: vec3<f32>;
let _e480 = gl_FragCoord_1[0u];
let _e483 = given.uRes[1u];
let _e485 = gl_FragCoord_1[1u];
let _e487 = gl_FragCoord_1;
let _e492 = vec4<f32>(_e480, (_e483 - _e485), _e487.z, _e487.w).xy;
let _e494 = given.uRes;
let _e498 = ((_e492 - (_e494 * 0.5f)) / vec2(_e483));
let _e500 = given.uSize;
let _e503 = (_e498 / vec2((0.5f + _e500)));
let _e505 = given.uWorld;
let _e506 = (_e505 > 0.5f);
phi_6340_ = _e503;
if _e506 {
param_354 = _e503;
let _e507 = worldStand_f((&param_354));
phi_6340_ = _e507;
}
let _e509 = phi_6340_;
param_355 = _e509;
let _e510 = render_f((&param_355));
let _e511 = max(_e510, vec3<f32>(0f, 0f, 0f));
phi_6341_ = _e511;
if _e506 {
param_356 = _e511;
param_357 = _e498;
let _e512 = worldColour_f((&param_356), (&param_357));
phi_6341_ = _e512;
}
let _e514 = phi_6341_;
param_358 = _e514;
let _e516 = given.uHue;
param_359 = _e516;
let _e517 = hueShift_f((&param_358), (&param_359));
param_360 = _e517;
let _e518 = grade_f((&param_360));
let _e520 = given.uTime;
param_361 = (_e492 + vec2((fract(_e520) * 91.7f)));
let _e525 = hash21_f((&param_361));
let _e530 = clamp((_e518 + vec3(((_e525 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e530.x, _e530.y, _e530.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
