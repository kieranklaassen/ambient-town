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
var<private> wfDye: f32;
var<private> wfNight: f32;
var<private> wfRime: f32;
var<private> wfGale: f32;
var<private> wfWet: f32;
var<private> wfLeaf: f32;
var<private> wfCap: f32;
var<private> wfW: f32;
var<private> wfN2_: f32;
var<private> wfLoopA: f32;
var<private> wfLoopX: f32;
var<private> wfSun: f32;
var<private> wfSoil: f32;
var<private> wfPx: f32;
var<private> wfMany: f32;
var<private> wfNear: f32;
var<private> wfFew: f32;
var<private> wfFar: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e456 = (*p);
(*p) = fract((_e456 * vec2<f32>(105.354f, 406.228f)));
let _e459 = (*p);
let _e460 = (*p);
let _e463 = (*p);
(*p) = (_e463 + vec2(dot(_e459, (_e460 + vec2<f32>(47.04f, 47.04f)))));
let _e467 = (*p)[0u];
let _e469 = (*p)[1u];
return fract((_e467 * _e469));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e456 = (*c);
let _e464 = (*c)[2u];
let _e468 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e456.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e468)) * _e464);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e458 = (*c_1);
let _e463 = (*c_1);
let _e469 = (*c_1)[2u];
let _e471 = (*c_1)[1u];
let _e474 = mix(vec4<f32>(_e458.z, _e458.y, -1f, 0.6666667f), vec4<f32>(_e463.y, _e463.z, 0f, -0.33333334f), vec4(step(_e469, _e471)));
q = _e474;
let _e477 = (*c_1)[0u];
let _e482 = (*c_1)[0u];
let _e487 = q[0u];
let _e488 = (*c_1)[0u];
r = mix(vec4<f32>(_e474.x, _e474.y, _e474.w, _e477), vec4<f32>(_e482, _e474.y, _e474.z, _e474.x), vec4(step(_e487, _e488)));
let _e493 = r[0u];
let _e495 = r[3u];
let _e497 = r[1u];
let _e499 = (_e493 - min(_e495, _e497));
let _e501 = r[2u];
let _e502 = r[3u];
let _e503 = r[1u];
let _e510 = r[0u];
let _e513 = r[0u];
return vec3<f32>(abs((_e501 + ((_e502 - _e503) / ((6f * _e499) + 0.000001f)))), (_e499 / (_e510 + 0.000001f)), _e513);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5712_: bool;
let _e460 = given.uCalm;
let _e461 = (_e460 <= 0f);
phi_5712_ = _e461;
if _e461 {
let _e463 = given.uPull;
phi_5712_ = (_e463 <= 0f);
}
let _e466 = phi_5712_;
if _e466 {
let _e467 = (*c_2);
return _e467;
}
let _e468 = (*c_2);
param = _e468;
let _e469 = gradeToHsv_f((&param));
h = _e469;
let _e471 = given.uArcMid;
let _e473 = given.uArcWide;
let _e475 = h[0u];
let _e483 = h[1u];
let _e486 = h[2u];
param_1 = vec3<f32>(fract((_e471 + (_e473 * sin((6.2831855f * (_e475 - 0.32f)))))), (_e483 * 0.9f), _e486);
let _e488 = gradeToRgb_f((&param_1));
let _e489 = (*c_2);
let _e491 = given.uPull;
(*c_2) = mix(_e489, _e488, vec3(_e491));
let _e494 = (*c_2);
let _e496 = (*c_2);
(*c_2) = mix(_e496, vec3(dot(_e494, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e460));
let _e500 = min(_e460, 0.5f);
let _e501 = (*c_2);
return ((_e501 * (1f - (0.2f * _e500))) + vec3((0.024f * _e500)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e457 = (*turn);
let _e458 = (_e457 * 6.2831855f);
let _e459 = cos(_e458);
let _e460 = (*c_3);
let _e462 = (*c_3);
let _e467 = (*c_3);
return (((_e460 * _e459) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e462) * sin(_e458))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e467)) * (1f - _e459)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e456 = (*c_4);
return dot(_e456, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6230_: f32;
var phi_6231_: vec3<f32>;
var phi_6232_: f32;
let _e460 = (*c_5);
let _e464 = given.uTouch[0u];
(*c_5) = (min(_e460, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e464)));
let _e468 = (*c_5);
let _e471 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e468, vec3((1f + (select(1.1f, 0.7f, (_e471 < 0f)) * _e471)))), vec3<f32>(0f, 0f, 0f));
let _e479 = (*c_5);
param_2 = _e479;
let _e480 = worldLight_f((&param_2));
let _e483 = given.uTouch[3u];
phi_6230_ = _e480;
if (_e483 > 0f) {
let _e485 = (*c_5);
(*c_5) = max((_e485 + vec3((_e483 * (1f - (2f * min(_e480, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e493 = (*c_5);
param_3 = _e493;
let _e494 = worldLight_f((&param_3));
phi_6230_ = _e494;
}
let _e496 = phi_6230_;
let _e498 = given.uToned;
if (_e498 > 0f) {
let _e500 = clamp(_e496, 0f, 1f);
if (_e500 < 0.5f) {
let _e504 = given.uTones[0i];
let _e507 = given.uTones[1i];
phi_6231_ = mix(_e504, _e507, vec3(smoothstep(0f, 0.5f, _e500)));
} else {
let _e513 = given.uTones[1i];
let _e516 = given.uTones[2i];
phi_6231_ = mix(_e513, _e516, vec3(smoothstep(0.5f, 1f, _e500)));
}
let _e521 = phi_6231_;
let _e522 = (*c_5);
(*c_5) = mix(_e522, _e521, vec3(_e498));
}
let _e525 = (*c_5);
param_4 = _e525;
let _e526 = worldLight_f((&param_4));
let _e528 = (*c_5);
let _e531 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e526), _e528, vec3((1f + (select(1.2f, 1f, (_e531 < 0f)) * _e531)))), vec3<f32>(0f, 0f, 0f));
let _e541 = given.uMist[3u];
if (_e541 > 0f) {
let _e544 = (*p_1)[1u];
let _e546 = clamp((0.5f + _e544), 0f, 1f);
let _e548 = given.uMistFrom;
if (_e548 < 0f) {
phi_6232_ = mix(1f, (1f - _e546), -(_e548));
} else {
phi_6232_ = mix(1f, _e546, _e548);
}
let _e555 = phi_6232_;
let _e556 = (*c_5);
let _e558 = given.uMist;
(*c_5) = mix(_e556, _e558.xyz, vec3(clamp((_e541 * mix(1f, (1.4f * _e555), abs(_e548))), 0f, 1f)));
}
let _e567 = (*c_5);
let _e569 = given.uEdge;
let _e570 = (*p_1);
return (_e567 * (1f - (_e569 * smoothstep(0.3f, 1.05f, length((_e570 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e461 = (*p_2);
let _e462 = floor(_e461);
let _e463 = (*p_2);
let _e464 = fract(_e463);
f = ((_e464 * _e464) * (vec2<f32>(3f, 3f) - (_e464 * 2f)));
param_5 = _e462;
let _e469 = hash21_f((&param_5));
param_6 = (_e462 + vec2<f32>(1f, 0f));
let _e471 = hash21_f((&param_6));
let _e473 = f[0u];
param_7 = (_e462 + vec2<f32>(0f, 1f));
let _e476 = hash21_f((&param_7));
param_8 = (_e462 + vec2<f32>(1f, 1f));
let _e478 = hash21_f((&param_8));
let _e479 = f[0u];
let _e482 = f[1u];
return mix(mix(_e469, _e471, _e473), mix(_e476, _e478, _e479), _e482);
}
fn wfSq_f(x: ptr<function, f32>) -> f32 {
let _e456 = (*x);
let _e457 = (*x);
return (_e456 * _e457);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e456 = (*a);
let _e457 = cos(_e456);
let _e458 = (*a);
let _e459 = sin(_e458);
return mat2x2<f32>(vec2<f32>(_e457, -(_e459)), vec2<f32>(_e459, _e457));
}
fn wfWeather_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: f32;
var w: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: vec2<f32>;
var o: vec2<f32>;
var phi_6105_: i32;
var phi_6106_: i32;
let _e466 = given.uOwn[6i];
let _e467 = max(_e466, 0f);
let _e469 = max(-(_e466), 0f);
phi_6105_ = 0i;
loop {
let _e471 = phi_6105_;
if (_e471 < select(0i, 4i, (_e467 > 0f))) {
let _e475 = f32(_e471);
let _e477 = (5f + (4f * _e475));
let _e478 = (*p_3);
let _e482 = given.uTime;
let _e488 = wfGale;
let _e497 = ((_e478 * _e477) + vec2<f32>((((_e475 * 3.7f) + (0.4f * sin(((_e482 * 0.19f) + _e475)))) - (_e482 * (0.1f + (1.5f * _e488)))), (_e482 * (0.4f + (0.08f * _e475)))));
let _e498 = floor(_e497);
param_9 = (_e498 + vec2((_e475 * 19f)));
let _e502 = hash21_f((&param_9));
param_10 = ((_e502 * 6.3f) + (0.4f * sin(((_e482 * 0.5f) + (_e502 * 30f)))));
let _e510 = rot_f((&param_10));
let _e532 = (*c_6);
let _e535 = given.uKind[4i];
let _e540 = wfNight;
let _e543 = given.uHits;
let _e551 = wfPx;
(*c_6) = mix(_e532, (mix(_e535, vec3<f32>(1f, 1f, 1f), vec3((0.1f + (0.2f * _e502)))) * (1f - ((0.45f * _e540) * (1f - _e543)))), vec3(((((1f - smoothstep(-1f, 1f, ((length(((_e510 * ((((_e497 - _e498) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e502, fract((_e502 * 57.3f))) - vec2<f32>(0.5f, 0.5f)) * 0.44f)) - (vec2<f32>(sin(((_e482 * (0.5f + _e502)) + (_e502 * 40f))), 0f) * 0.1f))) * vec2<f32>(1f, 1.7f))) - (0.05f + (0.06f * fract((_e502 * 31f))))) / ((_e477 * _e551) + 0.02f)))) * step(fract((_e502 * 91f)), (_e467 * 0.62f))) * mix(0.95f, 0.5f, (_e475 * 0.33333334f))) * (0.78f + (0.22f * _e543)))));
continue;
} else {
break;
}
continuing {
phi_6105_ = (_e471 + 1i);
}
}
phi_6106_ = 0i;
loop {
let _e572 = phi_6106_;
if (_e572 < select(0i, 2i, (_e469 > 0f))) {
let _e576 = f32(_e572);
let _e578 = (8f + (4f * _e576));
let _e580 = (*p_3)[0u];
let _e582 = given.uTime;
let _e588 = (*p_3)[1u];
let _e590 = (*p_3)[0u];
w = vec2<f32>((_e580 - (_e582 * (0.021f - (0.005f * _e576)))), ((_e588 - 0.22f) - (0.07f * sin((((_e590 * 2f) + (_e582 * 0.05f)) + (_e576 * 2f))))));
let _e601 = w[0u];
let _e603 = w[1u];
let _e605 = (vec2<f32>(_e601, _e603) * _e578);
let _e606 = floor(_e605);
param_11 = (_e606 + vec2((31f * _e576)));
let _e610 = hash21_f((&param_11));
let _e611 = w[1u];
param_12 = (_e611 * 10f);
let _e613 = wfSq_f((&param_12));
let _e616 = w[0u];
param_13 = vec2<f32>(((_e616 * 1.7f) + (_e576 * 5f)), 3f);
let _e621 = noise_f((&param_13));
let _e631 = (((_e605 - _e606) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e610, fract((_e610 * 57.3f))) - vec2<f32>(0.5f, 0.5f)) * 0.4f));
o = _e631;
let _e633 = o[0u];
let _e634 = abs(_e633);
let _e639 = sin(((_e582 * (1.6f + _e610)) + (_e610 * 40f)));
let _e642 = o[1u];
let _e655 = wfPx;
let _e665 = wfPx;
let _e671 = (*c_6);
let _e672 = wfRime;
(*c_6) = mix(_e671, select(vec3<f32>(0.05f, 0.05f, 0.06f), vec3<f32>(0.95f, 0.95f, 0.95f), vec3((_e672 > 0.5f))), vec3(((max((clamp(((((0.026f * (1f - (_e634 * 5f))) - abs(((_e642 - ((0.1f + (_e639 * 0.275f)) * _e634)) + ((2.6f * _e634) * _e634)))) / (_e578 * _e655)) + 0.5f), 0f, 1f) * step(_e634, 0.2f)), clamp((((0.03f - length((_e631 * vec2<f32>(0.55f, 1.3f)))) / (_e578 * _e665)) + 0.5f), 0f, 1f)) * step(fract((_e610 * 91f)), ((_e469 * (exp(-(_e613)) * smoothstep(0.35f, 0.6f, _e621))) * 1.1f))) * (0.9f - (0.3f * _e576)))));
continue;
} else {
break;
}
continuing {
phi_6106_ = (_e572 + 1i);
}
}
let _e688 = (*c_6);
return _e688;
}
fn wfCrow_f(p_4: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>) -> f32 {
var q_1: vec2<f32>;
var b: vec2<f32>;
var param_14: f32;
var param_15: f32;
var f_1: vec2<f32>;
var param_16: f32;
let _e463 = (*p_4);
let _e464 = (*at);
let _e465 = (_e463 - _e464);
q_1 = _e465;
let _e467 = q_1[0u];
let _e471 = q_1[1u];
if (max(abs((_e467 - 0.1f)), abs((_e471 - 0.07f))) > 0.17f) {
return 0f;
}
param_14 = 0.55f;
let _e476 = rot_f((&param_14));
b = (_e476 * (_e465 - vec2<f32>(0f, 0.0085f)));
let _e480 = b[1u];
let _e483 = b[0u];
param_15 = (_e483 * 80f);
let _e485 = wfSq_f((&param_15));
let _e491 = b[0u];
let _e499 = q_1[1u];
let _e501 = q_1[0u];
let _e507 = q_1[0u];
let _e513 = b[0u];
b[0u] = (_e513 + 0.016f);
let _e515 = b[1u];
let _e518 = b[0u];
let _e524 = wfPx;
let _e529 = given.uHits;
let _e533 = (1f - _e529);
let _e534 = (*p_4);
let _e535 = (*at);
f_1 = ((_e534 - _e535) - vec2<f32>((0.005f + (0.2f * _e533)), ((0.012f + (0.16f * _e533)) - ((0.05f * _e533) * _e533))));
param_16 = -0.25f;
let _e546 = rot_f((&param_16));
let _e547 = f_1;
let _e548 = (_e546 * _e547);
f_1 = _e548;
let _e550 = f_1[0u];
let _e551 = abs(_e550);
let _e553 = f_1[1u];
let _e567 = wfPx;
let _e576 = wfPx;
return max((clamp(((-(min(min(min(max((abs(_e480) - (0.0052f * sqrt(max((1f - _e485), 0f)))), (abs(_e491) - 0.0125f)), (length((_e465 - vec2<f32>(0.0098f, 0.0165f))) - 0.0043f)), max((abs(((_e499 - 0.0165f) + (0.2f * (_e501 - 0.012f)))) - 0.0014f), (abs((_e507 - 0.0155f)) - 0.0028f))), max((abs(_e515) - 0.0024f), (abs(_e518) - 0.008f)))) / _e524) + 0.5f), 0f, 1f) * (1f - smoothstep(0f, 0.12f, _e529))), (max((clamp(((((0.0065f * clamp((1f - (_e551 * 29.411762f)), 0f, 1f)) - abs(((_e553 - ((0.5f - (0.7f * _e533)) * _e551)) + ((9f * _e551) * _e551)))) / _e567) + 0.5f), 0f, 1f) * step(_e551, 0.034f)), clamp((((0.0055f - length((_e548 * vec2<f32>(0.45f, 1.1f)))) / _e576) + 0.5f), 0f, 1f)) * smoothstep(0.05f, 0.3f, _e529)));
}
fn wfFall_f(col: ptr<function, vec3<f32>>, air: ptr<function, vec3<f32>>, p_5: ptr<function, vec2<f32>>, at_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_2: vec2<f32>;
var param_17: f32;
var param_18: vec2<f32>;
var param_19: f32;
var param_20: f32;
let _e465 = given.uHits;
if (_e465 <= 0.002f) {
let _e467 = (*col);
return _e467;
}
let _e468 = (1f - _e465);
let _e469 = (*p_5);
let _e470 = (*at_1);
q_2 = ((_e469 - _e470) + vec2<f32>(0f, (0.05f + (0.2f * _e468))));
let _e477 = q_2[0u];
param_17 = (_e477 * 6.6666665f);
let _e479 = wfSq_f((&param_17));
let _e481 = (*p_5)[0u];
let _e484 = (*p_5)[1u];
param_18 = vec2<f32>((_e481 * 40f), ((_e484 * 14f) + (_e468 * 4f)));
let _e489 = noise_f((&param_18));
let _e491 = (0.5f + (0.8f * _e489));
let _e499 = q_2[1u];
param_19 = ((_e499 + 0.045f) / (0.1f + (0.1f * _e468)));
let _e504 = wfSq_f((&param_19));
let _e509 = (*col);
(*col) = (_e509 * (1f - (((0.2f * _e465) * (0.4f + (0.6f * _e491))) * exp(((_e479 * -1.1f) - _e504)))));
let _e511 = (*col);
let _e512 = (*air);
let _e517 = q_2[1u];
param_20 = (_e517 / (0.085f + (0.12f * _e468)));
let _e521 = wfSq_f((&param_20));
return mix(_e511, (_e512 * 1.03f), vec3(clamp((((1.3f * _e465) * _e491) * exp(((_e479 * -1.4f) - _e521))), 0f, 1f)));
}
fn wfLine_f(d: ptr<function, f32>, w_1: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
let _e458 = (*w_1);
let _e459 = (*px);
let _e461 = max(_e458, (0.55f * _e459));
let _e462 = (*d);
let _e465 = (*px);
let _e469 = (*w_1);
return (clamp((((_e461 - abs(_e462)) / _e465) + 0.5f), 0f, 1f) * min(1f, (_e469 / _e461)));
}
fn wfLeafInk_f(lit: ptr<function, f32>) -> vec3<f32> {
let _e458 = given.uKind[3i];
let _e463 = (*lit);
let _e466 = wfNight;
return (mix((_e458 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e458 * 0.4f))), mix(_e458, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(_e463)) * (1f - (0.6f * _e466)));
}
fn wfLeaves_f(t: ptr<function, vec2<f32>>, mid: ptr<function, vec2<f32>>, wide: ptr<function, vec2<f32>>, seed: ptr<function, f32>, px_1: ptr<function, f32>, lit_1: ptr<function, f32>) -> f32 {
var param_21: vec2<f32>;
var param_22: f32;
var param_23: vec2<f32>;
var param_24: f32;
var phi_5891_: f32;
var phi_5890_: i32;
var local: f32;
var local_1: f32;
let _e465 = (*px_1);
let _e467 = min(34f, (0.22f / _e465));
let _e468 = (*t);
let _e470 = (*seed);
param_21 = ((_e468 * 7f) + vec2(_e470));
let _e473 = noise_f((&param_21));
let _e474 = (*t);
let _e475 = (*mid);
let _e477 = (*wide);
let _e481 = (_e473 - 0.5f);
let _e487 = wfLeaf;
(*lit_1) = 0.5f;
phi_5891_ = 0f;
phi_5890_ = 0i;
loop {
let _e490 = phi_5891_;
let _e492 = phi_5890_;
local = _e490;
let _e493 = wfLeaf;
if (_e492 < select(0i, 4i, (_e493 > 0f))) {
let _e497 = f32(_e492);
param_22 = (0.7f * _e497);
let _e499 = rot_f((&param_22));
let _e500 = (*t);
let _e506 = (*seed);
let _e508 = ((((_e499 * _e500) * _e467) * (1f - (0.1f * _e497))) + vec2(_e506));
let _e509 = floor(_e508);
param_23 = (_e509 + vec2((13f * _e497)));
let _e513 = hash21_f((&param_23));
let _e515 = fract((_e513 * 57.3f));
param_24 = (_e513 * 6.3f);
let _e517 = rot_f((&param_24));
let _e532 = (*px_1);
let _e539 = (clamp(((((0.24f + (0.16f * _e515)) - length(((_e517 * (((_e508 - _e509) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e515, fract((_e513 * 91.7f))) - vec2<f32>(0.5f, 0.5f)) * 0.5f))) * vec2<f32>(1f, 1.5f)))) / (_e467 * _e532)) + 0.5f), 0f, 1f) * step(_e513, ((clamp(((((1f - length(((_e474 - _e475) / _e477))) + (_e481 * 0.8f)) * 3f) + 0.15f), 0f, 1f) * _e487) * 0.9f)));
let _e540 = (*lit_1);
let _e544 = (*t)[1u];
let _e546 = (*mid)[1u];
let _e551 = (*t)[0u];
let _e553 = (*mid)[0u];
(*lit_1) = mix(_e540, clamp(((((0.4f + (1.1f * _e481)) + (0.6f * (_e544 - _e546))) + (0.5f * (_e551 - _e553))) + (0.8f * (_e515 - 0.5f))), 0f, 1f), _e539);
local_1 = max(_e490, _e539);
continue;
} else {
break;
}
continuing {
let _e568 = local_1;
phi_5891_ = _e568;
phi_5890_ = (_e492 + 1i);
}
}
let _e565 = local;
return _e565;
}
fn wfLay_f(col_1: ptr<function, vec3<f32>>, air_1: ptr<function, vec3<f32>>, ink: ptr<function, vec3<f32>>, a_1: ptr<function, f32>, c_7: ptr<function, f32>) -> vec3<f32> {
let _e460 = (*c_7);
let _e463 = min(1f, ((_e460 * 2.5f) + 0.0001f));
let _e464 = (*col_1);
let _e465 = (*air_1);
let _e466 = (*ink);
let _e467 = (*c_7);
let _e471 = (*a_1);
return mix(_e464, mix(_e465, _e466, vec3((_e467 / _e463))), vec3((_e471 * _e463)));
}
fn wfInk_f(k: ptr<function, i32>) -> vec3<f32> {
var phi_5888_: vec3<f32>;
var phi_5889_: vec3<f32>;
let _e456 = (*k);
let _e459 = given.uKind[_e456];
let _e463 = given.uEnergy;
let _e467 = mix(vec3<f32>(0.085f, 0.09f, 0.1f), ((_e459 * _e459) * 0.45f), vec3((0.12f + (0.16f * _e463))));
let _e468 = wfDye;
phi_5888_ = _e467;
if (_e468 > 0f) {
let _e473 = wfDye;
phi_5888_ = mix(_e467, (_e459 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e459 * 0.45f))), vec3(_e473));
}
let _e477 = phi_5888_;
let _e478 = wfNight;
let _e480 = wfDye;
let _e484 = (_e477 * (1f - ((0.8f * _e478) * (1f - _e480))));
let _e485 = wfRime;
if (_e485 > 0f) {
let _e488 = wfNight;
let _e492 = wfRime;
phi_5889_ = mix(_e484, (mix(vec3<f32>(0.95f, 0.97f, 0.98f), _e459, vec3<f32>(0.25f, 0.25f, 0.25f)) * (1f - (0.3f * _e488))), vec3(_e492));
} else {
phi_5889_ = _e484;
}
let _e496 = phi_5889_;
return _e496;
}
fn wfMod_f(n: ptr<function, i32>) -> i32 {
let _e456 = (*n);
let _e457 = (*n);
return (_e456 - (1021i * i32(((f32(_e457) + 0.5f) * 0.0009794319f))));
}
fn wfTree_f(p_6: ptr<function, vec2<f32>>, seed_1: ptr<function, i32>, n_1: ptr<function, i32>, pruned: ptr<function, bool>, lean: ptr<function, vec2<f32>>, px_2: ptr<function, f32>) -> f32 {
var mb: vec2<f32>;
var d0_: vec2<f32>;
var ma: vec2<f32>;
var N: vec4<f32>;
var M: vec2<f32>;
var param_25: i32;
var param_26: i32;
var d_1: vec2<f32>;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_973_: bool;
var phi_5927_: f32;
var phi_5905_: i32;
var phi_5902_: i32;
var phi_5899_: vec4<f32>;
var phi_5897_: vec4<f32>;
var phi_5895_: bool;
var phi_5892_: i32;
var phi_5974_: i32;
var phi_5966_: vec2<f32>;
var phi_5958_: vec4<f32>;
var phi_5950_: f32;
var phi_5942_: f32;
var phi_5926_: f32;
var phi_5893_: i32;
var phi_6012_: i32;
var phi_6001_: vec2<f32>;
var phi_5990_: vec4<f32>;
var phi_5907_: f32;
var phi_5908_: f32;
var phi_5912_: f32;
var phi_5914_: f32;
var phi_5931_: f32;
var phi_5922_: f32;
var phi_5919_: f32;
var phi_5916_: f32;
var phi_1270_: bool;
var phi_6090_: f32;
var phi_6014_: i32;
var phi_6003_: vec2<f32>;
var phi_5992_: vec4<f32>;
var phi_6095_: i32;
var phi_6093_: vec2<f32>;
var phi_6091_: vec4<f32>;
var phi_6089_: f32;
var phi_6087_: f32;
var phi_6013_: i32;
var phi_6002_: vec2<f32>;
var phi_5991_: vec4<f32>;
var local_2: vec2<f32>;
var local_3: vec2<f32>;
var local_4: f32;
var phi_1396_: bool;
var local_5: f32;
var phi_6027_: f32;
var local_6: f32;
var local_7: i32;
var local_8: i32;
var local_9: vec4<f32>;
var local_10: vec4<f32>;
var local_11: bool;
var local_12: i32;
var local_13: vec2<f32>;
var local_14: vec4<f32>;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: i32;
var local_19: vec2<f32>;
var local_20: vec4<f32>;
var local_21: f32;
wfCap = 0f;
mb = vec2<f32>(0f, 0f);
let _e475 = (*seed_1);
let _e476 = (*lean);
let _e477 = normalize(_e476);
d0_ = _e477;
let _e479 = d0_[1u];
let _e481 = d0_[0u];
let _e483 = vec2<f32>(_e479, -(_e481));
let _e484 = (*pruned);
let _e485 = select(0.026f, 0.034f, _e484);
let _e486 = (*seed_1);
let _e487 = f32(_e486);
let _e488 = (*p_6);
let _e489 = dot(_e488, _e477);
let _e491 = clamp((_e489 * 5f), 0f, 1f);
let _e492 = (*p_6);
let _e510 = (*px_2);
let _e519 = ((clamp(((((_e485 * ((1f + (0.5f * exp((_e491 * -9f)))) - (0.22f * _e491))) - abs((dot(_e492, _e483) - ((0.012f * sin(((_e491 * 5f) + _e487))) * _e491)))) / _e510) + 0.5f), 0f, 1f) * step(-0.01f, _e489)) * step(_e489, (0.2f + (0.5f * _e485))));
let _e520 = (*pruned);
phi_973_ = _e520;
if _e520 {
let _e522 = (*p_6)[1u];
phi_973_ = (_e522 < 0.1f);
}
let _e525 = phi_973_;
if _e525 {
return _e519;
}
let _e531 = ((_e477 * 0.2f) + ((_e483 * 0.012f) * sin((5f + _e487))));
ma = vec2<f32>(0.2f, (_e485 * 0.8f));
phi_5927_ = _e519;
phi_5905_ = 0i;
phi_5902_ = _e475;
phi_5899_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5897_ = vec4<f32>(_e531.x, _e531.y, _e477.x, _e477.y);
phi_5895_ = false;
phi_5892_ = 0i;
loop {
let _e540 = phi_5927_;
let _e542 = phi_5905_;
let _e544 = phi_5902_;
let _e546 = phi_5899_;
let _e548 = phi_5897_;
let _e550 = phi_5895_;
let _e552 = phi_5892_;
let _e553 = (*n_1);
phi_6027_ = _e540;
if (_e552 < _e553) {
phi_5974_ = 0i;
phi_5966_ = vec2<f32>(0f, 0f);
phi_5958_ = vec4<f32>(0f, 0f, 0f, 0f);
phi_5950_ = 1000f;
phi_5942_ = 1000f;
phi_5926_ = _e540;
phi_5893_ = 0i;
phi_6012_ = 0i;
phi_6001_ = vec2<f32>(0f, 0f);
phi_5990_ = vec4<f32>(0f, 0f, 0f, 0f);
loop {
let _e556 = phi_5974_;
let _e558 = phi_5966_;
let _e560 = phi_5958_;
let _e562 = phi_5950_;
let _e564 = phi_5942_;
let _e566 = phi_5926_;
let _e568 = phi_5893_;
let _e570 = phi_6012_;
let _e572 = phi_6001_;
let _e574 = phi_5990_;
local_6 = _e566;
local_7 = _e570;
local_8 = _e556;
local_9 = _e574;
local_10 = _e560;
local_2 = _e558;
local_3 = _e572;
local_4 = _e562;
local_5 = _e564;
local_21 = _e566;
if (_e568 < 4i) {
if ((_e568 > 1i) && !(_e550)) {
break;
}
let _e579 = (_e568 < 2i);
let _e581 = select(_e546, _e548, vec4(_e579));
N = _e581;
let _e582 = ma;
let _e583 = mb;
M = select(_e583, _e582, vec2(_e579));
let _e586 = select(_e542, _e544, _e579);
let _e589 = (_e568 & 1i);
param_25 = (((_e586 * 171i) + 37i) + (_e589 * 411i));
let _e592 = wfMod_f((&param_25));
let _e595 = f32(_e592);
param_26 = ((_e592 * 89i) + 17i);
let _e599 = wfMod_f((&param_26));
let _e600 = f32(_e599);
let _e605 = ((((_e586 * 5i) / 7i) & 1i) == _e589);
if _e605 {
phi_5907_ = (0.08f + (_e595 * 0.0002938296f));
} else {
phi_5907_ = (0.5f + (_e595 * 0.0005876592f));
}
let _e611 = phi_5907_;
let _e613 = M[0u];
if _e605 {
phi_5908_ = (0.78f + (_e600 * 0.0001567091f));
} else {
phi_5908_ = (0.6f + (_e600 * 0.00024485798f));
}
let _e619 = phi_5908_;
let _e622 = M[1u];
let _e625 = (*pruned);
phi_5931_ = (_e622 * select(0.58f, 0.76f, _e605));
phi_5922_ = (_e613 * _e619);
phi_5919_ = 0.03f;
phi_5916_ = _e611;
if _e625 {
let _e626 = (_e552 == 0i);
if _e626 {
phi_5912_ = (0.4f + (_e595 * 0.0006366307f));
} else {
phi_5912_ = (0.22f + (_e595 * 0.00044074433f));
}
let _e632 = phi_5912_;
let _e634 = M[0u];
if _e626 {
phi_5914_ = 0.95f;
} else {
phi_5914_ = (0.7f + (_e600 * 0.0002938296f));
}
let _e638 = phi_5914_;
let _e640 = M[1u];
phi_5931_ = (_e640 * select(0.66f, 0.72f, _e626));
phi_5922_ = (_e634 * _e638);
phi_5919_ = select(0.4f, 0f, _e626);
phi_5916_ = _e632;
}
let _e644 = phi_5931_;
let _e646 = phi_5922_;
let _e648 = phi_5919_;
let _e650 = phi_5916_;
let _e654 = N[3u];
let _e656 = N[2u];
let _e663 = normalize(((_e581.zw + (vec2<f32>(_e654, -(_e656)) * (select(1f, -1f, (_e589 == 0i)) * _e650))) + vec2<f32>(0f, _e648)));
d_1 = _e663;
let _e664 = (*p_6);
let _e665 = _e581.xy;
let _e666 = (_e664 - _e665);
let _e669 = clamp((dot(_e666, _e663) / _e646), 0f, 1f);
let _e677 = d_1[1u];
let _e679 = d_1[0u];
let _e685 = (1f - _e669);
let _e687 = ((_e666 - ((_e663 * _e669) * _e646)) - ((((vec2<f32>(_e677, -(_e679)) * ((((_e600 * 0.0009794319f) - 0.5f) * 0.36f) * _e646)) * 4f) * _e669) * _e685));
let _e689 = M[1u];
param_27 = length(_e687);
param_28 = (mix(_e689, _e644, _e669) * 0.92f);
let _e692 = (*px_2);
param_29 = _e692;
let _e693 = wfLine_f((&param_27), (&param_28), (&param_29));
let _e695 = (_e552 < 3i);
local_17 = max(_e566, _e693);
phi_1270_ = _e695;
if _e695 {
let _e696 = d_1[0u];
phi_1270_ = (abs(_e696) > 0.45f);
}
let _e700 = phi_1270_;
if _e700 {
let _e701 = wfCap;
let _e707 = d_1[0u];
param_30 = length((_e687 - vec2<f32>(0f, (_e644 * 0.95f))));
param_31 = (((((_e644 * 2.4f) * min((abs(_e707) - 0.2f), 0.6f)) * _e669) * _e685) + (0.1f * _e644));
let _e716 = (*px_2);
param_32 = _e716;
let _e717 = wfLine_f((&param_30), (&param_31), (&param_32));
let _e718 = d_1[0u];
wfCap = max(_e701, (_e717 * clamp(((abs(_e718) - 0.45f) * 6f), 0f, 1f)));
}
let _e725 = (_e663 * _e646);
let _e726 = (_e665 + _e725);
let _e727 = (*p_6);
let _e733 = (length(((_e727 - _e726) - (_e725 * 1.1f))) - (_e646 * 1.25f));
let _e738 = vec4<f32>(_e726.x, _e726.y, _e663.x, _e663.y);
let _e739 = vec2<f32>(_e646, _e644);
if (_e733 < _e564) {
phi_6095_ = _e592;
phi_6093_ = _e739;
phi_6091_ = _e738;
phi_6089_ = _e564;
phi_6087_ = _e733;
phi_6013_ = _e556;
phi_6002_ = _e558;
phi_5991_ = _e560;
} else {
phi_6090_ = _e562;
phi_6014_ = _e570;
phi_6003_ = _e572;
phi_5992_ = _e574;
if (_e733 < _e562) {
phi_6090_ = _e733;
phi_6014_ = _e592;
phi_6003_ = _e739;
phi_5992_ = _e738;
}
let _e743 = phi_6090_;
let _e745 = phi_6014_;
let _e747 = phi_6003_;
let _e749 = phi_5992_;
phi_6095_ = _e556;
phi_6093_ = _e558;
phi_6091_ = _e560;
phi_6089_ = _e743;
phi_6087_ = _e564;
phi_6013_ = _e745;
phi_6002_ = _e747;
phi_5991_ = _e749;
}
let _e751 = phi_6095_;
let _e753 = phi_6093_;
let _e755 = phi_6091_;
let _e757 = phi_6089_;
let _e759 = phi_6087_;
let _e761 = phi_6013_;
let _e763 = phi_6002_;
let _e765 = phi_5991_;
local_12 = _e751;
local_13 = _e753;
local_14 = _e755;
local_15 = _e757;
local_16 = _e759;
local_18 = _e761;
local_19 = _e763;
local_20 = _e765;
continue;
} else {
break;
}
continuing {
let _e823 = local_12;
phi_5974_ = _e823;
let _e826 = local_13;
phi_5966_ = _e826;
let _e829 = local_14;
phi_5958_ = _e829;
let _e832 = local_15;
phi_5950_ = _e832;
let _e835 = local_16;
phi_5942_ = _e835;
let _e838 = local_17;
phi_5926_ = _e838;
phi_5893_ = (_e568 + 1i);
let _e842 = local_18;
phi_6012_ = _e842;
let _e845 = local_19;
phi_6001_ = _e845;
let _e848 = local_20;
phi_5990_ = _e848;
}
}
let _e768 = local_2;
ma = _e768;
let _e770 = local_3;
mb = _e770;
let _e771 = (*pruned);
let _e773 = (*n_1);
let _e779 = (select(0.8f, 0.15f, _e771) + (0.6f * max((f32((_e773 - _e552)) - 3f), 0f)));
let _e780 = (*n_1);
let _e781 = (_e780 > 4i);
phi_1396_ = _e781;
if _e781 {
let _e783 = mb[0u];
let _e786 = local_4;
phi_1396_ = (_e786 < (_e783 * _e779));
}
let _e789 = phi_1396_;
let _e791 = ma[0u];
let _e793 = (*px_2);
let _e796 = local_5;
local_11 = _e789;
if (_e796 > ((_e791 * _e779) + _e793)) {
let _e877 = local_21;
phi_6027_ = _e877;
break;
}
continue;
} else {
break;
}
continuing {
let _e804 = local_6;
phi_5927_ = _e804;
let _e807 = local_7;
phi_5905_ = _e807;
let _e810 = local_8;
phi_5902_ = _e810;
let _e813 = local_9;
phi_5899_ = _e813;
let _e816 = local_10;
phi_5897_ = _e816;
let _e819 = local_11;
phi_5895_ = _e819;
phi_5892_ = (_e552 + 1i);
}
}
let _e800 = phi_6027_;
return _e800;
}
fn wfMoved_f(y: ptr<function, f32>) -> f32 {
let _e456 = wfGale;
let _e458 = (*y);
let _e460 = (*y);
let _e463 = given.uTime;
let _e465 = (*y);
return ((((0.34f * _e456) * _e458) * _e460) * (1f + (0.12f * sin(((_e463 * 0.9f) + (_e465 * 3f))))));
}
fn wfLane_f(x_1: ptr<function, f32>, z: ptr<function, f32>) -> f32 {
var param_33: f32;
let _e459 = given.uCue;
if (_e459 <= 0f) {
return 0f;
}
let _e461 = (*z);
let _e464 = (*z);
let _e470 = (*x_1);
let _e471 = wfW;
let _e474 = (*z);
param_33 = ((_e470 - (0.3f * _e471)) / (0.36f - (0.14f * _e474)));
let _e478 = wfSq_f((&param_33));
return ((smoothstep(((_e461 * 0.5f) - 0.2f), (_e464 * 0.5f), (1f - _e459)) * smoothstep(0f, 0.55f, _e459)) * exp(-(_e478)));
}
fn wfClear_f(p_7: ptr<function, vec2<f32>>, z_1: ptr<function, f32>, rest: ptr<function, f32>, lv: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_6097_: f32;
let _e465 = (*p_7)[0u];
let _e468 = given.uTravel;
let _e470 = (*z_1);
let _e475 = given.uTime;
let _e479 = (*p_7)[1u];
let _e484 = (*z_1);
param_34 = (vec2<f32>((((_e465 * 1.3f) + ((_e468 * 0.012f) * (1.2f - _e470))) + (_e475 * 0.008f)), ((_e479 * 2.2f) - (_e475 * 0.004f))) + (vec2<f32>(17.3f, 9.1f) * _e484));
let _e487 = noise_f((&param_34));
let _e489 = wfN2_;
let _e492 = wfLoopA;
let _e493 = (*x_2);
let _e494 = wfLoopX;
param_35 = ((_e493 - _e494) * 4.5454545f);
let _e497 = wfSq_f((&param_35));
let _e501 = (*rest);
let _e503 = given.uEnergy;
let _e506 = (*lv);
let _e511 = (*x_2);
param_36 = _e511;
let _e512 = (*z_1);
param_37 = _e512;
let _e513 = wfLane_f((&param_36), (&param_37));
let _e517 = given.uSpace;
let _e520 = (*z_1);
let _e526 = given.uOwn[5i];
if (_e526 > 0f) {
let _e529 = (*z_1);
phi_6097_ = (-(_e526) * (0.16f + (0.3f * _e529)));
} else {
let _e534 = (*z_1);
phi_6097_ = ((-0.62f * _e526) * (1f - (0.3f * _e534)));
}
let _e539 = phi_6097_;
return smoothstep(0.12f, 1.02f, ((((((_e501 + ((0.5f + (0.45f * _e503)) * _e506)) + (0.34f * (_e492 * exp(-(_e497))))) + (0.75f * _e513)) - ((0.12f * (_e517 - 0.5f)) * (0.4f + _e520))) + _e539) + ((((0.66f * _e487) + (0.34f * _e489)) - 0.5f) * 0.95f)));
}
fn wfKind_f(k_1: ptr<function, i32>) -> f32 {
var phi_5884_: f32;
var phi_5885_: f32;
var phi_5886_: f32;
var phi_5887_: f32;
let _e456 = (*k_1);
if (_e456 == 0i) {
let _e459 = given.uDrone;
phi_5887_ = _e459;
} else {
let _e460 = (*k_1);
if (_e460 == 1i) {
let _e463 = given.uPad;
phi_5886_ = _e463;
} else {
let _e464 = (*k_1);
if (_e464 == 2i) {
let _e467 = given.uTexture;
phi_5885_ = _e467;
} else {
let _e468 = (*k_1);
if (_e468 == 3i) {
let _e471 = given.uPhrase;
phi_5884_ = _e471;
} else {
let _e473 = given.uHits;
phi_5884_ = _e473;
}
let _e475 = phi_5884_;
phi_5885_ = _e475;
}
let _e477 = phi_5885_;
phi_5886_ = _e477;
}
let _e479 = phi_5886_;
phi_5887_ = _e479;
}
let _e481 = phi_5887_;
return _e481;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_377_: bool;
var phi_384_: bool;
var phi_391_: bool;
let _e457 = (*uv)[0u];
let _e458 = (_e457 < 0f);
phi_377_ = _e458;
if !(_e458) {
let _e460 = (*uv)[0u];
phi_377_ = (_e460 > 1f);
}
let _e463 = phi_377_;
phi_384_ = _e463;
if !(_e463) {
let _e466 = (*uv)[1u];
phi_384_ = (_e466 < 0f);
}
let _e469 = phi_384_;
phi_391_ = _e469;
if !(_e469) {
let _e472 = (*uv)[1u];
phi_391_ = (_e472 > 1f);
}
let _e475 = phi_391_;
if _e475 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e476 = (*uv);
let _e477 = textureSample(uMapT, uMapS, _e476);
return _e477;
}
fn wfMirror_f(q_3: ptr<function, vec2<f32>>) -> f32 {
var phi_613_: bool;
let _e456 = wfWet;
let _e457 = (_e456 <= 0f);
phi_613_ = _e457;
if !(_e457) {
let _e460 = (*q_3)[1u];
phi_613_ = (_e460 >= 0f);
}
let _e463 = phi_613_;
if _e463 {
return 1f;
}
let _e465 = (*q_3)[1u];
(*q_3)[1u] = -(_e465);
let _e467 = (*q_3)[1u];
let _e469 = (*q_3)[1u];
let _e472 = given.uTime;
let _e477 = (*q_3)[1u];
let _e484 = (*q_3)[0u];
(*q_3)[0u] = (_e484 + (((0.011f * _e467) * sin(((_e469 * 50f) + (_e472 * 0.7f)))) + (0.004f * sin(((_e477 * 130f) - _e472)))));
let _e486 = wfWet;
let _e488 = (*q_3)[1u];
return ((0.8f * _e486) * exp((-0.5f * _e488)));
}
fn wfHills_f(col_2: ptr<function, vec3<f32>>, p_8: ptr<function, vec2<f32>>, y0_: ptr<function, f32>) -> vec3<f32> {
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: i32;
var phi_6104_: i32;
let _e466 = given.uOwn[5i];
phi_6104_ = 0i;
loop {
let _e470 = phi_6104_;
if (_e470 < 2i) {
let _e472 = f32(_e470);
let _e474 = (*p_8)[0u];
let _e480 = (((_e474 * (1.5f + (1.1f * _e472))) + 4.3f) + (9f * _e472));
let _e481 = (*y0_);
param_38 = vec2<f32>(_e480, 1f);
let _e485 = noise_f((&param_38));
param_39 = vec2<f32>((_e480 * 3.1f), 2f);
let _e490 = noise_f((&param_39));
param_40 = vec2<f32>((_e480 * 9f), 4f);
let _e497 = noise_f((&param_40));
let _e504 = (*p_8)[1u];
let _e505 = (((_e481 + ((0.34f - (0.17f * _e472)) * (((0.35f + (0.8f * _e485)) + (0.28f * abs((_e490 - 0.5f)))) + (0.12f * _e497)))) - 0.07f) - _e504);
param_41 = vec2<f32>(((_e480 * 5f) + (9f * _e505)), (_e505 * 16f));
let _e511 = noise_f((&param_41));
param_42 = vec2<f32>(((_e480 * 15f) + (24f * _e505)), (_e505 * 40f));
let _e517 = noise_f((&param_42));
param_43 = 0i;
let _e520 = wfInk_f((&param_43));
let _e521 = (*col_2);
let _e530 = (*col_2);
let _e531 = wfPx;
let _e533 = wfPx;
let _e536 = (*p_8)[1u];
let _e537 = (*y0_);
(*col_2) = mix(_e530, mix(_e520, (_e521 * 1.05f), vec3(((0.5f - (0.12f * _e472)) + (0.4f * smoothstep(0.5f, 0.85f, (_e511 + (0.5f * _e517))))))), vec3((((max(-(_e466), 0f) * smoothstep(-(_e531), _e533, _e505)) * smoothstep(0f, 0.14f, ((_e536 - _e537) + 0.02f))) * 0.9f)));
continue;
} else {
break;
}
continuing {
phi_6104_ = (_e470 + 1i);
}
}
let _e546 = (*col_2);
return _e546;
}
fn wfSnow_f(c_8: ptr<function, vec3<f32>>, p_9: ptr<function, vec2<f32>>, fieldY: ptr<function, f32>) -> vec3<f32> {
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: vec2<f32>;
var phi_6103_: f32;
let _e466 = (*fieldY);
let _e468 = (*p_9)[1u];
let _e470 = max((_e466 - _e468), 0f);
let _e471 = smoothstep(0f, 0.3f, _e470);
let _e473 = (*p_9)[0u];
let _e476 = (*p_9)[1u];
let _e482 = (*p_9)[1u];
let _e484 = (*p_9)[0u];
param_44 = (vec2<f32>(((_e473 * 1.5f) + 2f), ((_e476 * 7f) / (0.5f + (_e470 * 1.6f)))) + vec2<f32>((0.4f * _e482), (0.5f * _e484)));
let _e488 = noise_f((&param_44));
let _e490 = wfN2_;
let _e492 = ((_e488 * 0.8f) + (_e490 * 0.2f));
let _e493 = wfGale;
phi_6103_ = _e492;
if (_e493 > 0f) {
let _e495 = wfGale;
let _e496 = (*p_9)[0u];
let _e499 = given.uTime;
let _e502 = (*p_9)[1u];
let _e504 = (*p_9)[0u];
param_45 = vec2<f32>(((_e496 * 2.6f) - (_e499 * 0.6f)), ((_e502 * 34f) + _e504));
let _e507 = noise_f((&param_45));
phi_6103_ = (_e492 + (_e495 * (_e507 - 0.5f)));
}
let _e512 = phi_6103_;
let _e513 = wfWet;
if (_e513 > 0f) {
let _e515 = (*p_9)[1u];
let _e520 = (*p_9)[0u];
let _e522 = (*p_9)[1u];
let _e527 = given.uTime;
param_46 = vec2<f32>((_e520 * 3f), (((_e522 * 60f) / (0.3f + _e470)) + (_e527 * 0.15f)));
let _e531 = noise_f((&param_46));
let _e536 = wfWet;
let _e540 = (*c_8);
(*c_8) = (_e540 * mix(1f, (((0.8f + (0.1f * _e515)) - (0.12f * _e471)) * (1f + (0.1f * (_e531 - 0.5f)))), (_e536 * smoothstep(0f, 0.05f, _e470))));
}
let _e542 = wfSoil;
if (_e542 > 0f) {
let _e544 = (*p_9)[0u];
let _e545 = wfW;
let _e549 = ((_e544 - (0.22f * _e545)) / (_e470 + 0.045f));
param_47 = vec2<f32>(_e549, (3f + (_e470 * 4f)));
let _e554 = noise_f((&param_47));
let _e560 = (_e470 + 0.07f);
param_48 = 0.6f;
let _e562 = rot_f((&param_48));
param_49 = (_e562 * vec2<f32>((_e549 * 20f), (14f / _e560)));
let _e566 = noise_f((&param_49));
param_50 = 1.4f;
let _e568 = rot_f((&param_50));
param_51 = (_e568 * vec2<f32>((_e549 * 46f), (32.2f / _e560)));
let _e573 = noise_f((&param_51));
let _e578 = given.uKind[2i];
let _e586 = (*c_8);
let _e587 = wfNight;
let _e590 = (*c_8);
let _e595 = wfSoil;
(*c_8) = mix(_e586, (((_e578 * mix(0.24f, 0.8f, clamp((((0.5f + (0.5f * sin(((_e549 * 8.5f) + (0.7f * _e554))))) * 0.8f) + (0.5f * (((0.6f * _e566) + (0.4f * _e573)) - 0.5f))), 0f, 1f))) * mix(1f, 0.16f, _e587)) * (0.75f + (0.5f * dot(_e590, vec3<f32>(0.33f, 0.33f, 0.33f))))), vec3(((_e595 * smoothstep(0f, 0.26f, _e470)) * 0.92f)));
}
let _e601 = (*c_8);
return (_e601 * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.925f, 0.937f, 0.955f), vec3<f32>(1.012f, 1.012f, 1.012f), vec3(smoothstep(0.25f, 0.7f, _e512))), vec3((_e471 * 0.85f))));
}
fn wfAir_f(p_10: ptr<function, vec2<f32>>, fieldY_1: ptr<function, f32>) -> vec3<f32> {
var param_52: f32;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var phi_6099_: vec3<f32>;
var phi_6100_: vec3<f32>;
let _e461 = (*p_10);
let _e462 = wfW;
let _e466 = ((_e461 - vec2<f32>((0.36f * _e462), 0.34f)) * vec2<f32>(0.75f, 1f));
let _e467 = dot(_e466, _e466);
let _e470 = exp((_e467 * -2.6f));
let _e472 = (*p_10)[1u];
let _e473 = (*fieldY_1);
let _e475 = smoothstep(-0.45f, 0.2f, (_e472 - _e473));
let _e476 = (1f - _e475);
let _e483 = given.uLevel;
let _e485 = given.uEnergy;
let _e490 = given.uTone;
let _e500 = (mix(mix(vec3<f32>(0.905f, 0.912f, 0.92f), vec3<f32>(0.975f, 0.968f, 0.95f), vec3(_e470)), vec3<f32>(0.965f, 0.966f, 0.965f), vec3((_e476 * 0.7f))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.815f, 0.835f, 0.865f), vec3((clamp(((_e483 * (0.55f + (0.5f * _e485))) + (0.5f * (0.5f - _e490))), 0f, 1f) * (1f - (0.6f * _e470))))));
let _e502 = (*p_10)[0u];
let _e504 = (*p_10)[1u];
let _e508 = given.uTime;
let _e512 = given.uTravel;
let _e515 = (*p_10)[1u];
let _e517 = (*p_10)[0u];
let _e523 = (*p_10)[1u];
let _e527 = (*p_10)[0u];
param_52 = _e527;
param_53 = clamp(((_e523 + 0.45f) * 1.6f), 0f, 1f);
let _e528 = wfLane_f((&param_52), (&param_53));
let _e530 = (*p_10)[1u];
let _e531 = (*fieldY_1);
param_54 = vec2<f32>(((((_e502 * 1.1f) + (0.5f * _e504)) + (_e508 * 0.007f)) + (_e512 * 0.01f)), ((_e515 * 3.2f) - (0.6f * _e517)));
let _e537 = noise_f((&param_54));
let _e539 = wfN2_;
let _e546 = ((_e500 + ((((vec3<f32>(0.975f, 0.972f, 0.96f) - _e500) * 0.55f) * _e528) * (1f - smoothstep(0.1f, 0.4f, (_e530 - _e531))))) * (1f + ((0.05f * (((_e537 * 0.65f) + (_e539 * 0.35f)) - 0.5f)) * _e475)));
let _e547 = wfRime;
phi_6099_ = _e546;
if (_e547 > 0f) {
let _e552 = wfRime;
phi_6099_ = (_e546 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.43f, 0.48f) + vec3((0.14f * _e470))), vec3((_e552 * (1f - (0.35f * _e476))))));
}
let _e560 = phi_6099_;
let _e561 = wfSun;
let _e562 = wfNight;
phi_6100_ = _e560;
if ((_e561 + _e562) > 0f) {
let _e565 = (*p_10)[1u];
let _e566 = (_e565 + 0.5f);
let _e567 = (*p_10);
let _e568 = wfW;
let _e573 = length(((_e567 - vec2<f32>((0.36f * _e568), 0.26f)) * vec2<f32>(1f, 1.04f)));
let _e576 = given.uKind[0i];
let _e579 = given.uKind[1i];
let _e582 = mix(_e576, _e579, vec3(smoothstep(0.35f, 0.9f, _e566)));
let _e592 = given.uPad;
let _e597 = (-(_e573) * _e573);
let _e605 = wfSun;
let _e613 = wfNight;
let _e617 = wfNight;
let _e630 = wfNight;
let _e635 = wfSun;
let _e636 = wfNight;
let _e639 = wfNight;
let _e641 = (*p_10);
param_55 = (_e641 * 26f);
let _e643 = noise_f((&param_55));
let _e649 = given.uOwn[5i];
phi_6100_ = mix(((mix(_e560, ((_e560 * mix((_e582 * (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e582 * 0.6f))), vec3<f32>(1f, 1f, 1f), vec3((0.12f + (0.25f * _e476))))) + (((vec3<f32>(0.34f, 0.24f, 0.12f) * (0.6f + (0.6f * _e592))) * exp((_e597 * (10f - (3f * _e592))))) * _e475)), vec3(_e605)) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.12f, 0.155f, 0.235f) * ((1f - (0.5f * _e566)) + (1.1f * _e476))), vec3(_e613))) + (((vec3<f32>(0.17f, 0.19f, 0.22f) * _e617) * (0.75f + (0.45f * _e592))) * (exp((_e597 * 12f)) + (0.5f * exp((_e573 * -6f)))))), mix(vec3<f32>(1f, 0.95f, 0.84f), vec3<f32>(0.9f, 0.92f, 0.9f), vec3(_e630)), vec3(((((1f - smoothstep(0.06f, 0.066f, _e573)) * (_e635 + _e636)) * (0.92f - ((0.3f * _e639) * _e643))) * clamp((1f - (_e649 * 0.6f)), 0f, 1f))));
}
let _e657 = phi_6100_;
return _e657;
}
fn wfOrchard_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_56: vec2<f32>;
var param_57: f32;
var param_58: vec3<f32>;
var param_59: vec2<f32>;
var param_60: f32;
var param_61: vec3<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var t_1: vec2<f32>;
var param_64: vec2<f32>;
var param_65: i32;
var param_66: i32;
var m: vec4<f32>;
var param_67: vec2<f32>;
var param_68: i32;
var param_69: vec2<f32>;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: i32;
var param_77: i32;
var param_78: bool;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: i32;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: f32;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: vec3<f32>;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: f32;
var param_102: f32;
var ax: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: vec3<f32>;
var param_117: f32;
var param_118: f32;
var ap: vec2<f32>;
var param_119: vec2<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var at_2: array<vec2<f32>, 5>;
var param_124: vec3<f32>;
var param_125: vec3<f32>;
var param_126: vec3<f32>;
var param_127: f32;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec3<f32>;
var param_131: vec2<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var phi_6170_: vec3<f32>;
var phi_6177_: f32;
var phi_6169_: vec3<f32>;
var phi_6164_: i32;
var phi_6178_: i32;
var phi_6179_: i32;
var phi_4548_: bool;
var phi_4591_: bool;
var phi_6192_: f32;
var phi_6189_: f32;
var phi_4623_: bool;
var phi_4642_: bool;
var phi_6200_: i32;
var phi_6209_: vec3<f32>;
var phi_6217_: vec3<f32>;
var phi_6216_: vec3<f32>;
var phi_6215_: vec3<f32>;
var phi_6165_: f32;
var phi_4946_: bool;
var phi_4952_: bool;
var local_22: vec3<f32>;
var phi_6175_: vec3<f32>;
var phi_5046_: bool;
var phi_5052_: bool;
var phi_6176_: vec3<f32>;
var phi_6171_: i32;
var phi_6172_: vec3<f32>;
var local_23: f32;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
let _e541 = (*p_11)[0u];
let _e542 = (0.12f * _e541);
let _e543 = wfFar;
let _e546 = wfNear;
let _e548 = ((0.08f + (0.2f * _e543)) - (0.06f * _e546));
let _e549 = wfFar;
let _e552 = wfNear;
let _e554 = ((0.2f + (0.2f * _e549)) - (0.02f * _e552));
let _e555 = wfFar;
let _e558 = wfNear;
let _e560 = ((0.54f + (0.2f * _e555)) + (0.06f * _e558));
let _e561 = (_e548 + _e542);
let _e562 = (*p_11);
param_56 = _e562;
param_57 = _e561;
let _e563 = wfAir_f((&param_56), (&param_57));
param_58 = _e563;
let _e564 = (*p_11);
param_59 = _e564;
param_60 = _e561;
let _e565 = wfSnow_f((&param_58), (&param_59), (&param_60));
let _e568 = given.uOwn[5i];
phi_6170_ = _e565;
if (_e568 < 0f) {
let _e570 = (*p_11);
param_61 = _e565;
param_62 = (_e570 - vec2<f32>(0f, _e542));
param_63 = (_e548 + 0.04f);
let _e574 = wfHills_f((&param_61), (&param_62), (&param_63));
phi_6170_ = _e574;
}
let _e576 = phi_6170_;
let _e577 = wfW;
let _e580 = wfNear;
let _e583 = wfFar;
let _e586 = (mix(0.8f, 1f, smoothstep(0.3f, 0.85f, _e577)) * ((1f + (0.75f * _e580)) - (0.4f * _e583)));
phi_6177_ = 6.3275f;
phi_6169_ = _e576;
phi_6164_ = 5i;
loop {
let _e588 = phi_6177_;
let _e590 = phi_6169_;
let _e592 = phi_6164_;
local_22 = _e590;
local_24 = _e590;
if (_e592 >= 0i) {
let _e594 = f32(_e592);
let _e595 = (_e594 * 0.2f);
let _e596 = (_e588 * 0.7352941f);
let _e599 = wfMany;
let _e602 = (((0.68f * _e586) / _e596) * (1f - (0.36f * _e599)));
local_23 = _e596;
if (_e592 == 0i) {
phi_6179_ = 3i;
} else {
if (_e592 == 1i) {
phi_6178_ = 2i;
} else {
phi_6178_ = select(0i, 1i, (_e592 < 4i));
}
let _e608 = phi_6178_;
phi_6179_ = _e608;
}
let _e610 = phi_6179_;
let _e611 = wfW;
let _e615 = ((0.24f * _e611) + ((0.06f * _e594) * _e586));
let _e616 = (*p_11)[0u];
let _e620 = floor((((_e616 - _e615) / _e602) + 0.5f));
let _e622 = (_e615 + (_e620 * _e602));
let _e623 = (*p_11);
let _e629 = (_e623 - vec2<f32>(_e622, ((_e554 - (_e560 / _e596)) + (0.14f * _e622))));
t_1 = _e629;
param_64 = _e629;
let _e630 = wfMirror_f((&param_64));
let _e631 = param_64;
t_1 = _e631;
let _e633 = t_1[1u];
let _e635 = ((_e633 * _e596) < -0.025f);
phi_4548_ = _e635;
if !(_e635) {
let _e637 = t_1[1u];
phi_4548_ = ((_e637 * _e596) > (0.36f * max(1f, _e586)));
}
let _e643 = phi_4548_;
if _e643 {
phi_6215_ = _e590;
continue;
}
param_65 = (((i32(_e620) * 37i) + (_e592 * 53i)) + 2442i);
let _e649 = wfMod_f((&param_65));
param_66 = (_e649 * 271i);
let _e651 = wfMod_f((&param_66));
let _e652 = f32(_e651);
let _e653 = (_e652 * 0.0009794319f);
let _e658 = (((0.4f * _e586) / _e596) * (0.894f - (_e652 * 0.000058765912f)));
let _e659 = wfFew;
let _e660 = (_e659 > 0f);
phi_4591_ = _e660;
if _e660 {
phi_4591_ = ((_e592 > 0i) || (_e620 != 0f));
}
let _e665 = phi_4591_;
phi_6192_ = _e630;
phi_6189_ = _e658;
if _e665 {
let _e668 = wfFew;
let _e672 = (1f - (0.98f * smoothstep((_e653 - 0.1f), (_e653 + 0.1f), (_e668 * 0.98f))));
phi_6192_ = (_e630 * smoothstep(0.1f, 0.4f, _e672));
phi_6189_ = (_e658 * _e672);
}
let _e677 = phi_6192_;
let _e679 = phi_6189_;
let _e680 = t_1;
t_1 = (_e680 / vec2(_e679));
let _e683 = t_1[1u];
let _e684 = (_e683 > -0.06f);
phi_4623_ = _e684;
if _e684 {
let _e685 = t_1[1u];
phi_4623_ = (_e685 < 1f);
}
let _e688 = phi_4623_;
phi_4642_ = _e688;
if _e688 {
let _e690 = t_1[0u];
let _e691 = wfGale;
let _e695 = t_1[1u];
let _e699 = wfGale;
phi_4642_ = (abs((_e690 - (0.2f * _e691))) < (clamp(((1.5f * _e695) - 0.05f), 0.25f, 0.64f) + (0.3f * _e699)));
}
let _e704 = phi_4642_;
phi_6216_ = _e590;
if _e704 {
let _e705 = (*p_11)[0u];
param_67 = vec2<f32>((0.5f + (_e705 * 0.5555556f)), (0.95f - (_e594 * 0.16000001f)));
let _e712 = piece_f((&param_67));
m = _e712;
param_68 = _e610;
let _e715 = wfKind_f((&param_68));
let _e718 = m[3u];
let _e721 = given.uEnergy;
let _e724 = (*p_11);
param_69 = _e724;
param_70 = _e595;
param_71 = (0.42f - (_e594 * 0.068f));
param_72 = ((0.8f * _e715) + ((0.3f * _e718) * _e721));
let _e725 = (*p_11)[0u];
param_73 = _e725;
let _e726 = wfClear_f((&param_69), (&param_70), (&param_71), (&param_72), (&param_73));
let _e733 = ((_e726 * mix(1f, 0.34f, (_e595 * (1f + (0.5f * min(_e568, 0f)))))) * _e677);
phi_6217_ = _e590;
if (_e733 > 0.02f) {
let _e735 = t_1[1u];
let _e737 = t_1[1u];
let _e740 = given.uTime;
let _e742 = t_1[1u];
let _e749 = t_1[1u];
param_74 = _e749;
let _e750 = wfMoved_f((&param_74));
let _e753 = t_1[0u];
t_1[0u] = (_e753 - ((((0.004f * _e735) * _e737) * sin((((_e740 * 0.37f) + (_e742 * 2f)) + (_e652 * 0.0058765914f)))) + _e750));
if (_e592 < 1i) {
phi_6200_ = 6i;
} else {
phi_6200_ = select(4i, 5i, (_e592 < 2i));
}
let _e759 = phi_6200_;
let _e763 = wfPx;
let _e765 = t_1;
param_75 = _e765;
param_76 = _e649;
param_77 = _e759;
param_78 = true;
param_79 = vec2<f32>((0.3f * (_e653 - 0.5f)), 1f);
param_80 = (_e763 / _e679);
let _e766 = wfTree_f((&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80));
let _e768 = given.uLow;
let _e770 = wfN2_;
let _e773 = t_1[1u];
let _e777 = t_1[0u];
param_81 = (_e777 * 9.090909f);
let _e779 = wfSq_f((&param_81));
let _e781 = t_1[1u];
param_82 = ((_e781 - 0.005f) * 35.714283f);
let _e784 = wfSq_f((&param_82));
param_83 = _e610;
let _e790 = wfInk_f((&param_83));
param_84 = (_e590 * (1f - ((0.14f * _e733) * exp((-(_e779) - _e784)))));
param_85 = _e563;
param_86 = _e790;
param_87 = (_e766 * smoothstep(-0.01f, (0.06f + ((0.4f * _e768) * _e770)), _e773));
param_88 = _e733;
let _e791 = wfLay_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
let _e792 = wfLeaf;
phi_6209_ = _e791;
if (_e792 > 0f) {
let _e795 = wfPx;
let _e797 = t_1;
param_89 = _e797;
param_90 = vec2<f32>(0f, 0.62f);
param_91 = vec2<f32>(0.5f, 0.4f);
param_92 = (_e652 * 0.019588638f);
param_93 = (_e795 / _e679);
let _e798 = wfLeaves_f((&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94));
let _e799 = param_94;
let _e800 = wfLeaf;
let _e803 = t_1[0u];
let _e808 = t_1[0u];
param_95 = (_e808 * 2.7777777f);
let _e810 = wfSq_f((&param_95));
let _e812 = t_1[1u];
param_96 = ((_e812 - 0.005f) * 40f);
let _e815 = wfSq_f((&param_96));
param_97 = _e799;
let _e821 = wfLeafInk_f((&param_97));
param_98 = (_e791 * (1f - ((((0.15f * _e800) * _e733) * (1f - smoothstep(0.06f, 0.25f, abs(_e803)))) * exp((-(_e810) - _e815)))));
param_99 = _e563;
param_100 = _e821;
param_101 = _e798;
param_102 = _e733;
let _e822 = wfLay_f((&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
phi_6209_ = _e822;
}
let _e824 = phi_6209_;
let _e826 = wfCap;
let _e830 = wfLeaf;
phi_6217_ = mix(_e824, (_e563 * 1.02f), vec3((((_e826 * _e733) * step(_e594, 2.5f)) * (1f - _e830))));
}
let _e836 = phi_6217_;
phi_6216_ = _e836;
}
let _e838 = phi_6216_;
phi_6215_ = _e838;
continue;
} else {
break;
}
continuing {
let _e840 = phi_6215_;
let _e985 = local_23;
phi_6177_ = _e985;
phi_6169_ = _e840;
phi_6164_ = (_e592 - 1i);
}
}
let _e842 = wfW;
let _e846 = given.uOwn[7i];
if (_e846 == 0f) {
phi_6165_ = -0.34f;
} else {
phi_6165_ = (_e554 - _e560);
}
let _e850 = phi_6165_;
let _e851 = wfW;
let _e854 = vec2<f32>((0.24f * _e842), (_e850 + (0.0336f * _e851)));
let _e856 = (_e854 + (vec2<f32>(-0.15f, -0.005f) * _e586));
let _e858 = (_e854 + (vec2<f32>(0.02f, 0.31f) * _e586));
let _e859 = (_e858 - _e856);
let _e860 = normalize(_e859);
ax = _e860;
let _e861 = (*p_11);
let _e862 = (_e861 - _e856);
let _e863 = length(_e859);
let _e864 = dot(_e862, _e860);
let _e866 = ax[1u];
let _e868 = ax[0u];
let _e871 = dot(_e862, vec2<f32>(_e866, -(_e868)));
let _e872 = (_e864 > -0.02f);
phi_4946_ = _e872;
if _e872 {
phi_4946_ = (_e864 < (_e863 + 0.01f));
}
let _e876 = phi_4946_;
phi_4952_ = _e876;
if _e876 {
phi_4952_ = (abs(_e871) < 0.04f);
}
let _e880 = phi_4952_;
let _e1007 = local_24;
phi_6175_ = _e1007;
if _e880 {
let _e882 = mix(0.026f, 0.012f, (_e864 / _e863));
let _e886 = abs(_e871);
param_103 = (_e886 - _e882);
param_104 = 0.0024f;
let _e888 = wfPx;
param_105 = _e888;
let _e889 = wfLine_f((&param_103), (&param_104), (&param_105));
param_106 = ((fract((_e864 * 27.777779f)) - 0.5f) * 0.036f);
param_107 = 0.0017f;
let _e891 = wfPx;
param_108 = _e891;
let _e892 = wfLine_f((&param_106), (&param_107), (&param_108));
let _e900 = wfPx;
let _e907 = (*p_11);
param_109 = _e907;
param_110 = 0f;
param_111 = 0.44f;
let _e909 = given.uPhrase;
param_112 = _e909;
let _e910 = (*p_11)[0u];
param_113 = _e910;
let _e911 = wfClear_f((&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
let _e913 = local_22;
param_114 = _e913;
param_115 = _e563;
param_116 = vec3<f32>(0.16f, 0.13f, 0.11f);
param_117 = (max(_e889, ((_e892 * step(_e886, _e882)) * step(_e864, (_e863 - 0.01f)))) * (clamp((((_e863 - _e864) / _e900) + 0.5f), 0f, 1f) * smoothstep(0f, 0.015f, _e864)));
param_118 = _e911;
let _e914 = wfLay_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118));
phi_6175_ = _e914;
}
let _e916 = phi_6175_;
let _e917 = (*p_11);
let _e920 = ((_e917 - _e854) / vec2(_e586));
ap = _e920;
let _e922 = ap[0u];
let _e924 = (abs(_e922) < 0.23f);
phi_5046_ = _e924;
if _e924 {
let _e926 = ap[1u];
phi_5046_ = (_e926 > 0.2f);
}
let _e929 = phi_5046_;
phi_5052_ = _e929;
if _e929 {
let _e931 = ap[1u];
phi_5052_ = (_e931 < 0.36f);
}
let _e934 = phi_5052_;
phi_6172_ = _e916;
if _e934 {
let _e935 = (*p_11);
param_119 = _e935;
param_120 = 0f;
param_121 = 0.5f;
let _e937 = given.uPhrase;
param_122 = _e937;
let _e938 = (*p_11)[0u];
param_123 = _e938;
let _e939 = wfClear_f((&param_119), (&param_120), (&param_121), (&param_122), (&param_123));
at_2 = array<vec2<f32>, 5>(vec2<f32>(-0.1835f, 0.263f), vec2<f32>(-0.1425f, 0.236f), vec2<f32>(-0.122f, 0.297f), vec2<f32>(0.168f, 0.259f), vec2<f32>(0.1f, 0.246f));
phi_6176_ = _e916;
phi_6171_ = 0i;
loop {
let _e941 = phi_6176_;
let _e943 = phi_6171_;
local_26 = _e941;
if (_e943 < 5i) {
let _e946 = at_2[_e943];
let _e947 = (_e920 - _e946);
let _e951 = wfPx;
let _e957 = given.uKeys;
param_124 = _e941;
param_125 = _e563;
param_126 = (mix(vec3<f32>(0.34f, 0.15f, 0.12f), vec3<f32>(0.82f, 0.2f, 0.11f), vec3(clamp((0.35f + _e957), 0f, 1f))) * (1f + (0.5f * (1f - smoothstep(0f, 0.004f, length((_e947 - vec2<f32>(0.0012f, 0.002f))))))));
param_127 = clamp(((((0.0052f - length((_e947 * vec2<f32>(1f, 1.06f)))) / _e951) * _e586) + 0.5f), 0f, 1f);
param_128 = max(_e939, (0.85f * _e957));
let _e971 = wfLay_f((&param_124), (&param_125), (&param_126), (&param_127), (&param_128));
local_25 = _e971;
continue;
} else {
break;
}
continuing {
let _e1012 = local_25;
phi_6176_ = _e1012;
phi_6171_ = (_e943 + 1i);
}
}
let _e1016 = local_26;
phi_6172_ = _e1016;
}
let _e974 = phi_6172_;
let _e975 = (_e858 + vec2<f32>(0f, 0.002f));
param_129 = _e974;
param_130 = _e563;
let _e976 = (*p_11);
param_131 = _e976;
param_132 = _e975;
let _e977 = wfFall_f((&param_129), (&param_130), (&param_131), (&param_132));
let _e978 = (*p_11);
param_133 = _e978;
param_134 = _e975;
let _e979 = wfCrow_f((&param_133), (&param_134));
return mix(_e977, vec3<f32>(0.03f, 0.03f, 0.04f), vec3(_e979));
}
fn hash11_f(n_2: ptr<function, f32>) -> f32 {
let _e456 = (*n_2);
return fract((sin((_e456 * 127.1f)) * 43758.547f));
}
fn wfPost_f(u: ptr<function, f32>) -> vec2<f32> {
let _e456 = wfW;
let _e457 = (*u);
let _e460 = (*u);
let _e462 = (*u);
let _e467 = wfNear;
let _e470 = (*u);
return vec2<f32>(((_e456 * ((0.1f + (0.84f * _e457)) - ((0.45f * _e460) * (1f - _e462)))) + (1.1f * _e467)), (0.03f - (0.45f * _e470)));
}
fn wfH_f(n_3: ptr<function, f32>) -> f32 {
let _e456 = (*n_3);
(*n_3) = fract((_e456 * 0.1031f));
let _e459 = (*n_3);
let _e461 = (*n_3);
(*n_3) = (_e461 * (_e459 + 33.33f));
let _e463 = (*n_3);
let _e464 = (*n_3);
let _e466 = (*n_3);
(*n_3) = (_e466 * (_e463 + _e464));
let _e468 = (*n_3);
return fract(_e468);
}
fn wfN_f(x_3: ptr<function, f32>) -> f32 {
var param_135: f32;
var param_136: f32;
let _e458 = (*x_3);
let _e459 = floor(_e458);
let _e460 = (*x_3);
let _e461 = fract(_e460);
param_135 = _e459;
let _e462 = wfH_f((&param_135));
param_136 = (_e459 + 1f);
let _e464 = wfH_f((&param_136));
return mix(_e462, _e464, ((_e461 * _e461) * (3f - (2f * _e461))));
}
fn wfFir_f(q_4: ptr<function, vec2<f32>>, h_1: ptr<function, f32>, seed_2: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_137: f32;
var param_138: f32;
var param_139: f32;
let _e463 = (*q_4)[1u];
let _e464 = (*h_1);
let _e465 = (_e463 / _e464);
if ((_e465 < -0.1f) || (_e465 > 1.1f)) {
return 0f;
}
let _e469 = wfGale;
if (_e469 > 0f) {
let _e471 = (*h_1);
param_137 = clamp(_e465, 0f, 1f);
let _e473 = wfMoved_f((&param_137));
let _e477 = (*q_4)[0u];
(*q_4)[0u] = (_e477 - ((_e471 * _e473) * 0.8f));
}
let _e480 = (*q_4)[0u];
let _e483 = (*seed_2);
let _e487 = (*q_4)[0u];
let _e489 = (*h_1);
let _e492 = ((((sign(_e480) * 40f) + (_e483 * 310f)) + 80f) + ((abs(_e487) / _e489) * 14f));
param_138 = ((_e465 * 21f) + _e492);
let _e495 = wfN_f((&param_138));
param_139 = ((_e465 * 47f) + (_e492 * 1.7f));
let _e500 = wfN_f((&param_139));
let _e503 = (*h_1);
let _e504 = (*seed_2);
let _e515 = (*soft);
let _e517 = (*soft);
let _e518 = (*q_4)[0u];
return (((1f - smoothstep(-(_e515), _e517, (abs(_e518) - (((_e503 * (0.1f + (0.06f * _e504))) * pow(max((1f - _e465), 0f), 0.85f)) * (0.5f + (0.75f * ((0.6f * _e495) + (0.4f * _e500)))))))) * (1f - smoothstep(0.86f, 1f, _e465))) * smoothstep(-0.1f, 0.12f, _e465));
}
fn band_f(x_4: ptr<function, f32>) -> f32 {
let _e456 = (*x_4);
let _e458 = (clamp(_e456, 0f, 1f) * 15f);
let _e460 = i32(floor(_e458));
let _e463 = given.uBands[_e460];
let _e468 = given.uBands[min((_e460 + 1i), 15i)];
return mix(_e463, _e468, fract(_e458));
}
fn wfFirs_f(p_12: ptr<function, vec2<f32>>, y0_1: ptr<function, f32>, sp: ptr<function, f32>, tall: ptr<function, f32>, seed_3: ptr<function, f32>, soft_1: ptr<function, f32>) -> f32 {
var param_140: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: vec2<f32>;
var phi_6108_: f32;
var phi_6107_: i32;
var local_27: f32;
var local_28: f32;
let _e470 = (*p_12)[0u];
let _e471 = (*sp);
phi_6108_ = 0f;
phi_6107_ = -1i;
loop {
let _e474 = phi_6108_;
let _e476 = phi_6107_;
local_27 = _e474;
if (_e476 <= 1i) {
let _e480 = (floor((_e470 / _e471)) + f32(_e476));
let _e481 = (*seed_3);
param_140 = vec2<f32>(_e480, _e481);
let _e483 = hash21_f((&param_140));
let _e485 = fract((_e483 * 7.7f));
let _e487 = (_e485 - 0.5f);
let _e490 = (*sp);
let _e491 = (((_e480 + 0.5f) + (0.6f * _e487)) * _e490);
let _e493 = (*seed_3);
param_141 = (((_e491 * 2.6f) + (_e493 * 13f)) + 50f);
let _e497 = wfN_f((&param_141));
let _e498 = wfMany;
let _e501 = smoothstep(0.34f, 0.62f, (_e497 + (0.45f * _e498)));
let _e502 = wfW;
param_142 = clamp((((_e491 / _e502) + 1f) * 0.5f), 0f, 1f);
let _e507 = band_f((&param_142));
let _e508 = (*tall);
let _e514 = given.uEnergy;
let _e522 = (*p_12);
let _e523 = (*y0_1);
param_143 = (_e522 - vec2<f32>(_e491, (_e523 + (0.02f * _e487))));
param_144 = (((_e508 * (0.55f + (0.6f * _e483))) * (0.8f + ((0.45f * _e507) * (0.4f + _e514)))) * (0.55f + (0.45f * _e501)));
param_145 = _e483;
let _e528 = (*soft_1);
param_146 = _e528;
let _e529 = wfFir_f((&param_143), (&param_144), (&param_145), (&param_146));
local_28 = max(_e474, ((_e529 * _e501) * (0.75f + (0.25f * _e485))));
continue;
} else {
break;
}
continuing {
let _e568 = local_28;
phi_6108_ = _e568;
phi_6107_ = (_e476 + 1i);
}
}
let _e536 = (*tall);
let _e539 = (*p_12)[1u];
let _e540 = (*y0_1);
let _e543 = given.uLow;
let _e546 = (*p_12)[0u];
let _e549 = given.uTime;
let _e553 = given.uTravel;
let _e556 = (*seed_3);
param_147 = vec2<f32>((((_e546 * 3f) + (_e549 * 0.012f)) + (_e553 * 0.015f)), _e556);
let _e558 = noise_f((&param_147));
let _e564 = local_27;
return (_e564 * smoothstep(-0.03f, (_e536 * 0.55f), (((_e539 - _e540) - (0.05f * _e543)) - (0.1f * (_e558 - 0.5f)))));
}
fn wfField_f(p_13: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_148: vec2<f32>;
var param_149: f32;
var param_150: vec3<f32>;
var param_151: vec2<f32>;
var param_152: f32;
var param_153: vec3<f32>;
var param_154: vec2<f32>;
var param_155: f32;
var f_2: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec2<f32>;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: f32;
var param_168: i32;
var param_169: vec2<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: vec2<f32>;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var param_180: i32;
var q_5: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: i32;
var param_188: vec3<f32>;
var param_189: vec3<f32>;
var param_190: vec3<f32>;
var param_191: f32;
var param_192: f32;
var w_2: vec2<f32>;
var param_193: f32;
var at_3: vec2<f32>;
var param_194: f32;
var o_1: vec2<f32>;
var param_195: f32;
var nx: vec2<f32>;
var param_196: f32;
var param_197: i32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: vec2<f32>;
var param_207: f32;
var param_208: vec2<f32>;
var param_209: f32;
var param_210: f32;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: i32;
var tb: vec2<f32>;
var t_2: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var param_224: vec2<f32>;
var param_225: i32;
var param_226: i32;
var param_227: bool;
var param_228: vec2<f32>;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: vec2<f32>;
var param_233: vec2<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: i32;
var param_241: vec3<f32>;
var param_242: vec3<f32>;
var param_243: vec3<f32>;
var param_244: f32;
var param_245: f32;
var param_246: f32;
var param_247: vec3<f32>;
var param_248: vec3<f32>;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var param_254: vec3<f32>;
var param_255: vec3<f32>;
var param_256: vec2<f32>;
var param_257: vec2<f32>;
var param_258: vec2<f32>;
var param_259: vec2<f32>;
var phi_6112_: vec3<f32>;
var phi_3199_: bool;
var phi_6109_: vec2<f32>;
var phi_6115_: vec3<f32>;
var phi_3361_: bool;
var phi_3367_: bool;
var phi_6124_: vec3<f32>;
var phi_6123_: vec3<f32>;
var phi_6116_: i32;
var phi_3725_: bool;
var phi_3774_: bool;
var phi_3782_: bool;
var phi_3792_: bool;
var phi_3803_: bool;
var phi_6127_: vec3<f32>;
var phi_3886_: bool;
var phi_3894_: bool;
var phi_6163_: vec3<f32>;
var local_29: vec3<f32>;
var phi_6141_: f32;
var phi_6137_: f32;
var phi_6139_: vec3<f32>;
var phi_6161_: vec3<f32>;
var phi_6162_: vec3<f32>;
var local_30: vec3<f32>;
var local_31: vec3<f32>;
let _e576 = (*p_13);
param_148 = _e576;
param_149 = 0.02f;
let _e577 = wfAir_f((&param_148), (&param_149));
param_150 = _e577;
let _e578 = (*p_13);
param_151 = _e578;
param_152 = 0.02f;
let _e579 = wfSnow_f((&param_150), (&param_151), (&param_152));
let _e582 = given.uOwn[5i];
phi_6112_ = _e579;
if (_e582 < 0f) {
param_153 = _e579;
let _e584 = (*p_13);
param_154 = _e584;
param_155 = 0.06f;
let _e585 = wfHills_f((&param_153), (&param_154), (&param_155));
phi_6112_ = _e585;
}
let _e587 = phi_6112_;
let _e589 = (*p_13)[1u];
let _e590 = wfWet;
let _e593 = (_e589 > (-0.08f - (0.3f * _e590)));
phi_3199_ = _e593;
if _e593 {
let _e594 = (*p_13)[1u];
let _e595 = wfMany;
phi_3199_ = (_e594 < (0.36f + (0.3f * _e595)));
}
let _e600 = phi_3199_;
phi_6115_ = _e587;
if _e600 {
let _e601 = (*p_13);
let _e602 = (_e601 - vec2<f32>(0f, 0.012f));
f_2 = _e602;
let _e603 = wfMany;
let _e605 = (1f + (1.25f * _e603));
param_156 = _e602;
let _e606 = wfMirror_f((&param_156));
let _e607 = param_156;
f_2 = _e607;
let _e608 = wfFew;
let _e610 = (_e606 * (1f - _e608));
let _e612 = f_2[1u];
let _e613 = (*p_13)[1u];
if (_e612 == (_e613 - 0.012f)) {
let _e616 = (*p_13);
phi_6109_ = _e616;
} else {
let _e617 = f_2;
phi_6109_ = (_e617 + vec2<f32>(0f, 0.012f));
}
let _e620 = phi_6109_;
f_2 = _e620;
let _e621 = wfMany;
param_157 = _e620;
param_158 = 0.055f;
param_159 = (0.03f * (1f + (0.35f * _e621)));
param_160 = (0.15f * _e605);
param_161 = 3f;
param_162 = 0.0035f;
let _e626 = wfFirs_f((&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162));
let _e627 = (*p_13);
param_163 = _e627;
param_164 = 1f;
param_165 = 0.06f;
let _e629 = given.uDrone;
param_166 = _e629;
let _e631 = (*p_13)[0u];
param_167 = _e631;
let _e632 = wfClear_f((&param_163), (&param_164), (&param_165), (&param_166), (&param_167));
param_168 = 0i;
let _e634 = wfInk_f((&param_168));
let _e639 = wfMany;
let _e644 = f_2;
param_169 = _e644;
param_170 = 0.01f;
param_171 = (0.04f * (1f + (0.35f * _e639)));
param_172 = (0.18f * _e605);
param_173 = 8f;
param_174 = 0.002f;
let _e645 = wfFirs_f((&param_169), (&param_170), (&param_171), (&param_172), (&param_173), (&param_174));
let _e646 = (*p_13);
param_175 = _e646;
param_176 = 0.85f;
param_177 = 0.1f;
param_178 = _e629;
let _e647 = (*p_13)[0u];
param_179 = _e647;
let _e648 = wfClear_f((&param_175), (&param_176), (&param_177), (&param_178), (&param_179));
param_180 = 0i;
let _e650 = wfInk_f((&param_180));
phi_6115_ = mix(mix(_e587, _e634, vec3(((_e626 * (_e632 * _e610)) * 0.36f))), _e650, vec3(((_e645 * (_e648 * _e610)) * 0.66f)));
}
let _e656 = phi_6115_;
let _e657 = wfW;
let _e660 = wfFar;
let _e663 = (mix(0.7f, 1f, smoothstep(0.3f, 0.85f, _e657)) * (1f + (1.3f * _e660)));
let _e664 = wfPx;
let _e665 = (_e664 / _e663);
let _e666 = (*p_13);
let _e667 = wfW;
let _e670 = wfNear;
let _e673 = wfFar;
let _e675 = wfW;
let _e678 = wfFar;
let _e684 = ((_e666 - vec2<f32>(((((0.36f * _e667) + 0.02f) + (0.9f * _e670)) - ((0.36f * _e673) * _e675)), (-0.06f - (0.09f * _e678)))) / vec2(_e663));
q_5 = _e684;
param_181 = _e684;
let _e685 = wfMirror_f((&param_181));
let _e686 = param_181;
q_5 = _e686;
let _e688 = q_5[0u];
let _e690 = (abs(_e688) < 0.14f);
phi_3361_ = _e690;
if _e690 {
let _e692 = q_5[1u];
phi_3361_ = (_e692 > -0.04f);
}
let _e695 = phi_3361_;
phi_3367_ = _e695;
if _e695 {
let _e697 = q_5[1u];
phi_3367_ = (_e697 < 0.3f);
}
let _e700 = phi_3367_;
phi_6124_ = _e656;
if _e700 {
let _e701 = wfFar;
let _e704 = wfFar;
let _e707 = (*p_13);
param_182 = _e707;
param_183 = (0.6f - (0.35f * _e701));
param_184 = (0.2f + (0.2f * _e704));
let _e709 = given.uTexture;
param_185 = _e709;
let _e711 = (*p_13)[0u];
param_186 = _e711;
let _e712 = wfClear_f((&param_182), (&param_183), (&param_184), (&param_185), (&param_186));
let _e713 = (_e712 * _e685);
param_187 = 2i;
let _e714 = wfInk_f((&param_187));
let _e715 = q_5[0u];
let _e719 = q_5[0u];
let _e725 = q_5[1u];
let _e728 = q_5[1u];
let _e733 = clamp(((min((_e728 + 0.004f), min((0.047f - abs((_e715 + 0.03f))), ((0.075f - (abs((_e719 + 0.03f)) * 0.95f)) - _e725))) / _e665) + 0.5f), 0f, 1f);
let _e734 = q_5[0u];
let _e736 = q_5[1u];
let _e739 = ((_e734 + 0.03f) - ((0.075f - _e736) * 1.044f));
let _e740 = q_5[1u];
let _e742 = q_5[1u];
let _e745 = q_5[0u];
let _e752 = clamp(((min(min((_e740 + 0.004f), (0.031f - _e742)), (0.033f - abs((_e745 - 0.05f)))) / _e665) + 0.5f), 0f, 1f);
let _e754 = (1f - _e733);
let _e756 = wfRime;
let _e762 = q_5[1u];
param_188 = _e656;
param_189 = _e577;
param_190 = (_e714 * (1f + (((2f * _e752) * _e754) * (1f - _e756))));
param_191 = (max(_e733, _e752) * smoothstep(-0.006f, 0.006f, _e762));
param_192 = _e713;
let _e765 = wfLay_f((&param_188), (&param_189), (&param_190), (&param_191), (&param_192));
let _e766 = q_5[0u];
let _e770 = q_5[1u];
let _e772 = q_5[1u];
let _e782 = q_5[1u];
let _e784 = q_5[1u];
let _e794 = q_5[1u];
let _e796 = q_5[0u];
let _e806 = q_5[0u];
let _e812 = smoothstep(0f, 0.07f, _e739);
let _e816 = wfNight;
let _e827 = q_5;
w_2 = (abs((_e827 - vec2<f32>(-0.03f, 0.023f))) - vec2<f32>(0.008f, 0.011f));
let _e832 = w_2[0u];
let _e834 = w_2[1u];
let _e841 = given.uKeys;
let _e844 = wfNight;
let _e850 = wfNight;
let _e858 = (_e827 - vec2<f32>(-0.03f, 0.005f));
let _e859 = dot(_e858, _e858);
let _e864 = wfNight;
let _e870 = q_5[1u];
let _e872 = max((_e870 - 0.1f), 0f);
let _e873 = q_5[0u];
let _e875 = (0.1f * _e872);
let _e876 = q_5[1u];
let _e879 = given.uTime;
param_193 = (((_e873 - 0.02f) - (_e875 + ((0.02f * sin(((_e876 * 22f) - (_e879 * 0.5f)))) * clamp((_e872 * 8f), 0f, 1f)))) / (0.005f + _e875));
let _e892 = wfSq_f((&param_193));
let _e895 = q_5[1u];
let _e898 = q_5[1u];
let _e903 = given.uMic;
phi_6124_ = mix((mix(mix(mix(_e765, _e714, vec3((clamp(((min((0.0055f - abs((_e766 - 0.02f))), min((_e770 - 0.083f), (0.106f - _e772))) / _e665) + 0.5f), 0f, 1f) * _e713))), ((_e577 * (1.03f - (0.06f * _e812))) + ((vec3<f32>(0.13f, 0.16f, 0.2f) * _e816) * (1f - (0.4f * _e812)))), vec3((max(clamp(((min(min((0.083f - _e782), (_e784 - 0.026f)), min((_e739 + 0.004f), (0.077f - _e739))) / _e665) + 0.5f), 0f, 1f), (clamp((((0.005f - abs(((_e794 - 0.079f) + (abs((_e796 + 0.03f)) * 0.95f)))) / _e665) + 0.5f), 0f, 1f) * step(abs((_e806 + 0.03f)), 0.054f))) * clamp((_e713 * 1.6f), 0f, 1f)))), mix(vec3<f32>(0.3f, 0.3f, 0.32f), vec3<f32>(1f, 0.74f, 0.36f), vec3(clamp(((0.2f + (_e841 * 1.4f)) + (0.6f * _e844)), 0f, 1f))), vec3((clamp(((-(max(_e832, _e834)) / _e665) + 0.5f), 0f, 1f) * max(_e713, (max(_e841, (0.8f * _e850)) * 0.7f))))) + (((vec3<f32>(0.1f, 0.04f, -0.06f) * exp((_e859 * -900f))) * max(_e841, (0.7f * _e864))) * _e754)), (_e577 * 0.74f), vec3((((exp(-(_e892)) * smoothstep(0.1f, 0.11f, _e895)) * (1f - smoothstep(0.14f, 0.3f, _e898))) * max((0.6f * _e903), ((0.35f * _e713) * _e709)))));
}
let _e912 = phi_6124_;
phi_6123_ = _e912;
phi_6116_ = 0i;
loop {
let _e914 = phi_6123_;
let _e916 = phi_6116_;
local_29 = _e914;
local_31 = _e914;
if (_e916 < 10i) {
let _e918 = (*p_13)[1u];
let _e919 = (_e918 > 0.03f);
phi_3725_ = _e919;
if !(_e919) {
let _e922 = (*p_13)[0u];
let _e923 = wfW;
phi_3725_ = (_e922 < (0.05f * _e923));
}
let _e927 = phi_3725_;
if _e927 {
break;
}
let _e928 = f32(_e916);
let _e929 = (0.5f * _e928);
let _e930 = (1f + _e929);
let _e931 = (1f / _e930);
param_194 = _e931;
let _e932 = wfPost_f((&param_194));
at_3 = _e932;
let _e933 = (0.16f / _e930);
let _e934 = (*p_13);
o_1 = (_e934 - _e932);
param_195 = (_e928 + 2f);
let _e937 = hash11_f((&param_195));
let _e938 = (_e929 + 1.5f);
param_196 = (1f / _e938);
let _e940 = wfPost_f((&param_196));
nx = _e940;
let _e942 = (_e928 < 8.5f);
phi_3774_ = _e942;
if _e942 {
let _e944 = (*p_13)[0u];
let _e946 = at_3[0u];
phi_3774_ = (_e944 < _e946);
}
let _e949 = phi_3774_;
phi_3782_ = _e949;
if _e949 {
let _e951 = (*p_13)[0u];
let _e953 = nx[0u];
phi_3782_ = (_e951 > _e953);
}
let _e956 = phi_3782_;
phi_3792_ = _e956;
if _e956 {
let _e957 = (*p_13)[1u];
let _e959 = nx[1u];
phi_3792_ = (_e957 > (_e959 - _e933));
}
let _e963 = phi_3792_;
phi_3803_ = _e963;
if _e963 {
let _e964 = (*p_13)[1u];
let _e966 = nx[1u];
phi_3803_ = (_e964 < (_e966 + (0.24f / _e930)));
}
let _e971 = phi_3803_;
phi_6127_ = _e914;
if _e971 {
let _e973 = (*p_13)[0u];
let _e975 = nx[0u];
let _e978 = at_3[0u];
let _e979 = nx[0u];
let _e982 = ((_e973 - _e975) / max((_e978 - _e979), 0.0001f));
let _e984 = nx[1u];
let _e988 = at_3[1u];
param_197 = 1i;
let _e997 = wfInk_f((&param_197));
let _e998 = (*p_13)[1u];
param_198 = (_e998 - (mix((_e984 + (0.128f / _e938)), (_e988 + (0.128f / _e930)), _e982) - (((0.041599996f / _e930) * _e982) * (1f - _e982))));
param_199 = (0.0007f * (0.4f + _e931));
let _e1002 = wfPx;
param_200 = _e1002;
let _e1003 = wfLine_f((&param_198), (&param_199), (&param_200));
let _e1006 = (*p_13);
param_201 = _e1006;
param_202 = (0.15f + (0.07f * _e928));
param_203 = 0.2f;
let _e1008 = given.uPad;
param_204 = _e1008;
let _e1009 = (*p_13)[0u];
param_205 = _e1009;
let _e1010 = wfClear_f((&param_201), (&param_202), (&param_203), (&param_204), (&param_205));
phi_6127_ = mix(_e914, _e997, vec3(((_e1003 * _e1010) * 0.7f)));
}
let _e1016 = phi_6127_;
let _e1018 = o_1[0u];
let _e1020 = (abs(_e1018) < _e933);
phi_3886_ = _e1020;
if _e1020 {
let _e1022 = o_1[1u];
phi_3886_ = (_e1022 > (-0.16f / _e930));
}
let _e1026 = phi_3886_;
phi_3894_ = _e1026;
if _e1026 {
let _e1028 = o_1[1u];
phi_3894_ = (_e1028 < (0.22399999f / _e930));
}
let _e1032 = phi_3894_;
phi_6163_ = _e1016;
if _e1032 {
let _e1033 = o_1;
param_206 = _e1033;
let _e1034 = wfMirror_f((&param_206));
let _e1035 = param_206;
o_1 = _e1035;
let _e1037 = o_1[1u];
let _e1041 = o_1[1u];
param_207 = clamp((_e1041 / _e933), 0f, 1f);
let _e1044 = wfMoved_f((&param_207));
let _e1047 = o_1[0u];
o_1[0u] = (_e1047 - (((_e1037 * (_e937 - 0.5f)) * 0.22f) + (_e933 * _e1044)));
let _e1051 = (_e933 * (0.052f + (0.02f * _e937)));
let _e1056 = (_e933 * (0.85f + (0.3f * fract((_e937 * 5f)))));
let _e1057 = o_1[1u];
let _e1062 = o_1[0u];
let _e1065 = wfPx;
let _e1069 = o_1[1u];
let _e1071 = wfPx;
let _e1078 = o_1[1u];
param_208 = _e932;
param_209 = (0.15f + (_e928 * 0.06666667f));
param_210 = (0.56f - (_e928 * 0.033333335f));
let _e1087 = given.uPad;
param_211 = _e1087;
let _e1089 = at_3[0u];
param_212 = _e1089;
let _e1090 = wfClear_f((&param_208), (&param_209), (&param_210), (&param_211), (&param_212));
let _e1091 = (_e1090 * _e1034);
let _e1093 = o_1[0u];
param_213 = (_e1093 / (0.0256f / _e930));
let _e1096 = wfSq_f((&param_213));
let _e1098 = o_1[1u];
param_214 = (_e1098 / (0.0095999995f / _e930));
let _e1101 = wfSq_f((&param_214));
param_215 = 1i;
let _e1107 = wfInk_f((&param_215));
let _e1109 = o_1[0u];
let _e1117 = o_1;
let _e1127 = wfPx;
let _e1133 = o_1[1u];
phi_6163_ = mix(mix((_e1016 * (1f - ((0.1f * _e1091) * exp((-(_e1096) - _e1101))))), (_e1107 * (1f + (0.5f * smoothstep(-(_e1051), _e1051, _e1109)))), vec3((((clamp(((((_e1051 * (1f - ((0.15f * _e1057) / _e933))) - abs(_e1062)) / _e1065) + 0.5f), 0f, 1f) * clamp((((_e1056 - _e1069) / _e1071) + 0.5f), 0f, 1f)) * smoothstep((-0.0032f / _e930), (0.0224f / _e930), _e1078)) * _e1091))), (_e577 * 1.02f), vec3(((clamp(((((1f - length(((_e1117 - vec2<f32>(0f, _e1056)) / vec2<f32>((_e1051 * 1.45f), (_e1051 * 1.1f))))) * _e1051) / _e1127) + 0.5f), 0f, 1f) * step((_e1056 - (_e1051 * 0.3f)), _e1133)) * _e1091)));
}
let _e1141 = phi_6163_;
local_30 = _e1141;
continue;
} else {
break;
}
continuing {
let _e1339 = local_30;
phi_6123_ = _e1339;
phi_6116_ = (_e916 + 1i);
}
}
let _e1143 = wfW;
let _e1146 = wfNear;
let _e1147 = wfW;
let _e1152 = wfFar;
let _e1153 = wfW;
let _e1157 = ((vec2<f32>((-0.6f * _e1143), -0.26f) + (vec2<f32>((0.5f * _e1147), -0.1f) * _e1146)) + (vec2<f32>((1.28f * _e1153), 0.2f) * _e1152));
tb = _e1157;
let _e1158 = wfW;
let _e1161 = wfNear;
let _e1164 = wfFar;
let _e1167 = (mix(0.4f, 0.58f, smoothstep(0.3f, 0.85f, _e1158)) * ((1f + (0.45f * _e1161)) - (0.6f * _e1164)));
let _e1168 = (*p_13);
let _e1171 = ((_e1168 - _e1157) / vec2(_e1167));
t_2 = _e1171;
param_216 = _e1171;
let _e1172 = wfMirror_f((&param_216));
let _e1173 = param_216;
t_2 = _e1173;
let _e1175 = given.uPhrase;
let _e1177 = given.uHits;
let _e1180 = (*p_13)[0u];
let _e1182 = tb[0u];
param_217 = (((_e1180 - _e1182) - 0.2f) * 5f);
let _e1186 = wfSq_f((&param_217));
let _e1191 = (*p_13);
param_218 = _e1191;
param_219 = 0.1f;
param_220 = 0.42f;
param_221 = max(_e1175, ((0.55f * _e1177) * exp(-(_e1186))));
let _e1192 = (*p_13)[0u];
param_222 = _e1192;
let _e1193 = wfClear_f((&param_218), (&param_219), (&param_220), (&param_221), (&param_222));
let _e1194 = (_e1193 * _e1172);
let _e1195 = t_2;
let _e1196 = wfGale;
let _e1201 = wfGale;
let _e1357 = local_31;
phi_6162_ = _e1357;
if (length(((_e1195 - vec2<f32>((0.12f + (0.2f * _e1196)), 0.52f)) / vec2<f32>((0.85f + (0.3f * _e1201)), 0.7f))) < 1f) {
let _e1209 = t_2[1u];
let _e1211 = t_2[1u];
let _e1214 = given.uTime;
let _e1216 = t_2[1u];
let _e1221 = t_2[1u];
param_223 = _e1221;
let _e1222 = wfMoved_f((&param_223));
let _e1225 = t_2[0u];
t_2[0u] = (_e1225 - ((((0.006f * _e1209) * _e1211) * sin(((_e1214 * 0.37f) + (_e1216 * 2f)))) + _e1222));
let _e1227 = wfPx;
let _e1229 = t_2;
param_224 = _e1229;
param_225 = 326i;
param_226 = 10i;
param_227 = false;
param_228 = vec2<f32>(0.16f, 1f);
param_229 = (_e1227 / _e1167);
let _e1230 = wfTree_f((&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
let _e1232 = given.uLow;
let _e1234 = wfN2_;
let _e1237 = t_2[1u];
let _e1241 = t_2[0u];
param_230 = (_e1241 * 6.25f);
let _e1243 = wfSq_f((&param_230));
let _e1245 = t_2[1u];
param_231 = ((_e1245 - 0.005f) * 33.333336f);
let _e1248 = wfSq_f((&param_231));
let _e1254 = local_29;
let _e1255 = (_e1254 * (1f - ((0.12f * _e1194) * exp((-(_e1243) - _e1248)))));
let _e1256 = wfLeaf;
if (_e1256 > 0f) {
let _e1258 = wfPx;
let _e1260 = t_2;
param_232 = _e1260;
param_233 = vec2<f32>(0.1f, 0.62f);
param_234 = vec2<f32>(0.56f, 0.44f);
param_235 = 3f;
param_236 = (_e1258 / _e1167);
let _e1261 = wfLeaves_f((&param_232), (&param_233), (&param_234), (&param_235), (&param_236), (&param_237));
let _e1262 = param_237;
phi_6141_ = _e1262;
phi_6137_ = _e1261;
} else {
phi_6141_ = f32();
phi_6137_ = 0f;
}
let _e1264 = phi_6141_;
let _e1266 = phi_6137_;
let _e1267 = wfLeaf;
phi_6139_ = _e1255;
if (_e1267 > 0f) {
let _e1269 = wfLeaf;
let _e1272 = t_2[0u];
param_238 = ((_e1272 - 0.1f) * 2.5f);
let _e1275 = wfSq_f((&param_238));
let _e1277 = t_2[1u];
param_239 = ((_e1277 - 0.005f) * 33.333336f);
let _e1280 = wfSq_f((&param_239));
phi_6139_ = (_e1255 * (1f - (((0.2f * _e1269) * _e1194) * exp((-(_e1275) - _e1280)))));
}
let _e1287 = phi_6139_;
param_240 = 3i;
let _e1288 = wfInk_f((&param_240));
param_241 = _e1287;
param_242 = _e577;
param_243 = _e1288;
param_244 = (_e1230 * smoothstep(-0.01f, (0.05f + ((0.3f * _e1232) * _e1234)), _e1237));
param_245 = _e1194;
let _e1289 = wfLay_f((&param_241), (&param_242), (&param_243), (&param_244), (&param_245));
let _e1290 = wfLeaf;
phi_6161_ = _e1289;
if (_e1290 > 0f) {
param_246 = _e1264;
let _e1292 = wfLeafInk_f((&param_246));
param_247 = _e1289;
param_248 = _e577;
param_249 = _e1292;
param_250 = _e1266;
param_251 = _e1194;
let _e1293 = wfLay_f((&param_247), (&param_248), (&param_249), (&param_250), (&param_251));
phi_6161_ = _e1293;
}
let _e1295 = phi_6161_;
let _e1296 = wfLeaf;
let _e1298 = wfCap;
wfCap = (_e1298 * (1f - _e1296));
let _e1301 = wfCap;
let _e1304 = (*p_13)[0u];
let _e1305 = tb[0u];
param_252 = (((_e1304 - _e1305) - 0.2f) * 7.142857f);
let _e1309 = wfSq_f((&param_252));
phi_6162_ = mix(_e1295, (_e577 * 1.03f), vec3(((_e1301 * _e1194) * (1f - (smoothstep(0.1f, 0.6f, _e1177) * exp(-(_e1309)))))));
}
let _e1318 = phi_6162_;
param_253 = 0.43f;
let _e1319 = wfMoved_f((&param_253));
let _e1323 = (_e1157 + (vec2<f32>((0.305f + _e1319), 0.43f) * _e1167));
param_254 = _e1318;
param_255 = _e577;
let _e1324 = (*p_13);
param_256 = _e1324;
param_257 = _e1323;
let _e1325 = wfFall_f((&param_254), (&param_255), (&param_256), (&param_257));
let _e1326 = (*p_13);
param_258 = _e1326;
param_259 = _e1323;
let _e1327 = wfCrow_f((&param_258), (&param_259));
return mix(_e1325, vec3<f32>(0.03f, 0.03f, 0.04f), vec3(_e1327));
}
fn render_f(p_14: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_260: vec2<f32>;
var param_261: vec2<f32>;
var param_262: vec2<f32>;
var param_263: vec3<f32>;
var param_264: vec2<f32>;
var phi_6227_: vec3<f32>;
var phi_6228_: vec3<f32>;
let _e463 = given.uRes[1u];
wfPx = (1f / _e463);
let _e467 = given.uRes[0u];
wfW = clamp(((0.5f * _e467) / _e463), 0.28f, 0.85f);
let _e472 = given.uLoop;
let _e475 = wfW;
wfLoopX = (((_e472 * 2f) - 1f) * (_e475 + 0.15f));
wfLoopA = (smoothstep(0f, 0.12f, _e472) * (1f - smoothstep(0.88f, 1f, _e472)));
let _e483 = (*p_14)[0u];
let _e486 = (*p_14)[1u];
let _e489 = given.uTime;
let _e493 = given.uTravel;
let _e496 = (*p_14)[1u];
let _e498 = (*p_14)[0u];
param_260 = vec2<f32>(((((_e483 * 3f) + _e486) + (_e489 * 0.018f)) + (_e493 * 0.02f)), ((_e496 * 5f) - _e498));
let _e501 = noise_f((&param_260));
wfN2_ = _e501;
let _e504 = given.uOwn[0i];
wfNight = max(_e504, 0f);
wfSun = max(-(_e504), 0f);
let _e510 = given.uOwn[1i];
wfWet = max(_e510, 0f);
wfSoil = max(-(_e510), 0f);
let _e516 = given.uOwn[2i];
wfLeaf = max(_e516, 0f);
wfGale = max(-(_e516), 0f);
let _e522 = given.uOwn[3i];
wfMany = max(_e522, 0f);
wfFew = max(-(_e522), 0f);
let _e528 = given.uOwn[4i];
wfRime = max(_e528, 0f);
wfDye = max(-(_e528), 0f);
let _e534 = given.uOwn[7i];
wfNear = max(_e534, 0f);
wfFar = max(-(_e534), 0f);
let _e539 = given.uVar;
if (_e539 < 0.5f) {
let _e541 = (*p_14);
param_261 = _e541;
let _e542 = wfField_f((&param_261));
phi_6227_ = _e542;
} else {
let _e543 = (*p_14);
param_262 = _e543;
let _e544 = wfOrchard_f((&param_262));
phi_6227_ = _e544;
}
let _e546 = phi_6227_;
let _e549 = given.uOwn[6i];
if (_e549 == 0f) {
phi_6228_ = _e546;
} else {
param_263 = _e546;
let _e551 = (*p_14);
param_264 = _e551;
let _e552 = wfWeather_f((&param_263), (&param_264));
phi_6228_ = _e552;
}
let _e554 = phi_6228_;
return _e554;
}
fn worldStand_f(p_15: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_265: f32;
var phi_6229_: f32;
let _e459 = given.uStand[0u];
param_265 = _e459;
let _e460 = rot_f((&param_265));
let _e461 = (*p_15);
(*p_15) = (_e460 * _e461);
let _e465 = given.uBend[0u];
if (_e465 > 1.5f) {
let _e467 = (6.2831855f / _e465);
let _e468 = (*p_15);
let _e469 = length(_e468);
if (_e469 > 0.00001f) {
let _e472 = (*p_15)[1u];
let _e474 = (*p_15)[0u];
phi_6229_ = atan2(_e472, _e474);
} else {
phi_6229_ = 0f;
}
let _e477 = phi_6229_;
let _e484 = abs(((_e477 - (floor((_e477 / _e467)) * _e467)) - (3.1415927f / _e465)));
(*p_15) = (vec2<f32>(cos(_e484), sin(_e484)) * _e469);
}
let _e491 = given.uBend[1u];
let _e493 = (*p_15);
let _e494 = (*p_15);
let _e499 = (*p_15);
(*p_15) = (_e499 * max(0.2f, (1f + ((0.55f * _e491) * dot(_e493, _e494)))));
let _e503 = given.uBend[2u];
let _e506 = (*p_15)[1u];
let _e509 = given.uTime;
let _e513 = (*p_15)[1u];
let _e521 = (*p_15)[0u];
let _e526 = (*p_15)[0u];
let _e535 = (*p_15);
(*p_15) = (_e535 + (vec2<f32>((sin(((_e506 * 9f) + (_e509 * 0.53f))) + (0.6f * sin(((_e513 * 21f) - (_e509 * 0.71f))))), (sin(((_e521 * 8f) - (_e509 * 0.47f))) + (0.6f * sin(((_e526 * 19f) + (_e509 * 0.67f)))))) * (0.02f * _e503)));
let _e537 = (*p_15);
let _e540 = given.uStand[3u];
let _e544 = given.uStand;
return ((_e537 / vec2(_e540)) + _e544.yz);
}
fn main_1() {
var param_266: vec2<f32>;
var param_267: vec2<f32>;
var param_268: vec3<f32>;
var param_269: vec2<f32>;
var param_270: vec3<f32>;
var param_271: f32;
var param_272: vec3<f32>;
var param_273: vec2<f32>;
var phi_5882_: vec2<f32>;
var phi_5883_: vec3<f32>;
let _e464 = gl_FragCoord_1[0u];
let _e467 = given.uRes[1u];
let _e469 = gl_FragCoord_1[1u];
let _e471 = gl_FragCoord_1;
let _e476 = vec4<f32>(_e464, (_e467 - _e469), _e471.z, _e471.w).xy;
let _e478 = given.uRes;
let _e482 = ((_e476 - (_e478 * 0.5f)) / vec2(_e467));
let _e484 = given.uSize;
let _e487 = (_e482 / vec2((0.5f + _e484)));
let _e489 = given.uWorld;
let _e490 = (_e489 > 0.5f);
phi_5882_ = _e487;
if _e490 {
param_266 = _e487;
let _e491 = worldStand_f((&param_266));
phi_5882_ = _e491;
}
let _e493 = phi_5882_;
param_267 = _e493;
let _e494 = render_f((&param_267));
let _e495 = max(_e494, vec3<f32>(0f, 0f, 0f));
phi_5883_ = _e495;
if _e490 {
param_268 = _e495;
param_269 = _e482;
let _e496 = worldColour_f((&param_268), (&param_269));
phi_5883_ = _e496;
}
let _e498 = phi_5883_;
param_270 = _e498;
let _e500 = given.uHue;
param_271 = _e500;
let _e501 = hueShift_f((&param_270), (&param_271));
param_272 = _e501;
let _e502 = grade_f((&param_272));
let _e504 = given.uTime;
param_273 = (_e476 + vec2((fract(_e504) * 91.7f)));
let _e509 = hash21_f((&param_273));
let _e514 = clamp((_e502 + vec3(((_e509 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e514.x, _e514.y, _e514.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
