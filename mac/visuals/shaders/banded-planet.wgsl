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
var<private> bpMany: f32;
var<private> bpAny: f32;
var<private> bpCore: f32;
var<private> bpIn: vec2<f32>;
var<private> bpPale: f32;
var<private> bpW: vec2<f32>;
var<private> bpTex: vec3<f32>;
var<private> bpGlow: f32;
var<private> bpSun: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e455 = (*p);
(*p) = fract((_e455 * vec2<f32>(105.354f, 406.228f)));
let _e458 = (*p);
let _e459 = (*p);
let _e462 = (*p);
(*p) = (_e462 + vec2(dot(_e458, (_e459 + vec2<f32>(47.04f, 47.04f)))));
let _e466 = (*p)[0u];
let _e468 = (*p)[1u];
return fract((_e466 * _e468));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e455 = (*c);
let _e463 = (*c)[2u];
let _e467 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e455.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e467)) * _e463);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e457 = (*c_1);
let _e462 = (*c_1);
let _e468 = (*c_1)[2u];
let _e470 = (*c_1)[1u];
let _e473 = mix(vec4<f32>(_e457.z, _e457.y, -1f, 0.6666667f), vec4<f32>(_e462.y, _e462.z, 0f, -0.33333334f), vec4(step(_e468, _e470)));
q = _e473;
let _e476 = (*c_1)[0u];
let _e481 = (*c_1)[0u];
let _e486 = q[0u];
let _e487 = (*c_1)[0u];
r = mix(vec4<f32>(_e473.x, _e473.y, _e473.w, _e476), vec4<f32>(_e481, _e473.y, _e473.z, _e473.x), vec4(step(_e486, _e487)));
let _e492 = r[0u];
let _e494 = r[3u];
let _e496 = r[1u];
let _e498 = (_e492 - min(_e494, _e496));
let _e500 = r[2u];
let _e501 = r[3u];
let _e502 = r[1u];
let _e509 = r[0u];
let _e512 = r[0u];
return vec3<f32>(abs((_e500 + ((_e501 - _e502) / ((6f * _e498) + 0.000001f)))), (_e498 / (_e509 + 0.000001f)), _e512);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5138_: bool;
let _e459 = given.uCalm;
let _e460 = (_e459 <= 0f);
phi_5138_ = _e460;
if _e460 {
let _e462 = given.uPull;
phi_5138_ = (_e462 <= 0f);
}
let _e465 = phi_5138_;
if _e465 {
let _e466 = (*c_2);
return _e466;
}
let _e467 = (*c_2);
param = _e467;
let _e468 = gradeToHsv_f((&param));
h = _e468;
let _e470 = given.uArcMid;
let _e472 = given.uArcWide;
let _e474 = h[0u];
let _e482 = h[1u];
let _e485 = h[2u];
param_1 = vec3<f32>(fract((_e470 + (_e472 * sin((6.2831855f * (_e474 - 0.32f)))))), (_e482 * 0.9f), _e485);
let _e487 = gradeToRgb_f((&param_1));
let _e488 = (*c_2);
let _e490 = given.uPull;
(*c_2) = mix(_e488, _e487, vec3(_e490));
let _e493 = (*c_2);
let _e495 = (*c_2);
(*c_2) = mix(_e495, vec3(dot(_e493, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e459));
let _e499 = min(_e459, 0.5f);
let _e500 = (*c_2);
return ((_e500 * (1f - (0.2f * _e499))) + vec3((0.024f * _e499)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e456 = (*turn);
let _e457 = (_e456 * 6.2831855f);
let _e458 = cos(_e457);
let _e459 = (*c_3);
let _e461 = (*c_3);
let _e466 = (*c_3);
return (((_e459 * _e458) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e461) * sin(_e457))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e466)) * (1f - _e458)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e455 = (*c_4);
return dot(_e455, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5381_: f32;
var phi_5382_: vec3<f32>;
var phi_5383_: f32;
let _e459 = (*c_5);
let _e463 = given.uTouch[0u];
(*c_5) = (min(_e459, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e463)));
let _e467 = (*c_5);
let _e470 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e467, vec3((1f + (select(1.1f, 0.7f, (_e470 < 0f)) * _e470)))), vec3<f32>(0f, 0f, 0f));
let _e478 = (*c_5);
param_2 = _e478;
let _e479 = worldLight_f((&param_2));
let _e482 = given.uTouch[3u];
phi_5381_ = _e479;
if (_e482 > 0f) {
let _e484 = (*c_5);
(*c_5) = max((_e484 + vec3((_e482 * (1f - (2f * min(_e479, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e492 = (*c_5);
param_3 = _e492;
let _e493 = worldLight_f((&param_3));
phi_5381_ = _e493;
}
let _e495 = phi_5381_;
let _e497 = given.uToned;
if (_e497 > 0f) {
let _e499 = clamp(_e495, 0f, 1f);
if (_e499 < 0.5f) {
let _e503 = given.uTones[0i];
let _e506 = given.uTones[1i];
phi_5382_ = mix(_e503, _e506, vec3(smoothstep(0f, 0.5f, _e499)));
} else {
let _e512 = given.uTones[1i];
let _e515 = given.uTones[2i];
phi_5382_ = mix(_e512, _e515, vec3(smoothstep(0.5f, 1f, _e499)));
}
let _e520 = phi_5382_;
let _e521 = (*c_5);
(*c_5) = mix(_e521, _e520, vec3(_e497));
}
let _e524 = (*c_5);
param_4 = _e524;
let _e525 = worldLight_f((&param_4));
let _e527 = (*c_5);
let _e530 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e525), _e527, vec3((1f + (select(1.2f, 1f, (_e530 < 0f)) * _e530)))), vec3<f32>(0f, 0f, 0f));
let _e540 = given.uMist[3u];
if (_e540 > 0f) {
let _e543 = (*p_1)[1u];
let _e545 = clamp((0.5f + _e543), 0f, 1f);
let _e547 = given.uMistFrom;
if (_e547 < 0f) {
phi_5383_ = mix(1f, (1f - _e545), -(_e547));
} else {
phi_5383_ = mix(1f, _e545, _e547);
}
let _e554 = phi_5383_;
let _e555 = (*c_5);
let _e557 = given.uMist;
(*c_5) = mix(_e555, _e557.xyz, vec3(clamp((_e540 * mix(1f, (1.4f * _e554), abs(_e547))), 0f, 1f)));
}
let _e566 = (*c_5);
let _e568 = given.uEdge;
let _e569 = (*p_1);
return (_e566 * (1f - (_e568 * smoothstep(0.3f, 1.05f, length((_e569 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e455 = (*light);
(*light) = max(_e455, vec3<f32>(0f, 0f, 0f));
let _e457 = (*light);
let _e458 = (*light);
let _e462 = (*light);
(*light) = ((_e457 * (vec3<f32>(1f, 1f, 1f) + (_e458 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e462));
let _e465 = (*light);
return pow(_e465, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e460 = (*p_2);
let _e461 = floor(_e460);
let _e462 = (*p_2);
let _e463 = fract(_e462);
f = ((_e463 * _e463) * (vec2<f32>(3f, 3f) - (_e463 * 2f)));
param_5 = _e461;
let _e468 = hash21_f((&param_5));
param_6 = (_e461 + vec2<f32>(1f, 0f));
let _e470 = hash21_f((&param_6));
let _e472 = f[0u];
param_7 = (_e461 + vec2<f32>(0f, 1f));
let _e475 = hash21_f((&param_7));
param_8 = (_e461 + vec2<f32>(1f, 1f));
let _e477 = hash21_f((&param_8));
let _e478 = f[0u];
let _e481 = f[1u];
return mix(mix(_e468, _e470, _e472), mix(_e475, _e477, _e478), _e481);
}
fn bpRing_f(r_1: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_9: vec2<f32>;
let _e457 = (*px);
let _e459 = (*px);
let _e461 = (*r_1);
let _e463 = (*px);
let _e465 = (*px);
let _e467 = (*r_1);
let _e471 = (*px);
let _e473 = (*px);
let _e475 = (*r_1);
let _e479 = (*px);
let _e481 = (*px);
let _e483 = (*r_1);
let _e485 = (*px);
let _e487 = (*px);
let _e489 = (*r_1);
let _e493 = (*px);
let _e495 = (*px);
let _e497 = (*r_1);
let _e505 = (*r_1);
param_9 = vec2<f32>((_e505 * 26f), 1.5f);
let _e508 = noise_f((&param_9));
let _e511 = (*px);
return (((((smoothstep((1.26f - _e457), (1.26f + _e459), _e461) * (1f - smoothstep((2.26f - _e463), (2.26f + _e465), _e467))) * (0.25f + (0.65f * smoothstep((1.48f - _e471), (1.54f + _e473), _e475)))) * mix(1f, 0.65f, smoothstep((1.97f - _e493), (1.97f + _e495), _e497))) * (1f - (0.92f * (smoothstep((1.93f - _e479), (1.94f + _e481), _e483) * (1f - smoothstep((2f - _e485), (2.01f + _e487), _e489)))))) * mix(1f, (0.75f + (0.5f * _e508)), clamp((1f - (_e511 * 20f)), 0f, 1f)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e455 = (*a);
let _e456 = cos(_e455);
let _e457 = (*a);
let _e458 = sin(_e457);
return mat2x2<f32>(vec2<f32>(_e456, -(_e458)), vec2<f32>(_e458, _e456));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_391_: bool;
var phi_398_: bool;
var phi_405_: bool;
let _e456 = (*uv)[0u];
let _e457 = (_e456 < 0f);
phi_391_ = _e457;
if !(_e457) {
let _e459 = (*uv)[0u];
phi_391_ = (_e459 > 1f);
}
let _e462 = phi_391_;
phi_398_ = _e462;
if !(_e462) {
let _e465 = (*uv)[1u];
phi_398_ = (_e465 < 0f);
}
let _e468 = phi_398_;
phi_405_ = _e468;
if !(_e468) {
let _e471 = (*uv)[1u];
phi_405_ = (_e471 > 1f);
}
let _e474 = phi_405_;
if _e474 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e475 = (*uv);
let _e476 = textureSample(uMapT, uMapS, _e475);
return _e476;
}
fn bpDye_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e456 = (*c_6)[0u];
let _e458 = (*c_6)[1u];
let _e460 = (*c_6)[2u];
let _e464 = (*c_6);
(*c_6) = (_e464 / vec3(max(max(_e456, max(_e458, _e460)), 0.05f)));
let _e467 = (*c_6)[1u];
let _e468 = (*c_6)[0u];
let _e469 = (*c_6)[2u];
let _e474 = (*c_6);
(*c_6) = (_e474 + (vec3<f32>(0.35f, -0.6f, 0.1f) * max((_e467 - max(_e468, _e469)), 0f)));
let _e476 = (*c_6);
let _e477 = (*c_6);
return ((_e476 * _e477) * 1.15f);
}
fn bpAmount_f(k: ptr<function, f32>) -> f32 {
var phi_5313_: f32;
var phi_5314_: f32;
var phi_5315_: f32;
var phi_5316_: f32;
let _e455 = (*k);
if (_e455 < 0.5f) {
let _e458 = given.uDrone;
phi_5316_ = _e458;
} else {
let _e459 = (*k);
if (_e459 < 1.5f) {
let _e462 = given.uPad;
phi_5315_ = _e462;
} else {
let _e463 = (*k);
if (_e463 < 2.5f) {
let _e466 = given.uTexture;
phi_5314_ = _e466;
} else {
let _e467 = (*k);
if (_e467 < 3.5f) {
let _e470 = given.uPhrase;
phi_5313_ = _e470;
} else {
let _e472 = given.uHits;
phi_5313_ = (0.6f * _e472);
}
let _e475 = phi_5313_;
phi_5314_ = _e475;
}
let _e477 = phi_5314_;
phi_5315_ = _e477;
}
let _e479 = phi_5315_;
phi_5316_ = _e479;
}
let _e481 = phi_5316_;
return _e481;
}
fn bpKind_f(k_1: ptr<function, f32>) -> i32 {
let _e455 = (*k_1);
let _e457 = (i32(_e455) + 10i);
return (_e457 - (i32(floor((f32(_e457) / f32(5i)))) * 5i));
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_10: vec2<f32>;
var param_11: f32;
var phi_5312_: f32;
var phi_5311_: f32;
var phi_5310_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5312_ = 0.5f;
phi_5311_ = 0f;
phi_5310_ = 0i;
loop {
let _e458 = phi_5312_;
let _e460 = phi_5311_;
let _e462 = phi_5310_;
local = _e460;
if (_e462 < 5i) {
let _e464 = (*p_3);
param_10 = _e464;
let _e465 = noise_f((&param_10));
param_11 = 0.5f;
let _e468 = rot_f((&param_11));
let _e469 = (*p_3);
(*p_3) = (((_e468 * _e469) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e458 * 0.5f);
local_2 = (_e460 + (_e458 * _e465));
continue;
} else {
break;
}
continuing {
let _e479 = local_1;
phi_5312_ = _e479;
let _e482 = local_2;
phi_5311_ = _e482;
phi_5310_ = (_e462 + 1i);
}
}
let _e476 = local;
return _e476;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e455 = (*x);
let _e457 = (clamp(_e455, 0f, 1f) * 15f);
let _e459 = i32(floor(_e457));
let _e462 = given.uBands[_e459];
let _e467 = given.uBands[min((_e459 + 1i), 15i)];
return mix(_e462, _e467, fract(_e457));
}
fn bpHeard_f(i: ptr<function, f32>) -> f32 {
var param_12: f32;
var phi_5317_: f32;
let _e456 = bpMany;
if (_e456 == 1f) {
let _e458 = (*i);
phi_5317_ = (_e458 - 4f);
} else {
let _e460 = (*i);
let _e462 = bpMany;
phi_5317_ = (((_e460 - 8f) / _e462) + 4f);
}
let _e466 = phi_5317_;
param_12 = (_e466 * 0.09090909f);
let _e468 = band_f((&param_12));
return _e468;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e455 = (*n);
return fract((sin((_e455 * 127.1f)) * 43758.547f));
}
fn bpBelt_f(i_1: ptr<function, f32>) -> vec3<f32> {
var param_13: f32;
var param_14: f32;
var phi_5318_: vec3<f32>;
var phi_5319_: vec3<f32>;
let _e457 = (*i_1);
param_13 = ((_e457 * 1.7f) + 0.4f);
let _e460 = hash11_f((&param_13));
let _e461 = (*i_1);
if ((_e461 - (floor((_e461 / 2f)) * 2f)) < 0.5f) {
phi_5319_ = mix(vec3<f32>(0.82f, 0.72f, 0.55f), vec3<f32>(0.74f, 0.74f, 0.7f), vec3(smoothstep(0.35f, 0.8f, _e460)));
} else {
if (_e460 < 0.4f) {
phi_5318_ = vec3<f32>(0.42f, 0.19f, 0.09f);
} else {
phi_5318_ = select(vec3<f32>(0.52f, 0.33f, 0.17f), vec3<f32>(0.24f, 0.27f, 0.31f), vec3((_e460 < 0.7f)));
}
let _e475 = phi_5318_;
phi_5319_ = _e475;
}
let _e477 = phi_5319_;
let _e478 = bpAny;
if (_e478 == 0f) {
return _e477;
}
let _e480 = (*i_1);
param_14 = _e480;
let _e481 = bpKind_f((&param_14));
let _e484 = given.uKind[_e481];
let _e487 = (_e484 * (0.75f + (0.5f * _e460)));
let _e489 = (*i_1);
let _e497 = bpAny;
return mix(_e477, ((_e487 * _e487) * select(0.8f, 1.25f, ((_e489 - (floor((_e489 / 2f)) * 2f)) < 0.5f))), vec3((0.9f * _e497)));
}
fn bpSpeed_f(i_2: ptr<function, f32>) -> f32 {
var param_15: f32;
let _e456 = (*i_2);
let _e463 = (*i_2);
param_15 = (_e463 + 3.1f);
let _e465 = hash11_f((&param_15));
return (select(-0.005f, 0.006f, ((_e456 - (floor((_e456 / 2f)) * 2f)) < 0.5f)) + (0.006f * (_e465 - 0.5f)));
}
fn bpStreaks_f(w: ptr<function, vec2<f32>>, s: ptr<function, f32>, i_3: ptr<function, f32>, fine: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_16: f32;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e463 = (*w)[0u];
let _e464 = (*i_3);
param_16 = _e464;
let _e465 = bpSpeed_f((&param_16));
let _e467 = given.uTime;
let _e470 = (*i_3);
let _e472 = ((_e463 - (_e465 * _e467)) + (_e470 * 17.3f));
let _e474 = (*s);
param_17 = vec2<f32>((_e472 * 4f), (_e474 * 5f));
let _e477 = noise_f((&param_17));
let _e481 = (*s);
param_18 = vec2<f32>(((_e472 * 9f) + (2f * _e477)), (_e481 * 15f));
let _e484 = noise_f((&param_18));
let _e488 = (*s);
param_19 = vec2<f32>(((_e472 * 24f) + (3f * _e484)), (_e488 * 34f));
let _e491 = noise_f((&param_19));
let _e493 = (*fine)[0u];
let _e496 = (*fine)[1u];
return vec3<f32>(_e477, mix(0.5f, _e484, _e493), mix(0.5f, _e491, _e496));
}
fn bpS_f(lat: ptr<function, f32>) -> f32 {
let _e455 = (*lat);
let _e457 = (*lat);
let _e463 = (*lat);
let _e469 = bpMany;
return (((((_e455 * 5.2f) + (0.3f * sin(((_e457 * 5f) + 1f)))) + (0.13f * sin(((_e463 * 13f) + 4f)))) * _e469) + 8f);
}
fn bpSlope_f(lat_1: ptr<function, f32>) -> f32 {
let _e455 = (*lat_1);
let _e461 = (*lat_1);
let _e467 = bpMany;
return (((5.2f + (1.5f * cos(((_e455 * 5f) + 1f)))) + (1.69f * cos(((_e461 * 13f) + 4f)))) * _e467);
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_20: vec2<f32>;
var param_21: vec2<f32>;
let _e457 = (*p_4);
param_20 = _e457;
let _e458 = hash21_f((&param_20));
let _e459 = (*p_4);
param_21 = ((_e459 + vec2(_e458)) + vec2<f32>(17.3f, 17.3f));
let _e463 = hash21_f((&param_21));
return vec2<f32>(_e458, _e463);
}
fn bpCurls_f(w_1: ptr<function, vec2<f32>>, grain: ptr<function, f32>, wind: ptr<function, f32>) {
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var h_1: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
let _e471 = (*w_1)[1u];
param_22 = _e471;
let _e472 = bpS_f((&param_22));
let _e474 = floor((_e472 + 0.5f));
let _e475 = (_e472 - _e474);
param_23 = (_e474 + 7f);
let _e477 = hash11_f((&param_23));
let _e480 = (*grain);
let _e482 = floor(((16f + (12f * _e477)) * _e480));
let _e484 = (*w_1)[0u];
param_24 = _e474;
let _e485 = bpSpeed_f((&param_24));
let _e486 = (_e474 - 1f);
param_25 = _e486;
let _e487 = bpSpeed_f((&param_25));
let _e491 = given.uTime;
let _e496 = (*grain);
param_26 = (_e474 + _e496);
let _e498 = hash11_f((&param_26));
let _e500 = ((((_e484 - ((0.5f * (_e485 + _e487)) * _e491)) * _e482) * 0.15915494f) + (_e498 * 5f));
let _e501 = floor(_e500);
let _e503 = ((_e500 - _e501) - 0.5f);
let _e509 = (*grain);
param_27 = (vec2<f32>((_e501 - (floor((_e501 / _e482)) * _e482)), ((_e474 * 3f) + (_e509 * 10f))) + vec2<f32>(0.5f, 0.5f));
let _e514 = hash22_f((&param_27));
h_1 = _e514;
let _e521 = ((1f - ((4f * _e503) * _e503)) * (1f - ((4f * _e475) * _e475)));
let _e523 = h_1[0u];
let _e529 = (*w_1)[1u];
param_28 = _e529;
let _e530 = bpSlope_f((&param_28));
let _e533 = (vec2<f32>((((_e503 - (0.4f * (_e523 - 0.5f))) * 6.2831855f) / _e482), (_e475 / _e530)) * vec2<f32>(0.5263158f, 1f));
let _e535 = (1.2566371f / _e482);
param_29 = ((_e474 * 2.3f) + 1.1f);
let _e538 = hash11_f((&param_29));
let _e541 = (*wind);
let _e543 = h_1[1u];
let _e545 = h_1[1u];
param_30 = _e474;
let _e558 = bpHeard_f((&param_30));
param_31 = _e486;
let _e562 = bpSpeed_f((&param_31));
param_32 = _e474;
let _e563 = bpSpeed_f((&param_32));
param_33 = (((((((_e541 * (0.15f + ((1.1f * _e543) * _e545))) * (0.35f + (0.75f * _e538))) * _e521) * _e521) * exp((-(dot(_e533, _e533)) / (_e535 * _e535)))) * (0.85f + (0.3f * _e558))) * sign((_e562 - _e563)));
let _e567 = rot_f((&param_33));
let _e571 = (*w_1);
(*w_1) = (_e571 + (((_e567 * _e533) - _e533) * vec2<f32>(1.9f, 1f)));
return;
}
fn bpOvals_f(w_2: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, lat0_: ptr<function, f32>, speed: ptr<function, f32>, n_1: ptr<function, f32>, size: ptr<function, vec2<f32>>, wind_1: ptr<function, f32>, pale: ptr<function, f32>, seed: ptr<function, f32>) {
var param_34: f32;
var param_35: f32;
var phi_5320_: f32;
let _e465 = (*n_1);
let _e466 = (6.2831855f / _e465);
let _e468 = (*at)[0u];
let _e469 = (*speed);
let _e471 = given.uTime;
let _e474 = (*seed);
let _e475 = ((_e468 - (_e469 * _e471)) + _e474);
let _e476 = (_e475 / _e466);
let _e478 = floor((_e476 + 0.5f));
let _e479 = (*n_1);
let _e485 = (*seed);
param_34 = (((_e478 - (floor((_e478 / _e479)) * _e479)) * 3.7f) + _e485);
let _e487 = hash11_f((&param_34));
let _e490 = (*size);
(*size) = (_e490 * (0.72f + (0.4f * _e487)));
let _e495 = (*at)[1u];
let _e496 = (*lat0_);
let _e499 = (*size);
let _e500 = (vec2<f32>((_e475 - (_e478 * _e466)), (_e495 - _e496)) / _e499);
let _e501 = dot(_e500, _e500);
if (_e501 > 9f) {
return;
}
let _e505 = (exp(-(_e501)) - 0.0001234f);
let _e508 = given.uOwn[7i];
phi_5320_ = _e505;
if (_e508 > 0f) {
phi_5320_ = (_e505 * (1f - (smoothstep(0.6f, 1f, (abs((_e476 - _e478)) * 2f)) * min(1f, (8f * _e508)))));
}
let _e520 = phi_5320_;
let _e521 = (*wind_1);
param_35 = (_e521 * _e520);
let _e523 = rot_f((&param_35));
let _e529 = (*size);
let _e531 = (*w_2);
(*w_2) = (_e531 + ((((_e523 * _e500) * (1f - (0.7f * _e520))) - _e500) * _e529));
let _e535 = (1f - smoothstep(0.75f, 1.15f, sqrt(_e501)));
let _e536 = bpCore;
if (_e535 > _e536) {
bpCore = _e535;
bpIn = _e500;
let _e538 = (*pale);
bpPale = _e538;
}
return;
}
fn bpUp_f(x_1: ptr<function, f32>) -> f32 {
let _e455 = (*x_1);
return max(_e455, 0f);
}
fn bpClouds_f(at_1: ptr<function, vec2<f32>>, z: ptr<function, f32>, p_5: ptr<function, vec2<f32>>, sharp: ptr<function, f32>) -> vec3<f32> {
var w_3: vec2<f32>;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: vec2<f32>;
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
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var fine_1: vec2<f32>;
var tex: vec3<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var lines: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: vec3<f32>;
var pc: vec4<f32>;
var param_123: vec2<f32>;
var param_124: vec3<f32>;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var phi_1219_: bool;
var phi_5321_: vec3<f32>;
var phi_5322_: vec3<f32>;
var phi_5323_: vec3<f32>;
var phi_5325_: vec3<f32>;
let _e555 = (*at_1);
w_3 = _e555;
bpCore = 0f;
bpPale = 0f;
bpIn = vec2<f32>(0f, 0f);
let _e558 = given.uOwn[0i];
param_36 = _e558;
let _e559 = bpUp_f((&param_36));
let _e560 = (1f - _e559);
param_37 = -(_e558);
let _e562 = bpUp_f((&param_37));
let _e565 = (_e560 * (1f + (1.6f * _e562)));
let _e568 = given.uOwn[7i];
param_38 = _e568;
let _e569 = bpUp_f((&param_38));
if (_e562 > 0f) {
let _e573 = (*at_1);
let _e576 = given.uTime;
param_39 = ((_e573 * 2.1f) + vec2<f32>((_e576 * 0.011f), 3f));
let _e580 = noise_f((&param_39));
let _e581 = (*at_1);
param_40 = ((_e581 * 2.3f) + vec2<f32>(9f, (_e576 * -0.013f)));
let _e587 = noise_f((&param_40));
let _e589 = (vec2<f32>(_e580, _e587) - vec2<f32>(0.5f, 0.5f));
let _e592 = w_3;
let _e593 = (_e592 + (_e589 * (_e562 * 0.45f)));
w_3 = _e593;
let _e596 = (_e589 * 3f);
param_41 = ((_e593 * 5f) + _e596);
let _e598 = noise_f((&param_41));
let _e599 = w_3;
param_42 = (((_e599 * 5f) + vec2<f32>(20f, 20f)) - _e596);
let _e603 = noise_f((&param_42));
let _e607 = w_3;
let _e608 = (_e607 + ((vec2<f32>(_e598, _e603) - vec2<f32>(0.5f, 0.5f)) * (_e562 * 0.22f)));
w_3 = _e608;
param_43 = (_e608 * 13f);
let _e611 = noise_f((&param_43));
let _e612 = w_3;
param_44 = ((_e612 * 13f) + vec2<f32>(50f, 50f));
let _e615 = noise_f((&param_44));
let _e619 = w_3;
w_3 = (_e619 + ((vec2<f32>(_e611, _e615) - vec2<f32>(0.5f, 0.5f)) * (_e562 * 0.07f)));
}
param_45 = _e568;
let _e622 = bpUp_f((&param_45));
let _e625 = w_3;
param_46 = _e625;
let _e626 = (*at_1);
param_47 = _e626;
param_48 = 0.16f;
param_49 = 0.0045f;
param_50 = 3f;
param_51 = (vec2<f32>(0.25f, 0.105f) * exp2((1.15f * _e569)));
param_52 = (3.4f + (2f * _e622));
param_53 = 0f;
param_54 = 0.14f;
bpOvals_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54));
let _e627 = param_46;
w_3 = _e627;
let _e629 = given.uVar;
let _e630 = (_e629 > 0.5f);
phi_1219_ = _e630;
if _e630 {
phi_1219_ = (_e568 > 0f);
}
let _e633 = phi_1219_;
if _e633 {
let _e636 = w_3;
param_55 = _e636;
let _e637 = (*at_1);
param_56 = _e637;
param_57 = 0.58f;
param_58 = 0.004f;
param_59 = 3f;
param_60 = (vec2<f32>(0.62f, 0.24f) * max(_e568, 0.02f));
param_61 = 5.4f;
param_62 = 0f;
param_63 = 0.5f;
bpOvals_f((&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
let _e638 = param_55;
w_3 = _e638;
}
let _e639 = w_3;
param_64 = _e639;
let _e640 = (*at_1);
param_65 = _e640;
param_66 = 0.8f;
param_67 = -0.004f;
param_68 = 5f;
param_69 = vec2<f32>(0.11f, 0.055f);
param_70 = -3f;
param_71 = 1f;
param_72 = 2f;
bpOvals_f((&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
let _e641 = param_64;
w_3 = _e641;
param_73 = _e641;
let _e642 = (*at_1);
param_74 = _e642;
param_75 = -0.28f;
param_76 = 0.0035f;
param_77 = 7f;
param_78 = vec2<f32>(0.085f, 0.042f);
param_79 = 3f;
param_80 = 1f;
param_81 = 4f;
bpOvals_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81));
let _e643 = param_73;
w_3 = _e643;
let _e646 = (*at_1)[0u];
let _e649 = given.uTime;
let _e653 = (*at_1)[1u];
param_82 = vec2<f32>(((_e646 * 3f) - (_e649 * 0.008f)), (_e653 * 4f));
let _e656 = noise_f((&param_82));
let _e660 = w_3[1u];
w_3[1u] = (_e660 + ((0.05f * _e565) * (_e656 - 0.5f)));
let _e663 = (*at_1)[0u];
let _e666 = (*at_1)[1u];
param_83 = vec2<f32>(((_e663 * 4f) + 9f), ((_e666 * 7f) + (_e649 * 0.01f)));
let _e671 = noise_f((&param_83));
let _e675 = w_3[0u];
w_3[0u] = (_e675 + ((0.12f * _e565) * (_e671 - 0.5f)));
let _e678 = (*at_1)[0u];
let _e682 = (*at_1)[1u];
param_84 = vec2<f32>(((_e678 * 11f) + (_e649 * 0.013f)), ((_e682 * 10f) + 5f));
let _e686 = noise_f((&param_84));
let _e689 = w_3[1u];
w_3[1u] = (_e689 + ((0.022f * _e565) * (_e686 - 0.5f)));
let _e692 = w_3;
param_85 = _e692;
param_86 = 1f;
param_87 = (5f * _e560);
bpCurls_f((&param_85), (&param_86), (&param_87));
let _e693 = param_85;
w_3 = _e693;
param_88 = _e693;
param_89 = 2.3f;
param_90 = (4.4f * _e560);
bpCurls_f((&param_88), (&param_89), (&param_90));
let _e695 = param_88;
w_3 = _e695;
let _e696 = w_3[1u];
param_91 = _e696;
let _e697 = bpS_f((&param_91));
let _e699 = floor((_e697 + 0.5f));
let _e700 = (_e697 - _e699);
let _e701 = fwidth(_e697);
let _e704 = smoothstep((-0.12f - _e701), (0.12f + _e701), _e700);
let _e708 = (*z);
let _e711 = ((vec2<f32>(1f, 1f) - smoothstep(vec2<f32>(0.025f, 0.008f), vec2<f32>(0.07f, 0.03f), vec2(_e701))) * vec2<f32>(1f, smoothstep(0.08f, 0.38f, _e708)));
fine_1 = _e711;
let _e712 = (_e699 - 1f);
let _e713 = w_3;
param_92 = _e713;
param_93 = _e697;
param_94 = _e712;
param_95 = _e711;
let _e714 = bpStreaks_f((&param_92), (&param_93), (&param_94), (&param_95));
let _e715 = w_3;
param_96 = _e715;
param_97 = _e697;
param_98 = _e699;
param_99 = _e711;
let _e716 = bpStreaks_f((&param_96), (&param_97), (&param_98), (&param_99));
let _e717 = vec3(_e704);
let _e718 = mix(_e714, _e716, _e717);
tex = _e718;
let _e719 = w_3;
bpW = _e719;
bpTex = _e718;
param_100 = _e712;
let _e720 = bpBelt_f((&param_100));
param_101 = _e699;
let _e721 = bpBelt_f((&param_101));
param_102 = _e712;
let _e723 = bpHeard_f((&param_102));
param_103 = _e699;
let _e724 = bpHeard_f((&param_103));
let _e725 = mix(_e723, _e724, _e704);
bpGlow = _e725;
param_104 = vec2<f32>((_e697 * 4f), 2.5f);
let _e728 = noise_f((&param_104));
param_105 = vec2<f32>((_e697 * 11f), 8.5f);
let _e731 = noise_f((&param_105));
let _e733 = fine_1[0u];
let _e740 = (*sharp);
let _e745 = tex[0u];
let _e749 = tex[1u];
let _e754 = tex[2u];
let _e760 = ((mix(_e720, _e721, _e717) * (0.74f + (0.36f * (_e728 + (0.4f * mix(0.5f, _e731, _e733)))))) * (1f + ((_e740 * (0.55f + (0.5f * _e725))) * (((0.55f * (_e745 - 0.5f)) + (0.6f * (_e749 - 0.5f))) + (0.45f * (_e754 - 0.5f))))));
let _e762 = tex[0u];
let _e766 = mix(_e760, (_e760 * vec3<f32>(1.22f, 0.86f, 0.64f)), vec3((smoothstep(0.5f, 0.8f, _e762) * 0.5f)));
let _e770 = tex[1u];
let _e773 = (*at_1)[1u];
let _e779 = mix(_e766, (vec3(dot(_e766, vec3<f32>(0.333f, 0.333f, 0.333f))) * vec3<f32>(0.84f, 1f, 1.16f)), vec3(((smoothstep(0.55f, 0.85f, _e770) * 0.45f) + (0.5f * smoothstep(0.6f, 1.2f, abs(_e773))))));
let _e782 = given.uOwn[2i];
param_106 = _e782;
let _e783 = bpUp_f((&param_106));
param_107 = -(_e782);
let _e785 = bpUp_f((&param_107));
phi_5321_ = _e779;
if (_e783 > 0f) {
let _e787 = (*at_1);
param_108 = ((_e787 * 2.7f) + vec2<f32>(4f, 4f));
let _e790 = noise_f((&param_108));
let _e791 = (*at_1);
param_109 = ((_e791 * 6.1f) + vec2<f32>(11f, 11f));
let _e794 = noise_f((&param_109));
let _e795 = (_e790 + _e794);
let _e797 = (*at_1);
param_110 = ((_e797 * vec2<f32>(2.3f, 3.1f)) + vec2((1.5f * _e790)));
let _e802 = noise_f((&param_110));
let _e803 = (*at_1);
param_111 = (((_e803 * vec2<f32>(4.7f, 3.7f)) + vec2((1.1f * _e794))) + vec2<f32>(20f, 20f));
let _e809 = noise_f((&param_111));
lines = abs((vec2<f32>(_e802, _e809) - vec2<f32>(0.5f, 0.5f)));
let _e813 = (*at_1);
param_112 = (((_e813 * vec2<f32>(9f, 13f)) + vec2(_e795)) + vec2<f32>(40f, 40f));
let _e818 = noise_f((&param_112));
let _e822 = lines[0u];
let _e826 = lines[1u];
let _e835 = clamp((((1f - smoothstep(0.004f, 0.035f, _e822)) + (0.8f * (1f - smoothstep(0f, 0.03f, _e826)))) + (0.5f * (1f - smoothstep(0f, 0.07f, abs((_e818 - 0.5f)))))), 0f, 1f);
let _e838 = given.uKind[1i];
let _e849 = given.uKind[2i];
let _e857 = lines[0u];
phi_5321_ = mix(_e779, (mix(((mix(vec3<f32>(0.72f, 0.76f, 0.78f), (_e838 * _e838), vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.62f + (0.5f * _e794))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + _e779), vec3<f32>(0.75f, 0.75f, 0.75f))), ((_e849 * _e849) * 0.5f), vec3((_e835 * (0.55f + (0.4f * _e790))))) * (1f + ((0.3f * (1f - smoothstep(0.03f, 0.1f, _e857))) * (1f - _e835)))), vec3(_e783));
}
let _e868 = phi_5321_;
phi_5322_ = _e868;
if (_e785 > 0f) {
let _e870 = (*at_1);
param_113 = ((_e870 * vec2<f32>(1.7f, 2.1f)) + vec2<f32>(2f, 2f));
let _e873 = fbm_f((&param_113));
let _e877 = given.uKind[0i];
let _e885 = given.uKind[2i];
let _e888 = given.uKind[3i];
let _e891 = mix(_e885, _e888, vec3(smoothstep(0.53f, 0.68f, _e873)));
let _e892 = (*at_1);
param_114 = (_e892 * 23f);
let _e894 = noise_f((&param_114));
let _e899 = tex[0u];
let _e901 = tex[1u];
let _e904 = tex[2u];
phi_5322_ = mix(_e868, mix(mix(((_e877 * _e877) * (0.22f + (0.5f * smoothstep(0.4f, 0.5f, _e873)))), (_e891 * (_e891 * (0.5f + (0.5f * _e894)))), vec3(smoothstep(0.5f, 0.535f, _e873))), vec3<f32>(0.9f, 0.92f, 0.94f), vec3((0.93f * smoothstep(0.5f, 0.78f, ((((0.5f * _e899) + (0.28f * _e901)) + (0.12f * _e904)) + (0.3f * mix((_e712 - (floor((_e712 / 2f)) * 2f)), (_e699 - (floor((_e699 / 2f)) * 2f)), smoothstep((-0.3f - _e701), (0.3f + _e701), _e700)))))))), vec3(_e785));
}
let _e930 = phi_5322_;
let _e931 = dot(_e930, vec3<f32>(0.3f, 0.55f, 0.15f));
param_115 = _e712;
let _e932 = bpKind_f((&param_115));
param_116 = f32(_e932);
let _e934 = bpAmount_f((&param_116));
param_117 = _e699;
let _e935 = bpKind_f((&param_117));
param_118 = f32(_e935);
let _e937 = bpAmount_f((&param_118));
param_119 = _e712;
let _e938 = bpKind_f((&param_119));
let _e941 = given.uKind[_e938];
param_120 = _e941;
let _e942 = bpDye_f((&param_120));
param_121 = _e699;
let _e943 = bpKind_f((&param_121));
let _e946 = given.uKind[_e943];
param_122 = _e946;
let _e947 = bpDye_f((&param_122));
let _e961 = tex[0u];
let _e966 = mix(_e930, ((vec3((0.3f * _e931)) + (_e930 * 0.7f)) * (vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e942, _e947, _e717) * 1.4f))), vec3((((0.8f * mix(_e934, _e937, _e704)) * (1f - (0.8f * _e931))) * (0.4f + (0.9f * _e961)))));
let _e968 = (*p_5)[0u];
let _e972 = (*p_5)[1u];
let _e975 = w_3;
let _e976 = (*at_1);
param_123 = (vec2<f32>(((_e968 * 0.56179774f) + 0.5f), (0.5f - _e972)) + ((_e975 - _e976) * vec2<f32>(0.5f, -0.6f)));
let _e980 = piece_f((&param_123));
pc = _e980;
let _e987 = pc[3u];
param_124 = (_e980.xyz / vec3(max(_e987, 0.05f)));
let _e991 = bpDye_f((&param_124));
let _e998 = pc[3u];
let _e1001 = tex[0u];
let _e1003 = tex[1u];
let _e1012 = given.uEnergy;
let _e1016 = (mix(_e966, ((vec3((0.35f * _e931)) + (_e966 * 0.65f)) * (vec3<f32>(0.15f, 0.15f, 0.15f) + (_e991 * 1.4f))), vec3((((0.6f * (1f - (0.6f * _e931))) * smoothstep(0.02f, 0.8f, _e998)) * smoothstep(0.25f, 0.65f, (0.5f * (_e1001 + _e1003)))))) * (1f + ((0.45f * _e1012) * _e725)));
let _e1017 = bpCore;
phi_5325_ = _e1016;
if (_e1017 > 0f) {
let _e1019 = bpIn;
let _e1020 = length(_e1019);
param_125 = ((3f * _e1020) - (_e649 * 0.04f));
let _e1024 = rot_f((&param_125));
let _e1025 = bpIn;
let _e1026 = (_e1024 * _e1025);
param_126 = ((_e1026 * 3f) + vec2<f32>(4f, 4f));
let _e1029 = noise_f((&param_126));
param_127 = (vec2<f32>((_e1020 * 9f), 2f) + _e1026);
let _e1034 = noise_f((&param_127));
let _e1036 = ((_e1029 * 0.6f) + (0.4f * _e1034));
let _e1042 = bpPale;
let _e1044 = mix(mix(vec3<f32>(0.55f, 0.2f, 0.1f), vec3<f32>(0.72f, 0.4f, 0.24f), vec3(_e1036)), (vec3<f32>(0.85f, 0.82f, 0.74f) * (0.75f + (0.4f * _e1036))), vec3(_e1042));
let _e1045 = bpAny;
phi_5323_ = _e1044;
if (_e1045 > 0f) {
let _e1049 = given.uKind[3i];
let _e1052 = given.uKind[4i];
let _e1053 = bpPale;
let _e1056 = bpPale;
let _e1063 = bpAny;
phi_5323_ = mix(_e1044, ((mix(_e1049, _e1052, vec3(_e1053)) * mix(_e1049, _e1052, vec3(_e1056))) * (0.6f + (0.8f * _e1036))), vec3((0.8f * _e1063)));
}
let _e1068 = phi_5323_;
let _e1071 = given.uKind[1i];
let _e1072 = bpAny;
let _e1080 = bpCore;
phi_5325_ = mix(_e1016, mix(_e1068, mix(vec3<f32>(0.86f, 0.78f, 0.66f), _e1071, vec3((0.6f * _e1072))), vec3((smoothstep(0.55f, 0.95f, _e1020) * 0.6f))), vec3(((_e1080 * 0.85f) * (1f - (0.8f * max(_e783, _e785))))));
}
let _e1089 = phi_5325_;
let _e1092 = given.uKind[1i];
let _e1094 = bpAny;
let _e1097 = (*z);
return mix(mix(vec3<f32>(0.6f, 0.48f, 0.36f), (_e1092 * _e1092), vec3(_e1094)), _e1089, vec3(clamp((_e1097 * 8f), 0f, 1f)));
}
fn bpFrame_f(turn_1: ptr<function, f32>, tip: ptr<function, f32>) -> mat3x3<f32> {
let _e456 = (*turn_1);
let _e457 = cos(_e456);
let _e458 = (*turn_1);
let _e459 = sin(_e458);
let _e460 = (*tip);
let _e461 = cos(_e460);
let _e462 = (*tip);
let _e463 = sin(_e462);
return (mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, _e461, _e463), vec3<f32>(0f, -(_e463), _e461)) * mat3x3<f32>(vec3<f32>(_e457, -(_e459), 0f), vec3<f32>(_e459, _e457, 0f), vec3<f32>(0f, 0f, 1f)));
}
fn bpMoon_f(md: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, seed_1: ptr<function, f32>) -> vec4<f32> {
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var param_131: f32;
let _e461 = (*md);
let _e462 = length(_e461);
if (_e462 > 1.1f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e464 = (*md);
let _e472 = (*md);
let _e474 = (*seed_1);
param_128 = ((_e472 * 2.3f) + vec2((_e474 * 5f)));
let _e478 = noise_f((&param_128));
let _e481 = (*md);
let _e483 = (*seed_1);
param_129 = ((_e481 * 5f) + vec2(_e483));
let _e486 = noise_f((&param_129));
let _e490 = (*seed_1);
param_130 = _e490;
let _e491 = bpKind_f((&param_130));
let _e494 = given.uKind[_e491];
let _e495 = (*seed_1);
param_131 = _e495;
let _e496 = bpKind_f((&param_131));
let _e499 = given.uKind[_e496];
let _e503 = bpSun;
let _e508 = ((mix(vec3<f32>(0.75f, 0.72f, 0.68f), (_e494 * _e499), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.5f + (0.7f * _e478)) - (0.25f * smoothstep(0.55f, 0.7f, _e486)))) * (0.015f + (1.7f * clamp(dot(vec3<f32>(_e464.x, _e464.y, sqrt(max((1f - (_e462 * _e462)), 0f))), _e503), 0f, 1f))));
let _e509 = (*px_1);
return vec4<f32>(_e508.x, _e508.y, _e508.z, (1f - smoothstep((1f - (2f * _e509)), 1f, _e462)));
}
fn bpSpace_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_132: vec2<f32>;
var v: vec2<f32>;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var h_2: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var phi_5327_: vec3<f32>;
var phi_5326_: i32;
var local_3: vec3<f32>;
var local_4: vec3<f32>;
let _e466 = given.uOwn[6i];
if (_e466 > 0f) {
let _e470 = given.uKind[1i];
let _e475 = (*p_6);
let _e481 = (*p_6);
param_132 = (_e481 * 3f);
let _e483 = noise_f((&param_132));
return (((mix(vec3<f32>(1.25f, 1.1f, 0.9f), ((_e470 * _e470) * 1.9f), vec3<f32>(0.7f, 0.7f, 0.7f)) * _e466) * (1f - (0.35f * length((_e475 - vec2<f32>(-0.5f, 0.3f)))))) * (0.96f + (0.08f * _e483)));
}
if (_e466 == 0f) {
return vec3<f32>(0f, 0f, 0f);
}
param_133 = 0.5f;
let _e488 = rot_f((&param_133));
let _e489 = (*p_6);
let _e490 = (_e488 * _e489);
v = _e490;
param_134 = ((_e490 * vec2<f32>(2f, 3.2f)) + vec2<f32>(5f, 5f));
let _e493 = fbm_f((&param_134));
param_135 = ((_e490 * vec2<f32>(4f, 7f)) + vec2<f32>(11f, 11f));
let _e496 = fbm_f((&param_135));
let _e498 = v[1u];
let _e501 = (0.2f * (_e493 - 0.5f));
let _e504 = v[1u];
let _e508 = exp(((-9f * ((_e498 - 0.1f) + _e501)) * ((_e504 - 0.1f) + _e501)));
let _e511 = given.uKind[0i];
let _e517 = given.uKind[3i];
param_136 = ((_e490 * vec2<f32>(3f, 8f)) + vec2<f32>(31f, 31f));
let _e529 = fbm_f((&param_136));
phi_5327_ = ((((((_e511 * _e511) * smoothstep(0.35f, 0.8f, _e493)) + (((_e517 * _e517) * _e508) * smoothstep(0.35f, 0.7f, _e496))) * 0.22f) * (0.2f + _e508)) * (1f - ((0.8f * _e508) * smoothstep(0.5f, 0.62f, _e529))));
phi_5326_ = 0i;
loop {
let _e535 = phi_5327_;
let _e537 = phi_5326_;
local_3 = _e535;
if (_e537 < 2i) {
let _e539 = (*p_6);
let _e540 = f32(_e537);
let _e542 = (21f + (24f * _e540));
let _e543 = (_e539 * _e542);
let _e544 = floor(_e543);
param_137 = (_e544 + vec2((7f * _e540)));
let _e548 = hash22_f((&param_137));
h_2 = _e548;
let _e552 = h_2[0u];
let _e555 = h_2[1u];
param_138 = (_e544 + vec2<f32>(3f, 3f));
let _e563 = hash22_f((&param_138));
let _e570 = given.uRes[1u];
local_4 = (_e535 + vec3(((step((0.72f - (0.4f * _e508)), _e552) * (0.02f + (0.6f * pow(_e555, 6f)))) * (1f - smoothstep(0.4f, 1.4f, ((length((((_e543 - _e544) - vec2<f32>(0.2f, 0.2f)) - (_e563 * 0.6f))) / _e542) * min(_e570, 700f)))))));
continue;
} else {
break;
}
continuing {
let _e585 = local_4;
phi_5327_ = _e585;
phi_5326_ = (_e537 + 1i);
}
}
let _e581 = local_3;
return (_e581 * -(_e466));
}
fn bpRim_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_139: f32;
var param_140: f32;
var mid: vec2<f32>;
var q_1: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var hs: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var m: vec4<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: vec3<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var P: vec3<f32>;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var pc_1: vec4<f32>;
var param_173: vec2<f32>;
var param_174: vec3<f32>;
var param_175: vec3<f32>;
var param_176: f32;
var param_177: f32;
var ro: vec3<f32>;
var rd: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var phi_5349_: f32;
var phi_5350_: f32;
var phi_5360_: f32;
var phi_5353_: vec3<f32>;
var phi_5351_: i32;
var phi_5352_: vec3<f32>;
var phi_5354_: vec3<f32>;
var phi_5356_: vec3<f32>;
var phi_5367_: vec3<f32>;
var phi_5370_: vec3<f32>;
var phi_5371_: vec3<f32>;
var phi_5375_: vec3<f32>;
var phi_5376_: f32;
var phi_5378_: vec3<f32>;
var phi_5377_: vec3<f32>;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e507 = given.uOwn[3i];
param_139 = _e507;
let _e508 = bpUp_f((&param_139));
param_140 = -(_e507);
let _e510 = bpUp_f((&param_140));
mid = vec2<f32>(0.35f, -2.27f);
let _e511 = (_e508 > 0f);
phi_5349_ = 2.2f;
if _e511 {
let _e513 = mid;
mid = mix(_e513, vec2<f32>(0f, -0.02f), vec2(_e508));
phi_5349_ = mix(2.2f, 0.3f, _e508);
}
let _e517 = phi_5349_;
phi_5350_ = _e517;
if (_e510 > 0f) {
let _e521 = mid[1u];
mid[1u] = mix(_e521, -5.36f, _e510);
phi_5350_ = mix(_e517, 5.2f, _e510);
}
let _e524 = phi_5350_;
let _e525 = (*p_7);
let _e526 = mid;
let _e529 = ((_e525 - _e526) / vec2(_e524));
q_1 = _e529;
let _e530 = length(_e529);
let _e533 = given.uRes[1u];
let _e535 = (1f / (_e533 * _e524));
let _e537 = ((_e530 - 1f) * _e524);
let _e539 = given.uLoop;
let _e545 = given.uTime;
let _e549 = ((-0.2f + (0.035f * sin((6.2831855f * _e539)))) + (0.03f * sin((_e545 * 0.017f))));
let _e552 = vec2<f32>(sin(_e549), cos(_e549));
let _e554 = q_1[0u];
let _e556 = q_1[1u];
let _e559 = (atan2(_e554, max(_e556, 0.01f)) - _e549);
phi_5360_ = _e559;
if _e511 {
phi_5360_ = mix(_e559, (acos(clamp((dot(_e529, _e552) / max(_e530, 0.0001f)), -1f, 1f)) * 0.28f), _e508);
}
let _e568 = phi_5360_;
let _e569 = (_e552 * 0.3f);
let _e572 = given.uOwn[5i];
param_141 = _e572;
let _e573 = bpUp_f((&param_141));
param_142 = _e572;
let _e580 = bpUp_f((&param_142));
bpSun = normalize(vec3<f32>(-0.7f, -0.45f, (-0.12f + (0.8f * _e580))));
param_143 = -(_e572);
let _e586 = bpUp_f((&param_143));
let _e589 = given.uOwn[6i];
param_144 = _e589;
let _e590 = bpUp_f((&param_144));
let _e591 = (*p_7);
param_145 = _e591;
let _e592 = bpSpace_f((&param_145));
let _e595 = (1f + _e535);
let _e596 = smoothstep((1f - _e535), _e595, _e530);
let _e598 = (*p_7);
let _e599 = (_e598 * 13f);
let _e600 = floor(_e599);
param_146 = (_e600 + vec2<f32>(3f, 3f));
let _e602 = hash22_f((&param_146));
hs = _e602;
let _e604 = hs[0u];
param_147 = (_e600 + vec2<f32>(11f, 11f));
let _e609 = hash22_f((&param_147));
let _e624 = hs[1u];
param_148 = (_e600 + vec2<f32>(5f, 5f));
let _e630 = hash21_f((&param_148));
let _e636 = ((vec3<f32>(0.0002f, 0.0003f, 0.0007f) + _e592) + ((mix(vec3<f32>(0.7f, 0.8f, 1f), vec3<f32>(1f, 0.85f, 0.7f), vec3(_e630)) * (((step(0.7f, _e604) * (1f - smoothstep(0.3f, 1.5f, (((length((((_e599 - _e600) - vec2<f32>(0.15f, 0.15f)) - (_e609 * 0.7f))) * 0.07692308f) * _e533) * min(1f, (700f / _e533)))))) * (1f - _e590)) * (0.02f + (0.45f * pow(_e624, 7f))))) * smoothstep(0.02f, 0.25f, _e537)));
let _e639 = given.uOwn[7i];
phi_5352_ = _e636;
if (_e639 < 0f) {
phi_5353_ = _e636;
phi_5351_ = 0i;
loop {
let _e642 = phi_5353_;
let _e644 = phi_5351_;
local_6 = _e642;
if (_e644 < 6i) {
let _e646 = f32(_e644);
param_149 = (_e646 + 1.7f);
let _e648 = hash11_f((&param_149));
let _e650 = (0.018f + (0.05f * _e648));
let _e651 = (*p_7);
param_150 = ((_e651 - vec2<f32>(((-0.82f + (0.3f * _e646)) + (0.05f * sin(((_e545 * 0.008f) + (_e646 * 2f))))), ((0.08f + (0.3f * sin(((_e646 * 0.62f) + 0.15f)))) + (0.03f * sin(((_e545 * 0.011f) + _e646)))))) / vec2(_e650));
param_151 = (1f / (_e533 * _e650));
param_152 = _e646;
let _e676 = bpMoon_f((&param_150), (&param_151), (&param_152));
m = _e676;
let _e679 = m[3u];
local_5 = mix(_e642, _e676.xyz, vec3((_e679 * -(_e639))));
continue;
} else {
break;
}
continuing {
let _e1307 = local_5;
phi_5353_ = _e1307;
phi_5351_ = (_e644 + 1i);
}
}
let _e1311 = local_6;
phi_5352_ = _e1311;
}
let _e686 = phi_5352_;
let _e687 = (_e590 > 0f);
phi_5354_ = _e686;
if _e687 {
let _e689 = (*p_7)[1u];
let _e692 = given.uHits;
let _e697 = (*p_7)[0u];
let _e699 = (((_e689 + 0.1f) - (0.5f * (1f - _e692))) - (0.25f * _e697));
let _e706 = (*p_7);
param_153 = ((_e706 * vec2<f32>(0.56179774f, 1f)) + vec2<f32>(0.5f, 0.5f));
let _e709 = piece_f((&param_153));
phi_5354_ = (_e686 * (vec3<f32>(1f, 1f, 1f) + ((vec3(((0.35f * _e692) * exp(((_e699 * -5f) * (_e699 * 5f))))) + ((_e709.xyz - vec3<f32>(0.3f, 0.3f, 0.3f)) * 0.25f)) * _e590)));
}
let _e719 = phi_5354_;
let _e729 = (*p_7);
let _e731 = ((_e729 - vec2<f32>((0.36f + (0.06f * sin((_e545 * 0.006f)))), (0.16f + (0.05f * sin((_e545 * 0.011f)))))) * vec2<f32>(20.833334f, 20.833334f));
let _e732 = length(_e731);
param_154 = ((_e731 * 2.2f) + vec2<f32>(3f, 3f));
let _e747 = noise_f((&param_154));
let _e755 = ((vec3<f32>(0.9f, 0.86f, 0.8f) * (0.55f + (0.6f * _e747))) * (0.002f + (1.5f * smoothstep(-0.02f, 0.95f, dot(vec3<f32>(_e731.x, _e731.y, sqrt(max((1f - (_e732 * _e732)), 0f))), vec3<f32>(-0.83256674f, -0.53522146f, -0.14272572f))))));
phi_5356_ = _e755;
if _e687 {
phi_5356_ = (_e755 + (_e719 * (_e590 * 0.9f)));
}
let _e760 = phi_5356_;
let _e764 = (-(_e568) * _e568);
let _e766 = exp((_e764 * 14f));
let _e768 = exp((_e764 * 4f));
let _e769 = max(_e537, 0f);
let _e771 = given.uSpace;
let _e774 = given.uMic;
let _e777 = (mix(0.7f, 1.4f, _e771) * (1f + (0.5f * _e774)));
let _e779 = given.uTexture;
let _e784 = (_e568 * 5f);
let _e785 = (_e545 * 0.03f);
param_155 = vec2<f32>(_e784, _e785);
let _e787 = noise_f((&param_155));
let _e792 = -(_e769);
let _e801 = given.uDrone;
let _e803 = (0.8f + (0.8f * _e801));
let _e818 = given.uKind[1i];
param_156 = _e818;
let _e819 = bpDye_f((&param_156));
let _e821 = given.uPad;
let _e826 = (0.6f + (0.7f * _e821));
let _e828 = (_e768 * (1f + (((0.15f + (0.35f * _e779)) * sin((((_e769 / _e777) * 420f) + (2f * _e787)))) * exp((_e769 * -22f)))));
let _e844 = (_e568 * 9f);
param_157 = vec2<f32>(_e844, (_e545 * 0.05f));
let _e847 = noise_f((&param_157));
let _e849 = ((_e769 - (0.04f * _e777)) - (0.004f * _e847));
let _e853 = given.uKind[3i];
param_158 = _e853;
let _e854 = bpDye_f((&param_158));
let _e856 = given.uPhrase;
param_159 = vec2<f32>((_e844 + _e785), 3f);
let _e866 = noise_f((&param_159));
let _e869 = (((((((vec3<f32>(1f, 0.36f, 0.08f) * ((1.8f * _e766) + 0.1f)) * _e803) * exp((_e792 / (0.006f * _e777)))) + (((vec3<f32>(2f, 1.5f, 1f) * _e766) * _e766) * exp((_e792 / (0.0035f * _e777))))) + (((mix(vec3<f32>(0.12f, 0.34f, 0.9f), _e819, vec3((0.3f * _e821))) * _e826) * (_e828 + 0.02f)) * exp((_e792 / (0.022f * _e777))))) + ((vec3<f32>(0.012f, 0.02f, 0.08f) * _e768) * exp((_e792 / (0.09f * _e777))))) + (((((_e854 * _e856) * 0.13f) * exp(((_e849 * -142.85713f) * (_e849 * 142.85713f)))) * _e768) * smoothstep(0.2f, 0.9f, _e866)));
let _e871 = ((_e529 - _e552) * _e524);
let _e874 = given.uCue;
let _e877 = (abs(_e568) - (0.5f * (1f - _e874)));
let _e880 = dot(_e871, _e871);
let _e885 = length(_e871);
let _e898 = abs(_e537);
let _e904 = bpAny;
phi_5367_ = _e869;
if (_e904 > 0f) {
let _e917 = given.uKind[0i];
let _e928 = bpAny;
phi_5367_ = mix(_e869, ((((((_e853 * _e853) * 2.2f) * (_e766 + 0.06f)) * _e803) * exp((_e792 / (0.007f * _e777)))) + (((((_e917 * _e917) * 1.5f) * _e826) * (_e828 + 0.03f)) * exp((_e792 / (0.026f * _e777))))), vec3((0.75f * _e928)));
}
let _e933 = phi_5367_;
let _e934 = bpAny;
phi_5370_ = _e933;
if (_e934 > 0f) {
let _e936 = bpAny;
let _e939 = given.uHits;
let _e941 = (*p_7);
let _e943 = (*p_7);
let _e945 = dot((_e941 - vec2<f32>(0.2f, 0.1f)), (_e943 - vec2<f32>(0.2f, 0.1f)));
phi_5370_ = (_e933 * (1f + (((_e936 * 1.6f) * _e939) * exp((_e945 * -9f)))));
}
let _e953 = phi_5370_;
phi_5371_ = _e953;
if (_e586 > 0f) {
param_160 = vec2<f32>((_e568 * 3f), _e785);
let _e957 = noise_f((&param_160));
param_161 = vec2<f32>(((_e568 * 70f) + (_e957 * 19.800001f)), (_e545 * 0.12f));
let _e964 = noise_f((&param_161));
param_162 = vec2<f32>((_e568 * 170f), (_e545 * 0.2f));
let _e969 = noise_f((&param_162));
let _e971 = ((_e964 * 0.6f) + (0.4f * _e969));
param_163 = vec2<f32>(((_e568 * 4f) + 3f), (_e545 * 0.02f));
let _e977 = noise_f((&param_163));
let _e981 = ((_e769 - 0.03f) - ((0.045f * _e977) * (0.4f + (2.2f * _e957))));
param_164 = vec2<f32>((_e784 - (_e545 * 0.01f)), 7f);
let _e995 = noise_f((&param_164));
let _e1003 = given.uKind[2i];
let _e1013 = given.uLevel;
let _e1017 = given.uHits;
phi_5371_ = mix(_e953, ((_e953 * 0.12f) + ((mix((_e818 * _e818), (_e1003 * _e1003), vec3(smoothstep(0f, 0.2f, _e981))) * (((smoothstep(-0.008f, 0.012f, _e981) * exp((-(max(_e981, 0f)) / (0.03f + (0.065f * _e971))))) * (0.25f + _e971)) * (0.35f + (0.65f * smoothstep(0.3f, 0.7f, _e995))))) * (((0.5f + (1.1f * _e821)) + (0.6f * _e1013)) + (0.6f * _e1017)))), vec3(_e586));
}
let _e1025 = phi_5371_;
let _e1032 = (_e1025 * ((1f - (0.85f * _e590)) * (1f + ((1.6f * _e874) * _e768))));
let _e1034 = (mix(_e719, _e760, vec3((1f - smoothstep((1f - (41.666668f / _e533)), 1f, _e732)))) + (_e1032 * _e596));
phi_5375_ = _e1034;
if (_e530 < _e595) {
let _e1039 = sqrt(max((1f - (_e530 * _e530)), 0f));
let _e1042 = vec3<f32>(_e529.x, _e529.y, _e1039);
param_165 = -0.3f;
param_166 = 0.75f;
let _e1043 = bpFrame_f((&param_165), (&param_166));
P = (_e1043 * _e1042);
let _e1046 = P[1u];
let _e1050 = P[0u];
let _e1052 = P[2u];
let _e1060 = given.uTone;
param_167 = (vec2<f32>(atan2(_e1050, (_e1052 + 0.00001f)), asin(clamp(_e1046, -1f, 1f))) * mix(mix(1.6f, 1f, _e508), 3.4f, _e510));
param_168 = _e1039;
let _e1063 = (*p_7);
param_169 = _e1063;
param_170 = (0.8f + (0.6f * _e1060));
let _e1064 = bpClouds_f((&param_167), (&param_168), (&param_169), (&param_170));
let _e1065 = dot(_e1042, normalize(vec3<f32>(_e569.x, _e569.y, (-0.954f + (1.45f * _e573)))));
let _e1066 = smoothstep(-0.12f, 0.32f, _e1065);
param_171 = _e572;
let _e1067 = bpUp_f((&param_171));
let _e1080 = bpAny;
param_172 = _e572;
let _e1084 = bpUp_f((&param_172));
let _e1094 = (1f - smoothstep(-0.05f, 0.1f, _e1065));
let _e1106 = (*p_7)[0u];
let _e1110 = (*p_7)[1u];
param_173 = vec2<f32>(((_e1106 * 0.56179774f) + 0.5f), clamp((1f + ((_e1110 + 0.02f) * 2f)), 0f, 1f));
let _e1116 = piece_f((&param_173));
pc_1 = _e1116;
let _e1119 = pc_1[3u];
param_174 = (_e1116.xyz / vec3(max(_e1119, 0.05f)));
let _e1123 = bpDye_f((&param_174));
let _e1124 = pc_1[3u];
let _e1127 = bpTex[0u];
let _e1130 = bpTex[1u];
let _e1140 = given.uEnergy;
let _e1141 = (0.4f + _e1140);
let _e1145 = bpTex[1u];
let _e1148 = bpGlow;
let _e1162 = (*p_7);
let _e1164 = ((_e1162 - vec2<f32>((0.28f + (0.3f * sin((_e545 * 0.13f)))), (-0.27f + (0.06f * sin((_e545 * 0.09f)))))) * vec2<f32>(7.692308f, 16.666668f));
let _e1167 = given.uKind[4i];
param_175 = _e1167;
let _e1168 = bpDye_f((&param_175));
let _e1171 = given.uHits;
let _e1178 = bpTex[0u];
let _e1180 = bpTex[1u];
let _e1185 = (*p_7);
let _e1192 = ((_e1185 + vec2<f32>((0.3f + (0.2f * sin((_e545 * 0.1f)))), 0.36f)) * vec2<f32>(10f, 22.222221f));
let _e1194 = given.uKeys;
let _e1201 = bpTex[1u];
phi_5375_ = mix(_e1034, ((((((((((_e1064 * mix(mix(vec3<f32>(1f, 0.28f, 0.07f), (_e853 * _e853), vec3((_e1080 * 0.7f))), mix(vec3<f32>(1f, 0.8f, 0.55f), vec3<f32>(1f, 0.97f, 0.92f), vec3(_e1084)), vec3(smoothstep(0f, 0.3f, _e1065)))) * (_e1066 * (((_e1066 * (0.2f + (0.8f * max(_e766, _e1067)))) * (1f - _e586)) * (1f + ((1.8f * _e874) * _e766))))) * 3f) + ((_e1064 * vec3<f32>(0.016f, 0.024f, 0.044f)) * (1f - (0.7f * _e508)))) + (_e1064 * ((0.14f * _e590) + (0.02f * _e586)))) + ((((_e1123 * _e1124) * (0.004f + (0.13f * smoothstep(0.46f, 0.8f, (0.5f * (_e1127 + _e1130)))))) * _e1094) * _e1141)) + (((((_e1064 * vec3<f32>(0.05f, 0.045f, 0.045f)) * smoothstep(0.3f, 0.8f, _e1145)) * _e1148) * _e1141) * _e1094)) + ((((mix(vec3<f32>(0.75f, 0.8f, 1f), _e1168, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e1171) * 1.5f) * exp(-(dot(_e1164, _e1164)))) * (0.1f + ((1.2f * _e1178) * _e1180)))) + ((((vec3<f32>(0.4f, 0.55f, 1f) * _e1194) * 0.6f) * exp(-(dot(_e1192, _e1192)))) * _e1201)) + ((_e1032 * 0.5f) * exp((_e537 * 60f)))), vec3((1f - _e596)));
}
let _e1212 = phi_5375_;
let _e1215 = given.uOwn[4i];
phi_5377_ = _e1212;
if (_e1215 > 0f) {
param_176 = -0.3f;
param_177 = mix(0.6f, 0.32f, _e508);
let _e1218 = bpFrame_f((&param_176), (&param_177));
let _e1219 = (*p_7);
let _e1223 = mix(((_e1219 - vec2<f32>(0.12f, -0.42f)) * vec2<f32>(2.5f, 2.5f)), _e529, vec2(_e508));
let _e1227 = (_e1218 * vec3<f32>(_e1223.x, _e1223.y, 0f));
ro = _e1227;
let _e1228 = (_e1218 * vec3<f32>(0f, 0f, 1f));
rd = _e1228;
let _e1230 = ro[1u];
let _e1233 = rd[1u];
let _e1234 = (-(_e1230) / _e1233);
let _e1242 = length((_e1227 + (_e1228 * _e1234)).xz);
let _e1245 = rd[1u];
param_178 = _e1242;
param_179 = min((mix((2.5f / _e533), _e535, _e508) / abs(_e1245)), 0.3f);
let _e1249 = bpRing_f((&param_178), (&param_179));
let _e1251 = (_e530 > 1f);
phi_5378_ = _e1212;
if (_e1251 || (_e1234 > sqrt(max((1f - (_e530 * _e530)), 0f)))) {
let _e1254 = bpAny;
let _e1257 = bpAny;
let _e1259 = given.uHits;
let _e1275 = given.uLevel;
param_180 = _e572;
let _e1283 = bpUp_f((&param_180));
if _e1251 {
phi_5376_ = 1f;
} else {
phi_5376_ = smoothstep(0.3f, 0.7f, _e508);
}
let _e1293 = phi_5376_;
phi_5378_ = mix(_e1212, ((mix(vec3<f32>(0.62f, 0.53f, 0.43f), _e818, vec3(_e1254)) * (1f + ((_e1257 * _e1259) * exp(-(pow((abs(((_e1242 - 1.3f) - (1.2f * (1f - _e1259)))) * 2.5f), 2f)))))) * ((((0.05f + ((1.1f * _e590) * (0.4f + (0.6f * _e1275)))) + (0.5f * smoothstep(-0.6f, 1.4f, dot(_e529, _e552)))) + (0.3f * _e1283)) + (0.4f * _e874))), vec3((((_e1249 * 0.85f) * _e1215) * _e1293)));
}
let _e1298 = phi_5378_;
phi_5377_ = _e1298;
}
let _e1300 = phi_5377_;
return (_e1300 + (((vec3<f32>(1f, 0.72f, 0.42f) * _e874) * ((1.6f * exp((_e880 * -2600f))) + (0.35f * exp((_e885 * -22f))))) + ((((vec3<f32>(1f, 0.6f, 0.3f) * _e874) * 1.6f) * exp(((_e877 * -16f) * (_e877 * 16f)))) * exp((_e898 * -180f)))));
}
fn bpStorm_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var sunP: vec3<f32>;
var param_186: f32;
var param_187: vec2<f32>;
var along: vec2<f32>;
var param_188: f32;
var P_1: vec3<f32>;
var c_7: vec3<f32>;
var param_189: vec2<f32>;
var param_190: f32;
var param_191: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: vec3<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var at_2: vec3<f32>;
var param_202: f32;
var m_1: vec4<f32>;
var param_203: vec2<f32>;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var phi_5329_: vec2<f32>;
var phi_5328_: f32;
var phi_5331_: f32;
var phi_5330_: vec2<f32>;
var phi_5332_: vec3<f32>;
var phi_5333_: f32;
var phi_5334_: f32;
var phi_5337_: vec3<f32>;
var phi_5343_: vec3<f32>;
var phi_5341_: f32;
var phi_5346_: vec3<f32>;
var phi_5347_: vec3<f32>;
var phi_5344_: i32;
var phi_5345_: vec3<f32>;
var phi_5348_: vec3<f32>;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
let _e491 = given.uOwn[3i];
phi_5329_ = vec2<f32>(0.2f, -0.2f);
phi_5328_ = 0.86f;
if (_e491 > 0f) {
phi_5329_ = mix(vec2<f32>(0.2f, -0.2f), vec2<f32>(-0.02f, 0f), vec2(_e491));
phi_5328_ = mix(0.86f, 0.31f, _e491);
}
let _e497 = phi_5329_;
let _e499 = phi_5328_;
phi_5331_ = _e499;
phi_5330_ = _e497;
if (_e491 < 0f) {
let _e501 = -(_e491);
phi_5331_ = mix(_e499, 2.1f, _e501);
phi_5330_ = mix(_e497, vec2<f32>(0.75f, -0.95f), vec2(_e501));
}
let _e506 = phi_5331_;
let _e508 = phi_5330_;
let _e509 = (*p_8);
let _e512 = ((_e509 - _e508) / vec2(_e506));
let _e515 = given.uRes[1u];
let _e516 = (_e515 * _e506);
let _e517 = (1f / _e516);
let _e518 = length(_e512);
let _e521 = given.uOwn[4i];
param_181 = _e521;
let _e522 = bpUp_f((&param_181));
param_182 = 0.25f;
param_183 = (0.028f + (0.42f * _e522));
let _e525 = bpFrame_f((&param_182), (&param_183));
let _e527 = given.uLoop;
let _e533 = given.uTime;
let _e540 = given.uOwn[5i];
param_184 = _e540;
let _e541 = bpUp_f((&param_184));
param_185 = -(_e540);
let _e545 = bpUp_f((&param_185));
let _e547 = ((((-1f + (0.1f * sin((6.2831855f * _e527)))) + (0.08f * sin((_e533 * 0.02f)))) + (0.8f * _e541)) - (1.05f * _e545));
sunP = (_e525 * vec3<f32>(sin(_e547), 0f, cos(_e547)));
let _e553 = sunP[0u];
let _e555 = sunP[2u];
let _e557 = normalize(vec3<f32>(_e553, -0.3f, _e555));
sunP = _e557;
let _e558 = (_e557 * _e525);
bpSun = _e558;
let _e561 = given.uOwn[6i];
param_186 = _e561;
let _e562 = bpUp_f((&param_186));
let _e563 = (*p_8);
param_187 = _e563;
let _e564 = bpSpace_f((&param_187));
let _e565 = (vec3<f32>(0.0002f, 0.0003f, 0.0006f) + _e564);
phi_5332_ = _e565;
if (_e562 > 0f) {
let _e569 = given.uHits;
let _e572 = ((_e518 - 1f) - (0.8f * (1f - _e569)));
let _e582 = given.uKind[4i];
phi_5332_ = (_e565 * (vec3<f32>(1f, 1f, 1f) - (mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(1f, 1f, 1f) - (_e582 * 0.5f)), vec3<f32>(0.5f, 0.5f, 0.5f)) * (((0.45f * _e562) * _e569) * exp(((_e572 * -4f) * (_e572 * 4f)))))));
}
let _e590 = phi_5332_;
let _e594 = sqrt(max((1f - (_e518 * _e518)), 0f));
let _e600 = given.uCue;
let _e601 = (1f - _e600);
let _e604 = (smoothstep(0f, 0.14f, _e601) * smoothstep(0f, 0.25f, _e600));
along = vec2<f32>(0.9689124f, 0.24740396f);
let _e609 = along[1u];
let _e612 = along[0u];
let _e615 = ((vec2<f32>(0.9689124f, 0.24740396f) * (-0.62f + (0.55f * _e601))) + (vec2<f32>(-(_e609), _e612) * 0.3f));
let _e618 = vec3<f32>(_e615.x, _e615.y, 1.1f);
let _e620 = given.uSpace;
let _e623 = given.uMic;
let _e628 = given.uKind[0i];
let _e629 = bpAny;
param_188 = _e561;
let _e632 = bpUp_f((&param_188));
let _e646 = (_e590 + ((((mix(vec3<f32>(0.5f, 0.62f, 0.8f), _e628, vec3(_e629)) * (1f - _e632)) * (0.4f + (0.5f * _e623))) * exp((-(max((_e518 - 1f), 0f)) * (mix(260f, 110f, _e620) / (1f + _e623))))) * smoothstep(-0.3f, 0.8f, (dot(_e512, _e558.xy) / max(_e518, 0.001f)))));
let _e648 = (1f + _e517);
phi_5343_ = _e646;
if (_e518 < _e648) {
let _e654 = vec3<f32>(_e512.x, _e512.y, _e594);
let _e655 = (_e525 * _e654);
P_1 = _e655;
let _e657 = P_1[1u];
let _e661 = P_1[0u];
let _e663 = P_1[2u];
let _e667 = dot(_e654, _e558);
let _e668 = vec2<f32>(atan2(_e661, (_e663 + 0.00001f)), asin(clamp(_e657, -1f, 1f)));
let _e670 = given.uTone;
param_189 = _e668;
param_190 = _e594;
let _e673 = (*p_8);
param_191 = _e673;
param_192 = (0.7f + (0.6f * _e670));
let _e674 = bpClouds_f((&param_189), (&param_190), (&param_191), (&param_192));
c_7 = _e674;
let _e685 = bpW;
param_193 = _e491;
let _e688 = bpUp_f((&param_193));
let _e693 = length(((mix(_e685, _e668, vec2<f32>(0.4f, 0.4f)) - vec2<f32>((-0.48f + (0.28f * sin((_e533 * 0.11f)))), (0.22f + (0.05f * sin(((_e533 * 0.073f) + 1f)))))) / (vec2<f32>(0.15f, 0.075f) * (1f + (1.5f * _e688)))));
let _e696 = given.uHits;
let _e699 = ((_e693 - 0.6f) - (2f * (1f - _e696)));
let _e706 = bpTex[1u];
let _e709 = bpTex[2u];
let _e722 = bpTex[0u];
let _e725 = (((_e696 * exp(((-(_e693) * _e693) * 0.7f))) * smoothstep(0.1f, 0.75f, ((_e706 * 0.6f) + (_e709 * 0.5f)))) + ((((0.8f * _e696) * _e696) * exp(((-(_e699) * _e699) * 5f))) * (0.3f + _e722)));
let _e728 = given.uKind[4i];
param_194 = _e728;
let _e729 = bpDye_f((&param_194));
let _e730 = mix(vec3<f32>(1f, 0.97f, 0.92f), _e729, vec3<f32>(0.22f, 0.22f, 0.22f));
let _e731 = c_7;
c_7 = mix(_e731, _e730, vec3(clamp(_e725, 0f, 1f)));
let _e741 = ((smoothstep(-0.12f, 0.55f, _e667) * (0.3f + (0.7f * clamp(_e667, 0f, 1f)))) * pow(max(_e594, 0.04f), 0.28f));
let _e742 = P_1[1u];
let _e745 = sunP[1u];
let _e746 = (-(_e742) / _e745);
if (_e746 > 0f) {
param_195 = -(_e521);
let _e749 = bpUp_f((&param_195));
let _e752 = sunP;
param_196 = length((_e655 + (_e752 * _e746)).xz);
param_197 = 0.012f;
let _e757 = bpRing_f((&param_196), (&param_197));
phi_5333_ = ((0.82f * (1f - _e749)) * _e757);
} else {
phi_5333_ = 0f;
}
let _e760 = phi_5333_;
let _e761 = (_e654 - _e618);
let _e762 = dot(_e761, _e558);
if (_e762 < 0f) {
phi_5334_ = ((0.95f * _e604) * (1f - smoothstep(0.0294f, 0.063f, length((_e761 - (_e558 * _e762))))));
} else {
phi_5334_ = 0f;
}
let _e772 = phi_5334_;
let _e779 = c_7;
param_198 = _e561;
let _e790 = bpUp_f((&param_198));
let _e792 = ((((((_e779 * mix(vec3<f32>(1f, 0.42f, 0.18f), vec3<f32>(1f, 0.97f, 0.92f), vec3(smoothstep(0f, 0.42f, _e667)))) * (_e741 * (1f - max(_e760, _e772)))) * 2.15f) + (((_e730 * _e725) * _e741) * 1.6f)) + (_e779 * vec3<f32>(0.0035f, 0.005f, 0.009f))) + ((_e779 * 0.1f) * _e790));
let _e795 = given.uOwn[2i];
phi_5337_ = _e792;
if (_e795 < 0f) {
let _e807 = c_7[1u];
phi_5337_ = (_e792 - (((((vec3<f32>(1f, 0.85f, 0.6f) * _e795) * 0.4f) * pow(clamp(dot(_e654, normalize((_e558 + vec3<f32>(0f, 0f, 1f)))), 0f, 1f), 60f)) * _e741) * (1f - smoothstep(0.1f, 0.35f, _e807))));
}
let _e813 = phi_5337_;
let _e814 = bpAny;
let _e826 = bpW;
let _e837 = ((_e826 - vec2<f32>((0.95f + (0.1f * sin((_e533 * 0.2f)))), (0.25f + (0.2f * sin((_e533 * 0.13f)))))) * vec2<f32>(8.333334f, 14.285714f));
let _e839 = given.uKeys;
let _e846 = bpTex[1u];
phi_5343_ = mix(_e646, ((_e813 + (((mix(vec3<f32>(0.4f, 0.5f, 0.65f), _e628, vec3(_e814)) * pow((1f - _e594), 4f)) * (0.25f + (0.3f * _e623))) * smoothstep(-0.1f, 0.5f, _e667))) + (((((vec3<f32>(0.5f, 0.6f, 1f) * _e839) * 0.5f) * exp(-(dot(_e837, _e837)))) * _e846) * (1f - smoothstep(0f, 0.35f, _e667)))), vec3((1f - smoothstep((1f - _e517), _e648, _e518))));
}
let _e855 = phi_5343_;
let _e859 = (_e525 * vec3<f32>(_e512.x, _e512.y, 0f));
ro_1 = _e859;
let _e860 = (_e525 * vec3<f32>(0f, 0f, 1f));
rd_1 = _e860;
let _e862 = ro_1[1u];
let _e865 = rd_1[1u];
let _e866 = (-(_e862) / _e865);
let _e867 = (_e518 > 1f);
phi_5346_ = _e855;
if (_e867 || (_e866 > _e594)) {
let _e871 = (_e859 + (_e860 * _e866));
let _e873 = length(_e871.xz);
let _e874 = rd_1[1u];
param_199 = _e873;
param_200 = min((_e517 / abs(_e874)), 0.3f);
let _e878 = bpRing_f((&param_199), (&param_200));
let _e879 = sunP;
let _e880 = dot(_e871, _e879);
if (_e880 < 0f) {
phi_5341_ = (1f - smoothstep(0.98f, 1.02f, length((_e871 - (_e879 * _e880)))));
} else {
phi_5341_ = 0f;
}
let _e888 = phi_5341_;
let _e891 = bpAny;
let _e894 = given.uHits;
let _e913 = given.uKind[1i];
let _e916 = bpAny;
param_201 = -(_e521);
let _e922 = bpUp_f((&param_201));
phi_5346_ = mix(_e855, (((vec3<f32>(0.62f, 0.53f, 0.43f) * ((0.62f + (1.5f * _e600)) + (((0.9f * _e891) * _e894) * exp(-(pow((abs(((_e873 - 1.3f) - (1.1f * (1f - _e894)))) * 3f), 2f)))))) * (1f - (0.98f * _e888))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e913 * 1.1f)), vec3(_e916))), vec3(((_e878 * 0.92f) * (1f - _e922))));
}
let _e928 = phi_5346_;
let _e931 = given.uOwn[7i];
phi_5345_ = _e928;
if (_e931 < 0f) {
phi_5347_ = _e928;
phi_5344_ = 0i;
loop {
let _e934 = phi_5347_;
let _e936 = phi_5344_;
local_8 = _e934;
if (_e936 < 5i) {
let _e938 = f32(_e936);
let _e944 = (((_e533 * (0.012f - (0.0015f * _e938))) + (_e938 * 1.35f)) - 1.1f);
let _e946 = (1.14f + (0.2f * _e938));
let _e952 = (vec3<f32>((sin(_e944) * _e946), 0.02f, (cos(_e944) * _e946)) * _e525);
at_2 = _e952;
param_202 = (_e938 + 2.3f);
let _e954 = hash11_f((&param_202));
let _e956 = (0.05f + (0.045f * _e954));
param_203 = ((_e512 - _e952.xy) / vec2(_e956));
param_204 = (_e517 / _e956);
param_205 = _e938;
let _e962 = bpMoon_f((&param_203), (&param_204), (&param_205));
m_1 = _e962;
let _e965 = m_1[3u];
let _e969 = at_2[2u];
local_7 = mix(_e934, _e962.xyz, vec3(((_e965 * -(_e931)) * select(0f, 1f, ((_e969 > 0f) || _e867)))));
continue;
} else {
break;
}
continuing {
let _e1025 = local_7;
phi_5347_ = _e1025;
phi_5344_ = (_e936 + 1i);
}
}
let _e1029 = local_8;
phi_5345_ = _e1029;
}
let _e978 = phi_5345_;
let _e981 = ((_e512 - _e618.xy) * vec2<f32>(23.809525f, 23.809525f));
let _e982 = length(_e981);
phi_5348_ = _e978;
if (_e982 < 1.2f) {
param_206 = ((_e981 * 2.5f) + vec2<f32>(3f, 3f));
let _e993 = noise_f((&param_206));
phi_5348_ = mix(_e978, ((vec3<f32>(0.8f, 0.77f, 0.72f) * (0.6f + (0.5f * _e993))) * (0.02f + (1.3f * clamp(dot(vec3<f32>(_e981.x, _e981.y, sqrt(max((1f - (_e982 * _e982)), 0f))), _e558), 0f, 1f)))), vec3((_e604 * (1f - smoothstep((1f - (47.61905f / _e516)), 1f, _e982)))));
}
let _e1011 = phi_5348_;
return _e1011;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec3<f32>;
var phi_5379_: vec3<f32>;
let _e460 = given.uOwn[1i];
bpMany = exp2((_e460 * select(1.3f, 1f, (_e460 > 0f))));
let _e467 = given.uOwn[0i];
let _e473 = given.uOwn[2i];
let _e478 = given.uOwn[3i];
let _e483 = given.uOwn[4i];
let _e488 = given.uOwn[5i];
let _e493 = given.uOwn[6i];
let _e498 = given.uOwn[7i];
bpAny = min(1f, (2f * (((((((abs(_e467) + abs(_e460)) + abs(_e473)) + abs(_e478)) + abs(_e483)) + abs(_e488)) + abs(_e493)) + abs(_e498))));
let _e504 = given.uVar;
if (_e504 < 0.5f) {
let _e506 = (*p_9);
param_207 = _e506;
let _e507 = bpStorm_f((&param_207));
phi_5379_ = _e507;
} else {
let _e508 = (*p_9);
param_208 = _e508;
let _e509 = bpRim_f((&param_208));
phi_5379_ = _e509;
}
let _e511 = phi_5379_;
param_209 = _e511;
let _e512 = screenOf_f((&param_209));
return _e512;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_210: f32;
var phi_5380_: f32;
let _e458 = given.uStand[0u];
param_210 = _e458;
let _e459 = rot_f((&param_210));
let _e460 = (*p_10);
(*p_10) = (_e459 * _e460);
let _e464 = given.uBend[0u];
if (_e464 > 1.5f) {
let _e466 = (6.2831855f / _e464);
let _e467 = (*p_10);
let _e468 = length(_e467);
if (_e468 > 0.00001f) {
let _e471 = (*p_10)[1u];
let _e473 = (*p_10)[0u];
phi_5380_ = atan2(_e471, _e473);
} else {
phi_5380_ = 0f;
}
let _e476 = phi_5380_;
let _e483 = abs(((_e476 - (floor((_e476 / _e466)) * _e466)) - (3.1415927f / _e464)));
(*p_10) = (vec2<f32>(cos(_e483), sin(_e483)) * _e468);
}
let _e490 = given.uBend[1u];
let _e492 = (*p_10);
let _e493 = (*p_10);
let _e498 = (*p_10);
(*p_10) = (_e498 * max(0.2f, (1f + ((0.55f * _e490) * dot(_e492, _e493)))));
let _e502 = given.uBend[2u];
let _e505 = (*p_10)[1u];
let _e508 = given.uTime;
let _e512 = (*p_10)[1u];
let _e520 = (*p_10)[0u];
let _e525 = (*p_10)[0u];
let _e534 = (*p_10);
(*p_10) = (_e534 + (vec2<f32>((sin(((_e505 * 9f) + (_e508 * 0.53f))) + (0.6f * sin(((_e512 * 21f) - (_e508 * 0.71f))))), (sin(((_e520 * 8f) - (_e508 * 0.47f))) + (0.6f * sin(((_e525 * 19f) + (_e508 * 0.67f)))))) * (0.02f * _e502)));
let _e536 = (*p_10);
let _e539 = given.uStand[3u];
let _e543 = given.uStand;
return ((_e536 / vec2(_e539)) + _e543.yz);
}
fn main_1() {
var param_211: vec2<f32>;
var param_212: vec2<f32>;
var param_213: vec3<f32>;
var param_214: vec2<f32>;
var param_215: vec3<f32>;
var param_216: f32;
var param_217: vec3<f32>;
var param_218: vec2<f32>;
var phi_5308_: vec2<f32>;
var phi_5309_: vec3<f32>;
let _e463 = gl_FragCoord_1[0u];
let _e466 = given.uRes[1u];
let _e468 = gl_FragCoord_1[1u];
let _e470 = gl_FragCoord_1;
let _e475 = vec4<f32>(_e463, (_e466 - _e468), _e470.z, _e470.w).xy;
let _e477 = given.uRes;
let _e481 = ((_e475 - (_e477 * 0.5f)) / vec2(_e466));
let _e483 = given.uSize;
let _e486 = (_e481 / vec2((0.5f + _e483)));
let _e488 = given.uWorld;
let _e489 = (_e488 > 0.5f);
phi_5308_ = _e486;
if _e489 {
param_211 = _e486;
let _e490 = worldStand_f((&param_211));
phi_5308_ = _e490;
}
let _e492 = phi_5308_;
param_212 = _e492;
let _e493 = render_f((&param_212));
let _e494 = max(_e493, vec3<f32>(0f, 0f, 0f));
phi_5309_ = _e494;
if _e489 {
param_213 = _e494;
param_214 = _e481;
let _e495 = worldColour_f((&param_213), (&param_214));
phi_5309_ = _e495;
}
let _e497 = phi_5309_;
param_215 = _e497;
let _e499 = given.uHue;
param_216 = _e499;
let _e500 = hueShift_f((&param_215), (&param_216));
param_217 = _e500;
let _e501 = grade_f((&param_217));
let _e503 = given.uTime;
param_218 = (_e475 + vec2((fract(_e503) * 91.7f)));
let _e508 = hash21_f((&param_218));
let _e513 = clamp((_e501 + vec3(((_e508 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e513.x, _e513.y, _e513.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
