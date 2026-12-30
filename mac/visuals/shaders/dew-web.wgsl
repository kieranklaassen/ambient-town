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
var<private> dwPx: f32;
var<private> dwFog: f32;
var<private> dwNight: f32;
var<private> dwRose: f32;
var<private> dwGreen: f32;
var<private> dwCue: f32;
var<private> dwSunC: vec3<f32>;
var<private> dwHaze: vec3<f32>;
var<private> dwCool: vec3<f32>;
var<private> dwEarth: vec3<f32>;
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
var phi_6008_: bool;
let _e438 = given.uCalm;
let _e439 = (_e438 <= 0f);
phi_6008_ = _e439;
if _e439 {
let _e441 = given.uPull;
phi_6008_ = (_e441 <= 0f);
}
let _e444 = phi_6008_;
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
var phi_6672_: f32;
var phi_6673_: vec3<f32>;
var phi_6674_: f32;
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
phi_6672_ = _e458;
if (_e461 > 0f) {
let _e463 = (*c_5);
(*c_5) = max((_e463 + vec3((_e461 * (1f - (2f * min(_e458, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e471 = (*c_5);
param_3 = _e471;
let _e472 = worldLight_f((&param_3));
phi_6672_ = _e472;
}
let _e474 = phi_6672_;
let _e476 = given.uToned;
if (_e476 > 0f) {
let _e478 = clamp(_e474, 0f, 1f);
if (_e478 < 0.5f) {
let _e482 = given.uTones[0i];
let _e485 = given.uTones[1i];
phi_6673_ = mix(_e482, _e485, vec3(smoothstep(0f, 0.5f, _e478)));
} else {
let _e491 = given.uTones[1i];
let _e494 = given.uTones[2i];
phi_6673_ = mix(_e491, _e494, vec3(smoothstep(0.5f, 1f, _e478)));
}
let _e499 = phi_6673_;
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
phi_6674_ = mix(1f, (1f - _e524), -(_e526));
} else {
phi_6674_ = mix(1f, _e524, _e526);
}
let _e533 = phi_6674_;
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
fn hash22_f(p_2: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_5: vec2<f32>;
var param_6: vec2<f32>;
let _e436 = (*p_2);
param_5 = _e436;
let _e437 = hash21_f((&param_5));
let _e438 = (*p_2);
param_6 = ((_e438 + vec2(_e437)) + vec2<f32>(17.3f, 17.3f));
let _e442 = hash21_f((&param_6));
return vec2<f32>(_e437, _e442);
}
fn dwSpine_f(q_1: ptr<function, vec2<f32>>, slant: ptr<function, f32>, k: ptr<function, f32>, px: ptr<function, f32>) -> f32 {
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e440 = (*q_1)[1u];
let _e442 = (*q_1)[0u];
let _e443 = (*slant);
let _e447 = (*q_1)[0u];
let _e450 = (*k);
let _e454 = ((_e442 + (_e443 * _e440)) + (2.2f * sin((((_e440 * 0.11f) + (_e447 * 0.08f)) + _e450))));
let _e455 = floor(_e454);
let _e456 = (*k);
param_7 = vec2<f32>(_e455, _e456);
let _e458 = hash21_f((&param_7));
let _e461 = ((_e440 * 0.4f) + (_e458 * 17f));
let _e463 = (*k);
param_8 = vec2<f32>(floor(_e461), (_e455 + _e463));
let _e466 = hash21_f((&param_8));
let _e467 = fract(_e461);
let _e477 = (*px);
let _e487 = (*px);
return (((clamp((((((0.14f * (1f - _e467)) + 0.02f) - abs(((fract(_e454) - 0.3f) - (0.4f * _e466)))) / (_e477 + 0.1f)) + 0.5f), 0f, 1f) * smoothstep(0f, 0.1f, _e467)) * (0.1f + (0.9f * _e466))) * clamp((1.3f - _e487), 0f, 1f));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e434 = (*n);
return fract((sin((_e434 * 127.1f)) * 43758.547f));
}
fn dwHash_f(n_1: ptr<function, f32>) -> f32 {
var param_9: f32;
let _e435 = (*n_1);
param_9 = ((_e435 - (floor((_e435 / 977f)) * 977f)) + 0.37f);
let _e441 = hash11_f((&param_9));
return _e441;
}
fn dwSprig_f(q_2: ptr<function, vec2<f32>>, k_1: ptr<function, f32>, px_1: ptr<function, f32>) -> f32 {
var param_10: f32;
var id: vec2<f32>;
var f: vec2<f32>;
var h_1: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
let _e443 = (*q_2)[1u];
let _e444 = floor(_e443);
let _e450 = (*k_1);
param_10 = ((_e444 + _e450) + 50f);
let _e453 = dwHash_f((&param_10));
let _e457 = (*q_2)[0u];
(*q_2)[0u] = (_e457 + ((0.5f * (_e444 - (floor((_e444 / 2f)) * 2f))) + (0.6f * _e453)));
let _e459 = (*q_2)[0u];
let _e461 = vec2<f32>(floor(_e459), _e444);
id = _e461;
let _e462 = (*q_2)[0u];
let _e465 = (*q_2)[1u];
f = vec2<f32>((fract(_e462) - 0.5f), (fract(_e465) + 0.22f));
let _e469 = (*k_1);
param_11 = (_e461 + vec2(_e469));
let _e472 = hash22_f((&param_11));
h_1 = _e472;
let _e474 = h_1[0u];
let _e478 = f[0u];
f[0u] = (_e478 + (0.3f * (_e474 - 0.5f)));
let _e480 = f;
let _e481 = length(_e480);
let _e482 = f[0u];
let _e484 = f[1u];
let _e487 = h_1[1u];
let _e491 = ((atan2(_e482, _e484) + (0.5f * (_e487 - 0.5f))) * 6f);
let _e495 = id[0u];
let _e498 = id[1u];
let _e501 = (*k_1);
param_12 = vec2<f32>((floor(_e491) + 9f), (((_e495 * 7f) + (_e498 * 13f)) + _e501));
let _e504 = hash21_f((&param_12));
let _e509 = (0.036f * (1f - (_e481 / (0.7f + (0.5f * _e504)))));
let _e518 = (*px_1);
let _e527 = f[0u];
let _e532 = h_1[1u];
let _e536 = (*px_1);
return (((((clamp((((_e509 - ((abs(((fract(_e491) - 0.3f) - (0.4f * _e504))) * 0.16666667f) * _e481)) / (_e518 + 0.012f)) + 0.3f), 0f, 1f) * step(0f, _e509)) * smoothstep(0.1f, 0.3f, _e481)) * (1f - smoothstep(0.36f, 0.5f, abs(_e527)))) * (0.3f + (0.7f * _e532))) * clamp((1.3f - (8f * _e536)), 0f, 1f));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
let _e439 = (*p_3);
let _e440 = floor(_e439);
let _e441 = (*p_3);
let _e442 = fract(_e441);
f_1 = ((_e442 * _e442) * (vec2<f32>(3f, 3f) - (_e442 * 2f)));
param_13 = _e440;
let _e447 = hash21_f((&param_13));
param_14 = (_e440 + vec2<f32>(1f, 0f));
let _e449 = hash21_f((&param_14));
let _e451 = f_1[0u];
param_15 = (_e440 + vec2<f32>(0f, 1f));
let _e454 = hash21_f((&param_15));
param_16 = (_e440 + vec2<f32>(1f, 1f));
let _e456 = hash21_f((&param_16));
let _e457 = f_1[0u];
let _e460 = f_1[1u];
return mix(mix(_e447, _e449, _e451), mix(_e454, _e456, _e457), _e460);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_285_: bool;
var phi_292_: bool;
var phi_299_: bool;
let _e435 = (*uv)[0u];
let _e436 = (_e435 < 0f);
phi_285_ = _e436;
if !(_e436) {
let _e438 = (*uv)[0u];
phi_285_ = (_e438 > 1f);
}
let _e441 = phi_285_;
phi_292_ = _e441;
if !(_e441) {
let _e444 = (*uv)[1u];
phi_292_ = (_e444 < 0f);
}
let _e447 = phi_292_;
phi_299_ = _e447;
if !(_e447) {
let _e450 = (*uv)[1u];
phi_299_ = (_e450 > 1f);
}
let _e453 = phi_299_;
if _e453 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e454 = (*uv);
let _e455 = textureSample(uMapT, uMapS, _e454);
return _e455;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e434 = (*a);
let _e435 = cos(_e434);
let _e436 = (*a);
let _e437 = sin(_e436);
return mat2x2<f32>(vec2<f32>(_e435, -(_e437)), vec2<f32>(_e437, _e435));
}
fn dwTop_f(x: ptr<function, f32>, k_2: ptr<function, f32>) -> f32 {
let _e435 = (*x);
let _e437 = (*k_2);
let _e439 = (*x);
let _e441 = (*k_2);
let _e450 = (*x);
let _e452 = (*k_2);
let _e459 = (*x);
let _e461 = (*k_2);
return ((0.07f + ((0.24f * abs(sin((((_e435 * 2.6f) + _e437) + (1.1f * sin(((_e439 * 1.3f) + (_e441 * 2f)))))))) * (0.65f + (0.35f * sin(((_e450 * 0.9f) + _e452)))))) + (0.1f * abs(sin(((_e459 * 7.1f) + (_e461 * 4f))))));
}
fn dwSheet_f(X: ptr<function, f32>, Y: ptr<function, f32>, k_3: ptr<function, i32>, px_2: ptr<function, f32>, p_4: ptr<function, vec2<f32>>, sd: ptr<function, f32>, struck: ptr<function, vec3<f32>>) -> vec4<f32> {
var param_17: vec2<f32>;
var l: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var m: vec2<f32>;
var param_21: f32;
var param_22: f32;
var pc: vec4<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: vec2<f32>;
var dh: vec2<f32>;
var param_26: vec2<f32>;
var param_27: vec2<f32>;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: vec2<f32>;
var phi_6583_: f32;
var phi_6586_: f32;
var phi_6584_: f32;
let _e460 = given.uTime;
let _e463 = given.uOwn[3i];
let _e464 = (*k_3);
let _e465 = f32(_e464);
let _e467 = (*X);
let _e469 = floor((_e467 * 2.7777777f));
let _e470 = (*X);
let _e472 = ((_e470 * 2.7777777f) - _e469);
param_17 = vec2<f32>(_e469, ((_e465 * 3f) + 1f));
let _e476 = hash21_f((&param_17));
let _e478 = fract((_e476 * 53.7f));
let _e480 = fract((_e476 * 331.9f));
let _e483 = given.uOwn[4i];
let _e491 = (smoothstep(-0.03f, 0.03f, ((0.82f - (0.62f * _e483)) - _e480)) * smoothstep(0f, 0.12f, min(_e472, (1f - _e472))));
if (_e491 < 0.01f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e496 = (((_e469 + 0.38f) + (0.24f * _e478)) * 0.36f);
let _e509 = ((((0.09f + ((0.07f * _e476) * _e478)) + (0.03f * fract((_e476 * 17f)))) * (1f - (0.15f * _e483))) * (1f + (0.28f * _e463)));
let _e510 = (*X);
let _e512 = (*Y);
param_18 = _e496;
param_19 = (_e465 * 13f);
let _e513 = dwTop_f((&param_18), (&param_19));
l = (vec2<f32>((_e510 - _e496), (((_e512 - _e513) + 0.02f) + (0.24f * _e480))) / vec2(_e509));
let _e522 = l[1u];
if (abs(_e522) > 1.5f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e526 = l[0u];
let _e527 = l[0u];
let _e530 = max((1f - (_e526 * _e527)), 0f);
let _e532 = given.uDrone;
let _e542 = l[1u];
l[1u] = (_e542 + ((((0.06f + (0.08f * _e532)) * sin(((_e460 * 0.4f) + (_e476 * 40f)))) * _e530) * _e530));
let _e544 = (_e478 - 0.5f);
param_20 = (0.9f * _e544);
let _e546 = rot_f((&param_20));
let _e547 = l;
l = (_e546 * _e547);
let _e553 = (*k_3);
let _e559 = l[0u];
let _e560 = l[1u];
let _e567 = vec2<f32>(_e559, ((_e560 + (((((0.22f + (0.3f * _e480)) + (0.26f * _e463)) * select(0.5f, 1.1f, (_e553 < 3i))) * _e530) * _e530)) / (0.34f + (0.22f * fract((_e476 * 71f))))));
m = _e567;
let _e569 = (length(_e567) + 0.001f);
let _e571 = m[1u];
let _e573 = m[0u];
let _e577 = ((atan2(_e571, (_e573 + 0.00001f)) * 0.15915494f) + 0.5f);
let _e586 = (fract(((_e577 + (0.07f * sin(((6.2831855f * _e577) + (_e476 * 60f))))) + _e478)) * 7f);
let _e587 = floor(_e586);
let _e588 = fract(_e586);
let _e589 = (_e476 * 400f);
param_21 = (_e587 + _e589);
let _e591 = dwHash_f((&param_21));
let _e594 = (_e587 + 1f);
param_22 = ((_e594 - (floor((_e594 / 7f)) * 7f)) + _e589);
let _e600 = dwHash_f((&param_22));
let _e609 = (_e569 / (mix((0.55f + (0.45f * _e591)), (0.55f + (0.45f * _e600)), _e588) * (1f - (0.22f * sin((3.1415927f * _e588))))));
let _e610 = (*px_2);
let _e611 = (_e610 / _e509);
let _e612 = (2f * _e611);
let _e616 = (1f - smoothstep((1f - _e612), (1f + _e612), _e609));
let _e617 = (*k_3);
phi_6583_ = 0f;
if (_e617 < 4i) {
phi_6583_ = (((1f - smoothstep((0.3f * _e611), ((1.3f * _e611) + 0.006f), ((min(_e588, (1f - _e588)) * _e569) * 0.9f))) * (1f - smoothstep(1f, 1.9f, _e609))) * 0.4f);
}
let _e633 = phi_6583_;
if ((_e616 + _e633) < 0.01f) {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e637 = (*p_4)[0u];
param_23 = vec2<f32>((0.5f + (_e637 * 0.56179774f)), (1f - (_e465 * 0.15384616f)));
let _e643 = piece_f((&param_23));
pc = _e643;
let _e645 = pc[3u];
let _e647 = clamp((_e645 * 1.5f), 0f, 1f);
let _e648 = (*sd);
let _e651 = exp((_e648 * -1.6f));
let _e652 = m[1u];
let _e654 = (1f - smoothstep(-0.9f, 0.6f, _e652));
let _e656 = abs((1f - _e609));
let _e659 = exp((_e656 * -14f));
let _e660 = (*k_3);
phi_6586_ = 0.5f;
if (_e660 < 4i) {
let _e665 = ((_e567 * 8f) + vec2((_e476 * 30f)));
param_24 = _e665;
let _e666 = noise_f((&param_24));
param_25 = ((_e665.yx * 1.9f) + vec2<f32>(9f, 9f));
let _e672 = noise_f((&param_25));
let _e683 = (_e567 * vec2<f32>(20f, 13f));
param_26 = (floor(_e683) + vec2((_e476 * 91f)));
let _e688 = hash22_f((&param_26));
dh = _e688;
let _e699 = given.uTexture;
let _e706 = dh[0u];
phi_6586_ = (mix(0.45f, max((1f - smoothstep(0f, 0.12f, abs((_e666 - 0.5f)))), (1f - smoothstep(0f, 0.14f, abs((_e672 - 0.5f))))), (1f - (0.22f * _e465))) + ((((1f - smoothstep(0.06f, (0.2f + (_e611 * 20f)), length(((fract(_e683) - vec2<f32>(0.25f, 0.25f)) - (_e688 * 0.5f))))) * (0.8f + (1.5f * _e699))) * (1f + _e463)) * step(0.5f, _e706)));
}
let _e711 = phi_6586_;
let _e712 = (*k_3);
if (_e712 < 2i) {
let _e714 = (*X);
let _e715 = (*Y);
let _e720 = (*px_2);
param_27 = (vec2<f32>(_e714, _e715) * 26f);
param_28 = (1.4f * _e544);
param_29 = (_e465 + 30f);
param_30 = (_e720 * 26f);
let _e722 = dwSpine_f((&param_27), (&param_28), (&param_29), (&param_30));
phi_6584_ = _e722;
} else {
phi_6584_ = 0f;
}
let _e724 = phi_6584_;
let _e725 = m[0u];
let _e729 = m[1u];
let _e731 = m[0u];
param_31 = vec2<f32>(((_e725 * 2.5f) + (_e476 * 50f)), ((_e729 * 5f) + (_e731 * 3f)));
let _e735 = noise_f((&param_31));
let _e764 = dwCool;
let _e766 = dwHaze;
let _e780 = (((_e764 * 2.1f) + (_e766 * (0.5f + (2.6f * _e651)))) * (((0.35f + (0.5f * _e659)) + ((0.5f * _e654) * _e735)) + ((0.6f * _e711) * (0.4f + _e651))));
let _e781 = _e643.xyz;
let _e783 = pc[0u];
let _e785 = pc[1u];
let _e787 = pc[2u];
let _e792 = (_e781 / vec3(max(max(_e783, max(_e785, _e787)), 0.03f)));
let _e802 = given.uEnergy;
let _e811 = given.uBands[i32((_e478 * 15.99f))];
let _e815 = given.uKeys;
let _e825 = (*p_4)[0u];
let _e829 = given.uLoop;
let _e830 = (((_e825 * 0.5f) + 0.5f) - _e829);
let _e831 = dwSunC;
let _e834 = given.uKind[3i];
let _e845 = given.uPhrase;
let _e848 = (*struck);
let _e852 = (((mix(_e780, (_e780 * (vec3<f32>(0.25f, 0.25f, 0.25f) + ((_e792 * 1.3f) * _e792))), vec3((_e647 * 0.7f))) + ((_e781 * _e647) * (0.15f + (0.5f * _e802)))) * ((1f + (0.8f * _e811)) + ((1.2f * _e815) * smoothstep(0.6f, 1f, sin(((_e476 * 70f) + (_e460 * 0.6f))))))) + (((((mix(_e831, _e834, vec3<f32>(0.6f, 0.6f, 0.6f)) * exp(((-(_e830) * _e830) * 60f))) * sin((3.1415927f * _e829))) * _e845) * 1.2f) + (_e848 * (0.4f + _e711))));
return vec4<f32>(_e852.x, _e852.y, _e852.z, (clamp(max(((((_e616 * ((((0.24f + ((0.36f * _e654) * _e735)) + (0.36f * _e659)) + ((0.36f * _e735) * _e735)) + (0.2f * _e711))) * (1f - (0.7f * _e724))) * ((1f + (0.72f * min(_e463, 0f))) + (0.4f * max(_e463, 0f)))) * smoothstep(0f, 0.35f, length((_e567 - vec2<f32>((0.15f - (0.3f * _e478)), 0.1f))))), _e633), 0f, 1f) * _e491));
}
fn dwWheel_f(q_3: ptr<function, vec2<f32>>, R: ptr<function, f32>, px_3: ptr<function, f32>) -> f32 {
var param_32: f32;
var phi_6582_: f32;
let _e437 = (*q_3);
let _e439 = (length(_e437) + 0.0001f);
let _e441 = (*q_3)[1u];
let _e443 = (*q_3)[0u];
let _e444 = atan2(_e441, _e443);
phi_6582_ = _e444;
if (_e444 < 0f) {
phi_6582_ = (_e444 + 6.2831855f);
}
let _e448 = phi_6582_;
let _e449 = (*R);
if (_e439 > (_e449 * 1.9f)) {
return 0f;
}
let _e453 = (_e448 * 3.023944f);
let _e454 = floor(_e453);
let _e456 = (fract(_e453) - 0.5f);
let _e458 = (_e456 * 0.330694f);
let _e459 = (*px_3);
let _e461 = max(0.0008f, (_e459 * 0.6f));
let _e463 = (0.5f - abs(_e456));
let _e468 = (*R);
let _e478 = (_e468 * ((1f + (0.18f * sin(((_e448 * 2f) + 0.6f)))) + (0.06f * sin((_e448 * 5f)))));
let _e480 = floor((_e453 + 0.5f));
let _e484 = (_e480 - (floor((_e480 / 19f)) * 19f));
let _e492 = given.uBands[i32(min(_e484, 15f))];
let _e499 = (*R);
let _e517 = ((_e439 * cos(_e458)) + ((((0.05f * _e439) * (0.25f - (_e456 * _e456))) * 4f) * sin(_e448)));
let _e518 = (*R);
let _e519 = (_e518 * 0.09090909f);
let _e525 = (((_e517 / _e519) - (((_e454 + _e456) + 0.5f) * 0.05263158f)) + 0.5f);
param_32 = (((floor(_e525) * 19f) + _e454) + 20f);
let _e530 = dwHash_f((&param_32));
let _e543 = (_e461 * (0.8f + (0.9f * (0.5f + (0.5f * cos(((_e439 * _e458) * 520f)))))));
return max((((1f - smoothstep((0.3f * _e461), (_e461 * 1.3f), (_e439 * sin((_e463 * 0.330694f))))) * (1f - smoothstep((_e478 - 0.002f), (_e478 + 0.004f), (_e439 - (step(0.78f, fract((_e484 * 0.382f))) * _e499))))) * (0.75f + (0.25f * _e492))), (((((1f - smoothstep((0.3f * _e543), (_e543 * 1.2f), (abs((fract(_e525) - 0.5f)) * _e519))) * 0.9f) * step(0.12f, _e530)) * (1f - smoothstep((_e478 - 0.006f), _e478, _e517))) * smoothstep(0.018f, 0.026f, _e439)));
}
fn dwGorse_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var S: vec2<f32>;
var o: vec2<f32>;
var param_33: f32;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var c_6: vec2<f32>;
var param_38: f32;
var param_39: vec2<f32>;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var web: vec4<f32>;
var param_44: f32;
var param_45: f32;
var param_46: i32;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: vec3<f32>;
var param_51: f32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: f32;
var param_56: vec2<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: vec2<f32>;
var param_61: f32;
var param_62: f32;
var param_63: vec2<f32>;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: f32;
var fh: vec2<f32>;
var param_77: vec2<f32>;
var fc: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: f32;
var param_81: vec2<f32>;
var phi_6595_: f32;
var phi_6589_: i32;
var phi_6656_: f32;
var phi_6594_: f32;
var phi_6596_: vec3<f32>;
var phi_6592_: f32;
var phi_6591_: f32;
var phi_6590_: i32;
var phi_6599_: vec3<f32>;
var phi_6598_: f32;
var phi_6637_: vec3<f32>;
var phi_6630_: f32;
var phi_6601_: f32;
var phi_6606_: f32;
var phi_6605_: f32;
var phi_6614_: vec3<f32>;
var phi_6612_: f32;
var phi_6615_: vec3<f32>;
var phi_6647_: vec3<f32>;
var phi_6645_: f32;
var phi_6646_: vec3<f32>;
var phi_6644_: f32;
var phi_6654_: vec3<f32>;
var phi_6648_: f32;
var phi_6655_: f32;
var phi_6653_: vec3<f32>;
var local: f32;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: f32;
let _e490 = given.uTime;
let _e493 = given.uOwn[2i];
let _e496 = given.uOwn[3i];
let _e499 = given.uOwn[5i];
let _e501 = smoothstep(0f, 1f, -(_e499));
let _e504 = given.uRes[0u];
let _e506 = dwPx;
let _e508 = min(0.36f, ((0.22f * _e504) * _e506));
let _e511 = dwCue;
let _e514 = clamp(_e499, 0f, 1f);
let _e517 = vec2<f32>(mix(-(_e508), _e508, _e501), ((0.17f + (0.03f * _e511)) + (0.04f * _e514)));
S = _e517;
let _e520 = (*p_5);
let _e522 = length((_e520 - _e517));
let _e524 = given.uPad;
let _e528 = given.uCue;
let _e529 = (0.8f * _e528);
let _e532 = given.uMic;
let _e535 = dwHaze;
let _e537 = dwFog;
let _e546 = exp((_e522 * -1.7f));
let _e549 = (((_e535 * (((0.8f + (0.6f * _e524)) + _e529) + (0.3f * _e532))) * (1f - (0.6f * _e537))) * ((0.8f * exp((_e522 * -5f))) + (0.35f * _e546)));
let _e550 = dwCool;
let _e552 = (*p_5)[1u];
let _e556 = dwHaze;
let _e565 = dwSunC;
let _e568 = dwFog;
let _e574 = (*p_5);
let _e578 = given.uDrone;
let _e580 = (0.004f * (_e578 + 0.3f));
let _e582 = (*p_5);
let _e588 = (((_e574 - _e517) + vec2<f32>(0.012f, -0.005f)) + (sin(((vec2<f32>(0.3f, 0.23f) * _e490) + (_e582.yx * 9f))) * _e580));
o = _e588;
let _e590 = o[0u];
let _e593 = o[1u];
let _e596 = o[1u];
let _e600 = (((_e590 + 0.215f) - (0.06f * _e593)) + (0.02f * sin((_e596 * 9f))));
let _e601 = o[0u];
let _e603 = o[1u];
let _e606 = o[1u];
let _e611 = (((_e601 - 0.225f) - (0.1f * _e603)) + (0.015f * sin(((_e606 * 7f) + 2f))));
let _e612 = dwPx;
let _e614 = dwPx;
let _e616 = o[1u];
let _e622 = dwPx;
let _e624 = dwPx;
let _e626 = o[1u];
param_33 = 0.1f;
let _e633 = rot_f((&param_33));
param_34 = (_e633 * _e588);
param_35 = 0.14f;
let _e635 = dwPx;
param_36 = _e635;
let _e636 = dwWheel_f((&param_34), (&param_35), (&param_36));
let _e642 = max(max((1f - smoothstep(-(_e612), _e614, (abs(_e600) - (0.009f * (0.29f - _e616))))), (1f - smoothstep(-(_e622), _e624, (abs(_e611) - (0.009f * (0.23f - _e626)))))), (((_e636 * 0.8f) * step(_e611, 0f)) * step(0f, _e600)));
let _e645 = given.uOwn[6i];
phi_6594_ = _e642;
if (_e645 < 0f) {
phi_6595_ = _e642;
phi_6589_ = 0i;
loop {
let _e648 = phi_6595_;
let _e650 = phi_6589_;
local_1 = _e648;
if (_e650 < 7i) {
let _e652 = f32(_e650);
param_37 = (_e652 + 3f);
let _e654 = hash11_f((&param_37));
let _e659 = ((0.07f + (0.07f * _e654)) * min((-1.4f * _e645), 1f));
let _e662 = (_e654 - 0.5f);
let _e676 = (vec2<f32>(((-0.8f + (0.27f * _e652)) + (0.1f * _e662)), (0.2f + (0.2f * fract(((_e652 * 0.382f) + 0.15f))))) + (sin(((vec2<f32>(0.27f, 0.21f) * _e490) + vec2(_e652))) * _e580));
c_6 = _e676;
if (length((_e676 - _e517)) < 0.27f) {
let _e681 = c_6[0u];
let _e683 = S[0u];
phi_6656_ = select(-0.16f, 0.16f, (_e681 > _e683));
} else {
phi_6656_ = 0f;
}
let _e687 = phi_6656_;
let _e689 = c_6[0u];
c_6[0u] = (_e689 + _e687);
param_38 = (1.3f * _e662);
let _e692 = rot_f((&param_38));
let _e693 = (*p_5);
let _e694 = c_6;
let _e698 = (*p_5)[0u];
let _e699 = c_6[0u];
let _e703 = (*p_5)[1u];
let _e708 = (((_e698 - _e699) - (_e659 * 1.3f)) - (0.05f * sin(((_e703 * 5f) + _e652))));
let _e709 = (*p_5)[0u];
let _e710 = c_6[0u];
let _e714 = (*p_5)[1u];
let _e720 = (((_e709 - _e710) + (_e659 * 1.35f)) - (0.04f * sin(((_e714 * 6f) + (2f * _e652)))));
param_39 = (_e692 * (_e693 - _e694));
param_40 = _e659;
let _e721 = dwPx;
param_41 = _e721;
let _e722 = dwWheel_f((&param_39), (&param_40), (&param_41));
let _e728 = dwPx;
let _e730 = dwPx;
let _e735 = c_6[1u];
let _e738 = (*p_5)[1u];
local = max(_e648, max((((_e722 * 0.85f) * step(_e708, 0f)) * step(0f, _e720)), (1f - smoothstep(-(_e728), _e730, (min(abs(_e708), abs(_e720)) - (0.007f * ((_e735 + (_e659 * 1.5f)) - _e738)))))));
continue;
} else {
break;
}
continuing {
let _e1270 = local;
phi_6595_ = _e1270;
phi_6589_ = (_e650 + 1i);
}
}
let _e1275 = local_1;
phi_6594_ = _e1275;
}
let _e748 = phi_6594_;
let _e750 = (*p_5)[0u];
let _e752 = given.uLoop;
let _e756 = (_e750 - (0.5f * sin((6.2831855f * _e752))));
let _e757 = dwSunC;
let _e760 = given.uKind[4i];
let _e768 = given.uHits;
let _e769 = ((mix(_e757, _e760, vec3<f32>(0.6f, 0.6f, 0.6f)) * exp(((-(_e756) * _e756) * 14f))) * _e768);
phi_6596_ = vec3<f32>(0f, 0f, 0f);
phi_6592_ = 1f;
phi_6591_ = 1f;
phi_6590_ = 0i;
loop {
let _e771 = phi_6596_;
let _e773 = phi_6592_;
let _e775 = phi_6591_;
let _e777 = phi_6590_;
phi_6655_ = _e773;
phi_6653_ = _e771;
if (_e777 < 6i) {
let _e779 = f32(_e777);
let _e780 = (exp((_e493 * 0.35f)) / _e775);
let _e781 = dwPx;
let _e782 = (_e781 / _e780);
let _e787 = (*p_5)[0u];
let _e795 = (*p_5)[0u];
let _e802 = (*p_5)[0u];
let _e811 = ((((_e802 - 0.1f) / _e780) + (_e779 * 7.31f)) + ((0.15f * sin((_e490 * 0.013f))) / _e775));
let _e812 = (*p_5)[1u];
let _e814 = ((_e812 - (((0.13f - (0.6f * _e780)) + (((0.16f - (0.1f * _e780)) * (_e787 - 0.2f)) * ((1f - (2f * _e501)) - _e514))) + (0.02f * sin(((_e795 * 3f) + (_e779 * 2f)))))) / _e780);
let _e816 = max((_e775 - 0.6f), 0f);
let _e820 = given.uSpace;
let _e824 = given.uLevel;
let _e829 = (1f - exp(((_e816 * -0.23f) * ((1f + (0.5f * _e820)) - (0.4f * _e824)))));
let _e830 = dwCool;
let _e832 = dwHaze;
let _e837 = (mix((_e830 * 0.9f), (_e832 * 0.9f), vec3(_e546)) + (_e549 * 0.6f));
phi_6599_ = _e771;
phi_6598_ = _e773;
if (_e777 == 2i) {
let _e840 = dwEarth;
let _e842 = dwHaze;
phi_6599_ = (_e771 + (((_e840 * 0.5f) + (_e842 * 0.12f)) * (_e773 * _e748)));
phi_6598_ = (_e773 * (1f - _e748));
}
let _e850 = phi_6599_;
let _e852 = phi_6598_;
phi_6646_ = _e850;
phi_6644_ = _e852;
if (_e814 < 0.58f) {
param_42 = _e811;
param_43 = (_e779 * 13f);
let _e855 = dwTop_f((&param_42), (&param_43));
let _e856 = (_e855 - _e814);
phi_6637_ = _e850;
phi_6630_ = _e852;
if (_e856 < 0.66f) {
param_44 = _e811;
param_45 = _e814;
param_46 = _e777;
param_47 = _e782;
let _e858 = (*p_5);
param_48 = _e858;
param_49 = _e522;
param_50 = _e769;
let _e859 = dwSheet_f((&param_44), (&param_45), (&param_46), (&param_47), (&param_48), (&param_49), (&param_50));
web = _e859;
let _e861 = web[3u];
let _e869 = web[3u];
phi_6637_ = (_e850 + (mix(_e859.xyz, _e837, vec3((_e829 * 0.7f))) * (_e852 * _e861)));
phi_6630_ = (_e852 * (1f - _e869));
}
let _e873 = phi_6637_;
let _e875 = phi_6630_;
if (_e777 < 5i) {
let _e882 = ((_e811 * 47f) + ((sin((_e811 * 9f)) * _e814) * 16f));
let _e889 = ((_e811 * 83f) - ((sin(((_e811 * 7f) + 2f)) * _e814) * 30f));
param_51 = (floor(_e882) + (_e779 * 31f));
let _e893 = dwHash_f((&param_51));
param_52 = (floor(_e889) + (_e779 * 17f));
let _e905 = dwHash_f((&param_52));
phi_6601_ = (_e856 + ((((0.06f * pow(_e893, 2f)) * (1f - abs(((2f * fract(_e882)) - 1f)))) + ((0.035f * _e905) * (1f - abs(((2f * fract(_e889)) - 1f))))) - 0.02f));
} else {
param_53 = vec2<f32>((_e811 * 7f), 3f);
let _e918 = noise_f((&param_53));
param_54 = vec2<f32>((_e811 * 23f), 1f);
let _e923 = noise_f((&param_54));
phi_6601_ = (_e856 + ((0.09f * (_e918 - 0.5f)) + (0.05f * (_e923 - 0.5f))));
}
let _e929 = phi_6601_;
let _e931 = smoothstep(-(_e782), _e782, _e929);
phi_6647_ = _e873;
phi_6645_ = _e875;
if (_e931 > 0f) {
if (_e777 < 2i) {
param_55 = 0.45f;
let _e934 = rot_f((&param_55));
let _e935 = vec2<f32>(_e811, _e814);
let _e938 = (_e779 * 7f);
param_56 = ((_e934 * _e935) * 13f);
param_57 = _e938;
param_58 = (_e782 * 13f);
let _e940 = dwSprig_f((&param_56), (&param_57), (&param_58));
param_59 = -0.35f;
let _e941 = rot_f((&param_59));
param_60 = ((_e941 * _e935) * 17f);
param_61 = (_e938 + 3f);
param_62 = (_e782 * 17f);
let _e946 = dwSprig_f((&param_60), (&param_61), (&param_62));
param_63 = (_e935 * 52f);
param_64 = (-0.5f + _e811);
param_65 = _e938;
param_66 = (_e782 * 52f);
let _e951 = dwSpine_f((&param_63), (&param_64), (&param_65), (&param_66));
phi_6605_ = max(max(_e940, _e946), (0.5f * _e951));
} else {
phi_6606_ = 0.3f;
if (_e777 < 4i) {
let _e955 = vec2<f32>(_e811, _e814);
let _e957 = (_e779 * 7f);
param_67 = (_e955 * 46f);
param_68 = -0.5f;
param_69 = _e957;
param_70 = (_e782 * 46f);
let _e959 = dwSpine_f((&param_67), (&param_68), (&param_69), (&param_70));
param_71 = (_e955 * 57f);
param_72 = 0.45f;
param_73 = (_e957 + 2f);
param_74 = (_e782 * 57f);
let _e963 = dwSpine_f((&param_71), (&param_72), (&param_73), (&param_74));
phi_6606_ = mix(0.3f, max(_e959, _e963), (1f - (0.22f * _e779)));
}
let _e969 = phi_6606_;
phi_6605_ = _e969;
}
let _e971 = phi_6605_;
let _e972 = vec2<f32>(_e811, _e814);
param_75 = ((_e972 * vec2<f32>(6f, 8f)) + vec2((_e779 * 9f)));
let _e977 = noise_f((&param_75));
let _e980 = (0.15f + (0.85f * smoothstep(0.3f, 0.7f, _e977)));
let _e997 = dwEarth;
let _e1002 = dwFog;
let _e1007 = dwHaze;
let _e1010 = exp((_e522 * -1.4f));
let _e1013 = dwCool;
let _e1017 = (((_e997 * (0.35f + ((2.2f * _e971) * _e980))) * mix(vec3<f32>(0.55f, 1.1f, 1.1f), vec3<f32>(1f, 1f, 1f), vec3(_e1002))) + ((((_e769 * 0.5f) + ((_e1007 * 1.2f) * _e1010)) + (_e1013 * 0.55f)) * (((exp((_e929 * -34f)) * 0.35f) + ((_e971 * _e980) * ((exp((_e929 * -5f)) * 0.8f) + 0.04f))) * (1f + (select(0.6f, 1.5f, (_e496 > 0f)) * _e496)))));
let _e1020 = given.uOwn[7i];
phi_6614_ = _e1017;
if (_e1020 > 0f) {
let _e1022 = dwCool;
let _e1024 = dwHaze;
phi_6614_ = mix(_e1017, (((((_e1022 * 1.5f) + (_e1024 * (0.25f + _e1010))) + vec3<f32>(0.16f, 0.16f, 0.16f)) * (0.75f + (0.5f * _e971))) + (_e769 * 0.4f)), vec3((max(_e1020, 0f) * clamp(((exp((_e929 * -13f)) * 1.1f) + ((0.8f * _e971) * _e980)), 0f, 1f))));
}
let _e1046 = phi_6614_;
phi_6615_ = _e1046;
if (_e1020 < 0f) {
param_76 = (0.5f + _e779);
let _e1049 = rot_f((&param_76));
let _e1051 = ((_e1049 * _e972) * 34f);
let _e1052 = floor(_e1051);
param_77 = (_e1052 + vec2((_e779 * 17f)));
let _e1057 = hash22_f((&param_77));
fh = _e1057;
let _e1060 = (((_e1051 - _e1052) - vec2<f32>(0.28f, 0.28f)) - (_e1057 * 0.44f));
fc = _e1060;
let _e1063 = fc[1u];
let _e1065 = fc[0u];
let _e1070 = fh[1u];
let _e1076 = (length(_e1060) * (1.1f + (0.12f * cos(((5f * atan2(_e1063, (_e1065 + 0.00001f))) + (9f * _e1070))))));
param_78 = ((_e1052 * 0.19f) + vec2((_e779 * 5f)));
let _e1081 = noise_f((&param_78));
let _e1085 = (smoothstep(0.25f, 0.6f, _e1081) * exp((_e929 * -3.5f)));
if (_e777 < 4i) {
let _e1087 = fh[1u];
let _e1090 = fh[1u];
let _e1100 = fh[0u];
phi_6612_ = (((1f - smoothstep((0.1f + (0.12f * _e1087)), ((0.16f + (0.13f * _e1090)) + (_e782 * 30f)), _e1076)) * smoothstep(-0.05f, 0.05f, (((_e1085 * 1.1f) - 1f) + fract((_e1100 * 7.7f))))) * (1.1f - _e1076));
} else {
phi_6612_ = (0.8f * _e1085);
}
let _e1110 = phi_6612_;
let _e1113 = given.uKind[3i];
let _e1116 = given.uKind[1i];
let _e1117 = fh[1u];
let _e1120 = mix(_e1113, _e1116, vec3(step(0.6f, _e1117)));
let _e1122 = dwCool;
let _e1124 = dwHaze;
phi_6615_ = mix(_e1046, (((_e1120 * _e1120) * ((((_e1122 * 1.8f) + (_e1124 * (0.5f + (1.6f * _e1010)))) + vec3<f32>(0.1f, 0.1f, 0.1f)) + (_e769 * 0.8f))) * (0.8f + (0.5f * _e824))), vec3((clamp((1.4f * max(-(_e1020), 0f)), 0f, 1f) * _e1110)));
}
let _e1144 = phi_6615_;
phi_6647_ = (_e873 + (mix(_e1144, _e837, vec3(clamp((_e829 + ((0.75f * smoothstep(0.03f, 0.4f, _e929)) * clamp(((_e775 * 0.45f) - 0.45f), 0f, 1f))), 0f, 1f))) * (_e875 * _e931)));
phi_6645_ = (_e875 * (1f - _e931));
}
let _e1161 = phi_6647_;
let _e1163 = phi_6645_;
phi_6646_ = _e1161;
phi_6644_ = _e1163;
}
let _e1165 = phi_6646_;
let _e1167 = phi_6644_;
phi_6654_ = _e1165;
phi_6648_ = _e1167;
if ((_e645 > 0f) && (_e777 > 1i)) {
let _e1173 = ((_e811 * 0.85f) + (_e779 * 2.7f));
let _e1174 = floor(_e1173);
let _e1175 = (31f * _e779);
param_79 = (_e1174 + _e1175);
let _e1177 = dwHash_f((&param_79));
let _e1181 = max((_e814 - 0.1f), 0f);
let _e1187 = ((0.05f + (0.075f * _e1177)) * (1f + (0.25f * exp((_e1181 * -5f)))));
let _e1198 = ((((_e1173 - _e1174) - 0.5f) - (0.5f * (_e1177 - 0.5f))) - (0.02f * sin(((_e814 * 1.7f) + (9f * _e1177)))));
param_80 = ((_e1174 + 7f) + _e1175);
let _e1206 = dwHash_f((&param_80));
let _e1211 = (((1f - smoothstep((_e1187 - _e782), (_e1187 + _e782), abs(_e1198))) * step(0.3f, _e1206)) * clamp((3f * _e645), 0f, 1f));
let _e1212 = dwEarth;
param_81 = vec2<f32>((_e1198 * 60f), (_e814 * 5f));
let _e1216 = noise_f((&param_81));
let _e1220 = dwHaze;
let _e1224 = S[0u];
let _e1225 = (*p_5)[0u];
let _e1235 = dwCool;
let _e1239 = given.uOwn[7i];
phi_6654_ = (_e1165 + (mix((((_e1212 * (0.5f + (0.6f * _e1216))) + (((_e1220 * 0.5f) * smoothstep(0.3f, 1f, ((_e1198 / _e1187) * sign((_e1224 - _e1225))))) * exp((_e522 * -1.5f)))) + ((_e1235 * 0.12f) * (1f + (4f * max(_e1239, 0f))))), _e837, vec3(clamp((0.05f + (_e829 * 0.85f)), 0f, 1f))) * (_e1167 * _e1211)));
phi_6648_ = (_e1167 * (1f - _e1211));
}
let _e1256 = phi_6654_;
let _e1258 = phi_6648_;
local_2 = _e1256;
local_3 = _e1258;
if (_e1258 < 0.01f) {
phi_6655_ = _e1258;
phi_6653_ = _e1256;
break;
}
continue;
} else {
break;
}
continuing {
let _e1278 = local_2;
phi_6596_ = _e1278;
let _e1281 = local_3;
phi_6592_ = _e1281;
phi_6591_ = (_e775 * 1.47f);
phi_6590_ = (_e777 + 1i);
}
}
let _e1263 = phi_6655_;
let _e1265 = phi_6653_;
return (_e1265 + (mix((mix((_e550 * (1f + (0.6f * _e552))), _e556, vec3(exp(((-(_e522) * _e522) * 2.4f)))) + _e549), (_e565 * (1.9f + _e529)), vec3(((1f - smoothstep(0.079f, 0.083f, _e522)) * (1f - (0.6f * _e568))))) * _e1263));
}
fn kindColour_f(k_4: ptr<function, f32>) -> vec3<f32> {
let _e434 = (*k_4);
(*k_4) = clamp(_e434, 0f, 4f);
let _e436 = (*k_4);
let _e438 = i32(floor(_e436));
let _e441 = given.uKind[_e438];
let _e446 = given.uKind[min((_e438 + 1i), 4i)];
let _e447 = (*k_4);
return mix(_e441, _e446, vec3(fract(_e447)));
}
fn dwDrop_f(q_4: ptr<function, vec2<f32>>, to: ptr<function, vec2<f32>>, dye: ptr<function, vec3<f32>>, loud: ptr<function, f32>) -> vec3<f32> {
let _e437 = (*q_4);
let _e438 = (*q_4);
let _e440 = min(dot(_e437, _e438), 1f);
let _e442 = (*q_4)[1u];
let _e448 = (*q_4)[0u];
let _e450 = ((-(_e442) * (0.8f + (0.7f * _e440))) + (0.12f * _e448));
let _e451 = dwEarth;
let _e453 = dwCool;
let _e455 = dwHaze;
let _e461 = dwHaze;
let _e464 = abs((_e450 - 0.06f));
let _e469 = (mix((_e451 * 0.9f), ((_e453 * 1.5f) + (_e455 * 0.6f)), vec3(smoothstep(-0.1f, 0.12f, _e450))) + ((_e461 * 1.3f) * exp((_e464 * -6f))));
let _e470 = (*to);
let _e471 = length(_e470);
let _e472 = (*q_4);
let _e473 = (*to);
let _e478 = (_e472 + ((_e473 / vec2((_e471 + 0.35f))) * 0.72f));
let _e479 = dot(_e478, _e478);
let _e483 = (*dye);
let _e487 = (*loud);
let _e491 = (*dye);
let _e492 = (*loud);
let _e495 = given.uEnergy;
let _e503 = dwSunC;
let _e505 = dwFog;
let _e510 = vec3((0.6f + _e471));
let _e521 = dwSunC;
let _e523 = (*q_4);
let _e524 = (*to);
let _e533 = (*q_4);
let _e534 = (_e533 - vec2<f32>(-0.32f, 0.42f));
let _e535 = dwCool;
let _e538 = dot(_e534, _e534);
return (((((mix(_e469, (_e469 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e483 * 1.4f))), vec3((_e487 * 0.75f))) + (((_e491 * _e492) * (0.25f + (0.5f * _e495))) * (1f - (0.6f * _e440)))) + (((_e503 * exp((_e479 * -22f))) * (2.2f - (1.2f * _e505))) / _e510)) * (1f - (0.82f * smoothstep(0.55f, 1f, _e440)))) + ((((_e521 * (smoothstep(0.62f, 0.95f, _e440) * (1f - smoothstep(0.95f, 1f, _e440)))) * clamp((dot(_e523, _e524) / (_e471 + 0.1f)), 0f, 1f)) * 0.8f) / _e510)) + (((_e535 + vec3<f32>(0.12f, 0.12f, 0.12f)) * 1.6f) * exp((_e538 * -40f))));
}
fn dwFar_f(p_6: ptr<function, vec2<f32>>, S_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var param_86: vec2<f32>;
var o_1: vec2<f32>;
var param_87: vec2<f32>;
var phi_6184_: vec3<f32>;
var phi_6182_: i32;
var phi_6183_: vec3<f32>;
var local_4: vec3<f32>;
var local_5: vec3<f32>;
let _e442 = (*p_6);
let _e443 = (*S_1);
let _e445 = length((_e442 - _e443));
let _e447 = given.uPad;
let _e451 = given.uCue;
let _e455 = given.uMic;
let _e458 = dwCool;
let _e460 = (*p_6)[1u];
let _e464 = dwHaze;
let _e471 = dwHaze;
let _e473 = dwFog;
let _e488 = dwSunC;
let _e495 = dwFog;
let _e499 = ((mix((_e458 * (0.85f + (0.5f * _e460))), _e464, vec3(exp(((-(_e445) * _e445) * 3.2f)))) + (((_e471 * (((0.8f + (0.6f * _e447)) + (1.3f * _e451)) + (0.3f * _e455))) * (1f - (0.6f * _e473))) * ((0.75f * exp((_e445 * -6.5f))) + ((0.12f + (0.08f * _e447)) * exp((_e445 * -1.8f)))))) + (((_e488 * (1f - smoothstep(0.056f, 0.076f, _e445))) * (1.5f + (0.9f * _e451))) * (1f - (0.6f * _e495))));
let _e502 = given.uOwn[6i];
phi_6183_ = _e499;
if (_e502 > 0f) {
phi_6184_ = _e499;
phi_6182_ = 2i;
loop {
let _e505 = phi_6184_;
let _e507 = phi_6182_;
local_5 = _e505;
if (_e507 >= 0i) {
let _e509 = f32(_e507);
let _e511 = (*p_6)[0u];
let _e518 = (*p_6)[1u];
let _e522 = ((((_e511 * (2.6f + (1.5f * _e509))) + (4.3f * _e509)) + 0.35f) + ((0.05f * _e518) * (2f - _e509)));
let _e523 = floor(_e522);
let _e524 = (40f * _e509);
param_82 = (_e523 + _e524);
let _e526 = dwHash_f((&param_82));
let _e527 = (0.16f * _e526);
let _e528 = (0.1f + _e527);
let _e530 = (0.05f + (0.03f * _e509));
let _e539 = abs((((_e522 - _e523) - 0.5f) - ((2f * ((0.39000002f - _e527) - _e530)) * (_e526 - 0.5f))));
param_83 = ((_e523 + 9f) + _e524);
let _e546 = dwHash_f((&param_83));
let _e554 = dwEarth;
let _e560 = dwHaze;
local_4 = mix(_e505, (mix((_e554 * 0.7f), _e505, vec3((0.16f + (0.2f * _e509)))) + (((_e560 * 0.3f) * smoothstep((_e528 * 0.4f), _e528, _e539)) * exp((_e445 * -2.2f)))), vec3(((((1f - smoothstep((_e528 - _e530), (_e528 + _e530), _e539)) * step(0.22f, _e546)) * smoothstep(0.03f, (0.2f + (0.1f * _e509)), _e445)) * _e502)));
continue;
} else {
break;
}
continuing {
let _e716 = local_4;
phi_6184_ = _e716;
phi_6182_ = (_e507 - 1i);
}
}
let _e720 = local_5;
phi_6183_ = _e720;
}
let _e573 = phi_6183_;
let _e575 = (*p_6)[0u];
let _e577 = (*S_1)[0u];
let _e578 = (_e575 - _e577);
let _e580 = (1f - smoothstep(-0.42f, -0.17f, _e578));
let _e582 = (*S_1)[1u];
let _e584 = (0.15f * _e578);
let _e586 = (*p_6)[0u];
let _e592 = (*p_6)[0u];
param_84 = vec2<f32>((_e592 * 8f), 2f);
let _e595 = noise_f((&param_84));
let _e598 = (*p_6)[0u];
param_85 = vec2<f32>((_e598 * 19f), 5f);
let _e601 = noise_f((&param_85));
let _e605 = ((((_e582 - 0.05f) + _e584) + (0.02f * sin(((_e586 * 3.1f) + 1f)))) + (_e580 * ((0.05f + (0.075f * _e595)) + (0.05f * _e601))));
let _e606 = (*p_6)[1u];
let _e610 = (*S_1)[1u];
let _e613 = (*p_6)[1u];
let _e615 = max((((_e610 - 0.05f) + _e584) - _e613), 0f);
let _e616 = dwHaze;
let _e618 = dwCool;
let _e620 = mix((_e616 * 0.36f), (_e618 * 0.6f), vec3<f32>(0.25f, 0.25f, 0.25f));
let _e623 = given.uLevel;
let _e633 = dwEarth;
let _e639 = (*p_6)[0u];
let _e641 = (*p_6)[1u];
let _e644 = (*p_6)[1u];
param_86 = vec2<f32>(((_e639 * 2.4f) + (_e641 * 3f)), (_e644 * 9f));
let _e647 = noise_f((&param_86));
let _e651 = dwEarth;
let _e655 = (*p_6)[1u];
let _e666 = (*p_6);
let _e667 = (_e666 * 13f);
param_87 = (floor(_e667) + vec2<f32>(3f, 3f));
let _e670 = hash22_f((&param_87));
o_1 = _e670;
let _e677 = o_1[1u];
let _e682 = dwHaze;
let _e685 = given.uKind[2i];
let _e692 = given.uTexture;
let _e695 = given.uEnergy;
let _e701 = given.uTime;
let _e704 = o_1[0u];
return mix(_e573, (mix((mix(_e633, _e620, vec3(clamp((0.05f + (0.9f * (exp((-(_e615) * (6.5f + (3.5f * _e623)))) * (0.1f + (0.9f * exp((_e445 * -2.1f))))))), 0f, 1f))) * (0.75f + (0.5f * _e647))), ((_e651 * 0.6f) + (_e620 * 0.14f)), vec3((((_e580 * (1f - smoothstep(-0.05f, 0.03f, (_e655 - _e605)))) * exp((_e615 * -9f))) * 0.8f))) + ((((mix(_e682, (_e685 * 0.5f), vec3<f32>(0.4f, 0.4f, 0.4f)) * (step(0.62f, _e677) * (1f - smoothstep(0.16f, 0.24f, length(((fract(_e667) - vec2<f32>(0.3f, 0.3f)) - (_e670 * 0.4f))))))) * smoothstep(0.1f, 0.35f, _e615)) * (0.05f + ((0.5f * _e692) * (0.5f + _e695)))) * (0.5f + (0.5f * sin(((_e701 * 0.3f) + (_e704 * 30f))))))), vec3((1f - smoothstep(-0.03f, 0.03f, (_e606 - _e605)))));
}
fn dwOrb_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var q_5: vec2<f32>;
var bq: vec2<f32>;
var h_2: vec2<f32>;
var param_90: vec2<f32>;
var param_91: f32;
var w: vec2<f32>;
var dir: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var md: vec2<f32>;
var td: vec2<f32>;
var en: vec2<f32>;
var e: vec4<f32>;
var pc_1: vec4<f32>;
var param_95: vec2<f32>;
var tn: vec2<f32>;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: vec2<f32>;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: vec2<f32>;
var qq: vec2<f32>;
var param_106: vec2<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec3<f32>;
var param_110: f32;
var bv: vec2<f32>;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var fq: vec2<f32>;
var param_115: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec3<f32>;
var param_118: f32;
var phi_6347_: f32;
var phi_6326_: f32;
var phi_6185_: f32;
var phi_6187_: f32;
var phi_6188_: f32;
var phi_6191_: f32;
var phi_6190_: f32;
var phi_6230_: f32;
var phi_6219_: f32;
var phi_6204_: f32;
var phi_6192_: i32;
var phi_6396_: vec4<f32>;
var phi_6397_: vec4<f32>;
var phi_6398_: vec4<f32>;
var phi_6486_: f32;
var phi_6428_: f32;
var phi_6421_: f32;
var phi_6214_: f32;
var phi_6210_: vec3<f32>;
var phi_6208_: f32;
var phi_6211_: vec3<f32>;
var phi_6201_: i32;
var phi_6393_: f32;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
var phi_6224_: vec3<f32>;
var phi_6220_: i32;
var local_12: f32;
var local_13: f32;
var local_14: f32;
var local_15: f32;
var local_16: f32;
var phi_6308_: vec3<f32>;
var phi_6298_: f32;
var phi_6288_: f32;
var phi_6278_: f32;
var phi_6272_: vec2<f32>;
var phi_6266_: vec2<f32>;
var phi_6259_: f32;
var phi_6254_: f32;
var phi_6241_: f32;
var phi_6233_: f32;
var phi_6232_: f32;
var phi_6307_: vec3<f32>;
var phi_6234_: i32;
var phi_2639_: bool;
var phi_6243_: f32;
var phi_6244_: f32;
var phi_6260_: f32;
var phi_6280_: f32;
var phi_6289_: f32;
var phi_6300_: vec3<f32>;
var phi_6566_: vec3<f32>;
var phi_6463_: vec3<f32>;
var phi_6360_: f32;
var phi_6361_: f32;
var local_17: vec3<f32>;
var phi_6391_: vec3<f32>;
var phi_6389_: f32;
var phi_6392_: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: vec3<f32>;
var local_22: f32;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
let _e480 = given.uTime;
let _e483 = given.uOwn[2i];
let _e486 = given.uOwn[3i];
let _e489 = given.uRes[0u];
let _e491 = dwPx;
let _e499 = mix(vec2<f32>(min((((0.5f * _e489) * _e491) * 0.46f), 0.43f), 0.1f), vec2<f32>(0.04f, 0.03f), vec2(clamp(-(_e483), 0f, 1f)));
let _e502 = (0.8f * exp((_e483 * 0.6f)));
let _e503 = dwCue;
let _e507 = (_e499 + vec2<f32>(0.085f, (0.045f + (0.035f * _e503))));
let _e508 = (*p_7);
param_88 = _e508;
param_89 = _e507;
let _e509 = dwFar_f((&param_88), (&param_89));
let _e510 = (*p_7);
let _e513 = ((_e510 - _e499) / vec2(_e502));
q_5 = _e513;
bq = _e513;
let _e516 = given.uOwn[6i];
let _e517 = (_e516 < 0f);
phi_6347_ = 1f;
phi_6326_ = 9f;
phi_6185_ = _e502;
if _e517 {
let _e519 = max(-(_e516), 0.05f);
let _e520 = (0.8f / _e519);
let _e521 = q_5;
let _e525 = floor(((_e521 / vec2(_e520)) + vec2<f32>(0.5f, 0.5f)));
param_90 = (_e525 + vec2<f32>(11f, 11f));
let _e527 = hash22_f((&param_90));
h_2 = _e527;
let _e529 = q_5;
let _e530 = (_e529 - (_e525 * _e520));
q_5 = _e530;
let _e533 = q_5[0u];
let _e536 = q_5[1u];
bq = _e530;
let _e541 = min((0.368f / _e519), 1f);
let _e543 = h_2[0u];
param_91 = (0.7f * (_e543 - 0.5f));
let _e546 = rot_f((&param_91));
let _e547 = q_5;
q_5 = ((_e546 * _e547) / vec2(_e541));
let _e553 = h_2[1u];
if (_e553 > 0.5f) {
let _e555 = q_5[0u];
q_5[0u] = -(_e555);
}
phi_6347_ = _e541;
phi_6326_ = ((0.4f / _e519) - max(abs(_e533), abs(_e536)));
phi_6185_ = (_e502 * _e541);
}
let _e558 = phi_6347_;
let _e560 = phi_6326_;
let _e562 = phi_6185_;
let _e564 = given.uDrone;
let _e569 = q_5[1u];
let _e575 = q_5[0u];
let _e582 = q_5;
let _e587 = (_e582 + ((vec2<f32>(sin(((_e480 * 0.23f) + (_e569 * 2f))), (0.7f * sin(((_e480 * 0.31f) + (_e575 * 2.4f))))) * (0.004f + (0.016f * _e564))) * exp(-(dot(_e582, _e582)))));
q_5 = _e587;
let _e590 = given.uOwn[5i];
let _e600 = clamp((1f + dot(_e587, mix(mix(vec2<f32>(-0.24f, -0.2f), vec2<f32>(0f, 0f), vec2(clamp(_e590, 0f, 1f))), vec2<f32>(-1.15f, 0.1f), vec2(clamp(-(_e590), 0f, 1f))))), 0.35f, 1.9f);
let _e602 = (_e587 / vec2(_e600));
let _e604 = (length(_e602) + 0.0001f);
let _e606 = (_e602 / vec2(_e604));
dir = _e606;
let _e609 = (0.93f - (0.17f * dot(_e606, vec2<f32>(0.6f, 0.8f))));
let _e611 = (_e602 / vec2(_e609));
w = _e611;
let _e612 = (_e604 / _e609);
let _e614 = ((_e600 * _e562) * _e609);
let _e615 = dwPx;
let _e616 = (_e615 / _e614);
let _e621 = given.uSpace;
let _e626 = min((0.0012f + ((0.034f * abs((_e600 - 1.16f))) * (0.7f + (0.6f * _e621)))), 0.0145f);
let _e627 = dpdx(_e611);
let _e628 = dpdy(_e611);
let _e629 = -(_e628);
let _e635 = dwPx;
let _e637 = (mat2x2<f32>(_e627, _e629) * (1f / _e635));
let _e647 = w[1u];
let _e649 = w[0u];
let _e650 = atan2(_e647, _e649);
phi_6187_ = _e650;
if (_e650 < 0f) {
phi_6187_ = (_e650 + 6.2831855f);
}
let _e654 = phi_6187_;
let _e657 = floor((_e654 * 3.9788735f));
param_92 = (_e657 - (floor((_e657 / 25f)) * 25f));
let _e662 = dwHash_f((&param_92));
let _e664 = (_e657 + (0.5f * _e662));
phi_6188_ = _e657;
if (_e654 < (_e664 * 0.25132743f)) {
phi_6188_ = (_e657 - 1f);
}
let _e670 = phi_6188_;
phi_6191_ = _e654;
phi_6190_ = _e670;
if (_e670 < 0f) {
phi_6191_ = (_e654 + 6.2831855f);
phi_6190_ = (_e670 + 25f);
}
let _e675 = phi_6191_;
let _e677 = phi_6190_;
param_93 = _e677;
let _e678 = dwHash_f((&param_93));
let _e680 = (_e677 + (0.5f * _e678));
let _e682 = (_e680 * 0.25132743f);
let _e683 = (_e677 + 1f);
let _e687 = (_e683 - (floor((_e683 / 25f)) * 25f));
param_94 = _e687;
let _e688 = dwHash_f((&param_94));
let _e690 = (_e683 + (0.5f * _e688));
let _e692 = (_e690 * 0.25132743f);
let _e694 = (0.5f * (_e692 - _e682));
let _e696 = (0.5f * (_e682 + _e692));
let _e697 = tan(_e694);
let _e700 = vec2<f32>(cos(_e696), sin(_e696));
md = _e700;
let _e702 = md[1u];
let _e705 = md[0u];
let _e706 = vec2<f32>(-(_e702), _e705);
td = _e706;
let _e714 = given.uBands[i32((_e677 - (floor((_e677 / 16f)) * 16f)))];
let _e722 = given.uBands[i32((_e687 - (floor((_e687 / 16f)) * 16f)))];
let _e723 = (_e675 * 0.15915494f);
let _e725 = given.uLoop;
let _e729 = (fract(((_e723 - _e725) + 0.5f)) - 0.5f);
let _e732 = given.uHits;
let _e733 = (1f - _e732);
let _e735 = ((_e729 * -6.2831855f) * (_e729 * 6.2831855f));
let _e747 = ((exp((_e735 * 22f)) * _e732) * (0.45f + exp(-(pow((abs((_e612 - (_e733 * 1.6f))) * 4f), 2f)))));
let _e749 = dir[1u];
let _e752 = dir[0u];
let _e767 = w;
let _e768 = (_e767 + ((((((vec2<f32>(-(_e749), _e752) * 0.022f) * _e732) * _e733) * exp((_e735 * 16f))) * sin(((_e612 * 13f) - (_e733 * 22f)))) * smoothstep(0.1f, 0.4f, _e612)));
w = _e768;
let _e771 = (dot(_e768, _e700) * _e697);
let _e774 = clamp((dot(_e768, _e706) / max(_e771, 0.0001f)), -1f, 1f);
let _e776 = (0.5f + (0.5f * _e774));
en = vec2<f32>(1f, 0f);
phi_6230_ = 0f;
phi_6219_ = -9f;
phi_6204_ = -9f;
phi_6192_ = 0i;
loop {
let _e778 = phi_6230_;
let _e780 = phi_6219_;
let _e782 = phi_6204_;
let _e784 = phi_6192_;
local_6 = _e782;
local_8 = _e782;
local_9 = _e780;
local_10 = _e782;
local_11 = _e782;
local_12 = _e782;
local_13 = _e782;
local_14 = _e778;
local_15 = _e780;
local_16 = _e782;
local_22 = _e782;
if (_e784 < 5i) {
if (_e784 == 0i) {
phi_6398_ = vec4<f32>(-0.985f, 0.17f, 0.99f, 0f);
} else {
if (_e784 == 1i) {
phi_6397_ = vec4<f32>(-0.3f, -0.954f, 1f, 1f);
} else {
if (_e784 == 2i) {
phi_6396_ = vec4<f32>(0.72f, -0.69f, 1.02f, 2f);
} else {
phi_6396_ = select(vec4<f32>(-0.45f, 0.893f, 1f, 4f), vec4<f32>(0.82f, 0.57f, 1f, 3f), vec4((_e784 == 3i)));
}
let _e793 = phi_6396_;
phi_6397_ = _e793;
}
let _e795 = phi_6397_;
phi_6398_ = _e795;
}
let _e797 = phi_6398_;
e = _e797;
let _e798 = w;
let _e799 = _e797.xy;
let _e802 = e[2u];
let _e805 = e[1u];
let _e808 = e[0u];
let _e810 = dot(_e798, vec2<f32>(-(_e805), _e808));
let _e815 = e[1u];
let _e819 = ((dot(_e798, _e799) - _e802) + ((0.07f * (1f - ((_e810 * _e810) * 1.2f))) - select(0.02f, 0f, (_e815 > 0f))));
if (_e819 > _e782) {
en = _e799;
let _e822 = e[3u];
phi_6486_ = _e822;
phi_6428_ = _e782;
phi_6421_ = _e819;
} else {
phi_6486_ = _e778;
phi_6428_ = max(_e780, _e819);
phi_6421_ = _e782;
}
let _e825 = phi_6486_;
let _e827 = phi_6428_;
let _e829 = phi_6421_;
local_18 = _e825;
local_19 = _e827;
local_20 = _e829;
continue;
} else {
break;
}
continuing {
let _e1757 = local_18;
phi_6230_ = _e1757;
let _e1760 = local_19;
phi_6219_ = _e1760;
let _e1763 = local_20;
phi_6204_ = _e1763;
phi_6192_ = (_e784 + 1i);
}
}
let _e831 = max(_e486, 0f);
let _e838 = ((_e771 * (0.17f + (0.22f * _e831))) * (1f - (0.6f * mix(_e714, _e722, _e776))));
let _e839 = w;
let _e845 = dot((_e839 + vec2<f32>(0f, (_e838 * (1f - (_e774 * _e774))))), _e700);
let _e848 = ((_e677 + _e776) * 0.04f);
param_95 = vec2<f32>(fract(_e723), clamp(((_e612 - 0.15f) * 1.1764705f), 0f, 1f));
let _e855 = piece_f((&param_95));
pc_1 = _e855;
let _e857 = pc_1[3u];
let _e859 = clamp((_e857 * 1.5f), 0f, 1f);
let _e860 = _e855.xyz;
let _e862 = pc_1[0u];
let _e864 = pc_1[1u];
let _e866 = pc_1[2u];
let _e871 = (_e860 / vec3(max(max(_e862, max(_e864, _e866)), 0.03f)));
let _e873 = pc_1[3u];
let _e877 = mix(vec3<f32>(1f, 1f, 1f), (_e871 * _e871), vec3(clamp((_e873 * 8f), 0f, 1f)));
let _e878 = (*p_7);
let _e880 = ((_e507 - _e878) * 1.7f);
let _e881 = length(_e880);
let _e884 = exp((_e881 * -1.5f));
let _e887 = (_e880 / vec2((_e881 + 0.001f)));
tn = _e887;
let _e891 = dwFog;
let _e893 = ((_e884 * smoothstep(-0.5f, 0.7f, dot(_e887, vec2<f32>(-0.6f, 0.8f)))) * (1f - _e891));
let _e894 = dwCool;
let _e896 = dwHaze;
let _e899 = dwEarth;
let _e905 = dwEarth;
let _e907 = dwFog;
let _e909 = mix(mix(((_e894 * 1.3f) + (_e896 * 0.3f)), (_e899 * 1.5f), vec3(smoothstep(0.055f, 0.11f, dot(_e509, vec3<f32>(0.33f, 0.33f, 0.33f))))), (_e905 * 0.25f), vec3(_e907));
let _e915 = (_e626 * 0.6f);
let _e916 = (max((0.001f * (1f + (0.4f * _e831))), (0.65f * _e616)) + _e915);
let _e919 = clamp(((0.0022f / _e916) + 0.15f), 0f, 1f);
let _e922 = given.uOwn[7i];
let _e923 = (_e922 > 0f);
phi_6214_ = _e919;
phi_6210_ = _e909;
phi_6208_ = _e916;
if _e923 {
let _e924 = w;
param_96 = (_e924 * 80f);
let _e926 = noise_f((&param_96));
let _e927 = max(_e922, 0f);
let _e935 = dwCool;
let _e937 = dwHaze;
let _e942 = w;
param_97 = ((_e942 * 31f) + vec2<f32>(5f, 5f));
let _e945 = noise_f((&param_97));
phi_6214_ = mix(_e919, 1f, (0.8f * _e927));
phi_6210_ = mix(_e909, ((((_e935 * 1.2f) + (_e937 * 0.35f)) + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((0.35f + ((0.9f * _e926) * _e945)) + (0.3f * _e884))), vec3(_e927));
phi_6208_ = (_e916 * (1f + (_e927 * (0.3f + (1.8f * _e926)))));
}
let _e954 = phi_6214_;
let _e956 = phi_6210_;
let _e958 = phi_6208_;
phi_6211_ = _e509;
phi_6201_ = 0i;
loop {
let _e960 = phi_6211_;
let _e962 = phi_6201_;
local_7 = _e960;
if (_e962 < 2i) {
let _e964 = (_e962 == 0i);
let _e966 = q_5[1u];
let _e967 = q_5[0u];
if _e964 {
phi_6393_ = ((-1.36f + (0.1f * _e966)) + (0.05f * sin((_e966 * 2.3f))));
} else {
phi_6393_ = ((1.02f - (0.16f * _e966)) + (0.04f * sin(((_e966 * 2f) + 1f))));
}
let _e982 = phi_6393_;
let _e983 = (_e967 - _e982);
let _e989 = (fract(((_e966 * 1.1f) + (0.3f * f32(_e962)))) - 0.5f);
let _e997 = ((0.017f + (0.005f * exp(((_e989 * -16f) * (_e989 * 16f))))) - (0.004f * _e966));
let _e1006 = ((1f - smoothstep((_e997 - 0.012f), (_e997 + 0.012f), abs(_e983))) * (1f - clamp((-4f * _e516), 0f, 1f)));
let _e1012 = dwEarth;
param_98 = vec2<f32>((_e983 * 90f), (_e966 * 7f));
let _e1016 = noise_f((&param_98));
let _e1020 = dwHaze;
local_21 = mix(_e960, ((_e1012 * (0.5f + (0.7f * _e1016))) + (((_e1020 * (smoothstep(0.1f, 0.9f, ((-(select(1f, -1f, _e964)) * _e983) / _e997)) * _e1006)) * 0.3f) * (0.5f + _e884))), vec3(_e1006));
continue;
} else {
break;
}
continuing {
let _e1776 = local_21;
phi_6211_ = _e1776;
phi_6201_ = (_e962 + 1i);
}
}
let _e1030 = local_6;
let _e1032 = (1f - smoothstep(-0.006f, 0.004f, _e1030));
let _e1037 = ((_e771 * (1f - abs(_e774))) * cos(_e694));
let _e1038 = (_e774 < 0f);
let _e1039 = select(_e722, _e714, _e1038);
let _e1040 = select(_e687, _e677, _e1038);
let _e1041 = (0.3f * _e958);
let _e1042 = (_e958 * 1.2f);
param_99 = (_e1040 + 3f);
let _e1046 = dwHash_f((&param_99));
let _e1052 = dir[0u];
let _e1054 = tn[1u];
let _e1056 = dir[1u];
let _e1058 = tn[0u];
let _e1063 = dwHaze;
let _e1066 = given.uEnergy;
let _e1070 = dwFog;
let _e1074 = dwSunC;
let _e1079 = (_e860 * _e859);
let _e1082 = dwSunC;
let _e1085 = given.uKind[4i];
let _e1096 = local_7;
param_100 = _e1040;
let _e1099 = dwHash_f((&param_100));
let _e1105 = given.uTexture;
let _e1106 = (0.5f * _e1105);
let _e1107 = (1f + _e1106);
let _e1108 = (0.0024f * _e1107);
let _e1123 = dwCool;
let _e1124 = dwHaze;
let _e1128 = dwSunC;
let _e1133 = given.uKind[2i];
let _e1162 = dwSunC;
let _e1171 = en[0u];
let _e1172 = tn[0u];
let _e1175 = en[1u];
let _e1176 = tn[1u];
let _e1181 = (0.4f * _e958);
let _e1182 = (_e958 * 1.4f);
let _e1184 = local_8;
let _e1188 = w;
let _e1195 = local_9;
let _e1200 = local_10;
let _e1204 = local_11;
let _e1209 = dwSunC;
let _e1217 = given.uTravel;
phi_6224_ = mix(mix(mix(mix(_e1096, ((((_e956 + (((_e1063 * _e1039) * (0.3f + (0.8f * _e1066))) * (1f - _e1070))) + (((_e1074 * pow(abs(((_e1052 * _e1054) - (_e1056 * _e1058))), 6f)) * 1.8f) * _e893)) + (_e1079 * 0.3f)) + ((mix(_e1082, _e1085, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e747) * 3f)), vec3((((((1f - smoothstep(_e1041, _e1042, _e1037)) * smoothstep((0.035f + (0.02f * _e1046)), 0.06f, _e612)) * _e1032) * _e954) * (0.8f + (0.2f * _e1039))))), ((((_e1123 + (_e1124 * 0.7f)) * 1.3f) + (_e1128 * _e884)) + ((_e1133 * _e1105) * 0.7f)), vec3((((((((1f - smoothstep((_e1107 * 0.0014400001f), ((_e1108 + _e626) + _e616), length(vec2<f32>(((fract(((_e612 * 66.66667f) + (_e1099 * 3f))) - 0.5f) * 0.015f), _e1037)))) * _e1032) * smoothstep(0.1f, 0.3f, _e612)) * clamp((1f + _e486), 0f, 1f)) * (0.4f + _e1106)) * _e1108) / (_e1108 + _e915)))), (_e956 + ((_e1162 * 0.5f) * _e893)), vec3((((((1f - smoothstep((0.25f * _e958), _e958, (abs((fract((((_e612 * 47.61905f) - _e723) + (0.35f * sin((_e675 * 3f))))) - 0.5f)) * 0.021f))) * smoothstep(0.034f, 0.045f, _e612)) * (1f - smoothstep(0.11f, 0.125f, _e612))) * _e954) * 0.7f))), (_e956 + ((_e1209 * pow(abs(((_e1171 * _e1172) + (_e1175 * _e1176))), 6f)) * _e893)), vec3((max(((1f - smoothstep(_e1181, _e1182, abs(_e1184))) * (1f - smoothstep(0.22f, 0.3f, (length(_e1188) - 1f)))), (((1f - smoothstep(_e1181, _e1182, abs(_e1195))) * step(0f, _e1200)) * (1f - smoothstep(0.4f, 0.5f, _e1204)))) * _e954)));
phi_6220_ = 0i;
loop {
let _e1223 = phi_6224_;
let _e1225 = phi_6220_;
local_17 = _e1223;
local_24 = _e1223;
if (_e1225 < 3i) {
let _e1227 = (_e1225 == 2i);
let _e1230 = (floor(((_e845 * 15.624999f) - _e848)) + f32(_e1225));
let _e1232 = ((_e1230 * 25f) + _e677);
if _e1227 {
let _e1234 = local_12;
let _e1237 = local_13;
if ((_e1234 < -0.1f) || (_e1237 > 0.1f)) {
break;
}
let _e1240 = en[1u];
let _e1242 = en[0u];
let _e1243 = vec2<f32>(-(_e1240), _e1242);
let _e1244 = en;
let _e1245 = w;
let _e1250 = local_14;
let _e1253 = local_15;
phi_6308_ = _e1223;
phi_6298_ = 0f;
phi_6288_ = step(_e1253, -0.02f);
let _e1797 = local_22;
phi_6278_ = _e1797;
phi_6272_ = _e1244;
phi_6266_ = _e1243;
phi_6259_ = 0f;
phi_6254_ = 3f;
phi_6241_ = (700f + _e1250);
phi_6233_ = 62f;
phi_6232_ = ((dot(_e1245, _e1243) * 0.33333334f) + 0.5f);
} else {
if ((_e1230 < 3f) || (_e1230 > 17f)) {
phi_6463_ = _e1223;
continue;
}
param_101 = _e1232;
let _e1258 = dwHash_f((&param_101));
param_102 = (_e1232 + 1f);
let _e1260 = dwHash_f((&param_102));
let _e1262 = (_e677 + 0.5f);
let _e1278 = (_e845 - (0.064f * ((_e1230 + _e848) + (0.4f * (mix(_e1258, _e1260, _e776) - 0.5f)))));
param_103 = ((_e1232 * 1.7f) + 5f);
let _e1286 = dwHash_f((&param_103));
param_104 = ((_e1232 * 2.3f) + 11f);
let _e1292 = dwHash_f((&param_104));
let _e1298 = given.uOwn[4i];
let _e1305 = local_16;
let _e1308 = ((1f - smoothstep(-0.1f, 0.1f, ((((((1.2f - (abs(((_e1262 - (floor((_e1262 / 25f)) * 25f)) - 12.5f)) * 0.75f)) + (0.08f * (_e1230 - 8f))) + (0.8f * (_e1286 - 0.5f))) + (0.9f * step(0.93f, _e1292))) + (1.4f * _e1298)) - 0.35f))) * (1f - smoothstep(-0.03f, -0.01f, _e1305)));
if (_e1308 < 0.01f) {
phi_6463_ = _e1223;
continue;
}
let _e1311 = ((2f * _e845) * _e697);
let _e1319 = ((((fract((_e1217 * 0.04f)) * 21f) - 1.5f) - _e1230) - _e848);
let _e1321 = given.uPhrase;
let _e1327 = ((_e1321 * smoothstep(0f, 0.04f, _e1319)) * exp((_e1319 * -2.5f)));
let _e1329 = td[0u];
let _e1330 = tn[1u];
let _e1333 = td[1u];
let _e1334 = tn[0u];
let _e1343 = dwSunC;
let _e1348 = dwSunC;
let _e1351 = given.uKind[3i];
phi_6308_ = mix(_e1223, (((_e956 + (((_e1343 * pow(abs(((_e1329 * _e1330) - (_e1333 * _e1334))), 8f)) * 1.7f) * _e893)) + ((mix(_e1348, _e1351, vec3<f32>(0.6f, 0.6f, 0.6f)) * _e1327) * 2f)) + (_e1079 * 0.25f)), vec3(((((1f - smoothstep(_e1041, _e1042, abs(_e1278))) * _e1308) * _e954) * 0.9f)));
phi_6298_ = _e1327;
phi_6288_ = _e1308;
phi_6278_ = _e1278;
phi_6272_ = _e700;
phi_6266_ = _e706;
phi_6259_ = (((0.0256f * (_e1260 - _e1258)) + 0.00256f) / _e1311);
phi_6254_ = _e1311;
phi_6241_ = _e1232;
phi_6233_ = max(floor((((0.128f * _e1230) * _e697) * 23.809525f)), 1f);
phi_6232_ = _e776;
}
let _e1363 = phi_6308_;
let _e1365 = phi_6298_;
let _e1367 = phi_6288_;
let _e1369 = phi_6278_;
let _e1371 = phi_6272_;
let _e1373 = phi_6266_;
let _e1375 = phi_6259_;
let _e1377 = phi_6254_;
let _e1379 = phi_6241_;
let _e1381 = phi_6233_;
let _e1383 = phi_6232_;
let _e1384 = (_e1383 * _e1381);
phi_6307_ = _e1363;
phi_6234_ = 0i;
loop {
let _e1390 = phi_6307_;
let _e1392 = phi_6234_;
local_23 = _e1390;
if (_e1392 < 2i) {
let _e1396 = (floor(_e1384) + (f32(_e1392) * select(1f, -1f, (fract(_e1384) < 0.5f))));
let _e1397 = (_e1396 < 0f);
phi_2639_ = _e1397;
if !(_e1397) {
phi_2639_ = (_e1396 > (_e1381 - 0.5f));
}
let _e1402 = phi_2639_;
if _e1402 {
phi_6566_ = _e1390;
continue;
}
param_105 = vec2<f32>(_e1379, (_e1396 + 2f));
let _e1405 = hash21_f((&param_105));
let _e1407 = fract((_e1405 * 37.3f));
let _e1412 = (((_e1396 + 0.5f) + (0.25f * (_e1407 - 0.5f))) / _e1381);
let _e1418 = ((0.0098f + ((0.0065f * _e1405) * _e1405)) + select(0f, 0.004f, (_e1407 > 0.88f)));
phi_6243_ = _e1418;
if _e1227 {
phi_6243_ = (_e1418 * 0.85f);
}
let _e1421 = phi_6243_;
let _e1426 = max(_e922, 0f);
if (_e486 < 0f) {
phi_6244_ = (1f + (0.85f * _e486));
} else {
phi_6244_ = (1f + (_e486 * ((1.3f * _e1407) - 0.1f)));
}
let _e1438 = phi_6244_;
let _e1445 = given.uLow;
let _e1448 = (((_e1421 * ((1f + (0.25f * max(-(_e922), 0f))) - (0.2f * _e1426))) * _e1438) * (((1f + (0.5f * _e859)) + (0.35f * _e747)) + (0.06f * _e1445)));
let _e1450 = ((_e1383 - _e1412) * _e1377);
if _e1227 {
phi_6260_ = 0f;
} else {
let _e1451 = md[1u];
phi_6260_ = ((((-(_e1451) * _e838) * ((_e774 + (2f * _e1412)) - 1f)) / max(_e771, 0.001f)) - _e1375);
}
let _e1462 = phi_6260_;
let _e1468 = ((_naga_inverse_2x2_f32(mat2x2<f32>((_e637[0] + vec2<f32>(0.0001f, 0f)), (_e637[1] + vec2<f32>(0f, 0.0001f)))) * (1f / _e614)) * ((_e1373 * _e1450) + (_e1371 * (_e1369 - (_e1462 * _e1450)))));
qq = _e1468;
let _e1469 = length(_e1468);
let _e1472 = (max(_e1448, (0.7f * _e616)) + _e626);
phi_6280_ = _e1469;
if _e923 {
let _e1475 = qq[1u];
let _e1477 = qq[0u];
param_106 = vec2<f32>((_e1405 * 90f), 3f);
let _e1489 = noise_f((&param_106));
phi_6280_ = (_e1469 * (1f + (((0.5f * _e1426) * (0.5f + (0.5f * cos(((6f * atan2(_e1475, (_e1477 + 0.000001f))) + (_e1405 * 9f)))))) * _e1489)));
}
let _e1494 = phi_6280_;
if (_e1494 > (_e1472 + _e616)) {
phi_6566_ = _e1390;
continue;
}
let _e1498 = (_e616 * 0.5f);
let _e1502 = ((_e1448 * _e1448) / (_e1472 * _e1472));
let _e1509 = (_e1468 / vec2(_e1472));
param_107 = _e1509;
param_108 = _e880;
param_109 = _e877;
param_110 = _e859;
let _e1510 = dwDrop_f((&param_107), (&param_108), (&param_109), (&param_110));
phi_6300_ = _e1510;
if (_e922 != 0f) {
bv = _e1509;
let _e1513 = min(dot(_e1509, _e1509), 1f);
if _e1227 {
phi_6289_ = 1f;
} else {
phi_6289_ = (_e1230 - (floor((_e1230 / 5f)) * 5f));
}
let _e1519 = phi_6289_;
param_111 = _e1519;
let _e1520 = kindColour_f((&param_111));
let _e1527 = (_e1509 + (_e887 * 0.45f));
let _e1542 = dwHaze;
let _e1543 = dwCool;
let _e1547 = dwCool;
let _e1549 = (_e1509 - vec2<f32>(-0.3f, 0.4f));
let _e1555 = dwCool;
let _e1557 = dwHaze;
param_112 = (_e1468 * 900f);
let _e1562 = noise_f((&param_112));
let _e1567 = bv[1u];
let _e1571 = dwSunC;
phi_6300_ = mix(_e1510, select((((((((_e1555 * 1.2f) + (_e1557 * 0.4f)) + vec3<f32>(0.14f, 0.14f, 0.14f)) * (0.65f + (0.45f * _e1562))) * (0.75f + (0.35f * _e1567))) + ((_e1571 * _e884) * 0.6f)) + ((_e877 * _e859) * 0.35f)), (((((_e1520 * _e1520) * ((0.16f + ((0.7f * _e1513) * (1f - _e1513))) + (exp((-2.6f * dot(_e1527, _e1527))) * ((0.5f + (1.4f * _e884)) + (1.2f * _e859))))) * (1f - (0.5f * smoothstep(0.8f, 1f, _e1513)))) * ((_e1542 + _e1543) + vec3<f32>(0.5f, 0.5f, 0.5f))) + ((_e1547 + vec3<f32>(0.3f, 0.3f, 0.3f)) * exp((-40f * dot(_e1549, _e1549))))), vec3((_e922 < 0f))), vec3(min((1.3f * abs(_e922)), 1f)));
}
let _e1587 = phi_6300_;
let _e1590 = given.uKeys;
let _e1599 = dwSunC;
let _e1602 = given.uKind[3i];
let _e1608 = dwSunC;
let _e1614 = dwSunC;
let _e1619 = dwFog;
phi_6566_ = mix(_e1390, ((_e1587 + ((mix(_e1599, _e1602, vec3<f32>(0.4f, 0.4f, 0.4f)) * ((_e1365 * 1.6f) + (((smoothstep(0.9f, 1f, _e1407) * _e1590) * (0.5f + (0.5f * sin(((_e480 * 0.7f) + (_e1405 * 60f)))))) * 2f))) + ((mix(_e1608, _e1085, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e747) * 1.6f))) + ((((_e1614 * 0.5f) * (1f - _e1502)) * _e884) * (1f - _e1619))), vec3((((1f - smoothstep((_e1472 - ((_e626 * 0.8f) + _e1498)), (_e1472 + _e1498), _e1494)) * _e1367) * mix(0.4f, 1f, _e1502))));
continue;
} else {
break;
}
continuing {
let _e1628 = phi_6566_;
phi_6307_ = _e1628;
phi_6234_ = (_e1392 + 1i);
}
}
let _e1817 = local_23;
phi_6463_ = _e1817;
continue;
} else {
break;
}
continuing {
let _e1631 = phi_6463_;
phi_6224_ = _e1631;
phi_6220_ = (_e1225 + 1i);
}
}
let _e1823 = local_24;
phi_6391_ = _e1823;
if _e517 {
let _e1633 = dwPx;
let _e1634 = (_e1633 * 1.25f);
if (_e560 == (0.5f * _e558)) {
phi_6361_ = 1f;
} else {
let _e1638 = bq[0u];
let _e1639 = bq[0u];
let _e1642 = bq[1u];
let _e1643 = bq[1u];
if ((_e1638 * _e1639) > (_e1642 * _e1643)) {
let _e1646 = bq[0u];
phi_6360_ = sign(_e1646);
} else {
let _e1648 = bq[1u];
phi_6360_ = sign(_e1648);
}
let _e1651 = phi_6360_;
phi_6361_ = _e1651;
}
let _e1653 = phi_6361_;
let _e1655 = dwEarth;
let _e1657 = dwCool;
let _e1660 = bq;
param_113 = (_e1660 * vec2<f32>(70f, 70f));
let _e1662 = noise_f((&param_113));
let _e1666 = dwHaze;
let _e1669 = dwCool;
let _e1678 = dwCool;
let _e1680 = dwHaze;
let _e1685 = bq;
param_114 = (_e1685 * 60f);
let _e1687 = noise_f((&param_114));
let _e1699 = local_17;
phi_6391_ = mix(_e1699, mix(((((_e1655 * 1.4f) + (_e1657 * 0.14f)) * (0.6f + (0.7f * _e1662))) + (((((_e1666 * 0.55f) * _e884) + (_e1669 * 0.5f)) * smoothstep(0.45f, 1f, (_e560 * 50f))) * select(0.35f, 1f, (_e1653 > 0f)))), (((_e1678 * 1.2f) + (_e1680 * 0.4f)) + vec3<f32>(0.2f, 0.2f, 0.2f)), vec3((max(_e922, 0f) * smoothstep(0.3f, 0.9f, (_e1687 + 0.3f))))), vec3((1f - smoothstep((0.02f - _e1634), (0.02f + _e1634), _e560))));
}
let _e1702 = phi_6391_;
let _e1705 = (_e732 * smoothstep(0.02f, 0.1f, _e733));
phi_6392_ = _e1702;
if (_e1705 > 0.01f) {
let _e1707 = (_e725 * 6.2831855f);
let _e1708 = (*p_7);
let _e1719 = (((_e1708 - _e499) - (vec2<f32>(cos(_e1707), sin(_e1707)) * (_e562 * 0.62f))) + vec2<f32>(0f, (0.02f + (1.3f * (_e733 * _e733)))));
fq = _e1719;
let _e1721 = fq[0u];
let _e1723 = fq[1u];
if (_e1723 > 0f) {
let _e1725 = fq[1u];
phi_6389_ = (_e1725 * 0.5f);
} else {
let _e1727 = fq[1u];
phi_6389_ = _e1727;
}
let _e1729 = phi_6389_;
param_115 = (_e1719 * vec2<f32>(83.333336f, 83.333336f));
param_116 = _e880;
param_117 = _e1085;
param_118 = 0.7f;
let _e1734 = dwDrop_f((&param_115), (&param_116), (&param_117), (&param_118));
let _e1735 = dwSunC;
let _e1738 = dwPx;
phi_6392_ = mix(_e1702, (_e1734 + (_e1735 * 0.5f)), vec3((_e1705 * (1f - smoothstep(0.85f, (1f + (_e1738 * 83.333336f)), (length(vec2<f32>(_e1721, _e1729)) * 83.333336f))))));
}
let _e1747 = phi_6392_;
return _e1747;
}
fn dwSet_f() {
let _e435 = given.uRes[1u];
dwPx = (1f / _e435);
let _e439 = given.uOwn[0i];
dwFog = clamp(-(_e439), 0f, 1f);
dwNight = clamp(_e439, 0f, 1f);
let _e445 = given.uOwn[1i];
dwRose = clamp(-(_e445), 0f, 1f);
dwGreen = clamp(_e445, 0f, 1f);
let _e450 = given.uCue;
dwCue = ((4f * _e450) * (1f - _e450));
let _e454 = dwRose;
dwSunC = mix(vec3<f32>(1f, 0.74f, 0.42f), vec3<f32>(1f, 0.56f, 0.42f), vec3(_e454));
let _e457 = dwRose;
let _e460 = dwGreen;
dwHaze = mix(mix(vec3<f32>(0.7f, 0.4f, 0.16f), vec3<f32>(0.72f, 0.27f, 0.24f), vec3(_e457)), vec3<f32>(0.5f, 0.53f, 0.2f), vec3(_e460));
let _e463 = dwRose;
let _e466 = dwGreen;
dwCool = mix(mix(vec3<f32>(0.125f, 0.155f, 0.2f), vec3<f32>(0.15f, 0.11f, 0.25f), vec3(_e463)), vec3<f32>(0.2f, 0.29f, 0.23f), vec3(_e466));
let _e469 = dwRose;
let _e472 = dwGreen;
dwEarth = mix(mix(vec3<f32>(0.017f, 0.019f, 0.018f), vec3<f32>(0.034f, 0.014f, 0.03f), vec3(_e469)), vec3<f32>(0.012f, 0.04f, 0.012f), vec3(_e472));
let _e475 = dwHaze;
let _e476 = dwFog;
let _e479 = dwNight;
dwHaze = mix(mix(_e475, vec3<f32>(0.8f, 0.8f, 0.77f), vec3(_e476)), vec3<f32>(0.085f, 0.12f, 0.19f), vec3(_e479));
let _e482 = dwCool;
let _e483 = dwFog;
let _e486 = dwNight;
dwCool = mix(mix(_e482, vec3<f32>(0.56f, 0.585f, 0.61f), vec3(_e483)), vec3<f32>(0.012f, 0.02f, 0.042f), vec3(_e486));
let _e489 = dwEarth;
let _e490 = dwFog;
let _e493 = dwNight;
dwEarth = mix(mix(_e489, vec3<f32>(0.19f, 0.2f, 0.21f), vec3(_e490)), vec3<f32>(0.004f, 0.007f, 0.013f), vec3(_e493));
let _e496 = dwSunC;
let _e497 = dwFog;
let _e500 = dwNight;
dwSunC = mix(mix(_e496, vec3<f32>(1f, 0.97f, 0.92f), vec3(_e497)), vec3<f32>(0.55f, 0.68f, 0.85f), vec3(_e500));
let _e505 = given.uOwn[7i];
if (_e505 > 0f) {
let _e507 = dwEarth;
let _e508 = dwCool;
let _e510 = dwHaze;
dwEarth = mix(_e507, ((_e508 * 0.55f) + (_e510 * 0.08f)), vec3((0.75f * max(_e505, 0f))));
}
return;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_119: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var phi_6670_: vec3<f32>;
dwSet_f();
let _e438 = given.uVar;
if (_e438 < 0.5f) {
let _e440 = (*p_8);
param_119 = _e440;
let _e441 = dwOrb_f((&param_119));
phi_6670_ = _e441;
} else {
let _e442 = (*p_8);
param_120 = _e442;
let _e443 = dwGorse_f((&param_120));
phi_6670_ = _e443;
}
let _e445 = phi_6670_;
let _e447 = given.uTone;
param_121 = (_e445 * (1.25f + (0.5f * _e447)));
let _e451 = screenOf_f((&param_121));
let _e452 = clamp(_e451, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
let _e457 = dwFog;
return mix(_e452, ((_e452 * _e452) * (vec3<f32>(3f, 3f, 3f) - (_e452 * 2f))), vec3((0.75f - (0.35f * _e457))));
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_122: f32;
var phi_6671_: f32;
let _e437 = given.uStand[0u];
param_122 = _e437;
let _e438 = rot_f((&param_122));
let _e439 = (*p_9);
(*p_9) = (_e438 * _e439);
let _e443 = given.uBend[0u];
if (_e443 > 1.5f) {
let _e445 = (6.2831855f / _e443);
let _e446 = (*p_9);
let _e447 = length(_e446);
if (_e447 > 0.00001f) {
let _e450 = (*p_9)[1u];
let _e452 = (*p_9)[0u];
phi_6671_ = atan2(_e450, _e452);
} else {
phi_6671_ = 0f;
}
let _e455 = phi_6671_;
let _e462 = abs(((_e455 - (floor((_e455 / _e445)) * _e445)) - (3.1415927f / _e443)));
(*p_9) = (vec2<f32>(cos(_e462), sin(_e462)) * _e447);
}
let _e469 = given.uBend[1u];
let _e471 = (*p_9);
let _e472 = (*p_9);
let _e477 = (*p_9);
(*p_9) = (_e477 * max(0.2f, (1f + ((0.55f * _e469) * dot(_e471, _e472)))));
let _e481 = given.uBend[2u];
let _e484 = (*p_9)[1u];
let _e487 = given.uTime;
let _e491 = (*p_9)[1u];
let _e499 = (*p_9)[0u];
let _e504 = (*p_9)[0u];
let _e513 = (*p_9);
(*p_9) = (_e513 + (vec2<f32>((sin(((_e484 * 9f) + (_e487 * 0.53f))) + (0.6f * sin(((_e491 * 21f) - (_e487 * 0.71f))))), (sin(((_e499 * 8f) - (_e487 * 0.47f))) + (0.6f * sin(((_e504 * 19f) + (_e487 * 0.67f)))))) * (0.02f * _e481)));
let _e515 = (*p_9);
let _e518 = given.uStand[3u];
let _e522 = given.uStand;
return ((_e515 / vec2(_e518)) + _e522.yz);
}
fn main_1() {
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: vec2<f32>;
var param_127: vec3<f32>;
var param_128: f32;
var param_129: vec3<f32>;
var param_130: vec2<f32>;
var phi_6180_: vec2<f32>;
var phi_6181_: vec3<f32>;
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
phi_6180_ = _e465;
if _e468 {
param_123 = _e465;
let _e469 = worldStand_f((&param_123));
phi_6180_ = _e469;
}
let _e471 = phi_6180_;
param_124 = _e471;
let _e472 = render_f((&param_124));
let _e473 = max(_e472, vec3<f32>(0f, 0f, 0f));
phi_6181_ = _e473;
if _e468 {
param_125 = _e473;
param_126 = _e460;
let _e474 = worldColour_f((&param_125), (&param_126));
phi_6181_ = _e474;
}
let _e476 = phi_6181_;
param_127 = _e476;
let _e478 = given.uHue;
param_128 = _e478;
let _e479 = hueShift_f((&param_127), (&param_128));
param_129 = _e479;
let _e480 = grade_f((&param_129));
let _e482 = given.uTime;
param_130 = (_e454 + vec2((fract(_e482) * 91.7f)));
let _e487 = hash21_f((&param_130));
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
fn _naga_inverse_2x2_f32(m: mat2x2<f32>) -> mat2x2<f32> {
var adj: mat2x2<f32>;
adj[0][0] = m[1][1];
adj[0][1] = -m[0][1];
adj[1][0] = -m[1][0];
adj[1][1] = m[0][0];
let det: f32 = m[0][0] * m[1][1] - m[1][0] * m[0][1];
return adj * (1 / det);
}
