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
@group(0) @binding(0)
var<storage> given: U;
var<private> seSunC: vec3<f32>;
var<private> seShade: vec3<f32>;
var<private> seSea: vec3<f32>;
var<private> seSkyC: vec3<f32>;
var<private> seWhite: vec3<f32>;
var<private> seWind: f32;
var<private> seTurn: mat2x2<f32>;
var<private> seR: f32;
var<private> seTurn2_: mat2x2<f32>;
var<private> seW: vec2<f32>;
var<private> seN: f32;
var<private> seDens: f32;
var<private> seCover: f32;
var<private> seAns: f32;
var<private> sePc: f32;
var<private> seDeep: f32;
var<private> seRough: f32;
var<private> sePx: f32;
var<private> seOpen: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e444 = (*p);
(*p) = fract((_e444 * vec2<f32>(105.354f, 406.228f)));
let _e447 = (*p);
let _e448 = (*p);
let _e451 = (*p);
(*p) = (_e451 + vec2(dot(_e447, (_e448 + vec2<f32>(47.04f, 47.04f)))));
let _e455 = (*p)[0u];
let _e457 = (*p)[1u];
return fract((_e455 * _e457));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e444 = (*c);
let _e452 = (*c)[2u];
let _e456 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e444.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e456)) * _e452);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e446 = (*c_1);
let _e451 = (*c_1);
let _e457 = (*c_1)[2u];
let _e459 = (*c_1)[1u];
let _e462 = mix(vec4<f32>(_e446.z, _e446.y, -1f, 0.6666667f), vec4<f32>(_e451.y, _e451.z, 0f, -0.33333334f), vec4(step(_e457, _e459)));
q = _e462;
let _e465 = (*c_1)[0u];
let _e470 = (*c_1)[0u];
let _e475 = q[0u];
let _e476 = (*c_1)[0u];
r = mix(vec4<f32>(_e462.x, _e462.y, _e462.w, _e465), vec4<f32>(_e470, _e462.y, _e462.z, _e462.x), vec4(step(_e475, _e476)));
let _e481 = r[0u];
let _e483 = r[3u];
let _e485 = r[1u];
let _e487 = (_e481 - min(_e483, _e485));
let _e489 = r[2u];
let _e490 = r[3u];
let _e491 = r[1u];
let _e498 = r[0u];
let _e501 = r[0u];
return vec3<f32>(abs((_e489 + ((_e490 - _e491) / ((6f * _e487) + 0.000001f)))), (_e487 / (_e498 + 0.000001f)), _e501);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5322_: bool;
let _e448 = given.uCalm;
let _e449 = (_e448 <= 0f);
phi_5322_ = _e449;
if _e449 {
let _e451 = given.uPull;
phi_5322_ = (_e451 <= 0f);
}
let _e454 = phi_5322_;
if _e454 {
let _e455 = (*c_2);
return _e455;
}
let _e456 = (*c_2);
param = _e456;
let _e457 = gradeToHsv_f((&param));
h = _e457;
let _e459 = given.uArcMid;
let _e461 = given.uArcWide;
let _e463 = h[0u];
let _e471 = h[1u];
let _e474 = h[2u];
param_1 = vec3<f32>(fract((_e459 + (_e461 * sin((6.2831855f * (_e463 - 0.32f)))))), (_e471 * 0.9f), _e474);
let _e476 = gradeToRgb_f((&param_1));
let _e477 = (*c_2);
let _e479 = given.uPull;
(*c_2) = mix(_e477, _e476, vec3(_e479));
let _e482 = (*c_2);
let _e484 = (*c_2);
(*c_2) = mix(_e484, vec3(dot(_e482, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e448));
let _e488 = min(_e448, 0.5f);
let _e489 = (*c_2);
return ((_e489 * (1f - (0.2f * _e488))) + vec3((0.024f * _e488)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e445 = (*turn);
let _e446 = (_e445 * 6.2831855f);
let _e447 = cos(_e446);
let _e448 = (*c_3);
let _e450 = (*c_3);
let _e455 = (*c_3);
return (((_e448 * _e447) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e450) * sin(_e446))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e455)) * (1f - _e447)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e444 = (*c_4);
return dot(_e444, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5602_: f32;
var phi_5603_: vec3<f32>;
var phi_5604_: f32;
let _e448 = (*c_5);
let _e452 = given.uTouch[0u];
(*c_5) = (min(_e448, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e452)));
let _e456 = (*c_5);
let _e459 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e456, vec3((1f + (select(1.1f, 0.7f, (_e459 < 0f)) * _e459)))), vec3<f32>(0f, 0f, 0f));
let _e467 = (*c_5);
param_2 = _e467;
let _e468 = worldLight_f((&param_2));
let _e471 = given.uTouch[3u];
phi_5602_ = _e468;
if (_e471 > 0f) {
let _e473 = (*c_5);
(*c_5) = max((_e473 + vec3((_e471 * (1f - (2f * min(_e468, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e481 = (*c_5);
param_3 = _e481;
let _e482 = worldLight_f((&param_3));
phi_5602_ = _e482;
}
let _e484 = phi_5602_;
let _e486 = given.uToned;
if (_e486 > 0f) {
let _e488 = clamp(_e484, 0f, 1f);
if (_e488 < 0.5f) {
let _e492 = given.uTones[0i];
let _e495 = given.uTones[1i];
phi_5603_ = mix(_e492, _e495, vec3(smoothstep(0f, 0.5f, _e488)));
} else {
let _e501 = given.uTones[1i];
let _e504 = given.uTones[2i];
phi_5603_ = mix(_e501, _e504, vec3(smoothstep(0.5f, 1f, _e488)));
}
let _e509 = phi_5603_;
let _e510 = (*c_5);
(*c_5) = mix(_e510, _e509, vec3(_e486));
}
let _e513 = (*c_5);
param_4 = _e513;
let _e514 = worldLight_f((&param_4));
let _e516 = (*c_5);
let _e519 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e514), _e516, vec3((1f + (select(1.2f, 1f, (_e519 < 0f)) * _e519)))), vec3<f32>(0f, 0f, 0f));
let _e529 = given.uMist[3u];
if (_e529 > 0f) {
let _e532 = (*p_1)[1u];
let _e534 = clamp((0.5f + _e532), 0f, 1f);
let _e536 = given.uMistFrom;
if (_e536 < 0f) {
phi_5604_ = mix(1f, (1f - _e534), -(_e536));
} else {
phi_5604_ = mix(1f, _e534, _e536);
}
let _e543 = phi_5604_;
let _e544 = (*c_5);
let _e546 = given.uMist;
(*c_5) = mix(_e544, _e546.xyz, vec3(clamp((_e529 * mix(1f, (1.4f * _e543), abs(_e536))), 0f, 1f)));
}
let _e555 = (*c_5);
let _e557 = given.uEdge;
let _e558 = (*p_1);
return (_e555 * (1f - (_e557 * smoothstep(0.3f, 1.05f, length((_e558 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e444 = (*light);
(*light) = max(_e444, vec3<f32>(0f, 0f, 0f));
let _e446 = (*light);
let _e447 = (*light);
let _e451 = (*light);
(*light) = ((_e446 * (vec3<f32>(1f, 1f, 1f) + (_e447 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e451));
let _e454 = (*light);
return pow(_e454, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e444 = (*a);
let _e445 = cos(_e444);
let _e446 = (*a);
let _e447 = sin(_e446);
return mat2x2<f32>(vec2<f32>(_e445, -(_e447)), vec2<f32>(_e447, _e445));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e449 = (*p_2);
let _e450 = floor(_e449);
let _e451 = (*p_2);
let _e452 = fract(_e451);
f = ((_e452 * _e452) * (vec2<f32>(3f, 3f) - (_e452 * 2f)));
param_5 = _e450;
let _e457 = hash21_f((&param_5));
param_6 = (_e450 + vec2<f32>(1f, 0f));
let _e459 = hash21_f((&param_6));
let _e461 = f[0u];
param_7 = (_e450 + vec2<f32>(0f, 1f));
let _e464 = hash21_f((&param_7));
param_8 = (_e450 + vec2<f32>(1f, 1f));
let _e466 = hash21_f((&param_8));
let _e467 = f[0u];
let _e470 = f[1u];
return mix(mix(_e457, _e459, _e461), mix(_e464, _e466, _e467), _e470);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_5497_: f32;
var phi_5496_: f32;
var phi_5495_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5497_ = 0.5f;
phi_5496_ = 0f;
phi_5495_ = 0i;
loop {
let _e447 = phi_5497_;
let _e449 = phi_5496_;
let _e451 = phi_5495_;
local = _e449;
if (_e451 < 5i) {
let _e453 = (*p_3);
param_9 = _e453;
let _e454 = noise_f((&param_9));
param_10 = 0.5f;
let _e457 = rot_f((&param_10));
let _e458 = (*p_3);
(*p_3) = (((_e457 * _e458) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e447 * 0.5f);
local_2 = (_e449 + (_e447 * _e454));
continue;
} else {
break;
}
continuing {
let _e468 = local_1;
phi_5497_ = _e468;
let _e471 = local_2;
phi_5496_ = _e471;
phi_5495_ = (_e451 + 1i);
}
}
let _e465 = local;
return _e465;
}
fn seFloes_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var b: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var phi_5500_: vec2<f32>;
var phi_5499_: i32;
var phi_5502_: vec2<f32>;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
let _e447 = (*q_1);
b = vec2<f32>(9f, 9f);
phi_5500_ = vec2<f32>(0f, 0f);
phi_5499_ = 0i;
loop {
let _e450 = phi_5500_;
let _e452 = phi_5499_;
local_3 = _e450;
if (_e452 < 9i) {
let _e467 = (floor(_e447) + vec2<f32>(f32(((_e452 - (i32(floor((f32(_e452) / f32(3i)))) * 3i)) - 1i)), f32(((_e452 / 3i) - 1i))));
param_11 = (_e467 + vec2<f32>(31f, 31f));
let _e469 = hash21_f((&param_11));
let _e470 = (*q_1);
let _e478 = (((_e470 - _e467) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e469, fract((_e469 * 57.3f))) - vec2<f32>(0.5f, 0.5f)) * 0.8f));
let _e479 = dot(_e478, _e478);
let _e481 = b[0u];
if (_e479 < _e481) {
let _e483 = b[0u];
b = vec2<f32>(_e479, _e483);
phi_5502_ = _e467;
} else {
let _e486 = b[1u];
b[1u] = min(_e486, _e479);
phi_5502_ = _e450;
}
let _e489 = phi_5502_;
local_4 = _e489;
continue;
} else {
break;
}
continuing {
let _e505 = local_4;
phi_5500_ = _e505;
phi_5499_ = (_e452 + 1i);
}
}
let _e492 = b[1u];
let _e495 = b[0u];
let _e499 = local_3;
param_12 = (_e499 + vec2<f32>(5f, 5f));
let _e501 = hash21_f((&param_12));
return vec2<f32>((sqrt(_e492) - sqrt(_e495)), _e501);
}
fn seE_f(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e446 = (*x);
let _e447 = (*a_1);
let _e449 = (*b_1);
let _e450 = (*a_1);
(*x) = clamp(((_e446 - _e447) / (_e449 - _e450)), 0f, 1f);
let _e454 = (*x);
let _e455 = (*x);
let _e457 = (*x);
return ((_e454 * _e455) * (3f - (2f * _e457)));
}
fn seCrag_f(x_1: ptr<function, f32>) -> vec2<f32> {
var h_1: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var phi_5539_: i32;
var phi_5540_: f32;
var phi_5542_: f32;
var phi_5544_: f32;
h_1 = vec2<f32>(0f, 0f);
phi_5539_ = 0i;
loop {
let _e451 = phi_5539_;
if (_e451 < 3i) {
let _e453 = (_e451 == 0i);
if _e453 {
phi_5540_ = 0.02f;
} else {
phi_5540_ = select(0.29f, -0.16f, (_e451 == 1i));
}
let _e457 = phi_5540_;
if _e453 {
phi_5542_ = 0.2f;
} else {
phi_5542_ = select(0.05f, 0.15f, (_e451 == 1i));
}
let _e461 = phi_5542_;
if _e453 {
phi_5544_ = 0.44f;
} else {
phi_5544_ = select(0.2f, 0.22f, (_e451 == 1i));
}
let _e465 = phi_5544_;
let _e466 = (*x_1);
let _e468 = ((_e466 - _e457) / _e461);
let _e469 = abs(_e468);
let _e470 = (*x_1);
param_13 = vec2<f32>(((_e470 * 13f) + (4f * f32(_e451))), 1f);
let _e476 = noise_f((&param_13));
let _e477 = (*x_1);
param_14 = vec2<f32>((_e477 * 47f), 3f);
let _e480 = noise_f((&param_14));
let _e489 = ((_e465 * (1f - ((_e469 * _e469) * _e469))) * (0.72f + (0.28f * (_e476 + (0.25f * _e480)))));
let _e491 = h_1[0u];
param_15 = -0.05f;
param_16 = 0.05f;
param_17 = (_e489 - _e491);
let _e493 = seE_f((&param_15), (&param_16), (&param_17));
let _e496 = h_1[0u];
let _e501 = h_1[1u];
h_1 = vec2<f32>(max(_e496, select(0f, _e489, (_e469 < 1f))), mix(_e501, _e468, (_e493 * step(_e469, 1f))));
continue;
} else {
break;
}
continuing {
phi_5539_ = (_e451 + 1i);
}
}
let _e506 = h_1[0u];
let _e509 = given.uOwn[6i];
let _e513 = h_1[1u];
return vec2<f32>((_e506 * max(_e509, 0f)), _e513);
}
fn seHeads_f(q_2: ptr<function, vec2<f32>>, seed: ptr<function, f32>, hard: ptr<function, f32>) -> vec3<f32> {
var b_2: vec3<f32>;
var param_18: vec2<f32>;
var phi_5498_: i32;
let _e448 = (*q_2);
let _e451 = (*hard);
b_2 = vec3<f32>(0f, 0f, exp((-0.6f * _e451)));
phi_5498_ = 0i;
loop {
let _e456 = phi_5498_;
if (_e456 < 4i) {
let _e464 = (floor((_e448 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e456 & 1i)), f32((_e456 >> u32(1i)))));
let _e465 = (*seed);
param_18 = (_e464 + vec2(_e465));
let _e468 = hash21_f((&param_18));
let _e470 = fract((_e468 * 91.7f));
let _e471 = (*q_2);
let _e483 = ((((_e471 - _e464) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e468, _e470) - vec2<f32>(0.5f, 0.5f)) * 0.5f)) / vec2((0.62f + (0.2f * fract((_e468 * 37.3f))))));
let _e493 = (*hard);
let _e497 = b_2;
b_2 = (_e497 + (vec3<f32>(_e483.x, _e483.y, 1f) * exp((((1f - dot(_e483, _e483)) - (0.25f * fract((_e470 * 13.3f)))) * _e493))));
continue;
} else {
break;
}
continuing {
phi_5498_ = (_e456 + 1i);
}
}
let _e500 = b_2;
let _e503 = b_2[2u];
let _e505 = (_e500.xy / vec2(_e503));
let _e506 = b_2[2u];
let _e508 = (*hard);
return vec3<f32>(_e505.x, _e505.y, (log(_e506) / _e508));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_268_: bool;
var phi_275_: bool;
var phi_282_: bool;
let _e445 = (*uv)[0u];
let _e446 = (_e445 < 0f);
phi_268_ = _e446;
if !(_e446) {
let _e448 = (*uv)[0u];
phi_268_ = (_e448 > 1f);
}
let _e451 = phi_268_;
phi_275_ = _e451;
if !(_e451) {
let _e454 = (*uv)[1u];
phi_275_ = (_e454 < 0f);
}
let _e457 = phi_275_;
phi_282_ = _e457;
if !(_e457) {
let _e460 = (*uv)[1u];
phi_282_ = (_e460 > 1f);
}
let _e463 = phi_282_;
if _e463 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e464 = (*uv);
let _e465 = textureSample(uMapT, uMapS, _e464);
return _e465;
}
fn seWall_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var s: vec2<f32>;
var rd: vec3<f32>;
var L: vec3<f32>;
var sk: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var hp: vec2<f32>;
var warp: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var pc: vec4<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var c1_: vec3<f32>;
var param_57: f32;
var param_58: vec2<f32>;
var param_59: f32;
var param_60: f32;
var c2_: vec3<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var c3_: vec3<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var n: vec3<f32>;
var param_77: f32;
var param_78: f32;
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
var wv: array<vec4<f32>, 5>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: vec2<f32>;
var rf: vec3<f32>;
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
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var fl: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var cg: vec2<f32>;
var param_123: f32;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: f32;
var param_127: f32;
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
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var bq: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec3<f32>;
var phi_5546_: vec3<f32>;
var phi_5563_: vec3<f32>;
var phi_5567_: vec3<f32>;
var phi_5558_: f32;
var phi_5547_: i32;
var phi_5576_: f32;
var phi_5578_: f32;
var phi_5553_: f32;
var phi_5551_: f32;
var phi_5550_: f32;
var phi_5549_: i32;
var local_5: f32;
var local_6: f32;
var phi_5600_: vec3<f32>;
var phi_5598_: f32;
var phi_5575_: f32;
var phi_5574_: vec3<f32>;
var phi_5573_: f32;
var phi_5588_: f32;
var phi_5582_: vec2<f32>;
var phi_5581_: i32;
var local_7: vec2<f32>;
var phi_5584_: vec3<f32>;
var phi_5583_: vec3<f32>;
var phi_5585_: vec3<f32>;
var local_8: f32;
var phi_5590_: vec3<f32>;
var phi_5596_: vec3<f32>;
var phi_5597_: vec3<f32>;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var local_12: f32;
var local_13: vec2<f32>;
let _e592 = given.uLoop;
let _e593 = (6.2831855f * _e592);
let _e599 = given.uOwn[4i];
let _e602 = given.uOwn[3i];
let _e603 = sePx;
let _e604 = (_e603 * 2.5f);
let _e607 = (select(0.3f, 0.28f, (_e599 < 0f)) * _e599);
let _e609 = (*p_4);
let _e613 = given.uSpace;
let _e621 = ((_e609 - vec2<f32>(0f, (-0.3f + _e607))) / vec2(((0.4f - (0.06f * (_e613 - 0.5f))) - (0.06f * min(_e599, 0f)))));
s = _e621;
let _e623 = (4f + dot(_e621, _e621));
let _e624 = (4f / _e623);
let _e626 = s[0u];
let _e631 = s[1u];
let _e633 = vec3<f32>((_e626 * _e624), ((8f / _e623) - 1f), (_e631 * _e624));
rd = _e633;
let _e634 = _e633.xy;
let _e636 = max(length(_e634), 0.001f);
let _e638 = rd[2u];
let _e639 = (_e638 / _e636);
let _e641 = (_e634 / vec2(_e636));
let _e644 = given.uOwn[2i];
let _e647 = seOpen;
let _e650 = (exp((0.4f * _e644)) * (1f + (0.16f * _e647)));
let _e655 = given.uOwn[0i];
L = normalize(vec3<f32>(-0.8f, -0.3f, ((0.46f + (0.12f * (0.5f - (0.5f * cos(_e593))))) * ((1f + (0.9f * max(-(_e655), 0f))) - (0.4f * max(_e655, 0f))))));
let _e668 = given.uOwn[6i];
let _e670 = max(-(_e668), 0f);
let _e671 = (_e670 > 0f);
if _e671 {
let _e672 = L;
L = normalize(mix(_e672, vec3<f32>(0.2989703f, 0.9467394f, 0.11958813f), vec3(_e670)));
}
let _e676 = L;
let _e677 = _e676.xy;
let _e678 = normalize(_e677);
let _e680 = L[2u];
let _e684 = rd[0u];
let _e686 = rd[1u];
let _e687 = atan2(_e684, _e686);
let _e688 = rd[2u];
let _e689 = max(_e688, 0f);
let _e690 = seSkyC;
let _e692 = seSunC;
let _e696 = seSkyC;
let _e698 = given.uDrone;
let _e708 = ((_e641 * _e636) / vec2((_e689 + 0.35f)));
sk = _e708;
let _e711 = given.uTime;
let _e712 = (_e711 * 0.006f);
let _e714 = sk[0u];
param_19 = ((_e708 * vec2<f32>(2.2f, 15f)) + vec2<f32>(_e712, sin((_e714 * 2f))));
let _e719 = noise_f((&param_19));
let _e722 = sk[0u];
param_20 = ((_e708 * vec2<f32>(5f, 40f)) + vec2((sin((_e722 * 2f)) * 2f)));
let _e728 = noise_f((&param_20));
param_21 = (((_e708 * vec2<f32>(1.3f, 2.6f)) - vec2((_e711 * 0.004f))) + vec2<f32>(4f, 4f));
let _e736 = noise_f((&param_21));
let _e737 = (((0.6f * _e719) + (0.4f * _e728)) * _e736);
let _e738 = seWhite;
let _e739 = seSunC;
let _e743 = given.uKind[1i];
let _e747 = given.uPad;
param_22 = 0.18f;
param_23 = 0.75f;
param_24 = _e737;
let _e752 = seE_f((&param_22), (&param_23), (&param_24));
let _e758 = seSunC;
let _e761 = given.uMic;
let _e767 = (mix(mix((((_e690 * 2.4f) + (_e692 * 0.1f)) + vec3<f32>(0.03f, 0.03f, 0.03f)), (_e696 * (0.75f - (0.2f * _e698))), vec3(pow(_e689, 0.8f))), (_e738 * mix((_e739 * 1.3f), ((_e743 * _e743) + vec3<f32>(0.3f, 0.3f, 0.3f)), vec3((0.4f * _e747)))), vec3((_e752 * (0.2f + (0.6f * _e747))))) + (((_e758 * 0.25f) * _e761) * exp((_e689 * -2f))));
let _e770 = given.uOwn[7i];
let _e771 = max(_e770, 0f);
phi_5546_ = _e767;
if (_e771 > 0f) {
let _e773 = (_e621 * 9f);
let _e774 = floor(_e773);
param_25 = (_e774 + vec2<f32>(2f, 2f));
let _e776 = hash21_f((&param_25));
let _e778 = fract((_e776 * 71f));
let _e789 = (length((((_e773 - _e774) - vec2<f32>(0.25f, 0.25f)) - (vec2<f32>(_e778, fract((_e778 * 23f))) * 0.5f))) / (_e603 * 20.25f));
param_26 = (_e621 * 2f);
let _e792 = noise_f((&param_26));
let _e804 = given.uKeys;
param_27 = 0.2f;
param_28 = 0.6f;
param_29 = _e737;
let _e812 = seE_f((&param_27), (&param_28), (&param_29));
let _e819 = acos(clamp(dot(_e633, vec3<f32>(0.2936101f, 0.7046643f, 0.6459423f)), -1f, 1f));
param_30 = 0.067f;
param_31 = 0.0635f;
param_32 = _e819;
let _e820 = seE_f((&param_30), (&param_31), (&param_32));
let _e821 = _e633.xz;
param_33 = ((_e821 * 34f) + vec2<f32>(3f, 3f));
let _e824 = noise_f((&param_33));
param_34 = (_e821 * 80f);
let _e827 = noise_f((&param_34));
param_35 = 0.35f;
param_36 = 0.7f;
param_37 = ((_e824 * 0.6f) + (_e827 * 0.4f));
let _e830 = seE_f((&param_35), (&param_36), (&param_37));
phi_5546_ = (mix((_e767 + ((((((vec3<f32>(0.9f, 0.92f, 1f) * _e771) * step((0.5f + (0.3f * _e792)), _e776)) * (0.06f + (0.9f * pow(fract((_e776 * 13.7f)), 4f)))) * (1f + _e804)) * exp(((-(_e789) * _e789) * 0.5f))) * (1f - (0.7f * _e812)))), (vec3<f32>(0.92f, 0.9f, 0.82f) * (1.3f - (0.75f * _e830))), vec3((_e820 * _e771))) + ((vec3<f32>(0.5f, 0.6f, 0.8f) * ((1f - _e820) * _e771)) * ((0.1f * exp((_e819 * -4f))) + (0.3f * exp((_e819 * -22f))))));
}
let _e851 = phi_5546_;
phi_5563_ = _e851;
if _e671 {
let _e854 = acos(clamp(dot(_e633, vec3<f32>(0.2996257f, 0.94881475f, 0.099875234f)), -1f, 1f));
let _e855 = seSunC;
param_38 = 0.062f;
param_39 = 0.056f;
param_40 = _e854;
let _e865 = seE_f((&param_38), (&param_39), (&param_40));
phi_5563_ = (_e851 + ((_e855 * _e670) * (((0.75f * exp((_e854 * -3.2f))) + (3f * exp((_e854 * -24f)))) + (5f * _e865))));
}
let _e871 = phi_5563_;
let _e872 = rd[2u];
let _e876 = (0.06f / max((-(_e872) / _e636), 0.0001f));
phi_5567_ = vec3<f32>(0f, 0f, 0f);
phi_5558_ = 1f;
phi_5547_ = 0i;
phi_5576_ = 9f;
loop {
let _e881 = phi_5567_;
let _e883 = phi_5558_;
let _e885 = phi_5547_;
let _e887 = phi_5576_;
phi_5575_ = _e887;
phi_5574_ = _e881;
phi_5573_ = _e883;
if (_e885 < 4i) {
let _e889 = f32(_e885);
let _e892 = ((0.82f + (_e889 * 0.28f)) * _e650);
let _e893 = dot(vec2<f32>(-0.14f, -0.3f), _e641);
let _e901 = (-(_e893) + sqrt(max((((_e893 * _e893) + (_e892 * _e892)) - 0.10960001f), 0f)));
phi_5578_ = _e887;
if (_e885 == 0i) {
if (_e876 < _e901) {
phi_5575_ = _e901;
phi_5574_ = _e881;
phi_5573_ = _e883;
break;
}
phi_5578_ = _e901;
}
let _e905 = phi_5578_;
let _e906 = (_e641 * _e901);
let _e907 = (vec2<f32>(-0.14f, -0.3f) + _e906);
hp = _e907;
let _e908 = (_e901 * _e639);
let _e909 = (_e908 + 0.06f);
let _e911 = hp[0u];
let _e913 = hp[1u];
let _e918 = given.uTravel;
let _e927 = (20f - (2f * _e889));
let _e928 = ((((atan2(_e911, _e913) * 0.15915494f) + 0.5f) + (((_e918 * (0.012f - (0.002f * _e889))) + (_e711 * 0.003f)) * 0.15915494f)) * _e927);
let _e930 = ((6.2831855f * _e892) / _e927);
let _e931 = min(_e602, 0f);
let _e933 = (1f + (0.85f * _e931));
let _e935 = (0.26f * (_e889 - 1f));
let _e938 = (_e909 / _e930);
let _e941 = vec2(_e889);
param_41 = (vec2<f32>((_e928 * 1.1f), (_e938 * 0.9f)) + _e941);
let _e943 = noise_f((&param_41));
param_42 = ((vec2<f32>((_e928 * 0.9f), _e938) + vec2<f32>(9f, 9f)) + _e941);
let _e948 = noise_f((&param_42));
let _e950 = (vec2<f32>(_e943, _e948) * 0.9f);
warp = _e950;
let _e952 = warp[0u];
let _e957 = given.uOwn[5i];
let _e962 = (_e928 + ((0.35f * (_e952 - 0.45f)) - (((_e957 * _e909) / _e930) * 0.7f)));
local_9 = _e905;
phi_5553_ = 0f;
if _e671 {
let _e963 = hp[0u];
let _e964 = hp[1u];
let _e967 = ((atan2(_e963, _e964) - 0.3f) * 1.6129032f);
let _e968 = (_e967 * _e967);
let _e975 = ((_e670 * (1.1f + (0.2f * _e889))) * exp((-(_e968) * _e968)));
let _e977 = seAns;
if (_e909 > ((((_e935 + 0.76f) + (0.35f * _e977)) + (0.5f * max(_e602, 0f))) - _e975)) {
phi_5600_ = _e881;
phi_5598_ = _e883;
continue;
}
phi_5553_ = _e975;
}
let _e986 = phi_5553_;
let _e988 = seAns;
let _e991 = max(_e602, 0f);
if (_e909 > (((_e935 + 0.76f) + (0.35f * _e988)) + (0.5f * _e991))) {
phi_5600_ = _e881;
phi_5598_ = _e883;
continue;
}
let _e996 = ((_e687 * 0.2777778f) + 0.5f);
param_43 = vec2<f32>(_e996, clamp((1f - (_e909 * 0.8333333f)), 0f, 1f));
let _e1001 = piece_f((&param_43));
param_44 = 0f;
param_45 = 0.12f;
param_46 = _e996;
let _e1002 = seE_f((&param_44), (&param_45), (&param_46));
param_47 = 1f;
param_48 = 0.88f;
param_49 = _e996;
let _e1004 = seE_f((&param_47), (&param_48), (&param_49));
let _e1005 = ((_e1001 * _e1002) * _e1004);
pc = _e1005;
let _e1007 = floor((_e962 - 0.5f));
phi_5551_ = 0f;
phi_5550_ = 0.000000001f;
phi_5549_ = 0i;
loop {
let _e1009 = phi_5551_;
let _e1011 = phi_5550_;
let _e1013 = phi_5549_;
local_5 = _e1011;
local_6 = _e1009;
if (_e1013 < 2i) {
let _e1015 = f32(_e1013);
let _e1016 = (_e1007 + _e1015);
let _e1020 = (_e1016 - (floor((_e1016 / _e927)) * _e927));
param_50 = vec2<f32>(_e1020, ((_e889 * 3.7f) + 1f));
let _e1024 = hash21_f((&param_50));
let _e1029 = (((_e962 - _e1007) - _e1015) - 0.5f);
let _e1033 = (0.2f * fract((_e1024 * 71.3f)));
let _e1035 = ((_e1029 - ((_e1024 - 0.5f) * 0.45f)) / (0.58f + _e1033));
let _e1043 = given.uBands[i32((_e1020 - (floor((_e1020 / 16f)) * 16f)))];
let _e1051 = pc[3u];
let _e1054 = seAns;
let _e1076 = abs(_e1029);
param_51 = 0.36f;
param_52 = 1f;
param_53 = _e1076;
let _e1077 = seE_f((&param_51), (&param_52), (&param_53));
param_54 = 1f;
param_55 = 0.6f;
param_56 = _e1076;
let _e1084 = seE_f((&param_54), (&param_55), (&param_56));
let _e1085 = (exp(((((((((_e935 + 0.36f) + (_e1033 * ((1f + _e602) + _e991))) + ((((0.16f * _e1043) + (0.06f * _e1051)) * _e1054) * (0.4f + (0.6f * _e1024)))) - ((((((0.34f + (0.3f * _e602)) * (0.4f + (0.2f * _e889))) * _e930) * _e1035) * _e1035) * (0.6f + (_e1035 * _e1035)))) - (((0.28f + (0.4f * _e991)) + (0.3f * _e1043)) * _e1077)) - (_e935 + 0.16f)) - 0.2f) * 15f)) * _e1084);
local_10 = (_e1009 + (_e1035 * _e1085));
local_11 = (_e1011 + _e1085);
continue;
} else {
break;
}
continuing {
let _e1914 = local_10;
phi_5551_ = _e1914;
let _e1917 = local_11;
phi_5550_ = _e1917;
phi_5549_ = (_e1013 + 1i);
}
}
let _e1091 = local_5;
let _e1092 = (_e1091 + 1f);
let _e1094 = local_6;
let _e1095 = (_e1094 / _e1092);
let _e1101 = vec2<f32>(_e962, _e938);
let _e1103 = (1f + (0.6f * _e931));
param_57 = 0.4f;
let _e1104 = rot_f((&param_57));
let _e1108 = (_e889 * 5f);
param_58 = (((_e1104 * _e1101) * 1.9f) + _e950);
param_59 = _e1108;
param_60 = 11f;
let _e1109 = seHeads_f((&param_58), (&param_59), (&param_60));
c1_ = _e1109;
let _e1113 = c1_[2u];
let _e1116 = (((((_e935 + 0.36f) + (log(_e1092) * 0.06666667f)) - _e986) - _e909) + (((_e930 * 0.24f) * _e1113) * _e1103));
if (_e1116 < (-0.16f * _e930)) {
phi_5600_ = _e881;
phi_5598_ = _e883;
continue;
}
param_61 = 1.1f;
let _e1119 = rot_f((&param_61));
param_62 = 0.7f;
let _e1124 = rot_f((&param_62));
let _e1125 = c1_;
param_63 = ((((_e1119 * _e1101) * 4.7f) + (_e950 * 2f)) + ((_e1124 * _e1125.xy) * 0.35f));
param_64 = (_e1108 + 2f);
param_65 = 9f;
let _e1131 = seHeads_f((&param_63), (&param_64), (&param_65));
c2_ = _e1131;
let _e1134 = c2_[2u];
param_66 = 2f;
let _e1138 = rot_f((&param_66));
param_67 = 0.9f;
let _e1141 = rot_f((&param_67));
let _e1142 = c2_;
param_68 = (((_e1138 * _e1101) * 11f) + ((_e1141 * _e1142.xy) * 0.4f));
param_69 = (_e1108 + 3f);
param_70 = 8f;
let _e1148 = seHeads_f((&param_68), (&param_69), (&param_70));
c3_ = _e1148;
param_71 = -0.4f;
let _e1149 = rot_f((&param_71));
let _e1150 = c1_;
let _e1152 = (_e1149 * _e1150.xy);
c1_[0u] = _e1152.x;
c1_[1u] = _e1152.y;
param_72 = -1.1f;
let _e1157 = rot_f((&param_72));
let _e1158 = c2_;
let _e1160 = (_e1157 * _e1158.xy);
c2_[0u] = _e1160.x;
c2_[1u] = _e1160.y;
param_73 = -2f;
let _e1165 = rot_f((&param_73));
let _e1166 = c3_;
let _e1168 = (_e1165 * _e1166.xy);
c3_[0u] = _e1168.x;
c3_[1u] = _e1168.y;
let _e1175 = c3_[2u];
let _e1178 = ((_e1116 + (((_e930 * 0.1f) * _e1134) * _e1103)) + (((_e930 * 0.035f) * _e1175) * _e1103));
param_74 = 0f;
param_75 = (0.012f + ((_e604 * _e901) * 1.5f));
param_76 = _e1178;
let _e1182 = seE_f((&param_74), (&param_75), (&param_76));
let _e1183 = (_e1182 * _e883);
if (_e1183 < 0.003f) {
phi_5600_ = _e881;
phi_5598_ = _e883;
continue;
}
let _e1187 = ((vec2<f32>(0.14f, 0.3f) - _e906) / vec2(_e892));
let _e1191 = hp[1u];
let _e1192 = hp[0u];
let _e1197 = seRough;
let _e1199 = (0.16f + (0.34f * _e1197));
let _e1202 = c1_[0u];
let _e1204 = c2_[0u];
let _e1207 = c3_[0u];
let _e1212 = c1_[1u];
let _e1214 = c2_[1u];
let _e1217 = c3_[1u];
let _e1223 = (-(max(_e1178, 0f)) / _e930);
let _e1234 = normalize((((vec3<f32>(_e1187.x, _e1187.y, 0f) * 0.85f) + ((vec3<f32>(_e1191, -(_e1192), 0f) / vec3(_e892)) * (((_e1095 * 0.6f) * _e933) + (_e1103 * (((0.85f * _e1202) + (0.5f * _e1204)) + (_e1199 * _e1207)))))) + vec3<f32>(0f, 0f, (((_e1103 * (((0.85f * _e1212) + (0.5f * _e1214)) + (_e1199 * _e1217))) + (1.2f * exp((_e1223 * 3f)))) - 0.1f))));
n = _e1234;
let _e1236 = (dot(_e907, _e678) / _e892);
let _e1246 = c1_[2u];
param_77 = -0.1f;
param_78 = 0.1f;
param_79 = (((_e909 + (((1.15f * _e650) * (sqrt(((_e1236 * _e1236) + 0.75f)) - _e1236)) * (_e680 / length(_e677)))) - 1.2f) - (0.16f * _e1246));
let _e1249 = seE_f((&param_77), (&param_78), (&param_79));
let _e1250 = L;
let _e1256 = c1_[2u];
let _e1259 = c2_[2u];
let _e1262 = c3_[2u];
param_80 = 0.5f;
param_81 = 1.1f;
param_82 = abs(_e1095);
let _e1268 = seE_f((&param_80), (&param_81), (&param_82));
let _e1271 = (clamp((((0.45f + (0.4f * _e1256)) + (0.3f * _e1259)) + (0.16f * _e1262)), 0f, 1f) * (1f - ((0.4f * _e933) * _e1268)));
param_83 = (_e935 + 0.14f);
param_84 = (_e935 + 0.39999998f);
param_85 = _e909;
let _e1274 = seE_f((&param_83), (&param_84), (&param_85));
let _e1275 = seSunC;
let _e1278 = (0.6f * _e1271);
let _e1279 = (0.4f + _e1278);
let _e1281 = seShade;
let _e1289 = n[2u];
let _e1294 = seSunC;
let _e1301 = seSunC;
let _e1304 = given.uKind[3i];
let _e1308 = given.uPhrase;
let _e1313 = seAns;
let _e1323 = seWhite;
let _e1327 = pc[3u];
let _e1332 = pc[3u];
let _e1344 = length(vec2<f32>(((_e687 - (-0.65f + (0.45f * sin(_e593)))) * 4f), ((_e908 + -0.3f) * 4.5f)));
let _e1347 = given.uKind[4i];
let _e1350 = given.uHits;
let _e1356 = c1_[2u];
let _e1360 = c2_[2u];
let _e1366 = given.uEnergy;
let _e1370 = seSunC;
let _e1371 = seWhite;
let _e1375 = given.uCue;
let _e1379 = n[2u];
let _e1388 = (_e881 + (mix((((((((((_e1275 * (clamp(((dot(_e1234, _e1250) * 1.35f) + 0.05f), 0f, 1f) * _e1249)) * 2.1f) * _e1279) + ((((_e1281 * vec3<f32>(0.7f, 0.85f, 1.05f)) * (0.16f + _e1278)) * (0.4f + (0.6f * _e1274))) * (0.7f + (0.5f * _e1289)))) + (((_e1294 * 0.1f) * clamp(dot(_e1234, vec3<f32>(0.86016536f, 0.483843f, -0.161281f)), 0f, 1f)) * _e1279)) + (((mix(_e1301, ((_e1304 * _e1304) * 1.4f), vec3((0.45f * _e1308))) * (0.3f + ((0.7f * _e1308) * _e1313))) * exp((_e1223 * mix(14f, 7f, _e1308)))) * _e1274)) * (_e1323 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + ((_e1005.xyz * 0.8f) / vec3(max(_e1327, 0.2f)))), vec3((0.5f * min(_e1332, 1f)))))) + ((((mix(vec3<f32>(0.8f, 0.85f, 1f), _e1347, vec3<f32>(0.35f, 0.35f, 0.35f)) * _e1350) * exp((-(_e1344) * _e1344))) * ((0.6f + (1.9f * clamp(_e1356, 0f, 1f))) + (0.8f * clamp(_e1360, 0f, 1f)))) * (0.8f + _e1366))) + ((((((_e1370 * _e1371) * 0.5f) * _e1375) * _e1274) * _e1271) * clamp((0.6f + _e1379), 0f, 1f))), _e871, vec3((0.05f * _e889))) * _e1183));
let _e1389 = (_e883 - _e1183);
if (_e1389 < 0.01f) {
phi_5575_ = _e905;
phi_5574_ = _e1388;
phi_5573_ = _e1389;
break;
}
phi_5600_ = _e1388;
phi_5598_ = _e1389;
continue;
} else {
break;
}
continuing {
let _e1392 = phi_5600_;
let _e1394 = phi_5598_;
phi_5567_ = _e1392;
phi_5558_ = _e1394;
phi_5547_ = (_e885 + 1i);
let _e1909 = local_9;
phi_5576_ = _e1909;
}
}
let _e1397 = phi_5575_;
let _e1399 = phi_5574_;
let _e1401 = phi_5573_;
param_86 = -0.3f;
param_87 = 0.8f;
param_88 = -(dot(_e641, _e678));
let _e1406 = seE_f((&param_86), (&param_87), (&param_88));
let _e1407 = seWhite;
let _e1408 = seShade;
let _e1410 = seSunC;
let _e1415 = (_e1407 * mix((_e1408 * 0.75f), (_e1410 * 1.1f), vec3((_e1406 * 0.75f))));
if (_e876 < _e1397) {
let _e1418 = (vec2<f32>(-0.14f, -0.3f) + (_e641 * _e876));
let _e1423 = (1f + ((((_e603 * 100f) * _e876) * _e876) * 16.666668f));
let _e1424 = (1f / _e1423);
let _e1426 = given.uLow;
let _e1431 = given.uOwn[5i];
let _e1434 = ((0.55f + (0.5f * _e1426)) * exp((0.9f * _e1431)));
wv = array<vec4<f32>, 5>(vec4<f32>(0.5f, 0.87f, 92f, 0.6f), vec4<f32>(-0.62f, 0.78f, 131f, 0.7f), vec4<f32>(0.2f, 0.98f, 223f, 1f), vec4<f32>(-0.9f, 0.43f, 347f, 1.3f), vec4<f32>(0.8f, 0.6f, 541f, 1.6f));
let _e1435 = (_e1418 * 22f);
param_89 = _e1435;
let _e1436 = noise_f((&param_89));
param_90 = (_e1435 + vec2<f32>(7f, 7f));
let _e1438 = noise_f((&param_90));
phi_5588_ = 0f;
phi_5582_ = vec2<f32>(0f, 0f);
phi_5581_ = 0i;
loop {
let _e1443 = phi_5588_;
let _e1445 = phi_5582_;
let _e1447 = phi_5581_;
local_7 = _e1445;
local_8 = _e1443;
if (_e1447 < 5i) {
let _e1450 = wv[_e1447];
let _e1455 = wv[_e1447][2u];
let _e1459 = wv[_e1447][3u];
let _e1461 = ((dot((_e1418 + (vec2<f32>(_e1436, _e1438) * 0.016f)), _e1450.xy) * _e1455) + (_e711 * _e1459));
let _e1462 = wv[_e1447][2u];
let _e1466 = (((-(_e1462) * _e604) * _e876) * _e876);
let _e1469 = exp((_e1466 * 5.8333335f));
let _e1470 = (_e1447 < 2i);
let _e1473 = wv[_e1447];
local_12 = (_e1443 + ((sin(_e1461) * _e1469) * select(0.15f, 0.3f, _e1470)));
local_13 = (_e1445 + ((_e1473.xy * cos(_e1461)) * (select(0.1f, 0.14f, _e1470) * _e1469)));
continue;
} else {
break;
}
continuing {
let _e1928 = local_12;
phi_5588_ = _e1928;
let _e1931 = local_13;
phi_5582_ = _e1931;
phi_5581_ = (_e1447 + 1i);
}
}
param_91 = ((_e1418 * vec2<f32>(510f, 620f)) + vec2((_e711 * 0.3f)));
let _e1490 = noise_f((&param_91));
param_92 = ((_e1418 * vec2<f32>(600f, 530f)) - vec2((_e711 * 0.2f)));
let _e1495 = noise_f((&param_92));
let _e1500 = local_7;
let _e1501 = (_e1500 + ((vec2<f32>(_e1490, _e1495) - vec2<f32>(0.5f, 0.5f)) * (0.1f / _e1423)));
let _e1503 = (-(_e1501) * _e1434);
let _e1507 = normalize(vec3<f32>(_e1503.x, _e1503.y, 1f));
let _e1508 = reflect(_e633, _e1507);
rf = _e1508;
let _e1510 = rf[2u];
let _e1511 = abs(_e1510);
let _e1512 = _e1508.xy;
param_93 = -0.3f;
param_94 = 0.8f;
param_95 = -(dot(_e1512, _e678));
let _e1515 = seE_f((&param_93), (&param_94), (&param_95));
let _e1516 = seWhite;
let _e1517 = seShade;
let _e1519 = seSunC;
let _e1526 = seSkyC;
param_96 = 0.2f;
param_97 = 0.75f;
param_98 = _e1511;
let _e1529 = seE_f((&param_96), (&param_97), (&param_98));
let _e1539 = seSea;
let _e1543 = seShade;
let _e1553 = (mix(((_e1539 * (1.3f - (0.4f * _e698))) + (_e1543 * 0.05f)), mix((_e1516 * mix((_e1517 * 0.6f), (_e1519 * 1.1f), vec3(((_e1515 * _e1515) * 0.7f)))), ((_e1526 * 1.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)), vec3(_e1529)), vec3((0.1f + (0.6f * pow((1f - clamp(dot(-(_e633), _e1507), 0f, 1f)), 3f))))) * max((1f + ((1.7f * _e1434) * dot(_e1501, _e641))), 0.25f));
phi_5583_ = _e1553;
if (max(_e668, 0f) > 0f) {
let _e1557 = rf[0u];
let _e1559 = rf[1u];
phi_5584_ = _e1553;
if (_e876 < 0.6f) {
let _e1564 = seShade;
let _e1565 = seWhite;
param_99 = ((atan2(_e1557, _e1559) + 0.02f) * 0.55f);
let _e1569 = seCrag_f((&param_99));
let _e1571 = rf[2u];
param_100 = -0.02f;
param_101 = 0.08f;
param_102 = (_e1569.x - ((abs(_e1571) / max(length(_e1512), 0.05f)) * 0.6f));
let _e1578 = seE_f((&param_100), (&param_101), (&param_102));
phi_5584_ = mix(_e1553, ((_e1564 * _e1565) * 0.06f), vec3(((0.6f / _e1423) * _e1578)));
}
let _e1583 = phi_5584_;
phi_5583_ = _e1583;
}
let _e1585 = phi_5583_;
phi_5585_ = _e1585;
if _e671 {
let _e1586 = seSunC;
let _e1592 = clamp(dot(vec3<f32>(_e1508.x, _e1508.y, _e1511), vec3<f32>(0.2996257f, 0.94881475f, 0.099875234f)), 0f, 1f);
phi_5585_ = (_e1585 + ((_e1586 * _e670) * ((pow(_e1592, 60f) * 2.2f) + (0.4f * pow(_e1592, 8f)))));
}
let _e1601 = phi_5585_;
let _e1602 = seSunC;
let _e1603 = -(_e678);
let _e1613 = given.uHigh;
let _e1617 = given.uKeys;
param_103 = (_e1418 * 170f);
let _e1623 = noise_f((&param_103));
let _e1626 = local_8;
param_104 = 0.55f;
param_105 = 1.1f;
param_106 = (_e1626 + (0.5f * _e1623));
let _e1628 = seE_f((&param_104), (&param_105), (&param_106));
let _e1634 = mix((_e1601 + ((_e1602 * pow(clamp(dot(_e1508, normalize(vec3<f32>(_e1603.x, _e1603.y, 0.5f))), 0f, 1f), 22f)) * ((0.12f + (0.2f * _e1613)) + (2.2f * _e1617)))), _e1415, vec3((((0.75f * _e1628) * max(_e1431, 0f)) * _e1424)));
let _e1636 = max(-(_e770), 0f);
phi_5590_ = _e1634;
if (_e1636 > 0f) {
param_107 = (_e1418 * 12f);
let _e1640 = noise_f((&param_107));
param_108 = (((_e1418 * 10f) + vec2((0.4f * _e1640))) + vec2<f32>(_e712, 0f));
let _e1646 = seFloes_f((&param_108));
fl = _e1646;
let _e1649 = (((_e603 * 25f) * _e876) * _e876);
let _e1651 = (_e1649 * 4.166667f);
let _e1655 = fl[0u];
param_109 = (_e1418 * 70f);
let _e1657 = noise_f((&param_109));
param_110 = 0.05f;
param_111 = (_e1651 + 0.14f);
param_112 = (_e1655 - (0.06f * _e1657));
let _e1660 = seE_f((&param_110), (&param_111), (&param_112));
let _e1662 = fl[1u];
param_113 = 0.05f;
param_114 = 0.09f;
let _e1665 = fl[0u];
param_115 = _e1665;
let _e1666 = seE_f((&param_113), (&param_114), (&param_115));
param_116 = 0.2f;
param_117 = 0.1f;
let _e1667 = fl[0u];
param_118 = _e1667;
let _e1668 = seE_f((&param_116), (&param_117), (&param_118));
let _e1670 = fl[1u];
param_119 = (_e1418 * 60f);
let _e1674 = noise_f((&param_119));
let _e1678 = seSunC;
let _e1682 = seShade;
let _e1686 = seSunC;
phi_5590_ = mix(_e1634, (((vec3<f32>(0.8f, 0.84f, 0.88f) * ((0.78f + (0.28f * _e1670)) + (0.12f * _e1674))) * ((_e1678 * (0.45f + (0.35f * _e1406))) + (_e1682 * 0.7f))) + (((_e1686 * 0.22f) * (_e1666 * _e1668)) * _e1424)), vec3(((_e1660 * step(_e1662, 0.84f)) * _e1636)));
}
let _e1695 = phi_5590_;
param_120 = 0.5f;
param_121 = 1f;
param_122 = dot(_e641, vec2<f32>(0.2996257f, 0.94881475f));
let _e1698 = seE_f((&param_120), (&param_121), (&param_122));
let _e1703 = max((_e1397 - _e876), 0f);
let _e1709 = ((_e876 / _e1397) - 1f);
phi_5596_ = mix(_e1695, _e1415, vec3(((((1f - ((0.6f * _e670) * _e1698)) * 0.55f) * exp((_e1703 * -22f))) + (0.42f * exp((_e1709 * 11.4f))))));
} else {
let _e1719 = max(((_e1397 * _e639) + 0.06f), 0f);
phi_5596_ = mix(((_e871 * _e1401) + _e1399), _e1415, vec3(((0.55f * exp((_e1719 * -26f))) + (0.42f * exp((_e1719 * -110f))))));
}
let _e1731 = phi_5596_;
let _e1732 = max(_e668, 0f);
phi_5597_ = _e1731;
if (_e1732 > 0f) {
let _e1734 = (_e687 + 0.02f);
let _e1737 = ((0.55f * _e639) + 0.06f);
param_123 = (_e1734 * 0.55f);
let _e1739 = seCrag_f((&param_123));
cg = _e1739;
let _e1740 = (_e1734 * 33f);
let _e1744 = vec2<f32>(_e1740, ((_e1737 * 46f) - (_e1734 * 12.1f)));
param_124 = _e1744;
let _e1745 = fbm_f((&param_124));
param_125 = (_e1744 + vec2<f32>(0.5f, -0.5f));
let _e1747 = fbm_f((&param_125));
let _e1749 = cg[0u];
let _e1751 = (_e1745 - 0.5f);
let _e1753 = ((_e1749 - _e1737) + (0.016f * _e1751));
let _e1755 = cg[1u];
let _e1760 = max(_e1753, 0f);
let _e1771 = L;
param_126 = 0.09f;
param_127 = 0f;
param_128 = (_e1753 + (0.1f * _e1751));
let _e1778 = seE_f((&param_126), (&param_127), (&param_128));
let _e1781 = seWhite;
let _e1783 = seSunC;
let _e1786 = seShade;
let _e1794 = max(_e1737, 0f);
param_129 = (_e603 * -1.75f);
param_130 = (_e603 * 1.75f);
param_131 = _e1753;
let _e1803 = seE_f((&param_129), (&param_130), (&param_131));
param_132 = -0.002f;
param_133 = 0.002f;
param_134 = _e1737;
let _e1804 = seE_f((&param_132), (&param_133), (&param_134));
param_135 = 0f;
param_136 = 0.012f;
let _e1806 = cg[0u];
param_137 = _e1806;
let _e1807 = seE_f((&param_135), (&param_136), (&param_137));
let _e1812 = abs(_e1737);
param_138 = 0f;
param_139 = 0.05f;
let _e1817 = cg[0u];
param_140 = _e1817;
let _e1818 = seE_f((&param_138), (&param_139), (&param_140));
param_141 = vec2<f32>(_e1740, (_e711 * 0.4f));
let _e1822 = noise_f((&param_141));
phi_5597_ = mix(mix(_e1731, mix(((mix(vec3<f32>(0.05f, 0.045f, 0.042f), vec3<f32>(0.06f, 0.075f, 0.025f), vec3(_e1778)) * _e1781) * (((_e1783 * clamp(((dot(normalize(vec3<f32>(((1.5f * _e1755) + (1.1f * (_e1747 - _e1745))), -0.8f, ((0.15f + (0.5f * exp((_e1760 * -22f)))) + (1.1f * (_e1745 - _e1747))))), _e1771) * 1.15f) + 0.02f), 0f, 1f)) * 2.6f) + ((_e1786 * vec3<f32>(0.8f, 0.9f, 1.1f)) * clamp((0.1f + (0.5f * _e1745)), 0f, 1f)))), _e1415, vec3(((0.75f * exp((_e1794 * -70f))) + 0.05f))), vec3(((_e1803 * _e1804) * _e1807))), _e1415, vec3(((((_e1732 * 0.6f) * exp((_e1812 * -90f))) * _e1818) * (0.4f + (0.6f * _e1822)))));
}
let _e1829 = phi_5597_;
let _e1830 = (_e711 * 0.031f);
let _e1844 = given.uPhrase;
param_142 = (0.25f + (0.2f * sin((_e1830 + 1f))));
let _e1852 = rot_f((&param_142));
let _e1853 = (*p_4);
let _e1856 = ((_e1852 * (_e1853 - vec2<f32>(((-0.3f + (0.22f * sin(_e1830))) + (0.03f * sin((_e711 * 0.11f)))), (((_e607 + 0.060000002f) + (0.05f * sin((_e711 * 0.047f)))) + (0.03f * _e1844))))) * vec2<f32>(33.333336f, 33.333336f));
bq = _e1856;
param_143 = 0.2f;
param_144 = 0.8f;
param_145 = sin((_e711 * 0.13f));
let _e1862 = seE_f((&param_143), (&param_144), (&param_145));
let _e1866 = bq[0u];
let _e1867 = abs(_e1866);
let _e1869 = bq[1u];
let _e1888 = seWhite;
let _e1889 = seSunC;
param_146 = 1.05f;
param_147 = 0.95f;
param_148 = _e1867;
let _e1897 = seE_f((&param_146), (&param_147), (&param_148));
param_149 = mix(_e1829, (((_e1888 * _e1889) * 1.9f) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((clamp((0.5f - ((min((abs((_e1869 - ((0.35f + ((0.22f * sin((_e711 * 1.7f))) * _e1862)) * ((1.6f * _e1867) - ((1.5f * _e1867) * _e1867))))) - (0.13f * sqrt(clamp((1f - _e1867), 0f, 1f)))), (length((_e1856 - vec2<f32>(0f, -0.02f))) - 0.13f)) / (_e603 * 41.66667f)) * 0.5f)), 0f, 1f) * _e1897)));
let _e1901 = screenOf_f((&param_149));
return _e1901;
}
fn seFib_f(w: ptr<function, vec2<f32>>) -> f32 {
var param_150: vec2<f32>;
var param_151: f32;
var param_152: vec2<f32>;
let _e447 = (*w);
param_150 = (_e447 * 20f);
let _e449 = noise_f((&param_150));
param_151 = 0.6f;
let _e451 = rot_f((&param_151));
let _e452 = (*w);
param_152 = ((_e451 * _e452) * 51f);
let _e455 = noise_f((&param_152));
return ((_e449 * 0.55f) + (_e455 * 0.45f));
}
fn seAt_f(q_3: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e446 = given.uOwn[6i];
let _e448 = max(-(_e446), 0f);
if (_e448 > 0f) {
let _e450 = (*q_3);
let _e452 = (*q_3)[0u];
let _e453 = (*q_3)[0u];
let _e456 = (*q_3)[1u];
let _e457 = (*q_3)[1u];
let _e460 = (*q_3)[0u];
let _e462 = (*q_3)[1u];
(*q_3) = mix(_e450, ((vec2<f32>(((_e452 * _e453) - (_e456 * _e457)), ((2f * _e460) * _e462)) - vec2<f32>(0.19f, 0.06f)) * 1.15f), vec2(_e448));
}
let _e469 = (*q_3);
return _e469;
}
fn seH_f(q_4: ptr<function, vec2<f32>>) -> f32 {
var param_153: vec2<f32>;
var w_1: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var phi_5503_: f32;
var phi_5504_: f32;
let _e459 = (*q_4);
param_153 = _e459;
let _e460 = seAt_f((&param_153));
(*q_4) = _e460;
let _e461 = (*q_4);
let _e462 = length(_e461);
let _e465 = seWind;
param_154 = (_e465 * log((_e462 + 0.07f)));
let _e467 = rot_f((&param_154));
let _e468 = seTurn;
let _e469 = (*q_4);
let _e471 = (_e467 * (_e468 * _e469));
w_1 = _e471;
let _e472 = seR;
let _e474 = seR;
param_155 = (_e472 * 2f);
param_156 = (_e474 * 3.4f);
param_157 = _e462;
let _e476 = seE_f((&param_155), (&param_156), (&param_157));
phi_5503_ = 0f;
if (_e476 < 1f) {
let _e479 = seTurn2_;
let _e480 = (*q_4);
param_158 = ((_e479 * _e480) * 13f);
let _e483 = noise_f((&param_158));
phi_5503_ = ((1f - _e476) * _e483);
}
let _e486 = phi_5503_;
phi_5504_ = _e486;
if (_e476 > 0f) {
param_159 = (_e471 * 6.7f);
let _e489 = noise_f((&param_159));
phi_5504_ = (_e486 + (_e476 * _e489));
}
let _e493 = phi_5504_;
param_160 = ((_e471 * 2.5f) + vec2<f32>(3.1f, 3.1f));
let _e497 = noise_f((&param_160));
let _e501 = ((mix(0.92f, 0.66f, _e476) * _e497) + (mix(0.08f, 0.34f, _e476) * _e493));
let _e503 = (_e493 * (_e493 * 1.6f));
seW = _e471;
seN = _e501;
let _e505 = w_1[0u];
let _e506 = w_1[0u];
let _e509 = w_1[1u];
let _e510 = w_1[1u];
let _e518 = seR;
let _e520 = seR;
let _e528 = given.uPhrase;
let _e530 = w_1[0u];
param_161 = 0.2f;
param_162 = 1f;
param_163 = (_e530 / (_e462 + 0.05f));
let _e533 = seE_f((&param_161), (&param_162), (&param_163));
let _e536 = seCover;
param_164 = -0.03f;
param_165 = 0.3f;
param_166 = (((((_e501 + (0.1f * (((_e505 * _e506) - (_e509 * _e510)) / ((_e462 * _e462) + 0.01f)))) + ((0.2f * _e528) * _e533)) - _e536) - (0.2f * max((_e462 - 0.35f), 0f))) + (0.5f * exp(((-(_e462) * _e462) / max(((6.5f * _e518) * _e520), 0.15f)))));
let _e544 = seE_f((&param_164), (&param_165), (&param_166));
seDens = _e544;
let _e545 = seR;
let _e550 = seR;
let _e554 = (clamp(((_e462 - (_e545 * (0.62f + (0.16f * _e503)))) / (_e550 * 0.85f)), 0f, 1f) * 3f);
let _e555 = fract(_e554);
let _e566 = seR;
let _e569 = seR;
let _e571 = ((_e462 - (_e566 * 1.6f)) / (_e569 * 0.55f));
let _e574 = exp((-(_e571) * _e571));
let _e576 = (*q_4)[1u];
let _e578 = (*q_4)[0u];
let _e582 = ((atan2(_e576, (_e578 + 0.000001f)) * 0.15915494f) + 0.5f);
let _e593 = (((_e582 * 16f) + (0.4f * sin(((_e582 * 18.849556f) + 1f)))) + (0.3f * sin((_e582 * 43.9823f))));
let _e602 = given.uBands[min(i32((_e593 - (floor((_e593 / 16f)) * 16f))), 15i)];
let _e608 = seAns;
let _e610 = seDens;
let _e621 = sePc;
let _e631 = seDeep;
return mix(-(_e631), ((_e610 * ((((0.035f + (0.1f * _e501)) + (0.07f * exp((_e462 * -1.6f)))) + (_e503 * (0.004f + (0.04f * _e574)))) + (0.09f * _e621))) + (_e574 * (0.05f + ((0.03f + (0.13f * _e503)) * ((_e602 * (0.5f - (0.5f * cos((6.2831855f * _e593))))) * _e608))))), ((floor(_e554) + (((_e555 * _e555) * _e555) * ((_e555 * ((6f * _e555) - 15f)) + 10f))) * 0.33333334f));
}
fn seOrbit_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var s_1: vec2<f32>;
var param_167: f32;
var ro: vec3<f32>;
var param_168: f32;
var param_169: vec3<f32>;
var q_5: vec2<f32>;
var param_170: vec2<f32>;
var pc_1: vec4<f32>;
var param_171: vec2<f32>;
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
var param_189: f32;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec2<f32>;
var param_193: vec2<f32>;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec2<f32>;
var c2_1: vec3<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var fl_1: vec2<f32>;
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: vec2<f32>;
var param_236: vec2<f32>;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: vec2<f32>;
var param_245: f32;
var param_246: f32;
var param_247: f32;
var param_248: f32;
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
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: f32;
var param_264: f32;
var param_265: f32;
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
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: vec3<f32>;
var phi_5508_: f32;
var phi_5507_: f32;
var phi_5506_: f32;
var phi_5505_: i32;
var phi_5512_: f32;
var phi_5513_: f32;
var phi_5511_: f32;
var phi_5516_: f32;
var phi_5515_: f32;
var phi_5514_: i32;
var phi_5518_: f32;
var phi_5522_: vec3<f32>;
var phi_5529_: vec3<f32>;
var phi_5538_: vec3<f32>;
var phi_5537_: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
let _e568 = given.uLoop;
let _e569 = (6.2831855f * _e568);
let _e570 = cos(_e569);
let _e575 = given.uOwn[4i];
let _e581 = given.uSpace;
let _e584 = ((0.54f + (select(0.36f, 0.55f, (_e575 < 0f)) * _e575)) + (0.03f * (_e581 - 0.5f)));
param_167 = 0.6f;
let _e592 = rot_f((&param_167));
let _e593 = (*p_5);
s_1 = (_e592 * (_e593 - ((vec2<f32>(0.2f, -0.06f) * (1f - (0.25f * abs(_e575)))) - (vec2<f32>(0f, 0.1f) * max(_e575, 0f)))));
let _e596 = sin(_e584);
let _e597 = cos(_e584);
let _e599 = vec3<f32>(0f, _e596, -(_e597));
ro = (-(_e599) * 3f);
let _e605 = given.uOwn[6i];
let _e606 = max(_e605, 0f);
let _e609 = s_1[1u];
let _e613 = s_1[0u];
let _e616 = normalize((((_e599 * 1.5f) + (vec3<f32>(0f, _e597, _e596) * _e609)) + vec3<f32>(_e613, 0f, 0f)));
let _e617 = (7.7f * _e606);
let _e619 = (_e606 > 0f);
if _e619 {
let _e622 = ro;
let _e623 = (_e622 * (1f + (0.35f * _e606)));
ro = _e623;
ro[0u] = _e623.x;
ro[1u] = _e623.y;
}
let _e629 = ro;
let _e630 = vec3<f32>(0f, 0f, (9f - _e617));
let _e631 = (_e629 + _e630);
let _e632 = dot(_e631, _e616);
let _e633 = (9.2f - _e617);
let _e634 = dot(_e631, _e631);
let _e635 = (_e632 * _e632);
let _e639 = (sqrt(max((_e634 - _e635), 0f)) - _e633);
param_168 = 0.6f;
let _e640 = rot_f((&param_168));
let _e642 = normalize((_e640 * vec2<f32>(-1f, 0.12f)));
let _e646 = given.uOwn[0i];
let _e653 = ((mix(0.3f, 0.42f, (0.5f - (0.5f * _e570))) + (0.5f * max(-(_e646), 0f))) - (0.12f * max(_e646, 0f)));
let _e654 = seSkyC;
let _e657 = seSunC;
let _e660 = given.uMic;
let _e663 = (mix(((_e654 * 1.5f) + vec3<f32>(0.03f, 0.03f, 0.03f)), _e657, vec3<f32>(0.12f, 0.12f, 0.12f)) * (0.9f + (1.2f * _e660)));
let _e664 = max(_e639, 0f);
if (_e639 > 0f) {
param_169 = (vec3<f32>(0.0015f, 0.002f, 0.005f) + (_e663 * ((exp((_e664 * -34f)) * 0.9f) + (0.1f * exp((_e664 * -9f))))));
let _e676 = screenOf_f((&param_169));
return _e676;
}
let _e684 = ro;
let _e686 = (_e684 + (_e616 * (-(_e632) - sqrt(max(((_e635 - _e634) + (_e633 * _e633)), 0f)))));
let _e689 = ((_e686 + _e630) / vec3(_e633));
let _e692 = max(-(dot(_e616, _e689)), 0f);
let _e695 = _e686.xy;
q_5 = _e695;
let _e699 = ((_e616 + (_e689 * _e692)).xy / vec2(max(_e692, 0.22f)));
param_170 = _e695;
let _e700 = seAt_f((&param_170));
let _e701 = length(_e700);
let _e703 = q_5[1u];
let _e705 = q_5[0u];
let _e709 = ((atan2(_e703, (_e705 + 0.000001f)) * 0.15915494f) + 0.5f);
param_171 = vec2<f32>(_e709, clamp(((_e701 - 0.25f) * 0.9090909f), 0f, 1f));
let _e714 = piece_f((&param_171));
pc_1 = _e714;
param_172 = 0f;
param_173 = 0.04f;
param_174 = _e709;
let _e715 = seE_f((&param_172), (&param_173), (&param_174));
param_175 = 1f;
param_176 = 0.96f;
param_177 = _e709;
let _e716 = seE_f((&param_175), (&param_176), (&param_177));
param_178 = 0.2f;
param_179 = 0.4f;
param_180 = _e701;
let _e718 = seE_f((&param_178), (&param_179), (&param_180));
let _e720 = pc_1;
let _e722 = seAns;
pc_1 = ((_e720 * ((_e715 * _e716) * _e718)) * _e722);
let _e725 = pc_1[3u];
sePc = min(_e725, 1f);
param_181 = 0.4f;
param_182 = 0.7f;
param_183 = _e701;
let _e727 = seE_f((&param_181), (&param_182), (&param_183));
param_184 = 0.4f;
param_185 = 0.7f;
param_186 = _e701;
let _e729 = seE_f((&param_184), (&param_185), (&param_186));
param_187 = 0.4f;
param_188 = 0.7f;
param_189 = _e701;
let _e731 = seE_f((&param_187), (&param_188), (&param_189));
phi_5508_ = 1f;
phi_5507_ = 0f;
phi_5506_ = mix(0.26f, 0.17f, _e727);
phi_5505_ = 0i;
phi_5512_ = 0f;
loop {
let _e734 = phi_5508_;
let _e736 = phi_5507_;
let _e738 = phi_5506_;
let _e740 = phi_5505_;
let _e742 = phi_5512_;
phi_5511_ = _e742;
if (_e740 < 11i) {
let _e744 = q_5;
param_190 = _e744;
let _e745 = seH_f((&param_190));
let _e746 = (_e738 - _e745);
local_14 = _e746;
phi_5513_ = _e745;
if ((_e746 < 0f) && (_e740 > 0i)) {
let _e756 = q_5;
let _e757 = (_e756 + (((_e699 * _e736) * _e746) / vec2(max((_e734 - _e746), 0.0001f))));
q_5 = _e757;
param_191 = _e757;
let _e758 = seH_f((&param_191));
phi_5513_ = _e758;
}
let _e760 = phi_5513_;
local_17 = _e760;
if ((_e746 < 0.01f) || (_e701 > 1.5f)) {
phi_5511_ = _e760;
break;
}
let _e765 = clamp((_e746 * mix(0.5f, 0.72f, _e729)), 0.004f, mix(0.055f, 0.2f, _e731));
let _e768 = q_5;
q_5 = (_e768 + (_e699 * _e765));
local_15 = _e765;
local_16 = (_e738 - _e765);
continue;
} else {
break;
}
continuing {
let _e1300 = local_14;
phi_5508_ = _e1300;
let _e1303 = local_15;
phi_5507_ = _e1303;
let _e1306 = local_16;
phi_5506_ = _e1306;
phi_5505_ = (_e740 + 1i);
let _e1310 = local_17;
phi_5512_ = _e1310;
}
}
let _e772 = phi_5511_;
let _e773 = q_5;
param_192 = _e773;
let _e774 = seAt_f((&param_192));
let _e775 = length(_e774);
let _e776 = seDens;
let _e777 = seN;
let _e778 = seW;
let _e779 = seTurn2_;
let _e780 = q_5;
param_193 = _e780;
let _e781 = seAt_f((&param_193));
let _e783 = seTurn2_;
let _e784 = (_e783 * _e642);
let _e785 = q_5;
param_194 = (_e785 + (_e642 * 0.02f));
let _e788 = seH_f((&param_194));
param_195 = _e778;
let _e791 = seFib_f((&param_195));
let _e792 = seW;
param_196 = _e792;
let _e793 = seFib_f((&param_196));
param_197 = 0.7f;
let _e796 = rot_f((&param_197));
param_198 = (((_e796 * (_e779 * _e781)) * 40f) + ((vec2<f32>(_e791, _e777) * 1.4f) * 1.6f));
param_199 = 7f;
param_200 = 14f;
let _e801 = seHeads_f((&param_198), (&param_199), (&param_200));
c2_1 = _e801;
let _e802 = seR;
let _e805 = seR;
let _e807 = ((_e775 - (_e802 * 1.5f)) / (_e805 * 0.9f));
param_201 = 0.95f;
param_202 = 0.4f;
param_203 = _e776;
let _e808 = seE_f((&param_201), (&param_202), (&param_203));
let _e815 = seRough;
param_204 = 0f;
param_205 = 0.25f;
param_206 = _e776;
let _e819 = seE_f((&param_204), (&param_205), (&param_206));
let _e825 = _e801.xy;
param_207 = 0.7f;
let _e826 = rot_f((&param_207));
let _e831 = c2_1[2u];
let _e837 = (((_e788 - _e772) * 50f) + ((((_e793 - _e791) * 0.75f) * _e776) - ((((0.4f * ((((0.1f + (0.4f * _e808)) + exp((-(_e807) * _e807))) * (0.45f + (0.9f * _e815))) * _e819)) * dot(_e825, (_e826 * _e784))) * clamp((_e831 + 0.5f), 0f, 1f)) * 1.3f)));
phi_5516_ = 0.035f;
phi_5515_ = 0f;
phi_5514_ = 0i;
loop {
let _e839 = phi_5516_;
let _e841 = phi_5515_;
let _e843 = phi_5514_;
phi_5518_ = _e841;
if (_e843 < 5i) {
let _e845 = q_5;
param_208 = (_e845 + (_e642 * _e839));
let _e848 = seH_f((&param_208));
let _e855 = max(_e841, (((_e848 - _e772) - (_e839 * _e653)) / (0.012f + (0.1f * _e839))));
let _e856 = (_e839 * 1.6f);
param_209 = 0.5f;
param_210 = 0.9f;
param_211 = _e701;
let _e857 = seE_f((&param_209), (&param_210), (&param_211));
local_18 = _e856;
local_19 = _e855;
if (_e856 > mix(0.4f, 0.1f, _e857)) {
phi_5518_ = _e855;
break;
}
continue;
} else {
break;
}
continuing {
let _e1315 = local_18;
phi_5516_ = _e1315;
let _e1318 = local_19;
phi_5515_ = _e1318;
phi_5514_ = (_e843 + 1i);
}
}
let _e862 = phi_5518_;
let _e863 = clamp(_e862, 0f, 1f);
let _e871 = (1f - _e863);
let _e872 = (clamp((((_e653 - _e837) / sqrt((1f + (_e837 * _e837)))) * 1.7f), 0f, 1f) * _e871);
let _e873 = seDeep;
param_212 = 0.05f;
param_213 = -(_e873);
param_214 = _e772;
let _e875 = seE_f((&param_212), (&param_213), (&param_214));
let _e876 = seSea;
let _e879 = given.uDrone;
let _e883 = q_5;
let _e886 = given.uTime;
param_215 = ((_e883 * 90f) + vec2<f32>((_e886 * 0.3f), 0f));
let _e890 = noise_f((&param_215));
let _e891 = q_5;
param_216 = ((_e891 * 63f) - vec2<f32>(0f, (_e886 * 0.21f)));
let _e896 = noise_f((&param_216));
let _e898 = seSunC;
param_217 = 0.35f;
param_218 = 0.8f;
param_219 = (_e890 * _e896);
let _e902 = seE_f((&param_217), (&param_218), (&param_219));
let _e905 = given.uKeys;
let _e909 = ((_e876 * (1f - ((0.35f * _e875) * _e879))) + (((_e898 * (1f - (0.7f * _e863))) * _e902) * (0.015f + (0.14f * _e905))));
let _e912 = given.uKind[0i];
let _e919 = seSkyC;
let _e921 = seSunC;
let _e925 = given.uCue;
let _e927 = seR;
let _e929 = seR;
param_220 = (_e927 * 1.6f);
param_221 = (_e929 * 0.6f);
param_222 = _e775;
let _e931 = seE_f((&param_220), (&param_221), (&param_222));
let _e933 = (mix(_e909, (_e909 + ((_e912 * _e912) * 0.22f)), vec3((_e875 * _e879))) + ((((_e919 * 0.5f) + (_e921 * 0.12f)) * _e925) * _e931));
let _e936 = given.uOwn[7i];
let _e938 = max(-(_e936), 0f);
phi_5522_ = _e933;
if (_e938 > 0f) {
let _e940 = q_5;
param_223 = (_e940 * 9f);
let _e943 = noise_f((&param_223));
param_224 = ((_e940 * 11f) + vec2((0.5f * _e943)));
let _e947 = seFloes_f((&param_224));
fl_1 = _e947;
let _e948 = q_5;
param_225 = ((_e948 * 2.3f) + vec2<f32>(8f, 8f));
let _e951 = noise_f((&param_225));
param_226 = 0.4f;
param_227 = 0.7f;
param_228 = _e951;
let _e952 = seE_f((&param_226), (&param_227), (&param_228));
let _e956 = fl_1[1u];
let _e959 = fl_1[0u];
let _e960 = q_5;
param_229 = (_e960 * 60f);
let _e962 = noise_f((&param_229));
param_230 = 0.05f;
param_231 = 0.11f;
param_232 = (_e959 - (0.1f * _e962));
let _e965 = seE_f((&param_230), (&param_231), (&param_232));
let _e968 = fl_1[1u];
let _e971 = q_5;
param_233 = (_e971 * 120f);
let _e973 = noise_f((&param_233));
let _e977 = seSunC;
let _e979 = seShade;
phi_5522_ = mix(_e933, ((vec3<f32>(0.72f, 0.76f, 0.8f) * ((0.75f + (0.3f * _e968)) + (0.12f * _e973))) * ((_e977 * 0.62f) + (_e979 * 0.8f))), vec3(((_e965 * (1f - step((0.86f - (0.3f * _e952)), _e956))) * _e938)));
}
let _e987 = phi_5522_;
let _e988 = max(_e936, 0f);
phi_5529_ = _e987;
if (_e988 > 0f) {
let _e990 = q_5;
param_234 = ((_e990 * 2.1f) + vec2<f32>(5.3f, 5.3f));
let _e993 = noise_f((&param_234));
let _e995 = q_5;
param_235 = ((_e995 * 6f) + vec2<f32>(2f, 2f));
let _e998 = noise_f((&param_235));
let _e1001 = q_5;
param_236 = (_e1001 * 17f);
let _e1003 = noise_f((&param_236));
let _e1005 = (((_e993 * 0.65f) + (_e998 * 0.25f)) + (_e1003 * 0.1f));
param_237 = 0.5f;
param_238 = 0.53f;
param_239 = _e1005;
let _e1006 = seE_f((&param_237), (&param_238), (&param_239));
let _e1007 = q_5;
param_240 = ((_e1007 * 7.5f) + vec2<f32>(11f, 11f));
let _e1010 = noise_f((&param_240));
let _e1012 = abs((_e1005 - 0.53f));
param_241 = 0.35f;
param_242 = 0.85f;
param_243 = ((_e1010 + (1.1f * exp((_e1012 * -22f)))) - 0.35f);
let _e1019 = seE_f((&param_241), (&param_242), (&param_243));
let _e1020 = (_e1019 * _e1006);
let _e1021 = q_5;
let _e1022 = (_e1021 * 64f);
let _e1023 = floor(_e1022);
param_244 = (_e1023 + vec2<f32>(3f, 3f));
let _e1025 = hash21_f((&param_244));
let _e1027 = fract((_e1025 * 63.7f));
let _e1035 = length((((_e1022 - _e1023) - vec2<f32>(0.3f, 0.3f)) - (vec2<f32>(_e1027, fract((_e1027 * 17f))) * 0.4f)));
let _e1044 = seSunC;
let _e1053 = given.uKind[3i];
let _e1065 = given.uPhrase;
phi_5529_ = (mix(_e987, ((_e1044 * vec3<f32>(0.022f, 0.026f, 0.02f)) * (0.5f + _e1005)), vec3((_e1006 * _e988))) + (((mix(vec3<f32>(1f, 0.62f, 0.25f), (_e1053 * _e1053), vec3<f32>(0.25f, 0.25f, 0.25f)) * (((exp(((-(_e1035) * _e1035) * 22f)) * step((1f - (0.75f * _e1020)), _e1025)) * (0.7f + (1.6f * _e1027))) + ((0.1f * _e1020) * _e1020))) * _e988) * (0.8f + (0.8f * _e1065))));
}
let _e1071 = phi_5529_;
let _e1072 = pc_1;
let _e1074 = pc_1[3u];
let _e1078 = seWhite;
let _e1081 = sePc;
let _e1086 = seSunC;
let _e1091 = seSunC;
let _e1093 = (1f - _e776);
let _e1097 = seShade;
let _e1115 = seR;
let _e1117 = seR;
param_245 = (_e1115 * 2.2f);
param_246 = (_e1117 * 0.8f);
param_247 = _e775;
let _e1119 = seE_f((&param_245), (&param_246), (&param_247));
param_248 = 0.14f;
param_249 = 0.6f;
param_250 = (_e776 + ((((_e791 - 0.5f) * 2.6f) * _e776) * _e1093));
let _e1130 = seE_f((&param_248), (&param_249), (&param_250));
let _e1131 = seDeep;
let _e1134 = seDeep;
param_251 = (_e1131 * -0.95f);
param_252 = (_e1134 * -0.6f);
param_253 = _e772;
let _e1137 = seE_f((&param_251), (&param_252), (&param_253));
let _e1139 = seDeep;
let _e1142 = seDeep;
param_254 = (_e1139 * -0.97f);
param_255 = (_e1142 * -0.75f);
param_256 = _e772;
let _e1145 = seE_f((&param_254), (&param_255), (&param_256));
let _e1146 = seR;
let _e1148 = seR;
param_257 = (_e1146 * 1.9f);
param_258 = (_e1148 * 1.3f);
param_259 = _e775;
let _e1150 = seE_f((&param_257), (&param_258), (&param_259));
let _e1152 = max((_e1130 * _e1137), (_e1145 * _e1150));
let _e1158 = c2_1[2u];
let _e1165 = given.uHigh;
param_260 = 0.55f;
param_261 = 1f;
param_262 = (((((_e1158 * 0.8f) + (3f * _e777)) + _e791) - 2.1f) + (0.15f * _e1165));
let _e1168 = seE_f((&param_260), (&param_261), (&param_262));
param_263 = 0.3f;
param_264 = 0.6f;
param_265 = _e775;
let _e1171 = seE_f((&param_263), (&param_264), (&param_265));
param_266 = 0.3f;
param_267 = 0.75f;
param_268 = _e692;
let _e1173 = seE_f((&param_266), (&param_267), (&param_268));
let _e1175 = seWhite;
let _e1176 = seSunC;
param_269 = 0.7f;
let _e1177 = rot_f((&param_269));
let _e1187 = seShade;
param_270 = 0.35f;
param_271 = 0.8f;
param_272 = _e791;
let _e1194 = seE_f((&param_270), (&param_271), (&param_272));
let _e1196 = given.uPad;
param_273 = 0.34f;
param_274 = 0.6f;
param_275 = _e777;
let _e1204 = seE_f((&param_273), (&param_274), (&param_275));
let _e1209 = seWhite;
let _e1210 = seSunC;
let _e1214 = given.uKind[1i];
let _e1223 = seR;
let _e1225 = seR;
param_276 = _e1225;
param_277 = (_e1223 * 1.4f);
param_278 = _e775;
let _e1226 = seE_f((&param_276), (&param_277), (&param_278));
let _e1232 = seR;
let _e1235 = q_5;
param_279 = _e1235;
let _e1236 = seAt_f((&param_279));
let _e1241 = (length((_e1236 - ((vec2<f32>(_e570, sin(_e569)) * _e1232) * 1.5f))) / (0.13f + (0.12f * _e606)));
let _e1244 = given.uKind[4i];
let _e1247 = given.uHits;
let _e1253 = c2_1[2u];
let _e1259 = given.uEnergy;
let _e1269 = (mix(mix(mix((_e1071 * (1f - (0.6f * _e863))), (((_e1078 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + ((_e1072.xyz / vec3(max(_e1074, 0.2f))) * 0.7f)), vec3((0.55f * _e1081)))) * ((((_e1086 * _e872) * (1.75f + (0.5f * _e791))) + (((_e1091 * 0.2f) * _e1093) * _e871)) + (((_e1097 * (0.75f + (0.35f * clamp((_e772 * 5f), 0f, 1f)))) * (1.15f - (0.45f * clamp((abs(_e837) * 0.6f), 0f, 1f)))) * (1f - (0.55f * _e875))))) * (1f + (((0.9f * _e925) * _e1119) * (1f - _e872)))), vec3(_e1152)), (_e1175 * ((((_e1176 * (0.75f - (0.6f * dot(_e825, (_e1177 * _e784))))) * (1f - (0.8f * _e863))) * 1.2f) + (_e1187 * 0.6f))), vec3(((((_e1168 * (1f - _e1152)) * _e1171) * _e1173) * 0.85f))), (_e1209 * mix((_e1210 * 1.3f), ((_e1214 * _e1214) + vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((0.3f * _e1196)))), vec3(((((((_e1194 * (0.04f + (0.6f * _e1196))) * exp((_e775 * -0.9f))) * _e1204) * (0.3f + (0.7f * _e1152))) * (1f - _e875)) * _e1226))) + (((((mix(vec3<f32>(0.8f, 0.85f, 1f), _e1244, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1247) * exp((-(_e1241) * _e1241))) * (0.4f + (1.2f * clamp(_e1253, 0f, 1f)))) * (0.8f + _e1259)) * ((1f + (2f * _e606)) + (2f * max(-(_e605), 0f)))));
phi_5538_ = _e663;
phi_5537_ = _e1269;
if _e619 {
let _e1270 = (_e642 * 1f);
param_280 = -0.25f;
param_281 = 0.75f;
param_282 = dot(_e689, normalize(vec3<f32>(_e1270.x, _e1270.y, 0.55f)));
let _e1276 = seE_f((&param_280), (&param_281), (&param_282));
phi_5538_ = (_e663 * mix(1f, (0.1f + _e1276), _e606));
phi_5537_ = (_e1269 * mix(1f, (0.02f + (1.05f * _e1276)), _e606));
}
let _e1285 = phi_5538_;
let _e1287 = phi_5537_;
param_283 = mix(_e1287, (_e1285 * 0.75f), vec3((clamp((pow(max((1f - _e692), 0f), 3f) * 1.3f), 0f, 1f) * 0.7f)));
let _e1297 = screenOf_f((&param_283));
return _e1297;
}
fn seLight_f() {
let _e445 = given.uOwn[0i];
let _e448 = given.uOwn[1i];
let _e456 = given.uTone;
let _e458 = (0.12f * (0.5f - _e456));
let _e459 = vec3(max(-(_e445), 0f));
let _e461 = vec3(max(_e445, 0f));
seSunC = (mix(mix(vec3<f32>(1f, 0.83f, 0.62f), vec3<f32>(1f, 0.98f, 0.95f), _e459), vec3<f32>(1f, 0.45f, 0.2f), _e461) * vec3<f32>((1f + _e458), 1f, (1f - _e458)));
seShade = mix(mix(vec3<f32>(0.25f, 0.26f, 0.48f), vec3<f32>(0.24f, 0.36f, 0.52f), _e459), vec3<f32>(0.22f, 0.1f, 0.27f), _e461);
seSea = mix(mix(vec3<f32>(0.004f, 0.03f, 0.1f), vec3<f32>(0.005f, 0.075f, 0.12f), _e459), vec3<f32>(0.03f, 0.016f, 0.06f), _e461);
seSkyC = mix(mix(vec3<f32>(0.03f, 0.13f, 0.42f), vec3<f32>(0.02f, 0.2f, 0.55f), _e459), vec3<f32>(0.16f, 0.1f, 0.3f), _e461);
let _e473 = vec3(max(-(_e448), 0f));
let _e475 = vec3(max(_e448, 0f));
seWhite = mix(mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.95f, 0.58f, 0.27f), _e473), vec3<f32>(0.075f, 0.07f, 0.085f), _e475);
let _e477 = seShade;
let _e479 = seShade;
seShade = mix(mix(_e477, vec3<f32>(0.3f, 0.15f, 0.13f), _e473), ((_e479 * 1.2f) + vec3<f32>(0.1f, 0.1f, 0.1f)), _e475);
let _e483 = seSea;
seSea = mix(mix(_e483, vec3<f32>(0.1f, 0.025f, 0.012f), _e473), vec3<f32>(0.42f, 0.4f, 0.35f), _e475);
let _e486 = seSkyC;
seSkyC = mix(mix(_e486, vec3<f32>(0.5f, 0.3f, 0.14f), _e473), vec3<f32>(0.5f, 0.5f, 0.46f), _e475);
let _e491 = given.uOwn[7i];
let _e492 = max(_e491, 0f);
if (_e492 > 0f) {
let _e496 = seSunC;
seSunC = (_e496 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.2f, 0.26f, 0.36f), vec3(_e492)));
let _e499 = seShade;
seShade = (_e499 * mix(1f, 0.16f, _e492));
let _e502 = seSea;
seSea = (_e502 * mix(1f, 0.18f, _e492));
let _e505 = seSkyC;
seSkyC = (_e505 * mix(1f, 0.17f, _e492));
}
return;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_284: f32;
var param_285: f32;
var param_286: vec2<f32>;
var param_287: vec2<f32>;
let _e450 = given.uRes[1u];
sePx = (1f / _e450);
seLight_f();
let _e453 = given.uCue;
let _e456 = ((4f * _e453) * (1f - _e453));
seOpen = _e456;
let _e458 = given.uEnergy;
seAns = (0.5f + (1.1f * _e458));
let _e462 = given.uLevel;
let _e467 = given.uOwn[2i];
seR = (((0.185f + (0.012f * _e462)) * exp((0.62f * _e467))) * (1f + (0.35f * _e456)));
let _e475 = given.uDrone;
seDeep = (0.2f + (0.08f * _e475));
let _e479 = given.uTravel;
let _e486 = given.uOwn[5i];
seWind = ((2.1f + (0.05f * sin((_e479 * 0.06f)))) + (select(1.4f, 4.2f, (_e486 < 0f)) * _e486));
let _e493 = given.uOwn[3i];
seCover = ((0.3f + (0.16f * _e493)) - (0.03f * _e462));
let _e499 = given.uTexture;
seRough = (0.35f + (0.6f * _e499));
let _e504 = given.uTime;
param_284 = ((_e479 * 0.006f) + (_e504 * 0.002f));
let _e507 = rot_f((&param_284));
seTurn = _e507;
param_285 = ((_e479 * 0.009f) + (_e504 * 0.003f));
let _e511 = rot_f((&param_285));
seTurn2_ = _e511;
let _e513 = given.uVar;
if (_e513 < 0.5f) {
let _e515 = (*p_6);
param_286 = _e515;
let _e516 = seOrbit_f((&param_286));
return _e516;
}
let _e517 = (*p_6);
param_287 = _e517;
let _e518 = seWall_f((&param_287));
return _e518;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_288: f32;
var phi_5601_: f32;
let _e447 = given.uStand[0u];
param_288 = _e447;
let _e448 = rot_f((&param_288));
let _e449 = (*p_7);
(*p_7) = (_e448 * _e449);
let _e453 = given.uBend[0u];
if (_e453 > 1.5f) {
let _e455 = (6.2831855f / _e453);
let _e456 = (*p_7);
let _e457 = length(_e456);
if (_e457 > 0.00001f) {
let _e460 = (*p_7)[1u];
let _e462 = (*p_7)[0u];
phi_5601_ = atan2(_e460, _e462);
} else {
phi_5601_ = 0f;
}
let _e465 = phi_5601_;
let _e472 = abs(((_e465 - (floor((_e465 / _e455)) * _e455)) - (3.1415927f / _e453)));
(*p_7) = (vec2<f32>(cos(_e472), sin(_e472)) * _e457);
}
let _e479 = given.uBend[1u];
let _e481 = (*p_7);
let _e482 = (*p_7);
let _e487 = (*p_7);
(*p_7) = (_e487 * max(0.2f, (1f + ((0.55f * _e479) * dot(_e481, _e482)))));
let _e491 = given.uBend[2u];
let _e494 = (*p_7)[1u];
let _e497 = given.uTime;
let _e501 = (*p_7)[1u];
let _e509 = (*p_7)[0u];
let _e514 = (*p_7)[0u];
let _e523 = (*p_7);
(*p_7) = (_e523 + (vec2<f32>((sin(((_e494 * 9f) + (_e497 * 0.53f))) + (0.6f * sin(((_e501 * 21f) - (_e497 * 0.71f))))), (sin(((_e509 * 8f) - (_e497 * 0.47f))) + (0.6f * sin(((_e514 * 19f) + (_e497 * 0.67f)))))) * (0.02f * _e491)));
let _e525 = (*p_7);
let _e528 = given.uStand[3u];
let _e532 = given.uStand;
return ((_e525 / vec2(_e528)) + _e532.yz);
}
fn main_1() {
var param_289: vec2<f32>;
var param_290: vec2<f32>;
var param_291: vec3<f32>;
var param_292: vec2<f32>;
var param_293: vec3<f32>;
var param_294: f32;
var param_295: vec3<f32>;
var param_296: vec2<f32>;
var phi_5493_: vec2<f32>;
var phi_5494_: vec3<f32>;
let _e452 = gl_FragCoord_1[0u];
let _e455 = given.uRes[1u];
let _e457 = gl_FragCoord_1[1u];
let _e459 = gl_FragCoord_1;
let _e464 = vec4<f32>(_e452, (_e455 - _e457), _e459.z, _e459.w).xy;
let _e466 = given.uRes;
let _e470 = ((_e464 - (_e466 * 0.5f)) / vec2(_e455));
let _e472 = given.uSize;
let _e475 = (_e470 / vec2((0.5f + _e472)));
let _e477 = given.uWorld;
let _e478 = (_e477 > 0.5f);
phi_5493_ = _e475;
if _e478 {
param_289 = _e475;
let _e479 = worldStand_f((&param_289));
phi_5493_ = _e479;
}
let _e481 = phi_5493_;
param_290 = _e481;
let _e482 = render_f((&param_290));
let _e483 = max(_e482, vec3<f32>(0f, 0f, 0f));
phi_5494_ = _e483;
if _e478 {
param_291 = _e483;
param_292 = _e470;
let _e484 = worldColour_f((&param_291), (&param_292));
phi_5494_ = _e484;
}
let _e486 = phi_5494_;
param_293 = _e486;
let _e488 = given.uHue;
param_294 = _e488;
let _e489 = hueShift_f((&param_293), (&param_294));
param_295 = _e489;
let _e490 = grade_f((&param_295));
let _e492 = given.uTime;
param_296 = (_e464 + vec2((fract(_e492) * 91.7f)));
let _e497 = hash21_f((&param_296));
let _e502 = clamp((_e490 + vec3(((_e497 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e502.x, _e502.y, _e502.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
