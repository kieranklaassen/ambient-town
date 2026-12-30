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
var<private> sfQ: vec2<f32>;
var<private> sfPx: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> sfShade: f32;
var<private> sfThick: f32;
var<private> sfReach: f32;
var<private> sfLen: f32;
var<private> sfLv: array<f32, 4>;
var<private> sfB0_: vec3<f32>;
var<private> sfA0_: vec3<f32>;
var<private> sfA1_: vec3<f32>;
var<private> sfA2_: vec3<f32>;
var<private> sfL: vec3<f32>;
var<private> sfHaze: vec4<f32>;
var<private> sfMid: f32;
var<private> sfS0_: vec4<f32>;
var<private> sfT: vec2<f32>;
var<private> sfS1_: vec4<f32>;
var<private> sfB1_: vec3<f32>;
var<private> sfB2_: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e400 = (*p);
(*p) = fract((_e400 * vec2<f32>(105.354f, 406.228f)));
let _e403 = (*p);
let _e404 = (*p);
let _e408 = (*p);
(*p) = (_e408 + vec2(dot(_e403, (_e404 + vec2(47.04f)))));
let _e412 = (*p)[0u];
let _e414 = (*p)[1u];
return fract((_e412 * _e414));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec3<f32>;
let _e401 = (*c);
q = abs(((fract((_e401.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f)));
let _e410 = (*c)[2u];
let _e411 = q;
let _e418 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((_e411 - vec3(1f)), vec3(0f), vec3(1f)), vec3(_e418)) * _e410);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var K: vec4<f32>;
var q_1: vec4<f32>;
var r: vec4<f32>;
var d: f32;
K = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
let _e404 = (*c_1);
let _e405 = _e404.zy;
let _e406 = K;
let _e407 = _e406.wz;
let _e413 = (*c_1);
let _e414 = _e413.yz;
let _e415 = K;
let _e416 = _e415.xy;
let _e423 = (*c_1)[2u];
let _e425 = (*c_1)[1u];
q_1 = mix(vec4<f32>(_e405.x, _e405.y, _e407.x, _e407.y), vec4<f32>(_e414.x, _e414.y, _e416.x, _e416.y), vec4(step(_e423, _e425)));
let _e429 = q_1;
let _e430 = _e429.xyw;
let _e432 = (*c_1)[0u];
let _e438 = (*c_1)[0u];
let _e439 = q_1;
let _e440 = _e439.yzx;
let _e446 = q_1[0u];
let _e448 = (*c_1)[0u];
r = mix(vec4<f32>(_e430.x, _e430.y, _e430.z, _e432), vec4<f32>(_e438, _e440.x, _e440.y, _e440.z), vec4(step(_e446, _e448)));
let _e453 = r[0u];
let _e455 = r[3u];
let _e457 = r[1u];
d = (_e453 - min(_e455, _e457));
let _e461 = r[2u];
let _e463 = r[3u];
let _e465 = r[1u];
let _e467 = d;
let _e473 = d;
let _e475 = r[0u];
let _e479 = r[0u];
return vec3<f32>(abs((_e461 + ((_e463 - _e465) / ((6f * _e467) + 0.000001f)))), (_e473 / (_e475 + 0.000001f)), _e479);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var pulled: vec3<f32>;
var param_1: vec3<f32>;
var l: f32;
var soft: f32;
var phi_6025_: bool;
let _e407 = given.uCalm;
let _e408 = (_e407 <= 0f);
phi_6025_ = _e408;
if _e408 {
let _e410 = given.uPull;
phi_6025_ = (_e410 <= 0f);
}
let _e413 = phi_6025_;
if _e413 {
let _e414 = (*c_2);
return _e414;
}
let _e415 = (*c_2);
param = _e415;
let _e416 = gradeToHsv_f((&param));
h = _e416;
let _e418 = given.uArcMid;
let _e420 = given.uArcWide;
let _e422 = h[0u];
let _e430 = h[1u];
let _e433 = h[2u];
param_1 = vec3<f32>(fract((_e418 + (_e420 * sin((6.2831855f * (_e422 - 0.32f)))))), (_e430 * 0.9f), _e433);
let _e435 = gradeToRgb_f((&param_1));
pulled = _e435;
let _e436 = (*c_2);
let _e437 = pulled;
let _e439 = given.uPull;
(*c_2) = mix(_e436, _e437, vec3(_e439));
let _e442 = (*c_2);
l = dot(_e442, vec3<f32>(0.299f, 0.587f, 0.114f));
let _e444 = (*c_2);
let _e445 = l;
let _e448 = given.uCalm;
(*c_2) = mix(_e444, vec3(_e445), vec3(_e448));
let _e452 = given.uCalm;
soft = min(_e452, 0.5f);
let _e454 = (*c_2);
let _e455 = soft;
let _e459 = soft;
return ((_e454 * (1f - (0.2f * _e455))) + vec3((0.024f * _e459)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
var a: f32;
var ca: f32;
let _e403 = (*turn);
a = (_e403 * 6.2831855f);
let _e405 = a;
ca = cos(_e405);
let _e407 = (*c_3);
let _e408 = ca;
let _e410 = (*c_3);
let _e412 = a;
let _e416 = (*c_3);
let _e419 = ca;
return (((_e407 * _e408) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e410) * sin(_e412))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e416)) * (1f - _e419)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e400 = (*c_4);
return dot(_e400, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var l_1: f32;
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var t: f32;
var pulled_1: vec3<f32>;
var local: vec3<f32>;
var param_4: vec3<f32>;
var low: f32;
var here: f32;
var local_1: f32;
let _e411 = (*c_5);
let _e416 = given.uTouch[0u];
(*c_5) = (min(_e411, vec3(4f)) * exp2((1.5f * _e416)));
let _e420 = (*c_5);
let _e423 = given.uTouch[1u];
let _e428 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e420, vec3((1f + (select(1.1f, 0.7f, (_e423 < 0f)) * _e428)))), vec3(0f));
let _e435 = (*c_5);
param_2 = _e435;
let _e436 = worldLight_f((&param_2));
l_1 = _e436;
let _e439 = given.uTouch[3u];
if (_e439 > 0f) {
let _e441 = (*c_5);
let _e444 = given.uTouch[3u];
let _e445 = l_1;
(*c_5) = max((_e441 + vec3((_e444 * (1f - (2f * min(_e445, 1f)))))), vec3(0f));
let _e454 = (*c_5);
param_3 = _e454;
let _e455 = worldLight_f((&param_3));
l_1 = _e455;
}
let _e457 = given.uToned;
if (_e457 > 0f) {
let _e459 = l_1;
t = clamp(_e459, 0f, 1f);
let _e461 = t;
if (_e461 < 0.5f) {
let _e465 = given.uTones[0i];
let _e468 = given.uTones[1i];
let _e469 = t;
local = mix(_e465, _e468, vec3(smoothstep(0f, 0.5f, _e469)));
} else {
let _e475 = given.uTones[1i];
let _e478 = given.uTones[2i];
let _e479 = t;
local = mix(_e475, _e478, vec3(smoothstep(0.5f, 1f, _e479)));
}
let _e483 = local;
pulled_1 = _e483;
let _e484 = (*c_5);
let _e485 = pulled_1;
let _e487 = given.uToned;
(*c_5) = mix(_e484, _e485, vec3(_e487));
}
let _e490 = (*c_5);
param_4 = _e490;
let _e491 = worldLight_f((&param_4));
let _e493 = (*c_5);
let _e496 = given.uTouch[2u];
let _e501 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e491), _e493, vec3((1f + (select(1.2f, 1f, (_e496 < 0f)) * _e501)))), vec3(0f));
let _e510 = given.uMist[3u];
if (_e510 > 0f) {
let _e513 = (*p_1)[1u];
low = clamp((0.5f + _e513), 0f, 1f);
let _e517 = given.uMistFrom;
if (_e517 < 0f) {
let _e519 = low;
let _e522 = given.uMistFrom;
local_1 = mix(1f, (1f - _e519), -(_e522));
} else {
let _e525 = low;
let _e527 = given.uMistFrom;
local_1 = mix(1f, _e525, _e527);
}
let _e529 = local_1;
here = _e529;
let _e530 = (*c_5);
let _e532 = given.uMist;
let _e536 = given.uMist[3u];
let _e537 = here;
let _e540 = given.uMistFrom;
(*c_5) = mix(_e530, _e532.xyz, vec3(clamp((_e536 * mix(1f, (1.4f * _e537), abs(_e540))), 0f, 1f)));
}
let _e547 = (*c_5);
let _e549 = given.uEdge;
let _e550 = (*p_1);
return (_e547 * (1f - (_e549 * smoothstep(0.3f, 1.05f, length((_e550 * vec2<f32>(0.8f, 1.1f)))))));
}
fn sfLay_f(col: ptr<function, vec3<f32>>, s: ptr<function, vec4<f32>>, t_1: ptr<function, f32>) -> vec3<f32> {
let _e402 = (*col);
let _e403 = (*s);
let _e406 = (*s)[3u];
let _e410 = (*t_1);
return mix(_e402, (_e403.xyz / vec3(max(_e406, 0.0001f))), vec3((1f - _e410)));
}
fn sfRod_f(q_2: ptr<function, vec2<f32>>, a_1: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, r_1: ptr<function, f32>, px: ptr<function, f32>, side: ptr<function, vec2<f32>>) -> vec3<f32> {
var sa: vec2<f32>;
var ab: vec2<f32>;
var qa: vec2<f32>;
var l_2: f32;
var s_1: f32;
var t_2: f32;
var w: f32;
var rr: f32;
var d_1: f32;
var cov: f32;
let _e415 = (*a_1);
let _e418 = (*a_1)[2u];
sa = (_e415.xy / vec2(_e418));
let _e421 = (*b);
let _e424 = (*b)[2u];
let _e427 = sa;
ab = ((_e421.xy / vec2(_e424)) - _e427);
let _e429 = (*q_2);
let _e430 = sa;
qa = (_e429 - _e430);
let _e432 = ab;
l_2 = max(length(_e432), 0.0001f);
let _e435 = l_2;
let _e436 = ab;
ab = (_e436 / vec2(_e435));
let _e439 = qa;
let _e440 = ab;
let _e442 = l_2;
s_1 = (dot(_e439, _e440) / _e442);
let _e444 = s_1;
let _e446 = (*a_1)[2u];
let _e449 = (*b)[2u];
let _e450 = s_1;
let _e452 = (*a_1)[2u];
let _e454 = (*b)[2u];
t_2 = ((_e444 * _e446) / max((_e449 + (_e450 * (_e452 - _e454))), 0.001f));
let _e461 = (*a_1)[2u];
let _e463 = (*b)[2u];
let _e464 = t_2;
w = mix(_e461, _e463, clamp(_e464, 0f, 1f));
let _e468 = ab[1u];
let _e470 = ab[0u];
(*side) = vec2<f32>(_e468, -(_e470));
let _e473 = (*r_1);
let _e474 = sfLen;
let _e476 = w;
let _e478 = (*px);
rr = max(((_e473 * _e474) / _e476), (_e478 * 0.6f));
let _e481 = qa;
let _e482 = (*side);
d_1 = dot(_e481, _e482);
let _e484 = (*px);
let _e487 = (*px);
let _e489 = rr;
let _e490 = d_1;
let _e494 = (*px);
let _e496 = (*px);
let _e497 = s_1;
let _e498 = l_2;
let _e502 = (*px);
let _e504 = (*px);
let _e505 = l_2;
let _e506 = s_1;
let _e507 = l_2;
cov = ((smoothstep((-(_e484) * 0.8f), (_e487 * 0.8f), (_e489 - abs(_e490))) * smoothstep(-(_e494), _e496, (_e497 * _e498))) * smoothstep(-(_e502), _e504, (_e505 - (_e506 * _e507))));
let _e512 = d_1;
let _e513 = rr;
let _e516 = cov;
let _e517 = t_2;
return vec3<f32>(clamp((_e512 / _e513), -1f, 1f), _e516, _e517);
}
fn sfRich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e401 = (*c_6);
let _e404 = (*c_6);
let _e405 = (*k);
return max(mix(vec3(dot(_e401, vec3<f32>(0.3f, 0.59f, 0.11f))), _e404, vec3(_e405)), vec3(0f));
}
fn sfDye_f(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_5: vec3<f32>;
var param_6: f32;
let _e402 = (*c_7);
let _e403 = (*c_7);
param_5 = (_e402 * _e403);
param_6 = 1.35f;
let _e405 = sfRich_f((&param_5), (&param_6));
(*c_7) = _e405;
let _e406 = (*c_7);
let _e407 = (*c_7);
return (_e406 * ((0.09f / max(dot(_e407, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.04f)) + 0.06f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_260_: bool;
var phi_267_: bool;
var phi_274_: bool;
let _e401 = (*uv)[0u];
let _e402 = (_e401 < 0f);
phi_260_ = _e402;
if !(_e402) {
let _e405 = (*uv)[0u];
phi_260_ = (_e405 > 1f);
}
let _e408 = phi_260_;
phi_267_ = _e408;
if !(_e408) {
let _e411 = (*uv)[1u];
phi_267_ = (_e411 < 0f);
}
let _e414 = phi_267_;
phi_274_ = _e414;
if !(_e414) {
let _e417 = (*uv)[1u];
phi_274_ = (_e417 > 1f);
}
let _e420 = phi_274_;
if _e420 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e421 = (*uv);
let _e422 = textureSample(uMapT, uMapS, _e421);
return _e422;
}
fn sfMetal_f(N: ptr<function, vec3<f32>>) -> vec3<f32> {
var R: vec3<f32>;
var win: f32;
var env: f32;
var s_2: f32;
let _e404 = (*N);
R = reflect(vec3<f32>(0f, 0f, 1f), _e404);
let _e406 = R;
win = (smoothstep(0.25f, 0.75f, dot(_e406, vec3<f32>(-0.7980075f, 0.24937734f, -0.5486301f))) * 1.4f);
let _e411 = R[1u];
let _e417 = R[1u];
let _e421 = win;
let _e424 = R[0u];
env = ((((0.09f + (0.2f * (1f - smoothstep(-0.9f, -0.2f, _e411)))) + (0.18f * smoothstep(0.1f, 0.9f, _e417))) + _e421) + (0.12f * smoothstep(0.4f, 1f, _e424)));
let _e428 = R;
s_2 = clamp(dot(_e428, vec3<f32>(-0.7950464f, 0.3478328f, -0.496904f)), 0f, 1f);
let _e431 = s_2;
let _e432 = s_2;
s_2 = (_e432 * _e431);
let _e434 = s_2;
let _e435 = s_2;
s_2 = (_e435 * _e434);
let _e437 = s_2;
let _e438 = s_2;
s_2 = (_e438 * _e437);
let _e440 = s_2;
let _e441 = s_2;
s_2 = (_e441 * _e440);
let _e443 = env;
let _e445 = s_2;
let _e447 = s_2;
return ((vec3<f32>(0.8f, 0.52f, 0.2f) * _e443) + vec3(((0.5f * _e445) * _e447)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var i: vec2<f32>;
var f: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e406 = (*p_2);
i = floor(_e406);
let _e408 = (*p_2);
f = fract(_e408);
let _e410 = f;
let _e411 = f;
let _e413 = f;
f = ((_e410 * _e411) * (vec2(3f) - (_e413 * 2f)));
let _e418 = i;
param_7 = _e418;
let _e419 = hash21_f((&param_7));
let _e420 = i;
param_8 = (_e420 + vec2<f32>(1f, 0f));
let _e422 = hash21_f((&param_8));
let _e424 = f[0u];
let _e426 = i;
param_9 = (_e426 + vec2<f32>(0f, 1f));
let _e428 = hash21_f((&param_9));
let _e429 = i;
param_10 = (_e429 + vec2<f32>(1f, 1f));
let _e431 = hash21_f((&param_10));
let _e433 = f[0u];
let _e436 = f[1u];
return mix(mix(_e419, _e422, _e424), mix(_e428, _e431, _e433), _e436);
}
fn sfHoop_f(q_3: ptr<function, vec2<f32>>, M: ptr<function, mat4x3<f32>>, c_8: ptr<function, vec3<f32>>, u: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>) -> vec4<f32> {
var a_2: vec3<f32>;
var b_1: vec3<f32>;
var d_2: vec3<f32>;
var h_1: vec3<f32>;
var bd: vec3<f32>;
var da: vec3<f32>;
var ab_1: vec3<f32>;
var g: vec3<f32>;
var gr: vec2<f32>;
var l_3: f32;
var local_2: f32;
var k_1: vec2<f32>;
var off: f32;
var local_3: f32;
var local_4: f32;
let _e419 = (*M);
let _e420 = (*u);
a_2 = (_e419 * vec4<f32>(_e420.x, _e420.y, _e420.z, 0f));
let _e426 = (*M);
let _e427 = (*v);
b_1 = (_e426 * vec4<f32>(_e427.x, _e427.y, _e427.z, 0f));
let _e433 = (*M);
let _e434 = (*c_8);
d_2 = (_e433 * vec4<f32>(_e434.x, _e434.y, _e434.z, 1f));
let _e440 = (*q_3);
h_1 = vec3<f32>(_e440.x, _e440.y, 1f);
let _e444 = b_1;
let _e445 = d_2;
bd = cross(_e444, _e445);
let _e447 = d_2;
let _e448 = a_2;
da = cross(_e447, _e448);
let _e450 = a_2;
let _e451 = b_1;
ab_1 = cross(_e450, _e451);
let _e453 = bd;
let _e454 = h_1;
let _e456 = da;
let _e457 = h_1;
let _e459 = ab_1;
let _e460 = h_1;
g = vec3<f32>(dot(_e453, _e454), dot(_e456, _e457), dot(_e459, _e460));
let _e464 = g[0u];
let _e465 = bd;
let _e469 = g[1u];
let _e470 = da;
let _e475 = g[2u];
let _e476 = ab_1;
gr = ((((_e465.xy * _e464) + (_e470.xy * _e469)) - (_e476.xy * _e475)) * 2f);
let _e481 = gr;
l_3 = max(length(_e481), 0.000001f);
let _e485 = g[2u];
if (abs(_e485) < 0.000001f) {
local_2 = 0.000001f;
} else {
let _e489 = g[2u];
local_2 = _e489;
}
let _e490 = local_2;
g[2u] = _e490;
let _e492 = g;
let _e495 = g[2u];
k_1 = (_e492.xy / vec2(_e495));
let _e498 = k_1;
let _e499 = k_1;
if (abs((dot(_e498, _e499) - 1f)) > 0.9f) {
local_3 = 9f;
} else {
let _e504 = k_1;
let _e505 = k_1;
let _e509 = g[2u];
let _e512 = g[2u];
let _e514 = l_3;
local_3 = ((((dot(_e504, _e505) - 1f) * _e509) * _e512) / _e514);
}
let _e516 = local_3;
off = _e516;
let _e517 = off;
let _e518 = gr;
let _e519 = l_3;
let _e521 = (_e518 / vec2(_e519));
let _e523 = k_1[1u];
let _e525 = k_1[0u];
if (abs(_e525) < 0.000001f) {
local_4 = 0.000001f;
} else {
let _e529 = k_1[0u];
local_4 = _e529;
}
let _e530 = local_4;
return vec4<f32>(_e517, _e521.x, _e521.y, atan2(_e523, _e530));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e400 = (*n);
return fract((sin((_e400 * 127.1f)) * 43758.547f));
}
fn sfThread_f(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, e: ptr<function, vec2<f32>>, w1_: ptr<function, vec3<f32>>, w2_: ptr<function, vec3<f32>>, fam: ptr<function, f32>, i_1: ptr<function, f32>, n_1: ptr<function, f32>, shadow: ptr<function, bool>, skin: ptr<function, bool>) {
var sa_1: vec2<f32>;
var ab_2: vec2<f32>;
var qa_1: vec2<f32>;
var l2_: f32;
var il: f32;
var s_3: f32;
var d_3: f32;
var over: f32;
var local_5: f32;
var ends: f32;
var isA: bool;
var t_3: f32;
var w_1: f32;
var g_1: f32;
var k_2: f32;
var hd: f32;
var hit: f32;
var local_6: f32;
var bd_1: f32;
var amp: f32;
var lp: f32;
var which: f32;
var local_7: f32;
var f0_: i32;
var loud: f32;
var r_2: f32;
var local_8: f32;
var h_2: f32;
var c_9: f32;
var T: vec3<f32>;
var tl: f32;
var th: f32;
var sheen: f32;
var round_: f32;
var bead: f32;
var many: f32;
var bt: f32;
var param_11: f32;
var rb: f32;
var dl: f32;
var bd2_: f32;
var pc: vec4<f32>;
var param_12: vec2<f32>;
var rest: vec3<f32>;
var local_9: vec3<f32>;
var dye: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var col_1: vec3<f32>;
var hi: f32;
var param_15: f32;
var gl: f32;
var run: f32;
var cue: f32;
var param_16: vec3<f32>;
var film: vec3<f32>;
var local_10: vec3<f32>;
var cf: f32;
var was: f32;
var f_1: f32;
var c0_: f32;
var c1_: f32;
var phi_485_: bool;
var phi_516_: bool;
var phi_517_: bool;
var phi_518_: bool;
let _e471 = (*a_3);
let _e474 = (*a_3)[2u];
sa_1 = (_e471.xy / vec2(_e474));
let _e477 = (*b_2);
let _e480 = (*b_2)[2u];
let _e483 = sa_1;
ab_2 = ((_e477.xy / vec2(_e480)) - _e483);
let _e485 = sfQ;
let _e486 = sa_1;
qa_1 = (_e485 - _e486);
let _e488 = ab_2;
let _e489 = ab_2;
l2_ = max(dot(_e488, _e489), 0.000001f);
let _e492 = l2_;
il = inverseSqrt(_e492);
let _e494 = qa_1;
let _e495 = ab_2;
let _e497 = l2_;
s_3 = (dot(_e494, _e495) / _e497);
let _e500 = qa_1[0u];
let _e502 = ab_2[1u];
let _e505 = qa_1[1u];
let _e507 = ab_2[0u];
let _e511 = il;
d_3 = (abs(((_e500 * _e502) - (_e505 * _e507))) * _e511);
let _e513 = (*shadow);
if _e513 {
let _e514 = sfPx;
let _e517 = given.uSpace;
let _e520 = given.uSpace;
local_5 = ((_e514 + 0.012f) + ((0.045f * _e517) * _e520));
} else {
let _e523 = sfPx;
local_5 = (_e523 * 1.5f);
}
let _e525 = local_5;
over = _e525;
let _e526 = s_3;
let _e529 = over;
let _e530 = il;
let _e535 = s_3;
let _e538 = over;
let _e539 = il;
ends = (clamp((0.5f + (((_e526 + 0.012f) * 0.6f) / (_e529 * _e530))), 0f, 1f) * clamp((0.5f + (((1.012f - _e535) * 0.6f) / (_e538 * _e539))), 0f, 1f));
let _e545 = (*shadow);
if _e545 {
let _e546 = ends;
let _e547 = d_3;
let _e548 = sfThick;
let _e551 = over;
let _e553 = over;
let _e555 = d_3;
let _e556 = sfThick;
let _e559 = over;
let _e561 = over;
let _e565 = over;
let _e568 = sfShade;
sfShade = (_e568 + ((_e546 * (clamp((_e547 + (0.011f * _e548)), -(_e551), _e553) - clamp((_e555 - (0.011f * _e556)), -(_e559), _e561))) / (2f * _e565)));
}
let _e571 = given.uVar;
isA = (_e571 < 0.5f);
let _e573 = (*shadow);
let _e574 = (*skin);
let _e575 = (_e573 && _e574);
phi_485_ = _e575;
if _e575 {
let _e578 = given.uOwn[7i];
phi_485_ = (_e578 < 0f);
}
let _e581 = phi_485_;
if _e581 {
let _e582 = ends;
let _e585 = given.uOwn[7i];
let _e588 = sfShade;
sfShade = (_e588 - ((_e582 * _e585) * 0.4f));
}
let _e590 = (*shadow);
let _e592 = ends;
let _e594 = (!(_e590) && (_e592 > 0f));
phi_518_ = _e594;
if _e594 {
let _e595 = d_3;
let _e596 = sfReach;
let _e597 = (_e595 < _e596);
phi_517_ = _e597;
if !(_e597) {
let _e599 = (*skin);
phi_516_ = _e599;
if _e599 {
let _e602 = given.uOwn[7i];
phi_516_ = (_e602 < 0f);
}
let _e605 = phi_516_;
phi_517_ = _e605;
}
let _e607 = phi_517_;
phi_518_ = _e607;
}
let _e609 = phi_518_;
if _e609 {
let _e610 = s_3;
let _e612 = (*a_3)[2u];
let _e615 = (*b_2)[2u];
let _e616 = s_3;
let _e618 = (*a_3)[2u];
let _e620 = (*b_2)[2u];
t_3 = ((_e610 * _e612) / max((_e615 + (_e616 * (_e618 - _e620))), 0.001f));
let _e627 = (*a_3)[2u];
let _e629 = (*b_2)[2u];
let _e630 = t_3;
w_1 = mix(_e627, _e629, clamp(_e630, 0f, 1f));
let _e633 = (*i_1);
let _e635 = (*n_1);
g_1 = ((_e633 * 16f) / _e635);
let _e637 = sfLen;
let _e638 = w_1;
k_2 = (_e637 / _e638);
let _e640 = g_1;
hd = (_e640 - 11.5f);
let _e642 = (*fam);
let _e644 = isA;
if ((_e642 > 0.5f) == _e644) {
local_6 = 0f;
} else {
let _e647 = given.uHits;
let _e648 = hd;
let _e650 = hd;
local_6 = (_e647 * exp(((-(_e648) * _e650) * 0.5f)));
}
let _e655 = local_6;
hit = _e655;
let _e656 = g_1;
let _e661 = given.uBands[i32(clamp(_e656, 0f, 15f))];
bd_1 = _e661;
let _e662 = isA;
let _e665 = given.uEnergy;
let _e668 = bd_1;
let _e671 = hit;
let _e674 = t_3;
amp = (((0.003f + ((select(0.011f, 0.018f, _e662) * (0.4f + _e665)) * _e668)) + (0.018f * _e671)) * sin((3.1415927f * clamp(_e674, 0f, 1f))));
let _e679 = (*i_1);
let _e680 = (*n_1);
lp = (_e679 / _e680);
let _e682 = isA;
if _e682 {
let _e683 = lp;
let _e686 = (*fam);
local_7 = cos((((12.566371f * _e683) + 1f) + _e686));
} else {
let _e689 = lp;
let _e692 = (*fam);
local_7 = cos((((3.1415927f * _e689) - 0.25f) + (0.4f * _e692)));
}
let _e696 = local_7;
which = smoothstep(-0.25f, 0.25f, _e696);
let _e698 = (*fam);
f0_ = (i32(_e698) * 2i);
let _e701 = f0_;
let _e703 = sfLv[_e701];
let _e704 = f0_;
let _e707 = sfLv[(_e704 + 1i)];
let _e708 = which;
loud = mix(_e703, _e707, _e708);
let _e710 = isA;
if _e710 {
local_8 = 0.011f;
} else {
let _e711 = loud;
local_8 = (0.0095f + (0.003f * _e711));
}
let _e714 = local_8;
let _e715 = k_2;
let _e717 = hit;
let _e721 = sfThick;
r_2 = (((_e714 * _e715) * (1f + (0.5f * _e717))) * _e721);
let _e723 = sfPx;
let _e725 = amp;
let _e726 = k_2;
h_2 = max((_e723 * 0.75f), (_e725 * _e726));
let _e729 = ends;
let _e730 = d_3;
let _e731 = r_2;
let _e733 = h_2;
let _e735 = h_2;
let _e737 = d_3;
let _e738 = r_2;
let _e740 = h_2;
let _e742 = h_2;
let _e746 = h_2;
c_9 = ((_e729 * (clamp((_e730 + _e731), -(_e733), _e735) - clamp((_e737 - _e738), -(_e740), _e742))) / (2f * _e746));
let _e749 = d_3;
let _e751 = d_3;
let _e753 = h_2;
let _e754 = h_2;
let _e758 = amp;
let _e759 = k_2;
let _e761 = sfPx;
let _e766 = c_9;
c_9 = (_e766 * mix(1f, (0.8f + (((0.75f * _e749) * _e751) / (_e753 * _e754))), clamp((((_e758 * _e759) / _e761) - 0.5f), 0f, 1f)));
let _e768 = sfB0_;
let _e769 = (*w1_);
let _e771 = (*e)[0u];
let _e774 = (*w2_);
let _e776 = (*e)[1u];
let _e779 = sfA0_;
let _e781 = sfA1_;
let _e783 = (*e)[0u];
let _e786 = sfA2_;
let _e788 = (*e)[1u];
T = normalize((((((_e768 + (_e769 * _e771)) + (_e774 * _e776)) - _e779) - (_e781 * _e783)) - (_e786 * _e788)));
let _e792 = T;
let _e793 = sfL;
tl = dot(_e792, _e793);
let _e795 = T;
let _e796 = sfL;
th = dot(_e795, normalize((_e796 + vec3<f32>(0f, 0f, -1f))));
let _e800 = th;
let _e801 = th;
let _e806 = given.uTone;
sheen = pow(max((1f - (_e800 * _e801)), 0f), mix(12f, 50f, _e806));
let _e809 = d_3;
let _e810 = r_2;
round_ = clamp((_e809 / max(_e810, 0.00001f)), 0f, 1f);
bead = 0f;
let _e816 = given.uOwn[7i];
if (_e816 > 0f) {
many = 9f;
let _e818 = t_3;
let _e819 = many;
let _e821 = (*i_1);
let _e823 = (*fam);
param_11 = ((_e821 * 1.7f) + (_e823 * 9f));
let _e826 = hash11_f((&param_11));
bt = (fract(((_e818 * _e819) + (_e826 * 0.7f))) - 0.5f);
let _e831 = r_2;
let _e833 = sfThick;
let _e837 = loud;
let _e843 = given.uOwn[7i];
rb = ((max((_e831 * 1.6f), (0.0085f * sqrt(_e833))) * (0.65f + (0.5f * _e837))) * sqrt(max(_e843, 0.0001f)));
let _e847 = bt;
let _e848 = many;
let _e850 = il;
dl = ((_e847 / _e848) / _e850);
let _e852 = d_3;
let _e853 = dl;
bd2_ = length(vec2<f32>(_e852, _e853));
let _e856 = rb;
let _e857 = sfPx;
let _e860 = rb;
let _e861 = sfPx;
let _e864 = bd2_;
let _e866 = t_3;
let _e869 = t_3;
bead = ((smoothstep((_e856 + (_e857 * 0.7f)), (_e860 - (_e861 * 0.7f)), _e864) * step(0.02f, _e866)) * step(_e869, 0.98f));
let _e872 = c_9;
let _e875 = given.uOwn[7i];
let _e879 = bead;
let _e880 = ends;
c_9 = max((_e872 * (1f - (0.45f * _e875))), (_e879 * _e880));
let _e883 = round_;
let _e884 = bd2_;
let _e885 = rb;
let _e888 = bead;
round_ = mix(_e883, clamp((_e884 / _e885), 0f, 1f), _e888);
}
let _e890 = lp;
let _e893 = (*fam);
param_12 = vec2<f32>(fract((_e890 + 0.0001f)), (0.3f + (0.4f * _e893)));
let _e897 = piece_f((&param_12));
pc = _e897;
let _e898 = (*fam);
if (_e898 > 0.5f) {
local_9 = vec3<f32>(0.075f, 0.09f, 0.11f);
} else {
let _e900 = isA;
local_9 = select(vec3<f32>(0.25f, 0.22f, 0.185f), vec3<f32>(0.5f, 0.47f, 0.41f), vec3(_e900));
}
let _e903 = local_9;
rest = _e903;
let _e904 = rest;
let _e905 = f0_;
let _e908 = given.uKind[_e905];
let _e909 = f0_;
let _e913 = given.uKind[(_e909 + 1i)];
let _e914 = which;
param_13 = mix(_e908, _e913, vec3(_e914));
let _e917 = sfDye_f((&param_13));
let _e918 = loud;
let _e920 = loud;
dye = mix(_e904, _e917, vec3(clamp(((1.6f * _e918) / (0.35f + _e920)), 0f, 1f)));
let _e926 = dye;
let _e927 = pc;
let _e930 = pc[3u];
param_14 = (_e927.xyz / vec3(max(_e930, 0.03f)));
let _e934 = sfDye_f((&param_14));
let _e936 = pc[3u];
dye = mix(_e926, _e934, vec3((clamp((_e936 * 1.6f), 0f, 1f) * 0.6f)));
let _e942 = dye;
let _e943 = tl;
let _e944 = tl;
let _e950 = bd_1;
let _e954 = sheen;
let _e956 = loud;
let _e959 = given.uEnergy;
col_1 = ((_e942 * ((0.3f + sqrt(max((1f - (_e943 * _e944)), 0f))) + (0.5f * _e950))) + ((vec3<f32>(1f, 0.95f, 0.88f) * _e954) * (0.05f + ((0.2f * _e956) * _e959))));
let _e966 = given.uOwn[6i];
if (_e966 > 0f) {
let _e968 = col_1;
let _e969 = f0_;
let _e972 = given.uKind[_e969];
let _e973 = f0_;
let _e977 = given.uKind[(_e973 + 1i)];
let _e978 = which;
let _e981 = f0_;
let _e984 = given.uKind[_e981];
let _e985 = f0_;
let _e989 = given.uKind[(_e985 + 1i)];
let _e990 = which;
let _e996 = loud;
let _e999 = bd_1;
let _e1003 = pc[3u];
let _e1009 = given.uOwn[6i];
col_1 = mix(_e968, (((mix(_e972, _e977, vec3(_e978)) * mix(_e984, _e989, vec3(_e990))) + vec3(0.03f)) * (((0.16f + (0.6f * _e996)) + (0.4f * _e999)) + (0.4f * _e1003))), vec3(_e1009));
}
let _e1014 = given.uOwn[6i];
if (_e1014 < 0f) {
let _e1016 = col_1;
let _e1017 = dye;
let _e1020 = bd_1;
let _e1024 = round_;
let _e1026 = round_;
let _e1030 = t_3;
let _e1032 = sfThick;
let _e1042 = given.uOwn[6i];
col_1 = mix(_e1016, (((((_e1017 * 0.3f) + vec3<f32>(0.022f, 0.017f, 0.012f)) * (0.7f + (0.5f * _e1020))) * (1.15f - ((0.6f * _e1024) * _e1026))) * (0.8f + (0.3f * sin(((_e1030 * 260f) * clamp((_e1032 - 1f), 0f, 1f)))))), vec3(-(_e1042)));
}
let _e1046 = sfThick;
let _e1048 = bead;
if ((_e1046 > 1f) || (_e1048 > 0f)) {
let _e1051 = round_;
let _e1053 = round_;
let _e1056 = bead;
let _e1057 = sfThick;
let _e1063 = given.uOwn[6i];
let _e1069 = col_1;
col_1 = (_e1069 * mix(1f, (1.2f - ((0.65f * _e1051) * _e1053)), (max(_e1056, clamp((_e1057 - 1f), 0f, 1f)) * (1f - (0.6f * max(_e1063, 0f))))));
}
let _e1071 = bead;
let _e1072 = loud;
let _e1077 = qa_1;
let _e1078 = ab_2;
let _e1079 = s_3;
let _e1082 = r_2;
let _e1086 = r_2;
let _e1093 = col_1;
col_1 = (_e1093 + (((vec3<f32>(1f, 0.97f, 0.92f) * (_e1071 * (0.25f + (0.6f * _e1072)))) * smoothstep(0.55f, 0f, (length(((_e1077 - (_e1078 * _e1079)) + (vec2<f32>(0.35f, -0.35f) * _e1082))) / max((_e1086 * 3f), 0.00001f)))) * 0.6f));
let _e1095 = (*i_1);
let _e1096 = (*fam);
param_15 = (_e1095 + (31f * _e1096));
let _e1099 = hash11_f((&param_15));
hi = _e1099;
let _e1100 = t_3;
let _e1102 = given.uTime;
let _e1103 = hi;
let _e1109 = hi;
gl = (_e1100 - ((fract(((_e1102 * (0.05f + (0.025f * floor((_e1103 * 3f))))) + (_e1109 * 7f))) * 1.6f) - 0.3f));
let _e1116 = t_3;
let _e1119 = given.uHits;
run = ((_e1116 - 1f) + _e1119);
let _e1121 = t_3;
let _e1123 = given.uCue;
cue = ((_e1121 - (1.2f * (1f - _e1123))) + 0.1f);
let _e1128 = gl;
let _e1130 = gl;
let _e1135 = hi;
let _e1141 = given.uPhrase;
let _e1143 = given.uKeys;
let _e1146 = col_1;
col_1 = (_e1146 + (((vec3<f32>(1f, 0.93f, 0.8f) * exp(((-(_e1128) * _e1130) * 220f))) * step(0.86f, fract((_e1135 * 13.7f)))) * (_e1141 + _e1143)));
let _e1148 = col_1;
let _e1151 = given.uKind[4i];
param_16 = _e1151;
let _e1152 = sfDye_f((&param_16));
let _e1156 = hit;
let _e1159 = given.uHits;
let _e1161 = run;
let _e1163 = run;
col_1 = mix(_e1148, ((_e1152 * 3f) + vec3(0.25f)), vec3(clamp(((_e1156 * 0.7f) + ((0.5f * _e1159) * exp(((-(_e1161) * _e1163) * 16f)))), 0f, 1f)));
let _e1173 = given.uCue;
let _e1176 = cue;
let _e1178 = cue;
let _e1183 = col_1;
col_1 = (_e1183 + (((vec3<f32>(1f, 0.94f, 0.84f) * _e1173) * 0.5f) * exp(((-(_e1176) * _e1178) * 30f))));
let _e1185 = col_1;
let _e1186 = sfHaze;
let _e1188 = w_1;
let _e1191 = sfHaze[3u];
col_1 = mix(_e1185, _e1186.xyz, vec3(clamp(((_e1188 - 5.8f) * _e1191), 0f, 1f)));
let _e1198 = given.uOwn[7i];
let _e1200 = (*skin);
if ((_e1198 < 0f) && _e1200) {
let _e1204 = given.uOwn[6i];
if (_e1204 > 0f) {
let _e1206 = col_1;
local_10 = _e1206;
} else {
let _e1207 = dye;
let _e1208 = loud;
local_10 = (_e1207 * (0.9f + (1.3f * _e1208)));
}
let _e1212 = local_10;
let _e1213 = sheen;
let _e1217 = sheen;
film = ((_e1212 * (0.75f + (0.6f * _e1213))) + vec3((0.1f * _e1217)));
let _e1223 = given.uOwn[7i];
let _e1225 = ends;
let _e1227 = (*n_1);
let _e1229 = (*n_1);
let _e1231 = d_3;
let _e1234 = loud;
cf = (((-(_e1223) * _e1225) * smoothstep((1.6f / _e1227), (0.9f / _e1229), _e1231)) * (0.45f + (0.3f * _e1234)));
let _e1238 = c_9;
was = _e1238;
let _e1239 = c_9;
let _e1240 = cf;
c_9 = max(_e1239, _e1240);
let _e1242 = film;
let _e1243 = sfHaze;
let _e1245 = w_1;
let _e1248 = sfHaze[3u];
let _e1253 = col_1;
let _e1254 = was;
let _e1255 = c_9;
col_1 = mix(mix(_e1242, _e1243.xyz, vec3(clamp(((_e1245 - 5.8f) * _e1248), 0f, 1f))), _e1253, vec3(clamp((_e1254 / max(_e1255, 0.001f)), 0f, 1f)));
}
let _e1261 = w_1;
let _e1262 = sfMid;
f_1 = (1f - smoothstep(-0.12f, 0.12f, (_e1261 - _e1262)));
let _e1266 = c_9;
let _e1267 = f_1;
c0_ = min((_e1266 * (1f - _e1267)), 0.97f);
let _e1271 = c_9;
let _e1272 = f_1;
c1_ = min((_e1271 * _e1272), 0.97f);
let _e1275 = col_1;
let _e1280 = c0_;
let _e1282 = sfS0_;
sfS0_ = (_e1282 + (vec4<f32>(_e1275.x, _e1275.y, _e1275.z, 1f) * _e1280));
let _e1284 = c0_;
let _e1287 = sfT[0u];
sfT[0u] = (_e1287 * (1f - _e1284));
let _e1290 = col_1;
let _e1295 = c1_;
let _e1297 = sfS1_;
sfS1_ = (_e1297 + (vec4<f32>(_e1290.x, _e1290.y, _e1290.z, 1f) * _e1295));
let _e1299 = c1_;
let _e1302 = sfT[1u];
sfT[1u] = (_e1302 * (1f - _e1299));
}
return;
}
fn sfSheets_f(q_4: ptr<function, vec2<f32>>, M_1: ptr<function, mat4x3<f32>>, px_1: ptr<function, f32>, turn_1: ptr<function, f32>, n_2: ptr<function, f32>, shadow_1: ptr<function, bool>, on: ptr<function, bool>) {
var a0_: vec3<f32>;
var a1_: vec3<f32>;
var a2_: vec3<f32>;
var h_3: vec3<f32>;
var c0_1: vec3<f32>;
var c1_1: vec3<f32>;
var c2_: vec3<f32>;
var ring: bool;
var per: f32;
var local_11: f32;
var fam_1: i32;
var tw: f32;
var local_12: f32;
var ct: f32;
var st: f32;
var last: f32;
var w1_1: vec3<f32>;
var local_13: vec3<f32>;
var w2_1: vec3<f32>;
var b0_: vec3<f32>;
var b1_: vec3<f32>;
var b2_: vec3<f32>;
var k0_: f32;
var kc: f32;
var kcc: f32;
var nr: i32;
var root: array<vec2<f32>, 6>;
var ks: f32;
var kss: f32;
var ksc: f32;
var m0_: f32;
var m2_: f32;
var k_3: f32;
var u_1: f32;
var v_1: f32;
var w_2: f32;
var fp: f32;
var f0_1: f32;
var e0_: vec2<f32>;
var i_2: i32;
var e1_: vec2<f32>;
var f1_: f32;
var th_1: f32;
var dip: bool;
var u_2: f32;
var local_14: f32;
var j: i32;
var u_3: f32;
var kind: f32;
var none: bool;
var wr: f32;
var t_4: i32;
var c_10: f32;
var s_4: f32;
var cc: f32;
var sc: f32;
var v_2: f32;
var g1_: f32;
var g2_: f32;
var by: f32;
var i0_: f32;
var local_15: f32;
var m: i32;
var i_3: f32;
var e_1: vec2<f32>;
var local_16: vec2<f32>;
var local_17: f32;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec2<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: bool;
var param_26: bool;
var phi_1403_: bool;
var phi_1749_: bool;
var phi_1757_: bool;
var phi_1765_: bool;
var phi_1781_: bool;
var phi_1782_: bool;
var phi_2014_: bool;
var phi_2074_: bool;
var phi_2075_: bool;
var phi_2076_: bool;
let _e483 = (*q_4);
sfQ = _e483;
let _e484 = (*px_1);
sfPx = _e484;
let _e485 = (*px_1);
let _e487 = given.uEnergy;
let _e492 = given.uHits;
sfReach = (_e485 + (0.3f * ((0.018f + (0.02f * (0.4f + _e487))) + (0.03f * _e492))));
let _e499 = given.uOwn[0i];
let _e500 = (_e499 != 0f);
phi_1403_ = _e500;
if !(_e500) {
let _e504 = given.uOwn[7i];
phi_1403_ = (_e504 > 0f);
}
let _e507 = phi_1403_;
if _e507 {
let _e508 = sfThick;
let _e512 = given.uOwn[7i];
let _e515 = sfThick;
let _e519 = sfReach;
sfReach = (_e519 + ((0.004f * _e508) + ((0.014f * max(_e512, 0f)) * max(_e515, 1f))));
}
let _e521 = (*M_1);
let _e522 = sfA0_;
a0_ = (_e521 * vec4<f32>(_e522.x, _e522.y, _e522.z, 1f));
let _e528 = (*M_1);
let _e529 = sfA1_;
a1_ = (_e528 * vec4<f32>(_e529.x, _e529.y, _e529.z, 0f));
let _e535 = (*M_1);
let _e536 = sfA2_;
a2_ = (_e535 * vec4<f32>(_e536.x, _e536.y, _e536.z, 0f));
let _e542 = (*q_4);
h_3 = vec3<f32>(_e542.x, _e542.y, 1f);
let _e546 = h_3;
let _e547 = a0_;
c0_1 = cross(_e546, _e547);
let _e549 = h_3;
let _e550 = a1_;
c1_1 = cross(_e549, _e550);
let _e552 = h_3;
let _e553 = a2_;
c2_ = cross(_e552, _e553);
let _e556 = given.uVar;
ring = (_e556 < 0.5f);
let _e558 = ring;
if _e558 {
let _e559 = (*n_2);
local_11 = (_e559 / 6.2831855f);
} else {
let _e561 = (*n_2);
local_11 = ((_e561 - 1f) * 0.5f);
}
let _e564 = local_11;
per = _e564;
fam_1 = 0i;
loop {
let _e565 = fam_1;
if (_e565 == 0i) {
let _e567 = (*turn_1);
local_12 = _e567;
} else {
let _e568 = (*turn_1);
local_12 = -(_e568);
}
let _e570 = local_12;
tw = _e570;
let _e571 = tw;
ct = cos(_e571);
let _e573 = tw;
st = sin(_e573);
last = -100f;
let _e575 = ring;
if _e575 {
let _e576 = sfB1_;
let _e577 = ct;
let _e579 = sfB2_;
let _e580 = st;
local_13 = ((_e576 * _e577) + (_e579 * _e580));
} else {
let _e583 = sfB1_;
let _e584 = tw;
local_13 = (_e583 * _e584);
}
let _e586 = local_13;
w1_1 = _e586;
let _e587 = sfB2_;
let _e588 = ct;
let _e590 = sfB1_;
let _e591 = st;
w2_1 = ((_e587 * _e588) - (_e590 * _e591));
let _e594 = ring;
let _e595 = w2_1;
w2_1 = select(vec3<f32>(0f, 0f, 0f), _e595, vec3(_e594));
let _e598 = (*M_1);
let _e599 = sfB0_;
b0_ = (_e598 * vec4<f32>(_e599.x, _e599.y, _e599.z, 1f));
let _e605 = (*M_1);
let _e606 = w1_1;
b1_ = (_e605 * vec4<f32>(_e606.x, _e606.y, _e606.z, 0f));
let _e612 = (*M_1);
let _e613 = w2_1;
b2_ = (_e612 * vec4<f32>(_e613.x, _e613.y, _e613.z, 0f));
let _e619 = c0_1;
let _e620 = b0_;
k0_ = dot(_e619, _e620);
let _e622 = c1_1;
let _e623 = b0_;
let _e625 = c0_1;
let _e626 = b1_;
kc = (dot(_e622, _e623) + dot(_e625, _e626));
let _e629 = c1_1;
let _e630 = b1_;
kcc = dot(_e629, _e630);
nr = 0i;
root[0i] = vec2<f32>(0f, 0f);
let _e633 = c2_;
let _e634 = b0_;
let _e636 = c0_1;
let _e637 = b2_;
ks = (dot(_e633, _e634) + dot(_e636, _e637));
let _e640 = c2_;
let _e641 = b2_;
kss = dot(_e640, _e641);
let _e643 = c1_1;
let _e644 = b2_;
let _e646 = c2_;
let _e647 = b1_;
ksc = (0.5f * (dot(_e643, _e644) + dot(_e646, _e647)));
let _e651 = k0_;
let _e652 = kcc;
let _e653 = kss;
m0_ = (_e651 + (0.5f * (_e652 + _e653)));
let _e657 = kcc;
let _e658 = kss;
m2_ = (0.5f * (_e657 - _e658));
let _e661 = ring;
if !(_e661) {
let _e663 = kcc;
let _e666 = kcc;
k_3 = select(_e666, 0.000001f, (abs(_e663) < 0.000001f));
let _e668 = kc;
let _e670 = k_3;
u_1 = ((-0.5f * _e668) / _e670);
let _e672 = u_1;
let _e673 = u_1;
let _e675 = k0_;
let _e676 = k_3;
v_1 = ((_e672 * _e673) - (_e675 / _e676));
let _e679 = v_1;
w_2 = sqrt(max(_e679, 0f));
let _e682 = u_1;
let _e683 = w_2;
root[0i] = vec2<f32>((_e682 - _e683), 0f);
let _e687 = u_1;
let _e688 = w_2;
root[1i] = vec2<f32>((_e687 + _e688), 0f);
let _e692 = v_1;
nr = select(2i, 0i, (_e692 < -0.03f));
}
let _e695 = m0_;
let _e696 = kc;
let _e699 = ks;
let _e702 = m2_;
let _e705 = ksc;
fp = ((((_e695 + (_e696 * 0.8660254f)) - (_e699 * 0.5f)) + (_e702 * 0.5f)) - (_e705 * 0.8660254f));
let _e708 = m0_;
let _e709 = kc;
let _e711 = m2_;
f0_1 = ((_e708 + _e709) + _e711);
e0_ = vec2<f32>(1f, 0f);
i_2 = 0i;
loop {
let _e714 = e0_[0u];
let _e717 = e0_[1u];
let _e721 = e0_[1u];
let _e724 = e0_[0u];
e1_ = vec2<f32>(((_e714 * 0.8660254f) - (_e717 * 0.5f)), ((_e721 * 0.8660254f) + (_e724 * 0.5f)));
let _e728 = m0_;
let _e729 = kc;
let _e731 = e1_[0u];
let _e734 = ks;
let _e736 = e1_[1u];
let _e739 = m2_;
let _e741 = e1_[0u];
let _e743 = e1_[0u];
let _e746 = e1_[1u];
let _e748 = e1_[1u];
let _e753 = ksc;
let _e756 = e1_[0u];
let _e759 = e1_[1u];
f1_ = ((((_e728 + (_e729 * _e731)) + (_e734 * _e736)) + (_e739 * ((_e741 * _e743) - (_e746 * _e748)))) + (((2f * _e753) * _e756) * _e759));
let _e762 = i_2;
th_1 = (f32(_e762) * 0.5235988f);
let _e765 = f0_1;
let _e766 = fp;
let _e768 = ((_e765 * _e766) > 0f);
phi_1749_ = _e768;
if _e768 {
let _e769 = f0_1;
let _e770 = f1_;
phi_1749_ = ((_e769 * _e770) > 0f);
}
let _e774 = phi_1749_;
phi_1757_ = _e774;
if _e774 {
let _e775 = f0_1;
let _e777 = fp;
phi_1757_ = (abs(_e775) <= abs(_e777));
}
let _e781 = phi_1757_;
phi_1765_ = _e781;
if _e781 {
let _e782 = f0_1;
let _e784 = f1_;
phi_1765_ = (abs(_e782) < abs(_e784));
}
let _e788 = phi_1765_;
dip = _e788;
let _e789 = ring;
let _e790 = nr;
let _e792 = (_e789 && (_e790 < 5i));
phi_1782_ = _e792;
if _e792 {
let _e793 = dip;
phi_1781_ = _e793;
if !(_e793) {
let _e795 = f0_1;
let _e796 = f1_;
phi_1781_ = ((_e795 * _e796) <= 0f);
}
let _e800 = phi_1781_;
phi_1782_ = _e800;
}
let _e802 = phi_1782_;
if _e802 {
let _e803 = dip;
if _e803 {
let _e804 = fp;
let _e805 = f1_;
let _e808 = fp;
let _e809 = f1_;
let _e811 = f0_1;
let _e814 = f0_1;
local_14 = ((0.5f * (_e804 - _e805)) / (((_e808 + _e809) - (2f * _e811)) + select(-0.000000001f, 0.000000001f, (_e814 > 0f))));
} else {
let _e819 = f0_1;
let _e820 = f0_1;
let _e821 = f1_;
let _e823 = f0_1;
let _e824 = f1_;
local_14 = clamp((_e819 / ((_e820 - _e821) + select(-0.000000001f, 0.000000001f, (_e823 > _e824)))), 0f, 1f);
}
let _e830 = local_14;
u_2 = _e830;
let _e831 = nr;
nr = (_e831 + 1i);
let _e833 = th_1;
let _e834 = u_2;
let _e837 = dip;
root[_e831] = vec2<f32>((_e833 + (0.5235988f * _e834)), select(0f, -1f, _e837));
let _e841 = dip;
if _e841 {
let _e842 = nr;
nr = (_e842 + 1i);
let _e844 = th_1;
let _e845 = u_2;
root[_e842] = vec2<f32>((_e844 + (0.5235988f * _e845)), 1f);
}
}
let _e850 = f0_1;
fp = _e850;
let _e851 = f1_;
f0_1 = _e851;
let _e852 = e1_;
e0_ = _e852;
continue;
continuing {
let _e853 = i_2;
let _e854 = (_e853 + 1i);
i_2 = _e854;
let _e856 = ring;
let _e858 = (*on);
break if !((((_e854 < 12i) && _e856) && _e858));
}
}
j = 0i;
loop {
let _e861 = j;
let _e864 = root[_e861][0u];
u_3 = _e864;
let _e865 = j;
let _e868 = root[_e865][1u];
kind = _e868;
let _e869 = j;
let _e870 = nr;
let _e872 = (*on);
none = ((_e869 >= _e870) || !(_e872));
wr = 1f;
let _e875 = ring;
let _e876 = none;
t_4 = select(1i, 0i, (_e875 && !(_e876)));
loop {
let _e880 = u_3;
c_10 = cos(_e880);
let _e882 = u_3;
s_4 = sin(_e882);
let _e884 = c_10;
let _e885 = c_10;
let _e887 = s_4;
let _e888 = s_4;
cc = ((_e884 * _e885) - (_e887 * _e888));
let _e891 = s_4;
let _e893 = c_10;
sc = ((2f * _e891) * _e893);
let _e895 = m0_;
let _e896 = kc;
let _e897 = c_10;
let _e900 = ks;
let _e901 = s_4;
let _e904 = m2_;
let _e905 = cc;
let _e908 = ksc;
let _e909 = sc;
v_2 = ((((_e895 + (_e896 * _e897)) + (_e900 * _e901)) + (_e904 * _e905)) + (_e908 * _e909));
let _e912 = kc;
let _e914 = s_4;
let _e916 = ks;
let _e917 = c_10;
let _e920 = m2_;
let _e922 = sc;
let _e925 = ksc;
let _e927 = cc;
g1_ = ((((-(_e912) * _e914) + (_e916 * _e917)) - ((2f * _e920) * _e922)) + ((2f * _e925) * _e927));
let _e930 = kc;
let _e932 = c_10;
let _e934 = ks;
let _e935 = s_4;
let _e938 = m2_;
let _e940 = cc;
let _e943 = ksc;
let _e945 = sc;
g2_ = ((((-(_e930) * _e932) - (_e934 * _e935)) - ((4f * _e938) * _e940)) - ((4f * _e943) * _e945));
let _e948 = g1_;
let _e951 = g1_;
g1_ = select(_e951, 0.000001f, (abs(_e948) < 0.000001f));
let _e953 = g2_;
let _e956 = g2_;
g2_ = select(_e956, 0.000001f, (abs(_e953) < 0.000001f));
let _e958 = v_2;
let _e959 = g1_;
by = clamp((_e958 / _e959), -0.4f, 0.4f);
let _e962 = t_4;
let _e964 = kind;
if ((_e962 == 0i) && (_e964 != 0f)) {
let _e967 = g1_;
let _e968 = g1_;
let _e970 = g2_;
let _e971 = g2_;
let _e974 = v_2;
let _e976 = g2_;
wr = (((_e967 * _e968) / (_e970 * _e971)) - ((2f * _e974) / _e976));
let _e979 = g1_;
let _e980 = g2_;
let _e983 = kind;
let _e984 = wr;
by = (clamp((_e979 / _e980), -0.3f, 0.3f) - (_e983 * sqrt(max(_e984, 0f))));
}
let _e989 = ring;
let _e990 = !(_e989);
phi_2014_ = _e990;
if !(_e990) {
let _e992 = t_4;
let _e994 = wr;
phi_2014_ = ((_e992 == 1i) && (_e994 < 0.004f));
}
let _e998 = phi_2014_;
let _e999 = by;
let _e1001 = u_3;
u_3 = (_e1001 - select(_e999, 0f, _e998));
continue;
continuing {
let _e1003 = t_4;
let _e1004 = (_e1003 + 1i);
t_4 = _e1004;
break if !((_e1004 < 2i));
}
}
let _e1007 = none;
let _e1008 = wr;
none = (_e1007 || (_e1008 < -0.4f));
let _e1011 = ring;
if _e1011 {
let _e1012 = u_3;
let _e1013 = per;
local_15 = (_e1012 * _e1013);
} else {
let _e1015 = u_3;
let _e1017 = per;
let _e1019 = (*n_2);
local_15 = clamp(((_e1015 + 1f) * _e1017), -2f, _e1019);
}
let _e1021 = local_15;
i0_ = floor(_e1021);
m = 0i;
loop {
let _e1023 = i0_;
let _e1024 = m;
i_3 = (_e1023 + f32(_e1024));
let _e1027 = none;
let _e1029 = i_3;
let _e1030 = last;
let _e1032 = (!(_e1027) && (_e1029 > _e1030));
phi_2076_ = _e1032;
if _e1032 {
let _e1033 = ring;
phi_2075_ = _e1033;
if !(_e1033) {
let _e1035 = i_3;
let _e1036 = (_e1035 >= 0f);
phi_2074_ = _e1036;
if _e1036 {
let _e1037 = i_3;
let _e1038 = (*n_2);
phi_2074_ = (_e1037 <= (_e1038 - 1f));
}
let _e1042 = phi_2074_;
phi_2075_ = _e1042;
}
let _e1044 = phi_2075_;
phi_2076_ = _e1044;
}
let _e1046 = phi_2076_;
if _e1046 {
let _e1047 = i_3;
last = _e1047;
let _e1048 = ring;
if _e1048 {
let _e1049 = i_3;
let _e1050 = per;
let _e1053 = i_3;
let _e1054 = per;
local_16 = vec2<f32>(cos((_e1049 / _e1050)), sin((_e1053 / _e1054)));
} else {
let _e1058 = i_3;
let _e1059 = per;
local_16 = vec2<f32>(((_e1058 / _e1059) - 1f), 0f);
}
let _e1063 = local_16;
e_1 = _e1063;
let _e1064 = a0_;
let _e1065 = a1_;
let _e1067 = e_1[0u];
let _e1070 = a2_;
let _e1072 = e_1[1u];
let _e1075 = b0_;
let _e1076 = b1_;
let _e1078 = e_1[0u];
let _e1081 = b2_;
let _e1083 = e_1[1u];
let _e1086 = fam_1;
let _e1088 = ring;
if _e1088 {
let _e1089 = i_3;
let _e1090 = (*n_2);
local_17 = (_e1089 - (floor((_e1089 / _e1090)) * _e1090));
} else {
let _e1095 = i_3;
local_17 = _e1095;
}
let _e1096 = m;
let _e1098 = wr;
param_17 = ((_e1064 + (_e1065 * _e1067)) + (_e1070 * _e1072));
param_18 = ((_e1075 + (_e1076 * _e1078)) + (_e1081 * _e1083));
let _e1101 = e_1;
param_19 = _e1101;
let _e1102 = w1_1;
param_20 = _e1102;
let _e1103 = w2_1;
param_21 = _e1103;
param_22 = f32(_e1086);
let _e1104 = local_17;
param_23 = _e1104;
let _e1105 = (*n_2);
param_24 = _e1105;
let _e1106 = (*shadow_1);
param_25 = _e1106;
param_26 = ((_e1096 == 0i) && (_e1098 > 0f));
sfThread_f((&param_17), (&param_18), (&param_19), (&param_20), (&param_21), (&param_22), (&param_23), (&param_24), (&param_25), (&param_26));
}
continue;
continuing {
let _e1107 = m;
let _e1108 = (_e1107 + 1i);
m = _e1108;
break if !((_e1108 < 2i));
}
}
continue;
continuing {
let _e1111 = j;
let _e1112 = (_e1111 + 1i);
j = _e1112;
let _e1113 = nr;
let _e1115 = (*on);
break if !(((_e1112 < _e1113) && _e1115));
}
}
continue;
continuing {
let _e1118 = fam_1;
let _e1119 = (_e1118 + 1i);
fam_1 = _e1119;
let _e1121 = (*on);
break if !(((_e1119 < 2i) && _e1121));
}
}
return;
}
fn rot_f(a_4: ptr<function, f32>) -> mat2x2<f32> {
var c_11: f32;
var s_5: f32;
let _e402 = (*a_4);
c_11 = cos(_e402);
let _e404 = (*a_4);
s_5 = sin(_e404);
let _e406 = c_11;
let _e407 = s_5;
let _e409 = s_5;
let _e410 = c_11;
return mat2x2<f32>(vec2<f32>(_e406, -(_e407)), vec2<f32>(_e409, _e410));
}
fn render_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var a_5: bool;
var hw: f32;
var zoom: f32;
var local_18: f32;
var local_19: f32;
var whole: vec2<f32>;
var cell: f32;
var apart: f32;
var lie: f32;
var per_1: f32;
var k_4: f32;
var oy: f32;
var local_20: f32;
var e_2: f32;
var px_2: f32;
var camY: f32;
var shy: f32;
var ox: f32;
var local_21: f32;
var was_1: f32;
var tent: f32;
var cup: f32;
var face: f32;
var side_1: f32;
var air: f32;
var dark: f32;
var local_22: f32;
var OFF: f32;
var local_23: vec3<f32>;
var M_2: mat4x3<f32>;
var Mf: mat4x3<f32>;
var Mw: mat4x3<f32>;
var ro: vec3<f32>;
var rd: vec3<f32>;
var tg: f32;
var drone: f32;
var turn_2: f32;
var g_2: vec3<f32>;
var q_5: vec3<f32>;
var qw: vec3<f32>;
var yaw: f32;
var local_24: f32;
var local_25: f32;
var ax: vec3<f32>;
var fz: vec3<f32>;
var t1_: f32;
var t2_: f32;
var post: f32;
var sw: f32;
var la: f32;
var lb: f32;
var foot: array<vec3<f32>, 2>;
var tall: f32;
var head: array<vec3<f32>, 2>;
var tw_1: f32;
var dp: vec3<f32>;
var dq: vec3<f32>;
var x0_: vec3<f32>;
var wide: vec3<f32>;
var param_27: f32;
var param_28: f32;
var slope: f32;
var gr_1: vec2<f32>;
var rim: f32;
var local_26: f32;
var halfW: f32;
var sx: f32;
var tcov: f32;
var local_27: f32;
var scov: f32;
var local_28: f32;
var wd: vec2<f32>;
var ex: f32;
var n_3: f32;
var bent: f32;
var onWall: bool;
var near: bool;
var local_29: bool;
var dim: bool;
var local_30: bool;
var fd: vec2<f32>;
var fog: vec3<f32>;
var low_1: vec3<f32>;
var high: vec3<f32>;
var local_31: vec4<f32>;
var onGround: f32;
var open: bool;
var param_29: vec2<f32>;
var param_30: mat4x3<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: bool;
var param_35: bool;
var sh: bool;
var more: bool;
var local_32: vec2<f32>;
var local_33: vec2<f32>;
var local_34: mat4x3<f32>;
var local_35: mat4x3<f32>;
var local_36: f32;
var local_37: f32;
var param_36: vec2<f32>;
var param_37: mat4x3<f32>;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: bool;
var param_42: bool;
var col_2: vec3<f32>;
var ps: f32;
var k_5: i32;
var local_38: bool;
var h_4: vec4<f32>;
var local_39: vec2<f32>;
var local_40: mat4x3<f32>;
var param_43: vec2<f32>;
var param_44: mat4x3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var pc_1: vec2<f32>;
var d_4: vec2<f32>;
var ld: vec2<f32>;
var local_41: f32;
var al: f32;
var ac: f32;
var wq: vec2<f32>;
var param_48: vec2<f32>;
var out: vec3<f32>;
var gd: vec2<f32>;
var ld_1: vec2<f32>;
var nz: f32;
var param_49: vec2<f32>;
var rp: f32;
var param_50: vec2<f32>;
var gr2_: vec3<f32>;
var param_51: vec2<f32>;
var k_6: i32;
var d_5: vec2<f32>;
var al_1: f32;
var ac_1: f32;
var h_5: vec4<f32>;
var param_52: vec2<f32>;
var param_53: mat4x3<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var N_1: vec3<f32>;
var param_57: vec2<f32>;
var t_5: vec3<f32>;
var param_58: vec2<f32>;
var k_7: i32;
var f_2: vec2<f32>;
var ab_3: vec2<f32>;
var d_6: vec2<f32>;
var s_6: f32;
var fl: vec3<f32>;
var gd_1: vec2<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var ring_1: array<vec4<f32>, 2>;
var bar: array<vec4<f32>, 2>;
var k_8: i32;
var c_12: vec3<f32>;
var u_4: vec3<f32>;
var v_3: vec3<f32>;
var h_6: vec4<f32>;
var param_61: vec2<f32>;
var param_62: mat4x3<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var w_3: f32;
var r_3: f32;
var cov_1: f32;
var x: f32;
var f_3: f32;
var lp_1: f32;
var m_1: vec3<f32>;
var param_66: vec3<f32>;
var pc_2: vec4<f32>;
var local_42: vec4<f32>;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var silk: vec3<f32>;
var param_69: vec3<f32>;
var b_3: f32;
var s_7: f32;
var local_43: f32;
var hd_1: vec3<f32>;
var r_4: vec3<f32>;
var side_2: vec2<f32>;
var param_70: vec2<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec2<f32>;
var kd: vec2<f32>;
var kl: f32;
var kc_1: f32;
var local_44: f32;
var N_2: vec3<f32>;
var local_45: vec3<f32>;
var c_13: vec3<f32>;
var param_76: vec3<f32>;
var edge: f32;
var tick: f32;
var cue_1: f32;
var at: f32;
var at2_: f32;
var w_4: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec4<f32>;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: vec4<f32>;
var param_82: f32;
var phi_3754_: bool;
var phi_3764_: bool;
var phi_3792_: bool;
var phi_3801_: bool;
var phi_3810_: bool;
var phi_3827_: bool;
var phi_3834_: bool;
var phi_3842_: bool;
var phi_3853_: bool;
var phi_3865_: bool;
var phi_3877_: bool;
var phi_3884_: bool;
var phi_3890_: bool;
var phi_3897_: bool;
var phi_3909_: bool;
var phi_4061_: bool;
var phi_4073_: bool;
var phi_4079_: bool;
var phi_4085_: bool;
var phi_4791_: bool;
var phi_5406_: bool;
let _e620 = given.uDrone;
sfLv[0i] = _e620;
let _e623 = given.uPad;
sfLv[1i] = _e623;
let _e626 = given.uTexture;
sfLv[2i] = _e626;
let _e629 = given.uPhrase;
sfLv[3i] = _e629;
let _e632 = given.uVar;
a_5 = (_e632 < 0.5f);
let _e636 = given.uRes[0u];
let _e640 = given.uRes[1u];
hw = ((0.5f * _e636) / _e640);
let _e642 = a_5;
if _e642 {
let _e643 = hw;
local_18 = clamp((0.5f / _e643), 1f, 1.8f);
} else {
let _e646 = hw;
local_18 = clamp((0.66f / _e646), 1f, 2.4f);
}
let _e649 = local_18;
zoom = _e649;
let _e650 = (*p_3);
let _e651 = zoom;
let _e653 = a_5;
if _e653 {
let _e654 = zoom;
local_19 = ((_e654 - 1f) * 0.06f);
} else {
local_19 = 0f;
}
let _e657 = local_19;
(*p_3) = ((_e650 * _e651) + vec2<f32>(0f, _e657));
let _e660 = (*p_3);
whole = _e660;
cell = 0f;
apart = 1f;
let _e663 = given.uOwn[5i];
lie = max(_e663, 0f);
let _e665 = lie;
if (_e665 > 0f) {
let _e667 = a_5;
let _e669 = lie;
let _e672 = lie;
per_1 = (select(1.16f, 0.78f, _e667) + ((3f * (1f - _e669)) * (1f - _e672)));
let _e676 = a_5;
let _e678 = lie;
k_4 = (1f + (select(1.25f, 0.85f, _e676) * _e678));
let _e681 = a_5;
oy = select(0.05f, 0.02f, _e681);
let _e683 = k_4;
let _e684 = zoom;
zoom = (_e684 * _e683);
let _e686 = (*p_3);
let _e687 = k_4;
let _e689 = a_5;
if _e689 {
let _e690 = hw;
local_20 = (-0.2f * clamp(((_e690 * 1.6f) - 0.5f), 0f, 1f));
} else {
local_20 = 0f;
}
let _e695 = local_20;
let _e696 = oy;
let _e698 = lie;
(*p_3) = ((_e686 * _e687) + (vec2<f32>(_e695, _e696) * _e698));
let _e701 = (*p_3);
whole = _e701;
let _e703 = (*p_3)[0u];
let _e704 = per_1;
let _e706 = a_5;
cell = floor(((_e703 / _e704) + select(0.58f, 0.78f, _e706)));
let _e710 = cell;
let _e711 = per_1;
let _e714 = (*p_3)[0u];
(*p_3)[0u] = (_e714 - (_e710 * _e711));
let _e718 = (*p_3)[0u];
let _e719 = per_1;
let _e721 = a_5;
e_2 = ((_e718 / _e719) + select(0.08f, 0.28f, _e721));
let _e724 = e_2;
apart = smoothstep(0.5f, 0.4f, abs(_e724));
}
let _e727 = zoom;
let _e730 = given.uRes[1u];
px_2 = (_e727 / _e730);
let _e732 = a_5;
camY = select(1.5f, 2.75f, _e732);
let _e734 = a_5;
shy = select(0.03f, 0.375f, _e734);
let _e736 = a_5;
if _e736 {
let _e737 = hw;
local_21 = (-0.2f * clamp(((_e737 * 1.6f) - 0.5f), 0f, 1f));
} else {
local_21 = 0f;
}
let _e742 = local_21;
ox = _e742;
let _e745 = given.uOwn[5i];
if (_e745 < 0f) {
let _e747 = camY;
was_1 = _e747;
let _e748 = camY;
let _e749 = a_5;
let _e753 = given.uOwn[5i];
camY = mix(_e748, select(0.4f, 0.25f, _e749), -(_e753));
let _e756 = was_1;
let _e757 = camY;
let _e759 = a_5;
let _e762 = shy;
shy = (_e762 - ((_e756 - _e757) * select(0.2625f, 0.2556f, _e759)));
}
let _e766 = given.uOwn[1i];
tent = max(_e766, 0f);
let _e770 = given.uOwn[1i];
cup = max(-(_e770), 0f);
let _e775 = given.uOwn[3i];
face = max(_e775, 0f);
let _e779 = given.uOwn[3i];
side_1 = max(-(_e779), 0f);
let _e784 = given.uOwn[4i];
air = max(_e784, 0f);
let _e788 = given.uOwn[4i];
dark = max(-(_e788), 0f);
let _e793 = given.uOwn[0i];
if (_e793 == 0f) {
local_22 = 1f;
} else {
let _e797 = given.uOwn[0i];
let _e801 = given.uOwn[0i];
local_22 = exp2((-(_e797) * select(1.7f, 0.9f, (_e801 > 0f))));
}
let _e806 = local_22;
sfThick = _e806;
let _e809 = given.uOwn[6i];
if (_e809 < 0f) {
let _e813 = given.uOwn[6i];
let _e816 = sfThick;
sfThick = (_e816 * (1f + (0.45f * _e813)));
}
let _e818 = face;
let _e821 = side_1;
OFF = ((0.8f - (0.7f * _e818)) + (0.7f * _e821));
let _e824 = a_5;
sfMid = select(8f, 9f, _e824);
let _e826 = a_5;
sfLen = select(2.1f, 2.3f, _e826);
let _e828 = a_5;
if _e828 {
let _e830 = given.uLow;
local_23 = vec3<f32>((-0.7f - (0.06f * _e830)), 0.25f, -0.6f);
} else {
local_23 = vec3<f32>(-0.45f, 0.8f, 0.5f);
}
let _e834 = local_23;
sfL = normalize(_e834);
let _e836 = sfLen;
let _e837 = sfLen;
let _e838 = ox;
let _e839 = shy;
let _e840 = ox;
let _e841 = sfMid;
let _e843 = shy;
let _e844 = sfMid;
let _e846 = sfLen;
let _e847 = camY;
let _e850 = sfMid;
M_2 = mat4x3<f32>(vec3<f32>(_e836, 0f, 0f), vec3<f32>(0f, _e837, 0f), vec3<f32>(_e838, _e839, 1f), vec3<f32>((_e840 * _e841), ((_e843 * _e844) - (_e846 * _e847)), _e850));
let _e857 = sfL[0u];
let _e860 = sfL[1u];
let _e863 = sfL[2u];
let _e866 = sfL[1u];
Mf = mat4x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>((-(_e857) / _e860), (-(_e863) / _e866), 0f), vec3<f32>(0f, 1f, 0f), vec3<f32>(0f, 0f, 1f));
let _e874 = sfL[0u];
let _e877 = sfL[2u];
let _e880 = sfL[1u];
let _e883 = sfL[2u];
let _e886 = sfL[0u];
let _e888 = sfL[2u];
let _e892 = sfL[1u];
let _e894 = sfL[2u];
Mw = mat4x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, 1f, 0f), vec3<f32>((-(_e874) / _e877), (-(_e880) / _e883), 0f), vec3<f32>(((_e886 / _e888) * 1.95f), ((_e892 / _e894) * 1.95f), 1f));
let _e902 = camY;
let _e903 = sfMid;
ro = vec3<f32>(0f, _e902, -(_e903));
let _e907 = (*p_3)[0u];
let _e908 = ox;
let _e910 = sfLen;
let _e913 = (*p_3)[1u];
let _e914 = shy;
let _e916 = sfLen;
rd = vec3<f32>(((_e907 - _e908) / _e910), ((_e913 - _e914) / _e916), 1f);
let _e919 = camY;
let _e921 = rd[1u];
tg = (_e919 / max(-(_e921), 0.001f));
let _e926 = given.uDrone;
let _e928 = given.uDrone;
drone = (_e926 / (0.35f + _e928));
turn_2 = 1f;
let _e931 = ro;
let _e932 = rd;
let _e933 = tg;
g_2 = (_e931 + (_e932 * _e933));
let _e936 = ro;
let _e937 = rd;
let _e938 = sfMid;
q_5 = (_e936 + (_e937 * (_e938 + 1.95f)));
let _e942 = q_5;
qw = _e942;
let _e943 = lie;
if (_e943 > 0f) {
let _e946 = whole[0u];
let _e947 = ox;
let _e949 = sfLen;
let _e951 = sfMid;
qw[0u] = ((((_e946 - _e947) / _e949) * (_e951 + 1.95f)) * 0.6f);
}
let _e956 = a_5;
if _e956 {
let _e958 = given.uTime;
local_24 = (0.5f + (0.28f * sin((_e958 * 0.021f))));
} else {
let _e964 = given.uTime;
local_24 = (-0.42f + (0.16f * sin((_e964 * 0.019f))));
}
let _e969 = local_24;
let _e971 = given.uCue;
let _e974 = given.uCue;
yaw = (_e969 + ((0.56f * _e971) * (1f - _e974)));
let _e978 = cell;
if (_e978 != 0f) {
let _e980 = cell;
let _e986 = yaw;
yaw = (_e986 + (0.9f * (fract(((_e980 * 0.618f) + 0.3f)) - 0.5f)));
}
let _e988 = a_5;
if _e988 {
let _e989 = side_1;
let _e991 = face;
let _e993 = yaw;
local_25 = ((_e989 * 0.35f) - ((0.3f * _e991) * _e993));
} else {
let _e996 = side_1;
let _e998 = face;
let _e999 = yaw;
local_25 = ((-0.75f * _e996) - (_e998 * _e999));
}
let _e1002 = local_25;
let _e1003 = yaw;
yaw = (_e1003 + _e1002);
let _e1005 = yaw;
let _e1007 = yaw;
ax = vec3<f32>(cos(_e1005), 0f, sin(_e1007));
let _e1011 = ax[2u];
let _e1014 = ax[0u];
fz = vec3<f32>(-(_e1011), 0f, _e1014);
let _e1016 = a_5;
if _e1016 {
let _e1018 = given.uTime;
t1_ = (0.4f + (0.06f * sin((_e1018 * 0.047f))));
let _e1024 = given.uTime;
let _e1032 = given.uOwn[5i];
t2_ = ((-0.08f + (0.04f * sin(((_e1024 * 0.039f) + 2f)))) - (0.34f * min(_e1032, 0f)));
sfA0_ = vec3<f32>(0f, 2.25f, 0f);
let _e1036 = ax;
sfA1_ = _e1036;
let _e1037 = fz;
let _e1038 = t1_;
let _e1041 = t1_;
sfA2_ = ((_e1037 * cos(_e1038)) + (vec3<f32>(0f, 1f, 0f) * sin(_e1041)));
sfB0_ = vec3<f32>(0f, 0.58f, 0f);
let _e1045 = ax;
sfB1_ = _e1045;
let _e1046 = fz;
let _e1047 = t2_;
let _e1050 = t2_;
sfB2_ = ((_e1046 * cos(_e1047)) + (vec3<f32>(0f, 1f, 0f) * sin(_e1050)));
let _e1054 = drone;
let _e1058 = given.uTone;
let _e1062 = given.uTime;
turn_2 = (((0.75f + (1.3f * _e1054)) + (0.3f * _e1058)) + (0.05f * sin((_e1062 * 0.11f))));
let _e1069 = given.uOwn[2i];
if (_e1069 > 0f) {
let _e1071 = turn_2;
let _e1072 = drone;
let _e1076 = given.uTime;
let _e1083 = given.uOwn[2i];
turn_2 = mix(_e1071, ((2.72f + (0.12f * _e1072)) + (0.05f * sin((_e1076 * 0.11f)))), _e1083);
}
let _e1087 = given.uOwn[2i];
if (_e1087 < 0f) {
let _e1089 = turn_2;
let _e1090 = drone;
let _e1094 = given.uTime;
let _e1101 = given.uOwn[2i];
turn_2 = mix(_e1089, ((0.06f + (0.3f * _e1090)) + (0.04f * sin((_e1094 * 0.11f)))), -(_e1101));
}
post = 1f;
let _e1104 = tent;
if (_e1104 > 0f) {
let _e1106 = tent;
let _e1108 = sfA0_;
sfA0_ = (_e1108 + (vec3<f32>(0f, 0.12f, 0f) * _e1106));
let _e1110 = tent;
let _e1113 = sfA1_;
sfA1_ = (_e1113 * (1f - (0.9f * _e1110)));
let _e1115 = tent;
let _e1118 = sfA2_;
sfA2_ = (_e1118 * (1f - (0.9f * _e1115)));
let _e1120 = tent;
let _e1122 = sfB0_;
sfB0_ = (_e1122 - (vec3<f32>(0f, 0.28f, 0f) * _e1120));
let _e1124 = tent;
let _e1127 = sfB1_;
sfB1_ = (_e1127 * (1f + (0.12f * _e1124)));
let _e1129 = tent;
let _e1132 = sfB2_;
sfB2_ = (_e1132 * (1f + (0.12f * _e1129)));
let _e1134 = tent;
post = (1f + (0.12f * _e1134));
}
let _e1137 = cup;
if (_e1137 > 0f) {
let _e1139 = cup;
let _e1142 = sfB1_;
sfB1_ = (_e1142 * (1f - (0.72f * _e1139)));
let _e1144 = cup;
let _e1147 = sfB2_;
sfB2_ = (_e1147 * (1f - (0.72f * _e1144)));
let _e1149 = cup;
let _e1151 = sfB0_;
sfB0_ = (_e1151 - (vec3<f32>(0f, 0.3f, 0f) * _e1149));
let _e1153 = cup;
let _e1156 = sfA1_;
sfA1_ = (_e1156 * (1f + (0.16f * _e1153)));
let _e1158 = cup;
let _e1161 = sfA2_;
sfA2_ = (_e1161 * (1f + (0.16f * _e1158)));
let _e1163 = cup;
post = (1f + (0.16f * _e1163));
}
let _e1166 = face;
if (_e1166 > 0f) {
let _e1169 = given.uTime;
sw = (0.1f * sin((_e1169 * 0.047f)));
let _e1173 = sfA0_;
let _e1174 = face;
sfA0_ = mix(_e1173, vec3<f32>(0f, 1.36f, 0f), vec3(_e1174));
let _e1177 = sfB0_;
let _e1178 = face;
sfB0_ = mix(_e1177, vec3<f32>(0f, 1.36f, -0.62f), vec3(_e1178));
let _e1181 = face;
let _e1184 = sfA1_;
sfA1_ = (_e1184 * (1f + (0.22f * _e1181)));
let _e1186 = sfA2_;
let _e1187 = sw;
let _e1190 = fz;
let _e1191 = sw;
let _e1195 = sfA2_;
let _e1199 = face;
sfA2_ = mix(_e1186, ((((vec3<f32>(0f, 1f, 0f) * cos(_e1187)) + (_e1190 * sin(_e1191))) * length(_e1195)) * 1.22f), vec3(_e1199));
let _e1202 = face;
let _e1205 = post;
post = (_e1205 * (1f + (0.2f * _e1202)));
let _e1207 = sfB1_;
let _e1208 = sfB1_;
let _e1210 = face;
sfB1_ = mix(_e1207, (_e1208 * 0.45f), vec3(_e1210));
let _e1213 = sfB2_;
let _e1214 = sw;
let _e1218 = fz;
let _e1219 = sw;
let _e1225 = sfB2_;
let _e1228 = face;
sfB2_ = mix(_e1213, ((((vec3<f32>(0f, 1f, 0f) * cos((0.5f - _e1214))) - (_e1218 * sin((0.5f - _e1219)))) * 0.45f) * length(_e1225)), vec3(_e1228));
}
let _e1231 = side_1;
if (_e1231 > 0f) {
let _e1233 = sfA1_;
la = length(_e1233);
let _e1235 = sfB1_;
lb = length(_e1235);
let _e1237 = sfA0_;
let _e1238 = ax;
let _e1241 = side_1;
sfA0_ = mix(_e1237, (vec3<f32>(0f, 1.05f, 0f) + (_e1238 * 0.95f)), vec3(_e1241));
let _e1244 = sfB0_;
let _e1245 = ax;
let _e1248 = side_1;
sfB0_ = mix(_e1244, (vec3<f32>(0f, 1.05f, 0f) - (_e1245 * 0.95f)), vec3(_e1248));
let _e1251 = sfA1_;
let _e1252 = la;
let _e1254 = side_1;
sfA1_ = mix(_e1251, (vec3<f32>(0f, 1f, 0f) * _e1252), vec3(_e1254));
let _e1257 = sfA2_;
let _e1258 = fz;
let _e1259 = la;
let _e1261 = side_1;
sfA2_ = mix(_e1257, (_e1258 * _e1259), vec3(_e1261));
let _e1264 = sfB1_;
let _e1265 = lb;
let _e1267 = side_1;
sfB1_ = mix(_e1264, (vec3<f32>(0f, 1f, 0f) * _e1265), vec3(_e1267));
let _e1270 = sfB2_;
let _e1271 = fz;
let _e1272 = lb;
let _e1274 = side_1;
sfB2_ = mix(_e1270, (_e1271 * _e1272), vec3(_e1274));
}
let _e1277 = ax;
let _e1279 = post;
foot[0i] = ((_e1277 * -1.075f) * _e1279);
let _e1282 = ax;
let _e1284 = post;
foot[1i] = ((_e1282 * 1.075f) * _e1284);
let _e1287 = side_1;
let _e1291 = tent;
tall = ((2.42f * (1f - (0.97f * _e1287))) + (0.1f * _e1291));
let _e1295 = foot[0i];
let _e1296 = side_1;
let _e1298 = tent;
let _e1301 = tall;
head[0i] = (_e1295 + (vec3<f32>(0f, 1f, 0f) * select(2.42f, _e1301, ((_e1296 > 0f) || (_e1298 > 0f)))));
let _e1307 = foot[1i];
let _e1308 = side_1;
let _e1310 = tent;
let _e1313 = tall;
head[1i] = (_e1307 + (vec3<f32>(0f, 1f, 0f) * select(2.42f, _e1313, ((_e1308 > 0f) || (_e1310 > 0f)))));
} else {
let _e1318 = drone;
let _e1322 = given.uTone;
let _e1326 = given.uTime;
tw_1 = (((0.05f + (0.5f * _e1318)) + (0.12f * _e1322)) + (0.03f * sin((_e1326 * 0.09f))));
let _e1333 = given.uOwn[2i];
if (_e1333 > 0f) {
let _e1337 = given.uOwn[2i];
let _e1339 = tw_1;
tw_1 = (_e1339 + (0.5f * _e1337));
}
dp = vec3<f32>(-1.12f, 1f, 0f);
dq = vec3<f32>(0.86f, 1f, 0f);
x0_ = vec3<f32>(0.12f, 0.86f, 0f);
wide = vec3<f32>(0f, 0f, 0f);
let _e1343 = given.uOwn[2i];
if (_e1343 > 0f) {
let _e1345 = dp;
let _e1348 = given.uOwn[2i];
dp = mix(_e1345, vec3<f32>(-1.36f, 0.62f, 0f), vec3(_e1348));
let _e1351 = dq;
let _e1354 = given.uOwn[2i];
dq = mix(_e1351, vec3<f32>(1.2f, 0.66f, 0f), vec3(_e1354));
let _e1359 = given.uOwn[2i];
x0_[1u] = mix(0.86f, 0.6f, _e1359);
}
let _e1364 = given.uOwn[2i];
if (_e1364 < 0f) {
let _e1368 = given.uOwn[2i];
let _e1372 = x0_[0u];
x0_[0u] = (_e1372 - (0.3f * -(_e1368)));
let _e1376 = dp[0u];
let _e1379 = given.uOwn[2i];
dp[0u] = mix(_e1376, 0.42f, -(_e1379));
let _e1384 = dq[0u];
let _e1387 = given.uOwn[2i];
dq[0u] = mix(_e1384, 0.3f, -(_e1387));
let _e1393 = given.uOwn[2i];
let _e1396 = wide[0u];
wide[0u] = (_e1396 - (0.75f * _e1393));
}
let _e1399 = cup;
if (_e1399 > 0f) {
let _e1402 = dp[0u];
let _e1403 = cup;
dp[0u] = mix(_e1402, -0.12f, _e1403);
let _e1407 = dq[0u];
let _e1408 = cup;
dq[0u] = mix(_e1407, 0.2f, _e1408);
let _e1412 = wide[0u];
let _e1413 = cup;
wide[0u] = mix(_e1412, 0.95f, _e1413);
}
let _e1416 = yaw;
let _e1417 = tw_1;
param_27 = (_e1416 + _e1417);
let _e1419 = rot_f((&param_27));
let _e1420 = dp;
let _e1422 = (_e1420.xz * _e1419);
dp[0u] = _e1422.x;
dp[2u] = _e1422.y;
let _e1427 = yaw;
let _e1428 = tw_1;
param_28 = (_e1427 - _e1428);
let _e1430 = rot_f((&param_28));
let _e1431 = dq;
let _e1433 = (_e1431.xz * _e1430);
dq[0u] = _e1433.x;
dq[2u] = _e1433.y;
let _e1438 = x0_;
let _e1439 = wide;
let _e1441 = fz;
let _e1442 = OFF;
let _e1445 = dp;
foot[0i] = (((_e1438 - _e1439) - (_e1441 * _e1442)) - (_e1445 * 0.86f));
let _e1450 = foot[0i];
let _e1451 = dp;
head[0i] = (_e1450 + (_e1451 * 2.62f));
let _e1455 = x0_;
let _e1456 = wide;
let _e1458 = fz;
let _e1459 = OFF;
let _e1462 = dq;
foot[1i] = (((_e1455 + _e1456) + (_e1458 * _e1459)) - (_e1462 * 0.86f));
let _e1467 = foot[1i];
let _e1468 = dq;
head[1i] = (_e1467 + (_e1468 * 2.4f));
let _e1472 = tent;
if (_e1472 > 0f) {
let _e1475 = foot[1i];
let _e1477 = head[1i];
let _e1478 = dq;
let _e1481 = tent;
foot[1i] = mix(_e1475, (_e1477 - (_e1478 * 0.12f)), vec3(_e1481));
}
let _e1486 = foot[0i];
let _e1488 = head[0i];
sfA0_ = ((_e1486 + _e1488) * 0.5f);
let _e1492 = head[0i];
let _e1494 = foot[0i];
sfA1_ = ((_e1492 - _e1494) * 0.48f);
sfA2_ = vec3<f32>(0f, 0f, 0f);
let _e1498 = foot[1i];
let _e1500 = head[1i];
sfB0_ = ((_e1498 + _e1500) * 0.5f);
let _e1504 = head[1i];
let _e1506 = foot[1i];
sfB1_ = ((_e1504 - _e1506) * 0.48f);
sfB2_ = vec3<f32>(0f, 0f, 0f);
}
let _e1509 = camY;
let _e1511 = rd[1u];
let _e1513 = rd[1u];
slope = (_e1509 / ((_e1511 * _e1513) + 0.000001f));
let _e1518 = g_2[0u];
let _e1520 = g_2[2u];
let _e1521 = sfMid;
let _e1525 = g_2[0u];
let _e1527 = rd[0u];
let _e1530 = g_2[2u];
let _e1532 = slope;
let _e1536 = sfLen;
gr_1 = ((vec2<f32>((_e1518 * (_e1520 + _e1521)), (((_e1525 * _e1527) + _e1530) * _e1532)) * 2f) / vec2(_e1536));
let _e1540 = rd[1u];
if (_e1540 < -0.01f) {
let _e1542 = g_2;
let _e1544 = g_2;
let _e1548 = gr_1;
local_26 = ((dot(_e1542.xz, _e1544.xz) - 2.0164f) / max(length(_e1548), 0.0001f));
} else {
local_26 = 9f;
}
let _e1552 = local_26;
rim = _e1552;
let _e1553 = sfLen;
halfW = ((1.42f * _e1553) / 8.887272f);
let _e1557 = (*p_3)[0u];
let _e1558 = ox;
let _e1560 = halfW;
sx = ((_e1557 - _e1558) / _e1560);
let _e1562 = a_5;
if _e1562 {
let _e1563 = px_2;
let _e1565 = px_2;
let _e1566 = rim;
local_27 = smoothstep(-(_e1563), _e1565, -(_e1566));
} else {
local_27 = 0f;
}
let _e1569 = local_27;
tcov = _e1569;
let _e1570 = a_5;
if _e1570 {
let _e1571 = px_2;
let _e1573 = px_2;
let _e1574 = halfW;
let _e1576 = (*p_3)[0u];
let _e1577 = ox;
let _e1583 = (*p_3)[1u];
let _e1584 = shy;
let _e1585 = sfLen;
let _e1586 = camY;
let _e1588 = sfMid;
let _e1589 = sfMid;
local_28 = (smoothstep(-(_e1571), _e1573, (_e1574 - abs((_e1576 - _e1577)))) * step(_e1583, (_e1584 - ((_e1585 * _e1586) / (_e1588 - (2.0164f / _e1589))))));
} else {
local_28 = 0f;
}
let _e1596 = local_28;
scov = _e1596;
let _e1597 = q_5;
let _e1599 = Mw;
wd = (_e1597.xy - (_e1599 * vec4<f32>(0f, 1.42f, 0f, 1f)).xy);
let _e1604 = (*p_3)[0u];
let _e1605 = ox;
let _e1607 = sfLen;
let _e1609 = sfMid;
ex = (((_e1604 - _e1605) / _e1607) * _e1609);
let _e1611 = a_5;
n_3 = select(56f, 60f, _e1611);
let _e1615 = given.uOwn[0i];
if (_e1615 != 0f) {
let _e1617 = n_3;
let _e1620 = given.uOwn[0i];
let _e1623 = given.uOwn[0i];
n_3 = floor(((_e1617 * exp2((_e1620 * select(1.7f, 1.15f, (_e1623 > 0f))))) + 0.5f));
}
let _e1633 = given.uOwn[1i];
let _e1637 = given.uOwn[2i];
let _e1642 = given.uOwn[3i];
let _e1647 = given.uOwn[5i];
bent = (1.2f * step(0.001f, (((abs(_e1633) + abs(_e1637)) + abs(_e1642)) + abs(_e1647))));
let _e1652 = a_5;
let _e1653 = tcov;
let _e1656 = scov;
onWall = ((_e1652 && (_e1653 <= 0f)) && (_e1656 < 1f));
let _e1659 = a_5;
if _e1659 {
let _e1661 = (*p_3)[0u];
let _e1662 = ox;
let _e1665 = bent;
let _e1668 = (abs((_e1661 - _e1662)) < (0.28f + (0.12f * _e1665)));
phi_3754_ = _e1668;
if _e1668 {
let _e1670 = (*p_3)[1u];
let _e1671 = bent;
phi_3754_ = (_e1670 > (-0.27f - (0.2f * _e1671)));
}
let _e1676 = phi_3754_;
phi_3764_ = _e1676;
if _e1676 {
let _e1678 = (*p_3)[1u];
let _e1679 = bent;
phi_3764_ = (_e1678 < (0.4f + (0.15f * _e1679)));
}
let _e1684 = phi_3764_;
local_29 = _e1684;
} else {
let _e1685 = ex;
let _e1688 = head[0i][0u];
let _e1691 = foot[1i][0u];
let _e1695 = foot[0i][0u];
let _e1699 = (_e1685 > ((min(min(_e1688, _e1691), _e1695) * 1.25f) - 0.1f));
phi_3792_ = _e1699;
if _e1699 {
let _e1700 = ex;
let _e1703 = head[1i][0u];
let _e1706 = foot[0i][0u];
let _e1710 = foot[1i][0u];
phi_3792_ = (_e1700 < ((max(max(_e1703, _e1706), _e1710) * 1.25f) + 0.1f));
}
let _e1716 = phi_3792_;
phi_3801_ = _e1716;
if _e1716 {
let _e1718 = (*p_3)[1u];
let _e1719 = bent;
phi_3801_ = (_e1718 > (-0.42f - (0.2f * _e1719)));
}
let _e1724 = phi_3801_;
phi_3810_ = _e1724;
if _e1724 {
let _e1726 = (*p_3)[1u];
let _e1727 = bent;
phi_3810_ = (_e1726 < (0.48f + (0.3f * _e1727)));
}
let _e1732 = phi_3810_;
local_29 = _e1732;
}
let _e1733 = local_29;
near = _e1733;
let _e1734 = a_5;
if _e1734 {
let _e1735 = onWall;
phi_3827_ = _e1735;
if _e1735 {
let _e1737 = wd[0u];
let _e1739 = bent;
phi_3827_ = (abs(_e1737) < (1.9f + _e1739));
}
let _e1743 = phi_3827_;
phi_3834_ = _e1743;
if _e1743 {
let _e1745 = wd[1u];
phi_3834_ = (_e1745 > -1.65f);
}
let _e1748 = phi_3834_;
phi_3842_ = _e1748;
if _e1748 {
let _e1750 = wd[1u];
let _e1751 = bent;
phi_3842_ = (_e1750 < (1.9f + _e1751));
}
let _e1755 = phi_3842_;
phi_3853_ = _e1755;
if _e1755 {
let _e1757 = wd[0u];
let _e1759 = wd[1u];
let _e1761 = bent;
phi_3853_ = ((_e1757 + _e1759) < (1.8f + _e1761));
}
let _e1765 = phi_3853_;
phi_3865_ = _e1765;
if _e1765 {
let _e1767 = wd[0u];
let _e1769 = wd[1u];
let _e1771 = bent;
phi_3865_ = ((_e1767 + _e1769) > (-2.6f - _e1771));
}
let _e1775 = phi_3865_;
local_30 = _e1775;
} else {
let _e1777 = rd[1u];
let _e1778 = (_e1777 < -0.02f);
phi_3877_ = _e1778;
if _e1778 {
let _e1780 = g_2[0u];
phi_3877_ = (_e1780 > -1.8f);
}
let _e1783 = phi_3877_;
phi_3884_ = _e1783;
if _e1783 {
let _e1785 = g_2[0u];
phi_3884_ = (_e1785 < 3.2f);
}
let _e1788 = phi_3884_;
phi_3890_ = _e1788;
if _e1788 {
let _e1790 = g_2[2u];
phi_3890_ = (_e1790 < 1.2f);
}
let _e1793 = phi_3890_;
phi_3897_ = _e1793;
if _e1793 {
let _e1795 = g_2[2u];
phi_3897_ = (_e1795 > -6f);
}
let _e1798 = phi_3897_;
local_30 = _e1798;
}
let _e1799 = local_30;
dim = _e1799;
let _e1800 = dark;
let _e1801 = (_e1800 > 0.99f);
phi_3909_ = _e1801;
if !(_e1801) {
let _e1803 = a_5;
let _e1804 = air;
phi_3909_ = (_e1803 && (_e1804 > 0.99f));
}
let _e1808 = phi_3909_;
if _e1808 {
dim = false;
}
let _e1810 = whole[0u];
let _e1812 = (*p_3)[0u];
let _e1814 = sfLen;
let _e1817 = rd[0u];
let _e1821 = given.uLow;
let _e1825 = rd[1u];
fd = (vec2<f32>((((((_e1810 - _e1812) / _e1814) + _e1817) + 0.18f) - (0.06f * _e1821)), (_e1825 - 0.1f)) * vec2<f32>(2.8f, 3.4f));
let _e1829 = fd;
let _e1830 = fd;
let _e1835 = given.uLevel;
let _e1839 = given.uMic;
fog = mix(vec3<f32>(0.31f, 0.335f, 0.35f), vec3<f32>(0.86f, 0.855f, 0.83f), vec3((exp(-(dot(_e1829, _e1830))) * ((0.86f + (0.12f * _e1835)) + (0.06f * _e1839)))));
let _e1845 = dark;
if (_e1845 > 0f) {
let _e1847 = fog;
let _e1850 = given.uKind[0i];
let _e1854 = given.uKind[0i];
let _e1856 = fd;
let _e1857 = fd;
let _e1864 = given.uLevel;
let _e1868 = dark;
fog = mix(_e1847, (vec3<f32>(0.0035f, 0.004f, 0.006f) + ((((_e1850 * 0.035f) * _e1854) * exp((-(dot(_e1856, _e1857)) * 0.7f))) * (0.6f + _e1864))), vec3(_e1868));
}
low_1 = vec3<f32>(0f, 0f, 0f);
let _e1871 = air;
if (_e1871 > 0f) {
let _e1875 = given.uKind[1i];
let _e1878 = given.uKind[1i];
let _e1883 = given.uLevel;
low_1 = (mix(vec3<f32>(0.86f, 0.8f, 0.72f), (_e1875 * _e1878), vec3(0.65f)) * (0.85f + (0.2f * _e1883)));
let _e1889 = given.uKind[0i];
let _e1892 = given.uKind[0i];
high = mix(vec3<f32>(0.3f, 0.36f, 0.45f), (_e1889 * _e1892), vec3(0.65f));
let _e1896 = fog;
let _e1897 = low_1;
let _e1898 = high;
let _e1900 = whole[1u];
let _e1901 = shy;
let _e1908 = air;
fog = mix(_e1896, mix(_e1897, _e1898, vec3(smoothstep(0f, 0.5f, (((_e1900 - _e1901) * 0.9f) + 0.04f)))), vec3(_e1908));
}
let _e1911 = a_5;
if _e1911 {
local_31 = vec4<f32>(0f, 0f, 0f, 0f);
} else {
let _e1912 = fog;
let _e1914 = given.uSpace;
local_31 = vec4<f32>(_e1912.x, _e1912.y, _e1912.z, (0.06f + (0.07f * _e1914)));
}
let _e1921 = local_31;
sfHaze = _e1921;
sfS1_ = vec4<f32>(0f, 0f, 0f, 0f);
sfS0_ = vec4<f32>(0f, 0f, 0f, 0f);
sfT = vec2<f32>(1f, 1f);
sfShade = 0f;
onGround = 0f;
let _e1922 = a_5;
let _e1923 = air;
let _e1925 = (_e1922 && (_e1923 > 0f));
phi_4061_ = _e1925;
if _e1925 {
let _e1927 = rd[1u];
phi_4061_ = (_e1927 < -0.01f);
}
let _e1930 = phi_4061_;
open = _e1930;
let _e1931 = open;
if _e1931 {
let _e1933 = g_2[0u];
let _e1934 = (_e1933 > -1.8f);
phi_4073_ = _e1934;
if _e1934 {
let _e1936 = g_2[0u];
phi_4073_ = (_e1936 < 8f);
}
let _e1939 = phi_4073_;
phi_4079_ = _e1939;
if _e1939 {
let _e1941 = g_2[2u];
phi_4079_ = (_e1941 > -2f);
}
let _e1944 = phi_4079_;
phi_4085_ = _e1944;
if _e1944 {
let _e1946 = g_2[2u];
phi_4085_ = (_e1946 < 8f);
}
let _e1949 = phi_4085_;
if _e1949 {
let _e1950 = px_2;
let _e1951 = tg;
let _e1953 = g_2;
param_29 = _e1953.xz;
let _e1955 = Mf;
param_30 = _e1955;
param_31 = (_e1950 * _e1951);
let _e1956 = turn_2;
param_32 = _e1956;
let _e1957 = n_3;
param_33 = _e1957;
param_34 = true;
param_35 = true;
sfSheets_f((&param_29), (&param_30), (&param_31), (&param_32), (&param_33), (&param_34), (&param_35));
}
let _e1958 = sfShade;
onGround = (1f - exp((-1.3f * _e1958)));
sfShade = 0f;
}
let _e1962 = dim;
sh = _e1962;
let _e1963 = dim;
let _e1964 = near;
more = (_e1963 || _e1964);
loop {
let _e1966 = sh;
if !(_e1966) {
let _e1968 = (*p_3);
local_32 = _e1968;
} else {
let _e1969 = a_5;
if _e1969 {
let _e1970 = q_5;
local_33 = _e1970.xy;
} else {
let _e1972 = g_2;
local_33 = _e1972.xz;
}
let _e1974 = local_33;
local_32 = _e1974;
}
let _e1975 = sh;
if !(_e1975) {
let _e1977 = M_2;
local_34 = _e1977;
} else {
let _e1978 = a_5;
if _e1978 {
let _e1979 = Mw;
local_35 = _e1979;
} else {
let _e1980 = Mf;
local_35 = _e1980;
}
let _e1981 = local_35;
local_34 = _e1981;
}
let _e1982 = sh;
if !(_e1982) {
let _e1984 = px_2;
local_36 = _e1984;
} else {
let _e1985 = a_5;
if _e1985 {
let _e1986 = px_2;
local_37 = (_e1986 * 4f);
} else {
let _e1988 = px_2;
let _e1989 = tg;
local_37 = (_e1988 * _e1989);
}
let _e1991 = local_37;
local_36 = _e1991;
}
let _e1992 = local_32;
param_36 = _e1992;
let _e1993 = local_34;
param_37 = _e1993;
let _e1994 = local_36;
param_38 = _e1994;
let _e1995 = turn_2;
param_39 = _e1995;
let _e1996 = n_3;
param_40 = _e1996;
let _e1997 = sh;
param_41 = _e1997;
let _e1998 = more;
param_42 = _e1998;
sfSheets_f((&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42));
let _e1999 = sh;
let _e2000 = near;
more = (_e1999 && _e2000);
sh = false;
continue;
continuing {
let _e2002 = more;
break if !(_e2002);
}
}
let _e2004 = fog;
col_2 = _e2004;
let _e2005 = a_5;
if _e2005 {
ps = 0f;
k_5 = 0i;
loop {
let _e2006 = tcov;
if (_e2006 > 0f) {
let _e2008 = k_5;
local_38 = (_e2008 == 1i);
} else {
let _e2010 = dim;
local_38 = _e2010;
}
let _e2011 = local_38;
if _e2011 {
let _e2012 = tcov;
if (_e2012 > 0f) {
let _e2014 = g_2;
local_39 = _e2014.xz;
} else {
let _e2016 = q_5;
local_39 = _e2016.xy;
}
let _e2018 = tcov;
if (_e2018 > 0f) {
let _e2020 = Mf;
local_40 = _e2020;
} else {
let _e2021 = Mw;
local_40 = _e2021;
}
let _e2022 = k_5;
let _e2024 = sfA0_;
let _e2025 = sfB0_;
let _e2028 = k_5;
let _e2030 = sfA1_;
let _e2031 = sfB1_;
let _e2034 = k_5;
let _e2036 = sfA2_;
let _e2037 = sfB2_;
let _e2040 = local_39;
param_43 = _e2040;
let _e2041 = local_40;
param_44 = _e2041;
param_45 = select(_e2025, _e2024, vec3((_e2022 == 0i)));
param_46 = select(_e2031, _e2030, vec3((_e2028 == 0i)));
param_47 = select(_e2037, _e2036, vec3((_e2034 == 0i)));
let _e2042 = sfHoop_f((&param_43), (&param_44), (&param_45), (&param_46), (&param_47));
h_4 = _e2042;
let _e2044 = h_4[0u];
let _e2049 = sfShade;
sfShade = (_e2049 + (1.1f * (1f - smoothstep(0.015f, 0.085f, abs(_e2044)))));
}
let _e2051 = Mw;
let _e2052 = k_5;
let _e2054 = foot[_e2052];
pc_1 = (_e2051 * vec4<f32>(_e2054.x, _e2054.y, _e2054.z, 1f)).xy;
let _e2061 = g_2;
let _e2063 = k_5;
let _e2065 = foot[_e2063];
d_4 = (_e2061.xz - _e2065.xz);
let _e2068 = sfL;
ld = -(normalize(_e2068.xz));
let _e2072 = ps;
let _e2074 = q_5[0u];
let _e2076 = pc_1[0u];
let _e2082 = q_5[1u];
let _e2084 = pc_1[1u];
let _e2086 = side_1;
let _e2088 = tent;
if ((_e2086 > 0f) || (_e2088 > 0f)) {
let _e2091 = k_5;
let _e2094 = head[_e2091][1u];
local_41 = _e2094;
} else {
local_41 = 2.42f;
}
let _e2095 = local_41;
ps = max(_e2072, (((1f - smoothstep(0.01f, 0.07f, abs((_e2074 - _e2076)))) * (1f - smoothstep(-0.05f, 0.05f, ((_e2082 - _e2084) - _e2095)))) * 0.8f));
let _e2102 = d_4;
let _e2103 = ld;
al = dot(_e2102, _e2103);
let _e2106 = d_4[0u];
let _e2108 = ld[1u];
let _e2111 = d_4[1u];
let _e2113 = ld[0u];
ac = abs(((_e2106 * _e2108) - (_e2111 * _e2113)));
let _e2117 = tcov;
if (_e2117 > 0f) {
let _e2119 = al;
let _e2123 = ac;
let _e2126 = al;
let _e2130 = d_4;
let _e2131 = d_4;
let _e2138 = sfShade;
sfShade = (_e2138 + ((((1f - smoothstep(0.015f, (0.05f + (0.012f * max(_e2119, 0f))), _e2123)) * smoothstep(-0.02f, 0.02f, _e2126)) * 2f) + (1.2f * exp((-(dot(_e2130, _e2131)) * 90f)))));
}
continue;
continuing {
let _e2140 = k_5;
let _e2141 = (_e2140 + 1i);
k_5 = _e2141;
break if !((_e2141 < 2i));
}
}
let _e2144 = ps;
let _e2146 = wd[0u];
let _e2152 = wd[1u];
ps = max(_e2144, ((1f - smoothstep(-0.12f, 0.12f, (abs(_e2146) - 1.42f))) * (1f - smoothstep(-0.12f, 0.12f, (_e2152 + 1.42f)))));
let _e2159 = qw[0u];
let _e2162 = given.uLow;
let _e2166 = q_5[1u];
wq = (vec2<f32>(((_e2159 + 3.3f) - (0.7f * _e2162)), (_e2166 - 2.2f)) * vec2<f32>(0.25f, 0.24f));
let _e2170 = wq;
let _e2171 = wq;
let _e2178 = given.uLevel;
let _e2182 = given.uMic;
col_2 = (mix(vec3<f32>(0.15f, 0.162f, 0.17f), vec3<f32>(0.45f, 0.45f, 0.43f), vec3(exp(-(dot(_e2170, _e2171))))) * ((0.98f + (0.1f * _e2178)) + (0.1f * _e2182)));
let _e2186 = q_5;
param_48 = (_e2186.xy * 3f);
let _e2189 = noise_f((&param_48));
let _e2192 = col_2;
col_2 = (_e2192 * (0.97f + (0.06f * _e2189)));
let _e2194 = lie;
if (_e2194 > 0f) {
let _e2196 = apart;
let _e2197 = sfShade;
sfShade = (_e2197 * _e2196);
let _e2199 = apart;
let _e2200 = ps;
ps = (_e2200 * _e2199);
}
let _e2202 = dark;
if (_e2202 > 0f) {
let _e2204 = col_2;
let _e2205 = fog;
let _e2206 = col_2;
let _e2211 = dark;
col_2 = mix(_e2204, (_e2205 * (vec3(0.4f) + (_e2206 * 2f))), vec3(_e2211));
}
let _e2214 = onWall;
if _e2214 {
let _e2215 = sfShade;
let _e2220 = ps;
let _e2223 = ps;
let _e2229 = col_2;
col_2 = (_e2229 * (vec3(1f) - (vec3<f32>(1f, 0.96f, 0.92f) * (((0.5f * (1f - exp((-1.5f * _e2215)))) * (1f - _e2220)) + (0.52f * _e2223)))));
}
let _e2231 = air;
if (_e2231 > 0f) {
let _e2233 = fog;
out = _e2233;
let _e2234 = open;
if _e2234 {
let _e2236 = g_2[0u];
let _e2238 = whole[0u];
let _e2240 = (*p_3)[0u];
let _e2242 = tg;
let _e2244 = sfLen;
let _e2248 = g_2[2u];
gd = vec2<f32>((_e2236 + (((_e2238 - _e2240) * _e2242) / _e2244)), _e2248);
let _e2250 = sfL;
ld_1 = -(normalize(_e2250.xz));
let _e2254 = gd;
param_49 = (_e2254 * vec2<f32>(1.3f, 2.4f));
let _e2256 = noise_f((&param_49));
nz = _e2256;
let _e2258 = gd[1u];
let _e2260 = gd;
param_50 = (_e2260 * 0.9f);
let _e2262 = noise_f((&param_50));
rp = (0.5f + (0.5f * sin(((_e2258 * 9f) + (2.5f * _e2262)))));
let _e2270 = given.uKind[2i];
let _e2273 = given.uKind[2i];
let _e2277 = nz;
let _e2280 = rp;
let _e2282 = tg;
let _e2289 = gd;
param_51 = (_e2289 * 40f);
let _e2291 = noise_f((&param_51));
gr2_ = ((mix(vec3<f32>(0.5f, 0.46f, 0.4f), (_e2270 * _e2273), vec3(0.4f)) * ((0.82f + (0.2f * _e2277)) + ((0.09f * _e2280) * exp((-(_e2282) * 0.06f))))) + vec3((0.04f * _e2291)));
k_6 = 0i;
loop {
let _e2295 = g_2;
let _e2297 = k_6;
let _e2299 = foot[_e2297];
d_5 = (_e2295.xz - _e2299.xz);
let _e2302 = d_5;
let _e2303 = ld_1;
al_1 = dot(_e2302, _e2303);
let _e2306 = d_5[0u];
let _e2308 = ld_1[1u];
let _e2311 = d_5[1u];
let _e2313 = ld_1[0u];
ac_1 = abs(((_e2306 * _e2308) - (_e2311 * _e2313)));
let _e2317 = onGround;
let _e2318 = al_1;
let _e2322 = ac_1;
let _e2326 = al_1;
let _e2329 = k_6;
let _e2332 = head[_e2329][1u];
let _e2333 = k_6;
let _e2336 = foot[_e2333][1u];
let _e2339 = al_1;
onGround = max(_e2317, (((0.75f * (1f - smoothstep(0.015f, (0.06f + (0.02f * max(_e2318, 0f))), _e2322))) * smoothstep(-0.02f, 0.02f, _e2326)) * smoothstep(0f, 0.5f, (((_e2332 - _e2336) * 3.9f) - _e2339))));
let _e2344 = k_6;
let _e2346 = sfA0_;
let _e2347 = sfB0_;
let _e2350 = k_6;
let _e2352 = sfA1_;
let _e2353 = sfB1_;
let _e2356 = k_6;
let _e2358 = sfA2_;
let _e2359 = sfB2_;
let _e2362 = g_2;
param_52 = _e2362.xz;
let _e2364 = Mf;
param_53 = _e2364;
param_54 = select(_e2347, _e2346, vec3((_e2344 == 0i)));
param_55 = select(_e2353, _e2352, vec3((_e2350 == 0i)));
param_56 = select(_e2359, _e2358, vec3((_e2356 == 0i)));
let _e2365 = sfHoop_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
h_5 = _e2365;
let _e2366 = onGround;
let _e2368 = h_5[0u];
onGround = max(_e2366, (0.6f * (1f - smoothstep(0.015f, 0.1f, abs(_e2368)))));
continue;
continuing {
let _e2374 = k_6;
let _e2375 = (_e2374 + 1i);
k_6 = _e2375;
break if !((_e2375 < 2i));
}
}
let _e2378 = onGround;
let _e2380 = apart;
let _e2385 = gr2_;
gr2_ = (_e2385 * (vec3(1f) - (vec3<f32>(1f, 0.93f, 0.84f) * ((0.62f * _e2378) * _e2380))));
let _e2387 = fog;
let _e2388 = gr2_;
let _e2389 = tg;
out = mix(_e2387, _e2388, vec3(exp((-(max((_e2389 - 8f), 0f)) * 0.055f))));
}
let _e2397 = col_2;
let _e2398 = out;
let _e2399 = air;
col_2 = mix(_e2397, _e2398, vec3(_e2399));
let _e2402 = air;
let _e2404 = tcov;
tcov = (_e2404 * (1f - _e2402));
let _e2406 = air;
let _e2408 = scov;
scov = (_e2408 * (1f - _e2406));
}
let _e2410 = sx;
let _e2412 = sx;
let _e2413 = sx;
N_1 = vec3<f32>(clamp(_e2410, -1f, 1f), 0f, -(sqrt(max((1f - (_e2412 * _e2413)), 0f))));
let _e2420 = col_2;
let _e2421 = sx;
let _e2424 = (*p_3)[1u];
param_57 = vec2<f32>((_e2421 * 45f), (_e2424 * 150f));
let _e2427 = noise_f((&param_57));
let _e2431 = N_1;
let _e2432 = sfL;
let _e2437 = sx;
let _e2442 = dark;
let _e2446 = scov;
col_2 = mix(_e2420, (((vec3<f32>(0.62f, 0.595f, 0.55f) * (0.96f + (0.07f * _e2427))) * (((clamp(dot(_e2431, _e2432), 0f, 1f) * 1.05f) + 0.16f) + (0.1f * clamp(_e2437, 0f, 1f)))) * (1f - (0.9f * _e2442))), vec3(_e2446));
let _e2450 = g_2[0u];
let _e2453 = g_2;
param_58 = (_e2453.xz * vec2<f32>(9f, 30f));
let _e2456 = noise_f((&param_58));
let _e2460 = sfShade;
let _e2467 = px_2;
let _e2469 = px_2;
let _e2471 = rim;
t_5 = (((vec3<f32>(0.74f, 0.715f, 0.67f) * ((0.83f - (0.1f * _e2450)) + (0.05f * _e2456))) * (1f - (0.5f * (1f - exp((-1.3f * _e2460)))))) + vec3((0.1f * smoothstep((-5f * _e2467), -(_e2469), _e2471))));
let _e2476 = dark;
if (_e2476 > 0f) {
let _e2478 = dark;
let _e2481 = t_5;
t_5 = (_e2481 * (1f - (0.9f * _e2478)));
}
let _e2483 = col_2;
let _e2484 = t_5;
let _e2485 = tcov;
col_2 = mix(_e2483, _e2484, vec3(_e2485));
}
let _e2488 = a_5;
let _e2489 = !(_e2488);
phi_4791_ = _e2489;
if _e2489 {
let _e2491 = rd[1u];
phi_4791_ = (_e2491 < -0.02f);
}
let _e2494 = phi_4791_;
if _e2494 {
k_7 = 0i;
loop {
let _e2495 = k_7;
let _e2497 = foot[_e2495];
f_2 = _e2497.xz;
let _e2499 = Mf;
let _e2500 = k_7;
let _e2502 = head[_e2500];
let _e2509 = f_2;
ab_3 = ((_e2499 * vec4<f32>(_e2502.x, _e2502.y, _e2502.z, 1f)).xy - _e2509);
let _e2511 = g_2;
let _e2513 = f_2;
d_6 = (_e2511.xz - _e2513);
let _e2515 = d_6;
let _e2516 = ab_3;
let _e2518 = ab_3;
let _e2519 = ab_3;
s_6 = clamp((dot(_e2515, _e2516) / max(dot(_e2518, _e2519), 0.0001f)), 0f, 1f);
let _e2524 = s_6;
let _e2527 = d_6;
let _e2528 = ab_3;
let _e2529 = s_6;
let _e2536 = sfShade;
sfShade = (_e2536 + (1.6f * (1f - smoothstep(0.02f, (0.05f + (0.08f * _e2524)), length((_e2527 - (_e2528 * _e2529)))))));
continue;
continuing {
let _e2538 = k_7;
let _e2539 = (_e2538 + 1i);
k_7 = _e2539;
break if !((_e2539 < 2i));
}
}
let _e2542 = sfShade;
fl = (vec3<f32>(0.62f, 0.625f, 0.62f) * (vec3(1f) - (vec3<f32>(0.5f, 0.48f, 0.46f) * (1f - exp((-1.4f * _e2542))))));
let _e2550 = lie;
if (_e2550 > 0f) {
let _e2552 = fl;
let _e2553 = apart;
fl = mix(_e2552, vec3<f32>(0.62f, 0.625f, 0.62f), vec3((1f - _e2553)));
}
let _e2557 = dark;
if (_e2557 > 0f) {
let _e2559 = dark;
let _e2562 = fl;
fl = (_e2562 * (1f - (0.93f * _e2559)));
}
let _e2564 = air;
if (_e2564 > 0f) {
let _e2567 = g_2[0u];
let _e2569 = whole[0u];
let _e2571 = (*p_3)[0u];
let _e2573 = tg;
let _e2575 = sfLen;
let _e2579 = g_2[2u];
gd_1 = vec2<f32>((_e2567 + (((_e2569 - _e2571) * _e2573) / _e2575)), _e2579);
let _e2581 = fl;
let _e2582 = fl;
let _e2585 = given.uKind[2i];
let _e2588 = given.uKind[2i];
let _e2594 = gd_1;
param_59 = (_e2594 * vec2<f32>(1.3f, 2.6f));
let _e2596 = noise_f((&param_59));
let _e2599 = gd_1;
param_60 = (_e2599 * 30f);
let _e2601 = noise_f((&param_60));
let _e2605 = air;
fl = mix(_e2581, ((_e2582 * mix(vec3<f32>(0.85f, 0.78f, 0.68f), ((_e2585 * _e2588) * 1.5f), vec3(0.4f))) * ((0.82f + (0.25f * _e2596)) + (0.1f * _e2601))), vec3(_e2605));
}
let _e2608 = fog;
let _e2609 = fl;
let _e2610 = tg;
let _e2614 = air;
col_2 = mix(_e2608, _e2609, vec3(exp((-(max((_e2610 - 6.5f), 0f)) * (0.16f - (0.1f * _e2614))))));
}
bar[1i] = vec4<f32>(0f, 0f, 0f, 0f);
bar[0i] = vec4<f32>(0f, 0f, 0f, 0f);
ring_1[1i] = vec4<f32>(0f, 0f, 0f, 0f);
ring_1[0i] = vec4<f32>(0f, 0f, 0f, 0f);
k_8 = 0i;
loop {
let _e2625 = a_5;
let _e2626 = near;
if (_e2625 && _e2626) {
let _e2628 = k_8;
let _e2630 = sfA0_;
let _e2631 = sfB0_;
c_12 = select(_e2631, _e2630, vec3((_e2628 == 0i)));
let _e2634 = k_8;
let _e2636 = sfA1_;
let _e2637 = sfB1_;
u_4 = select(_e2637, _e2636, vec3((_e2634 == 0i)));
let _e2640 = k_8;
let _e2642 = sfA2_;
let _e2643 = sfB2_;
v_3 = select(_e2643, _e2642, vec3((_e2640 == 0i)));
let _e2646 = (*p_3);
param_61 = _e2646;
let _e2647 = M_2;
param_62 = _e2647;
let _e2648 = c_12;
param_63 = _e2648;
let _e2649 = u_4;
param_64 = _e2649;
let _e2650 = v_3;
param_65 = _e2650;
let _e2651 = sfHoop_f((&param_61), (&param_62), (&param_63), (&param_64), (&param_65));
h_6 = _e2651;
let _e2653 = c_12[2u];
let _e2655 = u_4[2u];
let _e2657 = h_6[3u];
let _e2662 = v_3[2u];
let _e2664 = h_6[3u];
let _e2668 = sfMid;
w_3 = (((_e2653 + (_e2655 * cos(_e2657))) + (_e2662 * sin(_e2664))) + _e2668);
let _e2670 = sfLen;
let _e2672 = w_3;
r_3 = ((0.036f * _e2670) / _e2672);
let _e2674 = px_2;
let _e2677 = px_2;
let _e2679 = r_3;
let _e2681 = h_6[0u];
cov_1 = smoothstep((-(_e2674) * 0.8f), (_e2677 * 0.8f), (_e2679 - abs(_e2681)));
let _e2685 = cov_1;
if (_e2685 > 0f) {
let _e2688 = h_6[0u];
let _e2689 = r_3;
x = clamp((_e2688 / _e2689), -1f, 1f);
let _e2693 = h_6[3u];
let _e2694 = n_3;
f_3 = (fract((((_e2693 * _e2694) / 6.2831855f) + 0.5f)) - 0.5f);
let _e2701 = h_6[3u];
lp_1 = fract((_e2701 / 6.2831855f));
let _e2704 = h_6;
let _e2706 = x;
let _e2707 = (_e2704.yz * _e2706);
let _e2708 = x;
let _e2709 = x;
param_66 = vec3<f32>(_e2707.x, _e2707.y, -(sqrt((1f - (_e2708 * _e2709)))));
let _e2717 = sfMetal_f((&param_66));
m_1 = _e2717;
let _e2718 = f_3;
let _e2719 = x;
let _e2727 = m_1;
m_1 = (_e2727 * (1f - (0.7f * (1f - smoothstep(0.07f, 0.17f, length(vec2<f32>(_e2718, (_e2719 * 0.35f))))))));
let _e2729 = k_8;
if (_e2729 == 0i) {
let _e2731 = lp_1;
param_67 = vec2<f32>(_e2731, 0.3f);
let _e2733 = piece_f((&param_67));
let _e2735 = lp_1;
param_68 = vec2<f32>(_e2735, 0.65f);
let _e2737 = piece_f((&param_68));
local_42 = ((_e2733 * 0.5f) + (_e2737 * 0.5f));
} else {
local_42 = vec4<f32>(0f, 0f, 0f, 0f);
}
let _e2740 = local_42;
pc_2 = _e2740;
let _e2741 = pc_2;
let _e2744 = pc_2[3u];
param_69 = (_e2741.xyz / vec3(max(_e2744, 0.03f)));
let _e2748 = sfDye_f((&param_69));
let _e2750 = h_6[1u];
let _e2752 = x;
let _e2756 = h_6[2u];
let _e2758 = x;
let _e2766 = h_6[3u];
silk = ((_e2748 * (0.6f + (1.4f * clamp(((0.5f - ((0.7f * _e2750) * _e2752)) + ((0.3f * _e2756) * _e2758)), 0f, 1f)))) * (0.85f + (0.15f * sin((_e2766 * 150f)))));
let _e2772 = m_1;
let _e2773 = silk;
let _e2775 = pc_2[3u];
m_1 = mix(_e2772, _e2773, vec3((smoothstep(0.3f, 0.5f, _e2775) * 0.9f)));
let _e2780 = lp_1;
let _e2782 = given.uLoop;
b_3 = (abs((fract(((_e2780 - _e2782) + 0.5f)) - 0.5f)) * 6.2831855f);
let _e2790 = h_6[3u];
let _e2793 = given.uTime;
s_7 = sin(((_e2790 * 0.5f) - (_e2793 * 0.2f)));
let _e2797 = dark;
if (_e2797 > 0f) {
let _e2799 = dark;
let _e2802 = m_1;
m_1 = (_e2802 * (1f - (0.55f * _e2799)));
}
let _e2806 = given.uOwn[6i];
if (_e2806 < 0f) {
let _e2808 = m_1;
let _e2810 = h_6[1u];
let _e2812 = x;
let _e2816 = h_6[2u];
let _e2818 = x;
let _e2827 = given.uOwn[6i];
m_1 = mix(_e2808, (vec3<f32>(0.05f, 0.036f, 0.025f) * (0.4f + (1.6f * clamp(((0.5f - ((0.7f * _e2810) * _e2812)) + ((0.3f * _e2816) * _e2818)), 0f, 1f)))), vec3(-(_e2827)));
}
let _e2831 = k_8;
if (_e2831 == 0i) {
let _e2833 = b_3;
let _e2835 = b_3;
local_43 = (exp(((-(_e2833) * _e2835) * 70f)) * 0.9f);
} else {
local_43 = 0f;
}
let _e2840 = local_43;
let _e2843 = given.uCue;
let _e2846 = s_7;
let _e2848 = s_7;
let _e2854 = m_1;
m_1 = (_e2854 + ((vec3<f32>(1f, 0.9f, 0.7f) * _e2840) + (((vec3<f32>(1f, 0.8f, 0.5f) * _e2843) * 0.6f) * exp(((-(_e2846) * _e2848) * 7f)))));
let _e2856 = w_3;
let _e2857 = sfMid;
let _e2859 = select(0i, 1i, (_e2856 < _e2857));
let _e2860 = m_1;
let _e2865 = cov_1;
let _e2867 = w_3;
let _e2868 = sfMid;
let _e2873 = ring_1[select(0i, 1i, (_e2867 < _e2868))][3u];
let _e2877 = ring_1[_e2859];
ring_1[_e2859] = (_e2877 + ((vec4<f32>(_e2860.x, _e2860.y, _e2860.z, 1f) * _e2865) * (1f - _e2873)));
}
}
continue;
continuing {
let _e2880 = k_8;
let _e2881 = (_e2880 + 1i);
k_8 = _e2881;
break if !((_e2881 < 2i));
}
}
k_8 = 0i;
loop {
let _e2884 = M_2;
let _e2885 = k_8;
let _e2887 = head[_e2885];
let _e2888 = (_e2887 + vec3<f32>(0f, 0.03f, 0f));
hd_1 = (_e2884 * vec4<f32>(_e2888.x, _e2888.y, _e2888.z, 1f));
let _e2894 = M_2;
let _e2895 = k_8;
let _e2897 = foot[_e2895];
let _e2903 = M_2;
let _e2904 = k_8;
let _e2906 = head[_e2904];
let _e2912 = a_5;
let _e2914 = (*p_3);
param_70 = _e2914;
param_71 = (_e2894 * vec4<f32>(_e2897.x, _e2897.y, _e2897.z, 1f));
param_72 = (_e2903 * vec4<f32>(_e2906.x, _e2906.y, _e2906.z, 1f));
param_73 = select(0.038f, 0.03f, _e2912);
let _e2915 = px_2;
param_74 = _e2915;
let _e2916 = sfRod_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e2917 = param_75;
side_2 = _e2917;
r_4 = _e2916;
let _e2918 = (*p_3);
let _e2919 = hd_1;
let _e2922 = hd_1[2u];
let _e2927 = hd_1[2u];
let _e2929 = sfLen;
kd = (((_e2918 - (_e2919.xy / vec2(_e2922))) * _e2927) / vec2((0.062f * _e2929)));
let _e2933 = kd;
kl = length(_e2933);
let _e2935 = a_5;
if _e2935 {
let _e2936 = px_2;
let _e2938 = px_2;
let _e2939 = kl;
let _e2942 = sfLen;
let _e2945 = hd_1[2u];
local_44 = smoothstep(-(_e2936), _e2938, ((((1f - _e2939) * 0.062f) * _e2942) / _e2945));
} else {
local_44 = 0f;
}
let _e2948 = local_44;
kc_1 = _e2948;
let _e2950 = r_4[1u];
let _e2951 = kc_1;
if ((_e2950 + _e2951) > 0f) {
let _e2954 = kc_1;
if (_e2954 > 0.5f) {
let _e2956 = kd;
let _e2957 = kl;
let _e2958 = kl;
local_45 = vec3<f32>(_e2956.x, _e2956.y, -(sqrt(max((1f - (_e2957 * _e2958)), 0f))));
} else {
let _e2967 = side_2;
let _e2969 = r_4[0u];
let _e2970 = (_e2967 * _e2969);
let _e2972 = r_4[0u];
let _e2974 = r_4[0u];
local_45 = vec3<f32>(_e2970.x, _e2970.y, -(sqrt((1f - (_e2972 * _e2974)))));
}
let _e2982 = local_45;
N_2 = _e2982;
let _e2983 = N_2;
param_76 = _e2983;
let _e2984 = sfMetal_f((&param_76));
c_13 = _e2984;
let _e2985 = dark;
if (_e2985 > 0f) {
let _e2987 = dark;
let _e2990 = c_13;
c_13 = (_e2990 * (1f - (0.55f * _e2987)));
}
let _e2992 = a_5;
phi_5406_ = _e2992;
if _e2992 {
let _e2995 = given.uOwn[6i];
phi_5406_ = (_e2995 < 0f);
}
let _e2998 = phi_5406_;
if _e2998 {
let _e2999 = c_13;
let _e3000 = N_2;
let _e3001 = sfL;
let _e3009 = given.uOwn[6i];
c_13 = mix(_e2999, (vec3<f32>(0.05f, 0.036f, 0.025f) * (0.35f + (2f * clamp(dot(_e3000, _e3001), 0f, 1f)))), vec3(-(_e3009)));
}
let _e3013 = a_5;
if !(_e3013) {
let _e3015 = N_2;
edge = clamp(dot(_e3015, vec3<f32>(-0.62f, 0.78f, -0.1f)), 0f, 1f);
let _e3019 = r_4[2u];
tick = abs((fract(((((_e3019 - 0.02f) / 0.96f) * 55f) + 0.5f)) - 0.5f));
let _e3028 = r_4[2u];
let _e3030 = given.uCue;
cue_1 = ((_e3028 - (1.2f * (1f - _e3030))) + 0.1f);
let _e3036 = given.uLoop;
at = (0.5f - (0.5f * cos((6.2831855f * _e3036))));
let _e3042 = r_4[2u];
let _e3044 = given.uLoop;
at2_ = (_e3042 - _e3044);
let _e3046 = edge;
let _e3048 = edge;
let _e3050 = edge;
let _e3054 = edge;
let _e3057 = tick;
let _e3061 = r_4[2u];
let _e3065 = r_4[2u];
w_4 = mix((vec3<f32>(0.034f, 0.032f, 0.031f) + vec3((((0.5f * _e3046) * _e3048) * _e3050))), (vec3<f32>(0.42f, 0.39f, 0.34f) * (0.35f + _e3054)), vec3(((((1f - smoothstep(0.05f, 0.2f, _e3057)) * step(0.015f, _e3061)) * step(_e3065, 0.985f)) * 0.3f)));
let _e3072 = r_4[2u];
let _e3076 = c_13;
let _e3077 = w_4;
c_13 = select(_e3077, _e3076, vec3((abs((_e3072 - 0.5f)) > 0.488f)));
let _e3080 = c_13;
let _e3082 = given.uCue;
let _e3084 = cue_1;
let _e3086 = cue_1;
let _e3091 = at;
let _e3093 = at2_;
let _e3095 = at2_;
let _e3103 = fog;
let _e3104 = k_8;
c_13 = mix((_e3080 + (vec3<f32>(1f, 0.9f, 0.75f) * (((_e3082 * 0.8f) * exp(((-(_e3084) * _e3086) * 25f))) + ((0.6f * _e3091) * exp(((-(_e3093) * _e3095) * 400f)))))), _e3103, vec3(select(0.3f, 0.04f, (_e3104 == 0i))));
}
let _e3109 = k_8;
let _e3110 = c_13;
let _e3112 = r_4[1u];
let _e3113 = kc_1;
bar[_e3109] = vec4<f32>(_e3110.x, _e3110.y, _e3110.z, max(_e3112, _e3113));
}
continue;
continuing {
let _e3120 = k_8;
let _e3121 = (_e3120 + 1i);
k_8 = _e3121;
break if !((_e3121 < 2i));
}
}
let _e3124 = col_2;
let _e3127 = ring_1[0i][3u];
let _e3131 = ring_1[0i];
col_2 = ((_e3124 * (1f - _e3127)) + _e3131.xyz);
let _e3134 = col_2;
let _e3136 = bar[1i];
let _e3140 = bar[1i][3u];
col_2 = mix(_e3134, _e3136.xyz, vec3(_e3140));
let _e3143 = col_2;
param_77 = _e3143;
let _e3144 = sfS0_;
param_78 = _e3144;
let _e3146 = sfT[0u];
param_79 = _e3146;
let _e3147 = sfLay_f((&param_77), (&param_78), (&param_79));
param_80 = _e3147;
let _e3148 = sfS1_;
param_81 = _e3148;
let _e3150 = sfT[1u];
param_82 = _e3150;
let _e3151 = sfLay_f((&param_80), (&param_81), (&param_82));
col_2 = _e3151;
let _e3152 = col_2;
let _e3155 = ring_1[1i][3u];
let _e3159 = ring_1[1i];
col_2 = ((_e3152 * (1f - _e3155)) + _e3159.xyz);
let _e3162 = col_2;
let _e3164 = bar[0i];
let _e3168 = bar[0i][3u];
col_2 = mix(_e3162, _e3164.xyz, vec3(_e3168));
let _e3171 = col_2;
return pow(max(_e3171, vec3(0f)), vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn worldStand_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_83: f32;
var part: f32;
var r_5: f32;
var a_6: f32;
var local_46: f32;
let _e407 = given.uStand[0u];
param_83 = _e407;
let _e408 = rot_f((&param_83));
let _e409 = (*p_4);
(*p_4) = (_e408 * _e409);
let _e413 = given.uBend[0u];
if (_e413 > 1.5f) {
let _e417 = given.uBend[0u];
part = (6.2831855f / _e417);
let _e419 = (*p_4);
r_5 = length(_e419);
let _e421 = r_5;
if (_e421 > 0.00001f) {
let _e424 = (*p_4)[1u];
let _e426 = (*p_4)[0u];
local_46 = atan2(_e424, _e426);
} else {
local_46 = 0f;
}
let _e428 = local_46;
a_6 = _e428;
let _e429 = a_6;
let _e430 = part;
let _e435 = part;
a_6 = abs(((_e429 - (floor((_e429 / _e430)) * _e430)) - (0.5f * _e435)));
let _e439 = r_5;
let _e440 = a_6;
let _e442 = a_6;
(*p_4) = (vec2<f32>(cos(_e440), sin(_e442)) * _e439);
}
let _e448 = given.uBend[1u];
let _e450 = (*p_4);
let _e451 = (*p_4);
let _e456 = (*p_4);
(*p_4) = (_e456 * max(0.2f, (1f + ((0.55f * _e448) * dot(_e450, _e451)))));
let _e460 = given.uBend[2u];
let _e463 = (*p_4)[1u];
let _e466 = given.uTime;
let _e471 = (*p_4)[1u];
let _e474 = given.uTime;
let _e481 = (*p_4)[0u];
let _e484 = given.uTime;
let _e489 = (*p_4)[0u];
let _e492 = given.uTime;
let _e500 = (*p_4);
(*p_4) = (_e500 + (vec2<f32>((sin(((_e463 * 9f) + (_e466 * 0.53f))) + (0.6f * sin(((_e471 * 21f) - (_e474 * 0.71f))))), (sin(((_e481 * 8f) - (_e484 * 0.47f))) + (0.6f * sin(((_e489 * 19f) + (_e492 * 0.67f)))))) * (0.02f * _e460)));
let _e502 = (*p_4);
let _e505 = given.uStand[3u];
let _e509 = given.uStand;
return ((_e502 / vec2(_e505)) + _e509.yz);
}
fn main_1() {
var p_5: vec2<f32>;
var at_1: vec2<f32>;
var param_84: vec2<f32>;
var c_14: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec2<f32>;
let _e411 = gl_FragCoord_1[0u];
let _e414 = given.uRes[1u];
let _e416 = gl_FragCoord_1[1u];
let _e418 = gl_FragCoord_1;
let _e419 = _e418.zw;
let _e425 = given.uRes;
let _e430 = given.uRes[1u];
p_5 = ((vec4<f32>(_e411, (_e414 - _e416), _e419.x, _e419.y).xy - (_e425 * 0.5f)) / vec2(_e430));
let _e433 = p_5;
at_1 = _e433;
let _e435 = given.uSize;
let _e437 = p_5;
p_5 = (_e437 / vec2((0.5f + _e435)));
let _e441 = given.uWorld;
if (_e441 > 0.5f) {
let _e443 = p_5;
param_84 = _e443;
let _e444 = worldStand_f((&param_84));
p_5 = _e444;
}
let _e445 = p_5;
param_85 = _e445;
let _e446 = render_f((&param_85));
c_14 = max(_e446, vec3(0f));
let _e450 = given.uWorld;
if (_e450 > 0.5f) {
let _e452 = c_14;
param_86 = _e452;
let _e453 = at_1;
param_87 = _e453;
let _e454 = worldColour_f((&param_86), (&param_87));
c_14 = _e454;
}
let _e455 = c_14;
param_88 = _e455;
let _e457 = given.uHue;
param_89 = _e457;
let _e458 = hueShift_f((&param_88), (&param_89));
param_90 = _e458;
let _e459 = grade_f((&param_90));
c_14 = _e459;
let _e461 = gl_FragCoord_1[0u];
let _e464 = given.uRes[1u];
let _e466 = gl_FragCoord_1[1u];
let _e468 = gl_FragCoord_1;
let _e469 = _e468.zw;
let _e475 = given.uTime;
param_91 = (vec4<f32>(_e461, (_e464 - _e466), _e469.x, _e469.y).xy + vec2((fract(_e475) * 91.7f)));
let _e480 = hash21_f((&param_91));
let _e483 = c_14;
c_14 = (_e483 + vec3(((_e480 - 0.5f) / 255f)));
let _e486 = c_14;
let _e489 = clamp(_e486, vec3(0f), vec3(1f));
fragColor = vec4<f32>(_e489.x, _e489.y, _e489.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
