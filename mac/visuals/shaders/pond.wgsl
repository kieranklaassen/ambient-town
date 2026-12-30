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
var<private> poH: f32;
var<private> poSin: f32;
var<private> poCos: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> poFar: f32;
var<private> day: f32;
var<private> night: f32;
var<private> poM: f32;
var<private> poDrift: vec2<f32>;
var<private> poWin: f32;
var<private> bare: f32;
var<private> poL: vec2<f32>;
var<private> poA: f32;
var<private> poR: f32;
var<private> poLoud: f32;
var<private> poHue: vec3<f32>;
var<private> poRnd: vec2<f32>;
var<private> ice: f32;
var<private> wet: f32;
var<private> black: f32;
var<private> pale: f32;
var<private> dyed: f32;
var<private> ink: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e434 = (*p);
(*p) = fract((_e434 * vec2<f32>(105.354f, 406.228f)));
let _e437 = (*p);
let _e438 = (*p);
let _e441 = (*p);
(*p) = (_e441 + vec2(dot(_e437, (_e438 + vec2<f32>(47.04f, 47.04f)))));
let _e445 = (*p)[0u];
let _e447 = (*p)[1u];
return fract((_e445 * _e447));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e434 = (*c);
let _e442 = (*c)[2u];
let _e446 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e434.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e446)) * _e442);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e436 = (*c_1);
let _e441 = (*c_1);
let _e447 = (*c_1)[2u];
let _e449 = (*c_1)[1u];
let _e452 = mix(vec4<f32>(_e436.z, _e436.y, -1f, 0.6666667f), vec4<f32>(_e441.y, _e441.z, 0f, -0.33333334f), vec4(step(_e447, _e449)));
q = _e452;
let _e455 = (*c_1)[0u];
let _e460 = (*c_1)[0u];
let _e465 = q[0u];
let _e466 = (*c_1)[0u];
r = mix(vec4<f32>(_e452.x, _e452.y, _e452.w, _e455), vec4<f32>(_e460, _e452.y, _e452.z, _e452.x), vec4(step(_e465, _e466)));
let _e471 = r[0u];
let _e473 = r[3u];
let _e475 = r[1u];
let _e477 = (_e471 - min(_e473, _e475));
let _e479 = r[2u];
let _e480 = r[3u];
let _e481 = r[1u];
let _e488 = r[0u];
let _e491 = r[0u];
return vec3<f32>(abs((_e479 + ((_e480 - _e481) / ((6f * _e477) + 0.000001f)))), (_e477 / (_e488 + 0.000001f)), _e491);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5657_: bool;
let _e438 = given.uCalm;
let _e439 = (_e438 <= 0f);
phi_5657_ = _e439;
if _e439 {
let _e441 = given.uPull;
phi_5657_ = (_e441 <= 0f);
}
let _e444 = phi_5657_;
if _e444 {
let _e445 = (*c_2);
return _e445;
}
let _e446 = (*c_2);
param = _e446;
let _e447 = gradeToHsv_f((&param));
h = _e447;
let _e449 = given.uArcMid;
let _e451 = given.uArcWide;
let _e453 = h[0u];
let _e461 = h[1u];
let _e464 = h[2u];
param_1 = vec3<f32>(fract((_e449 + (_e451 * sin((6.2831855f * (_e453 - 0.32f)))))), (_e461 * 0.9f), _e464);
let _e466 = gradeToRgb_f((&param_1));
let _e467 = (*c_2);
let _e469 = given.uPull;
(*c_2) = mix(_e467, _e466, vec3(_e469));
let _e472 = (*c_2);
let _e474 = (*c_2);
(*c_2) = mix(_e474, vec3(dot(_e472, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e438));
let _e478 = min(_e438, 0.5f);
let _e479 = (*c_2);
return ((_e479 * (1f - (0.2f * _e478))) + vec3((0.024f * _e478)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e435 = (*turn);
let _e436 = (_e435 * 6.2831855f);
let _e437 = cos(_e436);
let _e438 = (*c_3);
let _e440 = (*c_3);
let _e445 = (*c_3);
return (((_e438 * _e437) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e440) * sin(_e436))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e445)) * (1f - _e437)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e434 = (*c_4);
return dot(_e434, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6043_: f32;
var phi_6044_: vec3<f32>;
var phi_6045_: f32;
let _e438 = (*c_5);
let _e442 = given.uTouch[0u];
(*c_5) = (min(_e438, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e442)));
let _e446 = (*c_5);
let _e449 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e446, vec3((1f + (select(1.1f, 0.7f, (_e449 < 0f)) * _e449)))), vec3<f32>(0f, 0f, 0f));
let _e457 = (*c_5);
param_2 = _e457;
let _e458 = worldLight_f((&param_2));
let _e461 = given.uTouch[3u];
phi_6043_ = _e458;
if (_e461 > 0f) {
let _e463 = (*c_5);
(*c_5) = max((_e463 + vec3((_e461 * (1f - (2f * min(_e458, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e471 = (*c_5);
param_3 = _e471;
let _e472 = worldLight_f((&param_3));
phi_6043_ = _e472;
}
let _e474 = phi_6043_;
let _e476 = given.uToned;
if (_e476 > 0f) {
let _e478 = clamp(_e474, 0f, 1f);
if (_e478 < 0.5f) {
let _e482 = given.uTones[0i];
let _e485 = given.uTones[1i];
phi_6044_ = mix(_e482, _e485, vec3(smoothstep(0f, 0.5f, _e478)));
} else {
let _e491 = given.uTones[1i];
let _e494 = given.uTones[2i];
phi_6044_ = mix(_e491, _e494, vec3(smoothstep(0.5f, 1f, _e478)));
}
let _e499 = phi_6044_;
let _e500 = (*c_5);
(*c_5) = mix(_e500, _e499, vec3(_e476));
}
let _e503 = (*c_5);
param_4 = _e503;
let _e504 = worldLight_f((&param_4));
let _e506 = (*c_5);
let _e509 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e504), _e506, vec3((1f + (select(1.2f, 1f, (_e509 < 0f)) * _e509)))), vec3<f32>(0f, 0f, 0f));
let _e519 = given.uMist[3u];
if (_e519 > 0f) {
let _e522 = (*p_1)[1u];
let _e524 = clamp((0.5f + _e522), 0f, 1f);
let _e526 = given.uMistFrom;
if (_e526 < 0f) {
phi_6045_ = mix(1f, (1f - _e524), -(_e526));
} else {
phi_6045_ = mix(1f, _e524, _e526);
}
let _e533 = phi_6045_;
let _e534 = (*c_5);
let _e536 = given.uMist;
(*c_5) = mix(_e534, _e536.xyz, vec3(clamp((_e519 * mix(1f, (1.4f * _e533), abs(_e526))), 0f, 1f)));
}
let _e545 = (*c_5);
let _e547 = given.uEdge;
let _e548 = (*p_1);
return (_e545 * (1f - (_e547 * smoothstep(0.3f, 1.05f, length((_e548 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e434 = (*light);
(*light) = max(_e434, vec3<f32>(0f, 0f, 0f));
let _e436 = (*light);
let _e437 = (*light);
let _e441 = (*light);
(*light) = ((_e436 * (vec3<f32>(1f, 1f, 1f) + (_e437 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e441));
let _e444 = (*light);
return pow(_e444, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e434 = (*a);
let _e435 = cos(_e434);
let _e436 = (*a);
let _e437 = sin(_e436);
return mat2x2<f32>(vec2<f32>(_e435, -(_e437)), vec2<f32>(_e437, _e435));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e439 = (*p_2);
let _e440 = floor(_e439);
let _e441 = (*p_2);
let _e442 = fract(_e441);
f = ((_e442 * _e442) * (vec2<f32>(3f, 3f) - (_e442 * 2f)));
param_5 = _e440;
let _e447 = hash21_f((&param_5));
param_6 = (_e440 + vec2<f32>(1f, 0f));
let _e449 = hash21_f((&param_6));
let _e451 = f[0u];
param_7 = (_e440 + vec2<f32>(0f, 1f));
let _e454 = hash21_f((&param_7));
param_8 = (_e440 + vec2<f32>(1f, 1f));
let _e456 = hash21_f((&param_8));
let _e457 = f[0u];
let _e460 = f[1u];
return mix(mix(_e447, _e449, _e451), mix(_e454, _e456, _e457), _e460);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_5832_: f32;
var phi_5831_: f32;
var phi_5830_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5832_ = 0.5f;
phi_5831_ = 0f;
phi_5830_ = 0i;
loop {
let _e437 = phi_5832_;
let _e439 = phi_5831_;
let _e441 = phi_5830_;
local = _e439;
if (_e441 < 5i) {
let _e443 = (*p_3);
param_9 = _e443;
let _e444 = noise_f((&param_9));
param_10 = 0.5f;
let _e447 = rot_f((&param_10));
let _e448 = (*p_3);
(*p_3) = (((_e447 * _e448) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e437 * 0.5f);
local_2 = (_e439 + (_e437 * _e444));
continue;
} else {
break;
}
continuing {
let _e458 = local_1;
phi_5832_ = _e458;
let _e461 = local_2;
phi_5831_ = _e461;
phi_5830_ = (_e441 + 1i);
}
}
let _e455 = local;
return _e455;
}
fn poIce_f(w: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e440 = (*w);
let _e442 = (*w);
param_11 = (_e442 * 2.7f);
let _e444 = noise_f((&param_11));
param_12 = ((_e440 * 1.1f) + vec2((0.6f * _e444)));
let _e448 = noise_f((&param_12));
let _e449 = (*w);
let _e452 = (*w);
param_13 = ((_e452 * 6f) + vec2<f32>(2f, 2f));
let _e455 = noise_f((&param_13));
param_14 = (((_e449 * 2.3f) + vec2<f32>(9f, 9f)) + vec2((0.5f * _e455)));
let _e459 = noise_f((&param_14));
let _e461 = abs((_e448 - 0.5f));
let _e471 = (*w);
param_15 = ((_e471 * 1.7f) + vec2<f32>(4f, 4f));
let _e474 = fbm_f((&param_15));
let _e476 = (*w);
param_16 = (_e476 * 16f);
let _e478 = noise_f((&param_16));
return vec2<f32>((smoothstep(0.35f, 0.75f, _e474) * (0.8f + (0.2f * _e478))), ((smoothstep(0.018f, 0f, _e461) + (0.5f * smoothstep(0.02f, 0f, abs((_e459 - 0.45f))))) + (0.3f * smoothstep(0.09f, 0f, _e461))));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_17: vec2<f32>;
var param_18: vec2<f32>;
let _e436 = (*p_4);
param_17 = _e436;
let _e437 = hash21_f((&param_17));
let _e438 = (*p_4);
param_18 = ((_e438 + vec2(_e437)) + vec2<f32>(17.3f, 17.3f));
let _e442 = hash21_f((&param_18));
return vec2<f32>(_e437, _e442);
}
fn poSky_f(r_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var phi_5850_: vec3<f32>;
var phi_5854_: vec3<f32>;
var phi_5851_: vec3<f32>;
var phi_5855_: vec3<f32>;
let _e441 = (*r_1)[1u];
let _e442 = (*r_1);
let _e446 = (_e441 / max(length(_e442.xz), 0.001f));
let _e448 = (*r_1)[0u];
let _e450 = (*r_1)[2u];
let _e451 = atan2(_e448, _e450);
let _e456 = exp(-(pow(((_e451 + 0.4f) * 1.2f), 2f)));
let _e460 = given.uLevel;
let _e461 = (0.7f * _e460);
let _e469 = mix(mix(((vec3<f32>(0.75f, 0.27f, 0.1f) * (0.25f + _e456)) * (0.5f + _e461)), vec3<f32>(0.05f, 0.065f, 0.17f), vec3(smoothstep(0.15f, 0.8f, _e446))), vec3<f32>(0.006f, 0.014f, 0.055f), vec3(smoothstep(0.6f, 2.4f, _e446)));
let _e470 = day;
phi_5850_ = _e469;
if (_e470 > 0f) {
let _e474 = given.uKind[1i];
param_19 = vec2<f32>((_e451 * 2f), ((_e446 * 3f) + 4f));
let _e487 = noise_f((&param_19));
let _e491 = day;
phi_5850_ = mix(_e469, ((mix(vec3<f32>(0.95f, 0.92f, 0.86f), ((_e474 * 0.55f) + vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(smoothstep(0.1f, 1.6f, _e446))) * (1.5f + (0.5f * _e456))) * (0.8f + (0.3f * _e487))), vec3(_e491));
}
let _e495 = phi_5850_;
let _e496 = night;
phi_5854_ = _e495;
if (_e496 > 0f) {
let _e500 = given.uKind[1i];
let _e508 = (*r_1);
let _e509 = dot(_e508, vec3<f32>(0.1013f, 0.5487f, 0.8298f));
let _e512 = clamp(_e509, 0f, 1f);
let _e526 = vec2<f32>((_e451 * 34f), (_e446 * 26f));
let _e527 = floor(_e526);
param_20 = (_e527 + vec2<f32>(2f, 2f));
let _e531 = hash22_f((&param_20));
let _e533 = ((fract(_e526) - vec2<f32>(0.3f, 0.3f)) - (_e531 * 0.4f));
param_21 = _e527;
let _e534 = hash21_f((&param_21));
let _e537 = dot(_e533, _e533);
let _e544 = given.uHigh;
let _e551 = night;
phi_5854_ = mix(_e495, (((vec3<f32>(0.004f, 0.008f, 0.02f) + ((vec3<f32>(0.02f, 0.04f, 0.085f) + (_e500 * 0.02f)) * exp((_e446 * -1.3f)))) + ((vec3<f32>(1f, 0.93f, 0.78f) * (((smoothstep(0.9962f, 0.9982f, _e509) * 2.4f) + (0.12f * pow(_e512, 60f))) + (0.03f * pow(_e512, 8f)))) * (0.8f + (0.3f * _e460)))) + (((((vec3<f32>(0.8f, 0.87f, 1f) * step(0.9f, _e534)) * exp((_e537 * -50f))) * 1.2f) * (0.4f + (0.6f * _e544))) * smoothstep(0.1f, 0.5f, _e446))), vec3(_e551));
}
let _e555 = phi_5854_;
param_22 = vec2<f32>(((_e451 * 2.6f) + 1f), 0.5f);
let _e559 = noise_f((&param_22));
param_23 = vec2<f32>((_e451 * 9f), 3.5f);
let _e564 = noise_f((&param_23));
let _e566 = ((0.24f + (0.3f * _e559)) + (0.1f * _e564));
param_24 = vec2<f32>((_e451 * 40f), (_e446 * 40f));
let _e570 = noise_f((&param_24));
let _e582 = (vec3<f32>(0.002f, 0.007f, 0.005f) + ((((vec3<f32>(1f, 0.45f, 0.14f) * _e456) * smoothstep(0.62f, 0.9f, _e570)) * (0.25f + _e461)) * smoothstep(0.03f, 0.15f, _e446)));
let _e583 = day;
phi_5851_ = _e582;
if (_e583 > 0f) {
let _e587 = given.uKind[0i];
let _e597 = day;
phi_5851_ = mix(_e582, (mix(vec3<f32>(0.5f, 0.54f, 0.52f), (_e587 * 0.3f), vec3((0.35f * (1f - smoothstep(0f, 0.4f, _e446))))) * (0.6f + (0.3f * _e570))), vec3(_e597));
}
let _e601 = phi_5851_;
let _e602 = night;
phi_5855_ = _e601;
if (_e602 > 0f) {
let _e604 = night;
phi_5855_ = mix(_e601, vec3<f32>(0.001f, 0.003f, 0.006f), vec3(_e604));
}
let _e608 = phi_5855_;
return mix(_e555, _e608, vec3(smoothstep(_e566, (_e566 - 0.06f), (_e446 + (0.06f * _e570)))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e434 = (*n);
return fract((sin((_e434 * 127.1f)) * 43758.547f));
}
fn poCarp_f(w_1: ptr<function, vec2<f32>>, big: ptr<function, f32>, mid: ptr<function, vec2<f32>>, c_6: ptr<function, vec3<f32>>) -> f32 {
var lv: array<f32, 5>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var v: vec2<f32>;
var l: vec2<f32>;
var param_29: vec2<f32>;
var phi_5847_: f32;
var phi_5846_: i32;
var phi_5849_: f32;
var local_3: f32;
(*c_6) = vec3<f32>(0f, 0f, 0f);
let _e446 = given.uDrone;
let _e448 = given.uPad;
let _e450 = given.uTexture;
let _e452 = given.uPhrase;
let _e454 = given.uHits;
lv = array<f32, 5>(_e446, _e448, _e450, _e452, _e454);
phi_5847_ = 0f;
phi_5846_ = 0i;
loop {
let _e457 = phi_5847_;
let _e459 = phi_5846_;
local_3 = _e457;
if (_e459 < 7i) {
let _e461 = f32(_e459);
param_25 = (_e461 + 2f);
let _e463 = hash11_f((&param_25));
param_26 = (_e461 + 31f);
let _e465 = hash11_f((&param_26));
let _e467 = select(-1f, 1f, (_e465 > 0.5f));
let _e473 = (*big);
let _e474 = (vec2<f32>((0.5f + (1.3f * _e463)), (0.35f + (0.75f * _e465))) * _e473);
let _e475 = (*mid);
param_27 = (_e461 + 7f);
let _e477 = hash11_f((&param_27));
param_28 = (_e461 + 11f);
let _e481 = hash11_f((&param_28));
let _e485 = (*big);
let _e489 = given.uTime;
let _e495 = (((_e489 * (0.05f + (0.05f * _e463))) * _e467) + (_e461 * 2.4f));
let _e496 = cos(_e495);
let _e497 = sin(_e495);
let _e500 = ((_e475 + (vec2<f32>(((_e477 - 0.5f) * 3f), ((_e481 - 0.5f) * 1.7f)) * _e485)) + (_e474 * vec2<f32>(_e496, _e497)));
let _e506 = normalize((((_e474 * vec2<f32>(-(_e497), _e496)) * _e467) + vec2<f32>(0.0001f, 0.0001f)));
v = _e506;
let _e507 = (*w_1);
let _e510 = (*w_1);
let _e513 = v[1u];
let _e516 = v[0u];
let _e522 = (*big);
let _e525 = (vec2<f32>(dot((_e507 - _e500), _e506), dot((_e510 - _e500), vec2<f32>(-(_e513), _e516))) / vec2(((0.42f + (0.22f * _e463)) * _e522)));
l = _e525;
if (dot(_e525, _e525) > 1.2f) {
phi_5849_ = _e457;
continue;
}
let _e529 = l[0u];
let _e536 = l[0u];
let _e540 = l[1u];
l[1u] = (_e540 + ((0.07f * sin((((_e529 * 5f) - (_e489 * 1.3f)) + _e461))) * smoothstep(0.3f, -0.8f, _e536)));
let _e542 = l[0u];
let _e543 = (_e542 - 0.06f);
let _e544 = (_e543 * 1.6666666f);
let _e557 = l[0u];
let _e561 = l[1u];
let _e565 = l[0u];
let _e567 = ((0.5f * max((-0.4f - _e557), 0f)) * smoothstep(-0.86f, (-0.7f - (0.5f * abs(_e561))), _e565));
let _e568 = l[0u];
let _e570 = l[1u];
let _e575 = (((_e568 - 0.02f) + (0.7f * (abs(_e570) - 0.12f))) * 10f);
let _e581 = l[1u];
let _e586 = smoothstep(0f, -0.03f, (abs(_e581) - max(max((((0.165f * sqrt(max((1f - (_e544 * _e544)), 0f))) * (0.72f + (_e543 * 0.6666667f))) * (1f - ((_e543 * 0.25f) * _e544))), _e567), (0.24f * sqrt(max((1f - (_e575 * _e575)), 0f))))));
let _e590 = ((1i + _e459) - (4i * (_e459 / 4i)));
let _e591 = l[0u];
let _e595 = l[1u];
param_29 = vec2<f32>(((_e591 * 4f) + (_e461 * 7f)), (_e595 * 5f));
let _e598 = noise_f((&param_29));
let _e602 = given.uKind[_e590];
let _e606 = (*c_6);
let _e614 = lv[_e590];
let _e618 = l[1u];
let _e619 = l[1u];
(*c_6) = mix(_e606, (((mix(vec3<f32>(0.85f, 0.8f, 0.72f), ((_e602 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e602 * 0.7f))) * 1.4f), vec3(max(smoothstep(0.42f, 0.55f, _e598), (step(0.6f, _e465) * 0.9f)))) * (0.6f + (0.5f * _e614))) * (0.7f + (0.5f * sqrt(max((1f - ((_e618 * _e619) * 30f)), 0f))))) * (1f - (0.6f * _e567))), vec3(_e586));
phi_5849_ = max(_e457, _e586);
continue;
} else {
break;
}
continuing {
let _e635 = phi_5849_;
phi_5847_ = _e635;
phi_5846_ = (_e459 + 1i);
}
}
let _e638 = local_3;
return _e638;
}
fn poSin_f(x: ptr<function, f32>) -> f32 {
let _e434 = (*x);
(*x) = (abs((fract(((_e434 * 0.159155f) - 0.25f)) - 0.5f)) * 2f);
let _e441 = (*x);
let _e443 = (*x);
let _e445 = (*x);
return (1f - (((2f * _e441) * _e443) * (3f - (2f * _e445))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_330_: bool;
var phi_337_: bool;
var phi_344_: bool;
let _e435 = (*uv)[0u];
let _e436 = (_e435 < 0f);
phi_330_ = _e436;
if !(_e436) {
let _e438 = (*uv)[0u];
phi_330_ = (_e438 > 1f);
}
let _e441 = phi_330_;
phi_337_ = _e441;
if !(_e441) {
let _e444 = (*uv)[1u];
phi_337_ = (_e444 < 0f);
}
let _e447 = phi_337_;
phi_344_ = _e447;
if !(_e447) {
let _e450 = (*uv)[1u];
phi_344_ = (_e450 > 1f);
}
let _e453 = phi_344_;
if _e453 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e454 = (*uv);
let _e455 = textureSample(uMapT, uMapS, _e454);
return _e455;
}
fn poUV_f(w_2: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e434 = poH;
let _e435 = poSin;
let _e438 = (*w_2)[1u];
let _e439 = poCos;
let _e441 = ((_e434 * _e435) + (_e438 * _e439));
let _e443 = (*w_2)[0u];
let _e448 = (*w_2)[1u];
let _e449 = poSin;
let _e451 = poH;
let _e452 = poCos;
return vec2<f32>(((((1.1f * _e443) / _e441) * 0.56179774f) + 0.5f), (0.5f - ((1.1f * ((_e448 * _e449) - (_e451 * _e452))) / _e441)));
}
fn poCarried_f(w_3: ptr<function, vec2<f32>>, cell: ptr<function, f32>, seed: ptr<function, f32>, flow: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_30: vec2<f32>;
var pc: vec4<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: f32;
var v_1: vec2<f32>;
var param_34: f32;
var param_35: f32;
var l_1: vec2<f32>;
var phi_5955_: f32;
var phi_5956_: f32;
var phi_5957_: f32;
var phi_5958_: f32;
var phi_5961_: f32;
var phi_5962_: f32;
let _e447 = poM;
let _e448 = (*cell);
(*cell) = (_e448 / _e447);
let _e450 = (*w_3);
let _e451 = (*flow);
let _e454 = (*cell);
let _e457 = (*seed);
let _e460 = floor((((_e450 - vec2<f32>(_e451, 0f)) / vec2(_e454)) + vec2(_e457)));
let _e461 = (*seed);
param_30 = (_e460 + vec2(_e461));
let _e464 = hash22_f((&param_30));
h_1 = _e464;
let _e469 = (*seed);
let _e472 = (*cell);
let _e474 = (*flow);
let _e476 = (((((_e460 + vec2<f32>(0.5f, 0.5f)) + ((_e464 - vec2<f32>(0.5f, 0.5f)) * 0.4f)) - vec2(_e469)) * _e472) + vec2<f32>(_e474, 0f));
param_31 = _e476;
let _e477 = poUV_f((&param_31));
param_32 = _e477;
let _e478 = piece_f((&param_32));
pc = _e478;
let _e479 = (*cell);
let _e481 = h_1[1u];
let _e485 = pc[3u];
let _e489 = (_e479 * ((0.09f * step(0.7f, _e481)) + (0.2f * smoothstep(0.03f, 0.5f, _e485))));
let _e492 = given.uOwn[7i];
phi_5955_ = _e489;
if (_e492 > 0f) {
let _e494 = (*cell);
let _e496 = h_1[0u];
let _e500 = h_1[1u];
phi_5955_ = max(_e489, ((_e494 * (0.15f + (0.07f * _e496))) * smoothstep(0f, 0.25f, (_e492 - ((0.75f * _e500) * (1f - _e492))))));
}
let _e509 = phi_5955_;
let _e510 = bare;
phi_5956_ = _e509;
if (_e510 > 0f) {
let _e513 = h_1[0u];
let _e515 = h_1[1u];
let _e519 = bare;
phi_5956_ = (_e509 * mix(1f, smoothstep(0.62f, 0.72f, fract(((_e513 * 13.7f) + _e515))), _e519));
}
let _e523 = phi_5956_;
let _e526 = given.uOwn[1i];
let _e527 = (_e526 > 0f);
phi_5957_ = _e523;
if _e527 {
phi_5957_ = (_e523 * (1f + (0.9f * _e526)));
}
let _e532 = phi_5957_;
let _e534 = h_1[0u];
let _e537 = given.uTime;
let _e539 = h_1[1u];
param_33 = ((_e537 * 0.2f) + (_e539 * 30f));
let _e542 = poSin_f((&param_33));
let _e546 = h_1[1u];
let _e549 = (((_e534 * 20f) + (0.3f * _e542)) + ((_e537 * 0.05f) * (_e546 - 0.5f)));
param_34 = (_e549 + 1.5708f);
let _e551 = poSin_f((&param_34));
param_35 = _e549;
let _e552 = poSin_f((&param_35));
v_1 = normalize(vec2<f32>(_e551, _e552));
let _e556 = v_1[0u];
let _e558 = v_1[1u];
let _e560 = v_1[1u];
let _e561 = v_1[0u];
let _e565 = (*w_3);
l_1 = (mat2x2<f32>(vec2<f32>(_e556, -(_e558)), vec2<f32>(_e560, _e561)) * (_e565 - _e476));
let _e569 = l_1[0u];
let _e570 = max(_e532, 0.001f);
let _e571 = (_e569 / _e570);
let _e573 = l_1[1u];
let _e574 = (_e573 / _e570);
let _e577 = clamp((1f - (_e571 * _e571)), 0f, 1f);
let _e578 = sqrt(_e577);
let _e584 = ((0.46f * sqrt((_e577 * _e578))) * (1f + (0.35f * _e571)));
phi_5958_ = _e584;
if _e527 {
phi_5958_ = (_e584 * (1f - (0.76f * _e526)));
}
let _e589 = phi_5958_;
phi_5961_ = _e589;
if (_e526 < 0f) {
phi_5961_ = mix(_e589, (((0.85f * _e578) * (1f + (0.2f * _e571))) - ((0.4f * smoothstep(0.6f, 1f, _e571)) * smoothstep(0.3f, 0f, abs(_e574)))), -(_e526));
}
let _e604 = phi_5961_;
poL = vec2<f32>(_e571, _e574);
poR = _e532;
let _e606 = pc[3u];
poLoud = _e606;
let _e608 = pc[3u];
poHue = (_e478.xyz / vec3(max(_e608, 0.02f)));
poRnd = _e464;
if (_e532 < 0.004f) {
phi_5962_ = -1f;
} else {
phi_5962_ = (_e604 - abs(_e574));
}
let _e616 = phi_5962_;
return _e616;
}
fn poCaust_f(s: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> f32 {
var param_36: vec2<f32>;
var param_37: vec2<f32>;
let _e437 = (*s);
let _e439 = (*t);
let _e441 = (*t);
param_36 = ((_e437 * 1.3f) + vec2<f32>((_e439 * 0.3f), (_e441 * 0.17f)));
let _e445 = noise_f((&param_36));
let _e446 = (*s);
let _e448 = (*t);
let _e450 = (*t);
param_37 = (((_e446 * 2.1f) - vec2<f32>((_e448 * 0.22f), (_e450 * -0.26f))) + vec2<f32>(5f, 5f));
let _e456 = noise_f((&param_37));
let _e461 = clamp((1f - (abs((_e445 - _e456)) * 2.6f)), 0f, 1f);
return ((_e461 * _e461) * _e461);
}
fn poStone_f(col: ptr<function, vec3<f32>>, b: ptr<function, vec2<f32>>, cell_1: ptr<function, f32>, seed_1: ptr<function, f32>, turned: ptr<function, mat2x2<f32>>, L: ptr<function, vec3<f32>>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_38: vec2<f32>;
var h2_: vec2<f32>;
var param_39: vec2<f32>;
var v_2: vec2<f32>;
var nrm: vec3<f32>;
var param_40: vec2<f32>;
var phi_5949_: vec3<f32>;
var phi_5950_: vec3<f32>;
var phi_5951_: f32;
var phi_5952_: f32;
var phi_5953_: f32;
var phi_5954_: f32;
let _e446 = poM;
let _e447 = (*cell_1);
(*cell_1) = (_e447 / _e446);
let _e449 = (*turned);
let _e450 = (*b);
let _e452 = (*cell_1);
let _e454 = ((_e449 * _e450) / vec2(_e452));
let _e455 = floor(_e454);
let _e456 = (*seed_1);
param_38 = (_e455 + vec2(_e456));
let _e459 = hash22_f((&param_38));
h_2 = _e459;
let _e460 = (*seed_1);
param_39 = ((_e455 + vec2(_e460)) + vec2<f32>(7.7f, 7.7f));
let _e464 = hash22_f((&param_39));
h2_ = _e464;
v_2 = normalize((_e464 + vec2<f32>(-0.499f, -0.499f)));
let _e469 = v_2[0u];
let _e471 = v_2[1u];
let _e473 = v_2[1u];
let _e474 = v_2[0u];
let _e477 = mat2x2<f32>(vec2<f32>(_e469, -(_e471)), vec2<f32>(_e473, _e474));
let _e479 = h_2[0u];
let _e483 = h2_[1u];
let _e487 = (vec2<f32>(1f, (0.62f + (0.38f * _e483))) * (0.2f + (0.16f * _e479)));
let _e494 = ((_e477 * ((fract(_e454) - vec2<f32>(0.5f, 0.5f)) - ((_e459 - vec2<f32>(0.5f, 0.5f)) * 0.24f))) / _e487);
let _e495 = length(_e494);
let _e503 = (*turned);
let _e504 = ((((_e494 / _e487) * 0.2f) * _e477) * _e503);
let _e509 = normalize(vec3<f32>(_e504.x, _e504.y, (sqrt(max((1f - (_e495 * _e495)), 0f)) + 0.25f)));
nrm = _e509;
param_40 = ((_e454 * 9f) + (_e459 * 30f));
let _e513 = noise_f((&param_40));
let _e514 = h2_[1u];
let _e518 = h2_[1u];
let _e523 = h_2[1u];
let _e527 = h_2[0u];
let _e533 = h2_[0u];
let _e538 = ((mix(mix(mix(mix(vec3<f32>(0.2f, 0.2f, 0.2f), vec3<f32>(0.4f, 0.29f, 0.17f), vec3(smoothstep(0.1f, 0.6f, _e514))), vec3<f32>(0.2f, 0.25f, 0.3f), vec3(smoothstep(0.7f, 0.8f, _e518))), vec3<f32>(0.6f, 0.56f, 0.48f), vec3(step(0.88f, _e523))), vec3<f32>(0.34f, 0.13f, 0.07f), vec3((step(0.8f, _e527) * 0.8f))) * (0.35f + _e533)) * (0.7f + (0.6f * _e513)));
let _e539 = dyed;
phi_5949_ = _e538;
if (_e539 > 0f) {
let _e543 = given.uKind[0i];
let _e546 = given.uKind[2i];
let _e547 = h2_[1u];
let _e551 = h2_[0u];
let _e558 = dyed;
phi_5949_ = mix(_e538, ((mix(_e543, _e546, vec3(smoothstep(0.2f, 0.8f, _e547))) * (0.25f + (0.45f * _e551))) * (0.8f + (0.4f * _e513))), vec3((0.85f * _e558)));
}
let _e563 = phi_5949_;
let _e564 = pale;
phi_5950_ = _e563;
if (_e564 > 0f) {
let _e566 = h2_[0u];
let _e570 = pale;
phi_5950_ = mix(_e563, (vec3<f32>(0.5f, 0.46f, 0.4f) * (0.6f + (0.5f * _e566))), vec3((0.5f * _e570)));
}
let _e575 = phi_5950_;
let _e576 = (*L);
let _e582 = nrm[2u];
let _e587 = (0.7f * smoothstep(1.45f, 0.95f, _e495));
let _e588 = pale;
phi_5951_ = _e587;
if (_e588 > 0f) {
let _e590 = pale;
phi_5951_ = (_e587 * (1f - (0.85f * _e590)));
}
let _e595 = phi_5951_;
let _e596 = ink;
phi_5952_ = _e595;
if (_e596 > 0f) {
let _e598 = ink;
phi_5952_ = (_e595 * (1f - _e598));
}
let _e602 = phi_5952_;
let _e604 = (*col);
(*col) = (_e604 * (1f - _e602));
let _e606 = smoothstep(1f, 0.94f, _e495);
let _e607 = pale;
phi_5953_ = _e606;
if (_e607 > 0f) {
let _e609 = h_2[0u];
let _e611 = h2_[1u];
let _e615 = pale;
phi_5953_ = (_e606 * mix(1f, smoothstep(0.55f, 0.62f, fract(((_e609 * 7.3f) + _e611))), _e615));
}
let _e619 = phi_5953_;
let _e620 = ink;
phi_5954_ = _e619;
if (_e620 > 0f) {
let _e625 = ink;
phi_5954_ = (_e619 * mix(1f, (0.1f + (0.9f * smoothstep(0.86f, 0.95f, _e495))), _e625));
}
let _e629 = phi_5954_;
let _e630 = (*col);
return mix(_e630, (_e575 * ((0.22f + (0.95f * clamp(dot(_e509, _e576), 0f, 1f))) + (0.25f * _e582))), vec3(_e629));
}
fn poRain_f(w_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_41: vec2<f32>;
var h2_1: vec2<f32>;
var param_42: vec2<f32>;
var phi_5839_: vec3<f32>;
var phi_5838_: i32;
var phi_5840_: vec2<f32>;
var phi_5842_: vec2<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
phi_5839_ = vec3<f32>(0f, 0f, 0f);
phi_5838_ = 0i;
loop {
let _e438 = phi_5839_;
let _e440 = phi_5838_;
local_4 = _e438;
if (_e440 < 2i) {
let _e442 = (_e440 == 0i);
if _e442 {
let _e444 = (*w_4);
phi_5840_ = _e444;
} else {
let _e445 = (*w_4);
phi_5840_ = ((mat2x2<f32>(vec2<f32>(0.87758f, -0.47943f), vec2<f32>(0.47943f, 0.87758f)) * _e445) + vec2<f32>(3.7f, 3.7f));
}
let _e449 = phi_5840_;
let _e451 = (_e449 / vec2(select(0.37f, 0.62f, _e442)));
let _e452 = floor(_e451);
let _e453 = f32(_e440);
param_41 = (_e452 + vec2((_e453 * 19f)));
let _e457 = hash21_f((&param_41));
let _e459 = given.uTime;
let _e464 = ((_e459 * (0.45f + (0.3f * _e457))) + (_e457 * 7f));
let _e465 = floor(_e464);
let _e466 = (_e464 - _e465);
param_42 = (_e452 + vec2<f32>(((_e465 - (floor((_e465 / 61f)) * 61f)) * 1.7f), (_e453 * 5f)));
let _e475 = hash22_f((&param_42));
h2_1 = _e475;
let _e480 = ((fract(_e451) - vec2<f32>(0.5f, 0.5f)) - ((_e475 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
let _e482 = (length(_e480) + 0.001f);
let _e484 = (_e482 - (0.32f * _e466));
let _e485 = (_e484 * 34f);
let _e495 = h2_1[1u];
let _e499 = ((((exp((((_e484 * -34f) * _e485) * 0.09f)) * (1f - _e466)) * smoothstep(0f, 0.08f, _e466)) * step(_e495, 0.75f)) * smoothstep(0.5f, 0.36f, _e482));
let _e504 = (((_e480 / vec2(_e482)) * cos(_e485)) * _e499);
phi_5842_ = _e504;
if (_e440 == 1i) {
phi_5842_ = (_e504 * mat2x2<f32>(vec2<f32>(0.87758f, -0.47943f), vec2<f32>(0.47943f, 0.87758f)));
}
let _e508 = phi_5842_;
local_5 = (_e438 + vec3<f32>(_e508.x, _e508.y, (max(sin((_e485 + 0.6f)), 0f) * _e499)));
continue;
} else {
break;
}
continuing {
let _e522 = local_5;
phi_5839_ = _e522;
phi_5838_ = (_e440 + 1i);
}
}
let _e519 = local_4;
return _e519;
}
fn poRing_f(w_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var phi_5834_: vec3<f32>;
var phi_5833_: i32;
var phi_5835_: f32;
var local_6: vec3<f32>;
var local_7: vec3<f32>;
let _e435 = given.uTime;
let _e444 = poFar;
let _e451 = poFar;
phi_5834_ = vec3<f32>(0f, 0f, 0f);
phi_5833_ = 0i;
loop {
let _e454 = phi_5834_;
let _e456 = phi_5833_;
local_6 = _e454;
if (_e456 < 2i) {
let _e458 = (_e456 == 0i);
if _e458 {
let _e462 = given.uHits;
phi_5835_ = _e462;
} else {
let _e464 = given.uCue;
phi_5835_ = _e464;
}
let _e466 = phi_5835_;
let _e471 = poFar;
let _e472 = ((((1f - _e466) * select(5.5f, 2.4f, _e458)) + 0.05f) * _e471);
let _e473 = (*w_5);
let _e474 = (_e473 - select((vec2<f32>((-0.8f + (0.6f * sin((_e435 * 0.13f)))), 2.8f) * _e451), (vec2<f32>((1.2f * sin((_e435 * 0.21f))), (3.4f + (0.8f * cos((_e435 * 0.17f))))) * _e444), vec2(_e458)));
let _e476 = (length(_e474) + 0.001f);
let _e479 = poFar;
let _e480 = (((_e476 - _e472) * 7f) / _e479);
let _e492 = ((((exp(((-(_e480) * _e480) * 0.12f)) * _e466) * (1f - ((_e466 * _e466) * _e466))) * 1.6f) / (0.6f + _e472));
let _e497 = (((_e474 / vec2(_e476)) * cos(_e480)) * _e492);
local_7 = (_e454 + vec3<f32>(_e497.x, _e497.y, (sin(_e480) * _e492)));
continue;
} else {
break;
}
continuing {
let _e509 = local_7;
phi_5834_ = _e509;
phi_5833_ = (_e456 + 1i);
}
}
let _e506 = local_6;
return _e506;
}
fn poStream_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd: vec3<f32>;
var rd0_: vec3<f32>;
var w_6: vec2<f32>;
var ring: vec3<f32>;
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: vec2<f32>;
var param_49: vec2<f32>;
var slope: vec2<f32>;
var rain: vec3<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var param_52: vec2<f32>;
var b_1: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec3<f32>;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: f32;
var param_62: mat2x2<f32>;
var param_63: vec3<f32>;
var param_64: vec3<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: mat2x2<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: mat2x2<f32>;
var param_75: vec3<f32>;
var param_76: vec2<f32>;
var param_77: f32;
var param_78: vec2<f32>;
var param_79: vec2<f32>;
var pc_1: vec4<f32>;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: vec2<f32>;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: vec2<f32>;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: vec3<f32>;
var param_94: vec2<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec3<f32>;
var r_2: vec3<f32>;
var param_98: vec3<f32>;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var f_1: vec2<f32>;
var param_103: vec2<f32>;
var r_3: vec3<f32>;
var param_104: vec3<f32>;
var phi_5964_: f32;
var phi_5965_: vec3<f32>;
var phi_5966_: vec3<f32>;
var phi_5967_: vec3<f32>;
var phi_5973_: vec3<f32>;
var phi_5974_: vec3<f32>;
var phi_5978_: vec3<f32>;
var phi_5980_: vec3<f32>;
var phi_5979_: vec3<f32>;
var phi_5984_: vec3<f32>;
var phi_5981_: f32;
var phi_5985_: f32;
var phi_4733_: bool;
var phi_4740_: bool;
var phi_5990_: vec3<f32>;
var phi_5995_: vec3<f32>;
var phi_5991_: f32;
var phi_5992_: f32;
var phi_5997_: vec3<f32>;
var phi_5996_: i32;
var phi_6014_: f32;
var phi_6015_: vec3<f32>;
var phi_6016_: vec3<f32>;
var phi_6017_: vec3<f32>;
var phi_6029_: f32;
var phi_6028_: vec3<f32>;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var phi_5998_: vec3<f32>;
var phi_5999_: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
let _e508 = given.uTime;
poH = 1.6f;
poSin = 0.8387f;
poCos = 0.5446f;
poFar = 0.4f;
let _e511 = given.uTravel;
let _e513 = ((_e508 * 0.07f) + (_e511 * 0.03f));
let _e514 = ice;
phi_5964_ = _e513;
if (_e514 > 0f) {
let _e516 = ice;
phi_5964_ = (_e513 * (1f - _e516));
}
let _e520 = phi_5964_;
let _e523 = given.uOwn[4i];
if (_e523 != 0f) {
let _e525 = abs(_e523);
let _e526 = step(0f, _e523);
let _e528 = mix(0.995f, mix(0.4f, 1.5f, _e526), _e525);
poSin = sin(_e528);
poCos = cos(_e528);
poH = mix(1.6f, mix(0.9f, 1.9f, _e526), _e525);
poFar = mix(0.4f, mix(0.8f, 0.3f, _e526), _e525);
}
let _e535 = poH;
let _e538 = (*p_5)[0u];
let _e540 = (*p_5)[1u];
let _e541 = poCos;
let _e543 = poSin;
let _e546 = (*p_5)[1u];
let _e547 = poSin;
let _e549 = poCos;
let _e553 = normalize(vec3<f32>(_e538, ((_e540 * _e541) - (1.1f * _e543)), ((_e546 * _e547) + (1.1f * _e549))));
rd = _e553;
rd0_ = _e553;
let _e555 = rd[1u];
rd[1u] = min(_e555, -0.05f);
let _e557 = poH;
let _e558 = rd[1u];
let _e560 = (_e557 / -(_e558));
let _e561 = rd;
let _e564 = (vec3<f32>(0f, _e535, 0f) + (_e561 * _e560)).xz;
w_6 = _e564;
let _e568 = given.uRes[1u];
param_43 = _e564;
let _e570 = poRing_f((&param_43));
ring = _e570;
let _e572 = w_6[0u];
let _e576 = w_6[1u];
let _e577 = vec2<f32>((_e572 - (_e520 * 2.2f)), _e576);
param_44 = (_e577 * vec2<f32>(2.2f, 4.5f));
let _e579 = noise_f((&param_44));
let _e583 = vec2<f32>(-(_e520), 0f);
param_45 = (((_e577 * vec2<f32>(5f, 11f)) + vec2<f32>(3f, 3f)) + _e583);
let _e585 = noise_f((&param_45));
let _e587 = (_e579 + (0.5f * _e585));
let _e588 = (_e577 + vec2<f32>(0.03f, 0f));
param_46 = (_e588 * vec2<f32>(2.2f, 4.5f));
let _e590 = noise_f((&param_46));
param_47 = (((_e588 * vec2<f32>(5f, 11f)) + vec2<f32>(3f, 3f)) + _e583);
let _e594 = noise_f((&param_47));
let _e597 = (_e577 + vec2<f32>(0f, 0.03f));
param_48 = (_e597 * vec2<f32>(2.2f, 4.5f));
let _e599 = noise_f((&param_48));
param_49 = (((_e597 * vec2<f32>(5f, 11f)) + vec2<f32>(3f, 3f)) + _e583);
let _e603 = noise_f((&param_49));
let _e611 = given.uHigh;
slope = (((vec2<f32>(((_e590 + (0.5f * _e594)) - _e587), ((_e599 + (0.5f * _e603)) - _e587)) * vec2<f32>(33.333336f, 33.333336f)) * (0.02f + (0.012f * _e611))) + (_e570.xy * 0.5f));
rain = vec3<f32>(0f, 0f, 0f);
let _e618 = wet;
if (_e618 > 0f) {
param_50 = (_e564 * 1.5f);
let _e621 = poRain_f((&param_50));
let _e622 = wet;
let _e623 = (_e621 * _e622);
rain = _e623;
let _e626 = slope;
slope = (_e626 + (_e623.xy * 0.16f));
}
let _e628 = ice;
if (_e628 > 0f) {
let _e630 = slope;
let _e631 = (_e564 * 3f);
param_51 = _e631;
let _e632 = noise_f((&param_51));
param_52 = (_e631 + vec2<f32>(7f, 7f));
let _e634 = noise_f((&param_52));
let _e638 = ice;
slope = mix(_e630, ((vec2<f32>(_e632, _e634) - vec2<f32>(0.5f, 0.5f)) * 0.05f), vec2(_e638));
}
let _e642 = slope[0u];
let _e645 = slope[1u];
let _e648 = normalize(vec3<f32>(-(_e642), 1f, -(_e645)));
let _e649 = rd;
let _e651 = rd[1u];
let _e656 = slope;
let _e660 = (_e564 + ((((_e649.xz / vec2(-(_e651))) * 0.75f) - (_e656 * 1.3f)) * 0.32f));
b_1 = _e660;
param_53 = (_e660 * 40f);
let _e662 = noise_f((&param_53));
let _e665 = (_e660 * 9f);
param_54 = _e665;
let _e666 = noise_f((&param_54));
let _e669 = ((vec3<f32>(0.055f, 0.05f, 0.04f) * (0.5f + _e662)) * (0.6f + (0.6f * _e666)));
let _e670 = pale;
phi_5965_ = _e669;
if (_e670 > 0f) {
let _e674 = given.uKind[2i];
param_55 = (_e660 * 60f);
let _e678 = noise_f((&param_55));
let _e682 = b_1[1u];
param_56 = (_e660 * 1.8f);
let _e685 = noise_f((&param_56));
let _e689 = b_1[0u];
let _e696 = pale;
phi_5965_ = mix(_e669, (mix(vec3<f32>(0.4f, 0.35f, 0.27f), (_e674 * 0.5f), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((0.75f + (0.3f * _e678)) + (0.22f * sin((((_e682 * 22f) + (5f * _e685)) + (_e689 * 3f)))))), vec3(_e696));
}
let _e700 = phi_5965_;
let _e701 = dyed;
phi_5966_ = _e700;
if (_e701 > 0f) {
let _e705 = given.uKind[2i];
param_57 = _e665;
let _e708 = noise_f((&param_57));
let _e712 = dyed;
let _e713 = pale;
phi_5966_ = mix(_e700, (((_e705 * _e705) * 0.2f) * (0.6f + (0.6f * _e708))), vec3((_e712 * (1f - _e713))));
}
let _e719 = phi_5966_;
let _e720 = ink;
phi_5967_ = _e719;
if (_e720 > 0f) {
let _e722 = ink;
phi_5967_ = mix(_e719, vec3<f32>(0.34f, 0.33f, 0.3f), vec3(_e722));
}
let _e726 = phi_5967_;
param_58 = _e726;
param_59 = _e660;
param_60 = 0.17f;
param_61 = 5f;
param_62 = mat2x2<f32>(vec2<f32>(0.62161f, 0.78333f), vec2<f32>(-0.78333f, 0.62161f));
param_63 = vec3<f32>(-0.49629167f, 0.4466625f, 0.7444375f);
let _e727 = poStone_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
param_64 = _e727;
param_65 = _e660;
param_66 = 0.31f;
param_67 = 2f;
param_68 = mat2x2<f32>(vec2<f32>(0.87758f, -0.47943f), vec2<f32>(0.47943f, 0.87758f));
param_69 = vec3<f32>(-0.49629167f, 0.4466625f, 0.7444375f);
let _e728 = poStone_f((&param_64), (&param_65), (&param_66), (&param_67), (&param_68), (&param_69));
param_70 = _e728;
param_71 = _e660;
param_72 = 0.55f;
param_73 = 9f;
param_74 = mat2x2<f32>(vec2<f32>(0.9553f, 0.2955f), vec2<f32>(-0.2955f, 0.9553f));
param_75 = vec3<f32>(-0.49629167f, 0.4466625f, 0.7444375f);
let _e729 = poStone_f((&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
param_76 = ((_e660 * 5f) - vec2<f32>((_e520 * 3f), 0f));
param_77 = (_e508 * 1.6f);
let _e735 = poCaust_f((&param_76), (&param_77));
param_78 = ((_e564 * 0.9f) + vec2<f32>((_e508 * 0.015f), 3f));
let _e740 = noise_f((&param_78));
param_79 = ((_e564 * 3.1f) - vec2<f32>((_e508 * 0.02f), 0f));
let _e746 = noise_f((&param_79));
let _e749 = smoothstep(0.3f, 0.7f, ((_e740 * 0.7f) + (0.3f * _e746)));
param_80 = _e564;
let _e750 = poUV_f((&param_80));
param_81 = _e750;
let _e751 = piece_f((&param_81));
pc_1 = _e751;
let _e754 = pc_1[3u];
let _e757 = (_e751.xyz / vec3(max(_e754, 0.02f)));
let _e761 = given.uLevel;
let _e762 = (0.5f * _e761);
let _e767 = (0.3f + (0.7f * _e749));
let _e772 = pc_1[3u];
let _e778 = slope;
let _e781 = (_e564 + (vec2<f32>(0.09f, -0.07f) + (_e778 * 0.5f)));
param_82 = _e781;
param_83 = 0.6f;
param_84 = 1f;
param_85 = _e520;
let _e782 = poCarried_f((&param_82), (&param_83), (&param_84), (&param_85));
let _e784 = (_e520 * 1.25f);
param_86 = _e781;
param_87 = 0.37f;
param_88 = 4f;
param_89 = _e784;
let _e785 = poCarried_f((&param_86), (&param_87), (&param_88), (&param_89));
let _e790 = (((((vec3<f32>(1f, 0.86f, 0.62f) * mix(0.16f, 1f, _e749)) * (0.45f + _e762)) * (0.5f + ((3.4f * _e735) * _e767))) + (((_e757 * _e757) * _e772) * (1.2f + (3f * _e735)))) * (1f - (0.72f * max(smoothstep(-0.05f, 0.12f, _e782), smoothstep(-0.05f, 0.12f, _e785)))));
let _e791 = day;
phi_5973_ = _e790;
if (_e791 > 0f) {
let _e795 = day;
phi_5973_ = mix(_e790, ((_e790 * 0.8f) + vec3<f32>(1.5f, 1.48f, 1.4f)), vec3(_e795));
}
let _e799 = phi_5973_;
let _e800 = night;
phi_5974_ = _e799;
if (_e800 > 0f) {
let _e802 = night;
phi_5974_ = (_e799 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.3f, 0.45f, 0.75f), vec3(_e802)));
}
let _e807 = phi_5974_;
let _e808 = ink;
phi_5978_ = _e807;
if (_e808 > 0f) {
let _e812 = pc_1[3u];
let _e816 = ink;
phi_5978_ = mix(_e807, (vec3((1.6f + _e762)) + ((_e757 * _e812) * 0.6f)), vec3(_e816));
}
let _e820 = phi_5978_;
let _e821 = bare;
phi_5980_ = _e820;
phi_5979_ = _e729;
if (_e821 > 0f) {
let _e826 = vec2<f32>(0f, mix(1f, 0.1f, max(_e523, 0f)));
param_90 = (_e660 + vec2<f32>(-0.07f, 0.1f));
param_91 = 0.72f;
param_92 = _e826;
let _e827 = poCarp_f((&param_90), (&param_91), (&param_92), (&param_93));
let _e829 = bare;
let _e833 = slope;
param_94 = (_e660 + (_e833 * 0.1f));
param_95 = 0.72f;
param_96 = _e826;
let _e836 = poCarp_f((&param_94), (&param_95), (&param_96), (&param_97));
let _e837 = param_97;
let _e839 = bare;
let _e843 = night;
let _e848 = bare;
phi_5980_ = mix(_e820, max(_e820, vec3((0.5f - (0.2f * _e843)))), vec3((_e836 * _e848)));
phi_5979_ = mix((_e729 * (1f - ((0.6f * _e827) * _e829))), (_e837 * 0.55f), vec3((_e836 * _e839)));
}
let _e853 = phi_5980_;
let _e855 = phi_5979_;
let _e858 = (((_e855 * _e853) * vec3<f32>(0.8f, 1f, 0.9f)) + vec3<f32>(0f, 0.012f, 0.012f));
let _e859 = black;
phi_5984_ = _e858;
if (_e859 > 0f) {
let _e861 = black;
phi_5984_ = (_e858 * (1f - (0.9f * _e861)));
}
let _e866 = phi_5984_;
let _e867 = rd;
let _e874 = (0.02f + (0.98f * pow((1f - clamp(dot(-(_e867), _e648), 0f, 1f)), 5f)));
let _e875 = reflect(_e867, _e648);
let _e876 = black;
phi_5981_ = _e874;
if (_e876 > 0f) {
let _e880 = black;
phi_5981_ = mix(_e874, (0.5f + (0.5f * _e874)), _e880);
}
let _e883 = phi_5981_;
let _e884 = day;
phi_5985_ = _e883;
if (_e884 > 0f) {
let _e888 = day;
phi_5985_ = mix(_e883, (0.12f + (0.88f * _e883)), _e888);
}
let _e891 = phi_5985_;
let _e895 = mix(_e866, mix(vec3<f32>(0.01f, 0.03f, 0.02f), vec3<f32>(0.1f, 0.16f, 0.22f), vec3(_e749)), vec3(_e891));
let _e896 = black;
let _e897 = (_e896 > 0f);
phi_4733_ = _e897;
if !(_e897) {
let _e901 = given.uOwn[2i];
phi_4733_ = (_e901 != 0f);
}
let _e904 = phi_4733_;
phi_4740_ = _e904;
if !(_e904) {
phi_4740_ = (_e523 < 0f);
}
let _e908 = phi_4740_;
phi_5990_ = _e895;
if _e908 {
r_2 = _e875;
let _e910 = r_2[1u];
r_2[1u] = abs(_e910);
let _e912 = r_2;
param_98 = _e912;
let _e913 = poSky_f((&param_98));
let _e914 = black;
let _e917 = given.uOwn[2i];
phi_5990_ = mix(_e895, _e913, vec3((_e891 * max(max(_e914, abs(_e917)), max(-(_e523), 0f)))));
}
let _e927 = phi_5990_;
let _e928 = wet;
phi_5995_ = _e927;
if (_e928 > 0f) {
let _e931 = rain[2u];
phi_5995_ = (_e927 + ((vec3<f32>(0.4f, 0.44f, 0.48f) * _e931) * 0.7f));
}
let _e936 = phi_5995_;
let _e939 = pow(clamp(dot(_e875, vec3<f32>(-0.49629167f, 0.4466625f, 0.7444375f)), 0f, 1f), 180f);
let _e942 = given.uOwn[2i];
phi_5991_ = _e939;
if (_e942 != 0f) {
phi_5991_ = (_e939 * (1f - (0.7f * abs(_e942))));
}
let _e949 = phi_5991_;
let _e950 = ice;
phi_5992_ = _e949;
if (_e950 > 0f) {
let _e952 = ice;
phi_5992_ = (_e949 * (1f - _e952));
}
let _e956 = phi_5992_;
let _e964 = ring[2u];
phi_5997_ = ((_e936 + (((vec3<f32>(1f, 0.92f, 0.8f) * _e956) * (0.2f + (1.2f * _e611))) * _e767)) + ((vec3<f32>(0.8f, 0.9f, 1f) * max(_e964, 0f)) * 0.15f));
phi_5996_ = 0i;
loop {
let _e970 = phi_5997_;
let _e972 = phi_5996_;
local_8 = _e970;
local_9 = _e970;
local_11 = _e970;
if (_e972 < 2i) {
let _e974 = (_e972 == 0i);
if _e974 {
phi_6014_ = _e520;
} else {
phi_6014_ = _e784;
}
let _e978 = phi_6014_;
param_99 = _e564;
param_100 = select(0.37f, 0.6f, _e974);
param_101 = select(4f, 1f, _e974);
param_102 = _e978;
let _e979 = poCarried_f((&param_99), (&param_100), (&param_101), (&param_102));
let _e980 = poR;
let _e984 = smoothstep(0f, ((((1.6f * _e560) / _e568) / max(_e980, 0.001f)) * 1.5f), _e979);
let _e986 = poL[1u];
let _e990 = poL[0u];
let _e991 = poL[1u];
let _e1003 = (smoothstep(0.03f, 0f, abs(_e986)) + (0.5f * smoothstep(0.035f, 0f, (abs((fract((((_e990 - (abs(_e991) * 0.9f)) * 4f) + 0.5f)) - 0.5f)) * 0.25f))));
let _e1005 = poRnd[0u];
let _e1009 = poRnd[0u];
let _e1013 = poRnd[0u];
let _e1017 = poHue;
let _e1018 = poHue;
let _e1021 = poHue;
let _e1024 = poLoud;
let _e1028 = mix(mix(mix(mix(vec3<f32>(0.6f, 0.4f, 0.05f), vec3<f32>(0.6f, 0.2f, 0.04f), vec3(smoothstep(0.2f, 0.5f, _e1005))), vec3<f32>(0.42f, 0.07f, 0.04f), vec3(smoothstep(0.55f, 0.7f, _e1009))), vec3<f32>(0.17f, 0.3f, 0.05f), vec3(smoothstep(0.8f, 0.86f, _e1013))), (((_e1017 * _e1018) * 0.9f) + (_e1021 * 0.25f)), vec3(clamp((_e1024 * 0.75f), 0f, 1f)));
let _e1029 = poL[1u];
let _e1032 = poRnd[1u];
let _e1037 = poL[0u];
let _e1040 = dyed;
phi_6015_ = _e1028;
if (_e1040 > 0f) {
let _e1044 = given.uKind[1i];
let _e1047 = given.uKind[3i];
let _e1048 = poRnd[0u];
let _e1051 = poRnd[0u];
let _e1057 = dyed;
let _e1058 = poLoud;
phi_6015_ = mix(_e1028, (mix(_e1044, _e1047, vec3(_e1048)) * (vec3<f32>(0.15f, 0.15f, 0.15f) + (mix(_e1044, _e1047, vec3(_e1051)) * 0.6f))), vec3((_e1057 * (1f - clamp(_e1058, 0f, 1f)))));
}
let _e1065 = phi_6015_;
let _e1073 = poLoud;
let _e1082 = poL[1u];
let _e1084 = poL[0u];
let _e1092 = ((((((_e1065 * ((0.75f + ((0.9f * _e1029) * sign((_e1032 - 0.5f)))) + (0.25f * _e1037))) * mix(0.35f, 1f, _e749)) * (1f - (0.5f * _e1003))) * ((0.7f + _e762) + (0.7f * _e1073))) * (0.55f + (0.45f * smoothstep(0f, 0.14f, _e979)))) + (((vec3<f32>(0.096f, 0.104f, 0.112f) * _e749) * smoothstep(0.1f, 0f, abs(((_e1082 - 0.16f) - (0.1f * _e1084))))) * smoothstep(0.02f, 0.1f, _e979)));
let _e1093 = day;
phi_6016_ = _e1092;
if (_e1093 > 0f) {
let _e1095 = day;
phi_6016_ = (_e1092 * (1f + (0.9f * _e1095)));
}
let _e1100 = phi_6016_;
let _e1101 = night;
phi_6017_ = _e1100;
if (_e1101 > 0f) {
let _e1103 = night;
phi_6017_ = (_e1100 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.55f, 0.85f), vec3(_e1103)));
}
let _e1108 = phi_6017_;
let _e1109 = ink;
phi_6029_ = _e984;
phi_6028_ = _e1108;
if (_e1109 > 0f) {
let _e1113 = ink;
let _e1121 = ink;
phi_6029_ = (_e984 * mix(1f, clamp(((smoothstep(0.07f, 0.03f, _e979) + (0.7f * _e1003)) + 0.1f), 0f, 1f), _e1121));
phi_6028_ = mix(_e1108, ((_e1065 * _e1065) * 0.2f), vec3(_e1113));
}
let _e1125 = phi_6029_;
let _e1127 = phi_6028_;
local_10 = mix(_e970, _e1127, vec3(_e1125));
continue;
} else {
break;
}
continuing {
let _e1233 = local_10;
phi_5997_ = _e1233;
phi_5996_ = (_e972 + 1i);
}
}
let _e1131 = ice;
let _e1245 = local_11;
phi_5998_ = _e1245;
if (_e1131 > 0f) {
param_103 = (_e564 * 1.8f);
let _e1134 = poIce_f((&param_103));
f_1 = _e1134;
let _e1136 = f_1[0u];
let _e1140 = day;
let _e1143 = night;
let _e1146 = ((mix(vec3<f32>(0.1f, 0.17f, 0.2f), vec3<f32>(0.62f, 0.7f, 0.76f), vec3((_e1136 * 0.85f))) * mix(1f, 1.35f, _e1140)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.22f, 0.32f, 0.5f), vec3(_e1143)));
let _e1149 = given.uKind[1i];
let _e1153 = f_1[0u];
let _e1158 = local_8;
let _e1160 = f_1[0u];
let _e1164 = f_1[0u];
let _e1169 = ice;
let _e1173 = local_9;
let _e1177 = given.uKind[3i];
let _e1181 = f_1[1u];
let _e1183 = ice;
let _e1187 = ring[2u];
let _e1192 = night;
phi_5998_ = (mix(_e1173, (((_e1158 * 0.8f) * (1f - (0.85f * _e1160))) + (mix(_e1146, mix(_e1146, ((_e1149 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((1f - _e1153))) * (0.22f + (0.78f * _e1164)))), vec3((_e1169 * 0.92f))) + (((((vec3<f32>(0.5f, 0.6f, 0.65f) + (_e1177 * 0.3f)) * _e1181) * _e1183) * ((0.25f + (0.2f * _e761)) + (2.5f * max(_e1187, 0f)))) * mix(1f, 0.4f, _e1192)));
}
let _e1197 = phi_5998_;
phi_5999_ = _e1197;
if (_e523 < 0f) {
r_3 = _e553;
let _e1200 = r_3[1u];
r_3[1u] = max(_e1200, 0f);
let _e1202 = r_3;
param_104 = _e1202;
let _e1203 = poSky_f((&param_104));
let _e1205 = rd0_[1u];
phi_5999_ = mix(_e1197, _e1203, vec3((smoothstep(-0.06f, -0.045f, _e1205) * -(_e523))));
}
let _e1212 = phi_5999_;
return _e1212;
}
fn poLeaf_f(w_7: ptr<function, vec2<f32>>, cell_2: ptr<function, f32>, seed_2: ptr<function, f32>, turned_1: ptr<function, mat2x2<f32>>, push: ptr<function, vec2<f32>>) -> f32 {
var h_3: vec2<f32>;
var param_105: vec2<f32>;
var gf: vec2<f32>;
var pc_2: vec4<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var l_2: vec2<f32>;
var param_108: f32;
var phi_5856_: f32;
var phi_5857_: f32;
var phi_5858_: f32;
var phi_5859_: f32;
var phi_5861_: f32;
var phi_5865_: f32;
let _e446 = poM;
let _e447 = (*cell_2);
(*cell_2) = (_e447 / _e446);
let _e449 = (*turned_1);
let _e450 = (*w_7);
(*w_7) = (_e449 * _e450);
let _e452 = (*turned_1);
let _e453 = (*push);
(*push) = (_e452 * _e453);
let _e455 = (*w_7);
let _e456 = poDrift;
let _e458 = (*cell_2);
let _e460 = ((_e455 + _e456) / vec2(_e458));
let _e461 = floor(_e460);
let _e462 = (*seed_2);
param_105 = (_e461 + vec2(_e462));
let _e465 = hash22_f((&param_105));
h_3 = _e465;
gf = abs((fract(_e460) - vec2<f32>(0.5f, 0.5f)));
let _e470 = gf[0u];
let _e472 = gf[1u];
poWin = smoothstep(0.5f, 0.25f, max(_e470, _e472));
let _e479 = (*cell_2);
let _e481 = poDrift;
let _e482 = ((((_e461 + vec2<f32>(0.5f, 0.5f)) + ((_e465 - vec2<f32>(0.5f, 0.5f)) * 0.22f)) * _e479) - _e481);
let _e483 = (*turned_1);
param_106 = (_e482 * _e483);
let _e485 = poUV_f((&param_106));
param_107 = _e485;
let _e486 = piece_f((&param_107));
pc_2 = _e486;
let _e488 = pc_2[3u];
let _e490 = h_3[1u];
let _e493 = h_3[0u];
let _e497 = (*cell_2);
let _e501 = (_e497 * max((step(0.62f, _e490) * (0.18f + (0.12f * _e493))), (0.36f * smoothstep(0.02f, 0.5f, _e488))));
let _e504 = given.uOwn[7i];
phi_5856_ = _e501;
if (_e504 > 0f) {
let _e506 = (*cell_2);
let _e507 = h_3[0u];
let _e511 = h_3[1u];
phi_5856_ = max(_e501, ((_e506 * (0.28f + (0.2f * _e507))) * smoothstep(0f, 0.25f, (_e504 - ((0.75f * _e511) * (1f - _e504))))));
}
let _e520 = phi_5856_;
let _e521 = bare;
phi_5857_ = _e520;
if (_e521 > 0f) {
let _e523 = h_3[0u];
let _e525 = h_3[1u];
let _e529 = h_3[1u];
let _e533 = bare;
phi_5857_ = (_e520 * mix(1f, (smoothstep(0.62f, 0.72f, fract(((_e523 * 13.7f) + _e525))) * (0.75f + (0.25f * _e529))), _e533));
}
let _e537 = phi_5857_;
let _e540 = given.uOwn[1i];
let _e541 = (_e540 != 0f);
phi_5858_ = _e537;
if _e541 {
let _e543 = (*cell_2);
phi_5858_ = mix(_e537, min((_e537 * 1.25f), (0.33f * _e543)), abs(_e540));
}
let _e549 = phi_5858_;
let _e550 = (*w_7);
let _e552 = (*push);
let _e553 = h_3[0u];
let _e556 = ((_e550 - _e482) - (_e552 * (0.5f + _e553)));
l_2 = _e556;
let _e557 = h_3[0u];
let _e560 = given.uTime;
let _e562 = h_3[1u];
param_108 = ((_e560 * 0.11f) + (_e562 * 20f));
let _e565 = poSin_f((&param_108));
let _e569 = l_2[1u];
let _e571 = l_2[0u];
let _e574 = ((atan2(_e569, _e571) - ((_e557 * 30f) + (0.2f * _e565))) + 3.1415927f);
let _e579 = ((_e574 - (floor((_e574 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
let _e580 = length(_e556);
let _e582 = h_3[0u];
let _e588 = (_e549 * (1f + (0.035f * sin(((_e579 * 5f) + (_e582 * 20f))))));
phi_5859_ = _e588;
if (_e540 < 0f) {
phi_5859_ = (_e588 * mix(1f, (0.55f + (0.65f * (1f - abs(sin((_e579 * 2.5f)))))), -(_e540)));
}
let _e600 = phi_5859_;
poL = _e556;
poA = _e579;
poR = _e600;
poLoud = _e488;
let _e602 = pc_2[3u];
poHue = (_e486.xyz / vec3(max(_e602, 0.02f)));
poRnd = _e465;
let _e609 = max(_e600, 0.001f);
let _e615 = min((1f - (_e580 / _e600)), (((((abs(_e579) - 0.13f) * _e580) / _e609) * 2.5f) + 0.03f));
phi_5861_ = _e615;
if _e541 {
phi_5861_ = mix(_e615, (1f - (_e580 / _e609)), abs(_e540));
}
let _e621 = phi_5861_;
phi_5865_ = _e621;
if (_e540 > 0f) {
let _e627 = ((_e580 * cos(_e579)) / ((_e600 * 1.25f) + 0.0001f));
let _e631 = ((_e580 * sin(_e579)) / (_e600 + 0.0001f));
let _e641 = h_3[0u];
poA = mix(_e579, (((_e631 * 3f) - (_e627 * sign(_e631))) * 1.2f), _e540);
phi_5865_ = mix(_e621, ((((0.36f * clamp((1f - (_e627 * _e627)), 0f, 1f)) * (1f + (0.3f * _e627))) - abs((_e631 + (((0.12f * _e627) * _e627) * sign((_e641 - 0.5f)))))) * 2.7777777f), _e540);
}
let _e657 = phi_5865_;
return select(_e657, -1f, (_e549 < 0.01f));
}
fn poWave_f(w_8: ptr<function, vec2<f32>>, t_1: ptr<function, f32>) -> f32 {
var param_109: vec2<f32>;
var param_110: vec2<f32>;
let _e437 = (*w_8);
let _e439 = (*t_1);
let _e441 = (*t_1);
param_109 = ((_e437 * 0.9f) + vec2<f32>((_e439 * 0.12f), (_e441 * 0.07f)));
let _e445 = noise_f((&param_109));
let _e446 = (*w_8);
let _e448 = (*t_1);
let _e450 = (*t_1);
param_110 = (((_e446 * 2.3f) - vec2<f32>((_e448 * 0.1f), (_e450 * -0.15f))) + vec2<f32>(7f, 7f));
let _e456 = noise_f((&param_110));
return (_e445 + (0.4f * _e456));
}
fn poLilies_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var rd_1: vec3<f32>;
var rd0_1: vec3<f32>;
var w_9: vec2<f32>;
var ring_1: vec3<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var param_113: f32;
var slope_1: vec2<f32>;
var param_114: vec2<f32>;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var rain_1: vec3<f32>;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var refl: vec3<f32>;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec2<f32>;
var param_131: vec3<f32>;
var param_132: vec2<f32>;
var param_133: f32;
var param_134: vec2<f32>;
var param_135: vec3<f32>;
var fd: vec2<f32>;
var fl: vec2<f32>;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: mat2x2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: f32;
var param_143: f32;
var param_144: mat2x2<f32>;
var param_145: vec2<f32>;
var fg: vec2<f32>;
var param_146: vec2<f32>;
var param_147: vec2<f32>;
var r2_: vec3<f32>;
var param_148: vec2<f32>;
var param_149: f32;
var param_150: f32;
var param_151: mat2x2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: mat2x2<f32>;
var param_157: vec2<f32>;
var rv: vec2<f32>;
var u: vec2<f32>;
var f_2: vec2<f32>;
var param_158: vec2<f32>;
var phi_5866_: f32;
var phi_5867_: f32;
var phi_5890_: f32;
var phi_5868_: vec3<f32>;
var phi_5869_: f32;
var phi_5870_: vec3<f32>;
var phi_5872_: vec3<f32>;
var phi_5873_: vec3<f32>;
var phi_5874_: vec3<f32>;
var phi_5875_: vec3<f32>;
var phi_5876_: vec3<f32>;
var phi_5891_: f32;
var phi_5895_: f32;
var phi_5896_: vec3<f32>;
var phi_5899_: vec3<f32>;
var phi_5898_: vec3<f32>;
var phi_5897_: i32;
var phi_5901_: f32;
var phi_5902_: vec3<f32>;
var phi_5903_: vec3<f32>;
var phi_5904_: vec3<f32>;
var phi_5914_: f32;
var phi_5913_: vec3<f32>;
var phi_5915_: f32;
var phi_5916_: f32;
var phi_5917_: f32;
var phi_5922_: vec3<f32>;
var phi_5921_: i32;
var phi_5932_: f32;
var phi_5933_: f32;
var phi_5940_: f32;
var phi_5938_: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var phi_5900_: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
let _e497 = given.uTime;
poH = 2f;
poSin = 0.5646f;
poCos = 0.8253f;
poFar = 1f;
let _e499 = given.uTravel;
poDrift = vec2<f32>((_e499 * 0.012f), (_e499 * 0.006f));
let _e503 = ice;
if (_e503 > 0f) {
let _e505 = ice;
let _e507 = poDrift;
poDrift = (_e507 * (1f - _e505));
}
let _e511 = given.uOwn[4i];
if (_e511 != 0f) {
let _e513 = abs(_e511);
let _e514 = step(0f, _e511);
let _e516 = mix(0.6f, mix(0.385f, 1.5f, _e514), _e513);
poSin = sin(_e516);
poCos = cos(_e516);
poH = mix(2f, mix(1.25f, 2.6f, _e514), _e513);
poFar = mix(1f, mix(0.9f, 0.35f, _e514), _e513);
}
let _e523 = poH;
let _e526 = (*p_6)[0u];
let _e528 = (*p_6)[1u];
let _e529 = poCos;
let _e531 = poSin;
let _e534 = (*p_6)[1u];
let _e535 = poSin;
let _e537 = poCos;
let _e541 = normalize(vec3<f32>(_e526, ((_e528 * _e529) - (1.1f * _e531)), ((_e534 * _e535) + (1.1f * _e537))));
rd_1 = _e541;
rd0_1 = _e541;
let _e543 = rd_1[1u];
rd_1[1u] = min(_e543, -0.03f);
let _e545 = poH;
let _e546 = rd_1[1u];
let _e548 = (_e545 / -(_e546));
let _e549 = rd_1;
let _e552 = (vec3<f32>(0f, _e523, 0f) + (_e549 * _e548)).xz;
w_9 = _e552;
let _e556 = given.uRes[1u];
let _e557 = ((1.6f * _e548) / _e556);
param_111 = _e552;
let _e558 = poRing_f((&param_111));
ring_1 = _e558;
param_112 = _e552;
param_113 = _e497;
let _e559 = poWave_f((&param_112), (&param_113));
param_114 = (_e552 + vec2<f32>(0.08f, 0f));
param_115 = _e497;
let _e561 = poWave_f((&param_114), (&param_115));
param_116 = (_e552 + vec2<f32>(0f, 0.08f));
param_117 = _e497;
let _e564 = poWave_f((&param_116), (&param_117));
let _e573 = _e558.xy;
let _e577 = w_9[0u];
let _e584 = w_9[1u];
let _e595 = given.uHigh;
slope_1 = (((((vec2<f32>((_e561 - _e559), (_e564 - _e559)) * vec2<f32>(12.5f, 12.5f)) * 0.035f) / vec2((1f + (0.12f * _e548)))) + (_e573 * 0.5f)) + ((vec2<f32>(cos((((_e577 * 13f) + (3f * _e559)) + (_e497 * 0.6f))), cos((((_e584 * 17f) - (2f * _e559)) - (_e497 * 0.45f)))) * 0.012f) * (0.2f + _e595)));
rain_1 = vec3<f32>(0f, 0f, 0f);
let _e599 = wet;
if (_e599 > 0f) {
param_118 = _e552;
let _e601 = poRain_f((&param_118));
let _e602 = wet;
let _e603 = (_e601 * _e602);
rain_1 = _e603;
let _e610 = slope_1;
slope_1 = (_e610 + ((_e603.xy * 0.55f) / vec2((1f + (0.1f * _e548)))));
}
let _e612 = night;
if (_e612 > 0f) {
let _e614 = (_e552 * 7f);
param_119 = (_e614 + vec2((_e497 * 0.3f)));
let _e618 = noise_f((&param_119));
param_120 = ((_e614 + vec2<f32>(9f, 9f)) - vec2((_e497 * 0.25f)));
let _e623 = noise_f((&param_120));
let _e627 = night;
let _e629 = slope_1;
slope_1 = (_e629 + (((vec2<f32>(_e618, _e623) - vec2<f32>(0.5f, 0.5f)) * 0.05f) * _e627));
}
let _e631 = ice;
if (_e631 > 0f) {
let _e633 = slope_1;
let _e634 = (_e552 * 3f);
param_121 = _e634;
let _e635 = noise_f((&param_121));
param_122 = (_e634 + vec2<f32>(7f, 7f));
let _e637 = noise_f((&param_122));
let _e641 = ice;
slope_1 = mix(_e633, ((vec2<f32>(_e635, _e637) - vec2<f32>(0.5f, 0.5f)) * 0.05f), vec2(_e641));
}
let _e645 = slope_1[0u];
let _e648 = slope_1[1u];
let _e651 = normalize(vec3<f32>(-(_e645), 1f, -(_e648)));
let _e652 = rd_1;
let _e656 = (1f - clamp(dot(-(_e652), _e651), 0f, 1f));
let _e659 = (0.04f + (0.96f * pow(_e656, 2.2f)));
let _e660 = black;
phi_5866_ = _e659;
if (_e660 > 0f) {
let _e664 = black;
phi_5866_ = mix(_e659, (0.35f + (0.65f * _e659)), _e664);
}
let _e667 = phi_5866_;
let _e668 = pale;
phi_5867_ = _e667;
if (_e668 > 0f) {
let _e670 = pale;
phi_5867_ = (_e667 * (1f - (0.45f * _e670)));
}
let _e675 = phi_5867_;
let _e676 = day;
phi_5890_ = _e675;
if (_e676 > 0f) {
let _e680 = day;
phi_5890_ = mix(_e675, (0.07f + (0.93f * _e675)), _e680);
}
let _e683 = phi_5890_;
let _e684 = rd_1;
refl = reflect(_e684, _e651);
let _e687 = refl[1u];
refl[1u] = abs(_e687);
let _e690 = rd0_1[1u];
let _e691 = step(-0.03f, _e690);
if (_e691 > 0.5f) {
let _e694 = rd0_1[0u];
let _e695 = rd0_1[1u];
let _e698 = rd0_1[2u];
phi_5868_ = vec3<f32>(_e694, max(_e695, 0f), _e698);
} else {
let _e700 = refl;
phi_5868_ = _e700;
}
let _e702 = phi_5868_;
param_123 = _e702;
let _e703 = poSky_f((&param_123));
let _e704 = w_9[1u];
let _e708 = (0.2f + (0.3f * max((_e704 - 1f), 0f)));
let _e709 = pale;
phi_5869_ = _e708;
if (_e709 > 0f) {
let _e711 = w_9[1u];
let _e716 = pale;
phi_5869_ = mix(_e708, (0.55f + (0.1f * max((_e711 - 1f), 0f))), _e716);
}
let _e719 = phi_5869_;
let _e720 = rd_1;
let _e722 = rd_1[1u];
let _e727 = slope_1;
let _e733 = poDrift;
let _e734 = ((_e552 + ((((_e720.xz / vec2(-(_e722))) * 0.75f) - (_e727 * 3f)) * min(_e719, 1.5f))) + _e733);
param_124 = (_e734 * 5f);
let _e736 = noise_f((&param_124));
param_125 = (_e734 * 17f);
let _e739 = noise_f((&param_125));
let _e741 = ((_e736 * 0.6f) + (_e739 * 0.4f));
param_126 = (_e734 * 2.2f);
param_127 = _e497;
let _e743 = poCaust_f((&param_126), (&param_127));
let _e745 = given.uLevel;
let _e748 = (_e743 * (0.35f + (0.9f * _e745)));
let _e755 = -(_e719);
let _e761 = (1f - exp((_e719 * -0.9f)));
let _e763 = ((((vec3<f32>(0.2f, 0.13f, 0.05f) * (0.5f + (0.7f * _e741))) * (0.25f + (2.2f * _e748))) * exp((vec3<f32>(3.6f, 1.9f, 2.6f) * _e755))) + (vec3<f32>(0.002f, 0.012f, 0.012f) * _e761));
let _e764 = dyed;
phi_5870_ = _e763;
if (_e764 > 0f) {
let _e768 = given.uKind[2i];
let _e783 = given.uKind[0i];
let _e787 = dyed;
let _e788 = pale;
phi_5870_ = mix(_e763, (((((_e768 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e768 * 0.6f))) * (0.4f + (0.6f * _e741))) * (0.12f + (0.6f * _e748))) * exp((_e719 * -1.2f))) + ((_e783 * _e783) * 0.05f)), vec3((_e787 * (1f - _e788))));
}
let _e794 = phi_5870_;
let _e795 = pale;
phi_5872_ = _e794;
if (_e795 > 0f) {
let _e799 = given.uKind[2i];
let _e807 = day;
let _e811 = night;
let _e820 = given.uKind[0i];
let _e825 = day;
let _e828 = night;
let _e833 = pale;
phi_5872_ = mix(_e794, (((((mix(vec3<f32>(0.62f, 0.55f, 0.4f), (_e799 * 0.75f), vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.72f + (0.4f * _e741))) * ((0.5f + (1.5f * _e748)) + (0.5f * _e807))) * (1f - (0.6f * _e811))) * exp((vec3<f32>(1.5f, 0.42f, 0.34f) * _e755))) + ((mix(vec3<f32>(0.02f, 0.2f, 0.2f), ((_e820 * _e820) * 0.5f), vec3<f32>(0.5f, 0.5f, 0.5f)) * _e761) * ((0.6f + (0.4f * _e825)) - (0.5f * _e828)))), vec3(_e833));
}
let _e837 = phi_5872_;
let _e838 = day;
phi_5873_ = _e837;
if (_e838 > 0f) {
let _e840 = day;
let _e842 = pale;
phi_5873_ = (_e837 * (1f + ((1.2f * _e840) * (1f - _e842))));
}
let _e848 = phi_5873_;
let _e849 = black;
phi_5874_ = _e848;
if (_e849 > 0f) {
let _e851 = black;
phi_5874_ = (_e848 * (1f - (0.94f * _e851)));
}
let _e856 = phi_5874_;
let _e857 = night;
phi_5875_ = _e856;
if (_e857 > 0f) {
let _e859 = night;
phi_5875_ = (_e856 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.4f, 0.6f), vec3(_e859)));
}
let _e864 = phi_5875_;
let _e865 = bare;
phi_5876_ = _e864;
if (_e865 > 0f) {
let _e867 = slope_1;
let _e869 = (_e552 + (_e867 * 0.5f));
let _e872 = vec2<f32>(0f, mix(3.3f, 0.4f, max(_e511, 0f)));
param_128 = (_e869 + vec2<f32>(-0.1f, 0.16f));
param_129 = 1.15f;
param_130 = _e872;
let _e874 = poCarp_f((&param_128), (&param_129), (&param_130), (&param_131));
let _e876 = bare;
param_132 = _e869;
param_133 = 1.15f;
param_134 = _e872;
let _e880 = poCarp_f((&param_132), (&param_133), (&param_134), (&param_135));
let _e881 = param_135;
let _e887 = day;
let _e891 = night;
let _e895 = bare;
let _e898 = max((_e548 - 4f), 0f);
phi_5876_ = mix((_e864 * (1f - ((0.55f * _e874) * _e876))), ((_e881 * (((0.3f + (_e745 * 0.3f)) + (0.35f * _e748)) + (0.35f * _e887))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.45f, 0.6f, 0.9f), vec3(_e891))), vec3(((_e880 * _e895) * exp((_e898 * -0.15f)))));
}
let _e906 = phi_5876_;
let _e907 = (_e497 * 0.06f);
let _e911 = ((_e497 * 0.045f) + 1f);
let _e921 = normalize(vec2<f32>((0.132f * cos(_e907)), (0.0585f * cos(_e911))));
fd = _e921;
let _e922 = (_e552 - vec2<f32>((2.2f * sin(_e907)), (3.2f + (1.3f * sin(_e911)))));
let _e925 = fd[1u];
let _e928 = fd[0u];
fl = vec2<f32>(dot(_e922, _e921), dot(_e922, vec2<f32>(-(_e925), _e928)));
let _e933 = fl[0u];
let _e939 = fl[0u];
let _e943 = fl[1u];
fl[1u] = (_e943 + ((0.05f * sin(((_e933 * 6f) - (_e497 * 2.2f)))) * smoothstep(0.2f, -0.5f, _e939)));
let _e945 = fl[0u];
let _e947 = fl[1u];
let _e949 = fl[0u];
let _e952 = fl[0u];
let _e961 = bare;
let _e968 = slope_1;
let _e971 = (_e552 + ((vec2<f32>(0.07f, 0.1f) * min(_e719, 1f)) + (_e968 * 0.6f)));
let _e972 = (_e573 * 0.2f);
param_136 = _e971;
param_137 = 0.78f;
param_138 = 3f;
param_139 = mat2x2<f32>(vec2<f32>(0.87758f, -0.47943f), vec2<f32>(0.47943f, 0.87758f));
param_140 = _e972;
let _e973 = poLeaf_f((&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
param_141 = _e971;
param_142 = 0.5f;
param_143 = 11f;
param_144 = mat2x2<f32>(vec2<f32>(0.62161f, 0.78333f), vec2<f32>(-0.78333f, 0.62161f));
param_145 = _e972;
let _e976 = poLeaf_f((&param_141), (&param_142), (&param_143), (&param_144), (&param_145));
let _e983 = mix(((_e906 * (1f - ((0.75f * smoothstep(1.3f, 0.3f, length((vec2<f32>((_e945 * 0.3f), _e947) / vec2((((0.11f * smoothstep(-0.62f, 0.1f, _e949)) * smoothstep(0.42f, 0.1f, _e952)) + 0.001f)))))) * (1f - _e961)))) * (1f - (0.7f * max(max(0f, smoothstep(-0.05f, 0.15f, _e973)), smoothstep(-0.05f, 0.15f, _e976))))), _e703, vec3(_e683));
param_146 = ((_e552 * vec2<f32>(21f, 9f)) + vec2<f32>((_e497 * 0.35f), 0f));
let _e988 = noise_f((&param_146));
param_147 = ((_e552 * vec2<f32>(17f, 8f)) + vec2<f32>(5f, (_e497 * -0.3f)));
let _e994 = noise_f((&param_147));
fg = (vec2<f32>(_e988, _e994) - vec2<f32>(0.5f, 0.5f));
let _e998 = fg[0u];
let _e1000 = fg[1u];
let _e1007 = rd_1;
r2_ = reflect(_e1007, normalize((_e651 + (vec3<f32>(_e998, 0f, _e1000) * (0.1f + (0.22f * _e595))))));
let _e1010 = r2_[1u];
r2_[1u] = abs(_e1010);
let _e1012 = r2_;
let _e1015 = pow(clamp(dot(_e1012, vec3<f32>(-0.37396637f, 0.2627872f, 0.88943356f)), 0f, 1f), 260f);
let _e1018 = given.uOwn[2i];
phi_5891_ = _e1015;
if (_e1018 != 0f) {
phi_5891_ = (_e1015 * (1f - abs(_e1018)));
}
let _e1024 = phi_5891_;
let _e1025 = ice;
phi_5895_ = _e1024;
if (_e1025 > 0f) {
let _e1027 = ice;
phi_5895_ = (_e1024 * (1f - _e1027));
}
let _e1031 = phi_5895_;
let _e1032 = wet;
phi_5896_ = _e983;
if (_e1032 > 0f) {
let _e1036 = rain_1[2u];
phi_5896_ = (_e983 + (((mix(vec3<f32>(0.35f, 0.4f, 0.45f), _e703, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1036) * 1.2f) * exp((_e548 * -0.06f))));
}
let _e1045 = phi_5896_;
let _e1054 = ring_1[2u];
let _e1058 = ((_e1045 + (((vec3<f32>(1f, 0.62f, 0.3f) * _e1031) * (0.35f + (1.3f * _e595))) * (0.5f + _e745))) + ((vec3<f32>(0.9f, 0.95f, 1f) * max(_e1054, 0f)) * 0.12f));
let _e1059 = ink;
phi_5899_ = _e1058;
if (_e1059 > 0f) {
let _e1062 = ring_1[2u];
let _e1066 = rain_1[2u];
let _e1082 = ink;
phi_5899_ = mix(_e1058, ((vec3<f32>(1.45f, 1.4f, 1.28f) * (0.94f + (0.08f * _e741))) * (1f - ((0.4f * smoothstep(0.05f, 0f, abs((fract((((_e559 * 5f) + (_e1062 * 2f)) + _e1066)) - 0.5f)))) * exp((_e548 * -0.12f))))), vec3((_e1082 * 0.95f)));
}
let _e1087 = phi_5899_;
phi_5898_ = _e1087;
phi_5897_ = 0i;
loop {
let _e1089 = phi_5898_;
let _e1091 = phi_5897_;
local_13 = _e1089;
local_14 = _e1089;
local_17 = _e1089;
if (_e1091 < 2i) {
let _e1093 = (_e1091 == 0i);
let _e1094 = select(0.5f, 0.78f, _e1093);
if _e1093 {
param_148 = _e552;
param_149 = _e1094;
param_150 = 3f;
param_151 = mat2x2<f32>(vec2<f32>(0.87758f, -0.47943f), vec2<f32>(0.47943f, 0.87758f));
param_152 = _e972;
let _e1095 = poLeaf_f((&param_148), (&param_149), (&param_150), (&param_151), (&param_152));
phi_5901_ = _e1095;
} else {
param_153 = _e552;
param_154 = _e1094;
param_155 = 11f;
param_156 = mat2x2<f32>(vec2<f32>(0.62161f, 0.78333f), vec2<f32>(-0.78333f, 0.62161f));
param_157 = _e972;
let _e1096 = poLeaf_f((&param_153), (&param_154), (&param_155), (&param_156), (&param_157));
phi_5901_ = _e1096;
}
let _e1098 = phi_5901_;
let _e1099 = poR;
let _e1103 = smoothstep(0f, ((_e557 / max(_e1099, 0.01f)) * 1.5f), _e1098);
let _e1104 = (1f - _e1098);
let _e1105 = poA;
let _e1112 = poA;
let _e1122 = ((pow(abs(cos((_e1105 * 8f))), 24f) * smoothstep(1f, 0.15f, _e1104)) + ((0.5f * pow(abs(cos(((_e1112 * 24f) + (2f * _e1104)))), 10f)) * smoothstep(0.3f, 0.9f, _e1104)));
let _e1124 = poRnd[0u];
let _e1128 = poRnd[1u];
let _e1134 = poL;
let _e1136 = poR;
let _e1142 = clamp(((dot(_e1134, vec2<f32>(-0.6f, 0.8f)) / max(_e1136, 0.01f)) + (dot(_e573, vec2<f32>(-0.6f, 0.8f)) * 5f)), -1.2f, 1.5f);
let _e1143 = (0.35f * _e1142);
let _e1148 = smoothstep(0.85f, 1f, _e1104);
let _e1160 = poHue;
let _e1161 = poLoud;
let _e1166 = ((((mix(mix(vec3<f32>(0.012f, 0.06f, 0.028f), vec3<f32>(0.05f, 0.13f, 0.03f), vec3(_e1124)), vec3<f32>(0.1f, 0.09f, 0.02f), vec3((smoothstep(0.75f, 1f, (_e1128 * _e1104)) * 0.6f))) * ((0.75f + _e1143) + (0.5f * _e1122))) * (0.7f + (0.5f * _e1148))) + ((_e703 * (0.06f + (0.35f * pow(_e656, 2f)))) * (0.6f + (0.4f * _e1142)))) + (((_e1160 * _e1161) * 0.1f) * (0.4f + _e1122)));
let _e1169 = given.uOwn[1i];
let _e1171 = dyed;
phi_5902_ = _e1166;
if ((_e1169 != 0f) || (_e1171 > 0f)) {
let _e1176 = given.uKind[0i];
let _e1179 = given.uKind[2i];
let _e1180 = poRnd[0u];
let _e1183 = poHue;
let _e1185 = poLoud;
let _e1188 = mix(mix(_e1176, _e1179, vec3(_e1180)), mix(_e1183, _e1176, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(smoothstep(0.02f, 0.4f, _e1185)));
let _e1201 = dyed;
phi_5902_ = mix(_e1166, ((((_e1188 * (vec3<f32>(0.12f, 0.12f, 0.12f) + (_e1188 * 0.6f))) * ((0.5f + _e1143) + (0.4f * _e1122))) * (0.7f + (0.6f * _e1148))) + (_e703 * 0.05f)), vec3(_e1201));
}
let _e1205 = phi_5902_;
let _e1206 = day;
phi_5903_ = _e1205;
if (_e1206 > 0f) {
let _e1208 = day;
phi_5903_ = (_e1205 * (1f + (1.3f * _e1208)));
}
let _e1213 = phi_5903_;
let _e1214 = night;
phi_5904_ = _e1213;
if (_e1214 > 0f) {
let _e1216 = night;
phi_5904_ = (_e1213 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.5f, 0.8f), vec3(_e1216)));
}
let _e1221 = phi_5904_;
let _e1222 = ink;
phi_5914_ = _e1103;
phi_5913_ = _e1221;
if (_e1222 > 0f) {
let _e1224 = poHue;
let _e1225 = poHue;
let _e1228 = poLoud;
let _e1232 = given.uKind[0i];
let _e1236 = ink;
let _e1245 = ink;
phi_5914_ = (_e1103 * mix(1f, clamp(((smoothstep(0.1f, 0.05f, _e1098) + (0.75f * smoothstep(0.3f, 0.8f, _e1122))) + 0.12f), 0f, 1f), _e1245));
phi_5913_ = mix(_e1221, ((((_e1224 * _e1225) * 0.35f) * _e1228) + ((_e1232 * _e1232) * 0.1f)), vec3(_e1236));
}
let _e1249 = phi_5914_;
let _e1251 = phi_5913_;
let _e1254 = poLoud;
let _e1255 = smoothstep(0.3f, 0.75f, _e1254);
let _e1256 = bare;
phi_5915_ = _e1255;
if (_e1256 > 0f) {
let _e1258 = bare;
phi_5915_ = (_e1255 * (1f - _e1258));
}
let _e1262 = phi_5915_;
let _e1263 = ice;
phi_5916_ = _e1262;
if (_e1263 > 0f) {
let _e1265 = ice;
phi_5916_ = (_e1262 * (1f - (0.9f * _e1265)));
}
let _e1270 = phi_5916_;
let _e1271 = (_e1169 < 0f);
phi_5917_ = _e1270;
if _e1271 {
phi_5917_ = (_e1270 * (1f + (0.5f * _e1169)));
}
let _e1276 = phi_5917_;
let _e1277 = poM;
let _e1280 = (((_e1094 / _e1277) * 0.24f) * _e1276);
let _e1281 = poRnd;
let _e1284 = normalize((_e1281 + vec2<f32>(-0.499f, -0.499f)));
rv = _e1284;
let _e1285 = poL;
let _e1286 = poR;
let _e1289 = (_e1285 - (_e1284 * (_e1286 * 0.25f)));
let _e1290 = poHue;
let _e1291 = poHue;
let _e1294 = poHue;
let _e1296 = (((_e1290 * _e1291) * 1.3f) + (_e1294 * 0.2f));
let _e1297 = poHue;
let _e1307 = poWin;
let _e1310 = ink;
let _e1317 = poLoud;
let _e1319 = night;
phi_5922_ = (mix(_e1089, _e1251, vec3(_e1249)) + ((((_e1296 * (((exp(((-(length(_e1289)) / max(_e1280, 0.001f)) * 1.3f)) * _e1276) * _e1307) * (1f - (0.75f * max(abs(_e1169), _e1310))))) * 0.8f) * _e1317) * (1f - (0.6f * _e1319))));
phi_5921_ = 0i;
loop {
let _e1325 = phi_5922_;
let _e1327 = phi_5921_;
local_12 = _e1325;
if (_e1327 < 3i) {
let _e1329 = f32(_e1327);
let _e1333 = (_e1289 - vec2<f32>(0f, ((0.17f * _e1280) * _e1329)));
let _e1337 = length(_e1333);
let _e1338 = max((_e1280 * (1f - (0.27f * _e1329))), 0.001f);
let _e1339 = (_e1337 / _e1338);
let _e1341 = rv[0u];
let _e1343 = rv[1u];
let _e1345 = rv[1u];
let _e1346 = rv[0u];
u = ((mat2x2<f32>(vec2<f32>(_e1341, -(_e1343)), vec2<f32>(_e1345, _e1346)) * _e1333) / vec2(max(_e1337, 0.0001f)));
let _e1355 = u[0u];
let _e1357 = u[0u];
let _e1360 = u[1u];
let _e1362 = u[1u];
let _e1365 = u[0u];
let _e1367 = u[1u];
let _e1369 = u[0u];
let _e1370 = u[0u];
let _e1372 = u[1u];
let _e1373 = u[1u];
let _e1380 = sqrt(abs(select((1f - ((((8f * _e1355) * _e1357) * _e1360) * _e1362)), (((4f * _e1365) * _e1367) * ((_e1369 * _e1370) - (_e1372 * _e1373))), (_e1327 == 1i))));
let _e1382 = sqrt(_e1380);
let _e1384 = (0.38f + ((0.62f * _e1380) * _e1382));
phi_5932_ = _e1384;
if (_e1169 > 0f) {
phi_5932_ = mix(_e1384, (0.16f + ((((0.84f * _e1380) * _e1380) * _e1380) * _e1380)), _e1169);
}
let _e1393 = phi_5932_;
phi_5933_ = _e1393;
if _e1271 {
phi_5933_ = mix(_e1393, (0.72f + (0.25f * _e1382)), -(_e1169));
}
let _e1399 = phi_5933_;
let _e1405 = (smoothstep(_e1399, (_e1399 - ((_e557 * 1.5f) / _e1338)), _e1339) * step(0.001f, _e1280));
let _e1406 = ink;
phi_5940_ = _e1405;
if (_e1406 > 0f) {
let _e1413 = ink;
phi_5940_ = (_e1405 * mix(1f, (0.1f + (0.9f * smoothstep((_e1399 * 0.75f), (_e1399 * 0.9f), _e1339))), _e1413));
}
let _e1417 = phi_5940_;
let _e1430 = poLoud;
let _e1433 = ((mix(_e1296, mix(vec3<f32>(1f, 0.93f, 0.88f), (_e1297 * 1.3f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(clamp((((_e1339 * 1.1f) - 0.15f) + (0.2f * _e1329)), 0f, 1f))) * (0.4f + (0.6f * _e1380))) * ((0.45f + (0.25f * _e1329)) + (0.7f * _e1430)));
let _e1434 = ink;
phi_5938_ = _e1433;
if (_e1434 > 0f) {
let _e1437 = ink;
phi_5938_ = mix(_e1433, (_e1296 * 0.25f), vec3(_e1437));
}
let _e1441 = phi_5938_;
local_16 = mix(_e1325, _e1441, vec3(_e1417));
continue;
} else {
break;
}
continuing {
let _e1578 = local_16;
phi_5922_ = _e1578;
phi_5921_ = (_e1327 + 1i);
}
}
let _e1445 = poLoud;
let _e1449 = (_e1280 * 0.17f);
let _e1461 = local_12;
local_15 = mix(_e1461, (vec3<f32>(1f, 0.6f, 0.1f) * (0.8f + (0.6f * _e1445))), vec3((smoothstep(_e1449, (_e1449 - (_e557 * 1.5f)), length((_e1289 - vec2<f32>(0f, (0.42f * _e1280))))) * step(0.001f, _e1280))));
continue;
} else {
break;
}
continuing {
let _e1565 = local_15;
phi_5898_ = _e1565;
phi_5897_ = (_e1091 + 1i);
}
}
let _e1464 = ice;
let _e1589 = local_17;
phi_5900_ = _e1589;
if (_e1464 > 0f) {
param_158 = _e552;
let _e1466 = poIce_f((&param_158));
f_2 = _e1466;
let _e1468 = max((_e548 - 3f), 0f);
let _e1475 = f_2[0u];
let _e1479 = day;
let _e1482 = night;
let _e1485 = ((mix((vec3<f32>(0.07f, 0.13f, 0.17f) + (_e703 * 0.18f)), vec3<f32>(0.62f, 0.7f, 0.76f), vec3((_e1475 * 0.8f))) * mix(1f, 1.35f, _e1479)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.22f, 0.32f, 0.5f), vec3(_e1482)));
let _e1488 = given.uKind[1i];
let _e1492 = f_2[0u];
let _e1497 = local_13;
let _e1499 = f_2[0u];
let _e1503 = f_2[0u];
let _e1508 = ice;
let _e1512 = local_14;
let _e1516 = given.uKind[3i];
let _e1520 = f_2[1u];
let _e1523 = ice;
let _e1528 = ring_1[2u];
let _e1533 = night;
phi_5900_ = (mix(_e1512, (((_e1497 * 0.75f) * (1f - (0.8f * _e1499))) + (mix(_e1485, mix(_e1485, ((_e1488 * 0.8f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3((1f - _e1492))) * (0.3f + (0.7f * _e1503)))), vec3((_e1508 * 0.92f))) + ((((((vec3<f32>(0.5f, 0.6f, 0.65f) + (_e1516 * 0.3f)) * _e1520) * exp((_e1468 * -0.12f))) * _e1523) * ((0.22f + (_e745 * 0.2f)) + (2.5f * max(_e1528, 0f)))) * mix(1f, 0.4f, _e1533)));
}
let _e1538 = phi_5900_;
let _e1541 = day;
return mix((_e1538 * (1f - ((0.7f * smoothstep(8f, 40f, _e548)) * (1f - _e1541)))), _e703, vec3(_e691));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec3<f32>;
var phi_6040_: f32;
var phi_6041_: vec3<f32>;
let _e439 = given.uOwn[2i];
day = max(_e439, 0f);
night = max(-(_e439), 0f);
let _e445 = given.uOwn[3i];
ice = max(_e445, 0f);
wet = max(-(_e445), 0f);
let _e451 = given.uOwn[5i];
pale = max(_e451, 0f);
black = max(-(_e451), 0f);
let _e457 = given.uOwn[6i];
dyed = max(_e457, 0f);
ink = max(-(_e457), 0f);
let _e463 = given.uOwn[7i];
bare = max(-(_e463), 0f);
let _e468 = given.uOwn[0i];
if (_e468 == 0f) {
phi_6040_ = 1f;
} else {
phi_6040_ = exp2((_e468 * select(1.2f, 1f, (_e468 > 0f))));
}
let _e475 = phi_6040_;
poM = _e475;
let _e477 = given.uVar;
if (_e477 < 0.5f) {
let _e479 = (*p_7);
param_159 = _e479;
let _e480 = poLilies_f((&param_159));
phi_6041_ = _e480;
} else {
let _e481 = (*p_7);
param_160 = _e481;
let _e482 = poStream_f((&param_160));
phi_6041_ = _e482;
}
let _e484 = phi_6041_;
param_161 = _e484;
let _e485 = screenOf_f((&param_161));
return _e485;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_162: f32;
var phi_6042_: f32;
let _e437 = given.uStand[0u];
param_162 = _e437;
let _e438 = rot_f((&param_162));
let _e439 = (*p_8);
(*p_8) = (_e438 * _e439);
let _e443 = given.uBend[0u];
if (_e443 > 1.5f) {
let _e445 = (6.2831855f / _e443);
let _e446 = (*p_8);
let _e447 = length(_e446);
if (_e447 > 0.00001f) {
let _e450 = (*p_8)[1u];
let _e452 = (*p_8)[0u];
phi_6042_ = atan2(_e450, _e452);
} else {
phi_6042_ = 0f;
}
let _e455 = phi_6042_;
let _e462 = abs(((_e455 - (floor((_e455 / _e445)) * _e445)) - (3.1415927f / _e443)));
(*p_8) = (vec2<f32>(cos(_e462), sin(_e462)) * _e447);
}
let _e469 = given.uBend[1u];
let _e471 = (*p_8);
let _e472 = (*p_8);
let _e477 = (*p_8);
(*p_8) = (_e477 * max(0.2f, (1f + ((0.55f * _e469) * dot(_e471, _e472)))));
let _e481 = given.uBend[2u];
let _e484 = (*p_8)[1u];
let _e487 = given.uTime;
let _e491 = (*p_8)[1u];
let _e499 = (*p_8)[0u];
let _e504 = (*p_8)[0u];
let _e513 = (*p_8);
(*p_8) = (_e513 + (vec2<f32>((sin(((_e484 * 9f) + (_e487 * 0.53f))) + (0.6f * sin(((_e491 * 21f) - (_e487 * 0.71f))))), (sin(((_e499 * 8f) - (_e487 * 0.47f))) + (0.6f * sin(((_e504 * 19f) + (_e487 * 0.67f)))))) * (0.02f * _e481)));
let _e515 = (*p_8);
let _e518 = given.uStand[3u];
let _e522 = given.uStand;
return ((_e515 / vec2(_e518)) + _e522.yz);
}
fn main_1() {
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec2<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: vec3<f32>;
var param_170: vec2<f32>;
var phi_5828_: vec2<f32>;
var phi_5829_: vec3<f32>;
let _e442 = gl_FragCoord_1[0u];
let _e445 = given.uRes[1u];
let _e447 = gl_FragCoord_1[1u];
let _e449 = gl_FragCoord_1;
let _e454 = vec4<f32>(_e442, (_e445 - _e447), _e449.z, _e449.w).xy;
let _e456 = given.uRes;
let _e460 = ((_e454 - (_e456 * 0.5f)) / vec2(_e445));
let _e462 = given.uSize;
let _e465 = (_e460 / vec2((0.5f + _e462)));
let _e467 = given.uWorld;
let _e468 = (_e467 > 0.5f);
phi_5828_ = _e465;
if _e468 {
param_163 = _e465;
let _e469 = worldStand_f((&param_163));
phi_5828_ = _e469;
}
let _e471 = phi_5828_;
param_164 = _e471;
let _e472 = render_f((&param_164));
let _e473 = max(_e472, vec3<f32>(0f, 0f, 0f));
phi_5829_ = _e473;
if _e468 {
param_165 = _e473;
param_166 = _e460;
let _e474 = worldColour_f((&param_165), (&param_166));
phi_5829_ = _e474;
}
let _e476 = phi_5829_;
param_167 = _e476;
let _e478 = given.uHue;
param_168 = _e478;
let _e479 = hueShift_f((&param_167), (&param_168));
param_169 = _e479;
let _e480 = grade_f((&param_169));
let _e482 = given.uTime;
param_170 = (_e454 + vec2((fract(_e482) * 91.7f)));
let _e487 = hash21_f((&param_170));
let _e492 = clamp((_e480 + vec3(((_e487 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e492.x, _e492.y, _e492.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
