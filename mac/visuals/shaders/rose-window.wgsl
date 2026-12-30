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
var<private> rwNp: f32;
var<private> rwSa: f32;
var<private> rwBlue: vec3<f32>;
var<private> rwRuby: vec3<f32>;
var<private> rwHorn: vec3<f32>;
var<private> rwGold: vec3<f32>;
var<private> rwCool: vec3<f32>;
var<private> rwOut: f32;
var<private> twHalf: f32;
var<private> twRo: f32;
var<private> rwFine: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> rwKindAt: array<f32, 5>;
var<private> rwPot: array<vec3<f32>, 5>;
var<private> rwGain: f32;
var<private> rwFall: f32;
var<private> rwHang: f32;
var<private> rwLead: f32;
var<private> rwSite: vec2<f32>;
var<private> rwId: f32;
var<private> rwTint: vec3<f32>;
var<private> rwWd: f32;
var<private> twI: f32;
var<private> twLv: f32;
var<private> twOwn: vec3<f32>;
var<private> twL: vec2<f32>;
var<private> twOdd: f32;
var<private> twLoz: f32;
var<private> twBar: f32;
var<private> twRound: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e449 = (*p);
(*p) = fract((_e449 * vec2<f32>(105.354f, 406.228f)));
let _e452 = (*p);
let _e453 = (*p);
let _e456 = (*p);
(*p) = (_e456 + vec2(dot(_e452, (_e453 + vec2<f32>(47.04f, 47.04f)))));
let _e460 = (*p)[0u];
let _e462 = (*p)[1u];
return fract((_e460 * _e462));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e449 = (*c);
let _e457 = (*c)[2u];
let _e461 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e449.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e461)) * _e457);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e451 = (*c_1);
let _e456 = (*c_1);
let _e462 = (*c_1)[2u];
let _e464 = (*c_1)[1u];
let _e467 = mix(vec4<f32>(_e451.z, _e451.y, -1f, 0.6666667f), vec4<f32>(_e456.y, _e456.z, 0f, -0.33333334f), vec4(step(_e462, _e464)));
q = _e467;
let _e470 = (*c_1)[0u];
let _e475 = (*c_1)[0u];
let _e480 = q[0u];
let _e481 = (*c_1)[0u];
r = mix(vec4<f32>(_e467.x, _e467.y, _e467.w, _e470), vec4<f32>(_e475, _e467.y, _e467.z, _e467.x), vec4(step(_e480, _e481)));
let _e486 = r[0u];
let _e488 = r[3u];
let _e490 = r[1u];
let _e492 = (_e486 - min(_e488, _e490));
let _e494 = r[2u];
let _e495 = r[3u];
let _e496 = r[1u];
let _e503 = r[0u];
let _e506 = r[0u];
return vec3<f32>(abs((_e494 + ((_e495 - _e496) / ((6f * _e492) + 0.000001f)))), (_e492 / (_e503 + 0.000001f)), _e506);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5381_: bool;
let _e453 = given.uCalm;
let _e454 = (_e453 <= 0f);
phi_5381_ = _e454;
if _e454 {
let _e456 = given.uPull;
phi_5381_ = (_e456 <= 0f);
}
let _e459 = phi_5381_;
if _e459 {
let _e460 = (*c_2);
return _e460;
}
let _e461 = (*c_2);
param = _e461;
let _e462 = gradeToHsv_f((&param));
h = _e462;
let _e464 = given.uArcMid;
let _e466 = given.uArcWide;
let _e468 = h[0u];
let _e476 = h[1u];
let _e479 = h[2u];
param_1 = vec3<f32>(fract((_e464 + (_e466 * sin((6.2831855f * (_e468 - 0.32f)))))), (_e476 * 0.9f), _e479);
let _e481 = gradeToRgb_f((&param_1));
let _e482 = (*c_2);
let _e484 = given.uPull;
(*c_2) = mix(_e482, _e481, vec3(_e484));
let _e487 = (*c_2);
let _e489 = (*c_2);
(*c_2) = mix(_e489, vec3(dot(_e487, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e453));
let _e493 = min(_e453, 0.5f);
let _e494 = (*c_2);
return ((_e494 * (1f - (0.2f * _e493))) + vec3((0.024f * _e493)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e450 = (*turn);
let _e451 = (_e450 * 6.2831855f);
let _e452 = cos(_e451);
let _e453 = (*c_3);
let _e455 = (*c_3);
let _e460 = (*c_3);
return (((_e453 * _e452) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e455) * sin(_e451))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e460)) * (1f - _e452)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e449 = (*c_4);
return dot(_e449, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5782_: f32;
var phi_5783_: vec3<f32>;
var phi_5784_: f32;
let _e453 = (*c_5);
let _e457 = given.uTouch[0u];
(*c_5) = (min(_e453, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e457)));
let _e461 = (*c_5);
let _e464 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e461, vec3((1f + (select(1.1f, 0.7f, (_e464 < 0f)) * _e464)))), vec3<f32>(0f, 0f, 0f));
let _e472 = (*c_5);
param_2 = _e472;
let _e473 = worldLight_f((&param_2));
let _e476 = given.uTouch[3u];
phi_5782_ = _e473;
if (_e476 > 0f) {
let _e478 = (*c_5);
(*c_5) = max((_e478 + vec3((_e476 * (1f - (2f * min(_e473, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e486 = (*c_5);
param_3 = _e486;
let _e487 = worldLight_f((&param_3));
phi_5782_ = _e487;
}
let _e489 = phi_5782_;
let _e491 = given.uToned;
if (_e491 > 0f) {
let _e493 = clamp(_e489, 0f, 1f);
if (_e493 < 0.5f) {
let _e497 = given.uTones[0i];
let _e500 = given.uTones[1i];
phi_5783_ = mix(_e497, _e500, vec3(smoothstep(0f, 0.5f, _e493)));
} else {
let _e506 = given.uTones[1i];
let _e509 = given.uTones[2i];
phi_5783_ = mix(_e506, _e509, vec3(smoothstep(0.5f, 1f, _e493)));
}
let _e514 = phi_5783_;
let _e515 = (*c_5);
(*c_5) = mix(_e515, _e514, vec3(_e491));
}
let _e518 = (*c_5);
param_4 = _e518;
let _e519 = worldLight_f((&param_4));
let _e521 = (*c_5);
let _e524 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e519), _e521, vec3((1f + (select(1.2f, 1f, (_e524 < 0f)) * _e524)))), vec3<f32>(0f, 0f, 0f));
let _e534 = given.uMist[3u];
if (_e534 > 0f) {
let _e537 = (*p_1)[1u];
let _e539 = clamp((0.5f + _e537), 0f, 1f);
let _e541 = given.uMistFrom;
if (_e541 < 0f) {
phi_5784_ = mix(1f, (1f - _e539), -(_e541));
} else {
phi_5784_ = mix(1f, _e539, _e541);
}
let _e548 = phi_5784_;
let _e549 = (*c_5);
let _e551 = given.uMist;
(*c_5) = mix(_e549, _e551.xyz, vec3(clamp((_e534 * mix(1f, (1.4f * _e548), abs(_e541))), 0f, 1f)));
}
let _e560 = (*c_5);
let _e562 = given.uEdge;
let _e563 = (*p_1);
return (_e560 * (1f - (_e562 * smoothstep(0.3f, 1.05f, length((_e563 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e449 = (*light);
(*light) = max(_e449, vec3<f32>(0f, 0f, 0f));
let _e451 = (*light);
let _e452 = (*light);
let _e456 = (*light);
(*light) = ((_e451 * (vec3<f32>(1f, 1f, 1f) + (_e452 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e456));
let _e459 = (*light);
return pow(_e459, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn twCue_f(x: ptr<function, f32>) -> f32 {
let _e449 = (*x);
let _e450 = (_e449 + 0.5f);
let _e451 = (_e450 * 2.2f);
let _e453 = given.uCue;
return ((3.6f * _e453) * exp(((((_e450 * -2.2f) * _e451) * _e451) * _e451)));
}
fn rwLoud_f(k: ptr<function, i32>, hit: ptr<function, bool>, far: ptr<function, f32>) -> f32 {
var phi_5591_: f32;
let _e451 = (*hit);
if _e451 {
let _e453 = given.uHits;
let _e454 = (*far);
let _e456 = (*far);
let _e465 = given.uOwn[4i];
let _e471 = given.uOwn[0i];
phi_5591_ = ((_e453 * ((1.5f * exp(((-(_e454) * _e456) * 14f))) + 0.5f)) * ((1f + (1.5f * max(_e465, 0f))) + (1.5f * max(-(_e471), 0f))));
} else {
let _e477 = (*k);
let _e479 = rwKindAt[_e477];
phi_5591_ = _e479;
}
let _e481 = phi_5591_;
return _e481;
}
fn twLoud_f(k_1: ptr<function, i32>, y: ptr<function, f32>) -> f32 {
var param_5: i32;
var param_6: bool;
var param_7: f32;
let _e453 = (*k_1);
let _e455 = (*y);
let _e459 = given.uHits;
let _e461 = (*k_1);
param_5 = _e461;
param_6 = (_e453 == 4i);
param_7 = ((0.4f * (_e455 - 0.5f)) - _e459);
let _e462 = rwLoud_f((&param_5), (&param_6), (&param_7));
return _e462;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_8: vec2<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
let _e454 = (*p_2);
let _e455 = floor(_e454);
let _e456 = (*p_2);
let _e457 = fract(_e456);
f = ((_e457 * _e457) * (vec2<f32>(3f, 3f) - (_e457 * 2f)));
param_8 = _e455;
let _e462 = hash21_f((&param_8));
param_9 = (_e455 + vec2<f32>(1f, 0f));
let _e464 = hash21_f((&param_9));
let _e466 = f[0u];
param_10 = (_e455 + vec2<f32>(0f, 1f));
let _e469 = hash21_f((&param_10));
param_11 = (_e455 + vec2<f32>(1f, 1f));
let _e471 = hash21_f((&param_11));
let _e472 = f[0u];
let _e475 = f[1u];
return mix(mix(_e462, _e464, _e466), mix(_e469, _e471, _e472), _e475);
}
fn rwDay_f(p_3: ptr<function, vec2<f32>>, sun: ptr<function, vec2<f32>>, tight: ptr<function, f32>) -> f32 {
var param_12: vec2<f32>;
let _e452 = (*p_3);
let _e453 = (*sun);
(*sun) = (_e452 - _e453);
let _e455 = (*p_3);
let _e458 = given.uTime;
param_12 = ((_e455 * 1.2f) + vec2<f32>((_e458 * 0.013f), 3f));
let _e462 = noise_f((&param_12));
let _e466 = (*p_3)[1u];
let _e470 = given.uLevel;
let _e473 = (*sun);
let _e474 = (*sun);
let _e477 = (*tight);
return (((0.38f + (0.38f * _e462)) + (0.1f * _e466)) + ((0.6f + (1.2f * _e470)) * exp((-(dot(_e473, _e474)) * _e477))));
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e449 = (*x_1);
let _e451 = (clamp(_e449, 0f, 1f) * 15f);
let _e453 = i32(floor(_e451));
let _e456 = given.uBands[_e453];
let _e461 = given.uBands[min((_e453 + 1i), 15i)];
return mix(_e456, _e461, fract(_e451));
}
fn rwLit_f(lv: ptr<function, f32>, bandAt: ptr<function, f32>, own: ptr<function, f32>, eye: ptr<function, f32>) -> f32 {
var param_13: f32;
let _e455 = given.uOwn[4i];
let _e459 = rwGain;
let _e460 = (*lv);
let _e462 = rwId;
let _e466 = (*bandAt);
param_13 = _e466;
let _e467 = band_f((&param_13));
let _e469 = rwId;
let _e475 = (*own);
let _e476 = rwId;
let _e485 = given.uKeys;
let _e487 = given.uMic;
let _e490 = (*eye);
return (((0.55f + (0.9f * max(_e455, 0f))) + (_e459 * ((((1.5f * _e460) * (0.45f + (0.8f * _e462))) + ((0.9f * _e467) * (0.3f + fract((_e469 * 3f))))) + (_e475 * (0.4f + fract((_e476 * 5.3f))))))) + ((1.6f * (_e485 + _e487)) * step(_e490, 0.5f)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_496_: bool;
var phi_503_: bool;
var phi_510_: bool;
let _e450 = (*uv)[0u];
let _e451 = (_e450 < 0f);
phi_496_ = _e451;
if !(_e451) {
let _e453 = (*uv)[0u];
phi_496_ = (_e453 > 1f);
}
let _e456 = phi_496_;
phi_503_ = _e456;
if !(_e456) {
let _e459 = (*uv)[1u];
phi_503_ = (_e459 < 0f);
}
let _e462 = phi_503_;
phi_510_ = _e462;
if !(_e462) {
let _e465 = (*uv)[1u];
phi_510_ = (_e465 > 1f);
}
let _e468 = phi_510_;
if _e468 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e469 = (*uv);
let _e470 = textureSample(uMapT, uMapS, _e469);
return _e470;
}
fn twLit_f(p_4: ptr<function, vec2<f32>>, eye_1: ptr<function, f32>) -> vec3<f32> {
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
let _e460 = (*p_4)[1u];
let _e465 = twI;
param_14 = vec2<f32>(clamp((0.02f + (0.4f * (_e460 - 0.5f))), 0f, 1f), (0.1f + (0.2f * _e465)));
let _e469 = piece_f((&param_14));
let _e471 = (*p_4)[1u];
let _e474 = twLv;
param_15 = _e474;
param_16 = ((_e471 - 0.5f) * 0.41666666f);
param_17 = _e469.w;
let _e475 = (*eye_1);
param_18 = _e475;
let _e476 = rwLit_f((&param_15), (&param_16), (&param_17), (&param_18));
let _e478 = (*p_4)[0u];
param_19 = _e478;
let _e479 = twCue_f((&param_19));
let _e482 = (*p_4);
param_20 = _e482;
param_21 = vec2<f32>(-0.35f, 1.9f);
param_22 = 1.1f;
let _e483 = rwDay_f((&param_20), (&param_21), (&param_22));
return (vec3((_e476 + _e479)) * _e483);
}
fn rwStep_f(a: ptr<function, f32>, b: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
let _e451 = (*x_2);
let _e452 = (*a);
let _e454 = (*b);
let _e455 = (*a);
(*x_2) = clamp(((_e451 - _e452) / (_e454 - _e455)), 0f, 1f);
let _e459 = (*x_2);
let _e460 = (*x_2);
let _e462 = (*x_2);
return ((_e459 * _e460) * (3f - (2f * _e462)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e449 = (*a_1);
let _e450 = cos(_e449);
let _e451 = (*a_1);
let _e452 = sin(_e451);
return mat2x2<f32>(vec2<f32>(_e450, -(_e452)), vec2<f32>(_e452, _e450));
}
fn rwLeaves_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_23: f32;
var param_24: vec2<f32>;
var l: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_5579_: f32;
var phi_5578_: i32;
var local: f32;
var local_1: f32;
phi_5579_ = 1f;
phi_5578_ = 0i;
loop {
let _e461 = phi_5579_;
let _e463 = phi_5578_;
local = _e461;
if (_e463 < 2i) {
let _e465 = f32(_e463);
param_23 = (0.5f + _e465);
let _e467 = rot_f((&param_23));
let _e468 = (*p_5);
let _e470 = given.uTime;
let _e472 = (*p_5);
let _e487 = (((_e467 * (_e468 + (sin((((vec2<f32>(0.31f, 0.23f) * _e470) + (_e472.yx * 2f)) + vec2(_e465))) * 0.015f))) * (6f - (2.2f * _e465))) + vec2((_e465 * 9f)));
let _e488 = floor(_e487);
param_24 = (_e488 + vec2<f32>(50f, 50f));
let _e490 = hash21_f((&param_24));
param_25 = (_e490 * 40f);
let _e492 = rot_f((&param_25));
l = (_e492 * ((_e487 - _e488) - vec2<f32>(0.5f, 0.5f)));
let _e497 = l[1u];
let _e498 = l[1u];
let _e502 = l[0u];
l[0u] = (_e502 + ((_e497 * _e498) * 0.5f));
let _e506 = l[1u];
let _e513 = l[0u];
let _e514 = l[0u];
let _e518 = l[0u];
param_26 = 0.3f;
param_27 = -0.3f;
param_28 = ((((abs(_e506) / (0.2f + (0.1f * fract((_e490 * 7f))))) + ((_e513 * _e514) * 5.5f)) + (_e518 * 0.5f)) - 1f);
let _e522 = rwStep_f((&param_26), (&param_27), (&param_28));
local_1 = (_e461 * (1f - ((0.85f * step(_e490, 0.7f)) * _e522)));
continue;
} else {
break;
}
continuing {
let _e540 = local_1;
phi_5579_ = _e540;
phi_5578_ = (_e463 + 1i);
}
}
let _e527 = (*p_5);
param_29 = ((_e527 * 2.1f) + vec2<f32>(5f, 5f));
let _e530 = noise_f((&param_29));
param_30 = 0.8f;
param_31 = 0.4f;
param_32 = _e530;
let _e531 = rwStep_f((&param_30), (&param_31), (&param_32));
let _e534 = local;
let _e536 = rwHang;
return mix(1f, (_e534 * mix(0.4f, 1f, _e531)), _e536);
}
fn twOf_f(x_3: ptr<function, f32>) -> f32 {
let _e449 = (*x_3);
return clamp(floor(((_e449 * 2f) + 2.5f)), 0f, 4f);
}
fn twPlace_f(p_6: ptr<function, vec2<f32>>) {
var param_33: f32;
var param_34: i32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var phi_5743_: f32;
let _e456 = (*p_6)[0u];
param_33 = _e456;
let _e457 = twOf_f((&param_33));
twI = _e457;
let _e458 = twI;
let _e459 = i32(_e458);
param_34 = _e459;
let _e461 = (*p_6)[1u];
param_35 = _e461;
let _e462 = twLoud_f((&param_34), (&param_35));
twLv = _e462;
let _e464 = rwPot[_e459];
twOwn = _e464;
let _e465 = (*p_6)[1u];
let _e467 = ((_e465 - 0.5f) * 3.2258065f);
let _e468 = floor(_e467);
let _e470 = (_e467 - (_e468 + 0.5f));
let _e471 = (*p_6)[0u];
let _e472 = twI;
twL = vec2<f32>((_e471 - ((_e472 - 2f) * 0.5f)), (_e470 * 0.31f));
let _e478 = twI;
let _e479 = (_e478 + _e468);
twOdd = (_e479 - (floor((_e479 / 2f)) * 2f));
let _e485 = twL[0u];
let _e490 = twL[1u];
twLoz = (((1f - (abs(_e485) * 8.695652f)) - (abs(_e490) * 6.6666665f)) * 0.09f);
twBar = ((0.5f - abs(_e470)) * 0.31f);
let _e498 = rwRuby;
let _e499 = twOwn;
if ((_e468 - (floor((_e468 / 4f)) * 4f)) < 2f) {
phi_5743_ = 1f;
} else {
param_36 = 0.1f;
param_37 = 0.8f;
let _e505 = twLv;
param_38 = _e505;
let _e506 = rwStep_f((&param_36), (&param_37), (&param_38));
phi_5743_ = (0.8f * _e506);
}
let _e509 = phi_5743_;
twRound = mix(_e498, _e499, vec3(_e509));
return;
}
fn twSpring_f(i: ptr<function, f32>) -> f32 {
let _e449 = (*i);
let _e457 = given.uOwn[1i];
let _e458 = (_e457 < 0f);
let _e462 = twHalf;
return (((2.3f + (0.17f * (2f - abs((_e449 - 2f))))) + (select(0.1f, 0.75f, _e458) * _e457)) - ((1.75f * (_e462 - 0.165f)) * select(0f, 1f, _e458)));
}
fn twOpen_f(p_7: ptr<function, vec2<f32>>, i_1: ptr<function, f32>) -> f32 {
var param_39: f32;
var param_40: f32;
var phi_5736_: f32;
var phi_5737_: f32;
var phi_5739_: f32;
var phi_5740_: f32;
var phi_5742_: f32;
let _e453 = (*p_7)[0u];
let _e454 = (*i_1);
let _e458 = abs((_e453 - ((_e454 - 2f) * 0.5f)));
let _e460 = (*p_7)[1u];
let _e461 = (*i_1);
param_39 = _e461;
let _e462 = twSpring_f((&param_39));
let _e463 = (_e460 - _e462);
if (_e463 > 0f) {
let _e465 = twHalf;
let _e469 = twHalf;
phi_5736_ = (length(vec2<f32>((_e458 + _e465), _e463)) - (2f * _e469));
} else {
let _e472 = twHalf;
phi_5736_ = (_e458 - _e472);
}
let _e475 = phi_5736_;
let _e476 = (*p_7)[1u];
let _e478 = max(_e475, (0.5f - _e476));
let _e481 = given.uOwn[6i];
phi_5739_ = _e478;
if (_e481 != 0f) {
if (_e481 > 0f) {
phi_5737_ = 0.04f;
} else {
let _e484 = twHalf;
phi_5737_ = (0.45f * _e484);
}
let _e487 = phi_5737_;
phi_5739_ = (_e478 - (_e481 * _e487));
}
let _e491 = phi_5739_;
let _e494 = given.uOwn[7i];
phi_5742_ = _e491;
if (_e494 != 0f) {
let _e496 = (*p_7)[1u];
let _e501 = ((fract(((_e496 - 0.5f) * 3.2258065f)) - 0.5f) * 0.31f);
let _e502 = twHalf;
if (_e494 > 0f) {
phi_5740_ = (length(vec2<f32>(_e458, _e501)) - (min((_e502 * 0.86f), 0.142f) * (1f + (0.3f * min(_e481, 0f)))));
} else {
let _e514 = twHalf;
phi_5740_ = (((((_e458 * 0.145f) / _e514) + abs(_e501)) - 0.145f) * 0.75f);
}
let _e521 = phi_5740_;
let _e522 = (*p_7)[1u];
let _e524 = (*i_1);
param_40 = _e524;
let _e525 = twSpring_f((&param_40));
let _e526 = twHalf;
phi_5742_ = mix(_e491, max(_e521, max(_e491, ((_e522 - 0.5f) - (0.31f * floor((((_e525 + (0.5f * _e526)) - 0.5f) * 3.2258065f)))))), abs(_e494));
}
let _e539 = phi_5742_;
return _e539;
}
fn twThrown_f(p_8: ptr<function, vec2<f32>>, b_1: ptr<function, f32>) -> vec3<f32> {
var param_41: f32;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: f32;
var phi_5752_: vec3<f32>;
var phi_5755_: f32;
var phi_5753_: vec3<f32>;
let _e481 = (*b_1);
let _e484 = (*p_8)[0u];
param_41 = _e484;
let _e485 = twOf_f((&param_41));
let _e486 = (*p_8);
param_42 = _e486;
param_43 = _e485;
let _e487 = twOpen_f((&param_42), (&param_43));
let _e488 = (*b_1);
param_44 = _e488;
param_45 = -(_e481);
param_46 = _e487;
let _e489 = rwStep_f((&param_44), (&param_45), (&param_46));
if (_e489 <= 0f) {
return vec3<f32>(0f, 0f, 0f);
}
let _e491 = (*p_8);
param_47 = _e491;
twPlace_f((&param_47));
let _e492 = (*p_8);
param_48 = (_e492 * 13f);
let _e494 = noise_f((&param_48));
let _e495 = (*p_8);
param_49 = (_e495 * 29f);
let _e497 = noise_f((&param_49));
let _e498 = rwHorn;
let _e500 = rwBlue;
let _e505 = twOwn;
let _e507 = twLv;
let _e511 = mix(mix((_e498 * vec3<f32>(0.3f, 0.36f, 0.34f)), _e500, vec3((0.2f + (0.5f * _e497)))), (_e505 * 0.7f), vec3((0.15f + (0.5f * _e507))));
let _e512 = twOdd;
if (_e512 < 0.5f) {
let _e514 = twL;
let _e515 = length(_e514);
let _e516 = twRound;
let _e517 = twRo;
let _e518 = (*b_1);
let _e520 = twRo;
let _e521 = (*b_1);
param_50 = (_e517 + _e518);
param_51 = (_e520 - _e521);
param_52 = _e515;
let _e523 = rwStep_f((&param_50), (&param_51), (&param_52));
let _e526 = rwGold;
let _e527 = twRo;
let _e530 = (*b_1);
let _e532 = twRo;
let _e535 = (*b_1);
param_53 = ((_e527 * 0.33898303f) + _e530);
param_54 = ((_e532 * 0.33898303f) - _e535);
param_55 = _e515;
let _e537 = rwStep_f((&param_53), (&param_54), (&param_55));
let _e540 = twRo;
let _e542 = (*b_1);
let _e543 = ((_e515 - _e540) / _e542);
phi_5752_ = (mix(mix(_e511, _e516, vec3(_e523)), _e526, vec3(_e537)) * (1f - (0.45f * exp((-(_e543) * _e543)))));
} else {
let _e550 = rwBlue;
let _e551 = rwRuby;
param_56 = 0.35f;
param_57 = 0.75f;
param_58 = _e494;
let _e552 = rwStep_f((&param_56), (&param_57), (&param_58));
let _e555 = twOwn;
let _e556 = twLv;
let _e561 = (*b_1);
param_59 = -(_e561);
let _e563 = (*b_1);
param_60 = _e563;
let _e564 = twLoz;
param_61 = _e564;
let _e565 = rwStep_f((&param_59), (&param_60), (&param_61));
phi_5752_ = mix(_e511, mix(mix(_e550, _e551, vec3(_e552)), _e555, vec3((0.1f + (0.7f * _e556)))), vec3(_e565));
}
let _e569 = phi_5752_;
rwId = 0.5f;
let _e570 = rwHang;
phi_5755_ = _e489;
if (_e570 > 0f) {
let _e572 = (*p_8);
param_62 = _e572;
let _e573 = rwLeaves_f((&param_62));
phi_5755_ = (_e489 * _e573);
}
let _e576 = phi_5755_;
let _e577 = rwFall;
phi_5753_ = _e569;
if (_e577 > 0f) {
let _e579 = rwFall;
let _e583 = (*p_8);
param_63 = (_e583 * 4f);
let _e585 = noise_f((&param_63));
param_64 = 0f;
param_65 = 0.3f;
param_66 = (((_e579 * 1.1f) - (0.5f * _e494)) - (0.3f * _e585));
let _e588 = rwStep_f((&param_64), (&param_65), (&param_66));
phi_5753_ = mix(_e569, vec3<f32>(0.62f, 0.58f, 0.5f), vec3(_e588));
}
let _e592 = phi_5753_;
let _e597 = (*b_1);
param_67 = (0.008f + _e597);
param_68 = 0f;
let _e599 = twBar;
param_69 = _e599;
let _e600 = rwStep_f((&param_67), (&param_68), (&param_69));
let _e604 = (*p_8);
param_70 = _e604;
param_71 = 1f;
let _e605 = twLit_f((&param_70), (&param_71));
return ((((_e592 * _e576) * (0.6f + (0.8f * _e497))) * (1f - (0.5f * _e600))) * _e605);
}
fn rwStone_f(p_9: ptr<function, vec2<f32>>) -> f32 {
var param_72: vec2<f32>;
var param_73: vec2<f32>;
let _e451 = (*p_9);
param_72 = (_e451 * 9f);
let _e453 = noise_f((&param_72));
let _e456 = (*p_9);
param_73 = (_e456 * 47f);
let _e458 = noise_f((&param_73));
return ((0.72f + (0.35f * _e453)) + (0.22f * (_e458 - 0.5f)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e449 = (*n);
return fract((sin((_e449 * 127.1f)) * 43758.547f));
}
fn rwCourse_f(p_10: ptr<function, vec2<f32>>, sc: ptr<function, vec2<f32>>, wide: ptr<function, f32>) -> f32 {
var b_2: vec2<f32>;
var param_74: f32;
var f_1: vec2<f32>;
var param_75: vec2<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
let _e459 = (*p_10);
let _e460 = (*sc);
b_2 = ((_e459 * _e460) + vec2<f32>(0.2f, 0.2f));
let _e464 = b_2[1u];
let _e465 = floor(_e464);
param_74 = _e465;
let _e471 = hash11_f((&param_74));
let _e475 = b_2[0u];
b_2[0u] = (_e475 + ((0.5f * (_e465 - (floor((_e465 / 2f)) * 2f))) + (0.3f * _e471)));
let _e477 = b_2;
let _e478 = fract(_e477);
let _e481 = (*sc);
f_1 = (min(_e478, (vec2<f32>(1f, 1f) - _e478)) / _e481);
let _e485 = given.uOwn[4i];
let _e488 = (1f - (0.75f * max(_e485, 0f)));
let _e489 = (*p_10);
param_75 = _e489;
let _e490 = rwStone_f((&param_75));
let _e491 = b_2;
param_76 = (floor(_e491) + vec2<f32>(3f, 3f));
let _e494 = hash21_f((&param_76));
let _e500 = (*wide);
let _e505 = (*wide);
let _e508 = f_1[0u];
let _e510 = f_1[1u];
param_77 = (0.004f + _e505);
param_78 = 0.001f;
param_79 = min(_e508, _e510);
let _e512 = rwStep_f((&param_77), (&param_78), (&param_79));
return ((_e490 * (0.75f + (0.5f * mix(0.6f, _e494, _e488)))) * (1f - (((0.6f * _e488) * clamp((0.02f / (_e500 + 0.004f)), 0f, 1f)) * _e512)));
}
fn rwNear_f(i_2: ptr<function, i32>, lv_1: ptr<function, f32>) -> vec3<f32> {
let _e450 = rwBlue;
let _e452 = (*i_2);
let _e454 = rwPot[_e452];
let _e456 = rwGain;
let _e457 = (*lv_1);
return (mix((_e450 * 0.5f), _e454, vec3<f32>(0.45f, 0.45f, 0.45f)) * (0.3f + (_e456 * _e457)));
}
fn twGlow_f(x_4: ptr<function, f32>) -> vec3<f32> {
var param_80: i32;
var param_81: f32;
var param_82: i32;
var param_83: f32;
var param_84: i32;
var param_85: f32;
var param_86: i32;
var param_87: f32;
var param_88: f32;
let _e458 = (*x_4);
let _e461 = clamp(((_e458 * 2f) + 2f), 0f, 4f);
let _e463 = i32(min(_e461, 3f));
param_80 = _e463;
param_81 = 1.5f;
let _e464 = twLoud_f((&param_80), (&param_81));
param_82 = _e463;
param_83 = _e464;
let _e465 = rwNear_f((&param_82), (&param_83));
let _e466 = (_e463 + 1i);
param_84 = _e466;
param_85 = 1.5f;
let _e467 = twLoud_f((&param_84), (&param_85));
param_86 = _e466;
param_87 = _e467;
let _e468 = rwNear_f((&param_86), (&param_87));
let _e473 = (*x_4);
let _e476 = max((abs(_e473) - 1.1f), 0f);
let _e481 = (*x_4);
param_88 = _e481;
let _e482 = twCue_f((&param_88));
return ((mix(_e465, _e468, vec3((_e461 - f32(_e463)))) * exp((_e476 * -1.5f))) + vec3((0.06f * _e482)));
}
fn rwLeaded_f(g: ptr<function, vec3<f32>>, iron: ptr<function, f32>, px: ptr<function, f32>) -> vec3<f32> {
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var phi_5592_: f32;
let _e462 = given.uOwn[2i];
let _e466 = (0.0021f + (0.005f * max(-(_e462), 0f)));
let _e467 = (*px);
let _e470 = (*px);
param_89 = (_e466 + (_e467 * 0.8f));
param_90 = (_e466 - (_e470 * 0.8f));
let _e473 = rwLead;
param_91 = _e473;
let _e474 = rwStep_f((&param_89), (&param_90), (&param_91));
let _e475 = (*px);
let _e477 = (*px);
param_92 = (0.0045f + _e475);
param_93 = (0.0045f - _e477);
let _e479 = (*iron);
param_94 = _e479;
let _e480 = rwStep_f((&param_92), (&param_93), (&param_94));
let _e481 = max(_e474, _e480);
let _e482 = rwFall;
phi_5592_ = _e481;
if (_e482 > 0f) {
let _e484 = rwOut;
let _e485 = rwFall;
let _e486 = rwId;
param_95 = 0.2f;
param_96 = 0.5f;
param_97 = ((_e485 - (0.4f * _e486)) + 0.1f);
let _e490 = rwStep_f((&param_95), (&param_96), (&param_97));
phi_5592_ = (_e481 * (1f - (_e484 * _e490)));
}
let _e495 = phi_5592_;
let _e496 = (*g);
let _e497 = (*g);
return mix(_e496, ((_e497 * 0.07f) + vec3<f32>(0.002f, 0.002f, 0.002f)), vec3(_e495));
}
fn fbm_f(p_11: ptr<function, vec2<f32>>) -> f32 {
var param_98: vec2<f32>;
var param_99: f32;
var phi_5556_: f32;
var phi_5555_: f32;
var phi_5554_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
phi_5556_ = 0.5f;
phi_5555_ = 0f;
phi_5554_ = 0i;
loop {
let _e452 = phi_5556_;
let _e454 = phi_5555_;
let _e456 = phi_5554_;
local_2 = _e454;
if (_e456 < 5i) {
let _e458 = (*p_11);
param_98 = _e458;
let _e459 = noise_f((&param_98));
param_99 = 0.5f;
let _e462 = rot_f((&param_99));
let _e463 = (*p_11);
(*p_11) = (((_e462 * _e463) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_3 = (_e452 * 0.5f);
local_4 = (_e454 + (_e452 * _e459));
continue;
} else {
break;
}
continuing {
let _e473 = local_3;
phi_5556_ = _e473;
let _e476 = local_4;
phi_5555_ = _e476;
phi_5554_ = (_e456 + 1i);
}
}
let _e470 = local_2;
return _e470;
}
fn rwGone_f(g_1: ptr<function, vec3<f32>>, p_12: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
let _e459 = rwHang;
if (_e459 > 0f) {
let _e461 = (*p_12);
param_100 = _e461;
let _e462 = rwLeaves_f((&param_100));
let _e466 = (*g_1);
(*g_1) = (_e466 * mix((vec3<f32>(0.21f, 0.36f, 0.15f) * _e462), vec3<f32>(1f, 1f, 1f), vec3(_e462)));
}
let _e468 = rwFall;
if (_e468 <= 0f) {
let _e470 = (*g_1);
return _e470;
}
let _e472 = rwPot[0i];
let _e475 = (*p_12)[1u];
let _e477 = (*p_12);
let _e480 = given.uTime;
param_101 = ((_e477 * vec2<f32>(1.5f, 2.6f)) + vec2<f32>((_e480 * 0.012f), 0f));
let _e484 = fbm_f((&param_101));
param_102 = 0.36f;
param_103 = 0.62f;
param_104 = ((0.15f * _e475) + _e484);
let _e486 = rwStep_f((&param_102), (&param_103), (&param_104));
let _e489 = rwFall;
let _e491 = (*p_12);
param_105 = (_e491 * 4f);
let _e493 = noise_f((&param_105));
let _e496 = rwId;
param_106 = 0f;
param_107 = 0.06f;
param_108 = ((((_e489 * 0.95f) - (0.35f * _e493)) - (0.6f * fract((_e496 * 17.3f)))) + 0.1f);
let _e502 = rwStep_f((&param_106), (&param_107), (&param_108));
rwOut = _e502;
let _e503 = (*g_1);
let _e506 = given.uLevel;
let _e510 = rwOut;
return mix(_e503, ((mix(mix(vec3<f32>(0.16f, 0.3f, 0.46f), _e472, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3<f32>(1f, 0.95f, 0.88f), vec3(_e486)) * 0.7f) * (0.8f + (0.6f * _e506))), vec3(_e510));
}
fn rwPotMetal_f(p_13: ptr<function, vec2<f32>>, px_1: ptr<function, f32>) -> vec3<f32> {
var param_109: f32;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
let _e460 = rwId;
param_109 = (_e460 * 40f);
let _e462 = rot_f((&param_109));
let _e463 = (*p_13);
let _e464 = (_e462 * _e463);
let _e466 = rwId;
param_110 = ((_e464 * vec2<f32>(130f, 17f)) + vec2((_e466 * 50f)));
let _e470 = noise_f((&param_110));
let _e472 = rwId;
param_111 = ((_e464 * vec2<f32>(34f, 26f)) + vec2((_e472 * 20f)));
let _e476 = noise_f((&param_111));
let _e477 = (_e464 * vec2<f32>(85f, 60f));
let _e479 = rwId;
param_112 = (floor(_e477) + vec2(_e479));
let _e482 = hash21_f((&param_112));
let _e483 = rwId;
let _e485 = fract((_e483 * 13.7f));
param_113 = 0.3f;
param_114 = 0.12f;
param_115 = length(((fract(_e477) - vec2<f32>(0.35f, 0.35f)) - (vec2<f32>(_e482, fract((_e482 * 37f))) * 0.3f)));
let _e494 = rwStep_f((&param_113), (&param_114), (&param_115));
let _e497 = (*px_1);
let _e502 = rwTint;
let _e508 = rwId;
let _e519 = ((pow((_e502 + vec3<f32>(0.004f, 0.004f, 0.004f)), vec3((((1.4f - (0.7f * _e476)) - (0.5f * _e470)) + (0.5f * _e508)))) * (0.4f + ((1.25f * _e485) * _e485))) * (1f + (0.5f * ((_e494 * step(0.8f, _e482)) * clamp((1.6f - (_e497 * 400f)), 0f, 1f)))));
let _e521 = rwId;
let _e527 = rwLead;
param_116 = 0f;
param_117 = 0.012f;
param_118 = (_e527 + (0.004f * (_e476 - 0.5f)));
let _e531 = rwStep_f((&param_116), (&param_117), (&param_118));
return (mix(_e519, _e519.yxz, vec3((0.16f * fract((_e521 * 31f))))) * mix(0.3f, 1f, _e531));
}
fn rwTurned_f(lv_2: ptr<function, f32>) -> f32 {
var param_119: f32;
var param_120: f32;
var param_121: f32;
let _e452 = (*lv_2);
let _e453 = rwId;
param_119 = 0f;
param_120 = 0.2f;
param_121 = (_e452 - _e453);
let _e455 = rwStep_f((&param_119), (&param_120), (&param_121));
return (0.9f * _e455);
}
fn hash22_f(p_14: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_122: vec2<f32>;
var param_123: vec2<f32>;
let _e451 = (*p_14);
param_122 = _e451;
let _e452 = hash21_f((&param_122));
let _e453 = (*p_14);
param_123 = ((_e453 + vec2(_e452)) + vec2<f32>(17.3f, 17.3f));
let _e457 = hash21_f((&param_123));
return vec2<f32>(_e452, _e457);
}
fn rwCut_f(p_15: ptr<function, vec2<f32>>, sc_1: ptr<function, f32>) {
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var phi_5564_: vec2<f32>;
var phi_5563_: vec2<f32>;
var phi_5562_: f32;
var phi_5561_: f32;
var phi_5560_: i32;
var phi_5572_: vec2<f32>;
var phi_5568_: f32;
var phi_5573_: vec2<f32>;
var phi_5571_: vec2<f32>;
var phi_5569_: f32;
var phi_5567_: f32;
var local_5: f32;
var local_6: f32;
var local_7: vec2<f32>;
var local_8: vec2<f32>;
var local_9: vec2<f32>;
var local_10: vec2<f32>;
var local_11: vec2<f32>;
var local_12: f32;
var local_13: f32;
let _e454 = given.uOwn[2i];
if (_e454 != 0f) {
let _e457 = (*sc_1);
(*sc_1) = (_e457 * exp2(_e454));
}
let _e459 = (*p_15);
let _e460 = (*sc_1);
let _e461 = (_e459 * _e460);
let _e463 = floor((_e461 - vec2<f32>(0.5f, 0.5f)));
phi_5564_ = vec2<f32>(0f, 0f);
phi_5563_ = vec2<f32>(9f, 9f);
phi_5562_ = 9f;
phi_5561_ = 9f;
phi_5560_ = 0i;
loop {
let _e466 = phi_5564_;
let _e468 = phi_5563_;
let _e470 = phi_5562_;
let _e472 = phi_5561_;
let _e474 = phi_5560_;
local_5 = _e472;
local_6 = _e470;
local_7 = _e468;
local_8 = _e466;
local_9 = _e466;
if (_e474 < 4i) {
let _e481 = vec2<f32>(f32((_e474 & 1i)), f32((_e474 >> u32(1i))));
param_124 = (_e463 + _e481);
let _e484 = hash22_f((&param_124));
let _e488 = (((_e481 + vec2<f32>(0.5f, 0.5f)) + ((_e484 - vec2<f32>(0.5f, 0.5f)) * 0.62f)) - (_e461 - _e463));
let _e489 = dot(_e488, _e488);
if (_e489 < _e470) {
phi_5573_ = _e488;
phi_5571_ = _e466;
phi_5569_ = _e489;
phi_5567_ = _e470;
} else {
phi_5572_ = _e468;
phi_5568_ = _e472;
if (_e489 < _e472) {
phi_5572_ = _e488;
phi_5568_ = _e489;
}
let _e493 = phi_5572_;
let _e495 = phi_5568_;
phi_5573_ = _e466;
phi_5571_ = _e493;
phi_5569_ = _e470;
phi_5567_ = _e495;
}
let _e497 = phi_5573_;
let _e499 = phi_5571_;
let _e501 = phi_5569_;
let _e503 = phi_5567_;
local_10 = _e497;
local_11 = _e499;
local_12 = _e501;
local_13 = _e503;
continue;
} else {
break;
}
continuing {
let _e532 = local_10;
phi_5564_ = _e532;
let _e535 = local_11;
phi_5563_ = _e535;
let _e538 = local_12;
phi_5562_ = _e538;
let _e541 = local_13;
phi_5561_ = _e541;
phi_5560_ = (_e474 + 1i);
}
}
let _e506 = local_5;
let _e508 = local_6;
let _e511 = local_7;
let _e513 = local_8;
let _e519 = (*sc_1);
rwLead = (((_e506 - _e508) / (2f * max(length((_e511 - _e513)), 0.05f))) / _e519);
let _e522 = local_9;
let _e523 = (_e461 + _e522);
let _e524 = (*sc_1);
rwSite = (_e523 / vec2(_e524));
param_125 = (floor(_e523) + vec2<f32>(3.7f, 3.7f));
let _e529 = hash21_f((&param_125));
rwId = _e529;
return;
}
fn rwParts_f(ring: ptr<function, f32>, eye_2: ptr<function, vec3<f32>>, body: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5576_: vec3<f32>;
var phi_5577_: vec3<f32>;
let _e451 = (*ring);
if (_e451 < 0.5f) {
let _e453 = (*eye_2);
phi_5577_ = _e453;
} else {
let _e454 = (*ring);
if (_e454 > 1.5f) {
let _e456 = rwHorn;
phi_5576_ = (_e456 * 0.5f);
} else {
let _e458 = (*body);
phi_5576_ = _e458;
}
let _e460 = phi_5576_;
phi_5577_ = _e460;
}
let _e462 = phi_5577_;
return _e462;
}
fn rwRoundel_f(l_1: ptr<function, vec2<f32>>, big: ptr<function, f32>, n_1: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_126: f32;
var phi_5575_: f32;
let _e453 = (*l_1);
let _e455 = (*big);
let _e456 = (length(_e453) / _e455);
let _e459 = (step(0.32f, _e456) + step(0.82f, _e456));
if (_e459 > 1.5f) {
let _e461 = (*n_1);
phi_5575_ = (3f * _e461);
} else {
let _e463 = (*n_1);
phi_5575_ = _e463;
}
let _e465 = phi_5575_;
let _e466 = (6.2831855f / _e465);
let _e468 = (*l_1)[1u];
let _e470 = (*l_1)[0u];
let _e473 = (*seed);
let _e474 = (atan2(_e468, (_e470 + 0.00001f)) + _e473);
let _e476 = floor((_e474 / _e466));
let _e487 = (*big);
rwLead = (min(min(abs((_e456 - 0.32f)), abs((_e456 - 0.82f))), (1f - _e456)) * _e487);
if (_e459 > 0.5f) {
let _e490 = rwLead;
let _e491 = (*big);
rwLead = min(_e490, ((_e456 * _e491) * sin(((3.1415927f / _e465) - abs((_e474 - ((_e476 + 0.5f) * _e466)))))));
}
let _e499 = (*seed);
param_126 = (_e499 + (_e459 * (_e476 + 2.3f)));
let _e503 = hash11_f((&param_126));
rwId = fract((_e503 * 7.3f));
return _e459;
}
fn twGlass_f(p_16: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> vec3<f32> {
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: vec3<f32>;
var param_136: vec3<f32>;
var param_137: vec2<f32>;
var param_138: f32;
var param_139: f32;
var f_2: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: vec2<f32>;
var param_150: vec3<f32>;
var param_151: f32;
var param_152: f32;
var phi_5744_: f32;
var phi_5747_: f32;
var phi_5746_: f32;
let _e477 = (*p_16);
param_127 = _e477;
twPlace_f((&param_127));
let _e478 = (*p_16);
param_128 = _e478;
let _e479 = twI;
param_129 = _e479;
let _e480 = twOpen_f((&param_128), (&param_129));
let _e481 = -(_e480);
let _e482 = twRo;
let _e483 = twL;
let _e485 = (_e482 - length(_e483));
if (_e481 < 0.016f) {
rwId = 0.6f;
let _e487 = rwHorn;
rwTint = (_e487 * 0.5f);
rwLead = min(_e481, (_e480 + 0.016f));
phi_5746_ = 1f;
} else {
let _e491 = twOdd;
if ((_e491 < 0.5f) && (_e485 > 0f)) {
let _e495 = twI;
let _e498 = (*p_16)[1u];
let _e502 = twL;
param_130 = _e502;
let _e503 = twRo;
param_131 = _e503;
param_132 = 8f;
param_133 = ((_e495 * 9f) + floor((_e498 * 3.2258065f)));
let _e504 = rwRoundel_f((&param_130), (&param_131), (&param_132), (&param_133));
param_134 = _e504;
let _e505 = rwGold;
param_135 = _e505;
let _e506 = twRound;
param_136 = _e506;
let _e507 = rwParts_f((&param_134), (&param_135), (&param_136));
rwTint = _e507;
phi_5747_ = _e504;
} else {
let _e508 = twOdd;
let _e510 = twLoz;
if ((_e508 > 0.5f) && (_e510 > 0f)) {
let _e513 = (*p_16);
param_137 = _e513;
param_138 = 30f;
rwCut_f((&param_137), (&param_138));
let _e514 = rwLead;
let _e515 = twLoz;
rwLead = min(_e514, _e515);
let _e517 = rwBlue;
let _e518 = twOwn;
let _e519 = twLv;
param_139 = (0.1f + (0.9f * _e519));
let _e522 = rwTurned_f((&param_139));
let _e525 = rwRuby;
let _e526 = rwId;
rwTint = mix(mix(_e517, _e518, vec3(_e522)), _e525, vec3(step(0.8f, fract((_e526 * 9f)))));
} else {
let _e533 = twL[0u];
let _e536 = (*p_16)[1u];
let _e538 = (*p_16)[1u];
let _e539 = twL[0u];
let _e544 = rwFine;
let _e545 = ((vec2<f32>(((_e533 * 1.25f) + _e536), (_e538 - (_e539 * 1.25f))) * 15f) * _e544);
f_2 = (vec2<f32>(0.5f, 0.5f) - abs((fract(_e545) - vec2<f32>(0.5f, 0.5f))));
let _e551 = twI;
param_140 = (floor(_e545) + vec2((_e551 * 13f)));
let _e555 = hash21_f((&param_140));
rwId = _e555;
let _e557 = f_2[0u];
let _e559 = f_2[1u];
let _e561 = rwFine;
let _e564 = twOdd;
if (_e564 < 0.5f) {
phi_5744_ = -(_e485);
} else {
let _e567 = twLoz;
phi_5744_ = -(_e567);
}
let _e570 = phi_5744_;
rwLead = min((min(_e557, _e559) / (24f * _e561)), _e570);
let _e572 = rwHorn;
let _e574 = rwBlue;
let _e576 = rwId;
let _e580 = twOwn;
let _e582 = twLv;
let _e584 = rwId;
param_141 = 0f;
param_142 = 0.3f;
param_143 = ((0.75f * _e582) - fract((_e584 * 5f)));
let _e588 = rwStep_f((&param_141), (&param_142), (&param_143));
rwTint = mix(mix((_e572 * vec3<f32>(0.3f, 0.36f, 0.34f)), (_e574 * 0.9f), vec3(step(0.72f, _e576))), (_e580 * 0.8f), vec3((0.85f * _e588)));
}
phi_5747_ = 1f;
}
let _e593 = phi_5747_;
phi_5746_ = _e593;
}
let _e595 = phi_5746_;
if (_e481 >= 0.016f) {
let _e597 = rwLead;
rwLead = min(_e597, (-0.016f - _e480));
}
let _e600 = rwLead;
rwLead = max(_e600, 0f);
let _e602 = (*p_16);
param_144 = _e602;
let _e603 = (*px_2);
param_145 = _e603;
let _e604 = rwPotMetal_f((&param_144), (&param_145));
let _e605 = (*p_16);
param_146 = _e605;
param_147 = _e595;
let _e606 = twLit_f((&param_146), (&param_147));
param_148 = (_e604 * _e606);
let _e608 = (*p_16);
param_149 = _e608;
let _e609 = rwGone_f((&param_148), (&param_149));
param_150 = _e609;
let _e610 = twBar;
param_151 = _e610;
let _e611 = (*px_2);
param_152 = _e611;
let _e612 = rwLeaded_f((&param_150), (&param_151), (&param_152));
return _e612;
}
fn rwSight_f(yaw: ptr<function, f32>, f_3: ptr<function, f32>, p_17: ptr<function, vec2<f32>>) -> vec3<f32> {
let _e451 = (*yaw);
let _e452 = cos(_e451);
let _e453 = (*yaw);
let _e454 = sin(_e453);
let _e455 = (*f_3);
let _e458 = (*p_17)[0u];
let _e462 = (*p_17)[1u];
let _e463 = (*p_17)[0u];
let _e465 = (*f_3);
return vec3<f32>(((_e454 * _e455) + (_e452 * _e458)), _e462, ((_e454 * _e463) - (_e452 * _e465)));
}
fn twRoom_f(p_18: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye_3: vec3<f32>;
var dir: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var x_5: vec3<f32>;
var param_159: f32;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var w0_: vec2<f32>;
var w1_: vec2<f32>;
var ty: vec2<f32>;
var tx: vec2<f32>;
var param_190: i32;
var param_191: f32;
var param_192: f32;
var phi_5758_: vec2<f32>;
var phi_5757_: f32;
var phi_5756_: f32;
var phi_5761_: f32;
var phi_5760_: f32;
var phi_5759_: vec2<f32>;
var phi_5762_: f32;
var phi_5763_: f32;
var phi_5764_: f32;
var phi_5772_: vec3<f32>;
var phi_5775_: vec3<f32>;
var phi_5779_: vec3<f32>;
var phi_5768_: f32;
var phi_5769_: f32;
var phi_5773_: f32;
var phi_5778_: vec3<f32>;
var phi_5777_: vec3<f32>;
var phi_5776_: i32;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
let _e497 = given.uLoop;
let _e498 = (6.2831855f * _e497);
let _e503 = given.uTime;
let _e511 = vec2<f32>(((0.36f + (0.035f * sin(_e498))) + (0.06f * sin((_e503 * 0.021f)))), (-0.62f - (0.025f * cos(_e498))));
eye_3 = vec3<f32>(0.95f, 1.15f, 5f);
let _e514 = given.uOwn[0i];
phi_5758_ = vec2<f32>(0.2f, 0.06f);
phi_5757_ = 1.17f;
phi_5756_ = 0.1f;
if (_e514 > 0f) {
let _e516 = eye_3;
eye_3 = mix(_e516, vec3<f32>(0f, 1.62f, 3.6f), vec3(_e514));
phi_5758_ = mix(vec2<f32>(0.2f, 0.06f), vec2<f32>(0f, 0f), vec2(_e514));
phi_5757_ = mix(1.17f, 1.2f, _e514);
phi_5756_ = mix(0.1f, 0f, _e514);
}
let _e524 = phi_5758_;
let _e526 = phi_5757_;
let _e528 = phi_5756_;
phi_5761_ = _e526;
phi_5760_ = _e528;
phi_5759_ = _e524;
if (_e514 < 0f) {
let _e530 = -(_e514);
let _e531 = eye_3;
eye_3 = mix(_e531, vec3<f32>(-0.9f, 2.7f, 5.4f), vec3(_e530));
phi_5761_ = mix(_e526, 0.9f, _e530);
phi_5760_ = mix(_e528, 0.32f, _e530);
phi_5759_ = mix(_e524, vec2<f32>(-0.03f, 0.46f), vec2(_e530));
}
let _e539 = phi_5761_;
let _e541 = phi_5760_;
let _e543 = phi_5759_;
let _e544 = (*p_18);
param_153 = 0.1f;
param_154 = 1.17f;
param_155 = (_e544 - vec2<f32>(0.2f, 0.06f));
let _e546 = rwSight_f((&param_153), (&param_154), (&param_155));
dir = _e546;
if (_e514 != 0f) {
let _e548 = (*p_18);
param_156 = _e541;
param_157 = _e539;
param_158 = (_e548 - _e543);
let _e550 = rwSight_f((&param_156), (&param_157), (&param_158));
dir = _e550;
}
let _e551 = rwCool;
let _e553 = given.uLevel;
let _e554 = (0.5f * _e553);
let _e556 = (_e551 * (0.8f + _e554));
let _e558 = dir[2u];
if (_e558 < -0.001f) {
let _e561 = eye_3[2u];
let _e563 = dir[2u];
phi_5762_ = ((0.15f - _e561) / _e563);
} else {
phi_5762_ = 10000f;
}
let _e566 = phi_5762_;
let _e568 = dir[1u];
if (_e568 < -0.001f) {
let _e571 = eye_3[1u];
let _e573 = dir[1u];
phi_5763_ = (-(_e571) / _e573);
} else {
phi_5763_ = 10000f;
}
let _e576 = phi_5763_;
let _e578 = dir[0u];
if (_e578 > 0.001f) {
let _e581 = eye_3[0u];
let _e583 = dir[0u];
phi_5764_ = ((2.15f - _e581) / _e583);
} else {
phi_5764_ = 10000f;
}
let _e586 = phi_5764_;
let _e588 = min(_e566, min(_e576, _e586));
let _e589 = eye_3;
let _e590 = dir;
let _e592 = (_e589 + (_e590 * _e588));
x_5 = _e592;
let _e595 = given.uOwn[4i];
phi_5772_ = _e556;
if (_e595 < 0f) {
let _e598 = x_5[1u];
let _e604 = length((_e592 - vec3<f32>(-2.2f, 0.8f, 0.8f)));
phi_5772_ = (_e556 * mix(1f, (((0.8f * exp((-1.2f * _e598))) + 0.06f) + (1.6f * exp((_e604 * -1.2f)))), -(_e595)));
}
let _e614 = phi_5772_;
let _e617 = given.uRes[1u];
let _e620 = eye_3[2u];
let _e622 = dir[2u];
let _e625 = (((1.25f / _e617) * _e620) / max(-(_e622), 0.2f));
if (_e588 == _e566) {
let _e628 = x_5[0u];
param_159 = _e628;
let _e629 = twOf_f((&param_159));
let _e630 = _e592.xy;
param_160 = _e630;
param_161 = _e629;
let _e631 = twOpen_f((&param_160), (&param_161));
let _e633 = dir;
let _e635 = dir[2u];
if ((_e631 - 0.062f) < 0f) {
let _e641 = (_e630 + ((_e633.xy / vec2(-(_e635))) * 0.15f));
param_162 = _e641;
param_163 = _e629;
let _e642 = twOpen_f((&param_162), (&param_163));
if (_e642 < 0f) {
param_164 = _e641;
param_165 = _e625;
let _e644 = twGlass_f((&param_164), (&param_165));
phi_5775_ = _e644;
} else {
param_166 = (_e641 * 3f);
let _e646 = rwStone_f((&param_166));
let _e647 = x_5[0u];
param_167 = _e647;
let _e648 = twGlow_f((&param_167));
phi_5775_ = ((_e614 + ((_e648 * 0.35f) * exp((_e642 * -24f)))) * _e646);
}
let _e657 = phi_5775_;
param_168 = 0f;
param_169 = 0.012f;
param_170 = (0.062f - _e631);
let _e659 = rwStep_f((&param_168), (&param_169), (&param_170));
phi_5779_ = (_e657 * (0.5f + (0.5f * _e659)));
} else {
param_171 = 0.03f;
param_172 = 0.018f;
param_173 = abs((_e631 - 0.092f));
let _e665 = rwStep_f((&param_171), (&param_172), (&param_173));
param_174 = _e630;
param_175 = vec2<f32>(1.5f, 3.1f);
param_176 = _e625;
let _e666 = rwCourse_f((&param_174), (&param_175), (&param_176));
let _e669 = (0.062f - _e631);
let _e679 = x_5[0u];
param_177 = _e679;
let _e680 = twGlow_f((&param_177));
phi_5779_ = (((_e614 * ((0.25f + (0.8f * _e665)) + exp((_e669 * 1.6f)))) + (_e680 * ((0.035f * exp((_e669 * 5f))) + (0.02f * _e665)))) * _e666);
}
let _e685 = phi_5779_;
phi_5778_ = _e685;
} else {
let _e686 = (_e588 == _e576);
if _e686 {
let _e689 = dir[1u];
phi_5768_ = -(_e689);
} else {
let _e691 = dir[0u];
phi_5768_ = _e691;
}
let _e693 = phi_5768_;
let _e695 = (((_e588 * 1.2f) / _e617) / max(_e693, 0.1f));
if _e686 {
param_178 = _e592.xz;
param_179 = vec2<f32>(1.25f, 1.25f);
param_180 = _e695;
let _e697 = rwCourse_f((&param_178), (&param_179), (&param_180));
phi_5769_ = _e697;
} else {
param_181 = _e592.zy;
param_182 = vec2<f32>(1.5f, 3.1f);
param_183 = _e695;
let _e699 = rwCourse_f((&param_181), (&param_182), (&param_183));
phi_5769_ = _e699;
}
let _e701 = phi_5769_;
let _e704 = x_5[2u];
let _e707 = x_5[2u];
param_184 = (_e592.xy - (_e511 * _e704));
param_185 = (0.007f + (0.011f * _e707));
let _e710 = twThrown_f((&param_184), (&param_185));
let _e711 = x_5[2u];
let _e715 = x_5[1u];
let _e729 = x_5[0u];
param_186 = _e729;
let _e730 = twGlow_f((&param_186));
let _e732 = x_5[2u];
if _e686 {
let _e739 = x_5[2u];
let _e741 = x_5[0u];
phi_5773_ = min((_e739 - 0.15f), (2.15f - _e741));
} else {
let _e744 = x_5[1u];
let _e745 = x_5[2u];
phi_5773_ = min(_e744, (_e745 - 0.15f));
}
let _e749 = phi_5773_;
param_187 = 0.1f;
param_188 = 0f;
param_189 = _e749;
let _e750 = rwStep_f((&param_187), (&param_188), (&param_189));
phi_5778_ = (((((_e614 * exp(((_e711 * -0.2f) - (_e715 * 0.7f)))) + (((_e710 * (vec3<f32>(0.07f, 0.07f, 0.07f) + (_e710 * 0.5f))) * select(0.65f, 0.85f, _e686)) * (0.5f + _e554))) + ((_e730 * 0.03f) * exp((_e732 * -0.5f)))) * _e701) * (1f - (0.6f * _e750)));
}
let _e755 = phi_5778_;
let _e756 = eye_3;
let _e758 = eye_3[2u];
w0_ = (_e756.xy - (_e511 * _e758));
let _e761 = dir;
let _e763 = dir[2u];
let _e765 = (_e761.xy - (_e511 * _e763));
w1_ = (_e765 + (step(abs(_e765), vec2<f32>(0.001f, 0.001f)) * 0.003f));
let _e771 = w0_[1u];
let _e775 = w1_[1u];
ty = ((vec2<f32>(0.5f, 2.6f) - vec2(_e771)) / vec2(_e775));
phi_5777_ = _e755;
phi_5776_ = 0i;
loop {
let _e779 = phi_5777_;
let _e781 = phi_5776_;
local_14 = _e779;
if (_e781 < 5i) {
let _e783 = twHalf;
let _e785 = twHalf;
let _e787 = f32(_e781);
let _e793 = w0_[0u];
let _e797 = w1_[0u];
tx = (((vec2<f32>(-(_e783), _e785) + vec2(((_e787 - 2f) * 0.5f))) - vec2(_e793)) / vec2(_e797));
let _e801 = tx[0u];
let _e803 = tx[1u];
let _e806 = ty[0u];
let _e808 = ty[1u];
let _e812 = tx[0u];
let _e813 = tx[1u];
let _e815 = ty[0u];
let _e816 = ty[1u];
let _e821 = max((min(min(max(_e801, _e803), max(_e806, _e808)), _e588) - max(max(min(_e812, _e813), min(_e815, _e816)), 0f)), 0f);
let _e823 = rwPot[_e781];
let _e830 = rwGain;
param_190 = _e781;
param_191 = 1.5f;
let _e831 = twLoud_f((&param_190), (&param_191));
param_192 = ((0.5f * _e787) - 1f);
let _e836 = twCue_f((&param_192));
let _e840 = given.uSpace;
local_15 = (_e779 + ((((((mix(vec3<f32>(0.1f, 0.13f, 0.2f), _e823, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e821) * _e821) / vec3((_e821 + 0.6f))) * ((0.25f + (_e830 * _e831)) + _e836)) * (0.008f + (0.02f * _e840))) * (0.4f + _e553)));
continue;
} else {
break;
}
continuing {
let _e868 = local_15;
phi_5777_ = _e868;
phi_5776_ = (_e781 + 1i);
}
}
let _e849 = local_14;
return _e849;
}
fn rwRoseDay_f(p_19: ptr<function, vec2<f32>>) -> f32 {
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: f32;
let _e453 = given.uLoop;
let _e454 = (6.2831855f * _e453);
let _e462 = (*p_19);
param_193 = _e462;
param_194 = vec2<f32>((0.25f + (0.3f * sin(_e454))), (0.12f + (0.2f * cos(_e454))));
param_195 = 4f;
let _e463 = rwDay_f((&param_193), (&param_194), (&param_195));
return (1.1f * _e463);
}
fn rwWedge_f(a_2: ptr<function, f32>) -> f32 {
var param_196: f32;
var param_197: f32;
var param_198: f32;
let _e452 = (*a_2);
let _e455 = given.uCue;
let _e458 = (((_e452 + 2.1f) - (0.25f * _e455)) + 3.1415927f);
param_196 = 0.62f;
param_197 = 0.3f;
param_198 = abs(((_e458 - (floor((_e458 / 6.2831855f)) * 6.2831855f)) - 3.1415927f));
let _e465 = rwStep_f((&param_196), (&param_197), (&param_198));
return (_e455 * _e465);
}
fn rwPetal_f(k_2: ptr<function, i32>, r_1: ptr<function, f32>) -> f32 {
var param_199: i32;
var param_200: bool;
var param_201: f32;
var phi_1942_: bool;
var phi_1943_: bool;
let _e453 = (*k_2);
let _e461 = (*k_2);
let _e462 = (_e461 == 9i);
phi_1943_ = _e462;
if !(_e462) {
let _e466 = given.uOwn[1i];
let _e467 = (_e466 > 0f);
phi_1942_ = _e467;
if _e467 {
let _e468 = (*k_2);
phi_1942_ = ((_e468 - (i32(floor((f32(_e468) / f32(5i)))) * 5i)) == 4i);
}
let _e478 = phi_1942_;
phi_1943_ = _e478;
}
let _e480 = phi_1943_;
let _e481 = (*r_1);
let _e483 = given.uHits;
param_199 = (_e453 - (i32(floor((f32(_e453) / f32(5i)))) * 5i));
param_200 = _e480;
param_201 = (_e481 - (1.15f * (1f - _e483)));
let _e487 = rwLoud_f((&param_199), (&param_200), (&param_201));
return _e487;
}
fn rwPolar_f(ra: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, off: ptr<function, f32>) -> vec2<f32> {
let _e451 = (*n_2);
let _e452 = (6.2831855f / _e451);
let _e454 = (*ra)[1u];
let _e455 = (*off);
let _e457 = (3.1415927f / _e451);
let _e458 = ((_e454 + _e455) + _e457);
let _e463 = ((_e458 - (floor((_e458 / _e452)) * _e452)) - _e457);
let _e465 = (*ra)[0u];
return (vec2<f32>(cos(_e463), sin(_e463)) * _e465);
}
fn rwOpen_f(p_20: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var q_1: vec2<f32>;
var param_205: vec2<f32>;
var param_206: f32;
var param_207: f32;
var s: vec2<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var o: vec2<f32>;
var param_211: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: f32;
var param_216: f32;
var phi_5583_: f32;
var phi_5584_: f32;
var phi_5589_: f32;
var phi_5587_: f32;
var phi_5590_: vec2<f32>;
var phi_5580_: f32;
var phi_5581_: f32;
var phi_5582_: vec2<f32>;
let _e467 = (*p_20);
let _e468 = length(_e467);
let _e470 = (*p_20)[1u];
let _e472 = (*p_20)[0u];
let _e475 = vec2<f32>(_e468, atan2(_e470, (_e472 + 0.00001f)));
if (_e468 < 0.215f) {
param_202 = _e475;
param_203 = 5f;
param_204 = 0.3f;
let _e477 = rwPolar_f((&param_202), (&param_203), (&param_204));
let _e483 = rwWd;
return vec2<f32>((min((length((_e477 - vec2<f32>(0.108f, 0f))) - 0.068f), (_e468 - 0.095f)) - _e483), 0f);
}
if (_e468 < 0.714f) {
param_205 = _e475;
let _e487 = rwNp;
param_206 = _e487;
param_207 = 0f;
let _e488 = rwPolar_f((&param_205), (&param_206), (&param_207));
q_1 = _e488;
let _e490 = q_1[1u];
q_1[1u] = abs(_e490);
let _e492 = rwNp;
let _e493 = (10f / _e492);
let _e496 = given.uOwn[1i];
phi_5583_ = _e493;
if (_e496 < 0f) {
phi_5583_ = min(_e493, 1.35f);
}
let _e500 = phi_5583_;
let _e502 = q_1[0u];
let _e503 = rwSa;
let _e507 = q_1[1u];
let _e508 = rwSa;
let _e516 = q_1[0u];
let _e519 = q_1;
let _e531 = min(max(max((0.014f - ((_e502 * sin((0.5f * _e503))) - (_e507 * cos((0.5f * _e508))))), (0.232f - _e468)), (_e516 - 0.5f)), min((length((_e519 - vec2<f32>(0.562f, 0f))) - (0.094f * _e500)), (length((_e519 - vec2<f32>(0.495f, (0.06f * _e500)))) - (0.084f * _e500))));
let _e534 = given.uOwn[7i];
phi_5584_ = _e531;
if (_e534 > 0f) {
let _e536 = q_1;
phi_5584_ = mix(_e531, min(min((length((_e536 - vec2<f32>(0.3f, 0f))) - (0.052f * _e500)), (length((_e536 - vec2<f32>(0.425f, 0f))) - (0.066f * min(_e500, 1.1f)))), (length((_e536 - vec2<f32>(0.588f, 0f))) - (0.09f * min(_e500, 1.2f)))), _e534);
}
let _e555 = phi_5584_;
let _e556 = (_e534 < 0f);
phi_5589_ = _e555;
if _e556 {
let _e557 = q_1;
phi_5589_ = mix(_e555, (max((length((_e557 - vec2<f32>(0.46f, ((0.085f * _e500) - 0.246f)))) - 0.246f), (0.24f - _e468)) * 0.9f), -(_e534));
}
let _e570 = phi_5589_;
let _e571 = rwSa;
param_208 = _e475;
let _e573 = rwNp;
param_209 = _e573;
param_210 = (0.5f * _e571);
let _e574 = rwPolar_f((&param_208), (&param_209), (&param_210));
s = _e574;
let _e579 = (length((_e574 - vec2<f32>(0.645f, 0f))) - (0.059f * min(_e500, 1.15f)));
phi_5587_ = _e579;
if _e556 {
let _e581 = s[0u];
let _e586 = s[1u];
phi_5587_ = mix(_e579, ((((abs((_e581 - 0.64f)) * 0.75f) + abs(_e586)) - (0.055f * _e500)) * 0.8f), -(_e534));
}
let _e595 = phi_5587_;
let _e596 = rwWd;
let _e597 = (_e595 - _e596);
let _e598 = rwWd;
let _e599 = (_e570 - _e598);
if (_e597 < _e599) {
phi_5590_ = vec2<f32>(_e597, 2f);
} else {
phi_5590_ = vec2<f32>(_e599, 1f);
}
let _e604 = phi_5590_;
return _e604;
}
let _e605 = rwNp;
let _e607 = rwSa;
param_211 = _e475;
param_212 = (2f * _e605);
param_213 = (0.25f * _e607);
let _e609 = rwPolar_f((&param_211), (&param_212), (&param_213));
let _e610 = rwNp;
let _e612 = min((10f / _e610), 1.15f);
o = abs((_e609 - vec2<f32>(0.838f, 0f)));
let _e616 = o[1u];
let _e618 = o[0u];
if (_e616 > _e618) {
let _e620 = o;
o = _e620.yx;
}
let _e622 = o;
let _e632 = min((length((_e622 - vec2<f32>((0.056f * _e612), 0f))) - (0.058f * _e612)), (length(_e622) - (0.07f * _e612)));
let _e635 = given.uOwn[7i];
phi_5580_ = _e632;
if (_e635 > 0f) {
let _e637 = o;
phi_5580_ = mix(_e632, (length(_e637) - (0.085f * _e612)), _e635);
}
let _e643 = phi_5580_;
phi_5581_ = _e643;
if (_e635 < 0f) {
let _e645 = o[0u];
let _e646 = o[1u];
phi_5581_ = mix(_e643, (((_e645 + _e646) - (0.115f * _e612)) * 0.7f), -(_e635));
}
let _e654 = phi_5581_;
let _e655 = rwNp;
param_214 = _e475;
param_215 = (2f * _e655);
param_216 = 0f;
let _e657 = rwPolar_f((&param_214), (&param_215), (&param_216));
let _e662 = rwWd;
let _e664 = ((length((_e657 - vec2<f32>(0.96f, 0f))) - (0.03f * _e612)) - (0.6f * _e662));
let _e665 = rwWd;
let _e666 = (_e654 - _e665);
if (_e664 < _e666) {
phi_5582_ = vec2<f32>(_e664, 4f);
} else {
phi_5582_ = vec2<f32>(_e666, 3f);
}
let _e671 = phi_5582_;
return _e671;
}
fn rwRoseGlass_f(p_21: ptr<function, vec2<f32>>, px_3: ptr<function, f32>) -> vec3<f32> {
var o_1: vec2<f32>;
var param_217: vec2<f32>;
var ra_1: vec2<f32>;
var m: vec2<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: vec2<f32>;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: vec3<f32>;
var param_227: vec3<f32>;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var s_1: vec4<f32>;
var param_231: vec2<f32>;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: i32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: vec2<f32>;
var param_242: vec3<f32>;
var param_243: vec2<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: f32;
var phi_5593_: f32;
var phi_5596_: vec2<f32>;
var phi_5597_: vec2<f32>;
var phi_5598_: vec2<f32>;
var phi_5599_: vec2<f32>;
var phi_5600_: vec2<f32>;
var phi_5603_: f32;
var phi_5601_: f32;
var phi_5605_: f32;
var phi_5606_: vec2<f32>;
var phi_5633_: vec3<f32>;
var phi_5620_: vec3<f32>;
var phi_5649_: f32;
var phi_5647_: f32;
var phi_5617_: vec3<f32>;
var phi_5652_: f32;
var phi_5646_: f32;
var phi_2511_: bool;
var phi_5670_: f32;
let _e484 = (*p_21);
param_217 = _e484;
let _e485 = rwOpen_f((&param_217));
o_1 = _e485;
let _e486 = (*p_21);
let _e489 = (*p_21)[1u];
let _e491 = (*p_21)[0u];
let _e494 = vec2<f32>(length(_e486), atan2(_e489, (_e491 + 0.00001f)));
ra_1 = _e494;
let _e496 = o_1[0u];
let _e497 = -(_e496);
let _e499 = ra_1[0u];
let _e501 = ra_1[1u];
let _e502 = rwSa;
let _e506 = rwNp;
let _e507 = (floor(((_e501 / _e502) + 0.5f)) + _e506);
let _e508 = rwNp;
let _e512 = (_e507 - (floor((_e507 / _e508)) * _e508));
let _e514 = o_1[1u];
if (_e514 < 0.5f) {
let _e516 = ra_1[1u];
phi_5593_ = (_e516 * 1.2732395f);
} else {
let _e519 = ra_1[1u];
let _e520 = rwSa;
phi_5593_ = ((_e519 / (0.5f * _e520)) + 1f);
}
let _e525 = phi_5593_;
let _e526 = floor(_e525);
let _e531 = i32(_e512);
let _e538 = (_e531 - (i32(floor((f32(_e531) / f32(5i)))) * 5i));
let _e539 = o_1[1u];
let _e540 = i32(_e539);
let _e542 = rwPot[_e538];
let _e543 = rwRuby;
let _e544 = rwBlue;
let _e546 = vec3((_e526 - (floor((_e526 / 2f)) * 2f)));
let _e548 = rwGold;
let _e549 = (*p_21);
rwSite = _e549;
let _e550 = (_e540 == 0i);
if _e550 {
phi_5600_ = vec2<f32>(0f, 0.09f);
} else {
if (_e540 == 2i) {
phi_5599_ = vec2<f32>(0.645f, 0.06f);
} else {
if (_e540 == 3i) {
phi_5598_ = vec2<f32>(0.838f, 0.06f);
} else {
if (_e540 == 4i) {
phi_5597_ = vec2<f32>(0.96f, 0.09f);
} else {
if (_e499 > 0.489f) {
phi_5596_ = vec2<f32>(0.556f, 0.066f);
} else {
phi_5596_ = select(vec2<f32>(0.346f, 0.04f), vec2<f32>(0.438f, 0.051f), vec2((_e499 > 0.387f)));
}
let _e559 = phi_5596_;
phi_5597_ = _e559;
}
let _e561 = phi_5597_;
phi_5598_ = _e561;
}
let _e563 = phi_5598_;
phi_5599_ = _e563;
}
let _e565 = phi_5599_;
phi_5600_ = _e565;
}
let _e567 = phi_5600_;
m = _e567;
if _e550 {
let _e568 = (*p_21);
phi_5606_ = _e568;
} else {
if (_e540 > 2i) {
let _e570 = rwNp;
phi_5603_ = (2f * _e570);
} else {
let _e572 = rwNp;
phi_5603_ = _e572;
}
let _e574 = phi_5603_;
if (_e540 == 3i) {
let _e576 = rwSa;
phi_5605_ = (0.25f * _e576);
} else {
if (_e540 == 2i) {
let _e579 = rwSa;
phi_5601_ = (0.5f * _e579);
} else {
phi_5601_ = 0f;
}
let _e582 = phi_5601_;
phi_5605_ = _e582;
}
let _e584 = phi_5605_;
param_218 = _e494;
param_219 = _e574;
param_220 = _e584;
let _e585 = rwPolar_f((&param_218), (&param_219), (&param_220));
let _e587 = m[0u];
phi_5606_ = (_e585 - vec2<f32>(_e587, 0f));
}
let _e591 = phi_5606_;
let _e594 = given.uOwn[2i];
if (_e594 < 0f) {
let _e598 = m[1u];
m[1u] = (_e598 * (1f + _e594));
}
let _e600 = (_e540 == 1i);
phi_5633_ = mix(_e543, (_e544 * 1.3f), _e546);
if _e600 {
let _e601 = rwRuby;
let _e604 = m[0u];
phi_5633_ = mix(_e601, _e542, vec3(step(0.5f, fract(((_e512 * 0.5f) + (_e604 * 5f))))));
}
let _e612 = phi_5633_;
let _e613 = (_e540 == 3i);
phi_5620_ = _e548;
if _e613 {
let _e614 = rwGold;
phi_5620_ = mix(_e542, _e614, vec3<f32>(0.5f, 0.5f, 0.5f));
}
let _e617 = phi_5620_;
let _e618 = length(_e591);
let _e620 = m[1u];
if (_e618 < _e620) {
let _e626 = m[0u];
param_221 = _e591;
let _e629 = m[1u];
param_222 = _e629;
param_223 = 8f;
param_224 = ((select(0f, 1f, (_e540 > 0i)) * _e512) + (_e626 * 10f));
let _e630 = rwRoundel_f((&param_221), (&param_222), (&param_223), (&param_224));
param_225 = _e630;
param_226 = _e617;
param_227 = _e612;
let _e631 = rwParts_f((&param_225), (&param_226), (&param_227));
rwTint = _e631;
if _e600 {
let _e632 = m[0u];
let _e633 = rwSa;
let _e636 = rwSa;
rwSite = (vec2<f32>(cos((_e512 * _e633)), sin((_e512 * _e636))) * _e632);
}
phi_5647_ = _e512;
if _e550 {
if (_e630 < 0.5f) {
rwSite = vec2<f32>(0.02f, 0f);
phi_5649_ = 0f;
} else {
let _e642 = ra_1[1u];
let _e648 = floor(((floor((_e642 * 1.2732395f)) * 1.25f) + 11.1f));
phi_5649_ = (_e648 - (floor((_e648 / 10f)) * 10f));
}
let _e654 = phi_5649_;
phi_5647_ = _e654;
}
let _e656 = phi_5647_;
phi_5652_ = _e630;
phi_5646_ = _e656;
} else {
let _e657 = (*p_21);
param_228 = _e657;
param_229 = 32f;
rwCut_f((&param_228), (&param_229));
let _e658 = rwLead;
let _e659 = m[1u];
rwLead = min(_e658, (_e618 - _e659));
if _e613 {
let _e662 = rwBlue;
let _e664 = rwRuby;
phi_5617_ = mix((_e662 * 1.2f), _e664, _e546);
} else {
let _e666 = rwBlue;
phi_5617_ = _e666;
}
let _e668 = phi_5617_;
let _e671 = rwKindAt[_e538];
param_230 = (0.06f + (0.8f * _e671));
let _e674 = rwTurned_f((&param_230));
let _e677 = rwRuby;
let _e678 = rwId;
rwTint = mix(mix(_e668, (_e542 * 0.8f), vec3(_e674)), _e677, vec3(step(0.86f, fract((_e678 * 9f)))));
phi_5652_ = 1f;
phi_5646_ = _e512;
}
let _e685 = phi_5652_;
let _e687 = phi_5646_;
if (_e497 < 0.011f) {
rwId = 0.5f;
let _e689 = rwBlue;
rwTint = (_e689 * 0.6f);
rwLead = min(_e497, (_e496 + 0.011f));
} else {
let _e693 = rwLead;
rwLead = min(_e693, (-0.011f - _e496));
}
let _e696 = rwLead;
rwLead = max(_e696, 0f);
let _e698 = rwSite;
let _e699 = length(_e698);
let _e701 = rwSite[1u];
let _e703 = rwSite[0u];
let _e705 = atan2(_e701, (_e703 + 0.00001f));
param_231 = vec2<f32>(fract(((_e705 * 0.15915494f) + 0.45f)), (0.08f + (0.84f * clamp(_e699, 0f, 1f))));
let _e713 = piece_f((&param_231));
s_1 = _e713;
let _e714 = (*p_21);
param_232 = _e714;
let _e715 = (*px_3);
param_233 = _e715;
let _e716 = rwPotMetal_f((&param_232), (&param_233));
param_234 = i32(_e687);
param_235 = _e699;
let _e718 = rwPetal_f((&param_234), (&param_235));
param_236 = _e718;
param_237 = (_e699 * 0.95f);
let _e721 = s_1[3u];
param_238 = _e721;
param_239 = _e685;
let _e722 = rwLit_f((&param_236), (&param_237), (&param_238), (&param_239));
param_240 = _e705;
let _e723 = rwWedge_f((&param_240));
let _e727 = (*p_21);
param_241 = _e727;
let _e728 = rwRoseDay_f((&param_241));
let _e732 = rwGain;
let _e734 = rwTint;
param_242 = (((_e716 * (_e722 + (3.2f * _e723))) * _e728) + (((_e713.xyz * 0.1f) * _e732) * _e734));
let _e737 = (*p_21);
param_243 = _e737;
let _e738 = rwGone_f((&param_242), (&param_243));
phi_2511_ = _e600;
if _e600 {
let _e741 = given.uOwn[7i];
phi_2511_ = (_e741 <= 0.5f);
}
let _e744 = phi_2511_;
if _e744 {
let _e745 = ra_1[0u];
let _e748 = ra_1[0u];
phi_5670_ = min(abs((_e745 - 0.392f)), abs((_e748 - 0.494f)));
} else {
phi_5670_ = 1f;
}
let _e753 = phi_5670_;
param_244 = _e738;
param_245 = _e753;
let _e754 = (*px_3);
param_246 = _e754;
let _e755 = rwLeaded_f((&param_244), (&param_245), (&param_246));
return _e755;
}
fn rwHalo_f(a_3: ptr<function, f32>) -> vec3<f32> {
var param_247: i32;
var param_248: f32;
var param_249: i32;
var param_250: f32;
var param_251: i32;
var param_252: f32;
var param_253: i32;
var param_254: f32;
var param_255: f32;
var param_256: f32;
var param_257: f32;
var param_258: f32;
let _e461 = (*a_3);
let _e464 = ((_e461 * 1.5915494f) + 10f);
let _e468 = (_e464 - (floor((_e464 / 10f)) * 10f));
let _e469 = i32(_e468);
let _e476 = (_e469 - (i32(floor((f32(_e469) / f32(10i)))) * 10i));
let _e477 = (_e476 + 1i);
let _e484 = (_e477 - (i32(floor((f32(_e477) / f32(10i)))) * 10i));
param_247 = _e476;
param_248 = 0.9f;
let _e492 = rwPetal_f((&param_247), (&param_248));
param_249 = (_e476 - (i32(floor((f32(_e476) / f32(5i)))) * 5i));
param_250 = _e492;
let _e493 = rwNear_f((&param_249), (&param_250));
param_251 = _e484;
param_252 = 0.9f;
let _e501 = rwPetal_f((&param_251), (&param_252));
param_253 = (_e484 - (i32(floor((f32(_e484) / f32(5i)))) * 5i));
param_254 = _e501;
let _e502 = rwNear_f((&param_253), (&param_254));
param_255 = 0f;
param_256 = 1f;
param_257 = fract(_e468);
let _e504 = rwStep_f((&param_255), (&param_256), (&param_257));
let _e506 = mix(_e493, _e502, vec3(_e504));
let _e512 = given.uOwn[4i];
let _e517 = (*a_3);
param_258 = _e517;
let _e518 = rwWedge_f((&param_258));
let _e522 = given.uLevel;
return (((mix(_e506, (vec3<f32>(0.75f, 0.85f, 1.35f) * dot(_e506, vec3<f32>(0.3f, 0.5f, 0.2f))), vec3<f32>(0.4f, 0.4f, 0.4f)) * (1f - (0.6f * max(_e512, 0f)))) + (vec3<f32>(0.8f, 0.5f, 0.2f) * _e518)) * (0.5f + (0.5f * _e522)));
}
fn rwRose_f(p_22: ptr<function, vec2<f32>>) -> vec3<f32> {
var eye_4: vec3<f32>;
var dir_1: vec3<f32>;
var param_259: f32;
var param_260: f32;
var param_261: vec2<f32>;
var param_262: f32;
var param_263: f32;
var param_264: vec2<f32>;
var p0_: vec2<f32>;
var q_2: vec2<f32>;
var param_265: f32;
var R: array<f32, 3>;
var Z: array<f32, 4>;
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: f32;
var param_269: vec2<f32>;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: vec2<f32>;
var o_2: vec2<f32>;
var param_277: vec2<f32>;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: vec2<f32>;
var param_282: vec2<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: f32;
var param_288: vec2<f32>;
var param_289: f32;
var param_290: f32;
var param_291: f32;
var param_292: vec2<f32>;
var param_293: vec2<f32>;
var param_294: f32;
var param_295: f32;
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
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: vec2<f32>;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: vec2<f32>;
var phi_5673_: vec2<f32>;
var phi_5672_: f32;
var phi_5671_: f32;
var phi_5676_: f32;
var phi_5675_: f32;
var phi_5674_: vec2<f32>;
var phi_5700_: vec3<f32>;
var phi_5677_: i32;
var phi_5680_: bool;
var phi_5678_: i32;
var phi_5718_: vec3<f32>;
var phi_5684_: f32;
var phi_5683_: f32;
var phi_5682_: i32;
var phi_5687_: f32;
var phi_5685_: bool;
var phi_3202_: bool;
var phi_5688_: f32;
var phi_5691_: vec2<f32>;
var phi_5705_: vec3<f32>;
var phi_5701_: vec3<f32>;
var phi_5719_: vec3<f32>;
var phi_5717_: vec3<f32>;
var phi_5716_: vec3<f32>;
var phi_5724_: f32;
var phi_5720_: f32;
var phi_5709_: f32;
var phi_5708_: i32;
var phi_5722_: f32;
var phi_5735_: f32;
var phi_5729_: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var phi_5721_: vec3<f32>;
var local_24: i32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: f32;
var local_29: f32;
eye_4 = vec3<f32>(-2.2f, -1.5f, 2.6f);
let _e513 = given.uOwn[0i];
let _e514 = (_e513 > 0f);
phi_5673_ = vec2<f32>(-0.13f, 0.713f);
phi_5672_ = 2.25f;
phi_5671_ = 0.702f;
if _e514 {
let _e515 = eye_4;
eye_4 = mix(_e515, vec3<f32>(0f, 0f, 3f), vec3(_e513));
phi_5673_ = mix(vec2<f32>(-0.13f, 0.713f), vec2<f32>(0f, 0f), vec2(_e513));
phi_5672_ = mix(2.25f, 1.32f, _e513);
phi_5671_ = mix(0.702f, 0f, _e513);
}
let _e523 = phi_5673_;
let _e525 = phi_5672_;
let _e527 = phi_5671_;
phi_5676_ = _e525;
phi_5675_ = _e527;
phi_5674_ = _e523;
if (_e513 < 0f) {
let _e529 = -(_e513);
let _e530 = eye_4;
eye_4 = mix(_e530, vec3<f32>(1.9f, -1.75f, 1.35f), vec3(_e529));
phi_5676_ = mix(_e525, 1.75f, _e529);
phi_5675_ = mix(_e527, -0.75f, _e529);
phi_5674_ = mix(_e523, vec2<f32>(-0.36f, 1.19f), vec2(_e529));
}
let _e538 = phi_5676_;
let _e540 = phi_5675_;
let _e542 = phi_5674_;
let _e545 = given.uOwn[6i];
rwWd = (_e545 * select(0.03f, 0.016f, (_e545 > 0f)));
let _e549 = (*p_22);
param_259 = 0.702f;
param_260 = 2.25f;
param_261 = (_e549 + vec2<f32>(-0.13f, 0.713f));
let _e551 = rwSight_f((&param_259), (&param_260), (&param_261));
dir_1 = _e551;
if (_e513 != 0f) {
let _e553 = (*p_22);
param_262 = _e540;
param_263 = _e538;
param_264 = (_e553 + _e542);
let _e555 = rwSight_f((&param_262), (&param_263), (&param_264));
dir_1 = _e555;
}
let _e556 = dir_1;
let _e559 = dir_1[2u];
let _e562 = (_e556.xy / vec2(-(_e559)));
let _e563 = eye_4;
let _e566 = eye_4[2u];
let _e569 = (_e563.xy + (_e562 * (_e566 - 0.2f)));
p0_ = _e569;
let _e572 = given.uRes[1u];
let _e574 = eye_4[2u];
let _e576 = dir_1[2u];
let _e578 = (((1.25f / _e572) * _e574) / -(_e576));
let _e580 = (_e569 + (_e562 * 0.2f));
q_2 = _e580;
let _e582 = q_2[1u];
let _e584 = q_2[0u];
param_265 = atan2(_e582, (_e584 + 0.00001f));
let _e587 = rwHalo_f((&param_265));
let _e588 = rwCool;
let _e590 = given.uLevel;
let _e593 = (_e588 * (0.8f + (0.5f * _e590)));
let _e596 = given.uOwn[4i];
phi_5700_ = _e593;
if (_e596 < 0f) {
let _e599 = p0_[1u];
let _e605 = p0_[0u];
let _e607 = p0_[0u];
phi_5700_ = (_e593 * mix(1f, (((1.5f * exp((-1.5f * (_e599 + 1f)))) * exp(((-0.35f * _e605) * _e607))) + 0.06f), -(_e596)));
}
let _e616 = phi_5700_;
R = array<f32, 3>(1.2f, 1.12f, 1.045f);
Z = array<f32, 4>(0f, 0.07f, 0.13f, 0.2f);
phi_5677_ = 0i;
loop {
let _e618 = phi_5677_;
phi_5680_ = false;
phi_5678_ = -1i;
if (_e618 < 3i) {
let _e621 = Z[_e618];
let _e623 = (_e569 + (_e562 * _e621));
q_2 = _e623;
let _e626 = R[_e618];
if (length(_e623) > _e626) {
phi_5680_ = true;
phi_5678_ = _e618;
break;
}
let _e628 = (_e618 + 1i);
let _e630 = Z[_e628];
let _e632 = (_e569 + (_e562 * _e630));
let _e634 = R[_e618];
local_24 = _e628;
if (length(_e632) > _e634) {
q_2 = _e632;
phi_5680_ = false;
phi_5678_ = _e618;
break;
}
continue;
} else {
break;
}
continuing {
let _e982 = local_24;
phi_5677_ = _e982;
}
}
let _e637 = phi_5680_;
let _e639 = phi_5678_;
if ((_e639 == 0i) && _e637) {
let _e642 = q_2;
let _e643 = length(_e642);
param_266 = _e642;
param_267 = vec2<f32>(2.2f, 4.4f);
param_268 = _e578;
let _e645 = rwCourse_f((&param_266), (&param_267), (&param_268));
let _e646 = q_2[0u];
let _e650 = (1.2f - _e643);
phi_5716_ = ((((_e616 * (0.5f - (0.2f * _e646))) * (0.4f + exp((_e650 * 1.2f)))) + ((_e587 * 0.045f) * exp((_e650 * 3.5f)))) * _e645);
} else {
if (_e639 >= 0i) {
let _e662 = q_2;
if _e637 {
let _e666 = R[(_e639 - 1i)];
let _e668 = R[(_e639 - 1i)];
let _e670 = R[_e639];
let _e673 = clamp(((_e666 - length(_e662)) / (_e668 - _e670)), 0f, 1f);
let _e674 = (2f * _e673);
let _e676 = q_2;
param_269 = _e676;
let _e677 = rwStone_f((&param_269));
let _e678 = q_2;
param_270 = 0.1f;
param_271 = 1f;
param_272 = (_e674 - 1f);
let _e686 = rwStep_f((&param_270), (&param_271), (&param_272));
param_273 = 0f;
param_274 = 0.25f;
param_275 = _e673;
let _e694 = rwStep_f((&param_273), (&param_274), (&param_275));
phi_5718_ = ((((_e616 * (0.8f + (1.6f * max((dot(_e678, vec2<f32>(-0.8479983f, 0.52999896f)) * (1f - _e674)), 0f)))) + (_e587 * (0.015f + ((0.12f * _e686) * f32(_e639))))) * _e677) * (0.35f + (0.65f * _e694)));
} else {
let _e699 = f32((_e639 + 1i));
let _e701 = q_2;
param_276 = (_e701 * vec2<f32>(1f, 3f));
let _e703 = rwStone_f((&param_276));
phi_5718_ = (((_e587 * _e703) * (0.06f + ((_e699 * 0.10000001f) * (_e699 * 0.33333334f)))) + (_e616 * 0.4f));
}
let _e712 = phi_5718_;
phi_5717_ = _e712;
} else {
q_2 = _e580;
param_277 = _e580;
let _e713 = rwOpen_f((&param_277));
o_2 = _e713;
let _e714 = length(_e562);
let _e715 = -(_e578);
param_278 = _e715;
param_279 = _e578;
let _e717 = o_2[0u];
param_280 = _e717;
let _e718 = rwStep_f((&param_278), (&param_279), (&param_280));
phi_5701_ = vec3<f32>(0f, 0f, 0f);
if (_e718 < 1f) {
let _e720 = o_2[0u];
phi_5684_ = 0f;
phi_5683_ = _e720;
phi_5682_ = 0i;
loop {
let _e722 = phi_5684_;
let _e724 = phi_5683_;
let _e726 = phi_5682_;
phi_5687_ = _e722;
phi_5685_ = false;
if (_e726 < 6i) {
let _e731 = (_e722 + (max(-(_e724), 0.002f) / _e714));
local_25 = _e731;
if (_e731 > 0.05f) {
phi_5687_ = _e731;
phi_5685_ = false;
break;
}
let _e733 = q_2;
param_281 = (_e733 + (_e562 * _e731));
let _e736 = rwOpen_f((&param_281));
local_26 = _e736.x;
if (_e736.x > -0.001f) {
phi_5687_ = _e731;
phi_5685_ = true;
break;
}
continue;
} else {
break;
}
continuing {
let _e988 = local_25;
phi_5684_ = _e988;
let _e991 = local_26;
phi_5683_ = _e991;
phi_5682_ = (_e726 + 1i);
}
}
let _e741 = phi_5687_;
let _e743 = phi_5685_;
let _e744 = q_2;
let _e745 = (_e562 * 0.05f);
param_282 = (_e744 + _e745);
let _e747 = rwOpen_f((&param_282));
phi_3202_ = _e743;
if _e743 {
phi_3202_ = ((_e747.x < _e715) || (_e741 < 0.04f));
}
let _e753 = phi_3202_;
if _e753 {
phi_5688_ = 1f;
} else {
param_283 = _e715;
param_284 = _e578;
param_285 = _e747.x;
let _e754 = rwStep_f((&param_283), (&param_284), (&param_285));
phi_5688_ = _e754;
}
let _e756 = phi_5688_;
let _e757 = min(_e741, 0.05f);
let _e758 = q_2;
let _e760 = (_e758 + (_e562 * _e757));
if (_e756 > 0.5f) {
phi_5691_ = (_e760 - ((_e562 / vec2(_e714)) * 0.03f));
} else {
let _e766 = q_2;
phi_5691_ = (_e766 + _e745);
}
let _e769 = phi_5691_;
param_286 = _e769;
param_287 = _e578;
let _e770 = rwRoseGlass_f((&param_286), (&param_287));
phi_5705_ = _e770;
if (_e756 > 0f) {
param_288 = (_e760 * 3f);
let _e774 = rwStone_f((&param_288));
phi_5705_ = mix(_e770, (((_e616 * 0.5f) + (((_e587 * 0.6f) + (_e770 * 0.25f)) * (0.15f + ((_e757 * 17f) * (_e757 * 20f))))) * _e774), vec3(_e756));
}
let _e788 = phi_5705_;
phi_5701_ = _e788;
}
let _e790 = phi_5701_;
phi_5719_ = _e790;
if (_e718 > 0f) {
param_289 = 0.022f;
param_290 = 0f;
let _e792 = o_2[0u];
param_291 = _e792;
let _e793 = rwStep_f((&param_289), (&param_290), (&param_291));
let _e794 = o_2[0u];
let _e795 = q_2;
param_292 = (_e795 + vec2<f32>(-0.0033919935f, 0.002119996f));
let _e797 = rwOpen_f((&param_292));
let _e803 = q_2;
param_293 = (_e803 * 2f);
let _e805 = rwStone_f((&param_293));
let _e809 = o_2[0u];
let _e810 = max(_e809, 0f);
let _e815 = q_2;
param_294 = 0f;
param_295 = 0.03f;
param_296 = abs((length(_e815) - 0.714f));
let _e819 = rwStep_f((&param_294), (&param_295), (&param_296));
phi_5719_ = mix(_e790, (((_e616 * (0.55f + (2.2f * (_e793 * clamp(((_e794 - _e797.x) * 249.99998f), 0f, 1f))))) + (_e587 * (0.015f + ((0.11f * exp((_e810 * -70f))) * _e819)))) * _e805), vec3(_e718));
}
let _e828 = phi_5719_;
phi_5717_ = _e828;
}
let _e830 = phi_5717_;
phi_5716_ = _e830;
}
let _e832 = phi_5716_;
let _e834 = (*p_22)[0u];
let _e838 = ((_e834 + 0.23f) + (_e513 * select(2f, 1.4f, _e514)));
let _e839 = (1.2f / _e572);
let _e841 = (*p_22)[1u];
param_297 = 0.016f;
param_298 = 0.008f;
param_299 = abs((_e841 + 0.3f));
let _e844 = rwStep_f((&param_297), (&param_298), (&param_299));
let _e845 = abs(_e838);
phi_5721_ = _e832;
if (_e845 < 0.13f) {
param_300 = (0.09f + _e839);
param_301 = (0.09f - _e839);
param_302 = _e845;
let _e849 = rwStep_f((&param_300), (&param_301), (&param_302));
phi_5724_ = -1f;
phi_5720_ = _e849;
phi_5709_ = 0f;
phi_5708_ = 0i;
loop {
let _e851 = phi_5724_;
let _e853 = phi_5720_;
let _e855 = phi_5709_;
let _e857 = phi_5708_;
local_16 = _e855;
local_17 = _e855;
local_18 = _e855;
local_19 = _e855;
local_20 = _e855;
local_21 = _e853;
local_22 = _e853;
local_23 = _e853;
if (_e857 < 3i) {
let _e859 = f32(_e857);
if (_e857 == 0i) {
phi_5722_ = 0.044f;
} else {
phi_5722_ = select(0.021f, 0.026f, (_e857 == 1i));
}
let _e865 = phi_5722_;
let _e867 = (_e865 + (0.007f * _e844));
let _e868 = (_e845 - (0.044f * _e859));
let _e869 = (_e868 / _e867);
let _e876 = ((_e867 * sqrt(max((1f - (_e869 * _e869)), 0f))) - (_e859 * 0.0154f));
phi_5735_ = _e851;
phi_5729_ = _e855;
if ((abs(_e869) < 1f) && (_e876 > _e851)) {
phi_5735_ = _e876;
phi_5729_ = (_e869 * sign(_e838));
}
let _e884 = phi_5735_;
let _e886 = phi_5729_;
param_303 = (_e867 + _e839);
param_304 = (_e867 - _e839);
param_305 = _e868;
let _e889 = rwStep_f((&param_303), (&param_304), (&param_305));
local_27 = _e884;
local_28 = max(_e853, _e889);
local_29 = _e886;
continue;
} else {
break;
}
continuing {
let _e1005 = local_27;
phi_5724_ = _e1005;
let _e1008 = local_28;
phi_5720_ = _e1008;
let _e1011 = local_29;
phi_5709_ = _e1011;
phi_5708_ = (_e857 + 1i);
}
}
let _e893 = local_16;
param_306 = 0.35f;
param_307 = 1f;
param_308 = abs(_e893);
let _e895 = rwStep_f((&param_306), (&param_307), (&param_308));
let _e897 = local_17;
let _e904 = ((_e895 * step(0f, ((_e897 * _e838) + 0.0008f))) * clamp((_e845 * 10f), 0f, 1f));
let _e905 = (*p_22)[1u];
let _e915 = local_18;
let _e917 = (*p_22)[1u];
param_309 = vec2<f32>(((_e838 * 6f) + _e915), (_e917 * 6f));
let _e920 = rwStone_f((&param_309));
param_310 = 0.003f;
param_311 = 0.001f;
param_312 = ((0.5f - abs((fract(((_e905 * 4.3f) + 0.1f)) - 0.5f))) * 0.23255813f);
let _e921 = rwStep_f((&param_310), (&param_311), (&param_312));
let _e926 = local_19;
let _e929 = local_20;
let _e941 = max((length(_e569) - 1f), 0f);
let _e949 = local_21;
let _e951 = local_22;
let _e953 = local_23;
phi_5721_ = mix(_e832, (((_e616 * (0.25f + (1.1f * clamp(((_e929 * -0.8f) + 0.25f), 0f, 1f)))) + ((((_e587 * _e904) * _e904) * 0.9f) * exp((_e941 * -2f)))) * (_e920 * (1f - (0.4f * _e921)))), vec3<f32>(_e949, _e951, _e953));
}
let _e957 = phi_5721_;
let _e959 = given.uSpace;
param_313 = _e569;
let _e963 = rwRoseDay_f((&param_313));
let _e967 = max((length(_e569) - 0.7f), 0f);
return (_e957 + (((_e587 * (0.015f + (0.03f * _e959))) * _e963) * exp((_e967 * -2.2f))));
}
fn rwSetUp_f() {
var c_6: vec3<f32>;
var phi_5557_: i32;
var phi_5558_: f32;
var phi_710_: bool;
var phi_5559_: i32;
let _e450 = given.uDrone;
let _e452 = given.uPad;
let _e454 = given.uTexture;
let _e456 = given.uPhrase;
rwKindAt = array<f32, 5>(_e450, _e452, _e454, _e456, 0f);
phi_5557_ = 0i;
loop {
let _e459 = phi_5557_;
if (_e459 < 5i) {
let _e463 = given.uKind[_e459];
c_6 = _e463;
let _e465 = c_6[0u];
let _e467 = c_6[1u];
let _e469 = c_6[2u];
let _e474 = (_e463 / vec3(max(max(_e465, max(_e467, _e469)), 0.05f)));
let _e476 = (_e474 * (_e474 * _e474));
c_6 = _e476;
rwPot[_e459] = ((_e476 * 0.42f) / vec3((0.4f + (0.75f * dot(_e476, vec3<f32>(0.3f, 0.5f, 0.2f))))));
continue;
} else {
break;
}
continuing {
phi_5557_ = (_e459 + 1i);
}
}
let _e486 = given.uEnergy;
rwGain = (0.6f + (0.9f * _e486));
let _e491 = given.uOwn[5i];
rwFall = max(_e491, 0f);
rwHang = max(-(_e491), 0f);
let _e497 = given.uOwn[1i];
let _e498 = (_e497 != 0f);
if _e498 {
let _e499 = (_e497 > 0f);
rwNp = floor((10.5f + (_e497 * select(4f, 8f, _e499))));
let _e504 = rwNp;
rwSa = (6.2831855f / _e504);
if _e499 {
phi_5558_ = (-1.2f * _e497);
} else {
phi_5558_ = (-0.4f * _e497);
}
let _e509 = phi_5558_;
let _e511 = twHalf;
twHalf = (_e511 * exp2(_e509));
}
let _e515 = given.uOwn[2i];
let _e516 = (_e515 != 0f);
if _e516 {
rwFine = exp2((_e515 * 0.7f));
}
phi_710_ = _e498;
if !(_e498) {
phi_710_ = _e516;
}
let _e521 = phi_710_;
if _e521 {
let _e524 = twHalf;
let _e527 = twRo;
twRo = (_e527 * min((1f + min(_e515, 0f)), (_e524 * 7.142857f)));
}
let _e531 = given.uOwn[3i];
if (_e531 > 0f) {
let _e533 = rwBlue;
let _e535 = rwPot[0i];
let _e537 = vec3(_e531);
rwBlue = mix(_e533, (_e535 * 0.6f), _e537);
let _e539 = rwRuby;
let _e541 = rwPot[1i];
rwRuby = mix(_e539, _e541, _e537);
let _e543 = rwHorn;
let _e545 = rwPot[3i];
rwHorn = mix(_e543, (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e545 * 1.1f)), _e537);
let _e549 = rwGold;
let _e551 = rwPot[4i];
rwGold = mix(_e549, (_e551 * 1.4f), _e537);
}
if (_e531 < 0f) {
let _e556 = rwBlue;
let _e557 = vec3((-0.9f * _e531));
rwBlue = mix(_e556, vec3<f32>(0.42f, 0.5f, 0.54f), _e557);
let _e559 = rwRuby;
rwRuby = mix(_e559, vec3<f32>(0.6f, 0.55f, 0.46f), _e557);
let _e561 = rwGold;
rwGold = mix(_e561, vec3<f32>(0.7f, 0.56f, 0.34f), _e557);
phi_5559_ = 0i;
loop {
let _e564 = phi_5559_;
if (_e564 < 5i) {
let _e567 = rwPot[_e564];
let _e568 = rwPot[_e564];
rwPot[_e564] = mix(_e567, (vec3<f32>(0.34f, 0.34f, 0.34f) + (_e568 * 0.35f)), _e557);
continue;
} else {
break;
}
continuing {
phi_5559_ = (_e564 + 1i);
}
}
}
let _e575 = given.uOwn[4i];
if (_e575 > 0f) {
let _e577 = rwCool;
rwCool = mix((_e577 * exp2((6f * _e575))), vec3<f32>(0.46f, 0.43f, 0.38f), vec3((0.6f * _e575)));
}
if (_e575 < 0f) {
let _e585 = rwCool;
rwCool = mix(_e585, vec3<f32>(0.1f, 0.046f, 0.017f), vec3(-(_e575)));
}
return;
}
fn render_f(p_23: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_314: vec2<f32>;
var param_315: vec2<f32>;
var param_316: vec3<f32>;
var phi_5780_: vec3<f32>;
rwSetUp_f();
let _e453 = given.uVar;
if (_e453 < 0.5f) {
let _e455 = (*p_23);
param_314 = _e455;
let _e456 = rwRose_f((&param_314));
phi_5780_ = _e456;
} else {
let _e457 = (*p_23);
param_315 = _e457;
let _e458 = twRoom_f((&param_315));
phi_5780_ = _e458;
}
let _e460 = phi_5780_;
let _e462 = given.uTone;
param_316 = (_e460 * (2.3f + (0.8f * _e462)));
let _e466 = screenOf_f((&param_316));
let _e467 = min(_e466, vec3<f32>(1f, 1f, 1f));
return mix(_e467, ((_e467 * _e467) * (vec3<f32>(3f, 3f, 3f) - (_e467 * 2f))), vec3<f32>(0.65f, 0.65f, 0.65f));
}
fn worldStand_f(p_24: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_317: f32;
var phi_5781_: f32;
let _e452 = given.uStand[0u];
param_317 = _e452;
let _e453 = rot_f((&param_317));
let _e454 = (*p_24);
(*p_24) = (_e453 * _e454);
let _e458 = given.uBend[0u];
if (_e458 > 1.5f) {
let _e460 = (6.2831855f / _e458);
let _e461 = (*p_24);
let _e462 = length(_e461);
if (_e462 > 0.00001f) {
let _e465 = (*p_24)[1u];
let _e467 = (*p_24)[0u];
phi_5781_ = atan2(_e465, _e467);
} else {
phi_5781_ = 0f;
}
let _e470 = phi_5781_;
let _e477 = abs(((_e470 - (floor((_e470 / _e460)) * _e460)) - (3.1415927f / _e458)));
(*p_24) = (vec2<f32>(cos(_e477), sin(_e477)) * _e462);
}
let _e484 = given.uBend[1u];
let _e486 = (*p_24);
let _e487 = (*p_24);
let _e492 = (*p_24);
(*p_24) = (_e492 * max(0.2f, (1f + ((0.55f * _e484) * dot(_e486, _e487)))));
let _e496 = given.uBend[2u];
let _e499 = (*p_24)[1u];
let _e502 = given.uTime;
let _e506 = (*p_24)[1u];
let _e514 = (*p_24)[0u];
let _e519 = (*p_24)[0u];
let _e528 = (*p_24);
(*p_24) = (_e528 + (vec2<f32>((sin(((_e499 * 9f) + (_e502 * 0.53f))) + (0.6f * sin(((_e506 * 21f) - (_e502 * 0.71f))))), (sin(((_e514 * 8f) - (_e502 * 0.47f))) + (0.6f * sin(((_e519 * 19f) + (_e502 * 0.67f)))))) * (0.02f * _e496)));
let _e530 = (*p_24);
let _e533 = given.uStand[3u];
let _e537 = given.uStand;
return ((_e530 / vec2(_e533)) + _e537.yz);
}
fn main_1() {
var param_318: vec2<f32>;
var param_319: vec2<f32>;
var param_320: vec3<f32>;
var param_321: vec2<f32>;
var param_322: vec3<f32>;
var param_323: f32;
var param_324: vec3<f32>;
var param_325: vec2<f32>;
var phi_5552_: vec2<f32>;
var phi_5553_: vec3<f32>;
rwNp = 10f;
rwSa = 0.62831855f;
rwBlue = vec3<f32>(0.012f, 0.055f, 0.42f);
rwRuby = vec3<f32>(0.46f, 0.008f, 0.02f);
rwHorn = vec3<f32>(0.66f, 0.66f, 0.5f);
rwGold = vec3<f32>(0.72f, 0.33f, 0.03f);
rwCool = vec3<f32>(0.0064f, 0.0056f, 0.0054f);
rwOut = 0f;
twHalf = 0.165f;
twRo = 0.118f;
rwFine = 1f;
let _e457 = gl_FragCoord_1[0u];
let _e460 = given.uRes[1u];
let _e462 = gl_FragCoord_1[1u];
let _e464 = gl_FragCoord_1;
let _e469 = vec4<f32>(_e457, (_e460 - _e462), _e464.z, _e464.w).xy;
let _e471 = given.uRes;
let _e475 = ((_e469 - (_e471 * 0.5f)) / vec2(_e460));
let _e477 = given.uSize;
let _e480 = (_e475 / vec2((0.5f + _e477)));
let _e482 = given.uWorld;
let _e483 = (_e482 > 0.5f);
phi_5552_ = _e480;
if _e483 {
param_318 = _e480;
let _e484 = worldStand_f((&param_318));
phi_5552_ = _e484;
}
let _e486 = phi_5552_;
param_319 = _e486;
let _e487 = render_f((&param_319));
let _e488 = max(_e487, vec3<f32>(0f, 0f, 0f));
phi_5553_ = _e488;
if _e483 {
param_320 = _e488;
param_321 = _e475;
let _e489 = worldColour_f((&param_320), (&param_321));
phi_5553_ = _e489;
}
let _e491 = phi_5553_;
param_322 = _e491;
let _e493 = given.uHue;
param_323 = _e493;
let _e494 = hueShift_f((&param_322), (&param_323));
param_324 = _e494;
let _e495 = grade_f((&param_324));
let _e497 = given.uTime;
param_325 = (_e469 + vec2((fract(_e497) * 91.7f)));
let _e502 = hash21_f((&param_325));
let _e507 = clamp((_e495 + vec3(((_e502 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e507.x, _e507.y, _e507.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
