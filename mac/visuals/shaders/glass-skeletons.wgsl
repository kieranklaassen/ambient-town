const table_0: array<vec4<f32>, 26> = array<vec4<f32>, 26>(vec4<f32>(-0.37f, 0.09f, 0.178f, 0f), vec4<f32>(0.4f, 0.17f, 0.15f, 3f), vec4<f32>(0.17f, -0.17f, 0.105f, 5f), vec4<f32>(0.03f, 0.29f, 0.1f, 1f), vec4<f32>(-0.12f, -0.33f, 0.1f, 2f), vec4<f32>(-0.67f, -0.27f, 0.125f, 4f), vec4<f32>(0.66f, -0.19f, 0.15f, 6f), vec4<f32>(0.42f, -0.35f, 0.07f, 0f), vec4<f32>(-0.75f, 0.27f, 0.075f, 1f), vec4<f32>(0.73f, 0.36f, 0.06f, 0f), vec4<f32>(-0.42f, -0.36f, 0.055f, 3f), vec4<f32>(-0.01f, 0.01f, 0.05f, 4f), vec4<f32>(0.14f, 0.12f, 0.04f, 0f), vec4<f32>(-0.22f, 0.4f, 0.06f, 6f), vec4<f32>(0.22f, 0.43f, 0.04f, 5f), vec4<f32>(-0.72f, 0.05f, 0.035f, 1f), vec4<f32>(0.29f, -0.45f, 0.035f, 1f), vec4<f32>(0.83f, 0.07f, 0.065f, 2f), vec4<f32>(-0.93f, -0.05f, 0.1f, 5f), vec4<f32>(0.98f, -0.36f, 0.11f, 0f), vec4<f32>(1.08f, 0.2f, 0.1f, 3f), vec4<f32>(-1.12f, 0.26f, 0.11f, 2f), vec4<f32>(-1.08f, -0.35f, 0.09f, 1f), vec4<f32>(0f, -0.46f, 0.03f, 4f), vec4<f32>(0.57f, 0.43f, 0.035f, 4f), vec4<f32>(-0.5f, 0.42f, 0.04f, 2f));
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
var<private> gsS: array<vec2<f32>, 4>;
var<private> gsK: vec3<f32>;
var<private> gsC: vec3<f32>;
var<private> gsLamp: vec3<f32>;
var<private> gsPx: f32;
var<private> gsChalk: f32;
var<private> gsNear: f32;
var<private> gsLost: f32;
var<private> gsPane: f32;
var<private> gsGlow: f32;
var<private> gsDay: f32;
var<private> gsCol: vec3<f32>;
var<private> gsFace: vec3<f32>;
var<private> gsBack2_: f32;
var<private> gsCore: vec3<f32>;
var<private> gsSink: f32;
var<private> gsCrowd: f32;
var<private> gsDark: f32;
var<private> gsHatch: f32;
var<private> gsFar: f32;
var<private> gsRi: f32;
var<private> gsBald: f32;
var<private> gsThorn: f32;
var<private> gsT: f32;
var<private> gsOpen: f32;
var<private> gsIn: f32;
var<private> gsA: mat2x2<f32>;
var<private> gsB: mat2x2<f32>;
var<private> gsBack: f32;
var<private> gsLong: f32;
var<private> gsInner: f32;
var<private> gsHole: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e459 = (*p);
(*p) = fract((_e459 * vec2<f32>(105.354f, 406.228f)));
let _e462 = (*p);
let _e463 = (*p);
let _e466 = (*p);
(*p) = (_e466 + vec2(dot(_e462, (_e463 + vec2<f32>(47.04f, 47.04f)))));
let _e470 = (*p)[0u];
let _e472 = (*p)[1u];
return fract((_e470 * _e472));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e459 = (*c);
let _e467 = (*c)[2u];
let _e471 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e459.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e471)) * _e467);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e461 = (*c_1);
let _e466 = (*c_1);
let _e472 = (*c_1)[2u];
let _e474 = (*c_1)[1u];
let _e477 = mix(vec4<f32>(_e461.z, _e461.y, -1f, 0.6666667f), vec4<f32>(_e466.y, _e466.z, 0f, -0.33333334f), vec4(step(_e472, _e474)));
q = _e477;
let _e480 = (*c_1)[0u];
let _e485 = (*c_1)[0u];
let _e490 = q[0u];
let _e491 = (*c_1)[0u];
r = mix(vec4<f32>(_e477.x, _e477.y, _e477.w, _e480), vec4<f32>(_e485, _e477.y, _e477.z, _e477.x), vec4(step(_e490, _e491)));
let _e496 = r[0u];
let _e498 = r[3u];
let _e500 = r[1u];
let _e502 = (_e496 - min(_e498, _e500));
let _e504 = r[2u];
let _e505 = r[3u];
let _e506 = r[1u];
let _e513 = r[0u];
let _e516 = r[0u];
return vec3<f32>(abs((_e504 + ((_e505 - _e506) / ((6f * _e502) + 0.000001f)))), (_e502 / (_e513 + 0.000001f)), _e516);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5539_: bool;
let _e463 = given.uCalm;
let _e464 = (_e463 <= 0f);
phi_5539_ = _e464;
if _e464 {
let _e466 = given.uPull;
phi_5539_ = (_e466 <= 0f);
}
let _e469 = phi_5539_;
if _e469 {
let _e470 = (*c_2);
return _e470;
}
let _e471 = (*c_2);
param = _e471;
let _e472 = gradeToHsv_f((&param));
h = _e472;
let _e474 = given.uArcMid;
let _e476 = given.uArcWide;
let _e478 = h[0u];
let _e486 = h[1u];
let _e489 = h[2u];
param_1 = vec3<f32>(fract((_e474 + (_e476 * sin((6.2831855f * (_e478 - 0.32f)))))), (_e486 * 0.9f), _e489);
let _e491 = gradeToRgb_f((&param_1));
let _e492 = (*c_2);
let _e494 = given.uPull;
(*c_2) = mix(_e492, _e491, vec3(_e494));
let _e497 = (*c_2);
let _e499 = (*c_2);
(*c_2) = mix(_e499, vec3(dot(_e497, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e463));
let _e503 = min(_e463, 0.5f);
let _e504 = (*c_2);
return ((_e504 * (1f - (0.2f * _e503))) + vec3((0.024f * _e503)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e460 = (*turn);
let _e461 = (_e460 * 6.2831855f);
let _e462 = cos(_e461);
let _e463 = (*c_3);
let _e465 = (*c_3);
let _e470 = (*c_3);
return (((_e463 * _e462) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e465) * sin(_e461))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e470)) * (1f - _e462)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e459 = (*c_4);
return dot(_e459, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5885_: f32;
var phi_5886_: vec3<f32>;
var phi_5887_: f32;
let _e463 = (*c_5);
let _e467 = given.uTouch[0u];
(*c_5) = (min(_e463, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e467)));
let _e471 = (*c_5);
let _e474 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e471, vec3((1f + (select(1.1f, 0.7f, (_e474 < 0f)) * _e474)))), vec3<f32>(0f, 0f, 0f));
let _e482 = (*c_5);
param_2 = _e482;
let _e483 = worldLight_f((&param_2));
let _e486 = given.uTouch[3u];
phi_5885_ = _e483;
if (_e486 > 0f) {
let _e488 = (*c_5);
(*c_5) = max((_e488 + vec3((_e486 * (1f - (2f * min(_e483, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e496 = (*c_5);
param_3 = _e496;
let _e497 = worldLight_f((&param_3));
phi_5885_ = _e497;
}
let _e499 = phi_5885_;
let _e501 = given.uToned;
if (_e501 > 0f) {
let _e503 = clamp(_e499, 0f, 1f);
if (_e503 < 0.5f) {
let _e507 = given.uTones[0i];
let _e510 = given.uTones[1i];
phi_5886_ = mix(_e507, _e510, vec3(smoothstep(0f, 0.5f, _e503)));
} else {
let _e516 = given.uTones[1i];
let _e519 = given.uTones[2i];
phi_5886_ = mix(_e516, _e519, vec3(smoothstep(0.5f, 1f, _e503)));
}
let _e524 = phi_5886_;
let _e525 = (*c_5);
(*c_5) = mix(_e525, _e524, vec3(_e501));
}
let _e528 = (*c_5);
param_4 = _e528;
let _e529 = worldLight_f((&param_4));
let _e531 = (*c_5);
let _e534 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e529), _e531, vec3((1f + (select(1.2f, 1f, (_e534 < 0f)) * _e534)))), vec3<f32>(0f, 0f, 0f));
let _e544 = given.uMist[3u];
if (_e544 > 0f) {
let _e547 = (*p_1)[1u];
let _e549 = clamp((0.5f + _e547), 0f, 1f);
let _e551 = given.uMistFrom;
if (_e551 < 0f) {
phi_5887_ = mix(1f, (1f - _e549), -(_e551));
} else {
phi_5887_ = mix(1f, _e549, _e551);
}
let _e558 = phi_5887_;
let _e559 = (*c_5);
let _e561 = given.uMist;
(*c_5) = mix(_e559, _e561.xyz, vec3(clamp((_e544 * mix(1f, (1.4f * _e558), abs(_e551))), 0f, 1f)));
}
let _e570 = (*c_5);
let _e572 = given.uEdge;
let _e573 = (*p_1);
return (_e570 * (1f - (_e572 * smoothstep(0.3f, 1.05f, length((_e573 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e464 = (*p_2);
let _e465 = floor(_e464);
let _e466 = (*p_2);
let _e467 = fract(_e466);
f = ((_e467 * _e467) * (vec2<f32>(3f, 3f) - (_e467 * 2f)));
param_5 = _e465;
let _e472 = hash21_f((&param_5));
param_6 = (_e465 + vec2<f32>(1f, 0f));
let _e474 = hash21_f((&param_6));
let _e476 = f[0u];
param_7 = (_e465 + vec2<f32>(0f, 1f));
let _e479 = hash21_f((&param_7));
param_8 = (_e465 + vec2<f32>(1f, 1f));
let _e481 = hash21_f((&param_8));
let _e482 = f[0u];
let _e485 = f[1u];
return mix(mix(_e472, _e474, _e476), mix(_e479, _e481, _e482), _e485);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e459 = (*k);
(*k) = clamp(_e459, 0f, 4f);
let _e461 = (*k);
let _e463 = i32(floor(_e461));
let _e466 = given.uKind[_e463];
let _e471 = given.uKind[min((_e463 + 1i), 4i)];
let _e472 = (*k);
return mix(_e466, _e471, vec3(fract(_e472)));
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e461 = (*p_3);
param_9 = _e461;
let _e462 = hash21_f((&param_9));
let _e463 = (*p_3);
param_10 = ((_e463 + vec2(_e462)) + vec2<f32>(17.3f, 17.3f));
let _e467 = hash21_f((&param_10));
return vec2<f32>(_e462, _e467);
}
fn gsMotes_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var id: vec2<f32>;
var h_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var phi_5747_: vec3<f32>;
var phi_5746_: i32;
var local: vec3<f32>;
var local_1: vec3<f32>;
phi_5747_ = vec3<f32>(0f, 0f, 0f);
phi_5746_ = 0i;
loop {
let _e464 = phi_5747_;
let _e466 = phi_5746_;
local = _e464;
let _e468 = gsSink;
if ((_e466 < 3i) && (_e468 > 0f)) {
let _e471 = f32(_e466);
let _e474 = (*p_4);
let _e478 = given.uTime;
let _e482 = (*p_4)[1u];
let _e492 = ((_e474 * (7f + (6f * _e471))) + vec2<f32>(((_e471 * 5f) + (0.3f * sin((((_e478 * 0.11f) + _e471) + (_e482 * 3f))))), (_e478 * (0.2f + (0.1f * _e471)))));
id = floor(_e492);
let _e495 = id[1u];
id[1u] = (_e495 - (floor((_e495 / 256f)) * 256f));
let _e500 = id;
param_11 = (_e500 + vec2((_e471 * 19f)));
let _e504 = hash22_f((&param_11));
h_1 = _e504;
let _e506 = h_1[1u];
let _e508 = h_1[1u];
let _e510 = (0.03f + ((0.09f * _e506) * _e508));
let _e521 = h_1[0u];
let _e524 = h_1[1u];
param_12 = (_e524 * 4f);
let _e526 = kindColour_f((&param_12));
let _e533 = given.uBands[((_e466 * 4i) + 2i)];
local_1 = (_e464 + ((mix(vec3<f32>(0.7f, 0.7f, 0.7f), _e526, vec3<f32>(0.5f, 0.5f, 0.5f)) * ((1f - smoothstep((_e510 * 0.3f), _e510, length(((fract(_e492) - vec2<f32>(0.5f, 0.5f)) - ((_e504 - vec2<f32>(0.5f, 0.5f)) * 0.7f))))) * step(_e521, 0.45f))) * (0.25f + (0.45f * _e533))));
continue;
} else {
break;
}
continuing {
let _e549 = local_1;
phi_5747_ = _e549;
phi_5746_ = (_e466 + 1i);
}
}
let _e539 = gsSink;
let _e541 = local;
let _e543 = gsDay;
return ((_e541 * _e539) * (1f - (1.6f * _e543)));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e459 = (*light);
(*light) = max(_e459, vec3<f32>(0f, 0f, 0f));
let _e461 = (*light);
let _e462 = (*light);
let _e466 = (*light);
(*light) = ((_e461 * (vec3<f32>(1f, 1f, 1f) + (_e462 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e466));
let _e469 = (*light);
return pow(_e469, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn gsWeb_f(d: ptr<function, vec3<f32>>, n: ptr<function, f32>, g: ptr<function, vec3<f32>>) -> vec2<f32> {
var a: vec3<f32>;
var c_6: vec3<f32>;
var r_1: vec3<f32>;
var phi_625_: bool;
let _e464 = (*d);
let _e466 = (*d);
let _e468 = (*d);
let _e470 = vec3<f32>(_e464.y, dot(_e466, vec3<f32>(-0.80902f, -0.30902f, 0.5f)), dot(_e468, vec3<f32>(0.80902f, -0.30902f, 0.5f)));
let _e474 = (_e470 + (((_e470 * _e470) * _e470) * 0.19f));
a = _e474;
let _e475 = (*n);
let _e477 = a[0u];
let _e479 = a[1u];
let _e482 = a[2u];
let _e485 = (_e474 * (_e475 / ((_e477 + _e479) + _e482)));
a = _e485;
let _e487 = floor((_e485 + vec3<f32>(0.5f, 0.5f, 0.5f)));
c_6 = _e487;
r_1 = abs((_e485 - _e487));
let _e491 = r_1[0u];
let _e493 = r_1[1u];
let _e494 = (_e491 > _e493);
phi_625_ = _e494;
if _e494 {
let _e495 = r_1[0u];
let _e497 = r_1[2u];
phi_625_ = (_e495 > _e497);
}
let _e500 = phi_625_;
if _e500 {
let _e501 = (*n);
let _e503 = c_6[1u];
let _e506 = c_6[2u];
c_6[0u] = ((_e501 - _e503) - _e506);
} else {
let _e509 = r_1[1u];
let _e511 = r_1[2u];
if (_e509 > _e511) {
let _e513 = (*n);
let _e515 = c_6[0u];
let _e518 = c_6[2u];
c_6[1u] = ((_e513 - _e515) - _e518);
} else {
let _e521 = (*n);
let _e523 = c_6[0u];
let _e526 = c_6[1u];
c_6[2u] = ((_e521 - _e523) - _e526);
}
}
let _e529 = a;
let _e530 = c_6;
let _e531 = (_e529 - _e530);
r_1 = _e531;
gsC = _e530;
let _e532 = r_1[0u];
let _e533 = r_1[1u];
let _e535 = r_1[2u];
let _e538 = r_1[0u];
let _e539 = r_1[1u];
let _e540 = r_1[2u];
let _e545 = sqrt((2f * dot(_e531, _e531)));
let _e546 = r_1[0u];
let _e548 = r_1[1u];
let _e551 = r_1[2u];
(*g) = -((((vec3<f32>(0f, 1f, 0f) * _e546) + (vec3<f32>(-0.80902f, -0.30902f, 0.5f) * _e548)) + (vec3<f32>(0.80902f, -0.30902f, 0.5f) * _e551)));
let _e555 = (*d);
let _e556 = (*d);
let _e557 = (*g);
let _e560 = (*g);
(*g) = (_e560 - (_e555 * dot(_e556, _e557)));
let _e562 = (*g);
let _e565 = (*g);
(*g) = (_e565 / vec3(max(length(_e562), 0.0001f)));
return vec2<f32>(mix((max(_e532, max(_e533, _e535)) - min(_e538, min(_e539, _e540))), _e545, 0.5f), smoothstep(1f, 1.15f, _e545));
}
fn gsFold_f(d_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5713_: i32;
phi_5713_ = 0i;
loop {
let _e460 = phi_5713_;
if (_e460 < 3i) {
let _e462 = (*d_1);
gsS[_e460] = (vec2<f32>(1f, 1f) - (select(vec2<f32>(0f, 0f), vec2<f32>(1f, 1f), (_e462.xy < vec2<f32>(0f, 0f))) * 2f));
let _e469 = gsS[_e460];
let _e470 = (*d_1);
let _e472 = (_e470.xy * _e469);
(*d_1)[0u] = _e472.x;
(*d_1)[1u] = _e472.y;
let _e477 = (*d_1);
gsK[_e460] = select(0f, 2f, (dot(_e477, vec3<f32>(-0.5f, -0.80902f, 0.30902f)) < 0f));
let _e482 = gsK[_e460];
let _e483 = (*d_1);
let _e487 = (*d_1);
(*d_1) = (_e487 - (vec3<f32>(-0.5f, -0.80902f, 0.30902f) * (_e482 * dot(_e483, vec3<f32>(-0.5f, -0.80902f, 0.30902f)))));
continue;
} else {
break;
}
continuing {
phi_5713_ = (_e460 + 1i);
}
}
let _e490 = (*d_1);
gsS[3i] = (vec2<f32>(1f, 1f) - (select(vec2<f32>(0f, 0f), vec2<f32>(1f, 1f), (_e490.xy < vec2<f32>(0f, 0f))) * 2f));
let _e497 = gsS[3i];
let _e498 = (*d_1);
let _e500 = (_e498.xy * _e497);
(*d_1)[0u] = _e500.x;
(*d_1)[1u] = _e500.y;
let _e505 = (*d_1);
return _e505;
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e459 = (*x);
let _e461 = (clamp(_e459, 0f, 1f) * 15f);
let _e463 = i32(floor(_e461));
let _e466 = given.uBands[_e463];
let _e471 = given.uBands[min((_e463 + 1i), 15i)];
return mix(_e466, _e471, fract(_e461));
}
fn gsBar_f(o: ptr<function, vec3<f32>>) -> f32 {
var param_13: f32;
let _e461 = (*o)[1u];
param_13 = (0.5f + (0.48f * _e461));
let _e464 = band_f((&param_13));
return (0.31f - (0.15f * clamp((_e464 * 1.3f), 0f, 1f)));
}
fn gsBall_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, r_2: ptr<function, f32>) -> vec2<f32> {
var phi_5715_: vec2<f32>;
let _e461 = (*ro);
let _e462 = (*rd);
let _e463 = dot(_e461, _e462);
let _e465 = (*ro);
let _e466 = (*ro);
let _e469 = (*r_2);
let _e470 = (*r_2);
let _e472 = (((_e463 * _e463) - dot(_e465, _e466)) + (_e469 * _e470));
if (_e472 < 0f) {
phi_5715_ = vec2<f32>(-1f, -1f);
} else {
let _e474 = -(_e463);
let _e475 = sqrt(_e472);
phi_5715_ = vec2<f32>((_e474 - _e475), (_e474 + _e475));
}
let _e480 = phi_5715_;
return _e480;
}
fn gsThrough_f(pos: ptr<function, vec3<f32>>) -> f32 {
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: f32;
var param_17: vec3<f32>;
var param_18: vec3<f32>;
var param_19: vec3<f32>;
var param_20: f32;
var param_21: vec3<f32>;
let _e467 = (*pos);
let _e468 = gsLamp;
let _e469 = (*pos);
param_14 = _e469;
let _e470 = gsLamp;
param_15 = _e470;
param_16 = 0.272f;
let _e471 = gsBall_f((&param_14), (&param_15), (&param_16));
let _e475 = ((_e467 + (_e468 * _e471.y)) * vec3<f32>(3.6764703f, 3.6764703f, 3.6764703f));
param_17 = _e475;
let _e476 = gsBar_f((&param_17));
param_18 = _e475;
let _e479 = gsFold_f((&param_18));
param_19 = _e479;
param_20 = 5f;
let _e480 = gsWeb_f((&param_19), (&param_20), (&param_21));
return (0.25f + (1.1f * smoothstep((_e476 - 0.12f), (_e476 + 0.4f), (1.04f - _e480.x))));
}
fn gsGlass_f(m: ptr<function, vec3<f32>>, v: ptr<function, vec3<f32>>, l: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = (*m);
let _e462 = (*v);
let _e465 = clamp(-(dot(_e461, _e462)), 0f, 1f);
let _e466 = (1f - _e465);
let _e467 = (_e466 * _e466);
let _e471 = (*v);
let _e472 = (*m);
let _e473 = reflect(_e471, _e472);
let _e474 = (*l);
let _e478 = clamp(((dot(_e473, _e474) * 0.5f) + 0.5f), 0f, 1f);
let _e479 = (_e478 * _e478);
let _e483 = (*l);
let _e490 = (*l);
let _e492 = clamp(dot(_e473, _e490), 0f, 1f);
let _e493 = (_e492 * _e492);
let _e494 = (_e493 * _e493);
let _e495 = (_e494 * _e494);
let _e496 = (_e495 * _e495);
let _e500 = given.uTone;
let _e507 = (*v);
let _e508 = (*l);
let _e510 = (*m);
let _e511 = (*l);
let _e520 = max(((vec3(dot(_e507, _e508)) - (vec3<f32>(0.5f, 0.72f, 1f) * dot(_e510, _e511))) * inverseSqrt((vec3<f32>(1.25f, 1.5184f, 2f) + (vec3<f32>(1f, 1.44f, 2f) * _e465)))), vec3<f32>(0f, 0f, 0f));
let _e521 = (_e520 * _e520);
let _e527 = (*m);
let _e528 = (*l);
let _e532 = clamp((0.3f + (0.7f * dot(_e527, _e528))), 0f, 1f);
let _e536 = given.uLevel;
return (((((((vec3<f32>(1f, 0.955f, 0.88f) * (_e479 * _e479)) * 1.5f) + (vec3<f32>(0.11f, 0.19f, 0.29f) * (0.55f - (0.45f * dot(_e473, _e483))))) * (0.05f + ((0.95f * _e467) * _e467))) + (vec3<f32>(1f, 0.955f, 0.88f) * ((_e495 * 0.22f) + ((_e496 * _e496) * (2.4f + (1.6f * _e500)))))) + (((_e521 * (_e521 * _e521)) * vec3<f32>(1f, 0.955f, 0.88f)) * 1.5f)) + (((vec3<f32>(0.075f, 0.1f, 0.125f) * _e532) * _e532) * (0.8f + (0.8f * _e536))));
}
fn gsUnfold_f(g_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var phi_5714_: i32;
let _e460 = gsS[3i];
let _e461 = (*g_1);
let _e463 = (_e461.xy * _e460);
(*g_1)[0u] = _e463.x;
(*g_1)[1u] = _e463.y;
phi_5714_ = 2i;
loop {
let _e469 = phi_5714_;
if (_e469 >= 0i) {
let _e472 = gsK[_e469];
let _e473 = (*g_1);
let _e477 = (*g_1);
(*g_1) = (_e477 - (vec3<f32>(-0.5f, -0.80902f, 0.30902f) * (_e472 * dot(_e473, vec3<f32>(-0.5f, -0.80902f, 0.30902f)))));
let _e480 = gsS[_e469];
let _e481 = (*g_1);
let _e483 = (_e481.xy * _e480);
(*g_1)[0u] = _e483.x;
(*g_1)[1u] = _e483.y;
continue;
} else {
break;
}
continuing {
phi_5714_ = (_e469 - 1i);
}
}
let _e487 = (*g_1);
return _e487;
}
fn gsShell_f(ro_1: ptr<function, vec3<f32>>, rd_1: ptr<function, vec3<f32>>, t: ptr<function, f32>, r_3: ptr<function, f32>, n_1: ptr<function, f32>, bar: ptr<function, f32>, blur: ptr<function, f32>, gain: ptr<function, f32>, tint: ptr<function, vec3<f32>>, col: ptr<function, vec3<f32>>, left: ptr<function, f32>) {
var o_1: vec3<f32>;
var d_2: vec3<f32>;
var param_22: vec3<f32>;
var w: vec2<f32>;
var param_23: vec3<f32>;
var param_24: f32;
var param_25: vec3<f32>;
var b: vec3<f32>;
var param_26: vec3<f32>;
var param_27: f32;
var param_28: f32;
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var param_33: vec3<f32>;
var phi_5717_: vec3<f32>;
var phi_5716_: f32;
var phi_5718_: f32;
var phi_5720_: f32;
var phi_5721_: f32;
var phi_5722_: f32;
var phi_5737_: vec3<f32>;
var phi_5738_: vec3<f32>;
var phi_5736_: vec3<f32>;
var phi_5739_: vec3<f32>;
var phi_5740_: f32;
let _e485 = (*ro_1);
let _e486 = (*rd_1);
let _e487 = (*t);
let _e489 = (_e485 + (_e486 * _e487));
let _e490 = (*r_3);
let _e492 = (_e489 / vec3(_e490));
o_1 = _e492;
param_22 = _e492;
let _e493 = gsFold_f((&param_22));
d_2 = _e493;
let _e494 = (*rd_1);
let _e497 = select(-1f, 1f, (dot(_e492, _e494) < 0f));
let _e498 = (*rd_1);
param_23 = _e493;
let _e501 = (*n_1);
param_24 = _e501;
let _e502 = gsWeb_f((&param_23), (&param_24), (&param_25));
let _e503 = param_25;
w = _e502;
let _e505 = w[0u];
let _e507 = max((1.04f - _e505), 0f);
let _e508 = (*n_1);
let _e509 = (_e508 * 1.8083184f);
let _e512 = ((dot(_e493, vec3<f32>(-0.5f, -0.80902f, 0.30902f)) * _e509) + 0.05f);
let _e514 = d_2[0u];
let _e517 = d_2[2u];
phi_5717_ = _e503;
phi_5716_ = _e507;
if ((((_e514 * 0.5257f) + (_e517 * 0.8507f)) > (1f - (0.45f / (_e509 * _e509)))) && (_e512 < _e507)) {
phi_5717_ = vec3<f32>(-0.5f, -0.80902f, 0.30902f);
phi_5716_ = _e512;
}
let _e527 = phi_5717_;
let _e529 = phi_5716_;
let _e530 = gsPx;
let _e531 = (*blur);
let _e534 = (*r_3);
let _e537 = (((_e530 + _e531) * _e509) / (_e534 * max(abs(dot(_e492, _e498)), 0.16f)));
let _e539 = w[1u];
let _e541 = gsChalk;
let _e543 = gsNear;
let _e548 = (*bar);
(*bar) = (_e548 + ((0.12f * _e539) + ((0.13f * _e541) * (1f - (0.7f * _e543)))));
let _e550 = (*bar);
let _e552 = (*bar);
let _e556 = (*bar);
let _e558 = (*bar);
let _e562 = ((1f - smoothstep((_e550 - _e537), (_e552 + _e537), _e529)) * min(1f, ((2f * _e556) / (_e537 + _e558))));
let _e563 = gsLost;
phi_5718_ = _e562;
if (_e563 > 0f) {
param_26 = _e527;
let _e565 = gsUnfold_f((&param_26));
b = (_e492 + ((_e565 * 0.16f) * (1f - _e529)));
let _e571 = b[0u];
let _e576 = b[1u];
let _e582 = b[2u];
let _e584 = b[0u];
let _e591 = gsLost;
phi_5718_ = (_e562 * smoothstep(-0.02f, 0.02f, ((((sin(((_e571 * 2.9f) + 0.6f)) + sin(((_e576 * 3.3f) + 2.1f))) + (0.8f * sin(((_e582 * 4.1f) + (_e584 * 2f))))) + 2.2f) - (3.1f * _e591))));
}
let _e597 = phi_5718_;
let _e598 = gsPane;
if (_e598 > 0f) {
let _e602 = ((1f - _e597) * smoothstep(0f, 0.2f, _e529));
let _e603 = gsC;
let _e607 = (fract((dot(_e603, vec3<f32>(0.31f, 0.57f, 0.83f)) + 0.2f)) * 3.9f);
let _e608 = i32(_e607);
if (_e608 == 0i) {
let _e611 = given.uDrone;
phi_5722_ = _e611;
} else {
if (_e608 == 1i) {
let _e614 = given.uPad;
phi_5721_ = _e614;
} else {
if (_e608 == 2i) {
let _e617 = given.uTexture;
phi_5720_ = _e617;
} else {
let _e619 = given.uPhrase;
phi_5720_ = _e619;
}
let _e621 = phi_5720_;
phi_5721_ = _e621;
}
let _e623 = phi_5721_;
phi_5722_ = _e623;
}
let _e625 = phi_5722_;
param_27 = _e607;
let _e626 = kindColour_f((&param_27));
let _e630 = given.uHits;
let _e635 = gsLamp;
let _e643 = gsGlow;
let _e646 = given.uLevel;
let _e655 = o_1[1u];
param_28 = (0.5f + (0.48f * _e655));
let _e658 = band_f((&param_28));
let _e662 = (*left);
let _e664 = gsPane;
let _e666 = (*gain);
let _e670 = gsDay;
let _e674 = (*col);
(*col) = (_e674 + (((((((_e626 * ((0.65f + (0.9f * _e625)) + (0.5f * _e630))) * _e626) * ((0.2f + (0.8f * pow(clamp((0.5f + (0.5f * dot(_e492, _e635))), 0f, 1f), 3f))) + (((1.5f * _e643) * (0.4f + _e646)) * select(0.3f, 1f, (_e497 > 0f))))) * (0.5f + (0.8f * _e658))) * (((_e662 * _e602) * _e664) * _e666)) * 0.75f) * (1f - (0.7f * _e670))));
let _e676 = (*left);
let _e677 = (*left);
let _e681 = gsPane;
let _e683 = gsDay;
(*left) = mix(_e676, (_e677 * (0.25f + (0.2f * _e529))), ((_e602 * _e681) * (1f - _e683)));
let _e689 = gsPane;
let _e691 = gsDay;
let _e695 = gsCol;
gsCol = (_e695 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e626 * 0.65f)), vec3(((_e602 * _e689) * _e691))));
}
if (_e597 < 0.003f) {
return;
}
let _e698 = gsFace;
let _e704 = given.uHits;
let _e707 = ((acos(clamp(dot(_e492, _e698), -1f, 1f)) - 0.35f) - ((1f - _e704) * 2.8f));
let _e712 = (exp(((-(_e707) * _e707) * 18f)) * _e704);
let _e713 = (*bar);
let _e717 = clamp((_e529 / (_e713 + (0.5f * _e537))), 0f, 1f);
param_29 = _e527;
let _e724 = gsUnfold_f((&param_29));
let _e727 = normalize((((_e492 * _e497) * sqrt((1f - ((_e717 * _e717) * 0.96f)))) + (_e724 * _e717)));
param_30 = _e727;
let _e728 = (*rd_1);
param_31 = _e728;
let _e729 = gsLamp;
param_32 = _e729;
let _e730 = gsGlass_f((&param_30), (&param_31), (&param_32));
let _e731 = (*r_3);
if (_e731 < 0.2f) {
phi_5737_ = _e730;
if (_e497 > 0f) {
param_33 = _e489;
let _e734 = gsThrough_f((&param_33));
phi_5737_ = (_e730 * _e734);
}
let _e737 = phi_5737_;
phi_5736_ = _e737;
} else {
phi_5738_ = _e730;
if (_e497 < 0f) {
phi_5738_ = (_e730 * 0.75f);
}
let _e741 = phi_5738_;
phi_5736_ = _e741;
}
let _e743 = phi_5736_;
let _e744 = gsLamp;
let _e748 = clamp((0.5f + (0.5f * dot(_e492, _e744))), 0f, 1f);
let _e755 = given.uCue;
let _e759 = (*tint);
let _e766 = (((_e743 * (0.3f + (((3.2f * _e748) * _e748) * _e748))) * (1f + (_e755 * _e748))) + ((_e759 * (0.07f + ((0.6f * _e717) * _e717))) * (0.45f + _e748)));
let _e767 = (*r_3);
if (_e767 > 0.2f) {
let _e771 = given.uKind[2i];
let _e773 = given.uTexture;
let _e775 = w[1u];
let _e782 = given.uKind[4i];
phi_5739_ = (_e766 + ((((_e771 * _e773) * _e775) * (0.5f + (0.9f * _e748))) + ((mix(vec3<f32>(1f, 1f, 1f), _e782, vec3<f32>(0.6f, 0.6f, 0.6f)) * _e712) * 2.4f)));
} else {
let _e790 = given.uKind[3i];
let _e792 = given.uKeys;
let _e795 = given.uMic;
let _e798 = w[1u];
phi_5739_ = (_e766 + (((_e790 * _e792) + (vec3<f32>(0.9f, 0.8f, 0.7f) * _e795)) * (0.15f + _e798)));
}
let _e803 = phi_5739_;
let _e806 = given.uKind[1i];
let _e809 = given.uKind[2i];
let _e811 = o_1[1u];
let _e813 = o_1[0u];
let _e820 = mix(_e806, _e809, vec3(smoothstep(-0.5f, 0.6f, (_e811 + (0.3f * sin((_e813 * 3f)))))));
let _e821 = gsLamp;
let _e825 = clamp((0.35f + (0.65f * dot(_e727, _e821))), 0f, 1f);
let _e832 = given.uLevel;
let _e836 = given.uPad;
let _e840 = given.uTexture;
let _e844 = (_e497 > 0f);
let _e847 = (*tint);
let _e853 = gsChalk;
let _e855 = mix(_e803, ((((((_e820 * _e820) * (0.06f + ((1.5f * _e825) * _e825))) * (((0.7f + (0.3f * _e832)) + (0.4f * _e836)) + (0.3f * _e840))) * select(0.35f, 1f, _e844)) + (_e847 * 0.4f)) + vec3((_e712 * 1.2f))), vec3(_e853));
let _e857 = gsBack2_;
let _e858 = gsDay;
let _e859 = gsChalk;
let _e865 = gsCore;
let _e866 = gsGlow;
if _e844 {
phi_5740_ = (0.12f + ((0.25f * _e717) * _e717));
} else {
phi_5740_ = 0.6f;
}
let _e872 = phi_5740_;
let _e874 = (*r_3);
let _e879 = (*left);
let _e882 = (*gain);
let _e884 = (*col);
(*col) = (_e884 + (((mix(_e855, (_e855 * 0.16f), vec3(max(_e857, (_e858 * (1f - _e859))))) + (((_e865 * _e866) * _e872) * select(1.6f, 1f, (_e874 > 0.2f)))) * (_e879 * _e597)) * _e882));
let _e890 = gsDay;
let _e891 = gsBack2_;
let _e896 = gsChalk;
let _e900 = (*left);
(*left) = (_e900 * (1f - (_e597 * mix(mix((0.26f + (0.34f * _e717)), (0.8f + (0.15f * _e717)), (max(_e890, _e891) * select(0.5f, 1f, _e844))), 1f, _e896))));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_368_: bool;
var phi_375_: bool;
var phi_382_: bool;
let _e460 = (*uv)[0u];
let _e461 = (_e460 < 0f);
phi_368_ = _e461;
if !(_e461) {
let _e463 = (*uv)[0u];
phi_368_ = (_e463 > 1f);
}
let _e466 = phi_368_;
phi_375_ = _e466;
if !(_e466) {
let _e469 = (*uv)[1u];
phi_375_ = (_e469 < 0f);
}
let _e472 = phi_375_;
phi_382_ = _e472;
if !(_e472) {
let _e475 = (*uv)[1u];
phi_382_ = (_e475 > 1f);
}
let _e478 = phi_382_;
if _e478 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e479 = (*uv);
let _e480 = textureSample(uMapT, uMapS, _e479);
return _e480;
}
fn gsOver_f(col_1: ptr<function, vec3<f32>>, left_1: ptr<function, f32>, w_1: ptr<function, vec4<f32>>) {
let _e461 = (*left_1);
let _e462 = (*w_1);
let _e465 = (*col_1);
(*col_1) = (_e465 + (_e462.xyz * _e461));
let _e468 = (*w_1)[3u];
let _e469 = (*left_1);
(*left_1) = (_e469 * _e468);
return;
}
fn gsSq_f(x_1: ptr<function, f32>) -> f32 {
let _e459 = (*x_1);
let _e460 = (*x_1);
return (_e459 * _e460);
}
fn gsLattice_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var mid: vec2<f32>;
var cell: vec2<f32>;
var id_1: vec2<f32>;
var h_2: vec2<f32>;
var param_34: vec2<f32>;
var A: vec2<f32>;
var param_35: vec3<f32>;
var param_36: vec3<f32>;
var param_37: f32;
var B: vec2<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: f32;
var C: vec2<f32>;
var param_41: vec3<f32>;
var param_42: vec3<f32>;
var param_43: f32;
var lay: array<vec4<f32>, 4>;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: f32;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: vec4<f32>;
var at: vec3<f32>;
var param_51: vec3<f32>;
var param_52: vec3<f32>;
var param_53: vec2<f32>;
var param_54: vec3<f32>;
var param_55: vec3<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: vec3<f32>;
var param_63: vec3<f32>;
var param_64: f32;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: f32;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: vec4<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec3<f32>;
var param_88: vec3<f32>;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: vec4<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec3<f32>;
var param_113: vec3<f32>;
var param_114: f32;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: vec4<f32>;
var param_118: vec3<f32>;
var param_119: vec2<f32>;
var phi_5754_: f32;
var phi_5753_: f32;
var phi_5748_: vec3<f32>;
var phi_5749_: vec3<f32>;
var phi_5784_: vec3<f32>;
var phi_5756_: vec3<f32>;
var phi_5755_: vec3<f32>;
var phi_5757_: i32;
var phi_5786_: vec3<f32>;
var phi_5787_: vec3<f32>;
var phi_5792_: f32;
var phi_5795_: i32;
var phi_5797_: vec3<f32>;
var phi_5763_: f32;
var phi_5761_: vec3<f32>;
var phi_5762_: f32;
var phi_5760_: vec3<f32>;
var phi_5769_: vec3<f32>;
var phi_5768_: f32;
var phi_5773_: f32;
var phi_5772_: vec3<f32>;
var phi_5777_: f32;
var phi_5776_: vec3<f32>;
let _e556 = given.uRes[0u];
let _e559 = given.uRes[1u];
let _e560 = (_e556 / _e559);
let _e565 = (*p_5);
(*p_5) = (_e565 * (1f + (0.22f * (1f - smoothstep(0.5f, 1f, _e560)))));
let _e570 = (*p_5);
let _e571 = gsCrowd;
let _e574 = gsNear;
let _e576 = ((vec2<f32>((-0.17f * smoothstep(0.8f, 1.6f, _e560)), 0.012f) * (1f - _e571)) + (vec2<f32>(0.3f, -0.12f) * _e574));
mid = _e576;
let _e577 = gsCrowd;
phi_5753_ = 0f;
if (_e577 > 0f) {
let _e579 = gsCrowd;
let _e582 = (*p_5);
(*p_5) = (_e582 * (1f + (2.6f * _e579)));
let _e585 = given.uTime;
let _e587 = gsSink;
let _e590 = (*p_5)[1u];
(*p_5)[1u] = (_e590 + ((0.03f * _e585) * _e587));
cell = vec2<f32>(1.18f, 1.06f);
let _e592 = (*p_5);
id_1 = floor(((_e592 * vec2<f32>(0.84745765f, 0.9433963f)) + vec2<f32>(0.5f, 0.5f)));
let _e597 = cell[0u];
let _e600 = id_1[1u];
let _e606 = gsCrowd;
let _e609 = (*p_5)[0u];
(*p_5)[0u] = (_e609 + (((0.5f * _e597) * (_e600 - (floor((_e600 / 2f)) * 2f))) * _e606));
let _e611 = (*p_5)[0u];
let _e612 = cell[0u];
id_1[0u] = floor(((_e611 / _e612) + 0.5f));
let _e617 = id_1;
let _e619 = (*p_5);
(*p_5) = (_e619 - (_e617 * vec2<f32>(1.18f, 1.06f)));
param_34 = ((_e617 - (floor((_e617 / vec2<f32>(64f, 64f))) * vec2<f32>(64f, 64f))) + vec2<f32>(7f, 7f));
let _e626 = hash22_f((&param_34));
h_2 = _e626;
let _e627 = id_1;
phi_5754_ = 0f;
if any((_e627 != vec2<f32>(0f, 0f))) {
let _e631 = h_2[0u];
phi_5754_ = _e631;
}
let _e633 = phi_5754_;
let _e635 = h_2[1u];
let _e638 = gsCrowd;
let _e639 = mix(1f, (0.95f + (0.8f * _e635)), _e638);
let _e640 = (*p_5);
let _e643 = gsCrowd;
(*p_5) = ((_e640 - (((_e626 - vec2<f32>(0.5f, 0.5f)) * 0.42f) * _e643)) * _e639);
let _e647 = gsCrowd;
let _e651 = gsPx;
gsPx = (_e651 * ((1f + (2.6f * _e647)) * _e639));
phi_5753_ = _e633;
}
let _e654 = phi_5753_;
let _e655 = gsNear;
let _e657 = (1f - (0.62f * _e655));
let _e658 = (*p_5);
(*p_5) = (((_e658 - _e576) * _e657) + _e576);
let _e662 = gsPx;
gsPx = (_e662 * _e657);
let _e665 = mid[0u];
let _e669 = ((_e570 - vec2<f32>((_e665 - 0.16f), 0.2f)) * vec2<f32>(0.8f, 1f));
let _e670 = dot(_e669, _e669);
let _e675 = mix(vec3<f32>(0.0045f, 0.0075f, 0.011f), vec3<f32>(0.04f, 0.057f, 0.077f), vec3(exp((_e670 * -3.4f))));
let _e676 = gsDark;
phi_5748_ = _e675;
if (_e676 > 0f) {
let _e680 = given.uKind[0i];
let _e686 = gsDark;
phi_5748_ = mix(_e675, ((_e680 * _e680) * mix(0.02f, 0.34f, exp((_e670 * -2.6f)))), vec3(_e686));
}
let _e690 = phi_5748_;
let _e691 = gsDay;
phi_5749_ = _e690;
if (_e691 > 0f) {
let _e695 = given.uKind[4i];
let _e702 = given.uLevel;
let _e706 = given.uDrone;
let _e710 = given.uPad;
let _e714 = gsDay;
phi_5749_ = mix(_e690, (((_e695 * _e695) * mix(1f, 2.6f, exp((_e670 * -1.6f)))) * (((0.85f + (0.15f * _e702)) + (0.12f * _e706)) + (0.1f * _e710))), vec3(_e714));
}
let _e718 = phi_5749_;
let _e720 = length((_e570 - _e576));
let _e723 = given.uHits;
let _e725 = ((_e720 - 0.95f) + (0.75f * _e723));
let _e726 = gsDay;
let _e728 = gsHatch;
let _e737 = (_e718 * (1f + (((_e726 * _e723) * (0.9f - (1.5f * _e728))) * exp(((-60f * _e725) * _e725)))));
let _e738 = gsBack2_;
phi_5784_ = _e737;
if (_e738 > 0f) {
let _e740 = gsBack2_;
let _e743 = given.uKind[4i];
let _e747 = given.uLevel;
let _e751 = given.uDrone;
let _e755 = given.uPad;
phi_5784_ = (_e737 + ((((_e743 * _e740) * _e743) * (((0.55f + (0.35f * _e747)) + (0.45f * _e751)) + (0.35f * _e755))) * ((1.5f * (1f - smoothstep(0.2f, 0.43f, _e720))) + (0.5f * exp((-4f * _e720))))));
}
let _e769 = phi_5784_;
let _e770 = (*p_5);
let _e771 = (_e770 - _e576);
let _e777 = given.uTime;
let _e781 = (6.2831855f * fract(((_e777 * 0.008333334f) + _e654)));
let _e787 = (0.42f + (0.06f * sin((6.2831855f * fract((_e777 * 0.005882353f))))));
let _e788 = cos(_e781);
let _e789 = sin(_e781);
let _e794 = cos(_e787);
let _e795 = sin(_e787);
let _e801 = ((mat3x3<f32>(vec3<f32>(_e788, 0f, _e789), vec3<f32>(0f, 1f, 0f), vec3<f32>(-(_e789), 0f, _e788)) * mat3x3<f32>(vec3<f32>(1f, 0f, 0f), vec3<f32>(0f, _e794, -(_e795)), vec3<f32>(0f, _e795, _e794))) * mat3x3<f32>(vec3<f32>(0.9393727f, -0.3428978f, 0f), vec3<f32>(0.3428978f, 0.9393727f, 0f), vec3<f32>(0f, 0f, 1f)));
let _e803 = given.uLoop;
let _e809 = given.uCue;
let _e813 = ((2.35f + (0.3f * sin((6.2831855f * _e803)))) + ((5.6f * _e809) * (1f - _e809)));
gsLamp = (_e801 * normalize(vec3<f32>(cos(_e813), sin(_e813), -0.45f)));
gsFace = (_e801 * vec3<f32>(-0.496904f, 0.3478328f, -0.7950464f));
let _e820 = (_e801 * vec3<f32>(0f, 0f, -4.6f));
let _e821 = (_e801 * normalize(vec3<f32>(_e771.x, _e771.y, 4.6f)));
let _e824 = given.uOwn[2i];
phi_5756_ = _e821;
phi_5755_ = _e820;
if (_e824 != 0f) {
let _e827 = exp2((0.75f * _e824));
let _e828 = sqrt(_e827);
let _e830 = vec3<f32>(_e828, (1f / _e827), _e828);
let _e831 = (_e820 * _e830);
gsFar = length(_e831);
phi_5756_ = normalize((_e821 * _e830));
phi_5755_ = _e831;
}
let _e836 = phi_5756_;
let _e838 = phi_5755_;
let _e840 = -(dot(_e838, _e836));
let _e843 = given.uKind[0i];
let _e845 = given.uDrone;
let _e847 = given.uEnergy;
let _e850 = gsGlow;
let _e852 = given.uLevel;
gsCore = (_e843 * ((_e845 * (0.9f + _e847)) + (_e850 * (0.5f + (1.1f * _e852)))));
gsCol = vec3<f32>(1f, 1f, 1f);
param_35 = _e838;
param_36 = _e836;
param_37 = 0.272f;
let _e858 = gsBall_f((&param_35), (&param_36), (&param_37));
A = _e858;
param_38 = _e838;
param_39 = _e836;
param_40 = 0.25568f;
let _e859 = gsBall_f((&param_38), (&param_39), (&param_40));
B = _e859;
param_41 = _e838;
param_42 = _e836;
let _e860 = gsRi;
param_43 = _e860;
let _e861 = gsBall_f((&param_41), (&param_42), (&param_43));
C = _e861;
lay = array<vec4<f32>, 4>(vec4<f32>(0f, 0f, 0f, 1f), vec4<f32>(0f, 0f, 0f, 1f), vec4<f32>(0f, 0f, 0f, 1f), vec4<f32>(0f, 0f, 0f, 1f));
let _e863 = given.uSpace;
let _e867 = given.uPhrase;
let _e870 = gsBald;
let _e873 = gsCrowd;
phi_5757_ = 0i;
loop {
let _e878 = phi_5757_;
if (_e878 < 6i) {
let _e882 = select(-1f, 1f, ((_e878 & 1i) == 0i));
if (_e878 < 2i) {
phi_5787_ = vec3<f32>((0.5257f * _e882), 0f, 0.8507f);
} else {
if (_e878 < 4i) {
phi_5786_ = vec3<f32>(0f, 0.8507f, (0.5257f * _e882));
} else {
phi_5786_ = vec3<f32>(0.8507f, (0.5257f * _e882), 0f);
}
let _e892 = phi_5786_;
phi_5787_ = _e892;
}
let _e894 = phi_5787_;
let _e895 = dot(_e836, _e894);
let _e902 = ((dot(_e838, _e894) + (_e895 * _e840)) / max((1f - (_e895 * _e895)), 0.001f));
if (_e902 > 0f) {
phi_5792_ = (1f + (0.12f * _e882));
} else {
phi_5792_ = (1.06f - (0.1f * _e882));
}
let _e909 = phi_5792_;
let _e910 = (((0.272f * mix(((1.85f + (0.2f * _e863)) + (0.35f * _e867)), 0.9f, _e870)) * (1f - (0.2f * _e873))) * _e909);
let _e913 = gsRi;
let _e916 = (sign(_e902) * clamp(abs(_e902), (_e913 * 0.8f), _e910));
let _e918 = ((_e916 * _e895) + _e840);
let _e922 = ((_e838 + (_e836 * _e918)) - (_e894 * _e916));
let _e923 = length(_e922);
let _e924 = gsThorn;
if (_e923 > (0.022f + (0.03f * _e924))) {
continue;
}
let _e928 = abs(_e916);
let _e929 = (_e928 - 0.272f);
let _e931 = (_e929 / (_e910 - 0.272f));
let _e932 = max(_e931, 0f);
let _e933 = (1f - _e932);
let _e934 = (_e929 * 42f);
let _e939 = smoothstep(-2f, 1f, _e934);
let _e952 = gsThorn;
let _e957 = gsBald;
let _e960 = ((((0.0016f + (((0.0078f * _e933) * (1f - (0.4f * _e932))) * _e939)) + ((0.0028f * step(_e931, 0f)) * (1f - _e939))) + (0.0035f * exp(((_e929 * -42f) * _e934)))) * ((1f + ((1.6f * _e952) * max(_e933, 0.2f))) * (1f - _e957)));
if (_e960 < 0.00001f) {
continue;
}
let _e962 = gsPx;
let _e963 = gsFar;
let _e968 = (_e962 + (abs(((_e918 - _e963) + 0.2f)) * 0.003f));
let _e969 = (_e960 + _e968);
if (_e923 > _e969) {
continue;
}
let _e977 = ((1f - smoothstep((_e960 - _e968), _e969, _e923)) * min(1f, ((2f * _e960) / _e969)));
let _e981 = min((_e923 / (_e960 + (0.3f * _e968))), 1f);
let _e992 = normalize((((_e922 / vec3(max(_e923, 0.00001f))) * _e981) - (_e836 * sqrt((1f - ((_e981 * _e981) * 0.96f))))));
let _e994 = normalize(cross(_e894, vec3<f32>(0.3f, 0.2f, 0.9f)));
let _e996 = gsLamp;
let _e1002 = clamp((0.5f + ((0.5f * dot(_e894, _e996)) * sign(_e916))), 0f, 1f);
let _e1003 = (_e1002 * _e1002);
let _e1011 = cos(((3f * atan2(dot(_e992, _e994), (dot(_e992, cross(_e894, _e994)) + 0.0001f))) + (_e902 * 16f)));
param_44 = _e992;
param_45 = _e836;
let _e1012 = gsLamp;
param_46 = _e1012;
let _e1013 = gsGlass_f((&param_44), (&param_45), (&param_46));
let _e1029 = given.uKind[3i];
let _e1037 = ((((_e1013 * (0.5f + (0.9f * smoothstep(-0.3f, 0.5f, _e1011)))) + ((vec3<f32>(0.5f, 0.57f, 0.62f) * smoothstep(0.75f, 1f, _e1011)) * (0.2f + (0.5f * _e1003)))) * (1.2f + (0.6f * _e1003))) + (((_e1029 * _e867) * smoothstep(0f, 0.8f, _e931)) * (0.06f + ((0.7f * _e981) * _e981))));
if (_e928 < 0.272f) {
phi_5795_ = select(2i, 1i, (_e918 < _e840));
} else {
phi_5795_ = select(3i, 0i, (_e918 < _e840));
}
let _e1044 = phi_5795_;
phi_5797_ = _e1037;
if (_e931 < 0f) {
phi_5797_ = (_e1037 * 0.6f);
}
let _e1048 = phi_5797_;
let _e1050 = gsLamp;
param_47 = clamp((0.35f + (0.65f * dot(_e992, _e1050))), 0f, 1f);
let _e1055 = gsSq_f((&param_47));
let _e1059 = gsChalk;
let _e1062 = gsBack2_;
let _e1063 = gsDay;
let _e1065 = gsChalk;
let _e1074 = lay[_e1044][3u];
let _e1078 = lay[_e1044];
let _e1080 = (_e1078.xyz + ((mix(_e1048, ((_e1029 * _e1029) * (0.3f + (1.5f * _e1055))), vec3(_e1059)) * (1f - (0.7f * max(_e1062, ((0.8f * _e1063) * (1f - _e1065)))))) * (_e1074 * _e977)));
lay[_e1044][0u] = _e1080.x;
lay[_e1044][1u] = _e1080.y;
lay[_e1044][2u] = _e1080.z;
let _e1092 = gsChalk;
let _e1093 = gsDay;
let _e1094 = gsBack2_;
let _e1101 = lay[_e1044][3u];
lay[_e1044][3u] = (_e1101 * (1f - (_e977 * mix((0.35f + (0.35f * _e981)), 1f, max(_e1092, (0.7f * max(_e1093, _e1094)))))));
continue;
} else {
break;
}
continuing {
phi_5757_ = (_e878 + 1i);
}
}
param_48 = vec3<f32>(0f, 0f, 0f);
param_49 = 1f;
let _e1105 = lay[0i];
param_50 = _e1105;
gsOver_f((&param_48), (&param_49), (&param_50));
let _e1106 = param_48;
let _e1107 = param_49;
let _e1109 = A[0u];
let _e1113 = ((_e838 + (_e836 * max(_e1109, 0f))) * vec3<f32>(3.6764703f, 3.6764703f, 3.6764703f));
at = _e1113;
param_51 = _e1113;
let _e1114 = gsBar_f((&param_51));
let _e1116 = A[1u];
param_52 = ((_e838 + (_e836 * _e1116)) * vec3<f32>(3.6764703f, 3.6764703f, 3.6764703f));
let _e1120 = gsBar_f((&param_52));
let _e1121 = A[0u];
phi_5762_ = _e1107;
phi_5760_ = _e1106;
if (_e1121 > 0f) {
let _e1124 = at[0u];
let _e1126 = at[2u];
let _e1129 = (atan2(_e1124, (_e1126 + 0.0001f)) * 0.15915494f);
let _e1130 = (0.5f + _e1129);
let _e1136 = at[1u];
param_53 = vec2<f32>(_e1130, (0.5f - (0.5f * _e1136)));
let _e1140 = piece_f((&param_53));
let _e1142 = (_e1140.xyz * (2.6f * smoothstep(0f, 0.06f, min(_e1130, (0.5f - _e1129)))));
param_54 = _e838;
param_55 = _e836;
let _e1143 = A[0u];
param_56 = _e1143;
param_57 = 0.272f;
param_58 = 5f;
param_59 = _e1114;
param_60 = 0f;
param_61 = 1f;
param_62 = _e1142;
param_63 = _e1106;
param_64 = _e1107;
gsShell_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
let _e1144 = param_63;
let _e1145 = param_64;
let _e1147 = B[0u];
phi_5763_ = _e1145;
phi_5761_ = _e1144;
if ((_e1147 > 0f) && (_e1145 > 0.7f)) {
param_65 = _e838;
param_66 = _e836;
let _e1152 = B[0u];
param_67 = _e1152;
param_68 = 0.25568f;
param_69 = 5f;
param_70 = (_e1114 * 0.8f);
param_71 = 0.0006f;
param_72 = 0.5f;
param_73 = _e1142;
param_74 = _e1144;
param_75 = _e1145;
gsShell_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75));
let _e1153 = param_74;
let _e1154 = param_75;
phi_5763_ = _e1154;
phi_5761_ = _e1153;
}
let _e1156 = phi_5763_;
let _e1158 = phi_5761_;
phi_5762_ = _e1156;
phi_5760_ = _e1158;
}
let _e1160 = phi_5762_;
let _e1162 = phi_5760_;
param_76 = _e1162;
param_77 = _e1160;
let _e1164 = lay[1i];
param_78 = _e1164;
gsOver_f((&param_76), (&param_77), (&param_78));
let _e1165 = param_76;
let _e1166 = param_77;
let _e1167 = gsCore;
let _e1169 = (_e838 + (_e836 * _e840));
let _e1171 = gsRi;
let _e1172 = gsRi;
let _e1174 = (dot(_e1169, _e1169) / (_e1171 * _e1172));
let _e1176 = C[0u];
phi_5769_ = _e1165;
phi_5768_ = _e1166;
if (_e1176 > 0f) {
param_79 = _e838;
param_80 = _e836;
let _e1178 = C[0u];
param_81 = _e1178;
let _e1179 = gsRi;
param_82 = _e1179;
param_83 = 3f;
param_84 = 0.3f;
param_85 = 0.0004f;
param_86 = 0.95f;
param_87 = _e1167;
param_88 = _e1165;
param_89 = _e1166;
gsShell_f((&param_79), (&param_80), (&param_81), (&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
let _e1180 = param_88;
let _e1181 = param_89;
phi_5769_ = _e1180;
phi_5768_ = _e1181;
}
let _e1183 = phi_5769_;
let _e1185 = phi_5768_;
let _e1196 = (_e1183 + ((_e1167 * _e1185) * ((0.75f * exp((_e1174 * -5f))) + (0.07f * exp((_e1174 * -0.45f))))));
let _e1197 = C[0u];
phi_5773_ = _e1185;
phi_5772_ = _e1196;
if ((_e1197 > 0f) && (_e1185 > 0.25f)) {
param_90 = _e838;
param_91 = _e836;
let _e1202 = C[1u];
param_92 = _e1202;
let _e1203 = gsRi;
param_93 = _e1203;
param_94 = 3f;
param_95 = 0.3f;
param_96 = 0.001f;
param_97 = 0.6f;
param_98 = _e1167;
param_99 = _e1196;
param_100 = _e1185;
gsShell_f((&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
let _e1204 = param_99;
let _e1205 = param_100;
phi_5773_ = _e1205;
phi_5772_ = _e1204;
}
let _e1207 = phi_5773_;
let _e1209 = phi_5772_;
param_101 = _e1209;
param_102 = _e1207;
let _e1211 = lay[2i];
param_103 = _e1211;
gsOver_f((&param_101), (&param_102), (&param_103));
let _e1212 = param_101;
let _e1213 = param_102;
let _e1214 = A[0u];
phi_5777_ = _e1213;
phi_5776_ = _e1212;
if ((_e1214 > 0f) && (_e1213 > 0.2f)) {
let _e1220 = given.uKind[1i];
let _e1222 = given.uPad;
param_104 = _e838;
param_105 = _e836;
let _e1225 = A[1u];
param_106 = _e1225;
param_107 = 0.272f;
param_108 = 5f;
param_109 = _e1120;
param_110 = 0.0028f;
param_111 = 0.6f;
param_112 = ((_e1220 * _e1222) * 1.3f);
param_113 = _e1212;
param_114 = _e1213;
gsShell_f((&param_104), (&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
let _e1226 = param_113;
let _e1227 = param_114;
phi_5777_ = _e1227;
phi_5776_ = _e1226;
}
let _e1229 = phi_5777_;
let _e1231 = phi_5776_;
param_115 = _e1231;
param_116 = _e1229;
let _e1233 = lay[3i];
param_117 = _e1233;
gsOver_f((&param_115), (&param_116), (&param_117));
let _e1234 = param_115;
let _e1235 = param_116;
let _e1236 = gsCol;
param_118 = (_e1234 + ((_e769 * _e1236) * _e1235));
let _e1240 = screenOf_f((&param_118));
param_119 = _e570;
let _e1241 = gsMotes_f((&param_119));
return (_e1240 + _e1241);
}
fn gsRod_f(e: ptr<function, f32>, bar_1: ptr<function, f32>) -> f32 {
let _e460 = (*bar_1);
let _e461 = gsT;
let _e462 = (_e460 + _e461);
let _e463 = (*e);
let _e464 = (_e463 / _e462);
let _e468 = (*bar_1);
return ((max(0f, (1f - (_e464 * _e464))) * _e468) / _e462);
}
fn gsHex_f(q_1: ptr<function, vec2<f32>>, bar_2: ptr<function, f32>) -> f32 {
var param_120: f32;
var param_121: f32;
let _e463 = (*q_1)[1u];
(*q_1)[1u] = (_e463 * 1.1547f);
let _e465 = (*q_1)[1u];
let _e466 = floor(_e465);
let _e473 = (*q_1)[0u];
(*q_1)[0u] = (_e473 + (0.5f * (_e466 - (floor((_e466 / 2f)) * 2f))));
let _e475 = (*q_1);
param_120 = (max((0.52f - length((fract(_e475) - vec2<f32>(0.5f, 0.5f)))), 0f) * 2f);
let _e482 = (*bar_2);
param_121 = _e482;
let _e483 = gsRod_f((&param_120), (&param_121));
return _e483;
}
fn gsStick_f(q_2: ptr<function, vec2<f32>>, a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>, r0_: ptr<function, f32>, r1_: ptr<function, f32>) -> f32 {
var param_122: f32;
var param_123: f32;
let _e465 = (*b_1);
let _e466 = (*a_1);
let _e467 = (_e465 - _e466);
let _e468 = (*q_2);
let _e469 = (*a_1);
let _e474 = clamp((dot((_e468 - _e469), _e467) / dot(_e467, _e467)), 0f, 1f);
let _e475 = (*q_2);
let _e476 = (*a_1);
let _e481 = (*r0_);
let _e482 = (*r1_);
let _e484 = gsThorn;
param_122 = length(((_e475 - _e476) - (_e467 * _e474)));
param_123 = (mix(_e481, _e482, _e474) * (1f + (0.7f * _e484)));
let _e488 = gsRod_f((&param_122), (&param_123));
let _e489 = gsBald;
let _e490 = gsBald;
let _e492 = (*r0_);
let _e493 = (*r1_);
return (_e488 * (1f - (_e489 * step((0.03f * _e490), abs((_e492 - _e493))))));
}
fn gsCell_f(d_3: ptr<function, vec3<f32>>, n_2: ptr<function, f32>, bar_3: ptr<function, f32>) -> f32 {
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: f32;
let _e467 = (*d_3);
param_124 = _e467;
let _e468 = gsFold_f((&param_124));
param_125 = _e468;
let _e469 = (*n_2);
param_126 = _e469;
let _e470 = gsWeb_f((&param_125), (&param_126), (&param_127));
param_128 = max((1.04f - _e470.x), 0f);
let _e474 = (*bar_3);
param_129 = _e474;
let _e475 = gsRod_f((&param_128), (&param_129));
return _e475;
}
fn gsThick_f(q_3: ptr<function, vec2<f32>>, build: ptr<function, i32>, seed: ptr<function, f32>, back: ptr<function, bool>) -> f32 {
var d_4: vec3<f32>;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: f32;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: vec2<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var w_2: vec2<f32>;
var param_154: f32;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: vec2<f32>;
var param_166: f32;
var param_167: f32;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: f32;
var param_178: f32;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: f32;
var param_183: f32;
var param_184: vec2<f32>;
var param_185: vec2<f32>;
var param_186: vec2<f32>;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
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
var phi_5821_: vec2<f32>;
var phi_5822_: f32;
var phi_5820_: f32;
var phi_5819_: f32;
var phi_5818_: f32;
var phi_5817_: f32;
var phi_5816_: f32;
let _e536 = (*q_3);
let _e537 = length(_e536);
let _e539 = (*q_3)[1u];
let _e541 = (*q_3)[0u];
let _e543 = atan2(_e539, (_e541 + 0.00001f));
let _e544 = gsOpen;
let _e546 = (0.42f - (0.2f * _e544));
let _e547 = (*build);
let _e549 = (*build);
if ((_e547 == 0i) || (_e549 == 5i)) {
let _e552 = (*build);
if (_e552 == 5i) {
let _e554 = (*q_3);
phi_5821_ = (_e554 * vec2<f32>(1.45f, 1f));
} else {
let _e556 = (*q_3);
phi_5821_ = _e556;
}
let _e558 = phi_5821_;
let _e559 = dot(_e558, _e558);
let _e560 = (1f - _e559);
gsIn = _e560;
phi_5822_ = 0f;
if (_e559 < 1f) {
let _e562 = sqrt(_e560);
let _e565 = vec3<f32>(_e558.x, _e558.y, _e562);
d_4 = _e565;
let _e566 = gsA;
let _e568 = (_e565.yz * _e566);
d_4[1u] = _e568.x;
d_4[2u] = _e568.y;
let _e573 = gsB;
let _e574 = d_4;
let _e576 = (_e574.xz * _e573);
d_4[0u] = _e576.x;
d_4[2u] = _e576.y;
let _e580 = (*seed);
let _e582 = select(3f, 4f, (_e580 > 0.5f));
let _e583 = gsT;
let _e586 = smoothstep(0f, (0.02f + (0.3f * _e583)), _e560);
let _e587 = d_4;
param_130 = _e587;
param_131 = _e582;
param_132 = _e546;
let _e588 = gsCell_f((&param_130), (&param_131), (&param_132));
let _e590 = (*back);
if _e590 {
let _e591 = (_e558 * 1.04f);
let _e595 = vec3<f32>(_e591.x, _e591.y, -(_e562));
d_4 = _e595;
let _e596 = gsA;
let _e598 = (_e595.yz * _e596);
d_4[1u] = _e598.x;
d_4[2u] = _e598.y;
let _e601 = gsB;
let _e602 = d_4;
let _e604 = (_e602.xz * _e601);
d_4[0u] = _e604.x;
d_4[2u] = _e604.y;
let _e607 = d_4;
param_133 = normalize(_e607);
param_134 = _e582;
param_135 = _e546;
let _e609 = gsCell_f((&param_133), (&param_134), (&param_135));
gsBack = (_e609 * _e586);
}
phi_5822_ = (_e588 * _e586);
}
let _e612 = phi_5822_;
param_136 = (sqrt(_e559) - 0.985f);
param_137 = 0.035f;
let _e615 = gsRod_f((&param_136), (&param_137));
let _e616 = max(_e612, _e615);
let _e617 = (*build);
if (_e617 == 5i) {
let _e619 = (*q_3)[0u];
let _e620 = (*q_3)[1u];
let _e623 = gsLong;
param_138 = vec2<f32>(_e619, abs(_e620));
param_139 = vec2<f32>(0f, 0.95f);
param_140 = vec2<f32>(0f, (1.25f + (0.35f * _e623)));
param_141 = 0.08f;
param_142 = 0.012f;
let _e627 = gsStick_f((&param_138), (&param_139), (&param_140), (&param_141), (&param_142));
return max(_e616, _e627);
}
let _e632 = floor(((_e543 * 1.7507043f) + 0.5f));
let _e635 = (_e543 - (_e632 * 0.5711987f));
let _e640 = gsLong;
let _e644 = (*seed);
param_143 = (vec2<f32>(cos(_e635), sin(_e635)) * _e537);
param_144 = vec2<f32>(0.97f, 0f);
param_145 = vec2<f32>(((1.2f + (0.28f * _e640)) + (0.14f * sin(((_e632 * 2f) + (_e644 * 9f))))), 0f);
param_146 = 0.06f;
param_147 = 0.012f;
let _e651 = gsStick_f((&param_143), (&param_144), (&param_145), (&param_146), (&param_147));
return max(_e616, _e651);
}
let _e653 = (*build);
if (_e653 == 1i) {
gsIn = (1f - _e537);
let _e656 = (_e537 * 5f);
let _e657 = floor(_e656);
param_148 = (0.5f - abs((fract(_e656) - 0.5f)));
param_149 = 0.16f;
let _e662 = gsRod_f((&param_148), (&param_149));
param_150 = ((_e537 - 1f) * 4f);
param_151 = 0.16f;
let _e667 = gsRod_f((&param_150), (&param_151));
let _e670 = ((_e662 * step(_e537, 1f)) + (_e667 * step(1f, _e537)));
let _e672 = (5f + (_e657 * 6f));
phi_5820_ = _e670;
if ((_e537 < 1f) && (_e657 > 0f)) {
param_152 = (((((0.5f - abs((fract((((_e543 * 0.15915494f) * _e672) + (_e657 * 0.37f))) - 0.5f))) * 6.2831855f) * _e537) / _e672) * 5f);
param_153 = 0.15f;
let _e688 = gsRod_f((&param_152), (&param_153));
phi_5820_ = max(_e670, (0.8f * _e688));
}
let _e692 = phi_5820_;
return (_e692 * (1f - (0.3f * _e537)));
}
let _e696 = (*build);
if (_e696 == 2i) {
let _e702 = (fract(((_e543 * 0.4774648f) + 0.5f)) - 0.5f);
let _e704 = (_e702 * 2.0943952f);
let _e708 = (vec2<f32>(cos(_e704), sin(_e704)) * _e537);
w_2 = _e708;
let _e710 = w_2[0u];
let _e711 = clamp(_e710, 0f, 1f);
let _e721 = (length((_e708 - vec2<f32>((_e711 * 0.82f), 0f))) - ((0.25f - (0.1f * _e711)) + (0.22f * smoothstep(0.45f, 0.95f, _e711))));
gsIn = (_e721 * -4f);
param_154 = abs(_e721);
param_155 = 0.035f;
let _e725 = gsRod_f((&param_154), (&param_155));
phi_5819_ = _e725;
if (_e721 < 0f) {
let _e727 = (*q_3);
param_156 = (_e727 * 7f);
param_157 = (_e546 * 1.3f);
let _e730 = gsHex_f((&param_156), (&param_157));
phi_5819_ = max(_e725, (_e730 * 0.8f));
}
let _e734 = phi_5819_;
let _e735 = gsLong;
param_158 = _e708;
param_159 = vec2<f32>(1.1f, 0f);
param_160 = vec2<f32>((1.2f + (0.2f * _e735)), 0f);
param_161 = 0.05f;
param_162 = 0.01f;
let _e739 = gsStick_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162));
return max(_e734, _e739);
}
let _e741 = (*build);
if (_e741 == 3i) {
let _e743 = (*q_3)[1u];
let _e746 = clamp(((0.72f - _e743) * 0.70422536f), 0f, 1f);
let _e757 = (((0.72f * sqrt(_e746)) * (0.9f - (0.1f * cos((_e746 * 18f))))) * (1f - ((0.15f * _e746) * _e746)));
phi_5817_ = 0f;
if ((_e743 < 0.72f) && (_e743 > -0.72f)) {
let _e761 = (*q_3)[0u];
gsIn = ((_e757 - abs(_e761)) * 2f);
let _e765 = (*q_3)[0u];
param_163 = abs((abs(_e765) - _e757));
param_164 = 0.04f;
let _e769 = gsRod_f((&param_163), (&param_164));
let _e770 = (*q_3)[0u];
phi_5818_ = _e769;
if (abs(_e770) < _e757) {
let _e773 = (*q_3)[0u];
param_165 = vec2<f32>((asin(clamp((_e773 / max(_e757, 0.001f)), -1f, 1f)) * 3.4f), (_e743 * 7f));
param_166 = (_e546 * 1.2f);
let _e782 = gsHex_f((&param_165), (&param_166));
param_167 = abs((abs((_e746 - 0.43f)) - 0.26f));
param_168 = 0.03f;
let _e791 = gsRod_f((&param_167), (&param_168));
phi_5818_ = max(max(_e769, ((_e782 * 0.85f) * smoothstep(-0.72f, -0.64f, _e743))), _e791);
}
let _e794 = phi_5818_;
phi_5817_ = _e794;
}
let _e796 = phi_5817_;
let _e797 = gsLong;
let _e801 = (*q_3);
param_169 = _e801;
param_170 = vec2<f32>(0f, 0.7f);
param_171 = vec2<f32>(0.08f, (1f + (0.3f * _e797)));
param_172 = 0.06f;
param_173 = 0.012f;
let _e802 = gsStick_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173));
let _e804 = (*q_3)[0u];
let _e807 = gsLong;
param_174 = vec2<f32>(abs(_e804), _e743);
param_175 = vec2<f32>(0.5f, -0.7f);
param_176 = vec2<f32>(0.72f, (-1.05f - (0.2f * _e807)));
param_177 = 0.055f;
param_178 = 0.012f;
let _e811 = gsStick_f((&param_174), (&param_175), (&param_176), (&param_177), (&param_178));
let _e812 = gsLong;
let _e816 = (*q_3);
param_179 = _e816;
param_180 = vec2<f32>(0.06f, -0.7f);
param_181 = vec2<f32>(0.02f, (-1f - (0.2f * _e812)));
param_182 = 0.05f;
param_183 = 0.012f;
let _e817 = gsStick_f((&param_179), (&param_180), (&param_181), (&param_182), (&param_183));
return max(max(_e796, _e802), max(_e811, _e817));
}
let _e820 = (*build);
if (_e820 == 4i) {
let _e825 = floor(((_e543 * 2.2281692f) + 0.5f));
let _e828 = (_e543 - (_e825 * 0.44879898f));
let _e829 = gsLong;
let _e839 = (vec2<f32>(cos(_e828), sin(_e828)) * _e537);
param_184 = _e839;
param_185 = vec2<f32>(0.05f, 0f);
param_186 = vec2<f32>(((0.9f + (0.3f * _e829)) + (0.22f * cos((_e825 * 3.1415927f)))), 0f);
param_187 = 0.045f;
param_188 = 0.012f;
let _e841 = gsStick_f((&param_184), (&param_185), (&param_186), (&param_187), (&param_188));
param_189 = _e839;
param_190 = vec2<f32>(0.4f, -0.1f);
param_191 = vec2<f32>(0.4f, 0.1f);
param_192 = 0.03f;
param_193 = 0.03f;
let _e842 = gsStick_f((&param_189), (&param_190), (&param_191), (&param_192), (&param_193));
param_194 = _e537;
param_195 = 0.16f;
let _e844 = gsRod_f((&param_194), (&param_195));
return max(max(_e841, _e842), _e844);
}
let _e846 = (*q_3)[0u];
let _e847 = (*q_3)[0u];
let _e850 = clamp((1f - (_e846 * _e847)), 0f, 1f);
let _e855 = (*q_3)[1u];
let _e857 = (abs(_e855) - ((0.3f * _e850) * (1f + (0.25f * _e850))));
let _e858 = (*q_3)[0u];
if (abs(_e858) > 1.05f) {
return 0f;
}
gsIn = (_e857 * -3f);
param_196 = abs(_e857);
param_197 = 0.035f;
let _e864 = gsRod_f((&param_196), (&param_197));
phi_5816_ = _e864;
if (_e857 < 0f) {
let _e866 = (*q_3)[1u];
param_198 = _e866;
param_199 = 0.03f;
let _e867 = gsRod_f((&param_198), (&param_199));
let _e869 = (*q_3)[0u];
let _e871 = (*q_3)[1u];
param_200 = (0.5f - abs((fract(((_e869 * 11f) + (abs(_e871) * 1.5f))) - 0.5f)));
param_201 = 0.22f;
let _e879 = gsRod_f((&param_200), (&param_201));
let _e881 = (*q_3)[1u];
phi_5816_ = max(max(_e864, _e867), ((0.6f * _e879) * smoothstep(0.05f, 0.09f, abs(_e881))));
}
let _e887 = phi_5816_;
let _e888 = (*q_3)[0u];
return (_e887 * (1f - smoothstep(0.97f, 1.05f, abs(_e888))));
}
fn hash11_f(n_3: ptr<function, f32>) -> f32 {
let _e459 = (*n_3);
return fract((sin((_e459 * 127.1f)) * 43758.547f));
}
fn gsAt_f(i: ptr<function, i32>) -> vec4<f32> {
var a_2: vec4<f32>;
let _e461 = (*i);
let _e463 = table_0[_e461];
a_2 = _e463;
let _e464 = gsInner;
if (_e464 <= 0f) {
return _e463;
}
let _e467 = (*i);
let _e478 = (*i);
let _e484 = gsInner;
let _e486 = mix(_e463.xyz, vec3<f32>(((f32((_e467 - (i32(floor((f32(_e467) / f32(7i)))) * 7i))) - 3f) * 0.27f), ((f32((_e478 / 7i)) - 1.5f) * 0.245f), 0.09f), vec3(_e484));
let _e488 = a_2[3u];
return vec4<f32>(_e486.x, _e486.y, _e486.z, _e488);
}
fn rot_f(a_3: ptr<function, f32>) -> mat2x2<f32> {
let _e459 = (*a_3);
let _e460 = cos(_e459);
let _e461 = (*a_3);
let _e462 = sin(_e461);
return mat2x2<f32>(vec2<f32>(_e460, -(_e462)), vec2<f32>(_e462, _e460));
}
fn gsSlide_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_202: f32;
var gh: vec2<f32>;
var param_203: vec2<f32>;
var gc: vec2<f32>;
var gd: vec2<f32>;
var param_204: vec2<f32>;
var A_1: vec4<f32>;
var param_205: i32;
var s: vec4<f32>;
var param_206: i32;
var param_207: f32;
var param_208: f32;
var here: vec4<f32>;
var param_209: vec2<f32>;
var param_210: f32;
var param_211: f32;
var u: vec2<f32>;
var param_212: f32;
var param_213: f32;
var param_214: vec2<f32>;
var param_215: i32;
var param_216: f32;
var param_217: bool;
var param_218: vec2<f32>;
var param_219: i32;
var param_220: f32;
var param_221: bool;
var param_222: f32;
var phi_5825_: vec3<f32>;
var phi_5834_: vec3<f32>;
var phi_5830_: f32;
var phi_5828_: f32;
var phi_5838_: i32;
var phi_5837_: f32;
var phi_5836_: i32;
var phi_5879_: i32;
var phi_5878_: f32;
var local_2: i32;
var local_3: f32;
var local_4: i32;
var local_5: i32;
var local_6: i32;
var phi_5839_: f32;
var phi_5840_: f32;
var phi_5841_: f32;
var phi_5842_: f32;
var local_7: i32;
var phi_5847_: f32;
var phi_5848_: f32;
var phi_5860_: f32;
var phi_5859_: f32;
var phi_5876_: vec3<f32>;
var local_8: i32;
var phi_5874_: f32;
var local_9: i32;
var local_10: f32;
let _e490 = given.uRes[0u];
let _e493 = given.uRes[1u];
let _e499 = (*p_6)[0u];
(*p_6)[0u] = (_e499 - (0.34f * (1f - smoothstep(0.6f, 1f, (_e490 / _e493)))));
let _e502 = given.uTime;
let _e513 = (*p_6);
(*p_6) = (_e513 + (vec2<f32>(sin((6.2831855f * fract((_e502 * 0.007142857f)))), cos((6.2831855f * fract((_e502 * 0.005263158f))))) * 0.02f));
let _e516 = given.uLoop;
let _e522 = given.uCue;
let _e526 = ((2.35f + (0.3f * sin((6.2831855f * _e516)))) + ((5.6f * _e522) * (1f - _e522)));
let _e527 = gsPx;
let _e530 = vec2<f32>(cos(_e526), sin(_e526));
let _e531 = (*p_6);
let _e533 = (_e531 - (_e530 * 0.25f));
let _e535 = given.uTone;
let _e539 = dot(_e533, _e533);
let _e542 = given.uMic;
let _e554 = (mix(vec3<f32>(0.47f, 0.525f, 0.56f), (vec3<f32>(0.84f, 0.868f, 0.875f) + vec3((0.05f * _e535))), vec3(exp((-(_e539) * (1.9f - (0.3f * _e542)))))) * (1f + ((0.1f * _e522) * exp((_e539 * -5f)))));
let _e555 = dot(_e554, vec3<f32>(0.333f, 0.333f, 0.333f));
let _e556 = gsDark;
phi_5825_ = _e554;
if (_e556 > 0f) {
let _e560 = given.uKind[0i];
let _e565 = gsDark;
phi_5825_ = mix(_e554, (_e560 * (0.05f + ((0.3f * _e555) * _e555))), vec3(_e565));
}
let _e569 = phi_5825_;
let _e570 = gsDay;
phi_5834_ = _e569;
if (_e570 > 0f) {
let _e574 = given.uKind[4i];
let _e578 = gsDay;
phi_5834_ = mix(_e569, (_e574 * (0.35f + (0.75f * _e555))), vec3(_e578));
}
let _e582 = phi_5834_;
let _e583 = gsCrowd;
let _e584 = gsNear;
let _e586 = gsSink;
phi_5830_ = _e527;
if (((_e583 + _e584) + _e586) > 0f) {
let _e589 = gsCrowd;
let _e592 = gsNear;
let _e595 = ((1f + (1.25f * _e589)) * (1f - (0.6f * _e592)));
let _e596 = (*p_6);
let _e598 = gsNear;
(*p_6) = ((_e596 * _e595) + (vec2<f32>(0.1f, 0.06f) * _e598));
let _e603 = gsSink;
let _e606 = (*p_6)[1u];
(*p_6)[1u] = (_e606 + ((0.02f * _e502) * _e603));
let _e608 = (*p_6)[1u];
let _e611 = floor(((_e608 * 0.9259259f) + 0.5f));
let _e617 = gsCrowd;
let _e618 = gsSink;
let _e622 = (*p_6)[0u];
(*p_6)[0u] = (_e622 + ((0.83f * (_e611 - (floor((_e611 / 2f)) * 2f))) * min((_e617 + _e618), 1f)));
let _e624 = gsCrowd;
let _e625 = gsSink;
if ((_e624 + _e625) > 0f) {
let _e629 = (*p_6)[1u];
(*p_6)[1u] = (_e629 - (1.08f * _e611));
let _e631 = (*p_6)[0u];
let _e636 = (*p_6)[0u];
(*p_6)[0u] = (_e636 - (2.5f * floor(((_e631 * 0.4f) + 0.5f))));
}
phi_5830_ = (_e527 * _e595);
}
let _e639 = phi_5830_;
param_202 = 0.5f;
let _e640 = rot_f((&param_202));
let _e641 = (*p_6);
let _e643 = ((_e640 * _e641) * 9f);
let _e644 = floor(_e643);
param_203 = (_e644 + vec2<f32>(2f, 2f));
let _e646 = hash22_f((&param_203));
gh = _e646;
let _e648 = normalize((_e646 - vec2<f32>(0.5003f, 0.5003f)));
gc = _e648;
let _e650 = gc[1u];
let _e653 = gc[0u];
gd = (mat2x2<f32>(_e648, vec2<f32>(-(_e650), _e653)) * ((fract(_e643) - vec2<f32>(0.5f, 0.5f)) - ((_e646.yx - vec2<f32>(0.5f, 0.5f)) * 0.4f)));
let _e666 = gh[0u];
let _e670 = gh[1u];
let _e671 = ((step(0.6f, _e666) * 0.24f) * _e670);
let _e673 = gd[0u];
let _e679 = gd[0u];
let _e682 = gd[0u];
gd[0u] = (_e682 - clamp(_e679, -(_e671), _e671));
if (_e671 > 0f) {
phi_5828_ = (0.004f + (0.014f * clamp((((_e673 / max(_e671, 0.001f)) * 0.5f) + 0.5f), 0f, 1f)));
} else {
let _e687 = gh[1u];
let _e689 = gh[1u];
phi_5828_ = (0.012f + ((0.04f * _e687) * _e689));
}
let _e693 = phi_5828_;
let _e695 = gh[1u];
let _e699 = ((_e639 * 9f) + (0.035f * fract((_e695 * 7f))));
let _e700 = gd;
let _e701 = length(_e700);
param_204 = (_e644 + vec2<f32>(9f, 9f));
let _e703 = hash21_f((&param_204));
let _e707 = (_e693 + _e699);
let _e720 = (_e582 * (1f - ((((0.4f * step(0.5f, _e703)) * _e693) / _e707) * ((1f - smoothstep((_e693 - _e699), _e707, _e701)) - (0.9f * (1f - smoothstep(0f, (_e693 * 0.7f), (_e701 + _e699))))))));
phi_5838_ = 0i;
phi_5837_ = 1000f;
phi_5836_ = 0i;
loop {
let _e722 = phi_5838_;
let _e724 = phi_5837_;
let _e726 = phi_5836_;
local_2 = _e722;
local_3 = _e724;
local_4 = _e722;
local_5 = _e722;
local_6 = _e722;
local_7 = _e722;
local_8 = _e722;
if (_e726 < 26i) {
param_205 = _e726;
let _e728 = gsAt_f((&param_205));
A_1 = _e728;
let _e729 = (*p_6);
let _e731 = (_e729 - _e728.xy);
let _e734 = A_1[2u];
let _e735 = A_1[2u];
let _e737 = (dot(_e731, _e731) / (_e734 * _e735));
phi_5879_ = _e722;
phi_5878_ = _e724;
if (_e737 < _e724) {
phi_5879_ = _e726;
phi_5878_ = _e737;
}
let _e740 = phi_5879_;
let _e742 = phi_5878_;
local_9 = _e740;
local_10 = _e742;
continue;
} else {
break;
}
continuing {
let _e1220 = local_9;
phi_5838_ = _e1220;
let _e1223 = local_10;
phi_5837_ = _e1223;
phi_5836_ = (_e726 + 1i);
}
}
let _e744 = (*p_6);
let _e749 = given.uHits;
let _e752 = ((length((_e744 - vec2<f32>(-0.37f, 0.09f))) - 0.1f) - ((1f - _e749) * 0.3f));
let _e755 = given.uOwn[2i];
let _e758 = exp2((0.5f * abs(_e755)));
let _e761 = given.uKind[4i];
let _e769 = ((((_e761 * 0.6f) + vec3<f32>(0.3f, 0.3f, 0.3f)) * exp(((-(_e752) * _e752) * 800f))) * _e749);
let _e771 = local_2;
let _e774 = table_0[_e771][3u];
let _e775 = i32(_e774);
let _e786 = gsThorn;
let _e791 = local_3;
if (_e791 > (select(2.65f, 2.05f, ((_e775 - (i32(floor((f32(_e775) / f32(5i)))) * 5i)) == 1i)) * ((_e758 * _e758) + (1.6f * _e786)))) {
return (_e720 + (_e769 * 0.06f));
}
let _e796 = local_4;
param_206 = _e796;
let _e797 = gsAt_f((&param_206));
s = _e797;
let _e798 = (*p_6);
let _e802 = s[2u];
let _e804 = local_5;
let _e805 = f32(_e804);
param_207 = (_e805 + 0.7f);
let _e807 = hash11_f((&param_207));
param_208 = (_e805 + 5.3f);
let _e809 = hash11_f((&param_208));
let _e811 = local_6;
let _e818 = (_e811 - (i32(floor((f32(_e811) / f32(5i)))) * 5i));
let _e820 = s[3u];
let _e821 = i32(_e820);
if (_e818 == 0i) {
let _e824 = given.uDrone;
phi_5842_ = _e824;
} else {
if (_e818 == 1i) {
let _e827 = given.uPad;
phi_5841_ = _e827;
} else {
if (_e818 == 2i) {
let _e830 = given.uTexture;
phi_5840_ = _e830;
} else {
if (_e818 == 3i) {
let _e833 = given.uPhrase;
phi_5839_ = _e833;
} else {
let _e835 = given.uKeys;
phi_5839_ = _e835;
}
let _e837 = phi_5839_;
phi_5840_ = _e837;
}
let _e839 = phi_5840_;
phi_5841_ = _e839;
}
let _e841 = phi_5841_;
phi_5842_ = _e841;
}
let _e843 = phi_5842_;
let _e845 = s[0u];
let _e849 = s[1u];
param_209 = vec2<f32>((0.5f + (_e845 * 0.5f)), (0.5f - _e849));
let _e852 = piece_f((&param_209));
here = _e852;
let _e854 = local_7;
let _e861 = (_e854 - (i32(floor((f32(_e854) / f32(4i)))) * 4i));
if (_e861 == 0i) {
phi_5848_ = 0.05f;
} else {
if (_e861 == 2i) {
phi_5847_ = 1.25f;
} else {
phi_5847_ = (0.25f + (0.5f * _e809));
}
let _e867 = phi_5847_;
phi_5848_ = _e867;
}
let _e869 = phi_5848_;
let _e872 = (_e869 * (1f - (0.65f * _e843)));
param_210 = (_e805 * 0.04f);
let _e874 = band_f((&param_210));
gsOpen = clamp((_e874 * 1.2f), 0f, 1f);
let _e878 = given.uPhrase;
let _e879 = gsThorn;
gsLong = (_e878 + (1.2f * _e879));
let _e885 = given.uSpace;
let _e888 = (((_e872 * _e872) * 0.008f) * (0.7f + (0.6f * _e885)));
gsT = (((_e639 * 0.9f) + _e888) / _e802);
param_211 = ((_e807 * 6.2831855f) + (((_e809 - 0.5f) * 0.9f) * sin((6.2831855f * fract(((_e502 * 0.00625f) + _e807))))));
let _e902 = rot_f((&param_211));
u = ((_e902 * (_e798 - _e797.xy)) / vec2(_e802));
let _e906 = (_e902 * _e530);
if (_e755 != 0f) {
let _e911 = u;
u = (_e911 * exp2((vec2<f32>(1f, -1f) * (0.5f * _e755))));
}
param_212 = ((_e807 * 6f) + 0.3f);
let _e919 = rot_f((&param_212));
gsA = _e919;
let _e920 = (_e807 * 4f);
param_213 = _e920;
let _e921 = rot_f((&param_213));
gsB = _e921;
gsBack = 0f;
gsIn = -1f;
gsHole = 1f;
let _e922 = u;
param_214 = (_e922 + (_e906 * (((_e639 + (_e888 * 0.5f)) * 0.8f) / _e802)));
param_215 = _e821;
param_216 = _e807;
param_217 = false;
let _e925 = gsThick_f((&param_214), (&param_215), (&param_216), (&param_217));
let _e926 = u;
param_218 = _e926;
param_219 = _e821;
param_220 = _e807;
param_221 = true;
let _e927 = gsThick_f((&param_218), (&param_219), (&param_220), (&param_221));
let _e928 = gsLost;
phi_5860_ = _e925;
phi_5859_ = _e927;
if (_e928 > 0f) {
let _e931 = u[0u];
let _e932 = (_e807 * 40f);
let _e936 = u[1u];
let _e940 = u[0u];
let _e942 = u[1u];
let _e948 = u[1u];
let _e954 = gsLost;
let _e959 = smoothstep(-0.02f, 0.02f, ((((((_e931 * cos(_e932)) + (_e936 * sin(_e932))) + (0.1f * sin(((_e940 * 9f) + (_e942 * 5f))))) + (0.06f * sin((_e948 * 17f)))) + 1.25f) - ((1.15f * _e954) * (0.5f + _e809))));
let _e960 = gsLost;
gsHole = (1f - (0.7f * _e960));
let _e965 = gsIn;
gsIn = mix(-1f, _e965, _e959);
let _e967 = gsBack;
gsBack = (_e967 * _e959);
phi_5860_ = (_e925 * _e959);
phi_5859_ = (_e927 * _e959);
}
let _e970 = phi_5860_;
let _e972 = phi_5859_;
let _e973 = (_e970 - _e972);
let _e976 = (1f / (1f + (90f * _e888)));
let _e978 = clamp((_e972 * 5f), 0f, 1f);
let _e983 = abs(_e973);
let _e985 = max(((_e978 * (1f - smoothstep(0.1f, 0.75f, _e972))) * 0.38f), (_e983 * 1.2f));
let _e986 = gsT;
let _e989 = gsT;
let _e992 = gsIn;
let _e994 = (smoothstep((_e986 * -2f), (0.04f + (_e989 * 4f)), _e992) * _e976);
let _e995 = u;
let _e996 = dot(_e995, _e906);
let _e999 = given.uKind[_e818];
let _e1002 = ((_e999 * _e843) + _e852.xyz);
let _e1015 = gsHole;
let _e1025 = (1f - _e994);
let _e1029 = gsIn;
let _e1030 = max(_e1029, -2f);
let _e1041 = gsBack;
let _e1056 = clamp((_e972 * 3f), 0f, 1f);
let _e1071 = (_e985 * 0.55f);
let _e1080 = (((((((_e720 * (1f - ((((0.09f * _e1015) * (1f - smoothstep(0.75f, 1.2f, length((_e995 + (_e906 * 0.22f)))))) * select(0.3f, 1f, ((_e821 < 2i) || (_e821 == 5i)))) * _e1025))) * (1f - (_e994 * ((0.06f + (0.16f * exp((_e1030 * -6f)))) - (0.12f * _e996))))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(0.34f, 0.31f, 0.28f) * _e1041) * _e976))) * (vec3<f32>(1f, 1f, 1f) - ((vec3<f32>(0.95f, 0.9f, 0.84f) * clamp(((_e985 * 1.1f) - 0.04f), 0f, 1f)) * _e976))) * (1f - (((0.14f - (0.13f * _e996)) * _e1056) * _e976))) + ((vec3<f32>(1f, 0.985f, 0.95f) * ((((_e972 * _e972) * _e972) * (0.36f + (0.16f * _e996))) - (_e973 * 0.4f))) * _e976)) + (((((_e1002 - vec3(dot(_e1002, vec3<f32>(0.333f, 0.333f, 0.333f)))) * 1.9f) / vec3((1f + (0.5f * dot(_e1002, vec3<f32>(1f, 1f, 1f)))))) * (((_e1071 - (_e973 * 1.1f)) + (0.05f * _e972)) + (0.05f * _e994))) * _e976));
let _e1081 = gsDark;
let _e1082 = gsChalk;
let _e1084 = gsPane;
let _e1086 = gsGlow;
let _e1088 = gsBack2_;
phi_5876_ = _e1080;
if (((((_e1081 + _e1082) + _e1084) + _e1086) + _e1088) > 0f) {
param_222 = _e920;
let _e1091 = kindColour_f((&param_222));
let _e1092 = mix(_e999, _e1091, vec3<f32>(0.35f, 0.35f, 0.35f));
let _e1096 = here[3u];
let _e1098 = ((0.6f + (0.6f * _e843)) + (0.8f * _e1096));
let _e1102 = gsDark;
let _e1103 = gsChalk;
let _e1117 = (_e1080 + ((((mix(vec3<f32>(0.7f, 0.8f, 0.85f), _e1092, vec3<f32>(0.65f, 0.65f, 0.65f)) * (_e1102 * (1f - _e1103))) * ((((_e972 * 0.5f) + _e1071) + (_e983 * 0.9f)) + (0.06f * _e994))) * _e976) * _e1098));
let _e1123 = gsDark;
let _e1128 = gsPane;
let _e1134 = mix(_e1117, mix((_e1117 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e1092 * 0.9f))), ((_e1092 * _e1098) * 0.75f), vec3((0.35f + (0.4f * _e1123)))), vec3((((_e1128 * _e994) * (1f - _e1056)) * 0.9f)));
let _e1150 = gsChalk;
let _e1157 = gsIn;
let _e1158 = clamp(_e1157, 0f, 1f);
let _e1159 = gsGlow;
let _e1164 = u;
let _e1165 = length(_e1164);
let _e1175 = gsDay;
let _e1180 = (mix(_e1134, mix(mix(_e1134, (_e1092 * 0.22f), vec3((0.85f * _e994))), (((_e1092 * (0.55f + (0.8f * clamp((0.55f - (_e973 * 5f)), 0f, 1f)))) * (0.85f + (0.3f * _e843))) * (0.8f + (0.35f * _e996))), vec3(_e978)), vec3((_e1150 * clamp(max(_e994, (_e972 * 6f)), 0f, 1f)))) + ((((_e1092 * _e1159) * ((((0.85f * _e1158) * _e1158) * _e994) + ((0.35f * exp((-2.2f * _e1165))) * _e1025))) * (0.4f + (0.9f * _e1098))) * (0.35f + (0.65f * (1f - _e1175)))));
let _e1189 = gsBack2_;
let _e1193 = gsBack;
phi_5876_ = mix(_e1180, ((_e1180 * 0.16f) + (((_e761 * 0.4f) * smoothstep(0.75f, 1.05f, _e1165)) * clamp((_e972 * 2f), 0f, 1f))), vec3((_e1189 * clamp((((_e972 * 4f) + (_e994 * 0.75f)) - (_e1193 * 0.2f)), 0f, 1f))));
}
let _e1201 = phi_5876_;
let _e1205 = local_8;
if (_e1205 == 0i) {
phi_5874_ = (0.45f * _e994);
} else {
phi_5874_ = 0f;
}
let _e1209 = phi_5874_;
return clamp((_e1201 + (_e769 * ((0.06f + (0.9f * _e972)) + _e1209))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var phi_5882_: vec3<f32>;
var phi_5883_: vec3<f32>;
let _e464 = given.uOwn[0i];
gsCrowd = max(_e464, 0f);
gsNear = max(-(_e464), 0f);
let _e470 = given.uOwn[1i];
gsThorn = max(_e470, 0f);
gsBald = max(-(_e470), 0f);
let _e476 = given.uOwn[3i];
gsDay = max(_e476, 0f);
gsDark = max(-(_e476), 0f);
let _e482 = given.uOwn[4i];
gsChalk = max(_e482, 0f);
gsPane = max(-(_e482), 0f);
let _e488 = given.uOwn[5i];
gsLost = max(_e488, 0f);
gsInner = max(-(_e488), 0f);
let _e494 = given.uOwn[6i];
gsGlow = max(_e494, 0f);
gsBack2_ = max(-(_e494), 0f);
let _e500 = given.uOwn[7i];
gsSink = max(_e500, 0f);
gsHatch = max(-(_e500), 0f);
let _e506 = given.uRes[1u];
gsPx = (1f / _e506);
let _e508 = gsInner;
gsRi = (0.112f + (0.105f * _e508));
gsFar = 4.6f;
let _e512 = given.uVar;
if (_e512 > 0.5f) {
let _e514 = (*p_7);
param_223 = _e514;
let _e515 = gsSlide_f((&param_223));
phi_5882_ = _e515;
} else {
let _e516 = (*p_7);
param_224 = _e516;
let _e517 = gsLattice_f((&param_224));
phi_5882_ = _e517;
}
let _e519 = phi_5882_;
let _e520 = gsHatch;
phi_5883_ = _e519;
if (_e520 > 0f) {
let _e524 = (1f - clamp(dot(_e519, vec3<f32>(0.333f, 0.333f, 0.333f)), 0f, 1f));
let _e525 = (*p_7);
param_225 = (_e525 * 6f);
let _e527 = noise_f((&param_225));
let _e528 = (0.05f * _e527);
let _e529 = (150f / _e506);
let _e530 = (0.1f + _e529);
let _e532 = (*p_7)[0u];
let _e535 = (*p_7)[1u];
let _e544 = (*p_7)[0u];
let _e546 = (*p_7)[1u];
let _e555 = (-0.1f - _e529);
let _e556 = (_e524 * 2.2f);
let _e568 = given.uKind[4i];
let _e572 = given.uKind[0i];
let _e577 = gsHatch;
phi_5883_ = mix(_e519, mix((_e568 * 1.02f), mix((_e572 * 0.45f), _e519, vec3<f32>(0.25f, 0.25f, 0.25f)), vec3(max(max(smoothstep(_e555, _e530, ((_e556 - 0.55f) - (abs((fract(((((_e532 * 0.6f) + (_e535 * 0.8f)) + _e528) * 74f)) - 0.5f)) * 2f))), smoothstep(_e555, _e530, ((_e556 - 0.85f) - (abs((fract(((((_e544 * 0.8f) - (_e546 * 0.6f)) + _e528) * 74f)) - 0.5f)) * 2f)))), smoothstep(0.36f, 0.5f, _e524)))), vec3(_e577));
}
let _e581 = phi_5883_;
return _e581;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_226: f32;
var phi_5884_: f32;
let _e462 = given.uStand[0u];
param_226 = _e462;
let _e463 = rot_f((&param_226));
let _e464 = (*p_8);
(*p_8) = (_e463 * _e464);
let _e468 = given.uBend[0u];
if (_e468 > 1.5f) {
let _e470 = (6.2831855f / _e468);
let _e471 = (*p_8);
let _e472 = length(_e471);
if (_e472 > 0.00001f) {
let _e475 = (*p_8)[1u];
let _e477 = (*p_8)[0u];
phi_5884_ = atan2(_e475, _e477);
} else {
phi_5884_ = 0f;
}
let _e480 = phi_5884_;
let _e487 = abs(((_e480 - (floor((_e480 / _e470)) * _e470)) - (3.1415927f / _e468)));
(*p_8) = (vec2<f32>(cos(_e487), sin(_e487)) * _e472);
}
let _e494 = given.uBend[1u];
let _e496 = (*p_8);
let _e497 = (*p_8);
let _e502 = (*p_8);
(*p_8) = (_e502 * max(0.2f, (1f + ((0.55f * _e494) * dot(_e496, _e497)))));
let _e506 = given.uBend[2u];
let _e509 = (*p_8)[1u];
let _e512 = given.uTime;
let _e516 = (*p_8)[1u];
let _e524 = (*p_8)[0u];
let _e529 = (*p_8)[0u];
let _e538 = (*p_8);
(*p_8) = (_e538 + (vec2<f32>((sin(((_e509 * 9f) + (_e512 * 0.53f))) + (0.6f * sin(((_e516 * 21f) - (_e512 * 0.71f))))), (sin(((_e524 * 8f) - (_e512 * 0.47f))) + (0.6f * sin(((_e529 * 19f) + (_e512 * 0.67f)))))) * (0.02f * _e506)));
let _e540 = (*p_8);
let _e543 = given.uStand[3u];
let _e547 = given.uStand;
return ((_e540 / vec2(_e543)) + _e547.yz);
}
fn main_1() {
var param_227: vec2<f32>;
var param_228: vec2<f32>;
var param_229: vec3<f32>;
var param_230: vec2<f32>;
var param_231: vec3<f32>;
var param_232: f32;
var param_233: vec3<f32>;
var param_234: vec2<f32>;
var phi_5711_: vec2<f32>;
var phi_5712_: vec3<f32>;
let _e467 = gl_FragCoord_1[0u];
let _e470 = given.uRes[1u];
let _e472 = gl_FragCoord_1[1u];
let _e474 = gl_FragCoord_1;
let _e479 = vec4<f32>(_e467, (_e470 - _e472), _e474.z, _e474.w).xy;
let _e481 = given.uRes;
let _e485 = ((_e479 - (_e481 * 0.5f)) / vec2(_e470));
let _e487 = given.uSize;
let _e490 = (_e485 / vec2((0.5f + _e487)));
let _e492 = given.uWorld;
let _e493 = (_e492 > 0.5f);
phi_5711_ = _e490;
if _e493 {
param_227 = _e490;
let _e494 = worldStand_f((&param_227));
phi_5711_ = _e494;
}
let _e496 = phi_5711_;
param_228 = _e496;
let _e497 = render_f((&param_228));
let _e498 = max(_e497, vec3<f32>(0f, 0f, 0f));
phi_5712_ = _e498;
if _e493 {
param_229 = _e498;
param_230 = _e485;
let _e499 = worldColour_f((&param_229), (&param_230));
phi_5712_ = _e499;
}
let _e501 = phi_5712_;
param_231 = _e501;
let _e503 = given.uHue;
param_232 = _e503;
let _e504 = hueShift_f((&param_231), (&param_232));
param_233 = _e504;
let _e505 = grade_f((&param_233));
let _e507 = given.uTime;
param_234 = (_e479 + vec2((fract(_e507) * 91.7f)));
let _e512 = hash21_f((&param_234));
let _e517 = clamp((_e505 + vec3(((_e512 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e517.x, _e517.y, _e517.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
