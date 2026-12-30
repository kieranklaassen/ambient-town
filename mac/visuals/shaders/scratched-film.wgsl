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
var<private> sfPx: f32;
var<private> sfHw: f32;
var<private> sfEdge: f32;
var<private> sfCutUp: bool;
var<private> sfAt: vec2<f32>;
var<private> sfId: vec2<f32>;
var<private> sfInv: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e458 = (*p);
(*p) = fract((_e458 * vec2<f32>(105.354f, 406.228f)));
let _e461 = (*p);
let _e462 = (*p);
let _e465 = (*p);
(*p) = (_e465 + vec2(dot(_e461, (_e462 + vec2<f32>(47.04f, 47.04f)))));
let _e469 = (*p)[0u];
let _e471 = (*p)[1u];
return fract((_e469 * _e471));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e458 = (*c);
let _e466 = (*c)[2u];
let _e470 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e458.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e470)) * _e466);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e460 = (*c_1);
let _e465 = (*c_1);
let _e471 = (*c_1)[2u];
let _e473 = (*c_1)[1u];
let _e476 = mix(vec4<f32>(_e460.z, _e460.y, -1f, 0.6666667f), vec4<f32>(_e465.y, _e465.z, 0f, -0.33333334f), vec4(step(_e471, _e473)));
q = _e476;
let _e479 = (*c_1)[0u];
let _e484 = (*c_1)[0u];
let _e489 = q[0u];
let _e490 = (*c_1)[0u];
r = mix(vec4<f32>(_e476.x, _e476.y, _e476.w, _e479), vec4<f32>(_e484, _e476.y, _e476.z, _e476.x), vec4(step(_e489, _e490)));
let _e495 = r[0u];
let _e497 = r[3u];
let _e499 = r[1u];
let _e501 = (_e495 - min(_e497, _e499));
let _e503 = r[2u];
let _e504 = r[3u];
let _e505 = r[1u];
let _e512 = r[0u];
let _e515 = r[0u];
return vec3<f32>(abs((_e503 + ((_e504 - _e505) / ((6f * _e501) + 0.000001f)))), (_e501 / (_e512 + 0.000001f)), _e515);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6542_: bool;
let _e462 = given.uCalm;
let _e463 = (_e462 <= 0f);
phi_6542_ = _e463;
if _e463 {
let _e465 = given.uPull;
phi_6542_ = (_e465 <= 0f);
}
let _e468 = phi_6542_;
if _e468 {
let _e469 = (*c_2);
return _e469;
}
let _e470 = (*c_2);
param = _e470;
let _e471 = gradeToHsv_f((&param));
h = _e471;
let _e473 = given.uArcMid;
let _e475 = given.uArcWide;
let _e477 = h[0u];
let _e485 = h[1u];
let _e488 = h[2u];
param_1 = vec3<f32>(fract((_e473 + (_e475 * sin((6.2831855f * (_e477 - 0.32f)))))), (_e485 * 0.9f), _e488);
let _e490 = gradeToRgb_f((&param_1));
let _e491 = (*c_2);
let _e493 = given.uPull;
(*c_2) = mix(_e491, _e490, vec3(_e493));
let _e496 = (*c_2);
let _e498 = (*c_2);
(*c_2) = mix(_e498, vec3(dot(_e496, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e462));
let _e502 = min(_e462, 0.5f);
let _e503 = (*c_2);
return ((_e503 * (1f - (0.2f * _e502))) + vec3((0.024f * _e502)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e459 = (*turn);
let _e460 = (_e459 * 6.2831855f);
let _e461 = cos(_e460);
let _e462 = (*c_3);
let _e464 = (*c_3);
let _e469 = (*c_3);
return (((_e462 * _e461) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e464) * sin(_e460))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e469)) * (1f - _e461)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e458 = (*c_4);
return dot(_e458, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6870_: f32;
var phi_6871_: vec3<f32>;
var phi_6872_: f32;
let _e462 = (*c_5);
let _e466 = given.uTouch[0u];
(*c_5) = (min(_e462, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e466)));
let _e470 = (*c_5);
let _e473 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e470, vec3((1f + (select(1.1f, 0.7f, (_e473 < 0f)) * _e473)))), vec3<f32>(0f, 0f, 0f));
let _e481 = (*c_5);
param_2 = _e481;
let _e482 = worldLight_f((&param_2));
let _e485 = given.uTouch[3u];
phi_6870_ = _e482;
if (_e485 > 0f) {
let _e487 = (*c_5);
(*c_5) = max((_e487 + vec3((_e485 * (1f - (2f * min(_e482, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_3 = _e495;
let _e496 = worldLight_f((&param_3));
phi_6870_ = _e496;
}
let _e498 = phi_6870_;
let _e500 = given.uToned;
if (_e500 > 0f) {
let _e502 = clamp(_e498, 0f, 1f);
if (_e502 < 0.5f) {
let _e506 = given.uTones[0i];
let _e509 = given.uTones[1i];
phi_6871_ = mix(_e506, _e509, vec3(smoothstep(0f, 0.5f, _e502)));
} else {
let _e515 = given.uTones[1i];
let _e518 = given.uTones[2i];
phi_6871_ = mix(_e515, _e518, vec3(smoothstep(0.5f, 1f, _e502)));
}
let _e523 = phi_6871_;
let _e524 = (*c_5);
(*c_5) = mix(_e524, _e523, vec3(_e500));
}
let _e527 = (*c_5);
param_4 = _e527;
let _e528 = worldLight_f((&param_4));
let _e530 = (*c_5);
let _e533 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e528), _e530, vec3((1f + (select(1.2f, 1f, (_e533 < 0f)) * _e533)))), vec3<f32>(0f, 0f, 0f));
let _e543 = given.uMist[3u];
if (_e543 > 0f) {
let _e546 = (*p_1)[1u];
let _e548 = clamp((0.5f + _e546), 0f, 1f);
let _e550 = given.uMistFrom;
if (_e550 < 0f) {
phi_6872_ = mix(1f, (1f - _e548), -(_e550));
} else {
phi_6872_ = mix(1f, _e548, _e550);
}
let _e557 = phi_6872_;
let _e558 = (*c_5);
let _e560 = given.uMist;
(*c_5) = mix(_e558, _e560.xyz, vec3(clamp((_e543 * mix(1f, (1.4f * _e557), abs(_e550))), 0f, 1f)));
}
let _e569 = (*c_5);
let _e571 = given.uEdge;
let _e572 = (*p_1);
return (_e569 * (1f - (_e571 * smoothstep(0.3f, 1.05f, length((_e572 * vec2<f32>(0.8f, 1.1f)))))));
}
fn sfBell_f(x: ptr<function, f32>) -> f32 {
let _e458 = (*x);
let _e460 = (*x);
return exp((-(_e458) * _e460));
}
fn sfKind_f(k: ptr<function, i32>) -> vec3<f32> {
var c_6: vec3<f32>;
let _e459 = (*k);
let _e462 = given.uKind[_e459];
c_6 = _e462;
let _e464 = c_6[0u];
let _e466 = c_6[1u];
let _e468 = c_6[2u];
return (_e462 / vec3(max(max(_e464, max(_e466, _e468)), 0.05f)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e458 = (*a);
let _e459 = cos(_e458);
let _e460 = (*a);
let _e461 = sin(_e460);
return mat2x2<f32>(vec2<f32>(_e459, -(_e461)), vec2<f32>(_e461, _e459));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e463 = (*p_2);
let _e464 = floor(_e463);
let _e465 = (*p_2);
let _e466 = fract(_e465);
f = ((_e466 * _e466) * (vec2<f32>(3f, 3f) - (_e466 * 2f)));
param_5 = _e464;
let _e471 = hash21_f((&param_5));
param_6 = (_e464 + vec2<f32>(1f, 0f));
let _e473 = hash21_f((&param_6));
let _e475 = f[0u];
param_7 = (_e464 + vec2<f32>(0f, 1f));
let _e478 = hash21_f((&param_7));
param_8 = (_e464 + vec2<f32>(1f, 1f));
let _e480 = hash21_f((&param_8));
let _e481 = f[0u];
let _e484 = f[1u];
return mix(mix(_e471, _e473, _e475), mix(_e478, _e480, _e481), _e484);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_6717_: f32;
var phi_6716_: f32;
var phi_6715_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6717_ = 0.5f;
phi_6716_ = 0f;
phi_6715_ = 0i;
loop {
let _e461 = phi_6717_;
let _e463 = phi_6716_;
let _e465 = phi_6715_;
local = _e463;
if (_e465 < 5i) {
let _e467 = (*p_3);
param_9 = _e467;
let _e468 = noise_f((&param_9));
param_10 = 0.5f;
let _e471 = rot_f((&param_10));
let _e472 = (*p_3);
(*p_3) = (((_e471 * _e472) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e461 * 0.5f);
local_2 = (_e463 + (_e461 * _e468));
continue;
} else {
break;
}
continuing {
let _e482 = local_1;
phi_6717_ = _e482;
let _e485 = local_2;
phi_6716_ = _e485;
phi_6715_ = (_e465 + 1i);
}
}
let _e479 = local;
return _e479;
}
fn sfBurn_f(q_1: ptr<function, vec2<f32>>, k_1: ptr<function, f32>) -> vec2<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e463 = (*q_1)[0u];
let _e467 = (*q_1)[1u];
let _e470 = (*q_1);
param_11 = (_e470 * 9f);
let _e472 = noise_f((&param_11));
param_12 = (vec2<f32>(((_e463 * 1.5f) + 2f), (_e467 * 1.9f)) + vec2((0.25f * _e472)));
let _e476 = fbm_f((&param_12));
let _e477 = (*q_1);
param_13 = (_e477 * 26f);
let _e479 = noise_f((&param_13));
let _e483 = (*k_1);
let _e487 = given.uHits;
let _e491 = given.uLow;
return vec2<f32>(((((_e476 + (0.05f * (_e479 - 0.5f))) - mix(0.95f, 0.63f, _e483)) + (0.01f * _e487)) + (0.02f * _e491)), _e479);
}
fn sfS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e460 = (*x_1);
let _e461 = (*a_1);
let _e463 = (*b);
let _e464 = (*a_1);
(*x_1) = clamp(((_e460 - _e461) / (_e463 - _e464)), 0f, 1f);
let _e468 = (*x_1);
let _e469 = (*x_1);
let _e471 = (*x_1);
return ((_e468 * _e469) * (3f - (2f * _e471)));
}
fn sfClear_f(c_7: ptr<function, vec3<f32>>, p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
let _e466 = (*c_7);
let _e467 = dot(_e466, vec3<f32>(0.3f, 0.5f, 0.2f));
let _e469 = (*c_7)[0u];
let _e471 = (*c_7)[1u];
let _e473 = (*c_7)[2u];
let _e476 = (*c_7);
let _e479 = (_e476 / vec3(max(max(_e469, max(_e471, _e473)), 0.02f)));
let _e480 = (*p_4);
let _e481 = (*p_4);
let _e486 = (*p_4);
param_14 = (_e486 * vec2<f32>(3f, 160f));
let _e488 = noise_f((&param_14));
let _e491 = ((vec3<f32>(0.93f, 0.905f, 0.85f) * (1f - (0.22f * dot(_e480, _e481)))) * (0.97f + (0.04f * _e488)));
param_15 = 0.02f;
param_16 = 0.12f;
param_17 = _e467;
let _e494 = sfS_f((&param_15), (&param_16), (&param_17));
param_18 = 0.07f;
param_19 = 0.9f;
param_20 = _e467;
let _e498 = sfS_f((&param_18), (&param_19), (&param_20));
return (mix(_e491, (_e491 * mix(vec3<f32>(1f, 1f, 1f), _e479, vec3<f32>(0.6f, 0.6f, 0.6f))), vec3((_e494 * 0.25f))) * exp(((vec3<f32>(1f, 1f, 1f) - (_e479 * 0.8f)) * (_e498 * -4.2f))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e458 = (*n);
return fract((sin((_e458 * 127.1f)) * 43758.547f));
}
fn sfLie_f(p_5: ptr<function, vec2<f32>>, shade: ptr<function, f32>, past: ptr<function, f32>) -> vec2<f32> {
var o: vec2<f32>;
var v: vec2<f32>;
var phi_6804_: vec2<f32>;
var phi_6808_: f32;
var phi_6807_: f32;
var phi_6809_: f32;
let _e463 = given.uVar;
let _e464 = (_e463 > 0.5f);
if _e464 {
let _e465 = (*p_5);
phi_6804_ = _e465.yx;
} else {
let _e467 = (*p_5);
phi_6804_ = _e467;
}
let _e469 = phi_6804_;
o = _e469;
let _e470 = sfHw;
let _e471 = select(_e470, 0.5f, _e464);
let _e472 = sfHw;
let _e473 = select(0.5f, _e472, _e464);
let _e476 = given.uOwn[7i];
if (_e476 > 0f) {
let _e480 = o[0u];
let _e486 = max((1f - ((0.86f * _e476) * ((_e480 / (2f * _e471)) + 0.5f))), 0.1f);
let _e487 = o[0u];
let _e494 = o[1u];
o = vec2<f32>(((((_e487 + _e471) / _e486) * mix(1f, 0.75f, _e476)) - _e471), ((((_e494 + ((0.06f * _e476) * step(_e471, (_e473 + 0.5f)))) / _e486) * mix(1f, 0.92f, _e476)) - ((0.05f * _e476) * select(1f, 0f, _e464))));
let _e512 = (*shade);
(*shade) = (_e512 * mix(1f, (0.35f + (0.65f * _e486)), (0.8f * _e476)));
}
if (_e476 < 0f) {
let _e515 = -(_e476);
let _e517 = o[0u];
let _e521 = given.uTime;
let _e525 = (((_e517 * 2.7f) + 0.5f) + (0.06f * sin((_e521 * 0.11f))));
let _e531 = o[0u];
let _e538 = o[1u];
o = (vec2<f32>((_e531 + ((_e476 * -0.06f) * sin((_e525 * 2f)))), (_e538 - ((_e476 * -0.12f) * sin(_e525)))) / vec2((1f - (_e515 * (0.4f + (0.12f * cos(_e525)))))));
let _e554 = (*shade);
(*shade) = (_e554 * (1f + ((_e515 * select(0.42f, 0.2f, _e464)) * (cos((_e525 + 0.6f)) - select(0f, 0.6f, _e464)))));
}
let _e558 = given.uOwn[0i];
phi_6807_ = _e473;
if (_e558 > 0f) {
let _e560 = (0.2667f / _e558);
let _e562 = o;
let _e566 = (_e562 + vec2<f32>(0f, (_e560 * (1f - _e558))));
v = _e566;
let _e568 = v[0u];
let _e570 = v[1u];
let _e571 = v[1u];
o = (vec2<f32>((atan2(_e568, (_e570 + select(0f, 0.00001f, (abs(_e571) < 0.00001f)))) * _e560), (length(_e566) - _e560)) / vec2(mix(1f, 0.44f, _e558)));
phi_6808_ = _e473;
if _e464 {
let _e584 = o[0u];
let _e587 = floor(((_e584 * 0.7878979f) + 0.5f));
let _e589 = o[0u];
o[0u] = (_e589 - (_e587 * 1.2692f));
let _e593 = sfId[1u];
sfId[1u] = (_e593 + (_e587 * 5f));
let _e597 = o[1u];
o[1u] = (_e597 * mix(1f, 1.1f, _e558));
let _e600 = o[0u];
o[0u] = (_e600 * mix(1f, 0.84f, _e558));
phi_6808_ = mix(_e473, 0.55f, _e558);
}
let _e604 = phi_6808_;
phi_6807_ = _e604;
}
let _e606 = phi_6807_;
if _e464 {
let _e607 = o;
o = _e607.yx;
sfHw = _e606;
}
if (_e558 < 0f) {
let _e610 = (-1.5707964f * _e558);
let _e611 = cos(_e610);
let _e612 = sin(_e610);
let _e617 = o;
let _e619 = -(_e558);
o = ((mat2x2<f32>(vec2<f32>(_e611, -(_e612)), vec2<f32>(_e612, _e611)) * _e617) * mix(1f, 1.06f, _e619));
let _e622 = sfHw;
sfHw = mix(_e622, 0.53f, _e619);
}
let _e626 = given.uOwn[1i];
if (_e626 > 0f) {
let _e630 = o;
o = (_e630 * (1f + (1.5f * _e626)));
if !(_e464) {
let _e634 = o[1u];
sfId[0u] = floor(((_e634 * 0.9615385f) + 0.5f));
let _e639 = sfId[0u];
let _e641 = o[1u];
o[1u] = (_e641 - (_e639 * 1.04f));
let _e643 = sfId[0u];
let _e646 = o[0u];
o[0u] = (_e646 + (_e643 * 3.71f));
let _e648 = o[1u];
(*past) = (abs(_e648) - 0.5f);
} else {
let _e651 = sfHw;
let _e654 = vec2<f32>(((2f * _e651) + 0.06f), 1.06f);
let _e655 = o;
let _e658 = floor(((_e655 / _e654) + vec2<f32>(0.5f, 0.5f)));
o = (_e655 - (_e658 * _e654));
let _e662 = sfId;
sfId = (_e662 + (_e658 * vec2<f32>(1f, 3f)));
let _e665 = o[0u];
let _e667 = sfHw;
let _e670 = o[1u];
(*past) = max((abs(_e665) - _e667), (abs(_e670) - 0.5f));
}
} else {
if _e464 {
let _e675 = o[0u];
let _e677 = sfHw;
phi_6809_ = (abs(_e675) - _e677);
} else {
let _e680 = o[1u];
phi_6809_ = (abs(_e680) - 0.5f);
}
let _e684 = phi_6809_;
(*past) = _e684;
}
if (_e626 < 0f) {
let _e688 = o;
o = (_e688 / vec2((1f - (0.75f * _e626))));
sfEdge = (1f + _e626);
}
let _e692 = o;
return _e692;
}
fn sfBox_f(p_6: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
var q_2: vec2<f32>;
let _e461 = (*p_6);
let _e463 = (*b_1);
let _e465 = (*r_1);
let _e467 = ((abs(_e461) - _e463) + vec2(_e465));
q_2 = _e467;
let _e471 = q_2[0u];
let _e473 = q_2[1u];
let _e477 = (*r_1);
return ((length(max(_e467, vec2<f32>(0f, 0f))) + min(max(_e471, _e473), 0f)) - _e477);
}
fn sfCut_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_21: f32;
var param_22: f32;
var param_23: f32;
let _e462 = sfPx;
let _e464 = (*d);
let _e465 = (*w);
let _e466 = sfPx;
let _e470 = sfPx;
param_21 = _e470;
param_22 = -(_e462);
param_23 = (_e464 - max(_e465, (0.5f * _e466)));
let _e471 = sfS_f((&param_21), (&param_22), (&param_23));
let _e472 = (*w);
let _e473 = sfPx;
return (_e471 * min(1f, (_e472 / (0.5f * _e473))));
}
fn hash22_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e460 = (*p_7);
param_24 = _e460;
let _e461 = hash21_f((&param_24));
let _e462 = (*p_7);
param_25 = ((_e462 + vec2(_e461)) + vec2<f32>(17.3f, 17.3f));
let _e466 = hash21_f((&param_25));
return vec2<f32>(_e461, _e466);
}
fn sfDust_f(q_3: ptr<function, vec2<f32>>, n_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_26: f32;
var h_1: vec2<f32>;
var param_27: vec2<f32>;
var v_1: vec2<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
param_26 = 0.4f;
let _e467 = rot_f((&param_26));
let _e468 = (*q_3);
let _e470 = (*n_1);
let _e471 = ((_e467 * _e468) * _e470);
let _e472 = floor(_e471);
let _e473 = (*seed);
param_27 = (_e472 + vec2(_e473));
let _e476 = hash22_f((&param_27));
h_1 = _e476;
let _e480 = (*seed);
param_28 = ((_e472 + vec2<f32>(7.7f, 7.7f)) + vec2(_e480));
let _e483 = hash22_f((&param_28));
v_1 = (((_e471 - _e472) - vec2<f32>(0.1f, 0.1f)) - (_e483 * 0.8f));
let _e487 = h_1[1u];
let _e491 = v_1[0u];
v_1[0u] = (_e491 * (0.3f + (1.4f * _e487)));
let _e493 = v_1;
let _e495 = (*n_1);
let _e497 = h_1[1u];
param_29 = (length(_e493) / _e495);
param_30 = (0.0006f + (0.0024f * pow(_e497, 8f)));
let _e501 = sfCut_f((&param_29), (&param_30));
let _e503 = h_1[0u];
return (_e501 * step(0.72f, _e503));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e458 = (*x_2);
let _e460 = (clamp(_e458, 0f, 1f) * 15f);
let _e462 = i32(floor(_e460));
let _e465 = given.uBands[_e462];
let _e470 = given.uBands[min((_e462 + 1i), 15i)];
return mix(_e465, _e470, fract(_e460));
}
fn sfMark_f(u: ptr<function, f32>, at: ptr<function, f32>, wide: ptr<function, f32>, n_2: ptr<function, f32>, v_2: ptr<function, f32>) -> f32 {
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
let _e470 = (*u);
let _e471 = (*n_2);
let _e473 = floor((_e470 * _e471));
let _e474 = (*u);
let _e475 = (*n_2);
let _e478 = (fract((_e474 * _e475)) - 0.5f);
param_31 = ((_e473 * 0.37f) + 30f);
let _e481 = hash11_f((&param_31));
let _e482 = (*at);
let _e483 = (*n_2);
let _e486 = (*wide);
param_32 = clamp((((_e482 - (_e478 / _e483)) * _e486) + 0.5f), 0f, 1f);
let _e490 = band_f((&param_32));
let _e495 = ((0.011f + (0.046f * _e490)) * (0.6f + (0.6f * _e481)));
let _e499 = (_e481 - 0.5f);
let _e502 = (*n_2);
let _e504 = (*v_2);
param_33 = abs((((_e478 + (0.35f * _e499)) / _e502) + ((0.08f * _e504) * _e499)));
param_34 = (0.0013f + ((0.0019f * _e490) * _e481));
let _e509 = sfCut_f((&param_33), (&param_34));
let _e512 = (*v_2);
param_35 = (_e495 + 0.004f);
param_36 = (_e495 - 0.004f);
param_37 = abs(_e512);
let _e514 = sfS_f((&param_35), (&param_36), (&param_37));
param_38 = vec2<f32>((_e473 * 0.19f), 2f);
let _e518 = noise_f((&param_38));
return (((_e509 * _e514) * step(0.18f, _e518)) * (0.5f + (0.5f * _e490)));
}
fn sfSpot_f(o_1: ptr<function, f32>) -> vec2<f32> {
let _e458 = sfHw;
let _e462 = given.uTime;
let _e464 = (*o_1);
return vec2<f32>(((0.5f * min(_e458, 0.8f)) * sin(((_e462 * 0.11f) + _e464))), (0.06f + (0.13f * cos((_e462 * 0.17f)))));
}
fn sfCrystal_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var to: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var phi_6778_: f32;
var phi_6777_: vec2<f32>;
var phi_6776_: f32;
var phi_6775_: i32;
var phi_6782_: f32;
var phi_6781_: f32;
var phi_6779_: i32;
var phi_6785_: vec2<f32>;
var phi_6793_: f32;
var phi_6792_: f32;
var phi_6790_: f32;
var phi_6786_: vec2<f32>;
var local_3: f32;
var local_4: vec2<f32>;
var local_5: f32;
var local_6: f32;
var local_7: vec2<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: vec2<f32>;
let _e469 = (*p_8);
let _e470 = (_e469 * 7f);
let _e471 = floor(_e470);
to = vec2<f32>(0f, 0f);
phi_6778_ = 9f;
phi_6777_ = vec2<f32>(0f, 0f);
phi_6776_ = 9f;
phi_6775_ = -1i;
loop {
let _e474 = phi_6778_;
let _e476 = phi_6777_;
let _e478 = phi_6776_;
let _e480 = phi_6775_;
local_3 = _e478;
local_4 = _e476;
local_5 = _e474;
if (_e480 <= 1i) {
phi_6782_ = _e474;
phi_6781_ = _e478;
phi_6779_ = -1i;
phi_6785_ = _e476;
loop {
let _e483 = phi_6782_;
let _e485 = phi_6781_;
let _e487 = phi_6779_;
let _e489 = phi_6785_;
local_6 = _e483;
local_7 = _e489;
local_8 = _e485;
if (_e487 <= 1i) {
let _e493 = vec2<f32>(f32(_e487), f32(_e480));
let _e494 = (_e471 + _e493);
param_39 = (_e494 + vec2<f32>(4f, 4f));
let _e496 = hash22_f((&param_39));
let _e498 = ((_e493 + _e496) - (_e470 - _e471));
let _e499 = dot(_e498, _e498);
if (_e499 < _e485) {
to = _e498;
phi_6792_ = _e485;
phi_6790_ = _e499;
phi_6786_ = _e494;
} else {
phi_6793_ = _e483;
if (_e499 < _e483) {
phi_6793_ = _e499;
}
let _e503 = phi_6793_;
phi_6792_ = _e503;
phi_6790_ = _e485;
phi_6786_ = _e489;
}
let _e505 = phi_6792_;
let _e507 = phi_6790_;
let _e509 = phi_6786_;
local_9 = _e505;
local_10 = _e507;
local_11 = _e509;
continue;
} else {
break;
}
continuing {
let _e557 = local_9;
phi_6782_ = _e557;
let _e560 = local_10;
phi_6781_ = _e560;
phi_6779_ = (_e487 + 1i);
let _e564 = local_11;
phi_6785_ = _e564;
}
}
continue;
} else {
break;
}
continuing {
let _e547 = local_6;
phi_6778_ = _e547;
let _e550 = local_7;
phi_6777_ = _e550;
let _e553 = local_8;
phi_6776_ = _e553;
phi_6775_ = (_e480 + 1i);
}
}
let _e513 = to[1u];
let _e515 = to[0u];
let _e517 = atan2(_e513, (_e515 + 0.00001f));
let _e519 = local_3;
let _e520 = sqrt(_e519);
let _e522 = local_4;
param_40 = _e522;
let _e523 = hash21_f((&param_40));
let _e524 = (_e523 * 50f);
param_41 = vec2<f32>(((_e517 * 11f) + _e524), (_e520 * 2.5f));
let _e529 = noise_f((&param_41));
param_42 = vec2<f32>((_e517 * 29f), ((_e520 * 6f) + _e524));
let _e535 = noise_f((&param_42));
param_43 = 0.3f;
param_44 = 0.75f;
param_45 = ((_e529 * 0.65f) + (0.35f * _e535));
let _e538 = sfS_f((&param_43), (&param_44), (&param_45));
let _e540 = local_5;
param_46 = 0.09f;
param_47 = 0f;
param_48 = (sqrt(_e540) - _e520);
let _e543 = sfS_f((&param_46), (&param_47), (&param_48));
return vec2<f32>(_e538, _e543);
}
fn sfPart_f(ps: ptr<function, vec2<f32>>, k_2: ptr<function, i32>) -> f32 {
var phi_6719_: f32;
let _e459 = (*k_2);
if (_e459 == 0i) {
let _e462 = (*ps)[1u];
phi_6719_ = (1f - _e462);
} else {
let _e465 = (*ps)[1u];
phi_6719_ = _e465;
}
let _e467 = phi_6719_;
return sin((_e467 * 1.5707964f));
}
fn sfKink_f(x_3: ptr<function, f32>, seed_1: ptr<function, f32>) -> vec2<f32> {
var param_49: f32;
var param_50: f32;
var phi_6718_: f32;
let _e461 = (*x_3);
let _e462 = floor(_e461);
let _e463 = (*x_3);
let _e466 = (((_e463 - _e462) - 0.5f) * 1.35f);
let _e467 = (*seed_1);
param_49 = (_e462 + _e467);
let _e469 = hash11_f((&param_49));
let _e471 = (*seed_1);
param_50 = ((_e462 + 1f) + _e471);
let _e473 = hash11_f((&param_50));
let _e474 = (_e473 - _e469);
if (abs(_e466) < 0.5f) {
phi_6718_ = (_e474 * 1.35f);
} else {
phi_6718_ = 0f;
}
let _e484 = phi_6718_;
return vec2<f32>(((_e469 + (_e474 * clamp((_e466 + 0.5f), 0f, 1f))) - 0.5f), _e484);
}
fn sfNo_f(ps_1: ptr<function, vec2<f32>>, k_3: ptr<function, i32>) -> f32 {
let _e460 = (*ps_1)[0u];
let _e461 = (*k_3);
let _e463 = (_e460 + f32(_e461));
return (_e463 - (floor((_e463 / 61f)) * 61f));
}
fn sf1_f(x_4: ptr<function, f32>, seed_2: ptr<function, f32>) -> vec2<f32> {
var param_51: f32;
var param_52: f32;
let _e461 = (*x_4);
let _e462 = floor(_e461);
let _e463 = (*x_4);
let _e464 = (_e463 - _e462);
let _e465 = (*seed_2);
param_51 = (_e462 + _e465);
let _e467 = hash11_f((&param_51));
let _e469 = (*seed_2);
param_52 = ((_e462 + 1f) + _e469);
let _e471 = hash11_f((&param_52));
let _e472 = (_e471 - _e467);
return vec2<f32>(((_e467 + (((_e472 * _e464) * _e464) * (3f - (2f * _e464)))) - 0.5f), (((_e472 * 6f) * _e464) * (1f - _e464)));
}
fn sfPose_f(len: ptr<function, f32>, off: ptr<function, f32>) -> vec2<f32> {
var param_53: f32;
var param_54: f32;
var param_55: f32;
let _e463 = given.uTime;
let _e464 = (*len);
let _e466 = (*off);
let _e467 = ((_e463 / _e464) + _e466);
let _e468 = floor(_e467);
param_53 = 0.1f;
param_54 = 0.95f;
param_55 = fract(_e467);
let _e474 = sfS_f((&param_53), (&param_54), (&param_55));
return vec2<f32>((_e468 - (floor((_e468 / 61f)) * 61f)), _e474);
}
fn sfComb_f(q_4: ptr<function, vec2<f32>>, c_8: ptr<function, vec2<f32>>, amp: ptr<function, f32>, n_3: ptr<function, f32>, spread: ptr<function, f32>, width: ptr<function, f32>, seed_3: ptr<function, f32>, len_1: ptr<function, f32>) -> vec2<f32> {
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: i32;
var j: vec2<f32>;
var param_62: f32;
var param_63: f32;
var j2_: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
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
var param_96: vec2<f32>;
var param_97: i32;
var phi_6721_: vec2<f32>;
var phi_6720_: i32;
var phi_6722_: f32;
var phi_6726_: vec2<f32>;
var local_12: vec2<f32>;
let _e510 = (*q_4)[1u];
let _e512 = (*c_8)[0u];
let _e515 = (*amp);
let _e517 = (*n_3);
let _e519 = (*spread);
let _e522 = (*width);
if (abs((_e510 - _e512)) > ((((0.57f * _e515) + ((2.1f * _e517) * _e519)) + (6f * _e522)) + 0.01f)) {
return vec2<f32>(0f, 0f);
}
let _e527 = (*seed_3);
let _e529 = (*len_1);
param_56 = _e529;
param_57 = (_e527 * 0.137f);
let _e530 = sfPose_f((&param_56), (&param_57));
let _e532 = (*q_4)[0u];
param_58 = ((_e532 * 1.25f) + 11f);
let _e535 = (*seed_3);
param_59 = _e535;
let _e536 = sf1_f((&param_58), (&param_59));
let _e540 = given.uTime;
let _e542 = (*seed_3);
phi_6721_ = vec2<f32>(0f, 0f);
phi_6720_ = 0i;
loop {
let _e548 = phi_6721_;
let _e550 = phi_6720_;
local_12 = _e548;
if (_e550 < 2i) {
let _e552 = (*seed_3);
param_60 = _e530;
param_61 = _e550;
let _e554 = sfNo_f((&param_60), (&param_61));
let _e556 = ((_e552 + 31f) + (_e554 * 5.3f));
let _e557 = (*q_4)[0u];
param_62 = (_e557 * 4f);
param_63 = _e556;
let _e559 = sfKink_f((&param_62), (&param_63));
j = _e559;
let _e560 = (*q_4)[0u];
param_64 = (_e560 * 19f);
param_65 = (_e556 + 2f);
let _e563 = sfKink_f((&param_64), (&param_65));
j2_ = _e563;
let _e565 = (*c_8)[1u];
let _e566 = (*amp);
let _e568 = j[1u];
let _e571 = j2_[1u];
let _e576 = (_e565 + (_e566 * ((_e568 * 4f) + (_e571 * 2.4699998f))));
let _e577 = (*q_4)[1u];
let _e578 = (*c_8)[0u];
let _e580 = (*amp);
let _e582 = j[0u];
let _e584 = j2_[0u];
let _e588 = ((_e577 - _e578) - (_e580 * (_e582 + (0.13f * _e584))));
let _e589 = (*spread);
let _e591 = given.uSpace;
let _e595 = j[0u];
let _e598 = ((_e589 * (0.7f + (0.6f * _e591))) * (((2f * _e536.x) + (0.3f * sin(((_e540 * 0.09f) + _e542)))) + (0.5f * _e595)));
let _e600 = max(abs(_e598), 0.0001f);
let _e604 = (*n_3);
let _e606 = (*n_3);
let _e607 = clamp(floor(((_e588 / _e600) + 0.5f)), -(_e604), _e606);
let _e609 = (_e607 * sign(_e598));
let _e615 = ((_e588 - (_e607 * _e600)) / sqrt((1f + (_e576 * _e576))));
let _e616 = (*n_3);
if (_e616 < 0.5f) {
phi_6722_ = 1f;
} else {
param_66 = 0f;
param_67 = 0.01f;
param_68 = _e600;
let _e618 = sfS_f((&param_66), (&param_67), (&param_68));
phi_6722_ = _e618;
}
let _e620 = phi_6722_;
let _e621 = (*width);
let _e622 = (*seed_3);
param_69 = (_e609 + _e622);
let _e624 = hash11_f((&param_69));
let _e626 = (*seed_3);
param_70 = (_e609 + _e626);
let _e628 = hash11_f((&param_70));
let _e632 = (_e621 * mix(0.8f, (0.5f + ((1.5f * _e624) * _e628)), _e620));
let _e633 = abs(_e615);
if (_e633 > ((_e632 * 3f) + 0.008f)) {
phi_6726_ = _e548;
continue;
}
let _e637 = (*q_4)[0u];
param_71 = ((_e637 * 2f) + (_e609 * 5f));
param_72 = (_e556 + (_e609 * 3.1f));
let _e643 = sf1_f((&param_71), (&param_72));
let _e645 = (_e643.x * _e620);
let _e646 = (_e645 + 0.5f);
let _e647 = (*q_4)[0u];
param_73 = vec2<f32>((_e647 * 120f), ((_e609 * 4f) + _e556));
let _e652 = noise_f((&param_73));
let _e653 = (*q_4)[0u];
param_74 = vec2<f32>(((_e653 * 330f) + (_e615 * 300f)), (_e556 + _e609));
let _e659 = noise_f((&param_74));
let _e660 = (_e659 * _e659);
param_75 = 0.35f;
param_76 = 0.7f;
param_77 = _e646;
let _e675 = sfS_f((&param_75), (&param_76), (&param_77));
let _e677 = (((_e632 * (0.15f + ((1.3f * _e646) * _e646))) * (0.6f + (0.7f * _e652))) + (((select(0.1f, 1f, (_e615 > 0f)) * (_e660 * _e660)) * (0.002f + (0.7f * _e632))) * _e675));
let _e678 = (*q_4)[0u];
param_78 = vec2<f32>(((_e678 * 16f) + _e556), ((_e615 * 800f) + (_e609 * 9f)));
let _e685 = noise_f((&param_78));
param_79 = 0.35f;
param_80 = 0.75f;
param_81 = _e685;
let _e686 = sfS_f((&param_79), (&param_80), (&param_81));
param_82 = 0.0015f;
param_83 = 0.005f;
param_84 = _e677;
let _e687 = sfS_f((&param_82), (&param_83), (&param_84));
param_85 = _e633;
param_86 = _e677;
let _e691 = sfCut_f((&param_85), (&param_86));
param_87 = 0.1f;
param_88 = 0.28f;
param_89 = (_e646 + (0.3f * _e652));
let _e694 = sfS_f((&param_87), (&param_88), (&param_89));
let _e698 = ((_e691 * _e694) * (1f - (0.75f * ((_e686 * _e687) * (0.65f - _e645)))));
let _e700 = given.uTone;
param_90 = 0.25f;
param_91 = 0.75f;
param_92 = (_e646 + (0.4f * (_e700 - 0.5f)));
let _e704 = sfS_f((&param_90), (&param_91), (&param_92));
let _e705 = sfPx;
param_93 = 1f;
param_94 = 0.45f;
param_95 = (_e633 / max(_e677, _e705));
let _e708 = sfS_f((&param_93), (&param_94), (&param_95));
param_96 = _e530;
param_97 = _e550;
let _e710 = sfPart_f((&param_96), (&param_97));
phi_6726_ = max(_e548, (vec2<f32>(_e698, ((_e698 * (_e704 * _e708)) * _e710)) * _e710));
continue;
} else {
break;
}
continuing {
let _e717 = phi_6726_;
phi_6721_ = _e717;
phi_6720_ = (_e550 + 1i);
}
}
let _e720 = local_12;
return _e720;
}
fn sfDrops_f(p_9: ptr<function, vec2<f32>>, n_4: ptr<function, f32>, k_4: ptr<function, f32>) -> f32 {
var param_98: f32;
var h_2: vec2<f32>;
var param_99: vec2<f32>;
var phi_6763_: f32;
var phi_6762_: i32;
var phi_6766_: f32;
var phi_6764_: i32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
param_98 = 0.5f;
let _e463 = rot_f((&param_98));
let _e464 = (*p_9);
let _e466 = (*n_4);
let _e467 = ((_e463 * _e464) * _e466);
let _e468 = floor(_e467);
phi_6763_ = 9f;
phi_6762_ = -1i;
loop {
let _e472 = phi_6763_;
let _e474 = phi_6762_;
local_13 = _e472;
if (_e474 <= 1i) {
phi_6766_ = _e472;
phi_6764_ = -1i;
loop {
let _e477 = phi_6766_;
let _e479 = phi_6764_;
local_14 = _e477;
if (_e479 <= 1i) {
let _e483 = vec2<f32>(f32(_e479), f32(_e474));
let _e485 = (*k_4);
param_99 = ((_e468 + _e483) + vec2(((_e485 - (floor((_e485 / 61f)) * 61f)) * 1.3f)));
let _e493 = hash22_f((&param_99));
h_2 = _e493;
let _e501 = h_2[0u];
let _e504 = h_2[1u];
let _e506 = h_2[0u];
local_15 = min(_e477, ((length(((((_e467 - _e468) - vec2<f32>(0.5f, 0.5f)) - _e483) - ((_e493 - vec2<f32>(0.5f, 0.5f)) * 0.7f))) - 0.05f) - (((0.42f * _e501) * _e504) * (0.3f + (0.7f * _e506)))));
continue;
} else {
break;
}
continuing {
let _e524 = local_15;
phi_6766_ = _e524;
phi_6764_ = (_e479 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e520 = local_14;
phi_6763_ = _e520;
phi_6762_ = (_e474 + 1i);
}
}
let _e514 = (*n_4);
let _e516 = local_13;
return (_e516 / _e514);
}
fn smin_f(a_2: ptr<function, f32>, b_2: ptr<function, f32>, k_5: ptr<function, f32>) -> f32 {
let _e460 = (*b_2);
let _e461 = (*a_2);
let _e464 = (*k_5);
let _e467 = clamp((0.5f + ((0.5f * (_e460 - _e461)) / _e464)), 0f, 1f);
let _e468 = (*b_2);
let _e469 = (*a_2);
let _e471 = (*k_5);
return (mix(_e468, _e469, _e467) - ((_e471 * _e467) * (1f - _e467)));
}
fn sfPaint_f(p_10: ptr<function, vec2<f32>>, k_6: ptr<function, f32>, age: ptr<function, f32>, m: ptr<function, f32>) -> vec3<f32> {
var w_1: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var fine: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var h_3: vec4<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var v_3: vec2<f32>;
var param_126: f32;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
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
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: vec2<f32>;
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
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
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
var phi_6767_: f32;
var phi_6768_: f32;
var phi_6769_: f32;
var phi_6774_: f32;
var phi_6773_: f32;
var phi_6770_: i32;
var local_16: f32;
var local_17: f32;
let _e554 = sfHw;
let _e556 = min(1f, (_e554 * 1.1764705f));
let _e557 = (*p_10);
let _e559 = (*k_6);
param_100 = ((_e557 * 2.6f) + vec2((_e559 * 3.1f)));
let _e563 = noise_f((&param_100));
let _e564 = (*p_10);
let _e566 = (*k_6);
param_101 = (((_e564 * 2.6f) + vec2((_e566 * 3.1f))) + vec2<f32>(40f, 40f));
let _e571 = noise_f((&param_101));
let _e573 = (vec2<f32>(_e563, _e571) - vec2<f32>(0.5f, 0.5f));
w_1 = _e573;
let _e574 = (*p_10);
let _e576 = (*k_6);
param_102 = ((_e574 * 17f) + vec2(_e576));
let _e579 = noise_f((&param_102));
let _e580 = (*p_10);
let _e582 = (*k_6);
param_103 = (((_e580 * 17f) + vec2(_e582)) + vec2<f32>(30f, 30f));
let _e586 = noise_f((&param_103));
let _e588 = (vec2<f32>(_e579, _e586) - vec2<f32>(0.5f, 0.5f));
fine = _e588;
let _e589 = (*p_10);
let _e590 = (*age);
let _e596 = ((_e589 + (_e573 * (0.15f + (0.05f * _e590)))) + (_e588 * 0.016f));
let _e599 = given.uOwn[3i];
let _e600 = max(_e599, 0f);
let _e602 = max(-(_e599), 0f);
let _e603 = (*k_6);
param_104 = ((_e603 * 1.7f) + 1f);
let _e606 = hash11_f((&param_104));
let _e607 = (*k_6);
param_105 = ((_e607 * 1.7f) + 2f);
let _e610 = hash11_f((&param_105));
let _e611 = (*k_6);
param_106 = ((_e611 * 1.7f) + 3f);
let _e614 = hash11_f((&param_106));
let _e615 = (*k_6);
param_107 = ((_e615 * 1.7f) + 4f);
let _e618 = hash11_f((&param_107));
h_3 = (vec4<f32>(_e606, _e610, _e614, _e618) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f));
let _e622 = (0.5f + (0.5f * _e556));
let _e624 = given.uTone;
let _e626 = (0.6f + (0.8f * _e624));
let _e627 = (*age);
let _e629 = (*m);
let _e635 = ((((0.03f * _e627) + (0.05f * _e629)) + (0.13f * _e602)) + (0.05f * _e600));
let _e637 = given.uSpace;
let _e638 = (0.006f * _e637);
let _e639 = (0.002f + _e638);
let _e641 = h_3[0u];
let _e646 = h_3[1u];
let _e654 = given.uDrone;
let _e661 = h_3[2u];
let _e666 = h_3[3u];
param_108 = ((length(((_e596 - vec2<f32>(((-0.36f + (0.12f * _e641)) * _e556), (-0.1f + (0.12f * _e646)))) * vec2<f32>(0.9f, 1.15f))) - ((0.1f + (0.17f * _e654)) * _e622)) - _e635);
param_109 = ((length((_e596 - vec2<f32>(((-0.02f + (0.3f * _e661)) * _e556), (-0.27f + (0.08f * _e666))))) - ((0.05f + (0.1f * _e654)) * _e622)) - _e635);
param_110 = 0.1f;
let _e677 = smin_f((&param_108), (&param_109), (&param_110));
let _e678 = h_3[1u];
let _e682 = h_3[0u];
let _e691 = min(_e677, ((length((_e596 - vec2<f32>(((0.3f + (0.3f * _e678)) * _e556), (-0.32f + (0.1f * _e682))))) - 0.025f) - (0.04f * _e654)));
phi_6767_ = _e691;
if (_e602 > 0f) {
phi_6767_ = mix(_e691, (((length(((_e596 - vec2<f32>((-0.1f * _e556), -0.12f)) * vec2<f32>(0.62f, 1f))) - 0.3f) - (0.06f * _e654)) - (_e635 * 0.4f)), _e602);
}
let _e705 = phi_6767_;
let _e706 = (_e600 > 0f);
phi_6768_ = _e705;
if _e706 {
param_111 = _e596;
param_112 = 5.2f;
let _e707 = (*k_6);
param_113 = _e707;
let _e708 = sfDrops_f((&param_111), (&param_112), (&param_113));
phi_6768_ = mix(_e705, max(_e708, (_e705 - 0.26f)), _e600);
}
let _e713 = phi_6768_;
let _e714 = (-0.002f - _e638);
param_114 = _e639;
param_115 = _e714;
param_116 = _e713;
let _e715 = sfS_f((&param_114), (&param_115), (&param_116));
let _e717 = (*k_6);
param_117 = ((_e596 * 6f) + vec2(_e717));
let _e720 = noise_f((&param_117));
param_118 = ((_e713 + 0.007f) * 166.66667f);
let _e723 = sfBell_f((&param_118));
let _e724 = (0.4f * _e720);
param_119 = 0f;
param_120 = -0.2f;
param_121 = _e713;
let _e726 = sfS_f((&param_119), (&param_120), (&param_121));
param_122 = (((_e713 + 0.04f) + (0.03f * _e720)) * 249.99998f);
let _e734 = sfBell_f((&param_122));
param_123 = 0f;
param_124 = 0.6f;
param_125 = _e654;
let _e740 = sfS_f((&param_123), (&param_124), (&param_125));
let _e744 = h_3[2u];
param_126 = (-0.42f + (0.35f * _e744));
let _e747 = rot_f((&param_126));
let _e748 = (*p_10);
let _e750 = h_3[3u];
v_3 = (_e747 * (_e748 - vec2<f32>((0.1f * _e556), (0.08f + (0.1f * _e750)))));
let _e757 = v_3[0u];
v_3[0u] = (_e757 / _e556);
let _e759 = v_3[0u];
let _e761 = h_3[0u];
let _e767 = fine[0u];
let _e771 = v_3[1u];
v_3[1u] = (_e771 + ((0.09f * sin(((_e759 * 2.9f) + (_e761 * 6f)))) + (0.006f * _e767)));
let _e774 = given.uPad;
let _e782 = ((((0.03f + (0.1f * _e774)) * _e622) * (1f + (0.9f * _e602))) + (0.3f * _e635));
let _e783 = v_3[0u];
let _e785 = (*k_6);
let _e787 = v_3[1u];
param_127 = vec2<f32>(((_e783 * 2.4f) + _e785), (_e787 * 85f));
let _e790 = noise_f((&param_127));
let _e792 = v_3[0u];
let _e794 = v_3[1u];
let _e796 = (*k_6);
param_128 = vec2<f32>((_e792 * 5f), ((_e794 * 210f) + _e796));
let _e799 = noise_f((&param_128));
let _e801 = ((0.6f * _e790) + (0.4f * _e799));
let _e802 = h_3[1u];
param_129 = -0.35f;
param_130 = (0.62f + (0.2f * _e802));
let _e805 = v_3[0u];
param_131 = _e805;
let _e806 = sfS_f((&param_129), (&param_130), (&param_131));
let _e807 = v_3[1u];
let _e813 = w_1[0u];
let _e815 = ((abs(_e807) + (0.03f * (_e801 - 0.5f))) + (0.02f * _e813));
param_132 = (_e806 - 0.22f);
param_133 = (_e806 - 0.06f);
param_134 = _e801;
let _e818 = sfS_f((&param_132), (&param_133), (&param_134));
param_135 = _e782;
param_136 = (_e782 - 0.01f);
param_137 = _e815;
let _e820 = sfS_f((&param_135), (&param_136), (&param_137));
param_138 = -0.51f;
param_139 = -0.47f;
let _e822 = v_3[0u];
param_140 = _e822;
let _e823 = sfS_f((&param_138), (&param_139), (&param_140));
let _e824 = ((_e818 * _e820) * _e823);
let _e825 = v_3;
let _e833 = (length((((_e825 + vec2<f32>(0.5f, 0f)) + (_e573 * 0.1f)) * vec2<f32>(_e556, 1f))) - (_e782 * 1.15f));
param_141 = _e639;
param_142 = _e714;
param_143 = _e833;
let _e834 = sfS_f((&param_141), (&param_142), (&param_143));
param_144 = (_e782 - 0.03f);
param_145 = (_e782 - 0.012f);
param_146 = _e815;
let _e841 = sfS_f((&param_144), (&param_145), (&param_146));
param_147 = ((_e833 + 0.006f) * 166.66667f);
let _e848 = sfBell_f((&param_147));
let _e852 = max((_e824 * ((0.25f + ((0.75f * _e801) * _e801)) + ((0.5f * _e626) * _e841))), (_e834 * ((0.6f + _e724) + (_e626 * _e848))));
phi_6769_ = _e852;
if _e706 {
let _e854 = (*k_6);
param_148 = (_e596 + vec2<f32>(3.7f, 3.7f));
param_149 = 4.4f;
param_150 = (_e854 + 5f);
let _e856 = sfDrops_f((&param_148), (&param_149), (&param_150));
let _e861 = v_3[1u];
param_151 = (_e782 + 0.22f);
param_152 = (_e782 - 0.05f);
param_153 = abs(_e861);
let _e863 = sfS_f((&param_151), (&param_152), (&param_153));
param_154 = -0.6f;
param_155 = -0.4f;
let _e865 = v_3[0u];
param_156 = _e865;
let _e866 = sfS_f((&param_154), (&param_155), (&param_156));
param_157 = 0.7f;
param_158 = 0.3f;
let _e868 = v_3[0u];
param_159 = _e868;
let _e869 = sfS_f((&param_157), (&param_158), (&param_159));
param_160 = -0.1f;
param_161 = 0.1f;
param_162 = (((_e824 + _e834) - 0.25f) + (((0.5f * _e863) * _e866) * _e869));
let _e872 = sfS_f((&param_160), (&param_161), (&param_162));
param_163 = _e639;
param_164 = _e714;
param_165 = _e856;
let _e873 = sfS_f((&param_163), (&param_164), (&param_165));
param_166 = ((_e856 + 0.006f) * 166.66667f);
let _e878 = sfBell_f((&param_166));
phi_6769_ = mix(_e852, ((_e873 * _e872) * ((0.4f + _e724) + (_e626 * _e878))), _e600);
}
let _e884 = phi_6769_;
param_167 = 0f;
param_168 = 0.55f;
param_169 = _e774;
let _e885 = sfS_f((&param_167), (&param_168), (&param_169));
let _e890 = given.uPhrase;
let _e892 = given.uKeys;
let _e894 = max(_e890, (0.8f * _e892));
phi_6774_ = 0f;
if (_e894 > 0.005f) {
let _e897 = (*p_10)[0u];
let _e899 = (*k_6);
let _e902 = floor(((_e897 * 11f) + (_e899 * 3f)));
let _e903 = (*k_6);
param_170 = (_e902 + _e903);
let _e905 = hash11_f((&param_170));
let _e906 = (*k_6);
param_171 = ((_e902 + _e906) + 70f);
let _e909 = hash11_f((&param_171));
let _e911 = (*k_6);
let _e915 = (_e909 - 0.5f);
let _e919 = (*k_6);
param_172 = 0f;
param_173 = 0.5f;
param_174 = _e894;
let _e931 = sfS_f((&param_172), (&param_173), (&param_174));
let _e935 = (*m);
let _e939 = (*p_10);
let _e944 = (length(((_e939 - vec2<f32>(((((_e902 + 0.5f) - (_e911 * 3f)) * 0.09090909f) + (0.02f * _e915)), ((0.27f + (0.07f * sin(((_e902 * 0.9f) + _e919)))) + (0.12f * _e915)))) + (_e588 * 0.012f))) - (((0.004f + (((0.036f * _e905) * _e905) * _e905)) * _e931) * ((0.6f + (0.5f * _e894)) + (0.5f * _e935))));
param_175 = 0.003f;
param_176 = -0.003f;
param_177 = _e944;
let _e945 = sfS_f((&param_175), (&param_176), (&param_177));
param_178 = ((_e944 + 0.004f) * 249.99998f);
let _e949 = sfBell_f((&param_178));
param_179 = 0f;
param_180 = 0.3f;
param_181 = _e894;
let _e953 = sfS_f((&param_179), (&param_180), (&param_181));
phi_6774_ = ((_e945 * (0.55f + ((0.7f * _e626) * _e949))) * _e953);
}
let _e956 = phi_6774_;
phi_6773_ = _e956;
phi_6770_ = 0i;
loop {
let _e958 = phi_6773_;
let _e960 = phi_6770_;
local_16 = _e958;
if (_e960 < 4i) {
let _e963 = (*k_6);
let _e964 = (f32(_e960) * 7f);
param_182 = ((_e963 + _e964) + 11f);
let _e967 = hash11_f((&param_182));
let _e968 = (*k_6);
param_183 = ((_e968 + _e964) + 12f);
let _e971 = hash11_f((&param_183));
let _e973 = (0.12f + (0.35f * _e967));
let _e980 = (_e971 * 40f);
let _e983 = vec2<f32>(cos(_e980), sin(_e980));
let _e984 = (*p_10);
let _e987 = ((_e984 - vec2<f32>((((_e971 - 0.5f) * 1.3f) * _e556), ((_e967 - 0.5f) * 0.7f))) + (_e983 * _e973));
let _e989 = (length(_e987) + 0.0001f);
param_184 = abs((_e989 - _e973));
param_185 = 0.0011f;
let _e995 = sfCut_f((&param_184), (&param_185));
let _e996 = (_e973 * _e973);
param_186 = (1f - (0.012f / _e996));
param_187 = (1f - (0.008f / _e996));
param_188 = dot((_e987 / vec2(_e989)), _e983);
let _e1001 = sfS_f((&param_186), (&param_187), (&param_188));
local_17 = (_e958 + ((_e995 * _e1001) * 0.8f));
continue;
} else {
break;
}
continuing {
let _e1015 = local_17;
phi_6773_ = _e1015;
phi_6770_ = (_e960 + 1i);
}
}
let _e1007 = local_16;
return vec3<f32>(((_e715 * (((0.22f + _e724) + (0.55f * _e726)) + (_e626 * ((0.7f * _e723) + (0.3f * _e734))))) * (0.2f + (0.85f * _e740))), (_e884 * (0.18f + (0.95f * _e885))), _e1007);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_489_: bool;
var phi_496_: bool;
var phi_503_: bool;
let _e459 = (*uv)[0u];
let _e460 = (_e459 < 0f);
phi_489_ = _e460;
if !(_e460) {
let _e462 = (*uv)[0u];
phi_489_ = (_e462 > 1f);
}
let _e465 = phi_489_;
phi_496_ = _e465;
if !(_e465) {
let _e468 = (*uv)[1u];
phi_496_ = (_e468 < 0f);
}
let _e471 = phi_496_;
phi_503_ = _e471;
if !(_e471) {
let _e474 = (*uv)[1u];
phi_503_ = (_e474 > 1f);
}
let _e477 = phi_503_;
if _e477 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e478 = (*uv);
let _e479 = textureSample(uMapT, uMapS, _e478);
return _e479;
}
fn sfMap_f(x_5: ptr<function, f32>, y: ptr<function, f32>) -> f32 {
var param_189: vec2<f32>;
let _e460 = (*x_5);
let _e461 = sfHw;
let _e466 = (*y);
param_189 = vec2<f32>(((_e460 / (2f * max(_e461, 0.8f))) + 0.5f), _e466);
let _e468 = piece_f((&param_189));
return _e468.w;
}
fn sfInk_f(house: ptr<function, vec3<f32>>, k_7: ptr<function, i32>) -> vec3<f32> {
var param_190: i32;
let _e460 = (*k_7);
param_190 = _e460;
let _e461 = sfKind_f((&param_190));
let _e462 = (*house);
let _e465 = (*k_7);
let _e470 = (*k_7);
let _e473 = given.uKind[_e470];
let _e474 = (*k_7);
let _e477 = given.uKind[_e474];
let _e484 = given.uOwn[6i];
return -(log(clamp(mix(mix(_e462, ((_e461 * _e461) * _e461), vec3(select(0.18f, 0.07f, (_e465 == 1i)))), ((_e473 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e477 * 0.65f))) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(max(_e484, 0f))), vec3<f32>(0.012f, 0.012f, 0.012f), vec3<f32>(0.98f, 0.98f, 0.98f))));
}
fn sfLeader_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_5: vec2<f32>;
var param_191: vec3<f32>;
var param_192: i32;
var param_193: vec3<f32>;
var param_194: i32;
var param_195: f32;
var param_196: f32;
var ps_2: vec2<f32>;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var T: vec3<f32>;
var param_200: vec2<f32>;
var param_201: i32;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var param_207: i32;
var param_208: vec2<f32>;
var param_209: i32;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: i32;
var s2_: vec2<f32>;
var param_216: f32;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: vec2<f32>;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec2<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var cr: vec2<f32>;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: f32;
var param_250: f32;
var param_251: f32;
var v_4: vec2<f32>;
var param_252: f32;
var param_253: f32;
var param_254: f32;
var o_2: vec2<f32>;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: f32;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: vec3<f32>;
var param_265: i32;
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
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: f32;
var param_283: f32;
var tr: vec3<f32>;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: f32;
var phi_6794_: f32;
var phi_6795_: f32;
var phi_6796_: vec2<f32>;
var phi_6799_: vec3<f32>;
var phi_6800_: vec3<f32>;
var phi_6801_: vec3<f32>;
var phi_6803_: vec3<f32>;
let _e568 = (*p_11);
let _e570 = given.uTime;
let _e578 = (_e568 + (vec2<f32>(sin((_e570 * 0.31f)), sin(((_e570 * 0.43f) + 1f))) * 0.0025f));
q_5 = _e578;
param_191 = vec3<f32>(0.02f, 0.4f, 0.6f);
param_192 = 0i;
let _e579 = sfInk_f((&param_191), (&param_192));
param_193 = vec3<f32>(0.98f, 0.32f, 0.07f);
param_194 = 1i;
let _e580 = sfInk_f((&param_193), (&param_194));
let _e582 = (*p_11)[1u];
let _e585 = (*p_11)[0u];
param_195 = _e585;
param_196 = (0.5f - _e582);
let _e586 = sfMap_f((&param_195), (&param_196));
param_197 = 11f;
param_198 = 0f;
let _e587 = sfPose_f((&param_197), (&param_198));
ps_2 = _e587;
let _e588 = sfId;
if any((_e588 != vec2<f32>(0f, 0f))) {
let _e592 = ps_2[0u];
let _e593 = sfId;
param_199 = (_e593 + vec2<f32>(5f, 5f));
let _e595 = hash21_f((&param_199));
let _e598 = (_e592 + floor((40f * _e595)));
ps_2[0u] = (_e598 - (floor((_e598 / 61f)) * 61f));
}
let _e605 = ps_2;
param_200 = _e605;
param_201 = 0i;
let _e606 = sfNo_f((&param_200), (&param_201));
let _e607 = (0.5f * fract((_e570 * 0.09090909f)));
param_202 = _e578;
param_203 = _e606;
param_204 = (0.5f + _e607);
param_205 = _e586;
let _e609 = sfPaint_f((&param_202), (&param_203), (&param_204), (&param_205));
let _e610 = ps_2;
param_206 = _e610;
param_207 = 0i;
let _e611 = sfPart_f((&param_206), (&param_207));
let _e613 = ps_2;
param_208 = _e613;
param_209 = 1i;
let _e614 = sfNo_f((&param_208), (&param_209));
param_210 = _e578;
param_211 = _e614;
param_212 = _e607;
param_213 = _e586;
let _e615 = sfPaint_f((&param_210), (&param_211), (&param_212), (&param_213));
let _e616 = ps_2;
param_214 = _e616;
param_215 = 1i;
let _e617 = sfPart_f((&param_214), (&param_215));
T = ((_e609 * _e611) + (_e615 * _e617));
let _e621 = q_5[0u];
param_216 = ((_e621 * 0.5f) + 20f);
param_217 = 29f;
let _e624 = sf1_f((&param_216), (&param_217));
s2_ = _e624;
let _e627 = s2_[0u];
let _e631 = s2_[1u];
let _e635 = given.uMic;
param_218 = (_e578 + vec2<f32>(20f, 0f));
param_219 = vec2<f32>((0.13f + (0.16f * _e627)), (0.08f * _e631));
param_220 = (0.022f + (0.12f * _e635));
param_221 = 0f;
param_222 = 0f;
param_223 = (0.0022f + (0.0015f * _e635));
param_224 = 101f;
param_225 = 1.6f;
let _e640 = sfComb_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222), (&param_223), (&param_224), (&param_225));
let _e644 = T[2u];
T[2u] = (_e644 + (0.9f * _e640.x));
let _e647 = T[0u];
let _e649 = T[1u];
param_226 = ((_e578 * 3.4f) + vec2<f32>(3f, 3f));
let _e653 = noise_f((&param_226));
param_227 = 0.4f;
param_228 = 0.62f;
param_229 = ((_e653 * 0.8f) + (0.4f * _e586));
let _e657 = sfS_f((&param_227), (&param_228), (&param_229));
param_230 = 0f;
param_231 = 0.5f;
let _e659 = given.uTexture;
param_232 = _e659;
let _e660 = sfS_f((&param_230), (&param_231), (&param_232));
param_233 = 0.1f;
param_234 = 0.4f;
param_235 = (_e647 + _e649);
let _e662 = sfS_f((&param_233), (&param_234), (&param_235));
let _e663 = ((_e657 * _e660) * _e662);
let _e666 = given.uOwn[4i];
let _e667 = max(_e666, 0f);
let _e668 = (_e667 > 0f);
phi_6794_ = _e663;
if _e668 {
param_236 = ((_e578 * 2.1f) + vec2<f32>(9f, 9f));
let _e671 = noise_f((&param_236));
param_237 = 0.3f;
param_238 = 0.55f;
param_239 = _e671;
let _e672 = sfS_f((&param_237), (&param_238), (&param_239));
phi_6794_ = mix(_e663, ((0.4f + (0.6f * _e672)) * (0.65f + (0.35f * _e659))), _e667);
}
let _e680 = phi_6794_;
phi_6795_ = _e680;
if (_e666 < 0f) {
phi_6795_ = (_e680 * (1f + _e666));
}
let _e685 = phi_6795_;
if (_e685 > 0.004f) {
if _e668 {
phi_6796_ = (_e578 * (1f - (0.5f * _e667)));
} else {
phi_6796_ = _e578;
}
let _e691 = phi_6796_;
param_240 = _e691;
let _e692 = sfCrystal_f((&param_240));
cr = (_e692 * _e685);
if _e668 {
let _e695 = cr[0u];
let _e703 = T[0u];
T[0u] = (_e703 + ((_e667 * (0.12f + ((0.55f * _e695) * (0.6f + (0.5f * _e586))))) * _e685));
}
let _e708 = cr[0u];
let _e711 = T;
let _e713 = (_e711.xy * ((1f - (0.6f * _e685)) + (0.85f * _e708)));
T[0u] = _e713.x;
T[1u] = _e713.y;
let _e717 = cr[1u];
let _e719 = T[2u];
T[2u] = (_e719 + (0.12f * _e717));
}
let _e721 = T[0u];
let _e723 = T[1u];
let _e727 = given.uEnergy;
let _e731 = T[2u];
let _e733 = ((((_e579 * _e721) + (_e580 * _e723)) * (0.87f + (0.3f * _e727))) + (vec3<f32>(2.5f, 2.9f, 2.4f) * _e731));
let _e735 = given.uCue;
phi_6799_ = _e733;
if (_e735 > 0.005f) {
let _e737 = clamp(_e735, 0f, 1f);
let _e738 = (*p_11)[0u];
param_241 = vec2<f32>((_e738 * 7f), 2f);
let _e741 = noise_f((&param_241));
let _e742 = (*p_11)[0u];
param_242 = vec2<f32>((_e742 * 23f), 4f);
let _e745 = noise_f((&param_242));
let _e748 = (*p_11)[1u];
let _e754 = ((_e748 - (0.38f - (1.1f * (1f - _e737)))) - (0.12f * (_e741 + (0.5f * _e745))));
param_243 = 0f;
param_244 = 0.006f;
param_245 = _e754;
let _e755 = sfS_f((&param_243), (&param_244), (&param_245));
param_246 = 0.55f;
param_247 = 0f;
param_248 = _e754;
let _e756 = sfS_f((&param_246), (&param_247), (&param_248));
param_249 = 0f;
param_250 = 0.35f;
param_251 = _e737;
let _e771 = sfS_f((&param_249), (&param_250), (&param_251));
phi_6799_ = (_e733 + ((((_e580 * 0.5f) * (_e755 * _e756)) * ((0.55f + (1.3f * exp(((-(_e754) * _e754) * 2500f)))) + (0.5f * exp((_e754 * -14f))))) * _e771));
}
let _e775 = phi_6799_;
let _e777 = given.uHits;
phi_6800_ = _e775;
if (_e777 > 0.01f) {
param_252 = 2.6f;
let _e779 = sfSpot_f((&param_252));
let _e780 = (_e578 - _e779);
v_4 = _e780;
let _e781 = length(_e780);
let _e782 = (_e781 + 0.0001f);
let _e784 = v_4[1u];
let _e786 = v_4[0u];
let _e791 = fract(((atan2(_e784, (_e786 + 0.00001f)) * 0.15915494f) + 1f));
let _e792 = (_e791 * 17f);
let _e793 = floor(_e792);
param_253 = (_e793 + 5f);
let _e795 = hash11_f((&param_253));
param_254 = (_e793 + 45f);
let _e797 = hash11_f((&param_254));
let _e802 = ((0.08f + (0.16f * _e795)) * (1f - (0.3f * _e777)));
let _e807 = ((fract(_e792) - 0.5f) * _e782);
let _e810 = vec2<f32>(((_e782 - _e802) * 0.6f), (_e807 * 0.36959913f));
o_2 = _e810;
param_255 = (vec2<f32>((_e791 * 15.299999f), 3f) + (_e780 * 20f));
let _e816 = noise_f((&param_255));
let _e824 = o_2[1u];
param_256 = _e802;
param_257 = 0.04f;
param_258 = _e782;
let _e826 = sfS_f((&param_256), (&param_257), (&param_258));
let _e833 = min(((_e781 + -0.0449f) - (0.022f * _e816)), min(((length(_e810) - (0.011f * _e797)) - 0.002f), select(1f, ((abs(_e824) - (0.0035f * _e826)) - 0.0004f), (_e782 < _e802))));
param_259 = ((_e780 * 14f) + vec2<f32>(20f, 20f));
let _e839 = noise_f((&param_259));
let _e841 = (((_e781 + -0.1849f) + (0.06f * _e777)) - (0.03f * _e839));
param_260 = 0.008f;
param_261 = -0.008f;
param_262 = _e841;
let _e843 = sfS_f((&param_260), (&param_261), (&param_262));
param_263 = (_e841 * 100f);
let _e846 = sfBell_f((&param_263));
param_264 = vec3<f32>(0.95f, 0.14f, 0.07f);
param_265 = 4i;
let _e854 = sfInk_f((&param_264), (&param_265));
let _e855 = sfPx;
let _e857 = sfPx;
param_266 = (2f * _e855);
param_267 = (-2f * _e857);
param_268 = _e833;
let _e859 = sfS_f((&param_266), (&param_267), (&param_268));
param_269 = ((_e833 + 0.005f) * 200f);
let _e863 = sfBell_f((&param_269));
phi_6800_ = ((_e775 + ((((_e580 * 0.16f) * _e843) * (0.6f + (1.5f * _e846))) * clamp((_e777 * 2f), 0f, 1f))) + (((_e854 * _e859) * (0.7f + (0.6f * _e863))) * clamp((_e777 * 1.5f), 0f, 1f)));
}
let _e872 = phi_6800_;
let _e873 = sfHw;
let _e875 = q_5[0u];
let _e878 = q_5[1u];
param_270 = _e878;
let _e879 = q_5[1u];
param_271 = _e879;
param_272 = 1f;
param_273 = 64f;
param_274 = ((_e873 - 0.062f) - _e875);
let _e880 = sfMark_f((&param_270), (&param_271), (&param_272), (&param_273), (&param_274));
let _e882 = sfEdge;
let _e886 = given.uLoop;
let _e888 = ((_e886 * 2f) - 1f);
param_275 = 1f;
param_276 = 0.8f;
param_277 = abs(_e888);
let _e890 = sfS_f((&param_275), (&param_276), (&param_277));
let _e891 = (*p_11)[0u];
let _e892 = sfHw;
param_278 = ((_e891 - (_e888 * (_e892 + 0.15f))) * 3f);
let _e897 = sfBell_f((&param_278));
let _e899 = (*p_11);
let _e900 = sfHw;
let _e903 = (_e899 - vec2<f32>((-0.12f * _e900), 0.12f));
let _e904 = dot(_e903, _e903);
let _e914 = q_5[0u];
let _e916 = q_5[1u];
param_279 = vec2<f32>((_e914 * 430f), (_e916 * 1.6f));
let _e919 = noise_f((&param_279));
let _e920 = (_e919 * _e919);
let _e921 = (_e920 * _e920);
param_280 = (_e578 * 5f);
let _e925 = noise_f((&param_280));
param_281 = _e578;
param_282 = 17f;
param_283 = 3f;
let _e929 = sfDust_f((&param_281), (&param_282), (&param_283));
let _e932 = ((((vec3<f32>(0.965f, 0.945f, 0.895f) * (1f - ((0.17f * _e904) / (1f + (0.6f * _e904))))) * (0.955f + (0.05f * (_e890 * _e897)))) * ((1f - (0.06f * _e921)) - (0.03f * _e925))) * (1f - (0.6f * _e929)));
let _e935 = given.uOwn[2i];
phi_6801_ = _e932;
if (_e935 < 0f) {
let _e939 = given.uKind[0i];
phi_6801_ = mix(_e932, (_e932 * (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e939 * 1.05f))), vec3(-(_e935)));
}
let _e947 = phi_6801_;
let _e949 = exp(-((_e872 + ((vec3<f32>(3.25f, 3.77f, 3.1200001f) * _e880) * _e882))));
let _e950 = (_e947 * _e949);
let _e951 = sfInv;
phi_6803_ = _e950;
if (_e951 > 0f) {
tr = _e949;
let _e954 = tr[0u];
let _e956 = tr[1u];
let _e958 = tr[2u];
let _e961 = tr[0u];
let _e962 = tr[1u];
let _e963 = tr[2u];
let _e965 = max(_e961, max(_e962, _e963));
param_284 = 0.04f;
param_285 = 1f;
param_286 = (1f - min(_e954, min(_e956, _e958)));
let _e970 = sfS_f((&param_284), (&param_285), (&param_286));
let _e978 = given.uLevel;
let _e983 = sfInv;
phi_6803_ = mix(_e950, ((vec3<f32>(0.016f, 0.015f, 0.018f) + vec3((0.02f * _e921))) + ((((_e949 / vec3(max(_e965, 0.04f))) * _e970) * mix(0.62f, 1f, _e965)) * (0.82f + (0.2f * _e978)))), vec3(_e983));
}
let _e987 = phi_6803_;
let _e988 = q_5[0u];
let _e989 = sfHw;
let _e992 = q_5[1u];
param_287 = vec2<f32>(((_e988 + _e989) - 0.075f), ((fract((_e992 * 2.1008403f)) - 0.5f) * 0.476f));
param_288 = vec2<f32>(0.052f, 0.04f);
param_289 = 0.016f;
let _e998 = sfBox_f((&param_287), (&param_288), (&param_289));
let _e999 = abs(_e998);
let _e1004 = max(_e998, 0f);
let _e1010 = sfEdge;
let _e1014 = sfPx;
let _e1017 = sfPx;
param_290 = _e1017;
param_291 = -(_e1014);
param_292 = (_e998 + 0.002f);
let _e1018 = sfS_f((&param_290), (&param_291), (&param_292));
let _e1019 = sfEdge;
return mix((_e987 * (1f - (((0.42f * exp((_e999 * -260f))) + (0.1f * exp((_e1004 * -50f)))) * _e1010))), vec3<f32>(0.995f, 0.985f, 0.955f), vec3((_e1018 * _e1019)));
}
fn sfStar_f(v_5: ptr<function, vec2<f32>>, s: ptr<function, f32>) -> f32 {
var param_293: f32;
var param_294: vec2<f32>;
var param_295: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var param_305: f32;
var phi_6744_: f32;
var phi_6743_: i32;
var phi_6745_: f32;
var local_18: f32;
var local_19: f32;
param_293 = 0.5f;
let _e472 = rot_f((&param_293));
let _e473 = (*v_5);
(*v_5) = (_e472 * _e473);
let _e476 = (*v_5)[1u];
(*v_5)[1u] = (_e476 * 1.35f);
let _e478 = (*v_5);
param_294 = (_e478 * 60f);
let _e480 = noise_f((&param_294));
let _e481 = (*v_5);
param_295 = ((_e481 * 60f) + vec2<f32>(9f, 9f));
let _e484 = noise_f((&param_295));
let _e488 = (*v_5);
(*v_5) = (_e488 + ((vec2<f32>(_e480, _e484) - vec2<f32>(0.5f, 0.5f)) * 0.006f));
let _e490 = (*v_5);
let _e492 = (length(_e490) + 0.0001f);
phi_6744_ = 0f;
phi_6743_ = 0i;
loop {
let _e494 = phi_6744_;
let _e496 = phi_6743_;
local_18 = _e494;
if (_e496 < 2i) {
let _e498 = (_e496 == 0i);
let _e499 = select(8f, 13f, _e498);
let _e500 = (*v_5)[1u];
let _e502 = (*v_5)[0u];
let _e507 = f32(_e496);
let _e511 = (fract((((atan2(_e500, (_e502 + 0.00001f)) * 0.15915494f) + 1f) + (0.031f * _e507))) * _e499);
let _e514 = (floor(_e511) + (40f * _e507));
param_296 = (_e514 + 3f);
let _e516 = hash11_f((&param_296));
param_297 = (_e514 + 51f);
let _e518 = hash11_f((&param_297));
if _e498 {
phi_6745_ = (0.05f + (0.1f * _e516));
} else {
phi_6745_ = (0.1f + ((0.24f * _e516) * _e516));
}
let _e533 = phi_6745_;
let _e534 = (*s);
let _e539 = ((((1f - _e534) * _e533) * 0.6f) + (0.015f * _e518));
param_298 = _e533;
param_299 = (_e533 * 0.6f);
param_300 = _e492;
let _e541 = sfS_f((&param_298), (&param_299), (&param_300));
param_301 = (_e539 - 0.008f);
param_302 = (_e539 + 0.012f);
param_303 = _e492;
let _e544 = sfS_f((&param_301), (&param_302), (&param_303));
param_304 = (((abs(((fract(_e511) - 0.3f) - (0.4f * _e518))) * _e492) * 6.2831855f) / _e499);
param_305 = ((0.0042f * clamp((1f - (_e492 / _e533)), 0f, 1f)) * (0.35f + _e518));
let _e552 = sfCut_f((&param_304), (&param_305));
local_19 = max(_e494, ((_e541 * _e544) * _e552));
continue;
} else {
break;
}
continuing {
let _e560 = local_19;
phi_6744_ = _e560;
phi_6743_ = (_e496 + 1i);
}
}
let _e557 = local_18;
return _e557;
}
fn sfCoil_f(q_6: ptr<function, vec2<f32>>, y0_: ptr<function, f32>, r_2: ptr<function, f32>, seed_4: ptr<function, f32>) -> f32 {
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: vec2<f32>;
var param_310: i32;
var o_3: vec2<f32>;
var param_311: f32;
var param_312: f32;
var param_313: vec2<f32>;
var param_314: i32;
var phi_6728_: f32;
var phi_6727_: i32;
var phi_6734_: vec2<f32>;
var phi_6733_: vec2<f32>;
var phi_6731_: f32;
var phi_6729_: i32;
var phi_6737_: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: vec2<f32>;
var local_24: vec2<f32>;
var local_25: f32;
let _e472 = (*q_6)[1u];
let _e473 = (*y0_);
let _e476 = (*r_2);
if (abs((_e472 - _e473)) > (_e476 + 0.05f)) {
return 0f;
}
param_306 = 1.9f;
param_307 = 0.3f;
let _e479 = sfPose_f((&param_306), (&param_307));
let _e480 = (*q_6);
param_308 = (_e480 * 30f);
let _e482 = noise_f((&param_308));
phi_6728_ = 0f;
phi_6727_ = 0i;
loop {
let _e486 = phi_6728_;
let _e488 = phi_6727_;
local_21 = _e486;
if (_e488 < 2i) {
let _e490 = (*seed_4);
param_309 = _e479;
param_310 = _e488;
let _e491 = sfNo_f((&param_309), (&param_310));
let _e493 = (_e490 + (_e491 * 3.7f));
let _e495 = (*q_6)[0u];
let _e498 = (floor((_e495 * 100f)) - 10f);
let _e499 = (*r_2);
let _e500 = (*q_6)[0u];
let _e508 = (*y0_);
let _e509 = (*q_6)[0u];
let _e519 = (*q_6)[0u];
let _e524 = (((_e498 * 0.48999998f) + (_e493 * 1.9f)) + (1.1f * sin(((_e519 * 12.3f) + _e493))));
o_3 = vec2<f32>(cos(_e524), sin(_e524));
phi_6734_ = vec2<f32>(0f, 0f);
phi_6733_ = vec2<f32>(0f, 0f);
phi_6731_ = 1f;
phi_6729_ = 0i;
loop {
let _e529 = phi_6734_;
let _e531 = phi_6733_;
let _e533 = phi_6731_;
let _e535 = phi_6729_;
local_20 = _e533;
if (_e535 <= 21i) {
let _e538 = o_3[0u];
let _e541 = o_3[1u];
let _e543 = o_3[0u];
let _e545 = (vec2<f32>(((0.35f * _e538) - _e541), _e543) * (_e499 * (0.55f + (0.45f * sin(((_e500 * 7.36f) + (_e493 * 2.3f)))))));
let _e550 = (vec2<f32>(((_e498 + f32(_e535)) * 0.01f), (_e508 + (0.02f * sin(((_e509 * 19.6f) + _e493))))) + _e545);
local_23 = _e545;
local_24 = _e550;
phi_6737_ = _e533;
if (_e535 > 0i) {
let _e552 = (_e550 - _e531);
let _e553 = (*q_6);
let _e554 = (_e553 - _e531);
let _e559 = clamp((dot(_e554, _e552) / max(dot(_e552, _e552), 0.00000001f)), 0f, 1f);
phi_6737_ = min(_e533, length(((_e554 - (_e552 * _e559)) - ((((_e545 + _e529) * 0.061f) * _e559) * (1f - _e559)))));
}
let _e571 = phi_6737_;
let _e572 = o_3;
o_3 = (mat2x2<f32>(vec2<f32>(0.88233f, 0.47063f), vec2<f32>(-0.47063f, 0.88233f)) * _e572);
local_25 = _e571;
continue;
} else {
break;
}
continuing {
let _e590 = local_23;
phi_6734_ = _e590;
let _e593 = local_24;
phi_6733_ = _e593;
let _e596 = local_25;
phi_6731_ = _e596;
phi_6729_ = (_e535 + 1i);
}
}
let _e576 = local_20;
param_311 = _e576;
param_312 = (0.0012f + (0.0022f * _e482));
let _e577 = sfCut_f((&param_311), (&param_312));
param_313 = _e479;
param_314 = _e488;
let _e578 = sfPart_f((&param_313), (&param_314));
local_22 = max(_e486, (_e577 * _e578));
continue;
} else {
break;
}
continuing {
let _e586 = local_22;
phi_6728_ = _e586;
phi_6727_ = (_e488 + 1i);
}
}
let _e583 = local_21;
return _e583;
}
fn sfOver_f(under: ptr<function, vec3<f32>>, light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e459 = (*under);
let _e461 = (*light);
return (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - _e459) * (vec3<f32>(1f, 1f, 1f) - min(_e461, vec3<f32>(0.97f, 0.97f, 0.97f)))));
}
fn sfLay_f(under_1: ptr<function, vec3<f32>>, tint: ptr<function, vec3<f32>>, cut: ptr<function, vec2<f32>>, gain: ptr<function, f32>) -> vec3<f32> {
var param_315: vec3<f32>;
var param_316: vec3<f32>;
let _e463 = (*tint);
let _e465 = (*cut)[1u];
let _e467 = (*cut)[0u];
let _e472 = (*cut)[0u];
let _e474 = (*gain);
let _e476 = (*under_1);
param_315 = _e476;
param_316 = ((mix(_e463, vec3<f32>(1f, 0.965f, 0.9f), vec3((_e465 / max(_e467, 0.01f)))) * _e472) * _e474);
let _e477 = sfOver_f((&param_315), (&param_316));
return _e477;
}
fn sfTint_f(house_1: ptr<function, vec3<f32>>, k_8: ptr<function, i32>) -> vec3<f32> {
var param_317: i32;
let _e460 = (*house_1);
let _e461 = (*k_8);
param_317 = _e461;
let _e462 = sfKind_f((&param_317));
let _e465 = given.uOwn[6i];
return mix(_e460, _e462, vec3((0.22f + (0.78f * max(_e465, 0f)))));
}
fn sfHatch_f(q_7: ptr<function, vec2<f32>>, n_5: ptr<function, f32>, ang: ptr<function, f32>, want: ptr<function, f32>, seed_5: ptr<function, f32>) -> f32 {
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: vec2<f32>;
var param_322: i32;
var h_4: vec2<f32>;
var param_323: vec2<f32>;
var f_1: vec2<f32>;
var param_324: f32;
var param_325: f32;
var param_326: f32;
var param_327: f32;
var param_328: vec2<f32>;
var param_329: f32;
var param_330: f32;
var param_331: f32;
var param_332: f32;
var param_333: f32;
var param_334: f32;
var param_335: f32;
var param_336: f32;
var param_337: f32;
var param_338: f32;
var param_339: f32;
var param_340: vec2<f32>;
var param_341: i32;
var phi_6740_: f32;
var phi_6739_: i32;
var local_26: f32;
var local_27: f32;
let _e488 = (*want);
if (_e488 < 0.005f) {
return 0f;
}
let _e490 = (*seed_5);
param_318 = 2.7f;
param_319 = (_e490 * 0.31f);
let _e492 = sfPose_f((&param_318), (&param_319));
let _e493 = (*ang);
param_320 = _e493;
let _e494 = rot_f((&param_320));
let _e495 = (*q_7);
let _e497 = (*n_5);
let _e498 = ((_e494 * _e495) * _e497);
let _e499 = floor(_e498);
phi_6740_ = 0f;
phi_6739_ = 0i;
loop {
let _e501 = phi_6740_;
let _e503 = phi_6739_;
local_26 = _e501;
if (_e503 < 2i) {
let _e505 = (*seed_5);
param_321 = _e492;
param_322 = _e503;
let _e506 = sfNo_f((&param_321), (&param_322));
param_323 = (_e499 + vec2((_e505 + (_e506 * 1.7f))));
let _e511 = hash22_f((&param_323));
h_4 = _e511;
let _e513 = h_4[1u];
param_324 = ((_e513 - 0.5f) * 0.7f);
let _e516 = rot_f((&param_324));
f_1 = (_e516 * ((_e498 - _e499) - vec2<f32>(0.5f, 0.5f)));
let _e521 = h_4[0u];
let _e523 = h_4[0u];
param_325 = _e523;
param_326 = (_e521 + 0.15f);
let _e524 = (*want);
param_327 = _e524;
let _e525 = sfS_f((&param_325), (&param_326), (&param_327));
let _e527 = f_1[1u];
let _e529 = floor((_e527 * 17f));
let _e530 = h_4[0u];
param_328 = vec2<f32>(_e529, (_e530 * 91f));
let _e533 = hash21_f((&param_328));
let _e534 = f_1[1u];
let _e538 = (_e533 - 0.5f);
let _e542 = f_1[0u];
let _e543 = h_4[1u];
param_329 = 0.42f;
param_330 = 0.2f;
param_331 = (abs((_e529 + 0.5f)) * 0.05882353f);
let _e554 = sfS_f((&param_329), (&param_330), (&param_331));
let _e555 = ((0.46f * (0.35f + (0.65f * _e533))) * _e554);
let _e556 = f_1[0u];
let _e558 = (_e556 + (0.14f * _e538));
param_332 = (_e555 + 0.001f);
param_333 = (_e555 * 0.3f);
param_334 = abs(_e558);
let _e562 = sfS_f((&param_332), (&param_333), (&param_334));
param_335 = (-0.01f - _e555);
param_336 = (0.1f - _e555);
param_337 = _e558;
let _e566 = sfS_f((&param_335), (&param_336), (&param_337));
let _e567 = (_e562 * _e566);
let _e570 = (*n_5);
param_338 = (abs(((((fract((_e534 * 17f)) - 0.5f) + (0.5f * _e538)) + (_e542 * (_e543 - 0.5f))) * 0.05882353f)) / _e570);
param_339 = ((0.0016f * _e567) * (0.5f + _e533));
let _e575 = sfCut_f((&param_338), (&param_339));
param_340 = _e492;
param_341 = _e503;
let _e577 = sfPart_f((&param_340), (&param_341));
local_27 = max(_e501, (((_e525 * _e567) * _e575) * _e577));
continue;
} else {
break;
}
continuing {
let _e585 = local_27;
phi_6740_ = _e585;
phi_6739_ = (_e503 + 1i);
}
}
let _e582 = local_26;
return _e582;
}
fn sfSlip_f(q_8: ptr<function, vec2<f32>>, seed_6: ptr<function, f32>, len_2: ptr<function, f32>) -> f32 {
var param_342: f32;
var param_343: f32;
var h_5: vec2<f32>;
var param_344: vec2<f32>;
var param_345: i32;
var param_346: vec2<f32>;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: vec2<f32>;
var param_351: f32;
var param_352: f32;
var param_353: vec2<f32>;
var param_354: i32;
var phi_6742_: f32;
var phi_6741_: i32;
var local_28: f32;
var local_29: f32;
let _e474 = (*seed_6);
let _e476 = (*len_2);
param_342 = _e476;
param_343 = (_e474 * 0.21f);
let _e477 = sfPose_f((&param_342), (&param_343));
let _e479 = (*q_8)[0u];
let _e480 = (*seed_6);
let _e482 = (_e479 + (_e480 * 0.37f));
let _e484 = floor((_e482 * 0.625f));
phi_6742_ = 0f;
phi_6741_ = 0i;
loop {
let _e486 = phi_6742_;
let _e488 = phi_6741_;
local_28 = _e486;
if (_e488 < 2i) {
let _e490 = (*seed_6);
param_344 = _e477;
param_345 = _e488;
let _e491 = sfNo_f((&param_344), (&param_345));
param_346 = vec2<f32>(_e484, (_e490 + _e491));
let _e494 = hash22_f((&param_346));
h_5 = _e494;
let _e497 = (_e482 - ((_e484 + 0.5f) * 1.6f));
let _e499 = h_5[0u];
let _e503 = (*q_8)[1u];
let _e506 = h_5[1u];
let _e512 = h_5[1u];
let _e515 = h_5[0u];
param_347 = 0.12f;
param_348 = (0.2f + (0.5f * _e512));
param_349 = abs((_e497 - (0.2f * _e515)));
let _e519 = sfS_f((&param_347), (&param_348), (&param_349));
let _e520 = (1f - _e519);
let _e524 = (*seed_6);
param_350 = vec2<f32>((_e497 * 60f), _e524);
let _e526 = noise_f((&param_350));
param_351 = abs((((_e503 - 0.04f) - ((_e506 - 0.5f) * 0.35f)) - (((_e499 - 0.5f) * 1.1f) * _e497)));
param_352 = ((0.0014f * _e520) * (0.4f + _e526));
let _e529 = sfCut_f((&param_351), (&param_352));
param_353 = _e477;
param_354 = _e488;
let _e531 = sfPart_f((&param_353), (&param_354));
local_29 = max(_e486, ((_e529 * _e520) * _e531));
continue;
} else {
break;
}
continuing {
let _e539 = local_29;
phi_6742_ = _e539;
phi_6741_ = (_e488 + 1i);
}
}
let _e536 = local_28;
return _e536;
}
fn sfScratches_f(p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_9: vec2<f32>;
var param_355: f32;
var param_356: f32;
var param_357: f32;
var param_358: vec2<f32>;
var param_359: vec2<f32>;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: vec2<f32>;
var param_365: vec2<f32>;
var param_366: f32;
var param_367: vec2<f32>;
var param_368: f32;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: vec2<f32>;
var param_374: i32;
var param_375: vec2<f32>;
var param_376: f32;
var param_377: f32;
var param_378: vec2<f32>;
var param_379: i32;
var param_380: vec3<f32>;
var param_381: vec3<f32>;
var param_382: vec2<f32>;
var param_383: vec2<f32>;
var param_384: vec2<f32>;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: f32;
var param_390: f32;
var param_391: f32;
var param_392: f32;
var param_393: f32;
var param_394: f32;
var param_395: f32;
var param_396: f32;
var param_397: vec3<f32>;
var param_398: vec3<f32>;
var s0_: vec2<f32>;
var param_399: f32;
var param_400: f32;
var s1_: vec2<f32>;
var param_401: f32;
var param_402: f32;
var s2_1: vec2<f32>;
var param_403: f32;
var param_404: f32;
var param_405: vec2<f32>;
var param_406: f32;
var param_407: f32;
var param_408: vec2<f32>;
var param_409: f32;
var param_410: f32;
var param_411: f32;
var param_412: f32;
var param_413: f32;
var param_414: vec3<f32>;
var param_415: vec3<f32>;
var param_416: f32;
var param_417: f32;
var param_418: vec2<f32>;
var param_419: f32;
var param_420: f32;
var param_421: f32;
var param_422: f32;
var param_423: f32;
var param_424: f32;
var param_425: vec2<f32>;
var param_426: f32;
var param_427: f32;
var param_428: f32;
var param_429: f32;
var param_430: vec2<f32>;
var param_431: f32;
var param_432: f32;
var param_433: f32;
var param_434: f32;
var param_435: vec3<f32>;
var param_436: i32;
var param_437: vec3<f32>;
var param_438: vec3<f32>;
var param_439: f32;
var param_440: f32;
var param_441: f32;
var param_442: f32;
var param_443: f32;
var param_444: vec2<f32>;
var param_445: vec2<f32>;
var param_446: f32;
var param_447: f32;
var param_448: f32;
var param_449: f32;
var param_450: f32;
var param_451: f32;
var param_452: vec3<f32>;
var param_453: i32;
var param_454: vec3<f32>;
var param_455: vec3<f32>;
var param_456: vec2<f32>;
var param_457: f32;
var param_458: f32;
var param_459: f32;
var param_460: f32;
var param_461: f32;
var param_462: f32;
var param_463: vec2<f32>;
var param_464: vec2<f32>;
var param_465: f32;
var param_466: f32;
var param_467: f32;
var param_468: f32;
var param_469: f32;
var param_470: f32;
var param_471: i32;
var param_472: vec3<f32>;
var param_473: vec3<f32>;
var param_474: vec2<f32>;
var param_475: f32;
var param_476: vec2<f32>;
var param_477: f32;
var param_478: f32;
var param_479: f32;
var param_480: f32;
var param_481: f32;
var param_482: f32;
var param_483: vec3<f32>;
var param_484: i32;
var param_485: vec3<f32>;
var param_486: vec3<f32>;
var param_487: vec2<f32>;
var param_488: vec2<f32>;
var param_489: f32;
var param_490: f32;
var param_491: f32;
var param_492: f32;
var param_493: f32;
var param_494: f32;
var param_495: i32;
var param_496: vec3<f32>;
var param_497: vec3<f32>;
var param_498: vec2<f32>;
var param_499: f32;
var param_500: f32;
var param_501: f32;
var param_502: f32;
var param_503: f32;
var param_504: f32;
var param_505: vec3<f32>;
var param_506: vec3<f32>;
var hp: vec2<f32>;
var param_507: vec2<f32>;
var param_508: vec2<f32>;
var param_509: f32;
var param_510: f32;
var param_511: f32;
var param_512: f32;
var param_513: f32;
var param_514: f32;
var param_515: f32;
var param_516: f32;
var param_517: f32;
var param_518: vec3<f32>;
var param_519: i32;
var param_520: vec2<f32>;
var param_521: f32;
var param_522: f32;
var param_523: vec3<f32>;
var param_524: vec3<f32>;
var phi_6748_: vec3<f32>;
var phi_6750_: vec3<f32>;
var phi_6749_: i32;
var local_30: vec3<f32>;
var phi_6754_: vec3<f32>;
var phi_6751_: f32;
var phi_6755_: vec3<f32>;
var phi_6756_: vec3<f32>;
var phi_6757_: vec3<f32>;
var phi_6758_: vec3<f32>;
var phi_6759_: vec2<f32>;
var phi_6761_: vec3<f32>;
var local_31: vec3<f32>;
var local_32: vec3<f32>;
let _e634 = (*p_12)[0u];
let _e637 = given.uTravel;
let _e643 = (*p_12)[1u];
let _e645 = given.uTime;
let _e650 = vec2<f32>(((_e634 + 8f) + (6f * sin((_e637 * 0.0018f)))), (_e643 + (0.0015f * sin((_e645 * 0.7f)))));
q_9 = _e650;
let _e653 = given.uOwn[6i];
let _e654 = max(_e653, 0f);
let _e657 = given.uOwn[3i];
let _e658 = max(_e657, 0f);
let _e660 = max(-(_e657), 0f);
let _e663 = given.uOwn[4i];
let _e664 = max(_e663, 0f);
let _e666 = max(-(_e663), 0f);
let _e670 = ((1f + (1.1f * _e658)) - (0.93f * _e660));
let _e674 = ((1f + (0.9f * _e658)) - (0.9f * _e660));
let _e676 = (1f + (0.8f * _e664));
let _e684 = given.uOwn[1i];
let _e690 = given.uOwn[0i];
let _e694 = (((1f - (0.35f * _e664)) * (1f + (2.2f * _e666))) * ((1f + (0.9f * max(_e684, 0f))) + (0.6f * max(_e690, 0f))));
let _e696 = given.uLoop;
let _e698 = ((_e696 * 2f) - 1f);
param_355 = 1f;
param_356 = 0.86f;
param_357 = abs(_e698);
let _e700 = sfS_f((&param_355), (&param_356), (&param_357));
let _e701 = (*p_12);
let _e702 = sfHw;
param_358 = (_e701 - vec2<f32>((_e698 * (_e702 + 0.1f)), 0.02f));
param_359 = vec2<f32>(0.245f, 0.335f);
param_360 = 0.03f;
let _e707 = sfBox_f((&param_358), (&param_359), (&param_360));
param_361 = 0.03f;
param_362 = -0.03f;
param_363 = _e707;
let _e708 = sfS_f((&param_361), (&param_362), (&param_363));
let _e709 = (_e708 * _e700);
param_364 = (_e650 * vec2<f32>(2f, 4f));
let _e711 = noise_f((&param_364));
let _e712 = (0.7f * _e711);
let _e715 = q_9[0u];
let _e718 = q_9[1u];
param_365 = vec2<f32>((_e715 * 1.4f), (_e718 * 420f));
let _e721 = noise_f((&param_365));
let _e722 = (_e721 * _e721);
let _e724 = (*p_12);
param_366 = (length((_e724 - vec2<f32>(-0.3f, 0.1f))) * 1.26f);
let _e728 = sfBell_f((&param_366));
let _e731 = given.uOwn[2i];
phi_6748_ = vec3<f32>(0.066f, 0.046f, 0.037f);
if (_e731 < 0f) {
let _e735 = given.uKind[0i];
phi_6748_ = mix(vec3<f32>(0.066f, 0.046f, 0.037f), (((_e735 * _e735) * 0.55f) + vec3<f32>(0.012f, 0.012f, 0.012f)), vec3(-(_e731)));
}
let _e743 = phi_6748_;
let _e750 = given.uLevel;
let _e758 = abs(_e707);
let _e770 = q_9[0u];
let _e772 = q_9[1u];
param_367 = vec2<f32>((_e770 * 2f), (_e772 * 30f));
let _e775 = noise_f((&param_367));
param_368 = 0.3f;
param_369 = 0.7f;
param_370 = _e775;
let _e776 = sfS_f((&param_368), (&param_369), (&param_370));
let _e779 = (0.2f * _e709);
let _e784 = given.uEnergy;
let _e786 = (((0.74f + _e779) + (0.12f * _e750)) + (0.12f * _e784));
param_371 = 3.1f;
param_372 = 0f;
let _e787 = sfPose_f((&param_371), (&param_372));
phi_6750_ = ((((_e743 * (0.35f + (0.9f * (_e712 + 0.15f)))) * ((0.5f + (0.8f * _e728)) + (0.5f * _e750))) + (((vec3<f32>(0.075f, 0.042f, 0.02f) * _e709) * (_e712 + 0.65f)) + (((vec3<f32>(0.1f, 0.06f, 0.03f) * _e700) * exp((_e758 * -60f))) * 0.5f))) + (((vec3<f32>(0.16f, 0.14f, 0.12f) * (_e722 * _e722)) * (0.25f + (0.6f * _e709))) * _e776));
phi_6749_ = 0i;
loop {
let _e789 = phi_6750_;
let _e791 = phi_6749_;
local_30 = _e789;
local_32 = _e789;
if (_e791 < 2i) {
param_373 = _e787;
param_374 = _e791;
let _e793 = sfNo_f((&param_373), (&param_374));
param_375 = _e650;
param_376 = 19f;
param_377 = _e793;
let _e794 = sfDust_f((&param_375), (&param_376), (&param_377));
let _e797 = given.uHigh;
param_378 = _e787;
param_379 = _e791;
let _e801 = sfPart_f((&param_378), (&param_379));
param_380 = _e789;
param_381 = (((vec3<f32>(1f, 0.965f, 0.9f) * _e794) * (0.3f + (0.35f * _e797))) * _e801);
let _e803 = sfOver_f((&param_380), (&param_381));
local_31 = _e803;
continue;
} else {
break;
}
continuing {
let _e1155 = local_31;
phi_6750_ = _e1155;
phi_6749_ = (_e791 + 1i);
}
}
let _e806 = given.uCue;
let _e1160 = local_32;
phi_6754_ = _e1160;
if (_e806 > 0.005f) {
let _e808 = clamp(_e806, 0f, 1f);
let _e811 = sfHw;
let _e813 = (*p_12)[1u];
param_382 = vec2<f32>((_e813 * 7f), 3f);
let _e816 = noise_f((&param_382));
let _e819 = (*p_12)[1u];
param_383 = vec2<f32>((_e819 * 90f), 1f);
let _e822 = noise_f((&param_383));
let _e825 = (*p_12)[1u];
let _e828 = (*p_12)[0u];
let _e829 = (((((mix(-0.75f, 1.25f, (1f - _e808)) * _e811) + (0.07f * _e816)) + (0.03f * _e822)) - (0.25f * _e825)) - _e828);
let _e830 = q_9[0u];
let _e832 = (*p_12)[1u];
param_384 = vec2<f32>((_e830 * 2.2f), (_e832 * 85f));
let _e835 = noise_f((&param_384));
let _e836 = (*p_12)[1u];
let _e838 = q_9[0u];
param_385 = 0f;
param_386 = 0.012f;
param_387 = _e829;
let _e846 = sfS_f((&param_385), (&param_386), (&param_387));
param_388 = 0.75f;
param_389 = 0f;
param_390 = (_e829 + (0.35f * (_e835 - 0.5f)));
let _e850 = sfS_f((&param_388), (&param_389), (&param_390));
param_391 = 0.27f;
param_392 = 0.255f;
param_393 = (abs(((_e836 - 0.02f) + (0.03f * sin((_e838 * 5f))))) + (0.03f * _e835));
let _e852 = sfS_f((&param_391), (&param_392), (&param_393));
let _e853 = ((_e846 * _e850) * _e852);
let _e859 = (0.5f * _e835);
param_394 = 0f;
param_395 = 0.4f;
param_396 = _e808;
let _e869 = sfS_f((&param_394), (&param_395), (&param_396));
let _e872 = local_30;
param_397 = _e872;
param_398 = ((((mix(vec3<f32>(0.55f, 0.1f, 0.02f), vec3<f32>(1f, 0.45f, 0.1f), vec3((0.25f + _e859))) * (0.35f + _e859)) + ((vec3<f32>(1f, 0.45f, 0.1f) * (exp(((-(_e829) * _e829) * 900f)) * _e853)) * 0.6f)) * _e853) * _e869);
let _e873 = sfOver_f((&param_397), (&param_398));
phi_6754_ = _e873;
}
let _e875 = phi_6754_;
let _e876 = q_9[0u];
param_399 = (_e876 * 0.75f);
param_400 = 3f;
let _e878 = sf1_f((&param_399), (&param_400));
s0_ = _e878;
let _e879 = q_9[0u];
param_401 = (_e879 * 1.5f);
param_402 = 17f;
let _e881 = sf1_f((&param_401), (&param_402));
s1_ = _e881;
let _e882 = q_9[0u];
param_403 = (_e882 * 0.5f);
param_404 = 29f;
let _e884 = sf1_f((&param_403), (&param_404));
s2_1 = _e884;
if (_e657 != 0f) {
let _e886 = s0_;
s0_ = (_e886 * _e670);
let _e888 = s1_;
s1_ = (_e888 * _e670);
let _e890 = s2_1;
s2_1 = (_e890 * _e670);
}
param_405 = _e650;
param_406 = 4f;
param_407 = 7f;
let _e892 = sfSlip_f((&param_405), (&param_406), (&param_407));
let _e893 = (0.4f * _e892);
let _e895 = given.uMid;
phi_6751_ = _e893;
if (_e895 > 0.05f) {
param_408 = _e650;
param_409 = 1f;
param_410 = 2.1f;
let _e897 = sfSlip_f((&param_408), (&param_409), (&param_410));
param_411 = 0.05f;
param_412 = 0.6f;
param_413 = _e895;
let _e899 = sfS_f((&param_411), (&param_412), (&param_413));
phi_6751_ = max(_e893, ((_e897 * 0.9f) * _e899));
}
let _e903 = phi_6751_;
param_414 = _e875;
param_415 = (vec3<f32>(0.75f, 0.8f, 0.82f) * _e903);
let _e905 = sfOver_f((&param_414), (&param_415));
let _e907 = given.uTexture;
phi_6755_ = _e905;
if (_e907 > 0.004f) {
let _e909 = (*p_12)[1u];
let _e911 = (*p_12)[0u];
param_416 = _e911;
param_417 = (0.5f - _e909);
let _e912 = sfMap_f((&param_416), (&param_417));
let _e916 = q_9[0u];
let _e918 = q_9[1u];
param_418 = vec2<f32>((_e916 * 1.7f), ((_e918 * 2f) + 5f));
let _e922 = noise_f((&param_418));
param_419 = 0.3f;
param_420 = 0.65f;
param_421 = _e922;
let _e923 = sfS_f((&param_419), (&param_420), (&param_421));
let _e925 = (*p_12)[1u];
param_422 = 0.42f;
param_423 = 0.22f;
param_424 = abs((_e925 - 0.02f));
let _e928 = sfS_f((&param_422), (&param_423), (&param_424));
let _e929 = (((_e907 * (0.45f + (0.5f * _e912))) * _e923) * _e928);
param_425 = _e650;
param_426 = 3.6f;
param_427 = 0.95f;
param_428 = _e929;
param_429 = 5f;
let _e930 = sfHatch_f((&param_425), (&param_426), (&param_427), (&param_428), (&param_429));
param_430 = _e650;
param_431 = 4.3f;
param_432 = -0.5f;
param_433 = (_e929 * 0.9f);
param_434 = 23f;
let _e932 = sfHatch_f((&param_430), (&param_431), (&param_432), (&param_433), (&param_434));
param_435 = vec3<f32>(1f, 0.45f, 0.1f);
param_436 = 2i;
let _e934 = sfTint_f((&param_435), (&param_436));
param_437 = _e905;
param_438 = (((mix(_e934, vec3<f32>(1f, 0.965f, 0.9f), vec3<f32>(0.1f, 0.1f, 0.1f)) * max(_e930, _e932)) * _e786) * 0.9f);
let _e939 = sfOver_f((&param_437), (&param_438));
phi_6755_ = _e939;
}
let _e941 = phi_6755_;
let _e943 = given.uDrone;
phi_6756_ = _e941;
if (_e943 > 0.004f) {
let _e945 = (*p_12)[0u];
param_439 = _e945;
param_440 = 0.84f;
let _e946 = sfMap_f((&param_439), (&param_440));
param_441 = 0f;
param_442 = 0.18f;
param_443 = _e943;
let _e947 = sfS_f((&param_441), (&param_442), (&param_443));
let _e949 = s0_[0u];
let _e953 = s0_[1u];
let _e973 = given.uLow;
param_444 = _e650;
param_445 = vec2<f32>((-0.155f + (0.13f * _e949)), (0.0975f * _e953));
param_446 = (0.035f * _e674);
param_447 = floor(((5f + (5f * _e664)) - (4f * _e666)));
param_448 = ((((0.018f + (0.015f * _e943)) * mix(1f, 1.6f, _e666)) * _e676) / (1f + (0.6f * _e664)));
param_449 = ((((0.0014f + (0.0024f * _e943)) + (0.0016f * _e973)) + (0.003f * _e946)) * _e694);
param_450 = 211f;
param_451 = 1.9f;
let _e979 = sfComb_f((&param_444), (&param_445), (&param_446), (&param_447), (&param_448), (&param_449), (&param_450), (&param_451));
param_452 = vec3<f32>(0.2f, 0.78f, 0.9f);
param_453 = 0i;
let _e980 = sfTint_f((&param_452), (&param_453));
param_454 = _e941;
param_455 = _e980;
param_456 = _e979;
param_457 = (_e947 * _e786);
let _e982 = sfLay_f((&param_454), (&param_455), (&param_456), (&param_457));
phi_6756_ = _e982;
}
let _e984 = phi_6756_;
let _e986 = given.uPad;
phi_6757_ = _e984;
if (_e986 > 0.004f) {
let _e988 = (*p_12)[0u];
param_458 = _e988;
param_459 = 0.5f;
let _e989 = sfMap_f((&param_458), (&param_459));
param_460 = 0f;
param_461 = 0.18f;
param_462 = _e986;
let _e990 = sfS_f((&param_460), (&param_461), (&param_462));
let _e992 = s1_[0u];
let _e996 = s1_[1u];
param_463 = _e650;
param_464 = vec2<f32>((0.04f + (0.3f * _e992)), (0.45f * _e996));
param_465 = (0.2f * _e674);
param_466 = floor(((2f + (5f * _e664)) - (1.5f * _e666)));
param_467 = (((0.022f + (0.026f * _e986)) * _e676) / (1f + (0.4f * _e664)));
param_468 = (((0.0016f + (0.0026f * _e986)) + (0.003f * _e989)) * _e694);
param_469 = 307f;
param_470 = 1.6f;
let _e1016 = sfComb_f((&param_463), (&param_464), (&param_465), (&param_466), (&param_467), (&param_468), (&param_469), (&param_470));
param_471 = 1i;
let _e1017 = sfKind_f((&param_471));
param_472 = _e984;
param_473 = mix(vec3<f32>(1f, 0.45f, 0.1f), _e1017, vec3((0.1f + (0.9f * _e654))));
param_474 = _e1016;
param_475 = (_e990 * _e786);
let _e1023 = sfLay_f((&param_472), (&param_473), (&param_474), (&param_475));
phi_6757_ = _e1023;
}
let _e1025 = phi_6757_;
let _e1027 = given.uPhrase;
let _e1029 = given.uKeys;
let _e1031 = max(_e1027, (0.8f * _e1029));
phi_6758_ = _e1025;
if (_e1031 > 0.004f) {
let _e1034 = s0_[0u];
param_476 = _e650;
param_477 = (0.2f + (0.1f * clamp(_e1034, -0.7f, 0.7f)));
param_478 = ((0.02f + (0.07f * _e1031)) * (1f - (0.6f * _e660)));
param_479 = 7f;
let _e1043 = sfCoil_f((&param_476), (&param_477), (&param_478), (&param_479));
param_480 = 0f;
param_481 = 0.2f;
param_482 = _e1031;
let _e1044 = sfS_f((&param_480), (&param_481), (&param_482));
param_483 = vec3<f32>(1f, 0.45f, 0.1f);
param_484 = 3i;
let _e1046 = sfTint_f((&param_483), (&param_484));
param_485 = _e1025;
param_486 = ((mix(_e1046, vec3<f32>(1f, 0.965f, 0.9f), vec3<f32>(0.5f, 0.5f, 0.5f)) * (_e1043 * _e1044)) * _e786);
let _e1050 = sfOver_f((&param_485), (&param_486));
phi_6758_ = _e1050;
}
let _e1052 = phi_6758_;
let _e1054 = s2_1[0u];
let _e1058 = s2_1[1u];
let _e1063 = given.uMic;
param_487 = _e650;
param_488 = vec2<f32>((0.065f + (0.13f * _e1054)), (0.065f * _e1058));
param_489 = ((0.022f * _e674) + (0.12f * _e1063));
param_490 = 0f;
param_491 = 0f;
param_492 = ((0.0024f + (0.0015f * _e1063)) * _e694);
param_493 = 101f;
param_494 = 1.3f;
let _e1069 = sfComb_f((&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492), (&param_493), (&param_494));
param_495 = 3i;
let _e1070 = sfKind_f((&param_495));
param_496 = _e1052;
param_497 = mix(vec3<f32>(1f, 0.8f, 0.5f), _e1070, vec3((0.6f * _e654)));
param_498 = _e1069;
param_499 = _e786;
let _e1074 = sfLay_f((&param_496), (&param_497), (&param_498), (&param_499));
let _e1075 = sfHw;
let _e1077 = (*p_12)[1u];
let _e1079 = q_9[0u];
param_500 = _e1079;
let _e1080 = (*p_12)[0u];
param_501 = _e1080;
param_502 = (0.5f / _e1075);
param_503 = 90f;
param_504 = (_e1077 + 0.43f);
let _e1081 = sfMark_f((&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
let _e1085 = sfEdge;
param_505 = _e1074;
param_506 = (((vec3<f32>(1f, 0.965f, 0.9f) * _e1081) * (0.8f + _e779)) * _e1085);
let _e1087 = sfOver_f((&param_505), (&param_506));
let _e1088 = q_9[0u];
let _e1093 = (*p_12)[1u];
let _e1095 = vec2<f32>(((fract((_e1088 * 2.1008403f)) - 0.5f) * 0.476f), (_e1093 - 0.43f));
hp = _e1095;
param_507 = _e1095;
param_508 = vec2<f32>(0.04f, 0.052f);
param_509 = 0.016f;
let _e1096 = sfBox_f((&param_507), (&param_508), (&param_509));
let _e1097 = sfPx;
let _e1099 = sfPx;
param_510 = _e1099;
param_511 = -(_e1097);
param_512 = _e1096;
let _e1100 = sfS_f((&param_510), (&param_511), (&param_512));
let _e1101 = sfEdge;
let _e1102 = (_e1100 * _e1101);
param_513 = 0.02f;
param_514 = -0.05f;
let _e1106 = hp[1u];
param_515 = _e1106;
let _e1107 = sfS_f((&param_513), (&param_514), (&param_515));
let _e1113 = max(_e1096, 0f);
let _e1120 = sfEdge;
let _e1122 = (mix(_e1087, (vec3<f32>(1f, 0.965f, 0.9f) * ((0.8f + (0.14f * _e709)) - (0.12f * _e1107))), vec3(_e1102)) + (((vec3<f32>(0.16f, 0.08f, 0.03f) * exp((_e1113 * -55f))) * (1f - _e1102)) * _e1120));
let _e1124 = given.uHits;
phi_6761_ = _e1122;
if (_e1124 > 0.01f) {
let _e1126 = (*p_12);
param_516 = 0.5f;
let _e1127 = sfSpot_f((&param_516));
let _e1129 = sfCutUp;
phi_6759_ = (_e1126 - _e1127);
if _e1129 {
let _e1130 = sfAt;
param_517 = 0.5f;
let _e1131 = sfSpot_f((&param_517));
phi_6759_ = (_e1130 - (vec2<f32>(0.3f, 0.6f) * _e1131));
}
let _e1135 = phi_6759_;
param_518 = vec3<f32>(1f, 0.45f, 0.1f);
param_519 = 4i;
let _e1136 = sfTint_f((&param_518), (&param_519));
param_520 = _e1135;
param_521 = _e1124;
let _e1138 = sfStar_f((&param_520), (&param_521));
param_522 = (length(_e1135) * 6.5f);
let _e1143 = sfBell_f((&param_522));
param_523 = _e1122;
param_524 = (((mix(_e1136, vec3<f32>(1f, 0.965f, 0.9f), vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1138) + ((_e1136 * 0.22f) * _e1143)) * clamp((_e1124 * 1.6f), 0f, 1f));
let _e1149 = sfOver_f((&param_523), (&param_524));
phi_6761_ = _e1149;
}
let _e1151 = phi_6761_;
return _e1151;
}
fn render_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_525: vec2<f32>;
var param_526: vec2<f32>;
var param_527: vec2<f32>;
var param_528: f32;
var param_529: f32;
var param_530: f32;
var param_531: f32;
var param_532: f32;
var param_533: f32;
var o_4: vec2<f32>;
var param_534: vec2<f32>;
var param_535: f32;
var param_536: f32;
var w_2: vec2<f32>;
var param_537: f32;
var param_538: f32;
var param_539: f32;
var param_540: f32;
var param_541: vec2<f32>;
var param_542: vec2<f32>;
var param_543: vec3<f32>;
var param_544: vec2<f32>;
var u_1: vec2<f32>;
var param_545: vec2<f32>;
var param_546: f32;
var param_547: f32;
var param_548: f32;
var param_549: f32;
var param_550: f32;
var param_551: f32;
var param_552: f32;
var param_553: i32;
var param_554: f32;
var param_555: f32;
var param_556: f32;
var param_557: f32;
var param_558: f32;
var param_559: f32;
var param_560: f32;
var param_561: f32;
var param_562: f32;
var param_563: f32;
var param_564: vec2<f32>;
var param_565: f32;
var param_566: f32;
var param_567: f32;
var param_568: vec2<f32>;
var param_569: f32;
var param_570: f32;
var param_571: f32;
var phi_5492_: bool;
var phi_5498_: bool;
var phi_5504_: bool;
var phi_5510_: bool;
var phi_5516_: bool;
var phi_6868_: vec3<f32>;
var phi_6810_: f32;
var phi_6818_: f32;
var phi_5651_: bool;
var phi_6815_: f32;
var phi_6828_: f32;
var phi_6822_: vec3<f32>;
var phi_6832_: vec3<f32>;
var phi_6834_: f32;
var phi_6836_: vec3<f32>;
var phi_6854_: vec3<f32>;
var phi_6837_: f32;
var phi_6851_: vec3<f32>;
let _e510 = given.uRes[1u];
sfPx = (1f / _e510);
let _e514 = given.uRes[0u];
sfHw = ((0.5f * _e514) / _e510);
sfEdge = 1f;
sfInv = 0f;
sfId = vec2<f32>(0f, 0f);
let _e519 = given.uOwn[0i];
let _e520 = (_e519 == 0f);
phi_5492_ = _e520;
if _e520 {
let _e523 = given.uOwn[1i];
phi_5492_ = (_e523 == 0f);
}
let _e526 = phi_5492_;
phi_5498_ = _e526;
if _e526 {
let _e529 = given.uOwn[2i];
phi_5498_ = (_e529 <= 0f);
}
let _e532 = phi_5498_;
phi_5504_ = _e532;
if _e532 {
let _e535 = given.uOwn[5i];
phi_5504_ = (_e535 == 0f);
}
let _e538 = phi_5504_;
phi_5510_ = _e538;
if _e538 {
let _e541 = given.uOwn[6i];
phi_5510_ = (_e541 >= 0f);
}
let _e544 = phi_5510_;
phi_5516_ = _e544;
if _e544 {
let _e547 = given.uOwn[7i];
phi_5516_ = (_e547 == 0f);
}
let _e550 = phi_5516_;
if _e550 {
let _e552 = given.uVar;
if (_e552 < 0.5f) {
let _e554 = (*p_13);
param_525 = _e554;
let _e555 = sfScratches_f((&param_525));
phi_6868_ = _e555;
} else {
let _e556 = (*p_13);
param_526 = _e556;
let _e557 = sfLeader_f((&param_526));
phi_6868_ = _e557;
}
let _e559 = phi_6868_;
return _e559;
}
let _e562 = given.uOwn[2i];
let _e563 = max(_e562, 0f);
let _e564 = sfHw;
phi_6810_ = _e563;
if (_e563 > 0f) {
let _e568 = (*p_13)[0u];
let _e575 = (*p_13);
param_527 = (_e575 * vec2<f32>(2f, 5f));
let _e577 = noise_f((&param_527));
param_528 = 0f;
param_529 = 0.3f;
param_530 = (((_e563 * 1.45f) - (0.85f * clamp(((_e568 / (2f * _e564)) + 0.5f), 0f, 1f))) - (0.3f * _e577));
let _e580 = sfS_f((&param_528), (&param_529), (&param_530));
phi_6810_ = _e580;
}
let _e582 = phi_6810_;
let _e585 = given.uOwn[6i];
phi_6818_ = _e582;
if (_e585 < 0f) {
let _e587 = (*p_13);
let _e594 = given.uLoop;
let _e600 = given.uLevel;
param_531 = 0.006f;
param_532 = -0.006f;
param_533 = (((length((_e587 - (vec2<f32>(-0.16f, 0.03f) * _e564))) + (0.29f * _e585)) - (0.012f * cos((6.2831855f * _e594)))) - (0.015f * _e600));
let _e606 = sfS_f((&param_531), (&param_532), (&param_533));
phi_6818_ = mix(_e582, (1f - _e582), (clamp((-8f * _e585), 0f, 1f) * _e606));
}
let _e610 = phi_6818_;
let _e611 = (*p_13);
param_534 = _e611;
param_535 = 1f;
param_536 = -1f;
let _e612 = sfLie_f((&param_534), (&param_535), (&param_536));
let _e613 = param_535;
let _e614 = param_536;
o_4 = _e612;
let _e615 = fwidth(_e612);
w_2 = _e615;
let _e617 = w_2[0u];
let _e619 = w_2[1u];
let _e621 = sfPx;
let _e624 = sfPx;
let _e627 = sfPx;
sfPx = (_e627 * max(1f, (min(max(_e617, _e619), (8f * _e621)) / _e624)));
let _e631 = given.uOwn[5i];
let _e632 = (_e631 < 0f);
phi_5651_ = _e632;
if _e632 {
let _e634 = given.uVar;
phi_5651_ = (_e634 < 0.5f);
}
let _e637 = phi_5651_;
sfCutUp = _e637;
phi_6828_ = 0f;
if _e632 {
let _e638 = -(_e631);
let _e639 = mix(2f, 0.66f, _e638);
let _e641 = given.uVar;
let _e642 = (_e641 < 0.5f);
if _e642 {
let _e644 = o_4[0u];
phi_6815_ = (_e644 + (_e639 * 0.5f));
} else {
let _e648 = o_4[1u];
phi_6815_ = (_e648 + (_e639 * 0.5f));
}
let _e652 = phi_6815_;
let _e653 = (_e652 / _e639);
let _e654 = floor(_e653);
let _e661 = ((0.5f * _e639) - (_e631 * -0.022f));
let _e662 = sfPx;
param_537 = (_e661 - _e662);
param_538 = _e661;
param_539 = (abs(((_e653 - _e654) - 0.5f)) * _e639);
let _e664 = sfS_f((&param_537), (&param_538), (&param_539));
let _e667 = sfId[1u];
sfId[1u] = (_e667 + _e654);
let _e671 = (_e652 - ((_e654 + 0.5f) * _e639));
let _e673 = o_4[1u];
sfAt = vec2<f32>(_e671, _e673);
if _e642 {
let _e678 = o_4[0u];
o_4[0u] = (_e678 + ((_e654 * 2.9f) * _e638));
let _e681 = sfId[0u];
param_540 = (_e654 + (3f * _e681));
let _e684 = hash11_f((&param_540));
if (_e684 > 0.5f) {
let _e686 = o_4[1u];
let _e687 = o_4[1u];
let _e689 = o_4[1u];
o_4[1u] = mix(_e686, -(_e687), step(abs(_e689), 0.36f));
}
} else {
let _e693 = o_4[1u];
o_4[1u] = mix(_e693, (_e671 * 1.4f), _e638);
}
phi_6828_ = (_e664 * _e638);
}
let _e697 = phi_6828_;
let _e699 = given.uVar;
if (_e699 > 0.5f) {
sfInv = _e610;
}
let _e701 = (_e699 < 0.5f);
if _e701 {
let _e702 = o_4;
param_541 = _e702;
let _e703 = sfScratches_f((&param_541));
phi_6822_ = _e703;
} else {
let _e704 = o_4;
param_542 = _e704;
let _e705 = sfLeader_f((&param_542));
phi_6822_ = _e705;
}
let _e707 = phi_6822_;
phi_6832_ = _e707;
if (_e701 && (_e610 > 0f)) {
param_543 = _e707;
let _e710 = (*p_13);
param_544 = _e710;
let _e711 = sfClear_f((&param_543), (&param_544));
phi_6832_ = mix(_e707, _e711, vec3(_e610));
}
let _e715 = phi_6832_;
phi_6836_ = _e715;
if (_e697 > 0f) {
if _e701 {
phi_6834_ = _e610;
} else {
phi_6834_ = (1f - _e610);
}
let _e719 = phi_6834_;
let _e723 = o_4[1u];
phi_6836_ = mix(_e715, mix(vec3<f32>(0.012f, 0.012f, 0.012f), vec3<f32>(0.9f, 0.88f, 0.83f), vec3(_e719)), vec3((_e697 * mix(step(abs(_e723), 0.36f), 1f, _e699))));
}
let _e731 = phi_6836_;
phi_6854_ = _e731;
if (_e631 > 0f) {
let _e733 = o_4;
let _e735 = sfId[0u];
let _e738 = given.uTravel;
param_545 = (_e733 + vec2<f32>((_e735 * 3f), sin((_e738 * 0.002f))));
param_546 = _e631;
let _e743 = sfBurn_f((&param_545), (&param_546));
u_1 = _e743;
param_547 = -0.13f;
param_548 = 0f;
let _e745 = u_1[0u];
param_549 = _e745;
let _e746 = sfS_f((&param_547), (&param_548), (&param_549));
param_550 = 0f;
param_551 = 0.012f;
let _e747 = u_1[0u];
param_552 = _e747;
let _e748 = sfS_f((&param_550), (&param_551), (&param_552));
param_553 = 4i;
let _e749 = sfKind_f((&param_553));
let _e750 = mix(vec3<f32>(0.95f, 0.5f, 0.14f), _e749, vec3<f32>(0.6f, 0.6f, 0.6f));
param_554 = 0.3f;
param_555 = 0.62f;
let _e752 = u_1[1u];
param_556 = _e752;
let _e753 = sfS_f((&param_554), (&param_555), (&param_556));
param_557 = 0.95f;
param_558 = 0.6f;
let _e754 = u_1[1u];
param_559 = _e754;
let _e755 = sfS_f((&param_557), (&param_558), (&param_559));
let _e756 = (_e753 * _e755);
param_560 = -0.045f;
param_561 = -0.008f;
let _e773 = u_1[0u];
param_562 = _e773;
let _e774 = sfS_f((&param_560), (&param_561), (&param_562));
let _e777 = u_1[1u];
let _e784 = u_1[0u];
param_563 = ((_e784 + 0.004f) * 142.85713f);
let _e787 = sfBell_f((&param_563));
let _e792 = given.uLevel;
let _e795 = o_4;
param_564 = (_e795 * 3f);
let _e797 = noise_f((&param_564));
let _e800 = (*p_13);
let _e801 = (*p_13);
param_565 = 0.09f;
param_566 = 0f;
let _e806 = u_1[0u];
param_567 = _e806;
let _e807 = sfS_f((&param_565), (&param_566), (&param_567));
phi_6854_ = mix(((mix(_e731, ((((_e731 + (_e750 * 0.25f)) * mix(vec3<f32>(1f, 1f, 1f), _e750, vec3<f32>(0.8f, 0.8f, 0.8f))) * (0.5f + (0.9f * _e756))) + ((((_e750 * 0.3f) * _e756) * _e756) * _e746)), vec3(((_e746 * 0.85f) * _e631))) * (1f - (((0.85f * _e774) * _e631) * (0.7f + (0.3f * _e777))))) + (((_e750 * 0.8f) * _e787) * _e631)), ((vec3<f32>(1f, 0.95f, 0.84f) * (((0.9f + (0.08f * _e792)) + (0.06f * _e797)) - (0.5f * dot(_e800, _e801)))) * mix(vec3<f32>(1f, 1f, 1f), _e750, vec3((0.45f * _e807)))), vec3((_e748 * clamp((_e631 * 4f), 0f, 1f))));
}
let _e818 = phi_6854_;
if _e701 {
phi_6837_ = 0f;
} else {
phi_6837_ = (1f - _e563);
}
let _e821 = phi_6837_;
let _e824 = given.uKind[0i];
let _e828 = given.uDrone;
let _e838 = (*p_13);
let _e839 = (*p_13);
let _e843 = (mix((vec3<f32>(0.014f, 0.012f, 0.012f) + (((_e824 * 0.05f) * _e824) * (1f + _e828))), (vec3<f32>(0.3f, 0.285f, 0.27f) * (vec3<f32>(0.8f, 0.8f, 0.8f) + (_e824 * 0.5f))), vec3((_e821 * 0.55f))) * (1.1f - (0.7f * dot(_e838, _e839))));
phi_6851_ = _e843;
if _e701 {
let _e844 = (*p_13);
let _e845 = (*p_13);
let _e850 = (*p_13);
param_568 = (_e850 * vec2<f32>(60f, 9f));
let _e852 = noise_f((&param_568));
let _e858 = given.uOwn[7i];
phi_6851_ = mix(_e843, ((vec3<f32>(0.66f, 0.63f, 0.585f) * (1f - (0.3f * dot(_e844, _e845)))) * (0.96f + (0.06f * _e852))), vec3((_e563 * step(_e858, 0f))));
}
let _e864 = phi_6851_;
let _e865 = max(_e614, 0f);
let _e872 = given.uOwn[7i];
let _e877 = sfPx;
param_569 = -(_e877);
let _e879 = sfPx;
param_570 = _e879;
param_571 = _e614;
let _e880 = sfS_f((&param_569), (&param_570), (&param_571));
let _e886 = given.uOwn[1i];
return mix((_e818 * _e613), (_e864 * (1f - ((0.6f * exp((_e865 * -14f))) * step(_e872, -0.001f)))), vec3((_e880 * clamp((8f * max(max(abs(_e519), abs(_e872)), max(_e886, 0f))), 0f, 1f))));
}
fn worldStand_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_572: f32;
var phi_6869_: f32;
let _e461 = given.uStand[0u];
param_572 = _e461;
let _e462 = rot_f((&param_572));
let _e463 = (*p_14);
(*p_14) = (_e462 * _e463);
let _e467 = given.uBend[0u];
if (_e467 > 1.5f) {
let _e469 = (6.2831855f / _e467);
let _e470 = (*p_14);
let _e471 = length(_e470);
if (_e471 > 0.00001f) {
let _e474 = (*p_14)[1u];
let _e476 = (*p_14)[0u];
phi_6869_ = atan2(_e474, _e476);
} else {
phi_6869_ = 0f;
}
let _e479 = phi_6869_;
let _e486 = abs(((_e479 - (floor((_e479 / _e469)) * _e469)) - (3.1415927f / _e467)));
(*p_14) = (vec2<f32>(cos(_e486), sin(_e486)) * _e471);
}
let _e493 = given.uBend[1u];
let _e495 = (*p_14);
let _e496 = (*p_14);
let _e501 = (*p_14);
(*p_14) = (_e501 * max(0.2f, (1f + ((0.55f * _e493) * dot(_e495, _e496)))));
let _e505 = given.uBend[2u];
let _e508 = (*p_14)[1u];
let _e511 = given.uTime;
let _e515 = (*p_14)[1u];
let _e523 = (*p_14)[0u];
let _e528 = (*p_14)[0u];
let _e537 = (*p_14);
(*p_14) = (_e537 + (vec2<f32>((sin(((_e508 * 9f) + (_e511 * 0.53f))) + (0.6f * sin(((_e515 * 21f) - (_e511 * 0.71f))))), (sin(((_e523 * 8f) - (_e511 * 0.47f))) + (0.6f * sin(((_e528 * 19f) + (_e511 * 0.67f)))))) * (0.02f * _e505)));
let _e539 = (*p_14);
let _e542 = given.uStand[3u];
let _e546 = given.uStand;
return ((_e539 / vec2(_e542)) + _e546.yz);
}
fn main_1() {
var param_573: vec2<f32>;
var param_574: vec2<f32>;
var param_575: vec3<f32>;
var param_576: vec2<f32>;
var param_577: vec3<f32>;
var param_578: f32;
var param_579: vec3<f32>;
var param_580: vec2<f32>;
var phi_6713_: vec2<f32>;
var phi_6714_: vec3<f32>;
let _e466 = gl_FragCoord_1[0u];
let _e469 = given.uRes[1u];
let _e471 = gl_FragCoord_1[1u];
let _e473 = gl_FragCoord_1;
let _e478 = vec4<f32>(_e466, (_e469 - _e471), _e473.z, _e473.w).xy;
let _e480 = given.uRes;
let _e484 = ((_e478 - (_e480 * 0.5f)) / vec2(_e469));
let _e486 = given.uSize;
let _e489 = (_e484 / vec2((0.5f + _e486)));
let _e491 = given.uWorld;
let _e492 = (_e491 > 0.5f);
phi_6713_ = _e489;
if _e492 {
param_573 = _e489;
let _e493 = worldStand_f((&param_573));
phi_6713_ = _e493;
}
let _e495 = phi_6713_;
param_574 = _e495;
let _e496 = render_f((&param_574));
let _e497 = max(_e496, vec3<f32>(0f, 0f, 0f));
phi_6714_ = _e497;
if _e492 {
param_575 = _e497;
param_576 = _e484;
let _e498 = worldColour_f((&param_575), (&param_576));
phi_6714_ = _e498;
}
let _e500 = phi_6714_;
param_577 = _e500;
let _e502 = given.uHue;
param_578 = _e502;
let _e503 = hueShift_f((&param_577), (&param_578));
param_579 = _e503;
let _e504 = grade_f((&param_579));
let _e506 = given.uTime;
param_580 = (_e478 + vec2((fract(_e506) * 91.7f)));
let _e511 = hash21_f((&param_580));
let _e516 = clamp((_e504 + vec3(((_e511 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e516.x, _e516.y, _e516.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
