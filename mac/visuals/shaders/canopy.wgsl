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
var<private> cEdge: f32;
var<private> cP: vec2<f32>;
var<private> cPx: f32;
var<private> cHole: vec2<f32>;
var<private> cPower: f32;
var<private> cReach: f32;
var<private> cT: f32;
var<private> cSd: f32;
var<private> cSky: vec3<f32>;
var<private> cCol: vec3<f32>;
var<private> cNear: f32;
var<private> cSun: vec2<f32>;
var<private> fGlow: f32;
var<private> fPower: f32;
var<private> fLight: vec3<f32>;
var<private> fMist: vec3<f32>;
var<private> fCol: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e400 = (*p);
(*p) = fract((_e400 * vec2<f32>(105.354f, 406.228f)));
let _e403 = (*p);
let _e404 = (*p);
let _e407 = (*p);
(*p) = (_e407 + vec2(dot(_e403, (_e404 + vec2<f32>(47.04f, 47.04f)))));
let _e411 = (*p)[0u];
let _e413 = (*p)[1u];
return fract((_e411 * _e413));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e400 = (*c);
let _e408 = (*c)[2u];
let _e412 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e400.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e412)) * _e408);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e402 = (*c_1);
let _e407 = (*c_1);
let _e413 = (*c_1)[2u];
let _e415 = (*c_1)[1u];
let _e418 = mix(vec4<f32>(_e402.z, _e402.y, -1f, 0.6666667f), vec4<f32>(_e407.y, _e407.z, 0f, -0.33333334f), vec4(step(_e413, _e415)));
q = _e418;
let _e421 = (*c_1)[0u];
let _e426 = (*c_1)[0u];
let _e431 = q[0u];
let _e432 = (*c_1)[0u];
r = mix(vec4<f32>(_e418.x, _e418.y, _e418.w, _e421), vec4<f32>(_e426, _e418.y, _e418.z, _e418.x), vec4(step(_e431, _e432)));
let _e437 = r[0u];
let _e439 = r[3u];
let _e441 = r[1u];
let _e443 = (_e437 - min(_e439, _e441));
let _e445 = r[2u];
let _e446 = r[3u];
let _e447 = r[1u];
let _e454 = r[0u];
let _e457 = r[0u];
return vec3<f32>(abs((_e445 + ((_e446 - _e447) / ((6f * _e443) + 0.000001f)))), (_e443 / (_e454 + 0.000001f)), _e457);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4911_: bool;
let _e404 = given.uCalm;
let _e405 = (_e404 <= 0f);
phi_4911_ = _e405;
if _e405 {
let _e407 = given.uPull;
phi_4911_ = (_e407 <= 0f);
}
let _e410 = phi_4911_;
if _e410 {
let _e411 = (*c_2);
return _e411;
}
let _e412 = (*c_2);
param = _e412;
let _e413 = gradeToHsv_f((&param));
h = _e413;
let _e415 = given.uArcMid;
let _e417 = given.uArcWide;
let _e419 = h[0u];
let _e427 = h[1u];
let _e430 = h[2u];
param_1 = vec3<f32>(fract((_e415 + (_e417 * sin((6.2831855f * (_e419 - 0.32f)))))), (_e427 * 0.9f), _e430);
let _e432 = gradeToRgb_f((&param_1));
let _e433 = (*c_2);
let _e435 = given.uPull;
(*c_2) = mix(_e433, _e432, vec3(_e435));
let _e438 = (*c_2);
let _e440 = (*c_2);
(*c_2) = mix(_e440, vec3(dot(_e438, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e404));
let _e444 = min(_e404, 0.5f);
let _e445 = (*c_2);
return ((_e445 * (1f - (0.2f * _e444))) + vec3((0.024f * _e444)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e401 = (*turn);
let _e402 = (_e401 * 6.2831855f);
let _e403 = cos(_e402);
let _e404 = (*c_3);
let _e406 = (*c_3);
let _e411 = (*c_3);
return (((_e404 * _e403) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e406) * sin(_e402))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e411)) * (1f - _e403)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e400 = (*c_4);
return dot(_e400, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5224_: f32;
var phi_5225_: vec3<f32>;
var phi_5226_: f32;
let _e404 = (*c_5);
let _e408 = given.uTouch[0u];
(*c_5) = (min(_e404, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e408)));
let _e412 = (*c_5);
let _e415 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e412, vec3((1f + (select(1.1f, 0.7f, (_e415 < 0f)) * _e415)))), vec3<f32>(0f, 0f, 0f));
let _e423 = (*c_5);
param_2 = _e423;
let _e424 = worldLight_f((&param_2));
let _e427 = given.uTouch[3u];
phi_5224_ = _e424;
if (_e427 > 0f) {
let _e429 = (*c_5);
(*c_5) = max((_e429 + vec3((_e427 * (1f - (2f * min(_e424, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e437 = (*c_5);
param_3 = _e437;
let _e438 = worldLight_f((&param_3));
phi_5224_ = _e438;
}
let _e440 = phi_5224_;
let _e442 = given.uToned;
if (_e442 > 0f) {
let _e444 = clamp(_e440, 0f, 1f);
if (_e444 < 0.5f) {
let _e448 = given.uTones[0i];
let _e451 = given.uTones[1i];
phi_5225_ = mix(_e448, _e451, vec3(smoothstep(0f, 0.5f, _e444)));
} else {
let _e457 = given.uTones[1i];
let _e460 = given.uTones[2i];
phi_5225_ = mix(_e457, _e460, vec3(smoothstep(0.5f, 1f, _e444)));
}
let _e465 = phi_5225_;
let _e466 = (*c_5);
(*c_5) = mix(_e466, _e465, vec3(_e442));
}
let _e469 = (*c_5);
param_4 = _e469;
let _e470 = worldLight_f((&param_4));
let _e472 = (*c_5);
let _e475 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e470), _e472, vec3((1f + (select(1.2f, 1f, (_e475 < 0f)) * _e475)))), vec3<f32>(0f, 0f, 0f));
let _e485 = given.uMist[3u];
if (_e485 > 0f) {
let _e488 = (*p_1)[1u];
let _e490 = clamp((0.5f + _e488), 0f, 1f);
let _e492 = given.uMistFrom;
if (_e492 < 0f) {
phi_5226_ = mix(1f, (1f - _e490), -(_e492));
} else {
phi_5226_ = mix(1f, _e490, _e492);
}
let _e499 = phi_5226_;
let _e500 = (*c_5);
let _e502 = given.uMist;
(*c_5) = mix(_e500, _e502.xyz, vec3(clamp((_e485 * mix(1f, (1.4f * _e499), abs(_e492))), 0f, 1f)));
}
let _e511 = (*c_5);
let _e513 = given.uEdge;
let _e514 = (*p_1);
return (_e511 * (1f - (_e513 * smoothstep(0.3f, 1.05f, length((_e514 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e400 = (*light);
(*light) = max(_e400, vec3<f32>(0f, 0f, 0f));
let _e402 = (*light);
let _e403 = (*light);
let _e407 = (*light);
(*light) = ((_e402 * (vec3<f32>(1f, 1f, 1f) + (_e403 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e407));
let _e410 = (*light);
return pow(_e410, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e400 = (*a);
let _e401 = cos(_e400);
let _e402 = (*a);
let _e403 = sin(_e402);
return mat2x2<f32>(vec2<f32>(_e401, -(_e403)), vec2<f32>(_e403, _e401));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e402 = (*p_2);
param_5 = _e402;
let _e403 = hash21_f((&param_5));
let _e404 = (*p_2);
param_6 = ((_e404 + vec2(_e403)) + vec2<f32>(17.3f, 17.3f));
let _e408 = hash21_f((&param_6));
return vec2<f32>(_e403, _e408);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e400 = (*n);
return fract((sin((_e400 * 127.1f)) * 43758.547f));
}
fn cFall_f(c0_: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, px: ptr<function, f32>, lit: ptr<function, f32>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_7: f32;
var h_1: vec2<f32>;
var param_8: vec2<f32>;
var d: vec2<f32>;
var param_9: f32;
var phi_5093_: f32;
var phi_5090_: i32;
var phi_5094_: f32;
var phi_5097_: f32;
var phi_5091_: vec3<f32>;
var local: f32;
var local_1: f32;
let _e411 = given.uOwn[6i];
if (_e411 == 0f) {
let _e413 = (*c0_);
return _e413;
}
phi_5093_ = 0f;
phi_5090_ = 0i;
loop {
let _e415 = phi_5093_;
let _e417 = phi_5090_;
local = _e415;
if (_e417 < 3i) {
let _e419 = f32(_e417);
let _e420 = (_e411 > 0f);
if _e420 {
phi_5094_ = (4.5f + (2.5f * _e419));
} else {
phi_5094_ = (9f + (7f * _e419));
}
let _e426 = phi_5094_;
let _e427 = (*p_3);
let _e430 = given.uTime;
let _e438 = (0.2f * _e419);
q_1 = ((_e427 * _e426) + vec2<f32>(((_e430 * (0.1f - (0.06f * _e419))) + (_e419 * 3.7f)), (((_e430 * select(0.5f, 0.35f, _e420)) * (1f + _e438)) + (_e419 * 5.3f))));
let _e446 = q_1[0u];
let _e447 = floor(_e446);
param_7 = (_e447 + (_e419 * 17f));
let _e450 = hash11_f((&param_7));
let _e453 = q_1[1u];
q_1[1u] = (_e453 + (_e450 * 7f));
let _e455 = q_1[1u];
param_8 = (vec2<f32>(_e447, floor(_e455)) + vec2((_e419 * 11f)));
let _e461 = hash22_f((&param_8));
h_1 = _e461;
let _e462 = q_1;
let _e469 = h_1[0u];
let _e473 = h_1[1u];
d = (((fract(_e462) - vec2<f32>(0.5f, 0.5f)) - ((_e461 - vec2<f32>(0.5f, 0.5f)) * 0.4f)) - vec2<f32>((0.1f * sin(((_e430 * (0.5f + _e469)) + (_e473 * 30f)))), 0f));
if _e420 {
let _e480 = h_1[0u];
let _e482 = h_1[1u];
let _e486 = h_1[0u];
param_9 = ((_e480 * 6.2831855f) + (0.8f * sin(((_e430 * (0.4f + (0.4f * _e482))) + (_e486 * 40f)))));
let _e492 = rot_f((&param_9));
let _e493 = d;
d = ((_e492 * _e493) * vec2<f32>(5f, 5f));
let _e496 = h_1[0u];
let _e500 = h_1[1u];
let _e507 = (*px);
let _e512 = (*px);
let _e518 = d[0u];
let _e519 = d[0u];
let _e524 = d[1u];
let _e528 = h_1[1u];
phi_5097_ = (smoothstep((((-(_e507) * _e426) * 6f) - 0.02f), (((_e512 * _e426) * 6f) + 0.02f), (((0.5f * (0.25f + (0.75f * abs(cos(((_e430 * (0.5f + (0.5f * _e496))) + (_e500 * 20f))))))) * (1f - (_e518 * _e519))) - abs(_e524))) * step(0.45f, _e528));
} else {
let _e531 = h_1[0u];
let _e534 = d;
let _e537 = h_1[1u];
phi_5097_ = ((smoothstep((0.1f + (0.05f * _e531)), 0.03f, length(_e534)) * step(0.3f, _e537)) * (1f - _e438));
}
let _e543 = phi_5097_;
local_1 = max(_e415, _e543);
continue;
} else {
break;
}
continuing {
let _e574 = local_1;
phi_5093_ = _e574;
phi_5090_ = (_e417 + 1i);
}
}
let _e548 = given.uKind[3i];
let _e551 = given.uKind[4i];
let _e552 = mix(_e548, _e551, vec3<f32>(0.3f, 0.3f, 0.3f));
let _e553 = (*c0_);
if (_e411 > 0f) {
phi_5091_ = (_e552 * _e552);
} else {
phi_5091_ = vec3<f32>(0.8f, 0.85f, 0.9f);
}
let _e557 = phi_5091_;
let _e558 = (*lit);
let _e561 = given.uOwn[2i];
let _e567 = local;
return mix(_e553, (_e557 * mix(_e558, 1f, max(_e561, 0f))), vec3(((_e567 * abs(_e411)) * 0.9f)));
}
fn noise_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
let _e405 = (*p_4);
let _e406 = floor(_e405);
let _e407 = (*p_4);
let _e408 = fract(_e407);
f = ((_e408 * _e408) * (vec2<f32>(3f, 3f) - (_e408 * 2f)));
param_10 = _e406;
let _e413 = hash21_f((&param_10));
param_11 = (_e406 + vec2<f32>(1f, 0f));
let _e415 = hash21_f((&param_11));
let _e417 = f[0u];
param_12 = (_e406 + vec2<f32>(0f, 1f));
let _e420 = hash21_f((&param_12));
param_13 = (_e406 + vec2<f32>(1f, 1f));
let _e422 = hash21_f((&param_13));
let _e423 = f[0u];
let _e426 = f[1u];
return mix(mix(_e413, _e415, _e417), mix(_e420, _e422, _e423), _e426);
}
fn cPos_f(x: ptr<function, f32>) -> f32 {
let _e400 = (*x);
return max(_e400, 0f);
}
fn cTrunks_f(p_5: ptr<function, vec2<f32>>, dj: ptr<function, f32>, seed: ptr<function, f32>, px_1: ptr<function, f32>) {
var param_14: f32;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var phi_5167_: f32;
var phi_5158_: vec3<f32>;
var phi_5159_: vec3<f32>;
var phi_5160_: vec3<f32>;
var phi_5161_: vec3<f32>;
var phi_5162_: vec3<f32>;
var phi_5169_: f32;
var phi_5170_: vec3<f32>;
var phi_5171_: vec3<f32>;
var phi_5172_: vec3<f32>;
var phi_5173_: vec3<f32>;
var phi_5174_: vec3<f32>;
let _e411 = (*dj);
let _e412 = (*dj);
let _e418 = given.uOwn[3i];
let _e421 = (mix(0.13f, 0.66f, (_e411 * sqrt(_e412))) * exp2((-0.9f * _e418)));
let _e422 = (*dj);
let _e423 = (*dj);
let _e433 = given.uOwn[2i];
let _e434 = max(_e433, 0f);
let _e435 = -(_e433);
param_14 = _e435;
let _e436 = cPos_f((&param_14));
let _e437 = (*dj);
let _e439 = (*dj);
let _e443 = (*p_5)[0u];
let _e444 = (*dj);
let _e447 = (*seed);
let _e450 = (*seed);
param_15 = vec2<f32>(((_e443 * mix(6f, 2f, _e444)) + (_e447 * 5f)), _e450);
let _e452 = noise_f((&param_15));
let _e458 = given.uOwn[4i];
let _e462 = (*p_5)[0u];
let _e464 = ((mix(-0.13f, -0.44f, _e437) + ((0.025f * (0.4f + _e439)) * (_e452 - 0.5f))) - ((max(-(_e458), 0f) * 0.38f) * _e462));
let _e465 = (*dj);
let _e467 = (*dj);
let _e471 = (*dj);
let _e474 = ((((1f - _e465) * (1f - _e467)) * 0.8f) + (0.12f * (1f - _e471)));
let _e477 = given.uOwn[5i];
phi_5167_ = _e474;
if (_e477 < 0f) {
let _e479 = (*dj);
let _e481 = (*dj);
phi_5167_ = mix(_e474, (1f - ((0.75f * _e479) * _e481)), -(_e477));
}
let _e487 = phi_5167_;
let _e488 = (*p_5);
let _e490 = (*dj);
let _e493 = (*seed);
param_16 = (((_e488 * vec2<f32>(26f, 60f)) * mix(1.6f, 0.6f, _e490)) + vec2(_e493));
let _e496 = noise_f((&param_16));
let _e497 = vec3(_e496);
let _e499 = fGlow;
let _e501 = fPower;
let _e505 = fLight;
let _e508 = fLight;
let _e514 = ((mix(vec3<f32>(0.003f, 0.012f, 0.006f), vec3<f32>(0.022f, 0.05f, 0.012f), _e497) * (0.5f + ((1.4f * _e499) * _e501))) + (((vec3<f32>(0.12f, 0.2f, 0.03f) * dot(_e505, vec3<f32>(0.4f, 0.4f, 0.4f))) + (_e508 * 0.25f)) * (0.4f + (0.6f * _e496))));
let _e515 = (_e436 > 0f);
phi_5158_ = _e514;
if _e515 {
param_17 = _e435;
let _e516 = cPos_f((&param_17));
phi_5158_ = (_e514 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e516)));
}
let _e521 = phi_5158_;
let _e522 = (_e434 > 0f);
phi_5159_ = _e521;
if _e522 {
let _e524 = fPower;
let _e528 = fLight;
phi_5159_ = mix(_e521, ((mix(vec3<f32>(0.07f, 0.1f, 0.03f), vec3<f32>(0.22f, 0.26f, 0.09f), _e497) * (0.7f + (0.5f * _e524))) + (_e528 * 0.2f)), vec3(_e434));
}
let _e534 = phi_5159_;
let _e537 = given.uOwn[6i];
let _e539 = max(-(_e537), 0f);
let _e540 = (_e539 > 0f);
phi_5160_ = _e534;
if _e540 {
let _e541 = fPower;
let _e550 = fLight;
phi_5160_ = mix(_e534, (((vec3<f32>(0.62f, 0.7f, 0.8f) * ((0.1f + (0.3f * _e541)) + (0.75f * _e434))) * (0.8f + (0.2f * _e496))) + (_e550 * 0.5f)), vec3(_e539));
}
let _e556 = phi_5160_;
let _e559 = given.uOwn[7i];
phi_5162_ = _e556;
if (_e559 != 0f) {
if (_e559 < 0f) {
let _e562 = fMist;
let _e563 = (*dj);
let _e566 = fLight;
phi_5161_ = ((_e562 * mix(0.8f, 0.12f, _e563)) + (_e566 * 0.2f));
} else {
let _e569 = fMist;
let _e571 = fMist;
let _e575 = (*p_5)[1u];
let _e577 = (*dj);
phi_5161_ = mix((_e569 * 1.1f), ((_e571 * 0.15f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(smoothstep(0.75f, 0.9f, sin((((_e575 * 260f) * mix(1f, 0.4f, _e577)) + (9f * _e496))))));
}
let _e587 = phi_5161_;
phi_5162_ = mix(_e556, _e587, vec3(abs(_e559)));
}
let _e592 = phi_5162_;
let _e593 = fCol;
let _e594 = fMist;
let _e595 = vec3(_e487);
let _e600 = (*p_5)[1u];
fCol = mix(_e593, mix(_e592, _e594, _e595), vec3(smoothstep((_e464 + 0.004f), (_e464 - 0.004f), _e600)));
let _e604 = (*p_5)[0u];
let _e605 = (*seed);
let _e608 = (*dj);
let _e610 = (*p_5)[1u];
let _e612 = ((_e604 + (_e605 * 7.7f)) - ((0.05f * _e608) * _e610));
phi_5169_ = _e612;
if (_e458 > 0f) {
let _e614 = (*seed);
param_18 = (_e614 * 3.3f);
let _e616 = hash11_f((&param_18));
let _e619 = (*p_5)[1u];
let _e621 = (*dj);
let _e624 = (*p_5)[1u];
let _e625 = (*dj);
let _e629 = (*seed);
phi_5169_ = (_e612 + (_e458 * (((0.5f * (_e616 - 0.5f)) * _e619) + ((0.02f + (0.09f * _e621)) * sin((((_e624 * (7f - (3f * _e625))) + (_e629 * 9f)) + (_e612 * 1.7f)))))));
}
let _e640 = phi_5169_;
let _e642 = floor((_e640 / _e421));
let _e643 = (*seed);
param_19 = vec2<f32>(_e642, ((_e643 * 3.1f) + 0.7f));
let _e647 = hash21_f((&param_19));
let _e651 = fract((_e647 * 131.7f));
let _e652 = (*p_5)[1u];
let _e653 = (_e652 - _e464);
let _e661 = (*dj);
let _e669 = max(_e653, 0f);
let _e671 = (*dj);
let _e680 = ((((mix(0.007f, 0.07f, (_e422 * _e423)) * exp2((select(-1.25f, -1.1f, (_e418 > 0f)) * _e418))) * (0.6f + (0.8f * fract((_e647 * 57.31f))))) * (1f + (1.3f * exp((-(_e669) * mix(40f, 9f, _e671)))))) * (1f - (0.12f * _e653)));
let _e682 = ((_e640 - ((((_e642 + 0.5f) + ((_e647 - 0.5f) * 0.5f)) * _e421) + (((((_e651 - 0.5f) * 0.06f) * _e661) * _e653) * _e653))) / _e680);
let _e683 = (*px_1);
let _e684 = (*dj);
let _e686 = (*dj);
let _e689 = ((_e683 + ((0.004f * _e684) * _e686)) / _e680);
let _e692 = abs(_e682);
let _e701 = (*p_5)[1u];
let _e702 = (*dj);
param_20 = vec2<f32>(((_e682 * 3f) + (_e642 * 9f)), (_e701 * mix(30f, 9f, _e702)));
let _e706 = noise_f((&param_20));
let _e707 = (0.4f * _e706);
let _e708 = (0.6f + _e707);
let _e710 = fPower;
let _e712 = fGlow;
let _e724 = (((vec3<f32>(0.006f, 0.005f, 0.005f) * _e708) + (((((vec3<f32>(0.5f, 0.33f, 0.09f) * _e710) * (0.12f + _e712)) * smoothstep(-0.35f, -1f, _e682)) * _e708) * 0.9f)) + ((vec3<f32>(0.02f, 0.06f, 0.012f) * exp((_e669 * -7f))) * _e708));
phi_5170_ = _e724;
if _e515 {
param_21 = _e435;
let _e725 = cPos_f((&param_21));
phi_5170_ = (_e724 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e725)));
}
let _e730 = phi_5170_;
phi_5171_ = _e730;
if _e522 {
phi_5171_ = mix(_e730, ((vec3<f32>(0.09f, 0.07f, 0.055f) * _e708) * (1f - (0.6f * _e682))), vec3(_e434));
}
let _e738 = phi_5171_;
let _e739 = fLight;
let _e744 = (_e738 + (((_e739 * 0.35f) * _e708) * smoothstep(0.4f, -1f, _e682)));
phi_5172_ = _e744;
if _e540 {
let _e745 = fPower;
phi_5172_ = mix(_e744, (vec3<f32>(0.6f, 0.68f, 0.78f) * ((0.1f + (0.3f * _e745)) + (0.6f * _e434))), vec3((_e539 * max(smoothstep(0f, 0.35f, ((-0.35f - _e682) + (0.9f * (_e707 + -0.19999999f)))), exp((_e669 * -22f))))));
}
let _e763 = phi_5172_;
phi_5173_ = _e763;
if (_e559 < 0f) {
let _e765 = fMist;
let _e766 = (*dj);
let _e769 = fLight;
phi_5173_ = mix(_e763, ((_e765 * mix(0.6f, 0.03f, _e766)) + (_e769 * 0.06f)), vec3(-(_e559)));
}
let _e776 = phi_5173_;
phi_5174_ = _e776;
if (_e559 > 0f) {
let _e778 = fMist;
phi_5174_ = mix(_e776, mix(_e778, mix(vec3<f32>(0.75f, 0.75f, 0.75f), vec3<f32>(0.02f, 0.02f, 0.02f), vec3(_e434)), vec3(max(smoothstep(0.8f, 1f, _e692), (0.7f * smoothstep(0.5f, 0.9f, sin((((_e682 * 13f) + (5f * _e708)) + (_e653 * 3f)))))))), vec3(_e559));
}
let _e796 = phi_5174_;
let _e797 = fCol;
let _e798 = fMist;
fCol = mix(_e797, mix(_e796, (_e798 * 0.7f), _e595), vec3(((smoothstep((1f + _e689), (1f - _e689), _e692) * step(0f, _e653)) * step(0.22f, _e651))));
return;
}
fn cFrond_f(c_6: ptr<function, vec3<f32>>, green: ptr<function, vec3<f32>>, along: ptr<function, f32>, rib: ptr<function, f32>, near: ptr<function, f32>) -> vec3<f32> {
var param_22: f32;
var phi_3542_: bool;
var phi_3548_: bool;
let _e407 = given.uOwn[2i];
let _e408 = (_e407 == 0f);
phi_3542_ = _e408;
if _e408 {
let _e411 = given.uOwn[6i];
phi_3542_ = (_e411 >= 0f);
}
let _e414 = phi_3542_;
phi_3548_ = _e414;
if _e414 {
let _e417 = given.uOwn[7i];
phi_3548_ = (_e417 == 0f);
}
let _e420 = phi_3548_;
if _e420 {
let _e421 = (*c_6);
return _e421;
}
let _e422 = max(_e407, 0f);
param_22 = -(_e407);
let _e424 = cPos_f((&param_22));
let _e427 = (*c_6);
(*c_6) = (_e427 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e424)));
let _e429 = (*c_6);
let _e430 = (*green);
let _e431 = (*along);
let _e435 = fLight;
(*c_6) = mix(_e429, ((_e430 * (0.35f + (0.5f * _e431))) + (_e435 * 0.3f)), vec3((0.8f * _e422)));
let _e441 = (*c_6);
let _e442 = fPower;
let _e450 = given.uOwn[6i];
let _e453 = (*along);
(*c_6) = mix(_e441, (vec3<f32>(0.62f, 0.7f, 0.8f) * ((0.1f + (0.3f * _e442)) + (0.7f * _e422))), vec3((max(-(_e450), 0f) * smoothstep(0.15f, 0.7f, _e453))));
let _e460 = given.uOwn[7i];
if (_e460 < 0f) {
let _e462 = (*c_6);
let _e463 = fMist;
let _e464 = (*near);
let _e467 = (*green);
let _e469 = fPower;
let _e472 = fLight;
(*c_6) = mix(_e462, (((_e463 * mix(0.3f, 0.05f, _e464)) + ((_e467 * 0.05f) * _e469)) + (_e472 * 0.2f)), vec3(-(_e460)));
}
if (_e460 > 0f) {
let _e479 = (*c_6);
let _e480 = fMist;
let _e482 = (*green);
let _e483 = fLight;
let _e488 = (*rib);
(*c_6) = mix(_e479, mix((_e480 * 0.9f), mix((_e482 + (_e483 * 2f)), vec3<f32>(0.02f, 0.02f, 0.02f), vec3(_e422)), vec3((0.15f + (0.85f * clamp(_e488, 0f, 1f))))), vec3(_e460));
}
let _e496 = (*c_6);
return _e496;
}
fn cFerns_f(p_6: ptr<function, vec2<f32>>, yb: ptr<function, f32>, sc: ptr<function, f32>, seed_1: ptr<function, f32>, aa: ptr<function, f32>) -> vec3<f32> {
var param_23: vec2<f32>;
var param_24: f32;
var phi_5186_: f32;
var phi_5183_: f32;
var phi_5182_: f32;
var phi_5181_: i32;
var phi_5188_: f32;
var phi_5189_: f32;
var local_2: f32;
var local_3: f32;
var phi_5187_: f32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e406 = (*sc);
let _e407 = (0.3f * _e406);
let _e409 = (*p_6)[0u];
let _e411 = (*seed_1);
let _e416 = given.uLow;
let _e420 = given.uTime;
let _e422 = (*p_6)[0u];
let _e425 = (*seed_1);
phi_5186_ = 0f;
phi_5183_ = 0f;
phi_5182_ = 0f;
phi_5181_ = 0i;
loop {
let _e430 = phi_5186_;
let _e432 = phi_5183_;
let _e434 = phi_5182_;
let _e436 = phi_5181_;
local_2 = _e432;
local_3 = _e434;
local_9 = _e434;
local_4 = _e432;
local_5 = _e430;
if (_e436 < 6i) {
let _e441 = (floor(((_e409 / _e407) + (_e411 * 3.3f))) + f32(((_e436 / 2i) - 1i)));
let _e443 = f32((_e436 & 1i));
let _e446 = (*seed_1);
param_23 = vec2<f32>(_e441, ((_e446 * 5.3f) + (_e443 * 3.7f)));
let _e451 = hash21_f((&param_23));
let _e453 = fract((_e451 * 57.31f));
let _e456 = (*sc);
let _e462 = given.uOwn[1i];
let _e468 = given.uOwn[0i];
let _e472 = (((_e456 * (0.22f + (0.16f * _e453))) * (1f + (0.75f * _e462))) * (1f + (0.9f * abs(_e468))));
let _e474 = (*p_6)[1u];
let _e475 = (*yb);
let _e477 = (*sc);
let _e481 = (((_e474 - _e475) + ((0.03f * _e477) * _e451)) / _e472);
let _e482 = clamp(_e481, 0f, 1f);
let _e488 = (*p_6)[0u];
let _e489 = (*seed_1);
let _e503 = (1f - _e482);
let _e509 = (*sc);
let _e511 = ((((pow(_e503, 0.8f) * smoothstep(0f, 0.14f, _e482)) * 0.21f) * _e472) + (0.004f * _e509));
let _e515 = abs((((_e488 + ((_e489 * 3.3f) * _e407)) - (((_e441 + 0.5f) + ((_e451 - 0.5f) * 0.3f)) * _e407)) - ((((((_e443 * 2f) - 1f) * ((0.2f + (0.6f * fract((_e451 * 131.7f)))) + ((0.02f + (0.1f * _e416)) * sin((((_e420 * 0.5f) + (_e422 * 3f)) + _e425))))) * _e407) * _e482) * sqrt(_e482))));
let _e525 = (_e511 * (0.07f + (0.93f * sqrt(abs(sin((3.1415927f * ((_e481 * (15f + (6f * _e453))) - ((_e515 / _e511) * 0.5f)))))))));
phi_5188_ = _e525;
if (_e468 > 0f) {
let _e527 = (*sc);
phi_5188_ = mix(_e525, (((0.02f * _e527) * _e503) * smoothstep(0f, 0.1f, _e482)), _e468);
}
let _e534 = phi_5188_;
phi_5189_ = _e534;
if (_e468 < 0f) {
phi_5189_ = mix(_e534, (((1.7f * _e511) * _e503) * (0.94f + (0.06f * abs(cos((_e481 * 24f)))))), -(_e468));
}
let _e547 = phi_5189_;
let _e548 = (*aa);
let _e550 = (*aa);
let _e556 = ((smoothstep((_e547 + _e548), (_e547 - _e550), _e515) * step(0f, _e481)) * smoothstep(1f, 0.97f, _e481));
let _e557 = step(0.02f, _e556);
let _e559 = (*sc);
let _e561 = (*sc);
local_6 = mix(_e430, _e482, _e557);
local_7 = max(_e432, _e556);
local_8 = mix(_e434, smoothstep((0.012f * _e559), (0.004f * _e561), _e515), _e557);
continue;
} else {
break;
}
continuing {
let _e600 = local_6;
phi_5186_ = _e600;
let _e603 = local_7;
phi_5183_ = _e603;
let _e606 = local_8;
phi_5182_ = _e606;
phi_5181_ = (_e436 + 1i);
}
}
let _e569 = given.uOwn[7i];
let _e614 = local_9;
phi_5187_ = _e614;
if (_e569 > 0f) {
let _e572 = local_2;
let _e576 = local_3;
phi_5187_ = mix(_e576, 1.6f, (_e569 * smoothstep(0.9f, 0.5f, _e572)));
}
let _e579 = phi_5187_;
let _e582 = given.uOwn[5i];
param_24 = _e582;
let _e583 = cPos_f((&param_24));
let _e586 = local_4;
let _e590 = given.uOwn[1i];
let _e596 = local_5;
return vec3<f32>(((_e586 * (1f - _e583)) * (1f - smoothstep(0.8f, 1f, -(_e590)))), _e596, _e579);
}
fn cFloor_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 5>;
var param_25: f32;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: vec2<f32>;
var shaft: array<vec3<f32>, 3>;
var param_29: vec2<f32>;
var fa: vec3<f32>;
var param_30: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec2<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var fb: vec3<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: vec3<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var phi_5207_: f32;
var phi_5198_: i32;
var phi_5216_: f32;
var phi_5199_: i32;
var phi_5209_: f32;
var phi_5210_: f32;
var phi_5208_: vec3<f32>;
let _e439 = given.uDrone;
let _e441 = given.uPad;
let _e443 = given.uTexture;
let _e445 = given.uPhrase;
let _e447 = given.uHits;
let _e450 = given.uCue;
lv = array<f32, 5>(_e439, _e441, _e443, _e445, clamp(((_e447 * 1.2f) + (_e450 * 0.5f)), 0f, 1f));
let _e457 = given.uRes[1u];
let _e458 = (1.3f / _e457);
let _e461 = given.uOwn[2i];
let _e462 = max(_e461, 0f);
param_25 = -(_e461);
let _e464 = cPos_f((&param_25));
let _e467 = given.uOwn[5i];
param_26 = -(_e467);
let _e469 = cPos_f((&param_26));
let _e472 = given.uOwn[4i];
let _e477 = (*p_7)[0u];
let _e478 = ((max(-(_e472), 0f) * 0.38f) * _e477);
let _e479 = (*p_7);
phi_5207_ = 0f;
if (_e467 > 0f) {
let _e481 = mix(-0.75f, -0.2f, _e467);
let _e483 = (*p_7)[1u];
let _e484 = (_e481 - _e483);
let _e485 = smoothstep(0f, 0.006f, _e484);
let _e487 = (0.04f + max(_e484, 0f));
let _e488 = (_e485 * _e487);
let _e490 = given.uLow;
let _e496 = given.uTime;
let _e503 = (*p_7)[0u];
let _e510 = (*p_7)[0u];
(*p_7)[0u] = (_e510 + ((_e488 * (0.03f + (0.04f * _e490))) * (sin(((1.6f / _e487) + (_e496 * 0.6f))) + (0.6f * sin((((0.9f / _e487) - (_e496 * 0.43f)) + (_e503 * 9f)))))));
let _e512 = (*p_7)[1u];
(*p_7)[1u] = mix(_e512, ((_e481 + (_e484 * 1.25f)) + ((_e488 * 0.03f) * sin(((2.6f / _e487) - (_e496 * 0.7f))))), _e485);
phi_5207_ = _e485;
}
let _e524 = phi_5207_;
let _e526 = mix(vec2<f32>(-0.6f, 0.66f), vec2<f32>(0.16f, -0.02f), vec2(_e469));
let _e528 = given.uLevel;
fPower = (0.35f + (0.9f * _e528));
let _e531 = (*p_7);
let _e534 = length(((_e531 - _e526) * vec2<f32>(0.6f, 1f)));
fGlow = exp((_e534 * -1.9f));
let _e538 = (*p_7)[0u];
let _e541 = given.uTime;
let _e545 = (*p_7)[1u];
param_27 = vec2<f32>(((_e538 * 1.7f) - (_e541 * 0.02f)), ((_e545 * 3f) + (_e541 * 0.006f)));
let _e550 = noise_f((&param_27));
let _e551 = (*p_7)[0u];
let _e555 = (*p_7)[1u];
param_28 = vec2<f32>(((_e551 * 4.1f) + (_e541 * 0.015f)), (_e555 * 6f));
let _e558 = noise_f((&param_28));
let _e559 = (_e550 * _e558);
let _e560 = fGlow;
let _e563 = (_e560 * (0.45f + (1.6f * _e559)));
let _e570 = fPower;
fMist = ((mix(vec3<f32>(0.0015f, 0.01f, 0.012f), vec3<f32>(0.03f, 0.1f, 0.035f), vec3(smoothstep(0f, 0.3f, _e563))) + (vec3<f32>(0.55f, 0.36f, 0.05f) * smoothstep(0.15f, 0.9f, _e563))) * _e570);
if (_e464 > 0f) {
let _e573 = fMist;
let _e576 = fPower;
fMist = mix(_e573, ((vec3<f32>(0.004f, 0.01f, 0.022f) + (vec3<f32>(0.07f, 0.13f, 0.2f) * _e563)) * (0.5f + _e576)), vec3(_e464));
}
if (_e462 > 0f) {
let _e582 = fMist;
let _e588 = fPower;
fMist = mix(_e582, (mix(vec3<f32>(0.34f, 0.42f, 0.42f), vec3<f32>(0.95f, 0.96f, 0.9f), vec3(clamp((0.25f + (_e563 * 0.9f)), 0f, 1f))) * (0.7f + (0.3f * _e588))), vec3(_e462));
}
let _e594 = (_e469 > 0f);
if _e594 {
let _e598 = (*p_7);
let _e603 = fPower;
let _e606 = fMist;
fMist = (_e606 + ((((mix(vec3<f32>(0.9f, 0.6f, 0.3f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e464)) * _e469) * smoothstep(0.085f, 0.075f, length((_e598 - _e526)))) * _e603) * 0.7f));
}
let _e610 = given.uOwn[7i];
if (_e610 < 0f) {
let _e612 = fMist;
let _e613 = fMist;
let _e618 = (*p_7)[1u];
let _e621 = (*p_7)[0u];
fMist = mix(_e612, (((_e613 / vec3((0.25f + _e563))) * 0.5f) * (0.6f + (0.2f * floor((((_e618 * 5f) + 2.5f) + (0.12f * sin((_e621 * 6f)))))))), vec3(-(_e610)));
}
let _e633 = fMist;
fCol = _e633;
let _e634 = (*p_7)[0u];
let _e635 = (*p_7)[1u];
let _e637 = (_e634 + (0.42f * _e635));
shaft = array<vec3<f32>, 3>(vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f), vec3<f32>(0f, 0f, 0f));
let _e639 = (_e541 * 0.05f);
param_29 = vec2<f32>((_e637 * 34f), _e639);
let _e641 = noise_f((&param_29));
phi_5198_ = 0i;
loop {
let _e645 = phi_5198_;
if (_e645 < 5i) {
let _e647 = f32(_e645);
let _e655 = ((-0.62f + (0.3f * _e647)) + (0.04f * sin(((_e541 * 0.07f) + (_e647 * 2.3f)))));
let _e662 = lv[_e645];
let _e666 = ((_e637 - _e655) / ((0.035f + (0.02f * sin(((_e647 * 1.7f) + 1f)))) + (0.03f * _e662)));
let _e668 = (-(_e666) * _e666);
let _e675 = lv[_e645];
let _e679 = (*p_7)[1u];
let _e686 = (((((exp(_e668) + (0.22f * exp((_e668 * 0.1f)))) * (0.55f + (0.45f * _e641))) * (0.05f + (1.1f * _e675))) * (0.45f + (0.55f * smoothstep(-0.5f, 0.5f, _e679)))) * (0.6f + (0.8f * _e559)));
phi_5216_ = _e686;
if _e594 {
let _e690 = (*p_7)[0u];
let _e692 = ((_e690 - _e655) - 0.1f);
let _e696 = given.uKind[_e645];
let _e699 = lv[_e645];
let _e704 = (*p_7)[1u];
let _e712 = fMist;
fMist = (_e712 + ((((((_e696 * _e469) * _e696) * _e699) * 0.45f) * exp((((_e692 * -5.882353f) * (_e692 * 5.882353f)) - (2f * abs(_e704))))) * (0.4f + _e559)));
phi_5216_ = (_e686 * (1f - (0.92f * _e469)));
}
let _e715 = phi_5216_;
let _e718 = given.uKind[_e645];
let _e733 = fPower;
let _e737 = shaft[(_e645 - (i32(floor((f32(_e645) / f32(3i)))) * 3i))];
shaft[(_e645 - (i32(floor((f32(_e645) / f32(3i)))) * 3i))] = (_e737 + (((mix(mix(vec3<f32>(1f, 0.8f, 0.45f), vec3<f32>(0.4f, 0.62f, 1f), vec3(_e464)), (((_e718 * _e718) * 1.8f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3<f32>(0.72f, 0.72f, 0.72f)) * _e715) * _e733) * 0.75f));
continue;
} else {
break;
}
continuing {
phi_5198_ = (_e645 + 1i);
}
}
if _e594 {
let _e740 = fMist;
fCol = _e740;
}
let _e742 = shaft[0i];
let _e744 = shaft[1i];
let _e747 = shaft[2i];
fLight = ((_e742 + _e744) + _e747);
phi_5199_ = 0i;
loop {
let _e750 = phi_5199_;
if (_e750 < 4i) {
if (_e750 == 0i) {
phi_5210_ = 0f;
} else {
if (_e750 == 1i) {
phi_5209_ = 0.3f;
} else {
phi_5209_ = select(1f, 0.58f, (_e750 == 2i));
}
let _e757 = phi_5209_;
phi_5210_ = _e757;
}
let _e759 = phi_5210_;
if (_e750 == 3i) {
let _e762 = (*p_7);
param_30 = _e762;
param_31 = (-0.37f - _e478);
param_32 = 0.55f;
param_33 = 1f;
param_34 = _e458;
let _e763 = cFerns_f((&param_30), (&param_31), (&param_32), (&param_33), (&param_34));
fa = _e763;
let _e765 = fa[1u];
let _e767 = mix(vec3<f32>(0.1f, 0.34f, 0.03f), vec3<f32>(0.45f, 0.48f, 0.04f), vec3(_e765));
let _e768 = fa[1u];
let _e771 = fGlow;
let _e774 = fPower;
let _e776 = fLight;
let _e780 = fa[1u];
let _e785 = fLight;
param_35 = (((vec3<f32>(0.003f, 0.014f, 0.008f) * (0.5f + _e768)) + ((_e767 * (((0.1f + (0.5f * _e771)) * _e774) + dot(_e776, vec3<f32>(0.9f, 0.9f, 0.9f)))) * (0.4f + (0.6f * _e780)))) + (_e785 * 0.5f));
param_36 = _e767;
let _e788 = fa[1u];
param_37 = _e788;
let _e790 = fa[2u];
param_38 = _e790;
param_39 = 0f;
let _e791 = cFrond_f((&param_35), (&param_36), (&param_37), (&param_38), (&param_39));
let _e792 = fCol;
let _e793 = fa[2u];
let _e800 = fMist;
let _e803 = fa[0u];
fCol = mix(_e792, mix((_e791 * (1f - ((0.5f * _e793) * (1f - max(_e610, 0f))))), _e800, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(_e803));
}
let _e808 = (*p_7);
param_40 = _e808;
param_41 = _e759;
param_42 = (f32(_e750) + 1f);
param_43 = _e458;
cTrunks_f((&param_40), (&param_41), (&param_42), (&param_43));
if (_e750 > 0i) {
let _e812 = shaft[(_e750 - 1i)];
let _e816 = fCol;
fCol = (_e816 + (_e812 * select(1f, 0.8f, (_e750 == 1i))));
}
continue;
} else {
break;
}
continuing {
phi_5199_ = (_e750 + 1i);
}
}
let _e819 = (*p_7);
param_44 = (_e819 + vec2<f32>(0.11f, 0f));
param_45 = (-0.56f - _e478);
param_46 = 1.25f;
param_47 = 2f;
param_48 = (_e458 + 0.006f);
let _e823 = cFerns_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48));
fb = _e823;
let _e825 = fb[1u];
let _e827 = mix(vec3<f32>(0.08f, 0.3f, 0.03f), vec3<f32>(0.42f, 0.46f, 0.04f), vec3(_e825));
let _e828 = fb[1u];
let _e831 = fGlow;
let _e834 = fPower;
let _e836 = fLight;
let _e840 = fb[1u];
let _e845 = fLight;
param_49 = (((vec3<f32>(0.002f, 0.01f, 0.006f) * (0.5f + _e828)) + ((_e827 * (((0.07f + (0.45f * _e831)) * _e834) + dot(_e836, vec3<f32>(0.9f, 0.9f, 0.9f)))) * (0.35f + (0.65f * _e840)))) + (_e845 * 0.45f));
param_50 = _e827;
let _e848 = fb[1u];
param_51 = _e848;
let _e850 = fb[2u];
param_52 = _e850;
param_53 = 1f;
let _e851 = cFrond_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
let _e852 = fCol;
let _e853 = fb[2u];
let _e861 = fb[0u];
fCol = mix(_e852, (_e851 * (1f - ((0.5f * _e853) * (1f - max(_e610, 0f))))), vec3(_e861));
let _e864 = fCol;
let _e865 = (*p_7);
let _e870 = ((_e865 * 15f) + vec2<f32>(_e639, (_e541 * -0.03f)));
param_54 = (floor(_e870) + vec2<f32>(5f, 5f));
let _e873 = hash21_f((&param_54));
let _e875 = fract((_e873 * 57.31f));
let _e894 = fLight;
let _e896 = fGlow;
let _e898 = fPower;
let _e906 = given.uHigh;
let _e918 = (_e864 + ((((((_e894 * 2f) + ((vec3<f32>(0.3f, 0.25f, 0.1f) * _e896) * _e898)) * smoothstep(0.07f, 0.02f, length(((fract(_e870) - vec2<f32>(0.5f, 0.5f)) - (((vec2<f32>(_e873, _e875) - vec2<f32>(0.5f, 0.5f)) * 0.5f) + (vec2<f32>(sin(((_e541 * 0.4f) + (_e873 * 40f))), cos(((_e541 * 0.33f) + (_e875 * 40f)))) * 0.12f)))))) * step(0.55f, _e875)) * (0.4f + (1.6f * _e906))) * (0.5f + (0.5f * sin(((_e541 * (0.6f + _e873)) + (_e875 * 30f)))))));
phi_5208_ = _e918;
if (_e524 > 0f) {
let _e921 = fMist;
phi_5208_ = mix(_e918, ((_e918 * vec3<f32>(0.62f, 0.68f, 0.7f)) + (_e921 * 0.06f)), vec3(_e524));
}
let _e927 = phi_5208_;
(*p_7) = _e479;
let _e928 = fPower;
param_55 = _e927;
let _e931 = (*p_7);
param_56 = _e931;
param_57 = _e458;
param_58 = (0.15f + (0.35f * _e928));
let _e932 = cFall_f((&param_55), (&param_56), (&param_57), (&param_58));
let _e935 = (*p_7);
let _e936 = (*p_7);
return (_e932 / vec3((1f + ((0.95f - (0.65f * _e462)) * dot(_e935, _e936)))));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e400 = (*k);
(*k) = clamp(_e400, 0f, 4f);
let _e402 = (*k);
let _e404 = i32(floor(_e402));
let _e407 = given.uKind[_e404];
let _e412 = given.uKind[min((_e404 + 1i), 4i)];
let _e413 = (*k);
return mix(_e407, _e412, vec3(fract(_e413)));
}
fn cLimb_f(p_8: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, bow: ptr<function, f32>, w0_: ptr<function, f32>, w1_: ptr<function, f32>, aa_1: ptr<function, f32>) -> vec2<f32> {
var ab: vec2<f32>;
let _e407 = (*b);
let _e408 = (*a_1);
let _e409 = (_e407 - _e408);
ab = _e409;
let _e411 = ab[1u];
let _e414 = ab[0u];
let _e415 = vec2<f32>(-(_e411), _e414);
let _e416 = (*p_8);
let _e417 = (*a_1);
let _e420 = dot(_e409, _e409);
let _e422 = clamp((dot((_e416 - _e417), _e409) / _e420), 0f, 1f);
let _e423 = (*bow);
let _e429 = (*p_8);
(*p_8) = (_e429 - ((((_e415 * _e423) * 4f) * _e422) * (1f - _e422)));
let _e431 = (*p_8);
let _e432 = (*a_1);
let _e436 = clamp((dot((_e431 - _e432), _e409) / _e420), 0f, 1f);
let _e437 = (*p_8);
let _e438 = (*a_1);
let _e441 = ((_e437 - _e438) - (_e409 * _e436));
let _e442 = (*w0_);
let _e443 = (*w1_);
let _e451 = (*a_1)[0u];
let _e457 = (mix(_e442, _e443, ((_e436 * _e436) * (3f - (2f * _e436)))) * (1f + (0.12f * sin(((_e436 * 23f) + (_e451 * 9f))))));
let _e458 = (*aa_1);
let _e460 = (*aa_1);
return vec2<f32>(smoothstep((_e457 + _e458), (_e457 - _e460), length(_e441)), (dot(_e441, _e415) / (length(_e409) * _e457)));
}
fn cLeaves_f(q_2: ptr<function, vec2<f32>>, scale: ptr<function, f32>, off: ptr<function, vec2<f32>>, seed_2: ptr<function, f32>, aa_2: ptr<function, f32>, flutter: ptr<function, f32>, hole: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, lpTop: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_59: vec2<f32>;
var cw: vec2<f32>;
var in: vec2<f32>;
var param_60: f32;
var param_61: vec2<f32>;
var d_1: vec2<f32>;
var lp: vec2<f32>;
var phi_5103_: f32;
var phi_5102_: f32;
var phi_5101_: f32;
var phi_5100_: i32;
var phi_5105_: f32;
var phi_5104_: f32;
var phi_5110_: f32;
var phi_5106_: f32;
var phi_5107_: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
let _e415 = (*q_2);
(*lpTop) = vec2<f32>(0f, 0f);
cEdge = 1f;
phi_5103_ = 0f;
phi_5102_ = 0f;
phi_5101_ = 0f;
phi_5100_ = 0i;
loop {
let _e419 = phi_5103_;
let _e421 = phi_5102_;
let _e423 = phi_5101_;
let _e425 = phi_5100_;
local_10 = _e423;
local_11 = _e421;
local_12 = _e419;
if (_e425 < 4i) {
let _e433 = (floor((_e415 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e425 & 1i)), f32((_e425 >> u32(1i)))));
let _e434 = (*seed_2);
param_59 = (_e433 + vec2(_e434));
let _e437 = hash21_f((&param_59));
let _e439 = fract((_e437 * 57.31f));
let _e443 = fract((_e437 * 717.3f));
let _e448 = ((_e433 + vec2<f32>(0.5f, 0.5f)) + ((vec2<f32>(_e437, _e439) - vec2<f32>(0.5f, 0.5f)) * 0.5f));
let _e449 = (*off);
let _e451 = (*scale);
let _e454 = (*hole);
let _e455 = (((_e448 - _e449) / vec2(_e451)) - _e454);
cw = _e455;
let _e456 = length(_e455);
in = (-(_e455) / vec2(max(_e456, 0.001f)));
let _e463 = given.uOwn[4i];
phi_5105_ = _e456;
if (_e463 > 0f) {
param_60 = -0.5f;
let _e465 = rot_f((&param_60));
phi_5105_ = mix(_e456, length(((_e465 * _e455) * vec2<f32>(0.32f, 1.25f))), _e463);
}
let _e471 = phi_5105_;
phi_5104_ = _e471;
if (_e463 < 0f) {
let _e474 = cw[1u];
let _e478 = cw[0u];
let _e480 = (*seed_2);
param_61 = vec2<f32>(((_e478 * 3.1f) + _e480), 2f);
let _e483 = noise_f((&param_61));
let _e488 = in;
let _e491 = mix(_e488, vec2<f32>(0f, -1f), vec2((-0.85f * _e463)));
in = (_e491 / vec2(max(length(_e491), 0.01f)));
phi_5104_ = mix(_e456, ((0.3f + (1.5f * _e474)) + (0.35f * _e483)), -(_e463));
}
let _e497 = phi_5104_;
let _e498 = (*r0_);
let _e500 = (*r0_);
let _e508 = smoothstep(0f, 0.25f, ((smoothstep((_e498 - 0.07f), (_e500 + 0.16f), (_e497 + (0.14f * (_e439 - 0.5f)))) * 1.25f) - _e443));
let _e511 = given.uOwn[1i];
phi_5110_ = _e508;
if (_e511 < 0f) {
phi_5110_ = (_e508 * mix(1f, smoothstep(0.74f, 0.82f, fract((_e437 * 931.7f))), -(_e511)));
}
let _e520 = phi_5110_;
let _e523 = (*flutter);
let _e525 = given.uTime;
let _e533 = (((fract((_e437 * 131.7f)) - 0.5f) * 2.8f) + (_e523 * sin(((_e525 * (1.3f + (1.5f * _e437))) + (_e439 * 30f)))));
let _e534 = cos(_e533);
let _e535 = sin(_e533);
let _e536 = (*q_2);
let _e541 = ((_e536 - _e448) / vec2((0.4f + (0.28f * _e443))));
let _e542 = in;
let _e545 = in[1u];
let _e548 = in[0u];
d_1 = vec2<f32>(dot(_e541, _e542), dot(_e541, vec2<f32>(-(_e545), _e548)));
let _e553 = d_1[0u];
let _e556 = d_1[1u];
let _e559 = d_1[1u];
let _e561 = d_1[0u];
let _e564 = vec2<f32>(((_e534 * _e553) + (_e535 * _e556)), ((_e534 * _e559) - (_e535 * _e561)));
lp = _e564;
let _e566 = lp[0u];
let _e567 = lp[0u];
let _e571 = lp[0u];
let _e575 = ((0.43f * (1f - (_e566 * _e567))) * (1f - (0.32f * clamp(_e571, -1f, 1f))));
let _e578 = given.uOwn[0i];
phi_5106_ = _e575;
if (_e578 > 0f) {
let _e580 = lp[0u];
let _e582 = lp[1u];
let _e596 = lp[0u];
let _e597 = lp[0u];
phi_5106_ = mix(_e575, min((0.05f + ((_e575 * 1.25f) * smoothstep(0.35f, 0.75f, (abs((fract((((_e580 + (abs(_e582) * 0.9f)) * 4.5f) + _e439)) - 0.5f)) * 2f)))), (0.05f + (0.6f * clamp((1f - (_e596 * _e597)), 0f, 1f)))), _e578);
}
let _e606 = phi_5106_;
phi_5107_ = _e606;
if (_e578 < 0f) {
let _e608 = lp[0u];
let _e609 = (_e608 * 1.25f);
let _e620 = lp[0u];
let _e624 = lp[1u];
phi_5107_ = mix(_e606, (((0.74f * sqrt(max((1f - (_e609 * _e609)), 0f))) - (2.5f * max((abs(_e609) - 1f), 0f))) - ((0.5f * smoothstep(0.55f, 0.85f, _e620)) * smoothstep(0.2f, 0f, abs(_e624)))), -(_e578));
}
let _e632 = phi_5107_;
let _e633 = (*aa_2);
let _e635 = (*aa_2);
let _e637 = lp[1u];
let _e641 = (smoothstep(-(_e633), _e635, (_e632 - abs(_e637))) * _e520);
let _e642 = step(0.02f, _e641);
let _e643 = (*lpTop);
(*lpTop) = mix(_e643, _e564, vec2(_e642));
let _e646 = cEdge;
let _e647 = lp[1u];
cEdge = mix(_e646, (_e632 - abs(_e647)), _e642);
local_13 = mix(_e419, _e437, _e642);
local_14 = (_e421 + _e641);
local_15 = max(_e423, _e641);
continue;
} else {
break;
}
continuing {
let _e664 = local_13;
phi_5103_ = _e664;
let _e667 = local_14;
phi_5102_ = _e667;
let _e670 = local_15;
phi_5101_ = _e670;
phi_5100_ = (_e425 + 1i);
}
}
let _e656 = local_10;
let _e658 = local_11;
let _e660 = local_12;
return vec3<f32>(_e656, _e658, _e660);
}
fn cSheet_f(li: ptr<function, i32>, n_1: ptr<function, f32>) {
var param_62: f32;
var a_2: vec3<f32>;
var lp_1: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var phi_5131_: f32;
var phi_5132_: f32;
var phi_5133_: f32;
var phi_5134_: f32;
var phi_5135_: i32;
var phi_5136_: i32;
var phi_5137_: i32;
var phi_5138_: vec3<f32>;
var phi_5139_: vec3<f32>;
var phi_5140_: vec3<f32>;
var phi_5144_: vec3<f32>;
var phi_5145_: vec3<f32>;
let _e415 = (*li);
if (_e415 == 0i) {
let _e418 = given.uTexture;
phi_5134_ = _e418;
} else {
let _e419 = (*li);
if (_e419 == 1i) {
let _e422 = given.uPhrase;
phi_5133_ = _e422;
} else {
let _e423 = (*li);
if (_e423 == 2i) {
let _e426 = given.uPad;
phi_5132_ = _e426;
} else {
let _e427 = (*li);
if (_e427 == 3i) {
let _e430 = given.uDrone;
phi_5131_ = _e430;
} else {
let _e432 = given.uHits;
phi_5131_ = _e432;
}
let _e434 = phi_5131_;
phi_5132_ = _e434;
}
let _e436 = phi_5132_;
phi_5133_ = _e436;
}
let _e438 = phi_5133_;
phi_5134_ = _e438;
}
let _e440 = phi_5134_;
let _e441 = (*li);
if (_e441 == 0i) {
phi_5137_ = 2i;
} else {
let _e443 = (*li);
if (_e443 == 1i) {
phi_5136_ = 3i;
} else {
let _e445 = (*li);
if (_e445 == 2i) {
phi_5135_ = 1i;
} else {
let _e447 = (*li);
phi_5135_ = select(4i, 0i, (_e447 == 3i));
}
let _e451 = phi_5135_;
phi_5136_ = _e451;
}
let _e453 = phi_5136_;
phi_5137_ = _e453;
}
let _e455 = phi_5137_;
let _e456 = (*li);
let _e457 = f32(_e456);
let _e458 = (_e457 * 0.25f);
let _e459 = (*li);
let _e465 = given.uOwn[3i];
let _e470 = ((14f * pow(0.66f, f32(_e459))) * exp2((_e465 * select(1f, 0.8f, (_e465 > 0f)))));
let _e472 = given.uLow;
let _e478 = given.uTime;
let _e483 = cP[0u];
let _e490 = cP[1u];
let _e495 = (*n_1);
let _e497 = (*n_1);
let _e499 = vec2<f32>((_e495 * 13.7f), (_e497 * 5.1f));
let _e500 = cPx;
let _e501 = (1f - _e458);
let _e508 = (((_e500 + ((0.004f * _e501) * _e501)) + (0.03f * pow(_e458, 5f))) * _e470);
let _e511 = given.uHigh;
let _e523 = given.uLevel;
let _e526 = (*n_1);
let _e533 = given.uOwn[1i];
param_62 = _e533;
let _e534 = cPos_f((&param_62));
let _e537 = cP;
let _e541 = (*n_1);
param_63 = (((_e537 + (vec2<f32>(sin((((_e478 * 0.41f) + (_e457 * 0.525f)) + _e483)), cos((((_e478 * 0.33f) + (_e457 * 0.325f)) + _e490))) * ((0.004f + (0.035f * _e472)) * (0.35f + _e458)))) * _e470) + _e499);
param_64 = _e470;
param_65 = _e499;
param_66 = ((_e541 * 3.1f) + 1f);
param_67 = (_e508 * 2.2f);
param_68 = ((0.05f + (0.45f * _e511)) * (1f - (_e457 * 0.175f)));
let _e544 = cHole;
param_69 = _e544;
param_70 = (((((0.2f + (_e457 * 0.05f)) + ((_e457 * 0.1f) * _e458)) + (0.05f * _e523)) + (0.03f * fract((_e526 * 0.5f)))) - (0.34f * _e534));
let _e545 = cLeaves_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
let _e546 = param_71;
lp_1 = _e546;
a_2 = _e545;
let _e548 = a_2[0u];
let _e550 = a_2[2u];
let _e552 = lp_1[1u];
let _e556 = lp_1[0u];
let _e567 = lp_1[1u];
let _e570 = (((smoothstep(0.5f, 1f, cos((((abs(_e552) * 2.6f) - _e556) * 15f))) * 0.45f) * clamp((((1.1f / _e470) - 0.05f) * 14f), 0f, 1f)) + smoothstep(0.05f, 0.015f, abs(_e567)));
let _e572 = fract((_e550 * 3.7f));
let _e573 = lp_1[1u];
let _e576 = (_e572 + (0.2f * sign(_e573)));
let _e577 = cPower;
let _e578 = cReach;
let _e580 = cT;
let _e584 = a_2[1u];
let _e590 = min((((_e577 * _e578) * (_e580 + 0.05f)) * exp((-1f * max((_e584 - 1f), 0f)))), 1.1f);
let _e593 = given.uKind[_e455];
let _e596 = ((_e593 * _e593) * (vec3<f32>(0.8f, 0.8f, 0.8f) + _e593));
let _e598 = fract((_e550 * 7.3f));
let _e600 = cSd;
let _e608 = mix(vec3<f32>(0.1f, 0.42f, 0.02f), vec3<f32>(0.62f, 0.5f, 0.02f), vec3(clamp(((_e598 * 0.45f) + (0.7f * exp((_e600 * -2.8f)))), 0f, 1f)));
let _e611 = given.uOwn[0i];
phi_5138_ = _e608;
if (_e611 < 0f) {
let _e615 = given.uKind[2i];
let _e618 = given.uKind[1i];
let _e623 = given.uKind[3i];
let _e628 = mix(mix(_e615, _e618, vec3(_e598)), _e623, vec3((0.5f * fract((_e550 * 3.1f)))));
phi_5138_ = mix(_e608, ((_e628 * _e628) * 0.8f), vec3(-(_e611)));
}
let _e635 = phi_5138_;
let _e640 = smoothstep(0f, 0.2f, ((_e440 * 0.75f) - fract((_e550 * 5.1f))));
let _e641 = (*li);
let _e646 = mix(_e635, _e596, vec3((_e640 * select(0.9f, 0.5f, (_e641 == 3i)))));
let _e660 = lp_1[0u];
let _e668 = (((vec3<f32>(0.0015f, 0.008f, 0.007f) + ((_e596 * 0.008f) * _e640)) * (0.5f + (0.7f * _e576))) + (((((_e646 * _e590) * (1f - (0.6f * _e570))) * (0.7f + (0.5f * _e576))) * (0.85f + (0.3f * _e660))) * (1f + ((0.8f * _e440) * _e640))));
let _e671 = given.uOwn[2i];
phi_5139_ = _e668;
if (_e671 != 0f) {
param_72 = -(_e671);
let _e674 = cPos_f((&param_72));
let _e685 = cT;
phi_5139_ = mix((_e668 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e674))), (((((_e646 * (0.35f + (0.3f * _e576))) * (1f - (0.5f * _e570))) + vec3<f32>(0.05f, 0.05f, 0.05f)) * (0.45f + (0.75f * _e685))) * (0.8f + ((0.4f * _e440) * _e640))), vec3((0.8f * max(_e671, 0f))));
}
let _e698 = phi_5139_;
let _e701 = given.uOwn[6i];
phi_5140_ = _e698;
if (_e701 < 0f) {
let _e703 = cT;
let _e705 = cPower;
phi_5140_ = mix(_e698, ((vec3<f32>(0.55f, 0.62f, 0.72f) * (0.12f + ((0.9f * _e703) * max((_e705 * 0.5f), max(_e671, 0f))))) * (1f - (0.3f * _e570))), vec3((-(_e701) * (0.35f + (0.55f * smoothstep(0.3f, 0.6f, fract((_e550 * 9.1f))))))));
}
let _e725 = phi_5140_;
let _e728 = given.uOwn[7i];
phi_5144_ = _e725;
if (_e728 < 0f) {
let _e738 = cPower;
param_73 = -(_e671);
let _e745 = cPos_f((&param_73));
phi_5144_ = mix(_e725, ((((mix(_e646, _e596, vec3((0.4f * _e640))) * mix(0.75f, 0.12f, _e458)) * (0.75f + (0.5f * _e572))) * mix((0.35f + (0.5f * _e738)), 1f, max(_e671, 0f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e745))), vec3(-(_e728)));
}
let _e753 = phi_5144_;
phi_5145_ = _e753;
if (_e728 > 0f) {
let _e755 = (_e508 * 1.1f);
let _e757 = cEdge;
let _e759 = lp_1[1u];
let _e774 = cSky;
phi_5145_ = mix(_e753, mix(((_e774 * 0.9f) + (((_e646 * 0.1f) * _e640) * _e440)), mix((((_e646 + vec3<f32>(0.06f, 0.06f, 0.06f)) * (0.4f + (1.1f * _e590))) * (1f + _e440)), (_e646 * 0.12f), vec3(max(_e671, 0f))), vec3(max(smoothstep((0.05f + _e755), _e755, _e757), (smoothstep(0.05f, 0.02f, abs(_e759)) * 0.7f)))), vec3(_e728));
}
let _e785 = phi_5145_;
let _e805 = cCol;
cCol = mix(_e805, ((_e785 + ((((vec3<f32>(1f, 0.9f, 0.6f) * pow(fract((_e550 * 11.3f)), 12f)) * _e511) * _e590) * 1.5f)) * (1f - ((0.85f * smoothstep(0.6f, 1f, _e458)) * (1f - (0.8f * max(max(_e728, 0f), (0.6f * max(_e671, 0f)))))))), vec3(_e548));
let _e811 = cT;
cT = (_e811 * (1f - (mix(0.4f, 0.7f, _e458) * _e548)));
cNear = _e548;
return;
}
fn cUp_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var sp: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var sh: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: i32;
var param_79: f32;
var l1_: vec2<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var l2_: vec2<f32>;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var l3_: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var l4_: vec2<f32>;
var param_101: vec2<f32>;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var l5_: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var tp: vec2<f32>;
var h_2: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: i32;
var param_120: f32;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: vec3<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
var phi_5146_: vec3<f32>;
var phi_5147_: vec3<f32>;
var phi_5148_: i32;
var phi_5149_: vec3<f32>;
var phi_5150_: vec3<f32>;
var phi_5151_: vec3<f32>;
var phi_5152_: i32;
var phi_5154_: vec3<f32>;
var phi_5155_: vec3<f32>;
var phi_5153_: i32;
var local_16: i32;
let _e465 = given.uRes[1u];
cPx = (1.3f / _e465);
let _e467 = (*p_9);
let _e468 = (*p_9);
let _e472 = (*p_9);
(*p_9) = (_e472 * (1f + (0.25f * dot(_e467, _e468))));
let _e474 = (*p_9);
cP = _e474;
let _e476 = given.uTime;
cSun = (vec2<f32>(0.2f, 0.1f) + (vec2<f32>(sin((_e476 * 0.05f)), cos((_e476 * 0.04f))) * 0.02f));
cHole = vec2<f32>(0.08f, 0.03f);
let _e484 = (*p_9);
let _e485 = cSun;
let _e487 = length((_e484 - _e485));
cSd = _e487;
let _e489 = given.uLevel;
let _e491 = (0.3f + (0.95f * _e489));
cPower = _e491;
let _e492 = (*p_9);
let _e493 = cSun;
sp = (_e492 - _e493);
let _e496 = sp[1u];
let _e498 = sp[0u];
let _e499 = atan2(_e496, _e498);
let _e505 = ((_e499 - (-2.3f + (0.7f * sin((_e476 * 0.13f))))) + 3.1415927f);
let _e511 = abs(((_e505 - (floor((_e505 / 6.2831855f)) * 6.2831855f)) - 3.1415927f));
let _e523 = given.uHits;
let _e526 = given.uCue;
let _e529 = (((exp(((-(_e511) * _e511) * 50f)) * exp((_e487 * -0.8f))) * smoothstep(0f, 0.12f, _e487)) * ((_e523 * 1.1f) + (_e526 * 0.6f)));
let _e530 = (*p_9);
let _e532 = (_e476 * 0.02f);
param_74 = (((_e530 * 2.7f) + vec2<f32>(_e532, (_e476 * -0.015f))) + vec2<f32>(3f, 3f));
let _e538 = noise_f((&param_74));
let _e541 = exp((_e487 * -3f));
let _e552 = ((((_e541 * 1.9f) + 0.03f) + (((0.55f * smoothstep(0.6f, 0.8f, _e538)) * (0.35f + _e489)) * exp((_e487 * -0.9f)))) + (1.2f * _e529));
cReach = _e552;
let _e559 = (0.6f * _e491);
let _e570 = ((((vec3<f32>(0.006f, 0.018f, 0.07f) + (vec3<f32>(0.11f, 0.03f, 0.05f) * _e541)) + (vec3<f32>(0.95f, 0.42f, 0.05f) * exp((_e487 * -6f)))) * (0.45f + _e559)) + ((vec3<f32>(1f, 0.85f, 0.6f) * ((2.2f * smoothstep(0.05f, 0.028f, _e487)) + (0.6f * exp((_e487 * -11f))))) * _e491));
let _e573 = given.uOwn[2i];
let _e574 = max(_e573, 0f);
let _e575 = -(_e573);
param_75 = _e575;
let _e576 = cPos_f((&param_75));
let _e577 = (_e574 > 0f);
phi_5146_ = _e570;
if _e577 {
phi_5146_ = mix(_e570, ((mix(vec3<f32>(0.5f, 0.64f, 0.74f), vec3<f32>(1.15f, 1.1f, 1f), vec3(exp((_e487 * -1.6f)))) * (0.75f + (0.25f * _e491))) + (vec3<f32>(1f, 0.95f, 0.85f) * smoothstep(0.06f, 0.02f, _e487))), vec3(_e574));
}
let _e591 = phi_5146_;
let _e592 = (_e576 > 0f);
phi_5147_ = _e591;
if _e592 {
let _e593 = (*p_9);
let _e594 = (_e593 * 26f);
param_76 = (floor(_e594) + vec2<f32>(3f, 3f));
let _e597 = hash22_f((&param_76));
sh = _e597;
let _e606 = sh[1u];
let _e609 = smoothstep(0.094f, 0.088f, _e487);
let _e610 = (*p_9);
let _e611 = cSun;
param_77 = (((_e610 - _e611) * 22f) + vec2<f32>(4f, 4f));
let _e615 = noise_f((&param_77));
phi_5147_ = mix(_e591, ((((mix(vec3<f32>(0.004f, 0.008f, 0.022f), vec3<f32>(0.06f, 0.1f, 0.17f), vec3(exp((_e487 * -2.2f)))) * (0.6f + _e559)) + ((vec3<f32>(0.5f, 0.6f, 0.75f) * (smoothstep(0.07f, 0f, length(((fract(_e594) - vec2<f32>(0.5f, 0.5f)) - ((_e597 - vec2<f32>(0.5f, 0.5f)) * 0.7f)))) * step(0.55f, _e606))) * (1f - _e609))) + ((vec3<f32>(0.2f, 0.28f, 0.4f) * exp((_e487 * -8f))) * _e491)) + ((vec3<f32>(0.9f, 0.92f, 0.95f) * _e609) * (0.55f + (0.5f * _e615)))), vec3(_e576));
}
let _e639 = phi_5147_;
cSky = _e639;
cCol = _e639;
cT = 1f;
cNear = 0f;
phi_5148_ = 0i;
loop {
let _e641 = phi_5148_;
if (_e641 < 5i) {
let _e643 = (_e641 + 1i);
param_78 = (_e643 / 2i);
param_79 = f32(_e641);
cSheet_f((&param_78), (&param_79));
local_16 = _e643;
continue;
} else {
break;
}
continuing {
let _e963 = local_16;
phi_5148_ = _e963;
}
}
let _e647 = given.uLow;
let _e655 = (vec2<f32>(sin((_e476 * 0.37f)), cos((_e476 * 0.29f))) * (0.004f + (0.02f * _e647)));
let _e656 = (vec2<f32>(-0.32f, -0.12f) + _e655);
let _e657 = (_e655 * 2f);
let _e660 = (vec2<f32>(-0.02f, -0.42f) + (_e655 * 1.6f));
let _e664 = (*p_9);
param_80 = _e664;
param_81 = vec2<f32>(-1.05f, -0.62f);
param_82 = _e656;
param_83 = 0.05f;
param_84 = 0.085f;
param_85 = 0.036f;
let _e665 = cPx;
param_86 = _e665;
let _e666 = cLimb_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86));
l1_ = _e666;
let _e667 = (*p_9);
param_87 = _e667;
param_88 = _e656;
param_89 = (vec2<f32>(0.12f, 0.3f) + _e657);
param_90 = -0.07f;
param_91 = 0.036f;
param_92 = 0.004f;
let _e668 = cPx;
param_93 = _e668;
let _e669 = cLimb_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
l2_ = _e669;
let _e670 = (*p_9);
param_94 = _e670;
param_95 = _e656;
param_96 = _e660;
param_97 = 0.08f;
param_98 = 0.026f;
param_99 = 0.012f;
let _e671 = cPx;
param_100 = _e671;
let _e672 = cLimb_f((&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
l3_ = _e672;
let _e675 = (*p_9);
param_101 = _e675;
param_102 = ((_e656 * 0.75f) + vec2<f32>(-0.2625f, -0.155f));
param_103 = (vec2<f32>(-0.55f, 0.4f) + _e657);
param_104 = 0.09f;
param_105 = 0.03f;
param_106 = 0.003f;
let _e676 = cPx;
param_107 = _e676;
let _e677 = cLimb_f((&param_101), (&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
l4_ = _e677;
let _e678 = (*p_9);
param_108 = _e678;
param_109 = _e660;
param_110 = (vec2<f32>(0.62f, -0.3f) + (_e655 * 2.4f));
param_111 = -0.06f;
param_112 = 0.012f;
param_113 = 0.002f;
let _e679 = cPx;
param_114 = _e679;
let _e680 = cLimb_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
l5_ = _e680;
let _e682 = l1_[0u];
let _e684 = l2_[0u];
let _e687 = l3_[0u];
let _e689 = l4_[0u];
let _e693 = l5_[0u];
let _e696 = l1_[1u];
let _e698 = l2_[1u];
let _e699 = l2_[0u];
let _e702 = l3_[1u];
let _e703 = l3_[0u];
let _e706 = l4_[1u];
let _e707 = l4_[0u];
let _e710 = l5_[1u];
let _e711 = l5_[0u];
let _e712 = mix(mix(mix(mix(_e696, _e698, _e699), _e702, _e703), _e706, _e707), _e710, _e711);
let _e715 = given.uOwn[5i];
let _e718 = (max(max(max(_e682, _e684), max(_e687, _e689)), _e693) * (1f - abs(_e715)));
let _e724 = (vec3<f32>(0.003f, 0.0025f, 0.003f) + ((((vec3<f32>(0.5f, 0.2f, 0.04f) * _e491) * _e552) * smoothstep(0.35f, 1f, _e712)) * 0.5f));
phi_5149_ = _e724;
if _e577 {
phi_5149_ = mix(_e724, (vec3<f32>(0.05f, 0.035f, 0.028f) * (1f + smoothstep(0f, 1f, _e712))), vec3(_e574));
}
let _e731 = phi_5149_;
phi_5150_ = _e731;
if _e592 {
param_115 = _e575;
let _e732 = cPos_f((&param_115));
phi_5150_ = (_e731 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e732)));
}
let _e737 = phi_5150_;
let _e740 = given.uOwn[6i];
phi_5151_ = _e737;
if (_e740 < 0f) {
phi_5151_ = mix(_e737, (vec3<f32>(0.5f, 0.57f, 0.66f) * (0.15f + (0.6f * max(_e574, _e559)))), vec3((-(_e740) * smoothstep(-0.1f, 0.5f, _e712))));
}
let _e752 = phi_5151_;
let _e753 = cCol;
cCol = mix(_e753, _e752, vec3(_e718));
let _e758 = cT;
cT = (_e758 * (1f - (0.9f * _e718)));
if (_e715 > 0f) {
let _e761 = (*p_9);
let _e762 = cHole;
let _e765 = ((_e761 - _e762) - (_e655 * 0.5f));
tp = _e765;
let _e766 = length(_e765);
let _e768 = tp[1u];
let _e770 = tp[0u];
phi_5152_ = 0i;
loop {
let _e776 = phi_5152_;
if (_e776 < 2i) {
let _e778 = (_e776 == 0i);
let _e779 = select(9f, 17f, _e778);
let _e781 = f32(_e776);
let _e783 = ((((atan2(_e768, (_e770 + 0.00001f)) * 0.15915494f) + 0.5f) * _e779) + (_e781 * 0.37f));
let _e784 = floor(_e783);
let _e788 = (_e784 - (floor((_e784 / _e779)) * _e779));
param_116 = vec2<f32>((_e788 + 2f), ((_e781 * 7f) + 1f));
let _e793 = hash22_f((&param_116));
h_2 = _e793;
let _e796 = h_2[1u];
let _e798 = (select(0.2f, 0.1f, _e778) + (0.22f * _e796));
let _e802 = h_2[0u];
let _e807 = h_2[1u];
let _e815 = ((((((fract(_e783) - 0.5f) - ((_e802 - 0.5f) * 0.45f)) - (0.03f * sin(((_e766 * 9f) + (_e807 * 20f))))) / _e779) * 6.2831855f) * _e766);
let _e817 = h_2[1u];
let _e825 = (((select(0.1f, 0.045f, _e778) * (0.6f + (0.8f * _e817))) * smoothstep((_e798 - 0.03f), (_e798 + 0.75f), _e766)) + 0.003f);
let _e826 = cPx;
let _e828 = cPx;
let _e836 = h_2[0u];
let _e838 = (((smoothstep((_e825 + _e826), (_e825 - _e828), abs(_e815)) * smoothstep(_e798, (_e798 + 0.05f), _e766)) * _e715) * step(0.12f, _e836));
let _e839 = (_e815 / _e825);
param_117 = vec2<f32>(((_e839 * 3f) + (_e788 * 9f)), (_e766 * 26f));
let _e845 = noise_f((&param_117));
param_118 = _e575;
let _e846 = cPos_f((&param_118));
let _e867 = mix((vec3<f32>(0.006f, 0.005f, 0.005f) + ((((((vec3<f32>(0.5f, 0.25f, 0.08f) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.42f, 0.62f, 1f), vec3(_e846))) * _e491) * (_e552 + 0.1f)) * smoothstep(0.9f, -0.6f, _e839)) * 0.5f) * (0.5f + _e845))), ((vec3<f32>(0.16f, 0.12f, 0.1f) * (0.6f + (0.8f * _e845))) * (0.8f - (0.5f * _e839))), vec3((0.75f * _e574)));
let _e870 = given.uOwn[7i];
phi_5154_ = _e867;
if (_e870 < 0f) {
phi_5154_ = mix(_e867, (vec3<f32>(0.02f, 0.016f, 0.016f) * select(1f, 3f, _e778)), vec3(-(_e870)));
}
let _e878 = phi_5154_;
phi_5155_ = _e878;
if (_e870 > 0f) {
let _e880 = cSky;
phi_5155_ = mix(_e878, mix(_e880, mix(vec3<f32>(0.7f, 0.7f, 0.7f), vec3<f32>(0.02f, 0.02f, 0.02f), vec3(_e574)), vec3(max(smoothstep(0.7f, 1f, abs(_e839)), (0.6f * step(0.62f, _e845))))), vec3(_e870));
}
let _e893 = phi_5155_;
let _e894 = cCol;
cCol = mix(_e894, _e893, vec3(_e838));
let _e899 = cT;
cT = (_e899 * (1f - (0.9f * _e838)));
continue;
} else {
break;
}
continuing {
phi_5152_ = (_e776 + 1i);
}
}
}
phi_5153_ = 5i;
loop {
let _e903 = phi_5153_;
if (_e903 < 7i) {
param_119 = (_e903 - 2i);
param_120 = f32(_e903);
cSheet_f((&param_119), (&param_120));
continue;
} else {
break;
}
continuing {
phi_5153_ = (_e903 + 1i);
}
}
let _e908 = cCol;
param_121 = vec2<f32>(((_e499 * 5f) + _e532), 2f);
let _e912 = noise_f((&param_121));
param_122 = vec2<f32>(((_e499 * 13f) - (_e476 * 0.03f)), 7f);
let _e917 = noise_f((&param_122));
let _e918 = (_e912 * _e917);
let _e932 = cNear;
param_123 = 4f;
let _e937 = kindColour_f((&param_123));
let _e940 = cNear;
param_124 = ((_e908 + ((((((((mix(vec3<f32>(1f, 0.62f, 0.24f), vec3<f32>(0.252f, 0.372f, 0.6f), vec3(_e576)) * (1f - (0.6f * _e574))) * _e918) * _e918) * 3f) * exp((_e487 * -2.6f))) * _e491) * 0.4f) * (1f - (0.7f * _e932)))) + ((mix(vec3<f32>(1f, 0.8f, 0.5f), _e937, vec3<f32>(0.25f, 0.25f, 0.25f)) * _e529) * (1f - (0.6f * _e940))));
let _e947 = (*p_9);
param_125 = _e947;
let _e948 = cPx;
param_126 = _e948;
param_127 = (0.3f + (0.5f * _e491));
let _e949 = cFall_f((&param_124), (&param_125), (&param_126), (&param_127));
let _e952 = (*p_9);
let _e953 = (*p_9);
return (_e949 / vec3((1f + ((0.8f - (0.55f * _e574)) * dot(_e952, _e953)))));
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec3<f32>;
var phi_5222_: vec3<f32>;
let _e404 = given.uVar;
if (_e404 < 0.5f) {
let _e406 = (*p_10);
param_128 = _e406;
let _e407 = cUp_f((&param_128));
phi_5222_ = _e407;
} else {
let _e408 = (*p_10);
param_129 = _e408;
let _e409 = cFloor_f((&param_129));
phi_5222_ = _e409;
}
let _e411 = phi_5222_;
param_130 = (_e411 * 1.05f);
let _e413 = screenOf_f((&param_130));
return _e413;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_131: f32;
var phi_5223_: f32;
let _e403 = given.uStand[0u];
param_131 = _e403;
let _e404 = rot_f((&param_131));
let _e405 = (*p_11);
(*p_11) = (_e404 * _e405);
let _e409 = given.uBend[0u];
if (_e409 > 1.5f) {
let _e411 = (6.2831855f / _e409);
let _e412 = (*p_11);
let _e413 = length(_e412);
if (_e413 > 0.00001f) {
let _e416 = (*p_11)[1u];
let _e418 = (*p_11)[0u];
phi_5223_ = atan2(_e416, _e418);
} else {
phi_5223_ = 0f;
}
let _e421 = phi_5223_;
let _e428 = abs(((_e421 - (floor((_e421 / _e411)) * _e411)) - (3.1415927f / _e409)));
(*p_11) = (vec2<f32>(cos(_e428), sin(_e428)) * _e413);
}
let _e435 = given.uBend[1u];
let _e437 = (*p_11);
let _e438 = (*p_11);
let _e443 = (*p_11);
(*p_11) = (_e443 * max(0.2f, (1f + ((0.55f * _e435) * dot(_e437, _e438)))));
let _e447 = given.uBend[2u];
let _e450 = (*p_11)[1u];
let _e453 = given.uTime;
let _e457 = (*p_11)[1u];
let _e465 = (*p_11)[0u];
let _e470 = (*p_11)[0u];
let _e479 = (*p_11);
(*p_11) = (_e479 + (vec2<f32>((sin(((_e450 * 9f) + (_e453 * 0.53f))) + (0.6f * sin(((_e457 * 21f) - (_e453 * 0.71f))))), (sin(((_e465 * 8f) - (_e453 * 0.47f))) + (0.6f * sin(((_e470 * 19f) + (_e453 * 0.67f)))))) * (0.02f * _e447)));
let _e481 = (*p_11);
let _e484 = given.uStand[3u];
let _e488 = given.uStand;
return ((_e481 / vec2(_e484)) + _e488.yz);
}
fn main_1() {
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec3<f32>;
var param_135: vec2<f32>;
var param_136: vec3<f32>;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var phi_5088_: vec2<f32>;
var phi_5089_: vec3<f32>;
let _e408 = gl_FragCoord_1[0u];
let _e411 = given.uRes[1u];
let _e413 = gl_FragCoord_1[1u];
let _e415 = gl_FragCoord_1;
let _e420 = vec4<f32>(_e408, (_e411 - _e413), _e415.z, _e415.w).xy;
let _e422 = given.uRes;
let _e426 = ((_e420 - (_e422 * 0.5f)) / vec2(_e411));
let _e428 = given.uSize;
let _e431 = (_e426 / vec2((0.5f + _e428)));
let _e433 = given.uWorld;
let _e434 = (_e433 > 0.5f);
phi_5088_ = _e431;
if _e434 {
param_132 = _e431;
let _e435 = worldStand_f((&param_132));
phi_5088_ = _e435;
}
let _e437 = phi_5088_;
param_133 = _e437;
let _e438 = render_f((&param_133));
let _e439 = max(_e438, vec3<f32>(0f, 0f, 0f));
phi_5089_ = _e439;
if _e434 {
param_134 = _e439;
param_135 = _e426;
let _e440 = worldColour_f((&param_134), (&param_135));
phi_5089_ = _e440;
}
let _e442 = phi_5089_;
param_136 = _e442;
let _e444 = given.uHue;
param_137 = _e444;
let _e445 = hueShift_f((&param_136), (&param_137));
param_138 = _e445;
let _e446 = grade_f((&param_138));
let _e448 = given.uTime;
param_139 = (_e420 + vec2((fract(_e448) * 91.7f)));
let _e453 = hash21_f((&param_139));
let _e458 = clamp((_e446 + vec3(((_e453 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e458.x, _e458.y, _e458.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
