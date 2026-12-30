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
var<private> sqPx: f32;
var<private> sqHalf: vec2<f32>;
var<private> sqM: vec2<f32>;
var<private> sqFold: f32;
var<private> sqLoud: f32;
var<private> sqHue: vec3<f32>;
var<private> sqStruck: f32;
var<private> sqCloud: f32;
var<private> sqWob: f32;
var<private> sqGrain: f32;
var<private> sqP: vec2<f32>;
var<private> sqGrid: vec2<f32>;
var<private> sqAt: vec2<f32>;
var<private> sqTooth: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e382 = (*p);
(*p) = fract((_e382 * vec2<f32>(105.354f, 406.228f)));
let _e385 = (*p);
let _e386 = (*p);
let _e389 = (*p);
(*p) = (_e389 + vec2(dot(_e385, (_e386 + vec2<f32>(47.04f, 47.04f)))));
let _e393 = (*p)[0u];
let _e395 = (*p)[1u];
return fract((_e393 * _e395));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e382 = (*c);
let _e390 = (*c)[2u];
let _e394 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e382.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e394)) * _e390);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e384 = (*c_1);
let _e389 = (*c_1);
let _e395 = (*c_1)[2u];
let _e397 = (*c_1)[1u];
let _e400 = mix(vec4<f32>(_e384.z, _e384.y, -1f, 0.6666667f), vec4<f32>(_e389.y, _e389.z, 0f, -0.33333334f), vec4(step(_e395, _e397)));
q = _e400;
let _e403 = (*c_1)[0u];
let _e408 = (*c_1)[0u];
let _e413 = q[0u];
let _e414 = (*c_1)[0u];
r = mix(vec4<f32>(_e400.x, _e400.y, _e400.w, _e403), vec4<f32>(_e408, _e400.y, _e400.z, _e400.x), vec4(step(_e413, _e414)));
let _e419 = r[0u];
let _e421 = r[3u];
let _e423 = r[1u];
let _e425 = (_e419 - min(_e421, _e423));
let _e427 = r[2u];
let _e428 = r[3u];
let _e429 = r[1u];
let _e436 = r[0u];
let _e439 = r[0u];
return vec3<f32>(abs((_e427 + ((_e428 - _e429) / ((6f * _e425) + 0.000001f)))), (_e425 / (_e436 + 0.000001f)), _e439);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4500_: bool;
let _e386 = given.uCalm;
let _e387 = (_e386 <= 0f);
phi_4500_ = _e387;
if _e387 {
let _e389 = given.uPull;
phi_4500_ = (_e389 <= 0f);
}
let _e392 = phi_4500_;
if _e392 {
let _e393 = (*c_2);
return _e393;
}
let _e394 = (*c_2);
param = _e394;
let _e395 = gradeToHsv_f((&param));
h = _e395;
let _e397 = given.uArcMid;
let _e399 = given.uArcWide;
let _e401 = h[0u];
let _e409 = h[1u];
let _e412 = h[2u];
param_1 = vec3<f32>(fract((_e397 + (_e399 * sin((6.2831855f * (_e401 - 0.32f)))))), (_e409 * 0.9f), _e412);
let _e414 = gradeToRgb_f((&param_1));
let _e415 = (*c_2);
let _e417 = given.uPull;
(*c_2) = mix(_e415, _e414, vec3(_e417));
let _e420 = (*c_2);
let _e422 = (*c_2);
(*c_2) = mix(_e422, vec3(dot(_e420, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e386));
let _e426 = min(_e386, 0.5f);
let _e427 = (*c_2);
return ((_e427 * (1f - (0.2f * _e426))) + vec3((0.024f * _e426)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e383 = (*turn);
let _e384 = (_e383 * 6.2831855f);
let _e385 = cos(_e384);
let _e386 = (*c_3);
let _e388 = (*c_3);
let _e393 = (*c_3);
return (((_e386 * _e385) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e388) * sin(_e384))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e393)) * (1f - _e385)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e382 = (*c_4);
return dot(_e382, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4868_: f32;
var phi_4869_: vec3<f32>;
var phi_4870_: f32;
let _e386 = (*c_5);
let _e390 = given.uTouch[0u];
(*c_5) = (min(_e386, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e390)));
let _e394 = (*c_5);
let _e397 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e394, vec3((1f + (select(1.1f, 0.7f, (_e397 < 0f)) * _e397)))), vec3<f32>(0f, 0f, 0f));
let _e405 = (*c_5);
param_2 = _e405;
let _e406 = worldLight_f((&param_2));
let _e409 = given.uTouch[3u];
phi_4868_ = _e406;
if (_e409 > 0f) {
let _e411 = (*c_5);
(*c_5) = max((_e411 + vec3((_e409 * (1f - (2f * min(_e406, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e419 = (*c_5);
param_3 = _e419;
let _e420 = worldLight_f((&param_3));
phi_4868_ = _e420;
}
let _e422 = phi_4868_;
let _e424 = given.uToned;
if (_e424 > 0f) {
let _e426 = clamp(_e422, 0f, 1f);
if (_e426 < 0.5f) {
let _e430 = given.uTones[0i];
let _e433 = given.uTones[1i];
phi_4869_ = mix(_e430, _e433, vec3(smoothstep(0f, 0.5f, _e426)));
} else {
let _e439 = given.uTones[1i];
let _e442 = given.uTones[2i];
phi_4869_ = mix(_e439, _e442, vec3(smoothstep(0.5f, 1f, _e426)));
}
let _e447 = phi_4869_;
let _e448 = (*c_5);
(*c_5) = mix(_e448, _e447, vec3(_e424));
}
let _e451 = (*c_5);
param_4 = _e451;
let _e452 = worldLight_f((&param_4));
let _e454 = (*c_5);
let _e457 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e452), _e454, vec3((1f + (select(1.2f, 1f, (_e457 < 0f)) * _e457)))), vec3<f32>(0f, 0f, 0f));
let _e467 = given.uMist[3u];
if (_e467 > 0f) {
let _e470 = (*p_1)[1u];
let _e472 = clamp((0.5f + _e470), 0f, 1f);
let _e474 = given.uMistFrom;
if (_e474 < 0f) {
phi_4870_ = mix(1f, (1f - _e472), -(_e474));
} else {
phi_4870_ = mix(1f, _e472, _e474);
}
let _e481 = phi_4870_;
let _e482 = (*c_5);
let _e484 = given.uMist;
(*c_5) = mix(_e482, _e484.xyz, vec3(clamp((_e467 * mix(1f, (1.4f * _e481), abs(_e474))), 0f, 1f)));
}
let _e493 = (*c_5);
let _e495 = given.uEdge;
let _e496 = (*p_1);
return (_e493 * (1f - (_e495 * smoothstep(0.3f, 1.05f, length((_e496 * vec2<f32>(0.8f, 1.1f)))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e382 = (*a);
let _e383 = cos(_e382);
let _e384 = (*a);
let _e385 = sin(_e384);
return mat2x2<f32>(vec2<f32>(_e383, -(_e385)), vec2<f32>(_e385, _e383));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e387 = (*p_2);
let _e388 = floor(_e387);
let _e389 = (*p_2);
let _e390 = fract(_e389);
f = ((_e390 * _e390) * (vec2<f32>(3f, 3f) - (_e390 * 2f)));
param_5 = _e388;
let _e395 = hash21_f((&param_5));
param_6 = (_e388 + vec2<f32>(1f, 0f));
let _e397 = hash21_f((&param_6));
let _e399 = f[0u];
param_7 = (_e388 + vec2<f32>(0f, 1f));
let _e402 = hash21_f((&param_7));
param_8 = (_e388 + vec2<f32>(1f, 1f));
let _e404 = hash21_f((&param_8));
let _e405 = f[0u];
let _e408 = f[1u];
return mix(mix(_e395, _e397, _e399), mix(_e402, _e404, _e405), _e408);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_4676_: f32;
var phi_4675_: f32;
var phi_4674_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4676_ = 0.5f;
phi_4675_ = 0f;
phi_4674_ = 0i;
loop {
let _e385 = phi_4676_;
let _e387 = phi_4675_;
let _e389 = phi_4674_;
local = _e387;
if (_e389 < 5i) {
let _e391 = (*p_3);
param_9 = _e391;
let _e392 = noise_f((&param_9));
param_10 = 0.5f;
let _e395 = rot_f((&param_10));
let _e396 = (*p_3);
(*p_3) = (((_e395 * _e396) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e385 * 0.5f);
local_2 = (_e387 + (_e385 * _e392));
continue;
} else {
break;
}
continuing {
let _e406 = local_1;
phi_4676_ = _e406;
let _e409 = local_2;
phi_4675_ = _e409;
phi_4674_ = (_e389 + 1i);
}
}
let _e403 = local;
return _e403;
}
fn sqSq_f(x: ptr<function, f32>) -> f32 {
let _e382 = (*x);
let _e383 = (*x);
return (_e382 * _e383);
}
fn sqWash_f(ground: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>, dens: ptr<function, f32>, d: ptr<function, f32>, q_1: ptr<function, vec2<f32>>, r_1: ptr<function, vec4<f32>>) -> vec3<f32> {
var param_11: f32;
var param_12: f32;
var param_13: f32;
var w: vec2<f32>;
var phi_4692_: f32;
var phi_4693_: f32;
var phi_1665_: bool;
var phi_4697_: vec3<f32>;
var phi_4698_: vec3<f32>;
var phi_4704_: vec3<f32>;
var phi_4700_: vec2<f32>;
var phi_4701_: f32;
var phi_4705_: f32;
var phi_4712_: vec3<f32>;
let _e391 = sqPx;
let _e393 = given.uSpace;
let _e397 = max(_e391, (0.0008f + ((0.0026f * _e393) * _e393)));
let _e400 = given.uOwn[7i];
phi_4692_ = _e397;
if (_e400 > 0f) {
let _e402 = sqCloud;
let _e407 = sqCloud;
let _e410 = sqWob;
let _e415 = (*d);
(*d) = (_e415 + (_e400 * ((0.036f * (_e407 - 0.36f)) + (0.012f * (_e410 - 0.5f)))));
phi_4692_ = (_e397 + (_e400 * (0.008f + (0.016f * _e402))));
}
let _e418 = phi_4692_;
let _e420 = (*d);
let _e421 = smoothstep(-(_e418), _e418, _e420);
let _e422 = (*d);
let _e423 = max(_e422, 0f);
phi_4693_ = _e421;
if (_e400 < 0f) {
let _e426 = sqWob;
let _e432 = sqLoud;
phi_4693_ = (_e421 * mix(1f, clamp((((1f - smoothstep(0.0045f, (0.0075f + _e418), (_e423 + (0.004f * (_e426 - 0.5f))))) + (0.1f * _e432)) + 0.06f), 0f, 1f), -(_e400)));
}
let _e441 = phi_4693_;
let _e444 = (*r_1)[0u];
let _e448 = exp((-(_e423) / (0.003f + (0.0012f * _e444))));
param_11 = ((_e423 - 0.011f) * 124.99999f);
let _e451 = sqSq_f((&param_11));
let _e454 = (*q_1);
let _e456 = (*r_1)[1u];
let _e459 = (*r_1)[1u];
let _e471 = sqCloud;
let _e475 = (*q_1);
let _e476 = (*r_1);
let _e484 = (*r_1)[2u];
let _e487 = sqWob;
let _e490 = (((length((_e475 - ((_e476.zw - vec2<f32>(0.5f, 0.5f)) * 1.3f))) - 0.35f) - (0.5f * _e484)) + ((_e487 - 0.5f) * 0.5f));
let _e491 = (*r_1)[0u];
let _e503 = ((((0.84f - (0.04f * _e393)) + (0.3f * dot(_e454, (vec2<f32>(cos((_e456 * 6.2831855f)), sin((_e459 * 6.2831855f))) * 0.5f)))) + ((0.28f + (0.5f * _e393)) * (_e471 - 0.5f))) + (step(0.62f, _e491) * ((-0.22f * (1f - smoothstep(-0.5f, 0.1f, _e490))) + (0.24f * exp(((-(_e490) * _e490) * 160f))))));
let _e504 = (*ink);
let _e507 = sqCloud;
let _e510 = (_e423 + ((_e507 - 0.5f) * 0.02f));
let _e512 = given.uVar;
param_12 = ((_e510 - 0.0145f) * 555.55554f);
let _e517 = sqSq_f((&param_12));
let _e524 = (*dens);
let _e530 = given.uKeys;
let _e537 = sqGrain;
let _e542 = given.uTexture;
let _e548 = (*ground);
let _e549 = (*ink);
let _e553 = (_e548 * pow(_e549, vec3(max(((_e524 * _e441) * ((((_e503 + (_e512 * (((smoothstep(0.01f, 0.018f, _e510) * 0.16f) + (0.03f * exp(-(_e517)))) - 0.09f))) + (((1f - (0.4f * _e393)) + (0.5f * _e530)) * _e448)) - (0.1f * exp(-(_e451)))) + ((_e537 - 0.5f) * ((0.22f + (0.5f * (1f - dot(_e504, vec3<f32>(0.3f, 0.5f, 0.2f))))) + (0.3f * _e542))))), 0f))));
let _e556 = given.uOwn[2i];
let _e557 = (_e556 == 0f);
phi_1665_ = _e557;
if _e557 {
let _e560 = given.uOwn[3i];
phi_1665_ = (_e560 == 0f);
}
let _e563 = phi_1665_;
if _e563 {
return _e553;
}
let _e566 = given.uOwn[3i];
let _e567 = max(_e566, 0f);
let _e569 = max(-(_e566), 0f);
phi_4697_ = _e553;
if (_e556 < 0f) {
let _e571 = (*ink);
let _e575 = sqGrain;
let _e584 = sqLoud;
let _e588 = (*ground);
let _e591 = sqStruck;
let _e595 = (*ground);
phi_4697_ = mix(_e553, mix(_e595, mix(((_e571 * (((0.97f + (0.22f * (_e503 - 0.84f))) + (0.1f * (_e575 - 0.5f))) - ((0.1f * _e448) * (1f - _e567)))) * (0.92f + (0.16f * _e584))), ((_e588 * 0.5f) + vec3<f32>(0.5f, 0.5f, 0.5f)), vec3((0.75f * _e591))), vec3(_e441)), vec3(-(_e556)));
}
let _e602 = phi_4697_;
phi_4698_ = _e602;
if (_e556 > 0f) {
let _e604 = sqLoud;
let _e608 = given.uLevel;
let _e611 = (*dens);
let _e623 = (*r_1)[3u];
let _e624 = sqLoud;
let _e630 = ((((((0.5f + (0.62f * _e604)) + (0.12f * _e608)) * mix(0.35f, 1f, clamp(_e611, 0f, 1f))) * (0.86f + (0.25f * (_e503 - 0.84f)))) * (1f - (0.4f * _e448))) * (0.28f + (0.72f * smoothstep(0.2f, 0.5f, (_e623 + (0.3f * _e624))))));
let _e631 = (*ink);
let _e632 = (*ink);
let _e634 = (*ink);
let _e638 = (*ground);
let _e639 = (*ink);
let _e642 = (*d);
let _e647 = (*d);
let _e652 = mix((_e638 + ((((_e639 * _e630) * 0.24f) * exp((min(_e642, 0f) * 100f))) * smoothstep(-0.022f, -0.012f, _e647))), ((mix((_e631 * _e632), _e634, vec3<f32>(0.45f, 0.45f, 0.45f)) * _e630) * 1.25f), vec3(_e441));
phi_4698_ = mix(_e602, (_e652 / (vec3<f32>(1f, 1f, 1f) + ((_e652 * 0.12f) * _e652))), vec3(_e556));
}
let _e660 = phi_4698_;
phi_4704_ = _e660;
if (_e567 > 0f) {
let _e662 = (*q_1);
let _e663 = (*q_1);
let _e664 = (_e662 * _e663);
let _e665 = (_e664 * _e664);
let _e666 = (*q_1);
let _e668 = (*q_1);
let _e675 = exp((_e423 * -111.111115f));
let _e676 = dot(((_e666 * _e665) / vec2((length((_e668 * _e665)) + 0.25f))), vec2<f32>(-0.55f, 0.83f));
let _e677 = (*q_1);
let _e680 = (*r_1)[1u];
param_13 = ((dot(_e677, vec2<f32>(0.62f, -0.78f)) + 0.62f) + (0.3f * (_e680 - 0.5f)));
let _e684 = sqSq_f((&param_13));
let _e696 = (*q_1);
let _e702 = (*r_1)[2u];
let _e710 = (*d);
let _e714 = (*d);
phi_4704_ = mix(_e660, mix((_e660 * (1f - (0.75f * ((exp((min(_e710, 0f) * 124.99999f)) * smoothstep(-0.022f, -0.012f, _e714)) * (0.55f - (0.45f * clamp((_e676 * 1.5f), -1f, 1f))))))), (((_e660 * ((1f + ((0.62f * _e676) * _e675)) - (0.12f * _e675))) * (0.94f + (0.14f * dot(_e696, vec2<f32>(-0.4f, 0.5f))))) + (((vec3<f32>(1f, 0.97f, 0.92f) * (exp((_e684 * -18f)) * smoothstep(0.004f, 0.012f, _e423))) * (0.07f + (0.16f * _e702))) * mix(1f, 0.4f, clamp(_e556, 0f, 1f)))), vec3(_e441)), vec3(_e567));
}
let _e730 = phi_4704_;
phi_4712_ = _e730;
if (_e569 > 0f) {
let _e732 = (*r_1)[2u];
if (_e732 > 0.5f) {
let _e734 = sqP;
phi_4700_ = _e734;
} else {
let _e735 = sqP;
phi_4700_ = _e735.yx;
}
let _e738 = phi_4700_;
w = _e738;
let _e739 = sqPx;
let _e743 = (*r_1)[3u];
let _e745 = (560f + (260f * _e743));
let _e747 = w[0u];
let _e750 = w[1u];
let _e757 = w[1u];
let _e762 = (*r_1)[1u];
if (_e762 > 0.55f) {
let _e764 = w[0u];
let _e765 = w[1u];
let _e766 = (*r_1)[0u];
phi_4701_ = sin(((_e764 + (_e765 * (_e766 - 0.3f))) * 190f));
} else {
phi_4701_ = 0f;
}
let _e773 = phi_4701_;
let _e784 = (*q_1);
let _e793 = (*q_1)[0u];
let _e796 = (*q_1)[1u];
if (abs(_e793) > abs(_e796)) {
let _e800 = sqP[1u];
phi_4705_ = _e800;
} else {
let _e802 = sqP[0u];
phi_4705_ = _e802;
}
let _e804 = phi_4705_;
let _e805 = sqPx;
let _e815 = sqHue;
phi_4712_ = mix(_e730, mix(_e730, mix((((_e730 * (1f + ((1f - smoothstep(0.0009f, 0.0026f, _e739)) * ((0.2f * (sin(((_e747 * _e745) + (1.5f * sin(((_e750 * _e745) * 0.5f))))) * sin(((_e757 * _e745) * 0.55f)))) + (0.12f * _e773))))) * (0.84f + (0.26f * smoothstep(0f, 0.03f, _e423)))) * (1f + ((0.16f * dot(_e784, vec2<f32>(-0.4f, 0.5f))) * exp((_e423 * -62.499996f))))), mix(_e815, vec3<f32>(0.93f, 0.9f, 0.84f), vec3((0.5f + (0.4f * _e530)))), vec3((((1f - smoothstep(0.0006f, (0.0016f + _e805), abs((_e423 - 0.0085f)))) * smoothstep(-0.2f, 0.3f, sin((_e804 * 330f)))) * 0.75f))), vec3(_e441)), vec3(_e569));
}
let _e828 = phi_4712_;
return _e828;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_385_: bool;
var phi_392_: bool;
var phi_399_: bool;
let _e383 = (*uv)[0u];
let _e384 = (_e383 < 0f);
phi_385_ = _e384;
if !(_e384) {
let _e386 = (*uv)[0u];
phi_385_ = (_e386 > 1f);
}
let _e389 = phi_385_;
phi_392_ = _e389;
if !(_e389) {
let _e392 = (*uv)[1u];
phi_392_ = (_e392 < 0f);
}
let _e395 = phi_392_;
phi_399_ = _e395;
if !(_e395) {
let _e398 = (*uv)[1u];
phi_399_ = (_e398 > 1f);
}
let _e401 = phi_399_;
if _e401 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e402 = (*uv);
let _e403 = textureSample(uMapT, uMapS, _e402);
return _e403;
}
fn sqWarm_f(t: ptr<function, f32>) -> vec3<f32> {
let _e382 = (*t);
let _e386 = (*t);
let _e390 = (*t);
let _e394 = (*t);
return mix(mix(mix(mix(vec3<f32>(0.4f, 0.17f, 0.24f), vec3<f32>(0.7f, 0.27f, 0.22f), vec3(smoothstep(0f, 0.3f, _e382))), vec3<f32>(0.86f, 0.5f, 0.25f), vec3(smoothstep(0.25f, 0.52f, _e386))), vec3<f32>(0.95f, 0.74f, 0.38f), vec3(smoothstep(0.48f, 0.74f, _e390))), vec3<f32>(0.985f, 0.91f, 0.66f), vec3(smoothstep(0.7f, 1f, _e394)));
}
fn sqCool_f(t_1: ptr<function, f32>) -> vec3<f32> {
let _e382 = (*t_1);
let _e386 = (*t_1);
let _e390 = (*t_1);
let _e394 = (*t_1);
return mix(mix(mix(mix(vec3<f32>(0.2f, 0.23f, 0.4f), vec3<f32>(0.22f, 0.39f, 0.49f), vec3(smoothstep(0f, 0.3f, _e382))), vec3<f32>(0.4f, 0.5f, 0.48f), vec3(smoothstep(0.25f, 0.52f, _e386))), vec3<f32>(0.67f, 0.73f, 0.6f), vec3(smoothstep(0.48f, 0.74f, _e390))), vec3<f32>(0.9f, 0.91f, 0.78f), vec3(smoothstep(0.7f, 1f, _e394)));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e382 = (*x_1);
let _e384 = (clamp(_e382, 0f, 1f) * 15f);
let _e386 = i32(floor(_e384));
let _e389 = given.uBands[_e386];
let _e394 = given.uBands[min((_e386 + 1i), 15i)];
return mix(_e389, _e394, fract(_e384));
}
fn sqWrap_f(x_2: ptr<function, f32>) -> f32 {
let _e382 = (*x_2);
return abs((fract((_e382 + 0.5f)) - 0.5f));
}
fn sqRing_f() -> f32 {
let _e383 = given.uOwn[6i];
return (0.27f / max(_e383, 0.0001f));
}
fn sqSeen_f(c_6: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e384 = given.uOwn[6i];
if (_e384 > 0f) {
let _e386 = sqRing_f();
let _e388 = (*c_6)[1u];
let _e393 = (*c_6)[0u];
let _e395 = sqHalf[0u];
let _e398 = (_e393 / mix(_e386, (_e395 * 0.31830987f), _e384));
(*c_6) = ((vec2<f32>(sin(_e398), cos(_e398)) * ((_e388 / (1f + _e384)) + _e386)) - vec2<f32>(0f, (_e386 - (0.27f * _e384))));
}
let _e409 = given.uOwn[5i];
if (_e409 > 0f) {
let _e412 = (*c_6)[1u];
let _e414 = max((_e412 + 0.5f), -0.2f);
let _e415 = (_e409 * 1.3513514f);
let _e418 = (_e414 / (1f + (_e415 * _e414)));
let _e420 = (*c_6)[0u];
(*c_6) = vec2<f32>((_e420 * (1f - (_e415 * _e418))), (_e418 - 0.5f));
}
let _e426 = (*c_6);
return _e426;
}
fn sqPigment_f(c_7: ptr<function, vec2<f32>>, row: ptr<function, f32>, odd: ptr<function, f32>, r_2: ptr<function, vec4<f32>>, dens_1: ptr<function, f32>) -> vec3<f32> {
var param_14: vec2<f32>;
var uv_1: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var m: vec4<f32>;
var param_20: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var phi_806_: bool;
var phi_4677_: vec3<f32>;
var phi_4685_: vec3<f32>;
var phi_4679_: vec3<f32>;
var phi_4690_: vec3<f32>;
var phi_4691_: vec3<f32>;
let _e400 = given.uOwn[5i];
let _e401 = (_e400 > 0f);
phi_806_ = _e401;
if !(_e401) {
let _e405 = given.uOwn[6i];
phi_806_ = (_e405 > 0f);
}
let _e408 = phi_806_;
if _e408 {
let _e409 = (*c_7);
param_14 = _e409;
let _e410 = sqSeen_f((&param_14));
(*c_7) = _e410;
}
let _e412 = (*c_7)[0u];
let _e415 = sqHalf[0u];
let _e419 = (*c_7)[1u];
let _e422 = sqHalf[1u];
let _e425 = vec2<f32>((0.5f + ((0.5f * _e412) / _e415)), (0.5f - ((0.5f * _e419) / _e422)));
uv_1 = _e425;
let _e427 = given.uEnergy;
let _e428 = (0.55f + _e427);
let _e429 = sqHalf[0u];
let _e431 = sqHalf[0u];
let _e434 = given.uTime;
let _e444 = vec2<f32>(((0.16f * _e429) + ((0.14f * _e431) * sin((_e434 * 0.031f)))), (0.05f + (0.06f * sin(((_e434 * 0.043f) + 1f)))));
let _e445 = (*c_7);
let _e447 = sqHalf;
let _e453 = uv_1[0u];
let _e455 = given.uLoop;
param_15 = (_e453 - _e455);
let _e457 = sqWrap_f((&param_15));
let _e463 = given.uPad;
let _e465 = (*c_7);
let _e467 = (*c_7);
let _e469 = dot((_e465 - _e444), (_e467 - _e444));
let _e475 = given.uMic;
let _e477 = (*c_7);
let _e479 = (*c_7);
let _e481 = dot((_e477 - _e444), (_e479 - _e444));
let _e489 = given.uLevel;
let _e495 = (*r_2)[0u];
let _e503 = (*r_2)[1u];
let _e506 = (*odd);
let _e511 = (*row);
param_16 = (0.06f + (0.88f * _e511));
let _e514 = band_f((&param_16));
let _e516 = (*odd);
let _e522 = given.uTone;
let _e528 = given.uVar;
let _e531 = (*c_7)[0u];
let _e533 = (*c_7)[1u];
let _e544 = (*odd);
let _e549 = (*r_2)[2u];
let _e554 = given.uDrone;
let _e555 = (*c_7)[1u];
let _e558 = (_e554 * smoothstep(0f, 0.4f, -(_e555)));
let _e563 = uv_1[0u];
param_17 = (_e563 - _e455);
let _e565 = sqWrap_f((&param_17));
let _e567 = (*c_7)[1u];
let _e572 = given.uCue;
let _e575 = (((_e565 * 2f) + (0.1f * abs(_e567))) - (1.25f * (1f - _e572)));
let _e580 = (_e572 * exp(((-(_e575) * _e575) * 14f)));
let _e582 = ((((((0.46f + (0.1f * _e528)) + (0.3f * sin(((((_e531 * 2.3f) - (_e533 * 3.1f)) + 0.6f) + (0.12f * sin((_e434 * 0.05f))))))) + ((_e544 - 0.5f) * 0.62f)) + ((_e549 - 0.5f) * 0.34f)) - (0.3f * _e558)) + (1.1f * _e580));
let _e585 = clamp(((((((1.06f - length(((_e445 - _e444) / (_e447 * vec2<f32>(0.98f, 1.12f))))) + (((((0.09f * _e463) * exp((_e469 * -6f))) + ((0.12f * _e475) * exp((_e481 * -9f)))) + ((0.1f * exp(((_e457 * -6.25f) * (_e457 * 6.25f)))) * (0.3f + _e489))) + (0.03f * sin(((_e434 * 0.21f) + (_e495 * 6.2831855f)))))) + (((_e503 - 0.5f) * 0.24f) + ((_e506 - 0.5f) * 0.1f))) + (((_e428 * _e514) * (0.04f + (0.16f * (_e516 - 0.5f)))) + (0.08f * (_e522 - 0.5f)))) - (0.12f * _e558)) + (0.22f * _e580)), 0f, 1f);
param_18 = _e585;
let _e586 = sqCool_f((&param_18));
param_19 = _e585;
let _e587 = sqWarm_f((&param_19));
let _e590 = mix(_e586, _e587, vec3(smoothstep(0.15f, 0.85f, _e582)));
let _e593 = given.uOwn[4i];
let _e594 = (_e593 > 0f);
phi_4677_ = _e590;
if _e594 {
let _e597 = given.uKind[0i];
let _e600 = given.uKind[1i];
let _e603 = given.uKind[2i];
let _e607 = (*r_2)[0u];
let _e616 = given.uKind[3i];
let _e617 = (*r_2)[1u];
let _e626 = given.uKind[4i];
let _e628 = (*r_2)[3u];
let _e632 = (*r_2)[2u];
phi_4677_ = mix(_e590, (mix(mix(mix(_e597, mix(_e600, _e603, vec3(smoothstep(0.2f, 0.8f, _e582))), vec3(smoothstep(0.08f, 0.5f, (_e585 + ((_e607 - 0.5f) * 0.3f))))), _e616, vec3(smoothstep(0.55f, 0.95f, (_e585 + ((_e617 - 0.5f) * 0.3f))))), _e626, vec3(smoothstep(0.9f, 0.94f, _e628))) * (0.9f + (0.2f * _e632))), vec3(_e593));
}
let _e639 = phi_4677_;
let _e640 = (_e593 < 0f);
phi_4685_ = _e639;
if _e640 {
let _e643 = given.uKind[0i];
let _e644 = (*r_2)[2u];
phi_4685_ = mix(_e639, mix(_e643, vec3<f32>(0.97f, 0.955f, 0.92f), vec3(smoothstep(0f, 1.1f, (_e585 + ((_e644 - 0.5f) * 0.35f))))), vec3(-(_e593)));
}
let _e655 = phi_4685_;
param_20 = clamp(_e425, vec2<f32>(0.01f, 0.01f), vec2<f32>(0.99f, 0.99f));
let _e657 = piece_f((&param_20));
m = _e657;
let _e659 = m[3u];
let _e662 = clamp(((_e659 * 1.25f) * _e428), 0f, 1f);
let _e664 = m[0u];
let _e666 = m[1u];
let _e668 = m[2u];
let _e671 = _e657.xyz;
let _e674 = (_e671 / vec3(max(max(_e664, max(_e666, _e668)), 0.02f)));
let _e677 = mix(_e674, vec3(dot(_e674, vec3<f32>(0.3f, 0.55f, 0.15f))), vec3<f32>(0.3f, 0.3f, 0.3f));
phi_4679_ = _e677;
if _e640 {
let _e680 = given.uKind[0i];
phi_4679_ = mix(_e677, _e680, vec3((-0.7f * _e593)));
}
let _e685 = phi_4679_;
phi_4690_ = _e685;
if _e594 {
let _e686 = m[3u];
phi_4690_ = mix(_e685, (_e671 / vec3(max(_e686, 0.02f))), vec3(_e593));
}
let _e693 = phi_4690_;
sqLoud = _e662;
let _e696 = clamp((_e585 + (0.2f * _e662)), 0f, 1f);
param_21 = _e696;
let _e697 = sqWarm_f((&param_21));
param_22 = _e696;
let _e699 = sqCool_f((&param_22));
let _e703 = abs(_e593);
let _e723 = (*r_2)[3u];
let _e730 = (mix(mix(_e655, ((_e697 * 0.5f) + (_e699 * 0.5f)), vec3(((0.4f * _e662) * (1f - _e703)))), pow((((_e693 * 0.94f) * mix(vec3<f32>(0.9f, 0.98f, 1.1f), vec3<f32>(1.12f, 0.96f, 0.82f), vec3(clamp(_e582, 0f, 1f)))) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3(mix(mix(1.9f, 0.62f, _e696), mix(1.25f, 0.9f, _e696), _e703))), vec3((0.68f * _e662))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(-0.03f, 0.15f, 0.08f) * smoothstep(0.7f, 0.8f, _e723)) * (1f - (0.85f * _e703)))));
let _e733 = given.uOwn[2i];
phi_4691_ = _e730;
if (_e733 < 0f) {
let _e736 = sqHue;
phi_4691_ = (_e730 * (1f + ((0.36f * _e733) * (1f - smoothstep(0.06f, 0.26f, distance(_e730, _e736))))));
}
let _e744 = phi_4691_;
let _e745 = (*r_2)[3u];
(*dens_1) = (mix((0.74f + (0.5f * _e745)), 1.2f, (0.5f * _e662)) * (1f + (0.25f * _e514)));
let _e753 = uv_1[0u];
param_23 = (_e753 - _e455);
let _e755 = sqWrap_f((&param_23));
let _e757 = sqHalf[0u];
let _e759 = (*c_7)[1u];
let _e764 = vec2<f32>(((_e755 * 2f) * _e757), (_e759 - (0.1f * sin((6.2831855f * _e455)))));
let _e766 = given.uHits;
let _e768 = dot(_e764, _e764);
let _e772 = (clamp(_e766, 0f, 1f) * exp((_e768 * -26f)));
let _e775 = (*dens_1);
(*dens_1) = (_e775 * (1f - (0.72f * _e772)));
sqStruck = _e772;
let _e779 = (*dens_1);
(*dens_1) = (_e779 * (1.12f - (0.24f * _e522)));
return clamp(_e744, vec3<f32>(0.02f, 0.02f, 0.02f), vec3<f32>(1f, 1f, 1f));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e384 = (*p_4);
param_24 = _e384;
let _e385 = hash21_f((&param_24));
let _e386 = (*p_4);
param_25 = ((_e386 + vec2(_e385)) + vec2<f32>(17.3f, 17.3f));
let _e390 = hash21_f((&param_25));
return vec2<f32>(_e385, _e390);
}
fn smin_f(a_1: ptr<function, f32>, b: ptr<function, f32>, k: ptr<function, f32>) -> f32 {
let _e384 = (*b);
let _e385 = (*a_1);
let _e388 = (*k);
let _e391 = clamp((0.5f + ((0.5f * (_e384 - _e385)) / _e388)), 0f, 1f);
let _e392 = (*b);
let _e393 = (*a_1);
let _e395 = (*k);
return (mix(_e392, _e393, _e391) - ((_e395 * _e391) * (1f - _e391)));
}
fn sqSkip_f() -> f32 {
var phi_2088_: bool;
var phi_2095_: bool;
let _e383 = given.uOwn[7i];
let _e384 = (_e383 > 0f);
phi_2088_ = _e384;
if !(_e384) {
let _e388 = given.uOwn[2i];
phi_2088_ = (_e388 > 0f);
}
let _e391 = phi_2088_;
phi_2095_ = _e391;
if !(_e391) {
let _e395 = given.uOwn[3i];
phi_2095_ = (_e395 > 0f);
}
let _e398 = phi_2095_;
return select(-0.004f, -0.03f, _e398);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e382 = (*n);
return fract((sin((_e382 * 127.1f)) * 43758.547f));
}
fn sqBanks_f(p_5: ptr<function, vec2<f32>>, col: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_26: f32;
var tape: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var r_3: vec4<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var ed: vec2<f32>;
var param_35: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: vec4<f32>;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: vec4<f32>;
var phi_4818_: f32;
var phi_4815_: i32;
var phi_3273_: bool;
var phi_4819_: f32;
var phi_4820_: i32;
var phi_4826_: f32;
var phi_4834_: f32;
var phi_4829_: f32;
var phi_4830_: f32;
let _e412 = given.uOwn[0i];
let _e416 = exp2((_e412 * select(1.1f, 1f, (_e412 > 0f))));
let _e417 = min(_e416, 1f);
let _e419 = sqGrid[1u];
let _e424 = floor((((_e419 * 30.232557f) * _e416) + 0.5f));
let _e427 = given.uOwn[5i];
let _e429 = max(-(_e427), 0f);
let _e431 = given.uTime;
let _e434 = (*p_5)[0u];
let _e437 = (*p_5)[0u];
let _e443 = (*p_5)[0u];
let _e448 = (((0.03f - (0.27f * _e434)) + (0.085f * sin(((_e437 * 3.6f) + 1.2f)))) + (0.055f * sin(((_e443 * 7.6f) - 0.4f))));
let _e449 = (*p_5)[0u];
let _e455 = (*p_5)[0u];
let _e460 = ((-0.27f + (0.306f * cos(((_e449 * 3.6f) + 1.2f)))) + (0.418f * cos(((_e455 * 7.6f) - 0.4f))));
let _e462 = (*p_5)[1u];
let _e470 = (*p_5)[0u];
param_26 = ((_e470 - 0.22f) * 2.5f);
let _e473 = sqSq_f((&param_26));
let _e478 = (*p_5)[0u];
let _e482 = ((((abs((_e462 - _e448)) / sqrt((1f + (_e460 * _e460)))) - 0.009f) - (0.02f * exp(-(_e473)))) - (0.006f * sin((_e478 * 10f))));
let _e483 = (*p_5)[1u];
let _e484 = (_e483 - _e448);
let _e485 = sqGrid;
let _e487 = (*p_5);
let _e488 = sqAt;
let _e490 = (*p_5);
tape = ((_e485 + vec2<f32>(0.004f, 0f)) - abs(((_e487 - _e488) + (sin(((_e490.yx * 6f) + vec2<f32>(1f, 1f))) * 0.004f))));
let _e500 = tape[0u];
let _e502 = tape[1u];
let _e503 = min(_e500, _e502);
let _e504 = (*p_5)[1u];
let _e505 = (*p_5)[0u];
let _e514 = (*p_5)[0u];
let _e516 = (*p_5)[1u];
let _e528 = (((_e504 + (0.034f * sin((((_e505 * 2.3f) + 0.9f) + (0.5f * sin((_e431 * 0.02f))))))) + (0.02f * sin((((_e514 * 4.6f) + (2.4f * _e516)) + 2f)))) + (0.06f * exp(((-(_e484) * _e484) * 9f))));
let _e530 = (*p_5)[0u];
let _e535 = ((9f * _e528) + (2.2f * sin(((_e530 * 1.7f) - 0.5f))));
let _e537 = (*p_5)[0u];
let _e540 = (((5f * _e528) - (2.6f * _e537)) + 1f);
let _e542 = sqAt[1u];
let _e545 = sqGrid[1u];
let _e555 = (((0.5f + ((0.5f * (_e528 - _e542)) / _e545)) * _e424) + (_e417 * ((0.5f * sin(_e535)) + (0.8f * sin(_e540)))));
let _e557 = sqGrid[1u];
let _e566 = (1f / (((0.5f * _e424) / _e557) + (_e417 * ((4.5f * cos(_e535)) + (4f * cos(_e540))))));
let _e569 = given.uOwn[6i];
phi_4818_ = _e566;
if (_e569 > 0f) {
let _e572 = sqM[1u];
phi_4818_ = (_e566 * mix(1f, _e572, _e569));
}
let _e576 = phi_4818_;
phi_4815_ = 0i;
loop {
let _e580 = phi_4815_;
if (_e580 < 2i) {
let _e583 = (floor((_e555 - 0.5f)) + f32(_e580));
let _e584 = (_e583 < 0f);
phi_3273_ = _e584;
if !(_e584) {
phi_3273_ = (_e583 > (_e424 + 0.5f));
}
let _e589 = phi_3273_;
if _e589 {
continue;
}
param_27 = (_e583 + 5.3f);
let _e591 = hash11_f((&param_27));
let _e593 = ((_e583 + 0.5f) / _e424);
let _e594 = min(_e593, 1f);
param_28 = (0.06f + (0.88f * _e594));
let _e597 = band_f((&param_28));
let _e598 = (*p_5)[0u];
let _e611 = (*p_5)[0u];
let _e626 = min(((((0.4f + (0.19f * sin(((2.4f * (_e598 + _e583)) + (0.5f * sin(((_e431 * 0.05f) + _e583))))))) + (0.13f * sin(((_e611 * 5.3f) - (_e583 * 1.7f))))) + (0.02f * sin(((_e431 * 0.13f) + (_e583 * 1.9f))))) + (0.05f * _e597)), 0.53f);
let _e629 = (*p_5)[0u];
let _e635 = (((_e555 - _e583) - 0.5f) + (0.05f * sin(((_e629 * 6f) + (_e583 * 3f)))));
let _e638 = ((_e626 - abs(_e635)) * _e576);
let _e639 = sqSkip_f();
if (_e638 < min(-0.01f, (_e639 * 1.4f))) {
continue;
}
let _e645 = (*p_5)[0u];
let _e653 = (*p_5)[0u];
param_29 = min(_e638, ((abs((_e635 - (0.1f * sin(((_e653 * 3.4f) + _e583))))) - (((0.7f * smoothstep(0.3f, 0.5f, _e626)) * smoothstep(-0.3f, 0.8f, sin(((_e645 * 3.1f) + (_e583 * 2.9f))))) - 0.52f)) * _e576));
param_30 = _e503;
param_31 = 0.018f;
let _e663 = smin_f((&param_29), (&param_30), (&param_31));
param_32 = (_e583 + 14.7f);
let _e666 = hash11_f((&param_32));
let _e668 = (mix(1.8f, 5.2f, _e666) * _e416);
let _e671 = given.uOwn[1i];
let _e672 = (_e671 > 0f);
phi_4819_ = _e668;
if _e672 {
phi_4819_ = (_e668 * (1f + (0.5f * _e671)));
}
let _e677 = phi_4819_;
let _e678 = (*p_5)[0u];
let _e680 = (_e591 * 7f);
let _e688 = (*p_5)[0u];
let _e693 = ((((_e678 * _e677) + _e680) + (((fract((_e591 * 9f)) - 0.5f) * 0.5f) * _e635)) + (0.3f * sin(((_e688 * 3f) + _e583))));
phi_4820_ = 0i;
loop {
let _e697 = phi_4820_;
if (_e697 < 2i) {
let _e700 = (floor((_e693 - 0.5f)) + f32(_e697));
let _e701 = vec2<f32>(_e700, _e583);
param_33 = (_e701 + vec2<f32>(1.5f, 1.5f));
let _e703 = hash22_f((&param_33));
param_34 = (vec2<f32>(_e583, _e700) + vec2<f32>(8.5f, 8.5f));
let _e706 = hash22_f((&param_34));
r_3 = vec4<f32>(_e703.x, _e703.y, _e706.x, _e706.y);
param_35 = (_e701 + vec2<f32>(40.5f, 40.5f));
let _e713 = hash22_f((&param_35));
ed = ((_e713 - vec2<f32>(0.55f, 0.55f)) * 0.05f);
let _e716 = (_e693 - _e700);
let _e718 = ed[0u];
let _e721 = ed[1u];
param_36 = min(_e663, _e482);
param_37 = (min((_e716 - _e718), ((1f - _e721) - _e716)) / _e677);
param_38 = 0.008f;
let _e726 = smin_f((&param_36), (&param_37), (&param_38));
let _e727 = sqWob;
let _e730 = (_e726 + ((_e727 - 0.5f) * 0.006f));
phi_4826_ = _e730;
if _e672 {
phi_4826_ = min(mix(_e730, ((1f - length(vec2<f32>(((_e716 - 0.5f) * 2f), (_e635 / max(_e626, 0.02f))))) * min((0.5f / _e677), (_e626 * _e576))), _e671), min(_e482, (_e503 + 0.012f)));
}
let _e747 = phi_4826_;
phi_4834_ = 0f;
phi_4829_ = _e747;
if (_e671 < 0f) {
let _e752 = r_3[2u];
let _e756 = (((_e716 - 0.5f) * 1.5f) + (_e635 * select(-1.2f, 1.2f, (_e752 > 0.5f))));
let _e759 = (step(0f, _e756) * -(_e671));
let _e770 = r_3;
r_3 = mix(_e770, _e770.zwxy, vec4(_e759));
phi_4834_ = _e759;
phi_4829_ = min(_e747, (((abs(_e756) * min((0.5f / _e677), (_e576 * 0.5f))) - 0.003f) + (0.09f * (1f + _e671))));
}
let _e775 = phi_4834_;
let _e777 = phi_4829_;
phi_4830_ = _e777;
if (_e429 > 0f) {
let _e780 = r_3[3u];
let _e783 = r_3[2u];
let _e790 = r_3[1u];
let _e792 = sqCloud;
phi_4830_ = (_e777 - (_e429 * (((0.1f * smoothstep(0.62f, 0.66f, fract(((_e780 * 7.13f) + _e783)))) + 0.004f) + ((0.012f * _e790) * (_e792 + 0.4f)))));
}
let _e799 = phi_4830_;
let _e800 = sqSkip_f();
if (_e799 < _e800) {
continue;
}
let _e807 = sqGrid[1u];
let _e809 = sqAt[1u];
let _e812 = (_e700 + _e583);
param_39 = vec2<f32>((((_e700 + 0.5f) - _e680) / _e677), ((((_e593 - 0.5f) * 2f) * _e807) + _e809));
param_40 = _e594;
param_41 = abs(((_e812 - (floor((_e812 / 2f)) * 2f)) - _e775));
let _e819 = r_3;
param_42 = _e819;
let _e820 = sqPigment_f((&param_39), (&param_40), (&param_41), (&param_42), (&param_43));
let _e821 = param_43;
let _e826 = (*col);
param_44 = _e826;
param_45 = _e820;
param_46 = _e821;
param_47 = _e799;
param_48 = vec2<f32>(((_e716 * 2f) - 1f), (_e635 * 1.6f));
let _e827 = r_3;
param_49 = _e827;
let _e828 = sqWash_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48), (&param_49));
(*col) = _e828;
continue;
} else {
break;
}
continuing {
phi_4820_ = (_e697 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_4815_ = (_e580 + 1i);
}
}
let _e831 = (*col);
return _e831;
}
fn sqLine_f(d_1: ptr<function, f32>, w_1: ptr<function, f32>) -> f32 {
let _e383 = (*w_1);
let _e384 = sqPx;
let _e387 = (*w_1);
let _e388 = sqPx;
let _e390 = (*d_1);
return (1f - smoothstep((_e383 - (_e384 * 0.5f)), (_e387 + _e388), abs(_e390)));
}
fn sqNet_f(p_6: ptr<function, vec2<f32>>, col_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var n_1: vec2<f32>;
var h_1: vec2<f32>;
var bend: vec2<f32>;
var g: vec2<f32>;
var slope: vec2<f32>;
var lo: vec2<f32>;
var gl: vec2<f32>;
var past: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var r_4: vec4<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var x_3: vec2<f32>;
var edge: vec4<f32>;
var param_59: vec2<f32>;
var param_60: vec2<f32>;
var tilt: vec2<f32>;
var mid: vec2<f32>;
var param_61: f32;
var hf: vec2<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var hs: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec4<f32>;
var param_69: f32;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: f32;
var param_73: f32;
var param_74: vec2<f32>;
var param_75: vec4<f32>;
var phi_4713_: i32;
var phi_2358_: bool;
var phi_4720_: f32;
var phi_4714_: i32;
var phi_2423_: bool;
var phi_2463_: bool;
var phi_4721_: f32;
var phi_4715_: f32;
var phi_2597_: bool;
var phi_4766_: f32;
var phi_4730_: f32;
var phi_4725_: f32;
var phi_4768_: f32;
var phi_4743_: f32;
var phi_4738_: f32;
var phi_4767_: f32;
var phi_4742_: f32;
var phi_4737_: f32;
var phi_4765_: f32;
var phi_4739_: f32;
var phi_4734_: f32;
var phi_4729_: f32;
var phi_4724_: f32;
var phi_4751_: f32;
var phi_4747_: f32;
var phi_4746_: f32;
var phi_4745_: f32;
var phi_4744_: f32;
var phi_4754_: f32;
var phi_4748_: f32;
var phi_4770_: f32;
var phi_4753_: f32;
var phi_4806_: f32;
let _e426 = given.uOwn[0i];
let _e430 = exp2((_e426 * select(1.25f, 1f, (_e426 > 0f))));
let _e432 = sqGrid[0u];
let _e440 = sqGrid[1u];
let _e446 = vec2<f32>(max(3f, floor((((_e432 * 16.949152f) * _e430) + 0.5f))), floor((((_e440 * 18.60465f) * _e430) + 0.5f)));
n_1 = _e446;
let _e449 = given.uOwn[5i];
let _e451 = max(-(_e449), 0f);
let _e454 = given.uOwn[6i];
let _e457 = sqAt;
let _e458 = (*p_6);
(*p_6) = (_e458 - _e457);
let _e460 = (*p_6);
let _e461 = (*p_6);
let _e466 = given.uTime;
let _e475 = (*p_6);
let _e481 = ((_e460 + (sin((((_e461.yx * vec2<f32>(5.3f, 4.1f)) + vec2<f32>(0.4f, 2f)) + vec2((0.3f * sin((_e466 * 0.06f)))))) * 0.008f)) + (sin(((_e475.yx * vec2<f32>(17f, 14f)) + vec2<f32>(1f, 4f))) * 0.0035f));
h_1 = _e481;
let _e483 = sqGrid;
let _e485 = (vec2<f32>(0.5f, 0.5f) + ((_e481 * 0.5f) / _e483));
let _e486 = (_e446 * vec2<f32>(0.031f, 0.0425f));
bend = _e486;
let _e490 = (((_e485 * 6.2831855f) * 2f) + vec2<f32>(0f, 2.6f));
let _e495 = bend[1u];
let _e498 = (((_e485 * _e446) + (_e486 * sin(_e490))) - vec2<f32>(0f, (_e495 * 0.5155014f)));
g = _e498;
let _e499 = sqGrid;
slope = ((_e499 * 2f) / (_e446 + (((_e486 * 6.2831855f) * 2f) * cos(_e490))));
if (_e454 > 0f) {
let _e508 = sqM;
let _e511 = slope;
slope = (_e511 * mix(vec2<f32>(1f, 1f), _e508, vec2(_e454)));
}
lo = floor((_e498 - vec2<f32>(0.5f, 0.5f)));
gl = (_e498 - floor((_e498 + vec2<f32>(0.5f, 0.5f))));
let _e519 = sqGrid;
past = (vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0f, 0f), vec2<f32>(0.035f, 0.035f), (abs(_e481) - _e519)));
let _e524 = gl[0u];
let _e526 = slope[0u];
param_50 = (_e524 * _e526);
param_51 = 0.0006f;
let _e528 = sqLine_f((&param_50), (&param_51));
let _e530 = past[1u];
let _e533 = h_1[0u];
let _e535 = sqGrid[0u];
let _e540 = gl[1u];
let _e542 = slope[1u];
param_52 = (_e540 * _e542);
param_53 = 0.0006f;
let _e544 = sqLine_f((&param_52), (&param_53));
let _e546 = past[0u];
let _e549 = h_1[1u];
let _e551 = sqGrid[1u];
let _e557 = given.uKeys;
let _e561 = sqGrain;
let _e565 = (1f - _e451);
let _e571 = (*col_1);
(*col_1) = (_e571 * (1f - (((((0.22f + (0.25f * _e557)) * max(((_e528 * _e530) * step(abs(_e533), (_e535 + 0.01f))), ((_e544 * _e546) * step(abs(_e549), (_e551 + 0.01f))))) * (0.35f + (0.9f * _e561))) * _e565) * (1f - max(_e449, 0f)))));
phi_4713_ = 0i;
loop {
let _e574 = phi_4713_;
if (_e574 < 2i) {
let _e577 = lo[1u];
let _e579 = (_e577 + f32(_e574));
let _e580 = (_e579 < 0f);
phi_2358_ = _e580;
if !(_e580) {
let _e583 = n_1[1u];
phi_2358_ = (_e579 > (_e583 - 0.5f));
}
let _e587 = phi_2358_;
if _e587 {
continue;
}
param_54 = (_e579 + 3.7f);
let _e589 = hash11_f((&param_54));
let _e591 = g[0u];
let _e594 = (((_e589 - 0.5f) * 0.34f) * (1f - max(_e454, 0f)));
let _e596 = (_e579 + 0.5f);
let _e598 = n_1[1u];
param_55 = (_e596 / _e598);
let _e600 = band_f((&param_55));
let _e607 = ((_e591 + _e594) + ((0.07f * _e600) * sin(((_e466 * 0.3f) + (_e579 * 2f)))));
phi_4720_ = -9f;
phi_4714_ = 0i;
loop {
let _e611 = phi_4720_;
let _e613 = phi_4714_;
if (_e613 < 2i) {
let _e616 = (floor((_e607 - 0.5f)) + f32(_e613));
let _e617 = (_e616 < 0f);
phi_2423_ = _e617;
if !(_e617) {
let _e620 = n_1[0u];
phi_2423_ = (_e616 > (_e620 - 0.5f));
}
let _e624 = phi_2423_;
if _e624 {
phi_4806_ = _e611;
continue;
}
let _e628 = (_e579 - (floor((_e579 / 2f)) * 2f));
let _e633 = ((floor(((_e616 + _e628) * 0.5f)) * 2f) - _e628);
param_56 = (vec2<f32>(_e633, _e579) + vec2<f32>(31f, 31f));
let _e636 = hash21_f((&param_56));
let _e640 = ((_e636 < (0.2f * _e565)) && (_e633 >= 0f));
phi_2463_ = _e640;
if _e640 {
let _e643 = n_1[0u];
phi_2463_ = ((_e633 + 1.5f) < _e643);
}
let _e646 = phi_2463_;
phi_4721_ = 1f;
phi_4715_ = _e616;
if _e646 {
phi_4721_ = 2f;
phi_4715_ = _e633;
}
let _e648 = phi_4721_;
let _e650 = phi_4715_;
if (_e650 == _e611) {
phi_4806_ = _e611;
continue;
}
let _e652 = vec2<f32>(_e650, _e579);
param_57 = (_e652 + vec2<f32>(1.5f, 1.5f));
let _e654 = hash22_f((&param_57));
param_58 = (vec2<f32>(_e579, _e650) + vec2<f32>(8.5f, 8.5f));
let _e657 = hash22_f((&param_58));
r_4 = vec4<f32>(_e654.x, _e654.y, _e657.x, _e657.y);
let _e665 = g[1u];
x_3 = vec2<f32>((_e607 - _e650), (_e665 - _e579));
let _e668 = (_e650 + _e579);
param_59 = (_e652 + vec2<f32>(40.5f, 40.5f));
let _e670 = hash22_f((&param_59));
param_60 = (_e652 + vec2<f32>(60.5f, 60.5f));
let _e672 = hash22_f((&param_60));
edge = (((vec4<f32>(_e670.x, _e670.y, _e672.x, _e672.y) - vec4<f32>(0.5f, 0.5f, 0.5f, 0.5f)) * 0.15f) + vec4<f32>(0.03f, 0.03f, 0.03f, 0.03f));
let _e681 = r_4;
tilt = ((_e681.zy - vec2<f32>(0.5f, 0.5f)) * 0.12f);
let _e686 = edge[0u];
let _e688 = tilt[0u];
let _e690 = x_3[1u];
let _e693 = (_e686 + (_e688 * (_e690 - 0.5f)));
let _e695 = edge[1u];
let _e697 = tilt[0u];
let _e698 = x_3[1u];
let _e701 = ((_e648 - _e695) + (_e697 * (_e698 - 0.5f)));
let _e703 = edge[2u];
let _e705 = tilt[1u];
let _e707 = x_3[0u];
let _e710 = (_e703 + (_e705 * (_e707 - 0.5f)));
let _e712 = edge[3u];
let _e714 = tilt[1u];
let _e715 = x_3[0u];
let _e718 = ((1f - _e712) + (_e714 * (_e715 - 0.5f)));
let _e720 = r_4[0u];
let _e721 = (_e648 < 1.5f);
phi_2597_ = _e721;
if _e721 {
phi_2597_ = (_e720 < (0.13f * _e565));
}
let _e725 = phi_2597_;
if _e725 {
let _e727 = r_4[1u];
let _e728 = (0.25f * _e727);
let _e730 = x_3[0u];
if (_e730 < (0.4f + _e728)) {
phi_4766_ = _e668;
phi_4730_ = (_e728 + 0.37f);
phi_4725_ = _e693;
} else {
let _e734 = r_4;
r_4 = _e734.zwxy;
phi_4766_ = (_e668 + 1f);
phi_4730_ = _e701;
phi_4725_ = (_e728 + 0.43f);
}
let _e738 = phi_4766_;
let _e740 = phi_4730_;
let _e742 = phi_4725_;
phi_4765_ = _e738;
phi_4739_ = _e718;
phi_4734_ = _e710;
phi_4729_ = _e740;
phi_4724_ = _e742;
} else {
phi_4767_ = _e668;
phi_4742_ = _e718;
phi_4737_ = _e710;
if (_e720 > (0.86f + (0.15f * _e451))) {
let _e747 = r_4[1u];
let _e748 = (0.25f * _e747);
let _e750 = x_3[1u];
if (_e750 < (0.38f + _e748)) {
phi_4768_ = _e668;
phi_4743_ = (_e748 + 0.35f);
phi_4738_ = _e710;
} else {
let _e754 = r_4;
r_4 = _e754.wzyx;
phi_4768_ = (_e668 + 1f);
phi_4743_ = _e718;
phi_4738_ = (_e748 + 0.41f);
}
let _e758 = phi_4768_;
let _e760 = phi_4743_;
let _e762 = phi_4738_;
phi_4767_ = _e758;
phi_4742_ = _e760;
phi_4737_ = _e762;
}
let _e764 = phi_4767_;
let _e766 = phi_4742_;
let _e768 = phi_4737_;
phi_4765_ = _e764;
phi_4739_ = _e766;
phi_4734_ = _e768;
phi_4729_ = _e701;
phi_4724_ = _e693;
}
let _e770 = phi_4765_;
let _e772 = phi_4739_;
let _e774 = phi_4734_;
let _e776 = phi_4729_;
let _e778 = phi_4724_;
let _e783 = vec2<f32>((0.5f * (_e778 + _e776)), (0.5f * (_e774 + _e772)));
mid = _e783;
phi_4751_ = 0f;
phi_4747_ = _e772;
phi_4746_ = _e774;
phi_4745_ = _e776;
phi_4744_ = _e778;
if (_e451 > 0f) {
let _e785 = x_3;
let _e787 = slope;
let _e789 = r_4;
let _e797 = r_4[1u];
param_61 = (((_e797 - 0.5f) * 2.6f) * _e451);
let _e801 = rot_f((&param_61));
let _e803 = slope;
x_3 = (_e783 + ((_e801 * (((_e785 - _e783) * _e787) - ((((_e789.wx - vec2<f32>(0.5f, 0.5f)) * 0.34f) * _e451) * _e787))) / _e803));
let _e807 = r_4[2u];
let _e811 = (_e776 - _e778);
let _e812 = (_e772 - _e774);
let _e815 = min((_e451 * (0.03f + (0.12f * _e807))), (0.22f * min(_e811, _e812)));
let _e817 = (vec2<f32>(_e811, _e812) * 0.5f);
let _e818 = slope[0u];
let _e819 = slope[1u];
hf = mix(_e817, min(_e817, (vec2((0.48f * min(_e818, _e819))) / _e803)), vec2(_e451));
let _e828 = mid[0u];
let _e830 = hf[0u];
let _e832 = mid[0u];
let _e833 = hf[0u];
let _e836 = mid[1u];
let _e838 = hf[1u];
let _e840 = mid[1u];
let _e841 = hf[1u];
let _e847 = (0.24f * _e451);
let _e851 = r_4[3u];
let _e853 = r_4[2u];
phi_4751_ = (smoothstep((1f - _e847), (1.03f - _e847), fract(((_e851 * 7.13f) + _e853))) * _e451);
phi_4747_ = ((_e840 + _e841) - _e815);
phi_4746_ = ((_e836 - _e838) + _e815);
phi_4745_ = ((_e832 + _e833) - _e815);
phi_4744_ = ((_e828 - _e830) + _e815);
}
let _e859 = phi_4751_;
let _e861 = phi_4747_;
let _e863 = phi_4746_;
let _e865 = phi_4745_;
let _e867 = phi_4744_;
let _e868 = x_3[0u];
let _e870 = x_3[0u];
let _e873 = slope[0u];
let _e875 = x_3[1u];
let _e877 = x_3[1u];
let _e880 = slope[1u];
param_62 = (min((_e868 - _e867), (_e865 - _e870)) * _e873);
param_63 = (min((_e875 - _e863), (_e861 - _e877)) * _e880);
param_64 = 0.012f;
let _e882 = smin_f((&param_62), (&param_63), (&param_64));
let _e885 = given.uOwn[1i];
phi_4770_ = 0f;
phi_4753_ = _e882;
if (_e885 != 0f) {
let _e891 = slope;
let _e892 = ((vec2<f32>((_e865 - _e867), (_e861 - _e863)) * 0.5f) * _e891);
hs = _e892;
let _e893 = x_3;
let _e897 = (((_e893 - _e783) * _e891) / max(_e892, vec2<f32>(0.002f, 0.002f)));
let _e899 = hs[0u];
let _e901 = hs[1u];
let _e902 = min(_e899, _e901);
if (_e885 > 0f) {
phi_4754_ = mix(_e882, ((1f - length(_e897)) * _e902), _e885);
phi_4748_ = 0f;
} else {
let _e909 = r_4[2u];
let _e913 = dot(_e897, vec2<f32>(select(-0.707f, 0.707f, (_e909 > 0.5f)), 0.707f));
phi_4754_ = min(_e882, (((abs(_e913) * _e902) - 0.0035f) + (0.09f * (1f + _e885))));
phi_4748_ = (step(0f, _e913) * -(_e885));
}
let _e925 = phi_4754_;
let _e927 = phi_4748_;
let _e928 = r_4;
r_4 = mix(_e928, _e928.zwxy, vec4(_e927));
phi_4770_ = _e927;
phi_4753_ = _e925;
}
let _e933 = phi_4770_;
let _e935 = phi_4753_;
let _e938 = sqWob;
let _e941 = ((_e935 - (_e859 * 0.1f)) + ((_e938 - 0.5f) * 0.007f));
let _e942 = sqSkip_f();
if (_e941 < _e942) {
phi_4806_ = _e650;
continue;
}
let _e945 = mid[0u];
let _e949 = mid[1u];
let _e952 = bend[1u];
let _e956 = ((vec2<f32>(((_e650 + _e945) - _e594), (_e579 + _e949)) + vec2<f32>(0f, (_e952 * 0.5155014f))) / _e446);
let _e965 = sqGrid;
let _e967 = sqAt;
let _e969 = n_1[1u];
param_65 = (((((_e956 - (vec2<f32>(0.031f, 0.0425f) * sin((((_e956 * 6.2831855f) * 2f) + vec2<f32>(0f, 2.6f))))) * 2f) - vec2<f32>(1f, 1f)) * _e965) + _e967);
param_66 = (_e596 / _e969);
param_67 = abs(((_e770 - (floor((_e770 / 2f)) * 2f)) - _e933));
let _e977 = r_4;
param_68 = _e977;
let _e978 = sqPigment_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
let _e979 = param_69;
let _e980 = x_3;
let _e987 = (*col_1);
param_70 = _e987;
param_71 = _e978;
param_72 = _e979;
param_73 = _e941;
param_74 = (((_e980 - _e783) / vec2<f32>((_e865 - _e867), (_e861 - _e863))) * 2f);
let _e988 = r_4;
param_75 = _e988;
let _e989 = sqWash_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
(*col_1) = _e989;
phi_4806_ = _e650;
continue;
} else {
break;
}
continuing {
let _e991 = phi_4806_;
phi_4720_ = _e991;
phi_4714_ = (_e613 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_4713_ = (_e574 + 1i);
}
}
let _e994 = (*col_1);
return _e994;
}
fn sqLay_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var d_2: vec2<f32>;
var q_2: vec2<f32>;
let _e386 = given.uOwn[5i];
if (_e386 > 0f) {
let _e389 = (*p_7)[1u];
let _e394 = max((1f - ((_e386 * (_e389 + 0.5f)) * 1.3513514f)), 0.01f);
let _e396 = (*p_7)[0u];
let _e398 = (*p_7)[1u];
(*p_7) = vec2<f32>((_e396 / _e394), (((_e398 + 0.5f) / _e394) - 0.5f));
let _e403 = sqPx;
sqPx = (_e403 / _e394);
}
let _e407 = given.uOwn[6i];
if (_e407 > 0f) {
let _e409 = sqRing_f();
let _e410 = (1f + _e407);
let _e411 = (*p_7);
let _e415 = (_e411 + vec2<f32>(0f, (_e409 - (0.27f * _e407))));
d_2 = _e415;
let _e417 = (length(_e415) + 0.0001f);
let _e419 = sqHalf[0u];
let _e421 = mix(_e409, (_e419 * 0.31830987f), _e407);
let _e423 = d_2[0u];
let _e425 = d_2[1u];
let _e426 = d_2[0u];
(*p_7) = vec2<f32>((atan2(_e423, (_e425 + select(0f, 0.00001f, (abs(_e426) < 0.00001f)))) * _e421), ((_e417 - _e409) * _e410));
sqM = vec2<f32>((_e417 / _e421), (1f / _e410));
}
if (_e407 < 0f) {
let _e440 = (*p_7);
q_2 = (_e440 * vec2<f32>(1f, 1.3f));
let _e443 = given.uTime;
let _e446 = q_2[0u];
let _e449 = q_2[1u];
let _e453 = q_2[0u];
let _e455 = q_2[1u];
let _e460 = ((((3.1f * _e446) + (4.3f * _e449)) + (_e443 * 0.07f)) + (0.9f * sin(((2.3f * _e453) - (1.7f * _e455)))));
let _e461 = q_2[0u];
let _e463 = q_2[1u];
let _e468 = ((((6.1f * _e461) - (2.7f * _e463)) - (_e443 * 0.056f)) + 1f);
let _e469 = (*p_7);
let _e475 = (exp(-(max((length(_e469) - 0.9f), 0f))) * _e407);
let _e476 = sin(_e468);
let _e478 = cos(_e460);
let _e487 = (*p_7);
(*p_7) = (_e487 + (vec2<f32>(((-0.012f * _e476) + (0.03f * _e478)), ((0.062f * sin(_e460)) + (0.02f * _e476))) * _e475));
sqFold = (1f - (_e475 * (((0.3f * _e478) + (0.16f * cos(_e468))) - 0.06f)));
}
let _e496 = (*p_7);
return _e496;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec3<f32>;
var param_87: vec2<f32>;
var phi_4857_: vec3<f32>;
var phi_4858_: vec3<f32>;
var phi_4859_: vec3<f32>;
var phi_3928_: bool;
var phi_4862_: vec3<f32>;
var phi_4863_: f32;
var phi_4865_: vec3<f32>;
var phi_4866_: vec3<f32>;
let _e397 = given.uRes[1u];
sqPx = (1f / _e397);
let _e401 = given.uRes[0u];
sqHalf = vec2<f32>(clamp((((0.5f * _e401) / _e397) - 0.075f), 0.2f, 0.95f), 0.43f);
let _e407 = sqHalf;
sqGrid = _e407;
sqAt = vec2<f32>(0f, 0f);
sqM = vec2<f32>(1f, 1f);
sqLoud = 0f;
sqFold = 1f;
let _e410 = given.uOwn[5i];
let _e411 = (_e410 > 0f);
if _e411 {
let _e414 = sqGrid;
sqGrid = (_e414 * (vec2<f32>(1f, 1f) + (vec2<f32>(8f, 9f) * _e410)));
let _e417 = sqGrid[1u];
sqAt[1u] = ((_e417 - 0.43f) - (0.15f * _e410));
}
let _e422 = (*p_8);
eye = _e422;
let _e423 = (*p_8);
param_76 = (_e423 * 190f);
let _e425 = noise_f((&param_76));
sqTooth = _e425;
let _e426 = (*p_8);
param_77 = ((_e426 * 190f) + vec2<f32>(-0.45f, 0.45f));
let _e429 = noise_f((&param_77));
let _e430 = sqTooth;
let _e432 = (*p_8);
param_78 = ((_e432 * 420f) + vec2<f32>(9f, 9f));
let _e435 = noise_f((&param_78));
sqGrain = ((0.6f * _e430) + (0.4f * _e435));
let _e438 = (*p_8);
param_79 = (_e438 * 34f);
let _e440 = noise_f((&param_79));
let _e442 = sqTooth;
sqWob = ((0.75f * _e440) + (0.25f * _e442));
let _e445 = (*p_8);
param_80 = ((_e445 * 11f) + vec2<f32>(3f, 3f));
let _e448 = noise_f((&param_80));
sqCloud = ((0.65f * _e448) + (0.35f * _e440));
let _e452 = sqTooth;
let _e458 = (*p_8)[0u];
let _e461 = (*p_8)[1u];
let _e469 = (*p_8);
let _e470 = (*p_8);
let _e474 = ((vec3<f32>(0.955f, 0.925f, 0.865f) * (1f + (0.05f * (_e452 - _e429)))) * ((1f + (0.02f * sin(((_e458 * 3.1f) + (1.3f * sin((_e461 * 4f))))))) - (0.08f * dot(_e469, _e470))));
let _e477 = given.uOwn[2i];
phi_4857_ = _e474;
if (_e477 > 0f) {
let _e481 = given.uKind[0i];
let _e485 = sqGrain;
phi_4857_ = mix(_e474, ((vec3<f32>(0.012f, 0.012f, 0.012f) + ((_e481 * 0.07f) * _e481)) * (0.7f + (0.6f * _e485))), vec3(_e477));
}
let _e492 = phi_4857_;
let _e493 = (_e477 < 0f);
phi_4858_ = _e492;
if _e493 {
let _e496 = given.uKind[0i];
let _e497 = sqCloud;
let _e500 = sqGrain;
let _e504 = (*p_8);
let _e505 = (*p_8);
phi_4858_ = mix(_e492, ((_e496 * ((0.86f + (0.1f * _e497)) + (0.08f * _e500))) * (1f - (0.1f * dot(_e504, _e505)))), vec3(-(_e477)));
}
let _e514 = phi_4858_;
phi_4859_ = _e514;
if _e493 {
let _e515 = (*p_8)[0u];
let _e518 = sqHalf[0u];
let _e522 = given.uLoop;
param_81 = ((0.5f + ((0.5f * _e515) / _e518)) - _e522);
let _e524 = sqWrap_f((&param_81));
let _e526 = sqHalf[0u];
let _e528 = (*p_8)[1u];
let _e533 = vec2<f32>(((_e524 * 2f) * _e526), (_e528 - (0.1f * sin((6.2831855f * _e522)))));
let _e538 = given.uHits;
let _e541 = dot(_e533, _e533);
phi_4859_ = mix(_e514, ((_e514 * 0.7f) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((((-0.5f * _e477) * clamp(_e538, 0f, 1f)) * exp((_e541 * -26f)))));
}
let _e549 = phi_4859_;
sqHue = _e549;
phi_3928_ = _e411;
if !(_e411) {
let _e553 = given.uOwn[6i];
phi_3928_ = (_e553 != 0f);
}
let _e556 = phi_3928_;
if _e556 {
let _e557 = (*p_8);
param_82 = _e557;
let _e558 = sqLay_f((&param_82));
(*p_8) = _e558;
}
let _e559 = (*p_8);
sqP = _e559;
let _e561 = given.uVar;
if (_e561 < 0.5f) {
let _e563 = (*p_8);
param_83 = _e563;
param_84 = _e549;
let _e564 = sqNet_f((&param_83), (&param_84));
phi_4862_ = _e564;
} else {
let _e565 = (*p_8);
param_85 = _e565;
param_86 = _e549;
let _e566 = sqBanks_f((&param_85), (&param_86));
phi_4862_ = _e566;
}
let _e568 = phi_4862_;
let _e571 = given.uOwn[6i];
phi_4865_ = _e568;
if (_e571 < 0f) {
let _e573 = sqFold;
if (_e573 > 1f) {
let _e575 = sqFold;
phi_4863_ = (1f + (0.3f * (_e575 - 1f)));
} else {
let _e579 = sqFold;
phi_4863_ = _e579;
}
let _e581 = phi_4863_;
phi_4865_ = (_e568 * _e581);
}
let _e584 = phi_4865_;
phi_4866_ = _e584;
if _e411 {
let _e586 = eye[1u];
let _e590 = (1f - ((_e410 * (_e586 + 0.5f)) * 1.3513514f));
let _e591 = eye[1u];
let _e593 = (0.74f / _e410);
let _e599 = given.uKind[4i];
let _e602 = given.uOwn[4i];
let _e605 = vec3((0.75f * abs(_e602)));
let _e611 = (1f - (0.68f * max(_e477, 0f)));
let _e613 = eye[0u];
let _e616 = given.uTime;
let _e619 = eye[1u];
param_87 = vec2<f32>(((_e613 * 1.6f) + (_e616 * 0.004f)), ((((_e619 - _e593) + 0.5f) * 7f) + 3f));
let _e625 = fbm_f((&param_87));
let _e634 = sqGrain;
phi_4866_ = mix(_e584, (mix((mix(vec3<f32>(0.96f, 0.89f, 0.78f), _e599, _e605) * mix(1f, _e611, 0.5f)), (mix(vec3<f32>(0.66f, 0.74f, 0.78f), mix(_e599, vec3<f32>(0.5f, 0.58f, 0.66f), vec3<f32>(0.6f, 0.6f, 0.6f)), _e605) * _e611), vec3(sqrt(clamp((((_e591 + 0.5f) - _e593) * 3.3333333f), 0f, 1f)))) * ((0.93f + (0.14f * _e625)) + (0.06f * (_e634 - 0.5f)))), vec3((_e410 * max((1f - smoothstep(0.03f, 0.2f, _e590)), (1f - smoothstep(0f, 0.012f, _e590))))));
}
let _e648 = phi_4866_;
return _e648;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_88: f32;
var phi_4867_: f32;
let _e385 = given.uStand[0u];
param_88 = _e385;
let _e386 = rot_f((&param_88));
let _e387 = (*p_9);
(*p_9) = (_e386 * _e387);
let _e391 = given.uBend[0u];
if (_e391 > 1.5f) {
let _e393 = (6.2831855f / _e391);
let _e394 = (*p_9);
let _e395 = length(_e394);
if (_e395 > 0.00001f) {
let _e398 = (*p_9)[1u];
let _e400 = (*p_9)[0u];
phi_4867_ = atan2(_e398, _e400);
} else {
phi_4867_ = 0f;
}
let _e403 = phi_4867_;
let _e410 = abs(((_e403 - (floor((_e403 / _e393)) * _e393)) - (3.1415927f / _e391)));
(*p_9) = (vec2<f32>(cos(_e410), sin(_e410)) * _e395);
}
let _e417 = given.uBend[1u];
let _e419 = (*p_9);
let _e420 = (*p_9);
let _e425 = (*p_9);
(*p_9) = (_e425 * max(0.2f, (1f + ((0.55f * _e417) * dot(_e419, _e420)))));
let _e429 = given.uBend[2u];
let _e432 = (*p_9)[1u];
let _e435 = given.uTime;
let _e439 = (*p_9)[1u];
let _e447 = (*p_9)[0u];
let _e452 = (*p_9)[0u];
let _e461 = (*p_9);
(*p_9) = (_e461 + (vec2<f32>((sin(((_e432 * 9f) + (_e435 * 0.53f))) + (0.6f * sin(((_e439 * 21f) - (_e435 * 0.71f))))), (sin(((_e447 * 8f) - (_e435 * 0.47f))) + (0.6f * sin(((_e452 * 19f) + (_e435 * 0.67f)))))) * (0.02f * _e429)));
let _e463 = (*p_9);
let _e466 = given.uStand[3u];
let _e470 = given.uStand;
return ((_e463 / vec2(_e466)) + _e470.yz);
}
fn main_1() {
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec3<f32>;
var param_92: vec2<f32>;
var param_93: vec3<f32>;
var param_94: f32;
var param_95: vec3<f32>;
var param_96: vec2<f32>;
var phi_4672_: vec2<f32>;
var phi_4673_: vec3<f32>;
let _e390 = gl_FragCoord_1[0u];
let _e393 = given.uRes[1u];
let _e395 = gl_FragCoord_1[1u];
let _e397 = gl_FragCoord_1;
let _e402 = vec4<f32>(_e390, (_e393 - _e395), _e397.z, _e397.w).xy;
let _e404 = given.uRes;
let _e408 = ((_e402 - (_e404 * 0.5f)) / vec2(_e393));
let _e410 = given.uSize;
let _e413 = (_e408 / vec2((0.5f + _e410)));
let _e415 = given.uWorld;
let _e416 = (_e415 > 0.5f);
phi_4672_ = _e413;
if _e416 {
param_89 = _e413;
let _e417 = worldStand_f((&param_89));
phi_4672_ = _e417;
}
let _e419 = phi_4672_;
param_90 = _e419;
let _e420 = render_f((&param_90));
let _e421 = max(_e420, vec3<f32>(0f, 0f, 0f));
phi_4673_ = _e421;
if _e416 {
param_91 = _e421;
param_92 = _e408;
let _e422 = worldColour_f((&param_91), (&param_92));
phi_4673_ = _e422;
}
let _e424 = phi_4673_;
param_93 = _e424;
let _e426 = given.uHue;
param_94 = _e426;
let _e427 = hueShift_f((&param_93), (&param_94));
param_95 = _e427;
let _e428 = grade_f((&param_95));
let _e430 = given.uTime;
param_96 = (_e402 + vec2((fract(_e430) * 91.7f)));
let _e435 = hash21_f((&param_96));
let _e440 = clamp((_e428 + vec3(((_e435 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e440.x, _e440.y, _e440.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
