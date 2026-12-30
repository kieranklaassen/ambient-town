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
var<private> gtH: f32;
var<private> gtS: f32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> gtWorn: f32;
var<private> gtRnd: vec3<f32>;
var<private> gtMid: vec2<f32>;
var<private> gtIn: vec2<f32>;
var<private> gtOn: f32;
var<private> gtDyed: f32;
var<private> gtPale: f32;
var<private> gtNight: f32;
var<private> gtRings: f32;
var<private> gtFlat: f32;
var<private> gtGlass: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e422 = (*p);
(*p) = fract((_e422 * vec2<f32>(105.354f, 406.228f)));
let _e425 = (*p);
let _e426 = (*p);
let _e429 = (*p);
(*p) = (_e429 + vec2(dot(_e425, (_e426 + vec2<f32>(47.04f, 47.04f)))));
let _e433 = (*p)[0u];
let _e435 = (*p)[1u];
return fract((_e433 * _e435));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = (*c);
let _e430 = (*c)[2u];
let _e434 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e422.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e434)) * _e430);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e424 = (*c_1);
let _e429 = (*c_1);
let _e435 = (*c_1)[2u];
let _e437 = (*c_1)[1u];
let _e440 = mix(vec4<f32>(_e424.z, _e424.y, -1f, 0.6666667f), vec4<f32>(_e429.y, _e429.z, 0f, -0.33333334f), vec4(step(_e435, _e437)));
q = _e440;
let _e443 = (*c_1)[0u];
let _e448 = (*c_1)[0u];
let _e453 = q[0u];
let _e454 = (*c_1)[0u];
r = mix(vec4<f32>(_e440.x, _e440.y, _e440.w, _e443), vec4<f32>(_e448, _e440.y, _e440.z, _e440.x), vec4(step(_e453, _e454)));
let _e459 = r[0u];
let _e461 = r[3u];
let _e463 = r[1u];
let _e465 = (_e459 - min(_e461, _e463));
let _e467 = r[2u];
let _e468 = r[3u];
let _e469 = r[1u];
let _e476 = r[0u];
let _e479 = r[0u];
return vec3<f32>(abs((_e467 + ((_e468 - _e469) / ((6f * _e465) + 0.000001f)))), (_e465 / (_e476 + 0.000001f)), _e479);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5156_: bool;
let _e426 = given.uCalm;
let _e427 = (_e426 <= 0f);
phi_5156_ = _e427;
if _e427 {
let _e429 = given.uPull;
phi_5156_ = (_e429 <= 0f);
}
let _e432 = phi_5156_;
if _e432 {
let _e433 = (*c_2);
return _e433;
}
let _e434 = (*c_2);
param = _e434;
let _e435 = gradeToHsv_f((&param));
h = _e435;
let _e437 = given.uArcMid;
let _e439 = given.uArcWide;
let _e441 = h[0u];
let _e449 = h[1u];
let _e452 = h[2u];
param_1 = vec3<f32>(fract((_e437 + (_e439 * sin((6.2831855f * (_e441 - 0.32f)))))), (_e449 * 0.9f), _e452);
let _e454 = gradeToRgb_f((&param_1));
let _e455 = (*c_2);
let _e457 = given.uPull;
(*c_2) = mix(_e455, _e454, vec3(_e457));
let _e460 = (*c_2);
let _e462 = (*c_2);
(*c_2) = mix(_e462, vec3(dot(_e460, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e426));
let _e466 = min(_e426, 0.5f);
let _e467 = (*c_2);
return ((_e467 * (1f - (0.2f * _e466))) + vec3((0.024f * _e466)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e423 = (*turn);
let _e424 = (_e423 * 6.2831855f);
let _e425 = cos(_e424);
let _e426 = (*c_3);
let _e428 = (*c_3);
let _e433 = (*c_3);
return (((_e426 * _e425) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e428) * sin(_e424))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e433)) * (1f - _e425)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e422 = (*c_4);
return dot(_e422, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6032_: f32;
var phi_6033_: vec3<f32>;
var phi_6034_: f32;
let _e426 = (*c_5);
let _e430 = given.uTouch[0u];
(*c_5) = (min(_e426, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e430)));
let _e434 = (*c_5);
let _e437 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e434, vec3((1f + (select(1.1f, 0.7f, (_e437 < 0f)) * _e437)))), vec3<f32>(0f, 0f, 0f));
let _e445 = (*c_5);
param_2 = _e445;
let _e446 = worldLight_f((&param_2));
let _e449 = given.uTouch[3u];
phi_6032_ = _e446;
if (_e449 > 0f) {
let _e451 = (*c_5);
(*c_5) = max((_e451 + vec3((_e449 * (1f - (2f * min(_e446, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e459 = (*c_5);
param_3 = _e459;
let _e460 = worldLight_f((&param_3));
phi_6032_ = _e460;
}
let _e462 = phi_6032_;
let _e464 = given.uToned;
if (_e464 > 0f) {
let _e466 = clamp(_e462, 0f, 1f);
if (_e466 < 0.5f) {
let _e470 = given.uTones[0i];
let _e473 = given.uTones[1i];
phi_6033_ = mix(_e470, _e473, vec3(smoothstep(0f, 0.5f, _e466)));
} else {
let _e479 = given.uTones[1i];
let _e482 = given.uTones[2i];
phi_6033_ = mix(_e479, _e482, vec3(smoothstep(0.5f, 1f, _e466)));
}
let _e487 = phi_6033_;
let _e488 = (*c_5);
(*c_5) = mix(_e488, _e487, vec3(_e464));
}
let _e491 = (*c_5);
param_4 = _e491;
let _e492 = worldLight_f((&param_4));
let _e494 = (*c_5);
let _e497 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e492), _e494, vec3((1f + (select(1.2f, 1f, (_e497 < 0f)) * _e497)))), vec3<f32>(0f, 0f, 0f));
let _e507 = given.uMist[3u];
if (_e507 > 0f) {
let _e510 = (*p_1)[1u];
let _e512 = clamp((0.5f + _e510), 0f, 1f);
let _e514 = given.uMistFrom;
if (_e514 < 0f) {
phi_6034_ = mix(1f, (1f - _e512), -(_e514));
} else {
phi_6034_ = mix(1f, _e512, _e514);
}
let _e521 = phi_6034_;
let _e522 = (*c_5);
let _e524 = given.uMist;
(*c_5) = mix(_e522, _e524.xyz, vec3(clamp((_e507 * mix(1f, (1.4f * _e521), abs(_e514))), 0f, 1f)));
}
let _e533 = (*c_5);
let _e535 = given.uEdge;
let _e536 = (*p_1);
return (_e533 * (1f - (_e535 * smoothstep(0.3f, 1.05f, length((_e536 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e422 = (*light);
(*light) = max(_e422, vec3<f32>(0f, 0f, 0f));
let _e424 = (*light);
let _e425 = (*light);
let _e429 = (*light);
(*light) = ((_e424 * (vec3<f32>(1f, 1f, 1f) + (_e425 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e429));
let _e432 = (*light);
return pow(_e432, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e422 = (*a);
let _e423 = cos(_e422);
let _e424 = (*a);
let _e425 = sin(_e424);
return mat2x2<f32>(vec2<f32>(_e423, -(_e425)), vec2<f32>(_e425, _e423));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e427 = (*p_2);
let _e428 = floor(_e427);
let _e429 = (*p_2);
let _e430 = fract(_e429);
f = ((_e430 * _e430) * (vec2<f32>(3f, 3f) - (_e430 * 2f)));
param_5 = _e428;
let _e435 = hash21_f((&param_5));
param_6 = (_e428 + vec2<f32>(1f, 0f));
let _e437 = hash21_f((&param_6));
let _e439 = f[0u];
param_7 = (_e428 + vec2<f32>(0f, 1f));
let _e442 = hash21_f((&param_7));
param_8 = (_e428 + vec2<f32>(1f, 1f));
let _e444 = hash21_f((&param_8));
let _e445 = f[0u];
let _e448 = f[1u];
return mix(mix(_e435, _e437, _e439), mix(_e442, _e444, _e445), _e448);
}
fn fbm_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var param_9: vec2<f32>;
var param_10: f32;
var phi_5332_: f32;
var phi_5331_: f32;
var phi_5330_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_5332_ = 0.5f;
phi_5331_ = 0f;
phi_5330_ = 0i;
loop {
let _e425 = phi_5332_;
let _e427 = phi_5331_;
let _e429 = phi_5330_;
local = _e427;
if (_e429 < 5i) {
let _e431 = (*p_3);
param_9 = _e431;
let _e432 = noise_f((&param_9));
param_10 = 0.5f;
let _e435 = rot_f((&param_10));
let _e436 = (*p_3);
(*p_3) = (((_e435 * _e436) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e425 * 0.5f);
local_2 = (_e427 + (_e425 * _e432));
continue;
} else {
break;
}
continuing {
let _e446 = local_1;
phi_5332_ = _e446;
let _e449 = local_2;
phi_5331_ = _e449;
phi_5330_ = (_e429 + 1i);
}
}
let _e443 = local;
return _e443;
}
fn gtGone_f(m: ptr<function, vec2<f32>>) -> f32 {
var param_11: vec2<f32>;
var phi_5339_: f32;
let _e423 = gtWorn;
if (_e423 > 0f) {
let _e425 = (*m);
param_11 = ((_e425 * 4.5f) + vec2<f32>(3f, 3f));
let _e428 = fbm_f((&param_11));
let _e430 = gtRnd[0u];
let _e434 = gtWorn;
phi_5339_ = smoothstep(0f, 0.02f, (((_e428 + (0.1f * _e430)) - 0.86f) + (0.29f * _e434)));
} else {
phi_5339_ = 0f;
}
let _e439 = phi_5339_;
return _e439;
}
fn gtTo_f(k: ptr<function, i32>) -> vec3<f32> {
let _e422 = (*k);
let _e425 = given.uKind[_e422];
let _e426 = (*k);
let _e429 = given.uKind[_e426];
return (_e425 * _e429);
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e422 = (*x);
let _e424 = (clamp(_e422, 0f, 1f) * 15f);
let _e426 = i32(floor(_e424));
let _e429 = given.uBands[_e426];
let _e434 = given.uBands[min((_e426 + 1i), 15i)];
return mix(_e429, _e434, fract(_e424));
}
fn gtOf_f(k_1: ptr<function, i32>) -> f32 {
var phi_5333_: f32;
var phi_5334_: f32;
var phi_5335_: f32;
var phi_5336_: f32;
let _e422 = (*k_1);
if (_e422 == 0i) {
let _e425 = given.uDrone;
phi_5336_ = _e425;
} else {
let _e426 = (*k_1);
if (_e426 == 1i) {
let _e429 = given.uPad;
phi_5335_ = _e429;
} else {
let _e430 = (*k_1);
if (_e430 == 2i) {
let _e433 = given.uTexture;
phi_5334_ = _e433;
} else {
let _e434 = (*k_1);
if (_e434 == 3i) {
let _e437 = given.uPhrase;
phi_5333_ = _e437;
} else {
let _e439 = given.uHits;
phi_5333_ = _e439;
}
let _e441 = phi_5333_;
phi_5334_ = _e441;
}
let _e443 = phi_5334_;
phi_5335_ = _e443;
}
let _e445 = phi_5335_;
phi_5336_ = _e445;
}
let _e447 = phi_5336_;
return _e447;
}
fn gtBand_f(y: ptr<function, f32>, x_1: ptr<function, f32>, h_1: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
var param_12: i32;
var param_13: f32;
var param_14: i32;
var param_15: i32;
var param_16: i32;
var phi_5337_: vec3<f32>;
var phi_5338_: vec3<f32>;
let _e430 = (*x_1);
let _e436 = (*y);
(*y) = (_e436 + (0.5f * abs(((2f * fract(_e430)) - 1f))));
let _e438 = (*y);
let _e439 = floor(_e438);
let _e440 = (*y);
let _e441 = (_e440 - _e439);
let _e442 = (_e439 * 2f);
let _e447 = i32((_e442 - (floor((_e442 / 5f)) * 5f)));
param_12 = _e447;
let _e448 = gtOf_f((&param_12));
param_13 = clamp((0.08f + (0.11f * _e439)), 0f, 1f);
let _e455 = band_f((&param_13));
(*lit) = ((_e448 * (0.3f + (0.7f * _e441))) * (0.5f + (0.5f * _e455)));
param_14 = _e447;
let _e459 = gtTo_f((&param_14));
let _e464 = (*h_1)[0u];
if (_e441 > 0.86f) {
param_15 = _e447;
let _e469 = gtTo_f((&param_15));
phi_5338_ = mix(vec3<f32>(0.9f, 0.86f, 0.76f), _e469, vec3<f32>(0.2f, 0.2f, 0.2f));
} else {
if (_e441 < 0.1f) {
param_16 = _e447;
let _e472 = gtTo_f((&param_16));
phi_5337_ = (_e472 * 0.1f);
} else {
phi_5337_ = ((_e459 * mix(0.28f, 1f, (_e441 * _e441))) * (0.75f + (0.5f * _e464)));
}
let _e475 = phi_5337_;
phi_5338_ = _e475;
}
let _e477 = phi_5338_;
return _e477;
}
fn gtWave_f(s: ptr<function, f32>, v: ptr<function, f32>) -> f32 {
var q_1: vec2<f32>;
let _e424 = (*s);
let _e428 = (*v);
let _e430 = vec2<f32>(((fract(_e424) - 0.5f) * 2.2f), (_e428 + 0.05f));
q_1 = _e430;
let _e431 = length(_e430);
let _e433 = q_1[1u];
let _e435 = q_1[0u];
let _e445 = (*v);
let _e446 = (*s);
return max(step(_e445, (-0.55f + (0.35f * sin((6.2831855f * (_e446 + 0.1f)))))), select(0f, select(0f, 1f, (fract((((atan2(_e433, (_e435 + 0.00001f)) * 0.15915494f) - (_e431 * 0.95f)) + 0.2f)) < 0.5f)), (_e431 < 0.8f)));
}
fn gtDye_f(pc: ptr<function, vec4<f32>>) -> vec3<f32> {
let _e422 = (*pc);
let _e425 = (*pc)[3u];
let _e428 = (_e422.xyz / vec3(max(_e425, 0.02f)));
let _e432 = clamp(mix(vec3(dot(_e428, vec3<f32>(0.33f, 0.33f, 0.33f))), _e428, vec3<f32>(1.4f, 1.4f, 1.4f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
return ((_e432 * _e432) * vec3<f32>(1f, 0.8f, 1f));
}
fn gtStain_f(pc_1: ptr<function, vec4<f32>>, teal: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_17: vec4<f32>;
let _e424 = (*pc_1);
param_17 = _e424;
let _e425 = gtDye_f((&param_17));
let _e429 = (*teal);
return mix(mix(vec3(dot(_e425, vec3<f32>(0.3f, 0.5f, 0.2f))), _e425, vec3<f32>(0.76f, 0.76f, 0.76f)), _e429, vec3<f32>(0.22f, 0.22f, 0.22f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_369_: bool;
var phi_376_: bool;
var phi_383_: bool;
let _e423 = (*uv)[0u];
let _e424 = (_e423 < 0f);
phi_369_ = _e424;
if !(_e424) {
let _e426 = (*uv)[0u];
phi_369_ = (_e426 > 1f);
}
let _e429 = phi_369_;
phi_376_ = _e429;
if !(_e429) {
let _e432 = (*uv)[1u];
phi_376_ = (_e432 < 0f);
}
let _e435 = phi_376_;
phi_383_ = _e435;
if !(_e435) {
let _e438 = (*uv)[1u];
phi_383_ = (_e438 > 1f);
}
let _e441 = phi_383_;
if _e441 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e442 = (*uv);
let _e443 = textureSample(uMapT, uMapS, _e442);
return _e443;
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_18: vec2<f32>;
var param_19: vec2<f32>;
let _e424 = (*p_4);
param_18 = _e424;
let _e425 = hash21_f((&param_18));
let _e426 = (*p_4);
param_19 = ((_e426 + vec2(_e425)) + vec2<f32>(17.3f, 17.3f));
let _e430 = hash21_f((&param_19));
return vec2<f32>(_e425, _e430);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e422 = (*n);
return fract((sin((_e422 * 127.1f)) * 43758.547f));
}
fn gtCut_f(u: ptr<function, f32>, v_1: ptr<function, f32>, px: ptr<function, f32>, seed: ptr<function, f32>) {
var param_20: f32;
var param_21: f32;
var param_22: vec2<f32>;
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var hlf: vec2<f32>;
var q_2: vec2<f32>;
var h_2: vec2<f32>;
var param_25: vec2<f32>;
var param_26: vec2<f32>;
var param_27: f32;
var b: vec2<f32>;
var phi_5340_: f32;
var phi_5341_: f32;
let _e437 = (*v_1);
let _e438 = gtH;
let _e440 = floor((_e437 / _e438));
let _e441 = (*v_1);
let _e442 = gtH;
let _e446 = gtH;
let _e447 = (*seed);
param_20 = (_e440 + _e447);
let _e449 = hash11_f((&param_20));
let _e452 = (_e446 * (0.92f + (0.3f * _e449)));
let _e453 = (*u);
let _e456 = (*seed);
param_21 = ((_e440 * 1.7f) + _e456);
let _e458 = hash11_f((&param_21));
let _e460 = ((_e453 / _e452) + (_e458 * 7f));
let _e461 = floor(_e460);
let _e463 = (*seed);
param_22 = vec2<f32>(_e461, (_e440 + _e463));
let _e466 = hash21_f((&param_22));
phi_5340_ = _e461;
if ((_e460 - _e461) < ((0.44f * (_e466 - 0.5f)) + 0.22f)) {
phi_5340_ = (_e461 - 1f);
}
let _e473 = phi_5340_;
let _e474 = (*seed);
param_23 = vec2<f32>(_e473, (_e440 + _e474));
let _e477 = hash21_f((&param_23));
let _e481 = ((_e473 + (0.44f * (_e477 - 0.5f))) + 0.22f);
let _e482 = (_e473 + 1f);
let _e483 = (*seed);
param_24 = vec2<f32>(_e482, (_e440 + _e483));
let _e486 = hash21_f((&param_24));
let _e490 = ((_e482 + (0.44f * (_e486 - 0.5f))) + 0.22f);
let _e494 = gtH;
hlf = vec2<f32>(((0.5f * (_e490 - _e481)) * _e452), (0.5f * _e494));
let _e501 = gtH;
q_2 = vec2<f32>(((_e460 - (0.5f * (_e481 + _e490))) * _e452), ((fract((_e441 / _e442)) - 0.5f) * _e501));
let _e507 = (*seed);
param_25 = vec2<f32>(((_e473 * 1.31f) + 3f), ((_e440 * 1.17f) + _e507));
let _e510 = hash22_f((&param_25));
h_2 = _e510;
let _e512 = (*seed);
param_26 = vec2<f32>(((_e440 + 5f) + _e512), _e473);
let _e515 = hash21_f((&param_26));
gtRnd = vec3<f32>(_e510.x, _e510.y, _e515);
let _e519 = (*u);
let _e521 = q_2[0u];
let _e523 = (*v_1);
let _e525 = q_2[1u];
gtMid = vec2<f32>((_e519 - _e521), (_e523 - _e525));
let _e530 = given.uOwn[1i];
if (_e530 < 0f) {
let _e532 = -(_e530);
let _e534 = h_2[1u];
param_27 = (((_e534 - 0.5f) * 1.5f) * _e532);
let _e538 = rot_f((&param_27));
let _e539 = q_2;
q_2 = (_e538 * _e539);
let _e541 = q_2[1u];
let _e543 = h_2[0u];
let _e548 = q_2[0u];
q_2[0u] = (_e548 + (((_e541 * (_e543 - 0.5f)) * 2f) * _e532));
let _e550 = q_2[0u];
let _e552 = gtRnd[2u];
let _e557 = q_2[1u];
q_2[1u] = (_e557 + (((_e550 * (_e552 - 0.5f)) * 1.1f) * _e532));
let _e559 = gtRnd[2u];
let _e561 = gtRnd[2u];
let _e566 = hlf;
hlf = (_e566 * (1f - (_e532 * (0.02f + ((0.3f * _e559) * _e561)))));
}
let _e568 = q_2[1u];
let _e570 = q_2[0u];
let _e573 = h_2[0u];
let _e577 = q_2;
let _e578 = (_e577 + ((vec2<f32>(-(_e568), _e570) * (_e573 - 0.5f)) * 0.16f));
q_2 = _e578;
let _e579 = hlf;
gtIn = (_e578 / _e579);
let _e583 = h_2[1u];
let _e588 = gtS;
let _e591 = ((abs(_e578) - (_e579 * (0.9f - (0.1f * _e583)))) + vec2((0.0025f * _e588)));
b = _e591;
let _e595 = b[0u];
let _e597 = b[1u];
let _e601 = gtS;
let _e603 = ((length(max(_e591, vec2<f32>(0f, 0f))) + min(max(_e595, _e597), 0f)) - (0.0025f * _e601));
phi_5341_ = _e603;
if (_e530 > 0f) {
let _e605 = q_2;
let _e606 = hlf;
let _e610 = h_2[1u];
let _e614 = hlf[0u];
let _e616 = hlf[1u];
phi_5341_ = mix(_e603, (((length((_e605 / _e606)) - 0.97f) + (0.16f * _e610)) * min(_e614, _e616)), _e530);
}
let _e621 = phi_5341_;
let _e622 = (*px);
let _e624 = (*px);
gtOn = (1f - smoothstep((-0.7f * _e622), (0.7f * _e624), _e621));
return;
}
fn gtWater_f(p_5: ptr<function, vec2<f32>>, t: ptr<function, f32>) -> vec3<f32> {
var H: vec3<f32>;
var d: vec2<f32>;
var phi_5900_: vec2<f32>;
var phi_5899_: i32;
var phi_5907_: vec2<f32>;
var phi_5908_: f32;
var phi_5905_: f32;
var phi_5903_: vec2<f32>;
var phi_5902_: i32;
var local_3: vec2<f32>;
var local_4: vec2<f32>;
var local_5: vec2<f32>;
var local_6: vec2<f32>;
var local_7: vec2<f32>;
var local_8: f32;
var local_9: f32;
var local_10: vec2<f32>;
let _e425 = (*p_5);
phi_5900_ = vec2<f32>();
phi_5899_ = 0i;
phi_5907_ = _e425;
loop {
let _e427 = phi_5900_;
let _e429 = phi_5899_;
let _e431 = phi_5907_;
local_4 = _e427;
local_5 = _e427;
if (_e429 < 3i) {
H = vec3<f32>(0f, 0f, 0f);
phi_5908_ = 15f;
phi_5905_ = 0.4f;
phi_5903_ = vec2<f32>(0f, 0f);
phi_5902_ = 0i;
loop {
let _e434 = phi_5908_;
let _e436 = phi_5905_;
let _e438 = phi_5903_;
let _e440 = phi_5902_;
local_6 = _e438;
local_3 = _e438;
if (_e440 < 6i) {
let _e442 = f32(_e440);
let _e445 = vec2<f32>(cos(_e436), sin(_e436));
d = _e445;
let _e448 = (*t);
let _e456 = d[1u];
let _e459 = d[0u];
let _e464 = (*t);
let _e470 = ((((dot(_e445, _e431) * _e434) + (_e448 * (0.55f + (0.12f * _e442)))) + (_e442 * 1.9f)) + (1.4f * sin(((((dot(_e431, vec2<f32>(-(_e456), _e459)) * _e434) * 0.4f) + (_e464 * 0.21f)) + _e442))));
let _e476 = d[0u];
let _e477 = d[0u];
let _e479 = d[1u];
let _e480 = d[1u];
let _e482 = d[0u];
let _e483 = d[1u];
let _e488 = H;
H = (_e488 + (vec3<f32>((_e476 * _e477), (_e479 * _e480), (_e482 * _e483)) * sin(_e470)));
local_8 = (_e434 * 1.24f);
local_9 = (_e436 + 2.4f);
local_10 = (_e438 + ((_e445 * cos(_e470)) / vec2(_e434)));
continue;
} else {
break;
}
continuing {
let _e533 = local_8;
phi_5908_ = _e533;
let _e536 = local_9;
phi_5905_ = _e536;
let _e539 = local_10;
phi_5903_ = _e539;
phi_5902_ = (_e440 + 1i);
}
}
let _e493 = (*p_5);
let _e495 = local_3;
local_7 = (_e493 + (_e495 * 0.42f));
continue;
} else {
break;
}
continuing {
let _e526 = local_6;
phi_5900_ = _e526;
phi_5899_ = (_e429 + 1i);
let _e530 = local_7;
phi_5907_ = _e530;
}
}
let _e500 = H[0u];
let _e504 = H[1u];
let _e509 = H[2u];
let _e511 = H[2u];
let _e518 = local_4;
let _e521 = local_5;
return vec3<f32>(_e518.x, _e521.y, (1f / (0.12f + abs((((1f + (0.42f * _e500)) * (1f + (0.42f * _e504))) - ((0.176f * _e509) * _e511))))));
}
fn gtSea_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var wa: vec3<f32>;
var param_28: vec2<f32>;
var param_29: f32;
var q_3: vec2<f32>;
var ctr: vec2<f32>;
var rc: vec2<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var h_3: vec3<f32>;
var param_34: i32;
var param_35: i32;
var param_36: i32;
var param_37: i32;
var param_38: i32;
var param_39: i32;
var param_40: i32;
var pc_2: vec4<f32>;
var param_41: vec2<f32>;
var param_42: vec4<f32>;
var param_43: vec3<f32>;
var param_44: f32;
var param_45: f32;
var pc_3: vec4<f32>;
var param_46: vec2<f32>;
var param_47: vec4<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: i32;
var param_55: vec2<f32>;
var param_56: vec3<f32>;
var phi_5913_: f32;
var phi_5909_: f32;
var phi_5915_: f32;
var phi_5914_: f32;
var phi_5940_: f32;
var phi_5919_: f32;
var phi_5918_: f32;
var phi_5921_: vec3<f32>;
var phi_5923_: vec3<f32>;
var phi_5983_: vec3<f32>;
var phi_5934_: vec3<f32>;
var phi_5933_: vec3<f32>;
var phi_5932_: vec3<f32>;
var phi_5930_: vec3<f32>;
var phi_5946_: f32;
var phi_5945_: f32;
var phi_5944_: f32;
var phi_5943_: f32;
var phi_5976_: f32;
var phi_5959_: vec3<f32>;
var phi_5975_: f32;
var phi_5958_: vec3<f32>;
var phi_5974_: f32;
var phi_5965_: vec3<f32>;
var phi_5957_: vec3<f32>;
var phi_5973_: f32;
var phi_5964_: vec3<f32>;
var phi_5956_: vec3<f32>;
var phi_5972_: f32;
var phi_5963_: vec3<f32>;
var phi_5955_: vec3<f32>;
var phi_5970_: f32;
var phi_5962_: vec3<f32>;
var phi_5954_: vec3<f32>;
var phi_5969_: f32;
var phi_5961_: vec3<f32>;
var phi_5953_: vec3<f32>;
var phi_5968_: f32;
var phi_5960_: vec3<f32>;
var phi_5952_: vec3<f32>;
var phi_6019_: vec3<f32>;
var phi_5993_: vec3<f32>;
var phi_5977_: f32;
var phi_5978_: f32;
var phi_5991_: vec3<f32>;
var phi_6010_: f32;
var phi_5996_: vec3<f32>;
var phi_5997_: f32;
var phi_5998_: vec3<f32>;
var phi_6002_: vec3<f32>;
var phi_6026_: vec3<f32>;
var phi_6022_: vec3<f32>;
var phi_6023_: vec3<f32>;
var phi_6029_: vec3<f32>;
let _e458 = gtS;
gtH = (0.0128f * _e458);
let _e462 = given.uOwn[5i];
let _e465 = given.uOwn[6i];
let _e466 = max(_e465, 0f);
let _e468 = max(-(_e465), 0f);
phi_5913_ = 1f;
if (_e462 > 0f) {
let _e472 = (*p_6)[1u];
let _e476 = (1f / max((1f - ((1.25f * _e462) * _e472)), 0.2f));
let _e478 = (*p_6)[0u];
let _e479 = (*p_6)[1u];
(*p_6) = ((vec2<f32>(_e478, (_e479 + (0.14f * _e462))) * _e476) * mix(1f, 0.95f, _e462));
phi_5913_ = _e476;
}
let _e487 = phi_5913_;
let _e489 = given.uTime;
let _e491 = (*p_6);
param_28 = _e491;
param_29 = (_e489 * 0.8f);
let _e492 = gtWater_f((&param_28), (&param_29));
wa = _e492;
let _e493 = (*p_6);
if (_e465 == 0f) {
let _e497 = given.uSpace;
phi_5909_ = mix(0.032f, 0.058f, _e497);
} else {
let _e500 = given.uSpace;
phi_5909_ = ((mix(0.032f, 0.058f, _e500) * (1f + (1.4f * _e466))) * (1f - _e468));
}
let _e508 = phi_5909_;
let _e510 = (_e493 + (_e492.xy * _e508));
q_3 = _e510;
let _e514 = (vec2<f32>(0.3f, -0.1f) * (1f - max(-(_e462), 0f)));
ctr = _e514;
rc = (_e510 - _e514);
let _e518 = given.uOwn[4i];
phi_5915_ = 1f;
if (_e518 > 0f) {
let _e522 = (0.6f + (1.7f * (1f - _e518)));
let _e523 = rc;
let _e528 = (floor(((_e523 / vec2(_e522)) + vec2<f32>(0.5f, 0.5f))) * _e522);
rc = (_e523 - _e528);
let _e530 = ctr;
ctr = (_e530 + _e528);
phi_5915_ = (1f - (0.54f * _e518));
}
let _e535 = phi_5915_;
phi_5914_ = _e535;
if (_e518 < 0f) {
phi_5914_ = max((1f + _e518), 0.001f);
}
let _e540 = phi_5914_;
let _e541 = rc;
let _e542 = length(_e541);
let _e545 = given.uRes[1u];
let _e546 = (_e487 / _e545);
let _e547 = (0.62f * _e540);
let _e548 = (_e542 < _e547);
if _e548 {
let _e549 = gtH;
let _e553 = gtH;
let _e554 = ((floor((_e542 / _e549)) + 0.5f) * _e553);
let _e556 = rc[0u];
let _e558 = rc[1u];
phi_5940_ = _e554;
phi_5919_ = _e542;
phi_5918_ = (atan2(_e556, (_e558 + 0.00001f)) * _e554);
} else {
let _e563 = q_3[1u];
let _e565 = q_3[0u];
let _e570 = q_3[0u];
let _e573 = q_3[0u];
let _e574 = q_3[1u];
phi_5940_ = 1f;
phi_5919_ = ((_e563 + (0.035f * sin((_e565 * 5f)))) + (0.3f * _e570));
phi_5918_ = (_e573 - (0.3f * _e574));
}
let _e578 = phi_5940_;
let _e580 = phi_5919_;
let _e582 = phi_5918_;
param_30 = _e582;
param_31 = _e580;
param_32 = _e546;
param_33 = select(90f, 3f, _e548);
gtCut_f((&param_30), (&param_31), (&param_32), (&param_33));
let _e584 = gtRnd;
h_3 = _e584;
let _e590 = gtOn;
gtOn = (_e590 * smoothstep(0f, (_e546 * 1.5f), (abs((_e542 - _e547)) - 0.001f)));
let _e593 = h_3[0u];
let _e595 = mix(vec3<f32>(0.78f, 0.8f, 0.76f), vec3<f32>(0.95f, 0.92f, 0.84f), vec3(_e593));
let _e597 = h_3[1u];
let _e599 = mix(vec3<f32>(0.01f, 0.06f, 0.12f), vec3<f32>(0.02f, 0.11f, 0.19f), vec3(_e597));
let _e600 = h_3[0u];
let _e602 = mix(vec3<f32>(0.02f, 0.27f, 0.36f), vec3<f32>(0.05f, 0.38f, 0.44f), vec3(_e600));
let _e603 = h_3[1u];
let _e605 = mix(vec3<f32>(0.2f, 0.52f, 0.48f), vec3<f32>(0.36f, 0.66f, 0.6f), vec3(_e603));
let _e606 = h_3[0u];
let _e608 = mix(vec3<f32>(1f, 0.66f, 0.2f), vec3<f32>(0.98f, 0.8f, 0.4f), vec3(_e606));
let _e609 = gtDyed;
phi_5983_ = _e608;
phi_5934_ = _e605;
phi_5933_ = _e599;
phi_5932_ = _e602;
phi_5930_ = _e595;
if (_e609 > 0f) {
let _e611 = gtPale;
if (_e611 > 0f) {
param_34 = 2i;
let _e613 = gtTo_f((&param_34));
let _e616 = h_3[0u];
phi_5921_ = ((vec3<f32>(0.25f, 0.25f, 0.25f) + (_e613 * 0.8f)) * (0.85f + (0.2f * _e616)));
} else {
param_35 = 0i;
let _e620 = gtTo_f((&param_35));
let _e621 = h_3[0u];
phi_5921_ = (_e620 * (0.06f + (0.07f * _e621)));
}
let _e626 = phi_5921_;
let _e627 = gtDyed;
let _e630 = gtNight;
if (_e630 > 0f) {
param_36 = 3i;
let _e632 = gtTo_f((&param_36));
phi_5923_ = (_e632 * 0.75f);
} else {
param_37 = 0i;
let _e634 = gtTo_f((&param_37));
phi_5923_ = (_e634 * 0.16f);
}
let _e637 = phi_5923_;
let _e638 = gtDyed;
param_38 = 0i;
let _e641 = gtTo_f((&param_38));
let _e642 = h_3[0u];
let _e646 = gtDyed;
param_39 = 1i;
let _e649 = gtTo_f((&param_39));
let _e650 = h_3[1u];
let _e654 = gtDyed;
param_40 = 3i;
let _e657 = gtTo_f((&param_40));
let _e659 = gtDyed;
phi_5983_ = mix(_e608, (_e657 + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3((0.6f * _e659)));
phi_5934_ = mix(_e605, (_e649 * (0.7f + (0.3f * _e650))), vec3(_e654));
phi_5933_ = mix(_e599, _e637, vec3(_e638));
phi_5932_ = mix(_e602, (_e641 * (0.5f + (0.3f * _e642))), vec3(_e646));
phi_5930_ = mix(_e595, _e626, vec3(_e627));
}
let _e664 = phi_5983_;
let _e666 = phi_5934_;
let _e668 = phi_5933_;
let _e670 = phi_5932_;
let _e672 = phi_5930_;
if _e548 {
let _e674 = gtMid[1u];
let _e675 = (_e674 / _e540);
let _e677 = gtMid[0u];
let _e678 = (_e677 / _e578);
if (_e675 < 0.058f) {
phi_5969_ = 1f;
phi_5961_ = vec3<f32>(0f, 0f, 0f);
phi_5953_ = _e672;
} else {
if (_e675 < 0.4f) {
let _e684 = (log((_e675 * 17.24138f)) * 2.589303f);
let _e685 = floor(_e684);
let _e686 = (_e678 * 2.546479f);
let _e692 = (_e686 + (0.5f * (_e685 - (floor((_e685 / 2f)) * 2f))));
let _e694 = (fract(_e692) - 0.5f);
let _e695 = (_e694 * 2f);
let _e696 = (_e684 - _e685);
phi_5946_ = _e692;
phi_5945_ = _e685;
phi_5944_ = _e696;
phi_5943_ = _e695;
if (_e696 > (1f - ((_e694 * 1.9f) * _e695))) {
let _e702 = (_e685 + 1f);
let _e708 = (_e686 + (0.5f * (_e702 - (floor((_e702 / 2f)) * 2f))));
phi_5946_ = _e708;
phi_5945_ = _e702;
phi_5944_ = (_e696 - 1f);
phi_5943_ = ((fract(_e708) - 0.5f) * 2f);
}
let _e713 = phi_5946_;
let _e715 = phi_5945_;
let _e717 = phi_5944_;
let _e719 = phi_5943_;
let _e723 = ((1f - ((0.95f * _e719) * _e719)) - _e717);
let _e733 = (_e715 - (floor((_e715 / 2f)) * 2f));
let _e735 = ((floor(_e713) + 0.5f) - (0.5f * _e733));
let _e737 = (_e735 * 0.3926991f);
let _e738 = ctr;
param_41 = (((_e738 + (vec2<f32>(sin(_e737), cos(_e737)) * (_e540 * (0.058f * exp(((_e715 + 0.35f) * 0.3862043f)))))) * vec2<f32>(0.5618f, -1f)) + vec2<f32>(0.5f, 0.5f));
let _e747 = piece_f((&param_41));
pc_2 = _e747;
let _e749 = pc_2[3u];
let _e751 = given.uEnergy;
let _e755 = clamp((_e749 * (0.75f + (0.6f * _e751))), 0f, 1f);
param_42 = _e747;
param_43 = _e670;
let _e756 = gtStain_f((&param_42), (&param_43));
phi_5970_ = 0f;
phi_5962_ = ((_e756 * _e755) * smoothstep(0.4f, 0.5f, _e723));
phi_5954_ = mix(mix(_e668, (_e756 * 0.2f), vec3((0.7f * smoothstep(0.2f, 0.7f, _e755)))), mix(mix(_e672, mix(select(_e666, _e670, vec3((_e733 < 0.5f))), (_e756 * 0.75f), vec3(smoothstep(0.12f, 0.5f, _e755))), vec3(smoothstep(0.42f, 0.5f, _e723))), mix(_e668, (_e756 * 0.3f), vec3(_e755)), vec3(smoothstep(0.95f, 1f, _e723))), vec3(smoothstep(0.16f, 0.2f, _e723)));
} else {
if (_e675 < 0.414f) {
phi_5972_ = 1f;
phi_5963_ = vec3<f32>(0f, 0f, 0f);
phi_5955_ = _e672;
} else {
if (_e675 < 0.43f) {
phi_5973_ = 0f;
phi_5964_ = vec3<f32>(0f, 0f, 0f);
phi_5956_ = _e668;
} else {
if (_e675 < 0.58f) {
param_44 = (_e678 * 2.069014f);
param_45 = ((_e675 - 0.505f) * 13.333333f);
let _e790 = gtWave_f((&param_44), (&param_45));
let _e801 = given.uKind[0i];
let _e804 = given.uDrone;
phi_5974_ = 0f;
phi_5965_ = (((_e801 * (_e790 * 0.7f)) * _e804) * clamp(((_e675 - 0.44f) * 10f), 0f, 1f));
phi_5957_ = mix(_e672, mix(_e668, _e670, vec3(clamp(((_e675 - 0.45f) * 11.111111f), 0f, 1f))), vec3(_e790));
} else {
if (_e675 < 0.592f) {
phi_5975_ = 0f;
phi_5958_ = _e668;
} else {
if (_e675 < 0.604f) {
phi_5976_ = 0f;
phi_5959_ = _e666;
} else {
phi_5976_ = 1f;
phi_5959_ = _e672;
}
let _e813 = phi_5976_;
let _e815 = phi_5959_;
phi_5975_ = _e813;
phi_5958_ = _e815;
}
let _e817 = phi_5975_;
let _e819 = phi_5958_;
phi_5974_ = _e817;
phi_5965_ = vec3<f32>(0f, 0f, 0f);
phi_5957_ = _e819;
}
let _e821 = phi_5974_;
let _e823 = phi_5965_;
let _e825 = phi_5957_;
phi_5973_ = _e821;
phi_5964_ = _e823;
phi_5956_ = _e825;
}
let _e827 = phi_5973_;
let _e829 = phi_5964_;
let _e831 = phi_5956_;
phi_5972_ = _e827;
phi_5963_ = _e829;
phi_5955_ = _e831;
}
let _e833 = phi_5972_;
let _e835 = phi_5963_;
let _e837 = phi_5955_;
phi_5970_ = _e833;
phi_5962_ = _e835;
phi_5954_ = _e837;
}
let _e839 = phi_5970_;
let _e841 = phi_5962_;
let _e843 = phi_5954_;
phi_5969_ = _e839;
phi_5961_ = _e841;
phi_5953_ = _e843;
}
let _e845 = phi_5969_;
let _e847 = phi_5961_;
let _e849 = phi_5953_;
phi_5968_ = _e845;
phi_5960_ = _e847;
phi_5952_ = _e849;
} else {
let _e851 = gtMid[1u];
let _e853 = floor((_e851 * 13.020833f));
let _e855 = gtMid[0u];
let _e858 = ((_e855 * 9f) + (0.07f * _e853));
let _e859 = gtMid[1u];
let _e866 = ((_e859 - ((_e853 + 0.5f) * 0.0768f)) - (0.015f * sin((6.2831855f * _e858))));
let _e867 = gtMid[0u];
let _e869 = q_3[1u];
let _e872 = q_3[1u];
param_46 = ((vec2<f32>((_e867 + (0.3f * _e869)), _e872) * vec2<f32>(0.5618f, -1f)) + vec2<f32>(0.5f, 0.5f));
let _e876 = piece_f((&param_46));
pc_3 = _e876;
let _e878 = pc_3[3u];
let _e880 = given.uEnergy;
let _e884 = clamp((_e878 * (0.75f + (0.6f * _e880))), 0f, 1f);
param_47 = _e876;
param_48 = _e670;
let _e885 = gtStain_f((&param_47), (&param_48));
let _e901 = (1f - smoothstep(-0.003f, 0.003f, (abs(_e866) - max((0.0085f * smoothstep(0.35f, 0.45f, (abs((fract(((_e858 * 0.27f) + (0.37f * _e853))) - 0.5f)) * 2f))), (0.026f * smoothstep(0.08f, 0.6f, _e884))))));
let _e912 = h_3[2u];
phi_5968_ = 0f;
phi_5960_ = ((_e885 * _e884) * _e901);
phi_5952_ = mix(mix(_e672, _e666, vec3((0.1f * _e912))), mix(mix(_e670, _e668, vec3(step(_e866, -0.004f))), (_e885 * select(0.35f, 0.85f, (_e866 > 0f))), vec3(smoothstep(0.08f, 0.3f, _e884))), vec3(_e901));
}
let _e921 = phi_5968_;
let _e923 = phi_5960_;
let _e925 = phi_5952_;
let _e926 = gtRings;
phi_6019_ = _e923;
phi_5993_ = _e925;
phi_5977_ = _e921;
if (_e926 > 0f) {
let _e928 = ctr;
let _e933 = q_3[0u];
let _e935 = ctr[0u];
let _e938 = q_3[1u];
let _e940 = ctr[1u];
let _e943 = atan2((_e933 - _e935), ((_e938 - _e940) + 0.00001f));
param_49 = (length((_e510 - _e928)) * 8f);
param_50 = (_e943 * 3.8197184f);
param_51 = _e584;
let _e946 = gtBand_f((&param_49), (&param_50), (&param_51), (&param_52));
let _e947 = param_52;
let _e948 = gtRings;
let _e953 = gtRings;
let _e956 = gtRings;
phi_6019_ = mix(_e923, ((_e946 * _e947) * 2f), vec3(_e953));
phi_5993_ = mix(_e925, _e946, vec3(_e948));
phi_5977_ = (_e921 * (1f - _e956));
}
let _e960 = phi_6019_;
let _e962 = phi_5993_;
let _e964 = phi_5977_;
let _e965 = gtNight;
phi_5978_ = _e964;
if (_e965 > 0f) {
let _e967 = gtNight;
let _e971 = h_3[2u];
phi_5978_ = max(_e964, step((1f - (0.02f * _e967)), _e971));
}
let _e975 = phi_5978_;
phi_5991_ = _e962;
if (_e975 > 0.5f) {
phi_5991_ = (_e664 * 0.6f);
}
let _e979 = phi_5991_;
let _e980 = gtFlat;
phi_6010_ = _e975;
phi_5996_ = _e979;
if (_e980 > 0f) {
let _e982 = dot(_e979, vec3<f32>(0.4f, 0.4f, 0.2f));
let _e987 = gtFlat;
let _e990 = gtFlat;
let _e991 = h_3[0u];
let _e993 = h_3[0u];
phi_6010_ = max(_e975, (((_e990 * _e991) * _e993) * (0.1f + (1.1f * _e982))));
phi_5996_ = mix(_e979, ((_e664 * _e664) * (0.04f + (0.75f * _e982))), vec3(_e987));
}
let _e1000 = phi_6010_;
let _e1002 = phi_5996_;
let _e1004 = h_3[2u];
let _e1007 = (_e1002 * (0.85f + (0.25f * _e1004)));
let _e1009 = wa[2u];
let _e1010 = wa[2u];
let _e1011 = (_e1009 * _e1010);
let _e1013 = given.uTone;
let _e1018 = ((_e1011 * mix(0.75f, 1.25f, _e1013)) / (3.2f + (0.5f * _e1011)));
let _e1019 = (_e468 > 0f);
phi_5997_ = _e1018;
if _e1019 {
phi_5997_ = (_e1018 * (1f - _e468));
}
let _e1023 = phi_5997_;
let _e1025 = (*p_6)[0u];
let _e1028 = (*p_6)[1u];
let _e1031 = (_e489 * 0.05f);
let _e1033 = (0.1f * sin(_e1031));
let _e1036 = given.uLow;
let _e1049 = (*p_6);
let _e1054 = given.uHits;
let _e1057 = ((length((_e1049 - vec2<f32>((-0.3f + (0.2f * sin((_e489 * 0.07f)))), (0.05f + (0.15f * cos((_e489 * 0.09f))))))) - 0.06f) - (0.75f * (1f - _e1054)));
let _e1059 = (*p_6)[0u];
let _e1060 = (*p_6)[1u];
let _e1065 = given.uCue;
let _e1068 = (((_e1059 + (0.4f * _e1060)) + 1f) - (2f * (1f - _e1065)));
let _e1073 = (exp(((_e1057 * -9f) * (_e1057 * 9f))) * _e1054);
let _e1079 = (_e1073 + ((exp(((_e1068 * -2.6f) * (_e1068 * 2.6f))) * _e1065) * 1.4f));
let _e1085 = given.uLevel;
let _e1087 = (0.8f + (0.4f * _e1085));
let _e1089 = given.uMic;
let _e1096 = ((((0.34f + (0.75f * _e1023)) * mix(0.2f, 1.15f, smoothstep(-0.75f, 0.55f, ((((_e1025 * 0.7f) + (_e1028 * 0.8f)) + _e1033) + (0.2f * _e1036))))) * (_e1087 + (0.15f * _e1089))) + (_e1079 * (0.6f + (0.7f * _e1023))));
let _e1098 = ((vec3<f32>(1f, 0.97f, 0.82f) * _e1096) + vec3<f32>(0.03f, 0.12f, 0.16f));
phi_5998_ = _e1098;
if _e1019 {
let _e1099 = (*p_6);
let _e1102 = (_e1099 - vec2<f32>((-0.35f + _e1033), 0.2f));
let _e1103 = dot(_e1102, _e1102);
let _e1109 = gtPale;
phi_5998_ = mix(_e1098, ((((vec3<f32>(1f, 0.9f, 0.76f) * ((0.24f + (0.85f * exp((_e1103 * -1.3f)))) + (0.35f * _e1109))) * _e1087) + vec3((_e1079 * 0.6f))) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3(_e468));
}
let _e1121 = phi_5998_;
phi_6002_ = _e1121;
if (_e466 > 0f) {
let _e1123 = (*p_6);
let _e1124 = (_e1123 - vec2<f32>(0f, 0.25f));
let _e1125 = dot(_e1124, _e1124);
phi_6002_ = (_e1121 * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.2f, 0.36f, 0.42f) * (0.3f + (1.6f * exp((_e1125 * -3.2f))))), vec3(_e466)));
}
let _e1136 = phi_6002_;
let _e1138 = h_3[0u];
let _e1144 = given.uOwn[1i];
let _e1148 = gtIn;
let _e1153 = h_3[2u];
let _e1155 = h_3[1u];
let _e1168 = given.uHigh;
let _e1174 = given.uKeys;
let _e1176 = h_3[2u];
let _e1183 = given.uKind[4i];
let _e1186 = h_3[2u];
let _e1188 = h_3[2u];
let _e1190 = h_3[2u];
let _e1195 = given.uEnergy;
let _e1201 = (((((_e1007 * _e1136) * ((0.85f + (0.4f * (_e1138 - 0.5f))) + ((0.14f + (0.6f * max(_e1144, 0f))) * dot(_e1148, vec2<f32>(0.5f, 0.6f))))) + ((_e664 * _e1000) * ((((_e1023 * _e1096) * 0.9f) + (pow((0.5f + (0.5f * sin(((_e1153 * 19f) + (_e489 * (0.35f + (0.4f * _e1155))))))), 20f) * (0.2f + (1.2f * _e1168)))) + ((_e1079 + _e1174) * _e1176)))) + (((((mix(vec3<f32>(1f, 0.85f, 0.6f), _e1183, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e1073) * _e1186) * _e1188) * _e1190) * 1.2f)) + ((_e960 * (0.05f + (0.25f * _e1195))) * (0.4f + _e1023)));
let _e1202 = gtGlass;
phi_6026_ = _e1201;
if (_e1202 > 0f) {
let _e1204 = (*p_6);
let _e1211 = (_e1204 - vec2<f32>((0.35f * sin((_e489 * 0.06f))), (0.2f * cos(_e1031))));
let _e1212 = dot(_e1211, _e1211);
let _e1227 = h_3[0u];
let _e1229 = h_3[0u];
let _e1239 = gtGlass;
phi_6026_ = mix(_e1201, ((((((_e1007 * _e1007) + (_e1007 * 0.25f)) * (0.4f + ((1.3f * _e1227) * _e1229))) * ((((0.2f + (0.7f * exp((_e1212 * -3f)))) + ((0.35f * _e1023) * _e1096)) * _e1087) + (_e1079 * 0.6f))) * 1.5f) + (_e960 * (0.2f + (0.4f * _e1195)))), vec3(_e1239));
}
let _e1243 = phi_6026_;
let _e1249 = ((vec3<f32>(0.055f, 0.05f, 0.034f) * _e1136) + ((((vec3<f32>(1f, 0.68f, 0.25f) * _e1023) * _e1023) * _e1096) * 0.07f));
let _e1250 = gtGlass;
phi_6022_ = _e1249;
if (_e1250 > 0f) {
let _e1252 = gtGlass;
phi_6022_ = (_e1249 * (1f - (0.9f * _e1252)));
}
let _e1257 = phi_6022_;
let _e1258 = gtDyed;
phi_6023_ = _e1257;
if (_e1258 > 0f) {
let _e1260 = gtNight;
let _e1263 = gtPale;
phi_6023_ = (_e1257 * ((1f - (0.7f * _e1260)) + ((2.2f * _e1263) * _e468)));
}
let _e1269 = phi_6023_;
let _e1270 = gtOn;
let _e1272 = mix(_e1269, _e1243, vec3(_e1270));
param_53 = _e510;
let _e1273 = gtGone_f((&param_53));
phi_6029_ = _e1272;
if (_e1273 > 0f) {
param_54 = 2i;
let _e1275 = gtTo_f((&param_54));
let _e1277 = gtDyed;
param_55 = (_e510 * 22f);
let _e1283 = fbm_f((&param_55));
phi_6029_ = mix(_e1272, (((vec3<f32>(0.34f, 0.29f, 0.21f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + _e1275), vec3(_e1277))) * _e1136) * (0.4f + (0.9f * _e1283))), vec3(_e1273));
}
let _e1290 = phi_6029_;
let _e1291 = gtFlat;
let _e1294 = gtDyed;
param_56 = ((_e1290 * mix(vec3<f32>(0.78f, 1f, 1f), vec3<f32>(1f, 0.99f, 0.97f), vec3(max(max(_e468, (0.85f * _e1291)), (0.8f * _e1294))))) * 2.1f);
let _e1301 = screenOf_f((&param_56));
return _e1301;
}
fn gtLamp_f(n_1: ptr<function, vec3<f32>>, vw: ptr<function, vec3<f32>>, P: ptr<function, vec3<f32>>, lamp: ptr<function, vec3<f32>>, body: ptr<function, vec3<f32>>, sheen: ptr<function, vec3<f32>>, metal: ptr<function, f32>) -> vec3<f32> {
var R: vec3<f32>;
let _e429 = (*lamp);
let _e430 = (*P);
let _e431 = (_e429 - _e430);
let _e432 = dot(_e431, _e431);
let _e436 = (_e431 / vec3(sqrt((_e432 + 0.0001f))));
let _e441 = (0.9f / (0.1f + (_e432 * (0.45f + (1.1f * _e432)))));
let _e442 = (*vw);
let _e446 = (*n_1);
let _e448 = clamp(dot(_e446, normalize(((_e436 + _e442) + vec3<f32>(0.0001f, 0.0001f, 0.0001f)))), 0f, 1f);
let _e449 = (_e448 * _e448);
let _e450 = (_e449 * _e449);
let _e451 = (_e450 * _e450);
let _e454 = given.uTone;
let _e458 = (0.75f * (_e451 * _e451));
let _e464 = (*vw);
let _e466 = (*n_1);
let _e467 = reflect(-(_e464), _e466);
R = _e467;
let _e472 = R[1u];
let _e477 = R[2u];
let _e482 = gtDyed;
let _e484 = mix(vec3<f32>(1f, 0.72f, 0.4f), vec3<f32>(0.95f, 0.9f, 0.84f), vec3(_e482));
let _e487 = (*sheen);
let _e489 = (*metal);
let _e492 = (*body);
let _e495 = (*n_1);
let _e499 = (*metal);
let _e503 = (*sheen);
let _e506 = given.uMic;
let _e514 = (*metal);
return ((((((_e484 * _e441) * ((_e450 * (0.04f + _e458)) + (4.6f * pow(_e448, mix(70f, 150f, _e454))))) * _e487) * mix(0.22f, 1.15f, _e489)) + ((((_e492 * _e484) * _e441) * clamp(dot(_e495, _e436), 0f, 1f)) * mix(0.85f, 0.07f, _e499))) + ((_e503 * (((vec3<f32>(0.5f, 0.68f, 1f) * pow(clamp(dot(_e467, vec3<f32>(-0.62f, 0.36f, -0.697f)), 0f, 1f), 22f)) * (0.4f + (0.6f * _e506))) + ((vec3<f32>(1f, 0.45f, 0.16f) * (clamp((0.4f - (0.75f * _e472)), 0f, 1f) * clamp((0.6f - (0.8f * _e477)), 0f, 1f))) * 0.06f))) * mix(0.35f, 1f, _e514)));
}
fn gtApse_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var ta: vec3<f32>;
var rd: vec3<f32>;
var W: vec3<f32>;
var w: vec2<f32>;
var param_57: vec2<f32>;
var param_58: vec2<f32>;
var P_1: vec3<f32>;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var m_1: vec2<f32>;
var h_4: vec3<f32>;
var param_63: i32;
var param_64: i32;
var param_65: i32;
var param_66: i32;
var l: vec2<f32>;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: i32;
var param_71: i32;
var param_72: i32;
var d_1: vec2<f32>;
var pc_4: vec4<f32>;
var param_73: vec2<f32>;
var param_74: vec4<f32>;
var param_75: i32;
var pl: vec4<f32>;
var param_76: vec2<f32>;
var param_77: vec4<f32>;
var param_78: f32;
var param_79: f32;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: vec3<f32>;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: vec3<f32>;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: vec3<f32>;
var param_91: vec3<f32>;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: vec2<f32>;
var param_98: i32;
var param_99: vec3<f32>;
var param_100: vec3<f32>;
var param_101: vec3<f32>;
var param_102: vec3<f32>;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var phi_5342_: f32;
var phi_5344_: f32;
var phi_5345_: f32;
var phi_1339_: bool;
var phi_1354_: bool;
var phi_1355_: bool;
var phi_5866_: f32;
var phi_5865_: f32;
var phi_5346_: f32;
var phi_5362_: f32;
var phi_5360_: vec3<f32>;
var phi_5349_: f32;
var phi_5659_: f32;
var phi_5395_: vec3<f32>;
var phi_5369_: f32;
var phi_5361_: f32;
var phi_5358_: vec3<f32>;
var phi_5347_: f32;
var phi_5367_: f32;
var phi_5371_: f32;
var phi_5363_: f32;
var phi_5364_: f32;
var phi_5366_: vec3<f32>;
var phi_5392_: vec3<f32>;
var phi_5384_: f32;
var phi_5380_: f32;
var phi_5378_: f32;
var phi_5548_: vec3<f32>;
var phi_5439_: vec3<f32>;
var phi_5403_: vec3<f32>;
var phi_5399_: vec3<f32>;
var phi_5434_: vec3<f32>;
var phi_5406_: i32;
var phi_5503_: vec3<f32>;
var phi_5433_: vec3<f32>;
var phi_5407_: vec3<f32>;
var phi_5505_: vec3<f32>;
var phi_5435_: vec3<f32>;
var phi_5502_: vec3<f32>;
var phi_5432_: vec3<f32>;
var phi_5556_: vec3<f32>;
var phi_5454_: f32;
var phi_5437_: vec3<f32>;
var phi_5555_: vec3<f32>;
var phi_5453_: f32;
var phi_5436_: vec3<f32>;
var phi_5549_: vec3<f32>;
var phi_5501_: vec3<f32>;
var phi_5447_: f32;
var phi_5431_: vec3<f32>;
var phi_5547_: vec3<f32>;
var phi_5499_: vec3<f32>;
var phi_5446_: f32;
var phi_5430_: vec3<f32>;
var phi_2040_: bool;
var phi_5404_: vec3<f32>;
var phi_5405_: vec3<f32>;
var phi_5461_: f32;
var phi_5443_: vec3<f32>;
var phi_5510_: vec3<f32>;
var phi_5458_: f32;
var phi_5441_: vec3<f32>;
var phi_5509_: vec3<f32>;
var phi_5457_: f32;
var phi_5440_: vec3<f32>;
var phi_5508_: vec3<f32>;
var phi_5455_: f32;
var phi_5438_: vec3<f32>;
var phi_5546_: vec3<f32>;
var phi_5498_: vec3<f32>;
var phi_5445_: f32;
var phi_5429_: vec3<f32>;
var phi_5427_: vec3<f32>;
var phi_5535_: f32;
var phi_5491_: vec3<f32>;
var phi_5464_: f32;
var phi_5465_: f32;
var phi_2417_: bool;
var phi_5523_: f32;
var phi_5518_: vec3<f32>;
var phi_5515_: vec3<f32>;
var phi_5522_: f32;
var phi_5517_: vec3<f32>;
var phi_5525_: vec3<f32>;
var phi_5520_: vec3<f32>;
var phi_5575_: vec3<f32>;
var phi_5536_: vec3<f32>;
var phi_5526_: f32;
var phi_5581_: vec3<f32>;
var phi_5577_: vec3<f32>;
var phi_5576_: f32;
var phi_5574_: vec3<f32>;
var phi_5697_: vec3<f32>;
var phi_5579_: f32;
var phi_5578_: vec3<f32>;
var phi_5692_: vec3<f32>;
var phi_5583_: vec3<f32>;
var phi_5582_: f32;
var phi_5691_: vec3<f32>;
var phi_5698_: vec3<f32>;
var phi_5736_: vec3<f32>;
var phi_5738_: vec3<f32>;
var phi_5742_: vec3<f32>;
var phi_5841_: vec3<f32>;
var phi_5839_: f32;
var phi_5843_: f32;
var phi_5898_: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
ro = vec3<f32>(-0.5f, -0.4f, -1f);
ta = vec3<f32>(0.3f, 0.36f, 0.6f);
let _e486 = given.uOwn[6i];
let _e487 = (_e486 < 0f);
if _e487 {
let _e491 = given.uOwn[5i];
let _e497 = ta[1u];
ta[1u] = (_e497 + ((0.62f * _e486) * (1f - max(-(_e491), 0f))));
}
let _e501 = given.uOwn[5i];
phi_5342_ = 1.12f;
if (_e501 > 0f) {
let _e503 = ro;
let _e504 = vec3(_e501);
ro = mix(_e503, vec3<f32>(-0.1f, -0.15f, -0.25f), _e504);
let _e506 = ta;
ta = mix(_e506, vec3<f32>(0.06f, 0.5f, 0.7f), _e504);
phi_5342_ = mix(1.12f, 0.86f, _e501);
}
let _e510 = phi_5342_;
phi_5344_ = _e510;
if (_e501 < 0f) {
let _e512 = ro;
let _e513 = -(_e501);
let _e514 = vec3(_e513);
ro = mix(_e512, vec3<f32>(0f, 0.12f, -2.35f), _e514);
let _e516 = ta;
ta = mix(_e516, vec3<f32>(0f, 0.2f, 0.6f), _e514);
phi_5344_ = mix(_e510, 0.98f, _e513);
}
let _e520 = phi_5344_;
let _e522 = (1f - abs(_e501));
let _e523 = (0.12f * _e522);
phi_5345_ = sqrt((1f - (_e523 * _e523)));
if (_e501 == 0f) {
phi_5345_ = 0.993f;
}
let _e529 = phi_5345_;
let _e530 = ta;
let _e531 = ro;
let _e533 = normalize((_e530 - _e531));
let _e535 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e533));
let _e539 = (*p_7)[0u];
let _e542 = (*p_7)[1u];
let _e547 = (*p_7)[1u];
let _e549 = (*p_7)[0u];
rd = normalize((((_e533 * _e520) + (_e535 * ((_e539 * _e529) + (_e542 * _e523)))) + (cross(_e533, _e535) * ((_e547 * _e529) - (_e549 * _e523)))));
phi_5865_ = 0f;
if _e487 {
let _e559 = ro[1u];
ro[1u] = (_e559 + ((_e486 * -0.42f) * _e522));
let _e562 = (-1.22f - _e486);
let _e563 = ro[1u];
let _e566 = rd[1u];
let _e568 = ((_e562 - _e563) / min(_e566, -0.001f));
let _e569 = ro;
let _e570 = rd;
let _e572 = (_e569 + (_e570 * _e568));
W = _e572;
let _e573 = rd[1u];
let _e574 = (_e573 < 0f);
phi_1339_ = _e574;
if _e574 {
let _e575 = ro[1u];
phi_1339_ = (_e575 > _e562);
}
let _e578 = phi_1339_;
phi_1355_ = _e578;
if _e578 {
let _e580 = W[2u];
let _e581 = (_e580 < 0f);
phi_1354_ = _e581;
if !(_e581) {
let _e583 = _e572.xz;
phi_1354_ = (dot(_e583, _e583) < 1f);
}
let _e587 = phi_1354_;
phi_1355_ = _e587;
}
let _e589 = phi_1355_;
phi_5866_ = 0f;
if _e589 {
let _e591 = ro[1u];
ro[1u] = ((2f * _e562) - _e591);
let _e593 = rd[1u];
rd[1u] = -(_e593);
let _e596 = (_e572.xz * vec2<f32>(5f, 16f));
w = _e596;
let _e597 = rd;
let _e599 = w[1u];
param_57 = (_e596 * 0.4f);
let _e601 = noise_f((&param_57));
let _e605 = given.uTime;
param_58 = (_e596 + vec2<f32>(0f, (_e605 * 0.25f)));
let _e613 = noise_f((&param_58));
let _e616 = w[1u];
let _e619 = w[0u];
rd = normalize((_e597 + (vec3<f32>((0.012f * sin(((_e599 + (2f * _e601)) + (_e605 * 0.5f)))), ((0.02f * (_e613 - 0.5f)) + (0.008f * sin((((_e616 * 2.3f) + _e619) + (_e605 * 0.7f))))), 0f) * clamp((_e568 * 0.6f), 0f, 1f))));
phi_5866_ = 1f;
}
let _e633 = phi_5866_;
phi_5865_ = _e633;
}
let _e635 = phi_5865_;
let _e637 = ro[2u];
let _e641 = rd[2u];
let _e643 = (max(-(_e637), 0f) / max(_e641, 0.05f));
let _e644 = ro;
let _e645 = rd;
P_1 = (_e644 + (_e645 * _e643));
let _e649 = P_1[1u];
if (_e649 > 0f) {
let _e651 = P_1;
phi_5346_ = (length(_e651.xy) - 1f);
} else {
let _e656 = P_1[0u];
phi_5346_ = (abs(_e656) - 1f);
}
let _e660 = phi_5346_;
phi_5659_ = abs(_e660);
phi_5395_ = vec3<f32>(1f, 0f, 0f);
phi_5369_ = 0f;
phi_5361_ = 0f;
phi_5358_ = vec3<f32>(0f, 0f, -1f);
phi_5347_ = _e643;
if (_e660 < 0f) {
let _e663 = ro;
let _e664 = rd;
let _e665 = dot(_e663, _e664);
let _e673 = (-(_e665) + sqrt(max(((_e665 * _e665) - (dot(_e663, _e663) - 1f)), 0f)));
let _e675 = (_e663 + (_e664 * _e673));
P_1 = _e675;
let _e677 = P_1[1u];
phi_5362_ = 1f;
phi_5360_ = -(_e675);
phi_5349_ = _e673;
if (_e677 < 0f) {
let _e679 = ro;
let _e680 = _e679.xz;
let _e681 = rd;
let _e682 = _e681.xz;
let _e683 = dot(_e682, _e682);
let _e684 = dot(_e680, _e682);
let _e694 = ((-(_e684) + sqrt(max(((_e684 * _e684) - (_e683 * (dot(_e680, _e680) - 1f))), 0f))) / _e683);
P_1 = (_e679 + (_e681 * _e694));
let _e698 = P_1[0u];
let _e701 = P_1[2u];
phi_5362_ = 2f;
phi_5360_ = vec3<f32>(-(_e698), 0f, -(_e701));
phi_5349_ = _e694;
}
let _e705 = phi_5362_;
let _e707 = phi_5360_;
let _e709 = phi_5349_;
let _e711 = P_1[0u];
let _e713 = P_1[2u];
let _e715 = atan2(_e711, max(_e713, 0.0001f));
let _e716 = P_1[2u];
phi_5659_ = max(_e716, 0f);
phi_5395_ = vec3<f32>(cos(_e715), 0f, -(sin(_e715)));
phi_5369_ = _e715;
phi_5361_ = _e705;
phi_5358_ = _e707;
phi_5347_ = _e709;
}
let _e723 = phi_5659_;
let _e725 = phi_5395_;
let _e727 = phi_5369_;
let _e729 = phi_5361_;
let _e731 = phi_5358_;
let _e733 = phi_5347_;
let _e734 = rd;
let _e738 = given.uRes[1u];
let _e743 = ((_e733 / (_e520 * _e738)) / max(dot(-(_e734), _e731), 0.3f));
let _e744 = (_e729 > 0.5f);
if _e744 {
let _e745 = (_e729 < 1.5f);
if _e745 {
let _e746 = P_1[1u];
phi_5367_ = asin(clamp(_e746, -1f, 1f));
} else {
let _e749 = P_1[1u];
phi_5367_ = _e749;
}
let _e751 = phi_5367_;
let _e763 = (_e751 + ((0.005f * sin(((_e727 * 7f) + (1.5f * sin(((_e727 * 3f) + (_e751 * 4f))))))) * smoothstep(0f, 0.15f, _e751)));
if _e745 {
let _e764 = gtH;
let _e768 = gtH;
phi_5371_ = max(cos(((floor((_e763 / _e764)) + 0.5f) * _e768)), 0.02f);
} else {
phi_5371_ = 1f;
}
let _e773 = phi_5371_;
phi_5392_ = _e725;
phi_5384_ = _e773;
phi_5380_ = _e763;
phi_5378_ = (_e727 * _e773);
} else {
let _e775 = P_1[1u];
if (_e775 > 0f) {
let _e777 = P_1;
phi_5363_ = length(_e777.xy);
} else {
let _e781 = P_1[0u];
phi_5363_ = abs(_e781);
}
let _e784 = phi_5363_;
let _e785 = gtH;
let _e789 = gtH;
let _e790 = ((floor((_e784 / _e785)) + 0.5f) * _e789);
let _e791 = P_1[1u];
if (_e791 > 0f) {
let _e794 = P_1[0u];
let _e795 = P_1[1u];
phi_5364_ = atan2(_e794, (_e795 + 0.00001f));
} else {
let _e799 = P_1[0u];
let _e801 = P_1[1u];
phi_5364_ = (sign(_e799) * (1.5707964f - (_e801 / _e790)));
}
let _e806 = phi_5364_;
let _e808 = P_1[1u];
let _e810 = P_1[0u];
let _e812 = vec3<f32>(_e808, -(_e810), 0f);
let _e813 = P_1[1u];
if (_e813 > 0f) {
phi_5366_ = (_e812 / vec3(max(length(_e812), 0.001f)));
} else {
phi_5366_ = vec3<f32>(0f, 1f, 0f);
}
let _e820 = phi_5366_;
phi_5392_ = _e820;
phi_5384_ = _e790;
phi_5380_ = _e784;
phi_5378_ = (_e806 * _e790);
}
let _e822 = phi_5392_;
let _e824 = phi_5384_;
let _e826 = phi_5380_;
let _e828 = phi_5378_;
param_59 = _e828;
param_60 = _e826;
param_61 = _e743;
param_62 = (_e729 * 41f);
gtCut_f((&param_59), (&param_60), (&param_61), (&param_62));
let _e830 = gtMid;
m_1 = _e830;
let _e831 = gtRnd;
h_4 = _e831;
let _e833 = m_1[0u];
let _e834 = (_e833 / _e824);
let _e835 = cross(_e731, _e822);
let _e837 = h_4[0u];
let _e841 = h_4[1u];
let _e845 = mix(mix(vec3<f32>(1f, 0.66f, 0.2f), vec3<f32>(0.98f, 0.8f, 0.4f), vec3(_e837)), vec3<f32>(0.85f, 0.5f, 0.22f), vec3((smoothstep(0.8f, 1f, _e841) * 0.7f)));
let _e847 = h_4[0u];
let _e849 = mix(vec3<f32>(0.02f, 0.05f, 0.16f), vec3<f32>(0.03f, 0.1f, 0.24f), vec3(_e847));
let _e850 = gtDyed;
phi_5548_ = _e845;
phi_5439_ = (_e845 * 0.5f);
phi_5403_ = vec3<f32>(0.5f, 0.06f, 0.03f);
phi_5399_ = _e849;
if (_e850 > 0f) {
param_63 = 0i;
let _e852 = gtTo_f((&param_63));
let _e853 = h_4[0u];
let _e857 = gtDyed;
param_64 = 3i;
let _e860 = gtTo_f((&param_64));
let _e862 = gtDyed;
param_65 = 1i;
let _e865 = gtTo_f((&param_65));
let _e868 = gtDyed;
let _e871 = mix(_e845, ((_e865 * 1.1f) + vec3<f32>(0.06f, 0.06f, 0.06f)), vec3((0.75f * _e868)));
phi_5548_ = _e871;
phi_5439_ = (_e871 * 0.5f);
phi_5403_ = mix(vec3<f32>(0.5f, 0.06f, 0.03f), (_e860 * 0.5f), vec3(_e862));
phi_5399_ = mix(_e849, (_e852 * (0.12f + (0.1f * _e853))), vec3(_e857));
}
let _e874 = phi_5548_;
let _e876 = phi_5439_;
let _e878 = phi_5403_;
let _e880 = phi_5399_;
let _e881 = (_e729 < 0.5f);
if _e881 {
let _e883 = m_1[1u];
let _e884 = (_e883 - 1f);
if (_e884 < 0.035f) {
let _e890 = (fract(((_e834 * 14f) + (_e884 * 12f))) < 0.5f);
phi_5547_ = _e874;
phi_5499_ = vec3<f32>(0f, 0f, 0f);
phi_5446_ = select(1f, 0f, _e890);
phi_5430_ = select(vec3<f32>(0f, 0f, 0f), _e878, vec3(_e890));
} else {
if (_e884 < 0.25f) {
let _e896 = ((_e883 - 1.142f) * 9.345795f);
let _e897 = (_e834 * 5.2f);
let _e899 = (fract(_e897) - 0.5f);
let _e900 = floor(_e897);
let _e906 = (((_e900 - (floor((_e900 / 2f)) * 2f)) * 2f) - 1f);
let _e911 = h_4[0u];
param_66 = 2i;
let _e914 = gtTo_f((&param_66));
let _e915 = h_4[0u];
let _e919 = gtDyed;
phi_5434_ = _e880;
if (abs((_e896 - (0.42f * sin((_e834 * 16.33628f))))) < 0.1f) {
phi_5434_ = vec3<f32>(0.4f, 0.36f, 0.1f);
}
let _e925 = phi_5434_;
phi_5406_ = 0i;
phi_5503_ = vec3<f32>(0f, 0f, 0f);
phi_5433_ = _e925;
loop {
let _e927 = phi_5406_;
let _e929 = phi_5503_;
let _e931 = phi_5433_;
local_13 = _e929;
local_14 = _e931;
if (_e927 < 2i) {
let _e933 = (_e927 == 0i);
l = vec2<f32>((_e899 - select(-0.24f, 0.2f, _e933)), (_e896 + (_e906 * select(-0.1f, 0.3f, _e933))));
param_67 = (_e906 * select(-0.8f, 0.6f, _e933));
let _e942 = rot_f((&param_67));
let _e943 = l;
l = (_e942 * (_e943 * vec2<f32>(1.15f, 0.6f)));
let _e947 = l[1u];
let _e951 = l[0u];
let _e952 = l[0u];
phi_5505_ = _e929;
phi_5435_ = _e931;
if (((abs(_e947) * 2.2f) + ((_e951 * _e952) * 5.5f)) < 0.34f) {
let _e957 = l[1u];
if (abs(_e957) < 0.035f) {
phi_5407_ = vec3<f32>(0.5f, 0.6f, 0.22f);
} else {
let _e960 = l[1u];
phi_5407_ = (mix(mix(vec3<f32>(0.05f, 0.26f, 0.12f), vec3<f32>(0.22f, 0.42f, 0.1f), vec3(_e911)), (_e914 * (0.3f + (0.5f * _e915))), vec3(_e919)) * select(0.7f, 1.4f, (_e960 > 0f)));
}
let _e965 = phi_5407_;
let _e968 = given.uKind[1i];
let _e970 = given.uPad;
phi_5505_ = (_e968 * _e970);
phi_5435_ = _e965;
}
let _e973 = phi_5505_;
let _e975 = phi_5435_;
local_11 = _e973;
local_12 = _e975;
continue;
} else {
break;
}
continuing {
phi_5406_ = (_e927 + 1i);
let _e1835 = local_11;
phi_5503_ = _e1835;
let _e1838 = local_12;
phi_5433_ = _e1838;
}
}
let _e982 = length(vec2<f32>((_e899 * 1.1f), ((_e896 + (_e906 * 0.62f)) * 0.55f)));
let _e1844 = local_13;
phi_5502_ = _e1844;
let _e1847 = local_14;
phi_5432_ = _e1847;
if (_e982 < 0.14f) {
let _e989 = given.uKind[3i];
let _e991 = given.uPhrase;
phi_5502_ = (_e989 * _e991);
phi_5432_ = select(vec3<f32>(0.6f, 0.13f, 0.04f), vec3<f32>(0.9f, 0.5f, 0.15f), vec3((_e982 < 0.06f)));
}
let _e994 = phi_5502_;
let _e996 = phi_5432_;
phi_5549_ = _e874;
phi_5501_ = _e994;
phi_5447_ = 0f;
phi_5431_ = _e996;
} else {
if (_e884 < 0.268f) {
phi_5555_ = _e874;
phi_5453_ = 0f;
phi_5436_ = vec3<f32>(0.9f, 0.85f, 0.74f);
} else {
if (_e884 < 0.3f) {
phi_5556_ = _e874;
phi_5454_ = 0f;
phi_5437_ = _e878;
} else {
let _e999 = (_e874 * 0.3f);
phi_5556_ = _e999;
phi_5454_ = 1f;
phi_5437_ = _e999;
}
let _e1001 = phi_5556_;
let _e1003 = phi_5454_;
let _e1005 = phi_5437_;
phi_5555_ = _e1001;
phi_5453_ = _e1003;
phi_5436_ = _e1005;
}
let _e1007 = phi_5555_;
let _e1009 = phi_5453_;
let _e1011 = phi_5436_;
phi_5549_ = _e1007;
phi_5501_ = vec3<f32>(0f, 0f, 0f);
phi_5447_ = _e1009;
phi_5431_ = _e1011;
}
let _e1013 = phi_5549_;
let _e1015 = phi_5501_;
let _e1017 = phi_5447_;
let _e1019 = phi_5431_;
phi_5547_ = _e1013;
phi_5499_ = _e1015;
phi_5446_ = _e1017;
phi_5430_ = _e1019;
}
let _e1021 = phi_5547_;
let _e1023 = phi_5499_;
let _e1025 = phi_5446_;
let _e1027 = phi_5430_;
phi_5546_ = _e1021;
phi_5498_ = _e1023;
phi_5445_ = _e1025;
phi_5429_ = _e1027;
} else {
phi_5508_ = vec3<f32>(0f, 0f, 0f);
phi_5455_ = 1f;
phi_5438_ = _e876;
if (_e729 > 1.5f) {
let _e1030 = m_1[1u];
let _e1031 = (_e1030 + 0.13f);
let _e1032 = (_e1031 * 10f);
let _e1033 = m_1[1u];
if (_e1033 > -0.018f) {
phi_5509_ = vec3<f32>(0f, 0f, 0f);
phi_5457_ = 0f;
phi_5440_ = _e878;
} else {
let _e1035 = m_1[1u];
let _e1036 = (_e1035 > -0.24f);
phi_2040_ = _e1036;
if _e1036 {
phi_2040_ = (abs(_e1032) < 1f);
}
let _e1040 = phi_2040_;
if _e1040 {
param_68 = (_e834 * 3.4f);
param_69 = _e1032;
let _e1042 = gtWave_f((&param_68), (&param_69));
let _e1043 = (_e1042 > 0.5f);
if _e1043 {
let _e1046 = h_4[0u];
param_70 = 0i;
let _e1053 = gtTo_f((&param_70));
let _e1054 = h_4[0u];
let _e1058 = gtDyed;
phi_5404_ = mix(mix(vec3<f32>(0.02f, 0.16f, 0.24f), vec3<f32>(0.05f, 0.34f, 0.36f), vec3(clamp((((0.5f + (_e1031 * 5f)) + (0.5f * _e1046)) - 0.25f), 0f, 1f))), (_e1053 * (0.35f + (0.5f * _e1054))), vec3(_e1058));
} else {
let _e1061 = h_4[0u];
phi_5404_ = (vec3<f32>(0.9f, 0.85f, 0.74f) * (0.8f + (0.3f * _e1061)));
}
let _e1066 = phi_5404_;
if _e1043 {
let _e1069 = given.uKind[0i];
let _e1071 = given.uDrone;
phi_5405_ = (_e1069 * _e1071);
} else {
phi_5405_ = vec3<f32>(0f, 0f, 0f);
}
let _e1074 = phi_5405_;
phi_5510_ = _e1074;
phi_5458_ = 0f;
phi_5441_ = _e1066;
} else {
let _e1075 = m_1[1u];
if (_e1075 > -0.25f) {
phi_5461_ = 0f;
phi_5443_ = _e878;
} else {
let _e1078 = h_4[2u];
let _e1079 = step(0.93f, _e1078);
phi_5461_ = _e1079;
phi_5443_ = mix(_e880, (_e874 * 0.3f), vec3(_e1079));
}
let _e1084 = phi_5461_;
let _e1086 = phi_5443_;
phi_5510_ = vec3<f32>(0f, 0f, 0f);
phi_5458_ = _e1084;
phi_5441_ = _e1086;
}
let _e1088 = phi_5510_;
let _e1090 = phi_5458_;
let _e1092 = phi_5441_;
phi_5509_ = _e1088;
phi_5457_ = _e1090;
phi_5440_ = _e1092;
}
let _e1094 = phi_5509_;
let _e1096 = phi_5457_;
let _e1098 = phi_5440_;
phi_5508_ = _e1094;
phi_5455_ = _e1096;
phi_5438_ = _e1098;
}
let _e1100 = phi_5508_;
let _e1102 = phi_5455_;
let _e1104 = phi_5438_;
phi_5546_ = _e874;
phi_5498_ = _e1100;
phi_5445_ = _e1102;
phi_5429_ = _e1104;
}
let _e1106 = phi_5546_;
let _e1108 = phi_5498_;
let _e1110 = phi_5445_;
let _e1112 = phi_5429_;
let _e1113 = (_e729 < 1.5f);
let _e1114 = (_e744 && _e1113);
let _e1115 = gtDyed;
phi_5535_ = _e1110;
phi_5491_ = _e1112;
if (_e1114 && (_e1115 > 0f)) {
let _e1118 = gtPale;
if (_e1118 > 0f) {
let _e1120 = h_4[1u];
param_71 = 1i;
let _e1124 = gtTo_f((&param_71));
phi_5427_ = ((vec3<f32>(0.9f, 0.85f, 0.74f) * (0.8f + (0.3f * _e1120))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1124 * 0.6f)), vec3<f32>(0.5f, 0.5f, 0.5f)));
} else {
param_72 = 0i;
let _e1129 = gtTo_f((&param_72));
let _e1130 = h_4[0u];
phi_5427_ = (_e1129 * (0.1f + (0.16f * _e1130)));
}
let _e1135 = phi_5427_;
let _e1136 = gtNight;
let _e1138 = h_4[2u];
let _e1141 = gtDyed;
let _e1142 = (1f - (_e1136 * step(0.955f, _e1138)));
let _e1146 = gtDyed;
phi_5535_ = (_e1110 * (1f - (_e1146 * _e1142)));
phi_5491_ = mix(_e1112, _e1135, vec3((_e1141 * _e1142)));
}
let _e1151 = phi_5535_;
let _e1153 = phi_5491_;
phi_5581_ = _e1106;
phi_5577_ = _e1108;
phi_5576_ = _e1151;
phi_5574_ = _e1153;
if _e1114 {
let _e1156 = given.uOwn[4i];
let _e1158 = exp2((-0.85f * _e1156));
let _e1160 = m_1[1u];
let _e1165 = (_e1156 == 0f);
if _e1165 {
phi_5464_ = 2f;
} else {
phi_5464_ = max((floor((3.0444446f / _e1158)) - 1f), 0f);
}
let _e1171 = phi_5464_;
let _e1172 = clamp(floor(((_e1160 - 0.02f) / (0.45f * _e1158))), 0f, _e1171);
if _e1165 {
phi_5465_ = (0.245f + (0.45f * _e1172));
} else {
phi_5465_ = (0.02f + ((0.225f + (0.45f * _e1172)) * _e1158));
}
let _e1180 = phi_5465_;
let _e1184 = ((0.47f * _e1158) / max(cos(_e1180), 0.2f));
let _e1190 = (0.5f * (_e1172 - (floor((_e1172 / 2f)) * 2f)));
let _e1193 = floor((((_e834 / _e1184) + _e1190) + 0.5f));
let _e1194 = (_e1193 + _e1172);
let _e1200 = (((_e1194 - (floor((_e1194 / 2f)) * 2f)) * 2f) - 1f);
let _e1203 = ((_e1193 - _e1190) * _e1184);
let _e1206 = m_1[1u];
d_1 = vec2<f32>(((_e834 - _e1203) * _e824), (_e1206 - _e1180));
if (_e1156 != 0f) {
let _e1210 = d_1;
d_1 = (_e1210 / vec2(_e1158));
}
let _e1213 = d_1;
let _e1214 = length(_e1213);
let _e1216 = d_1[0u];
let _e1218 = d_1[1u];
let _e1221 = atan2(_e1216, ((_e1218 * _e1200) + 0.00001f));
param_73 = vec2<f32>(((_e1203 * 0.4f) + 0.5f), (1.06f - (_e1180 * 0.75f)));
let _e1228 = piece_f((&param_73));
pc_4 = _e1228;
let _e1230 = pc_4[3u];
let _e1232 = given.uEnergy;
let _e1236 = clamp((_e1230 * (0.75f + (0.6f * _e1232))), 0f, 1f);
param_74 = _e1228;
let _e1237 = gtDye_f((&param_74));
let _e1238 = h_4[0u];
param_75 = 2i;
let _e1241 = gtTo_f((&param_75));
let _e1242 = h_4[0u];
let _e1246 = gtDyed;
let _e1248 = mix(mix(vec3<f32>(0.01f, 0.1f, 0.08f), vec3<f32>(0.06f, 0.22f, 0.09f), vec3(_e1238)), (_e1241 * (0.2f + (0.3f * _e1242))), vec3(_e1246));
let _e1256 = d_1[1u];
let _e1258 = d_1[0u];
let _e1271 = abs(sin((_e1221 * 3.4999998f)));
let _e1272 = (_e1214 - 0.2f);
let _e1273 = (_e1272 * 16.666668f);
let _e1274 = (_e1273 > 0f);
phi_2417_ = _e1274;
if _e1274 {
phi_2417_ = (_e1271 > (0.35f + ((_e1272 * 10.833334f) * _e1273)));
}
let _e1280 = phi_2417_;
phi_5523_ = 0f;
phi_5518_ = _e1153;
phi_5515_ = _e1108;
if _e1280 {
let _e1283 = m_1[1u];
param_76 = vec2<f32>(((_e834 * 0.4f) + 0.5f), (1.06f - (_e1283 * 0.75f)));
let _e1287 = piece_f((&param_76));
pl = _e1287;
let _e1289 = pl[3u];
let _e1290 = smoothstep(0.2f, 0.7f, _e1289);
param_77 = _e1287;
let _e1291 = gtDye_f((&param_77));
let _e1292 = (_e1271 > 0.9f);
phi_5523_ = 1f;
phi_5518_ = mix((_e1248 * select(1.3f, 2.6f, _e1292)), (_e1291 * select(0.6f, 1.3f, _e1292)), vec3((_e1290 * 0.85f)));
phi_5515_ = (_e1108 + ((_e1291 * _e1290) * 0.15f));
}
let _e1304 = phi_5523_;
let _e1306 = phi_5518_;
let _e1308 = phi_5515_;
phi_5522_ = _e1304;
phi_5517_ = _e1306;
if (min(abs((_e1214 - (0.19f * (1f - (0.36f * fract((_e1200 * (_e1221 * 0.15915494f)))))))), abs((_e1256 - ((_e1200 * 0.19f) * cos((((3.1415927f * _e1258) * select(_e1158, 1f, _e1165)) / (_e1184 * _e824))))))) < 0.0125f) {
phi_5522_ = 1f;
phi_5517_ = (_e1248 * 0.8f);
}
let _e1312 = phi_5522_;
let _e1314 = phi_5517_;
let _e1317 = (0.028f + (0.105f * smoothstep(0f, 0.85f, _e1236)));
let _e1324 = (_e1214 / _e1317);
let _e1327 = (1f - smoothstep(-0.006f, 0.006f, (_e1214 - (_e1317 * (0.74f + (0.26f * abs(cos((_e1221 * 4f)))))))));
phi_5525_ = _e1308;
phi_5520_ = mix(vec3<f32>(0.4f, 0.07f, 0.04f), mix(mix((_e1237 * 0.22f), (_e1237 * 0.8f), vec3(smoothstep(0.3f, 0.5f, _e1324))), mix(vec3<f32>(0.9f, 0.85f, 0.74f), _e1237, vec3<f32>(0.3f, 0.3f, 0.3f)), vec3(smoothstep(0.7f, 0.78f, _e1324))), vec3(smoothstep(0.02f, 0.2f, _e1236)));
if (_e1214 < 0.018f) {
let _e1342 = given.uKeys;
phi_5525_ = (_e1308 + ((vec3<f32>(0.9f, 0.6f, 0.15f) * _e1342) * 5f));
phi_5520_ = vec3<f32>(0.9f, 0.6f, 0.15f);
}
let _e1347 = phi_5525_;
let _e1349 = phi_5520_;
let _e1350 = h_4[1u];
let _e1355 = mix(_e1314, (_e1349 * (0.8f + (0.4f * _e1350))), vec3(_e1327));
let _e1356 = max(_e1312, _e1327);
let _e1357 = gtRings;
phi_5575_ = _e1355;
phi_5536_ = _e1347;
phi_5526_ = _e1356;
if (_e1357 > 0f) {
let _e1359 = gtRings;
let _e1362 = gtRings;
let _e1365 = gtRings;
phi_5575_ = mix(_e1355, _e1153, vec3(_e1359));
phi_5536_ = (_e1347 * (1f - _e1365));
phi_5526_ = (_e1356 * (1f - _e1362));
}
let _e1369 = phi_5575_;
let _e1371 = phi_5536_;
let _e1373 = phi_5526_;
let _e1381 = (-(_e1214) * _e1214);
phi_5581_ = mix(_e1106, ((_e1237 * 1.3f) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(((0.5f * _e1236) * exp((_e1381 * 50f)))));
phi_5577_ = (_e1371 + (_e1237 * (((_e1327 * _e1236) * 0.5f) + (((0.3f * _e1236) * _e1236) * exp((_e1381 * 60f))))));
phi_5576_ = (_e1151 * (1f - _e1373));
phi_5574_ = _e1369;
}
let _e1397 = phi_5581_;
let _e1399 = phi_5577_;
let _e1401 = phi_5576_;
let _e1403 = phi_5574_;
let _e1404 = gtRings;
phi_5697_ = _e1399;
phi_5579_ = _e1401;
phi_5578_ = _e1403;
if (((_e1404 > 0f) && _e744) && _e1113) {
let _e1409 = m_1[1u];
param_78 = (_e1409 * 6.5f);
param_79 = (_e834 * 4.5f);
param_80 = _e831;
let _e1412 = gtBand_f((&param_78), (&param_79), (&param_80), (&param_81));
let _e1413 = param_81;
let _e1414 = gtRings;
let _e1417 = gtRings;
let _e1420 = gtRings;
phi_5697_ = (_e1399 + (((_e1412 * _e1420) * _e1413) * 0.9f));
phi_5579_ = (_e1401 * (1f - _e1417));
phi_5578_ = mix(_e1403, _e1412, vec3(_e1414));
}
let _e1426 = phi_5697_;
let _e1428 = phi_5579_;
let _e1430 = phi_5578_;
let _e1431 = gtFlat;
phi_5692_ = _e1397;
phi_5583_ = _e1430;
phi_5582_ = _e1428;
if (_e1431 > 0f) {
let _e1435 = gtFlat;
let _e1438 = gtFlat;
let _e1441 = gtFlat;
phi_5692_ = (_e1397 * (1f - (0.8f * _e1441)));
phi_5583_ = mix(_e1430, (_e1430 * mix(1f, 1.7f, _e1428)), vec3(_e1435));
phi_5582_ = (_e1428 * (1f - _e1438));
}
let _e1446 = phi_5692_;
let _e1448 = phi_5583_;
let _e1450 = phi_5582_;
let _e1452 = gtFlat;
phi_5691_ = _e1446;
if ((_e1450 < 0.5f) && (_e1452 == 0f)) {
phi_5691_ = mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e1448, vec3<f32>(0.6f, 0.6f, 0.6f));
}
let _e1457 = phi_5691_;
let _e1458 = gtH;
let _e1464 = h_4[0u];
let _e1467 = h_4[1u];
let _e1474 = gtIn[0u];
let _e1477 = gtIn[1u];
let _e1482 = given.uOwn[1i];
let _e1494 = step(0.5f, _e729);
let _e1497 = normalize((((_e731 + (((_e822 * (_e1464 - 0.5f)) + (_e835 * (_e1467 - 0.5f))) * (0.34f * (1f - smoothstep(0.6f, 2f, ((_e743 / _e1458) * 3f)))))) + (((_e822 * _e1474) + (_e835 * _e1477)) * (0.035f + (0.5f * max(_e1482, 0f))))) + (((vec3<f32>(0f, 0f, -1f) * exp(((-(_e723) * _e723) * 900f))) * 0.25f) * _e1494)));
let _e1499 = given.uTime;
let _e1500 = ro;
let _e1502 = sin((_e1499 * 0.05f));
let _e1523 = given.uLow;
let _e1526 = given.uSpace;
let _e1530 = (vec3<f32>((0.42f * sin(((_e1499 * 0.061f) + 2f))), (-0.05f + (0.16f * sin((_e1499 * 0.083f)))), (-0.5f + (0.2f * sin((_e1499 * 0.047f))))) + ((vec3<f32>(0.28f, 0.14f, 0.1f) * _e1523) + (vec3<f32>(0f, 0f, -0.25f) * (_e1526 - 0.5f))));
let _e1531 = P_1;
let _e1533 = normalize(((_e1500 + vec3<f32>((0.25f * _e1502), (0.1f * sin((_e1499 * 0.037f))), 0f)) - _e1531));
param_82 = _e1497;
param_83 = _e1533;
param_84 = _e1531;
param_85 = _e1530;
param_86 = _e1448;
param_87 = _e1457;
param_88 = _e1450;
let _e1534 = gtLamp_f((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
let _e1536 = given.uLevel;
let _e1538 = (0.85f + (0.55f * _e1536));
let _e1541 = h_4[2u];
let _e1544 = h_4[1u];
let _e1555 = given.uHigh;
let _e1559 = h_4[0u];
let _e1564 = P_1;
let _e1565 = (_e1530 - _e1564);
let _e1584 = given.uHits;
let _e1588 = ((length((_e1564 - normalize(vec3<f32>((0.35f * sin((_e1499 * 0.09f))), (0.45f + (0.15f * sin((_e1499 * 0.07f)))), 0.8f)))) - (0.9f * (1f - _e1584))) - 0.1f);
let _e1592 = given.uKind[4i];
let _e1596 = exp(((_e1588 * -7.5f) * (_e1588 * 7.5f)));
let _e1599 = h_4[2u];
let _e1601 = h_4[2u];
let _e1603 = h_4[2u];
let _e1605 = h_4[2u];
let _e1609 = (((_e1534 * _e1538) + (((((_e1457 * pow((0.5f + (0.5f * sin(((_e1541 * 18.849556f) + (_e1499 * (0.35f + (0.4f * _e1544))))))), 26f)) * (0.06f + (1.5f * _e1555))) * step(0.6f, _e1559)) * mix(0.1f, 0.8f, _e1450)) / vec3((0.6f + (2.5f * dot(_e1565, _e1565)))))) + (((mix(_e1457, _e1592, vec3<f32>(0.4f, 0.4f, 0.4f)) * _e1596) * _e1584) * (0.1f + ((((2.6f * _e1599) * _e1601) * _e1603) * _e1605))));
let _e1611 = given.uCue;
phi_5698_ = _e1609;
if (_e1611 > 0.004f) {
param_89 = _e1497;
param_90 = _e1533;
let _e1617 = P_1;
param_91 = _e1617;
param_92 = vec3<f32>((-1f + (2f * (1f - _e1611))), 0.25f, -0.2f);
param_93 = _e1448;
param_94 = _e1457;
param_95 = _e1450;
let _e1618 = gtLamp_f((&param_89), (&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
phi_5698_ = (_e1609 + ((_e1618 * _e1611) * 1.7f));
}
let _e1623 = phi_5698_;
let _e1625 = given.uEnergy;
let _e1630 = h_4[0u];
let _e1634 = (_e1623 + (((_e1426 * (0.12f + (0.5f * _e1625))) * 0.5f) * (0.6f + (0.8f * _e1630))));
phi_5736_ = _e1634;
if (_e486 > 0f) {
let _e1643 = clamp(dot(reflect(-(_e1533), _e1497), vec3<f32>(-0.4f, 0.75f, -0.53f)), 0f, 1f);
let _e1656 = given.uPad;
phi_5736_ = (_e1634 + ((((((_e1448 * mix(1.25f, 0.35f, _e1450)) * clamp((0.42f + (0.6f * dot(_e1497, vec3<f32>(-0.5f, 0.55f, -0.67f)))), 0f, 1f)) + ((_e1457 * _e1450) * (0.14f + (((0.9f * _e1643) * _e1643) * _e1643)))) * _e486) * (0.9f + (0.4f * _e1656))) * vec3<f32>(0.98f, 1f, 1.02f)));
}
let _e1663 = phi_5736_;
let _e1664 = gtGlass;
phi_5738_ = _e1663;
if (_e1664 > 0f) {
let _e1666 = P_1;
let _e1673 = (_e1666 - vec3<f32>((0.45f * _e1502), (0.42f + (0.2f * sin((_e1499 * 0.067f)))), 0.75f));
let _e1674 = (_e1666 - vec3<f32>(-0.75f, 0.1f, 0.4f));
let _e1675 = dot(_e1673, _e1673);
let _e1681 = dot(_e1674, _e1674);
let _e1694 = h_4[0u];
let _e1696 = h_4[0u];
let _e1700 = gtIn;
let _e1701 = gtIn;
let _e1707 = ((mix((_e1448 * 2.4f), ((_e874 * _e874) * 0.8f), vec3(_e1450)) * (0.35f + ((1.1f * _e1694) * _e1696))) * (0.7f + (0.5f * (1f - (dot(_e1700, _e1701) * 0.5f)))));
let _e1713 = gtGlass;
let _e1716 = gtGlass;
phi_5738_ = (mix(_e1663, (((_e1707 * (((0.16f + (0.75f * exp((_e1675 * -3f)))) + (0.4f * exp((_e1681 * -5f)))) + (0.25f * _e1523))) + (_e1426 * 0.7f)) + (_e1663 * 0.12f)), vec3(_e1713)) + ((((_e1707 * _e1716) * _e1596) * _e1584) * 1.5f));
}
let _e1723 = phi_5738_;
let _e1725 = (vec3<f32>(0.02f, 0.012f, 0.008f) + (_e1723 * 0.06f));
let _e1726 = gtPale;
phi_5742_ = _e1725;
if (_e1726 > 0f) {
let _e1728 = gtPale;
phi_5742_ = (_e1725 + (((_e1723 * _e1728) * 0.45f) * _e1494));
}
let _e1734 = phi_5742_;
let _e1735 = gtOn;
let _e1737 = mix(_e1734, _e1723, vec3(_e1735));
let _e1741 = m_1[1u];
param_96 = vec2<f32>((_e834 * max(_e824, 0.35f)), (_e1741 + (_e729 * 7f)));
let _e1745 = gtGone_f((&param_96));
phi_5841_ = _e1737;
if (_e1745 > 0f) {
param_97 = (vec2<f32>(_e828, _e826) * 24f);
let _e1749 = fbm_f((&param_97));
param_98 = 2i;
let _e1754 = gtTo_f((&param_98));
let _e1756 = gtDyed;
param_99 = (_e731 + ((_e822 * (_e1749 - 0.5f)) * 0.7f));
param_100 = _e1533;
let _e1762 = P_1;
param_101 = _e1762;
param_102 = _e1530;
param_103 = ((vec3<f32>(0.42f, 0.36f, 0.28f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + _e1754), vec3(_e1756))) * (0.35f + _e1749));
param_104 = vec3<f32>(0f, 0f, 0f);
param_105 = 0f;
let _e1763 = gtLamp_f((&param_99), (&param_100), (&param_101), (&param_102), (&param_103), (&param_104), (&param_105));
phi_5841_ = mix(_e1737, ((_e1763 * _e1538) + ((vec3<f32>(0.5f, 0.45f, 0.38f) * ((0.3f * max(_e486, 0f)) + 0.03f)) * (0.4f + _e1749))), vec3(_e1745));
}
let _e1775 = phi_5841_;
if _e881 {
phi_5839_ = exp((-(max((_e660 - 0.25f), 0f)) * (2.5f - (1.9f * max(_e486, 0f)))));
} else {
phi_5839_ = 1f;
}
let _e1785 = phi_5839_;
if (_e729 > 1.5f) {
let _e1788 = P_1[1u];
phi_5843_ = smoothstep(-1.1f, -0.1f, _e1788);
} else {
phi_5843_ = 1f;
}
let _e1791 = phi_5843_;
let _e1792 = ((_e1775 * _e1785) * _e1791);
phi_5898_ = _e1792;
if (_e635 > 0f) {
phi_5898_ = ((_e1792 * vec3<f32>(0.5f, 0.58f, 0.6f)) + vec3<f32>(0.003f, 0.006f, 0.008f));
}
let _e1797 = phi_5898_;
param_106 = (_e1797 * 1.3f);
let _e1799 = screenOf_f((&param_106));
return _e1799;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var phi_6030_: vec3<f32>;
let _e426 = given.uOwn[0i];
gtS = exp2((-(_e426) * select(1.5f, 0.8f, (_e426 > 0f))));
let _e432 = gtS;
let _e433 = gtH;
gtH = (_e433 * _e432);
let _e437 = given.uOwn[2i];
gtFlat = max(_e437, 0f);
gtGlass = max(-(_e437), 0f);
let _e443 = given.uOwn[3i];
gtPale = max(_e443, 0f);
gtNight = max(-(_e443), 0f);
gtDyed = abs(_e443);
let _e450 = given.uOwn[7i];
gtWorn = max(_e450, 0f);
gtRings = max(-(_e450), 0f);
let _e455 = given.uVar;
if (_e455 < 0.5f) {
let _e457 = (*p_8);
param_107 = _e457;
let _e458 = gtApse_f((&param_107));
phi_6030_ = _e458;
} else {
let _e459 = (*p_8);
param_108 = _e459;
let _e460 = gtSea_f((&param_108));
phi_6030_ = _e460;
}
let _e462 = phi_6030_;
return _e462;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_109: f32;
var phi_6031_: f32;
let _e425 = given.uStand[0u];
param_109 = _e425;
let _e426 = rot_f((&param_109));
let _e427 = (*p_9);
(*p_9) = (_e426 * _e427);
let _e431 = given.uBend[0u];
if (_e431 > 1.5f) {
let _e433 = (6.2831855f / _e431);
let _e434 = (*p_9);
let _e435 = length(_e434);
if (_e435 > 0.00001f) {
let _e438 = (*p_9)[1u];
let _e440 = (*p_9)[0u];
phi_6031_ = atan2(_e438, _e440);
} else {
phi_6031_ = 0f;
}
let _e443 = phi_6031_;
let _e450 = abs(((_e443 - (floor((_e443 / _e433)) * _e433)) - (3.1415927f / _e431)));
(*p_9) = (vec2<f32>(cos(_e450), sin(_e450)) * _e435);
}
let _e457 = given.uBend[1u];
let _e459 = (*p_9);
let _e460 = (*p_9);
let _e465 = (*p_9);
(*p_9) = (_e465 * max(0.2f, (1f + ((0.55f * _e457) * dot(_e459, _e460)))));
let _e469 = given.uBend[2u];
let _e472 = (*p_9)[1u];
let _e475 = given.uTime;
let _e479 = (*p_9)[1u];
let _e487 = (*p_9)[0u];
let _e492 = (*p_9)[0u];
let _e501 = (*p_9);
(*p_9) = (_e501 + (vec2<f32>((sin(((_e472 * 9f) + (_e475 * 0.53f))) + (0.6f * sin(((_e479 * 21f) - (_e475 * 0.71f))))), (sin(((_e487 * 8f) - (_e475 * 0.47f))) + (0.6f * sin(((_e492 * 19f) + (_e475 * 0.67f)))))) * (0.02f * _e469)));
let _e503 = (*p_9);
let _e506 = given.uStand[3u];
let _e510 = given.uStand;
return ((_e503 / vec2(_e506)) + _e510.yz);
}
fn main_1() {
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec3<f32>;
var param_113: vec2<f32>;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: vec3<f32>;
var param_117: vec2<f32>;
var phi_5328_: vec2<f32>;
var phi_5329_: vec3<f32>;
gtH = 0.0152f;
gtS = 1f;
let _e430 = gl_FragCoord_1[0u];
let _e433 = given.uRes[1u];
let _e435 = gl_FragCoord_1[1u];
let _e437 = gl_FragCoord_1;
let _e442 = vec4<f32>(_e430, (_e433 - _e435), _e437.z, _e437.w).xy;
let _e444 = given.uRes;
let _e448 = ((_e442 - (_e444 * 0.5f)) / vec2(_e433));
let _e450 = given.uSize;
let _e453 = (_e448 / vec2((0.5f + _e450)));
let _e455 = given.uWorld;
let _e456 = (_e455 > 0.5f);
phi_5328_ = _e453;
if _e456 {
param_110 = _e453;
let _e457 = worldStand_f((&param_110));
phi_5328_ = _e457;
}
let _e459 = phi_5328_;
param_111 = _e459;
let _e460 = render_f((&param_111));
let _e461 = max(_e460, vec3<f32>(0f, 0f, 0f));
phi_5329_ = _e461;
if _e456 {
param_112 = _e461;
param_113 = _e448;
let _e462 = worldColour_f((&param_112), (&param_113));
phi_5329_ = _e462;
}
let _e464 = phi_5329_;
param_114 = _e464;
let _e466 = given.uHue;
param_115 = _e466;
let _e467 = hueShift_f((&param_114), (&param_115));
param_116 = _e467;
let _e468 = grade_f((&param_116));
let _e470 = given.uTime;
param_117 = (_e442 + vec2((fract(_e470) * 91.7f)));
let _e475 = hash21_f((&param_117));
let _e480 = clamp((_e468 + vec3(((_e475 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e480.x, _e480.y, _e480.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
