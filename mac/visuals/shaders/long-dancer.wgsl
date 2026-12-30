struct LdSkin {
f: f32,
arc: f32,
v: f32,
z: f32,
off: f32,
slant: f32,
n: vec3<f32>,
t: vec3<f32>,
at: vec3<f32>,
}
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
var<private> ldStone: vec4<f32>;
var<private> ldJoint: f32;
var<private> ldTone: f32;
var<private> ldWorn: f32;
var<private> ldFade: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> ldFrom: f32;
var<private> ldTo: f32;
var<private> ldJoltAt: f32;
var<private> ldHigh: f32;
var<private> ldUp: f32;
var<private> ldJolt: f32;
var<private> ldO: vec2<f32>;
var<private> ldE: vec2<f32>;
var<private> ldC: f32;
var<private> ldB: f32;
var<private> ldN: vec2<f32>;
var<private> ldA: f32;
var<private> ldRoot: f32;
var<private> ldPh: f32;
var<private> ldAlong: f32;
var<private> ldEye: vec3<f32>;
var<private> ldF: vec3<f32>;
var<private> ldFoc: f32;
var<private> ldU: vec3<f32>;
var<private> ldHit1_: vec2<f32>;
var<private> ldHit2_: vec2<f32>;
var<private> ldMan: vec4<f32>;
var<private> ldVeil: f32;
var<private> ldShade: f32;
var<private> ldR: f32;
var<private> ldFlip: f32;
var<private> ldPx: f32;
var<private> ldG: vec2<f32>;
var<private> ldSmoke: f32;
var<private> ldFocus: f32;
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
var phi_6039_: bool;
let _e462 = given.uCalm;
let _e463 = (_e462 <= 0f);
phi_6039_ = _e463;
if _e463 {
let _e465 = given.uPull;
phi_6039_ = (_e465 <= 0f);
}
let _e468 = phi_6039_;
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
var phi_6342_: f32;
var phi_6343_: vec3<f32>;
var phi_6344_: f32;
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
phi_6342_ = _e482;
if (_e485 > 0f) {
let _e487 = (*c_5);
(*c_5) = max((_e487 + vec3((_e485 * (1f - (2f * min(_e482, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e495 = (*c_5);
param_3 = _e495;
let _e496 = worldLight_f((&param_3));
phi_6342_ = _e496;
}
let _e498 = phi_6342_;
let _e500 = given.uToned;
if (_e500 > 0f) {
let _e502 = clamp(_e498, 0f, 1f);
if (_e502 < 0.5f) {
let _e506 = given.uTones[0i];
let _e509 = given.uTones[1i];
phi_6343_ = mix(_e506, _e509, vec3(smoothstep(0f, 0.5f, _e502)));
} else {
let _e515 = given.uTones[1i];
let _e518 = given.uTones[2i];
phi_6343_ = mix(_e515, _e518, vec3(smoothstep(0.5f, 1f, _e502)));
}
let _e523 = phi_6343_;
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
phi_6344_ = mix(1f, (1f - _e548), -(_e550));
} else {
phi_6344_ = mix(1f, _e548, _e550);
}
let _e557 = phi_6344_;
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
fn ldLay_f(col: ptr<function, vec3<f32>>, man: ptr<function, vec3<f32>>, there: ptr<function, f32>, pass_: ptr<function, array<vec4<f32>, 2>>) -> vec3<f32> {
var phi_2149_: bool;
var phi_6294_: vec3<f32>;
let _e462 = ldMan[3u];
let _e464 = ldHit2_[1u];
if (_e462 >= _e464) {
let _e466 = (*col);
let _e467 = (*man);
let _e468 = (*there);
(*col) = mix(_e466, _e467, vec3(_e468));
}
let _e471 = (*col);
let _e474 = (*pass_)[1i][3u];
let _e478 = (*pass_)[1i];
(*col) = ((_e471 * (1f - _e474)) + _e478.xyz);
let _e481 = ldMan[3u];
let _e483 = ldHit1_[1u];
let _e484 = (_e481 >= _e483);
phi_2149_ = _e484;
if _e484 {
let _e485 = ldMan[3u];
let _e486 = ldHit2_[1u];
phi_2149_ = (_e485 < _e486);
}
let _e489 = phi_2149_;
if _e489 {
let _e490 = (*col);
let _e491 = (*man);
let _e492 = (*there);
(*col) = mix(_e490, _e491, vec3(_e492));
}
let _e495 = (*col);
let _e498 = (*pass_)[0i][3u];
let _e502 = (*pass_)[0i];
(*col) = ((_e495 * (1f - _e498)) + _e502.xyz);
let _e505 = ldMan[3u];
let _e506 = ldHit1_[1u];
if (_e505 < _e506) {
let _e508 = (*col);
let _e509 = (*man);
let _e510 = (*there);
phi_6294_ = mix(_e508, _e509, vec3(_e510));
} else {
let _e513 = (*col);
phi_6294_ = _e513;
}
let _e515 = phi_6294_;
return _e515;
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e458 = (*n);
return fract((sin((_e458 * 127.1f)) * 43758.547f));
}
fn ldS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e460 = (*x);
let _e461 = (*a);
let _e463 = (*b);
let _e464 = (*a);
(*x) = clamp(((_e460 - _e461) / (_e463 - _e464)), 0f, 1f);
let _e468 = (*x);
let _e469 = (*x);
let _e471 = (*x);
return ((_e468 * _e469) * (3f - (2f * _e471)));
}
fn ldBell_f(x_1: ptr<function, f32>) -> f32 {
let _e458 = (*x_1);
let _e460 = (*x_1);
return exp((-(_e458) * _e460));
}
fn ldDoorOn_f(k: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
let _e462 = (*k);
param_5 = ((_e462 - (floor((_e462 / 37f)) * 37f)) + 3f);
let _e468 = hash11_f((&param_5));
param_6 = 0.15f;
param_7 = 0.6f;
param_8 = _e468;
let _e469 = ldS_f((&param_6), (&param_7), (&param_8));
return (0.3f + (0.7f * _e469));
}
fn ldDoors_f(t: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
var param_9: f32;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
let _e466 = (*w);
let _e469 = (0.8f + (0.4f * max(_e466, 0f)));
let _e470 = (*t);
let _e473 = floor(((_e470 * 0.21739131f) - 0.5f));
param_9 = _e473;
let _e474 = ldDoorOn_f((&param_9));
let _e475 = (*t);
param_10 = ((_e475 - ((_e473 + 0.5f) * 4.6f)) / _e469);
let _e480 = ldBell_f((&param_10));
param_11 = (_e473 + 1f);
let _e483 = ldDoorOn_f((&param_11));
let _e484 = (*t);
param_12 = ((_e484 - ((_e473 + 1.5f) * 4.6f)) / _e469);
let _e489 = ldBell_f((&param_12));
let _e492 = (*w);
let _e494 = (*w);
param_13 = -0.2f;
param_14 = 0.5f;
let _e498 = (*w);
param_15 = _e498;
let _e499 = ldS_f((&param_13), (&param_14), (&param_15));
return ((((_e474 * _e480) + (_e483 * _e489)) / (1f + ((0.1f * _e492) * _e494))) * _e499);
}
fn ldLv_f(k_1: ptr<function, i32>) -> f32 {
var phi_6214_: f32;
var phi_6215_: f32;
var phi_6216_: f32;
var phi_6217_: f32;
let _e458 = (*k_1);
if (_e458 == 0i) {
let _e461 = given.uDrone;
phi_6217_ = _e461;
} else {
let _e462 = (*k_1);
if (_e462 == 1i) {
let _e465 = given.uPad;
phi_6216_ = _e465;
} else {
let _e466 = (*k_1);
if (_e466 == 2i) {
let _e469 = given.uTexture;
phi_6215_ = _e469;
} else {
let _e470 = (*k_1);
if (_e470 == 3i) {
let _e473 = given.uPhrase;
phi_6214_ = _e473;
} else {
let _e475 = given.uHits;
phi_6214_ = clamp(_e475, 0f, 1f);
}
let _e478 = phi_6214_;
phi_6215_ = _e478;
}
let _e480 = phi_6215_;
phi_6216_ = _e480;
}
let _e482 = phi_6216_;
phi_6217_ = _e482;
}
let _e484 = phi_6217_;
return _e484;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e463 = (*p_2);
let _e464 = floor(_e463);
let _e465 = (*p_2);
let _e466 = fract(_e465);
f = ((_e466 * _e466) * (vec2<f32>(3f, 3f) - (_e466 * 2f)));
param_16 = _e464;
let _e471 = hash21_f((&param_16));
param_17 = (_e464 + vec2<f32>(1f, 0f));
let _e473 = hash21_f((&param_17));
let _e475 = f[0u];
param_18 = (_e464 + vec2<f32>(0f, 1f));
let _e478 = hash21_f((&param_18));
param_19 = (_e464 + vec2<f32>(1f, 1f));
let _e480 = hash21_f((&param_19));
let _e481 = f[0u];
let _e484 = f[1u];
return mix(mix(_e471, _e473, _e475), mix(_e478, _e480, _e481), _e484);
}
fn ldEdge_f(e: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
var param_20: f32;
var param_21: f32;
var param_22: f32;
let _e462 = (*e);
param_20 = -(_e462);
let _e464 = (*e);
param_21 = _e464;
let _e465 = (*x_2);
param_22 = _e465;
let _e466 = ldS_f((&param_20), (&param_21), (&param_22));
return _e466;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_422_: bool;
var phi_429_: bool;
var phi_436_: bool;
let _e459 = (*uv)[0u];
let _e460 = (_e459 < 0f);
phi_422_ = _e460;
if !(_e460) {
let _e462 = (*uv)[0u];
phi_422_ = (_e462 > 1f);
}
let _e465 = phi_422_;
phi_429_ = _e465;
if !(_e465) {
let _e468 = (*uv)[1u];
phi_429_ = (_e468 < 0f);
}
let _e471 = phi_429_;
phi_436_ = _e471;
if !(_e471) {
let _e474 = (*uv)[1u];
phi_436_ = (_e474 > 1f);
}
let _e477 = phi_436_;
if _e477 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e478 = (*uv);
let _e479 = textureSample(uMapT, uMapS, _e478);
return _e479;
}
fn ldU01_f(f_1: ptr<function, f32>) -> f32 {
let _e458 = (*f_1);
let _e459 = ldFrom;
let _e461 = ldTo;
let _e462 = ldFrom;
return clamp(((_e458 - _e459) / (_e461 - _e462)), 0f, 1f);
}
fn ldSound_f(f_2: ptr<function, f32>) -> vec3<f32> {
var param_23: f32;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e462 = (*f_2);
param_23 = _e462;
let _e463 = ldU01_f((&param_23));
param_24 = vec2<f32>(_e463, 0.2f);
let _e465 = piece_f((&param_24));
param_25 = vec2<f32>(_e463, 0.5f);
let _e468 = piece_f((&param_25));
param_26 = vec2<f32>(_e463, 0.8f);
let _e472 = piece_f((&param_26));
return (((_e465.xyz + _e468.xyz) + _e472.xyz) * 0.6f);
}
fn ldCloth_f(k_2: ptr<function, LdSkin>, dusk: ptr<function, vec3<f32>>, lamps: ptr<function, f32>) -> vec4<f32> {
var sound: vec3<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: vec2<f32>;
var n_1: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: i32;
var sq: vec2<f32>;
var si: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: i32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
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
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var phi_6295_: f32;
var phi_6296_: f32;
var phi_6298_: vec3<f32>;
var phi_6299_: vec3<f32>;
let _e507 = (*k_2).arc;
let _e508 = (_e507 * 2.5f);
let _e510 = floor((_e508 + 0.5f));
let _e511 = (_e508 - _e510);
let _e513 = (*k_2).f;
param_27 = _e513;
let _e514 = ldSound_f((&param_27));
sound = _e514;
let _e516 = sound[0u];
let _e518 = sound[1u];
let _e520 = sound[2u];
let _e523 = ldPx;
let _e525 = (*k_2).z;
let _e527 = ldFoc;
let _e531 = (*k_2).slant;
param_28 = 0.5f;
param_29 = 0.12f;
param_30 = ((((_e523 * _e525) / _e527) * 2.5f) / max(_e531, 0.2f));
let _e534 = ldS_f((&param_28), (&param_29), (&param_30));
let _e535 = (6.2831855f * _e511);
let _e538 = (0.5f - (0.5f * cos(_e535)));
param_31 = (_e511 * 11f);
let _e540 = ldBell_f((&param_31));
let _e541 = (_e540 * _e534);
let _e542 = clamp(max(_e516, max(_e518, _e520)), 0f, 1f);
let _e546 = given.uTime;
let _e548 = (*k_2).f;
let _e556 = (((1f + (0.14f * _e542)) + (0.03f * sin(((_e546 * 0.5f) + _e548)))) * (1f - ((0.1f * _e534) * _e538)));
let _e559 = given.uOwn[7i];
let _e561 = max(-(_e559), 0f);
let _e562 = (_e561 > 0f);
phi_6295_ = _e556;
if _e562 {
let _e566 = (*k_2).n[1u];
phi_6295_ = (_e556 * (1f + (((0.46f * _e561) * clamp(((_e566 * 1.7f) - 0.25f), 0f, 1f)) * (0.3f + (0.7f * abs(((2f * fract((_e507 * 1.25f))) - 1f)))))));
}
let _e582 = phi_6295_;
let _e583 = ldPx;
let _e584 = ldR;
let _e585 = ldFoc;
let _e587 = (*k_2).z;
let _e589 = (_e583 / ((_e584 * _e585) / _e587));
let _e592 = (*k_2).off;
param_32 = (_e589 * 1.2f);
param_33 = (_e582 - _e592);
let _e594 = ldEdge_f((&param_32), (&param_33));
let _e596 = (*k_2).v;
let _e598 = clamp((_e596 / _e582), -1f, 1f);
let _e600 = (1f - (_e598 * _e598));
param_34 = vec2<f32>((_e507 * 4.25f), ((_e598 * 3f) + (_e510 * 3.7f)));
let _e606 = noise_f((&param_34));
let _e609 = (*k_2).n;
let _e611 = (*k_2).t;
let _e620 = normalize((_e609 + ((_e611 * ((0.75f * sin(_e535)) + ((0.9f * (_e606 - 0.5f)) * _e538))) * _e534)));
n_1 = _e620;
let _e621 = (_e507 * 0.2777778f);
let _e623 = (fract(_e621) * 9f);
let _e626 = given.uOwn[1i];
let _e628 = clamp(-(_e626), 0f, 1f);
let _e629 = clamp(_e626, 0f, 1f);
let _e630 = floor(_e621);
let _e635 = i32((_e630 - (floor((_e630 / 5f)) * 5f)));
param_35 = 0.06f;
param_36 = (1.5f - abs((_e623 - 6f)));
let _e639 = ldEdge_f((&param_35), (&param_36));
param_37 = 0.06f;
param_38 = (0.2f - abs((_e623 - 8.3f)));
let _e643 = ldEdge_f((&param_37), (&param_38));
let _e651 = given.uKind[_e635];
let _e653 = (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e651 * 0.8f));
let _e654 = vec3(_e628);
let _e656 = vec3(_e629);
param_39 = _e635;
let _e663 = ldLv_f((&param_39));
let _e668 = mix(mix(mix(mix(vec3<f32>(0.66f, 0.58f, 0.45f), vec3<f32>(0.8f, 0.75f, 0.64f), vec3(clamp(_e606, 0f, 1f))), vec3<f32>(0.045f, 0.085f, 0.22f), _e654), vec3<f32>(0.5f, 0.06f, 0.035f), _e656), ((_e653 * _e653) * (0.75f + (0.35f * (_e628 + _e629)))), vec3(((_e639 + (0.8f * _e643)) * (0.6f + (0.35f * _e663)))));
let _e669 = max(_e559, 0f);
phi_6298_ = _e668;
if (_e669 > 0f) {
sq = vec2<f32>((_e507 * 2.75f), (asin(_e598) * 1.6f));
let _e676 = sq[0u];
let _e677 = floor(_e676);
let _e684 = sq[1u];
sq[1u] = (_e684 + (0.5f * (_e677 - (floor((_e677 / 2f)) * 2f))));
let _e686 = sq;
si = floor(_e686);
let _e691 = length(((fract(_e686) - vec2<f32>(0f, 0.5f)) * vec2<f32>(0.62f, 1.05f)));
param_40 = 0.62f;
param_41 = 0.52f;
param_42 = _e691;
let _e692 = ldS_f((&param_40), (&param_41), (&param_42));
let _e694 = si[0u];
let _e700 = si[1u];
param_43 = vec2<f32>((_e694 - (floor((_e694 / 97f)) * 97f)), (_e700 + 20f));
let _e703 = hash21_f((&param_43));
phi_6296_ = _e703;
if (_e692 < 0.5f) {
let _e705 = si[0u];
let _e706 = (_e705 + 1f);
let _e711 = sq[1u];
let _e713 = si[0u];
param_44 = vec2<f32>((_e706 - (floor((_e706 / 97f)) * 97f)), (floor(((_e711 + 0.5f) - (_e713 - (floor((_e713 / 2f)) * 2f)))) + 20f));
let _e722 = hash21_f((&param_44));
phi_6296_ = _e722;
}
let _e724 = phi_6296_;
let _e726 = i32((_e724 * 4.99f));
let _e729 = given.uKind[_e726];
let _e731 = (vec3<f32>(0.06f, 0.06f, 0.06f) + (_e729 * 0.9f));
param_45 = _e726;
let _e733 = ldLv_f((&param_45));
param_46 = 0.1f;
param_47 = 0.5f;
param_48 = _e691;
let _e742 = ldS_f((&param_46), (&param_47), (&param_48));
param_49 = ((_e691 - 0.57f) * 14f);
let _e749 = ldBell_f((&param_49));
let _e755 = given.uKind[0i];
phi_6298_ = mix(_e668, mix((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e755 * 0.3f)), (((((_e731 * _e731) * (0.8f + (0.6f * _e733))) * (0.55f + (0.5f * fract((_e724 * 7f))))) + vec3(((0.12f * _e742) * _e692))) * (1f - (0.55f * _e749))), vec3(_e534)), vec3(_e669));
}
let _e763 = phi_6298_;
phi_6299_ = _e763;
if _e562 {
let _e766 = given.uKind[3i];
let _e768 = (vec3<f32>(0.1f, 0.1f, 0.1f) + (_e766 * 0.85f));
param_50 = 0.86f;
param_51 = 0.98f;
let _e770 = (*k_2).off;
param_52 = _e770;
let _e771 = ldS_f((&param_50), (&param_51), (&param_52));
phi_6299_ = mix(_e763, (_e768 * _e768), vec3((_e561 * _e771)));
}
let _e776 = phi_6299_;
let _e777 = (*k_2).n;
let _e781 = (*k_2).t[2u];
let _e784 = (*k_2).t[0u];
param_53 = (_e589 * 1.8000001f);
param_54 = (0.15f - abs(dot(_e777.xz, normalize((vec2<f32>(_e781, -(_e784)) + vec2<f32>(0.0001f, 0.0001f))))));
let _e795 = ldEdge_f((&param_53), (&param_54));
param_55 = 0f;
param_56 = 0.2f;
let _e799 = (*k_2).n[1u];
param_57 = _e799;
let _e800 = ldS_f((&param_55), (&param_56), (&param_57));
let _e803 = mix(_e776, mix(mix(vec3<f32>(0.34f, 0.07f, 0.05f), vec3<f32>(0.8f, 0.78f, 0.72f), _e654), vec3<f32>(0.75f, 0.5f, 0.12f), _e656), vec3(((0.85f * _e795) * _e800)));
let _e805 = (*k_2).at;
let _e807 = ldE;
let _e809 = (*k_2).at;
let _e811 = ldN;
param_58 = dot(_e805.xz, _e807);
param_59 = (dot(_e809.xz, _e811) - -12.6f);
let _e814 = ldDoors_f((&param_58), (&param_59));
let _e815 = (*lamps);
let _e816 = (_e814 * _e815);
let _e818 = ldN[0u];
let _e821 = ldN[1u];
let _e824 = normalize(vec3<f32>(-(_e818), -0.2f, -(_e821)));
let _e825 = ldEye;
let _e826 = (*k_2).at;
let _e828 = normalize((_e825 - _e826));
let _e829 = dot(_e620, _e824);
let _e830 = (*dusk);
param_60 = -0.3f;
param_61 = 1f;
let _e832 = n_1[1u];
param_62 = _e832;
let _e833 = ldS_f((&param_60), (&param_61), (&param_62));
let _e844 = (*lamps);
let _e856 = (*dusk);
let _e870 = given.uTone;
let _e878 = given.uPad;
let _e882 = given.uMic;
let _e899 = given.uEnergy;
let _e910 = given.uHits;
let _e912 = (*k_2).f;
let _e913 = ldJoltAt;
param_63 = ((_e912 - _e913) * 0.7f);
let _e916 = ldBell_f((&param_63));
let _e919 = given.uCue;
let _e921 = (*k_2).f;
param_64 = ((_e921 + 1f) * 0.3f);
let _e924 = ldBell_f((&param_64));
let _e931 = given.uKeys;
param_65 = (_e510 - (floor((_e510 / 53f)) * 53f));
let _e938 = hash11_f((&param_65));
param_66 = 0.6f;
param_67 = 0.9f;
param_68 = _e938;
let _e939 = ldS_f((&param_66), (&param_67), (&param_68));
let _e941 = (((((((_e803 * ((_e830 * (0.28f + (1.75f * _e833))) + (vec3<f32>(1.55f, 0.6f, 0.16f) * ((_e816 * ((2.4f * max(_e829, 0f)) + (0.3f * clamp((0.6f + _e829), 0f, 1f)))) + (_e844 * 0.07f))))) * ((1f - (0.22f * _e541)) - ((0.18f * _e538) * _e534))) + (((_e856 * 0.5f) * pow(clamp(dot(_e620, normalize((_e828 + vec3<f32>(0f, 1f, 0.25f)))), 0f, 1f), 14f)) + ((vec3<f32>(0.6975f, 0.27f, 0.072f) * _e816) * pow(clamp(dot(_e620, normalize((_e828 + _e824))), 0f, 1f), mix(6f, 18f, _e870))))) + ((((_e803 * vec3<f32>(1f, 0.6f, 0.28f)) * ((0.02f + (0.2f * _e878)) + (0.2f * _e882))) * (0.25f + (0.75f * _e600))) * (1f - (0.5f * _e541)))) + (((_e803 * ((vec3<f32>(0.55f, 0.36f, 0.2f) * _e542) + ((_e514 * 0.45f) * _e514))) * (0.12f + (0.5f * _e899))) * (0.2f + (0.8f * _e600)))) + (((_e803 + vec3<f32>(0.1f, 0.1f, 0.1f)) * vec3<f32>(1f, 0.72f, 0.42f)) * (((0.9f * _e910) * _e916) + ((0.4f * _e919) * _e924)))) + ((((vec3<f32>(1f, 0.85f, 0.6f) * _e541) * _e931) * 0.8f) * _e939));
return (vec4<f32>(_e941.x, _e941.y, _e941.z, 1f) * _e594);
}
fn ldPro_f(P: ptr<function, vec3<f32>>) -> vec3<f32> {
var r_1: vec3<f32>;
let _e459 = (*P);
let _e460 = ldEye;
let _e461 = (_e459 - _e460);
r_1 = _e461;
let _e462 = ldF;
let _e463 = dot(_e461, _e462);
let _e464 = ldFoc;
let _e466 = r_1[0u];
let _e467 = ldU;
let _e473 = ((vec2<f32>(_e466, dot(_e461, _e467)) * _e464) / vec2(max(_e463, 0.2f)));
return vec3<f32>(_e473.x, _e473.y, _e463);
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e458 = (*x_3);
let _e460 = (clamp(_e458, 0f, 1f) * 15f);
let _e462 = i32(floor(_e460));
let _e465 = given.uBands[_e462];
let _e470 = given.uBands[min((_e462 + 1i), 15i)];
return mix(_e465, _e470, fract(_e460));
}
fn ldPoint_f(f_3: ptr<function, f32>, s: ptr<function, f32>, c_6: ptr<function, f32>, m: ptr<function, f32>) -> vec4<f32> {
var param_69: f32;
var param_70: f32;
var g: vec2<f32>;
let _e464 = (*m);
let _e466 = (1f + (0.14f * _e464));
let _e467 = (*f_3);
let _e469 = (*f_3);
let _e470 = ldJoltAt;
let _e472 = vec2<f32>((_e467 + 1.6f), (_e469 - _e470));
let _e476 = max((vec2<f32>(1f, 1f) - ((_e472 * _e472) * vec2<f32>(0.25f, 0.8f))), vec2<f32>(0f, 0f));
let _e477 = ldHigh;
let _e478 = ldUp;
let _e479 = (*s);
let _e483 = given.uEnergy;
let _e485 = (*f_3);
param_69 = _e485;
let _e486 = ldU01_f((&param_69));
param_70 = _e486;
let _e487 = band_f((&param_70));
let _e492 = given.uPhrase;
let _e494 = ldJolt;
let _e498 = ldO;
let _e499 = ldE;
let _e500 = ldC;
let _e501 = (*f_3);
let _e503 = ldB;
let _e505 = (*s);
let _e510 = ldN;
let _e511 = ldA;
let _e513 = (*c_6);
let _e515 = (*m);
g = ((_e498 + (_e499 * ((_e500 * _e501) + ((_e503 * _e466) * _e505)))) + (_e510 * (((_e511 * _e466) * _e513) + (0.4f * _e515))));
let _e521 = g[0u];
let _e523 = g[1u];
let _e524 = ldB;
let _e525 = ldRoot;
let _e528 = (*f_3);
let _e529 = ldPh;
let _e532 = (*s);
let _e533 = ldC;
let _e534 = ldB;
let _e535 = ldRoot;
let _e538 = (*c_6);
let _e543 = ldAlong;
return vec4<f32>(_e521, (((_e477 + (_e478 * _e479)) + ((0.5f * _e483) * _e487)) + dot((_e476 * _e476), vec2<f32>((0.8f * _e492), _e494))), _e523, ((((0.5f * (_e524 + _e525)) * (_e528 + _e529)) + (_e532 * (_e533 + ((0.5f * (_e534 - _e535)) * _e538)))) - _e543));
}
fn ldSkin_f(hit: ptr<function, vec2<f32>>, pix: ptr<function, vec2<f32>>) -> LdSkin {
var P_1: vec4<f32>;
var k_3: LdSkin;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var g_1: vec2<f32>;
var S: vec3<f32>;
var param_75: vec3<f32>;
var d: vec3<f32>;
var way: vec2<f32>;
var side: vec2<f32>;
var phi_6289_: i32;
var phi_6293_: vec3<f32>;
var phi_6291_: vec2<f32>;
var phi_6292_: vec3<f32>;
var phi_6290_: vec2<f32>;
var local: vec3<f32>;
var local_1: vec2<f32>;
let _e471 = ldFlip;
let _e472 = vec3<f32>(1f, _e471, 1f);
P_1 = vec4<f32>(0f, 0f, 0f, 0f);
let _e474 = (*hit)[0u];
k_3.f = _e474;
phi_6289_ = 0i;
phi_6293_ = vec3<f32>(0f, 0f, 0f);
phi_6291_ = vec2<f32>(1f, 0f);
loop {
let _e477 = phi_6289_;
let _e479 = phi_6293_;
let _e481 = phi_6291_;
phi_6292_ = _e479;
phi_6290_ = _e481;
if (_e477 < 2i) {
let _e483 = k_3.f;
let _e484 = ldPh;
let _e485 = (_e483 + _e484);
let _e486 = sin(_e485);
let _e487 = cos(_e485);
let _e488 = k_3.f;
let _e490 = ((0.37f * _e488) + 0.7f);
let _e491 = sin(_e490);
let _e493 = (1f + (0.14f * _e491));
let _e494 = cos(_e490);
let _e495 = k_3.f;
param_71 = _e495;
param_72 = _e486;
param_73 = _e487;
param_74 = _e491;
let _e496 = ldPoint_f((&param_71), (&param_72), (&param_73), (&param_74));
P_1 = _e496;
let _e497 = ldE;
let _e498 = ldC;
let _e499 = ldB;
let _e507 = ldN;
let _e508 = ldA;
let _e512 = ldA;
g_1 = ((_e497 * (_e498 + (_e499 * ((_e493 * _e487) + ((0.052f * _e494) * _e486))))) + (_e507 * (((((0.052f * _e508) * _e494) * _e487) - ((_e512 * _e493) * _e486)) + (0.148f * _e494))));
let _e521 = g_1[0u];
let _e522 = ldUp;
let _e525 = g_1[1u];
let _e526 = vec3<f32>(_e521, (_e522 * _e487), _e525);
param_75 = (_e496.xyz * _e472);
let _e529 = ldPro_f((&param_75));
S = _e529;
let _e530 = (_e526 * _e472);
d = _e530;
let _e531 = ldFoc;
let _e533 = d[0u];
let _e534 = ldU;
let _e538 = _e529.xy;
let _e539 = ldF;
let _e544 = S[2u];
let _e547 = (((vec2<f32>(_e533, dot(_e530, _e534)) * _e531) - (_e538 * dot(_e530, _e539))) / vec2(max(_e544, 0.2f)));
local = _e526;
local_1 = _e547;
if (_e477 == 1i) {
phi_6292_ = _e526;
phi_6290_ = _e547;
break;
}
let _e549 = k_3.f;
let _e550 = (*pix);
let _e556 = ldFoc;
let _e557 = S[2u];
let _e566 = (*hit)[0u];
let _e568 = (*hit)[0u];
k_3.f = clamp((_e549 + (dot((_e550 - _e538), _e547) / ((dot(_e547, _e547) + ((0.015f * dot(_e526, _e526)) * pow((_e556 / max(_e557, 0.2f)), 2f))) + 0.000001f))), (_e566 - 0.5f), (_e568 + 0.5f));
continue;
} else {
break;
}
continuing {
phi_6289_ = (_e477 + 1i);
let _e653 = local;
phi_6293_ = _e653;
let _e656 = local_1;
phi_6291_ = _e656;
}
}
let _e573 = phi_6292_;
let _e575 = phi_6290_;
let _e577 = max(length(_e575), 0.0001f);
let _e578 = ldFoc;
let _e580 = S[2u];
let _e582 = (_e578 / max(_e580, 0.2f));
let _e583 = ldR;
let _e584 = (_e583 * _e582);
let _e586 = (_e575 / vec2(_e577));
way = _e586;
let _e588 = way[1u];
let _e591 = way[0u];
let _e592 = vec2<f32>(-(_e588), _e591);
side = _e592;
let _e593 = (*pix);
let _e594 = S;
let _e596 = (_e593 - _e594.xy);
let _e597 = S[2u];
k_3.z = _e597;
k_3.v = (dot(_e596, _e592) / _e584);
k_3.off = (length(_e596) / _e584);
let _e606 = max(length(_e573), 0.0001f);
k_3.t = (_e573 / vec3(_e606));
k_3.slant = (_e577 / (_e606 * _e582));
let _e614 = P_1[3u];
let _e616 = k_3.slant;
k_3.arc = (_e614 + (dot(_e596, _e586) / (_e582 * max(_e616, 0.45f))));
let _e622 = P_1;
k_3.at = _e622.xyz;
let _e626 = side[0u];
let _e628 = k_3.v;
let _e630 = ldU;
let _e632 = side[1u];
let _e634 = k_3.v;
let _e637 = ldF;
let _e638 = k_3.v;
let _e639 = k_3.v;
k_3.n = normalize((((vec3<f32>(_e626, 0f, 0f) * _e628) + ((_e630 * _e632) * _e634)) - (_e637 * (sqrt(max((1f - (_e638 * _e639)), 0f)) + 0.02f))));
let _e649 = k_3;
return _e649;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e458 = (*a_1);
let _e459 = cos(_e458);
let _e460 = (*a_1);
let _e461 = sin(_e460);
return mat2x2<f32>(vec2<f32>(_e459, -(_e461)), vec2<f32>(_e461, _e459));
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_76: vec2<f32>;
var param_77: f32;
var phi_6213_: f32;
var phi_6212_: f32;
var phi_6211_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
phi_6213_ = 0.5f;
phi_6212_ = 0f;
phi_6211_ = 0i;
loop {
let _e461 = phi_6213_;
let _e463 = phi_6212_;
let _e465 = phi_6211_;
local_2 = _e463;
if (_e465 < 5i) {
let _e467 = (*p_3);
param_76 = _e467;
let _e468 = noise_f((&param_76));
param_77 = 0.5f;
let _e471 = rot_f((&param_77));
let _e472 = (*p_3);
(*p_3) = (((_e471 * _e472) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_3 = (_e461 * 0.5f);
local_4 = (_e463 + (_e461 * _e468));
continue;
} else {
break;
}
continuing {
let _e482 = local_3;
phi_6213_ = _e482;
let _e485 = local_4;
phi_6212_ = _e485;
phi_6211_ = (_e465 + 1i);
}
}
let _e479 = local_2;
return _e479;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_78: vec2<f32>;
var param_79: vec2<f32>;
let _e460 = (*p_4);
param_78 = _e460;
let _e461 = hash21_f((&param_78));
let _e462 = (*p_4);
param_79 = ((_e462 + vec2(_e461)) + vec2<f32>(17.3f, 17.3f));
let _e466 = hash21_f((&param_79));
return vec2<f32>(_e461, _e466);
}
fn ldWall_f(t_1: ptr<function, f32>, y: ptr<function, f32>, soft: ptr<function, f32>, dusk_1: ptr<function, vec3<f32>>, lamps_1: ptr<function, f32>) -> vec3<f32> {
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
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
let _e487 = (*t_1);
let _e489 = floor((_e487 * 0.21739131f));
let _e490 = (*t_1);
let _e493 = (fract((_e490 * 0.21739131f)) - 0.5f);
param_80 = _e489;
let _e495 = ldDoorOn_f((&param_80));
let _e496 = (*lamps_1);
let _e497 = (_e495 * _e496);
param_81 = ((_e489 - (floor((_e489 / 37f)) * 37f)) + 11f);
let _e503 = hash11_f((&param_81));
let _e504 = (*soft);
param_82 = (0.06f + _e504);
param_83 = 0.03f;
param_84 = (abs((fract(((_e493 * 7.36f) + 0.5f)) - 0.5f)) * 0.625f);
let _e512 = ldS_f((&param_82), (&param_83), (&param_84));
let _e517 = given.uOwn[6i];
let _e521 = (*t_1);
let _e525 = (*soft);
let _e530 = (*dusk_1);
param_85 = (_e493 * 2.3f);
let _e534 = ldBell_f((&param_85));
param_86 = 3f;
param_87 = 1f;
let _e536 = (*y);
param_88 = _e536;
let _e537 = ldS_f((&param_86), (&param_87), (&param_88));
let _e540 = (*y);
param_89 = 0.3f;
param_90 = 0f;
param_91 = abs((_e540 - 2.75f));
let _e543 = ldS_f((&param_89), (&param_90), (&param_91));
let _e547 = (*dusk_1);
let _e549 = (*y);
param_92 = 0.12f;
param_93 = 0f;
param_94 = abs((_e549 - 3.02f));
let _e552 = ldS_f((&param_92), (&param_93), (&param_94));
let _e555 = abs((_e493 * 4.6f));
let _e557 = (*y);
let _e560 = (*soft);
param_95 = _e560;
param_96 = min((0.95f - _e555), (2.3f - _e557));
let _e561 = ldEdge_f((&param_95), (&param_96));
let _e562 = (*soft);
let _e564 = (*y);
param_97 = (_e562 + 0.03f);
param_98 = ((_e564 - 1.52f) + (0.05f * sin(((_e493 * 23f) + (_e503 * 9f)))));
let _e572 = ldEdge_f((&param_97), (&param_98));
param_99 = 0.02f;
param_100 = 0.05f;
param_101 = abs((_e555 - 0.32f));
let _e575 = ldS_f((&param_99), (&param_100), (&param_101));
param_102 = 2.4f;
param_103 = 0.2f;
let _e577 = (*y);
param_104 = _e577;
let _e578 = ldS_f((&param_102), (&param_103), (&param_104));
let _e587 = (*dusk_1);
return mix((((((mix(vec3<f32>(0.16f, 0.16f, 0.16f), vec3<f32>(0.7f, 0.64f, 0.55f), vec3(max(_e517, 0f))) * (0.8f + ((0.2f * sin((_e521 * 31f))) * step(_e525, 0.2f)))) * _e530) + (((vec3<f32>(0.05f, 0.02f, 0.006f) * _e497) * _e534) * _e537)) * (1f - (0.6f * _e543))) + ((_e547 * 0.3f) * _e552)), mix((((vec3<f32>(1.55f, 0.6f, 0.16f) * (0.55f + (0.9f * _e578))) * (1f - (0.7f * _e512))) * _e497), (mix(vec3<f32>(0.3f, 0.05f, 0.03f), vec3<f32>(0.04f, 0.09f, 0.2f), vec3(step(0.5f, _e503))) * (vec3(_e497) + _e587)), vec3((0.85f * (_e572 * _e575)))), vec3(_e561));
}
fn ldDusk_f(p_5: ptr<function, vec2<f32>>, ray: ptr<function, vec3<f32>>) -> vec3<f32> {
var G: vec3<f32>;
var param_105: f32;
var param_106: f32;
var seen: vec2<f32>;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: vec2<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var ph: vec2<f32>;
var param_119: vec2<f32>;
var pq: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec3<f32>;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var lg: vec2<f32>;
var L: vec3<f32>;
var param_145: vec3<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var pass_1: array<vec4<f32>, 2>;
var hit_1: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: LdSkin;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: array<vec4<f32>, 2>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var q_1: vec2<f32>;
var h_1: vec2<f32>;
var param_173: vec2<f32>;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var phi_6300_: f32;
var phi_6301_: f32;
var phi_6302_: vec2<f32>;
var phi_6304_: f32;
var phi_6303_: vec3<f32>;
var phi_6306_: vec3<f32>;
var phi_6307_: vec3<f32>;
var phi_6308_: i32;
var phi_3935_: bool;
var phi_6314_: vec3<f32>;
var phi_6313_: i32;
var local_5: vec3<f32>;
var local_6: vec3<f32>;
let _e546 = given.uOwn[0i];
let _e547 = clamp(_e546, 0f, 1f);
let _e549 = clamp(-(_e546), 0f, 1f);
let _e552 = given.uOwn[5i];
let _e554 = clamp(-(_e552), 0f, 1f);
let _e555 = clamp(_e552, 0f, 1f);
let _e563 = given.uOwn[6i];
let _e564 = max(_e563, 0f);
let _e568 = max(-(_e563), 0f);
let _e570 = (1f - _e547);
let _e572 = ((((vec3<f32>(0.075f, 0.135f, 0.29f) * (1f - (0.75f * _e547))) + (vec3<f32>(0.36f, 0.37f, 0.38f) * _e549)) + (vec3<f32>(0.84f, 0.66f, 0.43f) * _e564)) + ((vec3<f32>(0.16f, 0.12f, 0.13f) * _e568) * _e570));
let _e574 = given.uLevel;
let _e578 = given.uCue;
let _e589 = (1f - _e568);
let _e590 = (((((0.9f + (0.35f * _e574)) + (0.25f * _e578)) * ((1f + (0.5f * _e547)) - (0.5f * _e549))) * (1f - (0.85f * _e564))) * _e589);
let _e592 = (*ray)[1u];
if (_e592 < -0.01f) {
let _e595 = ldEye[1u];
let _e597 = (*ray)[1u];
phi_6300_ = (-(_e595) / _e597);
} else {
phi_6300_ = 1000f;
}
let _e600 = phi_6300_;
let _e601 = (*ray);
let _e603 = ldN;
let _e604 = dot(_e601.xz, _e603);
if (_e604 < -0.01f) {
let _e606 = ldEye;
let _e608 = ldN;
phi_6301_ = ((-12.6f - dot(_e606.xz, _e608)) / _e604);
} else {
phi_6301_ = 1000f;
}
let _e613 = phi_6301_;
let _e615 = min(min(_e600, _e613), 60f);
let _e616 = ldPx;
let _e617 = (_e616 * _e615);
let _e619 = given.uSpace;
let _e621 = (0.4f + (0.35f * _e619));
let _e622 = ldEye;
let _e623 = (*ray);
let _e625 = (_e622 + (_e623 * _e615));
G = _e625;
let _e627 = ((_e572 * 0.42f) + vec3<f32>(0.0465f, 0.018f, 0.0048f));
let _e628 = _e625.xz;
let _e629 = ldE;
let _e630 = dot(_e628, _e629);
let _e631 = ldN;
let _e633 = (dot(_e628, _e631) - -12.6f);
param_105 = _e630;
param_106 = _e633;
let _e634 = ldDoors_f((&param_105), (&param_106));
let _e637 = (_e633 / max(-(_e604), 0.05f));
let _e638 = ldWorn;
let _e641 = ldTone;
let _e644 = (((_e638 - 0.5f) * 0.7f) + ((_e641 - 0.5f) * 0.3f));
let _e646 = select(0f, 1f, (_e613 < _e600));
if (_e646 > 0.5f) {
let _e649 = G[1u];
phi_6302_ = vec2<f32>(_e630, _e649);
} else {
let _e651 = (*ray);
let _e653 = ldE;
let _e659 = (*ray)[1u];
phi_6302_ = vec2<f32>(((_e630 + (dot(_e651.xz, _e653) * _e637)) + (_e644 * 0.7f)), (_e644 - (_e659 * _e637)));
}
let _e664 = phi_6302_;
seen = _e664;
let _e668 = seen[0u];
param_107 = _e668;
let _e670 = seen[1u];
param_108 = _e670;
param_109 = mix(0.35f, (0.02f + _e617), _e646);
param_110 = _e572;
param_111 = _e590;
let _e671 = ldWall_f((&param_107), (&param_108), (&param_109), (&param_110), (&param_111));
phi_6306_ = _e671;
if (_e646 < 0.5f) {
let _e673 = ldShade;
let _e675 = ldShade;
let _e677 = (1f - ((0.85f * _e673) * _e675));
param_112 = 0.25f;
param_113 = 0.65f;
let _e678 = ldWorn;
param_114 = _e678;
let _e679 = ldS_f((&param_112), (&param_113), (&param_114));
let _e681 = (_e679 * (1f - _e554));
let _e682 = ldTone;
let _e686 = ldJoint;
let _e695 = ((((vec3<f32>(0.17f, 0.16f, 0.155f) * (0.6f + (0.7f * _e682))) * (1f - (0.6f * _e686))) * (1.1f - (0.4f * _e681))) * (1f + (0.6f * _e554)));
phi_6304_ = _e681;
phi_6303_ = _e695;
if (_e564 > 0f) {
let _e697 = ldWorn;
param_115 = (_e628 * vec2<f32>(9f, 5f));
let _e701 = noise_f((&param_115));
phi_6304_ = (_e681 * (1f - _e564));
phi_6303_ = mix(_e695, (vec3<f32>(0.74f, 0.6f, 0.43f) * ((0.8f + (0.2f * _e697)) + (0.12f * _e701))), vec3((0.94f * _e564)));
}
let _e711 = phi_6304_;
let _e713 = phi_6303_;
let _e714 = ldWorn;
let _e720 = (*ray)[1u];
let _e721 = (*ray);
let _e730 = ldJoint;
param_116 = 3f;
param_117 = 6f;
let _e738 = seen[1u];
param_118 = _e738;
let _e739 = ldS_f((&param_116), (&param_117), (&param_118));
let _e747 = ldShade;
let _e749 = ldShade;
let _e756 = (_e628 * vec2<f32>(2.3809524f, 2.3809524f));
let _e757 = floor(_e756);
param_119 = (_e757 + vec2<f32>(7f, 7f));
let _e759 = hash22_f((&param_119));
ph = _e759;
let _e761 = ph[0u];
param_120 = (_e761 * 40f);
let _e763 = rot_f((&param_120));
pq = (_e763 * (((_e756 - _e757) - vec2<f32>(0.5f, 0.5f)) - ((_e759 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e771 = given.uTexture;
let _e776 = ldWorn;
let _e781 = ph[1u];
param_121 = 0f;
param_122 = 0.15f;
param_123 = ((((0.3f + (0.3f * _e771)) + (0.5f * _e552)) + (0.4f * (_e776 - 0.5f))) - fract((_e781 * 13.7f)));
let _e785 = ldS_f((&param_121), (&param_122), (&param_123));
let _e794 = pq[0u];
let _e797 = pq[1u];
param_124 = ((_e617 * 2.3809524f) + 0.01f);
param_125 = (0.12f - max(abs(_e794), (abs(_e797) + 0.05f)));
let _e802 = ldEdge_f((&param_124), (&param_125));
phi_6306_ = mix(((((_e671 * 2.2f) + ((_e572 * 0.5f) * _e739)) * (((((0.05f + (0.5f * pow(clamp((1f + (_e720 / length(_e721))), 0f, 1f), 2.5f))) * _e711) * (1f - _e730)) * (1f - _e549)) * _e677)) + (mix(_e713, (vec3<f32>(0.8f, 0.82f, 0.86f) * (0.85f + (0.15f * _e714))), vec3(_e549)) * ((_e572 * _e677) + ((((vec3<f32>(1.55f, 0.6f, 0.16f) * _e590) * 1.3f) * _e634) * (1f - ((0.6f * _e747) * _e749)))))), ((vec3<f32>(0.62f, 0.05f, 0.035f) * ((_e572 * 1.3f) + (vec3<f32>(1.55f, 0.6f, 0.16f) * _e634))) * _e677), vec3(((_e802 * _e785) * (1f - _e564))));
}
let _e809 = phi_6306_;
phi_6307_ = _e809;
if (_e568 > 0f) {
let _e811 = (*ray)[1u];
let _e813 = (*ray);
let _e815 = (-(_e811) / length(_e813));
let _e818 = ldEye;
let _e820 = (*ray);
let _e826 = given.uTime;
let _e829 = given.uTravel;
let _e832 = (((_e818.xz + (_e820.xz * (24f / max(_e815, 0.03f)))) * 0.05f) + vec2<f32>((_e826 * 0.006f), (_e829 * 0.01f)));
param_126 = _e832;
let _e833 = fbm_f((&param_126));
param_127 = (_e832 + vec2<f32>(0.22f, 0.12f));
let _e835 = fbm_f((&param_127));
param_128 = 0.02f;
param_129 = 0.3f;
param_130 = _e815;
let _e837 = ldS_f((&param_128), (&param_129), (&param_130));
let _e840 = ((_e572 * 1.9f) + (vec3<f32>(0.55f, 0.33f, 0.08f) * _e570));
param_131 = 0.2f;
param_132 = 0.8f;
param_133 = _e833;
let _e842 = ldS_f((&param_131), (&param_132), (&param_133));
let _e851 = given.uHits;
let _e853 = mix(-2.5f, 4f, (1f - _e851));
let _e854 = (*p_5);
let _e855 = ldPh;
let _e858 = ldPh;
param_134 = _e853;
param_135 = sin((_e853 + _e855));
param_136 = cos((_e853 + _e858));
param_137 = sin(((0.37f * _e853) + 0.7f));
let _e864 = ldPoint_f((&param_134), (&param_135), (&param_136), (&param_137));
param_138 = _e864.xyz;
let _e866 = ldPro_f((&param_138));
let _e868 = (_e854 - _e866.xy);
let _e871 = given.uKind[4i];
let _e877 = dot(_e868, _e868);
let _e886 = (*p_5)[0u];
param_139 = (_e886 * 3f);
let _e888 = ldSound_f((&param_139));
param_140 = 0.4f;
param_141 = 0.7f;
param_142 = _e833;
let _e890 = ldS_f((&param_140), (&param_141), (&param_142));
let _e897 = -(_e815);
let _e898 = clamp(_e897, 0f, 1f);
param_143 = 0.006f;
param_144 = _e897;
let _e904 = ldEdge_f((&param_143), (&param_144));
phi_6307_ = mix(_e809, mix(mix((_e840 * 0.8f), ((mix((_e572 * 0.5f), _e840, vec3(clamp((((_e842 * 0.75f) - (2.4f * (_e835 - _e833))) + 0.12f), 0f, 1f))) + ((((((_e871 * 0.5f) + vec3<f32>(0.3f, 0.2f, 0.1f)) * _e851) * (0.25f + _e833)) * exp((_e877 * -9f))) * 0.7f)) + ((_e888 * 0.3f) * _e890)), vec3(_e837)), ((_e572 * 0.9f) + ((_e840 * 0.75f) * exp((_e898 * -9f)))), vec3(_e904)), vec3(_e568));
}
let _e910 = phi_6307_;
let _e913 = floor(((_e630 - 1.5f) * 0.21739131f));
let _e914 = ldE;
let _e919 = ldN;
lg = ((_e914 * (((_e913 + 0.5f) * 4.6f) + 1.5f)) + (_e919 * -12.1f));
let _e923 = lg[0u];
let _e925 = lg[1u];
param_145 = vec3<f32>(_e923, 2.3f, _e925);
let _e927 = ldPro_f((&param_145));
L = _e927;
let _e928 = (*p_5);
let _e932 = L[2u];
let _e934 = ldFoc;
let _e938 = length(((((_e928 - _e927.xy) * _e932) / vec2(_e934)) * vec2<f32>(1f, 0.85f)));
let _e939 = ldPx;
let _e940 = L[2u];
let _e942 = ldFoc;
param_146 = (_e913 + 5f);
let _e945 = ldDoorOn_f((&param_146));
let _e947 = L[2u];
let _e949 = ((_e945 * _e590) * step(1f, _e947));
param_147 = 1.8f;
param_148 = 0.5f;
param_149 = _e938;
let _e956 = ldS_f((&param_147), (&param_148), (&param_149));
param_150 = ((_e939 * _e940) / _e942);
param_151 = (0.34f - _e938);
let _e968 = ldEdge_f((&param_150), (&param_151));
let _e972 = ldFoc;
param_152 = 14f;
param_153 = 44f;
param_154 = (_e615 * _e972);
let _e974 = ldS_f((&param_152), (&param_153), (&param_154));
pass_1 = array<vec4<f32>, 2>(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(0f, 0f, 0f, 0f));
phi_6308_ = 0i;
loop {
let _e980 = phi_6308_;
if (_e980 < 2i) {
let _e983 = ldHit1_;
let _e984 = ldHit2_;
let _e986 = select(_e984, _e983, vec2((_e980 == 0i)));
hit_1 = _e986;
let _e988 = hit_1[1u];
let _e989 = (_e988 > 9000f);
phi_3935_ = _e989;
if !(_e989) {
let _e993 = pass_1[0i][3u];
phi_3935_ = (_e993 > 0.995f);
}
let _e996 = phi_3935_;
if _e996 {
break;
}
param_155 = _e986;
let _e997 = (*p_5);
param_156 = _e997;
let _e998 = ldSkin_f((&param_155), (&param_156));
param_157 = _e998;
param_158 = _e572;
param_159 = _e590;
let _e999 = ldCloth_f((&param_157), (&param_158), (&param_159));
pass_1[_e980] = _e999;
let _e1001 = pass_1[_e980];
let _e1005 = pass_1[_e980][3u];
param_160 = 14f;
param_161 = 44f;
let _e1010 = hit_1[1u];
param_162 = _e1010;
let _e1011 = ldS_f((&param_160), (&param_161), (&param_162));
let _e1014 = mix(_e1001.xyz, (_e627 * _e1005), vec3(((_e621 * (1f - (0.7f * _e568))) * _e1011)));
pass_1[_e980][0u] = _e1014.x;
pass_1[_e980][1u] = _e1014.y;
pass_1[_e980][2u] = _e1014.z;
continue;
} else {
break;
}
continuing {
phi_6308_ = (_e980 + 1i);
}
}
param_163 = 1.42f;
param_164 = 1.48f;
let _e1026 = ldMan[2u];
param_165 = _e1026;
let _e1027 = ldS_f((&param_163), (&param_164), (&param_165));
let _e1033 = ldMan[1u];
param_166 = mix(mix((_e910 + (((vec3<f32>(0.217f, 0.084f, 0.0224f) * _e949) / vec3((1f + ((7f * _e938) * _e938)))) * _e956)), (((vec3<f32>(1.67f, 0.45f, 0.2f) * _e949) * (1.5f - (2.2f * _e938))) + ((vec3<f32>(0.5f, 0.16f, 0.1f) * _e564) * (1.1f - _e938))), vec3((_e968 * _e589))), _e627, vec3(((_e621 * _e974) * _e589)));
param_167 = (mix(vec3<f32>(0.07f, 0.085f, 0.14f), vec3<f32>(0.42f, 0.36f, 0.28f), vec3(_e1027)) * ((_e572 * 1.2f) + (((vec3<f32>(1.55f, 0.6f, 0.16f) * _e634) * clamp((0.6f + (4f * _e1033)), 0f, 1f)) * 1.6f)));
let _e1042 = ldMan[0u];
param_168 = _e1042;
let _e1043 = pass_1;
param_169 = _e1043;
let _e1044 = ldLay_f((&param_166), (&param_167), (&param_168), (&param_169));
let _e1045 = ldSmoke;
param_170 = 0.4f;
param_171 = 1f;
param_172 = (_e1045 + (0.12f * _e555));
let _e1048 = ldS_f((&param_170), (&param_171), (&param_172));
let _e1052 = given.uTexture;
phi_6314_ = mix(_e1044, (((_e572 * 0.75f) + vec3<f32>(0.02f, 0.02f, 0.02f)) + (vec3<f32>(0.155f, 0.06f, 0.016f) * _e634)), vec3(((clamp(((_e1048 * (((0.4f + (0.2f * _e619)) + (0.25f * _e1052)) + (0.25f * _e555))) * (1f - _e554)), 0f, 1f) * (1f - (0.75f * _e564))) * (1f - (0.7f * _e568)))));
phi_6313_ = 0i;
loop {
let _e1074 = phi_6314_;
let _e1076 = phi_6313_;
local_5 = _e1074;
if (_e1076 < 2i) {
let _e1078 = f32(_e1076);
let _e1080 = (0.15f + (0.1f * _e1078));
let _e1081 = (*p_5);
let _e1085 = given.uTime;
let _e1093 = ((_e1081 / vec2(_e1080)) + vec2<f32>(((_e1085 * 0.05f) + (_e1078 * 3.3f)), (_e1085 * (0.11f + (0.05f * _e1078)))));
q_1 = _e1093;
let _e1094 = floor(_e1093);
param_173 = (_e1094 + vec2((31f * _e1078)));
let _e1098 = hash22_f((&param_173));
h_1 = _e1098;
let _e1100 = h_1[0u];
let _e1104 = h_1[1u];
let _e1106 = ((_e1085 * (0.5f + _e1100)) + (_e1104 * 40f));
let _e1108 = abs(sin(_e1106));
let _e1111 = ldPx;
let _e1114 = h_1[0u];
param_174 = ((_e1114 * 30f) + (0.5f * _e1106));
let _e1118 = rot_f((&param_174));
let _e1119 = q_1;
q_1 = (_e1118 * ((((_e1119 - _e1094) - vec2<f32>(0.5f, 0.5f)) - ((_e1098 - vec2<f32>(0.5f, 0.5f)) * 0.5f)) - vec2<f32>((0.1f * sin((_e1106 * 0.7f))), 0f)));
let _e1139 = h_1[1u];
param_175 = 0f;
param_176 = 0.15f;
param_177 = ((((0.2f + (0.4f * _e1052)) + (0.3f * _e578)) + (0.5f * _e552)) - fract((_e1139 * 7.7f)));
let _e1143 = ldS_f((&param_175), (&param_176), (&param_177));
let _e1153 = q_1[0u];
let _e1157 = q_1[1u];
param_178 = ((_e1111 / _e1080) * 1.3f);
param_179 = min(((0.01f + (0.022f * _e1108)) - abs(_e1153)), (0.042f - abs(_e1157)));
let _e1161 = ldEdge_f((&param_178), (&param_179));
local_6 = mix(_e1074, ((vec3<f32>(0.5f, 0.045f, 0.03f) * ((_e572 * 2f) + vec3<f32>(0.5425f, 0.21f, 0.056f))) * (0.6f + (0.8f * _e1108))), vec3(((0.9f * ((1f - (0.5f * _e564)) * _e1143)) * _e1161)));
continue;
} else {
break;
}
continuing {
let _e1179 = local_6;
phi_6314_ = _e1179;
phi_6313_ = (_e1076 + 1i);
}
}
let _e1167 = local_5;
return _e1167;
}
fn ldLamps_f(k_4: ptr<function, LdSkin>, hue: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var id: vec2<f32>;
var h_2: vec2<f32>;
var param_184: vec2<f32>;
var c_7: vec2<f32>;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: f32;
var param_190: i32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var phi_6316_: vec3<f32>;
var phi_6315_: i32;
var phi_4427_: bool;
var phi_6320_: vec3<f32>;
var local_7: vec3<f32>;
let _e490 = given.uOwn[7i];
let _e493 = (1f + (1.3f * max(_e490, 0f)));
let _e494 = (0.14f * _e493);
let _e496 = ldR;
let _e497 = ((0.13f * _e493) / _e496);
let _e499 = (*k_4).slant;
let _e501 = ldFlip;
let _e503 = select(0f, 1f, (_e501 < 0f));
let _e505 = (*k_4).z;
let _e506 = ldFocus;
let _e508 = ((_e505 / _e506) - 1f);
let _e510 = (*k_4).arc;
let _e513 = (*k_4).v;
let _e515 = vec2<f32>((_e510 / _e494), (_e513 / _e497));
let _e521 = ldPx;
let _e522 = (*k_4).z;
let _e524 = ldFoc;
let _e528 = (max((0.024f + max((-0.2f * _e508), (0.006f * _e508))), (((_e521 * _e522) / _e524) * 1.1f)) * _e493);
let _e531 = mix(_e528, (0.1f + (1.2f * _e528)), _e503);
param_180 = (_e531 * 22f);
let _e533 = ldBell_f((&param_180));
param_181 = 0.03f;
param_182 = 0.08f;
param_183 = _e531;
let _e535 = ldS_f((&param_181), (&param_182), (&param_183));
phi_6316_ = vec3<f32>(0f, 0f, 0f);
phi_6315_ = 0i;
loop {
let _e539 = phi_6316_;
let _e541 = phi_6315_;
local_7 = _e539;
if (_e541 < 9i) {
let _e556 = (floor(_e515) + vec2<f32>(f32(((_e541 - (i32(floor((f32(_e541) / f32(3i)))) * 3i)) - 1i)), f32(((_e541 / 3i) - 1i))));
id = _e556;
let _e558 = id[0u];
let _e564 = id[1u];
param_184 = (vec2<f32>((_e558 - (floor((_e558 / 211f)) * 211f)), _e564) + vec2<f32>(5f, 5f));
let _e567 = hash22_f((&param_184));
h_2 = _e567;
let _e572 = max(-(_e490), 0f);
let _e581 = given.uTime;
let _e589 = (((_e556 + vec2<f32>(0.5f, 0.5f)) + (((_e567 - vec2<f32>(0.5f, 0.5f)) * 0.7f) * (1f - (0.85f * _e572)))) + (sin((((vec2<f32>(0.8f, 0.8f) + _e567.yx) * _e581) + (_e567 * 40f))) * (0.14f * (1f - (0.6f * _e572)))));
c_7 = _e589;
let _e591 = h_2[1u];
let _e593 = fract((_e591 * 31.7f));
let _e596 = ldR;
let _e604 = (length(((_e515 - _e589) * vec2<f32>((_e494 * max(_e499, 0.45f)), (_e497 * _e596)))) / (_e531 * (0.7f + (0.45f * _e593))));
let _e605 = (_e604 >= 1f);
phi_4427_ = _e605;
if !(_e605) {
let _e608 = c_7[1u];
phi_4427_ = (abs((_e608 * _e497)) > 1.15f);
}
let _e613 = phi_4427_;
if _e613 {
phi_6320_ = _e539;
continue;
}
param_185 = 1f;
param_186 = mix((0.5f + (0.35f * _e535)), 0f, _e503);
param_187 = _e604;
let _e615 = ldS_f((&param_185), (&param_186), (&param_187));
param_188 = (_e604 * 2f);
let _e617 = ldBell_f((&param_188));
param_189 = (_e604 * 1.3f);
let _e621 = ldBell_f((&param_189));
let _e625 = id[0u];
let _e636 = h_2[0u];
let _e640 = i32((fract((_e636 * 57.3f)) * 5f));
param_190 = _e640;
let _e641 = ldLv_f((&param_190));
let _e642 = (*hue);
let _e645 = given.uKind[_e640];
let _e656 = given.uEnergy;
let _e661 = given.uKeys;
let _e663 = h_2[1u];
param_191 = 0.85f;
param_192 = 0.95f;
param_193 = fract((_e663 * 91f));
let _e666 = ldS_f((&param_191), (&param_192), (&param_193));
phi_6320_ = (_e539 + (((mix(_e642, ((_e645 * _e645) * 1.4f), vec3((0.08f + (0.27f * _e641)))) * ((0.15f + ((0.85f * _e593) * _e593)) + (_e641 * _e656))) + (((vec3<f32>(1f, 0.95f, 0.85f) * _e661) * _e666) * 2f)) * ((_e615 * ((1f + ((2f * _e533) * _e617)) - (0.3f * _e621))) * (1f + (_e572 * select(-0.97f, 1.2f, ((_e625 - (floor((_e625 / 3f)) * 3f)) < 0.5f)))))));
continue;
} else {
break;
}
continuing {
let _e673 = phi_6320_;
phi_6316_ = _e673;
phi_6315_ = (_e541 + 1i);
}
}
let _e676 = given.uLevel;
let _e680 = given.uHits;
let _e683 = (*k_4).f;
let _e684 = ldJoltAt;
param_194 = ((_e683 - _e684) * 0.8f);
let _e687 = ldBell_f((&param_194));
let _e691 = given.uCue;
let _e693 = (*k_4).f;
param_195 = ((_e693 + 1f) * 0.3f);
let _e696 = ldBell_f((&param_195));
let _e707 = local_7;
let _e709 = (*hue);
param_196 = 1f;
param_197 = 0.3f;
let _e712 = (*k_4).off;
param_198 = _e712;
let _e713 = ldS_f((&param_196), (&param_197), (&param_198));
param_199 = 0.1f;
param_200 = 0.4f;
let _e715 = (*k_4).slant;
param_201 = _e715;
let _e716 = ldS_f((&param_199), (&param_200), (&param_201));
param_202 = 1.15f;
param_203 = 0.25f;
let _e721 = (*k_4).off;
param_204 = _e721;
let _e722 = ldS_f((&param_202), (&param_203), (&param_204));
let _e726 = (*k_4).f;
param_205 = _e726;
let _e727 = ldSound_f((&param_205));
return (((mix(((_e709 * 0.12f) * _e713), (_e707 * (((0.018f * _e493) * _e493) / ((_e531 * _e531) + ((0.006f * _e493) * _e493)))), vec3((0.4f + (0.6f * _e716)))) * mix(1f, _e722, _e503)) * (((0.55f + (0.25f * _e676)) + ((1.5f * _e680) * _e687)) + ((0.6f * _e691) * _e696))) * (vec3<f32>(1f, 1f, 1f) + (_e727 * 0.8f)));
}
fn ldNight_f(p_6: ptr<function, vec2<f32>>, pix_1: ptr<function, vec2<f32>>, down: ptr<function, f32>) -> vec3<f32> {
var so: vec2<f32>;
var param_206: vec2<f32>;
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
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
var param_226: f32;
var param_227: f32;
var pass_2: array<vec4<f32>, 2>;
var hit_2: vec2<f32>;
var k_5: LdSkin;
var param_228: vec2<f32>;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var lam: vec3<f32>;
var param_233: LdSkin;
var param_234: vec3<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: array<vec4<f32>, 2>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var phi_6321_: vec3<f32>;
var phi_6324_: vec3<f32>;
var phi_6322_: f32;
var phi_6325_: i32;
var phi_5018_: bool;
var phi_6335_: f32;
var phi_6336_: vec3<f32>;
var phi_6337_: vec3<f32>;
let _e510 = given.uOwn[0i];
let _e512 = clamp(-(_e510), 0f, 1f);
let _e513 = clamp(_e510, 0f, 1f);
let _e516 = given.uOwn[5i];
let _e521 = given.uOwn[6i];
let _e523 = max(-(_e521), 0f);
let _e525 = (clamp(-(_e516), 0f, 1f) * (1f - _e523));
let _e527 = max(clamp(_e516, 0f, 1f), _e523);
let _e528 = (*down);
let _e529 = abs(_e528);
let _e530 = (*down);
let _e531 = (_e530 > 0f);
let _e534 = given.uOwn[1i];
let _e541 = mix(mix(vec3<f32>(1f, 0.38f, 0.08f), vec3<f32>(0.58f, 0.82f, 0.8f), vec3(clamp(-(_e534), 0f, 1f))), vec3<f32>(1f, 0.1f, 0.07f), vec3(clamp(_e534, 0f, 1f)));
let _e545 = vec3(exp((_e529 * -5f)));
let _e548 = exp((_e529 * -4f));
let _e552 = (mix(vec3<f32>(0.002f, 0.003f, 0.007f), vec3<f32>(0.013f, 0.013f, 0.019f), _e545) + (mix(vec3<f32>(0.02f, 0.05f, 0.14f), vec3<f32>(0.16f, 0.2f, 0.3f), vec3(_e548)) * _e512));
let _e553 = max(_e521, 0f);
let _e554 = (_e553 > 0f);
phi_6321_ = _e552;
if _e554 {
phi_6321_ = mix(_e552, mix(vec3<f32>(0.62f, 0.68f, 0.72f), vec3<f32>(0.96f, 0.86f, 0.74f), _e545), vec3(_e553));
}
let _e559 = phi_6321_;
let _e560 = (_e523 > 0f);
phi_6324_ = _e559;
if _e560 {
let _e562 = (*p_6)[0u];
let _e565 = vec2<f32>((_e562 - 0.5f), (_e529 - 0.29f));
let _e566 = (*p_6)[0u];
let _e568 = (vec2<f32>(_e566, _e529) * 46f);
let _e569 = floor(_e568);
param_206 = (_e569 + vec2<f32>(9f, 9f));
let _e571 = hash22_f((&param_206));
so = _e571;
let _e572 = length(_e565);
param_207 = ((_e565 * 17f) + vec2<f32>(20f, 20f));
let _e575 = noise_f((&param_207));
param_208 = (_e565 * 41f);
let _e578 = noise_f((&param_208));
let _e583 = max((_e572 - 0.12f), 0f);
let _e590 = so[0u];
param_209 = 0.07f;
param_210 = 0.02f;
param_211 = length((((_e568 - _e569) - vec2<f32>(0.2f, 0.2f)) - (fract((_e571 * 7f)) * 0.6f)));
let _e600 = ldS_f((&param_209), (&param_210), (&param_211));
param_212 = 0.4f;
param_213 = 0.75f;
param_214 = ((_e575 * 0.6f) + (0.4f * _e578));
let _e605 = ldS_f((&param_212), (&param_213), (&param_214));
let _e609 = ldPx;
param_215 = (_e609 * 1.5f);
param_216 = (0.12f - _e572);
let _e612 = ldEdge_f((&param_215), (&param_216));
phi_6324_ = mix((_e559 + ((((vec3<f32>(0.05f, 0.07f, 0.11f) * _e548) + (vec3<f32>(0.132f, 0.1452f, 0.154f) * exp((_e583 * -8f)))) + ((vec3<f32>(0.8f, 0.8f, 0.8f) * step(0.8f, _e590)) * _e600)) * _e523)), (vec3<f32>(1f, 0.96f, 0.84f) * (1.15f - (0.55f * _e605))), vec3((_e523 * _e612)));
}
let _e617 = phi_6324_;
let _e619 = (*p_6)[0u];
let _e621 = ((_e619 * 3.1f) + 3f);
param_217 = floor(_e621);
let _e623 = hash11_f((&param_217));
let _e632 = (*p_6)[0u];
let _e634 = (((0.1f + (0.12f * _e623)) + (0.05f * (0.5f - abs((fract(_e621) - 0.5f))))) + (0.06f * _e632));
phi_6322_ = _e634;
if _e560 {
let _e635 = (*p_6)[0u];
param_218 = vec2<f32>(((_e635 * 2.3f) + 30f), 1f);
let _e639 = noise_f((&param_218));
let _e642 = (*p_6)[0u];
param_219 = vec2<f32>(((_e642 * 11f) + 60f), 2f);
let _e646 = noise_f((&param_219));
phi_6322_ = mix(_e634, ((0.015f + (0.11f * _e639)) + (0.02f * _e646)), _e523);
}
let _e651 = phi_6322_;
let _e659 = ldPx;
param_220 = _e659;
param_221 = ((_e651 * (1f - (0.3f * _e553))) - _e529);
let _e660 = ldEdge_f((&param_220), (&param_221));
param_222 = 0.25f;
param_223 = 0.8f;
let _e663 = ldSmoke;
param_224 = _e663;
let _e664 = ldS_f((&param_222), (&param_223), (&param_224));
let _e667 = (_e664 * (1f - (0.8f * _e525)));
let _e668 = ldVeil;
let _e675 = given.uPad;
let _e679 = given.uMic;
let _e683 = given.uSpace;
param_225 = 1.35f;
param_226 = 1.75f;
let _e700 = ldMan[2u];
param_227 = _e700;
let _e701 = ldS_f((&param_225), (&param_226), (&param_227));
let _e711 = ((((((_e541 * 0.03f) * _e701) + vec3<f32>(0.002f, 0.002f, 0.002f)) * (1f + (2f * _e513))) + vec3((_e512 * 0.01f))) + (vec3<f32>(0.05f, 0.05f, 0.055f) * _e553));
pass_2 = array<vec4<f32>, 2>(vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(0f, 0f, 0f, 0f));
phi_6325_ = 0i;
loop {
let _e713 = phi_6325_;
if (_e713 < 2i) {
let _e716 = ldHit1_;
let _e717 = ldHit2_;
let _e719 = select(_e717, _e716, vec2((_e713 == 0i)));
hit_2 = _e719;
let _e721 = hit_2[1u];
let _e722 = (_e721 > 9000f);
phi_5018_ = _e722;
if !(_e722) {
let _e726 = pass_2[0i][3u];
phi_5018_ = (_e726 > 0.99f);
}
let _e729 = phi_5018_;
if _e729 {
break;
}
param_228 = _e719;
let _e730 = (*pix_1);
param_229 = _e730;
let _e731 = ldSkin_f((&param_228), (&param_229));
k_5 = _e731;
param_230 = 1.05f;
param_231 = 0.85f;
let _e733 = k_5.off;
param_232 = _e733;
let _e734 = ldS_f((&param_230), (&param_231), (&param_232));
param_233 = _e731;
param_234 = _e541;
let _e735 = ldLamps_f((&param_233), (&param_234));
lam = _e735;
if _e554 {
let _e737 = lam[0u];
let _e739 = lam[1u];
let _e741 = lam[2u];
param_235 = -0.8f;
param_236 = 0.9f;
let _e748 = k_5.n[1u];
param_237 = _e748;
let _e749 = ldS_f((&param_235), (&param_236), (&param_237));
let _e753 = lam;
let _e754 = lam[0u];
let _e755 = lam[1u];
let _e756 = lam[2u];
let _e761 = (_e753 / vec3(max(max(_e754, max(_e755, _e756)), 0.02f)));
param_238 = -0.8f;
param_239 = 0.9f;
let _e763 = k_5.n[1u];
param_240 = _e763;
let _e764 = ldS_f((&param_238), (&param_239), (&param_240));
lam = mix(_e753, (mix((vec3<f32>(0.95f, 0.9f, 0.8f) * (0.35f + (0.55f * _e749))), ((_e761 * _e761) * (0.45f + (0.35f * _e764))), vec3(clamp((1.6f * max(_e737, max(_e739, _e741))), 0f, 1f))) * _e734), vec3(_e553));
}
if _e554 {
let _e774 = given.uHits;
let _e777 = k_5.f;
let _e778 = ldJoltAt;
param_241 = ((_e777 - _e778) * 0.6f);
let _e781 = ldBell_f((&param_241));
let _e784 = given.uCue;
let _e789 = lam;
lam = (_e789 * (1f + (_e553 * (((0.5f * _e774) * _e781) + (0.25f * _e784)))));
}
let _e791 = lam;
let _e794 = (_e791 + ((_e541 * 0.012f) * _e734));
pass_2[_e713] = vec4<f32>(_e794.x, _e794.y, _e794.z, _e734);
continue;
} else {
break;
}
continuing {
phi_6325_ = (_e713 + 1i);
}
}
if _e531 {
phi_6335_ = 0f;
} else {
let _e802 = ldMan[0u];
phi_6335_ = _e802;
}
let _e804 = phi_6335_;
param_242 = (mix(_e617, (_e617 * (0.3f + (0.48f * _e553))), vec3(_e660)) + ((((_e541 * 0.05f) + vec3<f32>(0.03f, 0.03f, 0.03f)) * _e513) * (0.4f + _e667)));
param_243 = _e711;
param_244 = _e804;
let _e805 = pass_2;
param_245 = _e805;
let _e806 = ldLay_f((&param_242), (&param_243), (&param_244), (&param_245));
let _e807 = (_e806 + (((((_e541 * _e668) * 0.027f) * (0.15f + (1.5f * _e667))) * ((((0.7f + (0.6f * _e675)) + (0.4f * _e679)) + (0.4f * _e683)) + (1.4f * _e513))) * (1f - (0.8f * _e553))));
phi_6337_ = _e807;
if _e531 {
param_246 = 0.2f;
param_247 = 0.75f;
let _e808 = ldWorn;
param_248 = _e808;
let _e809 = ldS_f((&param_246), (&param_247), (&param_248));
let _e812 = ldTone;
let _e816 = ldJoint;
let _e826 = ldShade;
let _e828 = ldShade;
let _e833 = given.uLevel;
let _e840 = ldTone;
let _e842 = ldJoint;
let _e847 = ((_e807 * (mix((((0.5f + (0.5f * _e809)) * (0.7f + (0.5f * _e812))) * (1f - (0.75f * _e816))), 0.9f, _e527) * (1f - (0.75f * _e525)))) + (((vec3<f32>(0.0025f, 0.003f, 0.0045f) + (((((_e541 * 0.035f) * _e826) * _e828) * (1f - _e527)) * (0.6f + (0.6f * _e833)))) + (vec3<f32>(0.01f, 0.016f, 0.03f) * _e512)) * mix(((0.5f + _e840) * (1f - _e842)), 1f, _e527)));
phi_6336_ = _e847;
if _e554 {
let _e848 = ldTone;
let _e852 = ldJoint;
let _e856 = ldShade;
let _e858 = ldShade;
phi_6336_ = mix(_e847, (((vec3<f32>(0.6f, 0.57f, 0.53f) * (0.75f + (0.4f * _e848))) * (1f - (0.4f * _e852))) * (1f - ((0.55f * _e856) * _e858))), vec3(((0.62f * _e553) * (1f - (0.7f * _e527)))));
}
let _e869 = phi_6336_;
let _e871 = ldMan[0u];
phi_6337_ = mix(_e869, _e711, vec3(_e871));
}
let _e875 = phi_6337_;
return _e875;
}
fn ldRod_f(q_2: ptr<function, vec2<f32>>, a_2: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e460 = (*a_2);
let _e461 = (*q_2);
(*q_2) = (_e461 - _e460);
let _e463 = (*a_2);
let _e464 = (*b_1);
(*b_1) = (_e464 - _e463);
let _e466 = (*q_2);
let _e467 = (*b_1);
let _e468 = (*q_2);
let _e469 = (*b_1);
let _e471 = (*b_1);
let _e472 = (*b_1);
return length((_e466 - (_e467 * clamp((dot(_e468, _e469) / dot(_e471, _e472)), 0f, 1f))));
}
fn ldPerson_f(q_3: ptr<function, vec2<f32>>, walk: ptr<function, f32>, aa: ptr<function, f32>) -> f32 {
var param_249: vec2<f32>;
var param_250: vec2<f32>;
var param_251: vec2<f32>;
var param_252: vec2<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var param_260: vec2<f32>;
var param_261: f32;
var param_262: f32;
var phi_6219_: f32;
var phi_6218_: i32;
var local_8: f32;
var local_9: f32;
let _e474 = (*q_3);
let _e478 = (*q_3);
param_249 = _e478;
param_250 = vec2<f32>(0.02f, 0.78f);
param_251 = vec2<f32>(0.02f, 1.28f);
let _e479 = ldRod_f((&param_249), (&param_250), (&param_251));
phi_6219_ = min((length((_e474 - vec2<f32>(0f, 1.58f))) - 0.115f), (_e479 - 0.155f));
phi_6218_ = 0i;
loop {
let _e483 = phi_6219_;
let _e485 = phi_6218_;
local_8 = _e483;
if (_e485 < 2i) {
let _e487 = f32(_e485);
let _e489 = ((_e487 * 2f) - 1f);
let _e492 = (0.17f * _e489);
let _e493 = (*walk);
let _e496 = (*q_3);
param_252 = _e496;
param_253 = vec2<f32>((0.06f * _e489), 0.8f);
param_254 = vec2<f32>((_e492 * _e493), 0.05f);
let _e497 = ldRod_f((&param_252), (&param_253), (&param_254));
let _e504 = (*q_3);
param_255 = _e504;
param_256 = vec2<f32>(_e492, 1.3f);
param_257 = vec2<f32>(0.02f, (1.5f + (0.3f * _e487)));
let _e505 = ldRod_f((&param_255), (&param_256), (&param_257));
local_9 = min(min(_e483, (_e497 - 0.075f)), (_e505 - 0.042f));
continue;
} else {
break;
}
continuing {
let _e520 = local_9;
phi_6219_ = _e520;
phi_6218_ = (_e485 + 1i);
}
}
let _e509 = (*q_3);
param_258 = _e509;
param_259 = vec2<f32>(0.02f, 1.1f);
param_260 = vec2<f32>(0.02f, 6f);
let _e510 = ldRod_f((&param_258), (&param_259), (&param_260));
let _e513 = local_8;
let _e516 = (*aa);
param_261 = _e516;
param_262 = -(min(_e513, (_e510 - 0.028f)));
let _e517 = ldEdge_f((&param_261), (&param_262));
return _e517;
}
fn ldTrace_f(pix_2: ptr<function, vec2<f32>>, ray_1: ptr<function, vec3<f32>>) {
var from_: vec2<f32>;
var run: vec2<f32>;
var slab: vec2<f32>;
var t_2: vec2<f32>;
var by: vec2<f32>;
var slow: vec2<f32>;
var turn_1: vec2<f32>;
var roam: vec2<f32>;
var P0_: vec4<f32>;
var param_263: f32;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var w1_: vec4<f32>;
var w2_: vec4<f32>;
var S0_: vec3<f32>;
var param_267: vec3<f32>;
var P1_: vec4<f32>;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var D: vec4<f32>;
var S1_: vec3<f32>;
var param_272: vec3<f32>;
var turned: vec3<f32>;
var hit_3: vec2<f32>;
var at: vec3<f32>;
var who: vec4<f32>;
var who_1: vec4<f32>;
var param_273: vec2<f32>;
var param_274: f32;
var param_275: f32;
var phi_6220_: f32;
var phi_6247_: f32;
var phi_6223_: vec4<f32>;
var phi_6222_: f32;
var phi_6221_: i32;
var phi_6224_: vec3<f32>;
var phi_1360_: bool;
var phi_1400_: bool;
var phi_6240_: vec2<f32>;
var phi_6253_: vec2<f32>;
var phi_6283_: f32;
var phi_1508_: bool;
var phi_1516_: bool;
var phi_1530_: bool;
var local_10: f32;
var phi_6279_: i32;
var phi_1601_: bool;
var local_11: f32;
var local_12: vec4<f32>;
var local_13: f32;
ldHit2_ = vec2<f32>(0f, 10000f);
ldHit1_ = vec2<f32>(0f, 10000f);
ldMan = vec4<f32>(0f, 0f, 0f, 10000f);
ldShade = 0f;
ldVeil = 0f;
let _e492 = ldB;
let _e493 = ldC;
let _e496 = min(0.8f, (4f / (_e492 + _e493)));
let _e497 = ldR;
let _e498 = (2.1f * _e497);
let _e499 = ldHigh;
let _e500 = ldUp;
let _e503 = given.uEnergy;
let _e507 = given.uPhrase;
let _e510 = ldJolt;
let _e512 = (((((_e499 + _e500) + (0.5f * _e503)) + (0.8f * _e507)) + _e510) + _e498);
let _e513 = ldA;
let _e516 = (((1.14f * _e513) + 0.4f) + _e498);
let _e518 = (*ray_1)[1u];
if (abs(_e518) < 0.001f) {
phi_6220_ = 0.001f;
} else {
let _e521 = (*ray_1)[1u];
phi_6220_ = _e521;
}
let _e523 = phi_6220_;
let _e524 = (*ray_1);
let _e526 = ldN;
let _e527 = dot(_e524.xz, _e526);
let _e528 = (*ray_1);
let _e530 = ldE;
let _e535 = ldEye;
let _e537 = ldO;
let _e539 = ldE;
let _e541 = ldEye;
let _e543 = ldO;
let _e545 = ldN;
from_ = vec2<f32>(dot((_e535.xz - _e537), _e539), dot((_e541.xz - _e543), _e545));
run = vec2<f32>(0f, 60f);
let _e548 = ldFlip;
if (_e548 < 0f) {
let _e551 = ldEye[1u];
run[1u] = ((_e512 + _e551) / abs(_e523));
} else {
if (_e523 < 0f) {
let _e558 = ldEye[1u];
let _e562 = ldEye[1u];
run = vec2<f32>(max(((_e512 - _e558) / _e523), 0f), min((-(_e562) / _e523), 60f));
} else {
let _e568 = ldEye[1u];
run[1u] = min(60f, ((_e512 - _e568) / _e523));
}
}
let _e576 = from_[1u];
slab = ((vec2<f32>(-(_e516), _e516) - vec2(_e576)) / vec2(select(_e527, 0.001f, (abs(_e527) < 0.001f))));
let _e582 = run[0u];
let _e584 = slab[0u];
let _e586 = slab[1u];
let _e590 = run[1u];
let _e591 = slab[0u];
let _e592 = slab[1u];
t_2 = vec2<f32>(max(_e582, min(_e584, _e586)), min(_e590, max(_e591, _e592)));
let _e597 = t_2[0u];
let _e599 = t_2[1u];
if (_e597 > _e599) {
return;
}
let _e602 = from_[0u];
let _e603 = t_2;
t_2 = (vec2(_e602) + (_e603 * dot(_e528.xz, _e530)));
let _e607 = ldB;
let _e609 = ((1.14f * _e607) + _e498);
let _e610 = t_2[0u];
let _e611 = t_2[1u];
let _e614 = ldC;
let _e616 = ldTo;
let _e618 = t_2[0u];
let _e619 = t_2[1u];
let _e622 = ldC;
let _e624 = ldFrom;
let _e628 = (floor((max(((min(_e618, _e619) - _e609) / _e622), _e624) / _e496)) * _e496);
let _e629 = ldEye;
let _e631 = (*ray_1);
let _e634 = ldEye[1u];
by = vec2<f32>(cos(_e496), sin(_e496));
let _e643 = (_e496 * 0.37f);
slow = vec2<f32>(cos(_e643), sin(_e643));
let _e647 = ldPh;
let _e650 = ldPh;
turn_1 = vec2<f32>(cos((_e628 + _e647)), sin((_e628 + _e650)));
let _e655 = ((_e628 * 0.37f) + 0.7f);
roam = vec2<f32>(cos(_e655), sin(_e655));
let _e659 = ldFlip;
let _e660 = vec3<f32>(1f, _e659, 1f);
param_263 = _e628;
let _e662 = turn_1[1u];
param_264 = _e662;
let _e664 = turn_1[0u];
param_265 = _e664;
let _e666 = roam[1u];
param_266 = _e666;
let _e667 = ldPoint_f((&param_263), (&param_264), (&param_265), (&param_266));
P0_ = _e667;
w1_ = vec4<f32>(0f, 0f, 10000f, 0f);
w2_ = vec4<f32>(0f, 0f, 10000f, 0f);
param_267 = (_e667.xyz * _e660);
let _e670 = ldPro_f((&param_267));
S0_ = _e670;
phi_6247_ = 10000f;
phi_6223_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_6222_ = _e628;
phi_6221_ = 0i;
loop {
let _e672 = phi_6247_;
let _e674 = phi_6223_;
let _e676 = phi_6222_;
let _e678 = phi_6221_;
local_10 = _e672;
if (_e678 < 56i) {
if (_e676 > min(((max(_e610, _e611) + _e609) / _e614), _e616)) {
break;
}
let _e681 = turn_1[0u];
let _e683 = by[0u];
let _e685 = turn_1[1u];
let _e687 = by[1u];
let _e690 = turn_1[0u];
let _e691 = by[1u];
let _e693 = turn_1[1u];
let _e694 = by[0u];
turn_1 = vec2<f32>(((_e681 * _e683) - (_e685 * _e687)), ((_e690 * _e691) + (_e693 * _e694)));
let _e699 = roam[0u];
let _e701 = slow[0u];
let _e703 = roam[1u];
let _e705 = slow[1u];
let _e708 = roam[0u];
let _e709 = slow[1u];
let _e711 = roam[1u];
let _e712 = slow[0u];
roam = vec2<f32>(((_e699 * _e701) - (_e703 * _e705)), ((_e708 * _e709) + (_e711 * _e712)));
let _e716 = (_e676 + _e496);
param_268 = _e716;
let _e717 = turn_1[1u];
param_269 = _e717;
let _e718 = turn_1[0u];
param_270 = _e718;
let _e719 = roam[1u];
param_271 = _e719;
let _e720 = ldPoint_f((&param_268), (&param_269), (&param_270), (&param_271));
P1_ = _e720;
let _e721 = P0_;
let _e722 = (_e720 - _e721);
D = _e722;
param_272 = (_e720.xyz * _e660);
let _e725 = ldPro_f((&param_272));
S1_ = _e725;
let _e727 = S0_[2u];
let _e729 = S1_[2u];
local_12 = _e722;
local_13 = _e716;
phi_6283_ = _e672;
if (min(_e727, _e729) > 0.5f) {
let _e733 = S0_;
let _e734 = _e733.xy;
let _e735 = (_e725.xy - _e734);
let _e736 = (*pix_2);
let _e737 = (_e736 - _e734);
let _e742 = clamp((dot(_e737, _e735) / max(dot(_e735, _e735), 0.0000001f)), 0f, 1f);
let _e743 = S0_[2u];
let _e744 = S1_[2u];
let _e745 = mix(_e743, _e744, _e742);
let _e746 = ldR;
let _e748 = ldFoc;
let _e750 = (((_e746 * 1.5f) * _e748) / _e745);
let _e755 = (_e678 > 0i);
if _e755 {
phi_6224_ = (_e722.xyz - _e674.xyz);
} else {
phi_6224_ = vec3<f32>(0f, 0f, 0f);
}
let _e760 = phi_6224_;
let _e762 = ((_e760 * (((0.5f * _e742) * (1f - _e742)) / _e745)) * _e660);
turned = _e762;
let _e765 = ldFoc;
let _e767 = turned[0u];
let _e768 = ldU;
let _e772 = ((_e737 - (_e735 * _e742)) + (vec2<f32>(_e767, dot(_e762, _e768)) * _e765));
let _e775 = (dot(_e772, _e772) / (_e750 * _e750));
let _e778 = max((1f - (_e775 * 0.5f)), 0f);
let _e780 = D[3u];
let _e784 = ldVeil;
ldVeil = (_e784 + (((_e780 / _e745) * _e778) * _e778));
if (_e775 < 1f) {
let _e789 = vec2<f32>((_e676 + (_e496 * _e742)), _e745);
hit_3 = _e789;
let _e791 = ldHit1_[1u];
if (_e745 < _e791) {
let _e794 = hit_3[0u];
let _e796 = ldHit1_[0u];
if ((_e794 - _e796) > 1.7f) {
let _e799 = ldHit1_;
ldHit2_ = _e799;
}
ldHit1_ = _e789;
} else {
let _e801 = hit_3[0u];
let _e803 = ldHit1_[0u];
let _e805 = ((_e801 - _e803) > 1.7f);
phi_1360_ = _e805;
if _e805 {
let _e807 = ldHit2_[1u];
phi_1360_ = (_e745 < _e807);
}
let _e810 = phi_1360_;
if _e810 {
ldHit2_ = _e789;
}
}
}
let _e811 = P0_;
let _e813 = ((_e629.xz + (_e631.xz * (_e634 / max(-(_e523), 0.02f)))) - _e811.xz);
let _e814 = _e722.xz;
let _e819 = clamp((dot(_e813, _e814) / max(dot(_e814, _e814), 0.000001f)), 0f, 1f);
let _e821 = (_e813 - (_e814 * _e819));
let _e824 = given.uOwn[3i];
let _e825 = (_e824 < 0f);
phi_1400_ = _e825;
if !(_e825) {
let _e829 = given.uOwn[6i];
phi_1400_ = (max(_e829, 0f) > 0f);
}
let _e833 = phi_1400_;
phi_6253_ = _e821;
if _e833 {
if _e755 {
phi_6240_ = ((_e814 - _e674.xz) * ((0.5f * _e819) * (1f - _e819)));
} else {
phi_6240_ = vec2<f32>(0f, 0f);
}
let _e841 = phi_6240_;
phi_6253_ = (_e821 + _e841);
}
let _e844 = phi_6253_;
phi_6283_ = min(_e672, dot(_e844, _e844));
}
let _e848 = phi_6283_;
let _e850 = P1_[3u];
let _e852 = floor((_e850 * 0.24390244f));
let _e854 = P0_[3u];
local_11 = _e848;
if (_e852 > floor((_e854 * 0.24390244f))) {
let _e858 = P0_;
let _e862 = P0_[3u];
let _e865 = D[3u];
at = (_e858.xyz + (_e722.xyz * (((_e852 * 4.1f) - _e862) / _e865)));
let _e870 = at[2u];
let _e872 = (*ray_1)[2u];
let _e874 = (_e870 / max(_e872, 0.05f));
let _e876 = (*ray_1)[0u];
let _e879 = at[0u];
let _e881 = (*ray_1)[1u];
let _e883 = ldEye[1u];
let _e885 = ldFoc;
let _e887 = vec4<f32>(((_e876 * _e874) - _e879), ((_e881 * _e874) + _e883), (_e874 * _e885), _e852);
who = _e887;
let _e889 = who[2u];
let _e890 = (_e889 > 1f);
phi_1508_ = _e890;
if _e890 {
let _e891 = who[2u];
let _e893 = w2_[2u];
phi_1508_ = (_e891 < _e893);
}
let _e896 = phi_1508_;
phi_1516_ = _e896;
if _e896 {
let _e898 = who[0u];
phi_1516_ = (abs(_e898) < 0.36f);
}
let _e902 = phi_1516_;
phi_1530_ = _e902;
if _e902 {
let _e904 = who[1u];
let _e906 = at[1u];
let _e910 = at[1u];
phi_1530_ = (abs((_e904 - (0.5f * _e906))) < (0.5f * _e910));
}
let _e914 = phi_1530_;
if _e914 {
let _e915 = who[2u];
let _e917 = w1_[2u];
if (_e915 < _e917) {
let _e919 = w1_;
w2_ = _e919;
w1_ = _e887;
} else {
w2_ = _e887;
}
}
}
P0_ = _e720;
S0_ = _e725;
continue;
} else {
break;
}
continuing {
let _e985 = local_11;
phi_6247_ = _e985;
let _e988 = local_12;
phi_6223_ = _e988;
let _e991 = local_13;
phi_6222_ = _e991;
phi_6221_ = (_e678 + 1i);
}
}
let _e923 = local_10;
let _e929 = given.uOwn[6i];
let _e931 = max(-(_e929), 0f);
ldShade = (max((1f - (_e923 / (_e498 * _e498))), 0f) * (1f - _e931));
if (_e931 > 0.5f) {
w2_[2u] = 10000f;
w1_[2u] = 10000f;
}
phi_6279_ = 0i;
loop {
let _e938 = phi_6279_;
if (_e938 < 2i) {
let _e941 = w1_;
let _e942 = w2_;
let _e944 = select(_e942, _e941, vec4((_e938 == 0i)));
who_1 = _e944;
let _e946 = who_1[2u];
let _e947 = (_e946 > 9000f);
phi_1601_ = _e947;
if !(_e947) {
let _e950 = ldMan[0u];
phi_1601_ = (_e950 > 0.9f);
}
let _e953 = phi_1601_;
if _e953 {
break;
}
let _e954 = ldAlong;
let _e957 = who_1[3u];
let _e961 = ldPx;
let _e963 = who_1[2u];
let _e965 = ldFoc;
param_273 = _e944.xy;
param_274 = sin(((_e954 * 2.6f) + (_e957 * 2.4f)));
param_275 = (((1.2f * _e961) * _e963) / _e965);
let _e968 = ldPerson_f((&param_273), (&param_274), (&param_275));
let _e970 = ldMan[0u];
if (_e968 > _e970) {
let _e977 = ldR;
ldMan = (vec4<f32>(_e968, _e944.x, _e944.y, _e944.z) + vec4<f32>(0f, 0f, 0f, (0.8f * _e977)));
}
continue;
} else {
break;
}
continuing {
phi_6279_ = (_e938 + 1i);
}
}
return;
}
fn ldStreet_f(p_7: ptr<function, vec2<f32>>, ray_2: ptr<function, vec3<f32>>) {
var b_2: vec2<f32>;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
var q_4: vec2<f32>;
var param_288: f32;
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var phi_1983_: bool;
let _e477 = ldEye[1u];
let _e479 = (*ray_2)[1u];
let _e483 = min((_e477 / max(-(_e479), 0.002f)), 80f);
let _e484 = ldEye;
let _e486 = (*ray_2);
ldG = (_e484.xz + (_e486.xz * _e483));
let _e490 = (*ray_2)[1u];
let _e491 = (_e490 < 0f);
phi_1983_ = _e491;
if !(_e491) {
let _e494 = given.uVar;
phi_1983_ = (_e494 < 0.5f);
}
let _e497 = phi_1983_;
if _e497 {
let _e498 = ldG;
let _e499 = ldE;
let _e502 = ldG;
let _e503 = ldN;
b_2 = vec2<f32>((dot(_e498, _e499) * 1.6666666f), (dot(_e502, _e503) * 2.7027028f));
let _e508 = b_2[1u];
let _e509 = floor(_e508);
param_276 = _e509;
let _e515 = hash11_f((&param_276));
let _e519 = b_2[0u];
b_2[0u] = (_e519 + ((0.5f * (_e509 - (floor((_e509 / 2f)) * 2f))) + (0.25f * _e515)));
let _e521 = b_2;
let _e522 = floor(_e521);
let _e524 = (fract(_e521) - vec2<f32>(0.5f, 0.5f));
ldStone = vec4<f32>(_e522.x, _e522.y, _e524.x, _e524.y);
let _e530 = ldPx;
let _e532 = (*ray_2)[1u];
param_277 = 0.5f;
param_278 = 0.06f;
param_279 = ((_e530 * _e483) / max(-(_e532), 0.002f));
let _e536 = ldS_f((&param_277), (&param_278), (&param_279));
ldFade = _e536;
let _e538 = ldStone[2u];
param_280 = 0.39f;
param_281 = 0.48f;
param_282 = abs(_e538);
let _e540 = ldS_f((&param_280), (&param_281), (&param_282));
let _e542 = ldStone[3u];
param_283 = 0.35f;
param_284 = 0.47f;
param_285 = abs(_e542);
let _e544 = ldS_f((&param_283), (&param_284), (&param_285));
let _e546 = ldFade;
ldJoint = (max(_e540, _e544) * _e546);
let _e548 = ldStone;
param_286 = _e548.xy;
let _e550 = hash21_f((&param_286));
let _e551 = ldFade;
ldTone = mix(0.5f, _e550, _e551);
let _e553 = ldG;
param_287 = (_e553 * 1.4f);
let _e555 = noise_f((&param_287));
ldWorn = _e555;
}
let _e557 = given.uVar;
param_288 = select(0.1f, -0.45f, (_e557 < 0.5f));
let _e560 = rot_f((&param_288));
let _e561 = (*p_7);
let _e562 = (_e560 * _e561);
q_4 = _e562;
let _e565 = given.uTime;
param_289 = ((_e562 * vec2<f32>(1.2f, 3.2f)) + (vec2<f32>(0.021f, -0.023f) * _e565));
let _e568 = noise_f((&param_289));
let _e574 = q_4[0u];
param_290 = (((_e562 * vec2<f32>(3.3f, 7.5f)) + (vec2<f32>(0.033f, -0.04f) * _e565)) + vec2((1.2f * sin((_e574 * 3f)))));
let _e580 = noise_f((&param_290));
ldSmoke = ((_e568 * 0.6f) + (0.4f * _e580));
return;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_291: vec2<f32>;
var param_292: vec3<f32>;
var param_293: vec2<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var param_296: f32;
var param_297: f32;
var param_298: vec2<f32>;
var param_299: vec3<f32>;
var param_300: vec2<f32>;
var param_301: vec2<f32>;
var param_302: f32;
var param_303: vec2<f32>;
var param_304: vec3<f32>;
var param_305: vec3<f32>;
var phi_6338_: f32;
var phi_6339_: vec2<f32>;
var phi_6340_: vec3<f32>;
let _e475 = given.uRes[1u];
ldPx = (1f / _e475);
let _e478 = given.uVar;
let _e479 = (_e478 > 0.5f);
let _e481 = given.uCue;
let _e487 = given.uOwn[2i];
let _e489 = clamp(-(_e487), 0f, 1f);
let _e490 = clamp(_e487, 0f, 1f);
let _e493 = given.uOwn[4i];
let _e495 = clamp(-(_e493), 0f, 1f);
let _e496 = clamp(_e493, 0f, 1f);
let _e499 = given.uOwn[3i];
let _e500 = clamp(_e499, 0f, 1f);
let _e505 = given.uOwn[6i];
let _e507 = max(-(_e505), 0f);
let _e512 = ((select(0.95f, 0.85f, _e479) - (select(0.55f, 0.3f, _e479) * _e507)) + (0.35f * max(_e505, 0f)));
let _e514 = given.uDrone;
let _e518 = ((0.9f + (0.15f * _e514)) + (0.18f * ((4f * _e481) * (1f - _e481))));
ldE = vec2<f32>(sin(_e512), cos(_e512));
let _e523 = ldE[1u];
let _e525 = ldE[0u];
ldN = vec2<f32>(_e523, -(_e525));
let _e529 = given.uTime;
let _e534 = given.uTravel;
ldPh = ((0.25f * sin((_e529 * 0.031f))) - (_e534 * 0.04f));
ldC = ((1.1f + (0.6f * _e489)) - (0.35f * _e490));
ldA = (((2.7f + (0.8f * _e489)) - _e490) * _e518);
ldB = (((3f + (0.7f * _e489)) - (1.1f * _e490)) * _e518);
let _e550 = ldB;
let _e551 = ldB;
let _e553 = ldC;
let _e554 = ldC;
ldRoot = sqrt(((_e550 * _e551) + (_e553 * _e554)));
let _e558 = ldC;
ldFrom = (-15.4f / _e558);
let _e560 = ldC;
ldTo = (14.3f / _e560);
let _e563 = given.uHits;
let _e564 = (1f - _e563);
ldJoltAt = mix(-4.5f, 6f, _e564);
ldJolt = ((2f * _e563) * _e564);
ldR = (0.43f * exp2(((_e499 * 0.8f) - (0.4f * clamp(-(_e499), 0f, 1f)))));
ldUp = (0.75f + (0.35f * _e500));
ldAlong = (_e534 * 0.55f);
let _e578 = (4.5f * _e495);
ldFocus = ((6.5f + _e578) - _e496);
if !(_e479) {
ldEye = vec3<f32>(0f, ((7f + _e578) - (2.6f * _e496)), 0f);
ldFoc = (1.05f + (0.2f * _e495));
ldHigh = (2.7f + (0.4f * _e500));
ldO = vec2<f32>(0f, ((8.2f - (3.4f * _e495)) - (0.4f * _e496)));
phi_6338_ = (((0.72f + (0.5f * _e495)) - (0.22f * _e496)) - (0.42f * _e507));
} else {
ldEye = vec3<f32>(0f, 1.1f, 0f);
ldFoc = ((0.9f + (0.6f * _e495)) - (0.2f * _e496));
ldHigh = (2.4f + (0.4f * _e500));
ldO = vec2<f32>(0f, ((8.6f + (5f * _e495)) - _e496));
phi_6338_ = -0.02f;
}
let _e612 = phi_6338_;
let _e613 = sin(_e612);
let _e615 = cos(_e612);
ldF = vec3<f32>(0f, -(_e613), _e615);
ldU = vec3<f32>(0f, _e615, _e613);
let _e618 = (*p_8);
let _e619 = ldF;
let _e620 = ldFoc;
let _e623 = (*p_8)[0u];
let _e626 = ldU;
let _e628 = (*p_8)[1u];
let _e630 = (((_e619 * _e620) + vec3<f32>(_e623, 0f, 0f)) + (_e626 * _e628));
let _e631 = ldFoc;
let _e634 = ldF[1u];
let _e637 = ldU[1u];
let _e639 = (*p_8)[1u];
let _e640 = (((-(_e631) * _e634) / _e637) - _e639);
ldFlip = 1f;
let _e641 = (*p_8);
param_291 = _e641;
param_292 = _e630;
ldStreet_f((&param_291), (&param_292));
phi_6339_ = _e618;
if (_e479 && (_e640 > 0f)) {
let _e646 = given.uOwn[5i];
let _e649 = (_e640 + 0.05f);
let _e651 = ldFade;
let _e652 = (1f - max(clamp(_e646, 0f, 1f), _e507));
let _e654 = ldStone;
let _e657 = ldStone;
param_293 = _e657.xy;
let _e659 = hash22_f((&param_293));
let _e665 = (*p_8)[0u];
param_294 = vec2<f32>(((_e665 * (1f / _e649)) * 1.5f), ((7f / _e649) + (_e529 * 0.2f)));
let _e672 = noise_f((&param_294));
param_295 = 0f;
param_296 = 0.2f;
param_297 = _e640;
let _e675 = ldS_f((&param_295), (&param_296), (&param_297));
let _e678 = ldJoint;
ldJoint = (_e678 * _e652);
ldFlip = -1f;
phi_6339_ = ((_e618 + (((vec2<f32>(0.03f, 0.06f) * _e654.zw) + ((_e659 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.012f, 0.03f))) * (_e651 * _e652))) + ((vec2<f32>(0.008f, 0.022f) * (_e672 - 0.5f)) * _e675));
}
let _e681 = phi_6339_;
param_298 = _e681;
param_299 = _e630;
ldTrace_f((&param_298), (&param_299));
if _e479 {
let _e682 = (*p_8);
param_300 = _e682;
param_301 = _e681;
param_302 = _e640;
let _e683 = ldNight_f((&param_300), (&param_301), (&param_302));
phi_6340_ = _e683;
} else {
let _e684 = (*p_8);
param_303 = _e684;
param_304 = _e630;
let _e685 = ldDusk_f((&param_303), (&param_304));
phi_6340_ = _e685;
}
let _e687 = phi_6340_;
param_305 = _e687;
let _e688 = screenOf_f((&param_305));
return _e688;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_306: f32;
var phi_6341_: f32;
let _e461 = given.uStand[0u];
param_306 = _e461;
let _e462 = rot_f((&param_306));
let _e463 = (*p_9);
(*p_9) = (_e462 * _e463);
let _e467 = given.uBend[0u];
if (_e467 > 1.5f) {
let _e469 = (6.2831855f / _e467);
let _e470 = (*p_9);
let _e471 = length(_e470);
if (_e471 > 0.00001f) {
let _e474 = (*p_9)[1u];
let _e476 = (*p_9)[0u];
phi_6341_ = atan2(_e474, _e476);
} else {
phi_6341_ = 0f;
}
let _e479 = phi_6341_;
let _e486 = abs(((_e479 - (floor((_e479 / _e469)) * _e469)) - (3.1415927f / _e467)));
(*p_9) = (vec2<f32>(cos(_e486), sin(_e486)) * _e471);
}
let _e493 = given.uBend[1u];
let _e495 = (*p_9);
let _e496 = (*p_9);
let _e501 = (*p_9);
(*p_9) = (_e501 * max(0.2f, (1f + ((0.55f * _e493) * dot(_e495, _e496)))));
let _e505 = given.uBend[2u];
let _e508 = (*p_9)[1u];
let _e511 = given.uTime;
let _e515 = (*p_9)[1u];
let _e523 = (*p_9)[0u];
let _e528 = (*p_9)[0u];
let _e537 = (*p_9);
(*p_9) = (_e537 + (vec2<f32>((sin(((_e508 * 9f) + (_e511 * 0.53f))) + (0.6f * sin(((_e515 * 21f) - (_e511 * 0.71f))))), (sin(((_e523 * 8f) - (_e511 * 0.47f))) + (0.6f * sin(((_e528 * 19f) + (_e511 * 0.67f)))))) * (0.02f * _e505)));
let _e539 = (*p_9);
let _e542 = given.uStand[3u];
let _e546 = given.uStand;
return ((_e539 / vec2(_e542)) + _e546.yz);
}
fn main_1() {
var param_307: vec2<f32>;
var param_308: vec2<f32>;
var param_309: vec3<f32>;
var param_310: vec2<f32>;
var param_311: vec3<f32>;
var param_312: f32;
var param_313: vec3<f32>;
var param_314: vec2<f32>;
var phi_6209_: vec2<f32>;
var phi_6210_: vec3<f32>;
ldStone = vec4<f32>(0f, 0f, 0f, 0f);
ldJoint = 0f;
ldTone = 0.5f;
ldWorn = 0.5f;
ldFade = 0f;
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
phi_6209_ = _e489;
if _e492 {
param_307 = _e489;
let _e493 = worldStand_f((&param_307));
phi_6209_ = _e493;
}
let _e495 = phi_6209_;
param_308 = _e495;
let _e496 = render_f((&param_308));
let _e497 = max(_e496, vec3<f32>(0f, 0f, 0f));
phi_6210_ = _e497;
if _e492 {
param_309 = _e497;
param_310 = _e484;
let _e498 = worldColour_f((&param_309), (&param_310));
phi_6210_ = _e498;
}
let _e500 = phi_6210_;
param_311 = _e500;
let _e502 = given.uHue;
param_312 = _e502;
let _e503 = hueShift_f((&param_311), (&param_312));
param_313 = _e503;
let _e504 = grade_f((&param_313));
let _e506 = given.uTime;
param_314 = (_e478 + vec2((fract(_e506) * 91.7f)));
let _e511 = hash21_f((&param_314));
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
