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
var<private> mbH: vec4<f32>;
var<private> mbM: vec4<f32>;
var<private> mbW: f32;
var<private> mbD: f32;
var<private> mbT: f32;
var<private> mbK1_: f32;
var<private> mbK2_: f32;
var<private> mbEx: f32;
var<private> mbId: vec2<f32>;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> mbN: f32;
var<private> mbB: bool;
var<private> mbTw: bool;
var<private> mbDt: f32;
var<private> mbRot: f32;
var<private> mbAt: f32;
var<private> mbUn: f32;
var<private> mbTp: f32;
var<private> mbDay: f32;
var<private> mbNi: f32;
var<private> mbMo: f32;
var<private> mbSn: f32;
var<private> mbWt: f32;
var<private> mbMe: vec3<f32>;
var<private> mbSu: f32;
var<private> mbPx: f32;
var<private> mbLo: vec3<f32>;
var<private> mbLd: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e467 = (*p);
(*p) = fract((_e467 * vec2<f32>(105.354f, 406.228f)));
let _e470 = (*p);
let _e471 = (*p);
let _e474 = (*p);
(*p) = (_e474 + vec2(dot(_e470, (_e471 + vec2<f32>(47.04f, 47.04f)))));
let _e478 = (*p)[0u];
let _e480 = (*p)[1u];
return fract((_e478 * _e480));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e467 = (*c);
let _e475 = (*c)[2u];
let _e479 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e467.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e479)) * _e475);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e469 = (*c_1);
let _e474 = (*c_1);
let _e480 = (*c_1)[2u];
let _e482 = (*c_1)[1u];
let _e485 = mix(vec4<f32>(_e469.z, _e469.y, -1f, 0.6666667f), vec4<f32>(_e474.y, _e474.z, 0f, -0.33333334f), vec4(step(_e480, _e482)));
q = _e485;
let _e488 = (*c_1)[0u];
let _e493 = (*c_1)[0u];
let _e498 = q[0u];
let _e499 = (*c_1)[0u];
r = mix(vec4<f32>(_e485.x, _e485.y, _e485.w, _e488), vec4<f32>(_e493, _e485.y, _e485.z, _e485.x), vec4(step(_e498, _e499)));
let _e504 = r[0u];
let _e506 = r[3u];
let _e508 = r[1u];
let _e510 = (_e504 - min(_e506, _e508));
let _e512 = r[2u];
let _e513 = r[3u];
let _e514 = r[1u];
let _e521 = r[0u];
let _e524 = r[0u];
return vec3<f32>(abs((_e512 + ((_e513 - _e514) / ((6f * _e510) + 0.000001f)))), (_e510 / (_e521 + 0.000001f)), _e524);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6170_: bool;
let _e471 = given.uCalm;
let _e472 = (_e471 <= 0f);
phi_6170_ = _e472;
if _e472 {
let _e474 = given.uPull;
phi_6170_ = (_e474 <= 0f);
}
let _e477 = phi_6170_;
if _e477 {
let _e478 = (*c_2);
return _e478;
}
let _e479 = (*c_2);
param = _e479;
let _e480 = gradeToHsv_f((&param));
h = _e480;
let _e482 = given.uArcMid;
let _e484 = given.uArcWide;
let _e486 = h[0u];
let _e494 = h[1u];
let _e497 = h[2u];
param_1 = vec3<f32>(fract((_e482 + (_e484 * sin((6.2831855f * (_e486 - 0.32f)))))), (_e494 * 0.9f), _e497);
let _e499 = gradeToRgb_f((&param_1));
let _e500 = (*c_2);
let _e502 = given.uPull;
(*c_2) = mix(_e500, _e499, vec3(_e502));
let _e505 = (*c_2);
let _e507 = (*c_2);
(*c_2) = mix(_e507, vec3(dot(_e505, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e471));
let _e511 = min(_e471, 0.5f);
let _e512 = (*c_2);
return ((_e512 * (1f - (0.2f * _e511))) + vec3((0.024f * _e511)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e468 = (*turn);
let _e469 = (_e468 * 6.2831855f);
let _e470 = cos(_e469);
let _e471 = (*c_3);
let _e473 = (*c_3);
let _e478 = (*c_3);
return (((_e471 * _e470) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e473) * sin(_e469))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e478)) * (1f - _e470)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e467 = (*c_4);
return dot(_e467, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_8353_: f32;
var phi_8354_: vec3<f32>;
var phi_8355_: f32;
let _e471 = (*c_5);
let _e475 = given.uTouch[0u];
(*c_5) = (min(_e471, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e475)));
let _e479 = (*c_5);
let _e482 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e479, vec3((1f + (select(1.1f, 0.7f, (_e482 < 0f)) * _e482)))), vec3<f32>(0f, 0f, 0f));
let _e490 = (*c_5);
param_2 = _e490;
let _e491 = worldLight_f((&param_2));
let _e494 = given.uTouch[3u];
phi_8353_ = _e491;
if (_e494 > 0f) {
let _e496 = (*c_5);
(*c_5) = max((_e496 + vec3((_e494 * (1f - (2f * min(_e491, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e504 = (*c_5);
param_3 = _e504;
let _e505 = worldLight_f((&param_3));
phi_8353_ = _e505;
}
let _e507 = phi_8353_;
let _e509 = given.uToned;
if (_e509 > 0f) {
let _e511 = clamp(_e507, 0f, 1f);
if (_e511 < 0.5f) {
let _e515 = given.uTones[0i];
let _e518 = given.uTones[1i];
phi_8354_ = mix(_e515, _e518, vec3(smoothstep(0f, 0.5f, _e511)));
} else {
let _e524 = given.uTones[1i];
let _e527 = given.uTones[2i];
phi_8354_ = mix(_e524, _e527, vec3(smoothstep(0.5f, 1f, _e511)));
}
let _e532 = phi_8354_;
let _e533 = (*c_5);
(*c_5) = mix(_e533, _e532, vec3(_e509));
}
let _e536 = (*c_5);
param_4 = _e536;
let _e537 = worldLight_f((&param_4));
let _e539 = (*c_5);
let _e542 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e537), _e539, vec3((1f + (select(1.2f, 1f, (_e542 < 0f)) * _e542)))), vec3<f32>(0f, 0f, 0f));
let _e552 = given.uMist[3u];
if (_e552 > 0f) {
let _e555 = (*p_1)[1u];
let _e557 = clamp((0.5f + _e555), 0f, 1f);
let _e559 = given.uMistFrom;
if (_e559 < 0f) {
phi_8355_ = mix(1f, (1f - _e557), -(_e559));
} else {
phi_8355_ = mix(1f, _e557, _e559);
}
let _e566 = phi_8355_;
let _e567 = (*c_5);
let _e569 = given.uMist;
(*c_5) = mix(_e567, _e569.xyz, vec3(clamp((_e552 * mix(1f, (1.4f * _e566), abs(_e559))), 0f, 1f)));
}
let _e578 = (*c_5);
let _e580 = given.uEdge;
let _e581 = (*p_1);
return (_e578 * (1f - (_e580 * smoothstep(0.3f, 1.05f, length((_e581 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e467 = (*light);
(*light) = max(_e467, vec3<f32>(0f, 0f, 0f));
let _e469 = (*light);
let _e470 = (*light);
let _e474 = (*light);
(*light) = ((_e469 * (vec3<f32>(1f, 1f, 1f) + (_e470 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e474));
let _e477 = (*light);
return pow(_e477, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e467 = (*x);
let _e469 = (clamp(_e467, 0f, 1f) * 15f);
let _e471 = i32(floor(_e469));
let _e474 = given.uBands[_e471];
let _e479 = given.uBands[min((_e471 + 1i), 15i)];
return mix(_e474, _e479, fract(_e469));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_325_: bool;
var phi_332_: bool;
var phi_339_: bool;
let _e468 = (*uv)[0u];
let _e469 = (_e468 < 0f);
phi_325_ = _e469;
if !(_e469) {
let _e471 = (*uv)[0u];
phi_325_ = (_e471 > 1f);
}
let _e474 = phi_325_;
phi_332_ = _e474;
if !(_e474) {
let _e477 = (*uv)[1u];
phi_332_ = (_e477 < 0f);
}
let _e480 = phi_332_;
phi_339_ = _e480;
if !(_e480) {
let _e483 = (*uv)[1u];
phi_339_ = (_e483 > 1f);
}
let _e486 = phi_339_;
if _e486 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e487 = (*uv);
let _e488 = textureSample(uMapT, uMapS, _e487);
return _e488;
}
fn mbIn_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e468 = (*d);
let _e470 = (*w);
return clamp((0.5f - ((0.5f * _e468) / _e470)), 0f, 1f);
}
fn mbLa_f() -> vec3<f32> {
let _e466 = mbM;
let _e469 = mbM[3u];
let _e473 = mbM[3u];
return mix(vec3<f32>(1f, 0.6f, 0.2f), (_e466.xyz / vec3(max(_e469, 0.02f))), vec3((0.35f * clamp((_e473 * 3f), 0f, 1f))));
}
fn mbLv_f(k: ptr<function, i32>) -> f32 {
var phi_6342_: f32;
var phi_6343_: f32;
var phi_6344_: f32;
var phi_6345_: f32;
let _e467 = (*k);
if (_e467 == 0i) {
let _e470 = given.uDrone;
phi_6345_ = _e470;
} else {
let _e471 = (*k);
if (_e471 == 1i) {
let _e474 = given.uPad;
phi_6344_ = _e474;
} else {
let _e475 = (*k);
if (_e475 == 2i) {
let _e478 = given.uTexture;
phi_6343_ = _e478;
} else {
let _e479 = (*k);
if (_e479 == 3i) {
let _e482 = given.uPhrase;
phi_6342_ = _e482;
} else {
let _e484 = given.uHits;
phi_6342_ = _e484;
}
let _e486 = phi_6342_;
phi_6343_ = _e486;
}
let _e488 = phi_6343_;
phi_6344_ = _e488;
}
let _e490 = phi_6344_;
phi_6345_ = _e490;
}
let _e492 = phi_6345_;
return _e492;
}
fn mbUp_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e469 = (*x_1);
let _e470 = (*a);
let _e472 = (*b);
let _e473 = (*a);
return clamp(((_e469 - _e470) / (_e472 - _e473)), 0f, 1f);
}
fn mbSh_f(P: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> vec3<f32> {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: i32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var id: vec2<f32>;
var f: vec2<f32>;
var aw: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: i32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: i32;
var phi_1435_: bool;
var phi_6372_: i32;
var phi_6375_: vec3<f32>;
var phi_6374_: i32;
var phi_6396_: f32;
var local: vec3<f32>;
var phi_6380_: vec3<f32>;
var phi_6377_: i32;
var phi_6393_: f32;
var phi_6386_: f32;
var phi_6384_: vec3<f32>;
var phi_6378_: i32;
var phi_6390_: f32;
var local_1: vec3<f32>;
var phi_6385_: f32;
var phi_6382_: vec3<f32>;
var phi_6381_: i32;
var local_2: f32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
var local_7: f32;
var local_8: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: vec3<f32>;
let _e503 = mbM[3u];
let _e505 = clamp((_e503 * 1.2f), 0f, 1f);
param_5 = 0.1f;
param_6 = 0.35f;
let _e507 = (*n)[1u];
param_7 = _e507;
let _e508 = mbUp_f((&param_5), (&param_6), (&param_7));
let _e511 = given.uOwn[6i];
let _e512 = max(_e511, 0f);
let _e515 = max(_e508, min((_e512 * 1.6f), 1f));
let _e516 = mbId;
let _e521 = mbH[1u];
let _e528 = mbTw;
phi_1435_ = _e528;
if _e528 {
let _e530 = mbId[1u];
phi_1435_ = (_e530 == 0f);
}
let _e533 = phi_1435_;
phi_6372_ = i32(min((5f * fract((dot(floor((_e516 * 0.34f)), vec2<f32>(0.37f, 0.61f)) + (_e521 * 0.35f)))), 4f));
if _e533 {
phi_6372_ = 4i;
}
let _e535 = phi_6372_;
let _e538 = given.uKind[_e535];
let _e539 = (_e538 * _e538);
let _e547 = mbH[2u];
let _e551 = mbH[2u];
phi_6375_ = mix((mix(vec3<f32>(0.36f, 0.1f, 0.05f), ((_e539 * 0.6f) + vec3<f32>(0.015f, 0.015f, 0.015f)), vec3(select(0.62f, 0.15f, (_e535 == 4i)))) * (0.65f + (0.5f * _e547))), ((_e539 * (0.5f + (0.5f * _e551))) + vec3<f32>(0.01f, 0.01f, 0.01f)), vec3(min((abs(_e511) * 8f), 0.9f)));
phi_6374_ = select(0i, 1i, (_e511 > 0f));
loop {
let _e564 = phi_6375_;
let _e566 = phi_6374_;
local = _e564;
if (_e566 > 0i) {
let _e569 = (*n)[0u];
let _e572 = (*n)[2u];
if (abs(_e569) > abs(_e572)) {
let _e576 = (*P)[2u];
let _e577 = mbD;
phi_6396_ = (_e576 / max(_e577, 0.02f));
} else {
let _e581 = (*P)[0u];
let _e582 = mbW;
phi_6396_ = (_e581 / max(_e582, 0.02f));
}
let _e586 = phi_6396_;
let _e588 = (*P)[1u];
let _e589 = mbT;
let _e595 = mbH[2u];
let _e602 = given.uOwn[3i];
let _e607 = mbMo;
let _e610 = mbSn;
param_8 = 0.2f;
param_9 = 0.3f;
param_10 = abs((fract(((_e586 / max((1f - (_e588 / max(_e589, 0.02f))), 0.04f)) * 1.5f)) - 0.5f));
let _e619 = mbUp_f((&param_8), (&param_9), (&param_10));
let _e621 = (*px);
local_5 = mix(_e564, (vec3<f32>(0.78f, 0.68f, 0.52f) * (0.6f + (0.4f * _e595))), vec3((((((((_e511 * 0.85f) * (1f - (_e512 * smoothstep(0.5f, 0.85f, _e602)))) * (1f - _e607)) * (1f - _e610)) * step(0.15f, _e511)) * _e619) * clamp((1.2f - (_e621 * 12f)), 0f, 1f))));
continue;
} else {
break;
}
continuing {
let _e986 = local_5;
phi_6375_ = _e986;
phi_6374_ = (_e566 - 1i);
}
}
let _e629 = (*px);
let _e635 = (*P)[1u];
param_11 = 0.55f;
param_12 = 0.95f;
param_13 = fract((_e635 * 9f));
let _e638 = mbUp_f((&param_11), (&param_12), (&param_13));
let _e642 = local;
let _e643 = (_e642 * (1f - ((0.3f * clamp((1f - (_e629 * 18f)), 0f, 1f)) * _e638)));
param_14 = _e535;
let _e647 = mbLv_f((&param_14));
let _e650 = mbSn;
let _e655 = mbH[0u];
let _e659 = mbMo;
let _e665 = given.uOwn[3i];
let _e667 = (_e512 * smoothstep(0.5f, 0.85f, _e665));
phi_6380_ = mix(mix((_e643 + (((_e643 * 0.9f) + (_e539 * 0.12f)) * _e647)), vec3<f32>(0.8f, 0.85f, 0.92f), vec3((_e650 * 0.95f))), (vec3<f32>(0.13f, 0.22f, 0.06f) * (0.7f + (0.8f * _e655))), vec3((_e659 * 0.8f)));
phi_6377_ = select(0i, 1i, (_e667 > 0f));
loop {
let _e671 = phi_6380_;
let _e673 = phi_6377_;
local_1 = _e671;
if (_e673 > 0i) {
let _e676 = (*n)[0u];
let _e679 = (*n)[2u];
if (abs(_e676) > abs(_e679)) {
let _e683 = (*P)[2u];
let _e684 = mbD;
phi_6393_ = (_e683 / max(_e684, 0.02f));
} else {
let _e688 = (*P)[0u];
let _e689 = mbW;
phi_6393_ = (_e688 / max(_e689, 0.02f));
}
let _e693 = phi_6393_;
let _e694 = (*P)[1u];
let _e695 = mbT;
let _e697 = (_e694 / max(_e695, 0.02f));
let _e698 = (1f - _e697);
let _e703 = mbH[0u];
param_15 = 0.2f;
param_16 = 1f;
param_17 = fract(((((1f / (1.22f - _e697)) + (_e698 * -2.5f)) + (_e703 * 3f)) + (0.5f * abs((fract(((_e693 * 2.6f) / max(_e698, 0.15f))) - 0.5f)))));
let _e715 = mbUp_f((&param_15), (&param_16), (&param_17));
local_6 = (_e671 * (1f - (_e667 * ((0.8f * _e715) - 0.2f))));
continue;
} else {
break;
}
continuing {
let _e992 = local_6;
phi_6380_ = _e992;
phi_6377_ = (_e673 - 1i);
}
}
let _e723 = mbH[0u];
let _e729 = mbH[3u];
param_18 = 0f;
param_19 = 0.5f;
let _e733 = (*P)[1u];
param_20 = _e733;
let _e734 = mbUp_f((&param_18), (&param_19), (&param_20));
let _e737 = ((mix(vec3<f32>(0.84f, 0.74f, 0.59f), (_e539 + vec3<f32>(0.12f, 0.12f, 0.12f)), vec3((0.05f + (0.14f * _e723)))) * (0.72f + (0.3f * _e729))) * (0.55f + (0.45f * _e734)));
let _e738 = mbLa_f();
phi_6386_ = 0f;
phi_6384_ = _e738;
phi_6378_ = select(0i, 1i, (_e515 < 0.99f));
loop {
let _e742 = phi_6386_;
let _e744 = phi_6384_;
let _e746 = phi_6378_;
local_9 = _e742;
local_4 = _e744;
if (_e746 > 0i) {
let _e749 = (*n)[0u];
let _e752 = (*n)[2u];
if (abs(_e749) > abs(_e752)) {
let _e756 = (*P)[2u];
let _e757 = mbD;
phi_6390_ = (_e756 / max(_e757, 0.01f));
} else {
let _e761 = (*P)[0u];
let _e762 = mbW;
phi_6390_ = (_e761 / max(_e762, 0.01f));
}
let _e766 = phi_6390_;
let _e769 = mbTw;
let _e772 = (*P)[1u];
let _e775 = vec2<f32>((((_e766 * 0.5f) + 0.5f) * select(2f, 1f, _e769)), ((_e772 * 2.9411764f) - 0.2f));
let _e776 = floor(_e775);
id = _e776;
let _e780 = (*px);
let _e781 = mbW;
aw = (vec2<f32>((2.2f / max(_e781, 0.05f)), 3f) * _e780);
let _e786 = mbTw;
f = (abs((fract(_e775) - vec2<f32>(0.5f, 0.5f))) - vec2<f32>(select(0.2f, 0.17f, _e786), 0.27f));
let _e791 = f[0u];
param_21 = _e791;
let _e793 = aw[0u];
param_22 = _e793;
let _e794 = mbIn_f((&param_21), (&param_22));
let _e796 = f[1u];
param_23 = _e796;
let _e798 = aw[1u];
param_24 = _e798;
let _e799 = mbIn_f((&param_23), (&param_24));
let _e801 = mbT;
let _e802 = mbK1_;
let _e803 = mbW;
let _e805 = mbK2_;
let _e806 = mbD;
let _e811 = id[1u];
param_25 = 0f;
param_26 = 0.04f;
param_27 = ((_e801 - max((_e802 * _e803), (_e805 * _e806))) - ((_e811 + 1f) * 0.34f));
let _e815 = mbUp_f((&param_25), (&param_26), (&param_27));
let _e817 = id[1u];
let _e820 = (*px);
let _e825 = mbH;
let _e829 = (*n);
param_28 = ((_e776 + (_e825.xy * 91f)) + (_e829.xz * 7f));
let _e833 = hash21_f((&param_28));
param_29 = _e535;
let _e835 = mbLv_f((&param_29));
let _e838 = mbNi;
let _e842 = given.uKeys;
let _e848 = given.uMic;
let _e854 = given.uCue;
let _e861 = mbDay;
let _e864 = mbNi;
local_7 = ((((_e794 * _e799) * _e815) * step(0f, _e817)) * clamp((1.3f - (_e820 * 9f)), 0f, 1f));
local_8 = mix(((vec3<f32>(0.06f, 0.06f, 0.07f) * _e861) + vec3<f32>(0.004f, 0.004f, 0.004f)), (_e738 * (1.5f + (0.8f * _e864))), vec3(clamp((1.6f * ((((((((_e505 * 0.9f) + (0.5f * _e835)) + (0.75f * _e838)) + ((1.2f * _e842) * step(0.7f, _e833))) + ((0.7f * _e848) * step(_e833, 0.6f))) + (1.2f * _e854)) + 0.12f) - _e833)), 0f, 1f)));
continue;
} else {
break;
}
continuing {
let _e997 = local_7;
phi_6386_ = _e997;
let _e1000 = local_8;
phi_6384_ = _e1000;
phi_6378_ = (_e746 - 1i);
}
}
let _e873 = local_1;
let _e875 = mbDay;
let _e877 = (*n);
let _e878 = (*l);
let _e882 = mbDay;
let _e883 = (*n)[1u];
let _e891 = (1f - _e515);
let _e894 = mbNi;
let _e899 = (*P)[1u];
let _e906 = max(-(_e511), 0f);
let _e1006 = local_9;
phi_6385_ = _e1006;
phi_6382_ = ((mix(_e737, _e873, vec3(_e515)) * (((vec3<f32>(1.5f, 1.28f, 0.98f) * _e875) * clamp(dot(_e877, _e878), 0f, 1f)) + (vec3<f32>(0.3f, 0.275f, 0.25f) * ((_e882 * (0.7f + (0.3f * _e883))) + 0.02f)))) + ((((_e738 * _e891) * ((0.13f * _e505) + (0.08f * _e894))) * _e737) * exp((_e899 * -1.4f))));
phi_6381_ = select(0i, 1i, (_e906 > 0f));
loop {
let _e910 = phi_6385_;
let _e912 = phi_6382_;
let _e914 = phi_6381_;
local_2 = _e910;
local_3 = _e912;
if (_e914 > 0i) {
let _e916 = (*P)[1u];
let _e917 = mbT;
let _e919 = (_e916 / max(_e917, 0.1f));
let _e920 = (*P)[1u];
param_30 = 0.06f;
param_31 = 0.16f;
param_32 = abs((fract((_e920 * 3.2f)) - 0.5f));
let _e925 = mbUp_f((&param_30), (&param_31), (&param_32));
let _e933 = mix(vec3<f32>(1f, 0.8f, 0.52f), ((_e539 * 1.2f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3<f32>(0.85f, 0.85f, 0.85f));
let _e935 = mbNi;
param_33 = _e535;
let _e940 = mbLv_f((&param_33));
let _e944 = given.uCue;
let _e948 = given.uKeys;
let _e952 = mbH[1u];
local_10 = (_e910 * (1f - _e906));
local_11 = mix(_e912, (((_e933 * ((_e912 * 0.35f) + ((vec3<f32>(0.6f, 0.6f, 0.6f) + (_e933 * 0.4f)) * ((min((((((0.25f + (0.3f * _e935)) + (0.7f * _e505)) + (0.4f * _e940)) + (0.6f * _e944)) + (0.4f * _e948)), 1.2f) * (0.6f + (0.6f * _e952))) * exp((((0.35f - _e919) * (_e919 - 0.35f)) * 5f)))))) * (0.62f + (0.38f * _e925))) * (1f - (0.45f * _e515))), vec3(_e906));
continue;
} else {
break;
}
continuing {
let _e1008 = local_10;
phi_6385_ = _e1008;
let _e1011 = local_11;
phi_6382_ = _e1011;
phi_6381_ = (_e914 - 1i);
}
}
let _e974 = local_2;
let _e978 = local_3;
let _e980 = local_4;
return mix(_e978, _e980, vec3((_e974 * _e891)));
}
fn mbCr_f(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e469 = (*a_1)[0u];
let _e471 = (*b_1)[1u];
let _e474 = (*a_1)[1u];
let _e476 = (*b_1)[0u];
return ((_e469 * _e471) - (_e474 * _e476));
}
fn mbTo_f(ec: ptr<function, vec2<f32>>, v: ptr<function, vec2<f32>>, a_2: ptr<function, f32>) -> vec3<f32> {
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var phi_6371_: vec3<f32>;
let _e471 = (*ec);
let _e472 = (*v);
let _e473 = dot(_e471, _e472);
let _e474 = (*ec);
param_34 = _e474;
let _e475 = (*v);
param_35 = _e475;
let _e476 = mbCr_f((&param_34), (&param_35));
let _e477 = mbB;
if _e477 {
let _e478 = (*a_2);
phi_6371_ = vec3<f32>(_e473, _e478, _e476);
} else {
let _e480 = (*a_2);
phi_6371_ = vec3<f32>(_e480, _e473, _e476);
}
let _e483 = phi_6371_;
return _e483;
}
fn mbOf_f(a_3: ptr<function, f32>, b_2: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
let _e469 = (*b_2);
let _e470 = (*x_2);
let _e472 = (*b_2);
let _e473 = (*a_3);
return clamp(((_e469 - _e470) / (_e472 - _e473)), 0f, 1f);
}
fn mbHo_f(c_6: ptr<function, vec2<f32>>) {
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var phi_6349_: f32;
var phi_6350_: f32;
var phi_6351_: f32;
var phi_6352_: f32;
var phi_6353_: f32;
var phi_6354_: f32;
var phi_6355_: f32;
var phi_6356_: f32;
var phi_6362_: f32;
var phi_6364_: f32;
var phi_6366_: f32;
var phi_6365_: i32;
var local_12: f32;
var local_13: f32;
let _e480 = mbB;
if _e480 {
let _e482 = (*c_6)[0u];
let _e484 = mbDt;
let _e486 = mbRot;
phi_6349_ = ((((_e482 + 0.5f) * _e484) + _e486) + 1.5707964f);
} else {
let _e489 = mbAt;
let _e491 = (*c_6)[0u];
let _e493 = mbDt;
let _e496 = mbRot;
phi_6349_ = ((_e489 - ((_e491 + 0.5f) * _e493)) - _e496);
}
let _e499 = phi_6349_;
let _e500 = (_e499 + 3.1415927f);
let _e505 = ((_e500 - (floor((_e500 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
let _e507 = given.uLoop;
let _e510 = fract((_e507 + (_e505 * 0.3f)));
let _e511 = mbB;
if _e511 {
let _e513 = (*c_6)[1u];
phi_6350_ = clamp(((_e513 * 0.2f) - 0.5f), 0f, 1f);
} else {
let _e518 = (*c_6)[1u];
phi_6350_ = clamp((0.5f + (_e518 * 0.04f)), 0f, 1f);
}
let _e523 = phi_6350_;
param_36 = vec2<f32>(_e510, _e523);
let _e525 = piece_f((&param_36));
mbM = (_e525 * clamp((min(_e510, (1f - _e510)) * 25f), 0f, 1f));
let _e531 = mbB;
let _e533 = mbTw;
if _e533 {
phi_6351_ = 0.26f;
} else {
let _e535 = mbH[1u];
phi_6351_ = (0.33f + (0.12f * _e535));
}
let _e539 = phi_6351_;
let _e541 = mbEx;
mbW = ((select(1.25f, 1f, _e531) * _e539) * _e541);
let _e543 = mbB;
if _e543 {
let _e545 = (*c_6)[1u];
phi_6352_ = ((2f * _e545) + 0.5f);
} else {
phi_6352_ = 10f;
}
let _e549 = phi_6352_;
let _e550 = mbDt;
let _e552 = mbTw;
if _e552 {
phi_6353_ = 0.26f;
} else {
let _e554 = mbH[3u];
phi_6353_ = (0.31f + (0.13f * _e554));
}
let _e558 = phi_6353_;
let _e560 = mbEx;
mbD = (((_e549 * _e550) * _e558) * _e560);
let _e564 = given.uOwn[3i];
let _e570 = mbH[1u];
let _e573 = mbTw;
if _e573 {
let _e575 = mbH[3u];
phi_6354_ = (0.55f + (0.3f * _e575));
} else {
phi_6354_ = 0f;
}
let _e579 = phi_6354_;
let _e581 = mbTw;
let _e584 = mbM[3u];
let _e586 = given.uEnergy;
let _e593 = mbH[3u];
let _e600 = given.uOwn[2i];
let _e606 = mbB;
if _e606 {
phi_6355_ = 1f;
} else {
param_37 = -0.1f;
param_38 = 0.07f;
param_39 = _e505;
let _e607 = mbUp_f((&param_37), (&param_38), (&param_39));
phi_6355_ = (0.04f + (0.96f * _e607));
}
let _e611 = phi_6355_;
mbUn = _e611;
let _e612 = mbB;
if _e612 {
let _e614 = (*c_6)[1u];
let _e615 = (2f * _e614);
param_40 = -1f;
param_41 = 3.5f;
param_42 = ((-0.5f - _e615) * cos(_e505));
let _e620 = mbOf_f((&param_40), (&param_41), (&param_42));
let _e623 = given.uOwn[7i];
phi_6356_ = max(_e620, max(_e623, 0f));
} else {
param_43 = 0.06f;
param_44 = 0.42f;
param_45 = _e505;
let _e626 = mbUp_f((&param_43), (&param_44), (&param_45));
param_46 = -0.2f;
param_47 = -0.05f;
param_48 = _e505;
let _e629 = mbUp_f((&param_46), (&param_47), (&param_48));
phi_6356_ = ((0.5f + (0.5f * _e626)) * _e629);
}
let _e632 = phi_6356_;
let _e633 = mbEx;
let _e638 = ((0.95f + (select(1.45f, 0.91f, (_e564 < 0f)) * _e564)) * clamp((0.2f + _e632), 0f, 1f));
let _e639 = mbH[3u];
let _e640 = (_e639 > 0.5f);
let _e641 = mbTw;
if _e641 {
phi_6362_ = (_e638 * 2f);
} else {
phi_6362_ = select(0f, _e638, _e640);
}
let _e645 = phi_6362_;
mbK1_ = _e645;
let _e646 = mbTw;
if _e646 {
let _e647 = mbK1_;
let _e648 = mbW;
let _e650 = mbD;
phi_6364_ = ((_e647 * _e648) / max(_e650, 0.01f));
} else {
phi_6364_ = select(_e638, 0f, _e640);
}
let _e655 = phi_6364_;
mbK2_ = _e655;
let _e658 = given.uOwn[6i];
phi_6366_ = (((((0.28f + (0.3f * _e570)) + _e579) + ((select(1.2f, 0.75f, _e581) * clamp((_e584 * (0.6f + (0.7f * _e586))), 0f, 1f)) * (0.5f + (0.5f * _e593)))) * (1f + (select(0.6f, 0.3f, (_e600 < 0f)) * _e600))) * (_e633 * _e632));
phi_6365_ = select(0i, 1i, (_e658 > 0f));
loop {
let _e662 = phi_6366_;
let _e664 = phi_6365_;
local_12 = _e662;
if (_e664 > 0i) {
let _e669 = mbH[0u];
let _e680 = (1f - (((max(_e658, 0f) * smoothstep(0.5f, 0.85f, _e564)) * 0.75f) * (1f - clamp(_e632, 0f, 1f))));
let _e681 = mbW;
mbW = (_e681 * _e680);
let _e683 = mbD;
mbD = (_e683 * _e680);
let _e685 = (((_e662 + (_e638 * 0.6f)) * (0.75f + (0.6f * _e669))) * _e680);
let _e688 = mbW;
mbW = (_e688 * (1f + (0.25f * _e658)));
let _e692 = mbD;
mbD = (_e692 * (1f + (0.12f * _e658)));
let _e694 = mbK1_;
let _e695 = mbW;
mbK1_ = mix(_e694, (_e685 / max(_e695, 0.02f)), _e658);
let _e699 = mbK2_;
let _e700 = mbD;
mbK2_ = mix(_e699, (_e685 / max(_e700, 0.02f)), _e658);
local_13 = (_e662 * (1f - _e658));
continue;
} else {
break;
}
continuing {
let _e731 = local_13;
phi_6366_ = _e731;
phi_6365_ = (_e664 - 1i);
}
}
let _e707 = mbK1_;
let _e708 = mbW;
let _e710 = mbK2_;
let _e711 = mbD;
let _e715 = local_12;
let _e717 = mbTp;
mbT = min((_e715 + max((_e707 * _e708), (_e710 * _e711))), _e717);
return;
}
fn mbTr_f(w_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e468 = (*w_1)[1u];
let _e470 = (*w_1)[0u];
let _e473 = mbWt;
let _e479 = mbWt;
let _e480 = ((floor((((atan2(_e468, (_e470 + 0.00001f)) - _e473) * 1.4324f) + 0.5f)) * 0.69813f) + _e479);
return vec2<f32>(cos(_e480), sin(_e480));
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
let _e467 = (*a_4);
let _e468 = cos(_e467);
let _e469 = (*a_4);
let _e470 = sin(_e469);
return mat2x2<f32>(vec2<f32>(_e468, -(_e470)), vec2<f32>(_e470, _e468));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
let _e472 = (*p_2);
let _e473 = floor(_e472);
let _e474 = (*p_2);
let _e475 = fract(_e474);
f_1 = ((_e475 * _e475) * (vec2<f32>(3f, 3f) - (_e475 * 2f)));
param_49 = _e473;
let _e480 = hash21_f((&param_49));
param_50 = (_e473 + vec2<f32>(1f, 0f));
let _e482 = hash21_f((&param_50));
let _e484 = f_1[0u];
param_51 = (_e473 + vec2<f32>(0f, 1f));
let _e487 = hash21_f((&param_51));
param_52 = (_e473 + vec2<f32>(1f, 1f));
let _e489 = hash21_f((&param_52));
let _e490 = f_1[0u];
let _e493 = f_1[1u];
return mix(mix(_e480, _e482, _e484), mix(_e487, _e489, _e490), _e493);
}
fn mbRm_f(d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_53: f32;
var param_54: f32;
var param_55: f32;
let _e471 = (*d_1)[0u];
let _e475 = (*d_1)[1u];
let _e478 = vec2<f32>(((_e471 + 0.62f) * 1.7f), ((_e475 - 0.55f) * 1.6f));
param_53 = -0.35f;
param_54 = 0.5f;
let _e479 = (*d_1)[1u];
param_55 = _e479;
let _e480 = mbUp_f((&param_53), (&param_54), (&param_55));
let _e483 = dot(_e478, _e478);
let _e489 = mbDay;
return ((mix(vec3<f32>(0.05f, 0.042f, 0.036f), vec3<f32>(0.4f, 0.36f, 0.31f), vec3(_e480)) + (vec3<f32>(1.25f, 1.12f, 0.92f) * exp((_e483 * -2.5f)))) * _e489);
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e467 = (*n_1);
return fract((sin((_e467 * 127.1f)) * 43758.547f));
}
fn mbHs_f(p_3: ptr<function, vec2<f32>>) -> vec4<f32> {
let _e467 = (*p_3);
let _e470 = fract((_e467.xyxy * vec4<f32>(0.1031f, 0.103f, 0.0973f, 0.1099f)));
let _e475 = (_e470 + vec4(dot(_e470, (_e470.wzxy + vec4<f32>(33.33f, 33.33f, 33.33f, 33.33f)))));
return fract(((_e475.xxyz + _e475.yzzw) * _e475.zywx));
}
fn mbAt0_f(c_7: ptr<function, vec2<f32>>) {
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var phi_528_: bool;
var phi_534_: bool;
var phi_562_: bool;
var phi_563_: bool;
var phi_6346_: bool;
var phi_6347_: f32;
var phi_6348_: f32;
let _e472 = (*c_7)[0u];
let _e473 = mbN;
let _e477 = (_e472 - (floor((_e472 / _e473)) * _e473));
let _e479 = (*c_7)[1u];
mbId = vec2<f32>(_e477, _e479);
let _e481 = mbId;
param_56 = (_e481 + vec2<f32>(7f, 41f));
let _e483 = mbHs_f((&param_56));
mbH = _e483;
let _e484 = mbB;
let _e485 = !(_e484);
phi_528_ = _e485;
if _e485 {
phi_528_ = ((_e477 - (floor((_e477 / 4f)) * 4f)) < 0.5f);
}
let _e492 = phi_528_;
phi_534_ = _e492;
if _e492 {
let _e493 = (*c_7)[1u];
phi_534_ = (_e493 == 0f);
}
let _e496 = phi_534_;
let _e497 = mbB;
if _e497 {
let _e498 = (*c_7)[1u];
phi_6346_ = (abs((_e498 - 5f)) > 2.2f);
} else {
let _e502 = !(_e496);
phi_563_ = _e502;
if _e502 {
let _e507 = ((_e477 - (floor((_e477 / 7f)) * 7f)) < 0.5f);
phi_562_ = _e507;
if !(_e507) {
let _e509 = (*c_7)[1u];
phi_562_ = ((_e509 - (floor((_e509 / 7f)) * 7f)) == 3f);
}
let _e516 = phi_562_;
phi_563_ = _e516;
}
let _e518 = phi_563_;
phi_6346_ = _e518;
}
let _e520 = phi_6346_;
if _e496 {
mbH[1u] = 0.8f;
mbH[2u] = 0.95f;
}
if _e520 {
phi_6348_ = 0f;
} else {
if _e496 {
phi_6347_ = 1f;
} else {
let _e524 = mbH[0u];
let _e528 = given.uOwn[2i];
param_57 = -0.02f;
param_58 = 0.02f;
param_59 = ((_e524 - 0.17f) + (0.46f * _e528));
let _e531 = mbUp_f((&param_57), (&param_58), (&param_59));
phi_6347_ = _e531;
}
let _e533 = phi_6347_;
phi_6348_ = _e533;
}
let _e535 = phi_6348_;
mbEx = _e535;
let _e537 = mbH[2u];
mbTw = (_e537 > 0.87f);
return;
}
fn mbSky_f(d_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
let _e486 = (*d_2)[1u];
let _e488 = max((_e486 + 0.02f), 0f);
let _e490 = (*d_2)[0u];
let _e493 = given.uTime;
param_60 = (vec2<f32>(((_e490 * 3f) - (_e493 * 0.004f)), (_e488 * 9f)) / vec2((0.4f + _e488)));
let _e501 = noise_f((&param_60));
let _e503 = (*d_2)[0u];
param_61 = vec2<f32>(((_e503 * 7f) - (_e493 * 0.007f)), (_e488 * 23f));
let _e509 = noise_f((&param_61));
let _e514 = given.uKind[1i];
let _e516 = mix(vec3<f32>(0.75f, 0.66f, 0.56f), (_e514 * _e514), vec3<f32>(0.65f, 0.65f, 0.65f));
let _e519 = given.uKind[0i];
param_62 = 0.42f;
param_63 = 0.75f;
param_64 = ((_e501 * 0.6f) + (_e509 * 0.4f));
let _e530 = mbUp_f((&param_62), (&param_63), (&param_64));
param_65 = 0f;
param_66 = 0.06f;
param_67 = _e488;
let _e532 = mbUp_f((&param_65), (&param_66), (&param_67));
let _e536 = mbDay;
let _e540 = (*d_2);
let _e543 = (*d_2)[2u];
let _e548 = (*d_2);
let _e550 = (*d_2)[2u];
let _e556 = mbNi;
param_68 = 0.06f;
param_69 = 0.2f;
param_70 = length((fract(((_e548.xy / vec2(_e550)) * 70f)) - vec2<f32>(0.5f, 0.5f)));
let _e558 = mbOf_f((&param_68), (&param_69), (&param_70));
param_71 = floor(((_e540.xy / vec2(_e543)) * 70f));
let _e560 = hash21_f((&param_71));
param_72 = 0f;
param_73 = 0.1f;
param_74 = _e488;
let _e564 = mbUp_f((&param_72), (&param_73), (&param_74));
let _e567 = (*d_2);
let _e569 = (*d_2)[2u];
let _e573 = length(((_e567.xy / vec2(_e569)) - vec2<f32>(0.02f, 0.06f)));
param_75 = 0.052f;
param_76 = 0.058f;
param_77 = _e573;
let _e575 = mbOf_f((&param_75), (&param_76), (&param_77));
let _e584 = given.uPad;
return (((mix(mix(_e516, mix(vec3<f32>(0.16f, 0.25f, 0.4f), (_e519 * _e519), vec3<f32>(0.65f, 0.65f, 0.65f)), vec3((1f - exp((_e488 * -4.5f))))), ((_e516 * 1.12f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(((0.6f * _e530) * _e532))) * (0.12f + (0.8f * _e536))) + ((vec3<f32>(0.8f, 0.85f, 1f) * ((_e556 * _e558) * step(0.93f, _e560))) * _e564)) + ((mix(_e516, vec3<f32>(1f, 0.9f, 0.7f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((0.55f * _e575) + (0.22f * exp((_e573 * -5f))))) * (0.4f + (0.6f * _e584))));
}
fn mbWa_f(q_1: ptr<function, vec3<f32>>, d_3: ptr<function, vec3<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec3<f32>;
let _e477 = (*q_1)[0u];
let _e480 = given.uTime;
let _e484 = (*q_1)[2u];
param_78 = vec2<f32>(((_e477 * 0.9f) + (_e480 * 0.05f)), ((_e484 * 2.6f) - (_e480 * 0.11f)));
let _e489 = noise_f((&param_78));
let _e490 = (*q_1)[0u];
let _e494 = (*q_1)[2u];
param_79 = vec2<f32>(((_e490 * 2.3f) - (_e480 * 0.07f)), ((_e494 * 6f) - (_e480 * 0.19f)));
let _e499 = noise_f((&param_79));
let _e501 = (_e489 + (0.5f * _e499));
let _e503 = (*d_3)[1u];
let _e507 = pow((1f - clamp(-(_e503), 0f, 1f)), 4f);
let _e510 = given.uKind[0i];
let _e514 = mbDay;
let _e521 = (*d_3)[0u];
let _e525 = (*d_3)[1u];
let _e530 = (*d_3)[2u];
param_80 = normalize(vec3<f32>((_e521 + ((_e501 - 0.7f) * 0.12f)), (0.04f + (abs(_e525) * 0.8f)), _e530));
let _e533 = mbSky_f((&param_80));
let _e540 = given.uTexture;
param_81 = 1.05f;
param_82 = 1.35f;
param_83 = (_e501 + ((0.25f * _e540) * _e507));
let _e544 = mbUp_f((&param_81), (&param_82), (&param_83));
let _e547 = (*d_3)[0u];
let _e548 = (*d_3)[2u];
param_84 = vec3<f32>(_e547, 0f, _e548);
let _e550 = mbSky_f((&param_84));
let _e551 = (*t);
let _e553 = max((_e551 - 20f), 0f);
return mix((mix(((mix(vec3<f32>(0.03f, 0.09f, 0.11f), ((_e510 * _e510) * 0.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.06f + _e514)) * (0.6f + (0.5f * _e501))), _e533, vec3((0.18f + (0.8f * _e507)))) + ((_e533 * 0.5f) * _e544)), _e550, vec3((1f - exp((_e553 * -0.012f)))));
}
fn render_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd: vec3<f32>;
var n_2: vec3<f32>;
var b_3: vec2<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var q_2: vec3<f32>;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: f32;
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
var param_120: vec3<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var w_2: vec2<f32>;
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
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: f32;
var param_155: f32;
var bl: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: i32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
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
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var a2_: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var sn: vec2<f32>;
var in2_: vec2<f32>;
var o: vec2<f32>;
var c4_: vec4<f32>;
var l4_: vec4<f32>;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: f32;
var param_222: vec3<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: f32;
var cs: vec2<f32>;
var param_226: vec2<f32>;
var r_1: vec3<f32>;
var param_227: vec3<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var ff: vec2<f32>;
var e: vec2<f32>;
var param_238: vec2<f32>;
var param_239: vec2<f32>;
var param_240: i32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var cu: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var param_255: f32;
var m: vec4<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var param_258: f32;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: vec3<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var e_1: vec2<f32>;
var param_276: vec2<f32>;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: vec3<f32>;
var phi_6405_: f32;
var phi_6404_: vec3<f32>;
var phi_6403_: f32;
var phi_6402_: f32;
var phi_6459_: f32;
var phi_6451_: vec2<f32>;
var phi_6424_: f32;
var phi_6420_: f32;
var phi_6407_: vec2<f32>;
var phi_6406_: vec2<f32>;
var phi_6838_: vec3<f32>;
var phi_6799_: vec3<f32>;
var phi_6443_: f32;
var phi_6438_: f32;
var phi_6433_: f32;
var phi_6427_: f32;
var phi_6408_: i32;
var phi_7370_: vec3<f32>;
var phi_7320_: i32;
var phi_7372_: vec3<f32>;
var phi_7321_: f32;
var phi_7322_: f32;
var phi_7323_: f32;
var phi_7361_: f32;
var phi_7365_: vec3<f32>;
var phi_7363_: f32;
var phi_7360_: f32;
var phi_7324_: i32;
var phi_8351_: vec3<f32>;
var phi_8349_: f32;
var phi_7342_: f32;
var phi_7333_: f32;
var phi_7327_: f32;
var phi_7326_: f32;
var phi_7325_: i32;
var phi_7358_: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var phi_7328_: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var phi_7334_: f32;
var local_20: f32;
var local_21: f32;
var phi_7338_: f32;
var local_22: f32;
var phi_8034_: vec3<f32>;
var phi_6942_: f32;
var phi_6908_: vec3<f32>;
var phi_6874_: vec2<f32>;
var phi_6798_: vec3<f32>;
var phi_6761_: f32;
var phi_6442_: f32;
var phi_6432_: f32;
var phi_6426_: f32;
var phi_6409_: i32;
var phi_7319_: vec3<f32>;
var phi_7318_: vec3<f32>;
var phi_7293_: i32;
var phi_7693_: f32;
var phi_7296_: i32;
var phi_8178_: f32;
var phi_8141_: vec3<f32>;
var phi_8104_: vec2<f32>;
var phi_8014_: vec3<f32>;
var phi_7308_: vec3<f32>;
var phi_7301_: i32;
var phi_7307_: vec3<f32>;
var phi_7302_: f32;
var phi_7314_: vec3<f32>;
var local_23: vec3<f32>;
var phi_7309_: vec3<f32>;
var phi_6440_: f32;
var phi_6410_: i32;
var phi_7176_: f32;
var phi_7137_: vec3<f32>;
var phi_7101_: f32;
var phi_7044_: f32;
var phi_7012_: f32;
var phi_6979_: f32;
var phi_6724_: f32;
var phi_6695_: vec3<f32>;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var phi_6445_: f32;
var phi_6452_: f32;
var local_28: f32;
var local_29: f32;
var local_30: f32;
var phi_7181_: f32;
var phi_7145_: vec3<f32>;
var phi_7106_: f32;
var phi_7049_: f32;
var phi_7017_: f32;
var phi_6984_: f32;
var phi_6729_: f32;
var phi_6518_: f32;
var phi_6494_: f32;
var phi_6464_: f32;
var phi_6463_: f32;
var phi_6462_: f32;
var phi_6460_: vec2<f32>;
var phi_6465_: f32;
var phi_6567_: vec2<f32>;
var phi_6516_: f32;
var phi_6498_: f32;
var phi_6477_: f32;
var phi_6475_: f32;
var phi_6472_: f32;
var phi_6470_: vec2<f32>;
var phi_6467_: i32;
var phi_6689_: vec3<f32>;
var phi_6487_: f32;
var phi_6484_: f32;
var phi_6550_: f32;
var phi_6488_: f32;
var phi_6502_: i32;
var phi_4302_: bool;
var phi_6510_: f32;
var phi_6506_: i32;
var phi_6683_: vec3<f32>;
var phi_6592_: f32;
var phi_6623_: f32;
var phi_6680_: vec3<f32>;
var phi_6622_: f32;
var phi_6596_: i32;
var phi_6600_: f32;
var phi_6601_: vec3<f32>;
var phi_6602_: vec3<f32>;
var phi_6603_: vec3<f32>;
var phi_6604_: vec3<f32>;
var phi_6605_: vec3<f32>;
var local_31: f32;
var phi_4666_: bool;
var phi_7899_: vec2<f32>;
var phi_7816_: f32;
var phi_7786_: f32;
var phi_7785_: vec2<f32>;
var phi_7684_: f32;
var phi_6700_: vec3<f32>;
var phi_7683_: f32;
var phi_7177_: f32;
var phi_7141_: vec3<f32>;
var phi_7102_: f32;
var phi_7045_: f32;
var phi_7013_: f32;
var phi_6980_: f32;
var phi_6725_: f32;
var phi_6699_: vec3<f32>;
var phi_7175_: f32;
var phi_7136_: vec3<f32>;
var phi_7100_: f32;
var phi_7072_: f32;
var phi_7043_: f32;
var phi_7011_: f32;
var phi_6978_: f32;
var phi_6723_: f32;
var local_32: f32;
var local_33: f32;
var phi_6795_: vec3<f32>;
var phi_6757_: i32;
var local_34: f32;
var phi_7037_: f32;
var phi_7039_: f32;
var phi_7075_: f32;
var phi_7081_: f32;
var phi_7205_: vec3<f32>;
var phi_7086_: i32;
var phi_7290_: vec2<f32>;
var phi_7204_: vec3<f32>;
var phi_7087_: i32;
var phi_7284_: f32;
var phi_7287_: f32;
var phi_7091_: f32;
var local_35: vec3<f32>;
var phi_7206_: f32;
var phi_5207_: bool;
var phi_5208_: bool;
var phi_7222_: f32;
var phi_7224_: vec3<f32>;
var phi_7230_: vec3<f32>;
var phi_7254_: vec3<f32>;
var local_36: f32;
var local_37: f32;
var local_38: f32;
var local_39: f32;
var phi_6794_: vec3<f32>;
var phi_6790_: i32;
var local_40: vec3<f32>;
var local_41: vec3<f32>;
var phi_6831_: vec3<f32>;
var phi_6830_: i32;
var local_42: vec2<f32>;
var local_43: vec2<f32>;
var local_44: vec3<f32>;
var local_45: vec3<f32>;
var local_46: vec2<f32>;
var local_47: f32;
var local_48: vec3<f32>;
var local_49: f32;
var local_50: f32;
var phi_8033_: vec3<f32>;
var local_51: f32;
var local_52: f32;
var local_53: f32;
var local_54: vec3<f32>;
var local_55: vec3<f32>;
var local_56: vec3<f32>;
var local_57: vec3<f32>;
var local_58: f32;
var local_59: f32;
var local_60: f32;
var local_61: f32;
var local_62: vec3<f32>;
var local_63: vec3<f32>;
var local_64: vec3<f32>;
var local_65: f32;
var local_66: f32;
var local_67: f32;
var local_68: f32;
var local_69: f32;
var local_70: f32;
var local_71: f32;
var local_72: vec3<f32>;
var local_73: vec2<f32>;
var local_74: vec3<f32>;
var local_75: vec3<f32>;
var local_76: f32;
var local_77: f32;
var local_78: f32;
var local_79: f32;
var local_80: f32;
var local_81: f32;
var local_82: f32;
var local_83: vec3<f32>;
var local_84: f32;
var local_85: vec3<f32>;
var local_86: vec2<f32>;
var local_87: vec3<f32>;
var local_88: vec3<f32>;
var local_89: vec3<f32>;
var local_90: vec3<f32>;
var local_91: vec3<f32>;
var local_92: vec3<f32>;
var local_93: f32;
var local_94: f32;
var local_95: vec2<f32>;
var local_96: f32;
var local_97: f32;
var local_98: f32;
var local_99: f32;
var local_100: f32;
var local_101: vec2<f32>;
var local_102: vec3<f32>;
var local_103: f32;
var local_104: vec3<f32>;
var local_105: vec3<f32>;
var local_106: f32;
var local_107: f32;
var local_108: vec3<f32>;
var local_109: vec3<f32>;
var local_110: vec3<f32>;
var local_111: vec3<f32>;
var local_112: vec3<f32>;
var local_113: vec3<f32>;
var local_114: vec3<f32>;
var local_115: vec3<f32>;
var local_116: vec3<f32>;
let _e692 = given.uVar;
mbB = (_e692 > 0.5f);
let _e696 = given.uOwn[4i];
let _e699 = given.uOwn[0i];
mbNi = max(-(_e699), 0f);
let _e704 = given.uOwn[5i];
mbSn = max(_e704, 0f);
mbMo = max(-(_e704), 0f);
let _e709 = given.uPad;
let _e713 = given.uLevel;
mbDay = (((0.95f + (0.3f * _e709)) + (0.1f * _e713)) * (1f + (select(0.35f, 0.9f, (_e699 < 0f)) * _e699)));
let _e723 = given.uOwn[1i];
mbMe = mix(vec3<f32>(0.9f, 0.55f, 0.19f), select(vec3<f32>(0.95f, 0.94f, 0.9f), vec3<f32>(0.15f, 0.17f, 0.21f), vec3((_e723 < 0f))), vec3(abs(_e723)));
let _e730 = mbB;
mbN = select(52f, 60f, _e730);
let _e732 = mbN;
mbDt = (6.2831855f / _e732);
let _e734 = mbB;
mbSu = select(1.25f, 2f, _e734);
mbAt = 2.618f;
let _e737 = given.uTime;
let _e740 = given.uTravel;
mbRot = (6.2831855f * fract(((_e737 * 0.0012f) + (_e740 * 0.004f))));
let _e747 = given.uOwn[2i];
let _e754 = given.uOwn[3i];
mbTp = ((2.2f + (select(0.8f, 0.5f, (_e747 < 0f)) * _e747)) + (select(0.6f, 0.2f, (_e754 < 0f)) * _e754));
let _e763 = (_e696 < 0f);
let _e766 = ((0.3f + (0.03f * sin((_e737 * 0.05f)))) + (select(-0.15f, 0.75f, _e763) * _e696));
let _e771 = given.uSpace;
let _e773 = (2f * (_e771 - 0.5f));
let _e775 = mbB;
if _e775 {
phi_6405_ = (_e773 + 18f);
phi_6404_ = vec3<f32>(-0.3f, 0.3f, -12.8f);
phi_6403_ = (0.57f + (select(0.4f, 0.13f, _e763) * _e696));
phi_6402_ = (_e766 - 0.7f);
} else {
let _e783 = given.uOwn[7i];
phi_6405_ = (22f + _e773);
phi_6404_ = vec3<f32>(0.6f, 7.2f, -6f);
phi_6403_ = ((0.33f + (select(0.28f, 0.12f, _e763) * _e696)) - (0.13f * max(_e783, 0f)));
phi_6402_ = _e766;
}
let _e788 = phi_6405_;
let _e790 = phi_6404_;
let _e792 = phi_6403_;
let _e794 = phi_6402_;
let _e796 = cos(_e792);
let _e802 = vec3<f32>((sin(_e794) * _e796), -(sin(_e792)), (cos(_e794) * _e796));
let _e804 = (_e790 - (_e802 * _e788));
ro = _e804;
let _e806 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e802));
let _e810 = (*p_4)[0u];
let _e814 = (*p_4)[1u];
let _e817 = normalize((((_e802 * 1.28f) + (_e806 * _e810)) + (cross(_e802, _e806) * _e814)));
let _e820 = given.uRes[1u];
mbPx = (0.78f / _e820);
let _e825 = (_e817 + (step(abs(_e817), vec3<f32>(0.0001f, 0.0001f, 0.0001f)) * 0.0002f));
rd = _e825;
n_2 = vec3<f32>(0f, 1f, 0f);
let _e828 = given.uKind[4i];
let _e829 = mix(vec3<f32>(1f, 0.9f, 0.7f), _e828, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e833 = ro[0u];
let _e835 = rd[0u];
let _e837 = rd[1u];
let _e838 = min(_e837, -0.001f);
let _e839 = (1f / _e838);
let _e841 = ro[1u];
let _e843 = (-(_e841) * _e839);
let _e846 = given.uOwn[7i];
let _e847 = max(_e846, 0f);
let _e851 = ro[2u];
let _e854 = rd[2u];
let _e856 = (((4f + (260f * _e847)) - _e851) / max(_e854, 0.001f));
let _e857 = mbB;
phi_6459_ = -0.752f;
phi_6451_ = vec2<f32>(-0.125f, 0.647f);
phi_6424_ = _e835;
phi_6420_ = _e833;
phi_6407_ = _e804.zy;
phi_6406_ = _e825.zy;
if _e857 {
let _e860 = ro[1u];
let _e861 = rd[1u];
phi_6459_ = 0.647f;
phi_6451_ = vec2<f32>(-0.752f, -0.125f);
phi_6424_ = _e861;
phi_6420_ = _e860;
phi_6407_ = _e804.xz;
phi_6406_ = _e825.xz;
}
let _e863 = phi_6459_;
let _e865 = phi_6451_;
let _e867 = phi_6424_;
let _e869 = phi_6420_;
let _e871 = phi_6407_;
let _e873 = phi_6406_;
let _e874 = dot(_e873, _e873);
let _e875 = dot(_e871, _e873);
let _e876 = dot(_e871, _e871);
let _e877 = (_e875 * _e875);
let _e880 = (_e877 - (_e874 * (_e876 - 100f)));
let _e881 = mbTp;
let _e883 = mbTp;
let _e888 = (_e877 - (_e874 * (_e876 - ((10f + _e881) * (10f + _e883)))));
let _e889 = mbB;
phi_6838_ = vec3<f32>(0f, 0f, 0f);
phi_6799_ = vec3<f32>(0f, 0f, 0f);
phi_6443_ = 0f;
phi_6438_ = 0f;
phi_6433_ = f32();
phi_6427_ = f32();
phi_6408_ = select(0i, 1i, !(_e889));
loop {
let _e893 = phi_6838_;
let _e895 = phi_6799_;
let _e897 = phi_6443_;
let _e899 = phi_6438_;
let _e901 = phi_6433_;
let _e903 = phi_6427_;
let _e905 = phi_6408_;
local_74 = _e895;
local_77 = _e897;
local_79 = _e901;
local_81 = _e903;
local_25 = _e899;
local_30 = _e899;
local_33 = _e899;
local_51 = _e899;
local_52 = _e899;
local_53 = _e899;
local_55 = _e893;
if (_e905 > 0i) {
let _e907 = (*p_4);
b_3 = (_e907 - vec2<f32>(-0.5f, 0.36f));
let _e910 = b_3[1u];
let _e913 = b_3[0u];
b_3[0u] = (_e913 + (0.35f * _e910));
let _e915 = b_3[0u];
param_85 = (abs(_e915) - 0.26f);
param_86 = 0.03f;
let _e918 = mbIn_f((&param_85), (&param_86));
let _e919 = b_3[1u];
param_87 = (abs(_e919) - 0.2f);
param_88 = 0.03f;
let _e922 = mbIn_f((&param_87), (&param_88));
let _e924 = b_3[0u];
param_89 = 0.004f;
param_90 = 0.016f;
param_91 = abs(_e924);
let _e926 = mbUp_f((&param_89), (&param_90), (&param_91));
let _e928 = b_3[1u];
param_92 = 0.004f;
param_93 = 0.016f;
param_94 = abs((_e928 - 0.03f));
let _e931 = mbUp_f((&param_92), (&param_93), (&param_94));
param_95 = -0.9f;
param_96 = 0.7f;
let _e933 = (*p_4)[0u];
param_97 = _e933;
let _e934 = mbUp_f((&param_95), (&param_96), (&param_97));
let _e937 = mbDay;
let _e941 = mbDay;
let _e948 = select(0i, 1i, (_e847 > 0f));
phi_7370_ = ((mix(vec3<f32>(0.3f, 0.265f, 0.225f), vec3<f32>(0.21f, 0.185f, 0.16f), vec3(_e934)) * (_e937 + 0.03f)) + (((vec3<f32>(0.34f, 0.29f, 0.21f) * (((_e918 * _e922) * _e926) * _e931)) * _e941) * (0.5f + (0.9f * _e709))));
phi_7320_ = _e948;
loop {
let _e950 = phi_7370_;
let _e952 = phi_7320_;
local_63 = _e950;
if (_e952 > 0i) {
let _e954 = rd[1u];
if (_e954 < -0.012f) {
let _e956 = ro[1u];
let _e961 = ro[1u];
param_98 = (_e804 + (_e825 * ((4.9f - _e956) * _e839)));
param_99 = _e825;
param_100 = ((4.9f - _e961) * _e839);
let _e964 = mbWa_f((&param_98), (&param_99), (&param_100));
phi_7372_ = _e964;
} else {
param_101 = _e825;
let _e965 = mbSky_f((&param_101));
phi_7372_ = _e965;
}
let _e967 = phi_7372_;
local_62 = mix(_e950, _e967, vec3(_e847));
continue;
} else {
break;
}
continuing {
let _e3046 = local_62;
phi_7370_ = _e3046;
phi_7320_ = (_e952 - 1i);
}
}
if (_e888 > 0f) {
phi_7321_ = max(((-(_e875) - sqrt(_e888)) / _e874), 0f);
} else {
phi_7321_ = 1f;
}
let _e978 = phi_7321_;
let _e979 = (_e880 > 0f);
local_61 = _e978;
if _e979 {
phi_7322_ = ((-(_e875) - sqrt(_e880)) / _e874);
} else {
phi_7322_ = ((-(_e875) + sqrt(max(_e888, 0f))) / _e874);
}
let _e990 = phi_7322_;
if _e979 {
let _e992 = mbPx;
phi_7323_ = clamp(((_e880 / _e877) / (_e992 * 0.4f)), 0f, 1f);
} else {
phi_7323_ = 0f;
}
let _e997 = phi_7323_;
phi_7361_ = _e990;
if (_e888 <= 0f) {
phi_7361_ = 0f;
}
let _e1000 = phi_7361_;
let _e3055 = local_63;
phi_7365_ = _e3055;
phi_7363_ = _e997;
phi_7360_ = _e1000;
phi_7324_ = _e948;
loop {
let _e1002 = phi_7365_;
let _e1004 = phi_7363_;
let _e1006 = phi_7360_;
let _e1008 = phi_7324_;
local_57 = _e1002;
local_58 = _e1004;
local_60 = _e1006;
if (_e1008 > 0i) {
let _e1010 = ro[1u];
let _e1012 = ((4.9f - _e1010) * _e839);
param_102 = -0.03f;
param_103 = 0.03f;
param_104 = (_e1006 - _e1012);
let _e1014 = mbUp_f((&param_102), (&param_103), (&param_104));
let _e1016 = rd[1u];
let _e1020 = (((_e847 * _e1014) * step(_e1016, -0.012f)) * step(0f, _e880));
q_2 = (_e804 + (_e825 * _e1012));
let _e1026 = q_2[2u];
let _e1029 = max((-8.5f - _e1026), 0f);
local_65 = (_e1004 * (1f - _e1020));
phi_8351_ = _e1002;
phi_8349_ = _e1006;
if (_e1020 > 0f) {
let _e1034 = mbMe;
let _e1043 = mbDay;
let _e1045 = q_2[2u];
let _e1050 = q_2[0u];
param_105 = 0.02f;
param_106 = 0.12f;
param_107 = abs(((-8.78f - _e1045) - (0.05f * sin(((_e737 * 0.4f) + _e1050)))));
let _e1056 = mbOf_f((&param_105), (&param_106), (&param_107));
phi_8351_ = (mix(_e1002, (_e1002 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1034 * 0.5f))), vec3(((0.75f * exp((_e1029 * -0.4f))) * _e847))) + vec3((((0.25f * _e847) * _e1043) * _e1056)));
phi_8349_ = min(_e1006, (_e1012 + 0.02f));
}
let _e1063 = phi_8351_;
let _e1065 = phi_8349_;
local_64 = _e1063;
local_66 = _e1065;
continue;
} else {
break;
}
continuing {
let _e3057 = local_64;
phi_7365_ = _e3057;
let _e3060 = local_65;
phi_7363_ = _e3060;
let _e3063 = local_66;
phi_7360_ = _e3063;
phi_7324_ = (_e1008 - 1i);
}
}
let _e1067 = ro[1u];
phi_7342_ = 0f;
phi_7333_ = 0f;
phi_7327_ = 0f;
phi_7326_ = ((4.9f - _e1067) * _e839);
phi_7325_ = 0i;
loop {
let _e1071 = phi_7342_;
let _e1073 = phi_7333_;
let _e1075 = phi_7327_;
let _e1077 = phi_7326_;
let _e1079 = phi_7325_;
local_14 = _e1077;
local_15 = _e1077;
local_16 = _e1075;
local_17 = _e1075;
local_18 = _e1073;
local_19 = _e1075;
local_20 = _e1075;
local_21 = _e1075;
local_22 = _e1071;
if (_e1079 < 3i) {
q_2 = (_e804 + (_e825 * _e1077));
let _e1084 = q_2[2u];
let _e1086 = ((_e1084 + 14.7f) * 0.21739131f);
let _e1088 = q_2[0u];
let _e1089 = mbSu;
let _e1092 = floor(((_e1088 / _e1089) + 0.5f));
let _e1100 = given.uBands[i32(clamp(floor(((_e1092 + 13f) * 0.6f)), 0f, 15f))];
local_67 = _e1100;
local_69 = _e1092;
phi_7358_ = 0f;
if ((_e1086 > -0.2f) && (_e1086 < 1.4f)) {
let _e1104 = mbAt;
let _e1105 = mbRot;
let _e1107 = mbDt;
let _e1108 = ((_e1104 - _e1105) / _e1107);
let _e1109 = floor(_e1108);
let _e1111 = ((_e1108 - _e1109) - 0.5f);
param_108 = vec2<f32>(_e1109, _e1092);
mbAt0_f((&param_108));
let _e1113 = mbEx;
let _e1114 = mbTw;
param_109 = -0.5f;
param_110 = 0.25f;
param_111 = _e1111;
let _e1117 = mbUp_f((&param_109), (&param_110), (&param_111));
param_112 = 0.3f;
param_113 = 0.5f;
param_114 = _e1111;
let _e1119 = mbOf_f((&param_112), (&param_113), (&param_114));
phi_7358_ = (((((_e1113 * select(0.6f, 1f, _e1114)) * _e1117) * _e1119) * (0.3f + (0.4f * _e1100))) + (0.12f * _e1100));
}
let _e1127 = phi_7358_;
let _e1128 = clamp(_e1086, 0f, 1f);
let _e1132 = ro[1u];
local_68 = _e1127;
local_70 = (((4.9f + ((_e1127 * _e1128) * _e1128)) - _e1132) * _e839);
continue;
} else {
break;
}
continuing {
let _e3069 = local_67;
phi_7342_ = _e3069;
let _e3072 = local_68;
phi_7333_ = _e3072;
let _e3075 = local_69;
phi_7327_ = _e3075;
let _e3078 = local_70;
phi_7326_ = _e3078;
phi_7325_ = (_e1079 + 1i);
}
}
let _e1137 = local_14;
q_2 = (_e804 + (_e825 * _e1137));
let _e1140 = mbPx;
let _e1142 = local_15;
let _e1143 = (_e1142 * _e1140);
let _e1145 = q_2[2u];
let _e1146 = (_e1145 + 14.7f);
let _e1147 = (_e1146 * 0.21739131f);
let _e1149 = q_2[0u];
let _e1150 = mbSu;
let _e1152 = local_16;
let _e1154 = (_e1149 - (_e1152 * _e1150));
if (_e1147 < 0f) {
let _e1156 = mbSu;
phi_7328_ = _e1156;
} else {
let _e1157 = mbSu;
phi_7328_ = (_e1157 * mix(0.45f, 0.3f, clamp(_e1147, 0f, 1f)));
}
let _e1162 = phi_7328_;
let _e1163 = (_e1154 / _e1162);
param_115 = (abs(_e1154) - _e1162);
param_116 = _e1143;
let _e1167 = mbIn_f((&param_115), (&param_116));
param_117 = ((_e1147 - 1f) * 1.8f);
param_118 = _e1143;
let _e1171 = mbIn_f((&param_117), (&param_118));
let _e1173 = rd[1u];
let _e1175 = ((((1f - _e847) * _e1167) * _e1171) * step(_e1173, -0.02f));
local_59 = _e1175;
phi_8034_ = _e893;
if (_e1175 > 0f) {
let _e1179 = local_17;
param_119 = (_e1179 + 3f);
let _e1181 = hash11_f((&param_119));
let _e1186 = local_18;
let _e1188 = clamp(_e1147, 0f, 1f);
param_120 = reflect(_e825, normalize(vec3<f32>(((0.1f * _e1163) + (0.05f * (_e1181 - 0.5f))), 1f, ((-1.3f * _e1186) * _e1188))));
let _e1193 = mbRm_f((&param_120));
let _e1196 = local_19;
let _e1199 = q_2[2u];
param_121 = vec2<f32>(((_e1154 * 50f) + (_e1196 * 9f)), (_e1199 * 0.6f));
let _e1202 = noise_f((&param_121));
let _e1206 = mbDay;
param_122 = -0.3f;
param_123 = 1f;
param_124 = _e1147;
let _e1211 = mbUp_f((&param_122), (&param_123), (&param_124));
let _e1215 = mbDay;
param_125 = 0f;
param_126 = 0.16f;
param_127 = abs((_e1163 + 0.85f));
let _e1222 = mbOf_f((&param_125), (&param_126), (&param_127));
if (_e1147 > 0f) {
param_128 = 0.75f;
param_129 = 1f;
param_130 = _e1163;
let _e1228 = mbUp_f((&param_128), (&param_129), (&param_130));
phi_7334_ = (1f - (0.6f * _e1228));
} else {
phi_7334_ = 1f;
}
let _e1232 = phi_7334_;
let _e1235 = given.uHits;
let _e1236 = (_e1147 - _e1235);
let _e1238 = (_e1147 - 0.8f);
let _e1241 = local_20;
let _e1245 = (abs(_e1241) - (9f * (1f - _e1235)));
let _e1257 = local_21;
if (_e1257 == 0f) {
phi_7338_ = ((2f * _e1235) * exp(((_e1236 * -6f) * (_e1236 * 6f))));
} else {
phi_7338_ = 0f;
}
let _e1265 = phi_7338_;
let _e1267 = local_22;
param_131 = 0.2f;
param_132 = 0.9f;
param_133 = abs(_e1163);
let _e1276 = mbOf_f((&param_131), (&param_132), (&param_133));
let _e1280 = q_2[0u];
let _e1285 = q_2[2u];
let _e1287 = vec2<f32>(((fract((_e1280 * 0.20833f)) - 0.5f) * 4.8f), (_e1285 + 16.1f));
w_2 = _e1287;
let _e1288 = length(_e1287);
let _e1289 = mbDay;
let _e1292 = w_2[1u];
let _e1295 = w_2[0u];
param_134 = 0.3f;
param_135 = 0.5f;
param_136 = _e1288;
let _e1299 = mbUp_f((&param_134), (&param_135), (&param_136));
let _e1304 = w_2;
param_137 = 0.05f;
param_138 = (0.08f + _e1143);
param_139 = abs(dot(_e1304, vec2<f32>(0.8f, 0.6f)));
let _e1307 = mbUp_f((&param_137), (&param_138), (&param_139));
param_140 = (0.5f - (_e1143 * 1.5f));
param_141 = 0.5f;
param_142 = _e1288;
let _e1311 = mbOf_f((&param_140), (&param_141), (&param_142));
phi_8034_ = mix((((((vec3<f32>(0.6f, 0.66f, 0.74f) * ((_e1193 * (0.6f + (0.6f * _e1202))) + vec3((0.06f * _e1206)))) * (0.45f + (0.75f * _e1211))) + ((((vec3<f32>(1f, 0.95f, 0.86f) * _e1215) * (0.3f + (0.5f * _e1188))) * _e1222) * step(0f, _e1147))) * _e1232) + (((((_e829 * _e1235) * exp(((-(_e1245) * _e1245) * 0.4f))) * 1.3f) * clamp((_e1146 * 0.43478262f), 0f, 1f)) + ((_e829 * (_e1265 + ((0.5f * _e1267) * exp(((_e1238 * -3f) * (_e1238 * 3f)))))) * _e1276))), (((vec3<f32>(0.75f, 0.52f, 0.22f) * _e1289) * (0.25f + ((0.5f * clamp(((0.5f + _e1292) - _e1295), 0f, 1f)) * _e1299))) * _e1307), vec3(_e1311));
}
let _e1315 = phi_8034_;
local_56 = _e1315;
continue;
} else {
break;
}
continuing {
let _e3027 = local_56;
phi_6838_ = _e3027;
let _e3030 = local_57;
phi_6799_ = _e3030;
let _e3033 = local_58;
phi_6443_ = _e3033;
let _e3036 = local_59;
phi_6438_ = _e3036;
let _e3039 = local_60;
phi_6433_ = _e3039;
let _e3042 = local_61;
phi_6427_ = _e3042;
phi_6408_ = (_e905 - 1i);
}
}
let _e1317 = mbB;
phi_6942_ = 0f;
phi_6908_ = vec3<f32>(0f, 0f, 0f);
phi_6874_ = vec2<f32>(99f, 99f);
let _e3105 = local_74;
phi_6798_ = _e3105;
phi_6761_ = 0f;
let _e3113 = local_77;
phi_6442_ = _e3113;
let _e3118 = local_79;
phi_6432_ = _e3118;
let _e3123 = local_81;
phi_6426_ = _e3123;
phi_6409_ = select(0i, 1i, _e1317);
loop {
let _e1320 = phi_6942_;
let _e1322 = phi_6908_;
let _e1324 = phi_6874_;
let _e1326 = phi_6798_;
let _e1328 = phi_6761_;
let _e1330 = phi_6442_;
let _e1332 = phi_6432_;
let _e1334 = phi_6426_;
let _e1336 = phi_6409_;
local_24 = _e1330;
local_26 = _e1332;
local_27 = _e1332;
local_28 = _e1332;
local_29 = _e1334;
local_93 = _e1332;
local_94 = _e1334;
local_32 = _e1330;
local_109 = _e1326;
local_34 = _e1332;
local_36 = _e1330;
local_37 = _e1330;
local_38 = _e1330;
local_39 = _e1328;
local_42 = _e1324;
local_43 = _e1324;
local_44 = _e1322;
local_45 = _e1322;
local_46 = _e1324;
local_47 = _e1320;
local_48 = _e1322;
local_49 = _e1320;
local_50 = _e1320;
if (_e1336 > 0i) {
let _e1338 = mbTp;
let _e1342 = (_e843 >= _e856);
local_80 = min(_e843, _e856);
local_82 = (_e843 + (_e1338 * _e839));
phi_7319_ = _e1326;
if _e1342 {
q_2 = (_e804 + (_e825 * _e856));
param_143 = 0.12f;
let _e1345 = rot_f((&param_143));
let _e1346 = q_2;
w_2 = (_e1345 * (_e1346.xy - vec2<f32>(-5f, 2f)));
let _e1357 = w_2[0u];
w_2[0u] = (_e1357 / (0.35f + (0.65f * abs(cos(((_e740 * 0.05f) + 0.4f))))));
let _e1359 = w_2[0u];
let _e1363 = w_2[1u];
let _e1369 = w_2[0u];
let _e1370 = w_2[1u];
let _e1379 = mbDay;
let _e1384 = q_2[0u];
let _e1387 = q_2[1u];
param_144 = 1.5f;
param_145 = 4.5f;
param_146 = abs(((_e1384 + 5f) + (0.6f * _e1387)));
let _e1391 = mbOf_f((&param_144), (&param_145), (&param_146));
param_147 = -0.12f;
param_148 = 0.12f;
param_149 = min((abs((length(vec2<f32>((abs(_e1359) - 0.8f), _e1363)) - 0.5f)) - 0.28f), (length(vec2<f32>(_e1369, max((abs((_e1370 + 1.2f)) - 1.2f), 0f))) - 0.2f));
let _e1393 = mbUp_f((&param_147), (&param_148), (&param_149));
param_150 = 0f;
param_151 = 1.2f;
let _e1397 = q_2[1u];
param_152 = _e1397;
let _e1398 = mbUp_f((&param_150), (&param_151), (&param_152));
phi_7319_ = (((vec3<f32>(0.125f, 0.064f, 0.037f) * _e1379) * (0.3f + (((1.4f + (0.9f * _e709)) * _e1391) * _e1393))) * (0.3f + (0.7f * _e1398)));
}
let _e1403 = phi_7319_;
let _e1404 = _e804.xz;
let _e1405 = _e825.xz;
let _e1408 = length((_e1404 + (_e1405 * _e843)));
let _e1409 = (_e847 > 0f);
local_76 = _e1408;
phi_7318_ = _e1403;
phi_7293_ = select(0i, 1i, (_e1409 && _e1342));
loop {
let _e1413 = phi_7318_;
let _e1415 = phi_7293_;
local_87 = _e1413;
if (_e1415 > 0i) {
param_153 = _e825;
let _e1417 = mbSky_f((&param_153));
local_83 = mix(_e1413, _e1417, vec3(_e847));
continue;
} else {
break;
}
continuing {
let _e3130 = local_83;
phi_7318_ = _e3130;
phi_7293_ = (_e1415 - 1i);
}
}
let _e1421 = (_e843 < _e856);
phi_7693_ = _e1330;
if _e1421 {
let _e1423 = mbPx;
param_154 = (_e1408 - 16f);
param_155 = (_e843 * _e1423);
let _e1425 = mbIn_f((&param_154), (&param_155));
phi_7693_ = _e1425;
}
let _e1427 = phi_7693_;
local_78 = _e1427;
phi_7296_ = select(0i, 1i, (_e1421 && (_e1408 > 15.3f)));
phi_8178_ = _e1320;
phi_8141_ = _e1322;
phi_8104_ = _e1324;
let _e3145 = local_87;
phi_8014_ = _e3145;
loop {
let _e1432 = phi_7296_;
let _e1434 = phi_8178_;
let _e1436 = phi_8141_;
let _e1438 = phi_8104_;
let _e1440 = phi_8014_;
local_71 = _e1434;
local_72 = _e1436;
local_73 = _e1438;
local_75 = _e1440;
if (_e1432 > 0i) {
let _e1442 = (_e843 - _e839);
let _e1444 = (_e804 + (_e825 * _e1442));
q_2 = _e1444;
let _e1445 = _e1444.xz;
let _e1447 = (_e1445 + vec2<f32>(11.5352f, 24.4228f));
bl = _e1447;
param_156 = -0.5f;
param_157 = 0.5f;
param_158 = (length((_e1445 + vec2<f32>(-1.162f, -0.193f))) - 16f);
let _e1451 = mbUp_f((&param_156), (&param_157), (&param_158));
param_159 = 0.1f;
param_160 = 0.35f;
param_161 = abs((length(_e1447) - 7f));
let _e1456 = mbOf_f((&param_159), (&param_160), (&param_161));
let _e1459 = bl[0u];
let _e1461 = bl[1u];
param_162 = 6.1f;
param_163 = 6.4f;
let _e1465 = bl[1u];
param_164 = _e1465;
let _e1466 = mbOf_f((&param_162), (&param_163), (&param_164));
let _e1469 = (_e1451 * (1f - ((((1f - _e847) * _e1456) * step(0f, min(_e1459, _e1461))) * _e1466)));
let _e1470 = q_2;
let _e1472 = (_e1470.xz + vec2<f32>(-0.4067f, -0.06755f));
w_2 = _e1472;
let _e1476 = (_e804 + (_e825 * (_e843 - (0.32f / _e838))));
q_2 = _e1476;
let _e1478 = (_e1476.xz + vec2<f32>(-0.23239999f, -0.0386f));
q_2[0u] = _e1478.x;
q_2[2u] = _e1478.y;
let _e1483 = q_2[0u];
let _e1484 = q_2[2u];
let _e1491 = clamp(floor((((atan2(_e1483, -(_e1484)) + 0.08f) * 3.1746032f) + 0.5f)), -2f, 2f);
let _e1492 = (_e1491 * 0.315f);
let _e1493 = (_e1492 - 0.08f);
let _e1498 = (vec2<f32>(sin(_e1493), -(cos(_e1493))) * 18.1f);
let _e1501 = mbRot;
let _e1503 = mbDt;
let _e1506 = (fract((((_e1492 - 1.6507964f) - _e1501) / _e1503)) - 0.5f);
mbWt = ((_e1492 + 1.4907963f) + (_e1506 * 0.69813174f));
let _e1510 = q_2[2u];
let _e1512 = q_2[0u];
let _e1515 = q_2[0u];
let _e1517 = q_2[2u];
let _e1526 = q_2[2u];
let _e1528 = q_2[0u];
let _e1533 = mbPx;
let _e1542 = mbDay;
param_165 = 1.7f;
param_166 = 2.45f;
param_167 = length((_e1472 - _e1498));
let _e1547 = mbUp_f((&param_165), (&param_166), (&param_167));
local_86 = _e1498;
phi_7308_ = ((mix(vec3<f32>(0.07f, 0.034f, 0.018f), vec3<f32>(0.17f, 0.08f, 0.04f), vec3(((0.5f + (0.3f * sin((((_e1510 * 4f) + (_e1512 * 0.4f)) + (2f * sin(((_e1515 * 0.23f) + (_e1517 * 0.7f)))))))) + ((0.2f * sin(((_e1526 * 9f) + (_e1528 * 0.9f)))) * clamp((1.6f - ((_e1442 * _e1533) * 30f)), 0f, 1f))))) * _e1542) * (0.25f + ((1.2f * _e1469) * _e1547)));
phi_7301_ = select(0i, 1i, _e1409);
loop {
let _e1553 = phi_7308_;
let _e1555 = phi_7301_;
local_90 = _e1553;
if (_e1555 > 0i) {
let _e1557 = q_2;
param_168 = _e1557;
param_169 = _e825;
param_170 = _e1442;
let _e1558 = mbWa_f((&param_168), (&param_169), (&param_170));
let _e1562 = w_2;
param_171 = 1.6f;
param_172 = 2.9f;
param_173 = length((_e1562 - _e1498));
let _e1565 = mbUp_f((&param_171), (&param_172), (&param_173));
local_89 = mix(_e1553, ((_e1558 * (0.4f + (0.6f * _e1469))) * (0.55f + (0.45f * _e1565))), vec3(_e847));
continue;
} else {
break;
}
continuing {
let _e3150 = local_89;
phi_7308_ = _e3150;
phi_7301_ = (_e1555 - 1i);
}
}
let _e1573 = i32((_e1491 + 2f));
param_174 = _e1573;
let _e1574 = mbLv_f((&param_174));
let _e1577 = given.uKind[_e1573];
local_84 = _e1574;
local_85 = _e1577;
let _e3154 = local_90;
phi_7307_ = _e3154;
phi_7302_ = 0f;
loop {
let _e1579 = phi_7307_;
let _e1581 = phi_7302_;
local_23 = _e1579;
local_92 = _e1579;
if (_e1581 < 2f) {
let _e1586 = (_e843 - (_e839 * (0.6f - (0.28f * _e1581))));
let _e1587 = mbPx;
let _e1590 = (_e804 + (_e825 * _e1586));
q_2 = _e1590;
let _e1591 = _e1590.xz;
let _e1592 = (_e1591 - _e1498);
w_2 = _e1592;
let _e1593 = length(_e1592);
let _e1596 = w_2[1u];
let _e1598 = w_2[0u];
let _e1601 = mbWt;
let _e1610 = (((_e1593 - 1.95f) - (0.55f * smoothstep(0.05f, 0.95f, (0.5f + (0.5f * cos(((atan2(_e1596, (_e1598 + 0.00001f)) - _e1601) * 9f))))))) * 0.75f);
let _e1613 = (dot(_e1592, vec2<f32>(-0.986f, -0.164f)) / max(_e1593, 0.1f));
param_175 = -0.3f;
param_176 = 0.3f;
param_177 = (length((_e1591 + vec2<f32>(-0.4067f, -0.06755f))) - 16f);
let _e1617 = mbUp_f((&param_175), (&param_176), (&param_177));
let _e1618 = mbMe;
phi_7314_ = (_e1618 * 0.1f);
if (_e1581 > 0.5f) {
let _e1621 = mbMe;
param_178 = 0.02f;
param_179 = 0.1f;
param_180 = abs((_e1610 + 0.08f));
let _e1631 = mbOf_f((&param_178), (&param_179), (&param_180));
let _e1637 = given.uDrone;
phi_7314_ = ((_e1621 * (0.25f + (_e1617 * ((((0.5f + ((0.3f * _e1613) * _e1613)) + (0.12f * sin((_e1593 * 40f)))) + ((0.7f * _e1631) * clamp(_e1613, 0f, 1f))) + (((0.4f * _e1637) * _e1613) * _e1613))))) + ((_e1577 * _e1574) * 0.3f));
}
let _e1649 = phi_7314_;
let _e1650 = mbDay;
param_181 = _e1610;
param_182 = (_e1586 * _e1587);
let _e1652 = mbIn_f((&param_181), (&param_182));
local_91 = mix(_e1579, (_e1649 * _e1650), vec3(_e1652));
continue;
} else {
break;
}
continuing {
let _e3156 = local_91;
phi_7307_ = _e3156;
phi_7302_ = (_e1581 + 1f);
}
}
let _e1657 = (_e843 - (0.25f / _e838));
let _e1658 = mbPx;
let _e1659 = (_e1657 * _e1658);
let _e1661 = (_e804 + (_e825 * _e1657));
q_2 = _e1661;
let _e1663 = (_e1661.xz - _e1498);
w_2 = _e1663;
let _e1664 = length(_e1663);
param_183 = (_e1664 - 1.6f);
param_184 = _e1659;
let _e1666 = mbIn_f((&param_183), (&param_184));
let _e3162 = local_92;
phi_7309_ = _e3162;
if (_e1666 > 0f) {
let _e1668 = mbSn;
let _e1672 = w_2[0u];
let _e1677 = w_2[1u];
param_185 = (abs((_e1664 - 1.46f)) - 0.07f);
param_186 = _e1659;
let _e1691 = mbIn_f((&param_185), (&param_186));
param_187 = (_e1664 - 0.46f);
param_188 = _e1659;
let _e1698 = mbIn_f((&param_187), (&param_188));
param_189 = 0f;
param_190 = 0.09f;
param_191 = abs((_e1664 - 0.5f));
let _e1703 = mbOf_f((&param_189), (&param_190), (&param_191));
let _e1707 = w_2;
let _e1708 = (_e1707 + vec2<f32>(-0.581f, -0.0965f));
w_2 = _e1708;
let _e1709 = mbDay;
param_192 = _e1708;
let _e1711 = mbTr_f((&param_192));
param_193 = 0.2f;
param_194 = 0.42f;
param_195 = length((_e1708 - _e1711));
let _e1714 = mbUp_f((&param_193), (&param_194), (&param_195));
let _e1720 = local_23;
phi_7309_ = mix(_e1720, (((mix(mix((mix(vec3<f32>(0.5f, 0.46f, 0.39f), vec3<f32>(0.8f, 0.85f, 0.92f), vec3(_e1668)) * (0.95f + ((0.08f * sin((_e1672 * 22f))) * sin((_e1677 * 22f))))), (((_e1577 * _e1577) * (0.45f + (0.9f * _e1574))) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e1691)), (vec3<f32>(0.1f, 0.22f, 0.27f) + ((_e1577 * _e1574) * 0.6f)), vec3(_e1698)) * (1f + (0.5f * _e1703))) * _e1709) * (0.3f + (1.05f * _e1714))), vec3(_e1666));
}
let _e1723 = phi_7309_;
let _e1728 = ((_e1404 + (_e1405 * (_e843 - (0.2f / _e838)))) * vec2<f32>(0.0625f, 0.0625f));
w_2 = _e1728;
let _e1729 = mbMe;
let _e1730 = mbDay;
let _e1739 = mbPx;
param_196 = (length(_e1728) - 1f);
param_197 = ((_e843 * _e1739) * 0.06f);
let _e1742 = mbIn_f((&param_196), (&param_197));
local_88 = mix(_e1723, ((_e1729 * _e1730) * (0.2f + (0.6f * clamp(dot(_e1728, vec2<f32>(-0.986f, -0.164f)), 0f, 1f)))), vec3(_e1742));
continue;
} else {
break;
}
continuing {
phi_7296_ = (_e1432 - 1i);
let _e3136 = local_84;
phi_8178_ = _e3136;
let _e3139 = local_85;
phi_8141_ = _e3139;
let _e3142 = local_86;
phi_8104_ = _e3142;
let _e3147 = local_88;
phi_8014_ = _e3147;
}
}
continue;
} else {
break;
}
continuing {
let _e3096 = local_71;
phi_6942_ = _e3096;
let _e3099 = local_72;
phi_6908_ = _e3099;
let _e3102 = local_73;
phi_6874_ = _e3102;
let _e3107 = local_75;
phi_6798_ = _e3107;
let _e3110 = local_76;
phi_6761_ = _e3110;
let _e3115 = local_78;
phi_6442_ = _e3115;
let _e3120 = local_80;
phi_6432_ = _e3120;
let _e3125 = local_82;
phi_6426_ = _e3125;
phi_6409_ = (_e1336 - 1i);
}
}
phi_6440_ = 1f;
phi_6410_ = 0i;
phi_7176_ = 0f;
phi_7137_ = vec3<f32>(0f, 0f, 0f);
phi_7101_ = 0f;
phi_7044_ = 0f;
phi_7012_ = 0f;
phi_6979_ = 0f;
phi_6724_ = 1f;
phi_6695_ = vec3<f32>(0f, 0f, 0f);
loop {
let _e1748 = phi_6440_;
let _e1750 = phi_6410_;
let _e1752 = phi_7176_;
let _e1754 = phi_7137_;
let _e1756 = phi_7101_;
let _e1758 = phi_7044_;
let _e1760 = phi_7012_;
let _e1762 = phi_6979_;
let _e1764 = phi_6724_;
let _e1766 = phi_6695_;
local_41 = _e1766;
phi_7175_ = _e1752;
phi_7136_ = _e1754;
phi_7100_ = _e1756;
phi_7072_ = _e1748;
phi_7043_ = _e1758;
phi_7011_ = _e1760;
phi_6978_ = _e1762;
phi_6723_ = _e1764;
if (_e1750 < 2i) {
a2_ = _e871;
let _e1768 = (_e1750 > 0i);
if _e1768 {
let _e1770 = local_24;
let _e1774 = local_25;
if (((_e1748 * _e1770) < 0.01f) || (_e1774 > 0.98f)) {
phi_7175_ = _e1752;
phi_7136_ = _e1754;
phi_7100_ = _e1756;
phi_7072_ = _e1748;
phi_7043_ = _e1758;
phi_7011_ = _e1760;
phi_6978_ = _e1762;
phi_6723_ = _e1748;
break;
}
let _e1777 = mbLa_f();
let _e1778 = mbEx;
let _e1780 = mbM[3u];
let _e1785 = given.uOwn[6i];
let _e1789 = mbM[3u];
let _e1793 = mbNi;
let _e1796 = mbH[0u];
let _e1800 = given.uCue;
let _e1803 = (_e1778 * ((((0.8f * clamp(_e1780, 0f, 1f)) + ((0.6f * max(-(_e1785), 0f)) * (0.4f + _e1789))) + ((0.5f * _e1793) * _e1796)) + (1.2f * _e1800)));
let _e1805 = local_26;
q_2 = (_e804 + (_e825 * _e1805));
let _e1809 = local_27;
a2_ = (_e871 + (_e873 * _e1809));
let _e1813 = a2_[1u];
let _e1815 = a2_[0u];
let _e1816 = atan2(_e1813, _e1815);
let _e1817 = mbRot;
let _e1819 = mbDt;
let _e1820 = ((_e1816 - _e1817) / _e1819);
let _e1821 = mbB;
if !(_e1821) {
let _e1823 = q_2;
n_2 = normalize(vec3<f32>(0f, _e1823.y, _e1823.z));
}
let _e1829 = mbB;
if _e1829 {
let _e1830 = q_2;
phi_6445_ = length(_e1830.xz);
} else {
let _e1834 = q_2[0u];
let _e1835 = mbSu;
phi_6445_ = ((_e1834 / _e1835) + 0.5f);
}
let _e1839 = phi_6445_;
let _e1840 = n_2;
let _e1841 = dot(_e1840, vec3<f32>(-0.752f, 0.647f, -0.125f));
if (_e1841 < 0.02f) {
phi_7175_ = _e1803;
phi_7136_ = _e1777;
phi_7100_ = _e1820;
phi_7072_ = 1f;
phi_7043_ = _e1841;
phi_7011_ = _e1839;
phi_6978_ = _e1816;
phi_6723_ = _e1748;
break;
}
let _e1843 = a2_;
a2_ = (_e1843 * 1.0005f);
let _e1845 = mbB;
if _e1845 {
phi_6452_ = 0.001f;
} else {
let _e1847 = q_2[0u];
phi_6452_ = _e1847;
}
let _e1849 = phi_6452_;
phi_7181_ = _e1803;
phi_7145_ = _e1777;
phi_7106_ = _e1820;
phi_7049_ = _e1841;
phi_7017_ = _e1839;
phi_6984_ = _e1816;
phi_6729_ = _e1748;
phi_6518_ = 1f;
phi_6494_ = 2.5f;
phi_6464_ = _e863;
phi_6463_ = _e1849;
phi_6462_ = 0.01f;
phi_6460_ = _e865;
} else {
let _e1851 = local_28;
let _e1853 = local_29;
let _e1856 = local_30;
if ((_e1851 <= _e1853) || (_e1856 > 0.98f)) {
phi_7683_ = _e1748;
phi_7177_ = _e1752;
phi_7141_ = _e1754;
phi_7102_ = _e1756;
phi_7045_ = _e1758;
phi_7013_ = _e1760;
phi_6980_ = _e1762;
phi_6725_ = _e1764;
phi_6699_ = _e1766;
continue;
}
phi_7181_ = _e1752;
phi_7145_ = _e1754;
phi_7106_ = _e1756;
phi_7049_ = _e1758;
phi_7017_ = _e1760;
phi_6984_ = _e1762;
phi_6729_ = _e1764;
phi_6518_ = _e1748;
let _e3192 = local_93;
phi_6494_ = _e3192;
phi_6464_ = _e867;
phi_6463_ = _e869;
let _e3197 = local_94;
phi_6462_ = _e3197;
phi_6460_ = _e873;
}
let _e1860 = phi_7181_;
let _e1862 = phi_7145_;
let _e1864 = phi_7106_;
let _e1866 = phi_7049_;
let _e1868 = phi_7017_;
let _e1870 = phi_6984_;
let _e1872 = phi_6729_;
let _e1874 = phi_6518_;
let _e1876 = phi_6494_;
let _e1878 = phi_6464_;
let _e1880 = phi_6463_;
let _e1882 = phi_6462_;
let _e1884 = phi_6460_;
let _e1885 = dot(_e1884, _e1884);
let _e1886 = a2_;
let _e1887 = dot(_e1886, _e1884);
let _e1888 = dot(_e1886, _e1886);
w_2 = (_e1886 + (_e1884 * _e1882));
param_198 = _e1886;
param_199 = _e1884;
let _e1891 = mbCr_f((&param_198), (&param_199));
let _e1893 = select(-1f, 1f, (_e1891 > 0f));
let _e1895 = w_2[1u];
let _e1897 = w_2[0u];
let _e1899 = mbRot;
let _e1901 = mbDt;
let _e1903 = floor(((atan2(_e1895, _e1897) - _e1899) / _e1901));
let _e1905 = mbDt;
let _e1907 = mbRot;
let _e1908 = (((_e1903 + 0.5f) * _e1905) + _e1907);
let _e1910 = mbDt;
let _e1912 = (_e1908 + ((0.5f * _e1893) * _e1910));
let _e1920 = mbDt;
param_200 = (-(_e1893) * _e1920);
let _e1922 = rot_f((&param_200));
let _e1923 = mbB;
if _e1923 {
let _e1924 = w_2;
phi_6465_ = (length(_e1924) * 0.5f);
} else {
let _e1929 = mbSu;
phi_6465_ = (((_e1880 + (_e1878 * _e1882)) / _e1929) + 0.5f);
}
let _e1933 = phi_6465_;
phi_6567_ = vec2<f32>(cos(_e1908), sin(_e1908));
phi_6516_ = _e1874;
phi_6498_ = _e1903;
phi_6477_ = select(-1f, 1f, (_e1878 > 0f));
phi_6475_ = floor(_e1933);
phi_6472_ = _e1882;
phi_6470_ = vec2<f32>(cos(_e1912), sin(_e1912));
phi_6467_ = 0i;
phi_6689_ = _e1766;
loop {
let _e1938 = phi_6567_;
let _e1940 = phi_6516_;
let _e1942 = phi_6498_;
let _e1944 = phi_6477_;
let _e1946 = phi_6475_;
let _e1948 = phi_6472_;
let _e1950 = phi_6470_;
let _e1952 = phi_6467_;
let _e1954 = phi_6689_;
phi_7684_ = _e1940;
phi_6700_ = _e1954;
if (_e1952 < 24i) {
param_201 = _e1884;
param_202 = _e1950;
let _e1956 = mbCr_f((&param_201), (&param_202));
let _e1957 = a2_;
param_203 = _e1957;
param_204 = _e1950;
let _e1958 = mbCr_f((&param_203), (&param_204));
let _e1963 = (-(_e1958) / select(_e1956, 0.00001f, (abs(_e1956) < 0.00001f)));
phi_6487_ = _e1963;
if (_e1963 <= _e1948) {
phi_6487_ = 1000000000f;
}
let _e1966 = phi_6487_;
let _e1967 = mbB;
if _e1967 {
let _e1968 = (_e1887 * _e1887);
let _e1973 = (_e1968 - (_e1885 * (_e1888 - ((4f * _e1946) * _e1946))));
let _e1974 = -(_e1887);
let _e1978 = ((_e1974 - sqrt(max(_e1973, 0f))) / _e1885);
let _e1982 = select(1f, -1f, ((_e1973 > 0f) && (_e1978 > _e1948)));
if (_e1982 < 0f) {
phi_6484_ = _e1978;
} else {
let _e1984 = (_e1946 + 1f);
phi_6484_ = ((_e1974 + sqrt(max((_e1968 - (_e1885 * (_e1888 - ((4f * _e1984) * _e1984)))), 0f))) / _e1885);
}
let _e1995 = phi_6484_;
phi_6550_ = _e1982;
phi_6488_ = _e1995;
} else {
let _e1998 = mbSu;
phi_6550_ = _e1944;
phi_6488_ = ((((_e1946 + (0.5f * _e1944)) * _e1998) - _e1880) / _e1878);
}
let _e2003 = phi_6550_;
let _e2005 = phi_6488_;
let _e2007 = min(min(_e1966, _e2005), _e1876);
let _e2008 = vec2<f32>(_e1942, _e1946);
param_205 = _e2008;
mbAt0_f((&param_205));
let _e2009 = mbEx;
local_98 = _e2003;
local_100 = _e2007;
phi_6502_ = select(0i, 1i, (_e2009 > 0.01f));
loop {
let _e2013 = phi_6502_;
if (_e2013 > 0i) {
param_206 = _e2008;
mbHo_f((&param_206));
param_207 = _e1938;
let _e2015 = a2_;
param_208 = _e2015;
param_209 = _e1880;
let _e2016 = mbTo_f((&param_207), (&param_208), (&param_209));
mbLo = _e2016;
param_210 = _e1938;
param_211 = _e1884;
param_212 = _e1878;
let _e2017 = mbTo_f((&param_210), (&param_211), (&param_212));
mbLd = (_e2017 + vec3<f32>(0.000001f, 0.000001f, 0.000001f));
let _e2019 = mbB;
if _e2019 {
let _e2023 = mbLo[0u];
mbLo[0u] = (_e2023 - ((2f * _e1946) + 0.5f));
} else {
let _e2025 = mbSu;
let _e2028 = mbLo;
let _e2030 = (_e2028.xy - vec2<f32>((_e1946 * _e2025), 10f));
mbLo[0u] = _e2030.x;
mbLo[1u] = _e2030.y;
}
continue;
} else {
break;
}
continuing {
phi_6502_ = (_e2013 - 1i);
}
}
let _e2036 = mbEx;
let _e2037 = (_e2036 > 0.01f);
phi_4302_ = _e2037;
if _e2037 {
let _e2039 = mbLo[1u];
let _e2041 = mbLd[1u];
let _e2044 = mbLo[1u];
let _e2045 = mbLd[1u];
let _e2049 = mbT;
phi_4302_ = (min((_e2039 + (_e2041 * _e1948)), (_e2044 + (_e2045 * _e2007))) < _e2049);
}
let _e2052 = phi_4302_;
phi_6510_ = _e1940;
phi_6506_ = select(0i, 1i, _e2052);
phi_6683_ = _e1954;
loop {
let _e2055 = phi_6510_;
let _e2057 = phi_6506_;
let _e2059 = phi_6683_;
local_96 = _e2055;
local_102 = _e2059;
local_31 = _e2055;
local_107 = _e2055;
local_108 = _e2059;
if (_e2057 > 0i) {
let _e2061 = mbLd;
let _e2063 = sign(_e2061.xz);
let _e2064 = -(_e2063);
sn = _e2064;
let _e2065 = mbW;
let _e2066 = mbD;
let _e2067 = vec2<f32>(_e2065, _e2066);
let _e2069 = mbLo;
let _e2072 = mbLd;
in2_ = (((_e2064 * _e2067) - _e2069.xz) / _e2072.xz);
let _e2076 = mbLo;
let _e2079 = mbLd;
o = (((_e2063 * _e2067) - _e2076.xz) / _e2079.xz);
let _e2082 = mbK1_;
let _e2083 = mbK1_;
let _e2085 = mbK2_;
let _e2086 = mbK2_;
let _e2088 = vec4<f32>(_e2082, -(_e2083), _e2085, -(_e2086));
let _e2090 = mbLd[1u];
let _e2091 = mbLd;
let _e2093 = mbLd;
let _e2100 = (vec4(_e2090) + (_e2088 * vec4<f32>(_e2091.x, _e2091.x, _e2093.z, _e2093.z)));
let _e2101 = mbT;
let _e2103 = mbLo[1u];
let _e2105 = mbLo;
let _e2107 = mbLo;
let _e2119 = ((vec4((_e2101 - _e2103)) - (_e2088 * vec4<f32>(_e2105.x, _e2105.x, _e2107.z, _e2107.z))) / (_e2100 + (step(abs(_e2100), vec4<f32>(0.00001f, 0.00001f, 0.00001f, 0.00001f)) * 0.00002f)));
let _e2120 = (_e2100 < vec4<f32>(0f, 0f, 0f, 0f));
c4_ = select(vec4<f32>(-1000000000f, -1000000000f, -1000000000f, -1000000000f), _e2119, _e2120);
l4_ = select(_e2119, vec4<f32>(1000000000f, 1000000000f, 1000000000f, 1000000000f), _e2120);
let _e2124 = c4_[0u];
let _e2126 = c4_[1u];
let _e2129 = c4_[2u];
let _e2131 = c4_[3u];
let _e2133 = max(max(_e2124, _e2126), max(_e2129, _e2131));
let _e2135 = in2_[0u];
let _e2137 = in2_[1u];
let _e2138 = max(_e2135, _e2137);
let _e2139 = max(_e2138, _e2133);
let _e2140 = in2_[0u];
let _e2141 = in2_[1u];
let _e2144 = max(min(_e2140, _e2141), min(_e2138, _e2133));
let _e2146 = o[0u];
let _e2148 = o[1u];
let _e2151 = l4_[0u];
let _e2153 = l4_[1u];
let _e2156 = l4_[2u];
let _e2158 = l4_[3u];
phi_6592_ = (min(min(min(_e2146, _e2148), min(min(_e2151, _e2153), min(_e2156, _e2158))), (_e1876 + 0.1f)) - _e2139);
if (_e2139 < (_e1882 - 0.02f)) {
phi_6592_ = 0f;
}
let _e2168 = phi_6592_;
phi_6623_ = _e2055;
if _e1768 {
param_213 = 0f;
param_214 = (0.1f + (0.16f * max(_e2139, 0f)));
param_215 = _e2168;
let _e2172 = mbUp_f((&param_213), (&param_214), (&param_215));
param_216 = 1.8f;
param_217 = 2.5f;
param_218 = _e2139;
let _e2173 = mbOf_f((&param_216), (&param_217), (&param_218));
phi_6623_ = (_e2055 * (1f - (_e2172 * _e2173)));
}
let _e2178 = phi_6623_;
phi_6680_ = _e2059;
phi_6622_ = _e2178;
phi_6596_ = select(0i, 1i, ((_e1750 < 1i) && (_e2168 > 0f)));
loop {
let _e2184 = phi_6680_;
let _e2186 = phi_6622_;
let _e2188 = phi_6596_;
local_103 = _e2186;
local_104 = _e2184;
if (_e2188 > 0i) {
let _e2190 = mbPx;
let _e2191 = (_e2139 * _e2190);
let _e2192 = c4_[0u];
if (_e2192 >= _e2133) {
let _e2194 = mbK1_;
phi_6602_ = vec3<f32>(_e2194, 1f, 0f);
} else {
let _e2196 = c4_[1u];
if (_e2196 >= _e2133) {
let _e2198 = mbK1_;
phi_6601_ = vec3<f32>(-(_e2198), 1f, 0f);
} else {
let _e2201 = c4_[2u];
if (_e2201 >= _e2133) {
let _e2203 = mbK2_;
phi_6600_ = _e2203;
} else {
let _e2204 = mbK2_;
phi_6600_ = -(_e2204);
}
let _e2207 = phi_6600_;
phi_6601_ = vec3<f32>(0f, 1f, _e2207);
}
let _e2210 = phi_6601_;
phi_6602_ = _e2210;
}
let _e2212 = phi_6602_;
let _e2213 = normalize(_e2212);
let _e2214 = in2_[0u];
let _e2215 = in2_[1u];
if (_e2214 > _e2215) {
let _e2218 = sn[0u];
phi_6603_ = vec3<f32>(_e2218, 0f, 0f);
} else {
let _e2221 = sn[1u];
phi_6603_ = vec3<f32>(0f, 0f, _e2221);
}
let _e2224 = phi_6603_;
let _e2225 = (_e2133 > _e2138);
if _e2225 {
phi_6605_ = _e2224;
} else {
if (_e2133 >= _e2144) {
phi_6604_ = _e2213;
} else {
let _e2230 = sn[0u];
let _e2232 = sn[1u];
phi_6604_ = (vec3<f32>(_e2230, 0f, _e2232) - _e2224);
}
let _e2236 = phi_6604_;
phi_6605_ = _e2236;
}
let _e2238 = phi_6605_;
let _e2241 = clamp((_e2168 / (_e2191 * 2.5f)), 0f, 1f);
let _e2243 = mbUn;
let _e2245 = mbLo;
let _e2246 = mbLd;
let _e2253 = (0.5f * clamp(((_e2139 - _e2144) / (_e2191 * 3f)), 0f, 1f));
param_219 = _e1938;
param_220 = _e865;
param_221 = _e863;
let _e2259 = mbTo_f((&param_219), (&param_220), (&param_221));
param_222 = (_e2245 + (_e2246 * _e2139));
param_223 = normalize(mix(_e2238, select(_e2224, _e2213, vec3(_e2225)), vec3((_e2253 + 0.5001f))));
param_224 = _e2259;
param_225 = _e2191;
let _e2260 = mbSh_f((&param_222), (&param_223), (&param_224), (&param_225));
local_105 = (_e2184 + (_e2260 * ((_e2186 * _e2241) * _e2243)));
local_106 = (_e2186 * (1f - _e2241));
continue;
} else {
break;
}
continuing {
let _e3242 = local_105;
phi_6680_ = _e3242;
let _e3245 = local_106;
phi_6622_ = _e3245;
phi_6596_ = (_e2188 - 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e3233 = local_103;
phi_6510_ = _e3233;
phi_6506_ = (_e2057 - 1i);
let _e3237 = local_104;
phi_6683_ = _e3237;
}
}
let _e2269 = local_31;
let _e2271 = ((_e2007 >= _e1876) || (_e2269 < 0.12f));
phi_4666_ = _e2271;
if !(_e2271) {
phi_4666_ = (_e1768 && (_e1952 > 1i));
}
let _e2276 = phi_4666_;
if _e2276 {
let _e3261 = local_107;
phi_7684_ = _e3261;
let _e3264 = local_108;
phi_6700_ = _e3264;
break;
}
if (_e1966 < _e2005) {
phi_7899_ = (_e1922 * _e1938);
phi_7816_ = (_e1942 + _e1893);
phi_7786_ = _e1946;
phi_7785_ = (_e1922 * _e1950);
} else {
phi_7899_ = _e1938;
phi_7816_ = _e1942;
phi_7786_ = (_e1946 + _e2003);
phi_7785_ = _e1950;
}
let _e2283 = phi_7899_;
let _e2285 = phi_7816_;
let _e2287 = phi_7786_;
let _e2289 = phi_7785_;
local_95 = _e2283;
local_97 = _e2285;
local_99 = _e2287;
local_101 = _e2289;
continue;
} else {
break;
}
continuing {
let _e3202 = local_95;
phi_6567_ = _e3202;
let _e3205 = local_96;
phi_6516_ = _e3205;
let _e3208 = local_97;
phi_6498_ = _e3208;
let _e3211 = local_98;
phi_6477_ = _e3211;
let _e3214 = local_99;
phi_6475_ = _e3214;
let _e3217 = local_100;
phi_6472_ = _e3217;
let _e3220 = local_101;
phi_6470_ = _e3220;
phi_6467_ = (_e1952 + 1i);
let _e3224 = local_102;
phi_6689_ = _e3224;
}
}
let _e2292 = phi_7684_;
let _e2294 = phi_6700_;
phi_7683_ = _e2292;
phi_7177_ = _e1860;
phi_7141_ = _e1862;
phi_7102_ = _e1864;
phi_7045_ = _e1866;
phi_7013_ = _e1868;
phi_6980_ = _e1870;
phi_6725_ = _e1872;
phi_6699_ = _e2294;
continue;
} else {
break;
}
continuing {
let _e2296 = phi_7683_;
let _e2298 = phi_7177_;
let _e2300 = phi_7141_;
let _e2302 = phi_7102_;
let _e2304 = phi_7045_;
let _e2306 = phi_7013_;
let _e2308 = phi_6980_;
let _e2310 = phi_6725_;
let _e2312 = phi_6699_;
phi_6440_ = _e2296;
phi_6410_ = (_e1750 + 1i);
phi_7176_ = _e2298;
phi_7137_ = _e2300;
phi_7101_ = _e2302;
phi_7044_ = _e2304;
phi_7012_ = _e2306;
phi_6979_ = _e2308;
phi_6724_ = _e2310;
phi_6695_ = _e2312;
}
}
let _e2315 = phi_7175_;
let _e2317 = phi_7136_;
let _e2319 = phi_7100_;
let _e2321 = phi_7072_;
let _e2323 = phi_7043_;
let _e2325 = phi_7011_;
let _e2327 = phi_6978_;
let _e2329 = phi_6723_;
let _e2331 = local_32;
let _e2335 = local_33;
let _e3286 = local_109;
phi_6795_ = _e3286;
phi_6757_ = select(0i, 1i, (((_e2329 * _e2331) > 0.01f) && (_e2335 < 0.98f)));
loop {
let _e2340 = phi_6795_;
let _e2342 = phi_6757_;
local_114 = _e2340;
if (_e2342 > 0i) {
let _e2344 = mbRot;
let _e2347 = mbRot;
let _e2350 = vec2<f32>(cos((_e2327 - _e2344)), sin((_e2327 - _e2347)));
cs = _e2350;
let _e2351 = mbPx;
let _e2353 = local_34;
let _e2354 = (_e2353 * _e2351);
let _e2355 = mbB;
if _e2355 {
phi_7037_ = _e2325;
} else {
let _e2357 = q_2[0u];
phi_7037_ = _e2357;
}
let _e2359 = phi_7037_;
let _e2360 = mbB;
let _e2364 = cs[1u];
param_226 = vec2<f32>((_e2359 * select(42f, 20f, _e2360)), (9f * _e2364));
let _e2367 = noise_f((&param_226));
let _e2369 = given.uTexture;
let _e2372 = mbB;
if _e2372 {
let _e2374 = rd[1u];
phi_7039_ = clamp((2f + ((14f * _e2354) / min(_e2374, -0.02f))), 0f, 1f);
} else {
phi_7039_ = 1f;
}
let _e2380 = phi_7039_;
let _e2382 = mix(0.5f, _e2367, ((0.45f + (0.4f * _e2369)) * _e2380));
let _e2384 = (clamp(_e2323, 0f, 1f) * _e2321);
let _e2386 = (fract(_e2325) - 0.5f);
let _e2387 = floor(_e2325);
let _e2388 = n_2;
let _e2389 = reflect(_e825, _e2388);
r_1 = _e2389;
let _e2390 = mbB;
if _e2390 {
phi_7075_ = length((_e2389.xz - vec2<f32>(-0.45f, 0.6f)));
} else {
let _e2395 = r_1[1u];
let _e2397 = r_1[2u];
phi_7075_ = (atan2(_e2395, -(_e2397)) - 1.2f);
}
let _e2402 = phi_7075_;
let _e2404 = given.uTone;
let _e2407 = (_e2402 * (1.9f + (1.4f * _e2404)));
let _e2408 = mbAt;
let _e2410 = mbMe;
let _e2412 = mbDay;
param_227 = _e2389;
let _e2414 = mbRm_f((&param_227));
let _e2423 = mbMe;
let _e2432 = mbDay;
let _e2435 = given.uDrone;
let _e2443 = mbB;
if _e2443 {
phi_7081_ = (0.5f - abs(_e2386));
} else {
let _e2446 = (_e2325 + 3f);
phi_7081_ = abs((abs(((_e2446 - (floor((_e2446 / 7f)) * 7f)) - 0.5f)) - 0.36f));
}
let _e2456 = phi_7081_;
param_228 = 0.02f;
param_229 = (0.04f + _e2354);
param_230 = _e2456;
let _e2458 = mbOf_f((&param_228), (&param_229), (&param_230));
param_231 = 0.01f;
param_232 = (0.03f + _e2354);
param_233 = abs((_e2456 - 0.06f));
let _e2465 = mbOf_f((&param_231), (&param_232), (&param_233));
let _e2469 = mbSn;
let _e2470 = mbMo;
phi_7205_ = ((((_e2410 * (((vec3<f32>(0.5f, 0.43f, 0.33f) * _e2384) * _e2412) + ((_e2414 * (0.15f + (0.5f * _e2321))) * (0.45f + (1.1f * _e2382))))) + (((((mix(_e2423, vec3<f32>(1f, 0.93f, 0.8f), vec3<f32>(0.25f, 0.25f, 0.25f)) * exp((-(_e2407) * _e2407))) * (0.3f + (0.7f * _e2321))) * _e2432) * (0.3f + (0.9f * _e2435))) * (0.35f + (1.3f * _e2382)))) * (1f - (0.5f * _e2458))) * (1f + (0.5f * _e2465)));
phi_7086_ = select(0i, 1i, ((_e2469 + _e2470) > 0f));
loop {
let _e2475 = phi_7205_;
let _e2477 = phi_7086_;
local_112 = _e2475;
if (_e2477 > 0i) {
let _e2479 = mbB;
if _e2479 {
phi_7290_ = (_e2350 * _e2325);
} else {
let _e2482 = cs[0u];
let _e2485 = cs[1u];
phi_7290_ = vec2<f32>((_e2325 + (5f * _e2482)), (8f * _e2485));
}
let _e2489 = phi_7290_;
param_234 = _e2489;
let _e2490 = noise_f((&param_234));
let _e2497 = mbDay;
let _e2499 = mbSn;
let _e2500 = mbMo;
let _e2503 = mbSn;
param_235 = 0.25f;
param_236 = 0.55f;
param_237 = ((_e2490 + 0.1f) + (0.1f * _e2503));
let _e2506 = mbUp_f((&param_235), (&param_236), (&param_237));
local_111 = mix(_e2475, ((mix(vec3<f32>(0.11f, 0.19f, 0.055f), vec3<f32>(0.8f, 0.85f, 0.92f), vec3(step(0f, _e704))) * ((0.75f * _e2384) + 0.3f)) * _e2497), vec3(((_e2499 + _e2500) * _e2506)));
continue;
} else {
break;
}
continuing {
let _e3297 = local_111;
phi_7205_ = _e3297;
phi_7086_ = (_e2477 - 1i);
}
}
let _e3302 = local_112;
phi_7204_ = _e3302;
phi_7087_ = select(0i, 1i, (_e846 < 0f));
loop {
let _e2514 = phi_7204_;
let _e2516 = phi_7087_;
local_35 = _e2514;
if (_e2516 > 0i) {
let _e2518 = mbN;
let _e2524 = mbB;
let _e2527 = (vec2<f32>(_e2325, (_e2319 - (floor((_e2319 / _e2518)) * _e2518))) * vec2<f32>(0.5f, select(0.25f, 0.5f, _e2524)));
let _e2528 = floor(_e2527);
let _e2529 = fract(_e2527);
ff = _e2529;
let _e2532 = mbB;
e = (min(_e2529, (vec2<f32>(1f, 1f) - _e2529)) * vec2<f32>(2f, select(2f, 1.2f, _e2532)));
param_238 = (_e2528 + vec2<f32>(3f, 3f));
let _e2537 = hash21_f((&param_238));
if (_e2537 > 0.5f) {
let _e2540 = ff[0u];
phi_7284_ = _e2540;
} else {
let _e2542 = ff[1u];
phi_7284_ = _e2542;
}
let _e2544 = phi_7284_;
param_239 = (_e2528 + vec2<f32>(17f, 17f));
let _e2553 = hash21_f((&param_239));
let _e2556 = i32(min((5f * _e2553), 4f));
let _e2559 = given.uKind[_e2556];
param_240 = _e2556;
let _e2567 = mbLv_f((&param_240));
let _e2572 = e[0u];
let _e2574 = e[1u];
param_241 = 0.02f;
param_242 = 0.08f;
param_243 = min(_e2572, _e2574);
let _e2576 = mbUp_f((&param_241), (&param_242), (&param_243));
let _e2582 = mbDay;
let _e2585 = mbSn;
let _e2589 = mbB;
if _e2589 {
param_244 = 5.5f;
param_245 = 5.9f;
param_246 = _e2325;
let _e2590 = mbUp_f((&param_244), (&param_245), (&param_246));
param_247 = 14.6f;
param_248 = 15f;
param_249 = _e2325;
let _e2591 = mbOf_f((&param_247), (&param_248), (&param_249));
phi_7287_ = (_e2590 * _e2591);
} else {
phi_7287_ = 1f;
}
let _e2594 = phi_7287_;
local_113 = mix(_e2514, ((mix(vec3<f32>(0.07f, 0.12f, 0.04f), ((mix(vec3<f32>(0.3f, 0.25f, 0.1f), (_e2559 * _e2559), vec3<f32>(0.72f, 0.72f, 0.72f)) * ((0.75f + (0.4f * _e2537)) + (0.22f * sin(((_e2544 * (30f + (24f * floor((_e2537 * 7f))))) * 0.5f))))) * (1f + (0.5f * _e2567))), vec3(_e2576)) * ((vec3<f32>(1.25f, 1.12f, 0.9f) * _e2384) + vec3<f32>(0.32f, 0.32f, 0.32f))) * _e2582), vec3(((-(_e846) * (1f - (0.7f * _e2585))) * _e2594)));
continue;
} else {
break;
}
continuing {
let _e3304 = local_113;
phi_7204_ = _e3304;
phi_7087_ = (_e2516 - 1i);
}
}
let _e2599 = mbB;
if _e2599 {
phi_7091_ = ((fract((_e2325 * 0.5f)) * 2f) - 0.5f);
} else {
phi_7091_ = _e2386;
}
let _e2605 = phi_7091_;
let _e2607 = (fract(_e2319) - 0.5f);
let _e2608 = vec2<f32>(_e2605, _e2607);
let _e2610 = mbB;
cu = max((vec2<f32>(1f, 1f) - ((_e2608 * _e2608) * vec2<f32>(select(4f, 1f, _e2610), 4f))), vec2<f32>(0f, 0f));
let _e2618 = cu[0u];
let _e2621 = cu[1u];
let _e2623 = mbMe;
let _e2628 = local_35;
let _e2630 = mbB;
if _e2630 {
param_250 = 1.5f;
param_251 = 4f;
let _e2632 = q_2[2u];
param_252 = _e2632;
let _e2633 = mbOf_f((&param_250), (&param_251), (&param_252));
phi_7206_ = (0.25f + (0.75f * max(_e2633, _e847)));
} else {
param_253 = -0.1f;
param_254 = 0.1f;
param_255 = (_e2408 - _e2327);
let _e2637 = mbUp_f((&param_253), (&param_254), (&param_255));
phi_7206_ = (0.03f + (0.97f * _e2637));
}
let _e2641 = phi_7206_;
let _e2642 = ((_e2628 + ((((_e2317 * _e2315) * _e2618) * _e2621) * ((_e2623 * 0.6f) + vec3<f32>(0.15f, 0.15f, 0.15f)))) * _e2641);
let _e2643 = mbB;
let _e2645 = (_e2643 && (_e2387 > 5.5f));
phi_5208_ = _e2645;
if _e2645 {
let _e2646 = (_e2387 > 14.5f);
phi_5207_ = _e2646;
if !(_e2646) {
phi_5207_ = ((_e2387 - (floor((_e2387 / 2f)) * 2f)) > 0.5f);
}
let _e2654 = phi_5207_;
phi_5208_ = _e2654;
}
let _e2656 = phi_5208_;
phi_7254_ = _e2642;
if _e2656 {
let _e2657 = (_e2387 > 14.5f);
let _e2662 = given.uHits;
let _e2663 = ((abs((_e2327 + 1.7f)) - 1f) + _e2662);
let _e2665 = mbDt;
if _e2657 {
phi_7222_ = 0.42f;
} else {
phi_7222_ = (0.1f + (0.28f * fract(((floor(_e2319) * 0.616667f) + (_e2387 * 0.37f)))));
}
let _e2677 = phi_7222_;
let _e2683 = (length(vec2<f32>(max((abs(((_e2607 * _e2665) * _e2325)) - _e2677), 0f), _e2386)) - select(0.13f, 0.24f, _e2657));
let _e2685 = given.uLoop;
let _e2686 = (_e2327 - 1.5707964f);
param_256 = vec2<f32>(fract((_e2685 + (((_e2686 - (floor((_e2686 / 6.2831855f)) * 6.2831855f)) - 3.1415927f) * 0.3f))), clamp(((_e2387 - 5f) * 0.1f), 0f, 1f));
let _e2699 = piece_f((&param_256));
m = _e2699;
let _e2703 = m[3u];
let _e2706 = ((_e2699.xyz * 1.2f) + ((vec3<f32>(1f, 0.6f, 0.2f) * _e2703) * 0.6f));
if _e2657 {
phi_7224_ = vec3<f32>(0f, 0f, 0f);
} else {
let _e2708 = max(_e2683, 0f);
phi_7224_ = ((_e2706 * 0.3f) * exp((_e2708 * -5f)));
}
let _e2714 = phi_7224_;
let _e2715 = mbMe;
let _e2716 = mbDay;
param_257 = 0f;
param_258 = 0.07f;
param_259 = abs((_e2683 - 0.04f));
let _e2721 = mbOf_f((&param_257), (&param_258), (&param_259));
if _e2657 {
param_260 = clamp(((_e2327 + 2.5f) * 0.55f), 0f, 1f);
let _e2731 = band_f((&param_260));
let _e2733 = given.uEnergy;
param_261 = (_e2683 + 0.1f);
param_262 = 0.12f;
let _e2743 = mbIn_f((&param_261), (&param_262));
phi_7230_ = (vec3<f32>(0.035f, 0.02f, 0.012f) + ((vec3<f32>(1f, 0.6f, 0.2f) * ((_e2731 * _e2733) + ((1.5f * _e2662) * exp(((_e2663 * -7f) * (_e2663 * 7f)))))) * _e2743));
} else {
let _e2747 = given.uEnergy;
phi_7230_ = (vec3<f32>(0.02f, 0.015f, 0.01f) + (_e2706 * (0.5f + _e2747)));
}
let _e2752 = phi_7230_;
param_263 = _e2683;
param_264 = _e2354;
let _e2753 = mbIn_f((&param_263), (&param_264));
phi_7254_ = mix((_e2642 + (_e2714 + ((((_e2715 * _e2716) * 0.7f) * _e2721) * clamp((_e2386 * 3f), 0f, 1f)))), _e2752, vec3(_e2753));
}
let _e2757 = phi_7254_;
let _e2759 = local_36;
let _e2761 = local_37;
let _e2763 = local_38;
local_110 = mix(_e2340, _e2757, vec3<f32>(_e2759, _e2761, _e2763));
continue;
} else {
break;
}
continuing {
let _e3288 = local_110;
phi_6795_ = _e3288;
phi_6757_ = (_e2342 - 1i);
}
}
let _e2768 = local_39;
let _e2772 = select(0i, 1i, ((_e2768 > 15.3f) && (_e843 < _e856)));
let _e3323 = local_114;
phi_6794_ = _e3323;
phi_6790_ = _e2772;
loop {
let _e2774 = phi_6794_;
let _e2776 = phi_6790_;
local_40 = _e2774;
if (_e2776 > 0i) {
let _e2779 = (_e804.xz + vec2<f32>(12f, 24.5f));
let _e2780 = dot(_e2779, _e873);
let _e2785 = ((_e2780 * _e2780) - (_e874 * (dot(_e2779, _e2779) - 49f)));
let _e2790 = ((-(_e2780) - sqrt(max(_e2785, 0f))) / _e874);
let _e2791 = mbPx;
let _e2792 = (_e2790 * _e2791);
w_2 = ((_e2779 + (_e873 * _e2790)) * vec2<f32>(0.14285715f, 0.14285715f));
let _e2796 = ro[1u];
let _e2797 = rd[1u];
let _e2799 = (_e2796 + (_e2797 * _e2790));
let _e2801 = w_2[1u];
let _e2803 = w_2[0u];
let _e2805 = atan2(_e2801, (_e2803 + 0.00001f));
let _e2807 = given.uHits;
let _e2809 = (_e2805 - (1.1f * _e2807));
let _e2811 = w_2[0u];
let _e2812 = w_2[1u];
param_265 = reflect(_e825, vec3<f32>(_e2811, 0f, _e2812));
let _e2815 = mbRm_f((&param_265));
let _e2817 = mbDay;
let _e2822 = mbDay;
param_266 = -0.4f;
param_267 = -0.3f;
param_268 = _e2799;
let _e2824 = mbUp_f((&param_266), (&param_267), (&param_268));
param_269 = (-1f - _e2799);
param_270 = _e2792;
let _e2837 = mbIn_f((&param_269), (&param_270));
param_271 = (_e2799 + 0.3f);
param_272 = _e2792;
let _e2840 = mbIn_f((&param_271), (&param_272));
param_273 = 1.05f;
param_274 = 1.06f;
param_275 = _e2805;
let _e2842 = mbOf_f((&param_273), (&param_274), (&param_275));
local_115 = mix(_e2774, (((vec3<f32>(0.6f, 0.66f, 0.74f) * ((_e2815 * 1.3f) + vec3((0.08f * _e2817)))) + vec3(((_e2822 * 0.5f) * _e2824))) + (((_e829 * 1.6f) * _e2807) * exp(((_e2809 * -4f) * (_e2809 * 4f))))), vec3((((((step(0f, _e2785) * _e2837) * _e2840) * _e2842) * step(-0.2f, _e2805)) * (1f - _e847))));
continue;
} else {
break;
}
continuing {
let _e3325 = local_115;
phi_6794_ = _e3325;
phi_6790_ = (_e2776 - 1i);
}
}
let _e2852 = local_40;
let _e2855 = local_41;
phi_6831_ = (_e2855 + (_e2852 * _e2329));
phi_6830_ = _e2772;
loop {
let _e2858 = phi_6831_;
let _e2860 = phi_6830_;
local_54 = _e2858;
if (_e2860 > 0i) {
let _e2865 = (_e804 + (_e825 * (_e843 + (0.05f / _e838))));
q_2 = _e2865;
let _e2868 = local_42;
let _e2869 = (_e2865.xz - _e2868);
w_2 = _e2869;
phi_8033_ = _e2858;
if (dot(_e2869, _e2869) < 4f) {
let _e2872 = w_2;
param_276 = _e2872;
let _e2873 = mbTr_f((&param_276));
let _e2875 = local_43;
e_1 = (_e2875 + _e2873);
let _e2878 = e_1[0u];
let _e2880 = e_1[1u];
let _e2882 = (_e804 - vec3<f32>(_e2878, 0.12f, _e2880));
let _e2883 = dot(_e2882, _e825);
let _e2886 = (dot(_e2882, _e2882) - (_e2883 * _e2883));
let _e2887 = -(_e2883);
n_2 = normalize((_e2882 + (_e825 * (_e2887 - sqrt(max((0.084f - _e2886), 0f))))));
let _e2896 = local_44;
let _e2898 = local_45;
let _e2902 = n_2[0u];
let _e2904 = e_1[0u];
let _e2909 = n_2[1u];
let _e2914 = n_2[2u];
let _e2920 = mbSn;
param_277 = 0f;
param_278 = 0.5f;
let _e2921 = n_2[1u];
param_279 = _e2921;
let _e2922 = mbUp_f((&param_277), (&param_278), (&param_279));
let _e2926 = mbDay;
let _e2928 = n_2;
let _e2937 = mbPx;
param_280 = (sqrt(max(_e2886, 0f)) - 0.29f);
param_281 = (_e2887 * _e2937);
let _e2939 = mbIn_f((&param_280), (&param_281));
let _e2944 = local_46;
let _e2945 = (_e804.xz - _e2944);
w_2 = _e2945;
let _e2946 = _e825.xz;
let _e2949 = (-(dot(_e2945, _e2946)) / _e874);
let _e2950 = ro[1u];
let _e2951 = rd[1u];
let _e2956 = local_47;
let _e2959 = (((_e2950 + (_e2951 * _e2949)) + 0.2f) / (0.45f + (0.75f * _e2956)));
let _e2962 = length((_e2945 + (_e2946 * _e2949)));
let _e2967 = (_e2962 - (0.4f * sqrt(clamp((1f - _e2959), 0f, 1f))));
let _e2969 = mbDay;
let _e2972 = local_48;
let _e2974 = local_49;
let _e2990 = local_50;
param_282 = 0f;
param_283 = 0.1f;
param_284 = _e2959;
let _e2994 = mbUp_f((&param_282), (&param_283), (&param_284));
param_285 = 0.8f;
param_286 = 1f;
param_287 = _e2959;
let _e2996 = mbOf_f((&param_285), (&param_286), (&param_287));
phi_8033_ = (mix(_e2858, ((mix((mix(vec3<f32>(0.1f, 0.17f, 0.05f), (_e2896 * _e2898), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f + (((0.4f * sin(((_e2902 * 17f) + _e2904))) * sin((_e2909 * 19f))) * sin((_e2914 * 18f))))), vec3<f32>(0.8f, 0.85f, 0.92f), vec3((_e2920 * _e2922))) * _e2926) * (0.25f + (1.3f * clamp(dot(_e2928, vec3<f32>(-0.752f, 0.647f, -0.125f)), 0f, 1f)))), vec3(_e2939)) + ((((((vec3<f32>(0.5f, 0.55f, 0.6f) * _e2969) + ((_e2972 * _e2974) * 0.5f)) * ((exp(((_e2967 * -13f) * (_e2967 * 13f))) * 0.4f) + (exp(((-(_e2962) * _e2962) * 400f)) * 0.8f))) * (0.3f + (0.7f * _e2990))) * _e2994) * _e2996));
}
let _e3000 = phi_8033_;
local_116 = _e3000;
continue;
} else {
break;
}
continuing {
let _e3331 = local_116;
phi_6831_ = _e3331;
phi_6830_ = (_e2860 - 1i);
}
}
let _e3003 = local_51;
let _e3005 = local_52;
let _e3007 = local_53;
let _e3010 = local_54;
let _e3012 = local_55;
param_288 = mix(_e3010, _e3012, vec3<f32>(_e3003, _e3005, _e3007));
let _e3014 = screenOf_f((&param_288));
return _e3014;
}
fn worldStand_f(p_5: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_289: f32;
var phi_8352_: f32;
let _e470 = given.uStand[0u];
param_289 = _e470;
let _e471 = rot_f((&param_289));
let _e472 = (*p_5);
(*p_5) = (_e471 * _e472);
let _e476 = given.uBend[0u];
if (_e476 > 1.5f) {
let _e478 = (6.2831855f / _e476);
let _e479 = (*p_5);
let _e480 = length(_e479);
if (_e480 > 0.00001f) {
let _e483 = (*p_5)[1u];
let _e485 = (*p_5)[0u];
phi_8352_ = atan2(_e483, _e485);
} else {
phi_8352_ = 0f;
}
let _e488 = phi_8352_;
let _e495 = abs(((_e488 - (floor((_e488 / _e478)) * _e478)) - (3.1415927f / _e476)));
(*p_5) = (vec2<f32>(cos(_e495), sin(_e495)) * _e480);
}
let _e502 = given.uBend[1u];
let _e504 = (*p_5);
let _e505 = (*p_5);
let _e510 = (*p_5);
(*p_5) = (_e510 * max(0.2f, (1f + ((0.55f * _e502) * dot(_e504, _e505)))));
let _e514 = given.uBend[2u];
let _e517 = (*p_5)[1u];
let _e520 = given.uTime;
let _e524 = (*p_5)[1u];
let _e532 = (*p_5)[0u];
let _e537 = (*p_5)[0u];
let _e546 = (*p_5);
(*p_5) = (_e546 + (vec2<f32>((sin(((_e517 * 9f) + (_e520 * 0.53f))) + (0.6f * sin(((_e524 * 21f) - (_e520 * 0.71f))))), (sin(((_e532 * 8f) - (_e520 * 0.47f))) + (0.6f * sin(((_e537 * 19f) + (_e520 * 0.67f)))))) * (0.02f * _e514)));
let _e548 = (*p_5);
let _e551 = given.uStand[3u];
let _e555 = given.uStand;
return ((_e548 / vec2(_e551)) + _e555.yz);
}
fn main_1() {
var param_290: vec2<f32>;
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec2<f32>;
var param_294: vec3<f32>;
var param_295: f32;
var param_296: vec3<f32>;
var param_297: vec2<f32>;
var phi_6340_: vec2<f32>;
var phi_6341_: vec3<f32>;
mbH = vec4<f32>(0f, 0f, 0f, 0f);
mbM = vec4<f32>(0f, 0f, 0f, 0f);
mbW = 0f;
mbD = 0f;
mbT = 0f;
mbK1_ = 0f;
mbK2_ = 0f;
mbEx = 0f;
mbId = vec2<f32>(0f, 0f);
let _e475 = gl_FragCoord_1[0u];
let _e478 = given.uRes[1u];
let _e480 = gl_FragCoord_1[1u];
let _e482 = gl_FragCoord_1;
let _e487 = vec4<f32>(_e475, (_e478 - _e480), _e482.z, _e482.w).xy;
let _e489 = given.uRes;
let _e493 = ((_e487 - (_e489 * 0.5f)) / vec2(_e478));
let _e495 = given.uSize;
let _e498 = (_e493 / vec2((0.5f + _e495)));
let _e500 = given.uWorld;
let _e501 = (_e500 > 0.5f);
phi_6340_ = _e498;
if _e501 {
param_290 = _e498;
let _e502 = worldStand_f((&param_290));
phi_6340_ = _e502;
}
let _e504 = phi_6340_;
param_291 = _e504;
let _e505 = render_f((&param_291));
let _e506 = max(_e505, vec3<f32>(0f, 0f, 0f));
phi_6341_ = _e506;
if _e501 {
param_292 = _e506;
param_293 = _e493;
let _e507 = worldColour_f((&param_292), (&param_293));
phi_6341_ = _e507;
}
let _e509 = phi_6341_;
param_294 = _e509;
let _e511 = given.uHue;
param_295 = _e511;
let _e512 = hueShift_f((&param_294), (&param_295));
param_296 = _e512;
let _e513 = grade_f((&param_296));
let _e515 = given.uTime;
param_297 = (_e487 + vec2((fract(_e515) * 91.7f)));
let _e520 = hash21_f((&param_297));
let _e525 = clamp((_e513 + vec3(((_e520 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e525.x, _e525.y, _e525.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
