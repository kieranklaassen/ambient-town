const table_0: array<f32, 8> = array<f32, 8>(1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f);
const table_1: array<vec2<i32>, 8> = array<vec2<i32>, 8>(vec2<i32>(1i, 2i), vec2<i32>(1i, 2i), vec2<i32>(1i, 3i), vec2<i32>(1i, 3i), vec2<i32>(2i, 3i), vec2<i32>(2i, 4i), vec2<i32>(0i, 4i), vec2<i32>(1i, 4i));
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
var<private> sfHt: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> sfGo: f32;
var<private> sfRd: vec3<f32>;
var<private> sfF: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e396 = (*p);
(*p) = fract((_e396 * vec2<f32>(105.354f, 406.228f)));
let _e399 = (*p);
let _e400 = (*p);
let _e403 = (*p);
(*p) = (_e403 + vec2(dot(_e399, (_e400 + vec2<f32>(47.04f, 47.04f)))));
let _e407 = (*p)[0u];
let _e409 = (*p)[1u];
return fract((_e407 * _e409));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = (*c);
let _e404 = (*c)[2u];
let _e408 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e396.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e408)) * _e404);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e398 = (*c_1);
let _e403 = (*c_1);
let _e409 = (*c_1)[2u];
let _e411 = (*c_1)[1u];
let _e414 = mix(vec4<f32>(_e398.z, _e398.y, -1f, 0.6666667f), vec4<f32>(_e403.y, _e403.z, 0f, -0.33333334f), vec4(step(_e409, _e411)));
q = _e414;
let _e417 = (*c_1)[0u];
let _e422 = (*c_1)[0u];
let _e427 = q[0u];
let _e428 = (*c_1)[0u];
r = mix(vec4<f32>(_e414.x, _e414.y, _e414.w, _e417), vec4<f32>(_e422, _e414.y, _e414.z, _e414.x), vec4(step(_e427, _e428)));
let _e433 = r[0u];
let _e435 = r[3u];
let _e437 = r[1u];
let _e439 = (_e433 - min(_e435, _e437));
let _e441 = r[2u];
let _e442 = r[3u];
let _e443 = r[1u];
let _e450 = r[0u];
let _e453 = r[0u];
return vec3<f32>(abs((_e441 + ((_e442 - _e443) / ((6f * _e439) + 0.000001f)))), (_e439 / (_e450 + 0.000001f)), _e453);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5640_: bool;
let _e400 = given.uCalm;
let _e401 = (_e400 <= 0f);
phi_5640_ = _e401;
if _e401 {
let _e403 = given.uPull;
phi_5640_ = (_e403 <= 0f);
}
let _e406 = phi_5640_;
if _e406 {
let _e407 = (*c_2);
return _e407;
}
let _e408 = (*c_2);
param = _e408;
let _e409 = gradeToHsv_f((&param));
h = _e409;
let _e411 = given.uArcMid;
let _e413 = given.uArcWide;
let _e415 = h[0u];
let _e423 = h[1u];
let _e426 = h[2u];
param_1 = vec3<f32>(fract((_e411 + (_e413 * sin((6.2831855f * (_e415 - 0.32f)))))), (_e423 * 0.9f), _e426);
let _e428 = gradeToRgb_f((&param_1));
let _e429 = (*c_2);
let _e431 = given.uPull;
(*c_2) = mix(_e429, _e428, vec3(_e431));
let _e434 = (*c_2);
let _e436 = (*c_2);
(*c_2) = mix(_e436, vec3(dot(_e434, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e400));
let _e440 = min(_e400, 0.5f);
let _e441 = (*c_2);
return ((_e441 * (1f - (0.2f * _e440))) + vec3((0.024f * _e440)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e397 = (*turn);
let _e398 = (_e397 * 6.2831855f);
let _e399 = cos(_e398);
let _e400 = (*c_3);
let _e402 = (*c_3);
let _e407 = (*c_3);
return (((_e400 * _e399) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e402) * sin(_e398))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e407)) * (1f - _e399)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e396 = (*c_4);
return dot(_e396, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6060_: f32;
var phi_6061_: vec3<f32>;
var phi_6062_: f32;
let _e400 = (*c_5);
let _e404 = given.uTouch[0u];
(*c_5) = (min(_e400, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e404)));
let _e408 = (*c_5);
let _e411 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e408, vec3((1f + (select(1.1f, 0.7f, (_e411 < 0f)) * _e411)))), vec3<f32>(0f, 0f, 0f));
let _e419 = (*c_5);
param_2 = _e419;
let _e420 = worldLight_f((&param_2));
let _e423 = given.uTouch[3u];
phi_6060_ = _e420;
if (_e423 > 0f) {
let _e425 = (*c_5);
(*c_5) = max((_e425 + vec3((_e423 * (1f - (2f * min(_e420, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e433 = (*c_5);
param_3 = _e433;
let _e434 = worldLight_f((&param_3));
phi_6060_ = _e434;
}
let _e436 = phi_6060_;
let _e438 = given.uToned;
if (_e438 > 0f) {
let _e440 = clamp(_e436, 0f, 1f);
if (_e440 < 0.5f) {
let _e444 = given.uTones[0i];
let _e447 = given.uTones[1i];
phi_6061_ = mix(_e444, _e447, vec3(smoothstep(0f, 0.5f, _e440)));
} else {
let _e453 = given.uTones[1i];
let _e456 = given.uTones[2i];
phi_6061_ = mix(_e453, _e456, vec3(smoothstep(0.5f, 1f, _e440)));
}
let _e461 = phi_6061_;
let _e462 = (*c_5);
(*c_5) = mix(_e462, _e461, vec3(_e438));
}
let _e465 = (*c_5);
param_4 = _e465;
let _e466 = worldLight_f((&param_4));
let _e468 = (*c_5);
let _e471 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e466), _e468, vec3((1f + (select(1.2f, 1f, (_e471 < 0f)) * _e471)))), vec3<f32>(0f, 0f, 0f));
let _e481 = given.uMist[3u];
if (_e481 > 0f) {
let _e484 = (*p_1)[1u];
let _e486 = clamp((0.5f + _e484), 0f, 1f);
let _e488 = given.uMistFrom;
if (_e488 < 0f) {
phi_6062_ = mix(1f, (1f - _e486), -(_e488));
} else {
phi_6062_ = mix(1f, _e486, _e488);
}
let _e495 = phi_6062_;
let _e496 = (*c_5);
let _e498 = given.uMist;
(*c_5) = mix(_e496, _e498.xyz, vec3(clamp((_e481 * mix(1f, (1.4f * _e495), abs(_e488))), 0f, 1f)));
}
let _e507 = (*c_5);
let _e509 = given.uEdge;
let _e510 = (*p_1);
return (_e507 * (1f - (_e509 * smoothstep(0.3f, 1.05f, length((_e510 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = (*light);
(*light) = max(_e396, vec3<f32>(0f, 0f, 0f));
let _e398 = (*light);
let _e399 = (*light);
let _e403 = (*light);
(*light) = ((_e398 * (vec3<f32>(1f, 1f, 1f) + (_e399 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e403));
let _e406 = (*light);
return pow(_e406, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn sfG_f(x: ptr<function, f32>) -> f32 {
let _e396 = (*x);
let _e398 = (*x);
return exp((-(_e396) * _e398));
}
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e398 = (*p_2);
param_5 = _e398;
let _e399 = hash21_f((&param_5));
let _e400 = (*p_2);
param_6 = ((_e400 + vec2(_e399)) + vec2<f32>(17.3f, 17.3f));
let _e404 = hash21_f((&param_6));
return vec2<f32>(_e399, _e404);
}
fn sfFall_f(a: ptr<function, f32>, b: ptr<function, f32>, x_1: ptr<function, f32>) -> f32 {
let _e398 = (*b);
let _e399 = (*a);
let _e400 = (*x_1);
return (1f - smoothstep(_e398, _e399, _e400));
}
fn sfInk_f(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e396 = (*c_6);
let _e397 = (*c_6);
return (((_e396 * _e397) * 1.2f) + vec3<f32>(0.03f, 0.03f, 0.03f));
}
fn sfRig_f(k: ptr<function, vec2<f32>>, blur: ptr<function, f32>) -> vec3<f32> {
var d: vec2<f32>;
var arc: vec4<f32>;
var param_7: vec3<f32>;
var param_8: vec3<f32>;
var param_9: vec3<f32>;
var param_10: vec3<f32>;
let _e403 = (*k);
let _e404 = length(_e403);
let _e406 = given.uTone;
let _e407 = mix(0.04f, 0.018f, _e406);
let _e409 = (*blur);
let _e411 = ((_e404 - 0.3f) / (_e407 + _e409));
let _e412 = (*k);
d = (_e412 / vec2(max(_e404, 0.001f)));
let _e417 = d[1u];
let _e420 = d[0u];
let _e422 = d[0u];
let _e423 = d[1u];
let _e425 = clamp(vec4<f32>(-(_e417), -(_e420), _e422, _e423), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
arc = (_e425 * (_e425 * _e425));
let _e430 = given.uKind[0i];
param_7 = _e430;
let _e431 = sfInk_f((&param_7));
let _e433 = arc[0u];
let _e436 = given.uDrone;
let _e440 = given.uKind[1i];
param_8 = _e440;
let _e441 = sfInk_f((&param_8));
let _e443 = arc[1u];
let _e446 = given.uPad;
let _e451 = given.uKind[2i];
param_9 = _e451;
let _e452 = sfInk_f((&param_9));
let _e454 = arc[2u];
let _e457 = given.uTexture;
let _e462 = given.uKind[3i];
param_10 = _e462;
let _e463 = sfInk_f((&param_10));
let _e465 = arc[3u];
let _e468 = given.uPhrase;
let _e470 = given.uKeys;
let _e475 = d[0u];
let _e478 = d[1u];
let _e492 = (*blur);
let _e496 = (*k);
let _e497 = (_e496 - vec2<f32>(-0.2f, 0.17f));
let _e499 = given.uHigh;
let _e503 = dot(_e497, _e497);
return (((((((vec3<f32>(0.85f, 0.89f, 0.94f) * (0.25f + (0.95f * clamp(((0.5f - (0.6f * _e475)) + (0.3f * _e478)), 0f, 1f)))) + ((((((_e431 * _e433) * _e436) + ((_e441 * _e443) * _e446)) + ((_e452 * _e454) * _e457)) + ((_e463 * _e465) * (_e468 + (0.5f * _e470)))) * 1.5f)) * exp((-(_e411) * _e411))) * _e407) / vec3((_e407 + _e492))) + ((vec3<f32>(1f, 0.97f, 0.9f) * (0.5f + (0.6f * _e499))) * exp((_e503 * -1100f)))) + (vec3<f32>(0.05f, 0.06f, 0.075f) * exp(((-(_e404) * _e404) * 500f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_340_: bool;
var phi_347_: bool;
var phi_354_: bool;
let _e397 = (*uv)[0u];
let _e398 = (_e397 < 0f);
phi_340_ = _e398;
if !(_e398) {
let _e400 = (*uv)[0u];
phi_340_ = (_e400 > 1f);
}
let _e403 = phi_340_;
phi_347_ = _e403;
if !(_e403) {
let _e406 = (*uv)[1u];
phi_347_ = (_e406 < 0f);
}
let _e409 = phi_347_;
phi_354_ = _e409;
if !(_e409) {
let _e412 = (*uv)[1u];
phi_354_ = (_e412 > 1f);
}
let _e415 = phi_354_;
if _e415 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e416 = (*uv);
let _e417 = textureSample(uMapT, uMapS, _e416);
return _e417;
}
fn sfLoose_f() -> f32 {
let _e396 = given.uCue;
return ((4f * _e396) * (1f - _e396));
}
fn sfDrive_f() -> f32 {
let _e396 = given.uLevel;
let _e402 = given.uDrone;
let _e406 = given.uKeys;
return clamp((((0.1f + (0.75f * sqrt(clamp(_e396, 0f, 1f)))) + (0.12f * _e402)) + (0.1f * _e406)), 0f, 1f);
}
fn sfBent_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e398 = given.uOwn[6i];
let _e401 = (*q_1);
let _e403 = (*q_1)[1u];
let _e406 = given.uTime;
let _e411 = (*q_1)[1u];
let _e414 = (*q_1)[0u];
let _e420 = (*q_1)[0u];
let _e425 = (*q_1)[0u];
let _e427 = (*q_1)[1u];
return (_e401 + (vec2<f32>((sin((((_e403 * 2.7f) + (_e406 * 0.03f)) + 1f)) + (0.5f * sin(((_e411 * 5.9f) + (_e414 * 2.3f))))), (sin(((_e420 * 3.1f) - (_e406 * 0.026f))) + (0.5f * sin((((_e425 * 5.1f) - (_e427 * 3.7f)) + 2f))))) * (-0.26f * min(_e398, 0f))));
}
fn sfDish_f(q_2: ptr<function, vec2<f32>>, g: ptr<function, vec2<f32>>, H: ptr<function, vec3<f32>>) {
var K: array<f32, 3>;
var q0_: vec2<f32>;
var param_11: vec2<f32>;
var d_1: vec2<f32>;
var o: vec2<f32>;
var phi_5944_: f32;
var phi_5946_: f32;
var phi_5945_: i32;
var phi_5954_: i32;
var phi_5956_: f32;
var local: f32;
var phi_5952_: f32;
var phi_5947_: f32;
var phi_5950_: f32;
var local_1: f32;
K = array<f32, 3>(24f, 31f, 40f);
let _e405 = given.uOwn[0i];
if (_e405 == 0f) {
phi_5944_ = 1f;
} else {
phi_5944_ = exp2((_e405 * select(1.3f, 0.8f, (_e405 > 0f))));
}
let _e412 = phi_5944_;
let _e413 = (*q_2);
let _e414 = length(_e413);
let _e415 = (*q_2);
q0_ = _e415;
sfHt = 0f;
let _e418 = given.uOwn[6i];
if (_e418 < 0f) {
let _e420 = (*q_2);
param_11 = _e420;
let _e421 = sfBent_f((&param_11));
(*q_2) = _e421;
}
(*g) = vec2<f32>(0f, 0f);
(*H) = vec3<f32>(0f, 0f, 0f);
phi_5946_ = 0f;
phi_5945_ = 0i;
loop {
let _e423 = phi_5946_;
let _e425 = phi_5945_;
local = _e423;
if (_e425 < 3i) {
let _e427 = f32(_e425);
let _e428 = sfGo;
let _e433 = sfGo;
let _e442 = (0.5f + (0.5f * sin((((_e428 + (_e427 * 2.0943952f)) + 1.5f) + (0.5f * sin(((_e433 * 0.37f) + (_e427 * 2f))))))));
let _e450 = given.uBands[((_e425 * 5i) + 1i)];
let _e453 = ((0.04f + ((_e442 * _e442) * _e442)) * (0.5f + (0.9f * _e450)));
let _e455 = K[_e425];
let _e456 = (_e455 * _e412);
local_1 = (_e423 + ((_e453 * _e453) * 6f));
phi_5954_ = 0i;
loop {
let _e462 = phi_5954_;
if (_e462 < 6i) {
let _e467 = (f32(_e462) + select(0f, 0.5f, (_e425 == 1i)));
let _e470 = ((_e467 * 0.5235988f) + 0.2f);
let _e473 = vec2<f32>(cos(_e470), sin(_e470));
d_1 = _e473;
if ((_e462 & 1i) == 0i) {
phi_5956_ = _e453;
} else {
phi_5956_ = -(_e453);
}
let _e478 = phi_5956_;
let _e479 = (*q_2);
let _e481 = (_e456 * dot(_e473, _e479));
let _e483 = (_e478 * cos(_e481));
let _e487 = (*g);
(*g) = (_e487 - (_e473 * (_e478 * sin(_e481))));
let _e489 = sfHt;
sfHt = (_e489 + _e483);
let _e493 = d_1[0u];
let _e494 = d_1[0u];
let _e497 = d_1[1u];
let _e498 = d_1[1u];
let _e500 = d_1[0u];
let _e501 = d_1[1u];
let _e505 = (*H);
(*H) = (_e505 - (vec3<f32>((_e493 * _e494), (_e497 * _e498), (_e500 * _e501)) * (_e483 * (_e456 * 0.027777778f))));
continue;
} else {
break;
}
continuing {
phi_5954_ = (_e462 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e638 = local_1;
phi_5946_ = _e638;
phi_5945_ = (_e425 + 1i);
}
}
let _e510 = local;
let _e517 = ((1f / sqrt(((_e510 * 0.35f) + 0.02f))) / (0.85f + (0.4f * _e414)));
let _e518 = sfHt;
sfHt = (_e518 * _e517);
let _e520 = (*q_2);
let _e523 = (_e520 / vec2(max(_e414, 0.001f)));
o = _e523;
let _e525 = (44f * (1f - _e414));
let _e529 = (0.8f * exp(((_e414 - 1f) * 7f)));
let _e532 = given.uOwn[1i];
phi_5952_ = _e529;
if (_e532 < 0f) {
phi_5952_ = (_e529 * (1f + _e532));
}
let _e537 = phi_5952_;
phi_5950_ = _e517;
if (_e418 > 0f) {
if (_e414 > 0.001f) {
let _e542 = q0_[1u];
let _e544 = q0_[0u];
phi_5947_ = atan2(_e542, _e544);
} else {
phi_5947_ = 0f;
}
let _e547 = phi_5947_;
let _e548 = sfGo;
let _e552 = (0.5f + (0.5f * sin((_e548 * 1.3f))));
let _e553 = smoothstep(0.08f, 0.5f, _e414);
let _e556 = (12f * _e547);
let _e560 = (1f - (((0.25f * _e552) * _e553) * (1f - cos(_e556))));
let _e561 = ((24f * _e412) * _e414);
let _e563 = o[1u];
let _e566 = o[0u];
let _e568 = (*g);
let _e577 = cos(_e561);
(*g) = mix(_e568, (((_e523 * (sin(_e561) * _e560)) + (vec2<f32>(-(_e563), _e566) * ((((((_e553 * 0.1f) * _e552) * 12f) * sin(_e556)) * _e577) / (_e561 + 1f)))) * -1.2f), vec2(_e418));
let _e586 = (*H);
let _e591 = o[0u];
let _e592 = o[0u];
let _e594 = o[1u];
let _e595 = o[1u];
let _e597 = o[0u];
let _e598 = o[1u];
(*H) = mix(_e586, (vec3<f32>((_e591 * _e592), (_e594 * _e595), (_e597 * _e598)) * (((_e412 * -0.8f) * _e577) * _e560)), vec3(_e418));
let _e604 = sfHt;
sfHt = mix(_e604, ((1.2f * _e577) * _e560), _e418);
phi_5950_ = mix(_e517, 1f, _e418);
}
let _e610 = phi_5950_;
let _e611 = (*g);
(*g) = ((_e611 * _e610) + (_e523 * (_e537 * sin(_e525))));
let _e617 = (*H);
let _e622 = o[0u];
let _e623 = o[0u];
let _e626 = o[1u];
let _e627 = o[1u];
let _e629 = o[0u];
let _e630 = o[1u];
(*H) = ((_e617 * _e610) - (vec3<f32>((_e622 * _e623), (_e626 * _e627), (_e629 * _e630)) * (_e537 * cos(_e525))));
return;
}
fn sfEye_f(p_3: ptr<function, vec2<f32>>, D: ptr<function, f32>, sn: ptr<function, f32>, cs: ptr<function, f32>) -> vec3<f32> {
let _e400 = (*p_3)[0u];
let _e402 = (*p_3)[1u];
let _e403 = (*sn);
let _e405 = sfF;
let _e406 = (*cs);
let _e409 = (*p_3)[1u];
let _e410 = (*cs);
let _e412 = sfF;
let _e413 = (*sn);
sfRd = vec3<f32>(_e400, ((_e402 * _e403) + (_e405 * _e406)), min(((_e409 * _e410) - (_e412 * _e413)), -0.08f));
let _e418 = (*D);
let _e420 = (*cs);
let _e422 = (*D);
let _e423 = (*sn);
return vec3<f32>(0f, (-(_e418) * _e420), (_e422 * _e423));
}
fn sfWater_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: vec2<f32>;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var rd: vec3<f32>;
var v: vec3<f32>;
var q_3: vec2<f32>;
var a_1: vec2<f32>;
var f: vec2<f32>;
var o_1: vec2<f32>;
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var H_1: vec3<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec3<f32>;
var pc: vec4<f32>;
var param_25: vec2<f32>;
var R: vec3<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var param_28: vec3<f32>;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var side: vec4<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var phi_5961_: f32;
var phi_6039_: f32;
var phi_5999_: vec2<f32>;
var phi_5963_: vec2<f32>;
var phi_5962_: i32;
var phi_6057_: f32;
var phi_6047_: vec2<f32>;
var phi_6041_: vec2<f32>;
var local_2: vec2<f32>;
var local_3: vec2<f32>;
var phi_6009_: vec2<f32>;
var phi_5997_: vec2<f32>;
var phi_5972_: vec2<f32>;
var phi_5967_: vec3<f32>;
var phi_6025_: vec3<f32>;
var phi_5973_: f32;
var phi_5977_: vec3<f32>;
var phi_5976_: i32;
var phi_6029_: f32;
var phi_6037_: vec3<f32>;
var phi_6035_: f32;
var local_4: vec3<f32>;
var phi_5978_: vec3<f32>;
var phi_5979_: vec3<f32>;
var phi_5988_: vec3<f32>;
var phi_5986_: f32;
var phi_6012_: vec3<f32>;
var phi_6017_: vec3<f32>;
var phi_6028_: vec3<f32>;
var local_5: f32;
var local_6: vec2<f32>;
var local_7: vec2<f32>;
var local_8: vec2<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
sfF = 1.65f;
let _e465 = given.uSpace;
let _e467 = (2.55f + (0.15f * _e465));
let _e468 = (*p_4);
param_12 = (_e468 - vec2<f32>(0.2f, -0.02f));
param_13 = _e467;
param_14 = 0.82f;
param_15 = 0.572f;
let _e470 = sfEye_f((&param_12), (&param_13), (&param_14), (&param_15));
ro = _e470;
let _e473 = given.uOwn[2i];
let _e474 = max(_e473, 0f);
let _e476 = max(-(_e473), 0f);
let _e479 = given.uOwn[4i];
let _e481 = max(-(_e479), 0f);
let _e482 = max(_e479, 0f);
let _e485 = given.uOwn[5i];
if (_e485 != 0f) {
let _e487 = abs(_e485);
let _e488 = (_e485 > 0f);
let _e490 = mix(0.9616f, select(0.34f, 1.5f, _e488), _e487);
let _e493 = (*p_4);
param_16 = (_e493 - mix(vec2<f32>(0.2f, -0.02f), vec2<f32>(0f, select(-0.1f, 0f, _e488)), vec2(_e487)));
param_17 = mix(_e467, select(1.9f, 3.45f, _e488), _e487);
param_18 = sin(_e490);
param_19 = cos(_e490);
let _e501 = sfEye_f((&param_16), (&param_17), (&param_18), (&param_19));
ro = _e501;
}
let _e502 = sfRd;
rd = _e502;
let _e503 = normalize(_e502);
v = _e503;
let _e505 = ro[2u];
let _e507 = rd[2u];
let _e509 = (_e505 / -(_e507));
let _e510 = ro;
let _e513 = (_e510 + (_e502 * _e509)).xy;
q_3 = _e513;
let _e517 = given.uRes[1u];
let _e518 = ((1.15f * _e509) / _e517);
let _e519 = length(_e513);
let _e522 = given.uOwn[3i];
let _e523 = max(_e522, 0f);
let _e526 = given.uOwn[1i];
phi_5961_ = _e519;
if (_e526 > 0f) {
let _e528 = (_e513 * _e513);
a_1 = (_e528 * _e528);
let _e531 = a_1[0u];
let _e533 = a_1[1u];
phi_5961_ = mix(_e519, (sqrt(sqrt(((_e531 + _e533) + 0.000000001f))) * 1.02f), _e526);
}
let _e541 = phi_5961_;
let _e542 = min(_e526, 0f);
let _e545 = (_e541 * (1f + (0.9f * _e542)));
let _e546 = (_e523 > 0f);
phi_6009_ = vec2<f32>(0f, 0f);
phi_5997_ = vec2<f32>(0f, 0f);
phi_5972_ = _e513;
if _e546 {
let _e548 = q_3[0u];
let _e550 = q_3[1u];
let _e553 = q_3[1u];
phi_6039_ = 1000000f;
phi_5999_ = vec2<f32>(0f, 0f);
phi_5963_ = _e513;
phi_5962_ = 0i;
loop {
let _e559 = phi_6039_;
let _e561 = phi_5999_;
let _e563 = phi_5963_;
let _e565 = phi_5962_;
local_2 = _e563;
local_3 = _e563;
local_8 = _e561;
if (_e565 < 4i) {
let _e573 = (floor((vec2<f32>((_e548 - (_e550 * 0.57735f)), (_e553 * 1.1547f)) * vec2<f32>(11.764706f, 11.764706f))) + vec2<f32>(f32((_e565 & 1i)), f32((_e565 >> u32(1i)))));
f = _e573;
let _e575 = f[0u];
let _e577 = f[1u];
let _e580 = f[1u];
let _e583 = (vec2<f32>((_e575 + (0.5f * _e577)), (_e580 * 0.866025f)) * 0.085f);
let _e584 = (_e513 - _e583);
let _e585 = dot(_e584, _e584);
phi_6057_ = _e559;
phi_6047_ = _e561;
phi_6041_ = _e563;
if (_e585 < _e559) {
phi_6057_ = _e585;
phi_6047_ = _e573;
phi_6041_ = _e583;
}
let _e588 = phi_6057_;
let _e590 = phi_6047_;
let _e592 = phi_6041_;
local_5 = _e588;
local_6 = _e590;
local_7 = _e592;
continue;
} else {
break;
}
continuing {
let _e1259 = local_5;
phi_6039_ = _e1259;
let _e1262 = local_6;
phi_5999_ = _e1262;
let _e1265 = local_7;
phi_5963_ = _e1265;
phi_5962_ = (_e565 + 1i);
}
}
let _e595 = local_2;
let _e600 = local_3;
phi_6009_ = ((_e513 - _e595) * vec2<f32>(11.764706f, 11.764706f));
let _e1275 = local_8;
phi_5997_ = _e1275;
phi_5972_ = mix(_e513, _e600, vec2(_e523));
}
let _e603 = phi_6009_;
let _e605 = phi_5997_;
let _e607 = phi_5972_;
let _e610 = (_e513 / vec2(max(_e545, 0.001f)));
o_1 = _e610;
let _e611 = (_e513 - vec2<f32>(-0.44000003f, 0.33f));
let _e613 = given.uCue;
let _e616 = dot(_e611, _e611);
let _e626 = (mix((0.1f + ((2f + (0.5f * _e613)) * exp((_e616 * -1.5f)))), 1.2f, (0.8f * _e482)) * (1f - (0.75f * _e481)));
let _e629 = max((_e545 - 1f), 0f);
let _e635 = (vec3<f32>(0.0009f, 0.001f, 0.0013f) * (1f + ((4f * _e626) * exp((_e629 * -4f)))));
let _e636 = (_e474 > 0f);
phi_5967_ = _e635;
if _e636 {
let _e639 = given.uKind[0i];
param_20 = _e639;
let _e640 = sfInk_f((&param_20));
phi_5967_ = mix(_e635, (((mix(vec3<f32>(0.62f, 0.6f, 0.57f), _e640, vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.35f + (0.3f * _e626))) * (0.5f + (0.5f * smoothstep(1f, 1.35f, (_e545 + ((0.12f * dot(_e513, vec2<f32>(-0.8f, 0.6f))) / max(_e519, 0.001f))))))) * (1f - (0.7f * _e481))), vec3(_e474));
}
let _e660 = phi_5967_;
let _e661 = (_e476 > 0f);
phi_6025_ = _e660;
if _e661 {
let _e664 = given.uKind[0i];
param_21 = _e664;
let _e665 = sfInk_f((&param_21));
phi_6025_ = (_e660 + (((_e665 * _e476) * 0.02f) * (0.3f + _e626)));
}
let _e672 = phi_6025_;
let _e673 = (1f + _e518);
phi_6028_ = _e672;
if (_e545 < _e673) {
param_22 = _e607;
sfDish_f((&param_22), (&param_23), (&param_24));
let _e675 = param_23;
let _e676 = param_24;
H_1 = _e676;
let _e677 = sfDrive_f();
let _e678 = sfLoose_f();
let _e681 = (_e677 * (1f - (0.85f * _e678)));
let _e683 = (0.019f + (0.095f * _e681));
let _e686 = given.uOwn[7i];
phi_5973_ = _e683;
if (_e686 != 0f) {
phi_5973_ = (_e683 * exp2((_e686 * select(1.6f, 0.8f, (_e686 > 0f)))));
}
let _e694 = phi_5973_;
let _e697 = (_e694 * (1f + (0.3f * _e474)));
let _e699 = given.uHits;
let _e702 = (_e545 - (1.1f * (1f - _e699)));
let _e706 = (-(_e702) * _e702);
let _e708 = exp((_e706 * 90f));
let _e712 = ((((_e610 * _e699) * 0.3f) * _e708) * cos((_e702 * 45f)));
let _e713 = _e503.xy;
let _e715 = v[2u];
param_25 = ((_e607 * vec2<f32>(0.49f, -0.49f)) + vec2<f32>(0.5f, 0.5f));
let _e721 = piece_f((&param_25));
pc = _e721;
let _e722 = v[2u];
let _e732 = H_1[0u];
let _e733 = H_1[0u];
let _e736 = H_1[1u];
let _e737 = H_1[1u];
let _e741 = H_1[2u];
let _e743 = H_1[2u];
phi_5977_ = vec3<f32>(0f, 0f, 0f);
phi_5976_ = 0i;
loop {
let _e753 = phi_5977_;
let _e755 = phi_5976_;
local_4 = _e753;
local_10 = _e753;
if (_e755 < 2i) {
let _e757 = (_e755 == 0i);
if _e757 {
phi_6029_ = _e697;
} else {
phi_6029_ = -(_e697);
}
let _e760 = phi_6029_;
let _e763 = -(((_e675 * _e760) + _e712));
let _e768 = reflect(_e503, normalize(vec3<f32>(_e763.x, _e763.y, 1f)));
R = _e768;
let _e769 = _e768.xy;
let _e771 = R[2u];
param_26 = ((_e769 / vec2(max(_e771, 0.2f))) - (_e713 / vec2(-(_e715))));
param_27 = ((_e518 * mix(1f, (2.4f / max(-(_e722), 0.06f)), max(-(_e485), 0f))) * (((72f * _e697) * sqrt((((_e732 * _e733) + (_e736 * _e737)) + ((2f * _e741) * _e743)))) + ((27f * _e699) * _e708)));
let _e776 = sfRig_f((&param_26), (&param_27));
let _e781 = (_e753 + ((_e776 * 0.5f) * (1f - (0.6f * _e481))));
phi_6037_ = _e781;
if (_e482 > 0f) {
let _e787 = R[1u];
phi_6037_ = (_e781 + ((mix(vec3<f32>(0.12f, 0.16f, 0.2f), vec3<f32>(0.75f, 0.72f, 0.66f), vec3(smoothstep(-0.5f, 0.7f, ((dot((_e769 - _e713), vec2<f32>(-0.8f, 0.6f)) * 2f) + (_e787 * 0.4f))))) * _e482) * 0.13f));
}
let _e797 = phi_6037_;
let _e799 = (select(-4.5f, 4.5f, _e757) * _e697);
let _e800 = H_1[0u];
let _e801 = H_1[1u];
let _e806 = H_1[0u];
let _e807 = H_1[1u];
let _e809 = H_1[2u];
let _e810 = H_1[2u];
if (_e485 < 0f) {
let _e820 = v[2u];
phi_6035_ = (0.2f + ((((_e485 * -60f) * _e697) * _e518) / max(-(_e820), 0.06f)));
} else {
phi_6035_ = 0.2f;
}
let _e826 = phi_6035_;
let _e828 = (1f / (abs(((1f + (_e799 * (_e800 + _e801))) + ((_e799 * _e799) * ((_e806 * _e807) - (_e809 * _e810))))) + _e826));
param_28 = _e721.xyz;
let _e830 = sfInk_f((&param_28));
let _e833 = given.uEnergy;
let _e843 = given.uMic;
local_9 = (_e797 + (((vec3<f32>(0.008f, 0.01f, 0.013f) + ((_e830 * 0.09f) * (0.4f + (0.7f * _e833)))) * max(((_e828 * _e828) - 0.75f), 0f)) * (0.5f + (0.5f * _e843))));
continue;
} else {
break;
}
continuing {
let _e1282 = local_9;
phi_5977_ = _e1282;
phi_5976_ = (_e755 + 1i);
}
}
let _e1290 = local_10;
phi_5978_ = _e1290;
if (_e481 > 0f) {
let _e854 = given.uKind[1i];
param_29 = _e854;
let _e855 = sfInk_f((&param_29));
let _e860 = sfHt;
let _e866 = local_4;
phi_5978_ = (_e866 + (((((_e721.xyz * 0.9f) + ((_e855 * 0.12f) * _e681)) * _e481) * smoothstep(0.1f, 1.1f, abs(_e860))) * 3f));
}
let _e869 = phi_5978_;
phi_5979_ = _e869;
if _e661 {
let _e872 = given.uKind[0i];
param_30 = _e872;
let _e877 = sfInk_f((&param_30));
phi_5979_ = mix(_e869, (((_e869 * mix(vec3<f32>(1f, 1f, 1f), ((_e872 * _e872) * 2.2f), vec3<f32>(0.85f, 0.85f, 0.85f))) + (_e877 * 0.03f)) + (_e721.xyz * 0.05f)), vec3(_e476));
}
let _e886 = phi_5979_;
let _e907 = ((_e886 * ((_e626 * 1.1f) * (1f + ((1.6f * _e699) * exp((_e706 * 9f)))))) * (1f - ((exp(((-(_e545) * _e545) * 40f)) * (1f + _e542)) * clamp((0.6f - (3f * dot(_e513, vec2<f32>(-0.8f, 0.6f)))), 0f, 1f))));
let _e910 = ((_e907 * _e907) / (_e907 + vec3<f32>(0.03f, 0.03f, 0.03f)));
phi_5988_ = _e910;
if _e636 {
let _e912 = ((_e675 * _e697) + _e712);
let _e920 = sfHt;
let _e927 = given.uKind[1i];
param_31 = _e927;
let _e928 = sfInk_f((&param_31));
let _e934 = ((mix(vec3<f32>(0.95f, 0.93f, 0.89f), _e928, vec3<f32>(0.25f, 0.25f, 0.25f)) * max(((0.62f + (((2.2f * dot(_e912, vec2<f32>(-0.8f, 0.6f))) / (0.35f + length(_e912))) * 0.35f)) + (((0.1f * _e920) * _e697) * 8f)), 0.05f)) * (0.45f + (0.45f * _e626)));
let _e937 = given.uKind[2i];
let _e940 = pc[3u];
let _e944 = pc[3u];
let _e948 = mix(_e937, (_e721.xyz / vec3(max(_e940, 0.2f))), vec3(clamp((_e944 * 2f), 0f, 1f)));
let _e953 = sfHt;
let _e960 = mix(_e934, (_e934 * (vec3<f32>(0.12f, 0.12f, 0.12f) + ((_e948 * 1.15f) * _e948))), vec3((smoothstep(-0.5f, 1.4f, -(_e953)) * (0.45f + (0.55f * _e681)))));
let _e963 = given.uKind[4i];
phi_5988_ = mix(_e910, (mix(_e960, (_e960 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e963 * 0.9f))), vec3(clamp(((_e699 * 1.2f) * exp((_e706 * 16f))), 0f, 1f))) + vec3((0.6f * pow(clamp((1f - (length((_e912 - vec2<f32>(-0.12f, 0.09f))) * 5f)), 0f, 1f), 3f)))), vec3(_e474));
}
let _e986 = phi_5988_;
phi_6012_ = _e986;
if (_e522 < 0f) {
let _e988 = sfHt;
let _e993 = given.uOwn[0i];
if (_e993 == 0f) {
phi_5986_ = 1f;
} else {
phi_5986_ = exp2((_e993 * select(1.3f, 0.8f, (_e993 > 0f))));
}
let _e1000 = phi_5986_;
let _e1005 = ((((_e518 * 70f) * _e1000) * (length(_e675) + 0.05f)) + 0.0001f);
param_32 = 1.7f;
param_33 = 0.4f;
param_34 = (abs((fract((_e988 * 2.2f)) - 0.5f)) / _e1005);
let _e1010 = sfFall_f((&param_32), (&param_33), (&param_34));
param_35 = 0.7f;
param_36 = 0.25f;
param_37 = _e1005;
let _e1011 = sfFall_f((&param_35), (&param_36), (&param_37));
let _e1018 = given.uKind[1i];
param_38 = _e1018;
let _e1019 = sfInk_f((&param_38));
param_39 = _e1018;
let _e1028 = sfInk_f((&param_39));
let _e1030 = vec3(_e474);
let _e1035 = given.uKind[0i];
param_40 = _e1035;
let _e1036 = sfInk_f((&param_40));
param_41 = _e1035;
let _e1042 = sfInk_f((&param_41));
phi_6012_ = mix(_e986, mix((mix((_e986 * 0.06f), (mix(vec3<f32>(0.9f, 0.87f, 0.8f), _e1036, vec3<f32>(0.2f, 0.2f, 0.2f)) * (0.5f + (0.3f * _e626))), _e1030) + ((_e1042 * _e476) * 0.06f)), mix((((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1019 * 0.5f)) + (_e721.xyz * 1.2f)) * (0.25f + (0.6f * _e626))), (_e1028 * 0.2f), _e1030), vec3(((_e1010 * _e1011) * (0.25f + (0.75f * _e681))))), vec3(-(_e522)));
}
let _e1052 = phi_6012_;
phi_6017_ = _e1052;
if _e546 {
let _e1053 = sfHt;
let _e1061 = (0.32f * clamp((0.15f + ((1.5f * abs(_e1053)) * (0.3f + (0.7f * _e681)))), 0f, 1f));
let _e1062 = (0.1f + _e1061);
param_42 = (_e605 + vec2<f32>(5f, 5f));
let _e1064 = hash22_f((&param_42));
let _e1069 = (_e603 - (((_e1064 - vec2<f32>(0.5f, 0.5f)) * 1.4f) * (0.38f - _e1061)));
let _e1070 = length(_e1069);
let _e1076 = sqrt(clamp((1f - ((_e1070 * _e1070) / (_e1062 * _e1062))), 0f, 1f));
let _e1078 = (_e1069 / vec2(_e1062));
let _e1081 = vec3<f32>(_e1078.x, _e1078.y, _e1076);
let _e1104 = given.uKind[0i];
param_43 = _e1104;
let _e1105 = sfInk_f((&param_43));
param_44 = (_e1062 * 1.5f);
param_45 = (_e1062 * 0.6f);
param_46 = length((_e1069 + vec2<f32>(-0.096f, 0.072000004f)));
let _e1114 = sfFall_f((&param_44), (&param_45), (&param_46));
let _e1120 = (_e518 * 11.764706f);
param_47 = (_e1062 + _e1120);
param_48 = (_e1062 - _e1120);
param_49 = _e1070;
let _e1123 = sfFall_f((&param_47), (&param_48), (&param_49));
phi_6017_ = mix(_e1052, mix(mix((_e1052 * 0.04f), ((mix(vec3<f32>(0.9f, 0.87f, 0.82f), _e1105, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.5f + (0.3f * _e626))) * (1f - (0.4f * _e1114))), vec3(_e474)), ((_e1052 * (0.4f + (0.8f * _e1076))) + ((vec3<f32>(0.25f, 0.25f, 0.25f) + _e1052) * ((pow(clamp(dot(_e1081, vec3<f32>(-0.5f, 0.4f, 0.77f)), 0f, 1f), 24f) * (0.3f + (0.5f * _e626))) + ((0.12f * (1f - _e1076)) * clamp(dot(_e1081.xy, vec2<f32>(0.7f, -0.6f)), 0f, 1f))))), vec3(_e1123)), vec3(_e523));
}
let _e1129 = phi_6017_;
let _e1132 = given.uKind[4i];
param_50 = _e1132;
let _e1133 = sfInk_f((&param_50));
param_51 = 1f;
param_52 = 0.75f;
param_53 = _e545;
let _e1144 = sfFall_f((&param_51), (&param_52), (&param_53));
param_54 = _e673;
param_55 = (1f - _e518);
param_56 = _e545;
let _e1148 = sfFall_f((&param_54), (&param_55), (&param_56));
phi_6028_ = mix(_e672, (_e1129 + ((((_e1133 + vec3<f32>(0.2f, 0.2f, 0.2f)) * _e699) * ((0.07f * exp((_e706 * 140f))) + (0.3f * exp((_e706 * 900f))))) * _e1144)), vec3(_e1148));
}
let _e1152 = phi_6028_;
let _e1154 = ((_e545 - 1.035f) * 28.571428f);
let _e1156 = clamp(dot(_e610, vec2<f32>(-0.8f, 0.6f)), 0f, 1f);
param_57 = ((_e1154 - 0.35f) * 2.6f);
let _e1163 = sfG_f((&param_57));
param_58 = ((_e1154 + 0.4f) * 7f);
let _e1170 = sfG_f((&param_58));
param_59 = ((_e1154 - 0.5f) * 6f);
let _e1177 = sfG_f((&param_59));
let _e1182 = o_1[1u];
let _e1185 = o_1[0u];
let _e1187 = o_1[0u];
let _e1188 = o_1[1u];
side = clamp(vec4<f32>(-(_e1182), -(_e1185), _e1187, _e1188), vec4<f32>(0f, 0f, 0f, 0f), vec4<f32>(1f, 1f, 1f, 1f));
let _e1193 = given.uKind[0i];
param_60 = _e1193;
let _e1194 = sfInk_f((&param_60));
let _e1196 = side[0u];
let _e1199 = given.uDrone;
let _e1204 = given.uKind[1i];
param_61 = _e1204;
let _e1205 = sfInk_f((&param_61));
let _e1207 = side[1u];
let _e1210 = given.uPad;
let _e1216 = given.uKind[2i];
param_62 = _e1216;
let _e1217 = sfInk_f((&param_62));
let _e1219 = side[2u];
let _e1222 = given.uTexture;
let _e1228 = given.uKind[3i];
param_63 = _e1228;
let _e1229 = sfInk_f((&param_63));
let _e1231 = side[3u];
let _e1234 = given.uPhrase;
let _e1236 = given.uKeys;
param_64 = ((_e1154 + 0.15f) * 3.2f);
let _e1244 = sfG_f((&param_64));
let _e1247 = (_e518 * 28.571428f);
param_65 = (1f + _e1247);
param_66 = (1f - _e1247);
param_67 = abs(_e1154);
let _e1251 = sfFall_f((&param_65), (&param_66), (&param_67));
param_68 = (mix(_e1152, ((vec3<f32>(0.9f, 0.6f, 0.26f) * (((0.006f + ((0.1f * pow(_e1156, 3f)) * _e1163)) + ((1.4f * pow(_e1156, 10f)) * _e1170)) + ((0.12f * pow(clamp(dot(_e610, vec2<f32>(0.75f, -0.66f)), 0f, 1f), 14f)) * _e1177))) + (((((((_e1194 * _e1196) * (_e1199 + _e613)) + ((_e1205 * _e1207) * (_e1210 + _e613))) + ((_e1217 * _e1219) * (_e1222 + _e613))) + ((_e1229 * _e1231) * ((_e1234 + _e1236) + _e613))) * 0.16f) * _e1244)), vec3(_e1251)) * 1.7f);
let _e1255 = screenOf_f((&param_68));
return _e1255;
}
fn sfSeg_f(q_4: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e397 = (*q_4);
let _e398 = (*b_1);
let _e399 = (*q_4);
let _e400 = (*b_1);
let _e402 = (*b_1);
let _e403 = (*b_1);
return length((_e397 - (_e398 * clamp((dot(_e399, _e400) / max(dot(_e402, _e403), 0.000001f)), 0f, 1f))));
}
fn sfHop_f(q_5: ptr<function, vec2<f32>>, px: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var phi_5841_: f32;
var phi_5840_: i32;
var local_11: f32;
var local_12: f32;
let _e405 = (*q_5);
phi_5841_ = 0f;
phi_5840_ = 0i;
loop {
let _e410 = phi_5841_;
let _e412 = phi_5840_;
local_11 = _e410;
if (_e412 < 4i) {
let _e420 = (floor(((_e405 * vec2<f32>(29.411762f, 29.411762f)) - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e412 & 1i)), f32((_e412 >> u32(1i)))));
param_69 = (_e420 + vec2<f32>(71f, 71f));
let _e422 = hash22_f((&param_69));
h_1 = _e422;
let _e427 = (((_e420 + vec2<f32>(0.5f, 0.5f)) + ((_e422 - vec2<f32>(0.5f, 0.5f)) * 0.6f)) * 0.034f);
let _e429 = h_1[1u];
param_70 = 0.5f;
param_71 = 0.12f;
param_72 = length(_e427);
let _e434 = sfFall_f((&param_70), (&param_71), (&param_72));
let _e437 = h_1[0u];
let _e439 = (((0.034f * (0.07f + (0.12f * _e429))) * _e434) * smoothstep(0.25f, 0.45f, _e437));
let _e440 = (*px);
let _e443 = (*px);
let _e446 = (*q_5);
param_73 = (_e439 + (_e440 * 0.6f));
param_74 = (_e439 - (_e443 * 0.6f));
param_75 = length((_e446 - _e427));
let _e449 = sfFall_f((&param_73), (&param_74), (&param_75));
let _e450 = (*px);
local_12 = max(_e410, (_e449 * min(1f, (_e439 / (_e450 * 0.6f)))));
continue;
} else {
break;
}
continuing {
let _e461 = local_12;
phi_5841_ = _e461;
phi_5840_ = (_e412 + 1i);
}
}
let _e458 = local_11;
return _e458;
}
fn sfSand_f(h_2: ptr<function, f32>) -> vec3<f32> {
let _e398 = given.uKind[1i];
let _e401 = given.uKind[3i];
let _e402 = (*h_2);
let _e405 = (*h_2);
return (mix(_e398, _e401, vec3(_e402)) * mix(_e398, _e401, vec3(_e405)));
}
fn noise_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_76: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
let _e401 = (*p_5);
let _e402 = floor(_e401);
let _e403 = (*p_5);
let _e404 = fract(_e403);
f_1 = ((_e404 * _e404) * (vec2<f32>(3f, 3f) - (_e404 * 2f)));
param_76 = _e402;
let _e409 = hash21_f((&param_76));
param_77 = (_e402 + vec2<f32>(1f, 0f));
let _e411 = hash21_f((&param_77));
let _e413 = f_1[0u];
param_78 = (_e402 + vec2<f32>(0f, 1f));
let _e416 = hash21_f((&param_78));
param_79 = (_e402 + vec2<f32>(1f, 1f));
let _e418 = hash21_f((&param_79));
let _e419 = f_1[0u];
let _e422 = f_1[1u];
return mix(mix(_e409, _e411, _e413), mix(_e416, _e418, _e419), _e422);
}
fn sfPlate_f(q_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var q0_1: vec2<f32>;
var param_80: vec2<f32>;
var C: array<vec2<f32>, 5>;
var S: array<vec2<f32>, 5>;
var u: vec3<f32>;
var o_2: vec2<f32>;
var phi_5816_: f32;
var phi_5817_: i32;
var phi_5819_: f32;
var phi_5818_: i32;
var phi_5828_: f32;
var local_13: f32;
var phi_5820_: f32;
var phi_5823_: f32;
var phi_5822_: vec3<f32>;
var phi_5821_: i32;
var phi_5824_: f32;
var local_14: vec3<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: vec3<f32>;
let _e406 = (*q_6);
q0_1 = _e406;
let _e409 = given.uOwn[0i];
if (_e409 == 0f) {
phi_5816_ = 1f;
} else {
phi_5816_ = exp2((0.9f * _e409));
}
let _e414 = phi_5816_;
let _e415 = (_e409 != 0f);
if _e415 {
let _e416 = (*q_6);
(*q_6) = (_e416 * _e414);
}
let _e420 = given.uOwn[6i];
if (_e420 < 0f) {
let _e422 = (*q_6);
param_80 = _e422;
let _e423 = sfBent_f((&param_80));
(*q_6) = _e423;
}
C[0i] = vec2<f32>(1f, 1f);
S[0i] = vec2<f32>(0f, 0f);
let _e426 = (*q_6);
C[1i] = cos((_e426 * 3.1415927f));
let _e430 = (*q_6);
S[1i] = sin((_e430 * 3.1415927f));
phi_5817_ = 2i;
loop {
let _e435 = phi_5817_;
if (_e435 < 5i) {
let _e437 = (_e435 - 1i);
let _e439 = C[_e437];
let _e440 = C[1i];
let _e443 = S[_e437];
let _e444 = S[1i];
C[_e435] = ((_e439 * _e440) - (_e443 * _e444));
let _e448 = S[_e437];
let _e449 = C[1i];
let _e451 = C[_e437];
let _e452 = S[1i];
S[_e435] = ((_e448 * _e449) + (_e451 * _e452));
continue;
} else {
break;
}
continuing {
phi_5817_ = (_e435 + 1i);
}
}
u = vec3<f32>(0f, 0f, 0f);
let _e457 = sfGo;
let _e461 = smoothstep(-0.45f, 0.45f, sin(((_e457 * 0.83f) + 0.4f)));
phi_5819_ = 0f;
phi_5818_ = 0i;
loop {
let _e463 = phi_5819_;
let _e465 = phi_5818_;
local_13 = _e463;
if (_e465 < 8i) {
let _e467 = f32(_e465);
let _e469 = f32((_e465 & 1i));
let _e470 = sfGo;
let _e479 = sfGo;
let _e488 = (0.5f + (0.5f * sin(((((_e470 * (1f + (0.27f * _e469))) + (_e467 * 0.7853982f)) + (_e469 * 1.2f)) + (0.5f * sin(((_e479 * 0.31f) + (_e467 * 1.9f))))))));
let _e489 = (_e488 * _e488);
let _e494 = given.uBands[(_e465 * 2i)];
let _e499 = table_0[_e465];
if (_e499 < 0f) {
phi_5828_ = _e461;
} else {
phi_5828_ = (1f - _e461);
}
let _e503 = phi_5828_;
let _e504 = (((_e489 * _e489) * (0.5f + (0.9f * _e494))) * _e503);
let _e507 = table_1[_e465][0u];
let _e510 = table_1[_e465][1u];
let _e512 = table_0[_e465];
let _e515 = C[_e507][0u];
let _e518 = C[_e510][1u];
let _e522 = C[_e510][0u];
let _e526 = C[_e507][1u];
let _e531 = u[0u];
u[0u] = (_e531 + (_e504 * ((_e515 * _e518) + ((_e512 * _e522) * _e526))));
let _e533 = (_e504 * 3.1415927f);
let _e534 = f32(_e507);
let _e537 = S[_e507][0u];
let _e539 = C[_e510][1u];
let _e541 = f32(_e510);
let _e545 = S[_e510][0u];
let _e547 = C[_e507][1u];
let _e552 = u[1u];
u[1u] = (_e552 - (_e533 * (((_e534 * _e537) * _e539) + (((_e512 * _e541) * _e545) * _e547))));
let _e554 = C[_e507][0u];
let _e558 = S[_e510][1u];
let _e561 = C[_e510][0u];
let _e565 = S[_e507][1u];
let _e570 = u[2u];
u[2u] = (_e570 - (_e533 * (((_e541 * _e554) * _e558) + (((_e512 * _e534) * _e561) * _e565))));
local_16 = (_e463 + (_e504 * _e504));
continue;
} else {
break;
}
continuing {
let _e686 = local_16;
phi_5819_ = _e686;
phi_5818_ = (_e465 + 1i);
}
}
let _e576 = local_13;
let _e579 = u;
u = (_e579 / vec3(sqrt((_e576 + 0.000001f))));
if _e415 {
let _e582 = u;
let _e584 = (_e582.yz * _e414);
u[1u] = _e584.x;
u[2u] = _e584.y;
}
if (_e420 > 0f) {
let _e590 = length(_e406);
if (_e590 > 0.0001f) {
let _e593 = q0_1[1u];
let _e595 = q0_1[0u];
phi_5820_ = atan2(_e593, _e595);
} else {
phi_5820_ = 0f;
}
let _e598 = phi_5820_;
let _e601 = (_e406 / vec2(max(_e590, 0.001f)));
o_2 = _e601;
let _e603 = o_2[1u];
let _e606 = o_2[0u];
phi_5823_ = 0f;
phi_5822_ = vec3<f32>(0f, 0f, 0f);
phi_5821_ = 0i;
loop {
let _e609 = phi_5823_;
let _e611 = phi_5822_;
let _e613 = phi_5821_;
local_14 = _e611;
local_15 = _e609;
if (_e613 < 4i) {
let _e615 = f32(_e613);
if (_e615 == 0f) {
phi_5824_ = 0f;
} else {
phi_5824_ = (2f + (2f * _e615));
}
let _e620 = phi_5824_;
let _e626 = (((9.5f + (2.6f * _e615)) - (4f * step(2.5f, _e615))) * _e414);
let _e627 = sfGo;
let _e633 = (0.5f + (0.5f * sin(((_e627 * 0.9f) + (_e615 * 1.571f)))));
let _e639 = given.uBands[(_e613 * 4i)];
let _e642 = ((0.06f + (_e633 * _e633)) * (0.5f + (0.9f * _e639)));
let _e643 = (_e620 * _e598);
let _e644 = cos(_e643);
let _e646 = ((_e626 * _e590) + _e615);
let _e648 = cos(_e646);
let _e660 = ((_e601 * ((-(_e626) * _e644) * sin(_e646))) - (vec2<f32>(-(_e603), _e606) * (((_e620 * sin(_e643)) * _e648) / (_e590 + 0.08f))));
local_17 = (_e609 + (_e642 * _e642));
local_18 = (_e611 + (vec3<f32>((_e644 * _e648), _e660.x, _e660.y) * _e642));
continue;
} else {
break;
}
continuing {
let _e693 = local_17;
phi_5823_ = _e693;
let _e696 = local_18;
phi_5822_ = _e696;
phi_5821_ = (_e613 + 1i);
}
}
let _e669 = u;
let _e671 = local_14;
let _e674 = local_15;
u = mix(_e669, ((_e671 * 1.3f) / vec3(sqrt((_e674 + 0.000001f)))), vec3(_e420));
}
let _e681 = u;
return _e681;
}
fn rot_f(a_2: ptr<function, f32>) -> mat2x2<f32> {
let _e396 = (*a_2);
let _e397 = cos(_e396);
let _e398 = (*a_2);
let _e399 = sin(_e398);
return mat2x2<f32>(vec2<f32>(_e397, -(_e399)), vec2<f32>(_e399, _e397));
}
fn sfGrains_f(q_7: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>, u_1: ptr<function, vec3<f32>>, sig: ptr<function, f32>, amount: ptr<function, f32>, loose: ptr<function, f32>, L: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, lit: ptr<function, vec3<f32>>, col: ptr<function, vec3<f32>>) {
var h_3: vec2<f32>;
var param_81: vec2<f32>;
var e: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var phi_5831_: i32;
var phi_5832_: f32;
var phi_5833_: f32;
var phi_5835_: vec3<f32>;
let _e417 = (*q_7);
let _e418 = (*cell);
let _e420 = (_e417 / vec2(_e418));
phi_5831_ = 0i;
loop {
let _e424 = phi_5831_;
if (_e424 < 4i) {
let _e432 = (floor((_e420 - vec2<f32>(0.5f, 0.5f))) + vec2<f32>(f32((_e424 & 1i)), f32((_e424 >> u32(1i)))));
let _e433 = (*seed);
param_81 = (_e432 + vec2(_e433));
let _e436 = hash22_f((&param_81));
h_3 = _e436;
let _e438 = h_3[0u];
let _e441 = h_3[1u];
let _e444 = fract(((_e438 * 17.31f) + (_e441 * 5.7f)));
let _e449 = (_e420 - ((_e432 + vec2<f32>(0.5f, 0.5f)) + ((_e436 - vec2<f32>(0.5f, 0.5f)) * 0.6f)));
let _e451 = (*u_1)[0u];
let _e452 = (*u_1);
let _e455 = (*cell);
let _e457 = (_e451 - (dot(_e452.yz, _e449) * _e455));
let _e460 = (*sig);
let _e461 = (*sig);
let _e465 = (*loose);
let _e466 = (*amount);
let _e471 = smoothstep(_e444, (_e444 + 0.22f), ((_e465 + (_e466 * exp(((-(_e457) * _e457) / (_e460 * _e461))))) * 1.22f));
if (_e471 <= 0.01f) {
continue;
}
let _e473 = h_3[1u];
let _e476 = ((0.22f + (0.2f * _e473)) * _e471);
let _e477 = (*px_1);
let _e478 = (*cell);
let _e479 = (_e477 / _e478);
let _e480 = h_3[0u];
param_82 = (_e480 * 6f);
let _e482 = rot_f((&param_82));
e = (_e449 * _e482);
let _e484 = h_3[1u];
let _e488 = e[0u];
e[0u] = (_e488 * (0.72f + (0.28f * _e484)));
let _e490 = e;
let _e492 = (_e479 * 0.6f);
param_83 = (_e476 + _e492);
param_84 = (_e476 - _e492);
param_85 = length(_e490);
let _e495 = sfFall_f((&param_83), (&param_84), (&param_85));
let _e499 = (*L);
let _e501 = (_e449 + (_e499 * _e476));
let _e505 = (*L);
let _e509 = (*L)[1u];
let _e512 = (*L)[0u];
param_86 = ((_e476 * 1.5f) + _e479);
param_87 = (_e476 * 0.4f);
param_88 = length(vec2<f32>((dot(_e501, _e505) * 0.6f), dot(_e501, vec2<f32>(-(_e509), _e512))));
let _e517 = sfFall_f((&param_86), (&param_87), (&param_88));
let _e521 = (*col);
(*col) = (_e521 * (1f - (0.6f * (_e517 * _e471))));
let _e523 = (*L);
let _e529 = clamp((0.45f + ((0.6f * dot(_e449, _e523)) / max(_e476, 0.02f))), 0f, 1f);
if (_e444 < 0.7f) {
let _e531 = h_3[1u];
phi_5832_ = _e531;
} else {
phi_5832_ = 1f;
}
let _e533 = phi_5832_;
let _e536 = h_3[0u];
if (_e536 < 0.06f) {
phi_5833_ = 0.3f;
} else {
let _e538 = h_3[0u];
phi_5833_ = (0.75f + (0.35f * _e538));
}
let _e542 = phi_5833_;
let _e543 = (mix(vec3<f32>(0.82f, 0.7f, 0.5f), vec3<f32>(0.95f, 0.9f, 0.8f), vec3(_e533)) * _e542);
let _e546 = given.uOwn[2i];
phi_5835_ = _e543;
if (_e546 != 0f) {
param_89 = _e444;
let _e548 = sfSand_f((&param_89));
let _e549 = h_3[1u];
phi_5835_ = mix(_e543, ((_e548 * (0.7f + (0.5f * _e549))) * select(2f, 0.75f, (_e546 > 0f))), vec3((0.9f * abs(_e546))));
}
let _e561 = phi_5835_;
let _e562 = (*col);
let _e563 = (*lit);
(*col) = mix(_e562, ((_e561 * _e563) * (0.22f + ((1.5f * _e529) * _e529))), vec3((_e495 * min(1f, (_e476 / _e492)))));
continue;
} else {
break;
}
continuing {
phi_5831_ = (_e424 + 1i);
}
}
return;
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_90: vec2<f32>;
var param_91: f32;
var phi_5815_: f32;
var phi_5814_: f32;
var phi_5813_: i32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
phi_5815_ = 0.5f;
phi_5814_ = 0f;
phi_5813_ = 0i;
loop {
let _e399 = phi_5815_;
let _e401 = phi_5814_;
let _e403 = phi_5813_;
local_19 = _e401;
if (_e403 < 5i) {
let _e405 = (*p_6);
param_90 = _e405;
let _e406 = noise_f((&param_90));
param_91 = 0.5f;
let _e409 = rot_f((&param_91));
let _e410 = (*p_6);
(*p_6) = (((_e409 * _e410) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_20 = (_e399 * 0.5f);
local_21 = (_e401 + (_e399 * _e406));
continue;
} else {
break;
}
continuing {
let _e420 = local_20;
phi_5815_ = _e420;
let _e423 = local_21;
phi_5814_ = _e423;
phi_5813_ = (_e403 + 1i);
}
}
let _e417 = local_19;
return _e417;
}
fn sfBox_f(q_8: ptr<function, vec2<f32>>, h_4: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
var d_2: vec2<f32>;
let _e399 = (*q_8);
let _e401 = (*h_4);
let _e404 = (*r_1);
let _e406 = ((abs(_e399) - vec2(_e401)) + vec2(_e404));
d_2 = _e406;
let _e410 = d_2[0u];
let _e412 = d_2[1u];
let _e416 = (*r_1);
return ((length(max(_e406, vec2<f32>(0f, 0f))) + min(max(_e410, _e412), 0f)) - _e416);
}
fn sfSide_f(q_9: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
let _e402 = given.uOwn[1i];
if (_e402 > 0f) {
let _e404 = (*r_2);
(*r_2) = mix(_e404, 1f, _e402);
}
let _e409 = (*q_9);
param_92 = _e409;
param_93 = (1f - (14f * min(_e402, 0f)));
let _e410 = (*r_2);
param_94 = _e410;
let _e411 = sfBox_f((&param_92), (&param_93), (&param_94));
return _e411;
}
fn sfBrass_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_1: vec3<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var rd_1: vec3<f32>;
var param_103: f32;
var param_104: f32;
var q_10: vec2<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: vec3<f32>;
var near: vec4<f32>;
var param_110: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var param_116: vec2<f32>;
var param_117: vec3<f32>;
var param_118: vec2<f32>;
var param_119: f32;
var param_120: vec2<f32>;
var param_121: f32;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec2<f32>;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var ql: vec2<f32>;
var u_2: vec3<f32>;
var param_136: vec2<f32>;
var pc_1: vec3<f32>;
var param_137: vec2<f32>;
var param_138: vec3<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var R_1: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: vec3<f32>;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: vec3<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec2<f32>;
var param_169: f32;
var param_170: f32;
var param_171: vec3<f32>;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: vec3<f32>;
var param_179: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: vec3<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: f32;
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
var param_203: vec2<f32>;
var param_204: f32;
var param_205: vec3<f32>;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: f32;
var param_217: f32;
var param_218: f32;
var cap: vec2<f32>;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: f32;
var param_225: vec3<f32>;
var param_226: vec3<f32>;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: vec3<f32>;
var phi_5842_: f32;
var phi_5844_: mat2x2<f32>;
var phi_5845_: f32;
var phi_5847_: vec3<f32>;
var phi_5850_: vec3<f32>;
var phi_5851_: vec3<f32>;
var phi_5938_: vec3<f32>;
var phi_5862_: vec3<f32>;
var phi_5875_: vec3<f32>;
var phi_5866_: f32;
var phi_5865_: f32;
var phi_5864_: f32;
var phi_5885_: vec3<f32>;
var phi_5879_: vec3<f32>;
var phi_5876_: vec3<f32>;
var phi_5877_: vec3<f32>;
var phi_5882_: vec3<f32>;
var phi_5903_: vec3<f32>;
var phi_5897_: vec3<f32>;
var phi_5904_: vec3<f32>;
var phi_5920_: vec3<f32>;
var phi_5917_: vec2<f32>;
var phi_5924_: vec2<f32>;
var phi_5928_: vec3<f32>;
var phi_5936_: vec3<f32>;
var phi_5937_: vec3<f32>;
sfF = 1.65f;
let _e548 = given.uSpace;
let _e550 = (3.1f + (0.2f * _e548));
let _e553 = given.uOwn[5i];
let _e554 = max(_e553, 0f);
let _e559 = given.uOwn[2i];
let _e560 = max(_e559, 0f);
let _e562 = max(-(_e559), 0f);
let _e565 = given.uOwn[4i];
let _e567 = max(-(_e565), 0f);
let _e570 = given.uOwn[3i];
if (_e570 > 0f) {
phi_5842_ = exp2((1.7f * _e570));
} else {
phi_5842_ = 1f;
}
let _e575 = phi_5842_;
let _e578 = given.uOwn[1i];
let _e579 = min(_e578, 0f);
let _e580 = (1f + _e579);
let _e581 = (*p_7);
param_95 = (_e581 - vec2<f32>(0.03f, 0.03f));
param_96 = _e550;
param_97 = 0.8f;
param_98 = 0.6f;
let _e583 = sfEye_f((&param_95), (&param_96), (&param_97), (&param_98));
ro_1 = _e583;
if (_e553 != 0f) {
let _e585 = (_e553 > 0f);
let _e587 = abs(_e553);
let _e588 = mix(0.9273f, select(0.36f, 1.5f, _e585), _e587);
let _e591 = (*p_7);
param_99 = (_e591 - mix(vec2<f32>(0.03f, 0.03f), vec2<f32>(0f, (-0.08f * max(-(_e553), 0f))), vec2(_e587)));
param_100 = mix(_e550, select(2.1f, 3.75f, _e585), _e587);
param_101 = sin(_e588);
param_102 = cos(_e588);
let _e599 = sfEye_f((&param_99), (&param_100), (&param_101), (&param_102));
ro_1 = _e599;
}
let _e600 = sfRd;
rd_1 = _e600;
param_103 = 0.5f;
let _e601 = rot_f((&param_103));
phi_5844_ = _e601;
if (_e554 > 0f) {
param_104 = (0.5f * (1f - _e554));
let _e605 = rot_f((&param_104));
phi_5844_ = _e605;
}
let _e607 = phi_5844_;
let _e609 = ro_1[2u];
let _e611 = rd_1[2u];
let _e613 = (_e609 / -(_e611));
let _e614 = ro_1;
let _e618 = (_e607 * (_e614 + (_e600 * _e613)).xy);
q_10 = _e618;
let _e620 = rd_1[2u];
let _e624 = (_e607 * (_e600.xy / vec2(-(_e620))));
let _e628 = given.uRes[1u];
let _e629 = ((1.15f * _e613) / _e628);
let _e631 = given.uTime;
param_105 = (0.12f * sin((_e631 * 0.021f)));
let _e635 = rot_f((&param_105));
let _e637 = ((_e607 * _e635) * vec2<f32>(-0.86f, 0.5f));
let _e638 = sfDrive_f();
let _e639 = sfLoose_f();
let _e642 = (_e638 * (1f - (0.7f * _e639)));
let _e645 = given.uKind[0i];
param_106 = _e645;
let _e646 = sfInk_f((&param_106));
let _e648 = given.uDrone;
let _e650 = given.uCue;
let _e651 = (0.6f * _e650);
let _e653 = (_e646 * (_e648 + _e651));
let _e656 = given.uKind[1i];
param_107 = _e656;
let _e657 = sfInk_f((&param_107));
let _e659 = given.uPad;
let _e661 = (_e657 * (_e659 + _e651));
let _e664 = given.uKind[2i];
param_108 = _e664;
let _e665 = sfInk_f((&param_108));
let _e667 = given.uTexture;
let _e669 = (_e665 * (_e667 + _e651));
let _e672 = given.uKind[3i];
param_109 = _e672;
let _e673 = sfInk_f((&param_109));
let _e675 = given.uPhrase;
let _e677 = given.uKeys;
let _e681 = (_e673 * ((_e675 + (0.4f * _e677)) + _e651));
let _e683 = q_10[1u];
let _e686 = q_10[0u];
let _e688 = q_10[0u];
let _e690 = q_10[1u];
near = exp((max(vec4<f32>((1f + _e683), (1f + _e686), (1f - _e688), (1f - _e690)), vec4<f32>(0f, 0f, 0f, 0f)) * -3.2f));
let _e697 = near[0u];
let _e700 = near[1u];
let _e704 = near[2u];
let _e708 = near[3u];
let _e710 = ((((_e653 * _e697) + (_e661 * _e700)) + (_e669 * _e704)) + (_e681 * _e708));
param_110 = _e618;
param_111 = 0.03f;
let _e711 = sfSide_f((&param_110), (&param_111));
let _e713 = (_e618 - (_e637 * 0.85f));
let _e716 = dot(_e713, _e713);
let _e719 = given.uTone;
let _e724 = (((1.75f + (0.5f * _e650)) * exp((-(_e716) * mix(0.35f, 0.75f, _e719)))) + 0.12f);
phi_5845_ = _e724;
if (_e565 > 0f) {
phi_5845_ = mix(_e724, (1f + (0.25f * exp((_e716 * -0.4f)))), _e565);
}
let _e732 = phi_5845_;
let _e735 = (_e732 * (1f - (0.88f * _e567)));
let _e736 = vec3(_e560);
let _e737 = mix(vec3<f32>(1f, 0.86f, 0.68f), vec3<f32>(1f, 1f, 1f), _e736);
let _e738 = -(_e629);
let _e739 = (_e711 > _e738);
phi_5938_ = vec3<f32>();
if _e739 {
let _e741 = (_e618 + (_e624 * 0.5f));
let _e743 = (_e741 - (_e637 * 1.7f));
param_112 = (_e741 + (_e637 * 0.75f));
param_113 = 0.1f;
let _e746 = sfSide_f((&param_112), (&param_113));
let _e747 = smoothstep(-0.15f, 0.22f, _e746);
let _e748 = dot(_e743, _e743);
let _e752 = (exp((_e748 * -0.28f)) * _e747);
param_114 = (_e741 * 3f);
let _e754 = fbm_f((&param_114));
let _e760 = ((vec3<f32>(0.005f, 0.0043f, 0.004f) * (0.7f + (0.6f * _e754))) * (0.12f + (2.6f * _e752)));
phi_5847_ = _e760;
if (_e560 > 0f) {
param_115 = _e645;
let _e762 = sfInk_f((&param_115));
param_116 = (_e741 * 5f);
let _e771 = fbm_f((&param_116));
phi_5847_ = mix(_e760, ((((mix(vec3<f32>(0.75f, 0.72f, 0.67f), _e762, vec3<f32>(0.3f, 0.3f, 0.3f)) * (0.28f + (0.5f * _e752))) * (0.5f + (0.5f * _e747))) * (0.94f + (0.1f * _e771))) * (1f - (0.8f * _e567))), _e736);
}
let _e780 = phi_5847_;
phi_5850_ = _e780;
if (_e562 > 0f) {
param_117 = _e645;
let _e782 = sfInk_f((&param_117));
phi_5850_ = (_e780 + ((((_e782 * _e562) * 0.035f) * (0.15f + _e752)) * (1f - (0.6f * _e567))));
}
let _e792 = phi_5850_;
param_118 = _e741;
param_119 = 0.1f;
let _e794 = sfSide_f((&param_118), (&param_119));
let _e795 = max(_e794, 0f);
param_120 = _e741;
param_121 = (0.016f * _e575);
param_122 = 41f;
param_123 = vec3<f32>(0f, 0f, 0f);
param_124 = 1f;
param_125 = 0f;
param_126 = (0.11f * exp((_e795 * -4f)));
param_127 = _e637;
param_128 = _e629;
param_129 = (_e737 * (0.04f + (1.1f * _e752)));
param_130 = _e792;
sfGrains_f((&param_120), (&param_121), (&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127), (&param_128), (&param_129), (&param_130));
let _e803 = param_130;
param_131 = (_e618 + (_e624 * 0.045f));
param_132 = 0.03f;
let _e806 = sfSide_f((&param_131), (&param_132));
param_133 = _e629;
param_134 = _e738;
param_135 = _e806;
let _e807 = sfFall_f((&param_133), (&param_134), (&param_135));
ql = (_e618 + (_e624 * 0.02f));
let _e811 = ql[0u];
let _e814 = ql[1u];
if (abs(_e811) > abs(_e814)) {
let _e817 = ql[0u];
phi_5851_ = select(_e661, _e669, vec3((_e817 > 0f)));
} else {
let _e821 = ql[1u];
phi_5851_ = select(_e653, _e681, vec3((_e821 > 0f)));
}
let _e826 = phi_5851_;
phi_5938_ = mix(_e803, ((vec3<f32>(0.05f, 0.032f, 0.012f) * (0.4f + _e735)) + (_e826 * 0.22f)), vec3(_e807));
}
let _e834 = phi_5938_;
phi_5937_ = _e834;
if (_e711 < _e629) {
param_136 = _e618;
let _e836 = sfPlate_f((&param_136));
u_2 = _e836;
let _e837 = q_10[0u];
let _e838 = q_10[1u];
param_137 = ((vec2<f32>(_e837, -(_e838)) * 0.49f) + vec2<f32>(0.5f, 0.5f));
let _e843 = piece_f((&param_137));
param_138 = _e843.xyz;
let _e845 = sfInk_f((&param_138));
pc_1 = _e845;
let _e846 = length(_e618);
let _e848 = u_2[0u];
let _e849 = u_2[0u];
let _e851 = u_2[0u];
let _e853 = u_2[0u];
let _e858 = (((_e848 * _e849) / (1f + ((0.6f * _e851) * _e853))) * smoothstep(0.1f, 0.4f, _e846));
let _e859 = q_10[0u];
let _e861 = q_10[1u];
param_139 = vec2<f32>((_e859 * 4f), (_e861 * 160f));
let _e864 = noise_f((&param_139));
let _e865 = q_10[0u];
let _e868 = q_10[1u];
param_140 = vec2<f32>(((_e865 * 9f) + 3f), (_e868 * 390f));
let _e871 = noise_f((&param_140));
let _e873 = ((_e864 + _e871) - 1f);
let _e874 = rd_1[2u];
R_1 = ((_e607 * normalize(vec3<f32>(_e600.x, _e600.y, -(_e874))).xy) + vec2<f32>(0.5f, -0.36f));
let _e884 = R_1[0u];
let _e886 = R_1[0u];
let _e890 = R_1[1u];
let _e891 = R_1[1u];
let _e895 = exp((((-(_e884) * _e886) * 9f) - ((_e890 * _e891) * 22f)));
param_141 = ((_e618 * 2.3f) + vec2<f32>(9f, 9f));
let _e898 = fbm_f((&param_141));
let _e907 = (1f + (0.3f * _e873));
let _e909 = R_1[0u];
let _e911 = R_1[1u];
param_142 = 0.35f;
param_143 = 0f;
param_144 = abs((((_e909 * 0.6f) + _e911) - 0.02f));
let _e915 = sfFall_f((&param_142), (&param_143), (&param_144));
param_145 = 0.8f;
param_146 = -0.2f;
let _e917 = R_1[0u];
param_147 = _e917;
let _e918 = sfFall_f((&param_145), (&param_146), (&param_147));
let _e932 = given.uHits;
let _e933 = (1f - _e932);
let _e935 = (_e846 - (1.25f * _e933));
let _e937 = given.uEnergy;
let _e942 = given.uMic;
let _e944 = given.uLevel;
let _e953 = given.uKind[4i];
param_148 = _e953;
let _e954 = sfInk_f((&param_148));
let _e958 = (-(_e935) * _e935);
let _e974 = (((((((vec3<f32>(0.4f, 0.25f, 0.085f) * ((0.005f + ((0.016f * _e735) * _e735)) + ((0.8f * _e895) * _e898))) * _e907) + (((((vec3<f32>(0.42f, 0.28f, 0.11f) * _e915) * _e918) * 0.17f) * (0.7f + (0.5f * _e898))) * _e907)) + ((vec3<f32>(0.5f, 0.36f, 0.2f) * _e710) * (0.07f + (0.04f * _e873)))) + (((_e845 * (0.02f + (0.055f * _e937))) + (vec3<f32>(0.04f, 0.028f, 0.0128f) * (_e942 + (_e944 * 0.2f)))) * _e858)) + ((((_e954 + vec3<f32>(0.15f, 0.15f, 0.15f)) * _e932) * exp((_e958 * 30f))) * (0.1f + (0.12f * _e858)))) + (((vec3<f32>(0.088f, 0.0594f, 0.0264f) * max(_e565, 0f)) * (0.8f + (0.4f * _e898))) * (1f + (0.2f * _e873))));
phi_5862_ = _e974;
if (_e560 > 0f) {
let _e998 = pc_1[0u];
let _e1000 = pc_1[1u];
let _e1003 = pc_1[2u];
phi_5862_ = mix(_e974, ((((mix(vec3<f32>(0.95f, 0.92f, 0.86f), (vec3<f32>(0.2f, 0.2f, 0.2f) + (_e645 * 0.8f)), vec3<f32>(0.25f, 0.25f, 0.25f)) * (0.3f + (0.5f * _e735))) * ((0.96f + (0.05f * _e873)) + (0.04f * _e898))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e953 * 0.75f)), vec3((_e932 * exp((_e958 * 7f)))))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(1f, 1f, 1f) - mix(_e645, _e845, vec3(clamp(((_e998 + _e1000) + _e1003), 0f, 1f)))) * (0.35f * min(_e858, 1f))))), _e736);
}
let _e1014 = phi_5862_;
phi_5875_ = _e1014;
if (_e562 > 0f) {
phi_5875_ = mix(_e1014, ((((_e645 * _e645) * ((0.05f + (0.2f * _e735)) + (0.3f * _e895))) * (0.9f + (0.2f * _e898))) + ((_e845 * (0.04f + (0.1f * _e937))) * _e858)), vec3(_e562));
}
let _e1033 = phi_5875_;
let _e1036 = _e836.yz;
let _e1037 = length(_e1036);
let _e1041 = (mix(0.8f, 0.14f, pow(_e642, 0.6f)) * (0.4f + (0.6f * smoothstep(0f, 7f, _e1037))));
let _e1042 = mix(0.34f, 1.02f, _e642);
let _e1047 = ((0.17f * (1f - (0.85f * _e642))) + (0.02f * _e667));
let _e1050 = given.uOwn[7i];
phi_5866_ = _e1041;
phi_5865_ = _e1047;
phi_5864_ = _e1042;
if (_e1050 != 0f) {
phi_5866_ = (_e1041 * exp2((_e1050 * select(0.9f, 1.1f, (_e1050 > 0f)))));
phi_5865_ = max((_e1047 + (0.07f * _e1050)), 0f);
phi_5864_ = (_e1042 * (1f + (0.25f * min(_e1050, 0f))));
}
let _e1065 = phi_5866_;
let _e1067 = phi_5865_;
let _e1069 = phi_5864_;
param_149 = 0f;
param_150 = -0.03f;
param_151 = _e711;
let _e1078 = sfFall_f((&param_149), (&param_150), (&param_151));
let _e1079 = (smoothstep(((0.12f * _e580) - (_e579 * -0.1f)), ((0.2f * _e580) - (_e579 * -0.02f)), _e846) * _e1078);
let _e1080 = (_e1069 * _e1079);
let _e1081 = (_e1067 * _e1079);
let _e1082 = u_2[0u];
let _e1084 = u_2[0u];
let _e1086 = (_e1065 * _e1065);
let _e1089 = (exp(((-(_e1082) * _e1084) / _e1086)) * _e1080);
let _e1090 = u_2[0u];
let _e1091 = dot(_e1036, _e637);
let _e1093 = (_e1090 + (_e1091 * 0.035f));
let _e1099 = u_2[0u];
param_152 = _e953;
let _e1112 = sfInk_f((&param_152));
let _e1121 = ((((_e737 * _e735) * (0.25f + (1.7f * clamp((0.62f + ((((0.04f * _e1099) * _e1091) / _e1086) * _e1089)), 0f, 1f)))) + (_e710 * 0.9f)) + ((((_e1112 + vec3<f32>(0.3f, 0.3f, 0.3f)) * _e932) * 1.2f) * exp(((-(_e846) * _e846) * 9f))));
let _e1122 = (_e567 > 0f);
phi_5885_ = _e1121;
phi_5879_ = vec3<f32>(0f, 0f, 0f);
phi_5876_ = _e1033;
if _e1122 {
let _e1123 = q_10[0u];
let _e1125 = q_10[1u];
param_153 = (0.5f + (0.5f * sin(((_e1123 * 2f) + (_e1125 * 1.3f)))));
let _e1131 = sfSand_f((&param_153));
let _e1137 = mix(_e1131, (_e845 * 1.6f), vec3(clamp((2f * dot(_e845, vec3<f32>(0.4f, 0.4f, 0.4f))), 0f, 1f)));
let _e1145 = u_2[0u];
let _e1148 = (_e1145 / ((_e1065 * 2.5f) + 0.12f));
phi_5885_ = (_e1121 + (((vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1137 * 1.5f)) + vec3((0.5f * _e642))) * _e567));
phi_5879_ = _e1137;
phi_5876_ = ((_e1033 * (1f - (0.7f * _e567))) + ((((_e1137 * _e567) * (0.06f + (0.35f * _e642))) * exp(((_e1148 * -1.6f) * (_e1148 * 1.6f)))) * _e1079));
}
let _e1164 = phi_5885_;
let _e1166 = phi_5879_;
let _e1168 = phi_5876_;
phi_5877_ = vec3<f32>(0.8f, 0.68f, 0.5f);
if (_e559 != 0f) {
param_154 = 0.4f;
let _e1179 = sfSand_f((&param_154));
phi_5877_ = mix(vec3<f32>(0.8f, 0.68f, 0.5f), (_e1179 * select(1.7f, 0.7f, (_e559 > 0f))), vec3(abs(_e559)));
}
let _e1187 = phi_5877_;
phi_5882_ = _e1187;
if _e1122 {
phi_5882_ = mix(_e1187, (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1166), vec3((0.7f * _e567)));
}
let _e1193 = phi_5882_;
let _e1194 = (_e1193 * _e1164);
let _e1195 = (_e1194 * 0.6f);
let _e1198 = mix((_e1168 * (1f - (((0.8f * (1f - (0.45f * _e560))) * (1f - _e567)) * smoothstep(0.3f, 0.9f, (exp(((-(_e1093) * _e1093) / _e1086)) * _e1080))))), _e1195, vec3(smoothstep(0.5f, 0.95f, _e1089)));
param_155 = 0.6f;
let _e1199 = rot_f((&param_155));
param_156 = 1.9f;
let _e1200 = rot_f((&param_156));
phi_5903_ = _e1198;
if (_e570 > -0.99f) {
param_157 = _e618;
param_158 = (0.0105f * _e575);
param_159 = 3f;
param_160 = _e836;
param_161 = _e1065;
param_162 = _e1080;
param_163 = _e1081;
param_164 = _e637;
param_165 = _e629;
param_166 = _e1164;
param_167 = _e1198;
sfGrains_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166), (&param_167));
let _e1203 = param_167;
let _e1206 = u_2[0u];
let _e1207 = (_e1199 * _e1036);
param_168 = (_e1199 * _e618);
param_169 = (0.015f * _e575);
param_170 = 9f;
param_171 = vec3<f32>(_e1206, _e1207.x, _e1207.y);
param_172 = _e1065;
param_173 = (_e1080 * 0.9f);
param_174 = (_e1081 * 0.8f);
param_175 = (_e1199 * _e637);
param_176 = _e629;
param_177 = _e1164;
param_178 = _e1203;
sfGrains_f((&param_168), (&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174), (&param_175), (&param_176), (&param_177), (&param_178));
let _e1214 = param_178;
let _e1217 = u_2[0u];
let _e1218 = (_e1200 * _e1036);
param_179 = (_e1200 * _e618);
param_180 = (0.0082f * _e575);
param_181 = 17f;
param_182 = vec3<f32>(_e1217, _e1218.x, _e1218.y);
param_183 = _e1065;
param_184 = _e1080;
param_185 = (_e1081 * 0.7f);
param_186 = (_e1200 * _e637);
param_187 = _e629;
param_188 = _e1164;
param_189 = _e1214;
sfGrains_f((&param_179), (&param_180), (&param_181), (&param_182), (&param_183), (&param_184), (&param_185), (&param_186), (&param_187), (&param_188), (&param_189));
let _e1224 = param_189;
phi_5903_ = _e1224;
}
let _e1226 = phi_5903_;
phi_5904_ = _e1226;
if (_e570 < 0f) {
let _e1228 = u_2[0u];
let _e1230 = (_e1037 * 1.7f);
let _e1234 = (((_e629 * 0.4f) + 0.0012f) + (0.002f * _e642));
let _e1240 = u_2[0u];
param_190 = (_e1234 + _e629);
param_191 = (_e1234 - (_e629 * 0.5f));
param_192 = (abs((fract((_e1228 * 1.7f)) - 0.5f)) / max(_e1230, 2f));
let _e1248 = sfFall_f((&param_190), (&param_191), (&param_192));
param_193 = 90f;
param_194 = 40f;
param_195 = _e1230;
let _e1250 = sfFall_f((&param_193), (&param_194), (&param_195));
let _e1252 = (1.9f * _e1234);
param_196 = (_e1252 + _e629);
param_197 = (_e1252 - _e629);
param_198 = (abs(_e1240) / max((_e1037 * 0.99999994f), 1.2f));
let _e1255 = sfFall_f((&param_196), (&param_197), (&param_198));
param_199 = 0f;
param_200 = -0.03f;
param_201 = _e711;
let _e1257 = sfFall_f((&param_199), (&param_200), (&param_201));
if (_e559 > 0f) {
param_202 = 0.5f;
let _e1263 = sfSand_f((&param_202));
phi_5897_ = mix(_e1195, (_e1263 * 0.35f), _e736);
} else {
phi_5897_ = (_e1194 * 0.9f);
}
let _e1268 = phi_5897_;
let _e1269 = u_2[0u];
let _e1271 = u_2[0u];
phi_5904_ = mix(_e1226, mix((_e1168 * (1f + (((0.5f * _e1269) / (1f + abs(_e1271))) * (1f - (0.6f * _e560))))), (_e1268 + ((_e845 * 0.4f) * (1f - _e560))), vec3(((max(((_e1248 * 0.6f) * _e1250), _e1255) * _e1257) * (0.35f + (0.65f * _e642))))), vec3(-(_e570)));
}
let _e1290 = phi_5904_;
phi_5920_ = _e1290;
if ((_e932 > 0.01f) && (_e846 < 0.75f)) {
let _e1296 = (((4f * _e932) * _e933) * 0.16f);
let _e1298 = min(1f, (_e932 * 3f));
param_203 = (_e618 + ((_e637 * _e1296) * 1.4f));
param_204 = (_e629 * 2f);
let _e1304 = sfHop_f((&param_203), (&param_204));
param_205 = _e953;
let _e1309 = sfInk_f((&param_205));
param_206 = (_e618 - (_e624 * _e1296));
param_207 = _e629;
let _e1315 = sfHop_f((&param_206), (&param_207));
phi_5920_ = mix((_e1290 * (1f - ((0.6f * _e1298) * _e1304))), (((_e737 * 1.2f) + _e1309) * (0.4f + _e735)), vec3((_e1298 * _e1315)));
}
let _e1320 = phi_5920_;
let _e1324 = q_10[0u];
let _e1326 = q_10[1u];
if (abs(_e1324) > abs(_e1326)) {
let _e1329 = q_10[0u];
phi_5917_ = vec2<f32>(sign(_e1329), 0f);
} else {
let _e1332 = q_10[1u];
phi_5917_ = vec2<f32>(0f, sign(_e1332));
}
let _e1336 = phi_5917_;
phi_5924_ = _e1336;
if (_e578 > 0f) {
phi_5924_ = mix(_e1336, (_e618 / vec2(max(_e846, 0.001f))), vec2(_e578));
}
let _e1344 = phi_5924_;
let _e1365 = mix(_e1320, ((mix(mix(vec3<f32>(0.5f, 0.33f, 0.13f), (_e645 * 0.6f), vec3((0.7f * _e562))), vec3<f32>(0.8f, 0.78f, 0.74f), vec3((0.8f * _e560))) * ((0.02f + (0.35f * _e560)) + ((0.9f * _e735) * clamp((dot(_e1344, _e637) + 0.15f), 0f, 1f)))) + (_e710 * 0.4f)), vec3((smoothstep((-0.014f - _e629), (-0.014f + _e629), _e711) * 0.85f)));
phi_5928_ = _e1365;
if (_e580 > 0.02f) {
param_208 = _e618;
param_209 = (-(_e637) * 0.42f);
let _e1369 = sfSeg_f((&param_208), (&param_209));
param_210 = 0.05f;
param_211 = -0.02f;
param_212 = (_e1369 - 0.06f);
let _e1371 = sfFall_f((&param_210), (&param_211), (&param_212));
param_213 = 0.6f;
param_214 = 0.1f;
param_215 = _e846;
let _e1372 = sfFall_f((&param_213), (&param_214), (&param_215));
param_216 = _e629;
param_217 = _e738;
param_218 = (_e846 - (0.098f * _e580));
let _e1381 = sfFall_f((&param_216), (&param_217), (&param_218));
let _e1384 = (_e624 * 0.13f);
cap = _e1384;
param_219 = _e618;
param_220 = _e1384;
let _e1385 = sfSeg_f((&param_219), (&param_220));
let _e1388 = cap[1u];
let _e1391 = cap[0u];
let _e1396 = (dot(_e618, vec2<f32>(-(_e1388), _e1391)) / max(length(_e1384), 0.001f));
let _e1400 = vec3(max(_e560, (0.6f * _e562)));
let _e1402 = cap[1u];
let _e1404 = cap[0u];
param_221 = ((((_e1396 * 16.129032f) * sign(dot(_e637, vec2<f32>(-(_e1402), _e1404)))) - 0.5f) * 3.7f);
let _e1411 = sfG_f((&param_221));
param_222 = _e629;
param_223 = _e738;
param_224 = (_e1385 - 0.062f);
let _e1421 = sfFall_f((&param_222), (&param_223), (&param_224));
let _e1424 = (_e618 - _e1384);
let _e1425 = length(_e1424);
let _e1426 = dot(_e1424, _e637);
param_225 = _e953;
let _e1441 = sfInk_f((&param_225));
param_226 = _e672;
let _e1443 = sfInk_f((&param_226));
param_227 = _e629;
param_228 = _e738;
param_229 = (_e1425 - 0.062f);
let _e1450 = sfFall_f((&param_227), (&param_228), (&param_229));
param_230 = (_e629 * 1.5f);
param_231 = 0f;
param_232 = abs((_e1425 - 0.058f));
let _e1458 = sfFall_f((&param_230), (&param_231), (&param_232));
phi_5928_ = mix(_e1365, (mix(mix(mix((_e1365 * (1f - (0.85f * (_e1371 * _e1372)))), (vec3<f32>(0.05f, 0.008f, 0.008f) * (0.3f + _e735)), vec3(_e1381)), (((mix(vec3<f32>(0.42f, 0.27f, 0.1f), vec3<f32>(0.3f, 0.3f, 0.3f), _e1400) * (0.03f + (0.5f * _e1411))) * (0.8f + (0.2f * sin((_e1396 * 645.16125f))))) + _e710), vec3(_e1421)), (((mix(vec3<f32>(0.5f, 0.33f, 0.13f), vec3<f32>(0.4f, 0.4f, 0.4f), _e1400) * (0.06f + ((0.75f * pow((abs(_e1426) / max(_e1425, 0.001f)), 6f)) * _e735))) * (0.9f + (0.1f * sin((_e1425 * 900f))))) + (((_e1441 * _e932) + ((_e1443 * _e677) * 0.6f)) * 0.3f)), vec3(_e1450)) + ((((_e737 * 0.5f) * _e735) * _e1458) * clamp((_e1426 * 16f), 0f, 1f))), vec3(smoothstep(0f, 0.5f, _e580)));
}
let _e1468 = phi_5928_;
if _e739 {
param_233 = _e629;
param_234 = _e738;
param_235 = _e711;
let _e1469 = sfFall_f((&param_233), (&param_234), (&param_235));
phi_5936_ = mix(_e1198, _e1468, vec3(_e1469));
} else {
phi_5936_ = _e1468;
}
let _e1473 = phi_5936_;
phi_5937_ = _e1473;
}
let _e1475 = phi_5937_;
param_236 = (_e1475 * 1.7f);
let _e1477 = screenOf_f((&param_236));
return _e1477;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_237: vec2<f32>;
var param_238: vec2<f32>;
var phi_6058_: vec3<f32>;
let _e399 = given.uTime;
let _e402 = given.uTravel;
sfGo = ((_e399 * 0.016f) + (_e402 * 0.022f));
let _e406 = given.uVar;
if (_e406 < 0.5f) {
let _e408 = (*p_8);
param_237 = _e408;
let _e409 = sfBrass_f((&param_237));
phi_6058_ = _e409;
} else {
let _e410 = (*p_8);
param_238 = _e410;
let _e411 = sfWater_f((&param_238));
phi_6058_ = _e411;
}
let _e413 = phi_6058_;
return _e413;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_239: f32;
var phi_6059_: f32;
let _e399 = given.uStand[0u];
param_239 = _e399;
let _e400 = rot_f((&param_239));
let _e401 = (*p_9);
(*p_9) = (_e400 * _e401);
let _e405 = given.uBend[0u];
if (_e405 > 1.5f) {
let _e407 = (6.2831855f / _e405);
let _e408 = (*p_9);
let _e409 = length(_e408);
if (_e409 > 0.00001f) {
let _e412 = (*p_9)[1u];
let _e414 = (*p_9)[0u];
phi_6059_ = atan2(_e412, _e414);
} else {
phi_6059_ = 0f;
}
let _e417 = phi_6059_;
let _e424 = abs(((_e417 - (floor((_e417 / _e407)) * _e407)) - (3.1415927f / _e405)));
(*p_9) = (vec2<f32>(cos(_e424), sin(_e424)) * _e409);
}
let _e431 = given.uBend[1u];
let _e433 = (*p_9);
let _e434 = (*p_9);
let _e439 = (*p_9);
(*p_9) = (_e439 * max(0.2f, (1f + ((0.55f * _e431) * dot(_e433, _e434)))));
let _e443 = given.uBend[2u];
let _e446 = (*p_9)[1u];
let _e449 = given.uTime;
let _e453 = (*p_9)[1u];
let _e461 = (*p_9)[0u];
let _e466 = (*p_9)[0u];
let _e475 = (*p_9);
(*p_9) = (_e475 + (vec2<f32>((sin(((_e446 * 9f) + (_e449 * 0.53f))) + (0.6f * sin(((_e453 * 21f) - (_e449 * 0.71f))))), (sin(((_e461 * 8f) - (_e449 * 0.47f))) + (0.6f * sin(((_e466 * 19f) + (_e449 * 0.67f)))))) * (0.02f * _e443)));
let _e477 = (*p_9);
let _e480 = given.uStand[3u];
let _e484 = given.uStand;
return ((_e477 / vec2(_e480)) + _e484.yz);
}
fn main_1() {
var param_240: vec2<f32>;
var param_241: vec2<f32>;
var param_242: vec3<f32>;
var param_243: vec2<f32>;
var param_244: vec3<f32>;
var param_245: f32;
var param_246: vec3<f32>;
var param_247: vec2<f32>;
var phi_5811_: vec2<f32>;
var phi_5812_: vec3<f32>;
sfHt = 0f;
let _e404 = gl_FragCoord_1[0u];
let _e407 = given.uRes[1u];
let _e409 = gl_FragCoord_1[1u];
let _e411 = gl_FragCoord_1;
let _e416 = vec4<f32>(_e404, (_e407 - _e409), _e411.z, _e411.w).xy;
let _e418 = given.uRes;
let _e422 = ((_e416 - (_e418 * 0.5f)) / vec2(_e407));
let _e424 = given.uSize;
let _e427 = (_e422 / vec2((0.5f + _e424)));
let _e429 = given.uWorld;
let _e430 = (_e429 > 0.5f);
phi_5811_ = _e427;
if _e430 {
param_240 = _e427;
let _e431 = worldStand_f((&param_240));
phi_5811_ = _e431;
}
let _e433 = phi_5811_;
param_241 = _e433;
let _e434 = render_f((&param_241));
let _e435 = max(_e434, vec3<f32>(0f, 0f, 0f));
phi_5812_ = _e435;
if _e430 {
param_242 = _e435;
param_243 = _e422;
let _e436 = worldColour_f((&param_242), (&param_243));
phi_5812_ = _e436;
}
let _e438 = phi_5812_;
param_244 = _e438;
let _e440 = given.uHue;
param_245 = _e440;
let _e441 = hueShift_f((&param_244), (&param_245));
param_246 = _e441;
let _e442 = grade_f((&param_246));
let _e444 = given.uTime;
param_247 = (_e416 + vec2((fract(_e444) * 91.7f)));
let _e449 = hash21_f((&param_247));
let _e454 = clamp((_e442 + vec3(((_e449 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e454.x, _e454.y, _e454.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
