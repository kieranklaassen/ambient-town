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
var<private> tiEdge: f32;
var<private> tiTab: f32;
var<private> tiLands: i32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> tiPx: f32;
var<private> tiForm: f32;
var<private> tiBig: f32;
var<private> tiHigh: f32;
var<private> tiWide: f32;
var<private> tiFew: f32;
var<private> tiGone: f32;
var<private> tiBlue: f32;
var<private> tiPage: vec2<f32>;
var<private> tiMask: f32;
var<private> tiRed: f32;
var<private> tiGold: f32;
var<private> tiSea: f32;
var<private> tiFace: f32;
var<private> tiWin: f32;
var<private> tiLamp: f32;
var<private> tiLow: f32;
var<private> tiDisc: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e403 = (*p);
(*p) = fract((_e403 * vec2<f32>(105.354f, 406.228f)));
let _e406 = (*p);
let _e407 = (*p);
let _e410 = (*p);
(*p) = (_e410 + vec2(dot(_e406, (_e407 + vec2<f32>(47.04f, 47.04f)))));
let _e414 = (*p)[0u];
let _e416 = (*p)[1u];
return fract((_e414 * _e416));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e403 = (*c);
let _e411 = (*c)[2u];
let _e415 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e403.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e415)) * _e411);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e405 = (*c_1);
let _e410 = (*c_1);
let _e416 = (*c_1)[2u];
let _e418 = (*c_1)[1u];
let _e421 = mix(vec4<f32>(_e405.z, _e405.y, -1f, 0.6666667f), vec4<f32>(_e410.y, _e410.z, 0f, -0.33333334f), vec4(step(_e416, _e418)));
q = _e421;
let _e424 = (*c_1)[0u];
let _e429 = (*c_1)[0u];
let _e434 = q[0u];
let _e435 = (*c_1)[0u];
r = mix(vec4<f32>(_e421.x, _e421.y, _e421.w, _e424), vec4<f32>(_e429, _e421.y, _e421.z, _e421.x), vec4(step(_e434, _e435)));
let _e440 = r[0u];
let _e442 = r[3u];
let _e444 = r[1u];
let _e446 = (_e440 - min(_e442, _e444));
let _e448 = r[2u];
let _e449 = r[3u];
let _e450 = r[1u];
let _e457 = r[0u];
let _e460 = r[0u];
return vec3<f32>(abs((_e448 + ((_e449 - _e450) / ((6f * _e446) + 0.000001f)))), (_e446 / (_e457 + 0.000001f)), _e460);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5409_: bool;
let _e407 = given.uCalm;
let _e408 = (_e407 <= 0f);
phi_5409_ = _e408;
if _e408 {
let _e410 = given.uPull;
phi_5409_ = (_e410 <= 0f);
}
let _e413 = phi_5409_;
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
let _e436 = (*c_2);
let _e438 = given.uPull;
(*c_2) = mix(_e436, _e435, vec3(_e438));
let _e441 = (*c_2);
let _e443 = (*c_2);
(*c_2) = mix(_e443, vec3(dot(_e441, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e407));
let _e447 = min(_e407, 0.5f);
let _e448 = (*c_2);
return ((_e448 * (1f - (0.2f * _e447))) + vec3((0.024f * _e447)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e404 = (*turn);
let _e405 = (_e404 * 6.2831855f);
let _e406 = cos(_e405);
let _e407 = (*c_3);
let _e409 = (*c_3);
let _e414 = (*c_3);
return (((_e407 * _e406) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e409) * sin(_e405))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e414)) * (1f - _e406)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e403 = (*c_4);
return dot(_e403, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5792_: f32;
var phi_5793_: vec3<f32>;
var phi_5794_: f32;
let _e407 = (*c_5);
let _e411 = given.uTouch[0u];
(*c_5) = (min(_e407, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e411)));
let _e415 = (*c_5);
let _e418 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e415, vec3((1f + (select(1.1f, 0.7f, (_e418 < 0f)) * _e418)))), vec3<f32>(0f, 0f, 0f));
let _e426 = (*c_5);
param_2 = _e426;
let _e427 = worldLight_f((&param_2));
let _e430 = given.uTouch[3u];
phi_5792_ = _e427;
if (_e430 > 0f) {
let _e432 = (*c_5);
(*c_5) = max((_e432 + vec3((_e430 * (1f - (2f * min(_e427, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e440 = (*c_5);
param_3 = _e440;
let _e441 = worldLight_f((&param_3));
phi_5792_ = _e441;
}
let _e443 = phi_5792_;
let _e445 = given.uToned;
if (_e445 > 0f) {
let _e447 = clamp(_e443, 0f, 1f);
if (_e447 < 0.5f) {
let _e451 = given.uTones[0i];
let _e454 = given.uTones[1i];
phi_5793_ = mix(_e451, _e454, vec3(smoothstep(0f, 0.5f, _e447)));
} else {
let _e460 = given.uTones[1i];
let _e463 = given.uTones[2i];
phi_5793_ = mix(_e460, _e463, vec3(smoothstep(0.5f, 1f, _e447)));
}
let _e468 = phi_5793_;
let _e469 = (*c_5);
(*c_5) = mix(_e469, _e468, vec3(_e445));
}
let _e472 = (*c_5);
param_4 = _e472;
let _e473 = worldLight_f((&param_4));
let _e475 = (*c_5);
let _e478 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e473), _e475, vec3((1f + (select(1.2f, 1f, (_e478 < 0f)) * _e478)))), vec3<f32>(0f, 0f, 0f));
let _e488 = given.uMist[3u];
if (_e488 > 0f) {
let _e491 = (*p_1)[1u];
let _e493 = clamp((0.5f + _e491), 0f, 1f);
let _e495 = given.uMistFrom;
if (_e495 < 0f) {
phi_5794_ = mix(1f, (1f - _e493), -(_e495));
} else {
phi_5794_ = mix(1f, _e493, _e495);
}
let _e502 = phi_5794_;
let _e503 = (*c_5);
let _e505 = given.uMist;
(*c_5) = mix(_e503, _e505.xyz, vec3(clamp((_e488 * mix(1f, (1.4f * _e502), abs(_e495))), 0f, 1f)));
}
let _e514 = (*c_5);
let _e516 = given.uEdge;
let _e517 = (*p_1);
return (_e514 * (1f - (_e516 * smoothstep(0.3f, 1.05f, length((_e517 * vec2<f32>(0.8f, 1.1f)))))));
}
fn tiSun_f() -> vec2<f32> {
let _e402 = tiWide;
let _e405 = given.uTravel;
let _e410 = tiHigh;
let _e413 = tiLow;
return vec2<f32>((0.17f * _e402), (((0.115f + (0.012f * sin((_e405 * 0.03f)))) + (0.2f * _e410)) - (0.06f * _e413)));
}
fn tiAt_f(p_2: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e404 = (*p_2);
let _e406 = (*at)[0u];
let _e407 = tiWide;
let _e410 = (*at)[1u];
let _e413 = tiBig;
return ((_e404 - vec2<f32>((_e406 * _e407), _e410)) / vec2(_e413));
}
fn tiRamp_f(g: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e404 = (*g);
let _e406 = (*g);
let _e410 = (*g);
let _e413 = (*k);
return clamp(mix((0.08f + ((0.82f * _e404) * sqrt(_e406))), (0.2f + (0.88f * _e410)), _e413), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e403 = (*n);
return fract((sin((_e403 * 127.1f)) * 43758.547f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e403 = (*a);
let _e404 = cos(_e403);
let _e405 = (*a);
let _e406 = sin(_e405);
return mat2x2<f32>(vec2<f32>(_e404, -(_e406)), vec2<f32>(_e406, _e404));
}
fn tiIn_f(d: ptr<function, f32>) -> f32 {
let _e403 = tiPx;
let _e405 = tiPx;
let _e406 = (*d);
return (1f - smoothstep(-(_e403), _e405, _e406));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e403 = (*x);
let _e405 = (clamp(_e403, 0f, 1f) * 15f);
let _e407 = i32(floor(_e405));
let _e410 = given.uBands[_e407];
let _e415 = given.uBands[min((_e407 + 1i), 15i)];
return mix(_e410, _e415, fract(_e405));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e408 = (*p_3);
let _e409 = floor(_e408);
let _e410 = (*p_3);
let _e411 = fract(_e410);
f = ((_e411 * _e411) * (vec2<f32>(3f, 3f) - (_e411 * 2f)));
param_5 = _e409;
let _e416 = hash21_f((&param_5));
param_6 = (_e409 + vec2<f32>(1f, 0f));
let _e418 = hash21_f((&param_6));
let _e420 = f[0u];
param_7 = (_e409 + vec2<f32>(0f, 1f));
let _e423 = hash21_f((&param_7));
param_8 = (_e409 + vec2<f32>(1f, 1f));
let _e425 = hash21_f((&param_8));
let _e426 = f[0u];
let _e429 = f[1u];
return mix(mix(_e416, _e418, _e420), mix(_e423, _e425, _e426), _e429);
}
fn tiLand_f(p_4: ptr<function, vec2<f32>>, k_1: ptr<function, i32>, d_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var w: vec2<f32>;
var e: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var phi_5606_: f32;
var phi_5676_: f32;
var phi_5658_: f32;
var phi_5608_: f32;
var phi_5609_: f32;
var phi_5611_: f32;
var phi_5612_: f32;
var phi_5613_: f32;
var phi_5624_: f32;
var phi_5617_: f32;
var phi_5623_: f32;
var phi_5616_: f32;
var phi_5622_: f32;
var phi_5615_: f32;
var phi_5619_: f32;
var phi_5614_: f32;
var phi_5618_: f32;
var phi_5633_: f32;
var phi_5644_: f32;
var phi_5640_: f32;
var phi_5641_: f32;
var phi_5642_: f32;
var phi_5651_: f32;
var phi_5652_: f32;
var phi_5653_: f32;
var phi_5698_: f32;
var phi_2589_: bool;
var phi_5700_: f32;
var phi_5708_: f32;
var phi_2706_: bool;
let _e417 = (*p_4)[0u];
let _e418 = tiWide;
let _e419 = (_e417 / _e418);
let _e420 = (*k_1);
let _e421 = f32(_e420);
let _e422 = tiSea;
let _e423 = (*k_1);
if (_e423 == 0i) {
phi_5606_ = 0.05f;
} else {
phi_5606_ = (0.07f + (0.016f * _e421));
}
let _e428 = phi_5606_;
let _e429 = tiForm;
let _e431 = max(-(_e429), 0f);
tiLamp = 0f;
tiWin = 0f;
tiFace = 0f;
let _e432 = (_e431 > 0f);
phi_5676_ = 0f;
phi_5658_ = 0f;
phi_5608_ = _e419;
if _e432 {
let _e434 = (_e421 * 0.37f);
let _e435 = ((_e419 / _e428) + _e434);
let _e436 = floor(_e435);
param_9 = (_e436 + (_e421 * 31f));
let _e439 = hash11_f((&param_9));
phi_5676_ = _e439;
phi_5658_ = fract(_e435);
phi_5608_ = mix(_e419, (((_e436 + 0.5f) - _e434) * _e428), _e431);
}
let _e446 = phi_5676_;
let _e448 = phi_5658_;
let _e450 = phi_5608_;
let _e451 = (*k_1);
if (_e451 == 0i) {
let _e453 = tiSea;
phi_5619_ = _e422;
phi_5614_ = (((_e453 + 0.008f) + (0.1f * exp((((-0.3f - _e450) * (_e450 + 0.3f)) * 5.3f)))) + (0.06f * exp((((0.6f - _e450) * (_e450 - 0.6f)) * 10.2f))));
} else {
let _e469 = (*k_1);
if (_e469 == 1i) {
let _e471 = tiSea;
phi_5622_ = (_e471 - 0.018f);
phi_5615_ = ((_e471 - 0.048f) + (0.26f * smoothstep(0.3f, 1f, _e450)));
} else {
let _e477 = (*k_1);
if (_e477 == 2i) {
let _e479 = tiSea;
phi_5623_ = (_e479 - 0.06f);
phi_5616_ = (((_e479 - 0.089999996f) + (0.33f * (1f - smoothstep(-0.72f, -0.02f, _e450)))) - (0.1f * smoothstep(0.66f, 1f, -(_e450))));
} else {
let _e490 = (*k_1);
if (_e490 == 3i) {
phi_5624_ = -1f;
phi_5617_ = (-0.6f + (0.4f * (1f - smoothstep(-0.95f, 0.42f, _e450))));
} else {
if (_e450 < -0.28f) {
phi_5609_ = 0f;
} else {
phi_5609_ = select(2f, 1f, (_e450 < 0.2f));
}
let _e500 = phi_5609_;
let _e501 = (_e500 < 0.5f);
if _e501 {
phi_5611_ = -0.6f;
} else {
phi_5611_ = select(0.52f, -0.02f, (_e500 < 1.5f));
}
let _e505 = phi_5611_;
let _e506 = (_e450 - _e505);
let _e507 = tiSea;
if _e501 {
phi_5612_ = 0.2f;
} else {
phi_5612_ = select(0.16f, 0.33f, (_e500 < 1.5f));
}
let _e511 = phi_5612_;
let _e512 = (_e507 - _e511);
let _e514 = (_e500 < 1.5f);
let _e516 = tiHigh;
if _e501 {
phi_5613_ = 26f;
} else {
phi_5613_ = select(60f, 40f, _e514);
}
let _e522 = phi_5613_;
phi_5624_ = _e512;
phi_5617_ = ((_e512 - 0.07f) + ((select(0.13f, 0.17f, _e514) * _e516) * exp(((-(_e506) * _e506) * _e522))));
}
let _e528 = phi_5624_;
let _e530 = phi_5617_;
phi_5623_ = _e528;
phi_5616_ = _e530;
}
let _e532 = phi_5623_;
let _e534 = phi_5616_;
phi_5622_ = _e532;
phi_5615_ = _e534;
}
let _e536 = phi_5622_;
let _e538 = phi_5615_;
phi_5619_ = _e536;
phi_5614_ = _e538;
}
let _e540 = phi_5619_;
let _e542 = phi_5614_;
let _e543 = tiFew;
phi_5644_ = _e542;
if (_e543 > 0f) {
let _e545 = (*k_1);
if (_e545 == 1i) {
phi_5633_ = ((_e540 - 0.03f) + (0.115f * exp((((0.66f - _e450) * (_e450 - 0.66f)) * 70f))));
} else {
let _e555 = (*k_1);
if (_e555 == 0i) {
phi_5618_ = (_e542 - 0.12f);
} else {
phi_5618_ = (_e542 - 0.45f);
}
let _e560 = phi_5618_;
phi_5633_ = _e560;
}
let _e562 = phi_5633_;
let _e563 = tiFew;
phi_5644_ = mix(_e542, _e562, _e563);
}
let _e566 = phi_5644_;
let _e567 = tiForm;
let _e569 = (*k_1);
phi_5651_ = _e566;
if ((_e567 > 0f) && (_e569 < 4i)) {
let _e572 = (*k_1);
let _e588 = (*k_1);
let _e603 = ((_e450 * select(select(select(vec4<f32>(2.6f, 1.1f, 0.9f, 1.3f)[0i], vec4<f32>(2.6f, 1.1f, 0.9f, 1.3f)[1i], (1i == _e572)), vec4<f32>(2.6f, 1.1f, 0.9f, 1.3f)[2i], (2i == _e572)), vec4<f32>(2.6f, 1.1f, 0.9f, 1.3f)[3i], (3i == _e572))) + select(select(select(vec4<f32>(0.1f, 0.68f, 1.05f, 0.95f)[0i], vec4<f32>(0.1f, 0.68f, 1.05f, 0.95f)[1i], (1i == _e588)), vec4<f32>(0.1f, 0.68f, 1.05f, 0.95f)[2i], (2i == _e588)), vec4<f32>(0.1f, 0.68f, 1.05f, 0.95f)[3i], (3i == _e588)));
let _e614 = (1f - (2f * abs((fract(_e603) - 0.5f))));
let _e615 = (1f - (2f * abs((fract(((_e603 * 2.7f) + 0.3f)) - 0.5f))));
let _e617 = (*k_1);
if (_e617 == 0i) {
phi_5642_ = ((((0.3f * _e614) * (0.65f + (0.35f * sin(((floor(_e603) * 2.3f) + 1f))))) + (0.05f * _e615)) + 0.03f);
} else {
let _e630 = (*k_1);
if (_e630 == 1i) {
phi_5641_ = (((0.42f * _e614) + (0.06f * _e615)) * smoothstep(0.1f, 0.75f, _e450));
} else {
let _e637 = (*k_1);
if (_e637 == 2i) {
phi_5640_ = (((0.55f * _e614) + (0.07f * _e615)) * (1f - smoothstep(-0.5f, 0.1f, _e450)));
} else {
phi_5640_ = (((0.36f * _e614) + (0.07f * _e615)) + 0.5f);
}
let _e650 = phi_5640_;
phi_5641_ = _e650;
}
let _e652 = phi_5641_;
phi_5642_ = _e652;
}
let _e654 = phi_5642_;
let _e656 = tiFew;
let _e659 = tiForm;
let _e660 = mix(_e566, (((_e540 - 0.06f) + _e654) - (0.3f * _e656)), _e659);
let _e661 = tiForm;
let _e664 = (*p_4)[1u];
let _e673 = (*p_4)[1u];
tiFace = ((_e661 * step(0.5f, fract((_e603 + ((0.1f * _e615) * (0.5f + (4f * (_e660 - _e664)))))))) * (1f - smoothstep(0.1f, 0.24f, ((_e660 - _e673) + (0.08f * _e615)))));
phi_5651_ = _e660;
}
let _e681 = phi_5651_;
phi_5708_ = _e681;
if _e432 {
let _e682 = (*k_1);
if (_e682 == 3i) {
phi_5653_ = _e681;
} else {
let _e684 = (*k_1);
if (_e684 == 0i) {
phi_5652_ = (_e540 + 0.01f);
} else {
phi_5652_ = (_e540 + (0.45f * max((_e681 - _e540), -0.05f)));
}
let _e692 = phi_5652_;
phi_5653_ = _e692;
}
let _e694 = phi_5653_;
let _e700 = tiWide;
phi_5698_ = (((_e428 * (0.62f - (1.1f * abs((_e448 - 0.5f))))) * _e700) * 0.75f);
if (fract((_e446 * 17f)) < 0.22f) {
phi_5698_ = (_e428 * 0.1f);
}
let _e708 = phi_5698_;
let _e712 = ((_e694 + 0.05f) + ((0.13f * _e446) * _e446));
let _e713 = (*k_1);
let _e714 = (_e713 != 3i);
phi_2589_ = _e714;
if _e714 {
phi_2589_ = (_e694 < (_e540 + 0.004f));
}
let _e718 = phi_2589_;
let _e719 = (*k_1);
if (_e718 && (_e719 != 0i)) {
phi_5700_ = (_e540 - 0.05f);
} else {
phi_5700_ = (_e712 + _e708);
}
let _e725 = phi_5700_;
let _e726 = tiFew;
let _e729 = mix(_e681, _e725, (_e431 * (1f - _e726)));
let _e732 = (*p_4)[1u];
let _e735 = vec2<f32>((_e448 * 2f), ((_e732 - _e540) * 27.777779f));
w = _e735;
e = (fract(_e735) - vec2<f32>(0.5f, 0.5f));
if (_e729 > _e540) {
param_10 = (floor(_e735) + vec2((_e446 * 91f)));
let _e743 = hash21_f((&param_10));
let _e747 = e[0u];
let _e752 = tiWide;
param_11 = ((((abs(_e747) - 0.2f) * _e428) * 0.5f) * _e752);
let _e754 = tiIn_f((&param_11));
let _e757 = e[1u];
param_12 = ((abs(_e757) - 0.3f) * 0.036f);
let _e761 = tiIn_f((&param_12));
let _e763 = (*p_4)[1u];
let _e768 = w[1u];
tiWin = (((((_e431 * step(0.45f, _e743)) * _e754) * _e761) * step(_e763, (_e712 - 0.004f))) * step(0.6f, _e768));
}
let _e774 = (*p_4)[1u];
let _e777 = (*p_4)[1u];
param_13 = (_e777 - _e712);
let _e779 = tiIn_f((&param_13));
let _e781 = (*p_4)[1u];
tiFace = (_e431 * (((0.75f * fract((_e446 * 5f))) * step(_e774, _e712)) + ((0.5f * _e779) * step(_e712, _e781))));
phi_5708_ = _e729;
}
let _e787 = phi_5708_;
(*d_1) = -1f;
let _e789 = (*p_4)[1u];
let _e791 = (_e789 > (_e787 + 0.03f));
phi_2706_ = _e791;
if !(_e791) {
let _e793 = (*p_4)[1u];
phi_2706_ = (_e793 < (_e540 - 0.01f));
}
let _e797 = phi_2706_;
if _e797 {
return 0f;
}
param_14 = vec2<f32>(((_e450 * 6f) + 40f), (_e421 * 5.3f));
let _e802 = noise_f((&param_14));
param_15 = vec2<f32>(((_e450 * 21f) + 40f), (_e421 * 3.1f));
let _e809 = noise_f((&param_15));
let _e812 = (*p_4)[1u];
(*d_1) = (((_e787 + (0.02f * _e802)) + (0.006f * _e809)) - _e812);
let _e814 = (*d_1);
param_16 = (_e814 * -0.9f);
let _e817 = tiIn_f((&param_16));
let _e818 = (*p_4)[1u];
param_17 = (_e540 - _e818);
let _e820 = tiIn_f((&param_17));
return min(_e817, _e820);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_378_: bool;
var phi_385_: bool;
var phi_392_: bool;
let _e404 = (*uv)[0u];
let _e405 = (_e404 < 0f);
phi_378_ = _e405;
if !(_e405) {
let _e407 = (*uv)[0u];
phi_378_ = (_e407 > 1f);
}
let _e410 = phi_378_;
phi_385_ = _e410;
if !(_e410) {
let _e413 = (*uv)[1u];
phi_385_ = (_e413 < 0f);
}
let _e416 = phi_385_;
phi_392_ = _e416;
if !(_e416) {
let _e419 = (*uv)[1u];
phi_392_ = (_e419 > 1f);
}
let _e422 = phi_392_;
if _e422 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e423 = (*uv);
let _e424 = textureSample(uMapT, uMapS, _e423);
return _e424;
}
fn tiField_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var g_1: vec2<f32>;
var id: vec2<f32>;
var f_1: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var phi_5726_: f32;
var phi_5727_: vec3<f32>;
var phi_5728_: vec3<f32>;
let _e408 = tiSea;
let _e410 = (*p_5)[1u];
let _e412 = tiSea;
let _e415 = clamp(((_e408 - _e410) / (_e412 + 0.5f)), 0f, 1f);
let _e416 = (_e415 + 0.11f);
let _e417 = (1f / _e416);
let _e419 = (*p_5)[0u];
let _e422 = tiBig;
g_1 = vec2<f32>(((((_e419 * _e417) * 0.62f) / _e422) + (0.033f / _e416)), (1.05f / _e416));
let _e430 = g_1[1u];
id = floor(vec2<f32>(0f, _e430));
let _e434 = id[1u];
let _e436 = g_1[1u];
let _e438 = id[1u];
let _e444 = g_1[0u];
g_1[0u] = (_e444 + ((0.37f * _e434) + (0.06f * sin(((_e436 * 3f) + _e438)))));
let _e446 = g_1[0u];
id[0u] = floor(_e446);
let _e449 = g_1;
let _e450 = id;
f_1 = (_e449 - _e450);
param_18 = (_e450 + vec2<f32>(40f, 40f));
let _e453 = hash21_f((&param_18));
let _e455 = fract((_e453 * 57f));
let _e458 = tiPx;
if (_e455 < 0.5f) {
let _e462 = f_1[0u];
phi_5726_ = (_e462 * 7f);
} else {
let _e465 = f_1[1u];
let _e467 = f_1[0u];
phi_5726_ = ((_e465 + (_e467 * 0.3f)) * 6f);
}
let _e472 = phi_5726_;
let _e485 = f_1[0u];
let _e486 = f_1[0u];
let _e491 = f_1[1u];
let _e492 = f_1[1u];
if (_e453 < 0.3f) {
phi_5728_ = vec3<f32>(1f, 0f, 0.35f);
} else {
if (_e453 < 0.52f) {
phi_5727_ = vec3<f32>(0f, 1f, 0.3f);
} else {
phi_5727_ = select(vec3<f32>(0.7f, 0f, 1f), vec3<f32>(0f, 0.12f, 1f), vec3((_e453 < 0.86f)));
}
let _e504 = phi_5727_;
phi_5728_ = _e504;
}
let _e506 = phi_5728_;
let _e508 = (*p_5)[0u];
let _e510 = tiPage[0u];
param_19 = vec2<f32>((((_e508 / _e510) * 0.5f) + 0.5f), _e415);
let _e515 = piece_f((&param_19));
return clamp(((_e506 * ((((mix(smoothstep(0.3f, 0.7f, (abs((fract(_e472) - 0.5f)) * 2f)), 0.5f, clamp((((_e417 * _e417) * 12f) * _e458), 0f, 1f)) * 0.75f) + 0.12f) + (0.2f * _e455)) * (smoothstep(0f, 0.05f, min(_e485, (1f - _e486))) * smoothstep(0f, 0.06f, min(_e491, (1f - _e492)))))) * (0.75f + (0.5f * _e515.w))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn tiRays_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_20: f32;
var param_21: f32;
var phi_5588_: f32;
let _e405 = (*q_1);
let _e406 = length(_e405);
if (_e406 > 0.0001f) {
let _e409 = (*q_1)[1u];
let _e411 = (*q_1)[0u];
phi_5588_ = atan2(_e409, _e411);
} else {
phi_5588_ = 0f;
}
let _e414 = phi_5588_;
let _e417 = given.uTime;
let _e421 = tiPx;
let _e423 = tiBig;
let _e426 = ((22f * _e421) / (_e423 * max(_e406, 0.05f)));
param_20 = clamp((1.15f - (0.75f * _e406)), 0f, 1f);
param_21 = 0.8f;
let _e430 = tiRamp_f((&param_20), (&param_21));
let _e432 = smoothstep(-(_e426), _e426, sin(((_e414 * 11f) + (_e417 * 0.05f))));
return (vec2<f32>(_e432, (1f - _e432)) * _e430);
}
fn tiLeaf_f(q_2: ptr<function, vec2<f32>>, l: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e405 = (*l);
let _e406 = (*l);
let _e408 = (*w_1);
let _e409 = (*w_1);
let _e412 = (*w_1);
let _e414 = (((_e405 * _e406) - (_e408 * _e409)) / (2f * _e412));
let _e416 = (*q_2)[0u];
let _e418 = (*q_2)[1u];
let _e423 = (*w_1);
return (length(vec2<f32>(_e416, (abs(_e418) + _e414))) - (_e414 + _e423));
}
fn tiCloud_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_22: vec2<f32>;
var param_23: f32;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: f32;
var param_27: f32;
let _e409 = (*p_6);
let _e411 = given.uTravel;
let _e416 = tiWide;
let _e420 = tiBig;
let _e423 = (*p_6);
let _e429 = tiWide;
let _e433 = tiBig;
param_22 = ((_e409 - vec2<f32>(((-0.1f + (0.06f * sin((_e411 * 0.021f)))) * _e416), 0.15f)) / vec2(_e420));
param_23 = 0.26f;
param_24 = 0.015f;
let _e436 = tiLeaf_f((&param_22), (&param_23), (&param_24));
param_25 = ((_e423 - vec2<f32>(((0.36f + (0.06f * sin(((_e411 * 0.016f) + 1f)))) * _e429), 0.08f)) / vec2(_e433));
param_26 = 0.21f;
param_27 = 0.012f;
let _e437 = tiLeaf_f((&param_25), (&param_26), (&param_27));
let _e439 = tiBig;
return (min(_e436, _e437) * _e439);
}
fn tiGoldB_f(p_7: ptr<function, vec2<f32>>) -> f32 {
var q_3: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: f32;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: i32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var phi_5751_: f32;
var phi_5754_: f32;
var phi_5753_: f32;
var phi_5752_: i32;
var phi_5760_: f32;
var phi_5757_: f32;
var phi_5758_: f32;
var phi_5765_: f32;
var local: f32;
var local_1: f32;
let _e421 = (*p_7);
let _e422 = tiSun_f();
let _e424 = tiDisc;
let _e426 = ((_e421 - _e422) / vec2(_e424));
q_3 = _e426;
let _e430 = tiBig;
param_28 = ((length((_e426 - vec2<f32>(-0.045f, 0.015f))) - 0.262f) * _e430);
let _e432 = tiIn_f((&param_28));
let _e434 = q_3[1u];
let _e438 = q_3[0u];
let _e442 = tiGold;
let _e444 = given.uMic;
param_29 = clamp(((0.55f - (_e434 * 1.6f)) + (_e438 * 1.4f)), 0f, 1f);
param_30 = max(_e442, _e444);
let _e446 = tiRamp_f((&param_29), (&param_30));
let _e448 = (*p_7);
param_31 = _e448;
let _e449 = tiCloud_f((&param_31));
param_32 = _e449;
let _e450 = tiIn_f((&param_32));
let _e452 = max((_e432 * _e446), (0.92f * _e450));
let _e455 = given.uOwn[7i];
phi_5751_ = _e452;
if (_e455 > 0f) {
param_33 = _e426;
let _e457 = tiRays_f((&param_33));
phi_5751_ = max(_e452, (_e455 * _e457.x));
}
let _e462 = phi_5751_;
let _e464 = (*p_7)[1u];
let _e465 = tiSea;
param_34 = (_e464 - _e465);
let _e467 = tiIn_f((&param_34));
let _e469 = (_e462 * (1f - _e467));
let _e472 = given.uOwn[6i];
phi_5754_ = _e469;
if (_e472 > 0f) {
let _e474 = (*p_7);
param_35 = _e474;
let _e475 = tiField_f((&param_35));
let _e478 = (*p_7)[1u];
let _e479 = tiSea;
param_36 = (_e478 - _e479);
let _e481 = tiIn_f((&param_36));
let _e483 = tiGold;
phi_5754_ = max(_e469, (((_e472 * _e475.z) * _e481) * (0.6f + (0.4f * _e483))));
}
let _e489 = phi_5754_;
let _e490 = (*p_7);
let _e491 = tiWide;
let _e493 = tiSea;
let _e495 = tiBig;
let _e500 = tiBig;
let _e503 = length(((_e490 - vec2<f32>((0.66f * _e491), ((_e493 + 0.07f) + (0.127f * _e495)))) / vec2(_e500)));
let _e506 = given.uHits;
let _e507 = (1f - _e506);
let _e514 = max(max(((_e503 - 0.1f) - (0.2f * _e507)), ((0.04f + (0.24f * _e507)) - _e503)), 0f);
let _e517 = tiBig;
param_37 = ((_e503 - 0.013f) * _e517);
let _e519 = tiIn_f((&param_37));
phi_5753_ = _e489;
phi_5752_ = 0i;
loop {
let _e528 = phi_5753_;
let _e530 = phi_5752_;
local = _e528;
let _e531 = tiLands;
if (_e530 < _e531) {
let _e533 = (*p_7);
param_38 = _e533;
param_39 = _e530;
let _e534 = tiLand_f((&param_38), (&param_39), (&param_40));
let _e535 = param_40;
let _e536 = (_e530 == 0i);
phi_5760_ = _e534;
if _e536 {
let _e537 = tiForm;
phi_5760_ = (_e534 * abs(_e537));
}
let _e541 = phi_5760_;
if (_e530 == 2i) {
param_41 = clamp((0.5f + (_e535 * 3f)), 0f, 1f);
let _e546 = tiGold;
param_42 = _e546;
let _e547 = tiRamp_f((&param_41), (&param_42));
phi_5758_ = _e547;
} else {
if (_e530 == 4i) {
param_43 = clamp((0.3f + (_e535 * 6f)), 0f, 1f);
let _e552 = tiGold;
param_44 = _e552;
let _e553 = tiRamp_f((&param_43), (&param_44));
phi_5757_ = _e553;
} else {
phi_5757_ = 0f;
}
let _e555 = phi_5757_;
phi_5758_ = _e555;
}
let _e557 = phi_5758_;
let _e558 = tiFace;
let _e562 = tiWin;
let _e564 = tiWin;
let _e567 = mix(_e528, max((_e557 * (1f - (0.8f * _e558))), _e562), max(_e541, select(0f, _e564, _e536)));
phi_5765_ = _e567;
if (_e530 == 1i) {
phi_5765_ = max(_e567, max((0.9f * _e519), ((_e506 * 0.8f) * exp(((_e514 * -18f) * (_e514 * 18f))))));
}
let _e571 = phi_5765_;
local_1 = _e571;
continue;
} else {
break;
}
continuing {
let _e579 = local_1;
phi_5753_ = _e579;
phi_5752_ = (_e530 + 1i);
}
}
let _e574 = local;
return _e574;
}
fn tiGlitter_f(p_8: ptr<function, vec2<f32>>, s: ptr<function, vec2<f32>>) -> f32 {
var param_45: f32;
var param_46: f32;
let _e407 = (*s)[1u];
param_45 = (_e407 + 5f);
let _e409 = hash11_f((&param_45));
let _e413 = given.uTime;
let _e415 = (*s)[1u];
let _e422 = given.uKeys;
let _e425 = tiBig;
let _e428 = (*p_8)[0u];
let _e429 = tiSun_f();
let _e432 = (*s)[1u];
let _e439 = (*s)[0u];
param_46 = (abs(((_e428 - _e429.x) - (0.03f * sin((_e432 * 1.7f))))) - (((((0.06f + (0.13f * _e409)) + (0.04f * sin(((_e413 * 0.31f) + (_e415 * 2.1f))))) + (0.06f * _e422)) * _e425) * (1.1f - (0.5f * _e439))));
let _e444 = tiIn_f((&param_46));
let _e447 = given.uRes[1u];
let _e448 = (26f / _e447);
let _e449 = (*s)[0u];
let _e453 = (*s)[0u];
return ((_e444 * smoothstep(0f, _e448, _e449)) * (1f - smoothstep(0.62f, (0.62f + _e448), _e453)));
}
fn tiStripe_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e403 = tiSea;
let _e405 = (*p_9)[1u];
let _e407 = tiSea;
let _e410 = clamp(((_e403 - _e405) / (_e407 + 0.5f)), 0f, 1f);
let _e414 = (*p_9)[0u];
let _e416 = tiBig;
let _e421 = given.uTime;
let _e427 = ((10f * pow(_e410, 0.75f)) + ((0.16f * sin(((((_e414 * 6f) / _e416) + (_e410 * 11f)) + (_e421 * 0.11f)))) * _e410));
return vec2<f32>(fract(max(_e427, 0f)), clamp(floor(_e427), 0f, 9f));
}
fn tiRedB_f(p_10: ptr<function, vec2<f32>>) -> f32 {
var q_4: vec2<f32>;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: f32;
var s_1: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: i32;
var param_64: f32;
var e_1: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var phi_5737_: f32;
var phi_5741_: f32;
var phi_5740_: f32;
var phi_5739_: f32;
var phi_5738_: i32;
var phi_5745_: f32;
var phi_5749_: f32;
var phi_5747_: f32;
var local_2: f32;
var local_3: f32;
let _e428 = (*p_10);
let _e429 = tiSun_f();
let _e431 = tiDisc;
let _e433 = ((_e428 - _e429) / vec2(_e431));
q_4 = _e433;
let _e434 = length(_e433);
let _e436 = tiBig;
param_47 = ((_e434 - 0.2f) * _e436);
let _e438 = tiIn_f((&param_47));
let _e440 = q_4[1u];
let _e444 = tiRed;
param_48 = clamp((0.6f + (_e440 * 2.2f)), 0f, 1f);
param_49 = (0.3f + (0.7f * _e444));
let _e447 = tiRamp_f((&param_48), (&param_49));
let _e449 = (*p_10);
param_50 = _e449;
let _e450 = tiCloud_f((&param_50));
param_51 = _e450;
let _e451 = tiIn_f((&param_51));
let _e453 = ((_e438 * _e447) * (1f - _e451));
let _e456 = given.uOwn[7i];
phi_5737_ = _e453;
if (_e456 > 0f) {
param_52 = _e433;
let _e459 = tiRays_f((&param_52));
let _e463 = tiBig;
param_53 = ((_e434 - 0.262f) * _e463);
let _e465 = tiIn_f((&param_53));
phi_5737_ = max(_e453, (((_e456 * 0.9f) * _e459.y) * (1f - _e465)));
}
let _e470 = phi_5737_;
let _e472 = (*p_10)[1u];
let _e473 = tiSea;
param_54 = (_e472 - _e473);
let _e475 = tiIn_f((&param_54));
phi_5740_ = _e470;
if (_e475 > 0f) {
let _e477 = (*p_10);
param_55 = _e477;
let _e478 = tiStripe_f((&param_55));
s_1 = _e478;
let _e479 = (*p_10);
param_56 = _e479;
param_57 = _e478;
let _e480 = tiGlitter_f((&param_56), (&param_57));
let _e482 = s_1[0u];
let _e486 = tiRed;
param_58 = clamp((1f - (_e482 * 0.8f)), 0f, 1f);
param_59 = (0.4f + (0.6f * _e486));
let _e489 = tiRamp_f((&param_58), (&param_59));
let _e492 = (*p_10)[0u];
let _e494 = tiPage[0u];
let _e498 = tiSea;
let _e499 = (*p_10)[1u];
let _e501 = tiSea;
param_60 = vec2<f32>((((_e492 / _e494) * 0.5f) + 0.5f), clamp(((_e498 - _e499) / (_e501 + 0.5f)), 0f, 1f));
let _e506 = piece_f((&param_60));
let _e510 = s_1[0u];
let _e514 = mix(_e470, max((_e480 * _e489), ((0.75f * clamp(_e506.w, 0f, 1f)) * smoothstep(0.3f, 1f, _e510))), _e475);
let _e517 = given.uOwn[6i];
phi_5741_ = _e514;
if (_e517 > 0f) {
let _e519 = (*p_10);
param_61 = _e519;
let _e520 = tiField_f((&param_61));
let _e522 = tiRed;
phi_5741_ = mix(_e514, (_e520.y * (0.6f + (0.4f * _e522))), (_e475 * _e517));
}
let _e529 = phi_5741_;
phi_5740_ = _e529;
}
let _e531 = phi_5740_;
phi_5739_ = _e531;
phi_5738_ = 0i;
loop {
let _e533 = phi_5739_;
let _e535 = phi_5738_;
local_2 = _e533;
let _e536 = tiLands;
if (_e535 < _e536) {
let _e538 = (*p_10);
param_62 = _e538;
param_63 = _e535;
let _e539 = tiLand_f((&param_62), (&param_63), (&param_64));
let _e540 = param_64;
phi_5745_ = _e533;
if (_e535 == 1i) {
let _e542 = (*p_10);
let _e543 = tiWide;
let _e545 = tiSea;
let _e549 = tiBig;
e_1 = ((_e542 - vec2<f32>((0.66f * _e543), (_e545 + 0.07f))) / vec2(_e549));
let _e553 = e_1[1u];
let _e558 = e_1[0u];
let _e561 = e_1[1u];
let _e566 = tiBig;
param_65 = (max((abs(_e558) - (0.013f - (0.04f * (_e553 - 0.05f)))), (abs((_e561 - 0.06f)) - 0.06f)) * _e566);
let _e568 = tiIn_f((&param_65));
let _e569 = e_1[1u];
let _e573 = tiBig;
param_66 = ((abs((_e569 - 0.078f)) - 0.008f) * _e573);
let _e575 = tiIn_f((&param_66));
phi_5745_ = max(_e533, (_e568 * (0.95f - (0.9f * _e575))));
}
let _e581 = phi_5745_;
phi_5749_ = _e539;
if (_e535 == 0i) {
let _e583 = tiForm;
phi_5749_ = (_e539 * abs(_e583));
}
let _e587 = phi_5749_;
if (_e535 == 3i) {
param_67 = clamp((0.35f + (_e540 * 2.6f)), 0f, 1f);
let _e592 = tiRed;
param_68 = _e592;
let _e593 = tiRamp_f((&param_67), (&param_68));
phi_5747_ = _e593;
} else {
phi_5747_ = 0f;
}
let _e595 = phi_5747_;
let _e596 = tiFace;
let _e600 = tiWin;
local_3 = mix(_e581, ((_e595 * (1f - (_e596 * 0.7f))) * (1f - _e600)), _e587);
continue;
} else {
break;
}
continuing {
let _e612 = local_3;
phi_5739_ = _e612;
phi_5738_ = (_e535 + 1i);
}
}
let _e606 = local_2;
return _e606;
}
fn tiBlueB_f(p_11: ptr<function, vec2<f32>>) -> f32 {
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var s_2: vec2<f32>;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: i32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var phi_5729_: f32;
var phi_5733_: f32;
var phi_5732_: f32;
var phi_5731_: f32;
var phi_5730_: i32;
var phi_5735_: f32;
var local_4: f32;
var local_5: f32;
let _e420 = (*p_11);
let _e421 = tiSun_f();
let _e423 = tiDisc;
let _e427 = (*p_11)[1u];
param_69 = clamp(((_e427 - 0.17f) * 2.9f), 0f, 1f);
let _e431 = tiBlue;
param_70 = _e431;
let _e432 = tiRamp_f((&param_69), (&param_70));
let _e433 = (*p_11)[1u];
let _e439 = tiBig;
param_71 = ((length((((_e420 - _e421) / vec2(_e423)) - vec2<f32>(-0.045f, 0.015f))) - 0.262f) * _e439);
let _e441 = tiIn_f((&param_71));
let _e443 = ((_e432 * smoothstep(0.14f, 0.26f, _e433)) * (1f - _e441));
let _e446 = given.uOwn[7i];
phi_5729_ = _e443;
if (_e446 > 0f) {
phi_5729_ = (_e443 * (1f - _e446));
}
let _e451 = phi_5729_;
let _e452 = (*p_11)[1u];
let _e453 = tiSea;
param_72 = (_e452 - _e453);
let _e455 = tiIn_f((&param_72));
phi_5732_ = _e451;
if (_e455 > 0f) {
let _e457 = (*p_11);
param_73 = _e457;
let _e458 = tiStripe_f((&param_73));
s_2 = _e458;
let _e460 = s_2[1u];
param_74 = (_e460 * 0.11111111f);
let _e462 = band_f((&param_74));
let _e465 = s_2[0u];
let _e471 = tiBlue;
param_75 = clamp((1f - (_e465 * (1.9f - (0.95f * clamp(_e462, 0f, 1f))))), 0f, 1f);
param_76 = (0.15f + (0.4f * _e471));
let _e474 = tiRamp_f((&param_75), (&param_76));
let _e475 = (*p_11);
param_77 = _e475;
param_78 = _e458;
let _e476 = tiGlitter_f((&param_77), (&param_78));
let _e481 = given.uRes[1u];
let _e483 = s_2[0u];
let _e486 = mix(_e451, ((_e474 * (1f - _e476)) * smoothstep(0f, (26f / _e481), _e483)), _e455);
let _e489 = given.uOwn[6i];
phi_5733_ = _e486;
if (_e489 > 0f) {
let _e491 = (*p_11);
param_79 = _e491;
let _e492 = tiField_f((&param_79));
let _e494 = tiBlue;
phi_5733_ = mix(_e486, (_e492.x * (0.6f + (0.4f * _e494))), (_e455 * _e489));
}
let _e501 = phi_5733_;
phi_5732_ = _e501;
}
let _e503 = phi_5732_;
phi_5731_ = _e503;
phi_5730_ = 0i;
loop {
let _e505 = phi_5731_;
let _e507 = phi_5730_;
local_4 = _e505;
let _e508 = tiLands;
if (_e507 < _e508) {
let _e510 = (*p_11);
param_80 = _e510;
param_81 = _e507;
let _e511 = tiLand_f((&param_80), (&param_81), (&param_82));
let _e512 = param_82;
let _e513 = (_e507 & 3i);
phi_5735_ = clamp((1f - (_e512 / select(select(select(vec4<f32>(0.12f, 0.17f, 0.22f, 0.25f)[0i], vec4<f32>(0.12f, 0.17f, 0.22f, 0.25f)[1i], (1i == _e513)), vec4<f32>(0.12f, 0.17f, 0.22f, 0.25f)[2i], (2i == _e513)), vec4<f32>(0.12f, 0.17f, 0.22f, 0.25f)[3i], (3i == _e513)))), 0f, 1f);
if (_e507 == 4i) {
phi_5735_ = clamp((0.95f - (_e512 * 9.090909f)), 0f, 1f);
}
let _e536 = phi_5735_;
param_83 = _e536;
let _e537 = tiBlue;
param_84 = _e537;
let _e538 = tiRamp_f((&param_83), (&param_84));
let _e554 = tiFace;
let _e558 = tiWin;
local_5 = mix(_e505, (((_e538 * select(select(select(vec4<f32>(0.62f, 0.8f, 0.95f, 1f)[0i], vec4<f32>(0.62f, 0.8f, 0.95f, 1f)[1i], (1i == _e513)), vec4<f32>(0.62f, 0.8f, 0.95f, 1f)[2i], (2i == _e513)), vec4<f32>(0.62f, 0.8f, 0.95f, 1f)[3i], (3i == _e513))) * (1f - (0.85f * _e554))) * (1f - _e558)), _e511);
continue;
} else {
break;
}
continuing {
let _e570 = local_5;
phi_5731_ = _e570;
phi_5730_ = (_e507 + 1i);
}
}
let _e564 = local_4;
return _e564;
}
fn tiHeart_f(q_5: ptr<function, vec2<f32>>, r_1: ptr<function, f32>) -> f32 {
var param_85: f32;
var phi_5587_: f32;
let _e405 = tiForm;
if (_e405 < 0f) {
let _e407 = tiForm;
let _e409 = (*q_5);
let _e411 = (*r_1);
let _e414 = tiBig;
param_85 = ((length(_e409) - (0.3f * _e411)) * _e414);
let _e416 = tiIn_f((&param_85));
phi_5587_ = (-(_e407) * _e416);
} else {
phi_5587_ = 0f;
}
let _e419 = phi_5587_;
return _e419;
}
fn tiOn_f(p_12: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e404 = (*p_12);
let _e406 = (*at_1)[0u];
let _e407 = tiWide;
let _e409 = tiTab;
let _e412 = tiBig;
let _e416 = (*at_1)[1u];
return (((_e404 - vec2<f32>((_e406 * _e407), _e409)) / vec2(_e412)) - vec2<f32>(0f, _e416));
}
fn tiIn2_f(p_13: ptr<function, vec2<f32>>, at_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_86: vec2<f32>;
var param_87: vec2<f32>;
let _e406 = (*at_2);
let _e408 = (*at_2)[0u];
let _e412 = tiForm;
let _e416 = tiHigh;
let _e420 = (*p_13);
param_86 = _e420;
param_87 = (_e406 + ((vec2<f32>((0.4f * (_e408 - 0.12f)), 0.1f) * max(-(_e412), 0f)) * (1f - _e416)));
let _e421 = tiOn_f((&param_86), (&param_87));
return _e421;
}
fn tiFruit_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_88: vec2<f32>;
var param_89: vec2<f32>;
let _e405 = tiFew;
let _e408 = (*p_14);
param_88 = _e408;
param_89 = mix(vec2<f32>(-0.02f, 0.385f), vec2<f32>(0.14f, 0.24f), vec2(_e405));
let _e409 = tiIn2_f((&param_88), (&param_89));
let _e410 = tiFew;
return (_e409 / vec2((1f + (0.3f * _e410))));
}
fn tiRnd_f(q_6: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
var e_2: vec2<f32>;
var param_90: f32;
var phi_5583_: f32;
var phi_5584_: f32;
var phi_5586_: f32;
let _e406 = (*q_6);
let _e407 = length(_e406);
let _e408 = tiForm;
phi_5583_ = _e407;
if (_e408 > 0f) {
let _e410 = (*r_2);
param_90 = (_e410 * 29f);
let _e412 = rot_f((&param_90));
let _e413 = (*q_6);
let _e414 = (_e412 * _e413);
e_2 = _e414;
let _e416 = e_2[0u];
let _e425 = tiForm;
phi_5583_ = mix(_e407, (0.93f * max(max(abs(_e416), abs(dot(_e414, vec2<f32>(0.45f, 0.893f)))), abs(dot(_e414, vec2<f32>(-0.62f, 0.785f))))), _e425);
}
let _e428 = phi_5583_;
let _e429 = tiForm;
phi_5586_ = _e428;
if (_e429 < 0f) {
if (_e428 > 0.0001f) {
let _e433 = (*q_6)[1u];
let _e435 = (*q_6)[0u];
phi_5584_ = atan2(_e433, _e435);
} else {
phi_5584_ = 0f;
}
let _e438 = phi_5584_;
let _e439 = (*r_2);
let _e445 = (*r_2);
let _e446 = tiForm;
let _e450 = (*r_2);
phi_5586_ = (_e428 + ((_e445 * -(_e446)) * (0.06f - (0.26f * abs(cos(((_e438 * (2.5f + floor((fract((_e439 * 37f)) * 4f)))) + (_e450 * 50f))))))));
}
let _e460 = phi_5586_;
let _e461 = (*r_2);
return (_e460 - _e461);
}
fn tiHalf_f(q_7: ptr<function, vec2<f32>>, r_3: ptr<function, f32>, up: ptr<function, vec2<f32>>) -> f32 {
var param_91: vec2<f32>;
var param_92: f32;
let _e407 = (*q_7);
param_91 = _e407;
let _e408 = (*r_3);
param_92 = _e408;
let _e409 = tiRnd_f((&param_91), (&param_92));
let _e410 = (*q_7);
let _e411 = (*up);
let _e413 = (*r_3);
let _e415 = tiHigh;
return max(_e409, (dot(_e410, _e411) - ((_e413 * 1.3f) * _e415)));
}
fn tiGoldA_f(p_15: ptr<function, vec2<f32>>) -> f32 {
var q_8: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: f32;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var phi_5605_: f32;
let _e454 = (*p_15);
param_93 = _e454;
param_94 = vec2<f32>(0.33f, 0.4f);
let _e455 = tiOn_f((&param_93), (&param_94));
q_8 = _e455;
let _e458 = given.uOwn[7i];
phi_5605_ = 0f;
if (_e458 > 0f) {
let _e460 = q_8;
param_95 = _e460;
let _e461 = tiRays_f((&param_95));
let _e464 = tiMask;
let _e467 = tiEdge;
let _e469 = (*p_15)[1u];
param_96 = (_e467 - _e469);
let _e471 = tiIn_f((&param_96));
phi_5605_ = (((_e458 * _e461.x) * (1f - _e464)) * _e471);
}
let _e474 = phi_5605_;
let _e475 = q_8;
let _e478 = tiGone;
let _e480 = tiBig;
param_97 = (((length(_e475) - 0.285f) + _e478) * _e480);
let _e482 = tiIn_f((&param_97));
let _e484 = q_8[1u];
let _e488 = q_8[0u];
let _e492 = tiGold;
param_98 = clamp(((0.5f + (_e484 * 1.6f)) + (_e488 * 0.6f)), 0f, 1f);
param_99 = (0.75f * _e492);
let _e494 = tiRamp_f((&param_98), (&param_99));
let _e497 = (*p_15);
param_100 = _e497;
param_101 = vec2<f32>(0.28f, 0.37f);
let _e498 = tiIn2_f((&param_100), (&param_101));
q_8 = _e498;
param_102 = _e498;
param_103 = 0.14f;
let _e499 = tiRnd_f((&param_102), (&param_103));
let _e500 = tiGone;
let _e502 = q_8[1u];
let _e506 = tiGold;
param_104 = clamp((0.9f - (_e502 * 3f)), 0f, 1f);
param_105 = (0.5f + (0.5f * _e506));
let _e509 = tiRamp_f((&param_104), (&param_105));
let _e510 = tiBig;
param_106 = ((_e499 + _e500) * _e510);
let _e512 = tiIn_f((&param_106));
let _e514 = (*p_15);
param_107 = _e514;
param_108 = vec2<f32>(-0.54f, 0f);
let _e515 = tiOn_f((&param_107), (&param_108));
q_8 = _e515;
param_109 = _e515;
param_110 = 0.15f;
param_111 = vec2<f32>(0f, -1f);
let _e516 = tiHalf_f((&param_109), (&param_110), (&param_111));
let _e517 = tiGone;
let _e519 = tiBig;
param_112 = ((_e516 + _e517) * _e519);
let _e521 = tiIn_f((&param_112));
let _e522 = q_8[1u];
param_113 = clamp((0.35f + (_e522 * 5f)), 0f, 1f);
let _e526 = tiGold;
param_114 = _e526;
let _e527 = tiRamp_f((&param_113), (&param_114));
let _e530 = (*p_15);
param_115 = _e530;
param_116 = vec2<f32>(-0.6f, 0.255f);
let _e531 = tiAt_f((&param_115), (&param_116));
q_8 = _e531;
let _e534 = tiBig;
param_117 = ((length(_e531) - 0.135f) * _e534);
let _e536 = tiIn_f((&param_117));
let _e537 = q_8[0u];
let _e541 = tiGold;
let _e543 = given.uMic;
param_118 = clamp((0.65f + (_e537 * 2.4f)), 0f, 1f);
param_119 = max(_e541, _e543);
let _e545 = tiRamp_f((&param_118), (&param_119));
let _e548 = (*p_15);
param_120 = _e548;
let _e549 = tiFruit_f((&param_120));
q_8 = _e549;
param_121 = _e549;
param_122 = 0.19f;
let _e550 = tiRnd_f((&param_121), (&param_122));
let _e551 = tiBig;
param_123 = (_e550 * _e551);
let _e553 = tiIn_f((&param_123));
let _e554 = q_8[0u];
let _e557 = q_8[1u];
param_124 = clamp(((0.45f + (_e554 * 2.4f)) - (_e557 * 1.2f)), 0f, 1f);
let _e561 = tiGold;
param_125 = _e561;
let _e562 = tiRamp_f((&param_124), (&param_125));
let _e565 = q_8;
param_126 = _e565;
param_127 = 0.19f;
let _e566 = tiHeart_f((&param_126), (&param_127));
param_128 = -0.5f;
let _e568 = rot_f((&param_128));
let _e569 = q_8;
let _e571 = (_e568 * (_e569 - vec2<f32>(0f, 0.215f)));
q_8 = _e571;
param_129 = (_e571 - vec2<f32>(0.13f, 0.02f));
param_130 = 0.12f;
param_131 = 0.045f;
let _e573 = tiLeaf_f((&param_129), (&param_130), (&param_131));
let _e574 = tiBig;
param_132 = (_e573 * _e574);
let _e576 = tiIn_f((&param_132));
param_133 = 0.75f;
let _e579 = rot_f((&param_133));
let _e580 = (*p_15);
param_134 = _e580;
param_135 = vec2<f32>(0.765f, 0.43f);
let _e581 = tiAt_f((&param_134), (&param_135));
let _e584 = ((_e579 * (_e581 - vec2<f32>(-0.005f, -0.03f))) + vec2<f32>(0.1f, 0f));
q_8 = _e584;
param_136 = _e584;
param_137 = 0.1f;
param_138 = 0.036f;
let _e585 = tiLeaf_f((&param_136), (&param_137), (&param_138));
let _e586 = tiGone;
let _e588 = tiBig;
param_139 = ((_e585 + _e586) * _e588);
let _e590 = tiIn_f((&param_139));
let _e593 = tiEdge;
let _e595 = (*p_15)[1u];
let _e597 = tiEdge;
let _e600 = ((_e593 - _e595) / (_e597 + 0.5f));
param_140 = (_e600 * -0.26f);
let _e603 = tiIn_f((&param_140));
param_141 = clamp((0.1f + (0.8f * _e600)), 0f, 1f);
let _e607 = tiGold;
param_142 = _e607;
let _e608 = tiRamp_f((&param_141), (&param_142));
let _e611 = tiHigh;
let _e612 = tiMask;
return max(max(max(max(max(max(max(mix(max(_e474, (_e482 * _e494)), _e509, _e512), (_e521 * _e527)), (_e536 * _e545)), (_e553 * _e562)), _e566), (_e576 * 0.9f)), (_e590 * 0.8f)), (((_e603 * _e608) * 0.85f) * (1f - (_e611 * _e612))));
}
fn tiCherry_f(k_2: ptr<function, f32>) -> vec2<f32> {
let _e404 = given.uTime;
let _e406 = (*k_2);
let _e411 = (*k_2);
let _e414 = tiWide;
let _e417 = (*k_2);
let _e420 = tiBig;
return vec2<f32>(((0.705f + (0.085f * _e411)) + ((0.006f * sin(((_e404 * 0.23f) + (_e406 * 1.3f)))) / _e414)), (0.43f - ((0.27f + (0.085f * _e417)) * _e420)));
}
fn tiRedA_f(p_16: ptr<function, vec2<f32>>) -> f32 {
var q_9: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: f32;
var phi_5601_: f32;
var phi_5603_: f32;
var phi_5602_: i32;
var local_6: f32;
var phi_5604_: f32;
var local_7: f32;
var local_8: f32;
let _e441 = (*p_16);
param_143 = _e441;
let _e442 = tiFruit_f((&param_143));
q_9 = _e442;
param_144 = _e442;
param_145 = 0.19f;
let _e443 = tiRnd_f((&param_144), (&param_145));
let _e444 = tiBig;
param_146 = (_e443 * _e444);
let _e446 = tiIn_f((&param_146));
let _e448 = q_9[0u];
let _e452 = q_9[1u];
param_147 = clamp(((0.52f + (_e448 * -1.7f)) + (_e452 * 1.7f)), 0f, 1f);
let _e456 = tiRed;
param_148 = _e456;
let _e457 = tiRamp_f((&param_147), (&param_148));
let _e459 = q_9;
param_149 = _e459;
param_150 = 0.19f;
let _e460 = tiHeart_f((&param_149), (&param_150));
let _e464 = max(0f, ((_e446 * _e457) * (1f - (0.85f * _e460))));
let _e467 = given.uOwn[7i];
phi_5601_ = _e464;
if (_e467 > 0f) {
let _e470 = (*p_16);
param_151 = _e470;
param_152 = vec2<f32>(0.33f, 0.4f);
let _e471 = tiOn_f((&param_151), (&param_152));
param_153 = _e471;
let _e472 = tiRays_f((&param_153));
let _e475 = tiMask;
let _e478 = tiEdge;
let _e480 = (*p_16)[1u];
param_154 = (_e478 - _e480);
let _e482 = tiIn_f((&param_154));
phi_5601_ = max(_e464, ((((_e467 * 0.9f) * _e472.y) * (1f - _e475)) * _e482));
}
let _e486 = phi_5601_;
let _e487 = (*p_16);
param_155 = _e487;
param_156 = vec2<f32>(0.2f, 0.48f);
let _e488 = tiIn2_f((&param_155), (&param_156));
q_9 = _e488;
param_157 = _e488;
param_158 = 0.105f;
let _e489 = tiRnd_f((&param_157), (&param_158));
let _e490 = tiGone;
let _e492 = tiBig;
param_159 = ((_e489 + _e490) * _e492);
let _e494 = tiIn_f((&param_159));
let _e495 = q_9[0u];
param_160 = clamp((0.5f + (_e495 * 4f)), 0f, 1f);
let _e499 = tiRed;
param_161 = _e499;
let _e500 = tiRamp_f((&param_160), (&param_161));
let _e504 = (*p_16);
param_162 = _e504;
param_163 = vec2<f32>(-0.54f, 0f);
let _e505 = tiOn_f((&param_162), (&param_163));
q_9 = _e505;
param_164 = _e505;
param_165 = 0.21f;
param_166 = vec2<f32>(0f, -1f);
let _e506 = tiHalf_f((&param_164), (&param_165), (&param_166));
let _e507 = tiGone;
let _e509 = tiBig;
param_167 = ((_e506 + _e507) * _e509);
let _e511 = tiIn_f((&param_167));
let _e512 = q_9[1u];
param_168 = clamp((1.05f - (_e512 * 4.3f)), 0f, 1f);
let _e516 = tiRed;
param_169 = _e516;
let _e517 = tiRamp_f((&param_168), (&param_169));
phi_5603_ = max(max(_e486, ((_e494 * _e500) * 0.8f)), (_e511 * _e517));
phi_5602_ = 0i;
loop {
let _e521 = phi_5603_;
let _e523 = phi_5602_;
local_6 = _e521;
local_8 = _e521;
if (_e523 < 2i) {
param_170 = f32(_e523);
let _e526 = tiCherry_f((&param_170));
let _e527 = (*p_16);
param_171 = _e527;
param_172 = _e526;
let _e528 = tiAt_f((&param_171), (&param_172));
q_9 = _e528;
let _e529 = length(_e528);
param_173 = _e528;
param_174 = 0.052f;
let _e530 = tiRnd_f((&param_173), (&param_174));
let _e531 = tiGone;
let _e533 = tiBig;
param_175 = ((_e530 + _e531) * _e533);
let _e535 = tiIn_f((&param_175));
let _e536 = q_9[0u];
let _e539 = q_9[1u];
param_176 = clamp(((0.65f + (_e536 * 6f)) - (_e539 * 5f)), 0f, 1f);
let _e543 = tiRed;
param_177 = _e543;
let _e544 = tiRamp_f((&param_176), (&param_177));
let _e546 = given.uHits;
let _e551 = (1f - _e546);
let _e558 = max(max(((_e529 - 0.09f) - (0.18f * _e551)), ((0.05f + (0.2f * _e551)) - _e529)), 0f);
local_7 = max(max(_e521, (_e535 * max(_e544, _e546))), ((_e546 * 0.6f) * exp(((_e558 * -20f) * (_e558 * 20f)))));
continue;
} else {
break;
}
continuing {
let _e612 = local_7;
phi_5603_ = _e612;
phi_5602_ = (_e523 + 1i);
}
}
let _e567 = tiEdge;
let _e569 = (*p_16)[1u];
let _e571 = tiEdge;
let _e574 = ((_e567 - _e569) / (_e571 + 0.47f));
let _e617 = local_8;
phi_5604_ = _e617;
if (_e574 > 0f) {
let _e577 = (*p_16)[0u];
let _e579 = tiPage[0u];
let _e582 = (((_e577 / _e579) * 0.5f) + 0.5f);
param_178 = vec2<f32>(_e582, clamp(_e574, 0f, 1f));
let _e585 = piece_f((&param_178));
let _e594 = tiPage[0u];
param_179 = (((0.24f - abs((fract((_e582 * 16f)) - 0.5f))) * _e594) * 0.125f);
let _e597 = tiIn_f((&param_179));
let _e599 = tiHigh;
let _e600 = tiMask;
let _e605 = local_6;
phi_5604_ = max(_e605, (((0.85f * clamp(_e585.w, 0f, 1f)) * _e597) * (1f - (_e599 * _e600))));
}
let _e608 = phi_5604_;
return _e608;
}
fn tiStem_f(q_10: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, bend: ptr<function, f32>, w_2: ptr<function, f32>) -> f32 {
var ab: vec2<f32>;
let _e408 = (*b);
let _e409 = (*a_1);
let _e410 = (_e408 - _e409);
ab = _e410;
let _e411 = (*q_10);
let _e412 = (*a_1);
let _e417 = clamp((dot((_e411 - _e412), _e410) / dot(_e410, _e410)), 0f, 1f);
let _e418 = (*a_1);
let _e422 = ab[1u];
let _e425 = ab[0u];
let _e427 = (*bend);
let _e434 = (*q_10);
let _e437 = (*w_2);
return ((length((_e434 - ((_e418 + (_e410 * _e417)) + ((((vec2<f32>(-(_e422), _e425) * _e427) * 4f) * _e417) * (1f - _e417))))) - (_e437 * (1f - (0.35f * _e417)))) * 0.9f);
}
fn tiStalks_f(p_17: ptr<function, vec2<f32>>) -> f32 {
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: f32;
var param_187: f32;
var param_188: vec2<f32>;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var param_192: f32;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: f32;
var param_197: f32;
let _e421 = (*p_17);
param_180 = _e421;
param_181 = vec2<f32>(0.12f, 0.2f);
let _e422 = tiOn_f((&param_180), (&param_181));
let _e423 = tiForm;
let _e427 = tiHigh;
let _e429 = ((0.009f * clamp((-2f * _e423), 0f, 1f)) * (1f - _e427));
let _e430 = (*p_17);
param_182 = _e430;
let _e431 = tiFruit_f((&param_182));
let _e432 = tiFew;
param_183 = _e431;
param_184 = mix(vec2<f32>(0.16f, -0.3f), vec2<f32>(0.03f, -0.25f), vec2(_e432));
param_185 = vec2<f32>(0f, -0.1f);
param_186 = 0.06f;
param_187 = _e429;
let _e435 = tiStem_f((&param_183), (&param_184), (&param_185), (&param_186), (&param_187));
param_188 = _e422;
param_189 = vec2<f32>(0f, 0f);
param_190 = vec2<f32>(0.1f, 0.4f);
param_191 = 0.05f;
param_192 = _e429;
let _e436 = tiStem_f((&param_188), (&param_189), (&param_190), (&param_191), (&param_192));
param_193 = _e422;
param_194 = vec2<f32>(0.02f, 0f);
param_195 = vec2<f32>(0.2f, 0.26f);
param_196 = -0.1f;
param_197 = _e429;
let _e437 = tiStem_f((&param_193), (&param_194), (&param_195), (&param_196), (&param_197));
let _e439 = tiGone;
return ((min(_e435, (min(_e436, _e437) + _e439)) + 0.01f) - _e429);
}
fn tiBowl_f(q_11: ptr<function, vec2<f32>>) -> f32 {
var e_3: vec2<f32>;
var phi_5590_: f32;
let _e405 = (*q_11)[0u];
let _e406 = tiForm;
let _e410 = tiHigh;
let _e416 = (*q_11)[1u];
let _e417 = vec2<f32>((_e405 * (1f + ((0.8f * max(-(_e406), 0f)) * (1f - _e410)))), _e416);
e_3 = _e417;
let _e418 = tiForm;
if (_e418 > 0f) {
let _e422 = e_3[0u];
let _e426 = e_3[1u];
let _e429 = e_3[1u];
let _e432 = tiForm;
phi_5590_ = (mix(length(_e417), max(((abs(_e422) * 0.62f) - (_e426 * 0.5f)), abs(_e429)), _e432) - 0.3f);
} else {
phi_5590_ = (length(_e417) - 0.3f);
}
let _e438 = phi_5590_;
let _e440 = e_3[1u];
let _e441 = tiHigh;
let _e446 = e_3[0u];
let _e449 = e_3[1u];
let _e454 = tiHigh;
let _e457 = tiGone;
return (min(max(_e438, (_e440 - (0.4f * _e441))), (max((abs(_e446) - 0.1f), (abs((_e449 + 0.298f)) - 0.017f)) + _e454)) + _e457);
}
fn tiBlueA_f(p_18: ptr<function, vec2<f32>>) -> f32 {
var q_12: vec2<f32>;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: vec2<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: vec2<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: f32;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: vec2<f32>;
var param_249: f32;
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
var phi_5596_: f32;
var phi_5591_: i32;
var phi_5593_: f32;
var phi_5592_: i32;
var local_9: f32;
var phi_5597_: f32;
var local_10: f32;
var phi_5598_: f32;
var phi_5600_: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
let _e466 = (*p_18);
param_198 = _e466;
param_199 = vec2<f32>(0.12f, 0.315f);
let _e467 = tiOn_f((&param_198), (&param_199));
q_12 = _e467;
param_200 = _e467;
let _e468 = tiBowl_f((&param_200));
let _e469 = tiBig;
param_201 = (_e468 * _e469);
let _e471 = tiIn_f((&param_201));
let _e473 = q_12[1u];
let _e477 = q_12[0u];
param_202 = clamp(((0.3f - (_e473 * 1.9f)) + (_e477 * 0.9f)), 0f, 1f);
let _e481 = tiBlue;
param_203 = _e481;
let _e482 = tiRamp_f((&param_202), (&param_203));
let _e485 = (*p_18);
param_204 = _e485;
param_205 = vec2<f32>(-0.6f, 0.255f);
let _e486 = tiAt_f((&param_204), (&param_205));
q_12 = _e486;
let _e490 = given.uTravel;
let _e500 = tiBig;
param_206 = (max((length(_e486) - 0.135f), (0.135f - length((_e486 - vec2<f32>((0.11f + (0.05f * sin((_e490 * 0.035f)))), 0.05f))))) * _e500);
let _e502 = tiIn_f((&param_206));
let _e503 = q_12[0u];
param_207 = clamp((0.65f - (_e503 * 3f)), 0f, 1f);
let _e507 = tiBlue;
param_208 = _e507;
let _e508 = tiRamp_f((&param_207), (&param_208));
let _e511 = (*p_18);
param_209 = _e511;
param_210 = vec2<f32>(0.6f, 0.105f);
let _e512 = tiOn_f((&param_209), (&param_210));
q_12 = _e512;
param_211 = _e512;
param_212 = 0.105f;
let _e513 = tiRnd_f((&param_211), (&param_212));
let _e514 = tiGone;
let _e516 = tiBig;
param_213 = ((_e513 + _e514) * _e516);
let _e518 = tiIn_f((&param_213));
let _e519 = q_12[1u];
let _e522 = q_12[0u];
param_214 = clamp(((0.55f - (_e519 * 4f)) + (_e522 * 2f)), 0f, 1f);
let _e526 = tiBlue;
param_215 = _e526;
let _e527 = tiRamp_f((&param_214), (&param_215));
param_216 = -0.5f;
let _e530 = rot_f((&param_216));
let _e531 = (*p_18);
param_217 = _e531;
let _e532 = tiFruit_f((&param_217));
let _e534 = (_e530 * (_e532 - vec2<f32>(0f, 0.215f)));
q_12 = _e534;
param_218 = (_e534 - vec2<f32>(0.13f, 0.02f));
param_219 = 0.12f;
param_220 = 0.045f;
let _e536 = tiLeaf_f((&param_218), (&param_219), (&param_220));
let _e537 = tiBig;
param_221 = (_e536 * _e537);
let _e539 = tiIn_f((&param_221));
let _e540 = q_12[0u];
param_222 = clamp((0.9f - (_e540 * 3.2f)), 0f, 1f);
let _e544 = tiBlue;
param_223 = _e544;
let _e545 = tiRamp_f((&param_222), (&param_223));
let _e548 = (*p_18);
param_224 = _e548;
param_225 = vec2<f32>(-0.54f, -0.02f);
let _e549 = tiOn_f((&param_224), (&param_225));
q_12 = _e549;
phi_5596_ = max(max(max(max(0f, (_e471 * _e482)), (_e502 * _e508)), (_e518 * _e527)), (_e539 * _e545));
phi_5591_ = 0i;
loop {
let _e551 = phi_5596_;
let _e553 = phi_5591_;
local_10 = _e551;
if (_e553 < 5i) {
let _e557 = tiHigh;
param_226 = ((f32(_e553) - 2f) * (0.56f + (0.7f * _e557)));
let _e561 = rot_f((&param_226));
let _e562 = q_12;
let _e566 = given.uKeys;
param_227 = ((_e561 * _e562) - vec2<f32>(0f, 0.115f)).yx;
param_228 = (0.02f + (0.012f * _e566));
param_229 = (0.0075f + (0.007f * _e566));
let _e572 = tiLeaf_f((&param_227), (&param_228), (&param_229));
let _e573 = tiGone;
let _e575 = tiBig;
param_230 = ((_e572 + _e573) * _e575);
let _e577 = tiIn_f((&param_230));
local_11 = max(_e551, (_e577 * mix(0.7f, 1f, _e566)));
continue;
} else {
break;
}
continuing {
let _e735 = local_11;
phi_5596_ = _e735;
phi_5591_ = (_e553 + 1i);
}
}
let _e582 = (*p_18);
param_231 = _e582;
let _e583 = tiFruit_f((&param_231));
let _e584 = (_e583 + vec2<f32>(0f, 0.385f));
q_12 = _e584;
param_232 = _e584;
param_233 = vec2<f32>(0f, 0.53f);
param_234 = vec2<f32>(0.03f, 0.655f);
param_235 = 0.1f;
param_236 = 0.008f;
let _e585 = tiStem_f((&param_232), (&param_233), (&param_234), (&param_235), (&param_236));
let _e586 = (*p_18);
param_237 = _e586;
param_238 = vec2<f32>(0.765f, 0.43f);
let _e587 = tiAt_f((&param_237), (&param_238));
q_12 = _e587;
phi_5593_ = _e585;
phi_5592_ = 0i;
loop {
let _e589 = phi_5593_;
let _e591 = phi_5592_;
local_9 = _e589;
local_13 = _e589;
if (_e591 < 2i) {
let _e593 = f32(_e591);
param_239 = _e593;
let _e594 = tiCherry_f((&param_239));
let _e596 = tiWide;
let _e597 = tiBig;
let _e599 = tiBig;
let _e605 = q_12;
param_240 = _e605;
param_241 = vec2<f32>(0f, 0f);
param_242 = ((_e594 - vec2<f32>(0.765f, 0.43f)) * vec2<f32>((_e596 / _e597), (1f / _e599)));
param_243 = (0.06f - (0.16f * _e593));
param_244 = 0.006f;
let _e606 = tiStem_f((&param_240), (&param_241), (&param_242), (&param_243), (&param_244));
let _e607 = tiGone;
local_12 = min(_e589, (_e606 + _e607));
continue;
} else {
break;
}
continuing {
let _e739 = local_12;
phi_5593_ = _e739;
phi_5592_ = (_e591 + 1i);
}
}
let _e611 = tiForm;
let _e744 = local_13;
phi_5597_ = _e744;
if (_e611 < 0f) {
let _e613 = (*p_18);
param_245 = _e613;
let _e614 = tiStalks_f((&param_245));
let _e616 = local_9;
phi_5597_ = min(_e616, _e614);
}
let _e619 = phi_5597_;
let _e620 = tiBig;
param_246 = (_e619 * _e620);
let _e622 = tiIn_f((&param_246));
let _e625 = local_10;
param_247 = 0.75f;
let _e627 = rot_f((&param_247));
let _e628 = q_12;
let _e631 = ((_e627 * (_e628 - vec2<f32>(-0.005f, -0.03f))) + vec2<f32>(0.1f, 0f));
q_12 = _e631;
param_248 = _e631;
param_249 = 0.1f;
param_250 = 0.036f;
let _e632 = tiLeaf_f((&param_248), (&param_249), (&param_250));
let _e633 = tiGone;
let _e635 = tiBig;
param_251 = ((_e632 + _e633) * _e635);
let _e637 = tiIn_f((&param_251));
let _e638 = q_12[0u];
param_252 = clamp((0.6f + (_e638 * 4f)), 0f, 1f);
let _e642 = tiBlue;
param_253 = _e642;
let _e643 = tiRamp_f((&param_252), (&param_253));
let _e645 = max(max(_e625, (_e622 * 0.97f)), (_e637 * _e643));
let _e647 = (*p_18)[0u];
let _e649 = tiPage[0u];
let _e653 = ((((_e647 / _e649) * 0.5f) + 0.5f) * 16f);
let _e654 = floor(_e653);
let _e655 = tiEdge;
let _e657 = (*p_18)[1u];
let _e659 = tiEdge;
let _e662 = ((_e655 - _e657) / (_e659 + 0.5f));
phi_5600_ = _e645;
if (_e662 > -0.02f) {
let _e668 = given.uBands[i32(clamp(_e654, 0f, 15f))];
let _e673 = tiPage[0u];
param_254 = (((abs(((_e653 - _e654) - 0.5f)) - 0.23f) * _e673) * 0.125f);
let _e676 = tiIn_f((&param_254));
let _e678 = (_e662 * -0.26f);
param_255 = _e678;
let _e679 = tiIn_f((&param_255));
let _e680 = (_e676 * _e679);
let _e683 = given.uOwn[6i];
phi_5598_ = _e680;
if (_e683 > 0f) {
let _e685 = (*p_18)[1u];
let _e686 = tiEdge;
let _e688 = tiPage[0u];
let _e691 = tiHigh;
let _e695 = ((((_e685 - _e686) / _e688) * 8f) * mix(2.4f, 1f, clamp((_e691 * 2f), 0f, 1f)));
let _e702 = tiPage[0u];
param_256 = (((abs(((_e695 - floor(_e695)) - 0.5f)) - 0.25f) * _e702) * 0.125f);
let _e705 = tiIn_f((&param_256));
param_257 = _e678;
let _e708 = tiIn_f((&param_257));
phi_5598_ = mix(_e680, (((0.5f * _e680) + (0.55f * _e705)) * _e708), _e683);
}
let _e712 = phi_5598_;
let _e713 = tiHigh;
let _e714 = tiMask;
let _e725 = tiBlue;
param_258 = clamp((1f - (_e662 / (0.55f + (0.9f * sqrt(clamp(_e668, 0f, 1f)))))), 0f, 1f);
param_259 = (0.35f + (0.65f * _e725));
let _e728 = tiRamp_f((&param_258), (&param_259));
phi_5600_ = max(_e645, ((_e712 * (1f - (_e713 * _e714))) * _e728));
}
let _e732 = phi_5600_;
return _e732;
}
fn tiPlates_f(p_19: ptr<function, vec2<f32>>, r_4: ptr<function, vec2<f32>>, g_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec2<f32>;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var phi_5766_: vec3<f32>;
let _e412 = given.uVar;
if (_e412 < 0.5f) {
let _e414 = (*p_19);
param_260 = _e414;
let _e415 = tiBlueA_f((&param_260));
let _e416 = (*r_4);
param_261 = _e416;
let _e417 = tiRedA_f((&param_261));
let _e418 = (*g_2);
param_262 = _e418;
let _e419 = tiGoldA_f((&param_262));
phi_5766_ = vec3<f32>(_e415, _e417, _e419);
} else {
let _e421 = (*p_19);
param_263 = _e421;
let _e422 = tiBlueB_f((&param_263));
let _e423 = (*r_4);
param_264 = _e423;
let _e424 = tiRedB_f((&param_264));
let _e425 = (*g_2);
param_265 = _e425;
let _e426 = tiGoldB_f((&param_265));
phi_5766_ = vec3<f32>(_e422, _e424, _e426);
}
let _e429 = phi_5766_;
return _e429;
}
fn tiThings_f(p_20: ptr<function, vec2<f32>>) -> f32 {
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: vec2<f32>;
var param_269: vec2<f32>;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: vec2<f32>;
var param_275: f32;
var param_276: vec2<f32>;
var param_277: vec2<f32>;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: vec2<f32>;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: vec2<f32>;
var param_285: vec2<f32>;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var param_288: vec2<f32>;
var param_289: f32;
let _e427 = (*p_20);
param_266 = _e427;
param_267 = vec2<f32>(0.12f, 0.315f);
let _e428 = tiOn_f((&param_266), (&param_267));
param_268 = _e428;
let _e429 = tiBowl_f((&param_268));
let _e430 = (*p_20);
param_269 = _e430;
param_270 = vec2<f32>(0.6f, 0.105f);
let _e431 = tiOn_f((&param_269), (&param_270));
param_271 = _e431;
param_272 = 0.105f;
let _e432 = tiRnd_f((&param_271), (&param_272));
let _e433 = tiGone;
let _e436 = (*p_20);
param_273 = _e436;
let _e437 = tiFruit_f((&param_273));
param_274 = _e437;
param_275 = 0.19f;
let _e438 = tiRnd_f((&param_274), (&param_275));
let _e440 = (*p_20);
param_276 = _e440;
param_277 = vec2<f32>(0.2f, 0.48f);
let _e441 = tiIn2_f((&param_276), (&param_277));
param_278 = _e441;
param_279 = 0.105f;
let _e442 = tiRnd_f((&param_278), (&param_279));
let _e443 = tiGone;
let _e446 = (*p_20);
param_280 = _e446;
param_281 = vec2<f32>(-0.54f, 0f);
let _e447 = tiOn_f((&param_280), (&param_281));
param_282 = _e447;
param_283 = 0.21f;
param_284 = vec2<f32>(0f, -1f);
let _e448 = tiHalf_f((&param_282), (&param_283), (&param_284));
let _e449 = tiGone;
let _e452 = (*p_20);
param_285 = _e452;
param_286 = vec2<f32>(0.33f, 0.4f);
let _e453 = tiOn_f((&param_285), (&param_286));
let _e456 = tiGone;
let _e459 = (*p_20);
param_287 = _e459;
param_288 = vec2<f32>(-0.6f, 0.255f);
let _e460 = tiAt_f((&param_287), (&param_288));
let _e464 = tiBig;
param_289 = (min(min(min(min(min(min(_e429, (_e432 + _e433)), _e438), (_e442 + _e443)), (_e448 + _e449)), ((length(_e453) - 0.285f) + _e456)), (length(_e460) - 0.135f)) * _e464);
let _e466 = tiIn_f((&param_289));
return _e466;
}
fn tiDot_f(p_21: ptr<function, vec2<f32>>, turn_1: ptr<function, f32>) -> f32 {
var q_13: vec2<f32>;
var param_290: f32;
let _e406 = (*turn_1);
param_290 = _e406;
let _e407 = rot_f((&param_290));
let _e408 = (*p_21);
q_13 = (((_e407 * _e408) * 38f) * 6.2831855f);
let _e413 = q_13[0u];
let _e416 = q_13[1u];
return clamp((0.5f + (0.27f * (cos(_e413) + cos(_e416)))), 0f, 1f);
}
fn tiLine_f(p_22: ptr<function, vec2<f32>>, k_3: ptr<function, f32>) -> f32 {
var q_14: vec2<f32>;
var param_291: f32;
var param_292: vec2<f32>;
var phi_5589_: f32;
let _e407 = (*k_3);
if (_e407 < 0.5f) {
phi_5589_ = 0f;
} else {
let _e409 = (*k_3);
phi_5589_ = select(0.62f, -0.5f, (_e409 < 1.5f));
}
let _e413 = phi_5589_;
param_291 = _e413;
let _e414 = rot_f((&param_291));
let _e415 = (*p_22);
let _e416 = (_e414 * _e415);
q_14 = _e416;
let _e418 = q_14[1u];
let _e421 = q_14[0u];
let _e423 = (*k_3);
let _e429 = (*k_3);
param_292 = ((_e416 * vec2<f32>(5f, 9f)) + vec2((_e429 * 9f)));
let _e433 = noise_f((&param_292));
return (0.08f + (0.84f * abs(((2f * fract((((_e418 * 50f) + (1.6f * sin(((_e421 * 5f) + _e423)))) + (2.2f * _e433)))) - 1f))));
}
fn tiGrain_f(p_23: ptr<function, vec2<f32>>, turn_2: ptr<function, f32>, cell: ptr<function, f32>) -> f32 {
var param_293: f32;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: vec2<f32>;
let _e409 = (*turn_2);
param_293 = _e409;
let _e410 = rot_f((&param_293));
let _e411 = (*p_23);
let _e413 = (*cell);
let _e416 = (*turn_2);
let _e419 = (((_e410 * _e411) / vec2(_e413)) + vec2((_e416 * 37f)));
param_294 = _e419;
let _e420 = noise_f((&param_294));
param_295 = 1.1f;
let _e422 = rot_f((&param_295));
param_296 = (((_e422 * _e419) * 1.9f) + vec2<f32>(11f, 11f));
let _e426 = noise_f((&param_296));
return smoothstep(0.13f, 0.87f, ((0.66f * _e420) + (0.34f * _e426)));
}
fn render_f(p_24: ptr<function, vec2<f32>>) -> vec3<f32> {
var sheet: vec2<f32>;
var cell9_: vec2<f32>;
var param_297: vec2<f32>;
var param_298: vec2<f32>;
var pR: vec2<f32>;
var pG: vec2<f32>;
var g_3: vec3<f32>;
var param_299: vec2<f32>;
var param_300: f32;
var param_301: f32;
var param_302: vec2<f32>;
var param_303: f32;
var param_304: f32;
var param_305: vec2<f32>;
var param_306: f32;
var param_307: f32;
var param_308: vec2<f32>;
var param_309: f32;
var param_310: vec2<f32>;
var param_311: f32;
var param_312: vec2<f32>;
var param_313: f32;
var param_314: vec2<f32>;
var param_315: f32;
var param_316: vec2<f32>;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: f32;
var param_320: vec2<f32>;
var t: vec3<f32>;
var param_321: vec2<f32>;
var param_322: vec2<f32>;
var param_323: vec2<f32>;
var param_324: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var r_5: vec3<f32>;
var param_327: vec2<f32>;
var param_328: vec2<f32>;
var param_329: vec2<f32>;
var param_330: f32;
var param_331: f32;
var q_15: vec2<f32>;
var param_332: f32;
var param_333: f32;
var param_334: vec2<f32>;
var param_335: f32;
var param_336: vec2<f32>;
var param_337: f32;
var param_338: f32;
var param_339: vec2<f32>;
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: vec2<f32>;
var ink: vec3<f32>;
var param_344: vec2<f32>;
var param_345: vec2<f32>;
var param_346: vec2<f32>;
var param_347: vec2<f32>;
var param_348: vec2<f32>;
var phi_5767_: f32;
var phi_5769_: vec2<f32>;
var phi_5768_: vec2<f32>;
var phi_5770_: vec3<f32>;
var phi_4220_: bool;
var phi_4221_: bool;
var phi_4271_: bool;
var phi_4335_: bool;
var phi_5777_: vec3<f32>;
var phi_5775_: vec3<f32>;
var phi_5773_: vec3<f32>;
var phi_5771_: f32;
var phi_5788_: vec3<f32>;
var phi_5785_: vec3<f32>;
var phi_5782_: vec3<f32>;
var phi_5778_: vec2<f32>;
var phi_5780_: vec3<f32>;
var phi_5790_: vec3<f32>;
let _e464 = (*p_24);
sheet = _e464;
tiSea = -0.07f;
let _e467 = given.uRes[1u];
tiPx = (0.75f / _e467);
let _e471 = given.uRes[0u];
let _e473 = ((0.5f * _e471) / _e467);
tiPage = (vec2<f32>(_e473, 0.5f) - vec2<f32>(0.03f, 0.03f));
tiWide = clamp((1f + (1.22f * (_e473 - 0.89f))), 0.24f, 1.3f);
let _e482 = given.uVar;
let _e483 = (_e482 < 0.5f);
tiBig = clamp((_e473 * 1.6129032f), select(0.62f, 0.5f, _e483), 1f);
let _e488 = given.uOwn[3i];
tiForm = _e488;
let _e491 = given.uOwn[5i];
tiHigh = max(_e491, 0f);
tiLow = max(-(_e491), 0f);
let _e497 = given.uOwn[4i];
tiFew = max(-(_e497), 0f);
let _e500 = max(_e497, 0f);
cell9_ = vec2<f32>(0f, 0f);
let _e501 = (_e500 > 0f);
if _e501 {
let _e503 = vec2<f32>((2f * _e473), 1f);
let _e505 = (1f + (2f * _e500));
let _e506 = (*p_24);
(*p_24) = (_e506 * _e505);
let _e508 = tiPx;
tiPx = (_e508 * _e505);
let _e510 = (*p_24);
let _e513 = floor(((_e510 / _e503) + vec2<f32>(0.5f, 0.5f)));
cell9_ = _e513;
let _e515 = (*p_24);
(*p_24) = (_e515 - (_e513 * _e503));
let _e518 = cell9_[0u];
let _e520 = cell9_[1u];
let _e521 = (_e518 + _e520);
if ((_e521 - (floor((_e521 / 2f)) * 2f)) > 0.5f) {
let _e528 = (*p_24)[0u];
(*p_24)[0u] = -(_e528);
let _e530 = tiForm;
let _e532 = cell9_;
param_297 = (_e532 + vec2<f32>(5f, 5f));
let _e534 = hash21_f((&param_297));
tiForm = (_e530 + ((_e500 * 0.9f) * select(1f, -1f, (_e534 < 0.5f))));
} else {
let _e539 = cell9_;
if any((_e539 != vec2<f32>(0f, 0f))) {
let _e542 = tiHigh;
let _e544 = cell9_;
param_298 = (_e544 + vec2<f32>(9f, 9f));
let _e546 = hash21_f((&param_298));
tiHigh = max(_e542, ((0.8f * _e500) * step(0.4f, _e546)));
}
}
let _e550 = tiForm;
tiForm = clamp(_e550, -1f, 1f);
}
let _e552 = tiFew;
tiGone = (0.42f * _e552);
let _e554 = tiHigh;
let _e556 = tiLow;
let _e559 = tiSea;
tiSea = (_e559 + ((0.26f * _e554) - (0.27f * _e556)));
if _e483 {
let _e561 = tiLow;
let _e564 = tiHigh;
phi_5767_ = ((1f + (0.3f * _e561)) - (0.1f * _e564));
} else {
phi_5767_ = 1f;
}
let _e568 = phi_5767_;
let _e569 = tiBig;
tiBig = (_e569 * _e568);
let _e571 = tiBig;
let _e572 = tiLow;
let _e575 = tiHigh;
tiDisc = (_e571 * ((1f + (0.45f * _e572)) - (0.25f * _e575)));
let _e579 = tiHigh;
let _e582 = tiLow;
tiEdge = ((-0.24f + (0.78f * _e579)) - (0.19f * _e582));
let _e585 = tiLow;
tiTab = (-0.24f - (0.19f * _e585));
let _e588 = tiHigh;
if (_e588 > 0f) {
tiLands = 5i;
}
let _e591 = given.uDrone;
let _e594 = given.uLow;
let _e599 = given.uEnergy;
let _e601 = (0.75f + (0.5f * _e599));
tiBlue = (clamp(((0.8f * _e591) + (0.25f * _e594)), 0f, 1f) * _e601);
let _e604 = given.uPhrase;
let _e607 = given.uMid;
let _e611 = given.uHits;
tiRed = (clamp((((0.9f * _e604) + (0.3f * _e607)) + (0.3f * _e611)), 0f, 1f) * _e601);
let _e617 = given.uPad;
let _e620 = given.uTexture;
let _e624 = given.uHigh;
tiGold = (clamp((((0.6f * _e617) + (0.5f * _e620)) + (0.2f * _e624)), 0f, 1f) * _e601);
let _e629 = tiBlue;
let _e632 = given.uTime;
tiBlue = clamp(((_e629 + 0.1f) + (0.1f * sin((_e632 * 0.29f)))), 0f, 1f);
let _e638 = tiRed;
tiRed = clamp(((_e638 + 0.1f) + (0.1f * sin(((_e632 * 0.23f) + 2.1f)))), 0f, 1f);
let _e646 = tiGold;
tiGold = clamp(((_e646 + 0.1f) + (0.1f * sin(((_e632 * 0.19f) + 4.2f)))), 0f, 1f);
let _e660 = given.uSpace;
let _e662 = ((0.5f + (0.4f * _e594)) + (0.4f * _e660));
let _e667 = ((vec2<f32>(0.003f, -0.0018f) * _e662) + ((vec2<f32>(1.2f, 0.8f) / vec2(_e467)) * ((4f * _e611) * (1f - _e611))));
let _e668 = (vec2<f32>(-0.0022f, -0.0024f) * _e662);
let _e671 = given.uOwn[1i];
let _e672 = (_e671 < 0f);
phi_5769_ = _e668;
phi_5768_ = _e667;
if _e672 {
phi_5769_ = (_e668 - (vec2<f32>(-0.014f, -0.015f) * _e671));
phi_5768_ = (_e667 - (vec2<f32>(0.02f, -0.011f) * _e671));
}
let _e678 = phi_5769_;
let _e680 = phi_5768_;
let _e681 = (*p_24);
let _e682 = (_e681 - _e680);
pR = _e682;
let _e683 = (*p_24);
let _e684 = (_e683 - _e678);
pG = _e684;
let _e686 = max((1.6f / _e467), 0.003030303f);
let _e688 = given.uTone;
let _e689 = mix(0.2f, 0.08f, _e688);
param_299 = _e464;
param_300 = 0.35f;
param_301 = _e686;
let _e690 = tiGrain_f((&param_299), (&param_300), (&param_301));
let _e691 = (_e464 - _e680);
param_302 = _e691;
param_303 = 1.27f;
param_304 = _e686;
let _e692 = tiGrain_f((&param_302), (&param_303), (&param_304));
let _e693 = (_e464 - _e678);
param_305 = _e693;
param_306 = 2.2f;
param_307 = _e686;
let _e694 = tiGrain_f((&param_305), (&param_306), (&param_307));
g_3 = vec3<f32>(_e690, _e692, _e694);
let _e698 = given.uOwn[2i];
if (_e698 != 0f) {
let _e700 = g_3;
if (_e698 > 0f) {
param_308 = _e464;
param_309 = 0f;
let _e702 = tiLine_f((&param_308), (&param_309));
param_310 = _e691;
param_311 = 1f;
let _e703 = tiLine_f((&param_310), (&param_311));
param_312 = _e693;
param_313 = 2f;
let _e704 = tiLine_f((&param_312), (&param_313));
phi_5770_ = vec3<f32>(_e702, _e703, _e704);
} else {
param_314 = _e464;
param_315 = 0.26f;
let _e706 = tiDot_f((&param_314), (&param_315));
param_316 = _e691;
param_317 = 1.31f;
let _e707 = tiDot_f((&param_316), (&param_317));
param_318 = _e693;
param_319 = 0f;
let _e708 = tiDot_f((&param_318), (&param_319));
phi_5770_ = vec3<f32>(_e706, _e707, _e708);
}
let _e711 = phi_5770_;
g_3 = mix(_e700, _e711, vec3(abs(_e698)));
}
let _e717 = given.uOwn[6i];
let _e719 = max(-(_e717), 0f);
let _e720 = tiEdge;
let _e721 = tiSea;
let _e722 = select(_e721, _e720, _e483);
phi_4221_ = _e483;
if _e483 {
let _e723 = tiHigh;
let _e724 = (_e723 > 0f);
phi_4220_ = _e724;
if !(_e724) {
let _e728 = given.uOwn[7i];
phi_4220_ = (_e728 > 0f);
}
let _e731 = phi_4220_;
phi_4221_ = _e731;
}
let _e733 = phi_4221_;
if _e733 {
let _e734 = (*p_24);
param_320 = _e734;
let _e735 = tiThings_f((&param_320));
tiMask = _e735;
}
let _e736 = (*p_24);
param_321 = _e736;
param_322 = _e682;
param_323 = _e684;
let _e737 = tiPlates_f((&param_321), (&param_322), (&param_323));
t = _e737;
let _e738 = tiHigh;
if (_e483 && (_e738 > 0f)) {
let _e742 = t[0u];
let _e743 = tiHigh;
let _e745 = tiMask;
let _e748 = (*p_24);
let _e749 = tiBig;
param_324 = (_e748 + (vec2<f32>(-0.028f, 0.034f) * _e749));
let _e752 = tiThings_f((&param_324));
t[0u] = max(_e742, (((_e743 * 0.8f) * (1f - _e745)) * _e752));
}
let _e755 = (_e719 > 0f);
phi_4271_ = _e755;
if _e755 {
let _e757 = (*p_24)[1u];
phi_4271_ = (_e757 < (_e722 + 0.004f));
}
let _e761 = phi_4271_;
if _e761 {
let _e763 = (*p_24)[1u];
let _e767 = clamp(((_e722 - _e763) / (_e722 + 0.5f)), 0f, 1f);
let _e771 = (*p_24)[0u];
let _e785 = (*p_24)[1u];
let _e789 = (*p_24);
param_325 = (_e789 * 4f);
let _e791 = noise_f((&param_325));
let _e795 = (vec2<f32>((0.004f + (0.02f * _e767)), 0f) * sin((((_e785 * 60f) + (_e632 * 0.3f)) + (2f * _e791))));
let _e797 = vec2<f32>(0f, (2f * _e722));
phi_4335_ = _e483;
if _e483 {
let _e800 = given.uOwn[7i];
phi_4335_ = (_e800 > 0f);
}
let _e803 = phi_4335_;
if _e803 {
let _e804 = (*p_24);
param_326 = (((_e804 * vec2<f32>(1f, -1f)) + _e797) + _e795);
let _e808 = tiThings_f((&param_326));
tiMask = _e808;
}
let _e809 = (*p_24);
param_327 = (((_e809 * vec2<f32>(1f, -1f)) + _e797) + _e795);
param_328 = (((_e682 * vec2<f32>(1f, -1f)) + _e797) + _e795);
param_329 = (((_e684 * vec2<f32>(1f, -1f)) + _e797) + _e795);
let _e819 = tiPlates_f((&param_327), (&param_328), (&param_329));
r_5 = _e819;
let _e821 = (*p_24)[0u];
let _e823 = tiPage[0u];
param_330 = (((_e821 / _e823) * 0.5f) + 0.5f);
let _e827 = band_f((&param_330));
let _e833 = r_5;
r_5 = (_e833 * (1f - (smoothstep(0.75f, 0.95f, abs(((2f * fract(((9f * sqrt(_e767)) + (0.1f * sin(((_e771 * 5f) + (_e632 * 0.1f))))))) - 1f))) * (0.35f + (0.65f * clamp(_e827, 0f, 1f))))));
let _e836 = r_5[0u];
let _e837 = tiBlue;
r_5[0u] = max(_e836, (0.1f + (((0.5f * _e837) * _e767) * _e767)));
let _e843 = t;
let _e844 = r_5;
let _e845 = (*p_24)[1u];
param_331 = (_e845 - _e722);
let _e847 = tiIn_f((&param_331));
t = mix(_e843, _e844, vec3((_e719 * _e847)));
}
let _e853 = given.uOwn[7i];
if (_e853 < 0f) {
param_332 = -0.2f;
let _e855 = rot_f((&param_332));
let _e856 = (*p_24);
q_15 = ((_e855 * _e856) * vec2<f32>(34f, 4f));
let _e860 = q_15[0u];
let _e861 = floor(_e860);
param_333 = (_e861 + 3f);
let _e863 = hash11_f((&param_333));
let _e865 = q_15[1u];
let _e871 = ((_e865 + (_e863 * 17f)) + (_e632 * (0.3f + (0.25f * _e863))));
let _e872 = floor(_e871);
param_334 = vec2<f32>(_e861, _e872);
let _e874 = hash21_f((&param_334));
let _e875 = -(_e853);
let _e878 = q_15[0u];
param_335 = ((abs(((_e878 - _e861) - 0.5f)) - 0.085f) * 0.029411765f);
let _e884 = tiIn_f((&param_335));
let _e886 = (_e871 - _e872);
let _e891 = (0.6f * fract((_e874 * 7f)));
let _e896 = ((((_e875 * step(0.35f, _e874)) * _e884) * smoothstep(0f, 0.05f, _e886)) * (1f - smoothstep((0.3f + _e891), (0.35f + _e891), _e886)));
let _e898 = t[0u];
let _e900 = (*p_24)[1u];
let _e902 = (*p_24);
let _e905 = given.uTravel;
param_336 = ((_e902 * vec2<f32>(3f, 5f)) + (vec2<f32>(0.03f, 0f) * _e905));
let _e908 = noise_f((&param_336));
param_337 = clamp((((_e900 - 0.26f) + (0.14f * _e908)) * 3.4f), 0f, 1f);
param_338 = 0.8f;
let _e913 = tiRamp_f((&param_337), (&param_338));
let _e916 = t[1u];
let _e918 = t[2u];
t[0u] = max(_e898, ((_e875 * _e913) * (1f - (0.6f * max(_e916, _e918)))));
let _e924 = t[0u];
let _e928 = t[0u];
t[0u] = (_e928 + (_e896 * (0.85f - (1.7f * _e924))));
let _e931 = t;
let _e933 = (_e931.yz * (1f - _e896));
t[1u] = _e933.x;
t[2u] = _e933.y;
}
if _e672 {
let _e936 = t;
param_339 = (_e464 * 70f);
let _e938 = noise_f((&param_339));
t = mix(_e936, (vec3<f32>(0.04f, 0.04f, 0.04f) + (smoothstep(vec3<f32>(0.36f, 0.36f, 0.36f), vec3<f32>(0.42f, 0.42f, 0.42f), (_e936 + ((vec3(_e938) - vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.05f))) * 0.94f)), vec3(-(_e671)));
}
let _e950 = (*p_24)[0u];
let _e953 = tiPage[0u];
let _e956 = (*p_24)[1u];
let _e959 = tiPage[1u];
param_340 = max((abs(_e950) - _e953), (abs(_e956) - _e959));
let _e962 = tiIn_f((&param_340));
let _e964 = t[0u];
t[0u] = (_e964 * _e962);
let _e967 = pR[0u];
let _e969 = tiPage[0u];
let _e972 = pR[1u];
let _e974 = tiPage[1u];
param_341 = max((abs(_e967) - _e969), (abs(_e972) - _e974));
let _e977 = tiIn_f((&param_341));
let _e979 = t[1u];
t[1u] = (_e979 * _e977);
let _e982 = pG[0u];
let _e984 = tiPage[0u];
let _e987 = pG[1u];
let _e989 = tiPage[1u];
param_342 = max((abs(_e982) - _e984), (abs(_e987) - _e989));
let _e992 = tiIn_f((&param_342));
let _e994 = t[2u];
t[2u] = (_e994 * _e992);
param_343 = ((_e464 * vec2<f32>(3f, 7f)) + vec2<f32>(3f, 3f));
let _e998 = noise_f((&param_343));
let _e1001 = t;
let _e1002 = (_e1001 * (0.93f + (0.1f * _e998)));
t = _e1002;
let _e1007 = vec3(_e689);
let _e1009 = g_3;
ink = smoothstep(vec3(-(_e689)), _e1007, (((_e1002 * (1f + (2f * _e689))) - _e1007) - _e1009));
let _e1015 = given.uKind[0i];
let _e1016 = mix(vec3<f32>(0.13f, 0.36f, 0.62f), _e1015, vec3<f32>(0.15f, 0.15f, 0.15f));
let _e1019 = given.uKind[4i];
let _e1020 = mix(vec3<f32>(1f, 0.3f, 0.25f), _e1019, vec3<f32>(0.12f, 0.12f, 0.12f));
let _e1023 = given.uKind[2i];
let _e1024 = mix(vec3<f32>(1f, 0.81f, 0.2f), _e1023, vec3<f32>(0.12f, 0.12f, 0.12f));
phi_5777_ = _e1024;
phi_5775_ = _e1020;
phi_5773_ = _e1016;
if (_e671 > 0f) {
let _e1026 = vec3(_e671);
let _e1030 = given.uKind[3i];
let _e1034 = given.uKind[1i];
phi_5777_ = mix(_e1024, _e1034, _e1026);
phi_5775_ = mix(_e1020, _e1030, _e1026);
phi_5773_ = mix(_e1016, _e1015, _e1026);
}
let _e1037 = phi_5777_;
let _e1039 = phi_5775_;
let _e1041 = phi_5773_;
phi_5788_ = _e1037;
phi_5785_ = _e1039;
phi_5782_ = _e1041;
if _e501 {
let _e1042 = cell9_;
param_344 = (_e1042 + vec2<f32>(2f, 2f));
let _e1044 = hash21_f((&param_344));
let _e1045 = cell9_;
if all((_e1045 == vec2<f32>(0f, 0f))) {
phi_5771_ = 0f;
} else {
phi_5771_ = (_e500 * step(0.45f, _e1044));
}
let _e1051 = phi_5771_;
let _e1053 = vec3(step(0.75f, _e1044));
let _e1055 = vec3(_e1051);
phi_5788_ = mix(_e1037, mix(_e1039, _e1037, _e1053), _e1055);
phi_5785_ = mix(_e1039, mix(_e1037, _e1041, _e1053), _e1055);
phi_5782_ = mix(_e1041, mix(_e1041, _e1039, _e1053), _e1055);
}
let _e1062 = phi_5788_;
let _e1064 = phi_5785_;
let _e1066 = phi_5782_;
let _e1069 = given.uOwn[0i];
phi_5780_ = vec3<f32>(0.955f, 0.932f, 0.88f);
if (_e1069 < 0f) {
let _e1072 = sheet[1u];
let _e1076 = g_3[0u];
if _e483 {
let _e1081 = (*p_24);
param_345 = _e1081;
param_346 = vec2<f32>(-0.6f, 0.255f);
let _e1082 = tiAt_f((&param_345), (&param_346));
phi_5778_ = (_e1082 * vec2<f32>(7.4074073f, 7.4074073f));
} else {
let _e1084 = (*p_24);
let _e1085 = tiSun_f();
let _e1087 = tiDisc;
phi_5778_ = (((_e1084 - _e1085) / vec2(_e1087)) * vec2<f32>(3.816794f, 3.816794f));
}
let _e1092 = phi_5778_;
let _e1095 = given.uKind[1i];
let _e1105 = g_3[1u];
phi_5780_ = mix(vec3<f32>(0.955f, 0.932f, 0.88f), (vec3<f32>(0.25f, 0.25f, 0.25f) + (mix(_e1095, _e1023, vec3(clamp(((0.5f - (1.1f * _e1072)) + (0.1f * (_e1076 - 0.5f))), 0f, 1f))) * 0.75f)), vec3(((_e1069 * -0.92f) * smoothstep(-0.03f, 0.03f, ((length(_e1092) - 1f) + (0.04f * (_e1105 - 0.5f)))))));
}
let _e1114 = phi_5780_;
let _e1115 = (_e464 * 190f);
param_347 = _e1115;
let _e1116 = noise_f((&param_347));
let _e1121 = given.uCue;
let _e1123 = (1.5f * (1f - _e1121));
let _e1126 = sheet[1u];
let _e1128 = g_3[0u];
let _e1133 = sheet[0u];
let _e1137 = ((_e1126 + (0.05f * (_e1128 - 0.5f))) + (0.02f * sin((_e1133 * 3f))));
let _e1148 = vec3(((smoothstep((0.27f - _e1123), (0.36f - _e1123), _e1137) * (1f - smoothstep((0.81f - _e1123), (1.11f - _e1123), _e1137))) * clamp((_e1121 * 5f), 0f, 1f)));
let _e1149 = mix(_e1066, _e1064, _e1148);
let _e1150 = mix(_e1064, _e1062, _e1148);
let _e1151 = mix(_e1062, _e1066, _e1148);
let _e1153 = ink[0u];
let _e1159 = ink[1u];
let _e1165 = ink[2u];
let _e1169 = ((((_e1114 * (0.985f + (0.03f * _e1116))) * mix(vec3<f32>(1f, 1f, 1f), _e1149, vec3((_e1153 * 0.97f)))) * mix(vec3<f32>(1f, 1f, 1f), _e1150, vec3((_e1159 * 0.97f)))) * mix(vec3<f32>(1f, 1f, 1f), _e1151, vec3((_e1165 * 0.97f))));
phi_5790_ = _e1169;
if (_e1069 > 0f) {
param_348 = _e1115;
let _e1171 = noise_f((&param_348));
let _e1176 = ink[0u];
let _e1183 = ink[1u];
let _e1188 = ink[2u];
phi_5790_ = mix(_e1169, (vec3<f32>(1f, 1f, 1f) - ((((vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.045f, 0.047f, 0.056f) * (0.8f + (0.4f * _e1171)))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e1149 * 0.95f)) * (_e1176 * 0.97f)))) * (vec3<f32>(1f, 1f, 1f) - (_e1150 * (_e1183 * 0.95f)))) * (vec3<f32>(1f, 1f, 1f) - (_e1151 * (_e1188 * 0.9f))))), vec3(_e1069));
}
let _e1197 = phi_5790_;
return _e1197;
}
fn worldStand_f(p_25: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_349: f32;
var phi_5791_: f32;
let _e406 = given.uStand[0u];
param_349 = _e406;
let _e407 = rot_f((&param_349));
let _e408 = (*p_25);
(*p_25) = (_e407 * _e408);
let _e412 = given.uBend[0u];
if (_e412 > 1.5f) {
let _e414 = (6.2831855f / _e412);
let _e415 = (*p_25);
let _e416 = length(_e415);
if (_e416 > 0.00001f) {
let _e419 = (*p_25)[1u];
let _e421 = (*p_25)[0u];
phi_5791_ = atan2(_e419, _e421);
} else {
phi_5791_ = 0f;
}
let _e424 = phi_5791_;
let _e431 = abs(((_e424 - (floor((_e424 / _e414)) * _e414)) - (3.1415927f / _e412)));
(*p_25) = (vec2<f32>(cos(_e431), sin(_e431)) * _e416);
}
let _e438 = given.uBend[1u];
let _e440 = (*p_25);
let _e441 = (*p_25);
let _e446 = (*p_25);
(*p_25) = (_e446 * max(0.2f, (1f + ((0.55f * _e438) * dot(_e440, _e441)))));
let _e450 = given.uBend[2u];
let _e453 = (*p_25)[1u];
let _e456 = given.uTime;
let _e460 = (*p_25)[1u];
let _e468 = (*p_25)[0u];
let _e473 = (*p_25)[0u];
let _e482 = (*p_25);
(*p_25) = (_e482 + (vec2<f32>((sin(((_e453 * 9f) + (_e456 * 0.53f))) + (0.6f * sin(((_e460 * 21f) - (_e456 * 0.71f))))), (sin(((_e468 * 8f) - (_e456 * 0.47f))) + (0.6f * sin(((_e473 * 19f) + (_e456 * 0.67f)))))) * (0.02f * _e450)));
let _e484 = (*p_25);
let _e487 = given.uStand[3u];
let _e491 = given.uStand;
return ((_e484 / vec2(_e487)) + _e491.yz);
}
fn main_1() {
var param_350: vec2<f32>;
var param_351: vec2<f32>;
var param_352: vec3<f32>;
var param_353: vec2<f32>;
var param_354: vec3<f32>;
var param_355: f32;
var param_356: vec3<f32>;
var param_357: vec2<f32>;
var phi_5581_: vec2<f32>;
var phi_5582_: vec3<f32>;
tiEdge = -0.24f;
tiTab = -0.24f;
tiLands = 4i;
let _e411 = gl_FragCoord_1[0u];
let _e414 = given.uRes[1u];
let _e416 = gl_FragCoord_1[1u];
let _e418 = gl_FragCoord_1;
let _e423 = vec4<f32>(_e411, (_e414 - _e416), _e418.z, _e418.w).xy;
let _e425 = given.uRes;
let _e429 = ((_e423 - (_e425 * 0.5f)) / vec2(_e414));
let _e431 = given.uSize;
let _e434 = (_e429 / vec2((0.5f + _e431)));
let _e436 = given.uWorld;
let _e437 = (_e436 > 0.5f);
phi_5581_ = _e434;
if _e437 {
param_350 = _e434;
let _e438 = worldStand_f((&param_350));
phi_5581_ = _e438;
}
let _e440 = phi_5581_;
param_351 = _e440;
let _e441 = render_f((&param_351));
let _e442 = max(_e441, vec3<f32>(0f, 0f, 0f));
phi_5582_ = _e442;
if _e437 {
param_352 = _e442;
param_353 = _e429;
let _e443 = worldColour_f((&param_352), (&param_353));
phi_5582_ = _e443;
}
let _e445 = phi_5582_;
param_354 = _e445;
let _e447 = given.uHue;
param_355 = _e447;
let _e448 = hueShift_f((&param_354), (&param_355));
param_356 = _e448;
let _e449 = grade_f((&param_356));
let _e451 = given.uTime;
param_357 = (_e423 + vec2((fract(_e451) * 91.7f)));
let _e456 = hash21_f((&param_357));
let _e461 = clamp((_e449 + vec3(((_e456 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e461.x, _e461.y, _e461.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
