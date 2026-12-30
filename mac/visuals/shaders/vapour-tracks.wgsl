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
var<private> vtH: f32;
var<private> vtHz: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> vtPuff: vec2<f32>;
var<private> vtSoft: f32;
var<private> vtPx: f32;
var<private> vtOld: f32;
var<private> vtRnd: vec2<f32>;
var<private> vtJit: vec2<f32>;
var<private> vtA: vec3<f32>;
var<private> vtDrift: f32;
var<private> vtFade: f32;
var<private> vtWho: i32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e425 = (*p);
(*p) = fract((_e425 * vec2<f32>(105.354f, 406.228f)));
let _e428 = (*p);
let _e429 = (*p);
let _e432 = (*p);
(*p) = (_e432 + vec2(dot(_e428, (_e429 + vec2<f32>(47.04f, 47.04f)))));
let _e436 = (*p)[0u];
let _e438 = (*p)[1u];
return fract((_e436 * _e438));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e425 = (*c);
let _e433 = (*c)[2u];
let _e437 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e425.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e437)) * _e433);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e427 = (*c_1);
let _e432 = (*c_1);
let _e438 = (*c_1)[2u];
let _e440 = (*c_1)[1u];
let _e443 = mix(vec4<f32>(_e427.z, _e427.y, -1f, 0.6666667f), vec4<f32>(_e432.y, _e432.z, 0f, -0.33333334f), vec4(step(_e438, _e440)));
q = _e443;
let _e446 = (*c_1)[0u];
let _e451 = (*c_1)[0u];
let _e456 = q[0u];
let _e457 = (*c_1)[0u];
r = mix(vec4<f32>(_e443.x, _e443.y, _e443.w, _e446), vec4<f32>(_e451, _e443.y, _e443.z, _e443.x), vec4(step(_e456, _e457)));
let _e462 = r[0u];
let _e464 = r[3u];
let _e466 = r[1u];
let _e468 = (_e462 - min(_e464, _e466));
let _e470 = r[2u];
let _e471 = r[3u];
let _e472 = r[1u];
let _e479 = r[0u];
let _e482 = r[0u];
return vec3<f32>(abs((_e470 + ((_e471 - _e472) / ((6f * _e468) + 0.000001f)))), (_e468 / (_e479 + 0.000001f)), _e482);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5382_: bool;
let _e429 = given.uCalm;
let _e430 = (_e429 <= 0f);
phi_5382_ = _e430;
if _e430 {
let _e432 = given.uPull;
phi_5382_ = (_e432 <= 0f);
}
let _e435 = phi_5382_;
if _e435 {
let _e436 = (*c_2);
return _e436;
}
let _e437 = (*c_2);
param = _e437;
let _e438 = gradeToHsv_f((&param));
h = _e438;
let _e440 = given.uArcMid;
let _e442 = given.uArcWide;
let _e444 = h[0u];
let _e452 = h[1u];
let _e455 = h[2u];
param_1 = vec3<f32>(fract((_e440 + (_e442 * sin((6.2831855f * (_e444 - 0.32f)))))), (_e452 * 0.9f), _e455);
let _e457 = gradeToRgb_f((&param_1));
let _e458 = (*c_2);
let _e460 = given.uPull;
(*c_2) = mix(_e458, _e457, vec3(_e460));
let _e463 = (*c_2);
let _e465 = (*c_2);
(*c_2) = mix(_e465, vec3(dot(_e463, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e429));
let _e469 = min(_e429, 0.5f);
let _e470 = (*c_2);
return ((_e470 * (1f - (0.2f * _e469))) + vec3((0.024f * _e469)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e426 = (*turn);
let _e427 = (_e426 * 6.2831855f);
let _e428 = cos(_e427);
let _e429 = (*c_3);
let _e431 = (*c_3);
let _e436 = (*c_3);
return (((_e429 * _e428) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e431) * sin(_e427))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e436)) * (1f - _e428)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e425 = (*c_4);
return dot(_e425, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5758_: f32;
var phi_5759_: vec3<f32>;
var phi_5760_: f32;
let _e429 = (*c_5);
let _e433 = given.uTouch[0u];
(*c_5) = (min(_e429, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e433)));
let _e437 = (*c_5);
let _e440 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e437, vec3((1f + (select(1.1f, 0.7f, (_e440 < 0f)) * _e440)))), vec3<f32>(0f, 0f, 0f));
let _e448 = (*c_5);
param_2 = _e448;
let _e449 = worldLight_f((&param_2));
let _e452 = given.uTouch[3u];
phi_5758_ = _e449;
if (_e452 > 0f) {
let _e454 = (*c_5);
(*c_5) = max((_e454 + vec3((_e452 * (1f - (2f * min(_e449, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e462 = (*c_5);
param_3 = _e462;
let _e463 = worldLight_f((&param_3));
phi_5758_ = _e463;
}
let _e465 = phi_5758_;
let _e467 = given.uToned;
if (_e467 > 0f) {
let _e469 = clamp(_e465, 0f, 1f);
if (_e469 < 0.5f) {
let _e473 = given.uTones[0i];
let _e476 = given.uTones[1i];
phi_5759_ = mix(_e473, _e476, vec3(smoothstep(0f, 0.5f, _e469)));
} else {
let _e482 = given.uTones[1i];
let _e485 = given.uTones[2i];
phi_5759_ = mix(_e482, _e485, vec3(smoothstep(0.5f, 1f, _e469)));
}
let _e490 = phi_5759_;
let _e491 = (*c_5);
(*c_5) = mix(_e491, _e490, vec3(_e467));
}
let _e494 = (*c_5);
param_4 = _e494;
let _e495 = worldLight_f((&param_4));
let _e497 = (*c_5);
let _e500 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e495), _e497, vec3((1f + (select(1.2f, 1f, (_e500 < 0f)) * _e500)))), vec3<f32>(0f, 0f, 0f));
let _e510 = given.uMist[3u];
if (_e510 > 0f) {
let _e513 = (*p_1)[1u];
let _e515 = clamp((0.5f + _e513), 0f, 1f);
let _e517 = given.uMistFrom;
if (_e517 < 0f) {
phi_5760_ = mix(1f, (1f - _e515), -(_e517));
} else {
phi_5760_ = mix(1f, _e515, _e517);
}
let _e524 = phi_5760_;
let _e525 = (*c_5);
let _e527 = given.uMist;
(*c_5) = mix(_e525, _e527.xyz, vec3(clamp((_e510 * mix(1f, (1.4f * _e524), abs(_e517))), 0f, 1f)));
}
let _e536 = (*c_5);
let _e538 = given.uEdge;
let _e539 = (*p_1);
return (_e536 * (1f - (_e538 * smoothstep(0.3f, 1.05f, length((_e539 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e430 = (*p_2);
let _e431 = floor(_e430);
let _e432 = (*p_2);
let _e433 = fract(_e432);
f = ((_e433 * _e433) * (vec2<f32>(3f, 3f) - (_e433 * 2f)));
param_5 = _e431;
let _e438 = hash21_f((&param_5));
param_6 = (_e431 + vec2<f32>(1f, 0f));
let _e440 = hash21_f((&param_6));
let _e442 = f[0u];
param_7 = (_e431 + vec2<f32>(0f, 1f));
let _e445 = hash21_f((&param_7));
param_8 = (_e431 + vec2<f32>(1f, 1f));
let _e447 = hash21_f((&param_8));
let _e448 = f[0u];
let _e451 = f[1u];
return mix(mix(_e438, _e440, _e442), mix(_e445, _e447, _e448), _e451);
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
let _e427 = (*p_3);
param_9 = _e427;
let _e428 = hash21_f((&param_9));
let _e429 = (*p_3);
param_10 = ((_e429 + vec2(_e428)) + vec2<f32>(17.3f, 17.3f));
let _e433 = hash21_f((&param_10));
return vec2<f32>(_e428, _e433);
}
fn vtPlace_f(s: ptr<function, i32>) -> vec3<f32> {
var param_11: vec2<f32>;
let _e427 = given.uTime;
let _e433 = (*s);
let _e436 = (((_e427 - (floor((_e427 / 8192f)) * 8192f)) * 0.0625f) + (f32(_e433) * 0.5f));
let _e439 = (*s);
param_11 = vec2<f32>((floor(_e436) + 0.37f), (5.3f + f32(_e439)));
let _e443 = hash22_f((&param_11));
let _e444 = fract(_e436);
return vec3<f32>(_e443.x, _e443.y, (smoothstep(0.02f, 0.06f, _e444) * (1f - smoothstep(0.54f, 0.58f, _e444))));
}
fn vtCoil_f(q_1: ptr<function, vec2<f32>>, R: ptr<function, f32>, from_: ptr<function, f32>, tight: ptr<function, f32>, turns: ptr<function, f32>) -> vec2<f32> {
var phi_5553_: f32;
let _e429 = (*q_1);
let _e431 = (length(_e429) + 0.00001f);
if (_e431 > 0.00002f) {
let _e434 = (*q_1)[1u];
let _e436 = (*q_1)[0u];
let _e438 = (*from_);
phi_5553_ = (atan2(_e434, _e436) - _e438);
} else {
phi_5553_ = 0f;
}
let _e441 = phi_5553_;
let _e442 = (*R);
let _e445 = (*tight);
let _e456 = (_e441 - (6.2831855f * floor((_e441 * 0.15915494f))));
let _e457 = (*turns);
let _e460 = clamp((_e441 + (6.2831855f * floor(((((log((_e442 / _e431)) / _e445) - _e441) * 0.15915494f) + 0.5f)))), _e456, (_e456 + (6.2831855f * _e457)));
let _e461 = (*R);
let _e462 = (*tight);
let _e468 = (*R);
let _e469 = (*tight);
let _e475 = (*tight);
return vec2<f32>((_e431 - (_e461 * exp((-(_e462) * _e460)))), ((_e468 * (1f - exp((-(_e469) * _e460)))) / _e475));
}
fn vtLay_f(ink: ptr<function, f32>, x: ptr<function, f32>, k: ptr<function, i32>) {
let _e427 = (*x);
let _e428 = (*ink);
if (_e427 > _e428) {
let _e430 = (*x);
(*ink) = _e430;
let _e431 = (*k);
vtWho = _e431;
}
return;
}
fn vtRow_f(s_1: ptr<function, f32>, d: ptr<function, f32>, gap: ptr<function, f32>, rad: ptr<function, f32>, seed: ptr<function, f32>) -> f32 {
var h_1: vec2<f32>;
var param_12: vec2<f32>;
var phi_5648_: f32;
let _e431 = (*s_1);
let _e432 = (*gap);
let _e433 = (_e431 / _e432);
let _e434 = floor(_e433);
let _e440 = (*seed);
param_12 = vec2<f32>(((_e434 - (floor((_e434 / 1024f)) * 1024f)) + 0.5f), _e440);
let _e442 = hash22_f((&param_12));
h_1 = _e442;
let _e443 = (*rad);
let _e445 = h_1[0u];
let _e448 = (_e443 * (0.55f + (0.75f * _e445)));
let _e452 = h_1[1u];
let _e455 = (*gap);
let _e457 = (*d);
let _e458 = h_1[0u];
let _e460 = (*rad);
let _e467 = vtPx;
let _e468 = vtSoft;
let _e474 = h_1[1u];
let _e476 = (clamp((((_e448 - length(vec2<f32>(((((_e433 - _e434) - 0.3f) - (0.4f * _e452)) * _e455), (_e457 + (((_e458 - 0.5f) * _e460) * 0.8f))))) / (_e467 + (_e468 * _e448))) + 0.5f), 0f, 1f) * smoothstep(0.12f, 0.2f, _e474));
let _e479 = given.uOwn[6i];
let _e481 = max(-(_e479), 0f);
phi_5648_ = _e476;
if (_e481 > 0f) {
let _e483 = (*d);
let _e485 = (*d);
let _e487 = (*rad);
let _e488 = (*rad);
phi_5648_ = (_e476 * (1f - (_e481 * (1f - (0.3f * exp(((-(_e483) * _e485) / (_e487 * _e488))))))));
}
let _e498 = phi_5648_;
let _e499 = vtSoft;
let _e504 = (*d);
let _e506 = (*d);
let _e508 = (*rad);
let _e509 = (*rad);
let _e511 = vtSoft;
let _e518 = vtPx;
let _e519 = vtPx;
let _e525 = (*rad);
let _e526 = vtPx;
return max(_e498, ((((0.4f + (0.2f * _e499)) + (0.6f * _e481)) * exp(((-(_e504) * _e506) / (((_e508 * _e509) * (1f + ((7f * _e511) * (1f - (0.75f * _e481))))) + (_e518 * _e519))))) * min(1f, (_e525 / _e526))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_295_: bool;
var phi_302_: bool;
var phi_309_: bool;
let _e426 = (*uv)[0u];
let _e427 = (_e426 < 0f);
phi_295_ = _e427;
if !(_e427) {
let _e429 = (*uv)[0u];
phi_295_ = (_e429 > 1f);
}
let _e432 = phi_295_;
phi_302_ = _e432;
if !(_e432) {
let _e435 = (*uv)[1u];
phi_302_ = (_e435 < 0f);
}
let _e438 = phi_302_;
phi_309_ = _e438;
if !(_e438) {
let _e441 = (*uv)[1u];
phi_309_ = (_e441 > 1f);
}
let _e444 = phi_309_;
if _e444 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e445 = (*uv);
let _e446 = textureSample(uMapT, uMapS, _e445);
return _e446;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e425 = (*a);
let _e426 = cos(_e425);
let _e427 = (*a);
let _e428 = sin(_e427);
return mat2x2<f32>(vec2<f32>(_e426, -(_e428)), vec2<f32>(_e428, _e426));
}
fn vtPlate_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_2: vec2<f32>;
var S: vec2<f32>;
var hq: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var m: vec4<f32>;
var param_15: vec2<f32>;
var u: vec2<f32>;
var param_16: f32;
var h_2: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: i32;
var k_1: vec2<f32>;
var param_26: vec2<f32>;
var w: vec2<f32>;
var param_27: vec2<f32>;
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
var param_38: f32;
var param_39: i32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: i32;
var o: vec2<f32>;
var param_48: f32;
var w_1: vec2<f32>;
var param_49: vec2<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: i32;
var h_3: vec2<f32>;
var param_62: vec2<f32>;
var c_6: vec2<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: f32;
var param_68: f32;
var param_69: f32;
var param_70: i32;
var j: vec2<f32>;
var param_71: vec2<f32>;
var o_1: vec2<f32>;
var param_72: f32;
var param_73: f32;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: i32;
var h_4: vec3<f32>;
var param_81: i32;
var a_1: vec2<f32>;
var param_82: f32;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: i32;
var h_5: vec2<f32>;
var param_91: vec2<f32>;
var param_92: f32;
var param_93: f32;
var param_94: i32;
var x_1: vec2<f32>;
var param_95: f32;
var param_96: f32;
var param_97: i32;
var param_98: vec2<f32>;
var param_99: vec2<f32>;
var param_100: vec2<f32>;
var param_101: vec2<f32>;
var e: vec2<f32>;
var phi_5649_: f32;
var phi_5670_: f32;
var phi_5651_: f32;
var phi_5650_: i32;
var phi_3718_: bool;
var phi_5724_: f32;
var phi_5723_: f32;
var local: f32;
var phi_5658_: f32;
var phi_5657_: f32;
var phi_5652_: i32;
var phi_5695_: f32;
var phi_5713_: f32;
var phi_5696_: i32;
var phi_5699_: f32;
var phi_5702_: vec2<f32>;
var phi_5705_: f32;
var phi_5706_: f32;
var phi_5715_: i32;
var phi_5755_: f32;
var phi_5656_: f32;
var phi_5653_: i32;
var phi_5687_: f32;
var phi_4162_: bool;
var phi_4172_: bool;
var phi_5725_: f32;
var phi_5659_: f32;
var phi_5655_: f32;
var phi_5654_: i32;
var phi_5685_: f32;
var phi_5681_: i32;
var phi_4300_: bool;
var phi_5749_: f32;
var local_1: f32;
var local_2: f32;
var phi_5660_: vec3<f32>;
var phi_5672_: vec3<f32>;
var phi_5675_: vec3<f32>;
var local_3: f32;
var phi_5678_: vec3<f32>;
var phi_5676_: f32;
var phi_5680_: f32;
var phi_5679_: vec3<f32>;
var local_4: f32;
var local_5: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
var local_10: f32;
var local_11: f32;
let _e535 = given.uOwn[0i];
let _e538 = given.uOwn[1i];
let _e541 = given.uOwn[2i];
let _e544 = given.uOwn[3i];
let _e547 = given.uOwn[4i];
let _e550 = given.uOwn[5i];
let _e553 = given.uRes[0u];
let _e557 = given.uRes[1u];
let _e560 = max(_e544, 0f);
if (_e541 < 0f) {
phi_5649_ = (-0.5f * _e541);
} else {
phi_5649_ = (-0.75f * _e541);
}
let _e565 = phi_5649_;
let _e566 = exp(_e565);
let _e568 = given.uTime;
let _e571 = vec2<f32>(min(0.13f, (((0.5f * _e553) / _e557) * 0.3f)), -0.1f);
let _e572 = (*p_4);
q_2 = ((_e572 * _e566) + (((_e571 + vec2<f32>(0.1f, 0.05f)) * max(_e541, 0f)) * 0.8f));
vtPx = (_e566 / _e557);
let _e579 = max(_e550, 0f);
let _e583 = given.uOwn[6i];
let _e585 = max(-(_e583), 0f);
vtSoft = ((0.7f * _e579) + (0.15f * _e585));
vtWho = 0i;
let _e590 = given.uOwn[7i];
let _e591 = max(_e590, 0f);
let _e592 = (_e591 > 0f);
phi_5670_ = -1f;
if _e592 {
let _e593 = (1f - _e591);
let _e597 = mix(vec2<f32>(4.4f, 2.8f), vec2<f32>(0.62f, 0.43f), vec2((1f - (_e593 * _e593))));
S = _e597;
let _e598 = q_2;
let _e601 = (vec2<f32>(0f, 0.5f) * _e591);
let _e603 = floor((((_e598 / _e597) + vec2<f32>(0.5f, 0.5f)) + _e601));
param_13 = (_e603 + vec2<f32>(9.5f, 9.5f));
let _e605 = hash22_f((&param_13));
hq = _e605;
let _e608 = q_2;
let _e609 = (_e608 - ((_e603 - _e601) * _e597));
q_2 = _e609;
let _e611 = q_2[0u];
let _e614 = S[0u];
let _e618 = q_2[1u];
let _e621 = S[1u];
let _e625 = S[1u];
let _e627 = max(1f, (0.95f / _e625));
q_2 = (_e609 * _e627);
let _e629 = vtPx;
vtPx = (_e629 * _e627);
let _e632 = hq[0u];
if (_e632 > 0.5f) {
let _e634 = q_2[0u];
q_2[0u] = -(_e634);
}
let _e637 = hq[1u];
param_14 = ((0.5f * (_e637 - 0.5f)) * _e591);
let _e641 = rot_f((&param_14));
let _e642 = q_2;
let _e644 = hq[1u];
let _e646 = hq[0u];
let _e648 = hq[0u];
q_2 = ((_e641 * _e642) + ((vec2<f32>((_e644 - 0.5f), ((_e646 * 2f) - select(0.5f, 1.5f, (_e648 > 0.5f)))) * 0.5f) * _e591));
phi_5670_ = max((abs(_e611) - (0.475f * _e614)), (abs(_e618) - (0.462f * _e621)));
}
let _e657 = phi_5670_;
let _e659 = q_2[0u];
let _e663 = q_2[1u];
param_15 = vec2<f32>(((_e659 * 0.58823526f) + 0.5f), (0.5f - _e663));
let _e666 = piece_f((&param_15));
let _e667 = q_2[0u];
let _e671 = q_2[1u];
let _e676 = (_e666 * ((1f - smoothstep(0.7f, 0.85f, abs(_e667))) * (1f - smoothstep(0.4f, 0.5f, abs(_e671)))));
m = _e676;
let _e678 = m[3u];
let _e680 = given.uEnergy;
let _e684 = clamp((_e678 * (0.8f + (0.8f * _e680))), 0f, 1f);
let _e686 = max(-(_e544), 0f);
let _e688 = max(-(_e547), 0f);
let _e690 = min(_e550, 0f);
let _e696 = given.uPad;
let _e702 = (((0.0021f * exp(((0.4f * _e550) + (0.3f * _e690)))) * (1f + (0.35f * _e696))) * (1f + (0.55f * _e585)));
param_16 = (0.17f - (0.75f * _e688));
let _e705 = rot_f((&param_16));
let _e706 = q_2;
let _e708 = (_e705 * (_e706 - _e571));
u = _e708;
let _e710 = u[1u];
let _e713 = u[1u];
let _e718 = max(_e547, 0f);
let _e719 = mix((1f + (0.1f * _e710)), (0.06f + (1.1f * abs((_e713 + 0.62f)))), _e718);
let _e721 = u[0u];
let _e722 = (1f - _e688);
let _e726 = u[1u];
let _e728 = u[1u];
let _e731 = ((_e721 - ((((0.09f * _e722) * (1f + _e535)) * _e726) * _e728)) / _e719);
phi_5651_ = 0f;
phi_5650_ = -2i;
loop {
let _e735 = phi_5651_;
let _e737 = phi_5650_;
local = _e735;
local_4 = _e735;
if (_e737 <= 2i) {
let _e740 = (floor((_e731 * 22.222221f)) + f32(_e737));
param_17 = vec2<f32>((_e740 + 31.5f), 7.7f);
let _e743 = hash22_f((&param_17));
h_2 = _e743;
let _e745 = ((_e740 * 0.045f) + 0.1f);
let _e757 = h_2[0u];
let _e763 = h_2[1u];
let _e767 = smoothstep(0f, 0.15f, ((((((exp(((_e745 * -3.3333333f) * (_e745 * 3.3333333f))) * (1.1f + (0.7f * _e544))) + 0.1f) + (0.9f * _e560)) - _e757) - (0.4f * _e686)) + ((0.5f * _e688) * step(0.3f, _e763))));
if (_e767 < 0.01f) {
phi_5723_ = _e735;
continue;
}
let _e769 = h_2[1u];
let _e772 = u[1u];
let _e776 = (_e767 * ((0.45f + (0.55f * _e769)) * mix(1f, smoothstep(-0.66f, -0.6f, _e772), _e718)));
let _e778 = h_2[1u];
let _e785 = h_2[0u];
let _e788 = u[1u];
let _e793 = (((_e731 - (((_e740 + 0.5f) + (0.7f * (_e778 - 0.5f))) * 0.045f)) * _e719) - (((0.07f * (_e785 - 0.4f)) * _e788) * (1f - abs(_e547))));
let _e794 = h_2[1u];
let _e795 = (9f * _e794);
let _e796 = (12f + _e795);
let _e798 = h_2[0u];
let _e802 = (fract(((_e568 / _e796) + (_e798 * 7f))) * _e796);
let _e808 = u[1u];
let _e816 = (_e740 + 64.5f);
let _e824 = given.uBands[i32((_e816 - (floor((_e816 / 16f)) * 16f)))];
let _e834 = u[1u];
let _e836 = h_2[0u];
let _e839 = h_2[1u];
param_18 = (_e834 + 2f);
param_19 = _e793;
param_20 = (0.0056f + (0.005f * _e836));
param_21 = (_e702 * (0.65f + (0.7f * _e839)));
param_22 = _e740;
let _e843 = vtRow_f((&param_18), (&param_19), (&param_20), (&param_21), (&param_22));
let _e849 = i32((_e816 - (floor((_e816 / 5f)) * 5f)));
param_23 = _e735;
param_24 = ((_e776 * (((0.34f + (0.25f * _e560)) + ((0.25f + (1.1f * _e824)) * ((exp((_e802 * -0.22f)) * smoothstep(0f, 0.15f, (((_e802 * 4.5f) - 0.62f) - _e808))) * (1f - smoothstep((_e795 + 10f), _e796, _e802))))) + (0.65f * _e684))) * _e843);
param_25 = _e849;
vtLay_f((&param_23), (&param_24), (&param_25));
let _e850 = param_23;
let _e851 = u[1u];
let _e853 = h_2[0u];
let _e856 = floor(((_e851 * 5.263158f) + (_e853 * 5f)));
param_26 = vec2<f32>((_e740 + 11.3f), (_e856 + 40.7f));
let _e860 = hash22_f((&param_26));
k_1 = _e860;
let _e862 = k_1[1u];
let _e864 = k_1[1u];
let _e868 = ((0.01f + ((0.018f * _e862) * _e864)) * min(_e719, 1f));
let _e870 = k_1[0u];
let _e875 = u[1u];
let _e877 = h_2[0u];
let _e883 = vec2<f32>(((_e793 * select(-1f, 1f, (_e870 < 0.13f))) - _e868), -((_e875 - (((_e856 + 0.5f) - (_e877 * 5f)) * 0.19f))));
let _e884 = k_1[0u];
let _e885 = (_e884 < 0.26f);
phi_3718_ = _e885;
if _e885 {
phi_3718_ = (dot(_e883, _e883) < ((_e868 * _e868) * 1.6f));
}
let _e891 = phi_3718_;
phi_5724_ = _e850;
if _e891 {
param_27 = _e883;
param_28 = _e868;
param_29 = 3.1415927f;
param_30 = 0.17f;
param_31 = 3f;
let _e892 = vtCoil_f((&param_27), (&param_28), (&param_29), (&param_30), (&param_31));
w = _e892;
let _e897 = w[1u];
param_32 = (_e897 + 1f);
let _e902 = w[0u];
param_33 = _e902;
param_34 = 0.0056f;
param_35 = (_e702 * 0.75f);
param_36 = (_e740 + 3f);
let _e903 = vtRow_f((&param_32), (&param_33), (&param_34), (&param_35), (&param_36));
param_37 = _e850;
param_38 = ((_e776 * (0.5f + (0.5f * _e684))) * _e903);
param_39 = _e849;
vtLay_f((&param_37), (&param_38), (&param_39));
let _e905 = param_37;
phi_5724_ = _e905;
}
let _e907 = phi_5724_;
phi_5723_ = _e907;
continue;
} else {
break;
}
continuing {
let _e909 = phi_5723_;
phi_5651_ = _e909;
phi_5650_ = (_e737 + 1i);
}
}
let _e912 = fract((_e568 * 0.04347826f));
let _e914 = u[1u];
let _e1599 = local_4;
phi_5658_ = _e1599;
if (_e914 < 0f) {
let _e917 = given.uPhrase;
let _e920 = u[1u];
let _e922 = u[0u];
let _e923 = u[1u];
let _e925 = u[1u];
param_40 = (_e920 + 2f);
param_41 = (_e922 - ((0.02f * _e923) * _e925));
param_42 = 0.0056f;
param_43 = (_e702 * 1.2f);
param_44 = 77f;
let _e929 = vtRow_f((&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
let _e932 = local;
param_45 = _e932;
param_46 = ((0.6f + (0.4f * _e917)) * _e929);
param_47 = 3i;
vtLay_f((&param_45), (&param_46), (&param_47));
let _e933 = param_45;
phi_5658_ = _e933;
}
let _e935 = phi_5658_;
phi_5657_ = _e935;
phi_5652_ = 0i;
loop {
let _e937 = phi_5657_;
let _e939 = phi_5652_;
local_6 = _e937;
if (_e939 < 2i) {
let _e941 = (_e939 == 0i);
if _e941 {
let _e943 = given.uCue;
phi_5695_ = (1f - (0.75f * _e943));
} else {
let _e947 = given.uCue;
phi_5695_ = _e947;
}
let _e949 = phi_5695_;
phi_5713_ = _e937;
phi_5696_ = 0i;
loop {
let _e951 = phi_5713_;
let _e953 = phi_5696_;
local_5 = _e951;
if ((_e953 < 3i) && (_e949 > 0.01f)) {
let _e957 = (_e953 == 0i);
if _e957 {
phi_5699_ = 0.25f;
} else {
phi_5699_ = select(0.2f, 0.1f, (_e953 == 1i));
}
let _e961 = phi_5699_;
let _e964 = (_e961 * exp((-0.8f * _e535)));
let _e965 = (_e953 == 1i);
if (_e953 < 2i) {
phi_5702_ = _e708;
} else {
param_48 = -0.5f;
let _e969 = rot_f((&param_48));
let _e970 = q_2;
phi_5702_ = (_e969 * (_e970 - vec2<f32>(-0.62f, 0.1f)));
}
let _e974 = phi_5702_;
o = _e974;
let _e976 = o[0u];
let _e980 = o[1u];
let _e982 = vec2<f32>(((_e976 * select(-1f, 1f, (_e965 != _e941))) - _e964), -(_e980));
if (dot(_e982, _e982) > ((_e964 * _e964) * 1.5f)) {
phi_5755_ = _e951;
continue;
}
if _e957 {
phi_5705_ = 0.115f;
} else {
phi_5705_ = select(0.15f, 0.085f, _e965);
}
let _e989 = phi_5705_;
let _e990 = (_e953 == 2i);
param_49 = _e982;
param_50 = _e964;
param_51 = 3.0215926f;
param_52 = _e989;
param_53 = select(5f, 2.6f, _e990);
let _e992 = vtCoil_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53));
w_1 = _e992;
let _e995 = w_1[1u];
if _e990 {
phi_5706_ = (0.4f * (1f - _e686));
} else {
let _e1008 = given.uPhrase;
phi_5706_ = (0.62f + ((0.6f * _e1008) * (0.5f + ((smoothstep(0f, 0.1f, ((_e912 * 27.6f) - _e995)) * exp((_e912 * -2.76f))) * (1f - smoothstep(20f, 23f, (_e912 * 23f)))))));
}
let _e1014 = phi_5706_;
let _e1016 = w_1[1u];
param_54 = (_e1016 + 1f);
let _e1023 = w_1[0u];
param_55 = _e1023;
param_56 = 0.0056f;
param_57 = (_e702 * select(1.25f, 0.8f, _e990));
param_58 = (5f + f32(_e953));
let _e1024 = vtRow_f((&param_54), (&param_55), (&param_56), (&param_57), (&param_58));
if _e957 {
phi_5715_ = 3i;
} else {
phi_5715_ = select(1i, 0i, _e965);
}
let _e1028 = phi_5715_;
param_59 = _e951;
param_60 = ((_e949 * _e1014) * _e1024);
param_61 = _e1028;
vtLay_f((&param_59), (&param_60), (&param_61));
let _e1029 = param_59;
phi_5755_ = _e1029;
continue;
} else {
break;
}
continuing {
let _e1031 = phi_5755_;
phi_5713_ = _e1031;
phi_5696_ = (_e953 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1602 = local_5;
phi_5657_ = _e1602;
phi_5652_ = (_e939 + 1i);
}
}
let _e1615 = local_6;
phi_5656_ = _e1615;
phi_5653_ = 0i;
loop {
let _e1035 = phi_5656_;
let _e1037 = phi_5653_;
local_9 = _e1035;
if (_e1037 < 4i) {
let _e1039 = f32(_e1037);
param_62 = vec2<f32>((_e1039 + 2.5f), 8.1f);
let _e1042 = hash22_f((&param_62));
h_3 = _e1042;
let _e1044 = h_3[0u];
let _e1047 = (_e1037 < 2i);
if _e1047 {
let _e1049 = h_3[1u];
phi_5687_ = (-1.4f - _e1049);
} else {
let _e1052 = h_3[1u];
phi_5687_ = (1.2f + _e1052);
}
let _e1055 = phi_5687_;
let _e1056 = vec2<f32>(((_e1044 * 2f) - 1f), _e1055);
c_6 = _e1056;
let _e1058 = h_3[1u];
let _e1062 = ((1.25f + (0.9f * _e1058)) + (0.2f * _e1039));
let _e1063 = q_2;
let _e1066 = q_2[0u];
let _e1068 = c_6[0u];
let _e1070 = q_2[1u];
let _e1072 = c_6[1u];
let _e1079 = given.uMid;
let _e1081 = h_3[0u];
param_63 = ((atan2((_e1066 - _e1068), ((_e1070 - _e1072) * select(-1f, 1f, _e1047))) * _e1062) + 8f);
param_64 = (length((_e1063 - _e1056)) - _e1062);
param_65 = 0.011f;
param_66 = (_e702 * 0.75f);
param_67 = (_e1039 + 20f);
let _e1093 = vtRow_f((&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
param_68 = _e1035;
param_69 = (((((0.25f + ((0.5f * _e1079) * _e1081)) + (0.5f * _e684)) * (1f - _e686)) * _e722) * _e1093);
param_70 = 1i;
vtLay_f((&param_68), (&param_69), (&param_70));
let _e1095 = param_68;
let _e1099 = ((_e568 / (4f + _e1039)) + (0.3f * _e1039));
let _e1100 = fract(_e1099);
let _e1102 = floor(_e1099);
param_71 = vec2<f32>((_e1039 + 0.5f), (_e1102 - (floor((_e1102 / 911f)) * 911f)));
let _e1108 = hash22_f((&param_71));
j = _e1108;
let _e1110 = j[0u];
param_72 = (_e1110 * 6f);
let _e1112 = rot_f((&param_72));
let _e1113 = q_2;
o_1 = (_e1112 * (_e1113 - ((_e1108 - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1.5f, 0.8f))));
let _e1119 = given.uTexture;
let _e1128 = o_1[1u];
let _e1130 = (abs(_e1128) < 0.06f);
phi_4162_ = _e1130;
if _e1130 {
let _e1132 = o_1[0u];
phi_4162_ = (_e1132 > 0f);
}
let _e1135 = phi_4162_;
phi_4172_ = _e1135;
if _e1135 {
let _e1137 = o_1[0u];
phi_4172_ = (_e1137 < (0.2f * min(1f, (_e1100 * 20f))));
}
let _e1143 = phi_4172_;
phi_5725_ = _e1095;
if _e1143 {
let _e1144 = o_1[1u];
let _e1146 = o_1[0u];
let _e1152 = o_1[0u];
let _e1159 = o_1[0u];
param_73 = _e1159;
param_74 = ((_e1144 + (0.012f * sin(((_e1146 * 40f) + _e1039)))) + (0.006f * sin((_e1152 * 90f))));
param_75 = 0.006f;
param_76 = (_e702 * 0.8f);
param_77 = (_e1039 + 50f);
let _e1160 = vtRow_f((&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
param_78 = _e1095;
param_79 = ((((0.15f + (1.8f * _e1119)) + (0.6f * _e560)) * (1f - smoothstep(0.3f, 1f, _e1100))) * _e1160);
param_80 = 2i;
vtLay_f((&param_78), (&param_79), (&param_80));
let _e1162 = param_78;
phi_5725_ = _e1162;
}
let _e1164 = phi_5725_;
local_7 = _e1164;
continue;
} else {
break;
}
continuing {
let _e1617 = local_7;
phi_5656_ = _e1617;
phi_5653_ = (_e1037 + 1i);
}
}
phi_5659_ = 0f;
let _e1628 = local_9;
phi_5655_ = _e1628;
phi_5654_ = 0i;
loop {
let _e1167 = phi_5659_;
let _e1169 = phi_5655_;
let _e1171 = phi_5654_;
local_1 = _e1169;
local_2 = _e1167;
local_3 = _e1167;
if (_e1171 < 2i) {
param_81 = _e1171;
let _e1173 = vtPlace_f((&param_81));
h_4 = _e1173;
let _e1175 = given.uHits;
let _e1177 = h_4[2u];
let _e1178 = (_e1175 * _e1177);
let _e1179 = q_2;
let _e1183 = (_e1179 - ((_e1173.xy - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(1.1f, 0.6f)));
let _e1184 = dot(_e1183, _e1183);
local_8 = max(_e1167, (_e1178 * exp((_e1184 * -45f))));
phi_5685_ = _e1169;
phi_5681_ = 0i;
loop {
let _e1191 = phi_5685_;
let _e1193 = phi_5681_;
local_10 = _e1191;
if ((_e1193 < 4i) && (_e1178 > 0.01f)) {
let _e1198 = h_4[0u];
let _e1200 = f32(_e1193);
param_82 = (((_e1198 * 6f) + (_e1200 * 1.7f)) + (0.4f * f32((_e1193 * _e1193))));
let _e1207 = rot_f((&param_82));
a_1 = (_e1207 * _e1183);
let _e1210 = a_1[0u];
let _e1211 = (_e1210 > 0f);
phi_4300_ = _e1211;
if _e1211 {
let _e1212 = a_1[0u];
phi_4300_ = (_e1212 < ((0.12f + (0.07f * _e1200)) * (1.4f - (0.8f * _e1175))));
}
let _e1220 = phi_4300_;
phi_5749_ = _e1191;
if _e1220 {
let _e1223 = a_1[1u];
let _e1224 = a_1[0u];
let _e1226 = a_1[0u];
let _e1233 = a_1[0u];
param_83 = _e1233;
param_84 = (_e1223 + ((0.3f * _e1224) * _e1226));
param_85 = 0.0072f;
param_86 = (_e702 * (1.6f - (0.2f * _e1200)));
param_87 = (_e1200 + 60f);
let _e1234 = vtRow_f((&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
param_88 = _e1191;
param_89 = ((_e1178 * 1.4f) * _e1234);
param_90 = 4i;
vtLay_f((&param_88), (&param_89), (&param_90));
let _e1236 = param_88;
phi_5749_ = _e1236;
}
let _e1238 = phi_5749_;
local_11 = _e1238;
continue;
} else {
break;
}
continuing {
let _e1634 = local_11;
phi_5685_ = _e1634;
phi_5681_ = (_e1193 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1625 = local_8;
phi_5659_ = _e1625;
let _e1630 = local_10;
phi_5655_ = _e1630;
phi_5654_ = (_e1171 + 1i);
}
}
let _e1241 = q_2;
let _e1242 = (_e1241 * 23f);
param_91 = (floor(_e1242) + vec2<f32>(0.5f, 0.5f));
let _e1245 = hash22_f((&param_91));
h_5 = _e1245;
let _e1247 = h_5[1u];
let _e1253 = given.uKeys;
let _e1255 = h_5[0u];
let _e1259 = h_5[0u];
let _e1261 = h_5[0u];
let _e1271 = vtPx;
let _e1277 = local_1;
param_92 = _e1277;
param_93 = ((((0.35f * step(0.86f, _e1247)) * (1f - _e585)) + (_e1253 * step(0.75f, _e1255))) * clamp(((((0.0012f + ((0.003f * _e1259) * _e1261)) - (length(((fract(_e1242) - vec2<f32>(0.25f, 0.25f)) - (_e1245 * 0.5f))) * 0.04347826f)) / _e1271) + 0.5f), 0f, 1f));
param_94 = 4i;
vtLay_f((&param_92), (&param_93), (&param_94));
let _e1278 = param_92;
let _e1279 = q_2;
x_1 = abs((abs((_e1279 - vec2<f32>(0.03f, 0f))) - vec2<f32>(0.48f, 0.3f)));
let _e1285 = x_1[0u];
let _e1287 = x_1[1u];
let _e1290 = vtPx;
let _e1295 = x_1[0u];
let _e1296 = x_1[1u];
param_95 = _e1278;
param_96 = ((0.6f * clamp((((0.0009f - min(_e1285, _e1287)) / _e1290) + 0.5f), 0f, 1f)) * (1f - smoothstep(0.016f, 0.018f, max(_e1295, _e1296))));
param_97 = 0i;
vtLay_f((&param_95), (&param_96), (&param_97));
let _e1301 = param_95;
let _e1302 = q_2;
param_98 = (((_e1302 * 2.3f) + vec2<f32>(4f, 4f)) + vec2((0.2f * sin((_e568 * 0.05f)))));
let _e1310 = noise_f((&param_98));
let _e1311 = q_2;
param_99 = (_e1311 * 9f);
let _e1313 = noise_f((&param_99));
let _e1314 = q_2;
param_100 = (_e1314 * 240f);
let _e1316 = noise_f((&param_100));
let _e1317 = q_2;
let _e1318 = (_e1317 - vec2<f32>(0.3f, 0.16f));
let _e1319 = dot(_e1318, _e1318);
let _e1326 = given.uDrone;
let _e1332 = (_e1313 - 0.5f);
let _e1339 = given.uMic;
let _e1343 = length((_e1317 - vec2<f32>(-0.22f, 0.05f)));
let _e1344 = (_e1343 - 0.6f);
let _e1346 = (_e1343 - 0.588f);
let _e1348 = (_e1343 - 0.36f);
let _e1366 = ((((((0.97f - ((0.42f * _e1319) / (1f + (0.4f * _e1319)))) + ((0.1f + (0.16f * _e1326)) * (_e1310 - 0.5f))) + (0.05f * _e1332)) + (0.045f * (_e1316 - 0.5f))) + (0.04f * _e1339)) + ((0.5f + _e1326) * (((-0.07f * exp(((_e1344 * -249.99998f) * (_e1344 * 249.99998f)))) + (0.06f * exp(((_e1346 * -124.99999f) * (_e1346 * 124.99999f))))) - (0.03f * exp(((_e1348 * -333.33334f) * (_e1348 * 333.33334f)))))));
let _e1368 = m[3u];
let _e1371 = (_e676.xyz / vec3(max(_e1368, 0.02f)));
let _e1386 = given.uKind[4i];
let _e1390 = local_2;
let _e1392 = vec3((0.6f * _e1390));
let _e1394 = (((vec3<f32>(0.8f, 0.79f, 0.75f) * _e1366) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e1371 * 0.4f)), vec3((0.3f * _e684)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e1386 * 0.35f)), _e1392));
let _e1397 = smoothstep(0.1f, 0.9f, max(-(_e538), 0f));
let _e1400 = vec3(max(_e538, 0f));
let _e1401 = mix(_e1394, (_e1394 * vec3<f32>(0.36f, 0.66f, 0.95f)), _e1400);
let _e1412 = vec3(_e1397);
let _e1418 = mix(mix(mix(vec3<f32>(0.05f, 0.055f, 0.07f), (_e1371 * 0.35f), vec3((0.6f * smoothstep(0f, 0.25f, _e684)))), vec3<f32>(0.01f, 0.03f, 0.12f), _e1400), (vec3<f32>(0.93f, 0.92f, 0.88f) * mix(vec3<f32>(1f, 1f, 1f), _e1371, vec3((0.4f * _e684)))), _e1412);
let _e1419 = max(_e583, 0f);
phi_5660_ = _e1418;
if (_e1419 > 0f) {
let _e1421 = vtWho;
let _e1424 = given.uKind[_e1421];
phi_5660_ = mix(_e1418, mix(((_e1424 * _e1424) * 0.75f), (vec3<f32>(0.15f, 0.15f, 0.15f) + (_e1424 * 1f)), _e1412), vec3((_e1419 * 0.95f)));
}
let _e1434 = phi_5660_;
let _e1436 = given.uTone;
let _e1446 = mix(mix(_e1401, (((vec3<f32>(0.16f, 0.16f, 0.16f) - ((_e1401 * 0.11f) / vec3(max(_e1366, 0.1f)))) + (_e1371 * (0.1f * _e684))) * _e1366), _e1412), _e1434, vec3(clamp((_e1301 * (((1f + (0.25f * _e1436)) - (0.6f * _e690)) - (0.15f * _e579))), 0f, 1f)));
phi_5672_ = _e1446;
if (_e585 > 0f) {
let _e1448 = dpdx(_e1301);
let _e1449 = dpdy(_e1301);
let _e1460 = (dot(clamp(vec2<f32>(_e1448, -(_e1449)), vec2((-110f / _e557)), vec2((110f / _e557))), vec2<f32>(0.62f, -0.78f)) * (1.6f + (_e557 * 0.0038461538f)));
let _e1467 = q_2;
param_101 = (_e1467 * 34f);
let _e1469 = noise_f((&param_101));
let _e1483 = (((mix(mix(vec3<f32>(0.87f, 0.81f, 0.73f), vec3<f32>(0.6f, 0.7f, 0.78f), _e1400), vec3<f32>(0.4f, 0.3f, 0.26f), _e1412) * (((0.62f + (0.4f * _e1366)) + (0.14f * _e1332)) + (0.06f * (_e1469 - 0.5f)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.6f, 0.6f, 0.6f) + (_e1371 * 0.5f)), vec3((0.45f * _e684)))) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.4f, 0.4f, 0.4f) + (_e1386 * 0.5f)), _e1392));
let _e1485 = vtWho;
let _e1488 = given.uKind[_e1485];
phi_5672_ = mix(_e1446, (mix(_e1483, ((_e1483 * 0.5f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.5f, 0.5f, 0.5f) + (_e1488 * 1.2f)), vec3((0.35f + (0.6f * _e1419))))), vec3((0.5f * clamp(_e1301, 0f, 1f)))) * (1f + ((0.8f * _e1460) / (1f + (0.6f * abs(_e1460)))))), vec3(_e585));
}
let _e1510 = phi_5672_;
phi_5675_ = _e1510;
if (_e657 > -1f) {
phi_5675_ = mix(_e1510, vec3<f32>(0.02f, 0.02f, 0.022f), vec3(smoothstep(-0.004f, -0.001f, _e657)));
}
let _e1516 = phi_5675_;
phi_5678_ = _e1516;
if (_e1397 > 0f) {
let _e1520 = local_3;
phi_5678_ = (_e1516 + (((_e1386 * _e1397) * _e1520) * 0.55f));
}
let _e1525 = phi_5678_;
let _e1526 = q_2;
e = (abs(_e1526) - vec2<f32>(1.36f, 0.7f));
if _e592 {
phi_5676_ = -1f;
} else {
let _e1530 = e[0u];
let _e1532 = e[1u];
phi_5676_ = max(_e1530, _e1532);
}
let _e1535 = phi_5676_;
let _e1537 = max(-(_e590), 0f);
phi_5680_ = _e1535;
phi_5679_ = _e1525;
if (_e1537 > 0f) {
let _e1539 = (*p_4);
let _e1542 = (length(_e1539) - mix(1.4f, 0.44f, _e1537));
let _e1543 = (*p_4);
let _e1545 = (*p_4);
let _e1548 = (dot(_e1543, vec2<f32>(-0.6f, 0.8f)) / max(length(_e1545), 0.001f));
let _e1549 = (_e1542 + 0.006f);
let _e1551 = (_e1542 + 0.03f);
phi_5680_ = max((_e1535 * _e566), _e1542);
phi_5679_ = ((_e1525 * (1f - ((0.4f * _e1537) * smoothstep(-0.2f, 0f, _e1542)))) + vec3((_e1537 * ((exp(((_e1549 * -200f) * (_e1549 * 200f))) * (0.25f + (0.3f * _e1548))) + (exp(((_e1551 * -333.33334f) * (_e1551 * 333.33334f))) * (0.08f - (0.1f * _e1548)))))));
}
let _e1577 = phi_5680_;
let _e1579 = phi_5679_;
let _e1580 = max(_e1577, 0f);
return mix(_e1579, (vec3<f32>(0.03f, 0.028f, 0.026f) * (1f + exp((_e1580 * -12f)))), vec3(smoothstep(-0.001f, 0.003f, _e1577)));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e425 = (*light);
(*light) = max(_e425, vec3<f32>(0f, 0f, 0f));
let _e427 = (*light);
let _e428 = (*light);
let _e432 = (*light);
(*light) = ((_e427 * (vec3<f32>(1f, 1f, 1f) + (_e428 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e432));
let _e435 = (*light);
return pow(_e435, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn vtZig_f(x_2: ptr<function, f32>) -> f32 {
let _e425 = (*x_2);
(*x_2) = (abs((fract(_e425) - 0.5f)) * 2f);
let _e430 = (*x_2);
let _e431 = (*x_2);
let _e433 = (*x_2);
return ((_e430 * _e431) * (3f - (2f * _e433)));
}
fn vtGaps_f(run: ptr<function, f32>, old: ptr<function, f32>, puff: ptr<function, f32>) -> f32 {
var param_102: f32;
let _e430 = given.uOwn[5i];
let _e431 = max(_e430, 0f);
let _e433 = (*old);
let _e437 = (*old);
let _e442 = (*run);
param_102 = _e442;
let _e443 = vtZig_f((&param_102));
let _e445 = (*puff);
return smoothstep((((0.7f * _e433) - 0.3f) - (0.3f * _e431)), (((0.7f * _e437) + 0.45f) + (_e431 * 0.15f)), ((0.2f * _e443) + (0.8f * _e445)));
}
fn vtTrail_f(p_5: ptr<function, vec2<f32>>, A: ptr<function, vec3<f32>>, B: ptr<function, vec3<f32>>, wide: ptr<function, f32>, grown: ptr<function, f32>, old_1: ptr<function, f32>, seed_1: ptr<function, f32>, bend: ptr<function, f32>) -> f32 {
var along: vec2<f32>;
var param_103: f32;
var param_104: f32;
var param_105: f32;
let _e437 = (*A)[2u];
let _e438 = (1f / _e437);
let _e440 = (*B)[2u];
let _e441 = (1f / _e440);
let _e443 = (*A)[0u];
let _e445 = (*A)[1u];
let _e446 = vtH;
let _e451 = vtHz;
let _e453 = (((vec2<f32>(_e443, (_e445 - _e446)) * 1.35f) * _e438) + vec2<f32>(0f, _e451));
let _e455 = (*B)[0u];
let _e457 = (*B)[1u];
let _e458 = vtH;
let _e463 = vtHz;
let _e466 = ((((vec2<f32>(_e455, (_e457 - _e458)) * 1.35f) * _e441) + vec2<f32>(0f, _e463)) - _e453);
let _e469 = inverseSqrt((dot(_e466, _e466) + 0.00000001f));
let _e470 = (_e466 * _e469);
along = _e470;
let _e471 = (*p_5);
let _e472 = (_e471 - _e453);
let _e473 = dot(_e472, _e470);
let _e475 = clamp((_e473 * _e469), 0f, 1f);
let _e476 = mix(_e438, _e441, _e475);
let _e477 = (1.35f * _e476);
let _e479 = along[1u];
let _e482 = along[0u];
let _e485 = along[0u];
let _e489 = ((_e475 * _e441) / _e476);
let _e494 = (*seed_1);
let _e496 = (*bend);
let _e502 = (dot(_e472, vec2<f32>(-(_e479), _e482)) - ((((_e477 * _e496) * 4f) * _e489) * (1f - _e489)));
let _e504 = (_e473 - (_e475 / _e469));
let _e505 = (*wide);
let _e507 = (*old_1);
let _e510 = ((_e477 * _e505) * (0.35f + (1.3f * _e507)));
let _e512 = vtPuff[0u];
let _e514 = vtPuff[1u];
let _e516 = mix(_e512, _e514, smoothstep(0.003f, 0.012f, _e510));
let _e520 = (*old_1);
let _e529 = ((_e510 * (0.6f + (0.8f * _e516))) * (1f + ((1.6f * _e520) * clamp((0.5f - (((0.6f * _e502) * select(1f, -1f, (_e485 < 0f))) / _e510)), 0f, 1f))));
let _e530 = vtSoft;
let _e534 = vtPx;
let _e536 = ((_e530 * abs((_e476 - 0.6f))) + (0.6f * _e534));
let _e539 = ((_e529 * _e529) + (_e536 * _e536));
let _e544 = (_e539 / ((_e539 + (_e502 * _e502)) + (_e504 * _e504)));
let _e546 = ((1.4f * _e544) * _e544);
param_103 = ((_e489 * (3f + ((5f * _e475) / _e469))) + _e494);
let _e554 = (*old_1);
param_104 = _e554;
param_105 = _e516;
let _e555 = vtGaps_f((&param_103), (&param_104), (&param_105));
let _e557 = (*grown);
let _e559 = (*grown);
return ((((((_e544 * (_e546 + 0.05f)) * _e529) * inverseSqrt(_e539)) * _e555) * (1f - smoothstep((_e557 - 0.12f), _e559, _e489))) * smoothstep(0f, 0.14f, (_e489 + 0.02f)));
}
fn vtAt_f(w_2: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e426 = (*w_2)[0u];
let _e429 = (*w_2)[1u];
let _e430 = vtH;
let _e435 = (*w_2)[2u];
let _e438 = vtHz;
return ((vec2<f32>((1.35f * _e426), (1.35f * (_e429 - _e430))) / vec2(_e435)) + vec2<f32>(0f, _e438));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e425 = (*n);
return fract((sin((_e425 * 127.1f)) * 43758.547f));
}
fn vtFly_f(p_6: ptr<function, vec2<f32>>, dir: ptr<function, vec2<f32>>, len: ptr<function, f32>, wide_1: ptr<function, f32>, span: ptr<function, f32>, bend_1: ptr<function, f32>) -> f32 {
var A_1: vec3<f32>;
var B_1: vec3<f32>;
var param_106: vec2<f32>;
var param_107: vec3<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
let _e442 = given.uOwn[4i];
let _e446 = given.uOwn[5i];
let _e447 = (*dir);
let _e449 = (*dir)[0u];
let _e450 = (*dir)[0u];
let _e453 = (*dir)[1u];
let _e454 = (*dir)[1u];
let _e457 = (*dir)[0u];
let _e459 = (*dir)[1u];
let _e462 = vec2(max(_e442, 0f));
(*dir) = mix(_e447, vec2<f32>(((_e449 * _e450) - (_e453 * _e454)), ((2f * _e457) * _e459)), _e462);
let _e464 = (*dir);
let _e466 = vtJit[1u];
(*dir) = mix(_e464, vec2<f32>(1f, (0.13f + (0.16f * (_e466 - 0.5f)))), vec2(max(-(_e442), 0f)));
let _e475 = (*dir);
let _e476 = (*dir);
let _e480 = (*dir);
(*dir) = (_e480 * inverseSqrt((dot(_e475, _e476) + 0.000001f)));
let _e482 = vtA;
let _e484 = vtDrift;
let _e487 = (*dir);
let _e490 = mix(_e482.xz, (vec2<f32>((-0.22f + _e484), 1.5f) + (_e487 * 0.05f)), _e462);
let _e492 = vtA[1u];
let _e496 = vec3<f32>(_e490.x, _e490.y, _e492).xzy;
A_1 = _e496;
let _e497 = (*dir)[0u];
let _e498 = (*len);
let _e501 = vtJit[0u];
let _e504 = (*dir)[1u];
let _e505 = (*len);
B_1 = (_e496 + vec3<f32>((_e497 * _e498), (0.05f * (_e501 - 0.5f)), (_e504 * _e505)));
let _e511 = given.uOwn[7i];
let _e513 = max(-(_e511), 0f);
if (_e513 > 0f) {
let _e516 = A_1[1u];
A_1[1u] = mix(_e516, 0.02f, _e513);
let _e518 = B_1;
let _e519 = A_1;
let _e520 = (*dir)[0u];
let _e521 = (*len);
let _e524 = (*len);
let _e525 = vtJit[1u];
let _e529 = (*dir)[1u];
let _e531 = (*len);
B_1 = mix(_e518, (_e519 + vec3<f32>(((_e520 * _e521) * 0.28f), (_e524 * (0.3f + (0.35f * _e525))), ((0.1f * _e529) * _e531))), vec3(_e513));
}
let _e538 = B_1[2u];
B_1[2u] = max(_e538, 0.5f);
let _e540 = vtFade;
let _e541 = vtOld;
let _e542 = (*span);
let _e546 = vtOld;
let _e551 = vtRnd[0u];
let _e553 = (*bend_1);
let _e554 = (*len);
let _e556 = vtJit[1u];
let _e559 = (*p_6);
param_106 = _e559;
let _e560 = A_1;
param_107 = _e560;
let _e561 = B_1;
param_108 = _e561;
let _e562 = (*wide_1);
param_109 = _e562;
param_110 = (((_e541 * _e542) * 5.5f) + 0.02f);
param_111 = clamp((_e546 + (0.3f * _e446)), 0f, 1f);
param_112 = (_e551 * 40f);
param_113 = ((_e553 * _e554) * (_e556 - 0.5f));
let _e563 = vtTrail_f((&param_106), (&param_107), (&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
return (_e540 * _e563);
}
fn vtBegin_f(k_2: ptr<function, f32>, span_1: ptr<function, f32>) {
var param_114: vec2<f32>;
let _e427 = (*k_2);
let _e432 = given.uTime;
let _e433 = (*span_1);
let _e436 = ((_e432 / _e433) + (fract(((_e427 * 0.618f) + 0.31f)) * 13f));
let _e437 = floor(_e436);
vtOld = fract(_e436);
let _e443 = (*k_2);
param_114 = vec2<f32>(((_e443 * 1.7f) + 0.3f), ((_e437 - (floor((_e437 / 911f)) * 911f)) + 0.7f));
let _e448 = hash22_f((&param_114));
vtRnd = _e448;
let _e449 = vtRnd;
vtJit = fract((_e449.yx * vec2<f32>(37.3f, 91.7f)));
let _e455 = given.uOwn[2i];
let _e460 = vtRnd[1u];
let _e462 = vtRnd[1u];
let _e464 = ((0.95f - (0.4f * max(_e455, 0f))) + ((2.3f * _e460) * _e462));
let _e466 = vtRnd[0u];
let _e470 = vtDrift;
let _e473 = vtJit[0u];
let _e476 = vtOld;
let _e478 = vtOld;
vtA = vec3<f32>(((((_e466 - 0.5f) * 1.5f) * _e464) + _e470), ((0.03f + (0.09f * _e473)) - ((0.075f * _e476) * _e478)), _e464);
let _e484 = given.uOwn[3i];
let _e487 = (*k_2);
let _e495 = vtOld;
let _e499 = vtOld;
let _e502 = vtOld;
let _e505 = vtOld;
vtFade = ((smoothstep(0f, 0.1f, ((1.04f + min(_e484, 0f)) - fract((_e487 * 0.618f)))) * (1f - smoothstep((0.35f + (0.4f * max(_e484, 0f))), 0.97f, _e495))) * (0.45f + (((0.75f * (1f - _e499)) * (1f - _e502)) * (1f - _e505))));
return;
}
fn vtCloud_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_115: f32;
var g: vec2<f32>;
var param_116: vec2<f32>;
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec2<f32>;
var sh: vec2<f32>;
var param_120: vec2<f32>;
var param_121: vec2<f32>;
var param_122: vec2<f32>;
var param_123: vec2<f32>;
var dir_1: vec2<f32>;
var param_124: f32;
var param_125: f32;
var param_126: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var here: vec4<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: vec2<f32>;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: f32;
var param_152: f32;
var param_153: f32;
var param_154: f32;
var q_3: vec2<f32>;
var c_7: vec2<f32>;
var param_155: f32;
var param_156: vec2<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var h_6: vec3<f32>;
var param_164: i32;
var param_165: vec3<f32>;
var param_166: vec2<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var id: vec2<f32>;
var h_7: vec2<f32>;
var param_174: vec2<f32>;
var param_175: vec3<f32>;
var phi_5554_: f32;
var phi_5559_: f32;
var phi_5557_: vec3<f32>;
var phi_5555_: i32;
var phi_5621_: f32;
var local_12: vec3<f32>;
var local_13: f32;
var phi_5589_: vec3<f32>;
var phi_5581_: f32;
var phi_5570_: vec3<f32>;
var phi_5575_: vec3<f32>;
var phi_5560_: i32;
var phi_5574_: vec3<f32>;
var phi_5561_: i32;
var phi_5573_: vec3<f32>;
var phi_5562_: i32;
var phi_5572_: vec3<f32>;
var phi_5563_: i32;
var phi_5598_: vec2<f32>;
var phi_5613_: vec3<f32>;
var phi_5600_: i32;
var phi_2373_: bool;
var phi_5602_: f32;
var phi_5604_: vec2<f32>;
var phi_5571_: vec3<f32>;
var phi_5564_: i32;
var phi_5597_: vec3<f32>;
var phi_5592_: i32;
var phi_5594_: f32;
var local_14: vec3<f32>;
var phi_5582_: vec3<f32>;
var phi_5591_: vec3<f32>;
var phi_5590_: vec3<f32>;
var local_15: f32;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
var local_21: vec3<f32>;
var local_22: vec3<f32>;
var local_23: vec3<f32>;
var local_24: vec3<f32>;
var local_25: vec3<f32>;
var local_26: vec3<f32>;
var local_27: vec3<f32>;
let _e497 = given.uOwn[0i];
let _e500 = given.uOwn[1i];
let _e503 = given.uOwn[2i];
let _e506 = given.uOwn[3i];
let _e509 = given.uOwn[5i];
let _e511 = max(-(_e503), 0f);
let _e512 = max(_e503, 0f);
let _e513 = max(_e506, 0f);
let _e515 = given.uTime;
let _e522 = (3600f - abs(((_e515 - (floor((_e515 / 7200f)) * 7200f)) - 3600f)));
let _e525 = given.uOwn[7i];
let _e528 = min((3f * max(_e525, 0f)), 1f);
let _e529 = (_e528 > 0f);
if _e529 {
param_115 = (3.1415927f * _e528);
let _e531 = rot_f((&param_115));
let _e532 = (*p_7);
(*p_7) = (_e531 * _e532);
}
vtH = ((0.46f + _e511) - (0.24f * _e512));
vtHz = ((0.24f + (0.8f * _e511)) - (0.14f * _e512));
let _e542 = given.uSpace;
let _e545 = max(_e509, 0f);
vtSoft = ((0.006f + (0.004f * _e542)) * (1f + _e545));
let _e550 = given.uRes[0u];
let _e554 = given.uRes[1u];
let _e555 = ((0.5f * _e550) / _e554);
let _e557 = (*p_7)[0u];
let _e561 = (max((_e555 - _e557), 0f) / max(_e555, 0.4f));
let _e565 = (1.5f * exp((_e561 * -1.9f)));
let _e566 = (0.2f + _e565);
let _e567 = (*p_7)[0u];
let _e568 = (_e567 * 0.7407407f);
let _e569 = vtHz;
let _e571 = (*p_7)[1u];
let _e573 = ((_e569 - _e571) * 0.7407407f);
let _e581 = min((3.6f / max((1f + (_e567 * 0.08888888f)), 0.3f)), (2.2f / max((0.35f - _e568), 0.05f)));
let _e582 = vtH;
if (_e573 > (_e582 / _e581)) {
let _e585 = vtH;
phi_5554_ = (_e585 / _e573);
} else {
phi_5554_ = _e581;
}
let _e588 = phi_5554_;
g = vec2<f32>((_e568 * _e588), _e588);
let _e592 = g[0u];
let _e594 = (_e522 * 0.05f);
let _e597 = g[1u];
param_116 = vec2<f32>(((_e592 * 1.5f) - _e594), ((_e597 * 1.5f) + (_e522 * 0.03f)));
let _e602 = noise_f((&param_116));
let _e603 = (*p_7)[0u];
let _e609 = (*p_7)[1u];
param_117 = vec2<f32>((((_e603 * 7f) + (_e522 * 0.07f)) + (_e602 * 2f)), ((_e609 * 20f) - _e594));
let _e613 = noise_f((&param_117));
let _e614 = (*p_7)[0u];
let _e616 = (*p_7)[1u];
let _e619 = (*p_7)[1u];
let _e621 = (*p_7)[0u];
param_118 = (vec2<f32>(((_e614 * 52f) + (_e616 * 31f)), (((_e619 * 52f) - (_e621 * 31f)) - (_e522 * 0.14f))) + vec2((_e602 * 4f)));
let _e630 = noise_f((&param_118));
vtPuff[0u] = _e630;
let _e632 = (*p_7)[0u];
let _e634 = (*p_7)[1u];
let _e637 = (*p_7)[1u];
let _e639 = (*p_7)[0u];
let _e645 = vtPuff[0u];
param_119 = (vec2<f32>(((_e632 * 19f) - (_e634 * 9f)), (((_e637 * 19f) + (_e639 * 9f)) + (_e522 * 0.06f))) + vec2((_e645 * 0.5f)));
let _e649 = noise_f((&param_119));
let _e651 = vtPuff[0u];
vtPuff[1u] = (((0.62f * _e649) + (0.26f * _e651)) + 0.06f);
let _e657 = given.uDrone;
let _e661 = given.uMic;
let _e668 = ((((0.036f + (0.035f * _e657)) + (0.02f * _e661)) + (0.02f * _e545)) * (0.55f + (0.9f * _e602)));
let _e671 = select(_e573, 0.004f, (abs(_e573) < 0.004f));
let _e672 = vtH;
let _e679 = vtH;
let _e700 = given.uLevel;
let _e703 = (((pow(max(((_e668 * (exp((-(max((_e672 - (_e671 * _e588)), 0f)) / _e668)) - exp((-(_e679) / _e668)))) / _e671), 0f), 1.6f) * 1.05f) * ((0.1f + ((1.15f * _e602) * _e602)) + (((1.1f * _e613) * _e613) * _e602))) * ((1f + (0.4f * _e657)) + (0.3f * _e700)));
let _e712 = max(-(_e500), 0f);
let _e713 = vec3(_e712);
let _e714 = mix(mix(vec3<f32>(0.6f, 0.74f, 0.92f), vec3<f32>(1f, 0.96f, 0.9f), vec3(clamp((_e565 + -0.10000001f), 0f, 1f))), (vec3<f32>(1f, 0.52f, 0.22f) * (0.75f + (0.3f * _e566))), _e713);
let _e718 = (*p_7)[1u];
let _e719 = vtHz;
let _e721 = vtH;
let _e724 = ((_e718 - _e719) + ((1.35f * _e721) / _e581));
let _e725 = smoothstep(-0.003f, 0.003f, _e724);
let _e726 = vtPx;
let _e729 = (_e724 / (0.0012f + (_e726 * 0.5f)));
let _e730 = (*p_7)[0u];
let _e732 = vtPx;
let _e735 = ((_e730 + 0.328f) / (0.0012f + (_e732 * 0.5f)));
let _e740 = exp(((-(_e729) * _e729) * 0.4f));
let _e744 = (-(_e735) * _e735);
let _e753 = (*p_7)[0u];
let _e756 = abs((_e753 - (_e555 * 0.93f)));
let _e759 = (*p_7)[1u];
let _e760 = vtHz;
let _e762 = vtH;
let _e772 = (((((_e714 * _e703) * _e566) * 0.62f) + (_e714 * (((0.055f * _e566) * _e740) + ((0.02f * _e725) * exp((_e744 - (2.5f * max(_e724, 0f)))))))) + ((vec3<f32>(1f, 0.94f, 0.84f) * exp(((_e756 * -5f) - (abs(((_e759 - _e760) + (_e762 * 0.54f))) * 6f)))) * 0.18f));
let _e773 = max(_e500, 0f);
let _e774 = (*p_7)[0u];
let _e778 = (_e724 - 0.1f);
let _e792 = vec3(_e773);
let _e793 = mix(_e772, ((mix(vec3<f32>(0.035f, 0.07f, 0.1f), vec3<f32>(0.62f, 0.56f, 0.48f), vec3(smoothstep(-0.2f, 1.1f, ((0.3f + ((0.42f * _e774) / _e555)) - (0.45f * sqrt((0.01f + (_e778 * _e778)))))))) * mix(0.8f, 1f, smoothstep(-0.02f, 0.06f, _e724))) + (_e772 * 0.8f)), _e792);
let _e794 = vtHz;
let _e795 = (*p_7)[1u];
let _e796 = (_e794 - _e795);
let _e797 = (*p_7)[0u];
let _e798 = -(_e797);
phi_5589_ = _e793;
phi_5581_ = 0f;
phi_5570_ = _e714;
if _e529 {
let _e800 = mix(mix(vec3<f32>(1f, 0.46f, 0.2f), vec3<f32>(1f, 0.2f, 0.07f), _e713), vec3<f32>(0.75f, 0.72f, 0.68f), _e792);
let _e802 = mix(mix(vec3<f32>(0.02f, 0.05f, 0.15f), vec3<f32>(0.03f, 0.015f, 0.05f), _e713), vec3<f32>(0.14f, 0.3f, 0.55f), _e792);
let _e813 = max(_e796, 0f);
let _e823 = vtPuff[1u];
let _e835 = (vec2<f32>(_e798, _e796) * 34f);
param_120 = (floor(_e835) + vec2<f32>(3.5f, 3.5f));
let _e838 = hash22_f((&param_120));
sh = _e838;
let _e842 = ((fract(_e835) - vec2<f32>(0.2f, 0.2f)) - (_e838 * 0.6f));
let _e845 = sh[0u];
let _e851 = dot(_e842, _e842);
let _e857 = given.uKeys;
let _e860 = sh[1u];
phi_5559_ = 0f;
phi_5557_ = ((mix(mix((_e800 * 0.5f), (mix(_e800, _e802, vec3<f32>(0.6f, 0.6f, 0.6f)) * 0.5f), vec3(smoothstep(0f, 0.22f, _e796))), _e802, vec3(smoothstep(0.1f, 0.75f, _e796))) + (((_e800 * 0.35f) * exp(((_e813 * -9f) - (3f * abs((0.45f - _e797)))))) + (((_e800 * 0.12f) * smoothstep(0.45f, 0.8f, ((_e823 * 0.4f) + (0.6f * _e602)))) * exp((_e813 * -4f))))) + vec3(((((((1f - _e773) * smoothstep(0.75f, 1f, _e845)) * smoothstep(0.1f, 0.5f, _e796)) * 0.7f) * exp((_e851 * -260f))) * (1f + ((2f * _e857) * step(0.8f, _e860))))));
phi_5555_ = 0i;
loop {
let _e868 = phi_5559_;
let _e870 = phi_5557_;
let _e872 = phi_5555_;
local_12 = _e870;
local_13 = _e868;
if (_e872 < 3i) {
let _e874 = f32(_e872);
param_121 = vec2<f32>(((_e798 * (1.7f + (0.9f * _e874))) + (7.3f * _e874)), _e874);
let _e885 = noise_f((&param_121));
param_122 = vec2<f32>((_e797 * -11f), (_e874 + 4f));
let _e892 = noise_f((&param_122));
if (_e872 == 2i) {
param_123 = vec2<f32>((_e797 * -70f), 2f);
let _e898 = noise_f((&param_123));
phi_5621_ = (0.012f * smoothstep(0.3f, 0.8f, _e898));
} else {
phi_5621_ = 0f;
}
let _e902 = phi_5621_;
let _e904 = vtPx;
let _e906 = vtPx;
let _e907 = (((((0.085f - (0.06f * _e874)) + ((0.1f - (0.015f * _e874)) * (_e885 - 0.35f))) + (0.012f * _e892)) + _e902) - _e796);
let _e908 = smoothstep(-(_e904), _e906, _e907);
let _e917 = max(_e907, 0f);
local_15 = max(_e868, _e908);
local_16 = mix(_e870, (mix(((_e800 * 0.16f) + (_e802 * 0.4f)), vec3<f32>(0.006f, 0.008f, 0.012f), vec3((0.35f + (0.32f * _e874)))) + (((_e800 * 0.1f) * exp((_e917 * -40f))) * (1f - (0.45f * _e874)))), vec3(_e908));
continue;
} else {
break;
}
continuing {
let _e1613 = local_15;
phi_5559_ = _e1613;
let _e1616 = local_16;
phi_5557_ = _e1616;
phi_5555_ = (_e872 + 1i);
}
}
let _e930 = vec3(_e528);
let _e932 = local_12;
let _e942 = local_13;
phi_5589_ = mix(_e793, _e932, _e930);
phi_5581_ = (_e942 * _e528);
phi_5570_ = mix(_e714, mix(vec3<f32>(0.75f, 0.8f, 0.95f), ((_e800 * 1.1f) + vec3<f32>(0.15f, 0.15f, 0.15f)), vec3(exp((_e813 * -3.5f)))), _e930);
}
let _e945 = phi_5589_;
let _e947 = phi_5581_;
let _e949 = phi_5570_;
dir_1 = vec2<f32>(0.995f, 0.098f);
let _e951 = given.uPad;
let _e956 = ((1f + (0.6f * _e951)) * exp((0.8f * _e509)));
let _e958 = given.uLoop;
let _e961 = (0.14f * sin((6.2831855f * _e958)));
let _e963 = given.uEnergy;
let _e965 = (0.4f + (0.8f * _e963));
let _e967 = max(_e497, 0f);
let _e972 = given.uCue;
let _e977 = ((0.1f * ((1f + _e497) + (2.5f * _e967))) * (1f - ((8f * _e972) * (1f - _e972))));
vtDrift = _e961;
phi_5575_ = vec3<f32>(0f, 0f, 0f);
phi_5560_ = 0i;
loop {
let _e979 = phi_5575_;
let _e981 = phi_5560_;
local_18 = _e979;
if (_e981 < 16i) {
let _e983 = f32(_e981);
let _e986 = fract(((_e983 * 0.618f) + 0.31f));
let _e988 = (6f + (5f * _e986));
let _e990 = dir_1[0u];
let _e993 = dir_1[1u];
let _e996 = dir_1[0u];
let _e998 = dir_1[1u];
dir_1 = vec2<f32>(((_e990 * 0.98079f) - (_e993 * 0.19509f)), ((_e996 * 0.19509f) + (_e998 * 0.98079f)));
param_124 = _e983;
param_125 = _e988;
vtBegin_f((&param_124), (&param_125));
let _e1006 = (0.2f * _e986);
let _e1011 = given.uBands[_e981];
let _e1020 = given.uKind[(4i - (_e981 / 4i))];
let _e1023 = given.uOwn[6i];
let _e1031 = vtRnd[0u];
let _e1035 = vtJit[0u];
let _e1039 = (*p_7);
param_126 = _e1039;
let _e1040 = dir_1;
param_127 = _e1040;
param_128 = (0.7f + (1.3f * _e1031));
param_129 = ((0.0034f + (0.003f * _e1035)) * _e956);
param_130 = _e988;
param_131 = _e977;
let _e1041 = vtFly_f((&param_126), (&param_127), (&param_128), (&param_129), (&param_130), (&param_131));
local_17 = (_e979 + ((mix(_e949, _e1020, vec3((0.25f + (0.75f * max(_e1023, 0f))))) * (((0.28f * step(0.6f, _e986)) + (1.8f * _e513)) + ((1.6f * smoothstep((0.05f + _e1006), (0.55f + _e1006), _e1011)) * _e965))) * _e1041));
continue;
} else {
break;
}
continuing {
let _e1626 = local_17;
phi_5575_ = _e1626;
phi_5560_ = (_e981 + 1i);
}
}
let _e1630 = local_18;
phi_5574_ = _e1630;
phi_5561_ = 16i;
loop {
let _e1046 = phi_5574_;
let _e1048 = phi_5561_;
local_20 = _e1046;
if (_e1048 < 21i) {
let _e1050 = f32(_e1048);
let _e1051 = (_e1050 * 3f);
let _e1057 = (4f + (0.4f * (_e1051 - (floor((_e1051 / 7f)) * 7f))));
param_132 = _e1050;
param_133 = _e1057;
vtBegin_f((&param_132), (&param_133));
let _e1059 = vtA[0u];
let _e1062 = vtA[2u];
let _e1066 = vtA[2u];
param_134 = vec2<f32>((0.5f + (((1.35f * _e1059) / _e1062) * 0.58823526f)), (1f - clamp(((_e1066 - 0.9f) * 0.41666666f), 0f, 1f)));
let _e1072 = piece_f((&param_134));
here = _e1072;
let _e1075 = here[3u];
let _e1081 = given.uOwn[6i];
let _e1085 = here[3u];
let _e1090 = here[3u];
let _e1096 = vtJit;
let _e1099 = vtJit[0u];
let _e1102 = vtJit[0u];
let _e1106 = (*p_7);
param_135 = _e1106;
param_136 = (_e1096 - vec2<f32>(0.48f, 0.5f));
param_137 = (0.22f + (0.3f * _e1099));
param_138 = ((0.01f + (0.006f * _e1102)) * _e956);
param_139 = _e1057;
param_140 = _e977;
let _e1107 = vtFly_f((&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
local_19 = (_e1046 + ((mix(_e949, (_e1072.xyz / vec3(max(_e1075, 0.02f))), vec3(((0.35f + (0.6f * max(_e1081, 0f))) * smoothstep(0f, 0.2f, _e1085)))) * (((3f * _e1090) * _e965) + (1.4f * _e513))) * _e1107));
continue;
} else {
break;
}
continuing {
let _e1632 = local_19;
phi_5574_ = _e1632;
phi_5561_ = (_e1048 + 1i);
}
}
let _e1111 = (*p_7);
let _e1112 = (*p_7)[1u];
let _e1114 = (*p_7)[0u];
param_141 = ((_e1112 * 8f) + (_e1114 * 3f));
let _e1117 = vtZig_f((&param_141));
let _e1118 = (*p_7)[0u];
let _e1120 = (*p_7)[1u];
param_142 = ((_e1118 * 9f) - (_e1120 * 4f));
let _e1123 = vtZig_f((&param_142));
let _e1125 = (*p_7)[1u];
let _e1127 = (*p_7)[0u];
param_143 = ((_e1125 * 19f) - (_e1127 * 7f));
let _e1130 = vtZig_f((&param_143));
let _e1131 = (*p_7)[0u];
let _e1133 = (*p_7)[1u];
param_144 = ((_e1131 * 21f) + (_e1133 * 6f));
let _e1136 = vtZig_f((&param_144));
let _e1140 = (*p_7)[1u];
param_145 = (_e1140 * 37f);
let _e1142 = vtZig_f((&param_145));
let _e1143 = (*p_7)[0u];
param_146 = (_e1143 * 34f);
let _e1145 = vtZig_f((&param_146));
let _e1636 = local_20;
phi_5573_ = _e1636;
phi_5562_ = 21i;
loop {
let _e1153 = phi_5573_;
let _e1155 = phi_5562_;
local_22 = _e1153;
if (_e1155 < 23i) {
let _e1157 = f32(_e1155);
let _e1158 = (_e1157 * 3f);
let _e1164 = (4f + (0.4f * (_e1158 - (floor((_e1158 / 7f)) * 7f))));
param_147 = _e1157;
param_148 = _e1164;
vtBegin_f((&param_147), (&param_148));
let _e1167 = given.uKind[2i];
let _e1170 = given.uOwn[6i];
let _e1177 = given.uTexture;
let _e1183 = vtJit;
let _e1186 = vtJit[0u];
param_149 = (_e1111 + ((((vec2<f32>(_e1117, _e1123) + (vec2<f32>(_e1130, _e1136) * 0.7f)) + (vec2<f32>(_e1142, _e1145) * 0.12f)) - vec2<f32>(1f, 1f)) * 0.014f));
param_150 = (_e1183 - vec2<f32>(0.48f, 0.5f));
param_151 = (0.5f + (0.4f * _e1186));
param_152 = (0.0042f * _e956);
param_153 = _e1164;
param_154 = _e977;
let _e1190 = vtFly_f((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154));
local_21 = (_e1153 + ((mix(_e949, _e1167, vec3((0.4f + (0.6f * max(_e1170, 0f))))) * ((0.12f + (4.5f * _e1177)) + (1.5f * _e513))) * _e1190));
continue;
} else {
break;
}
continuing {
let _e1638 = local_21;
phi_5573_ = _e1638;
phi_5562_ = (_e1155 + 1i);
}
}
let _e1194 = vtHz;
let _e1195 = (*p_7)[1u];
let _e1197 = ((_e1194 - _e1195) * 0.7407407f);
let _e1642 = local_22;
phi_5572_ = _e1642;
phi_5563_ = 0i;
loop {
let _e1199 = phi_5572_;
let _e1201 = phi_5563_;
local_25 = _e1199;
if (_e1201 < 2i) {
let _e1203 = f32(_e1201);
let _e1205 = (0.07f - (0.02f * _e1203));
let _e1206 = vtH;
let _e1209 = ((_e1206 - _e1205) / max(_e1197, 0.04f));
let _e1212 = (_e1201 == 0i);
if _e1212 {
phi_5598_ = vec2<f32>((0.3f + _e961), 1.66f);
} else {
phi_5598_ = vec2<f32>((-0.6f + _e961), 2.35f);
}
let _e1218 = phi_5598_;
let _e1219 = (vec2<f32>((_e568 * _e1209), _e1209) - _e1218);
q_3 = _e1219;
let _e1223 = (((_e515 * 0.05882353f) + (0.5f * _e1203)) + 0.1f);
let _e1224 = fract(_e1223);
let _e1226 = floor(_e1223);
let _e1234 = (select(0.45f, 0.6f, _e1212) * exp((-0.8f * _e497)));
let _e1235 = (1.35f / _e1209);
phi_5613_ = _e1199;
phi_5600_ = 0i;
loop {
let _e1237 = phi_5613_;
let _e1239 = phi_5600_;
local_23 = _e1237;
let _e1244 = (((_e1239 < 2i) && (_e1197 > 0.04f)) && (_e1209 < _e581));
phi_2373_ = _e1244;
if _e1244 {
phi_2373_ = (dot(_e1219, _e1219) < ((_e1234 * _e1234) * 1.3f));
}
let _e1250 = phi_2373_;
if _e1250 {
let _e1252 = given.uPhrase;
let _e1260 = (_e1239 == 0i);
if _e1260 {
phi_5602_ = (1f - (0.8f * _e972));
} else {
phi_5602_ = (1.1f * _e972);
}
let _e1265 = phi_5602_;
let _e1266 = ((((0.06f + (0.8f * _e1252)) + (0.6f * _e967)) * (1f + min(_e497, 0f))) * _e1265);
if (_e1266 < 0.004f) {
break;
}
if _e1260 {
phi_5604_ = _e1219;
} else {
let _e1269 = q_3[0u];
let _e1271 = q_3[1u];
phi_5604_ = vec2<f32>(_e1269, -(_e1271));
}
let _e1275 = phi_5604_;
param_155 = ((_e1226 - (floor((_e1226 / 911f)) * 911f)) + _e1203);
let _e1277 = hash11_f((&param_155));
param_156 = _e1275;
param_157 = _e1234;
param_158 = (-2.2f + (_e1277 * 1.4f));
param_159 = ((0.19f + (0.04f * _e1203)) - (0.04f * _e497));
param_160 = 2.2f;
let _e1284 = vtCoil_f((&param_156), (&param_157), (&param_158), (&param_159), (&param_160));
c_7 = _e1284;
let _e1289 = vtH;
let _e1296 = c_7[0u];
let _e1299 = (_e1296 / max(length(((_e1219 / vec2(max(length(_e1219), 0.0001f))) / vec2<f32>(_e1235, ((_e1235 * (_e1289 - _e1205)) / _e1209)))), 0.0001f));
let _e1305 = vtPuff[0u];
let _e1308 = ((((0.006075f / _e1209) * _e956) * (0.4f + (1.5f * _e1224))) * (0.6f + (0.8f * _e1305)));
let _e1309 = vtSoft;
let _e1314 = vtPx;
let _e1316 = ((_e1309 * abs(((1f / _e1209) - 0.6f))) + (0.6f * _e1314));
let _e1320 = sqrt(((_e1308 * _e1308) + (_e1316 * _e1316)));
let _e1323 = ((_e1299 * _e1299) / (_e1320 * _e1320));
let _e1326 = c_7[1u];
let _e1329 = c_7[1u];
let _e1334 = given.uKind[3i];
let _e1337 = given.uOwn[6i];
let _e1358 = c_7[1u];
let _e1361 = vtPuff[0u];
let _e1362 = vtPuff[1u];
param_161 = (_e1358 * 6f);
param_162 = (0.8f * _e1224);
param_163 = (0.5f * (_e1361 + _e1362));
let _e1365 = vtGaps_f((&param_161), (&param_162), (&param_163));
local_24 = (_e1237 + (((((((mix(_e949, _e1334, vec3((0.35f + (0.65f * max(_e1337, 0f))))) * _e1266) * (exp(-(_e1323)) + (0.5f * exp((_e1323 * -6f))))) * _e1308) / vec3(_e1320)) * (smoothstep(0f, 0.3f, ((_e1224 * 15.299999f) - _e1326)) * smoothstep(0f, 0.5f, _e1329))) * (1f - smoothstep(0.5f, 1f, _e1224))) * _e1365));
continue;
} else {
break;
}
continuing {
let _e1649 = local_24;
phi_5613_ = _e1649;
phi_5600_ = (_e1239 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1644 = local_23;
phi_5572_ = _e1644;
phi_5563_ = (_e1201 + 1i);
}
}
let _e1656 = local_25;
phi_5571_ = _e1656;
phi_5564_ = 0i;
loop {
let _e1371 = phi_5571_;
let _e1373 = phi_5564_;
local_14 = _e1371;
if (_e1373 < 2i) {
param_164 = _e1373;
let _e1375 = vtPlace_f((&param_164));
h_6 = _e1375;
let _e1377 = given.uHits;
let _e1379 = h_6[2u];
let _e1380 = (_e1377 * _e1379);
let _e1382 = h_6[0u];
let _e1386 = h_6[1u];
let _e1389 = vec3<f32>(((_e1382 - 0.5f) * 1.1f), 0.07f, (1.15f + (0.5f * _e1386)));
let _e1392 = given.uKind[4i];
let _e1394 = h_6[1u];
let _e1400 = (*p_7);
param_165 = _e1389;
let _e1401 = vtAt_f((&param_165));
let _e1403 = ((_e1400 - _e1401) * vec2<f32>(1f, 1.6f));
let _e1404 = (mix(vec3<f32>(1f, 1f, 1f), _e1392, vec3<f32>(0.25f, 0.25f, 0.25f)) * _e1380);
let _e1406 = dot(_e1403, _e1403);
phi_5597_ = (_e1371 + ((_e1404 * 0.16f) * exp((_e1406 * -60f))));
phi_5592_ = 0i;
loop {
let _e1413 = phi_5597_;
let _e1415 = phi_5592_;
local_26 = _e1413;
if ((_e1415 < 3i) && (_e1380 > 0.01f)) {
let _e1419 = (_e1415 == 0i);
if _e1419 {
phi_5594_ = 3f;
} else {
phi_5594_ = select(-0.65f, 0.5f, (_e1415 == 1i));
}
let _e1423 = phi_5594_;
let _e1424 = ((0.5f * (_e1394 - 0.5f)) + _e1423);
let _e1425 = (_e1415 == 1i);
let _e1426 = select(0.4f, 0.6f, _e1425);
let _e1438 = h_6[0u];
let _e1441 = (*p_7);
param_166 = _e1441;
param_167 = _e1389;
param_168 = (_e1389 + vec3<f32>((cos(_e1424) * _e1426), select(-0.02f, 0.05f, _e1425), (sin(_e1424) * _e1426)));
param_169 = (select(0.009f, 0.015f, _e1419) * _e956);
param_170 = (0.6f + (0.8f * (1f - _e1377)));
param_171 = 0.15f;
param_172 = (f32(_e1415) + (_e1438 * 30f));
param_173 = 0.02f;
let _e1442 = vtTrail_f((&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171), (&param_172), (&param_173));
local_27 = (_e1413 + ((_e1404 * 2.2f) * _e1442));
continue;
} else {
break;
}
continuing {
let _e1662 = local_27;
phi_5597_ = _e1662;
phi_5592_ = (_e1415 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e1658 = local_26;
phi_5571_ = _e1658;
phi_5564_ = (_e1373 + 1i);
}
}
let _e1447 = (*p_7)[0u];
let _e1449 = (*p_7)[1u];
let _e1452 = (*p_7)[1u];
let _e1454 = (*p_7)[0u];
let _e1463 = vec2<f32>(((_e1447 * 47f) + (_e1449 * 17f)), (((_e1452 * 47f) - (_e1454 * 17f)) + (1.4f * (_e515 - (floor((_e515 / 2000f)) * 2000f)))));
id = floor(_e1463);
let _e1466 = id[0u];
let _e1468 = id[1u];
param_174 = (vec2<f32>(_e1466, (_e1468 - (floor((_e1468 / 2800f)) * 2800f))) + vec2<f32>(0.5f, 0.5f));
let _e1475 = hash22_f((&param_174));
h_7 = _e1475;
let _e1480 = ((fract(_e1463) - vec2<f32>(0.2f, 0.2f)) - (_e1475.yx * 0.6f));
let _e1484 = h_7[0u];
let _e1501 = given.uHigh;
let _e1505 = h_7[1u];
let _e1509 = given.uKeys;
let _e1511 = h_7[0u];
let _e1517 = local_14;
let _e1521 = ((_e1517 + (((_e949 * (1f - _e528)) * ((exp((-(dot(_e1480, _e1480)) * (70f + (260f * fract((_e1484 * 7f)))))) * (1f - smoothstep(-0.06f, 0.1f, _e724))) * 0.6f)) * ((((0.1f + (0.3f * _e657)) + (0.15f * _e1501)) * smoothstep(0.55f, 1f, _e1505)) + ((2.6f * _e1509) * smoothstep(0.9f, 0.95f, _e1511))))) * (1f - (0.96f * _e947)));
let _e1524 = given.uOwn[6i];
let _e1525 = max(_e1524, 0f);
phi_5582_ = _e1521;
if (_e1525 > 0f) {
phi_5582_ = (max(mix(vec3(dot(_e1521, vec3<f32>(0.33f, 0.33f, 0.33f))), _e1521, vec3((1f + (0.35f * _e1525)))), vec3<f32>(0f, 0f, 0f)) * (1f + (0.5f * _e1525)));
}
let _e1538 = phi_5582_;
let _e1540 = max(-(_e1524), 0f);
phi_5591_ = _e945;
phi_5590_ = _e1538;
if (_e1540 > 0f) {
let _e1542 = dot(_e1538, vec3<f32>(0.33f, 0.33f, 0.33f));
let _e1543 = vec3(_e1542);
phi_5591_ = mix(_e945, (mix(((mix(mix(vec3<f32>(0.62f, 0.64f, 0.66f), vec3<f32>(1.15f, 1.1f, 1.02f), vec3(smoothstep(0.2f, 1.4f, _e566))), vec3<f32>(1.1f, 0.72f, 0.42f), vec3((0.8f * _e712))) * ((0.8f + (0.22f * _e602)) + (0.1f * smoothstep(-0.02f, 0.05f, _e724)))) * (((1f - (0.1f * _e740)) - ((0.06f * _e725) * exp(_e744))) - (0.35f * clamp((_e703 * 1.4f), 0f, 1f)))), (vec3<f32>(0.5f, 0.66f, 0.78f) * (0.7f + (0.4f * _e566))), vec3((_e773 * 0.8f))) * exp((((vec3<f32>(0.3f, 0.3f, 0.3f) * _e1542) + max(((_e1543 * 2f) - (max(mix(_e1543, _e1538, vec3(((1f + (2.2f * _e1525)) + (1.2f * _e1540)))), vec3<f32>(0f, 0f, 0f)) * 1.1f)), vec3<f32>(0f, 0f, 0f))) * -3.4f))), vec3(_e1540));
phi_5590_ = (_e1538 * (1f - _e1540));
}
let _e1594 = phi_5591_;
let _e1596 = phi_5590_;
let _e1605 = given.uTone;
param_175 = ((_e1594 + ((_e1596 * (0.35f + (0.65f * _e566))) * (1f + (0.3f * _e773)))) * (1f + (0.4f * _e1605)));
let _e1609 = screenOf_f((&param_175));
return _e1609;
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_176: vec2<f32>;
var param_177: vec2<f32>;
var phi_5756_: vec3<f32>;
let _e429 = given.uRes[1u];
vtPx = (1f / _e429);
let _e432 = given.uVar;
if (_e432 < 0.5f) {
let _e434 = (*p_8);
param_176 = _e434;
let _e435 = vtCloud_f((&param_176));
phi_5756_ = _e435;
} else {
let _e436 = (*p_8);
param_177 = _e436;
let _e437 = vtPlate_f((&param_177));
phi_5756_ = _e437;
}
let _e439 = phi_5756_;
return _e439;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_178: f32;
var phi_5757_: f32;
let _e428 = given.uStand[0u];
param_178 = _e428;
let _e429 = rot_f((&param_178));
let _e430 = (*p_9);
(*p_9) = (_e429 * _e430);
let _e434 = given.uBend[0u];
if (_e434 > 1.5f) {
let _e436 = (6.2831855f / _e434);
let _e437 = (*p_9);
let _e438 = length(_e437);
if (_e438 > 0.00001f) {
let _e441 = (*p_9)[1u];
let _e443 = (*p_9)[0u];
phi_5757_ = atan2(_e441, _e443);
} else {
phi_5757_ = 0f;
}
let _e446 = phi_5757_;
let _e453 = abs(((_e446 - (floor((_e446 / _e436)) * _e436)) - (3.1415927f / _e434)));
(*p_9) = (vec2<f32>(cos(_e453), sin(_e453)) * _e438);
}
let _e460 = given.uBend[1u];
let _e462 = (*p_9);
let _e463 = (*p_9);
let _e468 = (*p_9);
(*p_9) = (_e468 * max(0.2f, (1f + ((0.55f * _e460) * dot(_e462, _e463)))));
let _e472 = given.uBend[2u];
let _e475 = (*p_9)[1u];
let _e478 = given.uTime;
let _e482 = (*p_9)[1u];
let _e490 = (*p_9)[0u];
let _e495 = (*p_9)[0u];
let _e504 = (*p_9);
(*p_9) = (_e504 + (vec2<f32>((sin(((_e475 * 9f) + (_e478 * 0.53f))) + (0.6f * sin(((_e482 * 21f) - (_e478 * 0.71f))))), (sin(((_e490 * 8f) - (_e478 * 0.47f))) + (0.6f * sin(((_e495 * 19f) + (_e478 * 0.67f)))))) * (0.02f * _e472)));
let _e506 = (*p_9);
let _e509 = given.uStand[3u];
let _e513 = given.uStand;
return ((_e506 / vec2(_e509)) + _e513.yz);
}
fn main_1() {
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec3<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: f32;
var param_185: vec3<f32>;
var param_186: vec2<f32>;
var phi_5551_: vec2<f32>;
var phi_5552_: vec3<f32>;
let _e433 = gl_FragCoord_1[0u];
let _e436 = given.uRes[1u];
let _e438 = gl_FragCoord_1[1u];
let _e440 = gl_FragCoord_1;
let _e445 = vec4<f32>(_e433, (_e436 - _e438), _e440.z, _e440.w).xy;
let _e447 = given.uRes;
let _e451 = ((_e445 - (_e447 * 0.5f)) / vec2(_e436));
let _e453 = given.uSize;
let _e456 = (_e451 / vec2((0.5f + _e453)));
let _e458 = given.uWorld;
let _e459 = (_e458 > 0.5f);
phi_5551_ = _e456;
if _e459 {
param_179 = _e456;
let _e460 = worldStand_f((&param_179));
phi_5551_ = _e460;
}
let _e462 = phi_5551_;
param_180 = _e462;
let _e463 = render_f((&param_180));
let _e464 = max(_e463, vec3<f32>(0f, 0f, 0f));
phi_5552_ = _e464;
if _e459 {
param_181 = _e464;
param_182 = _e451;
let _e465 = worldColour_f((&param_181), (&param_182));
phi_5552_ = _e465;
}
let _e467 = phi_5552_;
param_183 = _e467;
let _e469 = given.uHue;
param_184 = _e469;
let _e470 = hueShift_f((&param_183), (&param_184));
param_185 = _e470;
let _e471 = grade_f((&param_185));
let _e473 = given.uTime;
param_186 = (_e445 + vec2((fract(_e473) * 91.7f)));
let _e478 = hash21_f((&param_186));
let _e483 = clamp((_e471 + vec3(((_e478 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e483.x, _e483.y, _e483.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
