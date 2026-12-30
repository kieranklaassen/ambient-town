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
var<private> ldAt: vec2<f32>;
var<private> ldStir: f32;
var<private> ldFell: f32;
var<private> ldEdge: f32;
var<private> ldP: f32;
var<private> ldPx: f32;
var<private> ldOut: f32;
var<private> ldFold: f32;
var<private> ldFar: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e446 = (*p);
(*p) = fract((_e446 * vec2<f32>(105.354f, 406.228f)));
let _e449 = (*p);
let _e450 = (*p);
let _e453 = (*p);
(*p) = (_e453 + vec2(dot(_e449, (_e450 + vec2<f32>(47.04f, 47.04f)))));
let _e457 = (*p)[0u];
let _e459 = (*p)[1u];
return fract((_e457 * _e459));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e446 = (*c);
let _e454 = (*c)[2u];
let _e458 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e446.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e458)) * _e454);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e448 = (*c_1);
let _e453 = (*c_1);
let _e459 = (*c_1)[2u];
let _e461 = (*c_1)[1u];
let _e464 = mix(vec4<f32>(_e448.z, _e448.y, -1f, 0.6666667f), vec4<f32>(_e453.y, _e453.z, 0f, -0.33333334f), vec4(step(_e459, _e461)));
q = _e464;
let _e467 = (*c_1)[0u];
let _e472 = (*c_1)[0u];
let _e477 = q[0u];
let _e478 = (*c_1)[0u];
r = mix(vec4<f32>(_e464.x, _e464.y, _e464.w, _e467), vec4<f32>(_e472, _e464.y, _e464.z, _e464.x), vec4(step(_e477, _e478)));
let _e483 = r[0u];
let _e485 = r[3u];
let _e487 = r[1u];
let _e489 = (_e483 - min(_e485, _e487));
let _e491 = r[2u];
let _e492 = r[3u];
let _e493 = r[1u];
let _e500 = r[0u];
let _e503 = r[0u];
return vec3<f32>(abs((_e491 + ((_e492 - _e493) / ((6f * _e489) + 0.000001f)))), (_e489 / (_e500 + 0.000001f)), _e503);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6190_: bool;
let _e450 = given.uCalm;
let _e451 = (_e450 <= 0f);
phi_6190_ = _e451;
if _e451 {
let _e453 = given.uPull;
phi_6190_ = (_e453 <= 0f);
}
let _e456 = phi_6190_;
if _e456 {
let _e457 = (*c_2);
return _e457;
}
let _e458 = (*c_2);
param = _e458;
let _e459 = gradeToHsv_f((&param));
h = _e459;
let _e461 = given.uArcMid;
let _e463 = given.uArcWide;
let _e465 = h[0u];
let _e473 = h[1u];
let _e476 = h[2u];
param_1 = vec3<f32>(fract((_e461 + (_e463 * sin((6.2831855f * (_e465 - 0.32f)))))), (_e473 * 0.9f), _e476);
let _e478 = gradeToRgb_f((&param_1));
let _e479 = (*c_2);
let _e481 = given.uPull;
(*c_2) = mix(_e479, _e478, vec3(_e481));
let _e484 = (*c_2);
let _e486 = (*c_2);
(*c_2) = mix(_e486, vec3(dot(_e484, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e450));
let _e490 = min(_e450, 0.5f);
let _e491 = (*c_2);
return ((_e491 * (1f - (0.2f * _e490))) + vec3((0.024f * _e490)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e447 = (*turn);
let _e448 = (_e447 * 6.2831855f);
let _e449 = cos(_e448);
let _e450 = (*c_3);
let _e452 = (*c_3);
let _e457 = (*c_3);
return (((_e450 * _e449) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e452) * sin(_e448))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e457)) * (1f - _e449)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e446 = (*c_4);
return dot(_e446, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6735_: f32;
var phi_6736_: vec3<f32>;
var phi_6737_: f32;
let _e450 = (*c_5);
let _e454 = given.uTouch[0u];
(*c_5) = (min(_e450, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e454)));
let _e458 = (*c_5);
let _e461 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e458, vec3((1f + (select(1.1f, 0.7f, (_e461 < 0f)) * _e461)))), vec3<f32>(0f, 0f, 0f));
let _e469 = (*c_5);
param_2 = _e469;
let _e470 = worldLight_f((&param_2));
let _e473 = given.uTouch[3u];
phi_6735_ = _e470;
if (_e473 > 0f) {
let _e475 = (*c_5);
(*c_5) = max((_e475 + vec3((_e473 * (1f - (2f * min(_e470, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e483 = (*c_5);
param_3 = _e483;
let _e484 = worldLight_f((&param_3));
phi_6735_ = _e484;
}
let _e486 = phi_6735_;
let _e488 = given.uToned;
if (_e488 > 0f) {
let _e490 = clamp(_e486, 0f, 1f);
if (_e490 < 0.5f) {
let _e494 = given.uTones[0i];
let _e497 = given.uTones[1i];
phi_6736_ = mix(_e494, _e497, vec3(smoothstep(0f, 0.5f, _e490)));
} else {
let _e503 = given.uTones[1i];
let _e506 = given.uTones[2i];
phi_6736_ = mix(_e503, _e506, vec3(smoothstep(0.5f, 1f, _e490)));
}
let _e511 = phi_6736_;
let _e512 = (*c_5);
(*c_5) = mix(_e512, _e511, vec3(_e488));
}
let _e515 = (*c_5);
param_4 = _e515;
let _e516 = worldLight_f((&param_4));
let _e518 = (*c_5);
let _e521 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e516), _e518, vec3((1f + (select(1.2f, 1f, (_e521 < 0f)) * _e521)))), vec3<f32>(0f, 0f, 0f));
let _e531 = given.uMist[3u];
if (_e531 > 0f) {
let _e534 = (*p_1)[1u];
let _e536 = clamp((0.5f + _e534), 0f, 1f);
let _e538 = given.uMistFrom;
if (_e538 < 0f) {
phi_6737_ = mix(1f, (1f - _e536), -(_e538));
} else {
phi_6737_ = mix(1f, _e536, _e538);
}
let _e545 = phi_6737_;
let _e546 = (*c_5);
let _e548 = given.uMist;
(*c_5) = mix(_e546, _e548.xyz, vec3(clamp((_e531 * mix(1f, (1.4f * _e545), abs(_e538))), 0f, 1f)));
}
let _e557 = (*c_5);
let _e559 = given.uEdge;
let _e560 = (*p_1);
return (_e557 * (1f - (_e559 * smoothstep(0.3f, 1.05f, length((_e560 * vec2<f32>(0.8f, 1.1f)))))));
}
fn ldGround_f(was: ptr<function, vec3<f32>>, sunk: ptr<function, f32>) -> vec3<f32> {
let _e449 = given.uOwn[7i];
if (_e449 != 0f) {
let _e451 = (*was);
let _e454 = given.uKind[0i];
let _e455 = (*was);
(*was) = mix(_e451, (_e454 * (vec3<f32>(0.75f, 0.75f, 0.75f) + (_e455 * 0.3f))), vec3(abs(_e449)));
}
let _e464 = given.uOwn[4i];
if (_e464 > 0f) {
let _e466 = (*was);
let _e467 = (*was);
let _e468 = (*sunk);
(*was) = mix(_e466, (_e467 * _e468), vec3(_e464));
}
if (_e464 < 0f) {
let _e473 = (*was);
let _e474 = (*was);
(*was) = mix(_e473, ((_e474 * 0.35f) + vec3<f32>(0.78f, 0.76f, 0.72f)), vec3(-(_e464)));
}
let _e480 = (*was);
return _e480;
}
fn ldRing_f() -> f32 {
let _e445 = ldAt;
let _e447 = length((_e445 - vec2<f32>(-0.25f, -0.25f)));
let _e449 = given.uHits;
let _e452 = (_e447 - (0.95f * (1f - _e449)));
let _e454 = given.uCue;
let _e457 = (_e447 - (1.2f * (1f - _e454)));
let _e458 = ldStir;
return (_e458 * ((_e449 * exp(((-(_e452) * _e452) * 45f))) + (_e454 * exp(((-(_e457) * _e457) * 30f)))));
}
fn ldTie_f(d: ptr<function, f32>) -> f32 {
var phi_531_: bool;
let _e446 = (*d);
(*d) = (_e446 - (floor((_e446 / 8f)) * 8f));
let _e451 = (*d);
let _e452 = (_e451 < 2.5f);
phi_531_ = _e452;
if !(_e452) {
let _e454 = (*d);
let _e456 = (*d);
phi_531_ = ((_e454 > 3.5f) && (_e456 < 4.5f));
}
let _e460 = phi_531_;
return select(0f, 1f, _e460);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e446 = (*k);
(*k) = clamp(_e446, 0f, 4f);
let _e448 = (*k);
let _e450 = i32(floor(_e448));
let _e453 = given.uKind[_e450];
let _e458 = given.uKind[min((_e450 + 1i), 4i)];
let _e459 = (*k);
return mix(_e453, _e458, vec3(fract(_e459)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e446 = (*n);
return fract((sin((_e446 * 127.1f)) * 43758.547f));
}
fn ldTread_f(k_1: ptr<function, f32>) -> f32 {
var param_5: f32;
var param_6: f32;
var phi_6364_: f32;
var phi_6365_: f32;
var phi_6366_: f32;
var phi_6367_: f32;
let _e448 = (*k_1);
let _e450 = floor((_e448 * 0.16666667f));
if ((_e450 > 0.5f) && (_e450 < 2.5f)) {
phi_6364_ = 0f;
} else {
param_5 = (_e450 + 3.7f);
let _e455 = hash11_f((&param_5));
phi_6364_ = _e455;
}
let _e457 = phi_6364_;
if (_e457 < 0.4f) {
let _e459 = (*k_1);
phi_6366_ = _e459;
} else {
if (_e457 < 0.72f) {
let _e461 = (*k_1);
phi_6365_ = (48f - _e461);
} else {
let _e463 = (*k_1);
phi_6365_ = floor((_e463 * 0.5f));
}
let _e467 = phi_6365_;
phi_6366_ = _e467;
}
let _e469 = phi_6366_;
if (_e457 > 0f) {
param_6 = (_e450 + 9.1f);
let _e472 = hash11_f((&param_6));
phi_6367_ = floor((_e472 * 4f));
} else {
phi_6367_ = 0f;
}
let _e476 = phi_6367_;
let _e477 = (_e469 + _e476);
return (_e477 - (floor((_e477 / 8f)) * 8f));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e446 = (*x);
let _e448 = (clamp(_e446, 0f, 1f) * 15f);
let _e450 = i32(floor(_e448));
let _e453 = given.uBands[_e450];
let _e458 = given.uBands[min((_e450 + 1i), 15i)];
return mix(_e453, _e458, fract(_e448));
}
fn ldShaft_f(i: ptr<function, f32>) -> f32 {
var phi_6362_: f32;
var phi_6363_: f32;
let _e446 = (*i);
let _e450 = (_e446 - (floor((_e446 / 46f)) * 46f));
if (_e450 < 16f) {
phi_6363_ = (_e450 - (floor((_e450 / 8f)) * 8f));
} else {
if (_e450 < 32f) {
phi_6362_ = (7f - abs((_e450 - 24f)));
} else {
let _e463 = (floor(((_e450 - 32f) * 0.5f)) + 1f);
phi_6362_ = (_e463 - (floor((_e463 / 8f)) * 8f));
}
let _e469 = phi_6362_;
phi_6363_ = _e469;
}
let _e471 = phi_6363_;
return _e471;
}
fn ldDye_f(c_6: ptr<function, vec3<f32>>, a: ptr<function, f32>) -> vec3<f32> {
let _e447 = (*c_6);
let _e450 = (*c_6);
(*c_6) = mix(vec3(dot(_e447, vec3<f32>(0.3f, 0.6f, 0.1f))), _e450, vec3<f32>(0.85f, 0.85f, 0.85f));
let _e452 = (*c_6);
let _e455 = (*a);
return mix(vec3<f32>(1f, 1f, 1f), ((_e452 * 0.95f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(_e455));
}
fn ldS_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e448 = (*x_1);
let _e449 = (*a_1);
let _e451 = (*b);
let _e452 = (*a_1);
(*x_1) = clamp(((_e448 - _e449) / (_e451 - _e452)), 0f, 1f);
let _e456 = (*x_1);
let _e457 = (*x_1);
let _e459 = (*x_1);
return ((_e456 * _e457) * (3f - (2f * _e459)));
}
fn ldInk_f(f: ptr<function, vec2<f32>>, size: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_7: f32;
var param_8: f32;
var param_9: f32;
var d_1: vec2<f32>;
var x_2: vec2<f32>;
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var phi_6582_: f32;
var phi_6581_: vec2<f32>;
var phi_6584_: f32;
var phi_6583_: vec2<f32>;
var phi_6586_: f32;
var phi_6585_: vec2<f32>;
var phi_6587_: f32;
let _e459 = (*seed);
param_7 = _e459;
let _e460 = hash11_f((&param_7));
let _e461 = (*seed);
param_8 = (_e461 + 3.1f);
let _e463 = hash11_f((&param_8));
let _e466 = ((vec2<f32>(_e460, _e463) - vec2<f32>(0.5f, 0.5f)) * 0.1f);
let _e469 = given.uOwn[1i];
phi_6582_ = 0.1f;
phi_6581_ = _e466;
if (_e469 > 0f) {
let _e474 = (*seed);
param_9 = (_e474 + 7.7f);
let _e476 = hash11_f((&param_9));
let _e481 = (*size);
(*size) = (_e481 * (1f - (_e469 * (0.15f + (0.35f * _e476)))));
let _e483 = (*size);
phi_6582_ = mix(0.1f, _e483, _e469);
phi_6581_ = (_e466 * (1f + (4.5f * _e469)));
}
let _e486 = phi_6582_;
let _e488 = phi_6581_;
phi_6584_ = _e486;
phi_6583_ = _e488;
if (_e469 < 0f) {
let _e493 = (*size);
let _e494 = -(_e469);
(*size) = mix(_e493, 0.485f, _e494);
phi_6584_ = mix(_e486, 0.04f, _e494);
phi_6583_ = (_e488 * (1f + (0.8f * _e469)));
}
let _e498 = phi_6584_;
let _e500 = phi_6583_;
let _e503 = given.uOwn[6i];
phi_6586_ = _e498;
phi_6585_ = _e500;
if (_e503 > 0f) {
let _e508 = (*size);
phi_6586_ = mix(_e498, _e508, _e503);
phi_6585_ = (_e500 * (1f - (0.7f * _e503)));
}
let _e511 = phi_6586_;
let _e513 = phi_6585_;
let _e514 = (*f);
let _e517 = (*size);
let _e521 = ((abs((_e514 + _e513)) - vec2(_e517)) + vec2(_e511));
d_1 = _e521;
let _e525 = d_1[0u];
let _e527 = d_1[1u];
let _e531 = ((length(max(_e521, vec2<f32>(0f, 0f))) + min(max(_e525, _e527), 0f)) - _e511);
let _e532 = ldPx;
let _e533 = ldP;
let _e534 = (_e532 / _e533);
phi_6587_ = _e531;
if (_e503 < 0f) {
let _e537 = (*f)[0u];
let _e539 = (*f)[1u];
let _e541 = (*f)[0u];
let _e542 = (*f)[1u];
x_2 = (vec2<f32>((_e537 - _e539), (_e541 + _e542)) * 0.7071f);
let _e547 = x_2[0u];
let _e551 = x_2[1u];
let _e555 = x_2[1u];
let _e558 = x_2[0u];
phi_6587_ = mix(_e531, min(max((abs(_e547) - 0.17f), (abs(_e551) - 0.6f)), max((abs(_e555) - 0.17f), (abs(_e558) - 0.6f))), -(_e503));
}
let _e566 = phi_6587_;
param_10 = _e534;
param_11 = -(_e534);
param_12 = _e566;
let _e568 = ldS_f((&param_10), (&param_11), (&param_12));
param_13 = -0.18f;
param_14 = -0.02f;
param_15 = _e566;
let _e569 = ldS_f((&param_13), (&param_14), (&param_15));
return (_e568 * (0.86f + (0.2f * _e569)));
}
fn ldFig_f(i_1: ptr<function, f32>, k_2: ptr<function, f32>, per: ptr<function, f32>) -> f32 {
var param_16: vec2<f32>;
var e: vec2<f32>;
var q_1: vec2<f32>;
let _e451 = (*i_1);
let _e452 = (*k_2);
let _e454 = (*per);
let _e456 = (vec2<f32>(_e451, _e452) / vec2(_e454));
let _e458 = floor((_e456 * 2f));
param_16 = ((_e458 - (floor((_e458 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f))) + vec2<f32>(3f, 3f));
let _e464 = hash21_f((&param_16));
let _e467 = given.uOwn[3i];
if (_e464 > (abs(_e467) * 1.001f)) {
return 2f;
}
let _e475 = abs(((fract((_e456 + vec2<f32>(0.25f, 0.25f))) * 2f) - vec2<f32>(1f, 1f)));
e = _e475;
if (_e467 > 0f) {
let _e478 = e[0u];
let _e480 = e[1u];
return step(0.5f, fract((0.12f + (1.5f * mix((_e478 + _e480), (1.4f * length(_e475)), 0.35f)))));
}
q_1 = floor(((_e456 * 4f) + vec2<f32>(0.001f, 0.001f)));
let _e493 = q_1[0u];
let _e495 = q_1[1u];
let _e496 = (_e493 + _e495);
return (_e496 - (floor((_e496 / 2f)) * 2f));
}
fn ldUp_f(i_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
var param_17: f32;
var param_18: f32;
var param_19: f32;
let _e450 = (*i_2);
param_17 = _e450;
let _e451 = ldShaft_f((&param_17));
let _e452 = (*k_3);
param_18 = _e452;
let _e453 = ldTread_f((&param_18));
param_19 = (_e451 - _e453);
let _e455 = ldTie_f((&param_19));
return _e455;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_340_: bool;
var phi_347_: bool;
var phi_354_: bool;
let _e447 = (*uv)[0u];
let _e448 = (_e447 < 0f);
phi_340_ = _e448;
if !(_e448) {
let _e450 = (*uv)[0u];
phi_340_ = (_e450 > 1f);
}
let _e453 = phi_340_;
phi_347_ = _e453;
if !(_e453) {
let _e456 = (*uv)[1u];
phi_347_ = (_e456 < 0f);
}
let _e459 = phi_347_;
phi_354_ = _e459;
if !(_e459) {
let _e462 = (*uv)[1u];
phi_354_ = (_e462 > 1f);
}
let _e465 = phi_354_;
if _e465 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e466 = (*uv);
let _e467 = textureSample(uMapT, uMapS, _e466);
return _e467;
}
fn ldSett_f(n_1: ptr<function, f32>) -> vec3<f32> {
var phi_6368_: vec3<f32>;
var phi_6369_: vec3<f32>;
var phi_6370_: vec3<f32>;
var phi_6371_: vec3<f32>;
var phi_6372_: vec3<f32>;
let _e446 = (*n_1);
(*n_1) = (_e446 - (floor((_e446 / 24f)) * 24f));
let _e451 = (*n_1);
if (_e451 < 8f) {
let _e455 = given.uKind[1i];
phi_6372_ = _e455;
} else {
let _e456 = (*n_1);
if (_e456 < 10f) {
let _e460 = given.uKind[3i];
phi_6371_ = _e460;
} else {
let _e461 = (*n_1);
if (_e461 < 12f) {
let _e465 = given.uKind[1i];
phi_6370_ = _e465;
} else {
let _e466 = (*n_1);
if (_e466 < 20f) {
let _e470 = given.uKind[2i];
phi_6369_ = _e470;
} else {
let _e471 = (*n_1);
if (_e471 < 21f) {
let _e475 = given.uKind[4i];
phi_6368_ = _e475;
} else {
let _e478 = given.uKind[2i];
phi_6368_ = _e478;
}
let _e480 = phi_6368_;
phi_6369_ = _e480;
}
let _e482 = phi_6369_;
phi_6370_ = _e482;
}
let _e484 = phi_6370_;
phi_6371_ = _e484;
}
let _e486 = phi_6371_;
phi_6372_ = _e486;
}
let _e488 = phi_6372_;
return _e488;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
let _e451 = (*p_2);
let _e452 = floor(_e451);
let _e453 = (*p_2);
let _e454 = fract(_e453);
f_1 = ((_e454 * _e454) * (vec2<f32>(3f, 3f) - (_e454 * 2f)));
param_20 = _e452;
let _e459 = hash21_f((&param_20));
param_21 = (_e452 + vec2<f32>(1f, 0f));
let _e461 = hash21_f((&param_21));
let _e463 = f_1[0u];
param_22 = (_e452 + vec2<f32>(0f, 1f));
let _e466 = hash21_f((&param_22));
param_23 = (_e452 + vec2<f32>(1f, 1f));
let _e468 = hash21_f((&param_23));
let _e469 = f_1[0u];
let _e472 = f_1[1u];
return mix(mix(_e459, _e461, _e463), mix(_e466, _e468, _e469), _e472);
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e446 = (*a_2);
let _e447 = cos(_e446);
let _e448 = (*a_2);
let _e449 = sin(_e448);
return mat2x2<f32>(vec2<f32>(_e447, -(_e449)), vec2<f32>(_e449, _e447));
}
fn ldLight_f(was_1: ptr<function, vec3<f32>>, sun: ptr<function, f32>) -> vec3<f32> {
let _e449 = given.uOwn[5i];
if (_e449 > 0f) {
let _e451 = (*was_1);
let _e452 = (*sun);
(*was_1) = mix(_e451, mix(vec3<f32>(0.07f, 0.08f, 0.115f), vec3<f32>(1.34f, 1.08f, 0.8f), vec3(_e452)), vec3(_e449));
}
if (_e449 < 0f) {
let _e458 = (*was_1);
let _e459 = (*sun);
(*was_1) = mix(_e458, mix(vec3<f32>(0.58f, 0.63f, 0.66f), vec3<f32>(1.14f, 1.1f, 1f), vec3(_e459)), vec3(-(_e449)));
}
let _e465 = (*was_1);
return _e465;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_24: vec2<f32>;
var param_25: vec2<f32>;
let _e448 = (*p_3);
param_24 = _e448;
let _e449 = hash21_f((&param_24));
let _e450 = (*p_3);
param_25 = ((_e450 + vec2(_e449)) + vec2<f32>(17.3f, 17.3f));
let _e454 = hash21_f((&param_25));
return vec2<f32>(_e449, _e454);
}
fn ldSun_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var e_1: vec2<f32>;
var param_38: f32;
var b_1: vec2<f32>;
var h_1: vec2<f32>;
var param_39: vec2<f32>;
var q_2: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var phi_6375_: f32;
var phi_6376_: f32;
var phi_6373_: i32;
var local: f32;
var phi_6377_: f32;
var local_1: f32;
let _e472 = given.uSpace;
let _e473 = mix(0.05f, 0.13f, _e472);
let _e475 = (*p_4)[0u];
let _e477 = (*p_4)[1u];
let _e481 = given.uTravel;
let _e487 = given.uTime;
let _e491 = (((_e475 + (0.62f * _e477)) + (0.09f * sin((_e481 * 0.021f)))) + (0.02f * sin((_e487 * 0.13f))));
let _e492 = (*p_4)[1u];
let _e493 = (*p_4)[0u];
param_26 = (-0.78f - _e473);
param_27 = (-0.78f + _e473);
param_28 = _e491;
let _e503 = ldS_f((&param_26), (&param_27), (&param_28));
param_29 = (0.52f + _e473);
param_30 = (0.52f - _e473);
param_31 = _e491;
let _e506 = ldS_f((&param_29), (&param_30), (&param_31));
let _e508 = (_e473 * 0.6f);
let _e510 = (_e473 * 0.4f);
param_32 = (0.03f + _e508);
param_33 = (0.03f - _e510);
param_34 = abs((_e491 + 0.12f));
let _e514 = ldS_f((&param_32), (&param_33), (&param_34));
param_35 = (0.028f + _e508);
param_36 = (0.028f - _e510);
param_37 = abs((((_e492 - (0.16f * _e493)) + (0.03f * sin(((_e481 * 0.017f) + 1f)))) + 0.14f));
let _e522 = ldS_f((&param_35), (&param_36), (&param_37));
let _e525 = (((_e503 * _e506) * (1f - (0.8f * _e514))) * (1f - (0.7f * _e522)));
let _e528 = given.uOwn[5i];
phi_6375_ = _e525;
if (_e528 > 0f) {
let _e530 = ldAt;
let _e541 = ((_e530 - vec2<f32>((-0.3f + (0.05f * sin((_e481 * 0.05f)))), (-0.2f + (0.03f * sin((_e487 * 0.11f)))))) * vec2<f32>(0.85f, 1.1f));
let _e542 = dot(_e541, _e541);
let _e548 = given.uLevel;
phi_6375_ = mix(_e525, ((1.06f * exp((_e542 * -4.2f))) * (1f + (0.1f * _e548))), _e528);
}
let _e554 = phi_6375_;
phi_6377_ = _e554;
if (_e528 < 0f) {
let _e556 = (*p_4);
let _e558 = (*p_4)[1u];
let _e563 = (*p_4)[0u];
phi_6376_ = 0f;
phi_6373_ = 0i;
loop {
let _e571 = phi_6376_;
let _e573 = phi_6373_;
local = _e571;
if (_e573 < 2i) {
let _e575 = f32(_e573);
param_38 = (0.75f - (1.35f * _e575));
let _e578 = rot_f((&param_38));
let _e581 = (*p_4)[0u];
let _e592 = (((_e578 * ((_e556 + (vec2<f32>(sin(((_e487 * 0.37f) + (_e558 * 3f))), cos(((_e487 * 0.29f) + (_e563 * 2f)))) * 0.02f)) + vec2(((_e575 * 0.012f) * sin(((_e487 * 0.61f) + (_e581 * 5f))))))) * vec2<f32>(6.5f, 17f)) * (1f + (0.3f * _e575)));
e_1 = _e592;
b_1 = floor(_e592);
let _e595 = b_1[1u];
let _e602 = e_1[0u];
e_1[0u] = (_e602 + (0.5f * (_e595 - (floor((_e595 / 2f)) * 2f))));
let _e604 = e_1;
let _e605 = floor(_e604);
b_1 = _e605;
param_39 = (_e605 + vec2((7f * _e575)));
let _e609 = hash22_f((&param_39));
h_1 = _e609;
let _e610 = e_1;
let _e611 = b_1;
q_2 = (((_e610 - _e611) - vec2<f32>(0.5f, 0.5f)) + ((_e609 - vec2<f32>(0.5f, 0.5f)) * 0.2f));
let _e618 = q_2[1u];
let _e621 = q_2[0u];
let _e622 = q_2[0u];
let _e627 = h_1[0u];
param_40 = 0.14f;
param_41 = -0.1f;
param_42 = (abs(_e618) - ((0.5f * (0.25f - (_e621 * _e622))) * (1.2f + _e627)));
let _e631 = ldS_f((&param_40), (&param_41), (&param_42));
let _e632 = b_1;
param_43 = ((_e632 * vec2<f32>(0.21f, 0.12f)) + vec2((5f * _e575)));
let _e637 = noise_f((&param_43));
param_44 = 0.35f;
param_45 = 0.6f;
param_46 = _e637;
let _e638 = ldS_f((&param_44), (&param_45), (&param_46));
local_1 = max(_e571, (_e631 * _e638));
continue;
} else {
break;
}
continuing {
let _e653 = local_1;
phi_6376_ = _e653;
phi_6373_ = (_e573 + 1i);
}
}
let _e643 = local;
phi_6377_ = mix(_e554, (1f - (0.9f * _e643)), -(_e528));
}
let _e649 = phi_6377_;
return _e649;
}
fn ldPaper_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_47: vec2<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var g: vec2<f32>;
var param_50: f32;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var param_53: vec3<f32>;
var param_54: f32;
var c_7: vec2<f32>;
var f_2: vec2<f32>;
var id: vec2<f32>;
var near: vec2<f32>;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var c8_: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var th: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: vec2<f32>;
var param_71: f32;
var m: vec4<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: vec3<f32>;
var param_86: f32;
var param_87: f32;
var param_88: vec2<f32>;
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
var param_100: vec2<f32>;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: f32;
var wq: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: vec3<f32>;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var b_2: vec2<f32>;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var x_3: vec2<f32>;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: vec2<f32>;
var param_145: f32;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: f32;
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
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var e_2: vec2<f32>;
var param_167: f32;
var es: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var phi_6590_: vec3<f32>;
var phi_6588_: f32;
var phi_6620_: vec3<f32>;
var phi_6591_: vec3<f32>;
var phi_6594_: vec3<f32>;
var phi_6592_: f32;
var phi_6595_: vec3<f32>;
var phi_4438_: bool;
var phi_6613_: f32;
var phi_6612_: f32;
var phi_4660_: bool;
var phi_4667_: bool;
var phi_4722_: bool;
var phi_4728_: bool;
var phi_6604_: f32;
var phi_6605_: f32;
var phi_6606_: f32;
var phi_4811_: bool;
var phi_4817_: bool;
var phi_4823_: bool;
var phi_6681_: f32;
var phi_6667_: vec3<f32>;
var phi_6680_: f32;
var phi_6666_: vec3<f32>;
var phi_6679_: f32;
var phi_6665_: vec3<f32>;
var phi_6678_: f32;
var phi_6664_: vec3<f32>;
var phi_6622_: vec3<f32>;
var phi_4928_: bool;
var phi_4934_: bool;
var phi_6705_: vec3<f32>;
var phi_6701_: f32;
var phi_6692_: f32;
var phi_6693_: f32;
var phi_6697_: f32;
var phi_6711_: vec3<f32>;
var phi_6708_: vec3<f32>;
var phi_5194_: bool;
var phi_5200_: bool;
var phi_6725_: vec3<f32>;
var phi_6715_: vec3<f32>;
var phi_6726_: vec3<f32>;
var phi_6729_: f32;
var phi_6730_: vec3<f32>;
let _e588 = given.uOwn[2i];
let _e590 = ldAt;
let _e591 = (*p_5);
param_47 = ((select(_e591, _e590, vec2((_e588 > 0f))) * vec2<f32>(0.9f, 1f)) + vec2<f32>(0.1f, 0f));
let _e596 = ldSun_f((&param_47));
let _e598 = given.uMic;
param_48 = mix(vec3<f32>(0.79f, 0.795f, 0.815f), (vec3<f32>(1.05f, 1.03f, 0.99f) * (1f + (0.03f * _e598))), vec3(_e596));
param_49 = _e596;
let _e604 = ldLight_f((&param_48), (&param_49));
let _e605 = ldP;
let _e609 = given.uOwn[6i];
let _e610 = max(_e609, 0f);
let _e612 = max(-(_e609), 0f);
let _e615 = given.uOwn[4i];
let _e616 = max(_e615, 0f);
let _e618 = max(-(_e615), 0f);
param_50 = 0.022f;
let _e619 = rot_f((&param_50));
let _e620 = (*p_5);
let _e621 = (_e619 * _e620);
g = _e621;
let _e622 = (*p_5);
param_51 = (_e622 * 260f);
let _e624 = noise_f((&param_51));
let _e627 = (*p_5);
param_52 = (_e627 * 5f);
let _e629 = noise_f((&param_52));
param_53 = (vec3<f32>(0.945f, 0.92f, 0.855f) * ((0.97f + (0.04f * _e624)) + (0.03f * _e629)));
param_54 = 0.1f;
let _e633 = ldGround_f((&param_53), (&param_54));
let _e635 = g[0u];
let _e636 = ldEdge;
let _e638 = ldP;
let _e640 = ldFell;
let _e642 = g[1u];
let _e644 = ldP;
let _e646 = vec2<f32>(((_e635 - _e636) / _e638), ((_e640 - _e642) / _e644));
c_7 = _e646;
let _e647 = ldPx;
let _e648 = ldP;
let _e649 = (_e647 / _e648);
let _e652 = clamp((1.3f - (_e649 * 2.2f)), 0f, 1f);
let _e653 = fract(_e646);
let _e654 = (_e653 - vec2<f32>(0.5f, 0.5f));
f_2 = _e654;
id = floor(_e646);
let _e657 = (vec2<f32>(0.5f, 0.5f) - abs(_e654));
near = _e657;
let _e658 = (0.05f + _e649);
param_55 = _e658;
param_56 = 0f;
let _e660 = near[0u];
param_57 = _e660;
let _e661 = ldS_f((&param_55), (&param_56), (&param_57));
param_58 = _e658;
param_59 = 0f;
let _e663 = near[1u];
param_60 = _e663;
let _e664 = ldS_f((&param_58), (&param_59), (&param_60));
c8_ = (abs((fract(((_e646 * vec2<f32>(0.125f, 0.125f)) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f))) * 8f);
let _e672 = (0.08f + _e649);
param_61 = _e672;
param_62 = 0f;
let _e674 = c8_[0u];
param_63 = _e674;
let _e675 = ldS_f((&param_61), (&param_62), (&param_63));
param_64 = _e672;
param_65 = 0f;
let _e677 = c8_[1u];
param_66 = _e677;
let _e678 = ldS_f((&param_64), (&param_65), (&param_66));
let _e681 = (1f - abs(_e609));
let _e682 = (max(_e661, _e664) * _e681);
let _e683 = (max(_e675, _e678) * _e681);
let _e693 = ((_e633 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.74f, 0.8f, 0.85f), vec3((mix(0.35f, _e682, _e652) * 0.6f)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.68f, 0.74f, 0.82f), vec3(((_e683 * 0.55f) * _e652))));
let _e694 = (_e616 > 0f);
phi_6590_ = _e693;
if _e694 {
phi_6590_ = (_e693 + ((vec3<f32>(0.3f, 0.3f, 0.3f) + (_e633 * 3f)) * ((_e616 * ((0.16f * _e682) + (0.22f * _e683))) * _e652)));
}
let _e705 = phi_6590_;
let _e706 = (_e612 > 0f);
phi_6620_ = _e705;
if _e706 {
th = abs((fract((_e646 * 4f)) - vec2<f32>(0.5f, 0.5f)));
let _e713 = c_7[0u];
let _e717 = c_7[1u];
let _e720 = (floor((_e713 * 4f)) + floor((_e717 * 4f)));
if ((_e720 - (floor((_e720 / 2f)) * 2f)) < 0.5f) {
let _e727 = th[0u];
phi_6588_ = _e727;
} else {
let _e729 = th[1u];
phi_6588_ = _e729;
}
let _e731 = phi_6588_;
param_67 = 0.15f;
param_68 = 0.03f;
param_69 = length(_e657);
let _e735 = ldS_f((&param_67), (&param_68), (&param_69));
phi_6620_ = (_e705 * (1f + ((_e612 * _e652) * (((0.22f * _e731) - 0.06f) - (0.5f * _e735)))));
}
let _e742 = phi_6620_;
phi_6591_ = vec3<f32>(0.12f, 0.14f, 0.2f);
if _e694 {
phi_6591_ = mix(vec3<f32>(0.12f, 0.14f, 0.2f), vec3<f32>(0.84f, 0.86f, 0.88f), vec3(_e616));
}
let _e746 = phi_6591_;
let _e749 = given.uOwn[7i];
phi_6594_ = _e746;
if (_e749 < 0f) {
let _e753 = given.uKind[1i];
phi_6594_ = mix(_e746, (_e753 * (1f + (0.25f * _e616))), vec3(-(_e749)));
}
let _e761 = phi_6594_;
let _e764 = given.uOwn[0i];
if (_e764 == 0f) {
phi_6592_ = 36f;
} else {
phi_6592_ = max(floor(((0.702f / _e605) + 0.5f)), 10f);
}
let _e771 = phi_6592_;
let _e776 = (_e771 / max(floor(((_e771 * 0.05f) + 0.01f)), 1f));
let _e778 = id[0u];
let _e781 = id[1u];
let _e783 = ((_e778 * 3.7f) + (_e781 * 11.3f));
let _e784 = id[0u];
let _e786 = ldP;
let _e788 = ldEdge;
let _e789 = (((_e784 + 0.5f) * _e786) + _e788);
phi_6595_ = _e761;
if (_e749 > 0f) {
let _e795 = id[0u];
let _e796 = id[1u];
param_70 = (floor(((vec2<f32>(_e795, (_e796 - (floor((_e796 / _e771)) * _e771))) / vec2(_e776)) + vec2<f32>(0.25f, 0.25f))) + vec2<f32>(64f, 64f));
let _e807 = hash21_f((&param_70));
param_71 = (24f * _e807);
let _e809 = ldSett_f((&param_71));
phi_6595_ = mix(_e761, (_e809 * (1f + (0.25f * _e616))), vec3(_e749));
}
let _e816 = phi_6595_;
let _e818 = given.uLoop;
let _e819 = (_e818 * _e771);
let _e820 = id[0u];
let _e821 = (_e820 < 0f);
phi_4438_ = _e821;
if _e821 {
let _e822 = id[1u];
phi_4438_ = (_e822 >= 0f);
}
let _e825 = phi_4438_;
if _e825 {
let _e826 = id[1u];
let _e830 = (_e826 - (floor((_e826 / _e771)) * _e771));
let _e832 = ((_e830 + 0.5f) / _e771);
param_72 = vec2<f32>(_e832, clamp(((_e789 + 0.85f) * 0.6896551f), 0f, 1f));
let _e834 = piece_f((&param_72));
m = _e834;
let _e836 = fract((_e818 - _e832));
param_73 = 0.06f;
param_74 = 0.55f;
let _e841 = m[3u];
param_75 = _e841;
let _e842 = ldS_f((&param_73), (&param_74), (&param_75));
let _e843 = id[0u];
param_76 = _e843;
param_77 = _e830;
let _e844 = ldUp_f((&param_76), (&param_77));
let _e847 = given.uOwn[3i];
phi_6612_ = _e844;
if (_e847 != 0f) {
let _e849 = id[0u];
param_78 = _e849;
param_79 = _e830;
param_80 = _e776;
let _e850 = ldFig_f((&param_78), (&param_79), (&param_80));
phi_6613_ = _e844;
if (_e850 < 1.5f) {
phi_6613_ = _e850;
}
let _e853 = phi_6613_;
phi_6612_ = _e853;
}
let _e855 = phi_6612_;
let _e857 = m[3u];
let _e860 = (_e834.xyz / vec3(max(_e857, 0.05f)));
param_81 = _e654;
param_82 = (0.38f + (0.09f * _e842));
param_83 = _e783;
let _e871 = ldInk_f((&param_81), (&param_82), (&param_83));
param_84 = (_e783 + 8f);
let _e874 = hash11_f((&param_84));
let _e880 = given.uEnergy;
let _e888 = given.uTone;
param_85 = _e860;
param_86 = 1f;
let _e892 = ldDye_f((&param_85), (&param_86));
param_87 = (_e783 + 5f);
let _e895 = hash11_f((&param_87));
param_88 = _e654;
param_89 = 0.47f;
param_90 = _e783;
let _e901 = ldInk_f((&param_88), (&param_89), (&param_90));
let _e906 = given.uHits;
let _e909 = id[0u];
let _e911 = ldP;
param_91 = 0.3f;
param_92 = 0.05f;
param_93 = abs(((((_e909 + 0.5f) * _e911) + 0.6f) - mix(-0.45f, 0.6f, (1f - _e906))));
let _e916 = ldS_f((&param_91), (&param_92), (&param_93));
let _e918 = id[1u];
param_94 = -6f;
param_95 = -1f;
param_96 = (_e918 - _e819);
let _e920 = ldS_f((&param_94), (&param_95), (&param_96));
let _e922 = id[1u];
param_97 = 1.5f;
param_98 = 0.5f;
param_99 = (_e922 - _e819);
let _e924 = ldS_f((&param_97), (&param_98), (&param_99));
let _e927 = clamp(((((_e906 * _e916) * _e920) * _e924) * 1.5f), 0f, 1f);
let _e930 = given.uKind[4i];
param_100 = _e654;
param_101 = 0.46f;
param_102 = _e783;
let _e936 = ldInk_f((&param_100), (&param_101), (&param_102));
phi_6678_ = mix(((((_e855 * _e871) * (0.84f + (0.2f * _e874))) * mix((0.72f + ((0.35f * exp((_e836 * -2.2f))) * (0.6f + (0.9f * _e880)))), 0.96f, _e842)) * (0.85f + (0.15f * _e888))), ((0.4f + (0.5f * _e855)) * _e936), _e927);
phi_6664_ = mix(mix(_e816, (_e860 * (0.8f + (0.4f * max(_e616, (0.5f * _e612))))), vec3((0.75f * _e842))), (_e930 * 0.82f), vec3(_e927));
phi_6622_ = mix(_e742, (_e742 * _e892), vec3(((((0.2f + (0.16f * _e895)) * _e842) * (1f - _e855)) * _e901)));
} else {
let _e939 = id[0u];
let _e940 = (_e939 < 0f);
phi_4660_ = _e940;
if _e940 {
let _e941 = id[1u];
phi_4660_ = (_e941 < -1.5f);
}
let _e944 = phi_4660_;
phi_4667_ = _e944;
if _e944 {
let _e945 = id[1u];
phi_4667_ = (_e945 > -9.5f);
}
let _e948 = phi_4667_;
if _e948 {
let _e949 = id[0u];
param_103 = _e949;
let _e950 = ldShaft_f((&param_103));
let _e951 = id[1u];
let _e956 = g[0u];
param_104 = clamp(((_e956 + 0.85f) * 0.6896551f), 0f, 1f);
let _e960 = band_f((&param_104));
param_105 = _e654;
param_106 = (0.34f + (0.13f * _e960));
param_107 = _e783;
let _e963 = ldInk_f((&param_105), (&param_106), (&param_107));
phi_6679_ = ((step(abs((_e950 - (-2f - _e951))), 0.5f) * _e963) * (0.6f + (0.4f * _e960)));
phi_6665_ = mix(_e816, vec3<f32>(0.72f, 0.2f, 0.13f), vec3(clamp((0.15f + _e960), 0f, 1f)));
} else {
let _e972 = id[0u];
let _e973 = (_e972 > 1.5f);
phi_4722_ = _e973;
if _e973 {
let _e974 = id[0u];
phi_4722_ = (_e974 < 9.5f);
}
let _e977 = phi_4722_;
phi_4728_ = _e977;
if _e977 {
let _e978 = id[1u];
phi_4728_ = (_e978 >= 0f);
}
let _e981 = phi_4728_;
if _e981 {
let _e982 = id[1u];
let _e987 = id[0u];
let _e988 = (_e987 - 2f);
param_108 = (_e982 - (floor((_e982 / _e771)) * _e771));
let _e989 = ldTread_f((&param_108));
if (_e988 < 2f) {
let _e995 = given.uDrone;
phi_6606_ = _e995;
} else {
if (_e988 < 4f) {
let _e998 = given.uPad;
phi_6605_ = _e998;
} else {
if (_e988 < 6f) {
let _e1001 = given.uTexture;
phi_6604_ = _e1001;
} else {
let _e1003 = given.uPhrase;
phi_6604_ = _e1003;
}
let _e1005 = phi_6604_;
phi_6605_ = _e1005;
}
let _e1007 = phi_6605_;
phi_6606_ = _e1007;
}
let _e1009 = phi_6606_;
param_109 = floor((_e988 * 0.5f));
let _e1012 = kindColour_f((&param_109));
param_110 = _e654;
param_111 = 0.46f;
param_112 = _e783;
let _e1018 = ldInk_f((&param_110), (&param_111), (&param_112));
phi_6680_ = ((step(abs((_e989 - _e988)), 0.5f) * _e1018) * (0.85f + (0.1f * _e1009)));
phi_6666_ = mix(_e816, (_e1012 * 0.85f), vec3(clamp((0.2f + _e1009), 0f, 1f)));
} else {
let _e1023 = id[0u];
let _e1024 = (_e1023 > 1.5f);
phi_4811_ = _e1024;
if _e1024 {
let _e1025 = id[0u];
phi_4811_ = (_e1025 < 9.5f);
}
let _e1028 = phi_4811_;
phi_4817_ = _e1028;
if _e1028 {
let _e1029 = id[1u];
phi_4817_ = (_e1029 < -1.5f);
}
let _e1032 = phi_4817_;
phi_4823_ = _e1032;
if _e1032 {
let _e1033 = id[1u];
phi_4823_ = (_e1033 > -9.5f);
}
let _e1036 = phi_4823_;
phi_6681_ = 0f;
phi_6667_ = _e816;
if _e1036 {
let _e1037 = id[1u];
let _e1039 = id[0u];
param_113 = ((-2f - _e1037) - (_e1039 - 2f));
let _e1042 = ldTie_f((&param_113));
param_114 = _e654;
param_115 = 0.4f;
param_116 = _e783;
let _e1043 = ldInk_f((&param_114), (&param_115), (&param_116));
let _e1047 = given.uKeys;
phi_6681_ = ((_e1042 * _e1043) * 0.85f);
phi_6667_ = mix(_e816, vec3<f32>(0.72f, 0.2f, 0.13f), vec3(_e1047));
}
let _e1051 = phi_6681_;
let _e1053 = phi_6667_;
phi_6680_ = _e1051;
phi_6666_ = _e1053;
}
let _e1055 = phi_6680_;
let _e1057 = phi_6666_;
phi_6679_ = _e1055;
phi_6665_ = _e1057;
}
let _e1059 = phi_6679_;
let _e1061 = phi_6665_;
phi_6678_ = _e1059;
phi_6664_ = _e1061;
phi_6622_ = _e742;
}
let _e1063 = phi_6678_;
let _e1065 = phi_6664_;
let _e1067 = phi_6622_;
let _e1068 = g[0u];
let _e1070 = given.uCue;
let _e1076 = id[1u];
wq = vec2<f32>((_e1068 - mix(-0.3f, 0.75f, clamp(((1f - _e1070) * 1.3f), 0f, 1f))), ((_e1076 + 0.5f) - clamp(_e819, 5f, 31f)));
let _e1084 = wq[0u];
let _e1085 = id[1u];
param_117 = 0.02f;
param_118 = -0.02f;
param_119 = (_e1084 + (0.02f * sin((_e1085 * 5f))));
let _e1090 = ldS_f((&param_117), (&param_118), (&param_119));
let _e1093 = wq[1u];
let _e1097 = id[0u];
let _e1102 = given.uKind[4i];
param_120 = _e1102;
param_121 = 0.9f;
let _e1103 = ldDye_f((&param_120), (&param_121));
let _e1104 = id[1u];
param_122 = _e1104;
let _e1105 = hash11_f((&param_122));
param_123 = -0.1f;
param_124 = 0f;
let _e1108 = wq[0u];
param_125 = _e1108;
let _e1109 = ldS_f((&param_123), (&param_124), (&param_125));
let _e1115 = (_e1067 * mix(vec3<f32>(1f, 1f, 1f), _e1103, vec3(((((clamp((_e1070 * 1.6f), 0f, 1f) * _e1090) * step(abs(_e1093), 4f)) * step(_e1097, -0.5f)) * ((0.65f + (0.2f * _e1105)) + (0.15f * _e1109))))));
let _e1116 = (_e610 > 0f);
phi_4928_ = _e1116;
if _e1116 {
let _e1117 = id[0u];
phi_4928_ = (_e1117 < 0f);
}
let _e1120 = phi_4928_;
phi_4934_ = _e1120;
if _e1120 {
let _e1121 = id[1u];
phi_4934_ = (_e1121 >= 0f);
}
let _e1124 = phi_4934_;
phi_6705_ = _e1115;
phi_6701_ = _e1063;
if _e1124 {
let _e1125 = (_e654 * vec2<f32>(2.1276596f, 2.1276596f));
b_2 = _e1125;
let _e1126 = dot(_e1125, _e1125);
let _e1129 = sqrt(max((1f - _e1126), 0f));
let _e1130 = (2.5f * _e649);
param_126 = (1f + _e1130);
param_127 = (1f - _e1130);
param_128 = _e1126;
let _e1133 = ldS_f((&param_126), (&param_127), (&param_128));
let _e1140 = mix(mix(_e633, (vec3<f32>(0.5f, 0.5f, 0.5f) * (vec3<f32>(0.2f, 0.2f, 0.2f) + _e633)), vec3<f32>(0.3f, 0.3f, 0.3f)), _e1065, vec3(clamp((_e1063 * 1.1f), 0f, 1f)));
let _e1142 = b_2[0u];
let _e1144 = b_2[1u];
let _e1148 = clamp(dot(vec3<f32>(_e1142, -(_e1144), _e1129), vec3<f32>(-0.5014059f, 0.6016871f, 0.6217433f)), 0f, 1f);
let _e1155 = (0.45f * dot(_e1125, vec2<f32>(0.6f, 0.6f)));
param_129 = 0.2f;
param_130 = 0.05f;
param_131 = length(_e1125);
let _e1172 = ldS_f((&param_129), (&param_130), (&param_131));
param_132 = 1.5f;
param_133 = 0.6f;
param_134 = length((_e1125 - vec2<f32>(0.2f, 0.25f)));
let _e1181 = ldS_f((&param_132), (&param_133), (&param_134));
phi_6705_ = mix(_e1115, mix((_e1115 * (1f - (0.55f * _e1181))), mix((_e1140 * 0.75f), (((((_e1140 * (0.28f + (0.6f * _e1148))) + (((_e1140 * _e1140) * 1.1f) * pow(clamp((_e1155 + 0.6f), 0f, 1f), 3f))) + vec3((0.9f * pow(_e1148, 40f)))) + vec3((0.1f * pow((1f - _e1129), 3f)))) * (1f - (0.75f * _e1172))), vec3(_e652)), vec3(_e1133)), vec3(_e610));
phi_6701_ = (_e1063 * (1f - _e610));
}
let _e1192 = phi_6705_;
let _e1194 = phi_6701_;
phi_6711_ = _e1192;
phi_6708_ = _e1065;
if _e706 {
let _e1196 = f_2[0u];
let _e1198 = f_2[1u];
let _e1200 = f_2[0u];
let _e1201 = f_2[1u];
x_3 = (vec2<f32>((_e1196 - _e1198), (_e1200 + _e1201)) * 0.7071f);
let _e1206 = x_3[0u];
param_135 = 0.2f;
param_136 = 0.17f;
param_137 = abs(_e1206);
let _e1208 = ldS_f((&param_135), (&param_136), (&param_137));
let _e1209 = (_e1208 > 0.5f);
if _e1209 {
let _e1210 = x_3[0u];
phi_6692_ = _e1210;
} else {
let _e1212 = x_3[1u];
phi_6692_ = _e1212;
}
let _e1214 = phi_6692_;
if _e1209 {
let _e1216 = x_3[1u];
phi_6693_ = _e1216;
} else {
let _e1217 = x_3[0u];
phi_6693_ = _e1217;
}
let _e1219 = phi_6693_;
if _e1209 {
phi_6697_ = 1.08f;
} else {
let _e1236 = x_3[0u];
param_138 = 0.32f;
param_139 = 0.17f;
param_140 = abs(_e1236);
let _e1238 = ldS_f((&param_138), (&param_139), (&param_140));
phi_6697_ = (0.85f - (0.3f * _e1238));
}
let _e1242 = phi_6697_;
param_141 = (_e653 + vec2<f32>(-0.6f, -0.62f));
param_142 = 0.46f;
param_143 = _e783;
let _e1248 = ldInk_f((&param_141), (&param_142), (&param_143));
phi_6711_ = (_e1192 * (1f - (((((0.4f * _e612) * _e1248) * step(0.01f, _e1194)) * (1f - _e1194)) * _e652)));
phi_6708_ = mix(_e1065, (((_e1065 * ((0.5f + (0.6f * clamp((1f - (((0.55f * _e1214) * _e1214) * 34.48276f)), 0f, 1f))) + ((0.08f * _e652) * sin((((_e1219 * 7f) + (_e1214 * 4f)) * 6.2831855f))))) * _e1242) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e612));
}
let _e1259 = phi_6711_;
let _e1261 = phi_6708_;
let _e1262 = ldStir;
let _e1263 = (_e1262 > 0f);
phi_5194_ = _e1263;
if _e1263 {
let _e1264 = id[0u];
phi_5194_ = (_e1264 < 0f);
}
let _e1267 = phi_5194_;
phi_5200_ = _e1267;
if _e1267 {
let _e1268 = id[1u];
phi_5200_ = (_e1268 >= 0f);
}
let _e1271 = phi_5200_;
phi_6725_ = _e1259;
phi_6715_ = _e1261;
if _e1271 {
let _e1272 = ldRing_f();
let _e1274 = clamp((_e1272 * 1.3f), 0f, 1f);
param_144 = _e654;
param_145 = 0.44f;
param_146 = _e783;
let _e1286 = ldInk_f((&param_144), (&param_145), (&param_146));
phi_6725_ = mix(_e1259, (_e1102 * (0.8f + (0.3f * _e610))), vec3((((_e1274 * (0.3f + (0.4f * _e610))) * _e1286) * (1f - _e1194))));
phi_6715_ = mix(_e1261, (_e1102 * (0.85f + (0.45f * _e616))), vec3(_e1274));
}
let _e1293 = phi_6725_;
let _e1295 = phi_6715_;
phi_6726_ = _e1295;
if (_e618 > 0f) {
phi_6726_ = mix(_e1295, (_e633 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1295 * 1.1f))), vec3((0.7f * _e618)));
}
let _e1304 = phi_6726_;
let _e1305 = (*p_5);
param_147 = (_e1305 * 60f);
let _e1307 = noise_f((&param_147));
param_148 = 0f;
param_149 = 0.03f;
param_150 = _e818;
let _e1316 = ldS_f((&param_148), (&param_149), (&param_150));
param_151 = 1f;
param_152 = 0.97f;
param_153 = _e818;
let _e1317 = ldS_f((&param_151), (&param_152), (&param_153));
let _e1318 = (_e1316 * _e1317);
let _e1319 = ldFell;
let _e1321 = ldP;
let _e1324 = g[1u];
let _e1325 = ((_e1319 - ((_e819 + 2.75f) * _e1321)) - _e1324);
let _e1326 = g[0u];
let _e1328 = ldOut;
let _e1330 = ((_e1326 - 0.845f) + (6f * _e1328));
let _e1331 = ldPx;
let _e1337 = ldPx;
param_154 = _e1337;
param_155 = -(_e1331);
param_156 = max((abs((_e1325 - 0.017f)) - 0.017f), _e1330);
let _e1338 = ldS_f((&param_154), (&param_155), (&param_156));
param_157 = 0.02f;
param_158 = -0.006f;
param_159 = max((abs((_e1325 - 0.024f)) - 0.017f), (_e1330 - 0.008f));
let _e1345 = ldS_f((&param_157), (&param_158), (&param_159));
let _e1349 = (0.4f + (0.6f * _e596));
param_160 = (_e621 * vec2<f32>(60f, 400f));
let _e1354 = noise_f((&param_160));
let _e1359 = ldPx;
let _e1362 = c_7[0u];
let _e1366 = ldP;
param_161 = (_e1359 * 1.2f);
param_162 = 0f;
param_163 = (abs((fract(_e1362) - 0.5f)) * _e1366);
let _e1368 = ldS_f((&param_161), (&param_162), (&param_163));
let _e1370 = id[0u];
param_164 = 0.003f;
param_165 = 0f;
param_166 = _e1325;
let _e1381 = ldS_f((&param_164), (&param_165), (&param_166));
param_167 = -0.3f;
let _e1387 = rot_f((&param_167));
let _e1388 = (*p_5);
let _e1389 = ldOut;
let _e1394 = (_e1387 * (_e1388 - vec2<f32>((0.66f + (6f * _e1389)), -0.375f)));
e_2 = _e1394;
let _e1396 = e_2[0u];
let _e1402 = e_2[1u];
let _e1405 = e_2[0u];
let _e1408 = e_2[0u];
es = (_e1394 + vec2<f32>(-0.006f, 0.014f));
let _e1413 = es[1u];
let _e1416 = es[0u];
let _e1422 = es[0u];
let _e1424 = es[0u];
param_168 = 0.012f;
param_169 = -0.008f;
param_170 = max((abs(_e1413) - (0.0135f * clamp(((_e1416 + 0.21f) * 22.222221f), 0f, 1f))), max((_e1422 - 0.5f), (-0.2f - _e1424)));
let _e1428 = ldS_f((&param_168), (&param_169), (&param_170));
let _e1433 = e_2[1u];
if (_e1433 > 0.005f) {
phi_6729_ = 1.12f;
} else {
let _e1435 = e_2[1u];
phi_6729_ = select(0.6f, 0.9f, (_e1435 > -0.005f));
}
let _e1439 = phi_6729_;
let _e1440 = e_2[0u];
if (_e1440 < -0.195f) {
phi_6730_ = vec3<f32>(0.2f, 0.2f, 0.2f);
} else {
let _e1442 = e_2[0u];
let _e1443 = e_2[1u];
phi_6730_ = select(vec3<f32>(0.62f, 0.16f, 0.11f), vec3<f32>(0.86f, 0.68f, 0.46f), vec3((_e1442 < (-0.158f + (0.006f * cos((_e1443 * 700f)))))));
}
let _e1452 = phi_6730_;
let _e1455 = ldPx;
let _e1457 = ldPx;
param_171 = _e1457;
param_172 = -(_e1455);
param_173 = max(max((abs(_e1402) - (0.0135f * clamp(((_e1396 + 0.21f) * 22.222221f), 0f, 1f))), (_e1405 - 0.5f)), (-0.205f - _e1408));
let _e1458 = ldS_f((&param_171), (&param_172), (&param_173));
return mix((mix(((mix(_e1293, (_e1304 * (0.9f + (0.25f * _e1307))), vec3((_e1194 * mix(0.8f, 1f, _e652)))) * _e604) * (1f - ((0.42f * (_e1345 * _e1318)) * _e1349))), ((((vec3<f32>(0.86f, 0.79f, 0.66f) * (0.95f + (0.06f * _e1354))) * _e604) * (1f - ((0.5f * _e1368) * step(_e1325, select(0.008f, 0.014f, ((_e1370 - (floor((_e1370 / 8f)) * 8f)) < 0.5f)))))) * (1f + (0.12f * _e1381))), vec3((_e1338 * _e1318))) * (1f - ((0.45f * _e1428) * _e1349))), ((_e1452 * _e1439) * _e604), vec3(_e1458));
}
fn ldHerring_f(k_4: ptr<function, f32>) -> f32 {
let _e446 = (*k_4);
(*k_4) = (_e446 - (floor((_e446 / 24f)) * 24f));
let _e451 = (*k_4);
let _e453 = (*k_4);
return select(0f, 1f, ((_e451 > 5.5f) && (_e453 < 13.5f)));
}
fn ldWas_f(i_3: ptr<function, f32>, k_5: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_174: f32;
var param_175: f32;
var param_176: f32;
let _e451 = (*i_3);
let _e452 = (*k_5);
let _e453 = (_e451 + _e452);
let _e458 = (*i_3);
param_174 = _e458;
let _e459 = ldShaft_f((&param_174));
let _e460 = (*k_5);
param_175 = (_e460 - (floor((_e460 / 24f)) * 24f));
let _e465 = ldTread_f((&param_175));
let _e466 = (_e459 - _e465);
let _e472 = (*s);
let _e473 = (*k_5);
param_176 = _e473;
let _e474 = ldHerring_f((&param_176));
return mix((_e453 - (floor((_e453 / 2f)) * 2f)), step((_e466 - (floor((_e466 / 4f)) * 4f)), 1.5f), max(_e472, _e474));
}
fn ldCross_f(i_4: ptr<function, f32>, k_6: ptr<function, f32>, s_1: ptr<function, f32>) -> f32 {
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: f32;
var param_182: f32;
let _e456 = given.uOwn[3i];
if (_e456 != 0f) {
let _e458 = (*k_6);
let _e463 = (*i_4);
param_177 = _e463;
param_178 = (_e458 - (floor((_e458 / 24f)) * 24f));
param_179 = 24f;
let _e464 = ldFig_f((&param_177), (&param_178), (&param_179));
if (_e464 < 1.5f) {
let _e466 = (*i_4);
let _e467 = (*k_6);
let _e468 = (_e466 + _e467);
return step((_e468 - (floor((_e468 / 4f)) * 4f)), select(0.5f, 2.5f, (_e464 > 0.5f)));
}
}
let _e476 = (*i_4);
param_180 = _e476;
let _e477 = (*k_6);
param_181 = _e477;
let _e478 = (*s_1);
param_182 = _e478;
let _e479 = ldWas_f((&param_180), (&param_181), (&param_182));
return _e479;
}
fn ldWarpDye_f(i_5: ptr<function, f32>) -> vec3<f32> {
var param_183: vec3<f32>;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: vec3<f32>;
var param_190: f32;
let _e454 = (*i_5);
let _e455 = -(_e454);
let _e457 = given.uDrone;
let _e465 = given.uKind[0i];
param_183 = _e465;
param_184 = (((0.62f * _e457) * step(42.5f, _e455)) * step(_e455, 54.5f));
let _e466 = ldDye_f((&param_183), (&param_184));
let _e468 = given.uPad;
let _e476 = given.uKind[1i];
param_185 = _e476;
param_186 = (((0.6f * _e468) * step(22.5f, _e455)) * step(_e455, 31.5f));
let _e477 = ldDye_f((&param_185), (&param_186));
let _e480 = given.uTexture;
let _e494 = given.uKind[2i];
param_187 = _e494;
param_188 = ((((0.6f * _e480) * step(9.5f, _e455)) * step(_e455, 20.5f)) * step((_e455 - (floor((_e455 / 3f)) * 3f)), 0.5f));
let _e495 = ldDye_f((&param_187), (&param_188));
let _e498 = given.uPhrase;
let _e508 = given.uKind[3i];
param_189 = _e508;
param_190 = ((0.75f * _e498) * step(abs((abs((-36.5f - _e454)) - 2f)), 0.6f));
let _e509 = ldDye_f((&param_189), (&param_190));
return (((_e466 * _e477) * _e495) * _e509);
}
fn ldLinen_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_191: vec2<f32>;
var param_192: vec3<f32>;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: vec2<f32>;
var param_196: vec3<f32>;
var param_197: f32;
var param_198: vec2<f32>;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: vec2<f32>;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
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
var m0_: vec4<f32>;
var param_257: vec2<f32>;
var param_258: vec3<f32>;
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
var sag: vec2<f32>;
var param_273: f32;
var param_274: f32;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: f32;
var m_1: vec4<f32>;
var param_279: vec2<f32>;
var param_280: f32;
var param_281: f32;
var param_282: f32;
var param_283: f32;
var md: vec4<f32>;
var param_284: vec2<f32>;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: vec3<f32>;
var param_291: f32;
var param_292: f32;
var param_293: f32;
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
var nw: vec3<f32>;
var nf: vec3<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: vec2<f32>;
var param_312: vec2<f32>;
var param_313: f32;
var param_314: f32;
var param_315: f32;
var param_316: f32;
var param_317: f32;
var param_318: f32;
var param_319: f32;
var param_320: f32;
var param_321: f32;
var param_322: f32;
var param_323: f32;
var param_324: f32;
var d_2: vec2<f32>;
var param_325: vec2<f32>;
var param_326: vec2<f32>;
var param_327: vec2<f32>;
var sf: vec2<f32>;
var param_328: f32;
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
var param_340: f32;
var param_341: f32;
var param_342: f32;
var param_343: f32;
var param_344: f32;
var param_345: f32;
var param_346: f32;
var param_347: f32;
var param_348: f32;
var param_349: f32;
var param_350: f32;
var param_351: f32;
var param_352: f32;
var param_353: f32;
var param_354: f32;
var param_355: vec3<f32>;
var param_356: f32;
var g_1: vec2<f32>;
var param_357: f32;
var gs: vec2<f32>;
var param_358: f32;
var param_359: f32;
var param_360: f32;
var param_361: f32;
var param_362: f32;
var param_363: f32;
var param_364: f32;
var param_365: f32;
var param_366: f32;
var param_367: f32;
var param_368: vec2<f32>;
var param_369: f32;
var param_370: f32;
var param_371: f32;
var param_372: f32;
var param_373: f32;
var param_374: f32;
var param_375: vec3<f32>;
var param_376: f32;
var param_377: f32;
var param_378: f32;
var param_379: f32;
var param_380: f32;
var param_381: f32;
var param_382: f32;
var phi_1488_: bool;
var phi_6379_: vec3<f32>;
var phi_1856_: bool;
var phi_6385_: f32;
var phi_1912_: bool;
var phi_6395_: f32;
var phi_6390_: f32;
var phi_6396_: f32;
var phi_6394_: f32;
var phi_6397_: vec3<f32>;
var phi_6400_: vec3<f32>;
var phi_6405_: vec3<f32>;
var phi_6407_: vec3<f32>;
var phi_6419_: vec3<f32>;
var phi_6422_: vec3<f32>;
var phi_6549_: vec3<f32>;
var phi_2365_: bool;
var phi_6450_: f32;
var phi_6449_: f32;
var phi_2667_: bool;
var phi_6454_: f32;
var phi_6453_: f32;
var phi_6456_: f32;
var phi_6455_: f32;
var phi_6463_: vec3<f32>;
var phi_6464_: vec3<f32>;
var phi_6473_: vec3<f32>;
var phi_6469_: vec3<f32>;
var phi_6492_: vec3<f32>;
var phi_6489_: vec3<f32>;
var phi_6480_: f32;
var phi_6505_: vec3<f32>;
var phi_6499_: f32;
var phi_6493_: f32;
var phi_6515_: vec3<f32>;
var phi_6556_: vec3<f32>;
var phi_6576_: f32;
var phi_6571_: vec3<f32>;
var phi_6561_: vec3<f32>;
var phi_6568_: vec3<f32>;
var phi_6572_: f32;
var phi_6577_: vec3<f32>;
var phi_6578_: vec3<f32>;
var phi_6580_: vec3<f32>;
var phi_6579_: vec3<f32>;
let _e650 = given.uOwn[2i];
let _e651 = (_e650 > 0f);
let _e652 = ldAt;
let _e653 = (*p_6);
param_191 = select(_e653, _e652, vec2(_e651));
let _e656 = ldSun_f((&param_191));
let _e658 = given.uTone;
let _e661 = normalize(vec3<f32>(-0.8f, 0.42f, mix(0.62f, 0.38f, _e658)));
let _e663 = given.uMic;
param_192 = mix(vec3<f32>(0.68f, 0.7f, 0.745f), (vec3<f32>(1.16f, 1.11f, 1.02f) * (1f + (0.03f * _e663))), vec3(_e656));
param_193 = _e656;
let _e669 = ldLight_f((&param_192), (&param_193));
let _e672 = given.uOwn[1i];
let _e673 = max(_e672, 0f);
let _e675 = max(-(_e672), 0f);
let _e678 = given.uOwn[6i];
let _e679 = max(_e678, 0f);
let _e681 = max(-(_e678), 0f);
let _e684 = given.uOwn[4i];
let _e686 = max(-(_e684), 0f);
let _e688 = given.uLoop;
let _e689 = (_e688 * 24f);
let _e690 = floor(_e689);
let _e691 = (_e689 - _e690);
let _e693 = (*p_6)[1u];
let _e694 = ldFell;
let _e695 = (_e693 - _e694);
let _e696 = (*p_6);
param_194 = (_e696 * vec2<f32>(240f, 30f));
let _e698 = noise_f((&param_194));
let _e701 = (*p_6);
param_195 = (_e701 * 9f);
let _e703 = noise_f((&param_195));
let _e711 = (*p_6)[0u];
let _e713 = ldEdge;
let _e715 = ldP;
let _e716 = (((_e711 * (1f - (0.045f * max(_e695, 0f)))) - _e713) / _e715);
let _e717 = ldPx;
let _e718 = ldP;
let _e722 = clamp((1.25f - ((_e717 / _e718) * 2.2f)), 0f, 1f);
let _e723 = (*p_6)[1u];
let _e724 = fwidth(_e723);
let _e725 = ldP;
let _e726 = (_e724 / _e725);
let _e727 = ldP;
let _e738 = (((_e689 + (_e695 / _e727)) + (0.1f * sin((_e716 * 0.43f)))) + (0.07f * sin(((_e716 * 1.1f) + 2f))));
param_196 = (vec3<f32>(0.76f, 0.755f, 0.74f) * ((0.965f + (0.05f * _e698)) + (0.03f * _e703)));
param_197 = 0.13f;
let _e739 = ldGround_f((&param_196), (&param_197));
let _e740 = (_e678 < 0f);
phi_1488_ = _e740;
if !(_e740) {
phi_1488_ = _e651;
}
let _e743 = phi_1488_;
phi_6379_ = _e739;
if _e743 {
let _e746 = (*p_6);
param_198 = (_e746 * vec2<f32>(31f, 37f));
let _e748 = noise_f((&param_198));
let _e749 = (*p_6);
param_199 = (_e749 * vec2<f32>(90f, 110f));
let _e751 = noise_f((&param_199));
let _e756 = ldPx;
phi_6379_ = (_e739 * (1f + (((0.3f * max(_e681, _e650)) * ((_e748 + (_e751 * 0.6f)) - 0.8f)) * clamp((1.4f - (_e756 * 90f)), 0f, 1f))));
}
let _e764 = phi_6379_;
let _e769 = ldEdge;
param_200 = 0.05f;
param_201 = 0f;
param_202 = (_e711 - _e769);
let _e771 = ldS_f((&param_200), (&param_201), (&param_202));
let _e773 = ldFell;
let _e775 = ldFell;
param_203 = _e775;
param_204 = (_e773 - 0.04f);
let _e776 = (*p_6)[1u];
param_205 = _e776;
let _e777 = ldS_f((&param_203), (&param_204), (&param_205));
let _e781 = (_e764 * (_e669 * (1f - (((0.5f - (0.5f * max(_e686, (0.7f * _e673)))) * _e771) * _e777))));
let _e782 = (1f - _e691);
let _e784 = ldFell;
let _e786 = ldP;
let _e789 = (_e711 + 1f);
let _e790 = ldEdge;
let _e792 = (_e789 / (_e790 + 1f));
let _e803 = clamp(((_e711 + 0.85f) * 0.7407407f), 0f, 1f);
param_206 = _e803;
let _e804 = band_f((&param_206));
phi_6549_ = _e781;
if ((_e716 < 0f) && (_e738 >= _e690)) {
let _e809 = given.uKeys;
let _e816 = floor(_e716);
let _e817 = (_e816 + 5f);
param_207 = _e817;
let _e818 = hash11_f((&param_207));
let _e820 = (((_e809 * 0.45f) * sin((3.1415927f * clamp((_e695 * 2.5f), 0f, 1f)))) * step(0.72f, _e818));
let _e824 = given.uEnergy;
let _e826 = (_e804 * (0.5f + _e824));
let _e827 = (0.45f + _e826);
let _e829 = (_e716 - (_e827 * 0.9f));
let _e833 = (0.16f * _e827);
param_208 = (_e833 + 0.32f);
param_209 = (0.2f - ((0.12f + _e833) * 0.6f));
param_210 = abs((fract((_e829 - 0.2f)) - 0.5f));
let _e839 = ldS_f((&param_208), (&param_209), (&param_210));
param_211 = -0.2f;
param_212 = 0.4f;
param_213 = (0.2f - _e829);
let _e841 = ldS_f((&param_211), (&param_212), (&param_213));
param_214 = 0f;
param_215 = 0.02f;
param_216 = _e695;
let _e852 = ldS_f((&param_214), (&param_215), (&param_216));
param_217 = 0.14f;
param_218 = 0.03f;
param_219 = _e695;
let _e853 = ldS_f((&param_217), (&param_218), (&param_219));
let _e856 = given.uHits;
let _e858 = given.uCue;
param_220 = -0.95f;
param_221 = -0.1f;
param_222 = _e711;
let _e862 = ldS_f((&param_220), (&param_221), (&param_222));
let _e864 = ldEdge;
param_223 = 0.02f;
param_224 = 0f;
param_225 = (_e711 - _e864);
let _e866 = ldS_f((&param_223), (&param_224), (&param_225));
let _e867 = (((max(_e856, (0.8f * _e858)) * (_e852 * _e853)) * _e862) * _e866);
let _e874 = (_e816 - (floor((_e816 / 2f)) * 2f));
let _e875 = (*p_6)[1u];
let _e879 = ldOut;
let _e881 = (((_e875 - 0.385f) - (0.012f * _e711)) - (4f * _e879));
let _e882 = (_e881 * 58.823524f);
let _e883 = ldPx;
let _e886 = ldPx;
param_226 = (1f + (_e883 * 58.823524f));
param_227 = (1f - (_e886 * 58.823524f));
param_228 = abs(_e882);
let _e890 = ldS_f((&param_226), (&param_227), (&param_228));
param_229 = 1.9f;
param_230 = 0.6f;
param_231 = abs((_e882 + 1.5f));
let _e893 = ldS_f((&param_229), (&param_230), (&param_231));
let _e900 = sqrt(max((1f - (_e882 * _e882)), 0f));
param_232 = vec2<f32>((_e711 * 14f), ((_e881 * 176.47058f) + 4f));
let _e905 = noise_f((&param_232));
let _e931 = (((_e716 - _e816) - 0.5f) + (_e820 - ((0.5f * _e820) * _e820)));
let _e932 = (*p_6)[1u];
let _e938 = (0.25f + (0.03f * sin(((_e932 * 260f) + (_e816 * 2.1f)))));
let _e939 = (_e672 != 0f);
phi_1856_ = _e939;
if !(_e939) {
phi_1856_ = (_e678 != 0f);
}
let _e943 = phi_1856_;
phi_6385_ = _e938;
if _e943 {
phi_6385_ = (_e938 * ((1f - (0.5f * _e673)) + (0.65f * max(_e681, _e675))));
}
let _e951 = phi_6385_;
param_233 = (_e951 + _e726);
param_234 = (_e951 - (_e726 * 0.6f));
param_235 = abs(_e931);
let _e956 = ldS_f((&param_233), (&param_234), (&param_235));
let _e960 = (_e956 * (1f - (_e890 * (1f - _e874))));
let _e962 = clamp((_e931 / _e951), -1f, 1f);
let _e966 = sqrt((1f - ((_e962 * _e962) * 0.98f)));
let _e967 = ldP;
let _e968 = (_e967 < 0.019f);
phi_1912_ = _e968;
if !(_e968) {
phi_1912_ = _e651;
}
let _e971 = phi_1912_;
phi_6395_ = _e966;
phi_6390_ = _e962;
if _e971 {
phi_6395_ = mix(0.75f, _e966, _e722);
phi_6390_ = (_e962 * _e722);
}
let _e975 = phi_6395_;
let _e977 = phi_6390_;
phi_6396_ = _e977;
phi_6394_ = _e975;
if (_e681 > 0f) {
let _e983 = mix(_e977, ((((_e977 * _e977) * _e977) * _e977) * _e977), _e681);
phi_6396_ = _e983;
phi_6394_ = sqrt(max((1f - ((_e983 * _e983) * 0.98f)), 0f));
}
let _e990 = phi_6396_;
let _e992 = phi_6394_;
let _e993 = (*p_6)[1u];
let _e994 = ldP;
let _e1009 = (_e990 + (((((0.35f * sin(((((_e993 / _e994) * 2f) + (_e931 * 3f)) * 6.2831855f))) * _e722) * _e992) * (1f - _e681)) * (1f - (0.7f * _e679))));
let _e1010 = (_e816 + 2f);
param_236 = _e1010;
let _e1011 = hash11_f((&param_236));
param_237 = _e816;
let _e1015 = ldWarpDye_f((&param_237));
let _e1016 = ((vec3<f32>(0.93f, 0.89f, 0.8f) * (0.95f + (0.1f * _e1011))) * _e1015);
let _e1019 = given.uOwn[7i];
let _e1020 = (_e1019 != 0f);
phi_6400_ = _e1016;
if _e1020 {
if (_e1019 > 0f) {
param_238 = _e816;
let _e1022 = ldSett_f((&param_238));
phi_6397_ = _e1022;
} else {
let _e1025 = given.uKind[1i];
phi_6397_ = _e1025;
}
let _e1027 = phi_6397_;
param_239 = _e1010;
let _e1028 = hash11_f((&param_239));
phi_6400_ = mix(_e1016, (_e1027 * (0.9f + (0.2f * _e1028))), vec3(abs(_e1019)));
}
let _e1036 = phi_6400_;
let _e1041 = (*p_6)[1u];
param_240 = vec2<f32>(((_e931 * 14f) + (_e816 * 5f)), (_e1041 * 9f));
let _e1044 = noise_f((&param_240));
let _e1054 = (_e669 * (0.5f + (0.62f * clamp(dot(vec3<f32>(_e1009, 0f, _e992), _e661), 0f, 1f))));
phi_6405_ = _e1054;
if (_e679 > 0f) {
phi_6405_ = mix(_e1054, (_e669 * ((0.16f + (0.35f * _e992)) + (1.5f * pow(clamp((1f - abs((_e1009 + 0.3f))), 0f, 1f), 5f)))), vec3(_e679));
}
let _e1069 = phi_6405_;
phi_6407_ = _e1069;
if (_e686 > 0f) {
phi_6407_ = mix(_e1069, (_e669 * (0.3f + ((0.5f * _e1009) * _e1009))), vec3(_e686));
}
let _e1078 = phi_6407_;
param_241 = _e817;
let _e1084 = hash11_f((&param_241));
let _e1096 = mix(0.1f, -1.3f, clamp(((1f - _e858) * 1.5f), 0f, 1f));
let _e1097 = (*p_6)[1u];
let _e1098 = ldFell;
let _e1108 = ((((_e1097 - _e1098) - 0.034f) - (0.02f * sin((_e789 * 2.1f)))) - (0.003f * sin((_e711 * 17f))));
let _e1109 = (_e1108 * 95.2381f);
param_242 = (_e1096 - 0.015f);
param_243 = (_e1096 + 0.015f);
param_244 = _e711;
let _e1112 = ldS_f((&param_242), (&param_243), (&param_244));
let _e1118 = ((_e1112 * clamp((_e858 * 1.5f), 0f, 1f)) * (1f - (_e874 * _e960)));
param_245 = 2.6f;
param_246 = 0.4f;
param_247 = abs((_e1109 + 1.3f));
let _e1122 = ldS_f((&param_245), (&param_246), (&param_247));
let _e1128 = given.uKind[4i];
let _e1153 = ldPx;
param_248 = (1f + (_e1153 * 95.2381f));
param_249 = 0.9f;
param_250 = abs(_e1109);
let _e1157 = ldS_f((&param_248), (&param_249), (&param_250));
let _e1161 = (*p_6)[1u];
let _e1164 = ldP;
let _e1166 = (((_e1161 - (_e784 + ((0.5f - _e691) * _e786))) - ((0.024f * (_e782 * _e782)) * clamp((((_e792 * (1f - _e792)) * 4f) + (0.35f * _e792)), 0f, 1f))) / (0.33f * _e1164));
let _e1167 = ldPx;
let _e1168 = ldP;
param_251 = (1f + (_e1167 / (0.33f * _e1168)));
param_252 = 0.8f;
param_253 = abs(_e1166);
let _e1173 = ldS_f((&param_251), (&param_252), (&param_253));
param_254 = 0f;
param_255 = 0.2f;
param_256 = _e691;
let _e1174 = ldS_f((&param_254), (&param_255), (&param_256));
let _e1176 = (_e816 + _e690);
param_257 = vec2<f32>(((_e690 + 0.5f) * 0.041666668f), _e803);
let _e1187 = piece_f((&param_257));
m0_ = _e1187;
let _e1188 = _e1187.xyz;
let _e1190 = m0_[3u];
let _e1194 = m0_[3u];
param_258 = (_e1188 / vec3(max(_e1190, 0.05f)));
param_259 = clamp(_e1194, 0f, 1f);
let _e1196 = ldDye_f((&param_258), (&param_259));
let _e1197 = (vec3<f32>(0.86f, 0.8f, 0.69f) * _e1196);
phi_6422_ = _e1197;
if _e1020 {
if (_e1019 > 0f) {
param_260 = _e690;
let _e1199 = ldSett_f((&param_260));
phi_6419_ = _e1199;
} else {
let _e1202 = given.uKind[2i];
phi_6419_ = _e1202;
}
let _e1204 = phi_6419_;
let _e1205 = m0_[3u];
let _e1209 = m0_[3u];
phi_6422_ = mix(_e1197, mix(_e1204, (_e1188 / vec3(max(_e1205, 0.05f))), vec3((0.7f * clamp(_e1209, 0f, 1f)))), vec3(abs(_e1019)));
}
let _e1218 = phi_6422_;
param_261 = 2.6f;
param_262 = 0.5f;
param_263 = abs((_e1166 + 1.2f));
let _e1221 = ldS_f((&param_261), (&param_262), (&param_263));
param_264 = 0f;
param_265 = 0.2f;
param_266 = _e691;
let _e1223 = ldS_f((&param_264), (&param_265), (&param_266));
phi_6549_ = mix((mix((mix(mix((((_e781 * (1f - (mix(0.2f, (_e839 * ((_e841 * 0.42f) / (_e826 + 1.15f))), _e722) * (0.35f + (0.65f * _e656))))) * (1f - (0.62f * _e867))) * (1f - (_e893 * 0.45f))), ((vec3<f32>(0.62f, 0.44f, 0.28f) * (0.86f + (0.28f * _e905))) * ((_e669 * (0.55f + (0.5f * clamp((dot(vec3<f32>(0f, _e882, _e900), _e661) + 0.15f), 0f, 1f)))) + vec3(((0.12f * pow(clamp(((_e900 * 0.75f) + (_e881 * 35.294117f)), 0f, 1f), 18f)) * _e656)))), vec3(_e890)), ((_e1036 * (1f + ((_e681 * 0.5f) * (_e1044 - 0.5f)))) * (_e1078 * ((1f + (_e867 * mix(-0.45f, 0.35f, _e874))) + (((0.14f * _e874) * _e809) * step(0.72f, _e1084))))), vec3(mix(0.5f, _e960, _e722))) * (1f - ((0.45f * _e1118) * _e1122))), (((mix(_e1128, vec3<f32>(0.8f, 0.6f, 0.45f), vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.6f + (0.4f * clamp((0.5f + (_e1108 * 47.61905f)), 0f, 1f)))) * _e669) + vec3(((0.55f * pow(clamp((1f - abs((_e1109 - 0.3f))), 0f, 1f), 3f)) * (0.75f + (0.25f * sin((((_e711 * 60f) + (_e1108 * 57.14286f)) * 6.2831855f))))))), vec3((_e1118 * _e1157))) * (1f - ((0.3f * _e1221) * _e1223))), ((_e1218 * _e669) * (0.55f + (0.5f * clamp((0.6f + (_e1166 * 0.5f)), 0f, 1f)))), vec3(((_e1173 * _e1174) * (1f - ((_e1176 - (floor((_e1176 / 2f)) * 2f)) * _e960)))));
}
let _e1237 = phi_6549_;
let _e1238 = (_e716 < 0.45f);
phi_2365_ = _e1238;
if _e1238 {
phi_2365_ = (_e738 < (_e690 + 1f));
}
let _e1242 = phi_2365_;
phi_6577_ = _e1237;
if _e1242 {
let _e1245 = (_e738 * 0.5235988f);
let _e1250 = (_e738 * 1.3089969f);
param_267 = 0f;
param_268 = 2f;
param_269 = abs(_e716);
let _e1257 = ldS_f((&param_267), (&param_268), (&param_269));
let _e1259 = (_e689 - _e738);
param_270 = 0f;
param_271 = 3f;
param_272 = _e1259;
let _e1260 = ldS_f((&param_270), (&param_271), (&param_272));
let _e1262 = (_e716 + ((((0.1f * sin((_e1245 + (_e711 * 9f)))) + (0.06f * sin((_e1250 - (_e711 * 31f))))) * _e1257) * _e1260));
sag = vec2<f32>(0f, 0f);
let _e1263 = (_e673 > 0f);
phi_6450_ = _e1262;
phi_6449_ = _e738;
if _e1263 {
param_273 = 0f;
param_274 = 2f;
param_275 = abs(_e1262);
let _e1287 = ldS_f((&param_273), (&param_274), (&param_275));
param_276 = 0.5f;
param_277 = 4f;
param_278 = _e1259;
let _e1289 = ldS_f((&param_276), (&param_277), (&param_278));
sag = (((vec2<f32>(((0.26f * sin(((_e738 * 0.7853982f) + (_e1262 * 1.3f)))) + (0.14f * sin(((_e738 * 2.0943952f) - (_e1262 * 2.1f))))), ((0.24f * sin(((_e1262 * 0.33f) + _e1245))) + (0.14f * sin(((_e1262 * 0.9f) - _e1250))))) * _e673) * _e1287) * _e1289);
let _e1292 = sag[0u];
let _e1295 = sag[1u];
phi_6450_ = (_e1262 + _e1292);
phi_6449_ = (_e738 + _e1295);
}
let _e1298 = phi_6450_;
let _e1300 = phi_6449_;
let _e1301 = floor(_e1300);
let _e1303 = min(floor(_e1298), -1f);
let _e1307 = (_e1301 - (floor((_e1301 / 24f)) * 24f));
let _e1309 = ((_e1298 - _e1303) - 0.5f);
let _e1311 = ((_e1300 - _e1301) - 0.5f);
param_279 = vec2<f32>(fract((_e1300 * 0.041666668f)), _e803);
let _e1315 = piece_f((&param_279));
m_1 = _e1315;
param_280 = 0.1f;
param_281 = 0.5f;
let _e1317 = m_1[3u];
param_282 = _e1317;
let _e1318 = ldS_f((&param_280), (&param_281), (&param_282));
param_283 = (_e1307 + 1.3f);
let _e1320 = hash11_f((&param_283));
param_284 = vec2<f32>(((_e1307 + 0.5f) * 0.041666668f), clamp((_e803 + ((_e1320 - 0.5f) * 0.07f)), 0f, 1f));
let _e1328 = piece_f((&param_284));
md = _e1328;
let _e1329 = (_e1307 + 7.7f);
param_285 = _e1329;
let _e1330 = hash11_f((&param_285));
param_286 = _e1329;
let _e1332 = hash11_f((&param_286));
param_287 = (0.42f * _e1330);
param_288 = ((0.42f * _e1332) + 0.4f);
let _e1336 = md[3u];
param_289 = _e1336;
let _e1337 = ldS_f((&param_287), (&param_288), (&param_289));
let _e1338 = _e1328.xyz;
let _e1339 = md[3u];
param_290 = (_e1338 / vec3(max(_e1339, 0.05f)));
param_291 = (_e1337 * 0.95f);
let _e1344 = ldDye_f((&param_290), (&param_291));
let _e1346 = select(1f, -1f, (_e1309 < 0f));
let _e1348 = select(1f, -1f, (_e1311 < 0f));
param_292 = _e1303;
param_293 = _e1301;
param_294 = _e1318;
let _e1349 = ldCross_f((&param_292), (&param_293), (&param_294));
param_295 = _e1303;
param_296 = (_e1301 + _e1348);
param_297 = _e1318;
let _e1351 = ldCross_f((&param_295), (&param_296), (&param_297));
param_298 = (_e1303 + _e1346);
param_299 = _e1301;
param_300 = _e1318;
let _e1353 = ldCross_f((&param_298), (&param_299), (&param_300));
let _e1354 = abs(_e1311);
let _e1355 = (2f * _e1354);
let _e1356 = abs(_e1309);
let _e1357 = (2f * _e1356);
let _e1358 = (_e1351 - _e1349);
let _e1363 = (_e1353 - _e1349);
param_301 = (_e1303 + 0.7f);
let _e1370 = hash11_f((&param_301));
let _e1378 = ((0.43f + (0.03f * _e1370)) + (0.035f * sin(((_e738 * 1.0471976f) + (_e1303 * 2.3f)))));
let _e1386 = ((0.44f + (0.03f * _e1320)) + (0.035f * sin(((_e1298 * 0.7f) + (_e1307 * 2.9f)))));
let _e1387 = (_e672 != 0f);
phi_2667_ = _e1387;
if !(_e1387) {
phi_2667_ = (_e678 != 0f);
}
let _e1391 = phi_2667_;
phi_6454_ = _e1386;
phi_6453_ = _e1378;
if _e1391 {
let _e1393 = (1f - (0.66f * _e673));
let _e1395 = (0.04f * _e681);
phi_6454_ = ((_e1386 * _e1393) + _e1395);
phi_6453_ = ((_e1378 * _e1393) + _e1395);
}
let _e1400 = phi_6454_;
let _e1402 = phi_6453_;
let _e1404 = clamp((_e1309 / _e1402), -1f, 1f);
let _e1405 = (_e1311 / _e1400);
let _e1406 = clamp(_e1405, -1f, 1f);
let _e1411 = (_e681 > 0f);
phi_6456_ = _e1406;
phi_6455_ = _e1404;
if _e1411 {
phi_6456_ = mix(_e1406, ((((_e1406 * _e1406) * _e1406) * _e1406) * _e1406), _e681);
phi_6455_ = mix(_e1404, ((((_e1404 * _e1404) * _e1404) * _e1404) * _e1404), _e681);
}
let _e1423 = phi_6456_;
let _e1425 = phi_6455_;
let _e1429 = sqrt(max((1f - (_e1425 * _e1425)), 0f));
let _e1433 = sqrt(max((1f - (_e1423 * _e1423)), 0f));
let _e1436 = (((_e1349 + (((_e1358 * 0.5f) * _e1355) * _e1355)) + (0.75f * _e1429)) - step(0.999f, abs(_e1404)));
let _e1439 = (((1f - (_e1349 + (((_e1363 * 0.5f) * _e1357) * _e1357))) + (0.75f * _e1433)) - step(0.999f, abs(_e1406)));
let _e1440 = (_e726 * 1.2f);
param_302 = (-0.06f - _e1440);
param_303 = (0.06f + _e1440);
param_304 = (_e1436 - _e1439);
let _e1444 = ldS_f((&param_302), (&param_303), (&param_304));
nw = vec3<f32>(_e1425, (((-(_e1358) * _e1355) * _e1348) * 0.9f), (_e1429 + 0.25f));
let _e1454 = ((1f - _e681) * (1f - (0.75f * _e679)));
let _e1464 = nw[0u];
nw[0u] = (_e1464 + (((0.3f * sin((((_e1300 * 2f) + (_e1309 * 2.4f)) * 6.2831855f))) * _e722) * _e1454));
nf = vec3<f32>((((_e1363 * _e1357) * _e1346) * 0.9f), _e1423, (_e1433 + 0.25f));
let _e1471 = (_e1298 * 2f);
let _e1480 = nf[1u];
nf[1u] = (_e1480 + (((0.3f * sin(((_e1471 - (_e1311 * 2.4f)) * 6.2831855f))) * _e722) * _e1454));
let _e1482 = nf;
let _e1483 = nw;
let _e1488 = (_e1303 + 2f);
param_305 = _e1488;
let _e1489 = hash11_f((&param_305));
param_306 = _e1303;
let _e1493 = ldWarpDye_f((&param_306));
let _e1494 = ((vec3<f32>(0.93f, 0.89f, 0.8f) * (0.95f + (0.1f * _e1489))) * _e1493);
param_307 = _e1301;
let _e1497 = ldHerring_f((&param_307));
let _e1501 = ((vec3<f32>(0.86f, 0.8f, 0.69f) * ((0.94f + (0.12f * _e1320)) - (0.1f * _e1497))) * _e1344);
let _e1504 = given.uOwn[7i];
phi_6473_ = _e1501;
phi_6469_ = _e1494;
if (_e1504 != 0f) {
let _e1506 = (_e1504 > 0f);
if _e1506 {
param_308 = _e1303;
let _e1507 = ldSett_f((&param_308));
phi_6463_ = _e1507;
} else {
let _e1510 = given.uKind[1i];
phi_6463_ = _e1510;
}
let _e1512 = phi_6463_;
if _e1506 {
param_309 = _e1307;
let _e1513 = ldSett_f((&param_309));
phi_6464_ = _e1513;
} else {
let _e1516 = given.uKind[2i];
phi_6464_ = _e1516;
}
let _e1518 = phi_6464_;
param_310 = _e1488;
let _e1519 = hash11_f((&param_310));
let _e1524 = vec3(abs(_e1504));
let _e1526 = md[3u];
phi_6473_ = mix(_e1501, (mix(_e1518, (_e1338 / vec3(max(_e1526, 0.05f))), vec3((0.75f * _e1337))) * (0.9f + (0.2f * _e1320))), _e1524);
phi_6469_ = mix(_e1494, (_e1512 * (0.9f + (0.2f * _e1519))), _e1524);
}
let _e1538 = phi_6473_;
let _e1540 = phi_6469_;
phi_6492_ = _e1540;
phi_6489_ = _e1538;
if _e1411 {
let _e1541 = (_e681 * 0.7f);
param_311 = vec2<f32>(((_e1309 * 15f) + (_e1303 * 5f)), ((_e1307 + _e1311) * 0.5f));
let _e1548 = noise_f((&param_311));
param_312 = vec2<f32>((_e1298 * 0.5f), ((_e1311 * 15f) + (_e1307 * 5f)));
let _e1558 = noise_f((&param_312));
phi_6492_ = (_e1540 * (1f + (_e1541 * (_e1548 - 0.5f))));
phi_6489_ = (_e1538 * (1f + (_e1541 * (_e1558 - 0.5f))));
}
let _e1564 = phi_6492_;
let _e1566 = phi_6489_;
let _e1567 = (_e1298 > 0f);
if _e1567 {
param_313 = 1f;
param_314 = 0.8f;
param_315 = length(vec2<f32>((_e1298 * 2.3809524f), _e1405));
let _e1571 = ldS_f((&param_313), (&param_314), (&param_315));
phi_6480_ = _e1571;
} else {
phi_6480_ = 1f;
}
let _e1573 = phi_6480_;
phi_6505_ = normalize(mix(_e1482, _e1483, vec3(_e1444)));
phi_6499_ = max(_e1436, _e1439);
phi_6493_ = _e1444;
if _e1567 {
phi_6505_ = normalize(vec3<f32>((_e1298 * 2.4f), _e1423, 0.6f));
phi_6499_ = 1.2f;
phi_6493_ = 0f;
}
let _e1578 = phi_6505_;
let _e1580 = phi_6499_;
let _e1582 = phi_6493_;
let _e1584 = mix(_e1566, _e1564, vec3(_e1582));
param_316 = 0f;
param_317 = 1.15f;
param_318 = _e1580;
let _e1585 = ldS_f((&param_316), (&param_317), (&param_318));
let _e1586 = mix(0.62f, 1f, _e1585);
let _e1588 = clamp(dot(_e1578, _e661), 0f, 1f);
let _e1599 = (_e1584 * _e669);
let _e1604 = given.uHigh;
let _e1610 = ((_e1599 * (mix(0.76f, (0.46f + (0.6f * _e1588)), _e722) * mix(0.85f, _e1586, _e722))) + (mix(vec3<f32>(1f, 1f, 1f), _e1584, vec3<f32>(0.4f, 0.4f, 0.4f)) * (((pow(clamp(dot(_e1578, normalize((_e661 + vec3<f32>(0f, 0f, 1f)))), 0f, 1f), 24f) * _e722) * _e656) * (0.05f + (0.3f * _e1604)))));
phi_6515_ = _e1610;
if (_e679 > 0f) {
let _e1612 = dot(_e1578, vec3<f32>(-0.49629167f, 0.4466625f, 0.7444375f));
param_319 = 0.35f;
param_320 = 0.95f;
param_321 = _e1612;
let _e1616 = ldS_f((&param_319), (&param_320), (&param_321));
param_322 = 0.88f;
param_323 = 1f;
param_324 = _e1612;
let _e1625 = ldS_f((&param_322), (&param_323), (&param_324));
phi_6515_ = mix(_e1610, (((_e1599 * ((0.1f + (0.3f * clamp(_e1588, 0f, 1f))) + (0.75f * _e1616))) + (((mix(_e1584, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.45f, 0.45f)) * _e669) * (0.85f + (0.5f * _e1604))) * _e1625)) * mix(0.6f, _e1586, _e722)), vec3(_e679));
}
let _e1633 = phi_6515_;
phi_6556_ = _e1633;
if (_e675 > 0f) {
let _e1636 = (_e1307 + _e1311);
param_325 = (vec2<f32>(_e1298, _e1636) * 3.1f);
let _e1639 = noise_f((&param_325));
param_326 = (vec2<f32>((_e1298 + 40f), _e1636) * 3.1f);
let _e1643 = noise_f((&param_326));
let _e1647 = (vec2<f32>(_e1309, _e1311) + ((vec2<f32>(_e1639, _e1643) - vec2<f32>(0.5f, 0.5f)) * 0.22f));
d_2 = _e1647;
let _e1648 = dot(_e1647, _e1647);
let _e1651 = d_2[1u];
param_327 = (vec2<f32>((_e1471 + (3f * _e1651)), _e1636) * 8f);
let _e1656 = noise_f((&param_327));
phi_6556_ = mix(_e1633, mix((_e1599 * 0.72f), (((mix(_e1566, _e1564, vec3(step(0.5f, _e1349))) * _e669) * ((0.36f + (0.75f * exp((_e1648 * -4.4f)))) + (0.5f * dot(_e1647, vec2<f32>(-0.75f, 0.6f))))) * (0.65f + (0.6f * _e1656))), vec3(_e722)), vec3(_e675));
}
let _e1679 = phi_6556_;
phi_6576_ = 1f;
phi_6571_ = _e1237;
if _e1263 {
sf = abs((fract(vec2<f32>(((_e1298 + 0.3f) + (0.1f * _e673)), (_e1300 + 0.28f))) - vec2<f32>(0.5f, 0.5f)));
param_328 = (_e1402 + 0.15f);
param_329 = (_e1402 - 0.05f);
let _e1691 = sf[0u];
param_330 = _e1691;
let _e1692 = ldS_f((&param_328), (&param_329), (&param_330));
param_331 = (_e1400 + 0.15f);
param_332 = (_e1400 - 0.05f);
let _e1696 = sf[1u];
param_333 = _e1696;
let _e1697 = ldS_f((&param_331), (&param_332), (&param_333));
param_334 = (_e1402 + _e726);
param_335 = (_e1402 - _e726);
param_336 = _e1356;
let _e1707 = ldS_f((&param_334), (&param_335), (&param_336));
param_337 = (_e1400 + _e726);
param_338 = (_e1400 - _e726);
param_339 = _e1354;
let _e1710 = ldS_f((&param_337), (&param_338), (&param_339));
param_340 = 0f;
param_341 = 0.12f;
param_342 = _e673;
let _e1713 = ldS_f((&param_340), (&param_341), (&param_342));
param_343 = 0f;
param_344 = 0.3f;
param_345 = (_e689 - _e1300);
let _e1725 = ldS_f((&param_343), (&param_344), (&param_345));
phi_6576_ = max(mix(mix(1f, ((2.4f * (_e1402 + _e1400)) - ((4f * _e1402) * _e1400)), _e673), max(_e1707, _e1710), _e722), (1f - _e1713));
phi_6571_ = (_e1237 * (1f - (((((0.4f * max(_e1692, _e1697)) * (0.4f + (0.6f * _e656))) * (1f - (0.8f * _e686))) * _e722) * _e1725)));
}
let _e1730 = phi_6576_;
let _e1732 = phi_6571_;
phi_6561_ = _e1679;
if (_e686 > 0f) {
let _e1736 = (1f - (mix(_e1433, _e1429, _e1582) * 0.75f));
phi_6561_ = mix(_e1679, (((_e1584 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1584 * 0.7f))) * _e669) * mix(0.85f, (0.42f + ((1.1f * _e1736) * _e1736)), _e722)), vec3(_e686));
}
let _e1749 = phi_6561_;
let _e1750 = ldStir;
phi_6568_ = _e1749;
if (_e1750 > 0f) {
let _e1755 = given.uKind[4i];
let _e1760 = ldRing_f();
phi_6568_ = (_e1749 + ((((((vec3<f32>(0.12f, 0.12f, 0.12f) + _e1584) * mix(_e1755, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.3f, 0.3f))) * (vec3<f32>(0.15f, 0.15f, 0.15f) + _e669)) * _e1760) * (0.2f + (0.65f * _e1580))) * 0.55f));
}
let _e1768 = phi_6568_;
param_346 = 0f;
param_347 = 1.5f;
param_348 = -(_e1298);
let _e1770 = ldS_f((&param_346), (&param_347), (&param_348));
param_349 = -1f;
param_350 = 1f;
param_351 = (_e689 - _e1300);
let _e1773 = ldS_f((&param_349), (&param_350), (&param_351));
if (_e1301 < _e690) {
phi_6572_ = 1f;
} else {
param_352 = 0.35f;
param_353 = 1f;
param_354 = _e691;
let _e1778 = ldS_f((&param_352), (&param_353), (&param_354));
phi_6572_ = _e1778;
}
let _e1780 = phi_6572_;
phi_6577_ = mix(_e1732, (_e1768 * (mix(0.82f, 1f, _e1770) * mix(0.8f, 1f, _e1773))), vec3(((_e1573 * _e1780) * _e1730)));
}
let _e1786 = phi_6577_;
let _e1787 = (*p_6)[0u];
let _e1788 = ldEdge;
phi_6578_ = _e1786;
if (_e1787 < _e1788) {
let _e1790 = ldFold;
phi_6578_ = (_e1786 * _e1790);
}
let _e1793 = phi_6578_;
param_355 = vec3<f32>(0.75f, 0.75f, 0.75f);
param_356 = 0.13f;
let _e1794 = ldGround_f((&param_355), (&param_356));
let _e1796 = ldFar;
let _e1798 = mix(_e1793, (_e1794 * _e669), vec3(_e1796));
let _e1799 = ldEdge;
let _e1802 = ldOut;
let _e1805 = vec2<f32>(((_e1799 + 0.20499998f) + (2.5f * _e1802)), -0.1f);
param_357 = 0.13f;
let _e1806 = rot_f((&param_357));
let _e1807 = (*p_6);
let _e1809 = (_e1806 * (_e1807 - _e1805));
g_1 = _e1809;
let _e1811 = g_1[1u];
let _e1812 = g_1[1u];
let _e1816 = clamp((1f - ((_e1811 * _e1812) * 11.890608f)), 0f, 1f);
let _e1821 = ((0.044f * sqrt(_e1816)) * (0.35f + (0.65f * _e1816)));
param_358 = 0.13f;
let _e1822 = rot_f((&param_358));
let _e1823 = (*p_6);
gs = (_e1822 * ((_e1823 - _e1805) - vec2<f32>(0.022f, -0.016f)));
let _e1828 = gs[1u];
let _e1829 = gs[1u];
let _e1833 = clamp((1f - ((_e1828 * _e1829) * 11.890608f)), 0f, 1f);
let _e1839 = (*p_6)[0u];
let _e1840 = ldEdge;
phi_6579_ = _e1798;
if (_e1839 > _e1840) {
let _e1843 = gs[0u];
param_359 = 0.016f;
param_360 = -0.016f;
param_361 = (abs(_e1843) - ((0.046f * sqrt(_e1833)) * (0.35f + (0.65f * _e1833))));
let _e1846 = ldS_f((&param_359), (&param_360), (&param_361));
param_362 = 0f;
param_363 = 0.08f;
param_364 = _e1833;
let _e1848 = ldS_f((&param_362), (&param_363), (&param_364));
let _e1855 = ldPx;
let _e1858 = g_1[0u];
let _e1861 = ldPx;
param_365 = _e1861;
param_366 = -(_e1855);
param_367 = (abs(_e1858) - _e1821);
let _e1862 = ldS_f((&param_365), (&param_366), (&param_367));
let _e1864 = (_e1862 * step(0.001f, _e1816));
let _e1865 = g_1[0u];
let _e1868 = clamp((_e1865 / max(_e1821, 0.004f)), -1f, 1f);
let _e1869 = g_1[0u];
let _e1871 = g_1[1u];
let _e1875 = g_1[1u];
param_368 = vec2<f32>(((_e1869 * 90f) + sin((_e1871 * 9f))), (_e1875 * 5f));
let _e1878 = noise_f((&param_368));
let _e1912 = ldPx;
let _e1914 = ldPx;
param_369 = _e1914;
param_370 = -(_e1912);
param_371 = (length((max((abs(_e1809) - vec2<f32>(0.02f, 0.12f)), vec2<f32>(-0.012f, -0.012f)) + vec2<f32>(0.012f, 0.012f))) - 0.012f);
let _e1915 = ldS_f((&param_369), (&param_370), (&param_371));
let _e1919 = ldPx;
let _e1921 = g_1[0u];
let _e1923 = g_1[1u];
let _e1924 = g_1[1u];
let _e1926 = g_1[1u];
let _e1928 = g_1[1u];
let _e1936 = ldPx;
param_372 = _e1936;
param_373 = -(_e1919);
param_374 = (abs(_e1921) - (0.016f * sqrt(clamp((1f - ((((_e1923 * _e1924) * _e1926) * _e1928) * 6369.427f)), 0f, 1f))));
let _e1937 = ldS_f((&param_372), (&param_373), (&param_374));
let _e1938 = g_1[0u];
let _e1940 = clamp((_e1938 * 62.499996f), -1f, 1f);
let _e1942 = given.uPhrase;
let _e1947 = given.uKind[3i];
param_375 = _e1947;
param_376 = (0.25f + (0.6f * _e1942));
let _e1948 = ldDye_f((&param_375), (&param_376));
let _e1959 = g_1[1u];
let _e1961 = g_1[0u];
let _e1971 = mix(mix(mix((_e1798 * (1f - (((0.5f * _e1846) * _e1848) * (0.4f + (0.6f * _e656))))), ((((vec3<f32>(0.66f, 0.46f, 0.28f) * (0.84f + (0.3f * _e1878))) * _e669) * (0.5f + (0.62f * clamp(dot(normalize(vec3<f32>(_e1868, 0.25f, (sqrt(max((1f - (_e1868 * _e1868)), 0f)) + 0.3f))), _e661), 0f, 1f)))) + (_e669 * (0.18f * pow(clamp((1f - abs((_e1868 + 0.45f))), 0f, 1f), 14f)))), vec3(_e1864)), (vec3<f32>(0.16f, 0.11f, 0.08f) * _e669), vec3((_e1915 * _e1864))), ((vec3<f32>(0.84f, 0.77f, 0.64f) * _e1948) * ((_e669 * (0.45f + (0.6f * clamp(dot(vec3<f32>(_e1940, 0f, sqrt((1f - (_e1940 * _e1940)))), _e661), 0f, 1f)))) * (0.86f + (0.14f * sin(((_e1959 * 700f) + (_e1961 * 90f))))))), vec3((_e1937 * _e1864)));
let _e1972 = ldOut;
let _e1974 = (0.185f + (2.5f * _e1972));
let _e1975 = (*p_6)[0u];
let _e1976 = ldEdge;
let _e1978 = ((_e1975 - _e1976) / _e1974);
phi_6580_ = _e1971;
if (_e1978 < 1f) {
let _e1980 = ldFell;
let _e1981 = ldP;
let _e1986 = (_e1980 + ((0.3f * _e1981) * cos((6.2831855f * _e691))));
let _e1987 = (-0.015f - _e1986);
let _e2001 = ((_e1987 - (0.16f * ((1f - (3f * _e1978)) + ((1.5f * _e1978) * _e1978)))) / _e1974);
let _e2002 = (*p_6)[1u];
let _e2010 = ((((_e2002 - _e1986) - (_e1987 * _e1978)) - (((-0.16f * _e1978) * (1f - _e1978)) * (1f - (0.5f * _e1978)))) / sqrt((1f + (_e2001 * _e2001))));
param_377 = 0.012f;
param_378 = 0f;
param_379 = abs((_e2010 + 0.013f));
let _e2013 = ldS_f((&param_377), (&param_378), (&param_379));
let _e2031 = ldPx;
let _e2033 = ldPx;
param_380 = (0.0045f + _e2031);
param_381 = (0.0045f - _e2033);
param_382 = abs(_e2010);
let _e2036 = ldS_f((&param_380), (&param_381), (&param_382));
phi_6580_ = mix((_e1971 * (1f - ((0.4f * _e2013) * (1f - _e1864)))), ((vec3<f32>(0.93f, 0.87f, 0.76f) * _e669) * ((0.8f + (_e2010 * 55.555557f)) + (0.1f * sin((((_e1978 * 34f) + (_e2010 * 120f)) * 6.2831855f))))), vec3(_e2036));
}
let _e2040 = phi_6580_;
phi_6579_ = _e2040;
}
let _e2042 = phi_6579_;
return _e2042;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_383: f32;
var param_384: f32;
var param_385: f32;
var param_386: f32;
var param_387: f32;
var param_388: f32;
var param_389: vec2<f32>;
var param_390: vec2<f32>;
var param_391: vec3<f32>;
var param_392: f32;
var phi_6733_: f32;
let _e458 = given.uRes[1u];
ldPx = (1f / _e458);
ldP = 0.0195f;
let _e462 = given.uOwn[0i];
if (_e462 != 0f) {
let _e469 = ldP;
ldP = (_e469 * exp2((-(_e462) * select(1.6f, 0.85f, (_e462 > 0f)))));
}
let _e471 = (*p_7);
ldAt = _e471;
let _e474 = given.uOwn[1i];
let _e478 = given.uOwn[2i];
let _e483 = given.uOwn[4i];
let _e488 = given.uOwn[5i];
let _e493 = given.uOwn[6i];
let _e494 = abs(_e493);
let _e498 = given.uOwn[7i];
ldStir = clamp((2f * (((((abs(_e474) + abs(_e478)) + abs(_e483)) + abs(_e488)) + _e494) + abs(_e498))), 0f, 1f);
ldFold = 1f;
ldFar = 0f;
ldOut = 0f;
let _e504 = given.uVar;
let _e505 = (_e504 < 0.5f);
if _e505 {
ldFell = 0.1f;
ldEdge = 0.5f;
} else {
ldFell = 0.26f;
ldEdge = 0.6f;
ldOut = clamp((_e494 * 1.3f), 0f, 1f);
}
if (_e478 > 0f) {
let _e511 = (*p_7)[1u];
let _e514 = max((1f - ((1.55f * _e478) * _e511)), 0.11f);
let _e515 = (1f / _e514);
let _e516 = (*p_7);
(*p_7) = (_e516 * _e515);
let _e521 = ldPx;
ldPx = (_e521 * max(_e515, ((0.3f / _e514) * _e515)));
param_383 = 1.6f;
param_384 = 6.5f;
param_385 = _e515;
let _e524 = ldS_f((&param_383), (&param_384), (&param_385));
ldFar = ((0.85f * _e478) * _e524);
let _e528 = ldEdge;
ldEdge = (_e528 + (_e478 * select(2f, 2.2f, _e505)));
let _e530 = ldOut;
ldOut = max(_e530, _e478);
}
if (_e478 < 0f) {
let _e533 = -(_e478);
let _e535 = (*p_7)[0u];
let _e538 = (*p_7)[1u];
let _e541 = given.uTime;
let _e548 = (((_e535 * 6.5f) + (0.7f * sin(((_e538 * 1.7f) + (_e541 * 0.23f))))) + (_e541 * 0.11f));
let _e549 = (*p_7)[0u];
let _e551 = (*p_7)[1u];
let _e555 = (((_e549 * 15f) - (_e551 * 1.3f)) - (_e541 * 0.17f));
if _e505 {
param_386 = 0.5f;
param_387 = 0.2f;
let _e556 = (*p_7)[0u];
param_388 = _e556;
let _e557 = ldS_f((&param_386), (&param_387), (&param_388));
phi_6733_ = _e557;
} else {
phi_6733_ = 1f;
}
let _e559 = phi_6733_;
let _e560 = (_e533 * _e559);
let _e567 = (*p_7)[0u];
(*p_7)[0u] = (_e567 + (_e560 * ((0.055f * sin(_e548)) + (0.02f * sin(_e555)))));
let _e570 = cos(_e548);
let _e572 = (*p_7)[1u];
(*p_7)[1u] = (_e572 - ((_e560 * 0.03f) * _e570));
ldFold = (1f + (_e560 * (((0.36f * _e570) + (0.26f * cos(_e555))) - 0.1f)));
let _e581 = ldOut;
ldOut = max(_e581, _e533);
}
if _e505 {
let _e583 = (*p_7);
param_389 = _e583;
let _e584 = ldLinen_f((&param_389));
return _e584;
}
let _e585 = ldOut;
let _e587 = ldEdge;
ldEdge = (_e587 + (0.75f * _e585));
let _e589 = ldOut;
let _e594 = ldFell;
ldFell = (_e594 + ((0.5f * _e589) + (5f * max(_e478, 0f))));
let _e596 = (*p_7);
param_390 = _e596;
let _e597 = ldPaper_f((&param_390));
let _e598 = ldFold;
param_391 = vec3<f32>(0.85f, 0.85f, 0.85f);
param_392 = 0.1f;
let _e600 = ldGround_f((&param_391), (&param_392));
let _e601 = ldFar;
return mix((_e597 * _e598), _e600, vec3(_e601));
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_393: f32;
var phi_6734_: f32;
let _e449 = given.uStand[0u];
param_393 = _e449;
let _e450 = rot_f((&param_393));
let _e451 = (*p_8);
(*p_8) = (_e450 * _e451);
let _e455 = given.uBend[0u];
if (_e455 > 1.5f) {
let _e457 = (6.2831855f / _e455);
let _e458 = (*p_8);
let _e459 = length(_e458);
if (_e459 > 0.00001f) {
let _e462 = (*p_8)[1u];
let _e464 = (*p_8)[0u];
phi_6734_ = atan2(_e462, _e464);
} else {
phi_6734_ = 0f;
}
let _e467 = phi_6734_;
let _e474 = abs(((_e467 - (floor((_e467 / _e457)) * _e457)) - (3.1415927f / _e455)));
(*p_8) = (vec2<f32>(cos(_e474), sin(_e474)) * _e459);
}
let _e481 = given.uBend[1u];
let _e483 = (*p_8);
let _e484 = (*p_8);
let _e489 = (*p_8);
(*p_8) = (_e489 * max(0.2f, (1f + ((0.55f * _e481) * dot(_e483, _e484)))));
let _e493 = given.uBend[2u];
let _e496 = (*p_8)[1u];
let _e499 = given.uTime;
let _e503 = (*p_8)[1u];
let _e511 = (*p_8)[0u];
let _e516 = (*p_8)[0u];
let _e525 = (*p_8);
(*p_8) = (_e525 + (vec2<f32>((sin(((_e496 * 9f) + (_e499 * 0.53f))) + (0.6f * sin(((_e503 * 21f) - (_e499 * 0.71f))))), (sin(((_e511 * 8f) - (_e499 * 0.47f))) + (0.6f * sin(((_e516 * 19f) + (_e499 * 0.67f)))))) * (0.02f * _e493)));
let _e527 = (*p_8);
let _e530 = given.uStand[3u];
let _e534 = given.uStand;
return ((_e527 / vec2(_e530)) + _e534.yz);
}
fn main_1() {
var param_394: vec2<f32>;
var param_395: vec2<f32>;
var param_396: vec3<f32>;
var param_397: vec2<f32>;
var param_398: vec3<f32>;
var param_399: f32;
var param_400: vec3<f32>;
var param_401: vec2<f32>;
var phi_6360_: vec2<f32>;
var phi_6361_: vec3<f32>;
let _e454 = gl_FragCoord_1[0u];
let _e457 = given.uRes[1u];
let _e459 = gl_FragCoord_1[1u];
let _e461 = gl_FragCoord_1;
let _e466 = vec4<f32>(_e454, (_e457 - _e459), _e461.z, _e461.w).xy;
let _e468 = given.uRes;
let _e472 = ((_e466 - (_e468 * 0.5f)) / vec2(_e457));
let _e474 = given.uSize;
let _e477 = (_e472 / vec2((0.5f + _e474)));
let _e479 = given.uWorld;
let _e480 = (_e479 > 0.5f);
phi_6360_ = _e477;
if _e480 {
param_394 = _e477;
let _e481 = worldStand_f((&param_394));
phi_6360_ = _e481;
}
let _e483 = phi_6360_;
param_395 = _e483;
let _e484 = render_f((&param_395));
let _e485 = max(_e484, vec3<f32>(0f, 0f, 0f));
phi_6361_ = _e485;
if _e480 {
param_396 = _e485;
param_397 = _e472;
let _e486 = worldColour_f((&param_396), (&param_397));
phi_6361_ = _e486;
}
let _e488 = phi_6361_;
param_398 = _e488;
let _e490 = given.uHue;
param_399 = _e490;
let _e491 = hueShift_f((&param_398), (&param_399));
param_400 = _e491;
let _e492 = grade_f((&param_400));
let _e494 = given.uTime;
param_401 = (_e466 + vec2((fract(_e494) * 91.7f)));
let _e499 = hash21_f((&param_401));
let _e504 = clamp((_e492 + vec3(((_e499 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e504.x, _e504.y, _e504.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
