const table_0: array<vec3<f32>, 4> = array<vec3<f32>, 4>(vec3<f32>(0.8f, 0.58f, 0.24f), vec3<f32>(0.62f, 0.24f, 0.19f), vec3<f32>(0.25f, 0.16f, 0.28f), vec3<f32>(0.15f, 0.26f, 0.31f));
const table_1: array<vec3<f32>, 5> = array<vec3<f32>, 5>(vec3<f32>(-0.6f, 0.5f, 1f), vec3<f32>(0.5f, -0.35f, 0.56f), vec3<f32>(-1.5f, -0.95f, 0.36f), vec3<f32>(2f, 1f, 0.46f), vec3<f32>(1.55f, -1.15f, 0.2f));
const table_2: array<vec2<f32>, 5> = array<vec2<f32>, 5>(vec2<f32>(0.4085f, 0.9128f), vec2<f32>(0.4085f, 0.9128f), vec2<f32>(0.7317f, 0.6816f), vec2<f32>(0.9801f, 0.1987f), vec2<f32>(0.6216f, 0.7833f));
const table_3: array<vec4<f32>, 13> = array<vec4<f32>, 13>(vec4<f32>(-2.3f, -1.25f, 0.8f, 1f), vec4<f32>(-2.55f, 1.3f, 1.1f, 1.25f), vec4<f32>(-1.1f, 1.75f, 0.5f, 0.45f), vec4<f32>(0.25f, 2.75f, 1.3f, 1f), vec4<f32>(0f, 0f, 1.62f, 1.45f), vec4<f32>(1.45f, 1.35f, 0.42f, 0.5f), vec4<f32>(2.62f, 1.5f, 1.1f, 1.35f), vec4<f32>(-0.98f, 0.62f, 0.21f, 0.24f), vec4<f32>(1.32f, -1.2f, 0.3f, 0.24f), vec4<f32>(-0.55f, -2.35f, 1.2f, 0.75f), vec4<f32>(1.5f, -2.5f, 0.62f, 0.7f), vec4<f32>(2.5f, -1f, 0.9f, 0.8f), vec4<f32>(3.1f, 4.2f, 1.5f, 1.2f));
const table_4: array<vec2<f32>, 13> = array<vec2<f32>, 13>(vec2<f32>(1.2f, 0f), vec2<f32>(1.95f, 0.68f), vec2<f32>(1.45f, 1.01f), vec2<f32>(2.1f, 1.58f), vec2<f32>(1f, 0f), vec2<f32>(1.3f, 1.17f), vec2<f32>(1.35f, 0.68f), vec2<f32>(0.66f, 0.19f), vec2<f32>(1.3f, 0.26f), vec2<f32>(0.5f, 0f), vec2<f32>(0.8f, 0f), vec2<f32>(0.62f, 0.09f), vec2<f32>(1.8f, 1.08f));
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
var<private> gsBs: f32;
var<private> gsSeed: f32;
var<private> gsA: vec2<f32>;
var<private> gsBw: f32;
var<private> gsF: vec4<f32>;
var<private> gsGr: f32;
var<private> gsB: bool;
var<private> gsW: f32;
var<private> gsS: f32;
var<private> gsG: f32;
var<private> gsPx: f32;
var<private> gsLine: f32;
var<private> gsLineT: f32;
var<private> gsT: f32;
var<private> gsK: f32;
var<private> gsE: f32;
var<private> gsC: f32;
var<private> gsHit: f32;
var<private> gsQ: vec3<f32>;
var<private> gsN: vec3<f32>;
var<private> gsId: i32;
var<private> gsAx: i32;
var<private> gsSg: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> gsAside: vec3<f32>;
var<private> gsL: vec3<f32>;
var<private> gsNgt: f32;
var<private> gsDay: f32;
var<private> gsTall: f32;
var<private> gsSun: vec3<f32>;
var<private> gsWhite: vec3<f32>;
var<private> gsAmb: vec3<f32>;
var<private> gsLow: f32;
var<private> gsSaltTint: vec3<f32>;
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
var phi_4856_: bool;
let _e462 = given.uCalm;
let _e463 = (_e462 <= 0f);
phi_4856_ = _e463;
if _e463 {
let _e465 = given.uPull;
phi_4856_ = (_e465 <= 0f);
}
let _e468 = phi_4856_;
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
var phi_5312_: f32;
var phi_5313_: vec3<f32>;
var phi_5314_: f32;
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
phi_5312_ = _e482;
if (_e485 > 0f) {
let _e487 = (*c_5);
(*c_5) = max((_e487 + vec3((_e485 * (1f - (2f * min(_e482, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_3 = _e495;
let _e496 = worldLight_f((&param_3));
phi_5312_ = _e496;
}
let _e498 = phi_5312_;
let _e500 = given.uToned;
if (_e500 > 0f) {
let _e502 = clamp(_e498, 0f, 1f);
if (_e502 < 0.5f) {
let _e506 = given.uTones[0i];
let _e509 = given.uTones[1i];
phi_5313_ = mix(_e506, _e509, vec3(smoothstep(0f, 0.5f, _e502)));
} else {
let _e515 = given.uTones[1i];
let _e518 = given.uTones[2i];
phi_5313_ = mix(_e515, _e518, vec3(smoothstep(0.5f, 1f, _e502)));
}
let _e523 = phi_5313_;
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
phi_5314_ = mix(1f, (1f - _e548), -(_e550));
} else {
phi_5314_ = mix(1f, _e548, _e550);
}
let _e557 = phi_5314_;
let _e558 = (*c_5);
let _e560 = given.uMist;
(*c_5) = mix(_e558, _e560.xyz, vec3(clamp((_e543 * mix(1f, (1.4f * _e557), abs(_e550))), 0f, 1f)));
}
let _e569 = (*c_5);
let _e571 = given.uEdge;
let _e572 = (*p_1);
return (_e569 * (1f - (_e571 * smoothstep(0.3f, 1.05f, length((_e572 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e458 = (*light);
(*light) = max(_e458, vec3<f32>(0f, 0f, 0f));
let _e460 = (*light);
let _e461 = (*light);
let _e465 = (*light);
(*light) = ((_e460 * (vec3<f32>(1f, 1f, 1f) + (_e461 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e465));
let _e468 = (*light);
return pow(_e468, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn gsDn_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e460 = (*a);
let _e461 = (*b);
let _e462 = (*x);
return (1f - smoothstep(_e460, _e461, _e462));
}
fn gsRoom_f(r_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var w: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
let _e465 = (*r_1);
let _e466 = gsAside;
let _e469 = (*r_1)[1u];
let _e471 = gsL[1u];
w = vec2<f32>(dot(_e465, _e466), (_e469 - _e471));
let _e475 = w[0u];
param_5 = 0.45f;
param_6 = 0.75f;
param_7 = abs(_e475);
let _e477 = gsDn_f((&param_5), (&param_6), (&param_7));
let _e479 = w[1u];
param_8 = 0.25f;
param_9 = 0.45f;
param_10 = abs(_e479);
let _e481 = gsDn_f((&param_8), (&param_9), (&param_10));
let _e483 = (*r_1);
let _e485 = gsL;
let _e489 = ((_e477 * _e481) * smoothstep(-0.1f, 0.35f, dot(_e483.xz, _e485.xz)));
let _e490 = (*r_1)[1u];
let _e498 = gsNgt;
let _e504 = gsDay;
return mix(mix((mix(vec3<f32>(0.05f, 0.04f, 0.035f), vec3<f32>(0.13f, 0.145f, 0.17f), vec3(smoothstep(-0.2f, 1f, _e490))) + (vec3<f32>(3.2f, 3f, 2.6f) * _e489)), (vec3<f32>(0.02f, 0.025f, 0.05f) + (vec3<f32>(0.4f, 0.55f, 0.85f) * _e489)), vec3(_e498)), (vec3<f32>(0.75f, 0.77f, 0.8f) + vec3((0.6f * _e489))), vec3((_e504 * 0.8f)));
}
fn gsFilm_f(t: ptr<function, f32>) -> vec3<f32> {
var x_1: vec3<f32>;
let _e461 = (*t);
let _e463 = (fract(_e461) * 4f);
let _e464 = fract(_e463);
let _e465 = i32(_e463);
let _e472 = (_e465 - (i32(floor((f32(_e465) / f32(4i)))) * 4i));
let _e473 = (_e472 + 1i);
let _e486 = table_0[_e472];
let _e488 = table_0[(_e473 - (i32(floor((f32(_e473) / f32(4i)))) * 4i))];
let _e490 = mix(_e486, _e488, vec3(((_e464 * _e464) * (3f - (2f * _e464)))));
let _e495 = given.uOwn[0i];
let _e499 = max((_e490 + (((_e490 - vec3<f32>(0.3f, 0.33f, 0.3f)) * vec3<f32>(1.5f, 1.7f, 1.3f)) * max(_e495, 0f))), vec3<f32>(0.02f, 0.02f, 0.02f));
x_1 = _e499;
let _e501 = x_1[0u];
return mix(_e499, (vec3<f32>(0.56f, 0.55f, 0.53f) * (0.7f + (0.4f * _e501))), vec3((0.95f * max(-(_e495), 0f))));
}
fn gsDepth_f(k: ptr<function, f32>) -> f32 {
let _e458 = gsBs;
let _e459 = (*k);
let _e460 = (*k);
let _e462 = gsSeed;
let _e465 = gsSeed;
return (_e458 * (_e459 + (0.4f * (fract(((_e460 * 0.381f) + _e462)) - fract(_e465)))));
}
fn gsRect_f(k_1: ptr<function, f32>) -> vec4<f32> {
var r_2: vec4<f32>;
let _e459 = gsA;
let _e460 = -(_e459);
let _e461 = gsA;
let _e467 = gsBw;
let _e468 = (*k_1);
let _e470 = (*k_1);
let _e472 = gsSeed;
let _e478 = gsF;
r_2 = (vec4<f32>(_e460.x, _e460.y, _e461.x, _e461.y) + (_e478 * (_e467 * ((0.4f + _e468) + (0.42f * fract(((_e470 * 0.618f) + _e472)))))));
let _e481 = (*k_1);
if (abs((_e481 - 2f)) < 0.5f) {
let _e485 = gsGr;
let _e486 = gsBw;
let _e489 = r_2;
let _e491 = (_e489.xw + (vec2<f32>(0.62f, -0.62f) * (_e485 * _e486)));
r_2[0u] = _e491.x;
r_2[3u] = _e491.y;
}
let _e496 = r_2;
return _e496;
}
fn gsClimb_f(q_1: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> f32 {
var param_11: f32;
var tw: vec2<f32>;
var param_12: f32;
var phi_5082_: f32;
var phi_5081_: i32;
var local: f32;
var local_1: f32;
let _e463 = (*l);
let _e465 = step(vec2<f32>(0f, 0f), _e463.xy);
let _e466 = (*l);
phi_5082_ = 1f;
phi_5081_ = 0i;
loop {
let _e473 = phi_5082_;
let _e475 = phi_5081_;
local = _e473;
if (_e475 < 9i) {
let _e477 = (*k_2);
if (_e477 < -0.5f) {
break;
}
let _e479 = (*k_2);
param_11 = _e479;
let _e480 = gsRect_f((&param_11));
let _e484 = (*q_1);
tw = ((mix(_e480.xy, _e480.zw, _e465) - _e484.xy) * (vec2<f32>(1f, 1f) / (_e466.xy + ((_e465 - vec2<f32>(0.5f, 0.5f)) * 0.0002f))));
let _e489 = tw[0u];
let _e491 = tw[1u];
let _e493 = max(min(_e489, _e491), 0f);
let _e495 = (*q_1)[2u];
let _e496 = (*k_2);
param_12 = _e496;
let _e497 = gsDepth_f((&param_12));
let _e500 = (*l)[2u];
let _e506 = (*k_2);
(*k_2) = (_e506 - 1f);
local_1 = min(_e473, (((_e495 + _e497) + (_e500 * _e493)) / (_e493 + 0.04f)));
continue;
} else {
break;
}
continuing {
let _e514 = local_1;
phi_5082_ = _e514;
phi_5081_ = (_e475 + 1i);
}
}
let _e510 = local;
return smoothstep(-0.14f, 0.14f, _e510);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e458 = (*n);
return fract((sin((_e458 * 127.1f)) * 43758.547f));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e458 = (*a_1);
let _e459 = cos(_e458);
let _e460 = (*a_1);
let _e461 = sin(_e460);
return mat2x2<f32>(vec2<f32>(_e459, -(_e461)), vec2<f32>(_e461, _e459));
}
fn gsV_f(x_2: ptr<function, f32>) -> f32 {
let _e458 = (*x_2);
let _e459 = (*x_2);
return (1f / (1f + (_e458 * _e459)));
}
fn gsTurn_f(p_2: ptr<function, vec3<f32>>, a_2: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e460 = (*a_2)[0u];
let _e462 = (*p_2)[0u];
let _e465 = (*a_2)[1u];
let _e467 = (*p_2)[2u];
let _e471 = (*p_2)[1u];
let _e472 = (*a_2)[1u];
let _e473 = (*p_2)[0u];
let _e475 = (*a_2)[0u];
let _e476 = (*p_2)[2u];
return vec3<f32>(((_e460 * _e462) - (_e465 * _e467)), _e471, ((_e472 * _e473) + (_e475 * _e476)));
}
fn gsCen_f(i: ptr<function, i32>, m: ptr<function, vec3<f32>>) -> vec3<f32> {
var c_6: vec3<f32>;
var phi_5086_: f32;
var phi_5087_: f32;
var phi_5088_: f32;
let _e460 = (*m);
c_6 = _e460.xzy;
let _e464 = given.uOwn[7i];
let _e465 = max(_e464, 0f);
if (_e465 > 0f) {
let _e467 = (*i);
if (_e467 == 0i) {
phi_5088_ = 0f;
} else {
let _e469 = (*i);
if (_e469 == 1i) {
phi_5087_ = 2f;
} else {
let _e471 = (*i);
if (_e471 == 3i) {
phi_5086_ = 3.12f;
} else {
let _e473 = (*i);
phi_5086_ = select(4.76f, 4.04f, (_e473 == 2i));
}
let _e477 = phi_5086_;
phi_5087_ = _e477;
}
let _e479 = phi_5087_;
phi_5088_ = _e479;
}
let _e481 = phi_5088_;
let _e484 = c_6[1u];
c_6[1u] = (_e484 + (_e465 * _e481));
let _e486 = c_6;
let _e488 = (*i);
let _e492 = (*i);
let _e500 = mix(_e486.xz, (vec2<f32>(-0.1f, 0.1f) + (vec2<f32>(sin((f32(_e488) * 2f)), cos((f32(_e492) * 2.7f))) * 0.13f)), vec2(_e465));
c_6[0u] = _e500.x;
c_6[2u] = _e500.y;
}
let _e505 = c_6;
return _e505;
}
fn gsMid_f(i_1: ptr<function, i32>) -> vec3<f32> {
var phi_5084_: f32;
var phi_5085_: f32;
let _e460 = (*i_1);
if (_e460 == 0i) {
phi_5084_ = 1f;
} else {
let _e464 = given.uOwn[5i];
let _e468 = gsTall;
let _e470 = (*i_1);
phi_5084_ = ((1f - max(-(_e464), 0f)) + ((0.45f * _e468) * fract((f32(_e470) * 0.618f))));
}
let _e477 = phi_5084_;
let _e478 = (*i_1);
let _e480 = table_1[_e478];
let _e482 = gsTall;
let _e485 = (_e480.xy * (1f + (0.12f * _e482)));
let _e486 = (*i_1);
let _e489 = table_1[_e486][2u];
let _e490 = (*i_1);
if (_e490 == 0i) {
phi_5085_ = 0f;
} else {
let _e492 = (*i_1);
let _e496 = given.uBands[(_e492 * 3i)];
phi_5085_ = (0.05f * _e496);
}
let _e499 = phi_5085_;
return vec3<f32>(_e485.x, _e485.y, (((_e489 + _e499) * _e477) + 0.001f));
}
fn gsPlate_f(q_2: ptr<function, vec2<f32>>, pc: ptr<function, vec4<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
var m_1: vec3<f32>;
var param_13: i32;
var ce: vec3<f32>;
var param_14: i32;
var param_15: vec3<f32>;
var p_3: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec2<f32>;
var param_18: vec3<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var t1_: vec3<f32>;
var t2_: vec3<f32>;
var x_3: vec3<f32>;
var param_21: f32;
var w_1: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_5092_: f32;
var phi_5091_: f32;
var phi_5090_: f32;
var phi_5089_: i32;
var phi_5093_: f32;
var phi_5095_: f32;
var phi_5096_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
let _e485 = gsB;
phi_5092_ = 0f;
phi_5091_ = 1f;
phi_5090_ = 1f;
phi_5089_ = select(5i, 0i, _e485);
loop {
let _e488 = phi_5092_;
let _e490 = phi_5091_;
let _e492 = phi_5090_;
let _e494 = phi_5089_;
local_2 = _e492;
local_3 = _e490;
local_4 = _e488;
if (_e494 < 5i) {
param_13 = _e494;
let _e496 = gsMid_f((&param_13));
m_1 = _e496;
let _e498 = m_1[2u];
param_14 = _e494;
param_15 = _e496;
let _e499 = gsCen_f((&param_14), (&param_15));
ce = _e499;
let _e501 = (*q_2)[0u];
let _e503 = ce[0u];
let _e506 = ce[1u];
let _e509 = (*q_2)[1u];
let _e511 = ce[2u];
param_16 = vec3<f32>((_e501 - _e503), -(_e506), (_e509 - _e511));
let _e515 = table_2[_e494];
param_17 = _e515;
let _e516 = gsTurn_f((&param_16), (&param_17));
p_3 = _e516;
let _e517 = gsL;
param_18 = _e517;
let _e519 = table_2[_e494];
param_19 = _e519;
let _e520 = gsTurn_f((&param_18), (&param_19));
param_20 = ((length(max((abs(_e516.xz) - vec2(_e498)), vec2<f32>(0f, 0f))) * 4f) / (_e498 + 0.1f));
let _e530 = gsV_f((&param_20));
if (_e494 == 0i) {
phi_5093_ = 1f;
} else {
let _e538 = given.uOwn[7i];
phi_5093_ = (1f - max(_e538, 0f));
}
let _e542 = phi_5093_;
let _e546 = (vec3<f32>(1f, 1f, 1f) / _e520);
let _e548 = (-(_e516) * _e546);
let _e550 = (abs(_e546) * _e498);
t1_ = (_e548 - _e550);
t2_ = (_e548 + _e550);
let _e554 = t1_[0u];
let _e556 = t1_[1u];
let _e559 = t1_[2u];
let _e561 = max(max(max(_e554, _e556), _e559), 0f);
let _e563 = t2_[0u];
let _e565 = t2_[1u];
let _e568 = t2_[2u];
let _e569 = min(min(_e563, _e565), _e568);
let _e573 = smoothstep(0f, (0.06f + (0.1f * _e561)), (_e569 - _e561));
x_3 = (abs((_e516 + (_e520 * _e569))) / vec3(_e498));
let _e580 = x_3[0u];
local_6 = (_e490 * (1f - (((0.55f * _e530) * clamp((_e498 * 8f), 0f, 1f)) * _e542)));
if (_e580 > 0.999f) {
let _e583 = x_3[1u];
let _e585 = x_3[2u];
phi_5096_ = max(_e583, _e585);
} else {
let _e588 = x_3[1u];
if (_e588 > 0.999f) {
let _e590 = x_3[0u];
let _e592 = x_3[2u];
phi_5095_ = max(_e590, _e592);
} else {
let _e594 = x_3[0u];
let _e595 = x_3[1u];
phi_5095_ = max(_e594, _e595);
}
let _e598 = phi_5095_;
phi_5096_ = _e598;
}
let _e600 = phi_5096_;
let _e604 = gsW;
let _e608 = (max((_e498 * (1f - _e600)), 0f) / (_e604 * (0.3f + (0.75f * _e498))));
let _e611 = (*soft);
let _e612 = ((0.06f + (0.05f * _e561)) + _e611);
let _e614 = p_3[0u];
let _e620 = abs((fract((_e608 + ((0.2f * _e614) / _e498))) - 0.5f));
param_21 = (_e608 * 1.5f);
let _e622 = gsV_f((&param_21));
local_5 = (_e488 + (((((_e573 * _e612) / (_e612 + ((_e620 * _e620) * 9f))) * clamp((_e608 * 2f), 0f, 1f)) * (0.3f + (2.1f / (3f + _e608)))) * clamp((_e498 * 5f), 0f, 1f)));
local_7 = (_e492 * (1f - (_e573 * (0.6f + (0.25f * _e622)))));
continue;
} else {
break;
}
continuing {
let _e709 = local_5;
phi_5092_ = _e709;
let _e712 = local_6;
phi_5091_ = _e712;
let _e715 = local_7;
phi_5090_ = _e715;
phi_5089_ = (_e494 + 1i);
}
}
let _e645 = (*pc);
let _e648 = (*pc)[3u];
let _e652 = (*pc)[3u];
param_22 = 0.35f;
let _e657 = rot_f((&param_22));
let _e658 = (*q_2);
w_1 = (_e657 * (_e658 - vec2<f32>(0.35f, 0f)));
let _e661 = gsSun;
let _e663 = w_1[0u];
let _e667 = given.uPad;
param_23 = 0f;
param_24 = 0.4f;
param_25 = ((abs(_e663) - 2.3f) - (0.6f * _e667));
let _e670 = gsDn_f((&param_23), (&param_24), (&param_25));
let _e672 = w_1[1u];
param_26 = 0f;
param_27 = 0.4f;
param_28 = ((abs(_e672) - 1.7f) - (0.4f * _e667));
let _e677 = gsDn_f((&param_26), (&param_27), (&param_28));
let _e680 = (_e661 * mix(0.3f, 1f, (_e670 * _e677)));
let _e681 = gsWhite;
let _e683 = local_2;
let _e685 = gsAmb;
let _e687 = local_3;
let _e693 = local_4;
let _e696 = given.uPhrase;
let _e700 = given.uEnergy;
let _e702 = (*pc)[3u];
return ((_e681 * ((_e680 * _e683) + (_e685 * _e687))) + (((_e680 * mix(vec3<f32>(1f, 0.95f, 0.85f), (_e645.xyz / vec3(max(_e648, 0.05f))), vec3((0.75f * clamp(_e652, 0f, 1f))))) * _e693) * ((0.62f + (0.4f * _e696)) + ((0.8f * _e700) * _e702))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_307_: bool;
var phi_314_: bool;
var phi_321_: bool;
let _e459 = (*uv)[0u];
let _e460 = (_e459 < 0f);
phi_307_ = _e460;
if !(_e460) {
let _e462 = (*uv)[0u];
phi_307_ = (_e462 > 1f);
}
let _e465 = phi_307_;
phi_314_ = _e465;
if !(_e465) {
let _e468 = (*uv)[1u];
phi_314_ = (_e468 < 0f);
}
let _e471 = phi_314_;
phi_321_ = _e471;
if !(_e471) {
let _e474 = (*uv)[1u];
phi_321_ = (_e474 > 1f);
}
let _e477 = phi_321_;
if _e477 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e478 = (*uv);
let _e479 = textureSample(uMapT, uMapS, _e478);
return _e479;
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_29: vec2<f32>;
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
let _e463 = (*p_4);
let _e464 = floor(_e463);
let _e465 = (*p_4);
let _e466 = fract(_e465);
f = ((_e466 * _e466) * (vec2<f32>(3f, 3f) - (_e466 * 2f)));
param_29 = _e464;
let _e471 = hash21_f((&param_29));
param_30 = (_e464 + vec2<f32>(1f, 0f));
let _e473 = hash21_f((&param_30));
let _e475 = f[0u];
param_31 = (_e464 + vec2<f32>(0f, 1f));
let _e478 = hash21_f((&param_31));
param_32 = (_e464 + vec2<f32>(1f, 1f));
let _e480 = hash21_f((&param_32));
let _e481 = f[0u];
let _e484 = f[1u];
return mix(mix(_e471, _e473, _e475), mix(_e478, _e480, _e481), _e484);
}
fn hash31_f(p_5: ptr<function, vec3<f32>>) -> f32 {
let _e458 = (*p_5);
(*p_5) = fract((_e458 * 0.1031f));
let _e461 = (*p_5);
let _e462 = (*p_5);
let _e466 = (*p_5);
(*p_5) = (_e466 + vec3(dot(_e461, (_e462.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e470 = (*p_5)[0u];
let _e472 = (*p_5)[1u];
let _e475 = (*p_5)[2u];
return fract(((_e470 + _e472) * _e475));
}
fn gsRectIn_f(q_3: ptr<function, vec2<f32>>, r_3: ptr<function, vec4<f32>>) -> f32 {
var e: vec2<f32>;
let _e460 = (*q_3);
let _e461 = (*r_3);
let _e464 = (*r_3);
let _e466 = (*q_3);
e = min((_e460 - _e461.xy), (_e464.zw - _e466));
let _e470 = e[0u];
let _e472 = e[1u];
return min(_e470, _e472);
}
fn gsPit_f(o: ptr<function, vec3<f32>>, d: ptr<function, vec3<f32>>, id: ptr<function, i32>, ax: ptr<function, i32>, sg: ptr<function, f32>) {
var param_33: vec2<f32>;
var param_34: vec4<f32>;
var r_4: vec4<f32>;
var param_35: f32;
var param_36: vec2<f32>;
var param_37: vec4<f32>;
var tw_1: vec2<f32>;
var param_38: f32;
var param_39: f32;
var s: vec2<f32>;
var phi_5039_: f32;
var phi_5036_: vec4<f32>;
var phi_5035_: vec2<f32>;
var phi_5034_: i32;
var phi_5064_: f32;
var phi_5054_: f32;
var phi_727_: bool;
var phi_5066_: f32;
var phi_5061_: f32;
var phi_5044_: vec3<f32>;
var phi_5048_: f32;
var phi_5075_: vec3<f32>;
var phi_5072_: vec2<f32>;
var phi_5067_: f32;
var phi_5063_: f32;
var phi_5057_: f32;
var phi_5053_: f32;
var phi_5050_: f32;
var local_8: f32;
var local_9: vec4<f32>;
var local_10: vec2<f32>;
var local_11: f32;
var local_12: f32;
let _e473 = (*o)[2u];
let _e476 = (*d)[2u];
let _e477 = (-(_e473) / _e476);
let _e478 = (*o);
let _e480 = (*d);
let _e484 = (*d);
let _e487 = gsA;
let _e488 = -(_e487);
let _e489 = gsA;
phi_5039_ = _e477;
phi_5036_ = vec4<f32>(_e488.x, _e488.y, _e489.x, _e489.y);
phi_5035_ = (_e478.xy + (_e480.xy * _e477));
phi_5034_ = 0i;
phi_5064_ = 1000000000f;
phi_5054_ = 0f;
loop {
let _e496 = phi_5039_;
let _e498 = phi_5036_;
let _e500 = phi_5035_;
let _e502 = phi_5034_;
let _e504 = phi_5064_;
let _e506 = phi_5054_;
phi_5075_ = vec3<f32>(0f, 0f, 1f);
phi_5072_ = _e500;
phi_5067_ = 0f;
phi_5063_ = _e504;
phi_5057_ = 1000000000f;
phi_5053_ = _e506;
phi_5050_ = _e496;
if (_e502 < 9i) {
let _e508 = f32(_e502);
param_33 = _e500;
param_34 = _e498;
let _e509 = gsRectIn_f((&param_33), (&param_34));
param_35 = _e508;
let _e510 = gsRect_f((&param_35));
r_4 = _e510;
let _e511 = (_e502 == 8i);
local_9 = _e510;
local_11 = _e509;
local_12 = _e508;
phi_727_ = _e511;
if !(_e511) {
let _e514 = r_4[2u];
let _e516 = r_4[0u];
let _e519 = r_4[3u];
let _e521 = r_4[1u];
phi_727_ = (min((_e514 - _e516), (_e519 - _e521)) < 0.03f);
}
let _e526 = phi_727_;
if _e526 {
phi_5075_ = vec3<f32>(0f, 0f, 1f);
phi_5072_ = _e500;
phi_5067_ = 0f;
phi_5063_ = _e509;
phi_5057_ = 1000000000f;
phi_5053_ = _e508;
phi_5050_ = _e496;
break;
}
param_36 = _e500;
param_37 = _e510;
let _e527 = gsRectIn_f((&param_36), (&param_37));
if (_e527 < 0f) {
let _e529 = -(_e527);
phi_5066_ = _e509;
phi_5061_ = _e529;
if (_e502 == 0i) {
phi_5066_ = 1000000000f;
phi_5061_ = min(_e529, _e509);
}
let _e533 = phi_5066_;
let _e535 = phi_5061_;
phi_5075_ = vec3<f32>(0f, 0f, 1f);
phi_5072_ = _e500;
phi_5067_ = 0f;
phi_5063_ = _e533;
phi_5057_ = _e535;
phi_5053_ = _e508;
phi_5050_ = _e496;
break;
}
let _e536 = gsPx;
let _e540 = (1f - (_e527 / ((_e536 * _e496) * 1.3f)));
let _e541 = gsLine;
if (_e540 > _e541) {
gsLine = _e540;
gsLineT = _e496;
}
let _e543 = _e510.xy;
let _e544 = _e510.zw;
let _e545 = (*d);
let _e549 = (*o);
tw_1 = ((mix(_e543, _e544, step(vec2<f32>(0f, 0f), _e545.xy)) - _e549.xy) * (vec2<f32>(1f, 1f) / _e484.xy));
param_38 = (_e508 + 1f);
let _e554 = gsDepth_f((&param_38));
let _e555 = -(_e554);
let _e556 = (*o)[2u];
let _e558 = (*d)[2u];
let _e559 = ((_e555 - _e556) / _e558);
let _e561 = tw_1[0u];
let _e563 = tw_1[1u];
let _e564 = min(_e561, _e563);
local_8 = _e559;
if (_e564 < _e559) {
let _e566 = (*o);
let _e568 = (*d);
let _e571 = (_e566.xy + (_e568.xy * _e564));
let _e572 = tw_1[0u];
let _e573 = tw_1[1u];
let _e574 = (_e572 < _e573);
if _e574 {
let _e576 = (*d)[0u];
phi_5044_ = vec3<f32>(-(sign(_e576)), 0f, 0f);
} else {
let _e581 = (*d)[1u];
phi_5044_ = vec3<f32>(0f, -(sign(_e581)), 0f);
}
let _e586 = phi_5044_;
let _e587 = (*o)[2u];
let _e588 = (*d)[2u];
let _e590 = (_e587 + (_e588 * _e564));
param_39 = _e508;
let _e591 = gsDepth_f((&param_39));
s = min((_e571 - _e543), (_e544 - _e571));
if _e574 {
let _e599 = s[1u];
phi_5048_ = _e599;
} else {
let _e601 = s[0u];
phi_5048_ = _e601;
}
let _e603 = phi_5048_;
phi_5075_ = _e586;
phi_5072_ = _e571;
phi_5067_ = 1f;
phi_5063_ = min((_e590 - _e555), _e603);
phi_5057_ = (-(_e591) - _e590);
phi_5053_ = _e508;
phi_5050_ = _e564;
break;
}
let _e605 = (*o);
let _e607 = (*d);
local_10 = (_e605.xy + (_e607.xy * _e559));
continue;
} else {
break;
}
continuing {
let _e640 = local_8;
phi_5039_ = _e640;
let _e643 = local_9;
phi_5036_ = _e643;
let _e646 = local_10;
phi_5035_ = _e646;
phi_5034_ = (_e502 + 1i);
let _e650 = local_11;
phi_5064_ = _e650;
let _e653 = local_12;
phi_5054_ = _e653;
}
}
let _e613 = phi_5075_;
let _e615 = phi_5072_;
let _e617 = phi_5067_;
let _e619 = phi_5063_;
let _e621 = phi_5057_;
let _e623 = phi_5053_;
let _e625 = phi_5050_;
let _e626 = gsT;
if (_e625 < _e626) {
gsT = _e625;
gsK = _e623;
gsE = _e621;
gsC = _e619;
gsHit = _e617;
let _e628 = (*o)[2u];
let _e629 = (*d)[2u];
gsQ = vec3<f32>(_e615.x, _e615.y, (_e628 + (_e629 * _e625)));
gsN = _e613;
let _e635 = (*id);
gsId = _e635;
let _e636 = (*ax);
gsAx = _e636;
let _e637 = (*sg);
gsSg = _e637;
}
return;
}
fn gsTo_f(p_6: ptr<function, vec3<f32>>, ax_1: ptr<function, i32>) -> vec3<f32> {
var phi_5029_: vec3<f32>;
var phi_5030_: vec3<f32>;
let _e459 = (*ax_1);
if (_e459 == 1i) {
let _e461 = (*p_6);
phi_5030_ = _e461.xzy;
} else {
let _e463 = (*ax_1);
if (_e463 == 0i) {
let _e465 = (*p_6);
phi_5029_ = _e465.zyx;
} else {
let _e467 = (*p_6);
phi_5029_ = _e467;
}
let _e469 = phi_5029_;
phi_5030_ = _e469;
}
let _e471 = phi_5030_;
return _e471;
}
fn gsFace_f(a_3: ptr<function, vec3<f32>>, id_1: ptr<function, i32>, ax_2: ptr<function, i32>) {
var param_40: vec3<f32>;
var param_41: i32;
var phi_5031_: f32;
var phi_5032_: f32;
var phi_5033_: bool;
var phi_648_: bool;
let _e462 = (*id_1);
let _e464 = gsB;
let _e466 = ((_e462 == 4i) && !(_e464));
let _e467 = (*a_3);
param_40 = _e467;
let _e468 = (*ax_2);
param_41 = _e468;
let _e469 = gsTo_f((&param_40), (&param_41));
gsA = _e469.xy;
let _e471 = (*id_1);
let _e474 = (*ax_2);
gsSeed = fract((((f32(_e471) * 0.377f) + (f32(_e474) * 0.21f)) + 0.13f));
let _e480 = gsSeed;
gsF = ((vec4<f32>(0.78f, 0.78f, 0.78f, 0.78f) + (fract(((vec4<f32>(3.1f, 5.7f, 7.3f, 9.9f) * _e480) + vec4<f32>(0.2f, 0.2f, 0.2f, 0.2f))) * 0.44f)) * vec4<f32>(1f, 1f, -1f, -1f));
let _e487 = gsW;
if _e466 {
phi_5031_ = 1.15f;
} else {
let _e488 = gsSeed;
phi_5031_ = (0.8f + (0.35f * fract((_e488 * 7f))));
}
let _e494 = phi_5031_;
let _e496 = gsB;
if _e496 {
let _e498 = (*a_3)[0u];
phi_5032_ = (0.3f + (0.75f * _e498));
} else {
let _e502 = (*a_3)[0u];
let _e504 = (*a_3)[2u];
phi_5032_ = min(1f, (0.35f + (0.85f * min(_e502, _e504))));
}
let _e510 = phi_5032_;
gsBw = ((_e487 * _e494) * _e510);
let _e512 = gsS;
let _e513 = gsBw;
let _e515 = gsW;
gsBs = (((_e512 * _e513) / _e515) * select(1f, 1.35f, _e466));
let _e519 = (*ax_2);
let _e521 = gsB;
if ((_e519 != 1i) && !(_e521)) {
let _e524 = gsBw;
gsBw = (_e524 * 1.5f);
let _e526 = gsBs;
gsBs = (_e526 * 0.45f);
}
let _e528 = (*ax_2);
let _e529 = (_e528 == 1i);
phi_648_ = _e529;
if _e529 {
let _e530 = gsB;
if _e530 {
let _e531 = (*id_1);
phi_5033_ = (_e531 < 3i);
} else {
let _e533 = (*id_1);
let _e536 = (*id_1);
phi_5033_ = ((_e466 || (_e533 == 5i)) || (_e536 == 1i));
}
let _e540 = phi_5033_;
phi_648_ = _e540;
}
let _e542 = phi_648_;
let _e543 = gsG;
gsGr = select(0f, _e543, _e542);
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var o_1: vec3<f32>;
var d_1: vec3<f32>;
var m_2: vec3<f32>;
var param_42: i32;
var param_43: vec3<f32>;
var param_44: vec2<f32>;
var param_45: i32;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec2<f32>;
var t1_1: vec3<f32>;
var t2_1: vec3<f32>;
var top: array<f32, 13>;
var t1_2: vec2<f32>;
var t2_2: vec2<f32>;
var cell: vec2<f32>;
var u: vec3<f32>;
var v: vec3<f32>;
var m_3: vec3<f32>;
var param_49: i32;
var param_50: i32;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec2<f32>;
var param_54: vec3<f32>;
var param_55: vec2<f32>;
var b_1: vec4<f32>;
var t1_3: vec3<f32>;
var t2_3: vec3<f32>;
var e_1: vec3<f32>;
var param_56: vec3<f32>;
var param_57: i32;
var param_58: i32;
var param_59: vec3<f32>;
var param_60: i32;
var param_61: vec3<f32>;
var param_62: i32;
var param_63: vec3<f32>;
var param_64: i32;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: i32;
var param_68: i32;
var param_69: f32;
var turn_1: vec2<f32>;
var mid: vec3<f32>;
var param_70: i32;
var param_71: i32;
var param_72: vec3<f32>;
var pos: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec2<f32>;
var param_75: vec3<f32>;
var param_76: i32;
var param_77: vec3<f32>;
var param_78: i32;
var param_79: i32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: vec4<f32>;
var param_83: vec3<f32>;
var nb: vec3<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var r_5: vec3<f32>;
var param_87: vec3<f32>;
var param_88: vec2<f32>;
var wn: vec3<f32>;
var param_89: vec3<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var q_4: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec2<f32>;
var t2_4: vec3<f32>;
var at: vec3<f32>;
var param_94: vec3<f32>;
var param_95: vec2<f32>;
var x_4: vec3<f32>;
var pc_1: vec4<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec4<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec2<f32>;
var param_107: f32;
var lq: vec3<f32>;
var param_108: vec3<f32>;
var param_109: i32;
var param_110: vec3<f32>;
var param_111: i32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var t1_4: vec2<f32>;
var t2_5: vec2<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: vec3<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: vec2<f32>;
var qn: vec2<f32>;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var e2_: vec2<f32>;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: vec3<f32>;
var phi_5108_: vec3<f32>;
var phi_5109_: f32;
var phi_5110_: vec3<f32>;
var phi_5111_: f32;
var phi_5112_: f32;
var phi_5254_: f32;
var phi_5154_: i32;
var phi_5147_: i32;
var phi_5117_: i32;
var phi_5116_: f32;
var phi_5115_: f32;
var phi_5114_: f32;
var phi_5113_: i32;
var phi_5250_: f32;
var phi_5252_: f32;
var phi_5251_: f32;
var phi_5298_: i32;
var phi_5275_: f32;
var phi_5297_: i32;
var phi_5282_: i32;
var phi_5278_: f32;
var phi_5274_: f32;
var phi_5310_: f32;
var phi_5294_: i32;
var phi_5307_: f32;
var phi_5296_: i32;
var phi_5289_: i32;
var phi_5281_: i32;
var phi_5277_: f32;
var phi_5273_: f32;
var phi_5269_: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var phi_5155_: i32;
var phi_5141_: f32;
var phi_5121_: i32;
var phi_5153_: i32;
var phi_5140_: f32;
var phi_5120_: i32;
var phi_5127_: bool;
var phi_5119_: i32;
var phi_5118_: i32;
var phi_5133_: i32;
var phi_5125_: vec3<f32>;
var phi_5123_: vec3<f32>;
var phi_5132_: i32;
var phi_5124_: vec3<f32>;
var phi_5122_: vec3<f32>;
var phi_5129_: i32;
var phi_5286_: bool;
var phi_5285_: i32;
var phi_5158_: vec2<f32>;
var phi_5159_: vec3<f32>;
var phi_5160_: vec3<f32>;
var phi_5161_: vec3<f32>;
var phi_5162_: vec3<f32>;
var phi_5180_: bool;
var phi_5176_: f32;
var phi_5166_: vec3<f32>;
var phi_5179_: bool;
var phi_5170_: f32;
var phi_5163_: vec3<f32>;
var phi_5168_: f32;
var phi_5184_: vec3<f32>;
var phi_3147_: bool;
var phi_5185_: f32;
var phi_5186_: f32;
var phi_5187_: vec2<f32>;
var phi_5188_: vec3<f32>;
var phi_5189_: vec3<f32>;
var phi_3569_: bool;
var phi_5190_: f32;
var phi_5191_: f32;
var phi_5193_: f32;
var phi_5192_: i32;
var phi_5247_: f32;
var local_16: f32;
var phi_5195_: f32;
var phi_5212_: vec3<f32>;
var phi_5215_: vec3<f32>;
var phi_5214_: vec3<f32>;
var phi_5230_: f32;
var phi_5231_: f32;
var phi_5238_: vec3<f32>;
var phi_5234_: bool;
var phi_5235_: f32;
var phi_5243_: vec3<f32>;
var phi_5244_: vec3<f32>;
var phi_5245_: vec3<f32>;
var phi_5246_: vec3<f32>;
var local_17: f32;
var local_18: i32;
var local_19: i32;
var local_20: i32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: i32;
var local_25: f32;
var local_26: i32;
var local_27: i32;
var local_28: f32;
var local_29: i32;
var local_30: bool;
var local_31: i32;
var local_32: i32;
var local_33: f32;
let _e599 = given.uVar;
gsB = (_e599 > 0.5f);
let _e603 = given.uOwn[1i];
gsNgt = max(-(_e603), 0f);
gsDay = max(_e603, 0f);
let _e607 = gsB;
let _e611 = given.uOwn[2i];
gsW = (select(0.17f, 0.16f, _e607) * exp2((-0.75f * _e611)));
let _e615 = gsB;
let _e619 = given.uOwn[3i];
let _e628 = given.uDrone;
gsS = ((select(0.15f, 0.1f, _e615) * exp2(((select(0.75f, 1.5f, (_e619 < 0f)) * _e619) - (0.4f * _e611)))) * (0.9f + (0.35f * _e628)));
let _e634 = given.uOwn[5i];
gsLow = (1f - (0.97f * max(-(_e634), 0f)));
gsTall = max(_e634, 0f);
let _e641 = given.uLoop;
gsG = (0.5f - (0.5f * cos((6.2831855f * _e641))));
let _e647 = given.uTime;
let _e651 = gsB;
let _e654 = given.uCue;
let _e658 = ((0.12f * sin((_e647 * 0.017f))) + ((select(3.2f, 1.6f, _e651) * _e654) * (1f - _e654)));
let _e659 = gsB;
if _e659 {
phi_5108_ = vec3<f32>(-0.75f, 0.8f, (0.5f + _e658));
} else {
let _e662 = gsDay;
phi_5108_ = vec3<f32>(-0.8f, (0.58f + (0.7f * _e662)), (0.22f + _e658));
}
let _e668 = phi_5108_;
gsL = normalize(_e668);
let _e671 = gsL[2u];
let _e673 = gsL[0u];
gsAside = normalize(vec3<f32>(_e671, 0f, -(_e673)));
let _e677 = gsNgt;
let _e681 = (1f + (0.4f * _e654));
gsSun = (mix(vec3<f32>(1.3f, 1.19f, 1f), vec3<f32>(0.26f, 0.36f, 0.6f), vec3(_e677)) * _e681);
let _e683 = gsNgt;
gsAmb = mix(vec3<f32>(0.17f, 0.195f, 0.235f), vec3<f32>(0.01f, 0.014f, 0.032f), vec3(_e683));
let _e686 = gsDay;
gsWhite = mix(vec3<f32>(0.66f, 0.65f, 0.63f), vec3<f32>(0.05f, 0.055f, 0.065f), vec3(_e686));
let _e691 = given.uOwn[0i];
gsSaltTint = mix(vec3<f32>(0.95f, 0.97f, 0.97f), select(vec3<f32>(0.25f, 0.35f, 0.9f), vec3<f32>(1f, 0.55f, 0.42f), vec3((_e691 < 0f))), vec3(abs(_e691)));
let _e698 = gsB;
let _e702 = given.uOwn[4i];
let _e706 = (select(0.86f, 0.62f, _e698) + (select(-0.4f, -0.62f, (_e702 < 0f)) * _e702));
let _e711 = gsB;
if _e711 {
let _e714 = given.uOwn[6i];
phi_5109_ = ((0.55f * max(_e714, 0f)) - (1.3f * max(-(_e714), 0f)));
} else {
let _e723 = given.uOwn[6i];
phi_5109_ = ((1.25f * max(_e723, 0f)) - max(-(_e723), 0f));
}
let _e730 = phi_5109_;
let _e731 = ((0.5f + (0.05f * sin((_e647 * 0.013f)))) + _e730);
let _e732 = sin(_e731);
let _e733 = cos(_e706);
let _e737 = cos(_e731);
let _e739 = vec3<f32>((_e732 * _e733), -(sin(_e706)), (_e737 * _e733));
let _e741 = vec3<f32>(_e737, 0f, -(_e732));
let _e742 = gsB;
if _e742 {
let _e745 = given.uOwn[6i];
let _e751 = given.uOwn[7i];
phi_5110_ = ((vec3<f32>(0f, 0.75f, -0.1f) + (vec3<f32>(-0.3f, 0.1f, 0.3f) * max(_e745, 0f))) + (vec3<f32>(0f, 1.5f, 0f) * max(_e751, 0f)));
} else {
let _e757 = given.uOwn[6i];
phi_5110_ = (vec3<f32>(0.62f, 0.35f, 0.3f) + (vec3<f32>(-0.6f, -0.5f, -0.3f) * max(_e757, 0f)));
}
let _e762 = phi_5110_;
let _e763 = gsB;
if _e763 {
let _e766 = given.uOwn[6i];
let _e776 = given.uOwn[7i];
phi_5111_ = (((8.4f + (7f * max(-(_e766), 0f))) - (4.4f * max(_e766, 0f))) + (4.2f * max(_e776, 0f)));
} else {
let _e782 = given.uOwn[6i];
phi_5111_ = ((8f + (12f * max(-(_e782), 0f))) - (2.9f * max(_e782, 0f)));
}
let _e791 = phi_5111_;
let _e794 = given.uSpace;
let _e798 = (_e762 - ((_e739 * _e791) * (0.94f + (0.12f * _e794))));
o_1 = _e798;
let _e801 = (*p_7)[0u];
let _e806 = (*p_7)[1u];
let _e809 = normalize((((_e739 * 2f) + (_e741 * _e801)) + (cross(_e739, _e741) * _e806)));
let _e814 = (_e809 + (((step(vec3<f32>(0f, 0f, 0f), _e809) * 2f) - vec3<f32>(1f, 1f, 1f)) * 0.0001f));
d_1 = _e814;
let _e817 = given.uRes[1u];
gsPx = (0.5f / _e817);
gsT = 1000000000f;
gsLine = 0f;
gsLineT = 1000000000f;
gsE = 1000000000f;
gsC = 1000000000f;
gsId = -1i;
gsAx = 1i;
gsSg = 1f;
gsK = 0f;
gsHit = 0f;
gsQ = vec3<f32>(0f, 0f, 0f);
gsN = vec3<f32>(0f, 0f, 1f);
let _e821 = d_1[1u];
let _e822 = (1f / _e821);
let _e823 = d_1[1u];
if (_e823 < -0.001f) {
let _e826 = o_1[1u];
phi_5112_ = (-(_e826) * _e822);
} else {
phi_5112_ = 60f;
}
let _e830 = phi_5112_;
let _e831 = _e814.xz;
let _e832 = (vec2<f32>(1f, 1f) / _e831);
let _e834 = _e798.xz;
let _e835 = -(_e834);
phi_5254_ = 0.04f;
phi_5154_ = -1i;
phi_5147_ = -1i;
phi_5117_ = -1i;
phi_5116_ = 1000000000f;
phi_5115_ = 1000000000f;
phi_5114_ = 0f;
phi_5113_ = 0i;
loop {
let _e840 = phi_5254_;
let _e842 = phi_5154_;
let _e844 = phi_5147_;
let _e846 = phi_5117_;
let _e848 = phi_5116_;
let _e850 = phi_5115_;
let _e852 = phi_5114_;
let _e854 = phi_5113_;
local_13 = _e852;
local_14 = _e850;
local_15 = _e848;
local_24 = _e846;
local_25 = _e848;
local_26 = _e846;
local_27 = _e842;
local_28 = _e850;
local_29 = _e846;
local_32 = _e844;
let _e855 = gsB;
if (_e854 < select(13i, 5i, _e855)) {
let _e858 = gsB;
if _e858 {
param_42 = _e854;
let _e859 = gsMid_f((&param_42));
m_2 = _e859;
param_43 = _e814;
let _e861 = table_2[_e854];
param_44 = _e861;
let _e862 = gsTurn_f((&param_43), (&param_44));
let _e863 = (vec3<f32>(1f, 1f, 1f) / _e862);
param_45 = _e854;
param_46 = _e859;
let _e864 = gsCen_f((&param_45), (&param_46));
param_47 = (_e798 - _e864);
let _e867 = table_2[_e854];
param_48 = _e867;
let _e868 = gsTurn_f((&param_47), (&param_48));
let _e870 = (-(_e868) * _e863);
let _e873 = m_2[2u];
let _e874 = (abs(_e863) * _e873);
t1_1 = (_e870 - _e874);
t2_1 = (_e870 + _e874);
let _e878 = t1_1[0u];
let _e880 = t1_1[1u];
let _e883 = t1_1[2u];
let _e885 = m_2[2u];
let _e890 = t2_1[0u];
let _e892 = t2_1[1u];
let _e895 = t2_1[2u];
phi_5252_ = min(min(_e890, _e892), _e895);
phi_5251_ = (max(max(_e878, _e880), _e883) + select(0f, 1000000f, (_e885 < 0.005f)));
} else {
let _e898 = table_3[_e854];
let _e901 = table_4[_e854][0u];
let _e903 = gsLow;
let _e908 = table_4[_e854][1u];
let _e909 = gsTall;
let _e914 = given.uBands[_e854];
let _e916 = gsLow;
phi_5250_ = (((0.06f + ((_e901 - 0.06f) * _e903)) + (_e908 * _e909)) + ((0.22f * _e914) * _e916));
if (_e854 == 4i) {
phi_5250_ = 1f;
}
let _e921 = phi_5250_;
top[_e854] = _e921;
let _e923 = _e898.xy;
let _e926 = (_e832 * (_e835 + _e923));
let _e928 = (abs(_e832) * _e898.zw);
t1_2 = (_e926 - _e928);
t2_2 = (_e926 + _e928);
let _e932 = t1_2[0u];
let _e934 = t1_2[1u];
let _e937 = o_1[1u];
let _e942 = t2_2[0u];
let _e944 = t2_2[1u];
phi_5252_ = min(_e942, _e944);
phi_5251_ = max(max(_e932, _e934), ((_e921 - _e937) * _e822));
}
let _e947 = phi_5252_;
let _e949 = phi_5251_;
let _e950 = (_e949 - _e947);
if (_e950 < 0f) {
if (_e949 < _e848) {
phi_5297_ = _e846;
phi_5282_ = _e854;
phi_5278_ = _e949;
phi_5274_ = _e848;
} else {
phi_5298_ = _e842;
phi_5275_ = _e850;
if (_e949 < _e850) {
phi_5298_ = _e854;
phi_5275_ = _e949;
}
let _e957 = phi_5298_;
let _e959 = phi_5275_;
phi_5297_ = _e957;
phi_5282_ = _e846;
phi_5278_ = _e848;
phi_5274_ = _e959;
}
let _e961 = phi_5297_;
let _e963 = phi_5282_;
let _e965 = phi_5278_;
let _e967 = phi_5274_;
phi_5307_ = _e840;
phi_5296_ = _e961;
phi_5289_ = _e844;
phi_5281_ = _e963;
phi_5277_ = _e965;
phi_5273_ = _e967;
phi_5269_ = max(_e852, step(_e830, _e947));
} else {
phi_5310_ = _e840;
phi_5294_ = _e844;
if (_e950 < _e840) {
phi_5310_ = _e950;
phi_5294_ = _e854;
}
let _e970 = phi_5310_;
let _e972 = phi_5294_;
phi_5307_ = _e970;
phi_5296_ = _e842;
phi_5289_ = _e972;
phi_5281_ = _e846;
phi_5277_ = _e848;
phi_5273_ = _e850;
phi_5269_ = _e852;
}
let _e974 = phi_5307_;
let _e976 = phi_5296_;
let _e978 = phi_5289_;
let _e980 = phi_5281_;
let _e982 = phi_5277_;
let _e984 = phi_5273_;
let _e986 = phi_5269_;
local_17 = _e974;
local_18 = _e976;
local_19 = _e978;
local_20 = _e980;
local_21 = _e982;
local_22 = _e984;
local_23 = _e986;
continue;
} else {
break;
}
continuing {
let _e2351 = local_17;
phi_5254_ = _e2351;
let _e2354 = local_18;
phi_5154_ = _e2354;
let _e2357 = local_19;
phi_5147_ = _e2357;
let _e2360 = local_20;
phi_5117_ = _e2360;
let _e2363 = local_21;
phi_5116_ = _e2363;
let _e2366 = local_22;
phi_5115_ = _e2366;
let _e2369 = local_23;
phi_5114_ = _e2369;
phi_5113_ = (_e854 + 1i);
}
}
cell = floor((((_e834 + (_e831 * _e830)) * vec2<f32>(0.3846154f, 0.4761905f)) + vec2<f32>(0.5f, 0.5f)));
let _e991 = gsB;
let _e994 = local_13;
let _e998 = local_14;
let _e2403 = local_27;
phi_5153_ = _e2403;
let _e2406 = local_28;
phi_5140_ = _e2406;
let _e2409 = local_29;
phi_5120_ = _e2409;
if ((!(_e991) && (_e994 < 0.5f)) && (_e830 < _e998)) {
let _e1002 = local_15;
if (_e830 < _e1002) {
let _e2394 = local_24;
phi_5155_ = _e2394;
let _e2397 = local_25;
phi_5141_ = _e2397;
phi_5121_ = 20i;
} else {
phi_5155_ = 20i;
phi_5141_ = _e830;
let _e2400 = local_26;
phi_5121_ = _e2400;
}
let _e1005 = phi_5155_;
let _e1007 = phi_5141_;
let _e1009 = phi_5121_;
phi_5153_ = _e1005;
phi_5140_ = _e1007;
phi_5120_ = _e1009;
}
let _e1011 = phi_5153_;
let _e1013 = phi_5140_;
let _e1015 = phi_5120_;
phi_5127_ = false;
phi_5119_ = _e1015;
phi_5118_ = 0i;
loop {
let _e1017 = phi_5127_;
let _e1019 = phi_5119_;
let _e1021 = phi_5118_;
if (_e1021 < 3i) {
if (_e1019 < 0i) {
break;
}
u = _e798;
v = _e814;
let _e1024 = gsB;
if _e1024 {
param_49 = _e1019;
let _e1025 = gsMid_f((&param_49));
m_3 = _e1025;
param_50 = _e1019;
param_51 = _e1025;
let _e1026 = gsCen_f((&param_50), (&param_51));
param_52 = (_e798 - _e1026);
let _e1029 = table_2[_e1019];
param_53 = _e1029;
let _e1030 = gsTurn_f((&param_52), (&param_53));
u = _e1030;
param_54 = _e814;
let _e1032 = table_2[_e1019];
param_55 = _e1032;
let _e1033 = gsTurn_f((&param_54), (&param_55));
v = _e1033;
let _e1035 = m_3[2u];
phi_5132_ = _e1019;
phi_5124_ = vec3(_e1035);
phi_5122_ = vec3<f32>(0f, 0f, 0f);
} else {
if (_e1019 == 20i) {
let _e1039 = cell[0u];
let _e1042 = cell[1u];
let _e1045 = cell[0u];
let _e1046 = cell[1u];
let _e1048 = (_e1045 + (5f * _e1046));
phi_5133_ = (20i + i32((_e1048 - (floor((_e1048 / 11f)) * 11f))));
phi_5125_ = vec3<f32>(1.3f, 4f, 1.05f);
phi_5123_ = vec3<f32>((_e1039 * 2.6f), -4f, (_e1042 * 2.1f));
} else {
let _e1056 = table_3[_e1019];
b_1 = _e1056;
let _e1058 = b_1[0u];
let _e1060 = top[_e1019];
let _e1063 = b_1[1u];
let _e1066 = b_1[2u];
let _e1068 = b_1[3u];
phi_5133_ = _e1019;
phi_5125_ = vec3<f32>(_e1066, 4f, _e1068);
phi_5123_ = vec3<f32>(_e1058, (_e1060 - 4f), _e1063);
}
let _e1071 = phi_5133_;
let _e1073 = phi_5125_;
let _e1075 = phi_5123_;
phi_5132_ = _e1071;
phi_5124_ = _e1073;
phi_5122_ = _e1075;
}
let _e1077 = phi_5132_;
let _e1079 = phi_5124_;
let _e1081 = phi_5122_;
let _e1082 = u;
let _e1083 = (_e1082 - _e1081);
u = _e1083;
let _e1084 = v;
let _e1085 = (vec3<f32>(1f, 1f, 1f) / _e1084);
let _e1087 = (-(_e1083) * _e1085);
let _e1089 = (abs(_e1085) * _e1079);
t1_3 = (_e1087 - _e1089);
t2_3 = (_e1087 + _e1089);
let _e1093 = t1_3[0u];
let _e1095 = t1_3[1u];
let _e1098 = t1_3[2u];
let _e1099 = max(max(_e1093, _e1095), _e1098);
if _e1017 {
let _e1101 = t2_3[0u];
let _e1103 = t2_3[1u];
let _e1106 = t2_3[2u];
let _e1109 = (0.5f * (_e1099 + min(min(_e1101, _e1103), _e1106)));
let _e1110 = u;
let _e1111 = v;
e_1 = (abs((_e1110 + (_e1111 * _e1109))) - _e1079);
let _e1117 = e_1[0u];
let _e1119 = e_1[1u];
let _e1121 = e_1[2u];
let _e1124 = gsPx;
let _e1128 = (1f - (max(_e1117, max(_e1119, _e1121)) / ((_e1124 * _e1109) * 1.3f)));
let _e1129 = gsLine;
if (_e1128 > _e1129) {
gsLine = _e1128;
gsLineT = _e1109;
}
break;
}
let _e1131 = t1_3[1u];
if (_e1099 == _e1131) {
phi_5129_ = 1i;
} else {
let _e1133 = t1_3[0u];
phi_5129_ = select(2i, 0i, (_e1099 == _e1133));
}
let _e1137 = phi_5129_;
let _e1139 = v[_e1137];
let _e1141 = select(-1f, 1f, (_e1139 < 0f));
param_56 = _e1079;
param_57 = _e1077;
param_58 = _e1137;
gsFace_f((&param_56), (&param_57), (&param_58));
let _e1142 = u;
param_59 = _e1142;
param_60 = _e1137;
let _e1143 = gsTo_f((&param_59), (&param_60));
u = _e1143;
let _e1144 = v;
param_61 = _e1144;
param_62 = _e1137;
let _e1145 = gsTo_f((&param_61), (&param_62));
v = _e1145;
let _e1146 = u;
let _e1149 = u[2u];
param_63 = _e1079;
param_64 = _e1137;
let _e1151 = gsTo_f((&param_63), (&param_64));
let _e1157 = v;
let _e1160 = v[2u];
param_65 = vec3<f32>(_e1146.x, _e1146.y, ((_e1149 * _e1141) - _e1151.z));
param_66 = vec3<f32>(_e1157.x, _e1157.y, (_e1160 * _e1141));
param_67 = _e1077;
param_68 = _e1137;
param_69 = _e1141;
gsPit_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e1166 = gsT;
if ((_e1021 == 0i) && (_e1013 < _e1166)) {
phi_5286_ = _e1017;
phi_5285_ = _e1011;
} else {
phi_5286_ = true;
let _e2427 = local_32;
phi_5285_ = _e2427;
}
let _e1170 = phi_5286_;
let _e1172 = phi_5285_;
local_30 = _e1170;
local_31 = _e1172;
continue;
} else {
break;
}
continuing {
let _e2412 = local_30;
phi_5127_ = _e2412;
let _e2415 = local_31;
phi_5119_ = _e2415;
phi_5118_ = (_e1021 + 1i);
}
}
let _e1174 = gsB;
let _e1175 = gsId;
let _e1178 = gsT;
let _e1180 = ((_e1174 && (_e1175 >= 0i)) && (_e1178 < _e830));
let _e1181 = gsB;
let _e1183 = gsId;
let _e1185 = (!(_e1181) && (_e1183 >= 0i));
let _e1186 = gsB;
if (_e1186 && !(_e1180)) {
gsT = _e830;
}
let _e1189 = gsId;
let _e1190 = max(_e1189, 0i);
let _e1191 = gsAx;
let _e1192 = gsSg;
let _e1193 = gsPx;
let _e1194 = gsT;
let _e1195 = (_e1193 * _e1194);
let _e1196 = (_e1190 >= 20i);
let _e1197 = gsB;
if _e1197 {
let _e1206 = table_2[(_e1190 - (i32(floor((f32(_e1190) / f32(5i)))) * 5i))];
phi_5158_ = _e1206;
} else {
phi_5158_ = vec2<f32>(1f, 0f);
}
let _e1208 = phi_5158_;
turn_1 = _e1208;
let _e1209 = gsB;
if _e1209 {
param_70 = (_e1190 - (i32(floor((f32(_e1190) / f32(5i)))) * 5i));
let _e1217 = gsMid_f((&param_70));
phi_5159_ = _e1217;
} else {
phi_5159_ = vec3<f32>(0f, 0f, 0f);
}
let _e1219 = phi_5159_;
mid = _e1219;
let _e1220 = gsB;
if _e1220 {
param_71 = (_e1190 - (i32(floor((f32(_e1190) / f32(5i)))) * 5i));
param_72 = _e1219;
let _e1228 = gsCen_f((&param_71), (&param_72));
phi_5160_ = _e1228;
} else {
phi_5160_ = vec3<f32>(0f, 0f, 0f);
}
let _e1230 = phi_5160_;
let _e1231 = gsT;
pos = (_e798 + (_e814 * _e1231));
param_73 = _e814;
param_74 = _e1208;
let _e1234 = gsTurn_f((&param_73), (&param_74));
let _e1235 = gsN;
let _e1238 = gsN[2u];
param_75 = vec3<f32>(_e1235.x, _e1235.y, (_e1238 * _e1192));
param_76 = _e1191;
let _e1243 = gsTo_f((&param_75), (&param_76));
let _e1244 = gsB;
if _e1244 {
let _e1246 = mid[2u];
phi_5162_ = vec3(_e1246);
} else {
if _e1196 {
phi_5161_ = vec3<f32>(1.3f, 4f, 1.05f);
} else {
let _e1254 = (_e1190 - (i32(floor((f32(_e1190) / f32(13i)))) * 13i));
let _e1257 = table_3[_e1254][2u];
let _e1260 = table_3[_e1254][3u];
phi_5161_ = vec3<f32>(_e1257, 4f, _e1260);
}
let _e1263 = phi_5161_;
phi_5162_ = _e1263;
}
let _e1265 = phi_5162_;
param_77 = _e1265;
param_78 = _e1190;
param_79 = _e1191;
gsFace_f((&param_77), (&param_78), (&param_79));
let _e1268 = given.uOwn[7i];
let _e1269 = max(_e1268, 0f);
let _e1272 = (_e1191 == 1i);
phi_5179_ = false;
phi_5170_ = _e1195;
phi_5163_ = _e1243;
if (((_e1269 > 0f) && _e1185) && _e1272) {
let _e1274 = gsBs;
let _e1277 = (_e1274 * (9.4f - (7.2f * _e1269)));
let _e1278 = -(_e1277);
let _e1280 = gsQ[2u];
let _e1281 = (_e1278 - _e1280);
phi_5180_ = false;
phi_5176_ = _e1195;
phi_5166_ = _e1243;
if (_e1281 > 0f) {
let _e1283 = d_1[1u];
let _e1285 = gsT;
gsT = (_e1285 + (_e1281 / _e1283));
let _e1287 = gsT;
pos = (_e798 + (_e814 * _e1287));
let _e1290 = gsPx;
let _e1291 = gsT;
let _e1293 = gsQ;
let _e1296 = d_1[1u];
let _e1299 = (_e1293.xy + ((_e831 * _e1281) / vec2(_e1296)));
gsQ = vec3<f32>(_e1299.x, _e1299.y, _e1278);
gsN = vec3<f32>(0f, 0f, 1f);
gsHit = 0f;
let _e1303 = gsBs;
gsK = max(floor((_e1277 / _e1303)), 1f);
let _e1307 = gsK;
param_80 = (_e1307 - 1f);
let _e1309 = gsRect_f((&param_80));
let _e1310 = gsQ;
param_81 = _e1310.xy;
param_82 = _e1309;
let _e1312 = gsRectIn_f((&param_81), (&param_82));
gsC = _e1312;
gsE = 1000f;
let _e1313 = gsLineT;
let _e1314 = gsT;
if (_e1313 > _e1314) {
gsLine = 0f;
}
phi_5180_ = true;
phi_5176_ = (_e1290 * _e1291);
phi_5166_ = vec3<f32>(0f, 1f, 0f);
}
let _e1317 = phi_5180_;
let _e1319 = phi_5176_;
let _e1321 = phi_5166_;
phi_5179_ = _e1317;
phi_5170_ = _e1319;
phi_5163_ = _e1321;
}
let _e1323 = phi_5179_;
let _e1325 = phi_5170_;
let _e1327 = phi_5163_;
let _e1328 = gsBw;
let _e1329 = select(0f, 1f, _e1272);
let _e1331 = select(0f, _e1329, (_e1190 == 4i));
let _e1332 = gsK;
let _e1333 = gsN;
param_83 = vec3<f32>(_e1332, dot(_e1333, vec3<f32>(1f, 2f, 3f)), f32(((_e1190 * 3i) + _e1191)));
let _e1339 = hash31_f((&param_83));
nb = (_e1327 + ((vec3<f32>(_e1339, fract((_e1339 * 17f)), fract((_e1339 * 93f))) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.09f));
let _e1348 = pos;
let _e1352 = pos[1u];
param_84 = ((_e1348.xz * 5f) + vec2((_e1352 * 3f)));
let _e1356 = noise_f((&param_84));
let _e1357 = gsHit;
if (_e1357 > 0.5f) {
let _e1360 = gsQ[2u];
phi_5168_ = _e1360;
} else {
let _e1361 = gsE;
let _e1362 = gsC;
phi_5168_ = min(_e1361, _e1362);
}
let _e1365 = phi_5168_;
let _e1371 = given.uTexture;
let _e1379 = gsB;
let _e1388 = gsL[0u];
let _e1389 = gsL[2u];
let _e1396 = nb;
nb = (_e1396 + ((vec3<f32>(_e1388, 0.3f, _e1389) * (((((0.04f + (0.6f * _e1371)) * clamp((((0.05f * _e1328) / _e1325) - 0.8f), 0f, 1f)) * select(1f, 0.3f, _e1379)) * (fract((((_e1365 / _e1328) * 7f) + _e1339)) - 0.5f)) * smoothstep(0.4f, 0.6f, (_e1356 + (0.4f * _e1371))))) + vec3((0.03f * (_e1356 - 0.5f)))));
if _e1323 {
let _e1399 = given.uLow;
let _e1403 = given.uHits;
let _e1406 = pos;
param_85 = ((_e1406.xz * 7f) + vec2((_e647 * 0.23f)));
let _e1412 = noise_f((&param_85));
let _e1414 = pos;
param_86 = (((_e1414.xz * 7f) + vec2<f32>(19f, 19f)) - vec2((_e647 * 0.21f)));
let _e1421 = noise_f((&param_86));
nb = (_e1327 + (vec3<f32>((_e1412 - 0.5f), 0f, (_e1421 - 0.5f)) * ((0.03f + (0.05f * _e1399)) + (0.06f * _e1403))));
}
let _e1426 = nb;
let _e1427 = normalize(_e1426);
nb = _e1427;
let _e1430 = turn_1[0u];
let _e1432 = turn_1[1u];
param_87 = reflect(_e1234, _e1427);
param_88 = vec2<f32>(_e1430, -(_e1432));
let _e1435 = gsTurn_f((&param_87), (&param_88));
r_5 = _e1435;
let _e1436 = turn_1[0u];
let _e1437 = turn_1[1u];
let _e1440 = nb;
param_89 = _e1440;
param_90 = vec2<f32>(_e1436, -(_e1437));
let _e1441 = gsTurn_f((&param_89), (&param_90));
wn = _e1441;
let _e1443 = nb;
let _e1446 = (1f - max(dot(-(_e1234), _e1443), 0f));
let _e1447 = gsL;
let _e1449 = max(dot(_e1441, _e1447), 0f);
let _e1450 = gsE;
let _e1455 = gsLineT;
let _e1456 = gsT;
let _e1459 = gsLine;
let _e1461 = max(clamp((1f - (_e1450 / (_e1325 * 1.3f))), 0f, 1f), select(0f, _e1459, (_e1455 < (_e1456 + 0.05f))));
let _e1462 = gsE;
param_91 = (_e1462 / (0.016f + (0.02f * _e1371)));
let _e1466 = gsV_f((&param_91));
let _e1467 = pos;
param_92 = (_e1467 - _e1230);
param_93 = _e1208;
let _e1469 = gsTurn_f((&param_92), (&param_93));
let _e1470 = nb;
let _e1471 = refract(_e1234, _e1470, 0.65f);
let _e1476 = (_e1471 + (((step(vec3<f32>(0f, 0f, 0f), _e1471) * 2f) - vec3<f32>(1f, 1f, 1f)) * 0.0001f));
let _e1477 = (vec3<f32>(1f, 1f, 1f) / _e1476);
let _e1482 = mid[2u];
t2_4 = ((-(_e1469) * _e1477) + (abs(_e1477) * _e1482));
let _e1486 = t2_4[0u];
let _e1488 = t2_4[1u];
let _e1491 = t2_4[2u];
let _e1493 = max(min(min(_e1486, _e1488), _e1491), 0f);
let _e1495 = (_e1469 + (_e1476 * _e1493));
q_4 = _e1495;
if _e1180 {
let _e1496 = turn_1[0u];
let _e1497 = turn_1[1u];
param_94 = _e1495;
param_95 = vec2<f32>(_e1496, -(_e1497));
let _e1500 = gsTurn_f((&param_94), (&param_95));
phi_5184_ = (_e1500 + _e1230);
} else {
let _e1502 = pos;
phi_5184_ = _e1502;
}
let _e1504 = phi_5184_;
at = _e1504;
let _e1506 = mid[2u];
x_4 = (abs(_e1495) / vec3(max(_e1506, 0.01f)));
let _e1511 = x_4[1u];
let _e1512 = (_e1511 > 0.999f);
phi_3147_ = _e1512;
if _e1512 {
let _e1514 = q_4[1u];
phi_3147_ = (_e1514 < 0f);
}
let _e1517 = phi_3147_;
let _e1519 = mid[2u];
let _e1520 = x_4[1u];
if (_e1520 > 0.999f) {
let _e1523 = x_4[0u];
let _e1525 = x_4[2u];
phi_5186_ = max(_e1523, _e1525);
} else {
let _e1528 = x_4[0u];
if (_e1528 > 0.999f) {
let _e1530 = x_4[1u];
let _e1532 = x_4[2u];
phi_5185_ = max(_e1530, _e1532);
} else {
let _e1534 = x_4[0u];
let _e1535 = x_4[1u];
phi_5185_ = max(_e1534, _e1535);
}
let _e1538 = phi_5185_;
phi_5186_ = _e1538;
}
let _e1540 = phi_5186_;
let _e1543 = ((_e1519 * (1f - _e1540)) / _e1328);
let _e1544 = fract(_e1543);
let _e1545 = gsB;
if _e1545 {
let _e1547 = at[0u];
let _e1551 = at[2u];
phi_5187_ = vec2<f32>((0.5f + (_e1547 * 0.16666667f)), (0.55f - (_e1551 * 0.2f)));
} else {
let _e1556 = pos[0u];
let _e1560 = pos[2u];
phi_5187_ = vec2<f32>((0.5f + (_e1556 * 0.11764706f)), (0.55f - (_e1560 * 0.13333334f)));
}
let _e1565 = phi_5187_;
param_96 = _e1565;
let _e1566 = piece_f((&param_96));
pc_1 = _e1566;
let _e1567 = _e1566.xyz;
let _e1569 = pc_1[3u];
let _e1572 = (_e1567 / vec3(max(_e1569, 0.05f)));
param_97 = _e1504.xz;
param_98 = _e1566;
param_99 = select(0f, 0.25f, _e1180);
let _e1575 = gsPlate_f((&param_97), (&param_98), (&param_99));
if _e1180 {
let _e1576 = gsAmb;
let _e1578 = gsAmb;
let _e1580 = gsSun;
let _e1584 = q_4[1u];
let _e1586 = mid[2u];
param_100 = (floor(_e1543) + f32(_e1190));
let _e1595 = hash11_f((&param_100));
param_101 = 0.92f;
param_102 = 1f;
param_103 = _e1544;
let _e1604 = gsDn_f((&param_101), (&param_102), (&param_103));
let _e1608 = mid[2u];
let _e1611 = gsSaltTint;
let _e1618 = gsHit;
let _e1622 = gsSaltTint;
let _e1623 = gsSun;
let _e1626 = gsAmb;
let _e1631 = gsSaltTint;
let _e1632 = gsSun;
let _e1636 = gsAmb;
let _e1644 = gsL;
let _e1646 = max(dot(_e1435, _e1644), 0f);
let _e1647 = (_e1646 * _e1646);
let _e1648 = (_e1647 * _e1647);
let _e1649 = (_e1648 * _e1648);
let _e1650 = (_e1649 * _e1649);
let _e1651 = gsAmb;
let _e1653 = r_5[1u];
let _e1657 = gsSun;
let _e1670 = gsC;
let _e1676 = (mix(mix(((((mix((mix((_e1576 * 1.2f), ((_e1578 * 2f) + (_e1580 * 0.3f)), vec3(clamp((0.5f + ((0.5f * _e1584) / _e1586)), 0f, 1f))) * (0.9f + (0.2f * _e1595))), (_e1575 * 0.9f), vec3(select(0f, 1f, _e1517))) * (1f - ((0.25f * smoothstep(0.6f, 0.72f, _e1544)) * _e1604))) * (vec3<f32>(1f, 1f, 1f) / (vec3<f32>(1f, 1f, 1f) + (((vec3<f32>(1.05f, 1.05f, 1.05f) - _e1611) * (_e1493 / (_e1608 + 0.2f))) * 1.3f)))) * select(0.92f, 0.5f, (_e1618 > 0.5f))) + (_e1622 * (((_e1623 * _e1449) * 0.4f) + (_e1626 * 0.08f)))), (_e1631 * ((_e1632 * (0.12f + (0.5f * _e1449))) + (_e1636 * 1.5f))), vec3(((0.45f * _e1371) * _e1356))), ((_e1651 * (1.5f + (0.4f * _e1653))) + (_e1657 * (0.12f + ((2.5f * _e1650) * _e1650)))), vec3((0.05f + ((((0.75f * _e1446) * _e1446) * _e1446) * _e1446)))) * (0.62f + (0.38f * clamp((_e1670 / (_e1328 * 0.6f)), 0f, 1f))));
let _e1679 = pc_1[3u];
let _e1684 = gsSaltTint;
let _e1687 = (mix(_e1676, ((_e1676 * _e1572) * 1.5f), vec3((0.5f * clamp(_e1679, 0f, 1f)))) + ((_e1684 * _e1567) * 0.15f));
let _e1689 = max(-(_e1268), 0f);
phi_5188_ = _e1687;
if (_e1689 > 0f) {
let _e1692 = wn[1u];
let _e1696 = pos;
let _e1699 = pos[1u];
param_104 = ((_e1696.xz * 6f) + vec2((_e1699 * 3f)));
let _e1703 = noise_f((&param_104));
let _e1706 = pos;
param_105 = (_e1706.xz * 22f);
let _e1709 = noise_f((&param_105));
let _e1716 = given.uKind[2i];
let _e1718 = pos;
param_106 = (_e1718.xz * 30f);
let _e1721 = noise_f((&param_106));
let _e1725 = gsSun;
let _e1728 = gsAmb;
phi_5188_ = mix(_e1687, ((mix(vec3<f32>(0.75f, 0.75f, 0.75f), _e1716, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.75f + (0.35f * _e1721))) * (((_e1725 * _e1449) * 0.8f) + (_e1728 * 2f))), vec3((smoothstep(0.55f, 0.9f, _e1692) * smoothstep(0.05f, 0.5f, ((((1.6f * _e1689) - 0.75f) + (0.6f * _e1703)) + (0.25f * _e1709))))));
}
let _e1735 = phi_5188_;
let _e1736 = gsAmb;
let _e1741 = gsSun;
let _e1742 = gsE;
param_107 = ((_e1742 - 0.02f) * 83.333336f);
let _e1745 = gsV_f((&param_107));
phi_5189_ = (mix(_e1735, (_e1736 * 0.3f), vec3((0.6f * _e1461))) + (((_e1741 * _e1745) * 0.12f) * (0.4f + _e1449)));
} else {
let _e1751 = gsLineT;
let _e1752 = gsT;
let _e1754 = gsLine;
phi_5189_ = (_e1575 * (1f - (0.5f * select(0f, _e1754, (_e1751 < _e1752)))));
}
let _e1760 = phi_5189_;
let _e1761 = gsAmb;
let _e1763 = gsSun;
let _e1768 = given.uOwn[6i];
let _e1770 = max(-(_e1768), 0f);
let _e1779 = gsT;
let _e1784 = gsL;
param_108 = _e1784;
param_109 = _e1191;
let _e1785 = gsTo_f((&param_108), (&param_109));
lq = _e1785;
param_110 = _e1435;
param_111 = _e1191;
let _e1786 = gsTo_f((&param_110), (&param_111));
let _e1788 = (_e1786.z * _e1192);
let _e1790 = gsQ[2u];
let _e1793 = lq[2u];
lq[2u] = (_e1793 * _e1192);
phi_3569_ = _e1185;
if _e1185 {
let _e1795 = lq[2u];
phi_3569_ = (_e1795 > 0f);
}
let _e1798 = phi_3569_;
if _e1798 {
let _e1799 = gsQ;
let _e1800 = gsN;
let _e1803 = gsHit;
if (_e1803 > 0.5f) {
let _e1805 = gsK;
phi_5190_ = _e1805;
} else {
let _e1806 = gsK;
phi_5190_ = (_e1806 - 1f);
}
let _e1809 = phi_5190_;
param_112 = (_e1799 + (_e1800 * 0.01f));
let _e1810 = lq;
param_113 = _e1810;
param_114 = _e1809;
let _e1811 = gsClimb_f((&param_112), (&param_113), (&param_114));
phi_5191_ = _e1811;
} else {
phi_5191_ = 0f;
}
let _e1813 = phi_5191_;
let _e1814 = gsL;
let _e1816 = (vec2<f32>(1f, 1f) / _e1814.xz);
phi_5193_ = 0f;
phi_5192_ = select(9i, 0i, ((_e1449 * _e1813) > 0f));
loop {
let _e1822 = phi_5193_;
let _e1824 = phi_5192_;
local_16 = _e1822;
if (_e1824 < 9i) {
let _e1827 = table_3[_e1824];
let _e1829 = pos;
let _e1832 = ((_e1827.xy - _e1829.xz) * _e1816);
let _e1834 = (abs(_e1816) * _e1827.zw);
t1_4 = (_e1832 - _e1834);
t2_5 = (_e1832 + _e1834);
let _e1838 = t1_4[0u];
let _e1840 = t1_4[1u];
let _e1844 = t2_5[0u];
let _e1846 = t2_5[1u];
let _e1849 = top[_e1824];
let _e1850 = pos[1u];
let _e1853 = gsL[1u];
if (_e1824 == _e1190) {
phi_5247_ = 0f;
} else {
phi_5247_ = (min(min(_e1844, _e1846), ((_e1849 - _e1850) / _e1853)) - (1.2f * max(max(_e1838, _e1840), 0f)));
}
let _e1860 = phi_5247_;
local_33 = max(_e1822, _e1860);
continue;
} else {
break;
}
continuing {
let _e2452 = local_33;
phi_5193_ = _e2452;
phi_5192_ = (_e1824 + 1i);
}
}
let _e1864 = local_16;
let _e1868 = (_e1813 * (1f - (0.9f * smoothstep(0f, 0.2f, _e1864))));
phi_5238_ = (mix(_e1760, ((_e1761 * 1.6f) + (_e1763 * 0.1f)), vec3(smoothstep(((8f + (8f * _e1770)) + (4f * _e1269)), ((22f + (12f * _e1770)) + (6f * _e1269)), _e1779))) * 1.35f);
if _e1185 {
let _e1870 = given.uPad;
let _e1871 = (0.22f * _e1870);
let _e1877 = given.uMic;
let _e1880 = gsK;
let _e1886 = (fract((f32(_e1190) * 0.377f)) * 0.36f);
let _e1888 = pos[1u];
let _e1895 = gsE;
param_115 = (((((((((_e1871 + (0.04f * sin((_e647 * 0.05f)))) + (0.05f * _e1877)) + (0.085f * _e1880)) + _e1886) + (0.07f * _e1888)) + (0.05f * _e1356)) + (0.07f * _e1339)) + (0.12f * clamp((_e1895 / _e1328), 0f, 1f))) + (0.12f * _e1446));
let _e1902 = gsFilm_f((&param_115));
let _e1908 = pc_1[3u];
let _e1912 = mix(_e1902, ((_e1572 * _e1572) * (0.25f + (0.7f * dot(_e1902, vec3<f32>(0.33f, 0.33f, 0.33f))))), vec3((0.5f * clamp(_e1908, 0f, 1f))));
let _e1914 = gsA[0u];
let _e1916 = gsA[1u];
let _e1918 = (-(_e1790) / min(_e1914, _e1916));
let _e1919 = gsC;
if _e1196 {
phi_5195_ = 0.5f;
} else {
let _e1928 = pos[1u];
phi_5195_ = mix((0.3f + (0.6f * clamp((_e1928 * 0.625f), 0f, 1f))), 1f, _e1329);
}
let _e1935 = phi_5195_;
let _e1936 = (((0.35f + (0.65f * clamp((_e1919 / (_e1328 * 0.9f)), 0f, 1f))) / (1f + (_e1918 * 0.5f))) * _e1935);
let _e1937 = _e1912.zxy;
let _e1938 = (0.4f * _e1936);
param_116 = _e1435;
let _e1941 = gsRoom_f((&param_116));
let _e1947 = gsNgt;
let _e1950 = (mix(vec3<f32>(3f, 2.65f, 2.2f), vec3<f32>(0.18f, 0.24f, 0.4f), vec3(_e1947)) * _e681);
let _e1951 = gsNgt;
let _e1954 = gsDay;
let _e1956 = mix(mix(vec3<f32>(0.085f, 0.1f, 0.145f), vec3<f32>(0.02f, 0.028f, 0.055f), vec3(_e1951)), vec3<f32>(0.62f, 0.62f, 0.62f), vec3(_e1954));
let _e1958 = ((_e1950 * _e1449) * _e1868);
let _e1961 = nb[1u];
phi_5212_ = (_e1912 * ((_e1958 + ((_e1956 * _e1936) * (0.6f + (0.4f * _e1961)))) + ((mix((_e1937 * (0.05f + _e1938)), _e1941, vec3(smoothstep(0f, 0.25f, (_e1788 - (0.45f * _e1918))))) * (0.5f + (((0.5f * _e1446) * _e1446) * _e1446))) * (0.3f + (0.7f * _e1936)))));
if _e1323 {
let _e1979 = given.uKind[1i];
let _e1982 = gsC;
let _e1986 = nb[0u];
let _e1988 = nb[2u];
let _e1992 = floor((((_e1982 / _e1328) * 1.1f) + (0.15f * (_e1986 + _e1988))));
let _e1993 = gsK;
param_117 = ((_e1871 + (0.085f * ((_e1993 - 1f) - _e1992))) + _e1886);
let _e1999 = gsFilm_f((&param_117));
let _e2010 = gsC;
param_118 = _e1435;
let _e2017 = gsRoom_f((&param_118));
let _e2018 = gsC;
let _e2035 = gsL;
phi_5212_ = ((((mix(mix((_e1912 * 0.35f), (_e1979 * 0.45f), vec3<f32>(0.65f, 0.65f, 0.65f)), (_e1999 * 0.55f), vec3((0.75f * exp((-0.4f * _e1992))))) * ((_e1958 * 0.3f) + (_e1956 * 1.2f))) * (0.5f + (0.5f * clamp((_e2010 / _e1328), 0f, 1f)))) + (mix((_e1937 * 0.12f), _e2017, vec3(smoothstep(-0.05f, 0.3f, (_e1788 - (0.3f * clamp((1f - (_e2018 / (_e1328 * 2.5f))), 0f, 1f)))))) * (0.16f + (((0.65f * _e1446) * _e1446) * _e1446)))) + (((_e1950 * _e1868) * pow(max(dot(_e1435, _e2035), 0f), 60f)) * 0.5f));
}
let _e2043 = phi_5212_;
let _e2051 = given.uEnergy;
let _e2055 = gsNgt;
let _e2059 = gsHit;
let _e2066 = gsNgt;
let _e2075 = pc_1[3u];
let _e2081 = ((_e2043 + (((((_e1912 * vec3<f32>(1f, 0.62f, 0.3f)) * _e1331) * clamp((_e1790 * -0.7692308f), 0f, 1f)) * ((0.75f + ((0.8f * _e628) * (0.4f + _e2051))) + (0.6f * _e2055))) * ((0.4f + (0.5f * _e2059)) + _e1938))) + ((((((_e1912 * vec3<f32>(1f, 0.6f, 0.3f)) * _e2066) * clamp((_e1790 * -1.2f), 0f, 1f)) * _e1329) * 0.5f) + ((((_e1912 * _e1572) * _e1572) * _e2075) * (0.1f + (0.5f * _e2051)))));
let _e2089 = gsNgt;
let _e2091 = (((mix(_e1912, vec3<f32>(1f, 0.93f, 0.8f), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.2f + (0.8f * _e1936))) * (0.3f + (0.8f * _e1868))) * mix(1f, 0.25f, _e2089));
let _e2093 = max(-(_e1268), 0f);
phi_5215_ = _e2091;
phi_5214_ = _e2081;
if (_e2093 > 0f) {
let _e2096 = wn[1u];
let _e2100 = pos;
let _e2103 = pos[1u];
param_119 = ((_e2100.xz * 4f) + vec2(_e2103));
let _e2106 = noise_f((&param_119));
let _e2109 = pos;
param_120 = (_e2109.xz * 15f);
let _e2112 = noise_f((&param_120));
param_121 = 0f;
param_122 = 0.05f;
let _e2115 = gsE;
param_123 = _e2115;
let _e2116 = gsDn_f((&param_121), (&param_122), (&param_123));
let _e2120 = (smoothstep(0.55f, 0.9f, _e2096) * smoothstep(0.05f, 0.5f, (((((1.6f * _e2093) - 0.75f) + (0.6f * _e2106)) + (0.25f * _e2112)) - (0.35f * _e2116))));
let _e2123 = given.uKind[2i];
let _e2125 = pos;
param_124 = (_e2125.xz * 24f);
let _e2128 = noise_f((&param_124));
phi_5215_ = (_e2091 * (1f - (0.5f * _e2120)));
phi_5214_ = mix(_e2081, (((mix(vec3<f32>(0.75f, 0.75f, 0.75f), _e2123, vec3<f32>(0.75f, 0.75f, 0.75f)) * (0.75f + (0.35f * _e2128))) * (((_e1958 * 0.62f) + (_e1956 * (0.8f + (1.4f * _e1936)))) + vec3<f32>(0.05f, 0.05f, 0.05f))) * (0.45f + (0.55f * _e1936))), vec3(_e2120));
}
let _e2148 = phi_5215_;
let _e2150 = phi_5214_;
let _e2161 = gsQ;
let _e2163 = gsA;
qn = (_e2161.xy / _e2163);
let _e2166 = qn[0u];
let _e2169 = qn[1u];
let _e2171 = (abs(_e2166) > abs(_e2169));
if _e2171 {
let _e2172 = qn[0u];
phi_5230_ = _e2172;
} else {
let _e2173 = qn[1u];
phi_5230_ = _e2173;
}
let _e2175 = phi_5230_;
if _e2171 {
let _e2176 = qn[1u];
phi_5231_ = _e2176;
} else {
let _e2177 = qn[0u];
phi_5231_ = -(_e2177);
}
let _e2180 = phi_5231_;
let _e2191 = gsK;
let _e2199 = fract((((_e2191 + fract(((((((0.5f * _e2180) / select(_e2175, 0.001f, (abs(_e2175) < 0.001f))) + select(1f, 0f, _e2171)) + select(2f, 0f, (_e2175 > 0f))) * 0.25f) + 1f))) * 0.125f) + (_e647 * 0.02f)));
let _e2202 = given.uPhrase;
let _e2206 = given.uKind[3i];
param_125 = ((8f - (8f * _e2199)) * 12f);
let _e2211 = gsV_f((&param_125));
let _e2217 = gsE;
param_126 = (_e2217 * 26.31579f);
let _e2219 = gsV_f((&param_126));
param_127 = 5f;
param_128 = 8f;
let _e2222 = gsK;
param_129 = _e2222;
let _e2223 = gsDn_f((&param_127), (&param_128), (&param_129));
let _e2226 = gsNgt;
let _e2229 = gsDay;
let _e2236 = gsT;
phi_5238_ = mix(((mix(_e2150, _e2148, vec3(((0.75f * _e1461) * clamp(((0.02f / _e1325) + 0.2f), 0f, 1f)))) + ((_e2148 * _e1466) * 0.14f)) + (((((mix(_e2206, vec3<f32>(1f, 0.85f, 0.6f), vec3<f32>(0.2f, 0.2f, 0.2f)) * (_e1331 * _e2202)) * (_e2211 + exp((_e2199 * -24f)))) * _e2219) * 1.9f) * _e2223)), mix(mix(vec3<f32>(0.1f, 0.095f, 0.11f), vec3<f32>(0.01f, 0.013f, 0.03f), vec3(_e2226)), vec3<f32>(0.7f, 0.7f, 0.7f), vec3(_e2229)), vec3((0.8f * smoothstep((7f + (13f * _e1770)), (17f + (25f * _e1770)), _e2236))));
}
let _e2242 = phi_5238_;
if _e1180 {
phi_5234_ = (_e1190 == 0i);
} else {
phi_5234_ = (_e1331 > 0.5f);
}
let _e2246 = phi_5234_;
phi_5243_ = _e2242;
if _e2246 {
let _e2248 = given.uHits;
let _e2249 = gsK;
param_130 = ((((_e2249 * 0.14285715f) - 1f) + _e2248) * 10f);
let _e2254 = gsV_f((&param_130));
let _e2256 = gsB;
if _e2256 {
phi_5235_ = 0.3f;
} else {
phi_5235_ = ((0.1f + _e1466) + _e1461);
}
let _e2260 = phi_5235_;
let _e2264 = given.uKind[4i];
phi_5243_ = (_e2242 + (mix(_e2264, vec3<f32>(1f, 0.9f, 0.75f), vec3<f32>(0.4f, 0.4f, 0.4f)) * ((_e2248 * _e2254) * _e2260)));
}
let _e2269 = phi_5243_;
let _e2270 = gsE;
param_131 = (_e2270 * 28.571428f);
let _e2272 = gsV_f((&param_131));
let _e2273 = gsC;
param_132 = (_e2273 * 16.666668f);
let _e2275 = gsV_f((&param_132));
let _e2276 = (_e2272 * _e2275);
phi_5244_ = _e2269;
if (_e1180 || _e1185) {
let _e2279 = given.uKeys;
let _e2282 = given.uMic;
phi_5244_ = (_e2269 + (vec3<f32>(1f, 0.93f, 0.8f) * (((((_e2279 * 2f) + (0.4f * _e2282)) * _e2276) * _e2276) * step(0.5f, _e1339))));
}
let _e2292 = phi_5244_;
let _e2293 = gsB;
phi_5245_ = _e2292;
if !(_e2293) {
let _e2295 = (*p_7);
e2_ = (_e2295 - vec2<f32>(0.36f, -0.43f));
let _e2298 = e2_[1u];
let _e2301 = e2_[0u];
let _e2304 = e2_[1u];
let _e2306 = e2_[0u];
let _e2309 = max(((0.94f * _e2298) - (0.35f * _e2301)), ((-0.76f * _e2304) - (0.65f * _e2306)));
param_133 = ((_e2309 + 0.03f) * 45.454544f);
let _e2312 = gsV_f((&param_133));
let _e2314 = gsNgt;
param_134 = -0.022f;
param_135 = 0.022f;
param_136 = _e2309;
let _e2319 = gsDn_f((&param_134), (&param_135), (&param_136));
phi_5245_ = mix(_e2292, (vec3<f32>(0.012f, 0.01f, 0.014f) + ((vec3<f32>(0.36f, 0.21f, 0.17f) * _e2312) * (1f - (0.8f * _e2314)))), vec3((((_e2319 * 0.97f) * (1f - _e1770)) * (1f - max(_e1768, 0f)))));
}
let _e2329 = phi_5245_;
let _e2330 = gsB;
phi_5246_ = _e2329;
if !(_e2330) {
phi_5246_ = (((_e2329 * _e2329) / (_e2329 + vec3<f32>(0.16f, 0.16f, 0.16f))) * 1.35f);
}
let _e2337 = phi_5246_;
let _e2339 = given.uTone;
param_137 = (_e2337 * (1.2f + (0.6f * _e2339)));
let _e2343 = screenOf_f((&param_137));
return _e2343;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_138: f32;
var phi_5311_: f32;
let _e461 = given.uStand[0u];
param_138 = _e461;
let _e462 = rot_f((&param_138));
let _e463 = (*p_8);
(*p_8) = (_e462 * _e463);
let _e467 = given.uBend[0u];
if (_e467 > 1.5f) {
let _e469 = (6.2831855f / _e467);
let _e470 = (*p_8);
let _e471 = length(_e470);
if (_e471 > 0.00001f) {
let _e474 = (*p_8)[1u];
let _e476 = (*p_8)[0u];
phi_5311_ = atan2(_e474, _e476);
} else {
phi_5311_ = 0f;
}
let _e479 = phi_5311_;
let _e486 = abs(((_e479 - (floor((_e479 / _e469)) * _e469)) - (3.1415927f / _e467)));
(*p_8) = (vec2<f32>(cos(_e486), sin(_e486)) * _e471);
}
let _e493 = given.uBend[1u];
let _e495 = (*p_8);
let _e496 = (*p_8);
let _e501 = (*p_8);
(*p_8) = (_e501 * max(0.2f, (1f + ((0.55f * _e493) * dot(_e495, _e496)))));
let _e505 = given.uBend[2u];
let _e508 = (*p_8)[1u];
let _e511 = given.uTime;
let _e515 = (*p_8)[1u];
let _e523 = (*p_8)[0u];
let _e528 = (*p_8)[0u];
let _e537 = (*p_8);
(*p_8) = (_e537 + (vec2<f32>((sin(((_e508 * 9f) + (_e511 * 0.53f))) + (0.6f * sin(((_e515 * 21f) - (_e511 * 0.71f))))), (sin(((_e523 * 8f) - (_e511 * 0.47f))) + (0.6f * sin(((_e528 * 19f) + (_e511 * 0.67f)))))) * (0.02f * _e505)));
let _e539 = (*p_8);
let _e542 = given.uStand[3u];
let _e546 = given.uStand;
return ((_e539 / vec2(_e542)) + _e546.yz);
}
fn main_1() {
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec3<f32>;
var param_142: vec2<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: vec3<f32>;
var param_146: vec2<f32>;
var phi_5027_: vec2<f32>;
var phi_5028_: vec3<f32>;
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
phi_5027_ = _e489;
if _e492 {
param_139 = _e489;
let _e493 = worldStand_f((&param_139));
phi_5027_ = _e493;
}
let _e495 = phi_5027_;
param_140 = _e495;
let _e496 = render_f((&param_140));
let _e497 = max(_e496, vec3<f32>(0f, 0f, 0f));
phi_5028_ = _e497;
if _e492 {
param_141 = _e497;
param_142 = _e484;
let _e498 = worldColour_f((&param_141), (&param_142));
phi_5028_ = _e498;
}
let _e500 = phi_5028_;
param_143 = _e500;
let _e502 = given.uHue;
param_144 = _e502;
let _e503 = hueShift_f((&param_143), (&param_144));
param_145 = _e503;
let _e504 = grade_f((&param_145));
let _e506 = given.uTime;
param_146 = (_e478 + vec2((fract(_e506) * 91.7f)));
let _e511 = hash21_f((&param_146));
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
