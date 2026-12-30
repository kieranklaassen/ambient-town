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
var<private> hiDay: f32;
var<private> hiNight: f32;
var<private> hiJag: f32;
var<private> hiFlat: f32;
var<private> hiPaint: f32;
var<private> hiLine: f32;
var<private> hiPool: f32;
var<private> hiSea: f32;
var<private> hiHigh: f32;
var<private> hiLow: f32;
var<private> hiGrow: f32;
var<private> hiSnow: f32;
var<private> hiDisc: f32;
var<private> hiLid: f32;
var<private> hiStep: f32;
var<private> hiUp: f32;
var<private> hiMany: f32;
var<private> hiZ: f32;
var<private> hiK: f32;
var<private> hiBush: f32;
var<private> hiS: vec2<f32>;
var<private> hiPile: f32;
var<private> hiHi: f32;
var<private> hiWater: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e467 = (*p);
(*p) = fract((_e467 * vec2<f32>(105.354f, 406.228f)));
let _e470 = (*p);
let _e471 = (*p);
let _e474 = (*p);
(*p) = (_e474 + vec2(dot(_e470, (_e471 + vec2<f32>(47.04f, 47.04f)))));
let _e478 = (*p)[0u];
let _e480 = (*p)[1u];
return fract((_e478 * _e480));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e467 = (*c);
let _e475 = (*c)[2u];
let _e479 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e467.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e479)) * _e475);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e469 = (*c_1);
let _e474 = (*c_1);
let _e480 = (*c_1)[2u];
let _e482 = (*c_1)[1u];
let _e485 = mix(vec4<f32>(_e469.z, _e469.y, -1f, 0.6666667f), vec4<f32>(_e474.y, _e474.z, 0f, -0.33333334f), vec4(step(_e480, _e482)));
q = _e485;
let _e488 = (*c_1)[0u];
let _e493 = (*c_1)[0u];
let _e498 = q[0u];
let _e499 = (*c_1)[0u];
r = mix(vec4<f32>(_e485.x, _e485.y, _e485.w, _e488), vec4<f32>(_e493, _e485.y, _e485.z, _e485.x), vec4(step(_e498, _e499)));
let _e504 = r[0u];
let _e506 = r[3u];
let _e508 = r[1u];
let _e510 = (_e504 - min(_e506, _e508));
let _e512 = r[2u];
let _e513 = r[3u];
let _e514 = r[1u];
let _e521 = r[0u];
let _e524 = r[0u];
return vec3<f32>(abs((_e512 + ((_e513 - _e514) / ((6f * _e510) + 0.000001f)))), (_e510 / (_e521 + 0.000001f)), _e524);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6192_: bool;
let _e471 = given.uCalm;
let _e472 = (_e471 <= 0f);
phi_6192_ = _e472;
if _e472 {
let _e474 = given.uPull;
phi_6192_ = (_e474 <= 0f);
}
let _e477 = phi_6192_;
if _e477 {
let _e478 = (*c_2);
return _e478;
}
let _e479 = (*c_2);
param = _e479;
let _e480 = gradeToHsv_f((&param));
h = _e480;
let _e482 = given.uArcMid;
let _e484 = given.uArcWide;
let _e486 = h[0u];
let _e494 = h[1u];
let _e497 = h[2u];
param_1 = vec3<f32>(fract((_e482 + (_e484 * sin((6.2831855f * (_e486 - 0.32f)))))), (_e494 * 0.9f), _e497);
let _e499 = gradeToRgb_f((&param_1));
let _e500 = (*c_2);
let _e502 = given.uPull;
(*c_2) = mix(_e500, _e499, vec3(_e502));
let _e505 = (*c_2);
let _e507 = (*c_2);
(*c_2) = mix(_e507, vec3(dot(_e505, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e471));
let _e511 = min(_e471, 0.5f);
let _e512 = (*c_2);
return ((_e512 * (1f - (0.2f * _e511))) + vec3((0.024f * _e511)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e468 = (*turn);
let _e469 = (_e468 * 6.2831855f);
let _e470 = cos(_e469);
let _e471 = (*c_3);
let _e473 = (*c_3);
let _e478 = (*c_3);
return (((_e471 * _e470) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e473) * sin(_e469))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e478)) * (1f - _e470)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e467 = (*c_4);
return dot(_e467, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6783_: f32;
var phi_6784_: vec3<f32>;
var phi_6785_: f32;
let _e471 = (*c_5);
let _e475 = given.uTouch[0u];
(*c_5) = (min(_e471, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e475)));
let _e479 = (*c_5);
let _e482 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e479, vec3((1f + (select(1.1f, 0.7f, (_e482 < 0f)) * _e482)))), vec3<f32>(0f, 0f, 0f));
let _e490 = (*c_5);
param_2 = _e490;
let _e491 = worldLight_f((&param_2));
let _e494 = given.uTouch[3u];
phi_6783_ = _e491;
if (_e494 > 0f) {
let _e496 = (*c_5);
(*c_5) = max((_e496 + vec3((_e494 * (1f - (2f * min(_e491, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e504 = (*c_5);
param_3 = _e504;
let _e505 = worldLight_f((&param_3));
phi_6783_ = _e505;
}
let _e507 = phi_6783_;
let _e509 = given.uToned;
if (_e509 > 0f) {
let _e511 = clamp(_e507, 0f, 1f);
if (_e511 < 0.5f) {
let _e515 = given.uTones[0i];
let _e518 = given.uTones[1i];
phi_6784_ = mix(_e515, _e518, vec3(smoothstep(0f, 0.5f, _e511)));
} else {
let _e524 = given.uTones[1i];
let _e527 = given.uTones[2i];
phi_6784_ = mix(_e524, _e527, vec3(smoothstep(0.5f, 1f, _e511)));
}
let _e532 = phi_6784_;
let _e533 = (*c_5);
(*c_5) = mix(_e533, _e532, vec3(_e509));
}
let _e536 = (*c_5);
param_4 = _e536;
let _e537 = worldLight_f((&param_4));
let _e539 = (*c_5);
let _e542 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e537), _e539, vec3((1f + (select(1.2f, 1f, (_e542 < 0f)) * _e542)))), vec3<f32>(0f, 0f, 0f));
let _e552 = given.uMist[3u];
if (_e552 > 0f) {
let _e555 = (*p_1)[1u];
let _e557 = clamp((0.5f + _e555), 0f, 1f);
let _e559 = given.uMistFrom;
if (_e559 < 0f) {
phi_6785_ = mix(1f, (1f - _e557), -(_e559));
} else {
phi_6785_ = mix(1f, _e557, _e559);
}
let _e566 = phi_6785_;
let _e567 = (*c_5);
let _e569 = given.uMist;
(*c_5) = mix(_e567, _e569.xyz, vec3(clamp((_e552 * mix(1f, (1.4f * _e566), abs(_e559))), 0f, 1f)));
}
let _e578 = (*c_5);
let _e580 = given.uEdge;
let _e581 = (*p_1);
return (_e578 * (1f - (_e580 * smoothstep(0.3f, 1.05f, length((_e581 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e467 = (*light);
(*light) = max(_e467, vec3<f32>(0f, 0f, 0f));
let _e469 = (*light);
let _e470 = (*light);
let _e474 = (*light);
(*light) = ((_e469 * (vec3<f32>(1f, 1f, 1f) + (_e470 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e474));
let _e477 = (*light);
return pow(_e477, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hiSq_f(x: ptr<function, f32>) -> f32 {
let _e467 = (*x);
let _e468 = (*x);
return (_e467 * _e468);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_351_: bool;
var phi_358_: bool;
var phi_365_: bool;
let _e468 = (*uv)[0u];
let _e469 = (_e468 < 0f);
phi_351_ = _e469;
if !(_e469) {
let _e471 = (*uv)[0u];
phi_351_ = (_e471 > 1f);
}
let _e474 = phi_351_;
phi_358_ = _e474;
if !(_e474) {
let _e477 = (*uv)[1u];
phi_358_ = (_e477 < 0f);
}
let _e480 = phi_358_;
phi_365_ = _e480;
if !(_e480) {
let _e483 = (*uv)[1u];
phi_365_ = (_e483 > 1f);
}
let _e486 = phi_365_;
if _e486 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e487 = (*uv);
let _e488 = textureSample(uMapT, uMapS, _e487);
return _e488;
}
fn hiInk_f() -> vec3<f32> {
let _e466 = hiDay;
return mix(vec3<f32>(0.75f, 0.68f, 0.56f), vec3<f32>(0.02f, 0.025f, 0.04f), vec3(smoothstep(0f, 0.7f, _e466)));
}
fn hiSin_f(x_1: ptr<function, f32>) -> f32 {
let _e467 = (*x_1);
(*x_1) = (abs((fract((_e467 * 0.159155f)) - 0.5f)) * 2f);
let _e473 = (*x_1);
let _e475 = (*x_1);
let _e477 = (*x_1);
return (1f - (((2f * _e473) * _e475) * (3f - (2f * _e477))));
}
fn hiPaper_f() -> vec3<f32> {
let _e466 = hiDay;
let _e470 = hiNight;
return (mix(vec3<f32>(0.012f, 0.02f, 0.036f), vec3<f32>(1.9f, 1.72f, 1.4f), vec3(smoothstep(0f, 0.7f, _e466))) * (1f - (0.6f * _e470)));
}
fn hiHour_f(dawn: ptr<function, vec3<f32>>, day: ptr<function, vec3<f32>>, night: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e469 = (*dawn);
let _e470 = (*day);
let _e471 = hiDay;
let _e474 = (*night);
let _e475 = hiNight;
return mix(mix(_e469, _e470, vec3(_e471)), _e474, vec3(_e475));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e472 = (*p_2);
let _e473 = floor(_e472);
let _e474 = (*p_2);
let _e475 = fract(_e474);
f = ((_e475 * _e475) * (vec2<f32>(3f, 3f) - (_e475 * 2f)));
param_5 = _e473;
let _e480 = hash21_f((&param_5));
param_6 = (_e473 + vec2<f32>(1f, 0f));
let _e482 = hash21_f((&param_6));
let _e484 = f[0u];
param_7 = (_e473 + vec2<f32>(0f, 1f));
let _e487 = hash21_f((&param_7));
param_8 = (_e473 + vec2<f32>(1f, 1f));
let _e489 = hash21_f((&param_8));
let _e490 = f[0u];
let _e493 = f[1u];
return mix(mix(_e480, _e482, _e484), mix(_e487, _e489, _e490), _e493);
}
fn hiDiscOn_f(col: ptr<function, vec3<f32>>, o: ptr<function, vec2<f32>>, lvl: ptr<function, f32>) -> vec3<f32> {
var param_9: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec2<f32>;
let _e473 = (*o);
let _e474 = (*o);
let _e475 = dot(_e473, _e474);
if (_e475 > 1.1f) {
let _e477 = (*col);
return _e477;
}
param_9 = vec3<f32>(1f, 0.85f, 0.6f);
param_10 = vec3<f32>(1f, 0.95f, 0.85f);
param_11 = vec3<f32>(0.4f, 0.43f, 0.45f);
let _e478 = hiHour_f((&param_9), (&param_10), (&param_11));
let _e481 = given.uKind[4i];
let _e485 = (*lvl);
let _e490 = (*o)[1u];
let _e497 = (*col);
let _e499 = (*o);
param_12 = ((_e499 * vec2<f32>(1.5f, 5f)) + vec2<f32>(3f, 3f));
let _e502 = noise_f((&param_12));
let _e508 = hiDisc;
let _e510 = hiLid;
return mix(_e497, (((((mix(_e478, ((_e481 * _e481) * 1.5f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (0.75f + (0.5f * _e485))) * mix(0.5f, 1.3f, smoothstep(-1f, 0.7f, _e490))) * (1f - (0.35f * _e475))) * 1.5f) * (0.88f + (0.24f * _e502))), vec3(((smoothstep(1.02f, 0.98f, sqrt(_e475)) * _e508) * (1f - _e510))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e467 = (*a);
let _e468 = cos(_e467);
let _e469 = (*a);
let _e470 = sin(_e469);
return mat2x2<f32>(vec2<f32>(_e468, -(_e470)), vec2<f32>(_e470, _e468));
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_13: vec2<f32>;
var param_14: f32;
var phi_6363_: f32;
var phi_6362_: f32;
var phi_6361_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_6363_ = 0.5f;
phi_6362_ = 0f;
phi_6361_ = 0i;
loop {
let _e470 = phi_6363_;
let _e472 = phi_6362_;
let _e474 = phi_6361_;
local = _e472;
if (_e474 < 5i) {
let _e476 = (*p_3);
param_13 = _e476;
let _e477 = noise_f((&param_13));
param_14 = 0.5f;
let _e480 = rot_f((&param_14));
let _e481 = (*p_3);
(*p_3) = (((_e480 * _e481) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e470 * 0.5f);
local_2 = (_e472 + (_e470 * _e477));
continue;
} else {
break;
}
continuing {
let _e491 = local_1;
phi_6363_ = _e491;
let _e494 = local_2;
phi_6362_ = _e494;
phi_6361_ = (_e474 + 1i);
}
}
let _e488 = local;
return _e488;
}
fn hiStars_f(q_1: ptr<function, vec2<f32>>) -> f32 {
var param_15: f32;
var h_1: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var phi_6370_: f32;
var phi_6369_: i32;
var local_3: f32;
var local_4: f32;
phi_6370_ = 0f;
phi_6369_ = 0i;
loop {
let _e474 = phi_6370_;
let _e476 = phi_6369_;
local_3 = _e474;
if (_e476 < 2i) {
let _e479 = select(43f, 19f, (_e476 == 0i));
param_15 = 0.4f;
let _e480 = rot_f((&param_15));
let _e481 = (*q_1);
let _e483 = ((_e480 * _e481) * _e479);
let _e484 = floor(_e483);
param_16 = (_e484 + vec2<f32>(3.7f, 3.7f));
let _e486 = hash21_f((&param_16));
param_17 = (_e484.yx + vec2<f32>(51.3f, 51.3f));
let _e489 = hash21_f((&param_17));
let _e490 = vec2<f32>(_e486, _e489);
h_1 = _e490;
let _e498 = given.uRes[1u];
let _e501 = h_1[0u];
let _e504 = h_1[1u];
let _e507 = fract(((_e501 * 91.7f) + (_e504 * 37.3f)));
let _e509 = (_e507 - 0.75f);
param_18 = _e509;
let _e515 = hiSq_f((&param_18));
let _e520 = given.uTime;
let _e521 = h_1[0u];
let _e524 = h_1[1u];
param_19 = ((_e520 * (0.4f + _e521)) + (_e524 * 40f));
let _e527 = hiSin_f((&param_19));
local_4 = (_e474 + (((step(0.75f, _e507) * smoothstep(((0.02f + (0.07f * _e509)) + (_e479 / _e498)), 0f, length((((_e483 - _e484) - vec2<f32>(0.2f, 0.2f)) - (_e490 * 0.6f))))) * (0.25f + (9f * _e515))) * (0.8f + (0.2f * _e527))));
continue;
} else {
break;
}
continuing {
let _e537 = local_4;
phi_6370_ = _e537;
phi_6369_ = (_e476 + 1i);
}
}
let _e534 = local_3;
return _e534;
}
fn hiSky_f(col_1: ptr<function, vec3<f32>>, y: ptr<function, f32>, lvl_1: ptr<function, f32>) -> vec3<f32> {
var param_20: vec3<f32>;
var param_21: vec3<f32>;
var param_22: vec3<f32>;
let _e474 = given.uOwn[0i];
if (_e474 != 0f) {
let _e478 = given.uKind[1i];
let _e484 = (*col_1);
let _e485 = (*y);
let _e489 = hiDay;
(*col_1) = mix(_e484, mix(mix(vec3<f32>(0.95f, 0.9f, 0.8f), (_e478 + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3<f32>(0.3f, 0.3f, 0.3f)), mix(vec3<f32>(0.07f, 0.17f, 0.34f), ((_e478 * _e478) * 0.5f), vec3<f32>(0.4f, 0.4f, 0.4f)), vec3(smoothstep(-0.02f, 0.42f, _e485))), vec3(_e489));
let _e492 = (*col_1);
let _e493 = (*y);
let _e497 = hiNight;
(*col_1) = mix(_e492, mix(vec3<f32>(0.035f, 0.055f, 0.1f), vec3<f32>(0.003f, 0.006f, 0.016f), vec3(smoothstep(-0.02f, 0.4f, _e493))), vec3(_e497));
}
let _e500 = hiLid;
if (_e500 > 0f) {
let _e502 = (*col_1);
param_20 = vec3<f32>(0.16f, 0.13f, 0.15f);
param_21 = vec3<f32>(0.75f, 0.8f, 0.84f);
param_22 = vec3<f32>(0.03f, 0.04f, 0.06f);
let _e503 = hiHour_f((&param_20), (&param_21), (&param_22));
let _e504 = (*y);
let _e508 = (*lvl_1);
let _e512 = hiLid;
(*col_1) = mix(_e502, ((_e503 * mix(1.25f, 0.5f, smoothstep(0f, 0.42f, _e504))) * (0.75f + (0.5f * _e508))), vec3(_e512));
}
let _e515 = (*col_1);
return _e515;
}
fn hiDuneSky_f(rd: ptr<function, vec3<f32>>, L: ptr<function, vec3<f32>>, lvl_2: ptr<function, f32>) -> vec3<f32> {
var param_23: vec3<f32>;
var param_24: f32;
var param_25: f32;
var param_26: vec3<f32>;
var param_27: vec3<f32>;
var param_28: vec3<f32>;
let _e476 = (*rd)[1u];
let _e477 = max(_e476, 0f);
let _e486 = (*rd)[0u];
let _e488 = (*rd)[2u];
let _e491 = (*L);
let _e493 = clamp(dot(normalize(vec3<f32>(_e486, _e477, _e488)), _e491), 0f, 1f);
let _e494 = (_e493 * _e493);
let _e495 = (_e494 * _e494);
param_23 = mix(mix(vec3<f32>(0.36f, 0.12f, 0.07f), vec3<f32>(0.08f, 0.035f, 0.1f), vec3(clamp((_e477 * 4.5f), 0f, 1f))), vec3<f32>(0.003f, 0.008f, 0.032f), vec3(smoothstep(0.03f, 0.34f, _e477)));
param_24 = _e477;
let _e506 = (*lvl_2);
param_25 = _e506;
let _e507 = hiSky_f((&param_23), (&param_24), (&param_25));
param_26 = vec3<f32>(1f, 0.4f, 0.1f);
param_27 = vec3<f32>(0.6f, 0.5f, 0.35f);
param_28 = vec3<f32>(0.06f, 0.09f, 0.16f);
let _e508 = hiHour_f((&param_26), (&param_27), (&param_28));
let _e509 = (*lvl_2);
let _e514 = hiLid;
return (_e507 + (((_e508 * (0.2f + (0.6f * _e509))) * ((_e495 / (1f + ((40f * _e477) * _e477))) + (((((0.7f * _e495) * _e495) * _e495) * _e495) * _e495))) * (1f - _e514)));
}
fn hiLv_f(k: ptr<function, i32>) -> f32 {
var phi_6364_: f32;
var phi_6365_: f32;
var phi_6366_: f32;
var phi_6367_: f32;
let _e467 = (*k);
if (_e467 == 0i) {
let _e470 = given.uDrone;
phi_6367_ = _e470;
} else {
let _e471 = (*k);
if (_e471 == 1i) {
let _e474 = given.uPad;
phi_6366_ = _e474;
} else {
let _e475 = (*k);
if (_e475 == 2i) {
let _e478 = given.uTexture;
phi_6365_ = _e478;
} else {
let _e479 = (*k);
if (_e479 == 3i) {
let _e482 = given.uPhrase;
phi_6364_ = _e482;
} else {
let _e484 = given.uHits;
phi_6364_ = _e484;
}
let _e486 = phi_6364_;
phi_6365_ = _e486;
}
let _e488 = phi_6365_;
phi_6366_ = _e488;
}
let _e490 = phi_6366_;
phi_6367_ = _e490;
}
let _e492 = phi_6367_;
return _e492;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_29: vec2<f32>;
var param_30: vec2<f32>;
let _e469 = (*p_4);
param_29 = _e469;
let _e470 = hash21_f((&param_29));
let _e471 = (*p_4);
param_30 = ((_e471 + vec2(_e470)) + vec2<f32>(17.3f, 17.3f));
let _e475 = hash21_f((&param_30));
return vec2<f32>(_e470, _e475);
}
fn hiH1_f(n: ptr<function, f32>) -> f32 {
let _e467 = (*n);
(*n) = fract((_e467 * 0.1031f));
let _e470 = (*n);
let _e472 = (*n);
(*n) = (_e472 * (_e470 + 33.33f));
let _e474 = (*n);
let _e475 = (*n);
let _e477 = (*n);
(*n) = (_e477 * (_e474 + _e475));
let _e479 = (*n);
return fract(_e479);
}
fn hiN1_f(x_2: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var param_31: f32;
var param_32: f32;
let _e470 = (*seed);
let _e472 = (*x_2);
(*x_2) = (_e472 + (_e470 * 37.7f));
let _e474 = (*x_2);
let _e475 = floor(_e474);
let _e476 = (*x_2);
let _e477 = fract(_e476);
param_31 = _e475;
let _e482 = hiH1_f((&param_31));
param_32 = (_e475 + 1f);
let _e484 = hiH1_f((&param_32));
return mix(_e482, _e484, ((_e477 * _e477) * (3f - (2f * _e477))));
}
fn hiDuneH_f(x_3: ptr<function, vec2<f32>>) -> f32 {
var r_1: vec2<f32>;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var j: vec2<f32>;
var param_41: vec2<f32>;
var phi_6594_: f32;
var phi_6595_: f32;
var phi_6596_: f32;
var phi_6597_: f32;
var phi_6598_: f32;
var phi_6599_: f32;
var phi_6600_: f32;
var phi_6601_: f32;
var phi_6603_: f32;
var phi_6602_: f32;
let _e479 = (*x_3)[1u];
let _e480 = hiZ;
let _e482 = hiMany;
if (_e482 != 0f) {
let _e484 = hiK;
let _e485 = (*x_3);
(*x_3) = (_e485 * _e484);
}
let _e487 = (*x_3);
let _e488 = (mat2x2<f32>(vec2<f32>(0.9553f, -0.2955f), vec2<f32>(0.2955f, 0.9553f)) * _e487);
r_1 = _e488;
let _e490 = r_1[1u];
let _e493 = r_1[0u];
param_33 = (_e493 * 0.1f);
let _e495 = hiSin_f((&param_33));
param_34 = ((_e490 * 0.15f) + (0.9f * _e495));
let _e498 = hiSin_f((&param_34));
let _e500 = r_1[1u];
param_35 = ((_e500 * 0.41f) + 1.7f);
let _e503 = hiSin_f((&param_35));
let _e506 = r_1[0u];
let _e509 = ((_e506 * 0.19f) + (((1.5f * _e498) + (0.6f * _e503)) * 0.3f));
let _e510 = floor(_e509);
let _e511 = (_e509 - _e510);
let _e512 = (_e511 * 1.5151515f);
hiBush = 0f;
if (_e511 < 0.66f) {
phi_6594_ = (_e512 * sqrt(_e512));
} else {
phi_6594_ = ((1f - _e511) * 2.9411764f);
}
let _e519 = phi_6594_;
let _e523 = (_e510 - (5f * floor((_e510 * 0.2f))));
if (_e523 < 0.5f) {
let _e526 = given.uDrone;
phi_6598_ = _e526;
} else {
if (_e523 < 1.5f) {
let _e529 = given.uPad;
phi_6597_ = _e529;
} else {
if (_e523 < 2.5f) {
let _e532 = given.uTexture;
phi_6596_ = _e532;
} else {
if (_e523 < 3.5f) {
let _e535 = given.uPhrase;
phi_6595_ = _e535;
} else {
let _e537 = given.uHits;
phi_6595_ = (0.3f * _e537);
}
let _e540 = phi_6595_;
phi_6596_ = _e540;
}
let _e542 = phi_6596_;
phi_6597_ = _e542;
}
let _e544 = phi_6597_;
phi_6598_ = _e544;
}
let _e546 = phi_6598_;
let _e547 = r_1[1u];
param_36 = (_e547 * 0.11f);
param_37 = _e510;
let _e549 = hiN1_f((&param_36), (&param_37));
let _e553 = ((0.3f + (1.9f * _e549)) + (0.2f * _e546));
hiS = vec2<f32>(_e511, _e523);
hiPile = _e553;
let _e555 = (_e553 * _e519);
let _e556 = hiMany;
phi_6599_ = _e555;
if (_e556 != 0f) {
let _e558 = hiHi;
let _e560 = hiHi;
let _e561 = hiPile;
hiPile = (_e561 * _e560);
phi_6599_ = (_e555 * _e558);
}
let _e564 = phi_6599_;
let _e565 = hiJag;
phi_6600_ = _e564;
if (_e565 > 0f) {
let _e567 = (*x_3);
param_38 = ((_e567 * 0.2f) + vec2<f32>(3f, 3f));
let _e570 = noise_f((&param_38));
let _e574 = (1f - abs(((2f * _e570) - 1f)));
let _e575 = (*x_3);
param_39 = (((_e575 * 0.55f) + vec2((0.8f * _e574))) + vec2<f32>(9f, 9f));
let _e581 = noise_f((&param_39));
let _e585 = (1f - abs(((2f * _e581) - 1f)));
let _e586 = (*x_3);
param_40 = ((_e586 * 1.7f) + vec2(_e585));
let _e590 = noise_f((&param_40));
let _e595 = (2.6f * _e574);
let _e597 = (1.1f * _e585);
let _e604 = hiHi;
let _e609 = hiJag;
let _e611 = hiPile;
let _e612 = hiJag;
hiPile = mix(_e611, -9f, _e612);
phi_6600_ = mix(_e564, ((((_e574 * (_e595 + _e597)) + ((0.28f * (1f - abs(((2f * _e590) - 1f)))) * _e585)) * _e604) * mix(0.3f, 1f, smoothstep(1f, 14f, (_e479 - _e480)))), _e609);
}
let _e615 = phi_6600_;
let _e616 = hiFlat;
phi_6601_ = _e615;
if (_e616 > 0f) {
let _e618 = (_e615 * 3.3333333f);
let _e619 = floor(_e618);
let _e625 = hiFlat;
let _e627 = hiPile;
let _e628 = hiFlat;
hiPile = mix(_e627, -9f, _e628);
phi_6601_ = mix(_e615, (((_e619 + smoothstep(0.72f, 0.98f, (_e618 - _e619))) * 0.3f) + 0.012f), _e625);
}
let _e631 = phi_6601_;
let _e632 = hiGrow;
phi_6602_ = _e631;
if (_e632 > 0f) {
let _e634 = (_e488 * 0.95f);
let _e635 = floor(_e634);
param_41 = (_e635 + vec2<f32>(5f, 5f));
let _e637 = hash22_f((&param_41));
j = _e637;
let _e642 = (((_e634 - _e635) - vec2<f32>(0.5f, 0.5f)) - ((_e637 - vec2<f32>(0.5f, 0.5f)) * 0.3f));
let _e644 = j[0u];
let _e647 = hiGrow;
let _e650 = hiGrow;
let _e654 = j[1u];
let _e657 = (((0.17f + (0.2f * _e644)) * smoothstep(0f, 0.3f, _e647)) * step((1f - (0.9f * _e650)), (_e654 + 0.1f)));
let _e660 = ((_e657 * _e657) - dot(_e642, _e642));
phi_6603_ = _e631;
if (_e660 > 0f) {
hiBush = 1f;
phi_6603_ = (_e631 + ((1.5f * sqrt(_e660)) + 0.06f));
}
let _e667 = phi_6603_;
phi_6602_ = _e667;
}
let _e669 = phi_6602_;
return _e669;
}
fn hiDunes_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var rd_1: vec3<f32>;
var L_1: vec3<f32>;
var param_42: vec2<f32>;
var q_2: vec3<f32>;
var param_43: vec2<f32>;
var param_44: i32;
var q_3: vec3<f32>;
var param_45: vec2<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec3<f32>;
var param_52: vec2<f32>;
var param_53: f32;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: vec3<f32>;
var param_60: vec3<f32>;
var param_61: f32;
var param_62: vec2<f32>;
var s0_: vec2<f32>;
var n_1: vec3<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var rr: vec2<f32>;
var param_65: vec2<f32>;
var param_66: vec2<f32>;
var qs: vec3<f32>;
var param_67: vec2<f32>;
var param_68: i32;
var param_69: vec2<f32>;
var param_70: vec3<f32>;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: vec3<f32>;
var param_74: vec3<f32>;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: vec2<f32>;
var param_82: vec2<f32>;
var param_83: vec2<f32>;
var param_84: vec2<f32>;
var z: vec3<f32>;
var param_85: vec2<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: vec2<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: vec3<f32>;
var param_97: vec3<f32>;
var param_98: vec3<f32>;
var param_99: f32;
var param_100: f32;
var phi_6620_: vec3<f32>;
var phi_6617_: f32;
var phi_6611_: f32;
var phi_6606_: f32;
var phi_6605_: f32;
var phi_6604_: i32;
var phi_6626_: f32;
var phi_6607_: f32;
var phi_6608_: f32;
var phi_6754_: f32;
var phi_6731_: vec3<f32>;
var phi_6625_: f32;
var phi_6623_: f32;
var local_5: f32;
var local_6: f32;
var phi_6775_: f32;
var phi_6641_: f32;
var phi_6630_: i32;
var phi_6780_: f32;
var phi_6777_: f32;
var local_7: f32;
var local_8: f32;
var phi_6642_: f32;
var phi_6640_: f32;
var phi_4372_: bool;
var phi_6632_: vec3<f32>;
var phi_6633_: vec3<f32>;
var phi_6634_: vec3<f32>;
var phi_6721_: vec3<f32>;
var phi_6706_: vec3<f32>;
var phi_6644_: f32;
var phi_6643_: i32;
var local_9: f32;
var phi_6672_: vec3<f32>;
var phi_6667_: f32;
var phi_6662_: f32;
var phi_6649_: vec3<f32>;
var phi_6650_: vec3<f32>;
var phi_6652_: vec3<f32>;
var phi_6668_: vec3<f32>;
var phi_6663_: f32;
var phi_6658_: f32;
var phi_6653_: vec3<f32>;
var phi_6651_: vec3<f32>;
var phi_6698_: vec3<f32>;
var phi_5196_: bool;
var phi_6680_: f32;
var phi_6679_: i32;
var phi_6693_: f32;
var phi_6713_: vec3<f32>;
var phi_6720_: vec3<f32>;
var phi_6716_: f32;
var phi_6771_: vec3<f32>;
var phi_6769_: f32;
var phi_6773_: vec3<f32>;
var phi_6772_: vec3<f32>;
var phi_6774_: vec3<f32>;
var local_10: vec3<f32>;
var local_11: f32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
let _e537 = given.uLevel;
let _e539 = given.uLow;
let _e542 = hiMany;
let _e543 = hiMany;
hiK = exp2((_e542 * select(1.5f, 1.3f, (_e543 > 0f))));
let _e548 = hiMany;
hiHi = exp2((-0.8f * _e548));
let _e552 = given.uTravel;
let _e553 = (_e552 * 0.03f);
hiZ = _e553;
let _e554 = hiPool;
let _e556 = hiHi;
hiWater = (((1.2f * _e554) * _e556) - 0.02f);
ro = vec3<f32>((_e552 * 0.1f), 2.5f, _e553);
let _e561 = hiHigh;
let _e563 = hiHi;
let _e566 = hiHi;
let _e570 = hiGrow;
let _e574 = ro[1u];
ro[1u] = (_e574 + (((5f * _e561) + (select(0.9f, 2.4f, (_e563 > 1f)) * (_e566 - 1f))) + (0.4f * _e570)));
let _e577 = (*p_5)[0u];
let _e579 = (*p_5)[1u];
let _e581 = hiHigh;
let _e584 = hiLow;
let _e588 = normalize(vec3<f32>(_e577, (((_e579 - 0.14f) - (0.4f * _e581)) + (0.3f * _e584)), 1f));
rd_1 = _e588;
L_1 = vec3<f32>(-0.87572926f, 0.22402376f, 0.4276817f);
let _e589 = hiDisc;
if (_e589 > 0f) {
let _e591 = L_1;
let _e592 = hiDisc;
L_1 = normalize(mix(_e591, vec3<f32>(-0.3f, 0.24f, 1f), vec3(_e592)));
}
let _e598 = given.uOwn[0i];
if (_e598 > 0f) {
let _e600 = L_1;
let _e601 = hiDay;
let _e603 = hiDisc;
L_1 = normalize((_e600 + ((vec3<f32>(0.1f, 0.16f, 0f) * _e601) * (1f - _e603))));
}
let _e609 = gl_FragCoord_1[0u];
let _e612 = given.uRes[1u];
let _e614 = gl_FragCoord_1[1u];
let _e616 = gl_FragCoord_1;
param_42 = vec4<f32>(_e609, (_e612 - _e614), _e616.z, _e616.w).xy;
let _e622 = hash21_f((&param_42));
phi_6620_ = vec3<f32>(0f, 0f, 0f);
phi_6617_ = 0f;
phi_6611_ = 0f;
phi_6606_ = 1f;
phi_6605_ = (0.6f + (0.3f * _e622));
phi_6604_ = 0i;
phi_6626_ = 1f;
loop {
let _e626 = phi_6620_;
let _e628 = phi_6617_;
let _e630 = phi_6611_;
let _e632 = phi_6606_;
let _e634 = phi_6605_;
let _e636 = phi_6604_;
let _e638 = phi_6626_;
local_5 = _e634;
local_6 = _e630;
local_16 = _e634;
local_7 = _e630;
local_8 = _e634;
local_18 = _e634;
phi_6754_ = _e628;
phi_6731_ = _e626;
phi_6625_ = _e638;
phi_6623_ = _e632;
if (_e636 < 40i) {
let _e640 = ro;
let _e642 = (_e640 + (_e588 * _e634));
q_2 = _e642;
let _e644 = ((0.0016f * _e634) * _e634);
let _e646 = q_2[1u];
param_43 = _e642.xz;
let _e648 = hiDuneH_f((&param_43));
let _e650 = ((_e646 - _e648) - _e644);
let _e651 = hiPool;
phi_6607_ = _e650;
if (_e651 > 0f) {
let _e653 = q_2[1u];
let _e654 = hiWater;
phi_6607_ = min(_e650, ((_e653 - _e654) - _e644));
}
let _e659 = phi_6607_;
let _e661 = hiS[0u];
let _e662 = (_e661 - 0.66f);
local_13 = _e659;
if (_e662 > 0f) {
let _e664 = q_2[1u];
let _e666 = hiPile;
let _e671 = abs(((((_e664 - _e644) - _e666) + (_e662 * 0.8f)) - 0.04f));
phi_6608_ = exp(((_e671 * -14f) - (_e662 * 26f)));
} else {
let _e677 = max(_e659, 0f);
phi_6608_ = (exp((_e677 * -16f)) * smoothstep(-0.12f, 0f, _e662));
}
let _e684 = phi_6608_;
let _e690 = (((_e684 * _e630) * step(0f, _e659)) / (1f + (0.05f * _e634)));
let _e692 = hiS[1u];
let _e693 = i32(_e692);
let _e694 = (_e628 + _e690);
let _e697 = given.uKind[_e693];
param_44 = _e693;
let _e700 = hiLv_f((&param_44));
let _e702 = (_e626 + (((_e697 * _e690) * _e697) * _e700));
local_10 = _e702;
local_11 = _e694;
if ((_e659 < 0f) || (_e634 > 70f)) {
phi_6754_ = _e694;
phi_6731_ = _e702;
phi_6625_ = _e632;
phi_6623_ = _e659;
break;
}
let _e708 = max((_e659 * 0.5f), (0.01f * _e634));
local_12 = _e708;
local_14 = (_e634 + _e708);
continue;
} else {
break;
}
continuing {
let _e1689 = local_10;
phi_6620_ = _e1689;
let _e1692 = local_11;
phi_6617_ = _e1692;
let _e1695 = local_12;
phi_6611_ = _e1695;
let _e1698 = local_13;
phi_6606_ = _e1698;
let _e1701 = local_14;
phi_6605_ = _e1701;
phi_6604_ = (_e636 + 1i);
phi_6626_ = _e632;
}
}
let _e712 = phi_6754_;
let _e714 = phi_6731_;
let _e716 = phi_6625_;
let _e718 = phi_6623_;
let _e719 = (_e718 < 0f);
let _e720 = hiGrow;
if (_e719 && (_e720 > 0f)) {
let _e724 = local_5;
let _e726 = local_6;
phi_6775_ = (_e724 - _e726);
let _e1717 = local_16;
phi_6641_ = _e1717;
phi_6630_ = 0i;
loop {
let _e729 = phi_6775_;
let _e731 = phi_6641_;
let _e733 = phi_6630_;
local_19 = _e731;
if (_e733 < 5i) {
let _e735 = (_e729 + _e731);
let _e736 = (0.5f * _e735);
let _e737 = ro;
let _e739 = (_e737 + (_e588 * _e736));
q_3 = _e739;
let _e741 = q_3[1u];
param_45 = _e739.xz;
let _e743 = hiDuneH_f((&param_45));
if (_e741 < (_e743 + ((_e735 * 0.0008f) * _e736))) {
phi_6780_ = _e729;
phi_6777_ = _e736;
} else {
phi_6780_ = _e736;
phi_6777_ = _e731;
}
let _e749 = phi_6780_;
let _e751 = phi_6777_;
local_15 = _e749;
local_17 = _e751;
continue;
} else {
break;
}
continuing {
let _e1714 = local_15;
phi_6775_ = _e1714;
let _e1719 = local_17;
phi_6641_ = _e1719;
phi_6630_ = (_e733 + 1i);
}
}
let _e1730 = local_19;
phi_6640_ = _e1730;
} else {
let _e1727 = local_18;
phi_6642_ = _e1727;
if _e719 {
let _e754 = local_7;
let _e759 = local_8;
phi_6642_ = (_e759 - ((_e754 * _e718) / (_e718 - _e716)));
}
let _e762 = phi_6642_;
phi_6640_ = _e762;
}
let _e764 = phi_6640_;
param_46 = _e588;
let _e765 = L_1;
param_47 = _e765;
param_48 = _e537;
let _e766 = hiDuneSky_f((&param_46), (&param_47), (&param_48));
let _e767 = hiNight;
let _e768 = (_e767 > 0f);
phi_4372_ = _e768;
if _e768 {
let _e770 = rd_1[1u];
phi_4372_ = (_e770 > 0f);
}
let _e773 = phi_4372_;
phi_6632_ = _e766;
if _e773 {
let _e774 = hiNight;
let _e778 = rd_1[2u];
param_49 = (_e588.xy / vec2(_e778));
let _e781 = hiStars_f((&param_49));
let _e784 = rd_1[1u];
phi_6632_ = (_e766 + (((vec3<f32>(0.85f, 0.9f, 1f) * _e774) * _e781) * smoothstep(0f, 0.2f, _e784)));
}
let _e789 = phi_6632_;
let _e790 = hiLid;
phi_6633_ = _e789;
if (_e790 > 0f) {
let _e793 = rd_1[0u];
let _e795 = rd_1[1u];
let _e800 = given.uTime;
let _e803 = rd_1[1u];
param_50 = vec2<f32>((((_e793 / (_e795 + 0.15f)) * 0.7f) + (_e800 * 0.01f)), (1.2f / (_e803 + 0.15f)));
let _e807 = fbm_f((&param_50));
let _e810 = hiLid;
let _e811 = rd_1[1u];
phi_6633_ = (_e789 * mix(1f, (0.45f + (1.1f * _e807)), (_e810 * smoothstep(-0.02f, 0.12f, _e811))));
}
let _e817 = phi_6633_;
let _e818 = hiDisc;
phi_6634_ = _e817;
if (_e818 > 0f) {
let _e822 = rd_1[2u];
param_51 = _e817;
param_52 = (((_e588.xy / vec2(_e822)) - vec2<f32>(-0.22f, 0.19f)) * vec2<f32>(5.882353f, 5.882353f));
param_53 = _e537;
let _e827 = hiDiscOn_f((&param_51), (&param_52), (&param_53));
phi_6634_ = _e827;
}
let _e829 = phi_6634_;
let _e830 = (*p_5)[0u];
let _e833 = given.uTime;
let _e836 = (*p_5)[1u];
param_54 = vec2<f32>(((_e830 * 1.4f) + (_e833 * 0.004f)), (_e836 * 12f));
let _e839 = noise_f((&param_54));
let _e841 = (*p_5)[0u];
let _e843 = (*p_5)[1u];
param_55 = (vec2<f32>((_e841 * 4f), (_e843 * 30f)) + vec2<f32>(3f, 3f));
let _e847 = noise_f((&param_55));
param_56 = vec3<f32>(0.6f, 0.16f, 0.08f);
param_57 = vec3<f32>(0.5f, 0.5f, 0.5f);
param_58 = vec3<f32>(0.02f, 0.025f, 0.04f);
let _e850 = hiHour_f((&param_56), (&param_57), (&param_58));
let _e851 = hiLine;
let _e854 = hiLid;
let _e862 = (*p_5)[1u];
let _e865 = (*p_5)[0u];
let _e871 = (_e829 + ((((((_e850 * (1f - _e851)) * (1f - (0.8f * _e854))) * (0.3f + _e537)) * smoothstep(0.48f, 0.85f, ((_e839 * 0.65f) + (_e847 * 0.35f)))) * smoothstep(0.5f, 0.2f, _e862)) * (0.35f + (0.5f * clamp((0.6f - _e865), 0f, 1f)))));
let _e873 = rd_1[0u];
let _e875 = rd_1[2u];
param_59 = normalize(vec3<f32>(_e873, 0.02f, _e875));
let _e878 = L_1;
param_60 = _e878;
param_61 = _e537;
let _e879 = hiDuneSky_f((&param_59), (&param_60), (&param_61));
let _e880 = hiLine;
phi_6721_ = _e871;
phi_6706_ = _e879;
if (_e880 > 0f) {
let _e882 = hiPaper_f();
let _e883 = hiLine;
let _e884 = hiDisc;
let _e890 = hiPaper_f();
let _e891 = hiLine;
phi_6721_ = mix(_e871, _e882, vec3((_e883 * (1f - (0.75f * _e884)))));
phi_6706_ = mix(_e879, _e890, vec3(_e891));
}
let _e895 = phi_6721_;
let _e897 = phi_6706_;
let _e898 = hiDay;
let _e899 = hiNight;
let _e901 = hiPaint;
let _e902 = hiSnow;
let _e904 = hiLid;
let _e905 = hiGrow;
let _e908 = max(max(_e898, _e899), max(max(_e901, _e902), max(_e904, _e905)));
phi_6720_ = _e895;
if (_e764 < 70f) {
let _e910 = ro;
let _e912 = (_e910 + (_e588 * _e764));
let _e914 = ((0.004f * _e764) + 0.004f);
let _e916 = ((0.0016f * _e764) * _e764);
let _e917 = _e912.xz;
param_62 = _e917;
let _e918 = hiDuneH_f((&param_62));
let _e919 = hiBush;
let _e920 = hiS;
s0_ = _e920;
param_63 = (_e917 + vec2<f32>(_e914, 0f));
let _e923 = hiDuneH_f((&param_63));
param_64 = (_e917 + vec2<f32>(0f, _e914));
let _e927 = hiDuneH_f((&param_64));
n_1 = normalize(vec3<f32>((_e918 - _e923), _e914, (_e918 - _e927)));
let _e932 = s0_[0u];
let _e934 = (mat2x2<f32>(vec2<f32>(0.9553f, -0.2955f), vec2<f32>(0.2955f, 0.9553f)) * _e917);
rr = _e934;
let _e936 = rr[0u];
param_65 = (_e934 * 1.1f);
let _e939 = noise_f((&param_65));
param_66 = (_e934.yx * 4f);
let _e944 = noise_f((&param_66));
let _e947 = sin((((_e936 * 30f) + (5f * _e939)) + (2.5f * _e944)));
let _e954 = (1f - _e919);
let _e957 = given.uOwn[1i];
let _e961 = hiSnow;
let _e965 = hiPaint;
let _e969 = hiLine;
let _e972 = (((1f - (0.85f * step(0.66f, _e932))) / (1f + ((0.012f * _e764) * _e764))) * ((((_e954 * (1f - abs(_e957))) * (1f - (0.75f * _e961))) * (1f - (0.9f * _e965))) * (1f - _e969)));
let _e973 = n_1;
let _e978 = normalize((_e973 + (((vec3<f32>(0.95f, 0f, 0.3f) * _e947) * 0.4f) * _e972)));
n_1 = _e978;
let _e979 = L_1;
let _e981 = clamp(dot(_e978, _e979), 0f, 1f);
phi_6644_ = 1f;
phi_6643_ = 1i;
loop {
let _e983 = phi_6644_;
let _e985 = phi_6643_;
local_9 = _e983;
local_21 = _e983;
local_22 = _e983;
if (_e985 < 5i) {
let _e988 = f32((_e985 * _e985));
let _e990 = L_1;
let _e992 = (_e912 + (_e990 * (0.4f * _e988)));
qs = _e992;
let _e996 = qs[1u];
param_67 = _e992.xz;
let _e998 = hiDuneH_f((&param_67));
local_20 = min(_e983, smoothstep(-0.02f, ((_e988 * 0.020000001f) + 0.02f), ((_e996 - _e998) - _e916)));
continue;
} else {
break;
}
continuing {
let _e1739 = local_20;
phi_6644_ = _e1739;
phi_6643_ = (_e985 + 1i);
}
}
let _e1005 = s0_[1u];
let _e1006 = i32(_e1005);
param_68 = _e1006;
let _e1007 = hiLv_f((&param_68));
let _e1010 = given.uKind[_e1006];
let _e1011 = (_e1010 * _e1010);
let _e1014 = ((_e1011 * 1.5f) + (_e1010 * 0.2f));
param_69 = (_e917 * 0.4f);
let _e1016 = noise_f((&param_69));
let _e1023 = ((vec3<f32>(0.6f, 0.33f, 0.19f) * (0.8f + (0.4f * _e1016))) * (1f + ((0.1f * _e947) * _e972)));
let _e1026 = (vec3<f32>(1f, 0.36f, 0.09f) * (0.4f + (1.5f * _e537)));
let _e1028 = n_1[1u];
let _e1033 = n_1[0u];
let _e1037 = ((vec3<f32>(0.016f, 0.03f, 0.12f) * (0.3f + (0.9f * _e1028))) + (vec3<f32>(0.05f, 0.012f, 0.01f) * clamp((0.3f - _e1033), 0f, 1f)));
phi_6668_ = _e1037;
let _e1753 = local_22;
phi_6663_ = _e1753;
phi_6658_ = _e981;
phi_6653_ = _e1026;
phi_6651_ = _e1023;
if (_e908 > 0f) {
let _e1042 = hiSnow;
let _e1043 = hiPaint;
param_70 = mix(_e1026, (vec3<f32>(1f, 0.55f, 0.3f) * (0.7f + (1.1f * _e537))), vec3(max(_e1042, _e1043)));
param_71 = vec3<f32>(1.75f, 1.5f, 1.15f);
param_72 = (vec3<f32>(0.1f, 0.14f, 0.23f) * (0.8f + (0.6f * _e537)));
let _e1050 = hiHour_f((&param_70), (&param_71), (&param_72));
let _e1051 = n_1[1u];
let _e1055 = n_1[1u];
param_73 = _e1037;
param_74 = (vec3<f32>(0.15f, 0.22f, 0.34f) * (0.4f + (0.6f * _e1051)));
param_75 = (vec3<f32>(0.01f, 0.017f, 0.038f) * (0.5f + _e1055));
let _e1058 = hiHour_f((&param_73), (&param_74), (&param_75));
let _e1059 = hiLid;
phi_6672_ = _e1058;
let _e1745 = local_21;
phi_6667_ = _e1745;
phi_6662_ = _e981;
if (_e1059 > 0f) {
let _e1061 = hiLid;
let _e1064 = local_9;
let _e1066 = n_1[1u];
let _e1068 = hiLid;
param_76 = vec3<f32>(0.09f, 0.08f, 0.11f);
param_77 = vec3<f32>(0.7f, 0.75f, 0.8f);
param_78 = vec3<f32>(0.02f, 0.026f, 0.04f);
let _e1070 = hiHour_f((&param_76), (&param_77), (&param_78));
let _e1071 = n_1[1u];
let _e1073 = n_1[1u];
let _e1077 = hiLid;
phi_6672_ = mix(_e1058, (_e1070 * (0.2f + ((0.9f * _e1071) * _e1073))), vec3(_e1077));
phi_6667_ = mix(_e1064, 1f, (0.8f * _e1061));
phi_6662_ = mix(_e981, (0.3f * _e1066), _e1068);
}
let _e1081 = phi_6672_;
let _e1083 = phi_6667_;
let _e1085 = phi_6662_;
let _e1086 = hiPaint;
phi_6649_ = _e1023;
if (_e1086 > 0f) {
let _e1090 = rr[0u];
param_79 = (_e1090 * 0.7f);
let _e1092 = hiSin_f((&param_79));
param_80 = (floor((((_e934 * vec2<f32>(0.19f, 0.28f)) * 1.6f) + vec2<f32>(0f, (0.5f * _e1092)))) + vec2<f32>(3f, 3f));
let _e1098 = hash21_f((&param_80));
let _e1105 = rd_1[0u];
let _e1111 = rd_1[1u];
let _e1114 = (((0.0022f * _e764) * (1f + (2f * abs(_e1105)))) / max(-(_e1111), 0.08f));
let _e1124 = s0_[1u];
let _e1127 = (_e1124 + floor((_e1098 * 2.99f)));
let _e1135 = given.uKind[i32((_e1127 - (floor((_e1127 / 4f)) * 4f)))];
let _e1141 = mix(_e1010, _e1135, vec3((0.6f * step(0.5f, fract((_e1098 * 7f))))));
let _e1152 = hiPaint;
phi_6649_ = mix(_e1023, ((((_e1141 * _e1141) * (0.65f + (0.5f * mix(smoothstep(0.3f, 0.7f, (abs((fract((dot(_e934, select(vec2<f32>(-0.3f, 1f), vec2<f32>(1f, 0.25f), vec2((_e1098 < 0.5f)))) * 5f)) - 0.5f)) * 2f)), 0.5f, clamp((_e1114 * 6f), 0f, 1f))))) * (0.8f + (0.5f * fract((_e1098 * 13f))))) + vec3<f32>(0.015f, 0.015f, 0.015f)), vec3(_e1152));
}
let _e1156 = phi_6649_;
let _e1157 = hiGrow;
phi_6650_ = _e1156;
if (_e1157 > 0f) {
let _e1160 = hiPaint;
param_81 = (_e917 * 24f);
let _e1165 = noise_f((&param_81));
phi_6650_ = mix(_e1156, (mix(vec3<f32>(0.09f, 0.12f, 0.055f), (_e1011 * 0.35f), vec3((0.4f * _e1160))) * (0.7f + (0.6f * _e1165))), vec3(_e919));
}
let _e1172 = phi_6650_;
let _e1173 = hiSnow;
phi_6652_ = _e1172;
if (_e1173 > 0f) {
let _e1175 = hiSnow;
let _e1177 = n_1[1u];
param_82 = (_e917 * 1.7f);
let _e1182 = noise_f((&param_82));
phi_6652_ = mix(_e1172, vec3<f32>(0.78f, 0.81f, 0.86f), vec3(smoothstep(0.25f, 0.6f, ((((_e1175 * 1.4f) - (0.7f * (1f - _e1177))) + (0.5f * (_e1182 - 0.5f))) - (0.35f * _e919)))));
}
let _e1192 = phi_6652_;
phi_6668_ = _e1081;
phi_6663_ = _e1083;
phi_6658_ = _e1085;
phi_6653_ = _e1050;
phi_6651_ = _e1192;
}
let _e1194 = phi_6668_;
let _e1196 = phi_6663_;
let _e1198 = phi_6658_;
let _e1200 = phi_6653_;
let _e1202 = phi_6651_;
let _e1203 = s0_[0u];
let _e1205 = abs((_e1203 - 0.66f));
let _e1210 = hiJag;
let _e1214 = ((1f / (1f + ((120f * _e1205) * _e1205))) * (_e954 * (1f - (0.8f * _e1210))));
let _e1235 = (_e1014 * _e1007);
let _e1245 = hiJag;
let _e1248 = hiDay;
let _e1252 = (((_e1202 * ((((_e1200 * _e1198) * _e1196) * (0.75f + (0.6f * _e1214))) + _e1194)) + (((_e1202 * _e1014) * _e1007) * ((((0.3f * _e1198) * _e1196) + 0.06f) + (((0.9f * _e1214) * _e1196) * (0.3f + _e1198))))) + ((((((((_e1200 * 0.6f) + _e1235) * 0.3f) * _e1196) / vec3((1f + ((3000f * _e1205) * _e1205)))) * _e954) * (1f - _e1245)) * (1f - (0.7f * _e1248))));
let _e1253 = hiLine;
phi_6698_ = _e1252;
if (_e1253 > 0f) {
let _e1255 = hiPaper_f();
let _e1260 = n_1;
let _e1264 = n_1[1u];
let _e1265 = n_1[1u];
let _e1271 = n_1[1u];
let _e1274 = ((((((20f * _e764) / _e612) / max(dot(-(_e588), _e1260), 0.12f)) * sqrt(max((1f - (_e1264 * _e1265)), 0f))) / max(_e1271, 0.1f)) + 0.001f);
let _e1281 = (1f - (_e1196 * clamp((_e1198 * 1.6f), 0f, 1f)));
let _e1296 = hiDay;
let _e1308 = hiDay;
let _e1312 = hiInk_f();
let _e1316 = hiLine;
phi_6698_ = mix(_e1252, mix((mix(_e1255, ((_e1255 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1010 * 0.75f))) + (((_e1010 * (1f - _e1296)) * _e1010) * 0.12f)), vec3((0.2f + (0.6f * sqrt(_e1007))))) * (1f - ((0.45f * _e1281) * _e1308))), _e1312, vec3((0.85f * ((smoothstep((_e1274 * 1.1f), 0f, ((abs((fract((_e918 * 14f)) - 0.5f)) - 0.03f) - (0.06f * _e1281))) * clamp((1.4f - (_e1274 * 1.3f)), 0f, 1f)) * smoothstep(34f, 14f, _e764))))), vec3(_e1316));
}
let _e1320 = phi_6698_;
let _e1321 = hiPool;
let _e1322 = (_e1321 > 0f);
phi_5196_ = _e1322;
if _e1322 {
let _e1323 = hiWater;
phi_5196_ = (_e918 < (_e1323 + 0.004f));
}
let _e1327 = phi_5196_;
phi_6713_ = _e1320;
if _e1327 {
param_83 = ((_e917 * vec2<f32>(3f, 5f)) + (vec2<f32>(0.3f, 0.2f) * _e833));
let _e1331 = noise_f((&param_83));
param_84 = ((_e917 * 9f) - vec2((_e833 * 0.3f)));
let _e1337 = noise_f((&param_84));
let _e1340 = ((_e1331 - 0.5f) + (0.5f * (_e1337 - 0.5f)));
let _e1341 = rd_1[0u];
let _e1345 = rd_1[1u];
let _e1353 = rd_1[2u];
let _e1355 = normalize(vec3<f32>((_e1341 + (0.03f * _e1340)), ((0.6f * abs(_e1345)) + ((0.04f * _e1340) / (1f + (0.1f * _e764)))), _e1353));
phi_6680_ = 0.25f;
phi_6679_ = 0i;
loop {
let _e1357 = phi_6680_;
let _e1359 = phi_6679_;
phi_6693_ = 0f;
if (_e1359 < 14i) {
let _e1362 = (_e912 + (_e1355 * _e1357));
z = _e1362;
let _e1364 = z[1u];
param_85 = _e1362.xz;
let _e1366 = hiDuneH_f((&param_85));
let _e1368 = ((_e1364 - _e1366) - _e916);
if (_e1368 < 0f) {
phi_6693_ = 1f;
break;
}
local_23 = (_e1357 + (max((_e1368 * 0.6f), 0.12f) * (1f + (0.1f * f32(_e1359)))));
continue;
} else {
break;
}
continuing {
let _e1761 = local_23;
phi_6680_ = _e1761;
phi_6679_ = (_e1359 + 1i);
}
}
let _e1379 = phi_6693_;
param_86 = _e1355;
let _e1380 = L_1;
param_87 = _e1380;
param_88 = _e537;
let _e1381 = hiDuneSky_f((&param_86), (&param_87), (&param_88));
let _e1385 = L_1[1u];
let _e1395 = hiPaper_f();
let _e1397 = hiLine;
let _e1400 = rd_1[1u];
let _e1407 = hiWater;
let _e1417 = hiWater;
let _e1424 = hiWater;
phi_6713_ = (mix(((_e1320 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.06f, 0.14f, 0.16f), vec3(smoothstep(0f, 0.16f, (_e1407 - _e918))))) + (_e1235 * 0.08f)), mix(mix(_e1381, (mix(_e1202, _e1381, vec3<f32>(0.25f, 0.25f, 0.25f)) * (_e1194 + ((_e1200 * 0.3f) * clamp((0.35f + (0.5f * _e1385)), 0f, 1f)))), vec3((_e1379 * 0.85f))), (_e1395 * 0.8f), vec3(_e1397)), vec3(((0.55f + (0.45f * pow((1f - clamp(-(_e1400), 0f, 1f)), 4f))) * smoothstep(-0.004f, (0.02f + (0.001f * _e764)), (_e1417 - _e918))))) + ((_e1200 * 0.25f) * smoothstep(0.02f, 0f, (_e1424 - _e918))));
}
let _e1430 = phi_6713_;
let _e1431 = hiDay;
let _e1432 = hiLine;
let _e1437 = hiDay;
phi_6720_ = mix((_e897 * mix(0.75f, 0.95f, max(_e1431, _e1432))), _e1430, vec3(exp((-(_e764) * mix(0.03f, 0.016f, _e1437)))));
}
let _e1444 = phi_6720_;
let _e1445 = hiSea;
phi_6771_ = _e1444;
if (_e1445 > 0f) {
let _e1447 = hiHi;
let _e1453 = rd_1[1u];
if (_e1453 < -0.002f) {
let _e1455 = ro[1u];
let _e1457 = rd_1[1u];
phi_6716_ = ((((1.3f * _e1447) + (0.12f * _e539)) - _e1455) / _e1457);
} else {
phi_6716_ = 10000f;
}
let _e1460 = phi_6716_;
let _e1463 = max((min(_e764, 70f) - max(_e1460, 0f)), 0f);
let _e1464 = ro;
param_89 = (((_e1464 + (_e588 * min(_e1460, 60f))).xz * 0.5f) + vec2((_e833 * 0.03f)));
let _e1473 = fbm_f((&param_89));
let _e1474 = rd_1[1u];
let _e1482 = max((((_e1463 * max(-(_e1474), 0.02f)) - (0.5f * (1f - _e1473))) + 0.2f), 0f);
param_90 = (vec3<f32>(0.34f, 0.27f, 0.36f) * (0.5f + (0.9f * _e537)));
param_91 = mix(vec3<f32>(0.95f, 0.95f, 0.95f), _e897, vec3<f32>(0.4f, 0.4f, 0.4f));
param_92 = vec3<f32>(0.04f, 0.06f, 0.1f);
let _e1491 = hiHour_f((&param_90), (&param_91), (&param_92));
let _e1492 = hiPaper_f();
let _e1493 = hiLine;
let _e1498 = (mix(_e1491, _e1492, vec3(_e1493)) * (0.65f + (0.6f * _e1473)));
let _e1499 = (*p_5)[0u];
let _e1503 = (*p_5)[1u];
param_93 = vec2<f32>(clamp((0.5f + (_e1499 * 0.5f)), 0f, 1f), clamp((0.5f - _e1503), 0f, 1f));
let _e1507 = piece_f((&param_93));
let _e1508 = _e1507.xyz;
let _e1518 = min(_e1460, 70f);
let _e1525 = hiSea;
phi_6771_ = mix(_e1444, mix(mix(_e1498, ((_e1498 * (vec3<f32>(0.4f, 0.4f, 0.4f) + _e1508)) + ((_e1508 * _e1508) * 0.2f)), vec3(clamp(dot(_e1508, vec3<f32>(0.4f, 0.4f, 0.4f)), 0f, 1f))), _e897, vec3((1f - exp((_e1518 * -0.03f))))), vec3((((1f - exp((_e1482 * -9f))) * _e1525) * smoothstep(0f, 0.4f, _e1463))));
}
let _e1532 = phi_6771_;
let _e1533 = L_1;
let _e1535 = clamp(dot(_e588, _e1533), 0f, 1f);
let _e1536 = (*p_5)[0u];
let _e1540 = (*p_5)[1u];
let _e1542 = (*p_5)[0u];
param_94 = vec2<f32>(((_e1536 * 3f) - (_e833 * 0.25f)), ((_e1540 * 9f) + (_e1542 * 3f)));
let _e1546 = noise_f((&param_94));
let _e1547 = (*p_5)[0u];
let _e1551 = (*p_5)[1u];
param_95 = vec2<f32>(((_e1547 * 11f) - (_e833 * 0.6f)), (_e1551 * 40f));
let _e1554 = noise_f((&param_95));
param_96 = vec3<f32>(1f, 0.48f, 0.2f);
param_97 = vec3<f32>(1f, 0.95f, 0.85f);
param_98 = vec3<f32>(0.1f, 0.14f, 0.22f);
let _e1557 = hiHour_f((&param_96), (&param_97), (&param_98));
let _e1566 = hiLine;
let _e1575 = (*p_5)[0u];
param_99 = (_e833 * 0.11f);
let _e1578 = hiSin_f((&param_99));
let _e1580 = ((_e1575 + 0.25f) - (0.3f * _e1578));
let _e1581 = (*p_5)[0u];
let _e1584 = given.uCue;
let _e1586 = ((_e1581 - 1f) + (2f * _e1584));
let _e1588 = given.uHits;
let _e1597 = ((_e1588 / (1f + ((30f * _e1580) * _e1580))) + (_e1584 / (1f + ((20f * _e1586) * _e1586))));
phi_6769_ = 1f;
if (_e908 > 0f) {
let _e1599 = hiLid;
let _e1600 = hiGrow;
let _e1602 = hiDay;
phi_6769_ = (1f - (0.85f * max(max(_e1599, _e1600), _e1602)));
}
let _e1607 = phi_6769_;
let _e1623 = ((((((((_e1557 * (0.2f + (0.7f * _e537))) * (0.3f + (((1.5f * _e1535) * _e1535) * _e1535))) * (1f - (0.8f * _e1566))) + ((_e714 / vec3(max(_e712, 0.0001f))) * 1.1f)) * (1f - exp((-(_e712) * ((0.35f + (1.8f * (0.2f + (0.8f * _e539)))) + (7f * _e1597)))))) * (0.4f + (0.9f * (_e1546 * (0.5f + _e1554))))) * (1f + (1.6f * _e1597))) * _e1607);
let _e1624 = hiLine;
let _e1625 = hiDay;
phi_6773_ = _e1532;
phi_6772_ = _e1623;
if ((_e1624 * _e1625) > 0f) {
let _e1628 = hiLine;
let _e1630 = hiDay;
let _e1636 = hiLine;
let _e1637 = hiDay;
phi_6773_ = (_e1532 * (vec3<f32>(1f, 1f, 1f) - (clamp(_e1623, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * ((0.5f * _e1628) * _e1630))));
phi_6772_ = (_e1623 * (1f - (_e1636 * _e1637)));
}
let _e1642 = phi_6773_;
let _e1644 = phi_6772_;
let _e1645 = (_e1642 + _e1644);
let _e1646 = hiDay;
let _e1647 = hiFlat;
let _e1649 = hiJag;
let _e1651 = hiGrow;
let _e1653 = hiLid;
phi_6774_ = _e1645;
if (((((_e1646 + _e1647) + _e1649) + _e1651) + _e1653) > 0f) {
let _e1656 = (*p_5)[1u];
let _e1658 = hiLow;
param_100 = ((_e1656 + 0.1f) + (0.2f * _e1658));
let _e1661 = hiSq_f((&param_100));
let _e1666 = hiDay;
let _e1667 = hiFlat;
let _e1669 = hiJag;
let _e1671 = hiGrow;
let _e1673 = hiLid;
let _e1679 = given.uKind[4i];
phi_6774_ = (_e1645 * (vec3<f32>(1f, 1f, 1f) + (mix(vec3<f32>(1f, 1f, 1f), (_e1679 * 1.4f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (((0.8f * exp((-12f * _e1661))) * _e1597) * clamp(((((_e1666 + _e1667) + _e1669) + _e1671) + _e1673), 0f, 1f)))));
}
let _e1686 = phi_6774_;
return _e1686;
}
fn hiWood_f(w: ptr<function, f32>, all_: ptr<function, f32>) -> f32 {
var phi_1185_: bool;
var phi_6374_: f32;
let _e470 = given.uOwn[6i];
let _e471 = (_e470 != 0f);
phi_1185_ = _e471;
if !(_e471) {
let _e475 = given.uOwn[1i];
phi_1185_ = (_e475 != 0f);
}
let _e478 = phi_1185_;
let _e479 = hiLine;
if (_e478 || (_e479 > 0f)) {
let _e482 = (*w);
let _e483 = hiSnow;
let _e488 = given.uOwn[1i];
let _e493 = hiLine;
let _e496 = (*all_);
let _e497 = hiGrow;
phi_6374_ = mix((((_e482 * (1f - _e483)) * (1f - (0.9f * abs(_e488)))) * (1f - _e493)), _e496, _e497);
} else {
let _e499 = (*w);
phi_6374_ = _e499;
}
let _e501 = phi_6374_;
return _e501;
}
fn hiTri_f(v: ptr<function, f32>, s: ptr<function, f32>) -> f32 {
var param_101: f32;
var param_102: f32;
let _e470 = (*v);
let _e472 = (*s);
let _e473 = (floor(_e470) + _e472);
param_101 = _e473;
let _e474 = hiH1_f((&param_101));
param_102 = (_e473 + 1f);
let _e476 = hiH1_f((&param_102));
let _e477 = (*v);
return mix(_e474, _e476, fract(_e477));
}
fn hiForm_f(u: ptr<function, f32>, fi: ptr<function, f32>) -> f32 {
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var phi_6372_: f32;
var phi_6373_: f32;
let _e490 = (*fi);
let _e492 = (*u);
param_103 = _e492;
param_104 = (_e490 * 3.1f);
let _e493 = hiN1_f((&param_103), (&param_104));
let _e494 = (*u);
let _e497 = (*fi);
param_105 = ((_e494 * 2.3f) + 4f);
param_106 = ((_e497 * 3.1f) + 7f);
let _e500 = hiN1_f((&param_105), (&param_106));
let _e503 = (*u);
let _e505 = (*fi);
param_107 = (_e503 * 5.9f);
param_108 = (_e505 + 11f);
let _e507 = hiN1_f((&param_107), (&param_108));
let _e509 = ((_e493 + (0.5f * _e500)) + (0.2f * _e507));
let _e510 = hiJag;
phi_6372_ = _e509;
if (_e510 > 0f) {
let _e512 = (*u);
let _e515 = (*fi);
param_109 = ((_e512 * 1.15f) + 0.3f);
param_110 = (_e515 * 37f);
let _e517 = hiTri_f((&param_109), (&param_110));
let _e520 = (*u);
let _e523 = (*fi);
param_111 = ((_e520 * 2.9f) + 1.7f);
param_112 = (_e523 * 11f);
let _e525 = hiTri_f((&param_111), (&param_112));
let _e528 = (*u);
let _e531 = (*fi);
param_113 = ((_e528 * 7.3f) + 5.1f);
param_114 = (_e531 * 23f);
let _e533 = hiTri_f((&param_113), (&param_114));
let _e536 = (*u);
let _e538 = (*fi);
param_115 = (_e536 * 24f);
param_116 = (_e538 + 2f);
let _e540 = hiN1_f((&param_115), (&param_116));
let _e544 = hiJag;
phi_6372_ = mix(_e509, ((((((2.1f * _e517) * _e517) + (0.75f * _e525)) + (0.28f * _e533)) + (0.1f * _e540)) - 0.2f), _e544);
}
let _e547 = phi_6372_;
let _e548 = hiFlat;
phi_6373_ = _e547;
if (_e548 > 0f) {
let _e550 = (*u);
let _e553 = (*fi);
param_117 = ((_e550 * 1.5f) + 2f);
param_118 = (_e553 * 5.3f);
let _e555 = hiN1_f((&param_117), (&param_118));
let _e556 = (*u);
param_119 = (_e556 * 11f);
let _e558 = (*fi);
param_120 = _e558;
let _e559 = hiN1_f((&param_119), (&param_120));
let _e561 = (_e555 + (0.06f * _e559));
let _e571 = (*u);
let _e573 = (*fi);
param_121 = (_e571 * 3.1f);
param_122 = (_e573 + 4f);
let _e575 = hiN1_f((&param_121), (&param_122));
let _e578 = (*u);
let _e580 = (*fi);
param_123 = (_e578 * 41f);
param_124 = (_e580 + 4f);
let _e582 = hiN1_f((&param_123), (&param_124));
let _e585 = hiFlat;
phi_6373_ = mix(_e547, (((((0.2f + (0.7f * smoothstep(0.54f, 0.57f, _e561))) + (0.5f * smoothstep(0.75f, 0.77f, _e561))) + (0.35f * smoothstep(0.34f, 0.54f, _e561))) + (0.06f * _e575)) + (0.02f * _e582)), _e585);
}
let _e588 = phi_6373_;
return _e588;
}
fn hiWide_f(near: ptr<function, f32>) -> f32 {
let _e467 = (*near);
let _e470 = hiMany;
let _e471 = hiMany;
return (mix(2.3f, 0.85f, min(_e467, 1f)) * exp2((_e470 * select(0.75f, 0.7f, (_e471 > 0f)))));
}
fn hiBase_f(near_1: ptr<function, f32>) -> f32 {
var phi_6371_: f32;
let _e467 = (*near_1);
let _e469 = mix(0.075f, -0.335f, pow(_e467, 1.1f));
let _e472 = given.uOwn[5i];
phi_6371_ = _e469;
if (_e472 != 0f) {
let _e474 = hiUp;
let _e475 = hiHigh;
let _e477 = hiLow;
let _e480 = (*near_1);
phi_6371_ = (_e469 + mix(_e474, ((0.04f * _e475) - (0.08f * _e477)), min(_e480, 1f)));
}
let _e485 = phi_6371_;
return _e485;
}
fn hiTall_f(near_2: ptr<function, f32>) -> f32 {
let _e467 = (*near_2);
let _e470 = hiMany;
let _e474 = hiJag;
let _e476 = (*near_2);
return ((mix(0.05f, 0.15f, min(_e467, 1f)) * exp2((-0.75f * _e470))) * (1f + ((0.55f * _e474) * (1.2f - _e476))));
}
fn hiRidge_f(x_4: ptr<function, f32>, fi_1: ptr<function, f32>, near_3: ptr<function, f32>, lift: ptr<function, f32>) -> f32 {
var param_125: f32;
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
let _e483 = (*near_3);
param_125 = _e483;
let _e484 = hiWide_f((&param_125));
let _e485 = (*near_3);
param_126 = _e485;
let _e486 = hiTall_f((&param_126));
let _e487 = (*x_4);
let _e489 = (*fi_1);
param_127 = ((_e487 * _e484) + (_e489 * 17.3f));
let _e492 = (*fi_1);
param_128 = _e492;
let _e493 = hiForm_f((&param_127), (&param_128));
let _e497 = (*x_4);
let _e499 = (*fi_1);
param_129 = ((_e497 * 1.1f) + (_e499 * 2.3f));
let _e502 = hiSin_f((&param_129));
let _e505 = (*near_3);
let _e507 = mix(300f, 64f, min(_e505, 1f));
let _e508 = (*x_4);
let _e510 = (*x_4);
param_130 = ((_e510 * _e507) * 0.21f);
let _e513 = (*fi_1);
param_131 = _e513;
let _e514 = hiN1_f((&param_130), (&param_131));
let _e516 = ((_e508 * _e507) + (3f * _e514));
let _e524 = (*fi_1);
param_132 = (floor(_e516) + (_e524 * 31f));
let _e527 = hiH1_f((&param_132));
let _e528 = (max(0f, (1f - (2.8f * abs((fract(_e516) - 0.5f))))) * _e527);
let _e529 = (*near_3);
let _e531 = (*near_3);
param_133 = smoothstep(0.3f, 0.7f, _e529);
param_134 = (1.5f + (1.1f * smoothstep(0.1f, 0.8f, _e531)));
let _e535 = hiWood_f((&param_133), (&param_134));
let _e538 = (*x_4);
let _e541 = (*fi_1);
param_135 = ((_e538 * _e507) * 0.6f);
param_136 = (_e541 + 5f);
let _e543 = hiN1_f((&param_135), (&param_136));
let _e549 = (*near_3);
param_137 = _e549;
let _e550 = hiBase_f((&param_137));
let _e552 = (*lift);
return ((_e550 + ((((_e486 * (_e493 - 0.85f)) * 1.5f) + (0.03f * _e502)) + (((((_e528 * _e528) * 1.6f) + (0.5f * _e543)) / _e507) * _e535))) + _e552);
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e467 = (*k_1);
(*k_1) = clamp(_e467, 0f, 4f);
let _e469 = (*k_1);
let _e471 = i32(floor(_e469));
let _e474 = given.uKind[_e471];
let _e479 = given.uKind[min((_e471 + 1i), 4i)];
let _e480 = (*k_1);
return mix(_e474, _e479, vec3(fract(_e480)));
}
fn hiBird_f(q_4: ptr<function, vec2<f32>>, flap: ptr<function, f32>) -> f32 {
let _e469 = (*q_4)[0u];
(*q_4)[0u] = abs(_e469);
let _e472 = (*q_4)[1u];
let _e473 = (*flap);
let _e474 = (*q_4)[0u];
let _e477 = (*flap);
let _e480 = (*q_4)[0u];
let _e482 = (*q_4)[0u];
let _e488 = (*q_4)[0u];
return (smoothstep(0.003f, 0.001f, abs(((_e472 - (_e473 * _e474)) + ((((0.5f + abs(_e477)) * _e480) * _e482) * 16f)))) * smoothstep(0.03f, 0.02f, _e488));
}
fn hiDawn_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var real: vec2<f32>;
var param_138: f32;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: f32;
var sun: vec2<f32>;
var param_142: vec3<f32>;
var param_143: f32;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: vec2<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: vec3<f32>;
var param_151: vec3<f32>;
var param_152: vec3<f32>;
var param_153: vec3<f32>;
var param_154: vec3<f32>;
var param_155: vec3<f32>;
var param_156: vec3<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec3<f32>;
var param_160: vec2<f32>;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec2<f32>;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec2<f32>;
var param_178: f32;
var param_179: f32;
var param_180: vec3<f32>;
var param_181: vec3<f32>;
var param_182: vec3<f32>;
var param_183: vec3<f32>;
var param_184: vec3<f32>;
var param_185: vec3<f32>;
var param_186: vec3<f32>;
var param_187: vec3<f32>;
var param_188: vec3<f32>;
var param_189: i32;
var param_190: i32;
var param_191: i32;
var param_192: i32;
var param_193: f32;
var param_194: vec2<f32>;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: vec2<f32>;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: vec2<f32>;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: vec2<f32>;
var param_210: vec2<f32>;
var param_211: f32;
var param_212: f32;
var param_213: f32;
var param_214: f32;
var param_215: f32;
var param_216: vec2<f32>;
var param_217: f32;
var param_218: f32;
var param_219: vec2<f32>;
var param_220: vec2<f32>;
var param_221: vec2<f32>;
var param_222: vec2<f32>;
var param_223: vec3<f32>;
var param_224: vec3<f32>;
var param_225: vec3<f32>;
var param_226: f32;
var param_227: f32;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: f32;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: f32;
var param_239: f32;
var param_240: vec2<f32>;
var phi_6427_: f32;
var phi_6412_: f32;
var phi_6376_: f32;
var phi_6379_: f32;
var phi_6377_: vec3<f32>;
var phi_6382_: vec3<f32>;
var phi_6386_: vec3<f32>;
var phi_6436_: vec3<f32>;
var phi_6435_: vec3<f32>;
var phi_6387_: i32;
var phi_6434_: vec3<f32>;
var phi_6398_: bool;
var phi_6388_: i32;
var phi_2208_: bool;
var phi_6392_: f32;
var phi_6389_: f32;
var phi_6442_: f32;
var phi_6447_: f32;
var phi_6440_: f32;
var phi_6393_: vec3<f32>;
var phi_6469_: vec3<f32>;
var phi_6556_: bool;
var phi_6468_: vec3<f32>;
var phi_6450_: f32;
var phi_6451_: f32;
var phi_6452_: vec3<f32>;
var phi_6453_: vec3<f32>;
var phi_6475_: vec3<f32>;
var phi_6474_: vec3<f32>;
var phi_6476_: f32;
var phi_6484_: f32;
var phi_6483_: f32;
var phi_6486_: f32;
var phi_6485_: f32;
var phi_6500_: vec3<f32>;
var phi_6501_: vec3<f32>;
var phi_6504_: vec3<f32>;
var phi_6505_: vec3<f32>;
var phi_6514_: vec3<f32>;
var phi_6539_: vec3<f32>;
var phi_6544_: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
var local_28: bool;
let _e574 = given.uRes[1u];
let _e575 = (1.2f / _e574);
let _e576 = (*p_6);
real = _e576;
let _e577 = hiPool;
phi_6427_ = 0f;
phi_6412_ = 0f;
if (_e577 > 0f) {
param_138 = 0.6f;
let _e579 = hiBase_f((&param_138));
let _e581 = hiPool;
let _e582 = mix(-0.66f, (_e579 - 0.015f), _e581);
let _e584 = (*p_6)[1u];
let _e585 = (_e582 - _e584);
if (_e585 > 0f) {
let _e590 = (*p_6)[0u];
let _e593 = given.uTime;
let _e597 = sqrt((_e585 + 0.001f));
param_139 = vec2<f32>(((_e590 * 5f) + (_e593 * 0.07f)), ((26f * _e597) - (_e593 * 0.12f)));
let _e602 = noise_f((&param_139));
let _e603 = (*p_6)[0u];
param_140 = vec2<f32>(((_e603 * 2f) - (_e593 * 0.05f)), ((60f * _e597) + (_e593 * 0.1f)));
let _e611 = noise_f((&param_140));
let _e613 = ((_e602 + _e611) - 1f);
let _e614 = (*p_6)[0u];
(*p_6) = vec2<f32>((_e614 + ((0.012f * _e613) * smoothstep(0f, 0.1f, _e585))), ((_e582 + (_e585 * 0.92f)) + ((0.02f * _e613) * smoothstep(0f, 0.15f, _e585))));
}
phi_6427_ = _e582;
phi_6412_ = smoothstep((-1.2f / _e574), _e575, _e585);
}
let _e627 = phi_6427_;
let _e629 = phi_6412_;
let _e631 = given.uTravel;
let _e634 = given.uTime;
let _e636 = ((_e631 * 0.012f) + (_e634 * 0.002f));
param_141 = (_e634 * 0.21f);
let _e638 = hiSin_f((&param_141));
let _e640 = (0.5f + (0.5f * _e638));
let _e642 = given.uLevel;
sun = vec2<f32>(0.24f, 0.078f);
let _e644 = (*p_6)[1u];
let _e645 = (_e644 - 0.03f);
let _e646 = hiUp;
phi_6376_ = _e645;
if (_e646 != 0f) {
let _e648 = hiUp;
let _e650 = hiUp;
let _e652 = sun[1u];
sun[1u] = (_e652 + _e650);
phi_6376_ = (_e645 - _e648);
}
let _e655 = phi_6376_;
let _e656 = hiDay;
let _e657 = hiNight;
let _e659 = hiPaint;
let _e660 = hiSnow;
let _e665 = given.uOwn[1i];
let _e668 = max(max(max(_e656, _e657), max(_e659, _e660)), (0.75f * abs(_e665)));
let _e669 = hiDisc;
phi_6379_ = 0.03f;
if (_e669 > 0f) {
let _e671 = sun;
let _e672 = hiUp;
let _e676 = hiDisc;
sun = mix(_e671, vec2<f32>(-0.12f, (0.13f + (_e672 * 0.75f))), vec2(_e676));
let _e679 = hiDisc;
phi_6379_ = (0.03f + (0.15f * _e679));
}
let _e683 = phi_6379_;
param_142 = mix(mix(vec3<f32>(0.4f, 0.13f, 0.08f), vec3<f32>(0.085f, 0.035f, 0.1f), vec3(clamp((_e655 * 4.8f), 0f, 1f))), vec3<f32>(0.003f, 0.008f, 0.032f), vec3(smoothstep(0.06f, 0.46f, _e655)));
param_143 = _e655;
param_144 = _e642;
let _e691 = hiSky_f((&param_142), (&param_143), (&param_144));
let _e692 = hiNight;
phi_6377_ = _e691;
if (_e692 > 0f) {
let _e695 = (*p_6)[0u];
let _e697 = (*p_6)[1u];
let _e700 = (*p_6)[1u];
let _e702 = (*p_6)[0u];
param_145 = vec2<f32>(((_e695 * 2f) + (_e697 * 3f)), ((_e700 * 4f) - (_e702 * 2f)));
let _e706 = noise_f((&param_145));
let _e707 = (*p_6)[0u];
let _e709 = (*p_6)[1u];
param_146 = (((_e707 * 0.55f) - _e709) + 0.25f);
let _e712 = hiSq_f((&param_146));
let _e715 = (_e706 * exp((-16f * _e712)));
let _e716 = hiNight;
let _e717 = hiLid;
let _e722 = (*p_6);
param_147 = _e722;
let _e723 = hiStars_f((&param_147));
phi_6377_ = (_e691 + ((((vec3<f32>(0.85f, 0.9f, 1f) * _e723) * (0.6f + _e715)) + (vec3<f32>(0.03f, 0.035f, 0.06f) * _e715)) * ((_e716 * (1f - _e717)) * smoothstep(-0.02f, 0.2f, _e655))));
}
let _e732 = phi_6377_;
let _e733 = (*p_6);
let _e734 = sun;
let _e737 = length(((_e733 - _e734) * vec2<f32>(0.5f, 1f)));
let _e739 = (0.22f + (1.1f * _e642));
let _e740 = hiLid;
let _e741 = (1f - _e740);
let _e742 = hiLid;
let _e744 = hiLine;
let _e747 = ((1f - _e742) * (1f - (0.85f * _e744)));
param_148 = vec3<f32>(1f, 0.33f, 0.1f);
param_149 = vec3<f32>(0.9f, 0.75f, 0.5f);
param_150 = vec3<f32>(0.1f, 0.14f, 0.24f);
let _e748 = hiHour_f((&param_148), (&param_149), (&param_150));
param_151 = vec3<f32>(1f, 0.68f, 0.32f);
param_152 = vec3<f32>(1f, 0.9f, 0.7f);
param_153 = vec3<f32>(0.28f, 0.33f, 0.45f);
let _e749 = hiHour_f((&param_151), (&param_152), (&param_153));
param_154 = vec3<f32>(1f, 0.92f, 0.75f);
param_155 = vec3<f32>(1f, 0.97f, 0.9f);
param_156 = vec3<f32>(0.55f, 0.58f, 0.6f);
let _e750 = hiHour_f((&param_154), (&param_155), (&param_156));
let _e751 = (*p_6)[1u];
let _e753 = sun[1u];
let _e756 = (*p_6)[0u];
let _e758 = sun[0u];
let _e760 = atan2((_e751 - _e753), (_e756 - _e758));
param_157 = vec2<f32>((_e760 * 7f), (_e634 * 0.03f));
let _e764 = noise_f((&param_157));
param_158 = vec2<f32>(((_e760 * 19f) + 4f), (_e634 * 0.05f));
let _e769 = noise_f((&param_158));
let _e777 = (1.5f * (_e764 * _e769));
let _e778 = hiDisc;
let _e780 = hiNight;
let _e782 = hiDay;
let _e797 = hiDisc;
let _e805 = (*p_6);
let _e806 = sun;
let _e812 = hiDisc;
let _e815 = (((_e732 + (((((_e748 * _e739) * 0.5f) * exp((_e737 * -5f))) * (0.7f + (_e777 * clamp((((1f - _e778) - _e780) - (0.6f * _e782)), 0f, 1f)))) * _e747)) + (((((_e749 * _e739) * 1.4f) * exp((_e737 * -17f))) * _e747) * (1f - (0.7f * _e797)))) + (((((_e750 * _e739) * 4f) * smoothstep(_e683, (_e683 - 0.004f), length((_e805 - _e806)))) * _e741) * (1f - _e812)));
let _e816 = hiDisc;
phi_6382_ = _e815;
if (_e816 > 0f) {
let _e818 = (*p_6);
let _e819 = sun;
param_159 = _e815;
param_160 = ((_e818 - _e819) / vec2(_e683));
param_161 = _e642;
let _e823 = hiDiscOn_f((&param_159), (&param_160), (&param_161));
phi_6382_ = _e823;
}
let _e825 = phi_6382_;
let _e826 = (*p_6)[0u];
let _e830 = (*p_6)[1u];
let _e833 = vec2<f32>(((_e826 * 1.2f) + (_e636 * 0.4f)), ((_e830 * 10f) + 3f));
param_162 = _e833;
let _e834 = noise_f((&param_162));
param_163 = ((_e833 * 2.1f) + vec2<f32>(5f, 5f));
let _e838 = noise_f((&param_163));
param_164 = ((_e833 * 4.3f) + vec2<f32>(9f, 9f));
let _e843 = noise_f((&param_164));
let _e855 = (0.5f + _e642);
param_165 = (((vec3<f32>(0.75f, 0.22f, 0.14f) * exp((_e737 * -2.6f))) + vec3<f32>(0.06f, 0.03f, 0.065f)) * _e855);
param_166 = vec3<f32>(0.95f, 0.95f, 0.95f);
param_167 = vec3<f32>(0.025f, 0.035f, 0.06f);
let _e857 = hiHour_f((&param_165), (&param_166), (&param_167));
let _e859 = hiLine;
let _e863 = mix(_e825, _e857, vec3(((((smoothstep(0.48f, 0.8f, (((0.55f * _e834) + (0.3f * _e838)) + (0.15f * _e843))) * smoothstep(0.03f, 0.12f, _e655)) * smoothstep(0.5f, 0.18f, _e655)) * 0.6f) * (1f - _e859))));
let _e864 = hiLid;
phi_6386_ = _e863;
if (_e864 > 0f) {
let _e866 = (*p_6)[0u];
param_168 = vec2<f32>(((_e866 * 1.6f) + _e636), ((_e655 * 5f) + (_e634 * 0.005f)));
let _e873 = fbm_f((&param_168));
let _e874 = (*p_6)[0u];
let _e875 = (*p_6)[1u];
let _e877 = (_e874 + (0.3f * _e875));
param_169 = vec2<f32>(((_e877 * 2.6f) + (_e634 * 0.02f)), 3f);
let _e882 = noise_f((&param_169));
let _e885 = (*p_6)[1u];
param_170 = vec2<f32>((_e877 * 34f), ((_e885 * 2f) + (_e634 * 0.4f)));
let _e890 = noise_f((&param_170));
let _e900 = hiLid;
phi_6386_ = (_e863 * mix(1f, ((0.5f + (1.05f * _e873)) * (1f - ((0.6f * (smoothstep(0.4f, 0.75f, _e882) * (0.4f + _e890))) * smoothstep(0.35f, 0f, _e655)))), _e900));
}
let _e904 = phi_6386_;
let _e905 = hiLine;
phi_6436_ = _e904;
if (_e905 > 0f) {
let _e907 = hiPaper_f();
let _e908 = (*p_6);
let _e909 = sun;
let _e913 = (length((_e908 - _e909)) - (_e683 * 1.2f));
let _e916 = given.uKind[4i];
let _e924 = hiInk_f();
let _e934 = (*p_6)[0u];
param_171 = vec2<f32>((_e934 * 3f), 1f);
let _e937 = noise_f((&param_171));
let _e939 = ((_e655 * 60f) + (0.6f * _e937));
let _e940 = (*p_6)[0u];
param_172 = vec2<f32>(((_e940 * 1.3f) + (_e636 * 0.5f)), (floor(_e939) * 0.33f));
let _e947 = noise_f((&param_172));
let _e950 = (smoothstep(0.5f, 0.8f, _e947) * smoothstep(0.03f, 0.1f, _e655));
let _e951 = hiInk_f();
let _e965 = hiLine;
phi_6436_ = mix(_e904, mix(mix(mix(_e907, mix(_e916, _e907, vec3<f32>(0.2f, 0.2f, 0.2f)), vec3(((0.75f * smoothstep(_e575, (-1.2f / _e574), _e913)) * _e741))), _e924, vec3(((0.8f * smoothstep((2.4f / _e574), (0.6f / _e574), abs(_e913))) * _e741))), _e951, vec3(((0.6f * step(0.01f, _e950)) * smoothstep((72f / _e574), 0f, ((abs((fract(_e939) - 0.5f)) - (0.12f * _e950)) + 0.02f))))), vec3(_e965));
}
let _e969 = phi_6436_;
phi_6435_ = _e969;
phi_6387_ = 0i;
loop {
let _e971 = phi_6435_;
let _e973 = phi_6387_;
local_26 = _e971;
if (_e973 < 3i) {
let _e975 = f32(_e973);
let _e981 = hiUp;
param_173 = (_e975 + 1f);
let _e986 = hiH1_f((&param_173));
param_174 = (_e975 + 4f);
let _e990 = hiH1_f((&param_174));
param_175 = ((_e634 * 0.3f) + (_e975 * 2f));
let _e995 = hiSin_f((&param_175));
let _e1000 = (*p_6);
param_176 = ((_e634 * 2.8f) + (_e975 * 1.7f));
let _e1006 = hiSin_f((&param_176));
param_177 = ((_e1000 - (vec2<f32>((1.2f - (2.6f * fract(((_e634 * 0.012f) + 0.31f)))), (0.2f + _e981)) + vec2<f32>(((0.08f * _e975) - (0.03f * _e986)), ((0.03f * _e990) + (0.012f * _e995))))) * 1.5f);
param_178 = (0.8f * _e1006);
let _e1008 = hiBird_f((&param_177), (&param_178));
local_25 = mix(_e971, vec3<f32>(0.015f, 0.012f, 0.025f), vec3((_e1008 * 0.8f)));
continue;
} else {
break;
}
continuing {
let _e1917 = local_25;
phi_6435_ = _e1917;
phi_6387_ = (_e973 + 1i);
}
}
param_179 = (_e634 * 0.13f);
let _e1014 = hiSin_f((&param_179));
let _e1018 = given.uCue;
let _e1025 = given.uKind[1i];
param_180 = (vec3<f32>(0.16f, 0.1f, 0.13f) * _e855);
param_181 = mix(vec3<f32>(0.62f, 0.68f, 0.76f), _e1025, vec3<f32>(0.35f, 0.35f, 0.35f));
param_182 = vec3<f32>(0.018f, 0.03f, 0.058f);
let _e1027 = hiHour_f((&param_180), (&param_181), (&param_182));
let _e1028 = hiLid;
let _e1030 = (_e1027 * mix(1f, 0.75f, _e1028));
param_183 = (vec3<f32>(0.75f, 0.42f, 0.3f) * (0.35f + (0.8f * _e642)));
param_184 = vec3<f32>(1.35f, 1.22f, 1f);
param_185 = vec3<f32>(0.06f, 0.08f, 0.12f);
let _e1034 = hiHour_f((&param_183), (&param_184), (&param_185));
let _e1035 = hiLid;
let _e1037 = (_e1034 * mix(1f, 0.6f, _e1035));
param_186 = vec3<f32>(0.06f, 0.05f, 0.11f);
param_187 = vec3<f32>(0.14f, 0.21f, 0.33f);
param_188 = vec3<f32>(0.01f, 0.016f, 0.035f);
let _e1038 = hiHour_f((&param_186), (&param_187), (&param_188));
let _e1039 = hiPool;
let _e1921 = local_26;
phi_6434_ = _e1921;
phi_6398_ = (_e1039 <= 0f);
phi_6388_ = 0i;
loop {
let _e1042 = phi_6434_;
let _e1044 = phi_6398_;
let _e1046 = phi_6388_;
local_24 = _e1042;
if (_e1046 < 10i) {
let _e1048 = f32(_e1046);
let _e1049 = hiStep;
let _e1050 = (_e1048 * _e1049);
let _e1051 = (_e1046 > 5i);
phi_2208_ = _e1051;
if _e1051 {
let _e1052 = hiMany;
phi_2208_ = ((_e1052 <= 0f) || (_e1050 > 1.3f));
}
let _e1057 = phi_2208_;
if _e1057 {
break;
}
if (_e1050 > 1.6f) {
break;
}
let _e1059 = hiMany;
if (_e1059 == 0f) {
let _e1062 = min((5i - _e1046), 4i);
if (_e1046 == 0i) {
phi_6392_ = 0f;
} else {
param_189 = _e1062;
let _e1064 = hiLv_f((&param_189));
phi_6392_ = _e1064;
}
let _e1066 = phi_6392_;
let _e1069 = given.uKind[_e1062];
phi_6447_ = _e1066;
phi_6440_ = 0f;
phi_6393_ = _e1069;
} else {
let _e1072 = clamp((5f * (1f - _e1050)), 0f, 5f);
let _e1073 = i32(_e1072);
if (_e1072 > 4f) {
param_190 = 4i;
let _e1075 = hiLv_f((&param_190));
phi_6389_ = (_e1075 * (5f - _e1072));
} else {
param_191 = _e1073;
let _e1078 = hiLv_f((&param_191));
param_192 = min((_e1073 + 1i), 4i);
let _e1081 = hiLv_f((&param_192));
phi_6389_ = mix(_e1078, _e1081, (_e1072 - f32(_e1073)));
}
let _e1086 = phi_6389_;
param_193 = _e1072;
let _e1087 = kindColour_f((&param_193));
phi_6442_ = 0f;
if _e1051 {
let _e1088 = hiMany;
phi_6442_ = (0.3f * (1f - smoothstep(0f, 0.25f, _e1088)));
}
let _e1093 = phi_6442_;
phi_6447_ = _e1086;
phi_6440_ = _e1093;
phi_6393_ = _e1087;
}
let _e1095 = phi_6447_;
let _e1097 = phi_6440_;
let _e1099 = phi_6393_;
let _e1100 = (_e1099 * _e1099);
let _e1103 = ((_e1100 * 1.5f) + (_e1099 * 0.15f));
let _e1105 = (_e1050 > 0.65f);
phi_6556_ = _e1044;
phi_6468_ = _e1042;
if (!(_e1044) && _e1105) {
phi_6469_ = _e1042;
if (_e629 > 0f) {
let _e1109 = real[1u];
let _e1111 = max((_e627 - _e1109), 0f);
let _e1113 = (_e1030 * 0.05f);
let _e1116 = real[0u];
param_194 = vec2<f32>((_e1116 * 3f), ((90f * sqrt((_e1111 + 0.001f))) - (_e634 * 0.2f)));
let _e1124 = noise_f((&param_194));
phi_6469_ = (mix(_e1042, (((_e1042 * 0.78f) + _e1113) + (_e1113 * _e1124)), vec3(_e629)) + (((_e1030 * 0.2f) * exp((_e1111 * -160f))) * _e629));
}
let _e1137 = phi_6469_;
(*p_6) = _e576;
phi_6556_ = true;
phi_6468_ = _e1137;
}
let _e1139 = phi_6556_;
let _e1141 = phi_6468_;
let _e1142 = hiPool;
local_28 = _e1139;
phi_6450_ = _e1097;
if ((_e1142 > 0f) && _e1105) {
let _e1145 = hiPool;
phi_6450_ = (_e1097 + (0.2f * _e1145));
}
let _e1149 = phi_6450_;
let _e1150 = (*p_6)[0u];
let _e1154 = (_e1150 + (_e636 * mix(0.2f, 2.2f, (_e1050 * _e1050))));
param_195 = _e1154;
param_196 = _e1048;
param_197 = _e1050;
param_198 = (((0.03f * _e1095) * (1f - (0.4f * _e1050))) - _e1149);
let _e1160 = hiRidge_f((&param_195), (&param_196), (&param_197), (&param_198));
let _e1161 = (*p_6)[1u];
let _e1162 = (_e1160 - _e1161);
let _e1164 = smoothstep((-1.2f / _e574), _e575, _e1162);
let _e1165 = (*p_6)[0u];
let _e1166 = sun[0u];
let _e1172 = exp((-(abs((_e1165 - _e1166))) * mix(1.4f, 2.4f, _e1050)));
let _e1184 = (*p_6)[1u];
param_199 = vec2<f32>(((_e1154 * mix(14f, 6f, _e1050)) + (_e1048 * 9f)), ((_e1184 - (_e1160 * 0.7f)) * mix(50f, 20f, _e1050)));
let _e1190 = noise_f((&param_199));
let _e1194 = max(_e1162, 0f);
let _e1195 = -(_e1194);
let _e1198 = exp((_e1195 * mix(300f, 90f, _e1050)));
let _e1204 = mix(1f, 0.3f, _e1050);
let _e1206 = ((mix((vec3<f32>(0.07f, 0.06f, 0.125f) + ((vec3<f32>(0.3f, 0.09f, 0.03f) * _e1172) * (0.3f + _e642))), vec3<f32>(0.0025f, 0.006f, 0.01f), vec3(pow(_e1050, 0.5f))) * (0.7f + (0.6f * _e1190))) + (((vec3<f32>(1f, 0.45f, 0.2f) * (_e1198 * _e1172)) * (0.04f + (0.2f * _e642))) * _e1204));
let _e1207 = (_e668 > 0f);
let _e1208 = hiLine;
phi_6474_ = _e1206;
if ((_e1207 || (_e1208 > 0f)) && (_e1164 > 0f)) {
param_200 = _e1050;
let _e1213 = hiWide_f((&param_200));
let _e1214 = hiJag;
let _e1218 = (_e1154 * _e1213);
param_201 = vec2<f32>((_e1218 * 2f), (_e1048 * 7f));
let _e1222 = noise_f((&param_201));
param_202 = vec2<f32>(((_e1218 * 5f) + _e1048), (_e1194 * 22f));
let _e1233 = noise_f((&param_202));
let _e1235 = hiJag;
let _e1241 = ((((_e1154 + (((0.5f + (0.8f * _e1214)) * _e1194) * (_e1222 - 0.5f))) * _e1213) + (_e1048 * 17.3f)) + (((_e1233 - 0.5f) * (0.14f - (0.05f * _e1235))) * smoothstep(0f, 0.03f, _e1194)));
let _e1242 = hiJag;
phi_6451_ = _e1241;
if (_e1242 > 0f) {
let _e1244 = hiJag;
param_203 = (_e1218 * 3f);
param_204 = _e1048;
let _e1248 = hiN1_f((&param_203), (&param_204));
phi_6451_ = (_e1241 + ((((_e1244 * 0.22f) * (abs((fract(((_e1194 * 9f) + (2f * _e1248))) - 0.5f)) - 0.25f)) * smoothstep(0f, 0.05f, _e1194)) * _e1213));
}
let _e1261 = phi_6451_;
param_205 = (_e1261 + 0.035f);
param_206 = _e1048;
let _e1263 = hiForm_f((&param_205), (&param_206));
param_207 = (_e1261 - 0.035f);
param_208 = _e1048;
let _e1265 = hiForm_f((&param_207), (&param_208));
let _e1266 = (_e1263 - _e1265);
let _e1275 = hiLid;
let _e1277 = mix(clamp((0.5f - ((_e1266 * 11.999999f) / (1f + (abs((_e1266 * 28.571428f)) * 0.35f)))), 0f, 1f), 0.62f, (0.5f * _e1275));
param_209 = vec2<f32>((_e1154 * mix(60f, 26f, _e1050)), (_e1194 * mix(160f, 60f, _e1050)));
let _e1283 = noise_f((&param_209));
let _e1284 = hiFlat;
param_210 = vec2<f32>(((_e1048 * 3f) + (_e1154 * 0.6f)), (_e1194 * mix(150f, 70f, _e1050)));
let _e1291 = noise_f((&param_210));
let _e1293 = (_e1284 * (_e1291 - 0.5f));
let _e1300 = hiPaint;
let _e1302 = mix((vec3<f32>(0.15f, 0.17f, 0.12f) + (vec3<f32>(0.2f, 0.12f, 0.08f) * (0.5f * _e1293))), ((_e1100 * (1.1f + _e1293)) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3(_e1300));
let _e1303 = hiPaint;
phi_6452_ = _e1302;
if (_e1303 > 0f) {
let _e1308 = (_e1261 * 1.7f);
param_211 = floor(_e1308);
param_212 = _e1048;
let _e1310 = hiN1_f((&param_211), (&param_212));
let _e1316 = (((34f * _e1213) * _e575) * 2f);
param_213 = (_e1194 * 9f);
param_214 = _e1048;
let _e1319 = hiN1_f((&param_213), (&param_214));
param_215 = (floor((_e1308 + (0.8f * _e1319))) + (_e1048 * 13f));
let _e1325 = hiH1_f((&param_215));
let _e1338 = hiPaint;
phi_6452_ = (_e1302 * mix(1f, ((0.65f + (0.7f * _e1325)) * (0.82f + (0.36f * smoothstep((0.44f - _e1316), (_e1316 + 0.56f), (abs((fract(((_e1261 * mix(26f, 34f, _e1050)) + ((_e1194 * 30f) * (_e1310 - 0.5f)))) - 0.5f)) * 2f))))), (_e1338 * smoothstep(0.1f, 0.5f, (_e1050 + 0.1f)))));
}
let _e1345 = phi_6452_;
let _e1348 = (_e1345 * (0.8f + (0.4f * _e1283)));
let _e1349 = hiSnow;
phi_6453_ = _e1348;
if (_e1349 > 0f) {
let _e1351 = hiSnow;
let _e1353 = hiSnow;
let _e1361 = (_e1277 - 0.5f);
let _e1363 = hiJag;
let _e1366 = hiJag;
phi_6453_ = mix(_e1348, (vec3<f32>(0.8f, 0.83f, 0.88f) * (0.95f + (0.1f * _e1283))), vec3(smoothstep(0.1f, 0.5f, (((((_e1351 * 1.5f) - (_e1194 * (7f - (6f * _e1353)))) + (0.5f * (_e1283 - 0.5f))) + ((0.4f * _e1361) * _e1363)) - ((0.3f * _e1366) * smoothstep(0.72f, 0.86f, (abs(_e1361) * 2f)))))));
}
let _e1380 = phi_6453_;
let _e1401 = hiPaint;
let _e1402 = hiSnow;
let _e1417 = mix(_e1206, (mix(_e1030, ((_e1380 * (((_e1037 * _e1277) * 1.15f) + (_e1038 * (0.5f + (0.5f * (1f - _e1277)))))) + (((_e1103 * _e1095) * (0.05f + (0.25f * exp((_e1194 * -20f))))) * (vec3<f32>(0.3f, 0.3f, 0.3f) + _e1037))), vec3(pow(clamp((0.18f + (0.82f * _e1050)), 0f, 1f), mix(0.8f, 0.5f, max(_e1401, _e1402))))) + (((((_e748 * _e1198) * _e1172) * (0.1f + (0.3f * _e642))) * _e1204) * _e741)), vec3(_e668));
let _e1418 = hiLine;
phi_6475_ = _e1417;
if (_e1418 > 0f) {
let _e1420 = hiPaper_f();
let _e1421 = mix(150f, 60f, _e1050);
param_216 = vec2<f32>((_e1218 * 3f), ((_e1048 * 5f) + (_e1194 * 3f)));
let _e1431 = noise_f((&param_216));
let _e1442 = (clamp((((0.7f - _e1277) * 1.1f) + 0.06f), 0f, 1f) * exp((_e1195 * mix(9f, 3f, _e1050))));
let _e1458 = hiDay;
let _e1472 = hiInk_f();
let _e1482 = hiLine;
phi_6475_ = mix(_e1417, mix(mix(_e1420, ((_e1420 * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1099 * 0.75f))) + (((_e1099 * (1f - _e1458)) * _e1099) * 0.1f)), vec3(((0.25f + (0.55f * sqrt(_e1095))) * exp((_e1194 * -5f))))), _e1472, vec3((max(smoothstep((mix(1.6f, 2.6f, _e1050) * _e575), (0.72f / _e574), _e1162), ((smoothstep((((_e1421 * _e575) * 1.4f) + 0.02f), 0f, (abs((fract((((_e1194 * _e1421) * (1f + (0.6f * _e1194))) + (1.3f * _e1431))) - 0.5f)) - (0.3f * _e1442))) * mix(0.55f, 0.85f, _e1050)) * smoothstep(0f, 0.1f, _e1442))) * mix(0.55f, 1f, _e1050)))), vec3(_e1482));
}
let _e1486 = phi_6475_;
phi_6474_ = _e1486;
}
let _e1488 = phi_6474_;
param_217 = _e1050;
let _e1491 = hiBase_f((&param_217));
let _e1492 = hiMany;
if (_e1492 == 0f) {
let _e1494 = hiStep;
phi_6476_ = min((_e1050 + _e1494), 1.25f);
} else {
let _e1497 = hiStep;
phi_6476_ = (_e1050 + _e1497);
}
let _e1500 = phi_6476_;
param_218 = _e1500;
let _e1501 = hiBase_f((&param_218));
let _e1502 = (_e1501 - _e1149);
let _e1503 = (_e1491 - _e1502);
let _e1504 = hiMany;
phi_6484_ = _e1503;
phi_6483_ = _e1502;
if (_e1504 < 0f) {
let _e1506 = min(_e1503, 0.1f);
let _e1509 = hiMany;
let _e1511 = hiMany;
phi_6484_ = _e1506;
phi_6483_ = (((_e1491 - _e1506) - _e1149) - ((0.1f * _e1509) * _e1511));
}
let _e1515 = phi_6484_;
let _e1517 = phi_6483_;
let _e1524 = (_e1048 * 5f);
let _e1526 = (*p_6)[1u];
let _e1530 = vec2<f32>((((_e1154 * 1.6f) + ((_e634 * 0.012f) * (1f + (_e1048 * 0.3f)))) + _e1524), ((_e1526 * 6f) - (_e634 * 0.008f)));
param_219 = _e1530;
let _e1531 = noise_f((&param_219));
param_220 = ((_e1530 * vec2<f32>(2.7f, 3.4f)) + vec2<f32>(5f, 5f));
let _e1535 = noise_f((&param_220));
let _e1537 = ((_e1531 * 0.65f) + (_e1535 * 0.35f));
let _e1539 = given.uLow;
let _e1552 = ((_e1517 + (_e1515 * ((0.15f + ((0.5f * _e1539) * (0.5f + (0.5f * _e640)))) + (0.15f * _e640)))) + (((_e1537 - 0.5f) * _e1515) * 1.5f));
let _e1557 = (*p_6)[1u];
param_221 = ((_e1530 * vec2<f32>(4f, 9f)) + vec2<f32>(9f, 9f));
let _e1561 = noise_f((&param_221));
let _e1564 = (smoothstep((_e1552 + (_e1515 * 0.8f)), (_e1552 - (_e1515 * 0.5f)), _e1557) * (0.55f + (0.45f * _e1561)));
let _e1565 = hiSea;
phi_6486_ = _e1537;
phi_6485_ = _e1564;
if (_e1565 > 0f) {
let _e1572 = (*p_6)[1u];
param_222 = vec2<f32>((((_e1154 * mix(5f, 2.2f, _e1050)) + _e1524) + (_e634 * 0.01f)), ((_e1572 - _e1517) * mix(16f, 8f, _e1050)));
let _e1577 = fbm_f((&param_222));
let _e1587 = (((_e1517 + (_e1515 * 0.75f)) + ((mix(0.02f, 0.07f, _e1050) * (_e1577 - 0.35f)) * 1.5f)) + ((0.02f * _e640) * _e1539));
let _e1588 = (*p_6)[1u];
let _e1594 = hiSea;
let _e1598 = (*p_6)[1u];
let _e1603 = hiSea;
phi_6486_ = mix(_e1537, clamp((((_e1577 * 1.6f) - 0.15f) + ((_e1598 - _e1587) * 4f)), 0f, 1f), _e1603);
phi_6485_ = mix(_e1564, (smoothstep(0.006f, -0.02f, (_e1588 - _e1587)) * (0.9f + (0.1f * _e1537))), _e1594);
}
let _e1606 = phi_6486_;
let _e1608 = phi_6485_;
let _e1609 = hiLine;
let _e1611 = hiSea;
let _e1615 = hiPool;
let _e1621 = hiDay;
let _e1622 = hiPaint;
let _e1623 = hiSnow;
let _e1627 = hiSea;
let _e1637 = (0.6f + (0.7f * _e642));
let _e1647 = ((mix(vec3<f32>(0.15f, 0.085f, 0.14f), vec3<f32>(0.016f, 0.03f, 0.06f), vec3(pow(_e1050, 0.7f))) * _e1637) + ((((vec3<f32>(1f, 0.4f, 0.14f) * _e1172) * (0.1f + (0.5f * _e642))) * mix(1f, 0.1f, _e1050)) * (0.7f + _e777)));
let _e1648 = hiSea;
phi_6500_ = _e1647;
if (_e1207 || (_e1648 > 0f)) {
param_223 = ((mix(vec3<f32>(0.2f, 0.13f, 0.17f), vec3<f32>(0.08f, 0.08f, 0.08f), vec3(_e1050)) * _e1637) + (((vec3<f32>(0.8f, 0.35f, 0.15f) * _e1172) * 0.35f) * _e642));
param_224 = mix(vec3<f32>(0.95f, 0.95f, 0.95f), _e1030, vec3<f32>(0.4f, 0.4f, 0.4f));
param_225 = vec3<f32>(0.03f, 0.045f, 0.08f);
let _e1659 = hiHour_f((&param_223), (&param_224), (&param_225));
let _e1663 = hiSea;
phi_6500_ = mix(_e1647, (_e1659 * (0.55f + (0.7f * _e1606))), vec3(max(_e668, _e1663)));
}
let _e1668 = phi_6500_;
let _e1675 = hiDay;
let _e1677 = hiLine;
let _e1682 = (_e1668 + ((((_e1103 * _e1095) * mix(0.6f, 0.35f, _e1050)) * (0.35f + (1.1f * _e1606))) * (1f - ((0.6f * _e1675) * (1f - _e1677)))));
let _e1683 = hiDay;
phi_6501_ = _e1682;
if (_e1683 > 0f) {
let _e1688 = hiDay;
phi_6501_ = mix(_e1682, (_e1682 * (vec3<f32>(0.45f, 0.45f, 0.45f) + (_e1099 * 0.8f))), vec3(((_e1688 * 0.8f) * clamp((_e1095 * 1.2f), 0f, 1f))));
}
let _e1696 = phi_6501_;
let _e1697 = hiLine;
phi_6504_ = _e1696;
if (_e1697 > 0f) {
let _e1699 = hiPaper_f();
let _e1702 = hiDay;
let _e1708 = hiDay;
let _e1714 = hiLine;
phi_6504_ = mix(_e1696, ((_e1699 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e1099 * 0.75f)), vec3((_e1702 * clamp(_e1095, 0f, 1f))))) + (((_e1103 * (1f - _e1708)) * _e1095) * 0.3f)), vec3(_e1714));
}
let _e1718 = phi_6504_;
let _e1719 = (*p_6)[0u];
let _e1721 = (*p_6)[1u];
let _e1726 = length(vec2<f32>((_e1719 - (-0.28f + (0.25f * _e1014))), (((_e1721 - _e1552) + 0.02f) * 2.4f)));
let _e1729 = hiStep;
let _e1732 = max(0f, (1f - (abs((_e1050 - 0.6f)) / _e1729)));
let _e1735 = hiStep;
let _e1738 = max(0f, (1f - (abs((_e1050 - 0.8f)) / _e1735)));
phi_6505_ = _e1718;
if (_e1732 > 0.001f) {
let _e1742 = given.uKind[4i];
let _e1745 = hiDay;
let _e1751 = given.uHits;
phi_6505_ = (_e1718 + ((((mix(mix(vec3<f32>(1f, 0.8f, 0.55f), _e1742, vec3<f32>(0.35f, 0.35f, 0.35f)), (_e1742 - vec3<f32>(0.45f, 0.45f, 0.45f)), vec3((_e1745 * 0.8f))) * _e1732) * _e1751) * 1.5f) * exp(((-(_e1726) * _e1726) * 24f))));
}
let _e1761 = phi_6505_;
let _e1762 = (*p_6)[0u];
let _e1765 = (*p_6)[1u];
let _e1770 = length(vec2<f32>(((_e1762 - (-1.1f + (2.2f * (1f - _e1018)))) * 0.8f), (((_e1765 - _e1552) + 0.02f) * 2.6f)));
phi_6514_ = _e1761;
if (_e1738 > 0.001f) {
phi_6514_ = (_e1761 + ((((vec3<f32>(1f, 0.75f, 0.5f) * _e1738) * _e1018) * 1.1f) * exp(((-(_e1770) * _e1770) * 14f))));
}
let _e1782 = phi_6514_;
local_27 = mix(mix(_e1141, _e1488, vec3(_e1164)), _e1782, vec3(((_e1608 * (((1f - ((0.85f * _e1609) * (1f - _e1611))) * (1f - ((0.5f * _e1615) * step(_e1050, 0.65f)))) * (1f - ((0.55f * max(_e1621, max(_e1622, _e1623))) * (1f - _e1627))))) * 0.88f)));
continue;
} else {
break;
}
continuing {
let _e1923 = local_27;
phi_6434_ = _e1923;
let _e1926 = local_28;
phi_6398_ = _e1926;
phi_6388_ = (_e1046 + 1i);
}
}
let _e1787 = (*p_6)[0u];
let _e1789 = (_e1787 + (_e636 * 3.2f));
param_226 = ((_e1789 * 0.8f) + 40f);
param_227 = 3f;
let _e1792 = hiN1_f((&param_226), (&param_227));
param_228 = (_e1789 * 2.6f);
param_229 = 9f;
let _e1796 = hiN1_f((&param_228), (&param_229));
param_230 = (_e1789 * 5f);
param_231 = 1f;
let _e1801 = hiN1_f((&param_230), (&param_231));
let _e1803 = ((_e1789 * 23f) + (2.5f * _e1801));
param_232 = floor(_e1803);
let _e1811 = hiH1_f((&param_232));
let _e1812 = (max(0f, (1f - (2.5f * abs((fract(_e1803) - 0.5f))))) * _e1811);
param_233 = (_e1789 * 14f);
param_234 = 2f;
let _e1815 = hiN1_f((&param_233), (&param_234));
let _e1817 = ((_e1789 * 61f) + (2f * _e1815));
param_235 = (floor(_e1817) + 9f);
let _e1826 = hiH1_f((&param_235));
param_236 = (_e1789 * 2f);
param_237 = 5f;
let _e1829 = hiN1_f((&param_236), (&param_237));
param_238 = (0.3f + (0.7f * smoothstep(0.3f, 0.7f, _e1829)));
param_239 = 1.9f;
let _e1833 = hiWood_f((&param_238), (&param_239));
let _e1841 = hiHigh;
let _e1842 = hiPool;
let _e1844 = hiSea;
let _e1845 = hiGrow;
let _e1850 = ((((-0.5f + (0.1f * _e1792)) + (0.03f * _e1796)) + (((((0.11f * _e1812) * _e1812) * _e1812) + (0.025f * (max(0f, (1f - (2.5f * abs((fract(_e1817) - 0.5f))))) * _e1826))) * _e1833)) - (0.2f * max(max(_e1841, _e1842), (_e1844 * (1f - _e1845)))));
phi_6539_ = vec3<f32>(0.002f, 0.004f, 0.006f);
if (_e668 > 0f) {
let _e1854 = given.uKind[0i];
let _e1857 = hiPaint;
let _e1860 = hiSnow;
let _e1868 = (*p_6)[1u];
param_240 = vec2<f32>((_e1789 * 60f), ((_e1850 - _e1868) * 70f));
let _e1872 = noise_f((&param_240));
let _e1876 = hiGrow;
phi_6539_ = mix(vec3<f32>(0.002f, 0.004f, 0.006f), (((mix(mix(vec3<f32>(0.05f, 0.065f, 0.04f), ((_e1854 * _e1854) * 0.7f), vec3(_e1857)), vec3<f32>(0.75f, 0.8f, 0.88f), vec3(_e1860)) * ((_e1037 * 0.55f) + (_e1038 * 0.5f))) * (0.7f + (0.5f * _e1872))) * (1f - (0.6f * _e1876))), vec3(_e668));
}
let _e1883 = phi_6539_;
let _e1884 = hiLine;
phi_6544_ = _e1883;
if (_e1884 > 0f) {
let _e1886 = hiPaper_f();
let _e1887 = hiInk_f();
let _e1889 = (*p_6)[1u];
let _e1894 = hiLine;
phi_6544_ = mix(_e1883, mix(_e1886, _e1887, vec3(smoothstep((3.6000001f / _e574), _e575, (_e1850 - _e1889)))), vec3(_e1894));
}
let _e1898 = phi_6544_;
let _e1900 = (*p_6)[1u];
let _e1905 = local_24;
return mix(_e1905, _e1898, vec3(smoothstep((-1.2f / _e574), _e575, (_e1850 - _e1900))));
}
fn hiRead_f() {
var phi_6368_: f32;
let _e468 = given.uOwn[0i];
hiDay = max(_e468, 0f);
hiNight = max(-(_e468), 0f);
let _e474 = given.uOwn[1i];
hiJag = max(_e474, 0f);
hiFlat = max(-(_e474), 0f);
let _e480 = given.uOwn[3i];
hiPaint = max(_e480, 0f);
hiLine = max(-(_e480), 0f);
let _e486 = given.uOwn[4i];
hiPool = max(_e486, 0f);
hiSea = max(-(_e486), 0f);
let _e492 = given.uOwn[5i];
hiHigh = max(_e492, 0f);
hiLow = max(-(_e492), 0f);
let _e498 = given.uOwn[6i];
hiGrow = max(_e498, 0f);
hiSnow = max(-(_e498), 0f);
let _e504 = given.uOwn[7i];
hiDisc = max(_e504, 0f);
hiLid = max(-(_e504), 0f);
let _e510 = given.uOwn[2i];
if (_e510 > 0f) {
phi_6368_ = (0.2f / (1f + (0.8f * _e510)));
} else {
phi_6368_ = (0.2f / (1f + (0.55f * _e510)));
}
let _e519 = phi_6368_;
hiStep = _e519;
let _e520 = hiHigh;
let _e522 = hiLow;
hiUp = ((0.27f * _e520) - (0.2f * _e522));
hiMany = _e510;
return;
}
fn render_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_241: vec2<f32>;
var param_242: vec2<f32>;
var param_243: vec3<f32>;
var phi_6781_: vec3<f32>;
hiRead_f();
let _e471 = given.uVar;
if (_e471 < 0.5f) {
let _e473 = (*p_7);
param_241 = _e473;
let _e474 = hiDawn_f((&param_241));
phi_6781_ = _e474;
} else {
let _e475 = (*p_7);
param_242 = _e475;
let _e476 = hiDunes_f((&param_242));
phi_6781_ = _e476;
}
let _e478 = phi_6781_;
param_243 = _e478;
let _e479 = screenOf_f((&param_243));
return _e479;
}
fn worldStand_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_244: f32;
var phi_6782_: f32;
let _e470 = given.uStand[0u];
param_244 = _e470;
let _e471 = rot_f((&param_244));
let _e472 = (*p_8);
(*p_8) = (_e471 * _e472);
let _e476 = given.uBend[0u];
if (_e476 > 1.5f) {
let _e478 = (6.2831855f / _e476);
let _e479 = (*p_8);
let _e480 = length(_e479);
if (_e480 > 0.00001f) {
let _e483 = (*p_8)[1u];
let _e485 = (*p_8)[0u];
phi_6782_ = atan2(_e483, _e485);
} else {
phi_6782_ = 0f;
}
let _e488 = phi_6782_;
let _e495 = abs(((_e488 - (floor((_e488 / _e478)) * _e478)) - (3.1415927f / _e476)));
(*p_8) = (vec2<f32>(cos(_e495), sin(_e495)) * _e480);
}
let _e502 = given.uBend[1u];
let _e504 = (*p_8);
let _e505 = (*p_8);
let _e510 = (*p_8);
(*p_8) = (_e510 * max(0.2f, (1f + ((0.55f * _e502) * dot(_e504, _e505)))));
let _e514 = given.uBend[2u];
let _e517 = (*p_8)[1u];
let _e520 = given.uTime;
let _e524 = (*p_8)[1u];
let _e532 = (*p_8)[0u];
let _e537 = (*p_8)[0u];
let _e546 = (*p_8);
(*p_8) = (_e546 + (vec2<f32>((sin(((_e517 * 9f) + (_e520 * 0.53f))) + (0.6f * sin(((_e524 * 21f) - (_e520 * 0.71f))))), (sin(((_e532 * 8f) - (_e520 * 0.47f))) + (0.6f * sin(((_e537 * 19f) + (_e520 * 0.67f)))))) * (0.02f * _e514)));
let _e548 = (*p_8);
let _e551 = given.uStand[3u];
let _e555 = given.uStand;
return ((_e548 / vec2(_e551)) + _e555.yz);
}
fn main_1() {
var param_245: vec2<f32>;
var param_246: vec2<f32>;
var param_247: vec3<f32>;
var param_248: vec2<f32>;
var param_249: vec3<f32>;
var param_250: f32;
var param_251: vec3<f32>;
var param_252: vec2<f32>;
var phi_6359_: vec2<f32>;
var phi_6360_: vec3<f32>;
let _e475 = gl_FragCoord_1[0u];
let _e478 = given.uRes[1u];
let _e480 = gl_FragCoord_1[1u];
let _e482 = gl_FragCoord_1;
let _e487 = vec4<f32>(_e475, (_e478 - _e480), _e482.z, _e482.w).xy;
let _e489 = given.uRes;
let _e493 = ((_e487 - (_e489 * 0.5f)) / vec2(_e478));
let _e495 = given.uSize;
let _e498 = (_e493 / vec2((0.5f + _e495)));
let _e500 = given.uWorld;
let _e501 = (_e500 > 0.5f);
phi_6359_ = _e498;
if _e501 {
param_245 = _e498;
let _e502 = worldStand_f((&param_245));
phi_6359_ = _e502;
}
let _e504 = phi_6359_;
param_246 = _e504;
let _e505 = render_f((&param_246));
let _e506 = max(_e505, vec3<f32>(0f, 0f, 0f));
phi_6360_ = _e506;
if _e501 {
param_247 = _e506;
param_248 = _e493;
let _e507 = worldColour_f((&param_247), (&param_248));
phi_6360_ = _e507;
}
let _e509 = phi_6360_;
param_249 = _e509;
let _e511 = given.uHue;
param_250 = _e511;
let _e512 = hueShift_f((&param_249), (&param_250));
param_251 = _e512;
let _e513 = grade_f((&param_251));
let _e515 = given.uTime;
param_252 = (_e487 + vec2((fract(_e515) * 91.7f)));
let _e520 = hash21_f((&param_252));
let _e525 = clamp((_e513 + vec3(((_e520 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e525.x, _e525.y, _e525.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
