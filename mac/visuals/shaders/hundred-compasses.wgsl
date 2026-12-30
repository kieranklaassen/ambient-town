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
var<private> hcRo: vec3<f32>;
var<private> hcRd: vec3<f32>;
var<private> hcPx: f32;
var<private> hcU: vec2<f32>;
var<private> hcK: f32;
var<private> hcIron: f32;
var<private> hcPale: f32;
var<private> hcStar: f32;
var<private> hcWave: f32;
var<private> hcNight: f32;
var<private> hcSky: vec3<f32>;
var<private> hcKey: vec3<f32>;
var<private> hcS: vec2<f32>;
var<private> hcAt: vec2<f32>;
var<private> hcHigh: f32;
var<private> hcFlat: f32;
var<private> hcEve: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e426 = (*p);
(*p) = fract((_e426 * vec2<f32>(105.354f, 406.228f)));
let _e429 = (*p);
let _e430 = (*p);
let _e433 = (*p);
(*p) = (_e433 + vec2(dot(_e429, (_e430 + vec2<f32>(47.04f, 47.04f)))));
let _e437 = (*p)[0u];
let _e439 = (*p)[1u];
return fract((_e437 * _e439));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e426 = (*c);
let _e434 = (*c)[2u];
let _e438 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e426.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e438)) * _e434);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e428 = (*c_1);
let _e433 = (*c_1);
let _e439 = (*c_1)[2u];
let _e441 = (*c_1)[1u];
let _e444 = mix(vec4<f32>(_e428.z, _e428.y, -1f, 0.6666667f), vec4<f32>(_e433.y, _e433.z, 0f, -0.33333334f), vec4(step(_e439, _e441)));
q = _e444;
let _e447 = (*c_1)[0u];
let _e452 = (*c_1)[0u];
let _e457 = q[0u];
let _e458 = (*c_1)[0u];
r = mix(vec4<f32>(_e444.x, _e444.y, _e444.w, _e447), vec4<f32>(_e452, _e444.y, _e444.z, _e444.x), vec4(step(_e457, _e458)));
let _e463 = r[0u];
let _e465 = r[3u];
let _e467 = r[1u];
let _e469 = (_e463 - min(_e465, _e467));
let _e471 = r[2u];
let _e472 = r[3u];
let _e473 = r[1u];
let _e480 = r[0u];
let _e483 = r[0u];
return vec3<f32>(abs((_e471 + ((_e472 - _e473) / ((6f * _e469) + 0.000001f)))), (_e469 / (_e480 + 0.000001f)), _e483);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6234_: bool;
let _e430 = given.uCalm;
let _e431 = (_e430 <= 0f);
phi_6234_ = _e431;
if _e431 {
let _e433 = given.uPull;
phi_6234_ = (_e433 <= 0f);
}
let _e436 = phi_6234_;
if _e436 {
let _e437 = (*c_2);
return _e437;
}
let _e438 = (*c_2);
param = _e438;
let _e439 = gradeToHsv_f((&param));
h = _e439;
let _e441 = given.uArcMid;
let _e443 = given.uArcWide;
let _e445 = h[0u];
let _e453 = h[1u];
let _e456 = h[2u];
param_1 = vec3<f32>(fract((_e441 + (_e443 * sin((6.2831855f * (_e445 - 0.32f)))))), (_e453 * 0.9f), _e456);
let _e458 = gradeToRgb_f((&param_1));
let _e459 = (*c_2);
let _e461 = given.uPull;
(*c_2) = mix(_e459, _e458, vec3(_e461));
let _e464 = (*c_2);
let _e466 = (*c_2);
(*c_2) = mix(_e466, vec3(dot(_e464, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e430));
let _e470 = min(_e430, 0.5f);
let _e471 = (*c_2);
return ((_e471 * (1f - (0.2f * _e470))) + vec3((0.024f * _e470)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e427 = (*turn);
let _e428 = (_e427 * 6.2831855f);
let _e429 = cos(_e428);
let _e430 = (*c_3);
let _e432 = (*c_3);
let _e437 = (*c_3);
return (((_e430 * _e429) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e432) * sin(_e428))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e437)) * (1f - _e429)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e426 = (*c_4);
return dot(_e426, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7118_: f32;
var phi_7119_: vec3<f32>;
var phi_7120_: f32;
let _e430 = (*c_5);
let _e434 = given.uTouch[0u];
(*c_5) = (min(_e430, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e434)));
let _e438 = (*c_5);
let _e441 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e438, vec3((1f + (select(1.1f, 0.7f, (_e441 < 0f)) * _e441)))), vec3<f32>(0f, 0f, 0f));
let _e449 = (*c_5);
param_2 = _e449;
let _e450 = worldLight_f((&param_2));
let _e453 = given.uTouch[3u];
phi_7118_ = _e450;
if (_e453 > 0f) {
let _e455 = (*c_5);
(*c_5) = max((_e455 + vec3((_e453 * (1f - (2f * min(_e450, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e463 = (*c_5);
param_3 = _e463;
let _e464 = worldLight_f((&param_3));
phi_7118_ = _e464;
}
let _e466 = phi_7118_;
let _e468 = given.uToned;
if (_e468 > 0f) {
let _e470 = clamp(_e466, 0f, 1f);
if (_e470 < 0.5f) {
let _e474 = given.uTones[0i];
let _e477 = given.uTones[1i];
phi_7119_ = mix(_e474, _e477, vec3(smoothstep(0f, 0.5f, _e470)));
} else {
let _e483 = given.uTones[1i];
let _e486 = given.uTones[2i];
phi_7119_ = mix(_e483, _e486, vec3(smoothstep(0.5f, 1f, _e470)));
}
let _e491 = phi_7119_;
let _e492 = (*c_5);
(*c_5) = mix(_e492, _e491, vec3(_e468));
}
let _e495 = (*c_5);
param_4 = _e495;
let _e496 = worldLight_f((&param_4));
let _e498 = (*c_5);
let _e501 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e496), _e498, vec3((1f + (select(1.2f, 1f, (_e501 < 0f)) * _e501)))), vec3<f32>(0f, 0f, 0f));
let _e511 = given.uMist[3u];
if (_e511 > 0f) {
let _e514 = (*p_1)[1u];
let _e516 = clamp((0.5f + _e514), 0f, 1f);
let _e518 = given.uMistFrom;
if (_e518 < 0f) {
phi_7120_ = mix(1f, (1f - _e516), -(_e518));
} else {
phi_7120_ = mix(1f, _e516, _e518);
}
let _e525 = phi_7120_;
let _e526 = (*c_5);
let _e528 = given.uMist;
(*c_5) = mix(_e526, _e528.xyz, vec3(clamp((_e511 * mix(1f, (1.4f * _e525), abs(_e518))), 0f, 1f)));
}
let _e537 = (*c_5);
let _e539 = given.uEdge;
let _e540 = (*p_1);
return (_e537 * (1f - (_e539 * smoothstep(0.3f, 1.05f, length((_e540 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e426 = (*light);
(*light) = max(_e426, vec3<f32>(0f, 0f, 0f));
let _e428 = (*light);
let _e429 = (*light);
let _e433 = (*light);
(*light) = ((_e428 * (vec3<f32>(1f, 1f, 1f) + (_e429 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e433));
let _e436 = (*light);
return pow(_e436, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e431 = (*p_2);
let _e432 = floor(_e431);
let _e433 = (*p_2);
let _e434 = fract(_e433);
f = ((_e434 * _e434) * (vec2<f32>(3f, 3f) - (_e434 * 2f)));
param_5 = _e432;
let _e439 = hash21_f((&param_5));
param_6 = (_e432 + vec2<f32>(1f, 0f));
let _e441 = hash21_f((&param_6));
let _e443 = f[0u];
param_7 = (_e432 + vec2<f32>(0f, 1f));
let _e446 = hash21_f((&param_7));
param_8 = (_e432 + vec2<f32>(1f, 1f));
let _e448 = hash21_f((&param_8));
let _e449 = f[0u];
let _e452 = f[1u];
return mix(mix(_e439, _e441, _e443), mix(_e446, _e448, _e449), _e452);
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e426 = (*a);
let _e427 = cos(_e426);
let _e428 = (*a);
let _e429 = sin(_e428);
return mat2x2<f32>(vec2<f32>(_e427, -(_e429)), vec2<f32>(_e429, _e427));
}
fn hcDown_f(a_1: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e428 = (*a_1);
let _e429 = (*b);
let _e430 = (*x);
return (1f - smoothstep(_e428, _e429, _e430));
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e426 = (*k);
(*k) = clamp(_e426, 0f, 4f);
let _e428 = (*k);
let _e430 = i32(floor(_e428));
let _e433 = given.uKind[_e430];
let _e438 = given.uKind[min((_e430 + 1i), 4i)];
let _e439 = (*k);
return mix(_e433, _e438, vec3(fract(_e439)));
}
fn hcTint_f(kind: ptr<function, f32>) -> vec3<f32> {
var c_6: vec3<f32>;
var param_9: f32;
let _e428 = (*kind);
param_9 = _e428;
let _e429 = kindColour_f((&param_9));
c_6 = _e429;
let _e431 = c_6[0u];
let _e433 = c_6[1u];
let _e436 = c_6[2u];
return (_e429 / vec3(max(max(_e431, _e433), max(_e436, 0.01f))));
}
fn hcChart_f(q_1: ptr<function, vec2<f32>>, w: ptr<function, f32>) -> vec3<f32> {
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var g: vec2<f32>;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
let _e445 = (*q_1);
param_10 = ((_e445 * 0.5f) + vec2<f32>(3.3f, 3.3f));
let _e448 = noise_f((&param_10));
let _e450 = (*q_1);
param_11 = ((_e450 * 1.25f) + vec2<f32>(9f, 9f));
let _e453 = noise_f((&param_11));
let _e456 = (*q_1);
param_12 = (_e456 * 3.4f);
let _e458 = noise_f((&param_12));
let _e460 = (((0.62f * _e448) + (0.26f * _e453)) + (0.12f * _e458));
let _e461 = (*w);
let _e463 = (_e460 - 0.5f);
param_13 = 0f;
let _e465 = hcTint_f((&param_13));
param_14 = 3f;
let _e473 = hcTint_f((&param_14));
let _e477 = (*w);
param_15 = 0f;
param_16 = (0.08f + (9f * _e477));
param_17 = (abs((fract((_e460 * 22f)) - 0.5f)) * 2f);
let _e485 = hcDown_f((&param_15), (&param_16), (&param_17));
let _e487 = (*w);
param_18 = 0f;
param_19 = (0.006f + (0.35f * _e487));
param_20 = abs(_e463);
let _e491 = hcDown_f((&param_18), (&param_19), (&param_20));
let _e492 = (*q_1);
g = (abs((fract((_e492 * 0.7f)) - vec2<f32>(0.5f, 0.5f))) * vec2<f32>(1.4285715f, 1.4285715f));
let _e498 = (*w);
let _e501 = g[0u];
let _e503 = g[1u];
param_21 = 0f;
param_22 = (0.012f + _e498);
param_23 = min(_e501, _e503);
let _e505 = hcDown_f((&param_21), (&param_22), (&param_23));
param_24 = 0.015f;
param_25 = 0.06f;
let _e508 = (*w);
param_26 = _e508;
let _e509 = hcDown_f((&param_24), (&param_25), (&param_26));
return (mix((mix(vec3<f32>(0.72f, 0.84f, 0.86f), _e465, vec3<f32>(0.35f, 0.35f, 0.35f)) * (1f - (0.25f * clamp(((0.5f - _e460) * 4f), 0f, 1f)))), mix(vec3<f32>(1f, 0.86f, 0.62f), _e473, vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(smoothstep(0f, (0.012f + _e461), _e463))) * (1f - (0.75f * max((max((_e485 * 0.4f), (_e505 * 0.3f)) * _e509), _e491))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_349_: bool;
var phi_356_: bool;
var phi_363_: bool;
let _e427 = (*uv)[0u];
let _e428 = (_e427 < 0f);
phi_349_ = _e428;
if !(_e428) {
let _e430 = (*uv)[0u];
phi_349_ = (_e430 > 1f);
}
let _e433 = phi_349_;
phi_356_ = _e433;
if !(_e433) {
let _e436 = (*uv)[1u];
phi_356_ = (_e436 < 0f);
}
let _e439 = phi_356_;
phi_363_ = _e439;
if !(_e439) {
let _e442 = (*uv)[1u];
phi_363_ = (_e442 > 1f);
}
let _e445 = phi_363_;
if _e445 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e446 = (*uv);
let _e447 = textureSample(uMapT, uMapS, _e446);
return _e447;
}
fn hcPiece_f(uv_1: ptr<function, vec2<f32>>) -> vec4<f32> {
var m: vec4<f32>;
var param_27: vec2<f32>;
let _e428 = (*uv_1);
param_27 = clamp(_e428, vec2<f32>(0.004f, 0.004f), vec2<f32>(0.996f, 0.996f));
let _e430 = piece_f((&param_27));
m = _e430;
let _e432 = m[0u];
let _e434 = m[1u];
let _e437 = m[2u];
let _e442 = (_e430.xyz / vec3(max(max(_e432, _e434), max(_e437, 0.001f))));
let _e444 = m[3u];
return vec4<f32>(_e442.x, _e442.y, _e442.z, clamp((1.25f * _e444), 0f, 1f));
}
fn hcBell_f(x_1: ptr<function, f32>) -> f32 {
let _e426 = (*x_1);
let _e428 = (*x_1);
return exp((-(_e426) * _e428));
}
fn hcLoud_f(kind_1: ptr<function, f32>) -> f32 {
var phi_6407_: f32;
var phi_6408_: f32;
var phi_6409_: f32;
let _e426 = (*kind_1);
if (_e426 < 0.5f) {
let _e429 = given.uDrone;
phi_6409_ = _e429;
} else {
let _e430 = (*kind_1);
if (_e430 < 1.5f) {
let _e433 = given.uPad;
phi_6408_ = _e433;
} else {
let _e434 = (*kind_1);
if (_e434 < 2.5f) {
let _e437 = given.uTexture;
phi_6407_ = _e437;
} else {
let _e439 = given.uPhrase;
phi_6407_ = _e439;
}
let _e441 = phi_6407_;
phi_6408_ = _e441;
}
let _e443 = phi_6408_;
phi_6409_ = _e443;
}
let _e445 = phi_6409_;
return _e445;
}
fn hcSeg_f(p_3: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> f32 {
let _e427 = (*p_3);
let _e428 = (*b_1);
let _e429 = (*p_3);
let _e430 = (*b_1);
let _e432 = (*b_1);
let _e433 = (*b_1);
return length((_e427 - (_e428 * clamp((dot(_e429, _e430) / max(dot(_e432, _e433), 0.00001f)), 0f, 1f))));
}
fn hcSome_f(s: ptr<function, f32>) -> f32 {
var phi_6410_: f32;
let _e428 = given.uOwn[7i];
let _e430 = max(-(_e428), 0f);
if (_e430 > 0f) {
let _e435 = (*s);
let _e441 = (*s);
phi_6410_ = (max(((1.5f * smoothstep((0.6f * _e430), ((0.66f * _e430) + 0.001f), _e435)) - 0.5f), 0f) * (1f - ((0.45f * _e430) * fract((_e441 * 7.7f)))));
} else {
phi_6410_ = 1f;
}
let _e448 = phi_6410_;
return _e448;
}
fn hcKick_f(d: ptr<function, f32>) -> f32 {
let _e427 = given.uHits;
let _e430 = (*d);
let _e433 = max((((1f - _e427) * 1.5f) - (_e430 * 0.13f)), 0f);
return ((_e427 * exp((-2.2f * _e433))) * sin((_e433 * 13f)));
}
fn hcIn_f(d_1: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e427 = (*e);
let _e429 = (*e);
let _e430 = (*d_1);
return (1f - smoothstep(-(_e427), _e429, _e430));
}
fn hcCloth_f(q_2: ptr<function, vec2<f32>>, w_1: ptr<function, f32>) -> vec3<f32> {
var param_28: f32;
var param_29: f32;
var param_30: f32;
let _e431 = (*q_2)[0u];
let _e434 = (*q_2)[1u];
let _e446 = hcIron;
let _e450 = hcPale;
let _e454 = (*q_2)[0u];
let _e458 = (*q_2)[1u];
param_28 = 0.004f;
param_29 = 0.02f;
let _e462 = (*w_1);
param_30 = _e462;
let _e463 = hcDown_f((&param_28), (&param_29), (&param_30));
return (mix(mix(mix(vec3<f32>(0.19f, 0.26f, 0.31f), vec3<f32>(0.28f, 0.35f, 0.39f), vec3((0.5f + (0.35f * sin((((_e431 * 0.9f) + (0.7f * sin(((_e434 * 0.31f) + 1f)))) + 2f)))))), vec3<f32>(0.05f, 0.05f, 0.055f), vec3((_e446 * 0.8f))), vec3<f32>(0.36f, 0.22f, 0.18f), vec3((_e450 * 0.85f))) * (1f + (((0.1f * sin((_e454 * 70f))) * sin((_e458 * 70f))) * _e463)));
}
fn hcSun_f(q_3: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> f32 {
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var phi_6412_: f32;
param_31 = 0.62f;
let _e435 = rot_f((&param_31));
let _e436 = (*q_3);
let _e438 = given.uTime;
(*q_3) = (_e435 * (_e436 - vec2<f32>((0.3f + (0.5f * sin((_e438 * 0.017f)))), 5.2f)));
let _e447 = (*q_3)[0u];
param_32 = (abs((abs(_e447) - 1.45f)) - 1.3f);
let _e452 = (*soft);
param_33 = _e452;
let _e453 = hcIn_f((&param_32), (&param_33));
let _e455 = (*q_3)[1u];
param_34 = (abs((_e455 + 0.4f)) - 5.6f);
let _e459 = (*soft);
param_35 = _e459;
let _e460 = hcIn_f((&param_34), (&param_35));
let _e462 = (*q_3)[1u];
let _e463 = (_e462 + 2f);
let _e471 = (*soft);
param_36 = (abs(((_e463 - (floor((_e463 / 3.6f)) * 3.6f)) - 1.8f)) - 1.68f);
param_37 = (_e471 * 0.6f);
let _e473 = hcIn_f((&param_36), (&param_37));
let _e474 = ((_e453 * _e460) * _e473);
let _e477 = given.uOwn[6i];
let _e479 = max(-(_e477), 0f);
phi_6412_ = _e474;
if (_e479 > 0f) {
let _e481 = (*q_3);
param_38 = ((_e481 * 0.45f) + vec2((_e438 * 0.012f)));
let _e486 = noise_f((&param_38));
phi_6412_ = mix(_e474, (0.55f + (0.45f * smoothstep(0.35f, 0.6f, _e486))), _e479);
}
let _e492 = phi_6412_;
let _e493 = (*q_3);
let _e494 = (*q_3);
let _e495 = dot(_e493, _e494);
let _e499 = hcNight;
return mix(_e492, exp((_e495 * -0.045f)), _e499);
}
fn hcKind3_f(plain: ptr<function, vec3<f32>>, iron: ptr<function, vec3<f32>>, pale: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e428 = (*plain);
let _e429 = (*iron);
let _e430 = hcIron;
let _e433 = (*pale);
let _e434 = hcPale;
return mix(mix(_e428, _e429, vec3(_e430)), _e433, vec3(_e434));
}
fn hcDune_f(q_4: ptr<function, vec2<f32>>, w_2: ptr<function, f32>) -> vec3<f32> {
var param_39: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec3<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: vec2<f32>;
var param_48: f32;
var param_49: f32;
var param_50: f32;
param_39 = vec3<f32>(0.8f, 0.6f, 0.38f);
param_40 = vec3<f32>(0.2f, 0.19f, 0.19f);
param_41 = vec3<f32>(0.87f, 0.89f, 0.93f);
let _e439 = hcKind3_f((&param_39), (&param_40), (&param_41));
let _e440 = (*q_4);
param_42 = (_e440 * 0.5f);
let _e442 = noise_f((&param_42));
let _e444 = (*q_4)[1u];
let _e447 = (*q_4)[0u];
let _e452 = (*q_4);
param_43 = (_e452 * 1.7f);
let _e454 = noise_f((&param_43));
let _e456 = ((((_e444 * 8f) + (_e447 * 2.5f)) + (9f * _e442)) + (2f * _e454));
let _e464 = hcPale;
param_44 = 0.02f;
param_45 = 0.09f;
let _e468 = (*w_2);
param_46 = _e468;
let _e469 = hcDown_f((&param_44), (&param_45), (&param_46));
let _e472 = (*q_4);
param_47 = (floor((_e472 * 60f)) + vec2<f32>(30f, 30f));
let _e476 = hash21_f((&param_47));
param_48 = 0.006f;
param_49 = 0.02f;
let _e478 = (*w_2);
param_50 = _e478;
let _e479 = hcDown_f((&param_48), (&param_49), (&param_50));
return (_e439 * (((0.86f + (0.16f * _e442)) + (((0.13f - (0.06f * _e464)) * (cos(_e456) + (0.4f * cos((2f * _e456))))) * _e469)) + ((0.06f * _e476) * _e479)));
}
fn hcEdge_f(n: ptr<function, vec2<f32>>, w_3: ptr<function, f32>) -> f32 {
let _e427 = (*n);
let _e428 = hcU;
let _e430 = hcK;
let _e431 = (dot(_e427, _e428) * _e430);
let _e433 = (*n)[0u];
let _e435 = hcU[1u];
let _e438 = (*n)[1u];
let _e440 = hcU[0u];
let _e442 = ((_e433 * _e435) - (_e438 * _e440));
let _e443 = (*w_3);
return ((_e443 * sqrt(((_e431 * _e431) + (_e442 * _e442)))) + 0.0001f);
}
fn hcEye_f(aim: ptr<function, vec3<f32>>, far: ptr<function, f32>, pitch: ptr<function, f32>, yaw: ptr<function, f32>, f_1: ptr<function, f32>, p_4: ptr<function, vec2<f32>>) {
let _e431 = (*pitch);
let _e432 = cos(_e431);
let _e433 = (*pitch);
let _e434 = sin(_e433);
let _e435 = (*yaw);
let _e436 = cos(_e435);
let _e437 = (*yaw);
let _e438 = sin(_e437);
let _e442 = vec3<f32>((_e438 * _e432), -(_e434), (_e436 * _e432));
let _e448 = (*aim);
let _e449 = (*far);
hcRo = (_e448 - (_e442 * _e449));
let _e452 = (*f_1);
let _e455 = (*p_4)[0u];
let _e459 = (*p_4)[1u];
hcRd = normalize((((_e442 * _e452) + (vec3<f32>(_e436, 0f, -(_e438)) * _e455)) + (vec3<f32>((_e438 * _e434), _e432, (_e436 * _e434)) * _e459)));
let _e465 = given.uRes[1u];
let _e466 = (*f_1);
hcPx = (1f / (_e465 * _e466));
let _e469 = hcRd;
let _e471 = hcRd;
hcU = (_e469.xz / vec2(max(length(_e471.xz), 0.0001f)));
let _e478 = hcRd[1u];
hcK = (1f / max(-(_e478), 0.03f));
return;
}
fn hcBasin_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec2<f32>;
var q_5: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec2<f32>;
var param_63: f32;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: vec2<f32>;
var param_67: f32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: f32;
var tilt: vec2<f32>;
var fl: vec2<f32>;
var cw: vec2<f32>;
var param_74: vec2<f32>;
var param_75: f32;
var side: vec2<f32>;
var hd: vec2<f32>;
var ct: vec2<f32>;
var nd: vec4<f32>;
var ck: vec4<f32>;
var param_76: f32;
var bands: vec2<f32>;
var fr: vec2<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var mr: vec2<f32>;
var param_87: f32;
var param_88: f32;
var was: vec4<f32>;
var param_89: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var sk: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var nw: vec2<f32>;
var param_106: f32;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: vec2<f32>;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var phi_6544_: vec3<f32>;
var phi_6540_: vec3<f32>;
var phi_6545_: vec3<f32>;
var phi_6605_: vec3<f32>;
var phi_6595_: vec3<f32>;
var phi_6629_: vec3<f32>;
var phi_6613_: f32;
var phi_6584_: f32;
var phi_6576_: vec3<f32>;
var phi_6572_: f32;
var phi_6565_: vec3<f32>;
var phi_6562_: f32;
var phi_6558_: f32;
var phi_6555_: f32;
var phi_6548_: i32;
var phi_6635_: f32;
var phi_6636_: f32;
var phi_6637_: f32;
var phi_6641_: f32;
var phi_6643_: f32;
var phi_6644_: f32;
var phi_6645_: f32;
var phi_6646_: f32;
var phi_6647_: f32;
var phi_6654_: f32;
var phi_6655_: f32;
var phi_6658_: f32;
var phi_6659_: f32;
var phi_6660_: f32;
var phi_6672_: f32;
var phi_4339_: bool;
var phi_6916_: f32;
var phi_6893_: vec3<f32>;
var phi_6871_: f32;
var phi_6847_: f32;
var phi_6820_: f32;
var phi_6793_: vec3<f32>;
var phi_6767_: vec3<f32>;
var phi_6740_: f32;
var phi_6714_: f32;
var phi_6674_: i32;
var phi_4366_: bool;
var phi_6676_: f32;
var phi_6683_: f32;
var phi_6685_: f32;
var phi_4458_: bool;
var phi_7102_: vec3<f32>;
var phi_4675_: bool;
var phi_6708_: f32;
var phi_6707_: f32;
var phi_7074_: f32;
var phi_7086_: vec3<f32>;
var phi_7082_: vec3<f32>;
var phi_7092_: f32;
var phi_7109_: f32;
var phi_7101_: vec3<f32>;
var phi_7093_: f32;
var phi_7090_: f32;
var phi_7087_: f32;
var phi_7083_: vec3<f32>;
var phi_7079_: vec3<f32>;
var phi_7075_: f32;
var phi_7070_: f32;
var phi_7044_: vec3<f32>;
var phi_7043_: f32;
var phi_6980_: f32;
var phi_6979_: vec3<f32>;
var phi_6978_: f32;
var phi_6977_: vec3<f32>;
var phi_6976_: f32;
var phi_6975_: f32;
var phi_6974_: f32;
var phi_6552_: vec3<f32>;
var phi_6559_: vec3<f32>;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var local_4: vec3<f32>;
var phi_6568_: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
var phi_6581_: vec3<f32>;
var phi_6579_: vec3<f32>;
var local_7: f32;
var phi_6588_: vec3<f32>;
var local_8: f32;
var phi_6600_: vec3<f32>;
var local_9: f32;
var phi_6618_: vec3<f32>;
var phi_6621_: vec3<f32>;
var local_10: f32;
var local_11: vec3<f32>;
var local_12: f32;
var phi_6634_: vec3<f32>;
var local_13: vec3<f32>;
var local_14: f32;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: vec3<f32>;
var local_19: f32;
var local_20: f32;
var local_21: f32;
let _e526 = given.uOwn[1i];
let _e528 = max(-(_e526), 0f);
let _e529 = max(_e526, 0f);
let _e530 = hcFlat;
let _e534 = given.uTime;
let _e539 = hcHigh;
let _e542 = hcFlat;
let _e546 = given.uSpace;
param_51 = vec3<f32>(-0.35f, 0f, 0.12f);
param_52 = (5.5f - (0.5f * _e530));
param_53 = (((0.82f + (0.01f * sin((_e534 * 0.04f)))) + (0.34f * _e539)) - (0.3f * _e542));
param_54 = -0.2f;
param_55 = (1.25f - (0.08f * _e546));
let _e549 = (*p_5);
param_56 = _e549;
hcEye_f((&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
let _e550 = hcEve;
hcS = mix(vec2<f32>(0.85f, -0.42f), vec2<f32>(1.7f, -0.6f), vec2(_e550));
let _e553 = hcK;
let _e554 = hcK;
let _e559 = max(sqrt(max(((_e553 * _e554) - 1f), 0f)), 0.05f);
let _e561 = hcRo[1u];
let _e564 = hcRd[1u];
let _e566 = (-(_e561) / min(_e564, -0.05f));
let _e567 = hcPx;
let _e568 = (_e567 * _e566);
let _e569 = hcRo;
let _e571 = hcRd;
let _e574 = (_e569.xz + (_e571.xz * _e566));
q_5 = _e574;
let _e575 = hcU;
let _e578 = (_e574 - ((_e575 * 0.24f) * _e559));
let _e579 = length(_e574);
let _e580 = length(_e578);
let _e581 = max(_e579, 0.001f);
let _e584 = (_e578 / vec2(max(_e580, 0.001f)));
param_57 = _e584;
param_58 = _e568;
let _e585 = hcEdge_f((&param_57), (&param_58));
let _e588 = ((_e580 - 3.1699998f) * 13f);
let _e589 = (_e584 * _e588);
let _e596 = clamp(dot(normalize(vec3<f32>(_e589.x, _e589.y, 0.7f)).xzy, vec3<f32>(-0.75f, 0.6f, 0.28f)), 0f, 1f);
param_59 = vec3<f32>(0.84f, 0.85f, 0.82f);
param_60 = vec3<f32>(0.07f, 0.08f, 0.095f);
param_61 = vec3<f32>(0.5f, 0.68f, 0.6f);
let _e597 = hcKind3_f((&param_59), (&param_60), (&param_61));
let _e600 = given.uOwn[6i];
let _e602 = max(-(_e600), 0f);
let _e603 = (_e602 > 0f);
phi_6544_ = vec3<f32>(0f, 0f, 0f);
if _e603 {
param_62 = ((_e574 * 1.3f) + vec2<f32>(5f, 5f));
param_63 = _e568;
let _e606 = hcDune_f((&param_62), (&param_63));
let _e607 = hcSky;
let _e608 = hcKey;
param_64 = (_e574 + vec2<f32>(0f, 5f));
param_65 = 0.3f;
let _e610 = hcSun_f((&param_64), (&param_65));
phi_6544_ = (_e606 * (_e607 + (_e608 * (0.3f + (0.6f * _e610)))));
}
let _e617 = phi_6544_;
phi_6540_ = vec3<f32>(0f, 0f, 0f);
if (_e580 > (3.24f - _e585)) {
param_66 = ((_e574 * 1.2f) + vec2<f32>(3f, 3f));
param_67 = _e568;
let _e622 = hcCloth_f((&param_66), (&param_67));
let _e623 = hcSky;
let _e624 = hcKey;
param_68 = (_e574 + vec2<f32>(0f, 5f));
param_69 = 0.3f;
let _e626 = hcSun_f((&param_68), (&param_69));
let _e630 = hcS;
param_70 = (length((_e574 - (_e630 * 0.5f))) - 3.1f);
param_71 = 0.25f;
let _e635 = hcIn_f((&param_70), (&param_71));
phi_6540_ = (_e622 * (_e623 + ((_e624 * (0.35f + (0.65f * _e626))) * (1f - (0.9f * _e635)))));
}
let _e642 = phi_6540_;
phi_6545_ = vec3<f32>(0f, 0f, 0f);
if (_e580 > (3.1f - _e585)) {
let _e645 = hcPale;
param_72 = (abs((_e588 - 0.45f)) - 0.62f);
param_73 = (_e585 * 13f);
let _e652 = hcIn_f((&param_72), (&param_73));
let _e656 = hcSky;
let _e657 = hcKey;
let _e663 = hcKey;
phi_6545_ = ((mix(_e597, mix(vec3<f32>(0.03f, 0.06f, 0.16f), vec3<f32>(0.5f, 0.08f, 0.04f), vec3(_e645)), vec3((0.92f * _e652))) * (_e656 + (_e657 * (0.1f + (0.9f * _e596))))) + ((_e663 * 0.8f) * pow(_e596, 40f)));
}
let _e669 = phi_6545_;
phi_6605_ = _e669;
phi_6595_ = _e642;
if _e603 {
let _e670 = vec3(_e602);
phi_6605_ = mix(_e669, (_e617 * (0.75f + (0.35f * _e596))), _e670);
phi_6595_ = mix(_e642, _e617, _e670);
}
let _e677 = phi_6605_;
let _e679 = phi_6595_;
let _e680 = (_e579 < 3.1f);
let _e682 = given.uHits;
let _e685 = (_e581 - ((1f - _e682) * 3.4f));
let _e687 = given.uCue;
let _e688 = (1f - _e687);
let _e690 = (_e581 - (_e688 * 3.8f));
let _e692 = q_5[0u];
let _e695 = q_5[1u];
let _e701 = q_5[1u];
let _e703 = q_5[0u];
let _e712 = given.uLow;
let _e715 = q_5[0u];
let _e719 = q_5[1u];
let _e723 = q_5[1u];
let _e725 = (_e534 * 0.9f);
let _e732 = given.uTexture;
let _e735 = given.uHigh;
let _e739 = given.uMic;
let _e742 = q_5[0u];
let _e744 = q_5[1u];
let _e752 = q_5[1u];
let _e761 = (_e574 / vec2(_e581));
let _e782 = ((((vec2<f32>(sin((((_e692 * 2.1f) + (_e695 * 3.3f)) + (_e534 * 0.5f))), sin((((_e701 * 2.7f) - (_e703 * 1.9f)) - (_e534 * 0.43f)))) * 0.012f) + (vec2<f32>(sin((((_e715 * 7f) - (_e534 * 1.1f)) + (2f * _e719))), cos(((_e723 * 8f) + _e725))) * (0.004f + (0.012f * _e712)))) + (vec2<f32>(sin((((_e742 * 23f) + (5f * sin((_e744 * 4f)))) - (_e534 * 1.7f))), sin(((_e752 * 25f) + (_e534 * 1.5f)))) * (((0.007f * _e732) + (0.004f * _e735)) + (0.01f * _e739)))) + (_e761 * ((((0.22f * _e682) * exp(((-(_e685) * _e685) * 30f))) * sin((_e685 * 16f))) + (((0.2f * _e687) * exp(((-(_e690) * _e690) * 7f))) * sin((_e690 * 7f))))));
tilt = _e782;
let _e783 = hcU;
let _e792 = ((_e574 + (((_e783 * 0.5f) * _e559) / vec2((1f + (0.45f * _e559))))) + (_e782 * 1.3f));
fl = _e792;
cw = ((_e792 * 1.7f) + (_e782 * 9f));
param_74 = ((_e792 * 1.15f) + vec2<f32>(0.1f, 5.4f));
param_75 = 0.28f;
let _e798 = hcSun_f((&param_74), (&param_75));
let _e800 = (0.22f + (0.78f * _e798));
let _e801 = hcS;
let _e804 = length((_e792 - (_e801 * 0.62f)));
let _e811 = (0.5f - (0.5f * cos((_e534 * 0.07f))));
let _e813 = given.uPad;
let _e817 = given.uDrone;
let _e823 = hcStar;
let _e838 = given.uOwn[5i];
let _e840 = max(-(_e838), 0f);
let _e845 = given.uTone;
let _e850 = max(_e838, 0f);
let _e853 = ((0.62f + (0.15f * _e845)) * ((1f - (0.55f * _e840)) + (0.25f * _e850)));
let _e854 = (_e568 * 0.8f);
let _e856 = ((0.2f + _e853) * _e559);
let _e858 = hcU[1u];
let _e860 = hcU[0u];
let _e862 = vec2<f32>(_e858, -(_e860));
side = _e862;
let _e870 = hcS;
let _e871 = (_e870 * 0.28f);
hd = vec2<f32>(9f, 9f);
ct = vec2<f32>(9f, 9f);
nd = vec4<f32>(9f, 9f, 9f, 9f);
ck = vec4<f32>(0.1f, 0.1f, 0.1f, 0.1f);
let _e873 = side[1u];
let _e875 = side[0u];
let _e878 = given.uLoop;
phi_6629_ = vec3<f32>(0f, 0f, 0f);
phi_6613_ = 9f;
phi_6584_ = 9f;
phi_6576_ = vec3<f32>(0f, 0f, 0f);
phi_6572_ = 9f;
phi_6565_ = vec3<f32>(0f, 0f, 0f);
phi_6562_ = 9f;
phi_6558_ = 0f;
phi_6555_ = 0f;
phi_6548_ = 0i;
loop {
let _e887 = phi_6629_;
let _e889 = phi_6613_;
let _e891 = phi_6584_;
let _e893 = phi_6576_;
let _e895 = phi_6572_;
let _e897 = phi_6565_;
let _e899 = phi_6562_;
let _e901 = phi_6558_;
let _e903 = phi_6555_;
let _e905 = phi_6548_;
local = _e903;
local_1 = _e901;
local_2 = _e903;
local_3 = _e899;
local_4 = _e897;
local_5 = _e895;
local_6 = _e893;
local_7 = _e891;
local_8 = _e891;
local_9 = _e889;
local_10 = _e889;
local_11 = _e887;
local_12 = _e889;
if (_e905 < 5i) {
let _e907 = (_e905 == 0i);
if _e907 {
phi_6637_ = 5f;
} else {
if (_e905 == 1i) {
phi_6636_ = 10f;
} else {
if (_e905 == 2i) {
phi_6635_ = 15f;
} else {
phi_6635_ = select(16f, 1f, (_e905 == 3i));
}
let _e913 = phi_6635_;
phi_6636_ = _e913;
}
let _e915 = phi_6636_;
phi_6637_ = _e915;
}
let _e917 = phi_6637_;
let _e918 = (_e905 == 2i);
if _e918 {
phi_6641_ = (1f - _e528);
} else {
phi_6641_ = select(1f, _e529, (_e905 == 4i));
}
let _e923 = phi_6641_;
if (_e923 < 0.01f) {
phi_7044_ = _e887;
phi_7043_ = _e889;
phi_6980_ = _e891;
phi_6979_ = _e893;
phi_6978_ = _e895;
phi_6977_ = _e897;
phi_6976_ = _e899;
phi_6975_ = _e901;
phi_6974_ = _e903;
continue;
}
if _e907 {
phi_6646_ = (0.62f + (0.06f * _e811));
} else {
if (_e905 == 1i) {
phi_6645_ = 1.37f;
} else {
if _e918 {
phi_6644_ = 2.1f;
} else {
if (_e905 == 3i) {
phi_6643_ = mix(1.37f, 0.68f, _e811);
} else {
phi_6643_ = 2.74f;
}
let _e931 = phi_6643_;
phi_6644_ = _e931;
}
let _e933 = phi_6644_;
phi_6645_ = _e933;
}
let _e935 = phi_6645_;
phi_6646_ = _e935;
}
let _e937 = phi_6646_;
if (_e682 > 0f) {
param_76 = (_e937 * 1.3f);
let _e940 = hcKick_f((&param_76));
phi_6647_ = (0.1f * _e940);
} else {
phi_6647_ = 0f;
}
let _e943 = phi_6647_;
let _e945 = (_e937 * (((((((1f + (0.16f * _e813)) - (0.12f * _e817)) + ((0.7f * _e687) * _e688)) - (0.28f * _e823)) - (0.06f * _e529)) + (0.03f * sin((_e534 * 0.12f)))) + _e943));
if _e907 {
phi_6655_ = mix(5f, 6f, _e811);
} else {
if (_e905 == 1i) {
phi_6654_ = mix(11f, 10f, _e811);
} else {
phi_6654_ = _e917;
}
let _e950 = phi_6654_;
phi_6655_ = _e950;
}
let _e952 = phi_6655_;
let _e953 = (6.2831855f / _e952);
let _e955 = ((((0.17f + (0.07f * _e528)) - (0.03f * _e529)) * (1f + (0.2f * _e840))) * sqrt(_e923));
let _e956 = f32(_e905);
let _e959 = given.uBands[_e905];
let _e964 = given.uBands[((_e905 * 3i) + 3i)];
bands = vec2<f32>(_e959, _e964);
let _e967 = (_e905 == 3i);
if _e967 {
phi_6660_ = 0.4f;
} else {
if _e918 {
phi_6659_ = 0.2f;
} else {
if (_e905 == 4i) {
phi_6658_ = 0.1f;
} else {
phi_6658_ = (0.4f + _e953);
}
let _e976 = phi_6658_;
phi_6659_ = _e976;
}
let _e978 = phi_6659_;
phi_6660_ = _e978;
}
let _e980 = phi_6660_;
let _e981 = ((((0.15f * sin((6.2831855f * _e878))) + (0.35f * sin((_e534 * 0.034f)))) + (0.12f * sin(((_e534 * 0.05f) + select(_e956, 1f, _e967))))) + _e980);
let _e982 = hcWave;
if (_e905 == 4i) {
phi_6672_ = 0.1f;
} else {
phi_6672_ = (1.05f - (0.33f * _e945));
}
let _e988 = phi_6672_;
let _e989 = ((vec2<f32>(0.85f, 0.3f) * _e982) * _e988);
let _e991 = ((_e792 - _e871) - _e989);
fr = _e991;
let _e992 = (_e574 - _e989);
let _e993 = dot(_e992, _e862);
let _e994 = hcU;
let _e995 = dot(_e992, _e994);
let _e996 = (_e995 - _e856);
let _e997 = length(_e991);
let _e1015 = (0.3f * _e840);
let _e1019 = given.uOwn[7i];
let _e1020 = max(_e1019, 0f);
let _e1025 = (min((((length(vec2<f32>(_e993, clamp(0f, _e996, _e995))) - 0.3f) - _e1015) - (0.2f * _e1020)), (_e997 - 0.5f)) > _e945);
phi_4339_ = _e1025;
if !(_e1025) {
phi_4339_ = (max((((max(length(_e992), length(vec2<f32>(_e993, _e996))) + 0.3f) + _e1015) + (_e1020 * _e856)), (_e997 + 0.5f)) < _e945);
}
let _e1035 = phi_4339_;
if _e1035 {
phi_7044_ = _e887;
phi_7043_ = _e889;
phi_6980_ = _e891;
phi_6979_ = _e893;
phi_6978_ = _e895;
phi_6977_ = _e897;
phi_6976_ = _e899;
phi_6975_ = _e901;
phi_6974_ = _e903;
continue;
}
phi_6916_ = _e901;
phi_6893_ = _e897;
phi_6871_ = _e903;
phi_6847_ = _e891;
phi_6820_ = _e899;
phi_6793_ = _e893;
phi_6767_ = _e887;
phi_6740_ = _e895;
phi_6714_ = _e889;
phi_6674_ = select(1i, 0i, _e680);
loop {
let _e1038 = phi_6916_;
let _e1040 = phi_6893_;
let _e1042 = phi_6871_;
let _e1044 = phi_6847_;
let _e1046 = phi_6820_;
let _e1048 = phi_6793_;
let _e1050 = phi_6767_;
let _e1052 = phi_6740_;
let _e1054 = phi_6714_;
let _e1056 = phi_6674_;
local_13 = _e1050;
local_14 = _e1054;
local_15 = _e1044;
local_16 = _e1048;
local_17 = _e1052;
local_18 = _e1040;
local_19 = _e1046;
local_20 = _e1038;
local_21 = _e1042;
phi_4366_ = _e680;
if _e680 {
phi_4366_ = (((_e528 + max(-(_e1019), 0f)) + _e1020) > 0f);
}
let _e1063 = phi_4366_;
if (_e1056 < select(5i, 6i, _e1063)) {
let _e1067 = (_e1056 == 5i);
let _e1068 = ((_e1056 == 0i) || _e1067);
if _e1068 {
let _e1070 = fr[1u];
let _e1072 = fr[0u];
phi_6676_ = atan2(_e1070, (_e1072 + 0.00001f));
} else {
phi_6676_ = ((atan2(_e873, _e875) + select(0f, 3.1415927f, (_e993 < 0f))) + (select(-1f, 1f, (_e1056 < 3i)) * (acos(clamp((((abs(_e993) - _e955) - 0.03f) / _e945), 0f, 1f)) - (f32((_e1056 & 1i)) * _e953))));
}
let _e1084 = phi_6676_;
phi_6685_ = _e1084;
if _e1067 {
let _e1087 = ((_e1084 - _e981) + (3.1415927f / _e952));
if (fract(((_e1087 - (floor((_e1087 / 6.2831855f)) * 6.2831855f)) / _e953)) > 0.5f) {
phi_6683_ = _e953;
} else {
phi_6683_ = (-6.2831855f / _e952);
}
let _e1097 = phi_6683_;
phi_6685_ = (_e1084 + _e1097);
}
let _e1100 = phi_6685_;
let _e1103 = ((_e1100 - _e981) + (3.1415927f / _e952));
let _e1109 = floor(((_e1103 - (floor((_e1103 / 6.2831855f)) * 6.2831855f)) / _e953));
let _e1111 = ((_e956 * 5f) + _e1109);
let _e1114 = fract(((_e1111 * 0.618f) + 0.13f));
let _e1115 = (_e1114 - 0.5f);
let _e1116 = (_e1109 >= _e917);
phi_4458_ = _e1116;
if !(_e1116) {
phi_4458_ = (_e967 && (_e1056 > 1i));
}
let _e1121 = phi_4458_;
if _e1121 {
phi_7109_ = _e1038;
phi_7101_ = _e1040;
phi_7093_ = _e1042;
phi_7090_ = _e1044;
phi_7087_ = _e1046;
phi_7083_ = _e1048;
phi_7079_ = _e1050;
phi_7075_ = _e1052;
phi_7070_ = _e1054;
continue;
}
param_77 = _e1114;
let _e1122 = hcSome_f((&param_77));
let _e1123 = (_e923 * _e1122);
let _e1124 = (_e955 * _e1122);
if (_e1123 < 0.02f) {
phi_7109_ = _e1038;
phi_7101_ = _e1040;
phi_7093_ = _e1042;
phi_7090_ = _e1044;
phi_7087_ = _e1046;
phi_7083_ = _e1048;
phi_7079_ = _e1050;
phi_7075_ = _e1052;
phi_7070_ = _e1054;
continue;
}
let _e1127 = (_e981 + (_e1109 * _e953));
let _e1137 = ((_e989 + (vec2<f32>(cos(_e1127), sin(_e1127)) * (_e945 * (1f + (0.025f * _e1115))))) + ((vec2<f32>(sin(_e725), cos((_e534 * 0.77f))) * (0.012f + (0.05f * _e732))) * _e1115));
let _e1139 = ((_e792 - _e1137) - _e871);
let _e1140 = (_e574 - _e1137);
if _e1068 {
let _e1141 = length(_e1139);
param_78 = (_e1141 - (_e1124 * 1.22f));
param_79 = ((0.12f * _e1124) + 0.025f);
let _e1146 = hcIn_f((&param_78), (&param_79));
let _e1147 = hcS;
param_80 = _e1139;
param_81 = ((_e1147 * 0.5f) * _e853);
let _e1150 = hcSeg_f((&param_80), (&param_81));
param_82 = ((_e1150 - 0.008f) - (0.07f * _e850));
param_83 = (0.022f + (0.03f * _e850));
let _e1156 = hcIn_f((&param_82), (&param_83));
phi_7102_ = _e1040;
if (_e1020 > 0f) {
let _e1165 = (_e1111 - (floor((_e1111 / 4f)) * 4f));
param_84 = _e1165;
let _e1166 = hcTint_f((&param_84));
param_85 = _e1165;
let _e1173 = hcLoud_f((&param_85));
phi_7102_ = (_e1040 + (((_e1166 * exp(((-(_e1141) * _e1141) * 11f))) * _e1123) * (0.35f + (0.8f * _e1173))));
}
let _e1179 = phi_7102_;
param_86 = ((_e1141 - (_e1124 * 1.55f)) * 15f);
let _e1183 = hcBell_f((&param_86));
phi_7109_ = max(_e1038, (_e1183 * _e1123));
phi_7101_ = _e1179;
phi_7093_ = max(_e1042, (_e1123 * max(_e1146, (0.75f * _e1156))));
phi_7090_ = _e1044;
phi_7087_ = _e1046;
phi_7083_ = _e1048;
phi_7079_ = _e1050;
phi_7075_ = _e1052;
phi_7070_ = _e1054;
continue;
}
let _e1186 = dot(_e1140, _e862);
let _e1188 = bands[0u];
let _e1190 = bands[1u];
let _e1194 = given.uEnergy;
let _e1199 = ((0.13f + ((0.1f * mix(_e1188, _e1190, _e1114)) * _e1194)) * (1f - (0.75f * _e840)));
let _e1200 = hcU;
let _e1202 = (dot(_e1140, _e1200) / _e559);
let _e1204 = ((0.5f * _e853) * _e1123);
let _e1205 = (_e1199 + _e1204);
let _e1207 = ((_e1202 - _e1199) / _e853);
let _e1211 = (0.012f * (1f - (0.45f * clamp(_e1207, 0f, 1f))));
phi_6707_ = _e1211;
if (_e850 > 0f) {
let _e1213 = (_e1207 > 0.16f);
phi_4675_ = _e1213;
if _e1213 {
phi_4675_ = ((_e1186 * _e1115) > 0f);
}
let _e1217 = phi_4675_;
phi_6708_ = _e1211;
if _e1217 {
phi_6708_ = (_e1211 + ((((_e850 * _e1124) * 1.15f) * clamp((1.06f - _e1207), 0f, 1f)) * sqrt(max(clamp((1.1f - _e1207), 0f, 1f), 0.0001f))));
}
let _e1230 = phi_6708_;
phi_6707_ = _e1230;
}
let _e1232 = phi_6707_;
let _e1233 = (_e1202 - _e1205);
let _e1236 = hcK;
let _e1238 = vec2<f32>(_e1186, (((_e1233 - _e1204) * _e559) / _e1236));
let _e1239 = hcU;
let _e1241 = ((_e1239 * _e1199) * _e559);
let _e1242 = (_e1140 - _e1241);
let _e1252 = min(max((abs(_e1186) - _e1232), ((abs(_e1233) - _e1204) * 0.6f)), (length(_e1238) - (0.055f * _e1123)));
phi_7074_ = _e1054;
if (_e1252 < _e1054) {
nd = vec4<f32>(_e1232, _e1186, _e1123, _e1111);
hd = _e1238;
phi_7074_ = _e1252;
}
let _e1256 = phi_7074_;
let _e1258 = tilt[0u];
let _e1265 = tilt[1u];
phi_7086_ = _e1048;
phi_7082_ = _e1050;
if (_e1020 > 0f) {
let _e1274 = tilt[0u];
let _e1277 = tilt[1u];
mr = vec2<f32>((_e1186 + (_e1274 * 2f)), (((_e1202 + (_e1277 * 2f)) + _e1205) + _e1204));
let _e1286 = (_e1111 - (floor((_e1111 / 4f)) * 4f));
let _e1287 = dot(_e1238, _e1238);
param_87 = _e1286;
let _e1288 = hcTint_f((&param_87));
param_88 = _e1286;
let _e1291 = hcLoud_f((&param_88));
let _e1295 = ((mix(_e1288, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * _e1123) * ((0.5f + (1.1f * _e1291)) + _e682));
let _e1307 = mr[0u];
let _e1309 = mr[0u];
let _e1313 = mr[1u];
let _e1314 = mr[1u];
phi_7086_ = max(_e1048, (_e1295 * exp((((-(_e1307) * _e1309) * 420f) - ((_e1313 * _e1314) * 34f)))));
phi_7082_ = max(_e1050, (_e1295 * ((1.3f * exp((_e1287 * -900f))) + (0.34f * exp((_e1287 * -200f))))));
}
let _e1322 = phi_7086_;
let _e1324 = phi_7082_;
let _e1335 = (_e1242 + (_e1241 * clamp((-(dot(_e1242, _e1241)) / max(dot(_e1241, _e1241), 0.00001f)), 0f, 1f)));
let _e1337 = (length(_e1335) - _e1124);
phi_7092_ = _e1044;
if (_e1337 < _e1044) {
ct = _e1242;
ck = vec4<f32>(_e1124, _e1335.x, _e1335.y, _e1111);
phi_7092_ = _e1337;
}
let _e1343 = phi_7092_;
phi_7109_ = _e1038;
phi_7101_ = _e1040;
phi_7093_ = _e1042;
phi_7090_ = _e1343;
phi_7087_ = min(_e1046, (length(_e1140) - _e1124));
phi_7083_ = _e1322;
phi_7079_ = _e1324;
phi_7075_ = min(_e1052, max((abs((_e1186 + (_e1258 * 2f))) - _e1232), (abs(((-(_e1202) - (_e1265 * 2f)) - _e1205)) - _e1204)));
phi_7070_ = _e1256;
continue;
} else {
break;
}
continuing {
let _e1345 = phi_7109_;
let _e1347 = phi_7101_;
let _e1349 = phi_7093_;
let _e1351 = phi_7090_;
let _e1353 = phi_7087_;
let _e1355 = phi_7083_;
let _e1357 = phi_7079_;
let _e1359 = phi_7075_;
let _e1361 = phi_7070_;
phi_6916_ = _e1345;
phi_6893_ = _e1347;
phi_6871_ = _e1349;
phi_6847_ = _e1351;
phi_6820_ = _e1353;
phi_6793_ = _e1355;
phi_6767_ = _e1357;
phi_6740_ = _e1359;
phi_6714_ = _e1361;
phi_6674_ = (_e1056 + 1i);
}
}
let _e2003 = local_13;
phi_7044_ = _e2003;
let _e2006 = local_14;
phi_7043_ = _e2006;
let _e2009 = local_15;
phi_6980_ = _e2009;
let _e2012 = local_16;
phi_6979_ = _e2012;
let _e2015 = local_17;
phi_6978_ = _e2015;
let _e2018 = local_18;
phi_6977_ = _e2018;
let _e2021 = local_19;
phi_6976_ = _e2021;
let _e2024 = local_20;
phi_6975_ = _e2024;
let _e2027 = local_21;
phi_6974_ = _e2027;
continue;
} else {
break;
}
continuing {
let _e1364 = phi_7044_;
let _e1366 = phi_7043_;
let _e1368 = phi_6980_;
let _e1370 = phi_6979_;
let _e1372 = phi_6978_;
let _e1374 = phi_6977_;
let _e1376 = phi_6976_;
let _e1378 = phi_6975_;
let _e1380 = phi_6974_;
phi_6629_ = _e1364;
phi_6613_ = _e1366;
phi_6584_ = _e1368;
phi_6576_ = _e1370;
phi_6572_ = _e1372;
phi_6565_ = _e1374;
phi_6562_ = _e1376;
phi_6558_ = _e1378;
phi_6555_ = _e1380;
phi_6548_ = (_e905 + 1i);
}
}
phi_6581_ = vec3<f32>(0f, 0f, 0f);
if _e680 {
let _e1383 = cw[0u];
let _e1386 = cw[1u];
let _e1393 = sin(((_e1383 * 1.3f) + (1.7f * sin(((_e1386 * 1.1f) + (_e534 * 0.21f))))));
let _e1394 = cw[1u];
let _e1396 = cw[0u];
let _e1399 = cw[0u];
let _e1406 = sin((((_e1394 * 1.5f) + (_e1396 * 0.5f)) + (1.6f * sin(((_e1399 * 0.9f) - (_e534 * 0.17f))))));
let _e1424 = given.uMid;
let _e1428 = given.uEnergy;
let _e1431 = given.uLevel;
let _e1438 = fl[0u];
let _e1443 = fl[1u];
param_89 = vec2<f32>((0.5f + (_e1438 * 0.1923077f)), (0.5f - (_e1443 * 0.1923077f)));
let _e1448 = hcPiece_f((&param_89));
was = _e1448;
let _e1449 = hcPale;
let _e1458 = was[3u];
let _e1462 = ((_e597 * mix(vec3<f32>(0.86f, 0.96f, 0.97f), vec3<f32>(1f, 1f, 1f), vec3((0.3f * _e1449)))) * mix(vec3<f32>(1f, 1f, 1f), _e1448.xyz, vec3(((0.4f + (0.45f * _e1428)) * _e1458))));
let _e1463 = max(_e600, 0f);
phi_6552_ = _e1462;
if (_e1463 > 0f) {
param_90 = (_e792 + vec2<f32>(7f, 7f));
param_91 = _e568;
let _e1466 = hcChart_f((&param_90), (&param_91));
phi_6552_ = (_e1462 * mix(vec3<f32>(1f, 1f, 1f), _e1466, vec3(_e1463)));
}
let _e1471 = phi_6552_;
phi_6559_ = _e1471;
if _e603 {
let _e1473 = hcIron;
phi_6559_ = (_e1471 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.62f, 0.9f, 0.88f), vec3(((0.7f * _e602) * (1f - _e1473)))));
}
let _e1480 = phi_6559_;
let _e1481 = hcSky;
let _e1482 = hcKey;
let _e1489 = local;
let _e1494 = local_1;
let _e1497 = local_2;
let _e1505 = local_3;
let _e1506 = max(_e1505, 0f);
let _e1517 = ((_e1480 * (_e1481 + (((((_e1482 * _e800) * (1f - (0.85f * smoothstep(-0.2f, 0.25f, (_e804 + -2.75f))))) * (0.94f + (((0.22f + (0.3f * _e1424)) + ((0.2f * _e1428) * _e1431)) * ((pow(clamp((1f - abs(((_e1393 * 0.6f) + (_e1406 * 0.4f)))), 0f, 1f), 5f) + (0.6f * pow(clamp((1f - abs(((_e1393 * 0.4f) - (_e1406 * 0.6f)))), 0f, 1f), 6f))) - 0.3f)))) * (0.9f - (0.77f * _e1489))) * (1f + ((0.6f * _e1494) * (1f - _e1497)))))) * ((1f - (0.4f * exp((_e1506 * -22f)))) * (1f - (0.22f * smoothstep(2.35f, 3f, length(_e792))))));
param_92 = 0.3f;
let _e1518 = rot_f((&param_92));
sk = (_e1518 * ((_e574 + (_e782 * 8f)) - vec2<f32>(-1.55f, 0.95f)));
let _e1524 = sk[0u];
param_93 = (abs((abs(_e1524) - 0.36f)) - 0.33f);
param_94 = 0.07f;
let _e1529 = hcIn_f((&param_93), (&param_94));
let _e1531 = sk[1u];
param_95 = (abs((abs(_e1531) - 0.5f)) - 0.46f);
param_96 = 0.07f;
let _e1536 = hcIn_f((&param_95), (&param_96));
let _e1540 = given.uOwn[7i];
let _e1541 = max(_e1540, 0f);
phi_6568_ = _e1517;
if (_e1541 > 0f) {
let _e1544 = local_4;
phi_6568_ = (_e1517 + ((_e1544 * _e1541) * ((_e597 * 0.35f) + vec3<f32>(0.1f, 0.1f, 0.1f))));
}
let _e1551 = phi_6568_;
let _e1552 = hcSky;
let _e1554 = hcRd[1u];
let _e1562 = hcKey;
let _e1565 = hcNight;
let _e1573 = local_5;
param_97 = _e1573;
param_98 = (_e854 + 0.006f);
let _e1574 = hcIn_f((&param_97), (&param_98));
let _e1579 = local_6;
let _e1583 = hcKey;
let _e1586 = given.uKind[4i];
let _e1590 = tilt[0u];
phi_6581_ = ((((mix(_e1551, (_e1552 * 1.2f), vec3((0.03f + (0.5f * pow(clamp((1f + _e1554), 0f, 1f), 4f))))) + ((((_e1562 * (_e1529 * _e1536)) * 0.28f) * (1f - _e1565)) * (1f - _e602))) * (1f - (0.4f * _e1574))) + ((_e1579 * 0.4f) * _e1541)) + ((((_e1583 + _e1586) * 0.5f) * clamp((_e1590 * -3f), 0f, 1f)) * (_e682 + _e687)));
}
let _e1598 = phi_6581_;
phi_6579_ = _e597;
if _e603 {
param_99 = ((_e574 * 1.3f) + vec2<f32>(5f, 5f));
param_100 = _e568;
let _e1601 = hcDune_f((&param_99), (&param_100));
phi_6579_ = mix(_e597, _e1601, vec3(_e602));
}
let _e1605 = phi_6579_;
let _e1606 = hcSky;
let _e1608 = hcKey;
let _e1617 = (_e579 + -3f);
param_101 = _e761;
param_102 = _e568;
let _e1618 = hcEdge_f((&param_101), (&param_102));
param_103 = _e1617;
param_104 = (_e1618 + 0.01f);
let _e1620 = hcIn_f((&param_103), (&param_104));
let _e1623 = hcKey;
param_105 = (_e1617 * 45f);
let _e1626 = hcBell_f((&param_105));
let _e1628 = (mix((_e1605 * ((_e1606 * 0.9f) + (_e1608 * clamp((0.15f + (0.6f * dot(_e584, vec2<f32>(0.85f, -0.3f)))), 0f, 1f)))), _e1598, vec3(_e1620)) + ((_e1623 * 0.25f) * _e1626));
let _e1630 = ck[0u];
let _e1631 = ct;
let _e1632 = hcU;
let _e1634 = length(_e1631);
let _e1635 = hcU;
let _e1637 = (_e1631 - (_e1635 * dot(_e1631, _e1632)));
let _e1638 = hcU;
nw = ((_e1637 - (_e1638 * sqrt(max(((_e1630 * _e1630) - dot(_e1637, _e1637)), 0f)))) / vec2(_e1630));
let _e1649 = local_7;
phi_6600_ = _e1628;
if (_e1649 < 0.2f) {
let _e1651 = hcIron;
let _e1655 = hcPale;
let _e1657 = mix(mix(vec3<f32>(0.5f, 0.28f, 0.13f), vec3<f32>(0.8f, 0.76f, 0.64f), vec3((_e1651 * 0.8f))), vec3<f32>(0.6f, 0.1f, 0.06f), vec3(_e1655));
phi_6588_ = _e1657;
if (_e840 > 0f) {
let _e1660 = ct[1u];
let _e1662 = ct[0u];
let _e1666 = ck[3u];
param_106 = (_e1666 - (floor((_e1666 / 4f)) * 4f));
let _e1671 = hcTint_f((&param_106));
let _e1681 = hcPale;
phi_6588_ = mix(_e1657, (mix(vec3<f32>(0.16f, 0.34f, 0.14f), _e1671, vec3<f32>(0.2f, 0.2f, 0.2f)) * ((0.75f + (0.25f * cos((atan2(_e1660, (_e1662 + 0.00001f)) * 11f)))) + ((0.3f * _e1634) / _e1630))), vec3((_e840 * (1f - (0.75f * _e1681)))));
}
let _e1688 = phi_6588_;
let _e1690 = nw[0u];
let _e1693 = ck[3u];
let _e1696 = nw[0u];
let _e1698 = ck[3u];
let _e1707 = hcSky;
let _e1709 = hcKey;
let _e1711 = nw[0u];
let _e1720 = ct;
let _e1722 = ck[3u];
param_107 = ((_e1720 * 55f) + vec2((_e1722 * 7f)));
let _e1726 = noise_f((&param_107));
let _e1731 = hcSky;
let _e1732 = hcKey;
let _e1734 = hcS;
let _e1736 = ct;
param_108 = _e1736;
param_109 = (_e1734 * _e853);
let _e1737 = hcSeg_f((&param_108), (&param_109));
param_110 = (_e1737 - 0.01f);
param_111 = 0.014f;
let _e1739 = hcIn_f((&param_110), (&param_111));
let _e1746 = ct;
param_112 = (_e1746 / vec2(max(_e1634, 0.0001f)));
param_113 = _e568;
let _e1750 = hcEdge_f((&param_112), (&param_113));
param_114 = (_e1634 - _e1630);
param_115 = _e1750;
let _e1751 = hcIn_f((&param_114), (&param_115));
let _e1754 = ck;
let _e1755 = _e1754.yz;
param_116 = (_e1755 / vec2(max(length(_e1755), 0.0001f)));
param_117 = _e568;
let _e1760 = hcEdge_f((&param_116), (&param_117));
let _e1762 = local_8;
param_118 = _e1762;
param_119 = _e1760;
let _e1763 = hcIn_f((&param_118), (&param_119));
phi_6600_ = mix(_e1628, mix(((_e1688 * (0.6f + (0.5f * clamp((0.5f + (sin(((_e1690 * 31f) + _e1693)) * sin(((_e1696 * 13f) - _e1698)))), 0f, 1f)))) * ((_e1707 * 0.6f) + ((_e1709 * _e800) * clamp((0.2f - _e1711), 0f, 1f)))), ((_e1688 * (1.1f - ((0.45f * (1f - (0.75f * _e840))) * smoothstep(0.55f, 0.85f, _e1726)))) * (_e1731 + ((_e1732 * _e800) * (1f - (0.7f * _e1739))))), vec3(_e1751)), vec3(_e1763));
}
let _e1767 = phi_6600_;
param_120 = (3.1f - _e580);
param_121 = _e585;
let _e1769 = hcIn_f((&param_120), (&param_121));
param_122 = (_e580 - 3.24f);
param_123 = _e585;
let _e1773 = hcIn_f((&param_122), (&param_123));
let _e1775 = mix(_e679, mix(_e1767, _e677, vec3(_e1769)), vec3(_e1773));
let _e1777 = local_9;
if (_e1777 > 0.6f) {
return _e1775;
}
let _e1780 = nd[3u];
let _e1784 = (_e1780 - (floor((_e1780 / 4f)) * 4f));
param_124 = _e1784;
let _e1785 = hcLoud_f((&param_124));
param_125 = _e1784;
let _e1786 = hcTint_f((&param_125));
let _e1787 = hcIron;
let _e1790 = hcSky;
let _e1792 = hcKey;
let _e1796 = hcKey;
let _e1799 = nd[1u];
let _e1801 = nd[0u];
let _e1805 = nd[0u];
param_126 = (abs((_e1799 + (_e1801 * 0.5f))) - (_e1805 * 0.25f));
param_127 = _e854;
let _e1808 = hcIn_f((&param_126), (&param_127));
let _e1810 = ((mix(vec3<f32>(0.02f, 0.03f, 0.06f), vec3<f32>(0.75f, 0.72f, 0.62f), vec3(_e1787)) * ((vec3<f32>(0.35f, 0.35f, 0.35f) + _e1790) + (_e1792 * 0.3f))) + ((_e1796 * 0.6f) * _e1808));
phi_6618_ = _e1810;
if (_e850 > 0f) {
let _e1813 = hcSky;
let _e1815 = hcKey;
let _e1816 = nd[1u];
let _e1818 = nd[0u];
let _e1830 = nd[0u];
phi_6618_ = mix(_e1810, ((mix(vec3<f32>(0.9f, 0.84f, 0.72f), _e1786, vec3<f32>(0.65f, 0.65f, 0.65f)) * ((_e1813 * 1.4f) + (_e1815 * (0.22f + (0.5f * clamp((abs(_e1816) / max(_e1818, 0.001f)), 0f, 1f)))))) * (0.8f + (0.3f * _e1785))), vec3(smoothstep(0.014f, 0.022f, _e1830)));
}
let _e1835 = phi_6618_;
let _e1838 = given.uOwn[7i];
let _e1839 = max(_e1838, 0f);
let _e1840 = (_e1839 > 0f);
phi_6621_ = _e1835;
if _e1840 {
let _e1841 = hd;
let _e1842 = dot(_e1841, _e1841);
phi_6621_ = (_e1835 * (1f - (_e1839 * (0.85f - (0.8f * exp((_e1842 * -9f)))))));
}
let _e1852 = phi_6621_;
let _e1853 = hcPale;
let _e1864 = hcSky;
let _e1866 = hcKey;
let _e1868 = hd[0u];
let _e1872 = hd[1u];
let _e1880 = hcKey;
let _e1881 = hd;
param_128 = (length((_e1881 + vec2<f32>(0.018f, -0.02f))) - 0.012f);
param_129 = _e854;
let _e1885 = hcIn_f((&param_128), (&param_129));
let _e1891 = given.uEnergy;
let _e1895 = hd;
let _e1898 = nd[2u];
param_130 = (length(_e1895) - (0.055f * _e1898));
param_131 = _e854;
let _e1901 = hcIn_f((&param_130), (&param_131));
let _e1905 = local_10;
param_132 = _e1905;
param_133 = _e854;
let _e1906 = hcIn_f((&param_132), (&param_133));
let _e1908 = mix(_e1775, mix(_e1852, (((mix(mix(vec3<f32>(0.3f, 0.32f, 0.34f), vec3<f32>(0.55f, 0.06f, 0.04f), vec3(_e1853)), ((_e1786 * _e1786) * 0.6f), vec3((0.25f + (0.75f * clamp((_e1785 * 1.4f), 0f, 1f))))) * ((_e1864 * 1.3f) + ((_e1866 * clamp(((0.5f - (9f * _e1868)) + (7f * _e1872)), 0f, 1f)) * 0.8f))) + ((_e1880 * _e1885) * 0.9f)) + (((_e1786 * _e1785) * _e1891) * 0.3f)), vec3(_e1901)), vec3(_e1906));
phi_6634_ = _e1908;
if _e1840 {
let _e1910 = local_11;
let _e1913 = local_12;
phi_6634_ = (_e1908 + ((_e1910 * _e1839) * clamp((1f - (1.7f * max(_e1913, 0f))), 0f, 1f)));
}
let _e1921 = phi_6634_;
let _e1922 = hcKey;
let _e1924 = given.uKeys;
let _e1926 = nd[3u];
let _e1931 = hd;
let _e1932 = dot(_e1931, _e1931);
return (_e1921 + (((_e1922 * _e1924) * fract(((_e1926 * 0.618f) + 0.13f))) * exp((_e1932 * -160f))));
}
fn hcUv_f(q_6: ptr<function, vec2<f32>>) -> vec2<f32> {
let _e427 = (*q_6)[0u];
let _e432 = (*q_6)[1u];
return vec2<f32>((0.5f + (_e427 * 0.13333334f)), (1f - (_e432 * 0.05882353f)));
}
fn band_f(x_2: ptr<function, f32>) -> f32 {
let _e426 = (*x_2);
let _e428 = (clamp(_e426, 0f, 1f) * 15f);
let _e430 = i32(floor(_e428));
let _e433 = given.uBands[_e430];
let _e438 = given.uBands[min((_e430 + 1i), 15i)];
return mix(_e433, _e438, fract(_e428));
}
fn hcPoint_f(c_7: ptr<function, vec2<f32>>, at: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
var F: vec2<f32>;
var param_134: f32;
var uv_2: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: vec2<f32>;
var param_138: vec2<f32>;
var param_139: f32;
var param_140: f32;
let _e438 = given.uLoop;
let _e444 = given.uTime;
let _e449 = hcWave;
let _e452 = (*c_7)[1u];
let _e455 = (*c_7)[0u];
let _e462 = (((1.1f + (0.4f * sin((6.2831855f * _e438)))) + (0.12f * sin((_e444 * 0.05f)))) + ((_e449 * 1.9f) * sin((((_e452 * 0.75f) - (_e455 * 0.35f)) + (_e444 * 0.11f)))));
let _e467 = given.uDrone;
let _e471 = hcStar;
F = ((vec2<f32>(cos(_e462), sin(_e462)) * (0.5f + (0.9f * _e467))) * (1f - (0.93f * _e471)));
let _e475 = (*c_7);
let _e476 = (*at);
let _e477 = (_e475 - _e476);
let _e479 = given.uPad;
let _e483 = given.uSpace;
let _e486 = hcStar;
param_134 = (-1.15f * (1f - _e486));
let _e489 = rot_f((&param_134));
let _e492 = given.uPhrase;
let _e496 = given.uLevel;
let _e500 = given.uMic;
let _e510 = F;
F = (_e510 + (((_e489 * _e477) * (((1.5f + (2.2f * _e492)) + (0.5f * _e496)) + (0.6f * _e500))) / vec2(((dot(_e477, _e477) / (0.6f + ((0.7f + (1.1f * _e479)) + (0.5f * _e483)))) + 0.25f))));
let _e512 = (*c_7);
param_135 = _e512;
let _e513 = hcUv_f((&param_135));
uv_2 = _e513;
param_136 = _e513;
let _e514 = piece_f((&param_136));
param_137 = (_e513 + vec2<f32>(0.06f, 0f));
let _e517 = piece_f((&param_137));
param_138 = (_e513 + vec2<f32>(0f, 0.06f));
let _e521 = piece_f((&param_138));
let _e526 = F;
F = (_e526 + (vec2<f32>((_e517.w - _e514.w), (_e514.w - _e521.w)) * 2.2f));
let _e529 = F[1u];
let _e531 = F[0u];
let _e535 = given.uTexture;
let _e538 = (*seed);
let _e542 = (*seed);
let _e549 = uv_2[0u];
param_139 = _e549;
let _e550 = band_f((&param_139));
let _e554 = given.uEnergy;
let _e556 = (*seed);
param_140 = length(_e477);
let _e562 = hcKick_f((&param_140));
let _e565 = given.uCue;
let _e567 = (*c_7)[1u];
return (((atan2(_e529, (_e531 + 0.00001f)) + ((0.018f + (0.16f * _e535)) * sin(((_e444 * (3f + (2f * _e538))) + (_e542 * 40f))))) + (((0.55f * (_e550 - 0.15f)) * _e554) * select(-1f, 1f, (_e556 > 0.5f)))) + ((1.5f * _e562) + (6.2831855f * smoothstep(0f, 0.45f, ((1f - _e565) - (_e567 * 0.029411765f))))));
}
fn hcMagnet_f(t: ptr<function, f32>) -> vec2<f32> {
let _e426 = (*t);
let _e431 = (*t);
return vec2<f32>((0.2f + (2.3f * sin((_e426 * 1.3f)))), (5.6f + (2.9f * sin(((_e431 * 0.83f) + 0.6f)))));
}
fn hcMetal_f(n_1: ptr<function, vec3<f32>>, sun: ptr<function, f32>) -> vec3<f32> {
var param_141: vec3<f32>;
var param_142: vec3<f32>;
var param_143: vec3<f32>;
var param_144: f32;
var param_145: f32;
var param_146: f32;
let _e433 = (*n_1);
let _e434 = dot(_e433, vec3<f32>(-0.75f, 0.6f, 0.28f));
param_141 = vec3<f32>(0.6f, 0.38f, 0.14f);
param_142 = vec3<f32>(0.055f, 0.06f, 0.07f);
param_143 = vec3<f32>(0.85f, 0.86f, 0.83f);
let _e435 = hcKind3_f((&param_141), (&param_142), (&param_143));
let _e437 = (*sun);
let _e442 = (*n_1)[0u];
param_144 = 0.65f;
param_145 = 0.85f;
let _e444 = (*n_1)[0u];
param_146 = _e444;
let _e445 = hcDown_f((&param_144), (&param_145), (&param_146));
let _e453 = hcPale;
let _e455 = hcIron;
let _e460 = hcSky;
let _e462 = hcKey;
let _e463 = (*sun);
let _e471 = hcPale;
let _e476 = hcKey;
let _e477 = (*sun);
let _e481 = hcSky;
return (((_e435 * ((_e460 * 0.5f) + ((_e462 * _e463) * (0.1f + (0.75f * clamp(_e434, 0f, 1f)))))) * mix((0.4f + (0.5f * _e471)), 1f, smoothstep(0.1f, 0.4f, abs((_e434 - 0.2f))))) + ((mix(((_e435 * 1.7f) + vec3<f32>(0.12f, 0.12f, 0.12f)), vec3<f32>(0.8f, 0.8f, 0.8f), vec3(((0.6f * _e453) + (0.2f * _e455)))) * ((_e476 * (0.12f + (0.5f * _e477))) + (_e481 * 0.6f))) * (((smoothstep(0.62f, 0.8f, _e434) * (1f + (0.9f * _e437))) * 0.75f) + ((smoothstep(0.3f, 0.5f, _e442) * _e445) * 0.3f))));
}
fn hcCompass_f(c_8: ptr<function, vec2<f32>>, R: ptr<function, f32>, h_1: ptr<function, f32>, seed_1: ptr<function, f32>, ground: ptr<function, vec2<f32>>, t_1: ptr<function, f32>, old: ptr<function, bool>) -> vec4<f32> {
var param_147: vec2<f32>;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: vec2<f32>;
var param_152: f32;
var n_2: vec2<f32>;
var param_153: vec2<f32>;
var param_154: f32;
var nw_1: vec2<f32>;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: vec3<f32>;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: vec3<f32>;
var param_164: f32;
var q_7: vec2<f32>;
var was_1: vec4<f32>;
var param_165: vec2<f32>;
var param_166: vec2<f32>;
var param_167: f32;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: f32;
var param_179: f32;
var s8_: vec2<f32>;
var param_180: f32;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: f32;
var param_188: f32;
var param_189: vec2<f32>;
var param_190: vec2<f32>;
var param_191: f32;
var qp: vec2<f32>;
var q2_: vec2<f32>;
var q3_: vec2<f32>;
var param_192: vec2<f32>;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: vec3<f32>;
var param_197: vec3<f32>;
var param_198: vec3<f32>;
var param_199: f32;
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
var phi_6413_: f32;
var phi_6415_: f32;
var phi_6420_: vec3<f32>;
var phi_6416_: vec2<f32>;
var phi_6417_: f32;
let _e510 = hcU;
let _e511 = (*h_1);
let _e513 = hcK;
let _e514 = hcK;
let _e519 = ((_e510 * _e511) * sqrt(max(((_e513 * _e514) - 1f), 0f)));
let _e520 = (*ground);
let _e522 = (*c_8);
let _e523 = ((_e520 - _e519) - _e522);
let _e531 = (_e523 + (_e519 * clamp((-(dot(_e523, _e519)) / max(dot(_e519, _e519), 0.00001f)), 0f, 1f)));
let _e532 = length(_e531);
let _e533 = hcPx;
let _e534 = (*t_1);
let _e535 = (_e533 * _e534);
let _e536 = (*R);
param_147 = (_e531 / vec2(max(_e532, 0.0001f)));
param_148 = _e535;
let _e541 = hcEdge_f((&param_147), (&param_148));
param_149 = (_e532 - _e536);
param_150 = _e541;
let _e542 = hcIn_f((&param_149), (&param_150));
if (_e542 < 0.004f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e544 = (*c_8);
param_151 = (_e544 + (_e523 * 0.6f));
param_152 = 0.35f;
let _e547 = hcSun_f((&param_151), (&param_152));
let _e550 = given.uOwn[7i];
let _e551 = max(_e550, 0f);
let _e553 = hcNight;
let _e556 = (_e547 * (1f - ((0.8f * _e551) * _e553)));
let _e557 = length(_e523);
let _e560 = (_e523 / vec2(max(_e557, 0.0001f)));
n_2 = _e560;
param_153 = _e560;
param_154 = _e535;
let _e561 = hcEdge_f((&param_153), (&param_154));
let _e562 = hcU;
let _e563 = dot(_e523, _e562);
let _e564 = hcU;
let _e566 = (_e523 - (_e564 * _e563));
let _e567 = (*R);
let _e568 = (*R);
let _e573 = sqrt(max(((_e567 * _e568) - dot(_e566, _e566)), 0f));
let _e574 = hcU;
let _e577 = (*R);
nw_1 = ((_e566 - (_e574 * _e573)) / vec2(_e577));
let _e585 = clamp(((-(_e573) - _e563) / max(length(_e519), 0.0001f)), 0f, 1f);
let _e587 = nw_1[0u];
let _e589 = nw_1[1u];
param_155 = -0.5f;
param_156 = 0.35f;
let _e591 = nw_1[0u];
param_157 = _e591;
let _e592 = hcDown_f((&param_155), (&param_156), (&param_157));
param_158 = vec3<f32>(_e587, 0f, _e589);
param_159 = (_e556 * _e592);
let _e594 = hcMetal_f((&param_158), (&param_159));
let _e598 = (_e594 * (1f - ((0.65f * _e585) * _e585)));
let _e599 = (*R);
if (_e557 > (_e599 + _e561)) {
return (vec4<f32>(_e598.x, _e598.y, _e598.z, 1f) * _e542);
}
let _e607 = (*R);
let _e610 = (((_e557 / _e607) - 0.91f) * 11f);
let _e611 = (_e560 * _e610);
let _e617 = n_2[0u];
param_160 = -0.5f;
param_161 = 0.5f;
param_162 = (_e617 * _e610);
let _e619 = hcDown_f((&param_160), (&param_161), (&param_162));
param_163 = normalize(vec3<f32>(_e611.x, _e611.y, 0.75f)).xzy;
param_164 = (_e556 * (0.45f + (0.55f * _e619)));
let _e624 = hcMetal_f((&param_163), (&param_164));
let _e625 = (*R);
let _e626 = (_e625 * 0.85f);
let _e627 = (*old);
let _e632 = given.uOwn[5i];
let _e633 = (_e632 > 0f);
if _e633 {
phi_6413_ = (1f / (1f + (1.7f * _e632)));
} else {
phi_6413_ = 1f;
}
let _e638 = phi_6413_;
let _e640 = (_e523 + ((_e519 * select(0.42f, 0.3f, _e627)) * _e638));
q_7 = _e640;
let _e641 = length(_e640);
let _e642 = (*seed_1);
let _e644 = floor((_e642 * 3.999f));
let _e645 = (*c_8);
param_165 = _e645;
let _e646 = hcUv_f((&param_165));
param_166 = _e646;
let _e647 = hcPiece_f((&param_166));
was_1 = _e647;
param_167 = _e644;
let _e648 = hcTint_f((&param_167));
param_168 = vec3<f32>(0.86f, 0.79f, 0.64f);
param_169 = vec3<f32>(0.035f, 0.04f, 0.05f);
param_170 = vec3<f32>(0.8f, 0.86f, 0.82f);
let _e649 = hcKind3_f((&param_168), (&param_169), (&param_170));
let _e652 = was_1[3u];
param_171 = _e644;
let _e656 = hcLoud_f((&param_171));
let _e658 = given.uEnergy;
let _e665 = (mix(vec3<f32>(1f, 1f, 1f), _e647.xyz, vec3((0.7f * _e652))) * mix(vec3<f32>(1f, 1f, 1f), _e648, vec3((0.62f * clamp((_e656 * (0.5f + _e658)), 0f, 1f)))));
let _e669 = hcIron;
let _e674 = hcIron;
let _e678 = q_7[1u];
let _e680 = q_7[0u];
let _e682 = atan2(_e678, (_e680 + 0.00001f));
param_172 = (_e640 / vec2(max(_e641, 0.0001f)));
param_173 = _e535;
let _e686 = hcEdge_f((&param_172), (&param_173));
let _e694 = (*R);
let _e699 = (*R);
param_174 = (abs(((_e641 / _e694) - 0.715f)) - 0.04f);
param_175 = (_e686 / _e699);
let _e701 = hcIn_f((&param_174), (&param_175));
param_176 = ((abs((fract(((_e682 * 2.546479f) + 0.5f)) - 0.5f)) * 2f) - 0.12f);
param_177 = (0.02f + ((_e686 * 5f) / max(_e641, 0.05f)));
let _e707 = hcIn_f((&param_176), (&param_177));
let _e709 = (*R);
let _e714 = (*R);
param_178 = (abs(((_e641 / _e709) - 0.64f)) - 0.007f);
param_179 = (_e686 / _e714);
let _e716 = hcIn_f((&param_178), (&param_179));
let _e718 = ((_e701 * _e707) + (0.5f * _e716));
let _e719 = (*old);
phi_6415_ = _e718;
if _e719 {
let _e720 = (_e682 * 8f);
s8_ = (abs((fract((vec2<f32>(_e720, ((_e682 * 4f) + 3.1415927f)) * vec2<f32>(0.15915494f, 0.15915494f))) - vec2<f32>(0.5f, 0.5f))) * 2f);
let _e729 = (*R);
let _e733 = s8_[0u];
param_180 = (((_e641 / _e729) - 0.13f) - (0.3f * pow(_e733, 5f)));
param_181 = 0.01f;
let _e737 = hcIn_f((&param_180), (&param_181));
let _e739 = (*R);
let _e743 = s8_[1u];
param_182 = (((_e641 / _e739) - 0.1f) - (0.46f * pow(_e743, 4f)));
param_183 = 0.01f;
let _e747 = hcIn_f((&param_182), (&param_183));
phi_6415_ = max(_e718, (max((_e737 * 0.45f), (_e747 * 0.75f)) * (0.65f + (0.35f * sin(_e720)))));
}
let _e756 = phi_6415_;
let _e760 = mix((_e649 * mix(_e665, (vec3<f32>(0.6f, 0.6f, 0.6f) + ((vec3<f32>(1f, 1f, 1f) - _e665) * 3f)), vec3((_e669 * 0.6f)))), mix(vec3<f32>(0.16f, 0.1f, 0.07f), vec3<f32>(0.75f, 0.68f, 0.5f), vec3(_e674)), vec3((clamp(_e756, 0f, 1f) * 0.7f)));
let _e761 = (*R);
let _e763 = hcS;
let _e765 = (*h_1);
let _e770 = smoothstep(-0.02f, (0.3f * _e761), (_e626 - length((_e640 - ((_e763 * 0.41f) * _e765)))));
let _e771 = (*R);
param_184 = 0f;
param_185 = 0.75f;
param_186 = length(((_e640 / vec2(_e771)) - vec2<f32>(0.42f, -0.12f)));
let _e776 = hcDown_f((&param_184), (&param_185), (&param_186));
let _e777 = hcSky;
let _e781 = hcKey;
let _e786 = given.uTone;
let _e792 = (_e760 * ((_e777 * (0.65f + (0.35f * _e770))) + (((_e781 * _e556) * _e770) * (0.8f + ((0.55f * _e776) * (0.5f + _e786))))));
phi_6420_ = _e792;
if (_e551 > 0f) {
param_187 = _e644;
let _e799 = hcLoud_f((&param_187));
let _e803 = was_1[3u];
let _e807 = given.uHits;
let _e812 = (*R);
phi_6420_ = mix(_e792, (((mix(_e760, vec3<f32>(0.6f, 0.6f, 0.6f), vec3<f32>(0.75f, 0.75f, 0.75f)) * (((_e648 * _e648) * 0.9f) + vec3<f32>(0.1f, 0.1f, 0.1f))) * (((0.75f + (0.9f * clamp(_e799, 0f, 1f))) + (0.8f * _e803)) + (0.6f * _e807))) * (1.15f - ((0.6f * _e557) / _e812))), vec3((0.92f * _e551)));
}
let _e820 = phi_6420_;
let _e821 = (*old);
if _e821 {
let _e823 = given.uTime;
let _e826 = given.uTravel;
param_188 = (((_e823 * 0.035f) + (_e826 * 0.1f)) - 0.22f);
let _e830 = hcMagnet_f((&param_188));
phi_6416_ = _e830;
} else {
let _e831 = hcAt;
phi_6416_ = _e831;
}
let _e833 = phi_6416_;
let _e834 = (*c_8);
param_189 = _e834;
param_190 = _e833;
let _e835 = (*seed_1);
param_191 = _e835;
let _e836 = hcPoint_f((&param_189), (&param_190), (&param_191));
let _e837 = cos(_e836);
let _e838 = sin(_e836);
let _e839 = -(_e838);
let _e842 = mat2x2<f32>(vec2<f32>(_e837, _e839), vec2<f32>(_e838, _e837));
if _e633 {
phi_6417_ = (1f / (1f + (1.7f * _e632)));
} else {
phi_6417_ = 1f;
}
let _e848 = phi_6417_;
let _e850 = (_e523 + ((_e519 * 0.2f) * _e848));
qp = _e850;
q2_ = (_e842 * _e850);
let _e852 = hcS;
let _e854 = (*R);
q3_ = (_e842 * (_e640 - ((_e852 * 0.12f) * _e854)));
param_192 = vec2<f32>(_e839, _e837);
param_193 = _e535;
let _e859 = hcEdge_f((&param_192), (&param_193));
let _e860 = (*R);
let _e861 = (*old);
let _e863 = (_e860 * select(0.15f, 0.09f, _e861));
let _e866 = (*seed_1);
let _e873 = q3_[1u];
let _e876 = q3_[0u];
let _e878 = (*R);
let _e884 = (*R);
param_194 = (abs(_e873) - (_e863 * (1f - (abs(_e876) / (0.74f * _e878)))));
param_195 = (_e859 + (0.03f * _e884));
let _e887 = hcIn_f((&param_194), (&param_195));
let _e890 = (0.3f + (0.7f * _e556));
let _e895 = q2_[0u];
let _e897 = (*R);
let _e902 = (_e863 * max((1f - (abs(_e895) / (0.78f * _e897))), 0f));
let _e903 = -(_e859);
let _e905 = q2_[1u];
let _e906 = smoothstep(_e903, _e859, _e905);
param_196 = (vec3<f32>(0.01f, 0.018f, 0.046f) + (_e648 * 0.03f));
param_197 = vec3<f32>(1f, 0.94f, 0.78f);
param_198 = vec3<f32>(0.62f, 0.05f, 0.03f);
let _e909 = hcKind3_f((&param_196), (&param_197), (&param_198));
let _e910 = hcIron;
let _e911 = hcPale;
let _e916 = q2_[0u];
let _e927 = hcSky;
let _e928 = hcKey;
let _e932 = q2_[1u];
param_199 = (abs(_e932) - _e902);
param_200 = _e859;
let _e935 = hcIn_f((&param_199), (&param_200));
let _e940 = q2_[0u];
let _e942 = (*R);
param_201 = (abs(_e940) - (0.77f * _e942));
param_202 = _e859;
let _e945 = hcIn_f((&param_201), (&param_202));
let _e950 = qp[0u];
let _e952 = (*R);
let _e957 = (*R);
param_203 = (length(_e850) - (0.075f * _e957));
param_204 = _e859;
let _e960 = hcIn_f((&param_203), (&param_204));
param_205 = ((_e625 * 0.8245f) - _e641);
param_206 = _e686;
let _e966 = hcIn_f((&param_205), (&param_206));
let _e969 = (*R);
let _e971 = (_e523 / vec2(_e969));
let _e972 = (*R);
let _e977 = (((_e561 / _e972) + 0.004f) + (0.02f * (1f - _e786)));
param_207 = (length(_e971) - 0.77f);
param_208 = _e977;
let _e980 = hcIn_f((&param_207), (&param_208));
param_209 = (0.745f - length((_e971 - vec2<f32>(0.085f, -0.055f))));
param_210 = _e977;
let _e984 = hcIn_f((&param_209), (&param_210));
let _e985 = (_e980 * _e984);
let _e986 = (*c_8);
let _e987 = hcAt;
let _e992 = given.uHits;
param_211 = (((length((_e986 - _e987)) - 0.7f) - ((1f - _e992) * 5f)) * 1.1f);
let _e997 = hcBell_f((&param_211));
let _e1000 = given.uCue;
let _e1003 = (*c_8)[1u];
param_212 = (((_e1003 - 2f) - ((1f - _e1000) * 14f)) * 0.7f);
let _e1009 = hcBell_f((&param_212));
let _e1014 = given.uKind[4i];
let _e1020 = hcKey;
let _e1024 = hcSky;
let _e1029 = given.uKeys;
let _e1031 = (*seed_1);
let _e1034 = given.uTime;
param_213 = (_e557 - _e626);
param_214 = _e561;
let _e1050 = hcIn_f((&param_213), (&param_214));
let _e1053 = (*R);
param_215 = (_e557 - _e1053);
param_216 = _e561;
let _e1055 = hcIn_f((&param_215), (&param_216));
let _e1057 = mix(_e598, mix(_e624, (mix(mix(mix((_e820 * (1f - ((0.6f * _e887) * _e890))), (((mix(mix(vec3<f32>(0.3f, 0.26f, 0.2f), vec3<f32>(0.2f, 0.2f, 0.2f), vec3(max(_e910, (_e911 * 0.7f)))), _e909, vec3(smoothstep(_e903, _e859, _e916))) * (0.75f + (0.5f * _e906))) + vec3(((0.5f * (pow(clamp(cos((((2f * _e836) + 0.9f) + _e866)), 0f, 1f), 20f) * _e556)) * _e906))) * (_e927 + (_e928 * _e890))), vec3(((_e935 * clamp((0.4f + (_e902 / _e859)), 0f, 1f)) * _e945))), (_e598 * (1.2f - ((9f * _e950) / _e952))), vec3(_e960)), (_e624 * 0.3f), vec3(_e966)) + (((((_e1020 * (0.35f + (0.75f * _e556))) + (_e1024 * 0.6f)) * _e985) * (0.85f + ((1.8f * _e1029) * pow((0.5f + (0.5f * sin(((_e1031 * 91f) + (_e1034 * 0.9f))))), 8f)))) + (((mix(vec3<f32>(1f, 1f, 1f), (_e1014 * 1.4f), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((_e997 * _e992) + ((0.8f * _e1000) * _e1009))) * (0.55f + _e658)) * ((_e985 * 2.5f) + 0.4f)))), vec3(_e1050)), vec3(_e1055));
return (vec4<f32>(_e1057.x, _e1057.y, _e1057.z, 1f) * _e542);
}
fn hcOdd_f(row: ptr<function, f32>) -> f32 {
let _e426 = (*row);
let _e432 = hcStar;
let _e435 = hcWave;
let _e437 = (*row);
return (((0.5f * (_e426 - (floor((_e426 / 2f)) * 2f))) * (1f - _e432)) + ((_e435 * 1.3f) * sin((_e437 * 0.55f))));
}
fn hcHave_f(c_9: ptr<function, vec2<f32>>, many: ptr<function, f32>) -> f32 {
var param_217: f32;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: f32;
var param_223: f32;
var phi_6411_: f32;
let _e436 = given.uOwn[7i];
phi_6411_ = 1f;
if (max(-(_e436), 0f) > 0f) {
let _e441 = (*c_9)[1u];
let _e442 = (*many);
let _e445 = floor(((_e441 * _e442) * 1.1111112f));
let _e447 = (*c_9)[0u];
let _e448 = (*many);
param_217 = _e445;
let _e450 = hcOdd_f((&param_217));
param_218 = vec2<f32>((floor(((_e447 * _e448) + _e450)) + 60f), (_e445 + 9f));
let _e456 = hash21_f((&param_218));
param_219 = _e456;
let _e457 = hcSome_f((&param_219));
phi_6411_ = _e457;
}
let _e459 = phi_6411_;
let _e461 = (*c_9)[0u];
let _e464 = (*many);
param_220 = ((abs(_e461) - 3.75f) + (0.4f / _e464));
param_221 = 0.03f;
let _e467 = hcIn_f((&param_220), (&param_221));
let _e471 = given.uOwn[6i];
let _e476 = (*c_9);
param_222 = ((1.56f * (1f - max(-(_e471), 0f))) - length((_e476 - vec2<f32>(2.6f, 2.75f))));
param_223 = 0.02f;
let _e480 = hcIn_f((&param_222), (&param_223));
let _e483 = (*c_9)[1u];
let _e486 = (*c_9)[1u];
return ((((_e459 * _e467) * _e480) * step(0f, _e483)) * step(_e486, 17f));
}
fn hcTable_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_224: vec3<f32>;
var param_225: f32;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: vec2<f32>;
var param_230: f32;
var q_8: vec2<f32>;
var near: vec2<f32>;
var param_231: f32;
var param_232: vec2<f32>;
var param_233: f32;
var one: vec4<f32>;
var param_234: vec2<f32>;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: bool;
var param_241: vec2<f32>;
var param_242: f32;
var param_243: vec2<f32>;
var param_244: f32;
var param_245: vec2<f32>;
var param_246: f32;
var param_247: f32;
var param_248: f32;
var param_249: vec3<f32>;
var param_250: vec3<f32>;
var param_251: vec3<f32>;
var param_252: vec2<f32>;
var was_2: vec4<f32>;
var param_253: vec2<f32>;
var param_254: vec2<f32>;
var param_255: vec2<f32>;
var param_256: f32;
var param_257: vec2<f32>;
var param_258: f32;
var param_259: vec2<f32>;
var param_260: f32;
var at_1: vec2<f32>;
var param_261: f32;
var param_262: vec2<f32>;
var param_263: f32;
var param_264: vec2<f32>;
var param_265: vec2<f32>;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: vec2<f32>;
var param_271: vec2<f32>;
var param_272: f32;
var param_273: f32;
var param_274: f32;
var phi_6488_: vec3<f32>;
var phi_6450_: vec3<f32>;
var phi_6424_: f32;
var phi_6421_: i32;
var phi_6422_: f32;
var phi_2759_: bool;
var phi_6425_: f32;
var phi_6426_: f32;
var phi_6427_: vec2<f32>;
var phi_6428_: f32;
var phi_6429_: f32;
var phi_6431_: f32;
var phi_6432_: f32;
var local_22: f32;
var local_23: vec3<f32>;
var phi_6463_: vec3<f32>;
var phi_6461_: vec3<f32>;
var phi_6473_: vec3<f32>;
var phi_6470_: vec3<f32>;
var phi_6476_: vec3<f32>;
var phi_6468_: f32;
var phi_6466_: f32;
var phi_6464_: i32;
var phi_6518_: f32;
var phi_6530_: vec3<f32>;
var phi_6475_: vec3<f32>;
var phi_6467_: f32;
var phi_6465_: f32;
var phi_6477_: vec3<f32>;
var phi_6478_: vec3<f32>;
var phi_6499_: vec3<f32>;
var local_24: f32;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: f32;
var local_30: f32;
var local_31: vec3<f32>;
var local_32: f32;
var local_33: f32;
let _e482 = hcHigh;
let _e485 = hcFlat;
let _e489 = given.uTime;
let _e494 = hcHigh;
let _e497 = hcFlat;
let _e500 = hcHigh;
let _e504 = given.uSpace;
param_224 = vec3<f32>(0.6f, 0f, 5.4f);
param_225 = ((6.2f + (0.6f * _e482)) - (0.9f * _e485));
param_226 = (((0.55f + (0.015f * sin((_e489 * 0.03f)))) + (0.62f * _e494)) - (0.2f * _e497));
param_227 = (0.3f - (0.12f * _e500));
param_228 = (1.23f - (0.1f * _e504));
let _e507 = (*p_6);
param_229 = _e507;
hcEye_f((&param_224), (&param_225), (&param_226), (&param_227), (&param_228), (&param_229));
let _e508 = hcEve;
hcS = mix(vec2<f32>(1.25f, -0.5f), vec2<f32>(3f, -0.9f), vec2(_e508));
let _e513 = given.uTravel;
param_230 = ((_e489 * 0.035f) + (_e513 * 0.1f));
let _e516 = hcMagnet_f((&param_230));
hcAt = _e516;
let _e518 = hcRd[1u];
let _e522 = (*p_6)[0u];
let _e526 = hcSky;
let _e527 = hcKey;
let _e530 = (mix(vec3<f32>(0.3f, 0.3f, 0.29f), vec3<f32>(0.09f, 0.1f, 0.12f), vec3(smoothstep(-0.5f, 0.7f, _e522))) * (_e526 + (_e527 * 0.35f)));
let _e533 = given.uOwn[6i];
let _e535 = max(-(_e533), 0f);
let _e536 = (_e535 > 0f);
phi_6488_ = _e530;
if _e536 {
let _e537 = hcSky;
let _e538 = hcNight;
let _e542 = hcKey;
phi_6488_ = mix(_e530, ((_e537 * (1.6f + (0.5f * _e538))) + (_e542 * 0.14f)), vec3(_e535));
}
let _e548 = phi_6488_;
let _e549 = ((-0.075f - _e518) < 0f);
if _e549 {
hcRd[1u] = -0.075f;
hcK = 13.333333f;
}
let _e551 = hcRo[1u];
let _e553 = hcRd[1u];
let _e554 = (-(_e551) / _e553);
let _e555 = hcRo;
let _e557 = hcRd;
let _e560 = (_e555.xz + (_e557.xz * _e554));
q_8 = _e560;
let _e570 = hcPx;
hcPx = (_e570 + (((0.006f + (0.003f * _e504)) * abs((1f - (6.2f / _e554)))) * select(0.2f, 1f, (_e554 > 6.2f))));
let _e572 = hcPx;
let _e573 = (_e572 * _e554);
let _e576 = given.uOwn[1i];
let _e580 = exp2((_e576 * select(0.5f, 0.75f, (_e576 < 0f))));
let _e583 = given.uOwn[5i];
let _e584 = (_e583 < 0f);
let _e588 = (0.23f * (1f + (select(1.7f, 0.82f, _e584) * _e583)));
let _e592 = (0.5f * (1f + (select(0.35f, 0.7f, _e584) * _e583)));
let _e593 = hcK;
let _e594 = hcK;
let _e601 = hcU;
near = (_e560 - (_e601 * ((_e588 * sqrt(max(((_e593 * _e594) - 1f), 0f))) / _e580)));
let _e605 = near[1u];
let _e612 = q_8[1u];
let _e622 = hcU[0u];
let _e624 = (abs(_e622) > 0.55f);
phi_6450_ = vec3<f32>(0f, 0f, 0f);
phi_6424_ = 1f;
phi_6421_ = 0i;
loop {
let _e626 = phi_6450_;
let _e628 = phi_6424_;
let _e630 = phi_6421_;
local_22 = _e628;
local_23 = _e626;
local_24 = _e628;
local_25 = _e626;
if (_e630 < 12i) {
let _e632 = (_e630 == 0i);
let _e634 = f32((_e630 - 1i));
let _e638 = (_e634 - (floor((_e634 / 2f)) * 2f));
if _e624 {
phi_6422_ = floor((0.5f * _e634));
} else {
phi_6422_ = _e634;
}
let _e642 = phi_6422_;
let _e643 = (max(floor((((_e605 * _e580) - 0.43f) * 1.1111112f)), 0f) + _e642);
let _e646 = (((_e643 + 0.5f) * 0.9f) / _e580);
param_231 = _e643;
let _e647 = hcOdd_f((&param_231));
let _e648 = !(_e632);
phi_2759_ = _e648;
if _e648 {
phi_2759_ = ((_e643 > min(floor((((_e612 * _e580) + 0.43f) * 1.1111112f)), floor((_e580 * 18.88889f)))) || (_e628 < 0.01f));
}
let _e653 = phi_2759_;
if _e653 {
break;
}
let _e655 = q_8[0u];
let _e656 = near[1u];
let _e657 = q_8[1u];
let _e658 = near[1u];
let _e662 = q_8[1u];
let _e664 = hcU[0u];
let _e667 = hcU[1u];
let _e672 = (((_e655 + (((clamp(_e646, _e656, max(_e657, (_e658 + 0.0001f))) - _e662) * _e664) / max(_e667, 0.2f))) * _e580) + _e647);
if _e624 {
let _e675 = hcU[0u];
if (_e675 > 0f) {
phi_6425_ = _e638;
} else {
phi_6425_ = (1f - _e638);
}
let _e679 = phi_6425_;
phi_6426_ = (floor((_e672 - 0.5f)) + _e679);
} else {
phi_6426_ = floor(_e672);
}
let _e683 = phi_6426_;
if _e632 {
phi_6427_ = vec2<f32>(2.6f, 2.75f);
} else {
phi_6427_ = vec2<f32>((((_e683 + 0.5f) - _e647) / _e580), _e646);
}
let _e689 = phi_6427_;
if _e632 {
phi_6428_ = (1f - _e535);
} else {
param_232 = _e689;
param_233 = _e580;
let _e691 = hcHave_f((&param_232), (&param_233));
phi_6428_ = _e691;
}
let _e693 = phi_6428_;
if _e632 {
phi_6429_ = (1.2f * _e693);
} else {
phi_6429_ = ((0.43f * _e693) / _e580);
}
let _e698 = phi_6429_;
if _e632 {
phi_6431_ = _e592;
} else {
phi_6431_ = (_e588 / _e580);
}
let _e702 = phi_6431_;
if _e632 {
phi_6432_ = 0.8f;
} else {
phi_6432_ = fract((sin(((_e683 * 12.7f) + (_e643 * 41.3f))) * 437.5f));
}
let _e710 = phi_6432_;
param_234 = _e689;
param_235 = max(_e698, 0.004f);
param_236 = _e702;
param_237 = _e710;
param_238 = _e560;
param_239 = _e554;
param_240 = _e632;
let _e711 = hcCompass_f((&param_234), (&param_235), (&param_236), (&param_237), (&param_238), (&param_239), (&param_240));
let _e712 = hcWave;
let _e716 = (_e711 * step((0.05f + (0.4f * _e712)), _e693));
one = _e716;
let _e721 = one[3u];
local_26 = (_e626 + (_e716.xyz * _e628));
local_27 = (_e628 * (1f - _e721));
continue;
} else {
break;
}
continuing {
let _e1018 = local_26;
phi_6450_ = _e1018;
let _e1021 = local_27;
phi_6424_ = _e1021;
phi_6421_ = (_e630 + 1i);
}
}
let _e726 = local_22;
if (_e726 < 0.01f) {
let _e729 = local_23;
return _e729;
}
param_241 = _e560;
param_242 = (0.16f + (0.01f * _e554));
let _e732 = hcSun_f((&param_241), (&param_242));
let _e734 = q_8[0u];
let _e737 = q_8[1u];
let _e742 = q_8[1u];
let _e744 = abs((_e742 - 8.5f));
let _e747 = max(((abs(_e734) - 3.75f) - (0.012f * sin((_e737 * 3f)))), (_e744 - 9.1f));
param_243 = vec2<f32>(1f, 0f);
param_244 = _e573;
let _e748 = hcEdge_f((&param_243), (&param_244));
param_245 = vec2<f32>(0f, 1f);
param_246 = _e573;
let _e750 = hcEdge_f((&param_245), (&param_246));
param_247 = _e747;
param_248 = ((_e748 * 0.7f) + (_e750 * 0.3f));
let _e753 = hcIn_f((&param_247), (&param_248));
param_249 = vec3<f32>(0.86f, 0.79f, 0.65f);
param_250 = vec3<f32>(0.2f, 0.21f, 0.23f);
param_251 = vec3<f32>(0.62f, 0.72f, 0.66f);
let _e754 = hcKind3_f((&param_249), (&param_250), (&param_251));
param_252 = (_e560 * vec2<f32>(2f, 1.3f));
let _e756 = noise_f((&param_252));
param_253 = _e560;
let _e760 = hcUv_f((&param_253));
param_254 = _e760;
let _e761 = hcPiece_f((&param_254));
was_2 = _e761;
let _e762 = _e761.xyz;
let _e764 = given.uEnergy;
let _e768 = was_2[3u];
let _e775 = ((_e754 * (0.97f + (0.05f * _e756))) * mix(vec3<f32>(1f, 1f, 1f), _e762, vec3((((0.35f + (0.4f * _e764)) * _e768) * smoothstep(0f, 0.7f, -(_e747))))));
let _e776 = max(_e533, 0f);
phi_6463_ = _e775;
if (_e776 > 0f) {
param_255 = _e560;
param_256 = _e573;
let _e778 = hcChart_f((&param_255), (&param_256));
phi_6463_ = (_e775 * mix(vec3<f32>(1f, 1f, 1f), _e778, vec3(_e776)));
}
let _e783 = phi_6463_;
if (_e753 > 0.99f) {
phi_6461_ = vec3<f32>(0f, 0f, 0f);
} else {
param_257 = _e560;
param_258 = _e573;
let _e785 = hcCloth_f((&param_257), (&param_258));
let _e786 = max(_e747, 0f);
let _e791 = q_8[0u];
phi_6461_ = (_e785 * (1f - ((0.5f * exp((_e786 * -9f))) * step(0f, _e791))));
}
let _e797 = phi_6461_;
phi_6473_ = _e783;
phi_6470_ = _e797;
if _e536 {
param_259 = _e560;
param_260 = _e573;
let _e798 = hcDune_f((&param_259), (&param_260));
let _e799 = was_2[3u];
let _e804 = vec3(_e535);
phi_6473_ = mix(_e783, (_e798 * mix(vec3<f32>(1f, 1f, 1f), _e762, vec3((0.3f * _e799)))), _e804);
phi_6470_ = mix(_e797, _e798, _e804);
}
let _e808 = phi_6473_;
let _e810 = phi_6470_;
let _e811 = (_e560 - vec2<f32>(2.6f, 2.75f));
let _e812 = hcAt;
let _e813 = (_e560 - _e812);
let _e814 = hcS;
let _e816 = vec2(_e580);
let _e817 = ((_e814 * _e588) / _e816);
phi_6475_ = vec3<f32>(0f, 0f, 0f);
phi_6467_ = 0f;
phi_6465_ = 0f;
if ((_e753 + _e535) > 0f) {
phi_6476_ = vec3<f32>(0f, 0f, 0f);
phi_6468_ = 0f;
phi_6466_ = 0f;
phi_6464_ = 0i;
loop {
let _e821 = phi_6476_;
let _e823 = phi_6468_;
let _e825 = phi_6466_;
let _e827 = phi_6464_;
local_31 = _e821;
local_32 = _e823;
local_33 = _e825;
if (_e827 < select(2i, 3i, _e536)) {
if (_e827 == 0i) {
phi_6518_ = 0f;
} else {
phi_6518_ = select(1.3f, 0.85f, (_e827 == 1i));
}
let _e834 = phi_6518_;
at_1 = ((_e560 - (_e817 * _e834)) * _e580);
let _e839 = at_1[1u];
let _e841 = floor((_e839 * 1.1111112f));
param_261 = _e841;
let _e842 = hcOdd_f((&param_261));
let _e844 = at_1[0u];
let _e852 = (vec2<f32>(((floor((_e844 + _e842)) - _e842) + 0.5f), ((_e841 + 0.5f) * 0.9f)) / _e816);
param_262 = _e852;
param_263 = _e580;
let _e853 = hcHave_f((&param_262), (&param_263));
let _e854 = (_e560 - _e852);
let _e858 = max(((length(_e854) * _e580) - 0.43f), 0f);
param_264 = _e854;
param_265 = _e817;
let _e859 = hcSeg_f((&param_264), (&param_265));
param_266 = ((_e859 * _e580) - (0.43f * _e853));
param_267 = ((0.06f + (0.1f * _e858)) + _e573);
let _e866 = hcIn_f((&param_266), (&param_267));
let _e875 = given.uOwn[7i];
local_29 = max(_e823, (_e853 * exp((-9f * _e858))));
local_30 = max(_e825, (_e853 * _e866));
phi_6530_ = _e821;
if (max(_e875, 0f) > 0f) {
let _e878 = at_1[0u];
let _e888 = floor((3.999f * fract((sin(((floor((_e878 + _e842)) * 12.7f) + (_e841 * 41.3f))) * 437.5f))));
param_268 = _e888;
let _e892 = hcTint_f((&param_268));
param_269 = _e888;
let _e894 = hcLoud_f((&param_269));
phi_6530_ = (_e821 + ((_e892 * (_e853 * exp((-3.5f * _e858)))) * (0.08f + (0.3f * clamp(_e894, 0f, 1f)))));
}
let _e901 = phi_6530_;
local_28 = _e901;
continue;
} else {
break;
}
continuing {
let _e1040 = local_28;
phi_6476_ = _e1040;
let _e1043 = local_29;
phi_6468_ = _e1043;
let _e1046 = local_30;
phi_6466_ = _e1046;
phi_6464_ = (_e827 + 1i);
}
}
let _e1052 = local_31;
phi_6475_ = _e1052;
let _e1055 = local_32;
phi_6467_ = _e1055;
let _e1058 = local_33;
phi_6465_ = _e1058;
}
let _e904 = phi_6475_;
let _e906 = phi_6467_;
let _e908 = phi_6465_;
let _e909 = hcS;
param_270 = _e811;
param_271 = (_e909 * _e592);
let _e911 = hcSeg_f((&param_270), (&param_271));
param_272 = (_e911 - 1.2f);
param_273 = 0.13f;
let _e913 = hcIn_f((&param_272), (&param_273));
let _e914 = (1f - _e535);
let _e919 = max((length(_e811) - 1.2f), 0f);
let _e927 = hcSky;
let _e931 = hcKey;
let _e937 = (mix(_e810, _e808, vec3(_e753)) * ((_e927 * (1f - (0.5f * max(_e906, (exp((_e919 * -5f)) * _e914))))) + ((_e931 * _e732) * (1f - (0.94f * max(_e908, (_e913 * _e914)))))));
let _e940 = given.uOwn[7i];
let _e941 = max(_e940, 0f);
phi_6477_ = _e937;
if (_e941 > 0f) {
phi_6477_ = (_e937 + ((_e904 * _e941) * _e808));
}
let _e947 = phi_6477_;
let _e949 = max(-(_e940), 0f);
phi_6478_ = _e947;
if (_e949 > 0f) {
let _e953 = given.uKind[4i];
let _e958 = given.uHits;
param_274 = (((length(_e813) - 0.7f) - ((1f - _e958) * 5f)) * 1.4f);
let _e966 = hcBell_f((&param_274));
phi_6478_ = (_e947 * (vec3<f32>(1f, 1f, 1f) + (((((_e953 * 0.5f) + vec3<f32>(0.15f, 0.15f, 0.15f)) * _e949) * _e958) * _e966)));
}
let _e971 = phi_6478_;
let _e972 = dot(_e813, _e813);
let _e978 = given.uMic;
let _e982 = given.uPhrase;
let _e987 = given.uKind[3i];
let _e998 = (_e971 * (vec3<f32>(1f, 1f, 1f) + ((((_e987 + vec3<f32>(0.3f, 0.3f, 0.3f)) * ((0.1f + (0.25f * _e978)) * (0.3f + _e982))) + vec3(((0.5f * dot(_e813, vec2<f32>(-0.8f, 0.5f))) * (0.4f + _e732)))) * (_e753 * exp((_e972 * -1.2f))))));
phi_6499_ = _e998;
if _e549 {
phi_6499_ = mix(_e998, _e548, vec3(smoothstep(0f, 0.07f, (_e518 - -0.075f))));
}
let _e1004 = phi_6499_;
let _e1010 = local_24;
let _e1013 = local_25;
return (_e1013 + (mix(_e1004, _e548, vec3((0.85f * smoothstep(15f, 34f, _e554)))) * _e1010));
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_275: vec2<f32>;
var param_276: vec2<f32>;
var param_277: vec3<f32>;
var phi_7116_: vec3<f32>;
let _e431 = given.uOwn[0i];
hcNight = max(-(_e431), 0f);
hcEve = max(_e431, 0f);
let _e437 = given.uOwn[3i];
hcIron = max(-(_e437), 0f);
hcPale = max(_e437, 0f);
let _e443 = given.uOwn[2i];
hcHigh = max(-(_e443), 0f);
hcFlat = max(_e443, 0f);
let _e449 = given.uOwn[4i];
hcStar = max(-(_e449), 0f);
hcWave = max(_e449, 0f);
let _e453 = hcNight;
let _e456 = hcEve;
let _e460 = given.uLevel;
hcKey = (mix(mix(vec3<f32>(2.5f, 2.1f, 1.5f), vec3<f32>(1.7f, 1.05f, 0.5f), vec3(_e453)), vec3<f32>(2.3f, 1.15f, 0.42f), vec3(_e456)) * (0.95f + (0.15f * _e460)));
let _e464 = hcNight;
let _e467 = hcEve;
hcSky = mix(mix(vec3<f32>(0.21f, 0.26f, 0.33f), vec3<f32>(0.035f, 0.05f, 0.09f), vec3(_e464)), vec3<f32>(0.3f, 0.24f, 0.36f), vec3(_e467));
let _e472 = given.uOwn[7i];
let _e473 = max(_e472, 0f);
if (_e473 > 0f) {
let _e476 = hcNight;
let _e479 = hcKey;
hcKey = (_e479 * (1f - ((0.75f * _e473) * _e476)));
}
let _e482 = given.uVar;
if (_e482 < 0.5f) {
let _e484 = (*p_7);
param_275 = _e484;
let _e485 = hcTable_f((&param_275));
phi_7116_ = _e485;
} else {
let _e486 = (*p_7);
param_276 = _e486;
let _e487 = hcBasin_f((&param_276));
phi_7116_ = _e487;
}
let _e489 = phi_7116_;
param_277 = (_e489 * 1.15f);
let _e491 = screenOf_f((&param_277));
return _e491;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_278: f32;
var phi_7117_: f32;
let _e429 = given.uStand[0u];
param_278 = _e429;
let _e430 = rot_f((&param_278));
let _e431 = (*p_8);
(*p_8) = (_e430 * _e431);
let _e435 = given.uBend[0u];
if (_e435 > 1.5f) {
let _e437 = (6.2831855f / _e435);
let _e438 = (*p_8);
let _e439 = length(_e438);
if (_e439 > 0.00001f) {
let _e442 = (*p_8)[1u];
let _e444 = (*p_8)[0u];
phi_7117_ = atan2(_e442, _e444);
} else {
phi_7117_ = 0f;
}
let _e447 = phi_7117_;
let _e454 = abs(((_e447 - (floor((_e447 / _e437)) * _e437)) - (3.1415927f / _e435)));
(*p_8) = (vec2<f32>(cos(_e454), sin(_e454)) * _e439);
}
let _e461 = given.uBend[1u];
let _e463 = (*p_8);
let _e464 = (*p_8);
let _e469 = (*p_8);
(*p_8) = (_e469 * max(0.2f, (1f + ((0.55f * _e461) * dot(_e463, _e464)))));
let _e473 = given.uBend[2u];
let _e476 = (*p_8)[1u];
let _e479 = given.uTime;
let _e483 = (*p_8)[1u];
let _e491 = (*p_8)[0u];
let _e496 = (*p_8)[0u];
let _e505 = (*p_8);
(*p_8) = (_e505 + (vec2<f32>((sin(((_e476 * 9f) + (_e479 * 0.53f))) + (0.6f * sin(((_e483 * 21f) - (_e479 * 0.71f))))), (sin(((_e491 * 8f) - (_e479 * 0.47f))) + (0.6f * sin(((_e496 * 19f) + (_e479 * 0.67f)))))) * (0.02f * _e473)));
let _e507 = (*p_8);
let _e510 = given.uStand[3u];
let _e514 = given.uStand;
return ((_e507 / vec2(_e510)) + _e514.yz);
}
fn main_1() {
var param_279: vec2<f32>;
var param_280: vec2<f32>;
var param_281: vec3<f32>;
var param_282: vec2<f32>;
var param_283: vec3<f32>;
var param_284: f32;
var param_285: vec3<f32>;
var param_286: vec2<f32>;
var phi_6405_: vec2<f32>;
var phi_6406_: vec3<f32>;
let _e434 = gl_FragCoord_1[0u];
let _e437 = given.uRes[1u];
let _e439 = gl_FragCoord_1[1u];
let _e441 = gl_FragCoord_1;
let _e446 = vec4<f32>(_e434, (_e437 - _e439), _e441.z, _e441.w).xy;
let _e448 = given.uRes;
let _e452 = ((_e446 - (_e448 * 0.5f)) / vec2(_e437));
let _e454 = given.uSize;
let _e457 = (_e452 / vec2((0.5f + _e454)));
let _e459 = given.uWorld;
let _e460 = (_e459 > 0.5f);
phi_6405_ = _e457;
if _e460 {
param_279 = _e457;
let _e461 = worldStand_f((&param_279));
phi_6405_ = _e461;
}
let _e463 = phi_6405_;
param_280 = _e463;
let _e464 = render_f((&param_280));
let _e465 = max(_e464, vec3<f32>(0f, 0f, 0f));
phi_6406_ = _e465;
if _e460 {
param_281 = _e465;
param_282 = _e452;
let _e466 = worldColour_f((&param_281), (&param_282));
phi_6406_ = _e466;
}
let _e468 = phi_6406_;
param_283 = _e468;
let _e470 = given.uHue;
param_284 = _e470;
let _e471 = hueShift_f((&param_283), (&param_284));
param_285 = _e471;
let _e472 = grade_f((&param_285));
let _e474 = given.uTime;
param_286 = (_e446 + vec2((fract(_e474) * 91.7f)));
let _e479 = hash21_f((&param_286));
let _e484 = clamp((_e472 + vec3(((_e479 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e484.x, _e484.y, _e484.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
